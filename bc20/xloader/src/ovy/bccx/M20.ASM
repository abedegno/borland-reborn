	.286p
	locals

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
	db	9Ah, 34h, 0, 40h, 2	; lcall 0x240, 0x34	;@3434F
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
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@34386
	push	dx	;@3438B
	push	ax	;@3438C
	xor	ax, ax	;@3438D
	xor	dx, dx	;@3438F
	push	ax	;@34391
	push	dx	;@34392
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@34393
	jmp	@@25	;@34398
@@5:	lea	ax, [bp-16h]	;@3439B
	push	ss	;@3439E
	push	ax	;@3439F
	lea	ax, [bp-12h]	;@343A0
	push	ss	;@343A3
	push	ax	;@343A4
	mov	cx, 3	;@343A5
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@343A8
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
	db	9Ah, 3Eh, 0, 40h, 2	; lcall 0x240, 0x3e	;@343D1
	cmp	word ptr [bp-0Eh], 0	;@343D6
	je	@@6	;@343DA
	mov	ax, 96h	;@343DC
	push	ax	;@343DF
	push	word ptr [bp-8]	;@343E0
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@343E3
@@6:	cmp	word ptr [bp-8], 0	;@343E8
	je	@@7	;@343EC
	cmp	word ptr [bp-0Ch], 0	;@343EE
	je	@@8	;@343F2
@@7:	mov	ax, 79h	;@343F4
	push	ax	;@343F7
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@343F8
	jmp	@@23	;@343FD
@@8:	cmp	word ptr [bp-2], 37h	;@34400
	jne	@@9	;@34404
	push	word ptr [bp-6]	;@34406
	lea	ax, [bp-16h]	;@34409
	mov	dx, ss	;@3440C
	mov	cx, 4	;@3440E
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@34411
	push	word ptr [bp-8]	;@34416
	db	9Ah, 3Eh, 0, 0C0h, 1	; lcall 0x1c0, 0x3e	;@34419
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
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@34477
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
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@344B3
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
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@344D5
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
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@344F8
	mov	bx, word ptr ds:[60DEh]	;@344FD
	shl	bx, 1	;@34501
	test	word ptr [bx+7D3h], 10h	;@34503
	jne	@@25	;@34509
	mov	ax, 0CDh	;@3450B
	push	ax	;@3450E
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@3450F
	mov	byte ptr ds:[6694h], 1	;@34514
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@34519
	mov	ax, 7	;@3451E
	push	ax	;@34521
	db	9Ah, 20h, 0, 88h, 2	; lcall 0x288, 0x20	;@34522
	jmp	short @@25	;@34527
@@24:	cmp	word ptr ds:[60DEh], 7	;@34529
	je	@@25	;@3452E
	mov	ax, 0CAh	;@34530
	push	ax	;@34533
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@34534
@@25:	mov	bx, word ptr ds:[60DEh]	;@34539
	shl	bx, 1	;@3453D
	test	word ptr [bx+7D3h], 10h	;@3453F
	je	@@26	;@34545
	jmp	@@5	;@34547
@@26:	mov	ax, 7	;@3454A
	push	ax	;@3454D
	mov	ax, 1Fh	;@3454E
	push	ax	;@34551
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@34552
@@27:	push	ds	;@34557
	mov	ax, 659Eh	;@34558
	push	ax	;@3455B
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@3455C
	or	al, al	;@34561
	je	@@28	;@34563
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@34565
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
	push	bp	;@345A4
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
	je	@@34	;@345C1
	push	si	;@345C3
	call	PARSE_KR_PARAMETERS	;@345C4
	cmp	word ptr ds:[60DEh], 5	;@345C7
	je	@@34	;@345CC
	mov	ax, 0CDh	;@345CE
	push	ax	;@345D1
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@345D2
	mov	byte ptr ds:[6694h], 1	;@345D7
@@32:	mov	ax, 5	;@345DC
	push	ax	;@345DF
	db	9Ah, 20h, 0, 88h, 2	; lcall 0x288, 0x20	;@345E0
	cmp	word ptr ds:[60DEh], 7	;@345E5
	jne	@@33	;@345EA
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@345EC
@@33:	cmp	word ptr ds:[60DEh], 7	;@345F1
	je	@@32	;@345F6
@@34:	mov	word ptr ds:[6654h], di	;@345F8
	or	di, di	;@345FC
	je	@@35	;@345FE
	mov	al, byte ptr [bp+6]	;@34600
	mov	ah, 0	;@34603
	or	ax, ax	;@34605
	jne	@@35	;@34607
	push	di	;@34609
	push	si	;@3460A
	push	word ptr [bp+0Eh]	;@3460B
	push	ss	;@3460E
	lea	ax, [bp+0Ch]	;@3460F
	push	ax	;@34612
	mov	al, byte ptr [bp+8]	;@34613
	push	ax	;@34616
	db	9Ah, 20h, 0, 0B8h, 3	; lcall 0x3b8, 0x20	;@34617
@@35:	cmp	word ptr ds:[6654h], 0	;@3461C
	jne	@@36	;@34621
	mov	word ptr [bp-2], 0	;@34623
	jmp	short @@38	;@34628
@@36:	cmp	word ptr [bp+0Ah], 35h	;@3462A
	jne	@@37	;@3462E
	cmp	word ptr ds:[64CAh], 0	;@34630
	jne	@@37	;@34635
	mov	ax, 102h	;@34637
	push	ax	;@3463A
	push	ds	;@3463B
	mov	ax, 0FF6h	;@3463C
	push	ax	;@3463F
	xor	ax, ax	;@34640
	xor	dx, dx	;@34642
	push	ax	;@34644
	push	dx	;@34645
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@34646
@@37:	push	word ptr ds:[6654h]	;@3464B
	push	si	;@3464F
	push	word ptr [bp+0Eh]	;@34650
	push	word ptr [bp+0Ch]	;@34653
	db	9Ah, 39h, 0, 0B8h, 3	; lcall 0x3b8, 0x39	;@34656
	mov	word ptr [bp-2], ax	;@3465B
@@38:	cmp	word ptr [bp-2], 0	;@3465E
	jne	@@39	;@34662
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
	db	9Ah, 25h, 0, 0C0h, 1	; lcall 0x1c0, 0x25	;@34678
@@39:	mov	bx, word ptr [bp-2]	;@3467D
	mov	es, word ptr ds:[662Ch]	;@34680
	test	byte ptr es:[bx+6], 2	;@34684
	je	@@40	;@34689
	mov	ax, 0B0h	;@3468B
	push	ax	;@3468E
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@3468F
@@40:	mov	word ptr ds:[616Ah], 0	;@34694
	mov	bx, word ptr [bp-2]	;@3469A
	mov	es, word ptr ds:[662Ch]	;@3469D
	push	word ptr es:[bx+2]	;@346A1
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@346A5
	mov	word ptr ds:[68DEh], dx	;@346AA
	mov	word ptr ds:[68DCh], ax	;@346AE
	cmp	byte ptr ds:[65CAh], 0	;@346B1
	je	@@41	;@346B6
	cmp	byte ptr ds:[79F5h], 0	;@346B8
	je	@@41	;@346BD
	mov	es, word ptr ds:[65B6h]	;@346BF
	or	byte ptr es:[si+0Ch], 20h	;@346C3
	mov	byte ptr ds:[79F5h], 0	;@346C8
@@41:	mov	bx, word ptr [bp-2]	;@346CD
	mov	es, word ptr ds:[662Ch]	;@346D0
	or	byte ptr es:[bx+6], 3	;@346D4
	mov	al, byte ptr es:[bx+7]	;@346D9
	mov	ah, 0	;@346DD
	sar	ax, 1	;@346DF
	sar	ax, 1	;@346E1
	sar	ax, 1	;@346E3
	cmp	ax, 2	;@346E5
	jne	@@42	;@346E8
	mov	al, byte ptr es:[bx+7]	;@346EA
	and	al, 7	;@346EE
	or	al, 8	;@346F0
	mov	byte ptr es:[bx+7], al	;@346F2
@@42:	cmp	word ptr [bp+0Ah], 6Bh	;@346F6
	jne	@@44	;@346FA
	mov	bx, word ptr [bp-2]	;@346FC
	mov	es, word ptr ds:[662Ch]	;@346FF
	test	byte ptr es:[bx+6], 4	;@34703
	je	@@43	;@34708
	mov	ax, 0BAh	;@3470A
	push	ax	;@3470D
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@3470E
@@43:	push	word ptr [bp-2]	;@34713
	db	9Ah, 25h, 0, 90h, 2	; lcall 0x290, 0x25	;@34716
	push	word ptr [bp-2]	;@3471B
	mov	al, 0	;@3471E
	push	ax	;@34720
	db	9Ah, 20h, 0, 90h, 2	; lcall 0x290, 0x20	;@34721
	jmp	@@58	;@34726
@@44:	cmp	byte ptr ds:[65CAh], 0	;@34729
	je	@@46	;@3472E
	push	word ptr [bp-2]	;@34730
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@34733
	mov	word ptr [bp-8], ax	;@34738
	cmp	byte ptr ds:[1783h], 3	;@3473B
	jne	@@45	;@34740
	push	word ptr [bp-8]	;@34742
	call	dword ptr ds:[8350h]	;@34745
	cmp	ax, 0FFFFh	;@34749
	jne	@@46	;@3474C
@@45:	push	word ptr [bp-8]	;@3474E
	push	word ptr ds:[8880h]	;@34751
	call	dword ptr ds:[835Ch]	;@34755
@@46:	push	word ptr [bp-2]	;@34759
	push	si	;@3475C
	nop	;@3475D
	push	cs	;@3475E
	call	@@80	;@3475F
	mov	bx, word ptr ds:[65B4h]	;@34762
	mov	es, word ptr ds:[7A46h]	;@34766
	mov	ax, word ptr ds:[6126h]	;@3476A
	inc	ax	;@3476D
	mov	word ptr es:[bx+2], ax	;@3476E
	cmp	word ptr ds:[6654h], 0	;@34772
	jne	@@50	;@34777
	cmp	word ptr [bp+0Ch], 3	;@34779
	jne	@@49	;@3477D
	cmp	word ptr ds:[60DEh], 21h	;@3477F
	jne	@@49	;@34784
	jmp	short @@48	;@34786
@@47:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@34788
@@48:	cmp	word ptr ds:[60DEh], 5	;@3478D
	je	@@49	;@34792
	cmp	word ptr ds:[60DEh], 0	;@34794
	jne	@@47	;@34799
@@49:	jmp	short @@53	;@3479B
@@50:	mov	ax, word ptr [bp+0Ch]	;@3479D
	cmp	ax, 3	;@347A0
	je	@@51	;@347A3
	cmp	ax, 4	;@347A5
	je	@@52	;@347A8
	jmp	short @@53	;@347AA
@@51:	db	9Ah, 25h, 0, 18h, 2	; lcall 0x218, 0x25	;@347AC
	jmp	short @@54	;@347B1
@@52:	db	9Ah, 2Ah, 0, 18h, 2	; lcall 0x218, 0x2a	;@347B3
	jmp	short @@54	;@347B8
@@53:	db	9Ah, 34h, 0, 0, 2	; lcall 0x200, 0x34	;@347BA
@@54:	nop	;@347BF
	push	cs	;@347C0
	call	@@88	;@347C1
	cmp	word ptr ds:[60DEh], 6	;@347C4
	jne	@@55	;@347C9
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@347CB
	jmp	short @@58	;@347D0
@@55:	mov	ax, 1Dh	;@347D2
	push	ax	;@347D5
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@347D6
	mov	byte ptr ds:[6694h], 1	;@347DB
	jmp	short @@57	;@347E0
@@56:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@347E2
@@57:	mov	bx, word ptr ds:[60DEh]	;@347E7
	shl	bx, 1	;@347EB
	test	word ptr [bx+7D3h], 8	;@347ED
	jne	@@58	;@347F3
	mov	bx, word ptr ds:[60DEh]	;@347F5
	shl	bx, 1	;@347F9
	test	word ptr [bx+7D3h], 10h	;@347FB
	jne	@@58	;@34801
	cmp	word ptr ds:[60DEh], 0	;@34803
	jne	@@56	;@34808
@@58:	mov	word ptr ds:[7A4Ch], 0	;@3480A
	mov	ax, word ptr [bp-6]	;@34810
	mov	word ptr ds:[7A4Ah], ax	;@34813
	mov	word ptr ds:[68DEh], 0	;@34816
	mov	word ptr ds:[68DCh], 0	;@3481C
	pop	di	;@34822
	pop	si	;@34823
	mov	sp, bp	;@34824
	pop	bp	;@34826
	retf	0Eh	;@34827
@@59:	push	bp	;@3482A
	mov	bp, sp	;@3482B
	sub	sp, 4	;@3482D
	push	si	;@34830
	push	di	;@34831
	mov	di, word ptr [bp+8]	;@34832
	mov	word ptr [bp-4], 0	;@34835
	jmp	@@73	;@3483A
@@60:	inc	word ptr [bp-4]	;@3483D
	mov	al, byte ptr ds:[64BCh]	;@34840
	mov	ah, 0	;@34843
	or	ax, ax	;@34845
	jne	@@61	;@34847
	mov	es, word ptr ds:[6644h]	;@34849
	cmp	word ptr es:[di+4], 0	;@3484D
	jne	@@61	;@34852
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
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@34864
@@61:	mov	es, word ptr ds:[6644h]	;@34869
	push	word ptr es:[di+4]	;@3486D
	mov	ax, 5	;@34871
	push	ax	;@34874
	db	9Ah, 4Dh, 0, 28h, 3	; lcall 0x328, 0x4d	;@34875
	mov	si, ax	;@3487A
	mov	es, word ptr ds:[662Ch]	;@3487C
	or	byte ptr es:[si+6], 2	;@34880
	cmp	byte ptr ds:[79FBh], 0	;@34885
	jne	@@62	;@3488A
	cmp	byte ptr ds:[64BCh], 0	;@3488C
	je	@@63	;@34891
	mov	es, word ptr ds:[6644h]	;@34893
	cmp	byte ptr es:[di+7], 0	;@34897
	je	@@63	;@3489C
@@62:	mov	es, word ptr ds:[662Ch]	;@3489E
	or	byte ptr es:[si+6], 4	;@348A2
@@63:	cmp	byte ptr ds:[64BCh], 0	;@348A7
	je	@@64	;@348AC
	mov	es, word ptr ds:[6644h]	;@348AE
	mov	bx, word ptr es:[di+2]	;@348B2
	mov	es, word ptr ds:[65B6h]	;@348B6
	mov	bx, word ptr es:[bx]	;@348BA
	test	byte ptr [bx+9EAh], 40h	;@348BD
	je	@@64	;@348C2
	mov	es, word ptr ds:[6644h]	;@348C4
	mov	bx, word ptr es:[di+2]	;@348C8
	mov	es, word ptr ds:[65B6h]	;@348CC
	test	byte ptr es:[bx+2], 4	;@348D0
	je	@@64	;@348D5
	mov	es, word ptr ds:[6644h]	;@348D7
	push	word ptr es:[di+2]	;@348DB
	xor	ax, ax	;@348DF
	push	ax	;@348E1
	mov	al, 1	;@348E2
	push	ax	;@348E4
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@348E5
	mov	es, word ptr ds:[662Ch]	;@348EA
	mov	word ptr es:[si+4], ax	;@348EE
	or	byte ptr es:[si+6], 20h	;@348F2
	jmp	short @@65	;@348F7
@@64:	mov	es, word ptr ds:[6644h]	;@348F9
	mov	ax, word ptr es:[di+2]	;@348FD
	mov	es, word ptr ds:[662Ch]	;@34901
	mov	word ptr es:[si+4], ax	;@34905
@@65:	mov	es, word ptr ds:[662Ch]	;@34909
	mov	al, byte ptr es:[si+7]	;@3490D
	and	al, 7	;@34911
	or	al, 30h	;@34913
	mov	byte ptr es:[si+7], al	;@34915
	mov	word ptr es:[si+8], 0	;@34919
	mov	es, word ptr ds:[6644h]	;@3491F
	cmp	byte ptr es:[di+6], 0	;@34923
	je	@@66	;@34928
	mov	es, word ptr ds:[662Ch]	;@3492A
	or	byte ptr es:[si+6], 8	;@3492E
@@66:	mov	al, byte ptr [bp+6]	;@34933
	mov	ah, 0	;@34936
	or	ax, ax	;@34938
	jne	@@67	;@3493A
	push	si	;@3493C
	db	9Ah, 48h, 0, 0D0h, 1	; lcall 0x1d0, 0x48	;@3493D
@@67:	mov	es, word ptr ds:[6644h]	;@34942
	mov	ax, word ptr es:[di+2]	;@34946
	jmp	short @@69	;@3494A
@@68:	mov	bx, word ptr [bp-2]	;@3494C
	mov	es, word ptr ds:[65B6h]	;@3494F
	mov	ax, word ptr es:[bx+7]	;@34953
@@69:	mov	word ptr [bp-2], ax	;@34957
	mov	es, word ptr ds:[65B6h]	;@3495A
	mov	bx, word ptr [bp-2]	;@3495E
	mov	bx, word ptr es:[bx]	;@34961
	mov	al, byte ptr [bx+9EAh]	;@34964
	mov	ah, 0	;@34968
	test	ax, 14h	;@3496A
	jne	@@68	;@3496D
	mov	bx, word ptr [bp-2]	;@3496F
	cmp	word ptr es:[bx], 15h	;@34972
	jne	@@72	;@34976
	test	byte ptr es:[bx+2], 20h	;@34978
	je	@@72	;@3497D
	mov	bx, word ptr es:[bx+5]	;@3497F
	mov	es, word ptr ds:[615Ah]	;@34983
	mov	si, word ptr es:[bx+2]	;@34987
	jmp	short @@71	;@3498B
@@70:	mov	bx, word ptr ds:[65B4h]	;@3498D
	mov	es, word ptr ds:[7A46h]	;@34991
	mov	ax, word ptr es:[bx+4]	;@34995
	mov	es, word ptr ds:[662Ch]	;@34999
	mov	word ptr es:[si], ax	;@3499D
	mov	es, word ptr ds:[7A46h]	;@349A0
	mov	word ptr es:[bx+4], si	;@349A4
	mov	es, word ptr ds:[662Ch]	;@349A8
	mov	si, word ptr es:[si+0Ah]	;@349AC
@@71:	or	si, si	;@349B0
	jne	@@70	;@349B2
@@72:	mov	es, word ptr ds:[6644h]	;@349B4
	mov	di, word ptr es:[di]	;@349B8
@@73:	or	di, di	;@349BB
	je	@@74	;@349BD
	jmp	@@60	;@349BF
@@74:	pop	di	;@349C2
	pop	si	;@349C3
	mov	sp, bp	;@349C4
	pop	bp	;@349C6
	retf	4	;@349C7
@@75:	push	bp	;@349CA
	mov	bp, sp	;@349CB
	push	si	;@349CD
	push	di	;@349CE
	mov	si, word ptr [bp+8]	;@349CF
	mov	es, word ptr ds:[65B6h]	;@349D2
	cmp	word ptr es:[si], 0Dh	;@349D6
	jne	@@76	;@349DA
	cmp	byte ptr es:[si+0Dh], 0Bh	;@349DC
	jne	@@76	;@349E1
	mov	si, word ptr ds:[6378h]	;@349E3
@@76:	mov	es, word ptr ds:[65B6h]	;@349E7
	push	word ptr es:[si+7]	;@349EB
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@349EF
	mov	di, ax	;@349F4
	cmp	di, 1	;@349F6
	je	@@77	;@349F9
	cmp	di, 2	;@349FB
	je	@@77	;@349FE
	cmp	di, 4	;@34A00
	jne	@@78	;@34A03
@@77:	mov	es, word ptr ds:[65B6h]	;@34A05
	mov	bx, word ptr es:[si+7]	;@34A09
	mov	al, byte ptr es:[bx+2]	;@34A0D
	mov	ah, 0	;@34A11
	test	ax, 4	;@34A13
	je	@@79	;@34A16
@@78:	mov	es, word ptr ds:[65B6h]	;@34A18
	push	word ptr es:[si+7]	;@34A1C
	mov	ax, 0Fh	;@34A20
	push	ax	;@34A23
	mov	al, 0	;@34A24
	push	ax	;@34A26
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@34A27
	mov	bx, word ptr ds:[660Eh]	;@34A2C
	mov	es, word ptr ds:[6644h]	;@34A30
	mov	word ptr es:[bx+2], ax	;@34A34
	push	word ptr ds:[660Eh]	;@34A38
	mov	al, byte ptr [bp+6]	;@34A3C
	push	ax	;@34A3F
	push	cs	;@34A40
	call	@@59	;@34A41
	mov	bx, word ptr ds:[65B4h]	;@34A44
	mov	es, word ptr ds:[7A46h]	;@34A48
	mov	bx, word ptr es:[bx+4]	;@34A4C
	mov	es, word ptr ds:[662Ch]	;@34A50
	or	byte ptr es:[bx+6], 4	;@34A54
@@79:	pop	di	;@34A59
	pop	si	;@34A5A
	pop	bp	;@34A5B
	retf	4	;@34A5C
@@80:	push	bp	;@34A5F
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
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@34A8C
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
	je	@@84	;@34AC5
	mov	bx, word ptr ds:[65DCh]	;@34AC7
	mov	es, word ptr ds:[7A46h]	;@34ACB
	mov	ax, word ptr es:[bx+10h]	;@34ACF
	mov	word ptr ds:[610Eh], ax	;@34AD3
	mov	ax, word ptr es:[bx+10h]	;@34AD6
	mov	word ptr ds:[6119h], ax	;@34ADA
	mov	ax, word ptr es:[bx+10h]	;@34ADD
	mov	word ptr ds:[611Dh], ax	;@34AE1
	mov	di, word ptr ds:[60DAh]	;@34AE4
	jmp	short @@83	;@34AE8
@@81:	mov	es, word ptr ds:[66ACh]	;@34AEA
	mov	ax, word ptr es:[di+2]	;@34AEE
	cmp	ax, word ptr ds:[60F8h]	;@34AF2
	jne	@@82	;@34AF6
	mov	ax, word ptr es:[di+4]	;@34AF8
	mov	word ptr ds:[60FCh], ax	;@34AFC
	jmp	short @@84	;@34AFF
@@82:	mov	es, word ptr ds:[66ACh]	;@34B01
	mov	di, word ptr es:[di]	;@34B05
@@83:	or	di, di	;@34B08
	jne	@@81	;@34B0A
@@84:	mov	byte ptr ds:[6101h], 1	;@34B0C
	mov	word ptr ds:[6102h], 1	;@34B11
	mov	ax, word ptr ds:[65D2h]	;@34B17
	mov	word ptr ds:[6134h], ax	;@34B1A
	mov	ax, word ptr ds:[64AAh]	;@34B1D
	mov	word ptr ds:[6136h], ax	;@34B20
	db	9Ah, 39h, 0, 0D0h, 1	; lcall 0x1d0, 0x39	;@34B23
	mov	al, 1	;@34B28
	push	ax	;@34B2A
	db	9Ah, 52h, 0, 28h, 3	; lcall 0x328, 0x52	;@34B2B
	mov	ax, word ptr ds:[65B4h]	;@34B30
	mov	word ptr ds:[60FEh], ax	;@34B33
	db	9Ah, 43h, 0, 0D0h, 1	; lcall 0x1d0, 0x43	;@34B36
	mov	bx, word ptr [bp+6]	;@34B3B
	mov	es, word ptr ds:[65B6h]	;@34B3E
	mov	si, word ptr es:[bx+7]	;@34B42
	mov	bx, word ptr es:[si]	;@34B46
	test	byte ptr [bx+9EAh], 40h	;@34B49
	jne	@@85	;@34B4E
	mov	bx, word ptr es:[si]	;@34B50
	test	byte ptr [bx+9EAh], 14h	;@34B53
	je	@@86	;@34B58
	mov	bx, word ptr es:[si+7]	;@34B5A
	cmp	word ptr es:[bx], 12h	;@34B5E
	jne	@@86	;@34B62
	cmp	word ptr es:[si], 0Dh	;@34B64
	jne	@@86	;@34B68
	cmp	byte ptr es:[si+0Dh], 0Bh	;@34B6A
	jne	@@86	;@34B6F
@@85:	push	word ptr [bp+6]	;@34B71
	mov	al, 0	;@34B74
	push	ax	;@34B76
	push	cs	;@34B77
	call	@@75	;@34B78
@@86:	mov	bx, word ptr [bp+6]	;@34B7B
	mov	es, word ptr ds:[65B6h]	;@34B7E
	push	word ptr es:[bx+9]	;@34B82
	mov	al, 0	;@34B86
	push	ax	;@34B88
	push	cs	;@34B89
	call	@@59	;@34B8A
	mov	bx, word ptr [bp+8]	;@34B8D
	mov	es, word ptr ds:[662Ch]	;@34B90
	mov	ax, word ptr es:[bx+2]	;@34B94
	cmp	ax, word ptr ds:[65D6h]	;@34B98
	jne	@@87	;@34B9C
	mov	al, byte ptr es:[bx+6]	;@34B9E
	mov	ah, 0	;@34BA2
	test	ax, 10h	;@34BA4
	jne	@@87	;@34BA7
	mov	al, byte ptr ds:[1796h]	;@34BA9
	cbw	;@34BAC
	or	ax, ax	;@34BAD
	jne	@@87	;@34BAF
	mov	bx, word ptr [bp+6]	;@34BB1
	mov	es, word ptr ds:[65B6h]	;@34BB4
	cmp	word ptr es:[bx+9], 0	;@34BB8
	je	@@87	;@34BBD
	mov	bx, word ptr ds:[60EAh]	;@34BBF
	mov	es, word ptr ds:[662Ch]	;@34BC3
	or	byte ptr es:[bx+6], 4	;@34BC7
	mov	bx, word ptr [bp+6]	;@34BCC
	mov	es, word ptr ds:[65B6h]	;@34BCF
	mov	bx, word ptr es:[bx+9]	;@34BD3
	mov	es, word ptr ds:[6644h]	;@34BD7
	mov	bx, word ptr es:[bx]	;@34BDB
	cmp	word ptr es:[bx], 0	;@34BDE
	je	@@87	;@34BE2
	mov	bx, word ptr ds:[60ECh]	;@34BE4
	mov	es, word ptr ds:[662Ch]	;@34BE8
	or	byte ptr es:[bx+6], 4	;@34BEC
@@87:	mov	byte ptr ds:[79FBh], 0	;@34BF1
	pop	di	;@34BF6
	pop	si	;@34BF7
	mov	sp, bp	;@34BF8
	pop	bp	;@34BFA
	retf	4	;@34BFB
@@88:	push	bp	;@34BFE
	mov	bp, sp	;@34BFF
	cmp	byte ptr ds:[64BCh], 0	;@34C01
	je	@@89	;@34C06
	mov	es, word ptr ds:[7A46h]	;@34C08
	mov	bx, word ptr ds:[65B4h]	;@34C0C
	mov	bx, word ptr es:[bx]	;@34C10
	push	word ptr es:[bx+10h]	;@34C13
	db	9Ah, 20h, 0, 0, 2	; lcall 0x200, 0x20	;@34C17
	cmp	byte ptr ds:[65CAh], 0	;@34C1C
	je	@@89	;@34C21
	mov	al, 1	;@34C23
	push	ax	;@34C25
	db	9Ah, 20h, 0, 28h, 2	; lcall 0x228, 0x20	;@34C26
@@89:	db	9Ah, 34h, 0, 0D0h, 1	; lcall 0x1d0, 0x34	;@34C2B
	db	9Ah, 20h, 0, 0D0h, 1	; lcall 0x1d0, 0x20	;@34C30
	mov	al, 0	;@34C35
	push	ax	;@34C37
	db	9Ah, 75h, 0, 28h, 3	; lcall 0x328, 0x75	;@34C38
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
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@34D34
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
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@34E3D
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
L34F7C:	push	bp	;@34F7C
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
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@34FDA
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
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@350C6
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
	db	9Ah, 20h, 0, 0, 5	; lcall 0x500, 0x20	;@350FB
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
@@7:	push	bp	;@351DF
	mov	bp, sp	;@351E0
	sub	sp, 6	;@351E2
	push	si	;@351E5
	xor	si, si	;@351E6
	jmp	short @@9	;@351E8
@@8:	mov	al, byte ptr [bp-2]	;@351EA
	push	ax	;@351ED
	push	word ptr ds:[6384h]	;@351EE
	push	cs	;@351F2
	call	STREAM_PUT_BYTE	;@351F3
	inc	si	;@351F6
@@9:	push	si	;@351F7
	db	9Ah, 2Ah, 0, 30h, 3	; lcall 0x330, 0x2a	;@351F8
	mov	word ptr [bp-2], ax	;@351FD
	cmp	ax, 0FFFFh	;@35200
	jne	@@8	;@35203
	push	word ptr ds:[6384h]	;@35205
	nop	;@35209
	push	cs	;@3520A
	call	@@18	;@3520B
	mov	word ptr [bp-4], ax	;@3520E
	mov	es, word ptr ds:[60EEh]	;@35211
	mov	bx, word ptr ds:[6384h]	;@35215
	mov	ax, word ptr es:[bx]	;@35219
	mov	word ptr [bp-6], ax	;@3521C
	push	word ptr ds:[6384h]	;@3521F
	push	word ptr ds:[68CCh]	;@35223
	nop	;@35227
	push	cs	;@35228
	call	@@14	;@35229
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
	call	@@14	;@35243
	mov	es, word ptr ds:[60EEh]	;@35246
	mov	bx, word ptr ds:[6384h]	;@3524A
	mov	ax, word ptr [bp-6]	;@3524E
	mov	word ptr es:[bx], ax	;@35251
	pop	si	;@35254
	mov	sp, bp	;@35255
	pop	bp	;@35257
	retf	;@35258
	push	bp	;@35259
	mov	bp, sp	;@3525A
	mov	ax, word ptr ds:[65A7h]	;@3525C
	dec	word ptr ds:[65A7h]	;@3525F
	or	ax, ax	;@35263
	jne	@@10	;@35265
	mov	ax, 0FFFFh	;@35267
	jmp	short @@11	;@3526A
@@10:	mov	bx, word ptr ds:[60C8h]	;@3526C
	dec	bx	;@35270
	shl	bx, 1	;@35271
	push	word ptr [bx+614Ch]	;@35273
	push	cs	;@35277
	call	STREAM_GET_BYTE	;@35278
	mov	ah, 0	;@3527B
@@11:	pop	bp	;@3527D
	retf	;@3527E
	push	bp	;@3527F
	mov	bp, sp	;@35280
	push	si	;@35282
	push	di	;@35283
	mov	di, word ptr [bp+6]	;@35284
	push	ds	;@35287
	mov	ax, 60EEh	;@35288
	push	ax	;@3528B
	mov	ax, 0Ch	;@3528C
	push	ax	;@3528F
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@35290
	mov	si, ax	;@35295
	mov	es, word ptr ds:[60EEh]	;@35297
	mov	word ptr es:[si], 0	;@3529B
	mov	word ptr es:[si+2], 0	;@352A0
	or	di, di	;@352A6
	jne	@@12	;@352A8
	push	ds	;@352AA
	mov	ax, 60EEh	;@352AB
	push	ax	;@352AE
	mov	ax, 200h	;@352AF
	push	ax	;@352B2
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@352B3
	mov	es, word ptr ds:[60EEh]	;@352B8
	mov	word ptr es:[si+0Ah], ax	;@352BC
	mov	bx, word ptr es:[si+0Ah]	;@352C0
	mov	word ptr es:[bx+1FEh], 0	;@352C4
	jmp	short @@13	;@352CB
@@12:	mov	es, word ptr ds:[60EEh]	;@352CD
	mov	ax, word ptr es:[di+0Ah]	;@352D1
	mov	word ptr es:[si+0Ah], ax	;@352D5
@@13:	mov	es, word ptr ds:[60EEh]	;@352D9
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
	push	bp	;@352FD
	mov	bp, sp	;@352FE
	push	word ptr ds:[60EEh]	;@35300
	push	word ptr [bp+8]	;@35304
	push	word ptr ds:[60EEh]	;@35307
	push	word ptr [bp+6]	;@3530B
	mov	cx, 0Ch	;@3530E
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@35311
	pop	bp	;@35316
	retf	4	;@35317
@@14:	push	bp	;@3531A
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
	jle	@@17	;@35359
	xor	di, di	;@3535B
	mov	ax, word ptr es:[si+0Ah]	;@3535D
	mov	word ptr es:[si+4], ax	;@35361
	jmp	short @@17	;@35365
@@15:	mov	es, word ptr ds:[60EEh]	;@35367
	mov	bx, word ptr es:[si+4]	;@3536B
	cmp	word ptr es:[bx+1FEh], 0	;@3536F
	jne	@@16	;@35375
	push	ds	;@35377
	mov	ax, 60EEh	;@35378
	push	ax	;@3537B
	mov	ax, 200h	;@3537C
	push	ax	;@3537F
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@35380
	mov	es, word ptr ds:[60EEh]	;@35385
	mov	bx, word ptr es:[si+4]	;@35389
	mov	word ptr es:[bx+1FEh], ax	;@3538D
	mov	bx, word ptr es:[si+4]	;@35392
	mov	bx, word ptr es:[bx+1FEh]	;@35396
	mov	word ptr es:[bx+1FEh], 0	;@3539B
@@16:	mov	es, word ptr ds:[60EEh]	;@353A2
	mov	bx, word ptr es:[si+4]	;@353A6
	mov	ax, word ptr es:[bx+1FEh]	;@353AA
	mov	word ptr es:[si+4], ax	;@353AF
	inc	di	;@353B3
@@17:	cmp	word ptr [bp-2], di	;@353B4
	jg	@@15	;@353B7
	pop	di	;@353B9
	pop	si	;@353BA
	mov	sp, bp	;@353BB
	pop	bp	;@353BD
	retf	4	;@353BE
@@18:	push	bp	;@353C1
	mov	bp, sp	;@353C2
	push	si	;@353C4
	mov	si, word ptr [bp+6]	;@353C5
	mov	es, word ptr ds:[60EEh]	;@353C8
	mov	ax, word ptr es:[si+8]	;@353CC
	pop	si	;@353D0
	pop	bp	;@353D1
	retf	2	;@353D2
@@19:	push	bp	;@353D5
	mov	bp, sp	;@353D6
	push	word ptr [bp+8]	;@353D8
	push	word ptr [bp+6]	;@353DB
	push	word ptr [bp+0Ah]	;@353DE
	push	cs	;@353E1
	call	STREAM_ENCODE_TOKEN	;@353E2
	pop	bp	;@353E5
	retf	6	;@353E6
@@20:	push	bp	;@353E9
	mov	bp, sp	;@353EA
	push	word ptr [bp+8]	;@353EC
	push	word ptr [bp+6]	;@353EF
	push	word ptr [bp+0Ah]	;@353F2
	push	cs	;@353F5
	call	STREAM_DECODE_TOKEN	;@353F6
	pop	bp	;@353F9
	retf	6	;@353FA
	push	bp	;@353FD
	mov	bp, sp	;@353FE
	push	si	;@35400
	mov	si, word ptr [bp+6]	;@35401
	mov	bx, si	;@35404
	shl	bx, 1	;@35406
	push	word ptr [bx+663Ah]	;@35408
	xor	ax, ax	;@3540C
	push	ax	;@3540E
	push	cs	;@3540F
	call	@@14	;@35410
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
	call	@@19	;@35431
	mov	bx, si	;@35434
	shl	bx, 1	;@35436
	push	word ptr [bx+663Ah]	;@35438
	push	ds	;@3543C
	mov	ax, 847Ch	;@3543D
	push	ax	;@35440
	push	cs	;@35441
	call	@@19	;@35442
	pop	si	;@35445
	pop	bp	;@35446
	retf	2	;@35447
	push	bp	;@3544A
	mov	bp, sp	;@3544B
	push	si	;@3544D
	mov	si, word ptr [bp+6]	;@3544E
	cmp	byte ptr ds:[637Ch], 0	;@35451
	je	@@21	;@35456
	push	cs	;@35458
	call	@@7	;@35459
@@21:	cmp	word ptr ds:[847Ch], 34h	;@3545C
	jne	@@22	;@35461
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@35463
	push	cs	;@35468
	call	@@7	;@35469
@@22:	push	word ptr ds:[6384h]	;@3546C
	push	cs	;@35470
	call	L34F7C	;@35471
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
	call	@@14	;@35497
	mov	bx, si	;@3549A
	shl	bx, 1	;@3549C
	push	word ptr [bx+663Ah]	;@3549E
	push	ds	;@354A2
	mov	ax, 659Eh	;@354A3
	push	ax	;@354A6
	push	cs	;@354A7
	call	@@20	;@354A8
	mov	ax, word ptr ds:[659Eh]	;@354AB
	mov	word ptr ds:[60DEh], ax	;@354AE
	mov	bx, si	;@354B1
	shl	bx, 1	;@354B3
	push	word ptr [bx+663Ah]	;@354B5
	push	ds	;@354B9
	mov	ax, 847Ch	;@354BA
	push	ax	;@354BD
	push	cs	;@354BE
	call	@@20	;@354BF
	pop	si	;@354C2
	pop	bp	;@354C3
	retf	2	;@354C4
	push	bp	;@354C7
	mov	bp, sp	;@354C8
	push	si	;@354CA
	xor	si, si	;@354CB
	jmp	short @@25	;@354CD
@@23:	mov	bx, si	;@354CF
	shl	bx, 1	;@354D1
	mov	ax, word ptr [bx+614Ch]	;@354D3
	mov	bx, word ptr [bp+6]	;@354D7
	shl	bx, 1	;@354DA
	cmp	ax, word ptr [bx+663Ah]	;@354DC
	jne	@@24	;@354E0
	mov	al, 0	;@354E2
	jmp	short @@26	;@354E4
@@24:	inc	si	;@354E6
@@25:	cmp	si, word ptr ds:[60C8h]	;@354E7
	jb	@@23	;@354EB
	mov	al, 1	;@354ED
@@26:	pop	si	;@354EF
	pop	bp	;@354F0
	retf	2	;@354F1
O084	ends

G354F4	segment byte public 'CODE'
	db	0D9h, 3, 0EDh, 2, 50h, 1, 47h, 0, 76h, 7, 93h, 6, 24h, 6, 0C6h	;@354F4
	db	5, 0A3h, 5, 0Bh, 5, 0Eh, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G354F4	ends

O085	segment para public 'CODE'
	assume	cs:O085
L35520:	push	bp	;@35520
	mov	bp, sp	;@35521
	push	si	;@35523
	push	di	;@35524
	mov	di, word ptr [bp+6]	;@35525
	push	di	;@35528
	xor	ax, ax	;@35529
	push	ax	;@3552B
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@3552C
	mov	di, ax	;@35531
	push	di	;@35533
	db	9Ah, 2Fh, 0, 20h, 3	; lcall 0x320, 0x2f	;@35534
	mov	si, ax	;@35539
	push	di	;@3553B
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@3553C
	cmp	word ptr ds:[60F8h], 0	;@35541
	jne	@@1	;@35546
	mov	es, word ptr ds:[664Ch]	;@35548
	mov	ax, word ptr ds:[6614h]	;@3554C
	mov	word ptr es:[si+0Ah], ax	;@3554F
	mov	word ptr ds:[6614h], si	;@35553
	jmp	short @@2	;@35557
@@1:	mov	es, word ptr ds:[664Ch]	;@35559
	mov	ax, word ptr ds:[6146h]	;@3555D
	mov	word ptr es:[si+0Ah], ax	;@35560
	mov	word ptr ds:[6146h], si	;@35564
@@2:	pop	di	;@35568
	pop	si	;@35569
	pop	bp	;@3556A
	retf	2	;@3556B
PAD_TO_POSITION:	inc	bp	;@3556E
	push	bp	;@3556F
	mov	bp, sp	;@35570
	les	bx, dword ptr [bp+4]	;@35572
	mov	ax, word ptr es:[bx+2]	;@35575
	mov	dx, word ptr es:[bx]	;@35579
	cmp	ax, word ptr [bp+0Ah]	;@3557C
	jg	@@2	;@3557F
	jl	@@1	;@35581
	cmp	dx, word ptr [bp+8]	;@35583
	jae	@@2	;@35586
@@1:	les	bx, dword ptr [bp+4]	;@35588
	mov	ax, word ptr [bp+8]	;@3558B
	sub	ax, word ptr es:[bx]	;@3558E
	push	ax	;@35591
	db	9Ah, 4Dh, 0, 0D0h, 1	; lcall 0x1d0, 0x4d	;@35592
	les	bx, dword ptr [bp+4]	;@35597
	mov	ax, word ptr [bp+0Ah]	;@3559A
	mov	dx, word ptr [bp+8]	;@3559D
	mov	word ptr es:[bx+2], ax	;@355A0
	mov	word ptr es:[bx], dx	;@355A4
@@2:	pop	bp	;@355A7
	dec	bp	;@355A8
	ret	8	;@355A9
	push	bp	;@355AC
	mov	bp, sp	;@355AD
	sub	sp, 0Ah	;@355AF
	push	si	;@355B2
	push	di	;@355B3
	mov	di, word ptr [bp+6]	;@355B4
	mov	al, byte ptr ds:[65CAh]	;@355B7
	mov	byte ptr [bp-9], al	;@355BA
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@355BD
	mov	ax, 8	;@355C2
	push	ax	;@355C5
	db	9Ah, 25h, 0, 0D0h, 2	; lcall 0x2d0, 0x25	;@355C6
	mov	word ptr [bp-8], ax	;@355CB
	mov	byte ptr ds:[65CAh], 0	;@355CE
	push	word ptr [bp-8]	;@355D3
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@355D6
	push	ax	;@355DB
	push	di	;@355DC
	xor	ax, ax	;@355DD
	push	ax	;@355DF
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@355E0
	push	ax	;@355E5
	mov	al, 0	;@355E6
	push	ax	;@355E8
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@355E9
	mov	si, ax	;@355EE
	mov	es, word ptr ds:[83A2h]	;@355F0
	mov	ax, word ptr es:[si+8]	;@355F4
	mov	word ptr [bp-2], ax	;@355F8
	push	di	;@355FB
	push	word ptr [bp-2]	;@355FC
	mov	al, 0	;@355FF
	push	ax	;@35601
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@35602
	mov	ah, 0	;@35607
	or	ax, ax	;@35609
	je	@@3	;@3560B
	jmp	@@12	;@3560D
@@3:	push	si	;@35610
	db	9Ah, 39h, 0, 0F8h, 1	; lcall 0x1f8, 0x39	;@35611
	or	al, al	;@35616
	jne	@@4	;@35618
	push	si	;@3561A
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@3561B
	or	al, al	;@35620
	je	@@4	;@35622
	mov	es, word ptr ds:[65B6h]	;@35624
	push	word ptr es:[di+7]	;@35628
	push	word ptr [bp-2]	;@3562C
	mov	ax, 1	;@3562F
	push	ax	;@35632
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@35633
	or	al, al	;@35638
	je	@@4	;@3563A
	jmp	@@11	;@3563C
@@4:	push	si	;@3563F
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@35640
	or	al, al	;@35645
	je	@@5	;@35647
	mov	es, word ptr ds:[65B6h]	;@35649
	mov	bx, word ptr es:[di+7]	;@3564D
	mov	al, byte ptr es:[bx+2]	;@35651
	mov	ah, 0	;@35655
	test	ax, 1	;@35657
	jne	@@5	;@3565A
	mov	ax, 152h	;@3565C
	push	ax	;@3565F
	push	word ptr [bp+8]	;@35660
	db	9Ah, 4Dh, 0, 88h, 2	; lcall 0x288, 0x4d	;@35663
	push	dx	;@35668
	push	ax	;@35669
	xor	ax, ax	;@3566A
	xor	dx, dx	;@3566C
	push	ax	;@3566E
	push	dx	;@3566F
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@35670
@@5:	mov	es, word ptr ds:[65B6h]	;@35675
	push	word ptr es:[di+7]	;@35679
	mov	al, 1	;@3567D
	push	ax	;@3567F
	db	9Ah, 34h, 0, 0D8h, 2	; lcall 0x2d8, 0x34	;@35680
	mov	word ptr [bp-4], ax	;@35685
	mov	bx, word ptr [bp-4]	;@35688
	mov	es, word ptr ds:[662Ch]	;@3568B
	mov	bx, word ptr es:[bx+2]	;@3568F
	mov	es, word ptr ds:[7A4Eh]	;@35693
	mov	ax, word ptr es:[bx]	;@35697
	mov	es, word ptr ds:[662Ch]	;@3569A
	mov	bx, word ptr [bp-4]	;@3569E
	mov	word ptr es:[bx], ax	;@356A1
	mov	bx, word ptr es:[bx+2]	;@356A4
	mov	es, word ptr ds:[7A4Eh]	;@356A8
	mov	ax, word ptr [bp-4]	;@356AC
	mov	word ptr es:[bx], ax	;@356AF
	mov	es, word ptr ds:[65B6h]	;@356B2
	mov	bx, word ptr es:[di+7]	;@356B6
	mov	bx, word ptr es:[bx]	;@356BA
	test	byte ptr [bx+9EAh], 40h	;@356BD
	je	@@6	;@356C2
	mov	bx, word ptr es:[di+7]	;@356C4
	mov	bx, word ptr es:[bx+5]	;@356C8
	mov	es, word ptr ds:[615Ah]	;@356CC
	test	word ptr es:[bx+18h], 80h	;@356D0
	je	@@6	;@356D6
	mov	ax, 11Ah	;@356D8
	push	ax	;@356DB
	mov	es, word ptr ds:[65B6h]	;@356DC
	push	word ptr es:[di+7]	;@356E0
	db	9Ah, 48h, 0, 0C8h, 2	; lcall 0x2c8, 0x48	;@356E4
	push	dx	;@356E9
	push	ax	;@356EA
	xor	ax, ax	;@356EB
	xor	dx, dx	;@356ED
	push	ax	;@356EF
	push	dx	;@356F0
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@356F1
@@6:	mov	ax, 5	;@356F6
	push	ax	;@356F9
	push	word ptr [bp-4]	;@356FA
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@356FD
	push	ax	;@35702
	push	si	;@35703
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@35704
	mov	si, ax	;@35709
	push	si	;@3570B
	xor	ax, ax	;@3570C
	push	ax	;@3570E
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@3570F
	push	ax	;@35714
	mov	al, 0	;@35715
	push	ax	;@35717
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@35718
	mov	si, ax	;@3571D
	cmp	byte ptr [bp-9], 0	;@3571F
	je	@@7	;@35723
	cmp	word ptr ds:[8860h], 0	;@35725
	jne	@@7	;@3572A
	mov	ax, 1	;@3572C
	jmp	short @@8	;@3572F
@@7:	xor	ax, ax	;@35731
@@8:	mov	byte ptr ds:[65CAh], al	;@35733
	push	word ptr [bp-4]	;@35736
	db	9Ah, 89h, 0, 0D0h, 1	; lcall 0x1d0, 0x89	;@35739
	mov	word ptr [bp-6], ax	;@3573E
	mov	es, word ptr ds:[83A2h]	;@35741
	cmp	word ptr es:[si], 12h	;@35745
	jne	@@9	;@35749
	push	word ptr es:[si+0Ch]	;@3574B
	db	9Ah, 20h, 0, 0E0h, 2	; lcall 0x2e0, 0x20	;@3574F
	or	al, al	;@35754
	je	@@9	;@35756
	mov	es, word ptr ds:[83A2h]	;@35758
	push	word ptr es:[si+0Ch]	;@3575C
	db	9Ah, 6Bh, 0, 0D0h, 1	; lcall 0x1d0, 0x6b	;@35760
	jmp	short @@10	;@35765
@@9:	mov	es, word ptr ds:[83A2h]	;@35767
	push	word ptr es:[si+8]	;@3576B
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3576F
	push	ax	;@35774
	db	9Ah, 4Dh, 0, 0D0h, 1	; lcall 0x1d0, 0x4d	;@35775
	mov	ax, 5	;@3577A
	push	ax	;@3577D
	push	word ptr [bp-4]	;@3577E
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@35781
	push	ax	;@35786
	push	word ptr [bp-8]	;@35787
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@3578A
	mov	word ptr [bp-8], ax	;@3578F
	push	word ptr [bp-8]	;@35792
	push	cs	;@35795
	call	L35520	;@35796
	push	si	;@35799
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@3579A
@@10:	push	word ptr [bp-6]	;@3579F
	db	9Ah, 25h, 0, 0D0h, 1	; lcall 0x1d0, 0x25	;@357A2
	push	word ptr [bp-4]	;@357A7
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@357AA
	mov	word ptr [bp-8], ax	;@357AF
@@11:	mov	ax, 1Dh	;@357B2
	push	ax	;@357B5
	push	word ptr [bp-8]	;@357B6
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@357B9
	mov	word ptr [bp-8], ax	;@357BE
	mov	byte ptr ds:[65CAh], 0	;@357C1
	push	word ptr [bp-8]	;@357C6
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@357C9
	push	ax	;@357CE
	xor	ax, ax	;@357CF
	push	ax	;@357D1
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@357D2
	push	ax	;@357D7
	mov	al, 0	;@357D8
	push	ax	;@357DA
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@357DB
	mov	si, ax	;@357E0
@@12:	cmp	byte ptr [bp-9], 0	;@357E2
	je	@@13	;@357E6
	cmp	word ptr ds:[8860h], 0	;@357E8
	jne	@@13	;@357ED
	mov	ax, 1	;@357EF
	jmp	short @@14	;@357F2
@@13:	xor	ax, ax	;@357F4
@@14:	mov	byte ptr ds:[65CAh], al	;@357F6
	push	word ptr [bp+8]	;@357F9
	db	9Ah, 89h, 0, 0D0h, 1	; lcall 0x1d0, 0x89	;@357FC
	mov	word ptr [bp-6], ax	;@35801
	mov	es, word ptr ds:[65B6h]	;@35804
	mov	bx, word ptr es:[di+7]	;@35808
	cmp	word ptr es:[bx], 11h	;@3580C
	jne	@@16	;@35810
	mov	bx, word ptr [bp-2]	;@35812
	cmp	word ptr es:[bx], 11h	;@35815
	jne	@@16	;@35819
	mov	bx, word ptr es:[di+7]	;@3581B
	mov	ax, word ptr es:[bx+9]	;@3581F
	or	ax, word ptr es:[bx+0Bh]	;@35823
	je	@@16	;@35827
	mov	bx, word ptr es:[di+7]	;@35829
	mov	ax, word ptr es:[bx+0Bh]	;@3582D
	mov	dx, word ptr es:[bx+9]	;@35831
	mov	bx, word ptr [bp-2]	;@35835
	cmp	ax, word ptr es:[bx+0Bh]	;@35838
	jne	@@15	;@3583C
	cmp	dx, word ptr es:[bx+9]	;@3583E
	je	@@16	;@35842
@@15:	mov	ax, 88h	;@35844
	push	ax	;@35847
	push	di	;@35848
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@35849
	push	dx	;@3584E
	push	ax	;@3584F
	push	word ptr [bp-2]	;@35850
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@35853
	push	dx	;@35858
	push	ax	;@35859
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@3585A
@@16:	push	si	;@3585F
	db	9Ah, 20h, 0, 0E0h, 2	; lcall 0x2e0, 0x20	;@35860
	mov	ah, 0	;@35865
	or	ax, ax	;@35867
	jne	@@17	;@35869
	mov	ax, 5	;@3586B
	push	ax	;@3586E
	push	word ptr [bp+8]	;@3586F
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@35872
	push	ax	;@35877
	push	word ptr [bp-8]	;@35878
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@3587B
	mov	word ptr [bp-8], ax	;@35880
	push	di	;@35883
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@35884
	push	ax	;@35889
	db	9Ah, 4Dh, 0, 0D0h, 1	; lcall 0x1d0, 0x4d	;@3588A
	push	word ptr [bp-8]	;@3588F
	push	cs	;@35892
	call	L35520	;@35893
	push	si	;@35896
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@35897
	jmp	short @@18	;@3589C
@@17:	mov	es, word ptr ds:[65B6h]	;@3589E
	push	word ptr es:[di+7]	;@358A2
	push	word ptr es:[di]	;@358A6
	mov	al, 0	;@358A9
	push	ax	;@358AB
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@358AC
	push	ax	;@358B1
	push	si	;@358B2
	xor	ax, ax	;@358B3
	push	ax	;@358B5
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@358B6
	push	ax	;@358BB
	db	9Ah, 6Bh, 0, 0D0h, 1	; lcall 0x1d0, 0x6b	;@358BC
@@18:	push	word ptr [bp-6]	;@358C1
	db	9Ah, 25h, 0, 0D0h, 1	; lcall 0x1d0, 0x25	;@358C4
	pop	di	;@358C9
	pop	si	;@358CA
	mov	sp, bp	;@358CB
	pop	bp	;@358CD
	retf	4	;@358CE
@@19:	push	bp	;@358D1
	mov	bp, sp	;@358D2
	sub	sp, 8	;@358D4
	push	si	;@358D7
	push	di	;@358D8
	mov	di, word ptr [bp+6]	;@358D9
	mov	ax, word ptr ds:[65A1h]	;@358DC
	mov	word ptr [bp-8], ax	;@358DF
	mov	ax, word ptr ds:[65A3h]	;@358E2
	mov	word ptr [bp-6], ax	;@358E5
	mov	ax, word ptr ds:[65A5h]	;@358E8
	mov	word ptr [bp-4], ax	;@358EB
	cmp	word ptr ds:[60DEh], 0Bh	;@358EE
	jne	@@20	;@358F3
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@358F5
	mov	ax, 5	;@358FA
	push	ax	;@358FD
	push	word ptr [bp+8]	;@358FE
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@35901
	push	ax	;@35906
	mov	ax, 8	;@35907
	push	ax	;@3590A
	db	9Ah, 25h, 0, 0D0h, 2	; lcall 0x2d0, 0x25	;@3590B
	push	ax	;@35910
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@35911
	jmp	short @@25	;@35916
@@20:	cmp	word ptr ds:[60DEh], 1	;@35918
	jne	@@21	;@3591D
	xor	ax, ax	;@3591F
	push	ax	;@35921
	db	9Ah, 2Ah, 0, 0D0h, 2	; lcall 0x2d0, 0x2a	;@35922
	jmp	short @@22	;@35927
@@21:	xor	ax, ax	;@35929
@@22:	mov	word ptr [bp-2], ax	;@3592B
	mov	es, word ptr ds:[65B6h]	;@3592E
	cmp	word ptr es:[di], 11h	;@35932
	jne	@@24	;@35936
	cmp	word ptr [bp-2], 0	;@35938
	je	@@23	;@3593C
	mov	ax, 0A3h	;@3593E
	push	ax	;@35941
	xor	ax, ax	;@35942
	push	ax	;@35944
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@35945
	jmp	short @@25	;@3594A
@@23:	push	word ptr [bp+8]	;@3594C
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@3594F
	push	ax	;@35954
	push	di	;@35955
	db	9Ah, 20h, 0, 38h, 5	; lcall 0x538, 0x20	;@35956
	mov	si, ax	;@3595B
	jmp	short @@26	;@3595D
@@24:	push	word ptr [bp+8]	;@3595F
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@35962
	push	ax	;@35967
	push	di	;@35968
	push	word ptr [bp-2]	;@35969
	mov	al, 0	;@3596C
	push	ax	;@3596E
	push	ax	;@3596F
	db	9Ah, 0C0h, 0, 38h, 2	; lcall 0x238, 0xc0	;@35970
@@25:	mov	si, ax	;@35975
@@26:	mov	ax, si	;@35977
	add	ax, 14h	;@35979
	push	word ptr ds:[83A2h]	;@3597C
	push	ax	;@35980
	lea	ax, [bp-8]	;@35981
	push	ss	;@35984
	push	ax	;@35985
	mov	cx, 6	;@35986
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@35989
	mov	ax, si	;@3598E
	pop	di	;@35990
	pop	si	;@35991
	mov	sp, bp	;@35992
	pop	bp	;@35994
	retf	4	;@35995
	push	bp	;@35998
	mov	bp, sp	;@35999
	sub	sp, 0Ah	;@3599B
	push	si	;@3599E
	push	di	;@3599F
	mov	si, word ptr [bp+8]	;@359A0
	mov	di, word ptr [bp+6]	;@359A3
	mov	al, byte ptr ds:[65CAh]	;@359A6
	mov	byte ptr [bp-9], al	;@359A9
	cmp	word ptr ds:[60DEh], 0Bh	;@359AC
	jne	@@27	;@359B1
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@359B3
	cmp	word ptr ds:[847Ch], 5	;@359B8
	jne	@@27	;@359BD
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@359BF
	push	si	;@359C4
	push	di	;@359C5
	db	9Ah, 34h, 0, 0E0h, 2	; lcall 0x2e0, 0x34	;@359C6
	jmp	short @@30	;@359CB
@@27:	push	si	;@359CD
	push	di	;@359CE
	push	cs	;@359CF
	call	@@19	;@359D0
	mov	word ptr [bp-8], ax	;@359D3
	mov	byte ptr ds:[65CAh], 0	;@359D6
	push	word ptr [bp-8]	;@359DB
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@359DE
	push	ax	;@359E3
	push	word ptr ds:[64BAh]	;@359E4
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@359E8
	cmp	byte ptr [bp-9], 0	;@359ED
	je	@@28	;@359F1
	cmp	word ptr ds:[8860h], 0	;@359F3
	jne	@@28	;@359F8
	mov	ax, 1	;@359FA
	jmp	short @@29	;@359FD
@@28:	xor	ax, ax	;@359FF
@@29:	mov	byte ptr ds:[65CAh], al	;@35A01
	push	word ptr [bp-8]	;@35A04
	push	cs	;@35A07
	call	L35520	;@35A08
	mov	es, word ptr ds:[662Ch]	;@35A0B
	mov	al, byte ptr es:[si+7]	;@35A0F
	mov	ah, 0	;@35A13
	sar	ax, 1	;@35A15
	sar	ax, 1	;@35A17
	sar	ax, 1	;@35A19
	cmp	ax, 5	;@35A1B
	je	@@30	;@35A1E
	push	si	;@35A20
	db	9Ah, 89h, 0, 0D0h, 1	; lcall 0x1d0, 0x89	;@35A21
	mov	word ptr [bp-6], ax	;@35A26
	mov	word ptr [bp-2], 0	;@35A29
	mov	word ptr [bp-4], 0	;@35A2E
	push	di	;@35A33
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@35A34
	push	dx	;@35A39
	push	ax	;@35A3A
	push	ss	;@35A3B
	lea	ax, [bp-4]	;@35A3C
	push	ax	;@35A3F
	call	PAD_TO_POSITION	;@35A40
	push	word ptr [bp-6]	;@35A43
	db	9Ah, 25h, 0, 0D0h, 1	; lcall 0x1d0, 0x25	;@35A46
@@30:	cmp	word ptr ds:[60F8h], 0	;@35A4B
	jne	@@31	;@35A50
	push	si	;@35A52
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@35A53
	push	ax	;@35A58
	push	di	;@35A59
	push	word ptr ds:[65E6h]	;@35A5A
	db	9Ah, 84h, 0, 38h, 2	; lcall 0x238, 0x84	;@35A5E
	mov	word ptr ds:[65E6h], ax	;@35A63
@@31:	pop	di	;@35A66
	pop	si	;@35A67
	mov	sp, bp	;@35A68
	pop	bp	;@35A6A
	retf	4	;@35A6B
@@32:	push	bp	;@35A6E
	mov	bp, sp	;@35A6F
	sub	sp, 6	;@35A71
	push	si	;@35A74
	push	di	;@35A75
	mov	si, word ptr [bp+0Ah]	;@35A76
	mov	di, word ptr [bp+8]	;@35A79
	mov	word ptr [bp-2], 0	;@35A7C
	mov	word ptr [bp-4], 0	;@35A81
	mov	word ptr [bp-6], 0	;@35A86
	mov	es, word ptr ds:[662Ch]	;@35A8B
	mov	word ptr es:[si+8], 0	;@35A8F
	or	byte ptr es:[si+6], 3	;@35A95
	mov	word ptr es:[si+4], di	;@35A9A
	cmp	word ptr ds:[60F8h], 0	;@35A9E
	jne	@@33	;@35AA3
	mov	al, byte ptr es:[si+7]	;@35AA5
	and	al, 7	;@35AA9
	or	al, 18h	;@35AAB
	mov	byte ptr es:[si+7], al	;@35AAD
	push	si	;@35AB1
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@35AB2
	push	si	;@35AB7
	db	9Ah, 89h, 0, 0D0h, 1	; lcall 0x1d0, 0x89	;@35AB8
	mov	word ptr [bp-6], ax	;@35ABD
	jmp	short @@34	;@35AC0
@@33:	mov	es, word ptr ds:[662Ch]	;@35AC2
	mov	al, byte ptr es:[si+7]	;@35AC6
	and	al, 7	;@35ACA
	or	al, 28h	;@35ACC
	mov	byte ptr es:[si+7], al	;@35ACE
	push	si	;@35AD2
	db	9Ah, 48h, 0, 0D0h, 1	; lcall 0x1d0, 0x48	;@35AD3
@@34:	push	si	;@35AD8
	push	di	;@35AD9
	push	ss	;@35ADA
	lea	ax, [bp-4]	;@35ADB
	push	ax	;@35ADE
	push	word ptr [bp+6]	;@35ADF
	db	9Ah, 2Ah, 0, 0E0h, 2	; lcall 0x2e0, 0x2a	;@35AE2
	cmp	word ptr ds:[60F8h], 0	;@35AE7
	jne	@@35	;@35AEC
	push	word ptr [bp-6]	;@35AEE
	db	9Ah, 25h, 0, 0D0h, 1	; lcall 0x1d0, 0x25	;@35AF1
@@35:	pop	di	;@35AF6
	pop	si	;@35AF7
	mov	sp, bp	;@35AF8
	pop	bp	;@35AFA
	retf	6	;@35AFB
	push	bp	;@35AFE
	mov	bp, sp	;@35AFF
	push	si	;@35B01
	push	di	;@35B02
	mov	di, word ptr [bp+8]	;@35B03
	mov	ax, 8	;@35B06
	push	ax	;@35B09
	db	9Ah, 25h, 0, 0D0h, 2	; lcall 0x2d0, 0x25	;@35B0A
	push	ax	;@35B0F
	push	word ptr [bp+6]	;@35B10
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@35B13
	mov	si, ax	;@35B18
	push	si	;@35B1A
	db	9Ah, 4Dh, 0, 0D8h, 2	; lcall 0x2d8, 0x4d	;@35B1B
	mov	ah, 0	;@35B20
	or	ax, ax	;@35B22
	jne	@@36	;@35B24
	push	di	;@35B26
	push	word ptr [bp+6]	;@35B27
	push	si	;@35B2A
	push	cs	;@35B2B
	call	@@32	;@35B2C
	jmp	@@43	;@35B2F
@@36:	push	word ptr [bp+6]	;@35B32
	push	si	;@35B35
	db	9Ah, 0D4h, 0, 0D8h, 2	; lcall 0x2d8, 0xd4	;@35B36
	mov	si, ax	;@35B3B
	push	word ptr [bp+6]	;@35B3D
	mov	es, word ptr ds:[83A2h]	;@35B40
	push	word ptr es:[si+8]	;@35B44
	mov	al, byte ptr ds:[60E8h]	;@35B48
	push	ax	;@35B4B
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@35B4C
	or	al, al	;@35B51
	je	@@37	;@35B53
	push	word ptr [bp+6]	;@35B55
	push	si	;@35B58
	xor	ax, ax	;@35B59
	push	ax	;@35B5B
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@35B5C
	push	ax	;@35B61
	mov	al, 0	;@35B62
	push	ax	;@35B64
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@35B65
	jmp	short @@38	;@35B6A
@@37:	mov	ax, 88h	;@35B6C
	push	ax	;@35B6F
	mov	es, word ptr ds:[83A2h]	;@35B70
	push	word ptr es:[si+8]	;@35B74
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@35B78
	push	dx	;@35B7D
	push	ax	;@35B7E
	push	word ptr [bp+6]	;@35B7F
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@35B82
	push	dx	;@35B87
	push	ax	;@35B88
	push	si	;@35B89
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@35B8A
@@38:	mov	si, ax	;@35B8F
	mov	es, word ptr ds:[83A2h]	;@35B91
	cmp	word ptr es:[si], 2	;@35B95
	jne	@@40	;@35B99
	mov	ax, word ptr es:[si+0Ch]	;@35B9B
	mov	dx, word ptr es:[si+0Ah]	;@35B9F
	mov	es, word ptr ds:[662Ch]	;@35BA3
	mov	word ptr es:[di+0Ah], ax	;@35BA7
	mov	word ptr es:[di+8], dx	;@35BAB
@@39:	mov	es, word ptr ds:[662Ch]	;@35BAF
	mov	ax, word ptr [bp+6]	;@35BB3
	mov	word ptr es:[di+4], ax	;@35BB6
	jmp	short @@42	;@35BBA
@@40:	mov	es, word ptr ds:[83A2h]	;@35BBC
	cmp	word ptr es:[si], 3	;@35BC0
	jne	@@41	;@35BC4
	push	word ptr ds:[662Ch]	;@35BC6
	mov	ax, di	;@35BCA
	add	ax, 8	;@35BCC
	push	ax	;@35BCF
	push	word ptr ds:[83A2h]	;@35BD0
	mov	ax, si	;@35BD4
	add	ax, 0Ah	;@35BD6
	push	ax	;@35BD9
	mov	ax, 0Ah	;@35BDA
	push	ax	;@35BDD
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@35BDE
	jmp	@@39	;@35BE3
@@41:	mov	ax, 38h	;@35BE5
	push	ax	;@35BE8
	push	si	;@35BE9
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@35BEA
	mov	si, ax	;@35BEF
	mov	es, word ptr ds:[662Ch]	;@35BF1
	mov	word ptr es:[di+4], 0	;@35BF5
	mov	word ptr es:[di+0Ah], 0	;@35BFB
	mov	word ptr es:[di+8], 0	;@35C01
@@42:	push	si	;@35C07
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@35C08
@@43:	pop	di	;@35C0D
	pop	si	;@35C0E
	pop	bp	;@35C0F
	retf	4	;@35C10
	push	bp	;@35C13
	mov	bp, sp	;@35C14
	sub	sp, 8	;@35C16
	push	si	;@35C19
	push	di	;@35C1A
	mov	di, word ptr [bp+10h]	;@35C1B
	mov	si, word ptr [bp+0Eh]	;@35C1E
	cmp	byte ptr [bp+8], 0	;@35C21
	je	@@45	;@35C25
	mov	ax, 0Ch	;@35C27
	push	ax	;@35C2A
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@35C2B
	jmp	@@49	;@35C30
@@44:	mov	es, word ptr ds:[65B6h]	;@35C33
	mov	cx, word ptr es:[si+0Bh]	;@35C37
	mov	bx, word ptr es:[si+9]	;@35C3B
	mov	dx, word ptr [bp+14h]	;@35C3F
	mov	ax, word ptr [bp+12h]	;@35C42
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@35C45
	mov	word ptr [bp+14h], dx	;@35C4A
	mov	word ptr [bp+12h], ax	;@35C4D
	mov	es, word ptr ds:[65B6h]	;@35C50
	mov	si, word ptr es:[si+7]	;@35C54
@@45:	mov	es, word ptr ds:[65B6h]	;@35C58
	cmp	word ptr es:[si], 11h	;@35C5C
	je	@@44	;@35C60
	push	si	;@35C62
	mov	al, 1	;@35C63
	push	ax	;@35C65
	db	9Ah, 9Dh, 0, 38h, 2	; lcall 0x238, 0x9d	;@35C66
	mov	word ptr [bp-2], ax	;@35C6B
	cmp	word ptr [bp-2], 0	;@35C6E
	jne	@@46	;@35C72
	mov	ax, 0E1h	;@35C74
	push	ax	;@35C77
	mov	ax, 5	;@35C78
	push	ax	;@35C7B
	xor	ax, ax	;@35C7C
	push	ax	;@35C7E
	push	si	;@35C7F
	db	9Ah, 20h, 0, 0C8h, 2	; lcall 0x2c8, 0x20	;@35C80
	push	dx	;@35C85
	push	ax	;@35C86
	xor	ax, ax	;@35C87
	xor	dx, dx	;@35C89
	push	ax	;@35C8B
	push	dx	;@35C8C
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@35C8D
	jmp	@@49	;@35C92
@@46:	push	di	;@35C95
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@35C96
	mov	word ptr [bp-4], ax	;@35C9B
	mov	bx, word ptr [bp-4]	;@35C9E
	mov	es, word ptr ds:[83A2h]	;@35CA1
	push	bx	;@35CA5
	push	es	;@35CA6
	les	bx, dword ptr [bp+0Ah]	;@35CA7
	mov	ax, word ptr es:[bx]	;@35CAA
	pop	es	;@35CAD
	pop	bx	;@35CAE
	add	word ptr es:[bx+0Ch], ax	;@35CAF
	mov	es, word ptr ds:[65B6h]	;@35CB3
	mov	bx, word ptr es:[si+5]	;@35CB7
	mov	es, word ptr ds:[615Ah]	;@35CBB
	test	word ptr es:[bx+18h], 4	;@35CBF
	je	@@47	;@35CC5
	mov	ax, word ptr ds:[6158h]	;@35CC7
	jmp	short @@48	;@35CCA
@@47:	mov	ax, word ptr ds:[60E0h]	;@35CCC
@@48:	mov	word ptr [bp-8], ax	;@35CCF
	push	word ptr [bp-8]	;@35CD2
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@35CD5
	push	ax	;@35CDA
	push	word ptr ds:[64B4h]	;@35CDB
	mov	ax, 1Dh	;@35CDF
	push	ax	;@35CE2
	push	word ptr [bp-4]	;@35CE3
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@35CE6
	push	ax	;@35CEB
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@35CEC
	push	ax	;@35CF1
	push	word ptr ds:[66B4h]	;@35CF2
	push	si	;@35CF6
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@35CF7
	push	dx	;@35CFC
	push	ax	;@35CFD
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@35CFE
	push	ax	;@35D03
	push	word ptr ds:[60E4h]	;@35D04
	push	word ptr [bp+14h]	;@35D08
	push	word ptr [bp+12h]	;@35D0B
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@35D0E
	push	ax	;@35D13
	push	word ptr ds:[60E4h]	;@35D14
	push	si	;@35D18
	push	word ptr [bp-2]	;@35D19
	db	9Ah, 4Dh, 0, 38h, 2	; lcall 0x238, 0x4d	;@35D1C
	cwd	;@35D21
	push	dx	;@35D22
	push	ax	;@35D23
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@35D24
	push	ax	;@35D29
	mov	ax, 1Dh	;@35D2A
	push	ax	;@35D2D
	push	word ptr [bp-2]	;@35D2E
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@35D31
	push	ax	;@35D36
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@35D37
	push	ax	;@35D3C
	db	9Ah, 8Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x8e	;@35D3D
	mov	word ptr [bp-6], ax	;@35D42
	push	word ptr [bp-6]	;@35D45
	push	cs	;@35D48
	call	L35520	;@35D49
	mov	es, word ptr ds:[662Ch]	;@35D4C
	mov	al, byte ptr es:[di+7]	;@35D50
	mov	ah, 0	;@35D54
	sar	ax, 1	;@35D56
	sar	ax, 1	;@35D58
	sar	ax, 1	;@35D5A
	cmp	ax, 5	;@35D5C
	je	@@49	;@35D5F
	push	si	;@35D61
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@35D62
	push	ax	;@35D67
	push	dx	;@35D68
	mov	dx, word ptr [bp+14h]	;@35D69
	mov	ax, word ptr [bp+12h]	;@35D6C
	pop	cx	;@35D6F
	pop	bx	;@35D70
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@35D71
	les	bx, dword ptr [bp+0Ah]	;@35D76
	mov	cx, word ptr es:[bx+2]	;@35D79
	mov	bx, word ptr es:[bx]	;@35D7D
	add	bx, ax	;@35D80
	adc	cx, dx	;@35D82
	push	cx	;@35D84
	push	bx	;@35D85
	push	word ptr [bp+0Ch]	;@35D86
	push	word ptr [bp+0Ah]	;@35D89
	call	PAD_TO_POSITION	;@35D8C
@@49:	pop	di	;@35D8F
	pop	si	;@35D90
	mov	sp, bp	;@35D91
	pop	bp	;@35D93
	retf	10h	;@35D94
O085	ends

G35D97	segment byte public 'CODE'
	db	0F4h, 3, 0EEh, 3, 0E4h, 3, 0D8h, 3, 0A7h, 3, 9Fh, 3, 99h, 3, 8Fh	;@35D97
	db	3, 7Ah, 3, 6Dh, 3, 67h, 3, 5Eh, 3, 55h, 3, 43h, 3, 3Dh, 3, 36h
	db	3, 2Ch, 3, 0DFh, 2, 0BEh, 2, 0B5h, 2, 0ACh, 2, 9Ch, 2, 8Dh, 2
	db	85h, 2, 7Dh, 2, 6Dh, 2, 64h, 2, 58h, 2, 52h, 2, 43h, 2, 32h, 2
	db	1Ch, 2, 0FBh, 1, 0F2h, 1, 0E7h, 1, 0E0h, 1, 0D4h, 1, 0C7h, 1, 63h
	db	1, 53h, 1, 46h, 1, 23h, 1, 16h, 1, 0FEh, 0, 0F4h, 0, 0E5h, 0, 0CCh
	db	0, 0C3h, 0, 0B9h, 0, 0A9h, 0, 0A0h, 0, 75h, 0, 1Fh, 0, 17h, 0
	db	0Fh, 0, 0F1h, 7, 0E1h, 7, 0DAh, 7, 0CFh, 7, 0C9h, 7, 0B8h, 7, 79h
	db	7, 70h, 7, 63h, 7, 49h, 7, 28h, 7, 0Eh, 7, 0EBh, 6, 0CDh, 6, 0C1h
	db	6, 6Dh, 6, 65h, 6, 5Bh, 6, 48h, 6, 3Fh, 6, 2Fh, 6, 19h, 6, 0FEh
	db	5, 0F6h, 5, 0EDh, 5, 0D4h, 5, 0C5h, 5, 0B6h, 5, 9Bh, 5, 95h, 5
	db	41h, 5, 36h, 5, 29h, 5, 17h, 5, 4, 5, 0CBh, 4, 0C1h, 4, 0A9h, 4
	db	0A2h, 4, 96h, 4, 6Ch, 4, 53h, 4, 45h, 4, 39h, 4, 32h, 4, 28h, 4
	db	5, 4, 54h, 8, 45h, 8, 20h, 8, 1Ah, 8, 14h, 8, 7, 8, 0FFh, 7, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G35D97	ends

O086	segment para public 'CODE'
	assume	cs:O086
L35E80:	push	bp	;@35E80
	mov	bp, sp	;@35E81
	push	si	;@35E83
	push	di	;@35E84
	mov	di, word ptr [bp+8]	;@35E85
	xor	si, si	;@35E88
	jmp	short @@2	;@35E8A
@@1:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@35E8C
@@2:	cmp	word ptr ds:[60DEh], 8	;@35E91
	je	@@3	;@35E96
	mov	bx, word ptr ds:[60DEh]	;@35E98
	shl	bx, 1	;@35E9C
	mov	ax, word ptr [bp+0Ah]	;@35E9E
	test	word ptr [bx+7D3h], ax	;@35EA1
	je	@@4	;@35EA5
	cmp	word ptr ds:[60DEh], di	;@35EA7
	je	@@4	;@35EAB
	mov	ax, word ptr ds:[60DEh]	;@35EAD
	cmp	ax, word ptr [bp+6]	;@35EB0
	je	@@4	;@35EB3
@@3:	or	si, si	;@35EB5
	ja	@@1	;@35EB7
@@4:	cmp	word ptr ds:[60DEh], di	;@35EB9
	jne	@@5	;@35EBD
	inc	si	;@35EBF
	jmp	short @@6	;@35EC0
@@5:	mov	ax, word ptr ds:[60DEh]	;@35EC2
	cmp	ax, word ptr [bp+6]	;@35EC5
	jne	@@7	;@35EC8
	or	si, si	;@35ECA
	jbe	@@7	;@35ECC
	dec	si	;@35ECE
@@6:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@35ECF
@@7:	or	si, si	;@35ED4
	jbe	@@8	;@35ED6
	mov	bx, word ptr ds:[60DEh]	;@35ED8
	shl	bx, 1	;@35EDC
	mov	ax, word ptr [bp+0Ah]	;@35EDE
	test	word ptr [bx+7D3h], ax	;@35EE1
	jne	@@2	;@35EE5
	cmp	word ptr ds:[60DEh], di	;@35EE7
	je	@@2	;@35EEB
	mov	ax, word ptr ds:[60DEh]	;@35EED
	cmp	ax, word ptr [bp+6]	;@35EF0
	je	@@2	;@35EF3
	cmp	word ptr ds:[60DEh], 8	;@35EF5
	je	@@2	;@35EFA
@@8:	or	si, si	;@35EFC
	jne	@@9	;@35EFE
	mov	ax, 1	;@35F00
	jmp	short @@10	;@35F03
@@9:	xor	ax, ax	;@35F05
@@10:	pop	di	;@35F07
	pop	si	;@35F08
	pop	bp	;@35F09
	retf	6	;@35F0A
@@11:	push	bp	;@35F0D
	mov	bp, sp	;@35F0E
	dec	sp	;@35F10
	dec	sp	;@35F11
	mov	byte ptr [bp-1], 0	;@35F12
	jmp	@@20	;@35F16
@@12:	cmp	word ptr ds:[60DEh], 42h	;@35F19
	je	@@13	;@35F1E
	cmp	word ptr ds:[60DEh], 43h	;@35F20
	je	@@13	;@35F25
	cmp	word ptr ds:[60DEh], 68h	;@35F27
	je	@@13	;@35F2C
	cmp	word ptr ds:[60DEh], 44h	;@35F2E
	jne	@@15	;@35F33
@@13:	mov	byte ptr [bp-1], 1	;@35F35
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@35F39
	cmp	word ptr ds:[60DEh], 31h	;@35F3E
	jne	@@14	;@35F43
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@35F45
	cmp	word ptr ds:[847Ch], 5	;@35F4A
	jne	@@14	;@35F4F
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@35F51
	mov	ax, 0FFFFh	;@35F56
	push	ax	;@35F59
	mov	ax, 5	;@35F5A
	push	ax	;@35F5D
	mov	ax, 6	;@35F5E
	push	ax	;@35F61
	push	cs	;@35F62
	call	L35E80	;@35F63
	jmp	short @@22	;@35F66
@@14:	cmp	word ptr ds:[60DEh], 31h	;@35F68
	je	@@18	;@35F6D
	mov	al, 0	;@35F6F
	jmp	short @@22	;@35F71
@@15:	mov	bx, word ptr ds:[60DEh]	;@35F73
	shl	bx, 1	;@35F77
	test	word ptr [bx+7D3h], 4	;@35F79
	je	@@16	;@35F7F
	jmp	short @@17	;@35F81
@@16:	cmp	word ptr ds:[60DEh], 31h	;@35F83
	jne	@@18	;@35F88
	cmp	byte ptr [bp-1], 0	;@35F8A
	je	@@17	;@35F8E
	jmp	short @@21	;@35F90
@@17:	mov	byte ptr [bp-1], 1	;@35F92
@@18:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@35F96
@@19:	push	ds	;@35F9B
	mov	ax, 659Eh	;@35F9C
	push	ax	;@35F9F
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@35FA0
	or	al, al	;@35FA5
	je	@@20	;@35FA7
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@35FA9
	cmp	word ptr ds:[847Ch], 67h	;@35FAE
	je	@@20	;@35FB3
	jmp	@@12	;@35FB5
@@20:	push	ds	;@35FB8
	mov	ax, 659Eh	;@35FB9
	push	ax	;@35FBC
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@35FBD
	or	al, al	;@35FC2
	je	@@21	;@35FC4
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@35FC6
	cmp	word ptr ds:[847Ch], 67h	;@35FCB
	jne	@@19	;@35FD0
@@21:	mov	al, 1	;@35FD2
@@22:	mov	sp, bp	;@35FD4
	pop	bp	;@35FD6
	retf	;@35FD7
@@23:	push	bp	;@35FD8
	mov	bp, sp	;@35FD9
	dec	sp	;@35FDB
	dec	sp	;@35FDC
	push	si	;@35FDD
	mov	si, word ptr [bp+6]	;@35FDE
	jmp	short @@25	;@35FE1
@@24:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@35FE3
@@25:	mov	bx, word ptr ds:[60DEh]	;@35FE8
	shl	bx, 1	;@35FEC
	test	word ptr [bx+7D3h], 2000h	;@35FEE
	jne	@@24	;@35FF4
	cmp	word ptr ds:[60DEh], 31h	;@35FF6
	jne	@@30	;@35FFB
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@35FFD
	cmp	word ptr ds:[847Ch], 67h	;@36002
	jne	@@30	;@36007
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@36009
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3600E
	jmp	short @@30	;@36013
@@26:	jmp	short @@27	;@36015
@@27:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@36017
	mov	bx, word ptr ds:[60DEh]	;@3601C
	shl	bx, 1	;@36020
	test	word ptr [bx+7D3h], 2000h	;@36022
	jne	@@27	;@36028
	jmp	short @@29	;@3602A
@@28:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3602C
@@29:	cmp	word ptr ds:[60DEh], 4Ah	;@36031
	je	@@28	;@36036
	cmp	word ptr ds:[60DEh], 4Bh	;@36038
	je	@@28	;@3603D
@@30:	cmp	word ptr ds:[60DEh], 18h	;@3603F
	je	@@26	;@36044
	cmp	word ptr ds:[60DEh], 1Bh	;@36046
	je	@@26	;@3604B
	cmp	word ptr ds:[60DEh], 31h	;@3604D
	jne	@@31	;@36052
	mov	ax, 1	;@36054
	jmp	short @@32	;@36057
@@31:	xor	ax, ax	;@36059
@@32:	mov	byte ptr [bp-1], al	;@3605B
	mov	byte ptr [bp-2], 0	;@3605E
	cmp	byte ptr [bp-1], 0	;@36062
	je	@@34	;@36066
@@33:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@36068
	jmp	@@47	;@3606D
@@34:	cmp	word ptr ds:[60DEh], 1	;@36070
	je	@@35	;@36075
	jmp	@@47	;@36077
@@35:	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@3607A
	mov	bx, word ptr ds:[847Ch]	;@3607F
	shl	bx, 1	;@36083
	test	word ptr [bx+7D3h], 10h	;@36085
	jne	@@36	;@3608B
	jmp	@@47	;@3608D
@@36:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@36090
	cmp	word ptr ds:[60DEh], 31h	;@36095
	jne	@@37	;@3609A
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@3609C
	cmp	word ptr ds:[847Ch], 67h	;@360A1
	jne	@@37	;@360A6
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@360A8
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@360AD
@@37:	cmp	word ptr ds:[60DEh], 31h	;@360B2
	jne	@@39	;@360B7
@@38:	mov	al, 0	;@360B9
	jmp	@@53	;@360BB
@@39:	mov	byte ptr [bp-2], 1	;@360BE
	push	si	;@360C2
	push	cs	;@360C3
	call	@@23	;@360C4
	mov	ah, 0	;@360C7
	or	ax, ax	;@360C9
	jne	@@40	;@360CB
	jmp	@@38	;@360CD
@@40:	cmp	word ptr ds:[60DEh], 2	;@360CF
	je	@@41	;@360D4
	jmp	@@38	;@360D6
@@41:	jmp	@@33	;@360D8
@@42:	cmp	byte ptr [bp-1], 0	;@360DA
	jne	@@43	;@360DE
	cmp	byte ptr [bp-2], 0	;@360E0
	jne	@@43	;@360E4
	cmp	si, 3	;@360E6
	jne	@@46	;@360E9
@@43:	cmp	word ptr ds:[60DEh], 3	;@360EB
	jne	@@44	;@360F0
	mov	ax, 800h	;@360F2
	push	ax	;@360F5
	mov	ax, 3	;@360F6
	push	ax	;@360F9
	mov	ax, 4	;@360FA
	push	ax	;@360FD
	push	cs	;@360FE
	call	L35E80	;@360FF
	mov	ah, 0	;@36102
	or	ax, ax	;@36104
	jne	@@47	;@36106
	jmp	@@38	;@36108
@@44:	or	si, si	;@3610A
	jne	@@45	;@3610C
	mov	ax, 1000h	;@3610E
	push	ax	;@36111
	mov	ax, 1	;@36112
	push	ax	;@36115
	mov	ax, 2	;@36116
	push	ax	;@36119
	push	cs	;@3611A
	call	L35E80	;@3611B
	mov	ah, 0	;@3611E
	or	ax, ax	;@36120
	jne	@@47	;@36122
	jmp	@@38	;@36124
@@45:	nop	;@36126
	push	cs	;@36127
	call	@@54	;@36128
	mov	ah, 0	;@3612B
	or	ax, ax	;@3612D
	jne	@@47	;@3612F
	jmp	@@38	;@36131
@@46:	jmp	@@38	;@36133
@@47:	cmp	word ptr ds:[60DEh], 3	;@36135
	je	@@42	;@3613A
	cmp	word ptr ds:[60DEh], 1	;@3613C
	je	@@42	;@36141
	or	si, si	;@36143
	jne	@@51	;@36145
	cmp	byte ptr [bp-1], 0	;@36147
	jne	@@48	;@3614B
	cmp	byte ptr [bp-2], 0	;@3614D
	je	@@49	;@36151
@@48:	mov	ax, 1	;@36153
	jmp	short @@50	;@36156
@@49:	xor	ax, ax	;@36158
@@50:	jmp	short @@53	;@3615A
@@51:	cmp	si, 3	;@3615C
	jne	@@52	;@3615F
	mov	al, byte ptr [bp-1]	;@36161
	mov	ah, 0	;@36164
	neg	ax	;@36166
	sbb	ax, ax	;@36168
	inc	ax	;@3616A
	jmp	short @@53	;@3616B
@@52:	mov	al, 1	;@3616D
@@53:	pop	si	;@3616F
	mov	sp, bp	;@36170
	pop	bp	;@36172
	retf	2	;@36173
@@54:	push	bp	;@36176
	mov	bp, sp	;@36177
@@55:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@36179
	jmp	@@65	;@3617E
@@56:	push	cs	;@36181
	call	@@11	;@36182
	mov	ah, 0	;@36185
	or	ax, ax	;@36187
	jne	@@58	;@36189
@@57:	mov	al, 0	;@3618B
	jmp	@@69	;@3618D
@@58:	mov	ax, 1	;@36190
	push	ax	;@36193
	push	cs	;@36194
	call	@@23	;@36195
	mov	ah, 0	;@36198
	or	ax, ax	;@3619A
	jne	@@59	;@3619C
	jmp	@@57	;@3619E
@@59:	cmp	word ptr ds:[60DEh], 0Bh	;@361A0
	jne	@@63	;@361A5
	jmp	short @@61	;@361A7
@@60:	cmp	word ptr ds:[60DEh], 1	;@361A9
	jne	@@61	;@361AE
	mov	ax, 800h	;@361B0
	push	ax	;@361B3
	mov	ax, 1	;@361B4
	push	ax	;@361B7
	mov	ax, 2	;@361B8
	push	ax	;@361BB
	push	cs	;@361BC
	call	L35E80	;@361BD
	mov	ah, 0	;@361C0
	or	ax, ax	;@361C2
	jne	@@62	;@361C4
	jmp	@@57	;@361C6
@@61:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@361C8
@@62:	mov	bx, word ptr ds:[60DEh]	;@361CD
	shl	bx, 1	;@361D1
	test	word ptr [bx+7D3h], 800h	;@361D3
	je	@@63	;@361D9
	cmp	word ptr ds:[60DEh], 2	;@361DB
	je	@@63	;@361E0
	cmp	word ptr ds:[60DEh], 8	;@361E2
	jne	@@60	;@361E7
@@63:	cmp	word ptr ds:[60DEh], 8	;@361E9
	jne	@@64	;@361EE
	jmp	@@55	;@361F0
@@64:	cmp	word ptr ds:[60DEh], 2	;@361F2
	je	@@65	;@361F7
	cmp	word ptr ds:[60DEh], 9	;@361F9
	je	@@65	;@361FE
	jmp	@@57	;@36200
@@65:	push	ds	;@36202
	mov	ax, 659Eh	;@36203
	push	ax	;@36206
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@36207
	or	al, al	;@3620C
	je	@@66	;@3620E
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@36210
	cmp	word ptr ds:[847Ch], 67h	;@36215
	je	@@66	;@3621A
	jmp	@@56	;@3621C
@@66:	cmp	word ptr ds:[60DEh], 9	;@3621F
	jne	@@67	;@36224
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@36226
@@67:	cmp	word ptr ds:[60DEh], 2	;@3622B
	je	@@68	;@36230
	jmp	@@57	;@36232
@@68:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@36235
	mov	al, 1	;@3623A
@@69:	pop	bp	;@3623C
	retf	;@3623D
	push	bp	;@3623E
	mov	bp, sp	;@3623F
	dec	sp	;@36241
	dec	sp	;@36242
	push	si	;@36243
	mov	si, word ptr [bp+6]	;@36244
	mov	byte ptr [bp-1], 0	;@36247
	push	si	;@3624B
	db	9Ah, 43h, 0, 0A0h, 2	; lcall 0x2a0, 0x43	;@3624C
	or	al, al	;@36251
	je	@@72	;@36253
	push	si	;@36255
	db	9Ah, 2Ah, 0, 0A0h, 2	; lcall 0x2a0, 0x2a	;@36256
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3625B
	push	cs	;@36260
	call	@@11	;@36261
	mov	byte ptr [bp-1], al	;@36264
	cmp	byte ptr [bp-1], 0	;@36267
	je	@@70	;@3626B
	mov	ax, 3	;@3626D
	push	ax	;@36270
	push	cs	;@36271
	call	@@23	;@36272
	mov	byte ptr [bp-1], al	;@36275
@@70:	cmp	word ptr ds:[60DEh], 2	;@36278
	je	@@71	;@3627D
	mov	byte ptr [bp-1], 0	;@3627F
@@71:	push	si	;@36283
	db	9Ah, 34h, 0, 0A0h, 2	; lcall 0x2a0, 0x34	;@36284
@@72:	mov	al, byte ptr [bp-1]	;@36289
	pop	si	;@3628C
	mov	sp, bp	;@3628D
	pop	bp	;@3628F
	retf	2	;@36290
O086	ends

G36293	segment byte public 'CODE'
	db	0DEh, 3, 0D9h, 3, 0CFh, 3, 0B8h, 3, 0A9h, 3, 93h, 3, 8Ah, 3, 4Bh	;@36293
	db	3, 0FCh, 2, 30h, 2, 2Bh, 2, 1Fh, 2, 13h, 2, 0FDh, 1, 0EBh, 1, 0AFh
	db	1, 9Ah, 1, 91h, 1, 8Ch, 1, 80h, 1, 66h, 1, 49h, 1, 40h, 1, 2Ch
	db	1, 23h, 1, 19h, 1, 0D4h, 0, 0C8h, 0, 0BCh, 0, 52h, 0, 0Fh, 0, 7
	db	4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G36293	ends

O087	segment para public 'CODE'
	assume	cs:O087
L362E0:	push	bp	;@362E0
	mov	bp, sp	;@362E1
	mov	al, byte ptr ds:[1797h]	;@362E3
	cbw	;@362E6
	or	ax, ax	;@362E7
	jne	@@2	;@362E9
	mov	ax, 2	;@362EB
	mov	dx, 0F58h	;@362EE
	push	ax	;@362F1
	push	dx	;@362F2
	db	9Ah, 0, 21h, 10h, 0	; lcall 0x10, 0x2100	;@362F3
	cmp	dx, 2	;@362F8
	ja	@@2	;@362FB
	jb	@@1	;@362FD
	cmp	ax, 0F58h	;@362FF
	jae	@@2	;@36302
@@1:	mov	ax, 6	;@36304
	push	ax	;@36307
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@36308
	pop	cx	;@3630D
@@2:	db	9Ah, 5Dh, 22h, 10h, 0	; lcall 0x10, 0x225d	;@3630E
	mov	bx, 2	;@36313
	mov	cx, 0F58h	;@36316
	sub	cx, ax	;@36319
	sbb	bx, dx	;@3631B
	mov	word ptr ds:[7A40h], bx	;@3631D
	mov	word ptr ds:[7A3Eh], cx	;@36321
	mov	ax, 82C8h	;@36325
	push	ds	;@36328
	push	ax	;@36329
	mov	ax, 0FFEh	;@3632A
	push	ds	;@3632D
	push	ax	;@3632E
	mov	cx, 0C4h	;@3632F
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@36332
	push	word ptr [bp+8]	;@36337
	push	word ptr [bp+6]	;@3633A
	call	OPEN_SESSION_SOURCE	;@3633D
	db	9Ah, 2Fh, 0, 0C0h, 1	; lcall 0x1c0, 0x2f	;@36340
	pop	bp	;@36345
	retf	4	;@36346
	push	bp	;@36349
	mov	bp, sp	;@3634A
	sub	sp, 4	;@3634C
	db	9Ah, 0DEh, 2Fh, 10h, 0	; lcall 0x10, 0x2fde	;@3634F
	sub	ax, word ptr ds:[7A3Eh]	;@36354
	sbb	dx, word ptr ds:[7A40h]	;@36358
	mov	word ptr [bp-2], dx	;@3635C
	mov	word ptr [bp-4], ax	;@3635F
	mov	ax, word ptr ds:[2A16h]	;@36362
	mov	dx, word ptr ds:[2A14h]	;@36365
	cmp	ax, word ptr [bp-2]	;@36369
	jl	@@4	;@3636C
	jg	@@3	;@3636E
	cmp	dx, word ptr [bp-4]	;@36370
	jbe	@@4	;@36373
@@3:	mov	ax, word ptr [bp-2]	;@36375
	mov	dx, word ptr [bp-4]	;@36378
	mov	word ptr ds:[2A16h], ax	;@3637B
	mov	word ptr ds:[2A14h], dx	;@3637E
@@4:	cmp	word ptr ds:[1504h], 2	;@36382
	jne	@@5	;@36387
	push	word ptr [bp+6]	;@36389
	db	9Ah, 25h, 0, 58h, 4	; lcall 0x458, 0x25	;@3638C
@@5:	push	word ptr ds:[7A42h]	;@36391
	db	9Ah, 0FEh, 1Eh, 10h, 0	; lcall 0x10, 0x1efe	;@36395
	push	word ptr ds:[7A42h]	;@3639A
	db	9Ah, 59h, 2Eh, 10h, 0	; lcall 0x10, 0x2e59	;@3639E
	db	9Ah, 0FEh, 0, 28h, 0	; lcall 0x28, 0xfe	;@363A3
	mov	sp, bp	;@363A8
	pop	bp	;@363AA
	retf	2	;@363AB
OPEN_SESSION_SOURCE:	inc	bp	;@363AE
	push	bp	;@363AF
	mov	bp, sp	;@363B0
	mov	word ptr ds:[8880h], 0	;@363B2
	call	INIT_POOLS_AND_KEYWORDS	;@363B8
	mov	word ptr ds:[2ABEh], 1	;@363BB
	db	9Ah, 20h, 0, 50h, 3	; lcall 0x350, 0x20	;@363C1
	db	9Ah, 3Eh, 0, 28h, 5	; lcall 0x528, 0x3e	;@363C6
	push	ds	;@363CB
	mov	ax, 7A62h	;@363CC
	push	ax	;@363CF
	push	word ptr [bp+6]	;@363D0
	push	word ptr [bp+4]	;@363D3
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@363D6
	inc	ax	;@363DB
	push	ax	;@363DC
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@363DD
	mov	word ptr ds:[68E0h], ax	;@363E2
	push	word ptr ds:[7A62h]	;@363E5
	push	word ptr ds:[68E0h]	;@363E9
	push	word ptr [bp+6]	;@363ED
	push	word ptr [bp+4]	;@363F0
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@363F3
	mov	word ptr ds:[844Ah], 0	;@363F8
	push	word ptr [bp+6]	;@363FE
	push	word ptr [bp+4]	;@36401
	db	9Ah, 43h, 0, 58h, 3	; lcall 0x358, 0x43	;@36404
	or	ax, ax	;@36409
	jne	@@1	;@3640B
	push	word ptr [bp+6]	;@3640D
	push	word ptr [bp+4]	;@36410
	mov	ax, 4	;@36413
	push	ax	;@36416
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@36417
	add	sp, 6	;@3641C
@@1:	mov	word ptr ds:[1504h], 1	;@3641F
	db	9Ah, 43h, 0, 38h, 3	; lcall 0x338, 0x43	;@36425
	db	9Ah, 20h, 0, 38h, 3	; lcall 0x338, 0x20	;@3642A
	pop	bp	;@3642F
	dec	bp	;@36430
	ret	4	;@36431
	push	bp	;@36434
	mov	bp, sp	;@36435
	push	si	;@36437
	cmp	word ptr ds:[1504h], 2	;@36438
	jne	@@2	;@3643D
	jmp	@@9	;@3643F
@@2:	mov	word ptr ds:[1504h], 2	;@36442
	push	ds	;@36448
	mov	ax, 616Ch	;@36449
	push	ax	;@3644C
	push	word ptr ds:[7A62h]	;@3644D
	mov	ax, word ptr ds:[844Ah]	;@36451
	inc	ax	;@36454
	inc	ax	;@36455
	push	ax	;@36456
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@36457
	push	ds	;@3645C
	mov	ax, 616Ch	;@3645D
	push	ax	;@36460
	db	9Ah, 39h, 0, 70h, 3	; lcall 0x370, 0x39	;@36461
	push	ds	;@36466
	mov	ax, 616Ch	;@36467
	push	ax	;@3646A
	db	9Ah, 2Ah, 0, 58h, 4	; lcall 0x458, 0x2a	;@3646B
	cmp	byte ptr ds:[1796h], 0	;@36470
	je	@@3	;@36475
	mov	ax, 2	;@36477
	jmp	short @@4	;@3647A
@@3:	mov	ax, 1	;@3647C
@@4:	push	ax	;@3647F
	push	word ptr ds:[84FEh]	;@36480
	push	word ptr ds:[8506h]	;@36484
	push	word ptr ds:[850Eh]	;@36488
	db	9Ah, 66h, 0, 88h, 4	; lcall 0x488, 0x66	;@3648C
	mov	word ptr ds:[8880h], ax	;@36491
	mov	word ptr ds:[889Ah], ax	;@36494
	mov	ax, 1	;@36497
	push	ax	;@3649A
	push	word ptr ds:[84FEh]	;@3649B
	push	word ptr ds:[8506h]	;@3649F
	push	word ptr ds:[850Eh]	;@364A3
	db	9Ah, 66h, 0, 88h, 4	; lcall 0x488, 0x66	;@364A7
	mov	word ptr ds:[8880h], ax	;@364AC
	mov	ax, 2	;@364AF
	push	ax	;@364B2
	push	word ptr ds:[851Eh]	;@364B3
	push	word ptr ds:[8522h]	;@364B7
	push	word ptr ds:[8528h]	;@364BB
	db	9Ah, 66h, 0, 88h, 4	; lcall 0x488, 0x66	;@364BF
	mov	word ptr ds:[88E4h], ax	;@364C4
	cmp	word ptr ds:[8508h], 0	;@364C7
	je	@@5	;@364CC
	mov	ax, 2	;@364CE
	push	ax	;@364D1
	push	word ptr ds:[84F8h]	;@364D2
	push	word ptr ds:[8500h]	;@364D6
	push	word ptr ds:[850Ah]	;@364DA
	db	9Ah, 66h, 0, 88h, 4	; lcall 0x488, 0x66	;@364DE
	jmp	short @@6	;@364E3
@@5:	mov	ax, word ptr ds:[88E4h]	;@364E5
@@6:	mov	word ptr ds:[886Eh], ax	;@364E8
	mov	byte ptr ds:[7A44h], 0	;@364EB
	mov	si, word ptr ds:[844Ah]	;@364F0
	jmp	short @@8	;@364F4
@@7:	push	ds	;@364F6
	mov	ax, 616Ch	;@364F7
	push	ax	;@364FA
	push	word ptr ds:[7A62h]	;@364FB
	mov	ax, si	;@364FF
	inc	ax	;@36501
	inc	ax	;@36502
	push	ax	;@36503
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@36504
	push	ds	;@36509
	mov	ax, 616Ch	;@3650A
	push	ax	;@3650D
	call	dword ptr ds:[89E8h]	;@3650E
	mov	es, word ptr ds:[7A62h]	;@36512
	mov	si, word ptr es:[si]	;@36516
@@8:	or	si, si	;@36519
	jne	@@7	;@3651B
@@9:	pop	si	;@3651D
	pop	bp	;@3651E
	retf	;@3651F
INIT_POOLS_AND_KEYWORDS:	inc	bp	;@36520
	push	bp	;@36521
	mov	bp, sp	;@36522
	sub	sp, 6	;@36524
	push	si	;@36527
	push	di	;@36528
	push	ds	;@36529
	mov	ax, 7AC8h	;@3652A
	push	ax	;@3652D
	xor	ax, ax	;@3652E
	push	ax	;@36530
	mov	ax, 800h	;@36531
	push	ax	;@36534
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@36535
	mov	al, byte ptr ds:[7A42h]	;@3653A
	push	ax	;@3653D
	db	9Ah, 0EEh, 2Dh, 10h, 0	; lcall 0x10, 0x2dee	;@3653E
	mov	ax, 2	;@36543
	mov	word ptr ds:[7A48h], ax	;@36546
	mov	word ptr ds:[7A4Ah], ax	;@36549
	mov	word ptr ds:[7A4Ch], 0	;@3654C
	push	ds	;@36552
	mov	ax, 7A46h	;@36553
	push	ax	;@36556
	mov	ax, 2	;@36557
	push	ax	;@3655A
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@3655B
	mov	ax, 2	;@36560
	mov	word ptr ds:[7A50h], ax	;@36563
	mov	word ptr ds:[7A52h], ax	;@36566
	mov	word ptr ds:[7A54h], 0	;@36569
	push	ds	;@3656F
	mov	ax, 7A4Eh	;@36570
	push	ax	;@36573
	mov	ax, 2	;@36574
	push	ax	;@36577
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@36578
	mov	ax, 2	;@3657D
	mov	word ptr ds:[7A58h], ax	;@36580
	mov	word ptr ds:[7A5Ah], ax	;@36583
	mov	word ptr ds:[7A5Ch], 0	;@36586
	push	ds	;@3658C
	mov	ax, 7A56h	;@3658D
	push	ax	;@36590
	mov	ax, 2	;@36591
	push	ax	;@36594
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@36595
	mov	ax, 2	;@3659A
	mov	word ptr ds:[83A4h], ax	;@3659D
	mov	word ptr ds:[83A6h], ax	;@365A0
	mov	word ptr ds:[83A8h], 0	;@365A3
	push	ds	;@365A9
	mov	ax, 83A2h	;@365AA
	push	ax	;@365AD
	mov	ax, 2	;@365AE
	push	ax	;@365B1
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@365B2
	mov	ax, 1	;@365B7
	mov	word ptr ds:[7A64h], ax	;@365BA
	mov	word ptr ds:[7A66h], ax	;@365BD
	mov	word ptr ds:[7A68h], 0	;@365C0
	push	ds	;@365C6
	mov	ax, 7A62h	;@365C7
	push	ax	;@365CA
	mov	ax, 1	;@365CB
	push	ax	;@365CE
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@365CF
	mov	ax, 1	;@365D4
	mov	word ptr ds:[7ABAh], ax	;@365D7
	mov	word ptr ds:[7ABCh], ax	;@365DA
	mov	word ptr ds:[7ABEh], 0	;@365DD
	push	ds	;@365E3
	mov	ax, 7AB8h	;@365E4
	push	ax	;@365E7
	mov	ax, 1	;@365E8
	push	ax	;@365EB
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@365EC
	xor	ax, ax	;@365F1
	mov	word ptr ds:[844Ch], ax	;@365F3
	mov	bx, ax	;@365F6
	shl	bx, 1	;@365F8
	shl	bx, 1	;@365FA
	shl	bx, 1	;@365FC
	mov	ax, 1	;@365FE
	mov	word ptr [bx+7A6Ch], ax	;@36601
	xor	dx, dx	;@36605
	mov	word ptr ds:[844Ch], dx	;@36607
	mov	bx, dx	;@3660B
	shl	bx, 1	;@3660D
	shl	bx, 1	;@3660F
	shl	bx, 1	;@36611
	mov	word ptr [bx+7A6Eh], ax	;@36613
	xor	ax, ax	;@36617
	mov	word ptr ds:[844Ch], ax	;@36619
	mov	bx, ax	;@3661C
	shl	bx, 1	;@3661E
	shl	bx, 1	;@36620
	shl	bx, 1	;@36622
	mov	word ptr [bx+7A70h], 0	;@36624
	push	ds	;@3662A
	xor	ax, ax	;@3662B
	mov	word ptr ds:[844Ch], ax	;@3662D
	shl	ax, 1	;@36630
	shl	ax, 1	;@36632
	shl	ax, 1	;@36634
	add	ax, 7A6Ah	;@36636
	push	ax	;@36639
	mov	ax, 1	;@3663A
	push	ax	;@3663D
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@3663E
	mov	ax, 2	;@36643
	mov	word ptr ds:[83ACh], ax	;@36646
	mov	word ptr ds:[83AEh], ax	;@36649
	mov	word ptr ds:[83B0h], 0	;@3664C
	push	ds	;@36652
	mov	ax, 83AAh	;@36653
	push	ax	;@36656
	mov	ax, 2	;@36657
	push	ax	;@3665A
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@3665B
	mov	word ptr ds:[68DEh], 0	;@36660
	mov	word ptr ds:[68DCh], 0	;@36666
	xor	ax, ax	;@3666C
	mov	word ptr ds:[1106h], ax	;@3666E
	mov	word ptr ds:[8860h], ax	;@36671
	db	9Ah, 3Eh, 0, 38h, 3	; lcall 0x338, 0x3e	;@36674
	db	9Ah, 20h, 0, 58h, 4	; lcall 0x458, 0x20	;@36679
	db	9Ah, 39h, 0, 50h, 3	; lcall 0x350, 0x39	;@3667E
	push	ds	;@36683
	mov	ax, 69BAh	;@36684
	push	ax	;@36687
	xor	ax, ax	;@36688
	push	ax	;@3668A
	mov	ax, 1083h	;@3668B
	push	ax	;@3668E
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@3668F
	test	byte ptr ds:[1782h], 1	;@36694
	je	@@1	;@36699
	mov	ax, 1	;@3669B
	jmp	short @@2	;@3669E
@@1:	xor	ax, ax	;@366A0
@@2:	mov	word ptr [bp-2], ax	;@366A2
	mov	al, byte ptr ds:[1715h]	;@366A5
	cbw	;@366A8
	mov	si, ax	;@366A9
	jmp	short @@6	;@366AB
@@3:	mov	ax, si	;@366AD
	mov	dx, 6	;@366AF
	imul	dx	;@366B2
	mov	bx, ax	;@366B4
	mov	ax, word ptr [bx+16ECh]	;@366B6
	mov	dx, word ptr [bx+16EAh]	;@366BA
	mov	word ptr [bp-4], ax	;@366BE
	mov	word ptr [bp-6], dx	;@366C1
	mov	ax, si	;@366C4
	mov	dx, 6	;@366C6
	imul	dx	;@366C9
	mov	bx, ax	;@366CB
	mov	di, word ptr [bx+16EEh]	;@366CD
	jmp	short @@5	;@366D1
@@4:	push	ds	;@366D3
	les	bx, dword ptr [bp-6]	;@366D4
	push	word ptr es:[bx+2]	;@366D7
	push	word ptr es:[bx]	;@366DB
	db	9Ah, 20h, 0, 40h, 3	; lcall 0x340, 0x20	;@366DE
	les	bx, dword ptr [bp-6]	;@366E3
	mov	bx, word ptr es:[bx]	;@366E6
	shl	bx, 1	;@366E9
	mov	word ptr [bx+639Eh], ax	;@366EB
	add	word ptr [bp-6], 4	;@366EF
	dec	di	;@366F3
@@5:	or	di, di	;@366F4
	jne	@@4	;@366F6
	inc	si	;@366F8
@@6:	mov	ax, word ptr [bp-2]	;@366F9
	add	ax, 4	;@366FC
	cmp	ax, si	;@366FF
	jge	@@3	;@36701
	pop	di	;@36703
	pop	si	;@36704
	mov	sp, bp	;@36705
	pop	bp	;@36707
	dec	bp	;@36708
	ret	;@36709
O087	ends

G3670A	segment byte public 'CODE'
	db	0B2h, 3, 0A1h, 3, 9Ch, 3, 97h, 3, 7Eh, 3, 61h, 3, 0Fh, 3, 0F2h	;@3670A
	db	2, 0D5h, 2, 0B8h, 2, 9Bh, 2, 7Eh, 2, 61h, 2, 58h, 2, 27h, 2, 1
	db	2, 0E2h, 1, 0CAh, 1, 0AFh, 1, 8Eh, 1, 84h, 1, 7Ah, 1, 4Dh, 1, 48h
	db	1, 3Ah, 1, 27h, 1, 16h, 1, 0, 1, 0F9h, 0, 0E9h, 0, 0E4h, 0, 0C6h
	db	0, 0C1h, 0, 0B8h, 0, 0AFh, 0, 72h, 0, 63h, 0, 55h, 0, 31h, 0, 2Bh
	db	0, 16h, 0, 1, 4, 0, 0
G3670A	ends

O088	segment para public 'CODE'
	assume	cs:O088
L36760:	push	bp	;@36760
	mov	bp, sp	;@36761
	sub	sp, 6	;@36763
	push	si	;@36766
	push	di	;@36767
	mov	di, word ptr ds:[65B4h]	;@36768
	jmp	short @@6	;@3676C
@@1:	mov	es, word ptr ds:[7A46h]	;@3676E
	mov	si, word ptr es:[di+6]	;@36772
	jmp	short @@5	;@36776
@@2:	push	word ptr [bp+6]	;@36778
	mov	es, word ptr ds:[662Ch]	;@3677B
	push	word ptr es:[si+4]	;@3677F
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@36783
	mov	word ptr [bp-2], ax	;@36788
	cmp	word ptr [bp-2], 0	;@3678B
	je	@@4	;@3678F
@@3:	mov	ax, word ptr [bp-2]	;@36791
	jmp	@@14	;@36794
@@4:	mov	es, word ptr ds:[662Ch]	;@36797
	mov	si, word ptr es:[si]	;@3679B
@@5:	or	si, si	;@3679E
	jne	@@2	;@367A0
	mov	es, word ptr ds:[7A46h]	;@367A2
	mov	di, word ptr es:[di]	;@367A6
@@6:	cmp	di, word ptr ds:[65DCh]	;@367A9
	jne	@@1	;@367AD
	mov	word ptr [bp-4], 0	;@367AF
	jmp	short @@13	;@367B4
@@7:	mov	bx, word ptr [bp-4]	;@367B6
	shl	bx, 1	;@367B9
	mov	ax, word ptr [bx+7AC8h]	;@367BB
	jmp	short @@12	;@367BF
@@8:	mov	es, word ptr ds:[7A4Eh]	;@367C1
	mov	bx, word ptr [bp-6]	;@367C5
	mov	si, word ptr es:[bx]	;@367C8
	jmp	short @@11	;@367CB
@@9:	mov	es, word ptr ds:[662Ch]	;@367CD
	mov	al, byte ptr es:[si+7]	;@367D1
	mov	ah, 0	;@367D5
	and	ax, 7	;@367D7
	cmp	ax, 2	;@367DA
	jne	@@10	;@367DD
	mov	bx, word ptr es:[si+4]	;@367DF
	mov	es, word ptr ds:[65B6h]	;@367E3
	cmp	word ptr es:[bx], 15h	;@367E7
	je	@@10	;@367EB
	push	word ptr [bp+6]	;@367ED
	mov	es, word ptr ds:[662Ch]	;@367F0
	push	word ptr es:[si+4]	;@367F4
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@367F8
	mov	word ptr [bp-2], ax	;@367FD
	cmp	word ptr [bp-2], 0	;@36800
	je	@@10	;@36804
	jmp	@@3	;@36806
@@10:	mov	es, word ptr ds:[662Ch]	;@36808
	mov	si, word ptr es:[si]	;@3680C
@@11:	or	si, si	;@3680F
	jne	@@9	;@36811
	mov	es, word ptr ds:[7A56h]	;@36813
	mov	bx, word ptr [bp-6]	;@36817
	mov	ax, word ptr es:[bx]	;@3681A
@@12:	mov	word ptr [bp-6], ax	;@3681D
	cmp	word ptr [bp-6], 0	;@36820
	jne	@@8	;@36824
	inc	word ptr [bp-4]	;@36826
@@13:	cmp	word ptr [bp-4], 400h	;@36829
	jl	@@7	;@3682E
	xor	ax, ax	;@36830
@@14:	pop	di	;@36832
	pop	si	;@36833
	mov	sp, bp	;@36834
	pop	bp	;@36836
	retf	2	;@36837
	push	bp	;@3683A
	mov	bp, sp	;@3683B
	sub	sp, 0Ah	;@3683D
	push	si	;@36840
	push	di	;@36841
	push	ds	;@36842
	mov	ax, 69BAh	;@36843
	push	ax	;@36846
	mov	ax, 31h	;@36847
	push	ax	;@3684A
	db	9Ah, 20h, 0, 40h, 3	; lcall 0x340, 0x20	;@3684B
	mov	word ptr [bp-6], ax	;@36850
	push	word ptr [bp-6]	;@36853
	db	9Ah, 0CAh, 0, 28h, 3	; lcall 0x328, 0xca	;@36856
	mov	di, ax	;@3685B
	or	di, di	;@3685D
	jne	@@15	;@3685F
	jmp	@@30	;@36861
@@15:	mov	es, word ptr ds:[662Ch]	;@36864
	or	byte ptr es:[di+6], 4	;@36868
	mov	bx, word ptr es:[di+4]	;@3686D
	mov	es, word ptr ds:[65B6h]	;@36871
	cmp	word ptr es:[bx], 12h	;@36875
	je	@@16	;@36879
	mov	es, word ptr ds:[662Ch]	;@3687B
	or	byte ptr es:[di+6], 2	;@3687F
@@16:	mov	byte ptr ds:[69BAh], 0	;@36884
	mov	si, 69BAh	;@36889
	mov	al, byte ptr ds:[1734h]	;@3688C
	cbw	;@3688F
	or	ax, ax	;@36890
	je	@@17	;@36892
	jmp	@@20	;@36894
@@17:	mov	es, word ptr ds:[662Ch]	;@36897
	mov	al, byte ptr es:[di+7]	;@3689B
	mov	ah, 0	;@3689F
	sar	ax, 1	;@368A1
	sar	ax, 1	;@368A3
	sar	ax, 1	;@368A5
	dec	ax	;@368A7
	mov	bx, ax	;@368A8
	cmp	bx, 8	;@368AA
	jbe	@@18	;@368AD
	jmp	@@30	;@368AF
@@18:	shl	bx, 1	;@368B2
	jmp	word ptr cs:[bx+3DCh]	;@368B4
	mov	byte ptr [si], 40h	;@368B9
	mov	byte ptr [si+1], 53h	;@368BC
	push	di	;@368C0
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@368C1
	mov	cl, 0Ch	;@368C6
	shr	ax, cl	;@368C8
	and	al, 0Fh	;@368CA
	add	al, 61h	;@368CC
	mov	byte ptr [si+2], al	;@368CE
	push	di	;@368D1
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@368D2
	mov	cl, 8	;@368D7
	shr	ax, cl	;@368D9
	and	al, 0Fh	;@368DB
	add	al, 61h	;@368DD
	mov	byte ptr [si+3], al	;@368DF
	push	di	;@368E2
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@368E3
	mov	cl, 4	;@368E8
	shr	ax, cl	;@368EA
	and	al, 0Fh	;@368EC
	add	al, 61h	;@368EE
	mov	byte ptr [si+4], al	;@368F0
	push	di	;@368F3
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@368F4
@@19:	and	al, 0Fh	;@368F9
	add	al, 61h	;@368FB
	mov	byte ptr [si+5], al	;@368FD
	mov	es, word ptr ds:[662Ch]	;@36900
	push	word ptr es:[di+4]	;@36904
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@36908
	add	al, 61h	;@3690D
	mov	byte ptr [si+6], al	;@3690F
	mov	byte ptr [si+7], 0	;@36912
	jmp	@@30	;@36916
	push	di	;@36919
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@3691A
	push	ax	;@3691F
	mov	al, 0	;@36920
	push	ax	;@36922
	push	di	;@36923
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@36924
	push	ax	;@36929
	db	9Ah, 89h, 0, 28h, 3	; lcall 0x328, 0x89	;@3692A
	push	ax	;@3692F
	db	9Ah, 2Ah, 0, 0E0h, 4	; lcall 0x4e0, 0x2a	;@36930
	mov	word ptr [bp-8], ax	;@36935
	mov	bx, word ptr [bp-8]	;@36938
	mov	es, word ptr ds:[888Ah]	;@3693B
	inc	word ptr es:[bx+11h]	;@3693F
	or	byte ptr es:[bx+0Eh], 4	;@36943
	mov	byte ptr [si], 40h	;@36948
	mov	byte ptr [si+1], 56h	;@3694B
	mov	cl, 0Ch	;@3694F
	shr	ax, cl	;@36951
	and	al, 0Fh	;@36953
	add	al, 61h	;@36955
	mov	byte ptr [si+2], al	;@36957
	mov	ax, word ptr [bp-8]	;@3695A
	mov	cl, 8	;@3695D
	shr	ax, cl	;@3695F
	and	al, 0Fh	;@36961
	add	al, 61h	;@36963
	mov	byte ptr [si+3], al	;@36965
	mov	ax, word ptr [bp-8]	;@36968
	mov	cl, 4	;@3696B
	shr	ax, cl	;@3696D
	and	al, 0Fh	;@3696F
	add	al, 61h	;@36971
	mov	byte ptr [si+4], al	;@36973
	mov	ax, word ptr [bp-8]	;@36976
	jmp	@@19	;@36979
	jmp	@@28	;@3697C
@@20:	mov	es, word ptr ds:[662Ch]	;@3697F
	mov	al, byte ptr es:[di+7]	;@36983
	mov	ah, 0	;@36987
	sar	ax, 1	;@36989
	sar	ax, 1	;@3698B
	sar	ax, 1	;@3698D
	dec	ax	;@3698F
	mov	bx, ax	;@36990
	cmp	bx, 8	;@36992
	jbe	@@21	;@36995
	jmp	@@29	;@36997
@@21:	shl	bx, 1	;@3699A
	jmp	word ptr cs:[bx+3CAh]	;@3699C
	mov	es, word ptr ds:[662Ch]	;@369A1
	mov	bx, word ptr es:[di+4]	;@369A5
	mov	es, word ptr ds:[65B6h]	;@369A9
	cmp	word ptr es:[bx], 12h	;@369AD
	je	@@22	;@369B1
	cmp	word ptr ds:[8522h], 0	;@369B3
	je	@@22	;@369B8
	push	ds	;@369BA
	mov	ax, 69BAh	;@369BB
	push	ax	;@369BE
	push	word ptr ds:[7A62h]	;@369BF
	push	word ptr ds:[8522h]	;@369C3
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@369C7
	push	ds	;@369CC
	mov	ax, 69BAh	;@369CD
	push	ax	;@369D0
	push	ds	;@369D1
	mov	ax, 10C2h	;@369D2
	push	ax	;@369D5
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@369D6
@@22:	push	ds	;@369DB
	mov	ax, 69BAh	;@369DC
	push	ax	;@369DF
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@369E0
	add	ax, 69BAh	;@369E5
	mov	si, ax	;@369E8
	mov	es, word ptr ds:[662Ch]	;@369EA
	mov	bx, word ptr es:[di+2]	;@369EE
	mov	es, word ptr ds:[7A4Eh]	;@369F2
	mov	bx, word ptr es:[bx+4]	;@369F6
	mov	ax, word ptr [bx]	;@369FA
	mov	es, word ptr ds:[662Ch]	;@369FC
	mov	bx, word ptr es:[di+2]	;@36A00
	mov	es, word ptr ds:[7A4Eh]	;@36A04
	mov	dx, word ptr es:[bx+2]	;@36A08
	mov	word ptr [bp-2], ax	;@36A0C
	mov	word ptr [bp-4], dx	;@36A0F
	mov	es, word ptr ds:[662Ch]	;@36A12
	test	byte ptr es:[di+6], 40h	;@36A16
	je	@@25	;@36A1B
	jmp	short @@24	;@36A1D
@@23:	les	bx, dword ptr [bp-4]	;@36A1F
	inc	word ptr [bp-4]	;@36A22
	mov	al, byte ptr es:[bx]	;@36A25
	cbw	;@36A28
	push	ax	;@36A29
	db	9Ah, 33h, 0, 28h, 1	; lcall 0x128, 0x33	;@36A2A
	mov	byte ptr [si], al	;@36A2F
	inc	si	;@36A31
@@24:	les	bx, dword ptr [bp-4]	;@36A32
	cmp	byte ptr es:[bx], 0	;@36A35
	jne	@@23	;@36A39
	mov	byte ptr [si], 0	;@36A3B
	inc	si	;@36A3E
	jmp	@@30	;@36A3F
@@25:	cmp	byte ptr ds:[1736h], 0	;@36A42
	je	@@26	;@36A47
	mov	byte ptr [si], 5Fh	;@36A49
	inc	si	;@36A4C
@@26:	push	ds	;@36A4D
	push	si	;@36A4E
	push	word ptr [bp-2]	;@36A4F
	push	word ptr [bp-4]	;@36A52
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@36A55
	jmp	@@30	;@36A5A
	mov	es, word ptr ds:[662Ch]	;@36A5D
	mov	bx, word ptr es:[di+4]	;@36A61
	mov	es, word ptr ds:[65B6h]	;@36A65
	cmp	word ptr es:[bx], 12h	;@36A69
	je	@@27	;@36A6D
	cmp	word ptr ds:[8522h], 0	;@36A6F
	je	@@27	;@36A74
	push	ds	;@36A76
	push	si	;@36A77
	push	word ptr ds:[7A62h]	;@36A78
	push	word ptr ds:[8522h]	;@36A7C
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@36A80
	push	ds	;@36A85
	push	si	;@36A86
	push	ds	;@36A87
	mov	ax, 10C2h	;@36A88
	push	ax	;@36A8B
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@36A8C
	push	ds	;@36A91
	push	si	;@36A92
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@36A93
	add	si, ax	;@36A98
@@27:	push	di	;@36A9A
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@36A9B
	push	ax	;@36AA0
	mov	al, 0	;@36AA1
	push	ax	;@36AA3
	push	di	;@36AA4
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@36AA5
	push	ax	;@36AAA
	db	9Ah, 89h, 0, 28h, 3	; lcall 0x328, 0x89	;@36AAB
	push	ax	;@36AB0
	db	9Ah, 2Ah, 0, 0E0h, 4	; lcall 0x4e0, 0x2a	;@36AB1
	mov	word ptr [bp-8], ax	;@36AB6
	mov	bx, word ptr [bp-8]	;@36AB9
	mov	es, word ptr ds:[888Ah]	;@36ABC
	inc	word ptr es:[bx+11h]	;@36AC0
	or	byte ptr es:[bx+0Eh], 4	;@36AC4
	mov	word ptr [bp-0Ah], ax	;@36AC9
	mov	byte ptr [si], 1Ah	;@36ACC
	mov	cl, 0Ch	;@36ACF
	shr	ax, cl	;@36AD1
	and	al, 0Fh	;@36AD3
	add	al, 61h	;@36AD5
	mov	byte ptr [si+1], al	;@36AD7
	mov	ax, word ptr [bp-0Ah]	;@36ADA
	mov	cl, 8	;@36ADD
	shr	ax, cl	;@36ADF
	and	al, 0Fh	;@36AE1
	add	al, 61h	;@36AE3
	mov	byte ptr [si+2], al	;@36AE5
	mov	ax, word ptr [bp-0Ah]	;@36AE8
	mov	cl, 4	;@36AEB
	shr	ax, cl	;@36AED
	and	al, 0Fh	;@36AEF
	add	al, 61h	;@36AF1
	mov	byte ptr [si+3], al	;@36AF3
	mov	al, byte ptr [bp-0Ah]	;@36AF6
	and	al, 0Fh	;@36AF9
	add	al, 61h	;@36AFB
	mov	byte ptr [si+4], al	;@36AFD
	mov	byte ptr [si+5], 0	;@36B00
	jmp	short @@30	;@36B04
@@28:	mov	es, word ptr ds:[662Ch]	;@36B06
	push	word ptr es:[di+8]	;@36B0A
	push	ds	;@36B0E
	mov	ax, 69BAh	;@36B0F
	push	ax	;@36B12
	db	9Ah, 0CEh, 0, 48h, 1	; lcall 0x148, 0xce	;@36B13
	jmp	short @@30	;@36B18
@@29:	mov	ax, 10h	;@36B1A
	push	ax	;@36B1D
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@36B1E
	pop	cx	;@36B23
@@30:	pop	di	;@36B24
	pop	si	;@36B25
	mov	sp, bp	;@36B26
	pop	bp	;@36B28
	retf	;@36B29
	db	41h, 2, 7Bh, 2, 0FDh, 2, 3Ah, 3, 3Ah, 3, 3Ah, 3, 0BAh, 3, 0BAh	;@36B2A
	db	3, 0A6h, 3
	db	59h, 1, 59h, 1, 59h, 1, 59h, 1, 0B9h, 1, 0B9h, 1, 0C4h, 3, 0C4h	;@36B3C
	db	3, 1Ch, 2
	push	bp	;@36B4E
	mov	bp, sp	;@36B4F
	sub	sp, 6	;@36B51
	push	si	;@36B54
	push	di	;@36B55
	db	9Ah, 25h, 0, 0A8h, 3	; lcall 0x3a8, 0x25	;@36B56
	mov	word ptr [bp-4], ax	;@36B5B
	cmp	word ptr [bp-4], 1	;@36B5E
	je	@@31	;@36B62
	jmp	@@37	;@36B64
@@31:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@36B67
	push	ds	;@36B6C
	mov	ax, 659Eh	;@36B6D
	push	ax	;@36B70
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@36B71
	mov	ah, 0	;@36B76
	or	ax, ax	;@36B78
	jne	@@33	;@36B7A
	mov	ax, 2Bh	;@36B7C
@@32:	push	ax	;@36B7F
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@36B80
	mov	ax, 2	;@36B85
	jmp	@@45	;@36B88
@@33:	mov	ax, 3	;@36B8B
	push	ax	;@36B8E
	db	9Ah, 39h, 0, 0D0h, 2	; lcall 0x2d0, 0x39	;@36B8F
	mov	si, ax	;@36B94
	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@36B96
	or	si, si	;@36B9B
	jne	@@34	;@36B9D
	jmp	@@43	;@36B9F
@@34:	mov	es, word ptr ds:[65B6h]	;@36BA2
	cmp	word ptr es:[si], 13h	;@36BA6
	je	@@35	;@36BAA
	mov	ax, 14h	;@36BAC
	push	ax	;@36BAF
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@36BB0
	xor	si, si	;@36BB5
@@35:	cmp	word ptr ds:[847Ch], 31h	;@36BB7
	je	@@36	;@36BBC
	mov	ax, 18h	;@36BBE
	jmp	@@32	;@36BC1
@@36:	push	ds	;@36BC3
	mov	ax, 69BAh	;@36BC4
	push	ax	;@36BC7
	mov	bx, word ptr ds:[8485h]	;@36BC8
	mov	es, word ptr ds:[7A4Eh]	;@36BCC
	mov	bx, word ptr es:[bx+4]	;@36BD0
	push	word ptr [bx]	;@36BD4
	mov	bx, word ptr ds:[8485h]	;@36BD6
	push	word ptr es:[bx+2]	;@36BDA
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@36BDE
	mov	word ptr [bp-4], 31h	;@36BE3
	jmp	short @@38	;@36BE8
@@37:	xor	si, si	;@36BEA
@@38:	mov	ax, word ptr [bp-4]	;@36BEC
	mov	word ptr [bp-6], ax	;@36BEF
	mov	cx, 0Eh	;@36BF2
	mov	bx, 524h	;@36BF5
@@39:	mov	ax, word ptr cs:[bx]	;@36BF8
	cmp	ax, word ptr [bp-6]	;@36BFB
	je	@@40	;@36BFE
	inc	bx	;@36C00
	inc	bx	;@36C01
	loop	@@39	;@36C02
	jmp	short @@41	;@36C04
@@40:	jmp	word ptr cs:[bx+1Ch]	;@36C06
	db	1Eh, 0B8h, 0BAh, 69h, 50h, 0B8h, 31h, 0, 50h, 9Ah, 20h, 0, 40h	;@36C0A
	db	3, 89h, 46h, 0FEh, 0Bh, 0F6h, 75h, 9, 0FFh, 76h, 0FEh, 0Eh, 0E8h
	db	3Ah, 0FBh, 0EBh, 9, 0FFh, 76h, 0FEh, 56h, 9Ah, 0C5h, 0, 28h, 3
	db	8Bh, 0F8h, 0Bh, 0FFh, 74h, 20h, 8Eh, 6, 0C0h, 7Ah, 26h, 0F6h, 45h
	db	4, 3, 75h, 15h, 0C6h, 6, 0BAh, 'i+&', 0FFh, 75h, 6, 1Eh, 0B8h
	db	0BBh, 69h, 50h, 9Ah, 0CEh, 0, 48h, 1, 0EBh, 24h, 0B0h, 2Eh, 50h
	db	9Ah, 34h, 0, 0A8h, 3, 0EBh, 1Ah
@@41:	mov	al, 2Eh	;@36C61
	push	ax	;@36C63
	db	9Ah, 34h, 0, 0A8h, 3	; lcall 0x3a8, 0x34	;@36C64
	cmp	word ptr [bp-4], 7Ch	;@36C69
	jne	@@42	;@36C6D
	jmp	short @@43	;@36C6F
@@42:	cmp	word ptr [bp-4], 7	;@36C71
	jne	@@44	;@36C75
@@43:	xor	ax, ax	;@36C77
	jmp	short @@45	;@36C79
@@44:	mov	ax, 1	;@36C7B
@@45:	pop	di	;@36C7E
	pop	si	;@36C7F
	mov	sp, bp	;@36C80
	pop	bp	;@36C82
	retf	;@36C83
	db	31h, 0, 74h, 0, 76h, 0, 77h, 0, 78h, 0, 79h, 0, 7Ah, 0, 7Bh, 0	;@36C84
	db	7Ch, 0, 7Dh, 0, 7Eh, 0, 7Fh, 0, 80h, 0, 81h, 0, 0AAh, 4, 0AAh
	db	4, 0AAh, 4, 0AAh, 4, 0AAh, 4, 0AAh, 4, 0AAh, 4, 0AAh, 4, 0AAh
	db	4, 0AAh, 4, 0AAh, 4, 0AAh, 4, 0AAh, 4, 0AAh, 4
	push	bp	;@36CBC
	mov	bp, sp	;@36CBD
	dec	sp	;@36CBF
	dec	sp	;@36CC0
	push	si	;@36CC1
	push	di	;@36CC2
	mov	al, 40h	;@36CC3
	push	ax	;@36CC5
	db	9Ah, 34h, 0, 0A8h, 3	; lcall 0x3a8, 0x34	;@36CC6
	push	ds	;@36CCB
	mov	ax, 69BAh	;@36CCC
	push	ax	;@36CCF
	mov	ax, 31h	;@36CD0
	push	ax	;@36CD3
	db	9Ah, 20h, 0, 40h, 3	; lcall 0x340, 0x20	;@36CD4
	mov	word ptr [bp-2], ax	;@36CD9
	mov	es, word ptr ds:[65CEh]	;@36CDC
	mov	word ptr es:[2], ax	;@36CE0
	mov	si, word ptr ds:[6124h]	;@36CE4
	jmp	short @@47	;@36CE8
@@46:	mov	es, word ptr ds:[65CEh]	;@36CEA
	mov	si, word ptr es:[si]	;@36CEE
@@47:	mov	es, word ptr ds:[65CEh]	;@36CF1
	mov	ax, word ptr es:[si+2]	;@36CF5
	cmp	ax, word ptr [bp-2]	;@36CF9
	jne	@@46	;@36CFC
	or	si, si	;@36CFE
	jne	@@48	;@36D00
	db	9Ah, 25h, 0, 28h, 3	; lcall 0x328, 0x25	;@36D02
	mov	si, ax	;@36D07
	mov	es, word ptr ds:[65CEh]	;@36D09
	mov	ax, word ptr [bp-2]	;@36D0D
	mov	word ptr es:[si+2], ax	;@36D10
	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@36D14
	mov	es, word ptr ds:[65CEh]	;@36D19
	mov	word ptr es:[si+4], ax	;@36D1D
	mov	word ptr es:[si+0Bh], 0	;@36D21
	mov	word ptr es:[si+6], 0	;@36D27
	mov	word ptr es:[si+8], 7FFFh	;@36D2D
@@48:	cmp	byte ptr ds:[65CAh], 0	;@36D33
	je	@@49	;@36D38
	mov	es, word ptr ds:[65CEh]	;@36D3A
	push	word ptr es:[si+4]	;@36D3E
	push	word ptr ds:[847Fh]	;@36D42
	push	word ptr ds:[8481h]	;@36D46
	push	word ptr ds:[847Fh]	;@36D4A
	push	word ptr ds:[8481h]	;@36D4E
	db	9Ah, 34h, 0, 90h, 4	; lcall 0x490, 0x34	;@36D52
	mov	di, ax	;@36D57
	mov	es, word ptr ds:[8870h]	;@36D59
	mov	ax, word ptr [bp+6]	;@36D5D
	mov	word ptr es:[di+8], ax	;@36D60
	or	word ptr es:[di+1Ch], 100h	;@36D64
	push	word ptr ds:[612Ah]	;@36D6A
	push	di	;@36D6E
	push	word ptr ds:[6102h]	;@36D6F
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@36D73
@@49:	pop	di	;@36D78
	pop	si	;@36D79
	mov	sp, bp	;@36D7A
	pop	bp	;@36D7C
	retf	2	;@36D7D
O088	ends
	end
