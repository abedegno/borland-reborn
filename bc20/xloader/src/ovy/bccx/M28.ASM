	.286p
	locals

G5F3B9	segment byte public 'CODE'
	db	9Ch, 3, 4Ch, 3, 0C7h, 2, 5Ch, 2, 3Eh, 2, 0F7h, 1, 89h, 1, 17h	;@5F3B9
	db	1, 0A8h, 0, 38h, 0, 53h, 6, 47h, 6, 2Fh, 6, 17h, 6, 6, 6, 0EEh
	db	5, 0DFh, 5, 52h, 5, 45h, 5, 34h, 5, 23h, 5, 14h, 5, 0FCh, 4, 79h
	db	0Fh, 62h, 0Dh, 4Ch, 0Dh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0
G5F3B9	ends

O134	segment para public 'CODE'
	assume	cs:O134
L5F400:	push	bp	;@5F400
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
L5F431:	push	bp	;@5F431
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
	push	bp	;@5F451
	mov	bp, sp	;@5F452
	xor	ax, ax	;@5F454
	push	ax	;@5F456
	mov	ax, 0FFFFh	;@5F457
	push	ax	;@5F45A
	call	PARSE_DECLARATOR_TREE	;@5F45B
	pop	bp	;@5F45E
	retf	;@5F45F
L5F460:	push	bp	;@5F460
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
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5F50C
	inc	sp	;@5F511
	inc	sp	;@5F512
@@3:	push	word ptr [bp+0Ch]	;@5F513
	push	word ptr [bp+0Ah]	;@5F516
	lea	ax, [bp+6]	;@5F519
	push	ss	;@5F51C
	push	ax	;@5F51D
	mov	cx, 3	;@5F51E
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@5F521
	mov	ax, word ptr [bp+0Ah]	;@5F526
	jmp	@@13	;@5F529
@@4:	mov	al, byte ptr [bp+8]	;@5F52C
	cbw	;@5F52F
	test	word ptr [bp-6], ax	;@5F530
	je	@@5	;@5F533
	mov	ax, 31h	;@5F535
	push	ax	;@5F538
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5F539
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
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5F556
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
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5F573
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
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5F590
	inc	sp	;@5F595
	inc	sp	;@5F596
	mov	byte ptr [bp+7], 0	;@5F597
@@10:	cmp	byte ptr ds:[7A19h], 0	;@5F59B
	je	@@11	;@5F5A0
	mov	byte ptr ds:[7A19h], 0	;@5F5A2
	mov	ax, word ptr ds:[847Ch]	;@5F5A7
	jmp	short @@12	;@5F5AA
@@11:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5F5AC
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
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@5F5F8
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
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@5F611
	push	cs	;@5F616
	call	L5F460	;@5F617
	lea	ax, [bp-0Eh]	;@5F61A
	push	ss	;@5F61D
	push	ax	;@5F61E
	mov	cx, 3	;@5F61F
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@5F622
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
@@3:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5F651
@@4:	call	PARSE_CV_QUALIFIERS	;@5F656
	mov	word ptr [bp-2], ax	;@5F659
	cmp	word ptr ds:[847Ch], 34h	;@5F65C
	jne	@@7	;@5F661
	db	9Ah, 25h, 0, 50h, 3	; lcall 0x350, 0x25	;@5F663
	mov	word ptr [bp-0Ah], ax	;@5F668
	cmp	byte ptr ds:[7A19h], 0	;@5F66B
	je	@@5	;@5F670
	mov	byte ptr ds:[7A19h], 0	;@5F672
	mov	ax, word ptr ds:[847Ch]	;@5F677
	jmp	short @@6	;@5F67A
@@5:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5F67C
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
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@5F6B4
	db	0E8h, 66h, 6	; call NEW_DECLARATOR_NODE	;@5F6B9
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
@@12:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5F6E0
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
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@5F71B
	db	0E8h, 0FFh, 5	; call NEW_DECLARATOR_NODE	;@5F720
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
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5F739
	add	sp, 6	;@5F73E
	xor	ax, ax	;@5F741
	jmp	@@49	;@5F743
@@16:	cmp	byte ptr ds:[7A19h], 0	;@5F746
	je	@@17	;@5F74B
	mov	byte ptr ds:[7A19h], 0	;@5F74D
	mov	ax, word ptr ds:[847Ch]	;@5F752
	jmp	short @@18	;@5F755
@@17:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5F757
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
@@20:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5F78E
@@21:	jmp	short @@23	;@5F793
@@22:	cmp	word ptr [bp+4], 0	;@5F795
	jle	@@23	;@5F799
	xor	ax, ax	;@5F79B
	xor	dx, dx	;@5F79D
	push	ax	;@5F79F
	push	dx	;@5F7A0
	mov	ax, 79h	;@5F7A1
	push	ax	;@5F7A4
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5F7A5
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
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@5F7C6
	db	0E8h, 54h, 5	; call NEW_DECLARATOR_NODE	;@5F7CB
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
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5F800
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
@@28:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5F82A
@@29:	mov	ax, word ptr ds:[8854h]	;@5F82F
	mov	word ptr [bp-10h], ax	;@5F832
	mov	ax, word ptr ds:[8858h]	;@5F835
	mov	word ptr [bp-12h], ax	;@5F838
	mov	ax, word ptr ds:[884Eh]	;@5F83B
	mov	word ptr [bp-14h], ax	;@5F83E
	push	di	;@5F841
	nop	;@5F842
	push	cs	;@5F843
	call	@@50	;@5F844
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
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5F899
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
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@5F8BF
	db	0E8h, 5Bh, 4	; call NEW_DECLARATOR_NODE	;@5F8C4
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
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5F8F3
	inc	sp	;@5F8F8
	inc	sp	;@5F8F9
@@36:	cmp	byte ptr ds:[7A19h], 0	;@5F8FA
	je	@@37	;@5F8FF
	mov	byte ptr ds:[7A19h], 0	;@5F901
	mov	ax, word ptr ds:[847Ch]	;@5F906
	jmp	short @@38	;@5F909
@@37:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5F90B
@@38:	cmp	word ptr ds:[847Ch], 4	;@5F910
	je	@@42	;@5F915
	mov	ax, word ptr ds:[8854h]	;@5F917
	mov	word ptr [bp-10h], ax	;@5F91A
	mov	ax, 1	;@5F91D
	push	ax	;@5F920
	db	9Ah, 25h, 0, 0, 4	; lcall 0x400, 0x25	;@5F921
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
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5F949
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
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@5F978
	db	0E8h, 0A2h, 3	; call NEW_DECLARATOR_NODE	;@5F97D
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
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@5F9A1
	db	0E8h, 79h, 3	; call NEW_DECLARATOR_NODE	;@5F9A6
	mov	si, ax	;@5F9A9
@@43:	cmp	byte ptr ds:[7A19h], 0	;@5F9AB
	je	@@44	;@5F9B0
	mov	byte ptr ds:[7A19h], 0	;@5F9B2
	mov	ax, word ptr ds:[847Ch]	;@5F9B7
	jmp	short @@45	;@5F9BA
@@44:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5F9BC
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
@@50:	push	bp	;@5F9E6
	mov	bp, sp	;@5F9E7
	sub	sp, 8	;@5F9E9
	push	si	;@5F9EC
	push	di	;@5F9ED
	mov	ax, word ptr ds:[884Ah]	;@5F9EE
	mov	word ptr [bp-4], ax	;@5F9F1
	cmp	word ptr ds:[847Ch], 2	;@5F9F4
	jne	@@51	;@5F9F9
	jmp	@@88	;@5F9FB
@@51:	push	word ptr ds:[847Ch]	;@5F9FE
	db	9Ah, 20h, 0, 0F8h, 3	; lcall 0x3f8, 0x20	;@5FA02
	or	ax, ax	;@5FA07
	jne	@@52	;@5FA09
	jmp	@@78	;@5FA0B
@@52:	cmp	byte ptr ds:[1715h], 1	;@5FA0E
	jne	@@53	;@5FA13
	mov	ax, word ptr ds:[69B8h]	;@5FA15
	mov	word ptr [bp-8], ax	;@5FA18
	push	word ptr ds:[69B8h]	;@5FA1B
	db	9Ah, 84h, 0, 18h, 4	; lcall 0x418, 0x84	;@5FA1F
	mov	word ptr [bp-6], ax	;@5FA24
	mov	word ptr ds:[69B8h], ax	;@5FA27
@@53:	xor	si, si	;@5FA2A
@@54:	db	9Ah, 34h, 0, 0F8h, 3	; lcall 0x3f8, 0x34	;@5FA2C
	mov	di, ax	;@5FA31
	or	di, di	;@5FA33
	jne	@@56	;@5FA35
	cmp	byte ptr ds:[1715h], 1	;@5FA37
	jne	@@55	;@5FA3C
	mov	ax, word ptr [bp-8]	;@5FA3E
	mov	word ptr ds:[69B8h], ax	;@5FA41
	mov	word ptr ds:[7A4Ch], 0	;@5FA44
	mov	ax, word ptr [bp-6]	;@5FA4A
	mov	word ptr ds:[7A4Ah], ax	;@5FA4D
@@55:	mov	byte ptr ds:[8856h], 0	;@5FA50
	jmp	@@89	;@5FA55
@@56:	cmp	word ptr ds:[8840h], 0	;@5FA58
	jne	@@57	;@5FA5D
	jmp	short @@58	;@5FA5F
@@57:	cmp	word ptr ds:[8840h], 0Dh	;@5FA61
	je	@@59	;@5FA66
	push	ds	;@5FA68
	mov	bx, word ptr ds:[8840h]	;@5FA69
	shl	bx, 1	;@5FA6D
	push	word ptr [bx+37FAh]	;@5FA6F
	mov	ax, 102h	;@5FA73
	push	ax	;@5FA76
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5FA77
	add	sp, 6	;@5FA7C
@@58:	mov	word ptr ds:[8840h], 6	;@5FA7F
@@59:	cmp	word ptr ds:[847Ch], 8	;@5FA85
	je	@@62	;@5FA8A
	cmp	word ptr ds:[847Ch], 2	;@5FA8C
	je	@@62	;@5FA91
	push	cs	;@5FA93
	call	L5F431	;@5FA94
	mov	word ptr [bp-2], ax	;@5FA97
	cmp	word ptr [bp-2], 0	;@5FA9A
	jne	@@61	;@5FA9E
	mov	ax, word ptr [bp-4]	;@5FAA0
	mov	word ptr ds:[884Ah], ax	;@5FAA3
	cmp	byte ptr ds:[1715h], 1	;@5FAA6
	jne	@@60	;@5FAAB
	mov	ax, word ptr [bp-8]	;@5FAAD
	mov	word ptr ds:[69B8h], ax	;@5FAB0
	mov	word ptr ds:[7A4Ch], 0	;@5FAB3
	mov	ax, word ptr [bp-6]	;@5FAB9
	mov	word ptr ds:[7A4Ah], ax	;@5FABC
@@60:	mov	byte ptr ds:[8856h], 0	;@5FABF
	jmp	@@89	;@5FAC4
@@61:	push	word ptr [bp-2]	;@5FAC7
	push	di	;@5FACA
	nop	;@5FACB
	push	cs	;@5FACC
	db	0E8h, 0B3h, 2	; call L5FD83	;@5FACD
	mov	di, ax	;@5FAD0
	jmp	short @@63	;@5FAD2
@@62:	mov	word ptr ds:[8838h], 0	;@5FAD4
@@63:	mov	ax, word ptr [bp-4]	;@5FADA
	mov	word ptr ds:[884Ah], ax	;@5FADD
	push	si	;@5FAE0
	push	word ptr ds:[8838h]	;@5FAE1
	push	di	;@5FAE5
	push	word ptr ds:[8840h]	;@5FAE6
	db	9Ah, 4Dh, 0, 0F8h, 3	; lcall 0x3f8, 0x4d	;@5FAEA
	mov	si, ax	;@5FAEF
	cmp	word ptr ds:[847Ch], 8	;@5FAF1
	je	@@64	;@5FAF6
	mov	byte ptr ds:[8856h], 1	;@5FAF8
	jmp	@@74	;@5FAFD
@@64:	cmp	byte ptr ds:[7A19h], 0	;@5FB00
	je	@@65	;@5FB05
	mov	byte ptr ds:[7A19h], 0	;@5FB07
	mov	ax, word ptr ds:[847Ch]	;@5FB0C
	jmp	short @@66	;@5FB0F
@@65:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5FB11
@@66:	cmp	word ptr ds:[847Ch], 9	;@5FB16
	jne	@@69	;@5FB1B
	cmp	byte ptr ds:[7A19h], 0	;@5FB1D
	je	@@67	;@5FB22
	mov	byte ptr ds:[7A19h], 0	;@5FB24
	mov	ax, word ptr ds:[847Ch]	;@5FB29
	jmp	short @@68	;@5FB2C
@@67:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5FB2E
@@68:	mov	byte ptr ds:[8856h], 3	;@5FB33
	jmp	short @@74	;@5FB38
@@69:	push	word ptr ds:[847Ch]	;@5FB3A
	db	9Ah, 20h, 0, 0F8h, 3	; lcall 0x3f8, 0x20	;@5FB3E
	or	ax, ax	;@5FB43
	je	@@70	;@5FB45
	jmp	@@54	;@5FB47
@@70:	xor	ax, ax	;@5FB4A
	xor	dx, dx	;@5FB4C
	push	ax	;@5FB4E
	push	dx	;@5FB4F
	cmp	word ptr ds:[847Ch], 2	;@5FB50
	jne	@@71	;@5FB55
	mov	ax, 0CDh	;@5FB57
	jmp	short @@72	;@5FB5A
@@71:	mov	ax, 0E9h	;@5FB5C
@@72:	push	ax	;@5FB5F
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5FB60
	add	sp, 6	;@5FB65
	cmp	byte ptr ds:[1715h], 1	;@5FB68
	jne	@@73	;@5FB6D
	mov	ax, word ptr [bp-8]	;@5FB6F
	mov	word ptr ds:[69B8h], ax	;@5FB72
	mov	word ptr ds:[7A4Ch], 0	;@5FB75
	mov	ax, word ptr [bp-6]	;@5FB7B
	mov	word ptr ds:[7A4Ah], ax	;@5FB7E
@@73:	mov	byte ptr ds:[8856h], 0	;@5FB81
	jmp	@@89	;@5FB86
@@74:	cmp	byte ptr ds:[1715h], 1	;@5FB89
	jne	@@75	;@5FB8E
	mov	ax, word ptr [bp-8]	;@5FB90
	mov	word ptr ds:[69B8h], ax	;@5FB93
	mov	word ptr ds:[7A4Ch], 0	;@5FB96
	mov	ax, word ptr [bp-6]	;@5FB9C
	mov	word ptr ds:[7A4Ah], ax	;@5FB9F
@@75:	cmp	word ptr ds:[847Ch], 2	;@5FBA2
	je	@@76	;@5FBA7
	xor	ax, ax	;@5FBA9
	xor	dx, dx	;@5FBAB
	push	ax	;@5FBAD
	push	dx	;@5FBAE
	mov	ax, 0E9h	;@5FBAF
	push	ax	;@5FBB2
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5FBB3
	add	sp, 6	;@5FBB8
	mov	byte ptr ds:[8856h], 0	;@5FBBB
	jmp	@@89	;@5FBC0
@@76:	or	si, si	;@5FBC3
	je	@@77	;@5FBC5
	mov	es, word ptr ds:[83B2h]	;@5FBC7
	mov	bx, word ptr es:[si+2]	;@5FBCB
	mov	es, word ptr ds:[65B6h]	;@5FBCF
	cmp	byte ptr es:[bx], 0Ch	;@5FBD3
	jne	@@77	;@5FBD7
	mov	es, word ptr ds:[83B2h]	;@5FBD9
	cmp	word ptr es:[si+6], 0	;@5FBDD
	jne	@@77	;@5FBE2
	cmp	word ptr es:[si+4], 0	;@5FBE4
	jne	@@77	;@5FBE9
	xor	si, si	;@5FBEB
@@77:	mov	ax, si	;@5FBED
	jmp	@@90	;@5FBEF
@@78:	cmp	word ptr [bp+6], 0	;@5FBF2
	jne	@@79	;@5FBF6
	xor	ax, ax	;@5FBF8
	xor	dx, dx	;@5FBFA
	push	ax	;@5FBFC
	push	dx	;@5FBFD
	mov	ax, 86h	;@5FBFE
	push	ax	;@5FC01
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5FC02
	add	sp, 6	;@5FC07
	mov	byte ptr ds:[8856h], 0	;@5FC0A
	jmp	@@89	;@5FC0F
@@79:	mov	ax, word ptr ds:[69B8h]	;@5FC12
	mov	word ptr [bp-6], ax	;@5FC15
	db	9Ah, 25h, 0, 0F8h, 3	; lcall 0x3f8, 0x25	;@5FC18
	xor	si, si	;@5FC1D
@@80:	cmp	word ptr ds:[847Ch], 31h	;@5FC1F
	je	@@81	;@5FC24
	xor	ax, ax	;@5FC26
	xor	dx, dx	;@5FC28
	push	ax	;@5FC2A
	push	dx	;@5FC2B
	mov	ax, 0E9h	;@5FC2C
	push	ax	;@5FC2F
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5FC30
	add	sp, 6	;@5FC35
	mov	ax, word ptr [bp-6]	;@5FC38
	mov	word ptr ds:[69B8h], ax	;@5FC3B
	mov	byte ptr ds:[8856h], 0	;@5FC3E
	jmp	short @@89	;@5FC43
@@81:	push	si	;@5FC45
	push	word ptr ds:[8485h]	;@5FC46
	xor	ax, ax	;@5FC4A
	push	ax	;@5FC4C
	push	ax	;@5FC4D
	db	9Ah, 4Dh, 0, 0F8h, 3	; lcall 0x3f8, 0x4d	;@5FC4E
	mov	si, ax	;@5FC53
	cmp	byte ptr ds:[7A19h], 0	;@5FC55
	je	@@82	;@5FC5A
	mov	byte ptr ds:[7A19h], 0	;@5FC5C
	mov	ax, word ptr ds:[847Ch]	;@5FC61
	jmp	short @@83	;@5FC64
@@82:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5FC66
@@83:	cmp	word ptr ds:[847Ch], 2	;@5FC6B
	je	@@87	;@5FC70
	cmp	word ptr ds:[847Ch], 8	;@5FC72
	je	@@84	;@5FC77
	xor	ax, ax	;@5FC79
	xor	dx, dx	;@5FC7B
	push	ax	;@5FC7D
	push	dx	;@5FC7E
	mov	ax, 0CAh	;@5FC7F
	push	ax	;@5FC82
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5FC83
	add	sp, 6	;@5FC88
	mov	ax, word ptr [bp-6]	;@5FC8B
	mov	word ptr ds:[69B8h], ax	;@5FC8E
	mov	byte ptr ds:[8856h], 0	;@5FC91
	jmp	short @@89	;@5FC96
@@84:	cmp	byte ptr ds:[7A19h], 0	;@5FC98
	je	@@85	;@5FC9D
	mov	byte ptr ds:[7A19h], 0	;@5FC9F
	mov	ax, word ptr ds:[847Ch]	;@5FCA4
	jmp	short @@86	;@5FCA7
@@85:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5FCA9
@@86:	jmp	@@80	;@5FCAE
@@87:	mov	word ptr ds:[8836h], si	;@5FCB1
@@88:	mov	byte ptr ds:[8856h], 2	;@5FCB5
@@89:	xor	ax, ax	;@5FCBA
@@90:	pop	di	;@5FCBC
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
	db	74h, 19h	; je @@4	;@5FCD2
	db	0EBh, 2Eh	; jmp short @@6	;@5FCD4
@@2:	test	si, 1	;@5FCD6
	je	@@3	;@5FCDA
	mov	ax, 31h	;@5FCDC
	push	ax	;@5FCDF
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5FCE0
	inc	sp	;@5FCE5
	inc	sp	;@5FCE6
@@3:	db	81h, 0CEh, 1, 0	; or si, 1	;@5FCE7
	db	0EBh, 1Bh	; jmp short @@7	;@5FCEB
@@4:	test	si, 2	;@5FCED
	je	@@5	;@5FCF1
	mov	ax, 31h	;@5FCF3
	push	ax	;@5FCF6
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5FCF7
	inc	sp	;@5FCFC
	inc	sp	;@5FCFD
@@5:	db	81h, 0CEh, 2, 0	; or si, 2	;@5FCFE
	db	0EBh, 4	; jmp short @@7	;@5FD02
@@6:	mov	ax, si	;@5FD04
	jmp	short @@10	;@5FD06
@@7:	cmp	byte ptr ds:[7A19h], 0	;@5FD08
	je	@@8	;@5FD0D
	mov	byte ptr ds:[7A19h], 0	;@5FD0F
	mov	ax, word ptr ds:[847Ch]	;@5FD14
	jmp	short @@9	;@5FD17
@@8:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5FD19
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
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@5FD30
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
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@5FD76
	mov	ax, si	;@5FD7B
	pop	si	;@5FD7D
	pop	bp	;@5FD7E
	dec	bp	;@5FD7F
	ret	10h	;@5FD80
L5FD83:	push	bp	;@5FD83
	mov	bp, sp	;@5FD84
	sub	sp, 8	;@5FD86
	push	si	;@5FD89
	push	di	;@5FD8A
	mov	si, word ptr [bp+8]	;@5FD8B
	mov	word ptr ds:[883Ah], 0	;@5FD8E
	mov	word ptr ds:[883Ch], 0	;@5FD94
	db	0E9h, 11h, 2	; jmp @@26	;@5FD9A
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
@@2:	db	0E8h, 0FFh, 1	; call REPORT_TYPE_NOT_ALLOWED	;@5FDBE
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
	db	9Ah, 20h, 0, 40h, 4	; lcall 0x440, 0x20	;@5FDF3
	mov	word ptr [bp+6], ax	;@5FDF8
	db	0E9h, 0A3h, 1	; jmp @@25	;@5FDFB
@@5:	mov	es, word ptr ds:[839Ah]	;@5FDFE
	cmp	byte ptr es:[si], 12h	;@5FE02
	je	@@6	;@5FE06
	db	0E9h, 0ECh, 0	; jmp @@18	;@5FE08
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
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5FE71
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
	db	74h, 0Eh	; je @@15	;@5FEB7
	cmp	ax, 0Ah	;@5FEB9
	db	74h, 10h	; je @@16	;@5FEBC
	db	0EBh, 13h	; jmp short @@17	;@5FEBE
@@14:	db	81h, 4Eh, 0FCh, 40h, 0	; or word ptr [bp-4], 40h	;@5FEC0
	db	0EBh, 0Ch	; jmp short @@17	;@5FEC5
@@15:	db	81h, 4Eh, 0FCh, 1, 0	; or word ptr [bp-4], 1	;@5FEC7
	db	0EBh, 5	; jmp short @@17	;@5FECC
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
	call	L5FFE9	;@5FEE8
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
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5FF35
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
	call	L60079	;@5FF60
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
	db	9Ah, 34h, 0, 0E0h, 3	; lcall 0x3e0, 0x34	;@5FFA7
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
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5FFC4
	inc	sp	;@5FFC9
	inc	sp	;@5FFCA
	ret	;@5FFCB
	push	bp	;@5FFCC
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
L5FFE9:	push	bp	;@5FFE9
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
	db	9Ah, 3Eh, 0, 40h, 4	; lcall 0x440, 0x3e	;@6006F
	pop	si	;@60074
	pop	bp	;@60075
	retf	8	;@60076
L60079:	push	bp	;@60079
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
	db	9Ah, 2Ah, 0, 40h, 4	; lcall 0x440, 0x2a	;@60123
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

O136	segment para public 'CODE'
	assume	cs:O136
L60210:	push	bp	;@60210
	mov	bp, sp	;@60211
	mov	al, byte ptr [bp+6]	;@60213
	mov	ah, 0	;@60216
	mov	dx, 0Ah	;@60218
	imul	dx	;@6021B
	pop	bp	;@6021D
	retf	2	;@6021E
	push	bp	;@60221
	mov	bp, sp	;@60222
	sub	sp, 4	;@60224
	push	si	;@60227
	push	di	;@60228
	mov	di, word ptr [bp+8]	;@60229
	push	di	;@6022C
	call	dword ptr ds:[8380h]	;@6022D
	mov	word ptr [bp-2], 0	;@60231
	mov	word ptr [bp-4], ax	;@60236
	cmp	word ptr [bp+6], 0	;@60239
	je	@@2	;@6023D
	mov	cx, word ptr [bp-2]	;@6023F
	mov	bx, word ptr [bp-4]	;@60242
	mov	dx, word ptr [bp+0Ch]	;@60245
	mov	ax, word ptr [bp+0Ah]	;@60248
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@6024B
	cmp	dx, 0FFh	;@60250
	jl	@@4	;@60254
	jg	@@1	;@60256
	cmp	ax, 0FFFFh	;@60258
	jbe	@@4	;@6025B
@@1:	mov	ax, 0Ch	;@6025D
	push	ax	;@60260
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@60261
	inc	sp	;@60266
	inc	sp	;@60267
	jmp	short @@4	;@60268
@@2:	mov	cx, word ptr [bp-2]	;@6026A
	mov	bx, word ptr [bp-4]	;@6026D
	mov	dx, word ptr [bp+0Ch]	;@60270
	mov	ax, word ptr [bp+0Ah]	;@60273
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@60276
	or	dx, dx	;@6027B
	jl	@@4	;@6027D
	jg	@@3	;@6027F
	cmp	ax, 0FFFFh	;@60281
	jbe	@@4	;@60284
@@3:	mov	ax, 0Ch	;@60286
	push	ax	;@60289
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@6028A
	inc	sp	;@6028F
	inc	sp	;@60290
@@4:	push	ds	;@60291
	mov	ax, 65B6h	;@60292
	push	ax	;@60295
	mov	ax, 0Ah	;@60296
	push	ax	;@60299
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@6029A
	mov	si, ax	;@6029F
	push	word ptr ds:[65B6h]	;@602A1
	push	si	;@602A5
	xor	ax, ax	;@602A6
	push	ax	;@602A8
	mov	ax, 0Ah	;@602A9
	push	ax	;@602AC
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@602AD
	mov	es, word ptr ds:[65B6h]	;@602B2
	mov	byte ptr es:[si], 11h	;@602B6
	mov	word ptr es:[si+7], di	;@602BA
	mov	ax, word ptr [bp+0Ch]	;@602BE
	mov	dx, word ptr [bp+0Ah]	;@602C1
	mov	word ptr es:[si+5], ax	;@602C4
	mov	word ptr es:[si+3], dx	;@602C8
	mov	al, byte ptr [bp+6]	;@602CC
	mov	byte ptr es:[si+9], al	;@602CF
	mov	ax, si	;@602D3
	pop	di	;@602D5
	pop	si	;@602D6
	mov	sp, bp	;@602D7
	pop	bp	;@602D9
	retf	8	;@602DA
	push	bp	;@602DD
	mov	bp, sp	;@602DE
	push	si	;@602E0
	push	ds	;@602E1
	mov	ax, 65B6h	;@602E2
	push	ax	;@602E5
	mov	ax, 0Ah	;@602E6
	push	ax	;@602E9
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@602EA
	mov	si, ax	;@602EF
	push	word ptr ds:[65B6h]	;@602F1
	push	si	;@602F5
	xor	ax, ax	;@602F6
	push	ax	;@602F8
	mov	ax, 0Ah	;@602F9
	push	ax	;@602FC
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@602FD
	mov	es, word ptr ds:[65B6h]	;@60302
	mov	byte ptr es:[si], 15h	;@60306
	mov	ax, word ptr [bp+6]	;@6030A
	mov	word ptr es:[si+5], ax	;@6030D
	mov	word ptr es:[si+3], 2	;@60311
	mov	ax, si	;@60317
	pop	si	;@60319
	pop	bp	;@6031A
	retf	2	;@6031B
	push	bp	;@6031E
	mov	bp, sp	;@6031F
	push	si	;@60321
	push	ds	;@60322
	mov	ax, 65B6h	;@60323
	push	ax	;@60326
	mov	ax, 0Ah	;@60327
	push	ax	;@6032A
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@6032B
	mov	si, ax	;@60330
	push	word ptr ds:[65B6h]	;@60332
	push	si	;@60336
	xor	ax, ax	;@60337
	push	ax	;@60339
	mov	ax, 0Ah	;@6033A
	push	ax	;@6033D
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@6033E
	mov	es, word ptr ds:[65B6h]	;@60343
	mov	byte ptr es:[si], 12h	;@60347
	mov	ax, word ptr [bp+0Ch]	;@6034B
	mov	word ptr es:[si+3], ax	;@6034E
	mov	ax, word ptr [bp+0Ah]	;@60352
	mov	word ptr es:[si+5], ax	;@60355
	mov	al, byte ptr [bp+6]	;@60359
	mov	byte ptr es:[si+8], al	;@6035C
	mov	al, byte ptr [bp+8]	;@60360
	mov	byte ptr es:[si+7], al	;@60363
	mov	ax, si	;@60367
	pop	si	;@60369
	pop	bp	;@6036A
	retf	8	;@6036B
	push	bp	;@6036E
	mov	bp, sp	;@6036F
	push	si	;@60371
	push	ds	;@60372
	mov	ax, 65B6h	;@60373
	push	ax	;@60376
	mov	ax, 0Ah	;@60377
	push	ax	;@6037A
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@6037B
	mov	si, ax	;@60380
	push	word ptr ds:[65B6h]	;@60382
	push	si	;@60386
	xor	ax, ax	;@60387
	push	ax	;@60389
	mov	ax, 0Ah	;@6038A
	push	ax	;@6038D
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@6038E
	mov	es, word ptr ds:[65B6h]	;@60393
	mov	al, byte ptr [bp+0Ch]	;@60397
	mov	byte ptr es:[si], al	;@6039A
	mov	al, byte ptr [bp+0Ah]	;@6039D
	mov	byte ptr es:[si+7], al	;@603A0
	mov	ax, word ptr [bp+8]	;@603A4
	mov	word ptr es:[si+5], ax	;@603A7
	mov	al, byte ptr [bp+6]	;@603AB
	mov	byte ptr es:[si+8], al	;@603AE
	mov	ax, word ptr [bp+0Eh]	;@603B2
	mov	word ptr es:[si+3], ax	;@603B5
	mov	ax, si	;@603B9
	pop	si	;@603BB
	pop	bp	;@603BC
	retf	0Ah	;@603BD
	push	bp	;@603C0
	mov	bp, sp	;@603C1
	push	si	;@603C3
	push	ds	;@603C4
	mov	ax, 65B6h	;@603C5
	push	ax	;@603C8
	mov	ax, 0Ah	;@603C9
	push	ax	;@603CC
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@603CD
	mov	si, ax	;@603D2
	push	word ptr ds:[65B6h]	;@603D4
	push	si	;@603D8
	xor	ax, ax	;@603D9
	push	ax	;@603DB
	mov	ax, 0Ah	;@603DC
	push	ax	;@603DF
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@603E0
	mov	es, word ptr ds:[65B6h]	;@603E5
	mov	byte ptr es:[si], 13h	;@603E9
	mov	al, byte ptr [bp+6]	;@603ED
	mov	byte ptr es:[si+9], al	;@603F0
	mov	ax, si	;@603F4
	pop	si	;@603F6
	pop	bp	;@603F7
	retf	2	;@603F8
	push	bp	;@603FB
	mov	bp, sp	;@603FC
	sub	sp, 4	;@603FE
	push	si	;@60401
	push	di	;@60402
	mov	si, word ptr [bp+6]	;@60403
	or	si, si	;@60406
	jne	@@5	;@60408
	xor	dx, dx	;@6040A
	mov	ax, 1	;@6040C
	jmp	@@12	;@6040F
@@5:	mov	word ptr [bp-2], 0	;@60412
	mov	word ptr [bp-4], 1	;@60417
	jmp	short @@7	;@6041C
@@6:	mov	es, word ptr ds:[65B6h]	;@6041E
	mov	cx, word ptr es:[si+5]	;@60422
	mov	bx, word ptr es:[si+3]	;@60426
	mov	dx, word ptr [bp-2]	;@6042A
	mov	ax, word ptr [bp-4]	;@6042D
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@60430
	mov	word ptr [bp-2], dx	;@60435
	mov	word ptr [bp-4], ax	;@60438
	mov	es, word ptr ds:[65B6h]	;@6043B
	mov	si, word ptr es:[si+7]	;@6043F
@@7:	mov	es, word ptr ds:[65B6h]	;@60443
	cmp	byte ptr es:[si], 11h	;@60447
	je	@@6	;@6044B
	mov	al, byte ptr es:[si]	;@6044D
	mov	ah, 0	;@60450
	cmp	ax, 13h	;@60452
	je	@@8	;@60455
	cmp	ax, 14h	;@60457
	je	@@8	;@6045A
	cmp	ax, 15h	;@6045C
	je	@@9	;@6045F
	jmp	short @@10	;@60461
@@8:	mov	es, word ptr ds:[65B6h]	;@60463
	mov	di, word ptr es:[si+3]	;@60467
	or	di, di	;@6046B
	jne	@@11	;@6046D
	mov	word ptr ds:[616Ah], 0	;@6046F
	mov	bx, word ptr es:[si+7]	;@60475
	mov	es, word ptr ds:[65DEh]	;@60479
	push	word ptr es:[bx+2]	;@6047D
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@60481
	push	dx	;@60486
	push	ax	;@60487
	mov	ax, 10Bh	;@60488
	push	ax	;@6048B
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@6048C
	add	sp, 6	;@60491
	mov	es, word ptr ds:[65B6h]	;@60494
	mov	word ptr es:[si+3], 1	;@60498
	jmp	short @@11	;@6049E
@@9:	mov	es, word ptr ds:[65B6h]	;@604A0
	mov	di, word ptr es:[si+3]	;@604A4
	jmp	short @@11	;@604A8
@@10:	mov	es, word ptr ds:[65B6h]	;@604AA
	mov	al, byte ptr es:[si]	;@604AE
	mov	ah, 0	;@604B1
	shl	ax, 1	;@604B3
	shl	ax, 1	;@604B5
	mov	bx, ax	;@604B7
	mov	al, byte ptr [bx+394Bh]	;@604B9
	cbw	;@604BD
	mov	di, ax	;@604BE
@@11:	mov	bx, di	;@604C0
	xor	cx, cx	;@604C2
	mov	dx, word ptr [bp-2]	;@604C4
	mov	ax, word ptr [bp-4]	;@604C7
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@604CA
@@12:	pop	di	;@604CF
	pop	si	;@604D0
	mov	sp, bp	;@604D1
	pop	bp	;@604D3
	retf	2	;@604D4
PARAMS_UNCHANGED_BY_PROMOTE:	inc	bp	;@604D7
	push	bp	;@604D8
	mov	bp, sp	;@604D9
	push	si	;@604DB
	mov	bx, word ptr [bp+4]	;@604DC
	mov	es, word ptr ds:[65B6h]	;@604DF
	mov	si, word ptr es:[bx+5]	;@604E3
	jmp	short @@4	;@604E7
@@1:	mov	es, word ptr ds:[83B2h]	;@604E9
	mov	bx, word ptr es:[si+2]	;@604ED
	mov	es, word ptr ds:[65B6h]	;@604F1
	cmp	byte ptr es:[bx], 5	;@604F5
	jae	@@2	;@604F9
	cmp	byte ptr ds:[1715h], 1	;@604FB
	jne	@@3	;@60500
	xor	ax, ax	;@60502
	jmp	short @@5	;@60504
@@2:	mov	es, word ptr ds:[83B2h]	;@60506
	mov	bx, word ptr es:[si+2]	;@6050A
	mov	es, word ptr ds:[65B6h]	;@6050E
	cmp	byte ptr es:[bx], 9	;@60512
	jne	@@3	;@60516
	xor	ax, ax	;@60518
	jmp	short @@5	;@6051A
@@3:	mov	es, word ptr ds:[83B2h]	;@6051C
	mov	si, word ptr es:[si+6]	;@60520
@@4:	or	si, si	;@60524
	jne	@@1	;@60526
	mov	ax, 1	;@60528
@@5:	pop	si	;@6052B
	pop	bp	;@6052C
	dec	bp	;@6052D
	ret	2	;@6052E
@@6:	push	bp	;@60531
	mov	bp, sp	;@60532
	sub	sp, 8	;@60534
	push	si	;@60537
	push	di	;@60538
	mov	si, word ptr [bp+0Ah]	;@60539
	mov	di, word ptr [bp+8]	;@6053C
@@7:	cmp	si, di	;@6053F
	jne	@@8	;@60541
	mov	ax, 1	;@60543
	jmp	@@44	;@60546
@@8:	mov	es, word ptr ds:[65B6h]	;@60549
	mov	al, byte ptr es:[si]	;@6054D
	cmp	al, byte ptr es:[di]	;@60550
	je	@@9	;@60553
	xor	ax, ax	;@60555
	jmp	@@44	;@60557
@@9:	mov	es, word ptr ds:[65B6h]	;@6055A
	mov	al, byte ptr es:[si]	;@6055E
	mov	ah, 0	;@60561
	sub	ax, 0Dh	;@60563
	mov	bx, ax	;@60566
	cmp	bx, 8	;@60568
	jbe	@@10	;@6056B
	jmp	@@40	;@6056D
@@10:	shl	bx, 1	;@60570
	jmp	word ptr cs:[bx+5FDh]	;@60572
	mov	es, word ptr ds:[65B6h]	;@60577
	mov	ax, word ptr es:[si+5]	;@6057B
	mov	dx, word ptr es:[si+3]	;@6057F
	cmp	ax, word ptr es:[di+5]	;@60583
	jne	@@11	;@60587
	cmp	dx, word ptr es:[di+3]	;@60589
	je	@@12	;@6058D
@@11:	mov	es, word ptr ds:[65B6h]	;@6058F
	mov	ax, word ptr es:[si+3]	;@60593
	or	ax, word ptr es:[si+5]	;@60597
	je	@@12	;@6059B
	mov	ax, word ptr es:[di+3]	;@6059D
	or	ax, word ptr es:[di+5]	;@605A1
	je	@@12	;@605A5
	xor	ax, ax	;@605A7
	jmp	@@44	;@605A9
@@12:	mov	es, word ptr ds:[65B6h]	;@605AC
	mov	si, word ptr es:[si+7]	;@605B0
	mov	di, word ptr es:[di+7]	;@605B4
	jmp	@@40	;@605B8
	xor	ax, ax	;@605BB
	jmp	@@44	;@605BD
	mov	es, word ptr ds:[65B6h]	;@605C0
	mov	al, byte ptr es:[si+7]	;@605C4
	cmp	al, byte ptr es:[di+7]	;@605C8
	je	@@13	;@605CC
	xor	ax, ax	;@605CE
	jmp	@@44	;@605D0
@@13:	mov	es, word ptr ds:[65B6h]	;@605D3
	mov	al, byte ptr es:[si+8]	;@605D7
	mov	byte ptr [bp-1], al	;@605DB
	mov	al, byte ptr es:[di+8]	;@605DE
	mov	byte ptr [bp-2], al	;@605E2
	test	byte ptr [bp-1], 8	;@605E5
	je	@@17	;@605E9
	mov	al, byte ptr [bp-1]	;@605EB
	cbw	;@605EE
	and	ax, 0FFF7h	;@605EF
	push	ax	;@605F2
	mov	al, byte ptr [bp-2]	;@605F3
	cbw	;@605F6
	and	ax, 0FFF7h	;@605F7
	pop	dx	;@605FA
	cmp	dx, ax	;@605FB
	je	@@14	;@605FD
	xor	ax, ax	;@605FF
	jmp	@@44	;@60601
@@14:	test	byte ptr [bp-2], 8	;@60604
	je	@@15	;@60608
	jmp	@@28	;@6060A
@@15:	push	di	;@6060D
	call	PARAMS_UNCHANGED_BY_PROMOTE	;@6060E
	or	ax, ax	;@60611
	je	@@16	;@60613
	jmp	@@28	;@60615
@@16:	xor	ax, ax	;@60618
	jmp	@@44	;@6061A
@@17:	test	byte ptr [bp-2], 8	;@6061D
	je	@@21	;@60621
	mov	al, byte ptr [bp-2]	;@60623
	cbw	;@60626
	and	ax, 0FFF7h	;@60627
	push	ax	;@6062A
	mov	al, byte ptr [bp-1]	;@6062B
	cbw	;@6062E
	and	ax, 0FFF7h	;@6062F
	pop	dx	;@60632
	cmp	dx, ax	;@60633
	je	@@18	;@60635
	xor	ax, ax	;@60637
	jmp	@@44	;@60639
@@18:	test	byte ptr [bp-1], 8	;@6063C
	je	@@19	;@60640
	jmp	@@28	;@60642
@@19:	push	si	;@60645
	call	PARAMS_UNCHANGED_BY_PROMOTE	;@60646
	or	ax, ax	;@60649
	je	@@20	;@6064B
	jmp	@@28	;@6064D
@@20:	xor	ax, ax	;@60650
	jmp	@@44	;@60652
@@21:	mov	al, byte ptr [bp-1]	;@60655
	cmp	al, byte ptr [bp-2]	;@60658
	je	@@22	;@6065B
	xor	ax, ax	;@6065D
	jmp	@@44	;@6065F
@@22:	mov	al, byte ptr [bp+6]	;@60662
	cbw	;@60665
	mov	word ptr [bp-8], ax	;@60666
	cmp	byte ptr [bp+6], 3	;@60669
	je	@@23	;@6066D
	mov	word ptr [bp-8], 0	;@6066F
@@23:	mov	es, word ptr ds:[65B6h]	;@60674
	mov	ax, word ptr es:[si+5]	;@60678
	mov	word ptr [bp-4], ax	;@6067C
	mov	ax, word ptr es:[di+5]	;@6067F
	jmp	short @@26	;@60683
@@24:	mov	bx, word ptr [bp-4]	;@60685
	mov	es, word ptr ds:[83B2h]	;@60688
	push	word ptr es:[bx+2]	;@6068C
	mov	bx, word ptr [bp-6]	;@60690
	push	word ptr es:[bx+2]	;@60693
	mov	al, byte ptr [bp-8]	;@60697
	push	ax	;@6069A
	push	cs	;@6069B
	call	@@6	;@6069C
	or	ax, ax	;@6069F
	jne	@@25	;@606A1
	xor	ax, ax	;@606A3
	jmp	@@44	;@606A5
@@25:	mov	bx, word ptr [bp-4]	;@606A8
	mov	es, word ptr ds:[83B2h]	;@606AB
	mov	ax, word ptr es:[bx+6]	;@606AF
	mov	word ptr [bp-4], ax	;@606B3
	mov	bx, word ptr [bp-6]	;@606B6
	mov	ax, word ptr es:[bx+6]	;@606B9
@@26:	mov	word ptr [bp-6], ax	;@606BD
	cmp	word ptr [bp-4], 0	;@606C0
	je	@@27	;@606C4
	cmp	word ptr [bp-6], 0	;@606C6
	jne	@@24	;@606CA
@@27:	mov	ax, word ptr [bp-4]	;@606CC
	cmp	ax, word ptr [bp-6]	;@606CF
	je	@@28	;@606D2
	xor	ax, ax	;@606D4
	jmp	@@44	;@606D6
@@28:	jmp	@@39	;@606D9
	mov	es, word ptr ds:[65B6h]	;@606DC
	cmp	word ptr es:[si+5], 0	;@606E0
	jne	@@29	;@606E5
	cmp	word ptr es:[di+5], 0	;@606E7
	je	@@31	;@606EC
	xor	ax, ax	;@606EE
	jmp	@@44	;@606F0
@@29:	mov	es, word ptr ds:[65B6h]	;@606F3
	cmp	word ptr es:[di+5], 0	;@606F7
	jne	@@30	;@606FC
	xor	ax, ax	;@606FE
	jmp	@@44	;@60700
@@30:	mov	es, word ptr ds:[65B6h]	;@60703
	push	word ptr ds:[7AB8h]	;@60707
	push	word ptr es:[si+5]	;@6070B
	push	word ptr ds:[7AB8h]	;@6070F
	push	word ptr es:[di+5]	;@60713
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@60717
	or	ax, ax	;@6071C
	je	@@31	;@6071E
	xor	ax, ax	;@60720
	jmp	@@44	;@60722
@@31:	mov	es, word ptr ds:[65B6h]	;@60725
	mov	al, byte ptr es:[si+8]	;@60729
	cmp	al, byte ptr es:[di+8]	;@6072D
	je	@@32	;@60731
	xor	ax, ax	;@60733
	jmp	@@44	;@60735
@@32:	cmp	byte ptr [bp+6], 0	;@60738
	jne	@@33	;@6073C
	mov	es, word ptr ds:[65B6h]	;@6073E
	mov	al, byte ptr es:[si+7]	;@60742
	cmp	al, byte ptr es:[di+7]	;@60746
	je	@@33	;@6074A
	xor	ax, ax	;@6074C
	jmp	@@44	;@6074E
@@33:	cmp	byte ptr [bp+6], 3	;@60751
	jne	@@37	;@60755
	mov	es, word ptr ds:[65B6h]	;@60757
	mov	al, byte ptr es:[si+7]	;@6075B
	cmp	al, byte ptr es:[di+7]	;@6075F
	je	@@34	;@60763
	xor	ax, ax	;@60765
	jmp	@@44	;@60767
@@34:	mov	es, word ptr ds:[65B6h]	;@6076A
	mov	bx, word ptr es:[si+3]	;@6076E
	cmp	byte ptr es:[bx], 0Ch	;@60772
	jne	@@35	;@60776
	mov	bx, word ptr es:[di+3]	;@60778
	cmp	byte ptr es:[bx], 2	;@6077C
	jbe	@@36	;@60780
@@35:	mov	es, word ptr ds:[65B6h]	;@60782
	mov	bx, word ptr es:[si+3]	;@60786
	cmp	byte ptr es:[bx], 2	;@6078A
	ja	@@39	;@6078E
	mov	bx, word ptr es:[di+3]	;@60790
	cmp	byte ptr es:[bx], 0Ch	;@60794
	jne	@@39	;@60798
@@36:	mov	ax, 1	;@6079A
	jmp	short @@44	;@6079D
@@37:	cmp	byte ptr [bp+6], 1	;@6079F
	jne	@@39	;@607A3
	mov	es, word ptr ds:[65B6h]	;@607A5
	mov	al, byte ptr es:[si+7]	;@607A9
	cbw	;@607AD
	and	ax, 1	;@607AE
	push	ax	;@607B1
	mov	al, byte ptr es:[di+7]	;@607B2
	cbw	;@607B6
	and	ax, 1	;@607B7
	pop	dx	;@607BA
	cmp	dx, ax	;@607BB
	jg	@@38	;@607BD
	mov	al, byte ptr es:[si+7]	;@607BF
	cbw	;@607C3
	and	ax, 2	;@607C4
	push	ax	;@607C7
	mov	al, byte ptr es:[di+7]	;@607C8
	cbw	;@607CC
	and	ax, 2	;@607CD
	pop	dx	;@607D0
	cmp	dx, ax	;@607D1
	jle	@@39	;@607D3
@@38:	xor	ax, ax	;@607D5
	jmp	short @@44	;@607D7
@@39:	mov	es, word ptr ds:[65B6h]	;@607D9
	mov	si, word ptr es:[si+3]	;@607DD
	mov	di, word ptr es:[di+3]	;@607E1
@@40:	cmp	byte ptr [bp+6], 2	;@607E5
	jne	@@41	;@607E9
	mov	byte ptr [bp+6], 1	;@607EB
@@41:	or	si, si	;@607EF
	je	@@42	;@607F1
	or	di, di	;@607F3
	je	@@42	;@607F5
	jmp	@@7	;@607F7
@@42:	cmp	si, di	;@607FA
	jne	@@43	;@607FC
	mov	ax, 1	;@607FE
	jmp	short @@44	;@60801
@@43:	xor	ax, ax	;@60803
@@44:	pop	di	;@60805
	pop	si	;@60806
	mov	sp, bp	;@60807
	pop	bp	;@60809
	retf	6	;@6080A
	db	0CCh, 4, 15h, 5, 15h, 5, 15h, 5, 67h, 3, 0B0h, 3, 0ABh, 3, 0ABh	;@6080D
	db	3, 0ABh, 3
	push	bp	;@6081F
	mov	bp, sp	;@60820
	mov	al, byte ptr [bp+6]	;@60822
	mov	ah, 0	;@60825
	dec	ax	;@60827
	mov	bx, ax	;@60828
	cmp	bx, 5	;@6082A
	jbe	@@45	;@6082D
	jmp	@@48	;@6082F
@@45:	shl	bx, 1	;@60832
	jmp	word ptr cs:[bx+6FFh]	;@60834
	mov	ax, word ptr ds:[39AEh]	;@60839
	mov	dx, word ptr ds:[39ACh]	;@6083C
	and	word ptr [bp+8], dx	;@60840
	and	word ptr [bp+0Ah], ax	;@60843
	add	dx, 1	;@60846
	adc	ax, 0	;@60849
	sar	ax, 1	;@6084C
	rcr	dx, 1	;@6084E
	mov	bx, word ptr [bp+0Ah]	;@60850
	mov	cx, word ptr [bp+8]	;@60853
	and	cx, dx	;@60856
	and	bx, ax	;@60858
	or	cx, bx	;@6085A
	jne	@@46	;@6085C
	jmp	@@48	;@6085E
@@46:	mov	ax, word ptr ds:[39AEh]	;@60861
	mov	dx, word ptr ds:[39ACh]	;@60864
	not	dx	;@60868
	not	ax	;@6086A
	or	word ptr [bp+8], dx	;@6086C
	or	word ptr [bp+0Ah], ax	;@6086F
	jmp	@@48	;@60872
	mov	ax, word ptr ds:[39AEh]	;@60875
	mov	dx, word ptr ds:[39ACh]	;@60878
	jmp	@@47	;@6087C
	mov	ax, word ptr ds:[39BEh]	;@6087F
	mov	dx, word ptr ds:[39BCh]	;@60882
	and	word ptr [bp+8], dx	;@60886
	and	word ptr [bp+0Ah], ax	;@60889
	add	dx, 1	;@6088C
	adc	ax, 0	;@6088F
	sar	ax, 1	;@60892
	rcr	dx, 1	;@60894
	mov	bx, word ptr [bp+0Ah]	;@60896
	mov	cx, word ptr [bp+8]	;@60899
	and	cx, dx	;@6089C
	and	bx, ax	;@6089E
	or	cx, bx	;@608A0
	je	@@48	;@608A2
	mov	ax, word ptr ds:[39BEh]	;@608A4
	mov	dx, word ptr ds:[39BCh]	;@608A7
	not	dx	;@608AB
	not	ax	;@608AD
	or	word ptr [bp+8], dx	;@608AF
	or	word ptr [bp+0Ah], ax	;@608B2
	jmp	short @@48	;@608B5
	mov	ax, word ptr ds:[39BEh]	;@608B7
	mov	dx, word ptr ds:[39BCh]	;@608BA
	jmp	short @@47	;@608BE
	mov	ax, word ptr ds:[39CEh]	;@608C0
	mov	dx, word ptr ds:[39CCh]	;@608C3
	and	word ptr [bp+8], dx	;@608C7
	and	word ptr [bp+0Ah], ax	;@608CA
	add	dx, 1	;@608CD
	adc	ax, 0	;@608D0
	sar	ax, 1	;@608D3
	rcr	dx, 1	;@608D5
	mov	bx, word ptr [bp+0Ah]	;@608D7
	mov	cx, word ptr [bp+8]	;@608DA
	and	cx, dx	;@608DD
	and	bx, ax	;@608DF
	or	cx, bx	;@608E1
	je	@@48	;@608E3
	mov	ax, word ptr ds:[39CEh]	;@608E5
	mov	dx, word ptr ds:[39CCh]	;@608E8
	not	dx	;@608EC
	not	ax	;@608EE
	or	word ptr [bp+8], dx	;@608F0
	or	word ptr [bp+0Ah], ax	;@608F3
	jmp	short @@48	;@608F6
	mov	ax, word ptr ds:[39CEh]	;@608F8
	mov	dx, word ptr ds:[39CCh]	;@608FB
@@47:	and	word ptr [bp+8], dx	;@608FF
	and	word ptr [bp+0Ah], ax	;@60902
@@48:	mov	dx, word ptr [bp+0Ah]	;@60905
	mov	ax, word ptr [bp+8]	;@60908
	pop	bp	;@6090B
	retf	6	;@6090C
	db	29h, 6, 65h, 6, 6Fh, 6, 0A7h, 6, 0B0h, 6, 0E8h, 6	;@6090F
ARRAY_DATA_LENGTH:	push	bp	;@6091B
	mov	bp, sp	;@6091C
	sub	sp, 6	;@6091E
	push	si	;@60921
	push	di	;@60922
	mov	si, word ptr [bp+0Ah]	;@60923
	mov	word ptr [bp-4], 0	;@60926
	mov	word ptr [bp-6], 1	;@6092B
	jmp	short @@2	;@60930
@@1:	mov	es, word ptr ds:[65B6h]	;@60932
	mov	cx, word ptr es:[si+5]	;@60936
	mov	bx, word ptr es:[si+3]	;@6093A
	mov	dx, word ptr [bp-4]	;@6093E
	mov	ax, word ptr [bp-6]	;@60941
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@60944
	mov	word ptr [bp-4], dx	;@60949
	mov	word ptr [bp-6], ax	;@6094C
	mov	es, word ptr ds:[65B6h]	;@6094F
	mov	si, word ptr es:[si+7]	;@60953
@@2:	mov	es, word ptr ds:[65B6h]	;@60957
	cmp	byte ptr es:[si], 11h	;@6095B
	je	@@1	;@6095F
	push	si	;@60961
	call	dword ptr ds:[8380h]	;@60962
	mov	word ptr [bp-2], ax	;@60966
	mov	bx, word ptr [bp-2]	;@60969
	xor	cx, cx	;@6096C
	mov	dx, word ptr [bp-4]	;@6096E
	mov	ax, word ptr [bp-6]	;@60971
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@60974
	mov	word ptr [bp-4], dx	;@60979
	mov	word ptr [bp-6], ax	;@6097C
	les	bx, dword ptr [bp+6]	;@6097F
	mov	word ptr es:[bx], 0	;@60982
	cmp	word ptr [bp-4], 1	;@60987
	jg	@@4	;@6098B
	jne	@@3	;@6098D
	cmp	word ptr [bp-6], 0	;@6098F
	ja	@@4	;@60993
@@3:	jmp	short @@7	;@60995
@@4:	xor	ax, ax	;@60997
	push	ax	;@60999
	push	word ptr [bp-2]	;@6099A
	db	9Ah, 20h, 0, 10h, 4	; lcall 0x410, 0x20	;@6099D
	mov	di, ax	;@609A2
	or	di, di	;@609A4
	jge	@@7	;@609A6
	xor	ax, ax	;@609A8
	push	ax	;@609AA
	push	word ptr [bp-2]	;@609AB
	mov	ax, 1	;@609AE
	xor	dx, dx	;@609B1
	push	ax	;@609B3
	push	dx	;@609B4
	db	9Ah, 0D2h, 2, 0, 0	; lcall 0, 0x2d2	;@609B5
	mov	di, ax	;@609BA
	cwd	;@609BC
	mov	bx, word ptr [bp-4]	;@609BD
	mov	cx, word ptr [bp-6]	;@609C0
	add	cx, ax	;@609C3
	adc	bx, dx	;@609C5
	cmp	bx, 2	;@609C7
	jl	@@6	;@609CA
	jg	@@5	;@609CC
	or	cx, cx	;@609CE
	jbe	@@6	;@609D0
@@5:	mov	ax, 0Ch	;@609D2
	push	ax	;@609D5
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@609D6
	inc	sp	;@609DB
	inc	sp	;@609DC
@@6:	mov	ax, di	;@609DD
	cwd	;@609DF
	add	word ptr [bp-6], ax	;@609E0
	adc	word ptr [bp-4], dx	;@609E3
	les	bx, dword ptr [bp+6]	;@609E6
	mov	word ptr es:[bx], di	;@609E9
@@7:	mov	dx, word ptr [bp-4]	;@609EC
	mov	ax, word ptr [bp-6]	;@609EF
	pop	di	;@609F2
	pop	si	;@609F3
	mov	sp, bp	;@609F4
	pop	bp	;@609F6
	retf	6	;@609F7
	push	bp	;@609FA
	mov	bp, sp	;@609FB
	sub	sp, 6	;@609FD
	push	word ptr [bp+6]	;@60A00
	push	ss	;@60A03
	lea	ax, [bp-6]	;@60A04
	push	ax	;@60A07
	push	cs	;@60A08
	call	ARRAY_DATA_LENGTH	;@60A09
	mov	word ptr [bp-2], dx	;@60A0C
	mov	word ptr [bp-4], ax	;@60A0F
	db	9Ah, 2Ah, 0, 70h, 3	; lcall 0x370, 0x2a	;@60A12
	mov	word ptr [bp-6], ax	;@60A17
	jmp	short @@9	;@60A1A
@@8:	db	9Ah, 2Ah, 0, 70h, 3	; lcall 0x370, 0x2a	;@60A1C
	sub	word ptr [bp-4], 0	;@60A21
	sbb	word ptr [bp-2], 1	;@60A25
@@9:	cmp	word ptr [bp-2], 1	;@60A29
	jg	@@8	;@60A2D
	jne	@@10	;@60A2F
	cmp	word ptr [bp-4], 0	;@60A31
	ja	@@8	;@60A35
@@10:	mov	ax, word ptr [bp-6]	;@60A37
	mov	sp, bp	;@60A3A
	pop	bp	;@60A3C
	retf	2	;@60A3D
	push	bp	;@60A40
	mov	bp, sp	;@60A41
	sub	sp, 0Ah	;@60A43
	push	si	;@60A46
	push	di	;@60A47
	mov	di, word ptr [bp+6]	;@60A48
	mov	es, word ptr ds:[65DEh]	;@60A4B
	push	word ptr es:[di+8]	;@60A4F
	push	ss	;@60A53
	lea	ax, [bp-6]	;@60A54
	push	ax	;@60A57
	push	cs	;@60A58
	call	ARRAY_DATA_LENGTH	;@60A59
	mov	word ptr [bp-2], dx	;@60A5C
	mov	word ptr [bp-4], ax	;@60A5F
	cmp	word ptr [bp-6], 0	;@60A62
	je	@@11	;@60A66
	push	word ptr [bp-6]	;@60A68
	call	dword ptr ds:[89F8h]	;@60A6B
	mov	ax, 1	;@60A6F
	xor	dx, dx	;@60A72
	sub	dx, word ptr [bp-6]	;@60A74
	sbb	ax, 0	;@60A77
	mov	word ptr [bp-8], ax	;@60A7A
	mov	word ptr [bp-0Ah], dx	;@60A7D
	mov	ax, word ptr [bp-6]	;@60A80
	sub	word ptr [bp-4], ax	;@60A83
	sbb	word ptr [bp-2], 0	;@60A86
	jmp	short @@12	;@60A8A
@@11:	mov	word ptr [bp-8], 1	;@60A8C
	mov	word ptr [bp-0Ah], 0	;@60A91
@@12:	push	di	;@60A96
	call	dword ptr ds:[89ECh]	;@60A97
	mov	es, word ptr ds:[65DEh]	;@60A9B
	mov	si, word ptr es:[di+0Ch]	;@60A9F
	jmp	short @@18	;@60AA3
@@13:	push	si	;@60AA5
	call	dword ptr ds:[89F4h]	;@60AA6
	mov	ax, word ptr [bp-8]	;@60AAA
	mov	dx, word ptr [bp-0Ah]	;@60AAD
	cmp	ax, word ptr [bp-2]	;@60AB0
	jl	@@15	;@60AB3
	jg	@@14	;@60AB5
	cmp	dx, word ptr [bp-4]	;@60AB7
	jbe	@@15	;@60ABA
@@14:	mov	ax, word ptr [bp-2]	;@60ABC
	mov	dx, word ptr [bp-4]	;@60ABF
	mov	word ptr [bp-8], ax	;@60AC2
	mov	word ptr [bp-0Ah], dx	;@60AC5
@@15:	cmp	word ptr [bp-8], 1	;@60AC8
	jne	@@16	;@60ACC
	cmp	word ptr [bp-0Ah], 0	;@60ACE
	jne	@@16	;@60AD2
	mov	ax, 8000h	;@60AD4
	push	ax	;@60AD7
	call	dword ptr ds:[89F8h]	;@60AD8
	mov	ax, 8000h	;@60ADC
	push	ax	;@60ADF
	jmp	short @@17	;@60AE0
@@16:	push	word ptr [bp-0Ah]	;@60AE2
@@17:	call	dword ptr ds:[89F8h]	;@60AE5
	mov	ax, word ptr [bp-8]	;@60AE9
	mov	dx, word ptr [bp-0Ah]	;@60AEC
	sub	word ptr [bp-4], dx	;@60AEF
	sbb	word ptr [bp-2], ax	;@60AF2
	mov	word ptr [bp-8], 1	;@60AF5
	mov	word ptr [bp-0Ah], 0	;@60AFA
	inc	si	;@60AFF
@@18:	mov	ax, word ptr [bp-4]	;@60B00
	or	ax, word ptr [bp-2]	;@60B03
	jne	@@13	;@60B06
	pop	di	;@60B08
	pop	si	;@60B09
	mov	sp, bp	;@60B0A
	pop	bp	;@60B0C
	retf	2	;@60B0D
@@19:	push	bp	;@60B10
	mov	bp, sp	;@60B11
	dec	sp	;@60B13
	dec	sp	;@60B14
	db	9Ah, 5Ch, 0, 88h, 4	; lcall 0x488, 0x5c	;@60B15
	cmp	dx, 1	;@60B1A
	jne	@@20	;@60B1D
	or	ax, ax	;@60B1F
	jne	@@20	;@60B21
	xor	ax, ax	;@60B23
	push	ax	;@60B25
	call	dword ptr ds:[89F4h]	;@60B26
	mov	word ptr [bp-2], ax	;@60B2A
	inc	ax	;@60B2D
	push	ax	;@60B2E
	call	dword ptr ds:[89F4h]	;@60B2F
@@20:	mov	sp, bp	;@60B33
	pop	bp	;@60B35
	retf	;@60B36
	push	bp	;@60B37
	mov	bp, sp	;@60B38
	sub	sp, 0Ah	;@60B3A
	push	si	;@60B3D
	mov	si, word ptr [bp+8]	;@60B3E
	mov	es, word ptr ds:[65B6h]	;@60B41
	push	word ptr es:[si+7]	;@60B45
	push	ss	;@60B49
	lea	ax, [bp-0Ah]	;@60B4A
	push	ax	;@60B4D
	push	cs	;@60B4E
	call	ARRAY_DATA_LENGTH	;@60B4F
	mov	word ptr [bp-6], dx	;@60B52
	mov	word ptr [bp-8], ax	;@60B55
	mov	ax, word ptr [bp-0Ah]	;@60B58
	sub	word ptr [bp-8], ax	;@60B5B
	sbb	word ptr [bp-6], 0	;@60B5E
	mov	es, word ptr ds:[65B6h]	;@60B62
	mov	cx, word ptr es:[si+5]	;@60B66
	mov	bx, word ptr es:[si+3]	;@60B6A
	sub	bx, word ptr [bp+6]	;@60B6E
	sbb	cx, 0	;@60B71
	mov	dx, word ptr [bp-6]	;@60B74
	mov	ax, word ptr [bp-8]	;@60B77
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@60B7A
	mov	word ptr [bp-6], dx	;@60B7F
	mov	word ptr [bp-8], ax	;@60B82
	db	9Ah, 5Ch, 0, 88h, 4	; lcall 0x488, 0x5c	;@60B85
	mov	bx, 1	;@60B8A
	xor	cx, cx	;@60B8D
	sub	cx, ax	;@60B8F
	sbb	bx, dx	;@60B91
	mov	word ptr [bp-2], bx	;@60B93
	mov	word ptr [bp-4], cx	;@60B96
@@21:	mov	ax, word ptr [bp-2]	;@60B99
	mov	dx, word ptr [bp-4]	;@60B9C
	cmp	ax, word ptr [bp-6]	;@60B9F
	jl	@@23	;@60BA2
	jg	@@22	;@60BA4
	cmp	dx, word ptr [bp-8]	;@60BA6
	jbe	@@23	;@60BA9
@@22:	mov	ax, word ptr [bp-6]	;@60BAB
	mov	dx, word ptr [bp-8]	;@60BAE
	mov	word ptr [bp-2], ax	;@60BB1
	mov	word ptr [bp-4], dx	;@60BB4
@@23:	cmp	word ptr [bp-2], 1	;@60BB7
	jne	@@24	;@60BBB
	cmp	word ptr [bp-4], 0	;@60BBD
	jne	@@24	;@60BC1
	mov	ax, 8000h	;@60BC3
	push	ax	;@60BC6
	call	dword ptr ds:[89F8h]	;@60BC7
	mov	ax, 8000h	;@60BCB
	push	ax	;@60BCE
	jmp	short @@25	;@60BCF
@@24:	push	word ptr [bp-4]	;@60BD1
@@25:	call	dword ptr ds:[89F8h]	;@60BD4
	mov	ax, word ptr [bp-2]	;@60BD8
	mov	dx, word ptr [bp-4]	;@60BDB
	sub	word ptr [bp-8], dx	;@60BDE
	sbb	word ptr [bp-6], ax	;@60BE1
	mov	ax, word ptr [bp-8]	;@60BE4
	or	ax, word ptr [bp-6]	;@60BE7
	je	@@26	;@60BEA
	mov	word ptr [bp-2], 1	;@60BEC
	mov	word ptr [bp-4], 0	;@60BF1
	push	cs	;@60BF6
	call	@@19	;@60BF7
	jmp	@@21	;@60BFA
@@26:	pop	si	;@60BFC
	mov	sp, bp	;@60BFD
	pop	bp	;@60BFF
	retf	4	;@60C00
	push	bp	;@60C03
	mov	bp, sp	;@60C04
	dec	sp	;@60C06
	dec	sp	;@60C07
	push	si	;@60C08
	mov	si, word ptr [bp+6]	;@60C09
	mov	es, word ptr ds:[65B6h]	;@60C0C
	cmp	byte ptr es:[si], 11h	;@60C10
	jne	@@28	;@60C14
	cmp	byte ptr es:[si+9], 0	;@60C16
	je	@@28	;@60C1B
	push	si	;@60C1D
	push	ss	;@60C1E
	lea	ax, [bp-2]	;@60C1F
	push	ax	;@60C22
	push	cs	;@60C23
	call	ARRAY_DATA_LENGTH	;@60C24
	mov	ax, word ptr [bp-2]	;@60C27
	jmp	short @@29	;@60C2A
@@27:	mov	es, word ptr ds:[65B6h]	;@60C2C
	mov	si, word ptr es:[si+7]	;@60C30
@@28:	mov	es, word ptr ds:[65B6h]	;@60C34
	cmp	byte ptr es:[si], 11h	;@60C38
	je	@@27	;@60C3C
	mov	al, byte ptr es:[si]	;@60C3E
	mov	ah, 0	;@60C41
	shl	ax, 1	;@60C43
	shl	ax, 1	;@60C45
	mov	bx, ax	;@60C47
	mov	al, byte ptr [bx+394Ah]	;@60C49
	cbw	;@60C4D
@@29:	pop	si	;@60C4E
	mov	sp, bp	;@60C4F
	pop	bp	;@60C51
	retf	2	;@60C52
	push	bp	;@60C55
	mov	bp, sp	;@60C56
	mov	bx, word ptr [bp+6]	;@60C58
	mov	es, word ptr ds:[65B6h]	;@60C5B
	mov	al, byte ptr es:[bx+8]	;@60C5F
	cbw	;@60C63
	pop	bp	;@60C64
	retf	2	;@60C65
	push	bp	;@60C68
	mov	bp, sp	;@60C69
	push	si	;@60C6B
	mov	si, word ptr [bp+6]	;@60C6C
	mov	es, word ptr ds:[65B6h]	;@60C6F
	cmp	byte ptr es:[si], 0Dh	;@60C73
	jne	@@30	;@60C77
	cmp	word ptr es:[si+5], 0	;@60C79
	je	@@30	;@60C7E
	mov	ax, 1	;@60C80
	jmp	short @@31	;@60C83
@@30:	xor	ax, ax	;@60C85
@@31:	pop	si	;@60C87
	pop	bp	;@60C88
	retf	2	;@60C89
	push	bp	;@60C8C
	mov	bp, sp	;@60C8D
	mov	bx, word ptr [bp+6]	;@60C8F
	mov	es, word ptr ds:[65B6h]	;@60C92
	mov	al, byte ptr es:[bx+7]	;@60C96
	cbw	;@60C9A
	pop	bp	;@60C9B
	retf	2	;@60C9C
	push	bp	;@60C9F
	mov	bp, sp	;@60CA0
	mov	bx, word ptr [bp+6]	;@60CA2
	mov	es, word ptr ds:[65B6h]	;@60CA5
	mov	al, byte ptr es:[bx+8]	;@60CA9
	cbw	;@60CAD
	pop	bp	;@60CAE
	retf	2	;@60CAF
	push	bp	;@60CB2
	mov	bp, sp	;@60CB3
	push	si	;@60CB5
	mov	si, word ptr [bp+6]	;@60CB6
	mov	es, word ptr ds:[65B6h]	;@60CB9
	mov	al, byte ptr es:[si]	;@60CBD
	pop	si	;@60CC0
	pop	bp	;@60CC1
	retf	2	;@60CC2
	push	bp	;@60CC5
	mov	bp, sp	;@60CC6
	push	si	;@60CC8
	push	di	;@60CC9
	mov	di, word ptr [bp+6]	;@60CCA
	mov	es, word ptr ds:[65B6h]	;@60CCD
	test	byte ptr es:[di+8], 8	;@60CD1
	je	@@32	;@60CD6
	mov	ax, 7FFFh	;@60CD8
	jmp	short @@37	;@60CDB
@@32:	xor	dx, dx	;@60CDD
	mov	es, word ptr ds:[65B6h]	;@60CDF
	mov	si, word ptr es:[di+5]	;@60CE3
	jmp	short @@34	;@60CE7
@@33:	mov	es, word ptr ds:[83B2h]	;@60CE9
	mov	si, word ptr es:[si+6]	;@60CED
	inc	dx	;@60CF1
@@34:	or	si, si	;@60CF2
	jne	@@33	;@60CF4
	mov	es, word ptr ds:[65B6h]	;@60CF6
	mov	di, word ptr es:[di+3]	;@60CFA
	cmp	byte ptr es:[di], 13h	;@60CFE
	jne	@@36	;@60D02
	cmp	word ptr es:[di+3], 4	;@60D04
	ja	@@35	;@60D09
	cmp	word ptr es:[di+3], 3	;@60D0B
	jne	@@36	;@60D10
@@35:	inc	dx	;@60D12
@@36:	mov	ax, dx	;@60D13
@@37:	pop	di	;@60D15
	pop	si	;@60D16
	pop	bp	;@60D17
	retf	2	;@60D18
O136	ends

G60D1B	segment byte public 'CODE'
	db	0BDh, 2, 7Fh, 2, 74h, 2, 23h, 2, 0D3h, 1, 0C0h, 1, 81h, 1, 6Eh	;@60D1B
	db	1, 31h, 1, 1Eh, 1, 0F0h, 0, 0DDh, 0, 0A0h, 0, 8Dh, 0, 7Dh, 0, 69h
	db	0, 54h, 0, 3Eh, 0, 0C9h, 7, 0A8h, 7, 90h, 7, 67h, 7, 37h, 7, 0Ah
	db	5, 78h, 9, 6Dh, 9, 8, 9, 0Fh, 8, 5, 8, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0
G60D1B	ends

O137	segment para public 'CODE'
	assume	cs:O137
L60D60:	push	bp	;@60D60
	mov	bp, sp	;@60D61
	sub	sp, 12h	;@60D63
	push	si	;@60D66
	push	di	;@60D67
	mov	bx, word ptr ds:[8810h]	;@60D68
	mov	es, word ptr ds:[7A46h]	;@60D6C
	mov	ax, word ptr es:[bx+6]	;@60D70
	mov	word ptr [bp-8], ax	;@60D74
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@60D77
	mov	word ptr [bp-0Eh], 0	;@60D7C
	mov	word ptr [bp-0Ah], 1	;@60D81
	mov	si, word ptr [bp-8]	;@60D86
	jmp	@@23	;@60D89
@@1:	mov	es, word ptr ds:[65DEh]	;@60D8C
	cmp	byte ptr es:[si+5], 2	;@60D90
	je	@@2	;@60D95
	jmp	@@22	;@60D97
@@2:	test	word ptr es:[si+6], 80h	;@60D9A
	jne	@@3	;@60DA0
	jmp	@@22	;@60DA2
@@3:	mov	ax, word ptr [bp-0Ah]	;@60DA5
	mov	word ptr es:[si+0Eh], ax	;@60DA8
	inc	word ptr [bp-0Ah]	;@60DAC
	test	word ptr es:[si+6], 800h	;@60DAF
	je	@@4	;@60DB5
	mov	word ptr [bp-10h], 0B0h	;@60DB7
	jmp	short @@5	;@60DBC
@@4:	mov	word ptr [bp-10h], 8Ch	;@60DBE
@@5:	cmp	word ptr [bp-0Eh], 0	;@60DC3
	je	@@6	;@60DC7
	mov	ax, word ptr [bp-0Eh]	;@60DC9
	cmp	ax, word ptr [bp-10h]	;@60DCC
	je	@@6	;@60DCF
	mov	al, byte ptr [bp-0Eh]	;@60DD1
	push	ax	;@60DD4
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@60DD5
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@60DDA
@@6:	mov	ax, word ptr [bp-10h]	;@60DDF
	mov	word ptr [bp-0Eh], ax	;@60DE2
	push	si	;@60DE5
	nop	;@60DE6
	push	cs	;@60DE7
	db	0E8h, 4Ch, 0Bh	; call L61937	;@60DE8
	mov	al, 0	;@60DEB
	push	ax	;@60DED
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@60DEE
	mov	es, word ptr ds:[65DEh]	;@60DF3
	test	word ptr es:[si+6], 800h	;@60DF7
	jne	@@7	;@60DFD
	jmp	@@19	;@60DFF
@@7:	mov	di, word ptr es:[si+8]	;@60E02
	mov	ax, word ptr es:[si+0Ch]	;@60E06
	cmp	ax, word ptr ds:[886Eh]	;@60E0A
	jne	@@8	;@60E0E
	jmp	@@15	;@60E10
@@8:	mov	al, 61h	;@60E13
	push	ax	;@60E15
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@60E16
	mov	word ptr [bp-4], 0	;@60E1B
	mov	word ptr [bp-6], 1	;@60E20
	jmp	short @@10	;@60E25
@@9:	mov	es, word ptr ds:[65B6h]	;@60E27
	mov	cx, word ptr es:[di+5]	;@60E2B
	mov	bx, word ptr es:[di+3]	;@60E2F
	mov	dx, word ptr [bp-4]	;@60E33
	mov	ax, word ptr [bp-6]	;@60E36
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@60E39
	mov	word ptr [bp-4], dx	;@60E3E
	mov	word ptr [bp-6], ax	;@60E41
	mov	es, word ptr ds:[65B6h]	;@60E44
	mov	di, word ptr es:[di+7]	;@60E48
@@10:	mov	es, word ptr ds:[65B6h]	;@60E4C
	cmp	byte ptr es:[di], 11h	;@60E50
	je	@@9	;@60E54
	cmp	word ptr [bp-4], 0	;@60E56
	ja	@@12	;@60E5A
	jne	@@11	;@60E5C
	cmp	word ptr [bp-6], 7Fh	;@60E5E
	ja	@@12	;@60E62
@@11:	mov	al, byte ptr [bp-6]	;@60E64
	jmp	short @@16	;@60E67
@@12:	cmp	word ptr [bp-4], 0	;@60E69
	ja	@@14	;@60E6D
	jne	@@13	;@60E6F
	cmp	word ptr [bp-6], 7FFFh	;@60E71
	ja	@@14	;@60E76
@@13:	mov	al, 81h	;@60E78
	push	ax	;@60E7A
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@60E7B
	push	word ptr [bp-6]	;@60E80
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@60E83
	jmp	short @@17	;@60E88
@@14:	mov	al, 88h	;@60E8A
	push	ax	;@60E8C
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@60E8D
	push	word ptr [bp-6]	;@60E92
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@60E95
	push	word ptr [bp-4]	;@60E9A
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@60E9D
	jmp	short @@17	;@60EA2
@@15:	mov	al, 62h	;@60EA4
@@16:	push	ax	;@60EA6
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@60EA7
@@17:	push	di	;@60EAC
	call	dword ptr ds:[8380h]	;@60EAD
	mov	word ptr [bp-0Ch], ax	;@60EB1
	cmp	word ptr [bp-0Ch], 7Fh	;@60EB4
	ja	@@18	;@60EB8
	mov	al, byte ptr [bp-0Ch]	;@60EBA
	push	ax	;@60EBD
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@60EBE
	jmp	short @@19	;@60EC3
@@18:	mov	al, 81h	;@60EC5
	push	ax	;@60EC7
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@60EC8
	push	word ptr [bp-0Ch]	;@60ECD
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@60ED0
@@19:	cmp	byte ptr ds:[1720h], 0	;@60ED5
	je	@@20	;@60EDA
	mov	al, byte ptr [bp-10h]	;@60EDC
	push	ax	;@60EDF
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@60EE0
	mov	es, word ptr ds:[65DEh]	;@60EE5
	push	word ptr es:[si+8]	;@60EE9
	call	EMIT_TYPE_DEBUG_INFO	;@60EED
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@60EF0
	mov	ax, 0E000h	;@60EF5
	push	ax	;@60EF8
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@60EF9
	mov	es, word ptr ds:[65DEh]	;@60EFE
	mov	bx, word ptr es:[si+8]	;@60F02
	mov	es, word ptr ds:[65B6h]	;@60F06
	push	word ptr es:[bx+1]	;@60F0A
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@60F0E
	mov	al, 88h	;@60F13
	jmp	short @@21	;@60F15
@@20:	test	word ptr [bp-0Ah], 7Fh	;@60F17
	jne	@@22	;@60F1C
	mov	al, byte ptr [bp-10h]	;@60F1E
@@21:	push	ax	;@60F21
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@60F22
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@60F27
@@22:	mov	es, word ptr ds:[65DEh]	;@60F2C
	mov	si, word ptr es:[si]	;@60F30
@@23:	or	si, si	;@60F33
	je	@@24	;@60F35
	jmp	@@1	;@60F37
@@24:	test	word ptr ds:[88EEh], 2	;@60F3A
	je	@@26	;@60F40
	cmp	word ptr [bp-0Eh], 0B0h	;@60F42
	jne	@@25	;@60F47
	mov	al, byte ptr [bp-10h]	;@60F49
	push	ax	;@60F4C
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@60F4D
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@60F52
@@25:	push	ds	;@60F57
	mov	ax, 389Ch	;@60F58
	push	ax	;@60F5B
	db	9Ah, 25h, 0, 80h, 4	; lcall 0x480, 0x25	;@60F5C
	mov	al, 0	;@60F61
	push	ax	;@60F63
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@60F64
	mov	al, 8Ch	;@60F69
	jmp	short @@27	;@60F6B
@@26:	cmp	word ptr [bp-0Eh], 0	;@60F6D
	je	@@28	;@60F71
	mov	al, byte ptr [bp-0Eh]	;@60F73
@@27:	push	ax	;@60F76
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@60F77
@@28:	mov	si, word ptr [bp-8]	;@60F7C
	jmp	@@49	;@60F7F
@@29:	mov	es, word ptr ds:[65DEh]	;@60F82
	cmp	byte ptr es:[si+5], 1	;@60F86
	je	@@30	;@60F8B
	jmp	@@41	;@60F8D
@@30:	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@60F90
	mov	es, word ptr ds:[65DEh]	;@60F95
	mov	ax, word ptr es:[si+0Ch]	;@60F99
	mov	word ptr [bp-0Ch], ax	;@60F9D
	cmp	word ptr [bp-0Ch], 0	;@60FA0
	jne	@@31	;@60FA4
	mov	ax, word ptr ds:[88E4h]	;@60FA6
	mov	word ptr [bp-0Ch], ax	;@60FA9
	mov	word ptr es:[si+0Ch], ax	;@60FAC
	mov	ax, word ptr [bp+6]	;@60FB0
	add	word ptr es:[si+0Eh], ax	;@60FB3
@@31:	push	word ptr [bp-0Ch]	;@60FB7
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@60FBA
	mov	word ptr [bp-2], ax	;@60FBF
	mov	bx, word ptr [bp-2]	;@60FC2
	mov	es, word ptr ds:[8AB0h]	;@60FC5
	cmp	word ptr es:[bx+2], 0	;@60FC9
	je	@@32	;@60FCE
	mov	bx, word ptr es:[bx+2]	;@60FD0
	mov	ax, word ptr es:[bx+2]	;@60FD4
	mov	word ptr [bp-0Ah], ax	;@60FD8
	jmp	short @@33	;@60FDB
@@32:	mov	word ptr [bp-0Ah], 0	;@60FDD
@@33:	mov	al, byte ptr [bp-0Ah]	;@60FE2
	push	ax	;@60FE5
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@60FE6
	mov	al, byte ptr [bp-0Ch]	;@60FEB
	push	ax	;@60FEE
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@60FEF
	push	si	;@60FF4
	nop	;@60FF5
	push	cs	;@60FF6
	db	0E8h, 3Dh, 9	; call L61937	;@60FF7
	mov	es, word ptr ds:[65DEh]	;@60FFA
	push	word ptr es:[si+0Eh]	;@60FFE
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61002
	mov	al, 0	;@61007
	push	ax	;@61009
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@6100A
	mov	al, 90h	;@6100F
	push	ax	;@61011
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@61012
	cmp	byte ptr ds:[1720h], 0	;@61017
	je	@@38	;@6101C
	mov	es, word ptr ds:[65DEh]	;@6101E
	mov	ax, word ptr es:[si+8]	;@61022
	mov	word ptr [bp-12h], ax	;@61026
	push	word ptr [bp-12h]	;@61029
	call	EMIT_TYPE_DEBUG_INFO	;@6102C
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@6102F
	mov	ax, 0E100h	;@61034
	push	ax	;@61037
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61038
	mov	bx, word ptr [bp-12h]	;@6103D
	mov	es, word ptr ds:[65B6h]	;@61040
	push	word ptr es:[bx+1]	;@61044
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@61048
	mov	es, word ptr ds:[65B6h]	;@6104D
	mov	bx, word ptr [bp-12h]	;@61051
	cmp	byte ptr es:[bx], 12h	;@61054
	jne	@@36	;@61058
	mov	es, word ptr ds:[65DEh]	;@6105A
	test	word ptr es:[si+6], 20h	;@6105E
	je	@@36	;@61064
	mov	es, word ptr ds:[65B6h]	;@61066
	cmp	byte ptr es:[bx+7], 4	;@6106A
	jne	@@34	;@6106F
	mov	al, 98h	;@61071
	jmp	short @@35	;@61073
@@34:	mov	al, 18h	;@61075
@@35:	jmp	short @@37	;@61077
@@36:	mov	al, 0	;@61079
@@37:	push	ax	;@6107B
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@6107C
	mov	al, 88h	;@61081
	push	ax	;@61083
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@61084
@@38:	mov	es, word ptr ds:[65DEh]	;@61089
	mov	bx, word ptr es:[si+8]	;@6108D
	mov	es, word ptr ds:[65B6h]	;@61091
	cmp	byte ptr es:[bx], 12h	;@61095
	je	@@39	;@61099
	jmp	@@48	;@6109B
@@39:	mov	es, word ptr ds:[65DEh]	;@6109E
	mov	bx, word ptr es:[si+8]	;@610A2
	mov	es, word ptr ds:[65B6h]	;@610A6
	test	byte ptr es:[bx+8], 80h	;@610AA
	jne	@@40	;@610AF
	jmp	@@48	;@610B1
@@40:	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@610B4
	mov	ax, 0A000h	;@610B9
	push	ax	;@610BC
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@610BD
	mov	ax, 2	;@610C2
	push	ax	;@610C5
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@610C6
	push	si	;@610CB
	nop	;@610CC
	push	cs	;@610CD
	db	0E8h, 66h, 8	; call L61937	;@610CE
	mov	al, 0	;@610D1
	push	ax	;@610D3
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@610D4
	mov	al, 88h	;@610D9
	push	ax	;@610DB
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@610DC
	jmp	@@48	;@610E1
@@41:	mov	es, word ptr ds:[65DEh]	;@610E4
	cmp	byte ptr es:[si+5], 3	;@610E8
	je	@@42	;@610ED
	jmp	@@48	;@610EF
@@42:	cmp	word ptr es:[si+0Ch], 0	;@610F2
	jne	@@43	;@610F7
	mov	ax, word ptr ds:[88E4h]	;@610F9
	mov	word ptr es:[si+0Ch], ax	;@610FC
	mov	ax, word ptr [bp+6]	;@61100
	add	word ptr es:[si+0Eh], ax	;@61103
@@43:	mov	al, byte ptr ds:[1729h]	;@61107
	or	al, byte ptr ds:[1796h]	;@6110A
	jne	@@44	;@6110E
	jmp	@@48	;@61110
@@44:	mov	es, word ptr ds:[65DEh]	;@61113
	mov	bx, word ptr es:[si+8]	;@61117
	mov	es, word ptr ds:[65B6h]	;@6111B
	cmp	byte ptr es:[bx], 12h	;@6111F
	je	@@45	;@61123
	jmp	@@48	;@61125
@@45:	mov	es, word ptr ds:[65DEh]	;@61128
	mov	bx, word ptr es:[si+8]	;@6112C
	mov	es, word ptr ds:[65B6h]	;@61130
	test	byte ptr es:[bx+8], 1	;@61134
	je	@@48	;@61139
	mov	es, word ptr ds:[65DEh]	;@6113B
	test	word ptr es:[si+6], 100h	;@6113F
	je	@@48	;@61145
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@61147
	mov	es, word ptr ds:[65DEh]	;@6114C
	mov	ax, word ptr es:[si+0Ch]	;@61150
	mov	word ptr [bp-0Ch], ax	;@61154
	push	word ptr [bp-0Ch]	;@61157
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@6115A
	mov	word ptr [bp-2], ax	;@6115F
	mov	bx, word ptr [bp-2]	;@61162
	mov	es, word ptr ds:[8AB0h]	;@61165
	cmp	word ptr es:[bx+2], 0	;@61169
	je	@@46	;@6116E
	mov	bx, word ptr es:[bx+2]	;@61170
	mov	ax, word ptr es:[bx+2]	;@61174
	mov	word ptr [bp-0Ah], ax	;@61178
	jmp	short @@47	;@6117B
@@46:	mov	word ptr [bp-0Ah], 0	;@6117D
@@47:	mov	al, byte ptr [bp-0Ah]	;@61182
	push	ax	;@61185
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61186
	mov	al, byte ptr [bp-0Ch]	;@6118B
	push	ax	;@6118E
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@6118F
	push	si	;@61194
	nop	;@61195
	push	cs	;@61196
	db	0E8h, 9Dh, 7	; call L61937	;@61197
	mov	es, word ptr ds:[65DEh]	;@6119A
	push	word ptr es:[si+0Eh]	;@6119E
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@611A2
	mov	al, 0	;@611A7
	push	ax	;@611A9
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@611AA
	mov	al, 0B6h	;@611AF
	push	ax	;@611B1
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@611B2
@@48:	mov	es, word ptr ds:[65DEh]	;@611B7
	mov	si, word ptr es:[si]	;@611BB
@@49:	or	si, si	;@611BE
	je	@@50	;@611C0
	jmp	@@29	;@611C2
@@50:	cmp	byte ptr ds:[1720h], 0	;@611C5
	jne	@@51	;@611CA
	jmp	@@68	;@611CC
@@51:	mov	si, word ptr [bp-8]	;@611CF
	jmp	short @@54	;@611D2
@@52:	mov	es, word ptr ds:[65DEh]	;@611D4
	cmp	byte ptr es:[si+5], 3	;@611D8
	jne	@@53	;@611DD
	push	word ptr es:[si+8]	;@611DF
	call	EMIT_TYPE_DEBUG_INFO	;@611E3
@@53:	mov	es, word ptr ds:[65DEh]	;@611E6
	mov	si, word ptr es:[si]	;@611EA
@@54:	or	si, si	;@611ED
	jne	@@52	;@611EF
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@611F1
	mov	ax, 0E600h	;@611F6
	push	ax	;@611F9
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@611FA
	mov	word ptr [bp-0Ah], 1	;@611FF
	mov	si, word ptr [bp-8]	;@61204
	jmp	short @@58	;@61207
@@55:	mov	es, word ptr ds:[65DEh]	;@61209
	cmp	byte ptr es:[si+5], 3	;@6120D
	jne	@@57	;@61212
	test	word ptr [bp-0Ah], 3Fh	;@61214
	jne	@@56	;@61219
	mov	al, 88h	;@6121B
	push	ax	;@6121D
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@6121E
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@61223
	mov	ax, 0E600h	;@61228
	push	ax	;@6122B
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@6122C
	mov	word ptr [bp-0Ah], 1	;@61231
@@56:	push	si	;@61236
	db	0E8h, 36h, 6	; call EMIT_DEBUG_SYMBOL_ENTRY	;@61237
	inc	word ptr [bp-0Ah]	;@6123A
@@57:	mov	es, word ptr ds:[65DEh]	;@6123D
	mov	si, word ptr es:[si]	;@61241
@@58:	or	si, si	;@61244
	jne	@@55	;@61246
	mov	si, word ptr [bp-8]	;@61248
	jmp	short @@62	;@6124B
@@59:	mov	es, word ptr ds:[65DEh]	;@6124D
	cmp	byte ptr es:[si+5], 8	;@61251
	jne	@@61	;@61256
	mov	bx, word ptr es:[si+8]	;@61258
	mov	es, word ptr ds:[65B6h]	;@6125C
	cmp	word ptr es:[bx+1], 0	;@61260
	je	@@61	;@61265
	test	word ptr [bp-0Ah], 3Fh	;@61267
	jne	@@60	;@6126C
	mov	al, 88h	;@6126E
	push	ax	;@61270
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@61271
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@61276
	mov	ax, 0E600h	;@6127B
	push	ax	;@6127E
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@6127F
	mov	word ptr [bp-0Ah], 1	;@61284
@@60:	inc	word ptr [bp-0Ah]	;@61289
	mov	es, word ptr ds:[65DEh]	;@6128C
	push	word ptr es:[si+2]	;@61290
	db	0E8h, 0FAh, 0Dh	; call WRITE_DEBUG_NAME	;@61294
	mov	es, word ptr ds:[65DEh]	;@61297
	mov	bx, word ptr es:[si+8]	;@6129B
	mov	es, word ptr ds:[65B6h]	;@6129F
	push	word ptr es:[bx+1]	;@612A3
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@612A7
	mov	al, 6	;@612AC
	push	ax	;@612AE
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@612AF
@@61:	mov	es, word ptr ds:[65DEh]	;@612B4
	mov	si, word ptr es:[si]	;@612B8
@@62:	or	si, si	;@612BB
	jne	@@59	;@612BD
	mov	si, word ptr [bp-8]	;@612BF
	jmp	@@66	;@612C2
@@63:	mov	es, word ptr ds:[65DEh]	;@612C5
	cmp	byte ptr es:[si+5], 0Bh	;@612C9
	jne	@@65	;@612CE
	cmp	word ptr es:[si+8], 0	;@612D0
	je	@@65	;@612D5
	mov	bx, word ptr es:[si+8]	;@612D7
	mov	es, word ptr ds:[65B6h]	;@612DB
	cmp	word ptr es:[bx+1], 0	;@612DF
	je	@@65	;@612E4
	mov	es, word ptr ds:[65DEh]	;@612E6
	cmp	word ptr es:[si+2], 0	;@612EA
	je	@@65	;@612EF
	test	word ptr [bp-0Ah], 3Fh	;@612F1
	jne	@@64	;@612F6
	mov	al, 88h	;@612F8
	push	ax	;@612FA
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@612FB
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@61300
	mov	ax, 0E600h	;@61305
	push	ax	;@61308
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61309
	mov	word ptr [bp-0Ah], 1	;@6130E
@@64:	mov	es, word ptr ds:[65DEh]	;@61313
	push	word ptr es:[si+2]	;@61317
	db	0E8h, 73h, 0Dh	; call WRITE_DEBUG_NAME	;@6131B
	mov	es, word ptr ds:[65DEh]	;@6131E
	mov	bx, word ptr es:[si+8]	;@61322
	mov	es, word ptr ds:[65B6h]	;@61326
	push	word ptr es:[bx+1]	;@6132A
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@6132E
	mov	al, 7	;@61333
	push	ax	;@61335
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61336
	inc	word ptr [bp-0Ah]	;@6133B
@@65:	mov	es, word ptr ds:[65DEh]	;@6133E
	mov	si, word ptr es:[si]	;@61342
@@66:	or	si, si	;@61345
	je	@@67	;@61347
	jmp	@@63	;@61349
@@67:	cmp	word ptr [bp-0Ah], 1	;@6134C
	jbe	@@68	;@61350
	mov	al, 88h	;@61352
	push	ax	;@61354
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@61355
@@68:	pop	di	;@6135A
	pop	si	;@6135B
	mov	sp, bp	;@6135C
	pop	bp	;@6135E
	retf	2	;@6135F
EMIT_TYPE_DEBUG_INFO:	inc	bp	;@61362
	push	bp	;@61363
	mov	bp, sp	;@61364
	sub	sp, 8	;@61366
	push	si	;@61369
	mov	si, word ptr [bp+4]	;@6136A
	mov	es, word ptr ds:[65B6h]	;@6136D
	cmp	word ptr es:[si+1], 0	;@61371
	je	@@1	;@61376
	db	0E9h, 0D0h, 2	; jmp @@18	;@61378
@@1:	mov	word ptr [bp-6], ds	;@6137B
	mov	word ptr [bp-8], 38A8h	;@6137E
	mov	es, word ptr ds:[65B6h]	;@61383
	mov	ax, word ptr ds:[88E8h]	;@61387
	mov	word ptr es:[si+1], ax	;@6138A
	inc	word ptr ds:[88E8h]	;@6138E
	mov	al, byte ptr es:[si]	;@61392
	mov	ah, 0	;@61395
	sub	ax, 0Dh	;@61397
	mov	bx, ax	;@6139A
	cmp	bx, 8	;@6139C
	jbe	@@2	;@6139F
	jmp	@@8	;@613A1
@@2:	shl	bx, 1	;@613A4
	jmp	word ptr cs:[bx+905h]	;@613A6
	push	si	;@613AB
	db	0E8h, 0C8h, 2	; call EMIT_ENUM_DEBUG_INFO	;@613AC
	mov	es, word ptr ds:[65B6h]	;@613AF
	cmp	word ptr es:[si+7], 0	;@613B3
	jne	@@3	;@613B8
	jmp	@@9	;@613BA
@@3:	mov	bx, word ptr es:[si+7]	;@613BD
	mov	es, word ptr ds:[65DEh]	;@613C1
	mov	bx, word ptr es:[bx+2]	;@613C5
	mov	es, word ptr ds:[7A4Eh]	;@613C9
	mov	bx, word ptr es:[bx+4]	;@613CD
	mov	ax, word ptr [bx]	;@613D1
	mov	es, word ptr ds:[65B6h]	;@613D3
	mov	bx, word ptr es:[si+7]	;@613D7
	mov	es, word ptr ds:[65DEh]	;@613DB
	mov	bx, word ptr es:[bx+2]	;@613DF
	mov	es, word ptr ds:[7A4Eh]	;@613E3
	mov	dx, word ptr es:[bx+2]	;@613E7
	mov	word ptr [bp-6], ax	;@613EB
	mov	word ptr [bp-8], dx	;@613EE
	jmp	@@9	;@613F1
	mov	es, word ptr ds:[65B6h]	;@613F4
	cmp	word ptr es:[si+5], 0	;@613F8
	jne	@@4	;@613FD
	mov	word ptr es:[si+1], 1	;@613FF
	dec	word ptr ds:[88E8h]	;@61405
	db	0E9h, 3Fh, 2	; jmp @@18	;@61409
@@4:	mov	es, word ptr ds:[65B6h]	;@6140C
	cmp	byte ptr es:[si+9], 1	;@61410
	jne	@@5	;@61415
	mov	ax, 1Eh	;@61417
	jmp	short @@6	;@6141A
@@5:	mov	ax, 1Fh	;@6141C
@@6:	mov	word ptr [bp-2], ax	;@6141F
	push	si	;@61422
	push	word ptr [bp-2]	;@61423
	db	0E8h, 0D5h, 2	; call EMIT_STRUCT_DEBUG_INFO	;@61426
	mov	es, word ptr ds:[65B6h]	;@61429
	cmp	word ptr es:[si+7], 0	;@6142D
	je	@@9	;@61432
	mov	bx, word ptr es:[si+7]	;@61434
	mov	es, word ptr ds:[65DEh]	;@61438
	mov	bx, word ptr es:[bx+2]	;@6143C
	mov	es, word ptr ds:[7A4Eh]	;@61440
	mov	bx, word ptr es:[bx+4]	;@61444
	mov	ax, word ptr [bx]	;@61448
	mov	es, word ptr ds:[65B6h]	;@6144A
	mov	bx, word ptr es:[si+7]	;@6144E
	mov	es, word ptr ds:[65DEh]	;@61452
	mov	bx, word ptr es:[bx+2]	;@61456
	mov	es, word ptr ds:[7A4Eh]	;@6145A
	mov	dx, word ptr es:[bx+2]	;@6145E
	mov	word ptr [bp-6], ax	;@61462
	mov	word ptr [bp-8], dx	;@61465
	jmp	short @@9	;@61468
	mov	es, word ptr ds:[65B6h]	;@6146A
	push	word ptr es:[si+7]	;@6146E
	call	EMIT_TYPE_DEBUG_INFO	;@61472
	jmp	short @@9	;@61475
	mov	es, word ptr ds:[65B6h]	;@61477
	cmp	word ptr es:[si+5], 0	;@6147B
	je	@@7	;@61480
	inc	word ptr ds:[88E8h]	;@61482
@@7:	mov	es, word ptr ds:[65B6h]	;@61486
	push	word ptr es:[si+3]	;@6148A
	call	EMIT_TYPE_DEBUG_INFO	;@6148E
	jmp	short @@9	;@61491
@@8:	dec	word ptr ds:[88E8h]	;@61493
	db	0E9h, 0B1h, 1	; jmp @@18	;@61497
@@9:	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@6149A
	mov	ax, 0E300h	;@6149F
	push	ax	;@614A2
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@614A3
	mov	es, word ptr ds:[65B6h]	;@614A8
	push	word ptr es:[si+1]	;@614AC
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@614B0
	push	word ptr [bp-6]	;@614B5
	push	word ptr [bp-8]	;@614B8
	db	9Ah, 25h, 0, 80h, 4	; lcall 0x480, 0x25	;@614BB
	push	si	;@614C0
	call	dword ptr ds:[8380h]	;@614C1
	push	ax	;@614C5
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@614C6
	mov	es, word ptr ds:[65B6h]	;@614CB
	mov	al, byte ptr es:[si]	;@614CF
	mov	ah, 0	;@614D2
	sub	ax, 0Dh	;@614D4
	mov	bx, ax	;@614D7
	cmp	bx, 8	;@614D9
	jbe	@@10	;@614DC
	db	0E9h, 62h, 1	; jmp @@17	;@614DE
@@10:	shl	bx, 1	;@614E1
	jmp	word ptr cs:[bx+8F3h]	;@614E3
	mov	al, 22h	;@614E8
	push	ax	;@614EA
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@614EB
	mov	al, 0	;@614F0
	push	ax	;@614F2
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@614F3
	mov	ax, 8000h	;@614F8
	push	ax	;@614FB
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@614FC
	mov	ax, 7FFFh	;@61501
	push	ax	;@61504
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61505
	inc	word ptr ds:[88E8h]	;@6150A
	db	0E9h, 32h, 1	; jmp @@17	;@6150E
	mov	al, byte ptr [bp-2]	;@61511
	db	0E9h, 26h, 1	; jmp @@16	;@61514
	mov	al, 1Ah	;@61517
	push	ax	;@61519
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@6151A
	mov	es, word ptr ds:[65B6h]	;@6151F
	mov	bx, word ptr es:[si+7]	;@61523
	push	word ptr es:[bx+1]	;@61527
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@6152B
	db	0E9h, 10h, 1	; jmp @@17	;@61530
	mov	es, word ptr ds:[65B6h]	;@61533
	cmp	word ptr es:[si+5], 0	;@61537
	je	@@11	;@6153C
	mov	al, 30h	;@6153E
	jmp	short @@12	;@61540
@@11:	mov	al, 15h	;@61542
@@12:	push	ax	;@61544
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61545
	mov	es, word ptr ds:[65B6h]	;@6154A
	mov	bx, word ptr es:[si+3]	;@6154E
	push	word ptr es:[bx+1]	;@61552
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@61556
	mov	es, word ptr ds:[65B6h]	;@6155B
	cmp	word ptr es:[si+5], 0	;@6155F
	je	@@13	;@61564
	push	ds	;@61566
	mov	ax, 616Ch	;@61567
	push	ax	;@6156A
	push	word ptr ds:[7AB8h]	;@6156B
	push	word ptr es:[si+5]	;@6156F
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@61573
	push	ds	;@61578
	mov	ax, 616Ch	;@61579
	push	ax	;@6157C
	db	9Ah, 25h, 0, 80h, 4	; lcall 0x480, 0x25	;@6157D
	db	0E9h, 0BEh, 0	; jmp @@17	;@61582
@@13:	mov	es, word ptr ds:[65B6h]	;@61585
	mov	al, byte ptr es:[si+8]	;@61589
	push	ax	;@6158D
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@6158E
	db	0E9h, 0ADh, 0	; jmp @@17	;@61593
	mov	al, 17h	;@61596
	push	ax	;@61598
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61599
	mov	es, word ptr ds:[65B6h]	;@6159E
	mov	bx, word ptr es:[si+3]	;@615A2
	push	word ptr es:[bx+1]	;@615A6
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@615AA
	mov	al, 0	;@615AF
	db	0E9h, 89h, 0	; jmp @@16	;@615B1
	mov	al, 16h	;@615B4
	push	ax	;@615B6
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@615B7
	mov	es, word ptr ds:[65B6h]	;@615BC
	mov	bx, word ptr es:[si+3]	;@615C0
	push	word ptr es:[bx+1]	;@615C4
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@615C8
	mov	al, 0	;@615CD
	db	0EBh, 6Ch	; jmp short @@16	;@615CF
	mov	al, 16h	;@615D1
	push	ax	;@615D3
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@615D4
	mov	es, word ptr ds:[65B6h]	;@615D9
	mov	bx, word ptr es:[si+3]	;@615DD
	push	word ptr es:[bx+1]	;@615E1
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@615E5
	mov	al, 1	;@615EA
	db	0EBh, 4Fh	; jmp short @@16	;@615EC
	mov	es, word ptr ds:[65B6h]	;@615EE
	mov	al, byte ptr es:[si+7]	;@615F2
	cbw	;@615F6
	dec	ax	;@615F7
	and	ax, 3	;@615F8
	mov	word ptr [bp-4], ax	;@615FB
	test	byte ptr es:[si+8], 1	;@615FE
	db	74h, 5	; je @@14	;@61603
	db	81h, 4Eh, 0FCh, 4, 0	; or word ptr [bp-4], 4	;@61605
@@14:	db	0B0h, 23h	; mov al, 23h	;@6160A
	push	ax	;@6160C
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@6160D
	mov	es, word ptr ds:[65B6h]	;@61612
	mov	bx, word ptr es:[si+3]	;@61616
	push	word ptr es:[bx+1]	;@6161A
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@6161E
	mov	al, byte ptr [bp-4]	;@61623
	push	ax	;@61626
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61627
	mov	es, word ptr ds:[65B6h]	;@6162C
	test	byte ptr es:[si+8], 4	;@61630
	je	@@15	;@61635
	mov	al, 1	;@61637
	jmp	short @@16	;@61639
@@15:	mov	al, 0	;@6163B
@@16:	push	ax	;@6163D
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@6163E
@@17:	mov	al, 88h	;@61643
	push	ax	;@61645
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@61646
@@18:	pop	si	;@6164B
	mov	sp, bp	;@6164C
	pop	bp	;@6164E
	dec	bp	;@6164F
	ret	2	;@61650
	db	0D3h, 7, 36h, 8, 54h, 8, 71h, 8, 0B7h, 7, 8Eh, 8, 0B1h, 7, 0B1h	;@61653
	db	7, 88h, 7
	db	17h, 7, 26h, 7, 26h, 7, 26h, 7, 0Ah, 7, 26h, 7, 94h, 6, 94h, 6	;@61665
	db	4Bh, 6
EMIT_ENUM_DEBUG_INFO:	inc	bp	;@61677
	push	bp	;@61678
	mov	bp, sp	;@61679
	push	si	;@6167B
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@6167C
	mov	ax, 0E400h	;@61681
	push	ax	;@61684
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61685
	mov	bx, word ptr [bp+4]	;@6168A
	mov	es, word ptr ds:[65B6h]	;@6168D
	mov	si, word ptr es:[bx+5]	;@61691
	jmp	short @@5	;@61695
@@1:	db	9Ah, 39h, 0, 80h, 4	; lcall 0x480, 0x39	;@61697
	cmp	ax, 0D2h	;@6169C
	jle	@@2	;@6169F
	mov	al, 88h	;@616A1
	push	ax	;@616A3
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@616A4
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@616A9
	mov	ax, 0E400h	;@616AE
	push	ax	;@616B1
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@616B2
@@2:	mov	es, word ptr ds:[7AC0h]	;@616B7
	cmp	word ptr es:[si], 0	;@616BB
	je	@@3	;@616BF
	mov	al, 0	;@616C1
	jmp	short @@4	;@616C3
@@3:	mov	al, 80h	;@616C5
@@4:	push	ax	;@616C7
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@616C8
	mov	es, word ptr ds:[7AC0h]	;@616CD
	push	word ptr es:[si+2]	;@616D1
	call	WRITE_DEBUG_NAME	;@616D5
	mov	es, word ptr ds:[7AC0h]	;@616D8
	push	word ptr es:[si+4]	;@616DC
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@616E0
	mov	es, word ptr ds:[7AC0h]	;@616E5
	mov	si, word ptr es:[si]	;@616E9
@@5:	or	si, si	;@616EC
	jne	@@1	;@616EE
	mov	al, 88h	;@616F0
	push	ax	;@616F2
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@616F3
	pop	si	;@616F8
	pop	bp	;@616F9
	dec	bp	;@616FA
	ret	2	;@616FB
EMIT_STRUCT_DEBUG_INFO:	inc	bp	;@616FE
	push	bp	;@616FF
	mov	bp, sp	;@61700
	sub	sp, 4	;@61702
	push	si	;@61705
	push	di	;@61706
	xor	di, di	;@61707
	mov	word ptr [bp-4], 0	;@61709
	mov	bx, word ptr [bp+6]	;@6170E
	mov	es, word ptr ds:[65B6h]	;@61711
	mov	si, word ptr es:[bx+5]	;@61715
	jmp	short @@2	;@61719
@@1:	mov	es, word ptr ds:[7AC0h]	;@6171B
	push	word ptr es:[si+9]	;@6171F
	call	EMIT_TYPE_DEBUG_INFO	;@61723
	mov	es, word ptr ds:[7AC0h]	;@61726
	mov	si, word ptr es:[si]	;@6172A
@@2:	or	si, si	;@6172D
	jne	@@1	;@6172F
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@61731
	mov	ax, 0E200h	;@61736
	push	ax	;@61739
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@6173A
	mov	bx, word ptr [bp+6]	;@6173F
	mov	es, word ptr ds:[65B6h]	;@61742
	mov	si, word ptr es:[bx+5]	;@61746
	jmp	@@14	;@6174A
@@3:	cmp	word ptr [bp+4], 1Eh	;@6174D
	jne	@@4	;@61751
	mov	es, word ptr ds:[7AC0h]	;@61753
	cmp	word ptr es:[si+4], di	;@61757
	je	@@4	;@6175B
	mov	ax, word ptr es:[si+4]	;@6175D
	sub	ax, di	;@61761
	mov	word ptr [bp-2], ax	;@61763
	mov	al, byte ptr [bp-2]	;@61766
	shl	al, 1	;@61769
	shl	al, 1	;@6176B
	shl	al, 1	;@6176D
	sub	al, byte ptr [bp-4]	;@6176F
	push	ax	;@61772
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61773
	mov	al, 0	;@61778
	push	ax	;@6177A
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@6177B
	mov	al, 0	;@61780
	push	ax	;@61782
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61783
	mov	es, word ptr ds:[7AC0h]	;@61788
	mov	di, word ptr es:[si+4]	;@6178C
	mov	word ptr [bp-4], 0	;@61790
@@4:	db	9Ah, 39h, 0, 80h, 4	; lcall 0x480, 0x39	;@61795
	cmp	ax, 0D6h	;@6179A
	jle	@@5	;@6179D
	mov	al, 88h	;@6179F
	push	ax	;@617A1
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@617A2
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@617A7
	mov	ax, 0E200h	;@617AC
	push	ax	;@617AF
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@617B0
@@5:	mov	es, word ptr ds:[7AC0h]	;@617B5
	cmp	byte ptr es:[si+7], 0	;@617B9
	jne	@@8	;@617BE
	cmp	word ptr es:[si], 0	;@617C0
	je	@@6	;@617C4
	mov	al, 0	;@617C6
	jmp	short @@7	;@617C8
@@6:	mov	al, 80h	;@617CA
@@7:	push	ax	;@617CC
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@617CD
	mov	es, word ptr ds:[7AC0h]	;@617D2
	push	word ptr es:[si+9]	;@617D6
	call	dword ptr ds:[8380h]	;@617DA
	add	di, ax	;@617DE
	mov	word ptr [bp-4], 0	;@617E0
	jmp	short @@13	;@617E5
@@8:	mov	es, word ptr ds:[7AC0h]	;@617E7
	mov	al, byte ptr es:[si+7]	;@617EB
	cbw	;@617EF
	mov	word ptr [bp-2], ax	;@617F0
	cmp	word ptr es:[si], 0	;@617F3
	je	@@9	;@617F7
	mov	al, 0	;@617F9
	jmp	short @@10	;@617FB
@@9:	mov	al, 80h	;@617FD
@@10:	mov	dl, byte ptr [bp-2]	;@617FF
	add	dl, al	;@61802
	push	dx	;@61804
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61805
	mov	ax, word ptr [bp-2]	;@6180A
	add	word ptr [bp-4], ax	;@6180D
	cmp	byte ptr ds:[1712h], 0	;@61810
	je	@@12	;@61815
	cmp	word ptr [bp-4], 10h	;@61817
	jl	@@13	;@6181B
	inc	di	;@6181D
	inc	di	;@6181E
	mov	word ptr [bp-4], 0	;@6181F
	jmp	short @@13	;@61824
@@11:	inc	di	;@61826
	sub	word ptr [bp-4], 8	;@61827
@@12:	cmp	word ptr [bp-4], 8	;@6182B
	jge	@@11	;@6182F
@@13:	mov	es, word ptr ds:[7AC0h]	;@61831
	push	word ptr es:[si+2]	;@61835
	call	WRITE_DEBUG_NAME	;@61839
	mov	es, word ptr ds:[7AC0h]	;@6183C
	mov	bx, word ptr es:[si+9]	;@61840
	mov	es, word ptr ds:[65B6h]	;@61844
	push	word ptr es:[bx+1]	;@61848
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@6184C
	mov	es, word ptr ds:[7AC0h]	;@61851
	mov	si, word ptr es:[si]	;@61855
@@14:	or	si, si	;@61858
	je	@@15	;@6185A
	jmp	@@3	;@6185C
@@15:	mov	al, 88h	;@6185F
	push	ax	;@61861
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@61862
	pop	di	;@61867
	pop	si	;@61868
	mov	sp, bp	;@61869
	pop	bp	;@6186B
	dec	bp	;@6186C
	ret	4	;@6186D
EMIT_DEBUG_SYMBOL_ENTRY:	inc	bp	;@61870
	push	bp	;@61871
	mov	bp, sp	;@61872
	dec	sp	;@61874
	dec	sp	;@61875
	push	si	;@61876
	push	di	;@61877
	mov	si, word ptr [bp+4]	;@61878
	mov	byte ptr [bp-1], 0	;@6187B
	mov	es, word ptr ds:[65DEh]	;@6187F
	mov	bx, word ptr es:[si+8]	;@61883
	mov	es, word ptr ds:[65B6h]	;@61887
	cmp	byte ptr es:[bx], 12h	;@6188B
	jne	@@4	;@6188F
	cmp	byte ptr ds:[1734h], 0	;@61891
	je	@@1	;@61896
	jmp	@@7	;@61898
@@1:	mov	es, word ptr ds:[65DEh]	;@6189B
	test	word ptr es:[si+6], 20h	;@6189F
	je	@@4	;@618A5
	mov	bx, word ptr es:[si+8]	;@618A7
	mov	es, word ptr ds:[65B6h]	;@618AB
	cmp	byte ptr es:[bx+7], 4	;@618AF
	jne	@@2	;@618B4
	mov	al, 98h	;@618B6
	jmp	short @@3	;@618B8
@@2:	mov	al, 18h	;@618BA
@@3:	or	byte ptr [bp-1], al	;@618BC
@@4:	mov	es, word ptr ds:[65DEh]	;@618BF
	push	word ptr es:[si+2]	;@618C3
	call	WRITE_DEBUG_NAME	;@618C7
	mov	es, word ptr ds:[65DEh]	;@618CA
	mov	bx, word ptr es:[si+8]	;@618CE
	mov	es, word ptr ds:[65B6h]	;@618D2
	push	word ptr es:[bx+1]	;@618D6
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@618DA
	mov	al, byte ptr [bp-1]	;@618DF
	push	ax	;@618E2
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@618E3
	mov	es, word ptr ds:[65DEh]	;@618E8
	push	word ptr es:[si+0Ch]	;@618EC
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@618F0
	mov	di, ax	;@618F5
	mov	es, word ptr ds:[8AB0h]	;@618F7
	cmp	word ptr es:[di+2], 0	;@618FB
	je	@@5	;@61900
	mov	bx, word ptr es:[di+2]	;@61902
	mov	ax, word ptr es:[bx+2]	;@61906
	jmp	short @@6	;@6190A
@@5:	xor	ax, ax	;@6190C
@@6:	push	ax	;@6190E
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@6190F
	mov	es, word ptr ds:[8AB0h]	;@61914
	push	word ptr es:[di+4]	;@61918
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@6191C
	mov	es, word ptr ds:[65DEh]	;@61921
	push	word ptr es:[si+0Eh]	;@61925
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61929
@@7:	pop	di	;@6192E
	pop	si	;@6192F
	mov	sp, bp	;@61930
	pop	bp	;@61932
	dec	bp	;@61933
	ret	2	;@61934
L61937:	push	bp	;@61937
	mov	bp, sp	;@61938
	sub	sp, 4	;@6193A
	push	si	;@6193D
	mov	si, word ptr [bp+6]	;@6193E
	push	ds	;@61941
	mov	ax, 616Ch	;@61942
	push	ax	;@61945
	mov	es, word ptr ds:[65DEh]	;@61946
	mov	bx, word ptr es:[si+2]	;@6194A
	mov	es, word ptr ds:[7A4Eh]	;@6194E
	mov	bx, word ptr es:[bx+4]	;@61952
	push	word ptr [bx]	;@61956
	mov	es, word ptr ds:[65DEh]	;@61958
	mov	bx, word ptr es:[si+2]	;@6195C
	mov	es, word ptr ds:[7A4Eh]	;@61960
	push	word ptr es:[bx+2]	;@61964
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@61968
	mov	word ptr [bp-2], dx	;@6196D
	mov	word ptr [bp-4], ax	;@61970
	mov	es, word ptr ds:[65DEh]	;@61973
	test	word ptr es:[si+6], 400h	;@61977
	je	@@3	;@6197D
	push	word ptr [bp-2]	;@6197F
	push	word ptr [bp-4]	;@61982
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@61985
	jmp	short @@2	;@6198A
@@1:	les	bx, dword ptr [bp-4]	;@6198C
	inc	word ptr [bp-4]	;@6198F
	mov	al, byte ptr es:[bx]	;@61992
	cbw	;@61995
	push	ax	;@61996
	db	9Ah, 33h, 0, 28h, 1	; lcall 0x128, 0x33	;@61997
@@2:	push	ax	;@6199C
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@6199D
	les	bx, dword ptr [bp-4]	;@619A2
	cmp	byte ptr es:[bx], 0	;@619A5
	jne	@@1	;@619A9
	jmp	@@10	;@619AB
@@3:	mov	es, word ptr ds:[65DEh]	;@619AE
	test	word ptr es:[si+6], 2000h	;@619B2
	je	@@6	;@619B8
	push	word ptr [bp-2]	;@619BA
	push	word ptr [bp-4]	;@619BD
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@619C0
	inc	al	;@619C5
	push	ax	;@619C7
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@619C8
	mov	al, 40h	;@619CD
	jmp	short @@5	;@619CF
@@4:	les	bx, dword ptr [bp-4]	;@619D1
	inc	word ptr [bp-4]	;@619D4
	mov	al, byte ptr es:[bx]	;@619D7
@@5:	push	ax	;@619DA
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@619DB
	les	bx, dword ptr [bp-4]	;@619E0
	cmp	byte ptr es:[bx], 0	;@619E3
	jne	@@4	;@619E7
	jmp	short @@10	;@619E9
@@6:	cmp	byte ptr ds:[1736h], 0	;@619EB
	je	@@7	;@619F0
	push	word ptr [bp-2]	;@619F2
	push	word ptr [bp-4]	;@619F5
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@619F8
	inc	al	;@619FD
	push	ax	;@619FF
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61A00
	mov	al, 5Fh	;@61A05
	jmp	short @@9	;@61A07
@@7:	push	word ptr [bp-2]	;@61A09
	push	word ptr [bp-4]	;@61A0C
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@61A0F
	jmp	short @@9	;@61A14
@@8:	les	bx, dword ptr [bp-4]	;@61A16
	inc	word ptr [bp-4]	;@61A19
	mov	al, byte ptr es:[bx]	;@61A1C
@@9:	push	ax	;@61A1F
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61A20
	les	bx, dword ptr [bp-4]	;@61A25
	cmp	byte ptr es:[bx], 0	;@61A28
	jne	@@8	;@61A2C
@@10:	pop	si	;@61A2E
	mov	sp, bp	;@61A2F
	pop	bp	;@61A31
	retf	2	;@61A32
	push	bp	;@61A35
	mov	bp, sp	;@61A36
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@61A38
	mov	ax, 0E500h	;@61A3D
	push	ax	;@61A40
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61A41
	mov	al, byte ptr ds:[8880h]	;@61A46
	push	ax	;@61A49
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61A4A
	push	word ptr [bp+6]	;@61A4F
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61A52
	mov	al, 88h	;@61A57
	push	ax	;@61A59
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@61A5A
	pop	bp	;@61A5F
	retf	2	;@61A60
	push	bp	;@61A63
	mov	bp, sp	;@61A64
	dec	sp	;@61A66
	dec	sp	;@61A67
	push	si	;@61A68
	push	di	;@61A69
	cmp	word ptr [bp+6], -2	;@61A6A
	jne	@@12	;@61A6E
	mov	al, byte ptr ds:[1734h]	;@61A70
	cbw	;@61A73
	or	ax, ax	;@61A74
	je	@@11	;@61A76
	jmp	@@35	;@61A78
@@11:	call	EMIT_DEBUG_SYMBOLS_END	;@61A7B
	jmp	@@35	;@61A7E
@@12:	mov	bx, word ptr [bp+6]	;@61A81
	mov	es, word ptr ds:[7A46h]	;@61A84
	mov	si, word ptr es:[bx+6]	;@61A88
	jmp	short @@16	;@61A8C
@@13:	mov	es, word ptr ds:[65DEh]	;@61A8E
	cmp	byte ptr es:[si+5], 5	;@61A92
	jne	@@14	;@61A97
	test	word ptr es:[si+6], 1000h	;@61A99
	jne	@@14	;@61A9F
	test	word ptr es:[si+6], 0C0h	;@61AA1
	je	@@15	;@61AA7
@@14:	mov	es, word ptr ds:[65DEh]	;@61AA9
	cmp	byte ptr es:[si+5], 2	;@61AAD
	je	@@15	;@61AB2
	cmp	byte ptr es:[si+5], 3	;@61AB4
	je	@@15	;@61AB9
	cmp	byte ptr es:[si+5], 9	;@61ABB
	je	@@15	;@61AC0
	cmp	word ptr es:[si+2], 0	;@61AC2
	je	@@15	;@61AC7
	mov	es, word ptr ds:[65DEh]	;@61AC9
	cmp	word ptr es:[si+8], 0	;@61ACD
	je	@@15	;@61AD2
	push	word ptr es:[si+8]	;@61AD4
	call	EMIT_TYPE_DEBUG_INFO	;@61AD8
@@15:	mov	es, word ptr ds:[65DEh]	;@61ADB
	mov	si, word ptr es:[si]	;@61ADF
@@16:	or	si, si	;@61AE2
	jne	@@13	;@61AE4
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@61AE6
	mov	ax, 0E600h	;@61AEB
	push	ax	;@61AEE
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61AEF
	mov	bx, word ptr [bp+6]	;@61AF4
	mov	es, word ptr ds:[7A46h]	;@61AF7
	mov	si, word ptr es:[bx+6]	;@61AFB
	mov	word ptr [bp-2], 1	;@61AFF
	jmp	@@32	;@61B04
@@17:	mov	es, word ptr ds:[65DEh]	;@61B07
	cmp	byte ptr es:[si+5], 5	;@61B0B
	jne	@@18	;@61B10
	test	word ptr es:[si+6], 1000h	;@61B12
	jne	@@18	;@61B18
	test	word ptr es:[si+6], 0C0h	;@61B1A
	jne	@@18	;@61B20
	jmp	@@31	;@61B22
@@18:	mov	es, word ptr ds:[65DEh]	;@61B25
	cmp	word ptr es:[si+8], 0	;@61B29
	jne	@@19	;@61B2E
	jmp	@@31	;@61B30
@@19:	cmp	word ptr es:[si+2], 0	;@61B33
	jne	@@20	;@61B38
	jmp	@@31	;@61B3A
@@20:	mov	es, word ptr ds:[65DEh]	;@61B3D
	cmp	byte ptr es:[si+5], 2	;@61B41
	jne	@@21	;@61B46
	jmp	@@31	;@61B48
@@21:	cmp	byte ptr es:[si+5], 3	;@61B4B
	jne	@@22	;@61B50
	jmp	@@31	;@61B52
@@22:	cmp	byte ptr es:[si+5], 9	;@61B55
	jne	@@23	;@61B5A
	jmp	@@31	;@61B5C
@@23:	test	word ptr [bp-2], 3Fh	;@61B5F
	jne	@@24	;@61B64
	mov	al, 88h	;@61B66
	push	ax	;@61B68
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@61B69
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@61B6E
	mov	ax, 0E600h	;@61B73
	push	ax	;@61B76
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61B77
	mov	word ptr [bp-2], 1	;@61B7C
@@24:	inc	word ptr [bp-2]	;@61B81
	mov	es, word ptr ds:[65DEh]	;@61B84
	push	word ptr es:[si+2]	;@61B88
	call	WRITE_DEBUG_NAME	;@61B8C
	mov	es, word ptr ds:[65DEh]	;@61B8F
	mov	bx, word ptr es:[si+8]	;@61B93
	mov	es, word ptr ds:[65B6h]	;@61B97
	push	word ptr es:[bx+1]	;@61B9B
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@61B9F
	mov	es, word ptr ds:[65DEh]	;@61BA4
	mov	al, byte ptr es:[si+5]	;@61BA8
	mov	ah, 0	;@61BAC
	sub	ax, 4	;@61BAE
	mov	bx, ax	;@61BB1
	cmp	bx, 7	;@61BB3
	jbe	@@25	;@61BB6
	jmp	@@31	;@61BB8
@@25:	shl	bx, 1	;@61BBB
	jmp	word ptr cs:[bx+0F64h]	;@61BBD
	mov	al, 0	;@61BC2
	push	ax	;@61BC4
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61BC5
	mov	es, word ptr ds:[65DEh]	;@61BCA
	push	word ptr es:[si+0Ch]	;@61BCE
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@61BD2
	mov	di, ax	;@61BD7
	mov	es, word ptr ds:[8AB0h]	;@61BD9
	cmp	word ptr es:[di+2], 0	;@61BDD
	je	@@26	;@61BE2
	mov	bx, word ptr es:[di+2]	;@61BE4
	mov	ax, word ptr es:[bx+2]	;@61BE8
	jmp	short @@27	;@61BEC
@@26:	xor	ax, ax	;@61BEE
@@27:	push	ax	;@61BF0
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@61BF1
	mov	es, word ptr ds:[8AB0h]	;@61BF6
	push	word ptr es:[di+4]	;@61BFA
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@61BFE
	mov	es, word ptr ds:[65DEh]	;@61C03
	push	word ptr es:[si+0Eh]	;@61C07
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61C0B
	jmp	@@31	;@61C10
	mov	es, word ptr ds:[65DEh]	;@61C13
	test	word ptr es:[si+6], 1000h	;@61C17
	je	@@28	;@61C1D
	mov	al, 4	;@61C1F
	push	ax	;@61C21
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61C22
	mov	es, word ptr ds:[65DEh]	;@61C27
	mov	al, byte ptr es:[si+0Ch]	;@61C2B
	push	ax	;@61C2F
	db	9Ah, 34h, 0, 70h, 3	; lcall 0x370, 0x34	;@61C30
	jmp	short @@30	;@61C35
@@28:	mov	al, 2	;@61C37
	push	ax	;@61C39
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61C3A
	mov	es, word ptr ds:[65DEh]	;@61C3F
	push	word ptr es:[si+0Eh]	;@61C43
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61C47
	jmp	short @@31	;@61C4C
	mov	es, word ptr ds:[65DEh]	;@61C4E
	test	word ptr es:[si+6], 1000h	;@61C52
	je	@@29	;@61C58
	mov	al, 0Ch	;@61C5A
	push	ax	;@61C5C
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61C5D
	mov	es, word ptr ds:[65DEh]	;@61C62
	mov	al, byte ptr es:[si+0Ch]	;@61C66
	push	ax	;@61C6A
	db	9Ah, 34h, 0, 70h, 3	; lcall 0x370, 0x34	;@61C6B
	jmp	short @@30	;@61C70
@@29:	mov	al, 0Ah	;@61C72
	push	ax	;@61C74
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61C75
	mov	es, word ptr ds:[65DEh]	;@61C7A
	push	word ptr es:[si+0Eh]	;@61C7E
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61C82
	jmp	short @@31	;@61C87
	mov	al, 6	;@61C89
	jmp	short @@30	;@61C8B
	mov	al, 7	;@61C8D
@@30:	push	ax	;@61C8F
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61C90
@@31:	mov	es, word ptr ds:[65DEh]	;@61C95
	mov	si, word ptr es:[si]	;@61C99
@@32:	or	si, si	;@61C9C
	je	@@33	;@61C9E
	jmp	@@17	;@61CA0
@@33:	cmp	word ptr [bp-2], 1	;@61CA3
	jle	@@34	;@61CA7
	mov	al, 88h	;@61CA9
	push	ax	;@61CAB
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@61CAC
@@34:	mov	al, byte ptr ds:[1734h]	;@61CB1
	cbw	;@61CB4
	or	ax, ax	;@61CB5
	jne	@@35	;@61CB7
	call	EMIT_DEBUG_SYMBOLS_END	;@61CB9
@@35:	pop	di	;@61CBC
	pop	si	;@61CBD
	mov	sp, bp	;@61CBE
	pop	bp	;@61CC0
	retf	2	;@61CC1
	db	62h, 0Eh, 0B3h, 0Eh, 0EEh, 0Eh, 35h, 0Fh, 29h, 0Fh, 35h, 0Fh, 35h	;@61CC4
	db	0Fh, 2Dh, 0Fh
	push	bp	;@61CD4
	mov	bp, sp	;@61CD5
	push	si	;@61CD7
	push	di	;@61CD8
	mov	si, 2	;@61CD9
	jmp	short @@38	;@61CDC
@@36:	mov	es, word ptr ds:[888Ah]	;@61CDE
	cmp	byte ptr es:[si+0Dh], 6	;@61CE2
	jne	@@37	;@61CE7
	mov	es, word ptr ds:[888Ah]	;@61CE9
	mov	bx, word ptr es:[si]	;@61CED
	mov	es, word ptr ds:[65DEh]	;@61CF0
	cmp	word ptr es:[bx+2], 0	;@61CF4
	je	@@37	;@61CF9
	mov	es, word ptr ds:[888Ah]	;@61CFB
	push	word ptr es:[si+0Bh]	;@61CFF
	call	EMIT_TYPE_DEBUG_INFO	;@61D03
@@37:	add	si, 1Dh	;@61D06
@@38:	cmp	si, word ptr ds:[888Eh]	;@61D09
	jb	@@36	;@61D0D
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@61D0F
	mov	ax, 0E600h	;@61D14
	push	ax	;@61D17
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61D18
	mov	di, 1	;@61D1D
	mov	si, word ptr ds:[888Eh]	;@61D20
	jmp	@@46	;@61D24
@@39:	sub	si, 1Dh	;@61D27
	mov	es, word ptr ds:[888Ah]	;@61D2A
	cmp	byte ptr es:[si+0Dh], 6	;@61D2E
	je	@@40	;@61D33
	jmp	@@46	;@61D35
@@40:	mov	es, word ptr ds:[888Ah]	;@61D38
	mov	bx, word ptr es:[si]	;@61D3C
	mov	es, word ptr ds:[65DEh]	;@61D3F
	cmp	word ptr es:[bx+2], 0	;@61D43
	jne	@@41	;@61D48
	jmp	@@46	;@61D4A
@@41:	mov	es, word ptr ds:[888Ah]	;@61D4D
	mov	ax, word ptr es:[si+2]	;@61D51
	cmp	ax, word ptr ds:[8908h]	;@61D55
	je	@@42	;@61D59
	jmp	@@46	;@61D5B
@@42:	test	di, 3Fh	;@61D5E
	jne	@@43	;@61D62
	mov	al, 88h	;@61D64
	push	ax	;@61D66
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@61D67
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@61D6C
	mov	ax, 0E600h	;@61D71
	push	ax	;@61D74
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61D75
	mov	di, 1	;@61D7A
@@43:	inc	di	;@61D7D
	mov	es, word ptr ds:[888Ah]	;@61D7E
	mov	bx, word ptr es:[si]	;@61D82
	mov	es, word ptr ds:[65DEh]	;@61D85
	push	word ptr es:[bx+2]	;@61D89
	call	WRITE_DEBUG_NAME	;@61D8D
	mov	es, word ptr ds:[888Ah]	;@61D90
	mov	bx, word ptr es:[si+0Bh]	;@61D94
	mov	es, word ptr ds:[65B6h]	;@61D98
	cmp	byte ptr es:[bx], 9	;@61D9C
	jne	@@44	;@61DA0
	cmp	word ptr ds:[890Ch], 0	;@61DA2
	jne	@@44	;@61DA7
	mov	al, 0Fh	;@61DA9
	push	ax	;@61DAB
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61DAC
	jmp	short @@45	;@61DB1
@@44:	mov	es, word ptr ds:[888Ah]	;@61DB3
	mov	bx, word ptr es:[si+0Bh]	;@61DB7
	mov	es, word ptr ds:[65B6h]	;@61DBB
	push	word ptr es:[bx+1]	;@61DBF
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@61DC3
@@45:	mov	al, 0Ah	;@61DC8
	push	ax	;@61DCA
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61DCB
	mov	es, word ptr ds:[888Ah]	;@61DD0
	push	word ptr es:[si+0Fh]	;@61DD4
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61DD8
@@46:	cmp	si, 2	;@61DDD
	jbe	@@47	;@61DE0
	jmp	@@39	;@61DE2
@@47:	cmp	di, 1	;@61DE5
	jle	@@48	;@61DE8
	mov	al, 88h	;@61DEA
	push	ax	;@61DEC
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@61DED
@@48:	pop	di	;@61DF2
	pop	si	;@61DF3
	pop	bp	;@61DF4
	retf	;@61DF5
EMIT_DEBUG_SYMBOLS_END:	inc	bp	;@61DF6
	push	bp	;@61DF7
	mov	bp, sp	;@61DF8
	dec	sp	;@61DFA
	dec	sp	;@61DFB
	mov	bx, word ptr ds:[8ABEh]	;@61DFC
	mov	es, word ptr ds:[8AB0h]	;@61E00
	mov	ax, word ptr es:[bx+0Ch]	;@61E04
	mov	word ptr [bp-2], ax	;@61E08
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@61E0B
	mov	ax, 0E700h	;@61E10
	push	ax	;@61E13
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61E14
	push	word ptr [bp-2]	;@61E19
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61E1C
	mov	al, 88h	;@61E21
	push	ax	;@61E23
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@61E24
	mov	sp, bp	;@61E29
	pop	bp	;@61E2B
	dec	bp	;@61E2C
	ret	;@61E2D
	push	bp	;@61E2E
	mov	bp, sp	;@61E2F
	dec	sp	;@61E31
	dec	sp	;@61E32
	push	si	;@61E33
	push	di	;@61E34
	mov	bx, word ptr ds:[8810h]	;@61E35
	mov	es, word ptr ds:[7A46h]	;@61E39
	mov	ax, word ptr es:[bx+6]	;@61E3D
	mov	word ptr [bp-2], ax	;@61E41
	mov	si, word ptr [bp-2]	;@61E44
	jmp	@@9	;@61E47
@@1:	mov	es, word ptr ds:[65DEh]	;@61E4A
	cmp	byte ptr es:[si+5], 2	;@61E4E
	jne	@@2	;@61E53
	test	word ptr es:[si+6], 80h	;@61E55
	je	@@2	;@61E5B
	push	word ptr es:[si+8]	;@61E5D
	call	EMIT_TYPE_DEBUG_INFO	;@61E61
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@61E64
	mov	ax, 0EB00h	;@61E69
	push	ax	;@61E6C
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61E6D
	push	si	;@61E72
	push	cs	;@61E73
	call	L61937	;@61E74
	mov	es, word ptr ds:[65DEh]	;@61E77
	mov	bx, word ptr es:[si+8]	;@61E7B
	mov	es, word ptr ds:[65B6h]	;@61E7F
	push	word ptr es:[bx+1]	;@61E83
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@61E87
	mov	al, 88h	;@61E8C
	push	ax	;@61E8E
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@61E8F
	jmp	@@8	;@61E94
@@2:	mov	es, word ptr ds:[65DEh]	;@61E97
	cmp	byte ptr es:[si+5], 1	;@61E9B
	jne	@@7	;@61EA0
	push	word ptr es:[si+8]	;@61EA2
	call	EMIT_TYPE_DEBUG_INFO	;@61EA6
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@61EA9
	mov	ax, 0EC00h	;@61EAE
	push	ax	;@61EB1
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61EB2
	push	si	;@61EB7
	push	cs	;@61EB8
	call	L61937	;@61EB9
	mov	es, word ptr ds:[65DEh]	;@61EBC
	mov	bx, word ptr es:[si+8]	;@61EC0
	mov	es, word ptr ds:[65B6h]	;@61EC4
	push	word ptr es:[bx+1]	;@61EC8
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@61ECC
	mov	es, word ptr ds:[65DEh]	;@61ED1
	mov	bx, word ptr es:[si+8]	;@61ED5
	mov	es, word ptr ds:[65B6h]	;@61ED9
	cmp	byte ptr es:[bx], 12h	;@61EDD
	jne	@@5	;@61EE1
	mov	es, word ptr ds:[65DEh]	;@61EE3
	test	word ptr es:[si+6], 20h	;@61EE7
	je	@@5	;@61EED
	mov	bx, word ptr es:[si+8]	;@61EEF
	mov	es, word ptr ds:[65B6h]	;@61EF3
	cmp	byte ptr es:[bx+7], 4	;@61EF7
	jne	@@3	;@61EFC
	mov	al, 98h	;@61EFE
	jmp	short @@4	;@61F00
@@3:	mov	al, 18h	;@61F02
@@4:	jmp	short @@6	;@61F04
@@5:	mov	al, 0	;@61F06
@@6:	push	ax	;@61F08
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61F09
	mov	al, 88h	;@61F0E
	push	ax	;@61F10
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@61F11
	jmp	short @@8	;@61F16
@@7:	mov	es, word ptr ds:[65DEh]	;@61F18
	cmp	byte ptr es:[si+5], 3	;@61F1C
	jne	@@8	;@61F21
	push	word ptr es:[si+8]	;@61F23
	call	EMIT_TYPE_DEBUG_INFO	;@61F27
@@8:	mov	es, word ptr ds:[65DEh]	;@61F2A
	mov	si, word ptr es:[si]	;@61F2E
@@9:	or	si, si	;@61F31
	je	@@10	;@61F33
	jmp	@@1	;@61F35
@@10:	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@61F38
	mov	ax, 0E600h	;@61F3D
	push	ax	;@61F40
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61F41
	mov	di, 1	;@61F46
	mov	si, word ptr [bp-2]	;@61F49
	jmp	short @@14	;@61F4C
@@11:	mov	es, word ptr ds:[65DEh]	;@61F4E
	cmp	byte ptr es:[si+5], 3	;@61F52
	jne	@@13	;@61F57
	test	di, 3Fh	;@61F59
	jne	@@12	;@61F5D
	mov	al, 88h	;@61F5F
	push	ax	;@61F61
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@61F62
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@61F67
	mov	ax, 0E600h	;@61F6C
	push	ax	;@61F6F
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61F70
	mov	di, 1	;@61F75
@@12:	push	si	;@61F78
	call	EMIT_DEBUG_SYMBOL_ENTRY	;@61F79
	inc	di	;@61F7C
@@13:	mov	es, word ptr ds:[65DEh]	;@61F7D
	mov	si, word ptr es:[si]	;@61F81
@@14:	or	si, si	;@61F84
	jne	@@11	;@61F86
	mov	si, word ptr [bp-2]	;@61F88
	jmp	short @@18	;@61F8B
@@15:	mov	es, word ptr ds:[65DEh]	;@61F8D
	cmp	byte ptr es:[si+5], 8	;@61F91
	jne	@@17	;@61F96
	mov	bx, word ptr es:[si+8]	;@61F98
	mov	es, word ptr ds:[65B6h]	;@61F9C
	cmp	word ptr es:[bx+1], 0	;@61FA0
	je	@@17	;@61FA5
	test	di, 3Fh	;@61FA7
	jne	@@16	;@61FAB
	mov	al, 88h	;@61FAD
	push	ax	;@61FAF
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@61FB0
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@61FB5
	mov	ax, 0E600h	;@61FBA
	push	ax	;@61FBD
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@61FBE
	mov	di, 1	;@61FC3
@@16:	inc	di	;@61FC6
	mov	es, word ptr ds:[65DEh]	;@61FC7
	push	word ptr es:[si+2]	;@61FCB
	call	WRITE_DEBUG_NAME	;@61FCF
	mov	es, word ptr ds:[65DEh]	;@61FD2
	mov	bx, word ptr es:[si+8]	;@61FD6
	mov	es, word ptr ds:[65B6h]	;@61FDA
	push	word ptr es:[bx+1]	;@61FDE
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@61FE2
	mov	al, 6	;@61FE7
	push	ax	;@61FE9
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@61FEA
@@17:	mov	es, word ptr ds:[65DEh]	;@61FEF
	mov	si, word ptr es:[si]	;@61FF3
@@18:	or	si, si	;@61FF6
	jne	@@15	;@61FF8
	mov	si, word ptr [bp-2]	;@61FFA
	jmp	short @@22	;@61FFD
@@19:	mov	es, word ptr ds:[65DEh]	;@61FFF
	cmp	byte ptr es:[si+5], 0Bh	;@62003
	jne	@@21	;@62008
	cmp	word ptr es:[si+8], 0	;@6200A
	je	@@21	;@6200F
	mov	bx, word ptr es:[si+8]	;@62011
	mov	es, word ptr ds:[65B6h]	;@62015
	cmp	word ptr es:[bx+1], 0	;@62019
	je	@@21	;@6201E
	mov	es, word ptr ds:[65DEh]	;@62020
	cmp	word ptr es:[si+2], 0	;@62024
	je	@@21	;@62029
	test	di, 3Fh	;@6202B
	jne	@@20	;@6202F
	mov	al, 88h	;@62031
	push	ax	;@62033
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@62034
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@62039
	mov	ax, 0E600h	;@6203E
	push	ax	;@62041
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@62042
	mov	di, 1	;@62047
@@20:	mov	es, word ptr ds:[65DEh]	;@6204A
	push	word ptr es:[si+2]	;@6204E
	call	WRITE_DEBUG_NAME	;@62052
	mov	es, word ptr ds:[65DEh]	;@62055
	mov	bx, word ptr es:[si+8]	;@62059
	mov	es, word ptr ds:[65B6h]	;@6205D
	push	word ptr es:[bx+1]	;@62061
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@62065
	mov	al, 7	;@6206A
	push	ax	;@6206C
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@6206D
	inc	di	;@62072
@@21:	mov	es, word ptr ds:[65DEh]	;@62073
	mov	si, word ptr es:[si]	;@62077
@@22:	or	si, si	;@6207A
	jne	@@19	;@6207C
	cmp	di, 1	;@6207E
	jle	@@23	;@62081
	mov	al, 88h	;@62083
	push	ax	;@62085
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@62086
@@23:	pop	di	;@6208B
	pop	si	;@6208C
	mov	sp, bp	;@6208D
	pop	bp	;@6208F
	retf	;@62090
WRITE_DEBUG_NAME:	inc	bp	;@62091
	push	bp	;@62092
	mov	bp, sp	;@62093
	push	si	;@62095
	mov	si, word ptr [bp+4]	;@62096
	push	ds	;@62099
	mov	ax, 616Ch	;@6209A
	push	ax	;@6209D
	mov	es, word ptr ds:[7A4Eh]	;@6209E
	mov	bx, word ptr es:[si+4]	;@620A2
	push	word ptr [bx]	;@620A6
	push	word ptr es:[si+2]	;@620A8
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@620AC
	push	ds	;@620B1
	mov	ax, 616Ch	;@620B2
	push	ax	;@620B5
	db	9Ah, 25h, 0, 80h, 4	; lcall 0x480, 0x25	;@620B6
	pop	si	;@620BB
	pop	bp	;@620BC
	dec	bp	;@620BD
	ret	2	;@620BE
O137	ends

G620C1	segment byte public 'CODE'
	db	0FDh, 3, 0EAh, 3, 7Fh, 3, 77h, 3, 69h, 3, 60h, 3, 57h, 3, 27h	;@620C1
	db	3, 1Fh, 3, 0EBh, 2, 0DBh, 2, 0D2h, 2, 0B5h, 2, 0ADh, 2, 0A5h, 2
	db	92h, 2, 89h, 2, 5Dh, 2, 33h, 2, 1Ah, 2, 7, 2, 0FFh, 1, 0F5h, 1
	db	0F0h, 1, 0CAh, 1, 0C5h, 1, 0B1h, 1, 9Ch, 1, 93h, 1, 83h, 1, 73h
	db	1, 6Bh, 1, 61h, 1, 4Ah, 1, 40h, 1, 38h, 1, 30h, 1, 26h, 1, 1Eh
	db	1, 0DCh, 0, 0B9h, 0, 91h, 0, 7Dh, 0, 78h, 0, 1Ah, 0, 0F9h, 7, 0E8h
	db	7, 0CEh, 7, 0BDh, 7, 0A8h, 7, 9Fh, 7, 96h, 7, 8Eh, 7, 69h, 7, 5Eh
	db	7, 53h, 7, 46h, 7, 3Dh, 7, 0F8h, 5, 0D9h, 5, 0D1h, 5, 0ACh, 5
	db	0A3h, 5, 9Eh, 5, 52h, 5, 4Ah, 5, 22h, 5, 19h, 5, 14h, 5, 0CFh
	db	4, 0C6h, 4, 0C1h, 4, 9Dh, 4, 94h, 4, 55h, 4, 4Dh, 4, 45h, 4, 32h
	db	4, 29h, 4, 0CCh, 0Bh, 0BFh, 0Bh, 0B2h, 0Bh, 93h, 0Bh, 86h, 0Bh
	db	7Dh, 0Bh, 5, 0Bh, 0EFh, 0Ah, 0A8h, 0Ah, 70h, 0Ah, 53h, 0Ah, 4Ah
	db	0Ah, 45h, 0Ah, 38h, 0Ah, 26h, 0Ah, 1Eh, 0Ah, 16h, 0Ah, 0DDh, 9
	db	0D4h, 9, 96h, 9, 83h, 9, 6Bh, 9, 55h, 9, 4Ch, 9, 47h, 9, 3Ah, 9
	db	28h, 9, 1Fh, 9, 0E9h, 8, 0E1h, 8, 0CAh, 8, 0C1h, 8, 0B0h, 8, 88h
	db	8, 77h, 8, 6Bh, 8, 5Ah, 8, 4Dh, 8, 3Ch, 8, 31h, 8, 20h, 8, 16h
	db	8, 0BBh, 0Fh, 0B2h, 0Fh, 4Fh, 0Fh, 33h, 0Fh, 25h, 0Fh, 18h, 0Fh
	db	0Eh, 0Fh, 0, 0Fh, 0EAh, 0Eh, 0DDh, 0Eh, 0D3h, 0Eh, 0C5h, 0Eh, 0AEh
	db	0Eh, 0A1h, 0Eh, 94h, 0Eh, 75h, 0Eh, 68h, 0Eh, 42h, 0Eh, 1Ah, 0Eh
	db	11h, 0Eh, 0Ch, 0Eh, 92h, 0Dh, 89h, 0Dh, 0FDh, 0Ch, 0F5h, 0Ch, 0EDh
	db	0Ch, 0E4h, 0Ch, 0DBh, 0Ch, 0C3h, 0Ch, 0B2h, 0Ch, 0A3h, 0Ch, 9Bh
	db	0Ch, 7Eh, 0Ch, 6Bh, 0Ch, 63h, 0Ch, 40h, 0Ch, 3Ah, 0Ch, 28h, 0Ch
	db	0Bh, 0Ch, 59h, 13h, 4Fh, 13h, 29h, 13h, 10h, 13h, 8, 13h, 0E5h
	db	12h, 0DCh, 12h, 0D7h, 12h, 8Dh, 12h, 85h, 12h, 61h, 12h, 58h, 12h
	db	53h, 12h, 13h, 12h, 0Ah, 12h, 5, 12h, 0E4h, 11h, 0DBh, 11h, 0B4h
	db	11h, 0ACh, 11h, 6Fh, 11h, 55h, 11h, 4Ch, 11h, 32h, 11h, 2Ah, 11h
	db	10h, 11h, 7, 11h, 0C7h, 10h, 0BFh, 10h, 0B7h, 10h, 0AEh, 10h, 90h
	db	10h, 7Bh, 10h, 6Eh, 10h, 66h, 10h, 4Fh, 10h, 18h, 10h, 0Fh, 10h
	db	0Ah, 10h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G620C1	ends

O139	segment para public 'CODE'
	assume	cs:O139
L62270:	push	bp	;@62270
	mov	bp, sp	;@62271
	push	ds	;@62273
	mov	ax, 88E6h	;@62274
	push	ax	;@62277
	xor	ax, ax	;@62278
	push	ax	;@6227A
	mov	ax, 43h	;@6227B
	push	ax	;@6227E
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@6227F
	pop	bp	;@62284
	retf	;@62285
	push	bp	;@62286
	mov	bp, sp	;@62287
	db	9Ah, 11h, 2Eh, 10h, 0	; lcall 0x10, 0x2e11	;@62289
	cbw	;@6228E
	mov	word ptr ds:[885Ch], ax	;@6228F
	db	9Ah, 11h, 2Eh, 10h, 0	; lcall 0x10, 0x2e11	;@62292
	cbw	;@62297
	mov	word ptr ds:[8864h], ax	;@62298
	mov	al, byte ptr ds:[8864h]	;@6229B
	push	ax	;@6229E
	db	9Ah, 0EEh, 2Dh, 10h, 0	; lcall 0x10, 0x2dee	;@6229F
	mov	ax, 2	;@622A4
	mov	word ptr ds:[8872h], ax	;@622A7
	mov	word ptr ds:[8874h], ax	;@622AA
	mov	word ptr ds:[8876h], 0	;@622AD
	push	ds	;@622B3
	mov	ax, 8870h	;@622B4
	push	ax	;@622B7
	mov	ax, 2	;@622B8
	push	ax	;@622BB
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@622BC
	mov	ax, 2	;@622C1
	mov	word ptr ds:[88A6h], ax	;@622C4
	mov	word ptr ds:[88A8h], ax	;@622C7
	mov	word ptr ds:[88AAh], 0	;@622CA
	push	ds	;@622D0
	mov	ax, 88A4h	;@622D1
	push	ax	;@622D4
	mov	ax, 2	;@622D5
	push	ax	;@622D8
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@622D9
	mov	ax, 4	;@622DE
	mov	word ptr ds:[889Eh], ax	;@622E1
	mov	word ptr ds:[88A0h], ax	;@622E4
	mov	word ptr ds:[88A2h], 0	;@622E7
	push	ds	;@622ED
	mov	ax, 889Ch	;@622EE
	push	ax	;@622F1
	mov	ax, 4	;@622F2
	push	ax	;@622F5
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@622F6
	mov	ax, 4	;@622FB
	mov	word ptr ds:[88B6h], ax	;@622FE
	mov	word ptr ds:[88B8h], ax	;@62301
	mov	word ptr ds:[88BAh], 0	;@62304
	push	ds	;@6230A
	mov	ax, 88B4h	;@6230B
	push	ax	;@6230E
	mov	ax, 4	;@6230F
	push	ax	;@62312
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@62313
	xor	ax, ax	;@62318
	mov	word ptr ds:[88CEh], ax	;@6231A
	mov	word ptr ds:[88D0h], ax	;@6231D
	mov	word ptr ds:[88D2h], 0	;@62320
	push	ds	;@62326
	mov	ax, 88CCh	;@62327
	push	ax	;@6232A
	xor	ax, ax	;@6232B
	push	ax	;@6232D
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@6232E
	xor	ax, ax	;@62333
	mov	word ptr ds:[88DEh], ax	;@62335
	mov	word ptr ds:[88E0h], ax	;@62338
	mov	word ptr ds:[88E2h], 0	;@6233B
	push	ds	;@62341
	mov	ax, 88DCh	;@62342
	push	ax	;@62345
	xor	ax, ax	;@62346
	push	ax	;@62348
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@62349
	xor	ax, ax	;@6234E
	mov	word ptr ds:[8884h], ax	;@62350
	mov	word ptr ds:[8886h], ax	;@62353
	mov	word ptr ds:[8888h], 0	;@62356
	push	ds	;@6235C
	mov	ax, 8882h	;@6235D
	push	ax	;@62360
	xor	ax, ax	;@62361
	push	ax	;@62363
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@62364
	xor	ax, ax	;@62369
	mov	word ptr ds:[88D6h], ax	;@6236B
	mov	word ptr ds:[88D8h], ax	;@6236E
	mov	word ptr ds:[88DAh], 0	;@62371
	push	ds	;@62377
	mov	ax, 88D4h	;@62378
	push	ax	;@6237B
	xor	ax, ax	;@6237C
	push	ax	;@6237E
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@6237F
	mov	ax, 2	;@62384
	mov	word ptr ds:[888Ch], ax	;@62387
	mov	word ptr ds:[888Eh], ax	;@6238A
	mov	word ptr ds:[8890h], 0	;@6238D
	push	ds	;@62393
	mov	ax, 888Ah	;@62394
	push	ax	;@62397
	mov	ax, 2	;@62398
	push	ax	;@6239B
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@6239C
	xor	ax, ax	;@623A1
	mov	word ptr ds:[8868h], ax	;@623A3
	mov	word ptr ds:[886Ah], ax	;@623A6
	mov	word ptr ds:[886Ch], 0	;@623A9
	push	ds	;@623AF
	mov	ax, 8866h	;@623B0
	push	ax	;@623B3
	xor	ax, ax	;@623B4
	push	ax	;@623B6
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@623B7
	push	word ptr [bp+8]	;@623BC
	push	word ptr [bp+6]	;@623BF
	db	9Ah, 20h, 0, 60h, 4	; lcall 0x460, 0x20	;@623C2
	pop	bp	;@623C7
	retf	4	;@623C8
	push	bp	;@623CB
	mov	bp, sp	;@623CC
	cmp	word ptr [bp+6], 0	;@623CE
	je	@@1	;@623D2
	db	9Ah, 29h, 1, 30h, 0	; lcall 0x30, 0x129	;@623D4
	jmp	short @@2	;@623D9
@@1:	call	dword ptr ds:[8A08h]	;@623DB
	db	9Ah, 0C5h, 0, 30h, 0	; lcall 0x30, 0xc5	;@623DF
@@2:	push	word ptr ds:[8864h]	;@623E4
	db	9Ah, 0FEh, 1Eh, 10h, 0	; lcall 0x10, 0x1efe	;@623E8
	push	word ptr ds:[8864h]	;@623ED
	db	9Ah, 59h, 2Eh, 10h, 0	; lcall 0x10, 0x2e59	;@623F1
	push	word ptr ds:[885Ch]	;@623F6
	db	9Ah, 0FEh, 1Eh, 10h, 0	; lcall 0x10, 0x1efe	;@623FA
	push	word ptr ds:[885Ch]	;@623FF
	db	9Ah, 59h, 2Eh, 10h, 0	; lcall 0x10, 0x2e59	;@62403
	pop	bp	;@62408
	retf	2	;@62409
O139	ends

G6240C	segment byte public 'CODE'
	db	96h, 1, 8Dh, 1, 84h, 1, 7Bh, 1, 72h, 1, 67h, 1, 55h, 1, 4Ah, 1	;@6240C
	db	2Fh, 1, 12h, 1, 0F7h, 0, 0DCh, 0, 0C1h, 0, 0A6h, 0, 89h, 0, 6Ch
	db	0, 4Fh, 0, 32h, 0, 25h, 0, 1Ch, 0, 12h, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0
G6240C	ends

O140	segment para public 'CODE'
	assume	cs:O140
INIT_CODEGEN_POOLS:	push	bp	;@62440
	mov	bp, sp	;@62441
	xor	ax, ax	;@62443
	mov	word ptr ds:[8A5Ah], ax	;@62445
	mov	word ptr ds:[8A5Ch], ax	;@62448
	mov	word ptr ds:[8A5Eh], 0	;@6244B
	push	ds	;@62451
	mov	ax, 8A58h	;@62452
	push	ax	;@62455
	xor	ax, ax	;@62456
	push	ax	;@62458
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@62459
	mov	ax, 2	;@6245E
	mov	word ptr ds:[8A62h], ax	;@62461
	mov	word ptr ds:[8A64h], ax	;@62464
	mov	word ptr ds:[8A66h], 0	;@62467
	push	ds	;@6246D
	mov	ax, 8A60h	;@6246E
	push	ax	;@62471
	mov	ax, 2	;@62472
	push	ax	;@62475
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@62476
	mov	ax, 2	;@6247B
	mov	word ptr ds:[8A7Ah], ax	;@6247E
	mov	word ptr ds:[8A7Ch], ax	;@62481
	mov	word ptr ds:[8A7Eh], 0	;@62484
	push	ds	;@6248A
	mov	ax, 8A78h	;@6248B
	push	ax	;@6248E
	mov	ax, 2	;@6248F
	push	ax	;@62492
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@62493
	mov	ax, 2	;@62498
	mov	word ptr ds:[8AA2h], ax	;@6249B
	mov	word ptr ds:[8AA4h], ax	;@6249E
	mov	word ptr ds:[8AA6h], 0	;@624A1
	push	ds	;@624A7
	mov	ax, 8AA0h	;@624A8
	push	ax	;@624AB
	mov	ax, 2	;@624AC
	push	ax	;@624AF
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@624B0
	mov	ax, 2	;@624B5
	mov	word ptr ds:[8A4Ah], ax	;@624B8
	mov	word ptr ds:[8A4Ch], ax	;@624BB
	mov	word ptr ds:[8A4Eh], 0	;@624BE
	push	ds	;@624C4
	mov	ax, 8A48h	;@624C5
	push	ax	;@624C8
	mov	ax, 2	;@624C9
	push	ax	;@624CC
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@624CD
	mov	ax, 2	;@624D2
	mov	word ptr ds:[8A52h], ax	;@624D5
	mov	word ptr ds:[8A54h], ax	;@624D8
	mov	word ptr ds:[8A56h], 0	;@624DB
	push	ds	;@624E1
	mov	ax, 8A50h	;@624E2
	push	ax	;@624E5
	mov	ax, 2	;@624E6
	push	ax	;@624E9
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@624EA
	xor	ax, ax	;@624EF
	mov	word ptr ds:[8A8Ah], ax	;@624F1
	mov	word ptr ds:[8A8Ch], ax	;@624F4
	mov	word ptr ds:[8A8Eh], 0	;@624F7
	push	ds	;@624FD
	mov	ax, 8A88h	;@624FE
	push	ax	;@62501
	xor	ax, ax	;@62502
	push	ax	;@62504
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@62505
	xor	ax, ax	;@6250A
	mov	word ptr ds:[8AAAh], ax	;@6250C
	mov	word ptr ds:[8AACh], ax	;@6250F
	mov	word ptr ds:[8AAEh], 0	;@62512
	push	ds	;@62518
	mov	ax, 8AA8h	;@62519
	push	ax	;@6251C
	xor	ax, ax	;@6251D
	push	ax	;@6251F
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@62520
	xor	ax, ax	;@62525
	mov	word ptr ds:[8A82h], ax	;@62527
	mov	word ptr ds:[8A84h], ax	;@6252A
	mov	word ptr ds:[8A86h], 0	;@6252D
	push	ds	;@62533
	mov	ax, 8A80h	;@62534
	push	ax	;@62537
	xor	ax, ax	;@62538
	push	ax	;@6253A
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@6253B
	xor	ax, ax	;@62540
	mov	word ptr ds:[8A92h], ax	;@62542
	mov	word ptr ds:[8A94h], ax	;@62545
	mov	word ptr ds:[8A96h], 0	;@62548
	push	ds	;@6254E
	mov	ax, 8A90h	;@6254F
	push	ax	;@62552
	xor	ax, ax	;@62553
	push	ax	;@62555
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@62556
	xor	ax, ax	;@6255B
	mov	word ptr ds:[8A9Ah], ax	;@6255D
	mov	word ptr ds:[8A9Ch], ax	;@62560
	mov	word ptr ds:[8A9Eh], 0	;@62563
	push	ds	;@62569
	mov	ax, 8A98h	;@6256A
	push	ax	;@6256D
	xor	ax, ax	;@6256E
	push	ax	;@62570
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@62571
	xor	ax, ax	;@62576
	mov	word ptr ds:[8A72h], ax	;@62578
	mov	word ptr ds:[8A74h], ax	;@6257B
	mov	word ptr ds:[8A76h], 0	;@6257E
	push	ds	;@62584
	mov	ax, 8A70h	;@62585
	push	ax	;@62588
	xor	ax, ax	;@62589
	push	ax	;@6258B
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@6258C
	xor	ax, ax	;@62591
	mov	word ptr ds:[89E2h], ax	;@62593
	mov	word ptr ds:[89E4h], ax	;@62596
	mov	word ptr ds:[89E6h], 0	;@62599
	push	ds	;@6259F
	mov	ax, 89E0h	;@625A0
	push	ax	;@625A3
	xor	ax, ax	;@625A4
	push	ax	;@625A6
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@625A7
	mov	ax, 2	;@625AC
	mov	word ptr ds:[8AB2h], ax	;@625AF
	mov	word ptr ds:[8AB4h], ax	;@625B2
	mov	word ptr ds:[8AB6h], 0	;@625B5
	push	ds	;@625BB
	mov	ax, 8AB0h	;@625BC
	push	ax	;@625BF
	mov	ax, 2	;@625C0
	push	ax	;@625C3
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@625C4
	xor	ax, ax	;@625C9
	mov	word ptr ds:[8A6Ah], ax	;@625CB
	mov	word ptr ds:[8A6Ch], ax	;@625CE
	mov	word ptr ds:[8A6Eh], 0	;@625D1
	push	ds	;@625D7
	mov	ax, 8A68h	;@625D8
	push	ax	;@625DB
	xor	ax, ax	;@625DC
	push	ax	;@625DE
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@625DF
	mov	word ptr ds:[88E8h], 18h	;@625E4
	push	ds	;@625EA
	mov	ax, 8ABAh	;@625EB
	push	ax	;@625EE
	xor	ax, ax	;@625EF
	push	ax	;@625F1
	mov	ax, 1Ch	;@625F2
	push	ax	;@625F5
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@625F6
	mov	ax, word ptr ds:[176Eh]	;@625FB
	or	ax, word ptr ds:[1770h]	;@625FE
	db	74h, 14h	; je @@2	;@62602
	cmp	byte ptr ds:[1734h], 0	;@62604
	je	@@1	;@62609
	cmp	byte ptr ds:[1735h], 0	;@6260B
	db	75h, 6	; jne @@2	;@62610
@@1:	db	81h, 0Eh, 0EEh, 88h, 1, 0	; or word ptr ds:[88EEh], 1	;@62612
@@2:	db	80h, 3Eh, 34h, 17h, 0	; cmp byte ptr ds:[1734h], 0	;@62618
	je	@@3	;@6261D
	push	word ptr [bp+8]	;@6261F
	push	word ptr [bp+6]	;@62622
	db	9Ah, 34h, 0, 98h, 5	; lcall 0x598, 0x34	;@62625
	jmp	short @@4	;@6262A
@@3:	push	word ptr [bp+8]	;@6262C
	push	word ptr [bp+6]	;@6262F
	db	9Ah, 25h, 0, 70h, 4	; lcall 0x470, 0x25	;@62632
@@4:	pop	bp	;@62637
	retf	4	;@62638
O140	ends
	end
