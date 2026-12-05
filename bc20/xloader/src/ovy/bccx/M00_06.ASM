	.286p
	public	OVR_IMAGE_SIZE
	public	__OvrPrepare
	public	HEAP_PROGRAM_DS
	public	OVR_READ_AT_OFFSET
	public	RH_DOS_DUP
	locals
S001F	segment at 1Fh
	org	146h
PM_00246	label	far
	org	29Bh
PM_0039B	label	far
	org	3A9h
PM_004A9	label	far
S001F	ends
S003F	segment at 3Fh
	org	1B83h
PM_025C3	label	far
	org	1B96h
PM_025D6	label	far
	org	1CF1h
PM_02731	label	far
	org	1D7Bh
PM_027BB	label	far
	org	1E8Ah
PM_028CA	label	far
	org	1EFEh
PM_0293E	label	far
	org	2090h
PM_02AD0	label	far
	org	2100h
PM_02B40	label	far
	org	22CBh
PM_02D0B	label	far
	org	22FEh
PM_02D3E	label	far
	org	25A2h
PM_02FE2	label	far
	org	2A85h
PM_034C5	label	far
	org	2DEEh
PM_0382E	label	far
	org	2E02h
PM_03842	label	far
	org	2EE9h
PM_03929	label	far
	org	2F99h
PM_039D9	label	far
	org	2FDEh
PM_03A1E	label	far
	org	3249h
PM_03C89	label	far
	org	40CEh
PM_04B0E	label	far
	org	422Bh
PM_04C6B	label	far
	org	425Eh
PM_04C9E	label	far
	org	4314h
PM_04D54	label	far
	org	437Ch
PM_04DBC	label	far
	org	47D8h
PM_05218	label	far
	org	47E6h
PM_05226	label	far
	org	47EDh
PM_0522D	label	far
	org	48FAh
PM_0533A	label	far
	org	4A3Fh
PM_0547F	label	far
	org	4A94h
PM_054D4	label	far
	org	4D9Fh
PM_057DF	label	far
	org	50B3h
PM_05AF3	label	far
	org	5129h
PM_05B69	label	far
S003F	ends

	extrn	GET_SELECTOR_BASE:near
	extrn	OVR_INIT_STUBS:near
	extrn	RH_DOS_CLOSE:near
	extrn	RH_DOS_OPEN:near
	extrn	RH_DOS_READ:near
	extrn	RH_DOS_SEEK:near
	extrn	SET_SELECTOR_BASE:near
	extrn	TOGGLE_DESCRIPTOR_LOCK:near
F00940	segment byte public 'CODE'
	assume	cs:F00940
RH_DOS_DUP:
RH_DOS_DUP:	push	bp	;@0521D
	mov	bp, sp	;@0521E
	mov	bx, word ptr [bp+4]	;@05220
	mov	ah, 45h	;@05223
	int	21h	;@05225
	jae	@@1	;@05227
	sbb	ax, ax	;@05229
@@1:	pop	bp	;@0522B
	ret	2	;@0522C
	db	017h, 003h	;@0522F
HEAP_PROGRAM_DS:	db	087h, 00Bh, 050h, 041h, 054h, 048h, 03Dh, 000h, 000h	;@05231
__OVRINIT:	push	bp	;@0523A
	mov	bp, sp	;@0523B
	sub	sp, 14h	;@0523D
	push	ds	;@05240
	mov	ds, word ptr cs:[48EFh]	;@05241
	push	si	;@05246
	push	di	;@05247
	cmp	word ptr ds:[1C2h], 0	;@05248
	je	@@1	;@0524D
	jmp	@@13	;@0524F
@@1:	cld	;@05252
	cmp	word ptr ds:[1B0h], 0	;@05253
	jne	@@2	;@05258
	jmp	@@13	;@0525A
@@2:	call	OVR_FIND_EXE_NAME	;@0525D
	jae	@@5	;@05260
	mov	ax, word ptr [bp+6]	;@05262
	or	ax, word ptr [bp+8]	;@05265
	jne	@@3	;@05268
	mov	word ptr [bp+6], 5E0h	;@0526A
	mov	word ptr [bp+8], 377h	;@0526F
@@3:	call	OVR_COPY_NAME	;@05274
	jae	@@5	;@05277
	call	OVR_CHECK_EXTENSION	;@05279
	jae	@@5	;@0527C
	mov	ax, 0FFFEh	;@0527E
	jmp	@@14	;@05281
@@4:	push	word ptr ds:[1C8h]	;@05284
	call	RH_DOS_CLOSE	;@05288
	mov	ax, 0FFFFh	;@0528B
	jmp	@@14	;@0528E
@@5:	mov	bx, ax	;@05291
	mov	word ptr ds:[1C8h], bx	;@05293
	mov	cx, 14h	;@05297
	call	OVR_READ_HEADER	;@0529A
	mov	cx, 0FFFDh	;@0529D
	jb	@@4	;@052A0
	xor	ax, ax	;@052A2
	xor	dx, dx	;@052A4
	cmp	word ptr [bp-14h], 5A4Dh	;@052A6
	je	@@7	;@052AB
	cmp	word ptr [bp-14h], 4F59h	;@052AD
	jne	@@6	;@052B2
	mov	ax, word ptr [bp-8]	;@052B4
	mov	dx, word ptr [bp-6]	;@052B7
	add	ax, word ptr [bp-4]	;@052BA
	adc	dx, word ptr [bp-2]	;@052BD
	jmp	short @@9	;@052C0
@@6:	mov	cx, 0FFFCh	;@052C2
	jmp	@@4	;@052C5
@@7:	mov	ax, word ptr [bp-10h]	;@052C7
	mov	cx, word ptr [bp-12h]	;@052CA
	jcxz	@@8	;@052CD
	dec	ax	;@052CF
@@8:	mov	dx, 200h	;@052D0
	mul	dx	;@052D3
	add	ax, cx	;@052D5
@@9:	push	dx	;@052D7
	push	ax	;@052D8
	push	word ptr ds:[1C8h]	;@052D9
	push	dx	;@052DD
	push	ax	;@052DE
	xor	ax, ax	;@052DF
	push	ax	;@052E1
	call	RH_DOS_SEEK	;@052E2
	mov	cx, 10h	;@052E5
	call	OVR_READ_HEADER	;@052E8
	pop	ax	;@052EB
	pop	dx	;@052EC
	mov	cx, 0FFFDh	;@052ED
	jb	@@4	;@052F0
	add	ax, 10h	;@052F2
	adc	dx, 0	;@052F5
	cmp	word ptr [bp-14h], 4246h	;@052F8
	mov	cx, 0FFFCh	;@052FD
	jne	@@4	;@05300
	cmp	word ptr [bp-12h], 564Fh	;@05302
	je	@@10	;@05307
	add	ax, word ptr [bp-10h]	;@05309
	adc	dx, word ptr [bp-0Eh]	;@0530C
	jmp	@@9	;@0530F
@@10:	mov	word ptr ds:[1B4h], ax	;@05311
	mov	word ptr ds:[1B6h], dx	;@05314
	mov	es, word ptr cs:[48F1h]	;@05318
	mov	ax, word ptr [bp-10h]	;@0531D
	mov	word ptr es:[71Eh], ax	;@05320
	mov	ax, word ptr [bp-0Eh]	;@05324
	mov	word ptr es:[720h], ax	;@05327
	push	word ptr ds:[1C8h]	;@0532B
	call	RH_DOS_CLOSE	;@0532F
	mov	word ptr ds:[1C8h], 0	;@05332
	call	far ptr PM_0547F	;@05338
	mov	ax, word ptr [bp+0Ch]	;@0533D
	mov	word ptr ds:[1C4h], ax	;@05340
	mov	ax, word ptr [bp+0Ah]	;@05343
	mov	word ptr ds:[1C6h], ax	;@05346
	call	OVR_SCAN_SEGMENTS	;@05349
	or	ax, ax	;@0534C
	jne	@@14	;@0534E
	mov	ax, 3	;@05350
	mul	word ptr ds:[1BAh]	;@05353
	push	dx	;@05357
	push	ax	;@05358
	mov	di, dx	;@05359
	mov	si, ax	;@0535B
	call	far ptr PM_02B40	;@0535D
	cmp	dx, di	;@05362
	jb	@@11	;@05364
	ja	@@12	;@05366
	cmp	ax, si	;@05368
	jae	@@12	;@0536A
@@11:	mov	ax, 0FFFFh	;@0536C
	jmp	short @@14	;@0536F
@@12:	call	OVR_INIT_STUBS	;@05371
@@13:	xor	ax, ax	;@05374
@@14:	pop	di	;@05376
	pop	si	;@05377
	pop	ds	;@05378
	mov	sp, bp	;@05379
	pop	bp	;@0537B
	retf	8	;@0537C
	push	bp	;@0537F
	mov	bp, sp	;@05380
	push	ds	;@05382
	mov	ds, word ptr cs:[48EFh]	;@05383
	mov	al, byte ptr ds:[1B1h]	;@05388
	mov	ah, 35h	;@0538B
	int	21h	;@0538D
	push	es	;@0538F
	push	bx	;@05390
	push	ds	;@05391
	mov	al, byte ptr ds:[1B1h]	;@05392
	mov	dx, word ptr ds:[102h]	;@05395
	mov	ds, word ptr ds:[104h]	;@05399
	mov	ah, 25h	;@0539D
	int	21h	;@0539F
	pop	ds	;@053A1
	pop	word ptr ds:[102h]	;@053A2
	pop	word ptr ds:[104h]	;@053A6
	cmp	word ptr ds:[1C8h], 0	;@053AA
	je	@@15	;@053AF
	push	word ptr ds:[1C8h]	;@053B1
	call	RH_DOS_CLOSE	;@053B5
	mov	word ptr ds:[1C8h], 0	;@053B8
	jmp	short @@16	;@053BE
@@15:	mov	ax, 317h	;@053C0
	push	ax	;@053C3
	mov	ax, 12Ah	;@053C4
	push	ax	;@053C7
	xor	ax, ax	;@053C8
	push	ax	;@053CA
	call	RH_DOS_OPEN	;@053CB
	mov	word ptr ds:[1C8h], ax	;@053CE
@@16:	pop	ds	;@053D1
	pop	bp	;@053D2
	retf	;@053D3
OVR_SHUTDOWN:	push	bp	;@053D4
	mov	bp, sp	;@053D5
	push	ds	;@053D7
	mov	ds, word ptr cs:[48EFh]	;@053D8
	cmp	word ptr ds:[1C8h], 0	;@053DD
	je	@@1	;@053E2
	call	far ptr PM_0547F	;@053E4
@@1:	pop	ds	;@053E9
	pop	bp	;@053EA
	retf	;@053EB
OVR_COPY_NAME:	push	ds	;@053EC
	nosmart
	lea	di, ds:[12Ah]	;@053ED
	smart
	push	ds	;@053F1
	pop	es	;@053F2
	call	COPY_FILE_NAME_12	;@053F3
	pop	ds	;@053F6
	ret	;@053F7
OVR_FIND_EXE_NAME:	mov	ah, 30h	;@053F8
	int	21h	;@053FA
	cmp	al, 3	;@053FC
	jb	@@4	;@053FE
	push	ds	;@05400
	mov	ax, 0B87h	;@05401
	mov	ds, ax	;@05404
	mov	ds, word ptr ds:[14h]	;@05406
	xor	si, si	;@0540A
	cld	;@0540C
@@1:	lodsb	;@0540D
	or	al, al	;@0540E
	jne	@@1	;@05410
	lodsb	;@05412
	or	al, al	;@05413
	jne	@@1	;@05415
	lodsw	;@05417
	nosmart
	lea	di, ds:[12Ah]	;@05418
	smart
	mov	ax, 317h	;@0541C
	mov	es, ax	;@0541F
	mov	bx, di	;@05421
@@2:	lodsb	;@05423
	stosb	;@05424
	or	al, al	;@05425
	je	@@3	;@05427
	cmp	al, 5Ch	;@05429
	jne	@@2	;@0542B
	mov	bx, di	;@0542D
	jmp	@@2	;@0542F
@@3:	mov	di, bx	;@05431
	call	COPY_FILE_NAME_12	;@05433
	pop	ds	;@05436
@@4:	ret	;@05437
OVR_CHECK_EXTENSION:	push	ds	;@05438
	mov	ax, 0B87h	;@05439
	mov	ds, ax	;@0543C
	mov	ds, word ptr ds:[14h]	;@0543E
	xor	si, si	;@05442
@@1:	mov	di, 48F3h	;@05444
	push	cs	;@05447
	pop	es	;@05448
	mov	cx, 5	;@05449
	cld	;@0544C
	repe cmpsb	;@0544D
	je	@@4	;@0544F
	dec	si	;@05451
@@2:	lodsb	;@05452
	or	al, al	;@05453
	jne	@@2	;@05455
	cmp	al, byte ptr [si]	;@05457
	jne	@@1	;@05459
@@3:	pop	ds	;@0545B
	stc	;@0545C
	ret	;@0545D
@@4:	cmp	byte ptr [si], 0	;@0545E
	je	@@3	;@05461
	nosmart
	lea	di, ds:[12Ah]	;@05463
	smart
	mov	ax, 317h	;@05467
	mov	es, ax	;@0546A
	xor	al, al	;@0546C
@@5:	mov	ah, al	;@0546E
	lodsb	;@05470
	or	al, al	;@05471
	je	@@6	;@05473
	cmp	al, 3Bh	;@05475
	je	@@7	;@05477
	stosb	;@05479
	jmp	@@5	;@0547A
@@6:	dec	si	;@0547C
@@7:	cmp	ah, 3Ah	;@0547D
	je	@@8	;@05480
	cmp	ah, 5Ch	;@05482
	je	@@8	;@05485
	mov	al, 5Ch	;@05487
	stosb	;@05489
@@8:	push	ds	;@0548A
	push	si	;@0548B
	call	COPY_FILE_NAME_12	;@0548C
	pop	si	;@0548F
	pop	ds	;@05490
	jb	@@4	;@05491
	pop	ds	;@05493
	ret	;@05494
COPY_FILE_NAME_12:	lds	si, dword ptr [bp+6]	;@05495
	mov	ax, ds	;@05498
	or	ax, si	;@0549A
	je	@@2	;@0549C
	mov	cx, 0Ch	;@0549E
@@1:	lodsb	;@054A1
	stosb	;@054A2
	or	al, al	;@054A3
	je	@@2	;@054A5
	loop	@@1	;@054A7
	sub	al, al	;@054A9
	stosb	;@054AB
@@2:	mov	ax, 317h	;@054AC
	push	ax	;@054AF
	mov	ax, 12Ah	;@054B0
	push	ax	;@054B3
	xor	ax, ax	;@054B4
	push	ax	;@054B6
	call	RH_DOS_OPEN	;@054B7
	ret	;@054BA
OVR_READ_HEADER:	push	word ptr ds:[1C8h]	;@054BB
	push	ss	;@054BF
	lea	ax, [bp-14h]	;@054C0
	push	ax	;@054C3
	push	cx	;@054C4
	call	RH_DOS_READ	;@054C5
	ret	;@054C8
OVR_SCAN_SEGMENTS:	mov	ax, 327h	;@054C9
	mov	es, ax	;@054CC
	xor	bx, bx	;@054CE
	xor	di, di	;@054D0
	nosmart
	lea	si, ds:[240h]	;@054D2
	smart
@@1:	test	word ptr [si+4], 2	;@054D6
	je	@@2	;@054DB
	cmp	word ptr [si+2], 0	;@054DD
	jne	@@3	;@054E1
@@2:	jmp	@@9	;@054E3
@@3:	mov	ax, word ptr [si]	;@054E6
	xor	ax, 8	;@054E8
	push	es	;@054EB
	mov	word ptr es:[12h], ax	;@054EC
	mov	es, ax	;@054F0
	cmp	byte ptr es:[1Ah], 0FFh	;@054F2
	jne	@@4	;@054F8
	push	es	;@054FA
	mov	ax, 0Eh	;@054FB
	push	ax	;@054FE
	push	word ptr es:[8]	;@054FF
	mov	ax, 3Fh	;@05504
	push	ax	;@05507
	mov	ax, 515Eh	;@05508
	push	ax	;@0550B
	call	far ptr PM_02AD0	;@0550C
	pop	es	;@05511
	mov	word ptr es:[12h], 0	;@05512
	jmp	@@9	;@05519
@@4:	pop	ax	;@0551C
	mov	word ptr es:[18h], 4EBBh	;@0551D
	mov	ax, word ptr ds:[1B4h]	;@05524
	mov	dx, word ptr ds:[1B6h]	;@05527
	add	word ptr es:[4], ax	;@0552B
	adc	word ptr es:[6], dx	;@05530
	mov	dx, word ptr es:[8]	;@05535
	add	dx, word ptr es:[0Ah]	;@0553A
	jae	@@5	;@0553F
	mov	dx, word ptr es:[8]	;@05541
	cmp	di, word ptr es:[0Ah]	;@05546
	jae	@@5	;@0554B
	mov	di, word ptr es:[0Ah]	;@0554D
@@5:	cmp	bx, dx	;@05552
	jae	@@6	;@05554
	mov	bx, dx	;@05556
@@6:	push	es	;@05558
	push	bx	;@05559
	push	es	;@0555A
	mov	ax, 0Eh	;@0555B
	push	ax	;@0555E
	push	dx	;@0555F
	mov	ax, 3Fh	;@05560
	push	ax	;@05563
	mov	ax, 515Eh	;@05564
	push	ax	;@05567
	call	far ptr PM_02AD0	;@05568
	pop	bx	;@0556D
	pop	es	;@0556E
	or	ax, ax	;@0556F
	je	@@7	;@05571
	mov	ax, 0F000h	;@05573
	jmp	far ptr PM_0039B	;@05576
@@7:	push	di	;@0557B
	push	bx	;@0557C
	mov	bx, word ptr es:[0Eh]	;@0557D
	mov	word ptr es:[10h], bx	;@05582
	cmp	word ptr ds:[128h], 0	;@05587
	jne	@@8	;@0558C
	mov	word ptr ds:[128h], bx	;@0558E
	mov	ax, 2	;@05592
	push	es	;@05595
	call	dword ptr ds:[120h]	;@05596
	pop	es	;@0559A
@@8:	call	OVR_PATCH_TRAPS	;@0559B
	mov	word ptr es:[10h], 0	;@0559E
	pop	bx	;@055A5
	pop	di	;@055A6
@@9:	add	si, 8	;@055A7
	cmp	si, 820h	;@055AA
	jae	@@10	;@055AE
	jmp	@@1	;@055B0
@@10:	xor	ax, ax	;@055B3
	add	bx, 2	;@055B5
	mov	word ptr ds:[1BAh], bx	;@055B8
	or	di, di	;@055BC
	je	@@11	;@055BE
	mov	ax, 317h	;@055C0
	push	ax	;@055C3
	mov	ax, 100h	;@055C4
	push	ax	;@055C7
	push	di	;@055C8
	call	far ptr PM_027BB	;@055C9
@@11:	ret	;@055CE
OVR_READ_AT_OFFSET:
OVR_READ_AT_OFFSET:	push	bp	;@055CF
	mov	bp, sp	;@055D0
	push	ds	;@055D2
	mov	ds, word ptr cs:[48EFh]	;@055D3
	push	si	;@055D8
	push	di	;@055D9
	mov	cx, word ptr [bp+0Ch]	;@055DA
	mov	word ptr ds:[1CCh], cx	;@055DD
	mov	ds, cx	;@055E1
	mov	si, word ptr ds:[4]	;@055E3
	mov	di, word ptr ds:[6]	;@055E7
	add	si, word ptr [bp+4]	;@055EB
	adc	di, word ptr [bp+6]	;@055EE
	xor	bx, bx	;@055F1
@@1:	mov	ds, cx	;@055F3
	mov	cx, word ptr ds:[12h]	;@055F5
	jcxz	@@2	;@055F9
	mov	es, cx	;@055FB
	mov	ax, word ptr es:[4]	;@055FD
	mov	dx, word ptr es:[6]	;@05601
	sub	ax, si	;@05606
	sbb	dx, di	;@05608
	jns	@@2	;@0560A
	mov	word ptr ds:[1Ch], cx	;@0560C
	mov	bx, ds	;@05610
	jmp	@@1	;@05612
@@2:	or	bx, bx	;@05614
	je	@@3	;@05616
	mov	si, word ptr ds:[4]	;@05618
	mov	di, word ptr ds:[6]	;@0561C
	mov	ds, bx	;@05620
	mov	word ptr ds:[1Ch], 0	;@05622
	mov	ds, word ptr cs:[48EFh]	;@05628
	mov	ax, word ptr [bp+8]	;@0562D
	mov	dx, word ptr [bp+0Ah]	;@05630
	mov	es, word ptr cs:[48F1h]	;@05633
	mov	bx, word ptr es:[70Eh]	;@05638
	call	SET_SELECTOR_BASE	;@0563D
	mov	ax, bx	;@05640
	mov	es, word ptr ds:[1CCh]	;@05642
	mov	dx, word ptr es:[4]	;@05646
	mov	cx, word ptr es:[6]	;@0564B
	sub	si, dx	;@05650
	sbb	di, cx	;@05652
	call	OVR_SEEK_AND_READ	;@05654
	jae	@@4	;@05657
@@3:	mov	ax, 0FFFFh	;@05659
	jmp	short @@5	;@0565C
@@4:	xor	ax, ax	;@0565E
@@5:	pop	di	;@05660
	pop	si	;@05661
	pop	ds	;@05662
	pop	bp	;@05663
	ret	0Ah	;@05664
__OvrPrepare:
OVR_PREPARE_SEGMENT:	push	ds	;@05667
	push	si	;@05668
	push	di	;@05669
	mov	ds, word ptr cs:[48EFh]	;@0566A
	mov	di, word ptr es:[0Eh]	;@0566F
	mov	word ptr es:[10h], di	;@05674
	push	es	;@05679
	mov	bx, di	;@0567A
	call	TOGGLE_DESCRIPTOR_LOCK	;@0567C
	pop	es	;@0567F
	mov	cx, word ptr es:[0Ah]	;@05680
	jcxz	@@1	;@05685
	push	es	;@05687
	push	cx	;@05688
	mov	si, word ptr es:[8]	;@05689
	mov	bx, di	;@0568E
	call	GET_SELECTOR_BASE	;@05690
	add	ax, si	;@05693
	adc	dx, 0	;@05695
	mov	es, word ptr cs:[48F1h]	;@05698
	mov	bx, word ptr es:[70Eh]	;@0569D
	call	SET_SELECTOR_BASE	;@056A2
	mov	ax, bx	;@056A5
	pop	cx	;@056A7
	pop	es	;@056A8
	xor	si, si	;@056A9
	call	OVR_RELOCATE	;@056AB
	jmp	short @@1	;@056AE
	db	0E8h, 85h, 0	;@056B0
@@1:	call	OVR_PATCH_TRAPS	;@056B3
	push	es	;@056B6
	mov	bx, word ptr es:[10h]	;@056B7
	call	TOGGLE_DESCRIPTOR_LOCK	;@056BC
	pop	es	;@056BF
	mov	ax, 0FFFFh	;@056C0
	mov	bx, ax	;@056C3
	mov	ds, word ptr cs:[48EFh]	;@056C5
	call	dword ptr ds:[120h]	;@056CA
	pop	di	;@056CE
	pop	si	;@056CF
	pop	ds	;@056D0
	ret	;@056D1
	db	0B1h, 4, 0D3h, 0E8h, 0D3h, 0CAh, 81h, 0E2h, 0, 0F0h, 0Bh, 0C2h	;@056D2
	db	0C3h
OVR_LOAD_OVERLAY_FAR:	push	ds	;@056DF
	mov	ax, 317h	;@056E0
	mov	ds, ax	;@056E3
	call	OVR_LOAD_SEGMENT	;@056E5
	pop	ds	;@056E8
	retf	;@056E9
OVR_SEEK_AND_READ:	push	ax	;@056EA
	push	word ptr ds:[1C8h]	;@056EB
	push	cx	;@056EF
	push	dx	;@056F0
	xor	ax, ax	;@056F1
	push	ax	;@056F3
	call	RH_DOS_SEEK	;@056F4
	mov	bx, word ptr ds:[1C8h]	;@056F7
	pop	ax	;@056FB
	push	ds	;@056FC
	mov	ds, ax	;@056FD
	jmp	short @@2	;@056FF
@@1:	push	bx	;@05701
	mov	bx, ds	;@05702
	push	es	;@05704
	call	GET_SELECTOR_BASE	;@05705
	add	ax, 0FFF0h	;@05708
	adc	dx, 0	;@0570B
	call	SET_SELECTOR_BASE	;@0570E
	mov	ds, bx	;@05711
	pop	es	;@05713
	pop	bx	;@05714
@@2:	mov	cx, 0FFF0h	;@05715
	or	di, di	;@05718
	jne	@@3	;@0571A
	mov	cx, si	;@0571C
@@3:	push	bx	;@0571E
	push	bx	;@0571F
	push	ds	;@05720
	xor	ax, ax	;@05721
	push	ax	;@05723
	push	cx	;@05724
	call	RH_DOS_READ	;@05725
	pop	bx	;@05728
	jb	@@4	;@05729
	sub	si, ax	;@0572B
	sbb	di, 0	;@0572D
	mov	ax, si	;@05730
	or	ax, di	;@05732
	jne	@@1	;@05734
@@4:	pop	ds	;@05736
	ret	;@05737
OVR_RELOCATE_LOADED:	push	ds	;@05738
	push	es	;@05739
	mov	si, word ptr es:[8]	;@0573A
	mov	ax, word ptr es:[10h]	;@0573F
	jmp	short OVR_RELOCATE_1	;@05743
OVR_RELOCATE:	push	ds	;@05745
	push	es	;@05746
OVR_RELOCATE_1:	mov	ds, ax	;@05747
	mov	es, word ptr es:[10h]	;@05749
	shr	cx, 1	;@0574E
	cld	;@05750
@@1:	lodsw	;@05751
	mov	bx, ax	;@05752
	mov	di, word ptr es:[bx]	;@05754
	push	ds	;@05757
	mov	ax, 377h	;@05758
	mov	ds, ax	;@0575B
	mov	ax, di	;@0575D
	and	di, -8	;@0575F
	mov	dx, word ptr [di]	;@05762
	test	ax, 4	;@05764
	je	@@2	;@05767
	mov	ds, dx	;@05769
	cmp	byte ptr ds:[0], 0CDh	;@0576B
	jne	@@2	;@05770
	mov	di, word ptr es:[bx-2]	;@05772
	cmp	byte ptr [di], 0EAh	;@05776
	jne	@@2	;@05779
	mov	ax, word ptr [di+1]	;@0577B
	mov	word ptr es:[bx-2], ax	;@0577E
	mov	dx, word ptr [di+3]	;@05782
	mov	word ptr es:[bx], dx	;@05785
	jmp	short @@3	;@05788
@@2:	mov	word ptr es:[bx], dx	;@0578A
	test	ax, 1	;@0578D
	je	@@3	;@05790
	call	@@4	;@05792
@@3:	pop	ds	;@05795
	loop	@@1	;@05796
	pop	es	;@05798
	pop	ds	;@05799
	ret	;@0579A
@@4:	push	cx	;@0579B
	mov	ds, dx	;@0579C
	mov	ah, byte ptr es:[bx-1]	;@0579E
	mov	al, ah	;@057A2
	and	ax, 0F807h	;@057A4
	cmp	ah, 0B8h	;@057A7
	jne	@@7	;@057AA
	mov	cx, ax	;@057AC
	mov	ah, byte ptr es:[bx+2]	;@057AE
	mov	al, ah	;@057B2
	and	ax, 0F807h	;@057B4
	cmp	ah, 50h	;@057B7
	jne	@@7	;@057BA
	cmp	al, cl	;@057BC
	jne	@@7	;@057BE
	mov	dx, ax	;@057C0
	mov	ah, byte ptr es:[bx+3]	;@057C2
	mov	al, ah	;@057C6
	and	ax, 0F807h	;@057C8
	cmp	cx, ax	;@057CB
	jne	@@7	;@057CD
	mov	ah, byte ptr es:[bx+6]	;@057CF
	mov	al, ah	;@057D3
	and	ax, 0F807h	;@057D5
	cmp	ax, dx	;@057D8
	jne	@@7	;@057DA
	mov	di, 20h	;@057DC
	mov	cx, word ptr ds:[0Ch]	;@057DF
	mov	ax, word ptr es:[bx+4]	;@057E3
@@5:	cmp	ax, word ptr [di+1]	;@057E7
	je	@@6	;@057EA
	add	di, 5	;@057EC
	loop	@@5	;@057EF
	jmp	short @@8	;@057F1
@@6:	mov	word ptr es:[bx+4], di	;@057F3
@@7:	pop	cx	;@057F7
	ret	;@057F8
@@8:	pop	cx	;@057F9
	ret	;@057FA
OVR_LOAD_SEGMENT:	mov	si, word ptr es:[8]	;@057FB
	xor	di, di	;@05800
	add	si, word ptr es:[0Ah]	;@05802
	adc	di, 0	;@05807
	mov	dx, word ptr es:[4]	;@0580A
	mov	cx, word ptr es:[6]	;@0580F
	mov	ax, word ptr es:[10h]	;@05814
	call	OVR_SEEK_AND_READ	;@05818
	jb	@@2	;@0581B
	mov	cx, word ptr es:[0Ah]	;@0581D
	jcxz	@@1	;@05822
	call	OVR_RELOCATE_LOADED	;@05824
@@1:	clc	;@05827
@@2:	ret	;@05828
	push	bp	;@05829
	mov	bp, sp	;@0582A
	test	bp, 1	;@0582C
	je	@@3	;@05830
	mov	ax, 0F001h	;@05832
	jmp	far ptr PM_0039B	;@05835
@@3:	push	ax	;@0583A
	push	bx	;@0583B
	push	cx	;@0583C
	push	dx	;@0583D
	push	si	;@0583E
	push	di	;@0583F
	push	ds	;@05840
	push	es	;@05841
	mov	ax, 317h	;@05842
	mov	ds, ax	;@05845
	sti	;@05847
	les	bx, dword ptr [bp+2]	;@05848
	push	word ptr es:[bx]	;@0584B
	sub	word ptr [bp+2], 2	;@0584E
	jne	@@4	;@05852
	call	OVR_ALIAS_LOADED	;@05854
	jmp	short @@5	;@05857
@@4:	add	bp, 6	;@05859
	mov	ax, word ptr [bp]	;@0585C
	xchg	word ptr [bp-6], ax	;@0585F
	mov	word ptr [bp], ax	;@05862
	call	OVR_ALIAS_LOADED	;@05865
	mov	ax, word ptr [bp]	;@05868
	xchg	word ptr [bp-6], ax	;@0586B
	mov	word ptr [bp], ax	;@0586E
@@5:	pop	bx	;@05871
	mov	al, byte ptr es:[1Ah]	;@05872
	and	al, 8	;@05876
	and	byte ptr es:[1Ah], 0F7h	;@05878
	cbw	;@0587E
	mov	ds, word ptr cs:[48EFh]	;@0587F
	call	dword ptr ds:[120h]	;@05884
	pop	es	;@05888
	pop	ds	;@05889
	pop	di	;@0588A
	pop	si	;@0588B
	pop	dx	;@0588C
	pop	cx	;@0588D
	pop	bx	;@0588E
	pop	ax	;@0588F
	pop	bp	;@05890
	iret	;@05891
OVR_ALIAS_LOADED:	mov	ax, es	;@05892
	xor	ax, 8	;@05894
	mov	es, ax	;@05897
	cmp	word ptr es:[10h], 0	;@05899
	je	@@1	;@0589F
	jmp	short @@2	;@058A1
@@1:	or	byte ptr es:[1Ah], 8	;@058A3
@@2:	push	es	;@058A9
	push	es	;@058AA
	mov	ax, 0Eh	;@058AB
	push	ax	;@058AE
	call	far ptr PM_05226	;@058AF
	pop	es	;@058B4
	or	ax, ax	;@058B5
	jne	@@3	;@058B7
	mov	ax, word ptr es:[0Eh]	;@058B9
	mov	word ptr es:[10h], ax	;@058BD
	call	OVR_PATCH_TRAPS	;@058C1
	ret	;@058C4
@@3:	mov	ax, 0F004h	;@058C5
	jmp	far ptr PM_0039B	;@058C8
OVR_PRELOAD_SEGMENT:	push	bp	;@058CD
	mov	bp, sp	;@058CE
	push	ds	;@058D0
	mov	ds, word ptr cs:[48EFh]	;@058D1
	push	si	;@058D6
	push	di	;@058D7
	mov	es, word ptr [bp+6]	;@058D8
	cmp	word ptr es:[10h], 0	;@058DB
	je	@@1	;@058E1
	cmp	word ptr es:[0Eh], 1000h	;@058E3
	jae	@@2	;@058EA
@@1:	call	OVR_ALIAS_LOADED	;@058EC
	mov	bx, 0FFFFh	;@058EF
	mov	al, byte ptr es:[1Ah]	;@058F2
	and	al, 8	;@058F6
	and	byte ptr es:[1Ah], 0F7h	;@058F8
	cbw	;@058FE
	mov	ds, word ptr cs:[48EFh]	;@058FF
	call	dword ptr ds:[120h]	;@05904
@@2:	pop	di	;@05908
	pop	si	;@05909
	pop	ds	;@0590A
	pop	bp	;@0590B
	retf	2	;@0590C
OVR_PATCH_TRAPS:	cmp	word ptr es:[0Ch], 0	;@0590F
	jne	@@1	;@05915
	ret	;@05917
@@1:	cmp	byte ptr es:[20h], 0EAh	;@05918
	je	@@4	;@0591E
	mov	cx, word ptr es:[2]	;@05920
	jcxz	@@2	;@05925
	mov	ax, word ptr es:[10h]	;@05927
	mov	dx, es	;@0592B
	call	@@5	;@0592D
@@2:	mov	bx, word ptr es:[10h]	;@05930
	mov	cx, word ptr es:[0Ch]	;@05935
	mov	di, 20h	;@0593A
	cld	;@0593D
@@3:	mov	dx, word ptr es:[di+2]	;@0593E
	mov	al, 0EAh	;@05942
	stosb	;@05944
	mov	ax, dx	;@05945
	stosw	;@05947
	mov	ax, bx	;@05948
	stosw	;@0594A
	loop	@@3	;@0594B
@@4:	ret	;@0594D
	db	26h, 80h, 3Eh, 20h, 0, 0CDh, 74h, 2Ah, 8Ch, 0C0h, 26h, 8Bh, 16h	;@0594E
	db	10h, 0, 33h, 0C9h, 0E8h, 1Fh, 0, 26h, 89h, 0Eh, 2, 0, 26h, 8Bh
	db	0Eh, 0Ch, 0, 0BFh, 20h, 0, 0FCh, 26h, 8Bh, 55h, 1, 0A1h, 0B0h
	db	1, 0ABh, 8Bh, 0C2h, 0ABh, 32h, 0C0h, 0AAh, 0E2h, 0F0h, 0C3h
@@5:	call	@@7	;@05981
	or	bx, bx	;@05984
	je	@@6	;@05986
	xchg	word ptr ss:[bx+2], cx	;@05988
@@6:	ret	;@0598C
@@7:	xor	bx, bx	;@0598D
	push	cx	;@0598F
	push	bp	;@05990
	jmp	short @@9	;@05991
@@8:	shl	cx, 1	;@05993
	mov	bp, cx	;@05995
@@9:	mov	cx, word ptr [bp]	;@05997
	shr	cx, 1	;@0599A
	je	@@10	;@0599C
	jb	@@8	;@0599E
	cmp	dx, word ptr [bp+4]	;@059A0
	jne	@@8	;@059A3
	mov	word ptr [bp+4], ax	;@059A5
	or	bx, bx	;@059A8
	jne	@@8	;@059AA
	mov	bx, bp	;@059AC
	jmp	@@8	;@059AE
@@10:	pop	bp	;@059B0
	pop	cx	;@059B1
	ret	;@059B2
	db	0A1h, 0CCh, 1, 0Bh, 0C0h, 74h, 0Ch, 8Eh, 0C0h, 26h, 0A1h, 10h	;@059B3
	db	0, 2Bh, 6, 0C0h, 1, 73h, 8, 0A1h, 0C6h, 1, 2Bh, 6, 0C0h, 1, 0F9h
	db	0C3h, 26h, 0A1h, 8, 0, 5, 11h, 0, 0B1h, 4, 0D3h, 0E8h, 0C3h, 0B1h
	db	4, 26h, 0A1h, 8, 0, 5, 11h, 0, 0D3h, 0E8h, 26h, 8Bh, 16h, 0Ah
	db	0, 83h, 0C2h, 0Fh, 0D3h, 0EAh, 3, 0D0h, 0C3h, 1Eh, 6, 2Eh, 8Eh
	db	1Eh, 0F1h, 48h, 3Bh, 6, 0C2h, '`r<;', 6, 0BEh, '`s6.', 8Eh, 1Eh
	db	0EFh, 48h, 0EBh, 11h, 2Eh, 8Eh, 1Eh, 0EFh, 48h, 3Bh, 6, 0C4h, 1
	db	'r$;', 6, 0C6h, 1, 73h, 1Eh, 50h, 50h, 9Ah, 'I2?', 0, 58h, 8Eh
	db	0C2h, 8Bh, 1Eh, 0B0h, 1, 26h, 3Bh, 1Eh, 0, 0, 75h, 9, 26h, 3Bh
	db	6, 10h, 0, 8Ch, 0C0h, 74h, 3, 33h, 0C0h, 0F9h, 7, 1Fh, 0CBh
C45_SETJUMP:	push	bp	;@05A42
	mov	bp, sp	;@05A43
	push	di	;@05A45
	push	di	;@05A46
	les	di, dword ptr [bp+6]	;@05A47
	cld	;@05A4A
	mov	ax, bp	;@05A4B
	stosw	;@05A4D
	mov	ax, word ptr [bp]	;@05A4E
	stosw	;@05A51
	mov	ax, word ptr [bp+2]	;@05A52
	stosw	;@05A55
	mov	ax, word ptr [bp+4]	;@05A56
	stosw	;@05A59
	pop	ax	;@05A5A
	stosw	;@05A5B
	mov	ax, ds	;@05A5C
	stosw	;@05A5E
	mov	ax, si	;@05A5F
	stosw	;@05A61
	xor	ax, ax	;@05A62
	pop	di	;@05A64
	pop	bp	;@05A65
	retf	4	;@05A66
	push	bp	;@05A69
	mov	bp, sp	;@05A6A
	mov	di, word ptr [bp+6]	;@05A6C
	les	si, dword ptr [bp+8]	;@05A6F
	cld	;@05A72
	lods	word ptr es:[si]	;@05A73
	xchg	ax, bp	;@05A75
	lods	word ptr es:[si]	;@05A76
	mov	word ptr [bp], ax	;@05A78
	lods	word ptr es:[si]	;@05A7B
	mov	word ptr [bp+2], ax	;@05A7D
	lods	word ptr es:[si]	;@05A80
	mov	word ptr [bp+4], ax	;@05A82
	mov	dx, di	;@05A85
	lods	word ptr es:[si]	;@05A87
	xchg	ax, di	;@05A89
	lods	word ptr es:[si]	;@05A8A
	mov	ds, ax	;@05A8C
	lods	word ptr es:[si]	;@05A8E
	xchg	ax, si	;@05A90
	cmp	dx, 1	;@05A91
	adc	dx, 0	;@05A94
	xchg	ax, dx	;@05A97
	mov	sp, bp	;@05A98
	pop	bp	;@05A9A
	retf	4	;@05A9B
	push	bp	;@05A9E
	mov	bp, sp	;@05A9F
	sub	sp, 2	;@05AA1
	push	ds	;@05AA4
	mov	ds, word ptr cs:[48EFh]	;@05AA5
	push	si	;@05AAA
	push	di	;@05AAB
	mov	es, word ptr [bp+0Ah]	;@05AAC
	mov	bx, word ptr [bp+0Ch]	;@05AAF
	dec	bx	;@05AB2
	shl	bx, 1	;@05AB3
	call	word ptr [bx+106h]	;@05AB5
	pop	di	;@05AB9
	pop	si	;@05ABA
	xor	ax, ax	;@05ABB
	pop	ds	;@05ABD
	mov	sp, bp	;@05ABE
	pop	bp	;@05AC0
	retf	8	;@05AC1
	db	26h, 0A1h, 0Eh, 0, 26h, 0A3h, 10h, 0, 0FFh, 36h, 0C8h, 1, 26h	;@05AC4
	db	0FFh, 36h, 6, 0, 26h, 0FFh, 36h, 4, 0, 33h, 0C0h, 50h, 0E8h, 3
	db	0F7h, 26h, 8Bh, 0Eh, 8, 0, 26h, 3, 0Eh, 0Ah, 0, 73h, 5, 26h, 8Bh
	db	0Eh, 8, 0, 9Ch, 0FFh, 36h, 0C8h, 1, 26h, 8Bh, 1Eh, 10h, 0, 53h
	db	6, 0E8h, 0AEh, 0E1h, 7, 33h, 0C0h, 50h, 51h, 0E8h, 0A7h, 0F6h
	db	'rD&', 8Bh, 0Eh, 0Ah, 0, 9Dh, 0E3h, 33h, 72h, 14h, 0E8h, 21h, 0FCh
	db	6, 6, 0B8h, 0Eh, 0, 50h, 26h, 0FFh, 36h, 8, 0, 0E8h, 0D9h, 0C2h
	db	7, 0EBh, 1Dh, 0FFh, 36h, 0C8h, 1, 0FFh, 36h, 0, 1, 33h, 0C0h, 50h
	db	26h, 0FFh, 36h, 0Ah, 0, 0E8h, 74h, 0F6h, 72h, 11h, 0A1h, 0, 1
	db	33h, 0F6h, 0E8h, 0, 0FCh, 26h, 8Bh, 1Eh, 10h, 0, 0E8h, 61h, 0E1h
	db	0C3h, 0B8h, 2, 0F0h, 0EAh, 9Bh, 2, 1Fh, 0, 83h, 7Eh, 6, 0, 74h
	db	9, 6, 0B8h, 1, 0, 0FFh, 1Eh, 20h, 1, 7, 26h, 0C7h, 6, 10h, 0, 0
	db	0, 0C3h, 26h, 0A1h, 0Eh, 0, 26h, 0A3h, 10h, 0, 0C3h, 8Bh, 46h
	db	6, 26h, 80h, 3Eh, 20h, 0, 0CDh, 74h, 17h, 26h, 8Bh, 16h, 10h, 0
	db	0E8h, 4, 0FEh, 26h, 8Bh, 0Eh, 0Ch, 0, 0BFh, 23h, 0, 0FCh, 0ABh
	db	83h, 0C7h, 3, 0E2h, 0FAh, 26h, 0A3h, 10h, 0, 0C3h
OVR_IMAGE_SIZE:
OVR_IMAGE_SIZE:	push	bp	;@05B9D
	mov	bp, sp	;@05B9E
	mov	es, word ptr [bp+6]	;@05BA0
	mov	ax, word ptr es:[8]	;@05BA3
	add	ax, word ptr es:[0Ah]	;@05BA7
	jae	@@1	;@05BAC
	mov	ax, word ptr es:[8]	;@05BAE
@@1:	pop	bp	;@05BB2
	ret	4	;@05BB3
F00940	ends
F05BB0	segment byte public 'CODE'
	assume	cs:F05BB0
F05BB0	ends
	end