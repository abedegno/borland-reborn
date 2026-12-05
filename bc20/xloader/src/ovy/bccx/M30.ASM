	.286p
	locals
S0000	segment at 0
	org	36Ch
PM_0036C	label	far
	org	3E3h
PM_003E3	label	far
S0000	ends
S0020	segment at 20h
	org	10Dh
PM_0061D	label	far
S0020	ends
S0030	segment at 30h
	org	53h
PM_00A93	label	far
	org	74h
PM_00AB4	label	far
S0030	ends
S0040	segment at 40h
	org	6
PM_05CB6_40	label	far
S0040	ends
S0120	segment at 120h
	org	4
PM_0A764	label	far
S0120	ends
S0160	segment at 160h
	org	4
PM_0AAA4	label	far
S0160	ends
S0358	segment at 358h
	org	2Fh
PM_0B70F_358	label	far
	org	39h
PM_0B719_358	label	far
	org	52h
PM_0B732	label	far
S0358	ends
S0370	segment at 370h
	org	25h
PM_0B755	label	far
S0370	ends
S03E0	segment at 3E0h
	org	2Fh
PM_0BF8F	label	far
S03E0	ends
S0480	segment at 480h
	org	2Ah
PM_STRIP_CV_QUALIFIERS	label	far
	org	48h
PM_0C208	label	far
S0480	ends
S0488	segment at 488h
	org	20h
PM_PARSE_FUNCTION_DECLARATOR	label	far
	org	2Fh
PM_NEW_RECORD_TYPE_488	label	far
S0488	ends
S0490	segment at 490h
	org	34h
PM_0C2F4	label	far
	org	4Dh
PM_0C30D	label	far
	org	57h
PM_0C317	label	far
	org	61h
PM_0C321	label	far
S0490	ends
S0498	segment at 498h
	org	20h
PM_0C2E0_498	label	far
	org	25h
PM_0C2E5_498	label	far
	org	2Ah
PM_0C2EA_498	label	far
S0498	ends
S04C0	segment at 4C0h
	org	20h
PM_MAKE_MEMBER_POINTER_4C0	label	far
	org	25h
PM_MAKE_INITIALIZED_TEMP_4C0	label	far
S04C0	ends
S04C8	segment at 4C8h
	org	25h
PM_MAKE_INITIALIZED_TEMP	label	far
	org	57h
PM_0C3F7	label	far
S04C8	ends
S04D0	segment at 4D0h
	org	20h
PM_0C400	label	far
S04D0	ends
S04D8	segment at 4D8h
	org	2Ah
PM_0C40A	label	far
	org	2Fh
PM_0C40F	label	far
	org	34h
PM_0C414	label	far
	org	48h
PM_0C428	label	far
S04D8	ends
S04E0	segment at 4E0h
	org	20h
PM_0C440	label	far
	org	25h
PM_0C445	label	far
	org	2Ah
PM_0C44A	label	far
S04E0	ends
S04E8	segment at 4E8h
	org	2Fh
PM_0C44F	label	far
S04E8	ends
S04F0	segment at 4F0h
	org	2Fh
PM_0C49F	label	far
S04F0	ends
S04F8	segment at 4F8h
	org	20h
PM_0C490	label	far
	org	25h
PM_0C495	label	far
	org	2Fh
PM_0C49F_4F8	label	far
	org	34h
PM_0C4A4	label	far
	org	39h
PM_0C4A9	label	far
S04F8	ends
S0508	segment at 508h
	org	5Ch
PM_0C4FC	label	far
S0508	ends
S0510	segment at 510h
	org	20h
PM_STREAM_GET_TOKEN	label	far
S0510	ends
S0558	segment at 558h
	org	2Fh
PM_0C5FF	label	far
	org	34h
PM_0C604	label	far
S0558	ends
S0560	segment at 560h
	org	20h
PM_FORMAT_SPECIAL_MEMBER	label	far
S0560	ends
S0568	segment at 568h
	org	20h
PM_FORMAT_SPECIAL_MEMBER_568	label	far
S0568	ends
S05A0	segment at 5A0h
	org	25h
PM_0C755	label	far
	org	34h
PM_0C764	label	far
S05A0	ends

G681A1	segment byte public 'CODE'
	db	0EDh, 3, 0BEh, 3, 96h, 3, 49h, 3, 39h, 3, 0B4h, 2, 0F2h, 1, 2	;@681A1
	db	1, 0C4h, 0, 18h, 0, 0F6h, 7, 0E3h, 7, 0DBh, 7, 2Ah, 7, 15h, 7
	db	2, 7, 0DDh, 6, 0CAh, 6, 0AEh, 6, 9Ah, 6, 88h, 6, 70h, 6, 4Dh, 6
	db	0E4h, 4, 0BCh, 4, 98h, 4, 86h, 4, 77h, 4, 61h, 4, 4Fh, 4, 27h
	db	4, 15h, 4, 99h, 0Bh, 84h, 0Bh, 5Bh, 0Bh, 0F0h, 0Ah, 0B5h, 0Ah
	db	89h, 0Ah, 3Dh, 0Ah, 0CDh, 9, 0C7h, 9, 8Ah, 9, 6Fh, 9, 57h, 9, 48h
	db	9, 43h, 9, 3Ah, 9, 0Fh, 9, 0F4h, 8, 0C5h, 8, 0C0h, 8, 0B7h, 8
	db	0B1h, 8, 0A2h, 8, 77h, 8, 5Ch, 8, 2Dh, 8, 28h, 8, 1Ch, 8, 0ADh
	db	0Fh, 8, 0Fh, 0FDh, 0Eh, 0E1h, 0Eh, 0C9h, 0Eh, 0C4h, 0Eh, 0A2h
	db	0Eh, 81h, 0Eh, 49h, 0Eh, 18h, 0Eh, 3, 0Eh, 37h, 0Dh, 0EBh, 0Ch
	db	82h, 0Ch, 7Ch, 0Ch, 4Dh, 0Ch, 38h, 0Ch, 10h, 0Ch, 0FAh, 13h, 0F2h
	db	13h, 0E2h, 13h, 0B5h, 13h, 99h, 13h, 0BDh, 11h, 0E8h, 10h, 0D6h
	db	10h, 97h, 10h, 46h, 10h, 2Ah, 10h, 0FEh, 17h, 0F0h, 17h, 11h, 17h
	db	0F4h, 16h, 0EEh, 16h, 0D5h, 16h, 0C3h, 16h, 0A0h, 16h, 8Eh, 16h
	db	6Dh, 16h, 2Eh, 16h, 10h, 16h, 0Ah, 16h, 0ECh, 15h, 94h, 15h, 84h
	db	15h, 59h, 15h, 54h, 15h, 3Ch, 15h, 23h, 15h, 10h, 15h, 0F6h, 14h
	db	0E3h, 14h, 0CFh, 14h, 0ABh, 14h, 5Ah, 14h, 55h, 14h, 3Bh, 14h
	db	28h, 14h, 13h, 14h, 0EDh, 1Bh, 0C6h, 1Bh, 0B4h, 1Bh, 0A2h, 1Bh
	db	90h, 1Bh, 6Ch, 1Bh, 4Dh, 1Bh, 3Bh, 1Bh, 26h, 1Bh, 7, 1Bh, 0F8h
	db	1Ah, 0EFh, 1Ah, 0D4h, 1Ah, 0C2h, 1Ah, 0ADh, 1Ah, 98h, 1Ah, 83h
	db	1Ah, 74h, 1Ah, 6Bh, 1Ah, 44h, 1Ah, 0B3h, 19h, 63h, 19h, 54h, 19h
	db	4Eh, 19h, 3Ah, 19h, 20h, 19h, 1Ah, 19h, 6, 19h, 0B9h, 18h, 0B3h
	db	18h, 27h, 18h, 0BFh, 1Fh, 8Bh, 1Fh, 70h, 1Fh, 5Bh, 1Fh, 0DEh, 1Eh
	db	0CCh, 1Eh, 0A2h, 1Eh, 90h, 1Eh, 7Eh, 1Eh, 57h, 1Eh, 45h, 1Eh, 33h
	db	1Eh, 21h, 1Eh, 0FDh, 1Dh, 0DEh, 1Dh, 0CCh, 1Dh, 0B7h, 1Dh, 98h
	db	1Dh, 89h, 1Dh, 80h, 1Dh, 65h, 1Dh, 53h, 1Dh, 3Eh, 1Dh, 29h, 1Dh
	db	14h, 1Dh, 5, 1Dh, 0F7h, 1Ch, 0D5h, 1Ch, 4Dh, 1Ch, 3Bh, 1Ch, 11h
	db	1Ch, 0FFh, 1Bh, '>")"', 17h, 22h, 8, '"l!G!', 0Fh, 21h, 0FAh, 20h
	db	0D4h, 20h, 0C5h, 20h, 7Fh, ' j U ', 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G681A1	ends

O149	segment para public 'CODE'
	assume	cs:O149
BYTE_POOL_LENGTH_O149:	push	bp	;@68340
	mov	bp, sp	;@68341
	mov	ax, word ptr ds:[88D0h]	;@68343
	pop	bp	;@68346
	retf	;@68347
EMIT_VALUE_O149:	push	bp	;@68348
	mov	bp, sp	;@68349
	push	si	;@6834B
	push	ds	;@6834C
	mov	ax, 88CCh	;@6834D
	push	ax	;@68350
	mov	ax, 1	;@68351
	push	ax	;@68354
	call	far ptr PM_0BF8F	;@68355
	mov	si, ax	;@6835A
	mov	es, word ptr ds:[88CCh]	;@6835C
	mov	al, byte ptr [bp+6]	;@68360
	mov	byte ptr es:[si], al	;@68363
	pop	si	;@68366
	pop	bp	;@68367
	retf	2	;@68368
MERGE_DUPLICATE_BYTES_O149:	push	bp	;@6836B
	mov	bp, sp	;@6836C
	sub	sp, 6	;@6836E
	push	si	;@68371
	push	di	;@68372
	mov	ax, word ptr ds:[88D0h]	;@68373
	sub	ax, word ptr [bp+6]	;@68376
	mov	word ptr [bp-2], ax	;@68379
	mov	ax, word ptr [bp+6]	;@6837C
	cmp	ax, word ptr [bp-2]	;@6837F
	jb	@@1	;@68382
	cmp	word ptr [bp-2], 0	;@68384
	jne	@@2	;@68388
@@1:	jmp	@@6	;@6838A
@@2:	dec	word ptr [bp-2]	;@6838D
	mov	ax, word ptr [bp+6]	;@68390
	sub	ax, word ptr [bp-2]	;@68393
	mov	word ptr [bp-4], ax	;@68396
	push	ds	;@68399
	cld	;@6839A
	mov	es, word ptr ds:[88CCh]	;@6839B
	xor	di, di	;@6839F
	mov	si, word ptr [bp+6]	;@683A1
	mov	ds, word ptr ds:[88CCh]	;@683A4
	mov	cx, word ptr [bp-4]	;@683A8
	lodsb	;@683AB
@@3:	repne scasb	;@683AC
	jne	@@5	;@683AE
	mov	dx, cx	;@683B0
	mov	cx, word ptr [bp-2]	;@683B2
	jcxz	@@4	;@683B5
	mov	bx, di	;@683B7
	push	si	;@683B9
	repe cmpsb	;@683BA
	pop	si	;@683BC
	mov	di, bx	;@683BD
	mov	cx, dx	;@683BF
	jne	@@3	;@683C1
@@4:	dec	di	;@683C3
	mov	word ptr [bp-6], di	;@683C4
	pop	ds	;@683C7
	mov	word ptr ds:[88D2h], 0	;@683C8
	mov	ax, word ptr [bp+6]	;@683CE
	mov	word ptr ds:[88D0h], ax	;@683D1
	mov	ax, word ptr [bp-6]	;@683D4
	jmp	short @@7	;@683D7
@@5:	pop	ds	;@683D9
@@6:	mov	ax, word ptr [bp+6]	;@683DA
@@7:	pop	di	;@683DD
	pop	si	;@683DE
	mov	sp, bp	;@683DF
	pop	bp	;@683E1
	retf	2	;@683E2
O149	ends

G683E5	segment byte public 'CODE'
	db	18h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@683E5
	db	0, 0, 0, 0, 0, 0
G683E5	ends

O151	segment para public 'CODE'
	assume	cs:O151
GENERATE_FUNCTION_CODE_O151:	push	bp	;@68400
	mov	bp, sp	;@68401
	dec	sp	;@68403
	dec	sp	;@68404
	push	si	;@68405
	nop	;@68406
	push	cs	;@68407
	call	BACKEND_NOOP_HOOK_O151	;@68408
	cmp	byte ptr ds:[1723h], 0	;@6840B
	je	@@1	;@68410
	call	far ptr PM_0C5FF	;@68412
	call	far ptr PM_0C604	;@68417
@@1:	call	far ptr PM_MAKE_INITIALIZED_TEMP	;@6841C
	nop	;@68421
	push	cs	;@68422
	call	LOWER_SWITCHES_O151	;@68423
	cmp	byte ptr ds:[1723h], 0	;@68426
	je	@@2	;@6842B
	call	far ptr PM_0C40A	;@6842D
@@2:	call	far ptr PM_0C400	;@68432
	cmp	byte ptr ds:[1727h], 0	;@68437
	je	@@3	;@6843C
	call	far ptr PM_0C40F	;@6843E
	mov	word ptr [bp-2], ax	;@68443
	call	far ptr PM_0C440	;@68446
	push	word ptr [bp-2]	;@6844B
	call	far ptr PM_0C414	;@6844E
@@3:	call	far ptr PM_0C428	;@68453
	mov	ax, 1	;@68458
	push	ax	;@6845B
	call	far ptr PM_0C44F	;@6845C
	cmp	byte ptr ds:[1727h], 0	;@68461
	je	@@4	;@68466
	call	far ptr PM_0C440	;@68468
@@4:	call	far ptr PM_0C49F	;@6846D
	cmp	byte ptr ds:[1723h], 0	;@68472
	je	@@5	;@68477
	call	far ptr PM_FORMAT_SPECIAL_MEMBER	;@68479
	call	far ptr PM_FORMAT_SPECIAL_MEMBER_568	;@6847E
@@5:	cmp	word ptr ds:[8908h], 0	;@68483
	je	@@10	;@68488
	xor	si, si	;@6848A
	cmp	byte ptr ds:[1796h], 1	;@6848C
	je	@@6	;@68491
	cmp	byte ptr ds:[1796h], 2	;@68493
	je	@@6	;@68498
	cmp	byte ptr ds:[1796h], 4	;@6849A
	jne	@@7	;@6849F
@@6:	test	word ptr ds:[890Fh], 1	;@684A1
	je	@@9	;@684A7
	mov	si, 0FFFEh	;@684A9
	jmp	short @@9	;@684AC
@@7:	cmp	byte ptr ds:[1796h], 3	;@684AE
	je	@@8	;@684B3
	cmp	byte ptr ds:[1796h], 5	;@684B5
	jne	@@9	;@684BA
@@8:	test	word ptr ds:[890Fh], 80h	;@684BC
	je	@@9	;@684C2
	mov	si, 0FFFEh	;@684C4
@@9:	push	word ptr ds:[8908h]	;@684C7
	push	si	;@684CB
	xor	ax, ax	;@684CC
	push	ax	;@684CE
	call	far ptr PM_0C49F_4F8	;@684CF
	push	word ptr ds:[8908h]	;@684D4
	mov	ax, word ptr ds:[8902h]	;@684D8
	neg	ax	;@684DB
	push	ax	;@684DD
	mov	ax, 1	;@684DE
	push	ax	;@684E1
	call	far ptr PM_0C49F_4F8	;@684E2
	add	word ptr ds:[8902h], si	;@684E7
	call	far ptr PM_0C4A9	;@684EB
@@10:	call	far ptr PM_0C490	;@684F0
	call	far ptr PM_STREAM_GET_TOKEN	;@684F5
	push	word ptr [bp+8]	;@684FA
	push	word ptr [bp+6]	;@684FD
	call	far ptr PM_0C495	;@68500
	call	far ptr PM_MAKE_MEMBER_POINTER_4C0	;@68505
	call	far ptr PM_0C3F7	;@6850A
	call	far ptr PM_0C445	;@6850F
	call	far ptr PM_0C4A4	;@68514
	pop	si	;@68519
	mov	sp, bp	;@6851A
	pop	bp	;@6851C
	retf	4	;@6851D
BACKEND_NOOP_HOOK_O151:	push	bp	;@68520
	mov	bp, sp	;@68521
	pop	bp	;@68523
	retf	;@68524
LOWER_SWITCHES_O151:	push	bp	;@68525
	mov	bp, sp	;@68526
	push	si	;@68528
	push	di	;@68529
	mov	word ptr ds:[8D36h], 0	;@6852A
	mov	si, word ptr ds:[88FCh]	;@68530
	jmp	short @@3	;@68534
@@1:	mov	es, word ptr ds:[8870h]	;@68536
	mov	di, word ptr es:[si+0Ch]	;@6853A
	cmp	word ptr es:[si], 4	;@6853E
	jne	@@2	;@68542
	push	si	;@68544
	call	far ptr PM_MAKE_INITIALIZED_TEMP_4C0	;@68545
@@2:	mov	si, di	;@6854A
@@3:	or	si, si	;@6854C
	jne	@@1	;@6854E
	pop	di	;@68550
	pop	si	;@68551
	pop	bp	;@68552
	retf	;@68553
O151	ends

G68554	segment byte public 'CODE'
	db	17h, 1, 12h, 1, 0Dh, 1, 8, 1, 3, 1, 0F8h, 0, 0F3h, 0, 0EEh, 0	;@68554
	db	0E5h, 0, 0D2h, 0, 81h, 0, 7Ch, 0, 70h, 0, 6Bh, 0, 5Fh, 0, 56h
	db	0, 51h, 0, 49h, 0, 41h, 0, 35h, 0, 30h, 0, 1Fh, 0, 1Ah, 0, 15h
	db	0, 48h, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G68554	ends

O152	segment para public 'CODE'
	assume	cs:O152
LINK_NODE:	inc	bp	;@68590
	push	bp	;@68591
	mov	bp, sp	;@68592
	push	si	;@68594
	mov	si, word ptr [bp+4]	;@68595
	mov	es, word ptr ds:[8870h]	;@68598
	mov	ax, word ptr ds:[8D36h]	;@6859C
	mov	word ptr es:[si+0Ch], ax	;@6859F
	mov	word ptr ds:[8D36h], si	;@685A3
	pop	si	;@685A7
	pop	bp	;@685A8
	dec	bp	;@685A9
	ret	2	;@685AA
LOWER_SWITCH_O152:	push	bp	;@685AD
	mov	bp, sp	;@685AE
	sub	sp, 0Ah	;@685B0
	push	si	;@685B3
	push	di	;@685B4
	mov	si, word ptr [bp+6]	;@685B5
	mov	es, word ptr ds:[8870h]	;@685B8
	mov	ax, word ptr es:[si+12h]	;@685BC
	mov	word ptr [bp-0Ah], ax	;@685C0
	cmp	word ptr [bp-0Ah], 0	;@685C3
	jne	@@1	;@685C7
	mov	word ptr es:[si], 0	;@685C9
	jmp	@@8	;@685CE
@@1:	mov	word ptr [bp-2], 1	;@685D1
	mov	di, word ptr [bp-0Ah]	;@685D6
	jmp	short @@3	;@685D9
@@2:	inc	word ptr [bp-2]	;@685DB
	mov	es, word ptr ds:[88A4h]	;@685DE
	mov	di, word ptr es:[di]	;@685E2
@@3:	mov	es, word ptr ds:[88A4h]	;@685E5
	cmp	word ptr es:[di], 0	;@685E9
	jne	@@2	;@685ED
	mov	es, word ptr ds:[8870h]	;@685EF
	test	word ptr es:[si+1Ch], 4	;@685F3
	je	@@4	;@685F9
	jmp	@@7	;@685FB
@@4:	mov	es, word ptr ds:[88A4h]	;@685FE
	mov	ax, word ptr es:[di+2]	;@68602
	mov	bx, word ptr [bp-0Ah]	;@68606
	sub	ax, word ptr es:[bx+2]	;@68609
	push	ax	;@6860D
	mov	ax, word ptr [bp-2]	;@6860E
	mov	dx, 3	;@68611
	imul	dx	;@68614
	pop	dx	;@68616
	cmp	dx, ax	;@68617
	jbe	@@5	;@68619
	cmp	byte ptr ds:[1722h], 0	;@6861B
	jne	@@5	;@68620
	cmp	word ptr [bp-2], 4	;@68622
	jb	@@5	;@68626
	jmp	@@7	;@68628
@@5:	call	far ptr PM_0C321	;@6862B
	mov	word ptr [bp-8], ax	;@68630
	mov	es, word ptr ds:[8870h]	;@68633
	mov	ax, word ptr es:[si+18h]	;@68637
	mov	dx, word ptr es:[si+16h]	;@6863B
	mov	word ptr [bp-4], ax	;@6863F
	mov	word ptr [bp-6], dx	;@68642
	mov	ax, 99h	;@68645
	push	ax	;@68648
	mov	al, 0	;@68649
	push	ax	;@6864B
	push	word ptr [bp-6]	;@6864C
	xor	ax, ax	;@6864F
	push	ax	;@68651
	call	far ptr PM_0C2EA_498	;@68652
	mov	word ptr [bp-6], ax	;@68657
	cmp	word ptr [bp-4], 0	;@6865A
	je	@@6	;@6865E
	mov	ax, 99h	;@68660
	push	ax	;@68663
	mov	al, 0	;@68664
	push	ax	;@68666
	push	word ptr [bp-4]	;@68667
	xor	ax, ax	;@6866A
	push	ax	;@6866C
	call	far ptr PM_0C2EA_498	;@6866D
	mov	word ptr [bp-4], ax	;@68672
@@6:	mov	bx, word ptr [bp-8]	;@68675
	mov	es, word ptr ds:[8870h]	;@68678
	mov	ax, word ptr ds:[8915h]	;@6867C
	sub	ax, word ptr es:[bx+4]	;@6867F
	mov	word ptr es:[bx+6], ax	;@68683
	mov	ax, word ptr [bp-4]	;@68687
	mov	dx, word ptr [bp-6]	;@6868A
	mov	word ptr es:[si+18h], ax	;@6868D
	mov	word ptr es:[si+16h], dx	;@68691
	mov	ax, word ptr es:[si+1Ch]	;@68695
	and	ax, 200h	;@68699
	mov	word ptr ds:[5382h], ax	;@6869C
	push	si	;@6869F
	push	word ptr [bp-2]	;@686A0
	push	word ptr [bp-0Ah]	;@686A3
	push	word ptr [bp-8]	;@686A6
	call	LOWER_SWITCH_COMPARES	;@686A9
	mov	es, word ptr ds:[8870h]	;@686AC
	mov	word ptr es:[si], 0	;@686B0
	mov	word ptr es:[si+8], 0	;@686B5
	mov	word ptr es:[si+10h], 0	;@686BB
	push	si	;@686C1
	push	word ptr [bp-8]	;@686C2
	push	word ptr es:[si+24h]	;@686C5
	call	far ptr PM_0C317	;@686C9
	jmp	short @@8	;@686CE
@@7:	push	si	;@686D0
	push	word ptr [bp-2]	;@686D1
	push	word ptr [bp-0Ah]	;@686D4
	call	LOWER_SWITCH_TABLE_SCAN	;@686D7
@@8:	pop	di	;@686DA
	pop	si	;@686DB
	mov	sp, bp	;@686DC
	pop	bp	;@686DE
	retf	2	;@686DF
LOWER_SWITCH_TABLE_SCAN:	inc	bp	;@686E2
	push	bp	;@686E3
	mov	bp, sp	;@686E4
	sub	sp, 16h	;@686E6
	push	si	;@686E9
	push	di	;@686EA
	mov	si, word ptr [bp+8]	;@686EB
	call	far ptr PM_0C321	;@686EE
	mov	word ptr [bp-16h], ax	;@686F3
	mov	es, word ptr ds:[8870h]	;@686F6
	mov	bx, word ptr [bp-16h]	;@686FA
	mov	word ptr es:[bx], 1	;@686FD
	mov	ax, word ptr [bp+4]	;@68702
	mov	word ptr es:[bx+12h], ax	;@68705
	mov	ax, word ptr es:[si+1Ch]	;@68709
	mov	word ptr es:[bx+1Ch], ax	;@6870D
	mov	ax, word ptr [bp+6]	;@68711
	mov	word ptr es:[bx+14h], ax	;@68714
	push	word ptr [bp-16h]	;@68718
	call	LINK_NODE	;@6871B
	mov	es, word ptr ds:[8870h]	;@6871E
	mov	ax, word ptr es:[si+18h]	;@68722
	mov	dx, word ptr es:[si+16h]	;@68726
	mov	word ptr [bp-10h], ax	;@6872A
	mov	word ptr [bp-12h], dx	;@6872D
	xor	ax, ax	;@68730
	push	ax	;@68732
	test	word ptr es:[si+1Ch], 4	;@68733
	je	@@1	;@68739
	mov	al, 8	;@6873B
	jmp	short @@2	;@6873D
@@1:	mov	al, 6	;@6873F
@@2:	push	ax	;@68741
	mov	al, 0	;@68742
	push	ax	;@68744
	call	far ptr PM_0C44A	;@68745
	mov	word ptr [bp-14h], ax	;@6874A
	call	far ptr PM_0C321	;@6874D
	mov	word ptr [bp-2], ax	;@68752
	mov	ax, 10h	;@68755
	push	ax	;@68758
	push	word ptr [bp-14h]	;@68759
	xor	ax, ax	;@6875C
	push	ax	;@6875E
	call	far ptr PM_0C2E5_498	;@6875F
	mov	word ptr [bp-0Ch], ax	;@68764
	mov	ax, 9Ch	;@68767
	push	ax	;@6876A
	mov	al, 2	;@6876B
	push	ax	;@6876D
	push	word ptr [bp-0Ch]	;@6876E
	push	word ptr [bp-12h]	;@68771
	call	far ptr PM_0C2EA_498	;@68774
	mov	es, word ptr ds:[8870h]	;@68779
	test	word ptr es:[si+1Ch], 4	;@6877D
	je	@@3	;@68783
	mov	ax, 10h	;@68785
	push	ax	;@68788
	push	word ptr [bp-14h]	;@68789
	mov	ax, 2	;@6878C
	push	ax	;@6878F
	call	far ptr PM_0C2E5_498	;@68790
	mov	word ptr [bp-0Ch], ax	;@68795
	mov	ax, 9Ch	;@68798
	push	ax	;@6879B
	mov	al, 2	;@6879C
	push	ax	;@6879E
	push	word ptr [bp-0Ch]	;@6879F
	push	word ptr [bp-10h]	;@687A2
	call	far ptr PM_0C2EA_498	;@687A5
@@3:	mov	ax, 0B6h	;@687AA
	push	ax	;@687AD
	mov	al, 0	;@687AE
	push	ax	;@687B0
	xor	ax, ax	;@687B1
	push	ax	;@687B3
	mov	ax, 0Ah	;@687B4
	push	ax	;@687B7
	mov	ax, word ptr [bp+6]	;@687B8
	cwd	;@687BB
	push	dx	;@687BC
	push	ax	;@687BD
	call	far ptr PM_0C2E0_498	;@687BE
	push	ax	;@687C3
	call	far ptr PM_0C2EA_498	;@687C4
	mov	ax, 0B0h	;@687C9
	push	ax	;@687CC
	mov	ax, word ptr [bp-16h]	;@687CD
	cwd	;@687D0
	push	dx	;@687D1
	push	ax	;@687D2
	call	far ptr PM_0C2E0_498	;@687D3
	mov	bx, word ptr [bp-2]	;@687D8
	mov	es, word ptr ds:[8870h]	;@687DB
	mov	ax, word ptr ds:[8915h]	;@687DF
	sub	ax, word ptr es:[bx+4]	;@687E2
	mov	word ptr es:[bx+6], ax	;@687E6
	mov	word ptr es:[bx], 0	;@687EA
	mov	word ptr es:[bx+8], 1	;@687EF
	mov	word ptr es:[bx+10h], 0	;@687F5
	mov	word ptr es:[si+8], 0	;@687FB
	mov	ax, word ptr es:[si+10h]	;@68801
	mov	word ptr [bp-0Ah], ax	;@68805
	mov	word ptr es:[si+10h], 0	;@68808
	mov	word ptr es:[si], 0	;@6880E
	call	far ptr PM_0C321	;@68813
	mov	di, ax	;@68818
	call	far ptr PM_0C321	;@6881A
	mov	word ptr [bp-6], ax	;@6881F
	mov	ax, 16h	;@68822
	push	ax	;@68825
	mov	al, 0	;@68826
	push	ax	;@68828
	mov	ax, 8	;@68829
	push	ax	;@6882C
	mov	al, 0	;@6882D
	push	ax	;@6882F
	mov	ax, 4	;@68830
	push	ax	;@68833
	xor	ax, ax	;@68834
	push	ax	;@68836
	call	far ptr PM_0C2EA_498	;@68837
	push	ax	;@6883C
	mov	ax, 8	;@6883D
	push	ax	;@68840
	mov	al, 0	;@68841
	push	ax	;@68843
	mov	ax, 0Eh	;@68844
	push	ax	;@68847
	xor	ax, ax	;@68848
	push	ax	;@6884A
	call	far ptr PM_0C2EA_498	;@6884B
	push	ax	;@68850
	call	far ptr PM_0C2EA_498	;@68851
	mov	word ptr [bp-0Ch], ax	;@68856
	mov	ax, 81h	;@68859
	push	ax	;@6885C
	mov	al, 0	;@6885D
	push	ax	;@6885F
	push	word ptr [bp-0Ch]	;@68860
	mov	ax, 10h	;@68863
	push	ax	;@68866
	push	word ptr [bp-14h]	;@68867
	xor	ax, ax	;@6886A
	push	ax	;@6886C
	call	far ptr PM_0C2E5_498	;@6886D
	push	ax	;@68872
	call	far ptr PM_0C2EA_498	;@68873
	mov	es, word ptr ds:[8870h]	;@68878
	mov	ax, word ptr ds:[8915h]	;@6887C
	sub	ax, word ptr es:[di+4]	;@6887F
	mov	word ptr es:[di+6], ax	;@68883
	test	word ptr es:[si+1Ch], 4	;@68887
	jne	@@4	;@6888D
	mov	word ptr es:[di+8], 0Ah	;@6888F
	mov	ax, word ptr [bp-6]	;@68895
	mov	word ptr es:[di+10h], ax	;@68898
	call	far ptr PM_0C321	;@6889C
	mov	word ptr [bp-8], ax	;@688A1
	jmp	@@5	;@688A4
@@4:	mov	es, word ptr ds:[8870h]	;@688A7
	mov	word ptr es:[di+8], 0Bh	;@688AB
	call	far ptr PM_0C321	;@688B1
	mov	word ptr [bp-4], ax	;@688B6
	mov	ax, 1Fh	;@688B9
	push	ax	;@688BC
	mov	al, 0	;@688BD
	push	ax	;@688BF
	mov	ax, 8	;@688C0
	push	ax	;@688C3
	mov	al, 0	;@688C4
	push	ax	;@688C6
	mov	ax, 4	;@688C7
	push	ax	;@688CA
	xor	ax, ax	;@688CB
	push	ax	;@688CD
	call	far ptr PM_0C2EA_498	;@688CE
	push	ax	;@688D3
	mov	ax, 0Ah	;@688D4
	push	ax	;@688D7
	mov	ax, word ptr [bp+6]	;@688D8
	shl	ax, 1	;@688DB
	cwd	;@688DD
	push	dx	;@688DE
	push	ax	;@688DF
	call	far ptr PM_0C2E0_498	;@688E0
	push	ax	;@688E5
	call	far ptr PM_0C2EA_498	;@688E6
	mov	word ptr [bp-0Eh], ax	;@688EB
	mov	ax, 16h	;@688EE
	push	ax	;@688F1
	mov	al, 0	;@688F2
	push	ax	;@688F4
	push	word ptr [bp-0Eh]	;@688F5
	mov	ax, 8	;@688F8
	push	ax	;@688FB
	mov	al, 0	;@688FC
	push	ax	;@688FE
	mov	ax, 0Eh	;@688FF
	push	ax	;@68902
	xor	ax, ax	;@68903
	push	ax	;@68905
	call	far ptr PM_0C2EA_498	;@68906
	push	ax	;@6890B
	call	far ptr PM_0C2EA_498	;@6890C
	mov	word ptr [bp-0Ch], ax	;@68911
	mov	ax, 81h	;@68914
	push	ax	;@68917
	mov	al, 0	;@68918
	push	ax	;@6891A
	push	word ptr [bp-0Ch]	;@6891B
	mov	ax, 10h	;@6891E
	push	ax	;@68921
	push	word ptr [bp-14h]	;@68922
	mov	ax, 2	;@68925
	push	ax	;@68928
	call	far ptr PM_0C2E5_498	;@68929
	push	ax	;@6892E
	call	far ptr PM_0C2EA_498	;@6892F
	mov	bx, word ptr [bp-4]	;@68934
	mov	es, word ptr ds:[8870h]	;@68937
	mov	word ptr es:[bx+8], 0Ah	;@6893B
	mov	ax, word ptr [bp-6]	;@68941
	mov	word ptr es:[bx+10h], ax	;@68944
	mov	ax, word ptr ds:[8915h]	;@68948
	sub	ax, word ptr es:[bx+4]	;@6894B
	mov	word ptr es:[bx+6], ax	;@6894F
	push	di	;@68953
	push	word ptr [bp-4]	;@68954
	call	far ptr PM_0C30D	;@68957
	call	far ptr PM_0C321	;@6895C
	mov	word ptr [bp-8], ax	;@68961
	mov	es, word ptr ds:[8870h]	;@68964
	mov	word ptr es:[di+10h], ax	;@68968
@@5:	mov	ax, 8	;@6896C
	push	ax	;@6896F
	mov	al, 0	;@68970
	push	ax	;@68972
	mov	ax, 4	;@68973
	push	ax	;@68976
	xor	ax, ax	;@68977
	push	ax	;@68979
	call	far ptr PM_0C2EA_498	;@6897A
	mov	word ptr [bp-0Ch], ax	;@6897F
	mov	ax, 1Fh	;@68982
	push	ax	;@68985
	mov	al, 2	;@68986
	push	ax	;@68988
	push	word ptr [bp-0Ch]	;@68989
	mov	ax, 0Ah	;@6898C
	push	ax	;@6898F
	xor	ax, ax	;@68990
	mov	dx, 2	;@68992
	push	ax	;@68995
	push	dx	;@68996
	call	far ptr PM_0C2E0_498	;@68997
	push	ax	;@6899C
	call	far ptr PM_0C2EA_498	;@6899D
	mov	bx, word ptr [bp-8]	;@689A2
	mov	es, word ptr ds:[8870h]	;@689A5
	mov	word ptr es:[bx+8], 17h	;@689A9
	mov	word ptr es:[bx+10h], di	;@689AF
	mov	ax, word ptr ds:[8915h]	;@689B3
	sub	ax, word ptr es:[bx+4]	;@689B6
	mov	word ptr es:[bx+6], ax	;@689BA
	push	di	;@689BE
	push	word ptr [bp-8]	;@689BF
	call	far ptr PM_0C30D	;@689C2
	push	word ptr [bp-0Ah]	;@689C7
	xor	ax, ax	;@689CA
	push	ax	;@689CC
	push	ax	;@689CD
	push	ax	;@689CE
	push	ax	;@689CF
	call	far ptr PM_0C2F4	;@689D0
	mov	word ptr [bp-4], ax	;@689D5
	mov	es, word ptr ds:[8870h]	;@689D8
	mov	bx, word ptr [bp-4]	;@689DC
	mov	word ptr es:[bx], 4	;@689DF
	mov	ax, word ptr [bp+4]	;@689E4
	mov	word ptr es:[bx+12h], ax	;@689E7
	push	di	;@689EB
	push	word ptr [bp-4]	;@689EC
	call	far ptr PM_0C30D	;@689EF
	mov	bx, word ptr [bp-6]	;@689F4
	mov	es, word ptr ds:[8870h]	;@689F7
	mov	ax, word ptr ds:[8915h]	;@689FB
	mov	word ptr es:[bx+4], ax	;@689FE
	mov	ax, 0AFh	;@68A02
	push	ax	;@68A05
	test	word ptr es:[si+1Ch], 4	;@68A06
	je	@@6	;@68A0C
	mov	ax, word ptr [bp+6]	;@68A0E
	shl	ax, 1	;@68A11
	shl	ax, 1	;@68A13
	jmp	short @@7	;@68A15
@@6:	mov	ax, word ptr [bp+6]	;@68A17
	shl	ax, 1	;@68A1A
@@7:	cwd	;@68A1C
	push	dx	;@68A1D
	push	ax	;@68A1E
	call	far ptr PM_0C2E0_498	;@68A1F
	mov	bx, word ptr [bp-6]	;@68A24
	mov	es, word ptr ds:[8870h]	;@68A27
	mov	word ptr es:[bx+6], 1	;@68A2B
	push	di	;@68A31
	push	word ptr [bp-6]	;@68A32
	call	far ptr PM_0C30D	;@68A35
	push	word ptr [bp-2]	;@68A3A
	push	di	;@68A3D
	call	far ptr PM_0C30D	;@68A3E
	push	si	;@68A43
	push	word ptr [bp-2]	;@68A44
	mov	es, word ptr ds:[8870h]	;@68A47
	push	word ptr es:[si+24h]	;@68A4B
	call	far ptr PM_0C317	;@68A4F
	mov	bx, word ptr [bp-2]	;@68A54
	mov	es, word ptr ds:[8870h]	;@68A57
	mov	word ptr es:[bx+8], 0	;@68A5B
	pop	di	;@68A61
	pop	si	;@68A62
	mov	sp, bp	;@68A63
	pop	bp	;@68A65
	dec	bp	;@68A66
	ret	6	;@68A67
LOWER_SWITCH_COMPARES:	inc	bp	;@68A6A
	push	bp	;@68A6B
	mov	bp, sp	;@68A6C
	sub	sp, 16h	;@68A6E
	push	si	;@68A71
	push	di	;@68A72
	mov	di, word ptr [bp+6]	;@68A73
	mov	bx, word ptr [bp+0Ah]	;@68A76
	mov	es, word ptr ds:[8870h]	;@68A79
	mov	ax, word ptr es:[bx+18h]	;@68A7D
	mov	dx, word ptr es:[bx+16h]	;@68A81
	mov	word ptr [bp-2], ax	;@68A85
	mov	word ptr [bp-4], dx	;@68A88
@@1:	cmp	word ptr [bp+8], 3	;@68A8B
	jle	@@2	;@68A8F
	jmp	@@8	;@68A91
@@2:	mov	word ptr [bp-0Ch], 0	;@68A94
	jmp	@@6	;@68A99
@@3:	cmp	word ptr [bp-2], 0	;@68A9C
	je	@@4	;@68AA0
	call	far ptr PM_0C321	;@68AA2
	mov	word ptr [bp-16h], ax	;@68AA7
	call	far ptr PM_0C321	;@68AAA
	mov	si, ax	;@68AAF
	mov	ax, 81h	;@68AB1
	push	ax	;@68AB4
	mov	al, 0	;@68AB5
	push	ax	;@68AB7
	push	word ptr [bp-2]	;@68AB8
	mov	ax, 0Ah	;@68ABB
	push	ax	;@68ABE
	mov	es, word ptr ds:[88A4h]	;@68ABF
	mov	ax, word ptr es:[di+4]	;@68AC3
	cwd	;@68AC7
	push	dx	;@68AC8
	push	ax	;@68AC9
	call	far ptr PM_0C2E0_498	;@68ACA
	push	ax	;@68ACF
	call	far ptr PM_0C2EA_498	;@68AD0
	mov	es, word ptr ds:[8870h]	;@68AD5
	mov	ax, word ptr ds:[8915h]	;@68AD9
	sub	ax, word ptr es:[si+4]	;@68ADC
	mov	word ptr es:[si+6], ax	;@68AE0
	mov	word ptr es:[si+8], 0Bh	;@68AE4
	mov	ax, word ptr [bp-16h]	;@68AEA
	mov	word ptr es:[si+10h], ax	;@68AED
	push	word ptr [bp+4]	;@68AF1
	push	si	;@68AF4
	call	far ptr PM_0C30D	;@68AF5
@@4:	call	far ptr PM_0C321	;@68AFA
	mov	si, ax	;@68AFF
	mov	ax, 81h	;@68B01
	push	ax	;@68B04
	mov	al, 0	;@68B05
	push	ax	;@68B07
	push	word ptr [bp-4]	;@68B08
	mov	ax, 0Ah	;@68B0B
	push	ax	;@68B0E
	mov	es, word ptr ds:[88A4h]	;@68B0F
	push	word ptr es:[di+4]	;@68B13
	push	word ptr es:[di+2]	;@68B17
	call	far ptr PM_0C2E0_498	;@68B1B
	push	ax	;@68B20
	call	far ptr PM_0C2EA_498	;@68B21
	mov	es, word ptr ds:[8870h]	;@68B26
	mov	ax, word ptr ds:[8915h]	;@68B2A
	sub	ax, word ptr es:[si+4]	;@68B2D
	mov	word ptr es:[si+6], ax	;@68B31
	mov	word ptr es:[si+8], 0Ah	;@68B35
	mov	es, word ptr ds:[88A4h]	;@68B3B
	mov	ax, word ptr es:[di+6]	;@68B3F
	mov	es, word ptr ds:[8870h]	;@68B43
	mov	word ptr es:[si+10h], ax	;@68B47
	push	word ptr [bp+4]	;@68B4B
	push	si	;@68B4E
	call	far ptr PM_0C30D	;@68B4F
	cmp	word ptr [bp-2], 0	;@68B54
	je	@@5	;@68B58
	push	word ptr [bp+4]	;@68B5A
	push	word ptr [bp-16h]	;@68B5D
	call	far ptr PM_0C30D	;@68B60
@@5:	inc	word ptr [bp-0Ch]	;@68B65
	mov	es, word ptr ds:[88A4h]	;@68B68
	mov	di, word ptr es:[di]	;@68B6C
@@6:	mov	ax, word ptr [bp-0Ch]	;@68B6F
	cmp	ax, word ptr [bp+8]	;@68B72
	jge	@@7	;@68B75
	jmp	@@3	;@68B77
@@7:	mov	bx, word ptr [bp+0Ah]	;@68B7A
	mov	es, word ptr ds:[8870h]	;@68B7D
	push	word ptr es:[bx+10h]	;@68B81
	xor	ax, ax	;@68B85
	push	ax	;@68B87
	push	ax	;@68B88
	push	ax	;@68B89
	push	ax	;@68B8A
	call	far ptr PM_0C2F4	;@68B8B
	mov	word ptr [bp-12h], ax	;@68B90
	push	word ptr [bp+4]	;@68B93
	push	word ptr [bp-12h]	;@68B96
	call	far ptr PM_0C30D	;@68B99
	jmp	@@18	;@68B9E
@@8:	mov	ax, word ptr [bp+8]	;@68BA1
	shr	ax, 1	;@68BA4
	mov	word ptr [bp-0Ch], ax	;@68BA6
	mov	word ptr [bp-6], di	;@68BA9
	mov	word ptr [bp-0Ah], 1	;@68BAC
	jmp	short @@11	;@68BB1
@@9:	mov	ax, word ptr [bp-0Ah]	;@68BB3
	dec	ax	;@68BB6
	cmp	ax, word ptr [bp-0Ch]	;@68BB7
	jne	@@10	;@68BBA
	mov	ax, word ptr [bp-6]	;@68BBC
	mov	word ptr [bp-8], ax	;@68BBF
@@10:	inc	word ptr [bp-0Ah]	;@68BC2
	mov	es, word ptr ds:[88A4h]	;@68BC5
	mov	bx, word ptr [bp-6]	;@68BC9
	mov	ax, word ptr es:[bx]	;@68BCC
	mov	word ptr [bp-6], ax	;@68BCF
@@11:	mov	ax, word ptr [bp-0Ah]	;@68BD2
	cmp	ax, word ptr [bp+8]	;@68BD5
	jb	@@9	;@68BD8
	mov	bx, word ptr [bp-6]	;@68BDA
	mov	es, word ptr ds:[88A4h]	;@68BDD
	mov	ax, word ptr es:[bx+2]	;@68BE1
	sub	ax, word ptr es:[di+2]	;@68BE5
	mov	word ptr [bp-0Ah], ax	;@68BE9
	mov	ax, word ptr [bp+8]	;@68BEC
	mov	dx, 3	;@68BEF
	imul	dx	;@68BF2
	cmp	ax, word ptr [bp-0Ah]	;@68BF4
	jae	@@12	;@68BF7
	jmp	@@15	;@68BF9
@@12:	call	far ptr PM_0C321	;@68BFC
	mov	si, ax	;@68C01
	mov	ax, 99h	;@68C03
	push	ax	;@68C06
	mov	al, 0	;@68C07
	push	ax	;@68C09
	push	word ptr [bp-4]	;@68C0A
	xor	ax, ax	;@68C0D
	push	ax	;@68C0F
	call	far ptr PM_0C2EA_498	;@68C10
	mov	word ptr [bp-10h], ax	;@68C15
	cmp	word ptr [bp-2], 0	;@68C18
	je	@@13	;@68C1C
	mov	ax, 99h	;@68C1E
	push	ax	;@68C21
	mov	al, 0	;@68C22
	push	ax	;@68C24
	push	word ptr [bp-2]	;@68C25
	xor	ax, ax	;@68C28
	push	ax	;@68C2A
	call	far ptr PM_0C2EA_498	;@68C2B
	mov	word ptr [bp-0Eh], ax	;@68C30
	jmp	short @@14	;@68C33
@@13:	mov	word ptr [bp-0Eh], 0	;@68C35
@@14:	mov	bx, word ptr [bp+0Ah]	;@68C3A
	mov	es, word ptr ds:[8870h]	;@68C3D
	mov	ax, word ptr [bp-0Eh]	;@68C41
	mov	dx, word ptr [bp-10h]	;@68C44
	mov	word ptr es:[bx+18h], ax	;@68C47
	mov	word ptr es:[bx+16h], dx	;@68C4B
	mov	ax, word ptr ds:[8915h]	;@68C4F
	sub	ax, word ptr es:[si+4]	;@68C52
	mov	word ptr es:[si+6], ax	;@68C56
	push	word ptr [bp+4]	;@68C5A
	push	si	;@68C5D
	call	far ptr PM_0C30D	;@68C5E
	push	word ptr [bp+0Ah]	;@68C63
	push	word ptr [bp+8]	;@68C66
	push	di	;@68C69
	push	word ptr [bp-6]	;@68C6A
	call	LOWER_SWITCH_JUMP_TABLE	;@68C6D
	mov	si, ax	;@68C70
	mov	bx, word ptr [bp+0Ah]	;@68C72
	mov	es, word ptr ds:[8870h]	;@68C75
	mov	ax, word ptr [bp-2]	;@68C79
	mov	dx, word ptr [bp-4]	;@68C7C
	mov	word ptr es:[bx+18h], ax	;@68C7F
	mov	word ptr es:[bx+16h], dx	;@68C83
	push	word ptr [bp+4]	;@68C87
	push	si	;@68C8A
	call	far ptr PM_0C30D	;@68C8B
	jmp	@@18	;@68C90
@@15:	call	far ptr PM_0C321	;@68C93
	mov	si, ax	;@68C98
	mov	ax, 81h	;@68C9A
	push	ax	;@68C9D
	mov	al, 0	;@68C9E
	push	ax	;@68CA0
	push	word ptr [bp-4]	;@68CA1
	mov	ax, 0Ah	;@68CA4
	push	ax	;@68CA7
	mov	bx, word ptr [bp-8]	;@68CA8
	mov	es, word ptr ds:[88A4h]	;@68CAB
	push	word ptr es:[bx+4]	;@68CAF
	push	word ptr es:[bx+2]	;@68CB3
	call	far ptr PM_0C2E0_498	;@68CB7
	push	ax	;@68CBC
	call	far ptr PM_0C2EA_498	;@68CBD
	mov	es, word ptr ds:[8870h]	;@68CC2
	mov	word ptr es:[si+8], 0Ah	;@68CC6
	mov	bx, word ptr [bp-8]	;@68CCC
	mov	es, word ptr ds:[88A4h]	;@68CCF
	mov	ax, word ptr es:[bx+6]	;@68CD3
	mov	es, word ptr ds:[8870h]	;@68CD7
	mov	word ptr es:[si+10h], ax	;@68CDB
	mov	ax, word ptr ds:[8915h]	;@68CDF
	sub	ax, word ptr es:[si+4]	;@68CE2
	mov	word ptr es:[si+6], ax	;@68CE6
	call	far ptr PM_0C321	;@68CEA
	mov	word ptr [bp-14h], ax	;@68CEF
	call	far ptr PM_0C321	;@68CF2
	mov	word ptr [bp-16h], ax	;@68CF7
	cmp	word ptr ds:[5382h], 0	;@68CFA
	je	@@16	;@68CFF
	mov	bx, word ptr [bp-14h]	;@68D01
	mov	es, word ptr ds:[8870h]	;@68D04
	mov	word ptr es:[bx+8], 5	;@68D08
	jmp	short @@17	;@68D0E
@@16:	mov	bx, word ptr [bp-14h]	;@68D10
	mov	es, word ptr ds:[8870h]	;@68D13
	mov	word ptr es:[bx+8], 3	;@68D17
@@17:	mov	bx, word ptr [bp-14h]	;@68D1D
	mov	es, word ptr ds:[8870h]	;@68D20
	mov	ax, word ptr [bp-16h]	;@68D24
	mov	word ptr es:[bx+10h], ax	;@68D27
	push	si	;@68D2B
	push	word ptr [bp-14h]	;@68D2C
	call	far ptr PM_0C30D	;@68D2F
	push	word ptr [bp+4]	;@68D34
	push	si	;@68D37
	call	far ptr PM_0C30D	;@68D38
	push	word ptr [bp+0Ah]	;@68D3D
	push	word ptr [bp-0Ch]	;@68D40
	push	di	;@68D43
	push	word ptr [bp+4]	;@68D44
	call	LOWER_SWITCH_COMPARES	;@68D47
	push	word ptr [bp+4]	;@68D4A
	push	word ptr [bp-16h]	;@68D4D
	call	far ptr PM_0C30D	;@68D50
	mov	ax, word ptr [bp-0Ch]	;@68D55
	inc	ax	;@68D58
	sub	word ptr [bp+8], ax	;@68D59
	mov	es, word ptr ds:[88A4h]	;@68D5C
	mov	bx, word ptr [bp-8]	;@68D60
	mov	di, word ptr es:[bx]	;@68D63
	jmp	@@1	;@68D66
@@18:	pop	di	;@68D69
	pop	si	;@68D6A
	mov	sp, bp	;@68D6B
	pop	bp	;@68D6D
	dec	bp	;@68D6E
	ret	8	;@68D6F
LOWER_SWITCH_JUMP_TABLE:	inc	bp	;@68D72
	push	bp	;@68D73
	mov	bp, sp	;@68D74
	sub	sp, 0Ch	;@68D76
	push	si	;@68D79
	push	di	;@68D7A
	mov	di, word ptr [bp+6]	;@68D7B
	call	far ptr PM_0C321	;@68D7E
	mov	word ptr [bp-8], ax	;@68D83
	mov	bx, word ptr [bp+0Ah]	;@68D86
	mov	es, word ptr ds:[8870h]	;@68D89
	mov	ax, word ptr es:[bx+18h]	;@68D8D
	mov	dx, word ptr es:[bx+16h]	;@68D91
	mov	word ptr [bp-0Ah], ax	;@68D95
	mov	word ptr [bp-0Ch], dx	;@68D98
	test	word ptr es:[bx+1Ch], 4	;@68D9B
	jne	@@1	;@68DA1
	jmp	@@3	;@68DA3
@@1:	mov	es, word ptr ds:[88A4h]	;@68DA6
	mov	ax, word ptr es:[di+2]	;@68DAA
	or	ax, word ptr es:[di+4]	;@68DAE
	je	@@2	;@68DB2
	mov	ax, 0Ah	;@68DB4
	push	ax	;@68DB7
	mov	ax, word ptr es:[di+4]	;@68DB8
	cwd	;@68DBC
	push	dx	;@68DBD
	push	ax	;@68DBE
	call	far ptr PM_0C2E0_498	;@68DBF
	mov	word ptr [bp-2], ax	;@68DC4
	mov	ax, 0Ah	;@68DC7
	push	ax	;@68DCA
	mov	es, word ptr ds:[88A4h]	;@68DCB
	push	word ptr es:[di+4]	;@68DCF
	push	word ptr es:[di+2]	;@68DD3
	call	far ptr PM_0C2E0_498	;@68DD7
	mov	word ptr [bp-4], ax	;@68DDC
	mov	ax, 28h	;@68DDF
	push	ax	;@68DE2
	mov	al, 0	;@68DE3
	push	ax	;@68DE5
	push	word ptr [bp-0Ah]	;@68DE6
	push	word ptr [bp-2]	;@68DE9
	call	far ptr PM_0C2EA_498	;@68DEC
	mov	word ptr [bp-0Ah], ax	;@68DF1
	mov	ax, 30h	;@68DF4
	push	ax	;@68DF7
	mov	al, 0	;@68DF8
	push	ax	;@68DFA
	push	word ptr [bp-0Ch]	;@68DFB
	push	word ptr [bp-4]	;@68DFE
	call	far ptr PM_0C2EA_498	;@68E01
	mov	word ptr [bp-0Ch], ax	;@68E06
@@2:	mov	ax, word ptr [bp-0Ah]	;@68E09
	mov	word ptr [bp-2], ax	;@68E0C
	mov	ax, 4Dh	;@68E0F
	push	ax	;@68E12
	mov	al, 0	;@68E13
	push	ax	;@68E15
	push	word ptr [bp-2]	;@68E16
	push	word ptr [bp-2]	;@68E19
	call	far ptr PM_0C2EA_498	;@68E1C
	mov	bx, word ptr [bp-8]	;@68E21
	mov	es, word ptr ds:[8870h]	;@68E24
	mov	ax, word ptr ds:[8915h]	;@68E28
	sub	ax, word ptr es:[bx+4]	;@68E2B
	mov	word ptr es:[bx+6], ax	;@68E2F
	mov	word ptr es:[bx+8], 0Bh	;@68E33
	mov	bx, word ptr [bp+0Ah]	;@68E39
	mov	ax, word ptr es:[bx+10h]	;@68E3C
	mov	bx, word ptr [bp-8]	;@68E40
	mov	word ptr es:[bx+10h], ax	;@68E43
	call	far ptr PM_0C321	;@68E47
	mov	si, ax	;@68E4C
	jmp	short @@5	;@68E4E
@@3:	mov	es, word ptr ds:[88A4h]	;@68E50
	mov	ax, word ptr es:[di+2]	;@68E54
	or	ax, word ptr es:[di+4]	;@68E58
	je	@@4	;@68E5C
	mov	ax, 0Ah	;@68E5E
	push	ax	;@68E61
	push	word ptr es:[di+4]	;@68E62
	push	word ptr es:[di+2]	;@68E66
	call	far ptr PM_0C2E0_498	;@68E6A
	mov	word ptr [bp-2], ax	;@68E6F
	mov	ax, 28h	;@68E72
	push	ax	;@68E75
	mov	al, 0	;@68E76
	push	ax	;@68E78
	push	word ptr [bp-0Ch]	;@68E79
	push	word ptr [bp-2]	;@68E7C
	call	far ptr PM_0C2EA_498	;@68E7F
	mov	word ptr [bp-0Ch], ax	;@68E84
@@4:	mov	si, word ptr [bp-8]	;@68E87
@@5:	mov	ax, 0B6h	;@68E8A
	push	ax	;@68E8D
	mov	al, 0	;@68E8E
	push	ax	;@68E90
	push	word ptr [bp-0Ch]	;@68E91
	xor	ax, ax	;@68E94
	push	ax	;@68E96
	call	far ptr PM_0C2EA_498	;@68E97
	mov	ax, 8	;@68E9C
	push	ax	;@68E9F
	mov	al, 0	;@68EA0
	push	ax	;@68EA2
	mov	ax, 4	;@68EA3
	push	ax	;@68EA6
	xor	ax, ax	;@68EA7
	push	ax	;@68EA9
	call	far ptr PM_0C2EA_498	;@68EAA
	mov	word ptr [bp-0Ch], ax	;@68EAF
	mov	ax, 0Ah	;@68EB2
	push	ax	;@68EB5
	mov	bx, word ptr [bp+4]	;@68EB6
	mov	es, word ptr ds:[88A4h]	;@68EB9
	mov	ax, word ptr es:[bx+4]	;@68EBD
	mov	dx, word ptr es:[bx+2]	;@68EC1
	sub	dx, word ptr es:[di+2]	;@68EC5
	sbb	ax, word ptr es:[di+4]	;@68EC9
	push	ax	;@68ECD
	push	dx	;@68ECE
	call	far ptr PM_0C2E0_498	;@68ECF
	mov	word ptr [bp-2], ax	;@68ED4
	mov	ax, 81h	;@68ED7
	push	ax	;@68EDA
	mov	al, 0	;@68EDB
	push	ax	;@68EDD
	push	word ptr [bp-0Ch]	;@68EDE
	push	word ptr [bp-2]	;@68EE1
	call	far ptr PM_0C2EA_498	;@68EE4
	mov	es, word ptr ds:[8870h]	;@68EE9
	mov	word ptr es:[si+8], 5	;@68EED
	mov	ax, word ptr ds:[8915h]	;@68EF3
	sub	ax, word ptr es:[si+4]	;@68EF6
	mov	word ptr es:[si+6], ax	;@68EFA
	mov	bx, word ptr [bp+0Ah]	;@68EFE
	mov	ax, word ptr es:[bx+10h]	;@68F01
	mov	word ptr es:[si+10h], ax	;@68F05
	cmp	si, word ptr [bp-8]	;@68F09
	je	@@6	;@68F0C
	push	word ptr [bp-8]	;@68F0E
	push	si	;@68F11
	call	far ptr PM_0C30D	;@68F12
@@6:	call	far ptr PM_0C321	;@68F17
	mov	si, ax	;@68F1C
	mov	es, word ptr ds:[8870h]	;@68F1E
	mov	word ptr es:[si], 4	;@68F22
	mov	word ptr es:[si+12h], di	;@68F27
	mov	es, word ptr ds:[88A4h]	;@68F2B
	mov	bx, word ptr [bp+4]	;@68F2F
	mov	word ptr es:[bx], 0	;@68F32
	mov	es, word ptr ds:[8870h]	;@68F37
	mov	ax, word ptr ds:[8915h]	;@68F3B
	sub	ax, word ptr es:[si+4]	;@68F3E
	mov	word ptr es:[si+6], ax	;@68F42
	mov	word ptr es:[si+1Ch], 2	;@68F46
	mov	word ptr es:[si+8], 1	;@68F4C
	mov	bx, word ptr [bp+0Ah]	;@68F52
	mov	ax, word ptr es:[bx+10h]	;@68F55
	mov	word ptr es:[si+10h], ax	;@68F59
	push	word ptr [bp-8]	;@68F5D
	push	si	;@68F60
	call	far ptr PM_0C30D	;@68F61
	call	far ptr PM_0C321	;@68F66
	mov	word ptr [bp-6], ax	;@68F6B
	mov	es, word ptr ds:[8870h]	;@68F6E
	mov	bx, word ptr [bp-6]	;@68F72
	mov	word ptr es:[bx], 2	;@68F75
	mov	word ptr es:[bx+12h], di	;@68F7A
	mov	ax, word ptr [bp+8]	;@68F7E
	mov	word ptr es:[bx+14h], ax	;@68F81
	mov	bx, word ptr [bp+0Ah]	;@68F85
	mov	ax, word ptr es:[bx+10h]	;@68F88
	mov	bx, word ptr [bp-6]	;@68F8C
	mov	word ptr es:[bx+10h], ax	;@68F8F
	push	word ptr [bp-6]	;@68F93
	call	LINK_NODE	;@68F96
	mov	es, word ptr ds:[8870h]	;@68F99
	mov	ax, word ptr [bp-6]	;@68F9D
	mov	word ptr es:[si+14h], ax	;@68FA0
	mov	ax, word ptr [bp-8]	;@68FA4
	pop	di	;@68FA7
	pop	si	;@68FA8
	mov	sp, bp	;@68FA9
	pop	bp	;@68FAB
	dec	bp	;@68FAC
	ret	8	;@68FAD
EMIT_SWITCH_VALUE_TABLE:	inc	bp	;@68FB0
	push	bp	;@68FB1
	mov	bp, sp	;@68FB2
	sub	sp, 8	;@68FB4
	push	si	;@68FB7
	push	di	;@68FB8
	mov	bx, word ptr [bp+4]	;@68FB9
	mov	es, word ptr ds:[8870h]	;@68FBC
	mov	ax, word ptr es:[bx+12h]	;@68FC0
	mov	word ptr [bp-6], ax	;@68FC4
	mov	ax, word ptr es:[bx+14h]	;@68FC7
	mov	word ptr [bp-8], ax	;@68FCB
	cmp	byte ptr ds:[1712h], 0	;@68FCE
	je	@@1	;@68FD3
	mov	ax, 2	;@68FD5
	push	ax	;@68FD8
	call	dword ptr ds:[89F0h]	;@68FD9
@@1:	push	word ptr [bp+4]	;@68FDD
	call	dword ptr ds:[8A30h]	;@68FE0
	xor	di, di	;@68FE4
	mov	si, word ptr [bp-6]	;@68FE6
	jmp	short @@3	;@68FE9
@@2:	mov	es, word ptr ds:[88A4h]	;@68FEB
	mov	ax, word ptr es:[si+4]	;@68FEF
	mov	dx, word ptr es:[si+2]	;@68FF3
	mov	word ptr [bp-2], ax	;@68FF7
	mov	word ptr [bp-4], dx	;@68FFA
	mov	al, byte ptr [bp-4]	;@68FFD
	push	ax	;@69000
	call	dword ptr ds:[89FCh]	;@69001
	mov	dx, word ptr [bp-2]	;@69005
	mov	ax, word ptr [bp-4]	;@69008
	mov	cl, 8	;@6900B
	call	far ptr PM_003E3	;@6900D
	push	ax	;@69012
	call	dword ptr ds:[89FCh]	;@69013
	inc	di	;@69017
	mov	es, word ptr ds:[88A4h]	;@69018
	mov	si, word ptr es:[si]	;@6901C
@@3:	cmp	di, word ptr [bp-8]	;@6901F
	jl	@@2	;@69022
	mov	bx, word ptr [bp+4]	;@69024
	mov	es, word ptr ds:[8870h]	;@69027
	test	word ptr es:[bx+1Ch], 4	;@6902B
	je	@@6	;@69031
	xor	di, di	;@69033
	mov	si, word ptr [bp-6]	;@69035
	jmp	short @@5	;@69038
@@4:	mov	es, word ptr ds:[88A4h]	;@6903A
	mov	ax, word ptr es:[si+4]	;@6903E
	mov	dx, word ptr es:[si+2]	;@69042
	mov	word ptr [bp-2], ax	;@69046
	mov	word ptr [bp-4], dx	;@69049
	mov	ax, word ptr [bp-2]	;@6904C
	push	ax	;@6904F
	call	dword ptr ds:[89FCh]	;@69050
	mov	dx, word ptr [bp-2]	;@69054
	mov	ax, word ptr [bp-4]	;@69057
	mov	cl, 18h	;@6905A
	call	far ptr PM_003E3	;@6905C
	push	ax	;@69061
	call	dword ptr ds:[89FCh]	;@69062
	inc	di	;@69066
	mov	es, word ptr ds:[88A4h]	;@69067
	mov	si, word ptr es:[si]	;@6906B
@@5:	cmp	di, word ptr [bp-8]	;@6906E
	jl	@@4	;@69071
@@6:	xor	di, di	;@69073
	mov	si, word ptr [bp-6]	;@69075
	jmp	short @@8	;@69078
@@7:	mov	es, word ptr ds:[88A4h]	;@6907A
	push	word ptr es:[si+6]	;@6907E
	call	dword ptr ds:[8A2Ch]	;@69082
	inc	di	;@69086
	mov	es, word ptr ds:[88A4h]	;@69087
	mov	si, word ptr es:[si]	;@6908B
@@8:	cmp	di, word ptr [bp-8]	;@6908E
	jl	@@7	;@69091
	pop	di	;@69093
	pop	si	;@69094
	mov	sp, bp	;@69095
	pop	bp	;@69097
	dec	bp	;@69098
	ret	2	;@69099
EMIT_SWITCH_JUMP_TABLE:	inc	bp	;@6909C
	push	bp	;@6909D
	mov	bp, sp	;@6909E
	sub	sp, 0Ah	;@690A0
	push	si	;@690A3
	push	di	;@690A4
	mov	si, word ptr [bp+4]	;@690A5
	mov	es, word ptr ds:[8870h]	;@690A8
	mov	di, word ptr es:[si+12h]	;@690AC
	mov	ax, word ptr es:[si+14h]	;@690B0
	mov	word ptr [bp-0Ah], ax	;@690B4
	cmp	byte ptr ds:[1712h], 0	;@690B7
	je	@@1	;@690BC
	mov	ax, 2	;@690BE
	push	ax	;@690C1
	call	dword ptr ds:[89F0h]	;@690C2
@@1:	push	si	;@690C6
	call	dword ptr ds:[8A30h]	;@690C7
	mov	word ptr [bp-6], 0	;@690CB
	mov	word ptr [bp-8], 0	;@690D0
	mov	es, word ptr ds:[88A4h]	;@690D5
	mov	ax, word ptr es:[di+4]	;@690D9
	mov	dx, word ptr es:[di+2]	;@690DD
	mov	word ptr [bp-2], ax	;@690E1
	mov	word ptr [bp-4], dx	;@690E4
	jmp	short @@5	;@690E7
@@2:	add	word ptr [bp-4], 1	;@690E9
	adc	word ptr [bp-2], 0	;@690ED
	mov	es, word ptr ds:[8870h]	;@690F1
	push	word ptr es:[si+10h]	;@690F5
	call	dword ptr ds:[8A2Ch]	;@690F9
@@3:	mov	es, word ptr ds:[88A4h]	;@690FD
	mov	ax, word ptr es:[di+4]	;@69101
	mov	dx, word ptr es:[di+2]	;@69105
	cmp	ax, word ptr [bp-2]	;@69109
	jg	@@2	;@6910C
	jne	@@4	;@6910E
	cmp	dx, word ptr [bp-4]	;@69110
	ja	@@2	;@69113
@@4:	mov	es, word ptr ds:[88A4h]	;@69115
	push	word ptr es:[di+6]	;@69119
	call	dword ptr ds:[8A2Ch]	;@6911D
	add	word ptr [bp-4], 1	;@69121
	adc	word ptr [bp-2], 0	;@69125
	add	word ptr [bp-8], 1	;@69129
	adc	word ptr [bp-6], 0	;@6912D
	mov	es, word ptr ds:[88A4h]	;@69131
	mov	di, word ptr es:[di]	;@69135
@@5:	mov	ax, word ptr [bp-0Ah]	;@69138
	cwd	;@6913B
	cmp	dx, word ptr [bp-6]	;@6913C
	jg	@@3	;@6913F
	jne	@@6	;@69141
	cmp	ax, word ptr [bp-8]	;@69143
	ja	@@3	;@69146
@@6:	pop	di	;@69148
	pop	si	;@69149
	mov	sp, bp	;@6914A
	pop	bp	;@6914C
	dec	bp	;@6914D
	ret	2	;@6914E
EMIT_SWITCH_TABLES_O152:	push	bp	;@69151
	mov	bp, sp	;@69152
	push	si	;@69154
	mov	si, word ptr ds:[8D36h]	;@69155
	jmp	short @@4	;@69159
@@1:	mov	es, word ptr ds:[8870h]	;@6915B
	cmp	word ptr es:[si], 1	;@6915F
	jne	@@2	;@69163
	push	si	;@69165
	call	EMIT_SWITCH_VALUE_TABLE	;@69166
	jmp	short @@3	;@69169
@@2:	push	si	;@6916B
	call	EMIT_SWITCH_JUMP_TABLE	;@6916C
@@3:	mov	es, word ptr ds:[8870h]	;@6916F
	mov	si, word ptr es:[si+0Ch]	;@69173
@@4:	or	si, si	;@69177
	jne	@@1	;@69179
	pop	si	;@6917B
	pop	bp	;@6917C
	retf	;@6917D
O152	ends

G6917E	segment byte public 'CODE'
	db	0EDh, 3, 0CFh, 3, 0CAh, 3, 0A2h, 3, 9Ch, 3, 7Fh, 3, 79h, 3, 59h	;@6917E
	db	3, 53h, 3, 41h, 3, 24h, 3, 0Fh, 3, 0E6h, 2, 0E0h, 2, 0C4h, 2, 0BEh
	db	2, 0AAh, 2, 8Dh, 2, 86h, 2, 46h, 2, 37h, 2, 31h, 2, 18h, 2, 3
	db	2, 0E7h, 1, 0D2h, 1, 0C0h, 1, 0B8h, 1, 61h, 1, 3Ch, 1, 0E0h, 0
	db	0C5h, 0, 9Eh, 0, 0F1h, 7, 0C3h, 7, 0ABh, 7, 0A2h, 7, 65h, 7, 5Dh
	db	7, 30h, 7, 2Ah, 7, 6, 7, 0FEh, 6, 0D1h, 6, 9Eh, 6, 83h, 6, 6Fh
	db	6, 0Ch, 6, 0FEh, 5, 0D3h, 5, 0C2h, 5, 94h, 5, 8Eh, 5, 6Dh, 5, 68h
	db	5, 43h, 5, 3Dh, 5, 1Dh, 5, 15h, 5, 0C2h, 4, 0B1h, 4, 0A8h, 4, 92h
	db	4, 62h, 4, 43h, 4, 35h, 4, 10h, 4, 0Ah, 4, 0CFh, 0Ah, 80h, 0Ah
	db	0D9h, 9, 0D4h, 9, 8Ah, 9, 85h, 9, 57h, 9, 42h, 9, 1Dh, 9, 0Ah
	db	9, 0F2h, 8, 0DDh, 8, 0BAh, 8, 8Fh, 8, 74h, 8, 5Fh, 8, 4Ah, 8, 32h
	db	8, 0, 0, 0, 0, 0, 0
G6917E	ends

O153	segment para public 'CODE'
	assume	cs:O153
BEGIN_CODE_STREAM_O153:	push	bp	;@69230
	mov	bp, sp	;@69231
	mov	word ptr ds:[5386h], 0	;@69233
	mov	word ptr ds:[8A66h], 0	;@69239
	mov	word ptr ds:[8A64h], 2	;@6923F
	mov	word ptr ds:[8A5Ch], 0	;@69245
	mov	word ptr ds:[8A5Eh], 0	;@6924B
	push	word ptr ds:[88F2h]	;@69251
	call	dword ptr ds:[89F4h]	;@69255
	nop	;@69259
	push	cs	;@6925A
	call	NEW_CODE_FRAGMENT_O153	;@6925B
	db	81h, 0Eh, 0EEh, 88h, 4, 0	; or word ptr ds:[88EEh], 4	;@6925E
	pop	bp	;@69264
	retf	;@69265
NEW_CODE_FRAGMENT_O153:	push	bp	;@69266
	mov	bp, sp	;@69267
	push	ds	;@69269
	mov	ax, 8A60h	;@6926A
	push	ax	;@6926D
	mov	ax, 18h	;@6926E
	push	ax	;@69271
	call	far ptr PM_0BF8F	;@69272
	mov	word ptr ds:[8D38h], ax	;@69277
	mov	bx, word ptr ds:[8ABEh]	;@6927A
	mov	es, word ptr ds:[8AB0h]	;@6927E
	mov	ax, word ptr es:[bx+0Ch]	;@69282
	mov	bx, word ptr ds:[8D38h]	;@69286
	mov	es, word ptr ds:[8A60h]	;@6928A
	mov	word ptr es:[bx+6], ax	;@6928E
	mov	ax, word ptr ds:[8A5Ch]	;@69292
	mov	word ptr es:[bx+2], ax	;@69295
	mov	word ptr es:[bx+0Eh], 0	;@69299
	mov	ax, word ptr ds:[8A64h]	;@6929F
	mov	word ptr es:[bx+0Ch], ax	;@692A2
	mov	word ptr es:[bx], 0	;@692A6
	mov	word ptr es:[bx+8], 100h	;@692AB
	mov	word ptr es:[bx+12h], 0	;@692B1
	mov	word ptr es:[bx+14h], 0	;@692B7
	mov	word ptr es:[bx+16h], 0	;@692BD
	pop	bp	;@692C3
	retf	;@692C4
CLOSE_CODE_FRAGMENT_O153:	push	bp	;@692C5
	mov	bp, sp	;@692C6
	mov	bx, word ptr ds:[8D38h]	;@692C8
	mov	es, word ptr ds:[8A60h]	;@692CC
	cmp	word ptr es:[bx+0Eh], -1	;@692D0
	je	@@1	;@692D5
	mov	bx, word ptr ds:[8ABEh]	;@692D7
	mov	es, word ptr ds:[8AB0h]	;@692DB
	mov	ax, word ptr es:[bx+0Ch]	;@692DF
	mov	bx, word ptr ds:[8D38h]	;@692E3
	mov	es, word ptr ds:[8A60h]	;@692E7
	sub	ax, word ptr es:[bx+6]	;@692EB
	mov	word ptr es:[bx+4], ax	;@692EF
	cmp	byte ptr ds:[1734h], 0	;@692F3
	je	@@1	;@692F8
	mov	ax, word ptr ds:[8A5Ch]	;@692FA
	sub	ax, word ptr es:[bx+2]	;@692FD
	mov	word ptr es:[bx+0Eh], ax	;@69301
@@1:	pop	bp	;@69305
	retf	;@69306
START_NEXT_FRAGMENT_O153:	push	bp	;@69307
	mov	bp, sp	;@69308
	push	si	;@6930A
	mov	bx, word ptr ds:[8D38h]	;@6930B
	mov	es, word ptr ds:[8A60h]	;@6930F
	mov	ax, word ptr es:[bx+6]	;@69313
	xor	dx, dx	;@69317
	mov	bx, word ptr ds:[8ABEh]	;@69319
	mov	es, word ptr ds:[8AB0h]	;@6931D
	cmp	dx, word ptr es:[bx+0Eh]	;@69321
	jne	@@1	;@69325
	cmp	ax, word ptr es:[bx+0Ch]	;@69327
	jne	@@1	;@6932B
	mov	bx, word ptr ds:[8D38h]	;@6932D
	mov	es, word ptr ds:[8A60h]	;@69331
	cmp	word ptr es:[bx+0Eh], -1	;@69335
	jne	@@2	;@6933A
@@1:	mov	si, word ptr ds:[8D38h]	;@6933C
	push	cs	;@69340
	call	CLOSE_CODE_FRAGMENT_O153	;@69341
	push	cs	;@69344
	call	NEW_CODE_FRAGMENT_O153	;@69345
	mov	es, word ptr ds:[8A60h]	;@69348
	mov	ax, word ptr ds:[8D38h]	;@6934C
	mov	word ptr es:[si], ax	;@6934F
@@2:	pop	si	;@69352
	pop	bp	;@69353
	retf	;@69354
ADD_FIXUP_O153:	push	bp	;@69355
	mov	bp, sp	;@69356
	push	si	;@69358
	push	ds	;@69359
	mov	ax, 8A60h	;@6935A
	push	ax	;@6935D
	mov	ax, 6	;@6935E
	push	ax	;@69361
	call	far ptr PM_0BF8F	;@69362
	mov	si, ax	;@69367
	mov	bx, word ptr ds:[8ABEh]	;@69369
	mov	es, word ptr ds:[8AB0h]	;@6936D
	mov	ax, word ptr es:[bx+0Ch]	;@69371
	mov	bx, word ptr ds:[8D38h]	;@69375
	mov	es, word ptr ds:[8A60h]	;@69379
	sub	ax, word ptr es:[bx+6]	;@6937D
	mov	word ptr es:[si], ax	;@69381
	mov	ax, word ptr [bp+6]	;@69384
	mov	word ptr es:[si+2], ax	;@69387
	mov	ax, word ptr [bp+8]	;@6938B
	mov	word ptr es:[si+4], ax	;@6938E
	inc	word ptr es:[bx+0Eh]	;@69392
	pop	si	;@69396
	pop	bp	;@69397
	retf	4	;@69398
INSERT_OFFSET_MARK_FRAGMENT_O153:	push	bp	;@6939B
	mov	bp, sp	;@6939C
	push	cs	;@6939E
	call	START_NEXT_FRAGMENT_O153	;@6939F
	mov	bx, word ptr ds:[8D38h]	;@693A2
	mov	es, word ptr ds:[8A60h]	;@693A6
	mov	word ptr es:[bx+0Eh], 0FFFFh	;@693AA
	mov	word ptr es:[bx+4], 0FFFFh	;@693B0
	push	cs	;@693B6
	call	START_NEXT_FRAGMENT_O153	;@693B7
	pop	bp	;@693BA
	retf	;@693BB
INSERT_NODE_MARK_FRAGMENT_O153:	push	bp	;@693BC
	mov	bp, sp	;@693BD
	push	si	;@693BF
	mov	si, word ptr [bp+6]	;@693C0
	cmp	byte ptr ds:[1734h], 0	;@693C3
	je	@@1	;@693C8
	push	si	;@693CA
	call	dword ptr ds:[8330h]	;@693CB
	jmp	short @@2	;@693CF
@@1:	push	cs	;@693D1
	call	START_NEXT_FRAGMENT_O153	;@693D2
	mov	bx, word ptr ds:[8D38h]	;@693D5
	mov	es, word ptr ds:[8A60h]	;@693D9
	mov	word ptr es:[bx+0Eh], 0FFFFh	;@693DD
	mov	word ptr es:[bx+4], si	;@693E3
	push	cs	;@693E7
	call	START_NEXT_FRAGMENT_O153	;@693E8
@@2:	pop	si	;@693EB
	pop	bp	;@693EC
	retf	2	;@693ED
DEFINE_LABEL_ENTRY_O153:	push	bp	;@693F0
	mov	bp, sp	;@693F1
	push	word ptr [bp+6]	;@693F3
	nop	;@693F6
	push	cs	;@693F7
	call	DEFINE_LABEL_O153	;@693F8
	pop	bp	;@693FB
	retf	2	;@693FC
ADD_JUMP_O153:	push	bp	;@693FF
	mov	bp, sp	;@69400
	push	si	;@69402
	push	di	;@69403
	mov	si, word ptr [bp+0Ah]	;@69404
	mov	di, word ptr [bp+8]	;@69407
	mov	dx, 2	;@6940A
	cmp	si, 18h	;@6940D
	je	@@2	;@69410
	cmp	si, 14h	;@69412
	jl	@@1	;@69415
	cmp	si, 17h	;@69417
	jle	@@2	;@6941A
@@1:	cmp	word ptr [bp+6], 0	;@6941C
	je	@@3	;@69420
@@2:	or	si, 100h	;@69422
	and	si, 0FDFFh	;@69426
	jmp	short @@6	;@6942A
@@3:	cmp	si, 1	;@6942C
	jne	@@4	;@6942F
	mov	ax, 3	;@69431
	jmp	short @@5	;@69434
@@4:	mov	ax, 5	;@69436
@@5:	mov	dx, ax	;@69439
@@6:	mov	bx, word ptr ds:[8D38h]	;@6943B
	mov	es, word ptr ds:[8A60h]	;@6943F
	mov	word ptr es:[bx+8], si	;@69443
	mov	ax, dx	;@69447
	mov	bx, word ptr ds:[8ABEh]	;@69449
	mov	es, word ptr ds:[8AB0h]	;@6944D
	add	word ptr es:[bx+0Ch], ax	;@69451
	adc	word ptr es:[bx+0Eh], 0	;@69455
	mov	es, word ptr ds:[8870h]	;@6945A
	cmp	word ptr es:[di+1Eh], -1	;@6945E
	je	@@7	;@69463
	mov	ax, word ptr es:[di+1Eh]	;@69465
	mov	bx, word ptr ds:[8D38h]	;@69469
	mov	es, word ptr ds:[8A60h]	;@6946D
	mov	word ptr es:[bx+0Ah], ax	;@69471
	jmp	short @@8	;@69475
@@7:	mov	es, word ptr ds:[8870h]	;@69477
	mov	ax, word ptr es:[di+1Ah]	;@6947B
	mov	bx, word ptr ds:[8D38h]	;@6947F
	mov	es, word ptr ds:[8A60h]	;@69483
	mov	word ptr es:[bx+0Ah], ax	;@69487
	mov	es, word ptr ds:[8870h]	;@6948B
	mov	ax, word ptr ds:[8D38h]	;@6948F
	mov	word ptr es:[di+1Ah], ax	;@69492
@@8:	pop	di	;@69496
	pop	si	;@69497
	pop	bp	;@69498
	retf	6	;@69499
DEFINE_LABEL_O153:	push	bp	;@6949C
	mov	bp, sp	;@6949D
	push	si	;@6949F
	push	di	;@694A0
	push	cs	;@694A1
	call	START_NEXT_FRAGMENT_O153	;@694A2
	mov	bx, word ptr [bp+6]	;@694A5
	mov	es, word ptr ds:[8870h]	;@694A8
	mov	ax, word ptr ds:[8D38h]	;@694AC
	mov	word ptr es:[bx+1Eh], ax	;@694AF
	mov	si, word ptr es:[bx+1Ah]	;@694B3
	jmp	short @@2	;@694B7
@@1:	mov	es, word ptr ds:[8A60h]	;@694B9
	mov	di, word ptr es:[si+0Ah]	;@694BD
	mov	ax, word ptr ds:[8D38h]	;@694C1
	mov	word ptr es:[si+0Ah], ax	;@694C4
	mov	si, di	;@694C8
@@2:	or	si, si	;@694CA
	jne	@@1	;@694CC
	pop	di	;@694CE
	pop	si	;@694CF
	pop	bp	;@694D0
	retf	2	;@694D1
WRITE_ASM_LISTING:	inc	bp	;@694D4
	push	bp	;@694D5
	mov	bp, sp	;@694D6
	sub	sp, 0Ah	;@694D8
	push	si	;@694DB
	push	di	;@694DC
	push	word ptr ds:[88F6h]	;@694DD
	push	word ptr ds:[88F4h]	;@694E1
	push	word ptr ds:[88FAh]	;@694E5
	push	word ptr ds:[88F8h]	;@694E9
	call	far ptr PM_0B70F_358	;@694ED
	mov	word ptr [bp-2], 2	;@694F2
	jmp	@@21	;@694F7
@@1:	mov	bx, word ptr [bp-2]	;@694FA
	mov	es, word ptr ds:[8A60h]	;@694FD
	test	word ptr es:[bx+16h], 1	;@69501
	je	@@2	;@69507
	mov	al, 40h	;@69509
	push	ax	;@6950B
	call	far ptr PM_00AB4	;@6950C
	push	word ptr ds:[8911h]	;@69511
	call	far ptr PM_0C764	;@69515
	mov	al, 40h	;@6951A
	push	ax	;@6951C
	call	far ptr PM_00AB4	;@6951D
	push	word ptr [bp-2]	;@69522
	call	far ptr PM_0C764	;@69525
	push	ds	;@6952A
	mov	ax, 542Ah	;@6952B
	push	ax	;@6952E
	call	far ptr PM_00A93	;@6952F
@@2:	mov	bx, word ptr [bp-2]	;@69534
	mov	es, word ptr ds:[8A60h]	;@69537
	mov	ax, word ptr es:[bx+8]	;@6953B
	mov	word ptr [bp-4], ax	;@6953F
	mov	ax, word ptr es:[bx+0Eh]	;@69542
	mov	word ptr [bp-8], ax	;@69546
	mov	si, word ptr es:[bx+2]	;@69549
	jmp	@@11	;@6954D
@@3:	mov	es, word ptr ds:[8A58h]	;@69550
	cmp	byte ptr es:[si], 0FFh	;@69554
	je	@@4	;@69558
	jmp	@@10	;@6955A
@@4:	inc	si	;@6955D
	dec	word ptr [bp-8]	;@6955E
	mov	bx, si	;@69561
	inc	si	;@69563
	mov	al, byte ptr es:[bx]	;@69564
	mov	ah, 0	;@69567
	cmp	ax, 1	;@69569
	je	@@5	;@6956C
	jmp	@@11	;@6956E
@@5:	xor	di, di	;@69571
	mov	word ptr [bp-0Ah], 0	;@69573
	jmp	short @@7	;@69578
@@6:	mov	ax, di	;@6957A
	mov	cl, 4	;@6957C
	shl	ax, cl	;@6957E
	mov	es, word ptr ds:[8A58h]	;@69580
	mov	dl, byte ptr es:[si]	;@69584
	mov	dh, 0	;@69587
	add	ax, dx	;@69589
	sub	ax, 61h	;@6958B
	mov	di, ax	;@6958E
	inc	si	;@69590
	inc	word ptr [bp-0Ah]	;@69591
@@7:	cmp	word ptr [bp-0Ah], 4	;@69594
	jb	@@6	;@69598
	mov	al, byte ptr ds:[1735h]	;@6959A
	cbw	;@6959D
	or	ax, ax	;@6959E
	jne	@@8	;@695A0
	mov	es, word ptr ds:[8A58h]	;@695A2
	cmp	byte ptr es:[si], 30h	;@695A6
	je	@@8	;@695AA
	push	di	;@695AC
	call	far ptr PM_0B719_358	;@695AD
@@8:	inc	si	;@695B2
	sub	word ptr [bp-8], 5	;@695B3
	cmp	di, word ptr ds:[5386h]	;@695B7
	je	@@11	;@695BB
	mov	word ptr ds:[5386h], di	;@695BD
	cmp	byte ptr ds:[1721h], 0	;@695C1
	jne	@@9	;@695C6
	cmp	byte ptr ds:[1720h], 0	;@695C8
	je	@@11	;@695CD
@@9:	push	ds	;@695CF
	mov	ax, 542Eh	;@695D0
	push	ax	;@695D3
	call	far ptr PM_00A93	;@695D4
	push	di	;@695D9
	call	far ptr PM_0C764	;@695DA
	push	ds	;@695DF
	mov	ax, 542Bh	;@695E0
	push	ax	;@695E3
	call	far ptr PM_00A93	;@695E4
	jmp	short @@11	;@695E9
@@10:	mov	bx, si	;@695EB
	inc	si	;@695ED
	mov	es, word ptr ds:[8A58h]	;@695EE
	mov	al, byte ptr es:[bx]	;@695F2
	push	ax	;@695F5
	call	far ptr PM_00AB4	;@695F6
@@11:	mov	ax, word ptr [bp-8]	;@695FB
	dec	word ptr [bp-8]	;@695FE
	or	ax, ax	;@69601
	je	@@12	;@69603
	jmp	@@3	;@69605
@@12:	mov	word ptr [bp-6], 0	;@69608
	test	word ptr [bp-4], 0F8FFh	;@6960D
	jne	@@13	;@69612
	jmp	@@20	;@69614
@@13:	mov	al, 9	;@69617
	push	ax	;@69619
	call	far ptr PM_00AB4	;@6961A
	cmp	word ptr [bp-4], 118h	;@6961F
	jne	@@14	;@69624
	push	ds	;@69626
	mov	ax, 5439h	;@69627
	push	ax	;@6962A
	call	far ptr PM_00A93	;@6962B
	jmp	@@19	;@69630
@@14:	test	word ptr [bp-4], 100h	;@69633
	jne	@@15	;@69638
	cmp	word ptr [bp-4], 1	;@6963A
	je	@@15	;@6963E
	mov	ax, word ptr [bp-4]	;@69640
	and	ax, 0F9FFh	;@69643
	cmp	ax, 1	;@69646
	jne	@@18	;@69649
@@15:	push	ds	;@6964B
	mov	bx, word ptr [bp-4]	;@6964C
	and	bx, 0F8FFh	;@6964F
	shl	bx, 1	;@69653
	push	word ptr [bx+5388h]	;@69655
	call	far ptr PM_00A93	;@69659
	mov	al, 9	;@6965E
	push	ax	;@69660
	call	far ptr PM_00AB4	;@69661
	test	word ptr [bp-4], 100h	;@69666
	je	@@16	;@6966B
	push	ds	;@6966D
	mov	ax, 543Dh	;@6966E
	push	ax	;@69671
	call	far ptr PM_00A93	;@69672
	jmp	short @@19	;@69677
@@16:	test	word ptr [bp-4], 200h	;@69679
	je	@@17	;@6967E
	push	ds	;@69680
	mov	ax, 5444h	;@69681
	push	ax	;@69684
	call	far ptr PM_00A93	;@69685
	jmp	short @@19	;@6968A
@@17:	test	word ptr [bp-4], 400h	;@6968C
	je	@@19	;@69691
	push	ds	;@69693
	mov	ax, 544Eh	;@69694
	push	ax	;@69697
	call	far ptr PM_00A93	;@69698
	jmp	short @@19	;@6969D
@@18:	push	ds	;@6969F
	push	word ptr [bp-4]	;@696A0
	call	far ptr PM_0C4FC	;@696A3
	shl	ax, 1	;@696A8
	mov	bx, ax	;@696AA
	push	word ptr [bx+5388h]	;@696AC
	call	far ptr PM_00A93	;@696B0
	push	ds	;@696B5
	mov	ax, 5457h	;@696B6
	push	ax	;@696B9
	call	far ptr PM_00A93	;@696BA
	push	word ptr ds:[5384h]	;@696BF
	call	far ptr PM_0C764	;@696C3
	push	ds	;@696C8
	mov	ax, 542Bh	;@696C9
	push	ax	;@696CC
	call	far ptr PM_00A93	;@696CD
	push	ds	;@696D2
	mov	ax, 545Bh	;@696D3
	push	ax	;@696D6
	nop	;@696D7
	push	cs	;@696D8
	call	PUT_CODE_STRING_O153	;@696D9
	mov	word ptr [bp-6], 1	;@696DC
@@19:	push	ds	;@696E1
	mov	ax, 5459h	;@696E2
	push	ax	;@696E5
	call	far ptr PM_00A93	;@696E6
	push	word ptr ds:[8911h]	;@696EB
	call	far ptr PM_0C764	;@696EF
	mov	al, 40h	;@696F4
	push	ax	;@696F6
	call	far ptr PM_00AB4	;@696F7
	mov	bx, word ptr [bp-2]	;@696FC
	mov	es, word ptr ds:[8A60h]	;@696FF
	push	word ptr es:[bx+0Ah]	;@69703
	call	far ptr PM_0C764	;@69707
	push	ds	;@6970C
	mov	ax, 542Bh	;@6970D
	push	ax	;@69710
	call	far ptr PM_00A93	;@69711
	cmp	word ptr [bp-6], 0	;@69716
	je	@@20	;@6971A
	push	ds	;@6971C
	mov	ax, 5458h	;@6971D
	push	ax	;@69720
	call	far ptr PM_00A93	;@69721
	mov	ax, word ptr ds:[5384h]	;@69726
	inc	word ptr ds:[5384h]	;@69729
	push	ax	;@6972D
	call	far ptr PM_0C764	;@6972E
	push	ds	;@69733
	mov	ax, 542Ah	;@69734
	push	ax	;@69737
	call	far ptr PM_00A93	;@69738
@@20:	mov	es, word ptr ds:[8A60h]	;@6973D
	mov	bx, word ptr [bp-2]	;@69741
	mov	ax, word ptr es:[bx]	;@69744
	mov	word ptr [bp-2], ax	;@69747
@@21:	cmp	word ptr [bp-2], 0	;@6974A
	je	@@22	;@6974E
	jmp	@@1	;@69750
@@22:	call	far ptr PM_0B732	;@69753
	pop	di	;@69758
	pop	si	;@69759
	mov	sp, bp	;@6975A
	pop	bp	;@6975C
	dec	bp	;@6975D
	ret	;@6975E
WRITE_OBJECT_CODE:	inc	bp	;@6975F
	push	bp	;@69760
	mov	bp, sp	;@69761
	sub	sp, 12h	;@69763
	push	si	;@69766
	push	di	;@69767
	mov	word ptr [bp-2], 1	;@69768
	mov	di, 2	;@6976D
	mov	es, word ptr ds:[8A60h]	;@69770
	mov	ax, word ptr es:[di+6]	;@69774
	mov	bx, word ptr ds:[8ABEh]	;@69778
	mov	es, word ptr ds:[8AB0h]	;@6977C
	mov	word ptr es:[bx+0Eh], 0	;@69780
	mov	word ptr es:[bx+0Ch], ax	;@69786
	jmp	@@27	;@6978A
@@1:	mov	es, word ptr ds:[8A60h]	;@6978D
	cmp	word ptr es:[di+0Eh], -1	;@69791
	jne	@@5	;@69796
	cmp	word ptr es:[di+4], -1	;@69798
	jne	@@4	;@6979D
	push	word ptr es:[di+6]	;@6979F
	call	dword ptr ds:[832Ch]	;@697A3
	cmp	word ptr [bp-2], 0	;@697A7
	jne	@@2	;@697AB
	jmp	@@26	;@697AD
@@2:	cmp	byte ptr ds:[1720h], 0	;@697B0
	je	@@3	;@697B5
	call	dword ptr ds:[82F4h]	;@697B7
@@3:	mov	word ptr [bp-2], 0	;@697BB
	jmp	@@26	;@697C0
@@4:	mov	es, word ptr ds:[8A60h]	;@697C3
	push	word ptr es:[di+4]	;@697C7
	call	dword ptr ds:[8330h]	;@697CB
	jmp	@@26	;@697CF
@@5:	cmp	byte ptr ds:[1720h], 0	;@697D2
	je	@@6	;@697D7
	mov	es, word ptr ds:[8A60h]	;@697D9
	cmp	word ptr es:[di+4], 0	;@697DD
	je	@@6	;@697E2
	push	word ptr es:[di+6]	;@697E4
	call	far ptr PM_STRIP_CV_QUALIFIERS	;@697E8
@@6:	mov	es, word ptr ds:[8A60h]	;@697ED
	mov	ax, word ptr es:[di+8]	;@697F1
	mov	word ptr [bp-4], ax	;@697F5
	cmp	word ptr [bp-4], 100h	;@697F8
	jne	@@7	;@697FD
	mov	word ptr [bp-6], 0	;@697FF
	jmp	short @@11	;@69804
@@7:	cmp	word ptr [bp-4], 118h	;@69806
	jne	@@8	;@6980B
	mov	word ptr [bp-6], 2	;@6980D
	jmp	short @@11	;@69812
@@8:	test	word ptr [bp-4], 100h	;@69814
	je	@@9	;@69819
	mov	word ptr [bp-6], 2	;@6981B
	jmp	short @@11	;@69820
@@9:	cmp	word ptr [bp-4], 1	;@69822
	jne	@@10	;@69826
	mov	word ptr [bp-6], 3	;@69828
	jmp	short @@11	;@6982D
@@10:	mov	word ptr [bp-6], 5	;@6982F
@@11:	mov	es, word ptr ds:[8A60h]	;@69834
	mov	ax, word ptr es:[di+4]	;@69838
	sub	ax, word ptr [bp-6]	;@6983C
	mov	word ptr [bp-0Ah], ax	;@6983F
	mov	si, word ptr es:[di+0Ch]	;@69842
	mov	ax, word ptr es:[di+0Eh]	;@69846
	mov	word ptr [bp-0Eh], ax	;@6984A
	mov	ax, word ptr es:[di+2]	;@6984D
	mov	word ptr [bp-12h], ax	;@69851
	mov	word ptr [bp-10h], 0	;@69854
	jmp	@@18	;@69859
@@12:	cmp	word ptr [bp-0Eh], 0	;@6985C
	je	@@13	;@69860
	mov	es, word ptr ds:[8A60h]	;@69862
	mov	ax, word ptr es:[si]	;@69866
	sub	ax, word ptr [bp-10h]	;@69869
	jmp	short @@14	;@6986C
@@13:	mov	ax, word ptr [bp-0Ah]	;@6986E
@@14:	mov	word ptr [bp-0Ch], ax	;@69871
	mov	ax, word ptr [bp-0Ch]	;@69874
	add	word ptr [bp-10h], ax	;@69877
	sub	word ptr [bp-0Ah], ax	;@6987A
	jmp	short @@16	;@6987D
@@15:	mov	bx, word ptr [bp-12h]	;@6987F
	inc	word ptr [bp-12h]	;@69882
	mov	es, word ptr ds:[8A58h]	;@69885
	mov	al, byte ptr es:[bx]	;@69889
	push	ax	;@6988C
	call	far ptr PM_NEW_RECORD_TYPE_488	;@6988D
@@16:	mov	ax, word ptr [bp-0Ch]	;@69892
	dec	word ptr [bp-0Ch]	;@69895
	or	ax, ax	;@69898
	jne	@@15	;@6989A
	cmp	word ptr [bp-0Eh], 0	;@6989C
	je	@@18	;@698A0
	mov	es, word ptr ds:[8A60h]	;@698A2
	cmp	word ptr es:[si+4], 5	;@698A6
	jne	@@17	;@698AB
	cmp	word ptr es:[si+2], 0	;@698AD
	je	@@17	;@698B2
	mov	ax, word ptr es:[si+2]	;@698B4
	mov	dx, ax	;@698B8
	mov	bx, dx	;@698BA
	mov	es, word ptr ds:[8870h]	;@698BC
	mov	ax, word ptr es:[bx+1Eh]	;@698C0
	mov	cx, ax	;@698C4
	mov	bx, cx	;@698C6
	mov	es, word ptr ds:[8A60h]	;@698C8
	mov	ax, word ptr es:[bx+6]	;@698CC
	mov	word ptr es:[si+2], ax	;@698D0
@@17:	mov	es, word ptr ds:[8A60h]	;@698D4
	push	word ptr es:[si+4]	;@698D8
	push	word ptr es:[si+2]	;@698DC
	call	far ptr PM_PARSE_FUNCTION_DECLARATOR	;@698E0
	add	si, 6	;@698E5
	dec	word ptr [bp-0Eh]	;@698E8
@@18:	cmp	word ptr [bp-0Ah], 0	;@698EB
	je	@@19	;@698EF
	jmp	@@12	;@698F1
@@19:	cmp	word ptr [bp-4], 100h	;@698F4
	jne	@@20	;@698F9
	jmp	@@26	;@698FB
@@20:	mov	es, word ptr ds:[8A60h]	;@698FE
	mov	ax, word ptr es:[di+6]	;@69902
	add	ax, word ptr es:[di+4]	;@69906
	mov	bx, word ptr es:[di+0Ah]	;@6990A
	mov	dx, word ptr es:[bx+6]	;@6990E
	sub	dx, ax	;@69912
	mov	word ptr [bp-8], dx	;@69914
	cmp	word ptr [bp-4], 118h	;@69917
	jne	@@21	;@6991C
	mov	bx, word ptr es:[di+0Ah]	;@6991E
	mov	ax, word ptr es:[bx+6]	;@69922
	mov	word ptr [bp-8], ax	;@69926
	mov	ax, 5	;@69929
	push	ax	;@6992C
	xor	ax, ax	;@6992D
	push	ax	;@6992F
	call	far ptr PM_PARSE_FUNCTION_DECLARATOR	;@69930
	jmp	short @@24	;@69935
@@21:	test	word ptr [bp-4], 100h	;@69937
	je	@@22	;@6993C
	mov	bx, word ptr [bp-4]	;@6993E
	and	bx, 0FEFFh	;@69941
	mov	al, byte ptr [bx+53B8h]	;@69945
	push	ax	;@69949
	call	far ptr PM_NEW_RECORD_TYPE_488	;@6994A
	mov	al, byte ptr [bp-8]	;@6994F
	jmp	short @@25	;@69952
@@22:	cmp	word ptr [bp-4], 1	;@69954
	je	@@23	;@69958
	push	word ptr [bp-4]	;@6995A
	call	far ptr PM_0C4FC	;@6995D
	mov	bx, ax	;@69962
	mov	al, byte ptr [bx+53B8h]	;@69964
	push	ax	;@69968
	call	far ptr PM_NEW_RECORD_TYPE_488	;@69969
	mov	al, 3	;@6996E
	push	ax	;@69970
	call	far ptr PM_NEW_RECORD_TYPE_488	;@69971
@@23:	mov	al, 0E9h	;@69976
	push	ax	;@69978
	call	far ptr PM_NEW_RECORD_TYPE_488	;@69979
@@24:	mov	al, byte ptr [bp-8]	;@6997E
	and	al, 0FFh	;@69981
	push	ax	;@69983
	call	far ptr PM_NEW_RECORD_TYPE_488	;@69984
	mov	ax, word ptr [bp-8]	;@69989
	mov	cl, 8	;@6998C
	sar	ax, cl	;@6998E
@@25:	push	ax	;@69990
	call	far ptr PM_NEW_RECORD_TYPE_488	;@69991
@@26:	mov	es, word ptr ds:[8A60h]	;@69996
	mov	di, word ptr es:[di]	;@6999A
@@27:	or	di, di	;@6999D
	je	@@28	;@6999F
	jmp	@@1	;@699A1
@@28:	cmp	byte ptr ds:[1720h], 0	;@699A4
	je	@@29	;@699A9
	call	far ptr PM_0C208	;@699AB
@@29:	pop	di	;@699B0
	pop	si	;@699B1
	mov	sp, bp	;@699B2
	pop	bp	;@699B4
	dec	bp	;@699B5
	ret	;@699B6
SHRINK_JUMPS_AND_EMIT_O153:	push	bp	;@699B7
	mov	bp, sp	;@699B8
	sub	sp, 0Ah	;@699BA
	push	si	;@699BD
	push	di	;@699BE
	push	cs	;@699BF
	call	CLOSE_CODE_FRAGMENT_O153	;@699C0
@@1:	mov	word ptr [bp-0Ah], 0	;@699C3
	mov	al, 0	;@699C8
	mov	byte ptr [bp-2], al	;@699CA
	mov	byte ptr [bp-1], al	;@699CD
	mov	si, 2	;@699D0
	jmp	@@11	;@699D3
@@2:	mov	es, word ptr ds:[8A60h]	;@699D6
	mov	ax, word ptr [bp-0Ah]	;@699DA
	sub	word ptr es:[si+6], ax	;@699DD
	cmp	word ptr es:[si+0Eh], -1	;@699E1
	jne	@@3	;@699E6
	jmp	@@10	;@699E8
@@3:	mov	es, word ptr ds:[8A60h]	;@699EB
	mov	ax, word ptr es:[si+8]	;@699EF
	mov	word ptr [bp-8], ax	;@699F3
	test	word ptr [bp-8], 0F8FFh	;@699F6
	je	@@4	;@699FB
	mov	bx, word ptr es:[si+0Ah]	;@699FD
	db	26h, 81h, 4Fh, 16h, 1, 0	; or word ptr es:[bx+16h], 1	;@69A01
@@4:	db	0F7h, 46h, 0F8h, 0, 7	; test word ptr [bp-8], 700h	;@69A07
	jne	@@10	;@69A0C
	mov	es, word ptr ds:[8A60h]	;@69A0E
	mov	ax, word ptr es:[si+6]	;@69A12
	mov	word ptr [bp-4], ax	;@69A16
	mov	bx, word ptr es:[si+0Ah]	;@69A19
	mov	ax, word ptr es:[bx+6]	;@69A1D
	mov	cx, ax	;@69A21
	cmp	ax, word ptr [bp-4]	;@69A23
	jbe	@@5	;@69A26
	mov	ax, word ptr [bp-0Ah]	;@69A28
	add	ax, 3	;@69A2B
	sub	cx, ax	;@69A2E
@@5:	mov	es, word ptr ds:[8A60h]	;@69A30
	mov	ax, word ptr [bp-4]	;@69A34
	add	ax, word ptr es:[si+4]	;@69A37
	sub	ax, 3	;@69A3B
	mov	dx, cx	;@69A3E
	sub	dx, ax	;@69A40
	mov	di, dx	;@69A42
	cmp	word ptr [bp-8], 1	;@69A44
	jne	@@6	;@69A48
	dec	di	;@69A4A
	dec	di	;@69A4B
	mov	ax, cx	;@69A4C
	cmp	ax, word ptr [bp-4]	;@69A4E
	jbe	@@6	;@69A51
	inc	di	;@69A53
	inc	di	;@69A54
@@6:	cmp	di, -80h	;@69A55
	jl	@@9	;@69A58
	cmp	di, 7Fh	;@69A5A
	jge	@@9	;@69A5D
	mov	byte ptr [bp-1], 1	;@69A5F
	cmp	word ptr [bp-8], 1	;@69A63
	jne	@@7	;@69A67
	mov	ax, 1	;@69A69
	jmp	short @@8	;@69A6C
@@7:	mov	ax, 3	;@69A6E
@@8:	mov	word ptr [bp-6], ax	;@69A71
	mov	es, word ptr ds:[8A60h]	;@69A74
	or	word ptr es:[si+8], 100h	;@69A78
	sub	word ptr es:[si+4], ax	;@69A7E
	add	word ptr [bp-0Ah], ax	;@69A82
	jmp	short @@10	;@69A85
@@9:	mov	byte ptr [bp-2], 1	;@69A87
@@10:	mov	es, word ptr ds:[8A60h]	;@69A8B
	mov	si, word ptr es:[si]	;@69A8F
@@11:	or	si, si	;@69A92
	je	@@12	;@69A94
	jmp	@@2	;@69A96
@@12:	cmp	byte ptr [bp-1], 0	;@69A99
	je	@@13	;@69A9D
	cmp	byte ptr [bp-2], 0	;@69A9F
	je	@@13	;@69AA3
	jmp	@@1	;@69AA5
@@13:	mov	si, 2	;@69AA8
	jmp	short @@18	;@69AAB
@@14:	mov	es, word ptr ds:[8A60h]	;@69AAD
	cmp	word ptr es:[si+12h], 0	;@69AB1
	je	@@17	;@69AB6
	mov	di, word ptr es:[si+10h]	;@69AB8
	mov	ax, word ptr es:[si+12h]	;@69ABC
	mov	dx, ax	;@69AC0
	jmp	short @@16	;@69AC2
@@15:	mov	es, word ptr ds:[8A60h]	;@69AC4
	mov	ax, word ptr es:[si+6]	;@69AC8
	mov	es, word ptr ds:[88D4h]	;@69ACC
	add	word ptr es:[di+2], ax	;@69AD0
	add	di, 4	;@69AD4
	dec	dx	;@69AD7
@@16:	or	dx, dx	;@69AD8
	jne	@@15	;@69ADA
@@17:	mov	es, word ptr ds:[8A60h]	;@69ADC
	mov	si, word ptr es:[si]	;@69AE0
@@18:	or	si, si	;@69AE3
	jne	@@14	;@69AE5
	db	81h, 26h, 0EEh, 88h, 0FBh, 0FFh	; and word ptr ds:[88EEh], 0FFFBh	;@69AE7
	db	80h, 3Eh, 34h, 17h, 0	; cmp byte ptr ds:[1734h], 0	;@69AED
	je	@@19	;@69AF2
	call	WRITE_ASM_LISTING	;@69AF4
	jmp	short @@20	;@69AF7
@@19:	call	WRITE_OBJECT_CODE	;@69AF9
@@20:	pop	di	;@69AFC
	pop	si	;@69AFD
	mov	sp, bp	;@69AFE
	pop	bp	;@69B00
	retf	;@69B01
PUT_CODE_CHAR_O153:	push	bp	;@69B02
	mov	bp, sp	;@69B03
	test	word ptr ds:[88EEh], 4	;@69B05
	je	@@2	;@69B0B
	mov	bx, word ptr ds:[8ABEh]	;@69B0D
	mov	es, word ptr ds:[8AB0h]	;@69B11
	mov	ax, word ptr es:[bx+4]	;@69B15
	cmp	ax, word ptr ds:[8880h]	;@69B19
	jne	@@2	;@69B1D
	mov	ax, word ptr ds:[8A5Ch]	;@69B1F
	cmp	ax, word ptr ds:[8A5Ah]	;@69B22
	jb	@@1	;@69B26
	push	ds	;@69B28
	mov	ax, 8A58h	;@69B29
	push	ax	;@69B2C
	mov	ax, 1	;@69B2D
	push	ax	;@69B30
	call	far ptr PM_0BF8F	;@69B31
	mov	es, word ptr ds:[8A58h]	;@69B36
	mov	dl, byte ptr [bp+6]	;@69B3A
	mov	bx, ax	;@69B3D
	mov	byte ptr es:[bx], dl	;@69B3F
	jmp	short @@3	;@69B42
@@1:	mov	es, word ptr ds:[8A58h]	;@69B44
	mov	bx, word ptr ds:[8A5Ch]	;@69B48
	mov	al, byte ptr [bp+6]	;@69B4C
	mov	byte ptr es:[bx], al	;@69B4F
	inc	word ptr ds:[8A5Ch]	;@69B52
	jmp	short @@3	;@69B56
@@2:	mov	al, byte ptr [bp+6]	;@69B58
	push	ax	;@69B5B
	call	far ptr PM_00AB4	;@69B5C
@@3:	pop	bp	;@69B61
	retf	2	;@69B62
EMIT_ASM_STATEMENT_O153:	push	bp	;@69B65
	mov	bp, sp	;@69B66
	sub	sp, 20Ah	;@69B68
	push	si	;@69B6C
	push	di	;@69B6D
	mov	si, word ptr [bp+6]	;@69B6E
	mov	word ptr [bp-2], si	;@69B71
	jmp	short @@2	;@69B74
@@1:	inc	word ptr [bp-2]	;@69B76
@@2:	mov	es, word ptr ds:[7A62h]	;@69B79
	mov	bx, word ptr [bp-2]	;@69B7D
	mov	al, byte ptr es:[bx]	;@69B80
	cbw	;@69B83
	mov	bx, ax	;@69B84
	test	byte ptr [bx+5BA1h], 1	;@69B86
	je	@@3	;@69B8B
	mov	bx, word ptr [bp-2]	;@69B8D
	cmp	byte ptr es:[bx], 0	;@69B90
	jne	@@1	;@69B94
@@3:	mov	es, word ptr ds:[7A62h]	;@69B96
	mov	bx, word ptr [bp-2]	;@69B9A
	cmp	byte ptr es:[bx], 0	;@69B9D
	jne	@@4	;@69BA1
	jmp	@@30	;@69BA3
@@4:	cmp	byte ptr es:[bx], 0Dh	;@69BA6
	jne	@@5	;@69BAA
	jmp	@@30	;@69BAC
@@5:	mov	al, byte ptr ds:[1734h]	;@69BAF
	cbw	;@69BB2
	or	ax, ax	;@69BB3
	je	@@6	;@69BB5
	jmp	@@28	;@69BB7
@@6:	lea	ax, [bp-20Ah]	;@69BBA
	mov	word ptr [bp-6], ss	;@69BBE
	mov	word ptr [bp-8], ax	;@69BC1
	push	word ptr [bp-6]	;@69BC4
	push	word ptr [bp-8]	;@69BC7
	push	word ptr ds:[7A62h]	;@69BCA
	push	si	;@69BCE
	call	far ptr PM_0AAA4	;@69BCF
	les	bx, dword ptr [bp-8]	;@69BD4
	cmp	byte ptr es:[bx], 0FFh	;@69BD7
	jne	@@10	;@69BDB
	inc	word ptr [bp-8]	;@69BDD
	les	bx, dword ptr [bp-8]	;@69BE0
	cmp	byte ptr es:[bx], 1	;@69BE3
	jne	@@10	;@69BE7
	mov	word ptr [bp-0Ah], 0	;@69BE9
	xor	di, di	;@69BEE
	jmp	short @@8	;@69BF0
@@7:	inc	word ptr [bp-8]	;@69BF2
	mov	ax, word ptr [bp-0Ah]	;@69BF5
	mov	cl, 4	;@69BF8
	shl	ax, cl	;@69BFA
	les	bx, dword ptr [bp-8]	;@69BFC
	push	ax	;@69BFF
	mov	al, byte ptr es:[bx]	;@69C00
	cbw	;@69C03
	pop	dx	;@69C04
	add	dx, ax	;@69C05
	sub	dx, 61h	;@69C07
	mov	word ptr [bp-0Ah], dx	;@69C0A
	inc	di	;@69C0D
@@8:	cmp	di, 4	;@69C0E
	jb	@@7	;@69C11
	inc	word ptr [bp-8]	;@69C13
	mov	ax, word ptr [bp-0Ah]	;@69C16
	cmp	ax, word ptr ds:[5386h]	;@69C19
	je	@@10	;@69C1D
	mov	word ptr ds:[5386h], ax	;@69C1F
	cmp	byte ptr ds:[1721h], 0	;@69C22
	jne	@@9	;@69C27
	cmp	byte ptr ds:[1720h], 0	;@69C29
	je	@@10	;@69C2E
@@9:	push	word ptr ds:[88F4h]	;@69C30
	push	word ptr [bp-0Ah]	;@69C34
	call	dword ptr ds:[8A0Ch]	;@69C37
@@10:	inc	word ptr [bp-8]	;@69C3B
	push	ss	;@69C3E
	lea	ax, [bp-8]	;@69C3F
	push	ax	;@69C42
	push	word ptr [bp-6]	;@69C43
	push	word ptr [bp-8]	;@69C46
	call	far ptr PM_0A764	;@69C49
	push	ax	;@69C4E
	cmp	byte ptr ds:[1710h], 0	;@69C4F
	jne	@@11	;@69C54
	xor	ax, ax	;@69C56
	jmp	short @@12	;@69C58
@@11:	mov	ax, 1	;@69C5A
@@12:	push	ax	;@69C5D
	call	far ptr PM_05CB6_40	;@69C5E
	mov	word ptr [bp-4], ax	;@69C63
	cmp	word ptr [bp-4], 0	;@69C66
	jne	@@13	;@69C6A
	jmp	@@30	;@69C6C
@@13:	cmp	word ptr [bp-4], 0	;@69C6F
	jl	@@14	;@69C73
	jmp	@@30	;@69C75
@@14:	mov	bx, word ptr [bp-4]	;@69C78
	sub	bx, -0Fh	;@69C7B
	cmp	bx, 0Eh	;@69C7E
	jbe	@@15	;@69C81
	jmp	@@30	;@69C83
@@15:	shl	bx, 1	;@69C86
	jmp	word ptr cs:[bx+0C2Eh]	;@69C88
	mov	ax, 2Bh	;@69C8D
	push	ax	;@69C90
	call	far ptr PM_0061D	;@69C91
	inc	sp	;@69C96
	inc	sp	;@69C97
	jmp	@@30	;@69C98
	mov	ax, 12Eh	;@69C9B
	push	ax	;@69C9E
	call	far ptr PM_0061D	;@69C9F
	inc	sp	;@69CA4
	inc	sp	;@69CA5
	jmp	@@30	;@69CA6
	mov	ax, 12Fh	;@69CA9
	push	ax	;@69CAC
	call	far ptr PM_0061D	;@69CAD
	inc	sp	;@69CB2
	inc	sp	;@69CB3
	jmp	@@30	;@69CB4
	mov	ax, 0F1h	;@69CB7
	push	ax	;@69CBA
	call	far ptr PM_0061D	;@69CBB
	inc	sp	;@69CC0
	inc	sp	;@69CC1
	jmp	@@30	;@69CC2
	mov	ax, 0F7h	;@69CC5
	push	ax	;@69CC8
	call	far ptr PM_0061D	;@69CC9
	inc	sp	;@69CCE
	inc	sp	;@69CCF
	jmp	@@30	;@69CD0
	mov	ax, 130h	;@69CD3
	push	ax	;@69CD6
	call	far ptr PM_0061D	;@69CD7
	inc	sp	;@69CDC
	inc	sp	;@69CDD
	jmp	@@30	;@69CDE
	mov	ax, 131h	;@69CE1
	push	ax	;@69CE4
	call	far ptr PM_0061D	;@69CE5
	inc	sp	;@69CEA
	inc	sp	;@69CEB
	jmp	@@30	;@69CEC
	mov	ax, 1Ch	;@69CEF
	push	ax	;@69CF2
	call	far ptr PM_0061D	;@69CF3
	inc	sp	;@69CF8
	inc	sp	;@69CF9
	jmp	@@30	;@69CFA
	mov	ax, 4Ah	;@69CFD
	push	ax	;@69D00
	call	far ptr PM_0061D	;@69D01
	inc	sp	;@69D06
	inc	sp	;@69D07
	jmp	@@30	;@69D08
	mov	ax, 132h	;@69D0B
	push	ax	;@69D0E
	call	far ptr PM_0061D	;@69D0F
	inc	sp	;@69D14
	inc	sp	;@69D15
	jmp	@@30	;@69D16
	mov	ax, 133h	;@69D19
	push	ax	;@69D1C
	call	far ptr PM_0061D	;@69D1D
	inc	sp	;@69D22
	inc	sp	;@69D23
	jmp	@@30	;@69D24
	mov	ax, 0A7h	;@69D27
	push	ax	;@69D2A
	call	far ptr PM_0061D	;@69D2B
	inc	sp	;@69D30
	inc	sp	;@69D31
	jmp	@@30	;@69D32
	mov	ax, 0D0h	;@69D35
	push	ax	;@69D38
	call	far ptr PM_0061D	;@69D39
	inc	sp	;@69D3E
	inc	sp	;@69D3F
	jmp	@@30	;@69D40
@@16:	mov	es, word ptr ds:[7A62h]	;@69D43
	cmp	byte ptr es:[si], 1Ah	;@69D47
	je	@@17	;@69D4B
	jmp	@@27	;@69D4D
@@17:	inc	si	;@69D50
	mov	word ptr [bp-6], 0	;@69D51
	mov	word ptr [bp-8], 0	;@69D56
	mov	word ptr [bp-4], 0	;@69D5B
	jmp	short @@19	;@69D60
@@18:	mov	dx, word ptr [bp-6]	;@69D62
	mov	ax, word ptr [bp-8]	;@69D65
	mov	cl, 4	;@69D68
	call	far ptr PM_0036C	;@69D6A
	mov	es, word ptr ds:[7A62h]	;@69D6F
	push	ax	;@69D73
	mov	al, byte ptr es:[si]	;@69D74
	cbw	;@69D77
	push	dx	;@69D78
	cwd	;@69D79
	pop	bx	;@69D7A
	pop	cx	;@69D7B
	add	cx, ax	;@69D7C
	adc	bx, dx	;@69D7E
	add	cx, -61h	;@69D80
	adc	bx, -1	;@69D83
	mov	word ptr [bp-6], bx	;@69D86
	mov	word ptr [bp-8], cx	;@69D89
	inc	si	;@69D8C
	inc	word ptr [bp-4]	;@69D8D
@@19:	cmp	word ptr [bp-4], 4	;@69D90
	jl	@@18	;@69D94
	mov	di, word ptr [bp-8]	;@69D96
	mov	es, word ptr ds:[888Ah]	;@69D99
	cmp	byte ptr es:[di+0Dh], 3	;@69D9D
	je	@@20	;@69DA2
	cmp	byte ptr es:[di+0Dh], 4	;@69DA4
	jne	@@21	;@69DA9
@@20:	mov	es, word ptr ds:[888Ah]	;@69DAB
	push	word ptr es:[di]	;@69DAF
	call	dword ptr ds:[82DCh]	;@69DB2
	jmp	short @@28	;@69DB6
@@21:	mov	es, word ptr ds:[888Ah]	;@69DB8
	test	byte ptr es:[di+0Eh], 2	;@69DBC
	je	@@24	;@69DC1
	mov	al, byte ptr es:[di+7]	;@69DC3
	push	ax	;@69DC7
	cmp	byte ptr es:[di+6], 2	;@69DC8
	ja	@@22	;@69DCD
	mov	al, 2	;@69DCF
	jmp	short @@23	;@69DD1
@@22:	mov	al, 6	;@69DD3
@@23:	push	ax	;@69DD5
	call	far ptr PM_0B755	;@69DD6
	push	dx	;@69DDB
	push	ax	;@69DDC
	nop	;@69DDD
	push	cs	;@69DDE
	call	PUT_CODE_STRING_O153	;@69DDF
	jmp	short @@28	;@69DE2
@@24:	mov	es, word ptr ds:[888Ah]	;@69DE4
	mov	ax, word ptr es:[di+0Fh]	;@69DE8
	mov	word ptr [bp-4], ax	;@69DEC
	push	ds	;@69DEF
	mov	ax, 5461h	;@69DF0
	push	ax	;@69DF3
	nop	;@69DF4
	push	cs	;@69DF5
	call	PUT_CODE_STRING_O153	;@69DF6
	cmp	word ptr [bp-4], 0	;@69DF9
	je	@@26	;@69DFD
	cmp	word ptr [bp-4], 0	;@69DFF
	jle	@@25	;@69E03
	mov	ax, 2Bh	;@69E05
	push	ax	;@69E08
	push	cs	;@69E09
	call	PUT_CODE_CHAR_O153	;@69E0A
@@25:	push	word ptr [bp-4]	;@69E0D
	call	far ptr PM_0C755	;@69E10
@@26:	mov	ax, 5Dh	;@69E15
	push	ax	;@69E18
	push	cs	;@69E19
	call	PUT_CODE_CHAR_O153	;@69E1A
	jmp	short @@28	;@69E1D
@@27:	mov	es, word ptr ds:[7A62h]	;@69E1F
	mov	al, byte ptr es:[si]	;@69E23
	cbw	;@69E26
	push	ax	;@69E27
	push	cs	;@69E28
	call	PUT_CODE_CHAR_O153	;@69E29
	inc	si	;@69E2C
@@28:	mov	es, word ptr ds:[7A62h]	;@69E2D
	cmp	byte ptr es:[si], 0	;@69E31
	je	@@29	;@69E35
	jmp	@@16	;@69E37
@@29:	push	ds	;@69E3A
	mov	ax, 542Bh	;@69E3B
	push	ax	;@69E3E
	nop	;@69E3F
	push	cs	;@69E40
	call	PUT_CODE_STRING_O153	;@69E41
	mov	bx, word ptr ds:[8ABEh]	;@69E44
	mov	es, word ptr ds:[8AB0h]	;@69E48
	add	word ptr es:[bx+0Ch], 6	;@69E4C
	adc	word ptr es:[bx+0Eh], 0	;@69E51
@@30:	pop	di	;@69E56
	pop	si	;@69E57
	mov	sp, bp	;@69E58
	pop	bp	;@69E5A
	retf	2	;@69E5B
	db	5, 0Bh, 0F7h, 0Ah, 0E9h, 0Ah, 0DBh, 0Ah, 0CDh, 0Ah, 0BFh, 0Ah	;@69E5E
	db	0CDh, 0Ah, 0B1h, 0Ah, 0A3h, 0Ah, 95h, 0Ah, 87h, 0Ah, 79h, 0Ah
	db	0DBh, 0Ah, 6Bh, 0Ah, 5Dh, 0Ah
PUT_CODE_STRING_O153:	push	bp	;@69E7C
	mov	bp, sp	;@69E7D
	test	word ptr ds:[88EEh], 4	;@69E7F
	je	@@3	;@69E85
	mov	bx, word ptr ds:[8ABEh]	;@69E87
	mov	es, word ptr ds:[8AB0h]	;@69E8B
	mov	ax, word ptr es:[bx+4]	;@69E8F
	cmp	ax, word ptr ds:[8880h]	;@69E93
	jne	@@3	;@69E97
	jmp	short @@2	;@69E99
@@1:	les	bx, dword ptr [bp+6]	;@69E9B
	inc	word ptr [bp+6]	;@69E9E
	mov	al, byte ptr es:[bx]	;@69EA1
	cbw	;@69EA4
	push	ax	;@69EA5
	push	cs	;@69EA6
	call	PUT_CODE_CHAR_O153	;@69EA7
@@2:	les	bx, dword ptr [bp+6]	;@69EAA
	cmp	byte ptr es:[bx], 0	;@69EAD
	jne	@@1	;@69EB1
	jmp	short @@4	;@69EB3
@@3:	push	word ptr [bp+8]	;@69EB5
	push	word ptr [bp+6]	;@69EB8
	call	far ptr PM_00A93	;@69EBB
@@4:	pop	bp	;@69EC0
	retf	4	;@69EC1
PUT_FAR_STRING_O153:	push	bp	;@69EC4
	mov	bp, sp	;@69EC5
	push	si	;@69EC7
	push	di	;@69EC8
	mov	si, word ptr [bp+8]	;@69EC9
	mov	di, word ptr [bp+6]	;@69ECC
	test	word ptr ds:[88EEh], 4	;@69ECF
	je	@@4	;@69ED5
	mov	bx, word ptr ds:[8ABEh]	;@69ED7
	mov	es, word ptr ds:[8AB0h]	;@69EDB
	mov	ax, word ptr es:[bx+4]	;@69EDF
	cmp	ax, word ptr ds:[8880h]	;@69EE3
	jne	@@4	;@69EE7
	jmp	short @@2	;@69EE9
@@1:	mov	es, word ptr [di]	;@69EEB
	mov	al, byte ptr es:[si]	;@69EED
	cbw	;@69EF0
	push	ax	;@69EF1
	push	cs	;@69EF2
	call	PUT_CODE_CHAR_O153	;@69EF3
	inc	si	;@69EF6
@@2:	mov	es, word ptr [di]	;@69EF7
	cmp	byte ptr es:[si], 0	;@69EF9
	jne	@@1	;@69EFD
	jmp	short @@5	;@69EFF
@@3:	mov	es, word ptr [di]	;@69F01
	mov	al, byte ptr es:[si]	;@69F03
	push	ax	;@69F06
	call	far ptr PM_00AB4	;@69F07
	inc	si	;@69F0C
@@4:	mov	es, word ptr [di]	;@69F0D
	cmp	byte ptr es:[si], 0	;@69F0F
	jne	@@3	;@69F13
@@5:	pop	di	;@69F15
	pop	si	;@69F16
	pop	bp	;@69F17
	retf	4	;@69F18
O153	ends

G69F1B	segment byte public 'CODE'
	db	0FEh, 3, 0EDh, 3, 0C9h, 3, 0B7h, 3, 0ADh, 3, 0A7h, 3, 80h, 3, 2	;@69F1B
	db	3, 0F8h, 2, 0F0h, 2, 0E8h, 2, 0DFh, 2, 0C0h, 2, 35h, 1, 45h, 0
	db	7Eh, 7, 64h, 7, 57h, 7, 4Ch, 7, 44h, 7, 3Ch, 7, 30h, 7, 1Dh, 7
	db	3, 7, 0B3h, 6, 60h, 6, 0BBh, 5, 26h, 5, 0Bh, 5, 1, 5, 0F4h, 4
	db	0E4h, 4, 0DAh, 4, 0CAh, 4, 0C2h, 4, 0B9h, 4, 0A0h, 4, 96h, 4, 8Dh
	db	4, 83h, 4, 76h, 4, 6Bh, 4, 58h, 4, 45h, 4, 34h, 4, 2Ch, 4, 0E3h
	db	0Bh, 0A9h, 0Bh, 3Dh, 0Bh, 0Ch, 0Bh, 0FEh, 0Ah, 0F0h, 0Ah, 0E2h
	db	0Ah, 0D4h, 0Ah, 0C6h, 0Ah, 0B8h, 0Ah, 0AAh, 0Ah, 9Ch, 0Ah, 8Eh
	db	0Ah, 80h, 0Ah, 72h, 0Ah, 64h, 0Ah, 31h, 0Ah, 1Ch, 0Ah, 0A2h, 9
	db	2Fh, 9, 4, 9, 0DAh, 0Ch, 8Eh, 0Ch, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G69F1B	ends

O154	segment para public 'CODE'
	assume	cs:O154
TALLY_WEIGHTED_USES:	push	bp	;@69FC0
	mov	bp, sp	;@69FC1
	sub	sp, 6	;@69FC3
	push	si	;@69FC6
	push	di	;@69FC7
	mov	ax, word ptr ds:[88FCh]	;@69FC8
	jmp	@@20	;@69FCB
@@1:	mov	es, word ptr ds:[8870h]	;@69FCE
	mov	bx, word ptr [bp-2]	;@69FD2
	cmp	word ptr es:[bx], 0	;@69FD5
	je	@@2	;@69FD9
	cmp	word ptr es:[bx], 4	;@69FDB
	je	@@2	;@69FDF
	jmp	@@19	;@69FE1
@@2:	mov	bx, word ptr [bp-2]	;@69FE4
	mov	es, word ptr ds:[8870h]	;@69FE7
	mov	ax, word ptr es:[bx+4]	;@69FEB
	shl	ax, 1	;@69FEF
	shl	ax, 1	;@69FF1
	mov	si, ax	;@69FF3
	mov	word ptr [bp-6], 0	;@69FF5
	jmp	@@18	;@69FFA
@@3:	mov	es, word ptr ds:[889Ch]	;@69FFD
	test	byte ptr es:[si+1], 40h	;@6A001
	je	@@4	;@6A006
	jmp	@@17	;@6A008
@@4:	mov	es, word ptr ds:[889Ch]	;@6A00B
	mov	al, byte ptr es:[si]	;@6A00F
	mov	ah, 0	;@6A012
	mov	dx, 13h	;@6A014
	imul	dx	;@6A017
	mov	bx, ax	;@6A019
	mov	ax, word ptr [bx+3FBBh]	;@6A01B
	and	ax, 401h	;@6A01F
	xor	dx, dx	;@6A022
	or	dx, dx	;@6A024
	jne	@@6	;@6A026
	cmp	ax, 1	;@6A028
	jne	@@6	;@6A02B
	mov	bx, word ptr [bp-2]	;@6A02D
	mov	es, word ptr ds:[8870h]	;@6A030
	mov	ax, word ptr es:[bx+24h]	;@6A034
	mov	es, word ptr ds:[88B4h]	;@6A038
	mov	bx, word ptr es:[si]	;@6A03C
	mov	es, word ptr ds:[888Ah]	;@6A03F
	add	word ptr es:[bx+11h], ax	;@6A043
	mov	es, word ptr ds:[889Ch]	;@6A047
	cmp	byte ptr es:[si], 0Fh	;@6A04B
	je	@@5	;@6A04F
	jmp	@@17	;@6A051
@@5:	mov	es, word ptr ds:[88B4h]	;@6A054
	mov	bx, word ptr es:[si]	;@6A058
	mov	es, word ptr ds:[888Ah]	;@6A05B
	mov	ax, word ptr ds:[537Ah]	;@6A05F
	or	word ptr es:[bx+1Bh], ax	;@6A062
	jmp	@@17	;@6A066
@@6:	mov	es, word ptr ds:[889Ch]	;@6A069
	cmp	byte ptr es:[si], 15h	;@6A06D
	jae	@@7	;@6A071
	jmp	@@13	;@6A073
@@7:	cmp	byte ptr es:[si], 1Ah	;@6A076
	jbe	@@8	;@6A07A
	jmp	@@13	;@6A07C
@@8:	mov	es, word ptr ds:[88B4h]	;@6A07F
	cmp	word ptr es:[si+2], 0	;@6A083
	je	@@9	;@6A088
	mov	ax, word ptr es:[si+2]	;@6A08A
	shl	ax, 1	;@6A08E
	shl	ax, 1	;@6A090
	mov	cx, ax	;@6A092
	mov	es, word ptr ds:[889Ch]	;@6A094
	mov	bx, cx	;@6A098
	mov	al, byte ptr es:[bx]	;@6A09A
	mov	ah, 0	;@6A09D
	mov	dx, 13h	;@6A09F
	imul	dx	;@6A0A2
	mov	bx, ax	;@6A0A4
	mov	ax, word ptr [bx+3FBBh]	;@6A0A6
	and	ax, 401h	;@6A0AA
	xor	dx, dx	;@6A0AD
	or	dx, dx	;@6A0AF
	jne	@@9	;@6A0B1
	cmp	ax, 1	;@6A0B3
	jne	@@9	;@6A0B6
	mov	bx, word ptr [bp-2]	;@6A0B8
	mov	es, word ptr ds:[8870h]	;@6A0BB
	mov	ax, word ptr es:[bx+24h]	;@6A0BF
	mov	es, word ptr ds:[88B4h]	;@6A0C3
	mov	bx, cx	;@6A0C7
	mov	bx, word ptr es:[bx]	;@6A0C9
	mov	es, word ptr ds:[888Ah]	;@6A0CC
	add	word ptr es:[bx+13h], ax	;@6A0D0
@@9:	mov	es, word ptr ds:[88B4h]	;@6A0D4
	mov	ax, word ptr es:[si]	;@6A0D8
	shl	ax, 1	;@6A0DB
	shl	ax, 1	;@6A0DD
	mov	di, ax	;@6A0DF
	mov	es, word ptr ds:[889Ch]	;@6A0E1
	cmp	byte ptr es:[di], 1Fh	;@6A0E5
	jne	@@10	;@6A0E9
	mov	es, word ptr ds:[88B4h]	;@6A0EB
	mov	ax, word ptr es:[di+2]	;@6A0EF
	shl	ax, 1	;@6A0F3
	shl	ax, 1	;@6A0F5
	mov	cx, ax	;@6A0F7
	mov	es, word ptr ds:[889Ch]	;@6A0F9
	mov	bx, cx	;@6A0FD
	mov	al, byte ptr es:[bx]	;@6A0FF
	mov	ah, 0	;@6A102
	mov	dx, 13h	;@6A104
	imul	dx	;@6A107
	mov	bx, ax	;@6A109
	mov	ax, word ptr [bx+3FBBh]	;@6A10B
	and	ax, 408h	;@6A10F
	xor	dx, dx	;@6A112
	or	dx, dx	;@6A114
	jne	@@10	;@6A116
	cmp	ax, 8	;@6A118
	jne	@@10	;@6A11B
	mov	es, word ptr ds:[88B4h]	;@6A11D
	mov	ax, word ptr es:[di]	;@6A121
	shl	ax, 1	;@6A124
	shl	ax, 1	;@6A126
	mov	di, ax	;@6A128
@@10:	mov	es, word ptr ds:[889Ch]	;@6A12A
	mov	al, byte ptr es:[di]	;@6A12E
	mov	ah, 0	;@6A131
	mov	dx, 13h	;@6A133
	imul	dx	;@6A136
	mov	bx, ax	;@6A138
	mov	ax, word ptr [bx+3FBBh]	;@6A13A
	and	ax, 401h	;@6A13E
	xor	dx, dx	;@6A141
	or	dx, dx	;@6A143
	je	@@11	;@6A145
	jmp	@@17	;@6A147
@@11:	cmp	ax, 1	;@6A14A
	je	@@12	;@6A14D
	jmp	@@17	;@6A14F
@@12:	mov	bx, word ptr [bp-2]	;@6A152
	mov	es, word ptr ds:[8870h]	;@6A155
	mov	ax, word ptr es:[bx+24h]	;@6A159
	mov	es, word ptr ds:[88B4h]	;@6A15D
	mov	bx, word ptr es:[di]	;@6A161
	mov	es, word ptr ds:[888Ah]	;@6A164
	add	word ptr es:[bx+15h], ax	;@6A168
	jmp	@@17	;@6A16C
@@13:	mov	es, word ptr ds:[889Ch]	;@6A16F
	cmp	byte ptr es:[si], 44h	;@6A173
	jb	@@16	;@6A177
	cmp	byte ptr es:[si], 49h	;@6A179
	ja	@@16	;@6A17D
	mov	es, word ptr ds:[88B4h]	;@6A17F
	mov	ax, word ptr es:[si+2]	;@6A183
	shl	ax, 1	;@6A187
	shl	ax, 1	;@6A189
	mov	cx, ax	;@6A18B
	mov	es, word ptr ds:[889Ch]	;@6A18D
	mov	bx, cx	;@6A191
	mov	al, byte ptr es:[bx]	;@6A193
	mov	ah, 0	;@6A196
	mov	dx, 13h	;@6A198
	imul	dx	;@6A19B
	mov	bx, ax	;@6A19D
	mov	ax, word ptr [bx+3FBBh]	;@6A19F
	and	ax, 401h	;@6A1A3
	xor	dx, dx	;@6A1A6
	or	dx, dx	;@6A1A8
	je	@@14	;@6A1AA
	jmp	@@17	;@6A1AC
@@14:	cmp	ax, 1	;@6A1AF
	je	@@15	;@6A1B2
	jmp	@@17	;@6A1B4
@@15:	mov	es, word ptr ds:[88B4h]	;@6A1B7
	mov	bx, cx	;@6A1BB
	mov	bx, word ptr es:[bx]	;@6A1BD
	mov	es, word ptr ds:[888Ah]	;@6A1C0
	inc	word ptr es:[bx+17h]	;@6A1C4
	jmp	short @@17	;@6A1C8
@@16:	mov	es, word ptr ds:[889Ch]	;@6A1CA
	test	byte ptr es:[si+1], 2	;@6A1CE
	je	@@17	;@6A1D3
	mov	es, word ptr ds:[88B4h]	;@6A1D5
	mov	ax, word ptr es:[si]	;@6A1D9
	shl	ax, 1	;@6A1DC
	shl	ax, 1	;@6A1DE
	mov	di, ax	;@6A1E0
	mov	es, word ptr ds:[889Ch]	;@6A1E2
	test	byte ptr es:[di+1], 4	;@6A1E6
	jne	@@17	;@6A1EB
	mov	al, byte ptr es:[di]	;@6A1ED
	mov	ah, 0	;@6A1F0
	mov	dx, 13h	;@6A1F2
	imul	dx	;@6A1F5
	mov	bx, ax	;@6A1F7
	mov	ax, word ptr [bx+3FBBh]	;@6A1F9
	and	ax, 401h	;@6A1FD
	xor	dx, dx	;@6A200
	or	dx, dx	;@6A202
	jne	@@17	;@6A204
	cmp	ax, 1	;@6A206
	jne	@@17	;@6A209
	mov	es, word ptr ds:[88B4h]	;@6A20B
	mov	bx, word ptr es:[di]	;@6A20F
	mov	es, word ptr ds:[888Ah]	;@6A212
	mov	ax, word ptr ds:[5376h]	;@6A216
	or	word ptr es:[bx+1Bh], ax	;@6A219
	mov	bx, word ptr [bp-2]	;@6A21D
	mov	es, word ptr ds:[8870h]	;@6A220
	mov	ax, word ptr es:[bx+24h]	;@6A224
	mov	es, word ptr ds:[88B4h]	;@6A228
	mov	bx, word ptr es:[di]	;@6A22C
	mov	es, word ptr ds:[888Ah]	;@6A22F
	add	word ptr es:[bx+11h], ax	;@6A233
@@17:	add	si, 4	;@6A237
	inc	word ptr [bp-6]	;@6A23A
	add	word ptr [bp-4], 2	;@6A23D
@@18:	mov	bx, word ptr [bp-2]	;@6A241
	mov	es, word ptr ds:[8870h]	;@6A244
	mov	ax, word ptr es:[bx+6]	;@6A248
	cmp	ax, word ptr [bp-6]	;@6A24C
	jbe	@@19	;@6A24F
	jmp	@@3	;@6A251
@@19:	mov	bx, word ptr [bp-2]	;@6A254
	mov	es, word ptr ds:[8870h]	;@6A257
	mov	ax, word ptr es:[bx+0Ch]	;@6A25B
@@20:	mov	word ptr [bp-2], ax	;@6A25F
	cmp	word ptr [bp-2], 0	;@6A262
	je	@@21	;@6A266
	jmp	@@1	;@6A268
@@21:	pop	di	;@6A26B
	pop	si	;@6A26C
	mov	sp, bp	;@6A26D
	pop	bp	;@6A26F
	retf	;@6A270
O154	ends

G6A271	segment byte public 'CODE'
	db	0Fh dup (0)	;@6A271
G6A271	ends

O155	segment para public 'CODE'
	assume	cs:O155
SIMPLIFY_ZERO_CONST_INSNS_O155:	push	bp	;@6A280
	mov	bp, sp	;@6A281
	push	si	;@6A283
	mov	si, word ptr ds:[88FCh]	;@6A284
	jmp	short @@4	;@6A288
@@1:	mov	es, word ptr ds:[8870h]	;@6A28A
	mov	ax, word ptr es:[si]	;@6A28E
	or	ax, ax	;@6A291
	je	@@2	;@6A293
	cmp	ax, 4	;@6A295
	je	@@2	;@6A298
	jmp	short @@3	;@6A29A
@@2:	push	si	;@6A29C
	call	SIMPLIFY_BLOCK_ZERO_CONSTS	;@6A29D
@@3:	mov	es, word ptr ds:[8870h]	;@6A2A0
	mov	si, word ptr es:[si+0Ch]	;@6A2A4
@@4:	or	si, si	;@6A2A8
	jne	@@1	;@6A2AA
	pop	si	;@6A2AC
	pop	bp	;@6A2AD
	retf	;@6A2AE
SIMPLIFY_BLOCK_ZERO_CONSTS:	inc	bp	;@6A2AF
	push	bp	;@6A2B0
	mov	bp, sp	;@6A2B1
	sub	sp, 6	;@6A2B3
	push	si	;@6A2B6
	push	di	;@6A2B7
	mov	bx, word ptr [bp+4]	;@6A2B8
	mov	es, word ptr ds:[8870h]	;@6A2BB
	mov	ax, word ptr es:[bx+6]	;@6A2BF
	mov	word ptr [bp-2], ax	;@6A2C3
	mov	ax, word ptr es:[bx+4]	;@6A2C6
	add	ax, word ptr [bp-2]	;@6A2CA
	dec	ax	;@6A2CD
	mov	word ptr [bp-4], ax	;@6A2CE
	shl	ax, 1	;@6A2D1
	shl	ax, 1	;@6A2D3
	mov	si, ax	;@6A2D5
	jmp	@@21	;@6A2D7
@@1:	mov	es, word ptr ds:[889Ch]	;@6A2DA
	test	byte ptr es:[si+1], 2	;@6A2DE
	je	@@2	;@6A2E3
	jmp	@@20	;@6A2E5
@@2:	mov	es, word ptr ds:[889Ch]	;@6A2E8
	mov	al, byte ptr es:[si]	;@6A2EC
	mov	ah, 0	;@6A2EF
	mov	dx, 13h	;@6A2F1
	imul	dx	;@6A2F4
	add	ax, 3FB8h	;@6A2F6
	mov	word ptr [bp-6], ax	;@6A2F9
	mov	al, byte ptr es:[si]	;@6A2FC
	mov	ah, 0	;@6A2FF
	cmp	ax, 4Bh	;@6A301
	je	@@7	;@6A304
	jg	@@3	;@6A306
	cmp	ax, 0Eh	;@6A308
	je	@@6	;@6A30B
	cmp	ax, 4Ah	;@6A30D
	je	@@7	;@6A310
	jmp	@@20	;@6A312
@@3:	cmp	ax, 4Dh	;@6A315
	jne	@@4	;@6A318
	jmp	@@13	;@6A31A
@@4:	cmp	ax, 4Fh	;@6A31D
	jne	@@5	;@6A320
	jmp	@@13	;@6A322
@@5:	jmp	@@20	;@6A325
@@6:	db	81h, 0Eh, 0C8h, 8Ah, 4, 0	; or word ptr ds:[8AC8h], 4	;@6A328
	jmp	@@20	;@6A32E
@@7:	cmp	word ptr [bp-2], 1	;@6A331
	ja	@@8	;@6A335
	jmp	@@20	;@6A337
@@8:	mov	es, word ptr ds:[88B4h]	;@6A33A
	mov	ax, word ptr es:[si+2]	;@6A33E
	shl	ax, 1	;@6A342
	shl	ax, 1	;@6A344
	mov	cx, ax	;@6A346
	mov	ax, word ptr es:[si]	;@6A348
	shl	ax, 1	;@6A34B
	shl	ax, 1	;@6A34D
	mov	di, ax	;@6A34F
	mov	es, word ptr ds:[889Ch]	;@6A351
	mov	bx, cx	;@6A355
	cmp	byte ptr es:[bx], 0Ah	;@6A357
	je	@@9	;@6A35B
	cmp	byte ptr es:[bx], 9	;@6A35D
	jne	@@10	;@6A361
@@9:	mov	es, word ptr ds:[88B4h]	;@6A363
	mov	bx, cx	;@6A367
	mov	ax, word ptr es:[bx]	;@6A369
	or	ax, word ptr es:[bx+2]	;@6A36C
	jne	@@10	;@6A370
	mov	es, word ptr ds:[889Ch]	;@6A372
	or	byte ptr es:[bx+1], 40h	;@6A376
	and	byte ptr es:[di+1], 0F7h	;@6A37B
	mov	al, byte ptr es:[bx]	;@6A380
	mov	byte ptr es:[si], al	;@6A383
	mov	es, word ptr ds:[88B4h]	;@6A386
	mov	word ptr es:[si+2], 0	;@6A38A
	mov	word ptr es:[si], 0	;@6A390
	jmp	@@20	;@6A395
@@10:	mov	es, word ptr ds:[889Ch]	;@6A398
	cmp	byte ptr es:[di], 0Ah	;@6A39C
	je	@@11	;@6A3A0
	cmp	byte ptr es:[di], 9	;@6A3A2
	je	@@11	;@6A3A6
	jmp	@@20	;@6A3A8
@@11:	mov	es, word ptr ds:[88B4h]	;@6A3AB
	mov	ax, word ptr es:[di]	;@6A3AF
	or	ax, word ptr es:[di+2]	;@6A3B2
	je	@@12	;@6A3B6
	jmp	@@20	;@6A3B8
@@12:	mov	es, word ptr ds:[889Ch]	;@6A3BB
	or	byte ptr es:[di+1], 40h	;@6A3BF
	mov	bx, cx	;@6A3C4
	and	byte ptr es:[bx+1], 0F7h	;@6A3C6
	mov	al, byte ptr es:[di]	;@6A3CB
	mov	byte ptr es:[si], al	;@6A3CE
	mov	es, word ptr ds:[88B4h]	;@6A3D1
	mov	word ptr es:[si+2], 0	;@6A3D5
	mov	word ptr es:[si], 0	;@6A3DB
	jmp	@@20	;@6A3E0
@@13:	cmp	word ptr [bp-2], 1	;@6A3E3
	ja	@@14	;@6A3E7
	jmp	@@20	;@6A3E9
@@14:	mov	es, word ptr ds:[88B4h]	;@6A3EC
	mov	ax, word ptr es:[si+2]	;@6A3F0
	shl	ax, 1	;@6A3F4
	shl	ax, 1	;@6A3F6
	mov	cx, ax	;@6A3F8
	mov	ax, word ptr es:[si]	;@6A3FA
	shl	ax, 1	;@6A3FD
	shl	ax, 1	;@6A3FF
	mov	di, ax	;@6A401
	mov	es, word ptr ds:[889Ch]	;@6A403
	mov	bx, cx	;@6A407
	cmp	byte ptr es:[bx], 0Ah	;@6A409
	je	@@15	;@6A40D
	cmp	byte ptr es:[bx], 9	;@6A40F
	jne	@@17	;@6A413
@@15:	mov	es, word ptr ds:[88B4h]	;@6A415
	mov	bx, cx	;@6A419
	mov	ax, word ptr es:[bx]	;@6A41B
	or	ax, word ptr es:[bx+2]	;@6A41E
	jne	@@17	;@6A422
	mov	es, word ptr ds:[889Ch]	;@6A424
	or	byte ptr es:[bx+1], 40h	;@6A428
	mov	es, word ptr ds:[88B4h]	;@6A42D
	mov	word ptr es:[si+2], 0	;@6A431
	mov	bx, word ptr [bp-6]	;@6A437
	cmp	byte ptr [bx+7], 2	;@6A43A
	jne	@@16	;@6A43E
	mov	es, word ptr ds:[889Ch]	;@6A440
	mov	byte ptr es:[si], 99h	;@6A444
	jmp	short @@20	;@6A448
@@16:	mov	es, word ptr ds:[889Ch]	;@6A44A
	mov	byte ptr es:[si], 97h	;@6A44E
	jmp	short @@20	;@6A452
@@17:	mov	es, word ptr ds:[889Ch]	;@6A454
	cmp	byte ptr es:[di], 0Ah	;@6A458
	je	@@18	;@6A45C
	cmp	byte ptr es:[di], 9	;@6A45E
	jne	@@20	;@6A462
@@18:	mov	es, word ptr ds:[88B4h]	;@6A464
	mov	ax, word ptr es:[di]	;@6A468
	or	ax, word ptr es:[di+2]	;@6A46B
	jne	@@20	;@6A46F
	mov	es, word ptr ds:[889Ch]	;@6A471
	or	byte ptr es:[di+1], 40h	;@6A475
	mov	es, word ptr ds:[88B4h]	;@6A47A
	mov	ax, word ptr es:[si+2]	;@6A47E
	mov	word ptr es:[si], ax	;@6A482
	mov	word ptr es:[si+2], 0	;@6A485
	mov	bx, word ptr [bp-6]	;@6A48B
	cmp	byte ptr [bx+7], 2	;@6A48E
	jne	@@19	;@6A492
	mov	es, word ptr ds:[889Ch]	;@6A494
	mov	byte ptr es:[si], 99h	;@6A498
	jmp	short @@20	;@6A49C
@@19:	mov	es, word ptr ds:[889Ch]	;@6A49E
	mov	byte ptr es:[si], 97h	;@6A4A2
@@20:	dec	word ptr [bp-2]	;@6A4A6
	sub	si, 4	;@6A4A9
@@21:	cmp	word ptr [bp-2], 0	;@6A4AC
	je	@@22	;@6A4B0
	jmp	@@1	;@6A4B2
@@22:	pop	di	;@6A4B5
	pop	si	;@6A4B6
	mov	sp, bp	;@6A4B7
	pop	bp	;@6A4B9
	dec	bp	;@6A4BA
	ret	2	;@6A4BB
RESERVE_ALL_REGISTERS_O155:	push	bp	;@6A4BE
	mov	bp, sp	;@6A4BF
	dec	sp	;@6A4C1
	dec	sp	;@6A4C2
	mov	ax, word ptr ds:[8917h]	;@6A4C3
	mov	word ptr [bp-2], ax	;@6A4C6
	or	word ptr ds:[8917h], 0FCFFh	;@6A4C9
	mov	sp, bp	;@6A4CF
	pop	bp	;@6A4D1
	retf	;@6A4D2
RESTORE_RESERVED_REGISTERS_O155:	push	bp	;@6A4D3
	mov	bp, sp	;@6A4D4
	and	word ptr ds:[8917h], 300h	;@6A4D6
	mov	ax, word ptr [bp+6]	;@6A4DC
	or	word ptr ds:[8917h], ax	;@6A4DF
	pop	bp	;@6A4E3
	retf	2	;@6A4E4
FREE_REGISTER_MASK_O155:	push	bp	;@6A4E7
	mov	bp, sp	;@6A4E8
	mov	ax, word ptr ds:[8917h]	;@6A4EA
	and	ax, 0AAh	;@6A4ED
	shr	ax, 1	;@6A4F0
	or	word ptr ds:[8917h], ax	;@6A4F2
	or	word ptr ds:[8917h], 0ECAAh	;@6A4F6
	mov	ax, word ptr ds:[8917h]	;@6A4FC
	not	ax	;@6A4FF
	push	ax	;@6A501
	mov	ax, 1355h	;@6A502
	pop	dx	;@6A505
	and	ax, dx	;@6A506
	pop	bp	;@6A508
	retf	;@6A509
BLOCK_FREE_REGISTERS_O155:	push	bp	;@6A50A
	mov	bp, sp	;@6A50B
	push	si	;@6A50D
	mov	si, word ptr [bp+6]	;@6A50E
	mov	es, word ptr ds:[8870h]	;@6A511
	mov	ax, word ptr es:[si+14h]	;@6A515
	not	ax	;@6A519
	push	ax	;@6A51B
	mov	ax, 1355h	;@6A51C
	pop	dx	;@6A51F
	and	ax, dx	;@6A520
	pop	si	;@6A522
	pop	bp	;@6A523
	retf	2	;@6A524
ALL_REGISTERS_MASK_O155:	push	bp	;@6A527
	mov	bp, sp	;@6A528
	mov	ax, 1355h	;@6A52A
	pop	bp	;@6A52D
	retf	;@6A52E
BYTE_REGISTERS_MASK_O155:	push	bp	;@6A52F
	mov	bp, sp	;@6A530
	mov	ax, 55h	;@6A532
	pop	bp	;@6A535
	retf	;@6A536
REGISTER_HINT_CODE_O155:	push	bp	;@6A537
	mov	bp, sp	;@6A538
	mov	dl, byte ptr [bp+8]	;@6A53A
	cmp	word ptr [bp+6], 1	;@6A53D
	jne	@@1	;@6A541
	mov	al, dl	;@6A543
	cbw	;@6A545
	inc	ax	;@6A546
	jmp	short @@2	;@6A547
@@1:	mov	al, dl	;@6A549
	cbw	;@6A54B
	add	ax, 9	;@6A54C
@@2:	pop	bp	;@6A54F
	retf	4	;@6A550
OP3_REGISTER_HINT_O155:	push	bp	;@6A553
	mov	bp, sp	;@6A554
	push	si	;@6A556
	mov	si, word ptr [bp+6]	;@6A557
	cmp	word ptr [bp+8], 1	;@6A55A
	jle	@@1	;@6A55E
	mov	ax, 0Bh	;@6A560
	jmp	short @@3	;@6A563
@@1:	cmp	byte ptr [si+4FDCh], 0	;@6A565
	je	@@2	;@6A56A
	mov	ax, 9	;@6A56C
	jmp	short @@3	;@6A56F
@@2:	mov	ax, 1	;@6A571
@@3:	pop	si	;@6A574
	pop	bp	;@6A575
	retf	4	;@6A576
IS_MARKED_MEM_OPERAND_O155:	push	bp	;@6A579
	mov	bp, sp	;@6A57A
	push	si	;@6A57C
	mov	ax, word ptr [bp+6]	;@6A57D
	shl	ax, 1	;@6A580
	shl	ax, 1	;@6A582
	mov	si, ax	;@6A584
	mov	es, word ptr ds:[889Ch]	;@6A586
	cmp	byte ptr es:[si], 15h	;@6A58A
	jb	@@1	;@6A58E
	cmp	byte ptr es:[si], 1Bh	;@6A590
	ja	@@1	;@6A594
	test	byte ptr es:[si+1], 1	;@6A596
	je	@@1	;@6A59B
	test	word ptr [bp+8], 310h	;@6A59D
	je	@@1	;@6A5A2
	mov	ax, 1	;@6A5A4
	jmp	short @@2	;@6A5A7
@@1:	xor	ax, ax	;@6A5A9
@@2:	pop	si	;@6A5AB
	pop	bp	;@6A5AC
	retf	4	;@6A5AD
IS_OP_97_98_OR_LONG_PAIR_O155:	push	bp	;@6A5B0
	mov	bp, sp	;@6A5B1
	push	si	;@6A5B3
	mov	si, word ptr [bp+6]	;@6A5B4
	mov	es, word ptr ds:[889Ch]	;@6A5B7
	cmp	byte ptr es:[si], 98h	;@6A5BB
	je	@@1	;@6A5BF
	cmp	byte ptr es:[si], 97h	;@6A5C1
	jne	@@2	;@6A5C5
@@1:	mov	ax, 1	;@6A5C7
	jmp	short @@10	;@6A5CA
@@2:	mov	es, word ptr ds:[889Ch]	;@6A5CC
	cmp	byte ptr es:[si], 1Bh	;@6A5D0
	je	@@3	;@6A5D4
	xor	ax, ax	;@6A5D6
	jmp	short @@10	;@6A5D8
@@3:	mov	es, word ptr ds:[889Ch]	;@6A5DA
	cmp	byte ptr es:[si+4], 16h	;@6A5DE
	je	@@4	;@6A5E3
	xor	ax, ax	;@6A5E5
	jmp	short @@10	;@6A5E7
@@4:	mov	es, word ptr ds:[889Ch]	;@6A5E9
	test	byte ptr es:[si+1], 40h	;@6A5ED
	je	@@5	;@6A5F2
	xor	ax, ax	;@6A5F4
	jmp	short @@10	;@6A5F6
@@5:	mov	es, word ptr ds:[889Ch]	;@6A5F8
	test	byte ptr es:[si+5], 40h	;@6A5FC
	je	@@6	;@6A601
	xor	ax, ax	;@6A603
	jmp	short @@10	;@6A605
@@6:	mov	es, word ptr ds:[889Ch]	;@6A607
	test	byte ptr es:[si+1], 1	;@6A60B
	je	@@7	;@6A610
	mov	ax, 1	;@6A612
	jmp	short @@10	;@6A615
@@7:	mov	es, word ptr ds:[889Ch]	;@6A617
	test	byte ptr es:[si+5], 1	;@6A61B
	je	@@8	;@6A620
	mov	ax, 1	;@6A622
	jmp	short @@10	;@6A625
@@8:	mov	es, word ptr ds:[889Ch]	;@6A627
	cmp	byte ptr es:[si+3], 15h	;@6A62B
	je	@@9	;@6A630
	mov	ax, 1	;@6A632
	jmp	short @@10	;@6A635
@@9:	xor	ax, ax	;@6A637
@@10:	pop	si	;@6A639
	pop	bp	;@6A63A
	retf	2	;@6A63B
IS_LONG_MEM_PAIR_O155:	push	bp	;@6A63E
	mov	bp, sp	;@6A63F
	push	si	;@6A641
	mov	si, word ptr [bp+6]	;@6A642
	mov	es, word ptr ds:[889Ch]	;@6A645
	cmp	byte ptr es:[si], 1Bh	;@6A649
	je	@@1	;@6A64D
	xor	ax, ax	;@6A64F
	jmp	short @@6	;@6A651
@@1:	mov	es, word ptr ds:[889Ch]	;@6A653
	cmp	byte ptr es:[si+4], 16h	;@6A657
	je	@@2	;@6A65C
	xor	ax, ax	;@6A65E
	jmp	short @@6	;@6A660
@@2:	mov	es, word ptr ds:[889Ch]	;@6A662
	test	byte ptr es:[si+5], 40h	;@6A666
	je	@@3	;@6A66B
	xor	ax, ax	;@6A66D
	jmp	short @@6	;@6A66F
@@3:	mov	es, word ptr ds:[889Ch]	;@6A671
	test	byte ptr es:[si+5], 1	;@6A675
	je	@@4	;@6A67A
	mov	ax, 1	;@6A67C
	jmp	short @@6	;@6A67F
@@4:	mov	es, word ptr ds:[889Ch]	;@6A681
	cmp	byte ptr es:[si+3], 15h	;@6A685
	je	@@5	;@6A68A
	mov	ax, 1	;@6A68C
	jmp	short @@6	;@6A68F
@@5:	xor	ax, ax	;@6A691
@@6:	pop	si	;@6A693
	pop	bp	;@6A694
	retf	2	;@6A695
MAP_SEGMENTS_MARK_OPERANDS_O155:	push	bp	;@6A698
	mov	bp, sp	;@6A699
	push	si	;@6A69B
	push	di	;@6A69C
	mov	si, 4	;@6A69D
	mov	ax, word ptr ds:[8915h]	;@6A6A0
	dec	ax	;@6A6A3
	mov	dx, ax	;@6A6A4
	jmp	@@6	;@6A6A6
@@1:	mov	es, word ptr ds:[889Ch]	;@6A6A9
	cmp	byte ptr es:[si], 0Ch	;@6A6AD
	jne	@@5	;@6A6B1
	mov	es, word ptr ds:[88B4h]	;@6A6B3
	mov	bx, word ptr es:[si]	;@6A6B7
	mov	es, word ptr ds:[888Ah]	;@6A6BA
	cmp	word ptr es:[bx], 0	;@6A6BE
	je	@@5	;@6A6C2
	mov	es, word ptr ds:[88B4h]	;@6A6C4
	mov	di, word ptr es:[si]	;@6A6C8
	mov	es, word ptr ds:[888Ah]	;@6A6CB
	mov	ax, word ptr es:[di+9]	;@6A6CF
	cmp	ax, word ptr ds:[8880h]	;@6A6D3
	jne	@@2	;@6A6D7
	cmp	byte ptr ds:[1729h], 0	;@6A6D9
	jne	@@5	;@6A6DE
	mov	es, word ptr ds:[88B4h]	;@6A6E0
	mov	word ptr es:[si], 0Eh	;@6A6E4
	jmp	short @@4	;@6A6E9
@@2:	mov	es, word ptr ds:[888Ah]	;@6A6EB
	mov	al, byte ptr es:[di+0Eh]	;@6A6EF
	mov	ah, 0	;@6A6F3
	test	ax, 1	;@6A6F5
	jne	@@5	;@6A6F8
	mov	ax, word ptr es:[di+9]	;@6A6FA
	cmp	ax, word ptr ds:[88E4h]	;@6A6FE
	je	@@3	;@6A702
	mov	ax, word ptr es:[di+9]	;@6A704
	cmp	ax, word ptr ds:[886Eh]	;@6A708
	jne	@@5	;@6A70C
	cmp	word ptr ds:[8502h], 0	;@6A70E
	jne	@@5	;@6A713
@@3:	mov	es, word ptr ds:[88B4h]	;@6A715
	mov	word ptr es:[si], 0Dh	;@6A719
@@4:	mov	es, word ptr ds:[889Ch]	;@6A71E
	mov	byte ptr es:[si], 8	;@6A722
@@5:	dec	dx	;@6A726
	add	si, 4	;@6A727
@@6:	or	dx, dx	;@6A72A
	je	@@7	;@6A72C
	jmp	@@1	;@6A72E
@@7:	mov	si, word ptr ds:[88FCh]	;@6A731
	jmp	short @@11	;@6A735
@@8:	mov	es, word ptr ds:[8870h]	;@6A737
	mov	ax, word ptr es:[si]	;@6A73B
	or	ax, ax	;@6A73E
	je	@@9	;@6A740
	cmp	ax, 4	;@6A742
	je	@@9	;@6A745
	jmp	short @@10	;@6A747
@@9:	push	si	;@6A749
	call	MARK_BLOCK_OPERANDS	;@6A74A
@@10:	mov	es, word ptr ds:[8870h]	;@6A74D
	mov	si, word ptr es:[si+0Ch]	;@6A751
@@11:	or	si, si	;@6A755
	jne	@@8	;@6A757
	pop	di	;@6A759
	pop	si	;@6A75A
	pop	bp	;@6A75B
	retf	;@6A75C
MARK_BLOCK_OPERANDS:	inc	bp	;@6A75D
	push	bp	;@6A75E
	mov	bp, sp	;@6A75F
	sub	sp, 0Ch	;@6A761
	push	si	;@6A764
	push	di	;@6A765
	mov	bx, word ptr [bp+4]	;@6A766
	mov	es, word ptr ds:[8870h]	;@6A769
	mov	ax, word ptr es:[bx+6]	;@6A76D
	mov	word ptr [bp-2], ax	;@6A771
	mov	ax, word ptr es:[bx+4]	;@6A774
	add	ax, word ptr [bp-2]	;@6A778
	dec	ax	;@6A77B
	mov	word ptr [bp-4], ax	;@6A77C
	shl	ax, 1	;@6A77F
	shl	ax, 1	;@6A781
	mov	si, ax	;@6A783
	jmp	@@28	;@6A785
@@1:	mov	es, word ptr ds:[889Ch]	;@6A788
	mov	byte ptr es:[si+2], 0FFh	;@6A78C
	mov	byte ptr es:[si+3], 0	;@6A791
	test	byte ptr es:[si+1], 41h	;@6A796
	je	@@2	;@6A79B
	jmp	@@27	;@6A79D
@@2:	mov	es, word ptr ds:[889Ch]	;@6A7A0
	mov	al, byte ptr es:[si]	;@6A7A4
	mov	ah, 0	;@6A7A7
	mov	dx, 13h	;@6A7A9
	imul	dx	;@6A7AC
	add	ax, 3FB8h	;@6A7AE
	mov	di, ax	;@6A7B1
	mov	ax, word ptr [di+3]	;@6A7B3
	mov	word ptr [bp-0Ch], ax	;@6A7B6
	test	word ptr [bp-0Ch], 29h	;@6A7B9
	je	@@3	;@6A7BE
	jmp	@@27	;@6A7C0
@@3:	mov	word ptr [bp-0Ah], 7	;@6A7C3
	mov	es, word ptr ds:[889Ch]	;@6A7C8
	mov	al, byte ptr es:[si]	;@6A7CC
	mov	ah, 0	;@6A7CF
	dec	ax	;@6A7D1
	dec	ax	;@6A7D2
	mov	bx, ax	;@6A7D3
	cmp	bx, 0D2h	;@6A7D5
	jbe	@@4	;@6A7D9
	jmp	@@21	;@6A7DB
@@4:	shl	bx, 1	;@6A7DE
	jmp	word ptr cs:[bx+91Eh]	;@6A7E0
	mov	es, word ptr ds:[889Ch]	;@6A7E5
	test	byte ptr es:[si+1], 2	;@6A7E9
	je	@@5	;@6A7EE
	mov	es, word ptr ds:[88B4h]	;@6A7F0
	push	word ptr es:[si]	;@6A7F4
	mov	ax, 5	;@6A7F7
	jmp	@@25	;@6A7FA
@@5:	mov	es, word ptr ds:[88B4h]	;@6A7FD
	push	word ptr es:[si+2]	;@6A801
	mov	ax, 1	;@6A805
	push	ax	;@6A808
	push	word ptr [bp-0Ch]	;@6A809
	mov	al, byte ptr [di+8]	;@6A80C
	mov	ah, 0	;@6A80F
	push	ax	;@6A811
	call	MARK_OPERAND_FOR_MODE	;@6A812
	jmp	@@27	;@6A815
	mov	es, word ptr ds:[889Ch]	;@6A818
	test	byte ptr es:[si+1], 2	;@6A81C
	je	@@6	;@6A821
	mov	es, word ptr ds:[88B4h]	;@6A823
	push	word ptr es:[si]	;@6A827
	mov	ax, 5	;@6A82A
	jmp	@@25	;@6A82D
@@6:	mov	es, word ptr ds:[88B4h]	;@6A830
	push	word ptr es:[si+2]	;@6A834
	mov	ax, 5	;@6A838
	push	ax	;@6A83B
	push	word ptr [bp-0Ch]	;@6A83C
	mov	al, byte ptr [di+8]	;@6A83F
	mov	ah, 0	;@6A842
	push	ax	;@6A844
	call	MARK_OPERAND_FOR_MODE	;@6A845
	jmp	@@27	;@6A848
	mov	es, word ptr ds:[88B4h]	;@6A84B
	push	word ptr es:[si]	;@6A84F
	mov	ax, 5	;@6A852
	jmp	@@25	;@6A855
	mov	es, word ptr ds:[88B4h]	;@6A858
	push	word ptr es:[si]	;@6A85C
	call	MARK_ADDRESS_REGISTERS	;@6A85F
	mov	es, word ptr ds:[88B4h]	;@6A862
	push	word ptr es:[si+2]	;@6A866
	call	MARK_SEGMENT_REGISTER_OPERAND	;@6A86A
	jmp	@@27	;@6A86D
	mov	es, word ptr ds:[88B4h]	;@6A870
	mov	ax, word ptr es:[si+2]	;@6A874
	shl	ax, 1	;@6A878
	shl	ax, 1	;@6A87A
	mov	word ptr [bp-8], ax	;@6A87C
	mov	es, word ptr ds:[889Ch]	;@6A87F
	mov	bx, word ptr [bp-8]	;@6A883
	cmp	byte ptr es:[bx], 9	;@6A886
	je	@@7	;@6A88A
	cmp	byte ptr es:[bx], 0Ah	;@6A88C
	jne	@@9	;@6A890
@@7:	cmp	byte ptr ds:[1710h], 0	;@6A892
	jne	@@8	;@6A897
	mov	es, word ptr ds:[88B4h]	;@6A899
	mov	bx, word ptr [bp-8]	;@6A89D
	cmp	word ptr es:[bx+2], 0	;@6A8A0
	ja	@@10	;@6A8A5
	jne	@@8	;@6A8A7
	cmp	word ptr es:[bx], 3	;@6A8A9
	ja	@@10	;@6A8AD
@@8:	mov	bx, word ptr [bp-8]	;@6A8AF
	mov	es, word ptr ds:[889Ch]	;@6A8B2
	or	byte ptr es:[bx+1], 1	;@6A8B6
	jmp	short @@10	;@6A8BB
@@9:	push	word ptr [bp-8]	;@6A8BD
	call	NODE_REGISTER_NUMBER	;@6A8C0
	cmp	ax, 6	;@6A8C3
	jne	@@10	;@6A8C6
	mov	bx, word ptr [bp-8]	;@6A8C8
	mov	es, word ptr ds:[889Ch]	;@6A8CB
	or	byte ptr es:[bx+1], 1	;@6A8CF
@@10:	mov	es, word ptr ds:[889Ch]	;@6A8D4
	test	byte ptr es:[si+1], 2	;@6A8D8
	jne	@@11	;@6A8DD
	mov	word ptr [bp-0Ah], 0	;@6A8DF
@@11:	mov	es, word ptr ds:[88B4h]	;@6A8E4
	push	word ptr es:[si]	;@6A8E8
	push	word ptr [bp-0Ah]	;@6A8EB
	jmp	@@26	;@6A8EE
	mov	word ptr [bp-0Ah], 0Dh	;@6A8F1
	mov	es, word ptr ds:[88B4h]	;@6A8F6
	push	word ptr es:[si]	;@6A8FA
	push	word ptr [bp-0Ah]	;@6A8FD
	jmp	@@26	;@6A900
	mov	es, word ptr ds:[88B4h]	;@6A903
	mov	ax, word ptr es:[si+2]	;@6A907
	shl	ax, 1	;@6A90B
	shl	ax, 1	;@6A90D
	mov	word ptr [bp-8], ax	;@6A90F
	mov	ax, word ptr es:[si]	;@6A912
	shl	ax, 1	;@6A915
	shl	ax, 1	;@6A917
	mov	word ptr [bp-6], ax	;@6A919
	push	word ptr es:[si+2]	;@6A91C
	mov	ax, 4	;@6A920
	push	ax	;@6A923
	push	word ptr [bp-0Ch]	;@6A924
	mov	al, byte ptr [di+8]	;@6A927
	mov	ah, 0	;@6A92A
	push	ax	;@6A92C
	call	MARK_OPERAND_FOR_MODE	;@6A92D
	mov	es, word ptr ds:[88B4h]	;@6A930
	push	word ptr es:[si]	;@6A934
	mov	ax, 4	;@6A937
	push	ax	;@6A93A
	push	word ptr [bp-0Ch]	;@6A93B
	mov	al, byte ptr [di+8]	;@6A93E
	mov	ah, 0	;@6A941
	push	ax	;@6A943
	call	MARK_OPERAND_FOR_MODE	;@6A944
	mov	es, word ptr ds:[889Ch]	;@6A947
	mov	bx, word ptr [bp-6]	;@6A94B
	cmp	byte ptr es:[bx], 16h	;@6A94E
	jne	@@12	;@6A952
	mov	bx, word ptr [bp-8]	;@6A954
	cmp	byte ptr es:[bx], 1Bh	;@6A957
	jne	@@12	;@6A95B
	mov	es, word ptr ds:[88B4h]	;@6A95D
	mov	ax, word ptr es:[bx]	;@6A961
	mov	bx, word ptr [bp-6]	;@6A964
	cmp	ax, word ptr es:[bx]	;@6A967
	jne	@@12	;@6A96A
	mov	bx, word ptr [bp-8]	;@6A96C
	mov	ax, word ptr es:[bx+2]	;@6A96F
	mov	bx, word ptr [bp-6]	;@6A973
	cmp	ax, word ptr es:[bx+2]	;@6A976
	jne	@@12	;@6A97A
	mov	bx, word ptr [bp-8]	;@6A97C
	mov	es, word ptr ds:[889Ch]	;@6A97F
	test	byte ptr es:[bx+1], 1	;@6A983
	je	@@12	;@6A988
	mov	bx, word ptr [bp-6]	;@6A98A
	test	byte ptr es:[bx+1], 1	;@6A98D
	je	@@12	;@6A992
	jmp	@@27	;@6A994
@@12:	mov	es, word ptr ds:[889Ch]	;@6A997
	mov	bx, word ptr [bp-6]	;@6A99B
	cmp	byte ptr es:[bx], 10h	;@6A99E
	jne	@@13	;@6A9A2
	mov	bx, word ptr [bp-8]	;@6A9A4
	cmp	byte ptr es:[bx], 11h	;@6A9A7
	jne	@@13	;@6A9AB
	mov	es, word ptr ds:[88B4h]	;@6A9AD
	mov	bx, word ptr [bp-6]	;@6A9B1
	mov	ax, word ptr es:[bx]	;@6A9B4
	mov	bx, word ptr [bp-8]	;@6A9B7
	cmp	ax, word ptr es:[bx]	;@6A9BA
	jne	@@13	;@6A9BD
	mov	bx, word ptr [bp-6]	;@6A9BF
	push	es	;@6A9C2
	push	bx	;@6A9C3
	mov	bx, word ptr [bp-8]	;@6A9C4
	mov	ax, word ptr es:[bx+2]	;@6A9C7
	dec	ax	;@6A9CB
	dec	ax	;@6A9CC
	pop	bx	;@6A9CD
	pop	es	;@6A9CE
	cmp	word ptr es:[bx+2], ax	;@6A9CF
	jne	@@13	;@6A9D3
	mov	bx, word ptr [bp-8]	;@6A9D5
	mov	es, word ptr ds:[889Ch]	;@6A9D8
	test	byte ptr es:[bx+1], 1	;@6A9DC
	je	@@13	;@6A9E1
	mov	bx, word ptr [bp-6]	;@6A9E3
	test	byte ptr es:[bx+1], 1	;@6A9E6
	je	@@13	;@6A9EB
	jmp	@@27	;@6A9ED
@@13:	mov	bx, word ptr [bp-8]	;@6A9F0
	mov	es, word ptr ds:[889Ch]	;@6A9F3
	and	byte ptr es:[bx+1], 0FEh	;@6A9F7
	mov	bx, word ptr [bp-6]	;@6A9FC
	and	byte ptr es:[bx+1], 0FEh	;@6A9FF
	jmp	@@27	;@6AA04
	cmp	byte ptr ds:[1710h], 0	;@6AA07
	jne	@@14	;@6AA0C
	mov	word ptr [bp-0Ah], 9	;@6AA0E
	jmp	short @@15	;@6AA13
@@14:	mov	word ptr [bp-0Ah], 0Bh	;@6AA15
@@15:	mov	es, word ptr ds:[88B4h]	;@6AA1A
	push	word ptr es:[si]	;@6AA1E
	push	word ptr [bp-0Ah]	;@6AA21
	jmp	@@26	;@6AA24
	cmp	byte ptr ds:[1710h], 0	;@6AA27
	jne	@@16	;@6AA2C
	mov	word ptr [bp-0Ah], 0Dh	;@6AA2E
	jmp	short @@17	;@6AA33
@@16:	mov	word ptr [bp-0Ah], 0Fh	;@6AA35
@@17:	mov	es, word ptr ds:[88B4h]	;@6AA3A
	push	word ptr es:[si]	;@6AA3E
	push	word ptr [bp-0Ah]	;@6AA41
	jmp	@@26	;@6AA44
	mov	word ptr [bp-0Ah], 0Fh	;@6AA47
	mov	es, word ptr ds:[88B4h]	;@6AA4C
	push	word ptr es:[si]	;@6AA50
	push	word ptr [bp-0Ah]	;@6AA53
	jmp	@@26	;@6AA56
	mov	es, word ptr ds:[88B4h]	;@6AA59
	mov	ax, word ptr es:[si]	;@6AA5D
	cmp	ax, word ptr es:[si+2]	;@6AA60
	jae	@@19	;@6AA64
	push	word ptr es:[si+2]	;@6AA66
	push	word ptr [bp-0Ah]	;@6AA6A
	push	word ptr [bp-0Ch]	;@6AA6D
	mov	al, byte ptr [di+8]	;@6AA70
	mov	ah, 0	;@6AA73
	push	ax	;@6AA75
	call	MARK_OPERAND_FOR_MODE	;@6AA76
	mov	word ptr [bp-0Ah], ax	;@6AA79
	test	word ptr [bp-0Ch], 4	;@6AA7C
	je	@@18	;@6AA81
	mov	es, word ptr ds:[889Ch]	;@6AA83
	test	byte ptr es:[si+1], 8	;@6AA87
	je	@@18	;@6AA8C
	jmp	@@27	;@6AA8E
@@18:	mov	es, word ptr ds:[88B4h]	;@6AA91
	push	word ptr es:[si]	;@6AA95
	mov	ax, word ptr [bp-0Ah]	;@6AA98
	and	ax, 0FFFDh	;@6AA9B
	push	ax	;@6AA9E
	push	word ptr [bp-0Ch]	;@6AA9F
	mov	al, byte ptr [di+8]	;@6AAA2
	mov	ah, 0	;@6AAA5
	push	ax	;@6AAA7
	call	MARK_OPERAND_FOR_MODE	;@6AAA8
	jmp	@@27	;@6AAAB
@@19:	mov	es, word ptr ds:[88B4h]	;@6AAAE
	push	word ptr es:[si]	;@6AAB2
	mov	ax, word ptr [bp-0Ah]	;@6AAB5
	and	ax, 0FFFDh	;@6AAB8
	push	ax	;@6AABB
	push	word ptr [bp-0Ch]	;@6AABC
	mov	al, byte ptr [di+8]	;@6AABF
	mov	ah, 0	;@6AAC2
	push	ax	;@6AAC4
	call	MARK_OPERAND_FOR_MODE	;@6AAC5
	mov	word ptr [bp-0Ah], ax	;@6AAC8
	test	word ptr [bp-0Ch], 4	;@6AACB
	je	@@20	;@6AAD0
	mov	es, word ptr ds:[889Ch]	;@6AAD2
	test	byte ptr es:[si+1], 8	;@6AAD6
	je	@@20	;@6AADB
	jmp	@@27	;@6AADD
@@20:	mov	es, word ptr ds:[88B4h]	;@6AAE0
	push	word ptr es:[si+2]	;@6AAE4
	push	word ptr [bp-0Ah]	;@6AAE8
	push	word ptr [bp-0Ch]	;@6AAEB
	mov	al, byte ptr [di+8]	;@6AAEE
	mov	ah, 0	;@6AAF1
	push	ax	;@6AAF3
	call	MARK_OPERAND_FOR_MODE	;@6AAF4
	jmp	@@27	;@6AAF7
	mov	word ptr [bp-0Ah], 0Dh	;@6AAFA
@@21:	test	word ptr [bp-0Ch], 40h	;@6AAFF
	jne	@@22	;@6AB04
	mov	es, word ptr ds:[889Ch]	;@6AB06
	test	byte ptr es:[si+1], 2	;@6AB0A
	je	@@24	;@6AB0F
@@22:	mov	es, word ptr ds:[88B4h]	;@6AB11
	push	word ptr es:[si]	;@6AB15
	mov	ax, word ptr [bp-0Ah]	;@6AB18
	and	ax, 0FFFDh	;@6AB1B
	push	ax	;@6AB1E
	push	word ptr [bp-0Ch]	;@6AB1F
	mov	al, byte ptr [di+8]	;@6AB22
	mov	ah, 0	;@6AB25
	push	ax	;@6AB27
	call	MARK_OPERAND_FOR_MODE	;@6AB28
	mov	word ptr [bp-0Ah], ax	;@6AB2B
	test	word ptr [bp-0Ch], 4	;@6AB2E
	je	@@23	;@6AB33
	mov	es, word ptr ds:[889Ch]	;@6AB35
	test	byte ptr es:[si+1], 8	;@6AB39
	jne	@@27	;@6AB3E
@@23:	mov	es, word ptr ds:[88B4h]	;@6AB40
	push	word ptr es:[si+2]	;@6AB44
	push	word ptr [bp-0Ah]	;@6AB48
	push	word ptr [bp-0Ch]	;@6AB4B
	mov	al, byte ptr [di+8]	;@6AB4E
	mov	ah, 0	;@6AB51
	push	ax	;@6AB53
	call	MARK_OPERAND_FOR_MODE	;@6AB54
	jmp	short @@27	;@6AB57
@@24:	mov	es, word ptr ds:[88B4h]	;@6AB59
	push	word ptr es:[si+2]	;@6AB5D
	push	word ptr [bp-0Ah]	;@6AB61
	push	word ptr [bp-0Ch]	;@6AB64
	mov	al, byte ptr [di+8]	;@6AB67
	mov	ah, 0	;@6AB6A
	push	ax	;@6AB6C
	call	MARK_OPERAND_FOR_MODE	;@6AB6D
	mov	es, word ptr ds:[88B4h]	;@6AB70
	push	word ptr es:[si]	;@6AB74
	xor	ax, ax	;@6AB77
@@25:	push	ax	;@6AB79
@@26:	push	word ptr [bp-0Ch]	;@6AB7A
	mov	al, byte ptr [di+8]	;@6AB7D
	mov	ah, 0	;@6AB80
	push	ax	;@6AB82
	call	MARK_OPERAND_FOR_MODE	;@6AB83
@@27:	dec	word ptr [bp-2]	;@6AB86
	sub	si, 4	;@6AB89
@@28:	cmp	word ptr [bp-2], 0	;@6AB8C
	je	@@29	;@6AB90
	jmp	@@1	;@6AB92
@@29:	pop	di	;@6AB95
	pop	si	;@6AB96
	mov	sp, bp	;@6AB97
	pop	bp	;@6AB99
	dec	bp	;@6AB9A
	ret	2	;@6AB9B
	db	6, 9, 6, 9, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh	;@6AB9E
	db	8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh
	db	8, 7Fh, 8, 7Fh, 8, 0D8h, 5, 0D8h, 5, 0D8h, 5, 0D8h, 5, 0D8h, 5
	db	0D8h, 5, 0D8h, 5, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 98h, 5, 98h
	db	5, 65h, 5, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 98h
	db	5, 98h, 5, 65h, 5, 98h, 5, 98h, 5, 65h, 5, 7Fh, 8, 7Fh, 8, 7Fh
	db	8, 7Fh, 8, 98h, 5, 98h, 5, 65h, 5, 7Fh, 8, 7Fh, 8, 98h, 5, 98h
	db	5, 65h, 5, 98h, 5, 98h, 5, 65h, 5, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh
	db	8, 7Fh, 8, 7Fh, 8, 0F0h, 5, 0F0h, 5, 0F0h, 5, 0F0h, 5, 0F0h, 5
	db	0F0h, 5, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8
	db	7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 0F0h, 5, 0F0h, 5, 7Fh, 8, 7Fh
	db	8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 0CBh, 5, 0CBh
	db	5, 0CBh, 5, 0CBh, 5, 0CBh, 5, 0CBh, 5, 7Fh, 8, 7Fh, 8, 7Fh, 8
	db	0CBh, 5, 0CBh, 5, 0CBh, 5, 0CBh, 5, 0CBh, 5, 7Fh, 8, 6, 9, 6, 9
	db	6, 9, 6, 9, 7Fh, 8, 7Fh, 8, 7Fh, 8, 0BAh, 7, 83h, 6, 0BAh, 7, 0BAh
	db	7, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 71h, 6, 0D9h
	db	7, 0D9h, 7, 98h, 5, 98h, 5, 65h, 5, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh
	db	8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh
	db	8, 7Fh, 8, 7Fh, 8, 87h, 7, 0A7h, 7, 0BAh, 7, 7Fh, 8, 7Fh, 8, 0C7h
	db	7, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Ah, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh
	db	8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh
	db	8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh
	db	8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 6, 9, 6, 9, 7Fh, 8, 7Fh, 8
	db	7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 6, 9, 6, 9, 6, 9, 6, 9, 7Fh, 8
	db	7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8
	db	7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8, 7Fh, 8
	db	7Fh, 8, 0F0h, 5, 0F0h, 5
MARK_OPERAND_FOR_MODE:	inc	bp	;@6AD44
	push	bp	;@6AD45
	mov	bp, sp	;@6AD46
	dec	sp	;@6AD48
	dec	sp	;@6AD49
	push	si	;@6AD4A
	push	di	;@6AD4B
	cmp	word ptr [bp+0Ah], 0	;@6AD4C
	jne	@@1	;@6AD50
	mov	ax, 7	;@6AD52
	jmp	@@33	;@6AD55
@@1:	mov	ax, word ptr [bp+0Ah]	;@6AD58
	shl	ax, 1	;@6AD5B
	shl	ax, 1	;@6AD5D
	mov	si, ax	;@6AD5F
	mov	es, word ptr ds:[889Ch]	;@6AD61
	cmp	byte ptr es:[si], 0B2h	;@6AD65
	jne	@@3	;@6AD69
	test	word ptr [bp+8], 4	;@6AD6B
	je	@@2	;@6AD70
	or	byte ptr es:[si+1], 1	;@6AD72
	mov	ax, 3	;@6AD77
	jmp	@@33	;@6AD7A
@@2:	mov	ax, 7	;@6AD7D
	jmp	@@33	;@6AD80
@@3:	mov	es, word ptr ds:[889Ch]	;@6AD83
	mov	al, byte ptr es:[si]	;@6AD87
	mov	ah, 0	;@6AD8A
	mov	dx, 13h	;@6AD8C
	imul	dx	;@6AD8F
	mov	bx, ax	;@6AD91
	mov	al, byte ptr [bx+3FBFh]	;@6AD93
	mov	ah, 0	;@6AD97
	mov	word ptr [bp-2], ax	;@6AD99
	cmp	word ptr [bp+4], 0	;@6AD9C
	je	@@4	;@6ADA0
	cmp	ax, word ptr [bp+4]	;@6ADA2
	je	@@4	;@6ADA5
	cmp	word ptr [bp-2], 3	;@6ADA7
	jg	@@4	;@6ADAB
	cmp	word ptr [bp+4], 3	;@6ADAD
	jg	@@4	;@6ADB1
	mov	ax, 7	;@6ADB3
	jmp	@@33	;@6ADB6
@@4:	mov	es, word ptr ds:[889Ch]	;@6ADB9
	mov	al, byte ptr es:[si]	;@6ADBD
	mov	ah, 0	;@6ADC0
	cmp	ax, 13h	;@6ADC2
	jne	@@5	;@6ADC5
	jmp	@@27	;@6ADC7
@@5:	jg	@@7	;@6ADCA
	sub	ax, 7	;@6ADCC
	mov	bx, ax	;@6ADCF
	cmp	bx, 0Bh	;@6ADD1
	jbe	@@6	;@6ADD4
	jmp	@@32	;@6ADD6
@@6:	shl	bx, 1	;@6ADD9
	jmp	word ptr cs:[bx+0D1Ah]	;@6ADDB
@@7:	cmp	ax, 18h	;@6ADE0
	jne	@@8	;@6ADE3
	jmp	@@22	;@6ADE5
@@8:	jg	@@10	;@6ADE8
	sub	ax, 14h	;@6ADEA
	mov	bx, ax	;@6ADED
	cmp	bx, 3	;@6ADEF
	jbe	@@9	;@6ADF2
	jmp	@@32	;@6ADF4
@@9:	shl	bx, 1	;@6ADF7
	jmp	word ptr cs:[bx+0D12h]	;@6ADF9
@@10:	cmp	ax, 1Bh	;@6ADFE
	jne	@@11	;@6AE01
	jmp	@@22	;@6AE03
@@11:	jg	@@14	;@6AE06
	cmp	ax, 19h	;@6AE08
	jne	@@12	;@6AE0B
	jmp	@@22	;@6AE0D
@@12:	cmp	ax, 1Ah	;@6AE10
	jne	@@13	;@6AE13
	jmp	@@22	;@6AE15
@@13:	jmp	@@32	;@6AE18
@@14:	cmp	ax, 0B2h	;@6AE1B
	jne	@@15	;@6AE1E
	jmp	@@31	;@6AE20
@@15:	jmp	@@32	;@6AE23
	mov	es, word ptr ds:[88B4h]	;@6AE26
	mov	di, word ptr es:[si]	;@6AE2A
	mov	es, word ptr ds:[888Ah]	;@6AE2D
	cmp	byte ptr es:[di+0Dh], 5	;@6AE31
	je	@@16	;@6AE36
	cmp	byte ptr es:[di+0Dh], 6	;@6AE38
	jne	@@17	;@6AE3D
@@16:	mov	ax, 7	;@6AE3F
	jmp	@@33	;@6AE42
@@17:	test	word ptr [bp+8], 2	;@6AE45
	je	@@18	;@6AE4A
	test	word ptr [bp+6], 4000h	;@6AE4C
	je	@@18	;@6AE51
	mov	es, word ptr ds:[889Ch]	;@6AE53
	or	byte ptr es:[si+1], 1	;@6AE57
@@18:	mov	ax, 7	;@6AE5C
	jmp	@@33	;@6AE5F
	mov	es, word ptr ds:[88B4h]	;@6AE62
	cmp	word ptr es:[si], 0Ch	;@6AE66
	jb	@@20	;@6AE6A
	cmp	word ptr es:[si], 0Fh	;@6AE6C
	ja	@@20	;@6AE70
	test	word ptr [bp+8], 8	;@6AE72
	je	@@19	;@6AE77
	mov	es, word ptr ds:[889Ch]	;@6AE79
	or	byte ptr es:[si+1], 1	;@6AE7D
@@19:	mov	ax, 5	;@6AE82
	jmp	@@33	;@6AE85
@@20:	test	word ptr [bp+8], 1	;@6AE88
	je	@@21	;@6AE8D
	mov	es, word ptr ds:[889Ch]	;@6AE8F
	or	byte ptr es:[si+1], 1	;@6AE93
@@21:	mov	ax, 7	;@6AE98
	jmp	@@33	;@6AE9B
@@22:	test	word ptr [bp+8], 4	;@6AE9E
	jne	@@23	;@6AEA3
	jmp	@@32	;@6AEA5
@@23:	mov	es, word ptr ds:[889Ch]	;@6AEA8
	or	byte ptr es:[si+1], 1	;@6AEAC
	mov	es, word ptr ds:[88B4h]	;@6AEB1
	push	word ptr es:[si]	;@6AEB5
	call	MARK_ADDRESS_REGISTERS	;@6AEB8
	mov	es, word ptr ds:[88B4h]	;@6AEBB
	push	word ptr es:[si+2]	;@6AEBF
	call	MARK_SEGMENT_REGISTER_OPERAND	;@6AEC3
	mov	ax, word ptr [bp+8]	;@6AEC6
	and	ax, 9	;@6AEC9
	or	ax, 2	;@6AECC
	jmp	@@33	;@6AECF
	mov	es, word ptr ds:[88B4h]	;@6AED2
	mov	di, word ptr es:[si]	;@6AED6
	mov	es, word ptr ds:[888Ah]	;@6AED9
	test	byte ptr es:[di+0Eh], 2	;@6AEDD
	je	@@26	;@6AEE2
	cmp	byte ptr es:[di+7], 7	;@6AEE4
	jle	@@24	;@6AEE9
	mov	ax, 7	;@6AEEB
	jmp	@@33	;@6AEEE
@@24:	test	word ptr [bp+8], 1	;@6AEF1
	je	@@25	;@6AEF6
	mov	es, word ptr ds:[889Ch]	;@6AEF8
	or	byte ptr es:[si+1], 1	;@6AEFC
@@25:	mov	ax, 7	;@6AF01
	jmp	@@33	;@6AF04
@@26:	test	word ptr [bp+8], 4	;@6AF07
	je	@@32	;@6AF0C
	mov	es, word ptr ds:[889Ch]	;@6AF0E
	or	byte ptr es:[si+1], 1	;@6AF12
	mov	ax, 3	;@6AF17
	jmp	short @@33	;@6AF1A
@@27:	mov	es, word ptr ds:[88B4h]	;@6AF1C
	mov	di, word ptr es:[si]	;@6AF20
	mov	es, word ptr ds:[888Ah]	;@6AF23
	test	byte ptr es:[di+0Eh], 2	;@6AF27
	je	@@31	;@6AF2C
	cmp	byte ptr es:[di+7], 0Ch	;@6AF2E
	jl	@@29	;@6AF33
	cmp	byte ptr es:[di+7], 0Fh	;@6AF35
	jg	@@29	;@6AF3A
	test	word ptr [bp+8], 8	;@6AF3C
	je	@@28	;@6AF41
	mov	es, word ptr ds:[889Ch]	;@6AF43
	or	byte ptr es:[si+1], 1	;@6AF47
@@28:	mov	ax, 5	;@6AF4C
	jmp	short @@33	;@6AF4F
@@29:	test	word ptr [bp+8], 1	;@6AF51
	je	@@30	;@6AF56
	mov	es, word ptr ds:[889Ch]	;@6AF58
	or	byte ptr es:[si+1], 1	;@6AF5C
	jmp	short @@32	;@6AF61
@@30:	jmp	short @@32	;@6AF63
@@31:	test	word ptr [bp+8], 4	;@6AF65
	je	@@32	;@6AF6A
	mov	es, word ptr ds:[889Ch]	;@6AF6C
	or	byte ptr es:[si+1], 1	;@6AF70
	mov	ax, word ptr [bp+8]	;@6AF75
	and	ax, 9	;@6AF78
	or	ax, 2	;@6AF7B
	jmp	short @@33	;@6AF7E
@@32:	mov	ax, word ptr [bp+8]	;@6AF80
	and	ax, 9	;@6AF83
	or	ax, 7	;@6AF86
@@33:	pop	di	;@6AF89
	pop	si	;@6AF8A
	mov	sp, bp	;@6AF8B
	pop	bp	;@6AF8D
	dec	bp	;@6AF8E
	ret	8	;@6AF8F
	db	9Ch, 0Ch, 1Eh, 0Ch, 1Eh, 0Ch, 1Eh, 0Ch	;@6AF92
	db	8, 0Ch, 0E2h, 0Bh, 0C5h, 0Bh, 0C5h, 0Bh, 0, 0Dh, 0C5h, 0Bh, 0A6h	;@6AF9A
	db	0Bh, 0, 0Dh, 52h, 0Ch, 9Ch, 0Ch, 9Ch, 0Ch, 9Ch, 0Ch
NODE_REGISTER_NUMBER:	inc	bp	;@6AFB2
	push	bp	;@6AFB3
	mov	bp, sp	;@6AFB4
	push	si	;@6AFB6
	mov	si, word ptr [bp+4]	;@6AFB7
	mov	es, word ptr ds:[889Ch]	;@6AFBA
	cmp	byte ptr es:[si], 8	;@6AFBE
	je	@@1	;@6AFC2
	cmp	byte ptr es:[si], 7	;@6AFC4
	jne	@@2	;@6AFC8
@@1:	mov	es, word ptr ds:[88B4h]	;@6AFCA
	mov	ax, word ptr es:[si]	;@6AFCE
	jmp	short @@5	;@6AFD1
@@2:	mov	es, word ptr ds:[889Ch]	;@6AFD3
	cmp	byte ptr es:[si], 10h	;@6AFD7
	je	@@3	;@6AFDB
	cmp	byte ptr es:[si], 11h	;@6AFDD
	je	@@3	;@6AFE1
	cmp	byte ptr es:[si], 0Fh	;@6AFE3
	jne	@@4	;@6AFE7
@@3:	mov	es, word ptr ds:[88B4h]	;@6AFE9
	mov	bx, word ptr es:[si]	;@6AFED
	mov	es, word ptr ds:[888Ah]	;@6AFF0
	test	byte ptr es:[bx+0Eh], 2	;@6AFF4
	je	@@4	;@6AFF9
	mov	es, word ptr ds:[88B4h]	;@6AFFB
	mov	bx, word ptr es:[si]	;@6AFFF
	mov	es, word ptr ds:[888Ah]	;@6B002
	mov	al, byte ptr es:[bx+7]	;@6B006
	cbw	;@6B00A
	jmp	short @@5	;@6B00B
@@4:	xor	ax, ax	;@6B00D
@@5:	pop	si	;@6B00F
	pop	bp	;@6B010
	dec	bp	;@6B011
	ret	2	;@6B012
HAS_CONSTANT_ADDRESS_PART:	inc	bp	;@6B015
	push	bp	;@6B016
	mov	bp, sp	;@6B017
	push	si	;@6B019
	mov	si, word ptr [bp+4]	;@6B01A
	mov	es, word ptr ds:[889Ch]	;@6B01D
	cmp	byte ptr es:[si], 0Ah	;@6B021
	je	@@1	;@6B025
	cmp	byte ptr es:[si], 0Ch	;@6B027
	jne	@@2	;@6B02B
@@1:	mov	ax, 1	;@6B02D
	jmp	short @@6	;@6B030
@@2:	mov	es, word ptr ds:[889Ch]	;@6B032
	cmp	byte ptr es:[si], 0Dh	;@6B036
	jne	@@5	;@6B03A
	mov	es, word ptr ds:[88B4h]	;@6B03C
	mov	bx, word ptr es:[si]	;@6B040
	mov	es, word ptr ds:[888Ah]	;@6B043
	cmp	byte ptr es:[bx+0Dh], 5	;@6B047
	je	@@3	;@6B04C
	mov	es, word ptr ds:[88B4h]	;@6B04E
	mov	bx, word ptr es:[si]	;@6B052
	mov	es, word ptr ds:[888Ah]	;@6B055
	cmp	byte ptr es:[bx+0Dh], 6	;@6B059
	jne	@@4	;@6B05E
@@3:	jmp	short @@5	;@6B060
@@4:	mov	ax, 1	;@6B062
	jmp	short @@6	;@6B065
@@5:	xor	ax, ax	;@6B067
@@6:	pop	si	;@6B069
	pop	bp	;@6B06A
	dec	bp	;@6B06B
	ret	2	;@6B06C
IS_FRAME_VARIABLE_NODE:	inc	bp	;@6B06F
	push	bp	;@6B070
	mov	bp, sp	;@6B071
	push	si	;@6B073
	mov	si, word ptr [bp+4]	;@6B074
	mov	es, word ptr ds:[889Ch]	;@6B077
	cmp	byte ptr es:[si], 0Dh	;@6B07B
	jne	@@3	;@6B07F
	mov	es, word ptr ds:[88B4h]	;@6B081
	mov	bx, word ptr es:[si]	;@6B085
	mov	es, word ptr ds:[888Ah]	;@6B088
	cmp	byte ptr es:[bx+0Dh], 5	;@6B08C
	je	@@1	;@6B091
	mov	es, word ptr ds:[88B4h]	;@6B093
	mov	bx, word ptr es:[si]	;@6B097
	mov	es, word ptr ds:[888Ah]	;@6B09A
	cmp	byte ptr es:[bx+0Dh], 6	;@6B09E
	jne	@@2	;@6B0A3
@@1:	mov	ax, 1	;@6B0A5
	jmp	short @@4	;@6B0A8
@@2:	jmp	short @@3	;@6B0AA
@@3:	xor	ax, ax	;@6B0AC
@@4:	pop	si	;@6B0AE
	pop	bp	;@6B0AF
	dec	bp	;@6B0B0
	ret	2	;@6B0B1
MARK_SEGMENT_REGISTER_OPERAND:	inc	bp	;@6B0B4
	push	bp	;@6B0B5
	mov	bp, sp	;@6B0B6
	push	si	;@6B0B8
	push	di	;@6B0B9
	mov	di, word ptr [bp+4]	;@6B0BA
	or	di, di	;@6B0BD
	je	@@1	;@6B0BF
	mov	ax, di	;@6B0C1
	shl	ax, 1	;@6B0C3
	shl	ax, 1	;@6B0C5
	mov	si, ax	;@6B0C7
	push	si	;@6B0C9
	call	NODE_REGISTER_NUMBER	;@6B0CA
	cmp	ax, 0Ch	;@6B0CD
	jb	@@1	;@6B0D0
	push	si	;@6B0D2
	call	NODE_REGISTER_NUMBER	;@6B0D3
	cmp	ax, 0Fh	;@6B0D6
	ja	@@1	;@6B0D9
	mov	es, word ptr ds:[889Ch]	;@6B0DB
	or	byte ptr es:[si+1], 1	;@6B0DF
@@1:	pop	di	;@6B0E4
	pop	si	;@6B0E5
	pop	bp	;@6B0E6
	dec	bp	;@6B0E7
	ret	2	;@6B0E8
MARK_ADDRESS_REGISTERS:	inc	bp	;@6B0EB
	push	bp	;@6B0EC
	mov	bp, sp	;@6B0ED
	sub	sp, 4	;@6B0EF
	push	si	;@6B0F2
	push	di	;@6B0F3
	mov	ax, word ptr [bp+4]	;@6B0F4
	shl	ax, 1	;@6B0F7
	shl	ax, 1	;@6B0F9
	mov	si, ax	;@6B0FB
	mov	es, word ptr ds:[889Ch]	;@6B0FD
	test	byte ptr es:[si+1], 2	;@6B101
	je	@@1	;@6B106
	jmp	@@21	;@6B108
@@1:	mov	es, word ptr ds:[889Ch]	;@6B10B
	mov	al, byte ptr es:[si]	;@6B10F
	mov	ah, 0	;@6B112
	cmp	ax, 0Dh	;@6B114
	jne	@@2	;@6B117
	jmp	@@10	;@6B119
@@2:	jg	@@4	;@6B11C
	cmp	ax, 8	;@6B11E
	je	@@5	;@6B121
	cmp	ax, 0Ah	;@6B123
	jne	@@3	;@6B126
	jmp	@@10	;@6B128
@@3:	jmp	@@21	;@6B12B
@@4:	cmp	ax, 10h	;@6B12E
	je	@@7	;@6B131
	cmp	ax, 1Fh	;@6B133
	je	@@11	;@6B136
	jmp	@@21	;@6B138
@@5:	mov	es, word ptr ds:[88B4h]	;@6B13B
	mov	bx, word ptr es:[si]	;@6B13F
	sub	bx, 4	;@6B142
	cmp	bx, 6	;@6B145
	jbe	@@6	;@6B148
	jmp	@@21	;@6B14A
@@6:	shl	bx, 1	;@6B14D
	jmp	word ptr cs:[bx+105Fh]	;@6B14F
	mov	es, word ptr ds:[889Ch]	;@6B154
	or	byte ptr es:[si+1], 1	;@6B158
	mov	es, word ptr ds:[88B4h]	;@6B15D
	mov	al, byte ptr es:[si]	;@6B161
	mov	es, word ptr ds:[889Ch]	;@6B164
	mov	byte ptr es:[si+2], al	;@6B168
	jmp	@@21	;@6B16C
@@7:	mov	es, word ptr ds:[88B4h]	;@6B16F
	mov	di, word ptr es:[si]	;@6B173
	mov	es, word ptr ds:[888Ah]	;@6B176
	test	byte ptr es:[di+0Eh], 2	;@6B17A
	jne	@@8	;@6B17F
	jmp	@@21	;@6B181
@@8:	mov	es, word ptr ds:[888Ah]	;@6B184
	mov	al, byte ptr es:[di+7]	;@6B188
	cbw	;@6B18C
	sub	ax, 4	;@6B18D
	mov	bx, ax	;@6B190
	cmp	bx, 6	;@6B192
	jbe	@@9	;@6B195
	jmp	@@21	;@6B197
@@9:	shl	bx, 1	;@6B19A
	jmp	word ptr cs:[bx+1051h]	;@6B19C
	mov	es, word ptr ds:[889Ch]	;@6B1A1
	or	byte ptr es:[si+1], 1	;@6B1A5
	jmp	@@21	;@6B1AA
@@10:	jmp	@@20	;@6B1AD
@@11:	mov	es, word ptr ds:[889Ch]	;@6B1B0
	test	byte ptr es:[si+1], 10h	;@6B1B4
	je	@@12	;@6B1B9
	jmp	@@21	;@6B1BB
@@12:	mov	es, word ptr ds:[88B4h]	;@6B1BE
	mov	ax, word ptr es:[si]	;@6B1C2
	shl	ax, 1	;@6B1C5
	shl	ax, 1	;@6B1C7
	mov	word ptr [bp-2], ax	;@6B1C9
	mov	ax, word ptr es:[si+2]	;@6B1CC
	shl	ax, 1	;@6B1D0
	shl	ax, 1	;@6B1D2
	mov	di, ax	;@6B1D4
	push	di	;@6B1D6
	call	HAS_CONSTANT_ADDRESS_PART	;@6B1D7
	or	ax, ax	;@6B1DA
	je	@@13	;@6B1DC
	mov	es, word ptr ds:[88B4h]	;@6B1DE
	push	word ptr es:[si]	;@6B1E2
	call	MARK_ADDRESS_REGISTERS	;@6B1E5
	jmp	@@19	;@6B1E8
@@13:	push	word ptr [bp-2]	;@6B1EB
	call	HAS_CONSTANT_ADDRESS_PART	;@6B1EE
	or	ax, ax	;@6B1F1
	je	@@14	;@6B1F3
	mov	es, word ptr ds:[88B4h]	;@6B1F5
	push	word ptr es:[si+2]	;@6B1F9
	call	MARK_ADDRESS_REGISTERS	;@6B1FD
	mov	bx, word ptr [bp-2]	;@6B200
	mov	es, word ptr ds:[889Ch]	;@6B203
	or	byte ptr es:[bx+1], 1	;@6B207
	jmp	@@20	;@6B20C
@@14:	push	word ptr [bp-2]	;@6B20F
	call	NODE_REGISTER_NUMBER	;@6B212
	sub	ax, 4	;@6B215
	mov	bx, ax	;@6B218
	cmp	bx, 6	;@6B21A
	ja	@@18	;@6B21D
	shl	bx, 1	;@6B21F
	jmp	word ptr cs:[bx+1043h]	;@6B221
	push	di	;@6B226
	call	IS_FRAME_VARIABLE_NODE	;@6B227
	or	ax, ax	;@6B22A
	je	@@15	;@6B22C
	mov	es, word ptr ds:[889Ch]	;@6B22E
	or	byte ptr es:[di+1], 1	;@6B232
@@15:	mov	bx, word ptr [bp-2]	;@6B237
	mov	es, word ptr ds:[889Ch]	;@6B23A
	or	byte ptr es:[bx+1], 1	;@6B23E
	jmp	short @@20	;@6B243
	push	di	;@6B245
	call	NODE_REGISTER_NUMBER	;@6B246
	mov	word ptr [bp-4], ax	;@6B249
	cmp	word ptr [bp-4], 8	;@6B24C
	je	@@16	;@6B250
	cmp	word ptr [bp-4], 9	;@6B252
	jne	@@17	;@6B256
@@16:	mov	es, word ptr ds:[889Ch]	;@6B258
	or	byte ptr es:[di+1], 1	;@6B25C
@@17:	mov	bx, word ptr [bp-2]	;@6B261
	mov	es, word ptr ds:[889Ch]	;@6B264
	or	byte ptr es:[bx+1], 1	;@6B268
	jmp	short @@20	;@6B26D
@@18:	push	di	;@6B26F
	call	NODE_REGISTER_NUMBER	;@6B270
	sub	ax, 4	;@6B273
	mov	bx, ax	;@6B276
	cmp	bx, 6	;@6B278
	ja	@@21	;@6B27B
	shl	bx, 1	;@6B27D
	jmp	word ptr cs:[bx+1035h]	;@6B27F
	push	word ptr [bp-2]	;@6B284
	call	IS_FRAME_VARIABLE_NODE	;@6B287
	or	ax, ax	;@6B28A
	je	@@19	;@6B28C
	mov	bx, word ptr [bp-2]	;@6B28E
	mov	es, word ptr ds:[889Ch]	;@6B291
	or	byte ptr es:[bx+1], 1	;@6B295
@@19:	mov	es, word ptr ds:[889Ch]	;@6B29A
	or	byte ptr es:[di+1], 1	;@6B29E
@@20:	mov	es, word ptr ds:[889Ch]	;@6B2A3
	or	byte ptr es:[si+1], 1	;@6B2A7
@@21:	pop	di	;@6B2AC
	pop	si	;@6B2AD
	mov	sp, bp	;@6B2AE
	pop	bp	;@6B2B0
	dec	bp	;@6B2B1
	ret	2	;@6B2B2
	db	1Ah, 10h, 2Ch, 10h, 2Ch, 10h, 2Ch, 10h, 4, 10h, 4, 10h, 1Ah, 10h	;@6B2B5
	db	2Ch, 10h, 0EFh, 0Fh, 0EFh, 0Fh, 0EFh, 0Fh, 0A6h, 0Fh, 0A6h, 0Fh	;@6B2C3
	db	0C5h, 0Fh
	db	21h, 0Fh, 2Ch, 10h, 2Ch, 10h, 2Ch, 10h, 21h, 0Fh, 21h, 0Fh, 21h	;@6B2D1
	db	0Fh
	db	0D4h, 0Eh, 2Ch, 10h, 2Ch, 10h, 2Ch, 10h, 0D4h, 0Eh, 0D4h, 0Eh	;@6B2DF
	db	0D4h, 0Eh
O155	ends
	end
