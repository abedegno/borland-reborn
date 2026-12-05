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
	jmp	@@11	;@57E97
@@1:	shl	bx, 1	;@57E9A
	jmp	word ptr cs:[bx+0F7Ah]	;@57E9C
	xor	ax, ax	;@57EA1
	push	ax	;@57EA3
	push	ax	;@57EA4
	push	ax	;@57EA5
	push	ax	;@57EA6
	mov	ax, 2	;@57EA7
	push	ax	;@57EAA
	call	STEVALN	;@57EAB
	mov	si, ax	;@57EAE
	cmp	word ptr ds:[847Ch], 4	;@57EB0
	je	@@2	;@57EB5
	push	ds	;@57EB7
	mov	ax, 35EFh	;@57EB8
	push	ax	;@57EBB
	mov	ax, 0E5h	;@57EBC
	push	ax	;@57EBF
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@57EC0
	add	sp, 6	;@57EC5
	xor	ax, ax	;@57EC8
	jmp	@@17	;@57ECA
@@2:	cmp	byte ptr ds:[7A19h], 0	;@57ECD
	je	@@3	;@57ED2
	mov	byte ptr ds:[7A19h], 0	;@57ED4
	mov	ax, word ptr ds:[847Ch]	;@57ED9
	jmp	short @@4	;@57EDC
@@3:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@57EDE
@@4:	jmp	@@11	;@57EE3
	xor	ax, ax	;@57EE6
	push	ax	;@57EE8
	push	ax	;@57EE9
	mov	ax, 2	;@57EEA
	push	ax	;@57EED
	xor	ax, ax	;@57EEE
	push	ax	;@57EF0
	mov	ax, 2	;@57EF1
	push	ax	;@57EF4
	call	STEVALN	;@57EF5
	mov	si, ax	;@57EF8
	cmp	word ptr ds:[847Ch], 8	;@57EFA
	jne	@@5	;@57EFF
	jmp	@@11	;@57F01
@@5:	cmp	word ptr ds:[847Ch], 7	;@57F04
	jne	@@6	;@57F09
	jmp	@@11	;@57F0B
@@6:	xor	ax, ax	;@57F0E
	xor	dx, dx	;@57F10
	push	ax	;@57F12
	push	dx	;@57F13
	mov	ax, 2Bh	;@57F14
	push	ax	;@57F17
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@57F18
	add	sp, 6	;@57F1D
	xor	ax, ax	;@57F20
	jmp	@@17	;@57F22
	xor	ax, ax	;@57F25
	push	ax	;@57F27
	push	ax	;@57F28
	mov	ax, 2	;@57F29
	push	ax	;@57F2C
	xor	ax, ax	;@57F2D
	push	ax	;@57F2F
	mov	ax, 2	;@57F30
	push	ax	;@57F33
	call	STEVALN	;@57F34
	mov	si, ax	;@57F37
	cmp	word ptr ds:[847Ch], 8	;@57F39
	jne	@@7	;@57F3E
	jmp	@@11	;@57F40
@@7:	cmp	word ptr ds:[847Ch], 6	;@57F43
	jne	@@8	;@57F48
	jmp	@@11	;@57F4A
@@8:	xor	ax, ax	;@57F4D
	xor	dx, dx	;@57F4F
	push	ax	;@57F51
	push	dx	;@57F52
	mov	ax, 28h	;@57F53
	push	ax	;@57F56
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@57F57
	add	sp, 6	;@57F5C
	xor	ax, ax	;@57F5F
	jmp	@@17	;@57F61
	mov	byte ptr ds:[79ECh], 1	;@57F64
	cmp	byte ptr ds:[7A19h], 0	;@57F69
	je	@@9	;@57F6E
	mov	byte ptr ds:[7A19h], 0	;@57F70
	mov	ax, word ptr ds:[847Ch]	;@57F75
	jmp	short @@10	;@57F78
@@9:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@57F7A
@@10:	xor	ax, ax	;@57F7F
	push	ax	;@57F81
	push	ax	;@57F82
	mov	ax, 4	;@57F83
	push	ax	;@57F86
	xor	ax, ax	;@57F87
	push	ax	;@57F89
	mov	ax, 2	;@57F8A
	push	ax	;@57F8D
	call	STEVALN	;@57F8E
	mov	si, ax	;@57F91
	mov	byte ptr ds:[79ECh], 0	;@57F93
	cmp	word ptr ds:[847Ch], 0Ah	;@57F98
	je	@@11	;@57F9D
	mov	ax, 2Bh	;@57F9F
	push	ax	;@57FA2
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@57FA3
	inc	sp	;@57FA8
	inc	sp	;@57FA9
	mov	word ptr ds:[8487h], 0	;@57FAA
	mov	word ptr ds:[8485h], 0	;@57FB0
	xor	ax, ax	;@57FB6
	jmp	@@17	;@57FB8
	xor	ax, ax	;@57FBB
	push	ax	;@57FBD
	push	ax	;@57FBE
	mov	ax, 3	;@57FBF
	push	ax	;@57FC2
	xor	ax, ax	;@57FC3
	push	ax	;@57FC5
	mov	ax, 2	;@57FC6
	push	ax	;@57FC9
	call	STEVALN	;@57FCA
	mov	si, ax	;@57FCD
	cmp	word ptr ds:[847Ch], 21h	;@57FCF
	je	@@11	;@57FD4
	mov	ax, 1Bh	;@57FD6
	push	ax	;@57FD9
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@57FDA
	inc	sp	;@57FDF
	inc	sp	;@57FE0
	mov	word ptr ds:[8487h], 0	;@57FE1
	mov	word ptr ds:[8485h], 0	;@57FE7
	jmp	short @@16	;@57FED
@@11:	push	si	;@57FEF
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@57FF0
	mov	si, ax	;@57FF5
	mov	es, word ptr ds:[83A2h]	;@57FF7
	cmp	word ptr es:[si+2], 0	;@57FFB
	jne	@@12	;@58000
	jmp	short @@14	;@58002
@@12:	mov	es, word ptr ds:[83A2h]	;@58004
	cmp	word ptr es:[si], 2	;@58008
	jne	@@13	;@5800C
	mov	ax, word ptr es:[si+0Ch]	;@5800E
	mov	dx, word ptr es:[si+0Ah]	;@58012
	mov	word ptr ds:[8487h], ax	;@58016
	mov	word ptr ds:[8485h], dx	;@58019
	jmp	short @@15	;@5801D
@@13:	mov	ax, 0F1h	;@5801F
	push	ax	;@58022
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@58023
	inc	sp	;@58028
	inc	sp	;@58029
@@14:	mov	word ptr ds:[8487h], 0	;@5802A
	mov	word ptr ds:[8485h], 0	;@58030
@@15:	cmp	word ptr [bp-2], 0	;@58036
	je	@@16	;@5803A
	call	dword ptr ds:[82E4h]	;@5803C
@@16:	mov	ax, 1	;@58040
@@17:	pop	si	;@58043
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
	db	0E8h, 0B9h, 0Bh	; call L58C7C	;@580C0
	jmp	short @@3	;@580C3
@@2:	push	di	;@580C5
	nop	;@580C6
	push	cs	;@580C7
	db	0E8h, 4Bh, 0Dh	; call L58E16	;@580C8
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
	db	0E8h, 0FBh, 0Dh	; call L58F12	;@58114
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
	db	0E8h, 0ABh, 0Dh	; call L58F12	;@58164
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
	db	0E8h, 9Ch, 8	; call STCVT5	;@581AF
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
	db	0E8h, 7Bh, 8	; call STCVT6	;@58229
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
	db	0E9h, 6Eh, 2	; jmp @@26	;@58260
@@1:	mov	es, word ptr ds:[83A2h]	;@58263
	mov	ax, word ptr es:[si+8]	;@58267
	mov	word ptr [bp-2], ax	;@5826B
	cmp	ax, word ptr [bp+6]	;@5826E
	jne	@@2	;@58271
	mov	ax, si	;@58273
	db	0E9h, 59h, 2	; jmp @@26	;@58275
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
	db	0E9h, 73h, 1	; jmp @@16	;@582A3
@@3:	shl	bx, 1	;@582A6
	jmp	word ptr cs:[bx+1423h]	;@582A8
	db	0E9h, 18h, 2	; jmp @@25	;@582AD
	db	0E8h, 1Bh, 3	; call REPORT_INCOMPATIBLE_TYPE	;@582B0
	mov	ax, si	;@582B3
	db	0E9h, 19h, 2	; jmp @@26	;@582B5
	push	si	;@582B8
	db	9Ah, 25h, 0, 10h, 4	; lcall 0x410, 0x25	;@582B9
	mov	si, ax	;@582BE
	mov	es, word ptr ds:[83A2h]	;@582C0
	mov	ax, word ptr es:[si+2]	;@582C4
	mov	word ptr [bp-4], ax	;@582C8
	mov	ax, word ptr es:[si+8]	;@582CB
	mov	word ptr [bp-2], ax	;@582CF
	cmp	word ptr es:[si], 2	;@582D2
	jne	@@5	;@582D6
	mov	ax, word ptr es:[si+0Ah]	;@582D8
	or	ax, word ptr es:[si+0Ch]	;@582DC
	jne	@@5	;@582E0
	cmp	word ptr [bp-4], 0Dh	;@582E2
	jne	@@4	;@582E6
	cmp	di, 0Fh	;@582E8
	je	@@5	;@582EB
	cmp	di, 10h	;@582ED
	je	@@5	;@582F0
@@4:	mov	es, word ptr ds:[83A2h]	;@582F2
	mov	ax, word ptr [bp+6]	;@582F6
	mov	word ptr es:[si+8], ax	;@582F9
	mov	word ptr es:[si+2], di	;@582FD
	mov	ax, si	;@58301
	db	0E9h, 0CBh, 1	; jmp @@26	;@58303
@@5:	mov	bx, word ptr [bp-4]	;@58306
	test	byte ptr [bx+9EAh], 1	;@58309
	je	@@8	;@5830E
	cmp	di, 0Fh	;@58310
	je	@@7	;@58313
	cmp	word ptr [bp-4], 7	;@58315
	je	@@6	;@58319
	cmp	word ptr [bp-4], 8	;@5831B
	jne	@@7	;@5831F
@@6:	mov	ax, 5Eh	;@58321
	push	ax	;@58324
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@58325
	db	0E9h, 0ADh, 0	; jmp @@14	;@5832A
@@7:	mov	ax, 177h	;@5832D
	push	ax	;@58330
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@58331
	inc	sp	;@58336
	inc	sp	;@58337
	db	0E9h, 0A1h, 0	; jmp @@15	;@58338
@@8:	mov	bx, word ptr [bp-4]	;@5833B
	test	byte ptr [bx+9EAh], 14h	;@5833E
	jne	@@9	;@58343
	db	0E9h, 94h, 0	; jmp @@15	;@58345
@@9:	mov	bx, word ptr [bp-2]	;@58348
	mov	es, word ptr ds:[65B6h]	;@5834B
	mov	al, byte ptr es:[bx+7]	;@5834F
	cbw	;@58353
	mov	word ptr [bp-6], ax	;@58354
	mov	bx, word ptr [bp+6]	;@58357
	mov	al, byte ptr es:[bx+7]	;@5835A
	cbw	;@5835E
	mov	word ptr [bp-0Ah], ax	;@5835F
	mov	ax, word ptr [bp-6]	;@58362
	and	ax, 1	;@58365
	mov	word ptr [bp-8], ax	;@58368
	mov	ax, word ptr [bp-0Ah]	;@5836B
	and	ax, 1	;@5836E
	mov	word ptr [bp-0Ch], ax	;@58371
	db	81h, 66h, 0FAh, 2, 0	; and word ptr [bp-6], 2	;@58374
	db	81h, 66h, 0F6h, 2, 0	; and word ptr [bp-0Ah], 2	;@58379
	mov	ax, word ptr [bp-0Ah]	;@5837E
	cmp	ax, word ptr [bp-6]	;@58381
	jl	@@10	;@58384
	mov	ax, word ptr [bp-0Ch]	;@58386
	cmp	ax, word ptr [bp-8]	;@58389
	jge	@@11	;@5838C
@@10:	jmp	short @@12	;@5838E
@@11:	push	word ptr [bp-2]	;@58390
	push	word ptr [bp+6]	;@58393
	mov	ax, 1	;@58396
	push	ax	;@58399
	call	POINTER_TARGETS_COMPATIBLE	;@5839A
	or	ax, ax	;@5839D
	jne	@@15	;@5839F
	mov	bx, word ptr [bp-2]	;@583A1
	mov	es, word ptr ds:[65B6h]	;@583A4
	mov	bx, word ptr es:[bx+3]	;@583A8
	cmp	byte ptr es:[bx], 2	;@583AC
	ja	@@12	;@583B0
	mov	bx, word ptr [bp+6]	;@583B2
	mov	bx, word ptr es:[bx+3]	;@583B5
	cmp	byte ptr es:[bx], 2	;@583B9
	ja	@@12	;@583BD
	push	word ptr [bp-2]	;@583BF
	push	word ptr [bp+6]	;@583C2
	call	POINTER_KIND_COMPATIBLE	;@583C5
	or	ax, ax	;@583C8
	je	@@12	;@583CA
	mov	ax, 17Bh	;@583CC
	jmp	short @@13	;@583CF
@@12:	mov	ax, 175h	;@583D1
@@13:	push	ax	;@583D4
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@583D5
@@14:	inc	sp	;@583DA
	inc	sp	;@583DB
@@15:	mov	es, word ptr ds:[83A2h]	;@583DC
	cmp	word ptr es:[si], 32h	;@583E0
	jne	@@16	;@583E4
	cmp	word ptr [bp-4], di	;@583E6
	jne	@@16	;@583E9
	mov	bx, word ptr [bp-2]	;@583EB
	mov	es, word ptr ds:[65B6h]	;@583EE
	push	word ptr es:[bx+3]	;@583F2
	mov	bx, word ptr [bp+6]	;@583F6
	push	word ptr es:[bx+3]	;@583F9
	mov	al, 1	;@583FD
	push	ax	;@583FF
	db	9Ah, 66h, 0, 40h, 4	; lcall 0x440, 0x66	;@58400
	or	ax, ax	;@58405
	je	@@16	;@58407
	mov	es, word ptr ds:[83A2h]	;@58409
	mov	ax, word ptr [bp+6]	;@5840D
	mov	word ptr es:[si+8], ax	;@58410
	mov	ax, si	;@58414
	jmp	@@26	;@58416
@@16:	mov	bx, word ptr [bp-4]	;@58419
	sub	bx, 7	;@5841C
	cmp	bx, 0Ch	;@5841F
	jbe	@@17	;@58422
	jmp	@@25	;@58424
@@17:	shl	bx, 1	;@58427
	jmp	word ptr cs:[bx+1409h]	;@58429
	cmp	di, 5	;@5842E
	je	@@18	;@58431
	cmp	di, 6	;@58433
	je	@@18	;@58436
	jmp	@@25	;@58438
@@18:	mov	ax, 170h	;@5843B
	push	ax	;@5843E
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5843F
	inc	sp	;@58444
	inc	sp	;@58445
	jmp	@@25	;@58446
	test	byte ptr [di+9EAh], 2	;@58449
	je	@@19	;@5844E
	call	REPORT_INCOMPATIBLE_TYPE	;@58450
@@19:	test	byte ptr [di+9EAh], 1	;@58453
	je	@@25	;@58458
	cmp	word ptr [bp-4], 0Fh	;@5845A
	jne	@@22	;@5845E
	cmp	di, 7	;@58460
	je	@@20	;@58463
	cmp	di, 8	;@58465
	jne	@@21	;@58468
@@20:	mov	ax, 177h	;@5846A
	push	ax	;@5846D
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5846E
	inc	sp	;@58473
	inc	sp	;@58474
	jmp	short @@25	;@58475
@@21:	mov	ax, 5Eh	;@58477
	push	ax	;@5847A
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5847B
	inc	sp	;@58480
	inc	sp	;@58481
	jmp	short @@25	;@58482
@@22:	cmp	di, 7	;@58484
	je	@@23	;@58487
	cmp	di, 8	;@58489
	jne	@@24	;@5848C
@@23:	mov	ax, 5Eh	;@5848E
	push	ax	;@58491
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@58492
	inc	sp	;@58497
	inc	sp	;@58498
	jmp	short @@25	;@58499
@@24:	mov	ax, 177h	;@5849B
	push	ax	;@5849E
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5849F
	inc	sp	;@584A4
	inc	sp	;@584A5
	jmp	short @@25	;@584A6
	test	byte ptr [di+9EAh], 14h	;@584A8
	je	@@25	;@584AD
	call	REPORT_INCOMPATIBLE_TYPE	;@584AF
	jmp	short @@25	;@584B2
	mov	ax, 14h	;@584B4
	push	ax	;@584B7
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@584B8
	inc	sp	;@584BD
	inc	sp	;@584BE
	jmp	short @@25	;@584BF
	call	REPORT_INCOMPATIBLE_TYPE	;@584C1
	mov	ax, si	;@584C4
	jmp	short @@26	;@584C6
@@25:	push	si	;@584C8
	push	word ptr [bp+6]	;@584C9
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@584CC
@@26:	pop	di	;@584D1
	pop	si	;@584D2
	mov	sp, bp	;@584D3
	pop	bp	;@584D5
	retf	4	;@584D6
	db	5Eh, 13h, 5Eh, 13h, 0D8h, 13h, 0D8h, 13h, 0F8h, 13h, 0E4h, 13h	;@584D9
	db	79h, 13h, 79h, 13h, 79h, 13h, 79h, 13h, 0F8h, 13h, 0F8h, 13h, 0F1h
	db	13h
	db	0DDh, 11h, 0E8h, 11h, 0E8h, 11h, 0E8h, 11h, 0E8h, 11h, 0E0h, 11h	;@584F3
	db	0E0h, 11h, 0E0h, 11h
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
	ja	@@4	;@58572
	shl	bx, 1	;@58574
	jmp	word ptr cs:[bx+14F6h]	;@58576
	mov	es, word ptr ds:[65B6h]	;@5857B
	cmp	byte ptr es:[si], 0Eh	;@5857F
	jne	@@1	;@58583
	mov	ax, 1	;@58585
	jmp	short @@5	;@58588
@@1:	jmp	short @@4	;@5858A
	mov	ax, 1	;@5858C
	jmp	short @@5	;@5858F
	mov	es, word ptr ds:[65B6h]	;@58591
	cmp	byte ptr es:[si], 10h	;@58595
	jne	@@2	;@58599
	jmp	short @@4	;@5859B
@@2:	mov	ax, 1	;@5859D
	jmp	short @@5	;@585A0
	mov	es, word ptr ds:[65B6h]	;@585A2
	cmp	byte ptr es:[si], 0Dh	;@585A6
	jne	@@3	;@585AA
	mov	al, byte ptr es:[si+8]	;@585AC
	cmp	al, byte ptr es:[di+8]	;@585B0
	jne	@@3	;@585B4
	mov	ax, 1	;@585B6
	jmp	short @@5	;@585B9
@@3:	jmp	short @@4	;@585BB
@@4:	xor	ax, ax	;@585BD
@@5:	pop	di	;@585BF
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
	jmp	@@11	;@58B45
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
	jmp	@@12	;@58B74
@@3:	mov	bx, word ptr [bp-2]	;@58B77
	dec	bx	;@58B7A
	cmp	bx, 14h	;@58B7B
	jbe	@@4	;@58B7E
	jmp	@@11	;@58B80
@@4:	shl	bx, 1	;@58B83
	jmp	word ptr cs:[bx+1B82h]	;@58B85
	mov	al, byte ptr [si+9EAh]	;@58B8A
	mov	ah, 0	;@58B8E
	test	ax, 14h	;@58B90
	jne	@@6	;@58B93
	cmp	byte ptr ds:[1796h], 0	;@58B95
	je	@@5	;@58B9A
	cmp	si, 8	;@58B9C
	jg	@@5	;@58B9F
	jmp	@@11	;@58BA1
@@5:	xor	ax, ax	;@58BA4
	jmp	@@12	;@58BA6
@@6:	cmp	word ptr [bp-2], 0Eh	;@58BA9
	jne	@@7	;@58BAD
	cmp	si, 0Dh	;@58BAF
	jne	@@7	;@58BB2
	xor	ax, ax	;@58BB4
	jmp	@@12	;@58BB6
@@7:	cmp	word ptr [bp-2], 0Dh	;@58BB9
	jne	@@8	;@58BBD
	cmp	si, 0Eh	;@58BBF
	jne	@@8	;@58BC2
	xor	ax, ax	;@58BC4
	jmp	@@12	;@58BC6
@@8:	mov	bx, word ptr [bp+4]	;@58BC9
	mov	es, word ptr ds:[65B6h]	;@58BCC
	mov	bx, word ptr es:[bx+3]	;@58BD0
	cmp	byte ptr es:[bx], 12h	;@58BD4
	jne	@@11	;@58BD8
	mov	bx, word ptr [bp+4]	;@58BDA
	push	word ptr es:[bx+3]	;@58BDD
	mov	es, word ptr ds:[83A2h]	;@58BE1
	mov	bx, word ptr es:[di+8]	;@58BE5
	mov	es, word ptr ds:[65B6h]	;@58BE9
	push	word ptr es:[bx+3]	;@58BED
	mov	al, 3	;@58BF1
	push	ax	;@58BF3
	db	9Ah, 66h, 0, 40h, 4	; lcall 0x440, 0x66	;@58BF4
	or	ax, ax	;@58BF9
	jne	@@11	;@58BFB
	xor	ax, ax	;@58BFD
	jmp	short @@12	;@58BFF
	mov	es, word ptr ds:[83A2h]	;@58C01
	cmp	word ptr es:[di], 2	;@58C05
	jne	@@9	;@58C09
	mov	ax, word ptr es:[di+0Ah]	;@58C0B
	or	ax, word ptr es:[di+0Ch]	;@58C0F
	jne	@@9	;@58C13
	test	byte ptr [si+9EAh], 14h	;@58C15
	je	@@9	;@58C1A
	jmp	short @@11	;@58C1C
@@9:	cmp	byte ptr ds:[1796h], 0	;@58C1E
	je	@@10	;@58C23
	cmp	word ptr [bp-2], 8	;@58C25
	jg	@@10	;@58C29
	test	byte ptr [si+9EAh], 14h	;@58C2B
	je	@@10	;@58C30
	jmp	short @@11	;@58C32
@@10:	cmp	si, 0Bh	;@58C34
	jle	@@11	;@58C37
	cmp	si, 15h	;@58C39
	je	@@11	;@58C3C
	xor	ax, ax	;@58C3E
	jmp	short @@12	;@58C40
	xor	ax, ax	;@58C42
	jmp	short @@12	;@58C44
@@11:	mov	ax, 1	;@58C46
@@12:	pop	di	;@58C49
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
	db	0E9h, 0C7h, 0Bh	; jmp @@91	;@58F2D
@@1:	or	di, di	;@58F30
	je	@@2	;@58F32
	mov	es, word ptr ds:[83A2h]	;@58F34
	cmp	word ptr es:[di+2], 0	;@58F38
	jne	@@2	;@58F3D
	mov	ax, di	;@58F3F
	db	0E9h, 0B3h, 0Bh	; jmp @@91	;@58F41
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
	db	0E9h, 68h, 0Bh	; jmp @@91	;@58F8C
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
	db	0E9h, 29h, 0Bh	; jmp @@91	;@58FCB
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
	db	0E9h, 0EDh, 0Ah	; jmp @@91	;@59007
@@14:	mov	bx, word ptr [bp+0Ah]	;@5900A
	sub	bx, 8	;@5900D
	cmp	bx, 2Ah	;@59010
	jbe	@@15	;@59013
	db	0E9h, 27h, 9	; jmp @@72	;@59015
@@15:	shl	bx, 1	;@59018
	jmp	word ptr cs:[bx+2A2Fh]	;@5901A
	mov	es, word ptr ds:[83A2h]	;@5901F
	mov	bx, word ptr es:[si+2]	;@59023
	mov	al, byte ptr [bx+9EAh]	;@59027
	mov	ah, 0	;@5902B
	test	ax, 14h	;@5902D
	jne	@@16	;@59030
	mov	ax, 12h	;@59032
	push	ax	;@59035
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@59036
	inc	sp	;@5903B
	inc	sp	;@5903C
	push	cs	;@5903D
	call	L58C7C	;@5903E
	db	0E9h, 0B3h, 0Ah	; jmp @@91	;@59041
@@16:	mov	es, word ptr ds:[83A2h]	;@59044
	mov	ax, word ptr es:[si+8]	;@59048
	mov	word ptr [bp-6], ax	;@5904C
	mov	bx, word ptr [bp-6]	;@5904F
	mov	es, word ptr ds:[65B6h]	;@59052
	cmp	word ptr es:[bx+5], 0	;@59056
	je	@@17	;@5905B
	push	si	;@5905D
	nop	;@5905E
	push	cs	;@5905F
	db	0E8h, 5Ch, 0Eh	; call L59EBF	;@59060
	mov	si, ax	;@59063
	mov	es, word ptr ds:[83A2h]	;@59065
	mov	ax, word ptr es:[si+8]	;@59069
	mov	word ptr [bp-6], ax	;@5906D
@@17:	mov	bx, word ptr [bp-6]	;@59070
	mov	es, word ptr ds:[65B6h]	;@59073
	mov	ax, word ptr es:[bx+3]	;@59077
	mov	word ptr [bp-4], ax	;@5907B
	mov	bx, word ptr [bp-4]	;@5907E
	cmp	byte ptr es:[bx], 0Ch	;@59081
	jne	@@18	;@59085
	mov	ax, 14h	;@59087
	push	ax	;@5908A
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5908B
	inc	sp	;@59090
	inc	sp	;@59091
	push	cs	;@59092
	call	L58C7C	;@59093
	db	0E9h, 5Eh, 0Ah	; jmp @@91	;@59096
@@18:	mov	es, word ptr ds:[65B6h]	;@59099
	mov	bx, word ptr [bp-4]	;@5909D
	cmp	byte ptr es:[bx], 11h	;@590A0
	jne	@@19	;@590A4
	mov	ax, 31h	;@590A6
	push	ax	;@590A9
	push	word ptr [bp-4]	;@590AA
	push	si	;@590AD
	xor	ax, ax	;@590AE
	push	ax	;@590B0
	call	dword ptr ds:[82D4h]	;@590B1
	mov	si, ax	;@590B5
	mov	bx, word ptr [bp-6]	;@590B7
	mov	es, word ptr ds:[65B6h]	;@590BA
	mov	al, byte ptr es:[bx+7]	;@590BE
	cbw	;@590C2
	mov	es, word ptr ds:[83A2h]	;@590C3
	mov	word ptr es:[si+4], ax	;@590C7
	mov	ax, 32h	;@590CB
	push	ax	;@590CE
	mov	bx, word ptr [bp-4]	;@590CF
	mov	es, word ptr ds:[65B6h]	;@590D2
	push	word ptr es:[bx+7]	;@590D6
	mov	bx, word ptr [bp-6]	;@590DA
	mov	al, byte ptr es:[bx]	;@590DD
	push	ax	;@590E0
	mov	al, byte ptr es:[bx+7]	;@590E1
	cbw	;@590E5
	push	ax	;@590E6
	push	word ptr es:[bx+5]	;@590E7
	mov	al, byte ptr es:[bx+8]	;@590EB
	cbw	;@590EF
	push	ax	;@590F0
	db	9Ah, 2Ah, 0, 40h, 4	; lcall 0x440, 0x2a	;@590F1
	push	ax	;@590F6
	push	si	;@590F7
	xor	ax, ax	;@590F8
	push	ax	;@590FA
	call	dword ptr ds:[82D4h]	;@590FB
	mov	word ptr [bp-2], ax	;@590FF
	db	0E9h, 0C8h, 0	; jmp @@22	;@59102
@@19:	mov	es, word ptr ds:[65B6h]	;@59105
	mov	bx, word ptr [bp-4]	;@59109
	cmp	byte ptr es:[bx], 12h	;@5910C
	jne	@@20	;@59110
	mov	ax, 31h	;@59112
	push	ax	;@59115
	push	word ptr [bp-4]	;@59116
	push	si	;@59119
	xor	ax, ax	;@5911A
	push	ax	;@5911C
	call	dword ptr ds:[82D4h]	;@5911D
	mov	si, ax	;@59121
	mov	bx, word ptr [bp-6]	;@59123
	mov	es, word ptr ds:[65B6h]	;@59126
	mov	al, byte ptr es:[bx+7]	;@5912A
	cbw	;@5912E
	mov	es, word ptr ds:[83A2h]	;@5912F
	mov	word ptr es:[si+4], ax	;@59133
	mov	ax, 32h	;@59137
	push	ax	;@5913A
	push	word ptr [bp-6]	;@5913B
	push	si	;@5913E
	xor	ax, ax	;@5913F
	push	ax	;@59141
	call	dword ptr ds:[82D4h]	;@59142
	mov	word ptr [bp-2], ax	;@59146
	db	0E9h, 81h, 0	; jmp @@22	;@59149
@@20:	mov	es, word ptr ds:[83A2h]	;@5914C
	cmp	word ptr es:[si], 32h	;@59150
	db	75h, 4Fh	; jne @@21	;@59154
	push	word ptr es:[si+0Ah]	;@59156
	db	9Ah, 3Eh, 0, 28h, 4	; lcall 0x428, 0x3e	;@5915A
	or	ax, ax	;@5915F
	db	74h, 42h	; je @@21	;@59161
	mov	es, word ptr ds:[83A2h]	;@59163
	mov	si, word ptr es:[si+0Ah]	;@59167
	mov	ax, word ptr [bp-4]	;@5916B
	mov	word ptr es:[si+8], ax	;@5916E
	mov	es, word ptr ds:[65B6h]	;@59172
	mov	bx, word ptr [bp-4]	;@59176
	mov	al, byte ptr es:[bx]	;@59179
	mov	ah, 0	;@5917C
	mov	es, word ptr ds:[83A2h]	;@5917E
	mov	word ptr es:[si+2], ax	;@59182
	db	26h, 81h, 64h, 4, 0FCh, 0FFh	; and word ptr es:[si+4], 0FFFCh	;@59186
	db	8Bh, 5Eh, 0FAh	; mov bx, word ptr [bp-6]	;@5918C
	mov	es, word ptr ds:[65B6h]	;@5918F
	mov	al, byte ptr es:[bx+7]	;@59193
	cbw	;@59197
	mov	es, word ptr ds:[83A2h]	;@59198
	or	word ptr es:[si+4], ax	;@5919C
	mov	ax, si	;@591A0
	jmp	@@91	;@591A2
@@21:	push	word ptr [bp+0Ah]	;@591A5
	push	word ptr [bp-4]	;@591A8
	push	si	;@591AB
	xor	ax, ax	;@591AC
	push	ax	;@591AE
	call	dword ptr ds:[82D4h]	;@591AF
	mov	word ptr [bp-2], ax	;@591B3
	mov	bx, word ptr [bp-6]	;@591B6
	mov	es, word ptr ds:[65B6h]	;@591B9
	mov	al, byte ptr es:[bx+7]	;@591BD
	cbw	;@591C1
	mov	bx, word ptr [bp-2]	;@591C2
	mov	es, word ptr ds:[83A2h]	;@591C5
	mov	word ptr es:[bx+4], ax	;@591C9
@@22:	jmp	@@90	;@591CD
	mov	es, word ptr ds:[83A2h]	;@591D0
	cmp	word ptr es:[si], 32h	;@591D4
	jne	@@24	;@591D8
	mov	bx, word ptr es:[si+8]	;@591DA
	mov	es, word ptr ds:[65B6h]	;@591DE
	mov	ax, word ptr es:[bx+3]	;@591E2
	mov	es, word ptr ds:[83A2h]	;@591E6
	mov	bx, word ptr es:[si+0Ah]	;@591EA
	cmp	ax, word ptr es:[bx+8]	;@591EE
	je	@@23	;@591F2
	mov	ax, word ptr es:[si+8]	;@591F4
	mov	word ptr [bp-4], ax	;@591F8
	mov	bx, word ptr es:[si+0Ah]	;@591FB
	push	word ptr es:[bx+8]	;@591FF
	mov	al, byte ptr es:[si+2]	;@59203
	push	ax	;@59207
	mov	bx, word ptr [bp-4]	;@59208
	mov	es, word ptr ds:[65B6h]	;@5920B
	mov	al, byte ptr es:[bx+7]	;@5920F
	cbw	;@59213
	push	ax	;@59214
	push	word ptr es:[bx+5]	;@59215
	mov	al, byte ptr es:[bx+8]	;@59219
	cbw	;@5921D
	push	ax	;@5921E
	db	9Ah, 2Ah, 0, 40h, 4	; lcall 0x440, 0x2a	;@5921F
	mov	es, word ptr ds:[83A2h]	;@59224
	mov	word ptr es:[si+8], ax	;@59228
	mov	ax, si	;@5922C
	jmp	@@91	;@5922E
@@23:	mov	ax, 162h	;@59231
	push	ax	;@59234
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@59235
	inc	sp	;@5923A
	inc	sp	;@5923B
	mov	ax, si	;@5923C
	jmp	@@91	;@5923E
@@24:	push	si	;@59241
	call	STBIN2	;@59242
	or	ax, ax	;@59245
	jne	@@25	;@59247
	mov	es, word ptr ds:[83A2h]	;@59249
	cmp	word ptr es:[si], 33h	;@5924D
	je	@@25	;@59251
	push	si	;@59253
	nop	;@59254
	push	cs	;@59255
	call	STBIN6	;@59256
	or	ax, ax	;@59259
	jne	@@26	;@5925B
@@25:	mov	ax, 0E7h	;@5925D
	push	ax	;@59260
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@59261
	inc	sp	;@59266
	inc	sp	;@59267
	push	cs	;@59268
	call	L58C7C	;@59269
	jmp	@@91	;@5926C
@@26:	mov	es, word ptr ds:[83A2h]	;@5926F
	cmp	word ptr es:[si], 31h	;@59273
	jne	@@27	;@59277
	mov	ax, word ptr es:[si+0Ah]	;@59279
	mov	word ptr [bp-2], ax	;@5927D
	mov	bx, word ptr [bp-2]	;@59280
	mov	ax, word ptr es:[bx+8]	;@59283
	mov	word ptr [bp-4], ax	;@59287
	push	word ptr es:[si+8]	;@5928A
	mov	al, byte ptr es:[bx+2]	;@5928E
	push	ax	;@59292
	mov	bx, word ptr [bp-4]	;@59293
	mov	es, word ptr ds:[65B6h]	;@59296
	mov	al, byte ptr es:[bx+7]	;@5929A
	cbw	;@5929E
	push	ax	;@5929F
	push	word ptr es:[bx+5]	;@592A0
	mov	al, byte ptr es:[bx+8]	;@592A4
	cbw	;@592A8
	push	ax	;@592A9
	db	9Ah, 2Ah, 0, 40h, 4	; lcall 0x440, 0x2a	;@592AA
	mov	word ptr [bp-4], ax	;@592AF
	mov	bx, word ptr [bp-2]	;@592B2
	mov	es, word ptr ds:[83A2h]	;@592B5
	mov	word ptr es:[bx+8], ax	;@592B9
	mov	es, word ptr ds:[65B6h]	;@592BD
	mov	bx, word ptr [bp-4]	;@592C1
	mov	al, byte ptr es:[bx]	;@592C4
	mov	ah, 0	;@592C7
	mov	bx, word ptr [bp-2]	;@592C9
	mov	es, word ptr ds:[83A2h]	;@592CC
	mov	word ptr es:[bx+2], ax	;@592D0
	jmp	@@90	;@592D4
@@27:	mov	es, word ptr ds:[83A2h]	;@592D7
	cmp	word ptr es:[si], 25h	;@592DB
	jne	@@28	;@592DF
	mov	ax, word ptr es:[si+0Ch]	;@592E1
	mov	word ptr [bp-0Ch], ax	;@592E5
	mov	ax, 32h	;@592E8
	push	ax	;@592EB
	mov	bx, word ptr [bp-0Ch]	;@592EC
	push	word ptr es:[bx+0Ah]	;@592EF
	xor	ax, ax	;@592F3
	push	ax	;@592F5
	push	cs	;@592F6
	call	L58F12	;@592F7
	mov	bx, word ptr [bp-0Ch]	;@592FA
	mov	es, word ptr ds:[83A2h]	;@592FD
	mov	word ptr es:[bx+0Ah], ax	;@59301
	mov	word ptr [bp-0Eh], ax	;@59305
	mov	ax, 32h	;@59308
	push	ax	;@5930B
	push	word ptr es:[bx+0Ch]	;@5930C
	xor	ax, ax	;@59310
	push	ax	;@59312
	push	cs	;@59313
	call	L58F12	;@59314
	mov	bx, word ptr [bp-0Ch]	;@59317
	mov	es, word ptr ds:[83A2h]	;@5931A
	mov	word ptr es:[bx+0Ch], ax	;@5931E
	mov	bx, word ptr [bp-0Eh]	;@59322
	mov	ax, word ptr es:[bx+2]	;@59325
	mov	bx, word ptr [bp-0Ch]	;@59329
	mov	word ptr es:[bx+2], ax	;@5932C
	mov	word ptr es:[si+2], ax	;@59330
	mov	bx, word ptr [bp-0Eh]	;@59334
	mov	ax, word ptr es:[bx+8]	;@59337
	mov	bx, word ptr [bp-0Ch]	;@5933B
	mov	word ptr es:[bx+8], ax	;@5933E
	mov	word ptr es:[si+8], ax	;@59342
	mov	ax, si	;@59346
	jmp	@@91	;@59348
@@28:	mov	es, word ptr ds:[83A2h]	;@5934B
	cmp	word ptr es:[si], 1	;@5934F
	je	@@29	;@59353
	cmp	word ptr es:[si], 5	;@59355
	jne	@@30	;@59359
@@29:	mov	es, word ptr ds:[83A2h]	;@5935B
	mov	bx, word ptr es:[si+0Ah]	;@5935F
	mov	es, word ptr ds:[65DEh]	;@59363
	or	word ptr es:[bx+6], 100h	;@59367
@@30:	mov	es, word ptr ds:[83A2h]	;@5936D
	push	word ptr es:[si+8]	;@59371
	push	si	;@59375
	xor	ax, ax	;@59376
	push	ax	;@59378
	call	dword ptr ds:[8374h]	;@59379
	jmp	@@91	;@5937D
	push	si	;@59380
	call	STCVT6	;@59381
	mov	si, ax	;@59384
	mov	ax, 30h	;@59386
	push	ax	;@59389
	push	word ptr ds:[79FEh]	;@5938A
	push	si	;@5938E
	xor	ax, ax	;@5938F
	push	ax	;@59391
	call	dword ptr ds:[82D4h]	;@59392
	jmp	@@91	;@59396
	push	si	;@59399
	call	STCVT6	;@5939A
	mov	si, ax	;@5939D
	push	word ptr [bp+0Ah]	;@5939F
	mov	es, word ptr ds:[83A2h]	;@593A2
	push	word ptr es:[si+8]	;@593A6
	push	si	;@593AA
	xor	ax, ax	;@593AB
	push	ax	;@593AD
	call	dword ptr ds:[82D4h]	;@593AE
	jmp	@@91	;@593B2
	mov	es, word ptr ds:[83A2h]	;@593B5
	mov	bx, word ptr es:[si+2]	;@593B9
	test	byte ptr [bx+9EAh], 14h	;@593BD
	je	@@31	;@593C2
	push	si	;@593C4
	call	STCVT5	;@593C5
	jmp	short @@32	;@593C8
@@31:	push	word ptr ds:[79FEh]	;@593CA
	xor	ax, ax	;@593CE
	mov	dx, 1	;@593D0
	push	ax	;@593D3
	push	dx	;@593D4
	call	dword ptr ds:[82D0h]	;@593D5
	push	ax	;@593D9
	mov	es, word ptr ds:[83A2h]	;@593DA
	push	word ptr es:[si+8]	;@593DE
	push	cs	;@593E2
	call	L58249	;@593E3
@@32:	mov	word ptr [bp-2], ax	;@593E6
	push	word ptr [bp+0Ah]	;@593E9
	mov	es, word ptr ds:[83A2h]	;@593EC
	push	word ptr es:[si+8]	;@593F0
	push	si	;@593F4
	push	word ptr [bp-2]	;@593F5
	call	dword ptr ds:[82D4h]	;@593F8
	jmp	@@91	;@593FC
	mov	es, word ptr ds:[83A2h]	;@593FF
	mov	bx, word ptr es:[si+2]	;@59403
	test	byte ptr [bx+9EAh], 14h	;@59407
	jne	@@33	;@5940C
	jmp	@@47	;@5940E
@@33:	mov	ax, word ptr es:[si+8]	;@59411
	mov	word ptr [bp-4], ax	;@59415
	cmp	word ptr es:[si+2], 0Eh	;@59418
	je	@@34	;@5941D
	jmp	@@40	;@5941F
@@34:	cmp	word ptr es:[di+2], 0Eh	;@59422
	je	@@35	;@59427
	cmp	word ptr es:[di+2], 0Fh	;@59429
	jne	@@36	;@5942E
@@35:	mov	ax, 52h	;@59430
	push	ax	;@59433
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@59434
	inc	sp	;@59439
	inc	sp	;@5943A
	push	cs	;@5943B
	call	L58C7C	;@5943C
	jmp	@@91	;@5943F
@@36:	mov	es, word ptr ds:[83A2h]	;@59442
	cmp	word ptr es:[di+2], 0Dh	;@59446
	je	@@37	;@5944B
	push	di	;@5944D
	push	si	;@5944E
	call	SCALE_INDEX	;@5944F
	mov	di, ax	;@59452
	jmp	short @@38	;@59454
@@37:	mov	bx, word ptr [bp-4]	;@59456
	mov	es, word ptr ds:[65B6h]	;@59459
	mov	bx, word ptr es:[bx+3]	;@5945D
	cmp	byte ptr es:[bx], 0Ch	;@59461
	je	@@38	;@59465
	mov	es, word ptr ds:[83A2h]	;@59467
	mov	bx, word ptr es:[di+8]	;@5946B
	mov	es, word ptr ds:[65B6h]	;@5946F
	mov	bx, word ptr es:[bx+3]	;@59473
	cmp	byte ptr es:[bx], 0Ch	;@59477
	je	@@38	;@5947B
	mov	bx, word ptr [bp-4]	;@5947D
	push	word ptr es:[bx+3]	;@59480
	mov	es, word ptr ds:[83A2h]	;@59484
	mov	bx, word ptr es:[di+8]	;@59488
	mov	es, word ptr ds:[65B6h]	;@5948C
	push	word ptr es:[bx+3]	;@59490
	mov	al, 0	;@59494
	push	ax	;@59496
	db	9Ah, 66h, 0, 40h, 4	; lcall 0x440, 0x66	;@59497
	or	ax, ax	;@5949C
	jne	@@38	;@5949E
	mov	ax, 13h	;@594A0
	push	ax	;@594A3
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@594A4
	inc	sp	;@594A9
	inc	sp	;@594AA
	push	cs	;@594AB
	call	L58C7C	;@594AC
	jmp	@@91	;@594AF
@@38:	mov	bx, word ptr [bp-4]	;@594B2
	mov	es, word ptr ds:[65B6h]	;@594B5
	mov	bx, word ptr es:[bx+3]	;@594B9
	cmp	byte ptr es:[bx], 0Ch	;@594BD
	jne	@@39	;@594C1
	mov	es, word ptr ds:[83A2h]	;@594C3
	mov	ax, word ptr es:[di+8]	;@594C7
	mov	word ptr [bp-4], ax	;@594CB
@@39:	mov	ax, 2Dh	;@594CE
	push	ax	;@594D1
	mov	bx, word ptr [bp-4]	;@594D2
	mov	es, word ptr ds:[65B6h]	;@594D5
	push	word ptr es:[bx+3]	;@594D9
	mov	al, 0Fh	;@594DD
	push	ax	;@594DF
	xor	ax, ax	;@594E0
	push	ax	;@594E2
	push	ax	;@594E3
	push	ax	;@594E4
	db	9Ah, 2Ah, 0, 40h, 4	; lcall 0x440, 0x2a	;@594E5
	push	ax	;@594EA
	push	si	;@594EB
	push	di	;@594EC
	call	dword ptr ds:[82D4h]	;@594ED
	jmp	@@91	;@594F1
@@40:	mov	es, word ptr ds:[83A2h]	;@594F4
	cmp	word ptr es:[di+2], 0Eh	;@594F8
	je	@@41	;@594FD
	jmp	@@45	;@594FF
@@41:	cmp	word ptr es:[si+2], 0Fh	;@59502
	jne	@@42	;@59507
	mov	ax, 52h	;@59509
	push	ax	;@5950C
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5950D
	inc	sp	;@59512
	inc	sp	;@59513
	push	cs	;@59514
	call	L58C7C	;@59515
	jmp	@@91	;@59518
@@42:	mov	bx, word ptr [bp-4]	;@5951B
	mov	es, word ptr ds:[65B6h]	;@5951E
	mov	bx, word ptr es:[bx+3]	;@59522
	cmp	byte ptr es:[bx], 0Ch	;@59526
	je	@@43	;@5952A
	mov	es, word ptr ds:[83A2h]	;@5952C
	mov	bx, word ptr es:[di+8]	;@59530
	mov	es, word ptr ds:[65B6h]	;@59534
	mov	bx, word ptr es:[bx+3]	;@59538
	cmp	byte ptr es:[bx], 0Ch	;@5953C
	je	@@43	;@59540
	mov	bx, word ptr [bp-4]	;@59542
	push	word ptr es:[bx+3]	;@59545
	mov	es, word ptr ds:[83A2h]	;@59549
	mov	bx, word ptr es:[di+8]	;@5954D
	mov	es, word ptr ds:[65B6h]	;@59551
	push	word ptr es:[bx+3]	;@59555
	mov	al, 0	;@59559
	push	ax	;@5955B
	db	9Ah, 66h, 0, 40h, 4	; lcall 0x440, 0x66	;@5955C
	or	ax, ax	;@59561
	jne	@@43	;@59563
	mov	ax, 13h	;@59565
	push	ax	;@59568
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@59569
	inc	sp	;@5956E
	inc	sp	;@5956F
	push	cs	;@59570
	call	L58C7C	;@59571
	jmp	@@91	;@59574
@@43:	mov	bx, word ptr [bp-4]	;@59577
	mov	es, word ptr ds:[65B6h]	;@5957A
	mov	bx, word ptr es:[bx+3]	;@5957E
	cmp	byte ptr es:[bx], 0Ch	;@59582
	jne	@@44	;@59586
	mov	es, word ptr ds:[83A2h]	;@59588
	mov	ax, word ptr es:[di+8]	;@5958C
	mov	word ptr [bp-4], ax	;@59590
@@44:	mov	ax, 2Dh	;@59593
	push	ax	;@59596
	mov	bx, word ptr [bp-4]	;@59597
	mov	es, word ptr ds:[65B6h]	;@5959A
	push	word ptr es:[bx+3]	;@5959E
	mov	al, 0Fh	;@595A2
	push	ax	;@595A4
	xor	ax, ax	;@595A5
	push	ax	;@595A7
	push	ax	;@595A8
	push	ax	;@595A9
	db	9Ah, 2Ah, 0, 40h, 4	; lcall 0x440, 0x2a	;@595AA
	push	ax	;@595AF
	push	di	;@595B0
	push	si	;@595B1
	call	dword ptr ds:[82D4h]	;@595B2
	jmp	@@91	;@595B6
@@45:	mov	es, word ptr ds:[83A2h]	;@595B9
	mov	bx, word ptr es:[di+2]	;@595BD
	test	byte ptr [bx+9EAh], 14h	;@595C1
	je	@@46	;@595C6
	mov	ax, 52h	;@595C8
	push	ax	;@595CB
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@595CC
	inc	sp	;@595D1
	inc	sp	;@595D2
	push	cs	;@595D3
	call	L58C7C	;@595D4
	jmp	@@91	;@595D7
@@46:	push	di	;@595DA
	push	si	;@595DB
	call	SCALE_INDEX	;@595DC
	mov	di, ax	;@595DF
	mov	ax, 8	;@595E1
	push	ax	;@595E4
	push	word ptr [bp-4]	;@595E5
	push	si	;@595E8
	push	di	;@595E9
	jmp	short @@50	;@595EA
@@47:	mov	es, word ptr ds:[83A2h]	;@595EC
	mov	bx, word ptr es:[di+2]	;@595F0
	test	byte ptr [bx+9EAh], 14h	;@595F4
	jne	@@48	;@595F9
	jmp	@@72	;@595FB
@@48:	cmp	word ptr es:[di+2], 0Eh	;@595FE
	jne	@@49	;@59603
	push	si	;@59605
	push	di	;@59606
	call	SCALE_INDEX	;@59607
	mov	si, ax	;@5960A
	mov	ax, 2Dh	;@5960C
	push	ax	;@5960F
	mov	es, word ptr ds:[83A2h]	;@59610
	mov	bx, word ptr es:[di+8]	;@59614
	mov	es, word ptr ds:[65B6h]	;@59618
	push	word ptr es:[bx+3]	;@5961C
	mov	al, 0Fh	;@59620
	push	ax	;@59622
	xor	ax, ax	;@59623
	push	ax	;@59625
	push	ax	;@59626
	push	ax	;@59627
	db	9Ah, 2Ah, 0, 40h, 4	; lcall 0x440, 0x2a	;@59628
	push	ax	;@5962D
	push	di	;@5962E
	push	si	;@5962F
	call	dword ptr ds:[82D4h]	;@59630
	jmp	@@91	;@59634
@@49:	push	si	;@59637
	push	di	;@59638
	call	SCALE_INDEX	;@59639
	mov	si, ax	;@5963C
	mov	ax, 8	;@5963E
	push	ax	;@59641
	mov	es, word ptr ds:[83A2h]	;@59642
	push	word ptr es:[di+8]	;@59646
	push	di	;@5964A
	push	si	;@5964B
@@50:	call	dword ptr ds:[82D4h]	;@5964C
	mov	word ptr [bp-2], ax	;@59650
	jmp	@@90	;@59653
	mov	es, word ptr ds:[83A2h]	;@59656
	mov	bx, word ptr es:[si+2]	;@5965A
	test	byte ptr [bx+9EAh], 14h	;@5965E
	je	@@52	;@59663
	mov	bx, word ptr es:[di+2]	;@59665
	test	byte ptr [bx+9EAh], 14h	;@59669
	je	@@51	;@5966E
	mov	ax, 52h	;@59670
	push	ax	;@59673
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@59674
	inc	sp	;@59679
	inc	sp	;@5967A
	push	cs	;@5967B
	call	L58C7C	;@5967C
	jmp	@@91	;@5967F
@@51:	push	di	;@59682
	push	si	;@59683
	call	SCALE_INDEX	;@59684
	mov	di, ax	;@59687
	push	word ptr [bp+0Ah]	;@59689
	mov	es, word ptr ds:[83A2h]	;@5968C
	push	word ptr es:[si+8]	;@59690
	push	si	;@59694
	push	di	;@59695
	call	dword ptr ds:[82D4h]	;@59696
	jmp	@@91	;@5969A
@@52:	mov	es, word ptr ds:[83A2h]	;@5969D
	mov	bx, word ptr es:[di+2]	;@596A1
	test	byte ptr [bx+9EAh], 14h	;@596A5
	jne	@@53	;@596AA
	jmp	@@72	;@596AC
@@53:	mov	ax, 13h	;@596AF
	push	ax	;@596B2
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@596B3
	inc	sp	;@596B8
	inc	sp	;@596B9
	push	cs	;@596BA
	call	L58C7C	;@596BB
	jmp	@@91	;@596BE
	mov	es, word ptr ds:[83A2h]	;@596C1
	mov	bx, word ptr es:[si+2]	;@596C5
	test	byte ptr [bx+9EAh], 14h	;@596C9
	jne	@@54	;@596CE
	jmp	@@62	;@596D0
@@54:	mov	bx, word ptr es:[di+2]	;@596D3
	test	byte ptr [bx+9EAh], 14h	;@596D7
	jne	@@55	;@596DC
	jmp	@@61	;@596DE
@@55:	cmp	word ptr [bp+0Ah], 14h	;@596E1
	jne	@@56	;@596E5
	mov	ax, 53h	;@596E7
	push	ax	;@596EA
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@596EB
	inc	sp	;@596F0
	inc	sp	;@596F1
	push	cs	;@596F2
	call	L58C7C	;@596F3
	jmp	@@91	;@596F6
@@56:	push	di	;@596F9
	mov	es, word ptr ds:[83A2h]	;@596FA
	push	word ptr es:[si+8]	;@596FE
	push	cs	;@59702
	call	L58249	;@59703
	mov	di, ax	;@59706
	push	si	;@59708
	call	STCVT5	;@59709
	mov	word ptr [bp-0Eh], ax	;@5970C
	mov	es, word ptr ds:[83A2h]	;@5970F
	cmp	word ptr es:[di+2], 0Fh	;@59713
	je	@@57	;@59718
	cmp	word ptr es:[di+2], 10h	;@5971A
	jne	@@58	;@5971F
@@57:	mov	ax, 7	;@59721
	jmp	short @@59	;@59724
@@58:	mov	ax, 5	;@59726
@@59:	push	ax	;@59729
	call	dword ptr ds:[8324h]	;@5972A
	mov	word ptr [bp-4], ax	;@5972E
	mov	es, word ptr ds:[65B6h]	;@59731
	mov	bx, word ptr [bp-4]	;@59735
	cmp	byte ptr es:[bx], 7	;@59738
	jne	@@60	;@5973C
	mov	es, word ptr ds:[83A2h]	;@5973E
	cmp	word ptr es:[di+2], 0Fh	;@59742
	jne	@@60	;@59747
	mov	ax, 6	;@59749
	push	ax	;@5974C
	call	dword ptr ds:[8324h]	;@5974D
	mov	word ptr [bp-0Ch], ax	;@59751
	push	si	;@59754
	push	word ptr [bp-0Ch]	;@59755
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@59758
	mov	si, ax	;@5975D
	push	di	;@5975F
	push	word ptr [bp-0Ch]	;@59760
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@59763
	mov	di, ax	;@59768
@@60:	mov	ax, 2Ch	;@5976A
	push	ax	;@5976D
	push	word ptr [bp-4]	;@5976E
	push	si	;@59771
	push	di	;@59772
	call	dword ptr ds:[82D4h]	;@59773
	mov	word ptr [bp-2], ax	;@59777
	push	word ptr [bp-0Eh]	;@5977A
	push	word ptr [bp-4]	;@5977D
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@59780
	mov	word ptr [bp-0Eh], ax	;@59785
	mov	ax, 0Bh	;@59788
	push	ax	;@5978B
	mov	bx, word ptr [bp-2]	;@5978C
	mov	es, word ptr ds:[83A2h]	;@5978F
	push	word ptr es:[bx+8]	;@59793
	push	word ptr [bp-2]	;@59797
	push	word ptr [bp-0Eh]	;@5979A
	call	dword ptr ds:[82D4h]	;@5979D
	mov	word ptr [bp-2], ax	;@597A1
	jmp	@@90	;@597A4
@@61:	push	di	;@597A7
	push	si	;@597A8
	call	SCALE_INDEX	;@597A9
	mov	di, ax	;@597AC
	push	word ptr [bp+0Ah]	;@597AE
	mov	es, word ptr ds:[83A2h]	;@597B1
	push	word ptr es:[si+8]	;@597B5
	push	si	;@597B9
	push	di	;@597BA
	call	dword ptr ds:[82D4h]	;@597BB
	mov	word ptr [bp-2], ax	;@597BF
	jmp	@@90	;@597C2
@@62:	mov	es, word ptr ds:[83A2h]	;@597C5
	mov	bx, word ptr es:[di+2]	;@597C9
	test	byte ptr [bx+9EAh], 14h	;@597CD
	jne	@@63	;@597D2
	jmp	@@72	;@597D4
@@63:	mov	ax, 53h	;@597D7
	push	ax	;@597DA
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@597DB
	inc	sp	;@597E0
	inc	sp	;@597E1
	push	cs	;@597E2
	call	L58C7C	;@597E3
	jmp	@@91	;@597E6
	db	0E9h, 8, 3	;@597E9
	mov	es, word ptr ds:[83A2h]	;@597EC
	cmp	word ptr es:[si], 2	;@597F0
	je	@@64	;@597F4
	push	si	;@597F6
	nop	;@597F7
	push	cs	;@597F8
	call	L59B8F	;@597F9
	mov	si, ax	;@597FC
@@64:	mov	es, word ptr ds:[83A2h]	;@597FE
	cmp	word ptr es:[di], 26h	;@59802
	je	@@65	;@59806
	mov	ax, 2Bh	;@59808
	push	ax	;@5980B
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5980C
	inc	sp	;@59811
	inc	sp	;@59812
@@65:	mov	ax, 25h	;@59813
	push	ax	;@59816
	mov	es, word ptr ds:[83A2h]	;@59817
	push	word ptr es:[di+8]	;@5981B
	jmp	@@89	;@5981F
	mov	es, word ptr ds:[83A2h]	;@59822
	cmp	word ptr es:[si+2], 13h	;@59826
	je	@@66	;@5982B
	cmp	word ptr es:[di+2], 13h	;@5982D
	je	@@66	;@59832
	jmp	@@72	;@59834
@@66:	mov	es, word ptr ds:[83A2h]	;@59837
	push	word ptr es:[si+8]	;@5983B
	push	word ptr es:[di+8]	;@5983F
	mov	al, 1	;@59843
	push	ax	;@59845
	db	9Ah, 66h, 0, 40h, 4	; lcall 0x440, 0x66	;@59846
	or	ax, ax	;@5984B
	jne	@@67	;@5984D
	mov	ax, 54h	;@5984F
	push	ax	;@59852
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@59853
	inc	sp	;@59858
	inc	sp	;@59859
	push	cs	;@5985A
	call	L58C7C	;@5985B
	jmp	@@91	;@5985E
@@67:	mov	ax, 12h	;@59861
	push	ax	;@59864
	mov	es, word ptr ds:[83A2h]	;@59865
	push	word ptr es:[si+8]	;@59869
	jmp	@@89	;@5986D
	mov	es, word ptr ds:[83A2h]	;@59870
	mov	bx, word ptr es:[si+2]	;@59874
	mov	al, byte ptr [bx+9EAh]	;@59878
	mov	ah, 0	;@5987C
	test	ax, 14h	;@5987E
	jne	@@70	;@59881
	mov	bx, word ptr es:[di+2]	;@59883
	mov	al, byte ptr [bx+9EAh]	;@59887
	mov	ah, 0	;@5988B
	test	ax, 14h	;@5988D
	jne	@@70	;@59890
	push	si	;@59892
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@59893
	mov	si, ax	;@59898
	push	di	;@5989A
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@5989B
	mov	di, ax	;@598A0
	mov	es, word ptr ds:[83A2h]	;@598A2
	cmp	word ptr es:[di], 2	;@598A6
	je	@@68	;@598AA
	mov	bx, word ptr [bp-2]	;@598AC
	push	word ptr es:[bx]	;@598AF
	db	9Ah, 2Ah, 0, 90h, 4	; lcall 0x490, 0x2a	;@598B2
	push	ax	;@598B7
	push	si	;@598B8
	mov	es, word ptr ds:[83A2h]	;@598B9
	push	word ptr es:[di+2]	;@598BD
	jmp	short @@69	;@598C1
@@68:	mov	es, word ptr ds:[83A2h]	;@598C3
	cmp	word ptr es:[si], 2	;@598C7
	je	@@70	;@598CB
	mov	bx, word ptr [bp-2]	;@598CD
	push	word ptr es:[bx]	;@598D0
	push	di	;@598D3
	push	word ptr es:[si+2]	;@598D4
@@69:	call	STBIN4	;@598D8
@@70:	mov	es, word ptr ds:[83A2h]	;@598DB
	mov	bx, word ptr es:[si+2]	;@598DF
	test	byte ptr [bx+9EAh], 14h	;@598E3
	je	@@72	;@598E8
	mov	bx, word ptr es:[di+2]	;@598EA
	test	byte ptr [bx+9EAh], 14h	;@598EE
	je	@@72	;@598F3
	cmp	word ptr es:[di+2], 0Fh	;@598F5
	jne	@@71	;@598FA
	cmp	word ptr es:[si+2], 0Fh	;@598FC
	je	@@71	;@59901
	push	si	;@59903
	push	word ptr es:[di+8]	;@59904
	call	STBIN5	;@59908
	mov	si, ax	;@5990B
	jmp	short @@72	;@5990D
@@71:	push	di	;@5990F
	mov	es, word ptr ds:[83A2h]	;@59910
	push	word ptr es:[si+8]	;@59914
	call	STBIN5	;@59918
	mov	di, ax	;@5991B
	jmp	short @@72	;@5991D
	push	si	;@5991F
	nop	;@59920
	push	cs	;@59921
	call	L59B8F	;@59922
	mov	si, ax	;@59925
	push	di	;@59927
	nop	;@59928
	push	cs	;@59929
	call	L59B8F	;@5992A
	mov	di, ax	;@5992D
	push	word ptr [bp+0Ah]	;@5992F
	push	word ptr ds:[79FEh]	;@59932
	push	si	;@59936
	push	di	;@59937
	call	dword ptr ds:[82D4h]	;@59938
	jmp	@@91	;@5993C
@@72:	test	word ptr [bp-8], 2000h	;@5993F
	je	@@73	;@59944
	push	di	;@59946
	call	STCVT6	;@59947
	mov	di, ax	;@5994A
	push	si	;@5994C
	call	STCVT6	;@5994D
	mov	si, ax	;@59950
@@73:	mov	ax, word ptr [bp-8]	;@59952
	and	ax, 3	;@59955
	mov	word ptr [bp-0Ah], ax	;@59958
	cmp	word ptr [bp-0Ah], 3	;@5995B
	jne	@@74	;@5995F
	push	di	;@59961
	mov	ax, 2	;@59962
	push	ax	;@59965
	call	dword ptr ds:[8324h]	;@59966
	push	ax	;@5996A
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@5996B
	mov	di, ax	;@59970
	jmp	@@86	;@59972
@@74:	cmp	word ptr [bp-0Ah], 1	;@59975
	je	@@75	;@59979
	jmp	@@79	;@5997B
@@75:	cmp	word ptr [bp+0Ah], 13h	;@5997E
	jge	@@76	;@59982
	jmp	@@78	;@59984
@@76:	cmp	word ptr [bp+0Ah], 17h	;@59987
	jle	@@77	;@5998B
	jmp	@@78	;@5998D
@@77:	mov	es, word ptr ds:[83A2h]	;@59990
	mov	bx, word ptr es:[di+2]	;@59994
	shl	bx, 1	;@59998
	shl	bx, 1	;@5999A
	mov	al, byte ptr [bx+3948h]	;@5999C
	mov	bx, word ptr es:[si+2]	;@599A0
	shl	bx, 1	;@599A4
	shl	bx, 1	;@599A6
	cmp	al, byte ptr [bx+3948h]	;@599A8
	jle	@@78	;@599AC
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
	jmp	@@90	;@59A16
@@78:	push	di	;@59A19
	mov	es, word ptr ds:[83A2h]	;@59A1A
	push	word ptr es:[si+8]	;@59A1E
	push	cs	;@59A22
	call	L58249	;@59A23
	mov	di, ax	;@59A26
	jmp	@@85	;@59A28
@@79:	cmp	word ptr [bp-0Ah], 2	;@59A2B
	jne	@@80	;@59A2F
	push	di	;@59A31
	mov	ax, 2	;@59A32
	push	ax	;@59A35
	call	dword ptr ds:[8324h]	;@59A36
	push	ax	;@59A3A
	jmp	short @@83	;@59A3B
@@80:	mov	es, word ptr ds:[83A2h]	;@59A3D
	mov	bx, word ptr es:[si+2]	;@59A41
	test	byte ptr [bx+9EAh], 14h	;@59A45
	je	@@81	;@59A4A
	cmp	word ptr es:[di], 2	;@59A4C
	jne	@@81	;@59A50
	mov	ax, word ptr es:[di+0Ah]	;@59A52
	or	ax, word ptr es:[di+0Ch]	;@59A56
	jne	@@81	;@59A5A
	push	di	;@59A5C
	push	word ptr es:[si+8]	;@59A5D
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@59A61
	jmp	short @@84	;@59A66
@@81:	mov	es, word ptr ds:[83A2h]	;@59A68
	mov	bx, word ptr es:[di+2]	;@59A6C
	test	byte ptr [bx+9EAh], 14h	;@59A70
	je	@@82	;@59A75
	cmp	word ptr es:[si], 2	;@59A77
	jne	@@82	;@59A7B
	mov	ax, word ptr es:[si+0Ah]	;@59A7D
	or	ax, word ptr es:[si+0Ch]	;@59A81
	jne	@@82	;@59A85
	push	si	;@59A87
	push	word ptr es:[di+8]	;@59A88
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@59A8C
	mov	si, ax	;@59A91
	jmp	short @@85	;@59A93
@@82:	mov	es, word ptr ds:[83A2h]	;@59A95
	mov	ax, word ptr es:[di+2]	;@59A99
	cmp	ax, word ptr es:[si+2]	;@59A9D
	jge	@@85	;@59AA1
	push	di	;@59AA3
	push	word ptr es:[si+8]	;@59AA4
@@83:	push	cs	;@59AA8
	call	L58249	;@59AA9
@@84:	mov	di, ax	;@59AAC
@@85:	test	word ptr [bp-8], 4	;@59AAE
	jne	@@86	;@59AB3
	mov	es, word ptr ds:[83A2h]	;@59AB5
	mov	ax, word ptr es:[si+2]	;@59AB9
	cmp	ax, word ptr es:[di+2]	;@59ABD
	jge	@@86	;@59AC1
	push	si	;@59AC3
	push	word ptr es:[di+8]	;@59AC4
	push	cs	;@59AC8
	call	L58249	;@59AC9
	mov	si, ax	;@59ACC
@@86:	test	word ptr [bp-8], 8	;@59ACE
	je	@@87	;@59AD3
	mov	ax, word ptr ds:[79FEh]	;@59AD5
	jmp	short @@88	;@59AD8
@@87:	mov	es, word ptr ds:[83A2h]	;@59ADA
	mov	ax, word ptr es:[si+8]	;@59ADE
@@88:	mov	word ptr [bp-4], ax	;@59AE2
	push	word ptr [bp+0Ah]	;@59AE5
	push	word ptr [bp-4]	;@59AE8
@@89:	push	si	;@59AEB
	push	di	;@59AEC
	call	dword ptr ds:[82D4h]	;@59AED
	mov	word ptr [bp-2], ax	;@59AF1
@@90:	mov	ax, word ptr [bp-2]	;@59AF4
@@91:	pop	di	;@59AF7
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
L59B8F:	push	bp	;@59B8F
	mov	bp, sp	;@59B90
	push	si	;@59B92
	mov	si, word ptr [bp+6]	;@59B93
	mov	es, word ptr ds:[83A2h]	;@59B96
	cmp	word ptr es:[si], 12h	;@59B9A
	jne	@@1	;@59B9E
	mov	ax, 16Eh	;@59BA0
	push	ax	;@59BA3
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@59BA4
	inc	sp	;@59BA9
	inc	sp	;@59BAA
@@1:	mov	es, word ptr ds:[83A2h]	;@59BAB
	cmp	word ptr es:[si], 1Dh	;@59BAF
	jl	@@2	;@59BB3
	cmp	word ptr es:[si], 22h	;@59BB5
	jle	@@3	;@59BB9
@@2:	mov	es, word ptr ds:[83A2h]	;@59BBB
	cmp	word ptr es:[si], 27h	;@59BBF
	je	@@3	;@59BC3
	cmp	word ptr es:[si], 28h	;@59BC5
	je	@@3	;@59BC9
	cmp	word ptr es:[si], 30h	;@59BCB
	jne	@@4	;@59BCF
@@3:	mov	ax, si	;@59BD1
	jmp	short @@5	;@59BD3
@@4:	mov	ax, 1Eh	;@59BD5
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
@@5:	pop	si	;@59BED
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
L59EBF:	push	bp	;@59EBF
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
	je	@@1	;@59EFA
	mov	byte ptr ds:[7A19h], 0	;@59EFC
	mov	ax, word ptr ds:[847Ch]	;@59F01
	jmp	short @@2	;@59F04
@@1:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@59F06
@@2:	xor	ax, ax	;@59F0B
	push	ax	;@59F0D
	push	ax	;@59F0E
	push	cs	;@59F0F
	call	L570D0	;@59F10
	mov	di, ax	;@59F13
	or	di, di	;@59F15
	jne	@@3	;@59F17
	mov	ax, si	;@59F19
	jmp	short @@5	;@59F1B
@@3:	cmp	word ptr ds:[847Ch], 7	;@59F1D
	je	@@4	;@59F22
	xor	ax, ax	;@59F24
	xor	dx, dx	;@59F26
	push	ax	;@59F28
	push	dx	;@59F29
	mov	ax, 2Bh	;@59F2A
	push	ax	;@59F2D
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@59F2E
	add	sp, 6	;@59F33
	mov	ax, si	;@59F36
	jmp	short @@5	;@59F38
@@4:	mov	ax, 1	;@59F3A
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
@@5:	pop	di	;@59F5F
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
	jne	@@6	;@59F76
	test	word ptr es:[si+4], 4	;@59F78
	jne	@@6	;@59F7E
	mov	ax, 1	;@59F80
	jmp	short @@7	;@59F83
@@6:	xor	ax, ax	;@59F85
@@7:	pop	si	;@59F87
	pop	bp	;@59F88
	retf	2	;@59F89
	push	bp	;@59F8C
	mov	bp, sp	;@59F8D
	mov	ax, word ptr [bp+6]	;@59F8F
	cmp	ax, word ptr ds:[7A3Bh]	;@59F92
	jne	@@8	;@59F96
	mov	ax, 1	;@59F98
	jmp	short @@9	;@59F9B
@@8:	xor	ax, ax	;@59F9D
@@9:	pop	bp	;@59F9F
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
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@5A34A
	les	bx, dword ptr [bp+8]	;@5A34F
	mov	word ptr es:[bx], ax	;@5A352
	push	word ptr ds:[83A2h]	;@5A355
	push	word ptr es:[bx]	;@5A359
	push	word ptr ds:[83A2h]	;@5A35C
	push	word ptr [bp-2]	;@5A360
	mov	cx, 14h	;@5A363
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@5A366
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
	call	L5A4D2	;@5A572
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
	call	L5A4D2	;@5A593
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
	db	0E8h, 0D9h, 0Dh	; call BCC_EXPR_6CC3	;@5A5C7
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
	db	0E8h, 0BEh, 0Dh	; call BCC_EXPR_6CC3	;@5A5E2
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
	db	0E8h, 0FEh, 11h	; call L5B83B	;@5A63A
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
	db	0E8h, 65h, 11h	; call L5B83B	;@5A6D3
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
	db	0E8h, 0E5h, 10h	; call L5B83B	;@5A753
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
	db	0E8h, 0E2h, 10h	; call L5B890	;@5A7AB
	mov	di, ax	;@5A7AE
	mov	es, word ptr ds:[83A2h]	;@5A7B0
	cmp	word ptr es:[di], 32h	;@5A7B4
	jne	@@32	;@5A7B8
	push	word ptr es:[di+0Ah]	;@5A7BA
	db	9Ah, 3Eh, 0, 28h, 4	; lcall 0x428, 0x3e	;@5A7BE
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
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@5A803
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
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@5A832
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
@@38:	db	0E8h, 55h, 0Eh	; call FOLD_ADDRESS_OFFSET	;@5A899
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
	db	0E8h, 0CCh, 0Ah	; call BCC_EXPR_6CC3	;@5A8D4
	jmp	@@67	;@5A8D7
@@42:	mov	es, word ptr ds:[83A2h]	;@5A8DA
	mov	bx, word ptr [bp-4]	;@5A8DE
	mov	ax, word ptr es:[bx]	;@5A8E1
	cmp	ax, word ptr es:[si]	;@5A8E4
	jne	@@43	;@5A8E7
	push	si	;@5A8E9
	push	word ptr [bp-4]	;@5A8EA
	push	di	;@5A8ED
	db	0E8h, 0B2h, 0Ah	; call BCC_EXPR_6CC3	;@5A8EE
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
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@5A920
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
	db	0E8h, 63h, 0Ah	; call BCC_EXPR_6CC3	;@5A93D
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
	db	0E8h, 46h, 0Ah	; call BCC_EXPR_6CC3	;@5A95A
	jmp	@@67	;@5A95D
	mov	es, word ptr ds:[83A2h]	;@5A960
	mov	ax, word ptr es:[di]	;@5A964
	cmp	ax, word ptr es:[si]	;@5A967
	jne	@@49	;@5A96A
	push	si	;@5A96C
	push	di	;@5A96D
	push	word ptr [bp-4]	;@5A96E
	db	0E8h, 2Fh, 0Ah	; call BCC_EXPR_6CC3	;@5A971
	jmp	@@67	;@5A974
@@49:	mov	es, word ptr ds:[83A2h]	;@5A977
	mov	bx, word ptr [bp-4]	;@5A97B
	mov	ax, word ptr es:[bx]	;@5A97E
	cmp	ax, word ptr es:[si]	;@5A981
	jne	@@50	;@5A984
	push	si	;@5A986
	push	word ptr [bp-4]	;@5A987
	push	di	;@5A98A
	db	0E8h, 15h, 0Ah	; call BCC_EXPR_6CC3	;@5A98B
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
	db	0E8h, 1Ch, 9	; call BCC_EXPR_6CC3	;@5AA84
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
	db	9Ah, 25h, 0, 90h, 4	; lcall 0x490, 0x25	;@5AAE3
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
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@5AB11
	mov	es, word ptr ds:[83A2h]	;@5AB16
	mov	word ptr es:[si+0Ah], ax	;@5AB1A
	push	word ptr [bp-4]	;@5AB1E
	push	word ptr [bp-0Ah]	;@5AB21
	db	9Ah, 61h, 0, 28h, 4	; lcall 0x428, 0x61	;@5AB24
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
	db	9Ah, 34h, 0, 28h, 4	; lcall 0x428, 0x34	;@5AB58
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
	db	9Ah, 34h, 0, 28h, 4	; lcall 0x428, 0x34	;@5AB8B
	mov	word ptr [bp-4], ax	;@5AB90
	mov	es, word ptr ds:[83A2h]	;@5AB93
	mov	word ptr es:[si+0Ch], ax	;@5AB97
	mov	bx, word ptr [bp-4]	;@5AB9B
	mov	ax, word ptr es:[bx+2]	;@5AB9E
	mov	word ptr es:[di+2], ax	;@5ABA2
@@66:	push	si	;@5ABA6
	nop	;@5ABA7
	push	cs	;@5ABA8
	call	@@68	;@5ABA9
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
@@68:	push	bp	;@5AC16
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
	je	@@69	;@5AC34
	jmp	@@94	;@5AC36
@@69:	cmp	word ptr [bp-2], 0	;@5AC39
	je	@@70	;@5AC3D
	mov	bx, word ptr [bp-2]	;@5AC3F
	cmp	word ptr es:[bx], 3	;@5AC42
	je	@@70	;@5AC46
	jmp	@@94	;@5AC48
@@70:	push	ss	;@5AC4B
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
	je	@@71	;@5AC67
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
@@71:	mov	es, word ptr ds:[83A2h]	;@5AC82
	mov	bx, word ptr es:[si]	;@5AC86
	cmp	bx, 1Eh	;@5AC89
	je	@@79	;@5AC8C
	jg	@@77	;@5AC8E
	cmp	bx, 0Ah	;@5AC90
	jne	@@72	;@5AC93
	jmp	@@90	;@5AC95
@@72:	jg	@@75	;@5AC98
	cmp	bx, 8	;@5AC9A
	jne	@@73	;@5AC9D
	jmp	@@88	;@5AC9F
@@73:	cmp	bx, 9	;@5ACA2
	jne	@@74	;@5ACA5
	jmp	@@89	;@5ACA7
@@74:	jmp	@@92	;@5ACAA
@@75:	cmp	bx, 0Bh	;@5ACAD
	jne	@@76	;@5ACB0
	jmp	@@91	;@5ACB2
@@76:	cmp	bx, 1Dh	;@5ACB5
	je	@@79	;@5ACB8
	jmp	@@92	;@5ACBA
@@77:	sub	bx, 1Fh	;@5ACBD
	cmp	bx, 0Fh	;@5ACC0
	jbe	@@78	;@5ACC3
	jmp	@@92	;@5ACC5
@@78:	shl	bx, 1	;@5ACC8
	jmp	word ptr cs:[bx+1187h]	;@5ACCA
@@79:	push	ss	;@5ACCF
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
	ja	@@87	;@5ACEE
	shl	bx, 1	;@5ACF0
	jmp	word ptr cs:[bx+117Bh]	;@5ACF2
	cmp	word ptr [bp-8], 0	;@5ACF7
	jne	@@80	;@5ACFB
	mov	ax, 1	;@5ACFD
	jmp	short @@86	;@5AD00
@@80:	jmp	short @@85	;@5AD02
	db	0EBh, 49h	;@5AD04
	cmp	word ptr [bp-8], 0	;@5AD06
	je	@@81	;@5AD0A
	mov	ax, 1	;@5AD0C
	jmp	short @@86	;@5AD0F
@@81:	jmp	short @@85	;@5AD11
	db	0EBh, 3Ah	;@5AD13
	cmp	word ptr [bp-8], 0	;@5AD15
	jle	@@82	;@5AD19
	mov	ax, 1	;@5AD1B
	jmp	short @@86	;@5AD1E
@@82:	jmp	short @@85	;@5AD20
	db	0EBh, 2Bh	;@5AD22
	cmp	word ptr [bp-8], 0	;@5AD24
	jge	@@83	;@5AD28
	mov	ax, 1	;@5AD2A
	jmp	short @@86	;@5AD2D
@@83:	jmp	short @@85	;@5AD2F
	db	0EBh, 1Ch	;@5AD31
	cmp	word ptr [bp-8], 0	;@5AD33
	jl	@@84	;@5AD37
	mov	ax, 1	;@5AD39
	jmp	short @@86	;@5AD3C
@@84:	jmp	short @@85	;@5AD3E
	db	0EBh, 0Dh	;@5AD40
	cmp	word ptr [bp-8], 0	;@5AD42
	jg	@@85	;@5AD46
	mov	ax, 1	;@5AD48
	jmp	short @@86	;@5AD4B
@@85:	xor	ax, ax	;@5AD4D
@@86:	mov	word ptr [bp-8], ax	;@5AD4F
@@87:	mov	ax, 5	;@5AD52
	push	ax	;@5AD55
	call	dword ptr ds:[8324h]	;@5AD56
	push	ax	;@5AD5A
	mov	ax, word ptr [bp-8]	;@5AD5B
	cwd	;@5AD5E
	push	dx	;@5AD5F
	push	ax	;@5AD60
	call	dword ptr ds:[82D0h]	;@5AD61
	mov	di, ax	;@5AD65
	db	0E9h, 0A5h, 5	; jmp @@153	;@5AD67
@@88:	push	ss	;@5AD6A
	lea	ax, [bp-16h]	;@5AD6B
	push	ax	;@5AD6E
	push	ss	;@5AD6F
	lea	ax, [bp-20h]	;@5AD70
	push	ax	;@5AD73
	db	9Ah, 31h, 2, 48h, 0	; lcall 0x48, 0x231	;@5AD74
	jmp	short @@93	;@5AD79
@@89:	push	ss	;@5AD7B
	lea	ax, [bp-16h]	;@5AD7C
	push	ax	;@5AD7F
	push	ss	;@5AD80
	lea	ax, [bp-20h]	;@5AD81
	push	ax	;@5AD84
	db	9Ah, 4Bh, 2, 48h, 0	; lcall 0x48, 0x24b	;@5AD85
	jmp	short @@93	;@5AD8A
@@90:	push	ss	;@5AD8C
	lea	ax, [bp-16h]	;@5AD8D
	push	ax	;@5AD90
	push	ss	;@5AD91
	lea	ax, [bp-20h]	;@5AD92
	push	ax	;@5AD95
	db	9Ah, 65h, 2, 48h, 0	; lcall 0x48, 0x265	;@5AD96
	jmp	short @@93	;@5AD9B
@@91:	push	ss	;@5AD9D
	lea	ax, [bp-16h]	;@5AD9E
	push	ax	;@5ADA1
	push	ss	;@5ADA2
	lea	ax, [bp-20h]	;@5ADA3
	push	ax	;@5ADA6
	db	9Ah, 50h, 4, 48h, 0	; lcall 0x48, 0x450	;@5ADA7
	jmp	short @@93	;@5ADAC
	xor	word ptr [bp-0Eh], 8000h	;@5ADAE
	jmp	short @@93	;@5ADB3
@@92:	mov	ax, si	;@5ADB5
	db	0E9h, 57h, 5	; jmp @@154	;@5ADB7
@@93:	push	word ptr ds:[83A2h]	;@5ADBA
	mov	ax, di	;@5ADBE
	add	ax, 0Ah	;@5ADC0
	push	ax	;@5ADC3
	push	ss	;@5ADC4
	lea	ax, [bp-16h]	;@5ADC5
	push	ax	;@5ADC8
	mov	ax, 0Ah	;@5ADC9
	push	ax	;@5ADCC
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@5ADCD
	db	0E9h, 3Ah, 5	; jmp @@153	;@5ADD2
@@94:	mov	es, word ptr ds:[83A2h]	;@5ADD5
	cmp	word ptr es:[di], 2	;@5ADD9
	jne	@@95	;@5ADDD
	cmp	word ptr [bp-2], 0	;@5ADDF
	je	@@96	;@5ADE3
	mov	bx, word ptr [bp-2]	;@5ADE5
	cmp	word ptr es:[bx], 2	;@5ADE8
	je	@@96	;@5ADEC
@@95:	mov	ax, si	;@5ADEE
	db	0E9h, 1Eh, 5	; jmp @@154	;@5ADF0
@@96:	mov	es, word ptr ds:[83A2h]	;@5ADF3
	mov	ax, word ptr es:[di+0Ch]	;@5ADF7
	mov	dx, word ptr es:[di+0Ah]	;@5ADFB
	mov	word ptr [bp-4], ax	;@5ADFF
	mov	word ptr [bp-6], dx	;@5AE02
	cmp	word ptr [bp-2], 0	;@5AE05
	je	@@97	;@5AE09
	mov	bx, word ptr [bp-2]	;@5AE0B
	mov	ax, word ptr es:[bx+0Ch]	;@5AE0E
	mov	dx, word ptr es:[bx+0Ah]	;@5AE12
	mov	word ptr [bp-0Ah], ax	;@5AE16
	mov	word ptr [bp-0Ch], dx	;@5AE19
@@97:	mov	es, word ptr ds:[83A2h]	;@5AE1C
	mov	bx, word ptr es:[si]	;@5AE20
	sub	bx, 8	;@5AE23
	cmp	bx, 28h	;@5AE26
	jbe	@@98	;@5AE29
	db	0E9h, 0AFh, 4	; jmp @@151	;@5AE2B
@@98:	shl	bx, 1	;@5AE2E
	jmp	word ptr cs:[bx+1129h]	;@5AE30
	mov	ax, word ptr [bp-0Ah]	;@5AE35
	mov	dx, word ptr [bp-0Ch]	;@5AE38
	add	word ptr [bp-6], dx	;@5AE3B
	adc	word ptr [bp-4], ax	;@5AE3E
	jo	@@99	;@5AE41
	db	0E9h, 9Bh, 4	; jmp @@152	;@5AE43
@@99:	mov	es, word ptr ds:[83A2h]	;@5AE46
	mov	bx, word ptr es:[si+2]	;@5AE4A
	mov	al, byte ptr [bx+9EAh]	;@5AE4E
	mov	ah, 0	;@5AE52
	test	ax, 20h	;@5AE54
	je	@@100	;@5AE57
	db	0E9h, 85h, 4	; jmp @@152	;@5AE59
@@100:	db	0E8h, 38h, 5	; call REPORT_CONSTANT_TOO_LARGE	;@5AE5C
	mov	word ptr [bp-4], 0	;@5AE5F
	mov	word ptr [bp-6], 1	;@5AE64
	db	0E9h, 75h, 4	; jmp @@152	;@5AE69
	mov	es, word ptr ds:[83A2h]	;@5AE6C
	cmp	word ptr es:[di+2], 0Eh	;@5AE70
	jne	@@101	;@5AE75
	mov	ax, word ptr [bp-6]	;@5AE77
	xor	dx, dx	;@5AE7A
	add	dx, word ptr [bp-0Ch]	;@5AE7C
	adc	ax, word ptr [bp-0Ah]	;@5AE7F
	mov	word ptr [bp-4], ax	;@5AE82
	mov	word ptr [bp-6], dx	;@5AE85
	db	0E9h, 56h, 4	; jmp @@152	;@5AE88
@@101:	mov	ax, word ptr [bp-0Ch]	;@5AE8B
	xor	dx, dx	;@5AE8E
	add	dx, word ptr [bp-6]	;@5AE90
	adc	ax, word ptr [bp-4]	;@5AE93
	mov	word ptr [bp-4], ax	;@5AE96
	mov	word ptr [bp-6], dx	;@5AE99
	db	0E9h, 42h, 4	; jmp @@152	;@5AE9C
	mov	ax, word ptr [bp-0Ah]	;@5AE9F
	mov	dx, word ptr [bp-0Ch]	;@5AEA2
	sub	word ptr [bp-6], dx	;@5AEA5
	sbb	word ptr [bp-4], ax	;@5AEA8
	jo	@@102	;@5AEAB
	db	0E9h, 31h, 4	; jmp @@152	;@5AEAD
@@102:	mov	es, word ptr ds:[83A2h]	;@5AEB0
	mov	bx, word ptr es:[si+2]	;@5AEB4
	mov	al, byte ptr [bx+9EAh]	;@5AEB8
	mov	ah, 0	;@5AEBC
	test	ax, 20h	;@5AEBE
	je	@@103	;@5AEC1
	db	0E9h, 1Bh, 4	; jmp @@152	;@5AEC3
@@103:	db	0E8h, 0CEh, 4	; call REPORT_CONSTANT_TOO_LARGE	;@5AEC6
	mov	word ptr [bp-4], 0	;@5AEC9
	mov	word ptr [bp-6], 1	;@5AECE
	db	0E9h, 0Bh, 4	; jmp @@152	;@5AED3
	mov	es, word ptr ds:[83A2h]	;@5AED6
	mov	bx, word ptr es:[si+2]	;@5AEDA
	mov	al, byte ptr [bx+9EAh]	;@5AEDE
	mov	ah, 0	;@5AEE2
	test	ax, 20h	;@5AEE4
	jne	@@105	;@5AEE7
	push	word ptr [bp-4]	;@5AEE9
	push	word ptr [bp-6]	;@5AEEC
	push	word ptr [bp-0Ah]	;@5AEEF
	push	word ptr [bp-0Ch]	;@5AEF2
	db	9Ah, 20h, 0, 38h, 4	; lcall 0x438, 0x20	;@5AEF5
	mov	word ptr [bp-4], dx	;@5AEFA
	mov	word ptr [bp-6], ax	;@5AEFD
	jo	@@104	;@5AF00
	db	0E9h, 0DCh, 3	; jmp @@152	;@5AF02
@@104:	db	0E8h, 8Fh, 4	; call REPORT_CONSTANT_TOO_LARGE	;@5AF05
	mov	word ptr [bp-4], 0	;@5AF08
	mov	word ptr [bp-6], 1	;@5AF0D
	db	0E9h, 0CCh, 3	; jmp @@152	;@5AF12
@@105:	mov	cx, word ptr [bp-0Ah]	;@5AF15
	mov	bx, word ptr [bp-0Ch]	;@5AF18
	mov	dx, word ptr [bp-4]	;@5AF1B
	mov	ax, word ptr [bp-6]	;@5AF1E
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@5AF21
	mov	word ptr [bp-4], dx	;@5AF26
	mov	word ptr [bp-6], ax	;@5AF29
	db	0E9h, 0B2h, 3	; jmp @@152	;@5AF2C
	mov	ax, word ptr [bp-0Ch]	;@5AF2F
	or	ax, word ptr [bp-0Ah]	;@5AF32
	jne	@@106	;@5AF35
	mov	ax, 17Dh	;@5AF37
	push	ax	;@5AF3A
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5AF3B
	inc	sp	;@5AF40
	inc	sp	;@5AF41
	db	0E9h, 9Ch, 3	; jmp @@152	;@5AF42
@@106:	mov	es, word ptr ds:[83A2h]	;@5AF45
	mov	bx, word ptr es:[si+2]	;@5AF49
	test	byte ptr [bx+9EAh], 20h	;@5AF4D
	je	@@107	;@5AF52
	push	word ptr [bp-0Ah]	;@5AF54
	push	word ptr [bp-0Ch]	;@5AF57
	push	word ptr [bp-4]	;@5AF5A
	push	word ptr [bp-6]	;@5AF5D
	db	9Ah, 0CDh, 2, 0, 0	; lcall 0, 0x2cd	;@5AF60
	mov	word ptr [bp-4], dx	;@5AF65
	mov	word ptr [bp-6], ax	;@5AF68
	db	0E9h, 73h, 3	; jmp @@152	;@5AF6B
@@107:	push	word ptr [bp-0Ah]	;@5AF6E
	push	word ptr [bp-0Ch]	;@5AF71
	push	word ptr [bp-4]	;@5AF74
	push	word ptr [bp-6]	;@5AF77
	db	9Ah, 0C9h, 2, 0, 0	; lcall 0, 0x2c9	;@5AF7A
	mov	word ptr [bp-4], dx	;@5AF7F
	mov	word ptr [bp-6], ax	;@5AF82
	db	0E9h, 59h, 3	; jmp @@152	;@5AF85
	mov	ax, word ptr [bp-0Ch]	;@5AF88
	or	ax, word ptr [bp-0Ah]	;@5AF8B
	jne	@@108	;@5AF8E
	mov	ax, 17Dh	;@5AF90
	push	ax	;@5AF93
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5AF94
	inc	sp	;@5AF99
	inc	sp	;@5AF9A
	db	0E9h, 43h, 3	; jmp @@152	;@5AF9B
@@108:	mov	es, word ptr ds:[83A2h]	;@5AF9E
	mov	bx, word ptr es:[si+2]	;@5AFA2
	test	byte ptr [bx+9EAh], 20h	;@5AFA6
	je	@@109	;@5AFAB
	push	word ptr [bp-0Ah]	;@5AFAD
	push	word ptr [bp-0Ch]	;@5AFB0
	push	word ptr [bp-4]	;@5AFB3
	push	word ptr [bp-6]	;@5AFB6
	db	9Ah, 0D7h, 2, 0, 0	; lcall 0, 0x2d7	;@5AFB9
	mov	word ptr [bp-4], dx	;@5AFBE
	mov	word ptr [bp-6], ax	;@5AFC1
	db	0E9h, 1Ah, 3	; jmp @@152	;@5AFC4
@@109:	push	word ptr [bp-0Ah]	;@5AFC7
	push	word ptr [bp-0Ch]	;@5AFCA
	push	word ptr [bp-4]	;@5AFCD
	push	word ptr [bp-6]	;@5AFD0
	db	9Ah, 0D2h, 2, 0, 0	; lcall 0, 0x2d2	;@5AFD3
	mov	word ptr [bp-4], dx	;@5AFD8
	mov	word ptr [bp-6], ax	;@5AFDB
	db	0E9h, 0, 3	; jmp @@152	;@5AFDE
	mov	cl, byte ptr [bp-0Ch]	;@5AFE1
	mov	dx, word ptr [bp-4]	;@5AFE4
	mov	ax, word ptr [bp-6]	;@5AFE7
	db	9Ah, 6Ch, 3, 0, 0	; lcall 0, 0x36c	;@5AFEA
	mov	word ptr [bp-4], dx	;@5AFEF
	mov	word ptr [bp-6], ax	;@5AFF2
	db	0E9h, 0E9h, 2	; jmp @@152	;@5AFF5
	mov	es, word ptr ds:[83A2h]	;@5AFF8
	mov	bx, word ptr es:[si+2]	;@5AFFC
	test	byte ptr [bx+9EAh], 20h	;@5B000
	je	@@110	;@5B005
	mov	dx, word ptr [bp-4]	;@5B007
	mov	ax, word ptr [bp-6]	;@5B00A
	mov	cl, byte ptr [bp-0Ch]	;@5B00D
	db	9Ah, 0E3h, 3, 0, 0	; lcall 0, 0x3e3	;@5B010
	mov	word ptr [bp-4], dx	;@5B015
	mov	word ptr [bp-6], ax	;@5B018
	db	0E9h, 0C3h, 2	; jmp @@152	;@5B01B
@@110:	mov	cl, byte ptr [bp-0Ch]	;@5B01E
	mov	dx, word ptr [bp-4]	;@5B021
	mov	ax, word ptr [bp-6]	;@5B024
	db	9Ah, 8Bh, 3, 0, 0	; lcall 0, 0x38b	;@5B027
	mov	word ptr [bp-4], dx	;@5B02C
	mov	word ptr [bp-6], ax	;@5B02F
	db	0E9h, 0ACh, 2	; jmp @@152	;@5B032
	mov	ax, word ptr [bp-0Ah]	;@5B035
	mov	dx, word ptr [bp-0Ch]	;@5B038
	and	word ptr [bp-6], dx	;@5B03B
	and	word ptr [bp-4], ax	;@5B03E
	db	0E9h, 9Dh, 2	; jmp @@152	;@5B041
	mov	ax, word ptr [bp-0Ah]	;@5B044
	mov	dx, word ptr [bp-0Ch]	;@5B047
	or	word ptr [bp-6], dx	;@5B04A
	or	word ptr [bp-4], ax	;@5B04D
	db	0E9h, 8Eh, 2	; jmp @@152	;@5B050
	mov	ax, word ptr [bp-0Ah]	;@5B053
	mov	dx, word ptr [bp-0Ch]	;@5B056
	xor	word ptr [bp-6], dx	;@5B059
	xor	word ptr [bp-4], ax	;@5B05C
	db	0E9h, 7Fh, 2	; jmp @@152	;@5B05F
	mov	ax, word ptr [bp-6]	;@5B062
	neg	ax	;@5B065
	sbb	ax, ax	;@5B067
	inc	ax	;@5B069
	cwd	;@5B06A
	mov	word ptr [bp-4], dx	;@5B06B
	mov	word ptr [bp-6], ax	;@5B06E
	db	0E9h, 6Dh, 2	; jmp @@152	;@5B071
	mov	ax, word ptr [bp-4]	;@5B074
	mov	dx, word ptr [bp-6]	;@5B077
	neg	ax	;@5B07A
	neg	dx	;@5B07C
	sbb	ax, 0	;@5B07E
	mov	word ptr [bp-4], ax	;@5B081
	mov	word ptr [bp-6], dx	;@5B084
	db	0E9h, 57h, 2	; jmp @@152	;@5B087
	mov	ax, word ptr [bp-4]	;@5B08A
	mov	dx, word ptr [bp-6]	;@5B08D
	not	dx	;@5B090
	not	ax	;@5B092
	mov	word ptr [bp-4], ax	;@5B094
	mov	word ptr [bp-6], dx	;@5B097
	db	0E9h, 44h, 2	; jmp @@152	;@5B09A
	mov	ax, word ptr [bp-4]	;@5B09D
	mov	dx, word ptr [bp-6]	;@5B0A0
	cmp	ax, word ptr [bp-0Ah]	;@5B0A3
	jne	@@111	;@5B0A6
	cmp	dx, word ptr [bp-0Ch]	;@5B0A8
	jne	@@111	;@5B0AB
	mov	ax, 1	;@5B0AD
	jmp	short @@112	;@5B0B0
@@111:	xor	ax, ax	;@5B0B2
@@112:	cwd	;@5B0B4
	mov	word ptr [bp-4], dx	;@5B0B5
	mov	word ptr [bp-6], ax	;@5B0B8
	db	0E9h, 23h, 2	; jmp @@152	;@5B0BB
	mov	ax, word ptr [bp-4]	;@5B0BE
	mov	dx, word ptr [bp-6]	;@5B0C1
	cmp	ax, word ptr [bp-0Ah]	;@5B0C4
	jne	@@113	;@5B0C7
	cmp	dx, word ptr [bp-0Ch]	;@5B0C9
	je	@@114	;@5B0CC
@@113:	mov	ax, 1	;@5B0CE
	jmp	short @@115	;@5B0D1
@@114:	xor	ax, ax	;@5B0D3
@@115:	cwd	;@5B0D5
	mov	word ptr [bp-4], dx	;@5B0D6
	mov	word ptr [bp-6], ax	;@5B0D9
	db	0E9h, 2, 2	; jmp @@152	;@5B0DC
	mov	es, word ptr ds:[83A2h]	;@5B0DF
	mov	bx, word ptr es:[di+2]	;@5B0E3
	test	byte ptr [bx+9EAh], 20h	;@5B0E7
	je	@@119	;@5B0EC
	mov	ax, word ptr [bp-4]	;@5B0EE
	mov	dx, word ptr [bp-6]	;@5B0F1
	cmp	ax, word ptr [bp-0Ah]	;@5B0F4
	ja	@@117	;@5B0F7
	jb	@@116	;@5B0F9
	cmp	dx, word ptr [bp-0Ch]	;@5B0FB
	jae	@@117	;@5B0FE
@@116:	mov	ax, 1	;@5B100
	jmp	short @@118	;@5B103
@@117:	xor	ax, ax	;@5B105
@@118:	cwd	;@5B107
	mov	word ptr [bp-4], dx	;@5B108
	mov	word ptr [bp-6], ax	;@5B10B
	db	0E9h, 0D0h, 1	; jmp @@152	;@5B10E
@@119:	mov	ax, word ptr [bp-4]	;@5B111
	mov	dx, word ptr [bp-6]	;@5B114
	cmp	ax, word ptr [bp-0Ah]	;@5B117
	jg	@@121	;@5B11A
	jl	@@120	;@5B11C
	cmp	dx, word ptr [bp-0Ch]	;@5B11E
	jae	@@121	;@5B121
@@120:	mov	ax, 1	;@5B123
	jmp	short @@122	;@5B126
@@121:	xor	ax, ax	;@5B128
@@122:	cwd	;@5B12A
	mov	word ptr [bp-4], dx	;@5B12B
	mov	word ptr [bp-6], ax	;@5B12E
	db	0E9h, 0ADh, 1	; jmp @@152	;@5B131
	mov	es, word ptr ds:[83A2h]	;@5B134
	mov	bx, word ptr es:[di+2]	;@5B138
	test	byte ptr [bx+9EAh], 20h	;@5B13C
	je	@@126	;@5B141
	mov	ax, word ptr [bp-4]	;@5B143
	mov	dx, word ptr [bp-6]	;@5B146
	cmp	ax, word ptr [bp-0Ah]	;@5B149
	jb	@@124	;@5B14C
	ja	@@123	;@5B14E
	cmp	dx, word ptr [bp-0Ch]	;@5B150
	jbe	@@124	;@5B153
@@123:	mov	ax, 1	;@5B155
	jmp	short @@125	;@5B158
@@124:	xor	ax, ax	;@5B15A
@@125:	cwd	;@5B15C
	mov	word ptr [bp-4], dx	;@5B15D
	mov	word ptr [bp-6], ax	;@5B160
	db	0E9h, 7Bh, 1	; jmp @@152	;@5B163
@@126:	mov	ax, word ptr [bp-4]	;@5B166
	mov	dx, word ptr [bp-6]	;@5B169
	cmp	ax, word ptr [bp-0Ah]	;@5B16C
	jl	@@128	;@5B16F
	jg	@@127	;@5B171
	cmp	dx, word ptr [bp-0Ch]	;@5B173
	jbe	@@128	;@5B176
@@127:	mov	ax, 1	;@5B178
	jmp	short @@129	;@5B17B
@@128:	xor	ax, ax	;@5B17D
@@129:	cwd	;@5B17F
	mov	word ptr [bp-4], dx	;@5B180
	mov	word ptr [bp-6], ax	;@5B183
	db	0E9h, 58h, 1	; jmp @@152	;@5B186
	mov	es, word ptr ds:[83A2h]	;@5B189
	mov	bx, word ptr es:[di+2]	;@5B18D
	test	byte ptr [bx+9EAh], 20h	;@5B191
	je	@@133	;@5B196
	mov	ax, word ptr [bp-4]	;@5B198
	mov	dx, word ptr [bp-6]	;@5B19B
	cmp	ax, word ptr [bp-0Ah]	;@5B19E
	ja	@@131	;@5B1A1
	jne	@@130	;@5B1A3
	cmp	dx, word ptr [bp-0Ch]	;@5B1A5
	ja	@@131	;@5B1A8
@@130:	mov	ax, 1	;@5B1AA
	jmp	short @@132	;@5B1AD
@@131:	xor	ax, ax	;@5B1AF
@@132:	cwd	;@5B1B1
	mov	word ptr [bp-4], dx	;@5B1B2
	mov	word ptr [bp-6], ax	;@5B1B5
	db	0E9h, 26h, 1	; jmp @@152	;@5B1B8
@@133:	mov	ax, word ptr [bp-4]	;@5B1BB
	mov	dx, word ptr [bp-6]	;@5B1BE
	cmp	ax, word ptr [bp-0Ah]	;@5B1C1
	jg	@@135	;@5B1C4
	jne	@@134	;@5B1C6
	cmp	dx, word ptr [bp-0Ch]	;@5B1C8
	ja	@@135	;@5B1CB
@@134:	mov	ax, 1	;@5B1CD
	jmp	short @@136	;@5B1D0
@@135:	xor	ax, ax	;@5B1D2
@@136:	cwd	;@5B1D4
	mov	word ptr [bp-4], dx	;@5B1D5
	mov	word ptr [bp-6], ax	;@5B1D8
	db	0E9h, 3, 1	; jmp @@152	;@5B1DB
	mov	es, word ptr ds:[83A2h]	;@5B1DE
	mov	bx, word ptr es:[di+2]	;@5B1E2
	test	byte ptr [bx+9EAh], 20h	;@5B1E6
	je	@@140	;@5B1EB
	mov	ax, word ptr [bp-4]	;@5B1ED
	mov	dx, word ptr [bp-6]	;@5B1F0
	cmp	ax, word ptr [bp-0Ah]	;@5B1F3
	jb	@@138	;@5B1F6
	jne	@@137	;@5B1F8
	cmp	dx, word ptr [bp-0Ch]	;@5B1FA
	jb	@@138	;@5B1FD
@@137:	mov	ax, 1	;@5B1FF
	jmp	short @@139	;@5B202
@@138:	xor	ax, ax	;@5B204
@@139:	cwd	;@5B206
	mov	word ptr [bp-4], dx	;@5B207
	mov	word ptr [bp-6], ax	;@5B20A
	db	0E9h, 0D1h, 0	; jmp @@152	;@5B20D
@@140:	mov	ax, word ptr [bp-4]	;@5B210
	mov	dx, word ptr [bp-6]	;@5B213
	cmp	ax, word ptr [bp-0Ah]	;@5B216
	jl	@@142	;@5B219
	jne	@@141	;@5B21B
	cmp	dx, word ptr [bp-0Ch]	;@5B21D
	jb	@@142	;@5B220
@@141:	mov	ax, 1	;@5B222
	jmp	short @@143	;@5B225
@@142:	xor	ax, ax	;@5B227
@@143:	cwd	;@5B229
	mov	word ptr [bp-4], dx	;@5B22A
	mov	word ptr [bp-6], ax	;@5B22D
	db	0E9h, 0AEh, 0	; jmp @@152	;@5B230
	cmp	word ptr [bp-6], 0	;@5B233
	je	@@144	;@5B237
	cmp	word ptr [bp-0Ch], 0	;@5B239
	je	@@144	;@5B23D
	mov	ax, 1	;@5B23F
	jmp	short @@145	;@5B242
@@144:	xor	ax, ax	;@5B244
@@145:	cwd	;@5B246
	mov	word ptr [bp-4], dx	;@5B247
	mov	word ptr [bp-6], ax	;@5B24A
	db	0E9h, 91h, 0	; jmp @@152	;@5B24D
	cmp	word ptr [bp-6], 0	;@5B250
	jne	@@146	;@5B254
	cmp	word ptr [bp-0Ch], 0	;@5B256
	je	@@147	;@5B25A
@@146:	mov	ax, 1	;@5B25C
	jmp	short @@148	;@5B25F
@@147:	xor	ax, ax	;@5B261
@@148:	cwd	;@5B263
	mov	word ptr [bp-4], dx	;@5B264
	mov	word ptr [bp-6], ax	;@5B267
	db	0EBh, 75h	; jmp short @@152	;@5B26A
	mov	es, word ptr ds:[83A2h]	;@5B26C
	cmp	word ptr es:[si+2], 0Dh	;@5B270
	jne	@@149	;@5B275
	mov	ax, word ptr [bp-6]	;@5B277
	sub	ax, word ptr [bp-0Ch]	;@5B27A
	cwd	;@5B27D
	mov	word ptr [bp-4], dx	;@5B27E
	mov	word ptr [bp-6], ax	;@5B281
	db	0EBh, 5Bh	; jmp short @@152	;@5B284
@@149:	mov	es, word ptr ds:[83A2h]	;@5B286
	cmp	word ptr es:[si+2], 10h	;@5B28A
	jne	@@150	;@5B28F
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
	db	0EBh, 20h	; jmp short @@152	;@5B2BF
@@150:	mov	ax, word ptr [bp-6]	;@5B2C1
	and	ax, 0FFFFh	;@5B2C4
	xor	dx, dx	;@5B2C7
	mov	bx, word ptr [bp-0Ch]	;@5B2C9
	db	81h, 0E3h, 0FFh, 0FFh	; and bx, 0FFFFh	;@5B2CC
	db	2Bh, 0C3h	; sub ax, bx	;@5B2D0
	sbb	dx, 0	;@5B2D2
	mov	word ptr [bp-4], dx	;@5B2D5
	mov	word ptr [bp-6], ax	;@5B2D8
	jmp	short @@152	;@5B2DB
@@151:	mov	ax, si	;@5B2DD
	jmp	short @@154	;@5B2DF
@@152:	mov	es, word ptr ds:[83A2h]	;@5B2E1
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
@@153:	mov	ax, di	;@5B30F
@@154:	pop	di	;@5B311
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
L5B83B:	push	bp	;@5B83B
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
L5B890:	push	bp	;@5B890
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
	db	9Ah, 2Ah, 0, 40h, 4	; lcall 0x440, 0x2a	;@5B8C8
	push	ax	;@5B8CD
	call	RETYPE_POINTER_TREE	;@5B8CE
	push	si	;@5B8D1
	push	cs	;@5B8D2
	call	L5A4D2	;@5B8D3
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
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@5B960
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
	db	9Ah, 2Fh, 0, 0, 4	; lcall 0x400, 0x2f	;@5BA27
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
	db	0E9h, 0B3h, 3	; jmp @@41	;@5BD83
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
	db	0E9h, 7Fh, 3	; jmp @@41	;@5BDB7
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
@@19:	db	0E9h, 95h, 2	; jmp @@41	;@5BEA1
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
@@29:	db	0E9h, 7Eh, 1	; jmp @@41	;@5BFB8
@@30:	or	si, si	;@5BFBB
	je	@@31	;@5BFBD
	push	di	;@5BFBF
	db	0E8h, 29h, 3	; call REPORT_MULTIPLE_DECLARATION	;@5BFC0
	db	0E9h, 73h, 1	; jmp @@41	;@5BFC3
@@31:	mov	ax, word ptr [bp+10h]	;@5BFC6
	cmp	ax, word ptr ds:[8810h]	;@5BFC9
	je	@@32	;@5BFCD
	db	0E9h, 0D9h, 0	; jmp @@38	;@5BFCF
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
	db	77h, 36h	; ja @@37	;@5C070
	shl	bx, 1	;@5C072
	jmp	word ptr cs:[bx+5A3h]	;@5C074
	mov	es, word ptr ds:[65DEh]	;@5C079
	db	26h, 81h, 4Ch, 6, 40h, 0	; or word ptr es:[si+6], 40h	;@5C07D
	db	0E9h, 0B3h, 0	; jmp @@41	;@5C083
	jmp	short @@36	;@5C086
	cmp	word ptr [bp-4], 0	;@5C088
	je	@@37	;@5C08C
	mov	es, word ptr ds:[65DEh]	;@5C08E
	mov	word ptr es:[si+0Ch], 0FFFFh	;@5C092
	db	0E9h, 9Eh, 0	; jmp @@41	;@5C098
@@36:	mov	es, word ptr ds:[65DEh]	;@5C09B
	or	word ptr es:[si+6], 0C0h	;@5C09F
	db	0E9h, 91h, 0	; jmp @@41	;@5C0A5
@@37:	db	0E9h, 8Eh, 0	; jmp @@41	;@5C0A8
@@38:	push	ds	;@5C0AB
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
	je	@@40	;@5C117
	cmp	ax, 8	;@5C119
	je	@@39	;@5C11C
	cmp	ax, 9	;@5C11E
	je	@@39	;@5C121
	db	0EBh, 14h	; jmp short @@41	;@5C123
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
	jmp	@@29	;@5C744
@@24:	mov	es, word ptr ds:[65DEh]	;@5C747
	mov	ax, word ptr es:[si+8]	;@5C74B
	mov	word ptr [bp-2], ax	;@5C74F
	mov	al, byte ptr es:[si+5]	;@5C752
	mov	ah, 0	;@5C756
	dec	ax	;@5C758
	mov	bx, ax	;@5C759
	cmp	bx, 9	;@5C75B
	jbe	@@25	;@5C75E
	jmp	@@27	;@5C760
@@25:	shl	bx, 1	;@5C763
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
	jmp	@@28	;@5C784
	mov	es, word ptr ds:[65DEh]	;@5C787
	cmp	word ptr es:[si+8], 0	;@5C78B
	jne	@@26	;@5C790
	mov	ax, 3	;@5C792
	push	ax	;@5C795
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@5C796
	inc	sp	;@5C79B
	inc	sp	;@5C79C
@@26:	mov	ax, 1	;@5C79D
	push	ax	;@5C7A0
	push	word ptr [bp-2]	;@5C7A1
	push	si	;@5C7A4
	xor	ax, ax	;@5C7A5
	push	ax	;@5C7A7
	mov	es, word ptr ds:[65DEh]	;@5C7A8
	push	word ptr es:[si+6]	;@5C7AC
	call	dword ptr ds:[82D8h]	;@5C7B0
	mov	di, ax	;@5C7B4
	jmp	short @@28	;@5C7B6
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
	jmp	short @@28	;@5C7D1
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
	jmp	short @@28	;@5C7ED
@@27:	mov	ax, 10h	;@5C7EF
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
	jmp	short @@29	;@5C804
@@28:	mov	ax, di	;@5C806
@@29:	pop	di	;@5C808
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
	je	@@30	;@5C84D
	mov	es, word ptr ds:[65DEh]	;@5C84F
	or	word ptr es:[si+6], 80h	;@5C853
	db	0EBh, 56h	; jmp short @@35	;@5C859
@@30:	mov	di, 80h	;@5C85B
	mov	al, byte ptr ds:[1711h]	;@5C85E
	cbw	;@5C861
	or	ax, ax	;@5C862
	db	75h, 4	; jne @@31	;@5C864
	db	81h, 0CFh, 10h, 0	; or di, 10h	;@5C866
@@31:	db	83h, 7Eh, 6, 0	; cmp word ptr [bp+6], 0	;@5C86A
	je	@@32	;@5C86E
	or	di, 400h	;@5C870
@@32:	push	ds	;@5C874
	push	word ptr [bp+8]	;@5C875
	push	ds	;@5C878
	mov	ax, 35FEh	;@5C879
	push	ax	;@5C87C
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@5C87D
	or	ax, ax	;@5C882
	je	@@33	;@5C884
	mov	ax, word ptr ds:[7A04h]	;@5C886
	jmp	short @@34	;@5C889
@@33:	mov	ax, 6	;@5C88B
	push	ax	;@5C88E
	call	dword ptr ds:[8324h]	;@5C88F
@@34:	mov	word ptr [bp-4], ax	;@5C893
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
@@35:	mov	ax, si	;@5C8B1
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
	jmp	short @@37	;@5C918
@@36:	mov	es, word ptr ds:[65B6h]	;@5C91A
	mov	si, word ptr es:[si+7]	;@5C91E
@@37:	mov	es, word ptr ds:[65B6h]	;@5C922
	cmp	byte ptr es:[si], 11h	;@5C926
	je	@@36	;@5C92A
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
	jmp	@@45	;@5CC60
@@4:	jg	@@9	;@5CC63
	cmp	bx, 31h	;@5CC65
	jne	@@5	;@5CC68
	jmp	@@157	;@5CC6A
@@5:	jg	@@7	;@5CC6D
	cmp	bx, 7	;@5CC6F
	jbe	@@6	;@5CC72
	db	0E9h, 9Bh, 10h	; jmp @@164	;@5CC74
@@6:	shl	bx, 1	;@5CC77
	jmp	word ptr cs:[bx+1333h]	;@5CC79
@@7:	sub	bx, 57h	;@5CC7E
	cmp	bx, 3	;@5CC81
	jbe	@@8	;@5CC84
	db	0E9h, 89h, 10h	; jmp @@164	;@5CC86
@@8:	shl	bx, 1	;@5CC89
	jmp	word ptr cs:[bx+132Bh]	;@5CC8B
@@9:	sub	bx, 5Ch	;@5CC90
	cmp	bx, 7	;@5CC93
	jbe	@@10	;@5CC96
	db	0E9h, 77h, 10h	; jmp @@164	;@5CC98
@@10:	shl	bx, 1	;@5CC9B
	jmp	word ptr cs:[bx+131Bh]	;@5CC9D
	les	bx, dword ptr [bp+4]	;@5CCA2
	mov	word ptr es:[bx], 1	;@5CCA5
	cmp	byte ptr ds:[7A19h], 0	;@5CCAA
	je	@@11	;@5CCAF
	mov	byte ptr ds:[7A19h], 0	;@5CCB1
	mov	ax, word ptr ds:[847Ch]	;@5CCB6
	jmp	short @@12	;@5CCB9
@@11:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5CCBB
@@12:	mov	ax, 3	;@5CCC0
	push	ax	;@5CCC3
	db	9Ah, 25h, 0, 0, 4	; lcall 0x400, 0x25	;@5CCC4
	or	ax, ax	;@5CCC9
	jne	@@13	;@5CCCB
	db	0E9h, 0B2h, 10h	; jmp @@166	;@5CCCD
@@13:	mov	ax, word ptr ds:[7A0Eh]	;@5CCD0
	or	ax, word ptr ds:[7A10h]	;@5CCD3
	jne	@@14	;@5CCD7
	mov	ax, 0F5h	;@5CCD9
	push	ax	;@5CCDC
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5CCDD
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
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5CD0E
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
@@21:	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5CD4A
	mov	word ptr [bp-4], ax	;@5CD4F
	push	ds	;@5CD52
	mov	ax, 88A4h	;@5CD53
	push	ax	;@5CD56
	mov	ax, 8	;@5CD57
	push	ax	;@5CD5A
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@5CD5B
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
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5CDAD
	jmp	@@1	;@5CDB2
	les	bx, dword ptr [bp+4]	;@5CDB5
	mov	word ptr es:[bx], 1	;@5CDB8
	cmp	byte ptr ds:[7A19h], 0	;@5CDBD
	je	@@24	;@5CDC2
	mov	byte ptr ds:[7A19h], 0	;@5CDC4
	mov	ax, word ptr ds:[847Ch]	;@5CDC9
	jmp	short @@25	;@5CDCC
@@24:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5CDCE
@@25:	cmp	ax, 21h	;@5CDD3
	je	@@26	;@5CDD6
	mov	ax, 17h	;@5CDD8
	push	ax	;@5CDDB
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5CDDC
	inc	sp	;@5CDE1
	inc	sp	;@5CDE2
	mov	byte ptr ds:[7A19h], 1	;@5CDE3
	jmp	@@1	;@5CDE8
@@26:	mov	ax, word ptr ds:[7A0Eh]	;@5CDEB
	or	ax, word ptr ds:[7A10h]	;@5CDEE
	jne	@@27	;@5CDF2
	mov	ax, 42h	;@5CDF4
	push	ax	;@5CDF7
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5CDF8
	inc	sp	;@5CDFD
	inc	sp	;@5CDFE
	jmp	@@1	;@5CDFF
@@27:	cmp	word ptr ds:[7A14h], 0	;@5CE02
	je	@@28	;@5CE07
	mov	ax, 0A8h	;@5CE09
	push	ax	;@5CE0C
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5CE0D
	inc	sp	;@5CE12
	inc	sp	;@5CE13
	jmp	@@1	;@5CE14
@@28:	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5CE17
	mov	word ptr ds:[7A14h], ax	;@5CE1C
	push	word ptr ds:[60F8h]	;@5CE1F
	push	word ptr ds:[7A14h]	;@5CE23
	push	word ptr ds:[7A08h]	;@5CE27
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5CE2B
	jmp	@@1	;@5CE30
	mov	byte ptr ds:[7A19h], 1	;@5CE33
	mov	ax, 0EAh	;@5CE38
	push	ax	;@5CE3B
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5CE3C
	inc	sp	;@5CE41
	inc	sp	;@5CE42
	db	0E9h, 3Ch, 0Fh	; jmp @@166	;@5CE43
	push	word ptr [bp+6]	;@5CE46
	push	word ptr [bp+4]	;@5CE49
	call	WARN_IF_UNREACHABLE	;@5CE4C
	db	9Ah, 2Fh, 0, 0A8h, 3	; lcall 0x3a8, 0x2f	;@5CE4F
	db	0E9h, 2Bh, 0Fh	; jmp @@166	;@5CE54
	mov	ax, 7Fh	;@5CE57
	push	ax	;@5CE5A
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5CE5B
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
@@29:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5CE87
@@30:	cmp	ax, 1	;@5CE8C
	je	@@31	;@5CE8F
	push	word ptr [bp-1Ch]	;@5CE91
	push	word ptr [bp-1Eh]	;@5CE94
	mov	ax, 3Eh	;@5CE97
	push	ax	;@5CE9A
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5CE9B
	add	sp, 6	;@5CEA0
	db	0E9h, 0DCh, 0Eh	; jmp @@166	;@5CEA3
@@31:	cmp	byte ptr ds:[7A19h], 0	;@5CEA6
	je	@@32	;@5CEAB
	mov	byte ptr ds:[7A19h], 0	;@5CEAD
	mov	ax, word ptr ds:[847Ch]	;@5CEB2
	jmp	short @@33	;@5CEB5
@@32:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5CEB7
@@33:	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5CEBC
	mov	word ptr [bp-4], ax	;@5CEC1
	xor	ax, ax	;@5CEC4
	push	ax	;@5CEC6
	push	ax	;@5CEC7
	db	9Ah, 2Ah, 0, 0, 4	; lcall 0x400, 0x2a	;@5CEC8
	mov	si, ax	;@5CECD
	or	si, si	;@5CECF
	jne	@@34	;@5CED1
	db	0E9h, 0ACh, 0Eh	; jmp @@166	;@5CED3
@@34:	push	si	;@5CED6
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@5CED7
	mov	si, ax	;@5CEDC
	push	si	;@5CEDE
	nop	;@5CEDF
	push	cs	;@5CEE0
	db	0E8h, 58h, 11h	; call L5E03C	;@5CEE1
	push	si	;@5CEE4
	push	word ptr [bp-4]	;@5CEE5
	push	word ptr [bp-22h]	;@5CEE8
	push	word ptr [bp-24h]	;@5CEEB
	push	word ptr ds:[847Fh]	;@5CEEE
	push	word ptr ds:[8481h]	;@5CEF2
	db	0E8h, 22h, 0Fh	; call BRANCH_IF_FALSE	;@5CEF6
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
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5CF20
	add	sp, 6	;@5CF25
	db	0E9h, 57h, 0Eh	; jmp @@166	;@5CF28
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
@@38:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5CF51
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
@@41:	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5CF79
	mov	word ptr [bp-6], ax	;@5CF7E
	push	word ptr [bp-6]	;@5CF81
	push	word ptr [bp-22h]	;@5CF84
	push	word ptr [bp-24h]	;@5CF87
	xor	ax, ax	;@5CF8A
	push	ax	;@5CF8C
	push	ax	;@5CF8D
	db	0E8h, 77h, 0Fh	; call EMIT_JUMP	;@5CF8E
	push	word ptr ds:[60F8h]	;@5CF91
	push	word ptr [bp-4]	;@5CF95
	push	word ptr ds:[7A08h]	;@5CF98
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5CF9C
	push	word ptr [bp+6]	;@5CFA1
	push	word ptr [bp+4]	;@5CFA4
	call	PARSE_STATEMENT_C	;@5CFA7
	push	word ptr ds:[60F8h]	;@5CFAA
	push	word ptr [bp-6]	;@5CFAE
	push	word ptr ds:[7A08h]	;@5CFB1
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5CFB5
	cmp	word ptr [bp-2Eh], 0	;@5CFBA
	jle	@@42	;@5CFBE
	les	bx, dword ptr [bp+4]	;@5CFC0
	mov	ax, word ptr [bp-30h]	;@5CFC3
	mov	word ptr es:[bx], ax	;@5CFC6
	db	0E9h, 0B6h, 0Dh	; jmp @@166	;@5CFC9
@@42:	les	bx, dword ptr [bp+4]	;@5CFCC
	mov	ax, word ptr [bp-30h]	;@5CFCF
	or	word ptr es:[bx], ax	;@5CFD2
	db	0E9h, 0AAh, 0Dh	; jmp @@166	;@5CFD5
@@43:	cmp	word ptr [bp-2Eh], 0	;@5CFD8
	jg	@@44	;@5CFDC
	les	bx, dword ptr [bp+4]	;@5CFDE
	mov	word ptr es:[bx], 1	;@5CFE1
@@44:	mov	byte ptr ds:[7A19h], 1	;@5CFE6
	push	word ptr ds:[60F8h]	;@5CFEB
	push	word ptr [bp-4]	;@5CFEF
	push	word ptr ds:[7A08h]	;@5CFF2
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5CFF6
	db	0E9h, 84h, 0Dh	; jmp @@166	;@5CFFB
@@45:	push	word ptr [bp+6]	;@5CFFE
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
	je	@@46	;@5D041
	mov	byte ptr ds:[7A19h], 0	;@5D043
	mov	ax, word ptr ds:[847Ch]	;@5D048
	jmp	short @@47	;@5D04B
@@46:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D04D
@@47:	cmp	ax, 1	;@5D052
	je	@@48	;@5D055
	push	word ptr [bp-1Ch]	;@5D057
	push	word ptr [bp-1Eh]	;@5D05A
	mov	ax, 3Eh	;@5D05D
	push	ax	;@5D060
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D061
	add	sp, 6	;@5D066
	db	0E9h, 16h, 0Dh	; jmp @@166	;@5D069
@@48:	cmp	byte ptr ds:[7A19h], 0	;@5D06C
	je	@@49	;@5D071
	mov	byte ptr ds:[7A19h], 0	;@5D073
	mov	ax, word ptr ds:[847Ch]	;@5D078
	jmp	short @@50	;@5D07B
@@49:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D07D
@@50:	cmp	ax, 7	;@5D082
	je	@@52	;@5D085
	xor	ax, ax	;@5D087
	push	ax	;@5D089
	push	ax	;@5D08A
	db	9Ah, 2Ah, 0, 0, 4	; lcall 0x400, 0x2a	;@5D08B
	mov	si, ax	;@5D090
	or	si, si	;@5D092
	jne	@@51	;@5D094
	db	0E9h, 0E9h, 0Ch	; jmp @@166	;@5D096
@@51:	push	si	;@5D099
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
	je	@@53	;@5D0DF
	push	word ptr [bp-1Ch]	;@5D0E1
	push	word ptr [bp-1Eh]	;@5D0E4
	mov	ax, 40h	;@5D0E7
	push	ax	;@5D0EA
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D0EB
	add	sp, 6	;@5D0F0
	db	0E9h, 8Ch, 0Ch	; jmp @@166	;@5D0F3
@@52:	mov	word ptr [bp-22h], 0	;@5D0F6
@@53:	call	ENTER_LOOP_WEIGHT	;@5D0FB
	cmp	byte ptr ds:[7A19h], 0	;@5D0FE
	je	@@54	;@5D103
	mov	byte ptr ds:[7A19h], 0	;@5D105
	mov	ax, word ptr ds:[847Ch]	;@5D10A
	jmp	short @@55	;@5D10D
@@54:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D10F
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
	db	9Ah, 2Ah, 0, 0, 4	; lcall 0x400, 0x2a	;@5D141
	mov	si, ax	;@5D146
	or	si, si	;@5D148
	jne	@@58	;@5D14A
	db	0E9h, 33h, 0Ch	; jmp @@166	;@5D14C
@@58:	cmp	word ptr ds:[847Ch], 7	;@5D14F
	je	@@59	;@5D154
	push	word ptr [bp-1Ch]	;@5D156
	push	word ptr [bp-1Eh]	;@5D159
	mov	ax, 40h	;@5D15C
	push	ax	;@5D15F
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D160
	add	sp, 6	;@5D165
	db	0E9h, 17h, 0Ch	; jmp @@166	;@5D168
@@59:	cmp	word ptr [bp-26h], 0	;@5D16B
	je	@@60	;@5D16F
	mov	ax, word ptr ds:[847Fh]	;@5D171
	mov	word ptr [bp-2Ah], ax	;@5D174
	mov	ax, word ptr ds:[8481h]	;@5D177
	mov	word ptr [bp-2Ch], ax	;@5D17A
	jmp	short @@61	;@5D17D
@@60:	mov	word ptr [bp-2Ah], 0	;@5D17F
@@61:	push	si	;@5D184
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
	jne	@@62	;@5D19D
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
@@65:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D1DF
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
	db	9Ah, 2Ah, 0, 0, 4	; lcall 0x400, 0x2a	;@5D215
	mov	word ptr [bp-0Ch], ax	;@5D21A
	cmp	word ptr [bp-0Ch], 0	;@5D21D
	jne	@@71	;@5D221
	db	0E9h, 5Ch, 0Bh	; jmp @@166	;@5D223
@@71:	cmp	word ptr ds:[847Ch], 2	;@5D226
	je	@@72	;@5D22B
	push	word ptr [bp-1Ch]	;@5D22D
	push	word ptr [bp-1Eh]	;@5D230
	mov	ax, 3Fh	;@5D233
	push	ax	;@5D236
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D237
	add	sp, 6	;@5D23C
	db	0E9h, 40h, 0Bh	; jmp @@166	;@5D23F
@@72:	push	word ptr [bp-0Ch]	;@5D242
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
	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5D2A7
	mov	word ptr [bp-4], ax	;@5D2AC
	push	word ptr [bp-4]	;@5D2AF
	xor	ax, ax	;@5D2B2
	push	ax	;@5D2B4
	push	ax	;@5D2B5
	push	ax	;@5D2B6
	push	ax	;@5D2B7
	db	0E8h, 4Dh, 0Ch	; call EMIT_JUMP	;@5D2B8
@@76:	push	word ptr ds:[60F8h]	;@5D2BB
	push	word ptr [bp-6]	;@5D2BF
	push	word ptr ds:[7A08h]	;@5D2C2
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D2C6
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
	db	9Ah, 52h, 0, 90h, 4	; lcall 0x490, 0x52	;@5D2FC
@@78:	mov	ax, word ptr [bp-1Ah]	;@5D301
	or	word ptr ds:[7A16h], ax	;@5D304
	push	word ptr ds:[60F8h]	;@5D308
	push	word ptr [bp-36h]	;@5D30C
	push	word ptr ds:[7A08h]	;@5D30F
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D313
	cmp	word ptr [bp-0Ah], 0	;@5D318
	je	@@79	;@5D31C
	push	word ptr ds:[60F8h]	;@5D31E
	push	word ptr [bp-0Ah]	;@5D322
	push	word ptr ds:[7A08h]	;@5D325
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D329
@@79:	cmp	word ptr [bp-2], 0	;@5D32E
	jne	@@80	;@5D332
	push	word ptr ds:[60F8h]	;@5D334
	push	word ptr [bp-4]	;@5D338
	push	word ptr ds:[7A08h]	;@5D33B
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D33F
	push	word ptr ds:[60F8h]	;@5D344
	push	word ptr [bp-8]	;@5D348
	push	word ptr ds:[7A08h]	;@5D34B
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D34F
	jmp	short @@81	;@5D354
@@80:	cmp	word ptr [bp-2], 0	;@5D356
	jle	@@81	;@5D35A
	push	word ptr [bp-6]	;@5D35C
	xor	ax, ax	;@5D35F
	push	ax	;@5D361
	push	ax	;@5D362
	push	ax	;@5D363
	push	ax	;@5D364
	db	0E8h, 0A0h, 0Bh	; call EMIT_JUMP	;@5D365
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
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D393
	db	0E9h, 0E7h, 9	; jmp @@166	;@5D398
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
	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5D3C7
	mov	word ptr [bp-36h], ax	;@5D3CC
	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5D3CF
	mov	word ptr [bp-38h], ax	;@5D3D4
	mov	byte ptr [bp-33h], 0	;@5D3D7
	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5D3DB
	mov	word ptr [bp-4], ax	;@5D3E0
	push	word ptr ds:[60F8h]	;@5D3E3
	push	word ptr [bp-4]	;@5D3E7
	push	word ptr ds:[7A08h]	;@5D3EA
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D3EE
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
	db	9Ah, 52h, 0, 90h, 4	; lcall 0x490, 0x52	;@5D429
@@83:	mov	ax, word ptr [bp-1Ah]	;@5D42E
	or	word ptr ds:[7A16h], ax	;@5D431
	cmp	byte ptr ds:[7A19h], 0	;@5D435
	je	@@84	;@5D43A
	mov	byte ptr ds:[7A19h], 0	;@5D43C
	mov	ax, word ptr ds:[847Ch]	;@5D441
	jmp	short @@85	;@5D444
@@84:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D446
@@85:	cmp	ax, 5Ch	;@5D44B
	je	@@86	;@5D44E
	xor	ax, ax	;@5D450
	xor	dx, dx	;@5D452
	push	ax	;@5D454
	push	dx	;@5D455
	mov	ax, 0FBh	;@5D456
	push	ax	;@5D459
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D45A
	add	sp, 6	;@5D45F
	db	0E9h, 1Dh, 9	; jmp @@166	;@5D462
@@86:	mov	ax, word ptr ds:[847Fh]	;@5D465
	mov	word ptr [bp-22h], ax	;@5D468
	mov	ax, word ptr ds:[8481h]	;@5D46B
	mov	word ptr [bp-24h], ax	;@5D46E
	cmp	byte ptr ds:[7A19h], 0	;@5D471
	je	@@87	;@5D476
	mov	byte ptr ds:[7A19h], 0	;@5D478
	mov	ax, word ptr ds:[847Ch]	;@5D47D
	jmp	short @@88	;@5D480
@@87:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D482
@@88:	cmp	ax, 1	;@5D487
	je	@@89	;@5D48A
	push	word ptr [bp-1Ch]	;@5D48C
	push	word ptr [bp-1Eh]	;@5D48F
	mov	ax, 3Eh	;@5D492
	push	ax	;@5D495
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D496
	add	sp, 6	;@5D49B
	db	0E9h, 0E1h, 8	; jmp @@166	;@5D49E
@@89:	cmp	byte ptr ds:[7A19h], 0	;@5D4A1
	je	@@90	;@5D4A6
	mov	byte ptr ds:[7A19h], 0	;@5D4A8
	mov	ax, word ptr ds:[847Ch]	;@5D4AD
	jmp	short @@91	;@5D4B0
@@90:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D4B2
@@91:	mov	ax, word ptr [bp-3Eh]	;@5D4B7
	mov	dx, word ptr [bp-40h]	;@5D4BA
	mov	word ptr ds:[7A0Ch], ax	;@5D4BD
	mov	word ptr ds:[7A0Ah], dx	;@5D4C0
	push	word ptr ds:[60F8h]	;@5D4C4
	push	word ptr [bp-36h]	;@5D4C8
	push	word ptr ds:[7A08h]	;@5D4CB
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D4CF
	xor	ax, ax	;@5D4D4
	push	ax	;@5D4D6
	push	ax	;@5D4D7
	db	9Ah, 2Ah, 0, 0, 4	; lcall 0x400, 0x2a	;@5D4D8
	mov	si, ax	;@5D4DD
	or	si, si	;@5D4DF
	jne	@@92	;@5D4E1
	db	0E9h, 9Ch, 8	; jmp @@166	;@5D4E3
@@92:	push	si	;@5D4E6
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@5D4E7
	mov	si, ax	;@5D4EC
	push	si	;@5D4EE
	nop	;@5D4EF
	push	cs	;@5D4F0
	db	0E8h, 48h, 0Bh	; call L5E03C	;@5D4F1
	push	si	;@5D4F4
	push	word ptr [bp-4]	;@5D4F5
	push	word ptr [bp-22h]	;@5D4F8
	push	word ptr [bp-24h]	;@5D4FB
	push	word ptr ds:[847Fh]	;@5D4FE
	push	word ptr ds:[8481h]	;@5D502
	db	0E8h, 8Bh, 9	; call BRANCH_IF_TRUE	;@5D506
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
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D529
	cmp	word ptr ds:[847Ch], 2	;@5D52E
	je	@@94	;@5D533
	push	word ptr [bp-1Ch]	;@5D535
	push	word ptr [bp-1Eh]	;@5D538
	mov	ax, 3Fh	;@5D53B
	push	ax	;@5D53E
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D53F
	add	sp, 6	;@5D544
	db	0E9h, 38h, 8	; jmp @@166	;@5D547
@@94:	cmp	byte ptr ds:[7A19h], 0	;@5D54A
	je	@@95	;@5D54F
	mov	byte ptr ds:[7A19h], 0	;@5D551
	mov	ax, word ptr ds:[847Ch]	;@5D556
	jmp	short @@96	;@5D559
@@95:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D55B
@@96:	cmp	ax, 7	;@5D560
	jne	@@97	;@5D563
	db	0E9h, 1Ah, 8	; jmp @@166	;@5D565
@@97:	push	word ptr [bp-1Ch]	;@5D568
	push	word ptr [bp-1Eh]	;@5D56B
	mov	ax, 40h	;@5D56E
	push	ax	;@5D571
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D572
	add	sp, 6	;@5D577
	db	0E9h, 5, 8	; jmp @@166	;@5D57A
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
@@98:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D59F
@@99:	cmp	ax, 1	;@5D5A4
	je	@@100	;@5D5A7
	push	word ptr [bp-1Ch]	;@5D5A9
	push	word ptr [bp-1Eh]	;@5D5AC
	mov	ax, 3Eh	;@5D5AF
	push	ax	;@5D5B2
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D5B3
	add	sp, 6	;@5D5B8
	db	0E9h, 0C4h, 7	; jmp @@166	;@5D5BB
@@100:	cmp	byte ptr ds:[7A19h], 0	;@5D5BE
	je	@@101	;@5D5C3
	mov	byte ptr ds:[7A19h], 0	;@5D5C5
	mov	ax, word ptr ds:[847Ch]	;@5D5CA
	jmp	short @@102	;@5D5CD
@@101:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D5CF
@@102:	mov	ax, word ptr ds:[7A0Ch]	;@5D5D4
	mov	dx, word ptr ds:[7A0Ah]	;@5D5D7
	mov	word ptr [bp-3Eh], ax	;@5D5DB
	mov	word ptr [bp-40h], dx	;@5D5DE
	mov	byte ptr [bp-34h], 5Ch	;@5D5E1
	lea	ax, [bp-40h]	;@5D5E5
	mov	word ptr ds:[7A0Ch], ss	;@5D5E8
	mov	word ptr ds:[7A0Ah], ax	;@5D5EC
	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5D5EF
	mov	word ptr [bp-36h], ax	;@5D5F4
	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5D5F7
	mov	word ptr [bp-38h], ax	;@5D5FC
	mov	byte ptr [bp-33h], 0	;@5D5FF
	les	bx, dword ptr [bp+4]	;@5D603
	mov	word ptr es:[bx], 1	;@5D606
	xor	ax, ax	;@5D60B
	push	ax	;@5D60D
	push	ax	;@5D60E
	db	9Ah, 2Ah, 0, 0, 4	; lcall 0x400, 0x2a	;@5D60F
	mov	si, ax	;@5D614
	or	si, si	;@5D616
	jne	@@103	;@5D618
	db	0E9h, 65h, 7	; jmp @@166	;@5D61A
@@103:	cmp	word ptr ds:[847Ch], 2	;@5D61D
	je	@@104	;@5D622
	push	word ptr [bp-1Ch]	;@5D624
	push	word ptr [bp-1Eh]	;@5D627
	mov	ax, 3Fh	;@5D62A
	push	ax	;@5D62D
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D62E
	add	sp, 6	;@5D633
	db	0E9h, 49h, 7	; jmp @@166	;@5D636
@@104:	call	ENTER_LOOP_WEIGHT	;@5D639
	push	si	;@5D63C
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@5D63D
	mov	si, ax	;@5D642
	push	si	;@5D644
	db	0E8h, 6Bh, 7	; call CLASSIFY_CONDITION	;@5D645
	mov	word ptr [bp-2], ax	;@5D648
	cmp	word ptr [bp-2], 0	;@5D64B
	jg	@@105	;@5D64F
	push	word ptr [bp-36h]	;@5D651
	xor	ax, ax	;@5D654
	push	ax	;@5D656
	push	ax	;@5D657
	push	ax	;@5D658
	push	ax	;@5D659
	db	0E8h, 0ABh, 8	; call EMIT_JUMP	;@5D65A
@@105:	cmp	word ptr [bp-2], 0	;@5D65D
	jl	@@106	;@5D661
	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5D663
	mov	word ptr [bp-4], ax	;@5D668
	push	word ptr ds:[60F8h]	;@5D66B
	push	word ptr [bp-4]	;@5D66F
	push	word ptr ds:[7A08h]	;@5D672
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D676
@@106:	push	si	;@5D67B
	nop	;@5D67C
	push	cs	;@5D67D
	db	0E8h, 0BBh, 9	; call L5E03C	;@5D67E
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
	db	9Ah, 48h, 0, 90h, 4	; lcall 0x490, 0x48	;@5D69D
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
	db	9Ah, 52h, 0, 90h, 4	; lcall 0x490, 0x52	;@5D6E9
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
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D710
	cmp	word ptr [bp-2], 0	;@5D715
	jne	@@111	;@5D719
	push	word ptr ds:[60F8h]	;@5D71B
	push	word ptr [bp-8]	;@5D71F
	push	word ptr ds:[7A08h]	;@5D722
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D726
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
	db	0E8h, 0C5h, 7	; call EMIT_JUMP	;@5D740
@@112:	mov	al, byte ptr [bp-33h]	;@5D743
	cbw	;@5D746
	les	bx, dword ptr [bp+4]	;@5D747
	mov	word ptr es:[bx], ax	;@5D74A
	push	word ptr ds:[60F8h]	;@5D74D
	push	word ptr [bp-38h]	;@5D751
	push	word ptr ds:[7A08h]	;@5D754
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D758
	db	0E9h, 22h, 6	; jmp @@166	;@5D75D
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
@@113:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D782
@@114:	cmp	ax, 1	;@5D787
	je	@@115	;@5D78A
	push	word ptr [bp-1Ch]	;@5D78C
	push	word ptr [bp-1Eh]	;@5D78F
	mov	ax, 3Eh	;@5D792
	push	ax	;@5D795
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D796
	add	sp, 6	;@5D79B
	db	0E9h, 0E1h, 5	; jmp @@166	;@5D79E
@@115:	cmp	byte ptr ds:[7A19h], 0	;@5D7A1
	je	@@116	;@5D7A6
	mov	byte ptr ds:[7A19h], 0	;@5D7A8
	mov	ax, word ptr ds:[847Ch]	;@5D7AD
	jmp	short @@117	;@5D7B0
@@116:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D7B2
@@117:	xor	ax, ax	;@5D7B7
	push	ax	;@5D7B9
	push	ax	;@5D7BA
	db	9Ah, 2Ah, 0, 0, 4	; lcall 0x400, 0x2a	;@5D7BB
	mov	si, ax	;@5D7C0
	or	si, si	;@5D7C2
	jne	@@118	;@5D7C4
	db	0E9h, 0B9h, 5	; jmp @@166	;@5D7C6
@@118:	mov	es, word ptr ds:[83A2h]	;@5D7C9
	cmp	word ptr es:[si+2], 7	;@5D7CD
	je	@@119	;@5D7D2
	cmp	word ptr es:[si+2], 8	;@5D7D4
	je	@@119	;@5D7D9
	cmp	word ptr es:[si+2], 6	;@5D7DB
	je	@@119	;@5D7E0
	push	si	;@5D7E2
	push	word ptr ds:[79FEh]	;@5D7E3
	db	9Ah, 52h, 0, 0, 4	; lcall 0x400, 0x52	;@5D7E7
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
	db	0E8h, 30h, 8	; call L5E03C	;@5D809
	push	si	;@5D80C
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@5D80D
	mov	si, ax	;@5D812
	push	si	;@5D814
	push	word ptr [bp-22h]	;@5D815
	push	word ptr [bp-24h]	;@5D818
	push	word ptr ds:[847Fh]	;@5D81B
	push	word ptr ds:[8481h]	;@5D81F
	db	9Ah, 70h, 0, 90h, 4	; lcall 0x490, 0x70	;@5D823
	mov	word ptr [bp-4], ax	;@5D828
	push	word ptr ds:[60F8h]	;@5D82B
	push	word ptr [bp-4]	;@5D82F
	push	word ptr ds:[7A08h]	;@5D832
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D836
	cmp	word ptr ds:[847Ch], 2	;@5D83B
	je	@@120	;@5D840
	push	word ptr [bp-1Ch]	;@5D842
	push	word ptr [bp-1Eh]	;@5D845
	mov	ax, 3Fh	;@5D848
	push	ax	;@5D84B
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D84C
	add	sp, 6	;@5D851
	db	0E9h, 2Bh, 5	; jmp @@166	;@5D854
@@120:	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5D857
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
	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5D8C8
	mov	word ptr ds:[7A14h], ax	;@5D8CD
	push	word ptr ds:[60F8h]	;@5D8D0
	push	word ptr ds:[7A14h]	;@5D8D4
	push	word ptr ds:[7A08h]	;@5D8D8
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D8DC
	jmp	short @@124	;@5D8E1
@@123:	cmp	byte ptr [bp-33h], 0	;@5D8E3
	je	@@125	;@5D8E7
@@124:	les	bx, dword ptr [bp+4]	;@5D8E9
	mov	word ptr es:[bx], 1	;@5D8EC
@@125:	push	word ptr [bp-4]	;@5D8F1
	push	word ptr ds:[7A14h]	;@5D8F4
	push	word ptr ds:[7A12h]	;@5D8F8
	db	9Ah, 66h, 0, 90h, 4	; lcall 0x490, 0x66	;@5D8FC
	mov	ax, word ptr [bp-14h]	;@5D901
	mov	word ptr ds:[7A12h], ax	;@5D904
	mov	ax, word ptr [bp-18h]	;@5D907
	mov	word ptr ds:[7A14h], ax	;@5D90A
	push	word ptr ds:[60F8h]	;@5D90D
	push	word ptr [bp-38h]	;@5D911
	push	word ptr ds:[7A08h]	;@5D914
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5D918
	mov	ax, word ptr [bp-3Eh]	;@5D91D
	mov	dx, word ptr [bp-40h]	;@5D920
	mov	word ptr ds:[7A0Ch], ax	;@5D923
	mov	word ptr ds:[7A0Ah], dx	;@5D926
	mov	ax, word ptr [bp-3Ah]	;@5D92A
	mov	dx, word ptr [bp-3Ch]	;@5D92D
	mov	word ptr ds:[7A10h], ax	;@5D930
	mov	word ptr ds:[7A0Eh], dx	;@5D933
	db	0E9h, 48h, 4	; jmp @@166	;@5D937
	push	word ptr [bp+6]	;@5D93A
	push	word ptr [bp+4]	;@5D93D
	call	WARN_IF_UNREACHABLE	;@5D940
	cmp	byte ptr ds:[7A19h], 0	;@5D943
	je	@@126	;@5D948
	mov	byte ptr ds:[7A19h], 0	;@5D94A
	mov	ax, word ptr ds:[847Ch]	;@5D94F
	jmp	short @@127	;@5D952
@@126:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D954
@@127:	cmp	ax, 7	;@5D959
	je	@@128	;@5D95C
	push	ds	;@5D95E
	mov	ax, 365Ah	;@5D95F
	push	ax	;@5D962
	mov	ax, 40h	;@5D963
	push	ax	;@5D966
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D967
	add	sp, 6	;@5D96C
	db	0E9h, 10h, 4	; jmp @@166	;@5D96F
@@128:	mov	ax, word ptr ds:[7A0Ah]	;@5D972
	or	ax, word ptr ds:[7A0Ch]	;@5D975
	je	@@129	;@5D979
	les	bx, dword ptr ds:[7A0Ah]	;@5D97B
	cmp	word ptr es:[bx+8], 0	;@5D97F
	jne	@@130	;@5D984
@@129:	mov	ax, 71h	;@5D986
	push	ax	;@5D989
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5D98A
	inc	sp	;@5D98F
	inc	sp	;@5D990
	jmp	short @@131	;@5D991
@@130:	les	bx, dword ptr ds:[7A0Ah]	;@5D993
	push	word ptr es:[bx+8]	;@5D997
	push	word ptr [bp-22h]	;@5D99B
	push	word ptr [bp-24h]	;@5D99E
	push	word ptr ds:[847Fh]	;@5D9A1
	push	word ptr ds:[8481h]	;@5D9A5
	db	0E8h, 5Ch, 5	; call EMIT_JUMP	;@5D9A9
	les	bx, dword ptr ds:[7A0Ah]	;@5D9AC
	mov	byte ptr es:[bx+0Dh], 1	;@5D9B0
@@131:	les	bx, dword ptr [bp+4]	;@5D9B5
	mov	word ptr es:[bx], 0	;@5D9B8
	db	0E9h, 0C2h, 3	; jmp @@166	;@5D9BD
	push	word ptr [bp+6]	;@5D9C0
	push	word ptr [bp+4]	;@5D9C3
	call	WARN_IF_UNREACHABLE	;@5D9C6
	cmp	byte ptr ds:[7A19h], 0	;@5D9C9
	je	@@132	;@5D9CE
	mov	byte ptr ds:[7A19h], 0	;@5D9D0
	mov	ax, word ptr ds:[847Ch]	;@5D9D5
	jmp	short @@133	;@5D9D8
@@132:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5D9DA
@@133:	cmp	ax, 7	;@5D9DF
	je	@@134	;@5D9E2
	push	ds	;@5D9E4
	mov	ax, 3660h	;@5D9E5
	push	ax	;@5D9E8
	mov	ax, 40h	;@5D9E9
	push	ax	;@5D9EC
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5D9ED
	add	sp, 6	;@5D9F2
	db	0E9h, 8Ah, 3	; jmp @@166	;@5D9F5
@@134:	mov	ax, word ptr ds:[7A0Ah]	;@5D9F8
	or	ax, word ptr ds:[7A0Ch]	;@5D9FB
	je	@@135	;@5D9FF
	les	bx, dword ptr ds:[7A0Ah]	;@5DA01
	cmp	word ptr es:[bx+0Ah], 0	;@5DA05
	jne	@@136	;@5DA0A
@@135:	mov	ax, 77h	;@5DA0C
	push	ax	;@5DA0F
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5DA10
	inc	sp	;@5DA15
	inc	sp	;@5DA16
	jmp	short @@137	;@5DA17
@@136:	les	bx, dword ptr ds:[7A0Ah]	;@5DA19
	push	word ptr es:[bx+0Ah]	;@5DA1D
	push	word ptr [bp-22h]	;@5DA21
	push	word ptr [bp-24h]	;@5DA24
	push	word ptr ds:[847Fh]	;@5DA27
	push	word ptr ds:[8481h]	;@5DA2B
	db	0E8h, 0D6h, 4	; call EMIT_JUMP	;@5DA2F
@@137:	les	bx, dword ptr [bp+4]	;@5DA32
	mov	word ptr es:[bx], 0	;@5DA35
	db	0E9h, 45h, 3	; jmp @@166	;@5DA3A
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
@@138:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5DA5F
@@139:	cmp	ax, 7	;@5DA64
	je	@@144	;@5DA67
	xor	ax, ax	;@5DA69
	push	ax	;@5DA6B
	push	ax	;@5DA6C
	db	9Ah, 2Ah, 0, 0, 4	; lcall 0x400, 0x2a	;@5DA6D
	mov	si, ax	;@5DA72
	or	si, si	;@5DA74
	jne	@@140	;@5DA76
	db	0E9h, 7, 3	; jmp @@166	;@5DA78
@@140:	mov	es, word ptr ds:[65B6h]	;@5DA7B
	mov	bx, word ptr ds:[60FAh]	;@5DA7F
	cmp	byte ptr es:[bx], 0Ch	;@5DA83
	jne	@@141	;@5DA87
	mov	ax, 179h	;@5DA89
	push	ax	;@5DA8C
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5DA8D
	inc	sp	;@5DA92
	inc	sp	;@5DA93
	jmp	short @@142	;@5DA94
@@141:	push	si	;@5DA96
	push	word ptr ds:[60FAh]	;@5DA97
	db	9Ah, 52h, 0, 0, 4	; lcall 0x400, 0x52	;@5DA9B
	mov	si, ax	;@5DAA0
@@142:	cmp	byte ptr ds:[60FCh], 1	;@5DAA2
	jne	@@143	;@5DAA7
	mov	ax, 157h	;@5DAA9
	push	ax	;@5DAAC
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5DAAD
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
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5DAC9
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
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@5DAFA
	inc	sp	;@5DAFF
	inc	sp	;@5DB00
@@147:	mov	byte ptr ds:[60FCh], 1	;@5DB01
	xor	si, si	;@5DB06
@@148:	push	si	;@5DB08
	nop	;@5DB09
	push	cs	;@5DB0A
	db	0E8h, 2Eh, 5	; call L5E03C	;@5DB0B
	push	si	;@5DB0E
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@5DB0F
	mov	si, ax	;@5DB14
	mov	es, word ptr ds:[65B6h]	;@5DB16
	mov	bx, word ptr ds:[60FAh]	;@5DB1A
	cmp	byte ptr es:[bx], 13h	;@5DB1E
	jne	@@149	;@5DB22
	push	si	;@5DB24
	db	0E8h, 0CCh, 6	; call COPY_STRUCT_RETURN	;@5DB25
	mov	si, ax	;@5DB28
@@149:	push	si	;@5DB2A
	push	word ptr [bp-22h]	;@5DB2B
	push	word ptr [bp-24h]	;@5DB2E
	push	word ptr ds:[847Fh]	;@5DB31
	push	word ptr ds:[8481h]	;@5DB35
	db	9Ah, 5Ch, 0, 90h, 4	; lcall 0x490, 0x5c	;@5DB39
	mov	word ptr [bp-4], ax	;@5DB3E
	push	word ptr ds:[60F8h]	;@5DB41
	push	word ptr [bp-4]	;@5DB45
	push	word ptr ds:[7A08h]	;@5DB48
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5DB4C
	db	0E9h, 2Eh, 2	; jmp @@166	;@5DB51
	xor	ax, ax	;@5DB54
	push	ax	;@5DB56
	les	bx, dword ptr [bp+4]	;@5DB57
	push	word ptr es:[bx]	;@5DB5A
	push	cs	;@5DB5D
	call	L5CA70	;@5DB5E
	les	bx, dword ptr [bp+4]	;@5DB61
	mov	word ptr es:[bx], ax	;@5DB64
	db	0E9h, 18h, 2	; jmp @@166	;@5DB67
	push	word ptr [bp+6]	;@5DB6A
	push	word ptr [bp+4]	;@5DB6D
	call	WARN_IF_UNREACHABLE	;@5DB70
	cmp	byte ptr ds:[7A19h], 0	;@5DB73
	je	@@150	;@5DB78
	mov	byte ptr ds:[7A19h], 0	;@5DB7A
	mov	ax, word ptr ds:[847Ch]	;@5DB7F
	jmp	short @@151	;@5DB82
@@150:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5DB84
@@151:	cmp	ax, 31h	;@5DB89
	je	@@152	;@5DB8C
	xor	ax, ax	;@5DB8E
	xor	dx, dx	;@5DB90
	push	ax	;@5DB92
	push	dx	;@5DB93
	mov	ax, 33h	;@5DB94
	push	ax	;@5DB97
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5DB98
	add	sp, 6	;@5DB9D
	db	0E9h, 0DFh, 1	; jmp @@166	;@5DBA0
@@152:	push	word ptr ds:[8485h]	;@5DBA3
	push	word ptr ds:[8834h]	;@5DBA7
	mov	al, 1	;@5DBAB
	push	ax	;@5DBAD
	db	9Ah, 2Ah, 0, 18h, 4	; lcall 0x418, 0x2a	;@5DBAE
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
	db	9Ah, 7Ah, 0, 18h, 4	; lcall 0x418, 0x7a	;@5DBD0
	mov	word ptr [bp-20h], ax	;@5DBD5
	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5DBD8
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
	db	0E8h, 0FEh, 2	; call EMIT_JUMP	;@5DC07
	cmp	byte ptr ds:[7A19h], 0	;@5DC0A
	je	@@154	;@5DC0F
	mov	byte ptr ds:[7A19h], 0	;@5DC11
	mov	ax, word ptr ds:[847Ch]	;@5DC16
	jmp	short @@155	;@5DC19
@@154:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5DC1B
@@155:	cmp	ax, 7	;@5DC20
	je	@@156	;@5DC23
	push	ds	;@5DC25
	mov	ax, 3670h	;@5DC26
	push	ax	;@5DC29
	mov	ax, 40h	;@5DC2A
	push	ax	;@5DC2D
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5DC2E
	add	sp, 6	;@5DC33
@@156:	les	bx, dword ptr [bp+4]	;@5DC36
	mov	word ptr es:[bx], 0	;@5DC39
	db	0E9h, 41h, 1	; jmp @@166	;@5DC3E
@@157:	mov	ax, word ptr ds:[8485h]	;@5DC41
	mov	word ptr [bp-0Eh], ax	;@5DC44
	cmp	byte ptr ds:[7A19h], 0	;@5DC47
	je	@@158	;@5DC4C
	mov	byte ptr ds:[7A19h], 0	;@5DC4E
	mov	ax, word ptr ds:[847Ch]	;@5DC53
	jmp	short @@159	;@5DC56
@@158:	db	9Ah, 66h, 0, 50h, 3	; lcall 0x350, 0x66	;@5DC58
@@159:	cmp	ax, 21h	;@5DC5D
	je	@@160	;@5DC60
	db	0E9h, 0ADh, 0	; jmp @@164	;@5DC62
@@160:	push	word ptr [bp-0Eh]	;@5DC65
	push	word ptr ds:[8834h]	;@5DC68
	mov	al, 1	;@5DC6C
	push	ax	;@5DC6E
	db	9Ah, 2Ah, 0, 18h, 4	; lcall 0x418, 0x2a	;@5DC6F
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
	db	9Ah, 7Ah, 0, 18h, 4	; lcall 0x418, 0x7a	;@5DCA1
	mov	word ptr [bp-20h], ax	;@5DCA6
	db	9Ah, 39h, 0, 90h, 4	; lcall 0x490, 0x39	;@5DCA9
	mov	bx, word ptr [bp-20h]	;@5DCAE
	mov	es, word ptr ds:[65DEh]	;@5DCB1
	mov	word ptr es:[bx+0Eh], ax	;@5DCB5
	db	0EBh, 3Ch	; jmp short @@163	;@5DCB9
@@161:	mov	bx, word ptr [bp-20h]	;@5DCBB
	mov	es, word ptr ds:[65DEh]	;@5DCBE
	test	word ptr es:[bx+6], 40h	;@5DCC2
	je	@@162	;@5DCC8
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
@@162:	mov	bx, word ptr [bp-20h]	;@5DCEA
	mov	es, word ptr ds:[65DEh]	;@5DCED
	db	26h, 81h, 4Fh, 6, 40h, 0	; or word ptr es:[bx+6], 40h	;@5DCF1
@@163:	db	0FFh, 36h, 0F8h, 60h	; push word ptr ds:[60F8h]	;@5DCF7
	mov	bx, word ptr [bp-20h]	;@5DCFB
	mov	es, word ptr ds:[65DEh]	;@5DCFE
	push	word ptr es:[bx+0Eh]	;@5DD02
	push	word ptr ds:[7A08h]	;@5DD06
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@5DD0A
	jmp	@@1	;@5DD0F
@@164:	push	word ptr [bp+6]	;@5DD12
	push	word ptr [bp+4]	;@5DD15
	call	WARN_IF_UNREACHABLE	;@5DD18
	push	word ptr [bp-0Eh]	;@5DD1B
	xor	ax, ax	;@5DD1E
	push	ax	;@5DD20
	db	9Ah, 2Ah, 0, 0, 4	; lcall 0x400, 0x2a	;@5DD21
	mov	si, ax	;@5DD26
	or	si, si	;@5DD28
	je	@@166	;@5DD2A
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
	je	@@165	;@5DD66
	xor	ax, ax	;@5DD68
	xor	dx, dx	;@5DD6A
	push	ax	;@5DD6C
	push	dx	;@5DD6D
	mov	ax, 0EAh	;@5DD6E
	push	ax	;@5DD71
	db	9Ah, 48h, 0, 0F8h, 3	; lcall 0x3f8, 0x48	;@5DD72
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
L5E613:	push	bp	;@5E613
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
L5E6D9:	push	bp	;@5E6D9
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
	db	9Ah, 2Fh, 0, 10h, 4	; lcall 0x410, 0x2f	;@5E6F4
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
	db	9Ah, 66h, 0, 40h, 4	; lcall 0x440, 0x66	;@5E779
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
	db	9Ah, 4Dh, 0, 0, 4	; lcall 0x400, 0x4d	;@5E7C9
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
	call	L5EF2B	;@5E838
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
	call	L5F32E	;@5E883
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
	db	9Ah, 9Fh, 1, 60h, 0	; lcall 0x60, 0x19f	;@5E929
	jmp	short @@19	;@5E92E
@@18:	mov	es, word ptr ds:[83A2h]	;@5E930
	push	word ptr es:[si+0Ch]	;@5E934
	push	word ptr es:[si+0Ah]	;@5E938
	push	ss	;@5E93C
	lea	ax, [bp-10h]	;@5E93D
	push	ax	;@5E940
	db	9Ah, 71h, 1, 60h, 0	; lcall 0x60, 0x171	;@5E941
@@19:	cmp	di, 9	;@5E946
	jne	@@20	;@5E949
	push	ss	;@5E94B
	lea	ax, [bp-10h]	;@5E94C
	push	ax	;@5E94F
	db	9Ah, 8, 0, 58h, 0	; lcall 0x58, 8	;@5E950
	jmp	short @@21	;@5E955
@@20:	cmp	di, 0Ah	;@5E957
	jne	@@21	;@5E95A
	push	ss	;@5E95C
	lea	ax, [bp-10h]	;@5E95D
	push	ax	;@5E960
	db	9Ah, 0D7h, 0, 58h, 0	; lcall 0x58, 0xd7	;@5E961
@@21:	cmp	byte ptr ds:[1715h], 1	;@5E966
	jne	@@22	;@5E96B
	push	ss	;@5E96D
	lea	ax, [bp-10h]	;@5E96E
	push	ax	;@5E971
	db	9Ah, 3Eh, 0, 50h, 3	; lcall 0x350, 0x3e	;@5E972
	or	ax, ax	;@5E977
	je	@@22	;@5E979
	mov	ax, 4Bh	;@5E97B
	push	ax	;@5E97E
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@5E97F
	inc	sp	;@5E984
	inc	sp	;@5E985
@@22:	push	ss	;@5E986
	lea	ax, [bp-10h]	;@5E987
	push	ax	;@5E98A
	push	word ptr [bp+6]	;@5E98B
	push	cs	;@5E98E
	call	L5E613	;@5E98F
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
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@5EA0C
	cmp	di, 9	;@5EA11
	jne	@@27	;@5EA14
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
	jmp	short @@31	;@5EA38
@@27:	cmp	di, 0Ah	;@5EA3A
	jne	@@28	;@5EA3D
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
	jmp	short @@31	;@5EA61
@@28:	cmp	di, 0Bh	;@5EA63
	je	@@31	;@5EA66
	test	byte ptr [di+9EAh], 20h	;@5EA68
	je	@@29	;@5EA6D
	push	ss	;@5EA6F
	lea	ax, [bp-10h]	;@5EA70
	push	ax	;@5EA73
	db	9Ah, 43h, 1, 60h, 0	; lcall 0x60, 0x143	;@5EA74
	jmp	short @@30	;@5EA79
@@29:	push	ss	;@5EA7B
	lea	ax, [bp-10h]	;@5EA7C
	push	ax	;@5EA7F
	db	9Ah, 0Fh, 1, 60h, 0	; lcall 0x60, 0x10f	;@5EA80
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
	call	L5E6D9	;@5EBC3
	jmp	@@9	;@5EBC6
	push	si	;@5EBC9
	mov	es, word ptr ds:[83A2h]	;@5EBCA
	push	word ptr es:[si+2]	;@5EBCE
	mov	al, byte ptr [bp+4]	;@5EBD2
	mov	ah, 0	;@5EBD5
	push	ax	;@5EBD7
	nop	;@5EBD8
	push	cs	;@5EBD9
	call	L5F32E	;@5EBDA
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
	jmp	short @@8	;@5F28A
	mov	ax, 1	;@5F28C
	jmp	short @@9	;@5F28F
	jmp	short @@6	;@5F291
@@5:	mov	es, word ptr ds:[83A2h]	;@5F293
	cmp	word ptr es:[si+0Ch], 0	;@5F297
	je	@@6	;@5F29C
	push	word ptr es:[si+0Ch]	;@5F29E
	call	dword ptr ds:[8304h]	;@5F2A2
	or	ax, ax	;@5F2A6
	je	@@6	;@5F2A8
	mov	ax, 1	;@5F2AA
	jmp	short @@9	;@5F2AD
@@6:	mov	es, word ptr ds:[83A2h]	;@5F2AF
	mov	si, word ptr es:[si+0Ah]	;@5F2B3
@@7:	or	si, si	;@5F2B7
	jne	@@4	;@5F2B9
@@8:	xor	ax, ax	;@5F2BB
@@9:	pop	si	;@5F2BD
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
