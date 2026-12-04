	.286p
	locals

G76E63	segment byte public 'CODE'
	db	0Dh dup (0)	;@76E63
G76E63	ends

O177	segment para public 'CODE'
	assume	cs:O177
GENERATE_BITFIELD_LOAD:	push	bp	;@76E70
	mov	bp, sp	;@76E71
	sub	sp, 0Eh	;@76E73
	push	si	;@76E76
	push	di	;@76E77
	mov	di, word ptr [bp+6]	;@76E78
	mov	es, word ptr ds:[83A2h]	;@76E7B
	mov	al, byte ptr es:[di+0Dh]	;@76E7F
	cbw	;@76E83
	mov	word ptr [bp-0Ah], ax	;@76E84
	mov	al, byte ptr es:[di+0Ch]	;@76E87
	cbw	;@76E8B
	mov	word ptr [bp-0Ch], ax	;@76E8C
	mov	ax, word ptr es:[di+0Ah]	;@76E8F
	mov	word ptr [bp-0Eh], ax	;@76E93
	mov	ax, word ptr [bp-0Ah]	;@76E96
	add	ax, word ptr [bp-0Ch]	;@76E99
	cmp	ax, 8	;@76E9C
	jg	@@1	;@76E9F
	mov	bx, word ptr [bp-0Eh]	;@76EA1
	mov	word ptr es:[bx+2], 1	;@76EA4
	mov	word ptr [bp-2], 0FFh	;@76EAA
	jmp	short @@2	;@76EAF
@@1:	mov	bx, word ptr [bp-0Eh]	;@76EB1
	mov	es, word ptr ds:[83A2h]	;@76EB4
	mov	word ptr es:[bx+2], 5	;@76EB8
	mov	word ptr [bp-2], 0FFFFh	;@76EBE
@@2:	push	word ptr [bp-0Eh]	;@76EC3
	mov	ax, 1	;@76EC6
	push	ax	;@76EC9
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@76ECA
	mov	word ptr [bp-4], dx	;@76ECF
	mov	word ptr [bp-6], ax	;@76ED2
	mov	es, word ptr ds:[83A2h]	;@76ED5
	mov	bx, word ptr es:[di+2]	;@76ED9
	mov	al, byte ptr [bx+9EAh]	;@76EDD
	mov	ah, 0	;@76EE1
	test	ax, 20h	;@76EE3
	jne	@@4	;@76EE6
	mov	ax, word ptr [bp-0Ah]	;@76EE8
	add	ax, word ptr [bp-0Ch]	;@76EEB
	mov	dx, 10h	;@76EEE
	sub	dx, ax	;@76EF1
	mov	si, dx	;@76EF3
	or	si, si	;@76EF5
	je	@@3	;@76EF7
	push	word ptr [bp-6]	;@76EF9
	mov	ax, 45h	;@76EFC
	push	ax	;@76EFF
	push	si	;@76F00
	nop	;@76F01
	push	cs	;@76F02
	db	0E8h, 2Bh, 5	; call @@32	;@76F03
	mov	word ptr [bp-6], ax	;@76F06
@@3:	mov	ax, 10h	;@76F09
	sub	ax, word ptr [bp-0Ch]	;@76F0C
	mov	si, ax	;@76F0F
	or	si, si	;@76F11
	je	@@6	;@76F13
	push	word ptr [bp-6]	;@76F15
	mov	ax, 49h	;@76F18
	push	ax	;@76F1B
	push	si	;@76F1C
	nop	;@76F1D
	push	cs	;@76F1E
	db	0E8h, 0Fh, 5	; call @@32	;@76F1F
	mov	word ptr [bp-6], ax	;@76F22
	jmp	short @@6	;@76F25
@@4:	mov	ax, 1	;@76F27
	mov	cl, byte ptr [bp-0Ch]	;@76F2A
	shl	ax, cl	;@76F2D
	dec	ax	;@76F2F
	mov	si, ax	;@76F30
	cmp	word ptr [bp-0Ah], 0	;@76F32
	je	@@5	;@76F36
	push	word ptr [bp-6]	;@76F38
	mov	ax, 47h	;@76F3B
	push	ax	;@76F3E
	push	word ptr [bp-0Ah]	;@76F3F
	nop	;@76F42
	push	cs	;@76F43
	db	0E8h, 0EAh, 4	; call @@32	;@76F44
	mov	word ptr [bp-6], ax	;@76F47
@@5:	mov	ax, 0Ah	;@76F4A
	push	ax	;@76F4D
	mov	ax, si	;@76F4E
	and	ax, word ptr [bp-2]	;@76F50
	cwd	;@76F53
	push	dx	;@76F54
	push	ax	;@76F55
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@76F56
	mov	word ptr [bp-8], ax	;@76F5B
	mov	ax, 4Bh	;@76F5E
	push	ax	;@76F61
	mov	al, 0	;@76F62
	push	ax	;@76F64
	push	word ptr [bp-6]	;@76F65
	push	word ptr [bp-8]	;@76F68
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@76F6B
	mov	word ptr [bp-6], ax	;@76F70
@@6:	mov	dx, word ptr [bp-4]	;@76F73
	mov	ax, word ptr [bp-6]	;@76F76
	pop	di	;@76F79
	pop	si	;@76F7A
	mov	sp, bp	;@76F7B
	pop	bp	;@76F7D
	retf	2	;@76F7E
	push	bp	;@76F81
	mov	bp, sp	;@76F82
	sub	sp, 1Ch	;@76F84
	push	si	;@76F87
	push	di	;@76F88
	mov	di, word ptr [bp+0Ah]	;@76F89
	mov	si, word ptr [bp+8]	;@76F8C
	mov	es, word ptr ds:[83A2h]	;@76F8F
	mov	al, byte ptr es:[di+0Dh]	;@76F93
	cbw	;@76F97
	mov	word ptr [bp-16h], ax	;@76F98
	mov	al, byte ptr es:[di+0Ch]	;@76F9B
	cbw	;@76F9F
	mov	word ptr [bp-18h], ax	;@76FA0
	mov	ax, 1	;@76FA3
	mov	cl, byte ptr [bp-18h]	;@76FA6
	shl	ax, cl	;@76FA9
	dec	ax	;@76FAB
	mov	word ptr [bp-1Ah], ax	;@76FAC
	mov	cl, byte ptr [bp-16h]	;@76FAF
	shl	ax, cl	;@76FB2
	not	ax	;@76FB4
	mov	word ptr [bp-1Ch], ax	;@76FB6
	mov	ax, word ptr [bp-16h]	;@76FB9
	add	ax, word ptr [bp-18h]	;@76FBC
	cmp	ax, 8	;@76FBF
	jg	@@7	;@76FC2
	mov	bx, word ptr es:[di+0Ah]	;@76FC4
	mov	word ptr es:[bx+2], 1	;@76FC8
	mov	word ptr [bp-10h], 9	;@76FCE
	mov	word ptr [bp-12h], 4Ch	;@76FD3
	mov	word ptr [bp-14h], 4Ah	;@76FD8
	and	word ptr [bp-1Ch], 0FFh	;@76FDD
	and	word ptr [bp-1Ah], 0FFh	;@76FE2
	jmp	short @@8	;@76FE7
@@7:	mov	word ptr [bp-10h], 0Ah	;@76FE9
	mov	word ptr [bp-12h], 4Dh	;@76FEE
	mov	word ptr [bp-14h], 4Bh	;@76FF3
@@8:	cmp	word ptr [bp-18h], 1	;@76FF8
	je	@@9	;@76FFC
	db	0E9h, 95h, 0	; jmp @@13	;@76FFE
@@9:	mov	es, word ptr ds:[83A2h]	;@77001
	cmp	word ptr es:[si], 2	;@77005
	je	@@10	;@77009
	db	0E9h, 88h, 0	; jmp @@13	;@7700B
@@10:	push	word ptr es:[di+0Ah]	;@7700E
	mov	ax, 1	;@77012
	push	ax	;@77015
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@77016
	mov	word ptr [bp-6], dx	;@7701B
	mov	word ptr [bp-8], ax	;@7701E
	mov	es, word ptr ds:[83A2h]	;@77021
	db	26h, 81h, 64h, 0Ah, 1, 0	; and word ptr es:[si+0Ah], 1	;@77025
	db	26h, 81h, 64h, 0Ch, 0, 0	; and word ptr es:[si+0Ch], 0	;@7702B
	mov	ax, word ptr es:[si+0Ah]	;@77031
	or	ax, word ptr es:[si+0Ch]	;@77035
	je	@@11	;@77039
	push	word ptr [bp-10h]	;@7703B
	mov	ax, 1	;@7703E
	mov	cl, byte ptr [bp-16h]	;@77041
	shl	ax, cl	;@77044
	cwd	;@77046
	push	dx	;@77047
	push	ax	;@77048
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@77049
	mov	word ptr [bp-0Eh], ax	;@7704E
	push	word ptr [bp-12h]	;@77051
	jmp	short @@12	;@77054
@@11:	push	word ptr [bp-10h]	;@77056
	mov	ax, word ptr [bp-1Ch]	;@77059
	cwd	;@7705C
	push	dx	;@7705D
	push	ax	;@7705E
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@7705F
	mov	word ptr [bp-0Eh], ax	;@77064
	push	word ptr [bp-14h]	;@77067
@@12:	mov	al, 2	;@7706A
	push	ax	;@7706C
	push	word ptr [bp-8]	;@7706D
	push	word ptr [bp-0Eh]	;@77070
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77073
	mov	word ptr [bp-8], ax	;@77078
	mov	ax, 0Ah	;@7707B
	push	ax	;@7707E
	mov	es, word ptr ds:[83A2h]	;@7707F
	push	word ptr es:[si+0Ch]	;@77083
	push	word ptr es:[si+0Ah]	;@77087
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@7708B
	mov	word ptr [bp-0Ch], ax	;@77090
	jmp	@@18	;@77093
@@13:	mov	es, word ptr ds:[83A2h]	;@77096
	cmp	word ptr es:[si], 2	;@7709A
	je	@@14	;@7709E
	push	si	;@770A0
	mov	ax, 1	;@770A1
	push	ax	;@770A4
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@770A5
	mov	word ptr [bp-2], dx	;@770AA
	mov	word ptr [bp-4], ax	;@770AD
	mov	ax, 4Bh	;@770B0
	push	ax	;@770B3
	mov	al, 0	;@770B4
	push	ax	;@770B6
	push	word ptr [bp-4]	;@770B7
	mov	ax, 0Ah	;@770BA
	push	ax	;@770BD
	mov	ax, word ptr [bp-1Ah]	;@770BE
	cwd	;@770C1
	push	dx	;@770C2
	push	ax	;@770C3
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@770C4
	push	ax	;@770C9
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@770CA
	mov	word ptr [bp-4], ax	;@770CF
@@14:	mov	es, word ptr ds:[83A2h]	;@770D2
	push	word ptr es:[di+0Ah]	;@770D6
	mov	ax, 1	;@770DA
	push	ax	;@770DD
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@770DE
	mov	word ptr [bp-6], dx	;@770E3
	mov	word ptr [bp-8], ax	;@770E6
	push	word ptr [bp-10h]	;@770E9
	mov	ax, word ptr [bp-1Ch]	;@770EC
	cwd	;@770EF
	push	dx	;@770F0
	push	ax	;@770F1
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@770F2
	mov	word ptr [bp-0Eh], ax	;@770F7
	push	word ptr [bp-14h]	;@770FA
	mov	al, 2	;@770FD
	push	ax	;@770FF
	push	word ptr [bp-8]	;@77100
	push	word ptr [bp-0Eh]	;@77103
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77106
	mov	ax, word ptr [bp-16h]	;@7710B
	mov	word ptr [bp-1Ch], ax	;@7710E
	mov	es, word ptr ds:[83A2h]	;@77111
	cmp	word ptr es:[si], 2	;@77115
	jne	@@16	;@77119
	mov	ax, word ptr [bp-1Ah]	;@7711B
	cwd	;@7711E
	and	word ptr es:[si+0Ah], ax	;@7711F
	and	word ptr es:[si+0Ch], dx	;@77123
	mov	ax, word ptr es:[si+0Ah]	;@77127
	mov	cl, byte ptr [bp-1Ch]	;@7712B
	shl	ax, cl	;@7712E
	mov	word ptr [bp-1Ch], ax	;@77130
	cmp	word ptr [bp-1Ch], 0	;@77133
	je	@@15	;@77137
	push	word ptr [bp-10h]	;@77139
	cwd	;@7713C
	push	dx	;@7713D
	push	ax	;@7713E
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@7713F
	mov	word ptr [bp-4], ax	;@77144
	push	word ptr [bp-12h]	;@77147
	mov	al, 2	;@7714A
	push	ax	;@7714C
	push	word ptr [bp-8]	;@7714D
	push	word ptr [bp-4]	;@77150
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77153
@@15:	cmp	word ptr [bp+6], 0	;@77158
	je	@@18	;@7715C
	mov	ax, 0Ah	;@7715E
	push	ax	;@77161
	mov	es, word ptr ds:[83A2h]	;@77162
	push	word ptr es:[si+0Ch]	;@77166
	push	word ptr es:[si+0Ah]	;@7716A
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@7716E
	mov	word ptr [bp-0Ch], ax	;@77173
	jmp	short @@18	;@77176
@@16:	cmp	word ptr [bp+6], 0	;@77178
	je	@@17	;@7717C
	mov	ax, 98h	;@7717E
	push	ax	;@77181
	mov	al, 0	;@77182
	push	ax	;@77184
	push	word ptr [bp-4]	;@77185
	xor	ax, ax	;@77188
	push	ax	;@7718A
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@7718B
	mov	word ptr [bp-0Ch], ax	;@77190
@@17:	push	word ptr [bp-4]	;@77193
	mov	ax, 45h	;@77196
	push	ax	;@77199
	push	word ptr [bp-1Ch]	;@7719A
	nop	;@7719D
	push	cs	;@7719E
	call	@@32	;@7719F
	mov	word ptr [bp-4], ax	;@771A2
	push	word ptr [bp-12h]	;@771A5
	mov	al, 2	;@771A8
	push	ax	;@771AA
	push	word ptr [bp-8]	;@771AB
	push	word ptr [bp-4]	;@771AE
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@771B1
@@18:	mov	word ptr [bp-0Ah], 0	;@771B6
	mov	dx, word ptr [bp-0Ah]	;@771BB
	mov	ax, word ptr [bp-0Ch]	;@771BE
	pop	di	;@771C1
	pop	si	;@771C2
	mov	sp, bp	;@771C3
	pop	bp	;@771C5
	retf	6	;@771C6
	push	bp	;@771C9
	mov	bp, sp	;@771CA
	push	word ptr [bp+8]	;@771CC
	call	dword ptr ds:[8348h]	;@771CF
	push	ax	;@771D3
	push	word ptr [bp+6]	;@771D4
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@771D7
	pop	bp	;@771DC
	retf	4	;@771DD
	push	bp	;@771E0
	mov	bp, sp	;@771E1
	sub	sp, 14h	;@771E3
	push	si	;@771E6
	push	di	;@771E7
	mov	si, word ptr [bp+8]	;@771E8
	mov	es, word ptr ds:[83A2h]	;@771EB
	mov	di, word ptr es:[si+0Ah]	;@771EF
	mov	ax, word ptr es:[di+0Ah]	;@771F3
	mov	word ptr [bp-14h], ax	;@771F7
	push	word ptr [bp-14h]	;@771FA
	call	dword ptr ds:[8304h]	;@771FD
	or	ax, ax	;@77201
	je	@@21	;@77203
	mov	es, word ptr ds:[83A2h]	;@77205
	cmp	word ptr es:[si], 13h	;@77209
	je	@@19	;@7720D
	cmp	word ptr es:[si], 14h	;@7720F
	jne	@@20	;@77213
@@19:	push	si	;@77215
	call	dword ptr ds:[8348h]	;@77216
	push	ax	;@7721A
	push	word ptr [bp+6]	;@7721B
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@7721E
	jmp	@@31	;@77223
@@20:	push	si	;@77226
	call	dword ptr ds:[834Ch]	;@77227
	push	ax	;@7722B
	push	word ptr [bp+6]	;@7722C
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@7722F
	jmp	@@31	;@77234
@@21:	mov	es, word ptr ds:[83A2h]	;@77237
	mov	cl, byte ptr es:[di+0Dh]	;@7723B
	mov	ax, 1	;@7723F
	shl	ax, cl	;@77242
	mov	word ptr [bp-2], ax	;@77244
	push	word ptr [bp-14h]	;@77247
	mov	ax, 1	;@7724A
	push	ax	;@7724D
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@7724E
	mov	word ptr [bp-6], dx	;@77253
	mov	word ptr [bp-8], ax	;@77256
	mov	es, word ptr ds:[83A2h]	;@77259
	mov	cl, byte ptr es:[di+0Ch]	;@7725D
	mov	ax, 1	;@77261
	shl	ax, cl	;@77264
	dec	ax	;@77266
	mov	cl, byte ptr es:[di+0Dh]	;@77267
	shl	ax, cl	;@7726B
	mov	word ptr [bp-12h], ax	;@7726D
	xor	ax, ax	;@77270
	mov	word ptr [bp-0Ah], ax	;@77272
	mov	word ptr [bp-0Eh], ax	;@77275
	mov	ax, 98h	;@77278
	push	ax	;@7727B
	mov	al, 0	;@7727C
	push	ax	;@7727E
	push	word ptr [bp-8]	;@7727F
	xor	ax, ax	;@77282
	push	ax	;@77284
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77285
	mov	word ptr [bp-10h], ax	;@7728A
	cmp	word ptr [bp+6], 0	;@7728D
	je	@@22	;@77291
	mov	es, word ptr ds:[83A2h]	;@77293
	cmp	word ptr es:[si], 14h	;@77297
	jle	@@22	;@7729B
	mov	ax, 98h	;@7729D
	push	ax	;@772A0
	mov	al, 0	;@772A1
	push	ax	;@772A3
	push	word ptr [bp-10h]	;@772A4
	xor	ax, ax	;@772A7
	push	ax	;@772A9
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@772AA
	mov	word ptr [bp-0Ch], ax	;@772AF
@@22:	mov	es, word ptr ds:[83A2h]	;@772B2
	cmp	word ptr es:[si], 23h	;@772B6
	je	@@23	;@772BA
	cmp	word ptr es:[si], 13h	;@772BC
	jne	@@24	;@772C0
@@23:	mov	word ptr [bp-4], 1Fh	;@772C2
	jmp	short @@25	;@772C7
@@24:	mov	word ptr [bp-4], 28h	;@772C9
@@25:	push	word ptr [bp-4]	;@772CE
	mov	al, 0	;@772D1
	push	ax	;@772D3
	push	word ptr [bp-10h]	;@772D4
	mov	ax, 0Ah	;@772D7
	push	ax	;@772DA
	mov	ax, word ptr [bp-2]	;@772DB
	cwd	;@772DE
	push	dx	;@772DF
	push	ax	;@772E0
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@772E1
	push	ax	;@772E6
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@772E7
	mov	word ptr [bp-10h], ax	;@772EC
	mov	ax, 4Bh	;@772EF
	push	ax	;@772F2
	mov	al, 0	;@772F3
	push	ax	;@772F5
	push	word ptr [bp-10h]	;@772F6
	mov	ax, 0Ah	;@772F9
	push	ax	;@772FC
	xor	ax, ax	;@772FD
	push	ax	;@772FF
	push	word ptr [bp-12h]	;@77300
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@77303
	push	ax	;@77308
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77309
	mov	word ptr [bp-10h], ax	;@7730E
	push	word ptr [bp-14h]	;@77311
	mov	ax, 1	;@77314
	push	ax	;@77317
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@77318
	mov	word ptr [bp-6], dx	;@7731D
	mov	word ptr [bp-8], ax	;@77320
	mov	ax, 4Bh	;@77323
	push	ax	;@77326
	mov	al, 2	;@77327
	push	ax	;@77329
	push	word ptr [bp-8]	;@7732A
	mov	ax, 0Ah	;@7732D
	push	ax	;@77330
	mov	ax, word ptr [bp-12h]	;@77331
	not	ax	;@77334
	xor	dx, dx	;@77336
	push	dx	;@77338
	push	ax	;@77339
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@7733A
	push	ax	;@7733F
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77340
	push	word ptr [bp-14h]	;@77345
	mov	ax, 1	;@77348
	push	ax	;@7734B
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@7734C
	mov	word ptr [bp-6], dx	;@77351
	mov	word ptr [bp-8], ax	;@77354
	mov	ax, 4Dh	;@77357
	push	ax	;@7735A
	mov	al, 2	;@7735B
	push	ax	;@7735D
	push	word ptr [bp-8]	;@7735E
	push	word ptr [bp-10h]	;@77361
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77364
	cmp	word ptr [bp+6], 0	;@77369
	jne	@@26	;@7736D
	jmp	@@30	;@7736F
@@26:	mov	es, word ptr ds:[83A2h]	;@77372
	cmp	word ptr es:[si], 14h	;@77376
	jg	@@27	;@7737A
	mov	ax, word ptr [bp-10h]	;@7737C
	mov	word ptr [bp-0Ch], ax	;@7737F
@@27:	mov	es, word ptr ds:[83A2h]	;@77382
	mov	bx, word ptr es:[di+2]	;@77386
	test	byte ptr [bx+9EAh], 20h	;@7738A
	je	@@28	;@7738F
	mov	cl, byte ptr es:[di+0Ch]	;@77391
	mov	ax, 1	;@77395
	shl	ax, cl	;@77398
	dec	ax	;@7739A
	mov	word ptr [bp-2], ax	;@7739B
	push	word ptr [bp-0Ch]	;@7739E
	mov	ax, 47h	;@773A1
	push	ax	;@773A4
	mov	al, byte ptr es:[di+0Dh]	;@773A5
	cbw	;@773A9
	push	ax	;@773AA
	nop	;@773AB
	push	cs	;@773AC
	call	@@32	;@773AD
	mov	word ptr [bp-0Ch], ax	;@773B0
	mov	ax, 4Bh	;@773B3
	push	ax	;@773B6
	mov	al, 0	;@773B7
	push	ax	;@773B9
	push	word ptr [bp-0Ch]	;@773BA
	mov	ax, 0Ah	;@773BD
	push	ax	;@773C0
	mov	ax, word ptr [bp-2]	;@773C1
	cwd	;@773C4
	push	dx	;@773C5
	push	ax	;@773C6
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@773C7
	push	ax	;@773CC
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@773CD
	jmp	short @@29	;@773D2
@@28:	mov	es, word ptr ds:[83A2h]	;@773D4
	mov	al, byte ptr es:[di+0Dh]	;@773D8
	cbw	;@773DC
	push	ax	;@773DD
	mov	al, byte ptr es:[di+0Ch]	;@773DE
	cbw	;@773E2
	pop	dx	;@773E3
	add	dx, ax	;@773E4
	mov	ax, 10h	;@773E6
	sub	ax, dx	;@773E9
	mov	word ptr [bp-2], ax	;@773EB
	push	word ptr [bp-0Ch]	;@773EE
	mov	ax, 45h	;@773F1
	push	ax	;@773F4
	push	word ptr [bp-2]	;@773F5
	nop	;@773F8
	push	cs	;@773F9
	call	@@32	;@773FA
	mov	word ptr [bp-0Ch], ax	;@773FD
	mov	es, word ptr ds:[83A2h]	;@77400
	mov	al, byte ptr es:[di+0Ch]	;@77404
	cbw	;@77408
	mov	dx, 10h	;@77409
	sub	dx, ax	;@7740C
	mov	word ptr [bp-2], dx	;@7740E
	push	word ptr [bp-0Ch]	;@77411
	mov	ax, 49h	;@77414
	push	ax	;@77417
	push	word ptr [bp-2]	;@77418
	nop	;@7741B
	push	cs	;@7741C
	call	@@32	;@7741D
@@29:	mov	word ptr [bp-0Ch], ax	;@77420
@@30:	mov	dx, word ptr [bp-0Ah]	;@77423
	mov	ax, word ptr [bp-0Ch]	;@77426
@@31:	pop	di	;@77429
	pop	si	;@7742A
	mov	sp, bp	;@7742B
	pop	bp	;@7742D
	retf	4	;@7742E
@@32:	push	bp	;@77431
	mov	bp, sp	;@77432
	push	si	;@77434
	push	di	;@77435
	mov	si, word ptr [bp+0Ah]	;@77436
	mov	di, word ptr [bp+6]	;@77439
	or	di, di	;@7743C
	jne	@@33	;@7743E
	mov	ax, si	;@77440
	jmp	short @@34	;@77442
@@33:	push	word ptr [bp+8]	;@77444
	mov	al, 0	;@77447
	push	ax	;@77449
	push	si	;@7744A
	mov	ax, 9	;@7744B
	push	ax	;@7744E
	mov	ax, di	;@7744F
	cwd	;@77451
	push	dx	;@77452
	push	ax	;@77453
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@77454
	push	ax	;@77459
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@7745A
@@34:	pop	di	;@7745F
	pop	si	;@77460
	pop	bp	;@77461
	retf	6	;@77462
O177	ends

G77465	segment byte public 'CODE'
	db	0E1h, 3, 0C2h, 3, 0B1h, 3, 6Ah, 3, 44h, 3, 1Eh, 3, 1, 3, 0E6h	;@77465
	db	2, 0D2h, 2, 99h, 2, 85h, 2, 71h, 2, 5Dh, 2, 57h, 2, 38h, 2, 1Eh
	db	2, 6, 2, 0F2h, 1, 0DCh, 1, 0A9h, 1, 0FEh, 0, 0E9h, 0, 5Dh, 0, 0EDh
	db	5, 0E7h, 5, 60h, 5, 5Ah, 5, 0F7h, 4, 0DFh, 4, 0D3h, 4, 0CDh, 4
	db	0ABh, 4, 9Ch, 4, 96h, 4, 7Ah, 4, 74h, 4, 3Dh, 4, 18h, 4, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G77465	ends

O178	segment para public 'CODE'
	assume	cs:O178
GENERATE_CALL:	push	bp	;@774C0
	mov	bp, sp	;@774C1
	sub	sp, 0Eh	;@774C3
	push	si	;@774C6
	push	di	;@774C7
	mov	si, word ptr [bp+8]	;@774C8
	push	si	;@774CB
	push	word ptr [bp+6]	;@774CC
	db	9Ah, 25h, 0, 0A8h, 5	; lcall 0x5a8, 0x25	;@774CF
	mov	word ptr [bp-0Ch], dx	;@774D4
	mov	word ptr [bp-0Eh], ax	;@774D7
	cmp	word ptr [bp-0Eh], 0	;@774DA
	je	@@1	;@774DE
	jmp	@@8	;@774E0
@@1:	mov	es, word ptr ds:[83A2h]	;@774E3
	mov	bx, word ptr es:[si+0Ah]	;@774E7
	push	word ptr es:[bx+8]	;@774EB
	call	dword ptr ds:[8318h]	;@774EF
	mov	word ptr [bp-2], ax	;@774F3
	mov	es, word ptr ds:[83A2h]	;@774F6
	mov	bx, word ptr es:[si+0Ah]	;@774FA
	push	word ptr es:[bx+8]	;@774FE
	call	dword ptr ds:[82ECh]	;@77502
	mov	word ptr ds:[8AD6h], ax	;@77506
	xor	ax, ax	;@77509
	mov	word ptr [bp-6], ax	;@7750B
	mov	word ptr [bp-4], ax	;@7750E
	mov	es, word ptr ds:[83A2h]	;@77511
	mov	ax, word ptr es:[si+0Ch]	;@77515
	mov	word ptr [bp-8], ax	;@77519
	xor	di, di	;@7751C
	mov	ax, 6	;@7751E
	push	ax	;@77521
	xor	ax, ax	;@77522
	mov	dx, 1055h	;@77524
	push	ax	;@77527
	push	dx	;@77528
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@77529
	mov	es, word ptr ds:[83A2h]	;@7752E
	cmp	word ptr es:[si+0Ch], 0	;@77532
	je	@@5	;@77537
	cmp	word ptr [bp-2], 1	;@77539
	je	@@4	;@7753D
	push	word ptr [bp-8]	;@7753F
	call	SPLIT_ARG_LIST_BY_COUNT	;@77542
	mov	di, ax	;@77545
	cmp	word ptr ds:[8AD6h], 0	;@77547
	jge	@@3	;@7754C
	mov	es, word ptr ds:[83A2h]	;@7754E
	cmp	word ptr es:[di], 2Bh	;@77552
	jne	@@2	;@77556
	mov	word ptr [bp-0Ah], di	;@77558
	mov	bx, word ptr [bp-0Ah]	;@7755B
	mov	di, word ptr es:[bx+0Ah]	;@7755E
	mov	word ptr es:[bx+0Ah], 0	;@77562
	jmp	short @@4	;@77568
@@2:	xor	di, di	;@7756A
	jmp	short @@4	;@7756C
@@3:	mov	word ptr [bp-8], 0	;@7756E
@@4:	push	word ptr [bp-8]	;@77573
	call	PUSH_ARGUMENT_LIST	;@77576
	add	word ptr [bp-6], ax	;@77579
	push	di	;@7757C
	call	PUSH_ARGUMENT_CHAIN	;@7757D
	add	word ptr [bp-4], ax	;@77580
@@5:	mov	es, word ptr ds:[83A2h]	;@77583
	push	word ptr es:[si+0Ah]	;@77587
	call	EMIT_CALL_INSTRUCTION	;@7758B
	mov	word ptr [bp-0Eh], ax	;@7758E
	mov	word ptr [bp-0Ch], 0	;@77591
	mov	es, word ptr ds:[83A2h]	;@77596
	mov	bx, word ptr es:[si+2]	;@7759A
	sub	bx, 7	;@7759E
	cmp	bx, 9	;@775A1
	ja	@@6	;@775A4
	shl	bx, 1	;@775A6
	jmp	word ptr cs:[bx+14Ch]	;@775A8
	mov	ax, 0C3h	;@775AD
	push	ax	;@775B0
	xor	ax, ax	;@775B1
	xor	dx, dx	;@775B3
	push	ax	;@775B5
	push	dx	;@775B6
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@775B7
	mov	word ptr [bp-0Ch], ax	;@775BC
	jmp	short @@6	;@775BF
	mov	ax, 0B3h	;@775C1
	push	ax	;@775C4
	mov	al, 0	;@775C5
	push	ax	;@775C7
	xor	ax, ax	;@775C8
	push	ax	;@775CA
	push	ax	;@775CB
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@775CC
	mov	word ptr [bp-0Eh], ax	;@775D1
@@6:	cmp	word ptr [bp-4], 0	;@775D4
	je	@@7	;@775D8
	mov	ax, 0AEh	;@775DA
	push	ax	;@775DD
	mov	ax, word ptr [bp-4]	;@775DE
	cwd	;@775E1
	push	dx	;@775E2
	push	ax	;@775E3
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@775E4
@@7:	cmp	word ptr [bp-6], 0	;@775E9
	je	@@8	;@775ED
	mov	ax, 0ADh	;@775EF
	push	ax	;@775F2
	mov	ax, word ptr [bp-6]	;@775F3
	cwd	;@775F6
	push	dx	;@775F7
	push	ax	;@775F8
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@775F9
@@8:	mov	dx, word ptr [bp-0Ch]	;@775FE
	mov	ax, word ptr [bp-0Eh]	;@77601
	pop	di	;@77604
	pop	si	;@77605
	mov	sp, bp	;@77606
	pop	bp	;@77608
	retf	4	;@77609
	db	0EDh, 0, 0EDh, 0, 1, 1, 1, 1, 1, 1, 14h, 1, 14h, 1, 14h, 1, 0EDh	;@7760C
	db	0, 0EDh, 0
SPLIT_ARG_LIST_BY_COUNT:	inc	bp	;@77620
	push	bp	;@77621
	mov	bp, sp	;@77622
	dec	sp	;@77624
	dec	sp	;@77625
	push	si	;@77626
	mov	si, word ptr [bp+4]	;@77627
	mov	es, word ptr ds:[83A2h]	;@7762A
	cmp	word ptr es:[si], 2Bh	;@7762E
	jne	@@2	;@77632
	push	word ptr es:[si+0Ah]	;@77634
	call	SPLIT_ARG_LIST_BY_COUNT	;@77638
	mov	word ptr [bp-2], ax	;@7763B
	cmp	word ptr ds:[8AD6h], 0	;@7763E
	jl	@@1	;@77643
	jmp	short @@2	;@77645
@@1:	mov	ax, word ptr [bp-2]	;@77647
	jmp	short @@3	;@7764A
@@2:	dec	word ptr ds:[8AD6h]	;@7764C
	mov	ax, si	;@77650
@@3:	pop	si	;@77652
	mov	sp, bp	;@77653
	pop	bp	;@77655
	dec	bp	;@77656
	ret	2	;@77657
PUSH_ARGUMENT_LIST:	inc	bp	;@7765A
	push	bp	;@7765B
	mov	bp, sp	;@7765C
	push	si	;@7765E
	push	di	;@7765F
	mov	si, word ptr [bp+4]	;@77660
	or	si, si	;@77663
	jne	@@1	;@77665
	xor	ax, ax	;@77667
	jmp	short @@4	;@77669
@@1:	mov	es, word ptr ds:[83A2h]	;@7766B
	cmp	word ptr es:[si], 2Bh	;@7766F
	jne	@@2	;@77673
	push	word ptr es:[si+0Ch]	;@77675
	call	PUSH_ARGUMENT_LIST	;@77679
	mov	di, ax	;@7767C
	mov	es, word ptr ds:[83A2h]	;@7767E
	push	word ptr es:[si+0Ah]	;@77682
	call	PUSH_ARGUMENT_LIST	;@77686
	add	di, ax	;@77689
	jmp	short @@3	;@7768B
@@2:	push	si	;@7768D
	call	ARGUMENT_STACK_SIZE	;@7768E
	mov	di, ax	;@77691
	push	si	;@77693
	call	PUSH_ARGUMENT	;@77694
	test	di, 1	;@77697
	je	@@3	;@7769B
	inc	di	;@7769D
@@3:	mov	ax, di	;@7769E
@@4:	pop	di	;@776A0
	pop	si	;@776A1
	pop	bp	;@776A2
	dec	bp	;@776A3
	ret	2	;@776A4
PUSH_ARGUMENT_CHAIN:	inc	bp	;@776A7
	push	bp	;@776A8
	mov	bp, sp	;@776A9
	push	si	;@776AB
	push	di	;@776AC
	mov	si, word ptr [bp+4]	;@776AD
	or	si, si	;@776B0
	jne	@@1	;@776B2
	xor	ax, ax	;@776B4
	jmp	short @@5	;@776B6
@@1:	mov	es, word ptr ds:[83A2h]	;@776B8
	cmp	word ptr es:[si], 2Bh	;@776BC
	jne	@@2	;@776C0
	push	word ptr es:[si+0Ah]	;@776C2
	call	PUSH_ARGUMENT_CHAIN	;@776C6
	mov	di, ax	;@776C9
	mov	es, word ptr ds:[83A2h]	;@776CB
	push	word ptr es:[si+0Ch]	;@776CF
	call	PUSH_ARGUMENT_CHAIN	;@776D3
	add	di, ax	;@776D6
	jmp	short @@4	;@776D8
@@2:	mov	es, word ptr ds:[83A2h]	;@776DA
	cmp	byte ptr es:[si+7], 0	;@776DE
	je	@@3	;@776E3
	xor	ax, ax	;@776E5
	jmp	short @@5	;@776E7
@@3:	push	si	;@776E9
	call	ARGUMENT_STACK_SIZE	;@776EA
	mov	di, ax	;@776ED
	push	si	;@776EF
	call	PUSH_ARGUMENT	;@776F0
	test	di, 1	;@776F3
	je	@@4	;@776F7
	inc	di	;@776F9
@@4:	mov	ax, di	;@776FA
@@5:	pop	di	;@776FC
	pop	si	;@776FD
	pop	bp	;@776FE
	dec	bp	;@776FF
	ret	2	;@77700
EMIT_CALL_INSTRUCTION:	inc	bp	;@77703
	push	bp	;@77704
	mov	bp, sp	;@77705
	sub	sp, 0Ch	;@77707
	push	si	;@7770A
	push	di	;@7770B
	mov	si, word ptr [bp+4]	;@7770C
	mov	es, word ptr ds:[83A2h]	;@7770F
	push	word ptr es:[si+8]	;@77713
	call	dword ptr ds:[8318h]	;@77717
	mov	word ptr [bp-8], ax	;@7771B
	mov	es, word ptr ds:[83A2h]	;@7771E
	push	word ptr es:[si+8]	;@77722
	call	dword ptr ds:[82F0h]	;@77726
	and	ax, 1	;@7772A
	mov	word ptr [bp-0Ah], ax	;@7772D
	mov	es, word ptr ds:[83A2h]	;@77730
	cmp	word ptr es:[si], 31h	;@77734
	je	@@1	;@77738
	jmp	@@8	;@7773A
@@1:	mov	si, word ptr es:[si+0Ah]	;@7773D
	mov	ax, 5	;@77741
	push	ax	;@77744
	xor	ax, ax	;@77745
	mov	dx, 1055h	;@77747
	push	ax	;@7774A
	push	dx	;@7774B
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@7774C
	push	si	;@77751
	mov	ax, 1	;@77752
	push	ax	;@77755
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@77756
	mov	word ptr [bp-4], dx	;@7775B
	mov	word ptr [bp-6], ax	;@7775E
	cmp	word ptr [bp-8], 4	;@77761
	jne	@@2	;@77765
	mov	ax, 73h	;@77767
	push	ax	;@7776A
	mov	al, 0	;@7776B
	push	ax	;@7776D
	xor	ax, ax	;@7776E
	push	ax	;@77770
	push	ax	;@77771
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77772
@@2:	mov	es, word ptr ds:[83A2h]	;@77777
	cmp	word ptr es:[si+2], 0Dh	;@7777B
	jne	@@4	;@77780
	cmp	word ptr [bp-0Ah], 0	;@77782
	je	@@3	;@77786
	mov	ax, 94h	;@77788
	push	ax	;@7778B
	mov	al, 0	;@7778C
	push	ax	;@7778E
	mov	ax, 8	;@7778F
	push	ax	;@77792
	mov	al, 0	;@77793
	push	ax	;@77795
	mov	ax, 0Eh	;@77796
	push	ax	;@77799
	xor	ax, ax	;@7779A
	push	ax	;@7779C
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@7779D
	push	ax	;@777A2
	xor	ax, ax	;@777A3
	push	ax	;@777A5
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@777A6
@@3:	mov	ax, 75h	;@777AB
	push	ax	;@777AE
	mov	al, 0	;@777AF
	push	ax	;@777B1
	push	word ptr [bp-6]	;@777B2
	xor	ax, ax	;@777B5
	push	ax	;@777B7
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@777B8
	jmp	@@12	;@777BD
@@4:	cmp	word ptr [bp-0Ah], 0	;@777C0
	jne	@@5	;@777C4
	mov	ax, 75h	;@777C6
	push	ax	;@777C9
	mov	al, 0	;@777CA
	push	ax	;@777CC
	push	word ptr [bp-6]	;@777CD
	xor	ax, ax	;@777D0
	push	ax	;@777D2
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@777D3
	jmp	@@12	;@777D8
@@5:	mov	ax, word ptr [bp-6]	;@777DB
	shl	ax, 1	;@777DE
	shl	ax, 1	;@777E0
	mov	di, ax	;@777E2
	mov	es, word ptr ds:[889Ch]	;@777E4
	cmp	byte ptr es:[di], 10h	;@777E8
	je	@@6	;@777EC
	cmp	byte ptr es:[di], 11h	;@777EE
	jne	@@7	;@777F2
@@6:	mov	es, word ptr ds:[88B4h]	;@777F4
	mov	ax, word ptr es:[di]	;@777F8
	mov	word ptr [bp-0Ch], ax	;@777FB
	mov	bx, word ptr [bp-0Ch]	;@777FE
	mov	es, word ptr ds:[888Ah]	;@77801
	or	byte ptr es:[bx+0Eh], 4	;@77805
@@7:	mov	ax, 76h	;@7780A
	push	ax	;@7780D
	mov	al, 0	;@7780E
	push	ax	;@77810
	push	word ptr [bp-6]	;@77811
	push	word ptr [bp-4]	;@77814
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77817
	mov	word ptr [bp-2], ax	;@7781C
	jmp	short @@13	;@7781F
@@8:	cmp	word ptr [bp-8], 4	;@77821
	jne	@@9	;@77825
	mov	ax, 73h	;@77827
	push	ax	;@7782A
	mov	al, 0	;@7782B
	push	ax	;@7782D
	xor	ax, ax	;@7782E
	push	ax	;@77830
	push	ax	;@77831
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77832
@@9:	cmp	word ptr [bp-0Ah], 0	;@77837
	je	@@10	;@7783B
	mov	ax, 78h	;@7783D
	jmp	short @@11	;@77840
@@10:	mov	ax, 77h	;@77842
@@11:	push	ax	;@77845
	mov	es, word ptr ds:[83A2h]	;@77846
	push	word ptr es:[si+0Ah]	;@7784A
	mov	ax, 1055h	;@7784E
	push	ax	;@77851
	mov	al, byte ptr es:[si+4]	;@77852
	push	ax	;@77856
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@77857
@@12:	mov	word ptr [bp-2], ax	;@7785C
@@13:	mov	ax, word ptr [bp-2]	;@7785F
	pop	di	;@77862
	pop	si	;@77863
	mov	sp, bp	;@77864
	pop	bp	;@77866
	dec	bp	;@77867
	ret	2	;@77868
ARGUMENT_STACK_SIZE:	inc	bp	;@7786B
	push	bp	;@7786C
	mov	bp, sp	;@7786D
	push	si	;@7786F
	mov	si, word ptr [bp+4]	;@77870
	mov	es, word ptr ds:[83A2h]	;@77873
	push	word ptr es:[si+8]	;@77877
	call	dword ptr ds:[8380h]	;@7787B
	inc	ax	;@7787F
	and	ax, 0FFFEh	;@77880
	pop	si	;@77883
	pop	bp	;@77884
	dec	bp	;@77885
	ret	2	;@77886
PUSH_ARGUMENT:	inc	bp	;@77889
	push	bp	;@7788A
	mov	bp, sp	;@7788B
	sub	sp, 6	;@7788D
	push	si	;@77890
	mov	si, word ptr [bp+4]	;@77891
	mov	es, word ptr ds:[83A2h]	;@77894
	cmp	word ptr es:[si], 32h	;@77898
	db	75h, 15h	; jne @@1	;@7789C
	mov	bx, word ptr es:[si+0Ah]	;@7789E
	mov	bx, word ptr es:[bx+2]	;@778A2
	test	byte ptr [bx+9EAh], 2	;@778A6
	db	74h, 6	; je @@1	;@778AB
	db	81h, 0Eh, 0EEh, 88h, 2, 0	; or word ptr ds:[88EEh], 2	;@778AD
@@1:	db	8Eh, 6, 0A2h, 83h	; mov es, word ptr ds:[83A2h]	;@778B3
	mov	bx, word ptr es:[si+2]	;@778B7
	dec	bx	;@778BB
	cmp	bx, 13h	;@778BC
	jbe	@@2	;@778BF
	jmp	@@7	;@778C1
@@2:	shl	bx, 1	;@778C4
	jmp	word ptr cs:[bx+5ADh]	;@778C6
	mov	es, word ptr ds:[83A2h]	;@778CB
	cmp	word ptr es:[si], 32h	;@778CF
	jne	@@3	;@778D3
	push	word ptr es:[si+0Ah]	;@778D5
	call	PUSH_ADDRESS_ARGUMENT	;@778D9
	jmp	@@7	;@778DC
@@3:	mov	es, word ptr ds:[83A2h]	;@778DF
	cmp	word ptr es:[si], 2Dh	;@778E3
	jne	@@4	;@778E7
	push	word ptr es:[si+0Ah]	;@778E9
	call	PUSH_ARGUMENT	;@778ED
	mov	es, word ptr ds:[83A2h]	;@778F0
	push	word ptr es:[si+0Ch]	;@778F4
	call	PUSH_ARGUMENT	;@778F8
	jmp	@@7	;@778FB
@@4:	mov	es, word ptr ds:[83A2h]	;@778FE
	cmp	word ptr es:[si], 35h	;@77902
	jne	@@5	;@77906
	mov	bx, word ptr es:[si+0Ah]	;@77908
	cmp	word ptr es:[bx+2], 0Dh	;@7790C
	jne	@@5	;@77911
	mov	si, word ptr es:[si+0Ah]	;@77913
	push	word ptr es:[si+8]	;@77917
	call	dword ptr ds:[8320h]	;@7791B
	push	ax	;@7791F
	db	9Ah, 3Eh, 0, 0A0h, 4	; lcall 0x4a0, 0x3e	;@77920
	mov	byte ptr [bp-1], al	;@77925
	mov	ax, 94h	;@77928
	push	ax	;@7792B
	mov	al, 0	;@7792C
	push	ax	;@7792E
	mov	ax, 8	;@7792F
	push	ax	;@77932
	mov	al, 0	;@77933
	push	ax	;@77935
	mov	al, byte ptr [bp-1]	;@77936
	cbw	;@77939
	push	ax	;@7793A
	xor	ax, ax	;@7793B
	push	ax	;@7793D
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@7793E
	push	ax	;@77943
	xor	ax, ax	;@77944
	push	ax	;@77946
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77947
	push	si	;@7794C
	mov	ax, 1	;@7794D
	push	ax	;@77950
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@77951
	mov	word ptr [bp-4], dx	;@77956
	mov	word ptr [bp-6], ax	;@77959
	mov	ax, 94h	;@7795C
	push	ax	;@7795F
	mov	al, 0	;@77960
	push	ax	;@77962
	push	word ptr [bp-6]	;@77963
	xor	ax, ax	;@77966
	push	ax	;@77968
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77969
	jmp	@@7	;@7796E
@@5:	mov	es, word ptr ds:[83A2h]	;@77971
	cmp	word ptr es:[si], 35h	;@77975
	jne	@@6	;@77979
	mov	bx, word ptr es:[si+0Ah]	;@7797B
	cmp	word ptr es:[bx+2], 0Eh	;@7797F
	jne	@@6	;@77984
	push	word ptr es:[si+0Ah]	;@77986
	mov	ax, 1	;@7798A
	push	ax	;@7798D
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@7798E
	mov	word ptr [bp-4], dx	;@77993
	mov	word ptr [bp-6], ax	;@77996
	mov	ax, 94h	;@77999
	push	ax	;@7799C
	mov	al, 0	;@7799D
	push	ax	;@7799F
	push	word ptr [bp-6]	;@779A0
	xor	ax, ax	;@779A3
	push	ax	;@779A5
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@779A6
	mov	ax, 0Ah	;@779AB
	push	ax	;@779AE
	xor	ax, ax	;@779AF
	xor	dx, dx	;@779B1
	push	ax	;@779B3
	push	dx	;@779B4
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@779B5
	mov	word ptr [bp-6], ax	;@779BA
	mov	ax, 94h	;@779BD
	push	ax	;@779C0
	mov	al, 0	;@779C1
	push	ax	;@779C3
	push	word ptr [bp-6]	;@779C4
	xor	ax, ax	;@779C7
	push	ax	;@779C9
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@779CA
	jmp	@@7	;@779CF
@@6:	push	si	;@779D2
	mov	ax, 1	;@779D3
	push	ax	;@779D6
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@779D7
	mov	word ptr [bp-4], dx	;@779DC
	mov	word ptr [bp-6], ax	;@779DF
	mov	ax, 94h	;@779E2
	push	ax	;@779E5
	mov	al, 0	;@779E6
	push	ax	;@779E8
	push	word ptr [bp-4]	;@779E9
	xor	ax, ax	;@779EC
	push	ax	;@779EE
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@779EF
	mov	ax, 94h	;@779F4
	push	ax	;@779F7
	mov	al, 0	;@779F8
	push	ax	;@779FA
	push	word ptr [bp-6]	;@779FB
	xor	ax, ax	;@779FE
	push	ax	;@77A00
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77A01
	jmp	short @@7	;@77A06
	push	si	;@77A08
	mov	ax, 1	;@77A09
	push	ax	;@77A0C
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@77A0D
	mov	word ptr [bp-4], dx	;@77A12
	mov	word ptr [bp-6], ax	;@77A15
	mov	ax, 94h	;@77A18
	push	ax	;@77A1B
	mov	al, 0	;@77A1C
	push	ax	;@77A1E
	push	word ptr [bp-6]	;@77A1F
	xor	ax, ax	;@77A22
	push	ax	;@77A24
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77A25
	jmp	short @@7	;@77A2A
	push	si	;@77A2C
	mov	ax, 1	;@77A2D
	push	ax	;@77A30
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@77A31
	mov	word ptr [bp-4], dx	;@77A36
	mov	word ptr [bp-6], ax	;@77A39
	mov	ax, 93h	;@77A3C
	push	ax	;@77A3F
	mov	al, 0	;@77A40
	push	ax	;@77A42
	push	word ptr [bp-6]	;@77A43
	xor	ax, ax	;@77A46
	push	ax	;@77A48
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77A49
	jmp	short @@7	;@77A4E
	push	si	;@77A50
	db	9Ah, 4Dh, 0, 0F0h, 4	; lcall 0x4f0, 0x4d	;@77A51
	jmp	short @@7	;@77A56
	push	si	;@77A58
	db	9Ah, 4Dh, 0, 0A0h, 4	; lcall 0x4a0, 0x4d	;@77A59
	or	ax, ax	;@77A5E
	je	@@7	;@77A60
	jmp	@@1	;@77A62
@@7:	pop	si	;@77A65
	mov	sp, bp	;@77A66
	pop	bp	;@77A68
	dec	bp	;@77A69
	ret	2	;@77A6A
	db	6Ch, 5, 6Ch, 5, 48h, 5, 48h, 5, 48h, 5, 48h, 5, 3Eh, 4, 3Eh, 4	;@77A6D
	db	90h, 5, 90h, 5, 90h, 5, 0A5h, 5, 48h, 5, 48h, 5, 0Bh, 4, 0Bh, 4
	db	0A5h, 5, 0A5h, 5, 98h, 5, 98h, 5
PUSH_ADDRESS_ARGUMENT:	inc	bp	;@77A95
	push	bp	;@77A96
	mov	bp, sp	;@77A97
	push	si	;@77A99
	push	di	;@77A9A
	mov	si, word ptr [bp+4]	;@77A9B
	mov	es, word ptr ds:[83A2h]	;@77A9E
	cmp	word ptr es:[si], 1	;@77AA2
	jne	@@1	;@77AA6
	mov	ax, 0Ch	;@77AA8
	push	ax	;@77AAB
	push	word ptr es:[si+0Ah]	;@77AAC
	xor	ax, ax	;@77AB0
	push	ax	;@77AB2
	mov	al, byte ptr es:[si+4]	;@77AB3
	push	ax	;@77AB7
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@77AB8
	mov	di, ax	;@77ABD
	mov	ax, 94h	;@77ABF
	push	ax	;@77AC2
	mov	al, 0	;@77AC3
	push	ax	;@77AC5
	push	di	;@77AC6
	jmp	short @@3	;@77AC7
@@1:	mov	es, word ptr ds:[83A2h]	;@77AC9
	cmp	word ptr es:[si], 7	;@77ACD
	jne	@@2	;@77AD1
	mov	ax, 94h	;@77AD3
	push	ax	;@77AD6
	mov	al, 0	;@77AD7
	push	ax	;@77AD9
	mov	ax, 8	;@77ADA
	push	ax	;@77ADD
	mov	al, 0	;@77ADE
	push	ax	;@77AE0
	mov	ax, 0Fh	;@77AE1
	push	ax	;@77AE4
	xor	ax, ax	;@77AE5
	push	ax	;@77AE7
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77AE8
	push	ax	;@77AED
	xor	ax, ax	;@77AEE
	push	ax	;@77AF0
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77AF1
	mov	ax, 0Eh	;@77AF6
	push	ax	;@77AF9
	xor	ax, ax	;@77AFA
	xor	dx, dx	;@77AFC
	push	ax	;@77AFE
	push	dx	;@77AFF
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@77B00
	jmp	short @@4	;@77B05
@@2:	mov	ax, 94h	;@77B07
	push	ax	;@77B0A
	mov	al, 0	;@77B0B
	push	ax	;@77B0D
	mov	ax, 8	;@77B0E
	push	ax	;@77B11
	mov	al, 0	;@77B12
	push	ax	;@77B14
	mov	ax, 0Fh	;@77B15
	push	ax	;@77B18
	xor	ax, ax	;@77B19
	push	ax	;@77B1B
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77B1C
	push	ax	;@77B21
@@3:	xor	ax, ax	;@77B22
	push	ax	;@77B24
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77B25
	mov	ax, 0Dh	;@77B2A
	push	ax	;@77B2D
	mov	es, word ptr ds:[83A2h]	;@77B2E
	push	word ptr es:[si+0Ah]	;@77B32
	push	word ptr es:[si+0Ch]	;@77B36
	mov	al, byte ptr es:[si+4]	;@77B3A
	push	ax	;@77B3E
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@77B3F
@@4:	mov	di, ax	;@77B44
	mov	ax, 94h	;@77B46
	push	ax	;@77B49
	mov	al, 0	;@77B4A
	push	ax	;@77B4C
	push	di	;@77B4D
	xor	ax, ax	;@77B4E
	push	ax	;@77B50
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@77B51
	pop	di	;@77B56
	pop	si	;@77B57
	pop	bp	;@77B58
	dec	bp	;@77B59
	ret	2	;@77B5A
O178	ends

G77B5D	segment byte public 'CODE'
	db	9Ah, 3, 75h, 3, 5Ah, 3, 16h, 3, 0FBh, 2, 0E9h, 2, 0E0h, 2, 0B5h	;@77B5D
	db	2, 99h, 2, 8Fh, 2, 3Ch, 1, 27h, 1, 0Fh, 1, 0FAh, 0, 6Ch, 0, 12h
	db	0, 94h, 6, 82h, 6, 68h, 6, 5Fh, 6, 43h, 6, 34h, 6, 2Bh, 6, 0FBh
	db	5, 9Ch, 5, 94h, 5, 8Ch, 5, 74h, 5, 68h, 5, 50h, 5, 44h, 5, 32h
	db	5, 1Ah, 5, 0Dh, 5, 0F8h, 4, 0E9h, 4, 0D1h, 4, 0ACh, 4, 94h, 4
	db	8Ah, 4, 81h, 4, 63h, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0
G77B5D	ends

O179	segment para public 'CODE'
	assume	cs:O179
L77BC0:	push	bp	;@77BC0
	mov	bp, sp	;@77BC1
	push	si	;@77BC3
	push	di	;@77BC4
	mov	di, word ptr [bp+6]	;@77BC5
	mov	ax, di	;@77BC8
	mov	cl, 4	;@77BCA
	shr	ax, cl	;@77BCC
	and	ax, 0Fh	;@77BCE
	mov	si, ax	;@77BD1
	cmp	si, 0Ah	;@77BD3
	jge	@@1	;@77BD6
	add	ax, 30h	;@77BD8
	jmp	short @@2	;@77BDB
@@1:	mov	ax, si	;@77BDD
	add	ax, 37h	;@77BDF
@@2:	push	ax	;@77BE2
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@77BE3
	mov	ax, di	;@77BE8
	and	ax, 0Fh	;@77BEA
	mov	si, ax	;@77BED
	cmp	si, 0Ah	;@77BEF
	jge	@@3	;@77BF2
	add	ax, 30h	;@77BF4
	jmp	short @@4	;@77BF7
@@3:	mov	ax, si	;@77BF9
	add	ax, 37h	;@77BFB
@@4:	push	ax	;@77BFE
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@77BFF
	pop	di	;@77C04
	pop	si	;@77C05
	pop	bp	;@77C06
	retf	2	;@77C07
	push	bp	;@77C0A
	mov	bp, sp	;@77C0B
	push	ds	;@77C0D
	mov	ax, 55D9h	;@77C0E
	push	ax	;@77C11
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77C12
	pop	bp	;@77C17
	retf	;@77C18
	push	bp	;@77C19
	mov	bp, sp	;@77C1A
	push	word ptr [bp+6]	;@77C1C
	db	9Ah, 34h, 0, 0C8h, 4	; lcall 0x4c8, 0x34	;@77C1F
	push	ds	;@77C24
	mov	ax, 55E5h	;@77C25
	push	ax	;@77C28
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77C29
	pop	bp	;@77C2E
	retf	2	;@77C2F
	push	bp	;@77C32
	mov	bp, sp	;@77C33
	push	word ptr [bp+6]	;@77C35
	db	9Ah, 4Dh, 0, 0C8h, 4	; lcall 0x4c8, 0x4d	;@77C38
	pop	bp	;@77C3D
	retf	2	;@77C3E
	push	bp	;@77C41
	mov	bp, sp	;@77C42
	push	word ptr [bp+0Ah]	;@77C44
	push	word ptr [bp+8]	;@77C47
	push	word ptr [bp+6]	;@77C4A
	db	9Ah, 2Ah, 0, 0C8h, 4	; lcall 0x4c8, 0x2a	;@77C4D
	pop	bp	;@77C52
	retf	6	;@77C53
	push	bp	;@77C56
	mov	bp, sp	;@77C57
	push	si	;@77C59
	mov	si, word ptr [bp+8]	;@77C5A
	push	ds	;@77C5D
	mov	ax, 55F1h	;@77C5E
	push	ax	;@77C61
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77C62
	push	ds	;@77C67
	mov	ax, 55FEh	;@77C68
	push	ax	;@77C6B
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77C6C
	or	si, si	;@77C71
	je	@@5	;@77C73
	mov	ax, 4	;@77C75
	jmp	short @@6	;@77C78
@@5:	mov	ax, 2	;@77C7A
@@6:	mov	dx, word ptr [bp+6]	;@77C7D
	add	dx, ax	;@77C80
	push	dx	;@77C82
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@77C83
	push	ds	;@77C88
	mov	ax, 560Bh	;@77C89
	push	ax	;@77C8C
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77C8D
	push	word ptr [bp+0Ah]	;@77C92
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@77C95
	push	ds	;@77C9A
	or	si, si	;@77C9B
	je	@@7	;@77C9D
	mov	ax, 560Eh	;@77C9F
	jmp	short @@8	;@77CA2
@@7:	mov	ax, 561Eh	;@77CA4
@@8:	push	ax	;@77CA7
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77CA8
	push	word ptr [bp+0Ch]	;@77CAD
	call	dword ptr ds:[82DCh]	;@77CB0
	push	ds	;@77CB4
	mov	ax, 55E2h	;@77CB5
	push	ax	;@77CB8
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77CB9
	pop	si	;@77CBE
	pop	bp	;@77CBF
	retf	8	;@77CC0
CREATE_ASM_OUTPUT:	push	bp	;@77CC3
	mov	bp, sp	;@77CC4
	sub	sp, 50h	;@77CC6
	push	ss	;@77CC9
	lea	ax, [bp-50h]	;@77CCA
	push	ax	;@77CCD
	push	word ptr ds:[7A62h]	;@77CCE
	push	word ptr ds:[8862h]	;@77CD2
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@77CD6
	mov	ax, 89E8h	;@77CDB
	push	ds	;@77CDE
	push	ax	;@77CDF
	mov	ax, 5572h	;@77CE0
	push	ds	;@77CE3
	push	ax	;@77CE4
	mov	cx, 60h	;@77CE5
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@77CE8
	test	word ptr ds:[88EEh], 1	;@77CED
	jne	@@1	;@77CF3
	push	ss	;@77CF5
	lea	ax, [bp-50h]	;@77CF6
	push	ax	;@77CF9
	push	ds	;@77CFA
	mov	ax, 562Fh	;@77CFB
	push	ax	;@77CFE
	db	9Ah, 8, 0, 70h, 1	; lcall 0x170, 8	;@77CFF
	push	ds	;@77D04
	mov	ax, 7A62h	;@77D05
	push	ax	;@77D08
	push	ss	;@77D09
	lea	ax, [bp-50h]	;@77D0A
	push	ax	;@77D0D
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@77D0E
	inc	ax	;@77D13
	push	ax	;@77D14
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@77D15
	mov	word ptr ds:[8862h], ax	;@77D1A
	push	word ptr ds:[7A62h]	;@77D1D
	push	word ptr ds:[8862h]	;@77D21
	push	ss	;@77D25
	lea	ax, [bp-50h]	;@77D26
	push	ax	;@77D29
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@77D2A
@@1:	push	ss	;@77D2F
	lea	ax, [bp-50h]	;@77D30
	push	ax	;@77D33
	db	9Ah, 4, 0, 30h, 0	; lcall 0x30, 4	;@77D34
	cmp	ax, 0FFFFh	;@77D39
	jne	@@2	;@77D3C
	push	ss	;@77D3E
	lea	ax, [bp-50h]	;@77D3F
	push	ax	;@77D42
	mov	ax, 5	;@77D43
	push	ax	;@77D46
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@77D47
	add	sp, 6	;@77D4C
@@2:	cmp	byte ptr ds:[1710h], 1	;@77D4F
	jne	@@3	;@77D54
	push	ds	;@77D56
	mov	ax, 5634h	;@77D57
	push	ax	;@77D5A
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77D5B
	cmp	byte ptr ds:[1713h], 2	;@77D60
	jne	@@4	;@77D65
	push	ds	;@77D67
	mov	ax, 563Ch	;@77D68
	push	ax	;@77D6B
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77D6C
	jmp	short @@4	;@77D71
@@3:	cmp	byte ptr ds:[1710h], 2	;@77D73
	jne	@@4	;@77D78
	push	ds	;@77D7A
	mov	ax, 5644h	;@77D7B
	push	ax	;@77D7E
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77D7F
	cmp	byte ptr ds:[1713h], 2	;@77D84
	jne	@@4	;@77D89
	push	ds	;@77D8B
	mov	ax, 563Ch	;@77D8C
	push	ax	;@77D8F
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77D90
@@4:	push	ds	;@77D95
	mov	ax, 564Dh	;@77D96
	push	ax	;@77D99
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77D9A
	push	word ptr [bp+8]	;@77D9F
	push	word ptr [bp+6]	;@77DA2
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77DA5
	push	ds	;@77DAA
	mov	ax, 5750h	;@77DAB
	push	ax	;@77DAE
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77DAF
	mov	sp, bp	;@77DB4
	pop	bp	;@77DB6
	retf	4	;@77DB7
EMIT_GROUP_DEFINITION:	inc	bp	;@77DBA
	push	bp	;@77DBB
	mov	bp, sp	;@77DBC
	push	si	;@77DBE
	push	di	;@77DBF
	xor	di, di	;@77DC0
	mov	si, word ptr ds:[8ABAh]	;@77DC2
	mov	bx, word ptr [bp+4]	;@77DC6
	mov	es, word ptr ds:[8AB0h]	;@77DC9
	push	word ptr es:[bx+4]	;@77DCD
	mov	ax, 7A62h	;@77DD1
	push	ax	;@77DD4
	db	9Ah, 66h, 0, 0C8h, 4	; lcall 0x4c8, 0x66	;@77DD5
	push	ds	;@77DDA
	mov	ax, 5754h	;@77DDB
	push	ax	;@77DDE
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77DDF
	jmp	short @@4	;@77DE4
@@1:	mov	es, word ptr ds:[8AB0h]	;@77DE6
	mov	ax, word ptr es:[si+2]	;@77DEA
	cmp	ax, word ptr [bp+4]	;@77DEE
	jne	@@3	;@77DF1
	or	di, di	;@77DF3
	je	@@2	;@77DF5
	mov	ax, 2Ch	;@77DF7
	push	ax	;@77DFA
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@77DFB
@@2:	mov	es, word ptr ds:[8AB0h]	;@77E00
	push	word ptr es:[si+11h]	;@77E04
	mov	ax, 7A62h	;@77E08
	push	ax	;@77E0B
	db	9Ah, 66h, 0, 0C8h, 4	; lcall 0x4c8, 0x66	;@77E0C
	mov	di, 1	;@77E11
@@3:	mov	es, word ptr ds:[8AB0h]	;@77E14
	mov	si, word ptr es:[si]	;@77E18
@@4:	or	si, si	;@77E1B
	jne	@@1	;@77E1D
	push	ds	;@77E1F
	mov	ax, 55E2h	;@77E20
	push	ax	;@77E23
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77E24
	pop	di	;@77E29
	pop	si	;@77E2A
	pop	bp	;@77E2B
	dec	bp	;@77E2C
	ret	2	;@77E2D
EMIT_ASM_HEADER:	push	bp	;@77E30
	mov	bp, sp	;@77E31
	push	si	;@77E33
	push	di	;@77E34
	db	81h, 0Eh, 0C8h, 8Ah, 1, 0	; or word ptr ds:[8AC8h], 1	;@77E35
	db	0FFh, 36h, 80h, 88h	; push word ptr ds:[8880h]	;@77E3B
	db	9Ah, 3Eh, 0, 0A0h, 5	; lcall 0x5a0, 0x3e	;@77E3F
	xor	ax, ax	;@77E44
	push	ax	;@77E46
	db	9Ah, 3Eh, 0, 0A0h, 5	; lcall 0x5a0, 0x3e	;@77E47
	mov	si, word ptr ds:[8AC2h]	;@77E4C
	jmp	short @@2	;@77E50
@@1:	mov	es, word ptr ds:[8AB0h]	;@77E52
	mov	word ptr es:[si+2], 0	;@77E56
	push	si	;@77E5C
	call	EMIT_GROUP_DEFINITION	;@77E5D
	mov	es, word ptr ds:[8AB0h]	;@77E60
	mov	si, word ptr es:[si]	;@77E64
@@2:	or	si, si	;@77E67
	jne	@@1	;@77E69
	push	ds	;@77E6B
	mov	ax, 575Ch	;@77E6C
	push	ax	;@77E6F
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77E70
	push	word ptr ds:[8880h]	;@77E75
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@77E79
	mov	di, ax	;@77E7E
	mov	es, word ptr ds:[8AB0h]	;@77E80
	cmp	word ptr es:[di+2], 0	;@77E84
	je	@@3	;@77E89
	mov	bx, word ptr es:[di+2]	;@77E8B
	mov	ax, word ptr es:[bx+4]	;@77E8F
	jmp	short @@4	;@77E93
@@3:	mov	es, word ptr ds:[8AB0h]	;@77E95
	mov	ax, word ptr es:[di+11h]	;@77E99
@@4:	push	ax	;@77E9D
	mov	ax, 7A62h	;@77E9E
	push	ax	;@77EA1
	db	9Ah, 66h, 0, 0C8h, 4	; lcall 0x4c8, 0x66	;@77EA2
	push	ds	;@77EA7
	mov	ax, 5768h	;@77EA8
	push	ax	;@77EAB
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77EAC
	push	word ptr ds:[88E4h]	;@77EB1
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@77EB5
	mov	di, ax	;@77EBA
	mov	es, word ptr ds:[8AB0h]	;@77EBC
	cmp	word ptr es:[di+2], 0	;@77EC0
	je	@@5	;@77EC5
	mov	bx, word ptr es:[di+2]	;@77EC7
	mov	ax, word ptr es:[bx+4]	;@77ECB
	jmp	short @@6	;@77ECF
@@5:	mov	es, word ptr ds:[8AB0h]	;@77ED1
	mov	ax, word ptr es:[di+11h]	;@77ED5
@@6:	push	ax	;@77ED9
	mov	ax, 7A62h	;@77EDA
	push	ax	;@77EDD
	db	9Ah, 66h, 0, 0C8h, 4	; lcall 0x4c8, 0x66	;@77EDE
	push	ds	;@77EE3
	mov	ax, 55E2h	;@77EE4
	push	ax	;@77EE7
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77EE8
	push	word ptr ds:[88E4h]	;@77EED
	db	9Ah, 3Eh, 0, 0A0h, 5	; lcall 0x5a0, 0x3e	;@77EF1
	push	ds	;@77EF6
	mov	ax, 576Dh	;@77EF7
	push	ax	;@77EFA
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77EFB
	push	word ptr ds:[886Eh]	;@77F00
	db	9Ah, 3Eh, 0, 0A0h, 5	; lcall 0x5a0, 0x3e	;@77F04
	push	ds	;@77F09
	mov	ax, 578Dh	;@77F0A
	push	ax	;@77F0D
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77F0E
	mov	word ptr ds:[8D64h], 0	;@77F13
	pop	di	;@77F19
	pop	si	;@77F1A
	pop	bp	;@77F1B
	retf	;@77F1C
	push	bp	;@77F1D
	mov	bp, sp	;@77F1E
	sub	sp, 4	;@77F20
	push	si	;@77F23
	push	di	;@77F24
	push	ds	;@77F25
	mov	ax, 57ADh	;@77F26
	push	ax	;@77F29
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77F2A
	mov	ax, word ptr ds:[8AC2h]	;@77F2F
	jmp	short @@9	;@77F32
@@7:	mov	bx, word ptr [bp-2]	;@77F34
	mov	es, word ptr ds:[8AB0h]	;@77F37
	cmp	word ptr es:[bx+2], 0	;@77F3B
	je	@@8	;@77F40
	push	word ptr [bp-2]	;@77F42
	call	EMIT_GROUP_DEFINITION	;@77F45
@@8:	mov	es, word ptr ds:[8AB0h]	;@77F48
	mov	bx, word ptr [bp-2]	;@77F4C
	mov	ax, word ptr es:[bx]	;@77F4F
@@9:	mov	word ptr [bp-2], ax	;@77F52
	cmp	word ptr [bp-2], 0	;@77F55
	jne	@@7	;@77F59
	push	word ptr ds:[88E4h]	;@77F5B
	db	9Ah, 3Eh, 0, 0A0h, 5	; lcall 0x5a0, 0x3e	;@77F5F
	push	ds	;@77F64
	mov	ax, 57BCh	;@77F65
	push	ax	;@77F68
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77F69
	xor	si, si	;@77F6E
	xor	di, di	;@77F70
	jmp	@@16	;@77F72
@@10:	push	ds	;@77F75
	mov	ax, 57CCh	;@77F76
	push	ax	;@77F79
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@77F7A
	mov	es, word ptr ds:[88CCh]	;@77F7F
	cmp	byte ptr es:[si], 20h	;@77F83
	jl	@@14	;@77F87
	cmp	byte ptr es:[si], 7Eh	;@77F89
	jg	@@14	;@77F8D
	cmp	byte ptr es:[si], 27h	;@77F8F
	je	@@14	;@77F93
	mov	ax, 27h	;@77F95
	push	ax	;@77F98
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@77F99
	mov	es, word ptr ds:[88CCh]	;@77F9E
	mov	al, byte ptr es:[si]	;@77FA2
	cbw	;@77FA5
	push	ax	;@77FA6
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@77FA7
	mov	word ptr [bp-4], 0	;@77FAC
	jmp	short @@12	;@77FB1
@@11:	mov	ax, di	;@77FB3
	inc	ax	;@77FB5
	cmp	ax, word ptr ds:[88D0h]	;@77FB6
	je	@@13	;@77FBA
	mov	es, word ptr ds:[88CCh]	;@77FBC
	cmp	byte ptr es:[si+1], 20h	;@77FC0
	jl	@@13	;@77FC5
	cmp	byte ptr es:[si+1], 7Eh	;@77FC7
	jg	@@13	;@77FCC
	cmp	byte ptr es:[si+1], 27h	;@77FCE
	je	@@13	;@77FD3
	inc	si	;@77FD5
	inc	di	;@77FD6
	mov	es, word ptr ds:[88CCh]	;@77FD7
	mov	al, byte ptr es:[si]	;@77FDB
	cbw	;@77FDE
	push	ax	;@77FDF
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@77FE0
	inc	word ptr [bp-4]	;@77FE5
@@12:	cmp	word ptr [bp-4], 3Ch	;@77FE8
	jl	@@11	;@77FEC
@@13:	mov	ax, 27h	;@77FEE
	push	ax	;@77FF1
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@77FF2
	jmp	short @@15	;@77FF7
@@14:	mov	es, word ptr ds:[88CCh]	;@77FF9
	mov	al, byte ptr es:[si]	;@77FFD
	cbw	;@78000
	push	ax	;@78001
	db	9Ah, 25h, 0, 0A0h, 5	; lcall 0x5a0, 0x25	;@78002
@@15:	push	ds	;@78007
	mov	ax, 55E2h	;@78008
	push	ax	;@7800B
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@7800C
	inc	si	;@78011
	inc	di	;@78012
@@16:	cmp	di, word ptr ds:[88D0h]	;@78013
	jae	@@17	;@78017
	jmp	@@10	;@78019
@@17:	push	word ptr ds:[8880h]	;@7801C
	db	9Ah, 3Eh, 0, 0A0h, 5	; lcall 0x5a0, 0x3e	;@78020
	test	word ptr ds:[8AC8h], 2	;@78025
	je	@@18	;@7802B
	push	ds	;@7802D
	mov	ax, 57D1h	;@7802E
	push	ax	;@78031
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78032
@@18:	xor	ax, ax	;@78037
	push	ax	;@78039
	db	9Ah, 3Eh, 0, 0A0h, 5	; lcall 0x5a0, 0x3e	;@7803A
	test	word ptr ds:[88EEh], 2	;@7803F
	je	@@19	;@78045
	push	ds	;@78047
	mov	ax, 57E7h	;@78048
	push	ax	;@7804B
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@7804C
@@19:	call	dword ptr ds:[8338h]	;@78051
	push	ds	;@78055
	mov	ax, 5802h	;@78056
	push	ax	;@78059
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@7805A
	pop	di	;@7805F
	pop	si	;@78060
	mov	sp, bp	;@78061
	pop	bp	;@78063
	retf	;@78064
	push	bp	;@78065
	mov	bp, sp	;@78066
	push	ds	;@78068
	mov	ax, 580Ah	;@78069
	push	ax	;@7806C
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@7806D
	push	word ptr ds:[8911h]	;@78072
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@78076
	push	ds	;@7807B
	mov	ax, 581Dh	;@7807C
	push	ax	;@7807F
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78080
	push	word ptr [bp+6]	;@78085
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@78088
	push	ds	;@7808D
	mov	ax, 5820h	;@7808E
	push	ax	;@78091
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78092
	mov	bx, word ptr ds:[8ABEh]	;@78097
	mov	es, word ptr ds:[8AB0h]	;@7809B
	add	word ptr es:[bx+0Ch], 5	;@7809F
	adc	word ptr es:[bx+0Eh], 0	;@780A4
	pop	bp	;@780A9
	retf	2	;@780AA
	push	bp	;@780AD
	mov	bp, sp	;@780AE
	push	ds	;@780B0
	mov	ax, 5827h	;@780B1
	push	ax	;@780B4
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@780B5
	mov	ax, 40h	;@780BA
	push	ax	;@780BD
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@780BE
	push	word ptr ds:[8911h]	;@780C3
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@780C7
	push	ds	;@780CC
	mov	ax, 581Dh	;@780CD
	push	ax	;@780D0
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@780D1
	push	word ptr [bp+6]	;@780D6
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@780D9
	push	ds	;@780DE
	mov	ax, 55E2h	;@780DF
	push	ax	;@780E2
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@780E3
	pop	bp	;@780E8
	retf	2	;@780E9
	push	bp	;@780EC
	mov	bp, sp	;@780ED
	push	si	;@780EF
	cmp	byte ptr ds:[170Fh], 0	;@780F0
	db	75h, 2Fh	; jne @@20	;@780F5
	push	ds	;@780F7
	mov	ax, 5837h	;@780F8
	push	ax	;@780FB
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@780FC
	mov	al, byte ptr [bp+6]	;@78101
	push	ax	;@78104
	mov	al, 6	;@78105
	push	ax	;@78107
	db	9Ah, 25h, 0, 70h, 3	; lcall 0x370, 0x25	;@78108
	push	dx	;@7810D
	push	ax	;@7810E
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@7810F
	push	ds	;@78114
	mov	ax, 583Dh	;@78115
	push	ax	;@78118
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78119
	db	81h, 0Eh, 0C8h, 8Ah, 2, 0	; or word ptr ds:[8AC8h], 2	;@7811E
	db	0EBh, 62h	; jmp short @@23	;@78124
@@20:	push	ds	;@78126
	mov	ax, 5837h	;@78127
	push	ax	;@7812A
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@7812B
	mov	al, byte ptr [bp+6]	;@78130
	push	ax	;@78133
	mov	al, 6	;@78134
	push	ax	;@78136
	db	9Ah, 25h, 0, 70h, 3	; lcall 0x370, 0x25	;@78137
	push	dx	;@7813C
	push	ax	;@7813D
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@7813E
	push	ds	;@78143
	mov	ax, 560Ch	;@78144
	push	ax	;@78147
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78148
	push	word ptr ds:[88E4h]	;@7814D
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@78151
	mov	si, ax	;@78156
	mov	es, word ptr ds:[8AB0h]	;@78158
	cmp	word ptr es:[si+2], 0	;@7815C
	je	@@21	;@78161
	mov	bx, word ptr es:[si+2]	;@78163
	push	word ptr es:[bx+4]	;@78167
	jmp	short @@22	;@7816B
@@21:	mov	es, word ptr ds:[8AB0h]	;@7816D
	push	word ptr es:[si+11h]	;@78171
@@22:	mov	ax, 7A62h	;@78175
	push	ax	;@78178
	db	9Ah, 66h, 0, 0C8h, 4	; lcall 0x4c8, 0x66	;@78179
	push	ds	;@7817E
	mov	ax, 55E2h	;@7817F
	push	ax	;@78182
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78183
@@23:	pop	si	;@78188
	pop	bp	;@78189
	retf	2	;@7818A
	push	bp	;@7818D
	mov	bp, sp	;@7818E
	push	ds	;@78190
	mov	ax, 584Bh	;@78191
	push	ax	;@78194
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78195
	push	word ptr [bp+6]	;@7819A
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@7819D
	push	ds	;@781A2
	mov	ax, 5823h	;@781A3
	push	ax	;@781A6
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@781A7
	mov	bx, word ptr ds:[8ABEh]	;@781AC
	mov	es, word ptr ds:[8AB0h]	;@781B0
	add	word ptr es:[bx+0Ch], 5	;@781B4
	adc	word ptr es:[bx+0Eh], 0	;@781B9
	pop	bp	;@781BE
	retf	2	;@781BF
	push	bp	;@781C2
	mov	bp, sp	;@781C3
	cmp	byte ptr ds:[1710h], 0	;@781C5
	jne	@@24	;@781CA
	push	ds	;@781CC
	mov	ax, 5861h	;@781CD
	jmp	short @@25	;@781D0
@@24:	push	ds	;@781D2
	mov	ax, 5880h	;@781D3
@@25:	push	ax	;@781D6
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@781D7
	pop	bp	;@781DC
	retf	;@781DD
EMIT_DEPENDENCY_RECORD:	push	bp	;@781DE
	mov	bp, sp	;@781DF
	sub	sp, 0Ch	;@781E1
	push	si	;@781E4
	cmp	byte ptr ds:[171Eh], 0	;@781E5
	je	@@1	;@781EA
	jmp	@@5	;@781EC
@@1:	push	word ptr [bp+8]	;@781EF
	push	word ptr [bp+6]	;@781F2
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@781F5
	mov	word ptr [bp-0Ch], ax	;@781FA
	mov	ax, word ptr ds:[5944h]	;@781FD
	mov	word ptr [bp-6], ax	;@78200
	mov	word ptr ds:[5944h], 0FFFFh	;@78203
	push	ds	;@78209
	mov	ax, 5893h	;@7820A
	push	ax	;@7820D
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@7820E
	mov	ax, 0E9h	;@78213
	push	ax	;@78216
	push	cs	;@78217
	call	L77BC0	;@78218
	push	word ptr [bp+8]	;@7821B
	push	word ptr [bp+6]	;@7821E
	db	9Ah, 20h, 0, 80h, 3	; lcall 0x380, 0x20	;@78221
	mov	word ptr [bp-2], dx	;@78226
	mov	word ptr [bp-4], ax	;@78229
	mov	al, byte ptr [bp-4]	;@7822C
	cbw	;@7822F
	push	ax	;@78230
	push	cs	;@78231
	call	L77BC0	;@78232
	mov	al, byte ptr [bp-3]	;@78235
	cbw	;@78238
	push	ax	;@78239
	push	cs	;@7823A
	call	L77BC0	;@7823B
	mov	al, byte ptr [bp-2]	;@7823E
	cbw	;@78241
	push	ax	;@78242
	push	cs	;@78243
	call	L77BC0	;@78244
	mov	al, byte ptr [bp-1]	;@78247
	cbw	;@7824A
	push	ax	;@7824B
	push	cs	;@7824C
	call	L77BC0	;@7824D
	push	word ptr [bp-0Ch]	;@78250
	push	cs	;@78253
	call	L77BC0	;@78254
	mov	ax, word ptr [bp+8]	;@78257
	mov	dx, word ptr [bp+6]	;@7825A
	mov	word ptr [bp-8], ax	;@7825D
	mov	word ptr [bp-0Ah], dx	;@78260
@@2:	xor	si, si	;@78263
@@3:	les	bx, dword ptr [bp-0Ah]	;@78265
	mov	al, byte ptr es:[bx]	;@78268
	cbw	;@7826B
	push	ax	;@7826C
	push	cs	;@7826D
	call	L77BC0	;@7826E
	inc	word ptr [bp-0Ah]	;@78271
	les	bx, dword ptr [bp-0Ah]	;@78274
	cmp	byte ptr es:[bx], 0	;@78277
	je	@@4	;@7827B
	inc	si	;@7827D
	cmp	si, 14h	;@7827E
	jle	@@3	;@78281
	push	ds	;@78283
	mov	ax, 589Eh	;@78284
	push	ax	;@78287
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78288
	jmp	@@2	;@7828D
@@4:	push	ds	;@7828F
	mov	ax, 55E2h	;@78290
	push	ax	;@78293
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78294
	mov	ax, word ptr [bp-6]	;@78299
	mov	word ptr ds:[5944h], ax	;@7829C
@@5:	pop	si	;@7829F
	mov	sp, bp	;@782A0
	pop	bp	;@782A2
	retf	4	;@782A3
INSTRUCTION_SIZE:	inc	bp	;@782A6
	push	bp	;@782A7
	mov	bp, sp	;@782A8
	sub	sp, 4	;@782AA
	push	si	;@782AD
	push	di	;@782AE
	mov	di, word ptr [bp+4]	;@782AF
	mov	ax, di	;@782B2
	mov	dx, 13h	;@782B4
	imul	dx	;@782B7
	add	ax, 3FB8h	;@782B9
	mov	word ptr [bp-4], ax	;@782BC
	mov	ax, 8D44h	;@782BF
	push	ax	;@782C2
	push	di	;@782C3
	call	OPERAND_SIZE	;@782C4
	push	ax	;@782C7
	mov	ax, 8D4Dh	;@782C8
	push	ax	;@782CB
	push	di	;@782CC
	call	OPERAND_SIZE	;@782CD
	pop	dx	;@782D0
	add	dx, ax	;@782D1
	mov	si, dx	;@782D3
	cmp	di, 57h	;@782D5
	jne	@@1	;@782D8
	cmp	byte ptr ds:[1713h], 1	;@782DA
	jne	@@1	;@782DF
	inc	si	;@782E1
@@1:	mov	bx, word ptr [bp-4]	;@782E2
	mov	al, byte ptr [bx+2]	;@782E5
	cbw	;@782E8
	mov	word ptr [bp-2], ax	;@782E9
	cmp	word ptr [bp-2], -1	;@782EC
	jne	@@3	;@782F0
	cmp	word ptr ds:[8D44h], 1	;@782F2
	jne	@@2	;@782F7
	mov	ax, si	;@782F9
	inc	ax	;@782FB
	jmp	short @@7	;@782FC
@@2:	mov	ax, si	;@782FE
	inc	ax	;@78300
	inc	ax	;@78301
	jmp	short @@7	;@78302
@@3:	cmp	word ptr [bp-2], -2	;@78304
	jne	@@6	;@78308
	cmp	word ptr ds:[8D4Dh], 4	;@7830A
	jne	@@5	;@7830F
	cmp	word ptr ds:[8D44h], 1	;@78311
	jne	@@5	;@78316
	cmp	byte ptr ds:[8D48h], 0	;@78318
	jne	@@5	;@7831D
	mov	bx, word ptr [bp-4]	;@7831F
	cmp	byte ptr [bx+7], 2	;@78322
	jne	@@4	;@78326
	mov	ax, 3	;@78328
	jmp	short @@7	;@7832B
@@4:	mov	ax, 2	;@7832D
	jmp	short @@7	;@78330
@@5:	mov	ax, si	;@78332
	inc	ax	;@78334
	inc	ax	;@78335
	jmp	short @@7	;@78336
@@6:	mov	ax, si	;@78338
	add	ax, word ptr [bp-2]	;@7833A
@@7:	pop	di	;@7833D
	pop	si	;@7833E
	mov	sp, bp	;@7833F
	pop	bp	;@78341
	dec	bp	;@78342
	ret	2	;@78343
OPERAND_SIZE:	inc	bp	;@78346
	push	bp	;@78347
	mov	bp, sp	;@78348
	push	si	;@7834A
	push	di	;@7834B
	mov	si, word ptr [bp+6]	;@7834C
	mov	ax, word ptr [bp+4]	;@7834F
	mov	dx, 13h	;@78352
	imul	dx	;@78355
	add	ax, 3FB8h	;@78357
	mov	cx, ax	;@7835A
	mov	bx, word ptr [si]	;@7835C
	dec	bx	;@7835E
	dec	bx	;@7835F
	cmp	bx, 3	;@78360
	jbe	@@1	;@78363
	jmp	@@12	;@78365
@@1:	shl	bx, 1	;@78368
	jmp	word ptr cs:[bx+830h]	;@7836A
	mov	bx, cx	;@7836F
	cmp	byte ptr [bx+7], 0	;@78371
	jne	@@2	;@78375
	mov	ax, 1	;@78377
	jmp	short @@13	;@7837A
@@2:	mov	bx, cx	;@7837C
	mov	ax, word ptr [bx+3]	;@7837E
	and	ax, 8000h	;@78381
	or	ax, 0	;@78384
	jne	@@3	;@78387
	mov	ax, 2	;@78389
	jmp	short @@13	;@7838C
@@3:	cmp	word ptr [si+5], 7Fh	;@7838E
	jg	@@4	;@78392
	cmp	word ptr [si+5], -80h	;@78394
	jge	@@5	;@78398
@@4:	mov	ax, 2	;@7839A
	jmp	short @@13	;@7839D
@@5:	mov	ax, 1	;@7839F
	jmp	short @@13	;@783A2
	mov	ax, 2	;@783A4
	jmp	short @@13	;@783A7
	xor	di, di	;@783A9
	cmp	byte ptr [si+2], 0FFh	;@783AB
	je	@@6	;@783AF
	inc	di	;@783B1
@@6:	cmp	word ptr [si+7], 0	;@783B2
	je	@@7	;@783B6
	inc	di	;@783B8
	inc	di	;@783B9
	jmp	short @@11	;@783BA
@@7:	cmp	byte ptr [si+4], 0FFh	;@783BC
	jne	@@8	;@783C0
	cmp	byte ptr [si+3], 0FFh	;@783C2
	jne	@@8	;@783C6
	inc	di	;@783C8
	inc	di	;@783C9
	jmp	short @@11	;@783CA
@@8:	cmp	word ptr [si+5], -80h	;@783CC
	jl	@@9	;@783D0
	cmp	word ptr [si+5], 7Fh	;@783D2
	jle	@@10	;@783D6
@@9:	inc	di	;@783D8
	inc	di	;@783D9
	jmp	short @@11	;@783DA
@@10:	cmp	word ptr [si+5], 0	;@783DC
	je	@@11	;@783E0
	inc	di	;@783E2
@@11:	mov	ax, di	;@783E3
	jmp	short @@13	;@783E5
@@12:	xor	ax, ax	;@783E7
@@13:	pop	di	;@783E9
	pop	si	;@783EA
	pop	bp	;@783EB
	dec	bp	;@783EC
	ret	4	;@783ED
	db	0E4h, 7, 0E4h, 7, 0AFh, 7, 0E9h, 7	;@783F0
	push	bp	;@783F8
	mov	bp, sp	;@783F9
	sub	sp, 4	;@783FB
	push	si	;@783FE
	push	di	;@783FF
	mov	si, word ptr [bp+6]	;@78400
	push	si	;@78403
	call	INSTRUCTION_SIZE	;@78404
	cwd	;@78407
	mov	bx, word ptr ds:[8ABEh]	;@78408
	mov	es, word ptr ds:[8AB0h]	;@7840C
	add	word ptr es:[bx+0Ch], ax	;@78410
	adc	word ptr es:[bx+0Eh], dx	;@78414
	mov	ax, si	;@78418
	mov	dx, 13h	;@7841A
	imul	dx	;@7841D
	add	ax, 3FB8h	;@7841F
	mov	di, ax	;@78422
	mov	ax, 9	;@78424
	push	ax	;@78427
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@78428
	cmp	si, 78h	;@7842D
	jne	@@17	;@78430
	mov	ax, word ptr ds:[8D4Bh]	;@78432
	mov	word ptr [bp-4], ax	;@78435
	cmp	byte ptr ds:[170Fh], 0	;@78438
	je	@@16	;@7843D
	cmp	word ptr [bp-4], 0	;@7843F
	jne	@@14	;@78443
	jmp	@@21	;@78445
@@14:	push	word ptr [bp-4]	;@78448
	call	dword ptr ds:[836Ch]	;@7844B
	cmp	ax, 2	;@7844F
	jne	@@15	;@78452
	jmp	@@21	;@78454
@@15:	push	word ptr [bp-4]	;@78457
	call	dword ptr ds:[8350h]	;@7845A
	cmp	ax, word ptr ds:[88F2h]	;@7845E
	je	@@16	;@78462
	jmp	@@21	;@78464
@@16:	push	ds	;@78467
	mov	ax, 58ACh	;@78468
	push	ax	;@7846B
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@7846C
	mov	ax, 8D44h	;@78471
	push	ax	;@78474
	mov	ax, 12h	;@78475
	push	ax	;@78478
	jmp	@@52	;@78479
@@17:	cmp	si, 0A1h	;@7847C
	jne	@@18	;@78480
	test	word ptr ds:[890Fh], 1	;@78482
	jne	@@18	;@78488
	push	ds	;@7848A
	mov	ax, 58BCh	;@7848B
	jmp	@@54	;@7848E
@@18:	cmp	si, 0C8h	;@78491
	jl	@@19	;@78495
	cmp	si, 0CAh	;@78497
	jg	@@19	;@7849B
	push	ds	;@7849D
	push	word ptr [di]	;@7849E
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@784A0
	mov	ax, 20h	;@784A5
	push	ax	;@784A8
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@784A9
	jmp	@@55	;@784AE
@@19:	mov	ax, word ptr [di+3]	;@784B1
	and	ax, 2	;@784B4
	or	ax, 0	;@784B7
	je	@@21	;@784BA
	cmp	si, 82h	;@784BC
	jl	@@20	;@784C0
	cmp	si, 84h	;@784C2
	jg	@@20	;@784C6
	cmp	word ptr ds:[8D44h], 0	;@784C8
	jne	@@20	;@784CD
	push	ds	;@784CF
	mov	ax, 58C6h	;@784D0
	jmp	@@54	;@784D3
@@20:	cmp	word ptr ds:[8D4Dh], 1	;@784D6
	jne	@@21	;@784DB
	push	ds	;@784DD
	push	word ptr [di]	;@784DE
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@784E0
	push	ds	;@784E5
	mov	ax, 58CFh	;@784E6
	push	ax	;@784E9
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@784EA
	mov	al, byte ptr ds:[8D48h]	;@784EF
	cbw	;@784F2
	push	ax	;@784F3
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@784F4
	push	ds	;@784F9
	mov	ax, 58D5h	;@784FA
	jmp	@@54	;@784FD
@@21:	push	ds	;@78500
	push	word ptr [di]	;@78501
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78503
	mov	ax, 9	;@78508
	push	ax	;@7850B
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@7850C
	mov	bx, si	;@78511
	cmp	bx, 3Dh	;@78513
	jne	@@22	;@78516
	jmp	@@40	;@78518
@@22:	jg	@@24	;@7851B
	sub	bx, 20h	;@7851D
	cmp	bx, 1Ch	;@78520
	jbe	@@23	;@78523
	jmp	@@45	;@78525
@@23:	shl	bx, 1	;@78528
	jmp	word ptr cs:[bx+0B70h]	;@7852A
@@24:	cmp	bx, 82h	;@7852F
	jne	@@25	;@78533
	jmp	@@40	;@78535
@@25:	jg	@@35	;@78538
	cmp	bx, 76h	;@7853A
	jne	@@26	;@7853D
	jmp	@@44	;@7853F
@@26:	jg	@@33	;@78542
	cmp	bx, 42h	;@78544
	jne	@@27	;@78547
	jmp	@@43	;@78549
@@27:	jg	@@30	;@7854C
	cmp	bx, 3Fh	;@7854E
	jne	@@28	;@78551
	jmp	@@43	;@78553
@@28:	cmp	bx, 41h	;@78556
	jne	@@29	;@78559
	jmp	@@43	;@7855B
@@29:	jmp	@@45	;@7855E
@@30:	cmp	bx, 43h	;@78561
	jne	@@31	;@78564
	jmp	@@43	;@78566
@@31:	cmp	bx, 72h	;@78569
	jne	@@32	;@7856C
	jmp	@@42	;@7856E
@@32:	jmp	@@45	;@78571
@@33:	sub	bx, 77h	;@78574
	cmp	bx, 5	;@78577
	jbe	@@34	;@7857A
	jmp	@@45	;@7857C
@@34:	shl	bx, 1	;@7857F
	jmp	word ptr cs:[bx+0B64h]	;@78581
@@35:	cmp	bx, 92h	;@78586
	jne	@@36	;@7858A
	jmp	@@41	;@7858C
@@36:	jg	@@38	;@7858F
	sub	bx, 83h	;@78591
	cmp	bx, 0Ah	;@78595
	jbe	@@37	;@78598
	jmp	@@45	;@7859A
@@37:	shl	bx, 1	;@7859D
	jmp	word ptr cs:[bx+0B4Eh]	;@7859F
@@38:	sub	bx, 0A1h	;@785A4
	cmp	bx, 4	;@785A8
	jbe	@@39	;@785AB
	jmp	@@45	;@785AD
@@39:	shl	bx, 1	;@785B0
	jmp	word ptr cs:[bx+0B44h]	;@785B2
	db	83h, 3Eh, 4Dh, 8Dh, 0, 74h, 0Ch, 0FFh, 36h, 52h, 8Dh, 9Ah, 34h	;@785B7
	db	0, 0A0h, 5, 0E9h, 28h, 1, 0E9h, 25h, 1, 83h, 3Eh, 44h, 8Dh, 4
	db	74h, 9, 0FFh, 36h, 4Bh, 8Dh, 90h, 0Eh, 0E8h, 0BDh, 4, 0B8h, 44h
	db	8Dh, 50h, 33h, 0C0h, 50h, 0E9h, 8, 1, 1Eh, 0B8h, 0D1h, 58h, 50h
	db	9Ah, 52h, 0, 0C8h, 4, 0A0h, 48h, 8Dh, 98h, 50h, 9Ah, 34h, 0, 0A0h
	db	5, 1Eh, 0B8h, 0DDh, 58h, 0E9h, 0F4h, 0
@@40:	cmp	word ptr ds:[8D44h], 1	;@78602
	jne	@@45	;@78607
	push	ds	;@78609
	mov	ax, 58E1h	;@7860A
	push	ax	;@7860D
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@7860E
	mov	al, byte ptr ds:[8D48h]	;@78613
	cbw	;@78616
	push	ax	;@78617
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@78618
	push	ds	;@7861D
	mov	ax, 58DDh	;@7861E
	jmp	@@54	;@78621
@@41:	push	word ptr ds:[8D52h]	;@78624
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@78628
	push	ds	;@7862D
	mov	ax, 58EBh	;@7862E
	jmp	@@54	;@78631
@@42:	push	word ptr ds:[8D49h]	;@78634
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@78638
	jmp	@@53	;@7863D
	db	83h, 3Eh, 44h, 8Dh, 4, 75h, 0Ah, 1Eh, 0B8h, 0F0h, 58h, 50h, 9Ah	;@78640
	db	52h, 0, 0C8h, 4
@@43:	mov	ax, 8D4Dh	;@78651
	push	ax	;@78654
	push	si	;@78655
	call	L78769+1	;@78656
	push	ax	;@78659
	jmp	@@52	;@7865A
@@44:	mov	ax, 8D44h	;@7865D
	push	ax	;@78660
	mov	ax, 7	;@78661
	push	ax	;@78664
	jmp	@@52	;@78665
	db	0B8h, 44h, 8Dh, 50h, 0B8h, 15h, 0, 50h, 0EBh, 7Dh, 0B8h, 44h, 8Dh	;@78668
	db	50h, 0B8h, 12h, 0, 50h, 0EBh, 73h
@@45:	cmp	si, 5Dh	;@7867C
	jne	@@46	;@7867F
	mov	word ptr [bp-2], 7	;@78681
	jmp	short @@47	;@78686
@@46:	push	si	;@78688
	call	L78769+1	;@78689
	mov	word ptr [bp-2], ax	;@7868C
@@47:	mov	ax, si	;@7868F
	mov	dx, 13h	;@78691
	imul	dx	;@78694
	mov	bx, ax	;@78696
	cmp	byte ptr [bx+3FC1h], 1	;@78698
	jne	@@48	;@7869D
	mov	ax, 8D44h	;@7869F
	push	ax	;@786A2
	mov	ax, 1	;@786A3
	push	ax	;@786A6
	jmp	short @@49	;@786A7
@@48:	mov	ax, 8D44h	;@786A9
	push	ax	;@786AC
	push	word ptr [bp-2]	;@786AD
@@49:	call	EMIT_ASM_OPERAND	;@786B0
	cmp	word ptr ds:[8D4Dh], 0	;@786B3
	je	@@53	;@786B8
	mov	ax, 2Ch	;@786BA
	push	ax	;@786BD
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@786BE
	mov	ax, si	;@786C3
	mov	dx, 13h	;@786C5
	imul	dx	;@786C8
	mov	bx, ax	;@786CA
	cmp	byte ptr [bx+3FC2h], 7	;@786CC
	je	@@50	;@786D1
	mov	ax, si	;@786D3
	mov	dx, 13h	;@786D5
	imul	dx	;@786D8
	mov	bx, ax	;@786DA
	cmp	byte ptr [bx+3FC2h], 1	;@786DC
	jne	@@51	;@786E1
@@50:	mov	word ptr [bp-2], 1	;@786E3
@@51:	mov	ax, 8D4Dh	;@786E8
	push	ax	;@786EB
	push	word ptr [bp-2]	;@786EC
@@52:	call	EMIT_ASM_OPERAND	;@786EF
@@53:	push	ds	;@786F2
	mov	ax, 55E2h	;@786F3
@@54:	push	ax	;@786F6
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@786F7
@@55:	pop	di	;@786FC
	pop	si	;@786FD
	mov	sp, bp	;@786FE
	pop	bp	;@78700
	retf	2	;@78701
STAOV183:	db	0F7h, 9, 0F7h, 9	; test word ptr [bx+di], 9F7h	;@78704
	mov	sp, 0D0Ah	;@78708
	or	cl, byte ptr [di]	;@7870B
	or	al, byte ptr [bp+si+0Ah]	;@7870D
	inc	dx	;@78710
	or	bh, byte ptr [si-43F6h]	;@78711
	or	bh, byte ptr [si-43F6h]	;@78715
	or	bh, byte ptr [si-43F6h]	;@78719
	or	bh, byte ptr [si+270Ah]	;@7871D
	or	ah, byte ptr [bx]	;@78721
	or	dh, byte ptr [bp+si-57F6h]	;@78723
	or	bh, byte ptr [si-43F6h]	;@78727
	or	cl, byte ptr [di]	;@7872B
	or	cl, byte ptr [di]	;@7872D
	or	al, byte ptr [bp+si+0Ah]	;@7872F
	inc	dx	;@78732
	or	al, byte ptr [bp+si+0Ah]	;@78733
	mov	sp, 0BC0Ah	;@78736
	or	bh, byte ptr [si-43F6h]	;@78739
	or	bh, byte ptr [si-43F6h]	;@7873D
	or	al, byte ptr [bp+si+0Ah]	;@78741
	inc	dx	;@78744
	or	al, byte ptr [bp+si+0Ah]	;@78745
	inc	dx	;@78748
	or	al, byte ptr [bp+si+0Ah]	;@78749
	inc	dx	;@7874C
	or	bh, byte ptr [si-43F6h]	;@7874D
	or	dl, byte ptr [bx+di-7FF6h]	;@78751
	or	al, byte ptr [bp+si+0Ah]	;@78755
	inc	dx	;@78758
	or	al, byte ptr [bp+si+0Ah]	;@78759
	xchg	ax, cx	;@7875C
	or	dl, byte ptr [bx+di+420Ah]	;@7875D
	or	al, byte ptr [bp+si+0Ah]	;@78761
	inc	dx	;@78764
	or	al, byte ptr [bp+si+0Ah]	;@78765
	inc	dx	;@78768
L78769:	or	al, byte ptr [di+55h]	;@78769
	mov	bp, sp	;@7876C
	mov	ax, word ptr [bp+4]	;@7876E
	mov	dx, 13h	;@78771
	imul	dx	;@78774
	mov	bx, ax	;@78776
	mov	al, byte ptr [bx+3FC0h]	;@78778
	mov	ah, 0	;@7877C
	mov	bx, ax	;@7877E
	mov	al, byte ptr [bx+55D2h]	;@78780
	cbw	;@78784
	pop	bp	;@78785
	dec	bp	;@78786
	ret	2	;@78787
EMIT_ASM_OPERAND:	inc	bp	;@7878A
	push	bp	;@7878B
	mov	bp, sp	;@7878C
	sub	sp, 4	;@7878E
	push	si	;@78791
	push	di	;@78792
	mov	si, word ptr [bp+6]	;@78793
	xor	di, di	;@78796
	mov	bx, word ptr [si]	;@78798
	dec	bx	;@7879A
	cmp	bx, 4	;@7879B
	jbe	@@1	;@7879E
	jmp	@@30	;@787A0
@@1:	shl	bx, 1	;@787A3
	jmp	word ptr cs:[bx+0ED0h]	;@787A5
	mov	bx, word ptr [bp+4]	;@787AA
	test	byte ptr [bx+9EAh], 2	;@787AD
	je	@@2	;@787B2
	push	ds	;@787B4
	mov	ax, 58D1h	;@787B5
	push	ax	;@787B8
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@787B9
	mov	al, byte ptr [si+4]	;@787BE
	cbw	;@787C1
	push	ax	;@787C2
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@787C3
	push	ds	;@787C8
	mov	ax, 58F7h	;@787C9
	push	ax	;@787CC
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@787CD
	jmp	@@30	;@787D2
@@2:	mov	al, byte ptr [si+4]	;@787D5
	push	ax	;@787D8
	cmp	word ptr [bp+4], 2	;@787D9
	jg	@@3	;@787DD
	mov	al, 2	;@787DF
	jmp	short @@4	;@787E1
@@3:	mov	al, 6	;@787E3
@@4:	push	ax	;@787E5
	db	9Ah, 25h, 0, 70h, 3	; lcall 0x370, 0x25	;@787E6
	push	dx	;@787EB
	push	ax	;@787EC
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@787ED
	jmp	@@30	;@787F2
	cmp	word ptr [bp+4], 2	;@787F5
	jle	@@5	;@787F9
	jmp	@@29	;@787FB
@@5:	mov	ax, word ptr [si+5]	;@787FE
	and	ax, 0FFh	;@78801
	push	ax	;@78804
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@78805
	jmp	@@30	;@7880A
	push	ds	;@7880D
	mov	ax, 582Fh	;@7880E
	push	ax	;@78811
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78812
	push	word ptr [si+7]	;@78817
	nop	;@7881A
	push	cs	;@7881B
	call	@@31	;@7881C
	cmp	word ptr [si+7], 0	;@7881F
	je	@@6	;@78823
	push	word ptr [si+7]	;@78825
	call	dword ptr ds:[82DCh]	;@78828
	mov	di, 1	;@7882C
@@6:	cmp	word ptr [si+5], 0	;@7882F
	jne	@@7	;@78833
	jmp	@@30	;@78835
@@7:	or	di, di	;@78838
	je	@@8	;@7883A
	cmp	word ptr [si+5], 0	;@7883C
	je	@@8	;@78840
	mov	ax, 2Bh	;@78842
	push	ax	;@78845
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@78846
@@8:	push	word ptr [si+5]	;@7884B
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@7884E
	jmp	@@30	;@78853
	push	word ptr [si+7]	;@78856
	call	dword ptr ds:[8350h]	;@78859
	mov	word ptr [bp-2], ax	;@7885D
	push	word ptr [si+7]	;@78860
	call	dword ptr ds:[836Ch]	;@78863
	cmp	ax, 3	;@78867
	jne	@@12	;@7886A
	push	word ptr [si+7]	;@7886C
	call	dword ptr ds:[837Ch]	;@7886F
	cmp	al, 12h	;@78873
	je	@@12	;@78875
	cmp	word ptr [bp-2], -1	;@78877
	je	@@12	;@7887B
	cmp	word ptr [bp-2], 0	;@7887D
	jne	@@9	;@78881
	push	word ptr ds:[88E4h]	;@78883
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@78887
	jmp	short @@10	;@7888C
@@9:	push	word ptr [bp-2]	;@7888E
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@78891
@@10:	mov	word ptr [bp-4], ax	;@78896
	mov	bx, word ptr [bp-4]	;@78899
	mov	es, word ptr ds:[8AB0h]	;@7889C
	cmp	word ptr es:[bx+2], 0	;@788A0
	je	@@11	;@788A5
	mov	bx, word ptr es:[bx+2]	;@788A7
	push	word ptr es:[bx+4]	;@788AB
	mov	ax, 7A62h	;@788AF
	push	ax	;@788B2
	db	9Ah, 66h, 0, 0C8h, 4	; lcall 0x4c8, 0x66	;@788B3
	jmp	@@30	;@788B8
@@11:	mov	bx, word ptr [bp-4]	;@788BB
	mov	es, word ptr ds:[8AB0h]	;@788BE
	push	word ptr es:[bx+11h]	;@788C2
	mov	ax, 7A62h	;@788C6
	push	ax	;@788C9
	db	9Ah, 66h, 0, 0C8h, 4	; lcall 0x4c8, 0x66	;@788CA
	jmp	@@30	;@788CF
@@12:	push	ds	;@788D2
	mov	ax, 58F9h	;@788D3
	push	ax	;@788D6
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@788D7
	cmp	word ptr [si+7], 0	;@788DC
	jne	@@13	;@788E0
	jmp	@@30	;@788E2
@@13:	push	word ptr [si+7]	;@788E5
	call	dword ptr ds:[82DCh]	;@788E8
	jmp	@@30	;@788EC
	cmp	word ptr [bp+4], 0	;@788EF
	je	@@16	;@788F3
	mov	bx, word ptr [bp+4]	;@788F5
	dec	bx	;@788F8
	cmp	bx, 14h	;@788F9
	ja	@@14	;@788FC
	shl	bx, 1	;@788FE
	jmp	word ptr cs:[bx+0EA6h]	;@78900
	push	ds	;@78905
	mov	ax, 58FEh	;@78906
	jmp	short @@15	;@78909
	push	ds	;@7890B
	mov	ax, 5903h	;@7890C
	jmp	short @@15	;@7890F
	push	ds	;@78911
	mov	ax, 5909h	;@78912
	jmp	short @@15	;@78915
	push	ds	;@78917
	mov	ax, 590Fh	;@78918
	jmp	short @@15	;@7891B
	push	ds	;@7891D
	mov	ax, 5915h	;@7891E
	jmp	short @@15	;@78921
	push	ds	;@78923
	mov	ax, 5919h	;@78924
	jmp	short @@15	;@78927
	push	ds	;@78929
	mov	ax, 5909h	;@7892A
	jmp	short @@15	;@7892D
@@14:	push	ds	;@7892F
	mov	ax, 5904h	;@78930
@@15:	push	ax	;@78933
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78934
	push	ds	;@78939
	mov	ax, 5618h	;@7893A
	push	ax	;@7893D
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@7893E
@@16:	cmp	byte ptr [si+2], 0FFh	;@78943
	je	@@17	;@78947
	mov	al, byte ptr [si+2]	;@78949
	push	ax	;@7894C
	mov	al, 6	;@7894D
	push	ax	;@7894F
	db	9Ah, 25h, 0, 70h, 3	; lcall 0x370, 0x25	;@78950
	push	dx	;@78955
	push	ax	;@78956
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78957
	mov	ax, 3Ah	;@7895C
	push	ax	;@7895F
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@78960
	jmp	short @@18	;@78965
@@17:	push	word ptr [si+7]	;@78967
	nop	;@7896A
	push	cs	;@7896B
	call	@@31	;@7896C
@@18:	cmp	word ptr [si+7], 0	;@7896F
	je	@@19	;@78973
	push	word ptr [si+7]	;@78975
	call	dword ptr ds:[82DCh]	;@78978
	mov	di, 1	;@7897C
	jmp	short @@21	;@7897F
@@19:	cmp	byte ptr [si+4], 0FFh	;@78981
	jne	@@21	;@78985
	cmp	byte ptr [si+3], 0FFh	;@78987
	jne	@@21	;@7898B
	cmp	byte ptr [si+2], 0FFh	;@7898D
	jne	@@20	;@78991
	push	ds	;@78993
	mov	ax, 5769h	;@78994
	push	ax	;@78997
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78998
@@20:	mov	ax, 5Bh	;@7899D
	push	ax	;@789A0
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@789A1
	push	word ptr [si+5]	;@789A6
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@789A9
	mov	ax, 5Dh	;@789AE
	push	ax	;@789B1
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@789B2
	jmp	@@30	;@789B7
@@21:	cmp	byte ptr [si+4], 0FFh	;@789BA
	jne	@@22	;@789BE
	cmp	byte ptr [si+3], 0FFh	;@789C0
	je	@@28	;@789C4
@@22:	mov	ax, 5Bh	;@789C6
	push	ax	;@789C9
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@789CA
	xor	di, di	;@789CF
	cmp	byte ptr [si+4], 0FFh	;@789D1
	je	@@23	;@789D5
	mov	al, byte ptr [si+4]	;@789D7
	push	ax	;@789DA
	mov	al, 6	;@789DB
	push	ax	;@789DD
	db	9Ah, 25h, 0, 70h, 3	; lcall 0x370, 0x25	;@789DE
	push	dx	;@789E3
	push	ax	;@789E4
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@789E5
	mov	di, 1	;@789EA
@@23:	cmp	byte ptr [si+3], 0FFh	;@789ED
	je	@@25	;@789F1
	or	di, di	;@789F3
	je	@@24	;@789F5
	mov	ax, 2Bh	;@789F7
	push	ax	;@789FA
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@789FB
@@24:	mov	al, byte ptr [si+3]	;@78A00
	push	ax	;@78A03
	mov	al, 6	;@78A04
	push	ax	;@78A06
	db	9Ah, 25h, 0, 70h, 3	; lcall 0x370, 0x25	;@78A07
	push	dx	;@78A0C
	push	ax	;@78A0D
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78A0E
	mov	di, 1	;@78A13
@@25:	cmp	word ptr [si+5], 0	;@78A16
	je	@@27	;@78A1A
	or	di, di	;@78A1C
	je	@@26	;@78A1E
	cmp	word ptr [si+5], 0	;@78A20
	jle	@@26	;@78A24
	mov	ax, 2Bh	;@78A26
	push	ax	;@78A29
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@78A2A
@@26:	push	word ptr [si+5]	;@78A2F
	db	9Ah, 25h, 0, 0A0h, 5	; lcall 0x5a0, 0x25	;@78A32
@@27:	mov	ax, 5Dh	;@78A37
	push	ax	;@78A3A
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@78A3B
	jmp	short @@30	;@78A40
@@28:	cmp	word ptr [si+5], 0	;@78A42
	je	@@30	;@78A46
	or	di, di	;@78A48
	je	@@29	;@78A4A
	mov	ax, 2Bh	;@78A4C
	push	ax	;@78A4F
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@78A50
@@29:	push	word ptr [si+5]	;@78A55
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@78A58
@@30:	pop	di	;@78A5D
	pop	si	;@78A5E
	mov	sp, bp	;@78A5F
	pop	bp	;@78A61
	dec	bp	;@78A62
	ret	4	;@78A63
	db	45h, 0Dh, 45h, 0Dh, 6Fh, 0Dh, 6Fh, 0Dh, 6Fh, 0Dh, 6Fh, 0Dh, 69h	;@78A66
	db	0Dh, 6Fh, 0Dh, 51h, 0Dh, 4Bh, 0Dh, 57h, 0Dh, 6Fh, 0Dh, 6Fh, 0Dh
	db	6Fh, 0Dh, 6Fh, 0Dh, 6Fh, 0Dh, 6Fh, 0Dh, 63h, 0Dh, 6Fh, 0Dh, 6Fh
	db	0Dh, 5Dh, 0Dh
	db	0EAh, 0Bh, 4Dh, 0Ch, 96h, 0Ch, 35h, 0Ch, 2Fh, 0Dh	;@78A90
@@31:	push	bp	;@78A9A
	mov	bp, sp	;@78A9B
	push	si	;@78A9D
	push	di	;@78A9E
	mov	di, word ptr [bp+6]	;@78A9F
	or	di, di	;@78AA2
	je	@@32	;@78AA4
	push	di	;@78AA6
	call	dword ptr ds:[8350h]	;@78AA7
	push	ax	;@78AAB
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@78AAC
	mov	si, ax	;@78AB1
	or	si, si	;@78AB3
	je	@@32	;@78AB5
	mov	es, word ptr ds:[8AB0h]	;@78AB7
	cmp	word ptr es:[si+2], 0	;@78ABB
	je	@@32	;@78AC0
	mov	bx, word ptr es:[si+2]	;@78AC2
	push	word ptr es:[bx+4]	;@78AC6
	mov	ax, 7A62h	;@78ACA
	push	ax	;@78ACD
	db	9Ah, 66h, 0, 0C8h, 4	; lcall 0x4c8, 0x66	;@78ACE
	mov	ax, 3Ah	;@78AD3
	push	ax	;@78AD6
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@78AD7
@@32:	pop	di	;@78ADC
	pop	si	;@78ADD
	pop	bp	;@78ADE
	retf	2	;@78ADF
	push	bp	;@78AE2
	mov	bp, sp	;@78AE3
	push	ds	;@78AE5
	mov	ax, 57CCh	;@78AE6
	push	ax	;@78AE9
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78AEA
	mov	al, byte ptr [bp+6]	;@78AEF
	mov	ah, 0	;@78AF2
	push	ax	;@78AF4
	db	9Ah, 25h, 0, 0A0h, 5	; lcall 0x5a0, 0x25	;@78AF5
	push	ds	;@78AFA
	mov	ax, 55E2h	;@78AFB
	push	ax	;@78AFE
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78AFF
	pop	bp	;@78B04
	retf	2	;@78B05
	push	bp	;@78B08
	mov	bp, sp	;@78B09
	push	si	;@78B0B
	push	di	;@78B0C
	mov	di, word ptr [bp+0Eh]	;@78B0D
	mov	si, word ptr [bp+0Ah]	;@78B10
	cmp	word ptr [bp+8], 0	;@78B13
	jne	@@36	;@78B17
	cmp	word ptr [bp+6], 1	;@78B19
	jne	@@36	;@78B1D
	cmp	si, 1	;@78B1F
	je	@@33	;@78B22
	cmp	si, 2	;@78B24
	je	@@33	;@78B27
	cmp	si, 4	;@78B29
	je	@@33	;@78B2C
	cmp	si, 8	;@78B2E
	je	@@33	;@78B31
	cmp	si, 0Ah	;@78B33
	jne	@@36	;@78B36
@@33:	push	ds	;@78B38
	mov	ax, 591Eh	;@78B39
	push	ax	;@78B3C
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78B3D
	push	ds	;@78B42
	cmp	word ptr [bp+0Ch], 0	;@78B43
	je	@@34	;@78B47
	mov	ax, 5925h	;@78B49
	jmp	short @@35	;@78B4C
@@34:	mov	ax, 592Ah	;@78B4E
@@35:	push	ax	;@78B51
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78B52
	push	di	;@78B57
	call	dword ptr ds:[82DCh]	;@78B58
	mov	ax, 3Ah	;@78B5C
	push	ax	;@78B5F
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@78B60
	push	di	;@78B65
	call	dword ptr ds:[837Ch]	;@78B66
	mov	ah, 0	;@78B6A
	shl	ax, 1	;@78B6C
	shl	ax, 1	;@78B6E
	mov	bx, ax	;@78B70
	push	word ptr [bx+5944h]	;@78B72
	push	word ptr [bx+5942h]	;@78B76
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78B7A
	jmp	@@41	;@78B7F
@@36:	push	ds	;@78B82
	mov	ax, 5930h	;@78B83
	push	ax	;@78B86
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78B87
	push	di	;@78B8C
	call	dword ptr ds:[82DCh]	;@78B8D
	mov	ax, 2Ch	;@78B91
	push	ax	;@78B94
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@78B95
	push	ds	;@78B9A
	cmp	word ptr [bp+0Ch], 0	;@78B9B
	je	@@37	;@78B9F
	mov	ax, 5938h	;@78BA1
	jmp	short @@38	;@78BA4
@@37:	mov	ax, 593Dh	;@78BA6
@@38:	push	ax	;@78BA9
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78BAA
	push	si	;@78BAF
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@78BB0
	mov	ax, 2Ch	;@78BB5
	push	ax	;@78BB8
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@78BB9
	cmp	word ptr [bp+8], 1	;@78BBE
	jb	@@40	;@78BC2
	jne	@@39	;@78BC4
	cmp	word ptr [bp+6], 0	;@78BC6
	jb	@@40	;@78BCA
@@39:	mov	dx, word ptr [bp+8]	;@78BCC
	mov	ax, word ptr [bp+6]	;@78BCF
	mov	cl, 18h	;@78BD2
	db	9Ah, 0E3h, 3, 0, 0	; lcall 0, 0x3e3	;@78BD4
	push	ax	;@78BD9
	push	cs	;@78BDA
	call	L77BC0	;@78BDB
	push	word ptr [bp+8]	;@78BDE
	push	cs	;@78BE1
	call	L77BC0	;@78BE2
	mov	dx, word ptr [bp+8]	;@78BE5
	mov	ax, word ptr [bp+6]	;@78BE8
	mov	cl, 8	;@78BEB
	db	9Ah, 0E3h, 3, 0, 0	; lcall 0, 0x3e3	;@78BED
	push	ax	;@78BF2
	push	cs	;@78BF3
	call	L77BC0	;@78BF4
	push	word ptr [bp+6]	;@78BF7
	push	cs	;@78BFA
	call	L77BC0	;@78BFB
	mov	ax, 48h	;@78BFE
	push	ax	;@78C01
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@78C02
	jmp	short @@41	;@78C07
@@40:	push	word ptr [bp+6]	;@78C09
	db	9Ah, 34h, 0, 0A0h, 5	; lcall 0x5a0, 0x34	;@78C0C
@@41:	pop	di	;@78C11
	pop	si	;@78C12
	pop	bp	;@78C13
	retf	0Ah	;@78C14
O179	ends

G78C17	segment byte public 'CODE'
	db	0EAh, 3, 0DCh, 3, 0BDh, 3, 0ACh, 3, 0A2h, 3, 6Dh, 3, 51h, 3, 47h	;@78C17
	db	3, 3Eh, 3, 34h, 3, 2Bh, 3, 21h, 3, 0F8h, 2, 0EFh, 2, 0E5h, 2, 0BCh
	db	2, 0B3h, 2, 8Ah, 2, 82h, 2, 67h, 2, 4Fh, 2, 3Eh, 2, 22h, 2, 18h
	db	2, 0F2h, 1, 0E8h, 1, 0DDh, 1, 0D3h, 1, 0C2h, 1, 0AFh, 1, 9Eh, 1
	db	8Ah, 1, 77h, 1, 6Dh, 1, 58h, 1, 51h, 1, 42h, 1, 2Bh, 1, 19h, 1
	db	0FCh, 0, 0EBh, 0, 0D8h, 0, 0D0h, 0, 0C6h, 0, 0AFh, 0, 0A5h, 0
	db	90h, 0, 7Bh, 0, 6Ch, 0, 62h, 0, 55h, 0, 42h, 0, 26h, 0, 0D7h, 6
	db	0CBh, 6, 64h, 6, 51h, 6, 38h, 6, 1Ah, 6, 0EAh, 5, 0E0h, 5, 0D8h
	db	5, 0C6h, 5, 0BCh, 5, 94h, 5, 8Bh, 5, 81h, 5, 7Ah, 5, 6Eh, 5, 5Ch
	db	5, 52h, 5, 4Bh, 5, 3Fh, 5, 26h, 5, 1Ch, 5, 14h, 5, 0Ah, 5, 1, 5
	db	0F8h, 4, 0D5h, 4, 0CBh, 4, 0C3h, 4, 0B9h, 4, 0B0h, 4, 9Dh, 4, 8Fh
	db	4, 7Dh, 4, 75h, 4, 63h, 4, 4Fh, 4, 45h, 4, 35h, 4, 23h, 4, 0FCh
	db	0Bh, 3Ah, 0Bh, 1, 0Bh, 8Fh, 0Ah, 7Bh, 0Ah, 6Bh, 0Ah, 5Bh, 0Ah
	db	51h, 0Ah, 39h, 0Ah, 2Fh, 0Ah, 5, 0Ah, 4Fh, 9, 46h, 9, 37h, 9, 2Dh
	db	9, 23h, 9, 0ECh, 8, 0E3h, 8, 0AFh, 8, 6Bh, 8, 0FCh, 0Fh, 0F3h
	db	0Fh, 0EDh, 0Fh, 0D8h, 0Fh, 0CAh, 0Fh, 0BDh, 0Fh, 0A3h, 0Fh, 95h
	db	0Fh, 80h, 0Fh, 42h, 0Fh, 38h, 0Fh, 2Dh, 0Fh, 1Ah, 0Fh, 11h, 0Fh
	db	0EFh, 0Eh, 9Bh, 0Eh, 93h, 0Eh, 7Eh, 0Eh, 75h, 0Eh, 6Dh, 0Eh, 51h
	db	0Eh, 4Ah, 0Eh, 3Eh, 0Eh, 28h, 0Eh, 21h, 0Eh, 0Dh, 0Eh, 0F5h, 0Dh
	db	0ECh, 0Dh, 0E4h, 0Dh, 0DBh, 0Dh, 0A3h, 0Dh, 9Ah, 0Dh, 93h, 0Dh
	db	81h, 0Dh, 77h, 0Dh, 1Ah, 0Dh, 0Dh, 0Dh, 0F6h, 0Ch, 0D4h, 0Ch, 0CAh
	db	0Ch, 91h, 0Ch, 89h, 0Ch, 55h, 0Ch, 48h, 0Ch, 30h, 0Ch, 29h, 0Ch
	db	10h, 0Ch, 6, 0Ch, 4Fh, 10h, 45h, 10h, 30h, 10h, 17h, 10h, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G78C17	ends

O180	segment para public 'CODE'
	assume	cs:O180
L78D70:	push	bp	;@78D70
	mov	bp, sp	;@78D71
	sub	sp, 4	;@78D73
	push	si	;@78D76
	push	di	;@78D77
	mov	di, word ptr [bp+6]	;@78D78
	test	word ptr ds:[8AC8h], 1	;@78D7B
	jne	@@1	;@78D81
	db	9Ah, 70h, 0, 98h, 5	; lcall 0x598, 0x70	;@78D83
@@1:	cmp	word ptr ds:[88EAh], di	;@78D88
	jne	@@2	;@78D8C
	jmp	@@9	;@78D8E
@@2:	mov	word ptr ds:[5944h], 0FFFFh	;@78D91
	call	EMIT_SEGMENT_END	;@78D97
	mov	ax, word ptr ds:[88EAh]	;@78D9A
	mov	word ptr [bp-2], ax	;@78D9D
	or	di, di	;@78DA0
	jne	@@3	;@78DA2
	mov	word ptr ds:[88EAh], 0	;@78DA4
	jmp	@@10	;@78DAA
@@3:	push	di	;@78DAD
	db	9Ah, 39h, 0, 88h, 4	; lcall 0x488, 0x39	;@78DAE
	mov	di, ax	;@78DB3
	mov	si, word ptr ds:[8ABEh]	;@78DB5
	mov	es, word ptr ds:[8AB0h]	;@78DB9
	mov	ax, word ptr es:[si+19h]	;@78DBD
	and	ax, 7FFFh	;@78DC1
	mov	word ptr [bp-4], ax	;@78DC4
	cmp	word ptr [bp-4], 0	;@78DC7
	je	@@4	;@78DCB
	push	word ptr [bp-4]	;@78DCD
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@78DD0
	mov	si, ax	;@78DD5
@@4:	mov	es, word ptr ds:[8AB0h]	;@78DD7
	push	word ptr es:[si+11h]	;@78DDB
	mov	ax, 7A62h	;@78DDF
	push	ax	;@78DE2
	db	9Ah, 66h, 0, 0C8h, 4	; lcall 0x4c8, 0x66	;@78DE3
	push	ds	;@78DE8
	mov	ax, 59B4h	;@78DE9
	push	ax	;@78DEC
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78DED
	mov	es, word ptr ds:[8AB0h]	;@78DF2
	cmp	byte ptr es:[si+10h], 10h	;@78DF6
	jne	@@5	;@78DFB
	push	ds	;@78DFD
	mov	ax, 59BEh	;@78DFE
	jmp	short @@7	;@78E01
@@5:	mov	es, word ptr ds:[8AB0h]	;@78E03
	cmp	byte ptr es:[si+10h], 1	;@78E07
	jle	@@6	;@78E0C
	push	ds	;@78E0E
	mov	ax, 599Fh	;@78E0F
	jmp	short @@7	;@78E12
@@6:	push	ds	;@78E14
	mov	ax, 599Ah	;@78E15
@@7:	push	ax	;@78E18
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78E19
	push	ds	;@78E1E
	mov	ax, 59C3h	;@78E1F
	push	ax	;@78E22
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78E23
	mov	es, word ptr ds:[8AB0h]	;@78E28
	mov	bx, word ptr es:[si+0Ah]	;@78E2C
	mov	es, word ptr ds:[7A62h]	;@78E30
	cmp	byte ptr es:[bx], 0	;@78E34
	je	@@8	;@78E38
	mov	ax, 27h	;@78E3A
	push	ax	;@78E3D
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@78E3E
	mov	es, word ptr ds:[8AB0h]	;@78E43
	push	word ptr es:[si+0Ah]	;@78E47
	mov	ax, 7A62h	;@78E4B
	push	ax	;@78E4E
	db	9Ah, 66h, 0, 0C8h, 4	; lcall 0x4c8, 0x66	;@78E4F
	mov	ax, 27h	;@78E54
	push	ax	;@78E57
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@78E58
@@8:	push	ds	;@78E5D
	mov	ax, 59CCh	;@78E5E
	push	ax	;@78E61
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78E62
	mov	es, word ptr ds:[8AB0h]	;@78E67
	mov	ax, word ptr es:[si+4]	;@78E6B
	mov	word ptr ds:[5944h], ax	;@78E6F
	cmp	word ptr [bp-4], 0	;@78E72
	je	@@9	;@78E76
	mov	bx, word ptr ds:[8ABEh]	;@78E78
	push	word ptr es:[bx+11h]	;@78E7C
	mov	ax, 7A62h	;@78E80
	push	ax	;@78E83
	db	9Ah, 66h, 0, 0C8h, 4	; lcall 0x4c8, 0x66	;@78E84
	push	ds	;@78E89
	mov	ax, 59CFh	;@78E8A
	push	ax	;@78E8D
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78E8E
@@9:	mov	ax, di	;@78E93
@@10:	pop	di	;@78E95
	pop	si	;@78E96
	mov	sp, bp	;@78E97
	pop	bp	;@78E99
	retf	2	;@78E9A
RESERVE_DATA_BYTES:	push	bp	;@78E9D
	mov	bp, sp	;@78E9E
	sub	sp, 4	;@78EA0
	push	si	;@78EA3
	push	di	;@78EA4
	mov	di, word ptr [bp+6]	;@78EA5
	mov	si, word ptr ds:[8ABEh]	;@78EA8
	mov	es, word ptr ds:[8AB0h]	;@78EAC
	mov	ax, word ptr es:[si+0Eh]	;@78EB0
	mov	dx, word ptr es:[si+0Ch]	;@78EB4
	add	dx, di	;@78EB8
	adc	ax, 0	;@78EBA
	mov	word ptr [bp-2], ax	;@78EBD
	mov	word ptr [bp-4], dx	;@78EC0
	cmp	word ptr [bp-2], 1	;@78EC3
	jl	@@2	;@78EC7
	jg	@@1	;@78EC9
	cmp	word ptr [bp-4], 0	;@78ECB
	jbe	@@2	;@78ECF
@@1:	mov	es, word ptr ds:[8AB0h]	;@78ED1
	push	word ptr es:[si+11h]	;@78ED5
	mov	ax, 21h	;@78ED9
	push	ax	;@78EDC
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@78EDD
	add	sp, 4	;@78EE2
@@2:	mov	es, word ptr ds:[8AB0h]	;@78EE5
	mov	ax, word ptr [bp-2]	;@78EE9
	mov	dx, word ptr [bp-4]	;@78EEC
	mov	word ptr es:[si+0Eh], ax	;@78EEF
	mov	word ptr es:[si+0Ch], dx	;@78EF3
	push	ds	;@78EF7
	mov	ax, 59E2h	;@78EF8
	push	ax	;@78EFB
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78EFC
	push	di	;@78F01
	nop	;@78F02
	push	cs	;@78F03
	call	STAOV202	;@78F04
	push	ds	;@78F07
	mov	es, word ptr ds:[8AB0h]	;@78F08
	cmp	word ptr es:[si+6], 0	;@78F0C
	je	@@3	;@78F11
	mov	ax, 59E7h	;@78F13
	jmp	short @@4	;@78F16
@@3:	mov	ax, 59F2h	;@78F18
@@4:	push	ax	;@78F1B
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78F1C
	pop	di	;@78F21
	pop	si	;@78F22
	mov	sp, bp	;@78F23
	pop	bp	;@78F25
	retf	2	;@78F26
	push	bp	;@78F29
	mov	bp, sp	;@78F2A
	cmp	word ptr [bp+6], 2	;@78F2C
	jl	@@5	;@78F30
	mov	bx, word ptr ds:[8ABEh]	;@78F32
	mov	es, word ptr ds:[8AB0h]	;@78F36
	mov	ax, word ptr es:[bx+0Ch]	;@78F3A
	and	ax, 1	;@78F3E
	or	ax, 0	;@78F41
	je	@@5	;@78F44
	mov	ax, 1	;@78F46
	push	ax	;@78F49
	push	cs	;@78F4A
	call	RESERVE_DATA_BYTES	;@78F4B
@@5:	pop	bp	;@78F4E
	retf	2	;@78F4F
	push	bp	;@78F52
	mov	bp, sp	;@78F53
	push	si	;@78F55
	mov	si, word ptr ds:[8ABEh]	;@78F56
	mov	es, word ptr ds:[8AB0h]	;@78F5A
	cmp	word ptr es:[si+0Eh], 1	;@78F5E
	jl	@@7	;@78F63
	jne	@@6	;@78F65
	cmp	word ptr es:[si+0Ch], 0	;@78F67
	jb	@@7	;@78F6C
@@6:	mov	es, word ptr ds:[8AB0h]	;@78F6E
	push	word ptr es:[si+11h]	;@78F72
	mov	ax, 21h	;@78F76
	push	ax	;@78F79
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@78F7A
	add	sp, 4	;@78F7F
@@7:	mov	es, word ptr ds:[8AB0h]	;@78F82
	add	word ptr es:[si+0Ch], 1	;@78F86
	adc	word ptr es:[si+0Eh], 0	;@78F8B
	mov	word ptr es:[si+6], 1	;@78F90
	push	ds	;@78F96
	mov	ax, 59E2h	;@78F97
	push	ax	;@78F9A
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78F9B
	mov	al, byte ptr [bp+6]	;@78FA0
	mov	ah, 0	;@78FA3
	push	ax	;@78FA5
	nop	;@78FA6
	push	cs	;@78FA7
	call	L79353	;@78FA8
	push	ds	;@78FAB
	mov	ax, 59CCh	;@78FAC
	push	ax	;@78FAF
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78FB0
	pop	si	;@78FB5
	pop	bp	;@78FB6
	retf	2	;@78FB7
	push	bp	;@78FBA
	mov	bp, sp	;@78FBB
	push	si	;@78FBD
	push	di	;@78FBE
	mov	di, word ptr [bp+6]	;@78FBF
	push	di	;@78FC2
	db	9Ah, 34h, 0, 88h, 4	; lcall 0x488, 0x34	;@78FC3
	push	di	;@78FC8
	call	dword ptr ds:[836Ch]	;@78FC9
	cmp	ax, 1	;@78FCD
	je	@@8	;@78FD0
	push	di	;@78FD2
	call	dword ptr ds:[836Ch]	;@78FD3
	cmp	ax, 3	;@78FD7
	je	@@8	;@78FDA
	jmp	@@17	;@78FDC
@@8:	push	di	;@78FDF
	call	dword ptr ds:[837Ch]	;@78FE0
	cmp	al, 12h	;@78FE4
	je	@@9	;@78FE6
	jmp	@@14	;@78FE8
@@9:	push	ds	;@78FEB
	mov	ax, 59FDh	;@78FEC
	push	ax	;@78FEF
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@78FF0
	push	word ptr ds:[8880h]	;@78FF5
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@78FF9
	mov	si, ax	;@78FFE
	mov	es, word ptr ds:[8AB0h]	;@79000
	cmp	word ptr es:[si+19h], 0	;@79004
	jle	@@10	;@79009
	push	word ptr es:[si+19h]	;@7900B
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@7900F
	mov	si, ax	;@79014
@@10:	mov	es, word ptr ds:[8AB0h]	;@79016
	cmp	word ptr es:[si+2], 0	;@7901A
	je	@@11	;@7901F
	mov	bx, word ptr es:[si+2]	;@79021
	mov	ax, word ptr es:[bx+4]	;@79025
	jmp	short @@12	;@79029
@@11:	mov	es, word ptr ds:[8AB0h]	;@7902B
	mov	ax, word ptr es:[si+11h]	;@7902F
@@12:	push	ax	;@79033
	mov	ax, 7A62h	;@79034
	push	ax	;@79037
	db	9Ah, 66h, 0, 0C8h, 4	; lcall 0x4c8, 0x66	;@79038
	push	ds	;@7903D
	mov	ax, 59CCh	;@7903E
	push	ax	;@79041
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@79042
	push	di	;@79047
	call	dword ptr ds:[82DCh]	;@79048
	push	ds	;@7904C
	mov	ax, 5A09h	;@7904D
	push	ax	;@79050
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@79051
	push	di	;@79056
	call	dword ptr ds:[8384h]	;@79057
	push	ax	;@7905B
	call	dword ptr ds:[82F0h]	;@7905C
	test	ax, 1	;@79060
	je	@@13	;@79063
	push	ds	;@79065
	mov	ax, 59B0h	;@79066
	push	ax	;@79069
	jmp	short @@15	;@7906A
@@13:	push	ds	;@7906C
	mov	ax, 5A10h	;@7906D
	push	ax	;@79070
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@79071
	jmp	short @@16	;@79076
@@14:	push	di	;@79078
	call	dword ptr ds:[82DCh]	;@79079
	push	ds	;@7907D
	mov	ax, 5A15h	;@7907E
	push	ax	;@79081
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@79082
	push	di	;@79087
	call	dword ptr ds:[837Ch]	;@79088
	mov	ah, 0	;@7908C
	shl	ax, 1	;@7908E
	shl	ax, 1	;@79090
	mov	bx, ax	;@79092
	push	word ptr [bx+5944h]	;@79094
	push	word ptr [bx+5942h]	;@79098
@@15:	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@7909C
@@16:	push	ds	;@790A1
	mov	ax, 59CCh	;@790A2
	push	ax	;@790A5
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@790A6
@@17:	pop	di	;@790AB
	pop	si	;@790AC
	pop	bp	;@790AD
	retf	2	;@790AE
	push	bp	;@790B1
	mov	bp, sp	;@790B2
	push	word ptr ds:[88F0h]	;@790B4
	call	dword ptr ds:[82DCh]	;@790B8
	push	ds	;@790BC
	mov	ax, 5A1Dh	;@790BD
	push	ax	;@790C0
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@790C1
	pop	bp	;@790C6
	retf	;@790C7
EMIT_DW_ADDRESS:	push	bp	;@790C8
	mov	bp, sp	;@790C9
	push	si	;@790CB
	push	di	;@790CC
	mov	si, word ptr [bp+8]	;@790CD
	mov	di, word ptr [bp+6]	;@790D0
	mov	bx, word ptr ds:[8ABEh]	;@790D3
	mov	es, word ptr ds:[8AB0h]	;@790D7
	add	word ptr es:[bx+0Ch], 2	;@790DB
	adc	word ptr es:[bx+0Eh], 0	;@790E0
	cmp	word ptr es:[bx+0Eh], 1	;@790E5
	jl	@@2	;@790EA
	jg	@@1	;@790EC
	cmp	word ptr es:[bx+0Ch], 0	;@790EE
	jbe	@@2	;@790F3
@@1:	mov	bx, word ptr ds:[8ABEh]	;@790F5
	mov	es, word ptr ds:[8AB0h]	;@790F9
	push	word ptr es:[bx+11h]	;@790FD
	mov	ax, 21h	;@79101
	push	ax	;@79104
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@79105
	add	sp, 4	;@7910A
@@2:	mov	bx, word ptr ds:[8ABEh]	;@7910D
	mov	es, word ptr ds:[8AB0h]	;@79111
	mov	word ptr es:[bx+6], 1	;@79115
	push	ds	;@7911B
	mov	ax, 5A25h	;@7911C
	push	ax	;@7911F
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@79120
	push	si	;@79125
	db	9Ah, 43h, 0, 98h, 5	; lcall 0x598, 0x43	;@79126
	push	si	;@7912B
	call	dword ptr ds:[82DCh]	;@7912C
	or	di, di	;@79130
	je	@@3	;@79132
	mov	ax, 2Bh	;@79134
	push	ax	;@79137
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@79138
	push	di	;@7913D
	nop	;@7913E
	push	cs	;@7913F
	call	STAOV202	;@79140
@@3:	push	ds	;@79143
	mov	ax, 59CCh	;@79144
	push	ax	;@79147
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@79148
	pop	di	;@7914D
	pop	si	;@7914E
	pop	bp	;@7914F
	retf	4	;@79150
EMIT_DD_ADDRESS:	push	bp	;@79153
	mov	bp, sp	;@79154
	push	si	;@79156
	push	di	;@79157
	mov	si, word ptr [bp+8]	;@79158
	mov	di, word ptr [bp+6]	;@7915B
	mov	bx, word ptr ds:[8ABEh]	;@7915E
	mov	es, word ptr ds:[8AB0h]	;@79162
	add	word ptr es:[bx+0Ch], 4	;@79166
	adc	word ptr es:[bx+0Eh], 0	;@7916B
	cmp	word ptr es:[bx+0Eh], 1	;@79170
	jl	@@2	;@79175
	jg	@@1	;@79177
	cmp	word ptr es:[bx+0Ch], 0	;@79179
	jbe	@@2	;@7917E
@@1:	mov	bx, word ptr ds:[8ABEh]	;@79180
	mov	es, word ptr ds:[8AB0h]	;@79184
	push	word ptr es:[bx+11h]	;@79188
	mov	ax, 21h	;@7918C
	push	ax	;@7918F
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@79190
	add	sp, 4	;@79195
@@2:	mov	bx, word ptr ds:[8ABEh]	;@79198
	mov	es, word ptr ds:[8AB0h]	;@7919C
	mov	word ptr es:[bx+6], 1	;@791A0
	push	ds	;@791A6
	mov	ax, 5A2Ah	;@791A7
	push	ax	;@791AA
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@791AB
	push	si	;@791B0
	db	9Ah, 43h, 0, 98h, 5	; lcall 0x598, 0x43	;@791B1
	push	si	;@791B6
	call	dword ptr ds:[82DCh]	;@791B7
	or	di, di	;@791BB
	je	@@3	;@791BD
	mov	ax, 2Bh	;@791BF
	push	ax	;@791C2
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@791C3
	push	di	;@791C8
	nop	;@791C9
	push	cs	;@791CA
	call	STAOV202	;@791CB
@@3:	push	ds	;@791CE
	mov	ax, 59CCh	;@791CF
	push	ax	;@791D2
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@791D3
	pop	di	;@791D8
	pop	si	;@791D9
	pop	bp	;@791DA
	retf	4	;@791DB
	push	bp	;@791DE
	mov	bp, sp	;@791DF
	mov	ax, 40h	;@791E1
	push	ax	;@791E4
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@791E5
	push	word ptr ds:[8911h]	;@791EA
	nop	;@791EE
	push	cs	;@791EF
	call	STAOV202	;@791F0
	push	ds	;@791F3
	mov	ax, 5A2Fh	;@791F4
	push	ax	;@791F7
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@791F8
	push	word ptr [bp+6]	;@791FD
	nop	;@79200
	push	cs	;@79201
	call	STAOV202	;@79202
	push	ds	;@79205
	mov	ax, 5A32h	;@79206
	push	ax	;@79209
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@7920A
	pop	bp	;@7920F
	retf	2	;@79210
	push	bp	;@79213
	mov	bp, sp	;@79214
	push	si	;@79216
	mov	si, word ptr [bp+6]	;@79217
	mov	ax, 18h	;@7921A
	push	ax	;@7921D
	push	si	;@7921E
	mov	es, word ptr ds:[8870h]	;@7921F
	mov	ax, word ptr es:[si+1Ch]	;@79223
	and	ax, 100h	;@79227
	push	ax	;@7922A
	db	9Ah, 2Ah, 0, 0C8h, 4	; lcall 0x4c8, 0x2a	;@7922B
	db	9Ah, 20h, 0, 0C8h, 4	; lcall 0x4c8, 0x20	;@79230
	pop	si	;@79235
	pop	bp	;@79236
	retf	2	;@79237
	push	bp	;@7923A
	mov	bp, sp	;@7923B
	push	si	;@7923D
	push	di	;@7923E
	mov	si, word ptr [bp+6]	;@7923F
	push	word ptr [bp+8]	;@79242
	db	9Ah, 20h, 0, 0, 5	; lcall 0x500, 0x20	;@79245
	mov	di, ax	;@7924A
	or	di, di	;@7924C
	jne	@@4	;@7924E
	jmp	@@8	;@79250
@@4:	cmp	byte ptr ds:[1720h], 0	;@79253
	je	@@5	;@79258
	cmp	word ptr ds:[8D64h], di	;@7925A
	je	@@5	;@7925E
	push	di	;@79260
	db	9Ah, 61h, 0, 80h, 4	; lcall 0x480, 0x61	;@79261
	mov	word ptr ds:[8D64h], di	;@79266
@@5:	mov	ax, 0FFh	;@7926A
	push	ax	;@7926D
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@7926E
	mov	ax, 1	;@79273
	push	ax	;@79276
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@79277
	mov	ax, si	;@7927C
	mov	cl, 0Ch	;@7927E
	shr	ax, cl	;@79280
	and	ax, 0Fh	;@79282
	add	ax, 61h	;@79285
	push	ax	;@79288
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@79289
	mov	ax, si	;@7928E
	mov	cl, 8	;@79290
	shr	ax, cl	;@79292
	and	ax, 0Fh	;@79294
	add	ax, 61h	;@79297
	push	ax	;@7929A
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@7929B
	mov	ax, si	;@792A0
	mov	cl, 4	;@792A2
	shr	ax, cl	;@792A4
	and	ax, 0Fh	;@792A6
	add	ax, 61h	;@792A9
	push	ax	;@792AC
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@792AD
	mov	ax, si	;@792B2
	and	ax, 0Fh	;@792B4
	add	ax, 61h	;@792B7
	push	ax	;@792BA
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@792BB
	mov	ax, word ptr [bp+8]	;@792C0
	cmp	ax, word ptr ds:[88F4h]	;@792C3
	jne	@@6	;@792C7
	mov	ax, 1	;@792C9
	jmp	short @@7	;@792CC
@@6:	xor	ax, ax	;@792CE
@@7:	add	ax, 30h	;@792D0
	push	ax	;@792D3
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@792D4
@@8:	pop	di	;@792D9
	pop	si	;@792DA
	pop	bp	;@792DB
	retf	4	;@792DC
EMIT_SEGMENT_END:	inc	bp	;@792DF
	push	bp	;@792E0
	mov	bp, sp	;@792E1
	push	si	;@792E3
	cmp	word ptr ds:[8ABEh], 0	;@792E4
	je	@@2	;@792E9
	mov	bx, word ptr ds:[8ABEh]	;@792EB
	mov	es, word ptr ds:[8AB0h]	;@792EF
	push	word ptr es:[bx+11h]	;@792F3
	mov	ax, 7A62h	;@792F7
	push	ax	;@792FA
	db	9Ah, 66h, 0, 0C8h, 4	; lcall 0x4c8, 0x66	;@792FB
	push	ds	;@79300
	mov	ax, 5A40h	;@79301
	push	ax	;@79304
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@79305
	mov	bx, word ptr ds:[8ABEh]	;@7930A
	mov	es, word ptr ds:[8AB0h]	;@7930E
	cmp	word ptr es:[bx+19h], 0	;@79312
	je	@@1	;@79317
	mov	ax, word ptr es:[bx+19h]	;@79319
	and	ax, 7FFFh	;@7931D
	push	ax	;@79320
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@79321
	mov	si, ax	;@79326
	mov	es, word ptr ds:[8AB0h]	;@79328
	push	word ptr es:[si+11h]	;@7932C
	mov	ax, 7A62h	;@79330
	push	ax	;@79333
	db	9Ah, 66h, 0, 0C8h, 4	; lcall 0x4c8, 0x66	;@79334
	push	ds	;@79339
	mov	ax, 5A40h	;@7933A
	push	ax	;@7933D
	db	9Ah, 52h, 0, 0C8h, 4	; lcall 0x4c8, 0x52	;@7933E
@@1:	mov	word ptr ds:[8ABEh], 0	;@79343
	mov	word ptr ds:[5944h], 0	;@79349
@@2:	pop	si	;@7934F
	pop	bp	;@79350
	dec	bp	;@79351
	ret	;@79352
L79353:	push	bp	;@79353
	mov	bp, sp	;@79354
	push	si	;@79356
	mov	si, word ptr [bp+6]	;@79357
	or	si, si	;@7935A
	jge	@@1	;@7935C
	mov	ax, 2Dh	;@7935E
	push	ax	;@79361
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@79362
	mov	ax, si	;@79367
	neg	ax	;@79369
	mov	si, ax	;@7936B
@@1:	push	si	;@7936D
	nop	;@7936E
	push	cs	;@7936F
	call	STAOV202	;@79370
	pop	si	;@79373
	pop	bp	;@79374
	retf	2	;@79375
STAOV202:	push	bp	;@79378
	mov	bp, sp	;@79379
	push	si	;@7937B
	mov	si, word ptr [bp+6]	;@7937C
	mov	ax, si	;@7937F
	mov	bx, 0Ah	;@79381
	xor	dx, dx	;@79384
	div	bx	;@79386
	or	ax, ax	;@79388
	je	@@1	;@7938A
	mov	ax, si	;@7938C
	xor	dx, dx	;@7938E
	div	bx	;@79390
	push	ax	;@79392
	push	cs	;@79393
	call	STAOV202	;@79394
@@1:	mov	ax, si	;@79397
	mov	bx, 0Ah	;@79399
	xor	dx, dx	;@7939C
	div	bx	;@7939E
	add	dx, 30h	;@793A0
	push	dx	;@793A3
	db	9Ah, 43h, 0, 0C8h, 4	; lcall 0x4c8, 0x43	;@793A4
	pop	si	;@793A9
	pop	bp	;@793AA
	retf	2	;@793AB
O180	ends

G793AE	segment byte public 'CODE'
	db	0DBh, 3, 0CBh, 3, 0B9h, 3, 0B3h, 3, 98h, 3, 54h, 3, 39h, 3, 2Fh	;@793AE
	db	3, 15h, 3, 4, 3, 0E4h, 2, 0D5h, 2, 0CBh, 2, 0A2h, 2, 8Ch, 2, 83h
	db	2, 56h, 2, 43h, 2, 2Eh, 2, 0Dh, 2, 0AFh, 1, 8Fh, 1, 70h, 1, 21h
	db	1, 17h, 1, 0F5h, 0, 0EBh, 0, 0E2h, 0, 0D1h, 0, 0B6h, 0, 0ACh, 0
	db	80h, 0, 76h, 0, 63h, 0, 41h, 0, 16h, 0, 37h, 6, 0F5h, 5, 0D1h
	db	5, 0C7h, 5, 0B4h, 5, 98h, 5, 8Eh, 5, 67h, 5, 4Eh, 5, 40h, 5, 2Eh
	db	5, 1Ch, 5, 0Ah, 5, 1, 5, 0F4h, 4, 0D8h, 4, 0C3h, 4, 0BEh, 4, 9Dh
	db	4, 8Bh, 4, 78h, 4, 66h, 4, 56h, 4, 44h, 4, 3Eh, 4, 23h, 4, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G793AE	ends

O181	segment para public 'CODE'
	assume	cs:O181
GENERATE_ARGUMENTS_BY_WEIGHT:	inc	bp	;@79440
	push	bp	;@79441
	mov	bp, sp	;@79442
	dec	sp	;@79444
	dec	sp	;@79445
	push	si	;@79446
	push	di	;@79447
	xor	si, si	;@79448
	jmp	short @@2	;@7944A
@@1:	mov	ax, si	;@7944C
	shl	ax, 1	;@7944E
	shl	ax, 1	;@79450
	les	bx, dword ptr [bp+4]	;@79452
	add	bx, ax	;@79455
	xor	ax, ax	;@79457
	mov	word ptr es:[bx+2], ax	;@79459
	mov	dx, si	;@7945D
	shl	dx, 1	;@7945F
	shl	dx, 1	;@79461
	mov	bx, word ptr [bp+4]	;@79463
	add	bx, dx	;@79466
	mov	word ptr es:[bx], ax	;@79468
	mov	ax, si	;@7946B
	shl	ax, 1	;@7946D
	les	bx, dword ptr [bp+8]	;@7946F
	add	bx, ax	;@79472
	mov	bx, word ptr es:[bx]	;@79474
	mov	es, word ptr ds:[83A2h]	;@79477
	mov	al, byte ptr es:[bx+6]	;@7947B
	cbw	;@7947F
	cwd	;@79480
	xor	ax, dx	;@79481
	sub	ax, dx	;@79483
	mov	dx, si	;@79485
	shl	dx, 1	;@79487
	les	bx, dword ptr [bp+8]	;@79489
	add	bx, dx	;@7948C
	mov	bx, word ptr es:[bx]	;@7948E
	mov	es, word ptr ds:[83A2h]	;@79491
	mov	byte ptr es:[bx+6], al	;@79495
	inc	si	;@79499
@@2:	cmp	si, word ptr [bp+0Ch]	;@7949A
	jl	@@1	;@7949D
@@3:	mov	di, 0FFFFh	;@7949F
	xor	si, si	;@794A2
	jmp	short @@6	;@794A4
@@4:	mov	ax, si	;@794A6
	shl	ax, 1	;@794A8
	shl	ax, 1	;@794AA
	les	bx, dword ptr [bp+4]	;@794AC
	add	bx, ax	;@794AF
	cmp	word ptr es:[bx], 0	;@794B1
	jne	@@5	;@794B5
	mov	ax, si	;@794B7
	shl	ax, 1	;@794B9
	les	bx, dword ptr [bp+8]	;@794BB
	add	bx, ax	;@794BE
	mov	bx, word ptr es:[bx]	;@794C0
	mov	es, word ptr ds:[83A2h]	;@794C3
	mov	al, byte ptr es:[bx+6]	;@794C7
	cbw	;@794CB
	cmp	ax, di	;@794CC
	jle	@@5	;@794CE
	mov	ax, si	;@794D0
	shl	ax, 1	;@794D2
	les	bx, dword ptr [bp+8]	;@794D4
	add	bx, ax	;@794D7
	mov	bx, word ptr es:[bx]	;@794D9
	mov	es, word ptr ds:[83A2h]	;@794DC
	mov	al, byte ptr es:[bx+6]	;@794E0
	cbw	;@794E4
	mov	di, ax	;@794E5
	mov	word ptr [bp-2], si	;@794E7
@@5:	inc	si	;@794EA
@@6:	cmp	si, word ptr [bp+0Ch]	;@794EB
	jl	@@4	;@794EE
	or	di, di	;@794F0
	jl	@@7	;@794F2
	mov	ax, word ptr [bp-2]	;@794F4
	shl	ax, 1	;@794F7
	les	bx, dword ptr [bp+8]	;@794F9
	add	bx, ax	;@794FC
	push	word ptr es:[bx]	;@794FE
	mov	ax, 1	;@79501
	push	ax	;@79504
	db	9Ah, 34h, 0, 0A0h, 4	; lcall 0x4a0, 0x34	;@79505
	mov	bx, word ptr [bp-2]	;@7950A
	shl	bx, 1	;@7950D
	shl	bx, 1	;@7950F
	mov	es, word ptr [bp+6]	;@79511
	push	ax	;@79514
	push	dx	;@79515
	push	bx	;@79516
	mov	bx, word ptr [bp+4]	;@79517
	pop	ax	;@7951A
	add	bx, ax	;@7951B
	pop	ax	;@7951D
	mov	word ptr es:[bx+2], ax	;@7951E
	pop	ax	;@79522
	mov	word ptr es:[bx], ax	;@79523
	jmp	@@3	;@79526
@@7:	pop	di	;@79529
	pop	si	;@7952A
	mov	sp, bp	;@7952B
	pop	bp	;@7952D
	dec	bp	;@7952E
	ret	0Ah	;@7952F
GENERATE_INTRINSIC_CALL:	push	bp	;@79532
	mov	bp, sp	;@79533
	sub	sp, 32h	;@79535
	push	si	;@79538
	push	di	;@79539
	xor	ax, ax	;@7953A
	mov	word ptr [bp-16h], ax	;@7953C
	mov	word ptr [bp-18h], ax	;@7953F
	mov	bx, word ptr [bp+8]	;@79542
	mov	es, word ptr ds:[83A2h]	;@79545
	mov	bx, word ptr es:[bx+0Ah]	;@79549
	cmp	word ptr es:[bx], 1	;@7954D
	je	@@1	;@79551
	jmp	@@19	;@79553
@@1:	mov	bx, word ptr [bp+8]	;@79556
	mov	es, word ptr ds:[83A2h]	;@79559
	mov	ax, word ptr es:[bx+0Ah]	;@7955D
	mov	word ptr [bp-2], ax	;@79561
	mov	bx, word ptr [bp-2]	;@79564
	mov	ax, word ptr es:[bx+0Ah]	;@79567
	mov	word ptr [bp-10h], ax	;@7956B
	push	word ptr [bp-10h]	;@7956E
	call	dword ptr ds:[836Ch]	;@79571
	cmp	ax, 0Ah	;@79575
	je	@@2	;@79578
	jmp	@@19	;@7957A
@@2:	push	word ptr [bp-10h]	;@7957D
	call	dword ptr ds:[8334h]	;@79580
	mov	dx, 0Ah	;@79584
	imul	dx	;@79587
	add	ax, 5A48h	;@79589
	mov	word ptr [bp-12h], ds	;@7958C
	mov	word ptr [bp-14h], ax	;@7958F
	mov	bx, word ptr [bp+8]	;@79592
	mov	es, word ptr ds:[83A2h]	;@79595
	mov	si, word ptr es:[bx+0Ch]	;@79599
	les	bx, dword ptr [bp-14h]	;@7959D
	mov	al, byte ptr es:[bx+4]	;@795A0
	cbw	;@795A4
	mov	word ptr [bp-0Ch], ax	;@795A5
	mov	bx, word ptr [bp+8]	;@795A8
	mov	es, word ptr ds:[83A2h]	;@795AB
	mov	bx, word ptr es:[bx+2]	;@795AF
	shl	bx, 1	;@795B3
	shl	bx, 1	;@795B5
	mov	al, byte ptr [bx+3948h]	;@795B7
	les	bx, dword ptr [bp-14h]	;@795BB
	push	ax	;@795BE
	mov	al, byte ptr es:[bx+2]	;@795BF
	cbw	;@795C3
	shl	ax, 1	;@795C4
	shl	ax, 1	;@795C6
	mov	bx, ax	;@795C8
	pop	ax	;@795CA
	cmp	al, byte ptr [bx+3948h]	;@795CB
	je	@@3	;@795CF
	mov	ax, 3	;@795D1
	push	ax	;@795D4
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@795D5
	inc	sp	;@795DA
	inc	sp	;@795DB
	jmp	@@19	;@795DC
@@3:	or	si, si	;@795DF
	jne	@@4	;@795E1
	jmp	@@11	;@795E3
@@4:	cmp	word ptr [bp-0Ch], 0	;@795E6
	jl	@@11	;@795EA
	mov	di, word ptr [bp-0Ch]	;@795EC
	jmp	short @@8	;@795EF
@@5:	or	di, di	;@795F1
	jle	@@6	;@795F3
	mov	es, word ptr ds:[83A2h]	;@795F5
	mov	bx, word ptr es:[si+0Ch]	;@795F9
	push	bx	;@795FD
	push	es	;@795FE
	les	bx, dword ptr [bp-14h]	;@795FF
	mov	al, byte ptr es:[bx+di+5]	;@79602
	cbw	;@79606
	pop	es	;@79607
	pop	bx	;@79608
	cmp	word ptr es:[bx+2], ax	;@79609
	je	@@7	;@7960D
@@6:	mov	ax, 3	;@7960F
	push	ax	;@79612
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@79613
	inc	sp	;@79618
	inc	sp	;@79619
	jmp	@@19	;@7961A
@@7:	mov	bx, di	;@7961D
	shl	bx, 1	;@7961F
	lea	ax, [bp-0Ch]	;@79621
	add	bx, ax	;@79624
	mov	es, word ptr ds:[83A2h]	;@79626
	mov	ax, word ptr es:[si+0Ch]	;@7962A
	mov	word ptr ss:[bx], ax	;@7962E
	dec	di	;@79631
	mov	si, word ptr es:[si+0Ah]	;@79632
@@8:	mov	es, word ptr ds:[83A2h]	;@79636
	cmp	word ptr es:[si], 2Bh	;@7963A
	je	@@5	;@7963E
	cmp	di, 1	;@79640
	jne	@@9	;@79643
	push	es	;@79645
	les	bx, dword ptr [bp-14h]	;@79646
	mov	al, byte ptr es:[bx+6]	;@79649
	cbw	;@7964D
	pop	es	;@7964E
	cmp	word ptr es:[si+2], ax	;@7964F
	je	@@10	;@79653
@@9:	mov	ax, 3	;@79655
	push	ax	;@79658
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@79659
	inc	sp	;@7965E
	inc	sp	;@7965F
	jmp	@@19	;@79660
@@10:	mov	word ptr [bp-0Ah], si	;@79663
	jmp	short @@12	;@79666
@@11:	cmp	word ptr [bp-0Ch], 0	;@79668
	jle	@@12	;@7966C
	mov	ax, 3	;@7966E
	push	ax	;@79671
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@79672
	inc	sp	;@79677
	inc	sp	;@79678
	jmp	@@19	;@79679
@@12:	mov	word ptr [bp-0Eh], 0	;@7967C
	push	word ptr [bp-0Ch]	;@79681
	push	ss	;@79684
	lea	ax, [bp-0Ah]	;@79685
	push	ax	;@79688
	push	ss	;@79689
	lea	ax, [bp-32h]	;@7968A
	push	ax	;@7968D
	call	GENERATE_ARGUMENTS_BY_WEIGHT	;@7968E
	push	word ptr [bp-10h]	;@79691
	call	dword ptr ds:[8334h]	;@79694
	mov	bx, ax	;@79698
	cmp	bx, 6	;@7969A
	jbe	@@13	;@7969D
	jmp	@@16	;@7969F
@@13:	shl	bx, 1	;@796A2
	jmp	word ptr cs:[bx+4D9h]	;@796A4
	mov	ax, word ptr [bp-30h]	;@796A9
	mov	dx, word ptr [bp-32h]	;@796AC
	mov	word ptr [bp-1Ah], ax	;@796AF
	mov	word ptr [bp-1Ch], dx	;@796B2
	mov	ax, 0ACh	;@796B5
	push	ax	;@796B8
	mov	al, 0	;@796B9
	push	ax	;@796BB
	push	word ptr [bp-1Ch]	;@796BC
	xor	ax, ax	;@796BF
	push	ax	;@796C1
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@796C2
	mov	word ptr [bp-1Ch], ax	;@796C7
	mov	ax, 8	;@796CA
	push	ax	;@796CD
	mov	al, 0	;@796CE
	push	ax	;@796D0
	mov	ax, 2	;@796D1
	push	ax	;@796D4
	xor	ax, ax	;@796D5
	push	ax	;@796D7
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@796D8
	mov	word ptr [bp-1Ah], ax	;@796DD
	mov	ax, 4Fh	;@796E0
	push	ax	;@796E3
	mov	al, 0	;@796E4
	push	ax	;@796E6
	push	word ptr [bp-1Ch]	;@796E7
	push	word ptr [bp-1Ah]	;@796EA
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@796ED
	mov	word ptr [bp-1Ch], ax	;@796F2
	mov	ax, 28h	;@796F5
	push	ax	;@796F8
	mov	al, 0	;@796F9
	push	ax	;@796FB
	push	word ptr [bp-1Ch]	;@796FC
	push	word ptr [bp-1Ah]	;@796FF
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@79702
	mov	word ptr [bp-18h], ax	;@79707
	jmp	@@17	;@7970A
	mov	ax, 6Eh	;@7970D
	push	ax	;@79710
	mov	al, 0	;@79711
	push	ax	;@79713
	push	word ptr [bp-32h]	;@79714
	push	word ptr [bp-2Eh]	;@79717
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@7971A
	mov	word ptr [bp-18h], ax	;@7971F
	jmp	@@17	;@79722
	mov	ax, 70h	;@79725
	push	ax	;@79728
	mov	al, 0	;@79729
	push	ax	;@7972B
	mov	ax, 8	;@7972C
	push	ax	;@7972F
	mov	al, 0	;@79730
	push	ax	;@79732
	xor	ax, ax	;@79733
	push	ax	;@79735
	push	ax	;@79736
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@79737
	push	ax	;@7973C
	push	word ptr [bp-32h]	;@7973D
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@79740
	mov	ax, 0C2h	;@79745
	push	ax	;@79748
	xor	ax, ax	;@79749
	xor	dx, dx	;@7974B
	push	ax	;@7974D
	push	dx	;@7974E
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@7974F
	mov	word ptr [bp-18h], ax	;@79754
	jmp	@@17	;@79757
	mov	ax, 6Fh	;@7975A
	push	ax	;@7975D
	mov	al, 0	;@7975E
	push	ax	;@79760
	push	word ptr [bp-32h]	;@79761
	push	word ptr [bp-2Eh]	;@79764
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@79767
	mov	word ptr [bp-18h], ax	;@7976C
	jmp	@@17	;@7976F
	mov	ax, 71h	;@79772
	push	ax	;@79775
	mov	al, 0	;@79776
	push	ax	;@79778
	mov	ax, 8	;@79779
	push	ax	;@7977C
	mov	al, 0	;@7977D
	push	ax	;@7977F
	xor	ax, ax	;@79780
	push	ax	;@79782
	push	ax	;@79783
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@79784
	push	ax	;@79789
	push	word ptr [bp-32h]	;@7978A
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@7978D
	mov	ax, 0C2h	;@79792
	push	ax	;@79795
	xor	ax, ax	;@79796
	xor	dx, dx	;@79798
	push	ax	;@7979A
	push	dx	;@7979B
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@7979C
	mov	word ptr [bp-18h], ax	;@797A1
	jmp	@@17	;@797A4
	mov	es, word ptr ds:[83A2h]	;@797A7
	mov	bx, word ptr [bp-0Ah]	;@797AB
	cmp	word ptr es:[bx], 2	;@797AE
	jne	@@15	;@797B2
	cmp	word ptr es:[bx+0Ah], 0FFh	;@797B4
	jbe	@@14	;@797BA
	mov	ax, 3	;@797BC
	push	ax	;@797BF
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@797C0
	inc	sp	;@797C5
	inc	sp	;@797C6
	jmp	@@19	;@797C7
@@14:	mov	ax, 72h	;@797CA
	push	ax	;@797CD
	mov	bx, word ptr [bp-0Ah]	;@797CE
	mov	es, word ptr ds:[83A2h]	;@797D1
	mov	ax, word ptr es:[bx+0Ah]	;@797D5
	and	ax, 0FFh	;@797D9
	xor	dx, dx	;@797DC
	push	dx	;@797DE
	push	ax	;@797DF
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@797E0
	mov	word ptr [bp-18h], ax	;@797E5
	jmp	@@17	;@797E8
@@15:	mov	ax, word ptr [bp-30h]	;@797EB
	mov	dx, word ptr [bp-32h]	;@797EE
	mov	word ptr [bp-1Ah], ax	;@797F1
	mov	word ptr [bp-1Ch], dx	;@797F4
	mov	ax, 45h	;@797F7
	push	ax	;@797FA
	mov	al, 0	;@797FB
	push	ax	;@797FD
	push	word ptr [bp-1Ch]	;@797FE
	mov	ax, 9	;@79801
	push	ax	;@79804
	xor	ax, ax	;@79805
	mov	dx, 1	;@79807
	push	ax	;@7980A
	push	dx	;@7980B
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@7980C
	push	ax	;@79811
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@79812
	mov	word ptr [bp-1Eh], ax	;@79817
	mov	ax, 45h	;@7981A
	push	ax	;@7981D
	mov	al, 0	;@7981E
	push	ax	;@79820
	push	word ptr [bp-1Eh]	;@79821
	mov	ax, 9	;@79824
	push	ax	;@79827
	xor	ax, ax	;@79828
	mov	dx, 1	;@7982A
	push	ax	;@7982D
	push	dx	;@7982E
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@7982F
	push	ax	;@79834
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@79835
	mov	word ptr [bp-1Eh], ax	;@7983A
	mov	ax, 73h	;@7983D
	push	ax	;@79840
	mov	al, 0	;@79841
	push	ax	;@79843
	xor	ax, ax	;@79844
	push	ax	;@79846
	push	ax	;@79847
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@79848
	mov	ax, 0A6h	;@7984D
	push	ax	;@79850
	mov	al, 0	;@79851
	push	ax	;@79853
	xor	ax, ax	;@79854
	push	ax	;@79856
	push	ax	;@79857
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@79858
	mov	ax, 0Ah	;@7985D
	push	ax	;@79860
	xor	ax, ax	;@79861
	xor	dx, dx	;@79863
	push	ax	;@79865
	push	dx	;@79866
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@79867
	mov	word ptr [bp-22h], ax	;@7986C
	mov	ax, 1Bh	;@7986F
	push	ax	;@79872
	mov	al, 0	;@79873
	push	ax	;@79875
	push	word ptr [bp-1Eh]	;@79876
	push	word ptr [bp-22h]	;@79879
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@7987C
	mov	word ptr [bp-20h], ax	;@79881
	mov	ax, 16h	;@79884
	push	ax	;@79887
	mov	al, 0	;@79888
	push	ax	;@7988A
	push	word ptr [bp-1Eh]	;@7988B
	push	word ptr [bp-22h]	;@7988E
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@79891
	mov	word ptr [bp-1Eh], ax	;@79896
	mov	ax, 76h	;@79899
	push	ax	;@7989C
	mov	al, 0	;@7989D
	push	ax	;@7989F
	push	word ptr [bp-1Eh]	;@798A0
	push	word ptr [bp-20h]	;@798A3
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@798A6
	mov	word ptr [bp-18h], ax	;@798AB
	jmp	short @@17	;@798AE
	push	si	;@798B0
	call	EMIT_INLINE_ARGUMENTS	;@798B1
	mov	word ptr [bp-18h], 1	;@798B4
	jmp	short @@17	;@798B9
@@16:	mov	ax, 3	;@798BB
	push	ax	;@798BE
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@798BF
	inc	sp	;@798C4
	inc	sp	;@798C5
@@17:	cmp	word ptr [bp-0Eh], 0	;@798C6
	je	@@18	;@798CA
	mov	ax, 7Fh	;@798CC
	push	ax	;@798CF
	mov	al, 0	;@798D0
	push	ax	;@798D2
	mov	ax, 8	;@798D3
	push	ax	;@798D6
	mov	al, 0	;@798D7
	push	ax	;@798D9
	mov	ax, 0Dh	;@798DA
	push	ax	;@798DD
	xor	ax, ax	;@798DE
	push	ax	;@798E0
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@798E1
	push	ax	;@798E6
	xor	ax, ax	;@798E7
	push	ax	;@798E9
	db	9Ah, 2Ah, 0, 98h, 4	; lcall 0x498, 0x2a	;@798EA
@@18:	les	bx, dword ptr [bp-14h]	;@798EF
	cmp	byte ptr es:[bx+2], 0Fh	;@798F2
	jne	@@19	;@798F7
	mov	ax, 0C7h	;@798F9
	push	ax	;@798FC
	xor	ax, ax	;@798FD
	xor	dx, dx	;@798FF
	push	ax	;@79901
	push	dx	;@79902
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@79903
	mov	word ptr [bp-16h], ax	;@79908
@@19:	mov	dx, word ptr [bp-16h]	;@7990B
	mov	ax, word ptr [bp-18h]	;@7990E
	pop	di	;@79911
	pop	si	;@79912
	mov	sp, bp	;@79913
	pop	bp	;@79915
	retf	4	;@79916
	db	67h, 3, 69h, 2, 0CDh, 2, 0E5h, 2, 1Ah, 3, 32h, 3, 70h, 4	;@79919
EMIT_INLINE_ARGUMENTS:	inc	bp	;@79927
	push	bp	;@79928
	mov	bp, sp	;@79929
	sub	sp, 4	;@7992B
	push	si	;@7992E
	push	di	;@7992F
	mov	si, word ptr [bp+4]	;@79930
	mov	es, word ptr ds:[83A2h]	;@79933
	cmp	word ptr es:[si], 2Bh	;@79937
	jne	@@1	;@7993B
	push	word ptr es:[si+0Ah]	;@7993D
	call	EMIT_INLINE_ARGUMENTS	;@79941
	mov	es, word ptr ds:[83A2h]	;@79944
	mov	si, word ptr es:[si+0Ch]	;@79948
@@1:	mov	es, word ptr ds:[83A2h]	;@7994C
	cmp	word ptr es:[si+2], 3	;@79950
	je	@@2	;@79955
	cmp	word ptr es:[si+2], 5	;@79957
	jne	@@5	;@7995C
@@2:	mov	es, word ptr ds:[83A2h]	;@7995E
	cmp	word ptr es:[si], 2	;@79962
	jne	@@5	;@79966
	cmp	word ptr es:[si+0Ch], 0	;@79968
	jl	@@5	;@7996D
	jne	@@3	;@7996F
	cmp	word ptr es:[si+0Ah], 0	;@79971
	jb	@@5	;@79976
@@3:	mov	es, word ptr ds:[83A2h]	;@79978
	cmp	word ptr es:[si+0Ch], 0	;@7997C
	jg	@@5	;@79981
	jne	@@4	;@79983
	cmp	word ptr es:[si+0Ah], 0FFh	;@79985
	ja	@@5	;@7998B
@@4:	mov	byte ptr [bp-1], 1	;@7998D
	jmp	short @@6	;@79991
@@5:	mov	es, word ptr ds:[83A2h]	;@79993
	mov	al, byte ptr es:[si+2]	;@79997
	mov	byte ptr [bp-1], al	;@7999B
@@6:	mov	es, word ptr ds:[83A2h]	;@7999E
	mov	ax, word ptr es:[si]	;@799A2
	cmp	ax, 2	;@799A5
	jne	@@7	;@799A8
	jmp	@@14	;@799AA
@@7:	cmp	ax, 32h	;@799AD
	je	@@8	;@799B0
	jmp	@@16	;@799B2
@@8:	mov	es, word ptr ds:[83A2h]	;@799B5
	mov	di, word ptr es:[si+0Ah]	;@799B9
	cmp	word ptr es:[di], 5	;@799BD
	je	@@9	;@799C1
	cmp	word ptr es:[di], 6	;@799C3
	jne	@@12	;@799C7
@@9:	mov	es, word ptr ds:[83A2h]	;@799C9
	push	word ptr es:[di+0Ah]	;@799CD
	mov	al, byte ptr es:[di+2]	;@799D1
	push	ax	;@799D5
	mov	al, byte ptr es:[di+4]	;@799D6
	push	ax	;@799DA
	db	9Ah, 2Ah, 0, 0E0h, 4	; lcall 0x4e0, 0x2a	;@799DB
	mov	word ptr [bp-4], ax	;@799E0
	mov	bx, word ptr [bp-4]	;@799E3
	mov	es, word ptr ds:[888Ah]	;@799E6
	inc	word ptr es:[bx+11h]	;@799EA
	cmp	byte ptr es:[bx+0Dh], 6	;@799EE
	je	@@10	;@799F3
	push	word ptr ds:[8908h]	;@799F5
	mov	ax, word ptr ds:[8902h]	;@799F9
	neg	ax	;@799FC
	push	ax	;@799FE
	xor	ax, ax	;@799FF
	push	ax	;@79A01
	db	9Ah, 2Fh, 0, 0F8h, 4	; lcall 0x4f8, 0x2f	;@79A02
	jmp	short @@11	;@79A07
@@10:	cmp	word ptr ds:[8908h], 0	;@79A09
	je	@@11	;@79A0E
	mov	word ptr ds:[8906h], 2	;@79A10
	db	9Ah, 2Ah, 0, 0F8h, 4	; lcall 0x4f8, 0x2a	;@79A16
@@11:	mov	bx, word ptr [bp-4]	;@79A1B
	mov	es, word ptr ds:[888Ah]	;@79A1E
	mov	byte ptr es:[bx+0Eh], 4	;@79A22
	mov	ax, 7Ah	;@79A27
	push	ax	;@79A2A
	xor	ax, ax	;@79A2B
	push	ax	;@79A2D
	push	word ptr es:[bx+0Fh]	;@79A2E
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@79A32
	jmp	@@17	;@79A37
@@12:	mov	al, byte ptr [bp-1]	;@79A3A
	mov	ah, 0	;@79A3D
	sub	ax, 0Dh	;@79A3F
	mov	bx, ax	;@79A42
	cmp	bx, 3	;@79A44
	ja	@@13	;@79A47
	shl	bx, 1	;@79A49
	jmp	word ptr cs:[bx+735h]	;@79A4B
	mov	ax, 7Ch	;@79A50
	push	ax	;@79A53
	mov	es, word ptr ds:[83A2h]	;@79A54
	push	word ptr es:[di+0Ah]	;@79A58
	push	word ptr es:[di+0Ch]	;@79A5C
	mov	al, byte ptr es:[di+4]	;@79A60
	push	ax	;@79A64
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@79A65
	jmp	@@17	;@79A6A
	mov	ax, 7Bh	;@79A6D
	push	ax	;@79A70
	mov	es, word ptr ds:[83A2h]	;@79A71
	push	word ptr es:[di+0Ah]	;@79A75
	xor	ax, ax	;@79A79
	push	ax	;@79A7B
	mov	al, byte ptr es:[di+4]	;@79A7C
	push	ax	;@79A80
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@79A81
	jmp	@@17	;@79A86
	mov	ax, 7Ch	;@79A89
	push	ax	;@79A8C
	mov	es, word ptr ds:[83A2h]	;@79A8D
	push	word ptr es:[di+0Ah]	;@79A91
	push	word ptr es:[di+0Ch]	;@79A95
	mov	al, byte ptr es:[di+4]	;@79A99
	push	ax	;@79A9D
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@79A9E
	mov	ax, 7Bh	;@79AA3
	push	ax	;@79AA6
	mov	es, word ptr ds:[83A2h]	;@79AA7
	push	word ptr es:[di+0Ah]	;@79AAB
	xor	ax, ax	;@79AAF
	push	ax	;@79AB1
	mov	al, byte ptr es:[di+4]	;@79AB2
	push	ax	;@79AB6
	db	9Ah, 34h, 0, 98h, 4	; lcall 0x498, 0x34	;@79AB7
	jmp	@@17	;@79ABC
@@13:	mov	ax, 3	;@79ABF
	push	ax	;@79AC2
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@79AC3
	inc	sp	;@79AC8
	inc	sp	;@79AC9
	jmp	@@17	;@79ACA
@@14:	mov	al, byte ptr [bp-1]	;@79ACD
	mov	ah, 0	;@79AD0
	dec	ax	;@79AD2
	mov	bx, ax	;@79AD3
	cmp	bx, 0Fh	;@79AD5
	ja	@@15	;@79AD8
	shl	bx, 1	;@79ADA
	jmp	word ptr cs:[bx+715h]	;@79ADC
	mov	ax, 7Ah	;@79AE1
	push	ax	;@79AE4
	mov	es, word ptr ds:[83A2h]	;@79AE5
	mov	ax, word ptr es:[si+0Ah]	;@79AE9
	and	ax, 0FFh	;@79AED
	xor	dx, dx	;@79AF0
	push	dx	;@79AF2
	push	ax	;@79AF3
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@79AF4
	jmp	short @@17	;@79AF9
@@15:	mov	ax, 79h	;@79AFB
	push	ax	;@79AFE
	mov	es, word ptr ds:[83A2h]	;@79AFF
	mov	ax, word ptr es:[si+0Ah]	;@79B03
	and	ax, 0FFFFh	;@79B07
	xor	dx, dx	;@79B0A
	push	dx	;@79B0C
	push	ax	;@79B0D
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@79B0E
	jmp	short @@17	;@79B13
	mov	ax, 79h	;@79B15
	push	ax	;@79B18
	mov	es, word ptr ds:[83A2h]	;@79B19
	mov	ax, word ptr es:[si+0Ah]	;@79B1D
	and	ax, 0FFFFh	;@79B21
	xor	dx, dx	;@79B24
	push	dx	;@79B26
	push	ax	;@79B27
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@79B28
	mov	ax, 79h	;@79B2D
	push	ax	;@79B30
	mov	es, word ptr ds:[83A2h]	;@79B31
	mov	ax, word ptr es:[si+0Ch]	;@79B35
	cwd	;@79B39
	push	dx	;@79B3A
	push	ax	;@79B3B
	db	9Ah, 20h, 0, 98h, 4	; lcall 0x498, 0x20	;@79B3C
@@16:	mov	ax, 3	;@79B41
	push	ax	;@79B44
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@79B45
	inc	sp	;@79B4A
	inc	sp	;@79B4B
@@17:	pop	di	;@79B4C
	pop	si	;@79B4D
	mov	sp, bp	;@79B4E
	pop	bp	;@79B50
	dec	bp	;@79B51
	ret	2	;@79B52
	db	0A1h, 6, 0A1h, 6, 0BBh, 6, 0BBh, 6, 0BBh, 6, 0BBh, 6, 0D5h, 6	;@79B55
	db	0D5h, 6, 0BBh, 6, 0BBh, 6, 0BBh, 6, 0BBh, 6, 0BBh, 6, 0BBh, 6
	db	0D5h, 6, 0D5h, 6
	db	10h, 6, 2Dh, 6, 49h, 6, 49h, 6	;@79B75
	push	bp	;@79B7D
	mov	bp, sp	;@79B7E
	push	si	;@79B80
	mov	si, word ptr [bp+6]	;@79B81
	cmp	word ptr [bp+8], 6	;@79B84
	jne	@@19	;@79B88
	or	si, si	;@79B8A
	jne	@@18	;@79B8C
	push	ds	;@79B8E
	mov	ax, 5ADAh	;@79B8F
	push	ax	;@79B92
	mov	ax, 2Eh	;@79B93
	push	ax	;@79B96
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@79B97
	add	sp, 6	;@79B9C
@@18:	push	si	;@79B9F
	call	CHECK_EMIT_ARGUMENT_LIST	;@79BA0
@@19:	pop	si	;@79BA3
	pop	bp	;@79BA4
	retf	4	;@79BA5
CHECK_EMIT_ARGUMENT_LIST:	inc	bp	;@79BA8
	push	bp	;@79BA9
	mov	bp, sp	;@79BAA
	push	si	;@79BAC
	mov	si, word ptr [bp+4]	;@79BAD
	mov	es, word ptr ds:[83A2h]	;@79BB0
	cmp	word ptr es:[si], 2Bh	;@79BB4
	jne	@@1	;@79BB8
	push	word ptr es:[si+0Ah]	;@79BBA
	call	CHECK_EMIT_ARGUMENT_LIST	;@79BBE
	mov	es, word ptr ds:[83A2h]	;@79BC1
	mov	si, word ptr es:[si+0Ch]	;@79BC5
@@1:	mov	es, word ptr ds:[83A2h]	;@79BC9
	mov	ax, word ptr es:[si]	;@79BCD
	cmp	ax, 32h	;@79BD0
	je	@@5	;@79BD3
	jg	@@2	;@79BD5
	cmp	ax, 2	;@79BD7
	je	@@5	;@79BDA
	cmp	ax, 3	;@79BDC
	je	@@5	;@79BDF
	jmp	short @@4	;@79BE1
@@2:	cmp	ax, 35h	;@79BE3
	je	@@3	;@79BE6
	jmp	short @@4	;@79BE8
@@3:	mov	es, word ptr ds:[83A2h]	;@79BEA
	mov	si, word ptr es:[si+0Ah]	;@79BEE
	jmp	@@1	;@79BF2
@@4:	mov	ax, 19h	;@79BF4
	push	ax	;@79BF7
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@79BF8
	inc	sp	;@79BFD
	inc	sp	;@79BFE
	jmp	@@1	;@79BFF
@@5:	pop	si	;@79C01
	pop	bp	;@79C02
	dec	bp	;@79C03
	ret	2	;@79C04
O181	ends

G79C07	segment byte public 'CODE'
	db	0F8h, 3, 0F2h, 3, 0D5h, 3, 0CFh, 3, 0A3h, 3, 83h, 3, 5Fh, 3, 50h	;@79C07
	db	3, 47h, 3, 2Ah, 3, 12h, 3, 3, 3, 0FAh, 2, 0DDh, 2, 0C5h, 2, 0B0h
	db	2, 9Bh, 2, 85h, 2, 35h, 2, 1Ch, 2, 0D6h, 1, 98h, 1, 0C8h, 0, 0BBh
	db	7, 5Ah, 7, 8, 7, 0FFh, 6, 0EBh, 6, 0D1h, 6, 0B7h, 6, 86h, 6, 7Ah
	db	6, 61h, 6, 44h, 6, 28h, 6, 0F5h, 5, 0D9h, 5, 0C5h, 5, 9Eh, 5, 0C6h
	db	4, 0ADh, 4, 0A4h, 4, 82h, 4, 69h, 4, 54h, 4, 3Fh, 4, 2Ah, 4, 1Bh
	db	4, 0Bh, 4, 0, 0, 0, 0, 0, 0, 0
G79C07	ends

O182	segment para public 'CODE'
	assume	cs:O182
DECODE_ASM_SYMBOL:	push	bp	;@79C70
	mov	bp, sp	;@79C71
	push	si	;@79C73
	inc	word ptr [bp+0Ah]	;@79C74
	les	bx, dword ptr [bp+0Ah]	;@79C77
	cmp	byte ptr es:[bx], 40h	;@79C7A
	je	@@1	;@79C7E
	jmp	@@7	;@79C80
@@1:	les	bx, dword ptr [bp+6]	;@79C83
	mov	word ptr es:[bx+2], 0	;@79C86
	mov	word ptr es:[bx], 0	;@79C8C
	inc	word ptr [bp+0Ah]	;@79C91
	les	bx, dword ptr [bp+0Ah]	;@79C94
	inc	word ptr [bp+0Ah]	;@79C97
	cmp	byte ptr es:[bx], 53h	;@79C9A
	je	@@2	;@79C9E
	jmp	@@5	;@79CA0
@@2:	les	bx, dword ptr [bp+0Ah]	;@79CA3
	mov	al, byte ptr es:[bx]	;@79CA6
	cbw	;@79CA9
	add	ax, 0FF9Fh	;@79CAA
	and	ax, 0Fh	;@79CAD
	mov	cl, 0Ch	;@79CB0
	shl	ax, cl	;@79CB2
	push	ax	;@79CB4
	mov	al, byte ptr es:[bx+1]	;@79CB5
	cbw	;@79CB9
	add	ax, 0FF9Fh	;@79CBA
	and	ax, 0Fh	;@79CBD
	mov	cl, 8	;@79CC0
	shl	ax, cl	;@79CC2
	pop	dx	;@79CC4
	or	dx, ax	;@79CC5
	mov	al, byte ptr es:[bx+2]	;@79CC7
	cbw	;@79CCB
	add	ax, 0FF9Fh	;@79CCC
	and	ax, 0Fh	;@79CCF
	mov	cl, 4	;@79CD2
	shl	ax, cl	;@79CD4
	or	dx, ax	;@79CD6
	mov	al, byte ptr es:[bx+3]	;@79CD8
	cbw	;@79CDC
	add	ax, 0FF9Fh	;@79CDD
	and	ax, 0Fh	;@79CE0
	or	dx, ax	;@79CE3
	mov	si, dx	;@79CE5
	mov	ax, word ptr ds:[65DEh]	;@79CE7
	les	bx, dword ptr [bp+6]	;@79CEA
	mov	word ptr es:[bx+6], ax	;@79CED
	mov	word ptr es:[bx+4], si	;@79CF1
	push	si	;@79CF5
	call	dword ptr ds:[8334h]	;@79CF6
	les	bx, dword ptr [bp+6]	;@79CFA
	mov	word ptr es:[bx+0Ah], 0	;@79CFD
	mov	word ptr es:[bx+8], ax	;@79D03
	push	si	;@79D07
	call	dword ptr ds:[8350h]	;@79D08
	cmp	ax, word ptr ds:[8880h]	;@79D0C
	jne	@@3	;@79D10
	mov	ax, 1	;@79D12
	jmp	short @@4	;@79D15
@@3:	xor	ax, ax	;@79D17
@@4:	les	bx, dword ptr [bp+6]	;@79D19
	mov	word ptr es:[bx+0Eh], ax	;@79D1C
	jmp	short @@6	;@79D20
@@5:	les	bx, dword ptr [bp+0Ah]	;@79D22
	mov	al, byte ptr es:[bx]	;@79D25
	cbw	;@79D28
	add	ax, 0FF9Fh	;@79D29
	and	ax, 0Fh	;@79D2C
	mov	cl, 0Ch	;@79D2F
	shl	ax, cl	;@79D31
	push	ax	;@79D33
	mov	al, byte ptr es:[bx+1]	;@79D34
	cbw	;@79D38
	add	ax, 0FF9Fh	;@79D39
	and	ax, 0Fh	;@79D3C
	mov	cl, 8	;@79D3F
	shl	ax, cl	;@79D41
	pop	dx	;@79D43
	or	dx, ax	;@79D44
	mov	al, byte ptr es:[bx+2]	;@79D46
	cbw	;@79D4A
	add	ax, 0FF9Fh	;@79D4B
	and	ax, 0Fh	;@79D4E
	mov	cl, 4	;@79D51
	shl	ax, cl	;@79D53
	or	dx, ax	;@79D55
	mov	al, byte ptr es:[bx+3]	;@79D57
	cbw	;@79D5B
	add	ax, 0FF9Fh	;@79D5C
	and	ax, 0Fh	;@79D5F
	or	dx, ax	;@79D62
	mov	si, dx	;@79D64
	mov	es, word ptr ds:[888Ah]	;@79D66
	test	byte ptr es:[si+0Eh], 2	;@79D6A
	jne	@@6	;@79D6F
	les	bx, dword ptr [bp+6]	;@79D71
	mov	word ptr es:[bx+6], 0FFFFh	;@79D74
	mov	word ptr es:[bx+4], 0FFFDh	;@79D7A
	mov	es, word ptr ds:[888Ah]	;@79D80
	mov	ax, word ptr es:[si+0Fh]	;@79D84
	mov	es, word ptr [bp+8]	;@79D88
	mov	word ptr es:[bx+0Ah], 0	;@79D8B
	mov	word ptr es:[bx+8], ax	;@79D91
	mov	word ptr es:[bx+0Eh], 0	;@79D95
@@6:	les	bx, dword ptr [bp+0Ah]	;@79D9B
	mov	al, byte ptr es:[bx+4]	;@79D9E
	mov	ah, 0	;@79DA2
	add	ax, 0FF9Fh	;@79DA4
	les	bx, dword ptr [bp+6]	;@79DA7
	mov	word ptr es:[bx+0Ch], ax	;@79DAA
	jmp	short @@8	;@79DAE
@@7:	push	word ptr [bp+0Ch]	;@79DB0
	push	word ptr [bp+0Ah]	;@79DB3
	mov	ax, 5Ah	;@79DB6
	push	ax	;@79DB9
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@79DBA
	add	sp, 6	;@79DBF
	mov	ax, 5Ah	;@79DC2
	jmp	short @@9	;@79DC5
@@8:	xor	ax, ax	;@79DC7
@@9:	pop	si	;@79DC9
	pop	bp	;@79DCA
	retf	8	;@79DCB
	push	bp	;@79DCE
	mov	bp, sp	;@79DCF
	xor	ax, ax	;@79DD1
	pop	bp	;@79DD3
	retf	4	;@79DD4
	push	bp	;@79DD7
	mov	bp, sp	;@79DD8
	push	word ptr ds:[88E4h]	;@79DDA
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@79DDE
	cmp	ax, word ptr ds:[8ABEh]	;@79DE3
	jne	@@10	;@79DE7
	mov	al, byte ptr [bp+6]	;@79DE9
	push	ax	;@79DEC
	call	dword ptr ds:[89FCh]	;@79DED
	jmp	short @@11	;@79DF1
@@10:	mov	al, byte ptr [bp+6]	;@79DF3
	push	ax	;@79DF6
	db	9Ah, 20h, 0, 70h, 4	; lcall 0x470, 0x20	;@79DF7
@@11:	xor	ax, ax	;@79DFC
	pop	bp	;@79DFE
	retf	2	;@79DFF
	push	bp	;@79E02
	mov	bp, sp	;@79E03
	push	si	;@79E05
	mov	al, byte ptr [bp+0Eh]	;@79E06
	cbw	;@79E09
	mov	bx, ax	;@79E0A
	cmp	bx, 3	;@79E0C
	ja	@@12	;@79E0F
	shl	bx, 1	;@79E11
	jmp	word ptr cs:[bx+1DFh]	;@79E13
	mov	si, 3	;@79E18
	jmp	short @@12	;@79E1B
	mov	si, 1	;@79E1D
	jmp	short @@12	;@79E20
	mov	si, 1	;@79E22
	jmp	short @@12	;@79E25
	mov	si, 7	;@79E27
@@12:	push	si	;@79E2A
	push	word ptr [bp+0Ah]	;@79E2B
	db	9Ah, 2Fh, 0, 0C8h, 4	; lcall 0x4c8, 0x2f	;@79E2E
	push	word ptr [bp+6]	;@79E33
	db	9Ah, 5Ch, 0, 70h, 4	; lcall 0x470, 0x5c	;@79E36
	cmp	si, 3	;@79E3B
	jne	@@13	;@79E3E
	push	word ptr [bp+8]	;@79E40
	db	9Ah, 5Ch, 0, 70h, 4	; lcall 0x470, 0x5c	;@79E43
@@13:	xor	ax, ax	;@79E48
	pop	si	;@79E4A
	pop	bp	;@79E4B
	retf	0Ah	;@79E4C
	db	0ADh, 1, 0B2h, 1, 0A8h, 1, 0B7h, 1	;@79E4F
	push	bp	;@79E57
	mov	bp, sp	;@79E58
	xor	ax, ax	;@79E5A
	pop	bp	;@79E5C
	retf	6	;@79E5D
	push	bp	;@79E60
	mov	bp, sp	;@79E61
	mov	al, byte ptr [bp+8]	;@79E63
	cbw	;@79E66
	cmp	ax, 36h	;@79E67
	je	@@19	;@79E6A
	jg	@@14	;@79E6C
	cmp	ax, 26h	;@79E6E
	je	@@17	;@79E71
	cmp	ax, 2Eh	;@79E73
	je	@@21	;@79E76
	jmp	@@23	;@79E78
@@14:	cmp	ax, 3Eh	;@79E7B
	je	@@15	;@79E7E
	jmp	@@23	;@79E80
@@15:	cmp	byte ptr [bp+6], 0	;@79E83
	je	@@16	;@79E87
	mov	ax, 5AE4h	;@79E89
	push	ax	;@79E8C
	db	9Ah, 48h, 0, 70h, 4	; lcall 0x470, 0x48	;@79E8D
	mov	al, 9Bh	;@79E92
	push	ax	;@79E94
	db	9Ah, 20h, 0, 70h, 4	; lcall 0x470, 0x20	;@79E95
	mov	ax, 5AEBh	;@79E9A
	push	ax	;@79E9D
	db	9Ah, 48h, 0, 70h, 4	; lcall 0x470, 0x48	;@79E9E
@@16:	mov	al, 3Eh	;@79EA3
	jmp	short @@24	;@79EA5
@@17:	cmp	byte ptr [bp+6], 0	;@79EA7
	je	@@18	;@79EAB
	mov	ax, 5AF2h	;@79EAD
	push	ax	;@79EB0
	db	9Ah, 48h, 0, 70h, 4	; lcall 0x470, 0x48	;@79EB1
	mov	al, 9Bh	;@79EB6
	push	ax	;@79EB8
	db	9Ah, 20h, 0, 70h, 4	; lcall 0x470, 0x20	;@79EB9
@@18:	mov	al, 26h	;@79EBE
	jmp	short @@24	;@79EC0
@@19:	cmp	byte ptr [bp+6], 0	;@79EC2
	je	@@20	;@79EC6
	mov	ax, 5AF9h	;@79EC8
	push	ax	;@79ECB
	db	9Ah, 48h, 0, 70h, 4	; lcall 0x470, 0x48	;@79ECC
	mov	al, 9Bh	;@79ED1
	push	ax	;@79ED3
	db	9Ah, 20h, 0, 70h, 4	; lcall 0x470, 0x20	;@79ED4
	mov	ax, 5B00h	;@79ED9
	push	ax	;@79EDC
	db	9Ah, 48h, 0, 70h, 4	; lcall 0x470, 0x48	;@79EDD
@@20:	mov	al, 36h	;@79EE2
	jmp	short @@24	;@79EE4
@@21:	cmp	byte ptr [bp+6], 0	;@79EE6
	je	@@22	;@79EEA
	mov	ax, 5B07h	;@79EEC
	push	ax	;@79EEF
	db	9Ah, 48h, 0, 70h, 4	; lcall 0x470, 0x48	;@79EF0
	mov	al, 9Bh	;@79EF5
	push	ax	;@79EF7
	db	9Ah, 20h, 0, 70h, 4	; lcall 0x470, 0x20	;@79EF8
	mov	ax, 5B0Eh	;@79EFD
	push	ax	;@79F00
	db	9Ah, 48h, 0, 70h, 4	; lcall 0x470, 0x48	;@79F01
@@22:	mov	al, 2Eh	;@79F06
	jmp	short @@24	;@79F08
@@23:	cmp	byte ptr [bp+6], 0	;@79F0A
	je	@@25	;@79F0E
	mov	ax, 5B15h	;@79F10
	push	ax	;@79F13
	db	9Ah, 48h, 0, 70h, 4	; lcall 0x470, 0x48	;@79F14
	mov	al, 9Bh	;@79F19
@@24:	push	ax	;@79F1B
	db	9Ah, 20h, 0, 70h, 4	; lcall 0x470, 0x20	;@79F1C
@@25:	mov	al, byte ptr [bp+0Ah]	;@79F21
	push	ax	;@79F24
	db	9Ah, 20h, 0, 70h, 4	; lcall 0x470, 0x20	;@79F25
	xor	ax, ax	;@79F2A
	pop	bp	;@79F2C
	retf	6	;@79F2D
O182	ends
	end
