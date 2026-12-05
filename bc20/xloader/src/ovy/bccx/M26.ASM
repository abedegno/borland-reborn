	.286p
	locals
S0000	segment at 0
	org	2D2h
PM_002D2	label	far
	org	3A9h
PM_003A9	label	far
	org	402h
PM_BCC_RUNTIME_COPY	label	far
S0000	ends
S0010	segment at 10h
	org	1D7Bh
PM_01E7B	label	far
	org	1EFEh
PM_01FFE	label	far
	org	2DEEh
PM_02EEE	label	far
	org	2E11h
PM_02F11	label	far
	org	2E59h
PM_02F59	label	far
S0010	ends
S0020	segment at 20h
	org	0C6h
PM_005D6	label	far
	org	10Dh
PM_0061D	label	far
S0020	ends
S0030	segment at 30h
	org	4
PM_00A44	label	far
	org	74h
PM_00AB4	label	far
	org	0C5h
PM_00B05	label	far
	org	129h
PM_00B69	label	far
S0030	ends
S0110	segment at 110h
	org	9
PM_0A709	label	far
S0110	ends
S0120	segment at 120h
	org	4
PM_0A764	label	far
S0120	ends
S0128	segment at 128h
	org	33h
PM_0A793	label	far
S0128	ends
S0150	segment at 150h
	org	5
PM_0AA35	label	far
S0150	ends
S0160	segment at 160h
	org	4
PM_0AAA4	label	far
S0160	ends
S0170	segment at 170h
	org	8
PM_0AAD8	label	far
S0170	ends
S0288	segment at 288h
	org	2Ah
PM_0AECA	label	far
S0288	ends
S0370	segment at 370h
	org	2Ah
PM_0B75A	label	far
	org	34h
PM_0B764	label	far
S0370	ends
S0380	segment at 380h
	org	20h
PM_FINISH_FUNCTION_STATE	label	far
S0380	ends
S03E0	segment at 3E0h
	org	25h
PM_0BF85	label	far
	org	2Fh
PM_0BF8F	label	far
S03E0	ends
S0410	segment at 410h
	org	20h
PM_0C060	label	far
S0410	ends
S0460	segment at 460h
	org	20h
PM_0C170	label	far
S0460	ends
S0470	segment at 470h
	org	25h
PM_0C1A5	label	far
S0470	ends
S0480	segment at 480h
	org	25h
PM_PARSE_POINTER_DECLARATOR_480	label	far
	org	2Fh
PM_NEW_RECORD_TYPE	label	far
	org	34h
PM_PARSE_DECL_SPECIFIERS	label	far
	org	39h
PM_ADD_CV_QUALIFIERS	label	far
	org	3Eh
PM_PARSE_DECLARATOR	label	far
	org	4Dh
PM_0C20D	label	far
	org	5Ch
PM_0C21C_480	label	far
	org	66h
PM_0C226_480	label	far
S0480	ends
S0488	segment at 488h
	org	20h
PM_PARSE_FUNCTION_DECLARATOR	label	far
	org	2Fh
PM_NEW_RECORD_TYPE_488	label	far
	org	34h
PM_PARSE_DECL_SPECIFIERS_488	label	far
	org	39h
PM_ADD_CV_QUALIFIERS_488	label	far
	org	43h
PM_PARSE_TYPE_MODIFIERS	label	far
	org	4Dh
PM_0C20D_488	label	far
	org	5Ch
PM_0C21C	label	far
	org	61h
PM_0C221	label	far
S0488	ends
S04C8	segment at 4C8h
	org	2Ah
PM_0C3CA	label	far
	org	2Fh
PM_0C3CF	label	far
	org	4Dh
PM_0C3ED	label	far
S04C8	ends
S0508	segment at 508h
	org	2Fh
PM_0C4CF_508	label	far
S0508	ends
S0598	segment at 598h
	org	34h
PM_0C724	label	far
S0598	ends

O136	segment para public 'CODE'
	assume	cs:O136
KIND_TIMES_10_O136:	push	bp	;@60210
	mov	bp, sp	;@60211
	mov	al, byte ptr [bp+6]	;@60213
	mov	ah, 0	;@60216
	mov	dx, 0Ah	;@60218
	imul	dx	;@6021B
	pop	bp	;@6021D
	retf	2	;@6021E
NEW_ARRAY_TYPE_O136:	push	bp	;@60221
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
	call	far ptr PM_003A9	;@6024B
	cmp	dx, 0FFh	;@60250
	jl	@@4	;@60254
	jg	@@1	;@60256
	cmp	ax, 0FFFFh	;@60258
	jbe	@@4	;@6025B
@@1:	mov	ax, 0Ch	;@6025D
	push	ax	;@60260
	call	far ptr PM_0061D	;@60261
	inc	sp	;@60266
	inc	sp	;@60267
	jmp	short @@4	;@60268
@@2:	mov	cx, word ptr [bp-2]	;@6026A
	mov	bx, word ptr [bp-4]	;@6026D
	mov	dx, word ptr [bp+0Ch]	;@60270
	mov	ax, word ptr [bp+0Ah]	;@60273
	call	far ptr PM_003A9	;@60276
	or	dx, dx	;@6027B
	jl	@@4	;@6027D
	jg	@@3	;@6027F
	cmp	ax, 0FFFFh	;@60281
	jbe	@@4	;@60284
@@3:	mov	ax, 0Ch	;@60286
	push	ax	;@60289
	call	far ptr PM_0061D	;@6028A
	inc	sp	;@6028F
	inc	sp	;@60290
@@4:	push	ds	;@60291
	mov	ax, 65B6h	;@60292
	push	ax	;@60295
	mov	ax, 0Ah	;@60296
	push	ax	;@60299
	call	far ptr PM_0BF85	;@6029A
	mov	si, ax	;@6029F
	push	word ptr ds:[65B6h]	;@602A1
	push	si	;@602A5
	xor	ax, ax	;@602A6
	push	ax	;@602A8
	mov	ax, 0Ah	;@602A9
	push	ax	;@602AC
	call	far ptr PM_0AA35	;@602AD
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
MAKE_ENUM_TYPE_O136:	push	bp	;@602DD
	mov	bp, sp	;@602DE
	push	si	;@602E0
	push	ds	;@602E1
	mov	ax, 65B6h	;@602E2
	push	ax	;@602E5
	mov	ax, 0Ah	;@602E6
	push	ax	;@602E9
	call	far ptr PM_0BF85	;@602EA
	mov	si, ax	;@602EF
	push	word ptr ds:[65B6h]	;@602F1
	push	si	;@602F5
	xor	ax, ax	;@602F6
	push	ax	;@602F8
	mov	ax, 0Ah	;@602F9
	push	ax	;@602FC
	call	far ptr PM_0AA35	;@602FD
	mov	es, word ptr ds:[65B6h]	;@60302
	mov	byte ptr es:[si], 15h	;@60306
	mov	ax, word ptr [bp+6]	;@6030A
	mov	word ptr es:[si+5], ax	;@6030D
	mov	word ptr es:[si+3], 2	;@60311
	mov	ax, si	;@60317
	pop	si	;@60319
	pop	bp	;@6031A
	retf	2	;@6031B
NEW_FUNCTION_TYPE_O136:	push	bp	;@6031E
	mov	bp, sp	;@6031F
	push	si	;@60321
	push	ds	;@60322
	mov	ax, 65B6h	;@60323
	push	ax	;@60326
	mov	ax, 0Ah	;@60327
	push	ax	;@6032A
	call	far ptr PM_0BF85	;@6032B
	mov	si, ax	;@60330
	push	word ptr ds:[65B6h]	;@60332
	push	si	;@60336
	xor	ax, ax	;@60337
	push	ax	;@60339
	mov	ax, 0Ah	;@6033A
	push	ax	;@6033D
	call	far ptr PM_0AA35	;@6033E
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
NEW_POINTER_TYPE_O136:	push	bp	;@6036E
	mov	bp, sp	;@6036F
	push	si	;@60371
	push	ds	;@60372
	mov	ax, 65B6h	;@60373
	push	ax	;@60376
	mov	ax, 0Ah	;@60377
	push	ax	;@6037A
	call	far ptr PM_0BF85	;@6037B
	mov	si, ax	;@60380
	push	word ptr ds:[65B6h]	;@60382
	push	si	;@60386
	xor	ax, ax	;@60387
	push	ax	;@60389
	mov	ax, 0Ah	;@6038A
	push	ax	;@6038D
	call	far ptr PM_0AA35	;@6038E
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
NEW_STRUCT_TYPE_O136:	push	bp	;@603C0
	mov	bp, sp	;@603C1
	push	si	;@603C3
	push	ds	;@603C4
	mov	ax, 65B6h	;@603C5
	push	ax	;@603C8
	mov	ax, 0Ah	;@603C9
	push	ax	;@603CC
	call	far ptr PM_0BF85	;@603CD
	mov	si, ax	;@603D2
	push	word ptr ds:[65B6h]	;@603D4
	push	si	;@603D8
	xor	ax, ax	;@603D9
	push	ax	;@603DB
	mov	ax, 0Ah	;@603DC
	push	ax	;@603DF
	call	far ptr PM_0AA35	;@603E0
	mov	es, word ptr ds:[65B6h]	;@603E5
	mov	byte ptr es:[si], 13h	;@603E9
	mov	al, byte ptr [bp+6]	;@603ED
	mov	byte ptr es:[si+9], al	;@603F0
	mov	ax, si	;@603F4
	pop	si	;@603F6
	pop	bp	;@603F7
	retf	2	;@603F8
SIZE_OF_TYPE_CHECKED_O136:	push	bp	;@603FB
	mov	bp, sp	;@603FC
	sub	sp, 4	;@603FE
	push	si	;@60401
	push	di	;@60402
	mov	si, word ptr [bp+6]	;@60403
	or	si, si	;@60406
	jne	@@1	;@60408
	xor	dx, dx	;@6040A
	mov	ax, 1	;@6040C
	jmp	@@8	;@6040F
@@1:	mov	word ptr [bp-2], 0	;@60412
	mov	word ptr [bp-4], 1	;@60417
	jmp	short @@3	;@6041C
@@2:	mov	es, word ptr ds:[65B6h]	;@6041E
	mov	cx, word ptr es:[si+5]	;@60422
	mov	bx, word ptr es:[si+3]	;@60426
	mov	dx, word ptr [bp-2]	;@6042A
	mov	ax, word ptr [bp-4]	;@6042D
	call	far ptr PM_003A9	;@60430
	mov	word ptr [bp-2], dx	;@60435
	mov	word ptr [bp-4], ax	;@60438
	mov	es, word ptr ds:[65B6h]	;@6043B
	mov	si, word ptr es:[si+7]	;@6043F
@@3:	mov	es, word ptr ds:[65B6h]	;@60443
	cmp	byte ptr es:[si], 11h	;@60447
	je	@@2	;@6044B
	mov	al, byte ptr es:[si]	;@6044D
	mov	ah, 0	;@60450
	cmp	ax, 13h	;@60452
	je	@@4	;@60455
	cmp	ax, 14h	;@60457
	je	@@4	;@6045A
	cmp	ax, 15h	;@6045C
	je	@@5	;@6045F
	jmp	short @@6	;@60461
@@4:	mov	es, word ptr ds:[65B6h]	;@60463
	mov	di, word ptr es:[si+3]	;@60467
	or	di, di	;@6046B
	jne	@@7	;@6046D
	mov	word ptr ds:[616Ah], 0	;@6046F
	mov	bx, word ptr es:[si+7]	;@60475
	mov	es, word ptr ds:[65DEh]	;@60479
	push	word ptr es:[bx+2]	;@6047D
	call	far ptr PM_0AECA	;@60481
	push	dx	;@60486
	push	ax	;@60487
	mov	ax, 10Bh	;@60488
	push	ax	;@6048B
	call	far ptr PM_0061D	;@6048C
	add	sp, 6	;@60491
	mov	es, word ptr ds:[65B6h]	;@60494
	mov	word ptr es:[si+3], 1	;@60498
	jmp	short @@7	;@6049E
@@5:	mov	es, word ptr ds:[65B6h]	;@604A0
	mov	di, word ptr es:[si+3]	;@604A4
	jmp	short @@7	;@604A8
@@6:	mov	es, word ptr ds:[65B6h]	;@604AA
	mov	al, byte ptr es:[si]	;@604AE
	mov	ah, 0	;@604B1
	shl	ax, 1	;@604B3
	shl	ax, 1	;@604B5
	mov	bx, ax	;@604B7
	mov	al, byte ptr [bx+394Bh]	;@604B9
	cbw	;@604BD
	mov	di, ax	;@604BE
@@7:	mov	bx, di	;@604C0
	xor	cx, cx	;@604C2
	mov	dx, word ptr [bp-2]	;@604C4
	mov	ax, word ptr [bp-4]	;@604C7
	call	far ptr PM_003A9	;@604CA
@@8:	pop	di	;@604CF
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
TYPE_RECORDS_COMPATIBLE_O136:	push	bp	;@60531
	mov	bp, sp	;@60532
	sub	sp, 8	;@60534
	push	si	;@60537
	push	di	;@60538
	mov	si, word ptr [bp+0Ah]	;@60539
	mov	di, word ptr [bp+8]	;@6053C
@@1:	cmp	si, di	;@6053F
	jne	@@2	;@60541
	mov	ax, 1	;@60543
	jmp	@@38	;@60546
@@2:	mov	es, word ptr ds:[65B6h]	;@60549
	mov	al, byte ptr es:[si]	;@6054D
	cmp	al, byte ptr es:[di]	;@60550
	je	@@3	;@60553
	xor	ax, ax	;@60555
	jmp	@@38	;@60557
@@3:	mov	es, word ptr ds:[65B6h]	;@6055A
	mov	al, byte ptr es:[si]	;@6055E
	mov	ah, 0	;@60561
	sub	ax, 0Dh	;@60563
	mov	bx, ax	;@60566
	cmp	bx, 8	;@60568
	jbe	@@4	;@6056B
	jmp	@@34	;@6056D
@@4:	shl	bx, 1	;@60570
	jmp	word ptr cs:[bx+5FDh]	;@60572
	mov	es, word ptr ds:[65B6h]	;@60577
	mov	ax, word ptr es:[si+5]	;@6057B
	mov	dx, word ptr es:[si+3]	;@6057F
	cmp	ax, word ptr es:[di+5]	;@60583
	jne	@@5	;@60587
	cmp	dx, word ptr es:[di+3]	;@60589
	je	@@6	;@6058D
@@5:	mov	es, word ptr ds:[65B6h]	;@6058F
	mov	ax, word ptr es:[si+3]	;@60593
	or	ax, word ptr es:[si+5]	;@60597
	je	@@6	;@6059B
	mov	ax, word ptr es:[di+3]	;@6059D
	or	ax, word ptr es:[di+5]	;@605A1
	je	@@6	;@605A5
	xor	ax, ax	;@605A7
	jmp	@@38	;@605A9
@@6:	mov	es, word ptr ds:[65B6h]	;@605AC
	mov	si, word ptr es:[si+7]	;@605B0
	mov	di, word ptr es:[di+7]	;@605B4
	jmp	@@34	;@605B8
	xor	ax, ax	;@605BB
	jmp	@@38	;@605BD
	mov	es, word ptr ds:[65B6h]	;@605C0
	mov	al, byte ptr es:[si+7]	;@605C4
	cmp	al, byte ptr es:[di+7]	;@605C8
	je	@@7	;@605CC
	xor	ax, ax	;@605CE
	jmp	@@38	;@605D0
@@7:	mov	es, word ptr ds:[65B6h]	;@605D3
	mov	al, byte ptr es:[si+8]	;@605D7
	mov	byte ptr [bp-1], al	;@605DB
	mov	al, byte ptr es:[di+8]	;@605DE
	mov	byte ptr [bp-2], al	;@605E2
	test	byte ptr [bp-1], 8	;@605E5
	je	@@11	;@605E9
	mov	al, byte ptr [bp-1]	;@605EB
	cbw	;@605EE
	and	ax, 0FFF7h	;@605EF
	push	ax	;@605F2
	mov	al, byte ptr [bp-2]	;@605F3
	cbw	;@605F6
	and	ax, 0FFF7h	;@605F7
	pop	dx	;@605FA
	cmp	dx, ax	;@605FB
	je	@@8	;@605FD
	xor	ax, ax	;@605FF
	jmp	@@38	;@60601
@@8:	test	byte ptr [bp-2], 8	;@60604
	je	@@9	;@60608
	jmp	@@22	;@6060A
@@9:	push	di	;@6060D
	call	PARAMS_UNCHANGED_BY_PROMOTE	;@6060E
	or	ax, ax	;@60611
	je	@@10	;@60613
	jmp	@@22	;@60615
@@10:	xor	ax, ax	;@60618
	jmp	@@38	;@6061A
@@11:	test	byte ptr [bp-2], 8	;@6061D
	je	@@15	;@60621
	mov	al, byte ptr [bp-2]	;@60623
	cbw	;@60626
	and	ax, 0FFF7h	;@60627
	push	ax	;@6062A
	mov	al, byte ptr [bp-1]	;@6062B
	cbw	;@6062E
	and	ax, 0FFF7h	;@6062F
	pop	dx	;@60632
	cmp	dx, ax	;@60633
	je	@@12	;@60635
	xor	ax, ax	;@60637
	jmp	@@38	;@60639
@@12:	test	byte ptr [bp-1], 8	;@6063C
	je	@@13	;@60640
	jmp	@@22	;@60642
@@13:	push	si	;@60645
	call	PARAMS_UNCHANGED_BY_PROMOTE	;@60646
	or	ax, ax	;@60649
	je	@@14	;@6064B
	jmp	@@22	;@6064D
@@14:	xor	ax, ax	;@60650
	jmp	@@38	;@60652
@@15:	mov	al, byte ptr [bp-1]	;@60655
	cmp	al, byte ptr [bp-2]	;@60658
	je	@@16	;@6065B
	xor	ax, ax	;@6065D
	jmp	@@38	;@6065F
@@16:	mov	al, byte ptr [bp+6]	;@60662
	cbw	;@60665
	mov	word ptr [bp-8], ax	;@60666
	cmp	byte ptr [bp+6], 3	;@60669
	je	@@17	;@6066D
	mov	word ptr [bp-8], 0	;@6066F
@@17:	mov	es, word ptr ds:[65B6h]	;@60674
	mov	ax, word ptr es:[si+5]	;@60678
	mov	word ptr [bp-4], ax	;@6067C
	mov	ax, word ptr es:[di+5]	;@6067F
	jmp	short @@20	;@60683
@@18:	mov	bx, word ptr [bp-4]	;@60685
	mov	es, word ptr ds:[83B2h]	;@60688
	push	word ptr es:[bx+2]	;@6068C
	mov	bx, word ptr [bp-6]	;@60690
	push	word ptr es:[bx+2]	;@60693
	mov	al, byte ptr [bp-8]	;@60697
	push	ax	;@6069A
	push	cs	;@6069B
	call	TYPE_RECORDS_COMPATIBLE_O136	;@6069C
	or	ax, ax	;@6069F
	jne	@@19	;@606A1
	xor	ax, ax	;@606A3
	jmp	@@38	;@606A5
@@19:	mov	bx, word ptr [bp-4]	;@606A8
	mov	es, word ptr ds:[83B2h]	;@606AB
	mov	ax, word ptr es:[bx+6]	;@606AF
	mov	word ptr [bp-4], ax	;@606B3
	mov	bx, word ptr [bp-6]	;@606B6
	mov	ax, word ptr es:[bx+6]	;@606B9
@@20:	mov	word ptr [bp-6], ax	;@606BD
	cmp	word ptr [bp-4], 0	;@606C0
	je	@@21	;@606C4
	cmp	word ptr [bp-6], 0	;@606C6
	jne	@@18	;@606CA
@@21:	mov	ax, word ptr [bp-4]	;@606CC
	cmp	ax, word ptr [bp-6]	;@606CF
	je	@@22	;@606D2
	xor	ax, ax	;@606D4
	jmp	@@38	;@606D6
@@22:	jmp	@@33	;@606D9
	mov	es, word ptr ds:[65B6h]	;@606DC
	cmp	word ptr es:[si+5], 0	;@606E0
	jne	@@23	;@606E5
	cmp	word ptr es:[di+5], 0	;@606E7
	je	@@25	;@606EC
	xor	ax, ax	;@606EE
	jmp	@@38	;@606F0
@@23:	mov	es, word ptr ds:[65B6h]	;@606F3
	cmp	word ptr es:[di+5], 0	;@606F7
	jne	@@24	;@606FC
	xor	ax, ax	;@606FE
	jmp	@@38	;@60700
@@24:	mov	es, word ptr ds:[65B6h]	;@60703
	push	word ptr ds:[7AB8h]	;@60707
	push	word ptr es:[si+5]	;@6070B
	push	word ptr ds:[7AB8h]	;@6070F
	push	word ptr es:[di+5]	;@60713
	call	far ptr PM_0A709	;@60717
	or	ax, ax	;@6071C
	je	@@25	;@6071E
	xor	ax, ax	;@60720
	jmp	@@38	;@60722
@@25:	mov	es, word ptr ds:[65B6h]	;@60725
	mov	al, byte ptr es:[si+8]	;@60729
	cmp	al, byte ptr es:[di+8]	;@6072D
	je	@@26	;@60731
	xor	ax, ax	;@60733
	jmp	@@38	;@60735
@@26:	cmp	byte ptr [bp+6], 0	;@60738
	jne	@@27	;@6073C
	mov	es, word ptr ds:[65B6h]	;@6073E
	mov	al, byte ptr es:[si+7]	;@60742
	cmp	al, byte ptr es:[di+7]	;@60746
	je	@@27	;@6074A
	xor	ax, ax	;@6074C
	jmp	@@38	;@6074E
@@27:	cmp	byte ptr [bp+6], 3	;@60751
	jne	@@31	;@60755
	mov	es, word ptr ds:[65B6h]	;@60757
	mov	al, byte ptr es:[si+7]	;@6075B
	cmp	al, byte ptr es:[di+7]	;@6075F
	je	@@28	;@60763
	xor	ax, ax	;@60765
	jmp	@@38	;@60767
@@28:	mov	es, word ptr ds:[65B6h]	;@6076A
	mov	bx, word ptr es:[si+3]	;@6076E
	cmp	byte ptr es:[bx], 0Ch	;@60772
	jne	@@29	;@60776
	mov	bx, word ptr es:[di+3]	;@60778
	cmp	byte ptr es:[bx], 2	;@6077C
	jbe	@@30	;@60780
@@29:	mov	es, word ptr ds:[65B6h]	;@60782
	mov	bx, word ptr es:[si+3]	;@60786
	cmp	byte ptr es:[bx], 2	;@6078A
	ja	@@33	;@6078E
	mov	bx, word ptr es:[di+3]	;@60790
	cmp	byte ptr es:[bx], 0Ch	;@60794
	jne	@@33	;@60798
@@30:	mov	ax, 1	;@6079A
	jmp	short @@38	;@6079D
@@31:	cmp	byte ptr [bp+6], 1	;@6079F
	jne	@@33	;@607A3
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
	jg	@@32	;@607BD
	mov	al, byte ptr es:[si+7]	;@607BF
	cbw	;@607C3
	and	ax, 2	;@607C4
	push	ax	;@607C7
	mov	al, byte ptr es:[di+7]	;@607C8
	cbw	;@607CC
	and	ax, 2	;@607CD
	pop	dx	;@607D0
	cmp	dx, ax	;@607D1
	jle	@@33	;@607D3
@@32:	xor	ax, ax	;@607D5
	jmp	short @@38	;@607D7
@@33:	mov	es, word ptr ds:[65B6h]	;@607D9
	mov	si, word ptr es:[si+3]	;@607DD
	mov	di, word ptr es:[di+3]	;@607E1
@@34:	cmp	byte ptr [bp+6], 2	;@607E5
	jne	@@35	;@607E9
	mov	byte ptr [bp+6], 1	;@607EB
@@35:	or	si, si	;@607EF
	je	@@36	;@607F1
	or	di, di	;@607F3
	je	@@36	;@607F5
	jmp	@@1	;@607F7
@@36:	cmp	si, di	;@607FA
	jne	@@37	;@607FC
	mov	ax, 1	;@607FE
	jmp	short @@38	;@60801
@@37:	xor	ax, ax	;@60803
@@38:	pop	di	;@60805
	pop	si	;@60806
	mov	sp, bp	;@60807
	pop	bp	;@60809
	retf	6	;@6080A
	db	0CCh, 4, 15h, 5, 15h, 5, 15h, 5, 67h, 3, 0B0h, 3, 0ABh, 3, 0ABh	;@6080D
	db	3, 0ABh, 3
BCC_INTEGER_COERCE_O136:	push	bp	;@6081F
	mov	bp, sp	;@60820
	mov	al, byte ptr [bp+6]	;@60822
	mov	ah, 0	;@60825
	dec	ax	;@60827
	mov	bx, ax	;@60828
	cmp	bx, 5	;@6082A
	jbe	@@1	;@6082D
	jmp	@@4	;@6082F
@@1:	shl	bx, 1	;@60832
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
	jne	@@2	;@6085C
	jmp	@@4	;@6085E
@@2:	mov	ax, word ptr ds:[39AEh]	;@60861
	mov	dx, word ptr ds:[39ACh]	;@60864
	not	dx	;@60868
	not	ax	;@6086A
	or	word ptr [bp+8], dx	;@6086C
	or	word ptr [bp+0Ah], ax	;@6086F
	jmp	@@4	;@60872
	mov	ax, word ptr ds:[39AEh]	;@60875
	mov	dx, word ptr ds:[39ACh]	;@60878
	jmp	@@3	;@6087C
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
	je	@@4	;@608A2
	mov	ax, word ptr ds:[39BEh]	;@608A4
	mov	dx, word ptr ds:[39BCh]	;@608A7
	not	dx	;@608AB
	not	ax	;@608AD
	or	word ptr [bp+8], dx	;@608AF
	or	word ptr [bp+0Ah], ax	;@608B2
	jmp	short @@4	;@608B5
	mov	ax, word ptr ds:[39BEh]	;@608B7
	mov	dx, word ptr ds:[39BCh]	;@608BA
	jmp	short @@3	;@608BE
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
	je	@@4	;@608E3
	mov	ax, word ptr ds:[39CEh]	;@608E5
	mov	dx, word ptr ds:[39CCh]	;@608E8
	not	dx	;@608EC
	not	ax	;@608EE
	or	word ptr [bp+8], dx	;@608F0
	or	word ptr [bp+0Ah], ax	;@608F3
	jmp	short @@4	;@608F6
	mov	ax, word ptr ds:[39CEh]	;@608F8
	mov	dx, word ptr ds:[39CCh]	;@608FB
@@3:	and	word ptr [bp+8], dx	;@608FF
	and	word ptr [bp+0Ah], ax	;@60902
@@4:	mov	dx, word ptr [bp+0Ah]	;@60905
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
	call	far ptr PM_003A9	;@60944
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
	call	far ptr PM_003A9	;@60974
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
	call	far ptr PM_0C060	;@6099D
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
	call	far ptr PM_002D2	;@609B5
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
	call	far ptr PM_0061D	;@609D6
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
ALLOC_ARRAY_SEGMENTS_O136:	push	bp	;@609FA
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
	call	far ptr PM_0B75A	;@60A12
	mov	word ptr [bp-6], ax	;@60A17
	jmp	short @@2	;@60A1A
@@1:	call	far ptr PM_0B75A	;@60A1C
	sub	word ptr [bp-4], 0	;@60A21
	sbb	word ptr [bp-2], 1	;@60A25
@@2:	cmp	word ptr [bp-2], 1	;@60A29
	jg	@@1	;@60A2D
	jne	@@3	;@60A2F
	cmp	word ptr [bp-4], 0	;@60A31
	ja	@@1	;@60A35
@@3:	mov	ax, word ptr [bp-6]	;@60A37
	mov	sp, bp	;@60A3A
	pop	bp	;@60A3C
	retf	2	;@60A3D
RESERVE_ARRAY_STORAGE_O136:	push	bp	;@60A40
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
	je	@@1	;@60A66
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
	jmp	short @@2	;@60A8A
@@1:	mov	word ptr [bp-8], 1	;@60A8C
	mov	word ptr [bp-0Ah], 0	;@60A91
@@2:	push	di	;@60A96
	call	dword ptr ds:[89ECh]	;@60A97
	mov	es, word ptr ds:[65DEh]	;@60A9B
	mov	si, word ptr es:[di+0Ch]	;@60A9F
	jmp	short @@8	;@60AA3
@@3:	push	si	;@60AA5
	call	dword ptr ds:[89F4h]	;@60AA6
	mov	ax, word ptr [bp-8]	;@60AAA
	mov	dx, word ptr [bp-0Ah]	;@60AAD
	cmp	ax, word ptr [bp-2]	;@60AB0
	jl	@@5	;@60AB3
	jg	@@4	;@60AB5
	cmp	dx, word ptr [bp-4]	;@60AB7
	jbe	@@5	;@60ABA
@@4:	mov	ax, word ptr [bp-2]	;@60ABC
	mov	dx, word ptr [bp-4]	;@60ABF
	mov	word ptr [bp-8], ax	;@60AC2
	mov	word ptr [bp-0Ah], dx	;@60AC5
@@5:	cmp	word ptr [bp-8], 1	;@60AC8
	jne	@@6	;@60ACC
	cmp	word ptr [bp-0Ah], 0	;@60ACE
	jne	@@6	;@60AD2
	mov	ax, 8000h	;@60AD4
	push	ax	;@60AD7
	call	dword ptr ds:[89F8h]	;@60AD8
	mov	ax, 8000h	;@60ADC
	push	ax	;@60ADF
	jmp	short @@7	;@60AE0
@@6:	push	word ptr [bp-0Ah]	;@60AE2
@@7:	call	dword ptr ds:[89F8h]	;@60AE5
	mov	ax, word ptr [bp-8]	;@60AE9
	mov	dx, word ptr [bp-0Ah]	;@60AEC
	sub	word ptr [bp-4], dx	;@60AEF
	sbb	word ptr [bp-2], ax	;@60AF2
	mov	word ptr [bp-8], 1	;@60AF5
	mov	word ptr [bp-0Ah], 0	;@60AFA
	inc	si	;@60AFF
@@8:	mov	ax, word ptr [bp-4]	;@60B00
	or	ax, word ptr [bp-2]	;@60B03
	jne	@@3	;@60B06
	pop	di	;@60B08
	pop	si	;@60B09
	mov	sp, bp	;@60B0A
	pop	bp	;@60B0C
	retf	2	;@60B0D
ADVANCE_IF_SEGMENT_FULL_O136:	push	bp	;@60B10
	mov	bp, sp	;@60B11
	dec	sp	;@60B13
	dec	sp	;@60B14
	call	far ptr PM_0C21C	;@60B15
	cmp	dx, 1	;@60B1A
	jne	@@1	;@60B1D
	or	ax, ax	;@60B1F
	jne	@@1	;@60B21
	xor	ax, ax	;@60B23
	push	ax	;@60B25
	call	dword ptr ds:[89F4h]	;@60B26
	mov	word ptr [bp-2], ax	;@60B2A
	inc	ax	;@60B2D
	push	ax	;@60B2E
	call	dword ptr ds:[89F4h]	;@60B2F
@@1:	mov	sp, bp	;@60B33
	pop	bp	;@60B35
	retf	;@60B36
RESERVE_ARRAY_REMAINDER_O136:	push	bp	;@60B37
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
	call	far ptr PM_003A9	;@60B7A
	mov	word ptr [bp-6], dx	;@60B7F
	mov	word ptr [bp-8], ax	;@60B82
	call	far ptr PM_0C21C	;@60B85
	mov	bx, 1	;@60B8A
	xor	cx, cx	;@60B8D
	sub	cx, ax	;@60B8F
	sbb	bx, dx	;@60B91
	mov	word ptr [bp-2], bx	;@60B93
	mov	word ptr [bp-4], cx	;@60B96
@@1:	mov	ax, word ptr [bp-2]	;@60B99
	mov	dx, word ptr [bp-4]	;@60B9C
	cmp	ax, word ptr [bp-6]	;@60B9F
	jl	@@3	;@60BA2
	jg	@@2	;@60BA4
	cmp	dx, word ptr [bp-8]	;@60BA6
	jbe	@@3	;@60BA9
@@2:	mov	ax, word ptr [bp-6]	;@60BAB
	mov	dx, word ptr [bp-8]	;@60BAE
	mov	word ptr [bp-2], ax	;@60BB1
	mov	word ptr [bp-4], dx	;@60BB4
@@3:	cmp	word ptr [bp-2], 1	;@60BB7
	jne	@@4	;@60BBB
	cmp	word ptr [bp-4], 0	;@60BBD
	jne	@@4	;@60BC1
	mov	ax, 8000h	;@60BC3
	push	ax	;@60BC6
	call	dword ptr ds:[89F8h]	;@60BC7
	mov	ax, 8000h	;@60BCB
	push	ax	;@60BCE
	jmp	short @@5	;@60BCF
@@4:	push	word ptr [bp-4]	;@60BD1
@@5:	call	dword ptr ds:[89F8h]	;@60BD4
	mov	ax, word ptr [bp-2]	;@60BD8
	mov	dx, word ptr [bp-4]	;@60BDB
	sub	word ptr [bp-8], dx	;@60BDE
	sbb	word ptr [bp-6], ax	;@60BE1
	mov	ax, word ptr [bp-8]	;@60BE4
	or	ax, word ptr [bp-6]	;@60BE7
	je	@@6	;@60BEA
	mov	word ptr [bp-2], 1	;@60BEC
	mov	word ptr [bp-4], 0	;@60BF1
	push	cs	;@60BF6
	call	ADVANCE_IF_SEGMENT_FULL_O136	;@60BF7
	jmp	@@1	;@60BFA
@@6:	pop	si	;@60BFC
	mov	sp, bp	;@60BFD
	pop	bp	;@60BFF
	retf	4	;@60C00
TYPE_ALIGNMENT_OR_HUGE_PAD_O136:	push	bp	;@60C03
	mov	bp, sp	;@60C04
	dec	sp	;@60C06
	dec	sp	;@60C07
	push	si	;@60C08
	mov	si, word ptr [bp+6]	;@60C09
	mov	es, word ptr ds:[65B6h]	;@60C0C
	cmp	byte ptr es:[si], 11h	;@60C10
	jne	@@2	;@60C14
	cmp	byte ptr es:[si+9], 0	;@60C16
	je	@@2	;@60C1B
	push	si	;@60C1D
	push	ss	;@60C1E
	lea	ax, [bp-2]	;@60C1F
	push	ax	;@60C22
	push	cs	;@60C23
	call	ARRAY_DATA_LENGTH	;@60C24
	mov	ax, word ptr [bp-2]	;@60C27
	jmp	short @@3	;@60C2A
@@1:	mov	es, word ptr ds:[65B6h]	;@60C2C
	mov	si, word ptr es:[si+7]	;@60C30
@@2:	mov	es, word ptr ds:[65B6h]	;@60C34
	cmp	byte ptr es:[si], 11h	;@60C38
	je	@@1	;@60C3C
	mov	al, byte ptr es:[si]	;@60C3E
	mov	ah, 0	;@60C41
	shl	ax, 1	;@60C43
	shl	ax, 1	;@60C45
	mov	bx, ax	;@60C47
	mov	al, byte ptr [bx+394Ah]	;@60C49
	cbw	;@60C4D
@@3:	pop	si	;@60C4E
	mov	sp, bp	;@60C4F
	pop	bp	;@60C51
	retf	2	;@60C52
GET_TYPE_FLAGS_O136:	push	bp	;@60C55
	mov	bp, sp	;@60C56
	mov	bx, word ptr [bp+6]	;@60C58
	mov	es, word ptr ds:[65B6h]	;@60C5B
	mov	al, byte ptr es:[bx+8]	;@60C5F
	cbw	;@60C63
	pop	bp	;@60C64
	retf	2	;@60C65
IS_BASED_POINTER_O136:	push	bp	;@60C68
	mov	bp, sp	;@60C69
	push	si	;@60C6B
	mov	si, word ptr [bp+6]	;@60C6C
	mov	es, word ptr ds:[65B6h]	;@60C6F
	cmp	byte ptr es:[si], 0Dh	;@60C73
	jne	@@1	;@60C77
	cmp	word ptr es:[si+5], 0	;@60C79
	je	@@1	;@60C7E
	mov	ax, 1	;@60C80
	jmp	short @@2	;@60C83
@@1:	xor	ax, ax	;@60C85
@@2:	pop	si	;@60C87
	pop	bp	;@60C88
	retf	2	;@60C89
GET_TYPE_QUALIFIERS_O136:	push	bp	;@60C8C
	mov	bp, sp	;@60C8D
	mov	bx, word ptr [bp+6]	;@60C8F
	mov	es, word ptr ds:[65B6h]	;@60C92
	mov	al, byte ptr es:[bx+7]	;@60C96
	cbw	;@60C9A
	pop	bp	;@60C9B
	retf	2	;@60C9C
GET_TYPE_FLAGS_ALT_O136:	push	bp	;@60C9F
	mov	bp, sp	;@60CA0
	mov	bx, word ptr [bp+6]	;@60CA2
	mov	es, word ptr ds:[65B6h]	;@60CA5
	mov	al, byte ptr es:[bx+8]	;@60CA9
	cbw	;@60CAD
	pop	bp	;@60CAE
	retf	2	;@60CAF
GET_TYPE_KIND_O136:	push	bp	;@60CB2
	mov	bp, sp	;@60CB3
	push	si	;@60CB5
	mov	si, word ptr [bp+6]	;@60CB6
	mov	es, word ptr ds:[65B6h]	;@60CB9
	mov	al, byte ptr es:[si]	;@60CBD
	pop	si	;@60CC0
	pop	bp	;@60CC1
	retf	2	;@60CC2
COUNT_PARAMETERS_O136:	push	bp	;@60CC5
	mov	bp, sp	;@60CC6
	push	si	;@60CC8
	push	di	;@60CC9
	mov	di, word ptr [bp+6]	;@60CCA
	mov	es, word ptr ds:[65B6h]	;@60CCD
	test	byte ptr es:[di+8], 8	;@60CD1
	je	@@1	;@60CD6
	mov	ax, 7FFFh	;@60CD8
	jmp	short @@6	;@60CDB
@@1:	xor	dx, dx	;@60CDD
	mov	es, word ptr ds:[65B6h]	;@60CDF
	mov	si, word ptr es:[di+5]	;@60CE3
	jmp	short @@3	;@60CE7
@@2:	mov	es, word ptr ds:[83B2h]	;@60CE9
	mov	si, word ptr es:[si+6]	;@60CED
	inc	dx	;@60CF1
@@3:	or	si, si	;@60CF2
	jne	@@2	;@60CF4
	mov	es, word ptr ds:[65B6h]	;@60CF6
	mov	di, word ptr es:[di+3]	;@60CFA
	cmp	byte ptr es:[di], 13h	;@60CFE
	jne	@@5	;@60D02
	cmp	word ptr es:[di+3], 4	;@60D04
	ja	@@4	;@60D09
	cmp	word ptr es:[di+3], 3	;@60D0B
	jne	@@5	;@60D10
@@4:	inc	dx	;@60D12
@@5:	mov	ax, dx	;@60D13
@@6:	pop	di	;@60D15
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
EMIT_OBJ_SYMBOLS_O137:	push	bp	;@60D60
	mov	bp, sp	;@60D61
	sub	sp, 12h	;@60D63
	push	si	;@60D66
	push	di	;@60D67
	mov	bx, word ptr ds:[8810h]	;@60D68
	mov	es, word ptr ds:[7A46h]	;@60D6C
	mov	ax, word ptr es:[bx+6]	;@60D70
	mov	word ptr [bp-8], ax	;@60D74
	call	far ptr PM_NEW_RECORD_TYPE	;@60D77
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
	call	far ptr PM_PARSE_DECLARATOR	;@60DD5
	call	far ptr PM_NEW_RECORD_TYPE	;@60DDA
@@6:	mov	ax, word ptr [bp-10h]	;@60DDF
	mov	word ptr [bp-0Eh], ax	;@60DE2
	push	si	;@60DE5
	nop	;@60DE6
	push	cs	;@60DE7
	call	WRITE_LINKER_NAME_O137	;@60DE8
	mov	al, 0	;@60DEB
	push	ax	;@60DED
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@60DEE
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
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@60E16
	mov	word ptr [bp-4], 0	;@60E1B
	mov	word ptr [bp-6], 1	;@60E20
	jmp	short @@10	;@60E25
@@9:	mov	es, word ptr ds:[65B6h]	;@60E27
	mov	cx, word ptr es:[di+5]	;@60E2B
	mov	bx, word ptr es:[di+3]	;@60E2F
	mov	dx, word ptr [bp-4]	;@60E33
	mov	ax, word ptr [bp-6]	;@60E36
	call	far ptr PM_003A9	;@60E39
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
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@60E7B
	push	word ptr [bp-6]	;@60E80
	call	far ptr PM_0C226_480	;@60E83
	jmp	short @@17	;@60E88
@@14:	mov	al, 88h	;@60E8A
	push	ax	;@60E8C
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@60E8D
	push	word ptr [bp-6]	;@60E92
	call	far ptr PM_0C226_480	;@60E95
	push	word ptr [bp-4]	;@60E9A
	call	far ptr PM_0C226_480	;@60E9D
	jmp	short @@17	;@60EA2
@@15:	mov	al, 62h	;@60EA4
@@16:	push	ax	;@60EA6
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@60EA7
@@17:	push	di	;@60EAC
	call	dword ptr ds:[8380h]	;@60EAD
	mov	word ptr [bp-0Ch], ax	;@60EB1
	cmp	word ptr [bp-0Ch], 7Fh	;@60EB4
	ja	@@18	;@60EB8
	mov	al, byte ptr [bp-0Ch]	;@60EBA
	push	ax	;@60EBD
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@60EBE
	jmp	short @@19	;@60EC3
@@18:	mov	al, 81h	;@60EC5
	push	ax	;@60EC7
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@60EC8
	push	word ptr [bp-0Ch]	;@60ECD
	call	far ptr PM_0C226_480	;@60ED0
@@19:	cmp	byte ptr ds:[1720h], 0	;@60ED5
	je	@@20	;@60EDA
	mov	al, byte ptr [bp-10h]	;@60EDC
	push	ax	;@60EDF
	call	far ptr PM_PARSE_DECLARATOR	;@60EE0
	mov	es, word ptr ds:[65DEh]	;@60EE5
	push	word ptr es:[si+8]	;@60EE9
	call	EMIT_TYPE_DEBUG_INFO	;@60EED
	call	far ptr PM_NEW_RECORD_TYPE	;@60EF0
	mov	ax, 0E000h	;@60EF5
	push	ax	;@60EF8
	call	far ptr PM_0C226_480	;@60EF9
	mov	es, word ptr ds:[65DEh]	;@60EFE
	mov	bx, word ptr es:[si+8]	;@60F02
	mov	es, word ptr ds:[65B6h]	;@60F06
	push	word ptr es:[bx+1]	;@60F0A
	call	far ptr PM_0C20D	;@60F0E
	mov	al, 88h	;@60F13
	jmp	short @@21	;@60F15
@@20:	test	word ptr [bp-0Ah], 7Fh	;@60F17
	jne	@@22	;@60F1C
	mov	al, byte ptr [bp-10h]	;@60F1E
@@21:	push	ax	;@60F21
	call	far ptr PM_PARSE_DECLARATOR	;@60F22
	call	far ptr PM_NEW_RECORD_TYPE	;@60F27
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
	call	far ptr PM_PARSE_DECLARATOR	;@60F4D
	call	far ptr PM_NEW_RECORD_TYPE	;@60F52
@@25:	push	ds	;@60F57
	mov	ax, 389Ch	;@60F58
	push	ax	;@60F5B
	call	far ptr PM_PARSE_POINTER_DECLARATOR_480	;@60F5C
	mov	al, 0	;@60F61
	push	ax	;@60F63
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@60F64
	mov	al, 8Ch	;@60F69
	jmp	short @@27	;@60F6B
@@26:	cmp	word ptr [bp-0Eh], 0	;@60F6D
	je	@@28	;@60F71
	mov	al, byte ptr [bp-0Eh]	;@60F73
@@27:	push	ax	;@60F76
	call	far ptr PM_PARSE_DECLARATOR	;@60F77
@@28:	mov	si, word ptr [bp-8]	;@60F7C
	jmp	@@49	;@60F7F
@@29:	mov	es, word ptr ds:[65DEh]	;@60F82
	cmp	byte ptr es:[si+5], 1	;@60F86
	je	@@30	;@60F8B
	jmp	@@41	;@60F8D
@@30:	call	far ptr PM_NEW_RECORD_TYPE	;@60F90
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
	call	far ptr PM_0C221	;@60FBA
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
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@60FE6
	mov	al, byte ptr [bp-0Ch]	;@60FEB
	push	ax	;@60FEE
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@60FEF
	push	si	;@60FF4
	nop	;@60FF5
	push	cs	;@60FF6
	call	WRITE_LINKER_NAME_O137	;@60FF7
	mov	es, word ptr ds:[65DEh]	;@60FFA
	push	word ptr es:[si+0Eh]	;@60FFE
	call	far ptr PM_0C226_480	;@61002
	mov	al, 0	;@61007
	push	ax	;@61009
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@6100A
	mov	al, 90h	;@6100F
	push	ax	;@61011
	call	far ptr PM_PARSE_DECLARATOR	;@61012
	cmp	byte ptr ds:[1720h], 0	;@61017
	je	@@38	;@6101C
	mov	es, word ptr ds:[65DEh]	;@6101E
	mov	ax, word ptr es:[si+8]	;@61022
	mov	word ptr [bp-12h], ax	;@61026
	push	word ptr [bp-12h]	;@61029
	call	EMIT_TYPE_DEBUG_INFO	;@6102C
	call	far ptr PM_NEW_RECORD_TYPE	;@6102F
	mov	ax, 0E100h	;@61034
	push	ax	;@61037
	call	far ptr PM_0C226_480	;@61038
	mov	bx, word ptr [bp-12h]	;@6103D
	mov	es, word ptr ds:[65B6h]	;@61040
	push	word ptr es:[bx+1]	;@61044
	call	far ptr PM_0C20D	;@61048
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
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@6107C
	mov	al, 88h	;@61081
	push	ax	;@61083
	call	far ptr PM_PARSE_DECLARATOR	;@61084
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
@@40:	call	far ptr PM_NEW_RECORD_TYPE	;@610B4
	mov	ax, 0A000h	;@610B9
	push	ax	;@610BC
	call	far ptr PM_0C226_480	;@610BD
	mov	ax, 2	;@610C2
	push	ax	;@610C5
	call	far ptr PM_0C226_480	;@610C6
	push	si	;@610CB
	nop	;@610CC
	push	cs	;@610CD
	call	WRITE_LINKER_NAME_O137	;@610CE
	mov	al, 0	;@610D1
	push	ax	;@610D3
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@610D4
	mov	al, 88h	;@610D9
	push	ax	;@610DB
	call	far ptr PM_PARSE_DECLARATOR	;@610DC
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
	call	far ptr PM_NEW_RECORD_TYPE	;@61147
	mov	es, word ptr ds:[65DEh]	;@6114C
	mov	ax, word ptr es:[si+0Ch]	;@61150
	mov	word ptr [bp-0Ch], ax	;@61154
	push	word ptr [bp-0Ch]	;@61157
	call	far ptr PM_0C221	;@6115A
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
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61186
	mov	al, byte ptr [bp-0Ch]	;@6118B
	push	ax	;@6118E
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@6118F
	push	si	;@61194
	nop	;@61195
	push	cs	;@61196
	call	WRITE_LINKER_NAME_O137	;@61197
	mov	es, word ptr ds:[65DEh]	;@6119A
	push	word ptr es:[si+0Eh]	;@6119E
	call	far ptr PM_0C226_480	;@611A2
	mov	al, 0	;@611A7
	push	ax	;@611A9
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@611AA
	mov	al, 0B6h	;@611AF
	push	ax	;@611B1
	call	far ptr PM_PARSE_DECLARATOR	;@611B2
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
	call	far ptr PM_NEW_RECORD_TYPE	;@611F1
	mov	ax, 0E600h	;@611F6
	push	ax	;@611F9
	call	far ptr PM_0C226_480	;@611FA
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
	call	far ptr PM_PARSE_DECLARATOR	;@6121E
	call	far ptr PM_NEW_RECORD_TYPE	;@61223
	mov	ax, 0E600h	;@61228
	push	ax	;@6122B
	call	far ptr PM_0C226_480	;@6122C
	mov	word ptr [bp-0Ah], 1	;@61231
@@56:	push	si	;@61236
	call	EMIT_DEBUG_SYMBOL_ENTRY	;@61237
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
	call	far ptr PM_PARSE_DECLARATOR	;@61271
	call	far ptr PM_NEW_RECORD_TYPE	;@61276
	mov	ax, 0E600h	;@6127B
	push	ax	;@6127E
	call	far ptr PM_0C226_480	;@6127F
	mov	word ptr [bp-0Ah], 1	;@61284
@@60:	inc	word ptr [bp-0Ah]	;@61289
	mov	es, word ptr ds:[65DEh]	;@6128C
	push	word ptr es:[si+2]	;@61290
	call	WRITE_DEBUG_NAME	;@61294
	mov	es, word ptr ds:[65DEh]	;@61297
	mov	bx, word ptr es:[si+8]	;@6129B
	mov	es, word ptr ds:[65B6h]	;@6129F
	push	word ptr es:[bx+1]	;@612A3
	call	far ptr PM_0C20D	;@612A7
	mov	al, 6	;@612AC
	push	ax	;@612AE
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@612AF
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
	call	far ptr PM_PARSE_DECLARATOR	;@612FB
	call	far ptr PM_NEW_RECORD_TYPE	;@61300
	mov	ax, 0E600h	;@61305
	push	ax	;@61308
	call	far ptr PM_0C226_480	;@61309
	mov	word ptr [bp-0Ah], 1	;@6130E
@@64:	mov	es, word ptr ds:[65DEh]	;@61313
	push	word ptr es:[si+2]	;@61317
	call	WRITE_DEBUG_NAME	;@6131B
	mov	es, word ptr ds:[65DEh]	;@6131E
	mov	bx, word ptr es:[si+8]	;@61322
	mov	es, word ptr ds:[65B6h]	;@61326
	push	word ptr es:[bx+1]	;@6132A
	call	far ptr PM_0C20D	;@6132E
	mov	al, 7	;@61333
	push	ax	;@61335
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61336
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
	call	far ptr PM_PARSE_DECLARATOR	;@61355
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
	jmp	@@18	;@61378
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
	call	EMIT_ENUM_DEBUG_INFO	;@613AC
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
	jmp	@@18	;@61409
@@4:	mov	es, word ptr ds:[65B6h]	;@6140C
	cmp	byte ptr es:[si+9], 1	;@61410
	jne	@@5	;@61415
	mov	ax, 1Eh	;@61417
	jmp	short @@6	;@6141A
@@5:	mov	ax, 1Fh	;@6141C
@@6:	mov	word ptr [bp-2], ax	;@6141F
	push	si	;@61422
	push	word ptr [bp-2]	;@61423
	call	EMIT_STRUCT_DEBUG_INFO	;@61426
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
	jmp	@@18	;@61497
@@9:	call	far ptr PM_NEW_RECORD_TYPE	;@6149A
	mov	ax, 0E300h	;@6149F
	push	ax	;@614A2
	call	far ptr PM_0C226_480	;@614A3
	mov	es, word ptr ds:[65B6h]	;@614A8
	push	word ptr es:[si+1]	;@614AC
	call	far ptr PM_0C20D	;@614B0
	push	word ptr [bp-6]	;@614B5
	push	word ptr [bp-8]	;@614B8
	call	far ptr PM_PARSE_POINTER_DECLARATOR_480	;@614BB
	push	si	;@614C0
	call	dword ptr ds:[8380h]	;@614C1
	push	ax	;@614C5
	call	far ptr PM_0C226_480	;@614C6
	mov	es, word ptr ds:[65B6h]	;@614CB
	mov	al, byte ptr es:[si]	;@614CF
	mov	ah, 0	;@614D2
	sub	ax, 0Dh	;@614D4
	mov	bx, ax	;@614D7
	cmp	bx, 8	;@614D9
	jbe	@@10	;@614DC
	jmp	@@17	;@614DE
@@10:	shl	bx, 1	;@614E1
	jmp	word ptr cs:[bx+8F3h]	;@614E3
	mov	al, 22h	;@614E8
	push	ax	;@614EA
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@614EB
	mov	al, 0	;@614F0
	push	ax	;@614F2
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@614F3
	mov	ax, 8000h	;@614F8
	push	ax	;@614FB
	call	far ptr PM_0C226_480	;@614FC
	mov	ax, 7FFFh	;@61501
	push	ax	;@61504
	call	far ptr PM_0C226_480	;@61505
	inc	word ptr ds:[88E8h]	;@6150A
	jmp	@@17	;@6150E
	mov	al, byte ptr [bp-2]	;@61511
	jmp	@@16	;@61514
	mov	al, 1Ah	;@61517
	push	ax	;@61519
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@6151A
	mov	es, word ptr ds:[65B6h]	;@6151F
	mov	bx, word ptr es:[si+7]	;@61523
	push	word ptr es:[bx+1]	;@61527
	call	far ptr PM_0C20D	;@6152B
	jmp	@@17	;@61530
	mov	es, word ptr ds:[65B6h]	;@61533
	cmp	word ptr es:[si+5], 0	;@61537
	je	@@11	;@6153C
	mov	al, 30h	;@6153E
	jmp	short @@12	;@61540
@@11:	mov	al, 15h	;@61542
@@12:	push	ax	;@61544
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61545
	mov	es, word ptr ds:[65B6h]	;@6154A
	mov	bx, word ptr es:[si+3]	;@6154E
	push	word ptr es:[bx+1]	;@61552
	call	far ptr PM_0C20D	;@61556
	mov	es, word ptr ds:[65B6h]	;@6155B
	cmp	word ptr es:[si+5], 0	;@6155F
	je	@@13	;@61564
	push	ds	;@61566
	mov	ax, 616Ch	;@61567
	push	ax	;@6156A
	push	word ptr ds:[7AB8h]	;@6156B
	push	word ptr es:[si+5]	;@6156F
	call	far ptr PM_0AAA4	;@61573
	push	ds	;@61578
	mov	ax, 616Ch	;@61579
	push	ax	;@6157C
	call	far ptr PM_PARSE_POINTER_DECLARATOR_480	;@6157D
	jmp	@@17	;@61582
@@13:	mov	es, word ptr ds:[65B6h]	;@61585
	mov	al, byte ptr es:[si+8]	;@61589
	push	ax	;@6158D
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@6158E
	jmp	@@17	;@61593
	mov	al, 17h	;@61596
	push	ax	;@61598
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61599
	mov	es, word ptr ds:[65B6h]	;@6159E
	mov	bx, word ptr es:[si+3]	;@615A2
	push	word ptr es:[bx+1]	;@615A6
	call	far ptr PM_0C20D	;@615AA
	mov	al, 0	;@615AF
	jmp	@@16	;@615B1
	mov	al, 16h	;@615B4
	push	ax	;@615B6
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@615B7
	mov	es, word ptr ds:[65B6h]	;@615BC
	mov	bx, word ptr es:[si+3]	;@615C0
	push	word ptr es:[bx+1]	;@615C4
	call	far ptr PM_0C20D	;@615C8
	mov	al, 0	;@615CD
	jmp	short @@16	;@615CF
	mov	al, 16h	;@615D1
	push	ax	;@615D3
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@615D4
	mov	es, word ptr ds:[65B6h]	;@615D9
	mov	bx, word ptr es:[si+3]	;@615DD
	push	word ptr es:[bx+1]	;@615E1
	call	far ptr PM_0C20D	;@615E5
	mov	al, 1	;@615EA
	jmp	short @@16	;@615EC
	mov	es, word ptr ds:[65B6h]	;@615EE
	mov	al, byte ptr es:[si+7]	;@615F2
	cbw	;@615F6
	dec	ax	;@615F7
	and	ax, 3	;@615F8
	mov	word ptr [bp-4], ax	;@615FB
	test	byte ptr es:[si+8], 1	;@615FE
	je	@@14	;@61603
	db	81h, 4Eh, 0FCh, 4, 0	; or word ptr [bp-4], 4	;@61605
@@14:	db	0B0h, 23h	; mov al, 23h	;@6160A
	push	ax	;@6160C
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@6160D
	mov	es, word ptr ds:[65B6h]	;@61612
	mov	bx, word ptr es:[si+3]	;@61616
	push	word ptr es:[bx+1]	;@6161A
	call	far ptr PM_0C20D	;@6161E
	mov	al, byte ptr [bp-4]	;@61623
	push	ax	;@61626
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61627
	mov	es, word ptr ds:[65B6h]	;@6162C
	test	byte ptr es:[si+8], 4	;@61630
	je	@@15	;@61635
	mov	al, 1	;@61637
	jmp	short @@16	;@61639
@@15:	mov	al, 0	;@6163B
@@16:	push	ax	;@6163D
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@6163E
@@17:	mov	al, 88h	;@61643
	push	ax	;@61645
	call	far ptr PM_PARSE_DECLARATOR	;@61646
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
	call	far ptr PM_NEW_RECORD_TYPE	;@6167C
	mov	ax, 0E400h	;@61681
	push	ax	;@61684
	call	far ptr PM_0C226_480	;@61685
	mov	bx, word ptr [bp+4]	;@6168A
	mov	es, word ptr ds:[65B6h]	;@6168D
	mov	si, word ptr es:[bx+5]	;@61691
	jmp	short @@5	;@61695
@@1:	call	far ptr PM_ADD_CV_QUALIFIERS	;@61697
	cmp	ax, 0D2h	;@6169C
	jle	@@2	;@6169F
	mov	al, 88h	;@616A1
	push	ax	;@616A3
	call	far ptr PM_PARSE_DECLARATOR	;@616A4
	call	far ptr PM_NEW_RECORD_TYPE	;@616A9
	mov	ax, 0E400h	;@616AE
	push	ax	;@616B1
	call	far ptr PM_0C226_480	;@616B2
@@2:	mov	es, word ptr ds:[7AC0h]	;@616B7
	cmp	word ptr es:[si], 0	;@616BB
	je	@@3	;@616BF
	mov	al, 0	;@616C1
	jmp	short @@4	;@616C3
@@3:	mov	al, 80h	;@616C5
@@4:	push	ax	;@616C7
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@616C8
	mov	es, word ptr ds:[7AC0h]	;@616CD
	push	word ptr es:[si+2]	;@616D1
	call	WRITE_DEBUG_NAME	;@616D5
	mov	es, word ptr ds:[7AC0h]	;@616D8
	push	word ptr es:[si+4]	;@616DC
	call	far ptr PM_0C226_480	;@616E0
	mov	es, word ptr ds:[7AC0h]	;@616E5
	mov	si, word ptr es:[si]	;@616E9
@@5:	or	si, si	;@616EC
	jne	@@1	;@616EE
	mov	al, 88h	;@616F0
	push	ax	;@616F2
	call	far ptr PM_PARSE_DECLARATOR	;@616F3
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
	call	far ptr PM_NEW_RECORD_TYPE	;@61731
	mov	ax, 0E200h	;@61736
	push	ax	;@61739
	call	far ptr PM_0C226_480	;@6173A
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
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61773
	mov	al, 0	;@61778
	push	ax	;@6177A
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@6177B
	mov	al, 0	;@61780
	push	ax	;@61782
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61783
	mov	es, word ptr ds:[7AC0h]	;@61788
	mov	di, word ptr es:[si+4]	;@6178C
	mov	word ptr [bp-4], 0	;@61790
@@4:	call	far ptr PM_ADD_CV_QUALIFIERS	;@61795
	cmp	ax, 0D6h	;@6179A
	jle	@@5	;@6179D
	mov	al, 88h	;@6179F
	push	ax	;@617A1
	call	far ptr PM_PARSE_DECLARATOR	;@617A2
	call	far ptr PM_NEW_RECORD_TYPE	;@617A7
	mov	ax, 0E200h	;@617AC
	push	ax	;@617AF
	call	far ptr PM_0C226_480	;@617B0
@@5:	mov	es, word ptr ds:[7AC0h]	;@617B5
	cmp	byte ptr es:[si+7], 0	;@617B9
	jne	@@8	;@617BE
	cmp	word ptr es:[si], 0	;@617C0
	je	@@6	;@617C4
	mov	al, 0	;@617C6
	jmp	short @@7	;@617C8
@@6:	mov	al, 80h	;@617CA
@@7:	push	ax	;@617CC
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@617CD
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
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61805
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
	call	far ptr PM_0C20D	;@6184C
	mov	es, word ptr ds:[7AC0h]	;@61851
	mov	si, word ptr es:[si]	;@61855
@@14:	or	si, si	;@61858
	je	@@15	;@6185A
	jmp	@@3	;@6185C
@@15:	mov	al, 88h	;@6185F
	push	ax	;@61861
	call	far ptr PM_PARSE_DECLARATOR	;@61862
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
	call	far ptr PM_0C20D	;@618DA
	mov	al, byte ptr [bp-1]	;@618DF
	push	ax	;@618E2
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@618E3
	mov	es, word ptr ds:[65DEh]	;@618E8
	push	word ptr es:[si+0Ch]	;@618EC
	call	far ptr PM_0C221	;@618F0
	mov	di, ax	;@618F5
	mov	es, word ptr ds:[8AB0h]	;@618F7
	cmp	word ptr es:[di+2], 0	;@618FB
	je	@@5	;@61900
	mov	bx, word ptr es:[di+2]	;@61902
	mov	ax, word ptr es:[bx+2]	;@61906
	jmp	short @@6	;@6190A
@@5:	xor	ax, ax	;@6190C
@@6:	push	ax	;@6190E
	call	far ptr PM_0C20D	;@6190F
	mov	es, word ptr ds:[8AB0h]	;@61914
	push	word ptr es:[di+4]	;@61918
	call	far ptr PM_0C20D	;@6191C
	mov	es, word ptr ds:[65DEh]	;@61921
	push	word ptr es:[si+0Eh]	;@61925
	call	far ptr PM_0C226_480	;@61929
@@7:	pop	di	;@6192E
	pop	si	;@6192F
	mov	sp, bp	;@61930
	pop	bp	;@61932
	dec	bp	;@61933
	ret	2	;@61934
WRITE_LINKER_NAME_O137:	push	bp	;@61937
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
	call	far ptr PM_0AAA4	;@61968
	mov	word ptr [bp-2], dx	;@6196D
	mov	word ptr [bp-4], ax	;@61970
	mov	es, word ptr ds:[65DEh]	;@61973
	test	word ptr es:[si+6], 400h	;@61977
	je	@@3	;@6197D
	push	word ptr [bp-2]	;@6197F
	push	word ptr [bp-4]	;@61982
	call	far ptr PM_0A764	;@61985
	jmp	short @@2	;@6198A
@@1:	les	bx, dword ptr [bp-4]	;@6198C
	inc	word ptr [bp-4]	;@6198F
	mov	al, byte ptr es:[bx]	;@61992
	cbw	;@61995
	push	ax	;@61996
	call	far ptr PM_0A793	;@61997
@@2:	push	ax	;@6199C
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@6199D
	les	bx, dword ptr [bp-4]	;@619A2
	cmp	byte ptr es:[bx], 0	;@619A5
	jne	@@1	;@619A9
	jmp	@@10	;@619AB
@@3:	mov	es, word ptr ds:[65DEh]	;@619AE
	test	word ptr es:[si+6], 2000h	;@619B2
	je	@@6	;@619B8
	push	word ptr [bp-2]	;@619BA
	push	word ptr [bp-4]	;@619BD
	call	far ptr PM_0A764	;@619C0
	inc	al	;@619C5
	push	ax	;@619C7
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@619C8
	mov	al, 40h	;@619CD
	jmp	short @@5	;@619CF
@@4:	les	bx, dword ptr [bp-4]	;@619D1
	inc	word ptr [bp-4]	;@619D4
	mov	al, byte ptr es:[bx]	;@619D7
@@5:	push	ax	;@619DA
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@619DB
	les	bx, dword ptr [bp-4]	;@619E0
	cmp	byte ptr es:[bx], 0	;@619E3
	jne	@@4	;@619E7
	jmp	short @@10	;@619E9
@@6:	cmp	byte ptr ds:[1736h], 0	;@619EB
	je	@@7	;@619F0
	push	word ptr [bp-2]	;@619F2
	push	word ptr [bp-4]	;@619F5
	call	far ptr PM_0A764	;@619F8
	inc	al	;@619FD
	push	ax	;@619FF
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61A00
	mov	al, 5Fh	;@61A05
	jmp	short @@9	;@61A07
@@7:	push	word ptr [bp-2]	;@61A09
	push	word ptr [bp-4]	;@61A0C
	call	far ptr PM_0A764	;@61A0F
	jmp	short @@9	;@61A14
@@8:	les	bx, dword ptr [bp-4]	;@61A16
	inc	word ptr [bp-4]	;@61A19
	mov	al, byte ptr es:[bx]	;@61A1C
@@9:	push	ax	;@61A1F
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61A20
	les	bx, dword ptr [bp-4]	;@61A25
	cmp	byte ptr es:[bx], 0	;@61A28
	jne	@@8	;@61A2C
@@10:	pop	si	;@61A2E
	mov	sp, bp	;@61A2F
	pop	bp	;@61A31
	retf	2	;@61A32
BCC_DEBUG_VALUE_MARK_O137:	push	bp	;@61A35
	mov	bp, sp	;@61A36
	call	far ptr PM_NEW_RECORD_TYPE	;@61A38
	mov	ax, 0E500h	;@61A3D
	push	ax	;@61A40
	call	far ptr PM_0C226_480	;@61A41
	mov	al, byte ptr ds:[8880h]	;@61A46
	push	ax	;@61A49
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61A4A
	push	word ptr [bp+6]	;@61A4F
	call	far ptr PM_0C226_480	;@61A52
	mov	al, 88h	;@61A57
	push	ax	;@61A59
	call	far ptr PM_PARSE_DECLARATOR	;@61A5A
	pop	bp	;@61A5F
	retf	2	;@61A60
EMIT_SCOPE_DEBUG_INFO_O137:	push	bp	;@61A63
	mov	bp, sp	;@61A64
	dec	sp	;@61A66
	dec	sp	;@61A67
	push	si	;@61A68
	push	di	;@61A69
	cmp	word ptr [bp+6], -2	;@61A6A
	jne	@@2	;@61A6E
	mov	al, byte ptr ds:[1734h]	;@61A70
	cbw	;@61A73
	or	ax, ax	;@61A74
	je	@@1	;@61A76
	jmp	@@25	;@61A78
@@1:	call	EMIT_DEBUG_SYMBOLS_END	;@61A7B
	jmp	@@25	;@61A7E
@@2:	mov	bx, word ptr [bp+6]	;@61A81
	mov	es, word ptr ds:[7A46h]	;@61A84
	mov	si, word ptr es:[bx+6]	;@61A88
	jmp	short @@6	;@61A8C
@@3:	mov	es, word ptr ds:[65DEh]	;@61A8E
	cmp	byte ptr es:[si+5], 5	;@61A92
	jne	@@4	;@61A97
	test	word ptr es:[si+6], 1000h	;@61A99
	jne	@@4	;@61A9F
	test	word ptr es:[si+6], 0C0h	;@61AA1
	je	@@5	;@61AA7
@@4:	mov	es, word ptr ds:[65DEh]	;@61AA9
	cmp	byte ptr es:[si+5], 2	;@61AAD
	je	@@5	;@61AB2
	cmp	byte ptr es:[si+5], 3	;@61AB4
	je	@@5	;@61AB9
	cmp	byte ptr es:[si+5], 9	;@61ABB
	je	@@5	;@61AC0
	cmp	word ptr es:[si+2], 0	;@61AC2
	je	@@5	;@61AC7
	mov	es, word ptr ds:[65DEh]	;@61AC9
	cmp	word ptr es:[si+8], 0	;@61ACD
	je	@@5	;@61AD2
	push	word ptr es:[si+8]	;@61AD4
	call	EMIT_TYPE_DEBUG_INFO	;@61AD8
@@5:	mov	es, word ptr ds:[65DEh]	;@61ADB
	mov	si, word ptr es:[si]	;@61ADF
@@6:	or	si, si	;@61AE2
	jne	@@3	;@61AE4
	call	far ptr PM_NEW_RECORD_TYPE	;@61AE6
	mov	ax, 0E600h	;@61AEB
	push	ax	;@61AEE
	call	far ptr PM_0C226_480	;@61AEF
	mov	bx, word ptr [bp+6]	;@61AF4
	mov	es, word ptr ds:[7A46h]	;@61AF7
	mov	si, word ptr es:[bx+6]	;@61AFB
	mov	word ptr [bp-2], 1	;@61AFF
	jmp	@@22	;@61B04
@@7:	mov	es, word ptr ds:[65DEh]	;@61B07
	cmp	byte ptr es:[si+5], 5	;@61B0B
	jne	@@8	;@61B10
	test	word ptr es:[si+6], 1000h	;@61B12
	jne	@@8	;@61B18
	test	word ptr es:[si+6], 0C0h	;@61B1A
	jne	@@8	;@61B20
	jmp	@@21	;@61B22
@@8:	mov	es, word ptr ds:[65DEh]	;@61B25
	cmp	word ptr es:[si+8], 0	;@61B29
	jne	@@9	;@61B2E
	jmp	@@21	;@61B30
@@9:	cmp	word ptr es:[si+2], 0	;@61B33
	jne	@@10	;@61B38
	jmp	@@21	;@61B3A
@@10:	mov	es, word ptr ds:[65DEh]	;@61B3D
	cmp	byte ptr es:[si+5], 2	;@61B41
	jne	@@11	;@61B46
	jmp	@@21	;@61B48
@@11:	cmp	byte ptr es:[si+5], 3	;@61B4B
	jne	@@12	;@61B50
	jmp	@@21	;@61B52
@@12:	cmp	byte ptr es:[si+5], 9	;@61B55
	jne	@@13	;@61B5A
	jmp	@@21	;@61B5C
@@13:	test	word ptr [bp-2], 3Fh	;@61B5F
	jne	@@14	;@61B64
	mov	al, 88h	;@61B66
	push	ax	;@61B68
	call	far ptr PM_PARSE_DECLARATOR	;@61B69
	call	far ptr PM_NEW_RECORD_TYPE	;@61B6E
	mov	ax, 0E600h	;@61B73
	push	ax	;@61B76
	call	far ptr PM_0C226_480	;@61B77
	mov	word ptr [bp-2], 1	;@61B7C
@@14:	inc	word ptr [bp-2]	;@61B81
	mov	es, word ptr ds:[65DEh]	;@61B84
	push	word ptr es:[si+2]	;@61B88
	call	WRITE_DEBUG_NAME	;@61B8C
	mov	es, word ptr ds:[65DEh]	;@61B8F
	mov	bx, word ptr es:[si+8]	;@61B93
	mov	es, word ptr ds:[65B6h]	;@61B97
	push	word ptr es:[bx+1]	;@61B9B
	call	far ptr PM_0C20D	;@61B9F
	mov	es, word ptr ds:[65DEh]	;@61BA4
	mov	al, byte ptr es:[si+5]	;@61BA8
	mov	ah, 0	;@61BAC
	sub	ax, 4	;@61BAE
	mov	bx, ax	;@61BB1
	cmp	bx, 7	;@61BB3
	jbe	@@15	;@61BB6
	jmp	@@21	;@61BB8
@@15:	shl	bx, 1	;@61BBB
	jmp	word ptr cs:[bx+0F64h]	;@61BBD
	mov	al, 0	;@61BC2
	push	ax	;@61BC4
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61BC5
	mov	es, word ptr ds:[65DEh]	;@61BCA
	push	word ptr es:[si+0Ch]	;@61BCE
	call	far ptr PM_0C221	;@61BD2
	mov	di, ax	;@61BD7
	mov	es, word ptr ds:[8AB0h]	;@61BD9
	cmp	word ptr es:[di+2], 0	;@61BDD
	je	@@16	;@61BE2
	mov	bx, word ptr es:[di+2]	;@61BE4
	mov	ax, word ptr es:[bx+2]	;@61BE8
	jmp	short @@17	;@61BEC
@@16:	xor	ax, ax	;@61BEE
@@17:	push	ax	;@61BF0
	call	far ptr PM_0C20D	;@61BF1
	mov	es, word ptr ds:[8AB0h]	;@61BF6
	push	word ptr es:[di+4]	;@61BFA
	call	far ptr PM_0C20D	;@61BFE
	mov	es, word ptr ds:[65DEh]	;@61C03
	push	word ptr es:[si+0Eh]	;@61C07
	call	far ptr PM_0C226_480	;@61C0B
	jmp	@@21	;@61C10
	mov	es, word ptr ds:[65DEh]	;@61C13
	test	word ptr es:[si+6], 1000h	;@61C17
	je	@@18	;@61C1D
	mov	al, 4	;@61C1F
	push	ax	;@61C21
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61C22
	mov	es, word ptr ds:[65DEh]	;@61C27
	mov	al, byte ptr es:[si+0Ch]	;@61C2B
	push	ax	;@61C2F
	call	far ptr PM_0B764	;@61C30
	jmp	short @@20	;@61C35
@@18:	mov	al, 2	;@61C37
	push	ax	;@61C39
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61C3A
	mov	es, word ptr ds:[65DEh]	;@61C3F
	push	word ptr es:[si+0Eh]	;@61C43
	call	far ptr PM_0C226_480	;@61C47
	jmp	short @@21	;@61C4C
	mov	es, word ptr ds:[65DEh]	;@61C4E
	test	word ptr es:[si+6], 1000h	;@61C52
	je	@@19	;@61C58
	mov	al, 0Ch	;@61C5A
	push	ax	;@61C5C
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61C5D
	mov	es, word ptr ds:[65DEh]	;@61C62
	mov	al, byte ptr es:[si+0Ch]	;@61C66
	push	ax	;@61C6A
	call	far ptr PM_0B764	;@61C6B
	jmp	short @@20	;@61C70
@@19:	mov	al, 0Ah	;@61C72
	push	ax	;@61C74
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61C75
	mov	es, word ptr ds:[65DEh]	;@61C7A
	push	word ptr es:[si+0Eh]	;@61C7E
	call	far ptr PM_0C226_480	;@61C82
	jmp	short @@21	;@61C87
	mov	al, 6	;@61C89
	jmp	short @@20	;@61C8B
	mov	al, 7	;@61C8D
@@20:	push	ax	;@61C8F
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61C90
@@21:	mov	es, word ptr ds:[65DEh]	;@61C95
	mov	si, word ptr es:[si]	;@61C99
@@22:	or	si, si	;@61C9C
	je	@@23	;@61C9E
	jmp	@@7	;@61CA0
@@23:	cmp	word ptr [bp-2], 1	;@61CA3
	jle	@@24	;@61CA7
	mov	al, 88h	;@61CA9
	push	ax	;@61CAB
	call	far ptr PM_PARSE_DECLARATOR	;@61CAC
@@24:	mov	al, byte ptr ds:[1734h]	;@61CB1
	cbw	;@61CB4
	or	ax, ax	;@61CB5
	jne	@@25	;@61CB7
	call	EMIT_DEBUG_SYMBOLS_END	;@61CB9
@@25:	pop	di	;@61CBC
	pop	si	;@61CBD
	mov	sp, bp	;@61CBE
	pop	bp	;@61CC0
	retf	2	;@61CC1
	db	62h, 0Eh, 0B3h, 0Eh, 0EEh, 0Eh, 35h, 0Fh, 29h, 0Fh, 35h, 0Fh, 35h	;@61CC4
	db	0Fh, 2Dh, 0Fh
EMIT_LOCALS_DEBUG_INFO_O137:	push	bp	;@61CD4
	mov	bp, sp	;@61CD5
	push	si	;@61CD7
	push	di	;@61CD8
	mov	si, 2	;@61CD9
	jmp	short @@3	;@61CDC
@@1:	mov	es, word ptr ds:[888Ah]	;@61CDE
	cmp	byte ptr es:[si+0Dh], 6	;@61CE2
	jne	@@2	;@61CE7
	mov	es, word ptr ds:[888Ah]	;@61CE9
	mov	bx, word ptr es:[si]	;@61CED
	mov	es, word ptr ds:[65DEh]	;@61CF0
	cmp	word ptr es:[bx+2], 0	;@61CF4
	je	@@2	;@61CF9
	mov	es, word ptr ds:[888Ah]	;@61CFB
	push	word ptr es:[si+0Bh]	;@61CFF
	call	EMIT_TYPE_DEBUG_INFO	;@61D03
@@2:	add	si, 1Dh	;@61D06
@@3:	cmp	si, word ptr ds:[888Eh]	;@61D09
	jb	@@1	;@61D0D
	call	far ptr PM_NEW_RECORD_TYPE	;@61D0F
	mov	ax, 0E600h	;@61D14
	push	ax	;@61D17
	call	far ptr PM_0C226_480	;@61D18
	mov	di, 1	;@61D1D
	mov	si, word ptr ds:[888Eh]	;@61D20
	jmp	@@11	;@61D24
@@4:	sub	si, 1Dh	;@61D27
	mov	es, word ptr ds:[888Ah]	;@61D2A
	cmp	byte ptr es:[si+0Dh], 6	;@61D2E
	je	@@5	;@61D33
	jmp	@@11	;@61D35
@@5:	mov	es, word ptr ds:[888Ah]	;@61D38
	mov	bx, word ptr es:[si]	;@61D3C
	mov	es, word ptr ds:[65DEh]	;@61D3F
	cmp	word ptr es:[bx+2], 0	;@61D43
	jne	@@6	;@61D48
	jmp	@@11	;@61D4A
@@6:	mov	es, word ptr ds:[888Ah]	;@61D4D
	mov	ax, word ptr es:[si+2]	;@61D51
	cmp	ax, word ptr ds:[8908h]	;@61D55
	je	@@7	;@61D59
	jmp	@@11	;@61D5B
@@7:	test	di, 3Fh	;@61D5E
	jne	@@8	;@61D62
	mov	al, 88h	;@61D64
	push	ax	;@61D66
	call	far ptr PM_PARSE_DECLARATOR	;@61D67
	call	far ptr PM_NEW_RECORD_TYPE	;@61D6C
	mov	ax, 0E600h	;@61D71
	push	ax	;@61D74
	call	far ptr PM_0C226_480	;@61D75
	mov	di, 1	;@61D7A
@@8:	inc	di	;@61D7D
	mov	es, word ptr ds:[888Ah]	;@61D7E
	mov	bx, word ptr es:[si]	;@61D82
	mov	es, word ptr ds:[65DEh]	;@61D85
	push	word ptr es:[bx+2]	;@61D89
	call	WRITE_DEBUG_NAME	;@61D8D
	mov	es, word ptr ds:[888Ah]	;@61D90
	mov	bx, word ptr es:[si+0Bh]	;@61D94
	mov	es, word ptr ds:[65B6h]	;@61D98
	cmp	byte ptr es:[bx], 9	;@61D9C
	jne	@@9	;@61DA0
	cmp	word ptr ds:[890Ch], 0	;@61DA2
	jne	@@9	;@61DA7
	mov	al, 0Fh	;@61DA9
	push	ax	;@61DAB
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61DAC
	jmp	short @@10	;@61DB1
@@9:	mov	es, word ptr ds:[888Ah]	;@61DB3
	mov	bx, word ptr es:[si+0Bh]	;@61DB7
	mov	es, word ptr ds:[65B6h]	;@61DBB
	push	word ptr es:[bx+1]	;@61DBF
	call	far ptr PM_0C20D	;@61DC3
@@10:	mov	al, 0Ah	;@61DC8
	push	ax	;@61DCA
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61DCB
	mov	es, word ptr ds:[888Ah]	;@61DD0
	push	word ptr es:[si+0Fh]	;@61DD4
	call	far ptr PM_0C226_480	;@61DD8
@@11:	cmp	si, 2	;@61DDD
	jbe	@@12	;@61DE0
	jmp	@@4	;@61DE2
@@12:	cmp	di, 1	;@61DE5
	jle	@@13	;@61DE8
	mov	al, 88h	;@61DEA
	push	ax	;@61DEC
	call	far ptr PM_PARSE_DECLARATOR	;@61DED
@@13:	pop	di	;@61DF2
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
	call	far ptr PM_NEW_RECORD_TYPE	;@61E0B
	mov	ax, 0E700h	;@61E10
	push	ax	;@61E13
	call	far ptr PM_0C226_480	;@61E14
	push	word ptr [bp-2]	;@61E19
	call	far ptr PM_0C226_480	;@61E1C
	mov	al, 88h	;@61E21
	push	ax	;@61E23
	call	far ptr PM_PARSE_DECLARATOR	;@61E24
	mov	sp, bp	;@61E29
	pop	bp	;@61E2B
	dec	bp	;@61E2C
	ret	;@61E2D
EMIT_GLOBALS_DEBUG_INFO_O137:	push	bp	;@61E2E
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
	call	far ptr PM_NEW_RECORD_TYPE	;@61E64
	mov	ax, 0EB00h	;@61E69
	push	ax	;@61E6C
	call	far ptr PM_0C226_480	;@61E6D
	push	si	;@61E72
	push	cs	;@61E73
	call	WRITE_LINKER_NAME_O137	;@61E74
	mov	es, word ptr ds:[65DEh]	;@61E77
	mov	bx, word ptr es:[si+8]	;@61E7B
	mov	es, word ptr ds:[65B6h]	;@61E7F
	push	word ptr es:[bx+1]	;@61E83
	call	far ptr PM_0C20D	;@61E87
	mov	al, 88h	;@61E8C
	push	ax	;@61E8E
	call	far ptr PM_PARSE_DECLARATOR	;@61E8F
	jmp	@@8	;@61E94
@@2:	mov	es, word ptr ds:[65DEh]	;@61E97
	cmp	byte ptr es:[si+5], 1	;@61E9B
	jne	@@7	;@61EA0
	push	word ptr es:[si+8]	;@61EA2
	call	EMIT_TYPE_DEBUG_INFO	;@61EA6
	call	far ptr PM_NEW_RECORD_TYPE	;@61EA9
	mov	ax, 0EC00h	;@61EAE
	push	ax	;@61EB1
	call	far ptr PM_0C226_480	;@61EB2
	push	si	;@61EB7
	push	cs	;@61EB8
	call	WRITE_LINKER_NAME_O137	;@61EB9
	mov	es, word ptr ds:[65DEh]	;@61EBC
	mov	bx, word ptr es:[si+8]	;@61EC0
	mov	es, word ptr ds:[65B6h]	;@61EC4
	push	word ptr es:[bx+1]	;@61EC8
	call	far ptr PM_0C20D	;@61ECC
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
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61F09
	mov	al, 88h	;@61F0E
	push	ax	;@61F10
	call	far ptr PM_PARSE_DECLARATOR	;@61F11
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
@@10:	call	far ptr PM_NEW_RECORD_TYPE	;@61F38
	mov	ax, 0E600h	;@61F3D
	push	ax	;@61F40
	call	far ptr PM_0C226_480	;@61F41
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
	call	far ptr PM_PARSE_DECLARATOR	;@61F62
	call	far ptr PM_NEW_RECORD_TYPE	;@61F67
	mov	ax, 0E600h	;@61F6C
	push	ax	;@61F6F
	call	far ptr PM_0C226_480	;@61F70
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
	call	far ptr PM_PARSE_DECLARATOR	;@61FB0
	call	far ptr PM_NEW_RECORD_TYPE	;@61FB5
	mov	ax, 0E600h	;@61FBA
	push	ax	;@61FBD
	call	far ptr PM_0C226_480	;@61FBE
	mov	di, 1	;@61FC3
@@16:	inc	di	;@61FC6
	mov	es, word ptr ds:[65DEh]	;@61FC7
	push	word ptr es:[si+2]	;@61FCB
	call	WRITE_DEBUG_NAME	;@61FCF
	mov	es, word ptr ds:[65DEh]	;@61FD2
	mov	bx, word ptr es:[si+8]	;@61FD6
	mov	es, word ptr ds:[65B6h]	;@61FDA
	push	word ptr es:[bx+1]	;@61FDE
	call	far ptr PM_0C20D	;@61FE2
	mov	al, 6	;@61FE7
	push	ax	;@61FE9
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@61FEA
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
	call	far ptr PM_PARSE_DECLARATOR	;@62034
	call	far ptr PM_NEW_RECORD_TYPE	;@62039
	mov	ax, 0E600h	;@6203E
	push	ax	;@62041
	call	far ptr PM_0C226_480	;@62042
	mov	di, 1	;@62047
@@20:	mov	es, word ptr ds:[65DEh]	;@6204A
	push	word ptr es:[si+2]	;@6204E
	call	WRITE_DEBUG_NAME	;@62052
	mov	es, word ptr ds:[65DEh]	;@62055
	mov	bx, word ptr es:[si+8]	;@62059
	mov	es, word ptr ds:[65B6h]	;@6205D
	push	word ptr es:[bx+1]	;@62061
	call	far ptr PM_0C20D	;@62065
	mov	al, 7	;@6206A
	push	ax	;@6206C
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@6206D
	inc	di	;@62072
@@21:	mov	es, word ptr ds:[65DEh]	;@62073
	mov	si, word ptr es:[si]	;@62077
@@22:	or	si, si	;@6207A
	jne	@@19	;@6207C
	cmp	di, 1	;@6207E
	jle	@@23	;@62081
	mov	al, 88h	;@62083
	push	ax	;@62085
	call	far ptr PM_PARSE_DECLARATOR	;@62086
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
	call	far ptr PM_0AAA4	;@620AC
	push	ds	;@620B1
	mov	ax, 616Ch	;@620B2
	push	ax	;@620B5
	call	far ptr PM_PARSE_POINTER_DECLARATOR_480	;@620B6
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
CLEAR_BACKEND_STATE_O139:	push	bp	;@62270
	mov	bp, sp	;@62271
	push	ds	;@62273
	mov	ax, 88E6h	;@62274
	push	ax	;@62277
	xor	ax, ax	;@62278
	push	ax	;@6227A
	mov	ax, 43h	;@6227B
	push	ax	;@6227E
	call	far ptr PM_0AA35	;@6227F
	pop	bp	;@62284
	retf	;@62285
INIT_BACKEND_O139:	push	bp	;@62286
	mov	bp, sp	;@62287
	call	far ptr PM_02F11	;@62289
	cbw	;@6228E
	mov	word ptr ds:[885Ch], ax	;@6228F
	call	far ptr PM_02F11	;@62292
	cbw	;@62297
	mov	word ptr ds:[8864h], ax	;@62298
	mov	al, byte ptr ds:[8864h]	;@6229B
	push	ax	;@6229E
	call	far ptr PM_02EEE	;@6229F
	mov	ax, 2	;@622A4
	mov	word ptr ds:[8872h], ax	;@622A7
	mov	word ptr ds:[8874h], ax	;@622AA
	mov	word ptr ds:[8876h], 0	;@622AD
	push	ds	;@622B3
	mov	ax, 8870h	;@622B4
	push	ax	;@622B7
	mov	ax, 2	;@622B8
	push	ax	;@622BB
	call	far ptr PM_01E7B	;@622BC
	mov	ax, 2	;@622C1
	mov	word ptr ds:[88A6h], ax	;@622C4
	mov	word ptr ds:[88A8h], ax	;@622C7
	mov	word ptr ds:[88AAh], 0	;@622CA
	push	ds	;@622D0
	mov	ax, 88A4h	;@622D1
	push	ax	;@622D4
	mov	ax, 2	;@622D5
	push	ax	;@622D8
	call	far ptr PM_01E7B	;@622D9
	mov	ax, 4	;@622DE
	mov	word ptr ds:[889Eh], ax	;@622E1
	mov	word ptr ds:[88A0h], ax	;@622E4
	mov	word ptr ds:[88A2h], 0	;@622E7
	push	ds	;@622ED
	mov	ax, 889Ch	;@622EE
	push	ax	;@622F1
	mov	ax, 4	;@622F2
	push	ax	;@622F5
	call	far ptr PM_01E7B	;@622F6
	mov	ax, 4	;@622FB
	mov	word ptr ds:[88B6h], ax	;@622FE
	mov	word ptr ds:[88B8h], ax	;@62301
	mov	word ptr ds:[88BAh], 0	;@62304
	push	ds	;@6230A
	mov	ax, 88B4h	;@6230B
	push	ax	;@6230E
	mov	ax, 4	;@6230F
	push	ax	;@62312
	call	far ptr PM_01E7B	;@62313
	xor	ax, ax	;@62318
	mov	word ptr ds:[88CEh], ax	;@6231A
	mov	word ptr ds:[88D0h], ax	;@6231D
	mov	word ptr ds:[88D2h], 0	;@62320
	push	ds	;@62326
	mov	ax, 88CCh	;@62327
	push	ax	;@6232A
	xor	ax, ax	;@6232B
	push	ax	;@6232D
	call	far ptr PM_01E7B	;@6232E
	xor	ax, ax	;@62333
	mov	word ptr ds:[88DEh], ax	;@62335
	mov	word ptr ds:[88E0h], ax	;@62338
	mov	word ptr ds:[88E2h], 0	;@6233B
	push	ds	;@62341
	mov	ax, 88DCh	;@62342
	push	ax	;@62345
	xor	ax, ax	;@62346
	push	ax	;@62348
	call	far ptr PM_01E7B	;@62349
	xor	ax, ax	;@6234E
	mov	word ptr ds:[8884h], ax	;@62350
	mov	word ptr ds:[8886h], ax	;@62353
	mov	word ptr ds:[8888h], 0	;@62356
	push	ds	;@6235C
	mov	ax, 8882h	;@6235D
	push	ax	;@62360
	xor	ax, ax	;@62361
	push	ax	;@62363
	call	far ptr PM_01E7B	;@62364
	xor	ax, ax	;@62369
	mov	word ptr ds:[88D6h], ax	;@6236B
	mov	word ptr ds:[88D8h], ax	;@6236E
	mov	word ptr ds:[88DAh], 0	;@62371
	push	ds	;@62377
	mov	ax, 88D4h	;@62378
	push	ax	;@6237B
	xor	ax, ax	;@6237C
	push	ax	;@6237E
	call	far ptr PM_01E7B	;@6237F
	mov	ax, 2	;@62384
	mov	word ptr ds:[888Ch], ax	;@62387
	mov	word ptr ds:[888Eh], ax	;@6238A
	mov	word ptr ds:[8890h], 0	;@6238D
	push	ds	;@62393
	mov	ax, 888Ah	;@62394
	push	ax	;@62397
	mov	ax, 2	;@62398
	push	ax	;@6239B
	call	far ptr PM_01E7B	;@6239C
	xor	ax, ax	;@623A1
	mov	word ptr ds:[8868h], ax	;@623A3
	mov	word ptr ds:[886Ah], ax	;@623A6
	mov	word ptr ds:[886Ch], 0	;@623A9
	push	ds	;@623AF
	mov	ax, 8866h	;@623B0
	push	ax	;@623B3
	xor	ax, ax	;@623B4
	push	ax	;@623B6
	call	far ptr PM_01E7B	;@623B7
	push	word ptr [bp+8]	;@623BC
	push	word ptr [bp+6]	;@623BF
	call	far ptr PM_0C170	;@623C2
	pop	bp	;@623C7
	retf	4	;@623C8
SHUT_DOWN_BACKEND_O139:	push	bp	;@623CB
	mov	bp, sp	;@623CC
	cmp	word ptr [bp+6], 0	;@623CE
	je	@@1	;@623D2
	call	far ptr PM_00B69	;@623D4
	jmp	short @@2	;@623D9
@@1:	call	dword ptr ds:[8A08h]	;@623DB
	call	far ptr PM_00B05	;@623DF
@@2:	push	word ptr ds:[8864h]	;@623E4
	call	far ptr PM_01FFE	;@623E8
	push	word ptr ds:[8864h]	;@623ED
	call	far ptr PM_02F59	;@623F1
	push	word ptr ds:[885Ch]	;@623F6
	call	far ptr PM_01FFE	;@623FA
	push	word ptr ds:[885Ch]	;@623FF
	call	far ptr PM_02F59	;@62403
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
	call	far ptr PM_01E7B	;@62459
	mov	ax, 2	;@6245E
	mov	word ptr ds:[8A62h], ax	;@62461
	mov	word ptr ds:[8A64h], ax	;@62464
	mov	word ptr ds:[8A66h], 0	;@62467
	push	ds	;@6246D
	mov	ax, 8A60h	;@6246E
	push	ax	;@62471
	mov	ax, 2	;@62472
	push	ax	;@62475
	call	far ptr PM_01E7B	;@62476
	mov	ax, 2	;@6247B
	mov	word ptr ds:[8A7Ah], ax	;@6247E
	mov	word ptr ds:[8A7Ch], ax	;@62481
	mov	word ptr ds:[8A7Eh], 0	;@62484
	push	ds	;@6248A
	mov	ax, 8A78h	;@6248B
	push	ax	;@6248E
	mov	ax, 2	;@6248F
	push	ax	;@62492
	call	far ptr PM_01E7B	;@62493
	mov	ax, 2	;@62498
	mov	word ptr ds:[8AA2h], ax	;@6249B
	mov	word ptr ds:[8AA4h], ax	;@6249E
	mov	word ptr ds:[8AA6h], 0	;@624A1
	push	ds	;@624A7
	mov	ax, 8AA0h	;@624A8
	push	ax	;@624AB
	mov	ax, 2	;@624AC
	push	ax	;@624AF
	call	far ptr PM_01E7B	;@624B0
	mov	ax, 2	;@624B5
	mov	word ptr ds:[8A4Ah], ax	;@624B8
	mov	word ptr ds:[8A4Ch], ax	;@624BB
	mov	word ptr ds:[8A4Eh], 0	;@624BE
	push	ds	;@624C4
	mov	ax, 8A48h	;@624C5
	push	ax	;@624C8
	mov	ax, 2	;@624C9
	push	ax	;@624CC
	call	far ptr PM_01E7B	;@624CD
	mov	ax, 2	;@624D2
	mov	word ptr ds:[8A52h], ax	;@624D5
	mov	word ptr ds:[8A54h], ax	;@624D8
	mov	word ptr ds:[8A56h], 0	;@624DB
	push	ds	;@624E1
	mov	ax, 8A50h	;@624E2
	push	ax	;@624E5
	mov	ax, 2	;@624E6
	push	ax	;@624E9
	call	far ptr PM_01E7B	;@624EA
	xor	ax, ax	;@624EF
	mov	word ptr ds:[8A8Ah], ax	;@624F1
	mov	word ptr ds:[8A8Ch], ax	;@624F4
	mov	word ptr ds:[8A8Eh], 0	;@624F7
	push	ds	;@624FD
	mov	ax, 8A88h	;@624FE
	push	ax	;@62501
	xor	ax, ax	;@62502
	push	ax	;@62504
	call	far ptr PM_01E7B	;@62505
	xor	ax, ax	;@6250A
	mov	word ptr ds:[8AAAh], ax	;@6250C
	mov	word ptr ds:[8AACh], ax	;@6250F
	mov	word ptr ds:[8AAEh], 0	;@62512
	push	ds	;@62518
	mov	ax, 8AA8h	;@62519
	push	ax	;@6251C
	xor	ax, ax	;@6251D
	push	ax	;@6251F
	call	far ptr PM_01E7B	;@62520
	xor	ax, ax	;@62525
	mov	word ptr ds:[8A82h], ax	;@62527
	mov	word ptr ds:[8A84h], ax	;@6252A
	mov	word ptr ds:[8A86h], 0	;@6252D
	push	ds	;@62533
	mov	ax, 8A80h	;@62534
	push	ax	;@62537
	xor	ax, ax	;@62538
	push	ax	;@6253A
	call	far ptr PM_01E7B	;@6253B
	xor	ax, ax	;@62540
	mov	word ptr ds:[8A92h], ax	;@62542
	mov	word ptr ds:[8A94h], ax	;@62545
	mov	word ptr ds:[8A96h], 0	;@62548
	push	ds	;@6254E
	mov	ax, 8A90h	;@6254F
	push	ax	;@62552
	xor	ax, ax	;@62553
	push	ax	;@62555
	call	far ptr PM_01E7B	;@62556
	xor	ax, ax	;@6255B
	mov	word ptr ds:[8A9Ah], ax	;@6255D
	mov	word ptr ds:[8A9Ch], ax	;@62560
	mov	word ptr ds:[8A9Eh], 0	;@62563
	push	ds	;@62569
	mov	ax, 8A98h	;@6256A
	push	ax	;@6256D
	xor	ax, ax	;@6256E
	push	ax	;@62570
	call	far ptr PM_01E7B	;@62571
	xor	ax, ax	;@62576
	mov	word ptr ds:[8A72h], ax	;@62578
	mov	word ptr ds:[8A74h], ax	;@6257B
	mov	word ptr ds:[8A76h], 0	;@6257E
	push	ds	;@62584
	mov	ax, 8A70h	;@62585
	push	ax	;@62588
	xor	ax, ax	;@62589
	push	ax	;@6258B
	call	far ptr PM_01E7B	;@6258C
	xor	ax, ax	;@62591
	mov	word ptr ds:[89E2h], ax	;@62593
	mov	word ptr ds:[89E4h], ax	;@62596
	mov	word ptr ds:[89E6h], 0	;@62599
	push	ds	;@6259F
	mov	ax, 89E0h	;@625A0
	push	ax	;@625A3
	xor	ax, ax	;@625A4
	push	ax	;@625A6
	call	far ptr PM_01E7B	;@625A7
	mov	ax, 2	;@625AC
	mov	word ptr ds:[8AB2h], ax	;@625AF
	mov	word ptr ds:[8AB4h], ax	;@625B2
	mov	word ptr ds:[8AB6h], 0	;@625B5
	push	ds	;@625BB
	mov	ax, 8AB0h	;@625BC
	push	ax	;@625BF
	mov	ax, 2	;@625C0
	push	ax	;@625C3
	call	far ptr PM_01E7B	;@625C4
	xor	ax, ax	;@625C9
	mov	word ptr ds:[8A6Ah], ax	;@625CB
	mov	word ptr ds:[8A6Ch], ax	;@625CE
	mov	word ptr ds:[8A6Eh], 0	;@625D1
	push	ds	;@625D7
	mov	ax, 8A68h	;@625D8
	push	ax	;@625DB
	xor	ax, ax	;@625DC
	push	ax	;@625DE
	call	far ptr PM_01E7B	;@625DF
	mov	word ptr ds:[88E8h], 18h	;@625E4
	push	ds	;@625EA
	mov	ax, 8ABAh	;@625EB
	push	ax	;@625EE
	xor	ax, ax	;@625EF
	push	ax	;@625F1
	mov	ax, 1Ch	;@625F2
	push	ax	;@625F5
	call	far ptr PM_0AA35	;@625F6
	mov	ax, word ptr ds:[176Eh]	;@625FB
	or	ax, word ptr ds:[1770h]	;@625FE
	je	@@2	;@62602
	cmp	byte ptr ds:[1734h], 0	;@62604
	je	@@1	;@62609
	cmp	byte ptr ds:[1735h], 0	;@6260B
	jne	@@2	;@62610
@@1:	db	81h, 0Eh, 0EEh, 88h, 1, 0	; or word ptr ds:[88EEh], 1	;@62612
@@2:	db	80h, 3Eh, 34h, 17h, 0	; cmp byte ptr ds:[1734h], 0	;@62618
	je	@@3	;@6261D
	push	word ptr [bp+8]	;@6261F
	push	word ptr [bp+6]	;@62622
	call	far ptr PM_0C724	;@62625
	jmp	short @@4	;@6262A
@@3:	push	word ptr [bp+8]	;@6262C
	push	word ptr [bp+6]	;@6262F
	call	far ptr PM_0C1A5	;@62632
@@4:	pop	bp	;@62637
	retf	4	;@62638
O140	ends

G6263B	segment byte public 'CODE'
	db	0F5h, 1, 0E8h, 1, 0B9h, 1, 0A2h, 1, 87h, 1, 6Ah, 1, 4Fh, 1, 34h	;@6263B
	db	1, 19h, 1, 0FEh, 0, 0E3h, 0, 0C8h, 0, 0ADh, 0, 90h, 0, 73h, 0
	db	56h, 0, 39h, 0, 1Ch, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0
G6263B	ends

O142	segment para public 'CODE'
	assume	cs:O142
EMIT_CODE_BYTE_O142:	push	bp	;@62670
	mov	bp, sp	;@62671
	mov	ax, word ptr ds:[8A5Ch]	;@62673
	cmp	ax, word ptr ds:[8A5Ah]	;@62676
	jb	@@1	;@6267A
	push	ds	;@6267C
	mov	ax, 8A58h	;@6267D
	push	ax	;@62680
	mov	ax, 1	;@62681
	push	ax	;@62684
	call	far ptr PM_0BF8F	;@62685
	mov	es, word ptr ds:[8A58h]	;@6268A
	mov	dl, byte ptr [bp+6]	;@6268E
	mov	bx, ax	;@62691
	mov	byte ptr es:[bx], dl	;@62693
	jmp	short @@2	;@62696
@@1:	mov	es, word ptr ds:[8A58h]	;@62698
	mov	bx, word ptr ds:[8A5Ch]	;@6269C
	mov	al, byte ptr [bp+6]	;@626A0
	mov	byte ptr es:[bx], al	;@626A3
	inc	word ptr ds:[8A5Ch]	;@626A6
@@2:	mov	bx, word ptr ds:[8ABEh]	;@626AA
	mov	es, word ptr ds:[8AB0h]	;@626AE
	add	word ptr es:[bx+0Ch], 1	;@626B2
	adc	word ptr es:[bx+0Eh], 0	;@626B7
	pop	bp	;@626BC
	retf	2	;@626BD
EMIT_CODE_WORD_O142:	push	bp	;@626C0
	mov	bp, sp	;@626C1
	push	si	;@626C3
	mov	si, word ptr [bp+6]	;@626C4
	mov	ax, word ptr ds:[8A5Ch]	;@626C7
	inc	ax	;@626CA
	cmp	ax, word ptr ds:[8A5Ah]	;@626CB
	jb	@@1	;@626CF
	push	ds	;@626D1
	mov	ax, 8A58h	;@626D2
	push	ax	;@626D5
	mov	ax, 2	;@626D6
	push	ax	;@626D9
	call	far ptr PM_0BF8F	;@626DA
	mov	es, word ptr ds:[8A58h]	;@626DF
	mov	bx, ax	;@626E3
	mov	word ptr es:[bx], si	;@626E5
	jmp	short @@2	;@626E8
@@1:	mov	es, word ptr ds:[8A58h]	;@626EA
	mov	bx, word ptr ds:[8A5Ch]	;@626EE
	mov	word ptr es:[bx], si	;@626F2
	add	word ptr ds:[8A5Ch], 2	;@626F5
@@2:	mov	bx, word ptr ds:[8ABEh]	;@626FA
	mov	es, word ptr ds:[8AB0h]	;@626FE
	add	word ptr es:[bx+0Ch], 2	;@62702
	adc	word ptr es:[bx+0Eh], 0	;@62707
	pop	si	;@6270C
	pop	bp	;@6270D
	retf	2	;@6270E
REGISTER_ENCODING:	inc	bp	;@62711
	push	bp	;@62712
	mov	bp, sp	;@62713
	mov	al, byte ptr [bp+4]	;@62715
	cbw	;@62718
	mov	bx, ax	;@62719
	mov	al, byte ptr [bx+54EEh]	;@6271B
	cbw	;@6271F
	pop	bp	;@62720
	dec	bp	;@62721
	ret	2	;@62722
DEFINE_ASM_LABEL_O142:	push	bp	;@62725
	mov	bp, sp	;@62726
	push	word ptr [bp+6]	;@62728
	call	far ptr PM_0C3ED	;@6272B
	pop	bp	;@62730
	retf	2	;@62731
ADD_ASM_JUMP_O142:	push	bp	;@62734
	mov	bp, sp	;@62735
	push	word ptr [bp+0Ah]	;@62737
	push	word ptr [bp+8]	;@6273A
	push	word ptr [bp+6]	;@6273D
	call	far ptr PM_0C3CA	;@62740
	pop	bp	;@62745
	retf	6	;@62746
ADD_OFFSET_FIXUP:	inc	bp	;@62749
	push	bp	;@6274A
	mov	bp, sp	;@6274B
	mov	al, 1	;@6274D
	push	ax	;@6274F
	push	word ptr [bp+4]	;@62750
	call	ADD_FIXUP_KIND	;@62753
	pop	bp	;@62756
	dec	bp	;@62757
	ret	2	;@62758
ADD_FAR_CALL_FIXUP:	inc	bp	;@6275B
	push	bp	;@6275C
	mov	bp, sp	;@6275D
	mov	al, 7	;@6275F
	push	ax	;@62761
	push	word ptr [bp+4]	;@62762
	call	ADD_FIXUP_KIND	;@62765
	pop	bp	;@62768
	dec	bp	;@62769
	ret	2	;@6276A
ADD_NEAR_CALL_FIXUP:	inc	bp	;@6276D
	push	bp	;@6276E
	mov	bp, sp	;@6276F
	mov	al, 6	;@62771
	push	ax	;@62773
	push	word ptr [bp+4]	;@62774
	call	ADD_FIXUP_KIND	;@62777
	pop	bp	;@6277A
	dec	bp	;@6277B
	ret	2	;@6277C
ADD_FIXUP_KIND_3:	inc	bp	;@6277F
	push	bp	;@62780
	mov	bp, sp	;@62781
	mov	al, 3	;@62783
	push	ax	;@62785
	push	word ptr [bp+4]	;@62786
	call	ADD_FIXUP_KIND	;@62789
	pop	bp	;@6278C
	dec	bp	;@6278D
	ret	2	;@6278E
ADD_FIXUP_KIND:	inc	bp	;@62791
	push	bp	;@62792
	mov	bp, sp	;@62793
	mov	al, byte ptr [bp+6]	;@62795
	cbw	;@62798
	push	ax	;@62799
	push	word ptr [bp+4]	;@6279A
	call	far ptr PM_0C3CF	;@6279D
	pop	bp	;@627A2
	dec	bp	;@627A3
	ret	4	;@627A4
EMIT_THIS_ADJUST_THUNK_O142:	push	bp	;@627A7
	mov	bp, sp	;@627A8
	push	si	;@627AA
	push	di	;@627AB
	mov	si, word ptr [bp+0Ch]	;@627AC
	mov	di, word ptr [bp+8]	;@627AF
	mov	al, 8Bh	;@627B2
	push	ax	;@627B4
	call	far ptr PM_NEW_RECORD_TYPE_488	;@627B5
	mov	al, 0DCh	;@627BA
	push	ax	;@627BC
	call	far ptr PM_NEW_RECORD_TYPE_488	;@627BD
	mov	al, 36h	;@627C2
	push	ax	;@627C4
	call	far ptr PM_NEW_RECORD_TYPE_488	;@627C5
	cmp	word ptr [bp+0Ah], 7Fh	;@627CA
	jg	@@1	;@627CE
	cmp	word ptr [bp+0Ah], -80h	;@627D0
	jge	@@2	;@627D4
@@1:	mov	al, 81h	;@627D6
	jmp	short @@3	;@627D8
@@2:	mov	al, 83h	;@627DA
@@3:	push	ax	;@627DC
	call	far ptr PM_NEW_RECORD_TYPE_488	;@627DD
	or	di, di	;@627E2
	je	@@4	;@627E4
	mov	ax, 4	;@627E6
	jmp	short @@5	;@627E9
@@4:	mov	ax, 2	;@627EB
@@5:	add	word ptr [bp+6], ax	;@627EE
	cmp	word ptr [bp+6], 7Fh	;@627F1
	jle	@@6	;@627F5
	mov	al, 87h	;@627F7
	push	ax	;@627F9
	call	far ptr PM_NEW_RECORD_TYPE_488	;@627FA
	mov	al, byte ptr [bp+6]	;@627FF
	push	ax	;@62802
	call	far ptr PM_NEW_RECORD_TYPE_488	;@62803
	mov	ax, word ptr [bp+6]	;@62808
	mov	cl, 8	;@6280B
	sar	ax, cl	;@6280D
	jmp	short @@7	;@6280F
@@6:	mov	al, 47h	;@62811
	push	ax	;@62813
	call	far ptr PM_NEW_RECORD_TYPE_488	;@62814
	mov	al, byte ptr [bp+6]	;@62819
@@7:	push	ax	;@6281C
	call	far ptr PM_NEW_RECORD_TYPE_488	;@6281D
	cmp	word ptr [bp+0Ah], 7Fh	;@62822
	jg	@@8	;@62826
	cmp	word ptr [bp+0Ah], -80h	;@62828
	jge	@@9	;@6282C
@@8:	mov	al, byte ptr [bp+0Ah]	;@6282E
	push	ax	;@62831
	call	far ptr PM_NEW_RECORD_TYPE_488	;@62832
	mov	ax, word ptr [bp+0Ah]	;@62837
	mov	cl, 8	;@6283A
	sar	ax, cl	;@6283C
	jmp	short @@10	;@6283E
@@9:	mov	al, byte ptr [bp+0Ah]	;@62840
@@10:	push	ax	;@62843
	call	far ptr PM_NEW_RECORD_TYPE_488	;@62844
	or	di, di	;@62849
	je	@@11	;@6284B
	mov	al, 0EAh	;@6284D
	push	ax	;@6284F
	call	far ptr PM_NEW_RECORD_TYPE_488	;@62850
	push	si	;@62855
	xor	ax, ax	;@62856
	push	ax	;@62858
	call	far ptr PM_0C20D_488	;@62859
	jmp	short @@12	;@6285E
@@11:	mov	al, 0E9h	;@62860
	push	ax	;@62862
	call	far ptr PM_NEW_RECORD_TYPE_488	;@62863
	mov	ax, 6	;@62868
	push	ax	;@6286B
	push	si	;@6286C
	call	far ptr PM_PARSE_FUNCTION_DECLARATOR	;@6286D
	mov	al, 0	;@62872
	push	ax	;@62874
	call	far ptr PM_NEW_RECORD_TYPE_488	;@62875
	mov	al, 0	;@6287A
	push	ax	;@6287C
	call	far ptr PM_NEW_RECORD_TYPE_488	;@6287D
@@12:	pop	di	;@62882
	pop	si	;@62883
	pop	bp	;@62884
	retf	8	;@62885
OPEN_OUTPUT_FILE_O142:	push	bp	;@62888
	mov	bp, sp	;@62889
	sub	sp, 50h	;@6288B
	push	ss	;@6288E
	lea	ax, [bp-50h]	;@6288F
	push	ax	;@62892
	push	word ptr ds:[7A62h]	;@62893
	push	word ptr ds:[8862h]	;@62897
	call	far ptr PM_0AAA4	;@6289B
	mov	ax, 89E8h	;@628A0
	push	ds	;@628A3
	push	ax	;@628A4
	mov	ax, 548Eh	;@628A5
	push	ds	;@628A8
	push	ax	;@628A9
	mov	cx, 60h	;@628AA
	call	far ptr PM_BCC_RUNTIME_COPY	;@628AD
	test	word ptr ds:[88EEh], 1	;@628B2
	jne	@@1	;@628B8
	push	ss	;@628BA
	lea	ax, [bp-50h]	;@628BB
	push	ax	;@628BE
	push	ds	;@628BF
	mov	ax, 54FAh	;@628C0
	push	ax	;@628C3
	call	far ptr PM_0AAD8	;@628C4
@@1:	push	ss	;@628C9
	lea	ax, [bp-50h]	;@628CA
	push	ax	;@628CD
	call	far ptr PM_00A44	;@628CE
	cmp	ax, 0FFFFh	;@628D3
	jne	@@2	;@628D6
	push	ss	;@628D8
	lea	ax, [bp-50h]	;@628D9
	push	ax	;@628DC
	mov	ax, 5	;@628DD
	push	ax	;@628E0
	call	far ptr PM_005D6	;@628E1
	add	sp, 6	;@628E6
@@2:	push	word ptr ds:[7A62h]	;@628E9
	push	word ptr ds:[8862h]	;@628ED
	push	ss	;@628F1
	lea	ax, [bp-50h]	;@628F2
	push	ax	;@628F5
	call	far ptr PM_0AAA4	;@628F6
	push	word ptr [bp+8]	;@628FB
	push	word ptr [bp+6]	;@628FE
	call	far ptr PM_0C21C_480	;@62901
	mov	sp, bp	;@62906
	pop	bp	;@62908
	retf	4	;@62909
EMIT_SWITCH_JUMP_O142:	push	bp	;@6290C
	mov	bp, sp	;@6290D
	mov	al, 2Eh	;@6290F
	push	ax	;@62911
	push	cs	;@62912
	call	EMIT_CODE_BYTE_O142	;@62913
	mov	al, 0FFh	;@62916
	push	ax	;@62918
	push	cs	;@62919
	call	EMIT_CODE_BYTE_O142	;@6291A
	mov	al, 0A7h	;@6291D
	push	ax	;@6291F
	push	cs	;@62920
	call	EMIT_CODE_BYTE_O142	;@62921
	mov	al, 5	;@62924
	push	ax	;@62926
	push	word ptr [bp+6]	;@62927
	call	ADD_FIXUP_KIND	;@6292A
	xor	ax, ax	;@6292D
	push	ax	;@6292F
	push	cs	;@62930
	call	EMIT_CODE_WORD_O142	;@62931
	pop	bp	;@62934
	retf	2	;@62935
EMIT_SWITCH_TABLE_LOAD_O142:	push	bp	;@62938
	mov	bp, sp	;@62939
	mov	al, 0BBh	;@6293B
	push	ax	;@6293D
	push	cs	;@6293E
	call	EMIT_CODE_BYTE_O142	;@6293F
	mov	al, 5	;@62942
	push	ax	;@62944
	push	word ptr [bp+6]	;@62945
	call	ADD_FIXUP_KIND	;@62948
	xor	ax, ax	;@6294B
	push	ax	;@6294D
	push	cs	;@6294E
	call	EMIT_CODE_WORD_O142	;@6294F
	pop	bp	;@62952
	retf	2	;@62953
EMIT_LOAD_DATA_SEGMENT_O142:	push	bp	;@62956
	mov	bp, sp	;@62957
	cmp	byte ptr ds:[170Fh], 0	;@62959
	jne	@@3	;@6295E
	mov	al, 2Eh	;@62960
	push	ax	;@62962
	push	cs	;@62963
	call	EMIT_CODE_BYTE_O142	;@62964
	mov	al, 8Bh	;@62967
	push	ax	;@62969
	push	cs	;@6296A
	call	EMIT_CODE_BYTE_O142	;@6296B
	cmp	byte ptr [bp+6], 0Ah	;@6296E
	jne	@@1	;@62972
	mov	al, 28h	;@62974
	jmp	short @@2	;@62976
@@1:	mov	al, 0	;@62978
@@2:	add	al, 6	;@6297A
	push	ax	;@6297C
	push	cs	;@6297D
	call	EMIT_CODE_BYTE_O142	;@6297E
	mov	ax, 54FFh	;@62981
	push	ax	;@62984
	mov	ax, 1	;@62985
	push	ax	;@62988
	call	dword ptr ds:[8368h]	;@62989
	push	ax	;@6298D
	call	ADD_OFFSET_FIXUP	;@6298E
	jmp	short @@6	;@62991
@@3:	cmp	byte ptr [bp+6], 0Ah	;@62993
	jne	@@4	;@62997
	mov	al, 0BDh	;@62999
	jmp	short @@5	;@6299B
@@4:	mov	al, 0B8h	;@6299D
@@5:	push	ax	;@6299F
	push	cs	;@629A0
	call	EMIT_CODE_BYTE_O142	;@629A1
	mov	al, 0Ah	;@629A4
	push	ax	;@629A6
	xor	ax, ax	;@629A7
	push	ax	;@629A9
	call	ADD_FIXUP_KIND	;@629AA
@@6:	xor	ax, ax	;@629AD
	push	ax	;@629AF
	push	cs	;@629B0
	call	EMIT_CODE_WORD_O142	;@629B1
	pop	bp	;@629B4
	retf	2	;@629B5
EMIT_PUSH_RETURN_ADDRESS_O142:	push	bp	;@629B8
	mov	bp, sp	;@629B9
	cmp	byte ptr ds:[1710h], 0	;@629BB
	jne	@@1	;@629C0
	mov	al, 0B9h	;@629C2
	push	ax	;@629C4
	push	cs	;@629C5
	call	EMIT_CODE_BYTE_O142	;@629C6
	mov	al, 10h	;@629C9
	push	ax	;@629CB
	xor	ax, ax	;@629CC
	push	ax	;@629CE
	call	ADD_FIXUP_KIND	;@629CF
	mov	ax, 6	;@629D2
	push	ax	;@629D5
	push	cs	;@629D6
	call	EMIT_CODE_WORD_O142	;@629D7
	mov	ax, 94h	;@629DA
	push	ax	;@629DD
	mov	al, 6	;@629DE
	push	ax	;@629E0
	call	far ptr PM_0C4CF_508	;@629E1
	jmp	short @@2	;@629E6
@@1:	mov	al, 68h	;@629E8
	push	ax	;@629EA
	push	cs	;@629EB
	call	EMIT_CODE_BYTE_O142	;@629EC
	mov	al, 10h	;@629EF
	push	ax	;@629F1
	xor	ax, ax	;@629F2
	push	ax	;@629F4
	call	ADD_FIXUP_KIND	;@629F5
	mov	ax, 5	;@629F8
	push	ax	;@629FB
	push	cs	;@629FC
	call	EMIT_CODE_WORD_O142	;@629FD
@@2:	pop	bp	;@62A00
	retf	;@62A01
EMIT_CS_JMP_BX_DISP_O142:	push	bp	;@62A02
	mov	bp, sp	;@62A03
	mov	al, 2Eh	;@62A05
	push	ax	;@62A07
	push	cs	;@62A08
	call	EMIT_CODE_BYTE_O142	;@62A09
	mov	al, 0FFh	;@62A0C
	push	ax	;@62A0E
	push	cs	;@62A0F
	call	EMIT_CODE_BYTE_O142	;@62A10
	cmp	word ptr [bp+6], 80h	;@62A13
	jge	@@1	;@62A18
	mov	al, 67h	;@62A1A
	push	ax	;@62A1C
	push	cs	;@62A1D
	call	EMIT_CODE_BYTE_O142	;@62A1E
	mov	al, byte ptr [bp+6]	;@62A21
	push	ax	;@62A24
	push	cs	;@62A25
	call	EMIT_CODE_BYTE_O142	;@62A26
	jmp	short @@2	;@62A29
@@1:	mov	al, 0A7h	;@62A2B
	push	ax	;@62A2D
	push	cs	;@62A2E
	call	EMIT_CODE_BYTE_O142	;@62A2F
	push	word ptr [bp+6]	;@62A32
	push	cs	;@62A35
	call	EMIT_CODE_WORD_O142	;@62A36
@@2:	pop	bp	;@62A39
	retf	2	;@62A3A
ADD_NAMED_FIXUP_O142:	push	bp	;@62A3D
	mov	bp, sp	;@62A3E
	mov	al, 0Bh	;@62A40
	push	ax	;@62A42
	push	word ptr [bp+6]	;@62A43
	mov	ax, 1	;@62A46
	push	ax	;@62A49
	call	dword ptr ds:[8368h]	;@62A4A
	push	ax	;@62A4E
	call	ADD_FIXUP_KIND	;@62A4F
	pop	bp	;@62A52
	retf	2	;@62A53
ENCODE_ASM_INSTRUCTION_O142:	push	bp	;@62A56
	mov	bp, sp	;@62A57
	sub	sp, 8	;@62A59
	push	si	;@62A5C
	push	di	;@62A5D
	mov	di, word ptr [bp+6]	;@62A5E
	mov	ax, di	;@62A61
	mov	dx, 13h	;@62A63
	imul	dx	;@62A66
	add	ax, 3FB8h	;@62A68
	mov	si, ax	;@62A6B
	mov	ax, 8D44h	;@62A6D
	push	ax	;@62A70
	call	OPERAND_SEGMENT_OVERRIDE	;@62A71
	mov	byte ptr [bp-7], al	;@62A74
	cmp	byte ptr [bp-7], 0FFh	;@62A77
	jne	@@1	;@62A7B
	mov	ax, 8D4Dh	;@62A7D
	push	ax	;@62A80
	call	OPERAND_SEGMENT_OVERRIDE	;@62A81
	mov	byte ptr [bp-7], al	;@62A84
@@1:	mov	ax, word ptr [si+3]	;@62A87
	and	ax, 2	;@62A8A
	or	ax, 0	;@62A8D
	jne	@@3	;@62A90
	cmp	byte ptr [bp-7], 0FFh	;@62A92
	je	@@2	;@62A96
	mov	al, byte ptr [bp-7]	;@62A98
	push	ax	;@62A9B
	call	SEGMENT_PREFIX_OFFSET	;@62A9C
	add	al, 26h	;@62A9F
	push	ax	;@62AA1
	push	cs	;@62AA2
	call	EMIT_CODE_BYTE_O142	;@62AA3
@@2:	cmp	word ptr [si+0Dh], 0	;@62AA6
	je	@@3	;@62AAA
	mov	al, byte ptr [si+0Dh]	;@62AAC
	push	ax	;@62AAF
	push	cs	;@62AB0
	call	EMIT_CODE_BYTE_O142	;@62AB1
@@3:	mov	bx, di	;@62AB4
	cmp	bx, 0D5h	;@62AB6
	jbe	@@4	;@62ABA
	jmp	@@65	;@62ABC
@@4:	shl	bx, 1	;@62ABF
	jmp	word ptr cs:[bx+0CABh]	;@62AC1
	mov	al, 90h	;@62AC6
	push	ax	;@62AC8
	push	cs	;@62AC9
	call	EMIT_CODE_BYTE_O142	;@62ACA
	jmp	@@65	;@62ACD
	mov	ax, 1	;@62AD0
	push	ax	;@62AD3
	call	EMIT_IMMEDIATE_OPERAND	;@62AD4
	jmp	@@65	;@62AD7
	push	word ptr ds:[8D4Bh]	;@62ADA
	push	word ptr ds:[8D49h]	;@62ADE
	call	far ptr PM_PARSE_TYPE_MODIFIERS	;@62AE2
	jmp	@@65	;@62AE7
	push	word ptr ds:[8D4Bh]	;@62AEA
	push	word ptr ds:[8D49h]	;@62AEE
	call	far ptr PM_0C20D_488	;@62AF2
	jmp	@@65	;@62AF7
	mov	al, byte ptr ds:[8D49h]	;@62AFA
	push	ax	;@62AFD
	push	cs	;@62AFE
	call	EMIT_CODE_BYTE_O142	;@62AFF
	jmp	@@65	;@62B02
	cmp	word ptr ds:[8D49h], 3	;@62B05
	jne	@@5	;@62B0A
	mov	al, 0CCh	;@62B0C
	push	ax	;@62B0E
	push	cs	;@62B0F
	call	EMIT_CODE_BYTE_O142	;@62B10
	jmp	@@65	;@62B13
@@5:	mov	al, 0CDh	;@62B16
	push	ax	;@62B18
	push	cs	;@62B19
	call	EMIT_CODE_BYTE_O142	;@62B1A
	mov	al, byte ptr ds:[8D49h]	;@62B1D
	push	ax	;@62B20
	push	cs	;@62B21
	call	EMIT_CODE_BYTE_O142	;@62B22
	jmp	@@65	;@62B25
	cmp	word ptr ds:[8D4Dh], 4	;@62B28
	jne	@@8	;@62B2D
	cmp	di, 70h	;@62B2F
	jne	@@6	;@62B32
	mov	al, 0E4h	;@62B34
	jmp	short @@7	;@62B36
@@6:	mov	al, 0E5h	;@62B38
@@7:	push	ax	;@62B3A
	push	cs	;@62B3B
	call	EMIT_CODE_BYTE_O142	;@62B3C
	mov	al, byte ptr ds:[8D52h]	;@62B3F
	push	ax	;@62B42
	push	cs	;@62B43
	call	EMIT_CODE_BYTE_O142	;@62B44
	jmp	@@65	;@62B47
@@8:	cmp	di, 70h	;@62B4A
	jne	@@9	;@62B4D
	mov	al, 0ECh	;@62B4F
	jmp	short @@10	;@62B51
@@9:	mov	al, 0EDh	;@62B53
@@10:	push	ax	;@62B55
	push	cs	;@62B56
	call	EMIT_CODE_BYTE_O142	;@62B57
	jmp	@@65	;@62B5A
	cmp	word ptr ds:[8D44h], 1	;@62B5D
	je	@@13	;@62B62
	cmp	di, 6Eh	;@62B64
	jne	@@11	;@62B67
	mov	al, 0E6h	;@62B69
	jmp	short @@12	;@62B6B
@@11:	mov	al, 0E7h	;@62B6D
@@12:	push	ax	;@62B6F
	push	cs	;@62B70
	call	EMIT_CODE_BYTE_O142	;@62B71
	mov	al, byte ptr ds:[8D49h]	;@62B74
	push	ax	;@62B77
	push	cs	;@62B78
	call	EMIT_CODE_BYTE_O142	;@62B79
	jmp	@@65	;@62B7C
@@13:	cmp	di, 6Eh	;@62B7F
	jne	@@14	;@62B82
	mov	al, 0EEh	;@62B84
	jmp	short @@15	;@62B86
@@14:	mov	al, 0EFh	;@62B88
@@15:	push	ax	;@62B8A
	push	cs	;@62B8B
	call	EMIT_CODE_BYTE_O142	;@62B8C
	jmp	@@65	;@62B8F
	mov	al, byte ptr [bp-7]	;@62B92
	cbw	;@62B95
	sub	ax, 0Ch	;@62B96
	mov	bx, ax	;@62B99
	cmp	bx, 3	;@62B9B
	ja	@@16	;@62B9E
	shl	bx, 1	;@62BA0
	jmp	word ptr cs:[bx+0CA3h]	;@62BA2
	mov	ax, 5507h	;@62BA7
	push	ax	;@62BAA
	push	cs	;@62BAB
	call	ADD_NAMED_FIXUP_O142	;@62BAC
	mov	al, 9Bh	;@62BAF
	push	ax	;@62BB1
	push	cs	;@62BB2
	call	EMIT_CODE_BYTE_O142	;@62BB3
	mov	ax, 550Eh	;@62BB6
	push	ax	;@62BB9
	push	cs	;@62BBA
	call	ADD_NAMED_FIXUP_O142	;@62BBB
	mov	al, 3Eh	;@62BBE
	jmp	short @@17	;@62BC0
	mov	ax, 5515h	;@62BC2
	push	ax	;@62BC5
	push	cs	;@62BC6
	call	ADD_NAMED_FIXUP_O142	;@62BC7
	mov	al, 9Bh	;@62BCA
	push	ax	;@62BCC
	push	cs	;@62BCD
	call	EMIT_CODE_BYTE_O142	;@62BCE
	mov	al, 26h	;@62BD1
	jmp	short @@17	;@62BD3
	mov	ax, 551Ch	;@62BD5
	push	ax	;@62BD8
	push	cs	;@62BD9
	call	ADD_NAMED_FIXUP_O142	;@62BDA
	mov	al, 9Bh	;@62BDD
	push	ax	;@62BDF
	push	cs	;@62BE0
	call	EMIT_CODE_BYTE_O142	;@62BE1
	mov	ax, 5523h	;@62BE4
	push	ax	;@62BE7
	push	cs	;@62BE8
	call	ADD_NAMED_FIXUP_O142	;@62BE9
	mov	al, 36h	;@62BEC
	jmp	short @@17	;@62BEE
	mov	ax, 552Ah	;@62BF0
	push	ax	;@62BF3
	push	cs	;@62BF4
	call	ADD_NAMED_FIXUP_O142	;@62BF5
	mov	al, 9Bh	;@62BF8
	push	ax	;@62BFA
	push	cs	;@62BFB
	call	EMIT_CODE_BYTE_O142	;@62BFC
	mov	ax, 5531h	;@62BFF
	push	ax	;@62C02
	push	cs	;@62C03
	call	ADD_NAMED_FIXUP_O142	;@62C04
	mov	al, 2Eh	;@62C07
	jmp	short @@17	;@62C09
@@16:	mov	ax, 5538h	;@62C0B
	push	ax	;@62C0E
	push	cs	;@62C0F
	call	ADD_NAMED_FIXUP_O142	;@62C10
	mov	al, 9Bh	;@62C13
@@17:	push	ax	;@62C15
	push	cs	;@62C16
	call	EMIT_CODE_BYTE_O142	;@62C17
	cmp	word ptr ds:[8D44h], 0	;@62C1A
	jne	@@18	;@62C1F
	push	word ptr [si+0Dh]	;@62C21
	push	cs	;@62C24
	call	EMIT_CODE_WORD_O142	;@62C25
	jmp	@@65	;@62C28
@@18:	cmp	word ptr ds:[8D44h], 1	;@62C2B
	jne	@@20	;@62C30
	cmp	word ptr ds:[8D4Dh], 1	;@62C32
	jne	@@19	;@62C37
	mov	al, byte ptr ds:[8D48h]	;@62C39
	cbw	;@62C3C
	mov	cl, 8	;@62C3D
	shl	ax, cl	;@62C3F
	mov	dx, word ptr [si+0Dh]	;@62C41
	sub	dx, 100h	;@62C44
	add	dx, ax	;@62C48
	push	dx	;@62C4A
	push	cs	;@62C4B
	call	EMIT_CODE_WORD_O142	;@62C4C
	jmp	@@65	;@62C4F
@@19:	mov	al, byte ptr ds:[8D48h]	;@62C52
	cbw	;@62C55
	mov	cl, 8	;@62C56
	shl	ax, cl	;@62C58
	mov	dx, word ptr [si+0Fh]	;@62C5A
	add	dx, ax	;@62C5D
	push	dx	;@62C5F
	push	cs	;@62C60
	call	EMIT_CODE_WORD_O142	;@62C61
	jmp	@@65	;@62C64
@@20:	mov	al, byte ptr [si+11h]	;@62C67
	push	ax	;@62C6A
	push	cs	;@62C6B
	call	EMIT_CODE_BYTE_O142	;@62C6C
	mov	ax, 8D44h	;@62C6F
	push	ax	;@62C72
	mov	ax, word ptr [si+11h]	;@62C73
	mov	cl, 8	;@62C76
	shr	ax, cl	;@62C78
	push	ax	;@62C7A
	call	EMIT_MODRM	;@62C7B
	jmp	@@65	;@62C7E
	mov	ax, 553Fh	;@62C81
	push	ax	;@62C84
	push	cs	;@62C85
	call	ADD_NAMED_FIXUP_O142	;@62C86
	mov	ax, 9B90h	;@62C89
	push	ax	;@62C8C
	push	cs	;@62C8D
	call	EMIT_CODE_WORD_O142	;@62C8E
	jmp	@@65	;@62C91
	push	word ptr ds:[8D52h]	;@62C94
	push	cs	;@62C98
	call	EMIT_CODE_WORD_O142	;@62C99
	mov	al, 0	;@62C9C
	push	ax	;@62C9E
	push	cs	;@62C9F
	call	EMIT_CODE_BYTE_O142	;@62CA0
	jmp	@@65	;@62CA3
	mov	al, 0FEh	;@62CA6
	push	ax	;@62CA8
	push	cs	;@62CA9
	call	EMIT_CODE_BYTE_O142	;@62CAA
	mov	ax, 8D44h	;@62CAD
	push	ax	;@62CB0
	mov	ax, 8	;@62CB1
	push	ax	;@62CB4
	call	EMIT_MODRM	;@62CB5
	jmp	@@65	;@62CB8
	cmp	word ptr ds:[8D44h], 1	;@62CBB
	jne	@@21	;@62CC0
	mov	al, byte ptr ds:[8D48h]	;@62CC2
	push	ax	;@62CC5
	call	REGISTER_ENCODING	;@62CC6
	add	al, 48h	;@62CC9
	push	ax	;@62CCB
	push	cs	;@62CCC
	call	EMIT_CODE_BYTE_O142	;@62CCD
	jmp	@@65	;@62CD0
@@21:	mov	al, 0FFh	;@62CD3
	push	ax	;@62CD5
	push	cs	;@62CD6
	call	EMIT_CODE_BYTE_O142	;@62CD7
	mov	ax, 8D44h	;@62CDA
	push	ax	;@62CDD
	mov	ax, 8	;@62CDE
	push	ax	;@62CE1
	call	EMIT_MODRM	;@62CE2
	jmp	@@65	;@62CE5
	mov	al, 0FEh	;@62CE8
	push	ax	;@62CEA
	push	cs	;@62CEB
	call	EMIT_CODE_BYTE_O142	;@62CEC
	mov	ax, 8D44h	;@62CEF
	push	ax	;@62CF2
	xor	ax, ax	;@62CF3
	push	ax	;@62CF5
	call	EMIT_MODRM	;@62CF6
	jmp	@@65	;@62CF9
	cmp	word ptr ds:[8D44h], 1	;@62CFC
	jne	@@22	;@62D01
	mov	al, byte ptr ds:[8D48h]	;@62D03
	push	ax	;@62D06
	call	REGISTER_ENCODING	;@62D07
	add	al, 40h	;@62D0A
	push	ax	;@62D0C
	push	cs	;@62D0D
	call	EMIT_CODE_BYTE_O142	;@62D0E
	jmp	@@65	;@62D11
@@22:	mov	al, 0FFh	;@62D14
	push	ax	;@62D16
	push	cs	;@62D17
	call	EMIT_CODE_BYTE_O142	;@62D18
	mov	ax, 8D44h	;@62D1B
	push	ax	;@62D1E
	xor	ax, ax	;@62D1F
	push	ax	;@62D21
	call	EMIT_MODRM	;@62D22
	jmp	@@65	;@62D25
	cmp	word ptr ds:[8D44h], 1	;@62D28
	jne	@@24	;@62D2D
	cmp	byte ptr ds:[8D48h], 0Ch	;@62D2F
	jl	@@23	;@62D34
	cmp	byte ptr ds:[8D48h], 0Fh	;@62D36
	jg	@@23	;@62D3B
	mov	al, byte ptr ds:[8D48h]	;@62D3D
	push	ax	;@62D40
	call	SEGMENT_PREFIX_OFFSET	;@62D41
	add	al, 7	;@62D44
	push	ax	;@62D46
	push	cs	;@62D47
	call	EMIT_CODE_BYTE_O142	;@62D48
	jmp	@@65	;@62D4B
@@23:	mov	al, byte ptr ds:[8D48h]	;@62D4E
	push	ax	;@62D51
	call	REGISTER_ENCODING	;@62D52
	add	al, 58h	;@62D55
	push	ax	;@62D57
	push	cs	;@62D58
	call	EMIT_CODE_BYTE_O142	;@62D59
	jmp	@@65	;@62D5C
@@24:	mov	al, 8Fh	;@62D5F
	push	ax	;@62D61
	push	cs	;@62D62
	call	EMIT_CODE_BYTE_O142	;@62D63
	mov	ax, 8D44h	;@62D66
	push	ax	;@62D69
	xor	ax, ax	;@62D6A
	push	ax	;@62D6C
	call	EMIT_MODRM	;@62D6D
	jmp	@@65	;@62D70
	cmp	word ptr ds:[8D44h], 1	;@62D73
	jne	@@26	;@62D78
	cmp	byte ptr ds:[8D48h], 0Ch	;@62D7A
	jl	@@25	;@62D7F
	cmp	byte ptr ds:[8D48h], 0Fh	;@62D81
	jg	@@25	;@62D86
	mov	al, byte ptr ds:[8D48h]	;@62D88
	push	ax	;@62D8B
	call	SEGMENT_PREFIX_OFFSET	;@62D8C
	add	al, 6	;@62D8F
	push	ax	;@62D91
	push	cs	;@62D92
	call	EMIT_CODE_BYTE_O142	;@62D93
	jmp	@@65	;@62D96
@@25:	mov	al, byte ptr ds:[8D48h]	;@62D99
	push	ax	;@62D9C
	call	REGISTER_ENCODING	;@62D9D
	add	al, 50h	;@62DA0
	push	ax	;@62DA2
	push	cs	;@62DA3
	call	EMIT_CODE_BYTE_O142	;@62DA4
	jmp	@@65	;@62DA7
@@26:	cmp	word ptr ds:[8D44h], 4	;@62DAA
	jne	@@28	;@62DAF
	mov	ax, word ptr ds:[8D49h]	;@62DB1
	mov	word ptr [bp-4], ax	;@62DB4
	cmp	word ptr [bp-4], 7Fh	;@62DB7
	jg	@@27	;@62DBB
	cmp	word ptr [bp-4], -80h	;@62DBD
	jl	@@27	;@62DC1
	mov	al, 6Ah	;@62DC3
	push	ax	;@62DC5
	push	cs	;@62DC6
	call	EMIT_CODE_BYTE_O142	;@62DC7
	mov	al, byte ptr [bp-4]	;@62DCA
	and	al, 0FFh	;@62DCD
	push	ax	;@62DCF
	push	cs	;@62DD0
	call	EMIT_CODE_BYTE_O142	;@62DD1
	jmp	@@65	;@62DD4
@@27:	mov	al, 68h	;@62DD7
	push	ax	;@62DD9
	push	cs	;@62DDA
	call	EMIT_CODE_BYTE_O142	;@62DDB
	push	word ptr [bp-4]	;@62DDE
	push	cs	;@62DE1
	call	EMIT_CODE_WORD_O142	;@62DE2
	jmp	@@65	;@62DE5
@@28:	cmp	word ptr ds:[8D44h], 2	;@62DE8
	je	@@29	;@62DED
	cmp	word ptr ds:[8D44h], 3	;@62DEF
	jne	@@30	;@62DF4
@@29:	mov	al, 68h	;@62DF6
	push	ax	;@62DF8
	push	cs	;@62DF9
	call	EMIT_CODE_BYTE_O142	;@62DFA
	mov	ax, 8D4Dh	;@62DFD
	push	ds	;@62E00
	push	ax	;@62E01
	mov	ax, 8D44h	;@62E02
	push	ds	;@62E05
	push	ax	;@62E06
	mov	cx, 9	;@62E07
	call	far ptr PM_BCC_RUNTIME_COPY	;@62E0A
	xor	ax, ax	;@62E0F
	push	ax	;@62E11
	call	EMIT_IMMEDIATE_OPERAND	;@62E12
	jmp	@@65	;@62E15
@@30:	mov	al, 0FFh	;@62E18
	push	ax	;@62E1A
	push	cs	;@62E1B
	call	EMIT_CODE_BYTE_O142	;@62E1C
	mov	ax, 8D44h	;@62E1F
	push	ax	;@62E22
	mov	ax, 30h	;@62E23
	push	ax	;@62E26
	call	EMIT_MODRM	;@62E27
	jmp	@@65	;@62E2A
	mov	ax, 8D44h	;@62E2D
	push	ax	;@62E30
	push	word ptr [si+0Fh]	;@62E31
	call	EMIT_MODRM	;@62E34
	jmp	@@65	;@62E37
	mov	ax, 8D4Dh	;@62E3A
	push	ax	;@62E3D
	push	word ptr [si+0Fh]	;@62E3E
	call	EMIT_MODRM	;@62E41
	jmp	@@65	;@62E44
	cmp	word ptr ds:[8D44h], 4	;@62E47
	jne	@@32	;@62E4C
	mov	ax, word ptr ds:[8D49h]	;@62E4E
	mov	word ptr [bp-4], ax	;@62E51
	cmp	word ptr [bp-4], 7Fh	;@62E54
	jg	@@31	;@62E58
	cmp	word ptr [bp-4], -80h	;@62E5A
	jl	@@31	;@62E5E
	mov	al, 6Bh	;@62E60
	push	ax	;@62E62
	push	cs	;@62E63
	call	EMIT_CODE_BYTE_O142	;@62E64
	mov	al, 0C0h	;@62E67
	push	ax	;@62E69
	push	cs	;@62E6A
	call	EMIT_CODE_BYTE_O142	;@62E6B
	mov	al, byte ptr [bp-4]	;@62E6E
	and	al, 0FFh	;@62E71
	push	ax	;@62E73
	push	cs	;@62E74
	call	EMIT_CODE_BYTE_O142	;@62E75
	jmp	@@65	;@62E78
@@31:	mov	al, 69h	;@62E7B
	push	ax	;@62E7D
	push	cs	;@62E7E
	call	EMIT_CODE_BYTE_O142	;@62E7F
	mov	al, 0C0h	;@62E82
	push	ax	;@62E84
	push	cs	;@62E85
	call	EMIT_CODE_BYTE_O142	;@62E86
	push	word ptr [bp-4]	;@62E89
	push	cs	;@62E8C
	call	EMIT_CODE_WORD_O142	;@62E8D
	jmp	@@65	;@62E90
@@32:	mov	al, 0F7h	;@62E93
	push	ax	;@62E95
	push	cs	;@62E96
	call	EMIT_CODE_BYTE_O142	;@62E97
	mov	ax, 8D4Dh	;@62E9A
	push	ax	;@62E9D
	push	word ptr [si+0Fh]	;@62E9E
	call	EMIT_MODRM	;@62EA1
	jmp	@@65	;@62EA4
	cmp	word ptr ds:[8D4Dh], 4	;@62EA7
	jne	@@35	;@62EAC
	cmp	word ptr ds:[8D44h], 1	;@62EAE
	jne	@@33	;@62EB3
	mov	al, byte ptr ds:[8D48h]	;@62EB5
	push	ax	;@62EB8
	call	REGISTER_ENCODING	;@62EB9
	add	al, 0B0h	;@62EBC
	push	ax	;@62EBE
	push	cs	;@62EBF
	call	EMIT_CODE_BYTE_O142	;@62EC0
	jmp	short @@34	;@62EC3
@@33:	mov	al, 0C6h	;@62EC5
	push	ax	;@62EC7
	push	cs	;@62EC8
	call	EMIT_CODE_BYTE_O142	;@62EC9
	mov	ax, 8D44h	;@62ECC
	push	ax	;@62ECF
	xor	ax, ax	;@62ED0
	push	ax	;@62ED2
	call	EMIT_MODRM	;@62ED3
@@34:	xor	ax, ax	;@62ED6
	push	ax	;@62ED8
	call	EMIT_IMMEDIATE_OPERAND	;@62ED9
	jmp	@@65	;@62EDC
@@35:	mov	word ptr [bp-4], 88h	;@62EDF
	cmp	word ptr ds:[8D44h], 1	;@62EE4
	jne	@@38	;@62EE9
	cmp	word ptr ds:[8D4Dh], 1	;@62EEB
	jne	@@36	;@62EF0
	cmp	byte ptr ds:[8D51h], 0Ch	;@62EF2
	jl	@@36	;@62EF7
	cmp	byte ptr ds:[8D51h], 0Fh	;@62EF9
	jg	@@36	;@62EFE
	mov	al, 8Ch	;@62F00
	push	ax	;@62F02
	push	cs	;@62F03
	call	EMIT_CODE_BYTE_O142	;@62F04
	mov	ax, 8D44h	;@62F07
	push	ax	;@62F0A
	mov	al, byte ptr ds:[8D51h]	;@62F0B
	push	ax	;@62F0E
	call	SEGMENT_PREFIX_OFFSET	;@62F0F
	push	ax	;@62F12
	call	EMIT_MODRM	;@62F13
	jmp	@@65	;@62F16
@@36:	cmp	byte ptr ds:[8D48h], 0	;@62F19
	jne	@@37	;@62F1E
	cmp	word ptr ds:[8D4Dh], 1	;@62F20
	je	@@37	;@62F25
	cmp	byte ptr ds:[8D51h], 0FFh	;@62F27
	jne	@@37	;@62F2C
	cmp	byte ptr ds:[8D50h], 0FFh	;@62F2E
	jne	@@37	;@62F33
	mov	ax, 8D4Dh	;@62F35
	push	ax	;@62F38
	mov	ax, 9Ah	;@62F39
	push	ax	;@62F3C
	call	EMIT_MODRM	;@62F3D
	jmp	@@65	;@62F40
@@37:	add	word ptr [bp-4], 2	;@62F43
	mov	al, byte ptr ds:[8D48h]	;@62F47
	push	ax	;@62F4A
	call	REGISTER_ENCODING	;@62F4B
	shl	ax, 1	;@62F4E
	shl	ax, 1	;@62F50
	shl	ax, 1	;@62F52
	mov	word ptr [bp-6], ax	;@62F54
	jmp	short @@40	;@62F57
@@38:	cmp	byte ptr ds:[8D51h], 0	;@62F59
	jne	@@39	;@62F5E
	cmp	byte ptr ds:[8D48h], 0FFh	;@62F60
	jne	@@39	;@62F65
	cmp	byte ptr ds:[8D47h], 0FFh	;@62F67
	jne	@@39	;@62F6C
	mov	ax, 8D44h	;@62F6E
	push	ax	;@62F71
	mov	ax, 9Ch	;@62F72
	push	ax	;@62F75
	call	EMIT_MODRM	;@62F76
	jmp	@@65	;@62F79
@@39:	mov	al, byte ptr ds:[8D51h]	;@62F7C
	push	ax	;@62F7F
	call	REGISTER_ENCODING	;@62F80
	shl	ax, 1	;@62F83
	shl	ax, 1	;@62F85
	shl	ax, 1	;@62F87
	mov	word ptr [bp-6], ax	;@62F89
	mov	ax, 8D4Dh	;@62F8C
	push	ds	;@62F8F
	push	ax	;@62F90
	mov	ax, 8D44h	;@62F91
	push	ds	;@62F94
	push	ax	;@62F95
	mov	cx, 9	;@62F96
	call	far ptr PM_BCC_RUNTIME_COPY	;@62F99
@@40:	mov	al, byte ptr [bp-4]	;@62F9E
	push	ax	;@62FA1
	push	cs	;@62FA2
	call	EMIT_CODE_BYTE_O142	;@62FA3
	mov	ax, 8D4Dh	;@62FA6
	push	ax	;@62FA9
	push	word ptr [bp-6]	;@62FAA
	call	EMIT_MODRM	;@62FAD
	jmp	@@65	;@62FB0
	cmp	word ptr ds:[8D4Dh], 4	;@62FB3
	je	@@41	;@62FB8
	cmp	word ptr ds:[8D4Dh], 2	;@62FBA
	je	@@41	;@62FBF
	cmp	word ptr ds:[8D4Dh], 3	;@62FC1
	jne	@@44	;@62FC6
@@41:	cmp	word ptr ds:[8D44h], 1	;@62FC8
	jne	@@42	;@62FCD
	mov	al, byte ptr ds:[8D48h]	;@62FCF
	push	ax	;@62FD2
	call	REGISTER_ENCODING	;@62FD3
	add	ax, 0B8h	;@62FD6
	mov	word ptr [bp-4], ax	;@62FD9
	mov	al, byte ptr [bp-4]	;@62FDC
	push	ax	;@62FDF
	push	cs	;@62FE0
	call	EMIT_CODE_BYTE_O142	;@62FE1
	jmp	short @@43	;@62FE4
@@42:	mov	al, 0C7h	;@62FE6
	push	ax	;@62FE8
	push	cs	;@62FE9
	call	EMIT_CODE_BYTE_O142	;@62FEA
	mov	ax, 8D44h	;@62FED
	push	ax	;@62FF0
	xor	ax, ax	;@62FF1
	push	ax	;@62FF3
	call	EMIT_MODRM	;@62FF4
@@43:	mov	ax, 1	;@62FF7
	push	ax	;@62FFA
	call	EMIT_IMMEDIATE_OPERAND	;@62FFB
	jmp	@@65	;@62FFE
@@44:	mov	word ptr [bp-4], 89h	;@63001
	cmp	word ptr ds:[8D44h], 1	;@63006
	je	@@45	;@6300B
	jmp	@@49	;@6300D
@@45:	cmp	byte ptr ds:[8D48h], 0Ch	;@63010
	jl	@@46	;@63015
	cmp	byte ptr ds:[8D48h], 0Fh	;@63017
	jg	@@46	;@6301C
	mov	al, 8Eh	;@6301E
	push	ax	;@63020
	push	cs	;@63021
	call	EMIT_CODE_BYTE_O142	;@63022
	mov	ax, 8D4Dh	;@63025
	push	ax	;@63028
	mov	al, byte ptr ds:[8D48h]	;@63029
	push	ax	;@6302C
	call	SEGMENT_PREFIX_OFFSET	;@6302D
	push	ax	;@63030
	call	EMIT_MODRM	;@63031
	jmp	@@65	;@63034
@@46:	cmp	word ptr ds:[8D4Dh], 1	;@63037
	jne	@@47	;@6303C
	cmp	byte ptr ds:[8D51h], 0Ch	;@6303E
	jl	@@47	;@63043
	cmp	byte ptr ds:[8D51h], 0Fh	;@63045
	jg	@@47	;@6304A
	mov	al, 8Ch	;@6304C
	push	ax	;@6304E
	push	cs	;@6304F
	call	EMIT_CODE_BYTE_O142	;@63050
	mov	ax, 8D44h	;@63053
	push	ax	;@63056
	mov	al, byte ptr ds:[8D51h]	;@63057
	push	ax	;@6305A
	call	SEGMENT_PREFIX_OFFSET	;@6305B
	push	ax	;@6305E
	call	EMIT_MODRM	;@6305F
	jmp	@@65	;@63062
@@47:	cmp	byte ptr ds:[8D48h], 0	;@63065
	jne	@@48	;@6306A
	cmp	word ptr ds:[8D4Dh], 1	;@6306C
	je	@@48	;@63071
	cmp	byte ptr ds:[8D51h], 0FFh	;@63073
	jne	@@48	;@63078
	cmp	byte ptr ds:[8D50h], 0FFh	;@6307A
	jne	@@48	;@6307F
	mov	ax, 8D4Dh	;@63081
	push	ax	;@63084
	mov	ax, 9Bh	;@63085
	push	ax	;@63088
	call	EMIT_MODRM	;@63089
	jmp	@@65	;@6308C
@@48:	add	word ptr [bp-4], 2	;@6308F
	mov	al, byte ptr ds:[8D48h]	;@63093
	push	ax	;@63096
	call	REGISTER_ENCODING	;@63097
	shl	ax, 1	;@6309A
	shl	ax, 1	;@6309C
	shl	ax, 1	;@6309E
	mov	word ptr [bp-6], ax	;@630A0
	jmp	short @@52	;@630A3
@@49:	cmp	byte ptr ds:[8D51h], 0Ch	;@630A5
	jl	@@50	;@630AA
	cmp	byte ptr ds:[8D51h], 0Fh	;@630AC
	jg	@@50	;@630B1
	mov	al, 8Ch	;@630B3
	push	ax	;@630B5
	push	cs	;@630B6
	call	EMIT_CODE_BYTE_O142	;@630B7
	mov	ax, 8D44h	;@630BA
	push	ax	;@630BD
	mov	al, byte ptr ds:[8D51h]	;@630BE
	push	ax	;@630C1
	call	SEGMENT_PREFIX_OFFSET	;@630C2
	push	ax	;@630C5
	call	EMIT_MODRM	;@630C6
	jmp	@@65	;@630C9
@@50:	cmp	byte ptr ds:[8D51h], 0	;@630CC
	jne	@@51	;@630D1
	cmp	byte ptr ds:[8D48h], 0FFh	;@630D3
	jne	@@51	;@630D8
	cmp	byte ptr ds:[8D47h], 0FFh	;@630DA
	jne	@@51	;@630DF
	mov	ax, 8D44h	;@630E1
	push	ax	;@630E4
	mov	ax, 9Dh	;@630E5
	push	ax	;@630E8
	call	EMIT_MODRM	;@630E9
	jmp	@@65	;@630EC
@@51:	mov	al, byte ptr ds:[8D51h]	;@630EF
	push	ax	;@630F2
	call	REGISTER_ENCODING	;@630F3
	shl	ax, 1	;@630F6
	shl	ax, 1	;@630F8
	shl	ax, 1	;@630FA
	mov	word ptr [bp-6], ax	;@630FC
	mov	ax, 8D4Dh	;@630FF
	push	ds	;@63102
	push	ax	;@63103
	mov	ax, 8D44h	;@63104
	push	ds	;@63107
	push	ax	;@63108
	mov	cx, 9	;@63109
	call	far ptr PM_BCC_RUNTIME_COPY	;@6310C
@@52:	mov	al, byte ptr [bp-4]	;@63111
	push	ax	;@63114
	push	cs	;@63115
	call	EMIT_CODE_BYTE_O142	;@63116
	mov	ax, 8D4Dh	;@63119
	push	ax	;@6311C
	push	word ptr [bp-6]	;@6311D
	call	EMIT_MODRM	;@63120
	jmp	@@65	;@63123
	push	di	;@63126
	push	ds	;@63127
	push	si	;@63128
	call	ENCODE_IMMEDIATE_FORM	;@63129
	or	ax, ax	;@6312C
	je	@@53	;@6312E
	jmp	@@65	;@63130
@@53:	mov	al, byte ptr [si+0Fh]	;@63133
	push	ax	;@63136
	push	cs	;@63137
	call	EMIT_CODE_BYTE_O142	;@63138
	cmp	word ptr ds:[8D44h], 1	;@6313B
	jne	@@54	;@63140
	mov	ax, 8D4Dh	;@63142
	push	ax	;@63145
	mov	al, byte ptr ds:[8D48h]	;@63146
	push	ax	;@63149
	call	REGISTER_ENCODING	;@6314A
	shl	ax, 1	;@6314D
	shl	ax, 1	;@6314F
	shl	ax, 1	;@63151
	push	ax	;@63153
	call	EMIT_MODRM	;@63154
	jmp	@@65	;@63157
@@54:	mov	ax, 8D44h	;@6315A
	push	ax	;@6315D
	mov	al, byte ptr ds:[8D51h]	;@6315E
	push	ax	;@63161
	call	REGISTER_ENCODING	;@63162
	shl	ax, 1	;@63165
	shl	ax, 1	;@63167
	shl	ax, 1	;@63169
	push	ax	;@6316B
	call	EMIT_MODRM	;@6316C
	jmp	@@65	;@6316F
	push	di	;@63172
	push	ds	;@63173
	push	si	;@63174
	call	ENCODE_IMMEDIATE_FORM	;@63175
	or	ax, ax	;@63178
	je	@@55	;@6317A
	jmp	@@65	;@6317C
@@55:	mov	ax, word ptr [si+0Fh]	;@6317F
	mov	word ptr [bp-4], ax	;@63182
	cmp	word ptr ds:[8D44h], 1	;@63185
	jne	@@56	;@6318A
	mov	al, byte ptr [bp-4]	;@6318C
	add	al, 2	;@6318F
	push	ax	;@63191
	push	cs	;@63192
	call	EMIT_CODE_BYTE_O142	;@63193
	mov	ax, 8D4Dh	;@63196
	push	ax	;@63199
	mov	al, byte ptr ds:[8D48h]	;@6319A
	push	ax	;@6319D
	call	REGISTER_ENCODING	;@6319E
	shl	ax, 1	;@631A1
	shl	ax, 1	;@631A3
	shl	ax, 1	;@631A5
	push	ax	;@631A7
	call	EMIT_MODRM	;@631A8
	jmp	@@65	;@631AB
@@56:	mov	al, byte ptr [bp-4]	;@631AE
	push	ax	;@631B1
	push	cs	;@631B2
	call	EMIT_CODE_BYTE_O142	;@631B3
	mov	ax, 8D44h	;@631B6
	push	ax	;@631B9
	mov	al, byte ptr ds:[8D51h]	;@631BA
	push	ax	;@631BD
	call	REGISTER_ENCODING	;@631BE
	shl	ax, 1	;@631C1
	shl	ax, 1	;@631C3
	shl	ax, 1	;@631C5
	push	ax	;@631C7
	call	EMIT_MODRM	;@631C8
	jmp	@@65	;@631CB
	mov	ax, 8D4Dh	;@631CE
	push	ax	;@631D1
	mov	al, byte ptr ds:[8D48h]	;@631D2
	push	ax	;@631D5
	call	REGISTER_ENCODING	;@631D6
	shl	ax, 1	;@631D9
	shl	ax, 1	;@631DB
	shl	ax, 1	;@631DD
	push	ax	;@631DF
	call	EMIT_MODRM	;@631E0
	jmp	@@65	;@631E3
	cmp	word ptr ds:[8D4Dh], 4	;@631E6
	jne	@@57	;@631EB
	cmp	word ptr ds:[8D52h], 1	;@631ED
	je	@@57	;@631F2
	mov	word ptr [bp-4], 0C0h	;@631F4
	jmp	short @@58	;@631F9
@@57:	mov	word ptr [bp-4], 0D0h	;@631FB
	cmp	word ptr ds:[8D4Dh], 4	;@63200
	je	@@58	;@63205
	add	word ptr [bp-4], 2	;@63207
@@58:	mov	al, byte ptr [bp-4]	;@6320B
	add	al, byte ptr [si+0Fh]	;@6320E
	push	ax	;@63211
	push	cs	;@63212
	call	EMIT_CODE_BYTE_O142	;@63213
	mov	ax, 8D44h	;@63216
	push	ax	;@63219
	push	word ptr [si+11h]	;@6321A
	call	EMIT_MODRM	;@6321D
	cmp	word ptr ds:[8D4Dh], 4	;@63220
	je	@@59	;@63225
	jmp	@@65	;@63227
@@59:	cmp	word ptr ds:[8D52h], 1	;@6322A
	jne	@@60	;@6322F
	jmp	@@65	;@63231
@@60:	mov	al, byte ptr ds:[8D52h]	;@63234
	and	al, 0FFh	;@63237
	push	ax	;@63239
	push	cs	;@6323A
	call	EMIT_CODE_BYTE_O142	;@6323B
	jmp	@@65	;@6323E
	cmp	word ptr ds:[8D4Dh], 0	;@63241
	je	@@61	;@63246
	mov	al, byte ptr [si+0Fh]	;@63248
	push	ax	;@6324B
	push	cs	;@6324C
	call	EMIT_CODE_BYTE_O142	;@6324D
	push	word ptr ds:[8D52h]	;@63250
	push	cs	;@63254
	call	EMIT_CODE_WORD_O142	;@63255
	jmp	@@65	;@63258
@@61:	mov	al, byte ptr [si+11h]	;@6325B
	push	ax	;@6325E
	push	cs	;@6325F
	call	EMIT_CODE_BYTE_O142	;@63260
	jmp	@@65	;@63263
	cmp	word ptr ds:[8D44h], 1	;@63266
	jne	@@62	;@6326B
	mov	al, byte ptr ds:[8D48h]	;@6326D
	push	ax	;@63270
	call	REGISTER_ENCODING	;@63271
	add	al, 0D0h	;@63274
	push	ax	;@63276
	push	cs	;@63277
	call	EMIT_CODE_BYTE_O142	;@63278
	jmp	@@65	;@6327B
@@62:	mov	ax, 8D44h	;@6327E
	push	ax	;@63281
	push	word ptr [si+0Fh]	;@63282
	call	EMIT_MODRM	;@63285
	jmp	@@65	;@63288
	mov	ax, word ptr ds:[8D4Bh]	;@6328B
	mov	word ptr [bp-2], ax	;@6328E
	mov	al, 0E8h	;@63291
	push	ax	;@63293
	push	cs	;@63294
	call	EMIT_CODE_BYTE_O142	;@63295
	push	word ptr [bp-2]	;@63298
	call	ADD_NEAR_CALL_FIXUP	;@6329B
	xor	ax, ax	;@6329E
	push	ax	;@632A0
	push	cs	;@632A1
	call	EMIT_CODE_WORD_O142	;@632A2
	jmp	short @@65	;@632A5
	mov	ax, word ptr ds:[8D4Bh]	;@632A7
	mov	word ptr [bp-2], ax	;@632AA
	cmp	byte ptr ds:[170Fh], 0	;@632AD
	je	@@64	;@632B2
	cmp	word ptr [bp-2], 0	;@632B4
	je	@@63	;@632B8
	push	word ptr [bp-2]	;@632BA
	call	dword ptr ds:[836Ch]	;@632BD
	cmp	ax, 2	;@632C1
	je	@@63	;@632C4
	push	word ptr [bp-2]	;@632C6
	call	dword ptr ds:[8350h]	;@632C9
	cmp	ax, word ptr ds:[88F2h]	;@632CD
	je	@@64	;@632D1
@@63:	mov	al, 9Ah	;@632D3
	push	ax	;@632D5
	push	cs	;@632D6
	call	EMIT_CODE_BYTE_O142	;@632D7
	push	word ptr [bp-2]	;@632DA
	call	ADD_FAR_CALL_FIXUP	;@632DD
	xor	ax, ax	;@632E0
	push	ax	;@632E2
	push	cs	;@632E3
	call	EMIT_CODE_WORD_O142	;@632E4
	xor	ax, ax	;@632E7
	push	ax	;@632E9
	push	cs	;@632EA
	call	EMIT_CODE_WORD_O142	;@632EB
	jmp	short @@65	;@632EE
@@64:	mov	al, 0Eh	;@632F0
	push	ax	;@632F2
	push	cs	;@632F3
	call	EMIT_CODE_BYTE_O142	;@632F4
	mov	al, 0E8h	;@632F7
	push	ax	;@632F9
	push	cs	;@632FA
	call	EMIT_CODE_BYTE_O142	;@632FB
	push	word ptr [bp-2]	;@632FE
	call	ADD_NEAR_CALL_FIXUP	;@63301
	xor	ax, ax	;@63304
	push	ax	;@63306
	push	cs	;@63307
	call	EMIT_CODE_WORD_O142	;@63308
@@65:	pop	di	;@6330B
	pop	si	;@6330C
	mov	sp, bp	;@6330D
	pop	bp	;@6330F
	retf	2	;@63310
	db	52h, 5, 37h, 5, 80h, 5, 65h, 5	;@63313
	db	56h, 4, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh	;@6331B
	db	0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch
	db	9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh
	db	0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch
	db	9Bh, 0Ch, 9Bh, 0Ch, 2, 0Bh, 2, 0Bh, 2, 0Bh, 2, 0Bh, 22h, 5, 22h
	db	5, 22h, 5, 2, 0Bh, 2, 0Bh, 2, 0Bh, 2, 0Bh, 2, 0Bh, 2, 0Bh, 22h
	db	5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 2, 0Bh, 2, 0Bh, 0CAh
	db	7, 0D7h, 7, 22h, 5, 22h, 5, 22h, 5, 0CAh, 7, 0CAh, 7, 22h, 5, 22h
	db	5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 0CAh, 7, 0CAh, 7, 0CAh, 7, 0CAh
	db	7, 0CAh, 7, 0CAh, 7, 76h, 0Bh, 76h, 0Bh, 76h, 0Bh, 76h, 0Bh, 76h
	db	0Bh, 76h, 0Bh, 2, 0Bh, 2, 0Bh, 2, 0Bh, 2, 0Bh, 2, 0Bh, 2, 0Bh
	db	0BDh, 7, 0BDh, 7, 22h, 5, 0BDh, 7, 0BDh, 7, 76h, 0Bh, 76h, 0Bh
	db	11h, 6, 78h, 6, 8Ch, 6, 36h, 6, 4Bh, 6, 22h, 5, 22h, 5, 22h, 5
	db	22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5
	db	22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 9Bh, 0Ch, 0EDh
	db	4, 0EDh, 4, 0B8h, 4, 0B8h, 4, 95h, 4, 9Bh, 0Ch, 9Bh, 0Ch, 0F6h
	db	0Bh, 0F6h, 0Bh, 1Bh, 0Ch, 37h, 0Ch, 9Bh, 0Ch, 8Ah, 4, 60h, 4, 60h
	db	4, 9Bh, 0Ch, 9Bh, 0Ch, 0B8h, 6, 2, 0Bh, 2, 0Bh, 22h, 5, 22h, 5
	db	22h, 5, 0B6h, 0Ah, 0B6h, 0Ah, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h
	db	5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 22h, 5, 24h, 6, 9Bh
	db	0Ch, 3, 7, 5Eh, 0Bh, 5Eh, 0Bh, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 2
	db	0Bh, 37h, 8, 43h, 9, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 0D1h
	db	0Bh, 0D1h, 0Bh, 9Bh, 0Ch, 6Ah, 4, 7Ah, 4, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh
	db	0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch
	db	9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh
	db	0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch
	db	9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh
	db	0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch
	db	9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh
	db	0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 9Bh, 0Ch, 76h, 0Bh, 76h, 0Bh, 22h, 5
OPERAND_SEGMENT_OVERRIDE:	inc	bp	;@634C7
	push	bp	;@634C8
	mov	bp, sp	;@634C9
	push	si	;@634CB
	mov	si, word ptr [bp+4]	;@634CC
	cmp	word ptr [si], 5	;@634CF
	jne	@@1	;@634D2
	mov	al, byte ptr [si+2]	;@634D4
	jmp	short @@2	;@634D7
@@1:	mov	al, 0FFh	;@634D9
@@2:	pop	si	;@634DB
	pop	bp	;@634DC
	dec	bp	;@634DD
	ret	2	;@634DE
SEGMENT_PREFIX_OFFSET:	inc	bp	;@634E1
	push	bp	;@634E2
	mov	bp, sp	;@634E3
	mov	al, byte ptr [bp+4]	;@634E5
	cbw	;@634E8
	sub	ax, 0Ch	;@634E9
	mov	bx, ax	;@634EC
	cmp	bx, 3	;@634EE
	ja	@@1	;@634F1
	shl	bx, 1	;@634F3
	jmp	word ptr cs:[bx+0EA2h]	;@634F5
	xor	ax, ax	;@634FA
	jmp	short @@2	;@634FC
	mov	ax, 10h	;@634FE
	jmp	short @@2	;@63501
	mov	ax, 18h	;@63503
	jmp	short @@2	;@63506
	jmp	short @@1	;@63508
@@1:	mov	ax, 8	;@6350A
@@2:	pop	bp	;@6350D
	dec	bp	;@6350E
	ret	2	;@6350F
	db	8Ah, 0Eh, 93h, 0Eh, 98h, 0Eh, 8Eh, 0Eh	;@63512
ENCODE_IMMEDIATE_FORM:	inc	bp	;@6351A
	push	bp	;@6351B
	mov	bp, sp	;@6351C
	dec	sp	;@6351E
	dec	sp	;@6351F
	mov	ax, word ptr ds:[8D4Dh]	;@63520
	cmp	ax, 2	;@63523
	je	@@1	;@63526
	cmp	ax, 3	;@63528
	je	@@1	;@6352B
	cmp	ax, 4	;@6352D
	je	@@1	;@63530
	jmp	@@10	;@63532
@@1:	cmp	word ptr ds:[8D44h], 1	;@63535
	jne	@@3	;@6353A
	cmp	byte ptr ds:[8D48h], 0	;@6353C
	je	@@2	;@63541
	cmp	byte ptr ds:[8D48h], 0	;@63543
	jne	@@3	;@63548
@@2:	les	bx, dword ptr [bp+4]	;@6354A
	mov	al, byte ptr es:[bx+11h]	;@6354D
	push	ax	;@63551
	push	cs	;@63552
	call	EMIT_CODE_BYTE_O142	;@63553
	les	bx, dword ptr [bp+4]	;@63556
	mov	ax, word ptr es:[bx+0Fh]	;@63559
	and	ax, 1	;@6355D
	mov	word ptr [bp-2], ax	;@63560
	jmp	short @@9	;@63563
@@3:	mov	ax, word ptr ds:[8D52h]	;@63565
	and	ax, 0FF80h	;@63568
	mov	word ptr [bp-2], ax	;@6356B
	cmp	word ptr ds:[8D4Dh], 4	;@6356E
	jne	@@5	;@63573
	les	bx, dword ptr [bp+4]	;@63575
	mov	ax, word ptr es:[bx+3]	;@63578
	and	ax, 8000h	;@6357C
	or	ax, 0	;@6357F
	je	@@5	;@63582
	cmp	word ptr [bp-2], 0	;@63584
	je	@@4	;@63588
	cmp	word ptr [bp-2], -80h	;@6358A
	jne	@@5	;@6358E
@@4:	mov	word ptr [bp-2], 2	;@63590
	jmp	short @@6	;@63595
@@5:	mov	word ptr [bp-2], 0	;@63597
@@6:	les	bx, dword ptr [bp+4]	;@6359C
	mov	ax, word ptr es:[bx+0Fh]	;@6359F
	and	ax, 1	;@635A3
	mov	dx, word ptr [bp-2]	;@635A6
	add	dx, ax	;@635A9
	mov	word ptr [bp-2], dx	;@635AB
	cmp	word ptr [bp+8], 85h	;@635AE
	jl	@@7	;@635B3
	mov	al, byte ptr [bp-2]	;@635B5
	add	al, 0F6h	;@635B8
	push	ax	;@635BA
	push	cs	;@635BB
	call	EMIT_CODE_BYTE_O142	;@635BC
	mov	ax, 8D44h	;@635BF
	push	ax	;@635C2
	xor	ax, ax	;@635C3
	jmp	short @@8	;@635C5
@@7:	mov	al, byte ptr [bp-2]	;@635C7
	add	al, 80h	;@635CA
	push	ax	;@635CC
	push	cs	;@635CD
	call	EMIT_CODE_BYTE_O142	;@635CE
	mov	ax, 8D44h	;@635D1
	push	ax	;@635D4
	les	bx, dword ptr [bp+4]	;@635D5
	mov	ax, word ptr es:[bx+0Fh]	;@635D8
	and	ax, 0FFFEh	;@635DC
@@8:	push	ax	;@635DF
	call	EMIT_MODRM	;@635E0
@@9:	push	word ptr [bp-2]	;@635E3
	call	EMIT_IMMEDIATE_OPERAND	;@635E6
	mov	ax, 1	;@635E9
	jmp	short @@11	;@635EC
@@10:	xor	ax, ax	;@635EE
@@11:	mov	sp, bp	;@635F0
	pop	bp	;@635F2
	dec	bp	;@635F3
	ret	6	;@635F4
EMIT_IMMEDIATE_OPERAND:	inc	bp	;@635F7
	push	bp	;@635F8
	mov	bp, sp	;@635F9
	mov	ax, word ptr ds:[8D4Dh]	;@635FB
	cmp	ax, 2	;@635FE
	je	@@2	;@63601
	cmp	ax, 4	;@63603
	je	@@1	;@63606
	cmp	ax, 5	;@63608
	je	@@3	;@6360B
	jmp	short @@5	;@6360D
@@1:	mov	al, byte ptr ds:[8D52h]	;@6360F
	and	al, 0FFh	;@63612
	push	ax	;@63614
	push	cs	;@63615
	call	EMIT_CODE_BYTE_O142	;@63616
	cmp	word ptr [bp+4], 1	;@63619
	jne	@@7	;@6361D
	mov	ax, word ptr ds:[8D52h]	;@6361F
	mov	cl, 8	;@63622
	sar	ax, cl	;@63624
	push	ax	;@63626
	push	cs	;@63627
	call	EMIT_CODE_BYTE_O142	;@63628
	jmp	short @@7	;@6362B
@@2:	push	word ptr ds:[8D54h]	;@6362D
	call	ADD_OFFSET_FIXUP	;@63631
	push	word ptr ds:[8D52h]	;@63634
	jmp	short @@6	;@63638
@@3:	cmp	word ptr ds:[8D54h], 0	;@6363A
	je	@@4	;@6363F
	push	word ptr ds:[8D54h]	;@63641
	call	ADD_OFFSET_FIXUP	;@63645
@@4:	push	word ptr ds:[8D52h]	;@63648
	jmp	short @@6	;@6364C
@@5:	push	word ptr ds:[8D54h]	;@6364E
	call	ADD_FIXUP_KIND_3	;@63652
	xor	ax, ax	;@63655
	push	ax	;@63657
@@6:	push	cs	;@63658
	call	EMIT_CODE_WORD_O142	;@63659
@@7:	pop	bp	;@6365C
	dec	bp	;@6365D
	ret	2	;@6365E
EMIT_MODRM:	inc	bp	;@63661
	push	bp	;@63662
	mov	bp, sp	;@63663
	push	si	;@63665
	push	di	;@63666
	mov	si, word ptr [bp+6]	;@63667
	cmp	word ptr [si], 1	;@6366A
	jne	@@1	;@6366D
	mov	al, byte ptr [si+4]	;@6366F
	push	ax	;@63672
	call	REGISTER_ENCODING	;@63673
	add	al, byte ptr [bp+4]	;@63676
	add	al, 0C0h	;@63679
	jmp	@@14	;@6367B
@@1:	cmp	byte ptr [si+4], 0FFh	;@6367E
	jne	@@2	;@63682
	cmp	byte ptr [si+3], 0FFh	;@63684
	jne	@@2	;@63688
	add	word ptr [bp+4], 6	;@6368A
	mov	di, 80h	;@6368E
	jmp	short @@11	;@63691
@@2:	cmp	word ptr [si+7], 0	;@63693
	jne	@@3	;@63697
	cmp	word ptr [si+5], 7Fh	;@63699
	jg	@@3	;@6369D
	cmp	word ptr [si+5], -80h	;@6369F
	jge	@@4	;@636A3
@@3:	mov	di, 80h	;@636A5
	jmp	short @@7	;@636A8
@@4:	cmp	word ptr [si+5], 0	;@636AA
	je	@@5	;@636AE
	mov	di, 40h	;@636B0
	jmp	short @@7	;@636B3
@@5:	cmp	byte ptr [si+4], 0Ah	;@636B5
	jne	@@6	;@636B9
	cmp	byte ptr [si+3], 0FFh	;@636BB
	jne	@@6	;@636BF
	mov	di, 40h	;@636C1
	jmp	short @@7	;@636C4
@@6:	xor	di, di	;@636C6
@@7:	or	word ptr [bp+4], di	;@636C8
	cmp	byte ptr [si+3], 9	;@636CB
	jne	@@8	;@636CF
	db	81h, 4Eh, 4, 1, 0	; or word ptr [bp+4], 1	;@636D1
@@8:	db	80h, 7Ch, 4, 0Ah	; cmp byte ptr [si+4], 0Ah	;@636D6
	jne	@@9	;@636DA
	db	81h, 4Eh, 4, 2, 0	; or word ptr [bp+4], 2	;@636DC
@@9:	db	80h, 7Ch, 3, 0FFh	; cmp byte ptr [si+3], 0FFh	;@636E1
	je	@@10	;@636E5
	cmp	byte ptr [si+4], 0FFh	;@636E7
	jne	@@11	;@636EB
@@10:	db	81h, 4Eh, 4, 4, 0	; or word ptr [bp+4], 4	;@636ED
	db	80h, 7Ch, 4, 4	; cmp byte ptr [si+4], 4	;@636F2
	jne	@@11	;@636F6
	db	81h, 4Eh, 4, 3, 0	; or word ptr [bp+4], 3	;@636F8
@@11:	db	8Ah, 46h, 4	; mov al, byte ptr [bp+4]	;@636FD
	push	ax	;@63700
	push	cs	;@63701
	call	EMIT_CODE_BYTE_O142	;@63702
	cmp	di, 80h	;@63705
	jne	@@13	;@63709
	cmp	word ptr [si+7], 0	;@6370B
	je	@@12	;@6370F
	push	word ptr [si+7]	;@63711
	call	ADD_OFFSET_FIXUP	;@63714
@@12:	push	word ptr [si+5]	;@63717
	push	cs	;@6371A
	call	EMIT_CODE_WORD_O142	;@6371B
	jmp	short @@15	;@6371E
@@13:	cmp	di, 40h	;@63720
	jne	@@15	;@63723
	mov	al, byte ptr [si+5]	;@63725
@@14:	push	ax	;@63728
	push	cs	;@63729
	call	EMIT_CODE_BYTE_O142	;@6372A
@@15:	pop	di	;@6372D
	pop	si	;@6372E
	pop	bp	;@6372F
	dec	bp	;@63730
	ret	4	;@63731
O142	ends

G63734	segment byte public 'CODE'
	db	74h, 3, 94h, 2, 89h, 2, 74h, 2, 61h, 2, 57h, 2, 40h, 2, 2Eh, 2	;@63734
	db	10h, 2, 8, 2, 0, 2, 0F6h, 1, 0ECh, 1, 0E3h, 1, 0D7h, 1, 0C5h, 1
	db	0B0h, 1, 0A7h, 1, 96h, 1, 8Dh, 1, 70h, 1, 58h, 1, 50h, 1, 48h
	db	1, 30h, 1, 0D3h, 0, 0BEh, 0, 6Dh, 0, 18h, 0, 9Dh, 7, 85h, 4, 75h
	db	4, 9Fh, 0Ah, 2Ch, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G63734	ends

O144	segment para public 'CODE'
	assume	cs:O144
OBJ_RESET_RECORD_O144:	push	bp	;@63790
	mov	bp, sp	;@63791
	mov	word ptr ds:[8D60h], 69BAh	;@63793
	pop	bp	;@63799
	retf	;@6379A
OBJ_PUT_BYTE_O144:	push	bp	;@6379B
	mov	bp, sp	;@6379C
	mov	bx, word ptr ds:[8D60h]	;@6379E
	mov	al, byte ptr [bp+6]	;@637A2
	mov	byte ptr [bx], al	;@637A5
	inc	word ptr ds:[8D60h]	;@637A7
	pop	bp	;@637AB
	retf	2	;@637AC
OBJ_PUT_INDEX_O144:	push	bp	;@637AF
	mov	bp, sp	;@637B0
	cmp	word ptr [bp+6], 7Fh	;@637B2
	jbe	@@1	;@637B6
	mov	ax, word ptr [bp+6]	;@637B8
	mov	cl, 8	;@637BB
	shr	ax, cl	;@637BD
	mov	dl, 80h	;@637BF
	or	dl, al	;@637C1
	push	dx	;@637C3
	push	cs	;@637C4
	call	OBJ_PUT_BYTE_O144	;@637C5
	and	word ptr [bp+6], 0FFh	;@637C8
@@1:	mov	al, byte ptr [bp+6]	;@637CD
	push	ax	;@637D0
	push	cs	;@637D1
	call	OBJ_PUT_BYTE_O144	;@637D2
	pop	bp	;@637D5
	retf	2	;@637D6
OBJ_RECORD_LENGTH_O144:	push	bp	;@637D9
	mov	bp, sp	;@637DA
	mov	ax, word ptr ds:[8D60h]	;@637DC
	sub	ax, 69BAh	;@637DF
	pop	bp	;@637E2
	retf	;@637E3
OBJ_PUT_NAME_O144:	push	bp	;@637E4
	mov	bp, sp	;@637E5
	push	word ptr [bp+8]	;@637E7
	push	word ptr [bp+6]	;@637EA
	call	far ptr PM_0A764	;@637ED
	jmp	short @@2	;@637F2
@@1:	les	bx, dword ptr [bp+6]	;@637F4
	inc	word ptr [bp+6]	;@637F7
	mov	al, byte ptr es:[bx]	;@637FA
@@2:	push	ax	;@637FD
	push	cs	;@637FE
	call	OBJ_PUT_BYTE_O144	;@637FF
	les	bx, dword ptr [bp+6]	;@63802
	cmp	byte ptr es:[bx], 0	;@63805
	jne	@@1	;@63809
	pop	bp	;@6380B
	retf	4	;@6380C
OBJ_PUT_WORD_O144:	push	bp	;@6380F
	mov	bp, sp	;@63810
	mov	al, byte ptr [bp+6]	;@63812
	push	ax	;@63815
	push	cs	;@63816
	call	OBJ_PUT_BYTE_O144	;@63817
	mov	ax, word ptr [bp+6]	;@6381A
	mov	cl, 8	;@6381D
	shr	ax, cl	;@6381F
	push	ax	;@63821
	push	cs	;@63822
	call	OBJ_PUT_BYTE_O144	;@63823
	pop	bp	;@63826
	retf	2	;@63827
OBJ_WRITE_RECORD_O144:	push	bp	;@6382A
	mov	bp, sp	;@6382B
	sub	sp, 4	;@6382D
	push	si	;@63830
	mov	ax, word ptr ds:[8D60h]	;@63831
	sub	ax, 69BAh	;@63834
	mov	si, ax	;@63837
	or	si, si	;@63839
	jle	@@4	;@6383B
	cmp	byte ptr ds:[1734h], 0	;@6383D
	je	@@1	;@63842
	push	si	;@63844
	call	dword ptr ds:[82C8h]	;@63845
	jmp	short @@4	;@63849
@@1:	mov	al, byte ptr [bp+6]	;@6384B
	push	ax	;@6384E
	mov	ax, si	;@6384F
	inc	ax	;@63851
	push	ax	;@63852
	call	OBJ_BEGIN_RECORD	;@63853
	mov	word ptr [bp-2], ds	;@63856
	mov	word ptr [bp-4], 69BAh	;@63859
	jmp	short @@3	;@6385E
@@2:	les	bx, dword ptr [bp-4]	;@63860
	mov	al, byte ptr es:[bx]	;@63863
	push	ax	;@63866
	call	OBJ_OUT_BYTE	;@63867
	inc	word ptr [bp-4]	;@6386A
@@3:	mov	ax, word ptr ds:[8D60h]	;@6386D
	cmp	ax, word ptr [bp-4]	;@63870
	ja	@@2	;@63873
	call	OBJ_END_RECORD	;@63875
@@4:	pop	si	;@63878
	mov	sp, bp	;@63879
	pop	bp	;@6387B
	retf	2	;@6387C
OBJ_QUEUE_WORD_O144:	push	bp	;@6387F
	mov	bp, sp	;@63880
	push	si	;@63882
	push	ds	;@63883
	mov	ax, 8A68h	;@63884
	push	ax	;@63887
	mov	ax, 2	;@63888
	push	ax	;@6388B
	call	far ptr PM_0BF8F	;@6388C
	mov	si, ax	;@63891
	mov	es, word ptr ds:[8A68h]	;@63893
	mov	ax, word ptr [bp+6]	;@63897
	mov	word ptr es:[si], ax	;@6389A
	pop	si	;@6389D
	pop	bp	;@6389E
	retf	2	;@6389F
OBJ_FLUSH_QUEUED_WORDS_O144:	push	bp	;@638A2
	mov	bp, sp	;@638A3
	push	si	;@638A5
	push	di	;@638A6
	cmp	word ptr ds:[8A6Ch], 0	;@638A7
	jne	@@1	;@638AC
	jmp	@@5	;@638AE
@@1:	mov	word ptr ds:[8D60h], 69BAh	;@638B1
	mov	bx, word ptr ds:[8D60h]	;@638B7
	mov	word ptr [bx], 0EE00h	;@638BB
	add	word ptr ds:[8D60h], 2	;@638BF
	mov	bx, word ptr ds:[8ABEh]	;@638C4
	mov	es, word ptr ds:[8AB0h]	;@638C8
	push	word ptr es:[bx+4]	;@638CC
	push	cs	;@638D0
	call	OBJ_PUT_INDEX_O144	;@638D1
	xor	di, di	;@638D4
	xor	si, si	;@638D6
	jmp	short @@4	;@638D8
@@2:	cmp	di, 3FFh	;@638DA
	jle	@@3	;@638DE
	mov	al, 88h	;@638E0
	push	ax	;@638E2
	push	cs	;@638E3
	call	OBJ_WRITE_RECORD_O144	;@638E4
	mov	word ptr ds:[8D60h], 69BAh	;@638E7
	mov	bx, word ptr ds:[8D60h]	;@638ED
	mov	word ptr [bx], 0EE00h	;@638F1
	add	word ptr ds:[8D60h], 2	;@638F5
	mov	bx, word ptr ds:[8ABEh]	;@638FA
	mov	es, word ptr ds:[8AB0h]	;@638FE
	push	word ptr es:[bx+4]	;@63902
	push	cs	;@63906
	call	OBJ_PUT_INDEX_O144	;@63907
	xor	di, di	;@6390A
@@3:	mov	es, word ptr ds:[8A68h]	;@6390C
	mov	ax, word ptr es:[si]	;@63910
	mov	bx, word ptr ds:[8D60h]	;@63913
	mov	word ptr [bx], ax	;@63917
	add	word ptr ds:[8D60h], 2	;@63919
	inc	di	;@6391E
	inc	si	;@6391F
	inc	si	;@63920
@@4:	cmp	si, word ptr ds:[8A6Ch]	;@63921
	jb	@@2	;@63925
	mov	al, 88h	;@63927
	push	ax	;@63929
	push	cs	;@6392A
	call	OBJ_WRITE_RECORD_O144	;@6392B
	mov	word ptr ds:[8A6Eh], 0	;@6392E
	mov	word ptr ds:[8A6Ch], 0	;@63934
@@5:	pop	di	;@6393A
	pop	si	;@6393B
	pop	bp	;@6393C
	retf	;@6393D
OBJ_WRITE_FILE_ENTRY_O144:	push	bp	;@6393E
	mov	bp, sp	;@6393F
	sub	sp, 56h	;@63941
	push	si	;@63944
	push	di	;@63945
	mov	di, word ptr [bp+6]	;@63946
	mov	word ptr [bp-6], 0	;@63949
	mov	word ptr ds:[8D60h], 69BAh	;@6394E
	mov	bx, word ptr ds:[8D60h]	;@63954
	mov	word ptr [bx], 0E800h	;@63958
	add	word ptr ds:[8D60h], 2	;@6395C
	mov	es, word ptr ds:[83AAh]	;@63961
	cmp	word ptr es:[di+0Ah], 0	;@63965
	je	@@1	;@6396A
	mov	di, word ptr es:[di+0Ah]	;@6396C
@@1:	mov	es, word ptr ds:[83AAh]	;@63970
	cmp	word ptr es:[di+6], 0	;@63974
	je	@@2	;@63979
	jmp	@@6	;@6397B
@@2:	mov	bx, word ptr ds:[8D60h]	;@6397E
	mov	byte ptr [bx], 0	;@63982
	inc	word ptr ds:[8D60h]	;@63985
	push	word ptr ds:[7A62h]	;@63989
	push	word ptr es:[di]	;@6398D
	push	cs	;@63990
	call	OBJ_PUT_NAME_O144	;@63991
	push	ss	;@63994
	lea	ax, [bp-56h]	;@63995
	push	ax	;@63998
	mov	es, word ptr ds:[83AAh]	;@63999
	push	word ptr ds:[7A62h]	;@6399D
	push	word ptr es:[di]	;@639A1
	call	far ptr PM_0AAA4	;@639A4
	push	ss	;@639A9
	lea	ax, [bp-56h]	;@639AA
	push	ax	;@639AD
	call	far ptr PM_FINISH_FUNCTION_STATE	;@639AE
	mov	word ptr [bp-2], dx	;@639B3
	mov	word ptr [bp-4], ax	;@639B6
	mov	bx, word ptr ds:[8D60h]	;@639B9
	mov	al, byte ptr [bp-4]	;@639BD
	mov	byte ptr [bx], al	;@639C0
	inc	word ptr ds:[8D60h]	;@639C2
	mov	bx, word ptr ds:[8D60h]	;@639C6
	mov	al, byte ptr [bp-3]	;@639CA
	mov	byte ptr [bx], al	;@639CD
	inc	word ptr ds:[8D60h]	;@639CF
	mov	bx, word ptr ds:[8D60h]	;@639D3
	mov	al, byte ptr [bp-2]	;@639D7
	mov	byte ptr [bx], al	;@639DA
	inc	word ptr ds:[8D60h]	;@639DC
	mov	bx, word ptr ds:[8D60h]	;@639E0
	mov	al, byte ptr [bp-1]	;@639E4
	mov	byte ptr [bx], al	;@639E7
	inc	word ptr ds:[8D60h]	;@639E9
	mov	si, 2	;@639ED
	jmp	short @@5	;@639F0
@@3:	mov	es, word ptr ds:[83AAh]	;@639F2
	mov	ax, word ptr es:[si+6]	;@639F6
	cmp	ax, word ptr [bp-6]	;@639FA
	jbe	@@4	;@639FD
	mov	ax, word ptr es:[si+6]	;@639FF
	mov	word ptr [bp-6], ax	;@63A03
@@4:	add	si, 0Eh	;@63A06
@@5:	cmp	si, word ptr ds:[83AEh]	;@63A09
	jb	@@3	;@63A0D
	mov	es, word ptr ds:[83AAh]	;@63A0F
	mov	ax, word ptr [bp-6]	;@63A13
	inc	ax	;@63A16
	mov	word ptr es:[di+6], ax	;@63A17
	jmp	short @@7	;@63A1B
@@6:	mov	es, word ptr ds:[83AAh]	;@63A1D
	push	word ptr es:[di+6]	;@63A21
	push	cs	;@63A25
	call	OBJ_PUT_INDEX_O144	;@63A26
@@7:	mov	al, 88h	;@63A29
	push	ax	;@63A2B
	push	cs	;@63A2C
	call	OBJ_WRITE_RECORD_O144	;@63A2D
	pop	di	;@63A30
	pop	si	;@63A31
	mov	sp, bp	;@63A32
	pop	bp	;@63A34
	retf	2	;@63A35
OBJ_WRITE_LINE_NUMBERS:	inc	bp	;@63A38
	push	bp	;@63A39
	mov	bp, sp	;@63A3A
	sub	sp, 0Ch	;@63A3C
	push	si	;@63A3F
	push	di	;@63A40
	mov	word ptr [bp-2], 0	;@63A41
	mov	word ptr ds:[88E6h], 0	;@63A46
	mov	si, 2	;@63A4C
	jmp	short @@3	;@63A4F
@@1:	mov	es, word ptr ds:[83AAh]	;@63A51
	cmp	word ptr es:[si+2], 0	;@63A55
	je	@@2	;@63A5A
	mov	word ptr [bp-2], 1	;@63A5C
	jmp	short @@4	;@63A61
@@2:	mov	es, word ptr ds:[83AAh]	;@63A63
	mov	word ptr es:[si+4], 0	;@63A67
	add	si, 0Eh	;@63A6D
@@3:	cmp	si, word ptr ds:[83AEh]	;@63A70
	jb	@@1	;@63A74
@@4:	cmp	word ptr [bp-2], 0	;@63A76
	jne	@@5	;@63A7A
	cmp	word ptr ds:[83AEh], 2	;@63A7C
	jbe	@@5	;@63A81
	mov	ax, 2	;@63A83
	push	ax	;@63A86
	push	cs	;@63A87
	call	OBJ_WRITE_FILE_ENTRY_O144	;@63A88
	jmp	@@21	;@63A8B
@@5:	mov	word ptr [bp-0Ah], 0FFFFh	;@63A8E
	xor	si, si	;@63A93
	mov	word ptr [bp-0Ch], 2	;@63A95
	jmp	short @@8	;@63A9A
@@6:	mov	bx, word ptr [bp-0Ch]	;@63A9C
	mov	es, word ptr ds:[83AAh]	;@63A9F
	cmp	word ptr es:[bx+2], 0	;@63AA3
	je	@@7	;@63AA8
	mov	ax, word ptr es:[bx+8]	;@63AAA
	cmp	ax, word ptr [bp-0Ah]	;@63AAE
	jae	@@7	;@63AB1
	mov	si, word ptr [bp-0Ch]	;@63AB3
	mov	ax, word ptr es:[bx+8]	;@63AB6
	mov	word ptr [bp-0Ah], ax	;@63ABA
@@7:	add	word ptr [bp-0Ch], 0Eh	;@63ABD
@@8:	mov	ax, word ptr [bp-0Ch]	;@63AC1
	cmp	ax, word ptr ds:[83AEh]	;@63AC4
	jb	@@6	;@63AC8
	or	si, si	;@63ACA
	je	@@9	;@63ACC
	jmp	@@19	;@63ACE
@@9:	jmp	@@21	;@63AD1
@@10:	mov	es, word ptr ds:[83AAh]	;@63AD4
	cmp	word ptr es:[si+2], 0	;@63AD8
	jne	@@11	;@63ADD
	jmp	@@18	;@63ADF
@@11:	mov	ax, word ptr es:[si+8]	;@63AE2
	cmp	ax, word ptr [bp-0Ah]	;@63AE6
	je	@@12	;@63AE9
	jmp	@@18	;@63AEB
@@12:	mov	es, word ptr ds:[83AAh]	;@63AEE
	mov	ax, word ptr es:[si+2]	;@63AF2
	mov	word ptr [bp-4], ax	;@63AF6
	mov	word ptr es:[si+2], 0	;@63AF9
	push	si	;@63AFF
	push	cs	;@63B00
	call	OBJ_WRITE_FILE_ENTRY_O144	;@63B01
	mov	word ptr [bp-2], 0	;@63B04
	mov	es, word ptr ds:[83AAh]	;@63B09
	push	word ptr es:[si+8]	;@63B0D
	call	far ptr PM_0C221	;@63B11
	mov	word ptr [bp-8], ax	;@63B16
	cmp	word ptr [bp-8], 0	;@63B19
	je	@@13	;@63B1D
	mov	bx, word ptr [bp-8]	;@63B1F
	mov	es, word ptr ds:[8AB0h]	;@63B22
	cmp	word ptr es:[bx+2], 0	;@63B26
	je	@@13	;@63B2B
	mov	bx, word ptr es:[bx+2]	;@63B2D
	mov	ax, word ptr es:[bx+2]	;@63B31
	mov	word ptr [bp-6], ax	;@63B35
	jmp	short @@14	;@63B38
@@13:	mov	word ptr [bp-6], 0	;@63B3A
@@14:	mov	word ptr ds:[8D60h], 69BAh	;@63B3F
	push	word ptr [bp-6]	;@63B45
	push	cs	;@63B48
	call	OBJ_PUT_INDEX_O144	;@63B49
	mov	es, word ptr ds:[83AAh]	;@63B4C
	push	word ptr es:[si+8]	;@63B50
	push	cs	;@63B54
	call	OBJ_PUT_INDEX_O144	;@63B55
	mov	es, word ptr ds:[83AAh]	;@63B58
	mov	di, word ptr es:[si+0Ch]	;@63B5C
	jmp	short @@17	;@63B60
@@15:	cmp	word ptr [bp-2], 3E8h	;@63B62
	jl	@@16	;@63B67
	mov	al, 94h	;@63B69
	push	ax	;@63B6B
	push	cs	;@63B6C
	call	OBJ_WRITE_RECORD_O144	;@63B6D
	mov	word ptr ds:[8D60h], 69BAh	;@63B70
	push	word ptr [bp-6]	;@63B76
	push	cs	;@63B79
	call	OBJ_PUT_INDEX_O144	;@63B7A
	mov	es, word ptr ds:[83AAh]	;@63B7D
	push	word ptr es:[si+8]	;@63B81
	push	cs	;@63B85
	call	OBJ_PUT_INDEX_O144	;@63B86
	mov	word ptr [bp-2], 0	;@63B89
@@16:	mov	es, word ptr ds:[88D4h]	;@63B8E
	mov	ax, word ptr es:[di]	;@63B92
	mov	bx, word ptr ds:[8D60h]	;@63B95
	mov	word ptr [bx], ax	;@63B99
	add	word ptr ds:[8D60h], 2	;@63B9B
	mov	ax, word ptr es:[di+2]	;@63BA0
	mov	bx, word ptr ds:[8D60h]	;@63BA4
	mov	word ptr [bx], ax	;@63BA8
	add	word ptr ds:[8D60h], 2	;@63BAA
	add	di, 4	;@63BAF
	inc	word ptr [bp-2]	;@63BB2
@@17:	dec	word ptr [bp-4]	;@63BB5
	jge	@@15	;@63BB8
	mov	al, 94h	;@63BBA
	push	ax	;@63BBC
	push	cs	;@63BBD
	call	OBJ_WRITE_RECORD_O144	;@63BBE
@@18:	add	si, 0Eh	;@63BC1
@@19:	cmp	si, word ptr ds:[83AEh]	;@63BC4
	jae	@@20	;@63BC8
	jmp	@@10	;@63BCA
@@20:	jmp	@@5	;@63BCD
@@21:	pop	di	;@63BD0
	pop	si	;@63BD1
	mov	sp, bp	;@63BD2
	pop	bp	;@63BD4
	dec	bp	;@63BD5
	ret	;@63BD6
OBJ_WRITE_MODULE_HEADER_O144:	push	bp	;@63BD7
	mov	bp, sp	;@63BD8
	mov	word ptr ds:[8D60h], 69BAh	;@63BDA
	push	word ptr [bp+8]	;@63BE0
	push	word ptr [bp+6]	;@63BE3
	push	cs	;@63BE6
	call	OBJ_PUT_NAME_O144	;@63BE7
	mov	al, 80h	;@63BEA
	push	ax	;@63BEC
	push	cs	;@63BED
	call	OBJ_WRITE_RECORD_O144	;@63BEE
	mov	word ptr ds:[8D60h], 69BAh	;@63BF1
	mov	bx, word ptr ds:[8D60h]	;@63BF7
	mov	word ptr [bx], 0	;@63BFB
	add	word ptr ds:[8D60h], 2	;@63BFF
	push	ds	;@63C04
	mov	ax, 5557h	;@63C05
	push	ax	;@63C08
	push	cs	;@63C09
	call	OBJ_PUT_NAME_O144	;@63C0A
	mov	al, 88h	;@63C0D
	push	ax	;@63C0F
	push	cs	;@63C10
	call	OBJ_WRITE_RECORD_O144	;@63C11
	cmp	byte ptr ds:[1729h], 0	;@63C14
	je	@@1	;@63C19
	mov	word ptr ds:[8D60h], 69BAh	;@63C1B
	mov	bx, word ptr ds:[8D60h]	;@63C21
	mov	word ptr [bx], 0A100h	;@63C25
	add	word ptr ds:[8D60h], 2	;@63C29
	mov	bx, word ptr ds:[8D60h]	;@63C2E
	mov	byte ptr [bx], 1	;@63C32
	inc	word ptr ds:[8D60h]	;@63C35
	mov	bx, word ptr ds:[8D60h]	;@63C39
	mov	word ptr [bx], 4454h	;@63C3D
	add	word ptr ds:[8D60h], 2	;@63C41
	mov	al, 88h	;@63C46
	push	ax	;@63C48
	push	cs	;@63C49
	call	OBJ_WRITE_RECORD_O144	;@63C4A
@@1:	pop	bp	;@63C4D
	retf	4	;@63C4E
OBJ_WRITE_FILE_STAMP_O144:	push	bp	;@63C51
	mov	bp, sp	;@63C52
	sub	sp, 0Ah	;@63C54
	cmp	byte ptr ds:[171Eh], 0	;@63C57
	je	@@1	;@63C5C
	jmp	@@4	;@63C5E
@@1:	push	word ptr [bp+8]	;@63C61
	push	word ptr [bp+6]	;@63C64
	call	far ptr PM_0A764	;@63C67
	mov	word ptr [bp-2], ax	;@63C6C
	mov	al, 88h	;@63C6F
	push	ax	;@63C71
	mov	ax, word ptr [bp-2]	;@63C72
	add	ax, 8	;@63C75
	push	ax	;@63C78
	call	OBJ_BEGIN_RECORD	;@63C79
	mov	al, 0	;@63C7C
	push	ax	;@63C7E
	call	OBJ_OUT_BYTE	;@63C7F
	mov	al, 0E9h	;@63C82
	push	ax	;@63C84
	call	OBJ_OUT_BYTE	;@63C85
	push	word ptr [bp+8]	;@63C88
	push	word ptr [bp+6]	;@63C8B
	call	far ptr PM_FINISH_FUNCTION_STATE	;@63C8E
	mov	word ptr [bp-8], dx	;@63C93
	mov	word ptr [bp-0Ah], ax	;@63C96
	mov	al, byte ptr [bp-0Ah]	;@63C99
	push	ax	;@63C9C
	call	OBJ_OUT_BYTE	;@63C9D
	mov	al, byte ptr [bp-9]	;@63CA0
	push	ax	;@63CA3
	call	OBJ_OUT_BYTE	;@63CA4
	mov	al, byte ptr [bp-8]	;@63CA7
	push	ax	;@63CAA
	call	OBJ_OUT_BYTE	;@63CAB
	mov	al, byte ptr [bp-7]	;@63CAE
	push	ax	;@63CB1
	call	OBJ_OUT_BYTE	;@63CB2
	mov	al, byte ptr [bp-2]	;@63CB5
	push	ax	;@63CB8
	call	OBJ_OUT_BYTE	;@63CB9
	mov	ax, word ptr [bp+8]	;@63CBC
	mov	dx, word ptr [bp+6]	;@63CBF
	mov	word ptr [bp-4], ax	;@63CC2
	mov	word ptr [bp-6], dx	;@63CC5
	jmp	short @@3	;@63CC8
@@2:	les	bx, dword ptr [bp-6]	;@63CCA
	mov	al, byte ptr es:[bx]	;@63CCD
	push	ax	;@63CD0
	call	OBJ_OUT_BYTE	;@63CD1
	inc	word ptr [bp-6]	;@63CD4
@@3:	les	bx, dword ptr [bp-6]	;@63CD7
	cmp	byte ptr es:[bx], 0	;@63CDA
	jne	@@2	;@63CDE
	call	OBJ_END_RECORD	;@63CE0
@@4:	mov	sp, bp	;@63CE3
	pop	bp	;@63CE5
	retf	4	;@63CE6
OBJ_WRITE_MODULE_O144:	push	bp	;@63CE9
	mov	bp, sp	;@63CEA
	sub	sp, 4Ch	;@63CEC
	push	si	;@63CEF
	push	di	;@63CF0
	push	word ptr ds:[88E4h]	;@63CF1
	call	far ptr PM_ADD_CV_QUALIFIERS_488	;@63CF5
	call	dword ptr ds:[8370h]	;@63CFA
	push	ax	;@63CFE
	call	far ptr PM_PARSE_DECL_SPECIFIERS_488	;@63CFF
	mov	bx, word ptr ds:[8ABEh]	;@63D04
	mov	es, word ptr ds:[8AB0h]	;@63D08
	mov	ax, word ptr es:[bx+0Ch]	;@63D0C
	mov	word ptr [bp-0Ch], ax	;@63D10
	mov	word ptr [bp-0Ah], 0	;@63D13
	mov	word ptr [bp-8], 0	;@63D18
	jmp	short @@2	;@63D1D
@@1:	mov	es, word ptr ds:[88CCh]	;@63D1F
	mov	bx, word ptr [bp-0Ah]	;@63D23
	mov	al, byte ptr es:[bx]	;@63D26
	push	ax	;@63D29
	call	far ptr PM_NEW_RECORD_TYPE_488	;@63D2A
	inc	word ptr [bp-0Ah]	;@63D2F
	inc	word ptr [bp-8]	;@63D32
@@2:	mov	ax, word ptr [bp-8]	;@63D35
	cmp	ax, word ptr ds:[88D0h]	;@63D38
	jb	@@1	;@63D3C
	mov	al, byte ptr ds:[171Eh]	;@63D3E
	cbw	;@63D41
	or	ax, ax	;@63D42
	jne	@@3	;@63D44
	mov	word ptr ds:[8D60h], 69BAh	;@63D46
	mov	bx, word ptr ds:[8D60h]	;@63D4C
	mov	word ptr [bx], 0E900h	;@63D50
	add	word ptr ds:[8D60h], 2	;@63D54
	mov	al, 88h	;@63D59
	push	ax	;@63D5B
	push	cs	;@63D5C
	call	OBJ_WRITE_RECORD_O144	;@63D5D
@@3:	mov	word ptr ds:[8D60h], 69BAh	;@63D60
	mov	bx, word ptr ds:[8D60h]	;@63D66
	mov	word ptr [bx], 0EA00h	;@63D6A
	add	word ptr ds:[8D60h], 2	;@63D6E
	cmp	byte ptr ds:[1782h], 0	;@63D73
	je	@@4	;@63D78
	mov	al, 5	;@63D7A
	jmp	short @@5	;@63D7C
@@4:	mov	al, 1	;@63D7E
@@5:	mov	bx, word ptr ds:[8D60h]	;@63D80
	mov	byte ptr [bx], al	;@63D84
	inc	word ptr ds:[8D60h]	;@63D86
	mov	al, byte ptr ds:[1736h]	;@63D8A
	shl	al, 1	;@63D8D
	shl	al, 1	;@63D8F
	shl	al, 1	;@63D91
	mov	dl, byte ptr ds:[170Fh]	;@63D93
	or	dl, al	;@63D97
	mov	bx, word ptr ds:[8D60h]	;@63D99
	mov	byte ptr [bx], dl	;@63D9D
	inc	word ptr ds:[8D60h]	;@63D9F
	mov	al, 88h	;@63DA3
	push	ax	;@63DA5
	push	cs	;@63DA6
	call	OBJ_WRITE_RECORD_O144	;@63DA7
	mov	word ptr ds:[8D60h], 69BAh	;@63DAA
	mov	bx, word ptr ds:[8D60h]	;@63DB0
	mov	byte ptr [bx], 0	;@63DB4
	inc	word ptr ds:[8D60h]	;@63DB7
	mov	si, word ptr ds:[8ABAh]	;@63DBB
	jmp	short @@8	;@63DBF
@@6:	mov	es, word ptr ds:[8AB0h]	;@63DC1
	cmp	word ptr es:[si+19h], 0	;@63DC5
	jne	@@7	;@63DCA
	mov	es, word ptr ds:[8AB0h]	;@63DCC
	push	word ptr ds:[7A62h]	;@63DD0
	push	word ptr es:[si+11h]	;@63DD4
	push	cs	;@63DD8
	call	OBJ_PUT_NAME_O144	;@63DD9
	mov	es, word ptr ds:[8AB0h]	;@63DDC
	push	word ptr ds:[7A62h]	;@63DE0
	push	word ptr es:[si+0Ah]	;@63DE4
	push	cs	;@63DE8
	call	OBJ_PUT_NAME_O144	;@63DE9
@@7:	mov	es, word ptr ds:[8AB0h]	;@63DEC
	mov	si, word ptr es:[si]	;@63DF0
@@8:	or	si, si	;@63DF3
	jne	@@6	;@63DF5
	mov	di, word ptr ds:[8AC2h]	;@63DF7
	jmp	short @@10	;@63DFB
@@9:	mov	es, word ptr ds:[8AB0h]	;@63DFD
	push	word ptr ds:[7A62h]	;@63E01
	push	word ptr es:[di+4]	;@63E05
	push	cs	;@63E09
	call	OBJ_PUT_NAME_O144	;@63E0A
	mov	es, word ptr ds:[8AB0h]	;@63E0D
	mov	di, word ptr es:[di]	;@63E11
@@10:	or	di, di	;@63E14
	jne	@@9	;@63E16
	mov	al, 96h	;@63E18
	push	ax	;@63E1A
	push	cs	;@63E1B
	call	OBJ_WRITE_RECORD_O144	;@63E1C
	mov	word ptr [bp-6], 2	;@63E1F
	mov	si, word ptr ds:[8ABAh]	;@63E24
	jmp	@@17	;@63E28
@@11:	mov	es, word ptr ds:[8AB0h]	;@63E2B
	cmp	word ptr es:[si+19h], 0	;@63E2F
	je	@@12	;@63E34
	jmp	@@16	;@63E36
@@12:	mov	word ptr ds:[8D60h], 69BAh	;@63E39
	mov	es, word ptr ds:[8AB0h]	;@63E3F
	cmp	byte ptr es:[si+10h], 10h	;@63E43
	jne	@@13	;@63E48
	mov	byte ptr es:[si+10h], 3	;@63E4A
@@13:	mov	es, word ptr ds:[8AB0h]	;@63E4F
	mov	al, byte ptr es:[si+10h]	;@63E53
	mov	cl, 5	;@63E57
	shl	al, cl	;@63E59
	push	ax	;@63E5B
	cmp	word ptr es:[si+0Eh], 1	;@63E5C
	jne	@@14	;@63E61
	cmp	word ptr es:[si+0Ch], 0	;@63E63
	jne	@@14	;@63E68
	mov	al, 2	;@63E6A
	jmp	short @@15	;@63E6C
@@14:	mov	al, 0	;@63E6E
@@15:	pop	dx	;@63E70
	add	dl, al	;@63E71
	add	dl, 8	;@63E73
	mov	bx, word ptr ds:[8D60h]	;@63E76
	mov	byte ptr [bx], dl	;@63E7A
	inc	word ptr ds:[8D60h]	;@63E7C
	mov	es, word ptr ds:[8AB0h]	;@63E80
	mov	ax, word ptr es:[si+0Ch]	;@63E84
	mov	bx, word ptr ds:[8D60h]	;@63E88
	mov	word ptr [bx], ax	;@63E8C
	add	word ptr ds:[8D60h], 2	;@63E8E
	push	word ptr [bp-6]	;@63E93
	push	cs	;@63E96
	call	OBJ_PUT_INDEX_O144	;@63E97
	mov	ax, word ptr [bp-6]	;@63E9A
	inc	ax	;@63E9D
	push	ax	;@63E9E
	push	cs	;@63E9F
	call	OBJ_PUT_INDEX_O144	;@63EA0
	mov	bx, word ptr ds:[8D60h]	;@63EA3
	mov	byte ptr [bx], 1	;@63EA7
	inc	word ptr ds:[8D60h]	;@63EAA
	mov	al, 98h	;@63EAE
	push	ax	;@63EB0
	push	cs	;@63EB1
	call	OBJ_WRITE_RECORD_O144	;@63EB2
	add	word ptr [bp-6], 2	;@63EB5
@@16:	mov	es, word ptr ds:[8AB0h]	;@63EB9
	mov	si, word ptr es:[si]	;@63EBD
@@17:	or	si, si	;@63EC0
	je	@@18	;@63EC2
	jmp	@@11	;@63EC4
@@18:	mov	si, word ptr ds:[8ABAh]	;@63EC7
	jmp	@@25	;@63ECB
@@19:	mov	es, word ptr ds:[8AB0h]	;@63ECE
	cmp	word ptr es:[si+19h], 0	;@63ED2
	jne	@@20	;@63ED7
	jmp	@@24	;@63ED9
@@20:	mov	word ptr ds:[8D60h], 69BAh	;@63EDC
	mov	es, word ptr ds:[8AB0h]	;@63EE2
	push	word ptr ds:[7A62h]	;@63EE6
	push	word ptr es:[si+11h]	;@63EEA
	push	cs	;@63EEE
	call	OBJ_PUT_NAME_O144	;@63EEF
	mov	bx, word ptr ds:[8D60h]	;@63EF2
	mov	byte ptr [bx], 0	;@63EF6
	inc	word ptr ds:[8D60h]	;@63EF9
	mov	es, word ptr ds:[8AB0h]	;@63EFD
	mov	ax, word ptr es:[si+19h]	;@63F01
	and	ax, 7FFFh	;@63F05
	push	ax	;@63F08
	push	cs	;@63F09
	call	OBJ_PUT_INDEX_O144	;@63F0A
	mov	es, word ptr ds:[8AB0h]	;@63F0D
	cmp	word ptr es:[si+0Eh], 0	;@63F11
	jg	@@22	;@63F16
	jne	@@21	;@63F18
	cmp	word ptr es:[si+0Ch], 80h	;@63F1A
	ja	@@22	;@63F20
@@21:	mov	es, word ptr ds:[8AB0h]	;@63F22
	mov	al, byte ptr es:[si+0Ch]	;@63F26
	mov	bx, word ptr ds:[8D60h]	;@63F2A
	mov	byte ptr [bx], al	;@63F2E
	inc	word ptr ds:[8D60h]	;@63F30
	jmp	short @@23	;@63F34
@@22:	mov	bx, word ptr ds:[8D60h]	;@63F36
	mov	byte ptr [bx], 81h	;@63F3A
	inc	word ptr ds:[8D60h]	;@63F3D
	mov	es, word ptr ds:[8AB0h]	;@63F41
	mov	ax, word ptr es:[si+0Ch]	;@63F45
	mov	bx, word ptr ds:[8D60h]	;@63F49
	mov	word ptr [bx], ax	;@63F4D
	add	word ptr ds:[8D60h], 2	;@63F4F
@@23:	mov	al, 0B0h	;@63F54
	push	ax	;@63F56
	push	cs	;@63F57
	call	OBJ_WRITE_RECORD_O144	;@63F58
@@24:	mov	es, word ptr ds:[8AB0h]	;@63F5B
	mov	si, word ptr es:[si]	;@63F5F
@@25:	or	si, si	;@63F62
	je	@@26	;@63F64
	jmp	@@19	;@63F66
@@26:	mov	di, word ptr ds:[8AC2h]	;@63F69
	jmp	@@33	;@63F6D
@@27:	mov	word ptr ds:[8D60h], 69BAh	;@63F70
	push	word ptr [bp-6]	;@63F76
	push	cs	;@63F79
	call	OBJ_PUT_INDEX_O144	;@63F7A
	mov	word ptr [bp-2], 0	;@63F7D
	mov	word ptr [bp-4], 0	;@63F82
	mov	si, word ptr ds:[8ABAh]	;@63F87
	jmp	short @@30	;@63F8B
@@28:	mov	es, word ptr ds:[8AB0h]	;@63F8D
	cmp	word ptr es:[si+2], di	;@63F91
	jne	@@29	;@63F95
	mov	ax, word ptr es:[si+0Eh]	;@63F97
	mov	dx, word ptr es:[si+0Ch]	;@63F9B
	add	word ptr [bp-4], dx	;@63F9F
	adc	word ptr [bp-2], ax	;@63FA2
	mov	bx, word ptr ds:[8D60h]	;@63FA5
	mov	byte ptr [bx], 0FFh	;@63FA9
	inc	word ptr ds:[8D60h]	;@63FAC
	push	word ptr es:[si+4]	;@63FB0
	push	cs	;@63FB4
	call	OBJ_PUT_INDEX_O144	;@63FB5
@@29:	mov	es, word ptr ds:[8AB0h]	;@63FB8
	mov	si, word ptr es:[si]	;@63FBC
@@30:	or	si, si	;@63FBF
	jne	@@28	;@63FC1
	cmp	word ptr [bp-2], 1	;@63FC3
	jl	@@32	;@63FC7
	jg	@@31	;@63FC9
	cmp	word ptr [bp-4], 0	;@63FCB
	jbe	@@32	;@63FCF
@@31:	push	ss	;@63FD1
	lea	ax, [bp-4Ch]	;@63FD2
	push	ax	;@63FD5
	mov	es, word ptr ds:[8AB0h]	;@63FD6
	push	word ptr ds:[7A62h]	;@63FDA
	push	word ptr es:[di+4]	;@63FDE
	call	far ptr PM_0AAA4	;@63FE2
	push	ss	;@63FE7
	lea	ax, [bp-4Ch]	;@63FE8
	push	ax	;@63FEB
	mov	ax, 34h	;@63FEC
	push	ax	;@63FEF
	call	far ptr PM_005D6	;@63FF0
	add	sp, 6	;@63FF5
@@32:	mov	al, 9Ah	;@63FF8
	push	ax	;@63FFA
	push	cs	;@63FFB
	call	OBJ_WRITE_RECORD_O144	;@63FFC
	mov	es, word ptr ds:[8AB0h]	;@63FFF
	mov	di, word ptr es:[di]	;@64003
	inc	word ptr [bp-6]	;@64006
@@33:	or	di, di	;@64009
	je	@@34	;@6400B
	jmp	@@27	;@6400D
@@34:	push	word ptr [bp-0Ch]	;@64010
	call	dword ptr ds:[833Ch]	;@64013
	mov	si, word ptr ds:[8ABAh]	;@64017
	jmp	short @@36	;@6401B
@@35:	push	si	;@6401D
	call	OBJ_WRITE_SEGMENT_DATA	;@6401E
	mov	es, word ptr ds:[8AB0h]	;@64021
	mov	si, word ptr es:[si]	;@64025
@@36:	or	si, si	;@64028
	jne	@@35	;@6402A
	call	OBJ_WRITE_LINE_NUMBERS	;@6402C
	mov	word ptr ds:[8D60h], 69BAh	;@6402F
	mov	bx, word ptr ds:[8D60h]	;@64035
	mov	byte ptr [bx], 0	;@64039
	inc	word ptr ds:[8D60h]	;@6403C
	mov	al, 8Ah	;@64040
	push	ax	;@64042
	push	cs	;@64043
	call	OBJ_WRITE_RECORD_O144	;@64044
	pop	di	;@64047
	pop	si	;@64048
	mov	sp, bp	;@64049
	pop	bp	;@6404B
	retf	;@6404C
OBJ_NOP_O144:	push	bp	;@6404D
	mov	bp, sp	;@6404E
	pop	bp	;@64050
	retf	;@64051
OBJ_WRITE_SEGMENT_DATA:	inc	bp	;@64052
	push	bp	;@64053
	mov	bp, sp	;@64054
	sub	sp, 0Ch	;@64056
	push	si	;@64059
	push	di	;@6405A
	mov	si, word ptr [bp+4]	;@6405B
	mov	word ptr [bp-0Ch], 0	;@6405E
	mov	es, word ptr ds:[8AB0h]	;@64063
	mov	ax, word ptr es:[si+6]	;@64067
	jmp	@@8	;@6406B
@@1:	mov	bx, word ptr [bp-2]	;@6406E
	mov	es, word ptr ds:[8A78h]	;@64071
	mov	ax, word ptr es:[bx+2]	;@64075
	mov	word ptr [bp-4], ax	;@64079
	mov	word ptr [bp-6], ax	;@6407C
	mov	word ptr ds:[8D60h], 69BAh	;@6407F
	mov	di, word ptr es:[bx+4]	;@64085
	jmp	short @@3	;@64089
@@2:	push	si	;@6408B
	push	word ptr [bp-2]	;@6408C
	push	di	;@6408F
	call	OBJ_WRITE_FIXUP	;@64090
	mov	es, word ptr ds:[8AA0h]	;@64093
	mov	di, word ptr es:[di]	;@64097
@@3:	or	di, di	;@6409A
	jne	@@2	;@6409C
	mov	es, word ptr ds:[8AB0h]	;@6409E
	cmp	word ptr es:[si+4], 7Fh	;@640A2
	jle	@@4	;@640A7
	mov	al, 0A0h	;@640A9
	push	ax	;@640AB
	mov	ax, word ptr [bp-4]	;@640AC
	add	ax, 5	;@640AF
	push	ax	;@640B2
	call	OBJ_BEGIN_RECORD	;@640B3
	mov	es, word ptr ds:[8AB0h]	;@640B6
	mov	ax, word ptr es:[si+4]	;@640BA
	mov	cl, 8	;@640BE
	sar	ax, cl	;@640C0
	or	al, 80h	;@640C2
	push	ax	;@640C4
	call	OBJ_OUT_BYTE	;@640C5
	jmp	short @@5	;@640C8
@@4:	mov	al, 0A0h	;@640CA
	push	ax	;@640CC
	mov	ax, word ptr [bp-4]	;@640CD
	add	ax, 4	;@640D0
	push	ax	;@640D3
	call	OBJ_BEGIN_RECORD	;@640D4
@@5:	mov	es, word ptr ds:[8AB0h]	;@640D7
	mov	al, byte ptr es:[si+4]	;@640DB
	push	ax	;@640DF
	call	OBJ_OUT_BYTE	;@640E0
	mov	es, word ptr ds:[8A78h]	;@640E3
	mov	bx, word ptr [bp-2]	;@640E7
	mov	ax, word ptr es:[bx]	;@640EA
	mov	word ptr [bp-8], ax	;@640ED
	mov	al, byte ptr [bp-8]	;@640F0
	and	al, 0FFh	;@640F3
	push	ax	;@640F5
	call	OBJ_OUT_BYTE	;@640F6
	mov	ax, word ptr [bp-8]	;@640F9
	mov	cl, 8	;@640FC
	shr	ax, cl	;@640FE
	push	ax	;@64100
	call	OBJ_OUT_BYTE	;@64101
	mov	es, word ptr ds:[8AB0h]	;@64104
	mov	ax, word ptr [bp-8]	;@64108
	sub	ax, word ptr es:[si+17h]	;@6410B
	mov	word ptr [bp-0Ah], ax	;@6410F
	jmp	short @@7	;@64112
@@6:	dec	word ptr [bp-4]	;@64114
	mov	es, word ptr ds:[8AB0h]	;@64117
	les	bx, dword ptr es:[si+13h]	;@6411B
	mov	es, word ptr es:[bx]	;@6411F
	mov	bx, word ptr [bp-0Ah]	;@64122
	mov	al, byte ptr es:[bx]	;@64125
	push	ax	;@64128
	call	OBJ_OUT_BYTE	;@64129
	inc	word ptr [bp-0Ah]	;@6412C
@@7:	cmp	word ptr [bp-4], 0	;@6412F
	ja	@@6	;@64133
	call	OBJ_END_RECORD	;@64135
	mov	al, 9Ch	;@64138
	push	ax	;@6413A
	push	cs	;@6413B
	call	OBJ_WRITE_RECORD_O144	;@6413C
	mov	ax, word ptr [bp-6]	;@6413F
	add	word ptr [bp-0Ch], ax	;@64142
	mov	bx, word ptr [bp-2]	;@64145
	mov	es, word ptr ds:[8A78h]	;@64148
	mov	ax, word ptr es:[bx+8]	;@6414C
@@8:	mov	word ptr [bp-2], ax	;@64150
	cmp	word ptr [bp-2], 0	;@64153
	je	@@9	;@64157
	jmp	@@1	;@64159
@@9:	pop	di	;@6415C
	pop	si	;@6415D
	mov	sp, bp	;@6415E
	pop	bp	;@64160
	dec	bp	;@64161
	ret	2	;@64162
OBJ_PATCH_FIXUP_WORD:	inc	bp	;@64165
	push	bp	;@64166
	mov	bp, sp	;@64167
	dec	sp	;@64169
	dec	sp	;@6416A
	push	si	;@6416B
	push	di	;@6416C
	mov	si, word ptr [bp+0Ah]	;@6416D
	mov	di, word ptr [bp+6]	;@64170
	mov	es, word ptr ds:[8A78h]	;@64173
	mov	bx, word ptr [bp+8]	;@64177
	add	di, word ptr es:[bx]	;@6417A
	mov	es, word ptr ds:[8AB0h]	;@6417D
	mov	ax, di	;@64181
	sub	ax, word ptr es:[si+17h]	;@64183
	mov	word ptr [bp-2], ax	;@64187
	les	bx, dword ptr es:[si+13h]	;@6418A
	mov	es, word ptr es:[bx]	;@6418E
	mov	bx, word ptr [bp-2]	;@64191
	mov	ax, word ptr [bp+4]	;@64194
	add	word ptr es:[bx], ax	;@64197
	pop	di	;@6419A
	pop	si	;@6419B
	mov	sp, bp	;@6419C
	pop	bp	;@6419E
	dec	bp	;@6419F
	ret	8	;@641A0
OBJ_WRITE_FIXUP:	inc	bp	;@641A3
	push	bp	;@641A4
	mov	bp, sp	;@641A5
	sub	sp, 0Ah	;@641A7
	push	si	;@641AA
	push	di	;@641AB
	mov	si, word ptr [bp+8]	;@641AC
	mov	bx, word ptr [bp+4]	;@641AF
	mov	es, word ptr ds:[8AA0h]	;@641B2
	mov	di, word ptr es:[bx+4]	;@641B6
	mov	ax, word ptr es:[bx+2]	;@641BA
	mov	word ptr [bp-6], ax	;@641BE
	mov	ax, word ptr es:[bx+6]	;@641C1
	mov	word ptr [bp-2], ax	;@641C5
	cmp	word ptr [bp-2], 6	;@641C8
	jne	@@3	;@641CC
	push	di	;@641CE
	call	dword ptr ds:[836Ch]	;@641CF
	cmp	ax, 2	;@641D3
	jne	@@1	;@641D6
	jmp	@@7	;@641D8
@@1:	push	di	;@641DB
	call	dword ptr ds:[8334h]	;@641DC
	mov	word ptr [bp-0Ah], ax	;@641E0
	push	di	;@641E3
	call	dword ptr ds:[8350h]	;@641E4
	mov	es, word ptr ds:[8AB0h]	;@641E8
	cmp	ax, word ptr es:[si+4]	;@641EC
	jne	@@2	;@641F0
	mov	es, word ptr ds:[8A78h]	;@641F2
	mov	bx, word ptr [bp+6]	;@641F6
	mov	ax, word ptr es:[bx]	;@641F9
	add	ax, word ptr [bp-6]	;@641FC
	inc	ax	;@641FF
	inc	ax	;@64200
	sub	word ptr [bp-0Ah], ax	;@64201
@@2:	push	si	;@64204
	push	word ptr [bp+6]	;@64205
	push	word ptr [bp-6]	;@64208
	push	word ptr [bp-0Ah]	;@6420B
	call	OBJ_PATCH_FIXUP_WORD	;@6420E
	push	di	;@64211
	call	dword ptr ds:[8350h]	;@64212
	mov	es, word ptr ds:[8AB0h]	;@64216
	cmp	ax, word ptr es:[si+4]	;@6421A
	jne	@@7	;@6421E
	jmp	@@27	;@64220
@@3:	cmp	word ptr [bp-2], 1	;@64223
	je	@@4	;@64227
	cmp	word ptr [bp-2], 7	;@64229
	jne	@@5	;@6422D
@@4:	push	di	;@6422F
	call	dword ptr ds:[836Ch]	;@64230
	cmp	ax, 2	;@64234
	je	@@7	;@64237
	push	si	;@64239
	push	word ptr [bp+6]	;@6423A
	push	word ptr [bp-6]	;@6423D
	push	di	;@64240
	call	dword ptr ds:[8334h]	;@64241
	push	ax	;@64245
	call	OBJ_PATCH_FIXUP_WORD	;@64246
	jmp	short @@7	;@64249
@@5:	cmp	word ptr [bp-2], 10h	;@6424B
	jne	@@6	;@6424F
	push	si	;@64251
	push	word ptr [bp+6]	;@64252
	push	word ptr [bp-6]	;@64255
	mov	es, word ptr ds:[8A78h]	;@64258
	mov	bx, word ptr [bp+6]	;@6425C
	mov	ax, word ptr es:[bx]	;@6425F
	add	ax, word ptr [bp-6]	;@64262
	push	ax	;@64265
	call	OBJ_PATCH_FIXUP_WORD	;@64266
	jmp	short @@7	;@64269
@@6:	cmp	word ptr [bp-2], 5	;@6426B
	jne	@@7	;@6426F
	or	di, di	;@64271
	je	@@7	;@64273
	push	si	;@64275
	push	word ptr [bp+6]	;@64276
	push	word ptr [bp-6]	;@64279
	push	di	;@6427C
	call	OBJ_PATCH_FIXUP_WORD	;@6427D
	xor	di, di	;@64280
@@7:	mov	bx, word ptr [bp-2]	;@64282
	mov	al, byte ptr [bx+5546h]	;@64285
	cbw	;@64289
	mov	word ptr [bp-4], ax	;@6428A
	cmp	byte ptr ds:[1729h], 0	;@6428D
	jne	@@8	;@64292
	cmp	byte ptr ds:[1796h], 0	;@64294
	je	@@9	;@64299
@@8:	cmp	word ptr [bp-2], 1	;@6429B
	jne	@@9	;@6429F
	push	di	;@642A1
	call	dword ptr ds:[837Ch]	;@642A2
	cmp	al, 12h	;@642A6
	jne	@@9	;@642A8
	push	di	;@642AA
	call	dword ptr ds:[8384h]	;@642AB
	push	ax	;@642AF
	call	dword ptr ds:[82F0h]	;@642B0
	test	ax, 1	;@642B4
	je	@@9	;@642B7
	mov	word ptr [bp-4], 0D4h	;@642B9
@@9:	mov	ax, word ptr [bp-6]	;@642BE
	mov	cl, 8	;@642C1
	shr	ax, cl	;@642C3
	mov	dl, byte ptr [bp-4]	;@642C5
	or	dl, al	;@642C8
	mov	bx, word ptr ds:[8D60h]	;@642CA
	mov	byte ptr [bx], dl	;@642CE
	inc	word ptr ds:[8D60h]	;@642D0
	mov	al, byte ptr [bp-6]	;@642D4
	and	al, 0FFh	;@642D7
	mov	bx, word ptr ds:[8D60h]	;@642D9
	mov	byte ptr [bx], al	;@642DD
	inc	word ptr ds:[8D60h]	;@642DF
	cmp	word ptr [bp-2], 0	;@642E3
	jne	@@12	;@642E7
	push	si	;@642E9
	push	word ptr [bp+6]	;@642EA
	push	word ptr [bp-6]	;@642ED
	mov	es, word ptr ds:[65DEh]	;@642F0
	push	word ptr es:[di]	;@642F4
	call	OBJ_PATCH_FIXUP_WORD	;@642F7
	mov	es, word ptr ds:[8AB0h]	;@642FA
	cmp	word ptr es:[si+2], 0	;@642FE
	je	@@10	;@64303
	mov	bx, word ptr ds:[8D60h]	;@64305
	mov	byte ptr [bx], 14h	;@64309
	inc	word ptr ds:[8D60h]	;@6430C
	mov	bx, word ptr es:[si+2]	;@64310
	push	word ptr es:[bx+2]	;@64314
	push	cs	;@64318
	call	OBJ_PUT_INDEX_O144	;@64319
	jmp	short @@11	;@6431C
@@10:	mov	bx, word ptr ds:[8D60h]	;@6431E
	mov	byte ptr [bx], 54h	;@64322
	inc	word ptr ds:[8D60h]	;@64325
@@11:	mov	es, word ptr ds:[8AB0h]	;@64329
	mov	al, byte ptr es:[si+4]	;@6432D
	mov	bx, word ptr ds:[8D60h]	;@64331
	mov	byte ptr [bx], al	;@64335
	inc	word ptr ds:[8D60h]	;@64337
	jmp	@@27	;@6433B
@@12:	cmp	word ptr [bp-2], 5	;@6433E
	je	@@13	;@64342
	cmp	word ptr [bp-2], 10h	;@64344
	jne	@@16	;@64348
@@13:	mov	es, word ptr ds:[8AB0h]	;@6434A
	cmp	word ptr es:[si+2], 0	;@6434E
	je	@@14	;@64353
	mov	bx, word ptr ds:[8D60h]	;@64355
	mov	byte ptr [bx], 14h	;@64359
	inc	word ptr ds:[8D60h]	;@6435C
	mov	bx, word ptr es:[si+2]	;@64360
	push	word ptr es:[bx+2]	;@64364
	push	cs	;@64368
	call	OBJ_PUT_INDEX_O144	;@64369
	jmp	short @@15	;@6436C
@@14:	mov	bx, word ptr ds:[8D60h]	;@6436E
	mov	byte ptr [bx], 54h	;@64372
	inc	word ptr ds:[8D60h]	;@64375
@@15:	mov	es, word ptr ds:[8AB0h]	;@64379
	push	word ptr es:[si+4]	;@6437D
	jmp	@@26	;@64381
@@16:	mov	bx, word ptr [bp+4]	;@64384
	mov	es, word ptr ds:[8AA0h]	;@64387
	cmp	word ptr es:[bx+6], 0Ah	;@6438B
	jne	@@18	;@64390
	push	word ptr ds:[88E4h]	;@64392
	call	far ptr PM_0C221	;@64396
	mov	word ptr [bp-8], ax	;@6439B
	mov	bx, word ptr [bp-8]	;@6439E
	mov	es, word ptr ds:[8AB0h]	;@643A1
	cmp	word ptr es:[bx+2], 0	;@643A5
	je	@@17	;@643AA
	mov	bx, word ptr ds:[8D60h]	;@643AC
	mov	byte ptr [bx], 14h	;@643B0
	inc	word ptr ds:[8D60h]	;@643B3
	mov	bx, word ptr [bp-8]	;@643B7
	mov	bx, word ptr es:[bx+2]	;@643BA
	push	word ptr es:[bx+2]	;@643BE
	push	cs	;@643C2
	call	OBJ_PUT_INDEX_O144	;@643C3
	jmp	@@25	;@643C6
@@17:	mov	bx, word ptr ds:[8D60h]	;@643C9
	mov	byte ptr [bx], 54h	;@643CD
	inc	word ptr ds:[8D60h]	;@643D0
	jmp	@@25	;@643D4
	db	0E9h, 0D5h, 0	;@643D7
@@18:	mov	bx, word ptr [bp+4]	;@643DA
	mov	es, word ptr ds:[8AA0h]	;@643DD
	cmp	word ptr es:[bx+6], 0Bh	;@643E1
	jne	@@19	;@643E6
	mov	bx, word ptr ds:[8D60h]	;@643E8
	mov	byte ptr [bx], 46h	;@643EC
	inc	word ptr ds:[8D60h]	;@643EF
	push	di	;@643F3
	call	dword ptr ds:[8334h]	;@643F4
	push	ax	;@643F8
	jmp	@@26	;@643F9
@@19:	push	di	;@643FC
	call	dword ptr ds:[836Ch]	;@643FD
	dec	ax	;@64401
	mov	bx, ax	;@64402
	cmp	bx, 3	;@64404
	jbe	@@20	;@64407
	jmp	@@27	;@64409
@@20:	shl	bx, 1	;@6440C
	jmp	word ptr cs:[bx+0D37h]	;@6440E
	push	di	;@64413
	call	dword ptr ds:[8350h]	;@64414
	push	ax	;@64418
	call	far ptr PM_0C221	;@64419
	mov	word ptr [bp-8], ax	;@6441E
	push	di	;@64421
	call	dword ptr ds:[8350h]	;@64422
	cmp	ax, 0FFFFh	;@64426
	je	@@21	;@64429
	mov	bx, word ptr [bp-8]	;@6442B
	mov	es, word ptr ds:[8AB0h]	;@6442E
	cmp	word ptr es:[bx+2], 0	;@64432
	jne	@@22	;@64437
@@21:	mov	bx, word ptr ds:[8D60h]	;@64439
	mov	byte ptr [bx], 56h	;@6443D
	inc	word ptr ds:[8D60h]	;@64440
	jmp	short @@23	;@64444
@@22:	mov	bx, word ptr ds:[8D60h]	;@64446
	mov	byte ptr [bx], 16h	;@6444A
	inc	word ptr ds:[8D60h]	;@6444D
	mov	bx, word ptr [bp-8]	;@64451
	mov	es, word ptr ds:[8AB0h]	;@64454
	mov	bx, word ptr es:[bx+2]	;@64458
	push	word ptr es:[bx+2]	;@6445C
	push	cs	;@64460
	call	OBJ_PUT_INDEX_O144	;@64461
@@23:	push	di	;@64464
	call	dword ptr ds:[8334h]	;@64465
	push	ax	;@64469
	jmp	short @@26	;@6446A
	push	di	;@6446C
	call	dword ptr ds:[8350h]	;@6446D
	push	ax	;@64471
	call	far ptr PM_0C221	;@64472
	mov	word ptr [bp-8], ax	;@64477
	mov	bx, word ptr [bp-8]	;@6447A
	mov	es, word ptr ds:[8AB0h]	;@6447D
	cmp	word ptr es:[bx+2], 0	;@64481
	je	@@24	;@64486
	mov	bx, word ptr ds:[8D60h]	;@64488
	mov	byte ptr [bx], 14h	;@6448C
	inc	word ptr ds:[8D60h]	;@6448F
	mov	bx, word ptr [bp-8]	;@64493
	mov	bx, word ptr es:[bx+2]	;@64496
	push	word ptr es:[bx+2]	;@6449A
	push	cs	;@6449E
	call	OBJ_PUT_INDEX_O144	;@6449F
	jmp	short @@25	;@644A2
@@24:	mov	bx, word ptr ds:[8D60h]	;@644A4
	mov	byte ptr [bx], 54h	;@644A8
	inc	word ptr ds:[8D60h]	;@644AB
@@25:	mov	bx, word ptr [bp-8]	;@644AF
	mov	es, word ptr ds:[8AB0h]	;@644B2
	push	word ptr es:[bx+4]	;@644B6
@@26:	push	cs	;@644BA
	call	OBJ_PUT_INDEX_O144	;@644BB
@@27:	pop	di	;@644BE
	pop	si	;@644BF
	mov	sp, bp	;@644C0
	pop	bp	;@644C2
	dec	bp	;@644C3
	ret	6	;@644C4
	db	0DCh, 0Ch, 83h, 0Ch, 0DCh, 0Ch, 0DCh, 0Ch	;@644C7
OBJ_BEGIN_RECORD:	inc	bp	;@644CF
	push	bp	;@644D0
	mov	bp, sp	;@644D1
	mov	word ptr ds:[8D62h], 0	;@644D3
	mov	al, byte ptr [bp+6]	;@644D9
	push	ax	;@644DC
	call	OBJ_OUT_BYTE	;@644DD
	mov	al, byte ptr [bp+4]	;@644E0
	and	al, 0FFh	;@644E3
	push	ax	;@644E5
	call	OBJ_OUT_BYTE	;@644E6
	mov	ax, word ptr [bp+4]	;@644E9
	mov	cl, 8	;@644EC
	shr	ax, cl	;@644EE
	push	ax	;@644F0
	call	OBJ_OUT_BYTE	;@644F1
	pop	bp	;@644F4
	dec	bp	;@644F5
	ret	4	;@644F6
OBJ_OUT_BYTE:	inc	bp	;@644F9
	push	bp	;@644FA
	mov	bp, sp	;@644FB
	mov	al, byte ptr [bp+4]	;@644FD
	mov	ah, 0	;@64500
	add	word ptr ds:[8D62h], ax	;@64502
	mov	al, byte ptr [bp+4]	;@64506
	push	ax	;@64509
	call	far ptr PM_00AB4	;@6450A
	pop	bp	;@6450F
	dec	bp	;@64510
	ret	2	;@64511
OBJ_END_RECORD:	inc	bp	;@64514
	push	bp	;@64515
	mov	bp, sp	;@64516
	dec	sp	;@64518
	dec	sp	;@64519
	mov	ax, word ptr ds:[8D62h]	;@6451A
	neg	ax	;@6451D
	and	ax, 0FFh	;@6451F
	mov	word ptr [bp-2], ax	;@64522
	mov	al, byte ptr [bp-2]	;@64525
	push	ax	;@64528
	call	OBJ_OUT_BYTE	;@64529
	mov	sp, bp	;@6452C
	pop	bp	;@6452E
	dec	bp	;@6452F
	ret	;@64530
OBJ_RECORD_BUFFER_O144:	push	bp	;@64531
	mov	bp, sp	;@64532
	mov	ax, 69BAh	;@64534
	pop	bp	;@64537
	retf	;@64538
O144	ends

G64539	segment byte public 'CODE'
	db	84h, 3, 21h, 2, 17h, 2, 0FFh, 0, 60h, 0, 9Dh, 5, 72h, 5, 68h, 5	;@64539
	db	1, 5, 0DAh, 4, 63h, 8, 55h, 8, 7Dh, 0Dh, 0E5h, 0Ch, 8Ch, 0Ch, 9
	db	0Ch, 0, 0, 0, 0, 0, 0, 0
G64539	ends
	end
