	.286p
	locals

G6B2ED	segment byte public 'CODE'
	db	13h dup (0)	;@6B2ED
G6B2ED	ends

O156	segment para public 'CODE'
	assume	cs:O156
L6B300:	push	bp	;@6B300
	mov	bp, sp	;@6B301
	sub	sp, 0Ch	;@6B303
	push	si	;@6B306
	push	di	;@6B307
	mov	ax, word ptr ds:[8908h]	;@6B308
	mov	word ptr [bp-2], ax	;@6B30B
	db	9Ah, 4Dh, 0, 0D8h, 4	; lcall 0x4d8, 0x4d	;@6B30E
	mov	word ptr [bp-4], ax	;@6B313
	cmp	word ptr [bp-4], 0	;@6B316
	jne	@@1	;@6B31A
	jmp	@@5	;@6B31C
@@1:	mov	word ptr [bp-6], 0	;@6B31F
	mov	word ptr [bp-8], 0	;@6B324
	mov	word ptr [bp-0Ah], 1	;@6B329
	mov	byte ptr [bp-0Bh], 0	;@6B32E
	push	word ptr [bp-2]	;@6B332
	push	ss	;@6B335
	lea	ax, [bp-0Ah]	;@6B336
	push	ax	;@6B339
	push	ss	;@6B33A
	lea	ax, [bp-8]	;@6B33B
	push	ax	;@6B33E
	push	ss	;@6B33F
	lea	ax, [bp-6]	;@6B340
	push	ax	;@6B343
	push	ss	;@6B344
	lea	ax, [bp-0Bh]	;@6B345
	push	ax	;@6B348
	call	FIND_BEST_REGISTER_VARIABLE	;@6B349
	cmp	word ptr [bp-8], 0	;@6B34C
	je	@@5	;@6B350
	mov	bx, word ptr [bp-8]	;@6B352
	mov	es, word ptr ds:[888Ah]	;@6B355
	or	byte ptr es:[bx+0Eh], 2	;@6B359
	mov	al, byte ptr [bp-0Bh]	;@6B35E
	mov	byte ptr es:[bx+7], al	;@6B361
	cmp	word ptr es:[bx], 0	;@6B365
	je	@@2	;@6B369
	push	word ptr es:[bx]	;@6B36B
	cbw	;@6B36E
	push	ax	;@6B36F
	call	dword ptr ds:[8360h]	;@6B370
@@2:	mov	ax, 1	;@6B374
	mov	cl, byte ptr [bp-0Bh]	;@6B377
	shl	ax, cl	;@6B37A
	mov	di, ax	;@6B37C
	or	word ptr ds:[8919h], di	;@6B37E
	mov	bx, word ptr [bp-6]	;@6B382
	mov	es, word ptr ds:[8870h]	;@6B385
	or	word ptr es:[bx+14h], di	;@6B389
	mov	si, word ptr [bp-6]	;@6B38D
	jmp	short @@4	;@6B390
@@3:	mov	es, word ptr ds:[8870h]	;@6B392
	or	word ptr es:[si+4], di	;@6B396
	mov	si, word ptr es:[si+10h]	;@6B39A
@@4:	or	si, si	;@6B39E
	jne	@@3	;@6B3A0
	mov	bx, word ptr [bp-6]	;@6B3A2
	mov	es, word ptr ds:[8870h]	;@6B3A5
	push	word ptr es:[bx+16h]	;@6B3A9
	push	di	;@6B3AD
	call	MARK_BLOCK_TREE_REGISTERS	;@6B3AE
	jmp	@@1	;@6B3B1
@@5:	pop	di	;@6B3B4
	pop	si	;@6B3B5
	mov	sp, bp	;@6B3B6
	pop	bp	;@6B3B8
	retf	;@6B3B9
FIND_BEST_REGISTER_VARIABLE:	inc	bp	;@6B3BA
	push	bp	;@6B3BB
	mov	bp, sp	;@6B3BC
	sub	sp, 6	;@6B3BE
	push	si	;@6B3C1
	push	di	;@6B3C2
	mov	si, word ptr [bp+14h]	;@6B3C3
	mov	es, word ptr ds:[8870h]	;@6B3C6
	mov	ax, word ptr es:[si+4]	;@6B3CA
	or	ax, word ptr ds:[8917h]	;@6B3CE
	not	ax	;@6B3D2
	mov	word ptr [bp-2], ax	;@6B3D4
	cmp	word ptr [bp-2], 0	;@6B3D7
	je	@@4	;@6B3DB
	mov	di, 2	;@6B3DD
	jmp	short @@3	;@6B3E0
@@1:	mov	es, word ptr ds:[888Ah]	;@6B3E2
	cmp	word ptr es:[di+2], si	;@6B3E6
	jne	@@2	;@6B3EA
	push	di	;@6B3EC
	push	ss	;@6B3ED
	lea	ax, [bp-3]	;@6B3EE
	push	ax	;@6B3F1
	push	word ptr [bp-2]	;@6B3F2
	call	REGISTER_VARIABLE_SCORE	;@6B3F5
	mov	word ptr [bp-6], ax	;@6B3F8
	les	bx, dword ptr [bp+10h]	;@6B3FB
	mov	ax, word ptr es:[bx]	;@6B3FE
	cmp	ax, word ptr [bp-6]	;@6B401
	jae	@@2	;@6B404
	les	bx, dword ptr [bp+0Ch]	;@6B406
	mov	word ptr es:[bx], di	;@6B409
	les	bx, dword ptr [bp+8]	;@6B40C
	mov	word ptr es:[bx], si	;@6B40F
	les	bx, dword ptr [bp+10h]	;@6B412
	mov	ax, word ptr [bp-6]	;@6B415
	mov	word ptr es:[bx], ax	;@6B418
	les	bx, dword ptr [bp+4]	;@6B41B
	mov	al, byte ptr [bp-3]	;@6B41E
	mov	byte ptr es:[bx], al	;@6B421
@@2:	add	di, 1Dh	;@6B424
@@3:	cmp	di, word ptr ds:[888Eh]	;@6B427
	jb	@@1	;@6B42B
@@4:	mov	es, word ptr ds:[8870h]	;@6B42D
	mov	si, word ptr es:[si+16h]	;@6B431
	jmp	short @@6	;@6B435
@@5:	push	si	;@6B437
	push	word ptr [bp+12h]	;@6B438
	push	word ptr [bp+10h]	;@6B43B
	push	word ptr [bp+0Eh]	;@6B43E
	push	word ptr [bp+0Ch]	;@6B441
	push	word ptr [bp+0Ah]	;@6B444
	push	word ptr [bp+8]	;@6B447
	push	word ptr [bp+6]	;@6B44A
	push	word ptr [bp+4]	;@6B44D
	call	FIND_BEST_REGISTER_VARIABLE	;@6B450
	mov	es, word ptr ds:[8870h]	;@6B453
	mov	si, word ptr es:[si+18h]	;@6B457
@@6:	or	si, si	;@6B45B
	jne	@@5	;@6B45D
	pop	di	;@6B45F
	pop	si	;@6B460
	mov	sp, bp	;@6B461
	pop	bp	;@6B463
	dec	bp	;@6B464
	ret	12h	;@6B465
MARK_BLOCK_TREE_REGISTERS:	inc	bp	;@6B468
	push	bp	;@6B469
	mov	bp, sp	;@6B46A
	push	si	;@6B46C
	push	di	;@6B46D
	mov	si, word ptr [bp+6]	;@6B46E
	mov	di, word ptr [bp+4]	;@6B471
	jmp	short @@2	;@6B474
@@1:	mov	es, word ptr ds:[8870h]	;@6B476
	or	word ptr es:[si+4], di	;@6B47A
	or	word ptr es:[si+14h], di	;@6B47E
	push	word ptr es:[si+16h]	;@6B482
	push	di	;@6B486
	call	MARK_BLOCK_TREE_REGISTERS	;@6B487
	mov	es, word ptr ds:[8870h]	;@6B48A
	mov	si, word ptr es:[si+18h]	;@6B48E
@@2:	or	si, si	;@6B492
	jne	@@1	;@6B494
	pop	di	;@6B496
	pop	si	;@6B497
	pop	bp	;@6B498
	dec	bp	;@6B499
	ret	4	;@6B49A
LOWEST_SET_BIT_INDEX:	inc	bp	;@6B49D
	push	bp	;@6B49E
	mov	bp, sp	;@6B49F
	push	si	;@6B4A1
	push	di	;@6B4A2
	mov	di, word ptr [bp+4]	;@6B4A3
	mov	dl, 0	;@6B4A6
	mov	si, 1	;@6B4A8
	jmp	short @@2	;@6B4AB
@@1:	shl	si, 1	;@6B4AD
	inc	dl	;@6B4AF
@@2:	test	si, di	;@6B4B1
	je	@@1	;@6B4B3
	mov	al, dl	;@6B4B5
	cbw	;@6B4B7
	pop	di	;@6B4B8
	pop	si	;@6B4B9
	pop	bp	;@6B4BA
	dec	bp	;@6B4BB
	ret	2	;@6B4BC
REGISTER_VARIABLE_SCORE:	inc	bp	;@6B4BF
	push	bp	;@6B4C0
	mov	bp, sp	;@6B4C1
	sub	sp, 6	;@6B4C3
	push	si	;@6B4C6
	push	di	;@6B4C7
	mov	si, word ptr [bp+0Ah]	;@6B4C8
	mov	di, word ptr [bp+4]	;@6B4CB
	or	si, si	;@6B4CE
	jne	@@1	;@6B4D0
	xor	ax, ax	;@6B4D2
	jmp	@@26	;@6B4D4
@@1:	mov	es, word ptr ds:[888Ah]	;@6B4D7
	test	byte ptr es:[si+0Eh], 86h	;@6B4DB
	je	@@2	;@6B4E0
	xor	ax, ax	;@6B4E2
	jmp	@@26	;@6B4E4
@@2:	mov	es, word ptr ds:[888Ah]	;@6B4E7
	test	byte ptr es:[si+0Eh], 1	;@6B4EB
	je	@@3	;@6B4F0
	cmp	si, 2	;@6B4F2
	jbe	@@3	;@6B4F5
	mov	ax, word ptr es:[si]	;@6B4F7
	cmp	ax, word ptr es:[si-1Dh]	;@6B4FA
	jne	@@3	;@6B4FE
	xor	ax, ax	;@6B500
	jmp	@@26	;@6B502
@@3:	mov	es, word ptr ds:[888Ah]	;@6B505
	mov	ax, word ptr es:[si+1Bh]	;@6B509
	not	ax	;@6B50D
	and	di, ax	;@6B50F
	or	di, di	;@6B511
	jne	@@4	;@6B513
	xor	ax, ax	;@6B515
	jmp	@@26	;@6B517
@@4:	mov	es, word ptr ds:[888Ah]	;@6B51A
	mov	al, byte ptr es:[si+6]	;@6B51E
	mov	ah, 0	;@6B522
	dec	ax	;@6B524
	mov	bx, ax	;@6B525
	cmp	bx, 14h	;@6B527
	jbe	@@5	;@6B52A
	jmp	@@14	;@6B52C
@@5:	shl	bx, 1	;@6B52F
	jmp	word ptr cs:[bx+3ABh]	;@6B531
	db	9Ah, 20h, 0, 0D8h, 4	; lcall 0x4d8, 0x20	;@6B536
	mov	word ptr [bp-6], ax	;@6B53B
	test	word ptr [bp-6], di	;@6B53E
	jne	@@6	;@6B541
	xor	ax, ax	;@6B543
	jmp	@@26	;@6B545
@@6:	mov	es, word ptr ds:[888Ah]	;@6B548
	cmp	word ptr es:[si+17h], 0	;@6B54C
	je	@@7	;@6B551
	test	word ptr ds:[537Ch], di	;@6B553
	je	@@7	;@6B557
	and	di, word ptr ds:[537Ch]	;@6B559
@@7:	push	di	;@6B55D
	call	LOWEST_SET_BIT_INDEX	;@6B55E
	les	bx, dword ptr [bp+6]	;@6B561
	mov	byte ptr es:[bx], al	;@6B564
	jmp	short @@15	;@6B567
	mov	es, word ptr ds:[888Ah]	;@6B569
	cmp	word ptr es:[si+15h], 0	;@6B56D
	je	@@9	;@6B572
	test	word ptr ds:[5378h], di	;@6B574
	je	@@9	;@6B578
	mov	ax, word ptr es:[si+13h]	;@6B57A
	cmp	ax, word ptr es:[si+15h]	;@6B57E
	jbe	@@8	;@6B582
	test	word ptr ds:[5376h], di	;@6B584
	je	@@8	;@6B588
	jmp	short @@10	;@6B58A
@@8:	and	di, word ptr ds:[5378h]	;@6B58C
	jmp	short @@11	;@6B590
@@9:	mov	es, word ptr ds:[888Ah]	;@6B592
	cmp	word ptr es:[si+13h], 0	;@6B596
	je	@@11	;@6B59B
	test	word ptr ds:[5376h], di	;@6B59D
	je	@@11	;@6B5A1
@@10:	and	di, word ptr ds:[5376h]	;@6B5A3
@@11:	mov	es, word ptr ds:[888Ah]	;@6B5A7
	cmp	word ptr es:[si+13h], 0	;@6B5AB
	jne	@@12	;@6B5B0
	mov	ax, word ptr ds:[5376h]	;@6B5B2
	not	ax	;@6B5B5
	and	di, ax	;@6B5B7
@@12:	or	di, di	;@6B5B9
	jne	@@13	;@6B5BB
	xor	ax, ax	;@6B5BD
	jmp	@@26	;@6B5BF
@@13:	push	di	;@6B5C2
	call	LOWEST_SET_BIT_INDEX	;@6B5C3
	les	bx, dword ptr [bp+6]	;@6B5C6
	mov	byte ptr es:[bx], al	;@6B5C9
	jmp	short @@15	;@6B5CC
@@14:	xor	ax, ax	;@6B5CE
	jmp	@@26	;@6B5D0
@@15:	mov	es, word ptr ds:[888Ah]	;@6B5D3
	test	byte ptr es:[si+0Eh], 8	;@6B5D7
	je	@@16	;@6B5DC
	mov	word ptr [bp-2], 8000h	;@6B5DE
	jmp	short @@18	;@6B5E3
@@16:	mov	es, word ptr ds:[888Ah]	;@6B5E5
	mov	cl, byte ptr es:[si+8]	;@6B5E9
	mov	ax, 1	;@6B5ED
	shl	ax, cl	;@6B5F0
	test	ax, di	;@6B5F2
	je	@@17	;@6B5F4
	mov	word ptr [bp-2], 2	;@6B5F6
	mov	al, byte ptr es:[si+8]	;@6B5FB
	les	bx, dword ptr [bp+6]	;@6B5FF
	mov	byte ptr es:[bx], al	;@6B602
	jmp	short @@18	;@6B605
@@17:	mov	word ptr [bp-2], 0	;@6B607
@@18:	mov	es, word ptr ds:[888Ah]	;@6B60C
	mov	ax, word ptr es:[si+11h]	;@6B610
	add	word ptr [bp-2], ax	;@6B614
	les	bx, dword ptr [bp+6]	;@6B617
	mov	cl, byte ptr es:[bx]	;@6B61A
	mov	ax, 1	;@6B61D
	shl	ax, cl	;@6B620
	test	word ptr ds:[5378h], ax	;@6B622
	je	@@19	;@6B626
	mov	es, word ptr ds:[888Ah]	;@6B628
	mov	ax, word ptr es:[si+15h]	;@6B62C
	add	word ptr [bp-2], ax	;@6B630
@@19:	les	bx, dword ptr [bp+6]	;@6B633
	mov	cl, byte ptr es:[bx]	;@6B636
	mov	ax, 1	;@6B639
	shl	ax, cl	;@6B63C
	test	word ptr ds:[5376h], ax	;@6B63E
	je	@@20	;@6B642
	mov	es, word ptr ds:[888Ah]	;@6B644
	mov	ax, word ptr es:[si+13h]	;@6B648
	add	word ptr [bp-2], ax	;@6B64C
@@20:	les	bx, dword ptr [bp+6]	;@6B64F
	mov	cl, byte ptr es:[bx]	;@6B652
	mov	ax, 1	;@6B655
	shl	ax, cl	;@6B658
	test	word ptr ds:[537Ch], ax	;@6B65A
	je	@@21	;@6B65E
	mov	es, word ptr ds:[888Ah]	;@6B660
	mov	ax, word ptr es:[si+17h]	;@6B664
	add	word ptr [bp-2], ax	;@6B668
@@21:	mov	es, word ptr ds:[888Ah]	;@6B66B
	cmp	byte ptr es:[si+0Dh], 6	;@6B66F
	jne	@@23	;@6B674
	cmp	byte ptr es:[si+8], 0	;@6B676
	je	@@22	;@6B67B
	mov	word ptr [bp-4], 0	;@6B67D
	jmp	short @@24	;@6B682
@@22:	mov	word ptr [bp-4], 2	;@6B684
	jmp	short @@24	;@6B689
@@23:	mov	word ptr [bp-4], 1	;@6B68B
@@24:	mov	ax, word ptr [bp-2]	;@6B690
	cmp	ax, word ptr [bp-4]	;@6B693
	jae	@@25	;@6B696
	xor	ax, ax	;@6B698
	jmp	short @@26	;@6B69A
@@25:	mov	ax, word ptr [bp-2]	;@6B69C
	sub	ax, word ptr [bp-4]	;@6B69F
@@26:	pop	di	;@6B6A2
	pop	si	;@6B6A3
	mov	sp, bp	;@6B6A4
	pop	bp	;@6B6A6
	dec	bp	;@6B6A7
	ret	8	;@6B6A8
	db	36h, 2, 36h, 2, 69h, 2, 69h, 2, 69h, 2, 69h, 2, 0CEh, 2, 0CEh	;@6B6AB
	db	2, 0CEh, 2, 0CEh, 2, 0CEh, 2, 0CEh, 2, 69h, 2, 69h, 2, 0CEh, 2
	db	0CEh, 2, 0CEh, 2, 0CEh, 2, 0CEh, 2, 0CEh, 2, 69h, 2
	push	bp	;@6B6D5
	mov	bp, sp	;@6B6D6
	dec	sp	;@6B6D8
	dec	sp	;@6B6D9
	push	si	;@6B6DA
	push	di	;@6B6DB
	mov	di, word ptr [bp+0Ah]	;@6B6DC
	or	di, di	;@6B6DF
	je	@@27	;@6B6E1
	push	di	;@6B6E3
	call	dword ptr ds:[8388h]	;@6B6E4
	mov	si, ax	;@6B6E8
	or	si, si	;@6B6EA
	je	@@27	;@6B6EC
	jmp	@@37	;@6B6EE
@@27:	push	ds	;@6B6F1
	mov	ax, 888Ah	;@6B6F2
	push	ax	;@6B6F5
	mov	ax, 1Dh	;@6B6F6
	push	ax	;@6B6F9
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@6B6FA
	mov	si, ax	;@6B6FF
	push	word ptr ds:[888Ah]	;@6B701
	push	si	;@6B705
	xor	ax, ax	;@6B706
	push	ax	;@6B708
	mov	ax, 1Dh	;@6B709
	push	ax	;@6B70C
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@6B70D
	mov	es, word ptr ds:[888Ah]	;@6B712
	mov	word ptr es:[si], di	;@6B716
	mov	byte ptr es:[si+8], 0FFh	;@6B719
	or	di, di	;@6B71E
	jne	@@28	;@6B720
	jmp	@@36	;@6B722
@@28:	push	di	;@6B725
	push	si	;@6B726
	call	dword ptr ds:[8364h]	;@6B727
	push	di	;@6B72B
	call	dword ptr ds:[8384h]	;@6B72C
	mov	es, word ptr ds:[888Ah]	;@6B730
	mov	word ptr es:[si+0Bh], ax	;@6B734
	push	word ptr es:[si+0Bh]	;@6B738
	call	dword ptr ds:[8378h]	;@6B73C
	mov	es, word ptr ds:[888Ah]	;@6B740
	mov	byte ptr es:[si+6], al	;@6B744
	push	di	;@6B748
	call	dword ptr ds:[8350h]	;@6B749
	mov	es, word ptr ds:[888Ah]	;@6B74D
	mov	word ptr es:[si+9], ax	;@6B751
	push	di	;@6B755
	call	dword ptr ds:[836Ch]	;@6B756
	mov	word ptr [bp-2], ax	;@6B75A
	mov	es, word ptr ds:[888Ah]	;@6B75D
	mov	byte ptr es:[si+0Dh], al	;@6B761
	mov	ax, word ptr ds:[8923h]	;@6B765
	mov	word ptr es:[si+2], ax	;@6B768
	cmp	word ptr [bp-2], 6	;@6B76C
	jne	@@29	;@6B770
	cmp	byte ptr ds:[890Eh], 4	;@6B772
	jne	@@29	;@6B777
	jmp	short @@32	;@6B779
@@29:	test	byte ptr [bp+6], 8	;@6B77B
	je	@@30	;@6B77F
	mov	es, word ptr ds:[888Ah]	;@6B781
	mov	byte ptr es:[si+0Eh], 8	;@6B785
	jmp	short @@33	;@6B78A
@@30:	cmp	byte ptr ds:[1727h], 2	;@6B78C
	jne	@@31	;@6B791
	jmp	short @@32	;@6B793
@@31:	cmp	word ptr [bp-2], 6	;@6B795
	je	@@33	;@6B799
	cmp	word ptr [bp-2], 5	;@6B79B
	je	@@33	;@6B79F
@@32:	mov	es, word ptr ds:[888Ah]	;@6B7A1
	mov	byte ptr es:[si+0Eh], 4	;@6B7A5
@@33:	test	byte ptr [bp+6], 2	;@6B7AA
	je	@@34	;@6B7AE
	mov	es, word ptr ds:[888Ah]	;@6B7B0
	or	byte ptr es:[si+0Eh], 80h	;@6B7B4
@@34:	test	byte ptr [bp+6], 10h	;@6B7B9
	je	@@35	;@6B7BD
	mov	es, word ptr ds:[888Ah]	;@6B7BF
	or	byte ptr es:[si+0Eh], 1	;@6B7C3
@@35:	cmp	word ptr [bp-2], 5	;@6B7C8
	je	@@37	;@6B7CC
	mov	es, word ptr ds:[888Ah]	;@6B7CE
	or	byte ptr es:[si+0Eh], 20h	;@6B7D2
	jmp	short @@37	;@6B7D7
@@36:	mov	es, word ptr ds:[888Ah]	;@6B7D9
	mov	ax, word ptr ds:[8908h]	;@6B7DD
	mov	word ptr es:[si+2], ax	;@6B7E0
	mov	al, byte ptr [bp+8]	;@6B7E4
	mov	byte ptr es:[si+6], al	;@6B7E7
	mov	byte ptr es:[si+0Dh], 5	;@6B7EB
@@37:	mov	ax, si	;@6B7F0
	pop	di	;@6B7F2
	pop	si	;@6B7F3
	mov	sp, bp	;@6B7F4
	pop	bp	;@6B7F6
	retf	6	;@6B7F7
	push	bp	;@6B7FA
	mov	bp, sp	;@6B7FB
	push	si	;@6B7FD
	mov	si, 2	;@6B7FE
	jmp	short @@40	;@6B801
@@38:	mov	es, word ptr ds:[888Ah]	;@6B803
	cmp	word ptr es:[si], 0	;@6B807
	je	@@39	;@6B80B
	push	word ptr es:[si]	;@6B80D
	xor	ax, ax	;@6B810
	push	ax	;@6B812
	call	dword ptr ds:[8364h]	;@6B813
@@39:	add	si, 1Dh	;@6B817
@@40:	cmp	si, word ptr ds:[888Eh]	;@6B81A
	jb	@@38	;@6B81E
	mov	word ptr ds:[8890h], 0	;@6B820
	mov	word ptr ds:[888Eh], 2	;@6B826
	db	9Ah, 61h, 0, 0F0h, 4	; lcall 0x4f0, 0x61	;@6B82C
	pop	si	;@6B831
	pop	bp	;@6B832
	retf	;@6B833
O156	ends

G6B834	segment byte public 'CODE'
	db	0FDh, 3, 39h, 2, 11h, 0, 2Fh, 5, 10h, 4, 0, 0	;@6B834
G6B834	ends

O157	segment para public 'CODE'
	assume	cs:O157
ALLOCATE_REGISTERS:	push	bp	;@6B840
	mov	bp, sp	;@6B841
	push	si	;@6B843
	mov	word ptr ds:[8886h], 0	;@6B844
	mov	word ptr ds:[8888h], 0	;@6B84A
	mov	word ptr ds:[88E0h], 0	;@6B850
	mov	word ptr ds:[88E2h], 0	;@6B856
	mov	si, word ptr ds:[88FEh]	;@6B85C
	jmp	short @@4	;@6B860
@@1:	mov	es, word ptr ds:[8870h]	;@6B862
	mov	ax, word ptr es:[si]	;@6B866
	or	ax, ax	;@6B869
	je	@@2	;@6B86B
	cmp	ax, 4	;@6B86D
	je	@@2	;@6B870
	jmp	short @@3	;@6B872
@@2:	push	si	;@6B874
	call	COLLECT_REGISTER_HINTS	;@6B875
@@3:	mov	es, word ptr ds:[8870h]	;@6B878
	mov	si, word ptr es:[si+0Eh]	;@6B87C
@@4:	or	si, si	;@6B880
	jne	@@1	;@6B882
	mov	word ptr ds:[891Fh], 0	;@6B884
	mov	word ptr ds:[8921h], 0	;@6B88A
	db	9Ah, 5Ch, 0, 0D8h, 4	; lcall 0x4d8, 0x5c	;@6B890
	mov	word ptr ds:[893Ch], ax	;@6B895
	mov	word ptr ds:[8972h], ax	;@6B898
	mov	si, word ptr ds:[88FCh]	;@6B89B
	jmp	short @@7	;@6B89F
@@5:	mov	es, word ptr ds:[8870h]	;@6B8A1
	mov	ax, word ptr ds:[8886h]	;@6B8A5
	mov	word ptr es:[si+0Ah], ax	;@6B8A8
	mov	bx, word ptr es:[si]	;@6B8AC
	cmp	bx, 4	;@6B8AF
	ja	@@6	;@6B8B2
	shl	bx, 1	;@6B8B4
	jmp	word ptr cs:[bx+0D7h]	;@6B8B6
	mov	word ptr ds:[893Eh], si	;@6B8BB
	push	word ptr ds:[893Eh]	;@6B8BF
	db	9Ah, 39h, 0, 0D8h, 4	; lcall 0x4d8, 0x39	;@6B8C3
	mov	word ptr ds:[893Ch], ax	;@6B8C8
	mov	word ptr ds:[8972h], ax	;@6B8CB
	jmp	short @@6	;@6B8CE
	mov	bx, word ptr ds:[893Eh]	;@6B8D0
	mov	es, word ptr ds:[8870h]	;@6B8D4
	mov	ax, word ptr es:[bx+10h]	;@6B8D8
	mov	word ptr ds:[893Eh], ax	;@6B8DC
	push	word ptr ds:[893Eh]	;@6B8DF
	db	9Ah, 39h, 0, 0D8h, 4	; lcall 0x4d8, 0x39	;@6B8E3
	mov	word ptr ds:[893Ch], ax	;@6B8E8
	mov	word ptr ds:[8972h], ax	;@6B8EB
	jmp	short @@6	;@6B8EE
	push	si	;@6B8F0
	call	ALLOCATE_BLOCK_REGISTERS	;@6B8F1
@@6:	mov	es, word ptr ds:[8870h]	;@6B8F4
	mov	si, word ptr es:[si+0Ch]	;@6B8F8
@@7:	or	si, si	;@6B8FC
	jne	@@5	;@6B8FE
	cmp	word ptr ds:[8921h], 0	;@6B900
	je	@@8	;@6B905
	mov	ax, 2	;@6B907
	push	ax	;@6B90A
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@6B90B
	inc	sp	;@6B910
	inc	sp	;@6B911
@@8:	pop	si	;@6B912
	pop	bp	;@6B913
	retf	2	;@6B914
	db	0B0h, 0, 7Bh, 0, 90h, 0, 0B4h, 0, 0B0h, 0	;@6B917
TREE_USES_REGISTER_MASK:	inc	bp	;@6B921
	push	bp	;@6B922
	mov	bp, sp	;@6B923
	push	si	;@6B925
	push	di	;@6B926
	mov	ax, word ptr [bp+4]	;@6B927
	shl	ax, 1	;@6B92A
	shl	ax, 1	;@6B92C
	mov	si, ax	;@6B92E
	mov	es, word ptr ds:[889Ch]	;@6B930
	mov	al, byte ptr es:[si]	;@6B934
	mov	ah, 0	;@6B937
	mov	dx, 13h	;@6B939
	imul	dx	;@6B93C
	add	ax, 3FB8h	;@6B93E
	mov	di, ax	;@6B941
	cmp	word ptr [bp+4], 0	;@6B943
	jne	@@1	;@6B947
	xor	ax, ax	;@6B949
	jmp	short @@8	;@6B94B
@@1:	mov	ax, word ptr [di+3]	;@6B94D
	and	ax, 1	;@6B950
	or	ax, 0	;@6B953
	je	@@4	;@6B956
	mov	es, word ptr ds:[88B4h]	;@6B958
	mov	bx, word ptr es:[si]	;@6B95C
	mov	es, word ptr ds:[888Ah]	;@6B95F
	test	byte ptr es:[bx+0Eh], 2	;@6B963
	je	@@3	;@6B968
	mov	es, word ptr ds:[88B4h]	;@6B96A
	mov	bx, word ptr es:[si]	;@6B96E
	mov	es, word ptr ds:[888Ah]	;@6B971
	mov	cl, byte ptr es:[bx+7]	;@6B975
	mov	ax, 1	;@6B979
	shl	ax, cl	;@6B97C
	cmp	ax, word ptr [bp+6]	;@6B97E
	jne	@@2	;@6B981
	mov	ax, 1	;@6B983
	jmp	short @@8	;@6B986
@@2:	jmp	short @@7	;@6B988
	db	0EBh, 3Dh	;@6B98A
@@3:	xor	ax, ax	;@6B98C
	jmp	short @@8	;@6B98E
@@4:	mov	ax, word ptr [di+3]	;@6B990
	and	ax, 28h	;@6B993
	or	ax, 0	;@6B996
	je	@@5	;@6B999
	xor	ax, ax	;@6B99B
	jmp	short @@8	;@6B99D
@@5:	push	word ptr [bp+6]	;@6B99F
	mov	es, word ptr ds:[88B4h]	;@6B9A2
	push	word ptr es:[si]	;@6B9A6
	call	TREE_USES_REGISTER_MASK	;@6B9A9
	or	ax, ax	;@6B9AC
	jne	@@6	;@6B9AE
	push	word ptr [bp+6]	;@6B9B0
	mov	es, word ptr ds:[88B4h]	;@6B9B3
	push	word ptr es:[si+2]	;@6B9B7
	call	TREE_USES_REGISTER_MASK	;@6B9BB
	or	ax, ax	;@6B9BE
	je	@@7	;@6B9C0
@@6:	mov	ax, 1	;@6B9C2
	jmp	short @@8	;@6B9C5
@@7:	xor	ax, ax	;@6B9C7
@@8:	pop	di	;@6B9C9
	pop	si	;@6B9CA
	pop	bp	;@6B9CB
	dec	bp	;@6B9CC
	ret	4	;@6B9CD
COLLECT_REGISTER_HINTS:	inc	bp	;@6B9D0
	push	bp	;@6B9D1
	mov	bp, sp	;@6B9D2
	sub	sp, 0Ah	;@6B9D4
	push	si	;@6B9D7
	push	di	;@6B9D8
	mov	bx, word ptr [bp+4]	;@6B9D9
	mov	es, word ptr ds:[8870h]	;@6B9DC
	mov	ax, word ptr es:[bx+6]	;@6B9E0
	mov	word ptr [bp-2], ax	;@6B9E4
	mov	ax, word ptr es:[bx+4]	;@6B9E7
	add	ax, word ptr [bp-2]	;@6B9EB
	dec	ax	;@6B9EE
	shl	ax, 1	;@6B9EF
	shl	ax, 1	;@6B9F1
	mov	si, ax	;@6B9F3
	jmp	@@18	;@6B9F5
@@1:	mov	es, word ptr ds:[889Ch]	;@6B9F8
	test	byte ptr es:[si+1], 40h	;@6B9FC
	je	@@2	;@6BA01
	jmp	@@17	;@6BA03
@@2:	mov	es, word ptr ds:[889Ch]	;@6BA06
	mov	al, byte ptr es:[si]	;@6BA0A
	mov	ah, 0	;@6BA0D
	mov	dx, 13h	;@6BA0F
	imul	dx	;@6BA12
	add	ax, 3FB8h	;@6BA14
	mov	word ptr [bp-0Ah], ax	;@6BA17
	mov	bx, word ptr [bp-0Ah]	;@6BA1A
	mov	ax, word ptr [bx+3]	;@6BA1D
	and	ax, 29h	;@6BA20
	or	ax, 0	;@6BA23
	je	@@3	;@6BA26
	jmp	@@17	;@6BA28
@@3:	mov	es, word ptr ds:[889Ch]	;@6BA2B
	cmp	byte ptr es:[si], 3	;@6BA2F
	jne	@@4	;@6BA33
	push	word ptr [bp-2]	;@6BA35
	mov	al, byte ptr es:[si+3]	;@6BA38
	mov	ah, 0	;@6BA3C
	push	ax	;@6BA3E
	db	9Ah, 52h, 0, 0D8h, 4	; lcall 0x4d8, 0x52	;@6BA3F
	mov	word ptr [bp-4], ax	;@6BA44
	mov	es, word ptr ds:[88B4h]	;@6BA47
	mov	ax, word ptr es:[si+2]	;@6BA4B
	shl	ax, 1	;@6BA4F
	shl	ax, 1	;@6BA51
	mov	di, ax	;@6BA53
	push	di	;@6BA55
	push	word ptr [bp-4]	;@6BA56
	call	NARROW_REGISTER_HINT	;@6BA59
	mov	es, word ptr ds:[88B4h]	;@6BA5C
	mov	ax, word ptr es:[si]	;@6BA60
	shl	ax, 1	;@6BA63
	shl	ax, 1	;@6BA65
	mov	di, ax	;@6BA67
	push	di	;@6BA69
	push	word ptr [bp-4]	;@6BA6A
	jmp	@@16	;@6BA6D
@@4:	mov	es, word ptr ds:[889Ch]	;@6BA70
	cmp	byte ptr es:[si], 2	;@6BA74
	jne	@@5	;@6BA78
	mov	es, word ptr ds:[88B4h]	;@6BA7A
	mov	ax, word ptr es:[si]	;@6BA7E
	shl	ax, 1	;@6BA81
	shl	ax, 1	;@6BA83
	mov	di, ax	;@6BA85
	jmp	@@15	;@6BA87
@@5:	mov	es, word ptr ds:[889Ch]	;@6BA8A
	test	byte ptr es:[si+1], 1	;@6BA8E
	je	@@9	;@6BA93
	mov	es, word ptr ds:[88B4h]	;@6BA95
	cmp	word ptr es:[si], 0	;@6BA99
	je	@@6	;@6BA9D
	mov	ax, word ptr es:[si]	;@6BA9F
	shl	ax, 1	;@6BAA2
	shl	ax, 1	;@6BAA4
	mov	di, ax	;@6BAA6
	mov	es, word ptr ds:[889Ch]	;@6BAA8
	test	byte ptr es:[di+1], 1	;@6BAAC
	jne	@@6	;@6BAB1
	push	di	;@6BAB3
	mov	bx, word ptr [bp-0Ah]	;@6BAB4
	mov	al, byte ptr [bx+9]	;@6BAB7
	mov	ah, 0	;@6BABA
	push	ax	;@6BABC
	mov	es, word ptr ds:[88B4h]	;@6BABD
	push	word ptr es:[si+2]	;@6BAC1
	db	9Ah, 20h, 0, 80h, 5	; lcall 0x580, 0x20	;@6BAC5
	push	ax	;@6BACA
	call	NARROW_REGISTER_HINT	;@6BACB
@@6:	mov	es, word ptr ds:[88B4h]	;@6BACE
	cmp	word ptr es:[si+2], 0	;@6BAD2
	jne	@@7	;@6BAD7
	jmp	@@17	;@6BAD9
@@7:	mov	ax, word ptr es:[si+2]	;@6BADC
	shl	ax, 1	;@6BAE0
	shl	ax, 1	;@6BAE2
	mov	di, ax	;@6BAE4
	mov	es, word ptr ds:[889Ch]	;@6BAE6
	test	byte ptr es:[di+1], 1	;@6BAEA
	je	@@8	;@6BAEF
	jmp	@@17	;@6BAF1
@@8:	push	di	;@6BAF4
	mov	bx, word ptr [bp-0Ah]	;@6BAF5
	mov	al, byte ptr [bx+0Ah]	;@6BAF8
	mov	ah, 0	;@6BAFB
	push	ax	;@6BAFD
	mov	es, word ptr ds:[88B4h]	;@6BAFE
	push	word ptr es:[si]	;@6BB02
	db	9Ah, 20h, 0, 80h, 5	; lcall 0x580, 0x20	;@6BB05
	push	ax	;@6BB0A
	call	NARROW_REGISTER_HINT	;@6BB0B
	jmp	@@17	;@6BB0E
@@9:	mov	es, word ptr ds:[88B4h]	;@6BB11
	cmp	word ptr es:[si+2], 0	;@6BB15
	je	@@10	;@6BB1A
	mov	ax, word ptr es:[si+2]	;@6BB1C
	shl	ax, 1	;@6BB20
	shl	ax, 1	;@6BB22
	mov	di, ax	;@6BB24
	mov	es, word ptr ds:[889Ch]	;@6BB26
	test	byte ptr es:[di+1], 1	;@6BB2A
	jne	@@10	;@6BB2F
	push	di	;@6BB31
	mov	bx, word ptr [bp-0Ah]	;@6BB32
	mov	al, byte ptr [bx+0Ah]	;@6BB35
	mov	ah, 0	;@6BB38
	push	ax	;@6BB3A
	call	NARROW_REGISTER_HINT	;@6BB3B
@@10:	mov	es, word ptr ds:[88B4h]	;@6BB3E
	cmp	word ptr es:[si], 0	;@6BB42
	jne	@@11	;@6BB46
	jmp	@@17	;@6BB48
@@11:	mov	ax, word ptr es:[si]	;@6BB4B
	shl	ax, 1	;@6BB4E
	shl	ax, 1	;@6BB50
	mov	di, ax	;@6BB52
	mov	es, word ptr ds:[889Ch]	;@6BB54
	test	byte ptr es:[di+1], 1	;@6BB58
	je	@@12	;@6BB5D
	jmp	@@17	;@6BB5F
@@12:	push	di	;@6BB62
	mov	bx, word ptr [bp-0Ah]	;@6BB63
	mov	al, byte ptr [bx+9]	;@6BB66
	mov	ah, 0	;@6BB69
	push	ax	;@6BB6B
	call	NARROW_REGISTER_HINT	;@6BB6C
	mov	bx, word ptr [bp-0Ah]	;@6BB6F
	mov	ax, word ptr [bx+3]	;@6BB72
	and	ax, 100h	;@6BB75
	or	ax, 0	;@6BB78
	jne	@@13	;@6BB7B
	jmp	@@17	;@6BB7D
@@13:	mov	es, word ptr ds:[889Ch]	;@6BB80
	mov	al, byte ptr es:[di+3]	;@6BB84
	mov	ah, 0	;@6BB88
	shl	ax, 1	;@6BB8A
	mov	bx, ax	;@6BB8C
	mov	ax, word ptr [bx+4F9Ah]	;@6BB8E
	mov	word ptr [bp-8], ax	;@6BB92
	mov	al, byte ptr es:[si+3]	;@6BB95
	mov	ah, 0	;@6BB99
	shl	ax, 1	;@6BB9B
	mov	bx, ax	;@6BB9D
	mov	ax, word ptr [bx+4F9Ah]	;@6BB9F
	mov	word ptr [bp-6], ax	;@6BBA3
	mov	ax, word ptr ds:[537Eh]	;@6BBA6
	test	word ptr [bp-6], ax	;@6BBA9
	je	@@14	;@6BBAC
	mov	al, byte ptr es:[di]	;@6BBAE
	mov	ah, 0	;@6BBB1
	mov	dx, 13h	;@6BBB3
	imul	dx	;@6BBB6
	mov	bx, ax	;@6BBB8
	mov	ax, word ptr [bx+3FBBh]	;@6BBBA
	and	ax, 1	;@6BBBE
	or	ax, 0	;@6BBC1
	je	@@14	;@6BBC4
	mov	es, word ptr ds:[88B4h]	;@6BBC6
	mov	bx, word ptr es:[di]	;@6BBCA
	mov	es, word ptr ds:[888Ah]	;@6BBCD
	test	byte ptr es:[bx+0Eh], 2	;@6BBD1
	je	@@14	;@6BBD6
	mov	es, word ptr ds:[88B4h]	;@6BBD8
	mov	bx, word ptr es:[di]	;@6BBDC
	mov	es, word ptr ds:[888Ah]	;@6BBDF
	mov	cl, byte ptr es:[bx+7]	;@6BBE3
	mov	ax, 1	;@6BBE7
	shl	ax, cl	;@6BBEA
	test	word ptr ds:[5380h], ax	;@6BBEC
	je	@@17	;@6BBF0
@@14:	push	word ptr [bp-6]	;@6BBF2
	mov	es, word ptr ds:[88B4h]	;@6BBF5
	push	word ptr es:[si+2]	;@6BBF9
	db	9Ah, 25h, 0, 0D8h, 4	; lcall 0x4d8, 0x25	;@6BBFD
	or	ax, ax	;@6BC02
	jne	@@17	;@6BC04
	cmp	word ptr [bp-6], 0	;@6BC06
	je	@@17	;@6BC0A
	mov	ax, word ptr [bp-8]	;@6BC0C
	and	ax, word ptr [bp-6]	;@6BC0F
	cmp	ax, word ptr [bp-6]	;@6BC12
	jne	@@17	;@6BC15
	mov	es, word ptr ds:[88B4h]	;@6BC17
	mov	ax, word ptr es:[si]	;@6BC1B
	cmp	ax, word ptr es:[si+2]	;@6BC1E
	ja	@@15	;@6BC22
	push	word ptr [bp-6]	;@6BC24
	push	word ptr es:[si+2]	;@6BC27
	call	TREE_USES_REGISTER_MASK	;@6BC2B
	or	ax, ax	;@6BC2E
	jne	@@17	;@6BC30
@@15:	push	di	;@6BC32
	mov	es, word ptr ds:[889Ch]	;@6BC33
	mov	al, byte ptr es:[si+3]	;@6BC37
	mov	ah, 0	;@6BC3B
	push	ax	;@6BC3D
@@16:	call	NARROW_REGISTER_HINT	;@6BC3E
@@17:	dec	word ptr [bp-2]	;@6BC41
	sub	si, 4	;@6BC44
@@18:	cmp	word ptr [bp-2], 0	;@6BC47
	je	@@19	;@6BC4B
	jmp	@@1	;@6BC4D
@@19:	pop	di	;@6BC50
	pop	si	;@6BC51
	mov	sp, bp	;@6BC52
	pop	bp	;@6BC54
	dec	bp	;@6BC55
	ret	2	;@6BC56
NARROW_REGISTER_HINT:	inc	bp	;@6BC59
	push	bp	;@6BC5A
	mov	bp, sp	;@6BC5B
	dec	sp	;@6BC5D
	dec	sp	;@6BC5E
	push	si	;@6BC5F
	push	di	;@6BC60
	mov	si, word ptr [bp+6]	;@6BC61
	mov	dx, word ptr [bp+4]	;@6BC64
	mov	es, word ptr ds:[889Ch]	;@6BC67
	cmp	byte ptr es:[si+3], 0	;@6BC6B
	je	@@1	;@6BC70
	mov	al, byte ptr es:[si+3]	;@6BC72
	mov	ah, 0	;@6BC76
	shl	ax, 1	;@6BC78
	mov	bx, ax	;@6BC7A
	mov	ax, word ptr [bx+4F9Ah]	;@6BC7C
	mov	word ptr [bp-2], ax	;@6BC80
	mov	bx, dx	;@6BC83
	shl	bx, 1	;@6BC85
	mov	di, word ptr [bx+4F9Ah]	;@6BC87
	mov	ax, di	;@6BC8B
	and	ax, word ptr [bp-2]	;@6BC8D
	cmp	ax, di	;@6BC90
	jne	@@2	;@6BC92
	mov	es, word ptr ds:[889Ch]	;@6BC94
	mov	al, byte ptr es:[si+3]	;@6BC98
	mov	ah, 0	;@6BC9C
	mov	bx, ax	;@6BC9E
	mov	al, byte ptr [bx+4FDCh]	;@6BCA0
	mov	bx, dx	;@6BCA4
	cmp	al, byte ptr [bx+4FDCh]	;@6BCA6
	jne	@@2	;@6BCAA
@@1:	mov	es, word ptr ds:[889Ch]	;@6BCAC
	mov	al, dl	;@6BCB0
	mov	byte ptr es:[si+3], al	;@6BCB2
@@2:	pop	di	;@6BCB6
	pop	si	;@6BCB7
	mov	sp, bp	;@6BCB8
	pop	bp	;@6BCBA
	dec	bp	;@6BCBB
	ret	4	;@6BCBC
ALLOCATE_BLOCK_REGISTERS:	inc	bp	;@6BCBF
	push	bp	;@6BCC0
	mov	bp, sp	;@6BCC1
	sub	sp, 0Ch	;@6BCC3
	push	si	;@6BCC6
	push	di	;@6BCC7
	mov	bx, word ptr [bp+4]	;@6BCC8
	mov	es, word ptr ds:[8870h]	;@6BCCB
	mov	ax, word ptr es:[bx+6]	;@6BCCF
	mov	word ptr [bp-2], ax	;@6BCD3
	mov	ax, word ptr es:[bx+4]	;@6BCD6
	mov	word ptr ds:[8938h], ax	;@6BCDA
	shl	ax, 1	;@6BCDD
	shl	ax, 1	;@6BCDF
	mov	si, ax	;@6BCE1
	mov	word ptr ds:[893Ah], 0	;@6BCE3
	jmp	@@41	;@6BCE9
@@1:	mov	es, word ptr ds:[889Ch]	;@6BCEC
	mov	al, byte ptr es:[si]	;@6BCF0
	mov	ah, 0	;@6BCF3
	mov	dx, 13h	;@6BCF5
	imul	dx	;@6BCF8
	add	ax, 3FB8h	;@6BCFA
	mov	word ptr [bp-0Ah], ax	;@6BCFD
	push	si	;@6BD00
	db	9Ah, 57h, 0, 0D8h, 4	; lcall 0x4d8, 0x57	;@6BD01
	or	ax, ax	;@6BD06
	je	@@2	;@6BD08
	mov	es, word ptr ds:[88B4h]	;@6BD0A
	push	word ptr es:[si]	;@6BD0E
	call	COUNT_REGISTER_USES	;@6BD11
	mov	es, word ptr ds:[88B4h]	;@6BD14
	push	word ptr es:[si+2]	;@6BD18
	call	COUNT_REGISTER_USES	;@6BD1C
@@2:	mov	es, word ptr ds:[889Ch]	;@6BD1F
	test	byte ptr es:[si+1], 41h	;@6BD23
	je	@@3	;@6BD28
	jmp	@@40	;@6BD2A
@@3:	mov	byte ptr ds:[8974h], 0FFh	;@6BD2D
	mov	bx, word ptr [bp-0Ah]	;@6BD32
	mov	ax, word ptr [bx+3]	;@6BD35
	and	ax, 29h	;@6BD38
	or	ax, 0	;@6BD3B
	jne	@@8	;@6BD3E
	mov	es, word ptr ds:[889Ch]	;@6BD40
	cmp	byte ptr es:[si], 2	;@6BD44
	jne	@@4	;@6BD48
	mov	es, word ptr ds:[88B4h]	;@6BD4A
	cmp	word ptr es:[si+2], 0	;@6BD4E
	jne	@@8	;@6BD53
@@4:	cmp	word ptr [bp-2], 1	;@6BD55
	jbe	@@5	;@6BD59
	push	si	;@6BD5B
	db	9Ah, 3Eh, 0, 0D8h, 4	; lcall 0x4d8, 0x3e	;@6BD5C
	or	ax, ax	;@6BD61
	jne	@@6	;@6BD63
@@5:	push	word ptr ds:[8938h]	;@6BD65
	xor	ax, ax	;@6BD69
	jmp	short @@7	;@6BD6B
@@6:	push	word ptr ds:[8938h]	;@6BD6D
	mov	ax, 1	;@6BD71
@@7:	push	ax	;@6BD74
	call	RESOLVE_PENDING_REGISTERS	;@6BD75
@@8:	mov	bx, word ptr [bp-0Ah]	;@6BD78
	mov	ax, word ptr [bx+3]	;@6BD7B
	and	ax, 2	;@6BD7E
	or	ax, 0	;@6BD81
	je	@@11	;@6BD84
	mov	es, word ptr ds:[889Ch]	;@6BD86
	mov	byte ptr es:[si+2], 0FFh	;@6BD8A
	mov	ax, word ptr [bx+3]	;@6BD8F
	and	ax, 1	;@6BD92
	or	ax, 0	;@6BD95
	jne	@@9	;@6BD98
	push	si	;@6BD9A
	push	word ptr ds:[8938h]	;@6BD9B
	db	9Ah, 2Ah, 0, 0F0h, 4	; lcall 0x4f0, 0x2a	;@6BD9F
@@9:	mov	es, word ptr ds:[889Ch]	;@6BDA4
	mov	al, byte ptr es:[si+1]	;@6BDA8
	mov	ah, 0	;@6BDAC
	and	ax, 9	;@6BDAE
	cmp	ax, 8	;@6BDB1
	je	@@10	;@6BDB4
	jmp	@@40	;@6BDB6
@@10:	push	word ptr ds:[8938h]	;@6BDB9
	db	9Ah, 43h, 0, 0F0h, 4	; lcall 0x4f0, 0x43	;@6BDBD
	jmp	@@40	;@6BDC2
@@11:	mov	bx, word ptr [bp-0Ah]	;@6BDC5
	cmp	byte ptr [bx+0Ch], 0	;@6BDC8
	je	@@12	;@6BDCC
	mov	al, byte ptr [bx+0Ch]	;@6BDCE
	mov	ah, 0	;@6BDD1
	shl	ax, 1	;@6BDD3
	mov	bx, ax	;@6BDD5
	push	word ptr [bx+4FFDh]	;@6BDD7
	jmp	short @@14	;@6BDDB
@@12:	mov	es, word ptr ds:[889Ch]	;@6BDDD
	cmp	byte ptr es:[si], 5	;@6BDE1
	jne	@@13	;@6BDE5
	mov	es, word ptr ds:[88B4h]	;@6BDE7
	push	word ptr es:[si]	;@6BDEB
	jmp	short @@14	;@6BDEE
@@13:	mov	bx, word ptr [bp-0Ah]	;@6BDF0
	mov	ax, word ptr [bx+3]	;@6BDF3
	and	ax, 401h	;@6BDF6
	xor	dx, dx	;@6BDF9
	or	dx, dx	;@6BDFB
	jne	@@15	;@6BDFD
	cmp	ax, 401h	;@6BDFF
	jne	@@15	;@6BE02
	mov	es, word ptr ds:[88B4h]	;@6BE04
	push	word ptr es:[si+2]	;@6BE08
@@14:	call	ENSURE_REGISTERS_FREE	;@6BE0C
@@15:	mov	es, word ptr ds:[889Ch]	;@6BE0F
	test	byte ptr es:[si+1], 8	;@6BE13
	jne	@@22	;@6BE18
	cmp	byte ptr es:[si], 6	;@6BE1A
	jne	@@19	;@6BE1E
	jmp	short @@17	;@6BE20
@@16:	call	SPILL_REGISTER	;@6BE22
@@17:	mov	ax, word ptr ds:[891Fh]	;@6BE25
	cmp	ax, word ptr ds:[8921h]	;@6BE28
	jae	@@18	;@6BE2C
	mov	es, word ptr ds:[88B4h]	;@6BE2E
	mov	ax, word ptr ds:[893Ch]	;@6BE32
	and	ax, word ptr es:[si]	;@6BE35
	cmp	ax, word ptr es:[si]	;@6BE38
	jne	@@16	;@6BE3B
@@18:	push	word ptr ds:[8938h]	;@6BE3D
	db	9Ah, 34h, 0, 0F0h, 4	; lcall 0x4f0, 0x34	;@6BE41
	jmp	@@40	;@6BE46
@@19:	mov	es, word ptr ds:[889Ch]	;@6BE49
	cmp	byte ptr es:[si], 3	;@6BE4D
	jne	@@20	;@6BE51
	push	si	;@6BE53
	push	word ptr ds:[8938h]	;@6BE54
	db	9Ah, 2Ah, 0, 0F0h, 4	; lcall 0x4f0, 0x2a	;@6BE58
	jmp	@@40	;@6BE5D
@@20:	mov	bx, word ptr [bp-0Ah]	;@6BE60
	mov	ax, word ptr [bx+3]	;@6BE63
	and	ax, 100h	;@6BE66
	or	ax, 0	;@6BE69
	jne	@@21	;@6BE6C
	jmp	@@40	;@6BE6E
@@21:	mov	ax, 1	;@6BE71
	mov	cl, byte ptr ds:[8974h]	;@6BE74
	shl	ax, cl	;@6BE78
	mov	word ptr [bp-8], ax	;@6BE7A
	push	word ptr [bp-8]	;@6BE7D
	call	CLAIM_REGISTERS	;@6BE80
	mov	ax, word ptr [bp-8]	;@6BE83
	and	ax, word ptr ds:[8972h]	;@6BE86
	or	word ptr ds:[893Ch], ax	;@6BE8A
	jmp	@@40	;@6BE8E
@@22:	mov	es, word ptr ds:[889Ch]	;@6BE91
	cmp	byte ptr es:[si], 2	;@6BE95
	je	@@23	;@6BE99
	jmp	@@28	;@6BE9B
@@23:	mov	es, word ptr ds:[88B4h]	;@6BE9E
	cmp	word ptr es:[si+2], 0	;@6BEA2
	je	@@24	;@6BEA7
	mov	bx, word ptr es:[si+2]	;@6BEA9
	shl	bx, 1	;@6BEAD
	shl	bx, 1	;@6BEAF
	mov	es, word ptr ds:[889Ch]	;@6BEB1
	mov	al, byte ptr es:[bx+2]	;@6BEB5
	mov	byte ptr [bp-0Bh], al	;@6BEB9
	mov	es, word ptr ds:[88B4h]	;@6BEBC
	mov	ax, word ptr es:[si]	;@6BEC0
	shl	ax, 1	;@6BEC3
	shl	ax, 1	;@6BEC5
	mov	di, ax	;@6BEC7
	mov	al, byte ptr [bp-0Bh]	;@6BEC9
	push	ax	;@6BECC
	mov	es, word ptr ds:[889Ch]	;@6BECD
	mov	al, byte ptr es:[di]	;@6BED1
	mov	ah, 0	;@6BED4
	mov	dx, 13h	;@6BED6
	imul	dx	;@6BED9
	mov	bx, ax	;@6BEDB
	mov	al, byte ptr [bx+3FBFh]	;@6BEDD
	mov	ah, 0	;@6BEE1
	push	ax	;@6BEE3
	db	9Ah, 43h, 0, 0D8h, 4	; lcall 0x4d8, 0x43	;@6BEE4
	mov	es, word ptr ds:[889Ch]	;@6BEE9
	mov	byte ptr es:[si+3], al	;@6BEED
	mov	byte ptr es:[di+3], al	;@6BEF1
	mov	ax, 1	;@6BEF5
	mov	cl, byte ptr [bp-0Bh]	;@6BEF8
	shl	ax, cl	;@6BEFB
	mov	word ptr [bp-4], ax	;@6BEFD
@@24:	push	word ptr ds:[8938h]	;@6BF00
	xor	ax, ax	;@6BF04
	push	ax	;@6BF06
	call	RESOLVE_PENDING_REGISTERS	;@6BF07
	mov	es, word ptr ds:[88B4h]	;@6BF0A
	cmp	word ptr es:[si+2], 0	;@6BF0E
	jne	@@25	;@6BF13
	push	si	;@6BF15
	push	word ptr ds:[8938h]	;@6BF16
	db	9Ah, 2Ah, 0, 0F0h, 4	; lcall 0x4f0, 0x2a	;@6BF1A
@@25:	mov	es, word ptr ds:[88B4h]	;@6BF1F
	push	word ptr es:[si]	;@6BF23
	call	FIND_VALUE_REGISTER	;@6BF26
	mov	es, word ptr ds:[889Ch]	;@6BF29
	mov	byte ptr es:[si+2], al	;@6BF2D
	mov	es, word ptr ds:[88B4h]	;@6BF31
	cmp	word ptr es:[si+2], 0	;@6BF35
	jne	@@26	;@6BF3A
	jmp	@@40	;@6BF3C
@@26:	mov	es, word ptr ds:[889Ch]	;@6BF3F
	mov	al, byte ptr es:[si+2]	;@6BF43
	cmp	al, byte ptr [bp-0Bh]	;@6BF47
	jne	@@27	;@6BF4A
	jmp	@@40	;@6BF4C
@@27:	push	word ptr [bp-4]	;@6BF4F
	push	word ptr [bp-4]	;@6BF52
	call	PICK_FREE_REGISTER	;@6BF55
	mov	es, word ptr ds:[889Ch]	;@6BF58
	mov	byte ptr es:[si+2], al	;@6BF5C
	mov	al, 3	;@6BF60
	push	ax	;@6BF62
	mov	bx, word ptr [bp-0Ah]	;@6BF63
	mov	al, byte ptr [bx+0Bh]	;@6BF66
	mov	ah, 0	;@6BF69
	mov	bx, ax	;@6BF6B
	mov	al, byte ptr [bx+4FDCh]	;@6BF6D
	push	ax	;@6BF71
	mov	al, byte ptr es:[si+2]	;@6BF72
	push	ax	;@6BF76
	mov	es, word ptr ds:[88B4h]	;@6BF77
	push	word ptr es:[si]	;@6BF7B
	xor	ax, ax	;@6BF7E
	push	ax	;@6BF80
	call	RECORD_REGISTER_MOVE	;@6BF81
	jmp	@@40	;@6BF84
@@28:	mov	es, word ptr ds:[889Ch]	;@6BF87
	cmp	byte ptr es:[si], 3	;@6BF8B
	jne	@@31	;@6BF8F
	mov	di, si	;@6BF91
@@29:	mov	es, word ptr ds:[88B4h]	;@6BF93
	mov	ax, word ptr es:[di]	;@6BF97
	shl	ax, 1	;@6BF9A
	shl	ax, 1	;@6BF9C
	mov	di, ax	;@6BF9E
	mov	ax, word ptr es:[di]	;@6BFA0
	shl	ax, 1	;@6BFA3
	shl	ax, 1	;@6BFA5
	mov	di, ax	;@6BFA7
	mov	es, word ptr ds:[889Ch]	;@6BFA9
	cmp	byte ptr es:[di], 3	;@6BFAD
	je	@@29	;@6BFB1
	mov	al, byte ptr es:[di]	;@6BFB3
	mov	ah, 0	;@6BFB6
	mov	dx, 13h	;@6BFB8
	imul	dx	;@6BFBB
	mov	bx, ax	;@6BFBD
	mov	ax, word ptr [bx+3FBBh]	;@6BFBF
	and	ax, 2	;@6BFC3
	or	ax, 0	;@6BFC6
	je	@@30	;@6BFC9
	jmp	@@40	;@6BFCB
@@30:	mov	es, word ptr ds:[88B4h]	;@6BFCE
	mov	bx, word ptr es:[si]	;@6BFD2
	shl	bx, 1	;@6BFD5
	shl	bx, 1	;@6BFD7
	mov	es, word ptr ds:[889Ch]	;@6BFD9
	mov	al, byte ptr es:[bx+2]	;@6BFDD
	mov	byte ptr es:[si+2], al	;@6BFE1
	jmp	@@39	;@6BFE5
@@31:	mov	es, word ptr ds:[889Ch]	;@6BFE8
	cmp	byte ptr es:[si], 1Bh	;@6BFEC
	jne	@@32	;@6BFF0
	mov	al, byte ptr es:[si+3]	;@6BFF2
	mov	ah, 0	;@6BFF6
	and	ax, 3Fh	;@6BFF8
	cmp	ax, 15h	;@6BFFB
	jne	@@32	;@6BFFE
	mov	es, word ptr ds:[88B4h]	;@6C000
	cmp	word ptr es:[si+2], 0	;@6C004
	je	@@32	;@6C009
	mov	ax, 1000h	;@6C00B
	test	word ptr ds:[893Ch], ax	;@6C00E
	jne	@@32	;@6C012
	mov	bx, word ptr [bp-0Ah]	;@6C014
	mov	al, byte ptr [bx+0Bh]	;@6C017
	mov	ah, 0	;@6C01A
	shl	ax, 1	;@6C01C
	mov	bx, ax	;@6C01E
	mov	ax, word ptr [bx+4F9Ah]	;@6C020
	mov	word ptr [bp-6], ax	;@6C024
	push	word ptr [bp-6]	;@6C027
	push	word ptr [bp-6]	;@6C02A
	call	PICK_FREE_REGISTER	;@6C02D
	mov	es, word ptr ds:[889Ch]	;@6C030
	mov	byte ptr es:[si+2], al	;@6C034
	jmp	@@39	;@6C038
@@32:	mov	bx, word ptr [bp-0Ah]	;@6C03B
	cmp	byte ptr [bx+0Bh], 0	;@6C03E
	jne	@@33	;@6C042
	jmp	@@40	;@6C044
@@33:	mov	al, byte ptr [bx+0Bh]	;@6C047
	mov	ah, 0	;@6C04A
	shl	ax, 1	;@6C04C
	mov	bx, ax	;@6C04E
	mov	ax, word ptr [bx+4F9Ah]	;@6C050
	mov	word ptr [bp-6], ax	;@6C054
	mov	es, word ptr ds:[889Ch]	;@6C057
	test	byte ptr es:[si+3], 3Fh	;@6C05B
	je	@@34	;@6C060
	mov	al, byte ptr es:[si+3]	;@6C062
	mov	ah, 0	;@6C066
	and	ax, 3Fh	;@6C068
	shl	ax, 1	;@6C06B
	mov	bx, ax	;@6C06D
	mov	ax, word ptr [bx+4F9Ah]	;@6C06F
	jmp	short @@35	;@6C073
@@34:	mov	ax, word ptr [bp-6]	;@6C075
@@35:	mov	word ptr [bp-4], ax	;@6C078
	mov	ax, word ptr [bp-4]	;@6C07B
	and	ax, word ptr ds:[537Eh]	;@6C07E
	cmp	ax, word ptr [bp-4]	;@6C082
	jne	@@36	;@6C085
	mov	ax, word ptr [bp-6]	;@6C087
	test	word ptr [bp-4], ax	;@6C08A
	je	@@36	;@6C08D
	mov	es, word ptr ds:[889Ch]	;@6C08F
	mov	al, byte ptr es:[si+3]	;@6C093
	and	al, 3Fh	;@6C097
	dec	al	;@6C099
	mov	byte ptr es:[si+2], al	;@6C09B
	jmp	short @@40	;@6C09F
@@36:	mov	bx, word ptr [bp-0Ah]	;@6C0A1
	mov	ax, word ptr [bx+3]	;@6C0A4
	and	ax, 100h	;@6C0A7
	or	ax, 0	;@6C0AA
	je	@@38	;@6C0AD
	mov	ax, 1	;@6C0AF
	mov	cl, byte ptr ds:[8974h]	;@6C0B2
	shl	ax, cl	;@6C0B6
	test	word ptr [bp-6], ax	;@6C0B8
	je	@@37	;@6C0BB
	mov	es, word ptr ds:[889Ch]	;@6C0BD
	mov	al, byte ptr ds:[8974h]	;@6C0C1
	mov	byte ptr es:[si+2], al	;@6C0C4
	jmp	short @@39	;@6C0C8
@@37:	push	word ptr [bp-4]	;@6C0CA
	push	word ptr [bp-6]	;@6C0CD
	call	PICK_FREE_REGISTER	;@6C0D0
	mov	es, word ptr ds:[889Ch]	;@6C0D3
	mov	byte ptr es:[si+2], al	;@6C0D7
	jmp	short @@39	;@6C0DB
@@38:	push	word ptr [bp-4]	;@6C0DD
	push	word ptr [bp-6]	;@6C0E0
	call	PICK_FREE_REGISTER	;@6C0E3
	mov	es, word ptr ds:[889Ch]	;@6C0E6
	mov	byte ptr es:[si+2], al	;@6C0EA
@@39:	push	word ptr ds:[8938h]	;@6C0EE
	mov	es, word ptr ds:[889Ch]	;@6C0F2
	mov	al, byte ptr es:[si+2]	;@6C0F6
	push	ax	;@6C0FA
	call	ADD_LIVE_VALUE	;@6C0FB
@@40:	dec	word ptr [bp-2]	;@6C0FE
	add	si, 4	;@6C101
	inc	word ptr ds:[8938h]	;@6C104
@@41:	cmp	word ptr [bp-2], 0	;@6C108
	je	@@42	;@6C10C
	jmp	@@1	;@6C10E
@@42:	mov	bx, word ptr [bp+4]	;@6C111
	mov	es, word ptr ds:[8870h]	;@6C114
	test	word ptr es:[bx+1Ch], 8	;@6C118
	je	@@43	;@6C11E
	push	word ptr [bp+4]	;@6C120
	call	RESOLVE_PENDING_NEXT_BLOCK	;@6C123
@@43:	pop	di	;@6C126
	pop	si	;@6C127
	mov	sp, bp	;@6C128
	pop	bp	;@6C12A
	dec	bp	;@6C12B
	ret	2	;@6C12C
ENSURE_REGISTERS_FREE:	inc	bp	;@6C12F
	push	bp	;@6C130
	mov	bp, sp	;@6C131
	dec	sp	;@6C133
	dec	sp	;@6C134
	push	si	;@6C135
	mov	si, word ptr [bp+4]	;@6C136
	jmp	short @@2	;@6C139
@@1:	call	SPILL_REGISTER	;@6C13B
@@2:	mov	ax, word ptr ds:[891Fh]	;@6C13E
	cmp	ax, word ptr ds:[8921h]	;@6C141
	jae	@@3	;@6C145
	mov	ax, word ptr ds:[893Ch]	;@6C147
	and	ax, si	;@6C14A
	cmp	ax, si	;@6C14C
	jne	@@1	;@6C14E
@@3:	mov	ax, word ptr ds:[893Ch]	;@6C150
	mov	word ptr [bp-2], ax	;@6C153
	push	si	;@6C156
	call	CLAIM_REGISTERS	;@6C157
	mov	ax, word ptr [bp-2]	;@6C15A
	mov	word ptr ds:[893Ch], ax	;@6C15D
	pop	si	;@6C160
	mov	sp, bp	;@6C161
	pop	bp	;@6C163
	dec	bp	;@6C164
	ret	2	;@6C165
	push	bp	;@6C168
	mov	bp, sp	;@6C169
	push	si	;@6C16B
	push	di	;@6C16C
	mov	di, word ptr [bp+6]	;@6C16D
	or	di, di	;@6C170
	jne	@@4	;@6C172
	mov	al, 0FFh	;@6C174
	jmp	short @@6	;@6C176
@@4:	mov	ax, di	;@6C178
	shl	ax, 1	;@6C17A
	shl	ax, 1	;@6C17C
	mov	si, ax	;@6C17E
	mov	es, word ptr ds:[889Ch]	;@6C180
	test	byte ptr es:[si+1], 1	;@6C184
	je	@@5	;@6C189
	mov	al, 0FFh	;@6C18B
	jmp	short @@6	;@6C18D
@@5:	mov	es, word ptr ds:[889Ch]	;@6C18F
	mov	al, byte ptr es:[si+2]	;@6C193
@@6:	pop	di	;@6C197
	pop	si	;@6C198
	pop	bp	;@6C199
	retf	2	;@6C19A
RESOLVE_PENDING_REGISTERS:	inc	bp	;@6C19D
	push	bp	;@6C19E
	mov	bp, sp	;@6C19F
	sub	sp, 0Ch	;@6C1A1
	push	si	;@6C1A4
	push	di	;@6C1A5
	mov	ax, word ptr [bp+6]	;@6C1A6
	shl	ax, 1	;@6C1A9
	shl	ax, 1	;@6C1AB
	mov	word ptr [bp-8], ax	;@6C1AD
	mov	word ptr ds:[8976h], 0	;@6C1B0
	mov	byte ptr ds:[8936h], 0	;@6C1B6
	mov	word ptr ds:[8970h], 0	;@6C1BB
	mov	byte ptr ds:[8978h], 0	;@6C1C1
	push	word ptr [bp+6]	;@6C1C6
	push	word ptr [bp+4]	;@6C1C9
	call	ADD_NODE_REGISTER_REQUESTS	;@6C1CC
	cmp	word ptr ds:[8976h], 0	;@6C1CF
	jne	@@1	;@6C1D4
	jmp	@@31	;@6C1D6
@@1:	mov	al, byte ptr ds:[8936h]	;@6C1D9
	cbw	;@6C1DC
	cmp	ax, word ptr ds:[8976h]	;@6C1DD
	jne	@@2	;@6C1E1
	jmp	@@25	;@6C1E3
@@2:	cmp	word ptr ds:[8976h], 1	;@6C1E6
	jne	@@3	;@6C1EB
	push	word ptr ds:[8940h]	;@6C1ED
	mov	al, byte ptr ds:[8945h]	;@6C1F1
	cbw	;@6C1F4
	push	ax	;@6C1F5
	call	ACQUIRE_VALUE_REGISTER	;@6C1F6
	mov	byte ptr ds:[8942h], al	;@6C1F9
	jmp	@@25	;@6C1FC
@@3:	mov	al, byte ptr ds:[8978h]	;@6C1FF
	cbw	;@6C202
	cmp	ax, word ptr ds:[8976h]	;@6C203
	jl	@@6	;@6C207
	mov	word ptr [bp-6], 0	;@6C209
	mov	word ptr [bp-2], ds	;@6C20E
	mov	word ptr [bp-4], 8940h	;@6C211
	jmp	short @@5	;@6C216
@@4:	les	bx, dword ptr [bp-4]	;@6C218
	push	word ptr es:[bx]	;@6C21B
	mov	al, byte ptr es:[bx+5]	;@6C21E
	cbw	;@6C222
	push	ax	;@6C223
	call	ACQUIRE_VALUE_REGISTER	;@6C224
	les	bx, dword ptr [bp-4]	;@6C227
	mov	byte ptr es:[bx+2], al	;@6C22A
	add	word ptr [bp-4], 0Ch	;@6C22E
	inc	word ptr [bp-6]	;@6C232
@@5:	mov	ax, word ptr [bp-6]	;@6C235
	cmp	ax, word ptr ds:[8976h]	;@6C238
	jl	@@4	;@6C23C
	jmp	@@25	;@6C23E
@@6:	xor	di, di	;@6C241
	mov	word ptr [bp-6], 0	;@6C243
	mov	word ptr [bp-2], ds	;@6C248
	mov	word ptr [bp-4], 8940h	;@6C24B
	jmp	short @@9	;@6C250
@@7:	les	bx, dword ptr [bp-4]	;@6C252
	cmp	byte ptr es:[bx+2], 0FFh	;@6C255
	je	@@8	;@6C25A
	les	bx, dword ptr [bp-4]	;@6C25C
	mov	cl, byte ptr es:[bx+2]	;@6C25F
	mov	ax, 1	;@6C263
	shl	ax, cl	;@6C266
	test	word ptr es:[bx+6], ax	;@6C268
	jne	@@8	;@6C26C
	mov	ax, word ptr ds:[8970h]	;@6C26E
	test	word ptr es:[bx+6], ax	;@6C271
	jne	@@8	;@6C275
	push	word ptr es:[bx]	;@6C277
	mov	al, byte ptr es:[bx+5]	;@6C27A
	cbw	;@6C27E
	push	ax	;@6C27F
	call	ACQUIRE_VALUE_REGISTER	;@6C280
	les	bx, dword ptr [bp-4]	;@6C283
	mov	byte ptr es:[bx+2], al	;@6C286
	mov	cl, byte ptr es:[bx+2]	;@6C28A
	mov	ax, 1	;@6C28E
	shl	ax, cl	;@6C291
	mov	word ptr es:[bx+6], ax	;@6C293
	inc	byte ptr ds:[8936h]	;@6C297
	mov	di, 1	;@6C29B
@@8:	add	word ptr [bp-4], 0Ch	;@6C29E
	inc	word ptr [bp-6]	;@6C2A2
@@9:	mov	ax, word ptr [bp-6]	;@6C2A5
	cmp	ax, word ptr ds:[8976h]	;@6C2A8
	jl	@@7	;@6C2AC
	mov	al, byte ptr ds:[8936h]	;@6C2AE
	cbw	;@6C2B1
	push	ax	;@6C2B2
	mov	al, byte ptr ds:[8978h]	;@6C2B3
	cbw	;@6C2B6
	mov	dx, word ptr ds:[8976h]	;@6C2B7
	sub	dx, ax	;@6C2BB
	pop	ax	;@6C2BD
	cmp	ax, dx	;@6C2BE
	jne	@@10	;@6C2C0
	jmp	@@21	;@6C2C2
@@10:	or	di, di	;@6C2C5
	je	@@11	;@6C2C7
	jmp	@@6	;@6C2C9
@@11:	mov	word ptr [bp-6], 0	;@6C2CC
	mov	word ptr [bp-2], ds	;@6C2D1
	mov	word ptr [bp-4], 8940h	;@6C2D4
	jmp	@@19	;@6C2D9
@@12:	les	bx, dword ptr [bp-4]	;@6C2DC
	mov	cl, byte ptr es:[bx+2]	;@6C2DF
	mov	ax, 1	;@6C2E3
	shl	ax, cl	;@6C2E6
	test	word ptr es:[bx+6], ax	;@6C2E8
	je	@@13	;@6C2EC
	jmp	@@18	;@6C2EE
@@13:	mov	word ptr [bp-0Ah], ds	;@6C2F1
	mov	word ptr [bp-0Ch], 8940h	;@6C2F4
	xor	si, si	;@6C2F9
	jmp	short @@15	;@6C2FB
@@14:	add	word ptr [bp-0Ch], 0Ch	;@6C2FD
	inc	si	;@6C301
@@15:	les	bx, dword ptr [bp-4]	;@6C302
	mov	cl, byte ptr es:[bx+2]	;@6C305
	mov	ax, 1	;@6C309
	shl	ax, cl	;@6C30C
	les	bx, dword ptr [bp-0Ch]	;@6C30E
	test	word ptr es:[bx+6], ax	;@6C311
	jne	@@16	;@6C315
	cmp	si, word ptr ds:[8976h]	;@6C317
	jl	@@14	;@6C31B
@@16:	cmp	si, word ptr ds:[8976h]	;@6C31D
	jge	@@17	;@6C321
	mov	al, 6	;@6C323
	push	ax	;@6C325
	mov	al, 0	;@6C326
	push	ax	;@6C328
	les	bx, dword ptr [bp-0Ch]	;@6C329
	mov	al, byte ptr es:[bx+2]	;@6C32C
	push	ax	;@6C330
	les	bx, dword ptr [bp-4]	;@6C331
	push	word ptr es:[bx]	;@6C334
	les	bx, dword ptr [bp-0Ch]	;@6C337
	push	word ptr es:[bx]	;@6C33A
	call	RECORD_REGISTER_MOVE	;@6C33D
	les	bx, dword ptr [bp-0Ch]	;@6C340
	mov	al, byte ptr es:[bx+2]	;@6C343
	cbw	;@6C347
	mov	word ptr [bp-6], ax	;@6C348
	les	bx, dword ptr [bp-4]	;@6C34B
	mov	al, byte ptr es:[bx+2]	;@6C34E
	les	bx, dword ptr [bp-0Ch]	;@6C352
	mov	byte ptr es:[bx+2], al	;@6C355
	les	bx, dword ptr [bp-4]	;@6C359
	mov	al, byte ptr [bp-6]	;@6C35C
	mov	byte ptr es:[bx+2], al	;@6C35F
	inc	byte ptr ds:[8936h]	;@6C363
	les	bx, dword ptr [bp-0Ch]	;@6C367
	mov	cl, byte ptr es:[bx+2]	;@6C36A
	mov	ax, 1	;@6C36E
	shl	ax, cl	;@6C371
	test	word ptr es:[bx+6], ax	;@6C373
	je	@@20	;@6C377
	les	bx, dword ptr [bp-4]	;@6C379
	mov	cl, byte ptr es:[bx+2]	;@6C37C
	mov	ax, 1	;@6C380
	shl	ax, cl	;@6C383
	les	bx, dword ptr [bp-0Ch]	;@6C385
	test	word ptr es:[bx+6], ax	;@6C388
	jne	@@20	;@6C38C
	inc	byte ptr ds:[8936h]	;@6C38E
	jmp	short @@20	;@6C392
@@17:	mov	ax, 2	;@6C394
	push	ax	;@6C397
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@6C398
	inc	sp	;@6C39D
	inc	sp	;@6C39E
	jmp	short @@20	;@6C39F
@@18:	add	word ptr [bp-4], 0Ch	;@6C3A1
	inc	word ptr [bp-6]	;@6C3A5
@@19:	mov	ax, word ptr [bp-6]	;@6C3A8
	cmp	ax, word ptr ds:[8976h]	;@6C3AB
	jge	@@20	;@6C3AF
	jmp	@@12	;@6C3B1
@@20:	mov	al, byte ptr ds:[8936h]	;@6C3B4
	cbw	;@6C3B7
	push	ax	;@6C3B8
	mov	al, byte ptr ds:[8978h]	;@6C3B9
	cbw	;@6C3BC
	mov	dx, word ptr ds:[8976h]	;@6C3BD
	sub	dx, ax	;@6C3C1
	pop	ax	;@6C3C3
	cmp	ax, dx	;@6C3C4
	je	@@21	;@6C3C6
	jmp	@@6	;@6C3C8
@@21:	mov	word ptr [bp-6], 0	;@6C3CB
	mov	word ptr [bp-2], ds	;@6C3D0
	mov	word ptr [bp-4], 8940h	;@6C3D3
	jmp	short @@24	;@6C3D8
@@22:	les	bx, dword ptr [bp-4]	;@6C3DA
	cmp	byte ptr es:[bx+2], 0FFh	;@6C3DD
	jne	@@23	;@6C3E2
	push	word ptr es:[bx]	;@6C3E4
	mov	al, byte ptr es:[bx+5]	;@6C3E7
	cbw	;@6C3EB
	push	ax	;@6C3EC
	call	ACQUIRE_VALUE_REGISTER	;@6C3ED
	les	bx, dword ptr [bp-4]	;@6C3F0
	mov	byte ptr es:[bx+2], al	;@6C3F3
@@23:	add	word ptr [bp-4], 0Ch	;@6C3F7
	inc	word ptr [bp-6]	;@6C3FB
@@24:	mov	ax, word ptr [bp-6]	;@6C3FE
	cmp	ax, word ptr ds:[8976h]	;@6C401
	jl	@@22	;@6C405
@@25:	mov	word ptr [bp-2], ds	;@6C407
	mov	word ptr [bp-4], 8940h	;@6C40A
	jmp	short @@30	;@6C40F
@@26:	les	bx, dword ptr [bp-4]	;@6C411
	cmp	word ptr es:[bx+0Ah], 1	;@6C414
	jle	@@27	;@6C419
	push	word ptr es:[bx]	;@6C41B
	mov	al, byte ptr es:[bx+2]	;@6C41E
	push	ax	;@6C422
	call	ADD_LIVE_VALUE	;@6C423
	jmp	short @@28	;@6C426
@@27:	les	bx, dword ptr [bp-4]	;@6C428
	cmp	word ptr es:[bx+0Ah], 0	;@6C42B
	je	@@28	;@6C430
	mov	cl, byte ptr es:[bx+2]	;@6C432
	mov	ax, 1	;@6C436
	shl	ax, cl	;@6C439
	test	word ptr ds:[8972h], ax	;@6C43B
	je	@@28	;@6C43F
	mov	cl, byte ptr es:[bx+2]	;@6C441
	mov	ax, 1	;@6C445
	shl	ax, cl	;@6C448
	or	word ptr ds:[893Ch], ax	;@6C44A
@@28:	mov	es, word ptr ds:[88B4h]	;@6C44E
	mov	bx, word ptr [bp-8]	;@6C452
	mov	ax, word ptr es:[bx]	;@6C455
	les	bx, dword ptr [bp-4]	;@6C458
	cmp	ax, word ptr es:[bx]	;@6C45B
	jne	@@29	;@6C45E
	mov	al, byte ptr es:[bx+2]	;@6C460
	mov	byte ptr ds:[8974h], al	;@6C464
@@29:	add	word ptr [bp-4], 0Ch	;@6C467
	dec	word ptr ds:[8976h]	;@6C46B
@@30:	cmp	word ptr ds:[8976h], 0	;@6C46F
	jne	@@26	;@6C474
	mov	word ptr ds:[8970h], 0	;@6C476
@@31:	pop	di	;@6C47C
	pop	si	;@6C47D
	mov	sp, bp	;@6C47E
	pop	bp	;@6C480
	dec	bp	;@6C481
	ret	4	;@6C482
ADD_NODE_REGISTER_REQUESTS:	inc	bp	;@6C485
	push	bp	;@6C486
	mov	bp, sp	;@6C487
	sub	sp, 4	;@6C489
	push	si	;@6C48C
	push	di	;@6C48D
	mov	ax, word ptr [bp+6]	;@6C48E
	shl	ax, 1	;@6C491
	shl	ax, 1	;@6C493
	mov	si, ax	;@6C495
	mov	es, word ptr ds:[889Ch]	;@6C497
	mov	al, byte ptr es:[si]	;@6C49B
	mov	ah, 0	;@6C49E
	mov	dx, 13h	;@6C4A0
	imul	dx	;@6C4A3
	add	ax, 3FB8h	;@6C4A5
	mov	di, ax	;@6C4A8
	mov	ax, word ptr [di+3]	;@6C4AA
	and	ax, 20h	;@6C4AD
	or	ax, 0	;@6C4B0
	je	@@1	;@6C4B3
	jmp	@@7	;@6C4B5
@@1:	mov	ax, word ptr [di+3]	;@6C4B8
	and	ax, 9	;@6C4BB
	or	ax, 0	;@6C4BE
	je	@@4	;@6C4C1
	mov	ax, word ptr [di+3]	;@6C4C3
	and	ax, 2	;@6C4C6
	or	ax, 0	;@6C4C9
	je	@@2	;@6C4CC
	jmp	@@7	;@6C4CE
@@2:	mov	es, word ptr ds:[889Ch]	;@6C4D1
	test	byte ptr es:[si+3], 80h	;@6C4D5
	je	@@3	;@6C4DA
	cmp	word ptr [bp+4], 0	;@6C4DC
	jne	@@3	;@6C4E0
	push	word ptr [bp+6]	;@6C4E2
	xor	ax, ax	;@6C4E5
	push	ax	;@6C4E7
	call	ADD_REGISTER_REQUEST	;@6C4E8
	jmp	@@7	;@6C4EB
@@3:	mov	es, word ptr ds:[889Ch]	;@6C4EE
	test	byte ptr es:[si+1], 1	;@6C4F2
	jne	@@7	;@6C4F7
	push	word ptr [bp+6]	;@6C4F9
	xor	ax, ax	;@6C4FC
	push	ax	;@6C4FE
	call	ADD_REGISTER_REQUEST	;@6C4FF
	jmp	short @@7	;@6C502
@@4:	mov	es, word ptr ds:[889Ch]	;@6C504
	test	byte ptr es:[si+1], 1	;@6C508
	je	@@5	;@6C50D
	mov	al, byte ptr [di+9]	;@6C50F
	mov	ah, 0	;@6C512
	push	ax	;@6C514
	mov	es, word ptr ds:[88B4h]	;@6C515
	push	word ptr es:[si+2]	;@6C519
	db	9Ah, 20h, 0, 80h, 5	; lcall 0x580, 0x20	;@6C51D
	mov	word ptr [bp-2], ax	;@6C522
	mov	al, byte ptr [di+0Ah]	;@6C525
	mov	ah, 0	;@6C528
	push	ax	;@6C52A
	mov	es, word ptr ds:[88B4h]	;@6C52B
	push	word ptr es:[si]	;@6C52F
	db	9Ah, 20h, 0, 80h, 5	; lcall 0x580, 0x20	;@6C532
	jmp	short @@6	;@6C537
@@5:	mov	al, byte ptr [di+9]	;@6C539
	mov	ah, 0	;@6C53C
	mov	word ptr [bp-2], ax	;@6C53E
	mov	al, byte ptr [di+0Ah]	;@6C541
	mov	ah, 0	;@6C544
@@6:	mov	word ptr [bp-4], ax	;@6C546
	mov	es, word ptr ds:[88B4h]	;@6C549
	push	word ptr es:[si]	;@6C54D
	push	word ptr [bp+4]	;@6C550
	push	word ptr [bp-2]	;@6C553
	call	ADD_OPERAND_REQUEST	;@6C556
	mov	es, word ptr ds:[889Ch]	;@6C559
	cmp	byte ptr es:[si], 2	;@6C55D
	je	@@7	;@6C561
	mov	es, word ptr ds:[88B4h]	;@6C563
	push	word ptr es:[si+2]	;@6C567
	push	word ptr [bp+4]	;@6C56B
	push	word ptr [bp-4]	;@6C56E
	call	ADD_OPERAND_REQUEST	;@6C571
@@7:	pop	di	;@6C574
	pop	si	;@6C575
	mov	sp, bp	;@6C576
	pop	bp	;@6C578
	dec	bp	;@6C579
	ret	4	;@6C57A
ADD_OPERAND_REQUEST:	inc	bp	;@6C57D
	push	bp	;@6C57E
	mov	bp, sp	;@6C57F
	push	si	;@6C581
	push	di	;@6C582
	mov	si, word ptr [bp+8]	;@6C583
	or	si, si	;@6C586
	je	@@2	;@6C588
	mov	ax, si	;@6C58A
	shl	ax, 1	;@6C58C
	shl	ax, 1	;@6C58E
	mov	di, ax	;@6C590
	mov	es, word ptr ds:[889Ch]	;@6C592
	test	byte ptr es:[di+1], 1	;@6C596
	je	@@1	;@6C59B
	push	si	;@6C59D
	push	word ptr [bp+6]	;@6C59E
	call	ADD_NODE_REGISTER_REQUESTS	;@6C5A1
	jmp	short @@2	;@6C5A4
@@1:	mov	es, word ptr ds:[889Ch]	;@6C5A6
	mov	al, byte ptr es:[di]	;@6C5AA
	mov	ah, 0	;@6C5AD
	mov	dx, 13h	;@6C5AF
	imul	dx	;@6C5B2
	mov	bx, ax	;@6C5B4
	mov	ax, word ptr [bx+3FBBh]	;@6C5B6
	and	ax, 2	;@6C5BA
	or	ax, 0	;@6C5BD
	jne	@@2	;@6C5C0
	push	si	;@6C5C2
	push	word ptr [bp+4]	;@6C5C3
	call	ADD_REGISTER_REQUEST	;@6C5C6
@@2:	pop	di	;@6C5C9
	pop	si	;@6C5CA
	pop	bp	;@6C5CB
	dec	bp	;@6C5CC
	ret	6	;@6C5CD
PICK_FREE_REGISTER:	inc	bp	;@6C5D0
	push	bp	;@6C5D1
	mov	bp, sp	;@6C5D2
	dec	sp	;@6C5D4
	dec	sp	;@6C5D5
	push	si	;@6C5D6
	push	di	;@6C5D7
	mov	ax, word ptr [bp+4]	;@6C5D8
	test	word ptr [bp+6], ax	;@6C5DB
	je	@@1	;@6C5DE
	and	ax, word ptr [bp+6]	;@6C5E0
	mov	si, ax	;@6C5E3
	and	ax, word ptr ds:[8970h]	;@6C5E5
	cmp	ax, si	;@6C5E9
	je	@@1	;@6C5EB
	test	word ptr ds:[8972h], si	;@6C5ED
	je	@@1	;@6C5F1
	mov	word ptr [bp+4], si	;@6C5F3
@@1:	mov	byte ptr [bp-1], 0	;@6C5F6
	mov	ax, word ptr ds:[893Ch]	;@6C5FA
	and	ax, word ptr [bp+4]	;@6C5FD
	mov	di, ax	;@6C600
	or	di, di	;@6C602
	je	@@5	;@6C604
	mov	si, 1	;@6C606
	jmp	short @@4	;@6C609
@@2:	mov	ax, si	;@6C60B
	and	ax, di	;@6C60D
	cmp	ax, si	;@6C60F
	jne	@@3	;@6C611
	mov	al, byte ptr [bp-1]	;@6C613
	jmp	short @@6	;@6C616
@@3:	shl	si, 1	;@6C618
	inc	byte ptr [bp-1]	;@6C61A
@@4:	or	si, si	;@6C61D
	jne	@@2	;@6C61F
@@5:	call	SPILL_REGISTER	;@6C621
	jmp	@@1	;@6C624
@@6:	pop	di	;@6C626
	pop	si	;@6C627
	mov	sp, bp	;@6C628
	pop	bp	;@6C62A
	dec	bp	;@6C62B
	ret	4	;@6C62C
SPILL_REGISTER:	inc	bp	;@6C62F
	push	bp	;@6C630
	mov	bp, sp	;@6C631
	sub	sp, 4	;@6C633
	push	si	;@6C636
	push	di	;@6C637
	mov	si, word ptr ds:[891Fh]	;@6C638
	jmp	short @@2	;@6C63C
@@1:	add	si, 4	;@6C63E
@@2:	cmp	si, word ptr ds:[8921h]	;@6C641
	jae	@@3	;@6C645
	mov	es, word ptr ds:[88DCh]	;@6C647
	cmp	word ptr es:[si], 0	;@6C64B
	je	@@1	;@6C64F
@@3:	cmp	si, word ptr ds:[8921h]	;@6C651
	jb	@@4	;@6C655
	mov	ax, 2	;@6C657
	push	ax	;@6C65A
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@6C65B
	inc	sp	;@6C660
	inc	sp	;@6C661
@@4:	mov	ax, word ptr ds:[8938h]	;@6C662
	shl	ax, 1	;@6C665
	shl	ax, 1	;@6C667
	mov	di, ax	;@6C669
	mov	es, word ptr ds:[889Ch]	;@6C66B
	cmp	byte ptr es:[di], 94h	;@6C66F
	je	@@5	;@6C673
	cmp	byte ptr es:[di], 93h	;@6C675
	je	@@5	;@6C679
	jmp	@@7	;@6C67B
@@5:	mov	ax, word ptr ds:[8972h]	;@6C67E
	test	word ptr ds:[893Ch], ax	;@6C681
	je	@@6	;@6C685
	push	word ptr ds:[893Ch]	;@6C687
	push	word ptr ds:[893Ch]	;@6C68B
	call	PICK_FREE_REGISTER	;@6C68F
	mov	byte ptr [bp-3], al	;@6C692
	mov	es, word ptr ds:[88DCh]	;@6C695
	mov	ax, word ptr es:[si]	;@6C699
	shl	ax, 1	;@6C69C
	shl	ax, 1	;@6C69E
	mov	di, ax	;@6C6A0
	mov	es, word ptr ds:[889Ch]	;@6C6A2
	mov	al, byte ptr es:[di+3]	;@6C6A6
	mov	ah, 0	;@6C6AA
	and	ax, 3Fh	;@6C6AC
	mov	word ptr [bp-2], ax	;@6C6AF
	mov	es, word ptr ds:[88DCh]	;@6C6B2
	push	word ptr es:[si]	;@6C6B6
	call	FIND_VALUE_REGISTER	;@6C6B9
	mov	dx, 1	;@6C6BC
	mov	cl, al	;@6C6BF
	shl	dx, cl	;@6C6C1
	and	dx, word ptr ds:[8972h]	;@6C6C3
	or	word ptr ds:[893Ch], dx	;@6C6C7
	mov	al, 3	;@6C6CB
	push	ax	;@6C6CD
	mov	bx, word ptr [bp-2]	;@6C6CE
	mov	al, byte ptr [bx+4FDCh]	;@6C6D1
	push	ax	;@6C6D5
	mov	al, byte ptr [bp-3]	;@6C6D6
	push	ax	;@6C6D9
	mov	es, word ptr ds:[88DCh]	;@6C6DA
	push	word ptr es:[si]	;@6C6DE
	xor	ax, ax	;@6C6E1
	push	ax	;@6C6E3
	call	RECORD_REGISTER_MOVE	;@6C6E4
	mov	ax, 1	;@6C6E7
	mov	cl, byte ptr [bp-3]	;@6C6EA
	shl	ax, cl	;@6C6ED
	not	ax	;@6C6EF
	and	word ptr ds:[893Ch], ax	;@6C6F1
	jmp	short @@8	;@6C6F5
@@6:	mov	ax, 2	;@6C6F7
	push	ax	;@6C6FA
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@6C6FB
	inc	sp	;@6C700
	inc	sp	;@6C701
	jmp	short @@8	;@6C702
@@7:	mov	es, word ptr ds:[88DCh]	;@6C704
	push	word ptr es:[si]	;@6C708
	call	FIND_VALUE_REGISTER	;@6C70B
	mov	dx, 1	;@6C70E
	mov	cl, al	;@6C711
	shl	dx, cl	;@6C713
	and	dx, word ptr ds:[8972h]	;@6C715
	or	word ptr ds:[893Ch], dx	;@6C719
	mov	al, 1	;@6C71D
	push	ax	;@6C71F
	mov	al, 0	;@6C720
	push	ax	;@6C722
	mov	al, 0FFh	;@6C723
	push	ax	;@6C725
	mov	es, word ptr ds:[88DCh]	;@6C726
	push	word ptr es:[si]	;@6C72A
	xor	ax, ax	;@6C72D
	push	ax	;@6C72F
	call	RECORD_REGISTER_MOVE	;@6C730
	mov	ax, si	;@6C733
	add	ax, 4	;@6C735
	mov	word ptr ds:[891Fh], ax	;@6C738
@@8:	pop	di	;@6C73B
	pop	si	;@6C73C
	mov	sp, bp	;@6C73D
	pop	bp	;@6C73F
	dec	bp	;@6C740
	ret	;@6C741
RECORD_REGISTER_MOVE:	inc	bp	;@6C742
	push	bp	;@6C743
	mov	bp, sp	;@6C744
	push	si	;@6C746
	push	ds	;@6C747
	mov	ax, 8882h	;@6C748
	push	ax	;@6C74B
	mov	ax, 9	;@6C74C
	push	ax	;@6C74F
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@6C750
	mov	si, ax	;@6C755
	mov	es, word ptr ds:[8882h]	;@6C757
	mov	al, byte ptr [bp+0Ch]	;@6C75B
	mov	byte ptr es:[si], al	;@6C75E
	mov	ax, word ptr ds:[8938h]	;@6C761
	mov	word ptr es:[si+3], ax	;@6C764
	mov	al, byte ptr [bp+0Ah]	;@6C768
	mov	byte ptr es:[si+1], al	;@6C76B
	mov	al, byte ptr [bp+8]	;@6C76F
	mov	byte ptr es:[si+2], al	;@6C772
	mov	ax, word ptr [bp+6]	;@6C776
	mov	word ptr es:[si+5], ax	;@6C779
	mov	ax, word ptr [bp+4]	;@6C77D
	mov	word ptr es:[si+7], ax	;@6C780
	pop	si	;@6C784
	pop	bp	;@6C785
	dec	bp	;@6C786
	ret	0Ah	;@6C787
ADD_REGISTER_REQUEST:	inc	bp	;@6C78A
	push	bp	;@6C78B
	mov	bp, sp	;@6C78C
	sub	sp, 4	;@6C78E
	push	si	;@6C791
	push	di	;@6C792
	mov	word ptr [bp-4], 0	;@6C793
	xor	di, di	;@6C798
@@1:	cmp	di, word ptr ds:[8921h]	;@6C79A
	jb	@@5	;@6C79E
	mov	ax, word ptr ds:[8976h]	;@6C7A0
	mov	dx, 0Ch	;@6C7A3
	imul	dx	;@6C7A6
	add	ax, 8934h	;@6C7A8
	mov	si, ax	;@6C7AB
	jmp	short @@4	;@6C7AD
@@2:	mov	ax, word ptr [si]	;@6C7AF
	cmp	ax, word ptr [bp+6]	;@6C7B1
	jne	@@3	;@6C7B4
	dec	word ptr [si+0Ah]	;@6C7B6
	jmp	@@14	;@6C7B9
@@3:	sub	si, 0Ch	;@6C7BC
@@4:	cmp	si, 8940h	;@6C7BF
	jae	@@2	;@6C7C3
	jmp	short @@10	;@6C7C5
@@5:	mov	es, word ptr ds:[88DCh]	;@6C7C7
	mov	ax, word ptr es:[di]	;@6C7CB
	cmp	ax, word ptr [bp+6]	;@6C7CE
	jne	@@9	;@6C7D1
	mov	ax, word ptr ds:[8976h]	;@6C7D3
	mov	dx, 0Ch	;@6C7D6
	imul	dx	;@6C7D9
	add	ax, 8934h	;@6C7DB
	mov	si, ax	;@6C7DE
	jmp	short @@8	;@6C7E0
@@6:	mov	ax, word ptr [si]	;@6C7E2
	cmp	ax, word ptr [bp+6]	;@6C7E4
	jne	@@7	;@6C7E7
	dec	word ptr [si+0Ah]	;@6C7E9
	jmp	@@14	;@6C7EC
@@7:	sub	si, 0Ch	;@6C7EF
@@8:	cmp	si, 8940h	;@6C7F2
	jae	@@6	;@6C7F6
	mov	es, word ptr ds:[88DCh]	;@6C7F8
	mov	ax, word ptr es:[di+2]	;@6C7FC
	mov	word ptr [bp-4], ax	;@6C800
	jmp	short @@10	;@6C803
@@9:	add	di, 4	;@6C805
	jmp	@@1	;@6C808
@@10:	mov	ax, word ptr ds:[8976h]	;@6C80A
	mov	dx, 0Ch	;@6C80D
	imul	dx	;@6C810
	add	ax, 8940h	;@6C812
	mov	si, ax	;@6C815
	inc	word ptr ds:[8976h]	;@6C817
	mov	ax, word ptr [bp+6]	;@6C81B
	mov	word ptr [si], ax	;@6C81E
	mov	bx, word ptr [bp+4]	;@6C820
	shl	bx, 1	;@6C823
	mov	ax, word ptr [bx+4F9Ah]	;@6C825
	mov	word ptr [si+6], ax	;@6C829
	mov	al, byte ptr [bp+4]	;@6C82C
	mov	byte ptr [si+4], al	;@6C82F
	mov	bx, word ptr [bp+6]	;@6C832
	shl	bx, 1	;@6C835
	shl	bx, 1	;@6C837
	mov	es, word ptr ds:[889Ch]	;@6C839
	mov	al, byte ptr es:[bx+3]	;@6C83D
	mov	ah, 0	;@6C841
	and	ax, 3Fh	;@6C843
	mov	word ptr [bp-2], ax	;@6C846
	mov	byte ptr [si+5], al	;@6C849
	mov	bx, word ptr [bp-2]	;@6C84C
	shl	bx, 1	;@6C84F
	mov	ax, word ptr [bx+4F9Ah]	;@6C851
	mov	word ptr [si+8], ax	;@6C855
	mov	ax, word ptr [bp-4]	;@6C858
	mov	word ptr [si+0Ah], ax	;@6C85B
	cmp	di, word ptr ds:[891Fh]	;@6C85E
	jae	@@11	;@6C862
	mov	al, 0FFh	;@6C864
	mov	byte ptr [si+3], al	;@6C866
	mov	byte ptr [si+2], al	;@6C869
	inc	byte ptr ds:[8978h]	;@6C86C
	jmp	short @@14	;@6C870
@@11:	push	word ptr [bp+6]	;@6C872
	call	FIND_VALUE_REGISTER	;@6C875
	mov	byte ptr [si+2], al	;@6C878
	mov	cl, byte ptr [si+2]	;@6C87B
	mov	ax, 1	;@6C87E
	shl	ax, cl	;@6C881
	or	word ptr ds:[8970h], ax	;@6C883
	mov	byte ptr [si+3], 0FFh	;@6C887
	cmp	di, word ptr ds:[8921h]	;@6C88B
	jae	@@13	;@6C88F
	mov	cl, byte ptr [si+2]	;@6C891
	mov	ax, 1	;@6C894
	shl	ax, cl	;@6C897
	test	word ptr [si+6], ax	;@6C899
	je	@@12	;@6C89C
	inc	byte ptr ds:[8936h]	;@6C89E
@@12:	sub	word ptr ds:[8921h], 4	;@6C8A2
	push	word ptr ds:[88DCh]	;@6C8A7
	push	di	;@6C8AB
	mov	ax, di	;@6C8AC
	add	ax, 4	;@6C8AE
	push	word ptr ds:[88DCh]	;@6C8B1
	push	ax	;@6C8B5
	mov	ax, word ptr ds:[8921h]	;@6C8B6
	sub	ax, di	;@6C8B9
	push	ax	;@6C8BB
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@6C8BC
	mov	word ptr ds:[88E2h], 0	;@6C8C1
	mov	ax, word ptr ds:[8921h]	;@6C8C7
	mov	word ptr ds:[88E0h], ax	;@6C8CA
	jmp	short @@14	;@6C8CD
@@13:	inc	byte ptr ds:[8936h]	;@6C8CF
@@14:	pop	di	;@6C8D3
	pop	si	;@6C8D4
	mov	sp, bp	;@6C8D5
	pop	bp	;@6C8D7
	dec	bp	;@6C8D8
	ret	4	;@6C8D9
ACQUIRE_VALUE_REGISTER:	inc	bp	;@6C8DC
	push	bp	;@6C8DD
	mov	bp, sp	;@6C8DE
	sub	sp, 8	;@6C8E0
	push	si	;@6C8E3
	push	di	;@6C8E4
	mov	di, word ptr ds:[8921h]	;@6C8E5
	jmp	@@8	;@6C8E9
@@1:	sub	di, 4	;@6C8EC
	mov	es, word ptr ds:[88DCh]	;@6C8EF
	mov	ax, word ptr es:[di]	;@6C8F3
	cmp	ax, word ptr [bp+6]	;@6C8F6
	je	@@2	;@6C8F9
	jmp	@@8	;@6C8FB
@@2:	cmp	di, word ptr ds:[891Fh]	;@6C8FE
	jae	@@6	;@6C902
@@3:	sub	word ptr ds:[891Fh], 4	;@6C904
	mov	es, word ptr ds:[88DCh]	;@6C909
	mov	bx, word ptr ds:[891Fh]	;@6C90D
	mov	bx, word ptr es:[bx]	;@6C911
	shl	bx, 1	;@6C914
	shl	bx, 1	;@6C916
	mov	es, word ptr ds:[889Ch]	;@6C918
	mov	al, byte ptr es:[bx+3]	;@6C91C
	mov	ah, 0	;@6C920
	and	ax, 3Fh	;@6C922
	shl	ax, 1	;@6C925
	mov	bx, ax	;@6C927
	mov	si, word ptr [bx+4F9Ah]	;@6C929
	test	word ptr ds:[893Ch], si	;@6C92D
	je	@@4	;@6C931
	push	si	;@6C933
	push	si	;@6C934
	call	PICK_FREE_REGISTER	;@6C935
	jmp	short @@5	;@6C938
@@4:	push	si	;@6C93A
	call	FREE_REGISTER_FROM	;@6C93B
@@5:	mov	byte ptr [bp-5], al	;@6C93E
	mov	al, 2	;@6C941
	push	ax	;@6C943
	mov	al, 0	;@6C944
	push	ax	;@6C946
	mov	al, byte ptr [bp-5]	;@6C947
	push	ax	;@6C94A
	mov	es, word ptr ds:[88DCh]	;@6C94B
	mov	bx, word ptr ds:[891Fh]	;@6C94F
	push	word ptr es:[bx]	;@6C953
	xor	ax, ax	;@6C956
	push	ax	;@6C958
	call	RECORD_REGISTER_MOVE	;@6C959
	mov	ax, 1	;@6C95C
	mov	cl, byte ptr [bp-5]	;@6C95F
	shl	ax, cl	;@6C962
	push	ax	;@6C964
	call	CLAIM_REGISTERS	;@6C965
	cmp	di, word ptr ds:[891Fh]	;@6C968
	jb	@@3	;@6C96C
	jmp	short @@7	;@6C96E
@@6:	push	word ptr [bp+6]	;@6C970
	call	FIND_VALUE_REGISTER	;@6C973
	mov	byte ptr [bp-5], al	;@6C976
@@7:	sub	word ptr ds:[8921h], 4	;@6C979
	push	word ptr ds:[88DCh]	;@6C97E
	push	di	;@6C982
	mov	ax, di	;@6C983
	add	ax, 4	;@6C985
	push	word ptr ds:[88DCh]	;@6C988
	push	ax	;@6C98C
	mov	ax, word ptr ds:[8921h]	;@6C98D
	sub	ax, di	;@6C990
	push	ax	;@6C992
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@6C993
	mov	word ptr ds:[88E2h], 0	;@6C998
	mov	ax, word ptr ds:[8921h]	;@6C99E
	mov	word ptr ds:[88E0h], ax	;@6C9A1
	jmp	@@12	;@6C9A4
@@8:	or	di, di	;@6C9A7
	je	@@9	;@6C9A9
	jmp	@@1	;@6C9AB
@@9:	mov	ax, word ptr [bp+6]	;@6C9AE
	shl	ax, 1	;@6C9B1
	shl	ax, 1	;@6C9B3
	mov	word ptr [bp-2], ax	;@6C9B5
	push	word ptr [bp+6]	;@6C9B8
	call	FIND_VALUE_REGISTER	;@6C9BB
	mov	byte ptr [bp-5], al	;@6C9BE
	cmp	byte ptr [bp-5], 0FFh	;@6C9C1
	jne	@@10	;@6C9C5
	jmp	@@12	;@6C9C7
@@10:	mov	bx, word ptr [bp-2]	;@6C9CA
	mov	es, word ptr ds:[889Ch]	;@6C9CD
	mov	al, byte ptr es:[bx+3]	;@6C9D1
	mov	ah, 0	;@6C9D5
	and	ax, 3Fh	;@6C9D7
	mov	word ptr [bp-4], ax	;@6C9DA
	mov	bx, word ptr [bp-4]	;@6C9DD
	shl	bx, 1	;@6C9E0
	mov	ax, word ptr [bx+4F9Ah]	;@6C9E2
	mov	word ptr [bp-8], ax	;@6C9E6
	mov	ax, 1	;@6C9E9
	mov	cl, byte ptr [bp-5]	;@6C9EC
	shl	ax, cl	;@6C9EF
	test	word ptr [bp-8], ax	;@6C9F1
	jne	@@12	;@6C9F4
	mov	ax, word ptr ds:[893Ch]	;@6C9F6
	test	word ptr [bp-8], ax	;@6C9F9
	jne	@@11	;@6C9FC
	mov	ax, 1	;@6C9FE
	shl	ax, cl	;@6CA01
	mov	bx, word ptr [bp+4]	;@6CA03
	shl	bx, 1	;@6CA06
	test	word ptr [bx+4F9Ah], ax	;@6CA08
	jne	@@12	;@6CA0C
@@11:	push	word ptr [bp-8]	;@6CA0E
	mov	bx, word ptr [bp+4]	;@6CA11
	shl	bx, 1	;@6CA14
	push	word ptr [bx+4F9Ah]	;@6CA16
	call	PICK_FREE_REGISTER	;@6CA1A
	mov	byte ptr [bp-6], al	;@6CA1D
	mov	al, 3	;@6CA20
	push	ax	;@6CA22
	mov	bx, word ptr [bp-4]	;@6CA23
	mov	al, byte ptr [bx+4FDCh]	;@6CA26
	push	ax	;@6CA2A
	mov	al, byte ptr [bp-6]	;@6CA2B
	push	ax	;@6CA2E
	push	word ptr [bp+6]	;@6CA2F
	xor	ax, ax	;@6CA32
	push	ax	;@6CA34
	call	RECORD_REGISTER_MOVE	;@6CA35
	mov	ax, 1	;@6CA38
	mov	cl, byte ptr [bp-5]	;@6CA3B
	shl	ax, cl	;@6CA3E
	and	ax, word ptr ds:[8972h]	;@6CA40
	or	word ptr ds:[893Ch], ax	;@6CA44
	mov	ax, 1	;@6CA48
	shl	ax, cl	;@6CA4B
	not	ax	;@6CA4D
	and	word ptr ds:[8970h], ax	;@6CA4F
	mov	ax, 1	;@6CA53
	mov	cl, byte ptr [bp-6]	;@6CA56
	shl	ax, cl	;@6CA59
	or	word ptr ds:[8970h], ax	;@6CA5B
	mov	ax, 1	;@6CA5F
	shl	ax, cl	;@6CA62
	push	ax	;@6CA64
	call	CLAIM_REGISTERS	;@6CA65
	mov	al, byte ptr [bp-6]	;@6CA68
	mov	byte ptr [bp-5], al	;@6CA6B
@@12:	mov	al, byte ptr [bp-5]	;@6CA6E
	pop	di	;@6CA71
	pop	si	;@6CA72
	mov	sp, bp	;@6CA73
	pop	bp	;@6CA75
	dec	bp	;@6CA76
	ret	4	;@6CA77
FREE_REGISTER_FROM:	inc	bp	;@6CA7A
	push	bp	;@6CA7B
	mov	bp, sp	;@6CA7C
	sub	sp, 0Ah	;@6CA7E
	push	si	;@6CA81
	push	di	;@6CA82
	mov	ax, word ptr ds:[891Fh]	;@6CA83
	add	ax, 4	;@6CA86
	mov	di, ax	;@6CA89
	jmp	@@3	;@6CA8B
@@1:	mov	es, word ptr ds:[88DCh]	;@6CA8E
	mov	ax, word ptr es:[di]	;@6CA92
	mov	word ptr [bp-8], ax	;@6CA95
	shl	ax, 1	;@6CA98
	shl	ax, 1	;@6CA9A
	mov	word ptr [bp-4], ax	;@6CA9C
	push	word ptr [bp-8]	;@6CA9F
	call	FIND_VALUE_REGISTER	;@6CAA2
	mov	byte ptr [bp-1], al	;@6CAA5
	mov	bx, word ptr [bp-4]	;@6CAA8
	mov	es, word ptr ds:[889Ch]	;@6CAAB
	mov	al, byte ptr es:[bx+3]	;@6CAAF
	mov	ah, 0	;@6CAB3
	and	ax, 3Fh	;@6CAB5
	mov	word ptr [bp-6], ax	;@6CAB8
	mov	bx, word ptr [bp-6]	;@6CABB
	shl	bx, 1	;@6CABE
	mov	ax, word ptr [bx+4F9Ah]	;@6CAC0
	mov	word ptr [bp-0Ah], ax	;@6CAC4
	mov	ax, 1	;@6CAC7
	mov	cl, byte ptr [bp-1]	;@6CACA
	shl	ax, cl	;@6CACD
	test	word ptr [bp+4], ax	;@6CACF
	je	@@2	;@6CAD2
	mov	ax, word ptr ds:[893Ch]	;@6CAD4
	test	word ptr [bp-0Ah], ax	;@6CAD7
	je	@@2	;@6CADA
	push	word ptr [bp-0Ah]	;@6CADC
	push	word ptr [bp-0Ah]	;@6CADF
	call	PICK_FREE_REGISTER	;@6CAE2
	mov	byte ptr [bp-2], al	;@6CAE5
	mov	al, 3	;@6CAE8
	push	ax	;@6CAEA
	mov	bx, word ptr [bp-6]	;@6CAEB
	mov	al, byte ptr [bx+4FDCh]	;@6CAEE
	push	ax	;@6CAF2
	mov	al, byte ptr [bp-2]	;@6CAF3
	push	ax	;@6CAF6
	push	word ptr [bp-8]	;@6CAF7
	xor	ax, ax	;@6CAFA
	push	ax	;@6CAFC
	call	RECORD_REGISTER_MOVE	;@6CAFD
	mov	ax, 1	;@6CB00
	mov	cl, byte ptr [bp-2]	;@6CB03
	shl	ax, cl	;@6CB06
	push	ax	;@6CB08
	call	CLAIM_REGISTERS	;@6CB09
	mov	ax, 1	;@6CB0C
	mov	cl, byte ptr [bp-1]	;@6CB0F
	shl	ax, cl	;@6CB12
	and	ax, word ptr ds:[8972h]	;@6CB14
	or	word ptr ds:[893Ch], ax	;@6CB18
	mov	al, byte ptr [bp-1]	;@6CB1C
	jmp	@@14	;@6CB1F
@@2:	add	di, 4	;@6CB22
@@3:	cmp	di, word ptr ds:[8921h]	;@6CB25
	jae	@@4	;@6CB29
	jmp	@@1	;@6CB2B
@@4:	mov	ax, word ptr ds:[891Fh]	;@6CB2E
	add	ax, 4	;@6CB31
	mov	di, ax	;@6CB34
	jmp	short @@7	;@6CB36
@@5:	mov	es, word ptr ds:[88DCh]	;@6CB38
	mov	ax, word ptr es:[di]	;@6CB3C
	mov	word ptr [bp-8], ax	;@6CB3F
	shl	ax, 1	;@6CB42
	shl	ax, 1	;@6CB44
	mov	word ptr [bp-4], ax	;@6CB46
	push	word ptr [bp-8]	;@6CB49
	call	FIND_VALUE_REGISTER	;@6CB4C
	mov	byte ptr [bp-1], al	;@6CB4F
	mov	ax, 1	;@6CB52
	mov	cl, byte ptr [bp-1]	;@6CB55
	shl	ax, cl	;@6CB58
	test	word ptr [bp+4], ax	;@6CB5A
	je	@@6	;@6CB5D
	push	word ptr ds:[893Ch]	;@6CB5F
	push	word ptr ds:[893Ch]	;@6CB63
	call	PICK_FREE_REGISTER	;@6CB67
	mov	byte ptr [bp-2], al	;@6CB6A
	mov	al, 3	;@6CB6D
	push	ax	;@6CB6F
	mov	al, 1	;@6CB70
	push	ax	;@6CB72
	mov	al, byte ptr [bp-2]	;@6CB73
	push	ax	;@6CB76
	push	word ptr [bp-8]	;@6CB77
	xor	ax, ax	;@6CB7A
	push	ax	;@6CB7C
	call	RECORD_REGISTER_MOVE	;@6CB7D
	mov	ax, 1	;@6CB80
	mov	cl, byte ptr [bp-2]	;@6CB83
	shl	ax, cl	;@6CB86
	push	ax	;@6CB88
	call	CLAIM_REGISTERS	;@6CB89
	mov	ax, 1	;@6CB8C
	mov	cl, byte ptr [bp-1]	;@6CB8F
	shl	ax, cl	;@6CB92
	and	ax, word ptr ds:[8972h]	;@6CB94
	or	word ptr ds:[893Ch], ax	;@6CB98
	mov	al, byte ptr [bp-1]	;@6CB9C
	jmp	@@14	;@6CB9F
@@6:	add	di, 4	;@6CBA2
@@7:	cmp	di, word ptr ds:[8921h]	;@6CBA5
	jb	@@5	;@6CBA9
	mov	ax, word ptr ds:[8976h]	;@6CBAB
	mov	dx, 0Ch	;@6CBAE
	imul	dx	;@6CBB1
	add	ax, 8934h	;@6CBB3
	mov	si, ax	;@6CBB6
	jmp	short @@10	;@6CBB8
@@8:	mov	cl, byte ptr [si+2]	;@6CBBA
	mov	ax, 1	;@6CBBD
	shl	ax, cl	;@6CBC0
	test	word ptr [bp+4], ax	;@6CBC2
	je	@@9	;@6CBC5
	mov	ax, word ptr ds:[893Ch]	;@6CBC7
	test	word ptr [si+6], ax	;@6CBCA
	je	@@9	;@6CBCD
	mov	al, byte ptr [si+2]	;@6CBCF
	mov	byte ptr [bp-1], al	;@6CBD2
	push	word ptr [si+6]	;@6CBD5
	push	word ptr [si+6]	;@6CBD8
	call	PICK_FREE_REGISTER	;@6CBDB
	mov	byte ptr [bp-2], al	;@6CBDE
	mov	al, 3	;@6CBE1
	push	ax	;@6CBE3
	mov	al, byte ptr [si+4]	;@6CBE4
	cbw	;@6CBE7
	mov	bx, ax	;@6CBE8
	mov	al, byte ptr [bx+4FDCh]	;@6CBEA
	push	ax	;@6CBEE
	mov	al, byte ptr [bp-2]	;@6CBEF
	push	ax	;@6CBF2
	push	word ptr [si]	;@6CBF3
	xor	ax, ax	;@6CBF5
	push	ax	;@6CBF7
	call	RECORD_REGISTER_MOVE	;@6CBF8
	mov	ax, 1	;@6CBFB
	mov	cl, byte ptr [bp-2]	;@6CBFE
	shl	ax, cl	;@6CC01
	push	ax	;@6CC03
	call	CLAIM_REGISTERS	;@6CC04
	mov	al, byte ptr [bp-2]	;@6CC07
	mov	byte ptr [si+2], al	;@6CC0A
	mov	ax, 1	;@6CC0D
	mov	cl, byte ptr [bp-1]	;@6CC10
	shl	ax, cl	;@6CC13
	and	ax, word ptr ds:[8972h]	;@6CC15
	or	word ptr ds:[893Ch], ax	;@6CC19
	mov	al, byte ptr [bp-1]	;@6CC1D
	jmp	@@14	;@6CC20
@@9:	sub	si, 0Ch	;@6CC23
@@10:	cmp	si, 8940h	;@6CC26
	jae	@@8	;@6CC2A
	mov	ax, word ptr ds:[8976h]	;@6CC2C
	mov	dx, 0Ch	;@6CC2F
	imul	dx	;@6CC32
	add	ax, 8934h	;@6CC34
	mov	si, ax	;@6CC37
	jmp	short @@13	;@6CC39
@@11:	mov	cl, byte ptr [si+2]	;@6CC3B
	mov	ax, 1	;@6CC3E
	shl	ax, cl	;@6CC41
	test	word ptr [bp+4], ax	;@6CC43
	je	@@12	;@6CC46
	mov	al, byte ptr [si+2]	;@6CC48
	mov	byte ptr [bp-1], al	;@6CC4B
	push	word ptr ds:[893Ch]	;@6CC4E
	push	word ptr ds:[893Ch]	;@6CC52
	call	PICK_FREE_REGISTER	;@6CC56
	mov	byte ptr [bp-2], al	;@6CC59
	mov	al, 3	;@6CC5C
	push	ax	;@6CC5E
	mov	al, byte ptr [si+4]	;@6CC5F
	cbw	;@6CC62
	mov	bx, ax	;@6CC63
	mov	al, byte ptr [bx+4FDCh]	;@6CC65
	push	ax	;@6CC69
	mov	al, byte ptr [bp-2]	;@6CC6A
	push	ax	;@6CC6D
	push	word ptr [si]	;@6CC6E
	xor	ax, ax	;@6CC70
	push	ax	;@6CC72
	call	RECORD_REGISTER_MOVE	;@6CC73
	mov	ax, 1	;@6CC76
	mov	cl, byte ptr [bp-2]	;@6CC79
	shl	ax, cl	;@6CC7C
	push	ax	;@6CC7E
	call	CLAIM_REGISTERS	;@6CC7F
	mov	al, byte ptr [bp-2]	;@6CC82
	mov	byte ptr [si+2], al	;@6CC85
	mov	ax, 1	;@6CC88
	mov	cl, byte ptr [bp-1]	;@6CC8B
	shl	ax, cl	;@6CC8E
	and	ax, word ptr ds:[8972h]	;@6CC90
	or	word ptr ds:[893Ch], ax	;@6CC94
	mov	al, byte ptr [bp-1]	;@6CC98
	jmp	short @@14	;@6CC9B
@@12:	sub	si, 0Ch	;@6CC9D
@@13:	cmp	si, 8940h	;@6CCA0
	jae	@@11	;@6CCA4
	mov	ax, 2	;@6CCA6
	push	ax	;@6CCA9
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@6CCAA
	inc	sp	;@6CCAF
	inc	sp	;@6CCB0
@@14:	pop	di	;@6CCB1
	pop	si	;@6CCB2
	mov	sp, bp	;@6CCB3
	pop	bp	;@6CCB5
	dec	bp	;@6CCB6
	ret	2	;@6CCB7
FIND_VALUE_REGISTER:	inc	bp	;@6CCBA
	push	bp	;@6CCBB
	mov	bp, sp	;@6CCBC
	push	si	;@6CCBE
	push	di	;@6CCBF
	mov	di, word ptr [bp+4]	;@6CCC0
	mov	si, word ptr ds:[8886h]	;@6CCC3
	jmp	short @@4	;@6CCC7
@@1:	sub	si, 9	;@6CCC9
	mov	es, word ptr ds:[8882h]	;@6CCCC
	cmp	word ptr es:[si+3], di	;@6CCD0
	jb	@@5	;@6CCD4
	mov	es, word ptr ds:[8882h]	;@6CCD6
	cmp	word ptr es:[si+5], di	;@6CCDA
	jne	@@3	;@6CCDE
	cmp	byte ptr es:[si], 6	;@6CCE0
	jne	@@2	;@6CCE4
	mov	di, word ptr es:[si+7]	;@6CCE6
	jmp	short @@4	;@6CCEA
@@2:	mov	es, word ptr ds:[8882h]	;@6CCEC
	mov	al, byte ptr es:[si+2]	;@6CCF0
	jmp	short @@6	;@6CCF4
@@3:	mov	es, word ptr ds:[8882h]	;@6CCF6
	cmp	byte ptr es:[si], 6	;@6CCFA
	jne	@@4	;@6CCFE
	cmp	word ptr es:[si+7], di	;@6CD00
	jne	@@4	;@6CD04
	mov	di, word ptr es:[si+5]	;@6CD06
@@4:	or	si, si	;@6CD0A
	jne	@@1	;@6CD0C
@@5:	mov	bx, di	;@6CD0E
	shl	bx, 1	;@6CD10
	shl	bx, 1	;@6CD12
	mov	es, word ptr ds:[889Ch]	;@6CD14
	mov	al, byte ptr es:[bx+2]	;@6CD18
@@6:	pop	di	;@6CD1C
	pop	si	;@6CD1D
	pop	bp	;@6CD1E
	dec	bp	;@6CD1F
	ret	2	;@6CD20
RESOLVE_PENDING_NEXT_BLOCK:	inc	bp	;@6CD23
	push	bp	;@6CD24
	mov	bp, sp	;@6CD25
	push	si	;@6CD27
	mov	si, word ptr [bp+4]	;@6CD28
	cmp	word ptr ds:[8921h], 0	;@6CD2B
	je	@@2	;@6CD30
	mov	es, word ptr ds:[8870h]	;@6CD32
	mov	si, word ptr es:[si+0Ch]	;@6CD36
	cmp	word ptr es:[si+6], 0	;@6CD3A
	jne	@@1	;@6CD3F
	mov	si, word ptr es:[si+0Ch]	;@6CD41
@@1:	mov	ax, word ptr ds:[8938h]	;@6CD45
	neg	ax	;@6CD48
	mov	word ptr ds:[8938h], ax	;@6CD4A
	mov	es, word ptr ds:[8870h]	;@6CD4D
	push	word ptr es:[si+4]	;@6CD51
	xor	ax, ax	;@6CD55
	push	ax	;@6CD57
	call	RESOLVE_PENDING_REGISTERS	;@6CD58
@@2:	pop	si	;@6CD5B
	pop	bp	;@6CD5C
	dec	bp	;@6CD5D
	ret	2	;@6CD5E
CLAIM_REGISTERS:	inc	bp	;@6CD61
	push	bp	;@6CD62
	mov	bp, sp	;@6CD63
	push	si	;@6CD65
	push	di	;@6CD66
	mov	di, word ptr [bp+4]	;@6CD67
	or	word ptr ds:[893Ah], di	;@6CD6A
	or	word ptr ds:[8919h], di	;@6CD6E
	mov	ax, di	;@6CD72
	not	ax	;@6CD74
	and	word ptr ds:[893Ch], ax	;@6CD76
	mov	si, word ptr ds:[893Eh]	;@6CD7A
	jmp	short @@2	;@6CD7E
@@1:	mov	es, word ptr ds:[8870h]	;@6CD80
	or	word ptr es:[si+4], di	;@6CD84
	mov	si, word ptr es:[si+10h]	;@6CD88
@@2:	or	si, si	;@6CD8C
	jne	@@1	;@6CD8E
	pop	di	;@6CD90
	pop	si	;@6CD91
	pop	bp	;@6CD92
	dec	bp	;@6CD93
	ret	2	;@6CD94
ADD_LIVE_VALUE:	inc	bp	;@6CD97
	push	bp	;@6CD98
	mov	bp, sp	;@6CD99
	push	si	;@6CD9B
	mov	ax, 1	;@6CD9C
	mov	cl, byte ptr [bp+4]	;@6CD9F
	shl	ax, cl	;@6CDA2
	push	ax	;@6CDA4
	call	CLAIM_REGISTERS	;@6CDA5
	push	ds	;@6CDA8
	mov	ax, 88DCh	;@6CDA9
	push	ax	;@6CDAC
	mov	ax, 4	;@6CDAD
	push	ax	;@6CDB0
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@6CDB1
	mov	si, ax	;@6CDB6
	mov	es, word ptr ds:[88DCh]	;@6CDB8
	mov	ax, word ptr [bp+6]	;@6CDBC
	mov	word ptr es:[si], ax	;@6CDBF
	mov	word ptr es:[si+2], 1	;@6CDC2
	mov	ax, si	;@6CDC8
	add	ax, 4	;@6CDCA
	mov	word ptr ds:[8921h], ax	;@6CDCD
	pop	si	;@6CDD0
	pop	bp	;@6CDD1
	dec	bp	;@6CDD2
	ret	4	;@6CDD3
	push	bp	;@6CDD6
	mov	bp, sp	;@6CDD7
	push	si	;@6CDD9
	mov	si, word ptr [bp+6]	;@6CDDA
	mov	dl, 0FFh	;@6CDDD
	jmp	short @@2	;@6CDDF
@@1:	inc	dl	;@6CDE1
	shr	si, 1	;@6CDE3
@@2:	or	si, si	;@6CDE5
	jne	@@1	;@6CDE7
	mov	al, dl	;@6CDE9
	pop	si	;@6CDEB
	pop	bp	;@6CDEC
	retf	2	;@6CDED
COUNT_REGISTER_USES:	inc	bp	;@6CDF0
	push	bp	;@6CDF1
	mov	bp, sp	;@6CDF2
	push	si	;@6CDF4
	push	di	;@6CDF5
	cmp	word ptr [bp+4], 0	;@6CDF6
	je	@@5	;@6CDFA
	mov	ax, word ptr [bp+4]	;@6CDFC
	shl	ax, 1	;@6CDFF
	shl	ax, 1	;@6CE01
	mov	di, ax	;@6CE03
	mov	es, word ptr ds:[889Ch]	;@6CE05
	cmp	byte ptr es:[di+2], 0FFh	;@6CE09
	je	@@4	;@6CE0E
	xor	si, si	;@6CE10
	jmp	short @@3	;@6CE12
@@1:	mov	es, word ptr ds:[88DCh]	;@6CE14
	mov	ax, word ptr es:[si]	;@6CE18
	cmp	ax, word ptr [bp+4]	;@6CE1B
	jne	@@2	;@6CE1E
	inc	word ptr es:[si+2]	;@6CE20
	jmp	short @@5	;@6CE24
@@2:	add	si, 4	;@6CE26
@@3:	cmp	si, word ptr ds:[8921h]	;@6CE29
	jb	@@1	;@6CE2D
	jmp	short @@5	;@6CE2F
@@4:	mov	es, word ptr ds:[889Ch]	;@6CE31
	mov	al, byte ptr es:[di]	;@6CE35
	mov	ah, 0	;@6CE38
	mov	dx, 13h	;@6CE3A
	imul	dx	;@6CE3D
	mov	bx, ax	;@6CE3F
	mov	ax, word ptr [bx+3FBBh]	;@6CE41
	and	ax, 29h	;@6CE45
	or	ax, 0	;@6CE48
	jne	@@5	;@6CE4B
	mov	es, word ptr ds:[88B4h]	;@6CE4D
	push	word ptr es:[di]	;@6CE51
	call	COUNT_REGISTER_USES	;@6CE54
	mov	es, word ptr ds:[88B4h]	;@6CE57
	push	word ptr es:[di+2]	;@6CE5B
	call	COUNT_REGISTER_USES	;@6CE5F
@@5:	pop	di	;@6CE62
	pop	si	;@6CE63
	pop	bp	;@6CE64
	dec	bp	;@6CE65
	ret	2	;@6CE66
O157	ends

G6CE69	segment byte public 'CODE'
	db	0C0h, 3, 0C8h, 2, 88h, 2, 2, 2, 0CEh, 0, 0A6h, 0, 86h, 0, 53h	;@6CE69
	db	0, 0DDh, 6, 0A7h, 6, 1Bh, 6, 4, 6, 80h, 5, 62h, 5, 1Fh, 5, 0C4h
	db	4, 5Bh, 0Bh, 13h, 0Fh, 0BEh, 0Eh, 1Eh, 0Eh, 0F5h, 0Ch, 0E0h, 0Ch
	db	56h, 11h, 7Fh, 10h, 74h, 15h, 6Dh, 14h, 0, 0, 0
G6CE69	ends

O158	segment para public 'CODE'
	assume	cs:O158
OPERAND_KIND_OPCODE_DELTA:	inc	bp	;@6CEA0
	push	bp	;@6CEA1
	mov	bp, sp	;@6CEA2
	push	si	;@6CEA4
	mov	bx, word ptr [bp+4]	;@6CEA5
	shl	bx, 1	;@6CEA8
	shl	bx, 1	;@6CEAA
	mov	es, word ptr ds:[889Ch]	;@6CEAC
	mov	al, byte ptr es:[bx]	;@6CEB0
	mov	ah, 0	;@6CEB3
	mov	dx, 13h	;@6CEB5
	imul	dx	;@6CEB8
	mov	bx, ax	;@6CEBA
	mov	al, byte ptr [bx+3FBFh]	;@6CEBC
	mov	ah, 0	;@6CEC0
	mov	si, ax	;@6CEC2
	cmp	si, 4	;@6CEC4
	jge	@@1	;@6CEC7
	xor	ax, ax	;@6CEC9
	jmp	short @@2	;@6CECB
@@1:	mov	ax, si	;@6CECD
	add	ax, 0FFFAh	;@6CECF
@@2:	pop	si	;@6CED2
	pop	bp	;@6CED3
	dec	bp	;@6CED4
	ret	2	;@6CED5
L6CED8:	push	bp	;@6CED8
	mov	bp, sp	;@6CED9
	push	si	;@6CEDB
	mov	si, word ptr [bp+6]	;@6CEDC
	cmp	si, 29h	;@6CEDF
	jl	@@1	;@6CEE2
	cmp	si, 2Bh	;@6CEE4
	jle	@@2	;@6CEE7
@@1:	cmp	si, 38h	;@6CEE9
	jl	@@3	;@6CEEC
	cmp	si, 3Ah	;@6CEEE
	jg	@@3	;@6CEF1
@@2:	mov	ax, si	;@6CEF3
	add	ax, 3	;@6CEF5
	jmp	short @@7	;@6CEF8
@@3:	cmp	si, 2Ch	;@6CEFA
	jl	@@4	;@6CEFD
	cmp	si, 2Eh	;@6CEFF
	jle	@@5	;@6CF02
@@4:	cmp	si, 3Bh	;@6CF04
	jl	@@6	;@6CF07
	cmp	si, 3Dh	;@6CF09
	jg	@@6	;@6CF0C
@@5:	mov	ax, si	;@6CF0E
	add	ax, 0FFFDh	;@6CF10
	jmp	short @@7	;@6CF13
@@6:	mov	ax, si	;@6CF15
@@7:	pop	si	;@6CF17
	pop	bp	;@6CF18
	retf	2	;@6CF19
	push	bp	;@6CF1C
	mov	bp, sp	;@6CF1D
	sub	sp, 4	;@6CF1F
	push	si	;@6CF22
	push	di	;@6CF23
	mov	di, word ptr [bp+8]	;@6CF24
	mov	si, word ptr [bp+6]	;@6CF27
	mov	bx, word ptr [bp+0Ah]	;@6CF2A
	mov	es, word ptr ds:[83A2h]	;@6CF2D
	mov	word ptr es:[bx+2], 0Bh	;@6CF31
	push	word ptr [bp+0Ah]	;@6CF37
	db	9Ah, 25h, 0, 80h, 5	; lcall 0x580, 0x25	;@6CF3A
	mov	word ptr [bp-2], ax	;@6CF3F
	cmp	si, di	;@6CF42
	jae	@@8	;@6CF44
	push	word ptr [bp-2]	;@6CF46
	push	cs	;@6CF49
	call	L6CED8	;@6CF4A
	mov	word ptr [bp-2], ax	;@6CF4D
	mov	word ptr [bp-4], di	;@6CF50
	mov	di, si	;@6CF53
	mov	si, word ptr [bp-4]	;@6CF55
@@8:	push	si	;@6CF58
	call	OPERAND_KIND_OPCODE_DELTA	;@6CF59
	mov	dx, word ptr [bp-2]	;@6CF5C
	add	dx, ax	;@6CF5F
	push	dx	;@6CF61
	mov	al, 0	;@6CF62
	push	ax	;@6CF64
	push	di	;@6CF65
	push	si	;@6CF66
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6CF67
	pop	di	;@6CF6C
	pop	si	;@6CF6D
	mov	sp, bp	;@6CF6E
	pop	bp	;@6CF70
	retf	6	;@6CF71
	push	bp	;@6CF74
	mov	bp, sp	;@6CF75
	push	si	;@6CF77
	mov	si, word ptr [bp+6]	;@6CF78
	push	si	;@6CF7B
	call	OPERAND_KIND_OPCODE_DELTA	;@6CF7C
	add	ax, 84h	;@6CF7F
	push	ax	;@6CF82
	mov	al, 0	;@6CF83
	push	ax	;@6CF85
	push	word ptr [bp+8]	;@6CF86
	push	si	;@6CF89
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6CF8A
	cmp	byte ptr ds:[1713h], 3	;@6CF8F
	jne	@@9	;@6CF94
	mov	ax, 8Fh	;@6CF96
	push	ax	;@6CF99
	mov	al, 2	;@6CF9A
	push	ax	;@6CF9C
	mov	ax, 8	;@6CF9D
	push	ax	;@6CFA0
	mov	al, 0	;@6CFA1
	push	ax	;@6CFA3
	xor	ax, ax	;@6CFA4
	push	ax	;@6CFA6
	push	ax	;@6CFA7
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6CFA8
	push	ax	;@6CFAD
	xor	ax, ax	;@6CFAE
	push	ax	;@6CFB0
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6CFB1
	mov	ax, 57h	;@6CFB6
	push	ax	;@6CFB9
	xor	ax, ax	;@6CFBA
	xor	dx, dx	;@6CFBC
	push	ax	;@6CFBE
	push	dx	;@6CFBF
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@6CFC0
	mov	ax, 0B7h	;@6CFC5
	push	ax	;@6CFC8
	mov	al, 0	;@6CFC9
	push	ax	;@6CFCB
	mov	ax, 8	;@6CFCC
	push	ax	;@6CFCF
	mov	al, 0	;@6CFD0
	push	ax	;@6CFD2
	xor	ax, ax	;@6CFD3
	push	ax	;@6CFD5
	push	ax	;@6CFD6
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6CFD7
	jmp	short @@10	;@6CFDC
@@9:	mov	ax, 8Fh	;@6CFDE
	push	ax	;@6CFE1
	mov	al, 2	;@6CFE2
	push	ax	;@6CFE4
	mov	ax, 3	;@6CFE5
	push	ax	;@6CFE8
	xor	ax, ax	;@6CFE9
	push	ax	;@6CFEB
	nop	;@6CFEC
	push	cs	;@6CFED
	call	L6D52F	;@6CFEE
	push	ax	;@6CFF1
	xor	ax, ax	;@6CFF2
	push	ax	;@6CFF4
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6CFF5
	mov	ax, 57h	;@6CFFA
	push	ax	;@6CFFD
	xor	ax, ax	;@6CFFE
	xor	dx, dx	;@6D000
	push	ax	;@6D002
	push	dx	;@6D003
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@6D004
	mov	ax, 0B7h	;@6D009
	push	ax	;@6D00C
	mov	al, 0	;@6D00D
	push	ax	;@6D00F
	mov	ax, 3	;@6D010
	push	ax	;@6D013
	xor	ax, ax	;@6D014
	push	ax	;@6D016
	nop	;@6D017
	push	cs	;@6D018
	call	L6D52F	;@6D019
@@10:	push	ax	;@6D01C
	xor	ax, ax	;@6D01D
	push	ax	;@6D01F
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6D020
	mov	ax, 0A9h	;@6D025
	push	ax	;@6D028
	xor	ax, ax	;@6D029
	xor	dx, dx	;@6D02B
	push	ax	;@6D02D
	push	dx	;@6D02E
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@6D02F
	pop	si	;@6D034
	pop	bp	;@6D035
	retf	4	;@6D036
	push	bp	;@6D039
	mov	bp, sp	;@6D03A
	dec	sp	;@6D03C
	dec	sp	;@6D03D
	push	si	;@6D03E
	mov	si, word ptr [bp+8]	;@6D03F
	push	si	;@6D042
	call	OPERAND_KIND_OPCODE_DELTA	;@6D043
	add	ax, 6Ch	;@6D046
	push	ax	;@6D049
	mov	al, 2	;@6D04A
	push	ax	;@6D04C
	push	si	;@6D04D
	push	word ptr [bp+6]	;@6D04E
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6D051
	mov	word ptr [bp-2], ax	;@6D056
	mov	ax, 57h	;@6D059
	push	ax	;@6D05C
	xor	ax, ax	;@6D05D
	xor	dx, dx	;@6D05F
	push	ax	;@6D061
	push	dx	;@6D062
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@6D063
	mov	ax, word ptr [bp-2]	;@6D068
	pop	si	;@6D06B
	mov	sp, bp	;@6D06C
	pop	bp	;@6D06E
	retf	4	;@6D06F
	push	bp	;@6D072
	mov	bp, sp	;@6D073
	sub	sp, 8	;@6D075
	push	si	;@6D078
	push	di	;@6D079
	mov	si, word ptr [bp+6]	;@6D07A
	mov	es, word ptr ds:[83A2h]	;@6D07D
	mov	ax, word ptr es:[si+2]	;@6D081
	add	ax, 61h	;@6D085
	mov	word ptr [bp-2], ax	;@6D088
	push	si	;@6D08B
	mov	ax, 1	;@6D08C
	push	ax	;@6D08F
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@6D090
	mov	word ptr [bp-4], dx	;@6D095
	mov	word ptr [bp-6], ax	;@6D098
	mov	es, word ptr ds:[83A2h]	;@6D09B
	push	word ptr es:[si+8]	;@6D09F
	call	dword ptr ds:[8380h]	;@6D0A3
	mov	word ptr [bp-8], ax	;@6D0A7
	mov	ax, 0ADh	;@6D0AA
	push	ax	;@6D0AD
	mov	ax, word ptr [bp-8]	;@6D0AE
	neg	ax	;@6D0B1
	xor	dx, dx	;@6D0B3
	push	dx	;@6D0B5
	push	ax	;@6D0B6
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@6D0B7
	mov	ax, 0B2h	;@6D0BC
	push	ax	;@6D0BF
	xor	ax, ax	;@6D0C0
	xor	dx, dx	;@6D0C2
	push	ax	;@6D0C4
	push	dx	;@6D0C5
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@6D0C6
	mov	di, ax	;@6D0CB
	mov	byte ptr ds:[8AD1h], 1	;@6D0CD
	push	word ptr [bp-2]	;@6D0D2
	mov	al, 2	;@6D0D5
	push	ax	;@6D0D7
	push	di	;@6D0D8
	push	word ptr [bp-6]	;@6D0D9
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6D0DC
	mov	di, ax	;@6D0E1
	mov	ax, 57h	;@6D0E3
	push	ax	;@6D0E6
	xor	ax, ax	;@6D0E7
	xor	dx, dx	;@6D0E9
	push	ax	;@6D0EB
	push	dx	;@6D0EC
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@6D0ED
	mov	ax, di	;@6D0F2
	pop	di	;@6D0F4
	pop	si	;@6D0F5
	mov	sp, bp	;@6D0F6
	pop	bp	;@6D0F8
	retf	2	;@6D0F9
	push	bp	;@6D0FC
	mov	bp, sp	;@6D0FD
	sub	sp, 8	;@6D0FF
	push	si	;@6D102
	push	di	;@6D103
	mov	si, word ptr [bp+8]	;@6D104
	mov	es, word ptr ds:[83A2h]	;@6D107
	mov	word ptr es:[si+2], 0Bh	;@6D10B
	push	si	;@6D111
	db	9Ah, 25h, 0, 80h, 5	; lcall 0x580, 0x25	;@6D112
	mov	word ptr [bp-8], ax	;@6D117
	push	si	;@6D11A
	call	dword ptr ds:[8348h]	;@6D11B
	mov	si, ax	;@6D11F
	mov	es, word ptr ds:[83A2h]	;@6D121
	mov	bx, word ptr es:[si+0Ch]	;@6D125
	push	word ptr es:[bx+0Ah]	;@6D129
	mov	ax, 1	;@6D12D
	push	ax	;@6D130
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@6D131
	mov	di, ax	;@6D136
	push	di	;@6D138
	call	OPERAND_KIND_OPCODE_DELTA	;@6D139
	add	ax, 67h	;@6D13C
	push	ax	;@6D13F
	mov	al, 0	;@6D140
	push	ax	;@6D142
	xor	ax, ax	;@6D143
	push	ax	;@6D145
	push	di	;@6D146
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6D147
	mov	di, ax	;@6D14C
	mov	ax, 8Ch	;@6D14E
	push	ax	;@6D151
	xor	ax, ax	;@6D152
	xor	dx, dx	;@6D154
	push	ax	;@6D156
	push	dx	;@6D157
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@6D158
	mov	word ptr [bp-4], ax	;@6D15D
	mov	ax, 8Bh	;@6D160
	push	ax	;@6D163
	xor	ax, ax	;@6D164
	xor	dx, dx	;@6D166
	push	ax	;@6D168
	push	dx	;@6D169
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@6D16A
	mov	word ptr [bp-6], ax	;@6D16F
	push	word ptr [bp-8]	;@6D172
	mov	al, 0	;@6D175
	push	ax	;@6D177
	push	word ptr [bp-4]	;@6D178
	push	word ptr [bp-6]	;@6D17B
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6D17E
	mov	word ptr [bp-4], ax	;@6D183
	mov	es, word ptr ds:[83A2h]	;@6D186
	push	word ptr es:[si+0Ah]	;@6D18A
	mov	ax, 1	;@6D18E
	push	ax	;@6D191
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@6D192
	mov	word ptr [bp-2], ax	;@6D197
	push	word ptr [bp-2]	;@6D19A
	call	OPERAND_KIND_OPCODE_DELTA	;@6D19D
	add	ax, 6Ch	;@6D1A0
	push	ax	;@6D1A3
	mov	al, 2	;@6D1A4
	push	ax	;@6D1A6
	push	word ptr [bp-2]	;@6D1A7
	push	word ptr [bp-4]	;@6D1AA
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@6D1AD
	mov	ax, di	;@6D1B2
	pop	di	;@6D1B4
	pop	si	;@6D1B5
	mov	sp, bp	;@6D1B6
	pop	bp	;@6D1B8
	retf	4	;@6D1B9
COMPARE_TEN_BYTES:	inc	bp	;@6D1BC
	push	bp	;@6D1BD
	mov	bp, sp	;@6D1BE
	push	si	;@6D1C0
	mov	si, 0Ah	;@6D1C1
	jmp	short @@3	;@6D1C4
@@1:	les	bx, dword ptr [bp+8]	;@6D1C6
	mov	al, byte ptr es:[bx]	;@6D1C9
	les	bx, dword ptr [bp+4]	;@6D1CC
	cmp	al, byte ptr es:[bx]	;@6D1CF
	je	@@2	;@6D1D2
	mov	ax, 1	;@6D1D4
	jmp	short @@4	;@6D1D7
@@2:	inc	word ptr [bp+8]	;@6D1D9
	inc	word ptr [bp+4]	;@6D1DC
@@3:	dec	si	;@6D1DF
	jge	@@1	;@6D1E0
	xor	ax, ax	;@6D1E2
@@4:	pop	si	;@6D1E4
	pop	bp	;@6D1E5
	dec	bp	;@6D1E6
	ret	8	;@6D1E7
	push	bp	;@6D1EA
	mov	bp, sp	;@6D1EB
	sub	sp, 2Eh	;@6D1ED
	push	si	;@6D1F0
	push	di	;@6D1F1
	mov	di, word ptr [bp+6]	;@6D1F2
	xor	ax, ax	;@6D1F5
	xor	dx, dx	;@6D1F7
	push	ax	;@6D1F9
	push	dx	;@6D1FA
	push	ss	;@6D1FB
	lea	ax, [bp-1Eh]	;@6D1FC
	push	ax	;@6D1FF
	db	9Ah, 71h, 1, 60h, 0	; lcall 0x60, 0x171	;@6D200
	push	word ptr ds:[83A2h]	;@6D205
	mov	ax, di	;@6D209
	add	ax, 0Ah	;@6D20B
	push	ax	;@6D20E
	push	ss	;@6D20F
	lea	ax, [bp-1Eh]	;@6D210
	push	ax	;@6D213
	call	COMPARE_TEN_BYTES	;@6D214
	or	ax, ax	;@6D217
	jne	@@5	;@6D219
	mov	ax, 8Ah	;@6D21B
	push	ax	;@6D21E
	xor	ax, ax	;@6D21F
	xor	dx, dx	;@6D221
	push	ax	;@6D223
	push	dx	;@6D224
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@6D225
	jmp	@@15	;@6D22A
@@5:	xor	ax, ax	;@6D22D
	mov	dx, 1	;@6D22F
	push	ax	;@6D232
	push	dx	;@6D233
	push	ss	;@6D234
	lea	ax, [bp-28h]	;@6D235
	push	ax	;@6D238
	db	9Ah, 71h, 1, 60h, 0	; lcall 0x60, 0x171	;@6D239
	push	word ptr ds:[83A2h]	;@6D23E
	mov	ax, di	;@6D242
	add	ax, 0Ah	;@6D244
	push	ax	;@6D247
	push	ss	;@6D248
	lea	ax, [bp-28h]	;@6D249
	push	ax	;@6D24C
	call	COMPARE_TEN_BYTES	;@6D24D
	or	ax, ax	;@6D250
	jne	@@6	;@6D252
	mov	ax, 8Bh	;@6D254
	push	ax	;@6D257
	xor	ax, ax	;@6D258
	xor	dx, dx	;@6D25A
	push	ax	;@6D25C
	push	dx	;@6D25D
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@6D25E
	jmp	@@15	;@6D263
@@6:	mov	es, word ptr ds:[83A2h]	;@6D266
	mov	ax, word ptr es:[di+2]	;@6D26A
	mov	word ptr [bp-2Eh], ax	;@6D26E
	push	ss	;@6D271
	lea	ax, [bp-0Ah]	;@6D272
	push	ax	;@6D275
	push	word ptr ds:[83A2h]	;@6D276
	mov	ax, di	;@6D27A
	add	ax, 0Ah	;@6D27C
	push	ax	;@6D27F
	mov	ax, 0Ah	;@6D280
	push	ax	;@6D283
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@6D284
	push	ss	;@6D289
	lea	ax, [bp-0Ah]	;@6D28A
	push	ax	;@6D28D
	db	9Ah, 8, 0, 58h, 0	; lcall 0x58, 8	;@6D28E
	push	ss	;@6D293
	lea	ax, [bp-0Ah]	;@6D294
	push	ax	;@6D297
	push	word ptr ds:[83A2h]	;@6D298
	mov	ax, di	;@6D29C
	add	ax, 0Ah	;@6D29E
	push	ax	;@6D2A1
	call	COMPARE_TEN_BYTES	;@6D2A2
	or	ax, ax	;@6D2A5
	jne	@@7	;@6D2A7
	mov	word ptr [bp-2Eh], 9	;@6D2A9
@@7:	push	ss	;@6D2AE
	lea	ax, [bp-14h]	;@6D2AF
	push	ax	;@6D2B2
	push	word ptr ds:[83A2h]	;@6D2B3
	mov	ax, di	;@6D2B7
	add	ax, 0Ah	;@6D2B9
	push	ax	;@6D2BC
	mov	ax, 0Ah	;@6D2BD
	push	ax	;@6D2C0
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@6D2C1
	mov	ax, word ptr [bp-2Eh]	;@6D2C6
	cmp	ax, 9	;@6D2C9
	je	@@8	;@6D2CC
	cmp	ax, 0Ah	;@6D2CE
	je	@@9	;@6D2D1
	cmp	ax, 0Bh	;@6D2D3
	je	@@10	;@6D2D6
	jmp	short @@11	;@6D2D8
@@8:	push	ss	;@6D2DA
	lea	ax, [bp-14h]	;@6D2DB
	push	ax	;@6D2DE
	push	ss	;@6D2DF
	lea	ax, [bp-0Ah]	;@6D2E0
	push	ax	;@6D2E3
	db	9Ah, 62h, 0, 58h, 0	; lcall 0x58, 0x62	;@6D2E4
	mov	word ptr [bp-2Ch], 4	;@6D2E9
	jmp	short @@11	;@6D2EE
@@9:	push	ss	;@6D2F0
	lea	ax, [bp-14h]	;@6D2F1
	push	ax	;@6D2F4
	push	ss	;@6D2F5
	lea	ax, [bp-0Ah]	;@6D2F6
	push	ax	;@6D2F9
	db	9Ah, 2Dh, 1, 58h, 0	; lcall 0x58, 0x12d	;@6D2FA
	mov	word ptr [bp-2Ch], 8	;@6D2FF
	jmp	short @@11	;@6D304
@@10:	push	ss	;@6D306
	lea	ax, [bp-0Ah]	;@6D307
	push	ax	;@6D30A
	push	word ptr ds:[83A2h]	;@6D30B
	mov	ax, di	;@6D30F
	add	ax, 0Ah	;@6D311
	push	ax	;@6D314
	mov	ax, 0Ah	;@6D315
	push	ax	;@6D318
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@6D319
	mov	word ptr [bp-2Ch], 0Ah	;@6D31E
@@11:	db	9Ah, 25h, 0, 0A8h, 4	; lcall 0x4a8, 0x25	;@6D323
	mov	word ptr [bp-2Ah], ax	;@6D328
	cmp	byte ptr ds:[1712h], 0	;@6D32B
	je	@@12	;@6D330
	test	word ptr [bp-2Ah], 1	;@6D332
	je	@@12	;@6D337
	mov	al, 0	;@6D339
	push	ax	;@6D33B
	db	9Ah, 2Ah, 0, 0A8h, 4	; lcall 0x4a8, 0x2a	;@6D33C
	inc	word ptr [bp-2Ah]	;@6D341
@@12:	xor	si, si	;@6D344
	jmp	short @@14	;@6D346
@@13:	mov	al, byte ptr [bp+si-0Ah]	;@6D348
	push	ax	;@6D34B
	db	9Ah, 2Ah, 0, 0A8h, 4	; lcall 0x4a8, 0x2a	;@6D34C
	inc	si	;@6D351
@@14:	cmp	si, word ptr [bp-2Ch]	;@6D352
	jl	@@13	;@6D355
	push	word ptr [bp-2Ah]	;@6D357
	db	9Ah, 20h, 0, 0A8h, 4	; lcall 0x4a8, 0x20	;@6D35A
	mov	word ptr [bp-2Ah], ax	;@6D35F
	mov	bx, word ptr [bp-2Eh]	;@6D362
	mov	al, byte ptr [bx+5040h]	;@6D365
	mov	ah, 0	;@6D369
	add	ax, 0Fh	;@6D36B
	push	ax	;@6D36E
	call	dword ptr ds:[8370h]	;@6D36F
	push	ax	;@6D373
	push	word ptr [bp-2Ah]	;@6D374
	mov	al, 0	;@6D377
	push	ax	;@6D379
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@6D37A
@@15:	pop	di	;@6D37F
	pop	si	;@6D380
	mov	sp, bp	;@6D381
	pop	bp	;@6D383
	retf	2	;@6D384
	push	bp	;@6D387
	mov	bp, sp	;@6D388
	sub	sp, 6	;@6D38A
	push	si	;@6D38D
	push	di	;@6D38E
	cmp	byte ptr ds:[8AD1h], 0	;@6D38F
	jne	@@16	;@6D394
	jmp	@@40	;@6D396
@@16:	xor	si, si	;@6D399
	mov	ax, word ptr ds:[88FCh]	;@6D39B
	jmp	@@39	;@6D39E
@@17:	mov	bx, word ptr [bp-2]	;@6D3A1
	mov	es, word ptr ds:[8870h]	;@6D3A4
	mov	ax, word ptr es:[bx+4]	;@6D3A8
	mov	word ptr [bp-4], ax	;@6D3AC
	shl	ax, 1	;@6D3AF
	shl	ax, 1	;@6D3B1
	mov	cx, ax	;@6D3B3
	mov	di, word ptr es:[bx+0Ah]	;@6D3B5
	mov	ax, word ptr es:[bx+6]	;@6D3B9
	mov	word ptr [bp-6], ax	;@6D3BD
	jmp	@@31	;@6D3C0
@@18:	mov	es, word ptr ds:[8882h]	;@6D3C3
	mov	al, byte ptr es:[di]	;@6D3C7
	mov	ah, 0	;@6D3CA
	cmp	ax, 1	;@6D3CC
	je	@@19	;@6D3CF
	cmp	ax, 2	;@6D3D1
	je	@@20	;@6D3D4
	jmp	short @@21	;@6D3D6
@@19:	dec	si	;@6D3D8
	dec	si	;@6D3D9
	jmp	short @@21	;@6D3DA
@@20:	inc	si	;@6D3DC
	inc	si	;@6D3DD
@@21:	add	di, 9	;@6D3DE
@@22:	cmp	di, word ptr ds:[8886h]	;@6D3E1
	jae	@@23	;@6D3E5
	mov	es, word ptr ds:[8882h]	;@6D3E7
	mov	ax, word ptr es:[di+3]	;@6D3EB
	cmp	ax, word ptr [bp-4]	;@6D3EF
	je	@@18	;@6D3F2
@@23:	mov	es, word ptr ds:[889Ch]	;@6D3F4
	mov	bx, cx	;@6D3F8
	mov	al, byte ptr es:[bx]	;@6D3FA
	mov	ah, 0	;@6D3FD
	cmp	ax, 94h	;@6D3FF
	je	@@26	;@6D402
	jg	@@24	;@6D404
	cmp	ax, 73h	;@6D406
	je	@@25	;@6D409
	cmp	ax, 7Fh	;@6D40B
	je	@@27	;@6D40E
	cmp	ax, 93h	;@6D410
	je	@@26	;@6D413
	jmp	short @@30	;@6D415
@@24:	cmp	ax, 0ADh	;@6D417
	je	@@28	;@6D41A
	cmp	ax, 0AEh	;@6D41C
	je	@@28	;@6D41F
	cmp	ax, 0B2h	;@6D421
	je	@@29	;@6D424
	jmp	short @@30	;@6D426
@@25:	mov	bx, cx	;@6D428
	mov	es, word ptr ds:[889Ch]	;@6D42A
	cmp	byte ptr es:[bx+2], 0FFh	;@6D42E
	jne	@@30	;@6D433
@@26:	dec	si	;@6D435
	dec	si	;@6D436
	jmp	short @@30	;@6D437
@@27:	inc	si	;@6D439
	inc	si	;@6D43A
	jmp	short @@30	;@6D43B
@@28:	mov	es, word ptr ds:[88B4h]	;@6D43D
	mov	bx, cx	;@6D441
	add	si, word ptr es:[bx]	;@6D443
	jmp	short @@30	;@6D446
@@29:	mov	ax, si	;@6D448
	cwd	;@6D44A
	mov	es, word ptr ds:[88B4h]	;@6D44B
	mov	bx, cx	;@6D44F
	mov	word ptr es:[bx+2], dx	;@6D451
	mov	word ptr es:[bx], ax	;@6D455
@@30:	add	cx, 4	;@6D458
	inc	word ptr [bp-4]	;@6D45B
	dec	word ptr [bp-6]	;@6D45E
@@31:	cmp	word ptr [bp-6], 0	;@6D461
	jbe	@@32	;@6D465
	jmp	@@22	;@6D467
@@32:	jmp	short @@37	;@6D46A
@@33:	mov	es, word ptr ds:[8882h]	;@6D46C
	mov	al, byte ptr es:[di]	;@6D470
	mov	ah, 0	;@6D473
	cmp	ax, 1	;@6D475
	je	@@34	;@6D478
	cmp	ax, 2	;@6D47A
	je	@@35	;@6D47D
	jmp	short @@36	;@6D47F
@@34:	dec	si	;@6D481
	dec	si	;@6D482
	jmp	short @@36	;@6D483
@@35:	inc	si	;@6D485
	inc	si	;@6D486
@@36:	add	di, 9	;@6D487
@@37:	cmp	di, word ptr ds:[8886h]	;@6D48A
	jae	@@38	;@6D48E
	mov	es, word ptr ds:[8882h]	;@6D490
	mov	ax, word ptr [bp-4]	;@6D494
	neg	ax	;@6D497
	cmp	word ptr es:[di+3], ax	;@6D499
	je	@@33	;@6D49D
@@38:	mov	bx, word ptr [bp-2]	;@6D49F
	mov	es, word ptr ds:[8870h]	;@6D4A2
	mov	ax, word ptr es:[bx+0Ch]	;@6D4A6
@@39:	mov	word ptr [bp-2], ax	;@6D4AA
	cmp	word ptr [bp-2], 0	;@6D4AD
	je	@@40	;@6D4B1
	jmp	@@17	;@6D4B3
@@40:	pop	di	;@6D4B6
	pop	si	;@6D4B7
	mov	sp, bp	;@6D4B8
	pop	bp	;@6D4BA
	retf	;@6D4BB
	push	bp	;@6D4BC
	mov	bp, sp	;@6D4BD
	mov	word ptr ds:[533Ah], 0FFFFh	;@6D4BF
	mov	word ptr ds:[533Ch], 0	;@6D4C5
	mov	word ptr ds:[5336h], 0FFFFh	;@6D4CB
	pop	bp	;@6D4D1
	retf	;@6D4D2
L6D4D3:	push	bp	;@6D4D3
	mov	bp, sp	;@6D4D4
	push	si	;@6D4D6
	cmp	word ptr ds:[533Ah], 0	;@6D4D7
	jge	@@1	;@6D4DC
	xor	ax, ax	;@6D4DE
	push	ax	;@6D4E0
	mov	al, 0Bh	;@6D4E1
	push	ax	;@6D4E3
	mov	al, 0	;@6D4E4
	push	ax	;@6D4E6
	db	9Ah, 2Ah, 0, 0E0h, 4	; lcall 0x4e0, 0x2a	;@6D4E7
	mov	si, ax	;@6D4EC
	mov	es, word ptr ds:[888Ah]	;@6D4EE
	or	byte ptr es:[si+0Eh], 4	;@6D4F2
	mov	word ptr es:[si+11h], 1	;@6D4F7
	jmp	short @@2	;@6D4FD
@@1:	mov	bx, word ptr ds:[533Ah]	;@6D4FF
	dec	word ptr ds:[533Ah]	;@6D503
	shl	bx, 1	;@6D507
	mov	ax, word ptr [bx-7398h]	;@6D509
@@2:	pop	si	;@6D50D
	pop	bp	;@6D50E
	retf	;@6D50F
L6D510:	push	bp	;@6D510
	mov	bp, sp	;@6D511
	cmp	word ptr ds:[533Ah], 63h	;@6D513
	jge	@@1	;@6D518
	inc	word ptr ds:[533Ah]	;@6D51A
	mov	bx, word ptr ds:[533Ah]	;@6D51E
	shl	bx, 1	;@6D522
	mov	ax, word ptr [bp+6]	;@6D524
	mov	word ptr [bx-7398h], ax	;@6D527
@@1:	pop	bp	;@6D52B
	retf	2	;@6D52C
L6D52F:	push	bp	;@6D52F
	mov	bp, sp	;@6D530
	cmp	word ptr ds:[533Ch], 0	;@6D532
	jne	@@1	;@6D537
	xor	ax, ax	;@6D539
	push	ax	;@6D53B
	mov	al, 3	;@6D53C
	push	ax	;@6D53E
	mov	al, 0	;@6D53F
	push	ax	;@6D541
	db	9Ah, 2Ah, 0, 0E0h, 4	; lcall 0x4e0, 0x2a	;@6D542
	mov	word ptr ds:[533Ch], ax	;@6D547
	mov	bx, word ptr ds:[533Ch]	;@6D54A
	mov	es, word ptr ds:[888Ah]	;@6D54E
	or	byte ptr es:[bx+0Eh], 4	;@6D552
	mov	word ptr es:[bx+11h], 1	;@6D557
@@1:	mov	bx, word ptr ds:[533Ch]	;@6D55D
	mov	es, word ptr ds:[888Ah]	;@6D561
	mov	al, byte ptr es:[bx+6]	;@6D565
	mov	ah, 0	;@6D569
	cmp	ax, word ptr [bp+8]	;@6D56B
	jge	@@2	;@6D56E
	mov	al, byte ptr [bp+8]	;@6D570
	mov	byte ptr es:[bx+6], al	;@6D573
@@2:	mov	bx, word ptr [bp+8]	;@6D577
	mov	al, byte ptr [bx+5040h]	;@6D57A
	mov	ah, 0	;@6D57E
	add	ax, 0Fh	;@6D580
	push	ax	;@6D583
	push	word ptr ds:[533Ch]	;@6D584
	push	word ptr [bp+6]	;@6D588
	db	9Ah, 25h, 0, 98h, 4	; lcall 0x498, 0x25	;@6D58B
	pop	bp	;@6D590
	retf	4	;@6D591
	push	bp	;@6D594
	mov	bp, sp	;@6D595
	push	si	;@6D597
	push	di	;@6D598
	mov	di, word ptr ds:[5334h]	;@6D599
	jmp	short @@4	;@6D59D
@@3:	push	ds	;@6D59F
	mov	ax, 8882h	;@6D5A0
	push	ax	;@6D5A3
	mov	ax, 9	;@6D5A4
	push	ax	;@6D5A7
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@6D5A8
	mov	si, ax	;@6D5AD
	mov	es, word ptr ds:[8882h]	;@6D5AF
	mov	byte ptr es:[si], 4	;@6D5B3
	mov	ax, word ptr [bp+6]	;@6D5B7
	mov	word ptr es:[si+3], ax	;@6D5BA
	mov	byte ptr es:[si+1], 0	;@6D5BE
	mov	byte ptr es:[si+2], 0	;@6D5C3
	mov	bx, di	;@6D5C8
	shl	bx, 1	;@6D5CA
	shl	bx, 1	;@6D5CC
	mov	ax, word ptr [bx-7528h]	;@6D5CE
	mov	word ptr es:[si+5], ax	;@6D5D2
	push	cs	;@6D5D6
	call	L6D4D3	;@6D5D7
	mov	es, word ptr ds:[8882h]	;@6D5DA
	mov	word ptr es:[si+7], ax	;@6D5DE
	mov	ax, word ptr es:[si+7]	;@6D5E2
	mov	bx, di	;@6D5E6
	shl	bx, 1	;@6D5E8
	shl	bx, 1	;@6D5EA
	mov	word ptr [bx-7526h], ax	;@6D5EC
	dec	di	;@6D5F0
@@4:	cmp	di, word ptr ds:[5338h]	;@6D5F1
	jg	@@3	;@6D5F5
	mov	ax, word ptr ds:[5334h]	;@6D5F7
	mov	word ptr ds:[5338h], ax	;@6D5FA
	pop	di	;@6D5FD
	pop	si	;@6D5FE
	pop	bp	;@6D5FF
	retf	2	;@6D600
L6D603:	push	bp	;@6D603
	mov	bp, sp	;@6D604
	push	si	;@6D606
	push	di	;@6D607
	mov	di, word ptr [bp+6]	;@6D608
	or	di, di	;@6D60B
	jne	@@1	;@6D60D
	jmp	short @@5	;@6D60F
@@1:	mov	ax, di	;@6D611
	shl	ax, 1	;@6D613
	shl	ax, 1	;@6D615
	mov	si, ax	;@6D617
	mov	es, word ptr ds:[889Ch]	;@6D619
	test	byte ptr es:[si+1], 40h	;@6D61D
	je	@@3	;@6D622
	jmp	short @@5	;@6D624
@@2:	mov	es, word ptr ds:[88B4h]	;@6D626
	mov	ax, word ptr es:[si+2]	;@6D62A
	shl	ax, 1	;@6D62E
	shl	ax, 1	;@6D630
	mov	si, ax	;@6D632
	mov	di, word ptr es:[si]	;@6D634
	mov	ax, di	;@6D637
	shl	ax, 1	;@6D639
	shl	ax, 1	;@6D63B
	mov	si, ax	;@6D63D
@@3:	mov	es, word ptr ds:[889Ch]	;@6D63F
	cmp	byte ptr es:[si], 3	;@6D643
	je	@@2	;@6D647
	test	byte ptr es:[si+1], 1	;@6D649
	je	@@4	;@6D64E
	jmp	short @@5	;@6D650
@@4:	mov	es, word ptr ds:[889Ch]	;@6D652
	mov	al, byte ptr es:[si]	;@6D656
	mov	ah, 0	;@6D659
	mov	dx, 13h	;@6D65B
	imul	dx	;@6D65E
	mov	bx, ax	;@6D660
	mov	ax, word ptr [bx+3FBBh]	;@6D662
	and	ax, 2	;@6D666
	or	ax, 0	;@6D669
	je	@@5	;@6D66C
	mov	ax, di	;@6D66E
	jmp	short @@6	;@6D670
@@5:	xor	ax, ax	;@6D672
@@6:	pop	di	;@6D674
	pop	si	;@6D675
	pop	bp	;@6D676
	retf	2	;@6D677
RELOAD_SPILLED_EVAL_ENTRY:	push	bp	;@6D67A
	mov	bp, sp	;@6D67B
	push	si	;@6D67D
	push	ds	;@6D67E
	mov	ax, 8882h	;@6D67F
	push	ax	;@6D682
	mov	ax, 9	;@6D683
	push	ax	;@6D686
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@6D687
	mov	si, ax	;@6D68C
	mov	es, word ptr ds:[8882h]	;@6D68E
	mov	byte ptr es:[si], 5	;@6D692
	mov	ax, word ptr [bp+6]	;@6D696
	mov	word ptr es:[si+3], ax	;@6D699
	mov	byte ptr es:[si+1], 0	;@6D69D
	push	es	;@6D6A2
	mov	ax, word ptr ds:[5338h]	;@6D6A3
	cmp	ax, word ptr ds:[5334h]	;@6D6A6
	jge	@@1	;@6D6AA
	mov	ax, 1	;@6D6AC
	jmp	short @@2	;@6D6AF
@@1:	xor	ax, ax	;@6D6B1
@@2:	pop	es	;@6D6B3
	mov	byte ptr es:[si+2], al	;@6D6B4
	mov	es, word ptr ds:[8882h]	;@6D6B8
	mov	ax, word ptr [bp+8]	;@6D6BC
	mov	word ptr es:[si+5], ax	;@6D6BF
	mov	bx, word ptr ds:[5338h]	;@6D6C3
	shl	bx, 1	;@6D6C7
	shl	bx, 1	;@6D6C9
	mov	ax, word ptr [bx-7526h]	;@6D6CB
	mov	word ptr es:[si+7], ax	;@6D6CF
	push	word ptr es:[si+7]	;@6D6D3
	push	cs	;@6D6D7
	call	L6D510	;@6D6D8
	dec	word ptr ds:[5338h]	;@6D6DB
	pop	si	;@6D6DF
	pop	bp	;@6D6E0
	retf	4	;@6D6E1
	push	bp	;@6D6E4
	mov	bp, sp	;@6D6E5
	sub	sp, 4	;@6D6E7
	push	si	;@6D6EA
	push	di	;@6D6EB
	mov	si, word ptr [bp+8]	;@6D6EC
	mov	di, word ptr ds:[5334h]	;@6D6EF
	mov	es, word ptr ds:[88B4h]	;@6D6F3
	mov	ax, word ptr es:[si+2]	;@6D6F7
	mov	word ptr [bp-4], ax	;@6D6FB
	mov	es, word ptr ds:[889Ch]	;@6D6FE
	cmp	byte ptr es:[si], 3	;@6D702
	jne	@@3	;@6D706
	mov	bx, word ptr [bp-4]	;@6D708
	shl	bx, 1	;@6D70B
	shl	bx, 1	;@6D70D
	mov	es, word ptr ds:[88B4h]	;@6D70F
	mov	ax, word ptr es:[bx]	;@6D713
	mov	word ptr [bp-4], ax	;@6D716
@@3:	push	word ptr [bp-4]	;@6D719
	push	cs	;@6D71C
	call	L6D603	;@6D71D
	mov	word ptr [bp-4], ax	;@6D720
	cmp	word ptr [bp-4], 0	;@6D723
	je	@@5	;@6D727
	cmp	word ptr ds:[5338h], di	;@6D729
	jne	@@4	;@6D72D
	push	word ptr [bp-4]	;@6D72F
	push	word ptr [bp+6]	;@6D732
	push	cs	;@6D735
	call	RELOAD_SPILLED_EVAL_ENTRY	;@6D736
@@4:	dec	di	;@6D739
@@5:	mov	es, word ptr ds:[88B4h]	;@6D73A
	push	word ptr es:[si]	;@6D73E
	push	cs	;@6D741
	call	L6D603	;@6D742
	mov	word ptr [bp-2], ax	;@6D745
	cmp	word ptr [bp-2], 0	;@6D748
	je	@@7	;@6D74C
	mov	es, word ptr ds:[889Ch]	;@6D74E
	cmp	byte ptr es:[si], 3	;@6D752
	je	@@7	;@6D756
	cmp	word ptr ds:[5338h], di	;@6D758
	jne	@@6	;@6D75C
	push	word ptr [bp-2]	;@6D75E
	push	word ptr [bp+6]	;@6D761
	push	cs	;@6D764
	call	RELOAD_SPILLED_EVAL_ENTRY	;@6D765
@@6:	dec	di	;@6D768
@@7:	mov	word ptr ds:[5334h], di	;@6D769
	pop	di	;@6D76D
	pop	si	;@6D76E
	mov	sp, bp	;@6D76F
	pop	bp	;@6D771
	retf	4	;@6D772
	push	bp	;@6D775
	mov	bp, sp	;@6D776
	inc	word ptr ds:[5334h]	;@6D778
	mov	bx, word ptr ds:[5334h]	;@6D77C
	shl	bx, 1	;@6D780
	shl	bx, 1	;@6D782
	mov	ax, word ptr [bp+6]	;@6D784
	mov	word ptr [bx-7528h], ax	;@6D787
	mov	ax, word ptr ds:[5334h]	;@6D78B
	cmp	ax, word ptr ds:[5336h]	;@6D78E
	jle	@@8	;@6D792
	mov	word ptr ds:[5336h], ax	;@6D794
@@8:	pop	bp	;@6D797
	retf	2	;@6D798
	push	bp	;@6D79B
	mov	bp, sp	;@6D79C
	dec	sp	;@6D79E
	dec	sp	;@6D79F
	push	si	;@6D7A0
	push	di	;@6D7A1
	mov	si, word ptr [bp+6]	;@6D7A2
	mov	ax, si	;@6D7A5
	shl	ax, 1	;@6D7A7
	shl	ax, 1	;@6D7A9
	mov	di, ax	;@6D7AB
	mov	es, word ptr ds:[88B4h]	;@6D7AD
	mov	ax, word ptr es:[di]	;@6D7B1
	mov	word ptr [bp-2], ax	;@6D7B4
	mov	bx, word ptr [bp-2]	;@6D7B7
	mov	es, word ptr ds:[888Ah]	;@6D7BA
	test	byte ptr es:[bx+0Eh], 2	;@6D7BE
	je	@@9	;@6D7C3
	push	word ptr [bp+8]	;@6D7C5
	push	si	;@6D7C8
	mov	al, 0	;@6D7C9
	push	ax	;@6D7CB
	db	9Ah, 48h, 0, 8, 5	; lcall 0x508, 0x48	;@6D7CC
	jmp	short @@12	;@6D7D1
@@9:	mov	es, word ptr ds:[889Ch]	;@6D7D3
	cmp	byte ptr es:[di], 14h	;@6D7D7
	jne	@@10	;@6D7DB
	mov	ax, 67h	;@6D7DD
	push	ax	;@6D7E0
	push	si	;@6D7E1
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@6D7E2
	push	word ptr [bp+8]	;@6D7E7
	push	cs	;@6D7EA
	call	L6CED8	;@6D7EB
	push	ax	;@6D7EE
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@6D7EF
	mov	ax, 6Ch	;@6D7F4
	jmp	short @@11	;@6D7F7
@@10:	push	word ptr [bp+8]	;@6D7F9
	push	cs	;@6D7FC
	call	L6CED8	;@6D7FD
	push	ax	;@6D800
	push	si	;@6D801
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@6D802
	push	si	;@6D807
	call	OPERAND_KIND_OPCODE_DELTA	;@6D808
	add	ax, 6Ch	;@6D80B
@@11:	push	ax	;@6D80E
	push	si	;@6D80F
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@6D810
@@12:	pop	di	;@6D815
	pop	si	;@6D816
	mov	sp, bp	;@6D817
	pop	bp	;@6D819
	retf	4	;@6D81A
	push	bp	;@6D81D
	mov	bp, sp	;@6D81E
	push	si	;@6D820
	mov	si, word ptr [bp+6]	;@6D821
	mov	al, byte ptr [si+533Eh]	;@6D824
	cbw	;@6D828
	mov	si, ax	;@6D829
	pop	si	;@6D82B
	pop	bp	;@6D82C
	retf	2	;@6D82D
	push	bp	;@6D830
	mov	bp, sp	;@6D831
	push	si	;@6D833
	mov	si, word ptr ds:[891Bh]	;@6D834
	jmp	short @@15	;@6D838
@@13:	test	si, 1	;@6D83A
	je	@@14	;@6D83E
	mov	ax, 8Ah	;@6D840
	push	ax	;@6D843
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@6D844
@@14:	shr	si, 1	;@6D849
@@15:	or	si, si	;@6D84B
	jne	@@13	;@6D84D
	pop	si	;@6D84F
	pop	bp	;@6D850
	retf	;@6D851
	push	bp	;@6D852
	mov	bp, sp	;@6D853
	dec	sp	;@6D855
	dec	sp	;@6D856
	push	si	;@6D857
	mov	word ptr [bp-2], 0	;@6D858
	mov	si, word ptr ds:[891Bh]	;@6D85D
	jmp	short @@17	;@6D861
@@16:	mov	ax, si	;@6D863
	and	ax, 1	;@6D865
	mov	dx, word ptr [bp-2]	;@6D868
	add	dx, ax	;@6D86B
	mov	word ptr [bp-2], dx	;@6D86D
	shr	si, 1	;@6D870
@@17:	or	si, si	;@6D872
	jne	@@16	;@6D874
	cmp	word ptr [bp+6], 0	;@6D876
	je	@@20	;@6D87A
	cmp	word ptr [bp-2], 0	;@6D87C
	jle	@@20	;@6D880
	mov	ax, 6Ch	;@6D882
	push	ax	;@6D885
	mov	al, byte ptr [bp-2]	;@6D886
	push	ax	;@6D889
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6D88A
	jmp	short @@19	;@6D88F
@@18:	mov	ax, 90h	;@6D891
	push	ax	;@6D894
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@6D895
@@19:	dec	word ptr [bp-2]	;@6D89A
@@20:	cmp	word ptr [bp-2], 0	;@6D89D
	jne	@@18	;@6D8A1
	pop	si	;@6D8A3
	mov	sp, bp	;@6D8A4
	pop	bp	;@6D8A6
	retf	2	;@6D8A7
O158	ends

G6D8AA	segment byte public 'CODE'
	db	0F1h, 3, 0E7h, 3, 0C1h, 3, 9Ch, 3, 88h, 3, 63h, 3, 10h, 3, 0F5h	;@6D8AA
	db	2, 0E1h, 2, 0CDh, 2, 0BBh, 2, 0AAh, 2, 94h, 2, 75h, 2, 50h, 2
	db	3Fh, 2, 29h, 2, 1Ah, 2, 0F3h, 1, 0C6h, 1, 0B4h, 1, 92h, 1, 83h
	db	1, 67h, 1, 58h, 1, 3Ah, 1, 23h, 1, 14h, 1, 0Bh, 1, 0EDh, 0, 0CAh
	db	0, 9Dh, 0, 0EAh, 7, 0Bh, 7, 0EEh, 6, 0A5h, 6, 4Ah, 6, 0DDh, 4
	db	0BDh, 4, 0AFh, 4, 9Fh, 4, 86h, 4, 7Ch, 4, 5Dh, 4, 47h, 4, 24h
	db	4, 0F8h, 9, 0EDh, 9, 0A7h, 9, 73h, 9, 65h, 9, 52h, 9, 45h, 9, 2Fh
	db	9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G6D8AA	ends

O159	segment para public 'CODE'
	assume	cs:O159
EMIT_FRAME_SETUP:	inc	bp	;@6D920
	push	bp	;@6D921
	mov	bp, sp	;@6D922
	push	si	;@6D924
	push	di	;@6D925
	test	word ptr ds:[890Fh], 1	;@6D926
	je	@@1	;@6D92C
	mov	ax, 1	;@6D92E
	jmp	short @@4	;@6D931
@@1:	cmp	word ptr ds:[8902h], 0	;@6D933
	jne	@@2	;@6D938
	cmp	word ptr ds:[8904h], 0	;@6D93A
	jne	@@2	;@6D93F
	test	word ptr ds:[8AC8h], 4	;@6D941
	jne	@@2	;@6D947
	cmp	byte ptr ds:[8AD1h], 0	;@6D949
	jne	@@2	;@6D94E
	cmp	byte ptr ds:[1726h], 0	;@6D950
	je	@@3	;@6D955
@@2:	mov	ax, 1	;@6D957
	jmp	short @@4	;@6D95A
@@3:	xor	ax, ax	;@6D95C
@@4:	or	ax, ax	;@6D95E
	jne	@@5	;@6D960
	jmp	@@17	;@6D962
@@5:	mov	word ptr ds:[8906h], 2	;@6D965
	test	word ptr ds:[890Fh], 1	;@6D96B
	je	@@6	;@6D971
	mov	ax, 59h	;@6D973
	push	ax	;@6D976
	mov	al, 0Ah	;@6D977
	push	ax	;@6D979
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6D97A
@@6:	mov	ax, 94h	;@6D97F
	push	ax	;@6D982
	mov	al, 0Ah	;@6D983
	push	ax	;@6D985
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6D986
	mov	ax, 9Ch	;@6D98B
	push	ax	;@6D98E
	mov	al, 0Ah	;@6D98F
	push	ax	;@6D991
	mov	al, 0Bh	;@6D992
	push	ax	;@6D994
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6D995
	test	word ptr ds:[890Fh], 1	;@6D99A
	je	@@9	;@6D9A0
	cmp	byte ptr ds:[1796h], 1	;@6D9A2
	je	@@8	;@6D9A7
	cmp	byte ptr ds:[1796h], 2	;@6D9A9
	je	@@8	;@6D9AE
	cmp	byte ptr ds:[1796h], 4	;@6D9B0
	je	@@8	;@6D9B5
	cmp	byte ptr ds:[1796h], 3	;@6D9B7
	jne	@@7	;@6D9BC
	test	word ptr ds:[890Fh], 80h	;@6D9BE
	jne	@@8	;@6D9C4
@@7:	cmp	byte ptr ds:[1796h], 5	;@6D9C6
	jne	@@9	;@6D9CB
	test	word ptr ds:[890Fh], 80h	;@6D9CD
	je	@@9	;@6D9D3
@@8:	mov	ax, 94h	;@6D9D5
	push	ax	;@6D9D8
	mov	al, 0Dh	;@6D9D9
	push	ax	;@6D9DB
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6D9DC
	add	word ptr ds:[8AD2h], 2	;@6D9E1
	mov	ax, 9Ch	;@6D9E6
	push	ax	;@6D9E9
	mov	al, 0Dh	;@6D9EA
	push	ax	;@6D9EC
	mov	al, 0	;@6D9ED
	push	ax	;@6D9EF
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6D9F0
@@9:	cmp	byte ptr ds:[171Fh], 0	;@6D9F5
	jne	@@10	;@6D9FA
	jmp	@@15	;@6D9FC
@@10:	cmp	byte ptr ds:[170Fh], 1	;@6D9FF
	je	@@11	;@6DA04
	cmp	byte ptr ds:[170Fh], 3	;@6DA06
	jne	@@12	;@6DA0B
@@11:	mov	ax, 5362h	;@6DA0D
	jmp	short @@13	;@6DA10
@@12:	mov	ax, 536Ch	;@6DA12
@@13:	push	ax	;@6DA15
	mov	ax, 1	;@6DA16
	push	ax	;@6DA19
	call	dword ptr ds:[8368h]	;@6DA1A
	mov	di, ax	;@6DA1E
	mov	ax, 9Ch	;@6DA20
	push	ax	;@6DA23
	mov	al, 0	;@6DA24
	push	ax	;@6DA26
	push	word ptr ds:[8902h]	;@6DA27
	db	9Ah, 4Dh, 0, 8, 5	; lcall 0x508, 0x4d	;@6DA2B
	test	word ptr ds:[8AC8h], 8	;@6DA30
	je	@@14	;@6DA36
	mov	ax, 77h	;@6DA38
	push	ax	;@6DA3B
	push	di	;@6DA3C
	xor	ax, ax	;@6DA3D
	push	ax	;@6DA3F
	mov	al, 10h	;@6DA40
	push	ax	;@6DA42
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@6DA43
	mov	si, ax	;@6DA48
	mov	bx, si	;@6DA4A
	shl	bx, 1	;@6DA4C
	shl	bx, 1	;@6DA4E
	mov	es, word ptr ds:[889Ch]	;@6DA50
	mov	byte ptr es:[bx+2], 0FFh	;@6DA54
	mov	ax, 77h	;@6DA59
	push	ax	;@6DA5C
	push	si	;@6DA5D
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@6DA5E
	jmp	short @@16	;@6DA63
@@14:	mov	ax, 78h	;@6DA65
	push	ax	;@6DA68
	push	di	;@6DA69
	xor	ax, ax	;@6DA6A
	push	ax	;@6DA6C
	mov	al, 10h	;@6DA6D
	push	ax	;@6DA6F
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@6DA70
	mov	si, ax	;@6DA75
	mov	bx, si	;@6DA77
	shl	bx, 1	;@6DA79
	shl	bx, 1	;@6DA7B
	mov	es, word ptr ds:[889Ch]	;@6DA7D
	mov	byte ptr es:[bx+2], 0FFh	;@6DA81
	mov	ax, 78h	;@6DA86
	push	ax	;@6DA89
	push	si	;@6DA8A
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@6DA8B
	jmp	short @@16	;@6DA90
@@15:	cmp	word ptr ds:[8902h], 0	;@6DA92
	je	@@16	;@6DA97
	mov	ax, 28h	;@6DA99
	push	ax	;@6DA9C
	mov	al, 0Bh	;@6DA9D
	push	ax	;@6DA9F
	push	word ptr ds:[8902h]	;@6DAA0
	db	9Ah, 4Dh, 0, 8, 5	; lcall 0x508, 0x4d	;@6DAA4
@@16:	or	word ptr ds:[890Fh], 100h	;@6DAA9
	jmp	short @@18	;@6DAAF
@@17:	and	word ptr ds:[890Fh], 0FEFFh	;@6DAB1
@@18:	test	word ptr ds:[8917h], 100h	;@6DAB7
	je	@@19	;@6DABD
	mov	ax, 94h	;@6DABF
	push	ax	;@6DAC2
	mov	al, 8	;@6DAC3
	push	ax	;@6DAC5
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DAC6
	add	word ptr ds:[8AD2h], 2	;@6DACB
@@19:	test	word ptr ds:[8917h], 200h	;@6DAD0
	je	@@20	;@6DAD6
	mov	ax, 94h	;@6DAD8
	push	ax	;@6DADB
	mov	al, 9	;@6DADC
	push	ax	;@6DADE
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DADF
	add	word ptr ds:[8AD2h], 2	;@6DAE4
@@20:	pop	di	;@6DAE9
	pop	si	;@6DAEA
	pop	bp	;@6DAEB
	dec	bp	;@6DAEC
	ret	;@6DAED
EMIT_WINDOWS_PROLOGUE:	inc	bp	;@6DAEE
	push	bp	;@6DAEF
	mov	bp, sp	;@6DAF0
	test	word ptr ds:[890Fh], 1	;@6DAF2
	je	@@1	;@6DAF8
	mov	al, byte ptr ds:[1796h]	;@6DAFA
	cbw	;@6DAFD
	dec	ax	;@6DAFE
	mov	bx, ax	;@6DAFF
	cmp	bx, 4	;@6DB01
	ja	@@1	;@6DB04
	shl	bx, 1	;@6DB06
	jmp	word ptr cs:[bx+366h]	;@6DB08
	test	word ptr ds:[890Fh], 80h	;@6DB0D
	je	@@1	;@6DB13
	mov	ax, 9Ch	;@6DB15
	push	ax	;@6DB18
	mov	al, 0	;@6DB19
	push	ax	;@6DB1B
	mov	al, 0Dh	;@6DB1C
	push	ax	;@6DB1E
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6DB1F
	xor	ax, ax	;@6DB24
	push	ax	;@6DB26
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@6DB27
	jmp	short @@1	;@6DB2C
	mov	al, 0	;@6DB2E
	push	ax	;@6DB30
	call	dword ptr ds:[8A1Ch]	;@6DB31
	jmp	short @@1	;@6DB35
	mov	ax, 9Ch	;@6DB37
	push	ax	;@6DB3A
	mov	al, 0	;@6DB3B
	push	ax	;@6DB3D
	mov	al, 0Fh	;@6DB3E
	push	ax	;@6DB40
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6DB41
	xor	ax, ax	;@6DB46
	push	ax	;@6DB48
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@6DB49
	jmp	short @@1	;@6DB4E
	test	word ptr ds:[890Fh], 80h	;@6DB50
	je	@@1	;@6DB56
	mov	al, 0	;@6DB58
	push	ax	;@6DB5A
	call	dword ptr ds:[8A1Ch]	;@6DB5B
@@1:	test	word ptr ds:[890Fh], 10h	;@6DB5F
	jne	@@2	;@6DB65
	jmp	@@7	;@6DB67
@@2:	test	word ptr ds:[890Fh], 1	;@6DB6A
	je	@@3	;@6DB70
	mov	word ptr ds:[8906h], 14h	;@6DB72
	jmp	short @@4	;@6DB78
@@3:	mov	word ptr ds:[8906h], 12h	;@6DB7A
@@4:	or	word ptr ds:[8917h], 300h	;@6DB80
	mov	ax, 94h	;@6DB86
	push	ax	;@6DB89
	mov	al, 0	;@6DB8A
	push	ax	;@6DB8C
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DB8D
	mov	ax, 94h	;@6DB92
	push	ax	;@6DB95
	mov	al, 6	;@6DB96
	push	ax	;@6DB98
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DB99
	mov	ax, 94h	;@6DB9E
	push	ax	;@6DBA1
	mov	al, 2	;@6DBA2
	push	ax	;@6DBA4
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DBA5
	mov	ax, 94h	;@6DBAA
	push	ax	;@6DBAD
	mov	al, 4	;@6DBAE
	push	ax	;@6DBB0
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DBB1
	mov	ax, 94h	;@6DBB6
	push	ax	;@6DBB9
	mov	al, 0Bh	;@6DBBA
	push	ax	;@6DBBC
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DBBD
	mov	ax, 94h	;@6DBC2
	push	ax	;@6DBC5
	mov	al, 0Ah	;@6DBC6
	push	ax	;@6DBC8
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DBC9
	mov	ax, 94h	;@6DBCE
	push	ax	;@6DBD1
	mov	al, 8	;@6DBD2
	push	ax	;@6DBD4
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DBD5
	mov	ax, 94h	;@6DBDA
	push	ax	;@6DBDD
	mov	al, 9	;@6DBDE
	push	ax	;@6DBE0
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DBE1
	mov	ax, 94h	;@6DBE6
	push	ax	;@6DBE9
	mov	al, 0Dh	;@6DBEA
	push	ax	;@6DBEC
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DBED
	mov	ax, 94h	;@6DBF2
	push	ax	;@6DBF5
	mov	al, 0Ch	;@6DBF6
	push	ax	;@6DBF8
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DBF9
	test	word ptr ds:[890Fh], 2	;@6DBFE
	je	@@5	;@6DC04
	mov	al, 0Ah	;@6DC06
	push	ax	;@6DC08
	call	dword ptr ds:[8A1Ch]	;@6DC09
	mov	ax, 9Ch	;@6DC0D
	push	ax	;@6DC10
	mov	al, 0Dh	;@6DC11
	push	ax	;@6DC13
	mov	al, 0Ah	;@6DC14
	push	ax	;@6DC16
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6DC17
@@5:	mov	ax, 9Ch	;@6DC1C
	push	ax	;@6DC1F
	mov	al, 0Ah	;@6DC20
	push	ax	;@6DC22
	mov	al, 0Bh	;@6DC23
	push	ax	;@6DC25
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6DC26
	cmp	word ptr ds:[8902h], 0	;@6DC2B
	je	@@6	;@6DC30
	mov	ax, 28h	;@6DC32
	push	ax	;@6DC35
	mov	al, 0Bh	;@6DC36
	push	ax	;@6DC38
	push	word ptr ds:[8902h]	;@6DC39
	db	9Ah, 4Dh, 0, 8, 5	; lcall 0x508, 0x4d	;@6DC3D
@@6:	or	word ptr ds:[890Fh], 100h	;@6DC42
	jmp	short @@8	;@6DC48
@@7:	call	EMIT_FRAME_SETUP	;@6DC4A
@@8:	db	9Ah, 20h, 0, 0F0h, 4	; lcall 0x4f0, 0x20	;@6DC4D
	cmp	word ptr ds:[8908h], 0	;@6DC52
	je	@@10	;@6DC57
	nop	;@6DC59
	push	cs	;@6DC5A
	db	0E8h, 0D1h, 0Bh	; call L6E82F	;@6DC5B
	cmp	byte ptr ds:[1720h], 0	;@6DC5E
	je	@@9	;@6DC63
	cmp	byte ptr ds:[1734h], 0	;@6DC65
	je	@@9	;@6DC6A
	call	dword ptr ds:[82F4h]	;@6DC6C
@@9:	db	0E8h, 0C0h, 0Ch	; call EMIT_REGISTER_PARAM_MOVES	;@6DC70
@@10:	test	word ptr ds:[890Fh], 100h	;@6DC73
	je	@@11	;@6DC79
	push	word ptr ds:[88F0h]	;@6DC7B
	call	dword ptr ds:[8354h]	;@6DC7F
@@11:	pop	bp	;@6DC83
	dec	bp	;@6DC84
	ret	;@6DC85
	db	0F5h, 1, 0Eh, 2, 0EDh, 1, 17h, 2, 30h, 2	;@6DC86
EMIT_WINDOWS_EPILOGUE:	inc	bp	;@6DC90
	push	bp	;@6DC91
	mov	bp, sp	;@6DC92
	push	si	;@6DC94
	push	di	;@6DC95
	test	word ptr ds:[890Fh], 10h	;@6DC96
	jne	@@1	;@6DC9C
	db	0E9h, 4Bh, 1	; jmp @@10	;@6DC9E
@@1:	mov	si, 1	;@6DCA1
	push	word ptr ds:[890Ah]	;@6DCA4
	call	dword ptr ds:[8378h]	;@6DCA8
	mov	ah, 0	;@6DCAC
	sub	ax, 7	;@6DCAE
	mov	bx, ax	;@6DCB1
	cmp	bx, 0Dh	;@6DCB3
	db	77h, 37h	; ja @@3	;@6DCB6
	shl	bx, 1	;@6DCB8
	jmp	word ptr cs:[bx+5CBh]	;@6DCBA
	push	word ptr ds:[890Ah]	;@6DCBF
	call	dword ptr ds:[8380h]	;@6DCC3
	mov	di, ax	;@6DCC7
	cmp	di, 4	;@6DCC9
	db	77h, 0Bh	; ja @@2	;@6DCCC
	cmp	di, 2	;@6DCCE
	db	76h, 6	; jbe @@2	;@6DCD1
	db	81h, 0CEh, 4, 0	; or si, 4	;@6DCD3
	db	0EBh, 16h	; jmp short @@3	;@6DCD7
@@2:	test	word ptr ds:[890Fh], 1	;@6DCD9
	db	74h, 0Eh	; je @@3	;@6DCDF
	db	81h, 0CEh, 4, 0	; or si, 4	;@6DCE1
	db	0EBh, 8	; jmp short @@3	;@6DCE5
	db	81h, 0CEh, 4, 0	; or si, 4	;@6DCE7
	db	0EBh, 2	; jmp short @@3	;@6DCEB
	xor	si, si	;@6DCED
@@3:	or	si, si	;@6DCEF
	je	@@4	;@6DCF1
	mov	ax, 9Ch	;@6DCF3
	push	ax	;@6DCF6
	mov	ax, word ptr ds:[8906h]	;@6DCF7
	dec	ax	;@6DCFA
	dec	ax	;@6DCFB
	push	ax	;@6DCFC
	mov	al, 0	;@6DCFD
	push	ax	;@6DCFF
	db	9Ah, 20h, 0, 8, 5	; lcall 0x508, 0x20	;@6DD00
	test	si, 4	;@6DD05
	je	@@4	;@6DD09
	mov	ax, 9Ch	;@6DD0B
	push	ax	;@6DD0E
	mov	ax, word ptr ds:[8906h]	;@6DD0F
	sub	ax, 4	;@6DD12
	push	ax	;@6DD15
	mov	al, 2	;@6DD16
	push	ax	;@6DD18
	db	9Ah, 20h, 0, 8, 5	; lcall 0x508, 0x20	;@6DD19
@@4:	cmp	word ptr ds:[8902h], 0	;@6DD1E
	je	@@5	;@6DD23
	mov	ax, 9Ch	;@6DD25
	push	ax	;@6DD28
	mov	al, 0Bh	;@6DD29
	push	ax	;@6DD2B
	mov	al, 0Ah	;@6DD2C
	push	ax	;@6DD2E
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6DD2F
@@5:	mov	ax, 7Fh	;@6DD34
	push	ax	;@6DD37
	mov	al, 0Ch	;@6DD38
	push	ax	;@6DD3A
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DD3B
	mov	ax, 7Fh	;@6DD40
	push	ax	;@6DD43
	mov	al, 0Dh	;@6DD44
	push	ax	;@6DD46
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DD47
	mov	ax, 7Fh	;@6DD4C
	push	ax	;@6DD4F
	mov	al, 9	;@6DD50
	push	ax	;@6DD52
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DD53
	mov	ax, 7Fh	;@6DD58
	push	ax	;@6DD5B
	mov	al, 8	;@6DD5C
	push	ax	;@6DD5E
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DD5F
	mov	ax, 7Fh	;@6DD64
	push	ax	;@6DD67
	mov	al, 0Ah	;@6DD68
	push	ax	;@6DD6A
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DD6B
	mov	ax, 7Fh	;@6DD70
	push	ax	;@6DD73
	mov	al, 4	;@6DD74
	push	ax	;@6DD76
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DD77
	mov	ax, 7Fh	;@6DD7C
	push	ax	;@6DD7F
	mov	al, 4	;@6DD80
	push	ax	;@6DD82
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DD83
	mov	ax, 7Fh	;@6DD88
	push	ax	;@6DD8B
	mov	al, 2	;@6DD8C
	push	ax	;@6DD8E
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DD8F
	mov	ax, 7Fh	;@6DD94
	push	ax	;@6DD97
	mov	al, 6	;@6DD98
	push	ax	;@6DD9A
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DD9B
	mov	ax, 7Fh	;@6DDA0
	push	ax	;@6DDA3
	mov	al, 0	;@6DDA4
	push	ax	;@6DDA6
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DDA7
	test	word ptr ds:[890Fh], 1	;@6DDAC
	je	@@6	;@6DDB2
	mov	ax, 0A1h	;@6DDB4
	jmp	short @@7	;@6DDB7
@@6:	mov	ax, 0A2h	;@6DDB9
@@7:	mov	di, ax	;@6DDBC
	cmp	byte ptr ds:[890Eh], 2	;@6DDBE
	je	@@8	;@6DDC3
	cmp	byte ptr ds:[890Eh], 3	;@6DDC5
	jne	@@9	;@6DDCA
@@8:	cmp	word ptr ds:[8904h], 0	;@6DDCC
	je	@@9	;@6DDD1
	push	di	;@6DDD3
	mov	al, 0Eh	;@6DDD4
	push	ax	;@6DDD6
	push	word ptr ds:[8904h]	;@6DDD7
	db	9Ah, 4Dh, 0, 8, 5	; lcall 0x508, 0x4d	;@6DDDB
	jmp	@@22	;@6DDE0
@@9:	push	di	;@6DDE3
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@6DDE4
	jmp	@@22	;@6DDE9
@@10:	test	word ptr ds:[890Fh], 1	;@6DDEC
	je	@@11	;@6DDF2
	mov	ax, 0A1h	;@6DDF4
	jmp	short @@12	;@6DDF7
@@11:	mov	ax, 0A2h	;@6DDF9
@@12:	mov	si, ax	;@6DDFC
	test	word ptr ds:[8917h], 200h	;@6DDFE
	je	@@13	;@6DE04
	mov	ax, 7Fh	;@6DE06
	push	ax	;@6DE09
	mov	al, 9	;@6DE0A
	push	ax	;@6DE0C
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DE0D
@@13:	test	word ptr ds:[8917h], 100h	;@6DE12
	je	@@14	;@6DE18
	mov	ax, 7Fh	;@6DE1A
	push	ax	;@6DE1D
	mov	al, 8	;@6DE1E
	push	ax	;@6DE20
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DE21
@@14:	test	word ptr ds:[890Fh], 1	;@6DE26
	je	@@18	;@6DE2C
	cmp	byte ptr ds:[1796h], 1	;@6DE2E
	je	@@16	;@6DE33
	cmp	byte ptr ds:[1796h], 2	;@6DE35
	je	@@16	;@6DE3A
	cmp	byte ptr ds:[1796h], 4	;@6DE3C
	je	@@16	;@6DE41
	cmp	byte ptr ds:[1796h], 3	;@6DE43
	jne	@@15	;@6DE48
	test	word ptr ds:[890Fh], 80h	;@6DE4A
	jne	@@16	;@6DE50
@@15:	cmp	byte ptr ds:[1796h], 5	;@6DE52
	jne	@@18	;@6DE57
	test	word ptr ds:[890Fh], 80h	;@6DE59
	je	@@18	;@6DE5F
@@16:	cmp	word ptr ds:[8902h], 0	;@6DE61
	je	@@17	;@6DE66
	mov	ax, 95h	;@6DE68
	push	ax	;@6DE6B
	mov	al, 0Bh	;@6DE6C
	push	ax	;@6DE6E
	mov	ax, 0FFFEh	;@6DE6F
	push	ax	;@6DE72
	db	9Ah, 39h, 0, 8, 5	; lcall 0x508, 0x39	;@6DE73
@@17:	mov	ax, 7Fh	;@6DE78
	push	ax	;@6DE7B
	mov	al, 0Dh	;@6DE7C
	push	ax	;@6DE7E
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DE7F
	mov	word ptr ds:[8902h], 0	;@6DE84
@@18:	push	word ptr ds:[890Ah]	;@6DE8A
	call	dword ptr ds:[8378h]	;@6DE8E
	mov	ah, 0	;@6DE92
	mov	bx, ax	;@6DE94
	mov	al, byte ptr [bx+9EAh]	;@6DE96
	mov	ah, 0	;@6DE9A
	and	ax, 2	;@6DE9C
	push	ax	;@6DE9F
	db	9Ah, 39h, 0, 0F0h, 4	; lcall 0x4f0, 0x39	;@6DEA0
	db	0E8h, 3Dh, 4	; call EMIT_FRAME_TEARDOWN	;@6DEA5
	test	word ptr ds:[890Fh], 1	;@6DEA8
	je	@@19	;@6DEAE
	mov	ax, 5Bh	;@6DEB0
	push	ax	;@6DEB3
	mov	al, 0Ah	;@6DEB4
	push	ax	;@6DEB6
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DEB7
@@19:	cmp	byte ptr ds:[890Eh], 2	;@6DEBC
	je	@@20	;@6DEC1
	cmp	byte ptr ds:[890Eh], 3	;@6DEC3
	jne	@@21	;@6DEC8
@@20:	cmp	word ptr ds:[8904h], 0	;@6DECA
	je	@@21	;@6DECF
	push	si	;@6DED1
	mov	al, 0Eh	;@6DED2
	push	ax	;@6DED4
	push	word ptr ds:[8904h]	;@6DED5
	db	9Ah, 4Dh, 0, 8, 5	; lcall 0x508, 0x4d	;@6DED9
	jmp	short @@22	;@6DEDE
@@21:	push	si	;@6DEE0
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@6DEE1
@@22:	pop	di	;@6DEE6
	pop	si	;@6DEE7
	pop	bp	;@6DEE8
	dec	bp	;@6DEE9
	ret	;@6DEEA
	db	0C7h, 3, 0C7h, 3, 0CDh, 3, 0CDh, 3, 0CDh, 3, 0CDh, 3, 0CFh, 3	;@6DEEB
	db	0CFh, 3, 0C7h, 3, 0C7h, 3, 0CFh, 3, 0CFh, 3, 9Fh, 3, 9Fh, 3
	push	bp	;@6DF07
	mov	bp, sp	;@6DF08
	cmp	byte ptr ds:[1720h], 0	;@6DF0A
	jne	@@23	;@6DF0F
	cmp	byte ptr ds:[1721h], 0	;@6DF11
	jne	@@23	;@6DF16
	cmp	byte ptr ds:[1734h], 0	;@6DF18
	je	@@24	;@6DF1D
@@23:	push	word ptr ds:[88F4h]	;@6DF1F
	push	word ptr ds:[88F6h]	;@6DF23
	call	dword ptr ds:[8A0Ch]	;@6DF27
@@24:	mov	word ptr ds:[8AD2h], 0	;@6DF2B
	push	word ptr ds:[88F0h]	;@6DF31
	call	dword ptr ds:[89ECh]	;@6DF35
	cmp	word ptr ds:[8908h], 0	;@6DF39
	je	@@25	;@6DF3E
	cmp	byte ptr ds:[1720h], 0	;@6DF40
	je	@@25	;@6DF45
	call	dword ptr ds:[8A14h]	;@6DF47
@@25:	mov	word ptr ds:[8906h], 0	;@6DF4B
	mov	ax, word ptr ds:[8919h]	;@6DF51
	or	word ptr ds:[8917h], ax	;@6DF54
	cmp	byte ptr ds:[1796h], 0	;@6DF58
	je	@@26	;@6DF5D
	cmp	byte ptr ds:[890Eh], 4	;@6DF5F
	je	@@26	;@6DF64
	call	EMIT_WINDOWS_PROLOGUE	;@6DF66
	db	0E9h, 77h, 3	; jmp @@55	;@6DF69
@@26:	cmp	byte ptr ds:[890Eh], 4	;@6DF6C
	je	@@27	;@6DF71
	db	0E9h, 0DFh, 0	; jmp @@31	;@6DF73
@@27:	db	81h, 0Eh, 0Fh, 89h, 1, 0	; or word ptr ds:[890Fh], 1	;@6DF76
	db	0C7h, 6, 6, 89h, 12h, 0	; mov word ptr ds:[8906h], 12h	;@6DF7C
	or	word ptr ds:[8917h], 300h	;@6DF82
	mov	ax, 94h	;@6DF88
	push	ax	;@6DF8B
	mov	al, 0	;@6DF8C
	push	ax	;@6DF8E
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DF8F
	mov	ax, 94h	;@6DF94
	push	ax	;@6DF97
	mov	al, 4	;@6DF98
	push	ax	;@6DF9A
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DF9B
	mov	ax, 94h	;@6DFA0
	push	ax	;@6DFA3
	mov	al, 6	;@6DFA4
	push	ax	;@6DFA6
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DFA7
	mov	ax, 94h	;@6DFAC
	push	ax	;@6DFAF
	mov	al, 2	;@6DFB0
	push	ax	;@6DFB2
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DFB3
	mov	ax, 94h	;@6DFB8
	push	ax	;@6DFBB
	mov	al, 0Ch	;@6DFBC
	push	ax	;@6DFBE
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DFBF
	mov	ax, 94h	;@6DFC4
	push	ax	;@6DFC7
	mov	al, 0Dh	;@6DFC8
	push	ax	;@6DFCA
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DFCB
	mov	ax, 94h	;@6DFD0
	push	ax	;@6DFD3
	mov	al, 8	;@6DFD4
	push	ax	;@6DFD6
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DFD7
	mov	ax, 94h	;@6DFDC
	push	ax	;@6DFDF
	mov	al, 9	;@6DFE0
	push	ax	;@6DFE2
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DFE3
	mov	ax, 94h	;@6DFE8
	push	ax	;@6DFEB
	mov	al, 0Ah	;@6DFEC
	push	ax	;@6DFEE
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6DFEF
	mov	al, 0Ah	;@6DFF4
	push	ax	;@6DFF6
	call	dword ptr ds:[8A1Ch]	;@6DFF7
	mov	ax, 9Ch	;@6DFFB
	push	ax	;@6DFFE
	mov	al, 0Dh	;@6DFFF
	push	ax	;@6E001
	mov	al, 0Ah	;@6E002
	push	ax	;@6E004
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6E005
	cmp	word ptr ds:[8902h], 0	;@6E00A
	jne	@@28	;@6E00F
	cmp	word ptr ds:[8904h], 0	;@6E011
	jne	@@28	;@6E016
	cmp	byte ptr ds:[8AD1h], 0	;@6E018
	jne	@@28	;@6E01D
	cmp	byte ptr ds:[1726h], 0	;@6E01F
	je	@@29	;@6E024
@@28:	mov	ax, 9Ch	;@6E026
	push	ax	;@6E029
	mov	al, 0Ah	;@6E02A
	push	ax	;@6E02C
	mov	al, 0Bh	;@6E02D
	push	ax	;@6E02F
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6E030
@@29:	cmp	word ptr ds:[8902h], 0	;@6E035
	je	@@30	;@6E03A
	mov	ax, 28h	;@6E03C
	push	ax	;@6E03F
	mov	al, 0Bh	;@6E040
	push	ax	;@6E042
	push	word ptr ds:[8902h]	;@6E043
	db	9Ah, 4Dh, 0, 8, 5	; lcall 0x508, 0x4d	;@6E047
@@30:	or	word ptr ds:[890Fh], 100h	;@6E04C
	jmp	@@52	;@6E052
@@31:	test	word ptr ds:[890Fh], 10h	;@6E055
	jne	@@32	;@6E05B
	jmp	@@37	;@6E05D
@@32:	test	word ptr ds:[890Fh], 1	;@6E060
	je	@@33	;@6E066
	mov	word ptr ds:[8906h], 14h	;@6E068
	jmp	short @@34	;@6E06E
@@33:	mov	word ptr ds:[8906h], 12h	;@6E070
@@34:	or	word ptr ds:[8917h], 300h	;@6E076
	mov	ax, 94h	;@6E07C
	push	ax	;@6E07F
	mov	al, 0	;@6E080
	push	ax	;@6E082
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E083
	mov	ax, 94h	;@6E088
	push	ax	;@6E08B
	mov	al, 6	;@6E08C
	push	ax	;@6E08E
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E08F
	mov	ax, 94h	;@6E094
	push	ax	;@6E097
	mov	al, 2	;@6E098
	push	ax	;@6E09A
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E09B
	mov	ax, 94h	;@6E0A0
	push	ax	;@6E0A3
	mov	al, 4	;@6E0A4
	push	ax	;@6E0A6
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E0A7
	mov	ax, 94h	;@6E0AC
	push	ax	;@6E0AF
	mov	al, 0Bh	;@6E0B0
	push	ax	;@6E0B2
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E0B3
	mov	ax, 94h	;@6E0B8
	push	ax	;@6E0BB
	mov	al, 0Ah	;@6E0BC
	push	ax	;@6E0BE
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E0BF
	mov	ax, 94h	;@6E0C4
	push	ax	;@6E0C7
	mov	al, 8	;@6E0C8
	push	ax	;@6E0CA
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E0CB
	mov	ax, 94h	;@6E0D0
	push	ax	;@6E0D3
	mov	al, 9	;@6E0D4
	push	ax	;@6E0D6
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E0D7
	mov	ax, 94h	;@6E0DC
	push	ax	;@6E0DF
	mov	al, 0Dh	;@6E0E0
	push	ax	;@6E0E2
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E0E3
	mov	ax, 94h	;@6E0E8
	push	ax	;@6E0EB
	mov	al, 0Ch	;@6E0EC
	push	ax	;@6E0EE
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E0EF
	test	word ptr ds:[890Fh], 2	;@6E0F4
	je	@@35	;@6E0FA
	mov	al, 0Ah	;@6E0FC
	push	ax	;@6E0FE
	call	dword ptr ds:[8A1Ch]	;@6E0FF
	mov	ax, 9Ch	;@6E103
	push	ax	;@6E106
	mov	al, 0Dh	;@6E107
	push	ax	;@6E109
	mov	al, 0Ah	;@6E10A
	push	ax	;@6E10C
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6E10D
@@35:	mov	ax, 9Ch	;@6E112
	push	ax	;@6E115
	mov	al, 0Ah	;@6E116
	push	ax	;@6E118
	mov	al, 0Bh	;@6E119
	push	ax	;@6E11B
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6E11C
	cmp	word ptr ds:[8902h], 0	;@6E121
	je	@@36	;@6E126
	mov	ax, 28h	;@6E128
	push	ax	;@6E12B
	mov	al, 0Bh	;@6E12C
	push	ax	;@6E12E
	push	word ptr ds:[8902h]	;@6E12F
	db	9Ah, 4Dh, 0, 8, 5	; lcall 0x508, 0x4d	;@6E133
@@36:	or	word ptr ds:[890Fh], 100h	;@6E138
	jmp	@@52	;@6E13E
@@37:	cmp	word ptr ds:[8902h], 0	;@6E141
	jne	@@39	;@6E146
	cmp	word ptr ds:[8904h], 0	;@6E148
	jne	@@39	;@6E14D
	test	word ptr ds:[8AC8h], 4	;@6E14F
	jne	@@39	;@6E155
	cmp	byte ptr ds:[8AD1h], 0	;@6E157
	jne	@@39	;@6E15C
	cmp	byte ptr ds:[1729h], 0	;@6E15E
	je	@@38	;@6E163
	test	word ptr ds:[890Fh], 1	;@6E165
	jne	@@39	;@6E16B
@@38:	cmp	byte ptr ds:[1726h], 0	;@6E16D
	jne	@@39	;@6E172
	jmp	@@46	;@6E174
@@39:	mov	word ptr ds:[8906h], 2	;@6E177
	cmp	byte ptr ds:[1710h], 0	;@6E17D
	je	@@40	;@6E182
	mov	al, byte ptr ds:[1722h]	;@6E184
	cbw	;@6E187
	or	ax, ax	;@6E188
	jne	@@40	;@6E18A
	mov	al, byte ptr ds:[1729h]	;@6E18C
	cbw	;@6E18F
	or	ax, ax	;@6E190
	jne	@@40	;@6E192
	cmp	word ptr ds:[8902h], 0	;@6E194
	jbe	@@40	;@6E199
	mov	ax, 92h	;@6E19B
	push	ax	;@6E19E
	mov	al, 0Eh	;@6E19F
	jmp	short @@44	;@6E1A1
@@40:	cmp	byte ptr ds:[1729h], 1	;@6E1A3
	jne	@@41	;@6E1A8
	test	word ptr ds:[890Fh], 40h	;@6E1AA
	jne	@@42	;@6E1B0
@@41:	cmp	byte ptr ds:[1729h], 2	;@6E1B2
	jne	@@43	;@6E1B7
	test	word ptr ds:[890Fh], 1	;@6E1B9
	je	@@43	;@6E1BF
@@42:	mov	ax, 59h	;@6E1C1
	push	ax	;@6E1C4
	mov	al, 0Ah	;@6E1C5
	push	ax	;@6E1C7
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E1C8
@@43:	mov	ax, 94h	;@6E1CD
	push	ax	;@6E1D0
	mov	al, 0Ah	;@6E1D1
	push	ax	;@6E1D3
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E1D4
	mov	ax, 9Ch	;@6E1D9
	push	ax	;@6E1DC
	mov	al, 0Ah	;@6E1DD
	push	ax	;@6E1DF
	mov	al, 0Bh	;@6E1E0
	push	ax	;@6E1E2
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6E1E3
	cmp	word ptr ds:[8902h], 0	;@6E1E8
	je	@@45	;@6E1ED
	mov	ax, 28h	;@6E1EF
	push	ax	;@6E1F2
	mov	al, 0Bh	;@6E1F3
@@44:	push	ax	;@6E1F5
	push	word ptr ds:[8902h]	;@6E1F6
	db	9Ah, 4Dh, 0, 8, 5	; lcall 0x508, 0x4d	;@6E1FA
@@45:	or	word ptr ds:[890Fh], 100h	;@6E1FF
	jmp	short @@47	;@6E205
@@46:	and	word ptr ds:[890Fh], 0FEFFh	;@6E207
@@47:	test	word ptr ds:[8917h], 100h	;@6E20D
	je	@@48	;@6E213
	mov	ax, 94h	;@6E215
	push	ax	;@6E218
	mov	al, 8	;@6E219
	push	ax	;@6E21B
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E21C
	add	word ptr ds:[8AD2h], 2	;@6E221
@@48:	test	word ptr ds:[8917h], 200h	;@6E226
	je	@@49	;@6E22C
	mov	ax, 94h	;@6E22E
	push	ax	;@6E231
	mov	al, 9	;@6E232
	push	ax	;@6E234
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E235
	add	word ptr ds:[8AD2h], 2	;@6E23A
@@49:	test	word ptr ds:[890Fh], 2	;@6E23F
	jne	@@50	;@6E245
	cmp	byte ptr ds:[170Fh], 5	;@6E247
	jne	@@52	;@6E24C
@@50:	mov	ax, 94h	;@6E24E
	push	ax	;@6E251
	mov	al, 0Dh	;@6E252
	push	ax	;@6E254
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E255
	add	word ptr ds:[8AD2h], 2	;@6E25A
	test	word ptr ds:[890Fh], 20h	;@6E25F
	je	@@51	;@6E265
	mov	ax, 94h	;@6E267
	push	ax	;@6E26A
	mov	al, 0	;@6E26B
	push	ax	;@6E26D
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E26E
	mov	al, 0	;@6E273
	push	ax	;@6E275
	call	dword ptr ds:[8A1Ch]	;@6E276
	mov	ax, 9Ch	;@6E27A
	push	ax	;@6E27D
	mov	al, 0Dh	;@6E27E
	push	ax	;@6E280
	mov	al, 0	;@6E281
	push	ax	;@6E283
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6E284
	mov	ax, 7Fh	;@6E289
	push	ax	;@6E28C
	mov	al, 0	;@6E28D
	push	ax	;@6E28F
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E290
	jmp	short @@52	;@6E295
@@51:	mov	al, 0	;@6E297
	push	ax	;@6E299
	call	dword ptr ds:[8A1Ch]	;@6E29A
	mov	ax, 9Ch	;@6E29E
	push	ax	;@6E2A1
	mov	al, 0Dh	;@6E2A2
	push	ax	;@6E2A4
	mov	al, 0	;@6E2A5
	push	ax	;@6E2A7
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6E2A8
@@52:	db	9Ah, 20h, 0, 0F0h, 4	; lcall 0x4f0, 0x20	;@6E2AD
	cmp	word ptr ds:[8908h], 0	;@6E2B2
	je	@@54	;@6E2B7
	nop	;@6E2B9
	push	cs	;@6E2BA
	db	0E8h, 71h, 5	; call L6E82F	;@6E2BB
	cmp	byte ptr ds:[1720h], 0	;@6E2BE
	je	@@53	;@6E2C3
	cmp	byte ptr ds:[1734h], 0	;@6E2C5
	je	@@53	;@6E2CA
	call	dword ptr ds:[82F4h]	;@6E2CC
@@53:	db	0E8h, 60h, 6	; call EMIT_REGISTER_PARAM_MOVES	;@6E2D0
@@54:	test	word ptr ds:[890Fh], 100h	;@6E2D3
	je	@@55	;@6E2D9
	push	word ptr ds:[88F0h]	;@6E2DB
	call	dword ptr ds:[8354h]	;@6E2DF
@@55:	pop	bp	;@6E2E3
	retf	;@6E2E4
EMIT_FRAME_TEARDOWN:	inc	bp	;@6E2E5
	push	bp	;@6E2E6
	mov	bp, sp	;@6E2E7
	cmp	word ptr ds:[8902h], 0	;@6E2E9
	je	@@2	;@6E2EE
	cmp	byte ptr ds:[1710h], 0	;@6E2F0
	je	@@1	;@6E2F5
	mov	ax, 7Eh	;@6E2F7
	push	ax	;@6E2FA
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@6E2FB
	jmp	short @@3	;@6E300
@@1:	mov	ax, 9Ch	;@6E302
	push	ax	;@6E305
	mov	al, 0Bh	;@6E306
	push	ax	;@6E308
	mov	al, 0Ah	;@6E309
	push	ax	;@6E30B
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6E30C
	mov	ax, 7Fh	;@6E311
	push	ax	;@6E314
	mov	al, 0Ah	;@6E315
	push	ax	;@6E317
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E318
	jmp	short @@3	;@6E31D
@@2:	test	word ptr ds:[890Fh], 100h	;@6E31F
	je	@@3	;@6E325
	mov	ax, 7Fh	;@6E327
	push	ax	;@6E32A
	mov	al, 0Ah	;@6E32B
	push	ax	;@6E32D
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E32E
@@3:	pop	bp	;@6E333
	dec	bp	;@6E334
	ret	;@6E335
	push	bp	;@6E336
	mov	bp, sp	;@6E337
	push	si	;@6E339
	push	di	;@6E33A
	cmp	byte ptr ds:[1720h], 0	;@6E33B
	jne	@@4	;@6E340
	cmp	byte ptr ds:[1721h], 0	;@6E342
	jne	@@4	;@6E347
	cmp	byte ptr ds:[1734h], 0	;@6E349
	je	@@5	;@6E34E
@@4:	push	word ptr [bp+8]	;@6E350
	push	word ptr [bp+6]	;@6E353
	call	dword ptr ds:[8A0Ch]	;@6E356
@@5:	cmp	byte ptr ds:[1796h], 0	;@6E35A
	je	@@6	;@6E35F
	cmp	byte ptr ds:[890Eh], 4	;@6E361
	je	@@6	;@6E366
	call	EMIT_WINDOWS_EPILOGUE	;@6E368
	db	0E9h, 0BBh, 2	; jmp @@32	;@6E36B
@@6:	cmp	byte ptr ds:[890Eh], 4	;@6E36E
	je	@@7	;@6E373
	jmp	@@8	;@6E375
@@7:	push	word ptr ds:[890Ah]	;@6E378
	call	dword ptr ds:[8378h]	;@6E37C
	mov	ah, 0	;@6E380
	mov	bx, ax	;@6E382
	mov	al, byte ptr [bx+9EAh]	;@6E384
	mov	ah, 0	;@6E388
	and	ax, 2	;@6E38A
	push	ax	;@6E38D
	db	9Ah, 39h, 0, 0F0h, 4	; lcall 0x4f0, 0x39	;@6E38E
	call	EMIT_FRAME_TEARDOWN	;@6E393
	mov	ax, 7Fh	;@6E396
	push	ax	;@6E399
	mov	al, 9	;@6E39A
	push	ax	;@6E39C
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E39D
	mov	ax, 7Fh	;@6E3A2
	push	ax	;@6E3A5
	mov	al, 8	;@6E3A6
	push	ax	;@6E3A8
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E3A9
	mov	ax, 7Fh	;@6E3AE
	push	ax	;@6E3B1
	mov	al, 0Dh	;@6E3B2
	push	ax	;@6E3B4
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E3B5
	mov	ax, 7Fh	;@6E3BA
	push	ax	;@6E3BD
	mov	al, 0Ch	;@6E3BE
	push	ax	;@6E3C0
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E3C1
	mov	ax, 7Fh	;@6E3C6
	push	ax	;@6E3C9
	mov	al, 2	;@6E3CA
	push	ax	;@6E3CC
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E3CD
	mov	ax, 7Fh	;@6E3D2
	push	ax	;@6E3D5
	mov	al, 6	;@6E3D6
	push	ax	;@6E3D8
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E3D9
	mov	ax, 7Fh	;@6E3DE
	push	ax	;@6E3E1
	mov	al, 4	;@6E3E2
	push	ax	;@6E3E4
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E3E5
	mov	ax, 7Fh	;@6E3EA
	push	ax	;@6E3ED
	mov	al, 0	;@6E3EE
	push	ax	;@6E3F0
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E3F1
	mov	ax, 0A3h	;@6E3F6
	push	ax	;@6E3F9
	db	0E9h, 27h, 2	; jmp @@31	;@6E3FA
@@8:	test	word ptr ds:[890Fh], 10h	;@6E3FD
	jne	@@9	;@6E403
	db	0E9h, 4Bh, 1	; jmp @@18	;@6E405
@@9:	mov	si, 1	;@6E408
	push	word ptr ds:[890Ah]	;@6E40B
	call	dword ptr ds:[8378h]	;@6E40F
	mov	ah, 0	;@6E413
	sub	ax, 7	;@6E415
	mov	bx, ax	;@6E418
	cmp	bx, 0Dh	;@6E41A
	db	77h, 37h	; ja @@11	;@6E41D
	shl	bx, 1	;@6E41F
	jmp	word ptr cs:[bx+0D31h]	;@6E421
	push	word ptr ds:[890Ah]	;@6E426
	call	dword ptr ds:[8380h]	;@6E42A
	mov	di, ax	;@6E42E
	cmp	di, 4	;@6E430
	db	77h, 0Bh	; ja @@10	;@6E433
	cmp	di, 2	;@6E435
	db	76h, 6	; jbe @@10	;@6E438
	db	81h, 0CEh, 4, 0	; or si, 4	;@6E43A
	db	0EBh, 16h	; jmp short @@11	;@6E43E
@@10:	test	word ptr ds:[890Fh], 1	;@6E440
	db	74h, 0Eh	; je @@11	;@6E446
	db	81h, 0CEh, 4, 0	; or si, 4	;@6E448
	db	0EBh, 8	; jmp short @@11	;@6E44C
	db	81h, 0CEh, 4, 0	; or si, 4	;@6E44E
	db	0EBh, 2	; jmp short @@11	;@6E452
	xor	si, si	;@6E454
@@11:	or	si, si	;@6E456
	je	@@12	;@6E458
	mov	ax, 9Ch	;@6E45A
	push	ax	;@6E45D
	mov	ax, word ptr ds:[8906h]	;@6E45E
	dec	ax	;@6E461
	dec	ax	;@6E462
	push	ax	;@6E463
	mov	al, 0	;@6E464
	push	ax	;@6E466
	db	9Ah, 20h, 0, 8, 5	; lcall 0x508, 0x20	;@6E467
	test	si, 4	;@6E46C
	je	@@12	;@6E470
	mov	ax, 9Ch	;@6E472
	push	ax	;@6E475
	mov	ax, word ptr ds:[8906h]	;@6E476
	sub	ax, 4	;@6E479
	push	ax	;@6E47C
	mov	al, 2	;@6E47D
	push	ax	;@6E47F
	db	9Ah, 20h, 0, 8, 5	; lcall 0x508, 0x20	;@6E480
@@12:	cmp	word ptr ds:[8902h], 0	;@6E485
	je	@@13	;@6E48A
	mov	ax, 9Ch	;@6E48C
	push	ax	;@6E48F
	mov	al, 0Bh	;@6E490
	push	ax	;@6E492
	mov	al, 0Ah	;@6E493
	push	ax	;@6E495
	db	9Ah, 57h, 0, 8, 5	; lcall 0x508, 0x57	;@6E496
@@13:	mov	ax, 7Fh	;@6E49B
	push	ax	;@6E49E
	mov	al, 0Ch	;@6E49F
	push	ax	;@6E4A1
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E4A2
	mov	ax, 7Fh	;@6E4A7
	push	ax	;@6E4AA
	mov	al, 0Dh	;@6E4AB
	push	ax	;@6E4AD
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E4AE
	mov	ax, 7Fh	;@6E4B3
	push	ax	;@6E4B6
	mov	al, 9	;@6E4B7
	push	ax	;@6E4B9
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E4BA
	mov	ax, 7Fh	;@6E4BF
	push	ax	;@6E4C2
	mov	al, 8	;@6E4C3
	push	ax	;@6E4C5
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E4C6
	mov	ax, 7Fh	;@6E4CB
	push	ax	;@6E4CE
	mov	al, 0Ah	;@6E4CF
	push	ax	;@6E4D1
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E4D2
	mov	ax, 7Fh	;@6E4D7
	push	ax	;@6E4DA
	mov	al, 4	;@6E4DB
	push	ax	;@6E4DD
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E4DE
	mov	ax, 7Fh	;@6E4E3
	push	ax	;@6E4E6
	mov	al, 4	;@6E4E7
	push	ax	;@6E4E9
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E4EA
	mov	ax, 7Fh	;@6E4EF
	push	ax	;@6E4F2
	mov	al, 2	;@6E4F3
	push	ax	;@6E4F5
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E4F6
	mov	ax, 7Fh	;@6E4FB
	push	ax	;@6E4FE
	mov	al, 6	;@6E4FF
	push	ax	;@6E501
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E502
	mov	ax, 7Fh	;@6E507
	push	ax	;@6E50A
	mov	al, 0	;@6E50B
	push	ax	;@6E50D
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E50E
	test	word ptr ds:[890Fh], 1	;@6E513
	je	@@14	;@6E519
	mov	ax, 0A1h	;@6E51B
	jmp	short @@15	;@6E51E
@@14:	mov	ax, 0A2h	;@6E520
@@15:	mov	di, ax	;@6E523
	cmp	byte ptr ds:[890Eh], 2	;@6E525
	je	@@16	;@6E52A
	cmp	byte ptr ds:[890Eh], 3	;@6E52C
	jne	@@17	;@6E531
@@16:	cmp	word ptr ds:[8904h], 0	;@6E533
	je	@@17	;@6E538
	push	di	;@6E53A
	mov	al, 0Eh	;@6E53B
	push	ax	;@6E53D
	push	word ptr ds:[8904h]	;@6E53E
	db	9Ah, 4Dh, 0, 8, 5	; lcall 0x508, 0x4d	;@6E542
	jmp	@@32	;@6E547
@@17:	push	di	;@6E54A
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@6E54B
	jmp	@@32	;@6E550
@@18:	test	word ptr ds:[890Fh], 2	;@6E553
	jne	@@19	;@6E559
	cmp	byte ptr ds:[170Fh], 5	;@6E55B
	jne	@@20	;@6E560
@@19:	mov	ax, 7Fh	;@6E562
	push	ax	;@6E565
	mov	al, 0Dh	;@6E566
	push	ax	;@6E568
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E569
@@20:	test	word ptr ds:[8917h], 200h	;@6E56E
	je	@@21	;@6E574
	mov	ax, 7Fh	;@6E576
	push	ax	;@6E579
	mov	al, 9	;@6E57A
	push	ax	;@6E57C
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E57D
@@21:	test	word ptr ds:[8917h], 100h	;@6E582
	je	@@22	;@6E588
	mov	ax, 7Fh	;@6E58A
	push	ax	;@6E58D
	mov	al, 8	;@6E58E
	push	ax	;@6E590
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E591
@@22:	push	word ptr ds:[890Ah]	;@6E596
	call	dword ptr ds:[8378h]	;@6E59A
	mov	ah, 0	;@6E59E
	mov	bx, ax	;@6E5A0
	mov	al, byte ptr [bx+9EAh]	;@6E5A2
	mov	ah, 0	;@6E5A6
	and	ax, 2	;@6E5A8
	push	ax	;@6E5AB
	db	9Ah, 39h, 0, 0F0h, 4	; lcall 0x4f0, 0x39	;@6E5AC
	call	EMIT_FRAME_TEARDOWN	;@6E5B1
	cmp	word ptr ds:[8902h], 0	;@6E5B4
	jne	@@23	;@6E5B9
	test	word ptr ds:[890Fh], 100h	;@6E5BB
	je	@@26	;@6E5C1
@@23:	cmp	byte ptr ds:[1729h], 1	;@6E5C3
	jne	@@24	;@6E5C8
	test	word ptr ds:[890Fh], 40h	;@6E5CA
	jne	@@25	;@6E5D0
@@24:	cmp	byte ptr ds:[1729h], 2	;@6E5D2
	jne	@@26	;@6E5D7
	test	word ptr ds:[890Fh], 1	;@6E5D9
	je	@@26	;@6E5DF
@@25:	mov	ax, 5Bh	;@6E5E1
	push	ax	;@6E5E4
	mov	al, 0Ah	;@6E5E5
	push	ax	;@6E5E7
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6E5E8
@@26:	test	word ptr ds:[890Fh], 1	;@6E5ED
	je	@@27	;@6E5F3
	mov	ax, 0A1h	;@6E5F5
	jmp	short @@28	;@6E5F8
@@27:	mov	ax, 0A2h	;@6E5FA
@@28:	mov	si, ax	;@6E5FD
	cmp	byte ptr ds:[890Eh], 2	;@6E5FF
	je	@@29	;@6E604
	cmp	byte ptr ds:[890Eh], 3	;@6E606
	jne	@@30	;@6E60B
@@29:	cmp	word ptr ds:[8904h], 0	;@6E60D
	je	@@30	;@6E612
	push	si	;@6E614
	mov	al, 0Eh	;@6E615
	push	ax	;@6E617
	push	word ptr ds:[8904h]	;@6E618
	db	9Ah, 4Dh, 0, 8, 5	; lcall 0x508, 0x4d	;@6E61C
	jmp	short @@32	;@6E621
@@30:	push	si	;@6E623
@@31:	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@6E624
@@32:	cmp	word ptr ds:[8908h], 0	;@6E629
	je	@@33	;@6E62E
	cmp	byte ptr ds:[1720h], 0	;@6E630
	je	@@33	;@6E635
	push	word ptr ds:[8D32h]	;@6E637
	call	dword ptr ds:[8A18h]	;@6E63B
	mov	ax, 0FFFEh	;@6E63F
	push	ax	;@6E642
	call	dword ptr ds:[8A18h]	;@6E643
@@33:	call	dword ptr ds:[8A20h]	;@6E647
	pop	di	;@6E64B
	pop	si	;@6E64C
	pop	bp	;@6E64D
	retf	4	;@6E64E
	db	2Eh, 0Bh, 2Eh, 0Bh, 34h, 0Bh, 34h, 0Bh, 34h, 0Bh, 34h, 0Bh, 36h	;@6E651
	db	0Bh, 36h, 0Bh, 2Eh, 0Bh, 2Eh, 0Bh, 36h, 0Bh, 36h, 0Bh, 6, 0Bh
	db	6, 0Bh
	push	bp	;@6E66D
	mov	bp, sp	;@6E66E
	mov	word ptr ds:[8890h], 0	;@6E670
	mov	word ptr ds:[888Eh], 2	;@6E676
	mov	byte ptr ds:[8AD1h], 0	;@6E67C
	pop	bp	;@6E681
	retf	;@6E682
@@34:	push	bp	;@6E683
	mov	bp, sp	;@6E684
	sub	sp, 4	;@6E686
	push	si	;@6E689
	push	di	;@6E68A
	mov	si, 2	;@6E68B
	db	0E9h, 0D3h, 0	; jmp @@48	;@6E68E
@@35:	mov	es, word ptr ds:[888Ah]	;@6E691
	mov	ax, word ptr es:[si+2]	;@6E695
	cmp	ax, word ptr [bp+0Ah]	;@6E699
	je	@@36	;@6E69C
	db	0E9h, 0C0h, 0	; jmp @@47	;@6E69E
@@36:	mov	es, word ptr ds:[888Ah]	;@6E6A1
	cmp	byte ptr es:[si+0Dh], 5	;@6E6A5
	je	@@37	;@6E6AA
	db	0E9h, 0B2h, 0	; jmp @@47	;@6E6AC
@@37:	mov	es, word ptr ds:[888Ah]	;@6E6AF
	cmp	word ptr es:[si+11h], 0	;@6E6B3
	jne	@@38	;@6E6B8
	db	0E9h, 0A4h, 0	; jmp @@47	;@6E6BA
@@38:	test	byte ptr es:[si+0Eh], 2	;@6E6BD
	je	@@39	;@6E6C2
	db	0E9h, 9Ah, 0	; jmp @@47	;@6E6C4
@@39:	mov	es, word ptr ds:[888Ah]	;@6E6C7
	cmp	byte ptr es:[si+6], 11h	;@6E6CB
	jne	@@40	;@6E6D0
	push	word ptr es:[si]	;@6E6D2
	call	dword ptr ds:[8384h]	;@6E6D5
	mov	es, word ptr ds:[888Ah]	;@6E6D9
	mov	word ptr es:[si+0Bh], ax	;@6E6DD
@@40:	mov	es, word ptr ds:[888Ah]	;@6E6E1
	cmp	word ptr es:[si+0Bh], 0	;@6E6E5
	je	@@41	;@6E6EA
	cmp	byte ptr es:[si+6], 10h	;@6E6EC
	jbe	@@41	;@6E6F1
	push	word ptr es:[si+0Bh]	;@6E6F3
	call	dword ptr ds:[8380h]	;@6E6F7
	jmp	short @@42	;@6E6FB
@@41:	mov	es, word ptr ds:[888Ah]	;@6E6FD
	mov	al, byte ptr es:[si+6]	;@6E701
	mov	ah, 0	;@6E705
	shl	ax, 1	;@6E707
	shl	ax, 1	;@6E709
	mov	bx, ax	;@6E70B
	mov	al, byte ptr [bx+394Bh]	;@6E70D
	cbw	;@6E711
@@42:	mov	di, ax	;@6E712
	cmp	di, 0Ah	;@6E714
	jbe	@@43	;@6E717
	cmp	word ptr [bp+6], 0	;@6E719
	jne	@@44	;@6E71D
	db	0EBh, 40h	; jmp short @@47	;@6E71F
@@43:	cmp	word ptr [bp+6], 0	;@6E721
	db	75h, 3Ah	; jne @@47	;@6E725
@@44:	mov	es, word ptr ds:[888Ah]	;@6E727
	mov	ax, word ptr [bp+8]	;@6E72B
	sub	ax, di	;@6E72E
	mov	word ptr es:[si+0Fh], ax	;@6E730
	cmp	byte ptr es:[si+6], 2	;@6E734
	db	76h, 6	; jbe @@45	;@6E739
	db	26h, 81h, 64h, 0Fh, 0FEh, 0FFh	; and word ptr es:[si+0Fh], 0FFFEh	;@6E73B
@@45:	db	8Eh, 6, 8Ah, 88h	; mov es, word ptr ds:[888Ah]	;@6E741
	cmp	word ptr es:[si], 0	;@6E745
	je	@@46	;@6E749
	push	word ptr es:[si]	;@6E74B
	push	word ptr es:[si+0Fh]	;@6E74E
	call	dword ptr ds:[8358h]	;@6E752
@@46:	mov	es, word ptr ds:[888Ah]	;@6E756
	mov	ax, word ptr es:[si+0Fh]	;@6E75A
	mov	word ptr [bp+8], ax	;@6E75E
@@47:	add	si, 1Dh	;@6E761
@@48:	cmp	si, word ptr ds:[888Eh]	;@6E764
	jae	@@49	;@6E768
	jmp	@@35	;@6E76A
@@49:	mov	ax, word ptr [bp+8]	;@6E76D
	neg	ax	;@6E770
	mov	word ptr [bp-4], ax	;@6E772
	mov	bx, word ptr [bp+0Ah]	;@6E775
	mov	es, word ptr ds:[8870h]	;@6E778
	mov	ax, word ptr es:[bx+16h]	;@6E77C
	jmp	short @@52	;@6E780
@@50:	push	word ptr [bp-2]	;@6E782
	push	word ptr [bp+8]	;@6E785
	push	word ptr [bp+6]	;@6E788
	push	cs	;@6E78B
	call	@@34	;@6E78C
	mov	di, ax	;@6E78F
	cmp	di, word ptr [bp-4]	;@6E791
	jbe	@@51	;@6E794
	mov	word ptr [bp-4], di	;@6E796
@@51:	mov	bx, word ptr [bp-2]	;@6E799
	mov	es, word ptr ds:[8870h]	;@6E79C
	mov	ax, word ptr es:[bx+18h]	;@6E7A0
@@52:	mov	word ptr [bp-2], ax	;@6E7A4
	cmp	word ptr [bp-2], 0	;@6E7A7
	jne	@@50	;@6E7AB
	mov	ax, word ptr [bp-4]	;@6E7AD
	inc	ax	;@6E7B0
	and	ax, 0FFFEh	;@6E7B1
	mov	word ptr ds:[8902h], ax	;@6E7B4
	mov	ax, word ptr [bp-4]	;@6E7B7
	pop	di	;@6E7BA
	pop	si	;@6E7BB
	mov	sp, bp	;@6E7BC
	pop	bp	;@6E7BE
	retf	6	;@6E7BF
	push	bp	;@6E7C2
	mov	bp, sp	;@6E7C3
	push	si	;@6E7C5
	push	di	;@6E7C6
	xor	di, di	;@6E7C7
	mov	si, 2	;@6E7C9
	jmp	short @@58	;@6E7CC
@@53:	mov	es, word ptr ds:[888Ah]	;@6E7CE
	cmp	byte ptr es:[si+0Dh], 6	;@6E7D2
	jne	@@57	;@6E7D7
	mov	es, word ptr ds:[888Ah]	;@6E7D9
	cmp	byte ptr es:[si+6], 9	;@6E7DD
	jne	@@54	;@6E7E2
	cmp	word ptr ds:[890Ch], 0	;@6E7E4
	jne	@@54	;@6E7E9
	add	di, 8	;@6E7EB
	jmp	short @@57	;@6E7EE
@@54:	mov	es, word ptr ds:[888Ah]	;@6E7F0
	cmp	byte ptr es:[si+6], 8	;@6E7F4
	ja	@@55	;@6E7F9
	mov	al, byte ptr es:[si+6]	;@6E7FB
	mov	ah, 0	;@6E7FF
	push	ax	;@6E801
	call	dword ptr ds:[8324h]	;@6E802
	push	ax	;@6E806
	jmp	short @@56	;@6E807
@@55:	mov	es, word ptr ds:[888Ah]	;@6E809
	push	word ptr es:[si+0Bh]	;@6E80D
@@56:	call	dword ptr ds:[8380h]	;@6E811
	add	di, ax	;@6E815
	test	di, 1	;@6E817
	je	@@57	;@6E81B
	inc	di	;@6E81D
@@57:	add	si, 1Dh	;@6E81E
@@58:	cmp	si, word ptr ds:[888Eh]	;@6E821
	jb	@@53	;@6E825
	mov	word ptr ds:[8904h], di	;@6E827
	pop	di	;@6E82B
	pop	si	;@6E82C
	pop	bp	;@6E82D
	retf	;@6E82E
L6E82F:	push	bp	;@6E82F
	mov	bp, sp	;@6E830
	sub	sp, 6	;@6E832
	push	si	;@6E835
	push	di	;@6E836
	cmp	byte ptr ds:[890Eh], 4	;@6E837
	jne	@@1	;@6E83C
	mov	word ptr [bp-6], 0	;@6E83E
	jmp	short @@4	;@6E843
@@1:	test	word ptr ds:[890Fh], 1	;@6E845
	je	@@2	;@6E84B
	mov	word ptr [bp-6], 4	;@6E84D
	jmp	short @@3	;@6E852
@@2:	mov	word ptr [bp-6], 2	;@6E854
@@3:	mov	ax, word ptr ds:[8906h]	;@6E859
	add	word ptr [bp-6], ax	;@6E85C
@@4:	mov	ax, word ptr [bp-6]	;@6E85F
	mov	word ptr ds:[8ACAh], ax	;@6E862
	cmp	byte ptr ds:[890Eh], 2	;@6E865
	jne	@@5	;@6E86A
	mov	ax, word ptr ds:[8904h]	;@6E86C
	mov	word ptr [bp-4], ax	;@6E86F
	jmp	short @@6	;@6E872
@@5:	mov	word ptr [bp-4], 0	;@6E874
@@6:	mov	si, 2	;@6E879
	jmp	@@15	;@6E87C
@@7:	mov	es, word ptr ds:[888Ah]	;@6E87F
	cmp	byte ptr es:[si+0Dh], 6	;@6E883
	je	@@8	;@6E888
	jmp	@@14	;@6E88A
@@8:	mov	es, word ptr ds:[888Ah]	;@6E88D
	mov	ax, word ptr es:[si+0Bh]	;@6E891
	mov	word ptr [bp-2], ax	;@6E895
	cmp	byte ptr es:[si+6], 9	;@6E898
	jne	@@9	;@6E89D
	cmp	word ptr ds:[890Ch], 0	;@6E89F
	jne	@@9	;@6E8A4
	mov	di, 8	;@6E8A6
	jmp	short @@11	;@6E8A9
@@9:	mov	es, word ptr ds:[888Ah]	;@6E8AB
	cmp	byte ptr es:[si+6], 8	;@6E8AF
	ja	@@10	;@6E8B4
	mov	al, byte ptr es:[si+6]	;@6E8B6
	mov	ah, 0	;@6E8BA
	push	ax	;@6E8BC
	call	dword ptr ds:[8324h]	;@6E8BD
	mov	word ptr [bp-2], ax	;@6E8C1
@@10:	push	word ptr [bp-2]	;@6E8C4
	call	dword ptr ds:[8380h]	;@6E8C7
	mov	di, ax	;@6E8CB
	test	di, 1	;@6E8CD
	je	@@11	;@6E8D1
	inc	di	;@6E8D3
@@11:	cmp	byte ptr ds:[890Eh], 2	;@6E8D4
	jne	@@12	;@6E8D9
	sub	word ptr [bp-4], di	;@6E8DB
	mov	es, word ptr ds:[888Ah]	;@6E8DE
	mov	ax, word ptr [bp-4]	;@6E8E2
	add	ax, word ptr [bp-6]	;@6E8E5
	mov	word ptr es:[si+0Fh], ax	;@6E8E8
	cmp	word ptr es:[si], 0	;@6E8EC
	je	@@14	;@6E8F0
	push	word ptr es:[si]	;@6E8F2
	push	word ptr es:[si+0Fh]	;@6E8F5
	call	dword ptr ds:[8358h]	;@6E8F9
	jmp	short @@14	;@6E8FD
@@12:	mov	es, word ptr ds:[888Ah]	;@6E8FF
	mov	ax, word ptr [bp-4]	;@6E903
	add	ax, word ptr [bp-6]	;@6E906
	mov	word ptr es:[si+0Fh], ax	;@6E909
	cmp	word ptr es:[si], 0	;@6E90D
	je	@@13	;@6E911
	push	word ptr es:[si]	;@6E913
	push	word ptr es:[si+0Fh]	;@6E916
	call	dword ptr ds:[8358h]	;@6E91A
@@13:	add	word ptr [bp-4], di	;@6E91E
@@14:	add	si, 1Dh	;@6E921
@@15:	cmp	si, word ptr ds:[888Eh]	;@6E924
	jae	@@16	;@6E928
	jmp	@@7	;@6E92A
@@16:	pop	di	;@6E92D
	pop	si	;@6E92E
	mov	sp, bp	;@6E92F
	pop	bp	;@6E931
	retf	;@6E932
EMIT_REGISTER_PARAM_MOVES:	inc	bp	;@6E933
	push	bp	;@6E934
	mov	bp, sp	;@6E935
	sub	sp, 6	;@6E937
	push	si	;@6E93A
	push	di	;@6E93B
	mov	si, 2	;@6E93C
	jmp	@@4	;@6E93F
@@1:	mov	es, word ptr ds:[888Ah]	;@6E942
	cmp	byte ptr es:[si+0Dh], 6	;@6E946
	je	@@2	;@6E94B
	jmp	@@3	;@6E94D
@@2:	mov	es, word ptr ds:[888Ah]	;@6E950
	test	byte ptr es:[si+0Eh], 2	;@6E954
	jne	@@3	;@6E959
	mov	es, word ptr ds:[888Ah]	;@6E95B
	cmp	byte ptr es:[si+6], 9	;@6E95F
	jne	@@3	;@6E964
	cmp	word ptr ds:[890Ch], 0	;@6E966
	jne	@@3	;@6E96B
	mov	ax, 13h	;@6E96D
	push	ax	;@6E970
	push	word ptr es:[si]	;@6E971
	xor	ax, ax	;@6E974
	push	ax	;@6E976
	mov	al, 0	;@6E977
	push	ax	;@6E979
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@6E97A
	mov	word ptr [bp-2], ax	;@6E97F
	mov	bx, word ptr [bp-2]	;@6E982
	shl	bx, 1	;@6E985
	shl	bx, 1	;@6E987
	mov	es, word ptr ds:[889Ch]	;@6E989
	mov	byte ptr es:[bx+2], 0FFh	;@6E98D
	mov	ax, 12h	;@6E992
	push	ax	;@6E995
	mov	es, word ptr ds:[888Ah]	;@6E996
	push	word ptr es:[si]	;@6E99A
	xor	ax, ax	;@6E99D
	push	ax	;@6E99F
	mov	al, 0	;@6E9A0
	push	ax	;@6E9A2
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@6E9A3
	mov	di, ax	;@6E9A8
	mov	bx, di	;@6E9AA
	shl	bx, 1	;@6E9AC
	shl	bx, 1	;@6E9AE
	mov	es, word ptr ds:[889Ch]	;@6E9B0
	mov	byte ptr es:[bx+2], 0FFh	;@6E9B4
	mov	ax, 66h	;@6E9B9
	push	ax	;@6E9BC
	push	word ptr [bp-2]	;@6E9BD
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@6E9C0
	mov	ax, 6Ah	;@6E9C5
	push	ax	;@6E9C8
	push	di	;@6E9C9
	db	9Ah, 2Ah, 0, 8, 5	; lcall 0x508, 0x2a	;@6E9CA
	mov	ax, 57h	;@6E9CF
	push	ax	;@6E9D2
	db	9Ah, 25h, 0, 8, 5	; lcall 0x508, 0x25	;@6E9D3
@@3:	add	si, 1Dh	;@6E9D8
@@4:	cmp	si, word ptr ds:[888Eh]	;@6E9DB
	jae	@@5	;@6E9DF
	jmp	@@1	;@6E9E1
@@5:	mov	si, 2	;@6E9E4
	jmp	@@14	;@6E9E7
@@6:	mov	es, word ptr ds:[888Ah]	;@6E9EA
	cmp	byte ptr es:[si+0Dh], 6	;@6E9EE
	je	@@7	;@6E9F3
	jmp	@@13	;@6E9F5
@@7:	mov	es, word ptr ds:[888Ah]	;@6E9F8
	test	byte ptr es:[si+0Eh], 2	;@6E9FC
	jne	@@8	;@6EA01
	jmp	@@13	;@6EA03
@@8:	mov	es, word ptr ds:[888Ah]	;@6EA06
	mov	al, byte ptr es:[si+7]	;@6EA0A
	mov	byte ptr [bp-5], al	;@6EA0E
	and	byte ptr es:[si+0Eh], 0FDh	;@6EA11
	mov	al, byte ptr es:[si+6]	;@6EA16
	mov	ah, 0	;@6EA1A
	mov	bx, ax	;@6EA1C
	test	byte ptr [bx+9EAh], 2	;@6EA1E
	je	@@9	;@6EA23
	mov	al, byte ptr es:[si+6]	;@6EA25
	mov	ah, 0	;@6EA29
	add	ax, 5Ch	;@6EA2B
	push	ax	;@6EA2E
	push	si	;@6EA2F
	db	9Ah, 34h, 0, 8, 5	; lcall 0x508, 0x34	;@6EA30
	mov	ax, 6Ah	;@6EA35
	push	ax	;@6EA38
	mov	al, byte ptr [bp-5]	;@6EA39
	add	al, 0F1h	;@6EA3C
	push	ax	;@6EA3E
	db	9Ah, 2Fh, 0, 8, 5	; lcall 0x508, 0x2f	;@6EA3F
	jmp	short @@12	;@6EA44
@@9:	mov	es, word ptr ds:[888Ah]	;@6EA46
	cmp	byte ptr es:[si+6], 2	;@6EA4A
	jbe	@@10	;@6EA4F
	mov	ax, 10h	;@6EA51
	push	ax	;@6EA54
	push	word ptr es:[si]	;@6EA55
	xor	ax, ax	;@6EA58
	push	ax	;@6EA5A
	mov	al, 0	;@6EA5B
	push	ax	;@6EA5D
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@6EA5E
	mov	di, ax	;@6EA63
	shl	ax, 1	;@6EA65
	shl	ax, 1	;@6EA67
	mov	word ptr [bp-4], ax	;@6EA69
	mov	es, word ptr ds:[88B4h]	;@6EA6C
	mov	bx, word ptr [bp-4]	;@6EA70
	mov	word ptr es:[bx], si	;@6EA73
	mov	es, word ptr ds:[889Ch]	;@6EA76
	mov	byte ptr es:[bx+2], 0FFh	;@6EA7A
	mov	ax, 9Ch	;@6EA7F
	jmp	short @@11	;@6EA82
@@10:	mov	ax, 0Fh	;@6EA84
	push	ax	;@6EA87
	mov	es, word ptr ds:[888Ah]	;@6EA88
	push	word ptr es:[si]	;@6EA8C
	xor	ax, ax	;@6EA8F
	push	ax	;@6EA91
	mov	al, 0	;@6EA92
	push	ax	;@6EA94
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@6EA95
	mov	di, ax	;@6EA9A
	mov	bx, di	;@6EA9C
	shl	bx, 1	;@6EA9E
	shl	bx, 1	;@6EAA0
	mov	es, word ptr ds:[889Ch]	;@6EAA2
	mov	byte ptr es:[bx+2], 0FFh	;@6EAA6
	mov	ax, 9Bh	;@6EAAB
@@11:	push	ax	;@6EAAE
	mov	al, byte ptr [bp-5]	;@6EAAF
	push	ax	;@6EAB2
	push	di	;@6EAB3
	db	9Ah, 52h, 0, 8, 5	; lcall 0x508, 0x52	;@6EAB4
@@12:	mov	es, word ptr ds:[888Ah]	;@6EAB9
	or	byte ptr es:[si+0Eh], 2	;@6EABD
@@13:	add	si, 1Dh	;@6EAC2
@@14:	cmp	si, word ptr ds:[888Eh]	;@6EAC5
	jae	@@15	;@6EAC9
	jmp	@@6	;@6EACB
@@15:	pop	di	;@6EACE
	pop	si	;@6EACF
	mov	sp, bp	;@6EAD0
	pop	bp	;@6EAD2
	dec	bp	;@6EAD3
	ret	;@6EAD4
O159	ends

G6EAD5	segment byte public 'CODE'
	db	0FCh, 3, 0E3h, 3, 30h, 3, 20h, 3, 9, 3, 0FAh, 2, 0DCh, 2, 0D0h	;@6EAD5
	db	2, 0C4h, 2, 0B8h, 2, 0ACh, 2, 0A0h, 2, 94h, 2, 88h, 2, 7Ch, 2
	db	70h, 2, 2Ch, 2, 24h, 2, 0Ah, 2, 2, 2, 0C2h, 1, 0A9h, 1, 87h, 1
	db	6Eh, 1, 53h, 1, 41h, 1, 26h, 1, 0Eh, 1, 0D3h, 0, 0BFh, 0, 78h
	db	0, 69h, 0, 5Dh, 0, 0F0h, 7, 0D2h, 7, 0C6h, 7, 0BAh, 7, 0AEh, 7
	db	0A2h, 7, 96h, 7, 8Ah, 7, 7Eh, 7, 72h, 7, 66h, 7, 2Ah, 7, 13h, 7
	db	0E8h, 6, 0D2h, 6, 0C6h, 6, 0BAh, 6, 0AEh, 6, 0A2h, 6, 96h, 6, 8Ah
	db	6, 7Eh, 6, 72h, 6, 0C4h, 5, 0BCh, 5, 9Ah, 5, 83h, 5, 62h, 5, 56h
	db	5, 4, 5, 0F0h, 4, 0C7h, 4, 0BEh, 4, 8Ah, 4, 7Eh, 4, 72h, 4, 66h
	db	4, 5Ah, 4, 4Eh, 4, 42h, 4, 36h, 4, 2Ah, 4, 1Eh, 4, 12h, 4, 0F1h
	db	0Bh, 0E5h, 0Bh, 0D9h, 0Bh, 0CDh, 0Bh, 0C1h, 0Bh, 0B5h, 0Bh, 0A9h
	db	0Bh, 9Dh, 0Bh, 91h, 0Bh, 85h, 0Bh, 79h, 0Bh, 63h, 0Bh, 4Ah, 0Bh
	db	0D4h, 0Ah, 0C8h, 0Ah, 0BCh, 0Ah, 0B0h, 0Ah, 0A4h, 0Ah, 98h, 0Ah
	db	8Ch, 0Ah, 80h, 0Ah, 71h, 0Ah, 11h, 0Ah, 0FBh, 9, 0EFh, 9, 0DEh
	db	9, 90h, 9, 8Bh, 9, 73h, 9, 67h, 9, 51h, 9, 38h, 9, 18h, 9, 0FFh
	db	8, 0DDh, 8, 0C6h, 8, 0B7h, 8, 0ABh, 8, 16h, 8, 0FFh, 7, 7, 0Dh
	db	0FFh, 0Ch, 0CBh, 0Ch, 8Fh, 0Ch, 74h, 0Ch, 60h, 0Ch, 4Ch, 0Ch, 2Eh
	db	0Ch, 25h, 0Ch, 97h, 11h, 78h, 11h, 41h, 11h, 22h, 11h, 13h, 11h
	db	0B6h, 10h, 0ADh, 10h, 0A3h, 10h, 86h, 10h, 5Dh, 10h, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0
G6EAD5	ends

O160	segment para public 'CODE'
	assume	cs:O160
NEW_SERIAL_NODE:	push	bp	;@6EBF0
	mov	bp, sp	;@6EBF1
	push	si	;@6EBF3
	push	ds	;@6EBF4
	mov	ax, 83AAh	;@6EBF5
	push	ax	;@6EBF8
	mov	ax, 0Eh	;@6EBF9
	push	ax	;@6EBFC
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@6EBFD
	mov	si, ax	;@6EC02
	mov	es, word ptr ds:[83AAh]	;@6EC04
	mov	ax, word ptr [bp+6]	;@6EC08
	mov	word ptr es:[si], ax	;@6EC0B
	cmp	word ptr ds:[8880h], 0	;@6EC0E
	je	@@1	;@6EC13
	mov	ax, word ptr ds:[8880h]	;@6EC15
	jmp	short @@2	;@6EC18
@@1:	mov	ax, 1	;@6EC1A
@@2:	mov	es, word ptr ds:[83AAh]	;@6EC1D
	mov	word ptr es:[si+8], ax	;@6EC21
	mov	word ptr es:[si+0Ah], 0	;@6EC25
	mov	word ptr es:[si+2], 0	;@6EC2B
	inc	word ptr ds:[88E6h]	;@6EC31
	mov	ax, word ptr ds:[88E6h]	;@6EC35
	mov	word ptr es:[si+4], ax	;@6EC38
	mov	word ptr es:[si+6], 0	;@6EC3C
	pop	si	;@6EC42
	pop	bp	;@6EC43
	retf	2	;@6EC44
	push	bp	;@6EC47
	mov	bp, sp	;@6EC48
	push	si	;@6EC4A
	push	di	;@6EC4B
	push	word ptr [bp+6]	;@6EC4C
	nop	;@6EC4F
	push	cs	;@6EC50
	call	@@12	;@6EC51
	mov	si, ax	;@6EC54
	or	si, si	;@6EC56
	jne	@@3	;@6EC58
	xor	ax, ax	;@6EC5A
	jmp	short @@6	;@6EC5C
@@3:	push	ds	;@6EC5E
	mov	ax, 83AAh	;@6EC5F
	push	ax	;@6EC62
	mov	ax, 0Eh	;@6EC63
	push	ax	;@6EC66
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@6EC67
	mov	di, ax	;@6EC6C
	mov	es, word ptr ds:[83AAh]	;@6EC6E
	mov	ax, word ptr es:[si]	;@6EC72
	mov	word ptr es:[di], ax	;@6EC75
	mov	ax, word ptr ds:[8880h]	;@6EC78
	mov	word ptr es:[di+8], ax	;@6EC7B
	jmp	short @@5	;@6EC7F
@@4:	mov	es, word ptr ds:[83AAh]	;@6EC81
	mov	si, word ptr es:[si+0Ah]	;@6EC85
@@5:	mov	es, word ptr ds:[83AAh]	;@6EC89
	cmp	word ptr es:[si+0Ah], 0	;@6EC8D
	jne	@@4	;@6EC92
	mov	word ptr es:[di+0Ah], si	;@6EC94
	mov	word ptr es:[di+2], 0	;@6EC98
	mov	ax, word ptr [bp+6]	;@6EC9E
	mov	word ptr es:[di+4], ax	;@6ECA1
	mov	word ptr es:[di+6], 0	;@6ECA5
	mov	ax, word ptr es:[di+4]	;@6ECAB
@@6:	pop	di	;@6ECAF
	pop	si	;@6ECB0
	pop	bp	;@6ECB1
	retf	2	;@6ECB2
	push	bp	;@6ECB5
	mov	bp, sp	;@6ECB6
	push	si	;@6ECB8
	push	di	;@6ECB9
	push	word ptr [bp+6]	;@6ECBA
	nop	;@6ECBD
	push	cs	;@6ECBE
	call	@@12	;@6ECBF
	mov	si, ax	;@6ECC2
	or	si, si	;@6ECC4
	jne	@@7	;@6ECC6
	xor	ax, ax	;@6ECC8
	jmp	short @@11	;@6ECCA
@@7:	mov	es, word ptr ds:[83AAh]	;@6ECCC
	mov	ax, word ptr es:[si+8]	;@6ECD0
	cmp	ax, word ptr ds:[8880h]	;@6ECD4
	je	@@8	;@6ECD8
	push	word ptr es:[si]	;@6ECDA
	push	cs	;@6ECDD
	call	NEW_SERIAL_NODE	;@6ECDE
	jmp	short @@11	;@6ECE1
@@8:	push	ds	;@6ECE3
	mov	ax, 83AAh	;@6ECE4
	push	ax	;@6ECE7
	mov	ax, 0Eh	;@6ECE8
	push	ax	;@6ECEB
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@6ECEC
	mov	di, ax	;@6ECF1
	mov	es, word ptr ds:[83AAh]	;@6ECF3
	mov	ax, word ptr es:[si]	;@6ECF7
	mov	word ptr es:[di], ax	;@6ECFA
	mov	ax, word ptr es:[si+8]	;@6ECFD
	mov	word ptr es:[di+8], ax	;@6ED01
	jmp	short @@10	;@6ED05
@@9:	mov	es, word ptr ds:[83AAh]	;@6ED07
	mov	si, word ptr es:[si+0Ah]	;@6ED0B
@@10:	mov	es, word ptr ds:[83AAh]	;@6ED0F
	cmp	word ptr es:[si+0Ah], 0	;@6ED13
	jne	@@9	;@6ED18
	mov	word ptr es:[di+0Ah], si	;@6ED1A
	mov	word ptr es:[di+2], 0	;@6ED1E
	inc	word ptr ds:[88E6h]	;@6ED24
	mov	ax, word ptr ds:[88E6h]	;@6ED28
	mov	word ptr es:[di+4], ax	;@6ED2B
	mov	word ptr es:[di+6], 0	;@6ED2F
@@11:	pop	di	;@6ED35
	pop	si	;@6ED36
	pop	bp	;@6ED37
	retf	2	;@6ED38
@@12:	push	bp	;@6ED3B
	mov	bp, sp	;@6ED3C
	push	si	;@6ED3E
	push	di	;@6ED3F
	mov	dx, word ptr [bp+6]	;@6ED40
	xor	di, di	;@6ED43
	mov	si, 2	;@6ED45
	jmp	short @@15	;@6ED48
@@13:	mov	es, word ptr ds:[83AAh]	;@6ED4A
	mov	ax, word ptr es:[si+4]	;@6ED4E
	cmp	ax, dx	;@6ED52
	jne	@@14	;@6ED54
	mov	di, si	;@6ED56
@@14:	add	si, 0Eh	;@6ED58
@@15:	cmp	si, word ptr ds:[83AEh]	;@6ED5B
	jb	@@13	;@6ED5F
	mov	ax, di	;@6ED61
	pop	di	;@6ED63
	pop	si	;@6ED64
	pop	bp	;@6ED65
	retf	2	;@6ED66
O160	ends

G6ED69	segment byte public 'CODE'
	db	0FFh, 0, 7Ah, 0, 10h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@6ED69
	db	0, 0, 0, 0
G6ED69	ends

O161	segment para public 'CODE'
	assume	cs:O161
L6ED80:	push	bp	;@6ED80
	mov	bp, sp	;@6ED81
	mov	word ptr ds:[8D44h], 0	;@6ED83
	mov	word ptr ds:[8D4Dh], 0	;@6ED89
	push	word ptr [bp+6]	;@6ED8F
	call	EMIT_INSN_OPTIMIZED	;@6ED92
	pop	bp	;@6ED95
	retf	2	;@6ED96
	push	bp	;@6ED99
	mov	bp, sp	;@6ED9A
	push	ds	;@6ED9C
	mov	ax, 8D44h	;@6ED9D
	push	ax	;@6EDA0
	xor	ax, ax	;@6EDA1
	push	ax	;@6EDA3
	mov	ax, 9	;@6EDA4
	push	ax	;@6EDA7
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@6EDA8
	mov	byte ptr ds:[8D47h], 0FFh	;@6EDAD
	mov	byte ptr ds:[8D46h], 0FFh	;@6EDB2
	mov	word ptr ds:[8D44h], 5	;@6EDB7
	mov	byte ptr ds:[8D48h], 0Ah	;@6EDBD
	mov	ax, word ptr [bp+8]	;@6EDC2
	mov	word ptr ds:[8D49h], ax	;@6EDC5
	mov	word ptr ds:[8D4Dh], 1	;@6EDC8
	mov	al, byte ptr [bp+6]	;@6EDCE
	mov	byte ptr ds:[8D51h], al	;@6EDD1
	push	word ptr [bp+0Ah]	;@6EDD4
	call	EMIT_INSN_OPTIMIZED	;@6EDD7
	pop	bp	;@6EDDA
	retf	6	;@6EDDB
	push	bp	;@6EDDE
	mov	bp, sp	;@6EDDF
	push	ds	;@6EDE1
	mov	ax, 8D4Dh	;@6EDE2
	push	ax	;@6EDE5
	xor	ax, ax	;@6EDE6
	push	ax	;@6EDE8
	mov	ax, 9	;@6EDE9
	push	ax	;@6EDEC
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@6EDED
	mov	byte ptr ds:[8D50h], 0FFh	;@6EDF2
	mov	byte ptr ds:[8D4Fh], 0FFh	;@6EDF7
	mov	word ptr ds:[8D4Dh], 5	;@6EDFC
	mov	byte ptr ds:[8D51h], 0Ah	;@6EE02
	mov	ax, word ptr [bp+6]	;@6EE07
	mov	word ptr ds:[8D52h], ax	;@6EE0A
	mov	word ptr ds:[8D44h], 1	;@6EE0D
	mov	al, byte ptr [bp+8]	;@6EE13
	mov	byte ptr ds:[8D48h], al	;@6EE16
	push	word ptr [bp+0Ah]	;@6EE19
	call	EMIT_INSN_OPTIMIZED	;@6EE1C
	pop	bp	;@6EE1F
	retf	6	;@6EE20
@@1:	push	bp	;@6EE23
	mov	bp, sp	;@6EE24
	mov	word ptr ds:[8D44h], 1	;@6EE26
	mov	al, byte ptr [bp+6]	;@6EE2C
	mov	byte ptr ds:[8D48h], al	;@6EE2F
	mov	word ptr ds:[8D4Dh], 0	;@6EE32
	push	word ptr [bp+8]	;@6EE38
	call	EMIT_INSN_OPTIMIZED	;@6EE3B
	pop	bp	;@6EE3E
	retf	4	;@6EE3F
	push	bp	;@6EE42
	mov	bp, sp	;@6EE43
	mov	ax, 8D44h	;@6EE45
	push	ax	;@6EE48
	push	word ptr [bp+6]	;@6EE49
	call	OPERAND_FROM_NODE	;@6EE4C
	mov	word ptr ds:[8D4Dh], 0	;@6EE4F
	push	word ptr [bp+8]	;@6EE55
	call	EMIT_INSN_OPTIMIZED	;@6EE58
	pop	bp	;@6EE5B
	retf	4	;@6EE5C
@@2:	push	bp	;@6EE5F
	mov	bp, sp	;@6EE60
	cmp	byte ptr [bp+8], 0Ch	;@6EE62
	jl	@@3	;@6EE66
	cmp	byte ptr [bp+6], 0Ch	;@6EE68
	jl	@@3	;@6EE6C
	mov	al, byte ptr [bp+8]	;@6EE6E
	cmp	al, byte ptr [bp+6]	;@6EE71
	je	@@4	;@6EE74
	mov	ax, 94h	;@6EE76
	push	ax	;@6EE79
	mov	al, byte ptr [bp+6]	;@6EE7A
	push	ax	;@6EE7D
	push	cs	;@6EE7E
	call	@@1	;@6EE7F
	mov	ax, 7Fh	;@6EE82
	push	ax	;@6EE85
	mov	al, byte ptr [bp+8]	;@6EE86
	push	ax	;@6EE89
	push	cs	;@6EE8A
	call	@@1	;@6EE8B
	jmp	short @@4	;@6EE8E
@@3:	mov	word ptr ds:[8D44h], 1	;@6EE90
	mov	al, byte ptr [bp+8]	;@6EE96
	mov	byte ptr ds:[8D48h], al	;@6EE99
	mov	word ptr ds:[8D4Dh], 1	;@6EE9C
	mov	al, byte ptr [bp+6]	;@6EEA2
	mov	byte ptr ds:[8D51h], al	;@6EEA5
	push	word ptr [bp+0Ah]	;@6EEA8
	call	EMIT_INSN_OPTIMIZED	;@6EEAB
@@4:	pop	bp	;@6EEAE
	retf	6	;@6EEAF
	push	bp	;@6EEB2
	mov	bp, sp	;@6EEB3
	push	si	;@6EEB5
	mov	si, word ptr [bp+0Ah]	;@6EEB6
	mov	word ptr ds:[8D44h], 1	;@6EEB9
	mov	al, byte ptr [bp+8]	;@6EEBF
	mov	byte ptr ds:[8D48h], al	;@6EEC2
	mov	ax, 8D4Dh	;@6EEC5
	push	ax	;@6EEC8
	push	word ptr [bp+6]	;@6EEC9
	call	OPERAND_FROM_NODE	;@6EECC
	cmp	word ptr ds:[8D4Dh], 1	;@6EECF
	jne	@@5	;@6EED4
	push	si	;@6EED6
	mov	al, byte ptr ds:[8D48h]	;@6EED7
	push	ax	;@6EEDA
	mov	al, byte ptr ds:[8D51h]	;@6EEDB
	push	ax	;@6EEDE
	push	cs	;@6EEDF
	call	@@2	;@6EEE0
	jmp	short @@6	;@6EEE3
@@5:	push	si	;@6EEE5
	call	EMIT_INSN_OPTIMIZED	;@6EEE6
@@6:	pop	si	;@6EEE9
	pop	bp	;@6EEEA
	retf	6	;@6EEEB
	push	bp	;@6EEEE
	mov	bp, sp	;@6EEEF
	mov	word ptr ds:[8D44h], 1	;@6EEF1
	mov	al, byte ptr [bp+8]	;@6EEF7
	mov	byte ptr ds:[8D48h], al	;@6EEFA
	mov	word ptr ds:[8D4Dh], 4	;@6EEFD
	mov	ax, word ptr [bp+6]	;@6EF03
	mov	word ptr ds:[8D52h], ax	;@6EF06
	push	word ptr [bp+0Ah]	;@6EF09
	call	EMIT_INSN_OPTIMIZED	;@6EF0C
	pop	bp	;@6EF0F
	retf	6	;@6EF10
	push	bp	;@6EF13
	mov	bp, sp	;@6EF14
	mov	ax, 8D44h	;@6EF16
	push	ax	;@6EF19
	push	word ptr [bp+8]	;@6EF1A
	call	OPERAND_FROM_NODE	;@6EF1D
	mov	word ptr ds:[8D4Dh], 1	;@6EF20
	mov	al, byte ptr [bp+6]	;@6EF26
	mov	byte ptr ds:[8D51h], al	;@6EF29
	push	word ptr [bp+0Ah]	;@6EF2C
	call	EMIT_INSN_OPTIMIZED	;@6EF2F
	pop	bp	;@6EF32
	retf	6	;@6EF33
	push	bp	;@6EF36
	mov	bp, sp	;@6EF37
	mov	ax, 8D44h	;@6EF39
	push	ax	;@6EF3C
	push	word ptr [bp+8]	;@6EF3D
	call	OPERAND_FROM_NODE	;@6EF40
	mov	ax, 8D4Dh	;@6EF43
	push	ax	;@6EF46
	push	word ptr [bp+6]	;@6EF47
	call	OPERAND_FROM_NODE	;@6EF4A
	push	word ptr [bp+0Ah]	;@6EF4D
	call	EMIT_INSN_OPTIMIZED	;@6EF50
	pop	bp	;@6EF53
	retf	6	;@6EF54
	push	bp	;@6EF57
	mov	bp, sp	;@6EF58
	mov	ax, 8D44h	;@6EF5A
	push	ax	;@6EF5D
	push	word ptr [bp+8]	;@6EF5E
	call	OPERAND_FROM_NODE	;@6EF61
	mov	word ptr ds:[8D4Dh], 4	;@6EF64
	mov	ax, word ptr [bp+6]	;@6EF6A
	mov	word ptr ds:[8D52h], ax	;@6EF6D
	push	word ptr [bp+0Ah]	;@6EF70
	call	EMIT_INSN_OPTIMIZED	;@6EF73
	pop	bp	;@6EF76
	retf	6	;@6EF77
	push	bp	;@6EF7A
	mov	bp, sp	;@6EF7B
	push	si	;@6EF7D
	mov	si, word ptr [bp+6]	;@6EF7E
	push	ds	;@6EF81
	mov	ax, 8D44h	;@6EF82
	push	ax	;@6EF85
	xor	ax, ax	;@6EF86
	push	ax	;@6EF88
	mov	ax, 9	;@6EF89
	push	ax	;@6EF8C
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@6EF8D
	mov	word ptr ds:[8D44h], 5	;@6EF92
	mov	byte ptr ds:[8D48h], 0Ah	;@6EF98
	mov	byte ptr ds:[8D47h], 0FFh	;@6EF9D
	mov	byte ptr ds:[8D46h], 0FFh	;@6EFA2
	mov	es, word ptr ds:[888Ah]	;@6EFA7
	mov	ax, word ptr es:[si+0Fh]	;@6EFAB
	mov	word ptr ds:[8D49h], ax	;@6EFAF
	mov	word ptr ds:[8D4Dh], 0	;@6EFB2
	push	word ptr [bp+8]	;@6EFB8
	call	EMIT_INSN_OPTIMIZED	;@6EFBB
	pop	si	;@6EFBE
	pop	bp	;@6EFBF
	retf	4	;@6EFC0
EMIT_INSN_OPTIMIZED:	inc	bp	;@6EFC3
	push	bp	;@6EFC4
	mov	bp, sp	;@6EFC5
	sub	sp, 1Ch	;@6EFC7
	push	si	;@6EFCA
	mov	si, word ptr [bp+4]	;@6EFCB
	cmp	byte ptr ds:[8ACDh], 0	;@6EFCE
	jne	@@1	;@6EFD3
	jmp	@@4	;@6EFD5
@@1:	cmp	si, 9Ch	;@6EFD8
	jne	@@2	;@6EFDC
	mov	al, byte ptr ds:[8D3Eh]	;@6EFDE
	cmp	al, byte ptr ds:[8D51h]	;@6EFE1
	jne	@@2	;@6EFE5
	mov	al, byte ptr ds:[8D3Dh]	;@6EFE7
	cmp	al, byte ptr ds:[8D50h]	;@6EFEA
	jne	@@2	;@6EFEE
	mov	al, byte ptr ds:[8D3Ch]	;@6EFF0
	cmp	al, byte ptr ds:[8D4Fh]	;@6EFF3
	jne	@@2	;@6EFF7
	mov	ax, word ptr ds:[8D41h]	;@6EFF9
	cmp	ax, word ptr ds:[8D54h]	;@6EFFC
	jne	@@2	;@6F000
	mov	ax, word ptr ds:[8D52h]	;@6F002
	inc	ax	;@6F005
	inc	ax	;@6F006
	cmp	ax, word ptr ds:[8D3Fh]	;@6F007
	jne	@@2	;@6F00B
	mov	si, 96h	;@6F00D
	jmp	short @@3	;@6F010
@@2:	push	ss	;@6F012
	lea	ax, [bp-1Ch]	;@6F013
	push	ax	;@6F016
	push	ds	;@6F017
	mov	ax, 8D44h	;@6F018
	push	ax	;@6F01B
	mov	ax, 1Bh	;@6F01C
	push	ax	;@6F01F
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@6F020
	mov	word ptr ds:[8D44h], 1	;@6F025
	mov	byte ptr ds:[8D48h], 0Ch	;@6F02B
	mov	ax, 8D4Dh	;@6F030
	push	ds	;@6F033
	push	ax	;@6F034
	mov	ax, 8D3Ah	;@6F035
	push	ds	;@6F038
	push	ax	;@6F039
	mov	cx, 9	;@6F03A
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@6F03D
	mov	ax, 9Ch	;@6F042
	push	ax	;@6F045
	call	dword ptr ds:[8A10h]	;@6F046
	push	ds	;@6F04A
	mov	ax, 8D44h	;@6F04B
	push	ax	;@6F04E
	push	ss	;@6F04F
	lea	ax, [bp-1Ch]	;@6F050
	push	ax	;@6F053
	mov	ax, 1Bh	;@6F054
	push	ax	;@6F057
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@6F058
@@3:	mov	byte ptr ds:[8ACDh], 0	;@6F05D
@@4:	mov	ax, si	;@6F062
	cmp	ax, 93h	;@6F064
	jne	@@5	;@6F067
	jmp	@@22	;@6F069
@@5:	jg	@@11	;@6F06C
	cmp	ax, 28h	;@6F06E
	jne	@@6	;@6F071
	jmp	@@36	;@6F073
@@6:	jg	@@10	;@6F076
	cmp	ax, 1Eh	;@6F078
	jne	@@7	;@6F07B
	jmp	@@32	;@6F07D
@@7:	cmp	ax, 1Fh	;@6F080
	jne	@@8	;@6F083
	jmp	@@32	;@6F085
@@8:	cmp	ax, 27h	;@6F088
	jne	@@9	;@6F08B
	jmp	@@36	;@6F08D
@@9:	jmp	@@39	;@6F090
@@10:	cmp	ax, 57h	;@6F093
	je	@@17	;@6F096
	cmp	ax, 80h	;@6F098
	je	@@18	;@6F09B
	cmp	ax, 81h	;@6F09D
	je	@@18	;@6F0A0
	jmp	@@39	;@6F0A2
@@11:	cmp	ax, 9Bh	;@6F0A5
	jne	@@12	;@6F0A8
	jmp	@@25	;@6F0AA
@@12:	jg	@@14	;@6F0AD
	cmp	ax, 97h	;@6F0AF
	jne	@@13	;@6F0B2
	jmp	@@25	;@6F0B4
@@13:	cmp	ax, 98h	;@6F0B7
	je	@@23	;@6F0BA
	cmp	ax, 99h	;@6F0BC
	je	@@23	;@6F0BF
	jmp	@@39	;@6F0C1
@@14:	cmp	ax, 9Ch	;@6F0C4
	je	@@23	;@6F0C7
	cmp	ax, 0AEh	;@6F0C9
	jne	@@15	;@6F0CC
	jmp	@@40	;@6F0CE
@@15:	cmp	ax, 0B1h	;@6F0D1
	jne	@@16	;@6F0D4
	jmp	@@40	;@6F0D6
@@16:	jmp	@@39	;@6F0D9
@@17:	mov	byte ptr ds:[8ACCh], 1	;@6F0DC
	jmp	@@40	;@6F0E1
@@18:	cmp	word ptr ds:[8D44h], 1	;@6F0E4
	je	@@19	;@6F0E9
	jmp	@@39	;@6F0EB
@@19:	cmp	word ptr ds:[8D4Dh], 4	;@6F0EE
	je	@@20	;@6F0F3
	jmp	@@39	;@6F0F5
@@20:	cmp	word ptr ds:[8D52h], 0	;@6F0F8
	je	@@21	;@6F0FD
	jmp	@@39	;@6F0FF
@@21:	add	si, -34h	;@6F102
	mov	word ptr ds:[8D4Dh], 1	;@6F105
	mov	al, byte ptr ds:[8D48h]	;@6F10B
	mov	byte ptr ds:[8D51h], al	;@6F10E
	jmp	@@39	;@6F111
@@22:	mov	si, 94h	;@6F114
	jmp	@@39	;@6F117
@@23:	cmp	word ptr ds:[8D44h], 1	;@6F11A
	jne	@@24	;@6F11F
	cmp	byte ptr ds:[8D48h], 0Ch	;@6F121
	jne	@@24	;@6F126
	cmp	word ptr ds:[8D4Dh], 5	;@6F128
	jne	@@24	;@6F12D
	mov	ax, 8D3Ah	;@6F12F
	push	ds	;@6F132
	push	ax	;@6F133
	mov	ax, 8D4Dh	;@6F134
	push	ds	;@6F137
	push	ax	;@6F138
	mov	cx, 9	;@6F139
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@6F13C
	mov	byte ptr ds:[8ACDh], 1	;@6F141
	jmp	@@40	;@6F146
@@24:	cmp	word ptr ds:[8D44h], 1	;@6F149
	jne	@@25	;@6F14E
	cmp	word ptr ds:[8D4Dh], 4	;@6F150
	jne	@@25	;@6F155
	cmp	word ptr ds:[8D52h], 0	;@6F157
	jne	@@25	;@6F15C
	mov	si, 4Fh	;@6F15E
	mov	word ptr ds:[8D4Dh], 1	;@6F161
	mov	al, byte ptr ds:[8D48h]	;@6F167
	mov	byte ptr ds:[8D51h], al	;@6F16A
	jmp	@@39	;@6F16D
@@25:	cmp	word ptr ds:[8D44h], 1	;@6F170
	je	@@26	;@6F175
	jmp	@@39	;@6F177
@@26:	cmp	word ptr ds:[8D4Dh], 1	;@6F17A
	je	@@27	;@6F17F
	jmp	@@39	;@6F181
@@27:	mov	al, byte ptr ds:[8D48h]	;@6F184
	cmp	al, byte ptr ds:[8D51h]	;@6F187
	jne	@@28	;@6F18B
	jmp	@@40	;@6F18D
@@28:	cmp	si, 9Ch	;@6F190
	jne	@@29	;@6F194
	jmp	@@39	;@6F196
@@29:	cmp	si, 98h	;@6F199
	jne	@@30	;@6F19D
	jmp	@@39	;@6F19F
@@30:	cmp	byte ptr ds:[8D51h], 7	;@6F1A2
	jg	@@31	;@6F1A7
	jmp	@@39	;@6F1A9
@@31:	mov	si, 9Ch	;@6F1AC
	mov	al, byte ptr ds:[8D48h]	;@6F1AF
	mov	byte ptr ds:[8D48h], al	;@6F1B2
	jmp	@@39	;@6F1B5
@@32:	cmp	word ptr ds:[8D4Dh], 4	;@6F1B8
	je	@@33	;@6F1BD
	jmp	@@39	;@6F1BF
@@33:	cmp	word ptr ds:[8D52h], 1	;@6F1C2
	jne	@@34	;@6F1C7
	mov	word ptr ds:[8D4Dh], 0	;@6F1C9
	add	si, 3Ah	;@6F1CF
	jmp	@@39	;@6F1D2
@@34:	cmp	word ptr ds:[8D52h], 2	;@6F1D5
	jne	@@35	;@6F1DA
	cmp	word ptr ds:[8D44h], 1	;@6F1DC
	jne	@@35	;@6F1E1
	cmp	si, 1Fh	;@6F1E3
	jne	@@35	;@6F1E6
	mov	word ptr ds:[8D4Dh], 0	;@6F1E8
	add	si, 3Ah	;@6F1EE
	push	si	;@6F1F1
	call	EMIT_INSN_OPTIMIZED	;@6F1F2
	jmp	short @@39	;@6F1F5
@@35:	cmp	word ptr ds:[8D52h], -1	;@6F1F7
	jne	@@39	;@6F1FC
	mov	word ptr ds:[8D4Dh], 0	;@6F1FE
	add	si, 3Ch	;@6F204
	jmp	short @@39	;@6F207
@@36:	cmp	word ptr ds:[8D4Dh], 4	;@6F209
	jne	@@39	;@6F20E
	cmp	word ptr ds:[8D52h], 1	;@6F210
	jne	@@37	;@6F215
	mov	word ptr ds:[8D4Dh], 0	;@6F217
	add	si, 33h	;@6F21D
	jmp	short @@39	;@6F220
@@37:	cmp	word ptr ds:[8D52h], 2	;@6F222
	jne	@@38	;@6F227
	cmp	word ptr ds:[8D44h], 1	;@6F229
	jne	@@38	;@6F22E
	cmp	si, 28h	;@6F230
	jne	@@38	;@6F233
	mov	word ptr ds:[8D4Dh], 0	;@6F235
	add	si, 33h	;@6F23B
	push	si	;@6F23E
	call	EMIT_INSN_OPTIMIZED	;@6F23F
	jmp	short @@39	;@6F242
@@38:	cmp	word ptr ds:[8D52h], -1	;@6F244
	jne	@@39	;@6F249
	mov	word ptr ds:[8D4Dh], 0	;@6F24B
	add	si, 31h	;@6F251
@@39:	push	si	;@6F254
	call	FLUSH_PENDING_MARKER	;@6F255
	push	si	;@6F258
	call	dword ptr ds:[8A10h]	;@6F259
@@40:	pop	si	;@6F25D
	mov	sp, bp	;@6F25E
	pop	bp	;@6F260
	dec	bp	;@6F261
	ret	2	;@6F262
FLUSH_PENDING_MARKER:	inc	bp	;@6F265
	push	bp	;@6F266
	mov	bp, sp	;@6F267
	sub	sp, 4	;@6F269
	push	si	;@6F26C
	push	di	;@6F26D
	mov	si, word ptr [bp+4]	;@6F26E
	mov	al, byte ptr ds:[8ACCh]	;@6F271
	cbw	;@6F274
	or	ax, ax	;@6F275
	jne	@@1	;@6F277
	jmp	@@4	;@6F279
@@1:	mov	ax, si	;@6F27C
	mov	dx, 13h	;@6F27E
	imul	dx	;@6F281
	add	ax, 3FB8h	;@6F283
	mov	di, ax	;@6F286
	cmp	word ptr ds:[8D44h], 5	;@6F288
	je	@@2	;@6F28D
	cmp	word ptr ds:[8D4Dh], 5	;@6F28F
	je	@@2	;@6F294
	cmp	si, 7Eh	;@6F296
	je	@@2	;@6F299
	cmp	si, 7Fh	;@6F29B
	je	@@2	;@6F29E
	cmp	si, 0A3h	;@6F2A0
	je	@@2	;@6F2A4
	cmp	si, 0A2h	;@6F2A6
	je	@@2	;@6F2AA
	cmp	si, 0A1h	;@6F2AC
	je	@@2	;@6F2B0
	cmp	word ptr ds:[8D44h], 1	;@6F2B2
	jne	@@4	;@6F2B7
	cmp	byte ptr ds:[8D48h], 0Bh	;@6F2B9
	jne	@@4	;@6F2BE
@@2:	mov	ax, word ptr [di+3]	;@6F2C0
	and	ax, 2	;@6F2C3
	or	ax, 0	;@6F2C6
	jne	@@3	;@6F2C9
	mov	ax, word ptr ds:[8D44h]	;@6F2CB
	mov	word ptr [bp-2], ax	;@6F2CE
	mov	ax, word ptr ds:[8D4Dh]	;@6F2D1
	mov	word ptr [bp-4], ax	;@6F2D4
	mov	word ptr ds:[8D44h], 0	;@6F2D7
	mov	word ptr ds:[8D4Dh], 0	;@6F2DD
	mov	ax, 57h	;@6F2E3
	push	ax	;@6F2E6
	call	dword ptr ds:[8A10h]	;@6F2E7
	mov	ax, word ptr [bp-2]	;@6F2EB
	mov	word ptr ds:[8D44h], ax	;@6F2EE
	mov	ax, word ptr [bp-4]	;@6F2F1
	mov	word ptr ds:[8D4Dh], ax	;@6F2F4
@@3:	mov	byte ptr ds:[8ACCh], 0	;@6F2F7
@@4:	pop	di	;@6F2FC
	pop	si	;@6F2FD
	mov	sp, bp	;@6F2FE
	pop	bp	;@6F300
	dec	bp	;@6F301
	ret	2	;@6F302
OPERAND_FROM_NODE:	inc	bp	;@6F305
	push	bp	;@6F306
	mov	bp, sp	;@6F307
	sub	sp, 4	;@6F309
	push	si	;@6F30C
	push	di	;@6F30D
	mov	si, word ptr [bp+6]	;@6F30E
	push	ds	;@6F311
	push	si	;@6F312
	xor	ax, ax	;@6F313
	push	ax	;@6F315
	mov	ax, 9	;@6F316
	push	ax	;@6F319
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@6F31A
	mov	byte ptr [si+2], 0FFh	;@6F31F
	mov	byte ptr [si+4], 0FFh	;@6F323
	mov	byte ptr [si+3], 0FFh	;@6F327
	mov	ax, word ptr [bp+4]	;@6F32B
	shl	ax, 1	;@6F32E
	shl	ax, 1	;@6F330
	mov	di, ax	;@6F332
	mov	es, word ptr ds:[889Ch]	;@6F334
	cmp	byte ptr es:[di+2], 0FFh	;@6F338
	je	@@1	;@6F33D
	mov	word ptr [si], 1	;@6F33F
	mov	al, byte ptr es:[di+2]	;@6F343
	mov	byte ptr [si+4], al	;@6F347
	jmp	@@27	;@6F34A
@@1:	mov	es, word ptr ds:[889Ch]	;@6F34D
	mov	al, byte ptr es:[di]	;@6F351
	mov	ah, 0	;@6F354
	cmp	ax, 14h	;@6F356
	jne	@@2	;@6F359
	jmp	@@17	;@6F35B
@@2:	jg	@@4	;@6F35E
	sub	ax, 7	;@6F360
	mov	bx, ax	;@6F363
	cmp	bx, 0Ch	;@6F365
	jbe	@@3	;@6F368
	jmp	@@26	;@6F36A
@@3:	shl	bx, 1	;@6F36D
	jmp	word ptr cs:[bx+82Dh]	;@6F36F
@@4:	cmp	ax, 1Bh	;@6F374
	jne	@@5	;@6F377
	jmp	@@22	;@6F379
@@5:	jg	@@7	;@6F37C
	sub	ax, 15h	;@6F37E
	mov	bx, ax	;@6F381
	cmp	bx, 5	;@6F383
	jbe	@@6	;@6F386
	jmp	@@26	;@6F388
@@6:	shl	bx, 1	;@6F38B
	jmp	word ptr cs:[bx+821h]	;@6F38D
@@7:	cmp	ax, 7Bh	;@6F392
	jne	@@8	;@6F395
	jmp	@@16	;@6F397
@@8:	jg	@@11	;@6F39A
	cmp	ax, 77h	;@6F39C
	jne	@@9	;@6F39F
	jmp	@@17	;@6F3A1
@@9:	cmp	ax, 78h	;@6F3A4
	jne	@@10	;@6F3A7
	jmp	@@17	;@6F3A9
@@10:	jmp	@@26	;@6F3AC
@@11:	cmp	ax, 7Ch	;@6F3AF
	je	@@13	;@6F3B2
	cmp	ax, 0B2h	;@6F3B4
	je	@@12	;@6F3B7
	jmp	@@26	;@6F3B9
	mov	word ptr [si], 1	;@6F3BC
	mov	es, word ptr ds:[88B4h]	;@6F3C0
	mov	al, byte ptr es:[di]	;@6F3C4
	mov	byte ptr [si+4], al	;@6F3C7
	jmp	@@27	;@6F3CA
@@12:	mov	es, word ptr ds:[88B4h]	;@6F3CD
	mov	ax, word ptr es:[di]	;@6F3D1
	sub	ax, word ptr ds:[8902h]	;@6F3D4
	sub	ax, word ptr ds:[8AD2h]	;@6F3D8
	mov	word ptr [si+5], ax	;@6F3DC
	mov	byte ptr [si+4], 0Ah	;@6F3DF
	jmp	@@26	;@6F3E3
@@13:	mov	word ptr [si], 2	;@6F3E6
	mov	es, word ptr ds:[88B4h]	;@6F3EA
	mov	ax, word ptr es:[di+2]	;@6F3EE
	mov	word ptr [si+5], ax	;@6F3F2
	mov	bx, word ptr es:[di]	;@6F3F5
	mov	es, word ptr ds:[888Ah]	;@6F3F8
	cmp	byte ptr es:[bx+0Dh], 5	;@6F3FC
	je	@@14	;@6F401
	mov	es, word ptr ds:[88B4h]	;@6F403
	mov	bx, word ptr es:[di]	;@6F407
	mov	es, word ptr ds:[888Ah]	;@6F40A
	cmp	byte ptr es:[bx+0Dh], 6	;@6F40E
	jne	@@15	;@6F413
@@14:	mov	byte ptr [si+4], 0Ah	;@6F415
	mov	es, word ptr ds:[88B4h]	;@6F419
	mov	bx, word ptr es:[di]	;@6F41D
	mov	es, word ptr ds:[888Ah]	;@6F420
	mov	ax, word ptr [si+5]	;@6F424
	add	ax, word ptr es:[bx+0Fh]	;@6F427
	mov	word ptr [si+5], ax	;@6F42B
	jmp	@@26	;@6F42E
@@15:	mov	es, word ptr ds:[88B4h]	;@6F431
	mov	bx, word ptr es:[di]	;@6F435
	mov	es, word ptr ds:[888Ah]	;@6F438
	mov	ax, word ptr es:[bx]	;@6F43C
	mov	word ptr [si+7], ax	;@6F43F
	jmp	@@27	;@6F442
@@16:	mov	word ptr [si], 3	;@6F445
	mov	es, word ptr ds:[88B4h]	;@6F449
	mov	bx, word ptr es:[di]	;@6F44D
	mov	es, word ptr ds:[888Ah]	;@6F450
	mov	ax, word ptr es:[bx]	;@6F454
	mov	word ptr [si+7], ax	;@6F457
	jmp	@@27	;@6F45A
@@17:	mov	es, word ptr ds:[88B4h]	;@6F45D
	mov	ax, word ptr es:[di]	;@6F461
	mov	word ptr [bp-4], ax	;@6F464
	mov	bx, word ptr [bp-4]	;@6F467
	mov	es, word ptr ds:[888Ah]	;@6F46A
	cmp	byte ptr es:[bx+0Dh], 5	;@6F46E
	je	@@18	;@6F473
	cmp	byte ptr es:[bx+0Dh], 6	;@6F475
	jne	@@21	;@6F47A
@@18:	mov	bx, word ptr [bp-4]	;@6F47C
	mov	es, word ptr ds:[888Ah]	;@6F47F
	test	byte ptr es:[bx+0Eh], 2	;@6F483
	je	@@20	;@6F488
	mov	al, byte ptr es:[bx+7]	;@6F48A
	mov	byte ptr [si+4], al	;@6F48E
	mov	word ptr [si], 1	;@6F491
	mov	es, word ptr ds:[889Ch]	;@6F495
	mov	al, byte ptr es:[di]	;@6F499
	mov	ah, 0	;@6F49C
	mov	dx, 13h	;@6F49E
	imul	dx	;@6F4A1
	mov	bx, ax	;@6F4A3
	mov	ax, word ptr [bx+3FBBh]	;@6F4A5
	and	ax, 2	;@6F4A9
	or	ax, 0	;@6F4AC
	jne	@@19	;@6F4AF
	cmp	byte ptr [si+4], 10h	;@6F4B1
	jge	@@19	;@6F4B5
	jmp	@@27	;@6F4B7
@@19:	mov	es, word ptr ds:[889Ch]	;@6F4BA
	mov	al, byte ptr es:[di+3]	;@6F4BE
	and	al, 3Fh	;@6F4C2
	add	al, byte ptr [si+4]	;@6F4C4
	add	al, 0F0h	;@6F4C7
	mov	byte ptr [si+4], al	;@6F4C9
	jmp	@@27	;@6F4CC
@@20:	mov	es, word ptr ds:[88B4h]	;@6F4CF
	mov	ax, word ptr es:[di+2]	;@6F4D3
	mov	bx, word ptr [bp-4]	;@6F4D7
	mov	es, word ptr ds:[888Ah]	;@6F4DA
	add	ax, word ptr es:[bx+0Fh]	;@6F4DE
	mov	word ptr [si+5], ax	;@6F4E2
	mov	byte ptr [si+4], 0Ah	;@6F4E5
	jmp	@@26	;@6F4E9
@@21:	mov	es, word ptr ds:[88B4h]	;@6F4EC
	mov	bx, word ptr es:[di]	;@6F4F0
	mov	es, word ptr ds:[888Ah]	;@6F4F3
	mov	ax, word ptr es:[bx]	;@6F4F7
	mov	word ptr [si+7], ax	;@6F4FA
	mov	es, word ptr ds:[88B4h]	;@6F4FD
	mov	ax, word ptr es:[di+2]	;@6F501
	mov	word ptr [si+5], ax	;@6F505
	jmp	@@26	;@6F508
	mov	ax, word ptr ds:[8904h]	;@6F50B
	add	ax, word ptr ds:[8ACAh]	;@6F50E
	mov	word ptr [si+5], ax	;@6F512
	mov	byte ptr [si+4], 0Ah	;@6F515
	jmp	short @@26	;@6F519
@@22:	push	si	;@6F51B
	mov	es, word ptr ds:[88B4h]	;@6F51C
	push	word ptr es:[di]	;@6F520
	call	ADD_NODE_TO_OPERAND	;@6F523
	mov	es, word ptr ds:[889Ch]	;@6F526
	cmp	byte ptr es:[di], 1Bh	;@6F52A
	jne	@@23	;@6F52E
	add	word ptr [si+5], 2	;@6F530
@@23:	mov	es, word ptr ds:[88B4h]	;@6F534
	cmp	word ptr es:[di+2], 0	;@6F538
	je	@@24	;@6F53D
	mov	ax, word ptr es:[di+2]	;@6F53F
	shl	ax, 1	;@6F543
	shl	ax, 1	;@6F545
	mov	word ptr [bp-2], ax	;@6F547
	push	word ptr [bp-2]	;@6F54A
	call	ASSIGN_NODE_REGISTER	;@6F54D
	push	si	;@6F550
	mov	bx, word ptr [bp-2]	;@6F551
	mov	es, word ptr ds:[889Ch]	;@6F554
	mov	al, byte ptr es:[bx+2]	;@6F558
	push	ax	;@6F55C
	call	SET_SEGMENT_OVERRIDE	;@6F55D
@@24:	cmp	byte ptr [si+2], 0Dh	;@6F560
	jne	@@25	;@6F564
	cmp	byte ptr [si+4], 0Ah	;@6F566
	je	@@26	;@6F56A
	mov	byte ptr [si+2], 0FFh	;@6F56C
	jmp	short @@26	;@6F570
@@25:	cmp	byte ptr [si+2], 0Fh	;@6F572
	jne	@@26	;@6F576
	cmp	byte ptr [si+4], 0Ah	;@6F578
	jne	@@26	;@6F57C
	mov	byte ptr [si+2], 0FFh	;@6F57E
	jmp	short @@26	;@6F582
	mov	word ptr [si], 4	;@6F584
	mov	es, word ptr ds:[88B4h]	;@6F588
	mov	ax, word ptr es:[di]	;@6F58C
	mov	word ptr [si+5], ax	;@6F58F
	jmp	short @@27	;@6F592
@@26:	mov	word ptr [si], 5	;@6F594
@@27:	pop	di	;@6F598
	pop	si	;@6F599
	mov	sp, bp	;@6F59A
	pop	bp	;@6F59C
	dec	bp	;@6F59D
	ret	4	;@6F59E
	db	9Bh, 7, 9Bh, 7, 9Bh, 7, 9Bh, 7, 9Bh, 7, 9Bh, 7	;@6F5A1
	db	3Ch, 6, 3Ch, 6, 4, 8, 4, 8, 4, 8, 0C5h, 6, 66h, 6, 8Bh, 7, 0DDh	;@6F5AD
	db	6, 0DDh, 6, 0DDh, 6, 0DDh, 6, 0DDh, 6
ASSIGN_NODE_REGISTER:	inc	bp	;@6F5C7
	push	bp	;@6F5C8
	mov	bp, sp	;@6F5C9
	push	si	;@6F5CB
	mov	si, word ptr [bp+4]	;@6F5CC
	mov	es, word ptr ds:[889Ch]	;@6F5CF
	cmp	byte ptr es:[si+2], 0FFh	;@6F5D3
	jne	@@4	;@6F5D8
	cmp	byte ptr es:[si], 8	;@6F5DA
	jne	@@1	;@6F5DE
	mov	es, word ptr ds:[88B4h]	;@6F5E0
	mov	al, byte ptr es:[si]	;@6F5E4
	jmp	short @@3	;@6F5E7
@@1:	mov	es, word ptr ds:[889Ch]	;@6F5E9
	cmp	byte ptr es:[si], 10h	;@6F5ED
	je	@@2	;@6F5F1
	cmp	byte ptr es:[si], 11h	;@6F5F3
	jne	@@4	;@6F5F7
@@2:	mov	es, word ptr ds:[88B4h]	;@6F5F9
	mov	bx, word ptr es:[si]	;@6F5FD
	mov	es, word ptr ds:[888Ah]	;@6F600
	test	byte ptr es:[bx+0Eh], 2	;@6F604
	je	@@4	;@6F609
	mov	es, word ptr ds:[88B4h]	;@6F60B
	mov	bx, word ptr es:[si]	;@6F60F
	mov	es, word ptr ds:[888Ah]	;@6F612
	mov	al, byte ptr es:[bx+7]	;@6F616
@@3:	mov	es, word ptr ds:[889Ch]	;@6F61A
	mov	byte ptr es:[si+2], al	;@6F61E
@@4:	pop	si	;@6F622
	pop	bp	;@6F623
	dec	bp	;@6F624
	ret	2	;@6F625
ADD_NODE_TO_OPERAND:	inc	bp	;@6F628
	push	bp	;@6F629
	mov	bp, sp	;@6F62A
	push	si	;@6F62C
	push	di	;@6F62D
	mov	di, word ptr [bp+6]	;@6F62E
	mov	ax, word ptr [bp+4]	;@6F631
	shl	ax, 1	;@6F634
	shl	ax, 1	;@6F636
	mov	si, ax	;@6F638
	push	si	;@6F63A
	call	ASSIGN_NODE_REGISTER	;@6F63B
	mov	es, word ptr ds:[889Ch]	;@6F63E
	cmp	byte ptr es:[si+2], 0FFh	;@6F642
	je	@@5	;@6F647
	cmp	byte ptr es:[si+2], 0Ah	;@6F649
	jne	@@1	;@6F64E
	mov	al, byte ptr es:[si+2]	;@6F650
	mov	byte ptr [di+4], al	;@6F654
	jmp	@@12	;@6F657
@@1:	mov	es, word ptr ds:[889Ch]	;@6F65A
	cmp	byte ptr es:[si+2], 4	;@6F65E
	jne	@@2	;@6F663
	mov	al, byte ptr es:[si+2]	;@6F665
	mov	byte ptr [di+4], al	;@6F669
	jmp	@@12	;@6F66C
@@2:	mov	es, word ptr ds:[889Ch]	;@6F66F
	cmp	byte ptr es:[si+2], 8	;@6F673
	jne	@@3	;@6F678
	mov	al, byte ptr es:[si+2]	;@6F67A
	mov	byte ptr [di+3], al	;@6F67E
	jmp	@@12	;@6F681
@@3:	mov	es, word ptr ds:[889Ch]	;@6F684
	cmp	byte ptr es:[si+2], 9	;@6F688
	je	@@4	;@6F68D
	jmp	@@12	;@6F68F
@@4:	mov	al, byte ptr es:[si+2]	;@6F692
	mov	byte ptr [di+3], al	;@6F696
	jmp	@@12	;@6F699
@@5:	mov	es, word ptr ds:[889Ch]	;@6F69C
	mov	al, byte ptr es:[si]	;@6F6A0
	mov	ah, 0	;@6F6A3
	cmp	ax, 0Bh	;@6F6A5
	je	@@7	;@6F6A8
	jg	@@6	;@6F6AA
	cmp	ax, 9	;@6F6AC
	je	@@7	;@6F6AF
	cmp	ax, 0Ah	;@6F6B1
	je	@@7	;@6F6B4
	jmp	@@12	;@6F6B6
@@6:	cmp	ax, 0Dh	;@6F6B9
	je	@@8	;@6F6BC
	cmp	ax, 1Fh	;@6F6BE
	je	@@11	;@6F6C1
	jmp	@@12	;@6F6C3
@@7:	mov	es, word ptr ds:[88B4h]	;@6F6C6
	mov	ax, word ptr [di+5]	;@6F6CA
	add	ax, word ptr es:[si]	;@6F6CD
	mov	word ptr [di+5], ax	;@6F6D0
	jmp	short @@12	;@6F6D3
@@8:	mov	es, word ptr ds:[88B4h]	;@6F6D5
	mov	ax, word ptr [di+5]	;@6F6D9
	add	ax, word ptr es:[si+2]	;@6F6DC
	mov	word ptr [di+5], ax	;@6F6E0
	mov	bx, word ptr es:[si]	;@6F6E3
	mov	es, word ptr ds:[888Ah]	;@6F6E6
	cmp	byte ptr es:[bx+0Dh], 5	;@6F6EA
	je	@@9	;@6F6EF
	mov	es, word ptr ds:[88B4h]	;@6F6F1
	mov	bx, word ptr es:[si]	;@6F6F5
	mov	es, word ptr ds:[888Ah]	;@6F6F8
	cmp	byte ptr es:[bx+0Dh], 6	;@6F6FC
	jne	@@10	;@6F701
@@9:	mov	byte ptr [di+4], 0Ah	;@6F703
	mov	es, word ptr ds:[88B4h]	;@6F707
	mov	bx, word ptr es:[si]	;@6F70B
	mov	es, word ptr ds:[888Ah]	;@6F70E
	mov	ax, word ptr [di+5]	;@6F712
	add	ax, word ptr es:[bx+0Fh]	;@6F715
	mov	word ptr [di+5], ax	;@6F719
	jmp	short @@12	;@6F71C
@@10:	mov	es, word ptr ds:[88B4h]	;@6F71E
	mov	bx, word ptr es:[si]	;@6F722
	mov	es, word ptr ds:[888Ah]	;@6F725
	mov	ax, word ptr es:[bx]	;@6F729
	mov	word ptr [di+7], ax	;@6F72C
	jmp	short @@12	;@6F72F
@@11:	push	di	;@6F731
	mov	es, word ptr ds:[88B4h]	;@6F732
	push	word ptr es:[si]	;@6F736
	call	ADD_NODE_TO_OPERAND	;@6F739
	push	di	;@6F73C
	mov	es, word ptr ds:[88B4h]	;@6F73D
	push	word ptr es:[si+2]	;@6F741
	call	ADD_NODE_TO_OPERAND	;@6F745
@@12:	pop	di	;@6F748
	pop	si	;@6F749
	pop	bp	;@6F74A
	dec	bp	;@6F74B
	ret	4	;@6F74C
SET_SEGMENT_OVERRIDE:	inc	bp	;@6F74F
	push	bp	;@6F750
	mov	bp, sp	;@6F751
	push	si	;@6F753
	mov	si, word ptr [bp+6]	;@6F754
	mov	al, byte ptr [bp+4]	;@6F757
	mov	byte ptr [si+2], al	;@6F75A
	pop	si	;@6F75D
	pop	bp	;@6F75E
	dec	bp	;@6F75F
	ret	4	;@6F760
	push	bp	;@6F763
	mov	bp, sp	;@6F764
	mov	bx, word ptr [bp+6]	;@6F766
	shl	bx, 1	;@6F769
	mov	ax, word ptr [bx+5466h]	;@6F76B
	pop	bp	;@6F76F
	retf	2	;@6F770
O161	ends
	end
