	.286p
	locals

G42F06	segment byte public 'CODE'
	db	0F4h, 0, 0BAh, 0, 9Fh, 0, 8Ah, 0, 74h, 0, 5Fh, 0, 18h, 0, 0Eh	;@42F06
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G42F06	ends

O103	segment para public 'CODE'
	assume	cs:O103
L42F20:	push	bp	;@42F20
	mov	bp, sp	;@42F21
	sub	sp, 52h	;@42F23
	push	si	;@42F26
	push	di	;@42F27
	push	word ptr [bp+8]	;@42F28
	push	word ptr [bp+6]	;@42F2B
	xor	ax, ax	;@42F2E
	xor	dx, dx	;@42F30
	push	ax	;@42F32
	push	dx	;@42F33
	push	ax	;@42F34
	push	dx	;@42F35
	push	ax	;@42F36
	push	dx	;@42F37
	push	ds	;@42F38
	mov	ax, 69BAh	;@42F39
	push	ax	;@42F3C
	db	9Ah, 3Bh, 0, 98h, 0	; lcall 0x98, 0x3b	;@42F3D
	test	byte ptr ds:[1782h], 1	;@42F42
	jne	@@1	;@42F47
	push	ds	;@42F49
	mov	ax, 69BAh	;@42F4A
	push	ax	;@42F4D
	push	ds	;@42F4E
	mov	ax, 1F34h	;@42F4F
	push	ax	;@42F52
	db	9Ah, 0Ah, 0, 18h, 1	; lcall 0x118, 0xa	;@42F53
	or	ax, ax	;@42F58
	jne	@@2	;@42F5A
@@1:	mov	di, 1	;@42F5C
	jmp	short @@3	;@42F5F
@@2:	xor	di, di	;@42F61
@@3:	db	9Ah, 0F3h, 0, 28h, 0	; lcall 0x28, 0xf3	;@42F63
	db	9Ah, 11h, 2Eh, 10h, 0	; lcall 0x10, 0x2e11	;@42F68
	cbw	;@42F6D
	mov	word ptr ds:[7A42h], ax	;@42F6E
	mov	ax, 83BAh	;@42F71
	push	ds	;@42F74
	push	ax	;@42F75
	mov	ax, 170Eh	;@42F76
	push	ds	;@42F79
	push	ax	;@42F7A
	mov	cx, 90h	;@42F7B
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@42F7E
	mov	al, byte ptr ds:[1796h]	;@42F83
	or	byte ptr ds:[1732h], al	;@42F86
	db	9Ah, 2, 2Eh, 10h, 0	; lcall 0x10, 0x2e02	;@42F8A
	mov	ah, 0	;@42F8F
	mov	word ptr [bp-2], ax	;@42F91
	push	ds	;@42F94
	mov	ax, 7AAAh	;@42F95
	push	ax	;@42F98
	db	9Ah, 2, 51h, 10h, 0	; lcall 0x10, 0x5102	;@42F99
	mov	si, ax	;@42F9E
	or	si, si	;@42FA0
	jne	@@4	;@42FA2
	jmp	@@15	;@42FA4
@@4:	cmp	word ptr ds:[84A0h], 0	;@42FA7
	je	@@6	;@42FAC
@@5:	mov	ax, 1	;@42FAE
	push	ax	;@42FB1
	db	9Ah, 34h, 0, 58h, 3	; lcall 0x358, 0x34	;@42FB2
	or	ax, ax	;@42FB7
	jne	@@5	;@42FB9
@@6:	cmp	si, 2	;@42FBB
	je	@@7	;@42FBE
	cmp	si, 4	;@42FC0
	jne	@@10	;@42FC3
@@7:	mov	ax, 1	;@42FC5
	push	ax	;@42FC8
	call	dword ptr ds:[82F8h]	;@42FC9
	db	9Ah, 0FEh, 0, 28h, 0	; lcall 0x28, 0xfe	;@42FCD
	cmp	si, 2	;@42FD2
	jne	@@9	;@42FD5
@@8:	mov	si, 2	;@42FD7
	jmp	@@25	;@42FDA
@@9:	mov	si, 3	;@42FDD
	jmp	@@25	;@42FE0
@@10:	mov	ax, 1	;@42FE3
	push	ax	;@42FE6
	call	dword ptr ds:[82F8h]	;@42FE7
	mov	al, 1	;@42FEB
	mov	byte ptr ds:[1735h], al	;@42FED
	mov	byte ptr ds:[1734h], al	;@42FF0
	or	di, di	;@42FF3
	je	@@11	;@42FF5
	push	word ptr [bp+8]	;@42FF7
	push	word ptr [bp+6]	;@42FFA
	db	9Ah, 20h, 0, 0B8h, 2	; lcall 0x2b8, 0x20	;@42FFD
	jmp	short @@12	;@43002
@@11:	push	word ptr [bp+8]	;@43004
	push	word ptr [bp+6]	;@43007
	db	9Ah, 20h, 0, 0F0h, 3	; lcall 0x3f0, 0x20	;@4300A
@@12:	cmp	word ptr ds:[8860h], 0	;@4300F
	jne	@@13	;@43014
	call	dword ptr ds:[831Ch]	;@43016
	push	ss	;@4301A
	lea	ax, [bp-52h]	;@4301B
	push	ax	;@4301E
	push	word ptr ds:[7A62h]	;@4301F
	push	word ptr ds:[8862h]	;@43023
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@43027
@@13:	push	word ptr ds:[8860h]	;@4302C
	call	dword ptr ds:[82F8h]	;@43030
	cmp	word ptr ds:[8860h], 0	;@43034
	je	@@14	;@43039
	jmp	@@8	;@4303B
@@14:	xor	si, si	;@4303D
	push	ss	;@4303F
	lea	ax, [bp-52h]	;@43040
	push	ax	;@43043
	mov	ax, 1	;@43044
	push	ax	;@43047
	xor	ax, ax	;@43048
	push	ax	;@4304A
	db	9Ah, 25h, 0, 68h, 3	; lcall 0x368, 0x25	;@4304B
	jmp	@@25	;@43050
@@15:	cmp	byte ptr ds:[1797h], 0	;@43053
	jne	@@17	;@43058
	mov	ax, 1	;@4305A
	mov	dx, 86A0h	;@4305D
	push	ax	;@43060
	push	dx	;@43061
	db	9Ah, 0, 21h, 10h, 0	; lcall 0x10, 0x2100	;@43062
	cmp	dx, 1	;@43067
	ja	@@17	;@4306A
	jb	@@16	;@4306C
	cmp	ax, 86A0h	;@4306E
	jae	@@17	;@43071
@@16:	mov	ax, 6	;@43073
	push	ax	;@43076
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@43077
	pop	cx	;@4307C
@@17:	db	9Ah, 5Dh, 22h, 10h, 0	; lcall 0x10, 0x225d	;@4307D
	mov	bx, 1	;@43082
	mov	cx, 86A0h	;@43085
	sub	cx, ax	;@43088
	sbb	bx, dx	;@4308A
	mov	word ptr ds:[7A40h], bx	;@4308C
	mov	word ptr ds:[7A3Eh], cx	;@43090
	mov	ax, word ptr ds:[69B6h]	;@43094
	inc	word ptr ds:[69B6h]	;@43097
	or	ax, ax	;@4309B
	jne	@@20	;@4309D
	or	di, di	;@4309F
	je	@@18	;@430A1
	mov	ax, 450h	;@430A3
	push	ax	;@430A6
	mov	ax, 520h	;@430A7
	jmp	short @@19	;@430AA
@@18:	mov	ax, 3E8h	;@430AC
	push	ax	;@430AF
	mov	ax, 518h	;@430B0
@@19:	push	ax	;@430B3
	db	9Ah, 85h, 2Ah, 10h, 0	; lcall 0x10, 0x2a85	;@430B4
@@20:	or	di, di	;@430B9
	je	@@21	;@430BB
	push	word ptr [bp+8]	;@430BD
	push	word ptr [bp+6]	;@430C0
	db	9Ah, 20h, 0, 0B8h, 2	; lcall 0x2b8, 0x20	;@430C3
	jmp	short @@22	;@430C8
@@21:	push	word ptr [bp+8]	;@430CA
	push	word ptr [bp+6]	;@430CD
	db	9Ah, 20h, 0, 0F0h, 3	; lcall 0x3f0, 0x20	;@430D0
@@22:	cmp	word ptr ds:[8860h], 0	;@430D5
	jne	@@23	;@430DA
	call	dword ptr ds:[831Ch]	;@430DC
	push	ss	;@430E0
	lea	ax, [bp-52h]	;@430E1
	push	ax	;@430E4
	push	word ptr ds:[7A62h]	;@430E5
	push	word ptr ds:[8862h]	;@430E9
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@430ED
@@23:	push	word ptr ds:[8860h]	;@430F2
	call	dword ptr ds:[82F8h]	;@430F6
	cmp	word ptr ds:[8860h], 0	;@430FA
	je	@@24	;@430FF
	jmp	@@8	;@43101
@@24:	xor	si, si	;@43104
	cmp	byte ptr ds:[1735h], 0	;@43106
	je	@@25	;@4310B
	push	ss	;@4310D
	lea	ax, [bp-52h]	;@4310E
	push	ax	;@43111
	mov	ax, 1	;@43112
	push	ax	;@43115
	xor	ax, ax	;@43116
	push	ax	;@43118
	db	9Ah, 25h, 0, 68h, 3	; lcall 0x368, 0x25	;@43119
@@25:	mov	word ptr ds:[1504h], 0	;@4311E
	mov	ax, 170Eh	;@43124
	push	ds	;@43127
	push	ax	;@43128
	mov	ax, 83BAh	;@43129
	push	ds	;@4312C
	push	ax	;@4312D
	mov	cx, 90h	;@4312E
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@43131
	mov	word ptr ds:[68E0h], 0	;@43136
	mov	word ptr ds:[79EFh], 0	;@4313C
	mov	al, byte ptr [bp-2]	;@43142
	push	ax	;@43145
	db	9Ah, 0EEh, 2Dh, 10h, 0	; lcall 0x10, 0x2dee	;@43146
	mov	ax, si	;@4314B
	pop	di	;@4314D
	pop	si	;@4314E
	mov	sp, bp	;@4314F
	pop	bp	;@43151
	retf	4	;@43152
	push	bp	;@43155
	mov	bp, sp	;@43156
	push	ds	;@43158
	mov	ax, 7AAAh	;@43159
	push	ax	;@4315C
	push	word ptr [bp+6]	;@4315D
	db	9Ah, 29h, 51h, 10h, 0	; lcall 0x10, 0x5129	;@43160
	pop	bp	;@43165
	retf	2	;@43166
	push	bp	;@43169
	mov	bp, sp	;@4316A
	push	si	;@4316C
	push	di	;@4316D
	db	9Ah, 2Ah, 0, 28h, 5	; lcall 0x528, 0x2a	;@4316E
	cmp	word ptr ds:[1504h], 2	;@43173
	jne	@@26	;@43178
	push	ds	;@4317A
	mov	ax, 616Ch	;@4317B
	push	ax	;@4317E
	push	word ptr ds:[7A62h]	;@4317F
	push	word ptr ds:[68E0h]	;@43183
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@43187
	push	ds	;@4318C
	mov	ax, 616Ch	;@4318D
	push	ax	;@43190
	call	dword ptr ds:[89E8h]	;@43191
	jmp	short @@30	;@43195
@@26:	push	ds	;@43197
	mov	ax, 7A62h	;@43198
	push	ax	;@4319B
	push	word ptr ds:[7A62h]	;@4319C
	push	word ptr ds:[68E0h]	;@431A0
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@431A4
	add	ax, 3	;@431A9
	push	ax	;@431AC
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@431AD
	mov	di, ax	;@431B2
	mov	es, word ptr ds:[7A62h]	;@431B4
	mov	word ptr es:[di], 0	;@431B8
	push	word ptr ds:[7A62h]	;@431BD
	inc	ax	;@431C1
	inc	ax	;@431C2
	push	ax	;@431C3
	push	word ptr ds:[7A62h]	;@431C4
	push	word ptr ds:[68E0h]	;@431C8
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@431CC
	cmp	word ptr ds:[844Ah], 0	;@431D1
	jne	@@27	;@431D6
	mov	word ptr ds:[844Ah], di	;@431D8
	jmp	short @@30	;@431DC
@@27:	mov	si, word ptr ds:[844Ah]	;@431DE
	jmp	short @@29	;@431E2
@@28:	mov	es, word ptr ds:[7A62h]	;@431E4
	mov	si, word ptr es:[si]	;@431E8
@@29:	mov	es, word ptr ds:[7A62h]	;@431EB
	cmp	word ptr es:[si], 0	;@431EF
	jne	@@28	;@431F3
	mov	word ptr es:[si], di	;@431F5
@@30:	pop	di	;@431F8
	pop	si	;@431F9
	pop	bp	;@431FA
	retf	;@431FB
L431FC:	push	bp	;@431FC
	mov	bp, sp	;@431FD
	push	si	;@431FF
	xor	si, si	;@43200
	jmp	short @@2	;@43202
@@1:	mov	bx, si	;@43204
	shl	bx, 1	;@43206
	shl	bx, 1	;@43208
	mov	al, byte ptr [bx+8DCh]	;@4320A
	mov	byte ptr [si+6656h], al	;@4320E
	inc	si	;@43212
@@2:	cmp	si, 3Bh	;@43213
	jle	@@1	;@43216
	pop	si	;@43218
	pop	bp	;@43219
	retf	;@4321A
	push	bp	;@4321B
	mov	bp, sp	;@4321C
	push	si	;@4321E
	xor	si, si	;@4321F
	jmp	short @@4	;@43221
@@3:	mov	bx, si	;@43223
	shl	bx, 1	;@43225
	shl	bx, 1	;@43227
	mov	al, byte ptr [si+6656h]	;@43229
	mov	byte ptr [bx+8DCh], al	;@4322D
	inc	si	;@43231
@@4:	cmp	si, 3Bh	;@43232
	jle	@@3	;@43235
	pop	si	;@43237
	pop	bp	;@43238
	retf	;@43239
	push	bp	;@4323A
	mov	bp, sp	;@4323B
	push	si	;@4323D
	mov	si, word ptr [bp+6]	;@4323E
	les	bx, dword ptr [bp+8]	;@43241
	cmp	byte ptr es:[bx], 49h	;@43244
	je	@@5	;@43248
	cmp	byte ptr es:[bx], 4Ch	;@4324A
	jne	@@7	;@4324E
@@5:	or	si, si	;@43250
	jne	@@8	;@43252
@@6:	mov	ax, 1	;@43254
	jmp	short @@9	;@43257
@@7:	cmp	si, -1	;@43259
	jne	@@8	;@4325C
	jmp	@@6	;@4325E
@@8:	mov	ax, 179Eh	;@43260
	push	ax	;@43263
	push	word ptr [bp+0Ah]	;@43264
	push	word ptr [bp+8]	;@43267
	call	DISPATCH_OPTION_TABLE	;@4326A
@@9:	pop	si	;@4326D
	pop	bp	;@4326E
	retf	6	;@4326F
DISPATCH_OPTION_TABLE:	inc	bp	;@43272
	push	bp	;@43273
	mov	bp, sp	;@43274
	push	si	;@43276
	push	di	;@43277
	mov	si, word ptr [bp+8]	;@43278
	xor	di, di	;@4327B
	jmp	short @@4	;@4327D
@@1:	mov	al, byte ptr [si]	;@4327F
	les	bx, dword ptr [bp+4]	;@43281
	cmp	al, byte ptr es:[bx]	;@43284
	jne	@@3	;@43287
	mov	al, byte ptr [si+1]	;@43289
	cbw	;@4328C
	cmp	ax, word ptr ds:[1504h]	;@4328D
	jl	@@3	;@43291
	push	si	;@43293
	mov	ax, word ptr [bp+4]	;@43294
	inc	ax	;@43297
	push	word ptr [bp+6]	;@43298
	push	ax	;@4329B
	call	word ptr [si+2]	;@4329C
	or	ax, ax	;@4329F
	jne	@@2	;@432A1
	xor	ax, ax	;@432A3
	jmp	short @@5	;@432A5
@@2:	mov	di, 1	;@432A7
@@3:	add	si, 8	;@432AA
@@4:	cmp	word ptr [si+2], 0	;@432AD
	jne	@@1	;@432B1
	mov	ax, di	;@432B3
@@5:	pop	di	;@432B5
	pop	si	;@432B6
	pop	bp	;@432B7
	dec	bp	;@432B8
	ret	6	;@432B9
HANDLE_FLAG_OPTION:	inc	bp	;@432BC
	push	bp	;@432BD
	mov	bp, sp	;@432BE
	dec	sp	;@432C0
	dec	sp	;@432C1
	push	si	;@432C2
	push	di	;@432C3
	mov	si, word ptr [bp+8]	;@432C4
	les	bx, dword ptr [bp+4]	;@432C7
	mov	al, byte ptr es:[bx]	;@432CA
	cbw	;@432CD
	mov	word ptr [bp-2], ax	;@432CE
	mov	cx, 4	;@432D1
	mov	bx, 405h	;@432D4
@@1:	mov	ax, word ptr cs:[bx]	;@432D7
	cmp	ax, word ptr [bp-2]	;@432DA
	je	@@2	;@432DD
	inc	bx	;@432DF
	inc	bx	;@432E0
	loop	@@1	;@432E1
	jmp	short @@4	;@432E3
@@2:	jmp	word ptr cs:[bx+8]	;@432E5
	db	8Bh, 5Ch, 4, 0C6h, 7, 0, 0EBh, 28h, 8Bh, 5Ch, 4, 0C6h, 7, 1, 0EBh	;@432E9
	db	20h, 83h, 3Eh, 4, 15h, 0, 75h, 4
@@3:	xor	ax, ax	;@43300
	jmp	short @@5	;@43302
	db	8Bh, 44h, 4, 2Dh, 0Eh, 17h, 8Bh, 0F8h, 8Bh, 5Ch, 4, 8Ah, 7, 88h	;@43304
	db	85h, 0BAh, 83h, 0EBh, 2
@@4:	jmp	@@3	;@43317
	db	0B8h, 1, 0	;@43319
@@5:	pop	di	;@4331C
	pop	si	;@4331D
	mov	sp, bp	;@4331E
	pop	bp	;@43320
	dec	bp	;@43321
	ret	6	;@43322
	db	0, 0, 2Bh, 0, 2Dh, 0, 2Eh, 0, 0D1h, 3, 0D1h, 3, 0C9h, 3, 0D9h	;@43325
	db	3, 45h, 55h, 8Bh, 0ECh, 56h, 8Bh, 76h, 8, 0C4h, 5Eh, 4, 26h, 8Ah
	db	7, 98h, 0Bh, 0C0h, 74h, 14h, 3Dh, 2Bh, 0, 74h, 0Fh, 3Dh, 2Dh, 0
	db	74h, 2, 0EBh, 10h, 8Bh, 5Ch, 4, 0C6h, 7, 1, 0EBh, 0Ch, 8Bh, 5Ch
	db	4, 0C6h, 7, 0, 0EBh, 4, 33h, 0C0h, 0EBh, 3, 0B8h, 1, 0, '^]M'
	db	0C2h, 6, 0
HANDLE_WARNING_OPTION:	inc	bp	;@43371
	push	bp	;@43372
	mov	bp, sp	;@43373
	sub	sp, 8	;@43375
	push	si	;@43378
	les	bx, dword ptr [bp+4]	;@43379
	mov	al, byte ptr es:[bx]	;@4337C
	mov	byte ptr [bp-7], al	;@4337F
	cmp	byte ptr es:[bx], 2Dh	;@43382
	jne	@@2	;@43386
	mov	word ptr [bp-6], 0	;@43388
@@1:	inc	word ptr [bp+4]	;@4338D
	jmp	short @@6	;@43390
@@2:	les	bx, dword ptr [bp+4]	;@43392
	cmp	byte ptr es:[bx], 2Eh	;@43395
	jne	@@4	;@43399
	cmp	word ptr ds:[1504h], 0	;@4339B
	jne	@@3	;@433A0
	xor	ax, ax	;@433A2
	jmp	@@17	;@433A4
@@3:	jmp	@@1	;@433A7
@@4:	les	bx, dword ptr [bp+4]	;@433A9
	cmp	byte ptr es:[bx], 2Bh	;@433AC
	jne	@@5	;@433B0
	inc	word ptr [bp+4]	;@433B2
@@5:	mov	word ptr [bp-6], 1	;@433B5
@@6:	les	bx, dword ptr [bp+4]	;@433BA
	cmp	byte ptr es:[bx], 0	;@433BD
	jne	@@10	;@433C1
	cmp	byte ptr [bp-7], 2Eh	;@433C3
	jne	@@7	;@433C7
	push	cs	;@433C9
	call	L431FC	;@433CA
	jmp	short @@16	;@433CD
@@7:	xor	si, si	;@433CF
	mov	word ptr [bp-2], ds	;@433D1
	mov	word ptr [bp-4], 8D9h	;@433D4
	jmp	short @@9	;@433D9
@@8:	mov	al, byte ptr [bp-6]	;@433DB
	mov	byte ptr [si+6656h], al	;@433DE
	add	word ptr [bp-4], 4	;@433E2
	inc	si	;@433E6
@@9:	les	bx, dword ptr [bp-4]	;@433E7
	cmp	byte ptr es:[bx], 0	;@433EA
	jne	@@8	;@433EE
	jmp	short @@16	;@433F0
@@10:	xor	si, si	;@433F2
	mov	word ptr [bp-2], ds	;@433F4
	mov	word ptr [bp-4], 8D9h	;@433F7
	jmp	short @@15	;@433FC
@@11:	les	bx, dword ptr [bp+4]	;@433FE
	mov	al, byte ptr es:[bx]	;@43401
	les	bx, dword ptr [bp-4]	;@43404
	cmp	al, byte ptr es:[bx]	;@43407
	jne	@@14	;@4340A
	les	bx, dword ptr [bp+4]	;@4340C
	mov	al, byte ptr es:[bx+1]	;@4340F
	les	bx, dword ptr [bp-4]	;@43413
	cmp	al, byte ptr es:[bx+1]	;@43416
	jne	@@14	;@4341A
	les	bx, dword ptr [bp+4]	;@4341C
	mov	al, byte ptr es:[bx+2]	;@4341F
	les	bx, dword ptr [bp-4]	;@43423
	cmp	al, byte ptr es:[bx+2]	;@43426
	jne	@@14	;@4342A
	cmp	byte ptr [bp-7], 2Eh	;@4342C
	jne	@@12	;@43430
	mov	al, byte ptr es:[bx+3]	;@43432
	jmp	short @@13	;@43436
@@12:	mov	al, byte ptr [bp-6]	;@43438
@@13:	mov	byte ptr [si+6656h], al	;@4343B
@@14:	add	word ptr [bp-4], 4	;@4343F
	inc	si	;@43443
@@15:	les	bx, dword ptr [bp-4]	;@43444
	cmp	byte ptr es:[bx], 0	;@43447
	jne	@@11	;@4344B
@@16:	mov	ax, 1	;@4344D
@@17:	pop	si	;@43450
	mov	sp, bp	;@43451
	pop	bp	;@43453
	dec	bp	;@43454
	ret	6	;@43455
RESTORE_OPTION_DEFAULT:	inc	bp	;@43458
	push	bp	;@43459
	mov	bp, sp	;@4345A
	push	si	;@4345C
	push	di	;@4345D
	mov	si, word ptr [bp+8]	;@4345E
	cmp	word ptr ds:[1504h], 0	;@43461
	jne	@@1	;@43466
	xor	ax, ax	;@43468
	jmp	short @@2	;@4346A
@@1:	mov	ax, word ptr [si+4]	;@4346C
	sub	ax, 170Eh	;@4346F
	mov	di, ax	;@43472
	mov	bx, word ptr [si+4]	;@43474
	mov	al, byte ptr [bx]	;@43477
	mov	byte ptr [di-7C46h], al	;@43479
	mov	ax, 1	;@4347D
@@2:	pop	di	;@43480
	pop	si	;@43481
	pop	bp	;@43482
	dec	bp	;@43483
	ret	6	;@43484
HANDLE_SUBTABLE_OPTION:	inc	bp	;@43487
	push	bp	;@43488
	mov	bp, sp	;@43489
	push	si	;@4348B
	mov	si, word ptr [bp+8]	;@4348C
	push	word ptr [si+4]	;@4348F
	push	word ptr [bp+6]	;@43492
	push	word ptr [bp+4]	;@43495
	call	DISPATCH_OPTION_TABLE	;@43498
	pop	si	;@4349B
	pop	bp	;@4349C
	dec	bp	;@4349D
	ret	6	;@4349E
SET_OPTION_VALUE:	inc	bp	;@434A1
	push	bp	;@434A2
	mov	bp, sp	;@434A3
	push	si	;@434A5
	mov	si, word ptr [bp+8]	;@434A6
	mov	al, byte ptr [si+6]	;@434A9
	mov	bx, word ptr [si+4]	;@434AC
	mov	byte ptr [bx], al	;@434AF
	mov	ax, 1	;@434B1
	pop	si	;@434B4
	pop	bp	;@434B5
	dec	bp	;@434B6
	ret	6	;@434B7
IGNORE_OPTION:	inc	bp	;@434BA
	push	bp	;@434BB
	mov	bp, sp	;@434BC
	mov	ax, 1	;@434BE
	pop	bp	;@434C1
	dec	bp	;@434C2
	ret	6	;@434C3
SET_STRING_OPTION:	inc	bp	;@434C6
	push	bp	;@434C7
	mov	bp, sp	;@434C8
	sub	sp, 4	;@434CA
	push	si	;@434CD
	mov	si, word ptr [bp+8]	;@434CE
	push	word ptr [bp+6]	;@434D1
	push	word ptr [bp+4]	;@434D4
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@434D7
	inc	ax	;@434DC
	push	ax	;@434DD
	db	9Ah, 0Fh, 1, 28h, 0	; lcall 0x28, 0x10f	;@434DE
	mov	word ptr [bp-2], dx	;@434E3
	mov	word ptr [bp-4], ax	;@434E6
	push	word ptr [bp-2]	;@434E9
	push	word ptr [bp-4]	;@434EC
	push	word ptr [bp+6]	;@434EF
	push	word ptr [bp+4]	;@434F2
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@434F5
	mov	bx, word ptr [si+4]	;@434FA
	mov	ax, word ptr [bp-2]	;@434FD
	mov	dx, word ptr [bp-4]	;@43500
	mov	word ptr [bx+2], ax	;@43503
	mov	word ptr [bx], dx	;@43506
	mov	ax, 1	;@43508
	pop	si	;@4350B
	mov	sp, bp	;@4350C
	pop	bp	;@4350E
	dec	bp	;@4350F
	ret	6	;@43510
SET_BYTE_NUMBER_OPTION:	inc	bp	;@43513
	push	bp	;@43514
	mov	bp, sp	;@43515
	dec	sp	;@43517
	dec	sp	;@43518
	push	si	;@43519
	mov	si, word ptr [bp+8]	;@4351A
	les	bx, dword ptr [bp+4]	;@4351D
	mov	al, byte ptr es:[bx]	;@43520
	cbw	;@43523
	mov	bx, ax	;@43524
	mov	al, byte ptr [bx+5BA1h]	;@43526
	cbw	;@4352A
	test	ax, 2	;@4352B
	jne	@@2	;@4352E
@@1:	xor	ax, ax	;@43530
	jmp	short @@4	;@43532
@@2:	push	word ptr [bp+6]	;@43534
	push	word ptr [bp+4]	;@43537
	db	9Ah, 0Bh, 0, 78h, 0	; lcall 0x78, 0xb	;@4353A
	mov	word ptr [bp-2], ax	;@4353F
	mov	ax, word ptr [si+6]	;@43542
	cmp	ax, word ptr [bp-2]	;@43545
	jae	@@3	;@43548
	jmp	@@1	;@4354A
@@3:	push	word ptr [bp+6]	;@4354C
	push	word ptr [bp+4]	;@4354F
	db	9Ah, 0Bh, 0, 78h, 0	; lcall 0x78, 0xb	;@43552
	mov	bx, word ptr [si+4]	;@43557
	mov	byte ptr [bx], al	;@4355A
	mov	ax, 1	;@4355C
@@4:	pop	si	;@4355F
	mov	sp, bp	;@43560
	pop	bp	;@43562
	dec	bp	;@43563
	ret	6	;@43564
SET_INT_NUMBER_OPTION:	inc	bp	;@43567
	push	bp	;@43568
	mov	bp, sp	;@43569
	dec	sp	;@4356B
	dec	sp	;@4356C
	push	si	;@4356D
	mov	si, word ptr [bp+8]	;@4356E
	les	bx, dword ptr [bp+4]	;@43571
	mov	al, byte ptr es:[bx]	;@43574
	cbw	;@43577
	mov	bx, ax	;@43578
	mov	al, byte ptr [bx+5BA1h]	;@4357A
	cbw	;@4357E
	test	ax, 2	;@4357F
	jne	@@2	;@43582
@@1:	xor	ax, ax	;@43584
	jmp	short @@4	;@43586
@@2:	push	word ptr [bp+6]	;@43588
	push	word ptr [bp+4]	;@4358B
	db	9Ah, 0Bh, 0, 78h, 0	; lcall 0x78, 0xb	;@4358E
	mov	word ptr [bp-2], ax	;@43593
	mov	ax, word ptr [si+6]	;@43596
	cmp	ax, word ptr [bp-2]	;@43599
	jae	@@3	;@4359C
	jmp	@@1	;@4359E
@@3:	push	word ptr [bp+6]	;@435A0
	push	word ptr [bp+4]	;@435A3
	db	9Ah, 0Bh, 0, 78h, 0	; lcall 0x78, 0xb	;@435A6
	mov	bx, word ptr [si+4]	;@435AB
	mov	word ptr [bx], ax	;@435AE
	mov	ax, 1	;@435B0
@@4:	pop	si	;@435B3
	mov	sp, bp	;@435B4
	pop	bp	;@435B6
	dec	bp	;@435B7
	ret	6	;@435B8
ADD_NAME_LIST_OPTION:	inc	bp	;@435BB
	push	bp	;@435BC
	mov	bp, sp	;@435BD
	sub	sp, 4	;@435BF
	les	bx, dword ptr [bp+4]	;@435C2
	cmp	byte ptr es:[bx], 2Dh	;@435C5
	jne	@@1	;@435C9
	cmp	byte ptr es:[bx+1], 0	;@435CB
	jne	@@1	;@435D0
	mov	word ptr ds:[2476h], 0	;@435D2
	mov	word ptr ds:[2474h], 0	;@435D8
	jmp	short @@4	;@435DE
@@1:	push	word ptr [bp+6]	;@435E0
	push	word ptr [bp+4]	;@435E3
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@435E6
	add	ax, 5	;@435EB
	push	ax	;@435EE
	db	9Ah, 0Fh, 1, 28h, 0	; lcall 0x28, 0x10f	;@435EF
	mov	word ptr [bp-2], dx	;@435F4
	mov	word ptr [bp-4], ax	;@435F7
	mov	ax, word ptr ds:[2474h]	;@435FA
	or	ax, word ptr ds:[2476h]	;@435FD
	je	@@2	;@43601
	les	bx, dword ptr ds:[2478h]	;@43603
	mov	ax, word ptr [bp-2]	;@43607
	mov	dx, word ptr [bp-4]	;@4360A
	mov	word ptr es:[bx+2], ax	;@4360D
	mov	word ptr es:[bx], dx	;@43611
	jmp	short @@3	;@43614
@@2:	mov	ax, word ptr [bp-2]	;@43616
	mov	dx, word ptr [bp-4]	;@43619
	mov	word ptr ds:[2476h], ax	;@4361C
	mov	word ptr ds:[2474h], dx	;@4361F
@@3:	mov	ax, word ptr [bp-2]	;@43623
	mov	dx, word ptr [bp-4]	;@43626
	mov	word ptr ds:[247Ah], ax	;@43629
	mov	word ptr ds:[2478h], dx	;@4362C
	les	bx, dword ptr [bp-4]	;@43630
	mov	word ptr es:[bx+2], 0	;@43633
	mov	word ptr es:[bx], 0	;@43639
	mov	ax, word ptr [bp-4]	;@4363E
	add	ax, 4	;@43641
	push	word ptr [bp-2]	;@43644
	push	ax	;@43647
	push	word ptr [bp+6]	;@43648
	push	word ptr [bp+4]	;@4364B
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@4364E
@@4:	mov	ax, 1	;@43653
	mov	sp, bp	;@43656
	pop	bp	;@43658
	dec	bp	;@43659
	ret	6	;@4365A
HANDLE_CPP_EXT_OPTION:	inc	bp	;@4365D
	push	bp	;@4365E
	mov	bp, sp	;@4365F
	push	si	;@43661
	mov	byte ptr ds:[1782h], 1	;@43662
	push	ds	;@43667
	mov	ax, 1519h	;@43668
	push	ax	;@4366B
	push	ds	;@4366C
	mov	ax, 1F34h	;@4366D
	push	ax	;@43670
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@43671
	les	bx, dword ptr [bp+4]	;@43676
	cmp	byte ptr es:[bx], 0	;@43679
	jne	@@1	;@4367D
	jmp	short @@8	;@4367F
@@1:	les	bx, dword ptr [bp+4]	;@43681
	cmp	byte ptr es:[bx], 2Dh	;@43684
	jne	@@2	;@43688
	mov	byte ptr ds:[1782h], 0	;@4368A
	inc	word ptr [bp+4]	;@4368F
	les	bx, dword ptr [bp+4]	;@43692
	cmp	byte ptr es:[bx], 0	;@43695
	jne	@@2	;@43699
	jmp	short @@8	;@4369B
@@2:	les	bx, dword ptr [bp+4]	;@4369D
	cmp	byte ptr es:[bx], 2Eh	;@436A0
	jne	@@3	;@436A4
	inc	word ptr [bp+4]	;@436A6
@@3:	mov	si, 151Ah	;@436A9
	jmp	short @@6	;@436AC
@@4:	cmp	si, 151Dh	;@436AE
	jae	@@5	;@436B2
	les	bx, dword ptr [bp+4]	;@436B4
	mov	al, byte ptr es:[bx]	;@436B7
	mov	byte ptr [si], al	;@436BA
	inc	si	;@436BC
@@5:	inc	word ptr [bp+4]	;@436BD
@@6:	les	bx, dword ptr [bp+4]	;@436C0
	cmp	byte ptr es:[bx], 0	;@436C3
	jne	@@4	;@436C7
	mov	ax, ds	;@436C9
	mov	dx, ds	;@436CB
	cmp	ax, dx	;@436CD
	jne	@@7	;@436CF
	cmp	si, 151Ah	;@436D1
	jne	@@7	;@436D5
	dec	si	;@436D7
@@7:	mov	byte ptr [si], 0	;@436D8
@@8:	mov	ax, 1	;@436DB
	pop	si	;@436DE
	pop	bp	;@436DF
	dec	bp	;@436E0
	ret	6	;@436E1
BCC_SET_OPTION_LIBRARY:	inc	bp	;@436E4
	push	bp	;@436E5
	mov	bp, sp	;@436E6
	dec	sp	;@436E8
	dec	sp	;@436E9
	push	si	;@436EA
	les	bx, dword ptr [bp+4]	;@436EB
	cmp	byte ptr es:[bx], 2Dh	;@436EE
	je	@@1	;@436F2
	jmp	@@17	;@436F4
@@1:	cmp	byte ptr es:[bx+1], 0	;@436F7
	je	@@2	;@436FC
	jmp	@@17	;@436FE
@@2:	push	ds	;@43701
	mov	ax, 24E4h	;@43702
	push	ax	;@43705
	xor	ax, ax	;@43706
	push	ax	;@43708
	mov	ax, 3Eh	;@43709
	push	ax	;@4370C
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@4370D
	push	ds	;@43712
	mov	ax, 84C0h	;@43713
	push	ax	;@43716
	xor	ax, ax	;@43717
	push	ax	;@43719
	mov	ax, 1Ah	;@4371A
	push	ax	;@4371D
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@4371E
	push	ds	;@43723
	mov	ax, 84DAh	;@43724
	push	ax	;@43727
	xor	ax, ax	;@43728
	push	ax	;@4372A
	mov	ax, 1Ah	;@4372B
	push	ax	;@4372E
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@4372F
	jmp	@@18	;@43734
@@3:	mov	word ptr [bp-2], 1	;@43737
	les	bx, dword ptr [bp+4]	;@4373C
	cmp	byte ptr es:[bx], 2Dh	;@4373F
	jne	@@4	;@43743
	mov	word ptr [bp-2], 0	;@43745
	inc	word ptr [bp+4]	;@4374A
@@4:	les	bx, dword ptr [bp+4]	;@4374D
	mov	al, byte ptr es:[bx]	;@43750
	cbw	;@43753
	mov	bx, ax	;@43754
	mov	al, byte ptr [bx+5BA1h]	;@43756
	cbw	;@4375A
	test	ax, 0Eh	;@4375B
	jne	@@5	;@4375E
	xor	ax, ax	;@43760
	jmp	@@19	;@43762
@@5:	les	bx, dword ptr [bp+4]	;@43765
	mov	al, byte ptr es:[bx]	;@43768
	cbw	;@4376B
	mov	bx, ax	;@4376C
	test	byte ptr [bx+5BA1h], 0Ch	;@4376E
	jne	@@6	;@43773
	jmp	@@13	;@43775
@@6:	mov	bx, word ptr [bp+4]	;@43778
	cmp	byte ptr es:[bx], 79h	;@4377B
	jne	@@8	;@4377F
	inc	word ptr [bp+4]	;@43781
	les	bx, dword ptr [bp+4]	;@43784
	mov	al, byte ptr es:[bx]	;@43787
	cbw	;@4378A
	mov	bx, ax	;@4378B
	test	byte ptr [bx+5BA1h], 0Ch	;@4378D
	je	@@7	;@43792
	mov	bx, word ptr [bp+4]	;@43794
	mov	al, byte ptr es:[bx]	;@43797
	cbw	;@4379A
	push	ax	;@4379B
	db	9Ah, 0Fh, 0, 28h, 1	; lcall 0x128, 0xf	;@4379C
	mov	dl, byte ptr [bp-2]	;@437A1
	mov	bx, ax	;@437A4
	mov	byte ptr [bx-7BA1h], dl	;@437A6
	jmp	@@16	;@437AA
@@7:	jmp	@@16	;@437AD
@@8:	les	bx, dword ptr [bp+4]	;@437B0
	cmp	byte ptr es:[bx], 54h	;@437B3
	jne	@@10	;@437B7
	inc	word ptr [bp+4]	;@437B9
	les	bx, dword ptr [bp+4]	;@437BC
	mov	al, byte ptr es:[bx]	;@437BF
	cbw	;@437C2
	mov	bx, ax	;@437C3
	test	byte ptr [bx+5BA1h], 0Ch	;@437C5
	je	@@9	;@437CA
	mov	bx, word ptr [bp+4]	;@437CC
	mov	al, byte ptr es:[bx]	;@437CF
	cbw	;@437D2
	push	ax	;@437D3
	db	9Ah, 0Fh, 0, 28h, 1	; lcall 0x128, 0xf	;@437D4
	mov	dl, byte ptr [bp-2]	;@437D9
	mov	bx, ax	;@437DC
	mov	byte ptr [bx-7B87h], dl	;@437DE
@@9:	jmp	short @@16	;@437E2
@@10:	les	bx, dword ptr [bp+4]	;@437E4
	mov	al, byte ptr es:[bx]	;@437E7
	cbw	;@437EA
	mov	bx, ax	;@437EB
	test	byte ptr [bx+5BA1h], 8	;@437ED
	je	@@11	;@437F2
	mov	ax, 61h	;@437F4
	jmp	short @@12	;@437F7
@@11:	mov	ax, 27h	;@437F9
@@12:	les	bx, dword ptr [bp+4]	;@437FC
	push	ax	;@437FF
	mov	al, byte ptr es:[bx]	;@43800
	cbw	;@43803
	pop	dx	;@43804
	sub	ax, dx	;@43805
	jmp	short @@14	;@43807
@@13:	les	bx, dword ptr [bp+4]	;@43809
	mov	al, byte ptr es:[bx]	;@4380C
	cbw	;@4380F
	add	ax, 4	;@43810
@@14:	mov	si, ax	;@43813
	mov	al, byte ptr [bp-2]	;@43815
	mov	byte ptr [si+24E4h], al	;@43818
	cmp	byte ptr ds:[24F0h], 0	;@4381C
	jne	@@15	;@43821
	cmp	byte ptr ds:[24F6h], 0	;@43823
	je	@@16	;@43828
@@15:	mov	byte ptr ds:[24FBh], 0	;@4382A
@@16:	inc	word ptr [bp+4]	;@4382F
@@17:	les	bx, dword ptr [bp+4]	;@43832
	cmp	byte ptr es:[bx], 0	;@43835
	je	@@18	;@43839
	jmp	@@3	;@4383B
@@18:	mov	ax, 1	;@4383E
@@19:	pop	si	;@43841
	mov	sp, bp	;@43842
	pop	bp	;@43844
	dec	bp	;@43845
	ret	6	;@43846
DEFINE_MACROS_OPTION:	inc	bp	;@43849
	push	bp	;@4384A
	mov	bp, sp	;@4384B
	sub	sp, 0Ch	;@4384D
	mov	ax, word ptr [bp+6]	;@43850
	mov	dx, word ptr [bp+4]	;@43853
	mov	word ptr [bp-0Ah], ax	;@43856
	mov	word ptr [bp-0Ch], dx	;@43859
	jmp	@@10	;@4385C
@@1:	les	bx, dword ptr [bp-0Ch]	;@4385F
	cmp	byte ptr es:[bx], 3Bh	;@43862
	jne	@@2	;@43866
	mov	byte ptr es:[bx], 0	;@43868
	inc	word ptr [bp-0Ch]	;@4386C
	jmp	short @@5	;@4386F
@@2:	les	bx, dword ptr [bp-0Ch]	;@43871
	cmp	byte ptr es:[bx], 5Ch	;@43874
	jne	@@3	;@43878
	cmp	byte ptr es:[bx+1], 0	;@4387A
	je	@@3	;@4387F
	add	word ptr [bp-0Ch], 2	;@43881
	jmp	short @@4	;@43885
@@3:	inc	word ptr [bp-0Ch]	;@43887
@@4:	les	bx, dword ptr [bp-0Ch]	;@4388A
	cmp	byte ptr es:[bx], 0	;@4388D
	jne	@@1	;@43891
@@5:	mov	word ptr [bp-6], ds	;@43893
	mov	word ptr [bp-8], 1D20h	;@43896
	mov	ax, word ptr [bp+6]	;@4389B
	mov	dx, word ptr [bp+4]	;@4389E
	mov	word ptr [bp-2], ax	;@438A1
	mov	word ptr [bp-4], dx	;@438A4
	jmp	short @@8	;@438A7
@@6:	les	bx, dword ptr [bp+4]	;@438A9
	cmp	byte ptr es:[bx], 3Dh	;@438AC
	jne	@@7	;@438B0
	mov	byte ptr es:[bx], 0	;@438B2
	inc	word ptr [bp+4]	;@438B6
	mov	ax, word ptr [bp+6]	;@438B9
	mov	dx, word ptr [bp+4]	;@438BC
	mov	word ptr [bp-6], ax	;@438BF
	mov	word ptr [bp-8], dx	;@438C2
	jmp	short @@9	;@438C5
@@7:	inc	word ptr [bp+4]	;@438C7
@@8:	les	bx, dword ptr [bp+4]	;@438CA
	cmp	byte ptr es:[bx], 0	;@438CD
	jne	@@6	;@438D1
@@9:	push	word ptr [bp-2]	;@438D3
	push	word ptr [bp-4]	;@438D6
	push	word ptr [bp-6]	;@438D9
	push	word ptr [bp-8]	;@438DC
	nop	;@438DF
	push	cs	;@438E0
	call	L439F6	;@438E1
	mov	ax, word ptr [bp-0Ah]	;@438E4
	mov	dx, word ptr [bp-0Ch]	;@438E7
	mov	word ptr [bp+6], ax	;@438EA
	mov	word ptr [bp+4], dx	;@438ED
@@10:	les	bx, dword ptr [bp-0Ch]	;@438F0
	cmp	byte ptr es:[bx], 0	;@438F3
	je	@@11	;@438F7
	jmp	@@1	;@438F9
@@11:	mov	ax, 1	;@438FC
	mov	sp, bp	;@438FF
	pop	bp	;@43901
	dec	bp	;@43902
	ret	6	;@43903
UNDEFINE_MACRO_OPTION:	inc	bp	;@43906
	push	bp	;@43907
	mov	bp, sp	;@43908
	push	word ptr [bp+6]	;@4390A
	push	word ptr [bp+4]	;@4390D
	nop	;@43910
	push	cs	;@43911
	call	L43B7D	;@43912
	mov	ax, 1	;@43915
	pop	bp	;@43918
	dec	bp	;@43919
	ret	6	;@4391A
BCC_SET_OPTION_INCLUDE:	inc	bp	;@4391D
	push	bp	;@4391E
	mov	bp, sp	;@4391F
	push	word ptr [bp+6]	;@43921
	push	word ptr [bp+4]	;@43924
	push	ds	;@43927
	mov	ax, 8394h	;@43928
	push	ax	;@4392B
	call	BCC_ADD_PATHS	;@4392C
	mov	word ptr ds:[1778h], ds	;@4392F
	mov	word ptr ds:[1776h], 1DF5h	;@43933
	mov	ax, 1	;@43939
	pop	bp	;@4393C
	dec	bp	;@4393D
	ret	6	;@4393E
BCC_SET_OPTION_LIBRARY_PATH:	inc	bp	;@43941
	push	bp	;@43942
	mov	bp, sp	;@43943
	push	word ptr [bp+6]	;@43945
	push	word ptr [bp+4]	;@43948
	push	ds	;@4394B
	mov	ax, 7A5Eh	;@4394C
	push	ax	;@4394F
	call	BCC_ADD_PATHS	;@43950
	mov	ax, 1	;@43953
	pop	bp	;@43956
	dec	bp	;@43957
	ret	6	;@43958
BCC_ADD_PATHS:	inc	bp	;@4395B
	push	bp	;@4395C
	mov	bp, sp	;@4395D
	sub	sp, 8	;@4395F
	mov	ax, word ptr [bp+0Ah]	;@43962
	mov	dx, word ptr [bp+8]	;@43965
	mov	word ptr [bp-6], ax	;@43968
	mov	word ptr [bp-8], dx	;@4396B
	jmp	short @@5	;@4396E
@@1:	inc	word ptr [bp-8]	;@43970
@@2:	les	bx, dword ptr [bp-8]	;@43973
	cmp	byte ptr es:[bx], 0	;@43976
	je	@@3	;@4397A
	cmp	byte ptr es:[bx], 3Bh	;@4397C
	jne	@@1	;@43980
@@3:	les	bx, dword ptr [bp-8]	;@43982
	cmp	byte ptr es:[bx], 0	;@43985
	je	@@4	;@43989
	mov	byte ptr es:[bx], 0	;@4398B
	inc	word ptr [bp-8]	;@4398F
@@4:	mov	ax, 0Ah	;@43992
	push	ax	;@43995
	db	9Ah, 0Fh, 1, 28h, 0	; lcall 0x28, 0x10f	;@43996
	mov	word ptr [bp-2], dx	;@4399B
	mov	word ptr [bp-4], ax	;@4399E
	push	word ptr [bp+0Ah]	;@439A1
	push	word ptr [bp+8]	;@439A4
	call	BCC_COPY_PATH	;@439A7
	les	bx, dword ptr [bp-4]	;@439AA
	mov	word ptr es:[bx+8], dx	;@439AD
	mov	word ptr es:[bx+6], ax	;@439B1
	les	bx, dword ptr [bp+4]	;@439B5
	mov	ax, word ptr es:[bx+2]	;@439B8
	mov	dx, word ptr es:[bx]	;@439BC
	les	bx, dword ptr [bp-4]	;@439BF
	mov	word ptr es:[bx+4], ax	;@439C2
	mov	word ptr es:[bx+2], dx	;@439C6
	les	bx, dword ptr [bp+4]	;@439CA
	mov	ax, word ptr [bp-2]	;@439CD
	mov	dx, word ptr [bp-4]	;@439D0
	mov	word ptr es:[bx+2], ax	;@439D3
	mov	word ptr es:[bx], dx	;@439D7
	mov	ax, word ptr [bp-6]	;@439DA
	mov	dx, word ptr [bp-8]	;@439DD
	mov	word ptr [bp+0Ah], ax	;@439E0
	mov	word ptr [bp+8], dx	;@439E3
@@5:	les	bx, dword ptr [bp+8]	;@439E6
	cmp	byte ptr es:[bx], 0	;@439E9
	jne	@@2	;@439ED
	mov	sp, bp	;@439EF
	pop	bp	;@439F1
	dec	bp	;@439F2
	ret	8	;@439F3
L439F6:	push	bp	;@439F6
	mov	bp, sp	;@439F7
	sub	sp, 0Ch	;@439F9
	mov	ax, word ptr ds:[8392h]	;@439FC
	mov	dx, word ptr ds:[8390h]	;@439FF
	jmp	@@6	;@43A03
@@1:	push	word ptr [bp+0Ch]	;@43A06
	push	word ptr [bp+0Ah]	;@43A09
	mov	ax, word ptr [bp-4]	;@43A0C
	add	ax, 4	;@43A0F
	push	word ptr [bp-2]	;@43A12
	push	ax	;@43A15
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@43A16
	or	ax, ax	;@43A1B
	jne	@@5	;@43A1D
	mov	ax, word ptr [bp-2]	;@43A1F
	mov	dx, word ptr [bp-4]	;@43A22
	add	dx, 4	;@43A25
	mov	word ptr [bp-6], ax	;@43A28
	mov	word ptr [bp-8], dx	;@43A2B
	push	word ptr [bp-6]	;@43A2E
	push	word ptr [bp-8]	;@43A31
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@43A34
	inc	ax	;@43A39
	add	word ptr [bp-8], ax	;@43A3A
	mov	ax, word ptr [bp+8]	;@43A3D
	mov	dx, word ptr [bp+6]	;@43A40
	mov	word ptr [bp-0Ah], ax	;@43A43
	mov	word ptr [bp-0Ch], dx	;@43A46
	jmp	short @@3	;@43A49
@@2:	inc	word ptr [bp-8]	;@43A4B
	inc	word ptr [bp-0Ch]	;@43A4E
@@3:	les	bx, dword ptr [bp-8]	;@43A51
	mov	al, byte ptr es:[bx]	;@43A54
	les	bx, dword ptr [bp-0Ch]	;@43A57
	cmp	al, byte ptr es:[bx]	;@43A5A
	je	@@2	;@43A5D
	les	bx, dword ptr [bp-8]	;@43A5F
	cmp	byte ptr es:[bx], 0FBh	;@43A62
	jne	@@4	;@43A66
	cmp	byte ptr es:[bx+1], 0	;@43A68
	jne	@@4	;@43A6D
	les	bx, dword ptr [bp-0Ch]	;@43A6F
	cmp	byte ptr es:[bx], 0	;@43A72
	jne	@@4	;@43A76
	jmp	@@10	;@43A78
@@4:	push	word ptr [bp+0Ch]	;@43A7B
	push	word ptr [bp+0Ah]	;@43A7E
	mov	ax, 16Dh	;@43A81
	push	ax	;@43A84
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@43A85
	add	sp, 6	;@43A8A
	jmp	@@10	;@43A8D
@@5:	les	bx, dword ptr [bp-4]	;@43A90
	mov	ax, word ptr es:[bx+2]	;@43A93
	mov	dx, word ptr es:[bx]	;@43A97
@@6:	mov	word ptr [bp-2], ax	;@43A9A
	mov	word ptr [bp-4], dx	;@43A9D
	mov	ax, word ptr [bp-4]	;@43AA0
	or	ax, word ptr [bp-2]	;@43AA3
	je	@@7	;@43AA6
	jmp	@@1	;@43AA8
@@7:	push	word ptr [bp+0Ch]	;@43AAB
	push	word ptr [bp+0Ah]	;@43AAE
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@43AB1
	push	ax	;@43AB6
	push	word ptr [bp+8]	;@43AB7
	push	word ptr [bp+6]	;@43ABA
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@43ABD
	pop	dx	;@43AC2
	add	dx, ax	;@43AC3
	add	dx, 7	;@43AC5
	push	dx	;@43AC8
	db	9Ah, 0Fh, 1, 28h, 0	; lcall 0x28, 0x10f	;@43AC9
	mov	word ptr [bp-2], dx	;@43ACE
	mov	word ptr [bp-4], ax	;@43AD1
	mov	ax, word ptr [bp-2]	;@43AD4
	mov	dx, word ptr [bp-4]	;@43AD7
	add	dx, 4	;@43ADA
	mov	word ptr [bp-6], ax	;@43ADD
	mov	word ptr [bp-8], dx	;@43AE0
	push	word ptr [bp-6]	;@43AE3
	push	word ptr [bp-8]	;@43AE6
	push	word ptr [bp+0Ch]	;@43AE9
	push	word ptr [bp+0Ah]	;@43AEC
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@43AEF
	push	word ptr [bp-6]	;@43AF4
	push	word ptr [bp-8]	;@43AF7
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@43AFA
	inc	ax	;@43AFF
	add	word ptr [bp-8], ax	;@43B00
	push	word ptr [bp-6]	;@43B03
	push	word ptr [bp-8]	;@43B06
	push	word ptr [bp+8]	;@43B09
	push	word ptr [bp+6]	;@43B0C
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@43B0F
	push	word ptr [bp-6]	;@43B14
	push	word ptr [bp-8]	;@43B17
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@43B1A
	add	word ptr [bp-8], ax	;@43B1F
	les	bx, dword ptr [bp-8]	;@43B22
	mov	byte ptr es:[bx], 0FBh	;@43B25
	inc	word ptr [bp-8]	;@43B29
	les	bx, dword ptr [bp-8]	;@43B2C
	mov	byte ptr es:[bx], 0	;@43B2F
	mov	ax, word ptr ds:[8390h]	;@43B33
	or	ax, word ptr ds:[8392h]	;@43B36
	je	@@8	;@43B3A
	les	bx, dword ptr ds:[838Ch]	;@43B3C
	mov	ax, word ptr [bp-2]	;@43B40
	mov	dx, word ptr [bp-4]	;@43B43
	mov	word ptr es:[bx+2], ax	;@43B46
	mov	word ptr es:[bx], dx	;@43B4A
	jmp	short @@9	;@43B4D
@@8:	mov	ax, word ptr [bp-2]	;@43B4F
	mov	dx, word ptr [bp-4]	;@43B52
	mov	word ptr ds:[8392h], ax	;@43B55
	mov	word ptr ds:[8390h], dx	;@43B58
@@9:	mov	ax, word ptr [bp-2]	;@43B5C
	mov	dx, word ptr [bp-4]	;@43B5F
	mov	word ptr ds:[838Eh], ax	;@43B62
	mov	word ptr ds:[838Ch], dx	;@43B65
	les	bx, dword ptr [bp-4]	;@43B69
	mov	word ptr es:[bx+2], 0	;@43B6C
	mov	word ptr es:[bx], 0	;@43B72
@@10:	mov	sp, bp	;@43B77
	pop	bp	;@43B79
	retf	8	;@43B7A
L43B7D:	push	bp	;@43B7D
	mov	bp, sp	;@43B7E
	sub	sp, 8	;@43B80
	mov	word ptr [bp-6], 0	;@43B83
	mov	word ptr [bp-8], 0	;@43B88
	mov	ax, word ptr ds:[8392h]	;@43B8D
	mov	dx, word ptr ds:[8390h]	;@43B90
	jmp	short @@4	;@43B94
@@1:	push	word ptr [bp+8]	;@43B96
	push	word ptr [bp+6]	;@43B99
	mov	ax, word ptr [bp-4]	;@43B9C
	add	ax, 4	;@43B9F
	push	word ptr [bp-2]	;@43BA2
	push	ax	;@43BA5
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@43BA6
	or	ax, ax	;@43BAB
	jne	@@3	;@43BAD
	mov	ax, word ptr [bp-8]	;@43BAF
	or	ax, word ptr [bp-6]	;@43BB2
	je	@@2	;@43BB5
	les	bx, dword ptr [bp-4]	;@43BB7
	mov	ax, word ptr es:[bx+2]	;@43BBA
	mov	dx, word ptr es:[bx]	;@43BBE
	les	bx, dword ptr [bp-8]	;@43BC1
	mov	word ptr es:[bx+2], ax	;@43BC4
	mov	word ptr es:[bx], dx	;@43BC8
	jmp	short @@5	;@43BCB
@@2:	les	bx, dword ptr [bp-4]	;@43BCD
	mov	ax, word ptr es:[bx+2]	;@43BD0
	mov	dx, word ptr es:[bx]	;@43BD4
	mov	word ptr ds:[8392h], ax	;@43BD7
	mov	word ptr ds:[8390h], dx	;@43BDA
	jmp	short @@5	;@43BDE
@@3:	mov	ax, word ptr [bp-2]	;@43BE0
	mov	dx, word ptr [bp-4]	;@43BE3
	mov	word ptr [bp-6], ax	;@43BE6
	mov	word ptr [bp-8], dx	;@43BE9
	les	bx, dword ptr [bp-4]	;@43BEC
	mov	ax, word ptr es:[bx+2]	;@43BEF
	mov	dx, word ptr es:[bx]	;@43BF3
@@4:	mov	word ptr [bp-2], ax	;@43BF6
	mov	word ptr [bp-4], dx	;@43BF9
	mov	ax, word ptr [bp-4]	;@43BFC
	or	ax, word ptr [bp-2]	;@43BFF
	jne	@@1	;@43C02
@@5:	mov	sp, bp	;@43C04
	pop	bp	;@43C06
	retf	4	;@43C07
	push	bp	;@43C0A
	mov	bp, sp	;@43C0B
	sub	sp, 8	;@43C0D
	mov	ax, word ptr ds:[8396h]	;@43C10
	mov	dx, word ptr ds:[8394h]	;@43C13
	mov	word ptr [bp-2], ax	;@43C17
	mov	word ptr [bp-4], dx	;@43C1A
	mov	word ptr ds:[8396h], 0	;@43C1D
	mov	word ptr ds:[8394h], 0	;@43C23
	jmp	short @@7	;@43C29
@@6:	les	bx, dword ptr [bp-4]	;@43C2B
	mov	ax, word ptr es:[bx+4]	;@43C2E
	mov	dx, word ptr es:[bx+2]	;@43C32
	mov	word ptr [bp-6], ax	;@43C36
	mov	word ptr [bp-8], dx	;@43C39
	mov	ax, word ptr ds:[8396h]	;@43C3C
	mov	dx, word ptr ds:[8394h]	;@43C3F
	mov	word ptr es:[bx+4], ax	;@43C43
	mov	word ptr es:[bx+2], dx	;@43C47
	mov	ax, word ptr [bp-2]	;@43C4B
	mov	dx, word ptr [bp-4]	;@43C4E
	mov	word ptr ds:[8396h], ax	;@43C51
	mov	word ptr ds:[8394h], dx	;@43C54
	mov	ax, word ptr [bp-6]	;@43C58
	mov	dx, word ptr [bp-8]	;@43C5B
	mov	word ptr [bp-2], ax	;@43C5E
	mov	word ptr [bp-4], dx	;@43C61
@@7:	mov	ax, word ptr [bp-4]	;@43C64
	or	ax, word ptr [bp-2]	;@43C67
	jne	@@6	;@43C6A
	mov	ax, word ptr ds:[7A60h]	;@43C6C
	mov	dx, word ptr ds:[7A5Eh]	;@43C6F
	mov	word ptr [bp-2], ax	;@43C73
	mov	word ptr [bp-4], dx	;@43C76
	mov	word ptr ds:[7A60h], 0	;@43C79
	mov	word ptr ds:[7A5Eh], 0	;@43C7F
	jmp	short @@9	;@43C85
@@8:	les	bx, dword ptr [bp-4]	;@43C87
	mov	ax, word ptr es:[bx+4]	;@43C8A
	mov	dx, word ptr es:[bx+2]	;@43C8E
	mov	word ptr [bp-6], ax	;@43C92
	mov	word ptr [bp-8], dx	;@43C95
	mov	ax, word ptr ds:[7A60h]	;@43C98
	mov	dx, word ptr ds:[7A5Eh]	;@43C9B
	mov	word ptr es:[bx+4], ax	;@43C9F
	mov	word ptr es:[bx+2], dx	;@43CA3
	mov	ax, word ptr [bp-2]	;@43CA7
	mov	dx, word ptr [bp-4]	;@43CAA
	mov	word ptr ds:[7A60h], ax	;@43CAD
	mov	word ptr ds:[7A5Eh], dx	;@43CB0
	mov	ax, word ptr [bp-6]	;@43CB4
	mov	dx, word ptr [bp-8]	;@43CB7
	mov	word ptr [bp-2], ax	;@43CBA
	mov	word ptr [bp-4], dx	;@43CBD
@@9:	mov	ax, word ptr [bp-4]	;@43CC0
	or	ax, word ptr [bp-2]	;@43CC3
	jne	@@8	;@43CC6
	mov	sp, bp	;@43CC8
	pop	bp	;@43CCA
	retf	;@43CCB
BCC_COPY_PATH:	inc	bp	;@43CCC
	push	bp	;@43CCD
	mov	bp, sp	;@43CCE
	sub	sp, 4	;@43CD0
	push	si	;@43CD3
	push	word ptr [bp+6]	;@43CD4
	push	word ptr [bp+4]	;@43CD7
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@43CDA
	mov	dx, word ptr [bp+6]	;@43CDF
	mov	bx, word ptr [bp+4]	;@43CE2
	add	bx, ax	;@43CE5
	mov	word ptr [bp-2], dx	;@43CE7
	mov	word ptr [bp-4], bx	;@43CEA
	mov	ax, word ptr [bp-2]	;@43CED
	mov	dx, word ptr [bp-4]	;@43CF0
	cmp	ax, word ptr [bp+6]	;@43CF3
	jne	@@1	;@43CF6
	cmp	dx, word ptr [bp+4]	;@43CF8
	je	@@2	;@43CFB
@@1:	les	bx, dword ptr [bp-4]	;@43CFD
	cmp	byte ptr es:[bx-1], 2Fh	;@43D00
	je	@@2	;@43D05
	cmp	byte ptr es:[bx-1], 5Ch	;@43D07
	je	@@2	;@43D0C
	cmp	byte ptr es:[bx-1], 3Ah	;@43D0E
	jne	@@3	;@43D13
@@2:	xor	si, si	;@43D15
	jmp	short @@4	;@43D17
@@3:	mov	si, 1	;@43D19
@@4:	push	word ptr [bp+6]	;@43D1C
	push	word ptr [bp+4]	;@43D1F
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@43D22
	add	ax, si	;@43D27
	inc	ax	;@43D29
	push	ax	;@43D2A
	db	9Ah, 0Fh, 1, 28h, 0	; lcall 0x28, 0x10f	;@43D2B
	mov	word ptr [bp-2], dx	;@43D30
	mov	word ptr [bp-4], ax	;@43D33
	push	word ptr [bp-2]	;@43D36
	push	word ptr [bp-4]	;@43D39
	push	word ptr [bp+6]	;@43D3C
	push	word ptr [bp+4]	;@43D3F
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@43D42
	or	si, si	;@43D47
	je	@@5	;@43D49
	push	word ptr [bp-2]	;@43D4B
	push	word ptr [bp-4]	;@43D4E
	push	ds	;@43D51
	mov	ax, 1F39h	;@43D52
	push	ax	;@43D55
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@43D56
@@5:	mov	dx, word ptr [bp-2]	;@43D5B
	mov	ax, word ptr [bp-4]	;@43D5E
	pop	si	;@43D61
	mov	sp, bp	;@43D62
	pop	bp	;@43D64
	dec	bp	;@43D65
	ret	4	;@43D66
	push	bp	;@43D69
	mov	bp, sp	;@43D6A
	sub	sp, 4	;@43D6C
	mov	ax, word ptr ds:[8396h]	;@43D6F
	mov	dx, word ptr ds:[8394h]	;@43D72
	jmp	short @@8	;@43D76
@@6:	push	ds	;@43D78
	mov	ax, 69BAh	;@43D79
	push	ax	;@43D7C
	les	bx, dword ptr [bp-4]	;@43D7D
	push	word ptr es:[bx+8]	;@43D80
	push	word ptr es:[bx+6]	;@43D84
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@43D88
	push	ds	;@43D8D
	mov	ax, 69BAh	;@43D8E
	push	ax	;@43D91
	push	word ptr [bp+8]	;@43D92
	push	word ptr [bp+6]	;@43D95
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@43D98
	push	ds	;@43D9D
	mov	ax, 69BAh	;@43D9E
	push	ax	;@43DA1
	db	9Ah, 43h, 0, 58h, 3	; lcall 0x358, 0x43	;@43DA2
	or	ax, ax	;@43DA7
	je	@@7	;@43DA9
	mov	ax, 1	;@43DAB
	jmp	short @@9	;@43DAE
@@7:	les	bx, dword ptr [bp-4]	;@43DB0
	mov	ax, word ptr es:[bx+4]	;@43DB3
	mov	dx, word ptr es:[bx+2]	;@43DB7
@@8:	mov	word ptr [bp-2], ax	;@43DBB
	mov	word ptr [bp-4], dx	;@43DBE
	mov	ax, word ptr [bp-4]	;@43DC1
	or	ax, word ptr [bp-2]	;@43DC4
	jne	@@6	;@43DC7
	xor	ax, ax	;@43DC9
@@9:	mov	sp, bp	;@43DCB
	pop	bp	;@43DCD
	retf	4	;@43DCE
	push	bp	;@43DD1
	mov	bp, sp	;@43DD2
	sub	sp, 8	;@43DD4
	mov	ax, word ptr ds:[8392h]	;@43DD7
	mov	dx, word ptr ds:[8390h]	;@43DDA
	jmp	short @@11	;@43DDE
@@10:	mov	ax, word ptr [bp-2]	;@43DE0
	mov	dx, word ptr [bp-4]	;@43DE3
	add	dx, 4	;@43DE6
	mov	word ptr [bp-6], ax	;@43DE9
	mov	word ptr [bp-8], dx	;@43DEC
	push	word ptr [bp-6]	;@43DEF
	push	word ptr [bp-8]	;@43DF2
	push	word ptr [bp-6]	;@43DF5
	push	word ptr [bp-8]	;@43DF8
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@43DFB
	mov	dx, word ptr [bp-8]	;@43E00
	add	dx, ax	;@43E03
	inc	dx	;@43E05
	push	word ptr [bp-6]	;@43E06
	push	dx	;@43E09
	mov	al, 0FFh	;@43E0A
	push	ax	;@43E0C
	xor	ax, ax	;@43E0D
	push	ax	;@43E0F
	db	9Ah, 2Ah, 0, 60h, 3	; lcall 0x360, 0x2a	;@43E10
	les	bx, dword ptr [bp-4]	;@43E15
	mov	ax, word ptr es:[bx+2]	;@43E18
	mov	dx, word ptr es:[bx]	;@43E1C
@@11:	mov	word ptr [bp-2], ax	;@43E1F
	mov	word ptr [bp-4], dx	;@43E22
	mov	ax, word ptr [bp-4]	;@43E25
	or	ax, word ptr [bp-2]	;@43E28
	jne	@@10	;@43E2B
	mov	sp, bp	;@43E2D
	pop	bp	;@43E2F
	retf	;@43E30
HANDLE_EMS_OPTION:	inc	bp	;@43E31
	push	bp	;@43E32
	mov	bp, sp	;@43E33
	sub	sp, 4	;@43E35
	les	bx, dword ptr [bp+4]	;@43E38
	mov	al, byte ptr es:[bx]	;@43E3B
	cbw	;@43E3E
	or	ax, ax	;@43E3F
	je	@@2	;@43E41
	cmp	ax, 2Dh	;@43E43
	je	@@1	;@43E46
	cmp	ax, 3Dh	;@43E48
	je	@@3	;@43E4B
	jmp	short @@6	;@43E4D
@@1:	mov	word ptr ds:[178Ah], 0FFFFh	;@43E4F
	jmp	short @@7	;@43E55
@@2:	mov	word ptr ds:[178Ah], 0	;@43E57
	jmp	short @@7	;@43E5D
@@3:	inc	word ptr [bp+4]	;@43E5F
	les	bx, dword ptr [bp+4]	;@43E62
	mov	al, byte ptr es:[bx]	;@43E65
	cbw	;@43E68
	mov	bx, ax	;@43E69
	test	byte ptr [bx+5BA1h], 2	;@43E6B
	je	@@5	;@43E70
	push	word ptr [bp+6]	;@43E72
	push	word ptr [bp+4]	;@43E75
	db	9Ah, 0Bh, 0, 78h, 0	; lcall 0x78, 0xb	;@43E78
	mov	word ptr [bp-2], dx	;@43E7D
	mov	word ptr [bp-4], ax	;@43E80
	or	ax, word ptr [bp-2]	;@43E83
	je	@@4	;@43E86
	xor	ax, ax	;@43E88
	mov	dx, 10h	;@43E8A
	push	ax	;@43E8D
	push	dx	;@43E8E
	mov	ax, word ptr [bp-2]	;@43E8F
	mov	dx, word ptr [bp-4]	;@43E92
	add	dx, 0Fh	;@43E95
	adc	ax, 0	;@43E98
	push	ax	;@43E9B
	push	dx	;@43E9C
	db	9Ah, 0C9h, 2, 0, 0	; lcall 0, 0x2c9	;@43E9D
	mov	word ptr ds:[178Ah], ax	;@43EA2
	jmp	short @@7	;@43EA5
@@4:	mov	word ptr ds:[178Ah], 0FFFFh	;@43EA7
	jmp	short @@7	;@43EAD
@@5:	xor	ax, ax	;@43EAF
	jmp	short @@8	;@43EB1
@@6:	jmp	@@5	;@43EB3
@@7:	mov	ax, 1	;@43EB5
@@8:	mov	sp, bp	;@43EB8
	pop	bp	;@43EBA
	dec	bp	;@43EBB
	ret	6	;@43EBC
HANDLE_EXT_MEMORY_OPTION:	inc	bp	;@43EBF
	push	bp	;@43EC0
	mov	bp, sp	;@43EC1
	les	bx, dword ptr [bp+4]	;@43EC3
	mov	al, byte ptr es:[bx]	;@43EC6
	cbw	;@43EC9
	or	ax, ax	;@43ECA
	jne	@@1	;@43ECC
	jmp	@@13	;@43ECE
@@1:	cmp	ax, 2Dh	;@43ED1
	jne	@@2	;@43ED4
	jmp	@@12	;@43ED6
@@2:	cmp	ax, 3Dh	;@43ED9
	je	@@3	;@43EDC
	jmp	@@14	;@43EDE
@@3:	inc	word ptr [bp+4]	;@43EE1
	les	bx, dword ptr [bp+4]	;@43EE4
	mov	al, byte ptr es:[bx]	;@43EE7
	cbw	;@43EEA
	mov	bx, ax	;@43EEB
	test	byte ptr [bx+5BA1h], 2	;@43EED
	je	@@6	;@43EF2
	push	word ptr [bp+6]	;@43EF4
	push	word ptr [bp+4]	;@43EF7
	db	9Ah, 0Bh, 0, 78h, 0	; lcall 0x78, 0xb	;@43EFA
	add	ax, 400h	;@43EFF
	adc	dx, 0	;@43F02
	mov	cl, 0Ah	;@43F05
	db	9Ah, 6Ch, 3, 0, 0	; lcall 0, 0x36c	;@43F07
	mov	word ptr ds:[178Eh], dx	;@43F0C
	mov	word ptr ds:[178Ch], ax	;@43F10
	mov	word ptr ds:[1792h], 0FFFFh	;@43F13
	mov	word ptr ds:[1790h], 0FFFFh	;@43F19
	jmp	short @@5	;@43F1F
@@4:	inc	word ptr [bp+4]	;@43F21
@@5:	les	bx, dword ptr [bp+4]	;@43F24
	mov	al, byte ptr es:[bx]	;@43F27
	cbw	;@43F2A
	mov	bx, ax	;@43F2B
	mov	al, byte ptr [bx+5BA1h]	;@43F2D
	cbw	;@43F31
	test	ax, 2	;@43F32
	jne	@@4	;@43F35
	mov	bx, word ptr [bp+4]	;@43F37
	cmp	byte ptr es:[bx], 0	;@43F3A
	jne	@@6	;@43F3E
	jmp	@@15	;@43F40
@@6:	les	bx, dword ptr [bp+4]	;@43F43
	cmp	byte ptr es:[bx], 2Ch	;@43F46
	jne	@@11	;@43F4A
	inc	word ptr [bp+4]	;@43F4C
	les	bx, dword ptr [bp+4]	;@43F4F
	mov	al, byte ptr es:[bx]	;@43F52
	cbw	;@43F55
	mov	bx, ax	;@43F56
	mov	al, byte ptr [bx+5BA1h]	;@43F58
	cbw	;@43F5C
	test	ax, 2	;@43F5D
	jne	@@8	;@43F60
@@7:	xor	ax, ax	;@43F62
	jmp	short @@16	;@43F64
@@8:	push	word ptr [bp+6]	;@43F66
	push	word ptr [bp+4]	;@43F69
	db	9Ah, 0Bh, 0, 78h, 0	; lcall 0x78, 0xb	;@43F6C
	mov	cl, 0Ah	;@43F71
	db	9Ah, 6Ch, 3, 0, 0	; lcall 0, 0x36c	;@43F73
	mov	word ptr ds:[1792h], dx	;@43F78
	mov	word ptr ds:[1790h], ax	;@43F7C
	cmp	word ptr ds:[178Eh], -1	;@43F7F
	jne	@@10	;@43F84
	cmp	word ptr ds:[178Ch], -1	;@43F86
	jne	@@10	;@43F8B
	mov	word ptr ds:[178Eh], 10h	;@43F8D
	mov	word ptr ds:[178Ch], 0	;@43F93
	jmp	short @@10	;@43F99
@@9:	inc	word ptr [bp+4]	;@43F9B
@@10:	les	bx, dword ptr [bp+4]	;@43F9E
	mov	al, byte ptr es:[bx]	;@43FA1
	cbw	;@43FA4
	mov	bx, ax	;@43FA5
	mov	al, byte ptr [bx+5BA1h]	;@43FA7
	cbw	;@43FAB
	test	ax, 2	;@43FAC
	jne	@@9	;@43FAF
	jmp	short @@15	;@43FB1
@@11:	jmp	@@7	;@43FB3
@@12:	mov	word ptr ds:[178Eh], 0FFFFh	;@43FB5
	mov	word ptr ds:[178Ch], 0FFFFh	;@43FBB
	jmp	short @@15	;@43FC1
@@13:	mov	word ptr ds:[178Eh], 0	;@43FC3
	mov	word ptr ds:[178Ch], 0	;@43FC9
	mov	word ptr ds:[1792h], 0	;@43FCF
	mov	word ptr ds:[1790h], 0	;@43FD5
	jmp	short @@15	;@43FDB
@@14:	jmp	@@7	;@43FDD
@@15:	mov	ax, 1	;@43FDF
@@16:	pop	bp	;@43FE2
	dec	bp	;@43FE3
	ret	6	;@43FE4
O103	ends

G43FE7	segment byte public 'CODE'
	db	0AFh, 2, 90h, 2, 87h, 2, 6Ah, 2, 51h, 2, 43h, 2, 29h, 2, 14h, 2	;@43FE7
	db	0FCh, 1, 0D0h, 1, 0B3h, 1, 0A6h, 1, 97h, 1, 91h, 1, 8Dh, 1, 88h
	db	1, 84h, 1, 60h, 1, 5Ah, 1, 45h, 1, 2Eh, 1, 0Ah, 1, 0EDh, 0, 0E0h
	db	0, 0B0h, 0, 95h, 0, 7Ch, 0, 6Dh, 0, 61h, 0, 4Bh, 0, 46h, 0, 36h
	db	0, 20h, 0, 0F0h, 7, 54h, 7, 31h, 7, 0D2h, 6, 0C9h, 6, 89h, 6, 71h
	db	6, 35h, 6, 1Dh, 6, 0D8h, 5, 0C1h, 5, 0BAh, 5, 0FDh, 0Bh, 0F2h
	db	0Bh, 0DDh, 0Bh, 0D2h, 0Bh, 0ACh, 0Bh, 0A0h, 0Bh, 94h, 0Bh, 68h
	db	0Bh, 17h, 0Bh, 0F9h, 0Ah, 79h, 0Ah, 0B7h, 8, 7Fh, 8, 12h, 8, 1
	db	8, 0EAh, 0Fh, 0DDh, 0Fh, 80h, 0Fh, 5Bh, 0Fh, 0F3h, 0Eh, 0DEh, 0Eh
	db	85h, 0Eh, 7Bh, 0Eh, 6Bh, 0Eh, 39h, 0Eh, 25h, 0Eh, 0Eh, 0Eh, 5
	db	0Eh, 0BDh, 0Dh, 89h, 0Ch, 56h, 10h, 4Fh, 10h, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0
G43FE7	ends

O104	segment para public 'CODE'
	assume	cs:O104
COPY_NAME_TO_BANK:	inc	bp	;@44090
	push	bp	;@44091
	mov	bp, sp	;@44092
	dec	sp	;@44094
	dec	sp	;@44095
	push	si	;@44096
	push	di	;@44097
	mov	ax, word ptr ds:[844Ch]	;@44098
	shl	ax, 1	;@4409B
	shl	ax, 1	;@4409D
	shl	ax, 1	;@4409F
	add	ax, 7A6Ah	;@440A1
	mov	word ptr [bp-2], ax	;@440A4
	mov	bx, word ptr [bp-2]	;@440A7
	mov	ax, word ptr [bx+4]	;@440AA
	add	ax, word ptr [bp+4]	;@440AD
	cmp	ax, 0FF00h	;@440B0
	jb	@@1	;@440B3
	inc	word ptr ds:[844Ch]	;@440B5
	add	word ptr [bp-2], 8	;@440B9
	mov	bx, word ptr [bp-2]	;@440BD
	mov	ax, 1	;@440C0
	mov	word ptr [bx+2], ax	;@440C3
	mov	word ptr [bx+4], ax	;@440C6
	mov	word ptr [bx+6], 0	;@440C9
	push	ds	;@440CE
	push	word ptr [bp-2]	;@440CF
	mov	ax, 1	;@440D2
	push	ax	;@440D5
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@440D6
@@1:	push	ds	;@440DB
	push	word ptr [bp-2]	;@440DC
	push	word ptr [bp+4]	;@440DF
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@440E2
	mov	di, ax	;@440E7
	mov	bx, word ptr [bp-2]	;@440E9
	mov	dx, bx	;@440EC
	mov	es, word ptr [bx]	;@440EE
	mov	cx, word ptr [bp+4]	;@440F0
	push	ds	;@440F3
	lds	si, dword ptr [bp+6]	;@440F4
	shr	cx, 1	;@440F7
	rep movsw	;@440F9
	adc	cx, cx	;@440FB
	rep movsb	;@440FD
	pop	ds	;@440FF
	pop	di	;@44100
	pop	si	;@44101
	mov	sp, bp	;@44102
	pop	bp	;@44104
	dec	bp	;@44105
	ret	6	;@44106
	push	bp	;@44109
	mov	bp, sp	;@4410A
	sub	sp, 8	;@4410C
	push	si	;@4410F
	push	di	;@44110
	cld	;@44111
	les	di, dword ptr [bp+8]	;@44112
	mov	cx, 0FFFFh	;@44115
	xor	al, al	;@44118
	repne scasb	;@4411A
	not	cx	;@4411C
	mov	word ptr [bp-6], cx	;@4411E
	cmp	word ptr [bp-6], 2	;@44121
	jbe	@@2	;@44125
	mov	ax, word ptr [bp-6]	;@44127
	mov	cl, 6	;@4412A
	shl	ax, cl	;@4412C
	les	bx, dword ptr [bp+8]	;@4412E
	add	ax, word ptr es:[bx]	;@44131
	mov	dx, word ptr [bp-6]	;@44134
	sub	dx, 3	;@44137
	add	bx, dx	;@4413A
	mov	dx, word ptr es:[bx]	;@4413C
	shl	dx, 1	;@4413F
	shl	dx, 1	;@44141
	shl	dx, 1	;@44143
	add	ax, dx	;@44145
	and	ax, 3FFh	;@44147
	jmp	short @@3	;@4414A
@@2:	les	bx, dword ptr [bp+8]	;@4414C
	mov	al, byte ptr es:[bx]	;@4414F
	cbw	;@44152
@@3:	mov	word ptr [bp-8], ax	;@44153
	mov	bx, word ptr [bp-8]	;@44156
	shl	bx, 1	;@44159
	cmp	word ptr [bx+7AC8h], 0	;@4415B
	jne	@@4	;@44160
	push	ds	;@44162
	mov	ax, 7A4Eh	;@44163
	push	ax	;@44166
	mov	ax, 6	;@44167
	push	ax	;@4416A
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4416B
	mov	word ptr [bp-2], ax	;@44170
	push	ds	;@44173
	mov	ax, 7A56h	;@44174
	push	ax	;@44177
	mov	ax, 6	;@44178
	push	ax	;@4417B
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4417C
	mov	bx, word ptr [bp-8]	;@44181
	shl	bx, 1	;@44184
	mov	ax, word ptr [bp-2]	;@44186
	mov	word ptr [bx+7AC8h], ax	;@44189
	mov	es, word ptr ds:[7A56h]	;@4418D
	mov	bx, word ptr [bp-2]	;@44191
	mov	word ptr es:[bx], 0	;@44194
	mov	es, word ptr ds:[7A4Eh]	;@44199
	mov	word ptr es:[bx], 0	;@4419D
	mov	es, word ptr ds:[7A56h]	;@441A2
	mov	word ptr es:[bx+2], 0	;@441A6
	mov	ax, word ptr [bp+6]	;@441AC
	mov	word ptr es:[bx+4], ax	;@441AF
	push	word ptr [bp+0Ah]	;@441B3
	push	word ptr [bp+8]	;@441B6
	push	word ptr [bp-6]	;@441B9
	call	COPY_NAME_TO_BANK	;@441BC
	mov	bx, word ptr [bp-2]	;@441BF
	mov	es, word ptr ds:[7A4Eh]	;@441C2
	mov	word ptr es:[bx+4], dx	;@441C6
	mov	word ptr es:[bx+2], ax	;@441CA
	mov	ax, word ptr [bp-2]	;@441CE
	jmp	@@7	;@441D1
@@4:	mov	bx, word ptr [bp-8]	;@441D4
	shl	bx, 1	;@441D7
	mov	bx, word ptr [bx+7AC8h]	;@441D9
	mov	ax, word ptr [bp-6]	;@441DD
@@5:	mov	es, word ptr ds:[7A4Eh]	;@441E0
	mov	si, word ptr es:[bx+4]	;@441E4
	mov	di, word ptr es:[bx+2]	;@441E8
	mov	es, word ptr [si]	;@441EC
	push	ds	;@441EE
	lds	si, dword ptr [bp+8]	;@441EF
	mov	cx, ax	;@441F2
	repe cmpsb	;@441F4
	pop	ds	;@441F6
	jne	@@6	;@441F7
	mov	ax, bx	;@441F9
	jmp	@@7	;@441FB
@@6:	mov	es, word ptr ds:[7A56h]	;@441FE
	mov	dx, bx	;@44202
	mov	bx, word ptr es:[bx]	;@44204
	or	bx, bx	;@44207
	jne	@@5	;@44209
	mov	word ptr [bp-2], dx	;@4420B
	push	ds	;@4420E
	mov	ax, 7A4Eh	;@4420F
	push	ax	;@44212
	mov	ax, 6	;@44213
	push	ax	;@44216
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@44217
	mov	word ptr [bp-4], ax	;@4421C
	push	ds	;@4421F
	mov	ax, 7A56h	;@44220
	push	ax	;@44223
	mov	ax, 6	;@44224
	push	ax	;@44227
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@44228
	mov	es, word ptr ds:[7A56h]	;@4422D
	mov	bx, word ptr [bp-2]	;@44231
	mov	ax, word ptr [bp-4]	;@44234
	mov	word ptr es:[bx], ax	;@44237
	mov	bx, word ptr [bp-4]	;@4423A
	mov	word ptr es:[bx], 0	;@4423D
	mov	es, word ptr ds:[7A4Eh]	;@44242
	mov	word ptr es:[bx], 0	;@44246
	mov	es, word ptr ds:[7A56h]	;@4424B
	mov	word ptr es:[bx+2], 0	;@4424F
	mov	ax, word ptr [bp+6]	;@44255
	mov	word ptr es:[bx+4], ax	;@44258
	push	word ptr [bp+0Ah]	;@4425C
	push	word ptr [bp+8]	;@4425F
	push	word ptr [bp-6]	;@44262
	call	COPY_NAME_TO_BANK	;@44265
	mov	bx, word ptr [bp-4]	;@44268
	mov	es, word ptr ds:[7A4Eh]	;@4426B
	mov	word ptr es:[bx+4], dx	;@4426F
	mov	word ptr es:[bx+2], ax	;@44273
	mov	ax, word ptr [bp-4]	;@44277
@@7:	pop	di	;@4427A
	pop	si	;@4427B
	mov	sp, bp	;@4427C
	pop	bp	;@4427E
	retf	6	;@4427F
O104	ends

G44282	segment byte public 'CODE'
	db	49h, 0, 55h, 0, 0DEh, 0, 0EFh, 0, 8Ah, 1, 9Bh, 1, 0, 0	;@44282
G44282	ends

O105	segment para public 'CODE'
	assume	cs:O105
L44290:	push	bp	;@44290
	mov	bp, sp	;@44291
	cmp	byte ptr ds:[1715h], 1	;@44293
	je	@@1	;@44298
	push	word ptr [bp+8]	;@4429A
	push	word ptr [bp+6]	;@4429D
	push	word ptr [bp+0Ah]	;@442A0
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@442A3
	add	sp, 6	;@442A8
@@1:	pop	bp	;@442AB
	retf	6	;@442AC
L442AF:	push	bp	;@442AF
	mov	bp, sp	;@442B0
	dec	sp	;@442B2
	dec	sp	;@442B3
	push	si	;@442B4
	push	di	;@442B5
	mov	ax, 20h	;@442B6
	push	ax	;@442B9
	nop	;@442BA
	push	cs	;@442BB
	call	L453F7	;@442BC
	mov	word ptr [bp-2], ax	;@442BF
	cmp	word ptr [bp-2], 0Ah	;@442C2
	je	@@1	;@442C6
	cmp	word ptr [bp-2], 0Dh	;@442C8
	je	@@1	;@442CC
	cmp	word ptr [bp-2], 1Ah	;@442CE
	jne	@@3	;@442D2
@@1:	mov	word ptr ds:[844Eh], 0	;@442D4
	cmp	word ptr [bp-2], 0Ah	;@442DA
	je	@@2	;@442DE
	cmp	word ptr [bp-2], 0Dh	;@442E0
	je	@@2	;@442E4
	jmp	@@15	;@442E6
@@2:	dec	word ptr ds:[84AEh]	;@442E9
	jmp	@@15	;@442ED
@@3:	mov	ax, word ptr ds:[79EFh]	;@442F0
	mov	word ptr ds:[68DAh], ax	;@442F3
	mov	bx, word ptr [bp-2]	;@442F6
	mov	al, byte ptr [bx+5BA1h]	;@442F9
	cbw	;@442FD
	test	ax, 0Ch	;@442FE
	jne	@@4	;@44301
	mov	al, byte ptr [bp-2]	;@44303
	mov	byte ptr ds:[69BAh], al	;@44306
	mov	byte ptr ds:[69BBh], 0	;@44309
	jmp	@@13	;@4430E
@@4:	mov	di, 69BAh	;@44311
	jmp	short @@8	;@44314
@@5:	mov	al, byte ptr [bp-2]	;@44316
	mov	byte ptr [di], al	;@44319
	inc	di	;@4431B
	mov	ax, word ptr ds:[84AEh]	;@4431C
	cmp	ax, word ptr ds:[84A8h]	;@4431F
	jb	@@6	;@44323
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@44325
	jmp	short @@7	;@4432A
@@6:	mov	bx, word ptr ds:[8498h]	;@4432C
	mov	es, word ptr [bx]	;@44330
	mov	bx, word ptr ds:[84AEh]	;@44332
	inc	word ptr ds:[84AEh]	;@44336
	mov	al, byte ptr es:[bx]	;@4433A
@@7:	mov	ah, 0	;@4433D
	mov	word ptr [bp-2], ax	;@4433F
@@8:	mov	bx, word ptr [bp-2]	;@44342
	mov	al, byte ptr [bx+5BA1h]	;@44345
	cbw	;@44349
	test	ax, 0Ch	;@4434A
	jne	@@5	;@4434D
	mov	byte ptr [di], 0	;@4434F
	push	word ptr [bp-2]	;@44352
	nop	;@44355
	push	cs	;@44356
	call	L453F7	;@44357
	mov	word ptr [bp-2], ax	;@4435A
	mov	si, 1F40h	;@4435D
	jmp	short @@12	;@44360
@@9:	push	ds	;@44362
	push	word ptr [si]	;@44363
	push	ds	;@44365
	mov	ax, 69BAh	;@44366
	push	ax	;@44369
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@4436A
	or	ax, ax	;@4436F
	jne	@@11	;@44371
	cmp	word ptr [bp+6], 0	;@44373
	je	@@10	;@44377
	mov	ax, word ptr ds:[79EFh]	;@44379
	mov	word ptr ds:[68DAh], ax	;@4437C
	push	word ptr [bp-2]	;@4437F
	call	word ptr [si+3]	;@44382
	jmp	short @@15	;@44385
@@10:	mov	al, byte ptr [si+2]	;@44387
	cbw	;@4438A
	mov	word ptr ds:[844Eh], ax	;@4438B
	dec	word ptr ds:[84AEh]	;@4438E
	jmp	short @@15	;@44392
@@11:	add	si, 5	;@44394
@@12:	cmp	si, 1F7Ch	;@44397
	jb	@@9	;@4439B
	mov	word ptr ds:[844Eh], 0	;@4439D
	cmp	word ptr [bp+6], 0	;@443A3
	je	@@14	;@443A7
@@13:	push	ds	;@443A9
	mov	ax, 69BAh	;@443AA
	push	ax	;@443AD
	mov	ax, 59h	;@443AE
	push	ax	;@443B1
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@443B2
	add	sp, 6	;@443B7
@@14:	push	word ptr [bp-2]	;@443BA
	nop	;@443BD
	push	cs	;@443BE
	call	L455FB	;@443BF
@@15:	pop	di	;@443C2
	pop	si	;@443C3
	mov	sp, bp	;@443C4
	pop	bp	;@443C6
	retf	2	;@443C7
PRAGMA_WARN:	inc	bp	;@443CA
	push	bp	;@443CB
	mov	bp, sp	;@443CC
	sub	sp, 6	;@443CE
	push	si	;@443D1
	push	di	;@443D2
	mov	si, word ptr [bp+4]	;@443D3
	cmp	si, 2Dh	;@443D6
	je	@@1	;@443D9
	cmp	si, 2Bh	;@443DB
	je	@@1	;@443DE
	cmp	si, 2Eh	;@443E0
	je	@@1	;@443E3
	jmp	@@9	;@443E5
@@1:	mov	word ptr [bp-2], si	;@443E8
	mov	ax, 20h	;@443EB
	push	ax	;@443EE
	nop	;@443EF
	push	cs	;@443F0
	call	L453F7	;@443F1
	mov	si, ax	;@443F4
	mov	al, byte ptr [si+5BA1h]	;@443F6
	cbw	;@443FA
	test	ax, 0Ch	;@443FB
	jne	@@2	;@443FE
	jmp	@@9	;@44400
@@2:	push	si	;@44403
	nop	;@44404
	push	cs	;@44405
	call	L451BE	;@44406
	mov	si, ax	;@44409
	xor	di, di	;@4440B
	mov	word ptr [bp-4], ds	;@4440D
	mov	word ptr [bp-6], 8D9h	;@44410
	jmp	short @@7	;@44415
@@3:	les	bx, dword ptr [bp-6]	;@44417
	mov	al, byte ptr es:[bx]	;@4441A
	cmp	al, byte ptr ds:[79BAh]	;@4441D
	jne	@@6	;@44421
	mov	al, byte ptr es:[bx+1]	;@44423
	cmp	al, byte ptr ds:[79BBh]	;@44427
	jne	@@6	;@4442B
	mov	al, byte ptr es:[bx+2]	;@4442D
	cmp	al, byte ptr ds:[79BCh]	;@44431
	jne	@@6	;@44435
	cmp	word ptr [bp-2], 2Eh	;@44437
	jne	@@4	;@4443B
	mov	al, byte ptr es:[bx+3]	;@4443D
	mov	byte ptr [di+6656h], al	;@44441
	jmp	short @@6	;@44445
@@4:	cmp	word ptr [bp-2], 2Bh	;@44447
	jne	@@5	;@4444B
	mov	byte ptr [di+6656h], 1	;@4444D
	jmp	short @@6	;@44452
@@5:	mov	byte ptr [di+6656h], 0	;@44454
@@6:	add	word ptr [bp-6], 4	;@44459
	inc	di	;@4445D
@@7:	les	bx, dword ptr [bp-6]	;@4445E
	cmp	byte ptr es:[bx], 0	;@44461
	jne	@@3	;@44465
	mov	bx, word ptr ds:[8398h]	;@44467
	mov	es, word ptr ds:[8490h]	;@4446B
	cmp	word ptr es:[bx+0Ah], 0	;@4446F
	je	@@8	;@44474
	push	ds	;@44476
	mov	ax, 79BAh	;@44477
	push	ax	;@4447A
	mov	al, byte ptr [bp-2]	;@4447B
	push	ax	;@4447E
	db	9Ah, 25h, 0, 28h, 5	; lcall 0x528, 0x25	;@4447F
@@8:	mov	ax, word ptr [bp-6]	;@44484
	or	ax, word ptr [bp-4]	;@44487
	jne	@@10	;@4448A
@@9:	mov	ax, 59h	;@4448C
	push	ax	;@4448F
	push	ds	;@44490
	mov	ax, 1FA4h	;@44491
	push	ax	;@44494
	push	cs	;@44495
	call	L44290	;@44496
@@10:	mov	ax, si	;@44499
	pop	di	;@4449B
	pop	si	;@4449C
	mov	sp, bp	;@4449D
	pop	bp	;@4449F
	dec	bp	;@444A0
	ret	2	;@444A1
CHECK_NAME_CONTEXT:	inc	bp	;@444A4
	push	bp	;@444A5
	mov	bp, sp	;@444A6
	mov	bx, word ptr ds:[8398h]	;@444A8
	mov	es, word ptr ds:[8490h]	;@444AC
	cmp	word ptr es:[bx+0Ah], 0	;@444B0
	je	@@1	;@444B5
	db	9Ah, 2Fh, 0, 28h, 5	; lcall 0x528, 0x2f	;@444B7
@@1:	mov	al, byte ptr ds:[1734h]	;@444BC
	cbw	;@444BF
	or	ax, ax	;@444C0
	jne	@@2	;@444C2
	mov	ax, 3	;@444C4
	push	ax	;@444C7
	db	9Ah, 2Fh, 0, 38h, 3	; lcall 0x338, 0x2f	;@444C8
@@2:	mov	ax, word ptr [bp+4]	;@444CD
	pop	bp	;@444D0
	dec	bp	;@444D1
	ret	2	;@444D2
PARSE_STARTUP_EXIT:	inc	bp	;@444D5
	push	bp	;@444D6
	mov	bp, sp	;@444D7
	dec	sp	;@444D9
	dec	sp	;@444DA
	push	si	;@444DB
	push	di	;@444DC
	mov	si, word ptr [bp+6]	;@444DD
	mov	al, byte ptr [si+5BA1h]	;@444E0
	cbw	;@444E4
	test	ax, 0Ch	;@444E5
	jne	@@2	;@444E8
	cmp	si, 5Fh	;@444EA
	je	@@2	;@444ED
	mov	ax, 59h	;@444EF
	push	ax	;@444F2
	push	ds	;@444F3
	mov	ax, 1FEBh	;@444F4
@@1:	push	ax	;@444F7
	jmp	@@15	;@444F8
@@2:	push	si	;@444FB
	nop	;@444FC
	push	cs	;@444FD
	call	L451BE	;@444FE
	mov	si, ax	;@44501
	xor	ax, ax	;@44503
	push	ax	;@44505
	call	dword ptr ds:[8300h]	;@44506
	mov	word ptr [bp-2], ax	;@4450A
	cmp	word ptr [bp-2], -1	;@4450D
	jne	@@3	;@44511
	jmp	@@16	;@44513
@@3:	cmp	word ptr [bp-2], 0	;@44516
	jne	@@4	;@4451A
	jmp	@@14	;@4451C
@@4:	push	si	;@4451F
	nop	;@44520
	push	cs	;@44521
	call	L453F7	;@44522
	mov	si, ax	;@44525
	test	byte ptr [si+5BA1h], 2	;@44527
	je	@@9	;@4452C
	xor	di, di	;@4452E
	jmp	short @@8	;@44530
@@5:	mov	ax, di	;@44532
	mov	dx, 0Ah	;@44534
	imul	dx	;@44537
	add	ax, si	;@44539
	add	ax, 0FFD0h	;@4453B
	mov	di, ax	;@4453E
	mov	ax, word ptr ds:[84AEh]	;@44540
	cmp	ax, word ptr ds:[84A8h]	;@44543
	jb	@@6	;@44547
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@44549
	jmp	short @@7	;@4454E
@@6:	mov	bx, word ptr ds:[8498h]	;@44550
	mov	es, word ptr [bx]	;@44554
	mov	bx, word ptr ds:[84AEh]	;@44556
	inc	word ptr ds:[84AEh]	;@4455A
	mov	al, byte ptr es:[bx]	;@4455E
@@7:	mov	ah, 0	;@44561
	mov	si, ax	;@44563
@@8:	mov	al, byte ptr [si+5BA1h]	;@44565
	cbw	;@44569
	test	ax, 2	;@4456A
	jne	@@5	;@4456D
	push	si	;@4456F
	nop	;@44570
	push	cs	;@44571
	call	L453F7	;@44572
	mov	si, ax	;@44575
	jmp	short @@10	;@44577
@@9:	mov	di, 64h	;@44579
@@10:	cmp	si, 0Ah	;@4457C
	je	@@11	;@4457F
	cmp	si, 0Dh	;@44581
	je	@@11	;@44584
	cmp	si, 1Ah	;@44586
	je	@@11	;@44589
	mov	ax, 59h	;@4458B
	push	ax	;@4458E
	push	ds	;@4458F
	mov	ax, 1FA4h	;@44590
	jmp	@@1	;@44593
@@11:	cmp	word ptr [bp+4], 0	;@44596
	je	@@12	;@4459A
	push	word ptr [bp-2]	;@4459C
	push	di	;@4459F
	db	9Ah, 3Eh, 0, 70h, 3	; lcall 0x370, 0x3e	;@445A0
	jmp	short @@13	;@445A5
@@12:	push	word ptr [bp-2]	;@445A7
	push	di	;@445AA
	db	9Ah, 20h, 0, 70h, 3	; lcall 0x370, 0x20	;@445AB
@@13:	jmp	short @@16	;@445B0
	db	0EBh, 0Eh	;@445B2
@@14:	mov	ax, 14h	;@445B4
	push	ax	;@445B7
	xor	ax, ax	;@445B8
	xor	dx, dx	;@445BA
	push	ax	;@445BC
	push	dx	;@445BD
@@15:	push	cs	;@445BE
	call	L44290	;@445BF
@@16:	mov	ax, si	;@445C2
	pop	di	;@445C4
	pop	si	;@445C5
	mov	sp, bp	;@445C6
	pop	bp	;@445C8
	dec	bp	;@445C9
	ret	4	;@445CA
PRAGMA_STARTUP:	inc	bp	;@445CD
	push	bp	;@445CE
	mov	bp, sp	;@445CF
	push	word ptr [bp+4]	;@445D1
	xor	ax, ax	;@445D4
	push	ax	;@445D6
	call	PARSE_STARTUP_EXIT	;@445D7
	pop	bp	;@445DA
	dec	bp	;@445DB
	ret	2	;@445DC
PRAGMA_EXIT:	inc	bp	;@445DF
	push	bp	;@445E0
	mov	bp, sp	;@445E1
	push	word ptr [bp+4]	;@445E3
	mov	ax, 1	;@445E6
	push	ax	;@445E9
	call	PARSE_STARTUP_EXIT	;@445EA
	pop	bp	;@445ED
	dec	bp	;@445EE
	ret	2	;@445EF
PRAGMA_SAVEREGS:	inc	bp	;@445F2
	push	bp	;@445F3
	mov	bp, sp	;@445F4
	mov	byte ptr ds:[79F5h], 1	;@445F6
	mov	ax, word ptr [bp+4]	;@445FB
	pop	bp	;@445FE
	dec	bp	;@445FF
	ret	2	;@44600
PRAGMA_OPTION:	inc	bp	;@44603
	push	bp	;@44604
	mov	bp, sp	;@44605
	jmp	@@9	;@44607
@@1:	mov	word ptr ds:[8470h], 69BAh	;@4460A
	jmp	short @@5	;@44610
@@2:	mov	al, byte ptr [bp+4]	;@44612
	push	ax	;@44615
	nop	;@44616
	push	cs	;@44617
	call	SCAN_EMIT	;@44618
	mov	ax, word ptr ds:[84AEh]	;@4461B
	cmp	ax, word ptr ds:[84A8h]	;@4461E
	jb	@@3	;@44622
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@44624
	jmp	short @@4	;@44629
@@3:	mov	bx, word ptr ds:[8498h]	;@4462B
	mov	es, word ptr [bx]	;@4462F
	mov	bx, word ptr ds:[84AEh]	;@44631
	inc	word ptr ds:[84AEh]	;@44635
	mov	al, byte ptr es:[bx]	;@44639
@@4:	mov	ah, 0	;@4463C
	mov	word ptr [bp+4], ax	;@4463E
@@5:	mov	bx, word ptr [bp+4]	;@44641
	cmp	byte ptr [bx+2121h], 0F7h	;@44644
	je	@@6	;@44649
	cmp	word ptr [bp+4], 1Ah	;@4464B
	je	@@6	;@4464F
	cmp	word ptr [bp+4], 0Ah	;@44651
	je	@@6	;@44655
	cmp	word ptr [bp+4], 0Dh	;@44657
	jne	@@2	;@4465B
@@6:	push	ds	;@4465D
	mov	ax, 69BBh	;@4465E
	push	ax	;@44661
	mov	ax, 1	;@44662
	push	ax	;@44665
	db	9Ah, 4Dh, 0, 38h, 3	; lcall 0x338, 0x4d	;@44666
	or	ax, ax	;@4466B
	jne	@@7	;@4466D
	cmp	byte ptr ds:[1715h], 1	;@4466F
	je	@@7	;@44674
	push	ds	;@44676
	mov	ax, 69BAh	;@44677
	push	ax	;@4467A
	push	ds	;@4467B
	mov	ax, 2007h	;@4467C
	push	ax	;@4467F
	mov	ax, 5Bh	;@44680
	push	ax	;@44683
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@44684
	add	sp, 0Ah	;@44689
@@7:	mov	bx, word ptr ds:[8398h]	;@4468C
	mov	es, word ptr ds:[8490h]	;@44690
	cmp	word ptr es:[bx+0Ah], 0	;@44694
	je	@@8	;@44699
	push	ds	;@4469B
	mov	ax, 69BBh	;@4469C
	push	ax	;@4469F
	db	9Ah, 34h, 0, 28h, 5	; lcall 0x528, 0x34	;@446A0
@@8:	push	word ptr [bp+4]	;@446A5
	nop	;@446A8
	push	cs	;@446A9
	call	L453F7	;@446AA
	mov	word ptr [bp+4], ax	;@446AD
@@9:	cmp	word ptr [bp+4], 1Ah	;@446B0
	je	@@10	;@446B4
	cmp	word ptr [bp+4], 0Ah	;@446B6
	je	@@10	;@446BA
	cmp	word ptr [bp+4], 0Dh	;@446BC
	je	@@10	;@446C0
	jmp	@@1	;@446C2
@@10:	mov	word ptr ds:[8470h], 69BAh	;@446C5
	mov	ax, word ptr [bp+4]	;@446CB
	pop	bp	;@446CE
	dec	bp	;@446CF
	ret	2	;@446D0
PRAGMA_ARGSUSED:	inc	bp	;@446D3
	push	bp	;@446D4
	mov	bp, sp	;@446D5
	mov	byte ptr ds:[79FBh], 1	;@446D7
	mov	ax, word ptr [bp+4]	;@446DC
	pop	bp	;@446DF
	dec	bp	;@446E0
	ret	2	;@446E1
PRAGMA_NORETVAL:	inc	bp	;@446E4
	push	bp	;@446E5
	mov	bp, sp	;@446E6
	mov	byte ptr ds:[6145h], 1	;@446E8
	mov	ax, word ptr [bp+4]	;@446ED
	pop	bp	;@446F0
	dec	bp	;@446F1
	ret	2	;@446F2
SCAN_ALNUM:	push	bp	;@446F5
	mov	bp, sp	;@446F6
	jmp	short @@4	;@446F8
@@1:	mov	al, byte ptr [bp+6]	;@446FA
	push	ax	;@446FD
	nop	;@446FE
	push	cs	;@446FF
	call	SCAN_EMIT	;@44700
	mov	ax, word ptr ds:[84AEh]	;@44703
	cmp	ax, word ptr ds:[84A8h]	;@44706
	jb	@@2	;@4470A
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@4470C
	jmp	short @@3	;@44711
@@2:	mov	bx, word ptr ds:[8498h]	;@44713
	mov	es, word ptr [bx]	;@44717
	mov	bx, word ptr ds:[84AEh]	;@44719
	inc	word ptr ds:[84AEh]	;@4471D
	mov	al, byte ptr es:[bx]	;@44721
@@3:	mov	ah, 0	;@44724
	mov	word ptr [bp+6], ax	;@44726
@@4:	mov	bx, word ptr [bp+6]	;@44729
	test	byte ptr [bx+5BA1h], 0Eh	;@4472C
	jne	@@1	;@44731
	cmp	word ptr [bp+6], 5Fh	;@44733
	je	@@1	;@44737
	mov	ax, word ptr [bp+6]	;@44739
	pop	bp	;@4473C
	retf	2	;@4473D
PRAGMA_CODESEG:	inc	bp	;@44740
	push	bp	;@44741
	mov	bp, sp	;@44742
	sub	sp, 4	;@44744
	push	si	;@44747
	push	di	;@44748
	mov	si, word ptr [bp+4]	;@44749
	call	dword ptr ds:[831Ch]	;@4474C
	mov	byte ptr ds:[7A44h], 1	;@44750
	mov	word ptr [bp-4], 0	;@44755
	xor	di, di	;@4475A
	push	si	;@4475C
	nop	;@4475D
	push	cs	;@4475E
	call	L453F7	;@4475F
	mov	si, ax	;@44762
	cmp	si, 0Ah	;@44764
	je	@@1	;@44767
	cmp	si, 0Dh	;@44769
	je	@@1	;@4476C
	cmp	si, 1Ah	;@4476E
	jne	@@3	;@44771
@@1:	mov	ax, word ptr ds:[889Ah]	;@44773
@@2:	mov	word ptr ds:[8880h], ax	;@44776
	jmp	@@22	;@44779
@@3:	test	byte ptr [si+5BA1h], 0Eh	;@4477C
	jne	@@4	;@44781
	cmp	si, 5Fh	;@44783
	je	@@4	;@44786
	jmp	@@21	;@44788
@@4:	mov	word ptr ds:[8470h], 69BAh	;@4478B
	push	si	;@44791
	push	cs	;@44792
	call	SCAN_ALNUM	;@44793
	mov	si, ax	;@44796
	push	ds	;@44798
	mov	ax, 69BAh	;@44799
	push	ax	;@4479C
	db	9Ah, 0Fh, 5, 8, 0	; lcall 8, 0x50f	;@4479D
	push	ds	;@447A2
	mov	ax, 69BAh	;@447A3
	push	ax	;@447A6
	db	9Ah, 43h, 0, 70h, 3	; lcall 0x370, 0x43	;@447A7
	mov	word ptr [bp-2], ax	;@447AC
@@5:	push	si	;@447AF
	nop	;@447B0
	push	cs	;@447B1
	call	L453F7	;@447B2
	mov	si, ax	;@447B5
	test	byte ptr [si+5BA1h], 0Eh	;@447B7
	jne	@@6	;@447BC
	cmp	si, 5Fh	;@447BE
	jne	@@8	;@447C1
@@6:	cmp	word ptr [bp-4], 0	;@447C3
	je	@@7	;@447C7
	mov	ax, 174h	;@447C9
	push	ax	;@447CC
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@447CD
	pop	cx	;@447D2
@@7:	mov	word ptr ds:[8470h], 69BAh	;@447D3
	push	si	;@447D9
	push	cs	;@447DA
	call	SCAN_ALNUM	;@447DB
	mov	si, ax	;@447DE
	push	ds	;@447E0
	mov	ax, 69BAh	;@447E1
	push	ax	;@447E4
	db	9Ah, 0Fh, 5, 8, 0	; lcall 8, 0x50f	;@447E5
	push	ds	;@447EA
	mov	ax, 69BAh	;@447EB
	push	ax	;@447EE
	db	9Ah, 43h, 0, 70h, 3	; lcall 0x370, 0x43	;@447EF
	mov	word ptr [bp-4], ax	;@447F4
	jmp	@@5	;@447F7
@@8:	cmp	si, 22h	;@447F9
	je	@@9	;@447FC
	jmp	@@16	;@447FE
@@9:	or	di, di	;@44801
	je	@@10	;@44803
	mov	ax, 174h	;@44805
	push	ax	;@44808
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@44809
	pop	cx	;@4480E
@@10:	mov	ax, word ptr ds:[84AEh]	;@4480F
	cmp	ax, word ptr ds:[84A8h]	;@44812
	jb	@@11	;@44816
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@44818
	jmp	short @@12	;@4481D
@@11:	mov	bx, word ptr ds:[8498h]	;@4481F
	mov	es, word ptr [bx]	;@44823
	mov	bx, word ptr ds:[84AEh]	;@44825
	inc	word ptr ds:[84AEh]	;@44829
	mov	al, byte ptr es:[bx]	;@4482D
@@12:	mov	ah, 0	;@44830
	mov	si, ax	;@44832
	mov	word ptr ds:[8470h], 69BAh	;@44834
	push	si	;@4483A
	push	cs	;@4483B
	call	SCAN_ALNUM	;@4483C
	mov	si, ax	;@4483F
	push	ds	;@44841
	mov	ax, 69BAh	;@44842
	push	ax	;@44845
	db	9Ah, 0Fh, 5, 8, 0	; lcall 8, 0x50f	;@44846
	push	ds	;@4484B
	mov	ax, 69BAh	;@4484C
	push	ax	;@4484F
	db	9Ah, 43h, 0, 70h, 3	; lcall 0x370, 0x43	;@44850
	mov	di, ax	;@44855
	cmp	si, 22h	;@44857
	jne	@@15	;@4485A
	mov	ax, word ptr ds:[84AEh]	;@4485C
	cmp	ax, word ptr ds:[84A8h]	;@4485F
	jb	@@13	;@44863
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@44865
	jmp	short @@14	;@4486A
@@13:	mov	bx, word ptr ds:[8498h]	;@4486C
	mov	es, word ptr [bx]	;@44870
	mov	bx, word ptr ds:[84AEh]	;@44872
	inc	word ptr ds:[84AEh]	;@44876
	mov	al, byte ptr es:[bx]	;@4487A
@@14:	mov	ah, 0	;@4487D
	mov	si, ax	;@4487F
	jmp	@@5	;@44881
@@15:	mov	ax, 174h	;@44884
	push	ax	;@44887
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@44888
	pop	cx	;@4488D
	jmp	short @@23	;@4488E
@@16:	cmp	si, 0Ah	;@44890
	je	@@17	;@44893
	cmp	si, 0Dh	;@44895
	je	@@17	;@44898
	cmp	si, 1Ah	;@4489A
	je	@@17	;@4489D
	jmp	@@15	;@4489F
@@17:	or	di, di	;@448A1
	jne	@@18	;@448A3
	mov	di, word ptr ds:[850Eh]	;@448A5
@@18:	cmp	byte ptr ds:[1796h], 0	;@448A9
	je	@@19	;@448AE
	mov	ax, 2	;@448B0
	jmp	short @@20	;@448B3
@@19:	mov	ax, 1	;@448B5
@@20:	push	ax	;@448B8
	push	word ptr [bp-2]	;@448B9
	push	word ptr [bp-4]	;@448BC
	push	di	;@448BF
	db	9Ah, 66h, 0, 88h, 4	; lcall 0x488, 0x66	;@448C0
	jmp	@@2	;@448C5
@@21:	jmp	@@15	;@448C8
@@22:	push	word ptr ds:[79F1h]	;@448CA
	db	9Ah, 25h, 0, 0, 5	; lcall 0x500, 0x25	;@448CE
@@23:	mov	word ptr ds:[8470h], 69BAh	;@448D3
	mov	ax, si	;@448D9
	pop	di	;@448DB
	pop	si	;@448DC
	mov	sp, bp	;@448DD
	pop	bp	;@448DF
	dec	bp	;@448E0
	ret	2	;@448E1
PARSE_PRAGMA:	inc	bp	;@448E4
	push	bp	;@448E5
	mov	bp, sp	;@448E6
	sub	sp, 4	;@448E8
	push	si	;@448EB
	mov	si, word ptr [bp+4]	;@448EC
	test	byte ptr [si+5BA1h], 0Ch	;@448EF
	je	@@4	;@448F4
	push	si	;@448F6
	nop	;@448F7
	push	cs	;@448F8
	call	L451BE	;@448F9
	push	ax	;@448FC
	nop	;@448FD
	push	cs	;@448FE
	call	L453F7	;@448FF
	mov	si, ax	;@44902
	mov	word ptr [bp-2], ds	;@44904
	mov	word ptr [bp-4], 1F7Ch	;@44907
	jmp	short @@3	;@4490C
@@1:	push	ds	;@4490E
	mov	ax, 79BAh	;@4490F
	push	ax	;@44912
	push	ds	;@44913
	les	bx, dword ptr [bp-4]	;@44914
	push	word ptr es:[bx+2]	;@44917
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@4491B
	or	ax, ax	;@44920
	jne	@@2	;@44922
	push	si	;@44924
	les	bx, dword ptr [bp-4]	;@44925
	call	word ptr es:[bx]	;@44928
	mov	si, ax	;@4492B
	jmp	short @@4	;@4492D
@@2:	add	word ptr [bp-4], 4	;@4492F
@@3:	les	bx, dword ptr [bp-4]	;@44933
	cmp	word ptr es:[bx+2], 0	;@44936
	jne	@@1	;@4493B
@@4:	push	si	;@4493D
	nop	;@4493E
	push	cs	;@4493F
	call	L455FB	;@44940
	pop	si	;@44943
	mov	sp, bp	;@44944
	pop	bp	;@44946
	dec	bp	;@44947
	ret	2	;@44948
PARSE_ERROR_DIRECTIVE:	inc	bp	;@4494B
	push	bp	;@4494C
	mov	bp, sp	;@4494D
	mov	word ptr ds:[8470h], 69BAh	;@4494F
	mov	bx, word ptr ds:[8470h]	;@44955
	mov	byte ptr [bx], 0	;@44959
	jmp	@@10	;@4495C
@@1:	mov	al, byte ptr [bp+4]	;@4495F
	push	ax	;@44962
	nop	;@44963
	push	cs	;@44964
	call	SCAN_EMIT	;@44965
	mov	ax, word ptr ds:[84AEh]	;@44968
	cmp	ax, word ptr ds:[84A8h]	;@4496B
	jb	@@2	;@4496F
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@44971
	jmp	short @@3	;@44976
@@2:	mov	bx, word ptr ds:[8498h]	;@44978
	mov	es, word ptr [bx]	;@4497C
	mov	bx, word ptr ds:[84AEh]	;@4497E
	inc	word ptr ds:[84AEh]	;@44982
	mov	al, byte ptr es:[bx]	;@44986
@@3:	mov	ah, 0	;@44989
	mov	word ptr [bp+4], ax	;@4498B
	cmp	word ptr [bp+4], 5Ch	;@4498E
	jne	@@10	;@44992
	mov	ax, word ptr ds:[84AEh]	;@44994
	cmp	ax, word ptr ds:[84A8h]	;@44997
	jb	@@4	;@4499B
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@4499D
	jmp	short @@5	;@449A2
@@4:	mov	bx, word ptr ds:[8498h]	;@449A4
	mov	es, word ptr [bx]	;@449A8
	mov	bx, word ptr ds:[84AEh]	;@449AA
	inc	word ptr ds:[84AEh]	;@449AE
	mov	al, byte ptr es:[bx]	;@449B2
@@5:	mov	ah, 0	;@449B5
	mov	word ptr [bp+4], ax	;@449B7
	cmp	word ptr [bp+4], 0Ah	;@449BA
	je	@@6	;@449BE
	cmp	word ptr [bp+4], 0Dh	;@449C0
	jne	@@9	;@449C4
@@6:	mov	al, byte ptr [bp+4]	;@449C6
	push	ax	;@449C9
	db	9Ah, 4Dh, 0, 50h, 3	; lcall 0x350, 0x4d	;@449CA
	mov	ax, word ptr ds:[84AEh]	;@449CF
	cmp	ax, word ptr ds:[84A8h]	;@449D2
	jb	@@7	;@449D6
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@449D8
	jmp	short @@8	;@449DD
@@7:	mov	bx, word ptr ds:[8498h]	;@449DF
	mov	es, word ptr [bx]	;@449E3
	mov	bx, word ptr ds:[84AEh]	;@449E5
	inc	word ptr ds:[84AEh]	;@449E9
	mov	al, byte ptr es:[bx]	;@449ED
@@8:	mov	ah, 0	;@449F0
	mov	word ptr [bp+4], ax	;@449F2
	jmp	short @@10	;@449F5
@@9:	mov	al, 5Ch	;@449F7
	push	ax	;@449F9
	nop	;@449FA
	push	cs	;@449FB
	call	SCAN_EMIT	;@449FC
@@10:	cmp	word ptr [bp+4], 1Ah	;@449FF
	je	@@11	;@44A03
	cmp	word ptr [bp+4], 0Ah	;@44A05
	je	@@11	;@44A09
	cmp	word ptr [bp+4], 0Dh	;@44A0B
	je	@@11	;@44A0F
	jmp	@@1	;@44A11
@@11:	push	ds	;@44A14
	mov	ax, 69BAh	;@44A15
	push	ax	;@44A18
	mov	ax, 8	;@44A19
	push	ax	;@44A1C
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@44A1D
	add	sp, 6	;@44A22
	pop	bp	;@44A25
	dec	bp	;@44A26
	ret	2	;@44A27
DIRECTIVE_INCLUDE:	inc	bp	;@44A2A
	push	bp	;@44A2B
	mov	bp, sp	;@44A2C
	sub	sp, 6	;@44A2E
	push	si	;@44A31
	push	di	;@44A32
	mov	word ptr ds:[8470h], 69BAh	;@44A33
	cmp	word ptr [bp+4], 3Ch	;@44A39
	je	@@1	;@44A3D
	cmp	word ptr [bp+4], 22h	;@44A3F
	je	@@1	;@44A43
	jmp	@@8	;@44A45
@@1:	mov	byte ptr ds:[69BAh], 0	;@44A48
	cmp	word ptr [bp+4], 3Ch	;@44A4D
	jne	@@2	;@44A51
	mov	word ptr [bp-4], 3Eh	;@44A53
	jmp	short @@3	;@44A58
@@2:	mov	word ptr [bp-4], 22h	;@44A5A
@@3:	mov	al, byte ptr [bp+4]	;@44A5F
	push	ax	;@44A62
	nop	;@44A63
	push	cs	;@44A64
	call	SCAN_EMIT	;@44A65
	mov	ax, word ptr ds:[84AEh]	;@44A68
	cmp	ax, word ptr ds:[84A8h]	;@44A6B
	jb	@@4	;@44A6F
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@44A71
	jmp	short @@5	;@44A76
@@4:	mov	bx, word ptr ds:[8498h]	;@44A78
	mov	es, word ptr [bx]	;@44A7C
	mov	bx, word ptr ds:[84AEh]	;@44A7E
	inc	word ptr ds:[84AEh]	;@44A82
	mov	al, byte ptr es:[bx]	;@44A86
@@5:	mov	ah, 0	;@44A89
	mov	word ptr [bp+4], ax	;@44A8B
	cmp	word ptr [bp+4], 1Ah	;@44A8E
	je	@@6	;@44A92
	cmp	word ptr [bp+4], 0Ah	;@44A94
	je	@@6	;@44A98
	cmp	word ptr [bp+4], 0Dh	;@44A9A
	je	@@6	;@44A9E
	cmp	ax, word ptr [bp-4]	;@44AA0
	jne	@@3	;@44AA3
@@6:	mov	ax, word ptr [bp+4]	;@44AA5
	cmp	ax, word ptr [bp-4]	;@44AA8
	jne	@@7	;@44AAB
	mov	al, byte ptr [bp+4]	;@44AAD
	push	ax	;@44AB0
	nop	;@44AB1
	push	cs	;@44AB2
	call	SCAN_EMIT	;@44AB3
	mov	word ptr [bp+4], 20h	;@44AB6
@@7:	mov	word ptr ds:[8470h], 69BAh	;@44ABB
	push	word ptr [bp+4]	;@44AC1
	call	CHECK_DIRECTIVE_END	;@44AC4
	jmp	short @@9	;@44AC7
@@8:	dec	word ptr ds:[84AEh]	;@44AC9
	xor	ax, ax	;@44ACD
	push	ax	;@44ACF
	mov	ax, 1	;@44AD0
	push	ax	;@44AD3
	db	9Ah, 48h, 0, 50h, 3	; lcall 0x350, 0x48	;@44AD4
@@9:	nop	;@44AD9
	push	cs	;@44ADA
	call	L44BBB	;@44ADB
	mov	si, ax	;@44ADE
	push	ds	;@44AE0
	push	si	;@44AE1
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@44AE2
	mov	dx, si	;@44AE7
	add	dx, ax	;@44AE9
	dec	dx	;@44AEB
	mov	word ptr [bp-2], dx	;@44AEC
	cmp	byte ptr [si], 22h	;@44AEF
	je	@@11	;@44AF2
	cmp	byte ptr [si], 3Ch	;@44AF4
	je	@@11	;@44AF7
	mov	ax, 11h	;@44AF9
@@10:	push	ax	;@44AFC
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@44AFD
	pop	cx	;@44B02
	jmp	@@19	;@44B03
@@11:	cmp	byte ptr [si], 22h	;@44B06
	jne	@@12	;@44B09
	mov	bx, word ptr [bp-2]	;@44B0B
	cmp	byte ptr [bx], 22h	;@44B0E
	jne	@@13	;@44B11
@@12:	cmp	byte ptr [si], 3Ch	;@44B13
	jne	@@14	;@44B16
	mov	bx, word ptr [bp-2]	;@44B18
	cmp	byte ptr [bx], 3Eh	;@44B1B
	je	@@14	;@44B1E
@@13:	mov	ax, 3Ah	;@44B20
	jmp	@@10	;@44B23
@@14:	mov	al, byte ptr [si]	;@44B25
	cbw	;@44B27
	mov	word ptr [bp-4], ax	;@44B28
	mov	bx, word ptr [bp-2]	;@44B2B
	mov	byte ptr [bx], 0	;@44B2E
	inc	si	;@44B31
	push	ds	;@44B32
	push	si	;@44B33
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@44B34
	mov	word ptr [bp-6], ax	;@44B39
	cmp	word ptr [bp-6], 50h	;@44B3C
	jle	@@15	;@44B40
	mov	ax, 30h	;@44B42
	jmp	@@10	;@44B45
@@15:	mov	ax, word ptr [bp-6]	;@44B47
	inc	ax	;@44B4A
	mov	dx, 79BAh	;@44B4B
	sub	dx, ax	;@44B4E
	mov	di, dx	;@44B50
	push	ds	;@44B52
	push	di	;@44B53
	push	ds	;@44B54
	push	si	;@44B55
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@44B56
	push	ds	;@44B5B
	mov	ax, 69BAh	;@44B5C
	push	ax	;@44B5F
	push	ds	;@44B60
	push	di	;@44B61
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@44B62
	cmp	word ptr [bp-4], 22h	;@44B67
	je	@@16	;@44B6B
	cmp	byte ptr [di+1], 3Ah	;@44B6D
	je	@@16	;@44B71
	cmp	byte ptr [di], 2Fh	;@44B73
	je	@@16	;@44B76
	cmp	byte ptr [di], 5Ch	;@44B78
	je	@@16	;@44B7B
	les	bx, dword ptr ds:[1776h]	;@44B7D
	cmp	byte ptr es:[bx], 0	;@44B81
	jne	@@17	;@44B85
@@16:	push	ds	;@44B87
	push	di	;@44B88
	db	9Ah, 43h, 0, 58h, 3	; lcall 0x358, 0x43	;@44B89
	or	ax, ax	;@44B8E
	je	@@17	;@44B90
	jmp	short @@18	;@44B92
@@17:	push	ds	;@44B94
	push	di	;@44B95
	db	9Ah, 48h, 0, 38h, 3	; lcall 0x338, 0x48	;@44B96
	or	ax, ax	;@44B9B
	jne	@@18	;@44B9D
	push	ds	;@44B9F
	push	di	;@44BA0
	mov	ax, 39h	;@44BA1
	push	ax	;@44BA4
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@44BA5
	add	sp, 6	;@44BAA
@@18:	db	9Ah, 43h, 0, 38h, 3	; lcall 0x338, 0x43	;@44BAD
@@19:	pop	di	;@44BB2
	pop	si	;@44BB3
	mov	sp, bp	;@44BB4
	pop	bp	;@44BB6
	dec	bp	;@44BB7
	ret	2	;@44BB8
L44BBB:	push	bp	;@44BBB
	mov	bp, sp	;@44BBC
	push	si	;@44BBE
	cmp	byte ptr ds:[69BAh], 0	;@44BBF
	jne	@@1	;@44BC4
	mov	ax, 69BAh	;@44BC6
	jmp	short @@8	;@44BC9
@@1:	push	ds	;@44BCB
	mov	ax, 69BAh	;@44BCC
	push	ax	;@44BCF
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@44BD0
	add	ax, 69B9h	;@44BD5
	mov	si, ax	;@44BD8
	jmp	short @@4	;@44BDA
@@2:	cmp	byte ptr [si], 20h	;@44BDC
	je	@@3	;@44BDF
	cmp	byte ptr [si], 9	;@44BE1
	je	@@3	;@44BE4
	cmp	byte ptr [si], 0FBh	;@44BE6
	jne	@@5	;@44BE9
@@3:	mov	byte ptr [si], 0	;@44BEB
	dec	si	;@44BEE
@@4:	cmp	si, 69BAh	;@44BEF
	jae	@@2	;@44BF3
@@5:	mov	si, 69BAh	;@44BF5
	jmp	short @@7	;@44BF8
@@6:	inc	si	;@44BFA
@@7:	cmp	byte ptr [si], 20h	;@44BFB
	je	@@6	;@44BFE
	cmp	byte ptr [si], 9	;@44C00
	je	@@6	;@44C03
	mov	ax, si	;@44C05
@@8:	pop	si	;@44C07
	pop	bp	;@44C08
	retf	;@44C09
BCC_PARSE_MACRO:	inc	bp	;@44C0A
	push	bp	;@44C0B
	mov	bp, sp	;@44C0C
	sub	sp, 2Eh	;@44C0E
	push	si	;@44C11
	push	di	;@44C12
	mov	si, word ptr [bp+4]	;@44C13
	mov	al, byte ptr [si+5BA1h]	;@44C16
	cbw	;@44C1A
	test	ax, 0Ch	;@44C1B
	jne	@@2	;@44C1E
	cmp	si, 5Fh	;@44C20
	je	@@2	;@44C23
	mov	ax, 20h	;@44C25
@@1:	push	ax	;@44C28
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@44C29
	pop	cx	;@44C2E
	push	si	;@44C2F
	nop	;@44C30
	push	cs	;@44C31
	call	L455FB	;@44C32
	jmp	@@22	;@44C35
@@2:	push	si	;@44C38
	nop	;@44C39
	push	cs	;@44C3A
	call	L451BE	;@44C3B
	mov	si, ax	;@44C3E
	push	ds	;@44C40
	mov	ax, 79BAh	;@44C41
	push	ax	;@44C44
	db	9Ah, 2Ah, 0, 50h, 3	; lcall 0x350, 0x2a	;@44C45
	or	ax, ax	;@44C4A
	je	@@3	;@44C4C
	mov	ax, 20h	;@44C4E
	push	ax	;@44C51
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@44C52
	pop	cx	;@44C57
@@3:	push	ss	;@44C58
	lea	ax, [bp-2Eh]	;@44C59
	push	ax	;@44C5C
	push	ds	;@44C5D
	mov	ax, 79BAh	;@44C5E
	push	ax	;@44C61
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@44C62
	mov	word ptr [bp-4], 0FFFFh	;@44C67
	push	ds	;@44C6C
	mov	ax, 845Ah	;@44C6D
	push	ax	;@44C70
	xor	ax, ax	;@44C71
	push	ax	;@44C73
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@44C74
	mov	word ptr [bp-2], ax	;@44C79
	cmp	si, 28h	;@44C7C
	je	@@5	;@44C7F
	dec	word ptr ds:[84AEh]	;@44C81
@@4:	xor	ax, ax	;@44C85
	push	ax	;@44C87
	push	ax	;@44C88
	db	9Ah, 48h, 0, 50h, 3	; lcall 0x350, 0x48	;@44C89
	jmp	@@18	;@44C8E
@@5:	mov	word ptr [bp-4], 0	;@44C91
	mov	ax, 20h	;@44C96
	push	ax	;@44C99
	nop	;@44C9A
	push	cs	;@44C9B
	call	L453F7	;@44C9C
	mov	si, ax	;@44C9F
	cmp	si, 29h	;@44CA1
	jne	@@6	;@44CA4
	jmp	@@4	;@44CA6
@@6:	mov	al, byte ptr [si+5BA1h]	;@44CA8
	cbw	;@44CAC
	test	ax, 0Ch	;@44CAD
	jne	@@7	;@44CB0
	cmp	si, 5Fh	;@44CB2
	je	@@7	;@44CB5
	mov	ax, 0Fh	;@44CB7
	jmp	@@1	;@44CBA
@@7:	push	si	;@44CBD
	nop	;@44CBE
	push	cs	;@44CBF
	call	L451BE	;@44CC0
	mov	si, ax	;@44CC3
	mov	di, word ptr [bp-2]	;@44CC5
	jmp	short @@10	;@44CC8
@@8:	push	word ptr ds:[845Ah]	;@44CCA
	push	di	;@44CCE
	push	ds	;@44CCF
	mov	ax, 79BAh	;@44CD0
	push	ax	;@44CD3
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@44CD4
	or	ax, ax	;@44CD9
	jne	@@9	;@44CDB
	push	ds	;@44CDD
	mov	ax, 79BAh	;@44CDE
	push	ax	;@44CE1
	mov	ax, 0ADh	;@44CE2
	push	ax	;@44CE5
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@44CE6
	add	sp, 6	;@44CEB
	jmp	short @@11	;@44CEE
@@9:	push	word ptr ds:[845Ah]	;@44CF0
	push	di	;@44CF4
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@44CF5
	inc	ax	;@44CFA
	add	di, ax	;@44CFB
@@10:	cmp	di, word ptr ds:[845Eh]	;@44CFD
	jb	@@8	;@44D01
@@11:	push	ds	;@44D03
	mov	ax, 845Ah	;@44D04
	push	ax	;@44D07
	push	ds	;@44D08
	mov	ax, 79BAh	;@44D09
	push	ax	;@44D0C
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@44D0D
	inc	ax	;@44D12
	push	ax	;@44D13
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@44D14
	mov	di, ax	;@44D19
	push	word ptr ds:[845Ah]	;@44D1B
	push	di	;@44D1F
	push	ds	;@44D20
	mov	ax, 79BAh	;@44D21
	push	ax	;@44D24
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@44D25
	inc	word ptr [bp-4]	;@44D2A
	push	si	;@44D2D
	nop	;@44D2E
	push	cs	;@44D2F
	call	L453F7	;@44D30
	mov	si, ax	;@44D33
	cmp	si, 29h	;@44D35
	je	@@13	;@44D38
	cmp	si, 2Ch	;@44D3A
	je	@@12	;@44D3D
	mov	ax, 0Dh	;@44D3F
	jmp	@@1	;@44D42
@@12:	mov	ax, 20h	;@44D45
	push	ax	;@44D48
	nop	;@44D49
	push	cs	;@44D4A
	call	L453F7	;@44D4B
	mov	si, ax	;@44D4E
	jmp	@@6	;@44D50
@@13:	mov	ax, 20h	;@44D53
	push	ax	;@44D56
	nop	;@44D57
	push	cs	;@44D58
	call	L453F7	;@44D59
	mov	si, ax	;@44D5C
	dec	word ptr ds:[84AEh]	;@44D5E
	mov	word ptr ds:[8470h], 69BAh	;@44D62
	mov	bx, word ptr ds:[8470h]	;@44D68
	mov	byte ptr [bx], 0	;@44D6C
	push	ds	;@44D6F
	mov	ax, 845Ah	;@44D70
	push	ax	;@44D73
	mov	ax, 1	;@44D74
	push	ax	;@44D77
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@44D78
	mov	di, ax	;@44D7D
	mov	es, word ptr ds:[845Ah]	;@44D7F
	mov	byte ptr es:[di], 0	;@44D83
	push	word ptr [bp-2]	;@44D87
	xor	ax, ax	;@44D8A
	push	ax	;@44D8C
	db	9Ah, 48h, 0, 50h, 3	; lcall 0x350, 0x48	;@44D8D
	mov	word ptr [bp-6], ds	;@44D92
	mov	word ptr [bp-8], 69BAh	;@44D95
	jmp	short @@17	;@44D9A
@@14:	les	bx, dword ptr [bp-8]	;@44D9C
	cmp	byte ptr es:[bx], 0FDh	;@44D9F
	jne	@@16	;@44DA3
	test	byte ptr es:[bx+1], 80h	;@44DA5
	je	@@15	;@44DAA
	cmp	byte ptr es:[bx+1], 0FBh	;@44DAC
	jb	@@16	;@44DB1
@@15:	push	ds	;@44DB3
	mov	ax, 1FB9h	;@44DB4
	push	ax	;@44DB7
	mov	ax, 59h	;@44DB8
	push	ax	;@44DBB
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@44DBC
	add	sp, 6	;@44DC1
	jmp	short @@18	;@44DC4
@@16:	inc	word ptr [bp-8]	;@44DC6
@@17:	les	bx, dword ptr [bp-8]	;@44DC9
	cmp	byte ptr es:[bx], 0	;@44DCC
	jne	@@14	;@44DD0
@@18:	push	cs	;@44DD2
	call	L44BBB	;@44DD3
	mov	word ptr [bp-6], ds	;@44DD6
	mov	word ptr [bp-8], ax	;@44DD9
	push	word ptr [bp-6]	;@44DDC
	push	word ptr [bp-8]	;@44DDF
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@44DE2
	mov	dx, word ptr [bp-6]	;@44DE7
	mov	bx, word ptr [bp-8]	;@44DEA
	add	bx, ax	;@44DED
	mov	word ptr [bp-0Ah], dx	;@44DEF
	mov	word ptr [bp-0Ch], bx	;@44DF2
	mov	ax, word ptr [bp-8]	;@44DF5
	inc	ax	;@44DF8
	cmp	ax, word ptr [bp-0Ch]	;@44DF9
	jae	@@19	;@44DFC
	mov	es, word ptr [bp-0Ah]	;@44DFE
	cmp	byte ptr es:[bx-1], 0FEh	;@44E01
	jne	@@19	;@44E06
	jmp	short @@20	;@44E08
@@19:	les	bx, dword ptr [bp-8]	;@44E0A
	cmp	byte ptr es:[bx], 0FEh	;@44E0D
	jne	@@21	;@44E11
@@20:	push	ds	;@44E13
	mov	ax, 1FB9h	;@44E14
	push	ax	;@44E17
	mov	ax, 59h	;@44E18
	push	ax	;@44E1B
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@44E1C
	add	sp, 6	;@44E21
@@21:	les	bx, dword ptr [bp-0Ch]	;@44E24
	mov	byte ptr es:[bx], 0FBh	;@44E27
	inc	word ptr [bp-0Ch]	;@44E2B
	les	bx, dword ptr [bp-0Ch]	;@44E2E
	mov	byte ptr es:[bx], 0	;@44E31
	push	ss	;@44E35
	lea	ax, [bp-2Eh]	;@44E36
	push	ax	;@44E39
	push	word ptr [bp-6]	;@44E3A
	push	word ptr [bp-8]	;@44E3D
	mov	al, byte ptr [bp-4]	;@44E40
	push	ax	;@44E43
	push	word ptr [bp-2]	;@44E44
	db	9Ah, 2Ah, 0, 60h, 3	; lcall 0x360, 0x2a	;@44E47
	mov	word ptr ds:[8460h], 0	;@44E4C
	mov	ax, word ptr [bp-2]	;@44E52
	mov	word ptr ds:[845Eh], ax	;@44E55
@@22:	pop	di	;@44E58
	pop	si	;@44E59
	mov	sp, bp	;@44E5A
	pop	bp	;@44E5C
	dec	bp	;@44E5D
	ret	2	;@44E5E
PARSE_UNDEF:	inc	bp	;@44E61
	push	bp	;@44E62
	mov	bp, sp	;@44E63
	push	si	;@44E65
	mov	si, word ptr [bp+4]	;@44E66
	mov	al, byte ptr [si+5BA1h]	;@44E69
	cbw	;@44E6D
	test	ax, 0Ch	;@44E6E
	jne	@@1	;@44E71
	cmp	si, 5Fh	;@44E73
	je	@@1	;@44E76
	mov	ax, 58h	;@44E78
	push	ax	;@44E7B
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@44E7C
	pop	cx	;@44E81
	push	si	;@44E82
	nop	;@44E83
	push	cs	;@44E84
	call	L455FB	;@44E85
	jmp	short @@3	;@44E88
@@1:	push	si	;@44E8A
	nop	;@44E8B
	push	cs	;@44E8C
	call	L451BE	;@44E8D
	push	ax	;@44E90
	call	CHECK_DIRECTIVE_END	;@44E91
	push	ds	;@44E94
	mov	ax, 79BAh	;@44E95
	push	ax	;@44E98
	db	9Ah, 2Ah, 0, 50h, 3	; lcall 0x350, 0x2a	;@44E99
	or	ax, ax	;@44E9E
	je	@@2	;@44EA0
	mov	ax, 58h	;@44EA2
	push	ax	;@44EA5
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@44EA6
	pop	cx	;@44EAB
@@2:	push	ds	;@44EAC
	mov	ax, 79BAh	;@44EAD
	push	ax	;@44EB0
	db	9Ah, 25h, 0, 60h, 3	; lcall 0x360, 0x25	;@44EB1
@@3:	pop	si	;@44EB6
	pop	bp	;@44EB7
	dec	bp	;@44EB8
	ret	2	;@44EB9
SAVE_LINE_MARKER:	inc	bp	;@44EBC
	push	bp	;@44EBD
	mov	bp, sp	;@44EBE
	push	si	;@44EC0
	push	ds	;@44EC1
	mov	ax, 8474h	;@44EC2
	push	ax	;@44EC5
	mov	ax, 4	;@44EC6
	push	ax	;@44EC9
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@44ECA
	mov	si, ax	;@44ECF
	mov	es, word ptr ds:[8474h]	;@44ED1
	mov	ax, word ptr [bp+4]	;@44ED5
	mov	word ptr es:[si], ax	;@44ED8
	mov	ax, word ptr ds:[79EFh]	;@44EDB
	mov	word ptr es:[si+2], ax	;@44EDE
	mov	ax, si	;@44EE2
	add	ax, 4	;@44EE4
	mov	word ptr ds:[8450h], ax	;@44EE7
	pop	si	;@44EEA
	pop	bp	;@44EEB
	dec	bp	;@44EEC
	ret	2	;@44EED
PARSE_CONDITIONAL:	inc	bp	;@44EF0
	push	bp	;@44EF1
	mov	bp, sp	;@44EF2
	push	si	;@44EF4
	mov	si, word ptr [bp+4]	;@44EF5
	dec	word ptr ds:[84AEh]	;@44EF8
	call	dword ptr ds:[8308h]	;@44EFC
	mov	si, ax	;@44F00
	dec	word ptr ds:[84AEh]	;@44F02
	or	si, si	;@44F06
	je	@@1	;@44F08
	mov	ax, word ptr ds:[8485h]	;@44F0A
	or	ax, word ptr ds:[8487h]	;@44F0D
	je	@@1	;@44F11
	jmp	short @@3	;@44F13
@@1:	mov	ax, 1	;@44F15
	push	ax	;@44F18
	xor	ax, ax	;@44F19
	push	ax	;@44F1B
	call	CONDITIONAL_SCAN	;@44F1C
	cmp	word ptr ds:[844Eh], 8	;@44F1F
	jne	@@2	;@44F24
	mov	ax, 2	;@44F26
	jmp	short @@4	;@44F29
@@2:	cmp	word ptr ds:[844Eh], 0Ah	;@44F2B
	jne	@@5	;@44F30
@@3:	mov	ax, 1	;@44F32
@@4:	push	ax	;@44F35
	call	SAVE_LINE_MARKER	;@44F36
@@5:	pop	si	;@44F39
	pop	bp	;@44F3A
	dec	bp	;@44F3B
	ret	2	;@44F3C
PARSE_IFDEF:	inc	bp	;@44F3F
	push	bp	;@44F40
	mov	bp, sp	;@44F41
	push	si	;@44F43
	push	di	;@44F44
	mov	si, word ptr [bp+6]	;@44F45
	mov	di, word ptr [bp+4]	;@44F48
	mov	al, byte ptr [si+5BA1h]	;@44F4B
	cbw	;@44F4F
	test	ax, 0Ch	;@44F50
	jne	@@3	;@44F53
	cmp	si, 5Fh	;@44F55
	je	@@3	;@44F58
	or	di, di	;@44F5A
	je	@@1	;@44F5C
	mov	ax, 35h	;@44F5E
	jmp	short @@2	;@44F61
@@1:	mov	ax, 36h	;@44F63
@@2:	push	ax	;@44F66
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@44F67
	pop	cx	;@44F6C
	push	si	;@44F6D
	nop	;@44F6E
	push	cs	;@44F6F
	call	L455FB	;@44F70
	jmp	short @@6	;@44F73
@@3:	push	si	;@44F75
	nop	;@44F76
	push	cs	;@44F77
	call	L451BE	;@44F78
	push	ax	;@44F7B
	call	CHECK_DIRECTIVE_END	;@44F7C
	push	ds	;@44F7F
	mov	ax, 79BAh	;@44F80
	push	ax	;@44F83
	db	9Ah, 20h, 0, 60h, 3	; lcall 0x360, 0x20	;@44F84
	cmp	ax, di	;@44F89
	jne	@@4	;@44F8B
	jmp	short @@6	;@44F8D
@@4:	mov	ax, 1	;@44F8F
	push	ax	;@44F92
	xor	ax, ax	;@44F93
	push	ax	;@44F95
	call	CONDITIONAL_SCAN	;@44F96
	cmp	word ptr ds:[844Eh], 8	;@44F99
	jne	@@5	;@44F9E
	mov	ax, 2	;@44FA0
	jmp	short @@7	;@44FA3
@@5:	cmp	word ptr ds:[844Eh], 0Ah	;@44FA5
	jne	@@8	;@44FAA
@@6:	mov	ax, 1	;@44FAC
@@7:	push	ax	;@44FAF
	call	SAVE_LINE_MARKER	;@44FB0
@@8:	pop	di	;@44FB3
	pop	si	;@44FB4
	pop	bp	;@44FB5
	dec	bp	;@44FB6
	ret	4	;@44FB7
PARSE_IFDEF_DIRECTIVE:	inc	bp	;@44FBA
	push	bp	;@44FBB
	mov	bp, sp	;@44FBC
	push	word ptr [bp+4]	;@44FBE
	mov	ax, 1	;@44FC1
	push	ax	;@44FC4
	call	PARSE_IFDEF	;@44FC5
	pop	bp	;@44FC8
	dec	bp	;@44FC9
	ret	2	;@44FCA
PARSE_IFNDEF_DIRECTIVE:	inc	bp	;@44FCD
	push	bp	;@44FCE
	mov	bp, sp	;@44FCF
	push	word ptr [bp+4]	;@44FD1
	xor	ax, ax	;@44FD4
	push	ax	;@44FD6
	call	PARSE_IFDEF	;@44FD7
	pop	bp	;@44FDA
	dec	bp	;@44FDB
	ret	2	;@44FDC
PARSE_ELSE:	inc	bp	;@44FDF
	push	bp	;@44FE0
	mov	bp, sp	;@44FE1
	push	si	;@44FE3
	mov	si, word ptr [bp+4]	;@44FE4
	cmp	word ptr ds:[8450h], 0	;@44FE7
	je	@@1	;@44FEC
	mov	bx, word ptr ds:[8450h]	;@44FEE
	mov	es, word ptr ds:[8474h]	;@44FF2
	cmp	word ptr es:[bx-4], 1	;@44FF6
	jne	@@1	;@44FFB
	push	si	;@44FFD
	call	CHECK_DIRECTIVE_END	;@44FFE
	xor	ax, ax	;@45001
	push	ax	;@45003
	push	ax	;@45004
	call	CONDITIONAL_SCAN	;@45005
	sub	word ptr ds:[8450h], 4	;@45008
	mov	word ptr ds:[847Ah], 0	;@4500D
	mov	ax, word ptr ds:[8450h]	;@45013
	mov	word ptr ds:[8478h], ax	;@45016
	jmp	short @@2	;@45019
@@1:	push	si	;@4501B
	nop	;@4501C
	push	cs	;@4501D
	call	L455FB	;@4501E
	mov	ax, 26h	;@45021
	push	ax	;@45024
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@45025
	pop	cx	;@4502A
@@2:	pop	si	;@4502B
	pop	bp	;@4502C
	dec	bp	;@4502D
	ret	2	;@4502E
PARSE_ELIF:	inc	bp	;@45031
	push	bp	;@45032
	mov	bp, sp	;@45033
	push	si	;@45035
	mov	si, word ptr [bp+4]	;@45036
	cmp	word ptr ds:[8450h], 0	;@45039
	je	@@2	;@4503E
	mov	bx, word ptr ds:[8450h]	;@45040
	mov	es, word ptr ds:[8474h]	;@45044
	cmp	word ptr es:[bx-4], 1	;@45048
	jne	@@2	;@4504D
	push	si	;@4504F
	nop	;@45050
	push	cs	;@45051
	call	L455FB	;@45052
@@1:	mov	ax, 1	;@45055
	push	ax	;@45058
	push	ax	;@45059
	call	CONDITIONAL_SCAN	;@4505A
	cmp	word ptr ds:[844Eh], 0Ah	;@4505D
	je	@@1	;@45062
	cmp	word ptr ds:[844Eh], 8	;@45064
	je	@@1	;@45069
	sub	word ptr ds:[8450h], 4	;@4506B
	mov	word ptr ds:[847Ah], 0	;@45070
	mov	ax, word ptr ds:[8450h]	;@45076
	mov	word ptr ds:[8478h], ax	;@45079
	jmp	short @@3	;@4507C
@@2:	push	si	;@4507E
	nop	;@4507F
	push	cs	;@45080
	call	L455FB	;@45081
	mov	ax, 25h	;@45084
	push	ax	;@45087
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@45088
	pop	cx	;@4508D
@@3:	pop	si	;@4508E
	pop	bp	;@4508F
	dec	bp	;@45090
	ret	2	;@45091
PARSE_ENDIF:	inc	bp	;@45094
	push	bp	;@45095
	mov	bp, sp	;@45096
	cmp	word ptr ds:[8450h], 0	;@45098
	je	@@1	;@4509D
	sub	word ptr ds:[8450h], 4	;@4509F
	mov	word ptr ds:[847Ah], 0	;@450A4
	mov	ax, word ptr ds:[8450h]	;@450AA
	mov	word ptr ds:[8478h], ax	;@450AD
	jmp	short @@2	;@450B0
@@1:	mov	ax, 27h	;@450B2
	push	ax	;@450B5
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@450B6
	pop	cx	;@450BB
@@2:	push	word ptr [bp+4]	;@450BC
	call	CHECK_DIRECTIVE_END	;@450BF
	pop	bp	;@450C2
	dec	bp	;@450C3
	ret	2	;@450C4
BCC_PARSE_LINE:	inc	bp	;@450C7
	push	bp	;@450C8
	mov	bp, sp	;@450C9
	dec	sp	;@450CB
	dec	sp	;@450CC
	push	si	;@450CD
	push	di	;@450CE
	mov	word ptr ds:[8470h], 69BAh	;@450CF
	dec	word ptr ds:[84AEh]	;@450D5
	xor	ax, ax	;@450D9
	push	ax	;@450DB
	mov	ax, 1	;@450DC
	push	ax	;@450DF
	db	9Ah, 48h, 0, 50h, 3	; lcall 0x350, 0x48	;@450E0
	mov	word ptr ds:[8470h], 69BAh	;@450E5
	push	cs	;@450EB
	call	L44BBB	;@450EC
	mov	si, ax	;@450EF
	mov	word ptr [bp-2], 0	;@450F1
	mov	al, byte ptr [si]	;@450F6
	cbw	;@450F8
	mov	bx, ax	;@450F9
	mov	al, byte ptr [bx+5BA1h]	;@450FB
	cbw	;@450FF
	test	ax, 2	;@45100
	jne	@@2	;@45103
	push	ds	;@45105
	mov	ax, 1FE6h	;@45106
	push	ax	;@45109
	mov	ax, 59h	;@4510A
	push	ax	;@4510D
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@4510E
	add	sp, 6	;@45113
	jmp	@@8	;@45116
@@1:	mov	ax, word ptr [bp-2]	;@45119
	mov	dx, 0Ah	;@4511C
	imul	dx	;@4511F
	push	ax	;@45121
	mov	al, byte ptr [si]	;@45122
	cbw	;@45124
	pop	dx	;@45125
	add	dx, ax	;@45126
	add	dx, -30h	;@45128
	mov	word ptr [bp-2], dx	;@4512B
	inc	si	;@4512E
@@2:	mov	al, byte ptr [si]	;@4512F
	cbw	;@45131
	mov	bx, ax	;@45132
	mov	al, byte ptr [bx+5BA1h]	;@45134
	cbw	;@45138
	test	ax, 2	;@45139
	jne	@@1	;@4513C
	jmp	short @@4	;@4513E
@@3:	inc	si	;@45140
@@4:	cmp	byte ptr [si], 20h	;@45141
	je	@@3	;@45144
	cmp	byte ptr [si], 0	;@45146
	je	@@7	;@45149
	push	ds	;@4514B
	push	si	;@4514C
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4514D
	mov	dx, si	;@45152
	add	dx, ax	;@45154
	dec	dx	;@45156
	mov	di, dx	;@45157
	cmp	byte ptr [si], 22h	;@45159
	jne	@@5	;@4515C
	cmp	byte ptr [di], 22h	;@4515E
	je	@@6	;@45161
@@5:	mov	ax, 11h	;@45163
	push	ax	;@45166
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@45167
	pop	cx	;@4516C
	jmp	short @@8	;@4516D
@@6:	inc	si	;@4516F
	mov	byte ptr [di], 0	;@45170
	push	word ptr ds:[7A62h]	;@45173
	push	word ptr ds:[68E0h]	;@45177
	push	ds	;@4517B
	push	si	;@4517C
	db	9Ah, 0Ah, 0, 18h, 1	; lcall 0x118, 0xa	;@4517D
	or	ax, ax	;@45182
	je	@@7	;@45184
	push	ds	;@45186
	mov	ax, 7A62h	;@45187
	push	ax	;@4518A
	push	ds	;@4518B
	push	si	;@4518C
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4518D
	inc	ax	;@45192
	push	ax	;@45193
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@45194
	mov	word ptr ds:[68E0h], ax	;@45199
	push	word ptr ds:[7A62h]	;@4519C
	push	word ptr ds:[68E0h]	;@451A0
	push	ds	;@451A4
	push	si	;@451A5
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@451A6
@@7:	mov	ax, word ptr [bp-2]	;@451AB
	dec	ax	;@451AE
	mov	word ptr ds:[79EFh], ax	;@451AF
	mov	word ptr ds:[68DAh], ax	;@451B2
@@8:	pop	di	;@451B5
	pop	si	;@451B6
	mov	sp, bp	;@451B7
	pop	bp	;@451B9
	dec	bp	;@451BA
	ret	2	;@451BB
L451BE:	push	bp	;@451BE
	mov	bp, sp	;@451BF
	sub	sp, 4	;@451C1
	mov	word ptr [bp-2], ds	;@451C4
	mov	word ptr [bp-4], 79BAh	;@451C7
	jmp	short @@5	;@451CC
@@1:	mov	al, byte ptr ds:[171Bh]	;@451CE
	cbw	;@451D1
	add	ax, 79BAh	;@451D2
	cmp	ax, word ptr [bp-4]	;@451D5
	jbe	@@2	;@451D8
	les	bx, dword ptr [bp-4]	;@451DA
	mov	al, byte ptr [bp+6]	;@451DD
	mov	byte ptr es:[bx], al	;@451E0
	inc	word ptr [bp-4]	;@451E3
@@2:	mov	ax, word ptr ds:[84AEh]	;@451E6
	cmp	ax, word ptr ds:[84A8h]	;@451E9
	jb	@@3	;@451ED
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@451EF
	jmp	short @@4	;@451F4
@@3:	mov	bx, word ptr ds:[8498h]	;@451F6
	mov	es, word ptr [bx]	;@451FA
	mov	bx, word ptr ds:[84AEh]	;@451FC
	inc	word ptr ds:[84AEh]	;@45200
	mov	al, byte ptr es:[bx]	;@45204
@@4:	mov	ah, 0	;@45207
	mov	word ptr [bp+6], ax	;@45209
@@5:	mov	bx, word ptr [bp+6]	;@4520C
	test	byte ptr [bx+5BA1h], 0Eh	;@4520F
	jne	@@1	;@45214
	cmp	word ptr [bp+6], 5Fh	;@45216
	je	@@1	;@4521A
	les	bx, dword ptr [bp-4]	;@4521C
	mov	byte ptr es:[bx], 0	;@4521F
	mov	ax, word ptr [bp+6]	;@45223
	mov	sp, bp	;@45226
	pop	bp	;@45228
	retf	2	;@45229
CONDITIONAL_SCAN:	inc	bp	;@4522C
	push	bp	;@4522D
	mov	bp, sp	;@4522E
	sub	sp, 4	;@45230
	push	si	;@45233
	push	di	;@45234
	mov	di, word ptr [bp+6]	;@45235
	mov	ax, word ptr ds:[79EFh]	;@45238
	mov	word ptr [bp-4], ax	;@4523B
	xor	si, si	;@4523E
@@1:	mov	ax, word ptr ds:[84AEh]	;@45240
	cmp	ax, word ptr ds:[84A8h]	;@45243
	jb	@@2	;@45247
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@45249
	jmp	short @@3	;@4524E
@@2:	mov	bx, word ptr ds:[8498h]	;@45250
	mov	es, word ptr [bx]	;@45254
	mov	bx, word ptr ds:[84AEh]	;@45256
	inc	word ptr ds:[84AEh]	;@4525A
	mov	al, byte ptr es:[bx]	;@4525E
@@3:	mov	ah, 0	;@45261
	push	ax	;@45263
	nop	;@45264
	push	cs	;@45265
	call	L453F7	;@45266
	mov	word ptr [bp-2], ax	;@45269
	cmp	word ptr [bp-2], 1Ah	;@4526C
	jne	@@4	;@45270
	push	word ptr [bp-4]	;@45272
	mov	ax, 2Ah	;@45275
	push	ax	;@45278
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@45279
	pop	cx	;@4527E
	pop	cx	;@4527F
	jmp	@@24	;@45280
@@4:	cmp	word ptr [bp-2], 23h	;@45283
	je	@@5	;@45287
	jmp	@@19	;@45289
@@5:	xor	ax, ax	;@4528C
	push	ax	;@4528E
	push	cs	;@4528F
	call	L442AF	;@45290
	cmp	word ptr ds:[844Eh], 7	;@45293
	je	@@6	;@45298
	cmp	word ptr ds:[844Eh], 4	;@4529A
	je	@@6	;@4529F
	cmp	word ptr ds:[844Eh], 5	;@452A1
	jne	@@7	;@452A6
@@6:	inc	si	;@452A8
	jmp	short @@16	;@452A9
@@7:	cmp	word ptr ds:[844Eh], 6	;@452AB
	jne	@@8	;@452B0
	jmp	short @@9	;@452B2
@@8:	cmp	word ptr ds:[844Eh], 8	;@452B4
	jne	@@12	;@452B9
	or	si, si	;@452BB
	jne	@@12	;@452BD
	or	di, di	;@452BF
	je	@@11	;@452C1
	cmp	word ptr [bp+4], 0	;@452C3
	jne	@@10	;@452C7
@@9:	dec	si	;@452C9
	jmp	short @@16	;@452CA
@@10:	xor	di, di	;@452CC
	jmp	short @@16	;@452CE
@@11:	mov	ax, 26h	;@452D0
	push	ax	;@452D3
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@452D4
	pop	cx	;@452D9
	jmp	short @@16	;@452DA
@@12:	cmp	word ptr ds:[844Eh], 0Ah	;@452DC
	jne	@@16	;@452E1
	or	si, si	;@452E3
	jne	@@16	;@452E5
	or	di, di	;@452E7
	jne	@@13	;@452E9
	mov	ax, 25h	;@452EB
	push	ax	;@452EE
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@452EF
	pop	cx	;@452F4
	jmp	short @@16	;@452F5
@@13:	cmp	word ptr [bp+4], 0	;@452F7
	jne	@@16	;@452FB
	dec	word ptr ds:[84AEh]	;@452FD
	call	dword ptr ds:[8308h]	;@45301
	or	ax, ax	;@45305
	jne	@@14	;@45307
	jmp	@@1	;@45309
@@14:	mov	ax, word ptr ds:[8485h]	;@4530C
	or	ax, word ptr ds:[8487h]	;@4530F
	jne	@@15	;@45313
	jmp	@@1	;@45315
@@15:	jmp	short @@23	;@45318
@@16:	mov	ax, word ptr ds:[84AEh]	;@4531A
	cmp	ax, word ptr ds:[84A8h]	;@4531D
	jb	@@17	;@45321
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@45323
	jmp	short @@18	;@45328
@@17:	mov	bx, word ptr ds:[8498h]	;@4532A
	mov	es, word ptr [bx]	;@4532E
	mov	bx, word ptr ds:[84AEh]	;@45330
	inc	word ptr ds:[84AEh]	;@45334
	mov	al, byte ptr es:[bx]	;@45338
@@18:	mov	ah, 0	;@4533B
	mov	word ptr [bp-2], ax	;@4533D
@@19:	push	word ptr [bp-2]	;@45340
	nop	;@45343
	push	cs	;@45344
	call	L455FB	;@45345
	mov	ax, word ptr ds:[84AEh]	;@45348
	cmp	ax, word ptr ds:[84A8h]	;@4534B
	jb	@@20	;@4534F
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@45351
	jmp	short @@21	;@45356
@@20:	mov	bx, word ptr ds:[8498h]	;@45358
	mov	es, word ptr [bx]	;@4535C
	mov	bx, word ptr ds:[84AEh]	;@4535E
	inc	word ptr ds:[84AEh]	;@45362
	mov	al, byte ptr es:[bx]	;@45366
@@21:	mov	ah, 0	;@45369
	mov	word ptr [bp-2], ax	;@4536B
	or	si, si	;@4536E
	jl	@@23	;@45370
	cmp	word ptr [bp-2], 0Ah	;@45372
	je	@@22	;@45376
	cmp	word ptr [bp-2], 0Dh	;@45378
	je	@@22	;@4537C
	jmp	@@1	;@4537E
@@22:	mov	al, byte ptr [bp-2]	;@45381
	push	ax	;@45384
	db	9Ah, 4Dh, 0, 50h, 3	; lcall 0x350, 0x4d	;@45385
	jmp	@@1	;@4538A
@@23:	dec	word ptr ds:[84AEh]	;@4538D
@@24:	pop	di	;@45391
	pop	si	;@45392
	mov	sp, bp	;@45393
	pop	bp	;@45395
	dec	bp	;@45396
	ret	4	;@45397
	push	bp	;@4539A
	mov	bp, sp	;@4539B
	cmp	word ptr ds:[8470h], 79B9h	;@4539D
	jae	@@25	;@453A3
	mov	bx, word ptr ds:[8470h]	;@453A5
	mov	al, byte ptr [bp+6]	;@453A9
	mov	byte ptr [bx], al	;@453AC
	inc	word ptr ds:[8470h]	;@453AE
@@25:	mov	bx, word ptr ds:[8470h]	;@453B2
	mov	byte ptr [bx], 0	;@453B6
	pop	bp	;@453B9
	retf	2	;@453BA
SCAN_EMIT:	push	bp	;@453BD
	mov	bp, sp	;@453BE
	mov	dl, byte ptr [bp+6]	;@453C0
	cmp	word ptr ds:[8470h], 79B8h	;@453C3
	jae	@@2	;@453C9
	test	dl, 80h	;@453CB
	je	@@1	;@453CE
	cmp	dl, 0FBh	;@453D0
	je	@@1	;@453D3
	mov	bx, word ptr ds:[8470h]	;@453D5
	mov	byte ptr [bx], 0FFh	;@453D9
	inc	word ptr ds:[8470h]	;@453DC
@@1:	mov	bx, word ptr ds:[8470h]	;@453E0
	mov	al, dl	;@453E4
	mov	byte ptr [bx], al	;@453E6
	inc	word ptr ds:[8470h]	;@453E8
@@2:	mov	bx, word ptr ds:[8470h]	;@453EC
	mov	byte ptr [bx], 0	;@453F0
	pop	bp	;@453F3
	retf	2	;@453F4
L453F7:	push	bp	;@453F7
	mov	bp, sp	;@453F8
@@1:	cmp	word ptr [bp+6], 2Fh	;@453FA
	jne	@@6	;@453FE
	mov	ax, word ptr ds:[84AEh]	;@45400
	cmp	ax, word ptr ds:[84A8h]	;@45403
	jb	@@2	;@45407
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@45409
	jmp	short @@3	;@4540E
@@2:	mov	bx, word ptr ds:[8498h]	;@45410
	mov	es, word ptr [bx]	;@45414
	mov	bx, word ptr ds:[84AEh]	;@45416
	inc	word ptr ds:[84AEh]	;@4541A
	mov	al, byte ptr es:[bx]	;@4541E
@@3:	mov	ah, 0	;@45421
	mov	word ptr [bp+6], ax	;@45423
	cmp	word ptr [bp+6], 2Ah	;@45426
	jne	@@4	;@4542A
	nop	;@4542C
	push	cs	;@4542D
	call	L45713	;@4542E
	jmp	short @@11	;@45431
@@4:	cmp	byte ptr ds:[1715h], 1	;@45433
	je	@@5	;@45438
	cmp	word ptr [bp+6], 2Fh	;@4543A
	jne	@@5	;@4543E
	nop	;@45440
	push	cs	;@45441
	call	L457C6	;@45442
	jmp	short @@11	;@45445
@@5:	dec	word ptr ds:[84AEh]	;@45447
	mov	ax, 2Fh	;@4544B
	jmp	@@15	;@4544E
@@6:	cmp	word ptr [bp+6], 5Ch	;@45451
	jne	@@10	;@45455
	mov	ax, word ptr ds:[84AEh]	;@45457
	cmp	ax, word ptr ds:[84A8h]	;@4545A
	jb	@@7	;@4545E
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@45460
	jmp	short @@8	;@45465
@@7:	mov	bx, word ptr ds:[8498h]	;@45467
	mov	es, word ptr [bx]	;@4546B
	mov	bx, word ptr ds:[84AEh]	;@4546D
	inc	word ptr ds:[84AEh]	;@45471
	mov	al, byte ptr es:[bx]	;@45475
@@8:	mov	ah, 0	;@45478
	mov	word ptr [bp+6], ax	;@4547A
	mov	bx, word ptr [bp+6]	;@4547D
	cmp	byte ptr [bx+2121h], 0ECh	;@45480
	jne	@@9	;@45485
	mov	al, byte ptr [bp+6]	;@45487
	push	ax	;@4548A
	db	9Ah, 4Dh, 0, 50h, 3	; lcall 0x350, 0x4d	;@4548B
	jmp	short @@11	;@45490
@@9:	dec	word ptr ds:[84AEh]	;@45492
	mov	ax, 5Ch	;@45496
	jmp	short @@15	;@45499
@@10:	mov	bx, word ptr [bp+6]	;@4549B
	cmp	byte ptr [bx+2121h], 0F7h	;@4549E
	jne	@@14	;@454A3
@@11:	mov	ax, word ptr ds:[84AEh]	;@454A5
	cmp	ax, word ptr ds:[84A8h]	;@454A8
	jb	@@12	;@454AC
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@454AE
	jmp	short @@13	;@454B3
@@12:	mov	bx, word ptr ds:[8498h]	;@454B5
	mov	es, word ptr [bx]	;@454B9
	mov	bx, word ptr ds:[84AEh]	;@454BB
	inc	word ptr ds:[84AEh]	;@454BF
	mov	al, byte ptr es:[bx]	;@454C3
@@13:	mov	ah, 0	;@454C6
	mov	word ptr [bp+6], ax	;@454C8
	jmp	@@1	;@454CB
@@14:	mov	ax, word ptr [bp+6]	;@454CE
@@15:	pop	bp	;@454D1
	retf	2	;@454D2
CHECK_DIRECTIVE_END:	inc	bp	;@454D5
	push	bp	;@454D6
	mov	bp, sp	;@454D7
	dec	sp	;@454D9
	dec	sp	;@454DA
	mov	ax, word ptr [bp+4]	;@454DB
	mov	word ptr [bp-2], ax	;@454DE
	mov	cx, 7	;@454E1
	mov	bx, 134Fh	;@454E4
@@1:	mov	ax, word ptr cs:[bx]	;@454E7
	cmp	ax, word ptr [bp-2]	;@454EA
	je	@@2	;@454ED
	inc	bx	;@454EF
	inc	bx	;@454F0
	loop	@@1	;@454F1
	jmp	@@3	;@454F3
@@2:	jmp	word ptr cs:[bx+0Eh]	;@454F6
	db	0FFh, 0Eh, 0AEh, 84h, 0E9h, 0D7h, 0, 0A1h, 0AEh, 84h, 3Bh, 6, 0A8h	;@454FA
	db	84h, 72h, 7, 9Ah, 3Eh, 0, 58h, 3, 0EBh, 11h, 8Bh, 1Eh, 98h, 84h
	db	8Eh, 7, 8Bh, 1Eh, 0AEh, 84h, 0FFh, 6, 0AEh, 84h, 26h, 8Ah, 7, 0B4h
	db	0, 89h, 46h, 4, 83h, 7Eh, 4, 2Ah, 75h, 8, 90h, 0Eh, 0E8h, 0E1h
	db	1, 0EBh, 7Bh, 90h, 80h, 3Eh, 15h, 17h, 1, 74h, 0Dh, 83h, 7Eh, 4
	db	2Fh, 75h, 7, 90h, 0Eh, 0E8h, 7Fh, 2, 0EBh, 66h, 0FFh, 0Eh, 0AEh
	db	84h, 0EBh, 60h, 0A1h, 0AEh, 84h, 3Bh, 6, 0A8h, 84h, 72h, 7, 9Ah
	db	3Eh, 0, 58h, 3, 0EBh, 11h, 8Bh, 1Eh, 98h, 84h, 8Eh, 7, 8Bh, 1Eh
	db	0AEh, 84h, 0FFh, 6, 0AEh, 84h, 26h, 8Ah, 7, 0B4h, 0, 89h, 46h
	db	4, 83h, 7Eh, 4, 0Ah, 74h, 6, 83h, 7Eh, 4, 0Dh, 75h, 2Eh, 8Ah, 46h
	db	4, 50h, 9Ah, 4Dh, 0, 50h, 3, 0EBh, 23h
@@3:	cmp	byte ptr ds:[1715h], 1	;@4558C
	jne	@@4	;@45591
	push	word ptr [bp+4]	;@45593
	push	word ptr [bp+4]	;@45596
	mov	ax, 37h	;@45599
	push	ax	;@4559C
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@4559D
	add	sp, 6	;@455A2
@@4:	push	word ptr [bp+4]	;@455A5
	nop	;@455A8
	push	cs	;@455A9
	call	L455FB	;@455AA
	jmp	short @@5	;@455AD
	db	0A1h, 0AEh, 84h, 3Bh, 6, 0A8h, 84h, 72h, 7, 9Ah, 3Eh, 0, 58h, 3	;@455AF
	db	0EBh, 11h, 8Bh, 1Eh, 98h, 84h, 8Eh, 7, 8Bh, 1Eh, 0AEh, 84h, 0FFh
	db	6, 0AEh, 84h, 26h, 8Ah, 7, 0B4h, 0, 89h, 46h, 4, 0E9h, 3, 0FFh
@@5:	mov	sp, bp	;@455D8
	pop	bp	;@455DA
	dec	bp	;@455DB
	ret	2	;@455DC
	db	9, 0, 0Ah, 0, 0Dh, 0, 1Ah, 0, 20h, 0, 2Fh, 0, 5Ch, 0, 1Fh, 13h	;@455DF
	db	6Ah, 12h, 6Ah, 12h, 48h, 13h, 1Fh, 13h, 71h, 12h, 0BFh, 12h
L455FB:	push	bp	;@455FB
	mov	bp, sp	;@455FC
	dec	sp	;@455FE
	dec	sp	;@455FF
@@1:	mov	ax, word ptr [bp+6]	;@45600
	mov	word ptr [bp-2], ax	;@45603
	mov	cx, 7	;@45606
	mov	bx, 1467h	;@45609
@@2:	mov	ax, word ptr cs:[bx]	;@4560C
	cmp	ax, word ptr [bp-2]	;@4560F
	je	@@3	;@45612
	inc	bx	;@45614
	inc	bx	;@45615
	loop	@@2	;@45616
	jmp	@@4	;@45618
@@3:	jmp	word ptr cs:[bx+0Eh]	;@4561B
	db	0FFh, 0Eh, 0AEh, 84h, 0E9h, 0CBh, 0, 0A1h, 0AEh, 84h, 3Bh, 6, 0A8h	;@4561F
	db	84h, 72h, 7, 9Ah, 3Eh, 0, 58h, 3, 0EBh, 11h, 8Bh, 1Eh, 98h, 84h
	db	8Eh, 7, 8Bh, 1Eh, 0AEh, 84h, 0FFh, 6, 0AEh, 84h, 26h, 8Ah, 7, 0B4h
	db	0, 89h, 46h, 6, 83h, 7Eh, 6, 2Ah, 75h, 7, 90h, 0Eh, 0E8h, 0BCh
	db	0, 0EBh, 6Fh, 80h, 3Eh, 15h, 17h, 1, 74h, 0Dh, 83h, 7Eh, 6, 2Fh
	db	75h, 7, 90h, 0Eh, 0E8h, 5Bh, 1, 0EBh, 5Bh, 0FFh, 0Eh, 0AEh, 84h
	db	0EBh, 55h, 0A1h, 0AEh, 84h, 3Bh, 6, 0A8h, 84h, 72h, 7, 9Ah, 3Eh
	db	0, 58h, 3, 0EBh, 11h, 8Bh, 1Eh, 98h, 84h, 8Eh, 7, 8Bh, 1Eh, 0AEh
	db	84h, 0FFh, 6, 0AEh, 84h, 26h, 8Ah, 7, 0B4h, 0, 89h, 46h, 6, 83h
	db	7Eh, 6, 0Ah, 74h, 6, 83h, 7Eh, 6, 0Dh, 75h, 23h, 8Ah, 46h, 6, 50h
	db	9Ah, 4Dh, 0, 50h, 3, 0EBh, 18h, 8Ah, 46h, 6, 50h, 0FFh, 36h, 3Eh
	db	1Fh, 0FFh, 36h, 3Ch, 1Fh, 33h, 0C0h, 50h, 9Ah, 2Ah, 0, 58h, 3
	db	0Bh, 0C0h, 74h, 29h
@@4:	mov	ax, word ptr ds:[84AEh]	;@456C8
	cmp	ax, word ptr ds:[84A8h]	;@456CB
	jb	@@5	;@456CF
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@456D1
	jmp	short @@6	;@456D6
@@5:	mov	bx, word ptr ds:[8498h]	;@456D8
	mov	es, word ptr [bx]	;@456DC
	mov	bx, word ptr ds:[84AEh]	;@456DE
	inc	word ptr ds:[84AEh]	;@456E2
	mov	al, byte ptr es:[bx]	;@456E6
@@6:	mov	ah, 0	;@456E9
	mov	word ptr [bp+6], ax	;@456EB
	jmp	@@1	;@456EE
	db	8Bh, 0E5h, 5Dh, 0CAh, 2, 0, 0Ah, 0, 0Dh, 0, 1Ah, 0, 22h, 0, 27h	;@456F1
	db	0, 2Fh, 0, 5Ch, 0, 8Fh, 13h, 8Fh, 13h, 61h, 14h, 20h, 14h, 20h
	db	14h, 96h, 13h, 0E3h, 13h
L45713:	push	bp	;@45713
	mov	bp, sp	;@45714
	push	si	;@45716
	push	di	;@45717
	mov	bx, word ptr ds:[79EFh]	;@45718
	xor	cx, cx	;@4571C
@@1:	push	ds	;@4571E
	pop	es	;@4571F
	mov	si, word ptr ds:[84AEh]	;@45720
	mov	dx, word ptr ds:[84A8h]	;@45724
	mov	di, word ptr ds:[8498h]	;@45728
	mov	ds, word ptr [di]	;@4572C
	cld	;@4572E
@@2:	cmp	si, dx	;@4572F
	jae	@@7	;@45731
	lodsb	;@45733
@@3:	cmp	al, 2Ah	;@45734
	je	@@5	;@45736
	cmp	al, 2Fh	;@45738
	je	@@10	;@4573A
	cmp	al, 1Ah	;@4573C
	je	@@13	;@4573E
	cmp	al, 0Dh	;@45740
	je	@@4	;@45742
	cmp	al, 0Ah	;@45744
	jne	@@2	;@45746
@@4:	push	es	;@45748
	pop	ds	;@45749
	mov	word ptr ds:[84AEh], si	;@4574A
	push	bx	;@4574E
	push	cx	;@4574F
	cbw	;@45750
	push	ax	;@45751
	db	9Ah, 4Dh, 0, 50h, 3	; lcall 0x350, 0x4d	;@45752
	pop	cx	;@45757
	pop	bx	;@45758
	jmp	@@1	;@45759
@@5:	cmp	si, dx	;@4575B
	jae	@@8	;@4575D
	lodsb	;@4575F
@@6:	cmp	al, 2Fh	;@45760
	jne	@@3	;@45762
	dec	cx	;@45764
	jge	@@2	;@45765
	push	es	;@45767
	pop	ds	;@45768
	mov	word ptr ds:[84AEh], si	;@45769
	jmp	@@14	;@4576D
@@7:	call	@@12	;@45770
	jmp	@@3	;@45773
@@8:	call	@@12	;@45775
	jmp	@@6	;@45778
@@9:	call	@@12	;@4577A
	jmp	short @@11	;@4577D
@@10:	cmp	byte ptr es:[1717h], 0	;@4577F
	je	@@2	;@45785
	cmp	si, dx	;@45787
	jae	@@9	;@45789
	lodsb	;@4578B
@@11:	cmp	al, 2Ah	;@4578C
	jne	@@3	;@4578E
	inc	cx	;@45790
	jmp	@@2	;@45791
@@12:	push	es	;@45793
	pop	ds	;@45794
	mov	word ptr ds:[84AEh], si	;@45795
	push	bx	;@45799
	push	cx	;@4579A
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@4579B
	pop	cx	;@457A0
	pop	bx	;@457A1
	push	ds	;@457A2
	pop	es	;@457A3
	mov	si, word ptr ds:[84AEh]	;@457A4
	mov	dx, word ptr ds:[84A8h]	;@457A8
	mov	di, word ptr ds:[8498h]	;@457AC
	mov	ds, word ptr [di]	;@457B0
	cld	;@457B2
	ret	;@457B3
@@13:	push	es	;@457B4
	pop	ds	;@457B5
	push	bx	;@457B6
	mov	ax, 29h	;@457B7
	push	ax	;@457BA
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@457BB
	pop	cx	;@457C0
	pop	cx	;@457C1
@@14:	pop	di	;@457C2
	pop	si	;@457C3
	pop	bp	;@457C4
	retf	;@457C5
L457C6:	push	bp	;@457C6
	mov	bp, sp	;@457C7
	push	si	;@457C9
	push	di	;@457CA
	mov	bx, word ptr ds:[79EFh]	;@457CB
	push	ds	;@457CF
	pop	es	;@457D0
	mov	si, word ptr ds:[84AEh]	;@457D1
	mov	dx, word ptr ds:[84A8h]	;@457D5
	mov	di, word ptr ds:[8498h]	;@457D9
	mov	ds, word ptr [di]	;@457DD
	cld	;@457DF
@@1:	cmp	si, dx	;@457E0
	jae	@@4	;@457E2
	lodsb	;@457E4
@@2:	cmp	al, 1Ah	;@457E5
	je	@@5	;@457E7
	cmp	al, 0Dh	;@457E9
	je	@@3	;@457EB
	cmp	al, 0Ah	;@457ED
	jne	@@1	;@457EF
@@3:	push	es	;@457F1
	pop	ds	;@457F2
	dec	si	;@457F3
	mov	word ptr ds:[84AEh], si	;@457F4
	jmp	short @@6	;@457F8
@@4:	push	es	;@457FA
	pop	ds	;@457FB
	mov	word ptr ds:[84AEh], si	;@457FC
	push	bx	;@45800
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@45801
	pop	bx	;@45806
	push	ds	;@45807
	pop	es	;@45808
	mov	si, word ptr ds:[84AEh]	;@45809
	mov	dx, word ptr ds:[84A8h]	;@4580D
	mov	di, word ptr ds:[8498h]	;@45811
	mov	ds, word ptr [di]	;@45815
	cld	;@45817
	jmp	@@2	;@45818
@@5:	push	es	;@4581A
	pop	ds	;@4581B
	push	bx	;@4581C
	mov	ax, 29h	;@4581D
	push	ax	;@45820
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@45821
	pop	cx	;@45826
	pop	cx	;@45827
@@6:	pop	di	;@45828
	pop	si	;@45829
	pop	bp	;@4582A
	retf	;@4582B
	push	bp	;@4582C
	mov	bp, sp	;@4582D
	pop	bp	;@4582F
	retf	2	;@45830
O105	ends

G45833	segment byte public 'CODE'
	db	16h, 0, 98h, 0, 0DDh, 0, 25h, 1, 0F2h, 1, 2Ah, 2, 3Bh, 2, 0BCh	;@45833
	db	2, 13h, 3, 1Eh, 3, 97h, 3, 0D9h, 3, 0F7h, 3, 13h, 4, 7Fh, 4, 10h
	db	5, 1Ah, 5, 40h, 5, 58h, 5, 62h, 5, 7Ch, 5, 8Bh, 5, 0B9h, 5, 0C3h
	db	5, 0D8h, 5, 0FBh, 5, 33h, 6, 41h, 6, 8Eh, 6, 0E4h, 6, 10h, 7, 3Dh
	db	7, 4Bh, 7, 90h, 7, 0E4h, 7, 47h, 8, 55h, 8, 70h, 8, 0A7h, 8, 0C9h
	db	8, 0D5h, 8, 0FCh, 8, 9, 9, 18h, 9, 20h, 9, 43h, 9, 9Ch, 9, 0B8h
	db	9, 0C5h, 9, 0D5h, 9, 0E7h, 9, 0FCh, 9, 47h, 0Ah, 59h, 0Ah, 68h
	db	0Ah, 80h, 0Ah, 87h, 0Ah, 98h, 0Ah, 0EBh, 0Ah, 0, 0Bh, 2Fh, 0Bh
	db	55h, 0Bh, 8Fh, 0Bh, 0BAh, 0Bh, 0EFh, 0Bh, 0Ch, 0Ch, 19h, 0Ch, 24h
	db	0Ch, 3Dh, 0Ch, 0DAh, 0Ch, 0F7h, 0Ch, 98h, 0Dh, 0FBh, 0Dh, 29h
	db	0Eh, 53h, 0Eh, 81h, 0Eh, 0C0h, 0Eh, 0DAh, 0Eh, 0F0h, 0Eh, 0, 0Fh
	db	7, 0Fh, 19h, 0Fh, 62h, 0Fh, 0BCh, 0Fh, 0ECh, 0Fh, 47h, 10h, 62h
	db	10h, 96h, 10h, 0C4h, 10h, 0F8h, 10h, 7Ch, 11h, 0D3h, 11h, 0FEh
	db	11h, 21h, 12h, 7Dh, 12h, 0CBh, 12h, 0F8h, 12h, 10h, 13h, 2Bh, 13h
	db	0A2h, 13h, 0EFh, 13h, 1Ch, 14h, 32h, 14h, 44h, 14h, 0C5h, 14h
	db	0Eh, 15h, 2Eh, 15h, 74h, 15h, 94h, 15h, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0
G45833	ends

O106	segment para public 'CODE'
	assume	cs:O106
LEXER_POOL_INIT:	push	bp	;@45970
	mov	bp, sp	;@45971
	mov	al, byte ptr ds:[7A42h]	;@45973
	push	ax	;@45976
	db	9Ah, 0EEh, 2Dh, 10h, 0	; lcall 0x10, 0x2dee	;@45977
	mov	ax, 1	;@4597C
	mov	word ptr ds:[845Ch], ax	;@4597F
	mov	word ptr ds:[845Eh], ax	;@45982
	mov	word ptr ds:[8460h], 0	;@45985
	push	ds	;@4598B
	mov	ax, 845Ah	;@4598C
	push	ax	;@4598F
	mov	ax, 1	;@45990
	push	ax	;@45993
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@45994
	xor	ax, ax	;@45999
	mov	word ptr ds:[8476h], ax	;@4599B
	mov	word ptr ds:[8478h], ax	;@4599E
	mov	word ptr ds:[847Ah], 0	;@459A1
	push	ds	;@459A7
	mov	ax, 8474h	;@459A8
	push	ax	;@459AB
	xor	ax, ax	;@459AC
	push	ax	;@459AE
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@459AF
	mov	ax, 2	;@459B4
	mov	word ptr ds:[8492h], ax	;@459B7
	mov	word ptr ds:[8494h], ax	;@459BA
	mov	word ptr ds:[8496h], 0	;@459BD
	push	ds	;@459C3
	mov	ax, 8490h	;@459C4
	push	ax	;@459C7
	mov	ax, 2	;@459C8
	push	ax	;@459CB
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@459CC
	mov	ax, 1	;@459D1
	mov	word ptr ds:[8464h], ax	;@459D4
	mov	word ptr ds:[8466h], ax	;@459D7
	mov	word ptr ds:[8468h], 0	;@459DA
	push	ds	;@459E0
	mov	ax, 8462h	;@459E1
	push	ax	;@459E4
	mov	ax, 1	;@459E5
	push	ax	;@459E8
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@459E9
	mov	ax, 2	;@459EE
	mov	word ptr ds:[88AEh], ax	;@459F1
	mov	word ptr ds:[88B0h], ax	;@459F4
	mov	word ptr ds:[88B2h], 0	;@459F7
	push	ds	;@459FD
	mov	ax, 88ACh	;@459FE
	push	ax	;@45A01
	mov	ax, 2	;@45A02
	push	ax	;@45A05
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@45A06
	mov	ax, 1	;@45A0B
	mov	word ptr ds:[88C6h], ax	;@45A0E
	mov	word ptr ds:[88C8h], ax	;@45A11
	mov	word ptr ds:[88CAh], 0	;@45A14
	push	ds	;@45A1A
	mov	ax, 88C4h	;@45A1B
	push	ax	;@45A1E
	mov	ax, 1	;@45A1F
	push	ax	;@45A22
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@45A23
	pop	bp	;@45A28
	retf	;@45A29
LEXER_STATE_INIT:	push	bp	;@45A2A
	mov	bp, sp	;@45A2B
	mov	word ptr ds:[8398h], 0	;@45A2D
	mov	word ptr ds:[846Eh], 2121h	;@45A33
	mov	word ptr ds:[8470h], 69BAh	;@45A39
	mov	word ptr ds:[84A0h], 0	;@45A3F
	mov	word ptr ds:[84A2h], 0	;@45A45
	mov	word ptr ds:[849Ch], 0	;@45A4B
	mov	word ptr ds:[8450h], 0	;@45A51
	mov	word ptr ds:[8472h], 0	;@45A57
	mov	word ptr ds:[847Ch], 82h	;@45A5D
	mov	word ptr ds:[659Eh], 82h	;@45A63
	mov	word ptr ds:[60DEh], 82h	;@45A69
	pop	bp	;@45A6F
	retf	;@45A70
X031_09:	push	bp	;@45A71
	mov	bp, sp	;@45A72
	sub	sp, 4	;@45A74
	push	si	;@45A77
	mov	ax, word ptr ds:[84AEh]	;@45A78
	cmp	ax, word ptr ds:[84A8h]	;@45A7B
	jb	@@1	;@45A7F
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@45A81
	jmp	short @@2	;@45A86
@@1:	mov	bx, word ptr ds:[8498h]	;@45A88
	mov	es, word ptr [bx]	;@45A8C
	mov	bx, word ptr ds:[84AEh]	;@45A8E
	inc	word ptr ds:[84AEh]	;@45A92
	mov	al, byte ptr es:[bx]	;@45A96
@@2:	mov	ah, 0	;@45A99
@@3:	mov	word ptr [bp-2], ax	;@45A9B
@@4:	mov	bx, word ptr ds:[846Eh]	;@45A9E
	add	bx, word ptr [bp-2]	;@45AA2
	mov	al, byte ptr [bx]	;@45AA5
	cbw	;@45AA7
	mov	si, ax	;@45AA8
	mov	bx, si	;@45AAA
	sub	bx, -22h	;@45AAC
	cmp	bx, 22h	;@45AAF
	jbe	@@5	;@45AB2
	jmp	@@18	;@45AB4
@@5:	shl	bx, 1	;@45AB7
	jmp	word ptr cs:[bx+0A0Ch]	;@45AB9
	cmp	word ptr [bp-2], 4Ch	;@45ABE
	jne	@@12	;@45AC2
	mov	ax, word ptr ds:[84AEh]	;@45AC4
	cmp	ax, word ptr ds:[84A8h]	;@45AC7
	jb	@@6	;@45ACB
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@45ACD
	jmp	short @@7	;@45AD2
@@6:	mov	bx, word ptr ds:[8498h]	;@45AD4
	mov	es, word ptr [bx]	;@45AD8
	mov	bx, word ptr ds:[84AEh]	;@45ADA
	inc	word ptr ds:[84AEh]	;@45ADE
	mov	al, byte ptr es:[bx]	;@45AE2
@@7:	mov	ah, 0	;@45AE5
	mov	word ptr [bp-4], ax	;@45AE7
	cmp	word ptr [bp-4], 27h	;@45AEA
	je	@@8	;@45AEE
	cmp	word ptr [bp-4], 22h	;@45AF0
	jne	@@11	;@45AF4
@@8:	mov	ax, ds	;@45AF6
	mov	dx, ds	;@45AF8
	cmp	ax, dx	;@45AFA
	jne	@@9	;@45AFC
	cmp	word ptr ds:[846Eh], 2121h	;@45AFE
	je	@@10	;@45B04
@@9:	mov	al, byte ptr [bp-2]	;@45B06
	push	ax	;@45B09
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@45B0A
@@10:	mov	ax, word ptr [bp-4]	;@45B0F
	jmp	@@3	;@45B12
@@11:	dec	word ptr ds:[84AEh]	;@45B14
@@12:	mov	ax, word ptr ds:[79EFh]	;@45B18
	mov	word ptr ds:[8481h], ax	;@45B1B
	db	9Ah, 25h, 0, 58h, 3	; lcall 0x358, 0x25	;@45B1E
	sub	ax, word ptr ds:[8456h]	;@45B23
	mov	word ptr ds:[8483h], ax	;@45B27
	mov	ax, word ptr ds:[79F1h]	;@45B2A
	mov	word ptr ds:[847Fh], ax	;@45B2D
	mov	byte ptr ds:[79F8h], 0	;@45B30
	mov	al, byte ptr [bp-2]	;@45B35
	push	ax	;@45B38
	nop	;@45B39
	push	cs	;@45B3A
	call	L46B66	;@45B3B
	mov	ax, ds	;@45B3E
	mov	dx, ds	;@45B40
	cmp	ax, dx	;@45B42
	jne	@@13	;@45B44
	cmp	word ptr ds:[846Eh], 2221h	;@45B46
	jne	@@13	;@45B4C
	mov	ax, 31h	;@45B4E
	mov	word ptr ds:[847Ch], ax	;@45B51
	jmp	@@93	;@45B54
@@13:	nop	;@45B57
	push	cs	;@45B58
	call	CLASSIFY_IDENTIFIER_BODY	;@45B59
	mov	word ptr [bp-2], ax	;@45B5C
	cmp	word ptr [bp-2], 0	;@45B5F
	jl	@@14	;@45B63
	jmp	@@4	;@45B65
@@14:	mov	ax, ds	;@45B68
	mov	dx, ds	;@45B6A
	cmp	ax, dx	;@45B6C
	jne	@@15	;@45B6E
	cmp	word ptr ds:[846Eh], 2321h	;@45B70
	jne	@@15	;@45B76
	mov	ax, 31h	;@45B78
	mov	word ptr ds:[847Ch], ax	;@45B7B
	jmp	@@93	;@45B7E
@@15:	mov	ax, word ptr ds:[84B2h]	;@45B81
	mov	word ptr ds:[8485h], ax	;@45B84
	mov	bx, word ptr ds:[84B2h]	;@45B87
	mov	es, word ptr ds:[7A56h]	;@45B8B
	mov	ax, word ptr es:[bx+4]	;@45B8F
	mov	word ptr [bp-2], ax	;@45B93
	cmp	word ptr [bp-2], 0	;@45B96
	jne	@@16	;@45B9A
	mov	ax, 31h	;@45B9C
	mov	word ptr ds:[847Ch], ax	;@45B9F
	jmp	@@93	;@45BA2
@@16:	cmp	byte ptr ds:[79ECh], 0	;@45BA5
	je	@@17	;@45BAA
	cmp	byte ptr ds:[1715h], 1	;@45BAC
	jne	@@17	;@45BB1
	mov	ax, 31h	;@45BB3
	mov	word ptr ds:[847Ch], ax	;@45BB6
	jmp	@@93	;@45BB9
@@17:	mov	ax, word ptr [bp-2]	;@45BBC
	mov	word ptr ds:[847Ch], ax	;@45BBF
	jmp	@@93	;@45BC2
@@18:	mov	ax, word ptr ds:[79EFh]	;@45BC5
	mov	word ptr ds:[8481h], ax	;@45BC8
	db	9Ah, 25h, 0, 58h, 3	; lcall 0x358, 0x25	;@45BCB
	sub	ax, word ptr ds:[8456h]	;@45BD0
	mov	word ptr ds:[8483h], ax	;@45BD4
	mov	ax, word ptr ds:[79F1h]	;@45BD7
	mov	word ptr ds:[847Fh], ax	;@45BDA
	mov	ax, si	;@45BDD
	mov	word ptr ds:[847Ch], ax	;@45BDF
	jmp	@@93	;@45BE2
	mov	ax, word ptr ds:[84AEh]	;@45BE5
	cmp	ax, word ptr ds:[84A8h]	;@45BE8
	jb	@@19	;@45BEC
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@45BEE
	jmp	short @@20	;@45BF3
@@19:	mov	bx, word ptr ds:[8498h]	;@45BF5
	mov	es, word ptr [bx]	;@45BF9
	mov	bx, word ptr ds:[84AEh]	;@45BFB
	inc	word ptr ds:[84AEh]	;@45BFF
	mov	al, byte ptr es:[bx]	;@45C03
@@20:	mov	ah, 0	;@45C06
	mov	word ptr [bp-4], ax	;@45C08
	cmp	word ptr [bp-4], 0Ah	;@45C0B
	je	@@21	;@45C0F
	cmp	word ptr [bp-4], 0Dh	;@45C11
	jne	@@22	;@45C15
@@21:	mov	al, byte ptr [bp-4]	;@45C17
	push	ax	;@45C1A
	nop	;@45C1B
	push	cs	;@45C1C
	call	L46AFC	;@45C1D
	jmp	@@91	;@45C20
@@22:	cmp	word ptr [bp-4], 3Fh	;@45C23
	jne	@@23	;@45C27
	mov	ax, word ptr ds:[79EFh]	;@45C29
	mov	word ptr ds:[8481h], ax	;@45C2C
	db	9Ah, 25h, 0, 58h, 3	; lcall 0x358, 0x25	;@45C2F
	sub	ax, word ptr ds:[8456h]	;@45C34
	mov	word ptr ds:[8483h], ax	;@45C38
	mov	ax, word ptr ds:[79F1h]	;@45C3B
	mov	word ptr ds:[847Fh], ax	;@45C3E
	mov	ax, 20h	;@45C41
	mov	word ptr ds:[847Ch], ax	;@45C44
	jmp	@@93	;@45C47
@@23:	dec	word ptr ds:[84AEh]	;@45C4A
	push	word ptr [bp-2]	;@45C4E
	push	word ptr [bp-2]	;@45C51
	mov	ax, 37h	;@45C54
	push	ax	;@45C57
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@45C58
	add	sp, 6	;@45C5D
	jmp	@@91	;@45C60
	xor	ax, ax	;@45C63
	push	ax	;@45C65
	db	9Ah, 34h, 0, 58h, 3	; lcall 0x358, 0x34	;@45C66
	or	ax, ax	;@45C6B
	je	@@24	;@45C6D
	jmp	@@91	;@45C6F
@@24:	xor	ax, ax	;@45C72
	mov	word ptr ds:[847Ch], ax	;@45C74
	jmp	@@93	;@45C77
	cmp	byte ptr ds:[79ECh], 0	;@45C7A
	je	@@25	;@45C7F
	mov	ax, 0Ah	;@45C81
	mov	word ptr ds:[847Ch], ax	;@45C84
	jmp	@@93	;@45C87
@@25:	mov	al, byte ptr [bp-2]	;@45C8A
	push	ax	;@45C8D
	nop	;@45C8E
	push	cs	;@45C8F
	call	@@94	;@45C90
	jmp	@@91	;@45C93
	mov	ax, word ptr ds:[79EFh]	;@45C96
	mov	word ptr ds:[8481h], ax	;@45C99
	db	9Ah, 25h, 0, 58h, 3	; lcall 0x358, 0x25	;@45C9C
	sub	ax, word ptr ds:[8456h]	;@45CA1
	mov	word ptr ds:[8483h], ax	;@45CA5
	mov	ax, word ptr ds:[79F1h]	;@45CA8
	mov	word ptr ds:[847Fh], ax	;@45CAB
	mov	al, byte ptr [bp-2]	;@45CAE
	push	ax	;@45CB1
	call	SCAN_NUMBER_TEXT	;@45CB2
	mov	si, ax	;@45CB5
	mov	ax, ds	;@45CB7
	mov	dx, ds	;@45CB9
	cmp	ax, dx	;@45CBB
	je	@@26	;@45CBD
	jmp	@@91	;@45CBF
@@26:	cmp	word ptr ds:[846Eh], 2121h	;@45CC2
	je	@@27	;@45CC8
	jmp	@@91	;@45CCA
@@27:	push	si	;@45CCD
	call	CONVERT_NUMBER_TOKEN	;@45CCE
	mov	word ptr ds:[847Ch], ax	;@45CD1
	jmp	@@93	;@45CD4
	mov	ax, si	;@45CD7
	neg	ax	;@45CD9
	mov	si, ax	;@45CDB
	mov	ax, word ptr ds:[79EFh]	;@45CDD
	mov	word ptr ds:[8481h], ax	;@45CE0
	db	9Ah, 25h, 0, 58h, 3	; lcall 0x358, 0x25	;@45CE3
	sub	ax, word ptr ds:[8456h]	;@45CE8
	mov	word ptr ds:[8483h], ax	;@45CEC
	mov	ax, word ptr ds:[79F1h]	;@45CEF
	mov	word ptr ds:[847Fh], ax	;@45CF2
	mov	ax, word ptr ds:[84AEh]	;@45CF5
	cmp	ax, word ptr ds:[84A8h]	;@45CF8
	jb	@@28	;@45CFC
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@45CFE
	jmp	short @@29	;@45D03
@@28:	mov	bx, word ptr ds:[8498h]	;@45D05
	mov	es, word ptr [bx]	;@45D09
	mov	bx, word ptr ds:[84AEh]	;@45D0B
	inc	word ptr ds:[84AEh]	;@45D0F
	mov	al, byte ptr es:[bx]	;@45D13
@@29:	mov	ah, 0	;@45D16
	mov	word ptr [bp-4], ax	;@45D18
	cmp	word ptr [bp-4], 2Ah	;@45D1B
	jne	@@30	;@45D1F
	db	9Ah, 43h, 0, 48h, 3	; lcall 0x348, 0x43	;@45D21
	jmp	@@91	;@45D26
@@30:	cmp	byte ptr ds:[1715h], 1	;@45D29
	je	@@31	;@45D2E
	cmp	word ptr [bp-4], 2Fh	;@45D30
	jne	@@31	;@45D34
	db	9Ah, 20h, 0, 48h, 3	; lcall 0x348, 0x20	;@45D36
	jmp	@@91	;@45D3B
@@31:	cmp	byte ptr ds:[211Dh], 0	;@45D3E
	je	@@32	;@45D43
	mov	ax, word ptr [bp-4]	;@45D45
	cmp	ax, word ptr [bp-2]	;@45D48
	jne	@@32	;@45D4B
	mov	al, byte ptr ds:[211Dh]	;@45D4D
	mov	ah, 0	;@45D50
	mov	word ptr ds:[847Ch], ax	;@45D52
	jmp	@@93	;@45D55
@@32:	cmp	word ptr [bp-4], 3Dh	;@45D58
	jne	@@33	;@45D5C
	mov	al, byte ptr ds:[2114h]	;@45D5E
	mov	ah, 0	;@45D61
	mov	word ptr ds:[847Ch], ax	;@45D63
	jmp	@@93	;@45D66
@@33:	dec	word ptr ds:[84AEh]	;@45D69
	mov	al, byte ptr ds:[210Bh]	;@45D6D
	mov	ah, 0	;@45D70
	mov	word ptr ds:[847Ch], ax	;@45D72
	jmp	@@93	;@45D75
	mov	ax, si	;@45D78
	neg	ax	;@45D7A
	mov	si, ax	;@45D7C
	mov	ax, word ptr ds:[79EFh]	;@45D7E
	mov	word ptr ds:[8481h], ax	;@45D81
	db	9Ah, 25h, 0, 58h, 3	; lcall 0x358, 0x25	;@45D84
	sub	ax, word ptr ds:[8456h]	;@45D89
	mov	word ptr ds:[8483h], ax	;@45D8D
	mov	ax, word ptr ds:[79F1h]	;@45D90
	mov	word ptr ds:[847Fh], ax	;@45D93
	mov	ax, word ptr ds:[84AEh]	;@45D96
	cmp	ax, word ptr ds:[84A8h]	;@45D99
	jb	@@34	;@45D9D
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@45D9F
	jmp	short @@35	;@45DA4
@@34:	mov	bx, word ptr ds:[8498h]	;@45DA6
	mov	es, word ptr [bx]	;@45DAA
	mov	bx, word ptr ds:[84AEh]	;@45DAC
	inc	word ptr ds:[84AEh]	;@45DB0
	mov	al, byte ptr es:[bx]	;@45DB4
@@35:	mov	ah, 0	;@45DB7
	mov	word ptr [bp-4], ax	;@45DB9
	cmp	byte ptr [si+2118h], 0	;@45DBC
	je	@@36	;@45DC1
	cmp	ax, word ptr [bp-2]	;@45DC3
	jne	@@36	;@45DC6
	mov	al, byte ptr [si+2118h]	;@45DC8
	mov	ah, 0	;@45DCC
	mov	word ptr ds:[847Ch], ax	;@45DCE
	jmp	@@93	;@45DD1
@@36:	cmp	word ptr [bp-4], 3Dh	;@45DD4
	jne	@@37	;@45DD8
	mov	al, byte ptr [si+210Fh]	;@45DDA
	mov	ah, 0	;@45DDE
	mov	word ptr ds:[847Ch], ax	;@45DE0
	jmp	@@93	;@45DE3
@@37:	dec	word ptr ds:[84AEh]	;@45DE6
	mov	al, byte ptr [si+2106h]	;@45DEA
	mov	ah, 0	;@45DEE
	mov	word ptr ds:[847Ch], ax	;@45DF0
	jmp	@@93	;@45DF3
	mov	ax, word ptr ds:[79EFh]	;@45DF6
	mov	word ptr ds:[8481h], ax	;@45DF9
	db	9Ah, 25h, 0, 58h, 3	; lcall 0x358, 0x25	;@45DFC
	sub	ax, word ptr ds:[8456h]	;@45E01
	mov	word ptr ds:[8483h], ax	;@45E05
	mov	ax, word ptr ds:[79F1h]	;@45E08
	mov	word ptr ds:[847Fh], ax	;@45E0B
	mov	ax, 34h	;@45E0E
	mov	word ptr ds:[847Ch], ax	;@45E11
	jmp	@@93	;@45E14
	mov	ax, word ptr ds:[79EFh]	;@45E17
	mov	word ptr ds:[8481h], ax	;@45E1A
	db	9Ah, 25h, 0, 58h, 3	; lcall 0x358, 0x25	;@45E1D
	sub	ax, word ptr ds:[8456h]	;@45E22
	mov	word ptr ds:[8483h], ax	;@45E26
	mov	ax, word ptr ds:[79F1h]	;@45E29
	mov	word ptr ds:[847Fh], ax	;@45E2C
	call	LEX_CHARACTER	;@45E2F
	mov	word ptr ds:[847Ch], ax	;@45E32
	jmp	@@93	;@45E35
	mov	ax, word ptr ds:[79EFh]	;@45E38
	mov	word ptr ds:[8481h], ax	;@45E3B
	db	9Ah, 25h, 0, 58h, 3	; lcall 0x358, 0x25	;@45E3E
	sub	ax, word ptr ds:[8456h]	;@45E43
	mov	word ptr ds:[8483h], ax	;@45E47
	mov	ax, word ptr ds:[79F1h]	;@45E4A
	mov	word ptr ds:[847Fh], ax	;@45E4D
	mov	ax, word ptr ds:[84AEh]	;@45E50
	cmp	ax, word ptr ds:[84A8h]	;@45E53
	jb	@@38	;@45E57
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@45E59
	jmp	short @@39	;@45E5E
@@38:	mov	bx, word ptr ds:[8498h]	;@45E60
	mov	es, word ptr [bx]	;@45E64
	mov	bx, word ptr ds:[84AEh]	;@45E66
	inc	word ptr ds:[84AEh]	;@45E6A
	mov	al, byte ptr es:[bx]	;@45E6E
@@39:	mov	ah, 0	;@45E71
	mov	word ptr [bp-2], ax	;@45E73
	cmp	word ptr [bp-2], 3Ah	;@45E76
	jne	@@40	;@45E7A
	mov	ax, 67h	;@45E7C
	mov	word ptr ds:[847Ch], ax	;@45E7F
	jmp	@@93	;@45E82
@@40:	dec	word ptr ds:[84AEh]	;@45E85
	mov	ax, 21h	;@45E89
	mov	word ptr ds:[847Ch], ax	;@45E8C
	jmp	@@93	;@45E8F
	mov	ax, word ptr ds:[79EFh]	;@45E92
	mov	word ptr ds:[8481h], ax	;@45E95
	db	9Ah, 25h, 0, 58h, 3	; lcall 0x358, 0x25	;@45E98
	sub	ax, word ptr ds:[8456h]	;@45E9D
	mov	word ptr ds:[8483h], ax	;@45EA1
	mov	ax, word ptr ds:[79F1h]	;@45EA4
	mov	word ptr ds:[847Fh], ax	;@45EA7
	mov	ax, word ptr ds:[84AEh]	;@45EAA
	cmp	ax, word ptr ds:[84A8h]	;@45EAD
	jb	@@41	;@45EB1
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@45EB3
	jmp	short @@42	;@45EB8
@@41:	mov	bx, word ptr ds:[8498h]	;@45EBA
	mov	es, word ptr [bx]	;@45EBE
	mov	bx, word ptr ds:[84AEh]	;@45EC0
	inc	word ptr ds:[84AEh]	;@45EC4
	mov	al, byte ptr es:[bx]	;@45EC8
@@42:	mov	ah, 0	;@45ECB
	mov	word ptr [bp-2], ax	;@45ECD
	cmp	word ptr [bp-2], 2Dh	;@45ED0
	jne	@@43	;@45ED4
	mov	ax, 2Eh	;@45ED6
	mov	word ptr ds:[847Ch], ax	;@45ED9
	jmp	@@93	;@45EDC
@@43:	cmp	word ptr [bp-2], 3Dh	;@45EDF
	jne	@@44	;@45EE3
	mov	ax, 0Dh	;@45EE5
	mov	word ptr ds:[847Ch], ax	;@45EE8
	jmp	@@93	;@45EEB
@@44:	cmp	word ptr [bp-2], 3Eh	;@45EEE
	jne	@@48	;@45EF2
	mov	ax, word ptr ds:[84AEh]	;@45EF4
	cmp	ax, word ptr ds:[84A8h]	;@45EF7
	jb	@@45	;@45EFB
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@45EFD
	jmp	short @@46	;@45F02
@@45:	mov	bx, word ptr ds:[8498h]	;@45F04
	mov	es, word ptr [bx]	;@45F08
	mov	bx, word ptr ds:[84AEh]	;@45F0A
	inc	word ptr ds:[84AEh]	;@45F0E
	mov	al, byte ptr es:[bx]	;@45F12
@@46:	mov	ah, 0	;@45F15
	mov	word ptr [bp-2], ax	;@45F17
	cmp	word ptr [bp-2], 2Ah	;@45F1A
	jne	@@47	;@45F1E
	mov	ax, 66h	;@45F20
	mov	word ptr ds:[847Ch], ax	;@45F23
	jmp	@@93	;@45F26
@@47:	dec	word ptr ds:[84AEh]	;@45F29
	mov	ax, 30h	;@45F2D
	mov	word ptr ds:[847Ch], ax	;@45F30
	jmp	@@93	;@45F33
@@48:	dec	word ptr ds:[84AEh]	;@45F36
	mov	ax, 17h	;@45F3A
	mov	word ptr ds:[847Ch], ax	;@45F3D
	jmp	@@93	;@45F40
	mov	ax, word ptr ds:[79EFh]	;@45F43
	mov	word ptr ds:[8481h], ax	;@45F46
	db	9Ah, 25h, 0, 58h, 3	; lcall 0x358, 0x25	;@45F49
	sub	ax, word ptr ds:[8456h]	;@45F4E
	mov	word ptr ds:[8483h], ax	;@45F52
	mov	ax, word ptr ds:[79F1h]	;@45F55
	mov	word ptr ds:[847Fh], ax	;@45F58
	mov	ax, word ptr ds:[84AEh]	;@45F5B
	cmp	ax, word ptr ds:[84A8h]	;@45F5E
	jb	@@49	;@45F62
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@45F64
	jmp	short @@50	;@45F69
@@49:	mov	bx, word ptr ds:[8498h]	;@45F6B
	mov	es, word ptr [bx]	;@45F6F
	mov	bx, word ptr ds:[84AEh]	;@45F71
	inc	word ptr ds:[84AEh]	;@45F75
	mov	al, byte ptr es:[bx]	;@45F79
@@50:	mov	ah, 0	;@45F7C
	mov	word ptr [bp-2], ax	;@45F7E
	mov	bx, word ptr ds:[846Eh]	;@45F81
	add	bx, word ptr [bp-2]	;@45F85
	cmp	byte ptr [bx], 0F5h	;@45F88
	jne	@@51	;@45F8B
	dec	word ptr ds:[84AEh]	;@45F8D
	mov	al, 2Eh	;@45F91
	push	ax	;@45F93
	call	SCAN_NUMBER_TEXT	;@45F94
	mov	si, ax	;@45F97
	push	si	;@45F99
	call	CONVERT_NUMBER_TOKEN	;@45F9A
	mov	word ptr ds:[847Ch], ax	;@45F9D
	jmp	@@93	;@45FA0
@@51:	cmp	word ptr [bp-2], 2Eh	;@45FA3
	jne	@@55	;@45FA7
	mov	ax, word ptr ds:[84AEh]	;@45FA9
	cmp	ax, word ptr ds:[84A8h]	;@45FAC
	jb	@@52	;@45FB0
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@45FB2
	jmp	short @@53	;@45FB7
@@52:	mov	bx, word ptr ds:[8498h]	;@45FB9
	mov	es, word ptr [bx]	;@45FBD
	mov	bx, word ptr ds:[84AEh]	;@45FBF
	inc	word ptr ds:[84AEh]	;@45FC3
	mov	al, byte ptr es:[bx]	;@45FC7
@@53:	mov	ah, 0	;@45FCA
	mov	word ptr [bp-2], ax	;@45FCC
	cmp	word ptr [bp-2], 2Eh	;@45FCF
	je	@@54	;@45FD3
	mov	ax, 22h	;@45FD5
	push	ax	;@45FD8
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@45FD9
	inc	sp	;@45FDE
	inc	sp	;@45FDF
	dec	word ptr ds:[84AEh]	;@45FE0
	mov	ax, 2Fh	;@45FE4
	mov	word ptr ds:[847Ch], ax	;@45FE7
	jmp	@@93	;@45FEA
@@54:	mov	ax, 9	;@45FED
	mov	word ptr ds:[847Ch], ax	;@45FF0
	jmp	@@93	;@45FF3
@@55:	cmp	word ptr [bp-2], 2Ah	;@45FF6
	jne	@@56	;@45FFA
	mov	ax, 64h	;@45FFC
	mov	word ptr ds:[847Ch], ax	;@45FFF
	jmp	@@93	;@46002
@@56:	dec	word ptr ds:[84AEh]	;@46005
	mov	ax, 2Fh	;@46009
	mov	word ptr ds:[847Ch], ax	;@4600C
	jmp	@@93	;@4600F
	mov	ax, word ptr ds:[79EFh]	;@46012
	mov	word ptr ds:[8481h], ax	;@46015
	db	9Ah, 25h, 0, 58h, 3	; lcall 0x358, 0x25	;@46018
	sub	ax, word ptr ds:[8456h]	;@4601D
	mov	word ptr ds:[8483h], ax	;@46021
	mov	ax, word ptr ds:[79F1h]	;@46024
	mov	word ptr ds:[847Fh], ax	;@46027
	mov	ax, word ptr ds:[84AEh]	;@4602A
	cmp	ax, word ptr ds:[84A8h]	;@4602D
	jb	@@57	;@46031
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@46033
	jmp	short @@58	;@46038
@@57:	mov	bx, word ptr ds:[8498h]	;@4603A
	mov	es, word ptr [bx]	;@4603E
	mov	bx, word ptr ds:[84AEh]	;@46040
	inc	word ptr ds:[84AEh]	;@46044
	mov	al, byte ptr es:[bx]	;@46048
@@58:	mov	ah, 0	;@4604B
	mov	word ptr [bp-2], ax	;@4604D
	cmp	word ptr [bp-2], 3Dh	;@46050
	jne	@@59	;@46054
	mov	ax, 28h	;@46056
	mov	word ptr ds:[847Ch], ax	;@46059
	jmp	@@93	;@4605C
@@59:	cmp	word ptr [bp-2], 3Ch	;@4605F
	jne	@@63	;@46063
	mov	ax, word ptr ds:[84AEh]	;@46065
	cmp	ax, word ptr ds:[84A8h]	;@46068
	jb	@@60	;@4606C
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@4606E
	jmp	short @@61	;@46073
@@60:	mov	bx, word ptr ds:[8498h]	;@46075
	mov	es, word ptr [bx]	;@46079
	mov	bx, word ptr ds:[84AEh]	;@4607B
	inc	word ptr ds:[84AEh]	;@4607F
	mov	al, byte ptr es:[bx]	;@46083
@@61:	mov	ah, 0	;@46086
	mov	word ptr [bp-2], ax	;@46088
	cmp	word ptr [bp-2], 3Dh	;@4608B
	jne	@@62	;@4608F
	mov	ax, 14h	;@46091
	mov	word ptr ds:[847Ch], ax	;@46094
	jmp	@@93	;@46097
@@62:	dec	word ptr ds:[84AEh]	;@4609A
	mov	ax, 1Eh	;@4609E
	mov	word ptr ds:[847Ch], ax	;@460A1
	jmp	@@93	;@460A4
@@63:	dec	word ptr ds:[84AEh]	;@460A7
	mov	ax, 26h	;@460AB
	mov	word ptr ds:[847Ch], ax	;@460AE
	jmp	@@93	;@460B1
	mov	ax, word ptr ds:[79EFh]	;@460B4
	mov	word ptr ds:[8481h], ax	;@460B7
	db	9Ah, 25h, 0, 58h, 3	; lcall 0x358, 0x25	;@460BA
	sub	ax, word ptr ds:[8456h]	;@460BF
	mov	word ptr ds:[8483h], ax	;@460C3
	mov	ax, word ptr ds:[79F1h]	;@460C6
	mov	word ptr ds:[847Fh], ax	;@460C9
	mov	ax, word ptr ds:[84AEh]	;@460CC
	cmp	ax, word ptr ds:[84A8h]	;@460CF
	jb	@@64	;@460D3
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@460D5
	jmp	short @@65	;@460DA
@@64:	mov	bx, word ptr ds:[8498h]	;@460DC
	mov	es, word ptr [bx]	;@460E0
	mov	bx, word ptr ds:[84AEh]	;@460E2
	inc	word ptr ds:[84AEh]	;@460E6
	mov	al, byte ptr es:[bx]	;@460EA
@@65:	mov	ah, 0	;@460ED
	mov	word ptr [bp-2], ax	;@460EF
	cmp	word ptr [bp-2], 3Dh	;@460F2
	jne	@@66	;@460F6
	mov	ax, 29h	;@460F8
	mov	word ptr ds:[847Ch], ax	;@460FB
	jmp	@@93	;@460FE
@@66:	cmp	word ptr [bp-2], 3Eh	;@46101
	jne	@@70	;@46105
	mov	ax, word ptr ds:[84AEh]	;@46107
	cmp	ax, word ptr ds:[84A8h]	;@4610A
	jb	@@67	;@4610E
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@46110
	jmp	short @@68	;@46115
@@67:	mov	bx, word ptr ds:[8498h]	;@46117
	mov	es, word ptr [bx]	;@4611B
	mov	bx, word ptr ds:[84AEh]	;@4611D
	inc	word ptr ds:[84AEh]	;@46121
	mov	al, byte ptr es:[bx]	;@46125
@@68:	mov	ah, 0	;@46128
	mov	word ptr [bp-2], ax	;@4612A
	cmp	word ptr [bp-2], 3Dh	;@4612D
	jne	@@69	;@46131
	mov	ax, 15h	;@46133
	mov	word ptr ds:[847Ch], ax	;@46136
	jmp	@@93	;@46139
@@69:	dec	word ptr ds:[84AEh]	;@4613C
	mov	ax, 1Fh	;@46140
	mov	word ptr ds:[847Ch], ax	;@46143
	jmp	@@93	;@46146
@@70:	dec	word ptr ds:[84AEh]	;@46149
	mov	ax, 27h	;@4614D
	mov	word ptr ds:[847Ch], ax	;@46150
	jmp	@@93	;@46153
	mov	ax, word ptr ds:[84AEh]	;@46156
	cmp	ax, word ptr ds:[84A8h]	;@46159
	jb	@@71	;@4615D
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@4615F
	jmp	short @@72	;@46164
@@71:	mov	bx, word ptr ds:[8498h]	;@46166
	mov	es, word ptr [bx]	;@4616A
	mov	bx, word ptr ds:[84AEh]	;@4616C
	inc	word ptr ds:[84AEh]	;@46170
	mov	al, byte ptr es:[bx]	;@46174
@@72:	mov	ah, 0	;@46177
	mov	word ptr [bp-2], ax	;@46179
	cmp	word ptr [bp-2], 0Ah	;@4617C
	je	@@73	;@46180
	cmp	word ptr [bp-2], 0Dh	;@46182
	je	@@73	;@46186
	dec	word ptr ds:[84AEh]	;@46188
	mov	al, 5Ch	;@4618C
	push	ax	;@4618E
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@4618F
	jmp	@@91	;@46194
@@73:	mov	al, byte ptr [bp-2]	;@46197
	push	ax	;@4619A
	nop	;@4619B
	push	cs	;@4619C
	call	L46AFC	;@4619D
	jmp	@@91	;@461A0
	mov	ax, word ptr ds:[84AEh]	;@461A3
	cmp	ax, word ptr ds:[84A8h]	;@461A6
	jb	@@74	;@461AA
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@461AC
	jmp	short @@75	;@461B1
@@74:	mov	bx, word ptr ds:[8498h]	;@461B3
	mov	es, word ptr [bx]	;@461B7
	mov	bx, word ptr ds:[84AEh]	;@461B9
	inc	word ptr ds:[84AEh]	;@461BD
	mov	al, byte ptr es:[bx]	;@461C1
@@75:	mov	ah, 0	;@461C4
	mov	word ptr [bp-2], ax	;@461C6
	cmp	word ptr [bp-2], 0Ah	;@461C9
	je	@@76	;@461CD
	cmp	word ptr [bp-2], 0Dh	;@461CF
	je	@@76	;@461D3
	mov	al, byte ptr [bp-2]	;@461D5
	push	ax	;@461D8
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@461D9
	jmp	@@91	;@461DE
@@76:	mov	al, byte ptr [bp-2]	;@461E1
	push	ax	;@461E4
	nop	;@461E5
	push	cs	;@461E6
	call	L46AFC	;@461E7
	jmp	@@91	;@461EA
	mov	ax, word ptr ds:[84AEh]	;@461ED
	cmp	ax, word ptr ds:[84A8h]	;@461F0
	jb	@@77	;@461F4
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@461F6
	jmp	short @@78	;@461FB
@@77:	mov	bx, word ptr ds:[8498h]	;@461FD
	mov	es, word ptr [bx]	;@46201
	mov	bx, word ptr ds:[84AEh]	;@46203
	inc	word ptr ds:[84AEh]	;@46207
	mov	al, byte ptr es:[bx]	;@4620B
@@78:	mov	ah, 0	;@4620E
	mov	word ptr [bp-2], ax	;@46210
	cmp	word ptr [bp-2], 2Ah	;@46213
	jne	@@80	;@46217
	db	9Ah, 43h, 0, 48h, 3	; lcall 0x348, 0x43	;@46219
	cmp	word ptr ds:[8470h], 69BAh	;@4621E
	jbe	@@79	;@46224
	mov	bx, word ptr ds:[8470h]	;@46226
	cmp	byte ptr [bx-1], 20h	;@4622A
	jne	@@79	;@4622E
	jmp	@@91	;@46230
@@79:	mov	al, 20h	;@46233
	push	ax	;@46235
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@46236
	jmp	@@91	;@4623B
@@80:	cmp	byte ptr ds:[1715h], 1	;@4623E
	je	@@82	;@46243
	cmp	word ptr [bp-2], 2Fh	;@46245
	jne	@@82	;@46249
	db	9Ah, 20h, 0, 48h, 3	; lcall 0x348, 0x20	;@4624B
	cmp	word ptr ds:[8470h], 69BAh	;@46250
	jbe	@@81	;@46256
	mov	bx, word ptr ds:[8470h]	;@46258
	cmp	byte ptr [bx-1], 20h	;@4625C
	jne	@@81	;@46260
	jmp	@@91	;@46262
@@81:	mov	al, 20h	;@46265
	push	ax	;@46267
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@46268
	jmp	@@91	;@4626D
@@82:	dec	word ptr ds:[84AEh]	;@46270
	mov	al, 2Fh	;@46274
	push	ax	;@46276
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@46277
	jmp	@@91	;@4627C
	cmp	word ptr ds:[8470h], 69BAh	;@4627F
	jbe	@@83	;@46285
	mov	bx, word ptr ds:[8470h]	;@46287
	cmp	byte ptr [bx-1], 20h	;@4628B
	jne	@@83	;@4628F
	jmp	@@91	;@46291
@@83:	mov	al, 20h	;@46294
	push	ax	;@46296
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@46297
	jmp	@@91	;@4629C
	mov	al, byte ptr [bp-2]	;@4629F
	push	ax	;@462A2
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@462A3
	jmp	@@91	;@462A8
	mov	al, byte ptr [bp-2]	;@462AB
	push	ax	;@462AE
	push	word ptr ds:[205Eh]	;@462AF
	push	word ptr ds:[205Ch]	;@462B3
	mov	ax, 1	;@462B7
	push	ax	;@462BA
	db	9Ah, 2Ah, 0, 58h, 3	; lcall 0x358, 0x2a	;@462BB
	or	ax, ax	;@462C0
	je	@@84	;@462C2
	jmp	@@91	;@462C4
@@84:	mov	ax, 0Ah	;@462C7
	mov	word ptr ds:[847Ch], ax	;@462CA
	jmp	@@93	;@462CD
	mov	al, byte ptr [bp-2]	;@462D0
	push	ax	;@462D3
	push	word ptr ds:[205Eh]	;@462D4
	push	word ptr ds:[205Ch]	;@462D8
	xor	ax, ax	;@462DC
	push	ax	;@462DE
	db	9Ah, 2Ah, 0, 58h, 3	; lcall 0x358, 0x2a	;@462DF
	or	ax, ax	;@462E4
	jne	@@91	;@462E6
	mov	ax, 0Ah	;@462E8
	mov	word ptr ds:[847Ch], ax	;@462EB
	jmp	@@93	;@462EE
	mov	ax, word ptr ds:[84AEh]	;@462F1
	cmp	ax, word ptr ds:[84A8h]	;@462F4
	jb	@@85	;@462F8
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@462FA
	jmp	short @@86	;@462FF
@@85:	mov	bx, word ptr ds:[8498h]	;@46301
	mov	es, word ptr [bx]	;@46305
	mov	bx, word ptr ds:[84AEh]	;@46307
	inc	word ptr ds:[84AEh]	;@4630B
	mov	al, byte ptr es:[bx]	;@4630F
@@86:	mov	ah, 0	;@46312
	mov	word ptr [bp-2], ax	;@46314
	cmp	word ptr [bp-2], 23h	;@46317
	jne	@@90	;@4631B
	jmp	short @@88	;@4631D
@@87:	dec	word ptr ds:[8470h]	;@4631F
@@88:	cmp	word ptr ds:[8470h], 69BAh	;@46323
	jbe	@@89	;@46329
	mov	bx, word ptr ds:[8470h]	;@4632B
	cmp	byte ptr [bx-1], 20h	;@4632F
	je	@@87	;@46333
@@89:	mov	al, 0FEh	;@46335
	push	ax	;@46337
	db	9Ah, 2Ah, 0, 48h, 3	; lcall 0x348, 0x2a	;@46338
	mov	ax, 20h	;@4633D
	push	ax	;@46340
	db	9Ah, 25h, 0, 48h, 3	; lcall 0x348, 0x25	;@46341
	dec	word ptr ds:[84AEh]	;@46346
	jmp	short @@91	;@4634A
@@90:	mov	al, 0FDh	;@4634C
	push	ax	;@4634E
	db	9Ah, 2Ah, 0, 48h, 3	; lcall 0x348, 0x2a	;@4634F
	push	word ptr [bp-2]	;@46354
	db	9Ah, 25h, 0, 48h, 3	; lcall 0x348, 0x25	;@46357
	dec	word ptr ds:[84AEh]	;@4635C
@@91:	mov	ax, word ptr ds:[84AEh]	;@46360
	cmp	ax, word ptr ds:[84A8h]	;@46363
	jb	@@92	;@46367
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@46369
	jmp	@@2	;@4636E
@@92:	jmp	@@1	;@46371
	db	0E9h, 22h, 0F7h	;@46374
@@93:	pop	si	;@46377
	mov	sp, bp	;@46378
	pop	bp	;@4637A
	retf	;@4637B
	db	0C8h, 4, 0Fh, 9, 33h, 8, 60h, 9, 7Dh, 8, 81h, 9, 0E6h, 7, 3Bh	;@4637C
	db	9, 2Fh, 9, 0F3h, 2, 55h, 2, 55h, 2, 75h, 2, 55h, 2, 0Ah, 3, 44h
	db	7, 0DEh, 2, 0A2h, 6, 0D3h, 5, 22h, 5, 0A7h, 4, 55h, 2, 86h, 4
	db	26h, 3, 4Eh, 1, 0F0h, 9, 8, 4, 8, 4, 8, 4, 67h, 3, 8, 4, 8, 4
	db	8, 4, 8, 4, 8, 4
@@94:	push	bp	;@463C2
	mov	bp, sp	;@463C3
	mov	al, byte ptr [bp+6]	;@463C5
	push	ax	;@463C8
	nop	;@463C9
	push	cs	;@463CA
	call	L46AFC	;@463CB
	mov	ax, 20h	;@463CE
	push	ax	;@463D1
	db	9Ah, 25h, 0, 48h, 3	; lcall 0x348, 0x25	;@463D2
	mov	byte ptr [bp+6], al	;@463D7
	cmp	byte ptr [bp+6], 23h	;@463DA
	jne	@@95	;@463DE
	mov	ax, 1	;@463E0
	push	ax	;@463E3
	db	9Ah, 39h, 0, 48h, 3	; lcall 0x348, 0x39	;@463E4
	jmp	short @@96	;@463E9
@@95:	dec	word ptr ds:[84AEh]	;@463EB
@@96:	pop	bp	;@463EF
	retf	2	;@463F0
	push	bp	;@463F3
	mov	bp, sp	;@463F4
	dec	sp	;@463F6
	dec	sp	;@463F7
	cmp	word ptr [bp+6], 0	;@463F8
	je	@@97	;@463FC
	mov	word ptr ds:[846Eh], 2321h	;@463FE
	jmp	short @@98	;@46404
@@97:	mov	word ptr ds:[846Eh], 2221h	;@46406
@@98:	mov	bx, word ptr ds:[8470h]	;@4640C
	mov	byte ptr [bx], 0	;@46410
	mov	byte ptr ds:[79ECh], 1	;@46413
@@99:	push	cs	;@46418
	call	X031_09	;@46419
	or	ax, ax	;@4641C
	je	@@103	;@4641E
	cmp	ax, 0Ah	;@46420
	je	@@102	;@46423
	cmp	ax, 31h	;@46425
	je	@@100	;@46428
	jmp	@@99	;@4642A
@@100:	push	word ptr [bp+8]	;@4642C
	db	9Ah, 34h, 0, 60h, 3	; lcall 0x360, 0x34	;@4642F
	mov	word ptr [bp-2], ax	;@46434
	or	ax, ax	;@46437
	je	@@101	;@46439
	mov	al, byte ptr [bp-2]	;@4643B
	add	al, 80h	;@4643E
	push	ax	;@46440
	db	9Ah, 2Ah, 0, 48h, 3	; lcall 0x348, 0x2a	;@46441
	jmp	@@99	;@46446
@@101:	push	ds	;@46448
	push	word ptr ds:[8470h]	;@46449
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4644D
	add	word ptr ds:[8470h], ax	;@46452
	jmp	@@99	;@46456
@@102:	dec	word ptr ds:[84AEh]	;@46458
@@103:	mov	word ptr ds:[846Eh], 2121h	;@4645C
	cmp	word ptr ds:[8470h], 79B8h	;@46462
	jb	@@104	;@46468
	mov	ax, 43h	;@4646A
	push	ax	;@4646D
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@4646E
	pop	cx	;@46473
@@104:	mov	byte ptr ds:[79ECh], 0	;@46474
	mov	word ptr ds:[8470h], 69BAh	;@46479
	mov	sp, bp	;@4647F
	pop	bp	;@46481
	retf	4	;@46482
COLLECT_MACRO_ARGUMENTS:	inc	bp	;@46485
	push	bp	;@46486
	mov	bp, sp	;@46487
	sub	sp, 10h	;@46489
	push	si	;@4648C
	push	di	;@4648D
	mov	di, word ptr ds:[84B2h]	;@4648E
	mov	es, word ptr ds:[7A56h]	;@46492
	mov	ax, word ptr es:[di+2]	;@46496
	mov	word ptr [bp-2], ax	;@4649A
	push	word ptr [bp-2]	;@4649D
	db	9Ah, 20h, 0, 58h, 3	; lcall 0x358, 0x20	;@464A0
	mov	ah, 0	;@464A5
	mov	word ptr [bp-8], ax	;@464A7
	cmp	word ptr [bp-8], 0FFh	;@464AA
	jne	@@1	;@464AF
	inc	word ptr ds:[79F3h]	;@464B1
	push	di	;@464B5
	xor	ax, ax	;@464B6
	push	ax	;@464B8
	jmp	@@18	;@464B9
@@1:	mov	word ptr [bp-6], 0	;@464BC
@@2:	mov	ax, 20h	;@464C1
	push	ax	;@464C4
	db	9Ah, 25h, 0, 48h, 3	; lcall 0x348, 0x25	;@464C5
	mov	byte ptr [bp-9], al	;@464CA
	cmp	byte ptr ds:[79ECh], 0	;@464CD
	jne	@@3	;@464D2
	cmp	byte ptr [bp-9], 0Ah	;@464D4
	je	@@2	;@464D8
	cmp	byte ptr [bp-9], 0Dh	;@464DA
	je	@@2	;@464DE
@@3:	cmp	byte ptr [bp-9], 28h	;@464E0
	je	@@4	;@464E4
	dec	word ptr ds:[84AEh]	;@464E6
	xor	ax, ax	;@464EA
	jmp	@@20	;@464EC
@@4:	mov	si, word ptr ds:[8470h]	;@464EF
	inc	word ptr ds:[79F3h]	;@464F3
	mov	ax, 20h	;@464F7
	push	ax	;@464FA
	db	9Ah, 25h, 0, 48h, 3	; lcall 0x348, 0x25	;@464FB
	mov	byte ptr [bp-9], al	;@46500
	cmp	byte ptr [bp-9], 29h	;@46503
	jne	@@6	;@46507
	cmp	word ptr [bp-8], 0	;@46509
	je	@@5	;@4650D
	push	di	;@4650F
	call	LEX_ERROR	;@46510
@@5:	push	di	;@46513
	xor	ax, ax	;@46514
	push	ax	;@46516
	push	word ptr [bp-2]	;@46517
	db	9Ah, 48h, 0, 58h, 3	; lcall 0x358, 0x48	;@4651A
	jmp	@@19	;@4651F
@@6:	dec	word ptr ds:[84AEh]	;@46522
	push	ss	;@46526
	lea	ax, [bp-0Eh]	;@46527
	push	ax	;@4652A
	call	READ_MACRO_ARGUMENT	;@4652B
	mov	byte ptr [bp-9], al	;@4652E
	cmp	byte ptr [bp-9], 1Ah	;@46531
	jne	@@8	;@46535
	jmp	@@19	;@46537
@@7:	inc	si	;@4653A
@@8:	cmp	byte ptr [si], 20h	;@4653B
	je	@@7	;@4653E
	cmp	byte ptr [si], 9	;@46540
	je	@@7	;@46543
	push	ds	;@46545
	mov	ax, 845Ah	;@46546
	push	ax	;@46549
	xor	ax, ax	;@4654A
	push	ax	;@4654C
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4654D
	mov	word ptr [bp-6], ax	;@46552
@@9:	push	ds	;@46555
	push	si	;@46556
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@46557
	mov	dx, si	;@4655C
	add	dx, ax	;@4655E
	dec	dx	;@46560
	mov	word ptr [bp-0Ch], dx	;@46561
	jmp	short @@11	;@46564
@@10:	dec	word ptr [bp-0Ch]	;@46566
@@11:	cmp	word ptr [bp-0Ch], si	;@46569
	jb	@@12	;@4656C
	mov	bx, word ptr [bp-0Ch]	;@4656E
	cmp	byte ptr [bx], 20h	;@46571
	je	@@10	;@46574
@@12:	mov	bx, word ptr [bp-0Ch]	;@46576
	mov	byte ptr [bx+1], 0	;@46579
	cmp	word ptr [bp-8], 0	;@4657D
	jne	@@13	;@46581
	push	di	;@46583
	call	LEX_ERROR	;@46584
	dec	word ptr ds:[79F3h]	;@46587
	jmp	@@19	;@4658B
@@13:	push	ds	;@4658E
	mov	ax, 845Ah	;@4658F
	push	ax	;@46592
	push	ds	;@46593
	push	si	;@46594
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@46595
	add	ax, 3	;@4659A
	push	ax	;@4659D
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4659E
	mov	word ptr [bp-4], ax	;@465A3
	mov	ax, word ptr ds:[845Eh]	;@465A6
	mov	word ptr [bp-10h], ax	;@465A9
	mov	es, word ptr ds:[845Ah]	;@465AC
	mov	bx, word ptr [bp-4]	;@465B0
	mov	ax, word ptr [bp-0Eh]	;@465B3
	mov	word ptr es:[bx], ax	;@465B6
	mov	ax, word ptr [bp-4]	;@465B9
	inc	ax	;@465BC
	inc	ax	;@465BD
	push	word ptr ds:[845Ah]	;@465BE
	push	ax	;@465C2
	push	ds	;@465C3
	push	si	;@465C4
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@465C5
	dec	word ptr [bp-8]	;@465CA
	cmp	byte ptr [bp-9], 2Ch	;@465CD
	jne	@@16	;@465D1
	mov	si, word ptr ds:[8470h]	;@465D3
	push	ss	;@465D7
	lea	ax, [bp-0Eh]	;@465D8
	push	ax	;@465DB
	call	READ_MACRO_ARGUMENT	;@465DC
	mov	byte ptr [bp-9], al	;@465DF
	cmp	byte ptr [bp-9], 1Ah	;@465E2
	jne	@@15	;@465E6
	mov	word ptr ds:[8460h], 0	;@465E8
	mov	ax, word ptr [bp-6]	;@465EE
	mov	word ptr ds:[845Eh], ax	;@465F1
	jmp	short @@19	;@465F4
@@14:	inc	si	;@465F6
@@15:	cmp	byte ptr [si], 20h	;@465F7
	je	@@14	;@465FA
	cmp	byte ptr [si], 9	;@465FC
	je	@@14	;@465FF
	mov	word ptr ds:[8460h], 0	;@46601
	mov	ax, word ptr [bp-10h]	;@46607
	mov	word ptr ds:[845Eh], ax	;@4660A
	jmp	@@9	;@4660D
@@16:	cmp	word ptr [bp-8], 0	;@46610
	je	@@17	;@46614
	push	di	;@46616
	call	LEX_ERROR	;@46617
@@17:	push	di	;@4661A
	push	word ptr [bp-6]	;@4661B
@@18:	push	word ptr [bp-2]	;@4661E
	db	9Ah, 48h, 0, 58h, 3	; lcall 0x358, 0x48	;@46621
@@19:	mov	ax, 1	;@46626
@@20:	pop	di	;@46629
	pop	si	;@4662A
	mov	sp, bp	;@4662B
	pop	bp	;@4662D
	dec	bp	;@4662E
	ret	;@4662F
LEX_ERROR:	inc	bp	;@46630
	push	bp	;@46631
	mov	bp, sp	;@46632
	push	word ptr [bp+4]	;@46634
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@46637
	push	dx	;@4663C
	push	ax	;@4663D
	mov	ax, 0Bh	;@4663E
	push	ax	;@46641
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@46642
	add	sp, 6	;@46647
	pop	bp	;@4664A
	dec	bp	;@4664B
	ret	2	;@4664C
L4664F:	push	bp	;@4664F
	mov	bp, sp	;@46650
	les	bx, dword ptr [bp+6]	;@46652
	cmp	byte ptr es:[bx], 5Fh	;@46655
	jne	@@1	;@46659
	cmp	byte ptr es:[bx+1], 5Fh	;@4665B
	je	@@2	;@46660
@@1:	jmp	@@9	;@46662
@@2:	add	word ptr [bp+6], 2	;@46665
	push	word ptr [bp+8]	;@46669
	push	word ptr [bp+6]	;@4666C
	push	ds	;@4666F
	mov	ax, 242Bh	;@46670
	push	ax	;@46673
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@46674
	or	ax, ax	;@46679
	jne	@@4	;@4667B
	cmp	byte ptr ds:[1715h], 1	;@4667D
	jne	@@4	;@46682
@@3:	mov	ax, 1	;@46684
	jmp	@@10	;@46687
@@4:	push	word ptr [bp+8]	;@4668A
	push	word ptr [bp+6]	;@4668D
	push	ds	;@46690
	mov	ax, 2432h	;@46691
	push	ax	;@46694
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@46695
	or	ax, ax	;@4669A
	jne	@@5	;@4669C
	test	byte ptr ds:[1782h], 1	;@4669E
	je	@@5	;@466A3
	jmp	@@3	;@466A5
@@5:	push	word ptr [bp+8]	;@466A7
	push	word ptr [bp+6]	;@466AA
	push	ds	;@466AD
	mov	ax, 243Ch	;@466AE
	push	ax	;@466B1
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@466B2
	or	ax, ax	;@466B7
	jne	@@6	;@466B9
	mov	ax, 2	;@466BB
	jmp	short @@10	;@466BE
@@6:	push	word ptr [bp+8]	;@466C0
	push	word ptr [bp+6]	;@466C3
	push	ds	;@466C6
	mov	ax, 2443h	;@466C7
	push	ax	;@466CA
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@466CB
	or	ax, ax	;@466D0
	jne	@@7	;@466D2
	mov	ax, 3	;@466D4
	jmp	short @@10	;@466D7
@@7:	push	word ptr [bp+8]	;@466D9
	push	word ptr [bp+6]	;@466DC
	push	ds	;@466DF
	mov	ax, 244Ah	;@466E0
	push	ax	;@466E3
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@466E4
	or	ax, ax	;@466E9
	jne	@@8	;@466EB
	mov	ax, 4	;@466ED
	jmp	short @@10	;@466F0
@@8:	push	word ptr [bp+8]	;@466F2
	push	word ptr [bp+6]	;@466F5
	push	ds	;@466F8
	mov	ax, 2451h	;@466F9
	push	ax	;@466FC
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@466FD
	or	ax, ax	;@46702
	jne	@@9	;@46704
	mov	ax, 5	;@46706
	jmp	short @@10	;@46709
@@9:	xor	ax, ax	;@4670B
@@10:	pop	bp	;@4670D
	retf	4	;@4670E
READ_MACRO_ARGUMENT:	inc	bp	;@46711
	push	bp	;@46712
	mov	bp, sp	;@46713
	sub	sp, 10h	;@46715
	push	si	;@46718
	push	di	;@46719
	mov	ax, word ptr ds:[8470h]	;@4671A
	mov	si, ax	;@4671D
	mov	word ptr [bp-8], ax	;@4671F
	mov	bx, word ptr ds:[8470h]	;@46722
	mov	byte ptr [bx], 0	;@46726
	xor	di, di	;@46729
@@1:	mov	ax, word ptr ds:[84AEh]	;@4672B
	cmp	ax, word ptr ds:[84A8h]	;@4672E
	jb	@@2	;@46732
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@46734
	jmp	short @@3	;@46739
@@2:	mov	bx, word ptr ds:[8498h]	;@4673B
	mov	es, word ptr [bx]	;@4673F
	mov	bx, word ptr ds:[84AEh]	;@46741
	inc	word ptr ds:[84AEh]	;@46745
	mov	al, byte ptr es:[bx]	;@46749
@@3:	mov	ah, 0	;@4674C
	mov	word ptr [bp-2], ax	;@4674E
	mov	word ptr [bp-0Eh], ax	;@46751
	mov	cx, 0Fh	;@46754
	mov	bx, 1150h	;@46757
@@4:	mov	ax, word ptr cs:[bx]	;@4675A
	cmp	ax, word ptr [bp-0Eh]	;@4675D
	je	@@5	;@46760
	inc	bx	;@46762
	inc	bx	;@46763
	loop	@@4	;@46764
	jmp	@@6	;@46766
@@5:	jmp	word ptr cs:[bx+1Eh]	;@46769
	db	4Fh, 0Bh, 0FFh, 7Dh, 3, 0E9h, 0E1h, 1, 0E9h, 0D1h, 1, 0Bh, 0FFh	;@4676D
	db	75h, 3, 0E9h, 0D7h, 1, 0E9h, 0C7h, 1, 47h, 0E9h, 0C3h, 1, 0A1h
	db	0AEh, 84h, 3Bh, 6, 0A8h, 84h, 72h, 7, 9Ah, 3Eh, 0, 58h, 3, 0EBh
	db	11h, 8Bh, 1Eh, 98h, 84h, 8Eh, 7, 8Bh, 1Eh, 0AEh, 84h, 0FFh, 6
	db	0AEh, 84h, 26h, 8Ah, 7, '<*t', 7, 0FFh, 0Eh, 0AEh, 84h, 0E9h, 97h
	db	1, 9Ah, 43h, 0, 48h, 3, '96p', 84h, 76h, 0Dh, 8Bh, 1Eh, 70h, 84h
	db	80h, 7Fh, 0FFh, 20h, 75h, 3, 0E9h, 61h, 0FFh, 0B0h, 20h, 50h, 9Ah
	db	52h, 0, 48h, 3, 0E9h, 56h, 0FFh, 0A1h, 0AEh, 84h, 3Bh, 6, 0A8h
	db	84h, 72h, 7, 9Ah, 3Eh, 0, 58h, 3, 0EBh, 11h, 8Bh, 1Eh, 98h, 84h
	db	8Eh, 7, 8Bh, 1Eh, 0AEh, 84h, 0FFh, 6, 0AEh, 84h, 26h, 8Ah, 7, 0B4h
	db	0, 89h, 46h, 0FEh, 83h, 7Eh, 0FEh, 0Dh, 74h, 6, 83h, 7Eh, 0FEh
	db	0Ah, 75h, 27h, 8Ah, 46h, 0FEh, 50h, 90h, 0Eh, 0E8h, 0ECh, 2, '96p'
	db	84h, 76h, 0Dh, 8Bh, 1Eh, 70h, 84h, 80h, 7Fh, 0FFh, 20h, 75h, 3
	db	0E9h, 8, 0FFh, 0B0h, 20h, 50h, 9Ah, 52h, 0, 48h, 3, 0E9h, 0FDh
	db	0FEh, 0FFh, 0Eh, 0AEh, 84h, 0B0h, 5Ch, 0E9h, 15h, 1, 8Ah, 46h
	db	0FEh, 50h, 0FFh, '6^ ', 0FFh, '6\ ', 0B8h, 1, 0, 50h, 9Ah, 2Ah
	db	0, 58h, 3, 0Bh, 0C0h, 74h, 3, 0E9h, 0D8h, 0FEh, 8Ah, 46h, 0FEh
	db	50h, 9Ah, 52h, 0, 48h, 3, 0B8h, 1Ah, 0, 0E9h, 55h, 2, 8Ah, 46h
	db	0FEh, 50h, 90h, 0Eh, 0E8h, 91h, 2, '96p', 84h, 76h, 0Dh, 8Bh, 1Eh
	db	70h, 84h, 80h, 7Fh, 0FFh, 20h, 75h, 3, 0E9h, 0ADh, 0FEh, 0B0h
	db	20h, 50h, 9Ah, 52h, 0, 48h, 3, 0E9h, 0A2h, 0FEh, 8Ah, 46h, 0FEh
	db	50h, 9Ah, 2Ah, 0, 48h, 3, 0E9h, 0BDh, 0, 0A1h, 0AEh, 84h, 3Bh
	db	6, 0A8h, 84h, 72h, 7, 9Ah, 3Eh, 0, 58h, 3, 0EBh, 11h, 8Bh, 1Eh
	db	98h, 84h, 8Eh, 7, 8Bh, 1Eh, 0AEh, 84h, 0FFh, 6, 0AEh, 84h, 26h
	db	8Ah, 7, 0B4h, 0, 89h, 46h, 0FEh
@@6:	cmp	byte ptr ds:[79F6h], 0	;@468BB
	je	@@7	;@468C0
	mov	al, 0FCh	;@468C2
	push	ax	;@468C4
	db	9Ah, 2Ah, 0, 48h, 3	; lcall 0x348, 0x2a	;@468C5
	mov	byte ptr ds:[79F6h], 0	;@468CA
@@7:	mov	bx, word ptr [bp-2]	;@468CF
	cmp	byte ptr [bx+2121h], 0F6h	;@468D2
	jne	@@9	;@468D7
	mov	al, byte ptr [bp-2]	;@468D9
	push	ax	;@468DC
	nop	;@468DD
	push	cs	;@468DE
	call	L46B66	;@468DF
	push	ds	;@468E2
	push	word ptr ds:[8470h]	;@468E3
	xor	ax, ax	;@468E7
	push	ax	;@468E9
	db	9Ah, 20h, 0, 40h, 3	; lcall 0x340, 0x20	;@468EA
	mov	word ptr [bp-10h], ax	;@468EF
	mov	bx, word ptr [bp-10h]	;@468F2
	mov	es, word ptr ds:[7A56h]	;@468F5
	cmp	word ptr es:[bx+2], 0	;@468F9
	jne	@@8	;@468FE
	push	ds	;@46900
	push	word ptr ds:[8470h]	;@46901
	push	cs	;@46905
	call	L4664F	;@46906
	or	ax, ax	;@46909
	jne	@@8	;@4690B
	cmp	word ptr ds:[8470h], 79B9h	;@4690D
	jae	@@8	;@46913
	push	ds	;@46915
	mov	ax, word ptr ds:[8470h]	;@46916
	inc	ax	;@46919
	push	ax	;@4691A
	push	ds	;@4691B
	push	word ptr ds:[8470h]	;@4691C
	push	ds	;@46920
	push	word ptr ds:[8470h]	;@46921
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@46925
	inc	ax	;@4692A
	push	ax	;@4692B
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@4692C
	mov	bx, word ptr ds:[8470h]	;@46931
	mov	byte ptr [bx], 0FCh	;@46935
@@8:	push	ds	;@46938
	push	word ptr ds:[8470h]	;@46939
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4693D
	add	word ptr ds:[8470h], ax	;@46942
	jmp	@@1	;@46946
@@9:	mov	al, byte ptr [bp-2]	;@46949
	push	ax	;@4694C
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@4694D
	jmp	@@1	;@46952
	db	46h, 80h, '< t', 0FAh, 0EBh, 12h, 8Bh, 1Eh, 70h, 84h, 80h, 7Fh	;@46955
	db	0FFh, 20h, 75h, 0Eh, 0C6h, 47h, 0FFh, 0, 0FFh, 0Eh, 70h, 84h, '96p'
	db	84h, 77h, 0E8h, 0B0h, 1Ah, 50h, 9Ah, 52h, 0, 48h, 3, 1Eh, 0B8h
	db	62h, 84h, 50h, 1Eh, 56h, 9Ah, 4, 0, 20h, 1, 40h, 50h, 9Ah, 2Fh
	db	0, 0E0h, 3, 0C4h, 5Eh, 4, 26h, 89h, 7, 0FFh, 36h, 62h, 84h, 26h
	db	0FFh, 37h, 1Eh, 56h, 9Ah, 4, 0, 60h, 1, 0A1h, 0C8h, 88h, 89h, 46h
	db	0F6h, 1Eh, 56h, 9Ah, 4, 0, 20h, 1, 40h, 89h, 46h, 0FCh, 25h, 1
	db	0, 1, 46h, 0FCh, 1Eh, 0B8h, 0C4h, 88h, 50h, 0FFh, 76h, 0FCh, 9Ah
	db	2Fh, 0, 0E0h, 3, 89h, 46h, 0F4h, 0FFh, 36h, 0C4h, 88h, 40h, 50h
	db	1Eh, 56h, 9Ah, 4, 0, 60h, 1, 0FFh, 6, 0F3h, 79h, 33h, 0C0h, 50h
	db	50h, 0FFh, 76h, 0F4h, 9Ah, 48h, 0, 58h, 3, 0A1h, 6Eh, 84h, 89h
	db	46h, 0FAh, 0C7h, 6, 6Eh, 84h, '!#3', 0FFh, 8Bh, 46h, 0F8h, 0A3h
	db	70h, 84h, 8Bh, 1Eh, 70h, 84h, 0C6h, 7, 0, 0Eh, 0E8h, 6Ah, 0F0h
	db	3Dh, 8, 0, 'tM=1', 0, 74h, 2, 0EBh, 0F0h, 80h, 3Eh, 0F7h, 79h
	db	0, 74h, 2Fh, 81h, 3Eh, 70h, 84h, 0B9h, 79h, 73h, 27h, 1Eh, 0A1h
	db	70h, 84h, 40h, 50h, 1Eh, 0FFh, 36h, 70h, 84h, 1Eh, 0FFh, 36h, 70h
	db	84h, 9Ah, 4, 0, 20h, 1, 40h, 50h, 9Ah, 3, 0, 68h, 1, 8Bh, 1Eh
	db	70h, 84h, 0C6h, 7, 0FCh, 0FFh, 6, 70h, 84h, 1Eh, 0FFh, 36h, 70h
	db	84h, 9Ah, 4, 0, 20h, 1, 1, 6, 70h, 84h, 0EBh, 0AAh, 81h, 3Eh, 70h
	db	84h, 0B9h, 79h, 72h, 0Ah, 0B8h, 43h, 0, 50h, 9Ah, 0Dh, 1, 20h
	db	0, 59h, 8Bh, 46h, 0FAh, 0A3h, 6Eh, 84h, 8Bh, 1Eh, 70h, 84h, 0C6h
	db	7, 0, 8Bh, 46h, 0F8h, 0A3h, 70h, 84h, 0A1h, 0AEh, 84h, 3Bh, 6
	db	0A8h, 84h, 72h, 7, 9Ah, 3Eh, 0, 58h, 3, 0EBh, 11h, 8Bh, 1Eh, 98h
	db	84h, 8Eh, 7, 8Bh, 1Eh, 0AEh, 84h, 0FFh, 6, 0AEh, 84h, 26h, 8Ah
	db	7, 0FFh, 0Eh, 0AEh, 84h, 0C6h, 6, 0F6h, 79h, 0, 0C7h, 6, 0CAh
	db	88h, 0, 0, 8Bh, 46h, 0F6h, 0A3h, 0C8h, 88h, 8Bh, 46h, 0FEh, 5Fh
	db	5Eh, 8Bh, 0E5h, 5Dh, 4Dh, 0C2h, 4, 0, 9, 0, 0Ah, 0, 0Dh, 0, 1Ah
	db	0, 20h, 0, 22h, 0, 27h, 0, 28h, 0, 29h, 0, 2Ch, 0, 2Fh, 0, 5Ch
	db	0, 0FBh, 0, 0FCh, 0, 0FFh, 0, 0FBh, 0Eh, 0F2h, 0Eh, 0F2h, 0Eh
	db	0E6h, 0Fh, 0FBh, 0Eh, 0C7h, 0Eh, 0C7h, 0Eh, 12h, 0Eh, 0FDh, 0Dh
	db	8, 0Eh, 16h, 0Eh, 65h, 0Eh, 19h, 0Fh, 19h, 0Fh, 25h, 0Fh
L46AFC:	push	bp	;@46AFC
	mov	bp, sp	;@46AFD
	push	si	;@46AFF
	mov	ax, word ptr ds:[84AEh]	;@46B00
	cmp	ax, word ptr ds:[84A8h]	;@46B03
	jb	@@1	;@46B07
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@46B09
	jmp	short @@2	;@46B0E
@@1:	mov	bx, word ptr ds:[8498h]	;@46B10
	mov	es, word ptr [bx]	;@46B14
	mov	bx, word ptr ds:[84AEh]	;@46B16
	inc	word ptr ds:[84AEh]	;@46B1A
	mov	al, byte ptr es:[bx]	;@46B1E
@@2:	mov	ah, 0	;@46B21
	mov	si, ax	;@46B23
	cmp	byte ptr [bp+6], 0Dh	;@46B25
	jne	@@3	;@46B29
	cmp	si, 0Ah	;@46B2B
	je	@@4	;@46B2E
	dec	word ptr ds:[84AEh]	;@46B30
	jmp	short @@4	;@46B34
@@3:	cmp	si, 0Dh	;@46B36
	je	@@4	;@46B39
	dec	word ptr ds:[84AEh]	;@46B3B
@@4:	inc	word ptr ds:[79EFh]	;@46B3F
	mov	ax, word ptr ds:[79EFh]	;@46B43
	mov	word ptr ds:[68DAh], ax	;@46B46
	cmp	word ptr ds:[5CC2h], 0	;@46B49
	je	@@5	;@46B4E
	db	9Ah, 0BFh, 0, 8, 0	; lcall 8, 0xbf	;@46B50
@@5:	db	9Ah, 25h, 0, 58h, 3	; lcall 0x358, 0x25	;@46B55
	mov	word ptr ds:[8458h], dx	;@46B5A
	mov	word ptr ds:[8456h], ax	;@46B5E
	pop	si	;@46B61
	pop	bp	;@46B62
	retf	2	;@46B63
L46B66:	push	bp	;@46B66
	mov	bp, sp	;@46B67
	push	si	;@46B69
	push	di	;@46B6A
	mov	di, word ptr ds:[8470h]	;@46B6B
	push	di	;@46B6F
	push	ds	;@46B70
	pop	es	;@46B71
	mov	bx, 2121h	;@46B72
	cld	;@46B75
	mov	dx, word ptr [bp+6]	;@46B76
@@1:	cmp	di, 79B9h	;@46B79
	jae	@@2	;@46B7D
	mov	al, dl	;@46B7F
	stosb	;@46B81
@@2:	mov	cx, word ptr ds:[84A8h]	;@46B82
	mov	ax, word ptr ds:[84AEh]	;@46B86
	mov	si, word ptr ds:[8498h]	;@46B89
	mov	ds, word ptr [si]	;@46B8D
	mov	si, ax	;@46B8F
	sub	cx, si	;@46B91
	jcxz	@@6	;@46B93
@@3:	lodsb	;@46B95
	xor	ah, ah	;@46B96
	mov	dx, ax	;@46B98
	xlat	byte ptr es:[bx]	;@46B9A
	cmp	al, 0F6h	;@46B9C
	jne	@@7	;@46B9E
@@4:	cmp	di, 79B9h	;@46BA0
	jae	@@5	;@46BA4
	mov	al, dl	;@46BA6
	stosb	;@46BA8
@@5:	loop	@@3	;@46BA9
@@6:	push	bx	;@46BAB
	push	cx	;@46BAC
	push	es	;@46BAD
	pop	ds	;@46BAE
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@46BAF
	push	ds	;@46BB4
	pop	es	;@46BB5
	pop	cx	;@46BB6
	pop	bx	;@46BB7
	cld	;@46BB8
	mov	dx, ax	;@46BB9
	xlat	;@46BBB
	cmp	al, 0F6h	;@46BBC
	je	@@1	;@46BBE
	cmp	al, 0F5h	;@46BC0
	je	@@1	;@46BC2
	mov	si, word ptr ds:[84AEh]	;@46BC4
	jmp	short @@8	;@46BC8
@@7:	cmp	al, 0F5h	;@46BCA
	je	@@4	;@46BCC
@@8:	push	es	;@46BCE
	pop	ds	;@46BCF
	dec	si	;@46BD0
	mov	word ptr ds:[84AEh], si	;@46BD1
	pop	ax	;@46BD5
	mov	word ptr ds:[8470h], ax	;@46BD6
	mov	cx, di	;@46BD9
	sub	cx, ax	;@46BDB
	mov	bl, byte ptr ds:[171Bh]	;@46BDD
	xor	bh, bh	;@46BE1
	cmp	cx, bx	;@46BE3
	jbe	@@9	;@46BE5
	add	ax, bx	;@46BE7
	mov	di, ax	;@46BE9
@@9:	xor	al, al	;@46BEB
	stosb	;@46BED
	pop	di	;@46BEE
	pop	si	;@46BEF
	pop	bp	;@46BF0
	retf	2	;@46BF1
	push	bp	;@46BF4
	mov	bp, sp	;@46BF5
	push	si	;@46BF7
	push	di	;@46BF8
	mov	si, word ptr ds:[8470h]	;@46BF9
	mov	al, byte ptr ds:[171Bh]	;@46BFD
	cbw	;@46C00
	mov	di, ax	;@46C01
@@10:	mov	al, byte ptr [bp+6]	;@46C03
	mov	byte ptr [si], al	;@46C06
	inc	si	;@46C08
	mov	ax, word ptr ds:[84AEh]	;@46C09
	cmp	ax, word ptr ds:[84A8h]	;@46C0C
	jb	@@11	;@46C10
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@46C12
	jmp	short @@12	;@46C17
@@11:	mov	bx, word ptr ds:[8498h]	;@46C19
	mov	es, word ptr [bx]	;@46C1D
	mov	bx, word ptr ds:[84AEh]	;@46C1F
	inc	word ptr ds:[84AEh]	;@46C23
	mov	al, byte ptr es:[bx]	;@46C27
@@12:	mov	ah, 0	;@46C2A
	mov	word ptr [bp+6], ax	;@46C2C
	dec	di	;@46C2F
	or	di, di	;@46C30
	je	@@13	;@46C32
	mov	bx, word ptr [bp+6]	;@46C34
	cmp	byte ptr [bx+2121h], 0F6h	;@46C37
	je	@@10	;@46C3C
	cmp	byte ptr [bx+2121h], 0F5h	;@46C3E
	je	@@10	;@46C43
	cmp	word ptr [bp+6], 40h	;@46C45
	je	@@10	;@46C49
	cmp	word ptr [bp+6], 24h	;@46C4B
	je	@@10	;@46C4F
@@13:	mov	byte ptr [si], 0	;@46C51
	jmp	short @@17	;@46C54
@@14:	mov	ax, word ptr ds:[84AEh]	;@46C56
	cmp	ax, word ptr ds:[84A8h]	;@46C59
	jb	@@15	;@46C5D
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@46C5F
	jmp	short @@16	;@46C64
@@15:	mov	bx, word ptr ds:[8498h]	;@46C66
	mov	es, word ptr [bx]	;@46C6A
	mov	bx, word ptr ds:[84AEh]	;@46C6C
	inc	word ptr ds:[84AEh]	;@46C70
	mov	al, byte ptr es:[bx]	;@46C74
@@16:	mov	ah, 0	;@46C77
	mov	word ptr [bp+6], ax	;@46C79
@@17:	mov	bx, word ptr [bp+6]	;@46C7C
	cmp	byte ptr [bx+2121h], 0F6h	;@46C7F
	je	@@14	;@46C84
	cmp	byte ptr [bx+2121h], 0F5h	;@46C86
	je	@@14	;@46C8B
	cmp	word ptr [bp+6], 24h	;@46C8D
	je	@@14	;@46C91
	cmp	word ptr [bp+6], 40h	;@46C93
	je	@@14	;@46C97
	dec	word ptr ds:[84AEh]	;@46C99
	pop	di	;@46C9D
	pop	si	;@46C9E
	pop	bp	;@46C9F
	retf	2	;@46CA0
CLASSIFY_IDENTIFIER_BODY:	push	bp	;@46CA3
	mov	bp, sp	;@46CA4
	sub	sp, 16h	;@46CA6
	push	si	;@46CA9
	push	di	;@46CAA
	mov	al, byte ptr ds:[79F6h]	;@46CAB
	cbw	;@46CAE
	mov	word ptr [bp-2], ax	;@46CAF
	mov	byte ptr ds:[79F6h], 0	;@46CB2
	mov	byte ptr ds:[79F7h], 0	;@46CB7
	cmp	word ptr [bp-2], 0	;@46CBC
	je	@@1	;@46CC0
	cmp	byte ptr ds:[79F8h], 0	;@46CC2
	jne	@@1	;@46CC7
	push	ds	;@46CC9
	push	word ptr ds:[8470h]	;@46CCA
	xor	ax, ax	;@46CCE
	push	ax	;@46CD0
	db	9Ah, 20h, 0, 40h, 3	; lcall 0x340, 0x20	;@46CD1
	mov	word ptr ds:[84B2h], ax	;@46CD6
	jmp	@@13	;@46CD9
@@1:	push	ds	;@46CDC
	push	word ptr ds:[8470h]	;@46CDD
	push	cs	;@46CE1
	call	L4664F	;@46CE2
	dec	ax	;@46CE5
	mov	bx, ax	;@46CE6
	cmp	bx, 4	;@46CE8
	jbe	@@2	;@46CEB
	jmp	@@8	;@46CED
@@2:	shl	bx, 1	;@46CF0
	jmp	word ptr cs:[bx+1558h]	;@46CF2
	mov	di, word ptr ds:[8470h]	;@46CF7
	mov	ax, word ptr ds:[7A62h]	;@46CFB
	mov	dx, word ptr ds:[68E0h]	;@46CFE
	mov	word ptr [bp-4], ax	;@46D02
	mov	word ptr [bp-6], dx	;@46D05
	jmp	short @@5	;@46D08
@@3:	les	bx, dword ptr [bp-6]	;@46D0A
	cmp	byte ptr es:[bx], 5Ch	;@46D0D
	jne	@@4	;@46D11
	mov	al, 5Ch	;@46D13
	push	ax	;@46D15
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@46D16
@@4:	les	bx, dword ptr [bp-6]	;@46D1B
	mov	al, byte ptr es:[bx]	;@46D1E
	push	ax	;@46D21
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@46D22
	inc	word ptr [bp-6]	;@46D27
@@5:	les	bx, dword ptr [bp-6]	;@46D2A
	cmp	byte ptr es:[bx], 0	;@46D2D
	jne	@@3	;@46D31
	push	ds	;@46D33
	mov	ax, 8462h	;@46D34
	push	ax	;@46D37
	push	ds	;@46D38
	push	di	;@46D39
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@46D3A
	inc	ax	;@46D3F
	push	ax	;@46D40
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@46D41
	mov	si, ax	;@46D46
	push	word ptr ds:[8462h]	;@46D48
	push	si	;@46D4C
	push	ds	;@46D4D
	push	di	;@46D4E
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@46D4F
	mov	word ptr ds:[8470h], di	;@46D54
@@6:	mov	word ptr ds:[8472h], si	;@46D58
	mov	ax, 22h	;@46D5C
	jmp	@@14	;@46D5F
	push	word ptr ds:[79EFh]	;@46D62
	push	ds	;@46D66
	mov	ax, 79BAh	;@46D67
	push	ax	;@46D6A
	db	9Ah, 0CEh, 0, 48h, 1	; lcall 0x148, 0xce	;@46D6B
	push	ds	;@46D70
	mov	ax, 79BBh	;@46D71
	push	ax	;@46D74
	db	9Ah, 57h, 0, 58h, 3	; lcall 0x358, 0x57	;@46D75
	mov	al, byte ptr ds:[79BAh]	;@46D7A
	cbw	;@46D7D
	jmp	@@14	;@46D7E
	mov	ax, 31h	;@46D81
	jmp	@@14	;@46D84
	push	ss	;@46D87
	lea	ax, [bp-16h]	;@46D88
	push	ax	;@46D8B
	push	ds	;@46D8C
	mov	al, byte ptr ds:[84BFh]	;@46D8D
	cbw	;@46D90
	mov	dx, 3	;@46D91
	imul	dx	;@46D94
	add	ax, 205Dh	;@46D96
	push	ax	;@46D99
	mov	ax, 3	;@46D9A
	push	ax	;@46D9D
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@46D9E
	mov	byte ptr [bp-13h], 20h	;@46DA3
	mov	al, byte ptr ds:[84BEh]	;@46DA7
	cbw	;@46DAA
	mov	bx, 0Ah	;@46DAB
	cwd	;@46DAE
	idiv	bx	;@46DAF
	add	al, 30h	;@46DB1
	mov	byte ptr [bp-12h], al	;@46DB3
	mov	al, byte ptr ds:[84BEh]	;@46DB6
	cbw	;@46DB9
	cwd	;@46DBA
	idiv	bx	;@46DBB
	add	dl, 30h	;@46DBD
	mov	byte ptr [bp-11h], dl	;@46DC0
	mov	byte ptr [bp-10h], 20h	;@46DC3
	push	word ptr ds:[84BCh]	;@46DC7
	push	ss	;@46DCB
	lea	ax, [bp-0Fh]	;@46DCC
	push	ax	;@46DCF
	db	9Ah, 0CEh, 0, 48h, 1	; lcall 0x148, 0xce	;@46DD0
	jmp	short @@7	;@46DD5
	mov	al, byte ptr ds:[84B7h]	;@46DD7
	mov	ah, 0	;@46DDA
	mov	bx, 0Ah	;@46DDC
	cwd	;@46DDF
	idiv	bx	;@46DE0
	add	al, 30h	;@46DE2
	mov	byte ptr [bp-16h], al	;@46DE4
	mov	al, byte ptr ds:[84B7h]	;@46DE7
	mov	ah, 0	;@46DEA
	cwd	;@46DEC
	idiv	bx	;@46DED
	add	dl, 30h	;@46DEF
	mov	byte ptr [bp-15h], dl	;@46DF2
	mov	byte ptr [bp-14h], 3Ah	;@46DF5
	mov	al, byte ptr ds:[84B6h]	;@46DF9
	mov	ah, 0	;@46DFC
	cwd	;@46DFE
	idiv	bx	;@46DFF
	add	al, 30h	;@46E01
	mov	byte ptr [bp-13h], al	;@46E03
	mov	al, byte ptr ds:[84B6h]	;@46E06
	mov	ah, 0	;@46E09
	cwd	;@46E0B
	idiv	bx	;@46E0C
	add	dl, 30h	;@46E0E
	mov	byte ptr [bp-12h], dl	;@46E11
	mov	byte ptr [bp-11h], 3Ah	;@46E14
	mov	al, byte ptr ds:[84B9h]	;@46E18
	mov	ah, 0	;@46E1B
	cwd	;@46E1D
	idiv	bx	;@46E1E
	add	al, 30h	;@46E20
	mov	byte ptr [bp-10h], al	;@46E22
	mov	al, byte ptr ds:[84B9h]	;@46E25
	mov	ah, 0	;@46E28
	cwd	;@46E2A
	idiv	bx	;@46E2B
	add	dl, 30h	;@46E2D
	mov	byte ptr [bp-0Fh], dl	;@46E30
	mov	byte ptr [bp-0Eh], 0	;@46E33
@@7:	push	ds	;@46E37
	mov	ax, 8462h	;@46E38
	push	ax	;@46E3B
	push	ss	;@46E3C
	lea	ax, [bp-16h]	;@46E3D
	push	ax	;@46E40
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@46E41
	inc	ax	;@46E46
	push	ax	;@46E47
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@46E48
	mov	si, ax	;@46E4D
	push	word ptr ds:[8462h]	;@46E4F
	push	si	;@46E53
	push	ss	;@46E54
	lea	ax, [bp-16h]	;@46E55
	push	ax	;@46E58
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@46E59
	jmp	@@6	;@46E5E
@@8:	cmp	byte ptr ds:[79ECh], 0	;@46E61
	je	@@9	;@46E66
	push	ds	;@46E68
	push	word ptr ds:[8470h]	;@46E69
	push	ds	;@46E6D
	mov	ax, 2458h	;@46E6E
	push	ax	;@46E71
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@46E72
	or	ax, ax	;@46E77
	jne	@@9	;@46E79
	call	LEX_DEFINED	;@46E7B
	jmp	short @@14	;@46E7E
@@9:	db	9Ah, 2Fh, 0, 60h, 3	; lcall 0x360, 0x2f	;@46E80
	or	ax, ax	;@46E85
	je	@@13	;@46E87
	call	COLLECT_MACRO_ARGUMENTS	;@46E89
	or	ax, ax	;@46E8C
	jne	@@10	;@46E8E
	mov	ax, 0FFFFh	;@46E90
	jmp	short @@14	;@46E93
@@10:	mov	ax, word ptr ds:[84AEh]	;@46E95
	cmp	ax, word ptr ds:[84A8h]	;@46E98
	jb	@@11	;@46E9C
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@46E9E
	jmp	short @@12	;@46EA3
@@11:	mov	bx, word ptr ds:[8498h]	;@46EA5
	mov	es, word ptr [bx]	;@46EA9
	mov	bx, word ptr ds:[84AEh]	;@46EAB
	inc	word ptr ds:[84AEh]	;@46EAF
	mov	al, byte ptr es:[bx]	;@46EB3
@@12:	mov	ah, 0	;@46EB6
	jmp	short @@14	;@46EB8
@@13:	mov	byte ptr ds:[79F7h], 1	;@46EBA
	mov	ax, 0FFFEh	;@46EBF
@@14:	pop	di	;@46EC2
	pop	si	;@46EC3
	mov	sp, bp	;@46EC4
	pop	bp	;@46EC6
	retf	;@46EC7
	db	11h, 14h, 87h, 13h, 0F2h, 13h, 17h, 14h, 67h, 14h	;@46EC8
LEX_DEFINED:	inc	bp	;@46ED2
	push	bp	;@46ED3
	mov	bp, sp	;@46ED4
	push	si	;@46ED6
	push	di	;@46ED7
	mov	ax, 20h	;@46ED8
	push	ax	;@46EDB
	db	9Ah, 25h, 0, 48h, 3	; lcall 0x348, 0x25	;@46EDC
	mov	si, ax	;@46EE1
	cmp	si, 1Ah	;@46EE3
	jne	@@2	;@46EE6
@@1:	mov	ax, 2Bh	;@46EE8
	push	ax	;@46EEB
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@46EEC
	pop	cx	;@46EF1
	jmp	short @@8	;@46EF2
@@2:	cmp	si, 28h	;@46EF4
	jne	@@3	;@46EF7
	mov	di, 1	;@46EF9
	mov	ax, 20h	;@46EFC
	push	ax	;@46EFF
	db	9Ah, 25h, 0, 48h, 3	; lcall 0x348, 0x25	;@46F00
	mov	si, ax	;@46F05
	cmp	si, 1Ah	;@46F07
	jne	@@4	;@46F0A
	jmp	@@1	;@46F0C
@@3:	xor	di, di	;@46F0E
@@4:	cmp	byte ptr [si+2121h], 0F6h	;@46F10
	je	@@5	;@46F15
	jmp	@@1	;@46F17
@@5:	push	si	;@46F19
	db	9Ah, 48h, 0, 48h, 3	; lcall 0x348, 0x48	;@46F1A
	mov	si, ax	;@46F1F
	or	di, di	;@46F21
	je	@@6	;@46F23
	push	si	;@46F25
	db	9Ah, 25h, 0, 48h, 3	; lcall 0x348, 0x25	;@46F26
	mov	si, ax	;@46F2B
	cmp	si, 29h	;@46F2D
	je	@@7	;@46F30
	mov	ax, 2Bh	;@46F32
	push	ax	;@46F35
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@46F36
	pop	cx	;@46F3B
	dec	word ptr ds:[84AEh]	;@46F3C
	jmp	short @@7	;@46F40
@@6:	dec	word ptr ds:[84AEh]	;@46F42
@@7:	push	ds	;@46F46
	mov	ax, 79BAh	;@46F47
	push	ax	;@46F4A
	db	9Ah, 20h, 0, 60h, 3	; lcall 0x360, 0x20	;@46F4B
	or	ax, ax	;@46F50
	je	@@8	;@46F52
	mov	ax, 31h	;@46F54
	jmp	short @@9	;@46F57
@@8:	mov	ax, 30h	;@46F59
@@9:	pop	di	;@46F5C
	pop	si	;@46F5D
	pop	bp	;@46F5E
	dec	bp	;@46F5F
	ret	;@46F60
SCAN_NUMBER_TEXT:	inc	bp	;@46F61
	push	bp	;@46F62
	mov	bp, sp	;@46F63
	sub	sp, 4	;@46F65
	push	si	;@46F68
	push	di	;@46F69
	mov	word ptr [bp-2], 0	;@46F6A
	xor	di, di	;@46F6F
	cmp	byte ptr [bp+4], 30h	;@46F71
	je	@@1	;@46F75
	jmp	@@10	;@46F77
@@1:	mov	al, 30h	;@46F7A
	push	ax	;@46F7C
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@46F7D
	mov	ax, word ptr ds:[84AEh]	;@46F82
	cmp	ax, word ptr ds:[84A8h]	;@46F85
	jb	@@2	;@46F89
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@46F8B
	jmp	short @@3	;@46F90
@@2:	mov	bx, word ptr ds:[8498h]	;@46F92
	mov	es, word ptr [bx]	;@46F96
	mov	bx, word ptr ds:[84AEh]	;@46F98
	inc	word ptr ds:[84AEh]	;@46F9C
	mov	al, byte ptr es:[bx]	;@46FA0
@@3:	mov	byte ptr [bp+4], al	;@46FA3
	cmp	byte ptr [bp+4], 78h	;@46FA6
	je	@@4	;@46FAA
	cmp	byte ptr [bp+4], 58h	;@46FAC
	jne	@@9	;@46FB0
@@4:	mov	byte ptr ds:[79F6h], 0	;@46FB2
	mov	al, byte ptr [bp+4]	;@46FB7
	push	ax	;@46FBA
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@46FBB
	mov	ax, word ptr ds:[84AEh]	;@46FC0
	cmp	ax, word ptr ds:[84A8h]	;@46FC3
	jb	@@5	;@46FC7
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@46FC9
	jmp	short @@6	;@46FCE
@@5:	mov	bx, word ptr ds:[8498h]	;@46FD0
	mov	es, word ptr [bx]	;@46FD4
	mov	bx, word ptr ds:[84AEh]	;@46FD6
	inc	word ptr ds:[84AEh]	;@46FDA
	mov	al, byte ptr es:[bx]	;@46FDE
@@6:	mov	byte ptr [bp+4], al	;@46FE1
	cbw	;@46FE4
	mov	bx, ax	;@46FE5
	mov	al, byte ptr [bx+2121h]	;@46FE7
	cbw	;@46FEB
	mov	word ptr [bp-4], ax	;@46FEC
	cmp	word ptr [bp-4], -0Bh	;@46FEF
	je	@@8	;@46FF3
	mov	ax, ds	;@46FF5
	mov	dx, ds	;@46FF7
	cmp	ax, dx	;@46FF9
	jne	@@8	;@46FFB
	cmp	word ptr ds:[846Eh], 2121h	;@46FFD
	jne	@@8	;@47003
	cmp	word ptr [bp-4], -0Ah	;@47005
	jne	@@7	;@47009
	mov	al, byte ptr [bp+4]	;@4700B
	cbw	;@4700E
	push	ax	;@4700F
	db	9Ah, 0Fh, 0, 28h, 1	; lcall 0x128, 0xf	;@47010
	cmp	ax, 66h	;@47015
	jle	@@8	;@47018
@@7:	mov	ax, 4Ah	;@4701A
	push	ax	;@4701D
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@4701E
	pop	cx	;@47023
@@8:	mov	si, 10h	;@47024
	jmp	short @@11	;@47027
@@9:	mov	si, 8	;@47029
	jmp	short @@11	;@4702C
@@10:	mov	si, 0Ah	;@4702E
@@11:	mov	al, byte ptr [bp+4]	;@47031
	cbw	;@47034
	sub	ax, 2Eh	;@47035
	mov	bx, ax	;@47038
	cmp	bx, 47h	;@4703A
	jbe	@@12	;@4703D
	jmp	@@48	;@4703F
@@12:	shl	bx, 1	;@47042
	jmp	word ptr cs:[bx+1994h]	;@47044
	cmp	si, 8	;@47049
	jne	@@15	;@4704C
	mov	ax, ds	;@4704E
	mov	dx, ds	;@47050
	cmp	ax, dx	;@47052
	jne	@@13	;@47054
	cmp	word ptr ds:[846Eh], 2121h	;@47056
	je	@@14	;@4705C
@@13:	mov	al, byte ptr [bp+4]	;@4705E
	push	ax	;@47061
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@47062
	jmp	@@52	;@47067
@@14:	mov	ax, 4Ch	;@4706A
	push	ax	;@4706D
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@4706E
	pop	cx	;@47073
	jmp	@@52	;@47074
@@15:	jmp	@@13	;@47077
	mov	ax, ds	;@47079
	mov	dx, ds	;@4707B
	cmp	ax, dx	;@4707D
	jne	@@18	;@4707F
	cmp	word ptr ds:[846Eh], 2121h	;@47081
	jne	@@18	;@47087
	cmp	word ptr [bp-2], 0	;@47089
	je	@@16	;@4708D
	mov	ax, 44h	;@4708F
	push	ax	;@47092
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@47093
	pop	cx	;@47098
@@16:	or	di, di	;@47099
	je	@@17	;@4709B
	mov	ax, 16h	;@4709D
	push	ax	;@470A0
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@470A1
	pop	cx	;@470A6
@@17:	cmp	si, 10h	;@470A7
	jne	@@18	;@470AA
	mov	ax, 4Ah	;@470AC
	push	ax	;@470AF
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@470B0
	pop	cx	;@470B5
@@18:	mov	word ptr [bp-2], 1	;@470B6
	xor	si, si	;@470BB
	jmp	@@13	;@470BD
	mov	byte ptr ds:[79F6h], 0	;@470BF
	cmp	si, 10h	;@470C4
	jne	@@19	;@470C7
	jmp	@@31	;@470C9
@@19:	mov	ax, ds	;@470CC
	mov	dx, ds	;@470CE
	cmp	ax, dx	;@470D0
	jne	@@20	;@470D2
	cmp	word ptr ds:[846Eh], 2121h	;@470D4
	jne	@@20	;@470DA
	or	di, di	;@470DC
	je	@@20	;@470DE
	mov	ax, 45h	;@470E0
	push	ax	;@470E3
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@470E4
	pop	cx	;@470E9
@@20:	mov	di, 1	;@470EA
	xor	si, si	;@470ED
	mov	al, byte ptr [bp+4]	;@470EF
	push	ax	;@470F2
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@470F3
	mov	ax, word ptr ds:[84AEh]	;@470F8
	cmp	ax, word ptr ds:[84A8h]	;@470FB
	jb	@@21	;@470FF
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@47101
	jmp	short @@22	;@47106
@@21:	mov	bx, word ptr ds:[8498h]	;@47108
	mov	es, word ptr [bx]	;@4710C
	mov	bx, word ptr ds:[84AEh]	;@4710E
	inc	word ptr ds:[84AEh]	;@47112
	mov	al, byte ptr es:[bx]	;@47116
@@22:	mov	byte ptr [bp+4], al	;@47119
	cmp	byte ptr [bp+4], 2Dh	;@4711C
	je	@@23	;@47120
	cmp	byte ptr [bp+4], 2Bh	;@47122
	jne	@@26	;@47126
@@23:	mov	al, byte ptr [bp+4]	;@47128
	push	ax	;@4712B
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@4712C
	mov	ax, word ptr ds:[84AEh]	;@47131
	cmp	ax, word ptr ds:[84A8h]	;@47134
	jb	@@24	;@47138
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@4713A
	jmp	short @@25	;@4713F
@@24:	mov	bx, word ptr ds:[8498h]	;@47141
	mov	es, word ptr [bx]	;@47145
	mov	bx, word ptr ds:[84AEh]	;@47147
	inc	word ptr ds:[84AEh]	;@4714B
	mov	al, byte ptr es:[bx]	;@4714F
@@25:	mov	byte ptr [bp+4], al	;@47152
@@26:	mov	al, byte ptr [bp+4]	;@47155
	cbw	;@47158
	mov	bx, ax	;@47159
	cmp	byte ptr [bx+2121h], 0F5h	;@4715B
	jne	@@27	;@47160
	jmp	@@13	;@47162
@@27:	mov	ax, ds	;@47165
	mov	dx, ds	;@47167
	cmp	ax, dx	;@47169
	jne	@@28	;@4716B
	cmp	word ptr ds:[846Eh], 2121h	;@4716D
	jne	@@28	;@47173
	mov	ax, 4Ah	;@47175
	push	ax	;@47178
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@47179
	pop	cx	;@4717E
@@28:	dec	word ptr ds:[84AEh]	;@4717F
	mov	byte ptr ds:[847Eh], 0Ah	;@47183
@@29:	xor	ax, ax	;@47188
@@30:	jmp	@@55	;@4718A
@@31:	jmp	@@13	;@4718D
	cmp	si, 10h	;@47190
	je	@@32	;@47193
	jmp	@@50	;@47195
@@32:	mov	byte ptr ds:[79F6h], 0	;@47198
	jmp	@@13	;@4719D
	mov	ax, ds	;@471A0
	mov	dx, ds	;@471A2
	cmp	ax, dx	;@471A4
	jne	@@33	;@471A6
	cmp	word ptr ds:[846Eh], 2121h	;@471A8
	jne	@@33	;@471AE
	cmp	si, 10h	;@471B0
	je	@@33	;@471B3
	cmp	word ptr [bp-2], 0	;@471B5
	jne	@@33	;@471B9
	or	di, di	;@471BB
	jne	@@33	;@471BD
	mov	ax, 4Ah	;@471BF
	push	ax	;@471C2
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@471C3
	pop	cx	;@471C8
@@33:	mov	byte ptr ds:[79F6h], 0	;@471C9
	mov	al, byte ptr [bp+4]	;@471CE
	push	ax	;@471D1
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@471D2
	cmp	si, 10h	;@471D7
	jne	@@34	;@471DA
	jmp	@@52	;@471DC
@@34:	mov	byte ptr ds:[847Eh], 9	;@471DF
	jmp	@@29	;@471E4
	mov	byte ptr ds:[79F6h], 0	;@471E6
	mov	al, byte ptr [bp+4]	;@471EB
	push	ax	;@471EE
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@471EF
	cmp	word ptr [bp-2], 0	;@471F4
	jne	@@35	;@471F8
	or	di, di	;@471FA
	je	@@36	;@471FC
@@35:	mov	byte ptr ds:[847Eh], 0Bh	;@471FE
	jmp	@@29	;@47203
@@36:	mov	byte ptr ds:[847Eh], 7	;@47205
	mov	ax, word ptr ds:[84AEh]	;@4720A
	cmp	ax, word ptr ds:[84A8h]	;@4720D
	jb	@@37	;@47211
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@47213
	jmp	short @@38	;@47218
@@37:	mov	bx, word ptr ds:[8498h]	;@4721A
	mov	es, word ptr [bx]	;@4721E
	mov	bx, word ptr ds:[84AEh]	;@47220
	inc	word ptr ds:[84AEh]	;@47224
	mov	al, byte ptr es:[bx]	;@47228
@@38:	mov	byte ptr [bp+4], al	;@4722B
	cmp	byte ptr [bp+4], 75h	;@4722E
	je	@@39	;@47232
	cmp	byte ptr [bp+4], 55h	;@47234
	jne	@@40	;@47238
@@39:	mov	byte ptr ds:[847Eh], 8	;@4723A
	mov	al, byte ptr [bp+4]	;@4723F
	push	ax	;@47242
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@47243
	jmp	short @@41	;@47248
@@40:	dec	word ptr ds:[84AEh]	;@4724A
@@41:	jmp	@@51	;@4724E
	cmp	word ptr [bp-2], 0	;@47251
	jne	@@42	;@47255
	or	di, di	;@47257
	je	@@43	;@47259
@@42:	jmp	@@28	;@4725B
@@43:	mov	byte ptr ds:[79F6h], 0	;@4725E
	mov	al, byte ptr [bp+4]	;@47263
	push	ax	;@47266
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@47267
	mov	byte ptr ds:[847Eh], 6	;@4726C
	mov	ax, word ptr ds:[84AEh]	;@47271
	cmp	ax, word ptr ds:[84A8h]	;@47274
	jb	@@44	;@47278
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@4727A
	jmp	short @@45	;@4727F
@@44:	mov	bx, word ptr ds:[8498h]	;@47281
	mov	es, word ptr [bx]	;@47285
	mov	bx, word ptr ds:[84AEh]	;@47287
	inc	word ptr ds:[84AEh]	;@4728B
	mov	al, byte ptr es:[bx]	;@4728F
@@45:	mov	byte ptr [bp+4], al	;@47292
	cmp	byte ptr [bp+4], 6Ch	;@47295
	je	@@46	;@47299
	cmp	byte ptr [bp+4], 4Ch	;@4729B
	jne	@@47	;@4729F
@@46:	mov	byte ptr ds:[847Eh], 8	;@472A1
	mov	al, byte ptr [bp+4]	;@472A6
	push	ax	;@472A9
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@472AA
	jmp	short @@51	;@472AF
@@47:	dec	word ptr ds:[84AEh]	;@472B1
	jmp	short @@51	;@472B5
	db	0EBh, 16h	;@472B7
@@48:	cmp	word ptr [bp-2], 0	;@472B9
	jne	@@49	;@472BD
	or	di, di	;@472BF
	je	@@50	;@472C1
@@49:	jmp	@@28	;@472C3
@@50:	dec	word ptr ds:[84AEh]	;@472C6
	mov	byte ptr ds:[847Eh], 5	;@472CA
@@51:	mov	ax, si	;@472CF
	jmp	@@30	;@472D1
@@52:	mov	ax, word ptr ds:[84AEh]	;@472D4
	cmp	ax, word ptr ds:[84A8h]	;@472D7
	jb	@@53	;@472DB
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@472DD
	jmp	short @@54	;@472E2
@@53:	mov	bx, word ptr ds:[8498h]	;@472E4
	mov	es, word ptr [bx]	;@472E8
	mov	bx, word ptr ds:[84AEh]	;@472EA
	inc	word ptr ds:[84AEh]	;@472EE
	mov	al, byte ptr es:[bx]	;@472F2
@@54:	mov	byte ptr [bp+4], al	;@472F5
	jmp	@@11	;@472F8
@@55:	pop	di	;@472FB
	pop	si	;@472FC
	mov	sp, bp	;@472FD
	pop	bp	;@472FF
	dec	bp	;@47300
	ret	2	;@47301
	db	9, 17h, 49h, 19h, 7, 17h, 7, 17h, 7, 17h, 7, 17h, 7, 17h, 7, 17h	;@47304
	db	7, 17h, 7, 17h, 0D9h, 16h, 0D9h, 16h, 49h, 19h, 49h, 19h, 49h
	db	19h, 49h, 19h, 49h, 19h, 49h, 19h, 49h, 19h, 20h, 18h, 20h, 18h
	db	20h, 18h, 20h, 18h, 4Fh, 17h, 30h, 18h, 49h, 19h, 49h, 19h, 49h
	db	19h, 49h, 19h, 49h, 19h, 76h, 18h, 49h, 19h, 49h, 19h, 49h, 19h
	db	49h, 19h, 49h, 19h, 49h, 19h, 49h, 19h, 49h, 19h, 0E1h, 18h, 49h
	db	19h, 49h, 19h, 49h, 19h, 49h, 19h, 49h, 19h, 49h, 19h, 49h, 19h
	db	49h, 19h, 49h, 19h, 49h, 19h, 49h, 19h, 20h, 18h, 20h, 18h, 20h
	db	18h, 20h, 18h, 4Fh, 17h, 30h, 18h, 49h, 19h, 49h, 19h, 49h, 19h
	db	49h, 19h, 49h, 19h, 76h, 18h, 49h, 19h, 49h, 19h, 49h, 19h, 49h
	db	19h, 49h, 19h, 49h, 19h, 49h, 19h, 49h, 19h, 0E1h, 18h
L47394:	push	bp	;@47394
	mov	bp, sp	;@47395
	sub	sp, 8	;@47397
	mov	ax, word ptr [bp+8]	;@4739A
	mov	dx, word ptr [bp+6]	;@4739D
	mov	word ptr [bp-6], ax	;@473A0
	mov	word ptr [bp-8], dx	;@473A3
	mov	word ptr [bp-2], ds	;@473A6
	mov	word ptr [bp-4], 2421h	;@473A9
	jmp	short @@2	;@473AE
@@1:	les	bx, dword ptr [bp-4]	;@473B0
	mov	al, byte ptr es:[bx]	;@473B3
	les	bx, dword ptr [bp-8]	;@473B6
	cmp	al, byte ptr es:[bx]	;@473B9
	jne	@@3	;@473BC
	inc	word ptr [bp-4]	;@473BE
	inc	word ptr [bp-8]	;@473C1
@@2:	cmp	word ptr [bp-4], 242Bh	;@473C4
	jb	@@1	;@473C9
@@3:	cmp	word ptr [bp-4], 242Bh	;@473CB
	jb	@@4	;@473D0
	mov	ax, 1	;@473D2
	jmp	short @@5	;@473D5
@@4:	xor	ax, ax	;@473D7
@@5:	mov	sp, bp	;@473D9
	pop	bp	;@473DB
	retf	4	;@473DC
CONVERT_NUMBER_TOKEN:	inc	bp	;@473DF
	push	bp	;@473E0
	mov	bp, sp	;@473E1
	push	si	;@473E3
	push	di	;@473E4
	mov	word ptr ds:[8470h], 69BAh	;@473E5
	cmp	word ptr [bp+4], 0	;@473EB
	jne	@@4	;@473EF
	push	ds	;@473F1
	mov	ax, 69BAh	;@473F2
	push	ax	;@473F5
	push	ds	;@473F6
	mov	ax, 8485h	;@473F7
	push	ax	;@473FA
	db	9Ah, 0Ah, 0, 70h, 0	; lcall 0x70, 0xa	;@473FB
	cmp	byte ptr ds:[847Eh], 9	;@47400
	jne	@@1	;@47405
	push	ds	;@47407
	mov	ax, 8485h	;@47408
	push	ax	;@4740B
	db	9Ah, 8, 0, 58h, 0	; lcall 0x58, 8	;@4740C
	jmp	short @@2	;@47411
@@1:	cmp	byte ptr ds:[847Eh], 0Ah	;@47413
	jne	@@2	;@47418
	push	ds	;@4741A
	mov	ax, 8485h	;@4741B
	push	ax	;@4741E
	db	9Ah, 0D7h, 0, 58h, 0	; lcall 0x58, 0xd7	;@4741F
@@2:	cmp	byte ptr ds:[1715h], 1	;@47424
	jne	@@3	;@47429
	push	ds	;@4742B
	mov	ax, 8485h	;@4742C
	push	ax	;@4742F
	push	cs	;@47430
	call	L47394	;@47431
	or	ax, ax	;@47434
	je	@@3	;@47436
	mov	ax, 4Bh	;@47438
	push	ax	;@4743B
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@4743C
	pop	cx	;@47441
	push	ds	;@47442
	mov	ax, 8485h	;@47443
	push	ax	;@47446
	xor	ax, ax	;@47447
	push	ax	;@47449
	mov	ax, 0Ah	;@4744A
	push	ax	;@4744D
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@4744E
@@3:	mov	ax, 33h	;@47453
	jmp	@@30	;@47456
@@4:	mov	word ptr ds:[8487h], 0	;@47459
	mov	word ptr ds:[8485h], 0	;@4745F
	cmp	word ptr [bp+4], 10h	;@47465
	jne	@@5	;@47469
	mov	di, 69BCh	;@4746B
	jmp	short @@9	;@4746E
@@5:	mov	di, 69BAh	;@47470
	jmp	short @@9	;@47473
@@6:	mov	al, byte ptr [di]	;@47475
	cbw	;@47477
	push	ax	;@47478
	db	9Ah, 0Fh, 0, 28h, 1	; lcall 0x128, 0xf	;@47479
	mov	si, ax	;@4747E
	cmp	si, 6Ch	;@47480
	je	@@10	;@47483
	cmp	si, 75h	;@47485
	je	@@10	;@47488
	cmp	byte ptr [si+2121h], 0F6h	;@4748A
	jne	@@7	;@4748F
	add	si, -57h	;@47491
	jmp	short @@8	;@47494
@@7:	sub	si, 30h	;@47496
@@8:	mov	ax, word ptr [bp+4]	;@47499
	cwd	;@4749C
	push	ax	;@4749D
	push	dx	;@4749E
	mov	dx, word ptr ds:[8487h]	;@4749F
	mov	ax, word ptr ds:[8485h]	;@474A3
	pop	cx	;@474A6
	pop	bx	;@474A7
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@474A8
	push	ax	;@474AD
	mov	ax, si	;@474AE
	push	dx	;@474B0
	cwd	;@474B1
	pop	bx	;@474B2
	pop	cx	;@474B3
	add	cx, ax	;@474B4
	adc	bx, dx	;@474B6
	mov	word ptr ds:[8487h], bx	;@474B8
	mov	word ptr ds:[8485h], cx	;@474BC
	inc	di	;@474C0
@@9:	cmp	byte ptr [di], 0	;@474C1
	jne	@@6	;@474C4
@@10:	mov	al, byte ptr ds:[847Eh]	;@474C6
	cbw	;@474C9
	mov	si, ax	;@474CA
	mov	al, byte ptr ds:[847Eh]	;@474CC
	cbw	;@474CF
	cmp	ax, 5	;@474D0
	je	@@13	;@474D3
	cmp	ax, 6	;@474D5
	jne	@@11	;@474D8
	jmp	@@24	;@474DA
@@11:	cmp	ax, 7	;@474DD
	jne	@@12	;@474E0
	jmp	@@26	;@474E2
@@12:	jmp	@@28	;@474E5
@@13:	cmp	word ptr [bp+4], 0Ah	;@474E8
	jne	@@18	;@474EC
	mov	ax, word ptr ds:[8487h]	;@474EE
	mov	dx, word ptr ds:[8485h]	;@474F1
	cmp	ax, word ptr ds:[39D6h]	;@474F5
	jb	@@15	;@474F9
	ja	@@14	;@474FB
	cmp	dx, word ptr ds:[39D4h]	;@474FD
	jbe	@@15	;@47501
@@14:	jmp	@@27	;@47503
@@15:	mov	ax, word ptr ds:[8487h]	;@47506
	mov	dx, word ptr ds:[8485h]	;@47509
	cmp	ax, word ptr ds:[39C6h]	;@4750D
	jae	@@16	;@47511
	jmp	@@28	;@47513
@@16:	ja	@@17	;@47516
	cmp	dx, word ptr ds:[39C4h]	;@47518
	ja	@@17	;@4751C
	jmp	@@28	;@4751E
@@17:	mov	byte ptr ds:[847Eh], 7	;@47521
	jmp	@@28	;@47526
@@18:	mov	ax, word ptr ds:[8487h]	;@47529
	mov	dx, word ptr ds:[8485h]	;@4752C
	cmp	ax, word ptr ds:[39D6h]	;@47530
	jb	@@20	;@47534
	ja	@@19	;@47536
	cmp	dx, word ptr ds:[39D4h]	;@47538
	jbe	@@20	;@4753C
@@19:	jmp	short @@27	;@4753E
@@20:	mov	ax, word ptr ds:[8487h]	;@47540
	mov	dx, word ptr ds:[8485h]	;@47543
	cmp	ax, word ptr ds:[39CEh]	;@47547
	jb	@@22	;@4754B
	ja	@@21	;@4754D
	cmp	dx, word ptr ds:[39CCh]	;@4754F
	jbe	@@22	;@47553
@@21:	mov	byte ptr ds:[847Eh], 7	;@47555
	jmp	short @@28	;@4755A
@@22:	mov	ax, word ptr ds:[8487h]	;@4755C
	mov	dx, word ptr ds:[8485h]	;@4755F
	cmp	ax, word ptr ds:[39C6h]	;@47563
	jb	@@28	;@47567
	ja	@@23	;@47569
	cmp	dx, word ptr ds:[39C4h]	;@4756B
	jbe	@@28	;@4756F
@@23:	mov	byte ptr ds:[847Eh], 6	;@47571
	jmp	short @@28	;@47576
@@24:	mov	ax, word ptr ds:[8487h]	;@47578
	mov	dx, word ptr ds:[8485h]	;@4757B
	cmp	ax, word ptr ds:[39CEh]	;@4757F
	jb	@@28	;@47583
	ja	@@25	;@47585
	cmp	dx, word ptr ds:[39CCh]	;@47587
	jbe	@@28	;@4758B
@@25:	mov	byte ptr ds:[847Eh], 8	;@4758D
	jmp	short @@28	;@47592
@@26:	mov	ax, word ptr ds:[8487h]	;@47594
	mov	dx, word ptr ds:[8485h]	;@47597
	cmp	ax, word ptr ds:[39D6h]	;@4759B
	jb	@@28	;@4759F
	ja	@@27	;@475A1
	cmp	dx, word ptr ds:[39D4h]	;@475A3
	jbe	@@28	;@475A7
@@27:	mov	byte ptr ds:[847Eh], 8	;@475A9
@@28:	cmp	byte ptr ds:[847Eh], 7	;@475AE
	jl	@@29	;@475B3
	cmp	si, 7	;@475B5
	jge	@@29	;@475B8
	mov	ax, 169h	;@475BA
	push	ax	;@475BD
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@475BE
	pop	cx	;@475C3
@@29:	mov	ax, 32h	;@475C4
@@30:	pop	di	;@475C7
	pop	si	;@475C8
	pop	bp	;@475C9
	dec	bp	;@475CA
	ret	2	;@475CB
LEX_CHARACTER:	inc	bp	;@475CE
	push	bp	;@475CF
	mov	bp, sp	;@475D0
	sub	sp, 6	;@475D2
	push	si	;@475D5
	mov	word ptr [bp-6], 0	;@475D6
	xor	si, si	;@475DB
	jmp	short @@3	;@475DD
@@1:	cmp	si, 2	;@475DF
	jge	@@2	;@475E2
	mov	al, byte ptr [bp-2]	;@475E4
	mov	byte ptr [bp+si-6], al	;@475E7
@@2:	inc	si	;@475EA
@@3:	mov	al, 27h	;@475EB
	push	ax	;@475ED
	nop	;@475EE
	push	cs	;@475EF
	call	LEX_ESCAPE	;@475F0
	mov	word ptr [bp-2], ax	;@475F3
	cmp	ax, 0FFFFh	;@475F6
	jne	@@1	;@475F9
	cmp	si, 2	;@475FB
	jle	@@4	;@475FE
	mov	ax, 1Ch	;@47600
	push	ax	;@47603
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@47604
	pop	cx	;@47609
@@4:	cmp	si, 1	;@4760A
	jne	@@7	;@4760D
	mov	word ptr ds:[847Ch], 65h	;@4760F
	cmp	byte ptr ds:[1716h], 0	;@47615
	je	@@5	;@4761A
	mov	al, byte ptr [bp-6]	;@4761C
	mov	ah, 0	;@4761F
	mov	word ptr [bp-4], 0	;@47621
	jmp	short @@6	;@47626
@@5:	mov	al, byte ptr [bp-6]	;@47628
	cbw	;@4762B
	cwd	;@4762C
	mov	word ptr [bp-4], dx	;@4762D
@@6:	mov	word ptr [bp-6], ax	;@47630
@@7:	mov	ax, word ptr [bp-6]	;@47633
	cwd	;@47636
	push	dx	;@47637
	push	ax	;@47638
	mov	ax, 5	;@47639
	push	ax	;@4763C
	call	dword ptr ds:[830Ch]	;@4763D
	mov	word ptr ds:[8487h], dx	;@47641
	mov	word ptr ds:[8485h], ax	;@47645
	mov	byte ptr ds:[847Eh], 5	;@47648
	cmp	si, 1	;@4764D
	jne	@@8	;@47650
	mov	ax, 65h	;@47652
	jmp	short @@9	;@47655
@@8:	mov	ax, 32h	;@47657
@@9:	pop	si	;@4765A
	mov	sp, bp	;@4765B
	pop	bp	;@4765D
	dec	bp	;@4765E
	ret	;@4765F
LEX_ESCAPE:	push	bp	;@47660
	mov	bp, sp	;@47661
	sub	sp, 6	;@47663
	push	si	;@47666
	push	di	;@47667
	mov	word ptr [bp-4], 0	;@47668
	mov	ax, word ptr ds:[84AEh]	;@4766D
	cmp	ax, word ptr ds:[84A8h]	;@47670
	jb	@@1	;@47674
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@47676
	jmp	short @@2	;@4767B
@@1:	mov	bx, word ptr ds:[8498h]	;@4767D
	mov	es, word ptr [bx]	;@47681
	mov	bx, word ptr ds:[84AEh]	;@47683
	inc	word ptr ds:[84AEh]	;@47687
	mov	al, byte ptr es:[bx]	;@4768B
@@2:	mov	ah, 0	;@4768E
	mov	word ptr [bp-2], ax	;@47690
	cmp	word ptr [bp-2], 1Ah	;@47693
	je	@@3	;@47697
	cmp	word ptr [bp-2], 0Ah	;@47699
	je	@@3	;@4769D
	cmp	word ptr [bp-2], 0Dh	;@4769F
	jne	@@5	;@476A3
@@3:	call	LEX_WARNING	;@476A5
	dec	word ptr ds:[84AEh]	;@476A8
@@4:	mov	ax, 0FFFFh	;@476AC
	jmp	@@14	;@476AF
@@5:	mov	al, byte ptr [bp+6]	;@476B2
	cbw	;@476B5
	cmp	ax, word ptr [bp-2]	;@476B6
	jne	@@6	;@476B9
	jmp	@@4	;@476BB
@@6:	cmp	word ptr [bp-2], 5Ch	;@476BD
	je	@@7	;@476C1
	jmp	@@13	;@476C3
@@7:	mov	ax, word ptr ds:[84AEh]	;@476C6
	cmp	ax, word ptr ds:[84A8h]	;@476C9
	jb	@@8	;@476CD
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@476CF
	jmp	short @@9	;@476D4
@@8:	mov	bx, word ptr ds:[8498h]	;@476D6
	mov	es, word ptr [bx]	;@476DA
	mov	bx, word ptr ds:[84AEh]	;@476DC
	inc	word ptr ds:[84AEh]	;@476E0
	mov	al, byte ptr es:[bx]	;@476E4
@@9:	mov	ah, 0	;@476E7
	mov	word ptr [bp-2], ax	;@476E9
	mov	word ptr [bp-6], ax	;@476EC
	mov	cx, 13h	;@476EF
	mov	bx, 1F60h	;@476F2
@@10:	mov	ax, word ptr cs:[bx]	;@476F5
	cmp	ax, word ptr [bp-6]	;@476F8
	je	@@11	;@476FB
	inc	bx	;@476FD
	inc	bx	;@476FE
	loop	@@10	;@476FF
	jmp	@@12	;@47701
@@11:	jmp	word ptr cs:[bx+26h]	;@47704
	db	0E8h, 11h, 2, 0EBh, 9Fh, 0B8h, 7, 0, 0E9h, 0B5h, 1, 0B8h, 9, 0	;@47708
	db	0E9h, 0AFh, 1, 0B8h, 0Ah, 0, 0E9h, 0A9h, 1, 0B8h, 8, 0, 0E9h, 0A3h
	db	1, 0B8h, 0Dh, 0, 0E9h, 9Dh, 1, 0B8h, 0Ch, 0, 0E9h, 97h, 1, 0B8h
	db	0Bh, 0, 0E9h, 91h, 1, 0A1h, 0AEh, 84h, 3Bh, 6, 0A8h, 84h, 72h
	db	7, 9Ah, 3Eh, 0, 58h, 3, 0EBh, 11h, 8Bh, 1Eh, 98h, 84h, 8Eh, 7
	db	8Bh, 1Eh, 0AEh, 84h, 0FFh, 6, 0AEh, 84h, 26h, 8Ah, 7, 0B4h, 0
	db	89h, 46h, 0FEh, 8Bh, 5Eh, 0FEh, 8Ah, 87h, 0A1h, 5Bh, 98h, 0A9h
	db	12h, 0, 75h, 0Ah, 0FFh, 0Eh, 0AEh, 84h, 0B8h, 78h, 0, 0E9h, 54h
	db	1, 33h, 0F6h, 0BFh, 1, 0, 0B1h, 4, 0D3h, 0E6h, 8Bh, 5Eh, 0FEh
	db	0F6h, 87h, 0A1h, 5Bh, 2, 74h, 8, 8Bh, 46h, 0FEh, 5, 0D0h, 0FFh
	db	0EBh, 0Bh, 0FFh, 76h, 0FEh, 9Ah, 0Fh, 0, 28h, 1, 5, 0A9h, 0FFh
	db	3, 0F0h, 83h, 7Eh, 0FCh, 0, 75h, 28h, 8Bh, 0C6h, 99h, 3Bh, 16h
	db	0AEh, 39h, 7Ch, 1Fh, 7Fh, 6, 3Bh, 6, 0ACh, 39h, 76h, 17h, 0A1h
	db	0EFh, 79h, 0A3h, 0DAh, 68h, 0B8h, 4Bh, 0, 50h, 9Ah, 0Dh, 1, 20h
	db	0, 59h, 0C7h, 46h, 0FCh, 1, 0, 33h, 0F6h, 0A1h, 0AEh, 84h, 3Bh
	db	6, 0A8h, 84h, 72h, 7, 9Ah, 3Eh, 0, 58h, 3, 0EBh, 11h, 8Bh, 1Eh
	db	98h, 84h, 8Eh, 7, 8Bh, 1Eh, 0AEh, 84h, 0FFh, 6, 0AEh, 84h, 26h
	db	8Ah, 7, 0B4h, 0, 89h, 46h, 0FEh, 8Bh, 5Eh, 0FEh, 8Ah, 87h, 0A1h
	db	5Bh, 98h, 0A9h, 12h, 0, 75h, 19h, 0FFh, 0Eh, 0AEh, 84h, 83h, 0FFh
	db	3, 7Eh, 0Dh, 0B8h, 7Ah, 1, 50h, 9Ah, 6Fh, 1, 20h, 0, 59h, 0E9h
	db	0ACh, 0, 0E9h, 0A9h, 0, 47h, 0E9h, 5Fh, 0FFh, 8Ah, 46h, 0FEh, 50h
	db	0Eh, 0E8h, 0DAh, 0F2h, 0E9h, 43h, 0FEh, 33h, 0F6h, 33h, 0FFh, 0EBh
	db	6Fh, 8Bh, 0C6h, 0D1h, 0E0h, 0D1h, 0E0h, 0D1h, 0E0h, 3, 46h, 0FEh
	db	5, 0D0h, 0FFh, 8Bh, 0F0h, 83h, 7Eh, 0FCh, 0, 75h, 26h, 99h, 3Bh
	db	16h, 0AEh, 39h, 7Ch, 1Fh, 7Fh, 6, 3Bh, 6, 0ACh, 39h, 76h, 17h
	db	0A1h, 0EFh, 79h, 0A3h, 0DAh, 68h, 0B8h, 4Bh, 0, 50h, 9Ah, 0Dh
	db	1, 20h, 0, 59h, 0C7h, 46h, 0FCh, 1, 0, 33h, 0F6h, 0A1h, 0AEh, 84h
	db	3Bh, 6, 0A8h, 84h, 72h, 7, 9Ah, 3Eh, 0, 58h, 3, 0EBh, 11h, 8Bh
	db	1Eh, 98h, 84h, 8Eh, 7, 8Bh, 1Eh, 0AEh, 84h, 0FFh, 6, 0AEh, 84h
	db	26h, 8Ah, 7, 0B4h, 0, 89h, 46h, 0FEh, 83h, 7Eh, 0FEh, 30h, 7Ch
	db	0Ch, 83h, 7Eh, 0FEh, 37h, 7Fh, 6, 47h, 83h, 0FFh, 3, 7Ch, 8Ch
	db	80h, 7Eh, 6, 27h, 75h, 16h, 83h, 7Eh, 0FEh, 27h, 74h, 10h, 0A1h
	db	0EFh, 79h, 0A3h, 0DAh, 68h, 0B8h, 1Ch, 0, 50h, 9Ah, 0Dh, 1, 20h
	db	0, 59h, 0FFh, 0Eh, 0AEh, 84h, 8Bh, 0C6h, 0EBh, 5
@@12:	jmp	short @@13	;@478C3
@@13:	mov	ax, word ptr [bp-2]	;@478C5
@@14:	pop	di	;@478C8
	pop	si	;@478C9
	mov	sp, bp	;@478CA
	pop	bp	;@478CC
	retf	2	;@478CD
	db	0Ah, 0, 0Dh, 0, 1Ah, 0, 30h, 0, 31h, 0, 32h, 0, 33h, 0, 34h, 0	;@478D0
	db	35h, 0, 36h, 0, 37h, 0, 61h, 0, 62h, 0, 66h, 0, 6Eh, 0, 72h, 0
	db	74h, 0, 76h, 0, 78h, 0, 0AAh, 1Eh, 0AAh, 1Eh, 98h, 1Dh, 0B5h, 1Eh
	db	0B5h, 1Eh, 0B5h, 1Eh, 0B5h, 1Eh, 0B5h, 1Eh, 0B5h, 1Eh, 0B5h, 1Eh
	db	0B5h, 1Eh, 9Dh, 1Dh, 0AFh, 1Dh, 0BBh, 1Dh, 0A9h, 1Dh, 0B5h, 1Dh
	db	0A3h, 1Dh, 0C1h, 1Dh, 0C7h, 1Dh
LEX_WARNING:	inc	bp	;@4791C
	push	bp	;@4791D
	mov	bp, sp	;@4791E
	mov	ax, 56h	;@47920
	push	ax	;@47923
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@47924
	pop	cx	;@47929
	pop	bp	;@4792A
	dec	bp	;@4792B
	ret	;@4792C
LEX_STRING_ESCAPE:	push	bp	;@4792D
	mov	bp, sp	;@4792E
	sub	sp, 6	;@47930
	push	si	;@47933
	push	di	;@47934
	les	bx, dword ptr [bp+6]	;@47935
	mov	si, word ptr es:[bx]	;@47938
	inc	si	;@4793B
	mov	es, word ptr ds:[8462h]	;@4793C
	mov	al, byte ptr es:[si]	;@47940
	mov	ah, 0	;@47943
	mov	word ptr [bp-2], ax	;@47945
	mov	es, word ptr [bp+8]	;@47948
	mov	word ptr es:[bx], si	;@4794B
	mov	word ptr [bp-6], ax	;@4794E
	mov	cx, 10h	;@47951
	mov	bx, 213Fh	;@47954
@@1:	mov	ax, word ptr cs:[bx]	;@47957
	cmp	ax, word ptr [bp-6]	;@4795A
	je	@@2	;@4795D
	inc	bx	;@4795F
	inc	bx	;@47960
	loop	@@1	;@47961
	jmp	@@3	;@47963
@@2:	jmp	word ptr cs:[bx+20h]	;@47966
	db	0B0h, 7, 0E9h, 38h, 1, 0B0h, 9, 0E9h, 33h, 1, 0B0h, 0Ah, 0E9h	;@4796A
	db	2Eh, 1, 0B0h, 8, 0E9h, 29h, 1, 0B0h, 0Dh, 0E9h, 24h, 1, 0B0h, 0Ch
	db	0E9h, 1Fh, 1, 0B0h, 0Bh, 0E9h, 1Ah, 1, 8Eh, 6, 62h, 84h, 26h, 8Ah
	db	4, 0B4h, 0, 89h, 46h, 0FEh, 46h, 8Bh, 5Eh, 0FEh, 8Ah, 87h, 0A1h
	db	5Bh, 98h, 0A9h, 12h, 0, 75h, 5, 0B0h, 78h, 0E9h, 0FBh, 0, 0C7h
	db	46h, 0FCh, 0, 0, 0BFh, 1, 0, 0B1h, 4, 0D3h, 66h, 0FCh, 8Bh, 5Eh
	db	0FEh, 0F6h, 87h, 0A1h, 5Bh, 2, 74h, 8, 8Bh, 46h, 0FEh, 5, 0D0h
	db	0FFh, 0EBh, 0Bh, 0FFh, 76h, 0FEh, 9Ah, 0Fh, 0, 28h, 1, 5, 0A9h
	db	0FFh, 1, 46h, 0FCh, 8Bh, 46h, 0FCh, 99h, 3Bh, 16h, 0AEh, 39h, 7Ch
	db	1Dh, 7Fh, 6, 3Bh, 6, 0ACh, 39h, 76h, 15h, 0A1h, 0EFh, 79h, 0A3h
	db	0DAh, 68h, 0B8h, 4Bh, 0, 50h, 9Ah, 0Dh, 1, 20h, 0, 59h, 0C7h, 46h
	db	0FCh, 0, 0, 8Eh, 6, 62h, 84h, 26h, 8Ah, 4, 0B4h, 0, 89h, 46h, 0FEh
	db	8Bh, 5Eh, 0FEh, 8Ah, 87h, 0A1h, 5Bh, 98h, 0A9h, 12h, 0, 75h, 1Ch
	db	8Bh, 0C6h, 48h, 0C4h, 5Eh, 6, 26h, 89h, 7, 83h, 0FFh, 2, 7Eh, 0Ch
	db	0B8h, 7Ah, 1, 50h, 9Ah, 6Fh, 1, 20h, 0, 59h, 0EBh, 6Ch, 0EBh, 'jFG'
	db	0E9h, 7Ah, 0FFh, 46h, 0C7h, 46h, 0FCh, 0, 0, 33h, 0FFh, 0EBh, 56h
	db	8Bh, 46h, 0FCh, 0D1h, 0E0h, 0D1h, 0E0h, 0D1h, 0E0h, 3, 46h, 0FEh
	db	5, 0D0h, 0FFh, 89h, 46h, 0FCh, 99h, 3Bh, 16h, 0AEh, 39h, 7Ch, 1Dh
	db	7Fh, 6, 3Bh, 6, 0ACh, 39h, 76h, 15h, 0A1h, 0EFh, 79h, 0A3h, 0DAh
	db	68h, 0B8h, 4Bh, 0, 50h, 9Ah, 0Dh, 1, 20h, 0, 59h, 0C7h, 46h, 0FCh
	db	0, 0, 8Eh, 6, 62h, 84h, 26h, 8Ah, 4, 0B4h, 0, 89h, 46h, 0FEh, 83h
	db	7Eh, 0FEh, 30h, 7Ch, 13h, 83h, 7Eh, 0FEh, 37h, 7Fh, 0Dh, 0C4h
	db	5Eh, 6, 26h, 89h, '7FG', 83h, 0FFh, 3, 7Ch, 0A5h, 8Ah, 46h, 0FCh
	db	0EBh, 3
@@3:	mov	al, byte ptr [bp-2]	;@47AA4
	pop	di	;@47AA7
	pop	si	;@47AA8
	mov	sp, bp	;@47AA9
	pop	bp	;@47AAB
	retf	4	;@47AAC
	db	30h, 0, 31h, 0, 32h, 0, 33h, 0, 34h, 0, 35h, 0, 36h, 0, 37h, 0	;@47AAF
	db	61h, 0, 62h, 0, 66h, 0, 6Eh, 0, 72h, 0, 74h, 0, 76h, 0, 78h, 0
	db	0CAh, 20h, 0CAh, 20h, 0CAh, 20h, 0CAh, 20h, 0CAh, 20h, 0CAh, 20h
	db	0CAh, 20h, 0CAh, 20h, 0FAh, 1Fh, 9, 20h, 13h, 20h, 4, 20h, 0Eh
	db	20h, 0FFh, 1Fh, 18h, 20h, 1Dh, 20h
LEX_POOL_SCAN:	push	bp	;@47AEF
	mov	bp, sp	;@47AF0
	sub	sp, 6	;@47AF2
	push	si	;@47AF5
	push	di	;@47AF6
	mov	si, word ptr [bp+6]	;@47AF7
	mov	word ptr ds:[8485h], 0	;@47AFA
	xor	di, di	;@47B00
	cmp	word ptr ds:[8472h], 0	;@47B02
	jne	@@1	;@47B07
	jmp	@@21	;@47B09
@@1:	mov	ax, word ptr ds:[8472h]	;@47B0C
	mov	word ptr [bp-6], ax	;@47B0F
	jmp	@@17	;@47B12
@@2:	mov	es, word ptr ds:[8462h]	;@47B15
	mov	bx, word ptr [bp-6]	;@47B19
	mov	al, byte ptr es:[bx]	;@47B1C
	mov	byte ptr [bp-3], al	;@47B1F
	cmp	byte ptr [bp-3], 0FCh	;@47B22
	jne	@@3	;@47B26
	jmp	@@16	;@47B28
@@3:	cmp	byte ptr [bp-3], 0FBh	;@47B2B
	jne	@@4	;@47B2F
	jmp	@@16	;@47B31
@@4:	cmp	byte ptr [bp-3], 0FFh	;@47B34
	jne	@@6	;@47B38
	inc	word ptr [bp-6]	;@47B3A
	mov	es, word ptr ds:[8462h]	;@47B3D
	mov	bx, word ptr [bp-6]	;@47B41
	mov	al, byte ptr es:[bx]	;@47B44
@@5:	mov	byte ptr [bp-3], al	;@47B47
	jmp	@@14	;@47B4A
@@6:	mov	es, word ptr ds:[8462h]	;@47B4D
	mov	bx, word ptr [bp-6]	;@47B51
	cmp	byte ptr es:[bx], 1Ah	;@47B54
	jne	@@7	;@47B58
	jmp	@@18	;@47B5A
@@7:	mov	es, word ptr ds:[8462h]	;@47B5D
	mov	bx, word ptr [bp-6]	;@47B61
	cmp	byte ptr es:[bx], 5Ch	;@47B64
	jne	@@11	;@47B68
	or	di, di	;@47B6A
	jne	@@8	;@47B6C
	push	ss	;@47B6E
	lea	ax, [bp-6]	;@47B6F
	push	ax	;@47B72
	push	cs	;@47B73
	call	LEX_STRING_ESCAPE	;@47B74
	jmp	@@5	;@47B77
@@8:	mov	bx, word ptr [bp-6]	;@47B79
	mov	es, word ptr ds:[8462h]	;@47B7C
	mov	al, byte ptr es:[bx+1]	;@47B80
	mov	ah, 0	;@47B84
	cmp	ax, di	;@47B86
	jne	@@14	;@47B88
	cmp	si, 2	;@47B8A
	jne	@@9	;@47B8D
	mov	al, 5Ch	;@47B8F
	push	ax	;@47B91
	db	9Ah, 2Ah, 0, 0A8h, 4	; lcall 0x4a8, 0x2a	;@47B92
	jmp	short @@10	;@47B97
@@9:	cmp	si, 1	;@47B99
	jne	@@10	;@47B9C
	mov	al, 5Ch	;@47B9E
	push	ax	;@47BA0
	call	dword ptr ds:[89FCh]	;@47BA1
@@10:	inc	word ptr [bp-6]	;@47BA5
	mov	es, word ptr ds:[8462h]	;@47BA8
	mov	bx, word ptr [bp-6]	;@47BAC
	mov	al, byte ptr es:[bx]	;@47BAF
	mov	byte ptr [bp-3], al	;@47BB2
	jmp	short @@14	;@47BB5
@@11:	mov	es, word ptr ds:[8462h]	;@47BB7
	mov	bx, word ptr [bp-6]	;@47BBB
	cmp	byte ptr es:[bx], 22h	;@47BBE
	je	@@12	;@47BC2
	cmp	byte ptr es:[bx], 27h	;@47BC4
	jne	@@14	;@47BC8
@@12:	or	di, di	;@47BCA
	jne	@@13	;@47BCC
	mov	es, word ptr ds:[8462h]	;@47BCE
	mov	bx, word ptr [bp-6]	;@47BD2
	mov	al, byte ptr es:[bx]	;@47BD5
	mov	ah, 0	;@47BD8
	mov	di, ax	;@47BDA
	jmp	short @@14	;@47BDC
@@13:	mov	es, word ptr ds:[8462h]	;@47BDE
	mov	bx, word ptr [bp-6]	;@47BE2
	mov	al, byte ptr es:[bx]	;@47BE5
	mov	ah, 0	;@47BE8
	cmp	ax, di	;@47BEA
	jne	@@14	;@47BEC
	xor	di, di	;@47BEE
@@14:	inc	word ptr ds:[8485h]	;@47BF0
	cmp	si, 2	;@47BF4
	jne	@@15	;@47BF7
	mov	al, byte ptr [bp-3]	;@47BF9
	push	ax	;@47BFC
	db	9Ah, 2Ah, 0, 0A8h, 4	; lcall 0x4a8, 0x2a	;@47BFD
	jmp	short @@16	;@47C02
@@15:	cmp	si, 1	;@47C04
	jne	@@16	;@47C07
	mov	al, byte ptr [bp-3]	;@47C09
	push	ax	;@47C0C
	call	dword ptr ds:[89FCh]	;@47C0D
@@16:	inc	word ptr [bp-6]	;@47C11
@@17:	mov	es, word ptr ds:[8462h]	;@47C14
	mov	bx, word ptr [bp-6]	;@47C18
	cmp	byte ptr es:[bx], 0	;@47C1B
	je	@@18	;@47C1F
	jmp	@@2	;@47C21
@@18:	mov	word ptr ds:[8472h], 0	;@47C24
	jmp	short @@22	;@47C2A
@@19:	inc	word ptr ds:[8485h]	;@47C2C
	cmp	si, 2	;@47C30
	jne	@@20	;@47C33
	mov	al, byte ptr [bp-2]	;@47C35
	push	ax	;@47C38
	db	9Ah, 2Ah, 0, 0A8h, 4	; lcall 0x4a8, 0x2a	;@47C39
	jmp	short @@21	;@47C3E
@@20:	cmp	si, 1	;@47C40
	jne	@@21	;@47C43
	mov	al, byte ptr [bp-2]	;@47C45
	push	ax	;@47C48
	call	dword ptr ds:[89FCh]	;@47C49
@@21:	mov	al, 22h	;@47C4D
	push	ax	;@47C4F
	push	cs	;@47C50
	call	LEX_ESCAPE	;@47C51
	mov	word ptr [bp-2], ax	;@47C54
	cmp	ax, 0FFFFh	;@47C57
	jne	@@19	;@47C5A
@@22:	pop	di	;@47C5C
	pop	si	;@47C5D
	mov	sp, bp	;@47C5E
	pop	bp	;@47C60
	retf	2	;@47C61
LEX_POOL_CHAR:	push	bp	;@47C64
	mov	bp, sp	;@47C65
	push	si	;@47C67
	push	di	;@47C68
	cmp	word ptr ds:[8472h], 0	;@47C69
	jne	@@1	;@47C6E
	jmp	@@13	;@47C70
@@1:	cmp	word ptr [bp+6], 0	;@47C73
	jne	@@3	;@47C77
	xor	di, di	;@47C79
	jmp	short @@3	;@47C7B
@@2:	inc	word ptr ds:[8472h]	;@47C7D
@@3:	mov	es, word ptr ds:[8462h]	;@47C81
	mov	bx, word ptr ds:[8472h]	;@47C85
	cmp	byte ptr es:[bx], 0FCh	;@47C89
	je	@@2	;@47C8D
	cmp	byte ptr es:[bx], 0FBh	;@47C8F
	je	@@2	;@47C93
	mov	al, byte ptr es:[bx]	;@47C95
	mov	ah, 0	;@47C98
	mov	si, ax	;@47C9A
	cmp	si, 0FFh	;@47C9C
	jne	@@5	;@47CA0
	inc	word ptr ds:[8472h]	;@47CA2
	mov	bx, word ptr ds:[8472h]	;@47CA6
	mov	al, byte ptr es:[bx]	;@47CAA
@@4:	mov	ah, 0	;@47CAD
	mov	si, ax	;@47CAF
	jmp	short @@12	;@47CB1
@@5:	cmp	si, 5Ch	;@47CB3
	jne	@@7	;@47CB6
	or	di, di	;@47CB8
	jne	@@6	;@47CBA
	push	ds	;@47CBC
	mov	ax, 8472h	;@47CBD
	push	ax	;@47CC0
	push	cs	;@47CC1
	call	LEX_STRING_ESCAPE	;@47CC2
	jmp	@@4	;@47CC5
@@6:	mov	bx, word ptr ds:[8472h]	;@47CC7
	mov	es, word ptr ds:[8462h]	;@47CCB
	mov	al, byte ptr es:[bx+1]	;@47CCF
	mov	ah, 0	;@47CD3
	cmp	ax, di	;@47CD5
	jne	@@12	;@47CD7
	xor	di, di	;@47CD9
	jmp	short @@12	;@47CDB
@@7:	cmp	si, 1Ah	;@47CDD
	je	@@8	;@47CE0
	or	si, si	;@47CE2
	jne	@@9	;@47CE4
@@8:	mov	word ptr ds:[8472h], 0	;@47CE6
	mov	ax, 0FFFFh	;@47CEC
	jmp	short @@15	;@47CEF
@@9:	cmp	si, 22h	;@47CF1
	je	@@10	;@47CF4
	cmp	si, 27h	;@47CF6
	jne	@@12	;@47CF9
@@10:	or	di, di	;@47CFB
	jne	@@11	;@47CFD
	mov	di, si	;@47CFF
	jmp	short @@12	;@47D01
@@11:	cmp	di, si	;@47D03
	jne	@@12	;@47D05
	xor	di, di	;@47D07
@@12:	inc	word ptr ds:[8472h]	;@47D09
	jmp	short @@14	;@47D0D
@@13:	mov	al, 22h	;@47D0F
	push	ax	;@47D11
	push	cs	;@47D12
	call	LEX_ESCAPE	;@47D13
	mov	si, ax	;@47D16
@@14:	mov	ax, si	;@47D18
@@15:	pop	di	;@47D1A
	pop	si	;@47D1B
	pop	bp	;@47D1C
	retf	2	;@47D1D
LEX_POOL_FLUSH:	push	bp	;@47D20
	mov	bp, sp	;@47D21
	sub	sp, 8	;@47D23
	push	si	;@47D26
	push	di	;@47D27
	xor	si, si	;@47D28
	xor	si, si	;@47D2A
	mov	di, word ptr ds:[8470h]	;@47D2C
	mov	ax, word ptr ds:[79DEh]	;@47D30
	or	ax, word ptr ds:[79E0h]	;@47D33
	je	@@5	;@47D37
	mov	ax, word ptr ds:[79E0h]	;@47D39
	mov	dx, word ptr ds:[79DEh]	;@47D3C
	mov	word ptr [bp-4], ax	;@47D40
	mov	word ptr [bp-6], dx	;@47D43
	jmp	short @@3	;@47D46
@@1:	les	bx, dword ptr [bp-6]	;@47D48
	cmp	byte ptr es:[bx], 0FCh	;@47D4B
	je	@@2	;@47D4F
	inc	si	;@47D51
	les	bx, dword ptr [bp-6]	;@47D52
	mov	al, byte ptr es:[bx]	;@47D55
	push	ax	;@47D58
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@47D59
@@2:	inc	word ptr [bp-6]	;@47D5E
@@3:	les	bx, dword ptr [bp-6]	;@47D61
	cmp	byte ptr es:[bx], 0	;@47D64
	jne	@@1	;@47D68
	mov	word ptr ds:[79E0h], 0	;@47D6A
	mov	word ptr ds:[79DEh], 0	;@47D70
	jmp	short @@6	;@47D76
@@4:	inc	si	;@47D78
	mov	al, byte ptr [bp-2]	;@47D79
	push	ax	;@47D7C
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@47D7D
@@5:	mov	al, 22h	;@47D82
	push	ax	;@47D84
	push	cs	;@47D85
	call	LEX_ESCAPE	;@47D86
	mov	word ptr [bp-2], ax	;@47D89
	cmp	ax, 0FFFFh	;@47D8C
	jne	@@4	;@47D8F
@@6:	mov	al, 3Bh	;@47D91
	push	ax	;@47D93
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@47D94
	push	ds	;@47D99
	mov	ax, 7AB8h	;@47D9A
	push	ax	;@47D9D
	push	ds	;@47D9E
	push	di	;@47D9F
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@47DA0
	inc	ax	;@47DA5
	push	ax	;@47DA6
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@47DA7
	mov	word ptr [bp-8], ax	;@47DAC
	push	word ptr ds:[7AB8h]	;@47DAF
	push	word ptr [bp-8]	;@47DB3
	push	ds	;@47DB6
	push	di	;@47DB7
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@47DB8
	mov	word ptr ds:[8470h], di	;@47DBD
	mov	ax, word ptr [bp-8]	;@47DC1
	pop	di	;@47DC4
	pop	si	;@47DC5
	mov	sp, bp	;@47DC6
	pop	bp	;@47DC8
	retf	;@47DC9
O106	ends

G47DCA	segment byte public 'CODE'
	db	0Ah, 0, 27h, 0, 42h, 0, 5Fh, 0, 7Ch, 0, 99h, 0, 0B6h, 0, 14h, 1	;@47DCA
	db	60h, 1, 9Dh, 1, 0B1h, 1, 5Eh, 2, 81h, 2, 0C2h, 2, 0EBh, 2, 0F9h
	db	2, 2Fh, 3, 76h, 3, 91h, 3, 0B4h, 3, 0C9h, 3, 17h, 4, 32h, 4, 8Fh
	db	4, 0B0h, 4, 0D1h, 4, 0ECh, 4, 2Bh, 5, 46h, 5, 90h, 5, 0DCh, 5
	db	0F7h, 5, 45h, 6, 6Ch, 6, 0ABh, 6, 0C6h, 6, 1, 7, 4Dh, 7, 68h, 7
	db	0A3h, 7, 0F2h, 7, 22h, 8, 3Fh, 8, 6Ch, 8, 89h, 8, 0ACh, 8, 0C9h
	db	8, 0DEh, 8, 0FBh, 8, 0Ah, 9, 2Ah, 9, 36h, 9, 4Eh, 9, 72h, 9, 8Dh
	db	9, 0CBh, 9, 0D4h, 9, 0E2h, 9, 0EAh, 9, 0FCh, 9, 65h, 0Ah, 77h
	db	0Ah, 0C2h, 0Ah, 0D4h, 0Ah, 0E0h, 0Ah, 1, 0Bh, 33h, 0Bh, 58h, 0Bh
	db	8Eh, 0Bh, 0ADh, 0Bh, 0E0h, 0Bh, 0EAh, 0Bh, 28h, 0Ch, 31h, 0Ch
	db	58h, 0Ch, 0B4h, 0Ch, 0CAh, 0Ch, 0D5h, 0Ch, 7, 0Dh, 28h, 0Dh, 45h
	db	0Dh, 5Eh, 0Dh, 77h, 0Dh, 90h, 0Dh, 0C7h, 0Dh, 22h, 0Eh, 45h, 0Eh
	db	60h, 0Eh, 71h, 0Eh, 0B9h, 0Eh, 0DAh, 0Eh, 0EAh, 0Eh, 14h, 0Fh
	db	20h, 0Fh, 31h, 0Fh, 58h, 0Fh, 7Dh, 0Fh, 0B8h, 0Fh, 0BFh, 0Fh, 0D0h
	db	0Fh, 0E0h, 0Fh, 0Bh, 10h, 17h, 10h, 1Eh, 10h, 32h, 10h, 3Fh, 10h
	db	56h, 10h, 66h, 10h, 76h, 10h, 0C5h, 10h, 0CCh, 10h, 0E1h, 10h
	db	0F8h, 10h, 1Ah, 11h, 9Ch, 11h, 0E3h, 11h, 0E8h, 11h, 42h, 12h
	db	0A5h, 12h, 0F2h, 12h, 64h, 13h, 0A9h, 13h, 0B5h, 13h, 0CDh, 13h
	db	0D4h, 13h, 0E2h, 13h, 0FEh, 13h, 8, 14h, 31h, 14h, 63h, 14h, 0D4h
	db	14h, 0DBh, 14h, 0ECh, 14h, 5, 15h, 13h, 15h, 31h, 15h, 6Fh, 15h
	db	7Fh, 15h, 93h, 15h, 0ADh, 15h, 0B9h, 15h, 0C9h, 15h, 0DEh, 15h
	db	10h, 16h, 1Eh, 16h, 4Eh, 16h, 5Ch, 16h, 0A3h, 16h, 0B1h, 16h, 0F5h
	db	16h, 1, 17h, 26h, 17h, 34h, 17h, 43h, 17h, 77h, 17h, 86h, 17h
	db	94h, 17h, 0BFh, 17h, 0CDh, 17h, 0Ch, 18h, 56h, 18h, 65h, 18h, 82h
	db	18h, 0A6h, 18h, 0D6h, 18h, 0FAh, 18h, 0Dh, 19h, 3Dh, 19h, 70h
	db	19h, 8Eh, 1Ah, 9Fh, 1Ah, 0B2h, 1Ah, 0CFh, 1Ah, 0E1h, 1Ah, 0Ch
	db	1Bh, 3Bh, 1Bh, 51h, 1Ch, 97h, 1Ch, 9, 1Dh, 62h, 1Dh, 0D3h, 1Dh
	db	25h, 1Eh, 50h, 1Eh, 66h, 1Eh, 9Dh, 1Eh, 0EDh, 1Eh, 3, 1Fh, 48h
	db	1Fh, 0B7h, 1Fh, 61h, 20h, 88h, 20h, 0BEh, 20h, 2, '!%"', 90h, 22h
	db	0CCh, 22h, 0ECh, 23h, 10h, 24h, 27h, '$3$:$K$', 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0
G47DCA	ends

O107	segment para public 'CODE'
	assume	cs:O107
BCC_INPUT_POP:	inc	bp	;@47F80
	push	bp	;@47F81
	mov	bp, sp	;@47F82
	push	si	;@47F84
	mov	bx, word ptr ds:[8398h]	;@47F85
	mov	es, word ptr ds:[8490h]	;@47F89
	mov	si, word ptr es:[bx+0Ah]	;@47F8D
	mov	word ptr ds:[8398h], si	;@47F91
	mov	ax, word ptr es:[si+6]	;@47F95
	mov	word ptr ds:[8498h], ax	;@47F99
	mov	ax, word ptr es:[si+8]	;@47F9C
	add	ax, word ptr es:[si+4]	;@47FA0
	mov	word ptr ds:[84AEh], ax	;@47FA4
	mov	ax, word ptr es:[si+8]	;@47FA7
	add	ax, word ptr es:[si+2]	;@47FAB
	mov	word ptr ds:[84A8h], ax	;@47FAF
	pop	si	;@47FB2
	pop	bp	;@47FB3
	dec	bp	;@47FB4
	ret	;@47FB5
BCC_INPUT_PUSH:	inc	bp	;@47FB6
	push	bp	;@47FB7
	mov	bp, sp	;@47FB8
	push	si	;@47FBA
	mov	si, word ptr [bp+4]	;@47FBB
	cmp	word ptr ds:[8398h], 0	;@47FBE
	je	@@1	;@47FC3
	mov	bx, word ptr ds:[8398h]	;@47FC5
	mov	es, word ptr ds:[8490h]	;@47FC9
	mov	ax, word ptr ds:[84AEh]	;@47FCD
	sub	ax, word ptr es:[bx+8]	;@47FD0
	mov	word ptr es:[bx+4], ax	;@47FD4
@@1:	mov	es, word ptr ds:[8490h]	;@47FD8
	mov	ax, word ptr ds:[8398h]	;@47FDC
	mov	word ptr es:[si+0Ah], ax	;@47FDF
	mov	word ptr ds:[8398h], si	;@47FE3
	mov	ax, word ptr es:[si+6]	;@47FE7
	mov	word ptr ds:[8498h], ax	;@47FEB
	mov	ax, word ptr es:[si+8]	;@47FEE
	add	ax, word ptr es:[si+4]	;@47FF2
	mov	word ptr ds:[84AEh], ax	;@47FF6
	mov	ax, word ptr es:[si+8]	;@47FF9
	add	ax, word ptr es:[si+2]	;@47FFD
	mov	word ptr ds:[84A8h], ax	;@48001
	pop	si	;@48004
	pop	bp	;@48005
	dec	bp	;@48006
	ret	2	;@48007
	push	bp	;@4800A
	mov	bp, sp	;@4800B
	push	si	;@4800D
	push	di	;@4800E
	push	word ptr [bp+8]	;@4800F
	push	word ptr [bp+6]	;@48012
	xor	ax, ax	;@48015
	push	ax	;@48017
	db	9Ah, 3, 0, 0F8h, 0	; lcall 0xf8, 3	;@48018
	mov	di, ax	;@4801D
	cmp	di, -1	;@4801F
	jne	@@2	;@48022
	xor	ax, ax	;@48024
	jmp	@@3	;@48026
@@2:	push	ds	;@48029
	mov	ax, 8490h	;@4802A
	push	ax	;@4802D
	mov	ax, 1016h	;@4802E
	push	ax	;@48031
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@48032
	mov	si, ax	;@48037
	mov	es, word ptr ds:[8490h]	;@48039
	mov	word ptr es:[si], di	;@4803D
	mov	word ptr es:[si+2], 0	;@48040
	mov	word ptr es:[si+6], 8490h	;@48046
	add	ax, 16h	;@4804C
	mov	word ptr es:[si+8], ax	;@4804F
	mov	word ptr es:[si+4], 0	;@48053
	mov	ax, word ptr ds:[68E0h]	;@48059
	mov	word ptr es:[si+0Ch], ax	;@4805C
	mov	ax, word ptr ds:[79EFh]	;@48060
	mov	word ptr es:[si+0Eh], ax	;@48063
	mov	ax, word ptr ds:[8450h]	;@48067
	mov	word ptr es:[si+14h], ax	;@4806A
	push	si	;@4806E
	call	BCC_INPUT_PUSH	;@4806F
	mov	word ptr ds:[84A0h], si	;@48072
	push	ds	;@48076
	mov	ax, 7A62h	;@48077
	push	ax	;@4807A
	push	word ptr [bp+8]	;@4807B
	push	word ptr [bp+6]	;@4807E
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@48081
	inc	ax	;@48086
	push	ax	;@48087
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@48088
	mov	word ptr ds:[68E0h], ax	;@4808D
	push	word ptr ds:[7A62h]	;@48090
	push	word ptr ds:[68E0h]	;@48094
	push	word ptr [bp+8]	;@48098
	push	word ptr [bp+6]	;@4809B
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@4809E
	mov	word ptr ds:[79EFh], 0	;@480A3
	push	ds	;@480A9
	mov	ax, 2462h	;@480AA
	push	ax	;@480AD
	nop	;@480AE
	push	cs	;@480AF
	call	L48426	;@480B0
	mov	es, word ptr ds:[8490h]	;@480B3
	mov	word ptr es:[si+12h], 0	;@480B7
	mov	ax, word ptr ds:[79F1h]	;@480BD
	mov	word ptr es:[si+10h], ax	;@480C0
	push	word ptr ds:[68E0h]	;@480C4
	db	9Ah, 2Fh, 0, 0, 5	; lcall 0x500, 0x2f	;@480C8
	mov	word ptr ds:[79F1h], ax	;@480CD
	mov	ax, 1	;@480D0
@@3:	pop	di	;@480D3
	pop	si	;@480D4
	pop	bp	;@480D5
	retf	4	;@480D6
RETURN_MINUS_ONE_STUB:	inc	bp	;@480D9
	push	bp	;@480DA
	mov	bp, sp	;@480DB
	mov	ax, 0FFFFh	;@480DD
	pop	bp	;@480E0
	dec	bp	;@480E1
	ret	;@480E2
	push	bp	;@480E3
	mov	bp, sp	;@480E4
	push	si	;@480E6
	push	di	;@480E7
	mov	di, word ptr [bp+6]	;@480E8
	cmp	word ptr ds:[8398h], 0	;@480EB
	jne	@@2	;@480F0
@@1:	xor	ax, ax	;@480F2
	jmp	@@10	;@480F4
@@2:	mov	es, word ptr ds:[8490h]	;@480F7
	mov	bx, word ptr ds:[8398h]	;@480FB
	cmp	word ptr es:[bx], 0C9h	;@480FF
	jne	@@4	;@48104
@@3:	mov	word ptr ds:[8496h], 0	;@48106
	mov	ax, word ptr ds:[8398h]	;@4810C
	mov	word ptr ds:[8494h], ax	;@4810F
	call	BCC_INPUT_POP	;@48112
	jmp	@@9	;@48115
@@4:	mov	si, word ptr ds:[8398h]	;@48118
	mov	es, word ptr ds:[8490h]	;@4811C
	mov	bx, word ptr ds:[8398h]	;@48120
	mov	ax, word ptr es:[bx]	;@48124
	cmp	ax, 0C9h	;@48127
	je	@@5	;@4812A
	cmp	ax, 0CAh	;@4812C
	je	@@5	;@4812F
	jmp	short @@6	;@48131
@@5:	jmp	@@3	;@48133
@@6:	mov	es, word ptr ds:[8490h]	;@48135
	mov	ax, word ptr es:[si+14h]	;@48139
	cmp	ax, word ptr ds:[8450h]	;@4813D
	je	@@7	;@48141
	or	di, di	;@48143
	jne	@@7	;@48145
	mov	bx, word ptr ds:[8450h]	;@48147
	mov	es, word ptr ds:[8474h]	;@4814B
	push	word ptr es:[bx-2]	;@4814F
	mov	ax, 2Ah	;@48153
	push	ax	;@48156
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@48157
	pop	cx	;@4815C
	pop	cx	;@4815D
@@7:	mov	es, word ptr ds:[8490h]	;@4815E
	mov	ax, word ptr es:[si+14h]	;@48162
	mov	word ptr ds:[8450h], ax	;@48166
	mov	bx, word ptr ds:[8398h]	;@48169
	push	word ptr es:[bx]	;@4816D
	db	9Ah, 6, 0, 0B0h, 0	; lcall 0xb0, 6	;@48170
	mov	bx, word ptr ds:[8398h]	;@48175
	mov	es, word ptr ds:[8490h]	;@48179
	cmp	word ptr es:[bx+0Ah], 0	;@4817D
	jne	@@8	;@48182
	jmp	@@1	;@48184
@@8:	mov	es, word ptr ds:[8490h]	;@48187
	mov	ax, word ptr es:[si+0Eh]	;@4818B
	mov	word ptr ds:[79EFh], ax	;@4818F
	push	word ptr es:[si+10h]	;@48192
	db	9Ah, 2Ah, 0, 0, 5	; lcall 0x500, 0x2a	;@48196
	mov	word ptr ds:[79F1h], ax	;@4819B
	mov	ax, word ptr ds:[79EFh]	;@4819E
	mov	word ptr ds:[68DAh], ax	;@481A1
	mov	es, word ptr ds:[8490h]	;@481A4
	mov	ax, word ptr es:[si+0Ch]	;@481A8
	mov	word ptr ds:[68E0h], ax	;@481AC
	mov	word ptr ds:[8496h], 0	;@481AF
	mov	ax, word ptr ds:[8398h]	;@481B5
	mov	word ptr ds:[8494h], ax	;@481B8
	call	BCC_INPUT_POP	;@481BB
	mov	ax, word ptr ds:[8398h]	;@481BE
	mov	word ptr ds:[84A0h], ax	;@481C1
	mov	word ptr ds:[849Ch], 0	;@481C4
	mov	bx, word ptr ds:[8398h]	;@481CA
	mov	es, word ptr ds:[8490h]	;@481CE
	cmp	word ptr es:[bx+0Ah], 0	;@481D2
	jne	@@9	;@481D7
	or	di, di	;@481D9
	jne	@@9	;@481DB
	db	9Ah, 39h, 0, 28h, 5	; lcall 0x528, 0x39	;@481DD
@@9:	mov	ax, 1	;@481E2
@@10:	pop	di	;@481E5
	pop	si	;@481E6
	pop	bp	;@481E7
	retf	2	;@481E8
	push	bp	;@481EB
	mov	bp, sp	;@481EC
	sub	sp, 6	;@481EE
	push	si	;@481F1
	push	di	;@481F2
	mov	di, word ptr [bp+6]	;@481F3
	cmp	word ptr [bp+0Ah], 0	;@481F6
	je	@@11	;@481FA
	mov	bx, word ptr [bp+0Ah]	;@481FC
	mov	es, word ptr ds:[7A56h]	;@481FF
	mov	word ptr es:[bx+2], 0	;@48203
@@11:	cmp	word ptr ds:[849Ch], 0	;@48209
	je	@@12	;@4820E
	mov	si, word ptr ds:[849Ch]	;@48210
	mov	es, word ptr ds:[8490h]	;@48214
	mov	ax, word ptr es:[si+0Ah]	;@48218
	mov	word ptr ds:[849Ch], ax	;@4821C
	jmp	short @@13	;@4821F
@@12:	push	ds	;@48221
	mov	ax, 8490h	;@48222
	push	ax	;@48225
	mov	ax, 12h	;@48226
	push	ax	;@48229
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4822A
	mov	si, ax	;@4822F
	mov	es, word ptr ds:[8490h]	;@48231
	mov	word ptr es:[si], 0CAh	;@48235
@@13:	mov	es, word ptr ds:[8490h]	;@4823A
	mov	word ptr es:[si+4], 0	;@4823E
	test	di, 1	;@48244
	je	@@14	;@48248
	mov	ax, 88C4h	;@4824A
	jmp	short @@15	;@4824D
@@14:	mov	ax, 88ACh	;@4824F
@@15:	mov	es, word ptr ds:[8490h]	;@48252
	mov	word ptr es:[si+6], ax	;@48256
	test	di, 1	;@4825A
	je	@@16	;@4825E
	mov	ax, word ptr ds:[88C4h]	;@48260
	jmp	short @@17	;@48263
@@16:	mov	ax, word ptr ds:[88ACh]	;@48265
@@17:	mov	word ptr [bp-2], ax	;@48268
	mov	word ptr [bp-4], di	;@4826B
	inc	word ptr [bp-4]	;@4826E
	mov	word ptr [bp-6], 0	;@48271
	jmp	short @@19	;@48276
@@18:	inc	word ptr [bp-4]	;@48278
	inc	word ptr [bp-6]	;@4827B
@@19:	les	bx, dword ptr [bp-4]	;@4827E
	cmp	byte ptr es:[bx], 0	;@48281
	je	@@20	;@48285
	test	byte ptr es:[bx], 80h	;@48287
	je	@@18	;@4828B
@@20:	mov	es, word ptr ds:[8490h]	;@4828D
	mov	ax, word ptr [bp-6]	;@48291
	mov	word ptr es:[si+2], ax	;@48294
	mov	ax, word ptr [bp+0Ah]	;@48298
	mov	word ptr es:[si+0Eh], ax	;@4829B
	mov	word ptr es:[si+10h], di	;@4829F
	mov	ax, word ptr [bp+8]	;@482A3
	mov	word ptr es:[si+0Ch], ax	;@482A6
	mov	ax, di	;@482AA
	inc	ax	;@482AC
	mov	word ptr es:[si+8], ax	;@482AD
	push	si	;@482B1
	call	BCC_INPUT_PUSH	;@482B2
	pop	di	;@482B5
	pop	si	;@482B6
	mov	sp, bp	;@482B7
	pop	bp	;@482B9
	retf	6	;@482BA
	push	bp	;@482BD
	mov	bp, sp	;@482BE
	push	si	;@482C0
	mov	si, word ptr [bp+6]	;@482C1
	test	si, 1	;@482C4
	je	@@21	;@482C8
	mov	ax, word ptr ds:[88C4h]	;@482CA
	jmp	short @@22	;@482CD
@@21:	mov	ax, word ptr ds:[88ACh]	;@482CF
@@22:	mov	es, ax	;@482D2
	mov	al, byte ptr es:[si]	;@482D4
	pop	si	;@482D7
	pop	bp	;@482D8
	retf	2	;@482D9
PUSH_ARGUMENT_TEXT:	inc	bp	;@482DC
	push	bp	;@482DD
	mov	bp, sp	;@482DE
	sub	sp, 4	;@482E0
	push	si	;@482E3
	push	di	;@482E4
	cmp	word ptr ds:[849Ch], 0	;@482E5
	je	@@1	;@482EA
	mov	si, word ptr ds:[849Ch]	;@482EC
	mov	es, word ptr ds:[8490h]	;@482F0
	mov	ax, word ptr es:[si+0Ah]	;@482F4
	mov	word ptr ds:[849Ch], ax	;@482F8
	jmp	short @@2	;@482FB
@@1:	push	ds	;@482FD
	mov	ax, 8490h	;@482FE
	push	ax	;@48301
	mov	ax, 12h	;@48302
	push	ax	;@48305
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@48306
	mov	si, ax	;@4830B
	mov	es, word ptr ds:[8490h]	;@4830D
	mov	word ptr es:[si], 0CAh	;@48311
@@2:	mov	es, word ptr ds:[8490h]	;@48316
	mov	word ptr es:[si+4], 0	;@4831A
	mov	ax, word ptr ds:[845Ah]	;@48320
	mov	dx, word ptr [bp+4]	;@48323
	mov	word ptr [bp-2], ax	;@48326
	mov	word ptr [bp-4], dx	;@48329
	xor	di, di	;@4832C
	jmp	short @@4	;@4832E
@@3:	inc	word ptr [bp-4]	;@48330
	inc	di	;@48333
@@4:	les	bx, dword ptr [bp-4]	;@48334
	cmp	byte ptr es:[bx], 0	;@48337
	je	@@5	;@4833B
	test	byte ptr es:[bx], 80h	;@4833D
	je	@@3	;@48341
@@5:	mov	es, word ptr ds:[8490h]	;@48343
	mov	word ptr es:[si+2], di	;@48347
	mov	word ptr es:[si+0Eh], 0	;@4834B
	mov	word ptr es:[si+10h], 0	;@48351
	mov	word ptr es:[si+0Ch], 0	;@48357
	mov	word ptr es:[si+6], 845Ah	;@4835D
	mov	ax, word ptr [bp+4]	;@48363
	mov	word ptr es:[si+8], ax	;@48366
	inc	word ptr ds:[79F3h]	;@4836A
	push	si	;@4836E
	call	BCC_INPUT_PUSH	;@4836F
	pop	di	;@48372
	pop	si	;@48373
	mov	sp, bp	;@48374
	pop	bp	;@48376
	dec	bp	;@48377
	ret	2	;@48378
PUSH_ARGUMENT_TOKENS:	inc	bp	;@4837B
	push	bp	;@4837C
	mov	bp, sp	;@4837D
	sub	sp, 4	;@4837F
	push	si	;@48382
	push	di	;@48383
	cmp	word ptr ds:[849Ch], 0	;@48384
	je	@@1	;@48389
	mov	si, word ptr ds:[849Ch]	;@4838B
	mov	es, word ptr ds:[8490h]	;@4838F
	mov	ax, word ptr es:[si+0Ah]	;@48393
	mov	word ptr ds:[849Ch], ax	;@48397
	jmp	short @@2	;@4839A
@@1:	push	ds	;@4839C
	mov	ax, 8490h	;@4839D
	push	ax	;@483A0
	mov	ax, 12h	;@483A1
	push	ax	;@483A4
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@483A5
	mov	si, ax	;@483AA
	mov	es, word ptr ds:[8490h]	;@483AC
	mov	word ptr es:[si], 0CAh	;@483B0
@@2:	mov	es, word ptr ds:[8490h]	;@483B5
	mov	word ptr es:[si+4], 0	;@483B9
	mov	ax, word ptr ds:[8462h]	;@483BF
	mov	dx, word ptr [bp+4]	;@483C2
	mov	word ptr [bp-2], ax	;@483C5
	mov	word ptr [bp-4], dx	;@483C8
	xor	di, di	;@483CB
	jmp	short @@4	;@483CD
@@3:	les	bx, dword ptr [bp-4]	;@483CF
	test	byte ptr es:[bx], 80h	;@483D2
	jne	@@5	;@483D6
	les	bx, dword ptr [bp-4]	;@483D8
	cmp	byte ptr es:[bx], 1Ah	;@483DB
	je	@@5	;@483DF
	inc	word ptr [bp-4]	;@483E1
	inc	di	;@483E4
@@4:	les	bx, dword ptr [bp-4]	;@483E5
	cmp	byte ptr es:[bx], 0	;@483E8
	jne	@@3	;@483EC
@@5:	mov	es, word ptr ds:[8490h]	;@483EE
	mov	word ptr es:[si+2], di	;@483F2
	mov	word ptr es:[si+0Eh], 0	;@483F6
	mov	word ptr es:[si+10h], 0	;@483FC
	mov	word ptr es:[si+0Ch], 0	;@48402
	mov	word ptr es:[si+6], 8462h	;@48408
	mov	ax, word ptr [bp+4]	;@4840E
	mov	word ptr es:[si+8], ax	;@48411
	inc	word ptr ds:[79F3h]	;@48415
	push	si	;@48419
	call	BCC_INPUT_PUSH	;@4841A
	pop	di	;@4841D
	pop	si	;@4841E
	mov	sp, bp	;@4841F
	pop	bp	;@48421
	dec	bp	;@48422
	ret	2	;@48423
L48426:	push	bp	;@48426
	mov	bp, sp	;@48427
	push	si	;@48429
	mov	ax, word ptr [bp+8]	;@4842A
	mov	word ptr ds:[84A6h], ax	;@4842D
	push	ds	;@48430
	mov	ax, 8490h	;@48431
	push	ax	;@48434
	mov	ax, 0Ch	;@48435
	push	ax	;@48438
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@48439
	mov	si, ax	;@4843E
	mov	es, word ptr ds:[8490h]	;@48440
	mov	word ptr es:[si], 0C9h	;@48444
	mov	word ptr es:[si+6], 84A6h	;@48449
	mov	ax, word ptr [bp+6]	;@4844F
	mov	word ptr es:[si+8], ax	;@48452
	mov	word ptr es:[si+4], 0	;@48456
	push	word ptr [bp+8]	;@4845C
	push	word ptr [bp+6]	;@4845F
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@48462
	mov	es, word ptr ds:[8490h]	;@48467
	mov	word ptr es:[si+2], ax	;@4846B
	push	si	;@4846F
	call	BCC_INPUT_PUSH	;@48470
	pop	si	;@48473
	pop	bp	;@48474
	retf	4	;@48475
	push	bp	;@48478
	mov	bp, sp	;@48479
	push	si	;@4847B
	push	di	;@4847C
	mov	di, word ptr [bp+8]	;@4847D
	push	ds	;@48480
	mov	ax, 8490h	;@48481
	push	ax	;@48484
	mov	ax, 0Ch	;@48485
	push	ax	;@48488
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@48489
	mov	si, ax	;@4848E
	mov	es, word ptr ds:[8490h]	;@48490
	mov	word ptr es:[si], 0C9h	;@48494
	mov	word ptr es:[si+6], di	;@48499
	mov	ax, word ptr [bp+6]	;@4849D
	mov	word ptr es:[si+8], ax	;@484A0
	mov	word ptr es:[si+4], 0	;@484A4
	push	word ptr [di]	;@484AA
	push	word ptr [bp+6]	;@484AC
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@484AF
	mov	es, word ptr ds:[8490h]	;@484B4
	mov	word ptr es:[si+2], ax	;@484B8
	push	si	;@484BC
	call	BCC_INPUT_PUSH	;@484BD
	pop	di	;@484C0
	pop	si	;@484C1
	pop	bp	;@484C2
	retf	4	;@484C3
@@1:	push	bp	;@484C6
	mov	bp, sp	;@484C7
	sub	sp, 6	;@484C9
	push	si	;@484CC
	push	di	;@484CD
@@2:	mov	es, word ptr ds:[8490h]	;@484CE
	mov	bx, word ptr ds:[8398h]	;@484D2
	mov	ax, word ptr es:[bx]	;@484D6
	cmp	ax, 0C9h	;@484D9
	jne	@@3	;@484DC
	db	0E9h, 42h, 3	; jmp @@24	;@484DE
@@3:	cmp	ax, 0CAh	;@484E1
	jne	@@4	;@484E4
	jmp	@@9	;@484E6
@@4:	jmp	short @@5	;@484E9
@@5:	mov	bx, word ptr ds:[8398h]	;@484EB
	mov	es, word ptr ds:[8490h]	;@484EF
	mov	bx, word ptr es:[bx+6]	;@484F3
	mov	ax, ds	;@484F7
	cmp	word ptr [bx], ax	;@484F9
	jne	@@6	;@484FB
	mov	word ptr [bp-2], 0	;@484FD
	jmp	short @@7	;@48502
@@6:	mov	es, word ptr ds:[8490h]	;@48504
	mov	bx, word ptr ds:[8398h]	;@48508
	push	word ptr es:[bx]	;@4850C
	mov	bx, word ptr es:[bx+6]	;@4850F
	push	word ptr [bx]	;@48513
	mov	bx, word ptr ds:[8398h]	;@48515
	push	word ptr es:[bx+8]	;@48519
	mov	ax, 1000h	;@4851D
	push	ax	;@48520
	db	9Ah, 2, 0, 0, 1	; lcall 0x100, 2	;@48521
	mov	word ptr [bp-2], ax	;@48526
@@7:	cmp	word ptr [bp-2], 0	;@48529
	jle	@@8	;@4852D
	mov	bx, word ptr ds:[8398h]	;@4852F
	mov	es, word ptr ds:[8490h]	;@48533
	mov	ax, word ptr es:[bx+2]	;@48537
	add	word ptr es:[bx+12h], ax	;@4853B
	mov	ax, word ptr [bp-2]	;@4853F
	mov	word ptr es:[bx+2], ax	;@48542
	mov	word ptr es:[bx+4], 1	;@48546
	mov	ax, word ptr es:[bx+8]	;@4854C
	mov	word ptr ds:[84AEh], ax	;@48550
	mov	ax, word ptr es:[bx+8]	;@48553
	add	ax, word ptr [bp-2]	;@48557
	mov	word ptr ds:[84A8h], ax	;@4855A
	db	0E9h, 0DEh, 2	; jmp @@26	;@4855D
@@8:	mov	word ptr ds:[84A6h], ds	;@48560
	mov	bx, word ptr ds:[8398h]	;@48564
	mov	es, word ptr ds:[8490h]	;@48568
	mov	word ptr es:[bx+6], 84A6h	;@4856C
	mov	word ptr es:[bx+4], 1	;@48572
	mov	word ptr es:[bx+2], 2	;@48578
	mov	word ptr es:[bx+8], 2460h	;@4857E
	mov	word ptr ds:[8498h], 84A6h	;@48584
	mov	word ptr ds:[84AEh], 2461h	;@4858A
	mov	word ptr ds:[84A8h], 2462h	;@48590
	mov	al, 0Ah	;@48596
	db	0E9h, 0B4h, 2	; jmp @@27	;@48598
@@9:	mov	si, word ptr ds:[8398h]	;@4859B
	mov	bx, word ptr ds:[8498h]	;@4859F
	mov	es, word ptr [bx]	;@485A3
	mov	bx, word ptr ds:[84A8h]	;@485A5
	mov	al, byte ptr es:[bx]	;@485A9
	mov	ah, 0	;@485AC
	mov	word ptr [bp-2], ax	;@485AE
	or	ax, ax	;@485B1
	jne	@@12	;@485B3
	mov	es, word ptr ds:[8490h]	;@485B5
	cmp	word ptr es:[si+0Eh], 0	;@485B9
	je	@@10	;@485BE
	mov	ax, word ptr es:[si+10h]	;@485C0
	mov	bx, word ptr es:[si+0Eh]	;@485C4
	mov	es, word ptr ds:[7A56h]	;@485C8
	mov	word ptr es:[bx+2], ax	;@485CC
@@10:	dec	word ptr ds:[79F3h]	;@485D0
	cmp	word ptr ds:[79F3h], 0	;@485D4
	jne	@@11	;@485D9
	mov	word ptr ds:[8460h], 0	;@485DB
	mov	word ptr ds:[845Eh], 1	;@485E1
	mov	word ptr ds:[8468h], 0	;@485E7
	mov	word ptr ds:[8466h], 1	;@485ED
	mov	word ptr ds:[849Ch], 0	;@485F3
	db	0E9h, 27h, 2	; jmp @@24	;@485F9
@@11:	call	BCC_INPUT_POP	;@485FC
	mov	es, word ptr ds:[8490h]	;@485FF
	mov	ax, word ptr ds:[849Ch]	;@48603
	mov	word ptr es:[si+0Ah], ax	;@48606
	mov	word ptr ds:[849Ch], si	;@4860A
	db	0E9h, 21h, 2	; jmp @@25	;@4860E
@@12:	mov	ax, word ptr ds:[84A8h]	;@48611
	inc	ax	;@48614
	mov	di, ax	;@48615
	mov	ax, word ptr [bp-2]	;@48617
	mov	word ptr [bp-6], ax	;@4861A
	mov	cx, 6	;@4861D
	mov	bx, 8D5h	;@48620
@@13:	mov	ax, word ptr cs:[bx]	;@48623
	cmp	ax, word ptr [bp-6]	;@48626
	je	@@14	;@48629
	inc	bx	;@4862B
	inc	bx	;@4862C
	loop	@@13	;@4862D
	jmp	@@15	;@4862F
@@14:	jmp	word ptr cs:[bx+0Ch]	;@48632
	db	0C6h, 6, 0F8h, 79h, 1, 8Bh, 1Eh, 98h, 84h, 8Eh, 7, 26h, 8Ah, 5	;@48636
	db	0B4h, 0, 89h, 46h, 0FEh, 0F7h, 46h, 0FEh, 80h, 0, 74h, 4Ch, 81h
	db	7Eh, 0FEh, 0FBh, 0, '}EG', 81h, 66h, 0FEh, 7Fh, 0, 8Eh, 6, 90h
	db	84h, 26h, 8Bh, 44h, 0Ch, 89h, 46h, 0FCh, 81h, 66h, 0FEh, 7Fh, 0
	db	0EBh, 17h, 83h, 46h, 0FCh, 2, 0FFh, 36h, 5Ah, 84h, 0FFh, 76h, 0FCh
	db	9Ah, 4, 0, 20h, 1, 40h, 1, 46h, 0FCh, 0FFh, 4Eh, 0FEh, 83h, 7Eh
	db	0FEh, 1, 7Fh, 0E3h, 8Eh, 6, 5Ah, 84h, 8Bh, 5Eh, 0FCh, 26h, 0FFh
	db	37h, 0E8h, 0E2h, 0FCh, 0E9h, 2, 1, 0E9h, 0FFh, 0, 8Bh, 1Eh, 98h
	db	84h, 8Eh, 7, 26h, 8Ah, 5, 0B4h, 0, 89h, 46h, 0FEh, 47h, 0F7h, 46h
	db	0FEh, 80h, 0, 74h, 7, 81h, 7Eh, 0FEh, 0FBh, 0, 7Ch, 0Eh, 0B8h
	db	55h, 0, 50h, 9Ah, 0Dh, 1, 20h, 0, 59h, 4Fh, 0E9h, 0D4h, 0, 8Eh
	db	6, 90h, 84h, 26h, 8Bh, 44h, 0Ch, 89h, 46h, 0FCh, 81h, 66h, 0FEh
	db	7Fh, 0, 0EBh, 17h, 83h, 46h, 0FCh, 2, 0FFh, 36h, 5Ah, 84h, 0FFh
	db	76h, 0FCh, 9Ah, 4, 0, 20h, 1, 40h, 1, 46h, 0FCh, 0FFh, 4Eh, 0FEh
	db	83h, 7Eh, 0FEh, 1, 7Fh, 0E3h, 8Eh, 6, 5Ah, 84h, 8Bh, 5Eh, 0FCh
	db	26h, 8Bh, 7, 0A3h, 72h, 84h, 1Eh, 0B8h, 'd$P', 0Eh, 0E8h, 17h
	db	0FDh, 0E9h, 8Ch, 0, 0C7h, 46h, 0FEh, 0, 0, 0C6h, 6, 0F6h, 79h
	db	1, 0E9h, 84h, 0, 8Bh, 1Eh, 98h, 84h, 8Eh, 7, 26h, 8Ah, 5, 0B4h
	db	0, 89h, 46h, 0FEh, 47h, 0EBh, 73h, 8Eh, 6, 90h, 84h, 26h, 83h
	db	7Ch, 10h, 0, 75h, 68h, 0C7h, 46h, 0FEh, 0, 0, 0EBh, 61h
@@15:	db	81h, 66h, 0FEh, 7Fh, 0	; and word ptr [bp-2], 7Fh	;@48742
	db	8Eh, 6, 90h, 84h	; mov es, word ptr ds:[8490h]	;@48747
	mov	ax, word ptr es:[si+0Ch]	;@4874B
	mov	word ptr [bp-4], ax	;@4874F
	db	81h, 66h, 0FEh, 7Fh, 0	; and word ptr [bp-2], 7Fh	;@48752
	db	0EBh, 17h	; jmp short @@17	;@48757
@@16:	add	word ptr [bp-4], 2	;@48759
	push	word ptr ds:[845Ah]	;@4875D
	push	word ptr [bp-4]	;@48761
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@48764
	inc	ax	;@48769
	add	word ptr [bp-4], ax	;@4876A
	dec	word ptr [bp-2]	;@4876D
@@17:	cmp	word ptr [bp-2], 1	;@48770
	jg	@@16	;@48774
	mov	es, word ptr ds:[8490h]	;@48776
	mov	bx, word ptr es:[si+6]	;@4877A
	mov	es, word ptr [bx]	;@4877E
	cmp	byte ptr es:[di], 0FEh	;@48780
	jne	@@18	;@48784
	mov	es, word ptr ds:[845Ah]	;@48786
	mov	bx, word ptr [bp-4]	;@4878A
	push	word ptr es:[bx]	;@4878D
	call	PUSH_ARGUMENT_TOKENS	;@48790
	jmp	short @@19	;@48793
@@18:	mov	ax, word ptr [bp-4]	;@48795
	inc	ax	;@48798
	inc	ax	;@48799
	push	ax	;@4879A
	call	PUSH_ARGUMENT_TEXT	;@4879B
@@19:	mov	word ptr [bp-2], 0	;@4879E
	mov	es, word ptr ds:[8490h]	;@487A3
	mov	word ptr es:[si+8], di	;@487A7
	mov	ax, word ptr ds:[8490h]	;@487AB
	cmp	ax, word ptr ds:[8490h]	;@487AE
	jne	@@21	;@487B2
	cmp	si, word ptr ds:[8398h]	;@487B4
	jne	@@21	;@487B8
	mov	word ptr ds:[84AEh], di	;@487BA
	jmp	short @@21	;@487BE
@@20:	inc	di	;@487C0
@@21:	mov	es, word ptr ds:[8490h]	;@487C1
	mov	bx, word ptr es:[si+6]	;@487C5
	mov	es, word ptr [bx]	;@487C9
	cmp	byte ptr es:[di], 0	;@487CB
	je	@@22	;@487CF
	mov	es, word ptr ds:[8490h]	;@487D1
	mov	bx, word ptr es:[si+6]	;@487D5
	mov	es, word ptr [bx]	;@487D9
	test	byte ptr es:[di], 80h	;@487DB
	jne	@@22	;@487DF
	mov	es, word ptr ds:[8490h]	;@487E1
	mov	bx, word ptr es:[si+6]	;@487E5
	mov	es, word ptr [bx]	;@487E9
	cmp	byte ptr es:[di], 1Ah	;@487EB
	jne	@@20	;@487EF
@@22:	mov	es, word ptr ds:[8490h]	;@487F1
	mov	word ptr es:[si+4], 0	;@487F5
	mov	ax, di	;@487FB
	sub	ax, word ptr es:[si+8]	;@487FD
	mov	word ptr es:[si+2], ax	;@48801
	mov	ax, word ptr ds:[8490h]	;@48805
	cmp	ax, word ptr ds:[8490h]	;@48808
	jne	@@23	;@4880C
	cmp	si, word ptr ds:[8398h]	;@4880E
	jne	@@23	;@48812
	mov	word ptr ds:[84A8h], di	;@48814
@@23:	cmp	word ptr [bp-2], 0	;@48818
	je	@@25	;@4881C
	mov	al, byte ptr [bp-2]	;@4881E
	jmp	short @@27	;@48821
@@24:	mov	word ptr ds:[8496h], 0	;@48823
	mov	ax, word ptr ds:[8398h]	;@48829
	mov	word ptr ds:[8494h], ax	;@4882C
	call	BCC_INPUT_POP	;@4882F
@@25:	mov	ax, word ptr ds:[84AEh]	;@48832
	cmp	ax, word ptr ds:[84A8h]	;@48835
	jb	@@26	;@48839
	jmp	@@2	;@4883B
@@26:	mov	bx, word ptr ds:[8498h]	;@4883E
	mov	es, word ptr [bx]	;@48842
	mov	bx, word ptr ds:[84AEh]	;@48844
	inc	word ptr ds:[84AEh]	;@48848
	mov	al, byte ptr es:[bx]	;@4884C
@@27:	pop	di	;@4884F
	pop	si	;@48850
	mov	sp, bp	;@48851
	pop	bp	;@48853
	retf	;@48854
	db	1Ah, 0, 0FBh, 0, 0FCh, 0, 0FDh, 0, 0FEh, 0, 0FFh, 0, 0B0h, 7, 23h	;@48855
	db	8, 92h, 7, 1Fh, 7, 0B6h, 6, 9Fh, 7
	push	bp	;@4886D
	mov	bp, sp	;@4886E
	dec	sp	;@48870
	dec	sp	;@48871
	push	si	;@48872
	mov	al, byte ptr [bp+0Ch]	;@48873
	push	ax	;@48876
	call	dword ptr [bp+8]	;@48877
	cmp	word ptr ds:[8472h], 0	;@4887A
	jne	@@28	;@4887F
	jmp	@@43	;@48881
@@28:	mov	si, word ptr ds:[8472h]	;@48884
	jmp	short @@34	;@48888
@@29:	mov	es, word ptr ds:[8462h]	;@4888A
	cmp	byte ptr es:[si], 1Ah	;@4888E
	je	@@35	;@48892
	mov	es, word ptr ds:[8462h]	;@48894
	cmp	byte ptr es:[si], 22h	;@48898
	je	@@30	;@4889C
	cmp	byte ptr es:[si], 5Ch	;@4889E
	jne	@@31	;@488A2
@@30:	mov	al, 5Ch	;@488A4
	push	ax	;@488A6
	call	dword ptr [bp+8]	;@488A7
	jmp	short @@32	;@488AA
@@31:	mov	es, word ptr ds:[8462h]	;@488AC
	cmp	byte ptr es:[si], 0FCh	;@488B0
	je	@@33	;@488B4
	cmp	byte ptr es:[si], 0FBh	;@488B6
	je	@@33	;@488BA
	mov	es, word ptr ds:[8462h]	;@488BC
	cmp	byte ptr es:[si], 0FFh	;@488C0
	jne	@@32	;@488C4
	inc	si	;@488C6
@@32:	mov	es, word ptr ds:[8462h]	;@488C7
	mov	al, byte ptr es:[si]	;@488CB
	push	ax	;@488CE
	call	dword ptr [bp+8]	;@488CF
@@33:	inc	si	;@488D2
@@34:	mov	es, word ptr ds:[8462h]	;@488D3
	cmp	byte ptr es:[si], 0	;@488D7
	jne	@@29	;@488DB
@@35:	mov	al, byte ptr [bp+0Ch]	;@488DD
	push	ax	;@488E0
	call	dword ptr [bp+8]	;@488E1
	mov	word ptr ds:[8472h], 0	;@488E4
@@36:	mov	ax, 1	;@488EA
	jmp	@@48	;@488ED
@@37:	cmp	word ptr [bp-2], 5Ch	;@488F0
	jne	@@41	;@488F4
	mov	ax, word ptr ds:[84AEh]	;@488F6
	cmp	ax, word ptr ds:[84A8h]	;@488F9
	jb	@@38	;@488FD
	push	cs	;@488FF
	call	@@1	;@48900
	jmp	short @@39	;@48903
@@38:	mov	bx, word ptr ds:[8498h]	;@48905
	mov	es, word ptr [bx]	;@48909
	mov	bx, word ptr ds:[84AEh]	;@4890B
	inc	word ptr ds:[84AEh]	;@4890F
	mov	al, byte ptr es:[bx]	;@48913
@@39:	mov	ah, 0	;@48916
	mov	word ptr [bp-2], ax	;@48918
	cmp	word ptr [bp-2], 0Dh	;@4891B
	je	@@40	;@4891F
	cmp	word ptr [bp-2], 0Ah	;@48921
	je	@@40	;@48925
	mov	al, 5Ch	;@48927
	push	ax	;@48929
	call	dword ptr [bp+8]	;@4892A
	jmp	short @@42	;@4892D
@@40:	mov	al, byte ptr [bp-2]	;@4892F
	push	ax	;@48932
	db	9Ah, 4Dh, 0, 50h, 3	; lcall 0x350, 0x4d	;@48933
	jmp	short @@43	;@48938
@@41:	mov	al, byte ptr [bp+0Ch]	;@4893A
	cbw	;@4893D
	cmp	ax, word ptr [bp-2]	;@4893E
	jne	@@42	;@48941
	mov	al, byte ptr [bp-2]	;@48943
	push	ax	;@48946
	call	dword ptr [bp+8]	;@48947
	jmp	@@36	;@4894A
@@42:	mov	al, byte ptr [bp-2]	;@4894C
	push	ax	;@4894F
	call	dword ptr [bp+8]	;@48950
@@43:	mov	ax, word ptr ds:[84AEh]	;@48953
	cmp	ax, word ptr ds:[84A8h]	;@48956
	jb	@@44	;@4895A
	push	cs	;@4895C
	call	@@1	;@4895D
	jmp	short @@45	;@48960
@@44:	mov	bx, word ptr ds:[8498h]	;@48962
	mov	es, word ptr [bx]	;@48966
	mov	bx, word ptr ds:[84AEh]	;@48968
	inc	word ptr ds:[84AEh]	;@4896C
	mov	al, byte ptr es:[bx]	;@48970
@@45:	mov	ah, 0	;@48973
	mov	word ptr [bp-2], ax	;@48975
	cmp	ax, 1Ah	;@48978
	je	@@46	;@4897B
	cmp	word ptr [bp-2], 0Ah	;@4897D
	je	@@46	;@48981
	cmp	word ptr [bp-2], 0Dh	;@48983
	je	@@46	;@48987
	jmp	@@37	;@48989
@@46:	cmp	word ptr [bp+6], 0	;@4898C
	je	@@47	;@48990
	mov	ax, 56h	;@48992
	push	ax	;@48995
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@48996
	pop	cx	;@4899B
	mov	al, byte ptr [bp+0Ch]	;@4899C
	push	ax	;@4899F
	call	dword ptr [bp+8]	;@489A0
	jmp	short @@47	;@489A3
@@47:	dec	word ptr ds:[84AEh]	;@489A5
	xor	ax, ax	;@489A9
@@48:	pop	si	;@489AB
	mov	sp, bp	;@489AC
	pop	bp	;@489AE
	retf	8	;@489AF
	push	bp	;@489B2
	mov	bp, sp	;@489B3
	mov	ax, word ptr ds:[8398h]	;@489B5
	cmp	ax, word ptr ds:[84A0h]	;@489B8
	jne	@@49	;@489BC
	mov	es, word ptr ds:[8490h]	;@489BE
	mov	bx, word ptr ds:[84A0h]	;@489C2
	mov	ax, word ptr ds:[84AEh]	;@489C6
	sub	ax, word ptr es:[bx+8]	;@489C9
	jmp	short @@50	;@489CD
@@49:	mov	es, word ptr ds:[8490h]	;@489CF
	mov	bx, word ptr ds:[84A0h]	;@489D3
	mov	ax, word ptr es:[bx+4]	;@489D7
@@50:	mov	bx, word ptr ds:[84A0h]	;@489DB
	mov	es, word ptr ds:[8490h]	;@489DF
	push	ax	;@489E3
	mov	ax, word ptr es:[bx+12h]	;@489E4
	pop	dx	;@489E8
	add	ax, dx	;@489E9
	xor	dx, dx	;@489EB
	pop	bp	;@489ED
	retf	;@489EE
	push	bp	;@489EF
	mov	bp, sp	;@489F0
	mov	ax, word ptr [bp+0Ch]	;@489F2
	dec	ax	;@489F5
	mov	word ptr ds:[84B0h], ax	;@489F6
	mov	ax, word ptr ds:[79F1h]	;@489F9
	cmp	ax, word ptr [bp+0Ah]	;@489FC
	jne	@@52	;@489FF
	mov	es, word ptr ds:[8490h]	;@48A01
	mov	bx, word ptr ds:[84A0h]	;@48A05
	mov	ax, word ptr es:[bx]	;@48A09
	mov	word ptr ds:[849Ah], ax	;@48A0C
	cmp	word ptr ds:[849Ah], 0C8h	;@48A0F
	jb	@@53	;@48A15
	cmp	word ptr ds:[849Ah], 0CBh	;@48A17
	ja	@@53	;@48A1D
@@51:	mov	word ptr ds:[849Ah], 0	;@48A1F
	jmp	short @@54	;@48A25
@@52:	jmp	@@51	;@48A27
@@53:	push	word ptr ds:[849Ah]	;@48A29
	xor	ax, ax	;@48A2D
	xor	dx, dx	;@48A2F
	push	ax	;@48A31
	push	dx	;@48A32
	mov	ax, 1	;@48A33
	push	ax	;@48A36
	db	9Ah, 0, 0, 0F0h, 0	; lcall 0xf0, 0	;@48A37
	mov	word ptr ds:[84ACh], dx	;@48A3C
	mov	word ptr ds:[84AAh], ax	;@48A40
	push	word ptr ds:[849Ah]	;@48A43
	push	word ptr [bp+8]	;@48A47
	push	word ptr [bp+6]	;@48A4A
	xor	ax, ax	;@48A4D
	push	ax	;@48A4F
	db	9Ah, 0, 0, 0F0h, 0	; lcall 0xf0, 0	;@48A50
	mov	word ptr ds:[849Eh], 0	;@48A55
@@54:	pop	bp	;@48A5B
	retf	8	;@48A5C
BCC_INPUT_GET:	inc	bp	;@48A5F
	push	bp	;@48A60
	mov	bp, sp	;@48A61
	dec	sp	;@48A63
	dec	sp	;@48A64
	cmp	word ptr ds:[849Eh], 0	;@48A65
	je	@@1	;@48A6A
	mov	word ptr ds:[849Eh], 0	;@48A6C
	mov	ax, word ptr ds:[84A4h]	;@48A72
	jmp	short @@3	;@48A75
@@1:	push	word ptr ds:[849Ah]	;@48A77
	push	ss	;@48A7B
	lea	ax, [bp-2]	;@48A7C
	push	ax	;@48A7F
	mov	ax, 1	;@48A80
	push	ax	;@48A83
	db	9Ah, 2, 0, 0, 1	; lcall 0x100, 2	;@48A84
	cmp	ax, 1	;@48A89
	jne	@@2	;@48A8C
	mov	ax, word ptr [bp-2]	;@48A8E
	and	ax, 0FFh	;@48A91
	jmp	short @@3	;@48A94
@@2:	mov	ax, 1Ah	;@48A96
@@3:	mov	sp, bp	;@48A99
	pop	bp	;@48A9B
	dec	bp	;@48A9C
	ret	;@48A9D
INPUT_UNGET:	inc	bp	;@48A9E
	push	bp	;@48A9F
	mov	bp, sp	;@48AA0
	mov	word ptr ds:[849Eh], 1	;@48AA2
	mov	ax, word ptr [bp+4]	;@48AA8
	mov	word ptr ds:[84A4h], ax	;@48AAB
	pop	bp	;@48AAE
	dec	bp	;@48AAF
	ret	2	;@48AB0
	push	bp	;@48AB3
	mov	bp, sp	;@48AB4
	dec	sp	;@48AB6
	dec	sp	;@48AB7
	push	si	;@48AB8
	push	di	;@48AB9
	mov	si, word ptr [bp+6]	;@48ABA
	cmp	word ptr ds:[849Ah], 0	;@48ABD
	jne	@@1	;@48AC2
	jmp	@@10	;@48AC4
@@1:	cmp	word ptr ds:[84B0h], si	;@48AC7
	jb	@@2	;@48ACB
	jmp	@@10	;@48ACD
@@2:	push	ds	;@48AD0
	mov	ax, 2466h	;@48AD1
	push	ax	;@48AD4
	db	9Ah, 53h, 0, 30h, 0	; lcall 0x30, 0x53	;@48AD5
	jmp	short @@9	;@48ADA
@@3:	xor	di, di	;@48ADC
	push	ds	;@48ADE
	mov	ax, 246Eh	;@48ADF
	push	ax	;@48AE2
	db	9Ah, 53h, 0, 30h, 0	; lcall 0x30, 0x53	;@48AE3
@@4:	call	BCC_INPUT_GET	;@48AE8
	mov	word ptr [bp-2], ax	;@48AEB
	cmp	word ptr [bp-2], 0Dh	;@48AEE
	jne	@@5	;@48AF2
	call	BCC_INPUT_GET	;@48AF4
	mov	word ptr [bp-2], ax	;@48AF7
	cmp	word ptr [bp-2], 0Ah	;@48AFA
	je	@@8	;@48AFE
	push	word ptr [bp-2]	;@48B00
	call	INPUT_UNGET	;@48B03
	jmp	short @@8	;@48B06
@@5:	cmp	word ptr [bp-2], 0Ah	;@48B08
	jne	@@6	;@48B0C
	call	BCC_INPUT_GET	;@48B0E
	mov	word ptr [bp-2], ax	;@48B11
	cmp	word ptr [bp-2], 0Dh	;@48B14
	je	@@8	;@48B18
	push	word ptr [bp-2]	;@48B1A
	call	INPUT_UNGET	;@48B1D
	jmp	short @@8	;@48B20
@@6:	cmp	word ptr [bp-2], 1Ah	;@48B22
	jne	@@7	;@48B26
	mov	ax, si	;@48B28
	dec	ax	;@48B2A
	mov	word ptr ds:[84B0h], ax	;@48B2B
	jmp	short @@8	;@48B2E
@@7:	cmp	di, 80h	;@48B30
	jge	@@4	;@48B34
	mov	al, byte ptr [bp-2]	;@48B36
	push	ax	;@48B39
	db	9Ah, 74h, 0, 30h, 0	; lcall 0x30, 0x74	;@48B3A
	inc	di	;@48B3F
	jmp	@@4	;@48B40
@@8:	push	ds	;@48B42
	mov	ax, 246Bh	;@48B43
	push	ax	;@48B46
	db	9Ah, 53h, 0, 30h, 0	; lcall 0x30, 0x53	;@48B47
	inc	word ptr ds:[84B0h]	;@48B4C
@@9:	cmp	word ptr ds:[84B0h], si	;@48B50
	jb	@@3	;@48B54
	push	ds	;@48B56
	mov	ax, 2466h	;@48B57
	push	ax	;@48B5A
	db	9Ah, 53h, 0, 30h, 0	; lcall 0x30, 0x53	;@48B5B
@@10:	pop	di	;@48B60
	pop	si	;@48B61
	mov	sp, bp	;@48B62
	pop	bp	;@48B64
	retf	2	;@48B65
	push	bp	;@48B68
	mov	bp, sp	;@48B69
	cmp	word ptr ds:[849Ah], 0	;@48B6B
	je	@@11	;@48B70
	push	word ptr ds:[849Ah]	;@48B72
	push	word ptr ds:[84ACh]	;@48B76
	push	word ptr ds:[84AAh]	;@48B7A
	xor	ax, ax	;@48B7E
	push	ax	;@48B80
	db	9Ah, 0, 0, 0F0h, 0	; lcall 0xf0, 0	;@48B81
@@11:	pop	bp	;@48B86
	retf	;@48B87
O107	ends

G48B88	segment byte public 'CODE'
	db	89h, 3, 0ADh, 2, 60h, 2, 19h, 2, 0F3h, 1, 0DAh, 1, 4Bh, 1, 21h	;@48B88
	db	1, 0Bh, 1, 4, 1, 0B5h, 0, 9Bh, 0, 0E7h, 7, 6Ah, 7, 43h, 7, 0FDh
	db	6, 0A4h, 5, 32h, 5, 0Ch, 5, 0E5h, 4, 0BCh, 4, 28h, 4, 0DEh, 0Bh
	db	0CAh, 0Bh, 0BDh, 0Bh, 66h, 0Bh, 58h, 0Bh, 7, 0Bh, 0D3h, 0Ah, 0BAh
	db	0Ah, 19h, 0Ah, 0B6h, 9, 4, 0Ch, 0, 0, 0, 0, 0, 0
G48B88	ends

O108	segment para public 'CODE'
	assume	cs:O108
BCC_PACKED_LIST_LENGTH:	inc	bp	;@48BD0
	push	bp	;@48BD1
	mov	bp, sp	;@48BD2
	dec	sp	;@48BD4
	dec	sp	;@48BD5
	push	si	;@48BD6
	push	di	;@48BD7
	mov	si, word ptr [bp+4]	;@48BD8
	cmp	byte ptr ds:[1715h], 1	;@48BDB
	je	@@1	;@48BE0
	xor	ax, ax	;@48BE2
	jmp	short @@4	;@48BE4
@@1:	mov	di, 1	;@48BE6
	jmp	short @@3	;@48BE9
@@2:	push	word ptr ds:[845Ah]	;@48BEB
	push	si	;@48BEF
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@48BF0
	inc	ax	;@48BF5
	mov	word ptr [bp-2], ax	;@48BF6
	add	di, word ptr [bp-2]	;@48BF9
	add	si, word ptr [bp-2]	;@48BFC
@@3:	mov	es, word ptr ds:[845Ah]	;@48BFF
	cmp	byte ptr es:[si], 0	;@48C03
	jne	@@2	;@48C07
	mov	ax, di	;@48C09
@@4:	pop	di	;@48C0B
	pop	si	;@48C0C
	mov	sp, bp	;@48C0D
	pop	bp	;@48C0F
	dec	bp	;@48C10
	ret	2	;@48C11
BCC_COUNTED_COMPARE:	inc	bp	;@48C14
	push	bp	;@48C15
	mov	bp, sp	;@48C16
	push	si	;@48C18
	push	di	;@48C19
	mov	si, word ptr [bp+0Ah]	;@48C1A
	mov	di, word ptr [bp+4]	;@48C1D
	or	di, di	;@48C20
	jne	@@3	;@48C22
	jmp	short @@4	;@48C24
@@1:	mov	es, word ptr ds:[845Ah]	;@48C26
	mov	al, byte ptr es:[si]	;@48C2A
	les	bx, dword ptr [bp+6]	;@48C2D
	cmp	al, byte ptr es:[bx]	;@48C30
	je	@@2	;@48C33
	xor	ax, ax	;@48C35
	jmp	short @@5	;@48C37
@@2:	dec	di	;@48C39
	inc	si	;@48C3A
	inc	word ptr [bp+6]	;@48C3B
@@3:	or	di, di	;@48C3E
	jne	@@1	;@48C40
@@4:	mov	ax, 1	;@48C42
@@5:	pop	di	;@48C45
	pop	si	;@48C46
	pop	bp	;@48C47
	dec	bp	;@48C48
	ret	8	;@48C49
	push	bp	;@48C4C
	mov	bp, sp	;@48C4D
	sub	sp, 0Ch	;@48C4F
	push	si	;@48C52
	push	di	;@48C53
	push	word ptr [bp+10h]	;@48C54
	push	word ptr [bp+0Eh]	;@48C57
	xor	ax, ax	;@48C5A
	push	ax	;@48C5C
	db	9Ah, 20h, 0, 40h, 3	; lcall 0x340, 0x20	;@48C5D
	mov	word ptr [bp-2], ax	;@48C62
	mov	bx, word ptr [bp-2]	;@48C65
	mov	es, word ptr ds:[7A56h]	;@48C68
	mov	si, word ptr es:[bx+2]	;@48C6C
	cmp	byte ptr [bp+8], 0	;@48C70
	je	@@6	;@48C74
	cmp	byte ptr [bp+8], 0FFh	;@48C76
	je	@@6	;@48C7A
	push	word ptr [bp+6]	;@48C7C
	call	BCC_PACKED_LIST_LENGTH	;@48C7F
	mov	word ptr [bp-0Ch], ax	;@48C82
	jmp	short @@7	;@48C85
@@6:	mov	word ptr [bp-0Ch], 0	;@48C87
@@7:	or	si, si	;@48C8C
	jne	@@8	;@48C8E
	jmp	@@13	;@48C90
@@8:	test	si, 1	;@48C93
	je	@@9	;@48C97
	mov	ax, word ptr ds:[88C4h]	;@48C99
	jmp	short @@10	;@48C9C
@@9:	mov	ax, word ptr ds:[88ACh]	;@48C9E
@@10:	mov	word ptr [bp-4], ax	;@48CA1
	mov	word ptr [bp-6], si	;@48CA4
	mov	ax, word ptr [bp-6]	;@48CA7
	inc	ax	;@48CAA
	push	word ptr [bp-4]	;@48CAB
	push	ax	;@48CAE
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@48CAF
	mov	dx, word ptr [bp-4]	;@48CB4
	mov	bx, word ptr [bp-6]	;@48CB7
	add	bx, ax	;@48CBA
	inc	bx	;@48CBC
	inc	bx	;@48CBD
	mov	word ptr [bp-8], dx	;@48CBE
	mov	word ptr [bp-0Ah], bx	;@48CC1
	les	bx, dword ptr [bp-6]	;@48CC4
	mov	al, byte ptr es:[bx]	;@48CC7
	cmp	al, byte ptr [bp+8]	;@48CCA
	jne	@@11	;@48CCD
	push	word ptr [bp+0Ch]	;@48CCF
	push	word ptr [bp+0Ah]	;@48CD2
	mov	ax, word ptr [bp-6]	;@48CD5
	inc	ax	;@48CD8
	push	word ptr [bp-4]	;@48CD9
	push	ax	;@48CDC
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@48CDD
	or	ax, ax	;@48CE2
	jne	@@11	;@48CE4
	push	word ptr [bp+6]	;@48CE6
	push	word ptr [bp-8]	;@48CE9
	push	word ptr [bp-0Ah]	;@48CEC
	push	word ptr [bp-0Ch]	;@48CEF
	call	BCC_COUNTED_COMPARE	;@48CF2
	or	ax, ax	;@48CF5
	jne	@@12	;@48CF7
@@11:	push	word ptr [bp+10h]	;@48CF9
	push	word ptr [bp+0Eh]	;@48CFC
	mov	ax, 16Dh	;@48CFF
	push	ax	;@48D02
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@48D03
	add	sp, 6	;@48D08
	mov	bx, word ptr [bp-2]	;@48D0B
	mov	es, word ptr ds:[7A56h]	;@48D0E
	mov	word ptr es:[bx+2], 0	;@48D12
	jmp	short @@13	;@48D18
@@12:	jmp	@@17	;@48D1A
@@13:	push	word ptr [bp+0Ch]	;@48D1D
	push	word ptr [bp+0Ah]	;@48D20
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@48D23
	add	ax, word ptr [bp-0Ch]	;@48D28
	inc	ax	;@48D2B
	inc	ax	;@48D2C
	mov	di, ax	;@48D2D
	and	ax, 1	;@48D2F
	add	di, ax	;@48D32
	mov	ax, word ptr ds:[88B0h]	;@48D34
	xor	dx, dx	;@48D37
	push	ax	;@48D39
	mov	ax, di	;@48D3A
	push	dx	;@48D3C
	cwd	;@48D3D
	pop	bx	;@48D3E
	pop	cx	;@48D3F
	add	cx, ax	;@48D40
	adc	bx, dx	;@48D42
	or	bx, bx	;@48D44
	jl	@@15	;@48D46
	jg	@@14	;@48D48
	cmp	cx, -1	;@48D4A
	jbe	@@15	;@48D4D
@@14:	push	ds	;@48D4F
	mov	ax, 88C4h	;@48D50
	push	ax	;@48D53
	push	di	;@48D54
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@48D55
	mov	si, ax	;@48D5A
	mov	ax, word ptr ds:[88C4h]	;@48D5C
	jmp	short @@16	;@48D5F
@@15:	push	ds	;@48D61
	mov	ax, 88ACh	;@48D62
	push	ax	;@48D65
	push	di	;@48D66
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@48D67
	mov	si, ax	;@48D6C
	mov	ax, word ptr ds:[88ACh]	;@48D6E
@@16:	mov	word ptr [bp-4], ax	;@48D71
	mov	word ptr [bp-6], si	;@48D74
	les	bx, dword ptr [bp-6]	;@48D77
	mov	al, byte ptr [bp+8]	;@48D7A
	mov	byte ptr es:[bx], al	;@48D7D
	mov	ax, word ptr [bp-6]	;@48D80
	inc	ax	;@48D83
	push	word ptr [bp-4]	;@48D84
	push	ax	;@48D87
	push	word ptr [bp+0Ch]	;@48D88
	push	word ptr [bp+0Ah]	;@48D8B
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@48D8E
	push	word ptr [bp+0Ch]	;@48D93
	push	word ptr [bp+0Ah]	;@48D96
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@48D99
	inc	ax	;@48D9E
	inc	ax	;@48D9F
	add	word ptr [bp-6], ax	;@48DA0
	push	word ptr [bp-4]	;@48DA3
	push	word ptr [bp-6]	;@48DA6
	push	word ptr ds:[845Ah]	;@48DA9
	push	word ptr [bp+6]	;@48DAD
	push	word ptr [bp-0Ch]	;@48DB0
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@48DB3
	mov	bx, word ptr [bp-2]	;@48DB8
	mov	es, word ptr ds:[7A56h]	;@48DBB
	mov	word ptr es:[bx+2], si	;@48DBF
@@17:	mov	ax, si	;@48DC3
	pop	di	;@48DC5
	pop	si	;@48DC6
	mov	sp, bp	;@48DC7
	pop	bp	;@48DC9
	retf	0Ch	;@48DCA
	push	bp	;@48DCD
	mov	bp, sp	;@48DCE
	push	word ptr [bp+8]	;@48DD0
	push	word ptr [bp+6]	;@48DD3
	xor	ax, ax	;@48DD6
	push	ax	;@48DD8
	db	9Ah, 20h, 0, 40h, 3	; lcall 0x340, 0x20	;@48DD9
	mov	es, word ptr ds:[7A56h]	;@48DDE
	mov	bx, ax	;@48DE2
	mov	word ptr es:[bx+2], 0	;@48DE4
	pop	bp	;@48DEA
	retf	4	;@48DEB
	push	bp	;@48DEE
	mov	bp, sp	;@48DEF
	push	word ptr [bp+8]	;@48DF1
	push	word ptr [bp+6]	;@48DF4
	db	9Ah, 2Ah, 0, 50h, 3	; lcall 0x350, 0x2a	;@48DF7
	or	ax, ax	;@48DFC
	je	@@19	;@48DFE
@@18:	mov	ax, 1	;@48E00
	jmp	short @@23	;@48E03
@@19:	les	bx, dword ptr [bp+6]	;@48E05
	cmp	byte ptr es:[bx], 5Fh	;@48E08
	jne	@@21	;@48E0C
	cmp	byte ptr es:[bx+1], 5Fh	;@48E0E
	je	@@20	;@48E13
	cmp	byte ptr es:[bx+1], 57h	;@48E15
	jne	@@21	;@48E1A
@@20:	call	dword ptr ds:[831Ch]	;@48E1C
@@21:	push	word ptr [bp+8]	;@48E20
	push	word ptr [bp+6]	;@48E23
	xor	ax, ax	;@48E26
	push	ax	;@48E28
	db	9Ah, 20h, 0, 40h, 3	; lcall 0x340, 0x20	;@48E29
	mov	es, word ptr ds:[7A56h]	;@48E2E
	mov	bx, ax	;@48E32
	cmp	word ptr es:[bx+2], 0	;@48E34
	je	@@22	;@48E39
	jmp	@@18	;@48E3B
@@22:	xor	ax, ax	;@48E3D
@@23:	pop	bp	;@48E3F
	retf	4	;@48E40
	push	bp	;@48E43
	mov	bp, sp	;@48E44
	push	ds	;@48E46
	push	word ptr ds:[8470h]	;@48E47
	xor	ax, ax	;@48E4B
	push	ax	;@48E4D
	db	9Ah, 20h, 0, 40h, 3	; lcall 0x340, 0x20	;@48E4E
	mov	word ptr ds:[84B2h], ax	;@48E53
	mov	bx, word ptr ds:[84B2h]	;@48E56
	mov	es, word ptr ds:[7A56h]	;@48E5A
	cmp	word ptr es:[bx+2], 0	;@48E5E
	je	@@24	;@48E63
	mov	ax, 1	;@48E65
	jmp	short @@25	;@48E68
@@24:	xor	ax, ax	;@48E6A
@@25:	pop	bp	;@48E6C
	retf	;@48E6D
	push	bp	;@48E6E
	mov	bp, sp	;@48E6F
	push	si	;@48E71
	push	di	;@48E72
	mov	si, word ptr [bp+6]	;@48E73
	or	si, si	;@48E76
	jne	@@26	;@48E78
	jmp	short @@30	;@48E7A
@@26:	mov	di, 1	;@48E7C
	jmp	short @@29	;@48E7F
@@27:	push	word ptr ds:[845Ah]	;@48E81
	push	si	;@48E85
	push	ds	;@48E86
	push	word ptr ds:[8470h]	;@48E87
	call	BCC_SYMBOL_MATCH	;@48E8B
	or	ax, ax	;@48E8E
	je	@@28	;@48E90
	mov	ax, di	;@48E92
	jmp	short @@31	;@48E94
@@28:	inc	di	;@48E96
	push	word ptr ds:[845Ah]	;@48E97
	push	si	;@48E9B
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@48E9C
	inc	ax	;@48EA1
	add	si, ax	;@48EA2
@@29:	mov	es, word ptr ds:[845Ah]	;@48EA4
	cmp	byte ptr es:[si], 0	;@48EA8
	jne	@@27	;@48EAC
@@30:	xor	ax, ax	;@48EAE
@@31:	pop	di	;@48EB0
	pop	si	;@48EB1
	pop	bp	;@48EB2
	retf	2	;@48EB3
BCC_SYMBOL_MATCH:	inc	bp	;@48EB6
	push	bp	;@48EB7
	mov	bp, sp	;@48EB8
	push	si	;@48EBA
	xor	si, si	;@48EBB
	jmp	short @@3	;@48EBD
@@1:	les	bx, dword ptr [bp+8]	;@48EBF
	mov	al, byte ptr es:[bx]	;@48EC2
	les	bx, dword ptr [bp+4]	;@48EC5
	cmp	al, byte ptr es:[bx]	;@48EC8
	je	@@2	;@48ECB
	xor	ax, ax	;@48ECD
	jmp	short @@5	;@48ECF
@@2:	les	bx, dword ptr [bp+8]	;@48ED1
	cmp	byte ptr es:[bx], 0	;@48ED4
	je	@@4	;@48ED8
	inc	si	;@48EDA
	inc	word ptr [bp+8]	;@48EDB
	inc	word ptr [bp+4]	;@48EDE
@@3:	mov	al, byte ptr ds:[171Bh]	;@48EE1
	cbw	;@48EE4
	cmp	ax, si	;@48EE5
	jg	@@1	;@48EE7
@@4:	mov	ax, 1	;@48EE9
@@5:	pop	si	;@48EEC
	pop	bp	;@48EED
	dec	bp	;@48EEE
	ret	8	;@48EEF
O108	ends
	end
