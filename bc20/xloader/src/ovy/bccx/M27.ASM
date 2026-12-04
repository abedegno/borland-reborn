	.286p
	locals

G56EFF	segment byte public 'CODE'
	db	0E1h, 3, 7Fh, 3, 54h, 3, 2Ch, 3, 0FFh, 2, 0EAh, 2, 0D5h, 2, 0A0h	;@56EFF
	db	2, 8Bh, 2, 74h, 2, 5Ah, 2, 3Fh, 2, 24h, 2, 9, 2, 0EEh, 1, 0D3h
	db	1, 0ADh, 1, 0A0h, 1, 9Bh, 1, 10h, 1, 0CAh, 0, 7Dh, 0, 6Ah, 0, 40h
	db	0, 39h, 0, 1Eh, 0, 0EBh, 7, 0C7h, 7, 9Bh, 7, 7Eh, 7, 6Bh, 7, 60h
	db	7, 12h, 7, 0F5h, 6, 0E3h, 6, 97h, 6, 8Ch, 6, 51h, 6, 2Eh, 6, 1Ch
	db	6, 0Bh, 6, 0DBh, 5, 0BAh, 5, 77h, 5, 4Eh, 5, 8Bh, 4, 69h, 4, 13h
	db	4, 0F4h, 0Bh, 0B5h, 0Bh, 71h, 0Bh, 51h, 0Bh, 0CBh, 0Ah, 5Fh, 0Ah
	db	0F8h, 9, 0D2h, 9, 8Ch, 9, 73h, 9, 57h, 9, 4Eh, 9, 2Ch, 9, 0Fh
	db	9, 4, 9, 39h, 8, 20h, 8, 17h, 8, 0B5h, 0Fh, 9Fh, 0Fh, 90h, 0Fh
	db	63h, 0Fh, 2Ch, 0Fh, 0Ah, 0Fh, 0B5h, 0Eh, 9Ah, 0Eh, 90h, 0Eh, 76h
	db	0Eh, 35h, 0Eh, 0F9h, 0Dh, 0B5h, 0Dh, 96h, 0Dh, 7Bh, 0Dh, 5Dh, 0Dh
	db	54h, 0Dh, 37h, 0Dh, 0, 0Dh, 0D4h, 0Ch, 0B9h, 0Ch, 0A8h, 0Ch, 84h
	db	0Ch, 65h, 0Ch, 28h, 0Ch, 0E4h, 13h, 97h, 13h, 8Ch, 13h, 63h, 13h
	db	18h, 13h, 11h, 13h, 0EDh, 11h, 0D0h, 11h, 0B1h, 11h, 83h, 11h
	db	58h, 11h, 99h, 10h, 80h, 10h, 73h, 10h, 40h, 10h, 0F3h, 17h, 8Eh
	db	17h, 5Bh, 17h, 30h, 17h, 29h, 17h, 0FFh, 16h, 97h, 16h, 7Ah, 16h
	db	33h, 16h, 28h, 16h, 0ABh, 15h, 0A0h, 15h, 4Ch, 15h, 0E0h, 14h
	db	7Eh, 14h, 56h, 14h, 2Eh, 14h, 0D8h, 1Bh, 0AAh, 1Bh, 8Dh, 1Bh, 72h
	db	1Bh, 59h, 1Bh, 2Dh, 1Bh, 22h, 1Bh, 0FFh, 1Ah, 0F4h, 1Ah, 0AAh
	db	1Ah, 9Fh, 1Ah, 88h, 1Ah, 70h, 1Ah, 65h, 1Ah, 3Ah, 1Ah, 0ADh, 19h
	db	96h, 19h, 8Ch, 19h, 7Dh, 19h, 3Ch, 19h, 0D3h, 18h, 0C6h, 18h, 57h
	db	18h, 0BCh, 1Fh, 7Dh, 1Fh, 72h, 1Fh, 39h, 1Fh, 2Eh, 1Fh, 0F6h, 1Eh
	db	0D5h, 1Eh, 0A4h, 1Eh, 76h, 1Eh, 64h, 1Eh, 44h, 1Eh, 0EAh, 1Dh
	db	64h, 1Dh, 0EDh, 1Ch, 0E2h, 1Ch, 0B1h, 1Ch, 53h, 1Ch, 2Dh, 1Ch
	db	18h, 1Ch, 39h, 23h, 0Ah, 23h, 0CBh, 22h, 0B2h, 22h, 90h, 22h, 81h
	db	'"`"C"', 0E2h, 21h, 0B0h, 21h, 8Eh, 21h, 0FFh, 20h, 0BCh, 20h
	db	97h, 20h, 83h, ' Q 7 ', 0F6h, 27h, 0ADh, 27h, 69h, 27h, 57h, 27h
	db	4Fh, 27h, 44h, 27h, 2Ch, 27h, 1Bh, 27h, 0CEh, 26h, 0BFh, '&b&M%'
	db	0Fh, 24h, 90h, '+i+b+U+', 0E9h, 2Ah, 0D6h, 2Ah, 0C2h, 2Ah, 0B1h
	db	'*k*]*+*', 1Fh, '*X)', 0B8h, '(P((("(', 9, 28h, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G56EFF	ends

O128	segment para public 'CODE'
	assume	cs:O128
L570D0:	push	bp	;@570D0
	mov	bp, sp	;@570D1
	xor	ax, ax	;@570D3
	push	ax	;@570D5
	push	word ptr [bp+8]	;@570D6
	push	word ptr [bp+6]	;@570D9
	push	ax	;@570DC
	mov	ax, 2	;@570DD
	push	ax	;@570E0
	call	STEVALN	;@570E1
	pop	bp	;@570E4
	retf	4	;@570E5
STEVALN:	inc	bp	;@570E8
	push	bp	;@570E9
	mov	bp, sp	;@570EA
	sub	sp, 0Ah	;@570EC
	push	si	;@570EF
	push	di	;@570F0
	cmp	sp, 912Ch	;@570F1
	jae	@@1	;@570F5
	mov	ax, 6	;@570F7
	push	ax	;@570FA
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@570FB
	inc	sp	;@57100
	inc	sp	;@57101
@@1:	push	word ptr [bp+0Ah]	;@57102
	push	word ptr [bp+4]	;@57105
	call	STUNARY	;@57108
	mov	di, ax	;@5710B
	or	di, di	;@5710D
	jne	@@2	;@5710F
	xor	ax, ax	;@57111
	jmp	@@30	;@57113
@@2:	mov	bx, word ptr [bp+0Ch]	;@57116
	mov	al, byte ptr [bx+3556h]	;@57119
	cbw	;@5711D
	mov	word ptr [bp-4], ax	;@5711E
@@3:	cmp	word ptr ds:[847Ch], 29h	;@57121
	jle	@@4	;@57126
	jmp	@@29	;@57128
@@4:	cmp	word ptr [bp+8], 4	;@5712B
	jne	@@5	;@5712F
	cmp	word ptr ds:[847Ch], 0Ah	;@57131
	jne	@@5	;@57136
	jmp	@@29	;@57138
@@5:	cmp	word ptr [bp+8], 2	;@5713B
	jne	@@6	;@5713F
	cmp	word ptr ds:[847Ch], 8	;@57141
	jne	@@6	;@57146
	jmp	@@29	;@57148
@@6:	cmp	word ptr [bp+8], 3	;@5714B
	jne	@@7	;@5714F
	cmp	word ptr ds:[847Ch], 21h	;@57151
	jne	@@7	;@57156
	jmp	@@29	;@57158
@@7:	mov	bx, word ptr ds:[847Ch]	;@5715B
	mov	al, byte ptr [bx+3502h]	;@5715F
	cbw	;@57163
	mov	word ptr [bp-0Ah], ax	;@57164
	cmp	word ptr [bp-0Ah], 0	;@57167
	jne	@@8	;@5716B
	jmp	@@29	;@5716D
@@8:	mov	bx, word ptr ds:[847Ch]	;@57170
	mov	al, byte ptr [bx+352Ch]	;@57174
	cbw	;@57178
	mov	word ptr [bp-8], ax	;@57179
	mov	ax, word ptr ds:[79EFh]	;@5717C
	mov	word ptr [bp-6], ax	;@5717F
	mov	word ptr ds:[68DAh], ax	;@57182
	mov	ax, word ptr [bp-8]	;@57185
	cmp	ax, word ptr [bp+6]	;@57188
	je	@@12	;@5718B
	cmp	word ptr [bp+0Ch], 7	;@5718D
	jl	@@12	;@57191
	cmp	word ptr [bp-0Ah], 7	;@57193
	jl	@@12	;@57197
	cmp	word ptr [bp+0Ch], 0Ch	;@57199
	jg	@@9	;@5719D
	cmp	word ptr [bp-0Ah], 0Ch	;@5719F
	jg	@@9	;@571A3
	jmp	short @@11	;@571A5
@@9:	cmp	word ptr [bp+0Ch], 0Dh	;@571A7
	jne	@@10	;@571AB
	cmp	word ptr [bp-0Ah], 0Ch	;@571AD
	je	@@11	;@571B1
@@10:	cmp	word ptr [bp+0Ch], 0Ch	;@571B3
	jne	@@12	;@571B7
	cmp	word ptr [bp-0Ah], 0Dh	;@571B9
	jne	@@12	;@571BD
@@11:	mov	ax, 161h	;@571BF
	push	ax	;@571C2
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@571C3
	inc	sp	;@571C8
	inc	sp	;@571C9
@@12:	mov	ax, word ptr [bp+0Ch]	;@571CA
	cmp	ax, word ptr [bp-0Ah]	;@571CD
	jle	@@13	;@571D0
	jmp	@@29	;@571D2
@@13:	mov	ax, word ptr [bp+0Ch]	;@571D5
	cmp	ax, word ptr [bp-0Ah]	;@571D8
	jne	@@14	;@571DB
	cmp	word ptr [bp-4], 1	;@571DD
	jne	@@14	;@571E1
	jmp	@@29	;@571E3
@@14:	cmp	word ptr [bp-8], 25h	;@571E6
	je	@@15	;@571EA
	jmp	@@23	;@571EC
@@15:	cmp	byte ptr ds:[7A19h], 0	;@571EF
	je	@@16	;@571F4
	mov	byte ptr ds:[7A19h], 0	;@571F6
	mov	ax, word ptr ds:[847Ch]	;@571FB
	jmp	short @@17	;@571FE
@@16:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@57200
@@17:	xor	ax, ax	;@57205
	push	ax	;@57207
	push	ax	;@57208
	mov	ax, 3	;@57209
	push	ax	;@5720C
	xor	ax, ax	;@5720D
	push	ax	;@5720F
	push	word ptr [bp+4]	;@57210
	call	STEVALN	;@57213
	mov	si, ax	;@57216
	or	si, si	;@57218
	jne	@@18	;@5721A
	xor	ax, ax	;@5721C
	jmp	@@30	;@5721E
@@18:	cmp	word ptr ds:[847Ch], 21h	;@57221
	je	@@19	;@57226
	xor	ax, ax	;@57228
	xor	dx, dx	;@5722A
	push	ax	;@5722C
	push	dx	;@5722D
	mov	ax, 2Bh	;@5722E
	push	ax	;@57231
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@57232
	add	sp, 6	;@57237
	xor	ax, ax	;@5723A
	jmp	@@30	;@5723C
@@19:	cmp	byte ptr ds:[7A19h], 0	;@5723F
	je	@@20	;@57244
	mov	byte ptr ds:[7A19h], 0	;@57246
	mov	ax, word ptr ds:[847Ch]	;@5724B
	jmp	short @@21	;@5724E
@@20:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@57250
@@21:	mov	al, byte ptr ds:[3522h]	;@57255
	cbw	;@57258
	push	ax	;@57259
	xor	ax, ax	;@5725A
	push	ax	;@5725C
	push	word ptr [bp+8]	;@5725D
	push	ax	;@57260
	push	word ptr [bp+4]	;@57261
	call	STEVALN	;@57264
	mov	word ptr [bp-2], ax	;@57267
	cmp	word ptr [bp-2], 0	;@5726A
	jne	@@22	;@5726E
	xor	ax, ax	;@57270
	jmp	@@30	;@57272
@@22:	mov	ax, word ptr [bp-6]	;@57275
	mov	word ptr ds:[68DAh], ax	;@57278
	mov	ax, 26h	;@5727B
	push	ax	;@5727E
	push	si	;@5727F
	push	word ptr [bp-2]	;@57280
	nop	;@57283
	push	cs	;@57284
	db	0E8h, 8Ah, 1Ch	; call L58F12	;@57285
	mov	si, ax	;@57288
	mov	ax, 25h	;@5728A
	push	ax	;@5728D
	push	di	;@5728E
	push	si	;@5728F
	nop	;@57290
	push	cs	;@57291
	db	0E8h, 7Dh, 1Ch	; call L58F12	;@57292
	mov	di, ax	;@57295
	jmp	@@3	;@57297
@@23:	cmp	byte ptr ds:[7A19h], 0	;@5729A
	je	@@24	;@5729F
	mov	byte ptr ds:[7A19h], 0	;@572A1
	mov	ax, word ptr ds:[847Ch]	;@572A6
	jmp	short @@25	;@572A9
@@24:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@572AB
@@25:	push	word ptr [bp-0Ah]	;@572B0
	xor	ax, ax	;@572B3
	push	ax	;@572B5
	push	word ptr [bp+8]	;@572B6
	push	word ptr [bp-8]	;@572B9
	push	word ptr [bp+4]	;@572BC
	call	STEVALN	;@572BF
	mov	si, ax	;@572C2
	or	si, si	;@572C4
	jne	@@26	;@572C6
	xor	ax, ax	;@572C8
	jmp	short @@30	;@572CA
@@26:	mov	ax, word ptr [bp-6]	;@572CC
	mov	word ptr ds:[68DAh], ax	;@572CF
	cmp	word ptr [bp-8], 2Ah	;@572D2
	jne	@@28	;@572D6
	cmp	word ptr [bp+8], 1	;@572D8
	jne	@@27	;@572DC
	mov	ax, 2Bh	;@572DE
	push	ax	;@572E1
	push	word ptr ds:[79FEh]	;@572E2
	push	di	;@572E6
	push	si	;@572E7
	call	dword ptr ds:[82D4h]	;@572E8
	mov	di, ax	;@572EC
	jmp	@@3	;@572EE
@@27:	mov	ax, 2Ah	;@572F1
	push	ax	;@572F4
	mov	es, word ptr ds:[83A2h]	;@572F5
	push	word ptr es:[si+8]	;@572F9
	push	di	;@572FD
	push	si	;@572FE
	call	dword ptr ds:[82D4h]	;@572FF
	mov	di, ax	;@57303
	jmp	@@3	;@57305
@@28:	push	word ptr [bp-8]	;@57308
	push	di	;@5730B
	push	si	;@5730C
	nop	;@5730D
	push	cs	;@5730E
	db	0E8h, 0, 1Ch	; call L58F12	;@5730F
	mov	di, ax	;@57312
	jmp	@@3	;@57314
@@29:	mov	ax, di	;@57317
@@30:	pop	di	;@57319
	pop	si	;@5731A
	mov	sp, bp	;@5731B
	pop	bp	;@5731D
	dec	bp	;@5731E
	ret	0Ah	;@5731F
STUNARY:	inc	bp	;@57322
	push	bp	;@57323
	mov	bp, sp	;@57324
	sub	sp, 6	;@57326
	push	si	;@57329
	push	di	;@5732A
	mov	ax, word ptr ds:[79EFh]	;@5732B
	mov	word ptr ds:[68DAh], ax	;@5732E
	cmp	word ptr [bp+6], 0	;@57331
	je	@@1	;@57335
	jmp	@@114	;@57337
@@1:	mov	ax, word ptr ds:[847Ch]	;@5733A
	cmp	ax, 2Ch	;@5733D
	jne	@@2	;@57340
	jmp	@@56	;@57342
@@2:	jg	@@13	;@57345
	cmp	ax, 18h	;@57347
	jne	@@3	;@5734A
	jmp	@@22	;@5734C
@@3:	jg	@@9	;@5734F
	cmp	ax, 16h	;@57351
	jne	@@4	;@57354
	jmp	@@34	;@57356
@@4:	jg	@@7	;@57359
	cmp	ax, 1	;@5735B
	jne	@@5	;@5735E
	jmp	@@81	;@57360
@@5:	cmp	ax, 9	;@57363
	jne	@@6	;@57366
	jmp	@@93	;@57368
@@6:	jmp	@@113	;@5736B
@@7:	cmp	ax, 17h	;@5736E
	jne	@@8	;@57371
	jmp	@@30	;@57373
@@8:	jmp	@@113	;@57376
@@9:	cmp	ax, 1Bh	;@57379
	jne	@@10	;@5737C
	jmp	@@26	;@5737E
@@10:	cmp	ax, 2Ah	;@57381
	jne	@@11	;@57384
	jmp	@@40	;@57386
@@11:	cmp	ax, 2Bh	;@57389
	jne	@@12	;@5738C
	jmp	@@44	;@5738E
@@12:	jmp	@@113	;@57391
@@13:	cmp	ax, 32h	;@57394
	jne	@@14	;@57397
	jmp	@@101	;@57399
@@14:	jg	@@18	;@5739C
	cmp	ax, 2Dh	;@5739E
	jne	@@15	;@573A1
	jmp	@@48	;@573A3
@@15:	cmp	ax, 2Eh	;@573A6
	jne	@@16	;@573A9
	jmp	@@52	;@573AB
@@16:	cmp	ax, 31h	;@573AE
	jne	@@17	;@573B1
	jmp	@@98	;@573B3
@@17:	jmp	@@113	;@573B6
@@18:	cmp	ax, 33h	;@573B9
	jne	@@19	;@573BC
	jmp	@@104	;@573BE
@@19:	cmp	ax, 34h	;@573C1
	jne	@@20	;@573C4
	jmp	@@108	;@573C6
@@20:	cmp	ax, 65h	;@573C9
	jne	@@21	;@573CC
	jmp	@@101	;@573CE
@@21:	jmp	@@113	;@573D1
@@22:	cmp	byte ptr ds:[7A19h], 0	;@573D4
	je	@@23	;@573D9
	mov	byte ptr ds:[7A19h], 0	;@573DB
	mov	ax, word ptr ds:[847Ch]	;@573E0
	jmp	short @@24	;@573E3
@@23:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@573E5
@@24:	xor	ax, ax	;@573EA
	push	ax	;@573EC
	push	word ptr [bp+4]	;@573ED
	call	STUNARY	;@573F0
	mov	si, ax	;@573F3
	or	si, si	;@573F5
	jne	@@25	;@573F7
	xor	ax, ax	;@573F9
	jmp	@@154	;@573FB
@@25:	mov	ax, 31h	;@573FE
	push	ax	;@57401
	push	si	;@57402
	xor	ax, ax	;@57403
	push	ax	;@57405
	nop	;@57406
	push	cs	;@57407
	db	0E8h, 7, 1Bh	; call L58F12	;@57408
	jmp	@@115	;@5740B
@@26:	cmp	byte ptr ds:[7A19h], 0	;@5740E
	je	@@27	;@57413
	mov	byte ptr ds:[7A19h], 0	;@57415
	mov	ax, word ptr ds:[847Ch]	;@5741A
	jmp	short @@28	;@5741D
@@27:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5741F
@@28:	xor	ax, ax	;@57424
	push	ax	;@57426
	push	word ptr [bp+4]	;@57427
	call	STUNARY	;@5742A
	mov	si, ax	;@5742D
	or	si, si	;@5742F
	jne	@@29	;@57431
	xor	ax, ax	;@57433
	jmp	@@154	;@57435
@@29:	mov	ax, 32h	;@57438
	push	ax	;@5743B
	push	si	;@5743C
	xor	ax, ax	;@5743D
	push	ax	;@5743F
	nop	;@57440
	push	cs	;@57441
	db	0E8h, 0CDh, 1Ah	; call L58F12	;@57442
	jmp	@@115	;@57445
@@30:	cmp	byte ptr ds:[7A19h], 0	;@57448
	je	@@31	;@5744D
	mov	byte ptr ds:[7A19h], 0	;@5744F
	mov	ax, word ptr ds:[847Ch]	;@57454
	jmp	short @@32	;@57457
@@31:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@57459
@@32:	xor	ax, ax	;@5745E
	push	ax	;@57460
	push	word ptr [bp+4]	;@57461
	call	STUNARY	;@57464
	mov	si, ax	;@57467
	or	si, si	;@57469
	jne	@@33	;@5746B
	xor	ax, ax	;@5746D
	jmp	@@154	;@5746F
@@33:	mov	ax, 2Eh	;@57472
	push	ax	;@57475
	push	si	;@57476
	xor	ax, ax	;@57477
	push	ax	;@57479
	nop	;@5747A
	push	cs	;@5747B
	db	0E8h, 93h, 1Ah	; call L58F12	;@5747C
	jmp	@@115	;@5747F
@@34:	cmp	byte ptr ds:[7A19h], 0	;@57482
	je	@@35	;@57487
	mov	byte ptr ds:[7A19h], 0	;@57489
	mov	ax, word ptr ds:[847Ch]	;@5748E
	jmp	short @@36	;@57491
@@35:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@57493
@@36:	xor	ax, ax	;@57498
	push	ax	;@5749A
	push	word ptr [bp+4]	;@5749B
	call	STUNARY	;@5749E
	mov	si, ax	;@574A1
	or	si, si	;@574A3
	jne	@@37	;@574A5
	xor	ax, ax	;@574A7
	jmp	@@154	;@574A9
@@37:	mov	es, word ptr ds:[83A2h]	;@574AC
	cmp	word ptr es:[si+2], 0	;@574B0
	jne	@@38	;@574B5
	jmp	@@116	;@574B7
@@38:	push	si	;@574BA
	mov	ax, 10h	;@574BB
	push	ax	;@574BE
	db	0E8h, 0Dh, 19h	; call STCVTB	;@574BF
	or	ax, ax	;@574C2
	je	@@39	;@574C4
	nop	;@574C6
	push	cs	;@574C7
	db	0E8h, 0B1h, 17h	; call L58C7C	;@574C8
	jmp	@@115	;@574CB
@@39:	push	si	;@574CE
	db	0E8h, 0D5h, 15h	; call STCVT6	;@574CF
	mov	si, ax	;@574D2
	jmp	@@116	;@574D4
@@40:	cmp	byte ptr ds:[7A19h], 0	;@574D7
	je	@@41	;@574DC
	mov	byte ptr ds:[7A19h], 0	;@574DE
	mov	ax, word ptr ds:[847Ch]	;@574E3
	jmp	short @@42	;@574E6
@@41:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@574E8
@@42:	xor	ax, ax	;@574ED
	push	ax	;@574EF
	push	word ptr [bp+4]	;@574F0
	call	STUNARY	;@574F3
	mov	si, ax	;@574F6
	or	si, si	;@574F8
	jne	@@43	;@574FA
	xor	ax, ax	;@574FC
	jmp	@@154	;@574FE
@@43:	mov	ax, 30h	;@57501
	push	ax	;@57504
	push	si	;@57505
	xor	ax, ax	;@57506
	push	ax	;@57508
	nop	;@57509
	push	cs	;@5750A
	db	0E8h, 4, 1Ah	; call L58F12	;@5750B
	jmp	@@115	;@5750E
@@44:	cmp	byte ptr ds:[7A19h], 0	;@57511
	je	@@45	;@57516
	mov	byte ptr ds:[7A19h], 0	;@57518
	mov	ax, word ptr ds:[847Ch]	;@5751D
	jmp	short @@46	;@57520
@@45:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@57522
@@46:	xor	ax, ax	;@57527
	push	ax	;@57529
	push	word ptr [bp+4]	;@5752A
	call	STUNARY	;@5752D
	mov	si, ax	;@57530
	or	si, si	;@57532
	jne	@@47	;@57534
	xor	ax, ax	;@57536
	jmp	@@154	;@57538
@@47:	mov	ax, 2Fh	;@5753B
	push	ax	;@5753E
	push	si	;@5753F
	xor	ax, ax	;@57540
	push	ax	;@57542
	nop	;@57543
	push	cs	;@57544
	db	0E8h, 0CAh, 19h	; call L58F12	;@57545
	jmp	@@115	;@57548
@@48:	cmp	byte ptr ds:[7A19h], 0	;@5754B
	je	@@49	;@57550
	mov	byte ptr ds:[7A19h], 0	;@57552
	mov	ax, word ptr ds:[847Ch]	;@57557
	jmp	short @@50	;@5755A
@@49:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5755C
@@50:	xor	ax, ax	;@57561
	push	ax	;@57563
	push	word ptr [bp+4]	;@57564
	call	STUNARY	;@57567
	mov	si, ax	;@5756A
	or	si, si	;@5756C
	jne	@@51	;@5756E
	xor	ax, ax	;@57570
	jmp	@@154	;@57572
@@51:	push	word ptr ds:[79FEh]	;@57575
	xor	ax, ax	;@57579
	mov	dx, 1	;@5757B
	push	ax	;@5757E
	push	dx	;@5757F
	call	dword ptr ds:[82D0h]	;@57580
	mov	di, ax	;@57584
	mov	ax, 13h	;@57586
	push	ax	;@57589
	push	si	;@5758A
	push	di	;@5758B
	nop	;@5758C
	push	cs	;@5758D
	db	0E8h, 81h, 19h	; call L58F12	;@5758E
	jmp	@@115	;@57591
@@52:	cmp	byte ptr ds:[7A19h], 0	;@57594
	je	@@53	;@57599
	mov	byte ptr ds:[7A19h], 0	;@5759B
	mov	ax, word ptr ds:[847Ch]	;@575A0
	jmp	short @@54	;@575A3
@@53:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@575A5
@@54:	xor	ax, ax	;@575AA
	push	ax	;@575AC
	push	word ptr [bp+4]	;@575AD
	call	STUNARY	;@575B0
	mov	si, ax	;@575B3
	or	si, si	;@575B5
	jne	@@55	;@575B7
	xor	ax, ax	;@575B9
	jmp	@@154	;@575BB
@@55:	push	word ptr ds:[79FEh]	;@575BE
	xor	ax, ax	;@575C2
	mov	dx, 1	;@575C4
	push	ax	;@575C7
	push	dx	;@575C8
	call	dword ptr ds:[82D0h]	;@575C9
	mov	di, ax	;@575CD
	mov	ax, 14h	;@575CF
	push	ax	;@575D2
	push	si	;@575D3
	push	di	;@575D4
	nop	;@575D5
	push	cs	;@575D6
	db	0E8h, 38h, 19h	; call L58F12	;@575D7
	jmp	@@115	;@575DA
@@56:	cmp	byte ptr ds:[7A19h], 0	;@575DD
	je	@@57	;@575E2
	mov	byte ptr ds:[7A19h], 0	;@575E4
	mov	ax, word ptr ds:[847Ch]	;@575E9
	jmp	short @@58	;@575EC
@@57:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@575EE
@@58:	cmp	ax, 1	;@575F3
	je	@@59	;@575F6
	jmp	@@71	;@575F8
@@59:	cmp	byte ptr ds:[7A19h], 0	;@575FB
	je	@@60	;@57600
	mov	byte ptr ds:[7A19h], 0	;@57602
	mov	ax, word ptr ds:[847Ch]	;@57607
	jmp	short @@61	;@5760A
@@60:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5760C
@@61:	push	ax	;@57611
	db	9Ah, 20h, 0, 0F8h, 3	; lcall 0x3f8, 0x20	;@57612
	or	ax, ax	;@57617
	je	@@66	;@57619
	nop	;@5761B
	push	cs	;@5761C
	db	0E8h, 0E1h, 7	; call L57E01	;@5761D
	mov	word ptr [bp-6], ax	;@57620
	cmp	word ptr [bp-6], 0	;@57623
	jne	@@62	;@57627
	xor	ax, ax	;@57629
	jmp	@@154	;@5762B
@@62:	push	word ptr [bp-6]	;@5762E
	call	dword ptr ds:[8380h]	;@57631
	mov	word ptr ds:[8487h], 0	;@57635
	mov	word ptr ds:[8485h], ax	;@5763B
	or	ax, word ptr ds:[8487h]	;@5763E
	jne	@@63	;@57642
	mov	ax, 14h	;@57644
	push	ax	;@57647
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@57648
	inc	sp	;@5764D
	inc	sp	;@5764E
@@63:	mov	es, word ptr ds:[65B6h]	;@5764F
	mov	bx, word ptr [bp-6]	;@57653
	cmp	byte ptr es:[bx], 11h	;@57656
	jne	@@64	;@5765A
	cmp	byte ptr es:[bx+9], 0	;@5765C
	je	@@64	;@57661
	mov	word ptr [bp-2], 8	;@57663
	jmp	short @@65	;@57668
@@64:	mov	word ptr [bp-2], 6	;@5766A
@@65:	push	word ptr [bp-2]	;@5766F
	call	dword ptr ds:[8324h]	;@57672
	push	ax	;@57676
	push	word ptr ds:[8487h]	;@57677
	push	word ptr ds:[8485h]	;@5767B
	call	dword ptr ds:[82D0h]	;@5767F
	jmp	@@115	;@57683
@@66:	xor	ax, ax	;@57686
	push	ax	;@57688
	push	ax	;@57689
	push	ax	;@5768A
	push	ax	;@5768B
	push	ax	;@5768C
	call	STEVALN	;@5768D
	mov	di, ax	;@57690
	or	di, di	;@57692
	jne	@@67	;@57694
	xor	ax, ax	;@57696
	jmp	@@154	;@57698
@@67:	cmp	word ptr ds:[847Ch], 2	;@5769B
	je	@@68	;@576A0
	xor	ax, ax	;@576A2
	xor	dx, dx	;@576A4
	push	ax	;@576A6
	push	dx	;@576A7
	mov	ax, 2Bh	;@576A8
	push	ax	;@576AB
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@576AC
	add	sp, 6	;@576B1
	xor	ax, ax	;@576B4
	jmp	@@154	;@576B6
@@68:	cmp	byte ptr ds:[7A19h], 0	;@576B9
	je	@@69	;@576BE
	mov	byte ptr ds:[7A19h], 0	;@576C0
	mov	ax, word ptr ds:[847Ch]	;@576C5
	jmp	short @@70	;@576C8
@@69:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@576CA
@@70:	jmp	short @@72	;@576CF
@@71:	xor	ax, ax	;@576D1
	push	ax	;@576D3
	push	word ptr [bp+4]	;@576D4
	call	STUNARY	;@576D7
	mov	di, ax	;@576DA
	or	di, di	;@576DC
	jne	@@72	;@576DE
	xor	ax, ax	;@576E0
	jmp	@@154	;@576E2
@@72:	mov	es, word ptr ds:[83A2h]	;@576E5
	cmp	word ptr es:[di], 32h	;@576E9
	jne	@@74	;@576ED
	mov	bx, word ptr es:[di+0Ah]	;@576EF
	cmp	word ptr es:[bx+2], 11h	;@576F3
	je	@@73	;@576F8
	mov	bx, word ptr es:[di+0Ah]	;@576FA
	cmp	word ptr es:[bx+2], 12h	;@576FE
	jne	@@74	;@57703
@@73:	mov	es, word ptr ds:[83A2h]	;@57705
	mov	bx, word ptr es:[di+0Ah]	;@57709
	mov	ax, word ptr es:[bx+8]	;@5770D
	jmp	short @@76	;@57711
@@74:	mov	es, word ptr ds:[83A2h]	;@57713
	cmp	word ptr es:[di], 33h	;@57717
	jne	@@75	;@5771B
	mov	ax, 100h	;@5771D
	push	ax	;@57720
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@57721
	inc	sp	;@57726
	inc	sp	;@57727
	mov	ax, word ptr ds:[79FEh]	;@57728
	jmp	short @@76	;@5772B
@@75:	mov	es, word ptr ds:[83A2h]	;@5772D
	mov	ax, word ptr es:[di+8]	;@57731
@@76:	mov	word ptr [bp-6], ax	;@57735
	mov	es, word ptr ds:[65B6h]	;@57738
	mov	bx, word ptr [bp-6]	;@5773C
	cmp	byte ptr es:[bx], 12h	;@5773F
	jne	@@77	;@57743
	mov	ax, 101h	;@57745
	push	ax	;@57748
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@57749
	inc	sp	;@5774E
	inc	sp	;@5774F
	mov	word ptr ds:[8487h], 0	;@57750
	mov	word ptr ds:[8485h], 1	;@57756
	jmp	short @@78	;@5775C
@@77:	push	word ptr [bp-6]	;@5775E
	call	dword ptr ds:[8380h]	;@57761
	mov	word ptr ds:[8487h], 0	;@57765
	mov	word ptr ds:[8485h], ax	;@5776B
	or	ax, word ptr ds:[8487h]	;@5776E
	jne	@@78	;@57772
	mov	ax, 14h	;@57774
	push	ax	;@57777
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@57778
	inc	sp	;@5777D
	inc	sp	;@5777E
@@78:	mov	es, word ptr ds:[65B6h]	;@5777F
	mov	bx, word ptr [bp-6]	;@57783
	cmp	byte ptr es:[bx], 11h	;@57786
	jne	@@79	;@5778A
	cmp	byte ptr es:[bx+9], 0	;@5778C
	je	@@79	;@57791
	mov	word ptr [bp-2], 8	;@57793
	jmp	short @@80	;@57798
@@79:	mov	word ptr [bp-2], 6	;@5779A
@@80:	push	word ptr [bp-2]	;@5779F
	call	dword ptr ds:[8324h]	;@577A2
	push	ax	;@577A6
	push	word ptr ds:[8487h]	;@577A7
	push	word ptr ds:[8485h]	;@577AB
	call	dword ptr ds:[82D0h]	;@577AF
	jmp	@@115	;@577B3
@@81:	cmp	byte ptr ds:[7A19h], 0	;@577B6
	je	@@82	;@577BB
	mov	byte ptr ds:[7A19h], 0	;@577BD
	mov	ax, word ptr ds:[847Ch]	;@577C2
	jmp	short @@83	;@577C5
@@82:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@577C7
@@83:	push	ax	;@577CC
	db	9Ah, 20h, 0, 0F8h, 3	; lcall 0x3f8, 0x20	;@577CD
	or	ax, ax	;@577D2
	je	@@88	;@577D4
	nop	;@577D6
	push	cs	;@577D7
	db	0E8h, 26h, 6	; call L57E01	;@577D8
	mov	word ptr [bp-6], ax	;@577DB
	cmp	word ptr [bp-6], 0	;@577DE
	jne	@@84	;@577E2
	xor	ax, ax	;@577E4
	jmp	@@154	;@577E6
@@84:	xor	ax, ax	;@577E9
	push	ax	;@577EB
	push	word ptr [bp+4]	;@577EC
	call	STUNARY	;@577EF
	mov	si, ax	;@577F2
	or	si, si	;@577F4
	jne	@@85	;@577F6
	xor	ax, ax	;@577F8
	jmp	@@154	;@577FA
@@85:	push	si	;@577FD
	push	word ptr [bp-6]	;@577FE
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@57801
	mov	di, ax	;@57806
	or	di, di	;@57808
	jne	@@87	;@5780A
	mov	es, word ptr ds:[83A2h]	;@5780C
	cmp	word ptr es:[si+2], 0Ch	;@57810
	jne	@@86	;@57815
	mov	ax, 14h	;@57817
	push	ax	;@5781A
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5781B
	inc	sp	;@57820
	inc	sp	;@57821
	jmp	@@116	;@57822
@@86:	db	0E8h, 0A6h, 0Dh	; call REPORT_INCOMPATIBLE_TYPE	;@57825
	jmp	@@116	;@57828
@@87:	mov	si, di	;@5782B
	jmp	@@116	;@5782D
@@88:	xor	ax, ax	;@57830
	push	ax	;@57832
	push	ax	;@57833
	push	ax	;@57834
	push	ax	;@57835
	push	word ptr [bp+4]	;@57836
	call	STEVALN	;@57839
	mov	si, ax	;@5783C
	or	si, si	;@5783E
	jne	@@89	;@57840
	xor	ax, ax	;@57842
	jmp	@@154	;@57844
@@89:	cmp	word ptr ds:[847Ch], 2	;@57847
	je	@@90	;@5784C
	xor	ax, ax	;@5784E
	xor	dx, dx	;@57850
	push	ax	;@57852
	push	dx	;@57853
	mov	ax, 2Bh	;@57854
	push	ax	;@57857
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@57858
	add	sp, 6	;@5785D
	xor	ax, ax	;@57860
	jmp	@@154	;@57862
@@90:	cmp	byte ptr ds:[7A19h], 0	;@57865
	je	@@91	;@5786A
	mov	byte ptr ds:[7A19h], 0	;@5786C
	mov	ax, word ptr ds:[847Ch]	;@57871
	jmp	short @@92	;@57874
@@91:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@57876
@@92:	jmp	@@116	;@5787B
@@93:	cmp	byte ptr ds:[1715h], 1	;@5787E
	je	@@94	;@57883
	mov	ax, word ptr ds:[69B8h]	;@57885
	cmp	ax, word ptr ds:[8810h]	;@57888
	je	@@94	;@5788C
	mov	bx, word ptr ds:[8848h]	;@5788E
	mov	es, word ptr ds:[65DEh]	;@57892
	mov	bx, word ptr es:[bx+8]	;@57896
	mov	es, word ptr ds:[65B6h]	;@5789A
	test	byte ptr es:[bx+8], 4	;@5789E
	jne	@@95	;@578A3
@@94:	mov	ax, 2Bh	;@578A5
	push	ax	;@578A8
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@578A9
	inc	sp	;@578AE
	inc	sp	;@578AF
@@95:	mov	al, 7	;@578B0
	push	ax	;@578B2
	push	word ptr ds:[79FEh]	;@578B3
	xor	ax, ax	;@578B7
	push	ax	;@578B9
	db	9Ah, 25h, 0, 28h, 4	; lcall 0x428, 0x25	;@578BA
	mov	si, ax	;@578BF
	mov	ax, 32h	;@578C1
	push	ax	;@578C4
	push	si	;@578C5
	xor	ax, ax	;@578C6
	push	ax	;@578C8
	nop	;@578C9
	push	cs	;@578CA
	db	0E8h, 44h, 16h	; call L58F12	;@578CB
	mov	si, ax	;@578CE
	cmp	byte ptr ds:[7A19h], 0	;@578D0
	je	@@96	;@578D5
	mov	byte ptr ds:[7A19h], 0	;@578D7
	mov	ax, word ptr ds:[847Ch]	;@578DC
	jmp	short @@97	;@578DF
@@96:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@578E1
@@97:	jmp	@@116	;@578E6
@@98:	mov	ax, word ptr ds:[8485h]	;@578E9
	mov	word ptr [bp+6], ax	;@578EC
	cmp	byte ptr ds:[7A19h], 0	;@578EF
	je	@@99	;@578F4
	mov	byte ptr ds:[7A19h], 0	;@578F6
	mov	ax, word ptr ds:[847Ch]	;@578FB
	jmp	short @@100	;@578FE
@@99:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@57900
@@100:	jmp	@@114	;@57905
@@101:	mov	al, byte ptr ds:[847Eh]	;@57908
	cbw	;@5790B
	push	ax	;@5790C
	call	dword ptr ds:[8324h]	;@5790D
	push	ax	;@57911
	push	word ptr ds:[8487h]	;@57912
	push	word ptr ds:[8485h]	;@57916
	call	dword ptr ds:[82D0h]	;@5791A
	mov	si, ax	;@5791E
	cmp	byte ptr ds:[7A19h], 0	;@57920
	je	@@102	;@57925
	mov	byte ptr ds:[7A19h], 0	;@57927
	mov	ax, word ptr ds:[847Ch]	;@5792C
	jmp	short @@103	;@5792F
@@102:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@57931
@@103:	jmp	@@116	;@57936
@@104:	cmp	byte ptr ds:[79ECh], 0	;@57939
	je	@@105	;@5793E
	cmp	byte ptr ds:[1715h], 1	;@57940
	jne	@@105	;@57945
	xor	ax, ax	;@57947
	xor	dx, dx	;@57949
	push	ax	;@5794B
	push	dx	;@5794C
	mov	ax, 2Fh	;@5794D
	push	ax	;@57950
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@57951
	add	sp, 6	;@57956
	xor	ax, ax	;@57959
	jmp	@@154	;@5795B
@@105:	push	ds	;@5795E
	mov	ax, 8485h	;@5795F
	push	ax	;@57962
	mov	al, byte ptr ds:[847Eh]	;@57963
	cbw	;@57966
	push	ax	;@57967
	call	dword ptr ds:[8324h]	;@57968
	push	ax	;@5796C
	db	9Ah, 20h, 0, 28h, 4	; lcall 0x428, 0x20	;@5796D
	mov	si, ax	;@57972
	cmp	byte ptr ds:[7A19h], 0	;@57974
	je	@@106	;@57979
	mov	byte ptr ds:[7A19h], 0	;@5797B
	mov	ax, word ptr ds:[847Ch]	;@57980
	jmp	short @@107	;@57983
@@106:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@57985
@@107:	jmp	@@116	;@5798A
@@108:	db	9Ah, 25h, 0, 0A8h, 4	; lcall 0x4a8, 0x25	;@5798D
	mov	word ptr [bp-2], ax	;@57992
	mov	word ptr [bp-4], 0	;@57995
@@109:	push	word ptr [bp+4]	;@5799A
	db	9Ah, 57h, 0, 50h, 3	; lcall 0x350, 0x57	;@5799D
	mov	ax, word ptr ds:[8485h]	;@579A2
	add	word ptr [bp-4], ax	;@579A5
	cmp	byte ptr ds:[7A19h], 0	;@579A8
	je	@@110	;@579AD
	mov	byte ptr ds:[7A19h], 0	;@579AF
	mov	ax, word ptr ds:[847Ch]	;@579B4
	jmp	short @@111	;@579B7
@@110:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@579B9
@@111:	cmp	ax, 34h	;@579BE
	je	@@109	;@579C1
	cmp	word ptr [bp+4], 0	;@579C3
	je	@@112	;@579C7
	mov	al, 0	;@579C9
	push	ax	;@579CB
	db	9Ah, 2Ah, 0, 0A8h, 4	; lcall 0x4a8, 0x2a	;@579CC
	cmp	byte ptr ds:[1728h], 0	;@579D1
	je	@@112	;@579D6
	push	word ptr [bp-2]	;@579D8
	db	9Ah, 20h, 0, 0A8h, 4	; lcall 0x4a8, 0x20	;@579DB
	mov	word ptr [bp-2], ax	;@579E0
@@112:	mov	ax, word ptr [bp-4]	;@579E3
	inc	ax	;@579E6
	xor	dx, dx	;@579E7
	push	dx	;@579E9
	push	ax	;@579EA
	push	word ptr ds:[7A00h]	;@579EB
	xor	ax, ax	;@579EF
	push	ax	;@579F1
	db	9Ah, 20h, 0, 40h, 4	; lcall 0x440, 0x20	;@579F2
	mov	word ptr [bp-6], ax	;@579F7
	mov	ax, 1	;@579FA
	push	ax	;@579FD
	push	word ptr [bp-6]	;@579FE
	push	word ptr ds:[7A3Bh]	;@57A01
	push	word ptr [bp-2]	;@57A05
	mov	ax, 4	;@57A08
	push	ax	;@57A0B
	call	dword ptr ds:[82D8h]	;@57A0C
	mov	si, ax	;@57A10
	mov	bx, word ptr [bp-6]	;@57A12
	mov	es, word ptr ds:[65B6h]	;@57A15
	push	word ptr es:[bx+7]	;@57A19
	push	si	;@57A1D
	xor	ax, ax	;@57A1E
	push	ax	;@57A20
	call	dword ptr ds:[8374h]	;@57A21
	jmp	short @@115	;@57A25
@@113:	xor	ax, ax	;@57A27
	xor	dx, dx	;@57A29
	push	ax	;@57A2B
	push	dx	;@57A2C
	mov	ax, 2Bh	;@57A2D
	push	ax	;@57A30
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@57A31
	add	sp, 6	;@57A36
	xor	ax, ax	;@57A39
	jmp	@@154	;@57A3B
@@114:	push	word ptr [bp+6]	;@57A3E
	call	STDEFARG	;@57A41
	push	word ptr [bp+6]	;@57A44
	db	0E8h, 0Ah, 6	; call RESOLVE_IDENTIFIER	;@57A47
@@115:	mov	si, ax	;@57A4A
@@116:	mov	ax, word ptr ds:[847Ch]	;@57A4C
	cmp	ax, 2Eh	;@57A4F
	je	@@122	;@57A52
	jg	@@118	;@57A54
	cmp	ax, 1	;@57A56
	jne	@@117	;@57A59
	jmp	@@128	;@57A5B
@@117:	cmp	ax, 3	;@57A5E
	je	@@123	;@57A61
	cmp	ax, 2Dh	;@57A63
	je	@@121	;@57A66
	jmp	@@150	;@57A68
@@118:	cmp	ax, 2Fh	;@57A6B
	jne	@@119	;@57A6E
	jmp	@@134	;@57A70
@@119:	cmp	ax, 30h	;@57A73
	jne	@@120	;@57A76
	jmp	@@144	;@57A78
@@120:	jmp	@@150	;@57A7B
@@121:	mov	ax, 23h	;@57A7E
	push	ax	;@57A81
	push	si	;@57A82
	xor	ax, ax	;@57A83
	push	ax	;@57A85
	nop	;@57A86
	push	cs	;@57A87
	db	0E8h, 87h, 14h	; call L58F12	;@57A88
	mov	si, ax	;@57A8B
	jmp	@@151	;@57A8D
@@122:	mov	ax, 24h	;@57A90
	push	ax	;@57A93
	push	si	;@57A94
	xor	ax, ax	;@57A95
	push	ax	;@57A97
	nop	;@57A98
	push	cs	;@57A99
	db	0E8h, 75h, 14h	; call L58F12	;@57A9A
	mov	si, ax	;@57A9D
	jmp	@@151	;@57A9F
@@123:	cmp	byte ptr ds:[7A19h], 0	;@57AA2
	je	@@124	;@57AA7
	mov	byte ptr ds:[7A19h], 0	;@57AA9
	mov	ax, word ptr ds:[847Ch]	;@57AAE
	jmp	short @@125	;@57AB1
@@124:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@57AB3
@@125:	xor	ax, ax	;@57AB8
	push	ax	;@57ABA
	push	ax	;@57ABB
	push	ax	;@57ABC
	push	ax	;@57ABD
	push	word ptr [bp+4]	;@57ABE
	call	STEVALN	;@57AC1
	mov	di, ax	;@57AC4
	or	di, di	;@57AC6
	jne	@@126	;@57AC8
	xor	ax, ax	;@57ACA
	jmp	@@154	;@57ACC
@@126:	cmp	word ptr ds:[847Ch], 4	;@57ACF
	je	@@127	;@57AD4
	push	ds	;@57AD6
	mov	ax, 35E2h	;@57AD7
	push	ax	;@57ADA
	mov	ax, 0E5h	;@57ADB
	push	ax	;@57ADE
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@57ADF
	add	sp, 6	;@57AE4
	xor	ax, ax	;@57AE7
	jmp	@@154	;@57AE9
@@127:	push	si	;@57AEC
	push	di	;@57AED
	db	0E8h, 0E1h, 5	; call BUILD_SUBSCRIPT	;@57AEE
	mov	si, ax	;@57AF1
	jmp	@@151	;@57AF3
@@128:	cmp	byte ptr ds:[7A19h], 0	;@57AF6
	je	@@129	;@57AFB
	mov	byte ptr ds:[7A19h], 0	;@57AFD
	mov	ax, word ptr ds:[847Ch]	;@57B02
	jmp	short @@130	;@57B05
@@129:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@57B07
@@130:	cmp	ax, 2	;@57B0C
	jne	@@131	;@57B0F
	xor	di, di	;@57B11
	jmp	short @@133	;@57B13
@@131:	xor	ax, ax	;@57B15
	push	ax	;@57B17
	push	ax	;@57B18
	mov	ax, 1	;@57B19
	push	ax	;@57B1C
	xor	ax, ax	;@57B1D
	push	ax	;@57B1F
	push	word ptr [bp+4]	;@57B20
	call	STEVALN	;@57B23
	mov	di, ax	;@57B26
	or	di, di	;@57B28
	jne	@@132	;@57B2A
	xor	ax, ax	;@57B2C
	jmp	@@154	;@57B2E
@@132:	cmp	word ptr ds:[847Ch], 2	;@57B31
	je	@@133	;@57B36
	xor	ax, ax	;@57B38
	xor	dx, dx	;@57B3A
	push	ax	;@57B3C
	push	dx	;@57B3D
	mov	ax, 1Ah	;@57B3E
	push	ax	;@57B41
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@57B42
	add	sp, 6	;@57B47
	xor	ax, ax	;@57B4A
	jmp	@@154	;@57B4C
@@133:	mov	ax, word ptr ds:[79EFh]	;@57B4F
	mov	word ptr ds:[68DAh], ax	;@57B52
	push	si	;@57B55
	push	di	;@57B56
	db	0E8h, 80h, 0Ah	; call BUILD_FUNCTION_CALL	;@57B57
	mov	si, ax	;@57B5A
	jmp	@@151	;@57B5C
@@134:	cmp	byte ptr ds:[7A19h], 0	;@57B5F
	je	@@135	;@57B64
	mov	byte ptr ds:[7A19h], 0	;@57B66
	mov	ax, word ptr ds:[847Ch]	;@57B6B
	jmp	short @@136	;@57B6E
@@135:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@57B70
@@136:	cmp	ax, 31h	;@57B75
	je	@@137	;@57B78
	xor	ax, ax	;@57B7A
	xor	dx, dx	;@57B7C
	push	ax	;@57B7E
	push	dx	;@57B7F
	mov	ax, 18h	;@57B80
	push	ax	;@57B83
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@57B84
	add	sp, 6	;@57B89
	xor	ax, ax	;@57B8C
	jmp	@@154	;@57B8E
@@137:	mov	ax, word ptr ds:[79EFh]	;@57B91
	mov	word ptr ds:[68DAh], ax	;@57B94
	mov	es, word ptr ds:[83A2h]	;@57B97
	cmp	word ptr es:[si+2], 0	;@57B9B
	jne	@@138	;@57BA0
	jmp	@@151	;@57BA2
@@138:	mov	es, word ptr ds:[83A2h]	;@57BA5
	cmp	word ptr es:[si+2], 13h	;@57BA9
	je	@@139	;@57BAE
	mov	ax, 54h	;@57BB0
	push	ax	;@57BB3
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@57BB4
	inc	sp	;@57BB9
	inc	sp	;@57BBA
	nop	;@57BBB
	push	cs	;@57BBC
	db	0E8h, 0BCh, 10h	; call L58C7C	;@57BBD
	mov	si, ax	;@57BC0
	jmp	@@151	;@57BC2
@@139:	push	si	;@57BC5
	nop	;@57BC6
	push	cs	;@57BC7
	db	0E8h, 23h, 22h	; call STBIN6	;@57BC8
	or	ax, ax	;@57BCB
	jne	@@141	;@57BCD
	mov	es, word ptr ds:[83A2h]	;@57BCF
	cmp	word ptr es:[si], 2Ah	;@57BD3
	jne	@@140	;@57BD7
	mov	ax, 32h	;@57BD9
	push	ax	;@57BDC
	push	word ptr es:[si+8]	;@57BDD
	mov	al, 0	;@57BE1
	push	ax	;@57BE3
	xor	ax, ax	;@57BE4
	push	ax	;@57BE6
	mov	al, 0	;@57BE7
	push	ax	;@57BE9
	db	9Ah, 39h, 0, 30h, 4	; lcall 0x430, 0x39	;@57BEA
	push	ax	;@57BEF
	mov	es, word ptr ds:[83A2h]	;@57BF0
	push	word ptr es:[si+0Ch]	;@57BF4
	xor	ax, ax	;@57BF8
	push	ax	;@57BFA
	call	dword ptr ds:[82D4h]	;@57BFB
	mov	es, word ptr ds:[83A2h]	;@57BFF
	mov	word ptr es:[si+0Ch], ax	;@57C03
	mov	bx, word ptr es:[si+0Ch]	;@57C07
	mov	ax, word ptr es:[bx+2]	;@57C0B
	mov	word ptr es:[si+2], ax	;@57C0F
	mov	bx, word ptr es:[si+0Ch]	;@57C13
	mov	ax, word ptr es:[bx+8]	;@57C17
	mov	word ptr es:[si+8], ax	;@57C1B
	jmp	short @@142	;@57C1F
@@140:	mov	ax, 32h	;@57C21
	push	ax	;@57C24
	mov	es, word ptr ds:[83A2h]	;@57C25
	push	word ptr es:[si+8]	;@57C29
	mov	al, 0Dh	;@57C2D
	push	ax	;@57C2F
	xor	ax, ax	;@57C30
	push	ax	;@57C32
	push	ax	;@57C33
	mov	ax, 3	;@57C34
	push	ax	;@57C37
	db	9Ah, 2Ah, 0, 40h, 4	; lcall 0x440, 0x2a	;@57C38
	push	ax	;@57C3D
	push	si	;@57C3E
	xor	ax, ax	;@57C3F
	push	ax	;@57C41
	call	dword ptr ds:[82D4h]	;@57C42
	mov	si, ax	;@57C46
	jmp	short @@142	;@57C48
@@141:	mov	ax, 32h	;@57C4A
	push	ax	;@57C4D
	push	si	;@57C4E
	xor	ax, ax	;@57C4F
	push	ax	;@57C51
	nop	;@57C52
	push	cs	;@57C53
	db	0E8h, 0BBh, 12h	; call L58F12	;@57C54
	mov	si, ax	;@57C57
@@142:	push	si	;@57C59
	push	word ptr ds:[8485h]	;@57C5A
	push	word ptr ds:[69B8h]	;@57C5E
	db	0E8h, 26h, 10h	; call STCVT9	;@57C62
	mov	si, ax	;@57C65
	or	si, si	;@57C67
	je	@@143	;@57C69
	jmp	@@151	;@57C6B
@@143:	mov	word ptr ds:[616Ah], 0	;@57C6E
	push	word ptr ds:[8485h]	;@57C74
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@57C78
	push	dx	;@57C7D
	push	ax	;@57C7E
	mov	ax, 5Ah	;@57C7F
	push	ax	;@57C82
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@57C83
	add	sp, 6	;@57C88
	nop	;@57C8B
	push	cs	;@57C8C
	db	0E8h, 0ECh, 0Fh	; call L58C7C	;@57C8D
	mov	si, ax	;@57C90
	jmp	@@151	;@57C92
@@144:	cmp	byte ptr ds:[7A19h], 0	;@57C95
	je	@@145	;@57C9A
	mov	byte ptr ds:[7A19h], 0	;@57C9C
	mov	ax, word ptr ds:[847Ch]	;@57CA1
	jmp	short @@146	;@57CA4
@@145:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@57CA6
@@146:	cmp	ax, 31h	;@57CAB
	je	@@147	;@57CAE
	xor	ax, ax	;@57CB0
	xor	dx, dx	;@57CB2
	push	ax	;@57CB4
	push	dx	;@57CB5
	mov	ax, 0D0h	;@57CB6
	push	ax	;@57CB9
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@57CBA
	add	sp, 6	;@57CBF
	xor	ax, ax	;@57CC2
	jmp	@@154	;@57CC4
@@147:	mov	ax, word ptr ds:[79EFh]	;@57CC7
	mov	word ptr ds:[68DAh], ax	;@57CCA
	mov	es, word ptr ds:[83A2h]	;@57CCD
	cmp	word ptr es:[si+2], 0	;@57CD1
	je	@@151	;@57CD6
	mov	es, word ptr ds:[83A2h]	;@57CD8
	mov	bx, word ptr es:[si+2]	;@57CDC
	mov	al, byte ptr [bx+9EAh]	;@57CE0
	mov	ah, 0	;@57CE4
	test	ax, 14h	;@57CE6
	je	@@148	;@57CE9
	mov	bx, word ptr es:[si+8]	;@57CEB
	mov	es, word ptr ds:[65B6h]	;@57CEF
	mov	bx, word ptr es:[bx+3]	;@57CF3
	cmp	byte ptr es:[bx], 13h	;@57CF7
	je	@@149	;@57CFB
@@148:	mov	ax, 51h	;@57CFD
	push	ax	;@57D00
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@57D01
	inc	sp	;@57D06
	inc	sp	;@57D07
	nop	;@57D08
	push	cs	;@57D09
	db	0E8h, 6Fh, 0Fh	; call L58C7C	;@57D0A
	mov	si, ax	;@57D0D
	jmp	short @@151	;@57D0F
@@149:	push	si	;@57D11
	push	word ptr ds:[8485h]	;@57D12
	push	word ptr ds:[69B8h]	;@57D16
	db	0E8h, 6Eh, 0Fh	; call STCVT9	;@57D1A
	mov	si, ax	;@57D1D
	or	si, si	;@57D1F
	jne	@@151	;@57D21
	mov	word ptr ds:[616Ah], 0	;@57D23
	push	word ptr ds:[8485h]	;@57D29
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@57D2D
	push	dx	;@57D32
	push	ax	;@57D33
	mov	ax, 5Ah	;@57D34
	push	ax	;@57D37
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@57D38
	add	sp, 6	;@57D3D
	nop	;@57D40
	push	cs	;@57D41
	db	0E8h, 37h, 0Fh	; call L58C7C	;@57D42
	mov	si, ax	;@57D45
	jmp	short @@151	;@57D47
@@150:	mov	ax, si	;@57D49
	jmp	short @@154	;@57D4B
@@151:	cmp	byte ptr ds:[7A19h], 0	;@57D4D
	je	@@152	;@57D52
	mov	byte ptr ds:[7A19h], 0	;@57D54
	mov	ax, word ptr ds:[847Ch]	;@57D59
	jmp	short @@153	;@57D5C
@@152:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@57D5E
@@153:	jmp	@@116	;@57D63
@@154:	pop	di	;@57D66
	pop	si	;@57D67
	mov	sp, bp	;@57D68
	pop	bp	;@57D6A
	dec	bp	;@57D6B
	ret	4	;@57D6C
STDEFARG:	inc	bp	;@57D6F
	push	bp	;@57D70
	mov	bp, sp	;@57D71
	push	si	;@57D73
	push	di	;@57D74
	mov	di, word ptr [bp+4]	;@57D75
	cmp	word ptr ds:[847Ch], 1	;@57D78
	db	75h, 7Bh	; jne @@7	;@57D7D
	push	di	;@57D7F
	push	word ptr ds:[69B8h]	;@57D80
	mov	al, 0	;@57D84
	push	ax	;@57D86
	db	9Ah, 2Ah, 0, 18h, 4	; lcall 0x418, 0x2a	;@57D87
	or	ax, ax	;@57D8C
	db	75h, 6Ah	; jne @@7	;@57D8E
	cmp	byte ptr ds:[6670h], 0	;@57D90
	jne	@@1	;@57D95
	mov	word ptr ds:[616Ah], 0	;@57D97
	push	di	;@57D9D
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@57D9E
	push	dx	;@57DA3
	push	ax	;@57DA4
	mov	ax, 171h	;@57DA5
	push	ax	;@57DA8
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@57DA9
	add	sp, 6	;@57DAE
@@1:	xor	si, si	;@57DB1
	cmp	byte ptr ds:[1725h], 1	;@57DB3
	jne	@@2	;@57DB8
	mov	si, 400h	;@57DBA
	jmp	short @@3	;@57DBD
@@2:	cmp	byte ptr ds:[1725h], 2	;@57DBF
	jne	@@3	;@57DC4
	mov	si, 2000h	;@57DC6
@@3:	cmp	byte ptr ds:[79EDh], 0	;@57DC9
	db	74h, 4	; je @@4	;@57DCE
	db	81h, 0CEh, 10h, 0	; or si, 10h	;@57DD0
@@4:	db	57h	; push di	;@57DD4
	push	word ptr ds:[69B8h]	;@57DD5
	mov	al, 0	;@57DD9
	push	ax	;@57DDB
	mov	ax, 2	;@57DDC
	push	ax	;@57DDF
	push	word ptr ds:[7A02h]	;@57DE0
	cmp	byte ptr ds:[79EDh], 0	;@57DE4
	je	@@5	;@57DE9
	mov	ax, 0FFFFh	;@57DEB
	jmp	short @@6	;@57DEE
@@5:	mov	ax, word ptr ds:[8880h]	;@57DF0
@@6:	push	ax	;@57DF3
	push	si	;@57DF4
	db	9Ah, 7Ah, 0, 18h, 4	; lcall 0x418, 0x7a	;@57DF5
@@7:	pop	di	;@57DFA
	pop	si	;@57DFB
	pop	bp	;@57DFC
	dec	bp	;@57DFD
	ret	2	;@57DFE
L57E01:	push	bp	;@57E01
	mov	bp, sp	;@57E02
	push	si	;@57E04
	push	di	;@57E05
	db	9Ah, 34h, 0, 0F8h, 3	; lcall 0x3f8, 0x34	;@57E06
	mov	si, ax	;@57E0B
	cmp	word ptr ds:[8840h], 0	;@57E0D
	je	@@1	;@57E12
	push	ds	;@57E14
	mov	bx, word ptr ds:[8840h]	;@57E15
	shl	bx, 1	;@57E19
	push	word ptr [bx+37FAh]	;@57E1B
	mov	ax, 102h	;@57E1F
	push	ax	;@57E22
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@57E23
	add	sp, 6	;@57E28
@@1:	or	si, si	;@57E2B
	jne	@@2	;@57E2D
	xor	ax, ax	;@57E2F
	jmp	short @@7	;@57E31
@@2:	db	9Ah, 34h, 0, 30h, 4	; lcall 0x430, 0x34	;@57E33
	mov	di, ax	;@57E38
	or	di, di	;@57E3A
	jne	@@3	;@57E3C
	xor	ax, ax	;@57E3E
	jmp	short @@7	;@57E40
@@3:	cmp	word ptr ds:[847Ch], 2	;@57E42
	je	@@4	;@57E47
	xor	ax, ax	;@57E49
	xor	dx, dx	;@57E4B
	push	ax	;@57E4D
	push	dx	;@57E4E
	mov	ax, 2Bh	;@57E4F
	push	ax	;@57E52
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@57E53
	add	sp, 6	;@57E58
	xor	ax, ax	;@57E5B
	jmp	short @@7	;@57E5D
@@4:	cmp	byte ptr ds:[7A19h], 0	;@57E5F
	je	@@5	;@57E64
	mov	byte ptr ds:[7A19h], 0	;@57E66
	mov	ax, word ptr ds:[847Ch]	;@57E6B
	jmp	short @@6	;@57E6E
@@5:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@57E70
@@6:	push	di	;@57E75
	push	si	;@57E76
	db	9Ah, 25h, 0, 30h, 4	; lcall 0x430, 0x25	;@57E77
@@7:	pop	di	;@57E7C
	pop	si	;@57E7D
	pop	bp	;@57E7E
	retf	;@57E7F
BCC_NEAR_3960:	push	bp	;@57E80
	mov	bp, sp	;@57E81
	dec	sp	;@57E83
	dec	sp	;@57E84
	push	si	;@57E85
	db	9Ah, 43h, 0, 28h, 4	; lcall 0x428, 0x43	;@57E86
	mov	word ptr [bp-2], ax	;@57E8B
	mov	bx, word ptr [bp+6]	;@57E8E
	dec	bx	;@57E91
	cmp	bx, 4	;@57E92
	jbe	@@1	;@57E95
	jmp	@@2	;@57E97
@@1:	shl	bx, 1	;@57E9A
	jmp	word ptr cs:[bx+0F7Ah]	;@57E9C
	db	33h, 0C0h, 'PPPP', 0B8h, 2, 0, 50h, 0E8h, 3Ah, 0F2h, 8Bh, 0F0h	;@57EA1
	db	83h, 3Eh, 7Ch, 84h, 4, 74h, 16h, 1Eh, 0B8h, 0EFh, 35h, 50h, 0B8h
	db	0E5h, 0, 50h, 9Ah, 48h, 0, 0F8h, 3, 83h, 0C4h, 6, 33h, 0C0h, 0E9h
	db	76h, 1, 80h, 3Eh, 19h, 7Ah, 0, 74h, 0Ah, 0C6h, 6, 19h, 7Ah, 0
	db	0A1h, 7Ch, 84h, 0EBh, 5, 9Ah, 66h, 0, 50h, 3, 0E9h, 9, 1, 33h
	db	0C0h, 50h, 50h, 0B8h, 2, 0, 50h, 33h, 0C0h, 50h, 0B8h, 2, 0, 50h
	db	0E8h, 0F0h, 0F1h, 8Bh, 0F0h, 83h, 3Eh, 7Ch, 84h, 8, 75h, 3, 0E9h
	db	0EBh, 0, 83h, 3Eh, 7Ch, 84h, 7, 75h, 3, 0E9h, 0E1h, 0, 33h, 0C0h
	db	33h, 0D2h, 50h, 52h, 0B8h, 2Bh, 0, 50h, 9Ah, 48h, 0, 0F8h, 3, 83h
	db	0C4h, 6, 33h, 0C0h, 0E9h, 1Eh, 1, 33h, 0C0h, 50h, 50h, 0B8h, 2
	db	0, 50h, 33h, 0C0h, 50h, 0B8h, 2, 0, 50h, 0E8h, 0B1h, 0F1h, 8Bh
	db	0F0h, 83h, 3Eh, 7Ch, 84h, 8, 75h, 3, 0E9h, 0ACh, 0, 83h, 3Eh, 7Ch
	db	84h, 6, 75h, 3, 0E9h, 0A2h, 0, 33h, 0C0h, 33h, 0D2h, 50h, 52h
	db	0B8h, 28h, 0, 50h, 9Ah, 48h, 0, 0F8h, 3, 83h, 0C4h, 6, 33h, 0C0h
	db	0E9h, 0DFh, 0, 0C6h, 6, 0ECh, 79h, 1, 80h, 3Eh, 19h, 7Ah, 0, 74h
	db	0Ah, 0C6h, 6, 19h, 7Ah, 0, 0A1h, 7Ch, 84h, 0EBh, 5, 9Ah, 66h, 0
	db	50h, 3, 33h, 0C0h, 50h, 50h, 0B8h, 4, 0, 50h, 33h, 0C0h, 50h, 0B8h
	db	2, 0, 50h, 0E8h, 57h, 0F1h, 8Bh, 0F0h, 0C6h, 6, 0ECh, 79h, 0, 83h
	db	3Eh, 7Ch, 84h, 0Ah, 74h, 50h, 0B8h, 2Bh, 0, 50h, 9Ah, 0Dh, 1, 20h
	db	0, 44h, 44h, 0C7h, 6, 87h, 84h, 0, 0, 0C7h, 6, 85h, 84h, 0, 0
	db	33h, 0C0h, 0E9h, 88h, 0, 33h, 0C0h, 50h, 50h, 0B8h, 3, 0, 50h
	db	33h, 0C0h, 50h, 0B8h, 2, 0, 50h, 0E8h, 1Bh, 0F1h, 8Bh, 0F0h, 83h
	db	3Eh, 7Ch, 84h, 21h, 74h, 19h, 0B8h, 1Bh, 0, 50h, 9Ah, 0Dh, 1, 20h
	db	0, 44h, 44h, 0C7h, 6, 87h, 84h, 0, 0, 0C7h, 6, 85h, 84h, 0, 0
	db	0EBh, 51h
@@2:	push	si	;@57FEF
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@57FF0
	mov	si, ax	;@57FF5
	mov	es, word ptr ds:[83A2h]	;@57FF7
	cmp	word ptr es:[si+2], 0	;@57FFB
	jne	@@3	;@58000
	jmp	short @@5	;@58002
@@3:	mov	es, word ptr ds:[83A2h]	;@58004
	cmp	word ptr es:[si], 2	;@58008
	jne	@@4	;@5800C
	mov	ax, word ptr es:[si+0Ch]	;@5800E
	mov	dx, word ptr es:[si+0Ah]	;@58012
	mov	word ptr ds:[8487h], ax	;@58016
	mov	word ptr ds:[8485h], dx	;@58019
	jmp	short @@6	;@5801D
@@4:	mov	ax, 0F1h	;@5801F
	push	ax	;@58022
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@58023
	inc	sp	;@58028
	inc	sp	;@58029
@@5:	mov	word ptr ds:[8487h], 0	;@5802A
	mov	word ptr ds:[8485h], 0	;@58030
@@6:	cmp	word ptr [bp-2], 0	;@58036
	je	@@7	;@5803A
	call	dword ptr ds:[82E4h]	;@5803C
@@7:	mov	ax, 1	;@58040
	pop	si	;@58043
	mov	sp, bp	;@58044
	pop	bp	;@58046
	retf	2	;@58047
	db	0D1h, 0Dh, 16h, 0Eh, 0EBh, 0Eh, 55h, 0Eh, 94h, 0Eh	;@5804A
RESOLVE_IDENTIFIER:	inc	bp	;@58054
	push	bp	;@58055
	mov	bp, sp	;@58056
	push	si	;@58058
	push	di	;@58059
	mov	si, word ptr [bp+4]	;@5805A
	push	si	;@5805D
	push	word ptr ds:[69B8h]	;@5805E
	xor	ax, ax	;@58062
	push	ax	;@58064
	db	9Ah, 25h, 0, 18h, 4	; lcall 0x418, 0x25	;@58065
	mov	di, ax	;@5806A
	or	di, di	;@5806C
	jne	@@2	;@5806E
	cmp	byte ptr ds:[79ECh], 0	;@58070
	je	@@1	;@58075
	push	word ptr ds:[79FEh]	;@58077
	xor	ax, ax	;@5807B
	xor	dx, dx	;@5807D
	push	ax	;@5807F
	push	dx	;@58080
	call	dword ptr ds:[82D0h]	;@58081
	jmp	short @@3	;@58085
@@1:	mov	word ptr ds:[616Ah], 0	;@58087
	push	si	;@5808D
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@5808E
	push	dx	;@58093
	push	ax	;@58094
	mov	ax, 5Ah	;@58095
	push	ax	;@58098
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@58099
	add	sp, 6	;@5809E
	push	si	;@580A1
	push	word ptr ds:[69B8h]	;@580A2
	mov	al, 0	;@580A6
	push	ax	;@580A8
	mov	ax, 9	;@580A9
	push	ax	;@580AC
	xor	ax, ax	;@580AD
	push	ax	;@580AF
	call	dword ptr ds:[8324h]	;@580B0
	push	ax	;@580B4
	xor	ax, ax	;@580B5
	push	ax	;@580B7
	push	ax	;@580B8
	db	9Ah, 7Ah, 0, 18h, 4	; lcall 0x418, 0x7a	;@580B9
	nop	;@580BE
	push	cs	;@580BF
	call	L58C7C	;@580C0
	jmp	short @@3	;@580C3
@@2:	push	di	;@580C5
	nop	;@580C6
	push	cs	;@580C7
	call	L58E16	;@580C8
@@3:	pop	di	;@580CB
	pop	si	;@580CC
	pop	bp	;@580CD
	dec	bp	;@580CE
	ret	2	;@580CF
BUILD_SUBSCRIPT:	inc	bp	;@580D2
	push	bp	;@580D3
	mov	bp, sp	;@580D4
	push	si	;@580D6
	push	di	;@580D7
	mov	di, word ptr [bp+6]	;@580D8
	mov	si, word ptr [bp+4]	;@580DB
	mov	es, word ptr ds:[83A2h]	;@580DE
	cmp	word ptr es:[di+8], 0	;@580E2
	jne	@@1	;@580E7
	mov	ax, di	;@580E9
	jmp	short @@9	;@580EB
@@1:	mov	es, word ptr ds:[83A2h]	;@580ED
	cmp	word ptr es:[si+8], 0	;@580F1
	jne	@@2	;@580F6
	jmp	short @@8	;@580F8
@@2:	mov	es, word ptr ds:[83A2h]	;@580FA
	cmp	word ptr es:[di+2], 0Eh	;@580FE
	je	@@3	;@58103
	cmp	word ptr es:[si+2], 0Eh	;@58105
	jne	@@4	;@5810A
@@3:	mov	ax, 8	;@5810C
	push	ax	;@5810F
	push	di	;@58110
	push	si	;@58111
	nop	;@58112
	push	cs	;@58113
	call	L58F12	;@58114
	jmp	short @@7	;@58117
@@4:	mov	es, word ptr ds:[83A2h]	;@58119
	mov	bx, word ptr es:[di+2]	;@5811D
	test	byte ptr [bx+9EAh], 14h	;@58121
	je	@@5	;@58126
	push	si	;@58128
	push	di	;@58129
	call	SCALE_INDEX	;@5812A
	mov	si, ax	;@5812D
	mov	ax, 8	;@5812F
	push	ax	;@58132
	mov	es, word ptr ds:[83A2h]	;@58133
	push	word ptr es:[di+8]	;@58137
	push	di	;@5813B
	push	si	;@5813C
	jmp	short @@6	;@5813D
@@5:	push	di	;@5813F
	push	si	;@58140
	call	SCALE_INDEX	;@58141
	mov	di, ax	;@58144
	mov	ax, 8	;@58146
	push	ax	;@58149
	mov	es, word ptr ds:[83A2h]	;@5814A
	push	word ptr es:[si+8]	;@5814E
	push	si	;@58152
	push	di	;@58153
@@6:	call	dword ptr ds:[82D4h]	;@58154
@@7:	mov	si, ax	;@58158
	mov	ax, 31h	;@5815A
	push	ax	;@5815D
	push	si	;@5815E
	xor	ax, ax	;@5815F
	push	ax	;@58161
	nop	;@58162
	push	cs	;@58163
	call	L58F12	;@58164
	mov	si, ax	;@58167
@@8:	mov	ax, si	;@58169
@@9:	pop	di	;@5816B
	pop	si	;@5816C
	pop	bp	;@5816D
	dec	bp	;@5816E
	ret	4	;@5816F
SCALE_INDEX:	inc	bp	;@58172
	push	bp	;@58173
	mov	bp, sp	;@58174
	dec	sp	;@58176
	dec	sp	;@58177
	push	si	;@58178
	push	di	;@58179
	mov	si, word ptr [bp+6]	;@5817A
	mov	di, word ptr [bp+4]	;@5817D
	mov	es, word ptr ds:[83A2h]	;@58180
	cmp	word ptr es:[di+2], 10h	;@58184
	jne	@@1	;@58189
	mov	ax, 7	;@5818B
	jmp	short @@2	;@5818E
@@1:	mov	ax, 5	;@58190
@@2:	push	ax	;@58193
	call	dword ptr ds:[8324h]	;@58194
	mov	word ptr [bp-2], ax	;@58198
	push	si	;@5819B
	push	word ptr [bp-2]	;@5819C
	nop	;@5819F
	push	cs	;@581A0
	call	L58249	;@581A1
	mov	si, ax	;@581A4
	mov	ax, 0Ah	;@581A6
	push	ax	;@581A9
	push	word ptr [bp-2]	;@581AA
	push	si	;@581AD
	push	di	;@581AE
	call	STCVT5	;@581AF
	push	ax	;@581B2
	call	dword ptr ds:[82D4h]	;@581B3
	mov	si, ax	;@581B7
	pop	di	;@581B9
	pop	si	;@581BA
	mov	sp, bp	;@581BB
	pop	bp	;@581BD
	dec	bp	;@581BE
	ret	4	;@581BF
PROMOTE_CALL_ARGS:	inc	bp	;@581C2
	push	bp	;@581C3
	mov	bp, sp	;@581C4
	push	si	;@581C6
	push	di	;@581C7
	mov	si, word ptr [bp+4]	;@581C8
	or	si, si	;@581CB
	jne	@@1	;@581CD
	xor	ax, ax	;@581CF
	jmp	short @@9	;@581D1
@@1:	mov	es, word ptr ds:[83A2h]	;@581D3
	cmp	word ptr es:[si], 2Bh	;@581D7
	jne	@@2	;@581DB
	push	word ptr es:[si+0Ah]	;@581DD
	call	PROMOTE_CALL_ARGS	;@581E1
	mov	es, word ptr ds:[83A2h]	;@581E4
	mov	word ptr es:[si+0Ah], ax	;@581E8
	mov	di, word ptr es:[si+0Ch]	;@581EC
	jmp	short @@3	;@581F0
@@2:	mov	di, si	;@581F2
@@3:	mov	es, word ptr ds:[83A2h]	;@581F4
	cmp	word ptr es:[di+2], 13h	;@581F8
	jne	@@4	;@581FD
	mov	ax, 178h	;@581FF
	push	ax	;@58202
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@58203
	inc	sp	;@58208
	inc	sp	;@58209
	jmp	short @@8	;@5820A
@@4:	mov	es, word ptr ds:[83A2h]	;@5820C
	cmp	word ptr es:[di+2], 9	;@58210
	jne	@@5	;@58215
	push	di	;@58217
	mov	ax, 0Ah	;@58218
	push	ax	;@5821B
	call	dword ptr ds:[8324h]	;@5821C
	push	ax	;@58220
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@58221
	jmp	short @@6	;@58226
@@5:	push	di	;@58228
	call	STCVT6	;@58229
@@6:	mov	di, ax	;@5822C
	mov	es, word ptr ds:[83A2h]	;@5822E
	cmp	word ptr es:[si], 2Bh	;@58232
	jne	@@7	;@58236
	mov	word ptr es:[si+0Ch], di	;@58238
	jmp	short @@8	;@5823C
@@7:	mov	si, di	;@5823E
@@8:	mov	ax, si	;@58240
@@9:	pop	di	;@58242
	pop	si	;@58243
	pop	bp	;@58244
	dec	bp	;@58245
	ret	2	;@58246
L58249:	push	bp	;@58249
	mov	bp, sp	;@5824A
	sub	sp, 0Ch	;@5824C
	push	si	;@5824F
	push	di	;@58250
	mov	si, word ptr [bp+8]	;@58251
	mov	es, word ptr ds:[83A2h]	;@58254
	cmp	word ptr es:[si], 0	;@58258
	jne	@@1	;@5825C
	mov	ax, si	;@5825E
	jmp	@@7	;@58260
@@1:	mov	es, word ptr ds:[83A2h]	;@58263
	mov	ax, word ptr es:[si+8]	;@58267
	mov	word ptr [bp-2], ax	;@5826B
	cmp	ax, word ptr [bp+6]	;@5826E
	jne	@@2	;@58271
	mov	ax, si	;@58273
	jmp	@@7	;@58275
@@2:	push	si	;@58278
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@58279
	mov	si, ax	;@5827E
	mov	es, word ptr ds:[83A2h]	;@58280
	mov	ax, word ptr es:[si+2]	;@58284
	mov	word ptr [bp-4], ax	;@58288
	mov	es, word ptr ds:[65B6h]	;@5828B
	mov	bx, word ptr [bp+6]	;@5828F
	mov	al, byte ptr es:[bx]	;@58292
	mov	ah, 0	;@58295
	mov	di, ax	;@58297
	mov	bx, di	;@58299
	sub	bx, 0Ch	;@5829B
	cmp	bx, 7	;@5829E
	jbe	@@3	;@582A1
	jmp	@@4	;@582A3
@@3:	shl	bx, 1	;@582A6
	jmp	word ptr cs:[bx+1423h]	;@582A8
	db	0E9h, 18h, 2, 0E8h, 1Bh, 3, 8Bh, 0C6h, 0E9h, 19h, 2, 56h, 9Ah	;@582AD
	db	25h, 0, 10h, 4, 8Bh, 0F0h, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 44h, 2
	db	89h, 46h, 0FCh, 26h, 8Bh, 44h, 8, 89h, 46h, 0FEh, 26h, 83h, 3Ch
	db	2, 'u.&', 8Bh, 44h, 0Ah, 26h, 0Bh, 44h, 0Ch, 75h, 24h, 83h, 7Eh
	db	0FCh, 0Dh, 75h, 0Ah, 83h, 0FFh, 0Fh, 74h, 19h, 83h, 0FFh, 10h
	db	74h, 14h, 8Eh, 6, 0A2h, 83h, 8Bh, 46h, 6, 26h, 89h, 44h, 8, 26h
	db	89h, 7Ch, 2, 8Bh, 0C6h, 0E9h, 0CBh, 1, 8Bh, 5Eh, 0FCh, 0F6h, 87h
	db	0EAh, 9, 1, 74h, 2Bh, 83h, 0FFh, 0Fh, 74h, 18h, 83h, 7Eh, 0FCh
	db	7, 74h, 6, 83h, 7Eh, 0FCh, 8, 75h, 0Ch, 0B8h, 5Eh, 0, 50h, 9Ah
	db	0Dh, 1, 20h, 0, 0E9h, 0ADh, 0, 0B8h, 77h, 1, 50h, 9Ah, 6Fh, 1
	db	20h, 0, 44h, 44h, 0E9h, 0A1h, 0, 8Bh, 5Eh, 0FCh, 0F6h, 87h, 0EAh
	db	9, 14h, 75h, 3, 0E9h, 94h, 0, 8Bh, 5Eh, 0FEh, 8Eh, 6, 0B6h, 65h
	db	26h, 8Ah, 47h, 7, 98h, 89h, 46h, 0FAh, 8Bh, 5Eh, 6, 26h, 8Ah, 47h
	db	7, 98h, 89h, 46h, 0F6h, 8Bh, 46h, 0FAh, 25h, 1, 0, 89h, 46h, 0F8h
	db	8Bh, 46h, 0F6h, 25h, 1, 0, 89h, 46h, 0F4h, 81h, 66h, 0FAh, 2, 0
	db	81h, 66h, 0F6h, 2, 0, 8Bh, 46h, 0F6h, 3Bh, 46h, 0FAh, 7Ch, 8, 8Bh
	db	46h, 0F4h, 3Bh, 46h, 0F8h, 7Dh, 2, 0EBh, 41h, 0FFh, 76h, 0FEh
	db	0FFh, 76h, 6, 0B8h, 1, 0, 50h, 0E8h, 66h, 1, 0Bh, 0C0h, 75h, 3Bh
	db	8Bh, 5Eh, 0FEh, 8Eh, 6, 0B6h, 65h, 26h, 8Bh, 5Fh, 3, 26h, 80h
	db	3Fh, 2, 77h, 1Fh, 8Bh, 5Eh, 6, 26h, 8Bh, 5Fh, 3, 26h, 80h, 3Fh
	db	2, 77h, 12h, 0FFh, 76h, 0FEh, 0FFh, 76h, 6, 0E8h, 8Dh, 1, 0Bh
	db	0C0h, 74h, 5, 0B8h, 7Bh, 1, 0EBh, 3, 0B8h, 75h, 1, 50h, 9Ah, 6Fh
	db	1, 20h, 0, 44h, 44h, 8Eh, 6, 0A2h, 83h, 26h, 83h, '<2u39~', 0FCh
	db	75h, 2Eh, 8Bh, 5Eh, 0FEh, 8Eh, 6, 0B6h, 65h, 26h, 0FFh, 77h, 3
	db	8Bh, 5Eh, 6, 26h, 0FFh, 77h, 3, 0B0h, 1, 50h, 9Ah, 66h, 0, 40h
	db	4, 0Bh, 0C0h, 74h, 10h, 8Eh, 6, 0A2h, 83h, 8Bh, 46h, 6, 26h, 89h
	db	44h, 8, 8Bh, 0C6h, 0E9h, 0B8h, 0
@@4:	mov	bx, word ptr [bp-4]	;@58419
	sub	bx, 7	;@5841C
	cmp	bx, 0Ch	;@5841F
	jbe	@@5	;@58422
	jmp	@@6	;@58424
@@5:	shl	bx, 1	;@58427
	jmp	word ptr cs:[bx+1409h]	;@58429
	db	83h, 0FFh, 5, 74h, 8, 83h, 0FFh, 6, 74h, 3, 0E9h, 8Dh, 0, 0B8h	;@5842E
	db	70h, 1, 50h, 9Ah, 6Fh, 1, 20h, 0, 44h, 44h, 0E9h, 7Fh, 0, 0F6h
	db	85h, 0EAh, 9, 2, 74h, 3, 0E8h, 7Bh, 1, 0F6h, 85h, 0EAh, 9, 1, 74h
	db	6Eh, 83h, 7Eh, 0FCh, 0Fh, 75h, 24h, 83h, 0FFh, 7, 74h, 5, 83h
	db	0FFh, 8, 75h, 0Dh, 0B8h, 77h, 1, 50h, 9Ah, 6Fh, 1, 20h, 0, 44h
	db	44h, 0EBh, 51h, 0B8h, 5Eh, 0, 50h, 9Ah, 0Dh, 1, 20h, 0, 44h, 44h
	db	0EBh, 44h, 83h, 0FFh, 7, 74h, 5, 83h, 0FFh, 8, 75h, 0Dh, 0B8h
	db	5Eh, 0, 50h, 9Ah, 0Dh, 1, 20h, 0, 44h, 44h, 0EBh, 2Dh, 0B8h, 77h
	db	1, 50h, 9Ah, 6Fh, 1, 20h, 0, 44h, 44h, 0EBh, 20h, 0F6h, 85h, 0EAh
	db	9, 14h, 74h, 19h, 0E8h, 1Ch, 1, 0EBh, 14h, 0B8h, 14h, 0, 50h, 9Ah
	db	0Dh, 1, 20h, 0, 44h, 44h, 0EBh, 7, 0E8h, 0Ah, 1, 8Bh, 0C6h, 0EBh
	db	9
@@6:	push	si	;@584C8
	push	word ptr [bp+6]	;@584C9
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@584CC
@@7:	pop	di	;@584D1
	pop	si	;@584D2
	mov	sp, bp	;@584D3
	pop	bp	;@584D5
	retf	4	;@584D6
	db	5Eh, 13h, 5Eh, 13h, 0D8h, 13h, 0D8h, 13h, 0F8h, 13h, 0E4h, 13h	;@584D9
	db	79h, 13h, 79h, 13h, 79h, 13h, 79h, 13h, 0F8h, 13h, 0F8h, 13h, 0F1h
	db	13h, 0DDh, 11h, 0E8h, 11h, 0E8h, 11h, 0E8h, 11h, 0E8h, 11h, 0E0h
	db	11h, 0E0h, 11h, 0E0h, 11h
POINTER_TARGETS_COMPATIBLE:	inc	bp	;@58503
	push	bp	;@58504
	mov	bp, sp	;@58505
	push	si	;@58507
	push	di	;@58508
	mov	si, word ptr [bp+8]	;@58509
	mov	di, word ptr [bp+6]	;@5850C
	push	si	;@5850F
	push	di	;@58510
	call	POINTER_KIND_COMPATIBLE	;@58511
	or	ax, ax	;@58514
	jne	@@1	;@58516
	xor	ax, ax	;@58518
	jmp	short @@4	;@5851A
@@1:	mov	es, word ptr ds:[65B6h]	;@5851C
	mov	bx, word ptr es:[si+3]	;@58520
	cmp	byte ptr es:[bx], 0Ch	;@58524
	je	@@2	;@58528
	mov	bx, word ptr es:[di+3]	;@5852A
	cmp	byte ptr es:[bx], 0Ch	;@5852E
	jne	@@3	;@58532
@@2:	mov	ax, 1	;@58534
	jmp	short @@4	;@58537
@@3:	mov	es, word ptr ds:[65B6h]	;@58539
	push	word ptr es:[si+3]	;@5853D
	push	word ptr es:[di+3]	;@58541
	mov	al, byte ptr [bp+4]	;@58545
	push	ax	;@58548
	db	9Ah, 66h, 0, 40h, 4	; lcall 0x440, 0x66	;@58549
@@4:	pop	di	;@5854E
	pop	si	;@5854F
	pop	bp	;@58550
	dec	bp	;@58551
	ret	6	;@58552
POINTER_KIND_COMPATIBLE:	inc	bp	;@58555
	push	bp	;@58556
	mov	bp, sp	;@58557
	push	si	;@58559
	push	di	;@5855A
	mov	si, word ptr [bp+6]	;@5855B
	mov	di, word ptr [bp+4]	;@5855E
	mov	es, word ptr ds:[65B6h]	;@58561
	mov	al, byte ptr es:[di]	;@58565
	mov	ah, 0	;@58568
	sub	ax, 0Dh	;@5856A
	mov	bx, ax	;@5856D
	cmp	bx, 3	;@5856F
	ja	@@1	;@58572
	shl	bx, 1	;@58574
	jmp	word ptr cs:[bx+14F6h]	;@58576
	db	8Eh, 6, 0B6h, 65h, 26h, 80h, 3Ch, 0Eh, 75h, 5, 0B8h, 1, 0, 0EBh	;@5857B
	db	35h, 0EBh, 31h, 0B8h, 1, 0, 0EBh, 2Eh, 8Eh, 6, 0B6h, 65h, 26h
	db	80h, 3Ch, 10h, 75h, 2, 0EBh, 20h, 0B8h, 1, 0, 0EBh, 1Dh, 8Eh, 6
	db	0B6h, 65h, 26h, 80h, 3Ch, 0Dh, 75h, 0Fh, 26h, 8Ah, 44h, 8, '&:E'
	db	8, 75h, 5, 0B8h, 1, 0, 0EBh, 4, 0EBh, 0
@@1:	xor	ax, ax	;@585BD
	pop	di	;@585BF
	pop	si	;@585C0
	pop	bp	;@585C1
	dec	bp	;@585C2
	ret	4	;@585C3
	db	0D2h, 14h, 0ABh, 14h, 0C1h, 14h, 0BCh, 14h	;@585C6
REPORT_INCOMPATIBLE_TYPE:	mov	ax, 15h	;@585CE
	push	ax	;@585D1
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@585D2
	inc	sp	;@585D7
	inc	sp	;@585D8
	ret	;@585D9
BUILD_FUNCTION_CALL:	inc	bp	;@585DA
	push	bp	;@585DB
	mov	bp, sp	;@585DC
	sub	sp, 0Ah	;@585DE
	push	si	;@585E1
	push	di	;@585E2
	mov	di, word ptr [bp+6]	;@585E3
	mov	word ptr [bp-6], 0	;@585E6
	mov	es, word ptr ds:[83A2h]	;@585EB
	cmp	word ptr es:[di+2], 0	;@585EF
	jne	@@1	;@585F4
	mov	ax, di	;@585F6
	jmp	@@15	;@585F8
@@1:	mov	es, word ptr ds:[83A2h]	;@585FB
	mov	si, word ptr es:[di+8]	;@585FF
	mov	es, word ptr ds:[65B6h]	;@58603
	mov	al, byte ptr es:[si]	;@58607
	mov	ah, 0	;@5860A
	mov	bx, ax	;@5860C
	test	byte ptr [bx+9EAh], 14h	;@5860E
	jne	@@2	;@58613
	jmp	@@5	;@58615
@@2:	mov	bx, word ptr es:[si+3]	;@58618
	cmp	byte ptr es:[bx], 12h	;@5861C
	jne	@@5	;@58620
	mov	si, word ptr es:[si+3]	;@58622
	mov	es, word ptr ds:[83A2h]	;@58626
	cmp	word ptr es:[di], 32h	;@5862A
	jne	@@4	;@5862E
	mov	bx, word ptr es:[di+0Ah]	;@58630
	cmp	word ptr es:[bx], 1	;@58634
	jne	@@4	;@58638
	mov	di, word ptr es:[di+0Ah]	;@5863A
	mov	ax, word ptr es:[di+0Ah]	;@5863E
	mov	dx, ax	;@58642
	mov	bx, dx	;@58644
	mov	es, word ptr ds:[65DEh]	;@58646
	mov	ax, word ptr es:[bx+2]	;@5864A
	mov	word ptr [bp-2], ax	;@5864E
	cmp	byte ptr es:[bx+5], 0Ah	;@58651
	jne	@@3	;@58656
	mov	word ptr [bp-6], 1	;@58658
	jmp	short @@6	;@5865D
@@3:	mov	es, word ptr ds:[65B6h]	;@5865F
	test	byte ptr es:[si+8], 1	;@58663
	je	@@6	;@58668
	mov	bx, dx	;@5866A
	mov	es, word ptr ds:[65DEh]	;@5866C
	mov	ax, word ptr es:[bx+0Ch]	;@58670
	cmp	ax, word ptr ds:[8880h]	;@58674
	je	@@6	;@58678
	or	word ptr es:[bx+6], 100h	;@5867A
	jmp	short @@6	;@58680
@@4:	mov	ax, 31h	;@58682
	push	ax	;@58685
	push	si	;@58686
	push	di	;@58687
	xor	ax, ax	;@58688
	push	ax	;@5868A
	call	dword ptr ds:[82D4h]	;@5868B
	mov	di, ax	;@5868F
	mov	word ptr [bp-2], 0	;@58691
	jmp	short @@6	;@58696
@@5:	mov	ax, 0F4h	;@58698
	push	ax	;@5869B
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5869C
	inc	sp	;@586A1
	inc	sp	;@586A2
	nop	;@586A3
	push	cs	;@586A4
	call	L58C7C	;@586A5
	jmp	@@15	;@586A8
@@6:	mov	es, word ptr ds:[65B6h]	;@586AB
	mov	ax, word ptr es:[si+5]	;@586AF
	mov	word ptr [bp-4], ax	;@586B3
	mov	word ptr ds:[880Ah], 1	;@586B6
	mov	word ptr ds:[880Ch], di	;@586BC
	push	word ptr [bp+4]	;@586C0
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@586C3
	mov	word ptr [bp+4], ax	;@586C8
	mov	es, word ptr ds:[65B6h]	;@586CB
	test	byte ptr es:[si+8], 8	;@586CF
	jne	@@7	;@586D4
	mov	al, byte ptr es:[si+8]	;@586D6
	and	al, 4	;@586DA
	push	ax	;@586DC
	push	word ptr [bp-4]	;@586DD
	push	word ptr [bp+4]	;@586E0
	call	PROMOTE_CALL_ARGS	;@586E3
	push	ax	;@586E6
	push	word ptr [bp-2]	;@586E7
	call	STCVT3	;@586EA
	mov	word ptr [bp+4], ax	;@586ED
	jmp	short @@10	;@586F0
@@7:	cmp	word ptr [bp-6], 0	;@586F2
	jne	@@9	;@586F6
	push	word ptr [bp+4]	;@586F8
	call	PROMOTE_CALL_ARGS	;@586FB
	mov	word ptr [bp+4], ax	;@586FE
	mov	es, word ptr ds:[83A2h]	;@58701
	cmp	word ptr es:[di], 1	;@58705
	jne	@@8	;@58709
	mov	word ptr ds:[616Ah], 0	;@5870B
	push	word ptr [bp-2]	;@58711
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@58714
	push	dx	;@58719
	push	ax	;@5871A
	mov	ax, 167h	;@5871B
	push	ax	;@5871E
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5871F
	add	sp, 6	;@58724
	jmp	short @@10	;@58727
@@8:	mov	ax, 168h	;@58729
	push	ax	;@5872C
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5872D
	inc	sp	;@58732
	inc	sp	;@58733
	jmp	short @@10	;@58734
@@9:	push	word ptr [bp+4]	;@58736
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@58739
	mov	word ptr [bp+4], ax	;@5873E
	mov	es, word ptr ds:[83A2h]	;@58741
	mov	bx, word ptr es:[di+0Ah]	;@58745
	mov	es, word ptr ds:[65DEh]	;@58749
	push	word ptr es:[bx+0Eh]	;@5874D
	push	word ptr [bp+4]	;@58751
	db	9Ah, 20h, 0, 0A8h, 5	; lcall 0x5a8, 0x20	;@58754
@@10:	mov	es, word ptr ds:[65B6h]	;@58759
	mov	si, word ptr es:[si+3]	;@5875D
	cmp	byte ptr es:[si], 15h	;@58761
	jne	@@12	;@58765
	cmp	word ptr es:[si+3], 1	;@58767
	jne	@@11	;@5876C
	mov	ax, 1	;@5876E
	push	ax	;@58771
	call	dword ptr ds:[8324h]	;@58772
	mov	si, ax	;@58776
	jmp	short @@13	;@58778
@@11:	mov	si, word ptr ds:[79FEh]	;@5877A
	jmp	short @@13	;@5877E
@@12:	mov	es, word ptr ds:[65B6h]	;@58780
	cmp	byte ptr es:[si], 13h	;@58784
	jne	@@13	;@58788
	mov	ax, word ptr es:[si+3]	;@5878A
	mov	word ptr [bp-8], ax	;@5878E
	cmp	word ptr [bp-8], 1	;@58791
	je	@@13	;@58795
	cmp	word ptr [bp-8], 2	;@58797
	je	@@13	;@5879B
	cmp	word ptr [bp-8], 4	;@5879D
	je	@@13	;@587A1
	push	si	;@587A3
	call	dword ptr ds:[82E0h]	;@587A4
	mov	word ptr [bp-0Ah], ax	;@587A8
	push	si	;@587AB
	push	word ptr [bp+4]	;@587AC
	push	word ptr [bp-0Ah]	;@587AF
	call	ADD_HIDDEN_RETURN_ARG	;@587B2
	mov	word ptr [bp+4], ax	;@587B5
	mov	ax, 36h	;@587B8
	push	ax	;@587BB
	push	word ptr ds:[79FEh]	;@587BC
	push	di	;@587C0
	push	word ptr [bp+4]	;@587C1
	call	dword ptr ds:[82D4h]	;@587C4
	mov	di, ax	;@587C8
	mov	ax, 5	;@587CA
	push	ax	;@587CD
	push	si	;@587CE
	push	word ptr [bp-0Ah]	;@587CF
	xor	ax, ax	;@587D2
	push	ax	;@587D4
	push	ax	;@587D5
	call	dword ptr ds:[82D8h]	;@587D6
	mov	word ptr [bp+4], ax	;@587DA
	mov	ax, 2Ah	;@587DD
	jmp	short @@14	;@587E0
@@13:	mov	ax, 36h	;@587E2
@@14:	push	ax	;@587E5
	push	si	;@587E6
	push	di	;@587E7
	push	word ptr [bp+4]	;@587E8
	call	dword ptr ds:[82D4h]	;@587EB
@@15:	pop	di	;@587EF
	pop	si	;@587F0
	mov	sp, bp	;@587F1
	pop	bp	;@587F3
	dec	bp	;@587F4
	ret	4	;@587F5
ADD_HIDDEN_RETURN_ARG:	inc	bp	;@587F8
	push	bp	;@587F9
	mov	bp, sp	;@587FA
	dec	sp	;@587FC
	dec	sp	;@587FD
	push	si	;@587FE
	push	di	;@587FF
	mov	di, word ptr [bp+6]	;@58800
	mov	ax, 5	;@58803
	push	ax	;@58806
	push	word ptr [bp+8]	;@58807
	push	word ptr [bp+4]	;@5880A
	xor	ax, ax	;@5880D
	push	ax	;@5880F
	push	ax	;@58810
	call	dword ptr ds:[82D8h]	;@58811
	mov	word ptr [bp-2], ax	;@58815
	mov	ax, 32h	;@58818
	push	ax	;@5881B
	push	word ptr [bp+8]	;@5881C
	mov	al, 0Fh	;@5881F
	push	ax	;@58821
	xor	ax, ax	;@58822
	push	ax	;@58824
	push	ax	;@58825
	push	ax	;@58826
	db	9Ah, 2Ah, 0, 40h, 4	; lcall 0x440, 0x2a	;@58827
	push	ax	;@5882C
	push	word ptr [bp-2]	;@5882D
	xor	ax, ax	;@58830
	push	ax	;@58832
	call	dword ptr ds:[82D4h]	;@58833
	mov	word ptr [bp-2], ax	;@58837
	or	di, di	;@5883A
	jne	@@1	;@5883C
	mov	di, word ptr [bp-2]	;@5883E
	jmp	short @@5	;@58841
@@1:	mov	es, word ptr ds:[83A2h]	;@58843
	cmp	word ptr es:[di], 2Bh	;@58847
	je	@@2	;@5884B
	mov	ax, 2Bh	;@5884D
	push	ax	;@58850
	push	word ptr [bp+8]	;@58851
	push	word ptr [bp-2]	;@58854
	push	di	;@58857
	call	dword ptr ds:[82D4h]	;@58858
	mov	di, ax	;@5885C
	jmp	short @@5	;@5885E
@@2:	mov	si, di	;@58860
	jmp	short @@4	;@58862
@@3:	mov	es, word ptr ds:[83A2h]	;@58864
	mov	si, word ptr es:[si+0Ah]	;@58868
@@4:	mov	es, word ptr ds:[83A2h]	;@5886C
	mov	bx, word ptr es:[si+0Ah]	;@58870
	cmp	word ptr es:[bx], 2Bh	;@58874
	je	@@3	;@58878
	mov	ax, 2Bh	;@5887A
	push	ax	;@5887D
	push	word ptr [bp+8]	;@5887E
	push	word ptr [bp-2]	;@58881
	push	word ptr es:[si+0Ah]	;@58884
	call	dword ptr ds:[82D4h]	;@58888
	mov	es, word ptr ds:[83A2h]	;@5888C
	mov	word ptr es:[si+0Ah], ax	;@58890
@@5:	mov	ax, di	;@58894
	pop	di	;@58896
	pop	si	;@58897
	mov	sp, bp	;@58898
	pop	bp	;@5889A
	dec	bp	;@5889B
	ret	6	;@5889C
STCVT3:	inc	bp	;@5889F
	push	bp	;@588A0
	mov	bp, sp	;@588A1
	push	si	;@588A3
	push	di	;@588A4
	mov	si, word ptr [bp+6]	;@588A5
	mov	di, word ptr [bp+4]	;@588A8
	mov	al, byte ptr [bp+0Ah]	;@588AB
	push	ax	;@588AE
	push	ss	;@588AF
	lea	ax, [bp+8]	;@588B0
	push	ax	;@588B3
	push	si	;@588B4
	push	di	;@588B5
	call	STCVT4	;@588B6
	mov	si, ax	;@588B9
	cmp	word ptr [bp+8], 0	;@588BB
	je	@@3	;@588BF
	mov	word ptr ds:[616Ah], 0	;@588C1
	push	di	;@588C7
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@588C8
	push	dx	;@588CD
	push	ax	;@588CE
	or	di, di	;@588CF
	je	@@1	;@588D1
	mov	ax, 2Eh	;@588D3
	jmp	short @@2	;@588D6
@@1:	mov	ax, 2Dh	;@588D8
@@2:	push	ax	;@588DB
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@588DC
	add	sp, 6	;@588E1
@@3:	mov	ax, si	;@588E4
	pop	di	;@588E6
	pop	si	;@588E7
	pop	bp	;@588E8
	dec	bp	;@588E9
	ret	8	;@588EA
STCVT4:	inc	bp	;@588ED
	push	bp	;@588EE
	mov	bp, sp	;@588EF
	dec	sp	;@588F1
	dec	sp	;@588F2
	push	si	;@588F3
	push	di	;@588F4
	mov	si, word ptr [bp+6]	;@588F5
	or	si, si	;@588F8
	jne	@@1	;@588FA
	xor	ax, ax	;@588FC
	jmp	@@17	;@588FE
@@1:	mov	es, word ptr ds:[83A2h]	;@58901
	cmp	word ptr es:[si], 2Bh	;@58905
	jne	@@2	;@58909
	mov	al, byte ptr [bp+0Ch]	;@5890B
	push	ax	;@5890E
	push	word ptr [bp+0Ah]	;@5890F
	push	word ptr [bp+8]	;@58912
	push	word ptr es:[si+0Ah]	;@58915
	push	word ptr [bp+4]	;@58919
	call	STCVT4	;@5891C
	mov	es, word ptr ds:[83A2h]	;@5891F
	mov	word ptr es:[si+0Ah], ax	;@58923
	mov	al, byte ptr [bp+0Ch]	;@58927
	push	ax	;@5892A
	push	word ptr [bp+0Ah]	;@5892B
	push	word ptr [bp+8]	;@5892E
	push	word ptr es:[si+0Ch]	;@58931
	push	word ptr [bp+4]	;@58935
	call	STCVT4	;@58938
	mov	es, word ptr ds:[83A2h]	;@5893B
	mov	word ptr es:[si+0Ch], ax	;@5893F
	jmp	@@16	;@58943
@@2:	les	bx, dword ptr [bp+8]	;@58946
	mov	di, word ptr es:[bx]	;@58949
	or	di, di	;@5894C
	jne	@@3	;@5894E
	jmp	@@13	;@58950
@@3:	mov	es, word ptr ds:[83B2h]	;@58953
	mov	ax, word ptr es:[di+6]	;@58957
	mov	es, word ptr [bp+0Ah]	;@5895B
	mov	word ptr es:[bx], ax	;@5895E
	mov	es, word ptr ds:[83B2h]	;@58961
	mov	ax, word ptr es:[di+2]	;@58965
	mov	word ptr [bp-2], ax	;@58969
	mov	es, word ptr ds:[65B6h]	;@5896C
	mov	bx, word ptr [bp-2]	;@58970
	cmp	byte ptr es:[bx], 15h	;@58973
	jne	@@6	;@58977
	cmp	word ptr es:[bx+3], 1	;@58979
	jne	@@4	;@5897E
	mov	ax, 1	;@58980
	push	ax	;@58983
	call	dword ptr ds:[8324h]	;@58984
	jmp	short @@5	;@58988
@@4:	mov	ax, word ptr ds:[79FEh]	;@5898A
@@5:	mov	word ptr [bp-2], ax	;@5898D
@@6:	push	si	;@58990
	push	word ptr [bp-2]	;@58991
	call	STCVT7	;@58994
	or	ax, ax	;@58997
	je	@@7	;@58999
	push	si	;@5899B
	push	word ptr [bp-2]	;@5899C
	push	cs	;@5899F
	call	L58249	;@589A0
	mov	si, ax	;@589A3
	jmp	short @@12	;@589A5
@@7:	mov	es, word ptr ds:[83B2h]	;@589A7
	cmp	word ptr es:[di+4], 0	;@589AB
	je	@@9	;@589B0
	mov	word ptr ds:[616Ah], 0	;@589B2
	push	word ptr [bp+4]	;@589B8
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@589BB
	push	dx	;@589C0
	push	ax	;@589C1
	mov	es, word ptr ds:[83B2h]	;@589C2
	push	word ptr es:[di+4]	;@589C6
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@589CA
	push	dx	;@589CF
	push	ax	;@589D0
	cmp	word ptr [bp+4], 0	;@589D1
	je	@@8	;@589D5
	mov	ax, 4Eh	;@589D7
	jmp	short @@11	;@589DA
@@8:	mov	ax, 50h	;@589DC
	jmp	short @@11	;@589DF
	db	0EBh, 24h	;@589E1
@@9:	mov	word ptr ds:[616Ah], 0	;@589E3
	push	word ptr [bp+4]	;@589E9
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@589EC
	push	dx	;@589F1
	push	ax	;@589F2
	mov	ax, word ptr ds:[880Ah]	;@589F3
	cwd	;@589F6
	push	dx	;@589F7
	push	ax	;@589F8
	cmp	word ptr [bp+4], 0	;@589F9
	je	@@10	;@589FD
	mov	ax, 4Dh	;@589FF
	jmp	short @@11	;@58A02
@@10:	mov	ax, 4Fh	;@58A04
@@11:	push	ax	;@58A07
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@58A08
	add	sp, 0Ah	;@58A0D
@@12:	inc	word ptr ds:[880Ah]	;@58A10
	jmp	short @@16	;@58A14
@@13:	cmp	byte ptr [bp+0Ch], 4	;@58A16
	je	@@16	;@58A1A
	mov	word ptr ds:[616Ah], 0	;@58A1C
	push	word ptr [bp+4]	;@58A22
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@58A25
	push	dx	;@58A2A
	push	ax	;@58A2B
	cmp	word ptr [bp+4], 0	;@58A2C
	je	@@14	;@58A30
	mov	ax, 61h	;@58A32
	jmp	short @@15	;@58A35
@@14:	mov	ax, 60h	;@58A37
@@15:	push	ax	;@58A3A
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@58A3B
	add	sp, 6	;@58A40
@@16:	mov	ax, si	;@58A43
@@17:	pop	di	;@58A45
	pop	si	;@58A46
	mov	sp, bp	;@58A47
	pop	bp	;@58A49
	dec	bp	;@58A4A
	ret	0Ah	;@58A4B
STCVT5:	inc	bp	;@58A4E
	push	bp	;@58A4F
	mov	bp, sp	;@58A50
	push	si	;@58A52
	push	di	;@58A53
	mov	si, word ptr [bp+4]	;@58A54
	mov	es, word ptr ds:[83A2h]	;@58A57
	mov	bx, word ptr es:[si+2]	;@58A5B
	test	byte ptr [bx+9EAh], 14h	;@58A5F
	je	@@1	;@58A64
	mov	bx, word ptr es:[si+8]	;@58A66
	mov	es, word ptr ds:[65B6h]	;@58A6A
	push	word ptr es:[bx+3]	;@58A6E
	jmp	short @@2	;@58A72
@@1:	mov	es, word ptr ds:[83A2h]	;@58A74
	push	word ptr es:[si+8]	;@58A78
@@2:	call	dword ptr ds:[8380h]	;@58A7C
	mov	di, ax	;@58A80
	or	di, di	;@58A82
	jne	@@3	;@58A84
	mov	ax, 10Ah	;@58A86
	push	ax	;@58A89
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@58A8A
	inc	sp	;@58A8F
	inc	sp	;@58A90
@@3:	push	si	;@58A91
	db	9Ah, 2Fh, 0, 70h, 3	; lcall 0x370, 0x2f	;@58A92
	push	ax	;@58A97
	xor	ax, ax	;@58A98
	push	ax	;@58A9A
	push	di	;@58A9B
	call	dword ptr ds:[82D0h]	;@58A9C
	pop	di	;@58AA0
	pop	si	;@58AA1
	pop	bp	;@58AA2
	dec	bp	;@58AA3
	ret	2	;@58AA4
STCVT6:	inc	bp	;@58AA7
	push	bp	;@58AA8
	mov	bp, sp	;@58AA9
	push	si	;@58AAB
	push	di	;@58AAC
	mov	si, word ptr [bp+4]	;@58AAD
	mov	es, word ptr ds:[83A2h]	;@58AB0
	mov	di, word ptr es:[si+2]	;@58AB4
	mov	bx, di	;@58AB8
	shl	bx, 1	;@58ABA
	cmp	word ptr [bx+2786h], 0	;@58ABC
	je	@@1	;@58AC1
	push	si	;@58AC3
	mov	bx, di	;@58AC4
	shl	bx, 1	;@58AC6
	push	word ptr [bx+2786h]	;@58AC8
	call	dword ptr ds:[8324h]	;@58ACC
	push	ax	;@58AD0
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@58AD1
	mov	si, ax	;@58AD6
	jmp	short @@4	;@58AD8
@@1:	cmp	di, 15h	;@58ADA
	jne	@@4	;@58ADD
	mov	es, word ptr ds:[83A2h]	;@58ADF
	mov	bx, word ptr es:[si+8]	;@58AE3
	mov	es, word ptr ds:[65B6h]	;@58AE7
	cmp	word ptr es:[bx+3], 1	;@58AEB
	jne	@@2	;@58AF0
	mov	ax, 1	;@58AF2
	push	ax	;@58AF5
	call	dword ptr ds:[8324h]	;@58AF6
	mov	es, word ptr ds:[83A2h]	;@58AFA
	jmp	short @@3	;@58AFE
@@2:	mov	es, word ptr ds:[83A2h]	;@58B00
	mov	ax, word ptr ds:[79FEh]	;@58B04
@@3:	mov	word ptr es:[si+8], ax	;@58B07
	mov	es, word ptr ds:[83A2h]	;@58B0B
	mov	bx, word ptr es:[si+8]	;@58B0F
	mov	es, word ptr ds:[65B6h]	;@58B13
	mov	al, byte ptr es:[bx]	;@58B17
	mov	ah, 0	;@58B1A
	mov	es, word ptr ds:[83A2h]	;@58B1C
	mov	word ptr es:[si+2], ax	;@58B20
@@4:	mov	ax, si	;@58B24
	pop	di	;@58B26
	pop	si	;@58B27
	pop	bp	;@58B28
	dec	bp	;@58B29
	ret	2	;@58B2A
STCVT7:	inc	bp	;@58B2D
	push	bp	;@58B2E
	mov	bp, sp	;@58B2F
	dec	sp	;@58B31
	dec	sp	;@58B32
	push	si	;@58B33
	push	di	;@58B34
	mov	di, word ptr [bp+6]	;@58B35
	mov	es, word ptr ds:[83A2h]	;@58B38
	mov	ax, word ptr es:[di+8]	;@58B3C
	cmp	ax, word ptr [bp+4]	;@58B40
	jne	@@1	;@58B43
	jmp	@@5	;@58B45
@@1:	mov	es, word ptr ds:[83A2h]	;@58B48
	mov	ax, word ptr es:[di+2]	;@58B4C
	mov	word ptr [bp-2], ax	;@58B50
	mov	es, word ptr ds:[65B6h]	;@58B53
	mov	bx, word ptr [bp+4]	;@58B57
	mov	al, byte ptr es:[bx]	;@58B5A
	mov	ah, 0	;@58B5D
	mov	si, ax	;@58B5F
	cmp	ax, 11h	;@58B61
	je	@@2	;@58B64
	cmp	ax, 12h	;@58B66
	je	@@2	;@58B69
	cmp	ax, 13h	;@58B6B
	je	@@2	;@58B6E
	jmp	short @@3	;@58B70
@@2:	xor	ax, ax	;@58B72
	jmp	@@6	;@58B74
@@3:	mov	bx, word ptr [bp-2]	;@58B77
	dec	bx	;@58B7A
	cmp	bx, 14h	;@58B7B
	jbe	@@4	;@58B7E
	jmp	@@5	;@58B80
@@4:	shl	bx, 1	;@58B83
	jmp	word ptr cs:[bx+1B82h]	;@58B85
	db	8Ah, 84h, 0EAh, 9, 0B4h, 0, 0A9h, 14h, 0, 75h, 14h, 80h, 3Eh, 96h	;@58B8A
	db	17h, 0, 74h, 8, 83h, 0FEh, 8, 7Fh, 3, 0E9h, 0A2h, 0, 33h, 0C0h
	db	0E9h, 0A0h, 0, 83h, 7Eh, 0FEh, 0Eh, 75h, 0Ah, 83h, 0FEh, 0Dh, 75h
	db	5, 33h, 0C0h, 0E9h, 90h, 0, 83h, 7Eh, 0FEh, 0Dh, 75h, 0Ah, 83h
	db	0FEh, 0Eh, 75h, 5, 33h, 0C0h, 0E9h, 80h, 0, 8Bh, 5Eh, 4, 8Eh, 6
	db	0B6h, 65h, 26h, 8Bh, 5Fh, 3, 26h, 80h, 3Fh, 12h, 75h, 6Ch, 8Bh
	db	5Eh, 4, 26h, 0FFh, 77h, 3, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Dh, 8
	db	8Eh, 6, 0B6h, 65h, 26h, 0FFh, 77h, 3, 0B0h, 3, 50h, 9Ah, 66h, 0
	db	40h, 4, 0Bh, 0C0h, 'uI3', 0C0h, 0EBh, 48h, 8Eh, 6, 0A2h, 83h, 26h
	db	83h, 3Dh, 2, 75h, 13h, 26h, 8Bh, 45h, 0Ah, 26h, 0Bh, 45h, 0Ch
	db	75h, 9, 0F6h, 84h, 0EAh, 9, 14h, 74h, 2, 0EBh, 28h, 80h, 3Eh, 96h
	db	17h, 0, 74h, 0Fh, 83h, 7Eh, 0FEh, 8, 7Fh, 9, 0F6h, 84h, 0EAh, 9
	db	14h, 74h, 2, 0EBh, 12h, 83h, 0FEh, 0Bh, 7Eh, 0Dh, 83h, 0FEh, 15h
	db	74h, 8, 33h, 0C0h, 0EBh, 7, 33h, 0C0h, 0EBh, 3
@@5:	mov	ax, 1	;@58C46
@@6:	pop	di	;@58C49
	pop	si	;@58C4A
	mov	sp, bp	;@58C4B
	pop	bp	;@58C4D
	dec	bp	;@58C4E
	ret	4	;@58C4F
	db	31h, 1Bh, 31h, 1Bh, 31h, 1Bh, 31h, 1Bh, 31h, 1Bh, 31h, 1Bh, 31h	;@58C52
	db	1Bh, 31h, 1Bh, 31h, 1Bh, 31h, 1Bh, 31h, 1Bh, 76h, 1Bh, 0BAh, 1Ah
	db	0BAh, 1Ah, 0BAh, 1Ah, 0BAh, 1Ah, 76h, 1Bh, 76h, 1Bh, 72h, 1Bh
	db	76h, 1Bh, 31h, 1Bh
L58C7C:	push	bp	;@58C7C
	mov	bp, sp	;@58C7D
	xor	ax, ax	;@58C7F
	push	ax	;@58C81
	push	ax	;@58C82
	push	ax	;@58C83
	push	ax	;@58C84
	call	dword ptr ds:[82D4h]	;@58C85
	pop	bp	;@58C89
	retf	;@58C8A
STCVT9:	inc	bp	;@58C8B
	push	bp	;@58C8C
	mov	bp, sp	;@58C8D
	push	si	;@58C8F
	push	di	;@58C90
	mov	si, word ptr [bp+8]	;@58C91
	push	word ptr [bp+6]	;@58C94
	push	word ptr [bp+4]	;@58C97
	mov	es, word ptr ds:[83A2h]	;@58C9A
	mov	bx, word ptr es:[si+8]	;@58C9E
	mov	es, word ptr ds:[65B6h]	;@58CA2
	push	word ptr es:[bx+3]	;@58CA6
	db	9Ah, 34h, 0, 18h, 4	; lcall 0x418, 0x34	;@58CAA
	mov	di, ax	;@58CAF
	or	di, di	;@58CB1
	jne	@@1	;@58CB3
	xor	ax, ax	;@58CB5
	jmp	short @@2	;@58CB7
@@1:	push	si	;@58CB9
	push	di	;@58CBA
	nop	;@58CBB
	push	cs	;@58CBC
	call	@@3	;@58CBD
@@2:	pop	di	;@58CC0
	pop	si	;@58CC1
	pop	bp	;@58CC2
	dec	bp	;@58CC3
	ret	6	;@58CC4
@@3:	push	bp	;@58CC7
	mov	bp, sp	;@58CC8
	sub	sp, 8	;@58CCA
	push	si	;@58CCD
	push	di	;@58CCE
	mov	si, word ptr [bp+8]	;@58CCF
	mov	di, word ptr [bp+6]	;@58CD2
	mov	es, word ptr ds:[7AC0h]	;@58CD5
	mov	ax, word ptr es:[di+9]	;@58CD9
	mov	word ptr [bp-8], ax	;@58CDD
	mov	es, word ptr ds:[83A2h]	;@58CE0
	mov	ax, word ptr es:[si+2]	;@58CE4
	mov	word ptr [bp-6], ax	;@58CE8
	mov	ax, word ptr es:[si+8]	;@58CEB
	mov	word ptr [bp-2], ax	;@58CEF
	cmp	word ptr [bp-6], 10h	;@58CF2
	jne	@@4	;@58CF6
	mov	word ptr [bp-6], 0Fh	;@58CF8
@@4:	push	word ptr [bp-8]	;@58CFD
	mov	al, byte ptr [bp-6]	;@58D00
	push	ax	;@58D03
	mov	bx, word ptr [bp-2]	;@58D04
	mov	es, word ptr ds:[65B6h]	;@58D07
	mov	al, byte ptr es:[bx+7]	;@58D0B
	cbw	;@58D0F
	push	ax	;@58D10
	push	word ptr es:[bx+5]	;@58D11
	mov	al, byte ptr es:[bx+8]	;@58D15
	cbw	;@58D19
	push	ax	;@58D1A
	db	9Ah, 2Ah, 0, 40h, 4	; lcall 0x440, 0x2a	;@58D1B
	mov	word ptr [bp-2], ax	;@58D20
	push	si	;@58D23
	push	word ptr [bp-2]	;@58D24
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@58D27
	mov	si, ax	;@58D2C
	mov	es, word ptr ds:[7AC0h]	;@58D2E
	cmp	word ptr es:[di+4], 0	;@58D32
	je	@@7	;@58D37
	mov	ax, 5	;@58D39
	push	ax	;@58D3C
	call	dword ptr ds:[8324h]	;@58D3D
	push	ax	;@58D41
	mov	es, word ptr ds:[7AC0h]	;@58D42
	xor	ax, ax	;@58D46
	push	ax	;@58D48
	push	word ptr es:[di+4]	;@58D49
	call	dword ptr ds:[82D0h]	;@58D4D
	mov	word ptr [bp-4], ax	;@58D51
	cmp	word ptr [bp-6], 0Eh	;@58D54
	jne	@@5	;@58D58
	push	word ptr [bp-8]	;@58D5A
	mov	al, 0Fh	;@58D5D
	push	ax	;@58D5F
	mov	bx, word ptr [bp-2]	;@58D60
	mov	es, word ptr ds:[65B6h]	;@58D63
	mov	al, byte ptr es:[bx+7]	;@58D67
	cbw	;@58D6B
	push	ax	;@58D6C
	xor	ax, ax	;@58D6D
	push	ax	;@58D6F
	push	ax	;@58D70
	db	9Ah, 2Ah, 0, 40h, 4	; lcall 0x440, 0x2a	;@58D71
	mov	word ptr [bp-2], ax	;@58D76
	mov	ax, 2Dh	;@58D79
	jmp	short @@6	;@58D7C
@@5:	mov	ax, 8	;@58D7E
@@6:	push	ax	;@58D81
	push	word ptr [bp-2]	;@58D82
	push	si	;@58D85
	push	word ptr [bp-4]	;@58D86
	call	dword ptr ds:[82D4h]	;@58D89
	mov	si, ax	;@58D8D
	push	si	;@58D8F
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@58D90
	mov	si, ax	;@58D95
@@7:	mov	ax, 31h	;@58D97
	push	ax	;@58D9A
	push	si	;@58D9B
	xor	ax, ax	;@58D9C
	push	ax	;@58D9E
	nop	;@58D9F
	push	cs	;@58DA0
	call	L58F12	;@58DA1
	mov	si, ax	;@58DA4
	mov	es, word ptr ds:[7AC0h]	;@58DA6
	cmp	byte ptr es:[di+7], 0	;@58DAA
	je	@@8	;@58DAF
	push	si	;@58DB1
	push	word ptr [bp-8]	;@58DB2
	mov	al, byte ptr es:[di+7]	;@58DB5
	push	ax	;@58DB9
	mov	al, byte ptr es:[di+6]	;@58DBA
	push	ax	;@58DBE
	call	dword ptr ds:[82CCh]	;@58DBF
	mov	si, ax	;@58DC3
@@8:	mov	ax, si	;@58DC5
	pop	di	;@58DC7
	pop	si	;@58DC8
	mov	sp, bp	;@58DC9
	pop	bp	;@58DCB
	retf	4	;@58DCC
STCVTB:	inc	bp	;@58DCF
	push	bp	;@58DD0
	mov	bp, sp	;@58DD1
	push	si	;@58DD3
	push	di	;@58DD4
	mov	di, word ptr [bp+6]	;@58DD5
	mov	es, word ptr ds:[83A2h]	;@58DD8
	mov	si, word ptr es:[di+2]	;@58DDC
	cmp	si, 9	;@58DE0
	jl	@@1	;@58DE3
	cmp	byte ptr [si+35B4h], 0	;@58DE5
	jne	@@2	;@58DEA
@@1:	jmp	short @@3	;@58DEC
@@2:	mov	al, byte ptr [si+35B4h]	;@58DEE
	mov	ah, 0	;@58DF2
	test	word ptr [bp+4], ax	;@58DF4
	jne	@@3	;@58DF7
	mov	bx, si	;@58DF9
	shl	bx, 1	;@58DFB
	push	word ptr [bx+35B8h]	;@58DFD
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@58E01
	inc	sp	;@58E06
	inc	sp	;@58E07
	mov	ax, 1	;@58E08
	jmp	short @@4	;@58E0B
@@3:	xor	ax, ax	;@58E0D
@@4:	pop	di	;@58E0F
	pop	si	;@58E10
	pop	bp	;@58E11
	dec	bp	;@58E12
	ret	4	;@58E13
L58E16:	push	bp	;@58E16
	mov	bp, sp	;@58E17
	push	si	;@58E19
	mov	si, word ptr [bp+6]	;@58E1A
	mov	es, word ptr ds:[83A2h]	;@58E1D
	cmp	word ptr es:[si+2], 11h	;@58E21
	jne	@@1	;@58E26
	mov	bx, word ptr es:[si+0Ah]	;@58E28
	mov	es, word ptr ds:[65DEh]	;@58E2C
	or	word ptr es:[bx+6], 100h	;@58E30
	mov	es, word ptr ds:[83A2h]	;@58E36
	mov	bx, word ptr es:[si+8]	;@58E3A
	mov	es, word ptr ds:[65B6h]	;@58E3E
	push	word ptr es:[bx+7]	;@58E42
	push	si	;@58E46
	mov	es, word ptr ds:[83A2h]	;@58E47
	mov	bx, word ptr es:[si+8]	;@58E4B
	mov	es, word ptr ds:[65B6h]	;@58E4F
	mov	al, byte ptr es:[bx+9]	;@58E53
	cbw	;@58E57
	push	ax	;@58E58
	call	dword ptr ds:[8374h]	;@58E59
	mov	si, ax	;@58E5D
@@1:	mov	es, word ptr ds:[83A2h]	;@58E5F
	cmp	word ptr es:[si+2], 12h	;@58E63
	jne	@@2	;@58E68
	push	word ptr es:[si+8]	;@58E6A
	push	si	;@58E6E
	xor	ax, ax	;@58E6F
	push	ax	;@58E71
	call	dword ptr ds:[8374h]	;@58E72
	mov	si, ax	;@58E76
@@2:	mov	ax, si	;@58E78
	pop	si	;@58E7A
	pop	bp	;@58E7B
	retf	2	;@58E7C
	push	bp	;@58E7F
	mov	bp, sp	;@58E80
	dec	sp	;@58E82
	dec	sp	;@58E83
	push	si	;@58E84
	mov	si, word ptr [bp+8]	;@58E85
	mov	word ptr [bp-2], 0	;@58E88
	cmp	word ptr [bp+6], 0	;@58E8D
	je	@@3	;@58E91
	mov	word ptr [bp-2], 0Ah	;@58E93
	jmp	short @@6	;@58E98
@@3:	mov	es, word ptr ds:[83A2h]	;@58E9A
	cmp	word ptr es:[si], 1	;@58E9E
	jne	@@4	;@58EA2
	mov	bx, word ptr es:[si+0Ah]	;@58EA4
	mov	es, word ptr ds:[65DEh]	;@58EA8
	test	word ptr es:[bx+6], 10h	;@58EAC
	je	@@4	;@58EB2
	mov	word ptr [bp-2], 9	;@58EB4
	jmp	short @@6	;@58EB9
@@4:	mov	es, word ptr ds:[83A2h]	;@58EBB
	cmp	word ptr es:[si], 5	;@58EBF
	je	@@5	;@58EC3
	cmp	word ptr es:[si], 6	;@58EC5
	je	@@5	;@58EC9
	cmp	word ptr es:[si], 7	;@58ECB
	jne	@@6	;@58ECF
@@5:	cmp	byte ptr ds:[79EEh], 0	;@58ED1
	jne	@@6	;@58ED6
	cmp	byte ptr ds:[1733h], 0	;@58ED8
	je	@@6	;@58EDD
	mov	word ptr [bp-2], 3	;@58EDF
@@6:	mov	ax, 32h	;@58EE4
	push	ax	;@58EE7
	push	word ptr [bp+0Ah]	;@58EE8
	mov	es, word ptr ds:[83A2h]	;@58EEB
	mov	al, byte ptr es:[si+4]	;@58EEF
	and	al, 3	;@58EF3
	push	ax	;@58EF5
	xor	ax, ax	;@58EF6
	push	ax	;@58EF8
	mov	al, byte ptr [bp-2]	;@58EF9
	push	ax	;@58EFC
	db	9Ah, 39h, 0, 30h, 4	; lcall 0x430, 0x39	;@58EFD
	push	ax	;@58F02
	push	si	;@58F03
	xor	ax, ax	;@58F04
	push	ax	;@58F06
	call	dword ptr ds:[82D4h]	;@58F07
	pop	si	;@58F0B
	mov	sp, bp	;@58F0C
	pop	bp	;@58F0E
	retf	6	;@58F0F
L58F12:	push	bp	;@58F12
	mov	bp, sp	;@58F13
	sub	sp, 0Eh	;@58F15
	push	si	;@58F18
	push	di	;@58F19
	mov	si, word ptr [bp+8]	;@58F1A
	mov	di, word ptr [bp+6]	;@58F1D
	mov	es, word ptr ds:[83A2h]	;@58F20
	cmp	word ptr es:[si+2], 0	;@58F24
	jne	@@1	;@58F29
	mov	ax, si	;@58F2B
	db	0E9h, 0C7h, 0Bh	; jmp @@34	;@58F2D
@@1:	or	di, di	;@58F30
	je	@@2	;@58F32
	mov	es, word ptr ds:[83A2h]	;@58F34
	cmp	word ptr es:[di+2], 0	;@58F38
	jne	@@2	;@58F3D
	mov	ax, di	;@58F3F
	db	0E9h, 0B3h, 0Bh	; jmp @@34	;@58F41
@@2:	or	di, di	;@58F44
	jne	@@3	;@58F46
	mov	di, si	;@58F48
@@3:	mov	word ptr [bp-2], si	;@58F4A
	cmp	word ptr [bp+0Ah], 8	;@58F4D
	jl	@@4	;@58F51
	cmp	word ptr [bp+0Ah], 33h	;@58F53
	jle	@@5	;@58F57
@@4:	mov	word ptr [bp-8], 0	;@58F59
	jmp	short @@6	;@58F5E
@@5:	mov	bx, word ptr [bp+0Ah]	;@58F60
	shl	bx, 1	;@58F63
	mov	ax, word ptr [bx+3555h]	;@58F65
	mov	word ptr [bp-8], ax	;@58F69
@@6:	test	word ptr [bp-8], 8000h	;@58F6C
	je	@@10	;@58F71
	push	si	;@58F73
	nop	;@58F74
	push	cs	;@58F75
	db	0E8h, 75h, 0Eh	; call STBIN6	;@58F76
	or	ax, ax	;@58F79
	jne	@@7	;@58F7B
	mov	ax, 3Ch	;@58F7D
	push	ax	;@58F80
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@58F81
	inc	sp	;@58F86
	inc	sp	;@58F87
	push	cs	;@58F88
	call	L58C7C	;@58F89
	db	0E9h, 68h, 0Bh	; jmp @@34	;@58F8C
@@7:	mov	es, word ptr ds:[83A2h]	;@58F8F
	test	word ptr es:[si+4], 1	;@58F93
	jne	@@9	;@58F99
	cmp	word ptr es:[si+2], 13h	;@58F9B
	je	@@8	;@58FA0
	cmp	word ptr es:[si+2], 14h	;@58FA2
	jne	@@10	;@58FA7
@@8:	mov	es, word ptr ds:[83A2h]	;@58FA9
	push	word ptr es:[si+8]	;@58FAD
	mov	ax, 1	;@58FB1
	push	ax	;@58FB4
	db	0E8h, 0CAh, 0Eh	; call STBIN7	;@58FB5
	or	ax, ax	;@58FB8
	je	@@10	;@58FBA
@@9:	mov	ax, 1Eh	;@58FBC
	push	ax	;@58FBF
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@58FC0
	inc	sp	;@58FC5
	inc	sp	;@58FC6
	push	cs	;@58FC7
	call	L58C7C	;@58FC8
	db	0E9h, 29h, 0Bh	; jmp @@34	;@58FCB
@@10:	mov	es, word ptr ds:[83A2h]	;@58FCE
	mov	bx, word ptr es:[si+2]	;@58FD2
	test	byte ptr [bx+9EAh], 14h	;@58FD6
	jne	@@11	;@58FDB
	mov	bx, word ptr es:[di+2]	;@58FDD
	test	byte ptr [bx+9EAh], 14h	;@58FE1
	db	74h, 5	; je @@12	;@58FE6
@@11:	db	81h, 66h, 0F8h, 0EFh, 0FFh	; and word ptr [bp-8], 0FFEFh	;@58FE8
@@12:	db	56h	; push si	;@58FED
	push	word ptr [bp-8]	;@58FEE
	call	STCVTB	;@58FF1
	or	ax, ax	;@58FF4
	jne	@@13	;@58FF6
	push	di	;@58FF8
	push	word ptr [bp-8]	;@58FF9
	call	STCVTB	;@58FFC
	or	ax, ax	;@58FFF
	je	@@14	;@59001
@@13:	push	cs	;@59003
	call	L58C7C	;@59004
	jmp	@@34	;@59007
@@14:	mov	bx, word ptr [bp+0Ah]	;@5900A
	sub	bx, 8	;@5900D
	cmp	bx, 2Ah	;@59010
	jbe	@@15	;@59013
	jmp	@@16	;@59015
@@15:	shl	bx, 1	;@59018
	jmp	word ptr cs:[bx+2A2Fh]	;@5901A
	db	8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 2, 8Ah, 87h, 0EAh, 9, 0B4h, 0	;@5901F
	db	0A9h, 14h, 0, 75h, 12h, 0B8h, 12h, 0, 50h, 9Ah, 0Dh, 1, 20h, 0
	db	44h, 44h, 0Eh, 0E8h, 3Bh, 0FCh, 0E9h, 0B3h, 0Ah, 8Eh, 6, 0A2h
	db	83h, 26h, 8Bh, 44h, 8, 89h, 46h, 0FAh, 8Bh, 5Eh, 0FAh, 8Eh, 6
	db	0B6h, 65h, 26h, 83h, 7Fh, 5, 0, 74h, 13h, 56h, 90h, 0Eh, 0E8h
	db	5Ch, 0Eh, 8Bh, 0F0h, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 44h, 8, 89h
	db	46h, 0FAh, 8Bh, 5Eh, 0FAh, 8Eh, 6, 0B6h, 65h, 26h, 8Bh, 47h, 3
	db	89h, 46h, 0FCh, 8Bh, 5Eh, 0FCh, 26h, 80h, 3Fh, 0Ch, 75h, 12h, 0B8h
	db	14h, 0, 50h, 9Ah, 0Dh, 1, 20h, 0, 44h, 44h, 0Eh, 0E8h, 0E6h, 0FBh
	db	0E9h, 5Eh, 0Ah, 8Eh, 6, 0B6h, 65h, 8Bh, 5Eh, 0FCh, 26h, 80h, 3Fh
	db	11h, 75h, 5Fh, 0B8h, 31h, 0, 50h, 0FFh, 76h, 0FCh, 56h, 33h, 0C0h
	db	50h, 0FFh, 1Eh, 0D4h, 82h, 8Bh, 0F0h, 8Bh, 5Eh, 0FAh, 8Eh, 6, 0B6h
	db	65h, 26h, 8Ah, 47h, 7, 98h, 8Eh, 6, 0A2h, 83h, 26h, 89h, 44h, 4
	db	0B8h, 32h, 0, 50h, 8Bh, 5Eh, 0FCh, 8Eh, 6, 0B6h, 65h, 26h, 0FFh
	db	77h, 7, 8Bh, 5Eh, 0FAh, 26h, 8Ah, 7, 50h, 26h, 8Ah, 47h, 7, 98h
	db	50h, 26h, 0FFh, 77h, 5, 26h, 8Ah, 47h, 8, 98h, 50h, 9Ah, 2Ah, 0
	db	40h, 4, 'PV3', 0C0h, 50h, 0FFh, 1Eh, 0D4h, 82h, 89h, 46h, 0FEh
	db	0E9h, 0C8h, 0, 8Eh, 6, 0B6h, 65h, 8Bh, 5Eh, 0FCh, 26h, 80h, 3Fh
	db	12h, 75h, 3Ah, 0B8h, 31h, 0, 50h, 0FFh, 76h, 0FCh, 56h, 33h, 0C0h
	db	50h, 0FFh, 1Eh, 0D4h, 82h, 8Bh, 0F0h, 8Bh, 5Eh, 0FAh, 8Eh, 6, 0B6h
	db	65h, 26h, 8Ah, 47h, 7, 98h, 8Eh, 6, 0A2h, 83h, 26h, 89h, 44h, 4
	db	0B8h, 32h, 0, 50h, 0FFh, 76h, 0FAh, 56h, 33h, 0C0h, 50h, 0FFh
	db	1Eh, 0D4h, 82h, 89h, 46h, 0FEh, 0E9h, 81h, 0, 8Eh, 6, 0A2h, 83h
	db	26h, 83h, '<2uO&', 0FFh, 74h, 0Ah, 9Ah, 3Eh, 0, 28h, 4, 0Bh, 0C0h
	db	74h, 42h, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 74h, 0Ah, 8Bh, 46h, 0FCh
	db	26h, 89h, 44h, 8, 8Eh, 6, 0B6h, 65h, 8Bh, 5Eh, 0FCh, 26h, 8Ah
	db	7, 0B4h, 0, 8Eh, 6, 0A2h, 83h, 26h, 89h, 44h, 2, 26h, 81h, 64h
	db	4, 0FCh, 0FFh, 8Bh, 5Eh, 0FAh, 8Eh, 6, 0B6h, 65h, 26h, 8Ah, 47h
	db	7, 98h, 8Eh, 6, 0A2h, 83h, 26h, 9, 44h, 4, 8Bh, 0C6h, 0E9h, 52h
	db	9, 0FFh, 76h, 0Ah, 0FFh, 76h, 0FCh, 56h, 33h, 0C0h, 50h, 0FFh
	db	1Eh, 0D4h, 82h, 89h, 46h, 0FEh, 8Bh, 5Eh, 0FAh, 8Eh, 6, 0B6h, 65h
	db	26h, 8Ah, 47h, 7, 98h, 8Bh, 5Eh, 0FEh, 8Eh, 6, 0A2h, 83h, 26h
	db	89h, 47h, 4, 0E9h, 24h, 9, 8Eh, 6, 0A2h, 83h, 26h, 83h, '<2ug&'
	db	8Bh, 5Ch, 8, 8Eh, 6, 0B6h, 65h, 26h, 8Bh, 47h, 3, 8Eh, 6, 0A2h
	db	83h, 26h, 8Bh, 5Ch, 0Ah, '&;G', 8, 't=&', 8Bh, 44h, 8, 89h, 46h
	db	0FCh, 26h, 8Bh, 5Ch, 0Ah, 26h, 0FFh, 77h, 8, 26h, 8Ah, 44h, 2
	db	50h, 8Bh, 5Eh, 0FCh, 8Eh, 6, 0B6h, 65h, 26h, 8Ah, 47h, 7, 98h
	db	50h, 26h, 0FFh, 77h, 5, 26h, 8Ah, 47h, 8, 98h, 50h, 9Ah, 2Ah, 0
	db	40h, 4, 8Eh, 6, 0A2h, 83h, 26h, 89h, 44h, 8, 8Bh, 0C6h, 0E9h, 0C6h
	db	8, 0B8h, 62h, 1, 50h, 9Ah, 6Fh, 1, 20h, 0, 44h, 44h, 8Bh, 0C6h
	db	0E9h, 0B6h, 8, 56h, 0E8h, 10h, 9, 0Bh, 0C0h, 75h, 14h, 8Eh, 6
	db	0A2h, 83h, 26h, 83h, '<3t', 0Ah, 56h, 90h, 0Eh, 0E8h, 95h, 0Bh
	db	0Bh, 0C0h, 75h, 12h, 0B8h, 0E7h, 0, 50h, 9Ah, 0Dh, 1, 20h, 0, 44h
	db	44h, 0Eh, 0E8h, 10h, 0FAh, 0E9h, 88h, 8, 8Eh, 6, 0A2h, 83h, 26h
	db	83h, '<1u^&', 8Bh, 44h, 0Ah, 89h, 46h, 0FEh, 8Bh, 5Eh, 0FEh, 26h
	db	8Bh, 47h, 8, 89h, 46h, 0FCh, 26h, 0FFh, 74h, 8, 26h, 8Ah, 47h
	db	2, 50h, 8Bh, 5Eh, 0FCh, 8Eh, 6, 0B6h, 65h, 26h, 8Ah, 47h, 7, 98h
	db	50h, 26h, 0FFh, 77h, 5, 26h, 8Ah, 47h, 8, 98h, 50h, 9Ah, 2Ah, 0
	db	40h, 4, 89h, 46h, 0FCh, 8Bh, 5Eh, 0FEh, 8Eh, 6, 0A2h, 83h, 26h
	db	89h, 47h, 8, 8Eh, 6, 0B6h, 65h, 8Bh, 5Eh, 0FCh, 26h, 8Ah, 7, 0B4h
	db	0, 8Bh, 5Eh, 0FEh, 8Eh, 6, 0A2h, 83h, 26h, 89h, 47h, 2, 0E9h, 1Dh
	db	8, 8Eh, 6, 0A2h, 83h, 26h, 83h, '<%uj&', 8Bh, 44h, 0Ch, 89h, 46h
	db	0F4h, 0B8h, 32h, 0, 50h, 8Bh, 5Eh, 0F4h, 26h, 0FFh, 77h, 0Ah, 33h
	db	0C0h, 50h, 0Eh, 0E8h, 18h, 0FCh, 8Bh, 5Eh, 0F4h, 8Eh, 6, 0A2h
	db	83h, 26h, 89h, 47h, 0Ah, 89h, 46h, 0F2h, 0B8h, 32h, 0, 50h, 26h
	db	0FFh, 77h, 0Ch, 33h, 0C0h, 50h, 0Eh, 0E8h, 0FBh, 0FBh, 8Bh, 5Eh
	db	0F4h, 8Eh, 6, 0A2h, 83h, 26h, 89h, 47h, 0Ch, 8Bh, 5Eh, 0F2h, 26h
	db	8Bh, 47h, 2, 8Bh, 5Eh, 0F4h, 26h, 89h, 47h, 2, 26h, 89h, 44h, 2
	db	8Bh, 5Eh, 0F2h, 26h, 8Bh, 47h, 8, 8Bh, 5Eh, 0F4h, 26h, 89h, 47h
	db	8, 26h, 89h, 44h, 8, 8Bh, 0C6h, 0E9h, 0ACh, 7, 8Eh, 6, 0A2h, 83h
	db	26h, 83h, 3Ch, 1, 74h, 6, 26h, 83h, 3Ch, 5, 75h, 12h, 8Eh, 6, 0A2h
	db	83h, 26h, 8Bh, 5Ch, 0Ah, 8Eh, 6, 0DEh, 65h, 26h, 81h, 4Fh, 6, 0
	db	1, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 74h, 8, 56h, 33h, 0C0h, 50h, 0FFh
	db	1Eh, 74h, 83h, 0E9h, 77h, 7, 56h, 0E8h, 23h, 0F7h, 8Bh, 0F0h, 0B8h
	db	30h, 0, 50h, 0FFh, 36h, 0FEh, 'yV3', 0C0h, 50h, 0FFh, 1Eh, 0D4h
	db	82h, 0E9h, 5Eh, 7, 56h, 0E8h, 0Ah, 0F7h, 8Bh, 0F0h, 0FFh, 76h
	db	0Ah, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 74h, 8, 56h, 33h, 0C0h, 50h
	db	0FFh, 1Eh, 0D4h, 82h, 0E9h, 42h, 7, 8Eh, 6, 0A2h, 83h, 26h, 8Bh
	db	5Ch, 2, 0F6h, 87h, 0EAh, 9, 14h, 74h, 6, 56h, 0E8h, 86h, 0F6h
	db	0EBh, 1Ch, 0FFh, 36h, 0FEh, 79h, 33h, 0C0h, 0BAh, 1, 0, 50h, 52h
	db	0FFh, 1Eh, 0D0h, 82h, 50h, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 74h, 8
	db	0Eh, 0E8h, 63h, 0EEh, 89h, 46h, 0FEh, 0FFh, 76h, 0Ah, 8Eh, 6, 0A2h
	db	83h, 26h, 0FFh, 74h, 8, 56h, 0FFh, 76h, 0FEh, 0FFh, 1Eh, 0D4h
	db	82h, 0E9h, 0F8h, 6, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 2, 0F6h
	db	87h, 0EAh, 9, 14h, 75h, 3, 0E9h, 0DBh, 1, 26h, 8Bh, 44h, 8, 89h
	db	46h, 0FCh, 26h, 83h, 7Ch, 2, 0Eh, 74h, 3, 0E9h, 0D2h, 0, 26h, 83h
	db	7Dh, 2, 0Eh, 74h, 7, 26h, 83h, 7Dh, 2, 0Fh, 75h, 12h, 0B8h, 52h
	db	0, 50h, 9Ah, 0Dh, 1, 20h, 0, 44h, 44h, 0Eh, 0E8h, 3Dh, 0F8h, 0E9h
	db	0B5h, 6, 8Eh, 6, 0A2h, 83h, 26h, 83h, 7Dh, 2, 0Dh, 74h, 9, 57h
	db	56h, 0E8h, 20h, 0EDh, 8Bh, 0F8h, 0EBh, 5Ch, 8Bh, 5Eh, 0FCh, 8Eh
	db	6, 0B6h, 65h, 26h, 8Bh, 5Fh, 3, 26h, 80h, 3Fh, 0Ch, 74h, 4Bh, 8Eh
	db	6, 0A2h, 83h, 26h, 8Bh, 5Dh, 8, 8Eh, 6, 0B6h, 65h, 26h, 8Bh, 5Fh
	db	3, 26h, 80h, 3Fh, 0Ch, 74h, 35h, 8Bh, 5Eh, 0FCh, 26h, 0FFh, 77h
	db	3, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Dh, 8, 8Eh, 6, 0B6h, 65h, 26h
	db	0FFh, 77h, 3, 0B0h, 0, 50h, 9Ah, 66h, 0, 40h, 4, 0Bh, 0C0h, 75h
	db	12h, 0B8h, 13h, 0, 50h, 9Ah, 0Dh, 1, 20h, 0, 44h, 44h, 0Eh, 0E8h
	db	0CDh, 0F7h, 0E9h, 45h, 6, 8Bh, 5Eh, 0FCh, 8Eh, 6, 0B6h, 65h, 26h
	db	8Bh, 5Fh, 3, 26h, 80h, 3Fh, 0Ch, 75h, 0Bh, 8Eh, 6, 0A2h, 83h, 26h
	db	8Bh, 45h, 8, 89h, 46h, 0FCh, 0B8h, 2Dh, 0, 50h, 8Bh, 5Eh, 0FCh
	db	8Eh, 6, 0B6h, 65h, 26h, 0FFh, 77h, 3, 0B0h, 0Fh, 50h, 33h, 0C0h
	db	'PPP', 9Ah, 2Ah, 0, 40h, 4, 'PVW', 0FFh, 1Eh, 0D4h, 82h, 0E9h
	db	3, 6, 8Eh, 6, 0A2h, 83h, 26h, 83h, 7Dh, 2, 0Eh, 74h, 3, 0E9h, 0B7h
	db	0, 26h, 83h, 7Ch, 2, 0Fh, 75h, 12h, 0B8h, 52h, 0, 50h, 9Ah, 0Dh
	db	1, 20h, 0, 44h, 44h, 0Eh, 0E8h, 64h, 0F7h, 0E9h, 0DCh, 5, 8Bh
	db	5Eh, 0FCh, 8Eh, 6, 0B6h, 65h, 26h, 8Bh, 5Fh, 3, 26h, 80h, 3Fh
	db	0Ch, 74h, 4Bh, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Dh, 8, 8Eh, 6, 0B6h
	db	65h, 26h, 8Bh, 5Fh, 3, 26h, 80h, 3Fh, 0Ch, 74h, 35h, 8Bh, 5Eh
	db	0FCh, 26h, 0FFh, 77h, 3, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Dh, 8, 8Eh
	db	6, 0B6h, 65h, 26h, 0FFh, 77h, 3, 0B0h, 0, 50h, 9Ah, 66h, 0, 40h
	db	4, 0Bh, 0C0h, 75h, 12h, 0B8h, 13h, 0, 50h, 9Ah, 0Dh, 1, 20h, 0
	db	44h, 44h, 0Eh, 0E8h, 8, 0F7h, 0E9h, 80h, 5, 8Bh, 5Eh, 0FCh, 8Eh
	db	6, 0B6h, 65h, 26h, 8Bh, 5Fh, 3, 26h, 80h, 3Fh, 0Ch, 75h, 0Bh, 8Eh
	db	6, 0A2h, 83h, 26h, 8Bh, 45h, 8, 89h, 46h, 0FCh, 0B8h, 2Dh, 0, 50h
	db	8Bh, 5Eh, 0FCh, 8Eh, 6, 0B6h, 65h, 26h, 0FFh, 77h, 3, 0B0h, 0Fh
	db	50h, 33h, 0C0h, 'PPP', 9Ah, 2Ah, 0, 40h, 4, 'PWV', 0FFh, 1Eh, 0D4h
	db	82h, 0E9h, 3Eh, 5, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Dh, 2, 0F6h, 87h
	db	0EAh, 9, 14h, 74h, 12h, 0B8h, 52h, 0, 50h, 9Ah, 0Dh, 1, 20h, 0
	db	44h, 44h, 0Eh, 0E8h, 0A5h, 0F6h, 0E9h, 1Dh, 5, 57h, 56h, 0E8h
	db	93h, 0EBh, 8Bh, 0F8h, 0B8h, 8, 0, 50h, 0FFh, 76h, 0FCh, 56h, 57h
	db	0EBh, 60h, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Dh, 2, 0F6h, 87h, 0EAh
	db	9, 14h, 75h, 3, 0E9h, 41h, 3, 26h, 83h, 7Dh, 2, 0Eh, 'u2VW', 0E8h
	db	68h, 0EBh, 8Bh, 0F0h, 0B8h, 2Dh, 0, 50h, 8Eh, 6, 0A2h, 83h, 26h
	db	8Bh, 5Dh, 8, 8Eh, 6, 0B6h, 65h, 26h, 0FFh, 77h, 3, 0B0h, 0Fh, 50h
	db	33h, 0C0h, 'PPP', 9Ah, 2Ah, 0, 40h, 4, 'PWV', 0FFh, 1Eh, 0D4h
	db	82h, 0E9h, 0C0h, 4, 56h, 57h, 0E8h, 36h, 0EBh, 8Bh, 0F0h, 0B8h
	db	8, 0, 50h, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 75h, 8, 57h, 56h, 0FFh
	db	1Eh, 0D4h, 82h, 89h, 46h, 0FEh, 0E9h, 9Eh, 4, 8Eh, 6, 0A2h, 83h
	db	26h, 8Bh, 5Ch, 2, 0F6h, 87h, 0EAh, 9, 14h, 't8&', 8Bh, 5Dh, 2
	db	0F6h, 87h, 0EAh, 9, 14h, 74h, 12h, 0B8h, 52h, 0, 50h, 9Ah, 0Dh
	db	1, 20h, 0, 44h, 44h, 0Eh, 0E8h, 0FDh, 0F5h, 0E9h, 75h, 4, 57h
	db	56h, 0E8h, 0EBh, 0EAh, 8Bh, 0F8h, 0FFh, 76h, 0Ah, 8Eh, 6, 0A2h
	db	83h, 26h, 0FFh, 74h, 8, 56h, 57h, 0FFh, 1Eh, 0D4h, 82h, 0E9h, 5Ah
	db	4, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Dh, 2, 0F6h, 87h, 0EAh, 9, 14h
	db	75h, 3, 0E9h, 90h, 2, 0B8h, 13h, 0, 50h, 9Ah, 0Dh, 1, 20h, 0, 44h
	db	44h, 0Eh, 0E8h, 0BEh, 0F5h, 0E9h, 36h, 4, 8Eh, 6, 0A2h, 83h, 26h
	db	8Bh, 5Ch, 2, 0F6h, 87h, 0EAh, 9, 14h, 75h, 3, 0E9h, 0F2h, 0, 26h
	db	8Bh, 5Dh, 2, 0F6h, 87h, 0EAh, 9, 14h, 75h, 3, 0E9h, 0C6h, 0, 83h
	db	7Eh, 0Ah, 14h, 75h, 12h, 0B8h, 53h, 0, 50h, 9Ah, 0Dh, 1, 20h, 0
	db	44h, 44h, 0Eh, 0E8h, 86h, 0F5h, 0E9h, 0FEh, 3, 57h, 8Eh, 6, 0A2h
	db	83h, 26h, 0FFh, 74h, 8, 0Eh, 0E8h, 43h, 0EBh, 8Bh, 0F8h, 56h, 0E8h
	db	42h, 0F3h, 89h, 46h, 0F2h, 8Eh, 6, 0A2h, 83h, 26h, 83h, 7Dh, 2
	db	0Fh, 74h, 7, 26h, 83h, 7Dh, 2, 10h, 75h, 5, 0B8h, 7, 0, 0EBh, 3
	db	0B8h, 5, 0, 50h, 0FFh, 1Eh, 24h, 83h, 89h, 46h, 0FCh, 8Eh, 6, 0B6h
	db	65h, 8Bh, 5Eh, 0FCh, 26h, 80h, 3Fh, 7, 75h, 2Ch, 8Eh, 6, 0A2h
	db	83h, 26h, 83h, 7Dh, 2, 0Fh, 75h, 21h, 0B8h, 6, 0, 50h, 0FFh, 1Eh
	db	24h, 83h, 89h, 46h, 0F4h, 56h, 0FFh, 76h, 0F4h, 9Ah, 61h, 0, 28h
	db	4, 8Bh, 0F0h, 57h, 0FFh, 76h, 0F4h, 9Ah, 61h, 0, 28h, 4, 8Bh, 0F8h
	db	0B8h, 2Ch, 0, 50h, 0FFh, 76h, 0FCh, 56h, 57h, 0FFh, 1Eh, 0D4h
	db	82h, 89h, 46h, 0FEh, 0FFh, 76h, 0F2h, 0FFh, 76h, 0FCh, 9Ah, 61h
	db	0, 28h, 4, 89h, 46h, 0F2h, 0B8h, 0Bh, 0, 50h, 8Bh, 5Eh, 0FEh, 8Eh
	db	6, 0A2h, 83h, 26h, 0FFh, 77h, 8, 0FFh, 76h, 0FEh, 0FFh, 76h, 0F2h
	db	0FFh, 1Eh, 0D4h, 82h, 89h, 46h, 0FEh, 0E9h, 4Dh, 3, 57h, 56h, 0E8h
	db	0C6h, 0E9h, 8Bh, 0F8h, 0FFh, 76h, 0Ah, 8Eh, 6, 0A2h, 83h, 26h
	db	0FFh, 74h, 8, 56h, 57h, 0FFh, 1Eh, 0D4h, 82h, 89h, 46h, 0FEh, 0E9h
	db	2Fh, 3, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Dh, 2, 0F6h, 87h, 0EAh, 9
	db	14h, 75h, 3, 0E9h, 68h, 1, 0B8h, 53h, 0, 50h, 9Ah, 0Dh, 1, 20h
	db	0, 44h, 44h, 0Eh, 0E8h, 96h, 0F4h, 0E9h, 0Eh, 3, 0E9h, 8, 3, 8Eh
	db	6, 0A2h, 83h, 26h, 83h, 3Ch, 2, 74h, 8, 56h, 90h, 0Eh, 0E8h, 93h
	db	3, 8Bh, 0F0h, 8Eh, 6, 0A2h, 83h, 26h, 83h, '=&t', 0Bh, 0B8h, 2Bh
	db	0, 50h, 9Ah, 0Dh, 1, 20h, 0, 44h, 44h, 0B8h, 25h, 0, 50h, 8Eh
	db	6, 0A2h, 83h, 26h, 0FFh, 75h, 8, 0E9h, 0C9h, 2, 8Eh, 6, 0A2h, 83h
	db	26h, 83h, 7Ch, 2, 13h, 74h, 0Ah, 26h, 83h, 7Dh, 2, 13h, 74h, 3
	db	0E9h, 8, 1, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 74h, 8, 26h, 0FFh, 75h
	db	8, 0B0h, 1, 50h, 9Ah, 66h, 0, 40h, 4, 0Bh, 0C0h, 75h, 12h, 0B8h
	db	54h, 0, 50h, 9Ah, 0Dh, 1, 20h, 0, 44h, 44h, 0Eh, 0E8h, 1Eh, 0F4h
	db	0E9h, 96h, 2, 0B8h, 12h, 0, 50h, 8Eh, 6, 0A2h, 83h, 26h, 0FFh
	db	74h, 8, 0E9h, 7Bh, 2, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 2, 8Ah
	db	87h, 0EAh, 9, 0B4h, 0, 0A9h, 14h, 0, 'uX&', 8Bh, 5Dh, 2, 8Ah, 87h
	db	0EAh, 9, 0B4h, 0, 0A9h, 14h, 0, 'uIV', 9Ah, 2Fh, 0, 10h, 4, 8Bh
	db	0F0h, 57h, 9Ah, 2Fh, 0, 10h, 4, 8Bh, 0F8h, 8Eh, 6, 0A2h, 83h, 26h
	db	83h, 3Dh, 2, 74h, 17h, 8Bh, 5Eh, 0FEh, 26h, 0FFh, 37h, 9Ah, 2Ah
	db	0, 90h, 4, 50h, 56h, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 75h, 2, 0EBh
	db	15h, 8Eh, 6, 0A2h, 83h, 26h, 83h, 3Ch, 2, 74h, 0Eh, 8Bh, 5Eh, 0FEh
	db	26h, 0FFh, '7W&', 0FFh, 74h, 2, 0E8h, 17h, 3, 8Eh, 6, 0A2h, 83h
	db	26h, 8Bh, 5Ch, 2, 0F6h, 87h, 0EAh, 9, 14h, 'tU&', 8Bh, 5Dh, 2
	db	0F6h, 87h, 0EAh, 9, 14h, 'tJ&', 83h, 7Dh, 2, 0Fh, 75h, 13h, 26h
	db	83h, 7Ch, 2, 0Fh, 74h, 0Ch, 56h, 26h, 0FFh, 75h, 8, 0E8h, 81h
	db	4, 8Bh, 0F0h, 0EBh, 30h, 57h, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 74h
	db	8, 0E8h, 71h, 4, 8Bh, 0F8h, 0EBh, 20h, 56h, 90h, 0Eh, 0E8h, 6Ah
	db	2, 8Bh, 0F0h, 57h, 90h, 0Eh, 0E8h, 62h, 2, 8Bh, 0F8h, 0FFh, 76h
	db	0Ah, 0FFh, 36h, 0FEh, 'yVW', 0FFh, 1Eh, 0D4h, 82h, 0E9h, 0B8h
	db	1
@@16:	test	word ptr [bp-8], 2000h	;@5993F
	je	@@17	;@59944
	push	di	;@59946
	call	STCVT6	;@59947
	mov	di, ax	;@5994A
	push	si	;@5994C
	call	STCVT6	;@5994D
	mov	si, ax	;@59950
@@17:	mov	ax, word ptr [bp-8]	;@59952
	and	ax, 3	;@59955
	mov	word ptr [bp-0Ah], ax	;@59958
	cmp	word ptr [bp-0Ah], 3	;@5995B
	jne	@@18	;@5995F
	push	di	;@59961
	mov	ax, 2	;@59962
	push	ax	;@59965
	call	dword ptr ds:[8324h]	;@59966
	push	ax	;@5996A
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@5996B
	mov	di, ax	;@59970
	jmp	@@30	;@59972
@@18:	cmp	word ptr [bp-0Ah], 1	;@59975
	je	@@19	;@59979
	jmp	@@23	;@5997B
@@19:	cmp	word ptr [bp+0Ah], 13h	;@5997E
	jge	@@20	;@59982
	jmp	@@22	;@59984
@@20:	cmp	word ptr [bp+0Ah], 17h	;@59987
	jle	@@21	;@5998B
	jmp	@@22	;@5998D
@@21:	mov	es, word ptr ds:[83A2h]	;@59990
	mov	bx, word ptr es:[di+2]	;@59994
	shl	bx, 1	;@59998
	shl	bx, 1	;@5999A
	mov	al, byte ptr [bx+3948h]	;@5999C
	mov	bx, word ptr es:[si+2]	;@599A0
	shl	bx, 1	;@599A4
	shl	bx, 1	;@599A6
	cmp	al, byte ptr [bx+3948h]	;@599A8
	jle	@@22	;@599AC
	push	word ptr [bp+0Ah]	;@599AE
	push	word ptr es:[di+8]	;@599B1
	push	si	;@599B5
	push	di	;@599B6
	call	dword ptr ds:[82D4h]	;@599B7
	mov	word ptr [bp-2], ax	;@599BB
	push	word ptr [bp-2]	;@599BE
	call	dword ptr ds:[8348h]	;@599C1
	mov	word ptr [bp-2], ax	;@599C5
	mov	bx, word ptr [bp-2]	;@599C8
	mov	es, word ptr ds:[83A2h]	;@599CB
	mov	ax, word ptr es:[bx+0Ch]	;@599CF
	mov	word ptr [bp-0Ch], ax	;@599D3
	mov	bx, word ptr [bp-0Ch]	;@599D6
	push	word ptr es:[bx+0Ah]	;@599D9
	push	word ptr es:[di+8]	;@599DD
	push	cs	;@599E1
	call	L58249	;@599E2
	mov	bx, word ptr [bp-0Ch]	;@599E5
	mov	es, word ptr ds:[83A2h]	;@599E8
	mov	word ptr es:[bx+0Ah], ax	;@599EC
	push	word ptr [bp-0Ch]	;@599F0
	push	word ptr es:[si+8]	;@599F3
	push	cs	;@599F7
	call	L58249	;@599F8
	mov	bx, word ptr [bp-2]	;@599FB
	mov	es, word ptr ds:[83A2h]	;@599FE
	mov	word ptr es:[bx+0Ch], ax	;@59A02
	mov	ax, word ptr es:[si+2]	;@59A06
	mov	word ptr es:[bx+2], ax	;@59A0A
	mov	ax, word ptr es:[si+8]	;@59A0E
	mov	word ptr es:[bx+8], ax	;@59A12
	jmp	@@33	;@59A16
@@22:	push	di	;@59A19
	mov	es, word ptr ds:[83A2h]	;@59A1A
	push	word ptr es:[si+8]	;@59A1E
	push	cs	;@59A22
	call	L58249	;@59A23
	mov	di, ax	;@59A26
	jmp	@@29	;@59A28
@@23:	cmp	word ptr [bp-0Ah], 2	;@59A2B
	jne	@@24	;@59A2F
	push	di	;@59A31
	mov	ax, 2	;@59A32
	push	ax	;@59A35
	call	dword ptr ds:[8324h]	;@59A36
	push	ax	;@59A3A
	jmp	short @@27	;@59A3B
@@24:	mov	es, word ptr ds:[83A2h]	;@59A3D
	mov	bx, word ptr es:[si+2]	;@59A41
	test	byte ptr [bx+9EAh], 14h	;@59A45
	je	@@25	;@59A4A
	cmp	word ptr es:[di], 2	;@59A4C
	jne	@@25	;@59A50
	mov	ax, word ptr es:[di+0Ah]	;@59A52
	or	ax, word ptr es:[di+0Ch]	;@59A56
	jne	@@25	;@59A5A
	push	di	;@59A5C
	push	word ptr es:[si+8]	;@59A5D
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@59A61
	jmp	short @@28	;@59A66
@@25:	mov	es, word ptr ds:[83A2h]	;@59A68
	mov	bx, word ptr es:[di+2]	;@59A6C
	test	byte ptr [bx+9EAh], 14h	;@59A70
	je	@@26	;@59A75
	cmp	word ptr es:[si], 2	;@59A77
	jne	@@26	;@59A7B
	mov	ax, word ptr es:[si+0Ah]	;@59A7D
	or	ax, word ptr es:[si+0Ch]	;@59A81
	jne	@@26	;@59A85
	push	si	;@59A87
	push	word ptr es:[di+8]	;@59A88
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@59A8C
	mov	si, ax	;@59A91
	jmp	short @@29	;@59A93
@@26:	mov	es, word ptr ds:[83A2h]	;@59A95
	mov	ax, word ptr es:[di+2]	;@59A99
	cmp	ax, word ptr es:[si+2]	;@59A9D
	jge	@@29	;@59AA1
	push	di	;@59AA3
	push	word ptr es:[si+8]	;@59AA4
@@27:	push	cs	;@59AA8
	call	L58249	;@59AA9
@@28:	mov	di, ax	;@59AAC
@@29:	test	word ptr [bp-8], 4	;@59AAE
	jne	@@30	;@59AB3
	mov	es, word ptr ds:[83A2h]	;@59AB5
	mov	ax, word ptr es:[si+2]	;@59AB9
	cmp	ax, word ptr es:[di+2]	;@59ABD
	jge	@@30	;@59AC1
	push	si	;@59AC3
	push	word ptr es:[di+8]	;@59AC4
	push	cs	;@59AC8
	call	L58249	;@59AC9
	mov	si, ax	;@59ACC
@@30:	test	word ptr [bp-8], 8	;@59ACE
	je	@@31	;@59AD3
	mov	ax, word ptr ds:[79FEh]	;@59AD5
	jmp	short @@32	;@59AD8
@@31:	mov	es, word ptr ds:[83A2h]	;@59ADA
	mov	ax, word ptr es:[si+8]	;@59ADE
@@32:	mov	word ptr [bp-4], ax	;@59AE2
	push	word ptr [bp+0Ah]	;@59AE5
	push	word ptr [bp-4]	;@59AE8
	push	si	;@59AEB
	push	di	;@59AEC
	call	dword ptr ds:[82D4h]	;@59AED
	mov	word ptr [bp-2], ax	;@59AF1
@@33:	mov	ax, word ptr [bp-2]	;@59AF4
@@34:	pop	di	;@59AF7
	pop	si	;@59AF8
	mov	sp, bp	;@59AF9
	pop	bp	;@59AFB
	retf	6	;@59AFC
	db	2Fh, 23h, 0F1h, '%o(o(o(o(o(o(o(o(R', 27h, 86h, 25h, 0F1h, '%o(o(o(o(o(o(o(o('	;@59AFF
	db	0A0h, 27h, 0A0h, 27h, 0A0h, 27h, 0A0h, 27h, 0A0h, 27h, 0A0h, 27h
	db	0E5h, 22h, 0E5h, 22h, 1Ch, 27h, 'o(O(O(o(o(o(o(o(', 0C9h, 22h
	db	0C9h, 22h, 0B0h, 22h, 4Fh, 1Fh, 0, 21h
STBIN2:	inc	bp	;@59B55
	push	bp	;@59B56
	mov	bp, sp	;@59B57
	push	si	;@59B59
	mov	si, word ptr [bp+4]	;@59B5A
	mov	es, word ptr ds:[83A2h]	;@59B5D
	cmp	word ptr es:[si], 5	;@59B61
	jne	@@1	;@59B65
	mov	bx, word ptr es:[si+0Ah]	;@59B67
	mov	es, word ptr ds:[65DEh]	;@59B6B
	mov	ax, word ptr es:[bx+6]	;@59B6F
	and	ax, 8	;@59B73
	jmp	short @@3	;@59B76
@@1:	mov	es, word ptr ds:[83A2h]	;@59B78
	cmp	word ptr es:[si], 4	;@59B7C
	jne	@@2	;@59B80
	mov	ax, 1	;@59B82
	jmp	short @@3	;@59B85
@@2:	xor	ax, ax	;@59B87
@@3:	pop	si	;@59B89
	pop	bp	;@59B8A
	dec	bp	;@59B8B
	ret	2	;@59B8C
	push	bp	;@59B8F
	mov	bp, sp	;@59B90
	push	si	;@59B92
	mov	si, word ptr [bp+6]	;@59B93
	mov	es, word ptr ds:[83A2h]	;@59B96
	cmp	word ptr es:[si], 12h	;@59B9A
	jne	@@4	;@59B9E
	mov	ax, 16Eh	;@59BA0
	push	ax	;@59BA3
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@59BA4
	inc	sp	;@59BA9
	inc	sp	;@59BAA
@@4:	mov	es, word ptr ds:[83A2h]	;@59BAB
	cmp	word ptr es:[si], 1Dh	;@59BAF
	jl	@@5	;@59BB3
	cmp	word ptr es:[si], 22h	;@59BB5
	jle	@@6	;@59BB9
@@5:	mov	es, word ptr ds:[83A2h]	;@59BBB
	cmp	word ptr es:[si], 27h	;@59BBF
	je	@@6	;@59BC3
	cmp	word ptr es:[si], 28h	;@59BC5
	je	@@6	;@59BC9
	cmp	word ptr es:[si], 30h	;@59BCB
	jne	@@7	;@59BCF
@@6:	mov	ax, si	;@59BD1
	jmp	short @@8	;@59BD3
@@7:	mov	ax, 1Eh	;@59BD5
	push	ax	;@59BD8
	push	si	;@59BD9
	push	word ptr ds:[79FEh]	;@59BDA
	xor	ax, ax	;@59BDE
	xor	dx, dx	;@59BE0
	push	ax	;@59BE2
	push	dx	;@59BE3
	call	dword ptr ds:[82D0h]	;@59BE4
	push	ax	;@59BE8
	push	cs	;@59BE9
	call	L58F12	;@59BEA
@@8:	pop	si	;@59BED
	pop	bp	;@59BEE
	retf	2	;@59BEF
STBIN4:	inc	bp	;@59BF2
	push	bp	;@59BF3
	mov	bp, sp	;@59BF4
	push	si	;@59BF6
	push	di	;@59BF7
	mov	si, word ptr [bp+6]	;@59BF8
	mov	di, word ptr [bp+4]	;@59BFB
	mov	es, word ptr ds:[83A2h]	;@59BFE
	cmp	word ptr es:[si], 2	;@59C02
	je	@@1	;@59C06
	jmp	@@16	;@59C08
@@1:	cmp	di, 7	;@59C0B
	jl	@@2	;@59C0E
	jmp	@@16	;@59C10
@@2:	test	byte ptr [di+9EAh], 20h	;@59C13
	jne	@@3	;@59C18
	jmp	@@10	;@59C1A
@@3:	mov	es, word ptr ds:[83A2h]	;@59C1D
	mov	ax, word ptr es:[si+0Ch]	;@59C21
	mov	dx, word ptr es:[si+0Ah]	;@59C25
	mov	bx, di	;@59C29
	shl	bx, 1	;@59C2B
	shl	bx, 1	;@59C2D
	shl	bx, 1	;@59C2F
	cmp	ax, word ptr [bx+399Eh]	;@59C31
	jb	@@5	;@59C35
	ja	@@4	;@59C37
	cmp	dx, word ptr [bx+399Ch]	;@59C39
	jbe	@@5	;@59C3D
@@4:	mov	ax, 16Ch	;@59C3F
	push	ax	;@59C42
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@59C43
	inc	sp	;@59C48
	inc	sp	;@59C49
	jmp	@@16	;@59C4A
@@5:	cmp	word ptr [bp+8], 21h	;@59C4D
	jne	@@6	;@59C51
	mov	es, word ptr ds:[83A2h]	;@59C53
	mov	ax, word ptr es:[si+0Ah]	;@59C57
	or	ax, word ptr es:[si+0Ch]	;@59C5B
	jne	@@6	;@59C5F
	mov	ax, 16Ch	;@59C61
	push	ax	;@59C64
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@59C65
	inc	sp	;@59C6A
	inc	sp	;@59C6B
	jmp	@@16	;@59C6C
@@6:	cmp	word ptr [bp+8], 22h	;@59C6F
	je	@@7	;@59C73
	jmp	@@15	;@59C75
@@7:	mov	es, word ptr ds:[83A2h]	;@59C78
	mov	ax, word ptr es:[si+0Ch]	;@59C7C
	mov	dx, word ptr es:[si+0Ah]	;@59C80
	mov	bx, di	;@59C84
	shl	bx, 1	;@59C86
	shl	bx, 1	;@59C88
	shl	bx, 1	;@59C8A
	cmp	ax, word ptr [bx+399Eh]	;@59C8C
	je	@@8	;@59C90
	jmp	@@15	;@59C92
@@8:	cmp	dx, word ptr [bx+399Ch]	;@59C95
	je	@@9	;@59C99
	jmp	@@15	;@59C9B
@@9:	mov	ax, 16Ch	;@59C9E
	push	ax	;@59CA1
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@59CA2
	inc	sp	;@59CA7
	inc	sp	;@59CA8
	jmp	@@16	;@59CA9
@@10:	mov	es, word ptr ds:[83A2h]	;@59CAC
	mov	ax, word ptr es:[si+0Ch]	;@59CB0
	mov	dx, word ptr es:[si+0Ah]	;@59CB4
	mov	bx, di	;@59CB8
	shl	bx, 1	;@59CBA
	shl	bx, 1	;@59CBC
	shl	bx, 1	;@59CBE
	cmp	ax, word ptr [bx+399Ah]	;@59CC0
	jl	@@12	;@59CC4
	jne	@@11	;@59CC6
	cmp	dx, word ptr [bx+3998h]	;@59CC8
	jb	@@12	;@59CCC
@@11:	mov	es, word ptr ds:[83A2h]	;@59CCE
	mov	ax, word ptr es:[si+0Ch]	;@59CD2
	mov	dx, word ptr es:[si+0Ah]	;@59CD6
	mov	bx, di	;@59CDA
	shl	bx, 1	;@59CDC
	shl	bx, 1	;@59CDE
	shl	bx, 1	;@59CE0
	cmp	ax, word ptr [bx+399Eh]	;@59CE2
	jl	@@13	;@59CE6
	jg	@@12	;@59CE8
	cmp	dx, word ptr [bx+399Ch]	;@59CEA
	jbe	@@13	;@59CEE
@@12:	mov	ax, 16Ch	;@59CF0
	push	ax	;@59CF3
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@59CF4
	inc	sp	;@59CF9
	inc	sp	;@59CFA
	jmp	@@16	;@59CFB
@@13:	cmp	word ptr [bp+8], 21h	;@59CFE
	jne	@@14	;@59D02
	mov	es, word ptr ds:[83A2h]	;@59D04
	mov	ax, word ptr es:[si+0Ch]	;@59D08
	mov	dx, word ptr es:[si+0Ah]	;@59D0C
	mov	bx, di	;@59D10
	shl	bx, 1	;@59D12
	shl	bx, 1	;@59D14
	shl	bx, 1	;@59D16
	cmp	ax, word ptr [bx+399Ah]	;@59D18
	jne	@@14	;@59D1C
	cmp	dx, word ptr [bx+3998h]	;@59D1E
	jne	@@14	;@59D22
	mov	ax, 16Ch	;@59D24
	push	ax	;@59D27
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@59D28
	inc	sp	;@59D2D
	inc	sp	;@59D2E
	jmp	short @@16	;@59D2F
@@14:	cmp	word ptr [bp+8], 22h	;@59D31
	jne	@@15	;@59D35
	mov	es, word ptr ds:[83A2h]	;@59D37
	mov	ax, word ptr es:[si+0Ch]	;@59D3B
	mov	dx, word ptr es:[si+0Ah]	;@59D3F
	mov	bx, di	;@59D43
	shl	bx, 1	;@59D45
	shl	bx, 1	;@59D47
	shl	bx, 1	;@59D49
	cmp	ax, word ptr [bx+399Eh]	;@59D4B
	jne	@@15	;@59D4F
	cmp	dx, word ptr [bx+399Ch]	;@59D51
	jne	@@15	;@59D55
	mov	ax, 16Ch	;@59D57
	push	ax	;@59D5A
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@59D5B
	inc	sp	;@59D60
	inc	sp	;@59D61
	jmp	short @@16	;@59D62
@@15:	mov	es, word ptr ds:[83A2h]	;@59D64
	push	word ptr es:[si+0Ch]	;@59D68
	push	word ptr es:[si+0Ah]	;@59D6C
	push	di	;@59D70
	call	dword ptr ds:[830Ch]	;@59D71
	mov	es, word ptr ds:[83A2h]	;@59D75
	mov	word ptr es:[si+0Ch], dx	;@59D79
	mov	word ptr es:[si+0Ah], ax	;@59D7D
	mov	word ptr es:[si+2], di	;@59D81
@@16:	pop	di	;@59D85
	pop	si	;@59D86
	pop	bp	;@59D87
	dec	bp	;@59D88
	ret	6	;@59D89
STBIN5:	inc	bp	;@59D8C
	push	bp	;@59D8D
	mov	bp, sp	;@59D8E
	push	si	;@59D90
	push	di	;@59D91
	mov	si, word ptr [bp+4]	;@59D92
	mov	bx, word ptr [bp+6]	;@59D95
	mov	es, word ptr ds:[83A2h]	;@59D98
	mov	di, word ptr es:[bx+8]	;@59D9C
	push	di	;@59DA0
	push	si	;@59DA1
	mov	ax, 3	;@59DA2
	push	ax	;@59DA5
	call	POINTER_TARGETS_COMPATIBLE	;@59DA6
	or	ax, ax	;@59DA9
	jne	@@3	;@59DAB
	mov	es, word ptr ds:[65B6h]	;@59DAD
	mov	bx, word ptr es:[di+3]	;@59DB1
	cmp	byte ptr es:[bx], 2	;@59DB5
	ja	@@1	;@59DB9
	mov	bx, word ptr es:[si+3]	;@59DBB
	cmp	byte ptr es:[bx], 2	;@59DBF
	ja	@@1	;@59DC3
	push	di	;@59DC5
	push	si	;@59DC6
	call	POINTER_KIND_COMPATIBLE	;@59DC7
	or	ax, ax	;@59DCA
	je	@@1	;@59DCC
	mov	ax, 17Bh	;@59DCE
	jmp	short @@2	;@59DD1
@@1:	mov	ax, 175h	;@59DD3
@@2:	push	ax	;@59DD6
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@59DD7
	inc	sp	;@59DDC
	inc	sp	;@59DDD
@@3:	push	word ptr [bp+6]	;@59DDE
	push	si	;@59DE1
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@59DE2
	pop	di	;@59DE7
	pop	si	;@59DE8
	pop	bp	;@59DE9
	dec	bp	;@59DEA
	ret	4	;@59DEB
STBIN6:	push	bp	;@59DEE
	mov	bp, sp	;@59DEF
	push	si	;@59DF1
	push	di	;@59DF2
	mov	si, word ptr [bp+6]	;@59DF3
	mov	es, word ptr ds:[83A2h]	;@59DF6
	mov	bx, word ptr es:[si]	;@59DFA
	cmp	bx, 7	;@59DFD
	je	@@6	;@59E00
	jg	@@1	;@59E02
	dec	bx	;@59E04
	cmp	bx, 5	;@59E05
	ja	@@8	;@59E08
	shl	bx, 1	;@59E0A
	jmp	word ptr cs:[bx+2DA6h]	;@59E0C
@@1:	cmp	bx, 25h	;@59E11
	je	@@2	;@59E14
	cmp	bx, 31h	;@59E16
	je	@@6	;@59E19
	cmp	bx, 33h	;@59E1B
	je	@@6	;@59E1E
	jmp	short @@8	;@59E20
@@2:	mov	es, word ptr ds:[83A2h]	;@59E22
	cmp	word ptr es:[si+2], 13h	;@59E26
	je	@@3	;@59E2B
	jmp	short @@8	;@59E2D
@@3:	mov	es, word ptr ds:[83A2h]	;@59E2F
	mov	di, word ptr es:[si+0Ch]	;@59E33
	push	word ptr es:[di+0Ah]	;@59E37
	push	cs	;@59E3B
	call	STBIN6	;@59E3C
	or	ax, ax	;@59E3F
	je	@@4	;@59E41
	mov	es, word ptr ds:[83A2h]	;@59E43
	push	word ptr es:[di+0Ch]	;@59E47
	push	cs	;@59E4B
	call	STBIN6	;@59E4C
	or	ax, ax	;@59E4F
	je	@@4	;@59E51
	mov	ax, 1	;@59E53
	jmp	short @@5	;@59E56
@@4:	xor	ax, ax	;@59E58
@@5:	jmp	short @@9	;@59E5A
@@6:	mov	es, word ptr ds:[83A2h]	;@59E5C
	cmp	word ptr es:[si+2], 11h	;@59E60
	jne	@@7	;@59E65
	jmp	short @@8	;@59E67
@@7:	mov	ax, 1	;@59E69
	jmp	short @@9	;@59E6C
@@8:	xor	ax, ax	;@59E6E
@@9:	pop	di	;@59E70
	pop	si	;@59E71
	pop	bp	;@59E72
	retf	2	;@59E73
	db	8Ch, 2Dh, 9Eh, 2Dh, 9Eh, 2Dh, 8Ch, 2Dh, 8Ch, 2Dh, 8Ch, 2Dh	;@59E76
STBIN7:	inc	bp	;@59E82
	push	bp	;@59E83
	mov	bp, sp	;@59E84
	push	si	;@59E86
	push	di	;@59E87
	mov	di, word ptr [bp+4]	;@59E88
	mov	bx, word ptr [bp+6]	;@59E8B
	mov	es, word ptr ds:[65B6h]	;@59E8E
	mov	si, word ptr es:[bx+5]	;@59E92
	jmp	short @@3	;@59E96
@@1:	mov	es, word ptr ds:[7AC0h]	;@59E98
	mov	al, byte ptr es:[si+8]	;@59E9C
	mov	ah, 0	;@59EA0
	test	ax, di	;@59EA2
	je	@@2	;@59EA4
	mov	ax, 1	;@59EA6
	jmp	short @@4	;@59EA9
@@2:	mov	es, word ptr ds:[7AC0h]	;@59EAB
	mov	si, word ptr es:[si]	;@59EAF
@@3:	or	si, si	;@59EB2
	jne	@@1	;@59EB4
	xor	ax, ax	;@59EB6
@@4:	pop	di	;@59EB8
	pop	si	;@59EB9
	pop	bp	;@59EBA
	dec	bp	;@59EBB
	ret	4	;@59EBC
	push	bp	;@59EBF
	mov	bp, sp	;@59EC0
	sub	sp, 14h	;@59EC2
	push	si	;@59EC5
	push	di	;@59EC6
	mov	si, word ptr [bp+6]	;@59EC7
	lea	ax, [bp-14h]	;@59ECA
	push	ss	;@59ECD
	push	ax	;@59ECE
	mov	ax, 847Ch	;@59ECF
	push	ds	;@59ED2
	push	ax	;@59ED3
	mov	cx, 13h	;@59ED4
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@59ED7
	mov	ax, 7AB8h	;@59EDC
	push	ax	;@59EDF
	mov	es, word ptr ds:[83A2h]	;@59EE0
	mov	bx, word ptr es:[si+8]	;@59EE4
	mov	es, word ptr ds:[65B6h]	;@59EE8
	push	word ptr es:[bx+5]	;@59EEC
	db	9Ah, 4Dh, 0, 58h, 3	; lcall 0x358, 0x4d	;@59EF0
	cmp	byte ptr ds:[7A19h], 0	;@59EF5
	je	@@5	;@59EFA
	mov	byte ptr ds:[7A19h], 0	;@59EFC
	mov	ax, word ptr ds:[847Ch]	;@59F01
	jmp	short @@6	;@59F04
@@5:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@59F06
@@6:	xor	ax, ax	;@59F0B
	push	ax	;@59F0D
	push	ax	;@59F0E
	push	cs	;@59F0F
	call	L570D0	;@59F10
	mov	di, ax	;@59F13
	or	di, di	;@59F15
	jne	@@7	;@59F17
	mov	ax, si	;@59F19
	jmp	short @@9	;@59F1B
@@7:	cmp	word ptr ds:[847Ch], 7	;@59F1D
	je	@@8	;@59F22
	xor	ax, ax	;@59F24
	xor	dx, dx	;@59F26
	push	ax	;@59F28
	push	dx	;@59F29
	mov	ax, 2Bh	;@59F2A
	push	ax	;@59F2D
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@59F2E
	add	sp, 6	;@59F33
	mov	ax, si	;@59F36
	jmp	short @@9	;@59F38
@@8:	mov	ax, 1	;@59F3A
	push	ax	;@59F3D
	db	9Ah, 34h, 0, 58h, 3	; lcall 0x358, 0x34	;@59F3E
	mov	ax, 847Ch	;@59F43
	push	ds	;@59F46
	push	ax	;@59F47
	lea	ax, [bp-14h]	;@59F48
	push	ss	;@59F4B
	push	ax	;@59F4C
	mov	cx, 13h	;@59F4D
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@59F50
	mov	ax, 8	;@59F55
	push	ax	;@59F58
	push	di	;@59F59
	push	si	;@59F5A
	push	cs	;@59F5B
	call	L58F12	;@59F5C
@@9:	pop	di	;@59F5F
	pop	si	;@59F60
	mov	sp, bp	;@59F61
	pop	bp	;@59F63
	retf	2	;@59F64
	push	bp	;@59F67
	mov	bp, sp	;@59F68
	push	si	;@59F6A
	mov	si, word ptr [bp+6]	;@59F6B
	mov	es, word ptr ds:[83A2h]	;@59F6E
	cmp	word ptr es:[si], 1	;@59F72
	jne	@@10	;@59F76
	test	word ptr es:[si+4], 4	;@59F78
	jne	@@10	;@59F7E
	mov	ax, 1	;@59F80
	jmp	short @@11	;@59F83
@@10:	xor	ax, ax	;@59F85
@@11:	pop	si	;@59F87
	pop	bp	;@59F88
	retf	2	;@59F89
	push	bp	;@59F8C
	mov	bp, sp	;@59F8D
	mov	ax, word ptr [bp+6]	;@59F8F
	cmp	ax, word ptr ds:[7A3Bh]	;@59F92
	jne	@@12	;@59F96
	mov	ax, 1	;@59F98
	jmp	short @@13	;@59F9B
@@12:	xor	ax, ax	;@59F9D
@@13:	pop	bp	;@59F9F
	retf	2	;@59FA0
O128	ends

G59FA3	segment byte public 'CODE'
	db	0C6h, 3, 8Ch, 3, 52h, 3, 18h, 3, 0DEh, 1, 83h, 1, 65h, 1, 33h	;@59FA3
	db	1, 0F6h, 0, 2Eh, 0, 0EDh, 7, 0DCh, 7, 0A9h, 7, 8Bh, 7, 4Eh, 7
	db	34h, 7, 0, 7, 0FAh, 6, 0ABh, 6, 7Ch, 6, 54h, 6, 0FDh, 5, 0DFh
	db	5, 7Bh, 5, 45h, 5, 3Fh, 5, 21h, 5, 0D8h, 4, 8Fh, 4, 55h, 4, 1Bh
	db	4, 0EDh, 0Bh, 0D9h, 0Bh, 0B6h, 0Bh, 0ABh, 0Bh, 6Bh, 0Bh, 1Dh, 0Bh
	db	0E7h, 0Ah, 0B7h, 0Ah, 0A3h, 0Ah, 75h, 0Ah, 3Ah, 0Ah, 12h, 0Ah
	db	0E6h, 9, 64h, 9, 25h, 9, 0Eh, 9, 0FFh, 8, 0ECh, 8, 0D0h, 8, 0C0h
	db	8, 0B8h, 8, 0A0h, 8, 84h, 8, 64h, 8, 33h, 8, 14h, 8, 0ECh, 0Fh
	db	0CCh, 0Fh, 0C1h, 0Fh, 98h, 0Fh, 56h, 0Fh, 23h, 0Fh, 0Dh, 0Fh, 0D6h
	db	0Eh, 0ADh, 0Eh, 8Ah, 0Eh, 4Bh, 0Eh, 11h, 0Eh, 0F3h, 0Dh, 0B9h
	db	0Dh, 0AAh, 0Dh, 0A3h, 0Dh, 86h, 0Dh, 66h, 0Dh, 56h, 0Dh, 39h, 0Dh
	db	28h, 0Dh, 0DCh, 0Ch, 0D1h, 0Ch, 0BAh, 0Ch, 91h, 0Ch, 6Bh, 0Ch
	db	60h, 0Ch, 34h, 0Ch, 0EBh, 13h, 0D2h, 13h, 0C5h, 13h, 0AEh, 13h
	db	0A1h, 13h, 72h, 13h, 33h, 13h, 8, 13h, 64h, 12h, 58h, 12h, 0ECh
	db	11h, 0ACh, 11h, 54h, 11h, 36h, 11h, 0FBh, 17h, 5Ah, 17h, 87h, 16h
	db	6Ch, 16h, 60h, 16h, 52h, 16h, 47h, 16h, 0F6h, 15h, 0CFh, 15h, 5
	db	15h, 7Ch, 14h, 0FFh, 13h, 0DDh, 1Bh, 27h, 1Bh, 4, 1Ah, 0C5h, 19h
	db	0BDh, 19h, 6Eh, 19h, 58h, 19h, 3Bh, 19h, 1Fh, 19h, 0FDh, 18h, 0EEh
	db	18h, 0Fh, 18h, 0BEh, 1Fh, 69h, 1Fh, 0F3h, 1Eh, 0B4h, 1Eh, 30h
	db	1Eh, 34h, 1Dh, 0C3h, 1Ch, 0A4h, 1Ch, 5Ah, 1Ch, 4Eh, 1Ch, 0D7h
	db	23h, 0CAh, '#g#', 0DDh, 21h, 94h, '!h!R!', 8Dh, ' $ ', 0E5h, 27h
	db	0CEh, 27h, 0C6h, 27h, 86h, 27h, 79h, 27h, 3Fh, 27h, 0Eh, 27h, 0B3h
	db	26h, 96h, 26h, 8Bh, 26h, 1Eh, 26h, 0E6h, 25h, 0A7h, '%[%', 0FFh
	db	24h, 0DDh, 24h, 9Ch, 24h, 8Fh, '$@$', 18h, 24h, 0D5h, 2Bh, 98h
	db	'+v+', 0D7h, 2Ah, 0BFh, 29h, 94h, 29h, 9Eh, 28h, 83h, '.q.a.9.#.'
	db	0Ah, 2Eh, 15h, 2Dh, 0Ah, 2Dh, 8Eh, ',[,', 27h, 2Ch, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G59FA3	ends

O129	segment para public 'CODE'
	assume	cs:O129
L5A160:	push	bp	;@5A160
	mov	bp, sp	;@5A161
	mov	ax, 5	;@5A163
	push	ax	;@5A166
	db	9Ah, 25h, 0, 0, 4	; lcall 0x400, 0x25	;@5A167
	pop	bp	;@5A16C
	retf	;@5A16D
	push	bp	;@5A16E
	mov	bp, sp	;@5A16F
	push	si	;@5A171
	push	ds	;@5A172
	mov	ax, 79BAh	;@5A173
	push	ax	;@5A176
	xor	ax, ax	;@5A177
	push	ax	;@5A179
	db	9Ah, 20h, 0, 40h, 3	; lcall 0x340, 0x20	;@5A17A
	push	ax	;@5A17F
	push	word ptr ds:[69B8h]	;@5A180
	mov	al, 0	;@5A184
	push	ax	;@5A186
	db	9Ah, 2Ah, 0, 18h, 4	; lcall 0x418, 0x2a	;@5A187
	mov	si, ax	;@5A18C
	or	si, si	;@5A18E
	jne	@@1	;@5A190
	mov	ax, 5Ah	;@5A192
	push	ax	;@5A195
	push	ds	;@5A196
	mov	ax, 79BAh	;@5A197
	push	ax	;@5A19A
	db	9Ah, 2Fh, 0, 48h, 3	; lcall 0x348, 0x2f	;@5A19B
	mov	ax, 0FFFFh	;@5A1A0
	jmp	short @@4	;@5A1A3
@@1:	mov	es, word ptr ds:[65DEh]	;@5A1A5
	mov	bx, word ptr es:[si+8]	;@5A1A9
	mov	es, word ptr ds:[65B6h]	;@5A1AD
	cmp	byte ptr es:[bx], 12h	;@5A1B1
	jne	@@3	;@5A1B5
	cmp	word ptr [bp+6], 0	;@5A1B7
	jne	@@2	;@5A1BB
	mov	es, word ptr ds:[65DEh]	;@5A1BD
	mov	bx, word ptr es:[si+8]	;@5A1C1
	mov	es, word ptr ds:[65B6h]	;@5A1C5
	cmp	word ptr es:[bx+5], 0	;@5A1C9
	je	@@4	;@5A1CE
@@2:	mov	ax, si	;@5A1D0
	jmp	short @@4	;@5A1D2
@@3:	xor	ax, ax	;@5A1D4
@@4:	pop	si	;@5A1D6
	pop	bp	;@5A1D7
	retf	2	;@5A1D8
O129	ends

G5A1DB	segment byte public 'CODE'
	db	3Eh, 0, 2Ah, 0, 1Dh, 0, 0Ah, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@5A1DB
	db	0, 0
G5A1DB	ends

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
	call	L5A4D2	;@5A222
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
	jmp	@@8	;@5A253
@@1:	shl	bx, 1	;@5A256
	jmp	word ptr cs:[bx+2BCh]	;@5A258
@@2:	sub	bx, 23h	;@5A25D
	cmp	bx, 13h	;@5A260
	jbe	@@3	;@5A263
	jmp	@@8	;@5A265
@@3:	shl	bx, 1	;@5A268
	jmp	word ptr cs:[bx+294h]	;@5A26A
@@4:	les	bx, dword ptr [bp+0Ch]	;@5A26F
	cmp	word ptr es:[bx], si	;@5A272
	jne	@@5	;@5A275
	jmp	@@8	;@5A277
@@5:	test	di, 1	;@5A27A
	jne	@@6	;@5A27E
	jmp	@@8	;@5A280
@@6:	mov	es, word ptr ds:[83A2h]	;@5A283
	mov	bx, word ptr [bp-2]	;@5A287
	cmp	word ptr es:[bx], 7	;@5A28A
	jle	@@7	;@5A28E
	jmp	@@8	;@5A290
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
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@5A2B5
	les	bx, dword ptr [bp+8]	;@5A2BA
	mov	word ptr es:[bx], ax	;@5A2BD
	push	word ptr ds:[83A2h]	;@5A2C0
	push	word ptr es:[bx]	;@5A2C4
	push	word ptr ds:[83A2h]	;@5A2C7
	push	word ptr [bp-2]	;@5A2CB
	mov	cx, 14h	;@5A2CE
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@5A2D1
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
	jmp	@@10	;@5A2FB
	db	0C4h, 5Eh, 0Ch, '&97u', 3, 0E9h, 12h, 1, 0F7h, 0C7h, 2, 0, 75h	;@5A2FE
	db	3, 0E9h, 9, 1, 8Eh, 6, 0A2h, 83h, 8Bh, 5Eh, 0FEh, 26h, 83h, 3Fh
	db	7, 7Eh, 3, 0E9h, 0F9h, 0, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 1Ch, 8Ah
	db	87h, 0D9h, 35h, 98h, 50h, 26h, 0FFh, 74h, 8, 0FFh, 76h, 0FEh, 26h
	db	0FFh, 74h, 0Ch, 0FFh, 1Eh, 0D4h, 82h, 89h, 46h, 0FCh, 1Eh, 0B8h
	db	0A2h, 83h, 50h, 0B8h, 14h, 0, 50h, 9Ah, 2Fh, 0, 0E0h, 3, 0C4h
	db	5Eh, 8, 26h, 89h, 7, 0FFh, 36h, 0A2h, 83h, 26h, 0FFh, 37h, 0FFh
	db	36h, 0A2h, 83h, 0FFh, 76h, 0FEh, 0B9h, 14h, 0, 9Ah, 2, 4, 0, 0
	db	0B8h, 29h, 0, 50h, 0C4h, 5Eh, 0Ch, 26h, 8Bh, 1Fh, 8Eh, 6, 0A2h
	db	83h, 26h, 0FFh, 77h, 8, 0C4h, 5Eh, 0Ch, 26h, 0FFh, 37h, 0FFh, 76h
	db	0FCh, 0FFh, 1Eh, 0D4h, 82h, 0C4h, 5Eh, 0Ch, 26h, 89h, 7, 0E9h
	db	0E8h, 0, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 44h, 0Ah, 89h, 46h, 0FEh
	db	0FFh, 76h, 0Eh, 0FFh, 76h, 0Ch, 16h, 8Dh, 46h, 0FEh, 50h, 26h
	db	0FFh, 74h, 0Ah, 57h, 0E8h, 78h, 0FEh, 8Eh, 6, 0A2h, 83h, 8Bh, 46h
	db	0FEh, 26h, 89h, 44h, 0Ah, 0E9h, 0BCh, 0, 0F7h, 0C7h, 2, 0, 74h
	db	2Ch, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 44h, 0Ch, 89h, 46h, 0FEh, 0FFh
	db	76h, 0Eh, 0FFh, 76h, 0Ch, 16h, 8Dh, 46h, 0FEh, 50h, 26h, 0FFh
	db	74h, 0Ch, 0B8h, 2, 0, 50h, 0E8h, 43h, 0FEh, 8Eh, 6, 0A2h, 83h
	db	8Bh, 46h, 0FEh, 26h, 89h, 44h, 0Ch, 8Eh, 6, 0A2h, 83h, 26h, 8Bh
	db	44h, 0Ah, 89h, 46h, 0FEh, 16h, 8Dh, 46h, 0FEh, 50h, 16h, 50h, 26h
	db	0FFh, 74h, 0Ah, 0B8h, 3, 0, 50h, 0E8h, 1Bh, 0FEh, 8Eh, 6, 0A2h
	db	83h, 8Bh, 46h, 0FEh, 26h, 89h, 44h, 0Ah, 0EBh, 60h
@@8:	mov	es, word ptr ds:[83A2h]	;@5A41B
	cmp	word ptr es:[si+0Ch], 0	;@5A41F
	je	@@9	;@5A424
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
@@9:	mov	es, word ptr ds:[83A2h]	;@5A44B
	cmp	word ptr es:[si+0Ah], 0	;@5A44F
	je	@@10	;@5A454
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
@@10:	pop	di	;@5A47B
	pop	si	;@5A47C
	mov	sp, bp	;@5A47D
	pop	bp	;@5A47F
	dec	bp	;@5A480
	ret	0Ch	;@5A481
	db	0Eh, 1, 0Eh, 1, 8Bh, 2, 2Bh, 2, 8Bh, 2, 8Bh, 2, 2Bh, 2, 0CFh, 1	;@5A484
	db	2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2
	db	0A3h, 1, 2Bh, 2, 2Bh, 2, 8Bh, 2, 8Bh, 2, 8Bh, 2, 8Bh, 2, 8Bh, 2
	db	8Bh, 2, 8Bh, 2, 8Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2
	db	2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2, 2Bh, 2, 7Fh, 0
L5A4D2:	push	bp	;@5A4D2
	mov	bp, sp	;@5A4D3
	sub	sp, 0Ah	;@5A4D5
	push	si	;@5A4D8
	push	di	;@5A4D9
	mov	si, word ptr [bp+6]	;@5A4DA
	cmp	sp, 912Ch	;@5A4DD
	jae	@@1	;@5A4E1
	mov	ax, 6	;@5A4E3
	push	ax	;@5A4E6
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@5A4E7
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
	jmp	@@11	;@5A505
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
	jmp	@@11	;@5A566
@@7:	mov	es, word ptr ds:[83A2h]	;@5A569
	push	word ptr es:[si+0Ah]	;@5A56D
	push	cs	;@5A571
	call	L5A4D2	;@5A572
	mov	es, word ptr ds:[83A2h]	;@5A575
	mov	word ptr es:[si+0Ah], ax	;@5A579
	mov	di, ax	;@5A57D
	cmp	word ptr es:[si], 33h	;@5A57F
	jne	@@8	;@5A583
	mov	ax, si	;@5A585
	jmp	@@11	;@5A587
@@8:	mov	es, word ptr ds:[83A2h]	;@5A58A
	push	word ptr es:[si+0Ch]	;@5A58E
	push	cs	;@5A592
	call	L5A4D2	;@5A593
	mov	es, word ptr ds:[83A2h]	;@5A596
	mov	word ptr es:[si+0Ch], ax	;@5A59A
	mov	word ptr [bp-4], ax	;@5A59E
	mov	bx, word ptr es:[si]	;@5A5A1
	sub	bx, 8	;@5A5A4
	cmp	bx, 2Ah	;@5A5A7
	jbe	@@9	;@5A5AA
	jmp	@@10	;@5A5AC
@@9:	shl	bx, 1	;@5A5AF
	jmp	word ptr cs:[bx+9D0h]	;@5A5B1
	db	8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5, 26h, 3Bh, 4, 75h, 0Ch, 56h, 57h	;@5A5B6
	db	0FFh, 76h, 0FCh, 0E8h, 0D9h, 0Dh, 8Bh, 0F0h, 0EBh, 30h, 8Eh, 6
	db	0A2h, 83h, 8Bh, 5Eh, 0FCh, 26h, 8Bh, 7, 26h, 3Bh, 4, 75h, 0Ch
	db	56h, 0FFh, 76h, 0FCh, 57h, 0E8h, 0BEh, 0Dh, 8Bh, 0F0h, 0EBh, 15h
	db	8Eh, 6, 0A2h, 83h, 26h, 83h, 3Dh, 2, 75h, 0Bh, 8Bh, 46h, 0FCh
	db	26h, 89h, 44h, 0Ah, 26h, 89h, 7Ch, 0Ch, 8Eh, 6, 0A2h, 83h, 26h
	db	8Bh, 44h, 0Ch, 89h, 46h, 0FCh, 26h, 8Bh, 7Ch, 0Ah, 8Bh, 5Eh, 0FCh
	db	26h, 83h, 3Fh, 2, 74h, 3, 0E9h, 8Dh, 5, 26h, 83h, 7Fh, 0Ch, 0
	db	7Ch, 55h, 7Fh, 7, 26h, 83h, 7Fh, 0Ah, 0, 76h, 4Ch, 8Bh, 5Eh, 0FCh
	db	8Eh, 6, 0A2h, 83h, 26h, 0FFh, 77h, 0Ch, 26h, 0FFh, 77h, 0Ah, 90h
	db	0Eh, 0E8h, 0FEh, 11h, 89h, 46h, 0FEh, 83h, 7Eh, 0FEh, 0, 75h, 5
	db	8Bh, 0C7h, 0E9h, 61h, 5, 83h, 7Eh, 0FEh, 0, 7Fh, 3, 0E9h, 52h
	db	5, 8Bh, 46h, 0FEh, 99h, 8Bh, 5Eh, 0FCh, 8Eh, 6, 0A2h, 83h, 26h
	db	89h, 57h, 0Ch, 26h, 89h, 47h, 0Ah, 26h, 0C7h, 47h, 2, 2, 0, 26h
	db	0C7h, 4, 0Dh, 0, 0E9h, 31h, 5, 8Bh, 5Eh, 0FCh, 8Eh, 6, 0A2h, 83h
	db	26h, 8Bh, 47h, 0Ah, 26h, 0Bh, 47h, 0Ch, 74h, 3, 0E9h, 1Dh, 5, 26h
	db	83h, 3Dh, 2, 75h, 3, 0E9h, 14h, 5, 26h, 0C7h, 4, 2Ah, 0, 8Bh, 0C6h
	db	0E9h, 10h, 5, 8Eh, 6, 0A2h, 83h, 8Bh, 5Eh, 0FCh, 26h, 83h, 3Fh
	db	2, 74h, 3, 0E9h, 0FAh, 4, 26h, 83h, 7Fh, 0Ch, 0, 7Dh, 3, 0E9h
	db	0F0h, 4, 7Fh, 0Ah, 26h, 83h, 7Fh, 0Ah, 0, 77h, 3, 0E9h, 0E4h, 4
	db	8Bh, 5Eh, 0FCh, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 77h, 0Ch, 26h, 0FFh
	db	77h, 0Ah, 90h, 0Eh, 0E8h, 65h, 11h, 89h, 46h, 0FEh, 83h, 7Eh, 0FEh
	db	0, 75h, 5, 8Bh, 0C7h, 0E9h, 0C8h, 4, 83h, 7Eh, 0FEh, 0, 7Fh, 3
	db	0E9h, 0B9h, 4, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 2, 0F6h, 87h
	db	0EAh, 9, 20h, 75h, 3, 0E9h, 0A7h, 4, 8Bh, 46h, 0FEh, 99h, 8Bh
	db	5Eh, 0FCh, 26h, 89h, 57h, 0Ch, 26h, 89h, 47h, 0Ah, 26h, 0C7h, 47h
	db	2, 2, 0, 26h, 0C7h, 4, 0Eh, 0, 0E9h, 8Ah, 4, 8Eh, 6, 0A2h, 83h
	db	8Bh, 5Eh, 0FCh, 26h, 83h, 3Fh, 2, 74h, 3, 0E9h, 7Ah, 4, 26h, 83h
	db	7Fh, 0Ch, 0, 7Dh, 3, 0E9h, 70h, 4, 7Fh, 0Ah, 26h, 83h, 7Fh, 0Ah
	db	0, 77h, 3, 0E9h, 64h, 4, 8Bh, 5Eh, 0FCh, 8Eh, 6, 0A2h, 83h, 26h
	db	0FFh, 77h, 0Ch, 26h, 0FFh, 77h, 0Ah, 90h, 0Eh, 0E8h, 0E5h, 10h
	db	89h, 46h, 0FEh, 83h, 7Eh, 0FEh, 0, 75h, 19h, 8Bh, 5Eh, 0FCh, 8Eh
	db	6, 0A2h, 83h, 26h, 0C7h, 47h, 0Ch, 0, 0, 26h, 0C7h, 47h, 0Ah, 0
	db	0, 8Bh, 46h, 0FCh, 0E9h, 34h, 4, 83h, 7Eh, 0FEh, 0, 7Fh, 3, 0E9h
	db	25h, 4, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 2, 0F6h, 87h, 0EAh, 9
	db	20h, 75h, 3, 0E9h, 13h, 4, 8Bh, 5Eh, 0FCh, 26h, 83h, 6Fh, 0Ah
	db	1, 26h, 83h, 5Fh, 0Ch, 0, 26h, 0C7h, 4, 0Fh, 0, 0E9h, 0FEh, 3
	db	57h, 90h, 0Eh, 0E8h, 0E2h, 10h, 8Bh, 0F8h, 8Eh, 6, 0A2h, 83h, 26h
	db	83h, '=2u*&', 0FFh, 75h, 0Ah, 9Ah, 3Eh, 0, 28h, 4, 0Bh, 0C0h, 74h
	db	1Dh, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 7Dh, 0Ah, 26h, 8Bh, 44h, 8, 26h
	db	89h, 45h, 8, 26h, 8Bh, 44h, 2, 26h, 89h, 45h, 2, 8Bh, 0C7h, 0E9h
	db	0C8h, 3, 8Eh, 6, 0A2h, 83h, 26h, 89h, 7Ch, 0Ah, 8Bh, 0C6h, 0E9h
	db	0BBh, 3, 8Eh, 6, 0A2h, 83h, 26h, 83h, '=1u', 10h, 26h, 0FFh, 75h
	db	0Ah, 26h, 0FFh, 74h, 8, 9Ah, 61h, 0, 28h, 4, 0E9h, 0A1h, 3, 8Bh
	db	0C6h, 0E9h, 9Ch, 3, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 44h, 8, 89h, 46h
	db	0F8h, 8Bh, 5Eh, 0FCh, 26h, 83h, 3Fh, 2, 75h, 16h, 26h, 8Bh, 47h
	db	0Ah, 26h, 0Bh, 47h, 0Ch, 75h, 0Ch, 57h, 0FFh, 76h, 0F8h, 9Ah, 61h
	db	0, 28h, 4, 0E9h, 72h, 3, 8Eh, 6, 0A2h, 83h, 26h, 83h, '=2uD', 8Bh
	db	5Eh, 0FCh, 26h, 83h, 3Fh, 2, 'u5&', 8Bh, 5Dh, 0Ah, 26h, 83h, 3Fh
	db	1, 74h, 0Dh, 26h, 8Bh, 5Dh, 0Ah, 26h, 83h, 3Fh, 5, 74h, 3, 0E9h
	db	42h, 3, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 45h, 0Ah, 89h, 46h, 0FAh
	db	8Bh, 5Eh, 0FCh, 26h, 8Bh, 47h, 0Ah, 8Bh, 5Eh, 0FAh, 26h, 1, 47h
	db	0Ch, 8Bh, 0C7h, 0E9h, 2Ah, 3, 57h, 0FFh, 76h, 0FCh, 0EBh, 11h
	db	8Eh, 6, 0A2h, 83h, 8Bh, 5Eh, 0FCh, 26h, 83h, '?2u', 7, 0FFh, 76h
	db	0FCh, 57h, 0E8h, 55h, 0Eh, 8Eh, 6, 0A2h, 83h, 26h, 83h, 3Dh, 2
	db	74h, 6, 26h, 83h, '=2u', 0Ch, 8Bh, 46h, 0FCh, 89h, 46h, 0FAh, 89h
	db	7Eh, 0FCh, 8Bh, 7Eh, 0FAh, 8Eh, 6, 0A2h, 83h, 8Bh, 46h, 0FCh, 26h
	db	89h, 44h, 0Ch, 26h, 89h, 7Ch, 0Ah, 26h, 8Bh, 5, 26h, 3Bh, 4, 75h
	db	0Bh, 56h, 57h, 0FFh, 76h, 0FCh, 0E8h, 0CCh, 0Ah, 0E9h, 0D2h, 2
	db	8Eh, 6, 0A2h, 83h, 8Bh, 5Eh, 0FCh, 26h, 8Bh, 7, 26h, 3Bh, 4, 75h
	db	0Bh, 56h, 0FFh, 76h, 0FCh, 57h, 0E8h, 0B2h, 0Ah, 0E9h, 0B8h, 2
	db	8Eh, 6, 0A2h, 83h, 8Bh, 5Eh, 0FCh, 26h, 83h, 3Fh, 2, 74h, 3, 0E9h
	db	0A2h, 2, 26h, 8Bh, 47h, 0Ah, 26h, 0Bh, 47h, 0Ch, 74h, 3, 0E9h
	db	95h, 2, 26h, 8Bh, 45h, 2, '&;D', 2, 74h, 0Ch, 57h, 26h, 0FFh, 74h
	db	8, 9Ah, 61h, 0, 28h, 4, 8Bh, 0F8h, 8Bh, 0C7h, 0E9h, 80h, 2, 8Eh
	db	6, 0A2h, 83h, 26h, 8Bh, 5, 26h, 3Bh, 4, 75h, 0Bh, 56h, 57h, 0FFh
	db	76h, 0FCh, 0E8h, 63h, 0Ah, 0E9h, 69h, 2, 8Eh, 6, 0A2h, 83h, 8Bh
	db	5Eh, 0FCh, 26h, 8Bh, 7, 26h, 3Bh, 4, 74h, 3, 0E9h, 51h, 2, 56h
	db	0FFh, 76h, 0FCh, 57h, 0E8h, 46h, 0Ah, 0E9h, 4Ch, 2, 8Eh, 6, 0A2h
	db	83h, 26h, 8Bh, 5, 26h, 3Bh, 4, 75h, 0Bh, 56h, 57h, 0FFh, 76h, 0FCh
	db	0E8h, 2Fh, 0Ah, 0E9h, 35h, 2, 8Eh, 6, 0A2h, 83h, 8Bh, 5Eh, 0FCh
	db	26h, 8Bh, 7, 26h, 3Bh, 4, 75h, 0Bh, 56h, 0FFh, 76h, 0FCh, 57h
	db	0E8h, 15h, 0Ah, 0E9h, 1Bh, 2, 8Eh, 6, 0A2h, 83h, 8Bh, 5Eh, 0FCh
	db	26h, 83h, 3Fh, 2, 74h, 3, 0E9h, 5, 2, 26h, 8Bh, 47h, 0Ah, 26h
	db	0Bh, 47h, 0Ch, 74h, 3, 0E9h, 0F8h, 1, 8Bh, 0C7h, 0E9h, 0F9h, 1
	db	8Eh, 6, 0A2h, 83h, 8Bh, 5Eh, 0FCh, 26h, 83h, 3Fh, 2, 74h, 3, 0E9h
	db	0E3h, 1, 26h, 8Bh, 47h, 0Ah, 26h, 0Bh, 47h, 0Ch, 74h, 3, 0E9h
	db	0D6h, 1, 26h, 8Bh, 44h, 2, 26h, 89h, 45h, 2, 26h, 8Bh, 44h, 8
	db	26h, 89h, 45h, 8, 8Bh, 0C7h, 0E9h, 0C7h, 1, 8Eh, 6, 0A2h, 83h
	db	8Bh, 5Eh, 0FCh, 26h, 83h, 3Fh, 2, 74h, 3, 0E9h, 0B1h, 1, 8Bh, 5Eh
	db	0FCh, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 47h, 0Ah, 26h, 0Bh, 47h, 0Ch
	db	75h, 5, 8Bh, 0C7h, 0E9h, 0A1h, 1, 8Eh, 6, 0A2h, 83h, 26h, 83h
	db	'=2u,&', 8Bh, 5Dh, 0Ah, 26h, 83h, 3Fh, 1, 74h, 0Ah, 26h, 8Bh, 5Dh
	db	0Ah, 26h, 83h, 3Fh, 5, 75h, 18h, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 75h
	db	0Ah, 8Bh, 5Eh, 0FCh, 26h, 8Bh, 47h, 0Ah, '&)D', 0Ch, 8Bh, 0C7h
	db	0E9h, 6Bh, 1, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 2, 0F6h, 87h, 0EAh
	db	9, 20h, 74h, 3, 0E9h, 53h, 1, 8Bh, 5Eh, 0FCh, 8Eh, 6, 0A2h, 83h
	db	26h, 8Bh, 47h, 0Ch, 26h, 8Bh, 57h, 0Ah, 0F7h, 0D8h, 0F7h, 0DAh
	db	1Dh, 0, 0, 26h, 89h, 47h, 0Ch, 26h, 89h, 57h, 0Ah, 26h, 0C7h, 4
	db	8, 0, 26h, 83h, 3Dh, 8, 74h, 3, 0E9h, 27h, 1, 56h, 57h, 0FFh, 76h
	db	0FCh, 0E8h, 1Ch, 9, 0E9h, 22h, 1, 8Eh, 6, 0A2h, 83h, 26h, 83h
	db	3Dh, 2, 'u"&', 8Bh, 45h, 0Ah, 26h, 0Bh, 45h, 0Ch, 74h, 0Ah, 8Bh
	db	5Eh, 0FCh, 26h, 8Bh, 47h, 0Ah, 0E9h, 4, 1, 8Bh, 5Eh, 0FCh, 8Eh
	db	6, 0A2h, 83h, 26h, 8Bh, 47h, 0Ch, 0E9h, 0F6h, 0, 8Bh, 0C6h, 0E9h
	db	0F1h, 0, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 0Ah, 26h, 8Bh, 1Fh
	db	83h, 0EBh, 1Dh, 83h, 0FBh, 5, 76h, 3, 0E9h, 0D5h, 0, 0D1h, 0E3h
	db	2Eh, 0FFh, 0A7h, 0C4h, 9, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 74h, 0Ah
	db	26h, 0FFh, 34h, 9Ah, 25h, 0, 90h, 4, 8Eh, 6, 0A2h, 83h, 26h, 89h
	db	4, 8Bh, 0C6h, 0E9h, 0B8h, 0, 8Eh, 6, 0A2h, 83h, 26h, 83h, 7Dh
	db	2, 0Fh, 74h, 3, 0E9h, 0A4h, 0, 0B8h, 6, 0, 50h, 0FFh, 1Eh, 24h
	db	83h, 89h, 46h, 0F6h, 57h, 0FFh, 76h, 0F6h, 9Ah, 61h, 0, 28h, 4
	db	8Eh, 6, 0A2h, 83h, 26h, 89h, 44h, 0Ah, 0FFh, 76h, 0FCh, 0FFh, 76h
	db	0F6h, 9Ah, 61h, 0, 28h, 4, 8Eh, 6, 0A2h, 83h, 26h, 89h, 44h, 0Ch
	db	8Bh, 46h, 0F6h, 26h, 89h, 44h, 8, 26h, 0C7h, 44h, 2, 6, 0, 0EBh
	db	66h, 8Eh, 6, 0A2h, 83h, 8Bh, 5Eh, 0FCh, 26h, 83h, 3Fh, 2, 75h
	db	27h, 26h, 8Bh, 47h, 0Ah, 26h, 0Bh, 47h, 0Ch, 75h, 1Dh, 57h, 9Ah
	db	34h, 0, 28h, 4, 8Bh, 0F8h, 8Eh, 6, 0A2h, 83h, 26h, 89h, 44h, 0Ah
	db	26h, 8Bh, 45h, 2, 8Bh, 5Eh, 0FCh, 26h, 89h, 47h, 2, 0EBh, 32h
	db	8Eh, 6, 0A2h, 83h, 26h, 83h, 3Dh, 2, 'u(&', 8Bh, 45h, 0Ah, 26h
	db	0Bh, 45h, 0Ch, 75h, 1Eh, 0FFh, 76h, 0FCh, 9Ah, 34h, 0, 28h, 4
	db	89h, 46h, 0FCh, 8Eh, 6, 0A2h, 83h, 26h, 89h, 44h, 0Ch, 8Bh, 5Eh
	db	0FCh, 26h, 8Bh, 47h, 2, 26h, 89h, 45h, 2
@@10:	push	si	;@5ABA6
	nop	;@5ABA7
	push	cs	;@5ABA8
	call	@@12	;@5ABA9
@@11:	pop	di	;@5ABAC
	pop	si	;@5ABAD
	mov	sp, bp	;@5ABAE
	pop	bp	;@5ABB0
	retf	2	;@5ABB1
	db	0E8h, 8, 0E8h, 8, 0E8h, 8, 0E8h, 8, 0E8h, 8, 0E8h, 8, 20h, 6, 0F5h	;@5ABB4
	db	7, 0C6h, 3, 0ACh, 4, 2Ch, 5, 0B6h, 9, 0B6h, 9, 3Ch, 7, 70h, 7
	db	70h, 7, 0B6h, 9, 0B6h, 9, 0B6h, 9, 0B6h, 9, 0B6h, 9, 0B6h, 9, 0B6h
	db	9, 0B6h, 9, 0B6h, 9, 0B6h, 9, 0B6h, 9, 50h, 9, 50h, 9, 4, 9, 4
	db	9, 4, 9, 4, 9, 0B6h, 9, 0B6h, 9, 9Ah, 8, 0B6h, 9, 0B6h, 9, 0B6h
	db	9, 0B6h, 9, 0B6h, 9, 0B6h, 9, 0C3h, 7, 0B6h, 9, 0B6h, 9, 0B6h
	db	9, 0CBh, 8, 0B8h, 5, 1, 6
@@12:	push	bp	;@5AC16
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
	je	@@13	;@5AC34
	jmp	@@31	;@5AC36
@@13:	cmp	word ptr [bp-2], 0	;@5AC39
	je	@@14	;@5AC3D
	mov	bx, word ptr [bp-2]	;@5AC3F
	cmp	word ptr es:[bx], 3	;@5AC42
	je	@@14	;@5AC46
	jmp	@@31	;@5AC48
@@14:	push	ss	;@5AC4B
	lea	ax, [bp-16h]	;@5AC4C
	push	ax	;@5AC4F
	push	word ptr ds:[83A2h]	;@5AC50
	mov	ax, di	;@5AC54
	add	ax, 0Ah	;@5AC56
	push	ax	;@5AC59
	mov	ax, 0Ah	;@5AC5A
	push	ax	;@5AC5D
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@5AC5E
	cmp	word ptr [bp-2], 0	;@5AC63
	je	@@15	;@5AC67
	push	ss	;@5AC69
	lea	ax, [bp-20h]	;@5AC6A
	push	ax	;@5AC6D
	push	word ptr ds:[83A2h]	;@5AC6E
	mov	ax, word ptr [bp-2]	;@5AC72
	add	ax, 0Ah	;@5AC75
	push	ax	;@5AC78
	mov	ax, 0Ah	;@5AC79
	push	ax	;@5AC7C
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@5AC7D
@@15:	mov	es, word ptr ds:[83A2h]	;@5AC82
	mov	bx, word ptr es:[si]	;@5AC86
	cmp	bx, 1Eh	;@5AC89
	je	@@23	;@5AC8C
	jg	@@21	;@5AC8E
	cmp	bx, 0Ah	;@5AC90
	jne	@@16	;@5AC93
	jmp	@@27	;@5AC95
@@16:	jg	@@19	;@5AC98
	cmp	bx, 8	;@5AC9A
	jne	@@17	;@5AC9D
	jmp	@@25	;@5AC9F
@@17:	cmp	bx, 9	;@5ACA2
	jne	@@18	;@5ACA5
	jmp	@@26	;@5ACA7
@@18:	jmp	@@29	;@5ACAA
@@19:	cmp	bx, 0Bh	;@5ACAD
	jne	@@20	;@5ACB0
	jmp	@@28	;@5ACB2
@@20:	cmp	bx, 1Dh	;@5ACB5
	je	@@23	;@5ACB8
	jmp	@@29	;@5ACBA
@@21:	sub	bx, 1Fh	;@5ACBD
	cmp	bx, 0Fh	;@5ACC0
	jbe	@@22	;@5ACC3
	jmp	@@29	;@5ACC5
@@22:	shl	bx, 1	;@5ACC8
	jmp	word ptr cs:[bx+1187h]	;@5ACCA
@@23:	push	ss	;@5ACCF
	lea	ax, [bp-16h]	;@5ACD0
	push	ax	;@5ACD3
	push	ss	;@5ACD4
	lea	ax, [bp-20h]	;@5ACD5
	push	ax	;@5ACD8
	db	9Ah, 6, 0, 50h, 0	; lcall 0x50, 6	;@5ACD9
	mov	word ptr [bp-8], ax	;@5ACDE
	mov	es, word ptr ds:[83A2h]	;@5ACE1
	mov	bx, word ptr es:[si]	;@5ACE5
	sub	bx, 1Dh	;@5ACE8
	cmp	bx, 5	;@5ACEB
	ja	@@24	;@5ACEE
	shl	bx, 1	;@5ACF0
	jmp	word ptr cs:[bx+117Bh]	;@5ACF2
	db	83h, 7Eh, 0F8h, 0, 75h, 5, 0B8h, 1, 0, 0EBh, 4Dh, 0EBh, 49h, 0EBh	;@5ACF7
	db	49h, 83h, 7Eh, 0F8h, 0, 74h, 5, 0B8h, 1, 0, 0EBh, 3Eh, 0EBh, 3Ah
	db	0EBh, 3Ah, 83h, 7Eh, 0F8h, 0, 7Eh, 5, 0B8h, 1, 0, 0EBh, 2Fh, 0EBh
	db	2Bh, 0EBh, 2Bh, 83h, 7Eh, 0F8h, 0, 7Dh, 5, 0B8h, 1, 0, 0EBh, 20h
	db	0EBh, 1Ch, 0EBh, 1Ch, 83h, 7Eh, 0F8h, 0, 7Ch, 5, 0B8h, 1, 0, 0EBh
	db	11h, 0EBh, 0Dh, 0EBh, 0Dh, 83h, 7Eh, 0F8h, 0, 7Fh, 5, 0B8h, 1
	db	0, 0EBh, 2, 33h, 0C0h, 89h, 46h, 0F8h
@@24:	mov	ax, 5	;@5AD52
	push	ax	;@5AD55
	call	dword ptr ds:[8324h]	;@5AD56
	push	ax	;@5AD5A
	mov	ax, word ptr [bp-8]	;@5AD5B
	cwd	;@5AD5E
	push	dx	;@5AD5F
	push	ax	;@5AD60
	call	dword ptr ds:[82D0h]	;@5AD61
	mov	di, ax	;@5AD65
	jmp	@@37	;@5AD67
@@25:	push	ss	;@5AD6A
	lea	ax, [bp-16h]	;@5AD6B
	push	ax	;@5AD6E
	push	ss	;@5AD6F
	lea	ax, [bp-20h]	;@5AD70
	push	ax	;@5AD73
	db	9Ah, 31h, 2, 48h, 0	; lcall 0x48, 0x231	;@5AD74
	jmp	short @@30	;@5AD79
@@26:	push	ss	;@5AD7B
	lea	ax, [bp-16h]	;@5AD7C
	push	ax	;@5AD7F
	push	ss	;@5AD80
	lea	ax, [bp-20h]	;@5AD81
	push	ax	;@5AD84
	db	9Ah, 4Bh, 2, 48h, 0	; lcall 0x48, 0x24b	;@5AD85
	jmp	short @@30	;@5AD8A
@@27:	push	ss	;@5AD8C
	lea	ax, [bp-16h]	;@5AD8D
	push	ax	;@5AD90
	push	ss	;@5AD91
	lea	ax, [bp-20h]	;@5AD92
	push	ax	;@5AD95
	db	9Ah, 65h, 2, 48h, 0	; lcall 0x48, 0x265	;@5AD96
	jmp	short @@30	;@5AD9B
@@28:	push	ss	;@5AD9D
	lea	ax, [bp-16h]	;@5AD9E
	push	ax	;@5ADA1
	push	ss	;@5ADA2
	lea	ax, [bp-20h]	;@5ADA3
	push	ax	;@5ADA6
	db	9Ah, 50h, 4, 48h, 0	; lcall 0x48, 0x450	;@5ADA7
	jmp	short @@30	;@5ADAC
	db	81h, 76h, 0F2h, 0, 80h, 0EBh, 5	;@5ADAE
@@29:	mov	ax, si	;@5ADB5
	jmp	@@38	;@5ADB7
@@30:	push	word ptr ds:[83A2h]	;@5ADBA
	mov	ax, di	;@5ADBE
	add	ax, 0Ah	;@5ADC0
	push	ax	;@5ADC3
	push	ss	;@5ADC4
	lea	ax, [bp-16h]	;@5ADC5
	push	ax	;@5ADC8
	mov	ax, 0Ah	;@5ADC9
	push	ax	;@5ADCC
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@5ADCD
	jmp	@@37	;@5ADD2
@@31:	mov	es, word ptr ds:[83A2h]	;@5ADD5
	cmp	word ptr es:[di], 2	;@5ADD9
	jne	@@32	;@5ADDD
	cmp	word ptr [bp-2], 0	;@5ADDF
	je	@@33	;@5ADE3
	mov	bx, word ptr [bp-2]	;@5ADE5
	cmp	word ptr es:[bx], 2	;@5ADE8
	je	@@33	;@5ADEC
@@32:	mov	ax, si	;@5ADEE
	jmp	@@38	;@5ADF0
@@33:	mov	es, word ptr ds:[83A2h]	;@5ADF3
	mov	ax, word ptr es:[di+0Ch]	;@5ADF7
	mov	dx, word ptr es:[di+0Ah]	;@5ADFB
	mov	word ptr [bp-4], ax	;@5ADFF
	mov	word ptr [bp-6], dx	;@5AE02
	cmp	word ptr [bp-2], 0	;@5AE05
	je	@@34	;@5AE09
	mov	bx, word ptr [bp-2]	;@5AE0B
	mov	ax, word ptr es:[bx+0Ch]	;@5AE0E
	mov	dx, word ptr es:[bx+0Ah]	;@5AE12
	mov	word ptr [bp-0Ah], ax	;@5AE16
	mov	word ptr [bp-0Ch], dx	;@5AE19
@@34:	mov	es, word ptr ds:[83A2h]	;@5AE1C
	mov	bx, word ptr es:[si]	;@5AE20
	sub	bx, 8	;@5AE23
	cmp	bx, 28h	;@5AE26
	jbe	@@35	;@5AE29
	jmp	@@36	;@5AE2B
@@35:	shl	bx, 1	;@5AE2E
	jmp	word ptr cs:[bx+1129h]	;@5AE30
	db	8Bh, 46h, 0F6h, 8Bh, 56h, 0F4h, 1, 56h, 0FAh, 11h, 46h, 0FCh, 70h	;@5AE35
	db	3, 0E9h, 9Bh, 4, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 2, 8Ah, 87h
	db	0EAh, 9, 0B4h, 0, 0A9h, 20h, 0, 74h, 3, 0E9h, 85h, 4, 0E8h, 38h
	db	5, 0C7h, 46h, 0FCh, 0, 0, 0C7h, 46h, 0FAh, 1, 0, 0E9h, 75h, 4
	db	8Eh, 6, 0A2h, 83h, 26h, 83h, 7Dh, 2, 0Eh, 75h, 14h, 8Bh, 46h, 0FAh
	db	33h, 0D2h, 3, 56h, 0F4h, 13h, 46h, 0F6h, 89h, 46h, 0FCh, 89h, 56h
	db	0FAh, 0E9h, 56h, 4, 8Bh, 46h, 0F4h, 33h, 0D2h, 3, 56h, 0FAh, 13h
	db	46h, 0FCh, 89h, 46h, 0FCh, 89h, 56h, 0FAh, 0E9h, 42h, 4, 8Bh, 46h
	db	0F6h, 8Bh, 56h, 0F4h, 29h, 56h, 0FAh, 19h, 46h, 0FCh, 70h, 3, 0E9h
	db	31h, 4, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 2, 8Ah, 87h, 0EAh, 9
	db	0B4h, 0, 0A9h, 20h, 0, 74h, 3, 0E9h, 1Bh, 4, 0E8h, 0CEh, 4, 0C7h
	db	46h, 0FCh, 0, 0, 0C7h, 46h, 0FAh, 1, 0, 0E9h, 0Bh, 4, 8Eh, 6, 0A2h
	db	83h, 26h, 8Bh, 5Ch, 2, 8Ah, 87h, 0EAh, 9, 0B4h, 0, 0A9h, 20h, 0
	db	75h, 2Ch, 0FFh, 76h, 0FCh, 0FFh, 76h, 0FAh, 0FFh, 76h, 0F6h, 0FFh
	db	76h, 0F4h, 9Ah, 20h, 0, 38h, 4, 89h, 56h, 0FCh, 89h, 46h, 0FAh
	db	70h, 3, 0E9h, 0DCh, 3, 0E8h, 8Fh, 4, 0C7h, 46h, 0FCh, 0, 0, 0C7h
	db	46h, 0FAh, 1, 0, 0E9h, 0CCh, 3, 8Bh, 4Eh, 0F6h, 8Bh, 5Eh, 0F4h
	db	8Bh, 56h, 0FCh, 8Bh, 46h, 0FAh, 9Ah, 0A9h, 3, 0, 0, 89h, 56h, 0FCh
	db	89h, 46h, 0FAh, 0E9h, 0B2h, 3, 8Bh, 46h, 0F4h, 0Bh, 46h, 0F6h
	db	75h, 0Eh, 0B8h, 7Dh, 1, 50h, 9Ah, 6Fh, 1, 20h, 0, 44h, 44h, 0E9h
	db	9Ch, 3, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 2, 0F6h, 87h, 0EAh, 9
	db	20h, 74h, 1Ah, 0FFh, 76h, 0F6h, 0FFh, 76h, 0F4h, 0FFh, 76h, 0FCh
	db	0FFh, 76h, 0FAh, 9Ah, 0CDh, 2, 0, 0, 89h, 56h, 0FCh, 89h, 46h
	db	0FAh, 0E9h, 73h, 3, 0FFh, 76h, 0F6h, 0FFh, 76h, 0F4h, 0FFh, 76h
	db	0FCh, 0FFh, 76h, 0FAh, 9Ah, 0C9h, 2, 0, 0, 89h, 56h, 0FCh, 89h
	db	46h, 0FAh, 0E9h, 59h, 3, 8Bh, 46h, 0F4h, 0Bh, 46h, 0F6h, 75h, 0Eh
	db	0B8h, 7Dh, 1, 50h, 9Ah, 6Fh, 1, 20h, 0, 44h, 44h, 0E9h, 43h, 3
	db	8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 2, 0F6h, 87h, 0EAh, 9, 20h, 74h
	db	1Ah, 0FFh, 76h, 0F6h, 0FFh, 76h, 0F4h, 0FFh, 76h, 0FCh, 0FFh, 76h
	db	0FAh, 9Ah, 0D7h, 2, 0, 0, 89h, 56h, 0FCh, 89h, 46h, 0FAh, 0E9h
	db	1Ah, 3, 0FFh, 76h, 0F6h, 0FFh, 76h, 0F4h, 0FFh, 76h, 0FCh, 0FFh
	db	76h, 0FAh, 9Ah, 0D2h, 2, 0, 0, 89h, 56h, 0FCh, 89h, 46h, 0FAh
	db	0E9h, 0, 3, 8Ah, 4Eh, 0F4h, 8Bh, 56h, 0FCh, 8Bh, 46h, 0FAh, 9Ah
	db	6Ch, 3, 0, 0, 89h, 56h, 0FCh, 89h, 46h, 0FAh, 0E9h, 0E9h, 2, 8Eh
	db	6, 0A2h, 83h, 26h, 8Bh, 5Ch, 2, 0F6h, 87h, 0EAh, 9, 20h, 74h, 17h
	db	8Bh, 56h, 0FCh, 8Bh, 46h, 0FAh, 8Ah, 4Eh, 0F4h, 9Ah, 0E3h, 3, 0
	db	0, 89h, 56h, 0FCh, 89h, 46h, 0FAh, 0E9h, 0C3h, 2, 8Ah, 4Eh, 0F4h
	db	8Bh, 56h, 0FCh, 8Bh, 46h, 0FAh, 9Ah, 8Bh, 3, 0, 0, 89h, 56h, 0FCh
	db	89h, 46h, 0FAh, 0E9h, 0ACh, 2, 8Bh, 46h, 0F6h, 8Bh, 56h, 0F4h
	db	21h, 56h, 0FAh, 21h, 46h, 0FCh, 0E9h, 9Dh, 2, 8Bh, 46h, 0F6h, 8Bh
	db	56h, 0F4h, 9, 56h, 0FAh, 9, 46h, 0FCh, 0E9h, 8Eh, 2, 8Bh, 46h
	db	0F6h, 8Bh, 56h, 0F4h, 31h, 56h, 0FAh, 31h, 46h, 0FCh, 0E9h, 7Fh
	db	2, 8Bh, 46h, 0FAh, 0F7h, 0D8h, 1Bh, 0C0h, 40h, 99h, 89h, 56h, 0FCh
	db	89h, 46h, 0FAh, 0E9h, 6Dh, 2, 8Bh, 46h, 0FCh, 8Bh, 56h, 0FAh, 0F7h
	db	0D8h, 0F7h, 0DAh, 1Dh, 0, 0, 89h, 46h, 0FCh, 89h, 56h, 0FAh, 0E9h
	db	57h, 2, 8Bh, 46h, 0FCh, 8Bh, 56h, 0FAh, 0F7h, 0D2h, 0F7h, 0D0h
	db	89h, 46h, 0FCh, 89h, 56h, 0FAh, 0E9h, 44h, 2, 8Bh, 46h, 0FCh, 8Bh
	db	56h, 0FAh, 3Bh, 46h, 0F6h, 75h, 0Ah, 3Bh, 56h, 0F4h, 75h, 5, 0B8h
	db	1, 0, 0EBh, 2, 33h, 0C0h, 99h, 89h, 56h, 0FCh, 89h, 46h, 0FAh
	db	0E9h, 23h, 2, 8Bh, 46h, 0FCh, 8Bh, 56h, 0FAh, 3Bh, 46h, 0F6h, 75h
	db	5, 3Bh, 56h, 0F4h, 74h, 5, 0B8h, 1, 0, 0EBh, 2, 33h, 0C0h, 99h
	db	89h, 56h, 0FCh, 89h, 46h, 0FAh, 0E9h, 2, 2, 8Eh, 6, 0A2h, 83h
	db	26h, 8Bh, 5Dh, 2, 0F6h, 87h, 0EAh, 9, ' t#', 8Bh, 46h, 0FCh, 8Bh
	db	56h, 0FAh, 3Bh, 46h, 0F6h, 77h, 0Ch, 72h, 5, 3Bh, 56h, 0F4h, 73h
	db	5, 0B8h, 1, 0, 0EBh, 2, 33h, 0C0h, 99h, 89h, 56h, 0FCh, 89h, 46h
	db	0FAh, 0E9h, 0D0h, 1, 8Bh, 46h, 0FCh, 8Bh, 56h, 0FAh, 3Bh, 46h
	db	0F6h, 7Fh, 0Ch, 7Ch, 5, 3Bh, 56h, 0F4h, 73h, 5, 0B8h, 1, 0, 0EBh
	db	2, 33h, 0C0h, 99h, 89h, 56h, 0FCh, 89h, 46h, 0FAh, 0E9h, 0ADh
	db	1, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Dh, 2, 0F6h, 87h, 0EAh, 9, ' t#'
	db	8Bh, 46h, 0FCh, 8Bh, 56h, 0FAh, 3Bh, 46h, 0F6h, 72h, 0Ch, 77h
	db	5, 3Bh, 56h, 0F4h, 76h, 5, 0B8h, 1, 0, 0EBh, 2, 33h, 0C0h, 99h
	db	89h, 56h, 0FCh, 89h, 46h, 0FAh, 0E9h, 7Bh, 1, 8Bh, 46h, 0FCh, 8Bh
	db	56h, 0FAh, 3Bh, 46h, 0F6h, 7Ch, 0Ch, 7Fh, 5, 3Bh, 56h, 0F4h, 76h
	db	5, 0B8h, 1, 0, 0EBh, 2, 33h, 0C0h, 99h, 89h, 56h, 0FCh, 89h, 46h
	db	0FAh, 0E9h, 58h, 1, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Dh, 2, 0F6h
	db	87h, 0EAh, 9, ' t#', 8Bh, 46h, 0FCh, 8Bh, 56h, 0FAh, 3Bh, 46h
	db	0F6h, 77h, 0Ch, 75h, 5, 3Bh, 56h, 0F4h, 77h, 5, 0B8h, 1, 0, 0EBh
	db	2, 33h, 0C0h, 99h, 89h, 56h, 0FCh, 89h, 46h, 0FAh, 0E9h, 26h, 1
	db	8Bh, 46h, 0FCh, 8Bh, 56h, 0FAh, 3Bh, 46h, 0F6h, 7Fh, 0Ch, 75h
	db	5, 3Bh, 56h, 0F4h, 77h, 5, 0B8h, 1, 0, 0EBh, 2, 33h, 0C0h, 99h
	db	89h, 56h, 0FCh, 89h, 46h, 0FAh, 0E9h, 3, 1, 8Eh, 6, 0A2h, 83h
	db	26h, 8Bh, 5Dh, 2, 0F6h, 87h, 0EAh, 9, ' t#', 8Bh, 46h, 0FCh, 8Bh
	db	56h, 0FAh, 3Bh, 46h, 0F6h, 72h, 0Ch, 75h, 5, 3Bh, 56h, 0F4h, 72h
	db	5, 0B8h, 1, 0, 0EBh, 2, 33h, 0C0h, 99h, 89h, 56h, 0FCh, 89h, 46h
	db	0FAh, 0E9h, 0D1h, 0, 8Bh, 46h, 0FCh, 8Bh, 56h, 0FAh, 3Bh, 46h
	db	0F6h, 7Ch, 0Ch, 75h, 5, 3Bh, 56h, 0F4h, 72h, 5, 0B8h, 1, 0, 0EBh
	db	2, 33h, 0C0h, 99h, 89h, 56h, 0FCh, 89h, 46h, 0FAh, 0E9h, 0AEh
	db	0, 83h, 7Eh, 0FAh, 0, 74h, 0Bh, 83h, 7Eh, 0F4h, 0, 74h, 5, 0B8h
	db	1, 0, 0EBh, 2, 33h, 0C0h, 99h, 89h, 56h, 0FCh, 89h, 46h, 0FAh
	db	0E9h, 91h, 0, 83h, 7Eh, 0FAh, 0, 75h, 6, 83h, 7Eh, 0F4h, 0, 74h
	db	5, 0B8h, 1, 0, 0EBh, 2, 33h, 0C0h, 99h, 89h, 56h, 0FCh, 89h, 46h
	db	0FAh, 0EBh, 75h, 8Eh, 6, 0A2h, 83h, 26h, 83h, 7Ch, 2, 0Dh, 75h
	db	0Fh, 8Bh, 46h, 0FAh, 2Bh, 46h, 0F4h, 99h, 89h, 56h, 0FCh, 89h
	db	46h, 0FAh, 0EBh, 5Bh, 8Eh, 6, 0A2h, 83h, 26h, 83h, 7Ch, 2, 10h
	db	75h, 30h, 8Bh, 46h, 0FCh, 0B1h, 0Ch, 0D3h, 0E0h, 3, 46h, 0FAh
	db	0C7h, 46h, 0FCh, 0, 0, 89h, 46h, 0FAh, 8Bh, 46h, 0F6h, 0D3h, 0E0h
	db	3, 46h, 0F4h, 0C7h, 46h, 0F6h, 0, 0, 89h, 46h, 0F4h, 8Bh, 46h
	db	0F6h, 8Bh, 56h, 0F4h, 29h, 56h, 0FAh, 19h, 46h, 0FCh, 0EBh, 20h
	db	8Bh, 46h, 0FAh, 25h, 0FFh, 0FFh, 33h, 0D2h, 8Bh, 5Eh, 0F4h, 81h
	db	0E3h, 0FFh, 0FFh, 2Bh, 0C3h, 83h, 0DAh, 0, 89h, 56h, 0FCh, 89h
	db	46h, 0FAh, 0EBh, 4
@@36:	mov	ax, si	;@5B2DD
	jmp	short @@38	;@5B2DF
	db	8Eh, 6, 0A2h, 83h, 26h, 8Bh, 44h, 2, 26h, 89h, 45h, 2, 26h, 8Bh	;@5B2E1
	db	44h, 8, 26h, 89h, 45h, 8, 0FFh, 76h, 0FCh, 0FFh, 76h, 0FAh, 26h
	db	0FFh, 75h, 2, 0FFh, 1Eh, 0Ch, 83h, 8Eh, 6, 0A2h, 83h, 26h, 89h
	db	55h, 0Ch, 26h, 89h, 45h, 0Ah
@@37:	mov	ax, di	;@5B30F
@@38:	pop	di	;@5B311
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
	db	10h, 7Ch, 0Ch, 84h, 0Eh, 9Ah, 0Eh, 72h, 0Eh, 7, 0Bh, 16h, 0Bh
	db	25h, 0Bh, 34h, 0Bh, 43h, 0Bh, 52h, 0Bh, 0DFh, 0Ah, 0DFh, 0Ah, 0DFh
	db	0Ah, 0DFh, 0Ah, 0C5h, 0Bh, 0C5h, 0Bh, 0C5h, 0Bh, 0C5h, 0Bh, 0C5h
	db	0Bh, 0C5h, 0Bh, 0C5h, 0Bh, 0C5h, 0Bh, 0C5h, 0Bh, 0C5h, 0Bh, 0C5h
	db	0Bh, 0BEh, 0Bh
REPORT_CONSTANT_TOO_LARGE:	mov	ax, 4Bh	;@5B397
	push	ax	;@5B39A
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5B39B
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
	call	L5A4D2	;@5B4B0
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
	call	L5A4D2	;@5B4F3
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
	call	L5A4D2	;@5B686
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
	call	L5A4D2	;@5B6C7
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
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@5B80C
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
	push	bp	;@5B83B
	mov	bp, sp	;@5B83C
	push	si	;@5B83E
	mov	ax, word ptr [bp+6]	;@5B83F
	or	ax, word ptr [bp+8]	;@5B842
	jne	@@11	;@5B845
	mov	ax, 0FFFFh	;@5B847
	jmp	short @@15	;@5B84A
@@11:	xor	si, si	;@5B84C
	jmp	short @@13	;@5B84E
@@12:	mov	ax, word ptr [bp+8]	;@5B850
	mov	dx, word ptr [bp+6]	;@5B853
	shr	ax, 1	;@5B856
	rcr	dx, 1	;@5B858
	mov	word ptr [bp+8], ax	;@5B85A
	mov	word ptr [bp+6], dx	;@5B85D
	inc	si	;@5B860
@@13:	mov	ax, word ptr [bp+6]	;@5B861
	and	ax, 1	;@5B864
	or	ax, 0	;@5B867
	je	@@12	;@5B86A
	mov	ax, word ptr [bp+8]	;@5B86C
	mov	dx, word ptr [bp+6]	;@5B86F
	shr	ax, 1	;@5B872
	rcr	dx, 1	;@5B874
	mov	word ptr [bp+8], ax	;@5B876
	mov	word ptr [bp+6], dx	;@5B879
	mov	ax, word ptr [bp+6]	;@5B87C
	or	ax, word ptr [bp+8]	;@5B87F
	je	@@14	;@5B882
	mov	ax, 0FFFFh	;@5B884
	jmp	short @@15	;@5B887
@@14:	mov	ax, si	;@5B889
@@15:	pop	si	;@5B88B
	pop	bp	;@5B88C
	retf	4	;@5B88D
	push	bp	;@5B890
	mov	bp, sp	;@5B891
	dec	sp	;@5B893
	dec	sp	;@5B894
	push	si	;@5B895
	mov	si, word ptr [bp+6]	;@5B896
	cmp	word ptr ds:[8502h], 0	;@5B899
	je	@@16	;@5B89E
	jmp	short @@17	;@5B8A0
@@16:	push	si	;@5B8A2
	call	FAR_POINTER_NARROW_MASK	;@5B8A3
	mov	word ptr [bp-2], ax	;@5B8A6
	or	ax, ax	;@5B8A9
	je	@@17	;@5B8AB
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
	db	9Ah, 2Ah, 0, 40h, 4	; lcall 0x440, 0x2a	;@5B8C8
	push	ax	;@5B8CD
	call	RETYPE_POINTER_TREE	;@5B8CE
	push	si	;@5B8D1
	push	cs	;@5B8D2
	call	L5A4D2	;@5B8D3
	mov	si, ax	;@5B8D6
@@17:	mov	ax, si	;@5B8D8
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
	db	8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 0Ah, 26h, 83h, 7Fh, 2, 0Dh, 75h	;@5B941
	db	39h, 0FFh, 36h, 0A2h, 83h, 56h, 0FFh, 36h, 0A2h, 83h, 26h, 0FFh
	db	74h, 0Ah, 0B9h, 14h, 0, 9Ah, 2, 4, 0, 0, 8Eh, 6, 0A2h, 83h, 26h
	db	89h, 7Ch, 8, 0EBh, 1Ah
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
	db	17h, 99h, 17h, 99h, 17h, 99h, 17h, 7Fh, 17h, 51h, 17h, 99h, 17h
	db	99h, 17h, 99h, 17h, 99h, 17h, 99h, 17h, 99h, 17h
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
	jmp	@@6	;@5B9CE
@@2:	mov	es, word ptr ds:[83A2h]	;@5B9D1
	mov	bx, word ptr es:[si]	;@5B9D5
	dec	bx	;@5B9D8
	cmp	bx, 35h	;@5B9D9
	jbe	@@3	;@5B9DC
	jmp	@@4	;@5B9DE
@@3:	shl	bx, 1	;@5B9E1
	jmp	word ptr cs:[bx+18DEh]	;@5B9E3
	db	33h, 0C0h, 0E9h, 0DAh, 0, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 0Ah	;@5B9E8
	db	26h, 83h, 7Fh, 2, 0Dh, 75h, 14h, 26h, 8Bh, 5Ch, 0Ah, 26h, 8Bh
	db	5Fh, 8, 8Eh, 6, 0B6h, 65h, 26h, 8Ah, 47h, 8, 98h, 0E9h, 0B7h, 0
	db	33h, 0C0h, 0E9h, 0B2h, 0, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 0Ah
	db	26h, 83h, 3Fh, 1, 'u+&', 0FFh, 74h, 0Ah, 9Ah, 2Fh, 0, 0, 4, 0Bh
	db	0C0h, 75h, 1Ah, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 0Ah, 26h, 83h
	db	7Fh, 2, 12h, 75h, 6, 0B8h, 2, 0, 0E9h, 82h, 0, 0B8h, 4, 0, 0EBh
	db	7Dh, 33h, 0C0h, 0EBh, 79h, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 0Ah
	db	26h, 83h, '?6t', 0Ah, 26h, 8Bh, 5Ch, 0Ah, 26h, 83h, '?1u', 4, 33h
	db	0C0h, 0EBh, 5Dh, 80h, 3Eh, 9Ah, 17h, 0, 74h, 5, 0B8h, 4, 0, 0EBh
	db	51h, 0B8h, 3, 0, 0EBh, 4Ch, 0EBh, 3Fh, 8Eh, 6, 0A2h, 83h, 26h
	db	0FFh, 74h, 0Ah, 0E8h, 2Ch, 0FFh, 8Bh, 0F8h, 0Bh, 0FFh, 75h, 4
	db	33h, 0C0h, 0EBh, 35h, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 74h, 0Ch, 0E8h
	db	17h, 0FFh, 3Bh, 0C7h, 74h, 4, 33h, 0C0h, 0EBh, 22h, 8Bh, 0C7h
	db	0EBh, 1Eh
@@4:	mov	es, word ptr ds:[83A2h]	;@5BAA9
	push	word ptr es:[si+0Ah]	;@5BAAD
	call	FAR_POINTER_NARROW_MASK	;@5BAB1
	mov	di, ax	;@5BAB4
	or	di, di	;@5BAB6
	je	@@5	;@5BAB8
	jmp	short @@6	;@5BABA
@@5:	mov	es, word ptr ds:[83A2h]	;@5BABC
	push	word ptr es:[si+0Ch]	;@5BAC0
	call	FAR_POINTER_NARROW_MASK	;@5BAC4
@@6:	pop	di	;@5BAC7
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
L5BBA0:	push	bp	;@5BBA0
	mov	bp, sp	;@5BBA1
	push	si	;@5BBA3
	push	di	;@5BBA4
	mov	di, word ptr [bp+6]	;@5BBA5
	push	ds	;@5BBA8
	mov	ax, 7A46h	;@5BBA9
	push	ax	;@5BBAC
	mov	ax, 8	;@5BBAD
	push	ax	;@5BBB0
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@5BBB1
	mov	si, ax	;@5BBB6
	push	word ptr ds:[7A46h]	;@5BBB8
	push	si	;@5BBBC
	xor	ax, ax	;@5BBBD
	push	ax	;@5BBBF
	mov	ax, 8	;@5BBC0
	push	ax	;@5BBC3
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@5BBC4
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
L5BBE3:	push	bp	;@5BBE3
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
	push	bp	;@5BC7D
	mov	bp, sp	;@5BC7E
	push	si	;@5BC80
	push	di	;@5BC81
	mov	di, word ptr [bp+0Ah]	;@5BC82
	mov	cx, word ptr [bp+8]	;@5BC85
	mov	dl, byte ptr [bp+6]	;@5BC88
	mov	ax, cx	;@5BC8B
	cmp	ax, word ptr ds:[8810h]	;@5BC8D
	je	@@17	;@5BC91
	mov	bx, cx	;@5BC93
	mov	es, word ptr ds:[7A46h]	;@5BC95
	mov	si, word ptr es:[bx+6]	;@5BC99
	jmp	short @@16	;@5BC9D
@@13:	mov	es, word ptr ds:[65DEh]	;@5BC9F
	cmp	word ptr es:[si+2], di	;@5BCA3
	jne	@@15	;@5BCA7
	mov	al, byte ptr es:[si+4]	;@5BCA9
	cmp	al, dl	;@5BCAD
	jne	@@15	;@5BCAF
	cmp	byte ptr es:[si+5], 2	;@5BCB1
	jne	@@14	;@5BCB6
	mov	ax, word ptr es:[si+8]	;@5BCB8
	jmp	short @@22	;@5BCBC
@@14:	mov	ax, si	;@5BCBE
	jmp	short @@22	;@5BCC0
@@15:	mov	es, word ptr ds:[65DEh]	;@5BCC2
	mov	si, word ptr es:[si]	;@5BCC6
@@16:	or	si, si	;@5BCC9
	jne	@@13	;@5BCCB
	jmp	short @@21	;@5BCCD
@@17:	mov	es, word ptr ds:[7A4Eh]	;@5BCCF
	mov	si, word ptr es:[di]	;@5BCD3
	jmp	short @@19	;@5BCD6
@@18:	mov	es, word ptr ds:[65DEh]	;@5BCD8
	mov	si, word ptr es:[si]	;@5BCDC
@@19:	or	si, si	;@5BCDF
	je	@@20	;@5BCE1
	mov	es, word ptr ds:[65DEh]	;@5BCE3
	mov	al, byte ptr es:[si+4]	;@5BCE7
	cmp	al, dl	;@5BCEB
	jne	@@18	;@5BCED
@@20:	or	si, si	;@5BCEF
	je	@@21	;@5BCF1
	mov	es, word ptr ds:[65DEh]	;@5BCF3
	test	word ptr es:[si+6], 200h	;@5BCF7
	je	@@21	;@5BCFD
	mov	ax, si	;@5BCFF
	jmp	short @@22	;@5BD01
@@21:	xor	ax, ax	;@5BD03
@@22:	pop	di	;@5BD05
	pop	si	;@5BD06
	pop	bp	;@5BD07
	retf	6	;@5BD08
L5BD0B:	push	bp	;@5BD0B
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
	db	0E9h, 0A0h, 2	; jmp @@31	;@5BD23
@@1:	mov	ax, word ptr [bp+10h]	;@5BD26
	cmp	ax, word ptr ds:[8810h]	;@5BD29
	je	@@2	;@5BD2D
	db	0E9h, 72h, 1	; jmp @@20	;@5BD2F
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
	db	0E9h, 5Ah, 2	; jmp @@31	;@5BD69
@@7:	mov	es, word ptr ds:[65DEh]	;@5BD6C
	test	word ptr es:[si+6], 20h	;@5BD70
	je	@@8	;@5BD76
	test	word ptr [bp+6], 20h	;@5BD78
	je	@@8	;@5BD7D
	push	di	;@5BD7F
	db	0E8h, 69h, 5	; call REPORT_MULTIPLE_DECLARATION	;@5BD80
	db	0E9h, 0B3h, 3	; jmp @@40	;@5BD83
@@8:	mov	ax, word ptr [bp+0Ch]	;@5BD86
	cmp	ax, 1	;@5BD89
	je	@@13	;@5BD8C
	cmp	ax, 2	;@5BD8E
	je	@@9	;@5BD91
	cmp	ax, 3	;@5BD93
	je	@@13	;@5BD96
	db	0E9h, 0AFh, 0	; jmp @@16	;@5BD98
@@9:	mov	es, word ptr ds:[65DEh]	;@5BD9B
	cmp	byte ptr es:[si+5], 0Ah	;@5BD9F
	jne	@@11	;@5BDA4
	cmp	word ptr es:[si+8], 0	;@5BDA6
	je	@@10	;@5BDAB
	db	0E9h, 9Eh, 0	; jmp @@17	;@5BDAD
@@10:	mov	ax, word ptr [bp+0Ah]	;@5BDB0
	mov	word ptr es:[si+8], ax	;@5BDB3
	db	0E9h, 7Fh, 3	; jmp @@40	;@5BDB7
@@11:	mov	es, word ptr ds:[65DEh]	;@5BDBA
	cmp	byte ptr es:[si+5], 2	;@5BDBE
	je	@@12	;@5BDC3
	cmp	byte ptr es:[si+5], 3	;@5BDC5
	je	@@12	;@5BDCA
	cmp	byte ptr es:[si+5], 1	;@5BDCC
	je	@@12	;@5BDD1
	db	0EBh, 75h	; jmp short @@16	;@5BDD3
@@12:	cmp	word ptr [bp-4], 0	;@5BDD5
	db	74h, 73h	; je @@17	;@5BDD9
	mov	es, word ptr ds:[65DEh]	;@5BDDB
	cmp	byte ptr es:[si+5], 2	;@5BDDF
	db	75h, 68h	; jne @@17	;@5BDE4
	cmp	word ptr es:[si+0Ch], -1	;@5BDE6
	db	74h, 61h	; je @@17	;@5BDEB
	push	di	;@5BDED
	db	0E8h, 0FBh, 4	; call REPORT_MULTIPLE_DECLARATION	;@5BDEE
	db	0EBh, 5Bh	; jmp short @@17	;@5BDF1
@@13:	mov	es, word ptr ds:[65DEh]	;@5BDF3
	cmp	byte ptr es:[si+5], 2	;@5BDF7
	je	@@14	;@5BDFC
	cmp	byte ptr es:[si+5], 1	;@5BDFE
	je	@@14	;@5BE03
	cmp	byte ptr es:[si+5], 3	;@5BE05
	je	@@14	;@5BE0A
	push	di	;@5BE0C
	db	0E8h, 0DCh, 4	; call REPORT_MULTIPLE_DECLARATION	;@5BE0D
	db	0EBh, 24h	; jmp short @@15	;@5BE10
@@14:	mov	es, word ptr ds:[65DEh]	;@5BE12
	cmp	byte ptr es:[si+5], 3	;@5BE16
	db	74h, 19h	; je @@15	;@5BE1B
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
	db	0E8h, 9Eh, 4	; call REPORT_MULTIPLE_DECLARATION	;@5BE4B
@@17:	mov	es, word ptr ds:[65DEh]	;@5BE4E
	mov	ax, 200h	;@5BE52
	or	ax, word ptr [bp+6]	;@5BE55
	or	word ptr es:[si+6], ax	;@5BE58
	push	word ptr es:[si+8]	;@5BE5C
	push	word ptr [bp+0Ah]	;@5BE60
	mov	al, 0	;@5BE63
	push	ax	;@5BE65
	db	9Ah, 66h, 0, 40h, 4	; lcall 0x440, 0x66	;@5BE66
	or	ax, ax	;@5BE6B
	jne	@@18	;@5BE6D
	mov	word ptr ds:[616Ah], 0	;@5BE6F
	push	di	;@5BE75
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@5BE76
	push	dx	;@5BE7B
	push	ax	;@5BE7C
	mov	ax, 41h	;@5BE7D
	push	ax	;@5BE80
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5BE81
	add	sp, 6	;@5BE86
	jmp	short @@19	;@5BE89
@@18:	push	word ptr [bp+0Ah]	;@5BE8B
	mov	es, word ptr ds:[65DEh]	;@5BE8E
	push	word ptr es:[si+8]	;@5BE92
	db	0E8h, 0A8h, 5	; call MERGE_DECLARED_TYPES	;@5BE96
	mov	es, word ptr ds:[65DEh]	;@5BE99
	mov	word ptr es:[si+8], ax	;@5BE9D
@@19:	db	0E9h, 95h, 2	; jmp @@40	;@5BEA1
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
	db	0E8h, 1, 4	; call REPORT_MULTIPLE_DECLARATION	;@5BEE8
@@26:	mov	es, word ptr ds:[65DEh]	;@5BEEB
	mov	si, word ptr es:[si+8]	;@5BEEF
	push	word ptr es:[si+8]	;@5BEF3
	push	word ptr [bp+0Ah]	;@5BEF7
	mov	al, 0	;@5BEFA
	push	ax	;@5BEFC
	db	9Ah, 66h, 0, 40h, 4	; lcall 0x440, 0x66	;@5BEFD
	or	ax, ax	;@5BF02
	jne	@@27	;@5BF04
	mov	word ptr ds:[616Ah], 0	;@5BF06
	push	di	;@5BF0C
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@5BF0D
	push	dx	;@5BF12
	push	ax	;@5BF13
	mov	ax, 41h	;@5BF14
	push	ax	;@5BF17
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5BF18
	add	sp, 6	;@5BF1D
	jmp	@@29	;@5BF20
@@27:	push	word ptr [bp+0Ah]	;@5BF23
	mov	es, word ptr ds:[65DEh]	;@5BF26
	push	word ptr es:[si+8]	;@5BF2A
	db	0E8h, 10h, 5	; call MERGE_DECLARED_TYPES	;@5BF2E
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
	db	0E8h, 4, 2	; call DECLARE_GLOBAL_VARIABLE	;@5BF50
	mov	si, ax	;@5BF53
	push	ds	;@5BF55
	mov	ax, 65DEh	;@5BF56
	push	ax	;@5BF59
	mov	ax, 10h	;@5BF5A
	push	ax	;@5BF5D
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@5BF5E
	mov	word ptr [bp-2], ax	;@5BF63
	push	word ptr ds:[65DEh]	;@5BF66
	push	word ptr [bp-2]	;@5BF6A
	xor	ax, ax	;@5BF6D
	push	ax	;@5BF6F
	mov	ax, 10h	;@5BF70
	push	ax	;@5BF73
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@5BF74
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
@@29:	db	0E9h, 7Eh, 1	; jmp @@40	;@5BFB8
@@30:	or	si, si	;@5BFBB
	je	@@31	;@5BFBD
	push	di	;@5BFBF
	db	0E8h, 29h, 3	; call REPORT_MULTIPLE_DECLARATION	;@5BFC0
	db	0E9h, 73h, 1	; jmp @@40	;@5BFC3
@@31:	mov	ax, word ptr [bp+10h]	;@5BFC6
	cmp	ax, word ptr ds:[8810h]	;@5BFC9
	je	@@32	;@5BFCD
	jmp	@@37	;@5BFCF
@@32:	push	ds	;@5BFD2
	mov	ax, 65DEh	;@5BFD3
	push	ax	;@5BFD6
	mov	ax, 10h	;@5BFD7
	push	ax	;@5BFDA
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@5BFDB
	mov	si, ax	;@5BFE0
	push	word ptr ds:[65DEh]	;@5BFE2
	push	si	;@5BFE6
	xor	ax, ax	;@5BFE7
	push	ax	;@5BFE9
	mov	ax, 10h	;@5BFEA
	push	ax	;@5BFED
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@5BFEE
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
	ja	@@36	;@5C070
	shl	bx, 1	;@5C072
	jmp	word ptr cs:[bx+5A3h]	;@5C074
	db	8Eh, 6, 0DEh, 65h, 26h, 81h, 4Ch, 6, 40h, 0, 0E9h, 0B3h, 0, 0EBh	;@5C079
	db	13h, 83h, 7Eh, 0FCh, 0, 74h, 1Ah, 8Eh, 6, 0DEh, 65h, 26h, 0C7h
	db	44h, 0Ch, 0FFh, 0FFh, 0E9h, 9Eh, 0, 8Eh, 6, 0DEh, 65h, 26h, 81h
	db	4Ch, 6, 0C0h, 0, 0E9h, 91h, 0
@@36:	db	0E9h, 8Eh, 0	; jmp @@40	;@5C0A8
@@37:	push	ds	;@5C0AB
	mov	ax, 65DEh	;@5C0AC
	push	ax	;@5C0AF
	mov	ax, 10h	;@5C0B0
	push	ax	;@5C0B3
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@5C0B4
	mov	si, ax	;@5C0B9
	push	word ptr ds:[65DEh]	;@5C0BB
	push	si	;@5C0BF
	xor	ax, ax	;@5C0C0
	push	ax	;@5C0C2
	mov	ax, 10h	;@5C0C3
	push	ax	;@5C0C6
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@5C0C7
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
	je	@@39	;@5C117
	cmp	ax, 8	;@5C119
	je	@@38	;@5C11C
	cmp	ax, 9	;@5C11E
	je	@@38	;@5C121
	db	0EBh, 14h	; jmp short @@40	;@5C123
@@38:	mov	es, word ptr ds:[65DEh]	;@5C125
	or	word ptr es:[si+6], 80h	;@5C129
@@39:	mov	es, word ptr ds:[65DEh]	;@5C12F
	db	26h, 81h, 4Ch, 6, 40h, 0	; or word ptr es:[si+6], 40h	;@5C133
@@40:	db	8Bh, 0C6h	; mov ax, si	;@5C139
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
	db	9Ah, 66h, 0, 40h, 4	; lcall 0x440, 0x66	;@5C20F
	or	ax, ax	;@5C214
	jne	@@10	;@5C216
	mov	word ptr ds:[616Ah], 0	;@5C218
	push	di	;@5C21E
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@5C21F
	push	dx	;@5C224
	push	ax	;@5C225
	mov	ax, 41h	;@5C226
	push	ax	;@5C229
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5C22A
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
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@5C25A
	mov	si, ax	;@5C25F
	push	word ptr ds:[65DEh]	;@5C261
	push	si	;@5C265
	xor	ax, ax	;@5C266
	push	ax	;@5C268
	mov	ax, 10h	;@5C269
	push	ax	;@5C26C
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@5C26D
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
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@5C2F9
	push	dx	;@5C2FE
	push	ax	;@5C2FF
	mov	ax, 0ADh	;@5C300
	push	ax	;@5C303
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5C304
	add	sp, 6	;@5C309
	pop	bp	;@5C30C
	dec	bp	;@5C30D
	ret	2	;@5C30E
	push	bp	;@5C311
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
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@5C372
	push	dx	;@5C377
	push	ax	;@5C378
	mov	ax, 17Fh	;@5C379
	push	ax	;@5C37C
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5C37D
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
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@5C3C5
	push	dx	;@5C3CA
	push	ax	;@5C3CB
	mov	ax, 163h	;@5C3CC
	push	ax	;@5C3CF
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5C3D0
	add	sp, 6	;@5C3D5
	jmp	short @@10	;@5C3D8
@@8:	mov	es, word ptr ds:[65DEh]	;@5C3DA
	cmp	byte ptr es:[si+4], 1	;@5C3DE
	je	@@10	;@5C3E3
	mov	word ptr ds:[616Ah], 0	;@5C3E5
	push	word ptr es:[si+2]	;@5C3EB
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@5C3EF
	push	dx	;@5C3F4
	push	ax	;@5C3F5
	mov	ax, 173h	;@5C3F6
	push	ax	;@5C3F9
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5C3FA
	add	sp, 6	;@5C3FF
	jmp	short @@10	;@5C402
@@9:	mov	es, word ptr ds:[65DEh]	;@5C404
	test	word ptr es:[si+6], 0C0h	;@5C408
	jne	@@10	;@5C40E
	mov	word ptr ds:[616Ah], 0	;@5C410
	push	word ptr es:[si+2]	;@5C416
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@5C41A
	push	dx	;@5C41F
	push	ax	;@5C420
	mov	ax, 17Ch	;@5C421
	push	ax	;@5C424
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5C425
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
	push	bp	;@5C495
	mov	bp, sp	;@5C496
	dec	sp	;@5C498
	dec	sp	;@5C499
	push	si	;@5C49A
	push	di	;@5C49B
	cmp	word ptr [bp+6], 0	;@5C49C
	je	@@10	;@5C4A0
	mov	bx, word ptr [bp+6]	;@5C4A2
	mov	es, word ptr ds:[65B6h]	;@5C4A5
	mov	si, word ptr es:[bx+5]	;@5C4A9
	jmp	short @@8	;@5C4AD
@@7:	mov	es, word ptr ds:[7AC0h]	;@5C4AF
	mov	ax, word ptr es:[si+2]	;@5C4B3
	cmp	ax, word ptr [bp+0Ah]	;@5C4B7
	je	@@9	;@5C4BA
	mov	es, word ptr ds:[7AC0h]	;@5C4BC
	mov	si, word ptr es:[si]	;@5C4C0
@@8:	or	si, si	;@5C4C3
	jne	@@7	;@5C4C5
@@9:	mov	ax, si	;@5C4C7
	jmp	short @@15	;@5C4C9
@@10:	mov	word ptr [bp-2], 0	;@5C4CB
	mov	di, word ptr [bp+8]	;@5C4D0
	jmp	short @@13	;@5C4D3
@@11:	push	di	;@5C4D5
	push	word ptr [bp+0Ah]	;@5C4D6
	push	ss	;@5C4D9
	lea	ax, [bp-2]	;@5C4DA
	push	ax	;@5C4DD
	call	FIND_MEMBER_IN_SCOPE	;@5C4DE
	or	ax, ax	;@5C4E1
	jne	@@12	;@5C4E3
	jmp	short @@14	;@5C4E5
@@12:	mov	es, word ptr ds:[7A46h]	;@5C4E7
	mov	di, word ptr es:[di+4]	;@5C4EB
@@13:	or	di, di	;@5C4EF
	jne	@@11	;@5C4F1
	push	word ptr ds:[8810h]	;@5C4F3
	push	word ptr [bp+0Ah]	;@5C4F7
	push	ss	;@5C4FA
	lea	ax, [bp-2]	;@5C4FB
	push	ax	;@5C4FE
	call	FIND_MEMBER_IN_SCOPE	;@5C4FF
	or	ax, ax	;@5C502
	jne	@@14	;@5C504
	jmp	short @@14	;@5C506
@@14:	mov	ax, word ptr [bp-2]	;@5C508
@@15:	pop	di	;@5C50B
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
	db	9Ah, 66h, 0, 40h, 4	; lcall 0x440, 0x66	;@5C572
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
	push	bp	;@5C695
	mov	bp, sp	;@5C696
	push	si	;@5C698
	push	di	;@5C699
	mov	si, word ptr [bp+10h]	;@5C69A
	or	si, si	;@5C69D
	je	@@20	;@5C69F
@@18:	mov	es, word ptr ds:[7AC0h]	;@5C6A1
	mov	ax, word ptr es:[si+2]	;@5C6A5
	cmp	ax, word ptr [bp+12h]	;@5C6A9
	jne	@@19	;@5C6AC
	push	word ptr [bp+12h]	;@5C6AE
	call	REPORT_MULTIPLE_DECLARATION	;@5C6B1
	mov	ax, si	;@5C6B4
	jmp	short @@23	;@5C6B6
@@19:	mov	es, word ptr ds:[7AC0h]	;@5C6B8
	cmp	word ptr es:[si], 0	;@5C6BC
	je	@@20	;@5C6C0
	mov	es, word ptr ds:[7AC0h]	;@5C6C2
	mov	si, word ptr es:[si]	;@5C6C6
	jmp	@@18	;@5C6C9
@@20:	push	ds	;@5C6CB
	mov	ax, 7AC0h	;@5C6CC
	push	ax	;@5C6CF
	mov	ax, 0Bh	;@5C6D0
	push	ax	;@5C6D3
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@5C6D4
	mov	di, ax	;@5C6D9
	or	si, si	;@5C6DB
	je	@@21	;@5C6DD
	mov	es, word ptr ds:[7AC0h]	;@5C6DF
	mov	word ptr es:[si], di	;@5C6E3
	jmp	short @@22	;@5C6E6
@@21:	mov	word ptr [bp+10h], di	;@5C6E8
@@22:	mov	es, word ptr ds:[7AC0h]	;@5C6EB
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
@@23:	pop	di	;@5C721
	pop	si	;@5C722
	pop	bp	;@5C723
	retf	0Eh	;@5C724
	push	bp	;@5C727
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
	call	L5BBE3	;@5C739
	mov	si, ax	;@5C73C
	or	si, si	;@5C73E
	jne	@@24	;@5C740
	xor	ax, ax	;@5C742
	jmp	@@27	;@5C744
@@24:	mov	es, word ptr ds:[65DEh]	;@5C747
	mov	ax, word ptr es:[si+8]	;@5C74B
	mov	word ptr [bp-2], ax	;@5C74F
	mov	al, byte ptr es:[si+5]	;@5C752
	mov	ah, 0	;@5C756
	dec	ax	;@5C758
	mov	bx, ax	;@5C759
	cmp	bx, 9	;@5C75B
	jbe	@@25	;@5C75E
	jmp	@@26	;@5C760
@@25:	shl	bx, 1	;@5C763
	jmp	word ptr cs:[bx+0C70h]	;@5C765
	db	0B8h, 4, 0, 50h, 0FFh, 76h, 0FEh, 56h, 8Eh, 6, 0DEh, 65h, 26h	;@5C76A
	db	0FFh, 74h, 0Eh, 26h, 0FFh, 74h, 6, 0FFh, 1Eh, 0D8h, 82h, 8Bh, 0F8h
	db	0E9h, 7Fh, 0, 8Eh, 6, 0DEh, 65h, 26h, 83h, 7Ch, 8, 0, 75h, 0Bh
	db	0B8h, 3, 0, 50h, 9Ah, 0C6h, 0, 20h, 0, 44h, 44h, 0B8h, 1, 0, 50h
	db	0FFh, 76h, 0FEh, 56h, 33h, 0C0h, 50h, 8Eh, 6, 0DEh, 65h, 26h, 0FFh
	db	74h, 6, 0FFh, 1Eh, 0D8h, 82h, 8Bh, 0F8h, 0EBh, 4Eh, 0B8h, 5, 0
	db	50h, 0FFh, 76h, 0FEh, 56h, 33h, 0C0h, 50h, 8Eh, 6, 0DEh, 65h, 26h
	db	0FFh, 74h, 6, 0FFh, 1Eh, 0D8h, 82h, 8Bh, 0F8h, 0EBh, 33h, 0B8h
	db	5, 0, 50h, 0FFh, 1Eh, 24h, 83h, 50h, 8Eh, 6, 0DEh, 65h, 26h, 8Bh
	db	44h, 0Eh, 99h, 52h, 50h, 0FFh, 1Eh, 0D0h, 82h, 8Bh, 0F8h, 0EBh
	db	17h
@@26:	mov	ax, 10h	;@5C7EF
	push	ax	;@5C7F2
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5C7F3
	inc	sp	;@5C7F8
	inc	sp	;@5C7F9
	xor	ax, ax	;@5C7FA
	push	ax	;@5C7FC
	push	ax	;@5C7FD
	push	ax	;@5C7FE
	push	ax	;@5C7FF
	call	dword ptr ds:[82D4h]	;@5C800
	jmp	short @@27	;@5C804
	db	8Bh, 0C7h	;@5C806
@@27:	pop	di	;@5C808
	pop	si	;@5C809
	mov	sp, bp	;@5C80A
	pop	bp	;@5C80C
	retf	6	;@5C80D
	db	0FDh, 0Bh, 0FDh, 0Bh, 0FDh, 0Bh, 0FDh, 0Bh, 18h, 0Ch, 18h, 0Ch	;@5C810
	db	0CAh, 0Bh, 4Fh, 0Ch, 33h, 0Ch, 0E7h, 0Bh
	push	bp	;@5C824
	mov	bp, sp	;@5C825
	sub	sp, 4	;@5C827
	push	si	;@5C82A
	push	di	;@5C82B
	push	ds	;@5C82C
	push	word ptr [bp+8]	;@5C82D
	xor	ax, ax	;@5C830
	push	ax	;@5C832
	db	9Ah, 20h, 0, 40h, 3	; lcall 0x340, 0x20	;@5C833
	mov	word ptr [bp-2], ax	;@5C838
	push	word ptr [bp-2]	;@5C83B
	push	word ptr ds:[8810h]	;@5C83E
	mov	al, 0	;@5C842
	push	ax	;@5C844
	push	cs	;@5C845
	call	L5BBE3	;@5C846
	mov	si, ax	;@5C849
	or	si, si	;@5C84B
	je	@@28	;@5C84D
	mov	es, word ptr ds:[65DEh]	;@5C84F
	or	word ptr es:[si+6], 80h	;@5C853
	db	0EBh, 56h	; jmp short @@33	;@5C859
@@28:	mov	di, 80h	;@5C85B
	mov	al, byte ptr ds:[1711h]	;@5C85E
	cbw	;@5C861
	or	ax, ax	;@5C862
	db	75h, 4	; jne @@29	;@5C864
	db	81h, 0CFh, 10h, 0	; or di, 10h	;@5C866
@@29:	db	83h, 7Eh, 6, 0	; cmp word ptr [bp+6], 0	;@5C86A
	je	@@30	;@5C86E
	or	di, 400h	;@5C870
@@30:	push	ds	;@5C874
	push	word ptr [bp+8]	;@5C875
	push	ds	;@5C878
	mov	ax, 35FEh	;@5C879
	push	ax	;@5C87C
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@5C87D
	or	ax, ax	;@5C882
	je	@@31	;@5C884
	mov	ax, word ptr ds:[7A04h]	;@5C886
	jmp	short @@32	;@5C889
@@31:	mov	ax, 6	;@5C88B
	push	ax	;@5C88E
	call	dword ptr ds:[8324h]	;@5C88F
@@32:	mov	word ptr [bp-4], ax	;@5C893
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
	call	L5BD0B	;@5C8AC
	mov	si, ax	;@5C8AF
@@33:	mov	ax, si	;@5C8B1
	pop	di	;@5C8B3
	pop	si	;@5C8B4
	mov	sp, bp	;@5C8B5
	pop	bp	;@5C8B7
	retf	4	;@5C8B8
	push	bp	;@5C8BB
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
	call	L5BD0B	;@5C8D4
	pop	bp	;@5C8D7
	retf	2	;@5C8D8
	push	bp	;@5C8DB
	mov	bp, sp	;@5C8DC
	push	si	;@5C8DE
	mov	si, word ptr [bp+6]	;@5C8DF
	mov	word ptr ds:[616Ah], 0	;@5C8E2
	mov	es, word ptr ds:[65DEh]	;@5C8E8
	push	word ptr es:[si+2]	;@5C8EC
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@5C8F0
	push	dx	;@5C8F5
	push	ax	;@5C8F6
	mov	ax, 16Bh	;@5C8F7
	push	ax	;@5C8FA
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5C8FB
	add	sp, 6	;@5C900
	pop	si	;@5C903
	pop	bp	;@5C904
	retf	2	;@5C905
	push	bp	;@5C908
	mov	bp, sp	;@5C909
	push	si	;@5C90B
	push	di	;@5C90C
	mov	di, word ptr [bp+6]	;@5C90D
	mov	es, word ptr ds:[65DEh]	;@5C910
	mov	si, word ptr es:[di+8]	;@5C914
	jmp	short @@35	;@5C918
@@34:	mov	es, word ptr ds:[65B6h]	;@5C91A
	mov	si, word ptr es:[si+7]	;@5C91E
@@35:	mov	es, word ptr ds:[65B6h]	;@5C922
	cmp	byte ptr es:[si], 11h	;@5C926
	je	@@34	;@5C92A
	mov	al, byte ptr es:[si]	;@5C92C
	pop	di	;@5C92F
	pop	si	;@5C930
	pop	bp	;@5C931
	retf	2	;@5C932
	push	bp	;@5C935
	mov	bp, sp	;@5C936
	push	si	;@5C938
	mov	si, word ptr [bp+6]	;@5C939
	mov	es, word ptr ds:[65DEh]	;@5C93C
	db	26h, 81h, 4Ch, 6, 20h, 0	; or word ptr es:[si+6], 20h	;@5C940
	db	5Eh	; pop si	;@5C946
	pop	bp	;@5C947
	retf	2	;@5C948
	push	bp	;@5C94B
	mov	bp, sp	;@5C94C
	push	si	;@5C94E
	mov	si, word ptr [bp+6]	;@5C94F
	mov	es, word ptr ds:[65DEh]	;@5C952
	mov	ax, word ptr es:[si+0Eh]	;@5C956
	pop	si	;@5C95A
	pop	bp	;@5C95B
	retf	2	;@5C95C
	push	bp	;@5C95F
	mov	bp, sp	;@5C960
	push	si	;@5C962
	mov	si, word ptr [bp+6]	;@5C963
	mov	es, word ptr ds:[65DEh]	;@5C966
	mov	ax, word ptr es:[si+0Ch]	;@5C96A
	pop	si	;@5C96E
	pop	bp	;@5C96F
	retf	2	;@5C970
	push	bp	;@5C973
	mov	bp, sp	;@5C974
	push	si	;@5C976
	mov	si, word ptr [bp+8]	;@5C977
	mov	es, word ptr ds:[65DEh]	;@5C97A
	mov	ax, word ptr [bp+6]	;@5C97E
	mov	word ptr es:[si+0Eh], ax	;@5C981
	pop	si	;@5C985
	pop	bp	;@5C986
	retf	4	;@5C987
	push	bp	;@5C98A
	mov	bp, sp	;@5C98B
	push	si	;@5C98D
	mov	si, word ptr [bp+8]	;@5C98E
	mov	es, word ptr ds:[65DEh]	;@5C991
	mov	ax, word ptr [bp+6]	;@5C995
	mov	word ptr es:[si+0Ch], ax	;@5C998
	pop	si	;@5C99C
	pop	bp	;@5C99D
	retf	4	;@5C99E
	push	bp	;@5C9A1
	mov	bp, sp	;@5C9A2
	push	si	;@5C9A4
	mov	si, word ptr [bp+8]	;@5C9A5
	mov	es, word ptr ds:[65DEh]	;@5C9A8
	mov	ax, word ptr [bp+6]	;@5C9AC
	mov	word ptr es:[si+0Ah], ax	;@5C9AF
	pop	si	;@5C9B3
	pop	bp	;@5C9B4
	retf	4	;@5C9B5
	push	bp	;@5C9B8
	mov	bp, sp	;@5C9B9
	push	si	;@5C9BB
	mov	si, word ptr [bp+6]	;@5C9BC
	mov	es, word ptr ds:[65DEh]	;@5C9BF
	mov	al, byte ptr es:[si+5]	;@5C9C3
	mov	ah, 0	;@5C9C7
	pop	si	;@5C9C9
	pop	bp	;@5C9CA
	retf	2	;@5C9CB
	push	bp	;@5C9CE
	mov	bp, sp	;@5C9CF
	push	si	;@5C9D1
	mov	si, word ptr [bp+6]	;@5C9D2
	mov	es, word ptr ds:[65DEh]	;@5C9D5
	mov	ax, word ptr es:[si+8]	;@5C9D9
	pop	si	;@5C9DD
	pop	bp	;@5C9DE
	retf	2	;@5C9DF
	push	bp	;@5C9E2
	mov	bp, sp	;@5C9E3
	push	si	;@5C9E5
	mov	si, word ptr [bp+6]	;@5C9E6
	mov	es, word ptr ds:[65DEh]	;@5C9E9
	mov	ax, word ptr es:[si+0Ah]	;@5C9ED
	pop	si	;@5C9F1
	pop	bp	;@5C9F2
	retf	2	;@5C9F3
	push	bp	;@5C9F6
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
	push	bp	;@5CA13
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
L5CA70:	push	bp	;@5CA70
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
@@1:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5CA94
@@2:	push	ax	;@5CA99
	db	9Ah, 20h, 0, 0F8h, 3	; lcall 0x3f8, 0x20	;@5CA9A
	or	ax, ax	;@5CA9F
	je	@@7	;@5CAA1
	cmp	word ptr [bp+8], 0	;@5CAA3
	jne	@@3	;@5CAA7
	push	word ptr ds:[69B8h]	;@5CAA9
	db	9Ah, 84h, 0, 18h, 4	; lcall 0x418, 0x84	;@5CAAD
	mov	word ptr ds:[69B8h], ax	;@5CAB2
	mov	word ptr ds:[65B4h], ax	;@5CAB5
	mov	di, ax	;@5CAB8
	mov	word ptr [bp+8], 1	;@5CABA
	push	word ptr ds:[69B8h]	;@5CABF
	push	word ptr ds:[60FDh]	;@5CAC3
	db	9Ah, 7Ah, 0, 90h, 4	; lcall 0x490, 0x7a	;@5CAC7
	mov	si, ax	;@5CACC
	mov	word ptr ds:[60FDh], si	;@5CACE
	push	word ptr ds:[60F8h]	;@5CAD2
	push	si	;@5CAD6
	push	word ptr ds:[7A08h]	;@5CAD7
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5CADB
@@3:	db	9Ah, 2Ah, 0, 0F8h, 3	; lcall 0x3f8, 0x2a	;@5CAE0
	cmp	word ptr ds:[847Ch], 7	;@5CAE5
	je	@@4	;@5CAEA
	xor	ax, ax	;@5CAEC
	xor	dx, dx	;@5CAEE
	push	ax	;@5CAF0
	push	dx	;@5CAF1
	mov	ax, 1Fh	;@5CAF2
	push	ax	;@5CAF5
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5CAF6
	add	sp, 6	;@5CAFB
@@4:	cmp	byte ptr ds:[7A19h], 0	;@5CAFE
	je	@@5	;@5CB03
	mov	byte ptr ds:[7A19h], 0	;@5CB05
	mov	ax, word ptr ds:[847Ch]	;@5CB0A
	jmp	short @@6	;@5CB0D
@@5:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5CB0F
@@6:	push	ax	;@5CB14
	db	9Ah, 20h, 0, 0F8h, 3	; lcall 0x3f8, 0x20	;@5CB15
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
@@9:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5CB50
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
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5CB74
	inc	sp	;@5CB79
	inc	sp	;@5CB7A
@@12:	cmp	word ptr [bp+8], 0	;@5CB7B
	je	@@14	;@5CB7F
	mov	es, word ptr ds:[7A46h]	;@5CB81
	mov	ax, word ptr es:[di+4]	;@5CB85
	mov	word ptr ds:[69B8h], ax	;@5CB89
	mov	word ptr ds:[65B4h], ax	;@5CB8C
	push	di	;@5CB8F
	db	9Ah, 3Eh, 0, 18h, 4	; lcall 0x418, 0x3e	;@5CB90
	or	si, si	;@5CB95
	je	@@13	;@5CB97
	push	word ptr ds:[60F8h]	;@5CB99
	push	si	;@5CB9D
	db	9Ah, 6Bh, 0, 90h, 4	; lcall 0x490, 0x6b	;@5CB9E
	push	ax	;@5CBA3
	push	word ptr ds:[7A08h]	;@5CBA4
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5CBA8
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
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5CBFE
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
@@1:	db	9Ah, 20h, 0, 68h, 3	; lcall 0x368, 0x20	;@5CC13
	mov	word ptr [bp-0Eh], 0	;@5CC18
	cmp	byte ptr ds:[7A19h], 0	;@5CC1D
	je	@@2	;@5CC22
	mov	byte ptr ds:[7A19h], 0	;@5CC24
	mov	ax, word ptr ds:[847Ch]	;@5CC29
	jmp	short @@3	;@5CC2C
@@2:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5CC2E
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
	jmp	@@11	;@5CC60
@@4:	jg	@@9	;@5CC63
	cmp	bx, 31h	;@5CC65
	jne	@@5	;@5CC68
	jmp	@@49	;@5CC6A
@@5:	jg	@@7	;@5CC6D
	cmp	bx, 7	;@5CC6F
	jbe	@@6	;@5CC72
	db	0E9h, 9Bh, 10h	; jmp @@56	;@5CC74
@@6:	shl	bx, 1	;@5CC77
	jmp	word ptr cs:[bx+1333h]	;@5CC79
@@7:	sub	bx, 57h	;@5CC7E
	cmp	bx, 3	;@5CC81
	jbe	@@8	;@5CC84
	db	0E9h, 89h, 10h	; jmp @@56	;@5CC86
@@8:	shl	bx, 1	;@5CC89
	jmp	word ptr cs:[bx+132Bh]	;@5CC8B
@@9:	sub	bx, 5Ch	;@5CC90
	cmp	bx, 7	;@5CC93
	jbe	@@10	;@5CC96
	db	0E9h, 77h, 10h	; jmp @@56	;@5CC98
@@10:	shl	bx, 1	;@5CC9B
	jmp	word ptr cs:[bx+131Bh]	;@5CC9D
	db	0C4h, 5Eh, 4, 26h, 0C7h, 7, 1, 0, 80h, 3Eh, 19h, 7Ah, 0, 74h, 0Ah	;@5CCA2
	db	0C6h, 6, 19h, 7Ah, 0, 0A1h, 7Ch, 84h, 0EBh, 5, 9Ah, 66h, 0, 50h
	db	3, 0B8h, 3, 0, 50h, 9Ah, 25h, 0, 0, 4, 0Bh, 0C0h, 75h, 3, 0E9h
	db	0B2h, 10h, 0A1h, 0Eh, 7Ah, 0Bh, 6, 10h, 7Ah, 75h, 0Eh, 0B8h, 0F5h
	db	0, 50h, 9Ah, 0Dh, 1, 20h, 0, 44h, 44h, 0E9h, 2Ch, 0FFh, 0C7h, 46h
	db	0F0h, 0, 0, 8Bh, 3Eh, 12h, 7Ah, 0EBh, 4Dh, 8Eh, 6, 0A4h, 88h, 26h
	db	8Bh, 45h, 4, 26h, 8Bh, 55h, 2, 3Bh, 6, 87h, 84h, 75h, 13h, 3Bh
	db	16h, 85h, 84h, 75h, 0Dh, 0B8h, 0ABh, 0, 50h, 9Ah, 0Dh, 1, 20h
	db	0, 44h, 44h, 0EBh, 2Ch, 8Eh, 6, 0A4h, 88h, 26h, 8Bh, 45h, 4, 26h
	db	8Bh, 55h, 2, 3Bh, 6, 87h, 84h, 7Ch, 0Ch, 7Fh, 6, 3Bh, 16h, 85h
	db	84h, 76h, 4, 33h, 0FFh, 0EBh, 0Eh, 89h, 7Eh, 0F0h, 8Eh, 6, 0A4h
	db	88h, 26h, 8Bh, 3Dh, 0Bh, 0FFh, 75h, 0AFh, 0Bh, 0FFh, 74h, 3, 0E9h
	db	0C9h, 0FEh, 9Ah, 39h, 0, 90h, 4, 89h, 46h, 0FCh, 1Eh, 0B8h, 0A4h
	db	88h, 50h, 0B8h, 8, 0, 50h, 9Ah, 25h, 0, 0E0h, 3, 8Bh, 0F8h, 83h
	db	7Eh, 0F0h, 0, 75h, 10h, 8Eh, 6, 0A4h, 88h, 0A1h, 12h, 7Ah, 26h
	db	89h, 5, 89h, 3Eh, 12h, 7Ah, 0EBh, 10h, 8Eh, 6, 0A4h, 88h, 8Bh
	db	5Eh, 0F0h, 26h, 8Bh, 7, 26h, 89h, 5, 26h, 89h, 3Fh, 8Eh, 6, 0A4h
	db	88h, 8Bh, 46h, 0FCh, 26h, 89h, 45h, 6, 0A1h, 87h, 84h, 8Bh, 16h
	db	85h, 84h, 26h, 89h, 45h, 4, 26h, 89h, 55h, 2, 0FFh, 36h, 0F8h
	db	60h, 0FFh, 76h, 0FCh, 0FFh, 36h, 8, 7Ah, 9Ah, 43h, 0, 90h, 4, 0E9h
	db	5Eh, 0FEh, 0C4h, 5Eh, 4, 26h, 0C7h, 7, 1, 0, 80h, 3Eh, 19h, 7Ah
	db	0, 74h, 0Ah, 0C6h, 6, 19h, 7Ah, 0, 0A1h, 7Ch, 84h, 0EBh, 5, 9Ah
	db	66h, 0, 50h, 3, 3Dh, 21h, 0, 74h, 13h, 0B8h, 17h, 0, 50h, 9Ah
	db	0Dh, 1, 20h, 0, 44h, 44h, 0C6h, 6, 19h, 7Ah, 1, 0E9h, 28h, 0FEh
	db	0A1h, 0Eh, 7Ah, 0Bh, 6, 10h, 7Ah, 75h, 0Eh, 0B8h, 42h, 0, 50h
	db	9Ah, 0Dh, 1, 20h, 0, 44h, 44h, 0E9h, 11h, 0FEh, 83h, 3Eh, 14h
	db	7Ah, 0, 74h, 0Eh, 0B8h, 0A8h, 0, 50h, 9Ah, 0Dh, 1, 20h, 0, 44h
	db	44h, 0E9h, 0FCh, 0FDh, 9Ah, 39h, 0, 90h, 4, 0A3h, 14h, 7Ah, 0FFh
	db	36h, 0F8h, 60h, 0FFh, 36h, 14h, 7Ah, 0FFh, 36h, 8, 7Ah, 9Ah, 43h
	db	0, 90h, 4, 0E9h, 0E0h, 0FDh, 0C6h, 6, 19h, 7Ah, 1, 0B8h, 0EAh
	db	0, 50h, 9Ah, 0Dh, 1, 20h, 0, 44h, 44h, 0E9h, 3Ch, 0Fh, 0FFh, 76h
	db	6, 0FFh, 76h, 4, 0E8h, 9Eh, 0FDh, 9Ah, 2Fh, 0, 0A8h, 3, 0E9h, 2Bh
	db	0Fh, 0B8h, 7Fh, 0, 50h, 9Ah, 0Dh, 1, 20h, 0, 44h, 44h, 0E9h, 0AEh
	db	0FDh, 0FFh, 76h, 6, 0FFh, 76h, 4, 0E8h, 7Fh, 0FDh, 8Ch, 5Eh, 0E4h
	db	0C7h, 46h, 0E2h, 3Dh, 36h, 80h, 3Eh, 19h, 7Ah, 0, 74h, 0Ah, 0C6h
	db	6, 19h, 7Ah, 0, 0A1h, 7Ch, 84h, 0EBh, 5, 9Ah, 66h, 0, 50h, 3, 3Dh
	db	1, 0, 74h, 15h, 0FFh, 76h, 0E4h, 0FFh, 76h, 0E2h, 0B8h, 3Eh, 0
	db	50h, 9Ah, 48h, 0, 0F8h, 3, 83h, 0C4h, 6, 0E9h, 0DCh, 0Eh, 80h
	db	3Eh, 19h, 7Ah, 0, 74h, 0Ah, 0C6h, 6, 19h, 7Ah, 0, 0A1h, 7Ch, 84h
	db	0EBh, 5, 9Ah, 66h, 0, 50h, 3, 9Ah, 39h, 0, 90h, 4, 89h, 46h, 0FCh
	db	33h, 0C0h, 50h, 50h, 9Ah, 2Ah, 0, 0, 4, 8Bh, 0F0h, 0Bh, 0F6h, 75h
	db	3, 0E9h, 0ACh, 0Eh, 56h, 9Ah, 2Fh, 0, 10h, 4, 8Bh, 0F0h, 56h, 90h
	db	0Eh, 0E8h, 58h, 11h, 56h, 0FFh, 76h, 0FCh, 0FFh, 76h, 0DEh, 0FFh
	db	76h, 0DCh, 0FFh, 36h, 7Fh, 84h, 0FFh, 36h, 81h, 84h, 0E8h, 22h
	db	0Fh, 89h, 46h, 0D2h, 83h, 7Eh, 0D2h, 0, 7Ch, 5, 0B8h, 1, 0, 0EBh
	db	2, 33h, 0C0h, 0C4h, 5Eh, 4, 26h, 89h, 7, 83h, 3Eh, 7Ch, 84h, 2
	db	74h, 15h, 0FFh, 76h, 0E4h, 0FFh, 76h, 0E2h, 0B8h, 3Fh, 0, 50h
	db	9Ah, 48h, 0, 0F8h, 3, 83h, 0C4h, 6, 0E9h, 57h, 0Eh, 0FFh, 76h
	db	6, 0FFh, 76h, 4, 0E8h, 0D6h, 0FCh, 0A1h, 7Fh, 84h, 89h, 46h, 0DEh
	db	0A1h, 81h, 84h, 89h, 46h, 0DCh, 80h, 3Eh, 19h, 7Ah, 0, 74h, 0Ah
	db	0C6h, 6, 19h, 7Ah, 0, 0A1h, 7Ch, 84h, 0EBh, 5, 9Ah, 66h, 0, 50h
	db	3, 3Dh, 5Ah, 0, 75h, 7Dh, 0C4h, 5Eh, 4, 26h, 8Bh, 7, 89h, 46h
	db	0D0h, 83h, 7Eh, 0D2h, 0, 7Eh, 7, 26h, 0C7h, 7, 0, 0, 0EBh, 8, 0C4h
	db	5Eh, 4, 26h, 0C7h, 7, 1, 0, 9Ah, 39h, 0, 90h, 4, 89h, 46h, 0FAh
	db	0FFh, 76h, 0FAh, 0FFh, 76h, 0DEh, 0FFh, 76h, 0DCh, 33h, 0C0h, 50h
	db	50h, 0E8h, 77h, 0Fh, 0FFh, 36h, 0F8h, 60h, 0FFh, 76h, 0FCh, 0FFh
	db	36h, 8, 7Ah, 9Ah, 43h, 0, 90h, 4, 0FFh, 76h, 6, 0FFh, 76h, 4, 0E8h
	db	60h, 0FCh, 0FFh, 36h, 0F8h, 60h, 0FFh, 76h, 0FAh, 0FFh, 36h, 8
	db	7Ah, 9Ah, 43h, 0, 90h, 4, 83h, 7Eh, 0D2h, 0, 7Eh, 0Ch, 0C4h, 5Eh
	db	4, 8Bh, 46h, 0D0h, 26h, 89h, 7, 0E9h, 0B6h, 0Dh, 0C4h, 5Eh, 4
	db	8Bh, 46h, 0D0h, 26h, 9, 7, 0E9h, 0AAh, 0Dh, 83h, 7Eh, 0D2h, 0
	db	7Fh, 8, 0C4h, 5Eh, 4, 26h, 0C7h, 7, 1, 0, 0C6h, 6, 19h, 7Ah, 1
	db	0FFh, 36h, 0F8h, 60h, 0FFh, 76h, 0FCh, 0FFh, 36h, 8, 7Ah, 9Ah
	db	43h, 0, 90h, 4, 0E9h, 84h, 0Dh
@@11:	push	word ptr [bp+6]	;@5CFFE
	push	word ptr [bp+4]	;@5D001
	call	WARN_IF_UNREACHABLE	;@5D004
	mov	word ptr [bp-1Ch], ds	;@5D007
	mov	word ptr [bp-1Eh], 3640h	;@5D00A
	mov	ax, word ptr ds:[7A0Ch]	;@5D00F
	mov	dx, word ptr ds:[7A0Ah]	;@5D012
	mov	word ptr [bp-3Eh], ax	;@5D016
	mov	word ptr [bp-40h], dx	;@5D019
	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5D01C
	mov	word ptr [bp-38h], ax	;@5D021
	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5D024
	mov	word ptr [bp-36h], ax	;@5D029
	mov	byte ptr [bp-34h], 5Bh	;@5D02C
	mov	byte ptr [bp-33h], 0	;@5D030
	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5D034
	mov	word ptr [bp-6], ax	;@5D039
	cmp	byte ptr ds:[7A19h], 0	;@5D03C
	je	@@12	;@5D041
	mov	byte ptr ds:[7A19h], 0	;@5D043
	mov	ax, word ptr ds:[847Ch]	;@5D048
	jmp	short @@13	;@5D04B
@@12:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D04D
@@13:	cmp	ax, 1	;@5D052
	je	@@14	;@5D055
	push	word ptr [bp-1Ch]	;@5D057
	push	word ptr [bp-1Eh]	;@5D05A
	mov	ax, 3Eh	;@5D05D
	push	ax	;@5D060
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D061
	add	sp, 6	;@5D066
	db	0E9h, 16h, 0Dh	; jmp @@58	;@5D069
@@14:	cmp	byte ptr ds:[7A19h], 0	;@5D06C
	je	@@15	;@5D071
	mov	byte ptr ds:[7A19h], 0	;@5D073
	mov	ax, word ptr ds:[847Ch]	;@5D078
	jmp	short @@16	;@5D07B
@@15:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D07D
@@16:	cmp	ax, 7	;@5D082
	je	@@18	;@5D085
	xor	ax, ax	;@5D087
	push	ax	;@5D089
	push	ax	;@5D08A
	db	9Ah, 2Ah, 0, 0, 4	; lcall 0x400, 0x2a	;@5D08B
	mov	si, ax	;@5D090
	or	si, si	;@5D092
	jne	@@17	;@5D094
	db	0E9h, 0E9h, 0Ch	; jmp @@58	;@5D096
@@17:	push	si	;@5D099
	nop	;@5D09A
	push	cs	;@5D09B
	db	0E8h, 94h, 0Eh	; call L5DF33	;@5D09C
	push	si	;@5D09F
	db	9Ah, 34h, 0, 10h, 4	; lcall 0x410, 0x34	;@5D0A0
	mov	si, ax	;@5D0A5
	push	si	;@5D0A7
	push	word ptr [bp-22h]	;@5D0A8
	push	word ptr [bp-24h]	;@5D0AB
	push	word ptr ds:[847Fh]	;@5D0AE
	push	word ptr ds:[8481h]	;@5D0B2
	db	9Ah, 75h, 0, 90h, 4	; lcall 0x490, 0x75	;@5D0B6
	mov	word ptr [bp-4], ax	;@5D0BB
	push	word ptr ds:[60F8h]	;@5D0BE
	push	word ptr [bp-4]	;@5D0C2
	push	word ptr ds:[7A08h]	;@5D0C5
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D0C9
	mov	ax, word ptr ds:[847Fh]	;@5D0CE
	mov	word ptr [bp-22h], ax	;@5D0D1
	mov	ax, word ptr ds:[8481h]	;@5D0D4
	mov	word ptr [bp-24h], ax	;@5D0D7
	cmp	word ptr ds:[847Ch], 7	;@5D0DA
	je	@@19	;@5D0DF
	push	word ptr [bp-1Ch]	;@5D0E1
	push	word ptr [bp-1Eh]	;@5D0E4
	mov	ax, 40h	;@5D0E7
	push	ax	;@5D0EA
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D0EB
	add	sp, 6	;@5D0F0
	db	0E9h, 8Ch, 0Ch	; jmp @@58	;@5D0F3
@@18:	mov	word ptr [bp-22h], 0	;@5D0F6
@@19:	call	ENTER_LOOP_WEIGHT	;@5D0FB
	cmp	byte ptr ds:[7A19h], 0	;@5D0FE
	je	@@20	;@5D103
	mov	byte ptr ds:[7A19h], 0	;@5D105
	mov	ax, word ptr ds:[847Ch]	;@5D10A
	jmp	short @@21	;@5D10D
@@20:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D10F
@@21:	cmp	ax, 7	;@5D114
	jne	@@22	;@5D117
	jmp	@@29	;@5D119
@@22:	mov	ax, word ptr ds:[847Fh]	;@5D11C
	mov	word ptr [bp-26h], ax	;@5D11F
	mov	ax, word ptr ds:[8481h]	;@5D122
	mov	word ptr [bp-28h], ax	;@5D125
	mov	ax, word ptr [bp-24h]	;@5D128
	cmp	ax, word ptr [bp-28h]	;@5D12B
	jne	@@23	;@5D12E
	mov	ax, word ptr [bp-22h]	;@5D130
	cmp	ax, word ptr [bp-26h]	;@5D133
	jne	@@23	;@5D136
	mov	word ptr [bp-26h], 0	;@5D138
@@23:	xor	ax, ax	;@5D13D
	push	ax	;@5D13F
	push	ax	;@5D140
	db	9Ah, 2Ah, 0, 0, 4	; lcall 0x400, 0x2a	;@5D141
	mov	si, ax	;@5D146
	or	si, si	;@5D148
	jne	@@24	;@5D14A
	db	0E9h, 33h, 0Ch	; jmp @@58	;@5D14C
@@24:	cmp	word ptr ds:[847Ch], 7	;@5D14F
	je	@@25	;@5D154
	push	word ptr [bp-1Ch]	;@5D156
	push	word ptr [bp-1Eh]	;@5D159
	mov	ax, 40h	;@5D15C
	push	ax	;@5D15F
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D160
	add	sp, 6	;@5D165
	db	0E9h, 17h, 0Ch	; jmp @@58	;@5D168
@@25:	cmp	word ptr [bp-26h], 0	;@5D16B
	je	@@26	;@5D16F
	mov	ax, word ptr ds:[847Fh]	;@5D171
	mov	word ptr [bp-2Ah], ax	;@5D174
	mov	ax, word ptr ds:[8481h]	;@5D177
	mov	word ptr [bp-2Ch], ax	;@5D17A
	jmp	short @@27	;@5D17D
@@26:	mov	word ptr [bp-2Ah], 0	;@5D17F
@@27:	push	si	;@5D184
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@5D185
	mov	si, ax	;@5D18A
	push	si	;@5D18C
	db	0E8h, 23h, 0Ch	; call CLASSIFY_CONDITION	;@5D18D
	mov	word ptr [bp-2], ax	;@5D190
	push	si	;@5D193
	nop	;@5D194
	push	cs	;@5D195
	db	0E8h, 0A3h, 0Eh	; call L5E03C	;@5D196
	cmp	word ptr [bp-2], 0	;@5D199
	jne	@@28	;@5D19D
	mov	ax, 1	;@5D19F
	push	ax	;@5D1A2
	push	si	;@5D1A3
	push	word ptr [bp-6]	;@5D1A4
	push	word ptr [bp-26h]	;@5D1A7
	push	word ptr [bp-28h]	;@5D1AA
	push	word ptr [bp-2Ah]	;@5D1AD
	push	word ptr [bp-2Ch]	;@5D1B0
	db	9Ah, 48h, 0, 90h, 4	; lcall 0x490, 0x48	;@5D1B3
	mov	word ptr [bp-8], ax	;@5D1B8
	jmp	short @@30	;@5D1BB
@@28:	mov	word ptr [bp-8], 0	;@5D1BD
	jmp	short @@30	;@5D1C2
@@29:	mov	word ptr [bp-2], 1	;@5D1C4
	mov	word ptr [bp-8], 0	;@5D1C9
@@30:	cmp	byte ptr ds:[7A19h], 0	;@5D1CE
	je	@@31	;@5D1D3
	mov	byte ptr ds:[7A19h], 0	;@5D1D5
	mov	ax, word ptr ds:[847Ch]	;@5D1DA
	jmp	short @@32	;@5D1DD
@@31:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D1DF
@@32:	cmp	ax, 2	;@5D1E4
	jne	@@33	;@5D1E7
	jmp	@@39	;@5D1E9
@@33:	mov	ax, word ptr [bp-24h]	;@5D1EC
	cmp	ax, word ptr ds:[8481h]	;@5D1EF
	jne	@@34	;@5D1F3
	mov	ax, word ptr [bp-22h]	;@5D1F5
	cmp	ax, word ptr ds:[847Fh]	;@5D1F8
	je	@@35	;@5D1FC
@@34:	mov	ax, word ptr ds:[847Fh]	;@5D1FE
	mov	word ptr [bp-22h], ax	;@5D201
	mov	ax, word ptr ds:[8481h]	;@5D204
	mov	word ptr [bp-24h], ax	;@5D207
	jmp	short @@36	;@5D20A
@@35:	mov	word ptr [bp-22h], 0	;@5D20C
@@36:	xor	ax, ax	;@5D211
	push	ax	;@5D213
	push	ax	;@5D214
	db	9Ah, 2Ah, 0, 0, 4	; lcall 0x400, 0x2a	;@5D215
	mov	word ptr [bp-0Ch], ax	;@5D21A
	cmp	word ptr [bp-0Ch], 0	;@5D21D
	jne	@@37	;@5D221
	db	0E9h, 5Ch, 0Bh	; jmp @@58	;@5D223
@@37:	cmp	word ptr ds:[847Ch], 2	;@5D226
	je	@@38	;@5D22B
	push	word ptr [bp-1Ch]	;@5D22D
	push	word ptr [bp-1Eh]	;@5D230
	mov	ax, 3Fh	;@5D233
	push	ax	;@5D236
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D237
	add	sp, 6	;@5D23C
	db	0E9h, 40h, 0Bh	; jmp @@58	;@5D23F
@@38:	push	word ptr [bp-0Ch]	;@5D242
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@5D245
	mov	word ptr [bp-0Ch], ax	;@5D24A
	mov	al, byte ptr ds:[6674h]	;@5D24D
	cbw	;@5D250
	mov	word ptr [bp-32h], ax	;@5D251
	mov	byte ptr ds:[6674h], 0	;@5D254
	push	word ptr [bp-0Ch]	;@5D259
	nop	;@5D25C
	push	cs	;@5D25D
	db	0E8h, 0D2h, 0Ch	; call L5DF33	;@5D25E
	mov	al, byte ptr [bp-32h]	;@5D261
	mov	byte ptr ds:[6674h], al	;@5D264
	push	word ptr [bp-0Ch]	;@5D267
	push	word ptr [bp-22h]	;@5D26A
	push	word ptr [bp-24h]	;@5D26D
	push	word ptr ds:[847Fh]	;@5D270
	push	word ptr ds:[8481h]	;@5D274
	db	9Ah, 75h, 0, 90h, 4	; lcall 0x490, 0x75	;@5D278
	mov	word ptr [bp-0Ah], ax	;@5D27D
	jmp	short @@40	;@5D280
@@39:	mov	word ptr [bp-0Ah], 0	;@5D282
@@40:	lea	ax, [bp-40h]	;@5D287
	mov	word ptr ds:[7A0Ch], ss	;@5D28A
	mov	word ptr ds:[7A0Ah], ax	;@5D28E
	cmp	word ptr [bp-2], 0	;@5D291
	jge	@@41	;@5D295
	les	bx, dword ptr [bp+4]	;@5D297
	mov	word ptr es:[bx], 0	;@5D29A
	jmp	short @@43	;@5D29F
@@41:	cmp	word ptr [bp-2], 0	;@5D2A1
	jne	@@42	;@5D2A5
	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5D2A7
	mov	word ptr [bp-4], ax	;@5D2AC
	push	word ptr [bp-4]	;@5D2AF
	xor	ax, ax	;@5D2B2
	push	ax	;@5D2B4
	push	ax	;@5D2B5
	push	ax	;@5D2B6
	push	ax	;@5D2B7
	db	0E8h, 4Dh, 0Ch	; call EMIT_JUMP	;@5D2B8
@@42:	push	word ptr ds:[60F8h]	;@5D2BB
	push	word ptr [bp-6]	;@5D2BF
	push	word ptr ds:[7A08h]	;@5D2C2
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D2C6
@@43:	mov	word ptr ds:[7A16h], 0	;@5D2CB
	push	word ptr [bp+6]	;@5D2D1
	push	word ptr [bp+4]	;@5D2D4
	call	PARSE_STATEMENT_C	;@5D2D7
	cmp	word ptr [bp-2], 0	;@5D2DA
	jl	@@44	;@5D2DE
	mov	ax, word ptr [bp-12h]	;@5D2E0
	cmp	ax, word ptr ds:[7A12h]	;@5D2E3
	jne	@@44	;@5D2E7
	cmp	word ptr ds:[7A16h], 0	;@5D2E9
	jne	@@44	;@5D2EE
	mov	ax, word ptr [bp-16h]	;@5D2F0
	cmp	ax, word ptr ds:[7A14h]	;@5D2F3
	jne	@@44	;@5D2F7
	push	word ptr [bp-6]	;@5D2F9
	db	9Ah, 52h, 0, 90h, 4	; lcall 0x490, 0x52	;@5D2FC
@@44:	mov	ax, word ptr [bp-1Ah]	;@5D301
	or	word ptr ds:[7A16h], ax	;@5D304
	push	word ptr ds:[60F8h]	;@5D308
	push	word ptr [bp-36h]	;@5D30C
	push	word ptr ds:[7A08h]	;@5D30F
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D313
	cmp	word ptr [bp-0Ah], 0	;@5D318
	je	@@45	;@5D31C
	push	word ptr ds:[60F8h]	;@5D31E
	push	word ptr [bp-0Ah]	;@5D322
	push	word ptr ds:[7A08h]	;@5D325
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D329
@@45:	cmp	word ptr [bp-2], 0	;@5D32E
	jne	@@46	;@5D332
	push	word ptr ds:[60F8h]	;@5D334
	push	word ptr [bp-4]	;@5D338
	push	word ptr ds:[7A08h]	;@5D33B
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D33F
	push	word ptr ds:[60F8h]	;@5D344
	push	word ptr [bp-8]	;@5D348
	push	word ptr ds:[7A08h]	;@5D34B
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D34F
	jmp	short @@47	;@5D354
@@46:	cmp	word ptr [bp-2], 0	;@5D356
	jle	@@47	;@5D35A
	push	word ptr [bp-6]	;@5D35C
	xor	ax, ax	;@5D35F
	push	ax	;@5D361
	push	ax	;@5D362
	push	ax	;@5D363
	push	ax	;@5D364
	db	0E8h, 0A0h, 0Bh	; call EMIT_JUMP	;@5D365
	jmp	short @@48	;@5D368
@@47:	mov	byte ptr [bp-33h], 1	;@5D36A
@@48:	call	LEAVE_LOOP_WEIGHT	;@5D36E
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
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D393
	db	0E9h, 0E7h, 9	; jmp @@58	;@5D398
	db	0FFh, 76h, 6, 0FFh, 76h, 4, 0E8h, 49h, 0F8h, 8Ch, 5Eh, 0E4h, 0C7h	;@5D39B
	db	46h, 0E2h, 44h, 36h, 0A1h, 0Ch, 7Ah, 8Bh, 16h, 0Ah, 7Ah, 89h, 46h
	db	0C2h, 89h, 56h, 0C0h, 0C6h, 46h, 0CCh, 5Dh, 8Dh, 46h, 0C0h, 8Ch
	db	16h, 0Ch, 7Ah, 0A3h, 0Ah, 7Ah, 9Ah, 39h, 0, 90h, 4, 89h, 46h, 0CAh
	db	9Ah, 39h, 0, 90h, 4, 89h, 46h, 0C8h, 0C6h, 46h, 0CDh, 0, 9Ah, 39h
	db	0, 90h, 4, 89h, 46h, 0FCh, 0FFh, 36h, 0F8h, 60h, 0FFh, 76h, 0FCh
	db	0FFh, 36h, 8, 7Ah, 9Ah, 43h, 0, 90h, 4, 0E8h, 0C8h, 0F7h, 0C4h
	db	5Eh, 4, 26h, 0C7h, 7, 1, 0, 0C7h, 6, 16h, 7Ah, 0, 0, 0FFh, 76h
	db	6, 0FFh, 76h, 4, 0E8h, 0FDh, 0F7h, 8Bh, 46h, 0EEh, 3Bh, 6, 12h
	db	7Ah, 75h, 18h, 83h, 3Eh, 16h, 7Ah, 0, 75h, 11h, 8Bh, 46h, 0EAh
	db	3Bh, 6, 14h, 7Ah, 75h, 8, 0FFh, 76h, 0FCh, 9Ah, 52h, 0, 90h, 4
	db	8Bh, 46h, 0E6h, 9, 6, 16h, 7Ah, 80h, 3Eh, 19h, 7Ah, 0, 74h, 0Ah
	db	0C6h, 6, 19h, 7Ah, 0, 0A1h, 7Ch, 84h, 0EBh, 5, 9Ah, 66h, 0, 50h
	db	3, 3Dh, 5Ch, 0, 74h, 15h, 33h, 0C0h, 33h, 0D2h, 50h, 52h, 0B8h
	db	0FBh, 0, 50h, 9Ah, 48h, 0, 0F8h, 3, 83h, 0C4h, 6, 0E9h, 1Dh, 9
	db	0A1h, 7Fh, 84h, 89h, 46h, 0DEh, 0A1h, 81h, 84h, 89h, 46h, 0DCh
	db	80h, 3Eh, 19h, 7Ah, 0, 74h, 0Ah, 0C6h, 6, 19h, 7Ah, 0, 0A1h, 7Ch
	db	84h, 0EBh, 5, 9Ah, 66h, 0, 50h, 3, 3Dh, 1, 0, 74h, 15h, 0FFh, 76h
	db	0E4h, 0FFh, 76h, 0E2h, 0B8h, 3Eh, 0, 50h, 9Ah, 48h, 0, 0F8h, 3
	db	83h, 0C4h, 6, 0E9h, 0E1h, 8, 80h, 3Eh, 19h, 7Ah, 0, 74h, 0Ah, 0C6h
	db	6, 19h, 7Ah, 0, 0A1h, 7Ch, 84h, 0EBh, 5, 9Ah, 66h, 0, 50h, 3, 8Bh
	db	46h, 0C2h, 8Bh, 56h, 0C0h, 0A3h, 0Ch, 7Ah, 89h, 16h, 0Ah, 7Ah
	db	0FFh, 36h, 0F8h, 60h, 0FFh, 76h, 0CAh, 0FFh, 36h, 8, 7Ah, 9Ah
	db	43h, 0, 90h, 4, 33h, 0C0h, 50h, 50h, 9Ah, 2Ah, 0, 0, 4, 8Bh, 0F0h
	db	0Bh, 0F6h, 75h, 3, 0E9h, 9Ch, 8, 56h, 9Ah, 2Fh, 0, 10h, 4, 8Bh
	db	0F0h, 56h, 90h, 0Eh, 0E8h, 48h, 0Bh, 56h, 0FFh, 76h, 0FCh, 0FFh
	db	76h, 0DEh, 0FFh, 76h, 0DCh, 0FFh, 36h, 7Fh, 84h, 0FFh, 36h, 81h
	db	84h, 0E8h, 8Bh, 9, 0Bh, 0C0h, 7Fh, 4, 0C6h, 46h, 0CDh, 1, 0E8h
	db	0C5h, 0F6h, 8Ah, 46h, 0CDh, 98h, 0C4h, 5Eh, 4, 26h, 89h, 7, 0FFh
	db	36h, 0F8h, 60h, 0FFh, 76h, 0C8h, 0FFh, 36h, 8, 7Ah, 9Ah, 43h, 0
	db	90h, 4, 83h, 3Eh, 7Ch, 84h, 2, 74h, 15h, 0FFh, 76h, 0E4h, 0FFh
	db	76h, 0E2h, 0B8h, 3Fh, 0, 50h, 9Ah, 48h, 0, 0F8h, 3, 83h, 0C4h
	db	6, 0E9h, 38h, 8, 80h, 3Eh, 19h, 7Ah, 0, 74h, 0Ah, 0C6h, 6, 19h
	db	7Ah, 0, 0A1h, 7Ch, 84h, 0EBh, 5, 9Ah, 66h, 0, 50h, 3, 3Dh, 7, 0
	db	75h, 3, 0E9h, 1Ah, 8, 0FFh, 76h, 0E4h, 0FFh, 76h, 0E2h, 0B8h, 40h
	db	0, 50h, 9Ah, 48h, 0, 0F8h, 3, 83h, 0C4h, 6, 0E9h, 5, 8, 0FFh, 76h
	db	6, 0FFh, 76h, 4, 0E8h, 67h, 0F6h, 8Ch, 5Eh, 0E4h, 0C7h, 46h, 0E2h
	db	4Dh, 36h, 80h, 3Eh, 19h, 7Ah, 0, 74h, 0Ah, 0C6h, 6, 19h, 7Ah, 0
	db	0A1h, 7Ch, 84h, 0EBh, 5, 9Ah, 66h, 0, 50h, 3, 3Dh, 1, 0, 74h, 15h
	db	0FFh, 76h, 0E4h, 0FFh, 76h, 0E2h, 0B8h, 3Eh, 0, 50h, 9Ah, 48h
	db	0, 0F8h, 3, 83h, 0C4h, 6, 0E9h, 0C4h, 7, 80h, 3Eh, 19h, 7Ah, 0
	db	74h, 0Ah, 0C6h, 6, 19h, 7Ah, 0, 0A1h, 7Ch, 84h, 0EBh, 5, 9Ah, 66h
	db	0, 50h, 3, 0A1h, 0Ch, 7Ah, 8Bh, 16h, 0Ah, 7Ah, 89h, 46h, 0C2h
	db	89h, 56h, 0C0h, 0C6h, 46h, 0CCh, 5Ch, 8Dh, 46h, 0C0h, 8Ch, 16h
	db	0Ch, 7Ah, 0A3h, 0Ah, 7Ah, 9Ah, 39h, 0, 90h, 4, 89h, 46h, 0CAh
	db	9Ah, 39h, 0, 90h, 4, 89h, 46h, 0C8h, 0C6h, 46h, 0CDh, 0, 0C4h
	db	5Eh, 4, 26h, 0C7h, 7, 1, 0, 33h, 0C0h, 50h, 50h, 9Ah, 2Ah, 0, 0
	db	4, 8Bh, 0F0h, 0Bh, 0F6h, 75h, 3, 0E9h, 65h, 7, 83h, 3Eh, 7Ch, 84h
	db	2, 74h, 15h, 0FFh, 76h, 0E4h, 0FFh, 76h, 0E2h, 0B8h, 3Fh, 0, 50h
	db	9Ah, 48h, 0, 0F8h, 3, 83h, 0C4h, 6, 0E9h, 49h, 7, 0E8h, 82h, 0F5h
	db	56h, 9Ah, 2Fh, 0, 10h, 4, 8Bh, 0F0h, 56h, 0E8h, 6Bh, 7, 89h, 46h
	db	0FEh, 83h, 7Eh, 0FEh, 0, 7Fh, 0Ch, 0FFh, 76h, 0CAh, 33h, 0C0h
	db	'PPPP', 0E8h, 0ABh, 8, 83h, 7Eh, 0FEh, 0, 7Ch, 18h, 9Ah, 39h, 0
	db	90h, 4, 89h, 46h, 0FCh, 0FFh, 36h, 0F8h, 60h, 0FFh, 76h, 0FCh
	db	0FFh, 36h, 8, 7Ah, 9Ah, 43h, 0, 90h, 4, 56h, 90h, 0Eh, 0E8h, 0BBh
	db	9, 83h, 7Eh, 0FEh, 0, 75h, 20h, 0B8h, 1, 0, 50h, 56h, 0FFh, 76h
	db	0FCh, 0FFh, 76h, 0DEh, 0FFh, 76h, 0DCh, 0FFh, 36h, 7Fh, 84h, 0FFh
	db	36h, 81h, 84h, 9Ah, 48h, 0, 90h, 4, 89h, 46h, 0F8h, 0EBh, 5, 0C7h
	db	46h, 0F8h, 0, 0, 83h, 7Eh, 0FEh, 0, 7Dh, 0Ch, 0C4h, 5Eh, 4, 26h
	db	0C7h, 7, 0, 0, 0C6h, 46h, 0CDh, 1, 0C7h, 6, 16h, 7Ah, 0, 0, 0FFh
	db	76h, 6, 0FFh, 76h, 4, 0E8h, 3Dh, 0F5h, 8Bh, 46h, 0EEh, 3Bh, 6
	db	12h, 7Ah, 75h, 18h, 83h, 3Eh, 16h, 7Ah, 0, 75h, 11h, 8Bh, 46h
	db	0EAh, 3Bh, 6, 14h, 7Ah, 75h, 8, 0FFh, 76h, 0CAh, 9Ah, 52h, 0, 90h
	db	4, 8Bh, 46h, 0E6h, 9, 6, 16h, 7Ah, 0E8h, 0E1h, 0F4h, 8Bh, 46h
	db	0C2h, 8Bh, 56h, 0C0h, 0A3h, 0Ch, 7Ah, 89h, 16h, 0Ah, 7Ah, 0FFh
	db	36h, 0F8h, 60h, 0FFh, 76h, 0CAh, 0FFh, 36h, 8, 7Ah, 9Ah, 43h, 0
	db	90h, 4, 83h, 7Eh, 0FEh, 0, 75h, 16h, 0FFh, 36h, 0F8h, 60h, 0FFh
	db	76h, 0F8h, 0FFh, 36h, 8, 7Ah, 9Ah, 43h, 0, 90h, 4, 0C6h, 46h, 0CDh
	db	1, 0EBh, 12h, 83h, 7Eh, 0FEh, 0, 7Eh, 0Ch, 0FFh, 76h, 0FCh, 33h
	db	0C0h, 'PPPP', 0E8h, 0C5h, 7, 8Ah, 46h, 0CDh, 98h, 0C4h, 5Eh, 4
	db	26h, 89h, 7, 0FFh, 36h, 0F8h, 60h, 0FFh, 76h, 0C8h, 0FFh, 36h
	db	8, 7Ah, 9Ah, 43h, 0, 90h, 4, 0E9h, 22h, 6, 0FFh, 76h, 6, 0FFh
	db	76h, 4, 0E8h, 84h, 0F4h, 8Ch, 5Eh, 0E4h, 0C7h, 46h, 0E2h, 53h
	db	36h, 80h, 3Eh, 19h, 7Ah, 0, 74h, 0Ah, 0C6h, 6, 19h, 7Ah, 0, 0A1h
	db	7Ch, 84h, 0EBh, 5, 9Ah, 66h, 0, 50h, 3, 3Dh, 1, 0, 74h, 15h, 0FFh
	db	76h, 0E4h, 0FFh, 76h, 0E2h, 0B8h, 3Eh, 0, 50h, 9Ah, 48h, 0, 0F8h
	db	3, 83h, 0C4h, 6, 0E9h, 0E1h, 5, 80h, 3Eh, 19h, 7Ah, 0, 74h, 0Ah
	db	0C6h, 6, 19h, 7Ah, 0, 0A1h, 7Ch, 84h, 0EBh, 5, 9Ah, 66h, 0, 50h
	db	3, 33h, 0C0h, 50h, 50h, 9Ah, 2Ah, 0, 0, 4, 8Bh, 0F0h, 0Bh, 0F6h
	db	75h, 3, 0E9h, 0B9h, 5, 8Eh, 6, 0A2h, 83h, 26h, 83h, 7Ch, 2, 7
	db	74h, 1Ah, 26h, 83h, 7Ch, 2, 8, 74h, 13h, 26h, 83h, 7Ch, 2, 6, 74h
	db	0Ch, 56h, 0FFh, 36h, 0FEh, 79h, 9Ah, 52h, 0, 0, 4, 8Bh, 0F0h, 0A1h
	db	12h, 7Ah, 89h, 46h, 0ECh, 0A1h, 14h, 7Ah, 89h, 46h, 0E8h, 0C7h
	db	6, 14h, 7Ah, 0, 0, 0C7h, 6, 12h, 7Ah, 0, 0, 56h, 90h, 0Eh, 0E8h
	db	30h, 8, 56h, 9Ah, 2Fh, 0, 10h, 4, 8Bh, 0F0h, 56h, 0FFh, 76h, 0DEh
	db	0FFh, 76h, 0DCh, 0FFh, 36h, 7Fh, 84h, 0FFh, 36h, 81h, 84h, 9Ah
	db	70h, 0, 90h, 4, 89h, 46h, 0FCh, 0FFh, 36h, 0F8h, 60h, 0FFh, 76h
	db	0FCh, 0FFh, 36h, 8, 7Ah, 9Ah, 43h, 0, 90h, 4, 83h, 3Eh, 7Ch, 84h
	db	2, 74h, 15h, 0FFh, 76h, 0E4h, 0FFh, 76h, 0E2h, 0B8h, 3Fh, 0, 50h
	db	9Ah, 48h, 0, 0F8h, 3, 83h, 0C4h, 6, 0E9h, 2Bh, 5, 9Ah, 39h, 0
	db	90h, 4, 89h, 46h, 0C8h, 0A1h, 0Ah, 7Ah, 0Bh, 6, 0Ch, 7Ah, 74h
	db	0Dh, 0C4h, 1Eh, 0Ah, 7Ah, 26h, 8Bh, 47h, 0Ah, 89h, 46h, 0CAh, 0EBh
	db	5, 0C7h, 46h, 0CAh, 0, 0, 0A1h, 0Ch, 7Ah, 8Bh, 16h, 0Ah, 7Ah, 89h
	db	46h, 0C2h, 89h, 56h, 0C0h, 0A1h, 10h, 7Ah, 8Bh, 16h, 0Eh, 7Ah
	db	89h, 46h, 0C6h, 89h, 56h, 0C4h, 0C6h, 46h, 0CCh, 5Eh, 0C6h, 46h
	db	0CDh, 0, 8Dh, 46h, 0C0h, 8Ch, 16h, 0Ch, 7Ah, 0A3h, 0Ah, 7Ah, 8Dh
	db	46h, 0C0h, 8Ch, 16h, 10h, 7Ah, 0A3h, 0Eh, 7Ah, 0C4h, 5Eh, 4, 26h
	db	0C7h, 7, 0, 0, 0FFh, 76h, 6, 0FFh, 76h, 4, 0E8h, 49h, 0F3h, 83h
	db	3Eh, 14h, 7Ah, 0, 75h, 1Bh, 9Ah, 39h, 0, 90h, 4, 0A3h, 14h, 7Ah
	db	0FFh, 36h, 0F8h, 60h, 0FFh, 36h, 14h, 7Ah, 0FFh, 36h, 8, 7Ah, 9Ah
	db	43h, 0, 90h, 4, 0EBh, 6, 80h, 7Eh, 0CDh, 0, 74h, 8, 0C4h, 5Eh
	db	4, 26h, 0C7h, 7, 1, 0, 0FFh, 76h, 0FCh, 0FFh, 36h, 14h, 7Ah, 0FFh
	db	36h, 12h, 7Ah, 9Ah, 66h, 0, 90h, 4, 8Bh, 46h, 0ECh, 0A3h, 12h
	db	7Ah, 8Bh, 46h, 0E8h, 0A3h, 14h, 7Ah, 0FFh, 36h, 0F8h, 60h, 0FFh
	db	76h, 0C8h, 0FFh, 36h, 8, 7Ah, 9Ah, 43h, 0, 90h, 4, 8Bh, 46h, 0C2h
	db	8Bh, 56h, 0C0h, 0A3h, 0Ch, 7Ah, 89h, 16h, 0Ah, 7Ah, 8Bh, 46h, 0C6h
	db	8Bh, 56h, 0C4h, 0A3h, 10h, 7Ah, 89h, 16h, 0Eh, 7Ah, 0E9h, 48h
	db	4, 0FFh, 76h, 6, 0FFh, 76h, 4, 0E8h, 0AAh, 0F2h, 80h, 3Eh, 19h
	db	7Ah, 0, 74h, 0Ah, 0C6h, 6, 19h, 7Ah, 0, 0A1h, 7Ch, 84h, 0EBh, 5
	db	9Ah, 66h, 0, 50h, 3, 3Dh, 7, 0, 74h, 14h, 1Eh, 0B8h, 'Z6P', 0B8h
	db	40h, 0, 50h, 9Ah, 48h, 0, 0F8h, 3, 83h, 0C4h, 6, 0E9h, 10h, 4
	db	0A1h, 0Ah, 7Ah, 0Bh, 6, 0Ch, 7Ah, 74h, 0Bh, 0C4h, 1Eh, 0Ah, 7Ah
	db	26h, 83h, 7Fh, 8, 0, 75h, 0Dh, 0B8h, 71h, 0, 50h, 9Ah, 0Dh, 1
	db	20h, 0, 44h, 44h, 0EBh, 22h, 0C4h, 1Eh, 0Ah, 7Ah, 26h, 0FFh, 77h
	db	8, 0FFh, 76h, 0DEh, 0FFh, 76h, 0DCh, 0FFh, 36h, 7Fh, 84h, 0FFh
	db	36h, 81h, 84h, 0E8h, 5Ch, 5, 0C4h, 1Eh, 0Ah, 7Ah, 26h, 0C6h, 47h
	db	0Dh, 1, 0C4h, 5Eh, 4, 26h, 0C7h, 7, 0, 0, 0E9h, 0C2h, 3, 0FFh
	db	76h, 6, 0FFh, 76h, 4, 0E8h, 24h, 0F2h, 80h, 3Eh, 19h, 7Ah, 0, 74h
	db	0Ah, 0C6h, 6, 19h, 7Ah, 0, 0A1h, 7Ch, 84h, 0EBh, 5, 9Ah, 66h, 0
	db	50h, 3, 3Dh, 7, 0, 74h, 14h, 1Eh, 0B8h, '`6P', 0B8h, 40h, 0, 50h
	db	9Ah, 48h, 0, 0F8h, 3, 83h, 0C4h, 6, 0E9h, 8Ah, 3, 0A1h, 0Ah, 7Ah
	db	0Bh, 6, 0Ch, 7Ah, 74h, 0Bh, 0C4h, 1Eh, 0Ah, 7Ah, 26h, 83h, 7Fh
	db	0Ah, 0, 75h, 0Dh, 0B8h, 77h, 0, 50h, 9Ah, 0Dh, 1, 20h, 0, 44h
	db	44h, 0EBh, 19h, 0C4h, 1Eh, 0Ah, 7Ah, 26h, 0FFh, 77h, 0Ah, 0FFh
	db	76h, 0DEh, 0FFh, 76h, 0DCh, 0FFh, 36h, 7Fh, 84h, 0FFh, 36h, 81h
	db	84h, 0E8h, 0D6h, 4, 0C4h, 5Eh, 4, 26h, 0C7h, 7, 0, 0, 0E9h, 45h
	db	3, 0FFh, 76h, 6, 0FFh, 76h, 4, 0E8h, 0A7h, 0F1h, 0C4h, 5Eh, 4
	db	26h, 0C7h, 7, 0, 0, 80h, 3Eh, 19h, 7Ah, 0, 74h, 0Ah, 0C6h, 6, 19h
	db	7Ah, 0, 0A1h, 7Ch, 84h, 0EBh, 5, 9Ah, 66h, 0, 50h, 3, 3Dh, 7, 0
	db	'tj3', 0C0h, 50h, 50h, 9Ah, 2Ah, 0, 0, 4, 8Bh, 0F0h, 0Bh, 0F6h
	db	75h, 3, 0E9h, 7, 3, 8Eh, 6, 0B6h, 65h, 8Bh, 1Eh, 0FAh, 60h, 26h
	db	80h, 3Fh, 0Ch, 75h, 0Dh, 0B8h, 79h, 1, 50h, 9Ah, 6Fh, 1, 20h, 0
	db	44h, 44h, 0EBh, 0Ch, 56h, 0FFh, 36h, 0FAh, 60h, 9Ah, 52h, 0, 0
	db	4, 8Bh, 0F0h, 80h, 3Eh, 0FCh, 60h, 1, 75h, 0Bh, 0B8h, 57h, 1, 50h
	db	9Ah, 6Fh, 1, 20h, 0, 44h, 44h, 0C6h, 6, 0FCh, 60h, 2, 83h, 3Eh
	db	7Ch, 84h, 7, 74h, 48h, 1Eh, 0B8h, 'i6P', 0B8h, 40h, 0, 50h, 9Ah
	db	48h, 0, 0F8h, 3, 83h, 0C4h, 6, 0EBh, 35h, 0A1h, 0FAh, 60h, 3Bh
	db	6, 0FEh, 79h, 74h, 13h, 8Eh, 6, 0B6h, 65h, 8Bh, 1Eh, 0FAh, 60h
	db	26h, 80h, 3Fh, 0Ch, 74h, 5, 0B8h, 6Fh, 1, 0EBh, 0Ah, 80h, 3Eh
	db	0FCh, 60h, 2, 75h, 0Bh, 0B8h, 57h, 1, 50h, 9Ah, 6Fh, 1, 20h, 0
	db	44h, 44h, 0C6h, 6, 0FCh, 60h, 1, 33h, 0F6h, 56h, 90h, 0Eh, 0E8h
	db	2Eh, 5, 56h, 9Ah, 2Fh, 0, 10h, 4, 8Bh, 0F0h, 8Eh, 6, 0B6h, 65h
	db	8Bh, 1Eh, 0FAh, 60h, 26h, 80h, 3Fh, 13h, 75h, 6, 56h, 0E8h, 0CCh
	db	6, 8Bh, 0F0h, 56h, 0FFh, 76h, 0DEh, 0FFh, 76h, 0DCh, 0FFh, 36h
	db	7Fh, 84h, 0FFh, 36h, 81h, 84h, 9Ah, 5Ch, 0, 90h, 4, 89h, 46h, 0FCh
	db	0FFh, 36h, 0F8h, 60h, 0FFh, 76h, 0FCh, 0FFh, 36h, 8, 7Ah, 9Ah
	db	43h, 0, 90h, 4, 0E9h, 2Eh, 2, 33h, 0C0h, 50h, 0C4h, 5Eh, 4, 26h
	db	0FFh, 37h, 0Eh, 0E8h, 0Fh, 0EFh, 0C4h, 5Eh, 4, 26h, 89h, 7, 0E9h
	db	18h, 2, 0FFh, 76h, 6, 0FFh, 76h, 4, 0E8h, 7Ah, 0F0h, 80h, 3Eh
	db	19h, 7Ah, 0, 74h, 0Ah, 0C6h, 6, 19h, 7Ah, 0, 0A1h, 7Ch, 84h, 0EBh
	db	5, 9Ah, 66h, 0, 50h, 3, 3Dh, 31h, 0, 74h, 15h, 33h, 0C0h, 33h
	db	0D2h, 50h, 52h, 0B8h, 33h, 0, 50h, 9Ah, 48h, 0, 0F8h, 3, 83h, 0C4h
	db	6, 0E9h, 0DFh, 1, 0FFh, 36h, 85h, 84h, 0FFh, 36h, 34h, 88h, 0B0h
	db	1, 50h, 9Ah, 2Ah, 0, 18h, 4, 89h, 46h, 0E0h, 83h, 7Eh, 0E0h, 0
	db	75h, 2Ch, 0FFh, 36h, 85h, 84h, 0FFh, 36h, 34h, 88h, 0B0h, 1, 50h
	db	0B8h, 3, 0, 50h, 33h, 0C0h, 'PPP', 9Ah, 7Ah, 0, 18h, 4, 89h, 46h
	db	0E0h, 9Ah, 39h, 0, 90h, 4, 8Bh, 5Eh, 0E0h, 8Eh, 6, 0DEh, 65h, 26h
	db	89h, 47h, 0Eh, 8Bh, 5Eh, 0E0h, 8Eh, 6, 0DEh, 65h, 26h, 81h, 4Fh
	db	6, 80h, 0, 26h, 0FFh, 77h, 0Eh, 0FFh, 76h, 0DEh, 0FFh, 76h, 0DCh
	db	0FFh, 36h, 7Fh, 84h, 0FFh, 36h, 81h, 84h, 0E8h, 0FEh, 2, 80h, 3Eh
	db	19h, 7Ah, 0, 74h, 0Ah, 0C6h, 6, 19h, 7Ah, 0, 0A1h, 7Ch, 84h, 0EBh
	db	5, 9Ah, 66h, 0, 50h, 3, 3Dh, 7, 0, 74h, 11h, 1Eh, 0B8h, 'p6P'
	db	0B8h, 40h, 0, 50h, 9Ah, 48h, 0, 0F8h, 3, 83h, 0C4h, 6, 0C4h, 5Eh
	db	4, 26h, 0C7h, 7, 0, 0, 0E9h, 41h, 1
@@49:	mov	ax, word ptr ds:[8485h]	;@5DC41
	mov	word ptr [bp-0Eh], ax	;@5DC44
	cmp	byte ptr ds:[7A19h], 0	;@5DC47
	je	@@50	;@5DC4C
	mov	byte ptr ds:[7A19h], 0	;@5DC4E
	mov	ax, word ptr ds:[847Ch]	;@5DC53
	jmp	short @@51	;@5DC56
@@50:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5DC58
@@51:	cmp	ax, 21h	;@5DC5D
	je	@@52	;@5DC60
	db	0E9h, 0ADh, 0	; jmp @@56	;@5DC62
@@52:	push	word ptr [bp-0Eh]	;@5DC65
	push	word ptr ds:[8834h]	;@5DC68
	mov	al, 1	;@5DC6C
	push	ax	;@5DC6E
	db	9Ah, 2Ah, 0, 18h, 4	; lcall 0x418, 0x2a	;@5DC6F
	mov	word ptr [bp-20h], ax	;@5DC74
	les	bx, dword ptr [bp+4]	;@5DC77
	mov	word ptr es:[bx], 1	;@5DC7A
	mov	word ptr ds:[7A16h], 1	;@5DC7F
	cmp	word ptr [bp-20h], 0	;@5DC85
	jne	@@53	;@5DC89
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
	db	9Ah, 7Ah, 0, 18h, 4	; lcall 0x418, 0x7a	;@5DCA1
	mov	word ptr [bp-20h], ax	;@5DCA6
	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5DCA9
	mov	bx, word ptr [bp-20h]	;@5DCAE
	mov	es, word ptr ds:[65DEh]	;@5DCB1
	mov	word ptr es:[bx+0Eh], ax	;@5DCB5
	db	0EBh, 3Ch	; jmp short @@55	;@5DCB9
@@53:	mov	bx, word ptr [bp-20h]	;@5DCBB
	mov	es, word ptr ds:[65DEh]	;@5DCBE
	test	word ptr es:[bx+6], 40h	;@5DCC2
	je	@@54	;@5DCC8
	mov	word ptr ds:[616Ah], 0	;@5DCCA
	push	word ptr es:[bx+2]	;@5DCD0
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@5DCD4
	push	dx	;@5DCD9
	push	ax	;@5DCDA
	mov	ax, 0ADh	;@5DCDB
	push	ax	;@5DCDE
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5DCDF
	add	sp, 6	;@5DCE4
	jmp	@@1	;@5DCE7
@@54:	mov	bx, word ptr [bp-20h]	;@5DCEA
	mov	es, word ptr ds:[65DEh]	;@5DCED
	db	26h, 81h, 4Fh, 6, 40h, 0	; or word ptr es:[bx+6], 40h	;@5DCF1
@@55:	db	0FFh, 36h, 0F8h, 60h	; push word ptr ds:[60F8h]	;@5DCF7
	mov	bx, word ptr [bp-20h]	;@5DCFB
	mov	es, word ptr ds:[65DEh]	;@5DCFE
	push	word ptr es:[bx+0Eh]	;@5DD02
	push	word ptr ds:[7A08h]	;@5DD06
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5DD0A
	jmp	@@1	;@5DD0F
@@56:	push	word ptr [bp+6]	;@5DD12
	push	word ptr [bp+4]	;@5DD15
	call	WARN_IF_UNREACHABLE	;@5DD18
	push	word ptr [bp-0Eh]	;@5DD1B
	xor	ax, ax	;@5DD1E
	push	ax	;@5DD20
	db	9Ah, 2Ah, 0, 0, 4	; lcall 0x400, 0x2a	;@5DD21
	mov	si, ax	;@5DD26
	or	si, si	;@5DD28
	je	@@58	;@5DD2A
	push	si	;@5DD2C
	nop	;@5DD2D
	push	cs	;@5DD2E
	call	L5DF33	;@5DD2F
	push	si	;@5DD32
	db	9Ah, 34h, 0, 10h, 4	; lcall 0x410, 0x34	;@5DD33
	mov	si, ax	;@5DD38
	push	si	;@5DD3A
	push	word ptr [bp-22h]	;@5DD3B
	push	word ptr [bp-24h]	;@5DD3E
	push	word ptr ds:[847Fh]	;@5DD41
	push	word ptr ds:[8481h]	;@5DD45
	db	9Ah, 75h, 0, 90h, 4	; lcall 0x490, 0x75	;@5DD49
	mov	word ptr [bp-4], ax	;@5DD4E
	push	word ptr ds:[60F8h]	;@5DD51
	push	word ptr [bp-4]	;@5DD55
	push	word ptr ds:[7A08h]	;@5DD58
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5DD5C
	cmp	word ptr ds:[847Ch], 7	;@5DD61
	je	@@57	;@5DD66
	xor	ax, ax	;@5DD68
	xor	dx, dx	;@5DD6A
	push	ax	;@5DD6C
	push	dx	;@5DD6D
	mov	ax, 0EAh	;@5DD6E
	push	ax	;@5DD71
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5DD72
	add	sp, 6	;@5DD77
@@57:	les	bx, dword ptr [bp+4]	;@5DD7A
	mov	word ptr es:[bx], 1	;@5DD7D
@@58:	pop	di	;@5DD82
	pop	si	;@5DD83
	mov	sp, bp	;@5DD84
	pop	bp	;@5DD86
	dec	bp	;@5DD87
	ret	4	;@5DD88
	db	0Dh, 0Bh, 2Bh, 9, 0F0h, 0Ch, 0CDh, 0Fh, 0CAh, 0Eh, 50h, 0Fh, 45h	;@5DD8B
	db	3, 32h, 2, 0D6h, 3, 0FAh, 10h, 0F5h, 3, 0E7h, 3, 0C8h, 3, 0A2h
	db	12h, 0A2h, 12h, 0A2h, 12h, 0A2h, 12h, 0E4h, 10h, 0C3h, 3, 12h
	db	13h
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
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5DDCA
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
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5DE0A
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
	db	9Ah, 5Ch, 0, 0, 4	; lcall 0x400, 0x5c	;@5DE27
	mov	si, ax	;@5DE2C
	push	si	;@5DE2E
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@5DE2F
	mov	si, ax	;@5DE34
	push	si	;@5DE36
	call	CLASSIFY_CONDITION	;@5DE37
	mov	di, ax	;@5DE3A
	push	si	;@5DE3C
	nop	;@5DE3D
	push	cs	;@5DE3E
	call	L5E03C	;@5DE3F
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
	db	9Ah, 48h, 0, 90h, 4	; lcall 0x490, 0x48	;@5DE71
	mov	word ptr [bp-2], ax	;@5DE76
	push	word ptr ds:[60F8h]	;@5DE79
	push	word ptr [bp-2]	;@5DE7D
	push	word ptr ds:[7A08h]	;@5DE80
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5DE84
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
	db	9Ah, 5Ch, 0, 0, 4	; lcall 0x400, 0x5c	;@5DEA0
	mov	si, ax	;@5DEA5
	push	si	;@5DEA7
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@5DEA8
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
	db	9Ah, 48h, 0, 90h, 4	; lcall 0x490, 0x48	;@5DEE5
	mov	word ptr [bp-2], ax	;@5DEEA
	push	word ptr ds:[60F8h]	;@5DEED
	push	word ptr [bp-2]	;@5DEF1
	push	word ptr ds:[7A08h]	;@5DEF4
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5DEF8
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
	db	9Ah, 34h, 0, 90h, 4	; lcall 0x490, 0x34	;@5DF1F
	push	ax	;@5DF24
	push	word ptr ds:[7A08h]	;@5DF25
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5DF29
	pop	bp	;@5DF2E
	dec	bp	;@5DF2F
	ret	0Ah	;@5DF30
L5DF33:	push	bp	;@5DF33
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
	call	L5DF33	;@5DF5F
	mov	es, word ptr ds:[83A2h]	;@5DF62
	push	word ptr es:[si+0Ch]	;@5DF66
	push	cs	;@5DF6A
	call	L5DF33	;@5DF6B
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
	call	L5DF33	;@5DFA4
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
	call	L5DF33	;@5DFC6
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
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5E029
	inc	sp	;@5E02E
	inc	sp	;@5E02F
@@11:	push	si	;@5E030
@@12:	nop	;@5E031
	push	cs	;@5E032
	call	L5E03C	;@5E033
@@13:	pop	di	;@5E036
	pop	si	;@5E037
	pop	bp	;@5E038
	retf	2	;@5E039
L5E03C:	push	bp	;@5E03C
	mov	bp, sp	;@5E03D
	push	si	;@5E03F
	push	di	;@5E040
	mov	di, word ptr [bp+6]	;@5E041
@@1:	or	di, di	;@5E044
	jne	@@2	;@5E046
	db	0E9h, 99h, 1	; jmp @@26	;@5E048
@@2:	mov	es, word ptr ds:[83A2h]	;@5E04B
	cmp	word ptr es:[di+2], 0	;@5E04F
	jne	@@3	;@5E054
	db	0E9h, 8Bh, 1	; jmp @@26	;@5E056
@@3:	mov	es, word ptr ds:[83A2h]	;@5E059
	mov	bx, word ptr es:[di]	;@5E05D
	cmp	bx, 6	;@5E060
	je	@@11	;@5E063
	jg	@@5	;@5E065
	dec	bx	;@5E067
	cmp	bx, 4	;@5E068
	jbe	@@4	;@5E06B
	db	0E9h, 56h, 1	; jmp @@24	;@5E06D
@@4:	shl	bx, 1	;@5E070
	jmp	word ptr cs:[bx+177Ah]	;@5E072
@@5:	cmp	bx, 2Ah	;@5E077
	jne	@@6	;@5E07A
	db	0E9h, 0C5h, 0	; jmp @@19	;@5E07C
@@6:	jg	@@8	;@5E07F
	cmp	bx, 7	;@5E081
	jne	@@7	;@5E084
	db	0E9h, 5Bh, 1	; jmp @@26	;@5E086
@@7:	cmp	bx, 12h	;@5E089
	je	@@13	;@5E08C
	db	0E9h, 35h, 1	; jmp @@24	;@5E08E
@@8:	cmp	bx, 32h	;@5E091
	jne	@@9	;@5E094
	db	0E9h, 0CDh, 0	; jmp @@21	;@5E096
@@9:	cmp	bx, 33h	;@5E099
	jne	@@10	;@5E09C
	db	0E9h, 0BAh, 0	; jmp @@20	;@5E09E
@@10:	db	0E9h, 22h, 1	; jmp @@24	;@5E0A1
@@11:	mov	es, word ptr ds:[83A2h]	;@5E0A4
	mov	bx, word ptr es:[di+0Ah]	;@5E0A8
	mov	es, word ptr ds:[65DEh]	;@5E0AC
	test	word ptr es:[bx+6], 40h	;@5E0B0
	jne	@@12	;@5E0B6
	mov	es, word ptr ds:[83A2h]	;@5E0B8
	push	word ptr es:[di+0Ah]	;@5E0BC
	db	9Ah, 89h, 0, 18h, 4	; lcall 0x418, 0x89	;@5E0C0
@@12:	mov	es, word ptr ds:[83A2h]	;@5E0C5
	mov	bx, word ptr es:[di+0Ah]	;@5E0C9
	mov	es, word ptr ds:[65DEh]	;@5E0CD
	or	word ptr es:[bx+6], 80h	;@5E0D1
	db	0E9h, 0Ah, 1	; jmp @@26	;@5E0D7
@@13:	mov	es, word ptr ds:[83A2h]	;@5E0DA
	cmp	word ptr es:[di+0Ch], 0	;@5E0DE
	je	@@14	;@5E0E3
	push	word ptr es:[di+0Ch]	;@5E0E5
	push	cs	;@5E0E9
	call	L5E03C	;@5E0EA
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
	db	0E9h, 0CAh, 0	; jmp @@26	;@5E117
@@16:	mov	es, word ptr ds:[83A2h]	;@5E11A
	cmp	word ptr es:[si], 6	;@5E11E
	je	@@17	;@5E122
	cmp	word ptr es:[si], 5	;@5E124
	db	75h, 15h	; jne @@18	;@5E128
@@17:	mov	es, word ptr ds:[83A2h]	;@5E12A
	mov	bx, word ptr es:[si+0Ah]	;@5E12E
	mov	es, word ptr ds:[65DEh]	;@5E132
	db	26h, 81h, 4Fh, 6, 40h, 0	; or word ptr es:[bx+6], 40h	;@5E136
	db	0E9h, 0A5h, 0	; jmp @@26	;@5E13C
@@18:	mov	di, si	;@5E13F
	jmp	@@1	;@5E141
@@19:	mov	es, word ptr ds:[83A2h]	;@5E144
	push	word ptr es:[di+0Ah]	;@5E148
	push	cs	;@5E14C
	call	L5DF33	;@5E14D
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
	call	L5E03C	;@5E1D6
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
L5E430:	push	bp	;@5E430
	mov	bp, sp	;@5E431
	cmp	word ptr ds:[83A6h], 2	;@5E433
	jbe	@@1	;@5E438
	xor	ax, ax	;@5E43A
	jmp	short @@2	;@5E43C
@@1:	mov	ax, 1	;@5E43E
@@2:	pop	bp	;@5E441
	retf	;@5E442
	push	bp	;@5E443
	mov	bp, sp	;@5E444
	mov	word ptr ds:[83A8h], 0	;@5E446
	mov	word ptr ds:[83A6h], 2	;@5E44C
	pop	bp	;@5E452
	retf	;@5E453
	push	bp	;@5E454
	mov	bp, sp	;@5E455
	push	si	;@5E457
	push	di	;@5E458
	mov	di, word ptr [bp+0Ah]	;@5E459
	push	ds	;@5E45C
	mov	ax, 83A2h	;@5E45D
	push	ax	;@5E460
	mov	ax, 14h	;@5E461
	push	ax	;@5E464
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@5E465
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
	je	@@3	;@5E48D
	push	di	;@5E48F
	call	dword ptr ds:[8378h]	;@5E490
	mov	ah, 0	;@5E494
	mov	es, word ptr ds:[83A2h]	;@5E496
	mov	word ptr es:[si+2], ax	;@5E49A
	jmp	short @@4	;@5E49E
@@3:	mov	es, word ptr ds:[83A2h]	;@5E4A0
	mov	word ptr es:[si+2], 0	;@5E4A4
@@4:	mov	es, word ptr ds:[83A2h]	;@5E4AA
	mov	ax, word ptr [bp+8]	;@5E4AE
	mov	word ptr es:[si+0Ah], ax	;@5E4B1
	mov	ax, word ptr [bp+6]	;@5E4B5
	mov	word ptr es:[si+0Ch], ax	;@5E4B8
	mov	ax, si	;@5E4BC
	pop	di	;@5E4BE
	pop	si	;@5E4BF
	pop	bp	;@5E4C0
	retf	8	;@5E4C1
	push	bp	;@5E4C4
	mov	bp, sp	;@5E4C5
	push	si	;@5E4C7
	push	di	;@5E4C8
	mov	di, word ptr [bp+8]	;@5E4C9
	push	ds	;@5E4CC
	mov	ax, 83A2h	;@5E4CD
	push	ax	;@5E4D0
	mov	ax, 14h	;@5E4D1
	push	ax	;@5E4D4
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@5E4D5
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
	je	@@5	;@5E4FD
	push	di	;@5E4FF
	call	dword ptr ds:[8378h]	;@5E500
	mov	ah, 0	;@5E504
	mov	es, word ptr ds:[83A2h]	;@5E506
	mov	word ptr es:[si+2], ax	;@5E50A
	jmp	short @@6	;@5E50E
@@5:	mov	es, word ptr ds:[83A2h]	;@5E510
	mov	word ptr es:[si+2], 0	;@5E514
@@6:	mov	es, word ptr ds:[83A2h]	;@5E51A
	mov	ax, word ptr [bp+6]	;@5E51E
	mov	word ptr es:[si+0Ch], ax	;@5E521
	mov	word ptr es:[si+0Ah], 0	;@5E525
	mov	ax, si	;@5E52B
	pop	di	;@5E52D
	pop	si	;@5E52E
	pop	bp	;@5E52F
	retf	6	;@5E530
	push	bp	;@5E533
	mov	bp, sp	;@5E534
	push	si	;@5E536
	push	di	;@5E537
	mov	di, word ptr [bp+0Ch]	;@5E538
	push	ds	;@5E53B
	mov	ax, 83A2h	;@5E53C
	push	ax	;@5E53F
	mov	ax, 14h	;@5E540
	push	ax	;@5E543
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@5E544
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
	je	@@7	;@5E56E
	push	di	;@5E570
	call	dword ptr ds:[8378h]	;@5E571
	mov	ah, 0	;@5E575
	mov	es, word ptr ds:[83A2h]	;@5E577
	mov	word ptr es:[si+2], ax	;@5E57B
	jmp	short @@8	;@5E57F
@@7:	mov	es, word ptr ds:[83A2h]	;@5E581
	mov	word ptr es:[si+2], 0	;@5E585
@@8:	mov	es, word ptr ds:[83A2h]	;@5E58B
	mov	ax, word ptr [bp+0Ah]	;@5E58F
	mov	word ptr es:[si+0Ah], ax	;@5E592
	mov	ax, word ptr [bp+8]	;@5E596
	mov	word ptr es:[si+0Ch], ax	;@5E599
	mov	ax, si	;@5E59D
	pop	di	;@5E59F
	pop	si	;@5E5A0
	pop	bp	;@5E5A1
	retf	0Ah	;@5E5A2
	push	bp	;@5E5A5
	mov	bp, sp	;@5E5A6
	push	si	;@5E5A8
	push	di	;@5E5A9
	mov	di, word ptr [bp+0Ah]	;@5E5AA
	push	ds	;@5E5AD
	mov	ax, 83A2h	;@5E5AE
	push	ax	;@5E5B1
	mov	ax, 14h	;@5E5B2
	push	ax	;@5E5B5
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@5E5B6
	mov	si, ax	;@5E5BB
	mov	es, word ptr ds:[83A2h]	;@5E5BD
	mov	word ptr es:[si+8], di	;@5E5C1
	mov	word ptr es:[si], 2	;@5E5C5
	mov	word ptr es:[si+4], 0	;@5E5CA
	mov	byte ptr es:[si+6], 0	;@5E5D0
	mov	byte ptr es:[si+7], 0	;@5E5D5
	or	di, di	;@5E5DA
	je	@@9	;@5E5DC
	push	di	;@5E5DE
	call	dword ptr ds:[8378h]	;@5E5DF
	mov	ah, 0	;@5E5E3
	mov	es, word ptr ds:[83A2h]	;@5E5E5
	mov	word ptr es:[si+2], ax	;@5E5E9
	jmp	short @@10	;@5E5ED
@@9:	mov	es, word ptr ds:[83A2h]	;@5E5EF
	mov	word ptr es:[si+2], 0	;@5E5F3
@@10:	mov	es, word ptr ds:[83A2h]	;@5E5F9
	mov	ax, word ptr [bp+8]	;@5E5FD
	mov	dx, word ptr [bp+6]	;@5E600
	mov	word ptr es:[si+0Ch], ax	;@5E603
	mov	word ptr es:[si+0Ah], dx	;@5E607
	mov	ax, si	;@5E60B
	pop	di	;@5E60D
	pop	si	;@5E60E
	pop	bp	;@5E60F
	retf	6	;@5E610
	push	bp	;@5E613
	mov	bp, sp	;@5E614
	push	si	;@5E616
	push	di	;@5E617
	mov	di, word ptr [bp+6]	;@5E618
	push	ds	;@5E61B
	mov	ax, 83A2h	;@5E61C
	push	ax	;@5E61F
	mov	ax, 14h	;@5E620
	push	ax	;@5E623
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@5E624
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
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@5E66B
	mov	ax, si	;@5E670
	pop	di	;@5E672
	pop	si	;@5E673
	pop	bp	;@5E674
	retf	6	;@5E675
	push	bp	;@5E678
	mov	bp, sp	;@5E679
	push	si	;@5E67B
	push	di	;@5E67C
	mov	di, word ptr [bp+0Ah]	;@5E67D
	push	ds	;@5E680
	mov	ax, 83A2h	;@5E681
	push	ax	;@5E684
	mov	ax, 14h	;@5E685
	push	ax	;@5E688
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@5E689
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
	push	bp	;@5E6D9
	mov	bp, sp	;@5E6DA
	sub	sp, 10h	;@5E6DC
	push	si	;@5E6DF
	push	di	;@5E6E0
	mov	si, word ptr [bp+8]	;@5E6E1
	mov	es, word ptr ds:[83A2h]	;@5E6E4
	cmp	word ptr es:[si], 0	;@5E6E8
	jne	@@11	;@5E6EC
	mov	ax, si	;@5E6EE
	jmp	@@37	;@5E6F0
@@11:	push	si	;@5E6F3
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@5E6F4
	mov	si, ax	;@5E6F9
	mov	es, word ptr ds:[65B6h]	;@5E6FB
	mov	bx, word ptr [bp+6]	;@5E6FF
	cmp	byte ptr es:[bx], 15h	;@5E702
	jne	@@14	;@5E706
	cmp	word ptr es:[bx+3], 1	;@5E708
	jne	@@12	;@5E70D
	mov	ax, 1	;@5E70F
	push	ax	;@5E712
	call	dword ptr ds:[8324h]	;@5E713
	jmp	short @@13	;@5E717
@@12:	mov	ax, word ptr ds:[79FEh]	;@5E719
@@13:	mov	word ptr [bp+6], ax	;@5E71C
@@14:	mov	es, word ptr ds:[83A2h]	;@5E71F
	mov	ax, word ptr es:[si+8]	;@5E723
	cmp	ax, word ptr [bp+6]	;@5E727
	jne	@@15	;@5E72A
	mov	ax, si	;@5E72C
	jmp	@@37	;@5E72E
@@15:	mov	es, word ptr ds:[83A2h]	;@5E731
	mov	ax, word ptr es:[si+2]	;@5E735
	mov	word ptr [bp-2], ax	;@5E739
	push	word ptr [bp+6]	;@5E73C
	call	dword ptr ds:[8378h]	;@5E73F
	mov	ah, 0	;@5E743
	mov	di, ax	;@5E745
	mov	bx, di	;@5E747
	sub	bx, 0Ch	;@5E749
	cmp	bx, 8	;@5E74C
	ja	@@16	;@5E74F
	shl	bx, 1	;@5E751
	jmp	word ptr cs:[bx+733h]	;@5E753
	db	0E9h, 0CDh, 3, 33h, 0C0h, 0E9h, 0D7h, 3, 8Eh, 6, 0A2h, 83h, 26h	;@5E758
	db	83h, '<2u(9~', 0FEh, 'u#&', 0FFh, 74h, 8, 0FFh, 76h, 6, 0B0h, 1
	db	50h, 9Ah, 66h, 0, 40h, 4, 0Bh, 0C0h, 74h, 10h, 8Eh, 6, 0A2h, 83h
	db	8Bh, 46h, 6, 26h, 89h, 44h, 8, 8Bh, 0C6h, 0E9h, 0A5h, 3
@@16:	mov	bx, word ptr [bp-2]	;@5E792
	sub	bx, 9	;@5E795
	cmp	bx, 0Bh	;@5E798
	jbe	@@17	;@5E79B
	jmp	@@18	;@5E79D
@@17:	shl	bx, 1	;@5E7A0
	jmp	word ptr cs:[bx+71Bh]	;@5E7A2
	db	0F6h, 85h, 0EAh, 9, 2, 74h, 5, 33h, 0C0h, 0E9h, 84h, 3, 8Eh, 6	;@5E7A7
	db	0A2h, 83h, 26h, 0FFh, 74h, 8, 0FFh, 1Eh, 10h, 83h, 0Bh, 0C0h, 74h
	db	0Dh, 83h, 0FFh, 0Fh, 75h, 8, 56h, 9Ah, 4Dh, 0, 0, 4, 8Bh, 0F0h
	db	8Eh, 6, 0A2h, 83h, 26h, 83h, 3Ch, 2, 75h, 0Eh, 83h, 0FFh, 0Fh
	db	75h, 9, 83h, 7Eh, 0FEh, 0Fh, 74h, 3, 0E9h, 40h, 3, 80h, 3Eh, 15h
	db	17h, 1, 't?;~', 0FEh, 75h, 3Ah, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 74h
	db	8, 0FFh, 1Eh, 20h, 83h, 50h, 0FFh, 76h, 6, 0FFh, 1Eh, 20h, 83h
	db	5Ah, 3Bh, 0D0h, 75h, 21h, 8Eh, 6, 0A2h, 83h, 8Bh, 46h, 6, 26h
	db	89h, 44h, 8, 8Bh, 0C6h, 0E9h, 1Ah, 3, 0F6h, 85h, 0EAh, 9, 14h
	db	74h, 0Ah, 33h, 0C0h, 0E9h, 0Eh, 3, 33h, 0C0h, 0E9h, 9, 3
@@18:	cmp	byte ptr ds:[1715h], 1	;@5E82E
	je	@@20	;@5E833
	push	si	;@5E835
	nop	;@5E836
	push	cs	;@5E837
	call	L5EF2B	;@5E838
	or	ax, ax	;@5E83B
	je	@@20	;@5E83D
	mov	bx, word ptr [bp-2]	;@5E83F
	mov	al, byte ptr [bx+9EAh]	;@5E842
	mov	ah, 0	;@5E846
	test	ax, 2	;@5E848
	jne	@@20	;@5E84B
	mov	al, byte ptr [di+9EAh]	;@5E84D
	mov	ah, 0	;@5E851
	test	ax, 2	;@5E853
	jne	@@20	;@5E856
	push	word ptr [bp+6]	;@5E858
	call	dword ptr ds:[8380h]	;@5E85B
	mov	word ptr [bp-4], ax	;@5E85F
	mov	es, word ptr ds:[83A2h]	;@5E862
	push	word ptr es:[si+8]	;@5E866
	call	dword ptr ds:[8380h]	;@5E86A
	mov	word ptr [bp-6], ax	;@5E86E
	mov	ax, word ptr [bp-4]	;@5E871
	cmp	ax, word ptr [bp-6]	;@5E874
	jbe	@@19	;@5E877
	jmp	@@36	;@5E879
@@19:	push	si	;@5E87C
	push	word ptr [bp-2]	;@5E87D
	push	di	;@5E880
	nop	;@5E881
	push	cs	;@5E882
	call	L5F32E	;@5E883
	mov	es, word ptr ds:[83A2h]	;@5E886
	mov	word ptr es:[si+2], di	;@5E88A
	mov	ax, word ptr [bp+6]	;@5E88E
	mov	word ptr es:[si+8], ax	;@5E891
	mov	ax, si	;@5E895
	jmp	@@37	;@5E897
@@20:	mov	es, word ptr ds:[83A2h]	;@5E89A
	cmp	word ptr es:[si], 32h	;@5E89E
	jne	@@21	;@5E8A2
	test	byte ptr [di+9EAh], 14h	;@5E8A4
	je	@@21	;@5E8A9
	mov	word ptr es:[si+2], di	;@5E8AB
	mov	ax, word ptr [bp+6]	;@5E8AF
	mov	word ptr es:[si+8], ax	;@5E8B2
	mov	ax, si	;@5E8B6
	jmp	@@37	;@5E8B8
@@21:	cmp	byte ptr ds:[1715h], 1	;@5E8BB
	je	@@22	;@5E8C0
	mov	bx, word ptr [bp-2]	;@5E8C2
	shl	bx, 1	;@5E8C5
	shl	bx, 1	;@5E8C7
	mov	al, byte ptr [bx+3948h]	;@5E8C9
	mov	bx, di	;@5E8CD
	shl	bx, 1	;@5E8CF
	shl	bx, 1	;@5E8D1
	cmp	al, byte ptr [bx+3948h]	;@5E8D3
	jne	@@22	;@5E8D7
	mov	es, word ptr ds:[83A2h]	;@5E8D9
	mov	word ptr es:[si+2], di	;@5E8DD
	mov	ax, word ptr [bp+6]	;@5E8E1
	mov	word ptr es:[si+8], ax	;@5E8E4
	mov	ax, si	;@5E8E8
	jmp	@@37	;@5E8EA
@@22:	mov	es, word ptr ds:[83A2h]	;@5E8ED
	cmp	word ptr es:[si], 2	;@5E8F1
	je	@@23	;@5E8F5
	jmp	@@26	;@5E8F7
@@23:	mov	bx, di	;@5E8FA
	sub	bx, 9	;@5E8FC
	cmp	bx, 5	;@5E8FF
	jbe	@@24	;@5E902
	jmp	@@25	;@5E904
@@24:	shl	bx, 1	;@5E907
	jmp	word ptr cs:[bx+70Fh]	;@5E909
	db	8Bh, 5Eh, 0FEh, 0F6h, 87h, 0EAh, 9, 20h, 74h, 18h, 8Eh, 6, 0A2h	;@5E90E
	db	83h, 26h, 0FFh, 74h, 0Ch, 26h, 0FFh, 74h, 0Ah, 16h, 8Dh, 46h, 0F0h
	db	50h, 9Ah, 9Fh, 1, 60h, 0, 0EBh, 16h, 8Eh, 6, 0A2h, 83h, 26h, 0FFh
	db	74h, 0Ch, 26h, 0FFh, 74h, 0Ah, 16h, 8Dh, 46h, 0F0h, 50h, 9Ah, 71h
	db	1, 60h, 0, 83h, 0FFh, 9, 75h, 0Ch, 16h, 8Dh, 46h, 0F0h, 50h, 9Ah
	db	8, 0, 58h, 0, 0EBh, 0Fh, 83h, 0FFh, 0Ah, 75h, 0Ah, 16h, 8Dh, 46h
	db	0F0h, 50h, 9Ah, 0D7h, 0, 58h, 0, 80h, 3Eh, 15h, 17h, 1, 75h, 19h
	db	16h, 8Dh, 46h, 0F0h, 50h, 9Ah, 3Eh, 0, 50h, 3, 0Bh, 0C0h, 74h
	db	0Bh, 0B8h, 4Bh, 0, 50h, 9Ah, 0Dh, 1, 20h, 0, 44h, 44h, 16h, 8Dh
	db	46h, 0F0h, 50h, 0FFh, 76h, 6, 0Eh, 0E8h, 81h, 0FCh, 0E9h, 0A2h
	db	1, 83h, 7Eh, 0FEh, 0Fh, 74h, 12h, 83h, 7Eh, 0FEh, 10h, 74h, 0Ch
	db	83h, 7Eh, 0FEh, 8, 74h, 6, 83h, 7Eh, 0FEh, 7, 75h, 12h, 8Eh, 6
	db	0A2h, 83h, 26h, 8Bh, 44h, 0Ch, 26h, 0C7h, 44h, 0Ch, 0, 0, 26h
	db	89h, 44h, 0Ah
@@25:	mov	es, word ptr ds:[83A2h]	;@5E9BF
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
	jmp	@@37	;@5E9E9
@@26:	mov	es, word ptr ds:[83A2h]	;@5E9EC
	cmp	word ptr es:[si], 3	;@5E9F0
	je	@@27	;@5E9F4
	jmp	@@33	;@5E9F6
@@27:	push	ss	;@5E9F9
	lea	ax, [bp-10h]	;@5E9FA
	push	ax	;@5E9FD
	push	word ptr ds:[83A2h]	;@5E9FE
	mov	ax, si	;@5EA02
	add	ax, 0Ah	;@5EA04
	push	ax	;@5EA07
	mov	ax, 0Ah	;@5EA08
	push	ax	;@5EA0B
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@5EA0C
	cmp	di, 9	;@5EA11
	jne	@@28	;@5EA14
	push	ss	;@5EA16
	lea	ax, [bp-10h]	;@5EA17
	push	ax	;@5EA1A
	db	9Ah, 8, 0, 58h, 0	; lcall 0x58, 8	;@5EA1B
	push	word ptr ds:[83A2h]	;@5EA20
	mov	ax, si	;@5EA24
	add	ax, 0Ah	;@5EA26
	push	ax	;@5EA29
	push	ss	;@5EA2A
	lea	ax, [bp-10h]	;@5EA2B
	push	ax	;@5EA2E
	mov	ax, 0Ah	;@5EA2F
	push	ax	;@5EA32
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@5EA33
	jmp	short @@32	;@5EA38
@@28:	cmp	di, 0Ah	;@5EA3A
	jne	@@29	;@5EA3D
	push	ss	;@5EA3F
	lea	ax, [bp-10h]	;@5EA40
	push	ax	;@5EA43
	db	9Ah, 0D7h, 0, 58h, 0	; lcall 0x58, 0xd7	;@5EA44
	push	word ptr ds:[83A2h]	;@5EA49
	mov	ax, si	;@5EA4D
	add	ax, 0Ah	;@5EA4F
	push	ax	;@5EA52
	push	ss	;@5EA53
	lea	ax, [bp-10h]	;@5EA54
	push	ax	;@5EA57
	mov	ax, 0Ah	;@5EA58
	push	ax	;@5EA5B
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@5EA5C
	jmp	short @@32	;@5EA61
@@29:	cmp	di, 0Bh	;@5EA63
	je	@@32	;@5EA66
	test	byte ptr [di+9EAh], 20h	;@5EA68
	je	@@30	;@5EA6D
	push	ss	;@5EA6F
	lea	ax, [bp-10h]	;@5EA70
	push	ax	;@5EA73
	db	9Ah, 43h, 1, 60h, 0	; lcall 0x60, 0x143	;@5EA74
	jmp	short @@31	;@5EA79
@@30:	push	ss	;@5EA7B
	lea	ax, [bp-10h]	;@5EA7C
	push	ax	;@5EA7F
	db	9Ah, 0Fh, 1, 60h, 0	; lcall 0x60, 0x10f	;@5EA80
@@31:	mov	es, word ptr ds:[83A2h]	;@5EA85
	mov	word ptr es:[si+0Ch], dx	;@5EA89
	mov	word ptr es:[si+0Ah], ax	;@5EA8D
	mov	es, word ptr ds:[83A2h]	;@5EA91
	mov	word ptr es:[si], 2	;@5EA95
@@32:	mov	es, word ptr ds:[83A2h]	;@5EA9A
	mov	word ptr es:[si+2], di	;@5EA9E
	mov	ax, word ptr [bp+6]	;@5EAA2
	mov	word ptr es:[si+8], ax	;@5EAA5
	mov	ax, si	;@5EAA9
	jmp	@@37	;@5EAAB
@@33:	cmp	byte ptr ds:[1715h], 1	;@5EAAE
	je	@@35	;@5EAB3
	test	byte ptr [di+9EAh], 1	;@5EAB5
	je	@@35	;@5EABA
	mov	bx, word ptr [bp-2]	;@5EABC
	test	byte ptr [bx+9EAh], 1	;@5EABF
	je	@@35	;@5EAC4
	mov	bx, di	;@5EAC6
	shl	bx, 1	;@5EAC8
	shl	bx, 1	;@5EACA
	mov	al, byte ptr [bx+3949h]	;@5EACC
	mov	bx, word ptr [bp-2]	;@5EAD0
	shl	bx, 1	;@5EAD3
	shl	bx, 1	;@5EAD5
	cmp	al, byte ptr [bx+3949h]	;@5EAD7
	jge	@@35	;@5EADB
	mov	es, word ptr ds:[83A2h]	;@5EADD
	mov	bx, word ptr es:[si]	;@5EAE1
	cmp	byte ptr [bx+38AAh], 0	;@5EAE4
	jne	@@34	;@5EAE9
	jmp	short @@36	;@5EAEB
@@34:	push	si	;@5EAED
	push	word ptr [bp+6]	;@5EAEE
	call	dword ptr ds:[8378h]	;@5EAF1
	push	ax	;@5EAF5
	call	RETYPE_EXPR_TREE	;@5EAF6
	jmp	short @@37	;@5EAF9
@@35:	cmp	byte ptr ds:[1715h], 1	;@5EAFB
	je	@@36	;@5EB00
	cmp	di, 9	;@5EB02
	jne	@@36	;@5EB05
	cmp	word ptr [bp-2], 0Ah	;@5EB07
	jne	@@36	;@5EB0B
	mov	es, word ptr ds:[83A2h]	;@5EB0D
	cmp	word ptr es:[si], 35h	;@5EB11
	jne	@@36	;@5EB15
	mov	bx, word ptr es:[si+0Ah]	;@5EB17
	cmp	word ptr es:[bx+2], 9	;@5EB1B
	jne	@@36	;@5EB20
	mov	ax, word ptr es:[si+0Ah]	;@5EB22
	jmp	short @@37	;@5EB26
@@36:	mov	ax, 35h	;@5EB28
	push	ax	;@5EB2B
	push	word ptr [bp+6]	;@5EB2C
	push	si	;@5EB2F
	xor	ax, ax	;@5EB30
	push	ax	;@5EB32
	call	dword ptr ds:[82D4h]	;@5EB33
@@37:	pop	di	;@5EB37
	pop	si	;@5EB38
	mov	sp, bp	;@5EB39
	pop	bp	;@5EB3B
	retf	4	;@5EB3C
	db	0DEh, 4, 0DEh, 4, 0DEh, 4, 8Fh, 5, 8Fh, 5, 65h, 5, 0EDh, 3, 0EDh	;@5EB3F
	db	3, 0FEh, 3, 0F9h, 3, 77h, 3, 77h, 3, 77h, 3, 77h, 3, 0FEh, 3, 0FEh
	db	3, 0F9h, 3, 0F9h, 3, 28h, 3, 30h, 3, 30h, 3, 30h, 3, 30h, 3, 2Bh
	db	3, 2Bh, 3, 2Bh, 3, 2Bh, 3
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
	jmp	@@7	;@5EB91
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
	jmp	@@4	;@5EBB6
@@3:	shl	bx, 1	;@5EBB9
	jmp	word ptr cs:[bx+871h]	;@5EBBB
	db	56h, 57h, 0Eh, 0E8h, 13h, 0FBh, 0E9h, 0CFh, 0, 56h, 8Eh, 6, 0A2h	;@5EBC0
	db	83h, 26h, 0FFh, 74h, 2, 8Ah, 46h, 4, 0B4h, 0, 50h, 90h, 0Eh, 0E8h
	db	51h, 7, 0E9h, 0A5h, 0, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 74h, 0Ch
	db	26h, 0FFh, 74h, 0Ah, 8Ah, 46h, 4, 0B4h, 0, 50h, 0FFh, 1Eh, 0Ch
	db	83h, 8Eh, 6, 0A2h, 83h, 26h, 89h, 54h, 0Ch, 26h, 89h, 44h, 0Ah
	db	0E9h, 80h, 0, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 0Ah, 26h, 8Bh
	db	47h, 2, 89h, 46h, 0FEh, 83h, 7Eh, 0FEh, 8, 7Eh, 2, 0EBh, 69h, 8Ah
	db	46h, 4, 0B4h, 0, 0D1h, 0E0h, 0D1h, 0E0h, 8Bh, 0D8h, 8Ah, 87h, 49h
	db	39h, 8Bh, 5Eh, 0FEh, 0D1h, 0E3h, 0D1h, 0E3h, 3Ah, 87h, 'I9~', 2
	db	0EBh, 4Bh, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 74h, 0Ah, 8Ah, 46h, 4
	db	50h, 0E8h, 2Ch, 0FFh, 0EBh, 4Dh
@@4:	test	byte ptr [bp-3], 10h	;@5EC4B
	je	@@5	;@5EC4F
	mov	es, word ptr ds:[83A2h]	;@5EC51
	push	word ptr es:[si+0Ah]	;@5EC55
	mov	al, byte ptr [bp+4]	;@5EC59
	push	ax	;@5EC5C
	call	RETYPE_EXPR_TREE	;@5EC5D
	mov	es, word ptr ds:[83A2h]	;@5EC60
	mov	word ptr es:[si+0Ah], ax	;@5EC64
@@5:	test	byte ptr [bp-3], 20h	;@5EC68
	je	@@6	;@5EC6C
	mov	es, word ptr ds:[83A2h]	;@5EC6E
	push	word ptr es:[si+0Ch]	;@5EC72
	mov	al, byte ptr [bp+4]	;@5EC76
	push	ax	;@5EC79
	call	RETYPE_EXPR_TREE	;@5EC7A
	mov	es, word ptr ds:[83A2h]	;@5EC7D
	mov	word ptr es:[si+0Ch], ax	;@5EC81
@@6:	mov	es, word ptr ds:[83A2h]	;@5EC85
	mov	al, byte ptr [bp+4]	;@5EC89
	mov	ah, 0	;@5EC8C
	mov	word ptr es:[si+2], ax	;@5EC8E
	mov	word ptr es:[si+8], di	;@5EC92
	mov	ax, si	;@5EC96
@@7:	pop	di	;@5EC98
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
	push	bp	;@5EED4
	mov	bp, sp	;@5EED5
	dec	sp	;@5EED7
	dec	sp	;@5EED8
	push	si	;@5EED9
	mov	si, word ptr [bp+6]	;@5EEDA
	or	si, si	;@5EEDD
	jne	@@37	;@5EEDF
	mov	ax, si	;@5EEE1
	jmp	short @@41	;@5EEE3
@@37:	mov	es, word ptr ds:[83A2h]	;@5EEE5
	cmp	word ptr es:[si+2], 2	;@5EEE9
	jle	@@38	;@5EEEE
	cmp	word ptr es:[si+2], 8	;@5EEF0
	jg	@@38	;@5EEF5
	mov	bx, word ptr es:[si]	;@5EEF7
	cmp	byte ptr [bx+38E1h], 0	;@5EEFA
	jne	@@39	;@5EEFF
@@38:	mov	ax, si	;@5EF01
	jmp	short @@41	;@5EF03
@@39:	push	si	;@5EF05
	call	NARROWEST_EXPR_KIND	;@5EF06
	mov	byte ptr [bp-1], al	;@5EF09
	mov	es, word ptr ds:[83A2h]	;@5EF0C
	mov	ah, 0	;@5EF10
	cmp	word ptr es:[si+2], ax	;@5EF12
	jne	@@40	;@5EF16
	mov	ax, si	;@5EF18
	jmp	short @@41	;@5EF1A
@@40:	push	si	;@5EF1C
	mov	al, byte ptr [bp-1]	;@5EF1D
	push	ax	;@5EF20
	call	RETYPE_EXPR_TREE	;@5EF21
@@41:	pop	si	;@5EF24
	mov	sp, bp	;@5EF25
	pop	bp	;@5EF27
	retf	2	;@5EF28
L5EF2B:	push	bp	;@5EF2B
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
	push	bp	;@5EF60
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
	je	@@4	;@5EF7A
	push	di	;@5EF7C
	call	HOIST_LVALUE_ADDR_TO_TEMP	;@5EF7D
	mov	es, word ptr ds:[83A2h]	;@5EF80
	mov	word ptr es:[si+0Ah], ax	;@5EF84
	jmp	short @@5	;@5EF88
@@4:	push	di	;@5EF8A
	call	COPY_TREE_SKIP_POSTINC	;@5EF8B
	mov	es, word ptr ds:[83A2h]	;@5EF8E
	mov	word ptr es:[si+0Ah], ax	;@5EF92
	push	di	;@5EF96
	call	COPY_TREE_SKIP_ASSIGNS	;@5EF97
	mov	di, ax	;@5EF9A
@@5:	mov	ax, 12h	;@5EF9C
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
	push	bp	;@5EFB8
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
	je	@@6	;@5EFD5
	push	di	;@5EFD7
	call	HOIST_LVALUE_ADDR_TO_TEMP	;@5EFD8
	mov	word ptr [bp-4], ax	;@5EFDB
	jmp	short @@7	;@5EFDE
@@6:	push	di	;@5EFE0
	call	COPY_TREE_SKIP_POSTINC	;@5EFE1
	mov	word ptr [bp-4], ax	;@5EFE4
	push	di	;@5EFE7
	call	COPY_TREE_SKIP_ASSIGNS	;@5EFE8
	mov	es, word ptr ds:[83A2h]	;@5EFEB
	mov	word ptr es:[si+0Ah], ax	;@5EFEF
@@7:	mov	ax, 29h	;@5EFF3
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
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@5F179
	mov	si, ax	;@5F17E
	push	word ptr ds:[83A2h]	;@5F180
	push	si	;@5F184
	push	word ptr ds:[83A2h]	;@5F185
	push	word ptr [bp+4]	;@5F189
	mov	cx, 14h	;@5F18C
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@5F18F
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
	push	bp	;@5F26D
	mov	bp, sp	;@5F26E
	push	si	;@5F270
	mov	si, word ptr [bp+6]	;@5F271
	jmp	short @@7	;@5F274
@@4:	mov	es, word ptr ds:[83A2h]	;@5F276
	mov	bx, word ptr es:[si]	;@5F27A
	dec	bx	;@5F27D
	cmp	bx, 35h	;@5F27E
	ja	@@5	;@5F281
	shl	bx, 1	;@5F283
	jmp	word ptr cs:[bx+0E92h]	;@5F285
	db	0EBh, 2Fh, 0B8h, 1, 0, 0EBh, 2Ch, 0EBh, 1Ch	;@5F28A
@@5:	mov	es, word ptr ds:[83A2h]	;@5F293
	cmp	word ptr es:[si+0Ch], 0	;@5F297
	je	@@6	;@5F29C
	push	word ptr es:[si+0Ch]	;@5F29E
	call	dword ptr ds:[8304h]	;@5F2A2
	or	ax, ax	;@5F2A6
	je	@@6	;@5F2A8
	mov	ax, 1	;@5F2AA
	jmp	short @@8	;@5F2AD
@@6:	mov	es, word ptr ds:[83A2h]	;@5F2AF
	mov	si, word ptr es:[si+0Ah]	;@5F2B3
@@7:	or	si, si	;@5F2B7
	jne	@@4	;@5F2B9
	xor	ax, ax	;@5F2BB
@@8:	pop	si	;@5F2BD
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
L5F32E:	push	bp	;@5F32E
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
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@5F3A6
	mov	es, word ptr ds:[83A2h]	;@5F3AB
	mov	word ptr es:[si+0Ah], ax	;@5F3AF
@@5:	pop	di	;@5F3B3
	pop	si	;@5F3B4
	pop	bp	;@5F3B5
	retf	6	;@5F3B6
O133	ends
	end
