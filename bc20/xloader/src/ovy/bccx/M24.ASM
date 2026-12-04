	.286p
	locals

G48EF2	segment byte public 'CODE'
	db	0CFh, 2, 81h, 2, 5Ch, 2, 2Ah, 2, 0Ch, 2, 0E6h, 1, 0CCh, 1, 0C1h	;@48EF2
	db	1, 9Ah, 1, 88h, 1, 56h, 1, 36h, 1, 10h, 1, 0E2h, 0, 90h, 0, 23h
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G48EF2	ends

O109	segment para public 'CODE'
	assume	cs:O109
LG0A1:	inc	bp	;@48F20
	push	bp	;@48F21
	mov	bp, sp	;@48F22
	sub	sp, 12h	;@48F24
	push	word ptr [bp+6]	;@48F27
	push	word ptr [bp+4]	;@48F2A
	xor	ax, ax	;@48F2D
	xor	dx, dx	;@48F2F
	push	ax	;@48F31
	push	dx	;@48F32
	push	ax	;@48F33
	push	dx	;@48F34
	push	ss	;@48F35
	lea	ax, [bp-10h]	;@48F36
	push	ax	;@48F39
	push	ss	;@48F3A
	lea	ax, [bp-6]	;@48F3B
	push	ax	;@48F3E
	db	9Ah, 3Bh, 0, 98h, 0	; lcall 0x98, 0x3b	;@48F3F
	push	ss	;@48F44
	lea	ax, [bp-6]	;@48F45
	push	ax	;@48F48
	push	ds	;@48F49
	mov	ax, 2539h	;@48F4A
	push	ax	;@48F4D
	db	9Ah, 0Ah, 0, 18h, 1	; lcall 0x118, 0xa	;@48F4E
	or	ax, ax	;@48F53
	jne	@@2	;@48F55
	push	word ptr [bp+6]	;@48F57
	push	word ptr [bp+4]	;@48F5A
	call	STRIP_EXTENSION	;@48F5D
	mov	ax, word ptr ds:[177Eh]	;@48F60
	or	ax, word ptr ds:[1780h]	;@48F63
	je	@@1	;@48F67
	jmp	@@6	;@48F69
@@1:	push	word ptr [bp+6]	;@48F6C
	push	word ptr [bp+4]	;@48F6F
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@48F72
	inc	ax	;@48F77
	push	ax	;@48F78
	db	9Ah, 0Fh, 1, 28h, 0	; lcall 0x28, 0x10f	;@48F79
	mov	word ptr ds:[1780h], dx	;@48F7E
	mov	word ptr ds:[177Eh], ax	;@48F82
	push	word ptr ds:[1780h]	;@48F85
	push	word ptr ds:[177Eh]	;@48F89
	push	word ptr [bp+6]	;@48F8D
	push	word ptr [bp+4]	;@48F90
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@48F93
	jmp	@@6	;@48F98
@@2:	push	word ptr [bp+6]	;@48F9B
	push	word ptr [bp+4]	;@48F9E
	db	9Ah, 0D6h, 4, 8, 0	; lcall 8, 0x4d6	;@48FA1
	push	ds	;@48FA6
	mov	ax, 266Dh	;@48FA7
	push	ax	;@48FAA
	db	9Ah, 0D6h, 4, 8, 0	; lcall 8, 0x4d6	;@48FAB
	push	ss	;@48FB0
	lea	ax, [bp-6]	;@48FB1
	push	ax	;@48FB4
	push	ds	;@48FB5
	mov	ax, 2671h	;@48FB6
	push	ax	;@48FB9
	db	9Ah, 0Ah, 0, 18h, 1	; lcall 0x118, 0xa	;@48FBA
	or	ax, ax	;@48FBF
	jne	@@3	;@48FC1
	push	word ptr [bp+6]	;@48FC3
	push	word ptr [bp+4]	;@48FC6
	xor	ax, ax	;@48FC9
	push	ax	;@48FCB
	mov	ax, 1	;@48FCC
	push	ax	;@48FCF
	nop	;@48FD0
	push	cs	;@48FD1
	call	L4916E	;@48FD2
	jmp	short @@5	;@48FD5
@@3:	mov	al, byte ptr ds:[1782h]	;@48FD7
	mov	byte ptr [bp-11h], al	;@48FDA
	push	ss	;@48FDD
	lea	ax, [bp-6]	;@48FDE
	push	ax	;@48FE1
	push	ds	;@48FE2
	mov	ax, 2676h	;@48FE3
	push	ax	;@48FE6
	db	9Ah, 0Ah, 0, 18h, 1	; lcall 0x118, 0xa	;@48FE7
	or	ax, ax	;@48FEC
	jne	@@4	;@48FEE
	or	byte ptr ds:[1782h], 1	;@48FF0
	or	byte ptr [bp-11h], 2	;@48FF5
@@4:	push	word ptr [bp+6]	;@48FF9
	push	word ptr [bp+4]	;@48FFC
	call	COMPILE_FILE_REPORT_ERRORS	;@48FFF
	mov	al, byte ptr [bp-11h]	;@49002
	mov	byte ptr ds:[1782h], al	;@49005
@@5:	push	word ptr [bp+6]	;@49008
	push	word ptr [bp+4]	;@4900B
	call	STRIP_EXTENSION	;@4900E
	mov	ax, word ptr ds:[177Eh]	;@49011
	or	ax, word ptr ds:[1780h]	;@49014
	jne	@@6	;@49018
	push	ss	;@4901A
	lea	ax, [bp-10h]	;@4901B
	push	ax	;@4901E
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4901F
	inc	ax	;@49024
	push	ax	;@49025
	db	9Ah, 0Fh, 1, 28h, 0	; lcall 0x28, 0x10f	;@49026
	mov	word ptr ds:[1780h], dx	;@4902B
	mov	word ptr ds:[177Eh], ax	;@4902F
	push	word ptr ds:[1780h]	;@49032
	push	word ptr ds:[177Eh]	;@49036
	push	ss	;@4903A
	lea	ax, [bp-10h]	;@4903B
	push	ax	;@4903E
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@4903F
@@6:	mov	ax, 1	;@49044
	mov	sp, bp	;@49047
	pop	bp	;@49049
	dec	bp	;@4904A
	ret	4	;@4904B
L4904E:	push	bp	;@4904E
	mov	bp, sp	;@4904F
	sub	sp, 4	;@49051
	push	word ptr [bp+0Ch]	;@49054
	push	word ptr [bp+0Ah]	;@49057
	xor	ax, ax	;@4905A
	xor	dx, dx	;@4905C
	push	ax	;@4905E
	push	dx	;@4905F
	push	ax	;@49060
	push	dx	;@49061
	push	ax	;@49062
	push	dx	;@49063
	push	ax	;@49064
	push	dx	;@49065
	db	9Ah, 3Bh, 0, 98h, 0	; lcall 0x98, 0x3b	;@49066
	test	ax, 2	;@4906B
	jne	@@1	;@4906E
	push	word ptr [bp+0Ch]	;@49070
	push	word ptr [bp+0Ah]	;@49073
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@49076
	push	ax	;@4907B
	push	word ptr [bp+8]	;@4907C
	push	word ptr [bp+6]	;@4907F
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@49082
	pop	dx	;@49087
	add	dx, ax	;@49088
	inc	dx	;@4908A
	push	dx	;@4908B
	db	9Ah, 0Fh, 1, 28h, 0	; lcall 0x28, 0x10f	;@4908C
	mov	word ptr [bp-2], dx	;@49091
	mov	word ptr [bp-4], ax	;@49094
	push	word ptr [bp-2]	;@49097
	push	word ptr [bp-4]	;@4909A
	push	word ptr [bp+0Ch]	;@4909D
	push	word ptr [bp+0Ah]	;@490A0
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@490A3
	push	word ptr [bp-2]	;@490A8
	push	word ptr [bp-4]	;@490AB
	push	word ptr [bp+8]	;@490AE
	push	word ptr [bp+6]	;@490B1
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@490B4
	mov	ax, word ptr [bp-2]	;@490B9
	mov	dx, word ptr [bp-4]	;@490BC
	mov	word ptr [bp+0Ch], ax	;@490BF
	mov	word ptr [bp+0Ah], dx	;@490C2
@@1:	mov	dx, word ptr [bp+0Ch]	;@490C5
	mov	ax, word ptr [bp+0Ah]	;@490C8
	mov	sp, bp	;@490CB
	pop	bp	;@490CD
	retf	8	;@490CE
BCC_STRING_CONCAT_NEAR:	inc	bp	;@490D1
	push	bp	;@490D2
	mov	bp, sp	;@490D3
	push	word ptr [bp+0Ah]	;@490D5
	push	word ptr [bp+8]	;@490D8
	call	STRIP_EXTENSION	;@490DB
	push	word ptr [bp+0Ah]	;@490DE
	push	word ptr [bp+8]	;@490E1
	push	word ptr [bp+6]	;@490E4
	push	word ptr [bp+4]	;@490E7
	push	cs	;@490EA
	call	L4904E	;@490EB
	pop	bp	;@490EE
	dec	bp	;@490EF
	ret	8	;@490F0
	push	bp	;@490F3
	mov	bp, sp	;@490F4
	sub	sp, 4	;@490F6
	push	word ptr [bp+8]	;@490F9
	push	word ptr [bp+6]	;@490FC
	call	HAS_LIB_EXTENSION	;@490FF
	or	ax, ax	;@49102
	jne	@@1	;@49104
	push	word ptr [bp+8]	;@49106
	push	word ptr [bp+6]	;@49109
	push	ds	;@4910C
	mov	ax, 1519h	;@4910D
	push	ax	;@49110
	push	cs	;@49111
	call	L4904E	;@49112
	mov	word ptr [bp+8], dx	;@49115
	mov	word ptr [bp+6], ax	;@49118
	push	word ptr [bp+8]	;@4911B
	push	word ptr [bp+6]	;@4911E
	mov	ax, 0	;@49121
	push	ax	;@49124
	call	EXPAND_WILDCARDS	;@49125
	or	ax, ax	;@49128
	jge	@@1	;@4912A
	mov	al, byte ptr ds:[1719h]	;@4912C
	mov	ah, 0	;@4912F
	mov	word ptr [bp-2], ax	;@49131
	mov	al, byte ptr ds:[171Ah]	;@49134
	mov	ah, 0	;@49137
	mov	word ptr [bp-4], ax	;@49139
	mov	al, 0	;@4913C
	mov	byte ptr ds:[1719h], al	;@4913E
	mov	byte ptr ds:[171Ah], al	;@49141
	push	word ptr [bp+8]	;@49144
	push	word ptr [bp+6]	;@49147
	mov	ax, 5Ch	;@4914A
	push	ax	;@4914D
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@4914E
	add	sp, 6	;@49153
	mov	word ptr ds:[84BAh], 1	;@49156
	mov	al, byte ptr [bp-2]	;@4915C
	mov	byte ptr ds:[1719h], al	;@4915F
	mov	al, byte ptr [bp-4]	;@49162
	mov	byte ptr ds:[171Ah], al	;@49165
@@1:	mov	sp, bp	;@49168
	pop	bp	;@4916A
	retf	4	;@4916B
L4916E:	push	bp	;@4916E
	mov	bp, sp	;@4916F
	sub	sp, 0E6h	;@49171
	push	si	;@49175
	push	di	;@49176
	lea	ax, [bp-93h]	;@49177
	mov	si, ax	;@4917B
	xor	ax, ax	;@4917D
	mov	word ptr ds:[68DAh], ax	;@4917F
	mov	word ptr ds:[68E0h], ax	;@49182
	push	word ptr [bp+0Ch]	;@49185
	push	word ptr [bp+0Ah]	;@49188
	call	SLASH_FIX	;@4918B
	push	ss	;@4918E
	lea	ax, [bp-0E6h]	;@4918F
	push	ax	;@49193
	push	word ptr [bp+0Ch]	;@49194
	push	word ptr [bp+0Ah]	;@49197
	mov	ax, 50h	;@4919A
	push	ax	;@4919D
	db	9Ah, 2Fh, 0, 60h, 1	; lcall 0x160, 0x2f	;@4919E
	push	word ptr [bp+0Ch]	;@491A3
	push	word ptr [bp+0Ah]	;@491A6
	xor	ax, ax	;@491A9
	xor	dx, dx	;@491AB
	push	ax	;@491AD
	push	dx	;@491AE
	push	ax	;@491AF
	push	dx	;@491B0
	push	ss	;@491B1
	lea	ax, [bp-10h]	;@491B2
	push	ax	;@491B5
	xor	ax, ax	;@491B6
	push	ax	;@491B8
	push	dx	;@491B9
	db	9Ah, 3Bh, 0, 98h, 0	; lcall 0x98, 0x3b	;@491BA
	push	word ptr [bp+0Ch]	;@491BF
	push	word ptr [bp+0Ah]	;@491C2
	call	STRIP_EXTENSION	;@491C5
	push	ds	;@491C8
	push	si	;@491C9
	push	word ptr [bp+0Ch]	;@491CA
	push	word ptr [bp+0Ah]	;@491CD
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@491D0
	cmp	byte ptr ds:[1729h], 0	;@491D5
	jne	@@1	;@491DA
	cmp	byte ptr ds:[1796h], 0	;@491DC
	je	@@2	;@491E1
@@1:	push	ds	;@491E3
	push	si	;@491E4
	push	ds	;@491E5
	mov	ax, 267Bh	;@491E6
	push	ax	;@491E9
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@491EA
@@2:	mov	al, byte ptr ds:[170Fh]	;@491EF
	cbw	;@491F2
	mov	bx, ax	;@491F3
	cmp	bx, 5	;@491F5
	ja	@@3	;@491F8
	shl	bx, 1	;@491FA
	jmp	word ptr cs:[bx+477h]	;@491FC
	mov	di, 267Eh	;@49201
	jmp	short @@3	;@49204
	mov	di, 268Ah	;@49206
	jmp	short @@3	;@49209
	mov	di, 2697h	;@4920B
	jmp	short @@3	;@4920E
	mov	di, 26A5h	;@49210
	jmp	short @@3	;@49213
	mov	di, 26B4h	;@49215
	jmp	short @@3	;@49218
	mov	di, 26C1h	;@4921A
@@3:	push	ds	;@4921D
	push	si	;@4921E
	push	ds	;@4921F
	push	di	;@49220
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@49221
	cmp	byte ptr ds:[1725h], 1	;@49226
	jne	@@4	;@4922B
	push	ds	;@4922D
	push	si	;@4922E
	push	ds	;@4922F
	mov	ax, 26CDh	;@49230
	jmp	short @@6	;@49233
@@4:	cmp	byte ptr ds:[1725h], 2	;@49235
	jne	@@5	;@4923A
	push	ds	;@4923C
	push	si	;@4923D
	push	ds	;@4923E
	mov	ax, 26DBh	;@4923F
	jmp	short @@6	;@49242
@@5:	push	ds	;@49244
	push	si	;@49245
	push	ds	;@49246
	mov	ax, 26EBh	;@49247
@@6:	push	ax	;@4924A
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@4924B
	push	ds	;@49250
	push	si	;@49251
	push	ds	;@49252
	cmp	byte ptr ds:[1713h], 1	;@49253
	jne	@@7	;@49258
	mov	ax, 26F8h	;@4925A
	jmp	short @@8	;@4925D
@@7:	mov	ax, 26FBh	;@4925F
@@8:	push	ax	;@49262
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@49263
	cmp	byte ptr ds:[1720h], 0	;@49268
	je	@@9	;@4926D
	cmp	word ptr [bp+6], 0	;@4926F
	je	@@9	;@49273
	push	ds	;@49275
	push	si	;@49276
	push	ds	;@49277
	mov	ax, 26FEh	;@49278
	push	ax	;@4927B
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@4927C
@@9:	push	ds	;@49281
	push	si	;@49282
	push	ds	;@49283
	mov	ax, 2702h	;@49284
	push	ax	;@49287
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@49288
	mov	ax, word ptr ds:[2476h]	;@4928D
	mov	dx, word ptr ds:[2474h]	;@49290
	jmp	short @@11	;@49294
@@10:	push	ds	;@49296
	push	si	;@49297
	push	ds	;@49298
	mov	ax, 2706h	;@49299
	push	ax	;@4929C
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@4929D
	push	ds	;@492A2
	push	si	;@492A3
	mov	ax, word ptr [bp-6]	;@492A4
	add	ax, 4	;@492A7
	push	word ptr [bp-4]	;@492AA
	push	ax	;@492AD
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@492AE
	les	bx, dword ptr [bp-6]	;@492B3
	mov	ax, word ptr es:[bx+2]	;@492B6
	mov	dx, word ptr es:[bx]	;@492BA
@@11:	mov	word ptr [bp-4], ax	;@492BD
	mov	word ptr [bp-6], dx	;@492C0
	mov	ax, word ptr [bp-6]	;@492C3
	or	ax, word ptr [bp-4]	;@492C6
	jne	@@10	;@492C9
	push	ds	;@492CB
	push	si	;@492CC
	push	ds	;@492CD
	mov	ax, 2709h	;@492CE
	push	ax	;@492D1
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@492D2
	cmp	word ptr [bp+6], 0	;@492D7
	jne	@@12	;@492DB
	mov	ax, word ptr ds:[176Eh]	;@492DD
	or	ax, word ptr ds:[1770h]	;@492E0
	je	@@12	;@492E4
	push	word ptr ds:[1770h]	;@492E6
	push	word ptr ds:[176Eh]	;@492EA
	call	SLASH_FIX	;@492EE
	push	ds	;@492F1
	push	si	;@492F2
	push	word ptr ds:[1770h]	;@492F3
	push	word ptr ds:[176Eh]	;@492F7
	jmp	short @@13	;@492FB
@@12:	push	ds	;@492FD
	push	si	;@492FE
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@492FF
	mov	dx, si	;@49304
	add	dx, ax	;@49306
	mov	word ptr [bp-2], dx	;@49308
	push	word ptr ds:[176Ch]	;@4930B
	push	word ptr ds:[176Ah]	;@4930F
	call	SLASH_FIX	;@49313
	push	ds	;@49316
	push	si	;@49317
	push	word ptr ds:[176Ch]	;@49318
	push	word ptr ds:[176Ah]	;@4931C
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@49320
	push	ds	;@49325
	push	word ptr [bp-2]	;@49326
	db	9Ah, 5, 0, 80h, 0	; lcall 0x80, 5	;@49329
	push	ds	;@4932E
	push	si	;@4932F
	push	ss	;@49330
	lea	ax, [bp-10h]	;@49331
	push	ax	;@49334
@@13:	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@49335
	push	ds	;@4933A
	push	si	;@4933B
	push	ds	;@4933C
	mov	ax, 270Ch	;@4933D
	push	ax	;@49340
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@49341
	push	word ptr ds:[24DEh]	;@49346
	push	word ptr ds:[24DCh]	;@4934A
	push	ss	;@4934E
	lea	ax, [bp-94h]	;@4934F
	push	ax	;@49353
	db	9Ah, 88h, 3, 8, 0	; lcall 8, 0x388	;@49354
	mov	word ptr [bp-12h], ax	;@49359
	cmp	word ptr [bp-12h], 0Bh	;@4935C
	jne	@@14	;@49360
	db	9Ah, 99h, 2Fh, 10h, 0	; lcall 0x10, 0x2f99	;@49362
	mov	ax, 1	;@49367
	push	ax	;@4936A
	db	9Ah, 9Fh, 0, 8, 0	; lcall 8, 0x9f	;@4936B
@@14:	cmp	word ptr [bp-12h], 0	;@49370
	je	@@15	;@49374
	mov	word ptr ds:[84BAh], 1	;@49376
	jmp	short @@16	;@4937C
@@15:	cmp	word ptr [bp+8], 0	;@4937E
	je	@@16	;@49382
	push	ss	;@49384
	lea	ax, [bp-0E6h]	;@49385
	push	ax	;@49389
	db	9Ah, 7, 0, 30h, 1	; lcall 0x130, 7	;@4938A
@@16:	pop	di	;@4938F
	pop	si	;@49390
	mov	sp, bp	;@49391
	pop	bp	;@49393
	retf	8	;@49394
	db	0E1h, 2, 0E6h, 2, 0EBh, 2, 0F0h, 2, 0F5h, 2, 0FAh, 2	;@49397
COMPILE_FILE_REPORT_ERRORS:	inc	bp	;@493A3
	push	bp	;@493A4
	mov	bp, sp	;@493A5
	dec	sp	;@493A7
	dec	sp	;@493A8
	push	word ptr [bp+6]	;@493A9
	push	word ptr [bp+4]	;@493AC
	db	9Ah, 2Ah, 0, 38h, 3	; lcall 0x338, 0x2a	;@493AF
	mov	word ptr [bp-2], ax	;@493B4
	cmp	word ptr [bp-2], 0	;@493B7
	jne	@@1	;@493BB
	cmp	word ptr ds:[8860h], 0	;@493BD
	je	@@2	;@493C2
@@1:	push	word ptr ds:[8860h]	;@493C4
	push	ds	;@493C8
	mov	ax, 10C4h	;@493C9
	push	ax	;@493CC
	db	9Ah, 0Dh, 0, 40h, 1	; lcall 0x140, 0xd	;@493CD
	add	sp, 6	;@493D2
	mov	word ptr ds:[84BAh], 1	;@493D5
@@2:	mov	sp, bp	;@493DB
	pop	bp	;@493DD
	dec	bp	;@493DE
	ret	4	;@493DF
PUT_STRING:	inc	bp	;@493E2
	push	bp	;@493E3
	mov	bp, sp	;@493E4
	jmp	short @@2	;@493E6
@@1:	les	bx, dword ptr [bp+4]	;@493E8
	inc	word ptr [bp+4]	;@493EB
	mov	al, byte ptr es:[bx]	;@493EE
	push	ax	;@493F1
	db	9Ah, 74h, 0, 30h, 0	; lcall 0x30, 0x74	;@493F2
@@2:	les	bx, dword ptr [bp+4]	;@493F7
	cmp	byte ptr es:[bx], 0	;@493FA
	jne	@@1	;@493FE
	pop	bp	;@49400
	dec	bp	;@49401
	ret	4	;@49402
SLASH_FIX:	inc	bp	;@49405
	push	bp	;@49406
	mov	bp, sp	;@49407
	jmp	short @@3	;@49409
@@1:	les	bx, dword ptr [bp+4]	;@4940B
	cmp	byte ptr es:[bx], 2Fh	;@4940E
	jne	@@2	;@49412
	mov	byte ptr es:[bx], 5Ch	;@49414
@@2:	inc	word ptr [bp+4]	;@49418
@@3:	les	bx, dword ptr [bp+4]	;@4941B
	cmp	byte ptr es:[bx], 0	;@4941E
	jne	@@1	;@49422
	pop	bp	;@49424
	dec	bp	;@49425
	ret	4	;@49426
PUT_PATH:	inc	bp	;@49429
	push	bp	;@4942A
	mov	bp, sp	;@4942B
	push	word ptr [bp+6]	;@4942D
	push	word ptr [bp+4]	;@49430
	call	SLASH_FIX	;@49433
	push	word ptr [bp+6]	;@49436
	push	word ptr [bp+4]	;@49439
	call	PUT_STRING	;@4943C
	pop	bp	;@4943F
	dec	bp	;@49440
	ret	4	;@49441
FILE_APPEND_CALLBACK:	inc	bp	;@49444
	push	bp	;@49445
	mov	bp, sp	;@49446
	sub	sp, 10h	;@49448
	push	word ptr [bp+6]	;@4944B
	push	word ptr [bp+4]	;@4944E
	xor	ax, ax	;@49451
	xor	dx, dx	;@49453
	push	ax	;@49455
	push	dx	;@49456
	push	ax	;@49457
	push	dx	;@49458
	push	ss	;@49459
	lea	ax, [bp-10h]	;@4945A
	push	ax	;@4945D
	push	ss	;@4945E
	lea	ax, [bp-6]	;@4945F
	push	ax	;@49462
	db	9Ah, 3Bh, 0, 98h, 0	; lcall 0x98, 0x3b	;@49463
	push	ss	;@49468
	lea	ax, [bp-6]	;@49469
	push	ax	;@4946C
	push	ds	;@4946D
	mov	ax, 2539h	;@4946E
	push	ax	;@49471
	db	9Ah, 0Ah, 0, 18h, 1	; lcall 0x118, 0xa	;@49472
	or	ax, ax	;@49477
	jne	@@1	;@49479
	push	word ptr [bp+6]	;@4947B
	push	word ptr [bp+4]	;@4947E
	call	STRIP_EXTENSION	;@49481
	push	ds	;@49484
	mov	ax, 2710h	;@49485
	push	ax	;@49488
	call	PUT_STRING	;@49489
	push	word ptr [bp+6]	;@4948C
	push	word ptr [bp+4]	;@4948F
	jmp	short @@2	;@49492
@@1:	push	ds	;@49494
	mov	ax, 2710h	;@49495
	push	ax	;@49498
	call	PUT_STRING	;@49499
	push	ds	;@4949C
	mov	ax, 69BAh	;@4949D
	push	ax	;@494A0
	push	word ptr ds:[176Ch]	;@494A1
	push	word ptr ds:[176Ah]	;@494A5
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@494A9
	push	ds	;@494AE
	mov	ax, 69BAh	;@494AF
	push	ax	;@494B2
	db	9Ah, 5, 0, 80h, 0	; lcall 0x80, 5	;@494B3
	push	ds	;@494B8
	mov	ax, 69BAh	;@494B9
	push	ax	;@494BC
	call	PUT_PATH	;@494BD
	push	ss	;@494C0
	lea	ax, [bp-10h]	;@494C1
	push	ax	;@494C4
@@2:	call	PUT_PATH	;@494C5
	mov	ax, 1	;@494C8
	mov	sp, bp	;@494CB
	pop	bp	;@494CD
	dec	bp	;@494CE
	ret	4	;@494CF
L494D2:	push	bp	;@494D2
	mov	bp, sp	;@494D3
	push	word ptr [bp+8]	;@494D5
	push	word ptr [bp+6]	;@494D8
	call	HAS_LIB_EXTENSION	;@494DB
	or	ax, ax	;@494DE
	je	@@1	;@494E0
	mov	word ptr ds:[252Eh], 1	;@494E2
	jmp	short @@2	;@494E8
@@1:	push	word ptr [bp+8]	;@494EA
	push	word ptr [bp+6]	;@494ED
	push	ds	;@494F0
	mov	ax, 1519h	;@494F1
	push	ax	;@494F4
	push	cs	;@494F5
	call	L4904E	;@494F6
	mov	word ptr [bp+8], dx	;@494F9
	mov	word ptr [bp+6], ax	;@494FC
	push	word ptr [bp+8]	;@494FF
	push	word ptr [bp+6]	;@49502
	mov	ax, 524h	;@49505
	push	ax	;@49508
	call	EXPAND_WILDCARDS	;@49509
@@2:	pop	bp	;@4950C
	retf	4	;@4950D
C51_EMIT_PATH_CALLBACK:	inc	bp	;@49510
	push	bp	;@49511
	mov	bp, sp	;@49512
	push	word ptr [bp+6]	;@49514
	push	word ptr [bp+4]	;@49517
	call	PUT_PATH	;@4951A
	push	ds	;@4951D
	mov	ax, 2710h	;@4951E
	push	ax	;@49521
	call	PUT_STRING	;@49522
	mov	ax, 1	;@49525
	pop	bp	;@49528
	dec	bp	;@49529
	ret	4	;@4952A
	push	bp	;@4952D
	mov	bp, sp	;@4952E
	sub	sp, 12h	;@49530
	push	si	;@49533
	push	di	;@49534
	push	ds	;@49535
	mov	ax, 7AAAh	;@49536
	push	ax	;@49539
	db	9Ah, 2, 51h, 10h, 0	; lcall 0x10, 0x5102	;@4953A
	or	ax, ax	;@4953F
	je	@@1	;@49541
	jmp	@@96	;@49543
@@1:	cmp	byte ptr ds:[171Ch], 0	;@49546
	je	@@2	;@4954B
	jmp	@@96	;@4954D
@@2:	cmp	word ptr ds:[84BAh], 0	;@49550
	jle	@@3	;@49555
	jmp	@@96	;@49557
@@3:	push	ds	;@4955A
	mov	ax, 2714h	;@4955B
	push	ax	;@4955E
	db	9Ah, 4, 0, 30h, 0	; lcall 0x30, 4	;@4955F
	mov	word ptr [bp-2], ax	;@49564
	cmp	word ptr [bp-2], 0	;@49567
	jge	@@4	;@4956B
	mov	ax, 3Bh	;@4956D
	push	ax	;@49570
	nop	;@49571
	push	cs	;@49572
	call	L49D61	;@49573
@@4:	cmp	byte ptr ds:[1796h], 0	;@49576
	je	@@10	;@4957B
	cmp	byte ptr ds:[1796h], 2	;@4957D
	je	@@5	;@49582
	cmp	byte ptr ds:[1796h], 5	;@49584
	jne	@@6	;@49589
@@5:	mov	ax, 1	;@4958B
	jmp	short @@7	;@4958E
@@6:	xor	ax, ax	;@49590
@@7:	mov	byte ptr [bp-12h], al	;@49592
	mov	al, byte ptr ds:[170Fh]	;@49595
	cbw	;@49598
	mov	dx, 6	;@49599
	imul	dx	;@4959C
	add	ax, 24ACh	;@4959E
	mov	word ptr [bp-0Ah], ax	;@495A1
	cmp	byte ptr [bp-12h], 0	;@495A4
	je	@@8	;@495A8
	mov	al, 64h	;@495AA
	jmp	short @@9	;@495AC
@@8:	mov	al, 77h	;@495AE
@@9:	mov	bx, word ptr [bp-0Ah]	;@495B0
	mov	bx, word ptr [bx]	;@495B3
	mov	byte ptr [bx+2], al	;@495B5
	jmp	short @@11	;@495B8
@@10:	mov	al, byte ptr ds:[170Fh]	;@495BA
	cbw	;@495BD
	mov	dx, 6	;@495BE
	imul	dx	;@495C1
	add	ax, 247Ch	;@495C3
	mov	word ptr [bp-0Ah], ax	;@495C6
@@11:	cmp	byte ptr ds:[179Ah], 0	;@495C9
	je	@@12	;@495CE
	mov	al, byte ptr ds:[1796h]	;@495D0
	cbw	;@495D3
	or	ax, ax	;@495D4
	jne	@@12	;@495D6
	push	ds	;@495D8
	mov	al, byte ptr ds:[170Fh]	;@495D9
	cbw	;@495DC
	shl	ax, 1	;@495DD
	mov	bx, ax	;@495DF
	push	word ptr [bx+24A0h]	;@495E1
	jmp	short @@13	;@495E5
@@12:	push	ds	;@495E7
	mov	bx, word ptr [bp-0Ah]	;@495E8
	push	word ptr [bx]	;@495EB
@@13:	xor	ax, ax	;@495ED
	push	ax	;@495EF
	call	FIND_FILE	;@495F0
	push	ds	;@495F3
	mov	ax, 69BAh	;@495F4
	push	ax	;@495F7
	call	PUT_PATH	;@495F8
	cmp	byte ptr ds:[1796h], 0	;@495FB
	je	@@14	;@49600
	mov	al, byte ptr ds:[170Fh]	;@49602
	mov	byte ptr [bp-11h], al	;@49605
	cmp	byte ptr [bp-12h], 0	;@49608
	je	@@14	;@4960C
	cbw	;@4960E
	mov	bx, ax	;@4960F
	mov	al, byte ptr [bx+2530h]	;@49611
	mov	byte ptr [bp-11h], al	;@49615
	cbw	;@49618
	mov	dx, 6	;@49619
	imul	dx	;@4961C
	add	ax, 24ACh	;@4961E
	mov	word ptr [bp-0Ah], ax	;@49621
@@14:	mov	ax, word ptr [bp+0Ah]	;@49624
	mov	word ptr [bp-4], ax	;@49627
	mov	ax, word ptr [bp+8]	;@4962A
	mov	dx, word ptr [bp+6]	;@4962D
	mov	word ptr [bp-6], ax	;@49630
	mov	word ptr [bp-8], dx	;@49633
	mov	word ptr [bp-10h], 0	;@49636
	mov	al, byte ptr ds:[1720h]	;@4963B
	cbw	;@4963E
	mov	di, ax	;@4963F
	xor	si, si	;@49641
	jmp	short @@21	;@49643
@@15:	les	bx, dword ptr [bp+6]	;@49645
	les	bx, dword ptr es:[bx]	;@49648
	cmp	byte ptr es:[bx], 2Dh	;@4964B
	jne	@@20	;@4964F
	les	bx, dword ptr [bp+6]	;@49651
	les	bx, dword ptr es:[bx]	;@49654
	cmp	byte ptr es:[bx+1], 76h	;@49657
	jne	@@20	;@4965C
	les	bx, dword ptr [bp+6]	;@4965E
	les	bx, dword ptr es:[bx]	;@49661
	cmp	byte ptr es:[bx+2], 69h	;@49664
	je	@@20	;@49669
	les	bx, dword ptr [bp+6]	;@4966B
	les	bx, dword ptr es:[bx]	;@4966E
	mov	al, byte ptr es:[bx+2]	;@49671
	cbw	;@49675
	neg	ax	;@49676
	sbb	ax, ax	;@49678
	inc	ax	;@4967A
	mov	si, ax	;@4967B
	or	si, si	;@4967D
	je	@@16	;@4967F
	or	di, di	;@49681
	je	@@17	;@49683
@@16:	or	si, si	;@49685
	jne	@@18	;@49687
	or	di, di	;@49689
	je	@@18	;@4968B
@@17:	mov	ax, 1	;@4968D
	jmp	short @@19	;@49690
@@18:	xor	ax, ax	;@49692
@@19:	or	word ptr [bp-10h], ax	;@49694
@@20:	add	word ptr [bp+6], 4	;@49697
	dec	word ptr [bp+0Ah]	;@4969B
@@21:	cmp	word ptr [bp+0Ah], 0	;@4969E
	jg	@@15	;@496A2
	mov	ax, word ptr [bp-4]	;@496A4
	mov	word ptr [bp+0Ah], ax	;@496A7
	mov	ax, word ptr [bp-6]	;@496AA
	mov	dx, word ptr [bp-8]	;@496AD
	mov	word ptr [bp+8], ax	;@496B0
	mov	word ptr [bp+6], dx	;@496B3
	mov	al, byte ptr ds:[1720h]	;@496B6
	cbw	;@496B9
	mov	si, ax	;@496BA
	cmp	byte ptr ds:[1720h], 0	;@496BC
	je	@@22	;@496C1
	cmp	word ptr [bp-10h], 0	;@496C3
	jne	@@22	;@496C7
	mov	ax, 1	;@496C9
	jmp	short @@23	;@496CC
@@22:	xor	ax, ax	;@496CE
@@23:	mov	di, ax	;@496D0
	mov	word ptr [bp-0Ch], 0	;@496D2
	mov	al, byte ptr ds:[1794h]	;@496D7
	cbw	;@496DA
	mov	word ptr [bp-0Eh], ax	;@496DB
	jmp	@@45	;@496DE
@@24:	les	bx, dword ptr [bp+6]	;@496E1
	les	bx, dword ptr es:[bx]	;@496E4
	cmp	byte ptr es:[bx], 2Dh	;@496E7
	jne	@@27	;@496EB
	les	bx, dword ptr [bp+6]	;@496ED
	les	bx, dword ptr es:[bx]	;@496F0
	cmp	byte ptr es:[bx+1], 59h	;@496F3
	jne	@@25	;@496F8
	les	bx, dword ptr [bp+6]	;@496FA
	les	bx, dword ptr es:[bx]	;@496FD
	mov	al, byte ptr es:[bx+3]	;@49700
	cbw	;@49704
	neg	ax	;@49705
	sbb	ax, ax	;@49707
	inc	ax	;@49709
	mov	word ptr [bp-0Eh], ax	;@4970A
	jmp	@@44	;@4970D
@@25:	les	bx, dword ptr [bp+6]	;@49710
	les	bx, dword ptr es:[bx]	;@49713
	cmp	byte ptr es:[bx+2], 69h	;@49716
	jne	@@26	;@4971B
	jmp	@@44	;@4971D
@@26:	les	bx, dword ptr [bp+6]	;@49720
	les	bx, dword ptr es:[bx]	;@49723
	mov	al, byte ptr es:[bx+2]	;@49726
	cbw	;@4972A
	neg	ax	;@4972B
	sbb	ax, ax	;@4972D
	inc	ax	;@4972F
	mov	si, ax	;@49730
	jmp	@@44	;@49732
@@27:	les	bx, dword ptr [bp+6]	;@49735
	push	word ptr es:[bx+2]	;@49738
	push	word ptr es:[bx]	;@4973C
	call	HAS_LIB_EXTENSION	;@4973F
	or	ax, ax	;@49742
	je	@@28	;@49744
	jmp	@@43	;@49746
@@28:	cmp	word ptr [bp-0Eh], 0	;@49749
	je	@@29	;@4974D
	cmp	word ptr [bp-0Ch], 0	;@4974F
	je	@@32	;@49753
@@29:	cmp	word ptr [bp-0Eh], 0	;@49755
	jne	@@30	;@49759
	cmp	word ptr [bp-0Ch], 0	;@4975B
	jne	@@32	;@4975F
@@30:	or	si, si	;@49761
	je	@@31	;@49763
	or	di, di	;@49765
	je	@@32	;@49767
@@31:	or	si, si	;@49769
	jne	@@42	;@4976B
	or	di, di	;@4976D
	je	@@42	;@4976F
@@32:	push	ds	;@49771
	mov	ax, 2710h	;@49772
	push	ax	;@49775
	call	PUT_STRING	;@49776
	cmp	word ptr [bp-0Ch], 0	;@49779
	je	@@33	;@4977D
	cmp	word ptr [bp-0Eh], 0	;@4977F
	je	@@34	;@49783
@@33:	cmp	word ptr [bp-0Ch], 0	;@49785
	jne	@@37	;@49789
	cmp	word ptr [bp-0Eh], 0	;@4978B
	je	@@37	;@4978F
@@34:	mov	ax, word ptr [bp-0Eh]	;@49791
	mov	word ptr [bp-0Ch], ax	;@49794
	push	ds	;@49797
	cmp	word ptr [bp-0Ch], 0	;@49798
	je	@@35	;@4979C
	mov	ax, 267Bh	;@4979E
	jmp	short @@36	;@497A1
@@35:	mov	ax, 271Fh	;@497A3
@@36:	push	ax	;@497A6
	call	PUT_STRING	;@497A7
@@37:	or	di, di	;@497AA
	je	@@38	;@497AC
	or	si, si	;@497AE
	je	@@39	;@497B0
@@38:	or	di, di	;@497B2
	jne	@@42	;@497B4
	or	si, si	;@497B6
	je	@@42	;@497B8
@@39:	mov	di, si	;@497BA
	push	ds	;@497BC
	or	di, di	;@497BD
	je	@@40	;@497BF
	mov	ax, 2723h	;@497C1
	jmp	short @@41	;@497C4
@@40:	mov	ax, 2727h	;@497C6
@@41:	push	ax	;@497C9
	call	PUT_STRING	;@497CA
@@42:	les	bx, dword ptr [bp+6]	;@497CD
	push	word ptr es:[bx+2]	;@497D0
	push	word ptr es:[bx]	;@497D4
	push	cs	;@497D7
	call	L494D2	;@497D8
	jmp	short @@44	;@497DB
@@43:	mov	word ptr ds:[252Eh], 1	;@497DD
@@44:	add	word ptr [bp+6], 4	;@497E3
	dec	word ptr [bp+0Ah]	;@497E7
@@45:	cmp	word ptr [bp+0Ah], 0	;@497EA
	jle	@@46	;@497EE
	jmp	@@24	;@497F0
@@46:	push	ds	;@497F3
	mov	ax, 266Eh	;@497F4
	push	ax	;@497F7
	call	PUT_STRING	;@497F8
	push	ds	;@497FB
	mov	ax, 69BAh	;@497FC
	push	ax	;@497FF
	push	word ptr ds:[176Ch]	;@49800
	push	word ptr ds:[176Ah]	;@49804
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@49808
	push	ds	;@4980D
	mov	ax, 69BAh	;@4980E
	push	ax	;@49811
	db	9Ah, 5, 0, 80h, 0	; lcall 0x80, 5	;@49812
	push	ds	;@49817
	mov	ax, 69BAh	;@49818
	push	ax	;@4981B
	call	PUT_PATH	;@4981C
	push	word ptr ds:[1780h]	;@4981F
	push	word ptr ds:[177Eh]	;@49823
	call	PUT_PATH	;@49827
	cmp	byte ptr ds:[1796h], 0	;@4982A
	je	@@47	;@4982F
	cmp	byte ptr [bp-12h], 0	;@49831
	je	@@47	;@49835
	push	word ptr ds:[1780h]	;@49837
	push	word ptr ds:[177Eh]	;@4983B
	xor	ax, ax	;@4983F
	xor	dx, dx	;@49841
	push	ax	;@49843
	push	dx	;@49844
	push	ax	;@49845
	push	dx	;@49846
	push	ax	;@49847
	push	dx	;@49848
	push	ax	;@49849
	push	dx	;@4984A
	db	9Ah, 3Bh, 0, 98h, 0	; lcall 0x98, 0x3b	;@4984B
	test	ax, 2	;@49850
	jne	@@47	;@49853
	push	ds	;@49855
	mov	ax, 272Bh	;@49856
	push	ax	;@49859
	call	PUT_STRING	;@4985A
@@47:	push	ds	;@4985D
	mov	ax, 266Eh	;@4985E
	push	ax	;@49861
	call	PUT_STRING	;@49862
	cmp	word ptr [bp-10h], 0	;@49865
	je	@@48	;@49869
	mov	byte ptr ds:[24F9h], 0	;@4986B
@@48:	mov	word ptr [bp-2], 0	;@49870
	jmp	short @@51	;@49875
@@49:	mov	bx, word ptr [bp-2]	;@49877
	cmp	byte ptr [bx+24E4h], 0	;@4987A
	je	@@50	;@4987F
	mov	al, 2Fh	;@49881
	push	ax	;@49883
	db	9Ah, 74h, 0, 30h, 0	; lcall 0x30, 0x74	;@49884
	mov	al, byte ptr [bp-2]	;@49889
	add	al, 61h	;@4988C
	push	ax	;@4988E
	db	9Ah, 74h, 0, 30h, 0	; lcall 0x30, 0x74	;@4988F
@@50:	inc	word ptr [bp-2]	;@49894
@@51:	cmp	word ptr [bp-2], 1Ah	;@49897
	jl	@@49	;@4989B
	mov	word ptr [bp-2], 0	;@4989D
	jmp	short @@54	;@498A2
@@52:	mov	bx, word ptr [bp-2]	;@498A4
	cmp	byte ptr [bx+24FEh], 0	;@498A7
	je	@@53	;@498AC
	mov	al, 2Fh	;@498AE
	push	ax	;@498B0
	db	9Ah, 74h, 0, 30h, 0	; lcall 0x30, 0x74	;@498B1
	mov	al, byte ptr [bp-2]	;@498B6
	add	al, 41h	;@498B9
	push	ax	;@498BB
	db	9Ah, 74h, 0, 30h, 0	; lcall 0x30, 0x74	;@498BC
@@53:	inc	word ptr [bp-2]	;@498C1
@@54:	cmp	word ptr [bp-2], 1Ah	;@498C4
	jl	@@52	;@498C8
	mov	word ptr [bp-2], 0	;@498CA
	jmp	short @@57	;@498CF
@@55:	mov	bx, word ptr [bp-2]	;@498D1
	cmp	byte ptr [bx+2518h], 0	;@498D4
	je	@@56	;@498D9
	mov	al, 2Fh	;@498DB
	push	ax	;@498DD
	db	9Ah, 74h, 0, 30h, 0	; lcall 0x30, 0x74	;@498DE
	mov	al, byte ptr [bp-2]	;@498E3
	add	al, 30h	;@498E6
	push	ax	;@498E8
	db	9Ah, 74h, 0, 30h, 0	; lcall 0x30, 0x74	;@498E9
@@56:	inc	word ptr [bp-2]	;@498EE
@@57:	cmp	word ptr [bp-2], 0Ah	;@498F1
	jl	@@55	;@498F5
	mov	word ptr [bp-2], 0	;@498F7
	jmp	short @@60	;@498FC
@@58:	mov	bx, word ptr [bp-2]	;@498FE
	cmp	byte ptr [bx-7B40h], 0	;@49901
	je	@@59	;@49906
	push	ds	;@49908
	mov	ax, 2730h	;@49909
	push	ax	;@4990C
	call	PUT_STRING	;@4990D
	mov	al, byte ptr [bp-2]	;@49910
	add	al, 61h	;@49913
	push	ax	;@49915
	db	9Ah, 74h, 0, 30h, 0	; lcall 0x30, 0x74	;@49916
@@59:	inc	word ptr [bp-2]	;@4991B
@@60:	cmp	word ptr [bp-2], 1Ah	;@4991E
	jl	@@58	;@49922
	cmp	byte ptr ds:[1796h], 0	;@49924
	je	@@61	;@49929
	cmp	byte ptr [bp-12h], 0	;@4992B
	je	@@61	;@4992F
	mov	byte ptr ds:[84F0h], 0	;@49931
	push	ds	;@49936
	mov	ax, 2733h	;@49937
	push	ax	;@4993A
	call	PUT_STRING	;@4993B
@@61:	mov	word ptr [bp-2], 0	;@4993E
	jmp	short @@64	;@49943
@@62:	mov	bx, word ptr [bp-2]	;@49945
	cmp	byte ptr [bx-7B26h], 0	;@49948
	je	@@63	;@4994D
	push	ds	;@4994F
	mov	ax, 2738h	;@49950
	push	ax	;@49953
	call	PUT_STRING	;@49954
	mov	al, byte ptr [bp-2]	;@49957
	add	al, 61h	;@4995A
	push	ax	;@4995C
	db	9Ah, 74h, 0, 30h, 0	; lcall 0x30, 0x74	;@4995D
@@63:	inc	word ptr [bp-2]	;@49962
@@64:	cmp	word ptr [bp-2], 1Ah	;@49965
	jl	@@62	;@49969
	push	ds	;@4996B
	mov	ax, 266Eh	;@4996C
	push	ax	;@4996F
	call	PUT_STRING	;@49970
	cmp	word ptr ds:[252Eh], 0	;@49973
	jne	@@65	;@49978
	jmp	@@89	;@4997A
@@65:	xor	ax, ax	;@4997D
	mov	word ptr [bp-0Eh], ax	;@4997F
	mov	word ptr [bp-0Ch], ax	;@49982
	mov	al, byte ptr ds:[1720h]	;@49985
	cbw	;@49988
	mov	si, ax	;@49989
	jmp	@@87	;@4998B
@@66:	les	bx, dword ptr [bp-8]	;@4998E
	les	bx, dword ptr es:[bx]	;@49991
	cmp	byte ptr es:[bx], 2Dh	;@49994
	jne	@@69	;@49998
	les	bx, dword ptr [bp-8]	;@4999A
	les	bx, dword ptr es:[bx]	;@4999D
	cmp	byte ptr es:[bx+1], 59h	;@499A0
	jne	@@67	;@499A5
	les	bx, dword ptr [bp-8]	;@499A7
	les	bx, dword ptr es:[bx]	;@499AA
	mov	al, byte ptr es:[bx+3]	;@499AD
	cbw	;@499B1
	neg	ax	;@499B2
	sbb	ax, ax	;@499B4
	inc	ax	;@499B6
	mov	word ptr [bp-0Eh], ax	;@499B7
	jmp	@@86	;@499BA
@@67:	les	bx, dword ptr [bp-8]	;@499BD
	les	bx, dword ptr es:[bx]	;@499C0
	cmp	byte ptr es:[bx+2], 69h	;@499C3
	jne	@@68	;@499C8
	jmp	@@86	;@499CA
@@68:	les	bx, dword ptr [bp-8]	;@499CD
	les	bx, dword ptr es:[bx]	;@499D0
	mov	al, byte ptr es:[bx+2]	;@499D3
	cbw	;@499D7
	neg	ax	;@499D8
	sbb	ax, ax	;@499DA
	inc	ax	;@499DC
	mov	si, ax	;@499DD
	jmp	@@86	;@499DF
@@69:	les	bx, dword ptr [bp-8]	;@499E2
	push	word ptr es:[bx+2]	;@499E5
	push	word ptr es:[bx]	;@499E9
	call	HAS_LIB_EXTENSION	;@499EC
	or	ax, ax	;@499EF
	jne	@@70	;@499F1
	jmp	@@86	;@499F3
@@70:	cmp	word ptr [bp-0Eh], 0	;@499F6
	je	@@71	;@499FA
	cmp	word ptr [bp-0Ch], 0	;@499FC
	je	@@74	;@49A00
@@71:	cmp	word ptr [bp-0Eh], 0	;@49A02
	jne	@@72	;@49A06
	cmp	word ptr [bp-0Ch], 0	;@49A08
	jne	@@74	;@49A0C
@@72:	or	si, si	;@49A0E
	je	@@73	;@49A10
	or	di, di	;@49A12
	je	@@74	;@49A14
@@73:	or	si, si	;@49A16
	jne	@@85	;@49A18
	or	di, di	;@49A1A
	je	@@85	;@49A1C
@@74:	cmp	word ptr [bp-0Eh], 0	;@49A1E
	je	@@75	;@49A22
	cmp	word ptr [bp-0Ch], 0	;@49A24
	je	@@76	;@49A28
@@75:	cmp	word ptr [bp-0Eh], 0	;@49A2A
	jne	@@79	;@49A2E
	cmp	word ptr [bp-0Ch], 0	;@49A30
	je	@@79	;@49A34
@@76:	mov	ax, word ptr [bp-0Eh]	;@49A36
	mov	word ptr [bp-0Ch], ax	;@49A39
	push	ds	;@49A3C
	cmp	word ptr [bp-0Ch], 0	;@49A3D
	je	@@77	;@49A41
	mov	ax, 267Bh	;@49A43
	jmp	short @@78	;@49A46
@@77:	mov	ax, 271Fh	;@49A48
@@78:	push	ax	;@49A4B
	call	PUT_STRING	;@49A4C
@@79:	or	si, si	;@49A4F
	je	@@80	;@49A51
	or	di, di	;@49A53
	je	@@81	;@49A55
@@80:	or	si, si	;@49A57
	jne	@@84	;@49A59
	or	di, di	;@49A5B
	je	@@84	;@49A5D
@@81:	mov	di, si	;@49A5F
	push	ds	;@49A61
	or	di, di	;@49A62
	je	@@82	;@49A64
	mov	ax, 2723h	;@49A66
	jmp	short @@83	;@49A69
@@82:	mov	ax, 2727h	;@49A6B
@@83:	push	ax	;@49A6E
	call	PUT_STRING	;@49A6F
@@84:	push	ds	;@49A72
	mov	ax, 2710h	;@49A73
	push	ax	;@49A76
	call	PUT_STRING	;@49A77
@@85:	les	bx, dword ptr [bp-8]	;@49A7A
	push	word ptr es:[bx+2]	;@49A7D
	push	word ptr es:[bx]	;@49A81
	mov	ax, 1	;@49A84
	push	ax	;@49A87
	call	FIND_FILE	;@49A88
	push	ds	;@49A8B
	mov	ax, 69BAh	;@49A8C
	push	ax	;@49A8F
	mov	ax, 5F0h	;@49A90
	push	ax	;@49A93
	call	EXPAND_WILDCARDS	;@49A94
@@86:	add	word ptr [bp-8], 4	;@49A97
	dec	word ptr [bp-4]	;@49A9B
@@87:	cmp	word ptr [bp-4], 0	;@49A9E
	jle	@@88	;@49AA2
	jmp	@@66	;@49AA4
@@88:	cmp	word ptr [bp-0Ch], 0	;@49AA7
	je	@@89	;@49AAB
	push	ds	;@49AAD
	mov	ax, 273Bh	;@49AAE
	push	ax	;@49AB1
	call	PUT_STRING	;@49AB2
@@89:	cmp	byte ptr ds:[1729h], 0	;@49AB5
	je	@@90	;@49ABA
	push	ds	;@49ABC
	mov	ax, 2742h	;@49ABD
	push	ax	;@49AC0
	xor	ax, ax	;@49AC1
	push	ax	;@49AC3
	call	FIND_FILE	;@49AC4
	push	ds	;@49AC7
	mov	ax, 69BAh	;@49AC8
	push	ax	;@49ACB
	call	PUT_PATH	;@49ACC
	push	ds	;@49ACF
	mov	ax, 2710h	;@49AD0
	push	ax	;@49AD3
	call	PUT_STRING	;@49AD4
@@90:	cmp	byte ptr ds:[1796h], 0	;@49AD7
	je	@@91	;@49ADC
	push	ds	;@49ADE
	mov	ax, 274Eh	;@49ADF
	push	ax	;@49AE2
	xor	ax, ax	;@49AE3
	push	ax	;@49AE5
	call	FIND_FILE	;@49AE6
	push	ds	;@49AE9
	mov	ax, 69BAh	;@49AEA
	push	ax	;@49AED
	call	PUT_PATH	;@49AEE
	push	ds	;@49AF1
	mov	ax, 2710h	;@49AF2
	push	ax	;@49AF5
	call	PUT_STRING	;@49AF6
	push	ds	;@49AF9
	mov	al, byte ptr [bp-11h]	;@49AFA
	cbw	;@49AFD
	shl	ax, 1	;@49AFE
	mov	bx, ax	;@49B00
	push	word ptr [bx+24D0h]	;@49B02
	xor	ax, ax	;@49B06
	push	ax	;@49B08
	call	FIND_FILE	;@49B09
	push	ds	;@49B0C
	mov	ax, 69BAh	;@49B0D
	push	ax	;@49B10
	call	PUT_PATH	;@49B11
	push	ds	;@49B14
	mov	ax, 2710h	;@49B15
	push	ax	;@49B18
	call	PUT_STRING	;@49B19
	cmp	byte ptr ds:[1713h], 0	;@49B1C
	je	@@94	;@49B21
	push	ds	;@49B23
	mov	bx, word ptr [bp-0Ah]	;@49B24
	push	word ptr [bx+4]	;@49B27
	xor	ax, ax	;@49B2A
	push	ax	;@49B2C
	call	FIND_FILE	;@49B2D
	push	ds	;@49B30
	mov	ax, 69BAh	;@49B31
	push	ax	;@49B34
	call	PUT_PATH	;@49B35
	push	ds	;@49B38
	mov	ax, 2710h	;@49B39
	push	ax	;@49B3C
	call	PUT_STRING	;@49B3D
	jmp	short @@94	;@49B40
@@91:	cmp	byte ptr ds:[1713h], 0	;@49B42
	je	@@94	;@49B47
	cmp	byte ptr ds:[1713h], 1	;@49B49
	jne	@@92	;@49B4E
	push	ds	;@49B50
	mov	ax, 2759h	;@49B51
	jmp	short @@93	;@49B54
@@92:	push	ds	;@49B56
	mov	ax, 2761h	;@49B57
@@93:	push	ax	;@49B5A
	xor	ax, ax	;@49B5B
	push	ax	;@49B5D
	call	FIND_FILE	;@49B5E
	push	ds	;@49B61
	mov	ax, 69BAh	;@49B62
	push	ax	;@49B65
	call	PUT_PATH	;@49B66
	push	ds	;@49B69
	mov	ax, 2710h	;@49B6A
	push	ax	;@49B6D
	call	PUT_STRING	;@49B6E
	push	ds	;@49B71
	mov	bx, word ptr [bp-0Ah]	;@49B72
	push	word ptr [bx+4]	;@49B75
	xor	ax, ax	;@49B78
	push	ax	;@49B7A
	call	FIND_FILE	;@49B7B
	push	ds	;@49B7E
	mov	ax, 69BAh	;@49B7F
	push	ax	;@49B82
	call	PUT_PATH	;@49B83
	push	ds	;@49B86
	mov	ax, 2710h	;@49B87
	push	ax	;@49B8A
	call	PUT_STRING	;@49B8B
@@94:	push	ds	;@49B8E
	mov	bx, word ptr [bp-0Ah]	;@49B8F
	push	word ptr [bx+2]	;@49B92
	xor	ax, ax	;@49B95
	push	ax	;@49B97
	call	FIND_FILE	;@49B98
	push	ds	;@49B9B
	mov	ax, 69BAh	;@49B9C
	push	ax	;@49B9F
	call	PUT_PATH	;@49BA0
	cmp	byte ptr ds:[1796h], 0	;@49BA3
	je	@@95	;@49BA8
	push	ds	;@49BAA
	mov	ax, 69BAh	;@49BAB
	push	ax	;@49BAE
	push	word ptr ds:[1780h]	;@49BAF
	push	word ptr ds:[177Eh]	;@49BB3
	push	ds	;@49BB7
	mov	ax, 276Ah	;@49BB8
	push	ax	;@49BBB
	call	BCC_STRING_CONCAT_NEAR	;@49BBC
	push	dx	;@49BBF
	push	ax	;@49BC0
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@49BC1
	push	ds	;@49BC6
	mov	ax, 69BAh	;@49BC7
	push	ax	;@49BCA
	call	SLASH_FIX	;@49BCB
	push	ds	;@49BCE
	mov	ax, 69BAh	;@49BCF
	push	ax	;@49BD2
	db	9Ah, 20h, 0, 80h, 3	; lcall 0x380, 0x20	;@49BD3
	or	ax, dx	;@49BD8
	je	@@95	;@49BDA
	push	ds	;@49BDC
	mov	ax, 266Eh	;@49BDD
	push	ax	;@49BE0
	call	PUT_STRING	;@49BE1
	push	ds	;@49BE4
	mov	ax, 69BAh	;@49BE5
	push	ax	;@49BE8
	call	PUT_STRING	;@49BE9
@@95:	db	9Ah, 0C5h, 0, 30h, 0	; lcall 0x30, 0xc5	;@49BEC
	push	ds	;@49BF1
	mov	ax, 276Fh	;@49BF2
	push	ax	;@49BF5
	push	ds	;@49BF6
	mov	ax, 2779h	;@49BF7
	push	ax	;@49BFA
	db	9Ah, 88h, 3, 8, 0	; lcall 8, 0x388	;@49BFB
	mov	word ptr [bp-2], ax	;@49C00
	push	ds	;@49C03
	mov	ax, 2714h	;@49C04
	push	ax	;@49C07
	db	9Ah, 7, 0, 30h, 1	; lcall 0x130, 7	;@49C08
	cmp	word ptr [bp-2], 1	;@49C0D
	jl	@@96	;@49C11
	mov	word ptr ds:[84BAh], 1	;@49C13
@@96:	pop	di	;@49C19
	pop	si	;@49C1A
	mov	sp, bp	;@49C1B
	pop	bp	;@49C1D
	retf	6	;@49C1E
HAS_LIB_EXTENSION:	inc	bp	;@49C21
	push	bp	;@49C22
	mov	bp, sp	;@49C23
	sub	sp, 8	;@49C25
	push	word ptr [bp+6]	;@49C28
	push	word ptr [bp+4]	;@49C2B
	xor	ax, ax	;@49C2E
	xor	dx, dx	;@49C30
	push	ax	;@49C32
	push	dx	;@49C33
	push	ax	;@49C34
	push	dx	;@49C35
	push	ax	;@49C36
	push	dx	;@49C37
	push	ss	;@49C38
	lea	ax, [bp-6]	;@49C39
	push	ax	;@49C3C
	db	9Ah, 3Bh, 0, 98h, 0	; lcall 0x98, 0x3b	;@49C3D
	mov	word ptr [bp-8], ax	;@49C42
	test	word ptr [bp-8], 2	;@49C45
	je	@@1	;@49C4A
	push	ss	;@49C4C
	lea	ax, [bp-6]	;@49C4D
	push	ax	;@49C50
	push	ds	;@49C51
	mov	ax, 2540h	;@49C52
	push	ax	;@49C55
	db	9Ah, 0Ah, 0, 18h, 1	; lcall 0x118, 0xa	;@49C56
	or	ax, ax	;@49C5B
	jne	@@1	;@49C5D
	mov	ax, 1	;@49C5F
	jmp	short @@2	;@49C62
@@1:	xor	ax, ax	;@49C64
@@2:	mov	sp, bp	;@49C66
	pop	bp	;@49C68
	dec	bp	;@49C69
	ret	4	;@49C6A
EXPAND_WILDCARDS:	inc	bp	;@49C6D
	push	bp	;@49C6E
	mov	bp, sp	;@49C6F
	sub	sp, 0CAh	;@49C71
	push	word ptr [bp+8]	;@49C75
	push	word ptr [bp+6]	;@49C78
	push	ss	;@49C7B
	lea	ax, [bp-34h]	;@49C7C
	push	ax	;@49C7F
	xor	ax, ax	;@49C80
	push	ax	;@49C82
	db	9Ah, 4, 0, 0D0h, 0	; lcall 0xd0, 4	;@49C83
	or	ax, ax	;@49C88
	jge	@@1	;@49C8A
	mov	ax, 0FFFFh	;@49C8C
	jmp	@@6	;@49C8F
@@1:	push	word ptr [bp+8]	;@49C92
	push	word ptr [bp+6]	;@49C95
	push	ss	;@49C98
	lea	ax, [bp-4]	;@49C99
	push	ax	;@49C9C
	push	ss	;@49C9D
	lea	ax, [bp-0CAh]	;@49C9E
	push	ax	;@49CA2
	xor	ax, ax	;@49CA3
	xor	dx, dx	;@49CA5
	push	ax	;@49CA7
	push	dx	;@49CA8
	push	ax	;@49CA9
	push	dx	;@49CAA
	db	9Ah, 3Bh, 0, 98h, 0	; lcall 0x98, 0x3b	;@49CAB
@@2:	push	ss	;@49CB0
	lea	ax, [bp-86h]	;@49CB1
	push	ax	;@49CB5
	push	ss	;@49CB6
	lea	ax, [bp-4]	;@49CB7
	push	ax	;@49CBA
	push	ss	;@49CBB
	lea	ax, [bp-0CAh]	;@49CBC
	push	ax	;@49CC0
	push	ss	;@49CC1
	lea	ax, [bp-16h]	;@49CC2
	push	ax	;@49CC5
	xor	ax, ax	;@49CC6
	xor	dx, dx	;@49CC8
	push	ax	;@49CCA
	push	dx	;@49CCB
	db	9Ah, 4, 2, 98h, 0	; lcall 0x98, 0x204	;@49CCC
	lea	ax, [bp-86h]	;@49CD1
	mov	word ptr [bp-6], ss	;@49CD5
	mov	word ptr [bp-8], ax	;@49CD8
	jmp	short @@4	;@49CDB
@@3:	les	bx, dword ptr [bp-8]	;@49CDD
	mov	al, byte ptr es:[bx]	;@49CE0
	cbw	;@49CE3
	push	ax	;@49CE4
	db	9Ah, 0Fh, 0, 28h, 1	; lcall 0x128, 0xf	;@49CE5
	les	bx, dword ptr [bp-8]	;@49CEA
	mov	byte ptr es:[bx], al	;@49CED
	inc	word ptr [bp-8]	;@49CF0
@@4:	les	bx, dword ptr [bp-8]	;@49CF3
	cmp	byte ptr es:[bx], 0	;@49CF6
	jne	@@3	;@49CFA
	push	ss	;@49CFC
	lea	ax, [bp-86h]	;@49CFD
	push	ax	;@49D01
	call	word ptr [bp+4]	;@49D02
	or	ax, ax	;@49D05
	jne	@@5	;@49D07
	xor	ax, ax	;@49D09
	jmp	short @@6	;@49D0B
@@5:	push	ss	;@49D0D
	lea	ax, [bp-34h]	;@49D0E
	push	ax	;@49D11
	db	9Ah, 35h, 0, 0D0h, 0	; lcall 0xd0, 0x35	;@49D12
	or	ax, ax	;@49D17
	jge	@@2	;@49D19
	mov	ax, 1	;@49D1B
@@6:	mov	sp, bp	;@49D1E
	pop	bp	;@49D20
	dec	bp	;@49D21
	ret	6	;@49D22
STRIP_EXTENSION:	inc	bp	;@49D25
	push	bp	;@49D26
	mov	bp, sp	;@49D27
	push	word ptr [bp+6]	;@49D29
	push	word ptr [bp+4]	;@49D2C
	xor	ax, ax	;@49D2F
	xor	dx, dx	;@49D31
	push	ax	;@49D33
	push	dx	;@49D34
	push	ax	;@49D35
	push	dx	;@49D36
	push	ax	;@49D37
	push	dx	;@49D38
	push	ax	;@49D39
	push	dx	;@49D3A
	db	9Ah, 3Bh, 0, 98h, 0	; lcall 0x98, 0x3b	;@49D3B
	test	ax, 2	;@49D40
	je	@@1	;@49D43
	push	word ptr [bp+6]	;@49D45
	push	word ptr [bp+4]	;@49D48
	mov	ax, 2Eh	;@49D4B
	push	ax	;@49D4E
	db	9Ah, 31h, 0, 8, 1	; lcall 0x108, 0x31	;@49D4F
	mov	bx, ax	;@49D54
	mov	es, dx	;@49D56
	mov	byte ptr es:[bx], 0	;@49D58
@@1:	pop	bp	;@49D5C
	dec	bp	;@49D5D
	ret	4	;@49D5E
L49D61:	push	bp	;@49D61
	mov	bp, sp	;@49D62
	mov	al, 0	;@49D64
	mov	byte ptr ds:[1719h], al	;@49D66
	mov	byte ptr ds:[171Ah], al	;@49D69
	push	word ptr [bp+6]	;@49D6C
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@49D6F
	pop	cx	;@49D74
	mov	ax, 1	;@49D75
	push	ax	;@49D78
	db	9Ah, 9Fh, 0, 8, 0	; lcall 8, 0x9f	;@49D79
	pop	bp	;@49D7E
	retf	2	;@49D7F
	push	bp	;@49D82
	mov	bp, sp	;@49D83
	inc	word ptr ds:[84B4h]	;@49D85
	cmp	word ptr ds:[84B4h], 0C8h	;@49D89
	jbe	@@1	;@49D8F
	mov	ax, 0Bh	;@49D91
	push	ax	;@49D94
	xor	ax, ax	;@49D95
	push	ax	;@49D97
	push	ax	;@49D98
	db	9Ah, 1, 0, 88h, 0	; lcall 0x88, 1	;@49D99
	mov	word ptr ds:[84B4h], 0	;@49D9E
@@1:	pop	bp	;@49DA4
	retf	;@49DA5
FIND_FILE:	inc	bp	;@49DA6
	push	bp	;@49DA7
	mov	bp, sp	;@49DA8
	sub	sp, 30h	;@49DAA
	les	bx, dword ptr [bp+6]	;@49DAD
	cmp	byte ptr es:[bx+1], 3Ah	;@49DB0
	je	@@1	;@49DB5
	cmp	byte ptr es:[bx], 5Ch	;@49DB7
	je	@@1	;@49DBB
	cmp	byte ptr es:[bx], 2Fh	;@49DBD
	jne	@@2	;@49DC1
@@1:	jmp	short @@6	;@49DC3
@@2:	cmp	word ptr [bp+4], 0	;@49DC5
	je	@@3	;@49DC9
	push	word ptr [bp+8]	;@49DCB
	push	word ptr [bp+6]	;@49DCE
	push	ss	;@49DD1
	lea	ax, [bp-30h]	;@49DD2
	push	ax	;@49DD5
	xor	ax, ax	;@49DD6
	push	ax	;@49DD8
	db	9Ah, 4, 0, 0D0h, 0	; lcall 0xd0, 4	;@49DD9
	or	ax, ax	;@49DDE
	jl	@@3	;@49DE0
	jmp	short @@6	;@49DE2
@@3:	mov	ax, word ptr ds:[7A60h]	;@49DE4
	mov	dx, word ptr ds:[7A5Eh]	;@49DE7
	jmp	short @@5	;@49DEB
@@4:	push	ds	;@49DED
	mov	ax, 69BAh	;@49DEE
	push	ax	;@49DF1
	les	bx, dword ptr [bp-4]	;@49DF2
	push	word ptr es:[bx+8]	;@49DF5
	push	word ptr es:[bx+6]	;@49DF9
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@49DFD
	push	ds	;@49E02
	mov	ax, 69BAh	;@49E03
	push	ax	;@49E06
	push	word ptr [bp+8]	;@49E07
	push	word ptr [bp+6]	;@49E0A
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@49E0D
	push	ds	;@49E12
	mov	ax, 69BAh	;@49E13
	push	ax	;@49E16
	push	ss	;@49E17
	lea	ax, [bp-30h]	;@49E18
	push	ax	;@49E1B
	xor	ax, ax	;@49E1C
	push	ax	;@49E1E
	db	9Ah, 4, 0, 0D0h, 0	; lcall 0xd0, 4	;@49E1F
	or	ax, ax	;@49E24
	jge	@@7	;@49E26
	les	bx, dword ptr [bp-4]	;@49E28
	mov	ax, word ptr es:[bx+4]	;@49E2B
	mov	dx, word ptr es:[bx+2]	;@49E2F
@@5:	mov	word ptr [bp-2], ax	;@49E33
	mov	word ptr [bp-4], dx	;@49E36
	mov	ax, word ptr [bp-4]	;@49E39
	or	ax, word ptr [bp-2]	;@49E3C
	jne	@@4	;@49E3F
@@6:	push	ds	;@49E41
	mov	ax, 69BAh	;@49E42
	push	ax	;@49E45
	push	word ptr [bp+8]	;@49E46
	push	word ptr [bp+6]	;@49E49
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@49E4C
@@7:	mov	sp, bp	;@49E51
	pop	bp	;@49E53
	dec	bp	;@49E54
	ret	6	;@49E55
BCC_READ_FILE:	inc	bp	;@49E58
	push	bp	;@49E59
	mov	bp, sp	;@49E5A
	sub	sp, 8	;@49E5C
	push	si	;@49E5F
	push	di	;@49E60
	mov	ax, 8	;@49E61
	push	ax	;@49E64
	db	9Ah, 0Fh, 1, 28h, 0	; lcall 0x28, 0x10f	;@49E65
	mov	word ptr [bp-2], dx	;@49E6A
	mov	word ptr [bp-4], ax	;@49E6D
	les	bx, dword ptr [bp+4]	;@49E70
	mov	word ptr es:[bx+2], dx	;@49E73
	mov	word ptr es:[bx], ax	;@49E77
	push	word ptr [bp+8]	;@49E7A
	xor	ax, ax	;@49E7D
	xor	dx, dx	;@49E7F
	push	ax	;@49E81
	push	dx	;@49E82
	mov	ax, 2	;@49E83
	push	ax	;@49E86
	db	9Ah, 0, 0, 0F0h, 0	; lcall 0xf0, 0	;@49E87
	mov	di, ax	;@49E8C
	push	word ptr [bp+8]	;@49E8E
	xor	ax, ax	;@49E91
	xor	dx, dx	;@49E93
	push	ax	;@49E95
	push	dx	;@49E96
	push	ax	;@49E97
	db	9Ah, 0, 0, 0F0h, 0	; lcall 0xf0, 0	;@49E98
	mov	ax, di	;@49E9D
	inc	ax	;@49E9F
	push	ax	;@49EA0
	db	9Ah, 0Fh, 1, 28h, 0	; lcall 0x28, 0x10f	;@49EA1
	mov	word ptr [bp-6], dx	;@49EA6
	mov	word ptr [bp-8], ax	;@49EA9
	push	word ptr [bp+8]	;@49EAC
	push	word ptr [bp-6]	;@49EAF
	push	word ptr [bp-8]	;@49EB2
	push	di	;@49EB5
	db	9Ah, 2, 0, 0, 1	; lcall 0x100, 2	;@49EB6
	les	bx, dword ptr [bp-8]	;@49EBB
	mov	byte ptr es:[bx+di], 1Ah	;@49EBE
	les	bx, dword ptr [bp-4]	;@49EC2
	mov	ax, word ptr [bp-6]	;@49EC5
	mov	dx, word ptr [bp-8]	;@49EC8
	mov	word ptr es:[bx+6], ax	;@49ECB
	mov	word ptr es:[bx+4], dx	;@49ECF
	xor	di, di	;@49ED3
@@1:	les	bx, dword ptr [bp-8]	;@49ED5
	mov	al, byte ptr es:[bx]	;@49ED8
	cbw	;@49EDB
	mov	si, ax	;@49EDC
	inc	word ptr [bp-8]	;@49EDE
	test	byte ptr [si+5BA1h], 1	;@49EE1
	jne	@@1	;@49EE6
	cmp	si, 0Dh	;@49EE8
	je	@@1	;@49EEB
	or	si, si	;@49EED
	je	@@1	;@49EEF
	cmp	si, 1Ah	;@49EF1
	je	@@7	;@49EF4
	cmp	si, 3Bh	;@49EF6
	jne	@@4	;@49EF9
	jmp	short @@3	;@49EFB
@@2:	les	bx, dword ptr [bp-8]	;@49EFD
	mov	al, byte ptr es:[bx]	;@49F00
	cbw	;@49F03
	mov	si, ax	;@49F04
	inc	word ptr [bp-8]	;@49F06
@@3:	or	si, si	;@49F09
	je	@@1	;@49F0B
	cmp	si, 0Ah	;@49F0D
	jne	@@2	;@49F10
	jmp	@@1	;@49F12
@@4:	inc	di	;@49F14
@@5:	les	bx, dword ptr [bp-8]	;@49F15
	mov	al, byte ptr es:[bx]	;@49F18
	cbw	;@49F1B
	mov	si, ax	;@49F1C
	inc	word ptr [bp-8]	;@49F1E
	mov	al, byte ptr [si+5BA1h]	;@49F21
	cbw	;@49F25
	test	ax, 1	;@49F26
	jne	@@6	;@49F29
	cmp	si, 0Dh	;@49F2B
	je	@@6	;@49F2E
	cmp	si, 1Ah	;@49F30
	jne	@@5	;@49F33
@@6:	cmp	si, 1Ah	;@49F35
	je	@@7	;@49F38
	les	bx, dword ptr [bp-8]	;@49F3A
	mov	byte ptr es:[bx-1], 0	;@49F3D
	jmp	@@1	;@49F42
@@7:	mov	ax, di	;@49F44
	pop	di	;@49F46
	pop	si	;@49F47
	mov	sp, bp	;@49F48
	pop	bp	;@49F4A
	dec	bp	;@49F4B
	ret	6	;@49F4C
	push	bp	;@49F4F
	mov	bp, sp	;@49F50
	sub	sp, 1Eh	;@49F52
	push	si	;@49F55
	push	di	;@49F56
	les	bx, dword ptr [bp+0Ah]	;@49F57
	mov	ax, word ptr es:[bx]	;@49F5A
	mov	word ptr [bp-4], ax	;@49F5D
	xor	di, di	;@49F60
	les	bx, dword ptr [bp+6]	;@49F62
	mov	ax, word ptr es:[bx+2]	;@49F65
	mov	dx, word ptr es:[bx]	;@49F69
	mov	word ptr [bp-8], ax	;@49F6C
	mov	word ptr [bp-0Ah], dx	;@49F6F
	jmp	short @@9	;@49F72
@@8:	les	bx, dword ptr [bp-0Ah]	;@49F74
	les	bx, dword ptr es:[bx]	;@49F77
	cmp	byte ptr es:[bx], 40h	;@49F7A
	je	@@10	;@49F7E
	inc	di	;@49F80
	add	word ptr [bp-0Ah], 4	;@49F81
@@9:	cmp	di, word ptr [bp-4]	;@49F85
	jl	@@8	;@49F88
@@10:	cmp	di, word ptr [bp-4]	;@49F8A
	jne	@@11	;@49F8D
	jmp	@@32	;@49F8F
@@11:	xor	ax, ax	;@49F92
	xor	dx, dx	;@49F94
	mov	word ptr [bp-18h], ax	;@49F96
	mov	word ptr [bp-1Ah], dx	;@49F99
	mov	word ptr [bp-14h], ax	;@49F9C
	mov	word ptr [bp-16h], dx	;@49F9F
	mov	ax, word ptr [bp-4]	;@49FA2
	mov	word ptr [bp-2], ax	;@49FA5
	jmp	@@18	;@49FA8
@@12:	les	bx, dword ptr [bp-0Ah]	;@49FAB
	les	bx, dword ptr es:[bx]	;@49FAE
	cmp	byte ptr es:[bx], 40h	;@49FB1
	je	@@13	;@49FB5
	jmp	@@17	;@49FB7
@@13:	dec	word ptr [bp-2]	;@49FBA
	les	bx, dword ptr [bp-0Ah]	;@49FBD
	mov	ax, word ptr es:[bx]	;@49FC0
	inc	ax	;@49FC3
	push	word ptr es:[bx+2]	;@49FC4
	push	ax	;@49FC8
	xor	ax, ax	;@49FC9
	push	ax	;@49FCB
	db	9Ah, 3, 0, 0F8h, 0	; lcall 0xf8, 3	;@49FCC
	mov	word ptr [bp-6], ax	;@49FD1
	cmp	word ptr [bp-6], 0	;@49FD4
	jge	@@14	;@49FD8
	mov	al, 0	;@49FDA
	mov	byte ptr ds:[1719h], al	;@49FDC
	mov	byte ptr ds:[171Ah], al	;@49FDF
	les	bx, dword ptr [bp-0Ah]	;@49FE2
	mov	ax, word ptr es:[bx]	;@49FE5
	inc	ax	;@49FE8
	push	word ptr es:[bx+2]	;@49FE9
	push	ax	;@49FED
	mov	ax, 5Ch	;@49FEE
	push	ax	;@49FF1
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@49FF2
	add	sp, 6	;@49FF7
	db	9Ah, 99h, 2Fh, 10h, 0	; lcall 0x10, 0x2f99	;@49FFA
	mov	ax, 1	;@49FFF
	push	ax	;@4A002
	db	9Ah, 9Fh, 0, 8, 0	; lcall 8, 0x9f	;@4A003
@@14:	push	word ptr [bp-6]	;@4A008
	push	ss	;@4A00B
	lea	ax, [bp-1Eh]	;@4A00C
	push	ax	;@4A00F
	call	BCC_READ_FILE	;@4A010
	mov	dx, word ptr [bp-2]	;@4A013
	add	dx, ax	;@4A016
	mov	word ptr [bp-2], dx	;@4A018
	push	word ptr [bp-6]	;@4A01B
	db	9Ah, 6, 0, 0B0h, 0	; lcall 0xb0, 6	;@4A01E
	mov	ax, word ptr [bp-1Ah]	;@4A023
	or	ax, word ptr [bp-18h]	;@4A026
	je	@@15	;@4A029
	les	bx, dword ptr [bp-1Ah]	;@4A02B
	mov	ax, word ptr [bp-1Ch]	;@4A02E
	mov	dx, word ptr [bp-1Eh]	;@4A031
	mov	word ptr es:[bx+2], ax	;@4A034
	mov	word ptr es:[bx], dx	;@4A038
	jmp	short @@16	;@4A03B
@@15:	mov	ax, word ptr [bp-1Ch]	;@4A03D
	mov	dx, word ptr [bp-1Eh]	;@4A040
	mov	word ptr [bp-14h], ax	;@4A043
	mov	word ptr [bp-16h], dx	;@4A046
@@16:	mov	ax, word ptr [bp-1Ch]	;@4A049
	mov	dx, word ptr [bp-1Eh]	;@4A04C
	mov	word ptr [bp-18h], ax	;@4A04F
	mov	word ptr [bp-1Ah], dx	;@4A052
@@17:	inc	di	;@4A055
	add	word ptr [bp-0Ah], 4	;@4A056
@@18:	cmp	di, word ptr [bp-4]	;@4A05A
	jge	@@19	;@4A05D
	jmp	@@12	;@4A05F
@@19:	les	bx, dword ptr [bp+6]	;@4A062
	mov	ax, word ptr es:[bx+2]	;@4A065
	mov	dx, word ptr es:[bx]	;@4A069
	mov	word ptr [bp-8], ax	;@4A06C
	mov	word ptr [bp-0Ah], dx	;@4A06F
	les	bx, dword ptr [bp+0Ah]	;@4A072
	mov	ax, word ptr [bp-2]	;@4A075
	mov	word ptr es:[bx], ax	;@4A078
	shl	ax, 1	;@4A07B
	shl	ax, 1	;@4A07D
	push	ax	;@4A07F
	db	9Ah, 0Fh, 1, 28h, 0	; lcall 0x28, 0x10f	;@4A080
	mov	word ptr [bp-0Ch], dx	;@4A085
	mov	word ptr [bp-0Eh], ax	;@4A088
	les	bx, dword ptr [bp+6]	;@4A08B
	mov	word ptr es:[bx+2], dx	;@4A08E
	mov	word ptr es:[bx], ax	;@4A092
	xor	di, di	;@4A095
	jmp	@@31	;@4A097
@@20:	les	bx, dword ptr [bp-0Ah]	;@4A09A
	les	bx, dword ptr es:[bx]	;@4A09D
	cmp	byte ptr es:[bx], 40h	;@4A0A0
	je	@@21	;@4A0A4
	jmp	@@29	;@4A0A6
@@21:	les	bx, dword ptr [bp-16h]	;@4A0A9
	mov	ax, word ptr es:[bx+6]	;@4A0AC
	mov	dx, word ptr es:[bx+4]	;@4A0B0
	mov	word ptr [bp-10h], ax	;@4A0B4
	mov	word ptr [bp-12h], dx	;@4A0B7
@@22:	les	bx, dword ptr [bp-12h]	;@4A0BA
	mov	al, byte ptr es:[bx]	;@4A0BD
	cbw	;@4A0C0
	mov	si, ax	;@4A0C1
	inc	word ptr [bp-12h]	;@4A0C3
	test	byte ptr [si+5BA1h], 1	;@4A0C6
	jne	@@22	;@4A0CB
	cmp	si, 0Dh	;@4A0CD
	je	@@22	;@4A0D0
	or	si, si	;@4A0D2
	je	@@22	;@4A0D4
	cmp	si, 1Ah	;@4A0D6
	je	@@28	;@4A0D9
	cmp	si, 3Bh	;@4A0DB
	jne	@@25	;@4A0DE
	jmp	short @@24	;@4A0E0
@@23:	les	bx, dword ptr [bp-12h]	;@4A0E2
	mov	al, byte ptr es:[bx]	;@4A0E5
	cbw	;@4A0E8
	mov	si, ax	;@4A0E9
	inc	word ptr [bp-12h]	;@4A0EB
@@24:	or	si, si	;@4A0EE
	je	@@22	;@4A0F0
	cmp	si, 0Ah	;@4A0F2
	jne	@@23	;@4A0F5
	jmp	@@22	;@4A0F7
@@25:	mov	ax, word ptr [bp-10h]	;@4A0F9
	mov	dx, word ptr [bp-12h]	;@4A0FC
	dec	dx	;@4A0FF
	les	bx, dword ptr [bp-0Eh]	;@4A100
	mov	word ptr es:[bx+2], ax	;@4A103
	mov	word ptr es:[bx], dx	;@4A107
	add	word ptr [bp-0Eh], 4	;@4A10A
@@26:	les	bx, dword ptr [bp-12h]	;@4A10E
	mov	al, byte ptr es:[bx]	;@4A111
	cbw	;@4A114
	mov	si, ax	;@4A115
	inc	word ptr [bp-12h]	;@4A117
	or	si, si	;@4A11A
	je	@@27	;@4A11C
	cmp	si, 1Ah	;@4A11E
	jne	@@26	;@4A121
@@27:	cmp	si, 1Ah	;@4A123
	jne	@@22	;@4A126
	les	bx, dword ptr [bp-12h]	;@4A128
	mov	byte ptr es:[bx-1], 0	;@4A12B
@@28:	les	bx, dword ptr [bp-16h]	;@4A130
	mov	ax, word ptr es:[bx+2]	;@4A133
	mov	dx, word ptr es:[bx]	;@4A137
	mov	word ptr [bp-14h], ax	;@4A13A
	mov	word ptr [bp-16h], dx	;@4A13D
	jmp	short @@30	;@4A140
@@29:	les	bx, dword ptr [bp-0Ah]	;@4A142
	mov	ax, word ptr es:[bx+2]	;@4A145
	mov	dx, word ptr es:[bx]	;@4A149
	les	bx, dword ptr [bp-0Eh]	;@4A14C
	mov	word ptr es:[bx+2], ax	;@4A14F
	mov	word ptr es:[bx], dx	;@4A153
	add	word ptr [bp-0Eh], 4	;@4A156
@@30:	inc	di	;@4A15A
	add	word ptr [bp-0Ah], 4	;@4A15B
@@31:	cmp	di, word ptr [bp-4]	;@4A15F
	jge	@@32	;@4A162
	jmp	@@20	;@4A164
@@32:	pop	di	;@4A167
	pop	si	;@4A168
	mov	sp, bp	;@4A169
	pop	bp	;@4A16B
	retf	8	;@4A16C
O109	ends

G4A16F	segment byte public 'CODE'
	db	0E2h, 3, 0B5h, 3, 91h, 3, 80h, 3, 6Bh, 3, 5Fh, 3, 46h, 3, 2Eh	;@4A16F
	db	3, 4, 3, 0CDh, 2, 0B3h, 2, 9Dh, 2, 81h, 2, 31h, 2, 97h, 1, 86h
	db	1, 6Fh, 1, 65h, 1, 59h, 1, 49h, 1, 22h, 1, 9, 1, 2, 1, 0CAh, 0
	db	9Dh, 0, 8Eh, 0, 84h, 0, 76h, 0, 5Ch, 0, 55h, 0, 31h, 0, 22h, 0
	db	42h, 6, 1Dh, 6, 96h, 5, 8Ch, 5, 55h, 5, 46h, 5, 0D5h, 4, 0B0h
	db	4, 92h, 4, 6Dh, 4, 4Eh, 4, 45h, 4, 37h, 4, 24h, 4, 18h, 4, 0Ch
	db	4, 3, 4, 40h, 0Ah, 0F9h, 9, 0CCh, 9, 0C1h, 9, 9Fh, 9, 94h, 9, 72h
	db	9, 67h, 9, 2Eh, 9, 0F5h, 8, 0EBh, 8, 99h, 0Fh, 84h, 0Fh, 7Bh, 0Fh
	db	6Ah, 0Fh, 48h, 0Fh, 2Fh, 0Fh, 2, 0Fh, 0F0h, 0Eh, 0E0h, 0Eh, 0BCh
	db	0Eh, 7Ch, 0Eh, 5Ch, 0Eh, 52h, 0Eh, 32h, 0Eh, 1Eh, 0Eh, 0F5h, 0Dh
	db	0C8h, 0Dh, 0AFh, 0Dh, 8Eh, 0Dh, 66h, 0Dh, 39h, 0Dh, 20h, 0Dh, 0EBh
	db	0Ch, 0DEh, 0Ch, 0CFh, 0Ch, 0B6h, 0Ch, 0A4h, 0Ch, 63h, 11h, 1, 11h
	db	0E6h, 10h, 0DDh, 10h, 0D5h, 10h, 0AFh, 10h, 0, 0, 0, 0, 0, 0, 0
G4A16F	ends

O110	segment para public 'CODE'
	assume	cs:O110
L4A230:	push	bp	;@4A230
	mov	bp, sp	;@4A231
	sub	sp, 4	;@4A233
	mov	word ptr [bp-2], ds	;@4A236
	mov	word ptr [bp-4], 27D8h	;@4A239
	jmp	short @@3	;@4A23E
@@1:	les	bx, dword ptr [bp-4]	;@4A240
	mov	al, byte ptr [bp+8]	;@4A243
	cbw	;@4A246
	cmp	word ptr es:[bx+2], ax	;@4A247
	jne	@@2	;@4A24B
	mov	al, byte ptr es:[bx+4]	;@4A24D
	cmp	al, byte ptr [bp+6]	;@4A251
	jne	@@2	;@4A254
	mov	byte ptr ds:[84F6h], 0	;@4A256
	mov	bx, word ptr es:[bx]	;@4A25B
	mov	al, byte ptr [bx+1]	;@4A25E
	cbw	;@4A261
	push	ax	;@4A262
	db	9Ah, 0Fh, 0, 28h, 1	; lcall 0x128, 0xf	;@4A263
	mov	byte ptr ds:[84F4h], al	;@4A268
	les	bx, dword ptr [bp-4]	;@4A26B
	mov	bx, word ptr es:[bx]	;@4A26E
	mov	al, byte ptr [bx+2]	;@4A271
	cbw	;@4A274
	push	ax	;@4A275
	db	9Ah, 0Fh, 0, 28h, 1	; lcall 0x128, 0xf	;@4A276
	mov	byte ptr ds:[84F5h], al	;@4A27B
	mov	dx, ds	;@4A27E
	mov	ax, 84F4h	;@4A280
	jmp	short @@4	;@4A283
@@2:	add	word ptr [bp-4], 7	;@4A285
@@3:	les	bx, dword ptr [bp-4]	;@4A289
	cmp	word ptr es:[bx], 0	;@4A28C
	jne	@@1	;@4A290
	xor	dx, dx	;@4A292
	xor	ax, ax	;@4A294
@@4:	mov	sp, bp	;@4A296
	pop	bp	;@4A298
	retf	4	;@4A299
	push	bp	;@4A29C
	mov	bp, sp	;@4A29D
	sub	sp, 4	;@4A29F
	mov	word ptr [bp-2], ds	;@4A2A2
	mov	word ptr [bp-4], 27D8h	;@4A2A5
	jmp	short @@7	;@4A2AA
@@5:	les	bx, dword ptr [bp-4]	;@4A2AC
	mov	al, byte ptr [bp+6]	;@4A2AF
	cbw	;@4A2B2
	cmp	word ptr es:[bx+2], ax	;@4A2B3
	jne	@@6	;@4A2B7
	mov	al, byte ptr es:[bx+5]	;@4A2B9
	cbw	;@4A2BD
	jmp	short @@8	;@4A2BE
@@6:	add	word ptr [bp-4], 7	;@4A2C0
@@7:	les	bx, dword ptr [bp-4]	;@4A2C4
	cmp	word ptr es:[bx], 0	;@4A2C7
	jne	@@5	;@4A2CB
	xor	ax, ax	;@4A2CD
@@8:	mov	sp, bp	;@4A2CF
	pop	bp	;@4A2D1
	retf	2	;@4A2D2
	push	bp	;@4A2D5
	mov	bp, sp	;@4A2D6
	sub	sp, 6	;@4A2D8
	push	word ptr [bp+8]	;@4A2DB
	push	word ptr [bp+6]	;@4A2DE
	xor	ax, ax	;@4A2E1
	xor	dx, dx	;@4A2E3
	push	ax	;@4A2E5
	push	dx	;@4A2E6
	push	ax	;@4A2E7
	push	dx	;@4A2E8
	push	ds	;@4A2E9
	mov	ax, 8510h	;@4A2EA
	push	ax	;@4A2ED
	xor	ax, ax	;@4A2EE
	push	ax	;@4A2F0
	push	dx	;@4A2F1
	db	9Ah, 3Bh, 0, 98h, 0	; lcall 0x98, 0x3b	;@4A2F2
	mov	word ptr ds:[84FAh], 5	;@4A2F7
	xor	ax, ax	;@4A2FD
	mov	word ptr ds:[8520h], ax	;@4A2FF
	mov	word ptr ds:[8504h], ax	;@4A302
	push	ds	;@4A305
	mov	ax, 2906h	;@4A306
	push	ax	;@4A309
	nop	;@4A30A
	push	cs	;@4A30B
	call	@@45	;@4A30C
	mov	word ptr ds:[84FEh], ax	;@4A30F
	push	ds	;@4A312
	mov	ax, 290Ch	;@4A313
	push	ax	;@4A316
	nop	;@4A317
	push	cs	;@4A318
	call	@@45	;@4A319
	mov	word ptr ds:[850Eh], ax	;@4A31C
	mov	word ptr ds:[8506h], 0	;@4A31F
	push	ds	;@4A325
	mov	ax, 2911h	;@4A326
	push	ax	;@4A329
	nop	;@4A32A
	push	cs	;@4A32B
	call	@@45	;@4A32C
	mov	word ptr ds:[851Eh], ax	;@4A32F
	push	ds	;@4A332
	mov	ax, 2917h	;@4A333
	push	ax	;@4A336
	nop	;@4A337
	push	cs	;@4A338
	call	@@45	;@4A339
	mov	word ptr ds:[8522h], ax	;@4A33C
	push	ds	;@4A33F
	mov	ax, 2912h	;@4A340
	push	ax	;@4A343
	nop	;@4A344
	push	cs	;@4A345
	call	@@45	;@4A346
	mov	word ptr ds:[8528h], ax	;@4A349
	push	ds	;@4A34C
	mov	ax, 2917h	;@4A34D
	push	ax	;@4A350
	nop	;@4A351
	push	cs	;@4A352
	call	@@45	;@4A353
	mov	word ptr ds:[8500h], ax	;@4A356
	push	ds	;@4A359
	mov	ax, 291Eh	;@4A35A
	push	ax	;@4A35D
	nop	;@4A35E
	push	cs	;@4A35F
	call	@@45	;@4A360
	mov	word ptr ds:[84F8h], ax	;@4A363
	push	ds	;@4A366
	mov	ax, 291Fh	;@4A367
	push	ax	;@4A36A
	nop	;@4A36B
	push	cs	;@4A36C
	call	@@45	;@4A36D
	mov	word ptr ds:[850Ah], ax	;@4A370
	mov	word ptr ds:[8508h], 1	;@4A373
	mov	al, byte ptr ds:[170Fh]	;@4A379
	cbw	;@4A37C
	mov	bx, ax	;@4A37D
	cmp	bx, 5	;@4A37F
	jbe	@@9	;@4A382
	jmp	@@10	;@4A384
@@9:	shl	bx, 1	;@4A387
	jmp	word ptr cs:[bx+64Eh]	;@4A389
	push	ds	;@4A38E
	mov	ax, 7A62h	;@4A38F
	push	ax	;@4A392
	push	ds	;@4A393
	mov	ax, 8510h	;@4A394
	push	ax	;@4A397
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4A398
	add	ax, 6	;@4A39D
	push	ax	;@4A3A0
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4A3A1
	mov	word ptr ds:[851Eh], ax	;@4A3A6
	push	word ptr ds:[7A62h]	;@4A3A9
	push	word ptr ds:[851Eh]	;@4A3AD
	push	ds	;@4A3B1
	mov	ax, 8510h	;@4A3B2
	push	ax	;@4A3B5
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@4A3B6
	push	word ptr ds:[7A62h]	;@4A3BB
	push	word ptr ds:[851Eh]	;@4A3BF
	push	ds	;@4A3C3
	mov	ax, 2911h	;@4A3C4
	push	ax	;@4A3C7
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@4A3C8
	mov	word ptr ds:[8508h], 0	;@4A3CD
	mov	word ptr ds:[8500h], 0	;@4A3D3
	push	ds	;@4A3D9
	mov	ax, 287Ah	;@4A3DA
	push	ax	;@4A3DD
	nop	;@4A3DE
	push	cs	;@4A3DF
	call	@@45	;@4A3E0
	mov	word ptr ds:[850Ah], ax	;@4A3E3
	mov	word ptr ds:[8522h], 0	;@4A3E6
	push	ds	;@4A3EC
	mov	ax, 2923h	;@4A3ED
	push	ax	;@4A3F0
	nop	;@4A3F1
	push	cs	;@4A3F2
	call	@@45	;@4A3F3
	mov	word ptr ds:[8528h], ax	;@4A3F6
	push	ds	;@4A3F9
	mov	ax, 7A62h	;@4A3FA
	push	ax	;@4A3FD
	push	ds	;@4A3FE
	mov	ax, 8510h	;@4A3FF
	push	ax	;@4A402
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4A403
	add	ax, 6	;@4A408
	push	ax	;@4A40B
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4A40C
	mov	word ptr ds:[84FEh], ax	;@4A411
	push	word ptr ds:[7A62h]	;@4A414
	push	word ptr ds:[84FEh]	;@4A418
	push	ds	;@4A41C
	mov	ax, 8510h	;@4A41D
	push	ax	;@4A420
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@4A421
	push	word ptr ds:[7A62h]	;@4A426
	push	word ptr ds:[84FEh]	;@4A42A
	push	ds	;@4A42E
	mov	ax, 292Ch	;@4A42F
	push	ax	;@4A432
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@4A433
	jmp	short @@10	;@4A438
	cmp	byte ptr ds:[1729h], 0	;@4A43A
	je	@@10	;@4A43F
	mov	ax, word ptr ds:[68DAh]	;@4A441
	mov	word ptr [bp-6], ax	;@4A444
	mov	word ptr ds:[68DAh], 0	;@4A447
	mov	ax, 123h	;@4A44D
	push	ax	;@4A450
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@4A451
	pop	cx	;@4A456
	mov	ax, word ptr [bp-6]	;@4A457
	mov	word ptr ds:[68DAh], ax	;@4A45A
@@10:	cmp	byte ptr ds:[1796h], 0	;@4A45D
	je	@@12	;@4A462
	cmp	byte ptr ds:[170Fh], 0	;@4A464
	je	@@11	;@4A469
	cmp	byte ptr ds:[170Fh], 5	;@4A46B
	jne	@@12	;@4A470
@@11:	mov	ax, 139h	;@4A472
	push	ax	;@4A475
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@4A476
	pop	cx	;@4A47B
@@12:	mov	al, byte ptr ds:[170Fh]	;@4A47C
	cbw	;@4A47F
	mov	dx, 6	;@4A480
	imul	dx	;@4A483
	mov	bx, ax	;@4A485
	push	word ptr [bx+27B6h]	;@4A487
	push	word ptr [bx+27B4h]	;@4A48B
	push	ds	;@4A48F
	mov	ax, 2932h	;@4A490
	push	ax	;@4A493
	mov	al, 0FFh	;@4A494
	push	ax	;@4A496
	xor	ax, ax	;@4A497
	push	ax	;@4A499
	db	9Ah, 2Ah, 0, 60h, 3	; lcall 0x360, 0x2a	;@4A49A
	mov	al, byte ptr ds:[170Fh]	;@4A49F
	cbw	;@4A4A2
	mov	dx, 6	;@4A4A3
	imul	dx	;@4A4A6
	mov	bx, ax	;@4A4A8
	mov	al, byte ptr [bx+27B8h]	;@4A4AA
	mov	byte ptr ds:[79EEh], al	;@4A4AE
	mov	al, byte ptr ds:[170Fh]	;@4A4B1
	cbw	;@4A4B4
	mov	dx, 6	;@4A4B5
	imul	dx	;@4A4B8
	mov	bx, ax	;@4A4BA
	mov	al, byte ptr [bx+27B9h]	;@4A4BC
	mov	byte ptr ds:[79EDh], al	;@4A4C0
	cmp	byte ptr ds:[172Ah], 0	;@4A4C3
	je	@@16	;@4A4C8
	cmp	byte ptr ds:[172Bh], 0	;@4A4CA
	je	@@13	;@4A4CF
	push	ds	;@4A4D1
	mov	ax, 2935h	;@4A4D2
	jmp	short @@14	;@4A4D5
@@13:	push	ds	;@4A4D7
	mov	ax, 2946h	;@4A4D8
@@14:	push	ax	;@4A4DB
	push	ds	;@4A4DC
	mov	ax, 2933h	;@4A4DD
	push	ax	;@4A4E0
	mov	al, 0FFh	;@4A4E1
	push	ax	;@4A4E3
	xor	ax, ax	;@4A4E4
	push	ax	;@4A4E6
	db	9Ah, 2Ah, 0, 60h, 3	; lcall 0x360, 0x2a	;@4A4E7
	cmp	byte ptr ds:[172Ch], 0	;@4A4EC
	je	@@15	;@4A4F1
	push	ds	;@4A4F3
	mov	ax, 2958h	;@4A4F4
	push	ax	;@4A4F7
	push	ds	;@4A4F8
	mov	ax, 2933h	;@4A4F9
	push	ax	;@4A4FC
	mov	al, 0FFh	;@4A4FD
	push	ax	;@4A4FF
	xor	ax, ax	;@4A500
	push	ax	;@4A502
	db	9Ah, 2Ah, 0, 60h, 3	; lcall 0x360, 0x2a	;@4A503
@@15:	push	ds	;@4A508
	mov	ax, 2960h	;@4A509
	jmp	short @@17	;@4A50C
@@16:	push	ds	;@4A50E
	mov	ax, 2968h	;@4A50F
@@17:	push	ax	;@4A512
	push	ds	;@4A513
	mov	ax, 2932h	;@4A514
	push	ax	;@4A517
	mov	al, 0FFh	;@4A518
	push	ax	;@4A51A
	xor	ax, ax	;@4A51B
	push	ax	;@4A51D
	db	9Ah, 2Ah, 0, 60h, 3	; lcall 0x360, 0x2a	;@4A51E
	cmp	byte ptr ds:[1796h], 0	;@4A523
	je	@@19	;@4A528
	push	ds	;@4A52A
	mov	ax, 2972h	;@4A52B
	push	ax	;@4A52E
	push	ds	;@4A52F
	mov	ax, 2933h	;@4A530
	push	ax	;@4A533
	mov	al, 0FFh	;@4A534
	push	ax	;@4A536
	xor	ax, ax	;@4A537
	push	ax	;@4A539
	db	9Ah, 2Ah, 0, 60h, 3	; lcall 0x360, 0x2a	;@4A53A
	cmp	byte ptr ds:[1796h], 2	;@4A53F
	je	@@18	;@4A544
	cmp	byte ptr ds:[1796h], 5	;@4A546
	jne	@@19	;@4A54B
@@18:	push	ds	;@4A54D
	mov	ax, 2958h	;@4A54E
	push	ax	;@4A551
	push	ds	;@4A552
	mov	ax, 2932h	;@4A553
	push	ax	;@4A556
	mov	al, 0FFh	;@4A557
	push	ax	;@4A559
	xor	ax, ax	;@4A55A
	push	ax	;@4A55C
	db	9Ah, 2Ah, 0, 60h, 3	; lcall 0x360, 0x2a	;@4A55D
@@19:	push	ds	;@4A562
	mov	ax, 297Bh	;@4A563
	push	ax	;@4A566
	push	ds	;@4A567
	mov	ax, 2986h	;@4A568
	push	ax	;@4A56B
	mov	al, 0FFh	;@4A56C
	push	ax	;@4A56E
	xor	ax, ax	;@4A56F
	push	ax	;@4A571
	db	9Ah, 2Ah, 0, 60h, 3	; lcall 0x360, 0x2a	;@4A572
	push	ds	;@4A577
	mov	ax, 298Eh	;@4A578
	push	ax	;@4A57B
	push	ds	;@4A57C
	mov	ax, 299Bh	;@4A57D
	push	ax	;@4A580
	mov	al, 0FFh	;@4A581
	push	ax	;@4A583
	xor	ax, ax	;@4A584
	push	ax	;@4A586
	db	9Ah, 2Ah, 0, 60h, 3	; lcall 0x360, 0x2a	;@4A587
	cmp	byte ptr ds:[1782h], 0	;@4A58C
	je	@@20	;@4A591
	push	ds	;@4A593
	mov	ax, 29A3h	;@4A594
	push	ax	;@4A597
	push	ds	;@4A598
	mov	ax, 299Bh	;@4A599
	push	ax	;@4A59C
	mov	al, 0FFh	;@4A59D
	push	ax	;@4A59F
	xor	ax, ax	;@4A5A0
	push	ax	;@4A5A2
	db	9Ah, 2Ah, 0, 60h, 3	; lcall 0x360, 0x2a	;@4A5A3
	push	ds	;@4A5A8
	mov	ax, 29B2h	;@4A5A9
	push	ax	;@4A5AC
	push	ds	;@4A5AD
	mov	ax, 299Bh	;@4A5AE
	push	ax	;@4A5B1
	mov	al, 0FFh	;@4A5B2
	push	ax	;@4A5B4
	xor	ax, ax	;@4A5B5
	push	ax	;@4A5B7
	db	9Ah, 2Ah, 0, 60h, 3	; lcall 0x360, 0x2a	;@4A5B8
@@20:	cmp	byte ptr ds:[1729h], 0	;@4A5BD
	je	@@21	;@4A5C2
	push	ds	;@4A5C4
	mov	ax, 29C1h	;@4A5C5
	push	ax	;@4A5C8
	push	ds	;@4A5C9
	mov	ax, 2932h	;@4A5CA
	push	ax	;@4A5CD
	mov	al, 0FFh	;@4A5CE
	push	ax	;@4A5D0
	xor	ax, ax	;@4A5D1
	push	ax	;@4A5D3
	db	9Ah, 2Ah, 0, 60h, 3	; lcall 0x360, 0x2a	;@4A5D4
@@21:	cmp	byte ptr ds:[1725h], 1	;@4A5D9
	jne	@@22	;@4A5DE
	mov	word ptr [bp-2], ds	;@4A5E0
	mov	word ptr [bp-4], 29CDh	;@4A5E3
	jmp	short @@24	;@4A5E8
@@22:	cmp	byte ptr ds:[1725h], 2	;@4A5EA
	jne	@@23	;@4A5EF
	mov	word ptr [bp-2], ds	;@4A5F1
	mov	word ptr [bp-4], 29D8h	;@4A5F4
	jmp	short @@24	;@4A5F9
@@23:	mov	word ptr [bp-2], ds	;@4A5FB
	mov	word ptr [bp-4], 29E5h	;@4A5FE
@@24:	push	word ptr [bp-2]	;@4A603
	push	word ptr [bp-4]	;@4A606
	push	ds	;@4A609
	mov	ax, 2932h	;@4A60A
	push	ax	;@4A60D
	mov	al, 0FFh	;@4A60E
	push	ax	;@4A610
	xor	ax, ax	;@4A611
	push	ax	;@4A613
	db	9Ah, 2Ah, 0, 60h, 3	; lcall 0x360, 0x2a	;@4A614
	les	bx, dword ptr ds:[173Ah]	;@4A619
	cmp	byte ptr es:[bx], 2Ah	;@4A61D
	je	@@25	;@4A621
	push	word ptr ds:[173Ch]	;@4A623
	push	word ptr ds:[173Ah]	;@4A627
	nop	;@4A62B
	push	cs	;@4A62C
	call	@@45	;@4A62D
	mov	word ptr ds:[84FEh], ax	;@4A630
@@25:	les	bx, dword ptr ds:[173Eh]	;@4A633
	cmp	byte ptr es:[bx], 2Ah	;@4A637
	je	@@27	;@4A63B
	cmp	byte ptr es:[bx], 0	;@4A63D
	jne	@@26	;@4A641
	mov	word ptr ds:[8506h], 0	;@4A643
	jmp	short @@27	;@4A649
@@26:	push	word ptr ds:[1740h]	;@4A64B
	push	word ptr ds:[173Eh]	;@4A64F
	nop	;@4A653
	push	cs	;@4A654
	call	@@45	;@4A655
	mov	word ptr ds:[8506h], ax	;@4A658
@@27:	les	bx, dword ptr ds:[1742h]	;@4A65B
	cmp	byte ptr es:[bx], 2Ah	;@4A65F
	je	@@28	;@4A663
	push	word ptr ds:[1744h]	;@4A665
	push	word ptr ds:[1742h]	;@4A669
	nop	;@4A66D
	push	cs	;@4A66E
	call	@@45	;@4A66F
	mov	word ptr ds:[850Eh], ax	;@4A672
@@28:	les	bx, dword ptr ds:[1752h]	;@4A675
	cmp	byte ptr es:[bx], 2Ah	;@4A679
	je	@@29	;@4A67D
	push	word ptr ds:[1754h]	;@4A67F
	push	word ptr ds:[1752h]	;@4A683
	nop	;@4A687
	push	cs	;@4A688
	call	@@45	;@4A689
	mov	word ptr ds:[84F8h], ax	;@4A68C
@@29:	les	bx, dword ptr ds:[1756h]	;@4A68F
	cmp	byte ptr es:[bx], 2Ah	;@4A693
	je	@@31	;@4A697
	cmp	byte ptr es:[bx], 0	;@4A699
	jne	@@30	;@4A69D
	mov	word ptr ds:[8500h], 0	;@4A69F
	jmp	short @@31	;@4A6A5
@@30:	push	word ptr ds:[1758h]	;@4A6A7
	push	word ptr ds:[1756h]	;@4A6AB
	nop	;@4A6AF
	push	cs	;@4A6B0
	call	@@45	;@4A6B1
	mov	word ptr ds:[8500h], ax	;@4A6B4
@@31:	les	bx, dword ptr ds:[175Ah]	;@4A6B7
	cmp	byte ptr es:[bx], 2Ah	;@4A6BB
	je	@@32	;@4A6BF
	push	word ptr ds:[175Ch]	;@4A6C1
	push	word ptr ds:[175Ah]	;@4A6C5
	nop	;@4A6C9
	push	cs	;@4A6CA
	call	@@45	;@4A6CB
	mov	word ptr ds:[850Ah], ax	;@4A6CE
@@32:	les	bx, dword ptr ds:[1746h]	;@4A6D1
	cmp	byte ptr es:[bx], 2Ah	;@4A6D5
	je	@@33	;@4A6D9
	push	word ptr ds:[1748h]	;@4A6DB
	push	word ptr ds:[1746h]	;@4A6DF
	nop	;@4A6E3
	push	cs	;@4A6E4
	call	@@45	;@4A6E5
	mov	word ptr ds:[851Eh], ax	;@4A6E8
@@33:	les	bx, dword ptr ds:[174Ah]	;@4A6EB
	cmp	byte ptr es:[bx], 2Ah	;@4A6EF
	je	@@35	;@4A6F3
	cmp	byte ptr es:[bx], 0	;@4A6F5
	jne	@@34	;@4A6F9
	mov	word ptr ds:[8522h], 0	;@4A6FB
	jmp	short @@35	;@4A701
@@34:	push	word ptr ds:[174Ch]	;@4A703
	push	word ptr ds:[174Ah]	;@4A707
	nop	;@4A70B
	push	cs	;@4A70C
	call	@@45	;@4A70D
	mov	word ptr ds:[8522h], ax	;@4A710
@@35:	les	bx, dword ptr ds:[174Eh]	;@4A713
	cmp	byte ptr es:[bx], 2Ah	;@4A717
	je	@@36	;@4A71B
	push	word ptr ds:[1750h]	;@4A71D
	push	word ptr ds:[174Eh]	;@4A721
	nop	;@4A725
	push	cs	;@4A726
	call	@@45	;@4A727
	mov	word ptr ds:[8528h], ax	;@4A72A
@@36:	mov	es, word ptr ds:[7A62h]	;@4A72D
	mov	bx, word ptr ds:[850Ah]	;@4A731
	cmp	byte ptr es:[bx], 0	;@4A735
	je	@@40	;@4A739
	mov	word ptr ds:[8508h], 1	;@4A73B
	cmp	word ptr ds:[8522h], 0	;@4A741
	je	@@37	;@4A746
	cmp	word ptr ds:[8500h], 0	;@4A748
	je	@@37	;@4A74D
	push	word ptr ds:[7A62h]	;@4A74F
	push	word ptr ds:[8522h]	;@4A753
	push	word ptr ds:[7A62h]	;@4A757
	push	word ptr ds:[8500h]	;@4A75B
	db	9Ah, 0Ah, 0, 18h, 1	; lcall 0x118, 0xa	;@4A75F
	or	ax, ax	;@4A764
	je	@@38	;@4A766
@@37:	mov	ax, 1	;@4A768
	jmp	short @@39	;@4A76B
@@38:	xor	ax, ax	;@4A76D
@@39:	mov	word ptr ds:[8502h], ax	;@4A76F
	jmp	short @@41	;@4A772
@@40:	mov	word ptr ds:[8502h], 0	;@4A774
@@41:	mov	ax, word ptr ds:[176Eh]	;@4A77A
	or	ax, word ptr ds:[1770h]	;@4A77D
	je	@@43	;@4A781
	cmp	byte ptr ds:[1734h], 0	;@4A783
	je	@@42	;@4A788
	cmp	byte ptr ds:[1735h], 0	;@4A78A
	jne	@@43	;@4A78F
@@42:	push	word ptr ds:[1770h]	;@4A791
	push	word ptr ds:[176Eh]	;@4A795
	nop	;@4A799
	push	cs	;@4A79A
	call	@@45	;@4A79B
	mov	word ptr ds:[8862h], ax	;@4A79E
	jmp	short @@44	;@4A7A1
@@43:	push	ds	;@4A7A3
	mov	ax, 7A62h	;@4A7A4
	push	ax	;@4A7A7
	push	word ptr ds:[176Ch]	;@4A7A8
	push	word ptr ds:[176Ah]	;@4A7AC
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4A7B0
	push	ax	;@4A7B5
	push	ds	;@4A7B6
	mov	ax, 8510h	;@4A7B7
	push	ax	;@4A7BA
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4A7BB
	pop	dx	;@4A7C0
	add	dx, ax	;@4A7C1
	add	dx, 6	;@4A7C3
	push	dx	;@4A7C6
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4A7C7
	mov	word ptr ds:[8862h], ax	;@4A7CC
	push	word ptr ds:[7A62h]	;@4A7CF
	push	word ptr ds:[8862h]	;@4A7D3
	push	word ptr ds:[176Ch]	;@4A7D7
	push	word ptr ds:[176Ah]	;@4A7DB
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@4A7DF
	push	word ptr ds:[7A62h]	;@4A7E4
	push	word ptr ds:[8862h]	;@4A7E8
	db	9Ah, 5, 0, 80h, 0	; lcall 0x80, 5	;@4A7EC
	push	word ptr ds:[7A62h]	;@4A7F1
	push	word ptr ds:[8862h]	;@4A7F5
	push	ds	;@4A7F9
	mov	ax, 8510h	;@4A7FA
	push	ax	;@4A7FD
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@4A7FE
@@44:	push	word ptr ds:[7A62h]	;@4A803
	push	word ptr ds:[84FEh]	;@4A807
	db	9Ah, 0Fh, 5, 8, 0	; lcall 8, 0x50f	;@4A80B
	push	word ptr ds:[7A62h]	;@4A810
	push	word ptr ds:[850Eh]	;@4A814
	db	9Ah, 0Fh, 5, 8, 0	; lcall 8, 0x50f	;@4A818
	push	word ptr ds:[7A62h]	;@4A81D
	push	word ptr ds:[8506h]	;@4A821
	db	9Ah, 0Fh, 5, 8, 0	; lcall 8, 0x50f	;@4A825
	push	word ptr ds:[7A62h]	;@4A82A
	push	word ptr ds:[851Eh]	;@4A82E
	db	9Ah, 0Fh, 5, 8, 0	; lcall 8, 0x50f	;@4A832
	push	word ptr ds:[7A62h]	;@4A837
	push	word ptr ds:[8528h]	;@4A83B
	db	9Ah, 0Fh, 5, 8, 0	; lcall 8, 0x50f	;@4A83F
	push	word ptr ds:[7A62h]	;@4A844
	push	word ptr ds:[8522h]	;@4A848
	db	9Ah, 0Fh, 5, 8, 0	; lcall 8, 0x50f	;@4A84C
	push	word ptr ds:[7A62h]	;@4A851
	push	word ptr ds:[84F8h]	;@4A855
	db	9Ah, 0Fh, 5, 8, 0	; lcall 8, 0x50f	;@4A859
	push	word ptr ds:[7A62h]	;@4A85E
	push	word ptr ds:[850Ah]	;@4A862
	db	9Ah, 0Fh, 5, 8, 0	; lcall 8, 0x50f	;@4A866
	push	word ptr ds:[7A62h]	;@4A86B
	push	word ptr ds:[8500h]	;@4A86F
	db	9Ah, 0Fh, 5, 8, 0	; lcall 8, 0x50f	;@4A873
	mov	sp, bp	;@4A878
	pop	bp	;@4A87A
	retf	4	;@4A87B
	db	0Ah, 2, 0Ah, 2, 0C9h, 1, 0Ah, 2, 0C9h, 1, 5Eh, 1	;@4A87E
@@45:	push	bp	;@4A88A
	mov	bp, sp	;@4A88B
	push	si	;@4A88D
	push	ds	;@4A88E
	mov	ax, 7A62h	;@4A88F
	push	ax	;@4A892
	push	word ptr [bp+8]	;@4A893
	push	word ptr [bp+6]	;@4A896
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4A899
	inc	ax	;@4A89E
	push	ax	;@4A89F
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4A8A0
	mov	si, ax	;@4A8A5
	push	word ptr ds:[7A62h]	;@4A8A7
	push	si	;@4A8AB
	push	word ptr [bp+8]	;@4A8AC
	push	word ptr [bp+6]	;@4A8AF
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@4A8B2
	mov	ax, si	;@4A8B7
	pop	si	;@4A8B9
	pop	bp	;@4A8BA
	retf	4	;@4A8BB
	push	bp	;@4A8BE
	mov	bp, sp	;@4A8BF
	sub	sp, 0Ah	;@4A8C1
	push	si	;@4A8C4
	push	di	;@4A8C5
	push	ds	;@4A8C6
	mov	ax, 2923h	;@4A8C7
	push	ax	;@4A8CA
	push	cs	;@4A8CB
	call	@@45	;@4A8CC
	mov	di, ax	;@4A8CF
	les	bx, dword ptr ds:[1766h]	;@4A8D1
	cmp	byte ptr es:[bx], 2Ah	;@4A8D5
	je	@@46	;@4A8D9
	push	word ptr ds:[1768h]	;@4A8DB
	push	word ptr ds:[1766h]	;@4A8DF
	push	cs	;@4A8E3
	call	@@45	;@4A8E4
	mov	di, ax	;@4A8E7
	push	word ptr ds:[7A62h]	;@4A8E9
	push	di	;@4A8ED
	db	9Ah, 0Fh, 5, 8, 0	; lcall 8, 0x50f	;@4A8EE
@@46:	les	bx, dword ptr ds:[175Eh]	;@4A8F3
	cmp	byte ptr es:[bx], 2Ah	;@4A8F7
	jne	@@47	;@4A8FB
	push	word ptr ds:[84FAh]	;@4A8FD
	push	ss	;@4A901
	lea	ax, [bp-0Ah]	;@4A902
	push	ax	;@4A905
	db	9Ah, 0CEh, 0, 48h, 1	; lcall 0x148, 0xce	;@4A906
	inc	word ptr ds:[84FAh]	;@4A90B
	push	ds	;@4A90F
	mov	ax, 7A62h	;@4A910
	push	ax	;@4A913
	push	ds	;@4A914
	mov	ax, 8510h	;@4A915
	push	ax	;@4A918
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4A919
	push	ax	;@4A91E
	push	ss	;@4A91F
	lea	ax, [bp-0Ah]	;@4A920
	push	ax	;@4A923
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4A924
	pop	dx	;@4A929
	add	dx, ax	;@4A92A
	add	dx, 5	;@4A92C
	push	dx	;@4A92F
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4A930
	mov	si, ax	;@4A935
	push	word ptr ds:[7A62h]	;@4A937
	push	si	;@4A93B
	push	ds	;@4A93C
	mov	ax, 8510h	;@4A93D
	push	ax	;@4A940
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@4A941
	push	word ptr ds:[7A62h]	;@4A946
	push	si	;@4A94A
	push	ss	;@4A94B
	lea	ax, [bp-0Ah]	;@4A94C
	push	ax	;@4A94F
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@4A950
	push	word ptr ds:[7A62h]	;@4A955
	push	si	;@4A959
	push	ds	;@4A95A
	mov	ax, 29EFh	;@4A95B
	push	ax	;@4A95E
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@4A95F
	jmp	short @@48	;@4A964
@@47:	push	word ptr ds:[1760h]	;@4A966
	push	word ptr ds:[175Eh]	;@4A96A
	push	cs	;@4A96E
	call	@@45	;@4A96F
	mov	si, ax	;@4A972
@@48:	push	word ptr ds:[7A62h]	;@4A974
	push	si	;@4A978
	db	9Ah, 0Fh, 5, 8, 0	; lcall 8, 0x50f	;@4A979
	les	bx, dword ptr ds:[1762h]	;@4A97E
	cmp	byte ptr es:[bx], 2Ah	;@4A982
	jne	@@49	;@4A986
	mov	word ptr [bp-2], 0	;@4A988
	jmp	short @@50	;@4A98D
@@49:	push	word ptr ds:[1764h]	;@4A98F
	push	word ptr ds:[1762h]	;@4A993
	push	cs	;@4A997
	call	@@45	;@4A998
	mov	word ptr [bp-2], ax	;@4A99B
	push	word ptr ds:[7A62h]	;@4A99E
	push	word ptr [bp-2]	;@4A9A2
	db	9Ah, 0Fh, 5, 8, 0	; lcall 8, 0x50f	;@4A9A5
@@50:	mov	ax, 10h	;@4A9AA
	push	ax	;@4A9AD
	push	si	;@4A9AE
	push	word ptr [bp-2]	;@4A9AF
	push	di	;@4A9B2
	db	9Ah, 66h, 0, 88h, 4	; lcall 0x488, 0x66	;@4A9B3
	pop	di	;@4A9B8
	pop	si	;@4A9B9
	mov	sp, bp	;@4A9BA
	pop	bp	;@4A9BC
	retf	;@4A9BD
	push	bp	;@4A9BE
	mov	bp, sp	;@4A9BF
	push	si	;@4A9C1
	mov	si, word ptr [bp+6]	;@4A9C2
	mov	es, word ptr ds:[83A2h]	;@4A9C5
	cmp	word ptr es:[si+2], 10h	;@4A9C9
	jne	@@51	;@4A9CE
	mov	ax, 7	;@4A9D0
	jmp	short @@52	;@4A9D3
@@51:	mov	ax, 5	;@4A9D5
@@52:	push	ax	;@4A9D8
	call	dword ptr ds:[8324h]	;@4A9D9
	pop	si	;@4A9DD
	pop	bp	;@4A9DE
	retf	2	;@4A9DF
@@53:	push	bp	;@4A9E2
	mov	bp, sp	;@4A9E3
	dec	sp	;@4A9E5
	dec	sp	;@4A9E6
	push	si	;@4A9E7
	mov	si, word ptr [bp+0Ch]	;@4A9E8
	mov	ax, 2	;@4A9EB
	push	ax	;@4A9EE
	push	word ptr [bp+8]	;@4A9EF
	xor	ax, ax	;@4A9F2
	push	ax	;@4A9F4
	push	word ptr [bp+6]	;@4A9F5
	db	9Ah, 66h, 0, 88h, 4	; lcall 0x488, 0x66	;@4A9F8
	push	ax	;@4A9FD
	call	dword ptr ds:[89F4h]	;@4A9FE
	mov	word ptr [bp-2], ax	;@4AA02
	push	si	;@4AA05
	call	dword ptr ds:[8384h]	;@4AA06
	push	ax	;@4AA0A
	call	dword ptr ds:[82F0h]	;@4AA0B
	test	ax, 1	;@4AA0F
	je	@@54	;@4AA12
	mov	al, 1	;@4AA14
	jmp	short @@55	;@4AA16
@@54:	mov	al, 0	;@4AA18
@@55:	push	ax	;@4AA1A
	call	dword ptr ds:[89FCh]	;@4AA1B
	mov	al, byte ptr [bp+0Ah]	;@4AA1F
	push	ax	;@4AA22
	call	dword ptr ds:[89FCh]	;@4AA23
	cmp	byte ptr ds:[170Fh], 0	;@4AA27
	jne	@@56	;@4AA2C
	push	si	;@4AA2E
	xor	ax, ax	;@4AA2F
	push	ax	;@4AA31
	call	dword ptr ds:[8A00h]	;@4AA32
	mov	al, 0	;@4AA36
	push	ax	;@4AA38
	call	dword ptr ds:[89FCh]	;@4AA39
	mov	al, 0	;@4AA3D
	push	ax	;@4AA3F
	call	dword ptr ds:[89FCh]	;@4AA40
	jmp	short @@57	;@4AA44
@@56:	push	si	;@4AA46
	xor	ax, ax	;@4AA47
	push	ax	;@4AA49
	call	dword ptr ds:[8A04h]	;@4AA4A
@@57:	push	word ptr [bp-2]	;@4AA4E
	call	dword ptr ds:[89F4h]	;@4AA51
	pop	si	;@4AA55
	mov	sp, bp	;@4AA56
	pop	bp	;@4AA58
	retf	8	;@4AA59
	push	bp	;@4AA5C
	mov	bp, sp	;@4AA5D
	cmp	word ptr ds:[8504h], 0	;@4AA5F
	jne	@@58	;@4AA64
	push	ds	;@4AA66
	mov	ax, 29F4h	;@4AA67
	push	ax	;@4AA6A
	push	cs	;@4AA6B
	call	@@45	;@4AA6C
	mov	word ptr ds:[8504h], ax	;@4AA6F
	push	ds	;@4AA72
	mov	ax, 29FBh	;@4AA73
	push	ax	;@4AA76
	push	cs	;@4AA77
	call	@@45	;@4AA78
	mov	word ptr ds:[850Ch], ax	;@4AA7B
@@58:	push	word ptr [bp+8]	;@4AA7E
	push	word ptr [bp+6]	;@4AA81
	push	word ptr ds:[8504h]	;@4AA84
	push	word ptr ds:[850Ch]	;@4AA88
	push	cs	;@4AA8C
	call	@@53	;@4AA8D
	pop	bp	;@4AA90
	retf	4	;@4AA91
	push	bp	;@4AA94
	mov	bp, sp	;@4AA95
	cmp	word ptr ds:[8520h], 0	;@4AA97
	jne	@@59	;@4AA9C
	push	ds	;@4AA9E
	mov	ax, 2A04h	;@4AA9F
	push	ax	;@4AAA2
	push	cs	;@4AAA3
	call	@@45	;@4AAA4
	mov	word ptr ds:[8520h], ax	;@4AAA7
	push	ds	;@4AAAA
	mov	ax, 2A0Bh	;@4AAAB
	push	ax	;@4AAAE
	push	cs	;@4AAAF
	call	@@45	;@4AAB0
	mov	word ptr ds:[8526h], ax	;@4AAB3
@@59:	push	word ptr [bp+8]	;@4AAB6
	push	word ptr [bp+6]	;@4AAB9
	push	word ptr ds:[8520h]	;@4AABC
	push	word ptr ds:[8526h]	;@4AAC0
	push	cs	;@4AAC4
	call	@@53	;@4AAC5
	pop	bp	;@4AAC8
	retf	4	;@4AAC9
O110	ends

G4AACC	segment byte public 'CODE'
	db	0E7h, 3, 0A7h, 3, 8Bh, 3, 76h, 3, 5Ah, 3, 45h, 3, 30h, 3, 0Dh	;@4AACC
	db	3, 0F1h, 2, 0D6h, 2, 0BAh, 2, 6Dh, 2, 49h, 2, 24h, 2, 6, 2, 0F4h
	db	1, 0DFh, 1, 0D6h, 1, 9Bh, 1, 89h, 1, 74h, 1, 6Bh, 1, 0C5h, 0, 49h
	db	0, 36h, 0, 0CBh, 7, 86h, 7, 78h, 7, 4Ch, 7, 32h, 7, 23h, 7, 14h
	db	7, 3, 7, 0F7h, 6, 0ECh, 6, 0D9h, 6, 0C1h, 6, 85h, 6, 73h, 6, 6Ch
	db	6, 46h, 6, 39h, 6, 2Ch, 6, 1Fh, 6, 12h, 6, 5, 6, 0F8h, 5, 0EBh
	db	5, 0DEh, 5, 0D1h, 5, 0BFh, 5, 0B2h, 5, 9Ah, 5, 8Eh, 5, 83h, 5
	db	32h, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G4AACC	ends

O111	segment para public 'CODE'
	assume	cs:O111
READ_CONFIG_AND_ARGS:	push	bp	;@4AB70
	mov	bp, sp	;@4AB71
	sub	sp, 12Eh	;@4AB73
	push	si	;@4AB77
	push	di	;@4AB78
	mov	si, word ptr [bp+0Ah]	;@4AB79
	db	9Ah, 3Eh, 0, 38h, 3	; lcall 0x338, 0x3e	;@4AB7C
	mov	word ptr [bp-10h], 0	;@4AB81
	mov	word ptr [bp-12h], 0	;@4AB86
	mov	ax, 30h	;@4AB8B
	push	ax	;@4AB8E
	xor	ax, ax	;@4AB8F
	push	ax	;@4AB91
	push	ax	;@4AB92
	db	9Ah, 1, 0, 88h, 0	; lcall 0x88, 1	;@4AB93
	and	ax, 0FFh	;@4AB98
	mov	word ptr [bp-0Ah], ax	;@4AB9B
	cmp	word ptr [bp-0Ah], 3	;@4AB9E
	jl	@@3	;@4ABA2
	mov	ax, word ptr ds:[14h]	;@4ABA4
	cwd	;@4ABA7
	mov	word ptr [bp-10h], ax	;@4ABA8
	mov	word ptr [bp-12h], 0	;@4ABAB
	jmp	short @@2	;@4ABB0
@@1:	inc	word ptr [bp-12h]	;@4ABB2
	les	bx, dword ptr [bp-12h]	;@4ABB5
	cmp	byte ptr es:[bx], 0	;@4ABB8
	jne	@@1	;@4ABBC
	inc	word ptr [bp-12h]	;@4ABBE
@@2:	les	bx, dword ptr [bp-12h]	;@4ABC1
	cmp	byte ptr es:[bx], 0	;@4ABC4
	jne	@@1	;@4ABC8
	add	word ptr [bp-12h], 3	;@4ABCA
	push	word ptr [bp-10h]	;@4ABCE
	push	word ptr [bp-12h]	;@4ABD1
	push	ss	;@4ABD4
	lea	ax, [bp-8]	;@4ABD5
	push	ax	;@4ABD8
	push	ss	;@4ABD9
	lea	ax, [bp-0DCh]	;@4ABDA
	push	ax	;@4ABDE
	xor	ax, ax	;@4ABDF
	xor	dx, dx	;@4ABE1
	push	ax	;@4ABE3
	push	dx	;@4ABE4
	push	ax	;@4ABE5
	push	dx	;@4ABE6
	db	9Ah, 3Bh, 0, 98h, 0	; lcall 0x98, 0x3b	;@4ABE7
@@3:	mov	word ptr ds:[1788h], ds	;@4ABEC
	mov	word ptr ds:[1786h], 2A18h	;@4ABF0
	push	word ptr ds:[1788h]	;@4ABF6
	push	word ptr ds:[1786h]	;@4ABFA
	call	FILE_TEST	;@4ABFE
	or	ax, ax	;@4AC01
	jne	@@4	;@4AC03
	mov	ax, word ptr [bp-12h]	;@4AC05
	or	ax, word ptr [bp-10h]	;@4AC08
	je	@@4	;@4AC0B
	push	ds	;@4AC0D
	mov	ax, 69BAh	;@4AC0E
	push	ax	;@4AC11
	push	ss	;@4AC12
	lea	ax, [bp-8]	;@4AC13
	push	ax	;@4AC16
	push	ss	;@4AC17
	lea	ax, [bp-0DCh]	;@4AC18
	push	ax	;@4AC1C
	push	ds	;@4AC1D
	mov	ax, 2A18h	;@4AC1E
	push	ax	;@4AC21
	xor	ax, ax	;@4AC22
	xor	dx, dx	;@4AC24
	push	ax	;@4AC26
	push	dx	;@4AC27
	db	9Ah, 4, 2, 98h, 0	; lcall 0x98, 0x204	;@4AC28
	push	ds	;@4AC2D
	mov	ax, 69BAh	;@4AC2E
	push	ax	;@4AC31
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4AC32
	inc	ax	;@4AC37
	push	ax	;@4AC38
	db	9Ah, 0Fh, 1, 28h, 0	; lcall 0x28, 0x10f	;@4AC39
	mov	word ptr ds:[1788h], dx	;@4AC3E
	mov	word ptr ds:[1786h], ax	;@4AC42
	push	word ptr ds:[1788h]	;@4AC45
	push	word ptr ds:[1786h]	;@4AC49
	push	ds	;@4AC4D
	mov	ax, 69BAh	;@4AC4E
	push	ax	;@4AC51
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@4AC52
@@4:	mov	word ptr [bp-0Eh], 0	;@4AC57
	mov	ax, si	;@4AC5C
	dec	ax	;@4AC5E
	mov	word ptr [bp-0Ah], ax	;@4AC5F
	mov	ax, word ptr [bp+8]	;@4AC62
	mov	dx, word ptr [bp+6]	;@4AC65
	add	dx, 4	;@4AC68
	mov	word ptr [bp-2], ax	;@4AC6B
	mov	word ptr [bp-4], dx	;@4AC6E
	jmp	short @@8	;@4AC71
@@5:	les	bx, dword ptr [bp-4]	;@4AC73
	les	bx, dword ptr es:[bx]	;@4AC76
	cmp	byte ptr es:[bx], 2Bh	;@4AC79
	jne	@@6	;@4AC7D
	les	bx, dword ptr [bp-4]	;@4AC7F
	push	word ptr es:[bx+2]	;@4AC82
	push	word ptr es:[bx]	;@4AC86
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4AC89
	push	ax	;@4AC8E
	db	9Ah, 0Fh, 1, 28h, 0	; lcall 0x28, 0x10f	;@4AC8F
	mov	word ptr ds:[24E2h], dx	;@4AC94
	mov	word ptr ds:[24E0h], ax	;@4AC98
	push	word ptr ds:[24E2h]	;@4AC9B
	push	word ptr ds:[24E0h]	;@4AC9F
	les	bx, dword ptr [bp-4]	;@4ACA3
	mov	ax, word ptr es:[bx]	;@4ACA6
	inc	ax	;@4ACA9
	push	word ptr es:[bx+2]	;@4ACAA
	push	ax	;@4ACAE
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@4ACAF
	mov	word ptr [bp-0Eh], 1	;@4ACB4
	jmp	short @@7	;@4ACB9
@@6:	les	bx, dword ptr [bp-4]	;@4ACBB
	mov	ax, word ptr es:[bx]	;@4ACBE
	inc	ax	;@4ACC1
	push	word ptr es:[bx+2]	;@4ACC2
	push	ax	;@4ACC6
	mov	ax, 0FFFFh	;@4ACC7
	push	ax	;@4ACCA
	db	9Ah, 4Dh, 0, 38h, 3	; lcall 0x338, 0x4d	;@4ACCB
	or	ax, ax	;@4ACD0
	jne	@@7	;@4ACD2
	push	ds	;@4ACD4
	mov	ax, 2A22h	;@4ACD5
	push	ax	;@4ACD8
	les	bx, dword ptr [bp-4]	;@4ACD9
	push	word ptr es:[bx+2]	;@4ACDC
	push	word ptr es:[bx]	;@4ACE0
	call	FILE_FATAL	;@4ACE3
@@7:	add	word ptr [bp-4], 4	;@4ACE6
	dec	word ptr [bp-0Ah]	;@4ACEA
@@8:	cmp	word ptr [bp-0Ah], 0	;@4ACED
	jle	@@10	;@4ACF1
	les	bx, dword ptr [bp-4]	;@4ACF3
	les	bx, dword ptr es:[bx]	;@4ACF6
	cmp	byte ptr es:[bx], 2Dh	;@4ACF9
	jne	@@9	;@4ACFD
	jmp	@@5	;@4ACFF
@@9:	les	bx, dword ptr [bp-4]	;@4AD02
	les	bx, dword ptr es:[bx]	;@4AD05
	cmp	byte ptr es:[bx], 2Bh	;@4AD08
	jne	@@10	;@4AD0C
	jmp	@@5	;@4AD0E
@@10:	push	word ptr ds:[24E2h]	;@4AD11
	push	word ptr ds:[24E0h]	;@4AD15
	xor	ax, ax	;@4AD19
	push	ax	;@4AD1B
	db	9Ah, 3, 0, 0F8h, 0	; lcall 0xf8, 3	;@4AD1C
	mov	di, ax	;@4AD21
	or	di, di	;@4AD23
	jge	@@12	;@4AD25
	cmp	word ptr [bp-0Eh], 0	;@4AD27
	je	@@11	;@4AD2B
	mov	byte ptr ds:[1719h], 0	;@4AD2D
	push	word ptr ds:[24E2h]	;@4AD32
	push	word ptr ds:[24E0h]	;@4AD36
	mov	ax, 5Ch	;@4AD3A
	push	ax	;@4AD3D
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@4AD3E
	add	sp, 6	;@4AD43
	db	9Ah, 99h, 2Fh, 10h, 0	; lcall 0x10, 0x2f99	;@4AD46
	mov	ax, 1	;@4AD4B
	push	ax	;@4AD4E
	db	9Ah, 9Fh, 0, 8, 0	; lcall 8, 0x9f	;@4AD4F
	jmp	short @@12	;@4AD54
@@11:	mov	ax, word ptr [bp-12h]	;@4AD56
	or	ax, word ptr [bp-10h]	;@4AD59
	je	@@12	;@4AD5C
	push	ss	;@4AD5E
	lea	ax, [bp-12Eh]	;@4AD5F
	push	ax	;@4AD63
	push	ss	;@4AD64
	lea	ax, [bp-8]	;@4AD65
	push	ax	;@4AD68
	push	ss	;@4AD69
	lea	ax, [bp-0DCh]	;@4AD6A
	push	ax	;@4AD6E
	push	word ptr ds:[24E2h]	;@4AD6F
	push	word ptr ds:[24E0h]	;@4AD73
	xor	ax, ax	;@4AD77
	xor	dx, dx	;@4AD79
	push	ax	;@4AD7B
	push	dx	;@4AD7C
	db	9Ah, 4, 2, 98h, 0	; lcall 0x98, 0x204	;@4AD7D
	push	ss	;@4AD82
	lea	ax, [bp-12Eh]	;@4AD83
	push	ax	;@4AD87
	xor	ax, ax	;@4AD88
	push	ax	;@4AD8A
	db	9Ah, 3, 0, 0F8h, 0	; lcall 0xf8, 3	;@4AD8B
	mov	di, ax	;@4AD90
@@12:	or	di, di	;@4AD92
	jge	@@13	;@4AD94
	jmp	@@17	;@4AD96
@@13:	push	di	;@4AD99
	xor	ax, ax	;@4AD9A
	xor	dx, dx	;@4AD9C
	push	ax	;@4AD9E
	push	dx	;@4AD9F
	mov	ax, 2	;@4ADA0
	push	ax	;@4ADA3
	db	9Ah, 0, 0, 0F0h, 0	; lcall 0xf0, 0	;@4ADA4
	mov	word ptr [bp-0Ch], ax	;@4ADA9
	push	di	;@4ADAC
	xor	ax, ax	;@4ADAD
	xor	dx, dx	;@4ADAF
	push	ax	;@4ADB1
	push	dx	;@4ADB2
	push	ax	;@4ADB3
	db	9Ah, 0, 0, 0F0h, 0	; lcall 0xf0, 0	;@4ADB4
	push	ds	;@4ADB9
	mov	ax, 8536h	;@4ADBA
	push	ax	;@4ADBD
	mov	ax, word ptr [bp-0Ch]	;@4ADBE
	inc	ax	;@4ADC1
	push	ax	;@4ADC2
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@4ADC3
	mov	word ptr ds:[8534h], 0	;@4ADC8
	push	di	;@4ADCE
	push	word ptr ds:[8536h]	;@4ADCF
	xor	ax, ax	;@4ADD3
	push	ax	;@4ADD5
	push	word ptr [bp-0Ch]	;@4ADD6
	db	9Ah, 2, 0, 0, 1	; lcall 0x100, 2	;@4ADD9
	push	di	;@4ADDE
	db	9Ah, 6, 0, 0B0h, 0	; lcall 0xb0, 6	;@4ADDF
	mov	bx, word ptr ds:[8534h]	;@4ADE4
	add	bx, word ptr [bp-0Ch]	;@4ADE8
	mov	es, word ptr ds:[8536h]	;@4ADEB
	mov	byte ptr es:[bx], 1Ah	;@4ADEF
@@14:	push	ss	;@4ADF3
	lea	ax, [bp-98h]	;@4ADF4
	push	ax	;@4ADF8
	call	BCC_LINE_READ	;@4ADF9
	mov	word ptr [bp-0Ah], ax	;@4ADFC
	cmp	word ptr [bp-0Ah], -1	;@4ADFF
	je	@@16	;@4AE03
	cmp	byte ptr [bp-98h], 2Dh	;@4AE05
	jne	@@15	;@4AE0A
	push	ss	;@4AE0C
	lea	ax, [bp-97h]	;@4AE0D
	push	ax	;@4AE11
	mov	ax, 1	;@4AE12
	push	ax	;@4AE15
	db	9Ah, 4Dh, 0, 38h, 3	; lcall 0x338, 0x4d	;@4AE16
	or	ax, ax	;@4AE1B
	jne	@@14	;@4AE1D
@@15:	push	ds	;@4AE1F
	mov	ax, 2A2Fh	;@4AE20
	push	ax	;@4AE23
	push	ss	;@4AE24
	lea	ax, [bp-98h]	;@4AE25
	push	ax	;@4AE29
	call	FILE_FATAL	;@4AE2A
	jmp	@@14	;@4AE2D
@@16:	push	ds	;@4AE2F
	mov	ax, 8536h	;@4AE30
	push	ax	;@4AE33
	db	9Ah, 8Ah, 1Eh, 10h, 0	; lcall 0x10, 0x1e8a	;@4AE34
@@17:	dec	si	;@4AE39
	add	word ptr [bp+6], 4	;@4AE3A
	jmp	short @@20	;@4AE3E
@@18:	les	bx, dword ptr [bp+6]	;@4AE40
	les	bx, dword ptr es:[bx]	;@4AE43
	cmp	byte ptr es:[bx], 2Dh	;@4AE46
	jne	@@19	;@4AE4A
	les	bx, dword ptr [bp+6]	;@4AE4C
	mov	ax, word ptr es:[bx]	;@4AE4F
	inc	ax	;@4AE52
	push	word ptr es:[bx+2]	;@4AE53
	push	ax	;@4AE57
	xor	ax, ax	;@4AE58
	push	ax	;@4AE5A
	db	9Ah, 4Dh, 0, 38h, 3	; lcall 0x338, 0x4d	;@4AE5B
	or	ax, ax	;@4AE60
	jne	@@19	;@4AE62
	push	ds	;@4AE64
	mov	ax, 2A22h	;@4AE65
	push	ax	;@4AE68
	les	bx, dword ptr [bp+6]	;@4AE69
	push	word ptr es:[bx+2]	;@4AE6C
	push	word ptr es:[bx]	;@4AE70
	call	FILE_FATAL	;@4AE73
@@19:	add	word ptr [bp+6], 4	;@4AE76
	dec	si	;@4AE7A
@@20:	or	si, si	;@4AE7B
	jg	@@21	;@4AE7D
	jmp	@@27	;@4AE7F
@@21:	les	bx, dword ptr [bp+6]	;@4AE82
	les	bx, dword ptr es:[bx]	;@4AE85
	cmp	byte ptr es:[bx], 2Dh	;@4AE88
	je	@@18	;@4AE8C
	les	bx, dword ptr [bp+6]	;@4AE8E
	les	bx, dword ptr es:[bx]	;@4AE91
	cmp	byte ptr es:[bx], 2Bh	;@4AE94
	je	@@18	;@4AE98
	jmp	@@27	;@4AE9A
@@22:	les	bx, dword ptr [bp+6]	;@4AE9D
	les	bx, dword ptr es:[bx]	;@4AEA0
	cmp	byte ptr es:[bx], 2Dh	;@4AEA3
	je	@@23	;@4AEA7
	jmp	@@26	;@4AEA9
@@23:	les	bx, dword ptr [bp+6]	;@4AEAC
	mov	ax, word ptr es:[bx+2]	;@4AEAF
	mov	dx, word ptr es:[bx]	;@4AEB3
	inc	dx	;@4AEB6
	mov	word ptr [bp-14h], ax	;@4AEB7
	mov	word ptr [bp-16h], dx	;@4AEBA
	push	word ptr [bp-14h]	;@4AEBD
	push	word ptr [bp-16h]	;@4AEC0
	push	ds	;@4AEC3
	mov	ax, 2A42h	;@4AEC4
	push	ax	;@4AEC7
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@4AEC8
	or	ax, ax	;@4AECD
	je	@@24	;@4AECF
	push	word ptr [bp-14h]	;@4AED1
	push	word ptr [bp-16h]	;@4AED4
	push	ds	;@4AED7
	mov	ax, 2A45h	;@4AED8
	push	ax	;@4AEDB
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@4AEDC
	or	ax, ax	;@4AEE1
	jne	@@25	;@4AEE3
@@24:	mov	byte ptr ds:[1729h], 1	;@4AEE5
	jmp	short @@26	;@4AEEA
@@25:	push	word ptr [bp-14h]	;@4AEEC
	push	word ptr [bp-16h]	;@4AEEF
	push	ds	;@4AEF2
	mov	ax, 2A49h	;@4AEF3
	push	ax	;@4AEF6
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@4AEF7
	or	ax, ax	;@4AEFC
	je	@@26	;@4AEFE
	push	word ptr [bp-14h]	;@4AF00
	push	word ptr [bp-16h]	;@4AF03
	push	ds	;@4AF06
	mov	ax, 2A4Bh	;@4AF07
	push	ax	;@4AF0A
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@4AF0B
	or	ax, ax	;@4AF10
	je	@@26	;@4AF12
	push	word ptr [bp-14h]	;@4AF14
	push	word ptr [bp-16h]	;@4AF17
	push	ds	;@4AF1A
	mov	ax, 2A4Eh	;@4AF1B
	push	ax	;@4AF1E
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@4AF1F
	or	ax, ax	;@4AF24
	je	@@26	;@4AF26
	push	word ptr [bp-14h]	;@4AF28
	push	word ptr [bp-16h]	;@4AF2B
	push	ds	;@4AF2E
	mov	ax, 2A51h	;@4AF2F
	push	ax	;@4AF32
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@4AF33
	or	ax, ax	;@4AF38
	je	@@26	;@4AF3A
	push	ds	;@4AF3C
	mov	ax, 2A22h	;@4AF3D
	push	ax	;@4AF40
	les	bx, dword ptr [bp+6]	;@4AF41
	push	word ptr es:[bx+2]	;@4AF44
	push	word ptr es:[bx]	;@4AF48
	call	FILE_FATAL	;@4AF4B
@@26:	add	word ptr [bp+6], 4	;@4AF4E
	dec	si	;@4AF52
@@27:	or	si, si	;@4AF53
	jle	@@28	;@4AF55
	jmp	@@22	;@4AF57
@@28:	mov	al, byte ptr ds:[1734h]	;@4AF5A
	or	byte ptr ds:[171Ch], al	;@4AF5D
	mov	al, byte ptr ds:[1735h]	;@4AF61
	or	byte ptr ds:[1734h], al	;@4AF64
	db	9Ah, 39h, 0, 38h, 3	; lcall 0x338, 0x39	;@4AF68
	les	bx, dword ptr [bp+6]	;@4AF6D
	mov	dx, word ptr es:[bx+2]	;@4AF70
	mov	ax, word ptr es:[bx]	;@4AF74
	pop	di	;@4AF77
	pop	si	;@4AF78
	mov	sp, bp	;@4AF79
	pop	bp	;@4AF7B
	retf	6	;@4AF7C
BCC_LINE_READ:	inc	bp	;@4AF7F
	push	bp	;@4AF80
	mov	bp, sp	;@4AF81
@@1:	mov	es, word ptr ds:[8536h]	;@4AF83
	mov	bx, word ptr ds:[8534h]	;@4AF87
	mov	al, byte ptr es:[bx]	;@4AF8B
	cbw	;@4AF8E
	mov	dx, ax	;@4AF8F
	inc	word ptr ds:[8534h]	;@4AF91
	mov	bx, dx	;@4AF95
	test	byte ptr [bx+5BA1h], 1	;@4AF97
	jne	@@1	;@4AF9C
	cmp	dx, 0Dh	;@4AF9E
	je	@@1	;@4AFA1
	or	dx, dx	;@4AFA3
	je	@@2	;@4AFA5
	cmp	dx, 1Ah	;@4AFA7
	jne	@@3	;@4AFAA
@@2:	mov	ax, 0FFFFh	;@4AFAC
	jmp	short @@10	;@4AFAF
@@3:	cmp	dx, 3Bh	;@4AFB1
	jne	@@7	;@4AFB4
	jmp	short @@5	;@4AFB6
@@4:	mov	es, word ptr ds:[8536h]	;@4AFB8
	mov	bx, word ptr ds:[8534h]	;@4AFBC
	mov	al, byte ptr es:[bx]	;@4AFC0
	cbw	;@4AFC3
	mov	dx, ax	;@4AFC4
	inc	word ptr ds:[8534h]	;@4AFC6
@@5:	or	dx, dx	;@4AFCA
	je	@@6	;@4AFCC
	cmp	dx, 0Ah	;@4AFCE
	je	@@6	;@4AFD1
	cmp	dx, 1Ah	;@4AFD3
	jne	@@4	;@4AFD6
@@6:	cmp	dx, 1Ah	;@4AFD8
	jne	@@1	;@4AFDB
	dec	word ptr ds:[8534h]	;@4AFDD
	jmp	@@1	;@4AFE1
@@7:	les	bx, dword ptr [bp+4]	;@4AFE3
	mov	al, dl	;@4AFE6
	mov	byte ptr es:[bx], al	;@4AFE8
	inc	word ptr [bp+4]	;@4AFEB
	mov	es, word ptr ds:[8536h]	;@4AFEE
	mov	bx, word ptr ds:[8534h]	;@4AFF2
	mov	al, byte ptr es:[bx]	;@4AFF6
	cbw	;@4AFF9
	mov	dx, ax	;@4AFFA
	inc	word ptr ds:[8534h]	;@4AFFC
	mov	bx, dx	;@4B000
	mov	al, byte ptr [bx+5BA1h]	;@4B002
	cbw	;@4B006
	test	ax, 1	;@4B007
	jne	@@8	;@4B00A
	or	dx, dx	;@4B00C
	je	@@8	;@4B00E
	cmp	dx, 0Dh	;@4B010
	je	@@8	;@4B013
	cmp	dx, 1Ah	;@4B015
	jne	@@7	;@4B018
@@8:	cmp	dx, 1Ah	;@4B01A
	jne	@@9	;@4B01D
	dec	word ptr ds:[8534h]	;@4B01F
@@9:	les	bx, dword ptr [bp+4]	;@4B023
	mov	byte ptr es:[bx], 0	;@4B026
	mov	ax, 1	;@4B02A
@@10:	pop	bp	;@4B02D
	dec	bp	;@4B02E
	ret	4	;@4B02F
FILE_TEST:	inc	bp	;@4B032
	push	bp	;@4B033
	mov	bp, sp	;@4B034
	sub	sp, 2Ch	;@4B036
	push	word ptr [bp+6]	;@4B039
	push	word ptr [bp+4]	;@4B03C
	push	ss	;@4B03F
	lea	ax, [bp-2Ch]	;@4B040
	push	ax	;@4B043
	xor	ax, ax	;@4B044
	push	ax	;@4B046
	db	9Ah, 4, 0, 0D0h, 0	; lcall 0xd0, 4	;@4B047
	or	ax, ax	;@4B04C
	jne	@@1	;@4B04E
	mov	ax, 1	;@4B050
	jmp	short @@2	;@4B053
@@1:	xor	ax, ax	;@4B055
@@2:	mov	sp, bp	;@4B057
	pop	bp	;@4B059
	dec	bp	;@4B05A
	ret	4	;@4B05B
FILE_FATAL:	inc	bp	;@4B05E
	push	bp	;@4B05F
	mov	bp, sp	;@4B060
	mov	byte ptr ds:[1719h], 0	;@4B062
	push	word ptr [bp+6]	;@4B067
	push	word ptr [bp+4]	;@4B06A
	push	word ptr [bp+0Ah]	;@4B06D
	push	word ptr [bp+8]	;@4B070
	mov	ax, 5Bh	;@4B073
	push	ax	;@4B076
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@4B077
	add	sp, 0Ah	;@4B07C
	db	9Ah, 99h, 2Fh, 10h, 0	; lcall 0x10, 0x2f99	;@4B07F
	mov	ax, 1	;@4B084
	push	ax	;@4B087
	db	9Ah, 9Fh, 0, 8, 0	; lcall 8, 0x9f	;@4B088
	pop	bp	;@4B08D
	dec	bp	;@4B08E
	ret	8	;@4B08F
O111	ends

G4B092	segment byte public 'CODE'
	db	0FBh, 3, 0C6h, 3, 0B2h, 3, 9Eh, 3, 8Ah, 3, 6Fh, 3, 5Bh, 3, 0EEh	;@4B092
	db	2, 0C7h, 2, 0A9h, 2, 72h, 2, 6Ch, 2, 56h, 2, 47h, 2, 37h, 2, 1Eh
	db	2, 10h, 2, 0E2h, 1, 0D9h, 1, 0D1h, 1, 0AFh, 1, 5Eh, 1, 42h, 1
	db	22h, 1, 1Ch, 1, 0E5h, 0, 0CCh, 0, 0C5h, 0, 0BBh, 0, 7Ah, 0, 26h
	db	0, 0Fh, 0, 1Bh, 5, 12h, 5, 0Ah, 5, 0DAh, 4, 0, 0, 0, 0, 0, 0
G4B092	ends

O112	segment para public 'CODE'
	assume	cs:O112
FILE_TIME:	push	bp	;@4B0E0
	mov	bp, sp	;@4B0E1
	sub	sp, 2Ch	;@4B0E3
	push	word ptr [bp+8]	;@4B0E6
	push	word ptr [bp+6]	;@4B0E9
	push	ss	;@4B0EC
	lea	ax, [bp-2Ch]	;@4B0ED
	push	ax	;@4B0F0
	xor	ax, ax	;@4B0F1
	push	ax	;@4B0F3
	db	9Ah, 4, 0, 0D0h, 0	; lcall 0xd0, 4	;@4B0F4
	or	ax, ax	;@4B0F9
	jne	@@1	;@4B0FB
	mov	dx, word ptr [bp-14h]	;@4B0FD
	mov	ax, word ptr [bp-16h]	;@4B100
	jmp	short @@2	;@4B103
@@1:	xor	dx, dx	;@4B105
	xor	ax, ax	;@4B107
@@2:	mov	sp, bp	;@4B109
	pop	bp	;@4B10B
	retf	4	;@4B10C
O112	ends

G4B10F	segment byte public 'CODE'
	db	17h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@4B10F
G4B10F	ends

O113	segment para public 'CODE'
	assume	cs:O113
CODE_MASK:	push	bp	;@4B120
	mov	bp, sp	;@4B121
	mov	al, byte ptr [bp+6]	;@4B123
	mov	ah, 0	;@4B126
	dec	ax	;@4B128
	mov	bx, ax	;@4B129
	cmp	bx, 5	;@4B12B
	jbe	@@1	;@4B12E
	jmp	@@4	;@4B130
@@1:	shl	bx, 1	;@4B133
	jmp	word ptr cs:[bx+0F0h]	;@4B135
	mov	ax, word ptr ds:[39AEh]	;@4B13A
	mov	dx, word ptr ds:[39ACh]	;@4B13D
	and	word ptr [bp+8], dx	;@4B141
	and	word ptr [bp+0Ah], ax	;@4B144
	add	dx, 1	;@4B147
	adc	ax, 0	;@4B14A
	sar	ax, 1	;@4B14D
	rcr	dx, 1	;@4B14F
	mov	bx, word ptr [bp+0Ah]	;@4B151
	mov	cx, word ptr [bp+8]	;@4B154
	and	cx, dx	;@4B157
	and	bx, ax	;@4B159
	or	cx, bx	;@4B15B
	jne	@@2	;@4B15D
	jmp	@@4	;@4B15F
@@2:	mov	ax, word ptr ds:[39AEh]	;@4B162
	mov	dx, word ptr ds:[39ACh]	;@4B165
	not	dx	;@4B169
	not	ax	;@4B16B
	or	word ptr [bp+8], dx	;@4B16D
	or	word ptr [bp+0Ah], ax	;@4B170
	jmp	@@4	;@4B173
	mov	ax, word ptr ds:[39AEh]	;@4B176
	mov	dx, word ptr ds:[39ACh]	;@4B179
	jmp	@@3	;@4B17D
	mov	ax, word ptr ds:[39BEh]	;@4B180
	mov	dx, word ptr ds:[39BCh]	;@4B183
	and	word ptr [bp+8], dx	;@4B187
	and	word ptr [bp+0Ah], ax	;@4B18A
	add	dx, 1	;@4B18D
	adc	ax, 0	;@4B190
	sar	ax, 1	;@4B193
	rcr	dx, 1	;@4B195
	mov	bx, word ptr [bp+0Ah]	;@4B197
	mov	cx, word ptr [bp+8]	;@4B19A
	and	cx, dx	;@4B19D
	and	bx, ax	;@4B19F
	or	cx, bx	;@4B1A1
	je	@@4	;@4B1A3
	mov	ax, word ptr ds:[39BEh]	;@4B1A5
	mov	dx, word ptr ds:[39BCh]	;@4B1A8
	not	dx	;@4B1AC
	not	ax	;@4B1AE
	or	word ptr [bp+8], dx	;@4B1B0
	or	word ptr [bp+0Ah], ax	;@4B1B3
	jmp	short @@4	;@4B1B6
	mov	ax, word ptr ds:[39BEh]	;@4B1B8
	mov	dx, word ptr ds:[39BCh]	;@4B1BB
	jmp	short @@3	;@4B1BF
	mov	ax, word ptr ds:[39CEh]	;@4B1C1
	mov	dx, word ptr ds:[39CCh]	;@4B1C4
	and	word ptr [bp+8], dx	;@4B1C8
	and	word ptr [bp+0Ah], ax	;@4B1CB
	add	dx, 1	;@4B1CE
	adc	ax, 0	;@4B1D1
	sar	ax, 1	;@4B1D4
	rcr	dx, 1	;@4B1D6
	mov	bx, word ptr [bp+0Ah]	;@4B1D8
	mov	cx, word ptr [bp+8]	;@4B1DB
	and	cx, dx	;@4B1DE
	and	bx, ax	;@4B1E0
	or	cx, bx	;@4B1E2
	je	@@4	;@4B1E4
	mov	ax, word ptr ds:[39CEh]	;@4B1E6
	mov	dx, word ptr ds:[39CCh]	;@4B1E9
	not	dx	;@4B1ED
	not	ax	;@4B1EF
	or	word ptr [bp+8], dx	;@4B1F1
	or	word ptr [bp+0Ah], ax	;@4B1F4
	jmp	short @@4	;@4B1F7
	mov	ax, word ptr ds:[39CEh]	;@4B1F9
	mov	dx, word ptr ds:[39CCh]	;@4B1FC
@@3:	and	word ptr [bp+8], dx	;@4B200
	and	word ptr [bp+0Ah], ax	;@4B203
@@4:	mov	dx, word ptr [bp+0Ah]	;@4B206
	mov	ax, word ptr [bp+8]	;@4B209
	pop	bp	;@4B20C
	retf	6	;@4B20D
	db	1Ah, 0, 56h, 0, 60h, 0, 98h, 0, 0A1h, 0, 0D9h, 0	;@4B210
O113	ends

G4B21C	segment byte public 'CODE'
	db	14h dup (0)	;@4B21C
G4B21C	ends

O114	segment para public 'CODE'
	assume	cs:O114
NEEDS_CPP_MANGLING:	inc	bp	;@4B230
	push	bp	;@4B231
	mov	bp, sp	;@4B232
	push	si	;@4B234
	mov	si, word ptr [bp+4]	;@4B235
	cmp	byte ptr ds:[64BCh], 0	;@4B238
	je	@@2	;@4B23D
	mov	es, word ptr ds:[662Ch]	;@4B23F
	test	byte ptr es:[si+6], 10h	;@4B243
	jne	@@1	;@4B248
	mov	bx, word ptr es:[si+4]	;@4B24A
	mov	es, word ptr ds:[65B6h]	;@4B24E
	cmp	word ptr es:[bx], 12h	;@4B252
	jne	@@2	;@4B256
	mov	es, word ptr ds:[662Ch]	;@4B258
	cmp	word ptr es:[si+11h], 1	;@4B25C
	jne	@@2	;@4B261
@@1:	mov	ax, 1	;@4B263
	jmp	short @@3	;@4B266
@@2:	xor	ax, ax	;@4B268
@@3:	pop	si	;@4B26A
	pop	bp	;@4B26B
	dec	bp	;@4B26C
	ret	2	;@4B26D
	push	bp	;@4B270
	mov	bp, sp	;@4B271
	dec	sp	;@4B273
	dec	sp	;@4B274
	push	si	;@4B275
	push	di	;@4B276
	mov	ax, word ptr ds:[5944h]	;@4B277
	mov	word ptr [bp-2], ax	;@4B27A
	db	9Ah, 52h, 0, 80h, 4	; lcall 0x480, 0x52	;@4B27D
	inc	ax	;@4B282
	mov	si, ax	;@4B283
	cmp	byte ptr [si], 0E6h	;@4B285
	je	@@4	;@4B288
	mov	word ptr ds:[5944h], 0FFFFh	;@4B28A
@@4:	push	ds	;@4B290
	mov	ax, 2A56h	;@4B291
@@5:	push	ax	;@4B294
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B295
	xor	di, di	;@4B29A
@@6:	mov	al, byte ptr [si]	;@4B29C
	cbw	;@4B29E
	push	ax	;@4B29F
	db	9Ah, 39h, 0, 98h, 5	; lcall 0x598, 0x39	;@4B2A0
	inc	di	;@4B2A5
	inc	si	;@4B2A6
	dec	word ptr [bp+6]	;@4B2A7
	cmp	word ptr [bp+6], 1	;@4B2AA
	jle	@@7	;@4B2AE
	cmp	di, 14h	;@4B2B0
	jl	@@6	;@4B2B3
	push	ds	;@4B2B5
	mov	ax, 2A61h	;@4B2B6
	jmp	@@5	;@4B2B9
@@7:	push	ds	;@4B2BB
	mov	ax, 2A6Fh	;@4B2BC
	push	ax	;@4B2BF
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B2C0
	mov	ax, word ptr [bp-2]	;@4B2C5
	mov	word ptr ds:[5944h], ax	;@4B2C8
	pop	di	;@4B2CB
	pop	si	;@4B2CC
	mov	sp, bp	;@4B2CD
	pop	bp	;@4B2CF
	retf	2	;@4B2D0
DUMP_ONE:	inc	bp	;@4B2D3
	push	bp	;@4B2D4
	mov	bp, sp	;@4B2D5
	sub	sp, 10h	;@4B2D7
	push	si	;@4B2DA
	push	di	;@4B2DB
	mov	si, word ptr [bp+4]	;@4B2DC
	mov	es, word ptr ds:[662Ch]	;@4B2DF
	mov	al, byte ptr es:[si+7]	;@4B2E3
	mov	ah, 0	;@4B2E7
	sar	ax, 1	;@4B2E9
	sar	ax, 1	;@4B2EB
	sar	ax, 1	;@4B2ED
	mov	word ptr [bp-0Ch], ax	;@4B2EF
	cmp	word ptr [bp-0Ch], 2	;@4B2F2
	je	@@1	;@4B2F6
	cmp	word ptr [bp-0Ch], 1	;@4B2F8
	je	@@1	;@4B2FC
	cmp	word ptr [bp-0Ch], 3	;@4B2FE
	je	@@1	;@4B302
	jmp	@@26	;@4B304
@@1:	mov	es, word ptr ds:[662Ch]	;@4B307
	cmp	word ptr es:[si+8], 0	;@4B30B
	jne	@@2	;@4B310
	jmp	@@26	;@4B312
@@2:	push	si	;@4B315
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@4B316
	mov	di, ax	;@4B31B
	push	di	;@4B31D
	db	9Ah, 89h, 0, 28h, 3	; lcall 0x328, 0x89	;@4B31E
	mov	word ptr [bp-0Ah], ax	;@4B323
	mov	es, word ptr ds:[662Ch]	;@4B326
	test	byte ptr es:[si+6], 6	;@4B32A
	jne	@@3	;@4B32F
	test	word ptr [bp-0Ah], 80h	;@4B331
	jne	@@3	;@4B336
	jmp	@@26	;@4B338
@@3:	mov	es, word ptr ds:[662Ch]	;@4B33B
	mov	al, byte ptr es:[si+7]	;@4B33F
	mov	ah, 0	;@4B343
	sar	ax, 1	;@4B345
	sar	ax, 1	;@4B347
	sar	ax, 1	;@4B349
	cmp	ax, 1	;@4B34B
	jne	@@4	;@4B34E
	jmp	@@12	;@4B350
@@4:	cmp	ax, 2	;@4B353
	je	@@6	;@4B356
	cmp	ax, 3	;@4B358
	jne	@@5	;@4B35B
	jmp	@@15	;@4B35D
@@5:	jmp	@@18	;@4B360
@@6:	mov	es, word ptr ds:[662Ch]	;@4B363
	mov	ax, word ptr es:[si+4]	;@4B367
	mov	word ptr [bp-8], ax	;@4B36B
	test	word ptr [bp-0Ah], 80h	;@4B36E
	je	@@9	;@4B373
	mov	word ptr [bp-4], 0	;@4B375
	mov	word ptr [bp-6], 1	;@4B37A
	jmp	short @@8	;@4B37F
@@7:	mov	bx, word ptr [bp-8]	;@4B381
	mov	es, word ptr ds:[65B6h]	;@4B384
	mov	cx, word ptr es:[bx+0Bh]	;@4B388
	mov	bx, word ptr es:[bx+9]	;@4B38C
	mov	dx, word ptr [bp-4]	;@4B390
	mov	ax, word ptr [bp-6]	;@4B393
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@4B396
	mov	word ptr [bp-4], dx	;@4B39B
	mov	word ptr [bp-6], ax	;@4B39E
	mov	bx, word ptr [bp-8]	;@4B3A1
	mov	es, word ptr ds:[65B6h]	;@4B3A4
	mov	ax, word ptr es:[bx+7]	;@4B3A8
	mov	word ptr [bp-8], ax	;@4B3AC
@@8:	mov	es, word ptr ds:[65B6h]	;@4B3AF
	mov	bx, word ptr [bp-8]	;@4B3B3
	cmp	word ptr es:[bx], 11h	;@4B3B6
	je	@@7	;@4B3BA
	push	di	;@4B3BC
	mov	ax, word ptr [bp-0Ah]	;@4B3BD
	and	ax, 10h	;@4B3C0
	push	ax	;@4B3C3
	push	word ptr [bp-8]	;@4B3C4
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@4B3C7
	push	ax	;@4B3CC
	push	word ptr [bp-4]	;@4B3CD
	push	word ptr [bp-6]	;@4B3D0
	db	9Ah, 3Eh, 0, 98h, 5	; lcall 0x598, 0x3e	;@4B3D3
	jmp	@@17	;@4B3D8
@@9:	push	ds	;@4B3DB
	mov	ax, 2A72h	;@4B3DC
	push	ax	;@4B3DF
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B3E0
	push	di	;@4B3E5
	call	dword ptr ds:[82DCh]	;@4B3E6
	mov	ax, 3Ah	;@4B3EA
	push	ax	;@4B3ED
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@4B3EE
	push	di	;@4B3F3
	call	dword ptr ds:[837Ch]	;@4B3F4
	mov	ah, 0	;@4B3F8
	mov	word ptr [bp-2], ax	;@4B3FA
	cmp	word ptr [bp-2], 12h	;@4B3FD
	jne	@@10	;@4B401
	push	di	;@4B403
	call	dword ptr ds:[8350h]	;@4B404
	cmp	ax, 0FFFFh	;@4B408
	je	@@10	;@4B40B
	push	ds	;@4B40D
	mov	ax, 2A7Ah	;@4B40E
	push	ax	;@4B411
	jmp	short @@11	;@4B412
@@10:	mov	bx, word ptr [bp-2]	;@4B414
	shl	bx, 1	;@4B417
	shl	bx, 1	;@4B419
	push	word ptr [bx+5944h]	;@4B41B
	push	word ptr [bx+5942h]	;@4B41F
@@11:	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B423
	jmp	short @@17	;@4B428
	db	0EBh, 76h	;@4B42A
@@12:	mov	es, word ptr ds:[65DEh]	;@4B42C
	test	word ptr es:[di+8], 200h	;@4B430
	je	@@13	;@4B436
	push	ds	;@4B438
	mov	ax, 2A7Fh	;@4B439
	jmp	short @@14	;@4B43C
@@13:	push	ds	;@4B43E
	mov	ax, 2A8Bh	;@4B43F
@@14:	push	ax	;@4B442
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B443
	push	di	;@4B448
	call	dword ptr ds:[82DCh]	;@4B449
	push	ds	;@4B44D
	mov	ax, 2A6Fh	;@4B44E
	push	ax	;@4B451
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B452
@@15:	push	di	;@4B457
	call	dword ptr ds:[8350h]	;@4B458
	or	ax, ax	;@4B45C
	jne	@@18	;@4B45E
	mov	es, word ptr ds:[662Ch]	;@4B460
	mov	bx, word ptr es:[si+4]	;@4B464
	mov	es, word ptr ds:[65B6h]	;@4B468
	cmp	word ptr es:[bx], 12h	;@4B46C
	je	@@18	;@4B470
	mov	es, word ptr ds:[662Ch]	;@4B472
	test	byte ptr es:[si+6], 20h	;@4B476
	je	@@16	;@4B47B
	mov	al, byte ptr es:[si+6]	;@4B47D
	mov	ah, 0	;@4B481
	test	ax, 4	;@4B483
	je	@@18	;@4B486
@@16:	push	di	;@4B488
	call	dword ptr ds:[82DCh]	;@4B489
	push	ds	;@4B48D
	mov	ax, 2A94h	;@4B48E
	push	ax	;@4B491
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B492
	push	di	;@4B497
	call	dword ptr ds:[8334h]	;@4B498
	push	ax	;@4B49C
	db	9Ah, 25h, 0, 0A0h, 5	; lcall 0x5a0, 0x25	;@4B49D
@@17:	push	ds	;@4B4A2
	mov	ax, 2A6Fh	;@4B4A3
	push	ax	;@4B4A6
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B4A7
@@18:	mov	es, word ptr ds:[662Ch]	;@4B4AC
	mov	al, byte ptr es:[si+7]	;@4B4B0
	mov	ah, 0	;@4B4B4
	sar	ax, 1	;@4B4B6
	sar	ax, 1	;@4B4B8
	sar	ax, 1	;@4B4BA
	cmp	ax, 3	;@4B4BC
	je	@@19	;@4B4BF
	jmp	@@26	;@4B4C1
@@19:	push	di	;@4B4C4
	call	dword ptr ds:[8350h]	;@4B4C5
	or	ax, ax	;@4B4C9
	jne	@@20	;@4B4CB
	jmp	@@26	;@4B4CD
@@20:	test	word ptr [bp-0Ah], 40h	;@4B4D0
	je	@@24	;@4B4D5
	mov	es, word ptr ds:[662Ch]	;@4B4D7
	mov	bx, word ptr es:[si+2]	;@4B4DB
	mov	es, word ptr ds:[7A4Eh]	;@4B4DF
	mov	bx, word ptr es:[bx+4]	;@4B4E3
	mov	ax, word ptr [bx]	;@4B4E7
	mov	es, word ptr ds:[662Ch]	;@4B4E9
	mov	bx, word ptr es:[si+2]	;@4B4ED
	mov	es, word ptr ds:[7A4Eh]	;@4B4F1
	mov	dx, word ptr es:[bx+2]	;@4B4F5
	mov	word ptr [bp-0Eh], ax	;@4B4F9
	mov	word ptr [bp-10h], dx	;@4B4FC
	jmp	short @@22	;@4B4FF
@@21:	les	bx, dword ptr [bp-10h]	;@4B501
	mov	al, byte ptr es:[bx]	;@4B504
	cbw	;@4B507
	mov	bx, ax	;@4B508
	test	byte ptr [bx+5BA1h], 8	;@4B50A
	jne	@@23	;@4B50F
	inc	word ptr [bp-10h]	;@4B511
@@22:	les	bx, dword ptr [bp-10h]	;@4B514
	cmp	byte ptr es:[bx], 0	;@4B517
	jne	@@21	;@4B51B
@@23:	les	bx, dword ptr [bp-10h]	;@4B51D
	cmp	byte ptr es:[bx], 0	;@4B520
	jne	@@25	;@4B524
	jmp	short @@26	;@4B526
@@24:	cmp	byte ptr ds:[1736h], 0	;@4B528
	je	@@26	;@4B52D
	push	si	;@4B52F
	call	NEEDS_CPP_MANGLING	;@4B530
	or	ax, ax	;@4B533
	jne	@@26	;@4B535
@@25:	mov	es, word ptr ds:[662Ch]	;@4B537
	mov	al, byte ptr es:[si+7]	;@4B53B
	and	al, 7	;@4B53F
	or	al, 8	;@4B541
	mov	byte ptr es:[si+7], al	;@4B543
	push	di	;@4B547
	call	dword ptr ds:[82DCh]	;@4B548
	push	ds	;@4B54C
	mov	ax, 2A9Dh	;@4B54D
	push	ax	;@4B550
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B551
	mov	es, word ptr ds:[662Ch]	;@4B556
	mov	al, byte ptr es:[si+7]	;@4B55A
	and	al, 7	;@4B55E
	or	al, 18h	;@4B560
	mov	byte ptr es:[si+7], al	;@4B562
	push	di	;@4B566
	call	dword ptr ds:[82DCh]	;@4B567
	push	ds	;@4B56B
	mov	ax, 2A6Fh	;@4B56C
	push	ax	;@4B56F
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B570
@@26:	pop	di	;@4B575
	pop	si	;@4B576
	mov	sp, bp	;@4B577
	pop	bp	;@4B579
	dec	bp	;@4B57A
	ret	2	;@4B57B
	push	bp	;@4B57E
	mov	bp, sp	;@4B57F
	push	si	;@4B581
	xor	si, si	;@4B582
	jmp	short @@28	;@4B584
@@27:	push	si	;@4B586
	db	9Ah, 6Bh, 0, 28h, 3	; lcall 0x328, 0x6b	;@4B587
	push	ax	;@4B58C
	call	DUMP_ONE	;@4B58D
@@28:	add	si, 0Ah	;@4B590
	cmp	si, word ptr ds:[65E2h]	;@4B593
	jb	@@27	;@4B597
	cmp	byte ptr ds:[1720h], 0	;@4B599
	je	@@29	;@4B59E
	call	DUMP_FINISH	;@4B5A0
@@29:	pop	si	;@4B5A3
	pop	bp	;@4B5A4
	retf	;@4B5A5
DUMP_NODE:	inc	bp	;@4B5A6
	push	bp	;@4B5A7
	mov	bp, sp	;@4B5A8
	sub	sp, 4	;@4B5AA
	push	si	;@4B5AD
	push	di	;@4B5AE
	mov	si, word ptr [bp+4]	;@4B5AF
	push	si	;@4B5B2
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@4B5B3
	mov	di, ax	;@4B5B8
	push	di	;@4B5BA
	db	9Ah, 89h, 0, 28h, 3	; lcall 0x328, 0x89	;@4B5BB
	mov	word ptr [bp-4], ax	;@4B5C0
	test	word ptr [bp-4], 100h	;@4B5C3
	jne	@@4	;@4B5C8
	mov	byte ptr [bp-1], 0	;@4B5CA
	test	word ptr [bp-4], 20h	;@4B5CE
	je	@@3	;@4B5D3
	mov	es, word ptr ds:[662Ch]	;@4B5D5
	mov	bx, word ptr es:[si+4]	;@4B5D9
	mov	es, word ptr ds:[65B6h]	;@4B5DD
	cmp	byte ptr es:[bx+0Bh], 4	;@4B5E1
	jne	@@1	;@4B5E6
	mov	al, 98h	;@4B5E8
	jmp	short @@2	;@4B5EA
@@1:	mov	al, 18h	;@4B5EC
@@2:	mov	byte ptr [bp-1], al	;@4B5EE
@@3:	push	ds	;@4B5F1
	mov	ax, 2AA3h	;@4B5F2
	push	ax	;@4B5F5
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B5F6
	push	di	;@4B5FB
	call	dword ptr ds:[82DCh]	;@4B5FC
	mov	ax, 20h	;@4B600
	push	ax	;@4B603
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@4B604
	mov	es, word ptr ds:[662Ch]	;@4B609
	push	word ptr es:[si+4]	;@4B60D
	db	9Ah, 48h, 0, 28h, 3	; lcall 0x328, 0x48	;@4B611
	push	ax	;@4B616
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@4B617
	mov	ax, 20h	;@4B61C
	push	ax	;@4B61F
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@4B620
	mov	al, byte ptr [bp-1]	;@4B625
	mov	ah, 0	;@4B628
	push	ax	;@4B62A
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@4B62B
	push	ds	;@4B630
	mov	ax, 2A6Fh	;@4B631
	push	ax	;@4B634
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B635
@@4:	pop	di	;@4B63A
	pop	si	;@4B63B
	mov	sp, bp	;@4B63C
	pop	bp	;@4B63E
	dec	bp	;@4B63F
	ret	2	;@4B640
DUMP_FINISH:	inc	bp	;@4B643
	push	bp	;@4B644
	mov	bp, sp	;@4B645
	sub	sp, 8	;@4B647
	push	si	;@4B64A
	push	di	;@4B64B
	push	ds	;@4B64C
	mov	ax, 2A56h	;@4B64D
	push	ax	;@4B650
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B651
	mov	ax, 0EAh	;@4B656
	push	ax	;@4B659
	db	9Ah, 39h, 0, 98h, 5	; lcall 0x598, 0x39	;@4B65A
	push	ds	;@4B65F
	cmp	byte ptr ds:[64BCh], 0	;@4B660
	je	@@1	;@4B665
	mov	ax, 2AAEh	;@4B667
	jmp	short @@2	;@4B66A
@@1:	mov	ax, 2AB1h	;@4B66C
@@2:	push	ax	;@4B66F
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B670
	mov	al, byte ptr ds:[1736h]	;@4B675
	cbw	;@4B678
	shl	ax, 1	;@4B679
	shl	ax, 1	;@4B67B
	shl	ax, 1	;@4B67D
	push	ax	;@4B67F
	mov	al, byte ptr ds:[170Fh]	;@4B680
	cbw	;@4B683
	pop	dx	;@4B684
	or	ax, dx	;@4B685
	push	ax	;@4B687
	db	9Ah, 39h, 0, 98h, 5	; lcall 0x598, 0x39	;@4B688
	push	ds	;@4B68D
	mov	ax, 2A6Fh	;@4B68E
	push	ax	;@4B691
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B692
	call	dword ptr ds:[8328h]	;@4B697
	mov	word ptr [bp-2], 0	;@4B69B
	jmp	@@25	;@4B6A0
@@3:	mov	bx, word ptr [bp-2]	;@4B6A3
	shl	bx, 1	;@4B6A6
	mov	ax, word ptr [bx+7AC8h]	;@4B6A8
	jmp	@@23	;@4B6AC
@@4:	mov	es, word ptr ds:[7A4Eh]	;@4B6AF
	mov	bx, word ptr [bp-4]	;@4B6B3
	mov	di, word ptr es:[bx]	;@4B6B6
	jmp	@@21	;@4B6B9
@@5:	mov	si, di	;@4B6BC
@@6:	mov	es, word ptr ds:[662Ch]	;@4B6BE
	mov	al, byte ptr es:[si+7]	;@4B6C2
	mov	ah, 0	;@4B6C6
	sar	ax, 1	;@4B6C8
	sar	ax, 1	;@4B6CA
	sar	ax, 1	;@4B6CC
	cmp	ax, 3	;@4B6CE
	je	@@7	;@4B6D1
	cmp	ax, 0Bh	;@4B6D3
	je	@@9	;@4B6D6
	jmp	@@19	;@4B6D8
@@7:	mov	es, word ptr ds:[662Ch]	;@4B6DB
	mov	bx, word ptr es:[si+4]	;@4B6DF
	mov	es, word ptr ds:[65B6h]	;@4B6E3
	cmp	word ptr es:[bx], 12h	;@4B6E7
	je	@@8	;@4B6EB
	jmp	@@19	;@4B6ED
@@8:	push	si	;@4B6F0
	call	DUMP_NODE	;@4B6F1
	jmp	@@19	;@4B6F4
@@9:	cmp	byte ptr ds:[64BCh], 0	;@4B6F7
	jne	@@10	;@4B6FC
	jmp	@@19	;@4B6FE
@@10:	mov	es, word ptr ds:[662Ch]	;@4B701
	mov	bx, word ptr es:[si+4]	;@4B705
	mov	es, word ptr ds:[65B6h]	;@4B709
	mov	bx, word ptr es:[bx]	;@4B70D
	test	byte ptr [bx+9EAh], 40h	;@4B710
	jne	@@11	;@4B715
	jmp	@@19	;@4B717
@@11:	mov	es, word ptr ds:[662Ch]	;@4B71A
	mov	bx, word ptr es:[si+4]	;@4B71E
	mov	es, word ptr ds:[65B6h]	;@4B722
	mov	bx, word ptr es:[bx+5]	;@4B726
	mov	es, word ptr ds:[615Ah]	;@4B72A
	test	word ptr es:[bx+18h], 1	;@4B72E
	jne	@@12	;@4B734
	jmp	@@19	;@4B736
@@12:	mov	es, word ptr ds:[662Ch]	;@4B739
	mov	bx, word ptr es:[si+4]	;@4B73D
	mov	es, word ptr ds:[65B6h]	;@4B741
	mov	bx, word ptr es:[bx+5]	;@4B745
	mov	es, word ptr ds:[615Ah]	;@4B749
	mov	ax, word ptr es:[bx+2]	;@4B74D
	jmp	short @@18	;@4B751
@@13:	mov	bx, word ptr [bp-6]	;@4B753
	mov	es, word ptr ds:[7AC0h]	;@4B756
	mov	al, byte ptr es:[bx+4]	;@4B75A
	mov	ah, 0	;@4B75E
	and	ax, 3	;@4B760
	cmp	ax, 3	;@4B763
	jne	@@17	;@4B766
	test	byte ptr es:[bx+4], 80h	;@4B768
	jne	@@17	;@4B76D
	mov	bx, word ptr [bp-6]	;@4B76F
	mov	es, word ptr ds:[7AC0h]	;@4B772
	mov	ax, word ptr es:[bx+6]	;@4B776
	jmp	short @@16	;@4B77A
@@14:	mov	bx, word ptr [bp-8]	;@4B77C
	mov	es, word ptr ds:[662Ch]	;@4B77F
	mov	al, byte ptr es:[bx+0Ch]	;@4B783
	mov	ah, 0	;@4B787
	and	ax, 3	;@4B789
	cmp	ax, 1	;@4B78C
	jne	@@15	;@4B78F
	test	word ptr es:[bx+0Ah], 2	;@4B791
	je	@@15	;@4B797
	push	word ptr [bp-8]	;@4B799
	call	DUMP_NODE	;@4B79C
@@15:	mov	bx, word ptr [bp-8]	;@4B79F
	mov	es, word ptr ds:[662Ch]	;@4B7A2
	mov	ax, word ptr es:[bx+13h]	;@4B7A6
@@16:	mov	word ptr [bp-8], ax	;@4B7AA
	cmp	word ptr [bp-8], 0	;@4B7AD
	jne	@@14	;@4B7B1
@@17:	mov	es, word ptr ds:[7AC0h]	;@4B7B3
	mov	bx, word ptr [bp-6]	;@4B7B7
	mov	ax, word ptr es:[bx]	;@4B7BA
@@18:	mov	word ptr [bp-6], ax	;@4B7BD
	cmp	word ptr [bp-6], 0	;@4B7C0
	jne	@@13	;@4B7C4
@@19:	cmp	byte ptr ds:[64BCh], 0	;@4B7C6
	je	@@20	;@4B7CB
	mov	es, word ptr ds:[662Ch]	;@4B7CD
	mov	bx, word ptr es:[si+4]	;@4B7D1
	mov	es, word ptr ds:[65B6h]	;@4B7D5
	cmp	word ptr es:[bx], 12h	;@4B7D9
	jne	@@20	;@4B7DD
	mov	es, word ptr ds:[662Ch]	;@4B7DF
	mov	ax, word ptr es:[si+13h]	;@4B7E3
	mov	si, ax	;@4B7E7
	or	ax, ax	;@4B7E9
	je	@@20	;@4B7EB
	jmp	@@6	;@4B7ED
@@20:	mov	es, word ptr ds:[662Ch]	;@4B7F0
	mov	di, word ptr es:[di]	;@4B7F4
@@21:	or	di, di	;@4B7F7
	je	@@22	;@4B7F9
	jmp	@@5	;@4B7FB
@@22:	mov	es, word ptr ds:[7A56h]	;@4B7FE
	mov	bx, word ptr [bp-4]	;@4B802
	mov	ax, word ptr es:[bx]	;@4B805
@@23:	mov	word ptr [bp-4], ax	;@4B808
	cmp	word ptr [bp-4], 0	;@4B80B
	je	@@24	;@4B80F
	jmp	@@4	;@4B811
@@24:	inc	word ptr [bp-2]	;@4B814
@@25:	cmp	word ptr [bp-2], 400h	;@4B817
	jge	@@26	;@4B81C
	jmp	@@3	;@4B81E
@@26:	pop	di	;@4B821
	pop	si	;@4B822
	mov	sp, bp	;@4B823
	pop	bp	;@4B825
	dec	bp	;@4B826
	ret	;@4B827
	push	bp	;@4B828
	mov	bp, sp	;@4B829
	sub	sp, 6	;@4B82B
	push	si	;@4B82E
	push	di	;@4B82F
	mov	di, word ptr [bp+6]	;@4B830
	push	di	;@4B833
	db	9Ah, 6Bh, 0, 28h, 3	; lcall 0x328, 0x6b	;@4B834
	mov	si, ax	;@4B839
	push	si	;@4B83B
	call	NEEDS_CPP_MANGLING	;@4B83C
	mov	word ptr [bp-6], ax	;@4B83F
	cmp	word ptr [bp-6], 0	;@4B842
	je	@@27	;@4B846
	push	si	;@4B848
	db	9Ah, 2Ah, 0, 30h, 2	; lcall 0x230, 0x2a	;@4B849
	jmp	short @@28	;@4B84E
@@27:	push	ds	;@4B850
	mov	ax, 616Ch	;@4B851
	push	ax	;@4B854
	mov	es, word ptr ds:[662Ch]	;@4B855
	mov	bx, word ptr es:[si+2]	;@4B859
	mov	es, word ptr ds:[7A4Eh]	;@4B85D
	mov	bx, word ptr es:[bx+4]	;@4B861
	push	word ptr [bx]	;@4B865
	mov	es, word ptr ds:[662Ch]	;@4B867
	mov	bx, word ptr es:[si+2]	;@4B86B
	mov	es, word ptr ds:[7A4Eh]	;@4B86F
	push	word ptr es:[bx+2]	;@4B873
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@4B877
@@28:	mov	word ptr [bp-2], dx	;@4B87C
	mov	word ptr [bp-4], ax	;@4B87F
	push	di	;@4B882
	db	9Ah, 89h, 0, 28h, 3	; lcall 0x328, 0x89	;@4B883
	test	ax, 100h	;@4B888
	je	@@29	;@4B88B
	mov	ax, 40h	;@4B88D
	push	ax	;@4B890
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@4B891
@@29:	mov	es, word ptr ds:[662Ch]	;@4B896
	mov	al, byte ptr es:[si+7]	;@4B89A
	mov	ah, 0	;@4B89E
	sar	ax, 1	;@4B8A0
	sar	ax, 1	;@4B8A2
	sar	ax, 1	;@4B8A4
	cmp	ax, 3	;@4B8A6
	jne	@@30	;@4B8A9
	jmp	@@39	;@4B8AB
@@30:	mov	es, word ptr ds:[662Ch]	;@4B8AE
	mov	al, byte ptr es:[si+7]	;@4B8B2
	mov	ah, 0	;@4B8B6
	sar	ax, 1	;@4B8B8
	sar	ax, 1	;@4B8BA
	sar	ax, 1	;@4B8BC
	cmp	ax, 4	;@4B8BE
	jne	@@35	;@4B8C1
	push	di	;@4B8C3
	call	dword ptr ds:[8350h]	;@4B8C4
	cmp	ax, word ptr ds:[88E4h]	;@4B8C8
	jne	@@31	;@4B8CC
	push	ds	;@4B8CE
	mov	ax, 2AB4h	;@4B8CF
	jmp	short @@32	;@4B8D2
@@31:	push	ds	;@4B8D4
	mov	ax, 2AB7h	;@4B8D5
@@32:	push	ax	;@4B8D8
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B8D9
	push	di	;@4B8DE
	call	dword ptr ds:[837Ch]	;@4B8DF
	cmp	al, 2	;@4B8E3
	ja	@@33	;@4B8E5
	push	ds	;@4B8E7
	mov	ax, 2A9Bh	;@4B8E8
	jmp	short @@34	;@4B8EB
@@33:	push	ds	;@4B8ED
	mov	ax, 2ABAh	;@4B8EE
@@34:	push	ax	;@4B8F1
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B8F2
	push	di	;@4B8F7
	call	dword ptr ds:[8334h]	;@4B8F8
	push	ax	;@4B8FC
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@4B8FD
	jmp	short @@40	;@4B902
@@35:	push	di	;@4B904
	db	9Ah, 57h, 0, 28h, 3	; lcall 0x328, 0x57	;@4B905
	test	ax, 40h	;@4B90A
	je	@@38	;@4B90D
	jmp	short @@37	;@4B90F
@@36:	les	bx, dword ptr [bp-4]	;@4B911
	mov	al, byte ptr es:[bx]	;@4B914
	cbw	;@4B917
	push	ax	;@4B918
	db	9Ah, 33h, 0, 28h, 1	; lcall 0x128, 0x33	;@4B919
	push	ax	;@4B91E
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@4B91F
	inc	word ptr [bp-4]	;@4B924
@@37:	les	bx, dword ptr [bp-4]	;@4B927
	cmp	byte ptr es:[bx], 0	;@4B92A
	jne	@@36	;@4B92E
	jmp	short @@40	;@4B930
@@38:	cmp	word ptr [bp-6], 0	;@4B932
	jne	@@39	;@4B936
	cmp	byte ptr ds:[1736h], 0	;@4B938
	je	@@39	;@4B93D
	mov	ax, 5Fh	;@4B93F
	push	ax	;@4B942
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@4B943
@@39:	push	word ptr [bp-2]	;@4B948
	push	word ptr [bp-4]	;@4B94B
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@4B94E
@@40:	pop	di	;@4B953
	pop	si	;@4B954
	mov	sp, bp	;@4B955
	pop	bp	;@4B957
	retf	2	;@4B958
O114	ends
	end
