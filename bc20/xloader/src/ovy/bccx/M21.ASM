	.286p
	locals

G36D80	segment byte public 'CODE'
	db	0F9h, 3, 0C1h, 3, 0B6h, 3, 54h, 3, 4Eh, 3, 48h, 3, 3Eh, 3, 36h	;@36D80
	db	3, 2Fh, 3, 23h, 3, 0F8h, 2, 0CDh, 2, 83h, 2, 79h, 2, 6Ah, 2, 0D3h
	db	1, 0CDh, 1, 0C7h, 1, 0BDh, 1, 0ABh, 1, 97h, 1, 86h, 1, 75h, 1
	db	64h, 1, 0F9h, 0, 0EEh, 0, 9Bh, 0, 26h, 0, 16h, 6, 0F5h, 5, 0B7h
	db	5, 0A5h, 5, 77h, 5, 69h, 5, 7, 5, 0FDh, 4, 0F3h, 4, 0CFh, 4, 0B6h
	db	4, 81h, 4, 53h, 4, 39h, 4, 32h, 4, 23h, 4, 14h, 4, 0Ah, 4, 0, 0
	db	0, 0
G36D80	ends

O089	segment para public 'CODE'
	assume	cs:O089
APPEND_CHAR:	inc	bp	;@36DE0
	push	bp	;@36DE1
	mov	bp, sp	;@36DE2
	les	bx, dword ptr [bp+4]	;@36DE4
	cmp	word ptr es:[bx], 1FFh	;@36DE7
	jae	@@1	;@36DEC
	mov	ax, word ptr es:[bx]	;@36DEE
	inc	word ptr es:[bx]	;@36DF1
	add	bx, ax	;@36DF4
	mov	al, byte ptr [bp+8]	;@36DF6
	mov	byte ptr es:[bx+2], al	;@36DF9
@@1:	pop	bp	;@36DFD
	dec	bp	;@36DFE
	ret	6	;@36DFF
APPEND_TEXT:	inc	bp	;@36E02
	push	bp	;@36E03
	mov	bp, sp	;@36E04
	dec	sp	;@36E06
	dec	sp	;@36E07
	jmp	short @@2	;@36E08
@@1:	mov	al, byte ptr [bp-1]	;@36E0A
	push	ax	;@36E0D
	push	word ptr [bp+6]	;@36E0E
	push	word ptr [bp+4]	;@36E11
	call	APPEND_CHAR	;@36E14
@@2:	les	bx, dword ptr [bp+8]	;@36E17
	inc	word ptr [bp+8]	;@36E1A
	mov	al, byte ptr es:[bx]	;@36E1D
	mov	byte ptr [bp-1], al	;@36E20
	or	al, al	;@36E23
	jne	@@1	;@36E25
	mov	sp, bp	;@36E27
	pop	bp	;@36E29
	dec	bp	;@36E2A
	ret	8	;@36E2B
APPEND_SYMBOL_NAME:	inc	bp	;@36E2E
	push	bp	;@36E2F
	mov	bp, sp	;@36E30
	sub	sp, 0Ah	;@36E32
	push	si	;@36E35
	mov	si, word ptr [bp+8]	;@36E36
	or	si, si	;@36E39
	je	@@3	;@36E3B
	mov	es, word ptr ds:[662Ch]	;@36E3D
	cmp	word ptr es:[si+2], 0	;@36E41
	je	@@3	;@36E46
	mov	bx, word ptr es:[si+2]	;@36E48
	mov	es, word ptr ds:[7A4Eh]	;@36E4C
	mov	ax, word ptr es:[bx+4]	;@36E50
	mov	dx, word ptr es:[bx+2]	;@36E54
	mov	word ptr [bp-2], ax	;@36E58
	mov	word ptr [bp-4], dx	;@36E5B
	mov	bx, word ptr [bp-2]	;@36E5E
	mov	ax, word ptr [bx]	;@36E61
	mov	word ptr [bp-6], ax	;@36E63
	mov	word ptr [bp-8], dx	;@36E66
	jmp	short @@2	;@36E69
@@1:	mov	al, byte ptr [bp-9]	;@36E6B
	push	ax	;@36E6E
	push	word ptr [bp+6]	;@36E6F
	push	word ptr [bp+4]	;@36E72
	call	APPEND_CHAR	;@36E75
@@2:	les	bx, dword ptr [bp-8]	;@36E78
	inc	word ptr [bp-8]	;@36E7B
	mov	al, byte ptr es:[bx]	;@36E7E
	mov	byte ptr [bp-9], al	;@36E81
	or	al, al	;@36E84
	jne	@@1	;@36E86
@@3:	pop	si	;@36E88
	mov	sp, bp	;@36E89
	pop	bp	;@36E8B
	dec	bp	;@36E8C
	ret	6	;@36E8D
APPEND_PARAM_LIST:	inc	bp	;@36E90
	push	bp	;@36E91
	mov	bp, sp	;@36E92
	push	si	;@36E94
	push	di	;@36E95
	mov	di, word ptr [bp+0Ah]	;@36E96
	mov	al, 28h	;@36E99
	push	ax	;@36E9B
	push	word ptr [bp+6]	;@36E9C
	push	word ptr [bp+4]	;@36E9F
	call	APPEND_CHAR	;@36EA2
	mov	es, word ptr ds:[65B6h]	;@36EA5
	mov	si, word ptr es:[di+9]	;@36EA9
	cmp	byte ptr ds:[64BCh], 0	;@36EAD
	je	@@1	;@36EB2
	cmp	word ptr es:[di+3], 0	;@36EB4
	je	@@1	;@36EB9
	mov	es, word ptr ds:[6644h]	;@36EBB
	mov	si, word ptr es:[si]	;@36EBF
	cmp	byte ptr [bp+8], 0	;@36EC2
	je	@@1	;@36EC6
	mov	si, word ptr es:[si]	;@36EC8
@@1:	mov	es, word ptr ds:[65B6h]	;@36ECB
	mov	al, byte ptr es:[di+0Ch]	;@36ECF
	mov	ah, 0	;@36ED3
	test	ax, 8	;@36ED5
	jne	@@5	;@36ED8
	or	si, si	;@36EDA
	jne	@@4	;@36EDC
	mov	al, byte ptr es:[di+0Ch]	;@36EDE
	mov	ah, 0	;@36EE2
	test	ax, 4	;@36EE4
	jne	@@4	;@36EE7
	mov	al, byte ptr ds:[64BCh]	;@36EE9
	mov	ah, 0	;@36EEC
	or	ax, ax	;@36EEE
	jne	@@5	;@36EF0
	push	ds	;@36EF2
	mov	ax, 1142h	;@36EF3
	push	ax	;@36EF6
	push	word ptr [bp+6]	;@36EF7
	push	word ptr [bp+4]	;@36EFA
	call	APPEND_TEXT	;@36EFD
	jmp	short @@5	;@36F00
@@2:	mov	es, word ptr ds:[6644h]	;@36F02
	push	word ptr es:[si+2]	;@36F06
	push	word ptr [bp+6]	;@36F0A
	push	word ptr [bp+4]	;@36F0D
	call	APPEND_TYPE_SPELLING	;@36F10
	mov	es, word ptr ds:[6644h]	;@36F13
	mov	si, word ptr es:[si]	;@36F17
	or	si, si	;@36F1A
	jne	@@3	;@36F1C
	mov	es, word ptr ds:[65B6h]	;@36F1E
	test	byte ptr es:[di+0Ch], 4	;@36F22
	je	@@4	;@36F27
@@3:	mov	al, 2Ch	;@36F29
	push	ax	;@36F2B
	push	word ptr [bp+6]	;@36F2C
	push	word ptr [bp+4]	;@36F2F
	call	APPEND_CHAR	;@36F32
@@4:	or	si, si	;@36F35
	jne	@@2	;@36F37
@@5:	mov	es, word ptr ds:[65B6h]	;@36F39
	test	byte ptr es:[di+0Ch], 4	;@36F3D
	je	@@6	;@36F42
	push	ds	;@36F44
	mov	ax, 1147h	;@36F45
	push	ax	;@36F48
	push	word ptr [bp+6]	;@36F49
	push	word ptr [bp+4]	;@36F4C
	call	APPEND_TEXT	;@36F4F
@@6:	mov	al, 29h	;@36F52
	push	ax	;@36F54
	push	word ptr [bp+6]	;@36F55
	push	word ptr [bp+4]	;@36F58
	call	APPEND_CHAR	;@36F5B
	pop	di	;@36F5E
	pop	si	;@36F5F
	pop	bp	;@36F60
	dec	bp	;@36F61
	ret	8	;@36F62
APPEND_TYPE_SPELLING:	inc	bp	;@36F65
	push	bp	;@36F66
	mov	bp, sp	;@36F67
	dec	sp	;@36F69
	dec	sp	;@36F6A
	push	si	;@36F6B
	push	di	;@36F6C
	mov	si, word ptr [bp+8]	;@36F6D
	or	si, si	;@36F70
	jne	@@1	;@36F72
	mov	al, 3Fh	;@36F74
	push	ax	;@36F76
	push	word ptr [bp+6]	;@36F77
	push	word ptr [bp+4]	;@36F7A
	call	APPEND_CHAR	;@36F7D
	jmp	@@31	;@36F80
@@1:	mov	es, word ptr ds:[65B6h]	;@36F83
	mov	bx, word ptr es:[si]	;@36F87
	mov	al, byte ptr [bx+9EAh]	;@36F8A
	mov	ah, 0	;@36F8E
	test	ax, 14h	;@36F90
	jne	@@3	;@36F93
	test	byte ptr es:[si+2], 1	;@36F95
	je	@@2	;@36F9A
	push	ds	;@36F9C
	mov	ax, 114Bh	;@36F9D
	push	ax	;@36FA0
	push	word ptr [bp+6]	;@36FA1
	push	word ptr [bp+4]	;@36FA4
	call	APPEND_TEXT	;@36FA7
@@2:	mov	es, word ptr ds:[65B6h]	;@36FAA
	test	byte ptr es:[si+2], 2	;@36FAE
	je	@@3	;@36FB3
	push	ds	;@36FB5
	mov	ax, 1152h	;@36FB6
	push	ax	;@36FB9
	push	word ptr [bp+6]	;@36FBA
	push	word ptr [bp+4]	;@36FBD
	call	APPEND_TEXT	;@36FC0
@@3:	mov	es, word ptr ds:[65B6h]	;@36FC3
	mov	bx, word ptr es:[si]	;@36FC7
	sub	bx, 0Dh	;@36FCA
	cmp	bx, 8	;@36FCD
	jbe	@@4	;@36FD0
	jmp	@@30	;@36FD2
@@4:	shl	bx, 1	;@36FD5
	jmp	word ptr cs:[bx+540h]	;@36FD7
	mov	al, byte ptr ds:[64BCh]	;@36FDC
	mov	ah, 0	;@36FDF
	or	ax, ax	;@36FE1
	jne	@@5	;@36FE3
	push	ds	;@36FE5
	mov	ax, 115Ch	;@36FE6
	push	ax	;@36FE9
	push	word ptr [bp+6]	;@36FEA
	push	word ptr [bp+4]	;@36FED
	call	APPEND_TEXT	;@36FF0
@@5:	mov	es, word ptr ds:[65B6h]	;@36FF3
	mov	bx, word ptr es:[si+5]	;@36FF7
	mov	es, word ptr ds:[615Ah]	;@36FFB
	mov	bx, word ptr es:[bx+6]	;@36FFF
	mov	es, word ptr ds:[662Ch]	;@37003
	mov	al, byte ptr es:[bx+7]	;@37007
	mov	ah, 0	;@3700B
	sar	ax, 1	;@3700D
	sar	ax, 1	;@3700F
	sar	ax, 1	;@37011
	cmp	ax, 0Bh	;@37013
	jne	@@6	;@37016
	mov	es, word ptr ds:[65B6h]	;@37018
	mov	bx, word ptr es:[si+5]	;@3701C
	mov	es, word ptr ds:[615Ah]	;@37020
	push	word ptr es:[bx+6]	;@37024
	push	word ptr [bp+6]	;@37028
	push	word ptr [bp+4]	;@3702B
	call	APPEND_SYMBOL_NAME	;@3702E
	jmp	@@31	;@37031
@@6:	cmp	byte ptr ds:[64BCh], 0	;@37034
	jne	@@7	;@37039
	jmp	@@31	;@3703B
@@7:	push	ds	;@3703E
	mov	ax, 1162h	;@3703F
	push	ax	;@37042
	push	word ptr [bp+6]	;@37043
	push	word ptr [bp+4]	;@37046
	call	APPEND_TEXT	;@37049
	jmp	@@31	;@3704C
	mov	es, word ptr ds:[65B6h]	;@3704F
	mov	bx, word ptr es:[si+7]	;@37053
	cmp	word ptr es:[bx], 12h	;@37057
	je	@@8	;@3705B
	jmp	@@16	;@3705D
@@8:	mov	di, word ptr es:[si+7]	;@37060
	cmp	byte ptr ds:[64BCh], 0	;@37064
	je	@@9	;@37069
	cmp	byte ptr es:[si+0Dh], 0Bh	;@3706B
	jne	@@9	;@37070
	mov	ax, 1	;@37072
	jmp	short @@10	;@37075
@@9:	xor	ax, ax	;@37077
@@10:	mov	byte ptr [bp-1], al	;@37079
	mov	es, word ptr ds:[65B6h]	;@3707C
	push	word ptr es:[di+7]	;@37080
	push	word ptr [bp+6]	;@37084
	push	word ptr [bp+4]	;@37087
	call	APPEND_TYPE_SPELLING	;@3708A
	mov	al, 28h	;@3708D
	push	ax	;@3708F
	push	word ptr [bp+6]	;@37090
	push	word ptr [bp+4]	;@37093
	call	APPEND_CHAR	;@37096
	cmp	byte ptr [bp-1], 0	;@37099
	je	@@13	;@3709D
	push	ds	;@3709F
	mov	es, word ptr ds:[65B6h]	;@370A0
	test	byte ptr es:[di+0Ch], 1	;@370A4
	je	@@11	;@370A9
	mov	ax, 1167h	;@370AB
	jmp	short @@12	;@370AE
@@11:	mov	ax, 116Dh	;@370B0
@@12:	push	ax	;@370B3
	push	word ptr [bp+6]	;@370B4
	push	word ptr [bp+4]	;@370B7
	call	APPEND_TEXT	;@370BA
	mov	es, word ptr ds:[65B6h]	;@370BD
	push	word ptr es:[di+3]	;@370C1
	push	word ptr [bp+6]	;@370C5
	push	word ptr [bp+4]	;@370C8
	call	APPEND_TYPE_SPELLING	;@370CB
	push	ds	;@370CE
	mov	ax, 1174h	;@370CF
	push	ax	;@370D2
	jmp	short @@14	;@370D3
@@13:	push	ds	;@370D5
	mov	es, word ptr ds:[65B6h]	;@370D6
	mov	bx, word ptr es:[si]	;@370DA
	shl	bx, 1	;@370DD
	push	word ptr [bx+0BC9h]	;@370DF
@@14:	push	word ptr [bp+6]	;@370E3
	push	word ptr [bp+4]	;@370E6
	call	APPEND_TEXT	;@370E9
	mov	es, word ptr ds:[65B6h]	;@370EC
	cmp	byte ptr es:[di+0Bh], 2	;@370F0
	jne	@@15	;@370F5
	push	ds	;@370F7
	mov	ax, 1177h	;@370F8
	push	ax	;@370FB
	push	word ptr [bp+6]	;@370FC
	push	word ptr [bp+4]	;@370FF
	call	APPEND_TEXT	;@37102
@@15:	push	ds	;@37105
	mov	ax, 117Fh	;@37106
	push	ax	;@37109
	push	word ptr [bp+6]	;@3710A
	push	word ptr [bp+4]	;@3710D
	call	APPEND_TEXT	;@37110
	push	di	;@37113
	mov	al, 0	;@37114
	push	ax	;@37116
	push	word ptr [bp+6]	;@37117
	push	word ptr [bp+4]	;@3711A
	call	APPEND_PARAM_LIST	;@3711D
	jmp	@@22	;@37120
@@16:	mov	es, word ptr ds:[65B6h]	;@37123
	push	word ptr es:[si+7]	;@37127
	push	word ptr [bp+6]	;@3712B
	push	word ptr [bp+4]	;@3712E
	call	APPEND_TYPE_SPELLING	;@37131
	mov	al, 20h	;@37134
	push	ax	;@37136
	push	word ptr [bp+6]	;@37137
	push	word ptr [bp+4]	;@3713A
	call	APPEND_CHAR	;@3713D
	cmp	byte ptr ds:[64BCh], 0	;@37140
	je	@@17	;@37145
	mov	es, word ptr ds:[65B6h]	;@37147
	mov	bx, word ptr es:[si+7]	;@3714B
	cmp	word ptr es:[bx+3], 0	;@3714F
	je	@@17	;@37154
	mov	bx, word ptr es:[si+7]	;@37156
	push	word ptr es:[bx+3]	;@3715A
	push	word ptr [bp+6]	;@3715E
	push	word ptr [bp+4]	;@37161
	call	APPEND_TYPE_SPELLING	;@37164
	push	ds	;@37167
	mov	ax, 1174h	;@37168
	push	ax	;@3716B
	jmp	short @@18	;@3716C
@@17:	push	ds	;@3716E
	mov	es, word ptr ds:[65B6h]	;@3716F
	mov	bx, word ptr es:[si]	;@37173
	shl	bx, 1	;@37176
	push	word ptr [bx+0BC9h]	;@37178
@@18:	push	word ptr [bp+6]	;@3717C
	push	word ptr [bp+4]	;@3717F
	call	APPEND_TEXT	;@37182
	mov	es, word ptr ds:[65B6h]	;@37185
	cmp	word ptr es:[si], 0Dh	;@37189
	jne	@@19	;@3718D
	cmp	byte ptr es:[si+0Dh], 0	;@3718F
	je	@@19	;@37194
	cmp	byte ptr es:[si+0Dh], 4	;@37196
	jge	@@19	;@3719B
	mov	al, byte ptr es:[si+0Dh]	;@3719D
	cbw	;@371A1
	shl	ax, 1	;@371A2
	shl	ax, 1	;@371A4
	mov	bx, ax	;@371A6
	push	word ptr [bx+1118h]	;@371A8
	push	word ptr [bx+1116h]	;@371AC
	push	word ptr [bp+6]	;@371B0
	push	word ptr [bp+4]	;@371B3
	call	APPEND_TEXT	;@371B6
@@19:	mov	es, word ptr ds:[65B6h]	;@371B9
	test	byte ptr es:[si+2], 20h	;@371BD
	je	@@20	;@371C2
	mov	al, 26h	;@371C4
	jmp	short @@21	;@371C6
@@20:	mov	al, 2Ah	;@371C8
@@21:	push	ax	;@371CA
	push	word ptr [bp+6]	;@371CB
	push	word ptr [bp+4]	;@371CE
	call	APPEND_CHAR	;@371D1
@@22:	mov	es, word ptr ds:[65B6h]	;@371D4
	test	byte ptr es:[si+2], 1	;@371D8
	je	@@23	;@371DD
	push	ds	;@371DF
	mov	ax, 1182h	;@371E0
	push	ax	;@371E3
	push	word ptr [bp+6]	;@371E4
	push	word ptr [bp+4]	;@371E7
	call	APPEND_TEXT	;@371EA
@@23:	mov	es, word ptr ds:[65B6h]	;@371ED
	test	byte ptr es:[si+2], 2	;@371F1
	jne	@@24	;@371F6
	jmp	@@31	;@371F8
@@24:	push	ds	;@371FB
	mov	ax, 118Ah	;@371FC
	push	ax	;@371FF
	push	word ptr [bp+6]	;@37200
	push	word ptr [bp+4]	;@37203
	call	APPEND_TEXT	;@37206
	jmp	@@31	;@37209
	mov	es, word ptr ds:[65B6h]	;@3720C
	push	word ptr es:[si+7]	;@37210
	push	word ptr [bp+6]	;@37214
	push	word ptr [bp+4]	;@37217
	call	APPEND_TYPE_SPELLING	;@3721A
	mov	al, 5Bh	;@3721D
	push	ax	;@3721F
	push	word ptr [bp+6]	;@37220
	push	word ptr [bp+4]	;@37223
	call	APPEND_CHAR	;@37226
	mov	es, word ptr ds:[65B6h]	;@37229
	mov	al, byte ptr es:[si+2]	;@3722D
	mov	ah, 0	;@37231
	test	ax, 20h	;@37233
	jne	@@25	;@37236
	push	word ptr es:[si+0Bh]	;@37238
	push	word ptr es:[si+9]	;@3723C
	push	word ptr [bp+6]	;@37240
	push	word ptr [bp+4]	;@37243
	db	9Ah, 25h, 0, 30h, 2	; lcall 0x230, 0x25	;@37246
@@25:	mov	al, 5Dh	;@3724B
	push	ax	;@3724D
	push	word ptr [bp+6]	;@3724E
	push	word ptr [bp+4]	;@37251
	call	APPEND_CHAR	;@37254
	jmp	@@31	;@37257
	mov	al, byte ptr ds:[64BCh]	;@3725A
	mov	ah, 0	;@3725D
	or	ax, ax	;@3725F
	jne	@@26	;@37261
	push	ds	;@37263
	mov	es, word ptr ds:[65B6h]	;@37264
	mov	bx, word ptr es:[si]	;@37268
	shl	bx, 1	;@3726B
	push	word ptr [bx+0BC9h]	;@3726D
	push	word ptr [bp+6]	;@37271
	push	word ptr [bp+4]	;@37274
	call	APPEND_TEXT	;@37277
@@26:	mov	es, word ptr ds:[65B6h]	;@3727A
	mov	bx, word ptr es:[si+5]	;@3727E
	mov	es, word ptr ds:[615Ah]	;@37282
	mov	bx, word ptr es:[bx+6]	;@37286
	mov	es, word ptr ds:[662Ch]	;@3728A
	mov	al, byte ptr es:[bx+7]	;@3728E
	mov	ah, 0	;@37292
	sar	ax, 1	;@37294
	sar	ax, 1	;@37296
	sar	ax, 1	;@37298
	cmp	ax, 0Bh	;@3729A
	jne	@@27	;@3729D
	mov	es, word ptr ds:[65B6h]	;@3729F
	mov	bx, word ptr es:[si+5]	;@372A3
	mov	es, word ptr ds:[615Ah]	;@372A7
	push	word ptr es:[bx+6]	;@372AB
	push	word ptr [bp+6]	;@372AF
	push	word ptr [bp+4]	;@372B2
	call	APPEND_SYMBOL_NAME	;@372B5
	jmp	short @@31	;@372B8
@@27:	cmp	byte ptr ds:[64BCh], 0	;@372BA
	je	@@31	;@372BF
	push	ds	;@372C1
	mov	es, word ptr ds:[65B6h]	;@372C2
	cmp	word ptr es:[si], 13h	;@372C6
	jne	@@28	;@372CA
	mov	ax, 1195h	;@372CC
	jmp	short @@29	;@372CF
@@28:	mov	ax, 119Ch	;@372D1
@@29:	push	ax	;@372D4
	push	word ptr [bp+6]	;@372D5
	push	word ptr [bp+4]	;@372D8
	call	APPEND_TEXT	;@372DB
	jmp	short @@31	;@372DE
	mov	es, word ptr ds:[65B6h]	;@372E0
	push	word ptr es:[si+7]	;@372E4
	push	word ptr [bp+6]	;@372E8
	push	word ptr [bp+4]	;@372EB
	call	APPEND_TYPE_SPELLING	;@372EE
	push	si	;@372F1
	mov	al, 0	;@372F2
	push	ax	;@372F4
	push	word ptr [bp+6]	;@372F5
	push	word ptr [bp+4]	;@372F8
	call	APPEND_PARAM_LIST	;@372FB
	jmp	short @@31	;@372FE
@@30:	push	ds	;@37300
	mov	es, word ptr ds:[65B6h]	;@37301
	mov	bx, word ptr es:[si]	;@37305
	shl	bx, 1	;@37308
	push	word ptr [bx+0BC9h]	;@3730A
	push	word ptr [bp+6]	;@3730E
	push	word ptr [bp+4]	;@37311
	call	APPEND_TEXT	;@37314
@@31:	pop	di	;@37317
	pop	si	;@37318
	mov	sp, bp	;@37319
	pop	bp	;@3731B
	dec	bp	;@3731C
	ret	6	;@3731D
	db	6Fh, 2, 6Fh, 2, 6Fh, 2, 6Fh, 2, 2Ch, 4, 0, 5, 7Ah, 4, 7Ah, 4, 0FCh	;@37320
	db	1
APPEND_FUNCTION_NAME:	inc	bp	;@37332
	push	bp	;@37333
	mov	bp, sp	;@37334
	push	si	;@37336
	push	di	;@37337
	mov	si, word ptr [bp+0Eh]	;@37338
	mov	di, word ptr [bp+0Ch]	;@3733B
	les	bx, dword ptr [bp+8]	;@3733E
	mov	byte ptr es:[bx], 0	;@37341
	cmp	byte ptr ds:[64BCh], 0	;@37345
	jne	@@1	;@3734A
	jmp	@@10	;@3734C
@@1:	or	di, di	;@3734F
	jne	@@2	;@37351
	mov	es, word ptr ds:[662Ch]	;@37353
	test	byte ptr es:[si+6], 10h	;@37357
	je	@@2	;@3735C
	mov	bx, word ptr es:[si]	;@3735E
	mov	di, word ptr es:[bx+4]	;@37361
@@2:	or	di, di	;@37365
	je	@@3	;@37367
	mov	es, word ptr ds:[65B6h]	;@37369
	mov	bx, word ptr es:[di+5]	;@3736D
	mov	es, word ptr ds:[615Ah]	;@37371
	push	word ptr es:[bx+6]	;@37375
	push	word ptr [bp+6]	;@37379
	push	word ptr [bp+4]	;@3737C
	call	APPEND_SYMBOL_NAME	;@3737F
	push	ds	;@37382
	mov	ax, 1174h	;@37383
	push	ax	;@37386
	push	word ptr [bp+6]	;@37387
	push	word ptr [bp+4]	;@3738A
	call	APPEND_TEXT	;@3738D
@@3:	mov	es, word ptr ds:[662Ch]	;@37390
	mov	al, byte ptr es:[si+7]	;@37394
	mov	ah, 0	;@37398
	sar	ax, 1	;@3739A
	sar	ax, 1	;@3739C
	sar	ax, 1	;@3739E
	cmp	ax, 9	;@373A0
	je	@@4	;@373A3
	mov	bx, word ptr es:[si+4]	;@373A5
	mov	es, word ptr ds:[65B6h]	;@373A9
	cmp	word ptr es:[bx], 12h	;@373AD
	je	@@5	;@373B1
@@4:	jmp	@@10	;@373B3
@@5:	mov	es, word ptr ds:[662Ch]	;@373B6
	mov	bx, word ptr es:[si+0Fh]	;@373BA
	cmp	bx, 4	;@373BE
	jbe	@@6	;@373C1
	jmp	@@12	;@373C3
@@6:	shl	bx, 1	;@373C6
	jmp	word ptr cs:[bx+67Ah]	;@373C8
	jmp	short @@10	;@373CD
	push	ds	;@373CF
	mov	ax, 11A2h	;@373D0
	push	ax	;@373D3
	push	word ptr [bp+6]	;@373D4
	push	word ptr [bp+4]	;@373D7
	call	APPEND_TEXT	;@373DA
	jmp	short @@10	;@373DD
	push	ds	;@373DF
	mov	ax, 11A2h	;@373E0
	push	ax	;@373E3
	push	word ptr [bp+6]	;@373E4
	push	word ptr [bp+4]	;@373E7
	call	APPEND_TEXT	;@373EA
	mov	es, word ptr ds:[662Ch]	;@373ED
	mov	bx, word ptr es:[si+4]	;@373F1
	mov	es, word ptr ds:[65B6h]	;@373F5
	push	word ptr es:[bx+7]	;@373F9
	push	word ptr [bp+6]	;@373FD
	push	word ptr [bp+4]	;@37400
	call	APPEND_TYPE_SPELLING	;@37403
	jmp	short @@12	;@37406
	mov	es, word ptr ds:[65B6h]	;@37408
	mov	bx, word ptr es:[di+5]	;@3740C
	mov	es, word ptr ds:[615Ah]	;@37410
	test	word ptr es:[bx+18h], 4	;@37414
	je	@@7	;@3741A
	mov	ax, 1	;@3741C
	jmp	short @@8	;@3741F
@@7:	xor	ax, ax	;@37421
@@8:	les	bx, dword ptr [bp+8]	;@37423
	mov	byte ptr es:[bx], al	;@37426
@@9:	mov	es, word ptr ds:[65B6h]	;@37429
	mov	bx, word ptr es:[di+5]	;@3742D
	mov	es, word ptr ds:[615Ah]	;@37431
	push	word ptr es:[bx+6]	;@37435
	jmp	short @@11	;@37439
	mov	al, 7Eh	;@3743B
	push	ax	;@3743D
	push	word ptr [bp+6]	;@3743E
	push	word ptr [bp+4]	;@37441
	call	APPEND_CHAR	;@37444
	jmp	@@9	;@37447
@@10:	push	si	;@37449
@@11:	push	word ptr [bp+6]	;@3744A
	push	word ptr [bp+4]	;@3744D
	call	APPEND_SYMBOL_NAME	;@37450
@@12:	pop	di	;@37453
	pop	si	;@37454
	pop	bp	;@37455
	dec	bp	;@37456
	ret	0Ch	;@37457
	db	0EDh, 5, 0EFh, 5, 0FFh, 5, 28h, 6, 5Bh, 6	;@3745A
	push	bp	;@37464
	mov	bp, sp	;@37465
	sub	sp, 6	;@37467
	push	si	;@3746A
	push	di	;@3746B
	mov	di, word ptr [bp+8]	;@3746C
	mov	ax, word ptr ds:[616Ah]	;@3746F
	add	ax, 616Ch	;@37472
	mov	word ptr [bp-4], ds	;@37475
	mov	word ptr [bp-6], ax	;@37478
	mov	es, word ptr ds:[83A2h]	;@3747B
	mov	bx, word ptr es:[di+0Ah]	;@3747F
	cmp	word ptr es:[bx+0Eh], 0	;@37483
	je	@@13	;@37488
	mov	bx, word ptr es:[di+0Ah]	;@3748A
	mov	ax, word ptr es:[bx+0Eh]	;@3748E
	mov	word ptr [bp+6], ax	;@37492
@@13:	mov	es, word ptr ds:[83A2h]	;@37495
	mov	bx, word ptr es:[di+0Ah]	;@37499
	push	word ptr es:[bx+0Ah]	;@3749D
	push	word ptr [bp+6]	;@374A1
	push	ss	;@374A4
	lea	ax, [bp-1]	;@374A5
	push	ax	;@374A8
	push	ds	;@374A9
	mov	ax, 616Ah	;@374AA
	push	ax	;@374AD
	call	APPEND_FUNCTION_NAME	;@374AE
	mov	al, 28h	;@374B1
	push	ax	;@374B3
	push	ds	;@374B4
	mov	ax, 616Ah	;@374B5
	push	ax	;@374B8
	call	APPEND_CHAR	;@374B9
	mov	al, byte ptr ds:[64BCh]	;@374BC
	mov	ah, 0	;@374BF
	or	ax, ax	;@374C1
	je	@@14	;@374C3
	mov	es, word ptr ds:[83A2h]	;@374C5
	mov	bx, word ptr es:[di+0Ah]	;@374C9
	mov	bx, word ptr es:[bx+0Ah]	;@374CD
	mov	es, word ptr ds:[662Ch]	;@374D1
	cmp	word ptr es:[bx+0Fh], 4	;@374D5
	je	@@18	;@374DA
@@14:	mov	es, word ptr ds:[83A2h]	;@374DC
	mov	si, word ptr es:[di+0Ch]	;@374E0
	cmp	byte ptr ds:[64BCh], 0	;@374E4
	je	@@17	;@374E9
	cmp	word ptr [bp+6], 0	;@374EB
	je	@@17	;@374EF
	or	si, si	;@374F1
	je	@@15	;@374F3
	mov	si, word ptr es:[si+0Ah]	;@374F5
@@15:	cmp	byte ptr [bp-1], 0	;@374F9
	je	@@17	;@374FD
	or	si, si	;@374FF
	je	@@17	;@37501
	mov	es, word ptr ds:[83A2h]	;@37503
	mov	si, word ptr es:[si+0Ah]	;@37507
	jmp	short @@17	;@3750B
@@16:	mov	es, word ptr ds:[83A2h]	;@3750D
	mov	bx, word ptr es:[si+0Ch]	;@37511
	push	word ptr es:[bx+8]	;@37515
	push	ds	;@37519
	mov	ax, 616Ah	;@3751A
	push	ax	;@3751D
	call	APPEND_TYPE_SPELLING	;@3751E
	mov	es, word ptr ds:[83A2h]	;@37521
	mov	si, word ptr es:[si+0Ah]	;@37525
	or	si, si	;@37529
	je	@@17	;@3752B
	mov	al, 2Ch	;@3752D
	push	ax	;@3752F
	push	ds	;@37530
	mov	ax, 616Ah	;@37531
	push	ax	;@37534
	call	APPEND_CHAR	;@37535
@@17:	or	si, si	;@37538
	jne	@@16	;@3753A
@@18:	mov	al, 29h	;@3753C
	push	ax	;@3753E
	push	ds	;@3753F
	mov	ax, 616Ah	;@37540
	push	ax	;@37543
	call	APPEND_CHAR	;@37544
	mov	al, 0	;@37547
	push	ax	;@37549
	push	ds	;@3754A
	mov	ax, 616Ah	;@3754B
	push	ax	;@3754E
	call	APPEND_CHAR	;@3754F
	mov	dx, word ptr [bp-4]	;@37552
	mov	ax, word ptr [bp-6]	;@37555
	pop	di	;@37558
	pop	si	;@37559
	mov	sp, bp	;@3755A
	pop	bp	;@3755C
	retf	4	;@3755D
@@19:	push	bp	;@37560
	mov	bp, sp	;@37561
	sub	sp, 8	;@37563
	push	si	;@37566
	mov	si, word ptr [bp+6]	;@37567
	mov	ax, word ptr ds:[616Ah]	;@3756A
	add	ax, 616Ch	;@3756D
	mov	word ptr [bp-2], ds	;@37570
	mov	word ptr [bp-4], ax	;@37573
	mov	es, word ptr ds:[662Ch]	;@37576
	test	byte ptr es:[si+6], 10h	;@3757A
	je	@@20	;@3757F
	mov	bx, word ptr es:[si]	;@37581
	mov	ax, word ptr es:[bx+4]	;@37584
	jmp	short @@21	;@37588
@@20:	xor	ax, ax	;@3758A
@@21:	mov	word ptr [bp-8], ax	;@3758C
	push	si	;@3758F
	push	word ptr [bp-8]	;@37590
	push	ss	;@37593
	lea	ax, [bp-5]	;@37594
	push	ax	;@37597
	push	ds	;@37598
	mov	ax, 616Ah	;@37599
	push	ax	;@3759C
	call	APPEND_FUNCTION_NAME	;@3759D
	cmp	byte ptr ds:[64BCh], 0	;@375A0
	jne	@@22	;@375A5
	jmp	@@26	;@375A7
@@22:	mov	es, word ptr ds:[662Ch]	;@375AA
	mov	bx, word ptr es:[si+4]	;@375AE
	mov	es, word ptr ds:[65B6h]	;@375B2
	cmp	word ptr es:[bx], 12h	;@375B6
	jne	@@26	;@375BA
	mov	es, word ptr ds:[662Ch]	;@375BC
	cmp	word ptr es:[si+0Fh], 4	;@375C0
	jne	@@23	;@375C5
	push	ds	;@375C7
	mov	ax, 11ACh	;@375C8
	push	ax	;@375CB
	push	ds	;@375CC
	mov	ax, 616Ah	;@375CD
	push	ax	;@375D0
	call	APPEND_TEXT	;@375D1
	jmp	short @@24	;@375D4
@@23:	mov	es, word ptr ds:[662Ch]	;@375D6
	push	word ptr es:[si+4]	;@375DA
	mov	al, byte ptr [bp-5]	;@375DE
	push	ax	;@375E1
	push	ds	;@375E2
	mov	ax, 616Ah	;@375E3
	push	ax	;@375E6
	call	APPEND_PARAM_LIST	;@375E7
@@24:	mov	es, word ptr ds:[662Ch]	;@375EA
	mov	bx, word ptr es:[si+4]	;@375EE
	mov	es, word ptr ds:[65B6h]	;@375F2
	test	byte ptr es:[bx+2], 1	;@375F6
	je	@@25	;@375FB
	push	ds	;@375FD
	mov	ax, 11AFh	;@375FE
	push	ax	;@37601
	push	ds	;@37602
	mov	ax, 616Ah	;@37603
	push	ax	;@37606
	call	APPEND_TEXT	;@37607
@@25:	mov	es, word ptr ds:[662Ch]	;@3760A
	mov	bx, word ptr es:[si+4]	;@3760E
	mov	es, word ptr ds:[65B6h]	;@37612
	test	byte ptr es:[bx+2], 2	;@37616
	je	@@26	;@3761B
	push	ds	;@3761D
	mov	ax, 11B6h	;@3761E
	push	ax	;@37621
	push	ds	;@37622
	mov	ax, 616Ah	;@37623
	push	ax	;@37626
	call	APPEND_TEXT	;@37627
@@26:	mov	al, 0	;@3762A
	push	ax	;@3762C
	push	ds	;@3762D
	mov	ax, 616Ah	;@3762E
	push	ax	;@37631
	call	APPEND_CHAR	;@37632
	mov	dx, word ptr [bp-2]	;@37635
	mov	ax, word ptr [bp-4]	;@37638
	pop	si	;@3763B
	mov	sp, bp	;@3763C
	pop	bp	;@3763E
	retf	2	;@3763F
	push	bp	;@37642
	mov	bp, sp	;@37643
	sub	sp, 0Eh	;@37645
	push	si	;@37648
	push	di	;@37649
	mov	si, word ptr [bp+6]	;@3764A
	mov	ax, word ptr ds:[616Ah]	;@3764D
	add	ax, 616Ch	;@37650
	mov	word ptr [bp-2], ds	;@37653
	mov	word ptr [bp-4], ax	;@37656
	mov	es, word ptr ds:[7AC0h]	;@37659
	mov	al, byte ptr es:[si+4]	;@3765D
	mov	ah, 0	;@37661
	and	ax, 3	;@37663
	mov	bx, ax	;@37666
	cmp	bx, 3	;@37668
	ja	@@28	;@3766B
	shl	bx, 1	;@3766D
	jmp	word ptr cs:[bx+92Eh]	;@3766F
	mov	es, word ptr ds:[7AC0h]	;@37674
	push	word ptr es:[si+6]	;@37678
	push	cs	;@3767C
	call	@@19	;@3767D
	jmp	@@31	;@37680
	jmp	short @@27	;@37683
@@27:	mov	es, word ptr ds:[7AC0h]	;@37685
	mov	di, word ptr es:[si+0Ah]	;@37689
@@28:	mov	es, word ptr ds:[65B6h]	;@3768D
	mov	bx, word ptr es:[di+5]	;@37691
	mov	es, word ptr ds:[615Ah]	;@37695
	push	word ptr es:[bx+6]	;@37699
	push	ds	;@3769D
	mov	ax, 616Ah	;@3769E
	push	ax	;@376A1
	call	APPEND_SYMBOL_NAME	;@376A2
	push	ds	;@376A5
	mov	ax, 1174h	;@376A6
	push	ax	;@376A9
	push	ds	;@376AA
	mov	ax, 616Ah	;@376AB
	push	ax	;@376AE
	call	APPEND_TEXT	;@376AF
	mov	es, word ptr ds:[7AC0h]	;@376B2
	mov	bx, word ptr es:[si+2]	;@376B6
	mov	es, word ptr ds:[7A4Eh]	;@376BA
	mov	ax, word ptr es:[bx+4]	;@376BE
	mov	dx, word ptr es:[bx+2]	;@376C2
	mov	word ptr [bp-6], ax	;@376C6
	mov	word ptr [bp-8], dx	;@376C9
	mov	bx, word ptr [bp-6]	;@376CC
	mov	ax, word ptr [bx]	;@376CF
	mov	word ptr [bp-0Ah], ax	;@376D1
	mov	word ptr [bp-0Ch], dx	;@376D4
	jmp	short @@30	;@376D7
@@29:	mov	al, byte ptr [bp-0Dh]	;@376D9
	push	ax	;@376DC
	push	ds	;@376DD
	mov	ax, 616Ah	;@376DE
	push	ax	;@376E1
	call	APPEND_CHAR	;@376E2
@@30:	les	bx, dword ptr [bp-0Ch]	;@376E5
	inc	word ptr [bp-0Ch]	;@376E8
	mov	al, byte ptr es:[bx]	;@376EB
	mov	byte ptr [bp-0Dh], al	;@376EE
	or	al, al	;@376F1
	jne	@@29	;@376F3
	mov	al, 0	;@376F5
	push	ax	;@376F7
	push	ds	;@376F8
	mov	ax, 616Ah	;@376F9
	push	ax	;@376FC
	call	APPEND_CHAR	;@376FD
	mov	dx, word ptr [bp-2]	;@37700
	mov	ax, word ptr [bp-4]	;@37703
@@31:	pop	di	;@37706
	pop	si	;@37707
	mov	sp, bp	;@37708
	pop	bp	;@3770A
	retf	2	;@3770B
	db	0A3h, 8, 0A5h, 8, 94h, 8, 94h, 8	;@3770E
	push	bp	;@37716
	mov	bp, sp	;@37717
	sub	sp, 6	;@37719
	push	si	;@3771C
	mov	si, word ptr [bp+8]	;@3771D
	mov	es, word ptr ds:[662Ch]	;@37720
	mov	ax, word ptr es:[si+4]	;@37724
	mov	word ptr [bp-2], ax	;@37728
	mov	ax, word ptr [bp+6]	;@3772B
	mov	word ptr es:[si+4], ax	;@3772E
	push	si	;@37732
	push	cs	;@37733
	call	@@19	;@37734
	mov	word ptr [bp-4], dx	;@37737
	mov	word ptr [bp-6], ax	;@3773A
	mov	es, word ptr ds:[662Ch]	;@3773D
	mov	ax, word ptr [bp-2]	;@37741
	mov	word ptr es:[si+4], ax	;@37744
	mov	dx, word ptr [bp-4]	;@37748
	mov	ax, word ptr [bp-6]	;@3774B
	pop	si	;@3774E
	mov	sp, bp	;@3774F
	pop	bp	;@37751
	retf	4	;@37752
	push	bp	;@37755
	mov	bp, sp	;@37756
	push	si	;@37758
	mov	si, word ptr [bp+6]	;@37759
	mov	es, word ptr ds:[65B6h]	;@3775C
	mov	bx, word ptr es:[si+5]	;@37760
	mov	es, word ptr ds:[615Ah]	;@37764
	push	word ptr es:[bx+6]	;@37768
	db	9Ah, 4Dh, 0, 88h, 2	; lcall 0x288, 0x4d	;@3776C
	pop	si	;@37771
	pop	bp	;@37772
	retf	2	;@37773
	push	bp	;@37776
	mov	bp, sp	;@37777
	sub	sp, 4	;@37779
	push	si	;@3777C
	push	di	;@3777D
	mov	di, word ptr [bp+0Ah]	;@3777E
	mov	ax, word ptr ds:[616Ah]	;@37781
	add	ax, 616Ch	;@37784
	mov	word ptr [bp-2], ds	;@37787
	mov	word ptr [bp-4], ax	;@3778A
	mov	bx, word ptr [bp+6]	;@3778D
	mov	es, word ptr ds:[65B6h]	;@37790
	mov	bx, word ptr es:[bx+5]	;@37794
	mov	es, word ptr ds:[615Ah]	;@37798
	mov	si, word ptr es:[bx+6]	;@3779C
	push	si	;@377A0
	push	ds	;@377A1
	mov	ax, 616Ah	;@377A2
	push	ax	;@377A5
	call	APPEND_SYMBOL_NAME	;@377A6
	push	ds	;@377A9
	mov	ax, 1174h	;@377AA
	push	ax	;@377AD
	push	ds	;@377AE
	mov	ax, 616Ah	;@377AF
	push	ax	;@377B2
	call	APPEND_TEXT	;@377B3
	cmp	di, 0Bh	;@377B6
	jne	@@32	;@377B9
	push	ds	;@377BB
	mov	ax, 11C0h	;@377BC
	push	ax	;@377BF
	push	ds	;@377C0
	mov	ax, 616Ah	;@377C1
	push	ax	;@377C4
	call	APPEND_TEXT	;@377C5
	jmp	short @@34	;@377C8
@@32:	cmp	di, 6	;@377CA
	jne	@@33	;@377CD
	mov	al, 7Eh	;@377CF
	push	ax	;@377D1
	push	ds	;@377D2
	mov	ax, 616Ah	;@377D3
	push	ax	;@377D6
	call	APPEND_CHAR	;@377D7
@@33:	push	si	;@377DA
	push	ds	;@377DB
	mov	ax, 616Ah	;@377DC
	push	ax	;@377DF
	call	APPEND_SYMBOL_NAME	;@377E0
@@34:	mov	al, 28h	;@377E3
	push	ax	;@377E5
	push	ds	;@377E6
	mov	ax, 616Ah	;@377E7
	push	ax	;@377EA
	call	APPEND_CHAR	;@377EB
	cmp	word ptr [bp+8], 0	;@377EE
	je	@@35	;@377F2
	push	si	;@377F4
	push	ds	;@377F5
	mov	ax, 616Ah	;@377F6
	push	ax	;@377F9
	call	APPEND_SYMBOL_NAME	;@377FA
	mov	al, 26h	;@377FD
	push	ax	;@377FF
	push	ds	;@37800
	mov	ax, 616Ah	;@37801
	push	ax	;@37804
	call	APPEND_CHAR	;@37805
@@35:	mov	al, 29h	;@37808
	push	ax	;@3780A
	push	ds	;@3780B
	mov	ax, 616Ah	;@3780C
	push	ax	;@3780F
	call	APPEND_CHAR	;@37810
	mov	al, 0	;@37813
	push	ax	;@37815
	push	ds	;@37816
	mov	ax, 616Ah	;@37817
	push	ax	;@3781A
	call	APPEND_CHAR	;@3781B
	mov	dx, word ptr [bp-2]	;@3781E
	mov	ax, word ptr [bp-4]	;@37821
	pop	di	;@37824
	pop	si	;@37825
	mov	sp, bp	;@37826
	pop	bp	;@37828
	retf	6	;@37829
	push	bp	;@3782C
	mov	bp, sp	;@3782D
	sub	sp, 4	;@3782F
	mov	ax, word ptr ds:[616Ah]	;@37832
	add	ax, 616Ch	;@37835
	mov	word ptr [bp-2], ds	;@37838
	mov	word ptr [bp-4], ax	;@3783B
	push	word ptr [bp+6]	;@3783E
	push	ds	;@37841
	mov	ax, 616Ah	;@37842
	push	ax	;@37845
	call	APPEND_TYPE_SPELLING	;@37846
	mov	al, 0	;@37849
	push	ax	;@3784B
	push	ds	;@3784C
	mov	ax, 616Ah	;@3784D
	push	ax	;@37850
	call	APPEND_CHAR	;@37851
	mov	dx, word ptr [bp-2]	;@37854
	mov	ax, word ptr [bp-4]	;@37857
	mov	sp, bp	;@3785A
	pop	bp	;@3785C
	retf	2	;@3785D
	push	bp	;@37860
	mov	bp, sp	;@37861
	dec	sp	;@37863
	dec	sp	;@37864
	mov	ax, word ptr [bp+6]	;@37865
	mov	word ptr [bp-2], ax	;@37868
	mov	cx, 4	;@3786B
	mov	bx, 0ACAh	;@3786E
@@36:	mov	ax, word ptr cs:[bx]	;@37871
	cmp	ax, word ptr [bp-2]	;@37874
	je	@@37	;@37877
	inc	bx	;@37879
	inc	bx	;@3787A
	loop	@@36	;@3787B
	jmp	short @@38	;@3787D
@@37:	jmp	word ptr cs:[bx+8]	;@3787F
	db	8Ch, 0DAh, 0B8h, 0CAh, 11h, 0EBh, 1Ah, 8Ch, 0DAh, 0B8h, 0DBh, 11h	;@37883
	db	0EBh, 13h, 8Ch, 0DAh, 0B8h, 0EAh, 11h, 0EBh, 0Ch, 8Ch, 0DAh, 0B8h
	db	0F8h, 11h, 0EBh, 5
@@38:	mov	dx, ds	;@3789F
	mov	ax, 120Bh	;@378A1
	mov	sp, bp	;@378A4
	pop	bp	;@378A6
	retf	2	;@378A7
	db	1, 0, 3, 0, 7, 0, 14h, 0, 0A3h, 0Ah, 0B8h, 0Ah, 0B1h, 0Ah, 0AAh	;@378AA
	db	0Ah
	push	bp	;@378BA
	mov	bp, sp	;@378BB
	mov	ax, word ptr [bp+6]	;@378BD
	cmp	ax, 1	;@378C0
	je	@@39	;@378C3
	cmp	ax, 2	;@378C5
	je	@@40	;@378C8
	cmp	ax, 3	;@378CA
	je	@@41	;@378CD
	jmp	short @@42	;@378CF
@@39:	jmp	short @@42	;@378D1
@@40:	mov	dx, ds	;@378D3
	mov	ax, 121Dh	;@378D5
	jmp	short @@43	;@378D8
@@41:	mov	dx, ds	;@378DA
	mov	ax, 121Fh	;@378DC
	jmp	short @@43	;@378DF
@@42:	mov	dx, ds	;@378E1
	mov	ax, 1219h	;@378E3
@@43:	pop	bp	;@378E6
	retf	2	;@378E7
	push	bp	;@378EA
	mov	bp, sp	;@378EB
	sub	sp, 4	;@378ED
	push	si	;@378F0
	push	di	;@378F1
	mov	si, word ptr [bp+0Ch]	;@378F2
	mov	di, word ptr [bp+8]	;@378F5
	mov	ax, word ptr ds:[616Ah]	;@378F8
	add	ax, 616Ch	;@378FB
	mov	word ptr [bp-2], ds	;@378FE
	mov	word ptr [bp-4], ax	;@37901
	mov	bx, word ptr [bp+0Ah]	;@37904
	cmp	bx, 4	;@37907
	jbe	@@44	;@3790A
	jmp	@@49	;@3790C
@@44:	shl	bx, 1	;@3790F
	jmp	word ptr cs:[bx+0C0Dh]	;@37911
@@45:	mov	es, word ptr ds:[7A4Eh]	;@37916
	mov	bx, word ptr es:[si+4]	;@3791A
	push	word ptr [bx]	;@3791E
	push	word ptr es:[si+2]	;@37920
	push	ds	;@37924
	mov	ax, 616Ah	;@37925
	push	ax	;@37928
	call	APPEND_TEXT	;@37929
	jmp	short @@50	;@3792C
	push	ds	;@3792E
	mov	ax, 11A2h	;@3792F
	push	ax	;@37932
	push	ds	;@37933
	mov	ax, 616Ah	;@37934
	push	ax	;@37937
	call	APPEND_TEXT	;@37938
	jmp	@@45	;@3793B
	or	di, di	;@3793D
	jne	@@46	;@3793F
	mov	dx, ds	;@37941
	mov	ax, 1226h	;@37943
	jmp	@@54	;@37946
@@46:	push	ds	;@37949
	mov	ax, 11A2h	;@3794A
	push	ax	;@3794D
	push	ds	;@3794E
	mov	ax, 616Ah	;@3794F
	push	ax	;@37952
	call	APPEND_TEXT	;@37953
	mov	es, word ptr ds:[65B6h]	;@37956
	push	word ptr es:[di+7]	;@3795A
	push	ds	;@3795E
	mov	ax, 616Ah	;@3795F
	push	ax	;@37962
	call	APPEND_TYPE_SPELLING	;@37963
	jmp	short @@48	;@37966
	cmp	word ptr [bp+0Ah], 4	;@37968
	jne	@@47	;@3796C
	mov	al, 7Eh	;@3796E
	push	ax	;@37970
	push	ds	;@37971
	mov	ax, 616Ah	;@37972
	push	ax	;@37975
	call	APPEND_CHAR	;@37976
@@47:	mov	bx, word ptr [bp+6]	;@37979
	mov	es, word ptr ds:[65B6h]	;@3797C
	mov	bx, word ptr es:[bx+5]	;@37980
	mov	es, word ptr ds:[615Ah]	;@37984
	push	word ptr es:[bx+6]	;@37988
	push	ds	;@3798C
	mov	ax, 616Ah	;@3798D
	push	ax	;@37990
	call	APPEND_SYMBOL_NAME	;@37991
@@48:	jmp	short @@50	;@37994
@@49:	xor	dx, dx	;@37996
	xor	ax, ax	;@37998
	jmp	short @@54	;@3799A
@@50:	or	di, di	;@3799C
	je	@@53	;@3799E
	mov	es, word ptr ds:[65B6h]	;@379A0
	cmp	word ptr es:[di], 12h	;@379A4
	jne	@@53	;@379A8
	push	di	;@379AA
	cmp	word ptr [bp+0Ah], 3	;@379AB
	jne	@@51	;@379AF
	mov	bx, word ptr [bp+6]	;@379B1
	mov	bx, word ptr es:[bx+5]	;@379B4
	mov	es, word ptr ds:[615Ah]	;@379B8
	test	word ptr es:[bx+18h], 4	;@379BC
	je	@@51	;@379C2
	mov	ax, 1	;@379C4
	jmp	short @@52	;@379C7
@@51:	xor	ax, ax	;@379C9
@@52:	push	ax	;@379CB
	push	ds	;@379CC
	mov	ax, 616Ah	;@379CD
	push	ax	;@379D0
	call	APPEND_PARAM_LIST	;@379D1
@@53:	mov	al, 0	;@379D4
	push	ax	;@379D6
	push	ds	;@379D7
	mov	ax, 616Ah	;@379D8
	push	ax	;@379DB
	call	APPEND_CHAR	;@379DC
	mov	dx, word ptr [bp-2]	;@379DF
	mov	ax, word ptr [bp-4]	;@379E2
@@54:	pop	di	;@379E5
	pop	si	;@379E6
	mov	sp, bp	;@379E7
	pop	bp	;@379E9
	retf	8	;@379EA
	db	36h, 0Bh, 4Eh, 0Bh, 5Dh, 0Bh, 88h, 0Bh, 88h, 0Bh	;@379ED
O089	ends

G379F7	segment byte public 'CODE'
	db	69h, 4, 8Fh, 9, 0, 0, 0, 0, 0	;@379F7
G379F7	ends

O090	segment para public 'CODE'
	assume	cs:O090
INIT_EXPR_PARSER:	inc	bp	;@37A00
	push	bp	;@37A01
	mov	bp, sp	;@37A02
	mov	word ptr ds:[68F0h], 0	;@37A04
	push	ds	;@37A0A
	mov	ax, 68E6h	;@37A0B
	push	ax	;@37A0E
	mov	ax, 100h	;@37A0F
	push	ax	;@37A12
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@37A13
	mov	word ptr ds:[68E4h], ax	;@37A18
	xor	ax, ax	;@37A1B
	push	ax	;@37A1D
	push	ax	;@37A1E
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@37A1F
	mov	word ptr ds:[68E2h], ax	;@37A24
	push	word ptr ds:[68E2h]	;@37A27
	xor	ax, ax	;@37A2B
	push	ax	;@37A2D
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@37A2E
	mov	word ptr ds:[68E2h], ax	;@37A33
	mov	word ptr ds:[68EEh], ax	;@37A36
	pop	bp	;@37A39
	dec	bp	;@37A3A
	ret	;@37A3B
END_EXPR_PARSER:	inc	bp	;@37A3C
	push	bp	;@37A3D
	mov	bp, sp	;@37A3E
	dec	sp	;@37A40
	dec	sp	;@37A41
	cmp	word ptr ds:[68F0h], 0	;@37A42
	jne	@@1	;@37A47
	mov	ax, word ptr ds:[68EEh]	;@37A49
	cmp	ax, word ptr ds:[68E2h]	;@37A4C
	jne	@@1	;@37A50
	mov	ax, 1	;@37A52
	jmp	short @@2	;@37A55
@@1:	xor	ax, ax	;@37A57
@@2:	mov	byte ptr [bp-1], al	;@37A59
	mov	word ptr ds:[68F0h], 0	;@37A5C
	push	ds	;@37A62
	mov	ax, 68E6h	;@37A63
	push	ax	;@37A66
	push	word ptr ds:[68E4h]	;@37A67
	db	9Ah, 34h, 0, 0E0h, 3	; lcall 0x3e0, 0x34	;@37A6B
	mov	al, byte ptr [bp-1]	;@37A70
	mov	sp, bp	;@37A73
	pop	bp	;@37A75
	dec	bp	;@37A76
	ret	;@37A77
POP_OPERAND:	inc	bp	;@37A78
	push	bp	;@37A79
	mov	bp, sp	;@37A7A
	push	si	;@37A7C
	push	di	;@37A7D
	mov	si, word ptr ds:[68EEh]	;@37A7E
	cmp	si, word ptr ds:[68E2h]	;@37A82
	jne	@@1	;@37A86
	mov	ax, 0E4h	;@37A88
	push	ax	;@37A8B
	xor	ax, ax	;@37A8C
	push	ax	;@37A8E
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@37A8F
	mov	di, ax	;@37A94
	mov	byte ptr ds:[6694h], 1	;@37A96
	jmp	short @@2	;@37A9B
@@1:	mov	es, word ptr ds:[83A2h]	;@37A9D
	mov	di, word ptr es:[si+0Ch]	;@37AA1
	mov	ax, word ptr es:[si+0Ah]	;@37AA5
	mov	word ptr ds:[68EEh], ax	;@37AA9
	push	si	;@37AAC
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@37AAD
@@2:	mov	ax, di	;@37AB2
	pop	di	;@37AB4
	pop	si	;@37AB5
	pop	bp	;@37AB6
	dec	bp	;@37AB7
	ret	;@37AB8
PUSH_OPERATOR:	inc	bp	;@37AB9
	push	bp	;@37ABA
	mov	bp, sp	;@37ABB
	cmp	word ptr ds:[68F0h], 80h	;@37ABD
	jl	@@1	;@37AC3
	mov	ax, 0B4h	;@37AC5
	push	ax	;@37AC8
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@37AC9
	mov	byte ptr ds:[6694h], 1	;@37ACE
	jmp	short @@2	;@37AD3
@@1:	mov	ax, word ptr ds:[68F0h]	;@37AD5
	shl	ax, 1	;@37AD8
	mov	bx, word ptr ds:[68E4h]	;@37ADA
	add	bx, ax	;@37ADE
	mov	es, word ptr ds:[68E6h]	;@37AE0
	mov	ax, word ptr [bp+4]	;@37AE4
	mov	word ptr es:[bx], ax	;@37AE7
	inc	word ptr ds:[68F0h]	;@37AEA
@@2:	pop	bp	;@37AEE
	dec	bp	;@37AEF
	ret	2	;@37AF0
POP_OPERATOR:	inc	bp	;@37AF3
	push	bp	;@37AF4
	mov	bp, sp	;@37AF5
	cmp	word ptr ds:[68F0h], 0	;@37AF7
	jg	@@1	;@37AFC
	mov	ax, 2Bh	;@37AFE
	push	ax	;@37B01
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@37B02
	mov	byte ptr ds:[6694h], 1	;@37B07
	mov	ax, 82h	;@37B0C
	jmp	short @@2	;@37B0F
@@1:	dec	word ptr ds:[68F0h]	;@37B11
	mov	ax, word ptr ds:[68F0h]	;@37B15
	shl	ax, 1	;@37B18
	mov	bx, word ptr ds:[68E4h]	;@37B1A
	add	bx, ax	;@37B1E
	mov	es, word ptr ds:[68E6h]	;@37B20
	mov	ax, word ptr es:[bx]	;@37B24
@@2:	pop	bp	;@37B27
	dec	bp	;@37B28
	ret	;@37B29
REDUCE_OPERATOR:	inc	bp	;@37B2A
	push	bp	;@37B2B
	mov	bp, sp	;@37B2C
	sub	sp, 8	;@37B2E
	push	si	;@37B31
	push	di	;@37B32
	call	POP_OPERATOR	;@37B33
	mov	word ptr [bp-2], ax	;@37B36
	xor	si, si	;@37B39
	mov	bx, word ptr [bp-2]	;@37B3B
	dec	bx	;@37B3E
	cmp	bx, 81h	;@37B3F
	jbe	@@1	;@37B43
	jmp	@@32	;@37B45
@@1:	shl	bx, 1	;@37B48
	jmp	word ptr cs:[bx+569h]	;@37B4A
	cmp	word ptr ds:[68F0h], 0	;@37B4F
	jg	@@2	;@37B54
	mov	ax, 82h	;@37B56
	jmp	short @@3	;@37B59
@@2:	mov	ax, word ptr ds:[68F0h]	;@37B5B
	dec	ax	;@37B5E
	shl	ax, 1	;@37B5F
	mov	bx, word ptr ds:[68E4h]	;@37B61
	add	bx, ax	;@37B65
	mov	es, word ptr ds:[68E6h]	;@37B67
	mov	ax, word ptr es:[bx]	;@37B6B
@@3:	cmp	ax, 1	;@37B6E
	jne	@@4	;@37B71
	call	POP_OPERATOR	;@37B73
	jmp	short @@5	;@37B76
@@4:	mov	ax, 99h	;@37B78
	push	ax	;@37B7B
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@37B7C
	mov	byte ptr ds:[6694h], 1	;@37B81
@@5:	call	POP_OPERAND	;@37B86
	mov	si, ax	;@37B89
	mov	es, word ptr ds:[83A2h]	;@37B8B
	or	byte ptr es:[si+6], 8	;@37B8F
	jmp	@@35	;@37B94
	call	POP_OPERATOR	;@37B97
	mov	word ptr [bp-4], ax	;@37B9A
	cmp	word ptr [bp-4], 3	;@37B9D
	je	@@6	;@37BA1
	cmp	word ptr [bp-4], 60h	;@37BA3
	je	@@6	;@37BA7
	push	word ptr [bp-4]	;@37BA9
	call	PUSH_OPERATOR	;@37BAC
	jmp	@@32	;@37BAF
@@6:	mov	ax, 3	;@37BB2
	push	ax	;@37BB5
	xor	ax, ax	;@37BB6
	push	ax	;@37BB8
	push	ax	;@37BB9
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@37BBA
	mov	si, ax	;@37BBF
	cmp	word ptr [bp-4], 60h	;@37BC1
	jne	@@7	;@37BC5
	mov	es, word ptr ds:[83A2h]	;@37BC7
	mov	word ptr es:[si], 43h	;@37BCB
	call	POP_OPERAND	;@37BD0
	mov	es, word ptr ds:[83A2h]	;@37BD3
	jmp	@@11	;@37BD7
@@7:	call	POP_OPERAND	;@37BDA
	mov	es, word ptr ds:[83A2h]	;@37BDD
	mov	word ptr es:[si+0Ch], ax	;@37BE1
	call	POP_OPERAND	;@37BE5
	mov	es, word ptr ds:[83A2h]	;@37BE8
	mov	word ptr es:[si+0Ah], ax	;@37BEC
	jmp	@@35	;@37BF0
	call	POP_OPERAND	;@37BF3
	mov	si, ax	;@37BF6
	mov	bx, word ptr ds:[68EEh]	;@37BF8
	mov	es, word ptr ds:[83A2h]	;@37BFC
	mov	bx, word ptr es:[bx+0Ch]	;@37C00
	cmp	word ptr es:[bx], 43h	;@37C04
	jne	@@8	;@37C08
	mov	di, si	;@37C0A
	call	POP_OPERAND	;@37C0C
	mov	si, ax	;@37C0F
	mov	es, word ptr ds:[83A2h]	;@37C11
	mov	word ptr es:[si+0Ch], di	;@37C15
	jmp	short @@9	;@37C19
@@8:	mov	ax, 69h	;@37C1B
	push	ax	;@37C1E
	push	word ptr ds:[60E4h]	;@37C1F
	xor	ax, ax	;@37C23
	mov	dx, 1	;@37C25
	push	ax	;@37C28
	push	dx	;@37C29
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@37C2A
	push	ax	;@37C2F
	push	si	;@37C30
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@37C31
	mov	si, ax	;@37C36
@@9:	cmp	word ptr [bp-2], 63h	;@37C38
	je	@@10	;@37C3C
	jmp	@@35	;@37C3E
@@10:	mov	es, word ptr ds:[83A2h]	;@37C41
	and	byte ptr es:[si+6], 0DFh	;@37C45
	jmp	@@35	;@37C4A
	call	POP_OPERAND	;@37C4D
	mov	word ptr [bp-6], ax	;@37C50
	call	POP_OPERAND	;@37C53
	mov	si, ax	;@37C56
	mov	es, word ptr ds:[83A2h]	;@37C58
	mov	ax, word ptr [bp-6]	;@37C5C
@@11:	mov	word ptr es:[si+0Ah], ax	;@37C5F
	jmp	@@35	;@37C63
	cmp	word ptr ds:[68F0h], 0	;@37C66
	jg	@@12	;@37C6B
	mov	ax, 82h	;@37C6D
	jmp	short @@13	;@37C70
@@12:	mov	ax, word ptr ds:[68F0h]	;@37C72
	dec	ax	;@37C75
	shl	ax, 1	;@37C76
	mov	bx, word ptr ds:[68E4h]	;@37C78
	add	bx, ax	;@37C7C
	mov	es, word ptr ds:[68E6h]	;@37C7E
	mov	ax, word ptr es:[bx]	;@37C82
@@13:	cmp	ax, 20h	;@37C85
	je	@@14	;@37C88
	mov	ax, 74h	;@37C8A
	jmp	@@33	;@37C8D
@@14:	call	POP_OPERATOR	;@37C90
	call	POP_OPERAND	;@37C93
	mov	di, ax	;@37C96
	call	POP_OPERAND	;@37C98
	mov	word ptr [bp-8], ax	;@37C9B
	call	POP_OPERAND	;@37C9E
	mov	word ptr [bp-6], ax	;@37CA1
	mov	ax, 20h	;@37CA4
	push	ax	;@37CA7
	push	word ptr [bp-6]	;@37CA8
	push	word ptr [bp-8]	;@37CAB
	push	di	;@37CAE
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@37CAF
	mov	si, ax	;@37CB4
	jmp	@@35	;@37CB6
	push	word ptr [bp-2]	;@37CB9
@@15:	call	POP_OPERAND	;@37CBC
	push	ax	;@37CBF
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@37CC0
	jmp	@@31	;@37CC5
	mov	ax, 2Dh	;@37CC8
	jmp	short @@16	;@37CCB
	mov	ax, 2Eh	;@37CCD
@@16:	push	ax	;@37CD0
	call	POP_OPERAND	;@37CD1
	push	ax	;@37CD4
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@37CD5
	mov	si, ax	;@37CDA
	mov	es, word ptr ds:[83A2h]	;@37CDC
	or	byte ptr es:[si+6], 2	;@37CE0
	jmp	@@35	;@37CE5
	mov	ax, 16h	;@37CE8
	jmp	short @@17	;@37CEB
	mov	ax, 1Bh	;@37CED
	jmp	short @@17	;@37CF0
	mov	ax, 18h	;@37CF2
	jmp	short @@17	;@37CF5
	mov	ax, 17h	;@37CF7
@@17:	push	ax	;@37CFA
	jmp	@@15	;@37CFB
	mov	word ptr [bp-2], 1	;@37CFD
	call	POP_OPERAND	;@37D02
	mov	di, ax	;@37D05
	call	POP_OPERAND	;@37D07
	mov	word ptr [bp-8], ax	;@37D0A
	jmp	@@30	;@37D0D
	call	POP_OPERAND	;@37D10
	mov	di, ax	;@37D13
	call	POP_OPERAND	;@37D15
	mov	word ptr [bp-8], ax	;@37D18
	mov	es, word ptr ds:[83A2h]	;@37D1B
	cmp	word ptr es:[di], 0Dh	;@37D1F
	je	@@18	;@37D23
	cmp	word ptr es:[di], 0Eh	;@37D25
	jne	@@19	;@37D29
@@18:	mov	es, word ptr ds:[83A2h]	;@37D2B
	mov	al, byte ptr es:[di+6]	;@37D2F
	mov	ah, 0	;@37D33
	test	ax, 8	;@37D35
	je	@@21	;@37D38
@@19:	mov	es, word ptr ds:[83A2h]	;@37D3A
	mov	bx, word ptr [bp-8]	;@37D3E
	cmp	word ptr es:[bx], 0Dh	;@37D41
	je	@@20	;@37D45
	cmp	word ptr es:[bx], 0Eh	;@37D47
	jne	@@22	;@37D4B
@@20:	mov	bx, word ptr [bp-8]	;@37D4D
	mov	es, word ptr ds:[83A2h]	;@37D50
	mov	al, byte ptr es:[bx+6]	;@37D54
	mov	ah, 0	;@37D58
	test	ax, 8	;@37D5A
	jne	@@22	;@37D5D
@@21:	mov	ax, 161h	;@37D5F
	push	ax	;@37D62
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@37D63
@@22:	jmp	@@30	;@37D68
	call	POP_OPERAND	;@37D6B
	mov	di, ax	;@37D6E
	call	POP_OPERAND	;@37D70
	mov	word ptr [bp-8], ax	;@37D73
	mov	es, word ptr ds:[83A2h]	;@37D76
	cmp	word ptr es:[di], 8	;@37D7A
	je	@@23	;@37D7E
	cmp	word ptr es:[di], 9	;@37D80
	je	@@23	;@37D84
	cmp	word ptr [bp-2], 32h	;@37D86
	je	@@24	;@37D8A
	mov	bx, word ptr es:[di]	;@37D8C
	mov	al, byte ptr [bx+0BF5h]	;@37D8F
	mov	ah, 0	;@37D93
	cmp	ax, word ptr [bp-2]	;@37D95
	je	@@24	;@37D98
	mov	bx, word ptr es:[di]	;@37D9A
	mov	al, byte ptr [bx+0BF5h]	;@37D9D
	mov	ah, 0	;@37DA1
	mov	bx, ax	;@37DA3
	mov	al, byte ptr [bx+1236h]	;@37DA5
	cmp	al, byte ptr ds:[1254h]	;@37DA9
	jb	@@24	;@37DAD
	mov	bx, word ptr es:[di]	;@37DAF
	mov	al, byte ptr [bx+0BF5h]	;@37DB2
	mov	ah, 0	;@37DB6
	mov	bx, ax	;@37DB8
	mov	al, byte ptr [bx+1236h]	;@37DBA
	cmp	al, byte ptr ds:[1252h]	;@37DBE
	ja	@@24	;@37DC2
@@23:	mov	es, word ptr ds:[83A2h]	;@37DC4
	mov	al, byte ptr es:[di+6]	;@37DC8
	mov	ah, 0	;@37DCC
	test	ax, 8	;@37DCE
	je	@@26	;@37DD1
@@24:	mov	es, word ptr ds:[83A2h]	;@37DD3
	mov	bx, word ptr [bp-8]	;@37DD7
	cmp	word ptr es:[bx], 8	;@37DDA
	je	@@25	;@37DDE
	cmp	word ptr es:[bx], 9	;@37DE0
	je	@@25	;@37DE4
	cmp	word ptr [bp-2], 32h	;@37DE6
	je	@@27	;@37DEA
	mov	bx, word ptr es:[bx]	;@37DEC
	mov	al, byte ptr [bx+0BF5h]	;@37DEF
	mov	ah, 0	;@37DF3
	cmp	ax, word ptr [bp-2]	;@37DF5
	je	@@27	;@37DF8
	mov	bx, word ptr [bp-8]	;@37DFA
	mov	bx, word ptr es:[bx]	;@37DFD
	mov	al, byte ptr [bx+0BF5h]	;@37E00
	mov	ah, 0	;@37E04
	mov	bx, ax	;@37E06
	mov	al, byte ptr [bx+1236h]	;@37E08
	cmp	al, byte ptr ds:[1254h]	;@37E0C
	jb	@@27	;@37E10
	mov	bx, word ptr [bp-8]	;@37E12
	mov	bx, word ptr es:[bx]	;@37E15
	mov	al, byte ptr [bx+0BF5h]	;@37E18
	mov	ah, 0	;@37E1C
	mov	bx, ax	;@37E1E
	mov	al, byte ptr [bx+1236h]	;@37E20
	cmp	al, byte ptr ds:[1252h]	;@37E24
	ja	@@27	;@37E28
@@25:	mov	bx, word ptr [bp-8]	;@37E2A
	mov	es, word ptr ds:[83A2h]	;@37E2D
	mov	al, byte ptr es:[bx+6]	;@37E31
	mov	ah, 0	;@37E35
	test	ax, 8	;@37E37
	jne	@@27	;@37E3A
@@26:	mov	ax, 161h	;@37E3C
	push	ax	;@37E3F
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@37E40
	jmp	@@30	;@37E45
@@27:	jmp	@@30	;@37E48
	call	POP_OPERAND	;@37E4B
	mov	di, ax	;@37E4E
	call	POP_OPERAND	;@37E50
	mov	word ptr [bp-8], ax	;@37E53
	cmp	word ptr [bp-2], 32h	;@37E56
	je	@@28	;@37E5A
	mov	es, word ptr ds:[83A2h]	;@37E5C
	mov	bx, word ptr es:[di]	;@37E60
	mov	al, byte ptr [bx+0BF5h]	;@37E63
	mov	ah, 0	;@37E67
	cmp	ax, word ptr [bp-2]	;@37E69
	je	@@28	;@37E6C
	mov	bx, word ptr es:[di]	;@37E6E
	mov	al, byte ptr [bx+0BF5h]	;@37E71
	mov	ah, 0	;@37E75
	mov	bx, ax	;@37E77
	mov	al, byte ptr [bx+1236h]	;@37E79
	cmp	al, byte ptr ds:[1254h]	;@37E7D
	jb	@@28	;@37E81
	mov	bx, word ptr es:[di]	;@37E83
	mov	al, byte ptr [bx+0BF5h]	;@37E86
	mov	ah, 0	;@37E8A
	mov	bx, ax	;@37E8C
	mov	al, byte ptr [bx+1236h]	;@37E8E
	cmp	al, byte ptr ds:[1252h]	;@37E92
	ja	@@28	;@37E96
	mov	al, byte ptr es:[di+6]	;@37E98
	mov	ah, 0	;@37E9C
	test	ax, 8	;@37E9E
	jne	@@28	;@37EA1
	cmp	word ptr es:[di], 32h	;@37EA3
	jne	@@29	;@37EA7
@@28:	mov	es, word ptr ds:[83A2h]	;@37EA9
	mov	bx, word ptr [bp-8]	;@37EAD
	cmp	word ptr es:[bx], 32h	;@37EB0
	je	@@30	;@37EB4
	cmp	word ptr [bp-2], 32h	;@37EB6
	je	@@30	;@37EBA
	mov	bx, word ptr es:[bx]	;@37EBC
	mov	al, byte ptr [bx+0BF5h]	;@37EBF
	mov	ah, 0	;@37EC3
	cmp	ax, word ptr [bp-2]	;@37EC5
	je	@@30	;@37EC8
	mov	bx, word ptr [bp-8]	;@37ECA
	mov	bx, word ptr es:[bx]	;@37ECD
	mov	al, byte ptr [bx+0BF5h]	;@37ED0
	mov	ah, 0	;@37ED4
	mov	bx, ax	;@37ED6
	mov	al, byte ptr [bx+1236h]	;@37ED8
	cmp	al, byte ptr ds:[1254h]	;@37EDC
	jb	@@30	;@37EE0
	mov	bx, word ptr [bp-8]	;@37EE2
	mov	bx, word ptr es:[bx]	;@37EE5
	mov	al, byte ptr [bx+0BF5h]	;@37EE8
	mov	ah, 0	;@37EEC
	mov	bx, ax	;@37EEE
	mov	al, byte ptr [bx+1236h]	;@37EF0
	cmp	al, byte ptr ds:[1252h]	;@37EF4
	ja	@@30	;@37EF8
	mov	bx, word ptr [bp-8]	;@37EFA
	mov	al, byte ptr es:[bx+6]	;@37EFD
	mov	ah, 0	;@37F01
	test	ax, 8	;@37F03
	jne	@@30	;@37F06
@@29:	mov	ax, 161h	;@37F08
	push	ax	;@37F0B
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@37F0C
@@30:	push	word ptr [bp-2]	;@37F11
	push	word ptr [bp-8]	;@37F14
	push	di	;@37F17
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@37F18
@@31:	mov	si, ax	;@37F1D
	jmp	short @@35	;@37F1F
	mov	ax, 0DDh	;@37F21
	jmp	short @@33	;@37F24
	mov	ax, 0E5h	;@37F26
	push	ax	;@37F29
	push	ds	;@37F2A
	mov	ax, 13BFh	;@37F2B
	push	ax	;@37F2E
	xor	ax, ax	;@37F2F
	xor	dx, dx	;@37F31
	push	ax	;@37F33
	push	dx	;@37F34
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@37F35
	jmp	short @@34	;@37F3A
	mov	ax, 0C9h	;@37F3C
	jmp	short @@33	;@37F3F
	jmp	short @@34	;@37F41
@@32:	mov	ax, 2Bh	;@37F43
@@33:	push	ax	;@37F46
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@37F47
@@34:	mov	byte ptr ds:[6694h], 1	;@37F4C
@@35:	or	si, si	;@37F51
	je	@@36	;@37F53
	push	si	;@37F55
	push	word ptr ds:[68EEh]	;@37F56
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@37F5A
	mov	word ptr ds:[68EEh], ax	;@37F5F
@@36:	pop	di	;@37F62
	pop	si	;@37F63
	mov	sp, bp	;@37F64
	pop	bp	;@37F66
	dec	bp	;@37F67
	ret	;@37F68
	db	21h, 5, 4Fh, 1, 26h, 5, 97h, 1, 43h, 5, 43h, 5, 43h, 5, 2, 3, 43h	;@37F69
	db	5, 43h, 5, 2, 3, 2, 3, 2, 3, 2, 3, 2, 3, 2, 3, 2, 3, 2, 3, 2, 3
	db	2, 3, 2, 3, 10h, 3, 10h, 3, 2, 3, 2, 3, 2, 3, 4Bh, 4, 4Bh, 4, 4Bh
	db	4, 6Bh, 3, 6Bh, 3, 3Ch, 5, 66h, 2, 2, 3, 2, 3, 4Bh, 4, 4Bh, 4
	db	4Bh, 4, 4Bh, 4, 4Bh, 4, 4Bh, 4, 0B9h, 2, 0B9h, 2, 0B9h, 2, 0B9h
	db	2, 0B9h, 2, 2, 3, 2, 3, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5
	db	43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5
	db	43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5
	db	43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5
	db	43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5
	db	43h, 5, 43h, 5, 43h, 5, 0C8h, 2, 0CDh, 2, 0E8h, 2, 0EDh, 2, 0F2h
	db	2, 0F7h, 2, 0FDh, 2, 43h, 5, 4Dh, 2, 43h, 5, 0F3h, 1, 2, 3, 43h
	db	5, 2, 3, 43h, 5, 43h, 5, 0F3h, 1, 43h, 5, 43h, 5, 0B9h, 2, 43h
	db	5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h
	db	5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 43h
	db	5, 43h, 5, 43h, 5, 43h, 5, 43h, 5, 41h, 5
PARSE_MEMBER_OPERATOR:	inc	bp	;@3806D
	push	bp	;@3806E
	mov	bp, sp	;@3806F
	push	si	;@38071
	push	di	;@38072
	call	POP_OPERAND	;@38073
	mov	si, ax	;@38076
	push	word ptr ds:[60DEh]	;@38078
	push	si	;@3807C
	xor	ax, ax	;@3807D
	push	ax	;@3807F
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@38080
	mov	si, ax	;@38085
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@38087
	cmp	byte ptr ds:[64BCh], 0	;@3808C
	je	@@1	;@38091
	push	si	;@38093
	db	9Ah, 2Fh, 0, 58h, 2	; lcall 0x258, 0x2f	;@38094
	jmp	short @@4	;@38099
@@1:	cmp	word ptr ds:[60DEh], 31h	;@3809B
	jne	@@2	;@380A0
	push	word ptr ds:[65A7h]	;@380A2
	xor	ax, ax	;@380A6
	push	ax	;@380A8
	db	9Ah, 7Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x7a	;@380A9
	jmp	short @@3	;@380AE
@@2:	mov	ax, 0D0h	;@380B0
	push	ax	;@380B3
	xor	ax, ax	;@380B4
	push	ax	;@380B6
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@380B7
@@3:	mov	di, ax	;@380BC
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@380BE
	mov	es, word ptr ds:[83A2h]	;@380C3
	mov	word ptr es:[si+0Ch], di	;@380C7
	mov	ax, si	;@380CB
@@4:	pop	di	;@380CD
	pop	si	;@380CE
	pop	bp	;@380CF
	dec	bp	;@380D0
	ret	;@380D1
X022_05:	push	bp	;@380D2
	mov	bp, sp	;@380D3
	sub	sp, 4	;@380D5
	push	si	;@380D8
	cmp	byte ptr ds:[79ECh], 0	;@380D9
	je	@@1	;@380DE
	cmp	byte ptr ds:[1715h], 0	;@380E0
	je	@@1	;@380E5
	mov	word ptr [bp+10h], 0	;@380E7
	jmp	@@8	;@380EC
@@1:	cmp	word ptr [bp+10h], 0	;@380EF
	je	@@2	;@380F3
	jmp	@@8	;@380F5
@@2:	les	bx, dword ptr [bp+0Ch]	;@380F8
	cmp	word ptr es:[bx], 31h	;@380FB
	je	@@3	;@380FF
	jmp	@@8	;@38101
@@3:	cmp	word ptr ds:[60DEh], 1	;@38104
	je	@@4	;@38109
	jmp	@@8	;@3810B
@@4:	cmp	byte ptr ds:[64BCh], 0	;@3810E
	je	@@5	;@38113
	mov	ax, 122h	;@38115
	jmp	short @@6	;@38118
@@5:	mov	ax, 171h	;@3811A
@@6:	push	ax	;@3811D
	les	bx, dword ptr [bp+0Ch]	;@3811E
	push	word ptr es:[bx+9]	;@38121
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@38125
	push	dx	;@3812A
	push	ax	;@3812B
	xor	ax, ax	;@3812C
	xor	dx, dx	;@3812E
	push	ax	;@38130
	push	dx	;@38131
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@38132
	mov	ax, word ptr ds:[669Ah]	;@38137
	mov	word ptr [bp-2], ax	;@3813A
	mov	word ptr ds:[669Ah], 2	;@3813D
	push	word ptr ds:[65F2h]	;@38143
	les	bx, dword ptr [bp+0Ch]	;@38147
	push	word ptr es:[bx+9]	;@3814A
	xor	ax, ax	;@3814E
	push	ax	;@38150
	mov	ax, 36h	;@38151
	push	ax	;@38154
	push	ss	;@38155
	lea	ax, [bp+10h]	;@38156
	push	ax	;@38159
	push	ss	;@3815A
	lea	ax, [bp-3]	;@3815B
	push	ax	;@3815E
	db	9Ah, 25h, 0, 0C0h, 1	; lcall 0x1c0, 0x25	;@3815F
	mov	bx, word ptr ds:[65B4h]	;@38164
	mov	es, word ptr ds:[7A46h]	;@38168
	mov	ax, word ptr es:[bx+4]	;@3816C
	cmp	ax, word ptr ds:[65F8h]	;@38170
	je	@@7	;@38174
	mov	es, word ptr ds:[662Ch]	;@38176
	mov	bx, word ptr [bp+10h]	;@3817A
	mov	ax, word ptr es:[bx]	;@3817D
	mov	bx, word ptr ds:[65B4h]	;@38180
	mov	es, word ptr ds:[7A46h]	;@38184
	mov	word ptr es:[bx+4], ax	;@38188
	mov	bx, word ptr [bp+10h]	;@3818C
	mov	es, word ptr ds:[662Ch]	;@3818F
	mov	bx, word ptr es:[bx+2]	;@38193
	mov	es, word ptr ds:[7A4Eh]	;@38197
	mov	ax, word ptr es:[bx]	;@3819B
	mov	es, word ptr ds:[662Ch]	;@3819E
	mov	bx, word ptr [bp+10h]	;@381A2
	mov	word ptr es:[bx], ax	;@381A5
	mov	bx, word ptr es:[bx+2]	;@381A8
	mov	es, word ptr ds:[7A4Eh]	;@381AC
	mov	ax, word ptr [bp+10h]	;@381B0
	mov	word ptr es:[bx], ax	;@381B3
@@7:	mov	ax, word ptr [bp-2]	;@381B6
	mov	word ptr ds:[669Ah], ax	;@381B9
@@8:	cmp	word ptr [bp+10h], 0	;@381BC
	jne	@@10	;@381C0
	cmp	byte ptr ds:[79ECh], 0	;@381C2
	je	@@9	;@381C7
	push	word ptr ds:[64B8h]	;@381C9
	xor	ax, ax	;@381CD
	xor	dx, dx	;@381CF
	push	ax	;@381D1
	push	dx	;@381D2
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@381D3
	jmp	@@15	;@381D8
@@9:	push	word ptr [bp+0Eh]	;@381DB
	push	word ptr [bp+0Ch]	;@381DE
	mov	ax, 5Ah	;@381E1
	push	ax	;@381E4
	db	9Ah, 34h, 0, 88h, 2	; lcall 0x288, 0x34	;@381E5
	xor	ax, ax	;@381EA
	jmp	short @@12	;@381EC
@@10:	mov	bx, word ptr [bp+10h]	;@381EE
	mov	es, word ptr ds:[662Ch]	;@381F1
	mov	al, byte ptr es:[bx+7]	;@381F5
	mov	ah, 0	;@381F9
	sar	ax, 1	;@381FB
	sar	ax, 1	;@381FD
	sar	ax, 1	;@381FF
	cmp	ax, 8	;@38201
	je	@@11	;@38204
	mov	al, byte ptr es:[bx+7]	;@38206
	mov	ah, 0	;@3820A
	sar	ax, 1	;@3820C
	sar	ax, 1	;@3820E
	sar	ax, 1	;@38210
	cmp	ax, 0Bh	;@38212
	jne	@@14	;@38215
@@11:	mov	bx, word ptr [bp+10h]	;@38217
	mov	es, word ptr ds:[662Ch]	;@3821A
	cmp	word ptr es:[bx+2], 0	;@3821E
	jne	@@13	;@38223
	mov	ax, 10h	;@38225
@@12:	push	ax	;@38228
	xor	ax, ax	;@38229
	push	ax	;@3822B
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@3822C
	jmp	short @@15	;@38231
@@13:	mov	ax, 106h	;@38233
	push	ax	;@38236
	mov	bx, word ptr [bp+10h]	;@38237
	mov	es, word ptr ds:[662Ch]	;@3823A
	push	word ptr es:[bx+2]	;@3823E
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@38242
	push	dx	;@38247
	push	ax	;@38248
	xor	ax, ax	;@38249
	xor	dx, dx	;@3824B
	push	ax	;@3824D
	push	dx	;@3824E
	push	ax	;@3824F
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@38250
	jmp	short @@15	;@38255
@@14:	push	word ptr [bp+10h]	;@38257
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@3825A
	mov	si, ax	;@3825F
	add	ax, 14h	;@38261
	push	word ptr ds:[83A2h]	;@38264
	push	ax	;@38268
	lea	ax, [bp+6]	;@38269
	push	ss	;@3826C
	push	ax	;@3826D
	mov	cx, 6	;@3826E
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@38271
	mov	ax, si	;@38276
@@15:	pop	si	;@38278
	mov	sp, bp	;@38279
	pop	bp	;@3827B
	retf	0Ch	;@3827C
PARSE_IDENTIFIER:	inc	bp	;@3827F
	push	bp	;@38280
	mov	bp, sp	;@38281
	sub	sp, 1Ch	;@38283
	cmp	word ptr ds:[60DEh], 31h	;@38286
	je	@@1	;@3828B
	mov	ax, 0D4h	;@3828D
	push	ax	;@38290
	xor	ax, ax	;@38291
	push	ax	;@38293
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@38294
	jmp	short @@2	;@38299
@@1:	push	word ptr ds:[65A7h]	;@3829B
	db	9Ah, 0CAh, 0, 28h, 3	; lcall 0x328, 0xca	;@3829F
	mov	word ptr [bp-2], ax	;@382A4
	lea	ax, [bp-1Ch]	;@382A7
	push	ss	;@382AA
	push	ax	;@382AB
	mov	ax, 659Eh	;@382AC
	push	ds	;@382AF
	push	ax	;@382B0
	mov	cx, 13h	;@382B1
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@382B4
	mov	ax, word ptr ds:[65A1h]	;@382B9
	mov	word ptr [bp-8], ax	;@382BC
	mov	ax, word ptr ds:[65A3h]	;@382BF
	mov	word ptr [bp-6], ax	;@382C2
	mov	ax, word ptr ds:[65A5h]	;@382C5
	mov	word ptr [bp-4], ax	;@382C8
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@382CB
	push	word ptr [bp-2]	;@382D0
	push	ss	;@382D3
	lea	ax, [bp-1Ch]	;@382D4
	push	ax	;@382D7
	lea	ax, [bp-8]	;@382D8
	mov	dx, ss	;@382DB
	mov	cx, 6	;@382DD
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@382E0
	push	cs	;@382E5
	call	X022_05	;@382E6
@@2:	mov	sp, bp	;@382E9
	pop	bp	;@382EB
	dec	bp	;@382EC
	ret	;@382ED
MAKE_STRING_TYPE:	inc	bp	;@382EE
	push	bp	;@382EF
	mov	bp, sp	;@382F0
	push	si	;@382F2
	mov	ax, 11h	;@382F3
	push	ax	;@382F6
	db	9Ah, 2Fh, 0, 28h, 3	; lcall 0x328, 0x2f	;@382F7
	mov	si, ax	;@382FC
	mov	es, word ptr ds:[65B6h]	;@382FE
	mov	ax, word ptr ds:[65B2h]	;@38302
	mov	word ptr es:[si+7], ax	;@38305
	mov	ax, word ptr [bp+4]	;@38309
	cwd	;@3830C
	mov	word ptr es:[si+0Bh], dx	;@3830D
	mov	word ptr es:[si+9], ax	;@38311
	mov	ax, si	;@38315
	pop	si	;@38317
	pop	bp	;@38318
	dec	bp	;@38319
	ret	2	;@3831A
PARSE_LITERAL:	inc	bp	;@3831D
	push	bp	;@3831E
	mov	bp, sp	;@3831F
	sub	sp, 6	;@38321
	push	si	;@38324
	mov	ax, word ptr ds:[60DEh]	;@38325
	mov	word ptr [bp-6], ax	;@38328
	mov	cx, 4	;@3832B
	mov	bx, 9D8h	;@3832E
@@1:	mov	ax, word ptr cs:[bx]	;@38331
	cmp	ax, word ptr [bp-6]	;@38334
	je	@@2	;@38337
	inc	bx	;@38339
	inc	bx	;@3833A
	loop	@@1	;@3833B
	jmp	@@3	;@3833D
@@2:	jmp	word ptr cs:[bx+8]	;@38340
	db	80h, 3Eh, 0BCh, 64h, 0, 74h, 5, 0A1h, 0B2h, 65h, 0EBh, 3, 0A1h	;@38344
	db	0E4h, 60h, 50h, 0FFh, 36h, 0A9h, 65h, 0FFh, 36h, 0A7h, 65h, 9Ah
	db	0C5h, 0, 0D8h, 2, 8Bh, 0F0h, 0EBh, 66h, 0A0h, 0A0h, 65h, 98h, 0D1h
	db	0E0h, 0C4h, 1Eh, 38h, 66h, 3, 0D8h, 26h, 0FFh, 37h, 0EBh, 0DEh
	db	0A0h, 0A0h, 65h, 98h, 0D1h, 0E0h, 0C4h, 1Eh, 38h, 66h, 3, 0D8h
	db	26h, 0FFh, 37h, 1Eh, 0B8h, 0A7h, 65h, 50h, 9Ah, 98h, 0, 0D8h, 2
	db	0EBh, 0D0h, 16h, 8Dh, 46h, 0FEh, 50h, 16h, 8Dh, 46h, 0FCh, 50h
	db	9Ah, 39h, 0, 0B0h, 3, 0FFh, 36h, 0C0h, 65h, 9Ah, 93h, 0, 0D8h
	db	2, 8Bh, 0F0h, 8Eh, 6, 0A2h, 83h, 26h, 80h, 4Ch, 6, 1, 0FFh, 76h
	db	0FCh, 0E8h, 34h, 0FFh, 8Eh, 6, 0A2h, 83h, 26h, 89h, 44h, 8, 8Bh
	db	46h, 0FEh, 26h, 89h, 44h, 0Ch, 0EBh, 5
@@3:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@383CB
	mov	ax, si	;@383D0
	pop	si	;@383D2
	mov	sp, bp	;@383D3
	pop	bp	;@383D5
	dec	bp	;@383D6
	ret	;@383D7
	db	32h, 0, 33h, 0, 34h, 0, 65h, 0, 65h, 9, 76h, 9, 91h, 9, 44h, 9	;@383D8
X022_04:	push	bp	;@383E8
	mov	bp, sp	;@383E9
	sub	sp, 14h	;@383EB
	push	si	;@383EE
	mov	si, word ptr [bp+6]	;@383EF
	mov	ax, word ptr ds:[60E4h]	;@383F2
	mov	word ptr [bp-2], ax	;@383F5
	push	si	;@383F8
	push	ss	;@383F9
	lea	ax, [bp-6]	;@383FA
	push	ax	;@383FD
	push	ss	;@383FE
	lea	ax, [bp-11h]	;@383FF
	push	ax	;@38402
	push	ss	;@38403
	lea	ax, [bp-12h]	;@38404
	push	ax	;@38407
	push	ss	;@38408
	lea	ax, [bp-2]	;@38409
	push	ax	;@3840C
	push	ss	;@3840D
	lea	ax, [bp-10h]	;@3840E
	push	ax	;@38411
	push	ss	;@38412
	lea	ax, [bp-13h]	;@38413
	push	ax	;@38416
	db	9Ah, 34h, 0, 40h, 2	; lcall 0x240, 0x34	;@38417
	cmp	word ptr [bp-6], 82h	;@3841C
	jne	@@1	;@38421
	cmp	byte ptr [bp-11h], 0	;@38423
	jne	@@1	;@38427
	cmp	byte ptr [bp-12h], 0	;@38429
	je	@@5	;@3842D
@@1:	mov	ax, 102h	;@3842F
	push	ax	;@38432
	cmp	byte ptr [bp-11h], 0	;@38433
	je	@@2	;@38437
	mov	dx, ds	;@38439
	mov	ax, 13CCh	;@3843B
	jmp	short @@4	;@3843E
@@2:	cmp	byte ptr [bp-12h], 0	;@38440
	je	@@3	;@38444
	mov	dx, ds	;@38446
	mov	ax, 13D3h	;@38448
	jmp	short @@4	;@3844B
@@3:	mov	bx, word ptr [bp-6]	;@3844D
	shl	bx, 1	;@38450
	push	word ptr [bx+639Eh]	;@38452
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@38456
@@4:	push	dx	;@3845B
	push	ax	;@3845C
	xor	ax, ax	;@3845D
	xor	dx, dx	;@3845F
	push	ax	;@38461
	push	dx	;@38462
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@38463
@@5:	push	word ptr [bp-2]	;@38468
	push	si	;@3846B
	push	ss	;@3846C
	lea	ax, [bp-4]	;@3846D
	push	ax	;@38470
	push	ss	;@38471
	lea	ax, [bp-8]	;@38472
	push	ax	;@38475
	push	ss	;@38476
	lea	ax, [bp-0Ah]	;@38477
	push	ax	;@3847A
	push	ss	;@3847B
	lea	ax, [bp-0Ch]	;@3847C
	push	ax	;@3847F
	push	ss	;@38480
	lea	ax, [bp-10h]	;@38481
	push	ax	;@38484
	push	ss	;@38485
	push	ax	;@38486
	db	9Ah, 3Eh, 0, 40h, 2	; lcall 0x240, 0x3e	;@38487
	mov	ax, word ptr [bp-4]	;@3848C
	pop	si	;@3848F
	mov	sp, bp	;@38490
	pop	bp	;@38492
	retf	2	;@38493
IS_CONSTRUCTOR_CALL_AHEAD:	inc	bp	;@38496
	push	bp	;@38497
	mov	bp, sp	;@38498
	cmp	byte ptr ds:[64BCh], 0	;@3849A
	je	@@3	;@3849F
	cmp	word ptr ds:[60DEh], 31h	;@384A1
	jne	@@3	;@384A6
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@384A8
	cmp	word ptr ds:[847Ch], 1	;@384AD
	jne	@@3	;@384B2
	push	word ptr ds:[65A7h]	;@384B4
	db	9Ah, 2Ah, 0, 0B0h, 3	; lcall 0x3b0, 0x2a	;@384B8
	or	ax, ax	;@384BD
	je	@@1	;@384BF
	mov	ax, 1	;@384C1
	jmp	short @@2	;@384C4
@@1:	xor	ax, ax	;@384C6
@@2:	jmp	short @@4	;@384C8
@@3:	mov	al, 0	;@384CA
@@4:	pop	bp	;@384CC
	dec	bp	;@384CD
	ret	;@384CE
IS_CAST_AHEAD:	push	bp	;@384CF
	mov	bp, sp	;@384D0
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@384D2
	push	ds	;@384D7
	mov	ax, 847Ch	;@384D8
	push	ax	;@384DB
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@384DC
	mov	ah, 0	;@384E1
	or	ax, ax	;@384E3
	je	@@1	;@384E5
	cmp	word ptr ds:[847Ch], 2Bh	;@384E7
	jne	@@2	;@384EC
@@1:	mov	al, 0	;@384EE
	jmp	short @@4	;@384F0
@@2:	cmp	byte ptr ds:[64BCh], 0	;@384F2
	je	@@3	;@384F7
	mov	ax, 3	;@384F9
	push	ax	;@384FC
	db	9Ah, 20h, 0, 0B0h, 2	; lcall 0x2b0, 0x20	;@384FD
	jmp	short @@4	;@38502
@@3:	mov	al, 1	;@38504
@@4:	pop	bp	;@38506
	retf	;@38507
PARSE_CAST_TYPE:	push	bp	;@38508
	mov	bp, sp	;@38509
	dec	sp	;@3850B
	dec	sp	;@3850C
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3850D
	mov	ax, 3	;@38512
	push	ax	;@38515
	push	cs	;@38516
	call	X022_04	;@38517
	push	ax	;@3851A
	xor	ax, ax	;@3851B
	push	ax	;@3851D
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@3851E
	mov	word ptr [bp-2], ax	;@38523
	mov	ax, 2	;@38526
	push	ax	;@38529
	mov	ax, 0DDh	;@3852A
	push	ax	;@3852D
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@3852E
	mov	ax, word ptr [bp-2]	;@38533
	mov	sp, bp	;@38536
	pop	bp	;@38538
	retf	;@38539
PARSE_SIZEOF_TYPE:	inc	bp	;@3853A
	push	bp	;@3853B
	mov	bp, sp	;@3853C
	push	si	;@3853E
	push	di	;@3853F
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@38540
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@38545
	cmp	word ptr ds:[60DEh], 1	;@3854A
	jne	@@3	;@3854F
	push	ds	;@38551
	mov	ax, 847Ch	;@38552
	push	ax	;@38555
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@38556
	or	al, al	;@3855B
	je	@@3	;@3855D
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3855F
	mov	ax, 3	;@38564
	push	ax	;@38567
	push	cs	;@38568
	call	X022_04	;@38569
	mov	si, ax	;@3856C
	mov	es, word ptr ds:[65B6h]	;@3856E
	mov	bx, word ptr es:[si]	;@38572
	test	byte ptr [bx+9EAh], 14h	;@38575
	je	@@1	;@3857A
	test	byte ptr es:[si+2], 20h	;@3857C
	je	@@1	;@38581
	mov	si, word ptr es:[si+7]	;@38583
@@1:	push	si	;@38587
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@38588
	or	ax, dx	;@3858D
	jne	@@2	;@3858F
	mov	ax, 10Ah	;@38591
	push	ax	;@38594
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@38595
@@2:	push	word ptr ds:[66B4h]	;@3859A
	push	si	;@3859E
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3859F
	push	dx	;@385A4
	push	ax	;@385A5
	mov	es, word ptr ds:[65B6h]	;@385A6
	mov	bx, word ptr ds:[66B4h]	;@385AA
	push	word ptr es:[bx]	;@385AE
	call	dword ptr ds:[830Ch]	;@385B1
	push	dx	;@385B5
	push	ax	;@385B6
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@385B7
	mov	di, ax	;@385BC
	mov	ax, 2	;@385BE
	push	ax	;@385C1
	mov	ax, 0E9h	;@385C2
	push	ax	;@385C5
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@385C6
	jmp	short @@4	;@385CB
@@3:	xor	di, di	;@385CD
@@4:	mov	ax, di	;@385CF
	pop	di	;@385D1
	pop	si	;@385D2
	pop	bp	;@385D3
	dec	bp	;@385D4
	ret	;@385D5
PARSE_EXPRESSION_PREC:	inc	bp	;@385D6
	push	bp	;@385D7
	mov	bp, sp	;@385D8
	sub	sp, 18h	;@385DA
	push	si	;@385DD
	push	di	;@385DE
	mov	bx, word ptr ds:[60DEh]	;@385DF
	shl	bx, 1	;@385E3
	mov	ax, word ptr ds:[6616h]	;@385E5
	test	word ptr [bx+7D3h], ax	;@385E8
	jne	@@1	;@385EC
	mov	ax, 0CFh	;@385EE
	push	ax	;@385F1
	xor	ax, ax	;@385F2
	push	ax	;@385F4
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@385F5
	mov	word ptr [bp-0Ah], ax	;@385FA
	mov	byte ptr ds:[6694h], 1	;@385FD
	jmp	@@77	;@38602
@@1:	mov	ax, word ptr ds:[68E4h]	;@38605
	mov	word ptr [bp-12h], ax	;@38608
	mov	ax, word ptr ds:[68EEh]	;@3860B
	mov	word ptr [bp-10h], ax	;@3860E
	mov	ax, word ptr ds:[68E2h]	;@38611
	mov	word ptr [bp-14h], ax	;@38614
	mov	ax, word ptr ds:[68F0h]	;@38617
	mov	word ptr [bp-16h], ax	;@3861A
	call	INIT_EXPR_PARSER	;@3861D
	mov	word ptr [bp-2], 0	;@38620
	mov	word ptr [bp-4], 0	;@38625
	mov	word ptr [bp-6], 0	;@3862A
	mov	byte ptr [bp-0Dh], 1	;@3862F
@@2:	xor	di, di	;@38633
	mov	word ptr [bp-0Ch], 3	;@38635
	mov	si, word ptr ds:[60DEh]	;@3863A
	mov	byte ptr [bp-0Eh], 0	;@3863E
	mov	byte ptr [bp-7], 7Eh	;@38642
	mov	bx, si	;@38646
	dec	bx	;@38648
	cmp	bx, 71h	;@38649
	jbe	@@3	;@3864C
	jmp	@@57	;@3864E
@@3:	shl	bx, 1	;@38651
	jmp	word ptr cs:[bx+11B4h]	;@38653
	cmp	byte ptr ds:[64BCh], 0	;@38658
	je	@@8	;@3865D
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@3865F
	cmp	word ptr ds:[847Ch], 1	;@38664
	jne	@@8	;@38669
@@4:	db	9Ah, 25h, 0, 58h, 2	; lcall 0x258, 0x25	;@3866B
@@5:	mov	di, ax	;@38670
@@6:	mov	word ptr [bp-0Ch], 0	;@38672
@@7:	mov	byte ptr [bp-0Dh], 0	;@38677
	mov	byte ptr [bp-7], 2	;@3867B
	jmp	@@60	;@3867F
@@8:	mov	ax, 2Bh	;@38682
	push	ax	;@38685
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@38686
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3868B
	mov	byte ptr ds:[6694h], 1	;@38690
	jmp	@@60	;@38695
	db	9Ah, 89h, 0, 0D8h, 2	; lcall 0x2d8, 0x89	;@38698
	mov	di, ax	;@3869D
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3869F
	jmp	@@6	;@386A4
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@386A6
	cmp	word ptr ds:[847Ch], 69h	;@386AB
	jne	@@10	;@386B0
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@386B2
	mov	si, 63h	;@386B7
@@9:	mov	byte ptr [bp-7], 0Ah	;@386BA
	jmp	@@58	;@386BE
@@10:	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@386C1
	cmp	word ptr ds:[847Ch], 6Ch	;@386C6
	jne	@@11	;@386CB
	db	9Ah, 20h, 0, 58h, 2	; lcall 0x258, 0x20	;@386CD
	mov	di, ax	;@386D2
	mov	word ptr [bp-0Ch], 0	;@386D4
	mov	byte ptr [bp-7], 2	;@386D9
	mov	byte ptr [bp-0Dh], 0	;@386DD
	jmp	@@60	;@386E1
@@11:	call	IS_CONSTRUCTOR_CALL_AHEAD	;@386E4
	or	al, al	;@386E7
	je	@@12	;@386E9
	jmp	@@4	;@386EB
@@12:	cmp	byte ptr ds:[64BCh], 0	;@386EE
	je	@@13	;@386F3
	db	9Ah, 2Ah, 0, 58h, 2	; lcall 0x258, 0x2a	;@386F5
	jmp	short @@14	;@386FA
@@13:	call	PARSE_IDENTIFIER	;@386FC
@@14:	jmp	@@5	;@386FF
	db	0E9h, 6Bh, 0FFh, 0E9h, 6Ah, 0FFh	;@38702
	mov	word ptr [bp-0Ch], 0	;@38708
	cmp	word ptr ds:[612Eh], 0	;@3870D
	jne	@@15	;@38712
	mov	ax, 9Ah	;@38714
	push	ax	;@38717
	xor	ax, ax	;@38718
	push	ax	;@3871A
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@3871B
	jmp	short @@16	;@38720
@@15:	push	word ptr ds:[612Eh]	;@38722
	db	9Ah, 0BBh, 0, 38h, 2	; lcall 0x238, 0xbb	;@38726
@@16:	mov	di, ax	;@3872B
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3872D
	jmp	@@7	;@38732
	call	PARSE_LITERAL	;@38735
	jmp	@@5	;@38738
	db	9Ah, 20h, 0, 58h, 2	; lcall 0x258, 0x20	;@3873B
	jmp	@@5	;@38740
	mov	word ptr [bp-0Ch], 1	;@38743
	mov	byte ptr [bp-0Dh], 0	;@38748
@@17:	mov	al, byte ptr [si+1236h]	;@3874C
	jmp	@@36	;@38750
	mov	al, byte ptr [si+1236h]	;@38753
	mov	byte ptr [bp-7], al	;@38757
	mov	al, byte ptr ds:[64BCh]	;@3875A
	mov	ah, 0	;@3875D
	or	ax, ax	;@3875F
	jne	@@18	;@38761
	mov	ax, 0F2h	;@38763
	push	ax	;@38766
	mov	bx, si	;@38767
	shl	bx, 1	;@38769
	push	word ptr [bx+639Eh]	;@3876B
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@3876F
	push	dx	;@38774
	push	ax	;@38775
	xor	ax, ax	;@38776
	xor	dx, dx	;@38778
	push	ax	;@3877A
	push	dx	;@3877B
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@3877C
	mov	byte ptr ds:[6694h], 1	;@38781
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@38786
@@18:	cmp	byte ptr [bp-0Dh], 0	;@3878B
	je	@@20	;@3878F
	cmp	byte ptr ds:[64BCh], 0	;@38791
	je	@@19	;@38796
	mov	ax, 2Bh	;@38798
	push	ax	;@3879B
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@3879C
@@19:	mov	byte ptr ds:[6694h], 1	;@387A1
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@387A6
@@20:	jmp	@@58	;@387AB
@@21:	mov	byte ptr [bp-0Dh], 1	;@387AE
	jmp	short @@24	;@387B2
	call	PARSE_SIZEOF_TYPE	;@387B4
	mov	di, ax	;@387B7
	or	di, di	;@387B9
	jne	@@22	;@387BB
	mov	byte ptr [bp-0Eh], 1	;@387BD
	jmp	@@21	;@387C1
@@22:	mov	word ptr [bp-0Ch], 0	;@387C3
	mov	byte ptr [bp-0Dh], 0	;@387C8
	mov	byte ptr [bp-7], 2	;@387CC
	jmp	@@60	;@387D0
	cmp	byte ptr [bp+6], 0	;@387D3
	jne	@@23	;@387D7
	cmp	word ptr [bp-2], 0	;@387D9
	jne	@@23	;@387DD
	cmp	word ptr [bp-4], 0	;@387DF
	jne	@@23	;@387E3
	cmp	word ptr [bp-6], 0	;@387E5
	jne	@@23	;@387E9
	jmp	@@60	;@387EB
@@23:	mov	byte ptr [bp-0Dh], 1	;@387EE
	mov	al, byte ptr [si+1236h]	;@387F2
	mov	byte ptr [bp-7], al	;@387F6
	jmp	@@60	;@387F9
	inc	word ptr [bp-6]	;@387FC
	mov	byte ptr [bp-0Dh], 1	;@387FF
	jmp	@@17	;@38803
	cmp	byte ptr [bp-0Dh], 0	;@38806
	je	@@25	;@3880A
	push	cs	;@3880C
	call	IS_CAST_AHEAD	;@3880D
	or	al, al	;@38810
	je	@@25	;@38812
	mov	si, 61h	;@38814
	push	cs	;@38817
	call	PARSE_CAST_TYPE	;@38818
	mov	di, ax	;@3881B
	mov	byte ptr [bp-0Eh], 1	;@3881D
@@24:	mov	byte ptr [bp-7], 0Ah	;@38821
	jmp	@@60	;@38825
@@25:	cmp	byte ptr [bp-0Dh], 0	;@38828
	je	@@26	;@3882C
	mov	si, 1	;@3882E
	inc	word ptr [bp-2]	;@38831
	mov	al, byte ptr ds:[1237h]	;@38834
	jmp	@@36	;@38837
@@26:	mov	si, 5Fh	;@3883A
	mov	ax, 1	;@3883D
	push	ax	;@38840
	nop	;@38841
	push	cs	;@38842
	call	L38CB8	;@38843
	mov	di, ax	;@38846
	mov	word ptr [bp-0Ch], 2	;@38848
	mov	byte ptr [bp-7], 2	;@3884D
	jmp	@@60	;@38851
	cmp	word ptr [bp-2], 0	;@38854
	jne	@@29	;@38858
	cmp	word ptr [bp+4], 2	;@3885A
	je	@@27	;@3885E
	cmp	word ptr [bp+4], 4	;@38860
	jne	@@28	;@38864
@@27:	mov	byte ptr [bp-0Eh], 1	;@38866
	jmp	@@39	;@3886A
@@28:	mov	ax, 99h	;@3886D
	push	ax	;@38870
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@38871
	mov	byte ptr ds:[6694h], 1	;@38876
	jmp	@@39	;@3887B
	db	0E9h, 98h, 0	;@3887E
@@29:	dec	word ptr [bp-2]	;@38881
	mov	byte ptr [bp-0Dh], 0	;@38884
	mov	al, byte ptr [si+1236h]	;@38888
	mov	byte ptr [bp-7], al	;@3888C
	jmp	@@60	;@3888F
	inc	word ptr [bp-4]	;@38892
	cmp	byte ptr [bp-0Dh], 0	;@38895
	je	@@35	;@38899
	cmp	word ptr ds:[68F0h], 0	;@3889B
	jg	@@30	;@388A0
	mov	ax, 82h	;@388A2
	jmp	short @@31	;@388A5
@@30:	mov	ax, word ptr ds:[68F0h]	;@388A7
	dec	ax	;@388AA
	shl	ax, 1	;@388AB
	mov	bx, word ptr ds:[68E4h]	;@388AD
	add	bx, ax	;@388B1
	mov	es, word ptr ds:[68E6h]	;@388B3
	mov	ax, word ptr es:[bx]	;@388B7
@@31:	cmp	ax, 69h	;@388BA
	je	@@34	;@388BD
	cmp	word ptr ds:[68F0h], 0	;@388BF
	jg	@@32	;@388C4
	mov	ax, 82h	;@388C6
	jmp	short @@33	;@388C9
@@32:	mov	ax, word ptr ds:[68F0h]	;@388CB
	dec	ax	;@388CE
	shl	ax, 1	;@388CF
	mov	bx, word ptr ds:[68E4h]	;@388D1
	add	bx, ax	;@388D5
	mov	es, word ptr ds:[68E6h]	;@388D7
	mov	ax, word ptr es:[bx]	;@388DB
@@33:	cmp	ax, 63h	;@388DE
	jne	@@35	;@388E1
@@34:	mov	si, 60h	;@388E3
@@35:	mov	byte ptr [bp-0Dh], 1	;@388E6
	mov	al, byte ptr ds:[1239h]	;@388EA
@@36:	mov	byte ptr [bp-7], al	;@388ED
	jmp	@@60	;@388F0
	cmp	word ptr [bp-4], 0	;@388F3
	jne	@@40	;@388F7
	cmp	word ptr [bp+4], 2	;@388F9
	je	@@37	;@388FD
	cmp	word ptr [bp+4], 4	;@388FF
	jne	@@38	;@38903
@@37:	mov	byte ptr [bp-0Eh], 1	;@38905
	jmp	short @@39	;@38909
@@38:	mov	ax, 2Bh	;@3890B
	push	ax	;@3890E
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@3890F
	mov	byte ptr ds:[6694h], 1	;@38914
@@39:	mov	si, 82h	;@38919
	jmp	@@60	;@3891C
@@40:	dec	word ptr [bp-4]	;@3891F
	cmp	word ptr ds:[68F0h], 0	;@38922
	jg	@@41	;@38927
	mov	ax, 82h	;@38929
	jmp	short @@42	;@3892C
@@41:	mov	ax, word ptr ds:[68F0h]	;@3892E
	dec	ax	;@38931
	shl	ax, 1	;@38932
	mov	bx, word ptr ds:[68E4h]	;@38934
	add	bx, ax	;@38938
	mov	es, word ptr ds:[68E6h]	;@3893A
	mov	ax, word ptr es:[bx]	;@3893E
@@42:	cmp	ax, 60h	;@38941
	jne	@@43	;@38944
	mov	ax, 1	;@38946
	jmp	short @@44	;@38949
@@43:	xor	ax, ax	;@3894B
@@44:	mov	byte ptr [bp-0Dh], al	;@3894D
	mov	al, byte ptr [si+1236h]	;@38950
	mov	byte ptr [bp-7], al	;@38954
	jmp	@@60	;@38957
	cmp	word ptr [bp-6], 0	;@3895A
	jne	@@46	;@3895E
	cmp	word ptr [bp+4], 21h	;@38960
	jne	@@45	;@38964
	mov	byte ptr [bp-0Eh], 1	;@38966
	jmp	@@60	;@3896A
@@45:	mov	ax, 74h	;@3896D
	push	ax	;@38970
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@38971
	mov	byte ptr ds:[6694h], 1	;@38976
	jmp	@@60	;@3897B
@@46:	dec	word ptr [bp-6]	;@3897E
	mov	byte ptr [bp-0Dh], 1	;@38981
	mov	al, byte ptr ds:[1257h]	;@38985
	mov	byte ptr [bp-7], al	;@38988
	jmp	@@60	;@3898B
	mov	al, byte ptr [bp-0Dh]	;@3898E
	mov	ah, 0	;@38991
	or	ax, ax	;@38993
	jne	@@47	;@38995
	mov	si, 59h	;@38997
	jmp	short @@48	;@3899A
@@47:	mov	byte ptr [bp-7], 0Ah	;@3899C
	jmp	@@60	;@389A0
	mov	al, byte ptr [bp-0Dh]	;@389A3
	mov	ah, 0	;@389A6
	or	ax, ax	;@389A8
	jne	@@49	;@389AA
	mov	si, 5Ah	;@389AC
@@48:	mov	byte ptr [bp-7], 6	;@389AF
	jmp	@@60	;@389B3
@@49:	mov	byte ptr [bp-7], 0Ah	;@389B6
	jmp	@@60	;@389BA
	cmp	byte ptr [bp-0Dh], 0	;@389BD
	je	@@50	;@389C1
	mov	si, 5Bh	;@389C3
	mov	byte ptr [bp-7], 0Ah	;@389C6
	jmp	short @@51	;@389CA
@@50:	mov	al, byte ptr [si+1236h]	;@389CC
	mov	byte ptr [bp-7], al	;@389D0
@@51:	jmp	short @@58	;@389D3
	cmp	byte ptr [bp-0Dh], 0	;@389D5
	je	@@52	;@389D9
	mov	si, 5Ch	;@389DB
	mov	byte ptr [bp-7], 0Ah	;@389DE
	jmp	short @@53	;@389E2
@@52:	mov	al, byte ptr [si+1236h]	;@389E4
	mov	byte ptr [bp-7], al	;@389E8
@@53:	jmp	short @@58	;@389EB
	cmp	byte ptr [bp-0Dh], 0	;@389ED
	je	@@54	;@389F1
	mov	si, 5Dh	;@389F3
	mov	byte ptr [bp-7], 0Ah	;@389F6
	jmp	short @@55	;@389FA
@@54:	mov	al, byte ptr [si+1236h]	;@389FC
	mov	byte ptr [bp-7], al	;@38A00
@@55:	jmp	short @@58	;@38A03
	cmp	byte ptr [bp-0Dh], 0	;@38A05
	je	@@56	;@38A09
	mov	si, 5Eh	;@38A0B
	jmp	@@9	;@38A0E
@@56:	mov	al, byte ptr [si+1236h]	;@38A11
	mov	byte ptr [bp-7], al	;@38A15
	jmp	short @@58	;@38A18
	db	0EBh, 2Dh	;@38A1A
@@57:	mov	al, byte ptr [si+1236h]	;@38A1C
	mov	byte ptr [bp-7], al	;@38A20
	cmp	byte ptr [bp-0Dh], 0	;@38A23
	je	@@58	;@38A27
	mov	al, byte ptr [si+133Ch]	;@38A29
	mov	byte ptr [bp-7], al	;@38A2D
	cmp	byte ptr [bp-7], 7Ch	;@38A30
	jne	@@58	;@38A34
	mov	ax, 2Bh	;@38A36
	push	ax	;@38A39
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@38A3A
	mov	byte ptr ds:[6694h], 1	;@38A3F
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@38A44
@@58:	mov	byte ptr [bp-0Dh], 1	;@38A49
	jmp	short @@60	;@38A4D
@@59:	call	REDUCE_OPERATOR	;@38A4F
@@60:	mov	al, byte ptr ds:[6694h]	;@38A52
	mov	ah, 0	;@38A55
	or	ax, ax	;@38A57
	jne	@@63	;@38A59
	cmp	word ptr ds:[68F0h], 0	;@38A5B
	jg	@@61	;@38A60
	mov	ax, 82h	;@38A62
	jmp	short @@62	;@38A65
@@61:	mov	ax, word ptr ds:[68F0h]	;@38A67
	dec	ax	;@38A6A
	shl	ax, 1	;@38A6B
	mov	bx, word ptr ds:[68E4h]	;@38A6D
	add	bx, ax	;@38A71
	mov	es, word ptr ds:[68E6h]	;@38A73
	mov	ax, word ptr es:[bx]	;@38A77
@@62:	mov	bx, ax	;@38A7A
	mov	al, byte ptr [bx+12B9h]	;@38A7C
	cmp	al, byte ptr [bp-7]	;@38A80
	jbe	@@59	;@38A83
@@63:	cmp	byte ptr ds:[6694h], 0	;@38A85
	je	@@64	;@38A8A
	mov	byte ptr [bp-7], 7Eh	;@38A8C
	jmp	short @@73	;@38A90
@@64:	mov	ax, word ptr [bp-0Ch]	;@38A92
	or	ax, ax	;@38A95
	je	@@65	;@38A97
	cmp	ax, 1	;@38A99
	je	@@66	;@38A9C
	cmp	ax, 2	;@38A9E
	je	@@67	;@38AA1
	jmp	short @@70	;@38AA3
@@65:	jmp	short @@68	;@38AA5
@@66:	call	PARSE_MEMBER_OPERATOR	;@38AA7
	push	ax	;@38AAA
	jmp	short @@69	;@38AAB
@@67:	push	si	;@38AAD
	call	PUSH_OPERATOR	;@38AAE
@@68:	push	di	;@38AB1
@@69:	push	word ptr ds:[68EEh]	;@38AB2
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@38AB6
	mov	word ptr ds:[68EEh], ax	;@38ABB
	jmp	short @@73	;@38ABE
@@70:	cmp	byte ptr [bp-7], 7Eh	;@38AC0
	je	@@73	;@38AC4
	cmp	si, 82h	;@38AC6
	je	@@71	;@38ACA
	push	si	;@38ACC
	call	PUSH_OPERATOR	;@38ACD
@@71:	or	di, di	;@38AD0
	je	@@72	;@38AD2
	push	di	;@38AD4
	push	word ptr ds:[68EEh]	;@38AD5
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@38AD9
	mov	word ptr ds:[68EEh], ax	;@38ADE
@@72:	mov	al, byte ptr [bp-0Eh]	;@38AE1
	mov	ah, 0	;@38AE4
	or	ax, ax	;@38AE6
	jne	@@73	;@38AE8
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@38AEA
@@73:	cmp	byte ptr [bp-7], 7Eh	;@38AEF
	je	@@74	;@38AF3
	jmp	@@2	;@38AF5
@@74:	call	POP_OPERAND	;@38AF8
	mov	word ptr [bp-0Ah], ax	;@38AFB
	call	END_EXPR_PARSER	;@38AFE
	mov	ah, 0	;@38B01
	or	ax, ax	;@38B03
	jne	@@76	;@38B05
	mov	es, word ptr ds:[83A2h]	;@38B07
	mov	bx, word ptr [bp-0Ah]	;@38B0B
	cmp	word ptr es:[bx], 0	;@38B0E
	je	@@75	;@38B12
	mov	ax, 2Bh	;@38B14
	push	ax	;@38B17
	push	word ptr [bp-0Ah]	;@38B18
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@38B1B
	mov	word ptr [bp-0Ah], ax	;@38B20
@@75:	mov	byte ptr ds:[6694h], 1	;@38B23
@@76:	mov	ax, word ptr [bp-14h]	;@38B28
	mov	word ptr ds:[68E2h], ax	;@38B2B
	mov	ax, word ptr [bp-16h]	;@38B2E
	mov	word ptr ds:[68F0h], ax	;@38B31
	mov	ax, word ptr [bp-12h]	;@38B34
	mov	word ptr ds:[68E4h], ax	;@38B37
	mov	ax, word ptr [bp-10h]	;@38B3A
	mov	word ptr ds:[68EEh], ax	;@38B3D
@@77:	cmp	byte ptr ds:[6694h], 0	;@38B40
	je	@@86	;@38B45
@@78:	push	word ptr [bp+4]	;@38B47
	db	9Ah, 20h, 0, 88h, 2	; lcall 0x288, 0x20	;@38B4A
	cmp	word ptr ds:[60DEh], 2	;@38B4F
	jne	@@79	;@38B54
	mov	ax, word ptr [bp-2]	;@38B56
	dec	ax	;@38B59
	mov	word ptr [bp-2], ax	;@38B5A
@@79:	cmp	word ptr ds:[60DEh], 4	;@38B5D
	jne	@@80	;@38B62
	mov	ax, word ptr [bp-4]	;@38B64
	dec	ax	;@38B67
	mov	word ptr [bp-4], ax	;@38B68
@@80:	mov	ax, word ptr ds:[60DEh]	;@38B6B
	cmp	ax, word ptr [bp+4]	;@38B6E
	jne	@@83	;@38B71
	cmp	word ptr ds:[60DEh], 2	;@38B73
	jne	@@81	;@38B78
	cmp	word ptr [bp-2], 0	;@38B7A
	jg	@@82	;@38B7E
@@81:	cmp	word ptr ds:[60DEh], 4	;@38B80
	jne	@@83	;@38B85
	cmp	word ptr [bp-4], 0	;@38B87
	jle	@@83	;@38B8B
@@82:	mov	ax, 1	;@38B8D
	jmp	short @@84	;@38B90
@@83:	xor	ax, ax	;@38B92
@@84:	mov	byte ptr [bp-17h], al	;@38B94
	cmp	byte ptr [bp-17h], 0	;@38B97
	je	@@85	;@38B9B
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@38B9D
@@85:	cmp	byte ptr [bp-17h], 0	;@38BA2
	jne	@@78	;@38BA6
@@86:	mov	ax, word ptr [bp-0Ah]	;@38BA8
	pop	di	;@38BAB
	pop	si	;@38BAC
	mov	sp, bp	;@38BAD
	pop	bp	;@38BAF
	dec	bp	;@38BB0
	ret	4	;@38BB1
	db	6, 0Eh, 54h, 0Eh, 92h, 0Eh, 0F3h, 0Eh, 1Ch, 10h, 1Ch, 10h, 1Ch	;@38BB4
	db	10h, 0D3h, 0Dh, 98h, 0Ch, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h
	db	1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch
	db	10h, 1Ch, 10h, 0BDh, 0Fh, 5, 10h, 0EDh, 0Fh, 1Ch, 10h, 1Ch, 10h
	db	0D5h, 0Fh, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 0FCh, 0Dh, 5Ah
	db	0Fh, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h
	db	1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 0B4h, 0Dh, 8Eh, 0Fh, 0A3h
	db	0Fh, 43h, 0Dh, 43h, 0Dh, 0E4h, 0Ch, 35h, 0Dh, 35h, 0Dh, 35h, 0Dh
	db	1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 58h, 0Ch, 58h
	db	0Ch, 58h, 0Ch, 58h, 0Ch, 58h, 0Ch, 58h, 0Ch, 58h, 0Ch, 58h, 0Ch
	db	1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 58h, 0Ch, 1Ch, 10h, 1Ch, 10h, 1Ch
	db	10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h
	db	1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch
	db	10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h
	db	1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch, 10h, 1Ch
	db	10h, 1Ch, 10h, 53h, 0Dh, 35h, 0Dh, 53h, 0Dh, 0A6h, 0Ch, 1Ch, 10h
	db	0AEh, 0Dh, 1Ch, 10h, 1Ch, 10h, 3Bh, 0Dh, 0E4h, 0Ch, 1Ch, 10h, 1Ch
	db	10h, 1Ch, 10h, 1Ch, 10h, 8, 0Dh
X022_00:	push	bp	;@38C98
	mov	bp, sp	;@38C99
	mov	al, 0	;@38C9B
	push	ax	;@38C9D
	push	word ptr [bp+6]	;@38C9E
	call	PARSE_EXPRESSION_PREC	;@38CA1
	pop	bp	;@38CA4
	retf	2	;@38CA5
	push	bp	;@38CA8
	mov	bp, sp	;@38CA9
	mov	al, 1	;@38CAB
	push	ax	;@38CAD
	push	word ptr [bp+6]	;@38CAE
	call	PARSE_EXPRESSION_PREC	;@38CB1
	pop	bp	;@38CB4
	retf	2	;@38CB5
L38CB8:	push	bp	;@38CB8
	mov	bp, sp	;@38CB9
	push	si	;@38CBB
	push	di	;@38CBC
	xor	di, di	;@38CBD
	mov	ax, 1	;@38CBF
	push	ax	;@38CC2
	mov	ax, 0DAh	;@38CC3
	push	ax	;@38CC6
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@38CC7
	cmp	word ptr ds:[60DEh], 2	;@38CCC
	je	@@3	;@38CD1
	mov	al, 0	;@38CD3
	push	ax	;@38CD5
	mov	ax, 2	;@38CD6
	push	ax	;@38CD9
	call	PARSE_EXPRESSION_PREC	;@38CDA
	push	ax	;@38CDD
	xor	ax, ax	;@38CDE
	push	ax	;@38CE0
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@38CE1
	mov	di, ax	;@38CE6
	mov	si, di	;@38CE8
	jmp	short @@2	;@38CEA
@@1:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@38CEC
	mov	al, 0	;@38CF1
	push	ax	;@38CF3
	mov	ax, 2	;@38CF4
	push	ax	;@38CF7
	call	PARSE_EXPRESSION_PREC	;@38CF8
	push	ax	;@38CFB
	xor	ax, ax	;@38CFC
	push	ax	;@38CFE
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@38CFF
	mov	es, word ptr ds:[83A2h]	;@38D04
	mov	word ptr es:[si+0Ah], ax	;@38D08
	mov	si, word ptr es:[si+0Ah]	;@38D0C
@@2:	cmp	word ptr ds:[60DEh], 8	;@38D10
	je	@@1	;@38D15
	mov	es, word ptr ds:[83A2h]	;@38D17
	mov	word ptr es:[si+0Ah], 0	;@38D1B
@@3:	mov	ax, 2	;@38D21
	push	ax	;@38D24
	cmp	word ptr [bp+6], 0	;@38D25
	je	@@4	;@38D29
	mov	ax, 1Ah	;@38D2B
	jmp	short @@5	;@38D2E
@@4:	mov	ax, 0E9h	;@38D30
@@5:	push	ax	;@38D33
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@38D34
	mov	ax, di	;@38D39
	pop	di	;@38D3B
	pop	si	;@38D3C
	pop	bp	;@38D3D
	retf	2	;@38D3E
	push	bp	;@38D41
	mov	bp, sp	;@38D42
	xor	ax, ax	;@38D44
	mov	word ptr ds:[68E8h], ax	;@38D46
	mov	word ptr ds:[68EAh], ax	;@38D49
	mov	word ptr ds:[68ECh], 0	;@38D4C
	push	ds	;@38D52
	mov	ax, 68E6h	;@38D53
	push	ax	;@38D56
	xor	ax, ax	;@38D57
	push	ax	;@38D59
	db	9Ah, 7Bh, 1Dh, 10h, 0	; lcall 0x10, 0x1d7b	;@38D5A
	mov	word ptr ds:[68E4h], 0	;@38D5F
	mov	word ptr ds:[68EEh], 0	;@38D65
	mov	word ptr ds:[68E2h], 0	;@38D6B
	pop	bp	;@38D71
	retf	;@38D72
O090	ends

G38D73	segment byte public 'CODE'
	db	66h, 3, 0D8h, 2, 0C3h, 2, 0B2h, 2, 34h, 2, 2Dh, 2, 0BDh, 1, 7Fh	;@38D73
	db	1, 5, 1, 0CCh, 0, 0B0h, 0, 92h, 0, 6Eh, 0, 31h, 0, 22h, 0, 16h
	db	0, 0E8h, 7, 0D6h, 7, 62h, 7, 35h, 7, 28h, 7, 0C1h, 6, 0BAh, 6
	db	0ACh, 6, 97h, 6, 8Ah, 6, 83h, 6, 5Dh, 5, 4Ah, 5, 38h, 5, 1Bh, 5
	db	0Fh, 5, 43h, 4, 0F8h, 0Bh, 0C9h, 0Bh, 0BAh, 0Bh, 0A2h, 0Bh, 98h
	db	0Bh, 8Bh, 0Bh, 62h, 0Bh, 59h, 0Bh, 48h, 0Bh, 43h, 0Bh, 31h, 0Bh
	db	21h, 0Bh, 10h, 0Bh, 0, 0Bh, 0DFh, 0Ah, 0D5h, 0Ah, 0BBh, 0Ah, 0ABh
	db	0Ah, 8Ah, 0Ah, 66h, 0Ah, 59h, 0Ah, 1Ah, 0Ah, 0CEh, 9, 0A7h, 9
	db	9Eh, 9, 8Dh, 9, 5Fh, 9, 0FAh, 8, 0E3h, 8, 0CEh, 8, 0B7h, 8, 0A2h
	db	8, 97h, 8, 74h, 8, 5Dh, 8, 53h, 8, 45h, 8, 2Fh, 8, 74h, 0Fh, 12h
	db	0Fh, 74h, 0Eh, 0A9h, 0Dh, 9Fh, 0Dh, 89h, 0Dh, 7Fh, 0Dh, 72h, 0Dh
	db	3Eh, 0Dh, 30h, 0Dh, 29h, 0Dh, 1Eh, 0Dh, 0F8h, 0Ch, 0D0h, 0Ch, 0C4h
	db	0Ch, 0B5h, 0Ch, 0A9h, 0Ch, 0A2h, 0Ch, 9Bh, 0Ch, 8Eh, 0Ch, 89h
	db	0Ch, 6Eh, 0Ch, 62h, 0Ch, 5Dh, 13h, 37h, 13h, 2, 13h, 0EFh, 12h
	db	0E4h, 12h, 0CAh, 12h, 0A0h, 11h, 4Dh, 11h, 1Eh, 11h, 0EDh, 10h
	db	0DCh, 10h, 0B9h, 10h, 47h, 10h, 3Dh, 10h, 0, 0, 0, 0, 0
G38D73	ends

O091	segment para public 'CODE'
	assume	cs:O091
TOKEN_TO_OPERATOR:	push	bp	;@38E50
	mov	bp, sp	;@38E51
	push	si	;@38E53
	push	di	;@38E54
	mov	di, word ptr [bp+8]	;@38E55
	mov	al, byte ptr [di+13DCh]	;@38E58
	mov	ah, 0	;@38E5C
	mov	si, ax	;@38E5E
	mov	al, byte ptr [bp+6]	;@38E60
	mov	ah, 0	;@38E63
	or	ax, ax	;@38E65
	jne	@@1	;@38E67
	db	0EBh, 2Ah	; jmp short @@2	;@38E69
@@1:	mov	bx, si	;@38E6B
	sub	bx, 8	;@38E6D
	cmp	bx, 9	;@38E70
	db	77h, 20h	; ja @@2	;@38E73
	shl	bx, 1	;@38E75
	db	2Eh, 0FFh, 0A7h, 4Dh, 0	; jmp word ptr cs:[bx+4Dh]	;@38E77
	db	0B8h, 49h, 0	; mov ax, 49h	;@38E7C
	jmp	short @@3	;@38E7F
	mov	ax, 2Eh	;@38E81
	jmp	short @@3	;@38E84
	mov	ax, 31h	;@38E86
	jmp	short @@3	;@38E89
	mov	ax, 32h	;@38E8B
	jmp	short @@3	;@38E8E
	mov	ax, 42h	;@38E90
	jmp	short @@3	;@38E93
@@2:	mov	ax, si	;@38E95
@@3:	pop	di	;@38E97
	pop	si	;@38E98
	pop	bp	;@38E99
	retf	4	;@38E9A
	db	2Ch, 0, 31h, 0, 36h, 0, 45h, 0, 45h, 0, 45h, 0, 45h, 0, 3Bh, 0	;@38E9D
	db	45h, 0, 40h, 0
L38EB1:	push	bp	;@38EB1
	mov	bp, sp	;@38EB2
	push	si	;@38EB4
	push	ds	;@38EB5
	mov	ax, 83A2h	;@38EB6
	push	ax	;@38EB9
	mov	ax, 1Ah	;@38EBA
	push	ax	;@38EBD
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@38EBE
	mov	si, ax	;@38EC3
	push	word ptr ds:[83A2h]	;@38EC5
	push	si	;@38EC9
	xor	ax, ax	;@38ECA
	push	ax	;@38ECC
	mov	ax, 1Ah	;@38ECD
	push	ax	;@38ED0
	db	9Ah, 5, 0, 50h, 1	; lcall 0x150, 5	;@38ED1
	mov	es, word ptr ds:[83A2h]	;@38ED6
	mov	ax, word ptr ds:[65A1h]	;@38EDA
	mov	word ptr es:[si+14h], ax	;@38EDD
	mov	ax, word ptr ds:[65A3h]	;@38EE1
	mov	word ptr es:[si+16h], ax	;@38EE4
	mov	ax, word ptr ds:[65A5h]	;@38EE8
	mov	word ptr es:[si+18h], ax	;@38EEB
	mov	ax, si	;@38EEF
	pop	si	;@38EF1
	pop	bp	;@38EF2
	retf	;@38EF3
	push	bp	;@38EF4
	mov	bp, sp	;@38EF5
	mov	word ptr ds:[83A8h], 0	;@38EF7
	mov	word ptr ds:[83A6h], 2	;@38EFD
	pop	bp	;@38F03
	retf	;@38F04
X023_20:	push	bp	;@38F05
	mov	bp, sp	;@38F06
	dec	sp	;@38F08
	dec	sp	;@38F09
	push	si	;@38F0A
	push	di	;@38F0B
	mov	si, word ptr [bp+6]	;@38F0C
	xor	di, di	;@38F0F
@@1:	or	si, si	;@38F11
	jne	@@2	;@38F13
	or	di, di	;@38F15
	je	@@5	;@38F17
	mov	si, di	;@38F19
	mov	es, word ptr ds:[83A2h]	;@38F1B
	mov	di, word ptr es:[si+0Ch]	;@38F1F
	mov	word ptr es:[si+0Ch], 0	;@38F23
@@2:	mov	es, word ptr ds:[83A2h]	;@38F29
	mov	bx, word ptr es:[si]	;@38F2D
	test	byte ptr [bx+788h], 4	;@38F30
	je	@@3	;@38F35
	push	ds	;@38F37
	mov	ax, 83A2h	;@38F38
	push	ax	;@38F3B
	push	si	;@38F3C
	db	9Ah, 34h, 0, 0E0h, 3	; lcall 0x3e0, 0x34	;@38F3D
	xor	si, si	;@38F42
	jmp	@@1	;@38F44
@@3:	mov	es, word ptr ds:[83A2h]	;@38F46
	cmp	word ptr es:[si+0Ch], 0	;@38F4A
	je	@@4	;@38F4F
	mov	ax, word ptr es:[si+0Ch]	;@38F51
	mov	word ptr [bp-2], ax	;@38F55
	mov	word ptr es:[si+0Ch], di	;@38F58
	mov	di, si	;@38F5C
	mov	si, word ptr [bp-2]	;@38F5E
	jmp	@@1	;@38F61
@@4:	mov	word ptr [bp-2], si	;@38F63
	mov	es, word ptr ds:[83A2h]	;@38F66
	mov	si, word ptr es:[si+0Ah]	;@38F6A
	push	ds	;@38F6E
	mov	ax, 83A2h	;@38F6F
	push	ax	;@38F72
	push	word ptr [bp-2]	;@38F73
	db	9Ah, 34h, 0, 0E0h, 3	; lcall 0x3e0, 0x34	;@38F76
	jmp	@@1	;@38F7B
@@5:	pop	di	;@38F7D
	pop	si	;@38F7E
	mov	sp, bp	;@38F7F
	pop	bp	;@38F81
	retf	2	;@38F82
X023_1D:	push	bp	;@38F85
	mov	bp, sp	;@38F86
	push	ds	;@38F88
	mov	ax, 83A2h	;@38F89
	push	ax	;@38F8C
	push	word ptr [bp+6]	;@38F8D
	db	9Ah, 34h, 0, 0E0h, 3	; lcall 0x3e0, 0x34	;@38F90
	pop	bp	;@38F95
	retf	2	;@38F96
X023_02:	push	bp	;@38F99
	mov	bp, sp	;@38F9A
	push	si	;@38F9C
	push	cs	;@38F9D
	call	L38EB1	;@38F9E
	mov	si, ax	;@38FA1
	mov	es, word ptr ds:[83A2h]	;@38FA3
	mov	word ptr es:[si], 2Bh	;@38FA7
	mov	ax, word ptr ds:[64BAh]	;@38FAC
	mov	word ptr es:[si+8], ax	;@38FAF
	mov	ax, word ptr [bp+8]	;@38FB3
	mov	word ptr es:[si+0Ch], ax	;@38FB6
	mov	ax, word ptr [bp+6]	;@38FBA
	mov	word ptr es:[si+0Ah], ax	;@38FBD
	mov	ax, si	;@38FC1
	pop	si	;@38FC3
	pop	bp	;@38FC4
	retf	4	;@38FC5
	push	bp	;@38FC8
	mov	bp, sp	;@38FC9
	push	si	;@38FCB
	push	cs	;@38FCC
	call	L38EB1	;@38FCD
	mov	si, ax	;@38FD0
	mov	es, word ptr ds:[83A2h]	;@38FD2
	mov	word ptr es:[si], 2	;@38FD6
	mov	ax, word ptr [bp+0Ah]	;@38FDB
	mov	word ptr es:[si+8], ax	;@38FDE
	mov	byte ptr es:[si+6], 1	;@38FE2
	mov	ax, word ptr [bp+8]	;@38FE7
	mov	dx, word ptr [bp+6]	;@38FEA
	mov	word ptr es:[si+0Ch], ax	;@38FED
	mov	word ptr es:[si+0Ah], dx	;@38FF1
	mov	ax, si	;@38FF5
	pop	si	;@38FF7
	pop	bp	;@38FF8
	retf	6	;@38FF9
	push	bp	;@38FFC
	mov	bp, sp	;@38FFD
	push	si	;@38FFF
	push	cs	;@39000
	call	L38EB1	;@39001
	mov	si, ax	;@39004
	mov	es, word ptr ds:[83A2h]	;@39006
	mov	word ptr es:[si], 3	;@3900A
	mov	ax, word ptr [bp+0Ah]	;@3900F
	mov	word ptr es:[si+8], ax	;@39012
	mov	byte ptr es:[si+6], 1	;@39016
	push	word ptr ds:[83A2h]	;@3901B
	mov	ax, si	;@3901F
	add	ax, 0Ah	;@39021
	push	ax	;@39024
	push	word ptr [bp+8]	;@39025
	push	word ptr [bp+6]	;@39028
	mov	ax, 0Ah	;@3902B
	push	ax	;@3902E
	db	9Ah, 3, 0, 68h, 1	; lcall 0x168, 3	;@3902F
	mov	ax, si	;@39034
	pop	si	;@39036
	pop	bp	;@39037
	retf	6	;@39038
X023_17:	push	bp	;@3903B
	mov	bp, sp	;@3903C
	push	si	;@3903E
	push	cs	;@3903F
	call	L38EB1	;@39040
	mov	si, ax	;@39043
	mov	es, word ptr ds:[83A2h]	;@39045
	mov	word ptr es:[si], 1	;@39049
	mov	ax, word ptr [bp+6]	;@3904E
	mov	word ptr es:[si+0Ah], ax	;@39051
	mov	word ptr es:[si+0Ch], 0	;@39055
	mov	word ptr es:[si+0Eh], 0	;@3905B
	mov	ax, si	;@39061
	pop	si	;@39063
	pop	bp	;@39064
	retf	2	;@39065
X023_10:	push	bp	;@39068
	mov	bp, sp	;@39069
	push	si	;@3906B
	push	cs	;@3906C
	call	L38EB1	;@3906D
	mov	si, ax	;@39070
	mov	es, word ptr ds:[83A2h]	;@39072
	mov	word ptr es:[si], 38h	;@39076
	mov	ax, word ptr [bp+8]	;@3907B
	mov	word ptr es:[si+0Ah], ax	;@3907E
	mov	word ptr es:[si+0Ch], 0	;@39082
	mov	word ptr es:[si+0Eh], 0	;@39088
	mov	ax, word ptr [bp+6]	;@3908E
	mov	word ptr es:[si+10h], ax	;@39091
	mov	ax, si	;@39095
	pop	si	;@39097
	pop	bp	;@39098
	retf	4	;@39099
X023_13:	push	bp	;@3909C
	mov	bp, sp	;@3909D
	push	si	;@3909F
	push	cs	;@390A0
	call	L38EB1	;@390A1
	mov	si, ax	;@390A4
	mov	es, word ptr ds:[83A2h]	;@390A6
	mov	word ptr es:[si], 4Ah	;@390AA
	mov	ax, word ptr [bp+6]	;@390AF
	mov	word ptr es:[si+0Ah], ax	;@390B2
	mov	word ptr es:[si+0Ch], 0	;@390B6
	mov	ax, si	;@390BC
	pop	si	;@390BE
	pop	bp	;@390BF
	retf	2	;@390C0
	push	bp	;@390C3
	mov	bp, sp	;@390C4
	push	si	;@390C6
	push	di	;@390C7
	mov	di, word ptr [bp+0Ch]	;@390C8
	push	cs	;@390CB
	call	L38EB1	;@390CC
	mov	si, ax	;@390CF
	mov	es, word ptr ds:[83A2h]	;@390D1
	mov	byte ptr es:[si+6], 1	;@390D5
	mov	word ptr es:[si], 39h	;@390DA
	add	ax, 14h	;@390DF
	push	word ptr ds:[83A2h]	;@390E2
	push	ax	;@390E6
	lea	ax, [bp+6]	;@390E7
	push	ss	;@390EA
	push	ax	;@390EB
	mov	cx, 6	;@390EC
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@390EF
	mov	es, word ptr ds:[7AC0h]	;@390F4
	mov	ax, word ptr es:[di+8]	;@390F8
	mov	es, word ptr ds:[83A2h]	;@390FC
	mov	word ptr es:[si+8], ax	;@39100
	mov	es, word ptr ds:[7AC0h]	;@39104
	mov	ax, word ptr es:[di+6]	;@39108
	mov	es, word ptr ds:[83A2h]	;@3910C
	mov	word ptr es:[si+0Ah], ax	;@39110
	mov	byte ptr es:[si+0Ch], 0	;@39114
	mov	byte ptr es:[si+0Dh], 0	;@39119
	mov	es, word ptr ds:[7AC0h]	;@3911E
	mov	ax, word ptr es:[di+2]	;@39122
	mov	es, word ptr ds:[83A2h]	;@39126
	mov	word ptr es:[si+0Eh], ax	;@3912A
	mov	es, word ptr ds:[7AC0h]	;@3912E
	test	byte ptr es:[di+4], 40h	;@39132
	je	@@1	;@39137
	mov	es, word ptr ds:[83A2h]	;@39139
	or	byte ptr es:[si+6], 4	;@3913D
	mov	es, word ptr ds:[7AC0h]	;@39142
	mov	al, byte ptr es:[di+5]	;@39146
	and	al, 7	;@3914A
	mov	es, word ptr ds:[83A2h]	;@3914C
	mov	byte ptr es:[si+0Ch], al	;@39150
	mov	es, word ptr ds:[7AC0h]	;@39154
	mov	al, byte ptr es:[di+5]	;@39158
	mov	ah, 0	;@3915C
	sar	ax, 1	;@3915E
	sar	ax, 1	;@39160
	sar	ax, 1	;@39162
	mov	es, word ptr ds:[83A2h]	;@39164
	mov	byte ptr es:[si+0Dh], al	;@39168
@@1:	mov	es, word ptr ds:[7AC0h]	;@3916C
	mov	ax, word ptr es:[di+8]	;@39170
	mov	es, word ptr ds:[83A2h]	;@39174
	mov	word ptr es:[si+8], ax	;@39178
	mov	ax, si	;@3917C
	pop	di	;@3917E
	pop	si	;@3917F
	pop	bp	;@39180
	retf	8	;@39181
X023_15:	push	bp	;@39184
	mov	bp, sp	;@39185
	push	si	;@39187
	push	cs	;@39188
	call	L38EB1	;@39189
	mov	si, ax	;@3918C
	mov	es, word ptr ds:[83A2h]	;@3918E
	mov	word ptr es:[si], 7	;@39192
	mov	word ptr es:[si+0Ah], 0	;@39197
	mov	word ptr es:[si+0Ch], 0	;@3919D
	mov	word ptr es:[si+0Eh], 0	;@391A3
	mov	ax, word ptr ds:[60E4h]	;@391A9
	mov	word ptr es:[si+8], ax	;@391AC
	mov	byte ptr es:[si+6], 1	;@391B0
	mov	ax, 1Bh	;@391B5
	push	ax	;@391B8
	push	si	;@391B9
	nop	;@391BA
	push	cs	;@391BB
	call	X023_0E	;@391BC
	mov	si, ax	;@391BF
	push	word ptr ds:[60E4h]	;@391C1
	xor	ax, ax	;@391C5
	push	ax	;@391C7
	mov	al, 0	;@391C8
	push	ax	;@391CA
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@391CB
	mov	es, word ptr ds:[83A2h]	;@391D0
	mov	word ptr es:[si+8], ax	;@391D4
	mov	byte ptr es:[si+6], 1	;@391D8
	mov	ax, si	;@391DD
	pop	si	;@391DF
	pop	bp	;@391E0
	retf	;@391E1
X023_0E:	push	bp	;@391E2
	mov	bp, sp	;@391E3
	push	si	;@391E5
	push	cs	;@391E6
	call	L38EB1	;@391E7
	mov	si, ax	;@391EA
	mov	es, word ptr ds:[83A2h]	;@391EC
	mov	byte ptr es:[si+6], 20h	;@391F0
	push	word ptr [bp+8]	;@391F5
	mov	al, 1	;@391F8
	push	ax	;@391FA
	push	cs	;@391FB
	call	TOKEN_TO_OPERATOR	;@391FC
	mov	es, word ptr ds:[83A2h]	;@391FF
	mov	word ptr es:[si], ax	;@39203
	mov	ax, word ptr [bp+6]	;@39206
	mov	word ptr es:[si+0Ah], ax	;@39209
	mov	word ptr es:[si+0Ch], 0	;@3920D
	mov	ax, si	;@39213
	pop	si	;@39215
	pop	bp	;@39216
	retf	4	;@39217
X023_05:	push	bp	;@3921A
	mov	bp, sp	;@3921B
	push	si	;@3921D
	push	cs	;@3921E
	call	L38EB1	;@3921F
	mov	si, ax	;@39222
	mov	es, word ptr ds:[83A2h]	;@39224
	mov	byte ptr es:[si+6], 20h	;@39228
	push	word ptr [bp+0Ah]	;@3922D
	mov	al, 0	;@39230
	push	ax	;@39232
	push	cs	;@39233
	call	TOKEN_TO_OPERATOR	;@39234
	mov	es, word ptr ds:[83A2h]	;@39237
	mov	word ptr es:[si], ax	;@3923B
	mov	ax, word ptr [bp+8]	;@3923E
	mov	word ptr es:[si+0Ah], ax	;@39241
	mov	ax, word ptr [bp+6]	;@39245
	mov	word ptr es:[si+0Ch], ax	;@39248
	mov	ax, si	;@3924C
	pop	si	;@3924E
	pop	bp	;@3924F
	retf	6	;@39250
X023_0F:	push	bp	;@39253
	mov	bp, sp	;@39254
	push	si	;@39256
	mov	ax, 21h	;@39257
	push	ax	;@3925A
	push	word ptr [bp+8]	;@3925B
	push	word ptr [bp+6]	;@3925E
	push	cs	;@39261
	call	X023_05	;@39262
	mov	si, ax	;@39265
	push	word ptr [bp+0Ch]	;@39267
	push	word ptr [bp+0Ah]	;@3926A
	push	si	;@3926D
	push	cs	;@3926E
	call	X023_05	;@3926F
	mov	si, ax	;@39272
	pop	si	;@39274
	pop	bp	;@39275
	retf	8	;@39276
X023_12:	push	bp	;@39279
	mov	bp, sp	;@3927A
	push	si	;@3927C
	push	di	;@3927D
	mov	di, word ptr [bp+6]	;@3927E
	push	cs	;@39281
	call	L38EB1	;@39282
	mov	si, ax	;@39285
	mov	es, word ptr ds:[83A2h]	;@39287
	mov	word ptr es:[si], 35h	;@3928B
	mov	word ptr es:[si+0Ah], di	;@39290
	mov	word ptr es:[si+0Ch], 0	;@39294
	mov	ax, word ptr [bp+8]	;@3929A
	mov	word ptr es:[si+8], ax	;@3929D
	or	di, di	;@392A1
	je	@@1	;@392A3
	mov	ax, si	;@392A5
	add	ax, 14h	;@392A7
	push	word ptr ds:[83A2h]	;@392AA
	push	ax	;@392AE
	mov	ax, di	;@392AF
	add	ax, 14h	;@392B1
	push	word ptr ds:[83A2h]	;@392B4
	push	ax	;@392B8
	mov	cx, 6	;@392B9
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@392BC
@@1:	mov	ax, si	;@392C1
	pop	di	;@392C3
	pop	si	;@392C4
	pop	bp	;@392C5
	retf	4	;@392C6
X023_14:	push	bp	;@392C9
	mov	bp, sp	;@392CA
	push	si	;@392CC
	push	di	;@392CD
	push	cs	;@392CE
	call	L38EB1	;@392CF
	mov	di, ax	;@392D2
	mov	es, word ptr ds:[83A2h]	;@392D4
	mov	word ptr es:[di], 36h	;@392D8
	mov	ax, word ptr [bp+10h]	;@392DD
	mov	word ptr es:[di+0Ah], ax	;@392E0
	xor	si, si	;@392E4
	cmp	word ptr [bp+6], 0	;@392E6
	je	@@1	;@392EA
	push	word ptr [bp+6]	;@392EC
	push	si	;@392EF
	push	cs	;@392F0
	call	X023_02	;@392F1
	mov	si, ax	;@392F4
@@1:	cmp	word ptr [bp+8], 0	;@392F6
	je	@@2	;@392FA
	push	word ptr [bp+8]	;@392FC
	push	si	;@392FF
	push	cs	;@39300
	call	X023_02	;@39301
	mov	si, ax	;@39304
@@2:	cmp	word ptr [bp+0Ah], 0	;@39306
	je	@@3	;@3930A
	push	word ptr [bp+0Ah]	;@3930C
	push	si	;@3930F
	push	cs	;@39310
	call	X023_02	;@39311
	mov	si, ax	;@39314
@@3:	cmp	word ptr [bp+0Ch], 0	;@39316
	je	@@4	;@3931A
	push	word ptr [bp+0Ch]	;@3931C
	push	si	;@3931F
	push	cs	;@39320
	call	X023_02	;@39321
	mov	si, ax	;@39324
@@4:	cmp	word ptr [bp+0Eh], 0	;@39326
	je	@@5	;@3932A
	push	word ptr [bp+0Eh]	;@3932C
	push	si	;@3932F
	push	cs	;@39330
	call	X023_02	;@39331
	mov	si, ax	;@39334
@@5:	mov	es, word ptr ds:[83A2h]	;@39336
	mov	word ptr es:[di+0Ch], si	;@3933A
	mov	ax, di	;@3933E
	pop	di	;@39340
	pop	si	;@39341
	pop	bp	;@39342
	retf	0Ch	;@39343
	push	bp	;@39346
	mov	bp, sp	;@39347
	sub	sp, 4	;@39349
	push	si	;@3934C
	mov	si, word ptr [bp+6]	;@3934D
	mov	ax, word ptr ds:[6654h]	;@39350
	mov	word ptr [bp-2], ax	;@39353
	mov	es, word ptr ds:[662Ch]	;@39356
	test	byte ptr es:[si+6], 10h	;@3935A
	je	@@6	;@3935F
	mov	bx, word ptr es:[si]	;@39361
	mov	ax, word ptr es:[bx+4]	;@39364
	jmp	short @@7	;@39368
@@6:	xor	ax, ax	;@3936A
@@7:	mov	word ptr ds:[6654h], ax	;@3936C
	mov	ax, 1Dh	;@3936F
	push	ax	;@39372
	push	si	;@39373
	push	cs	;@39374
	call	X023_17	;@39375
	push	ax	;@39378
	push	cs	;@39379
	call	X023_0E	;@3937A
	push	ax	;@3937D
	xor	ax, ax	;@3937E
	push	ax	;@39380
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@39381
	push	ax	;@39386
	mov	al, 0	;@39387
	push	ax	;@39389
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@3938A
	mov	word ptr [bp-4], ax	;@3938F
	mov	es, word ptr ds:[662Ch]	;@39392
	or	byte ptr es:[si+6], 4	;@39396
	cmp	byte ptr ds:[64BCh], 0	;@3939B
	je	@@8	;@393A0
	mov	bx, word ptr es:[si+4]	;@393A2
	mov	es, word ptr ds:[65B6h]	;@393A6
	cmp	word ptr es:[bx], 12h	;@393AA
	jne	@@8	;@393AE
	push	si	;@393B0
	db	9Ah, 52h, 0, 38h, 2	; lcall 0x238, 0x52	;@393B1
@@8:	mov	ax, word ptr [bp-2]	;@393B6
	mov	word ptr ds:[6654h], ax	;@393B9
	mov	ax, word ptr [bp-4]	;@393BC
	pop	si	;@393BF
	mov	sp, bp	;@393C0
	pop	bp	;@393C2
	retf	2	;@393C3
GENERATE_TEMP_NAME:	push	bp	;@393C6
	mov	bp, sp	;@393C7
	sub	sp, 18h	;@393C9
	push	si	;@393CC
	lea	ax, [bp-18h]	;@393CD
	mov	word ptr [bp-2], ss	;@393D0
	mov	word ptr [bp-4], ax	;@393D3
	mov	ax, word ptr ds:[65F0h]	;@393D6
	inc	word ptr ds:[65F0h]	;@393D9
	mov	si, ax	;@393DD
	les	bx, dword ptr [bp-4]	;@393DF
	mov	byte ptr es:[bx], 5Fh	;@393E2
	inc	word ptr [bp-4]	;@393E6
	les	bx, dword ptr [bp-4]	;@393E9
	mov	byte ptr es:[bx], 24h	;@393EC
	inc	word ptr [bp-4]	;@393F0
@@1:	mov	ax, si	;@393F3
	mov	bx, 1Ah	;@393F5
	xor	dx, dx	;@393F8
	div	bx	;@393FA
	add	dl, 41h	;@393FC
	les	bx, dword ptr [bp-4]	;@393FF
	mov	byte ptr es:[bx], dl	;@39402
	inc	word ptr [bp-4]	;@39405
	mov	bx, 1Ah	;@39408
	mov	ax, si	;@3940B
	xor	dx, dx	;@3940D
	div	bx	;@3940F
	mov	si, ax	;@39411
	or	si, si	;@39413
	jne	@@1	;@39415
	les	bx, dword ptr [bp-4]	;@39417
	mov	byte ptr es:[bx], 0	;@3941A
	push	ss	;@3941E
	lea	ax, [bp-18h]	;@3941F
	push	ax	;@39422
	xor	ax, ax	;@39423
	push	ax	;@39425
	db	9Ah, 20h, 0, 40h, 3	; lcall 0x340, 0x20	;@39426
	pop	si	;@3942B
	mov	sp, bp	;@3942C
	pop	bp	;@3942E
	retf	;@3942F
X023_0D:	push	bp	;@39430
	mov	bp, sp	;@39431
	push	si	;@39433
	push	cs	;@39434
	call	GENERATE_TEMP_NAME	;@39435
	push	ax	;@39438
	mov	ax, 5	;@39439
	push	ax	;@3943C
	db	9Ah, 0B6h, 0, 28h, 3	; lcall 0x328, 0xb6	;@3943D
	mov	si, ax	;@39442
	mov	es, word ptr ds:[662Ch]	;@39444
	mov	ax, word ptr [bp+8]	;@39448
	mov	word ptr es:[si+4], ax	;@3944B
	mov	byte ptr es:[si+6], 22h	;@3944F
	mov	word ptr es:[si+8], 0	;@39454
	cmp	byte ptr [bp+6], 0	;@3945A
	je	@@1	;@3945E
	or	byte ptr es:[si+6], 5	;@39460
@@1:	mov	es, word ptr ds:[662Ch]	;@39465
	mov	al, byte ptr es:[si+7]	;@39469
	and	al, 7	;@3946D
	push	ax	;@3946F
	mov	ax, word ptr ds:[65B4h]	;@39470
	cmp	ax, word ptr ds:[65DCh]	;@39473
	jne	@@2	;@39477
	mov	al, 3	;@39479
	jmp	short @@3	;@3947B
@@2:	mov	al, 4	;@3947D
@@3:	and	al, 1Fh	;@3947F
	shl	al, 1	;@39481
	shl	al, 1	;@39483
	shl	al, 1	;@39485
	pop	dx	;@39487
	or	dl, al	;@39488
	mov	es, word ptr ds:[662Ch]	;@3948A
	mov	byte ptr es:[si+7], dl	;@3948E
	push	si	;@39492
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@39493
	push	ax	;@39498
	cmp	byte ptr [bp+6], 0	;@39499
	je	@@4	;@3949D
	mov	ax, word ptr ds:[88E4h]	;@3949F
	jmp	short @@5	;@394A2
@@4:	mov	ax, word ptr ds:[886Eh]	;@394A4
@@5:	push	ax	;@394A7
	call	dword ptr ds:[835Ch]	;@394A8
	mov	al, 1	;@394AC
	push	ax	;@394AE
	db	9Ah, 0D4h, 0, 28h, 3	; lcall 0x328, 0xd4	;@394AF
	mov	ax, si	;@394B4
	pop	si	;@394B6
	pop	bp	;@394B7
	retf	4	;@394B8
X023_04:	push	bp	;@394BB
	mov	bp, sp	;@394BC
	push	si	;@394BE
	cmp	byte ptr ds:[65CAh], 0	;@394BF
	je	@@2	;@394C4
	mov	bx, word ptr ds:[65B4h]	;@394C6
	mov	es, word ptr ds:[7A46h]	;@394CA
	mov	ax, word ptr es:[bx+2]	;@394CE
	cmp	ax, word ptr ds:[6126h]	;@394D2
	je	@@2	;@394D6
	mov	al, 0	;@394D8
	push	ax	;@394DA
	db	9Ah, 52h, 0, 28h, 3	; lcall 0x328, 0x52	;@394DB
	cmp	word ptr ds:[64B0h], 0	;@394E0
	je	@@1	;@394E5
	mov	es, word ptr ds:[7A46h]	;@394E7
	mov	bx, word ptr ds:[65B4h]	;@394EB
	mov	bx, word ptr es:[bx]	;@394EF
	mov	ax, word ptr es:[bx+8]	;@394F2
	mov	bx, word ptr ds:[65B4h]	;@394F6
	mov	word ptr es:[bx+8], ax	;@394FA
	jmp	short @@2	;@394FE
@@1:	db	9Ah, 43h, 0, 0D0h, 1	; lcall 0x1d0, 0x43	;@39500
@@2:	push	cs	;@39505
	call	GENERATE_TEMP_NAME	;@39506
	push	ax	;@39509
	mov	ax, 5	;@3950A
	push	ax	;@3950D
	db	9Ah, 0B6h, 0, 28h, 3	; lcall 0x328, 0xb6	;@3950E
	mov	si, ax	;@39513
	mov	es, word ptr ds:[662Ch]	;@39515
	mov	ax, word ptr [bp+6]	;@39519
	mov	word ptr es:[si+4], ax	;@3951C
	or	byte ptr es:[si+6], 26h	;@39520
	mov	al, byte ptr es:[si+7]	;@39525
	and	al, 7	;@39529
	or	al, 28h	;@3952B
	mov	byte ptr es:[si+7], al	;@3952D
	mov	word ptr es:[si+8], 0	;@39531
	push	si	;@39537
	db	9Ah, 48h, 0, 0D0h, 1	; lcall 0x1d0, 0x48	;@39538
	mov	ax, si	;@3953D
	pop	si	;@3953F
	pop	bp	;@39540
	retf	2	;@39541
EXPR_HAS_ERROR:	push	bp	;@39544
	mov	bp, sp	;@39545
	push	si	;@39547
	mov	si, word ptr [bp+6]	;@39548
	or	si, si	;@3954B
	jne	@@2	;@3954D
@@1:	mov	al, 0	;@3954F
	jmp	short @@7	;@39551
@@2:	mov	es, word ptr ds:[83A2h]	;@39553
	cmp	word ptr es:[si], 0	;@39557
	jne	@@3	;@3955B
	mov	al, 1	;@3955D
	jmp	short @@7	;@3955F
@@3:	mov	es, word ptr ds:[83A2h]	;@39561
	mov	bx, word ptr es:[si]	;@39565
	test	byte ptr [bx+788h], 4	;@39568
	je	@@4	;@3956D
	jmp	@@1	;@3956F
@@4:	mov	es, word ptr ds:[83A2h]	;@39571
	push	word ptr es:[si+0Ah]	;@39575
	push	cs	;@39579
	call	EXPR_HAS_ERROR	;@3957A
	or	al, al	;@3957D
	jne	@@5	;@3957F
	mov	es, word ptr ds:[83A2h]	;@39581
	push	word ptr es:[si+0Ch]	;@39585
	push	cs	;@39589
	call	EXPR_HAS_ERROR	;@3958A
	or	al, al	;@3958D
	je	@@6	;@3958F
@@5:	mov	ax, 1	;@39591
	jmp	short @@7	;@39594
@@6:	xor	ax, ax	;@39596
@@7:	pop	si	;@39598
	pop	bp	;@39599
	retf	2	;@3959A
X023_21:	push	bp	;@3959D
	mov	bp, sp	;@3959E
	push	si	;@395A0
	push	di	;@395A1
	mov	di, word ptr [bp+10h]	;@395A2
	mov	si, word ptr [bp+6]	;@395A5
	or	di, di	;@395A8
	je	@@3	;@395AA
	push	si	;@395AC
	push	cs	;@395AD
	call	EXPR_HAS_ERROR	;@395AE
	mov	ah, 0	;@395B1
	or	ax, ax	;@395B3
	jne	@@3	;@395B5
	or	si, si	;@395B7
	je	@@1	;@395B9
	mov	es, word ptr ds:[83A2h]	;@395BB
	cmp	word ptr es:[si+16h], 0	;@395BF
	jne	@@2	;@395C4
@@1:	push	di	;@395C6
	push	word ptr [bp+0Eh]	;@395C7
	push	word ptr [bp+0Ch]	;@395CA
	push	word ptr [bp+0Ah]	;@395CD
	push	word ptr [bp+8]	;@395D0
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@395D3
	jmp	short @@3	;@395D8
@@2:	push	di	;@395DA
	push	word ptr [bp+0Eh]	;@395DB
	push	word ptr [bp+0Ch]	;@395DE
	push	word ptr [bp+0Ah]	;@395E1
	push	word ptr [bp+8]	;@395E4
	mov	es, word ptr ds:[83A2h]	;@395E7
	push	word ptr es:[si+16h]	;@395EB
	xor	ax, ax	;@395EF
	push	ax	;@395F1
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@395F2
@@3:	push	si	;@395F7
	push	cs	;@395F8
	call	X023_20	;@395F9
	push	cs	;@395FC
	call	L38EB1	;@395FD
	mov	si, ax	;@39600
	mov	es, word ptr ds:[83A2h]	;@39602
	mov	byte ptr es:[si+6], 1	;@39606
	pop	di	;@3960B
	pop	si	;@3960C
	pop	bp	;@3960D
	retf	0Ch	;@3960E
X023_09:	push	bp	;@39611
	mov	bp, sp	;@39612
	push	word ptr [bp+8]	;@39614
	xor	ax, ax	;@39617
	xor	dx, dx	;@39619
	push	ax	;@3961B
	push	dx	;@3961C
	push	ax	;@3961D
	push	dx	;@3961E
	push	word ptr [bp+6]	;@3961F
	push	cs	;@39622
	call	X023_21	;@39623
	pop	bp	;@39626
	retf	4	;@39627
	push	bp	;@3962A
	mov	bp, sp	;@3962B
	dec	sp	;@3962D
	dec	sp	;@3962E
	push	si	;@3962F
	mov	si, word ptr [bp+6]	;@39630
	mov	es, word ptr ds:[83A2h]	;@39633
	mov	ax, word ptr es:[si+0Ah]	;@39637
	mov	word ptr [bp-2], ax	;@3963B
	mov	ax, word ptr es:[si+0Ch]	;@3963E
	mov	word ptr es:[si+0Ah], ax	;@39642
	mov	ax, word ptr [bp-2]	;@39646
	mov	word ptr es:[si+0Ch], ax	;@39649
	mov	ax, si	;@3964D
	pop	si	;@3964F
	mov	sp, bp	;@39650
	pop	bp	;@39652
	retf	2	;@39653
X023_0C:	push	bp	;@39656
	mov	bp, sp	;@39657
	push	si	;@39659
	push	di	;@3965A
	mov	di, word ptr [bp+8]	;@3965B
	or	di, di	;@3965E
	jne	@@1	;@39660
	mov	si, word ptr [bp+6]	;@39662
	jmp	short @@3	;@39665
@@1:	cmp	word ptr [bp+6], 0	;@39667
	jne	@@2	;@3966B
	mov	si, di	;@3966D
	jmp	short @@3	;@3966F
@@2:	mov	ax, 8	;@39671
	push	ax	;@39674
	push	di	;@39675
	push	word ptr [bp+6]	;@39676
	push	cs	;@39679
	call	X023_05	;@3967A
	mov	si, ax	;@3967D
	mov	es, word ptr ds:[83A2h]	;@3967F
	and	byte ptr es:[si+6], 0DFh	;@39683
@@3:	mov	ax, si	;@39688
	pop	di	;@3968A
	pop	si	;@3968B
	pop	bp	;@3968C
	retf	4	;@3968D
NEAR_PTR_BASES_MATCH:	push	bp	;@39690
	mov	bp, sp	;@39691
	sub	sp, 4	;@39693
	push	si	;@39696
	push	di	;@39697
	mov	si, word ptr [bp+8]	;@39698
	mov	di, word ptr [bp+6]	;@3969B
	mov	es, word ptr ds:[65B6h]	;@3969E
	cmp	word ptr es:[si], 0Dh	;@396A2
	jne	@@2	;@396A6
	mov	bx, word ptr es:[si]	;@396A8
	test	byte ptr [bx+9EAh], 14h	;@396AB
	je	@@1	;@396B0
	mov	bx, word ptr es:[si+7]	;@396B2
	cmp	word ptr es:[bx], 0Ch	;@396B6
	je	@@2	;@396BA
@@1:	mov	es, word ptr ds:[65B6h]	;@396BC
	mov	bx, word ptr es:[di]	;@396C0
	test	byte ptr [bx+9EAh], 14h	;@396C3
	je	@@3	;@396C8
	mov	bx, word ptr es:[di+7]	;@396CA
	cmp	word ptr es:[bx], 0Ch	;@396CE
	jne	@@3	;@396D2
@@2:	jmp	@@12	;@396D4
@@3:	mov	es, word ptr ds:[65B6h]	;@396D7
	mov	al, byte ptr es:[si+0Dh]	;@396DB
	cbw	;@396DF
	mov	word ptr [bp-2], ax	;@396E0
	mov	al, byte ptr es:[di+0Dh]	;@396E3
	cbw	;@396E7
	mov	word ptr [bp-4], ax	;@396E8
	mov	ax, word ptr [bp-2]	;@396EB
	cmp	ax, word ptr [bp-4]	;@396EE
	je	@@9	;@396F1
	cmp	word ptr [bp-2], 3	;@396F3
	jne	@@4	;@396F7
	cmp	word ptr [bp-4], 4	;@396F9
	je	@@5	;@396FD
@@4:	cmp	word ptr [bp-2], 4	;@396FF
	jne	@@8	;@39703
	cmp	word ptr [bp-4], 3	;@39705
	jne	@@8	;@39709
@@5:	cmp	byte ptr ds:[1733h], 0	;@3970B
	jne	@@6	;@39710
	mov	al, byte ptr ds:[79EEh]	;@39712
	cbw	;@39715
	push	ax	;@39716
	mov	al, byte ptr ds:[179Ah]	;@39717
	cbw	;@3971A
	neg	ax	;@3971B
	sbb	ax, ax	;@3971D
	inc	ax	;@3971F
	pop	dx	;@39720
	test	dx, ax	;@39721
	jne	@@6	;@39723
	mov	ax, 1	;@39725
	jmp	short @@7	;@39728
@@6:	xor	ax, ax	;@3972A
@@7:	jmp	short @@13	;@3972C
@@8:	jmp	short @@11	;@3972E
@@9:	mov	es, word ptr ds:[65B6h]	;@39730
	cmp	word ptr es:[si+9], 0	;@39734
	jne	@@10	;@39739
	cmp	word ptr es:[di+9], 0	;@3973B
	je	@@12	;@39740
@@10:	mov	es, word ptr ds:[65B6h]	;@39742
	cmp	word ptr es:[si+9], 0	;@39746
	je	@@11	;@3974B
	cmp	word ptr es:[di+9], 0	;@3974D
	je	@@11	;@39752
	push	word ptr ds:[7AB8h]	;@39754
	push	word ptr es:[si+9]	;@39758
	push	word ptr ds:[7AB8h]	;@3975C
	push	word ptr es:[di+9]	;@39760
	db	9Ah, 9, 0, 10h, 1	; lcall 0x110, 9	;@39764
	or	ax, ax	;@39769
	je	@@12	;@3976B
@@11:	mov	al, 0	;@3976D
	jmp	short @@13	;@3976F
@@12:	mov	al, 1	;@39771
@@13:	pop	di	;@39773
	pop	si	;@39774
	mov	sp, bp	;@39775
	pop	bp	;@39777
	retf	4	;@39778
	push	bp	;@3977B
	mov	bp, sp	;@3977C
	sub	sp, 0Ah	;@3977E
	push	si	;@39781
	push	di	;@39782
	mov	si, word ptr [bp+0Ah]	;@39783
	mov	di, word ptr [bp+8]	;@39786
	push	si	;@39789
	push	di	;@3978A
	mov	ax, 1	;@3978B
	push	ax	;@3978E
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@3978F
	or	al, al	;@39794
	jne	@@14	;@39796
	mov	es, word ptr ds:[65B6h]	;@39798
	mov	bx, word ptr es:[si]	;@3979C
	test	byte ptr [bx+9EAh], 3	;@3979F
	je	@@15	;@397A4
	mov	bx, word ptr es:[di]	;@397A6
	test	byte ptr [bx+9EAh], 3	;@397A9
	je	@@15	;@397AE
@@14:	mov	al, 1	;@397B0
	db	0E9h, 0E5h, 2	; jmp @@44	;@397B2
@@15:	mov	es, word ptr ds:[65B6h]	;@397B5
	cmp	word ptr es:[si], 0Eh	;@397B9
	jne	@@16	;@397BD
	mov	bx, word ptr es:[di]	;@397BF
	test	byte ptr [bx+9EAh], 14h	;@397C2
	je	@@16	;@397C7
	cmp	word ptr es:[di], 0Eh	;@397C9
	je	@@16	;@397CD
	db	0E9h, 0C6h, 2	; jmp @@43	;@397CF
@@16:	cmp	byte ptr [bp+6], 0	;@397D2
	je	@@19	;@397D6
	mov	es, word ptr ds:[65B6h]	;@397D8
	mov	bx, word ptr es:[si]	;@397DC
	test	byte ptr [bx+9EAh], 15h	;@397DF
	je	@@19	;@397E4
	mov	bx, word ptr es:[di]	;@397E6
	test	byte ptr [bx+9EAh], 15h	;@397E9
	je	@@19	;@397EE
	cmp	byte ptr ds:[64BCh], 0	;@397F0
	je	@@18	;@397F5
	mov	bx, word ptr es:[si]	;@397F7
	test	byte ptr [bx+9EAh], 14h	;@397FA
	je	@@17	;@397FF
	test	byte ptr es:[si+2], 20h	;@39801
	jne	@@19	;@39806
@@17:	mov	es, word ptr ds:[65B6h]	;@39808
	mov	bx, word ptr es:[di]	;@3980C
	test	byte ptr [bx+9EAh], 14h	;@3980F
	je	@@18	;@39814
	test	byte ptr es:[di+2], 20h	;@39816
	jne	@@19	;@3981B
@@18:	jmp	@@14	;@3981D
@@19:	mov	es, word ptr ds:[65B6h]	;@3981F
	cmp	word ptr es:[si], 0Dh	;@39823
	je	@@20	;@39827
	jmp	@@26	;@39829
@@20:	cmp	byte ptr es:[si+0Dh], 0Bh	;@3982C
	je	@@21	;@39831
	jmp	@@26	;@39833
@@21:	cmp	word ptr es:[di], 0Dh	;@39836
	je	@@22	;@3983A
	jmp	@@26	;@3983C
@@22:	cmp	byte ptr es:[di+0Dh], 0Bh	;@3983F
	je	@@23	;@39844
	jmp	@@26	;@39846
@@23:	mov	ax, word ptr es:[si+7]	;@39849
	mov	word ptr [bp-4], ax	;@3984D
	mov	ax, word ptr es:[di+7]	;@39850
	mov	word ptr [bp-2], ax	;@39854
	mov	bx, word ptr [bp-2]	;@39857
	push	word ptr es:[bx+3]	;@3985A
	mov	bx, word ptr [bp-4]	;@3985E
	push	word ptr es:[bx+3]	;@39861
	mov	al, 1	;@39865
	push	ax	;@39867
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@39868
	or	al, al	;@3986D
	jne	@@24	;@3986F
	db	0E9h, 24h, 2	; jmp @@43	;@39871
@@24:	mov	es, word ptr ds:[65B6h]	;@39874
	mov	bx, word ptr [bp-4]	;@39878
	mov	ax, word ptr es:[bx]	;@3987B
	mov	bx, word ptr [bp-2]	;@3987E
	cmp	ax, word ptr es:[bx]	;@39881
	jne	@@25	;@39884
	mov	bx, word ptr [bp-4]	;@39886
	cmp	word ptr es:[bx], 12h	;@39889
	jne	@@25	;@3988D
	push	word ptr [bp-4]	;@3988F
	push	word ptr [bp-2]	;@39892
	db	9Ah, 48h, 0, 38h, 2	; lcall 0x238, 0x48	;@39895
	db	0E9h, 0FDh, 1	; jmp @@44	;@3989A
@@25:	mov	bx, word ptr [bp-4]	;@3989D
	mov	es, word ptr ds:[65B6h]	;@398A0
	mov	ax, word ptr es:[bx+3]	;@398A4
	mov	word ptr [bp-8], ax	;@398A8
	mov	bx, word ptr [bp-2]	;@398AB
	mov	ax, word ptr es:[bx+3]	;@398AE
	mov	word ptr [bp-0Ah], ax	;@398B2
	mov	bx, word ptr [bp-4]	;@398B5
	mov	word ptr es:[bx+3], 0	;@398B8
	mov	bx, word ptr [bp-2]	;@398BE
	mov	word ptr es:[bx+3], 0	;@398C1
	push	word ptr [bp-4]	;@398C7
	push	word ptr [bp-2]	;@398CA
	mov	ax, 1	;@398CD
	push	ax	;@398D0
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@398D1
	mov	byte ptr [bp-5], al	;@398D6
	mov	bx, word ptr [bp-4]	;@398D9
	mov	es, word ptr ds:[65B6h]	;@398DC
	mov	ax, word ptr [bp-8]	;@398E0
	mov	word ptr es:[bx+3], ax	;@398E3
	mov	bx, word ptr [bp-2]	;@398E7
	mov	ax, word ptr [bp-0Ah]	;@398EA
	mov	word ptr es:[bx+3], ax	;@398ED
	mov	al, byte ptr [bp-5]	;@398F1
	db	0E9h, 0A3h, 1	; jmp @@44	;@398F4
@@26:	mov	es, word ptr ds:[65B6h]	;@398F7
	mov	bx, word ptr es:[si]	;@398FB
	test	byte ptr [bx+9EAh], 14h	;@398FE
	jne	@@27	;@39903
	db	0E9h, 65h, 1	; jmp @@40	;@39905
@@27:	mov	bx, word ptr es:[di]	;@39908
	test	byte ptr [bx+9EAh], 14h	;@3990B
	jne	@@28	;@39910
	db	0E9h, 58h, 1	; jmp @@40	;@39912
@@28:	push	si	;@39915
	push	di	;@39916
	push	cs	;@39917
	call	NEAR_PTR_BASES_MATCH	;@39918
	or	al, al	;@3991B
	jne	@@29	;@3991D
	db	0E9h, 4Bh, 1	; jmp @@40	;@3991F
@@29:	mov	es, word ptr ds:[65B6h]	;@39922
	mov	bx, word ptr es:[si]	;@39926
	test	byte ptr [bx+9EAh], 14h	;@39929
	je	@@30	;@3992E
	mov	bx, word ptr es:[si+7]	;@39930
	cmp	word ptr es:[bx], 0Ch	;@39934
	je	@@31	;@39938
@@30:	mov	al, byte ptr ds:[64BCh]	;@3993A
	mov	ah, 0	;@3993D
	or	ax, ax	;@3993F
	jne	@@32	;@39941
	mov	es, word ptr ds:[65B6h]	;@39943
	mov	bx, word ptr es:[di]	;@39947
	test	byte ptr [bx+9EAh], 14h	;@3994A
	je	@@32	;@3994F
	mov	bx, word ptr es:[di+7]	;@39951
	cmp	word ptr es:[bx], 0Ch	;@39955
	jne	@@32	;@39959
@@31:	jmp	@@14	;@3995B
@@32:	mov	es, word ptr ds:[65B6h]	;@3995E
	mov	al, byte ptr es:[si+2]	;@39962
	mov	ah, 0	;@39966
	and	ax, 20h	;@39968
	mov	dl, byte ptr es:[di+2]	;@3996B
	mov	dh, 0	;@3996F
	db	81h, 0E2h, 20h, 0	; and dx, 20h	;@39971
	db	3Bh, 0C2h	; cmp ax, dx	;@39975
	je	@@33	;@39977
	db	0E9h, 1Ch, 1	; jmp @@43	;@39979
@@33:	mov	ax, word ptr es:[si+7]	;@3997C
	mov	word ptr [bp-4], ax	;@39980
	mov	ax, word ptr es:[di+7]	;@39983
	mov	word ptr [bp-2], ax	;@39987
	mov	bx, word ptr [bp-4]	;@3998A
	mov	al, byte ptr es:[bx+2]	;@3998D
	mov	ah, 0	;@39991
	and	ax, 1	;@39993
	mov	bx, word ptr [bp-2]	;@39996
	mov	dl, byte ptr es:[bx+2]	;@39999
	mov	dh, 0	;@3999D
	db	81h, 0E2h, 1, 0	; and dx, 1	;@3999F
	db	3Bh, 0C2h	; cmp ax, dx	;@399A3
	db	7Ch, 1Dh	; jl @@34	;@399A5
	mov	bx, word ptr [bp-4]	;@399A7
	mov	al, byte ptr es:[bx+2]	;@399AA
	mov	ah, 0	;@399AE
	and	ax, 2	;@399B0
	mov	bx, word ptr [bp-2]	;@399B3
	mov	dl, byte ptr es:[bx+2]	;@399B6
	mov	dh, 0	;@399BA
	db	81h, 0E2h, 2, 0	; and dx, 2	;@399BC
	db	3Bh, 0C2h	; cmp ax, dx	;@399C0
	jge	@@35	;@399C2
@@34:	jmp	@@43	;@399C4
@@35:	mov	es, word ptr ds:[65B6h]	;@399C7
	test	byte ptr es:[si+2], 20h	;@399CB
	je	@@38	;@399D0
	mov	bx, word ptr [bp-4]	;@399D2
	cmp	word ptr es:[bx], 11h	;@399D5
	jne	@@38	;@399D9
	mov	bx, word ptr [bp-2]	;@399DB
	cmp	word ptr es:[bx], 11h	;@399DE
	jne	@@38	;@399E2
	mov	bx, word ptr [bp-4]	;@399E4
	mov	ax, word ptr es:[bx+9]	;@399E7
	or	ax, word ptr es:[bx+0Bh]	;@399EB
	je	@@36	;@399EF
	mov	bx, word ptr [bp-2]	;@399F1
	mov	ax, word ptr es:[bx+0Bh]	;@399F4
	mov	dx, word ptr es:[bx+9]	;@399F8
	mov	bx, word ptr [bp-4]	;@399FC
	cmp	ax, word ptr es:[bx+0Bh]	;@399FF
	jne	@@37	;@39A03
	cmp	dx, word ptr es:[bx+9]	;@39A05
	jne	@@37	;@39A09
@@36:	mov	bx, word ptr [bp-4]	;@39A0B
	mov	es, word ptr ds:[65B6h]	;@39A0E
	push	word ptr es:[bx+7]	;@39A12
	mov	bx, word ptr [bp-2]	;@39A16
	push	word ptr es:[bx+7]	;@39A19
	mov	ax, 1	;@39A1D
	push	ax	;@39A20
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@39A21
	jmp	short @@42	;@39A26
@@37:	jmp	short @@43	;@39A28
@@38:	push	word ptr [bp-4]	;@39A2A
	push	word ptr [bp-2]	;@39A2D
	mov	ax, 1	;@39A30
	push	ax	;@39A33
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@39A34
	or	al, al	;@39A39
	je	@@39	;@39A3B
	jmp	@@14	;@39A3D
@@39:	cmp	byte ptr ds:[64BCh], 0	;@39A40
	je	@@43	;@39A45
	mov	es, word ptr ds:[65B6h]	;@39A47
	mov	bx, word ptr [bp-4]	;@39A4B
	mov	bx, word ptr es:[bx]	;@39A4E
	test	byte ptr [bx+9EAh], 40h	;@39A51
	je	@@43	;@39A56
	mov	bx, word ptr [bp-2]	;@39A58
	mov	bx, word ptr es:[bx]	;@39A5B
	test	byte ptr [bx+9EAh], 40h	;@39A5E
	je	@@43	;@39A63
	push	word ptr [bp-4]	;@39A65
	push	word ptr [bp-2]	;@39A68
	jmp	short @@41	;@39A6B
@@40:	cmp	byte ptr ds:[64BCh], 0	;@39A6D
	je	@@43	;@39A72
	mov	es, word ptr ds:[65B6h]	;@39A74
	mov	bx, word ptr es:[si]	;@39A78
	test	byte ptr [bx+9EAh], 40h	;@39A7B
	je	@@43	;@39A80
	mov	bx, word ptr es:[di]	;@39A82
	test	byte ptr [bx+9EAh], 40h	;@39A85
	je	@@43	;@39A8A
	push	si	;@39A8C
	push	di	;@39A8D
@@41:	mov	al, 1	;@39A8E
	push	ax	;@39A90
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@39A91
@@42:	jmp	short @@44	;@39A96
@@43:	mov	al, 0	;@39A98
@@44:	pop	di	;@39A9A
	pop	si	;@39A9B
	mov	sp, bp	;@39A9C
	pop	bp	;@39A9E
	retf	6	;@39A9F
X023_0A:	push	bp	;@39AA2
	mov	bp, sp	;@39AA3
	push	si	;@39AA5
	push	di	;@39AA6
	mov	si, word ptr [bp+8]	;@39AA7
	mov	di, word ptr [bp+6]	;@39AAA
	or	si, si	;@39AAD
	je	@@1	;@39AAF
	or	di, di	;@39AB1
	jne	@@2	;@39AB3
@@1:	xor	ax, ax	;@39AB5
	jmp	short @@4	;@39AB7
@@2:	mov	es, word ptr ds:[65B6h]	;@39AB9
	mov	ax, word ptr es:[si]	;@39ABD
	cmp	ax, word ptr es:[di]	;@39AC0
	jle	@@3	;@39AC3
	mov	ax, si	;@39AC5
	jmp	short @@4	;@39AC7
@@3:	mov	ax, di	;@39AC9
@@4:	pop	di	;@39ACB
	pop	si	;@39ACC
	pop	bp	;@39ACD
	retf	4	;@39ACE
@@5:	push	bp	;@39AD1
	mov	bp, sp	;@39AD2
	push	si	;@39AD4
	mov	si, word ptr [bp+0Ah]	;@39AD5
	les	bx, dword ptr [bp+6]	;@39AD8
	mov	byte ptr es:[bx], 0	;@39ADB
	push	si	;@39ADF
	nop	;@39AE0
	push	cs	;@39AE1
	call	L39DEC	;@39AE2
	or	al, al	;@39AE5
	je	@@9	;@39AE7
	mov	es, word ptr ds:[83A2h]	;@39AE9
	cmp	word ptr es:[si], 2	;@39AED
	je	@@6	;@39AF1
	cmp	word ptr es:[si], 3	;@39AF3
	je	@@6	;@39AF7
	push	si	;@39AF9
	mov	al, 0	;@39AFA
	push	ax	;@39AFC
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@39AFD
	mov	si, ax	;@39B02
@@6:	mov	es, word ptr ds:[83A2h]	;@39B04
	cmp	word ptr es:[si], 2	;@39B08
	jne	@@9	;@39B0C
	mov	ax, word ptr es:[si+0Ah]	;@39B0E
	or	ax, word ptr es:[si+0Ch]	;@39B12
	jne	@@7	;@39B16
	mov	ax, 1	;@39B18
	jmp	short @@8	;@39B1B
@@7:	xor	ax, ax	;@39B1D
@@8:	les	bx, dword ptr [bp+6]	;@39B1F
	mov	byte ptr es:[bx], al	;@39B22
@@9:	mov	ax, si	;@39B25
	pop	si	;@39B27
	pop	bp	;@39B28
	retf	6	;@39B29
	push	bp	;@39B2C
	mov	bp, sp	;@39B2D
	dec	sp	;@39B2F
	dec	sp	;@39B30
	push	si	;@39B31
	push	di	;@39B32
	mov	si, word ptr [bp+8]	;@39B33
	mov	di, word ptr [bp+6]	;@39B36
	or	si, si	;@39B39
	je	@@11	;@39B3B
	or	si, si	;@39B3D
	je	@@11	;@39B3F
	mov	es, word ptr ds:[65B6h]	;@39B41
	mov	bx, word ptr es:[si]	;@39B45
	test	byte ptr [bx+9EAh], 14h	;@39B48
	je	@@11	;@39B4D
	mov	al, byte ptr es:[si+2]	;@39B4F
	mov	ah, 0	;@39B53
	test	ax, 20h	;@39B55
	jne	@@11	;@39B58
	push	di	;@39B5A
	push	ss	;@39B5B
	lea	ax, [bp-1]	;@39B5C
	push	ax	;@39B5F
	push	cs	;@39B60
	call	@@5	;@39B61
	mov	di, ax	;@39B64
	cmp	byte ptr [bp-1], 0	;@39B66
	je	@@11	;@39B6A
	mov	es, word ptr ds:[65B6h]	;@39B6C
	cmp	word ptr es:[si], 0Dh	;@39B70
	jne	@@10	;@39B74
	cmp	byte ptr es:[si+0Dh], 0Bh	;@39B76
	jne	@@10	;@39B7B
	mov	bx, word ptr es:[si]	;@39B7D
	test	byte ptr [bx+9EAh], 14h	;@39B80
	je	@@10	;@39B85
	mov	bx, word ptr es:[si+7]	;@39B87
	cmp	word ptr es:[bx], 12h	;@39B8B
	jne	@@10	;@39B8F
	push	si	;@39B91
	push	di	;@39B92
	xor	ax, ax	;@39B93
	push	ax	;@39B95
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@39B96
	mov	di, ax	;@39B9B
	jmp	short @@11	;@39B9D
@@10:	mov	es, word ptr ds:[83A2h]	;@39B9F
	mov	word ptr es:[di+8], si	;@39BA3
@@11:	mov	ax, di	;@39BA7
	pop	di	;@39BA9
	pop	si	;@39BAA
	mov	sp, bp	;@39BAB
	pop	bp	;@39BAD
	retf	4	;@39BAE
X023_06:	push	bp	;@39BB1
	mov	bp, sp	;@39BB2
	dec	sp	;@39BB4
	dec	sp	;@39BB5
	push	si	;@39BB6
	mov	si, word ptr [bp+6]	;@39BB7
	or	si, si	;@39BBA
	je	@@1	;@39BBC
	mov	es, word ptr ds:[83A2h]	;@39BBE
	cmp	word ptr es:[si], 0	;@39BC2
	jne	@@2	;@39BC6
@@1:	jmp	short @@5	;@39BC8
@@2:	mov	es, word ptr ds:[83A2h]	;@39BCA
	mov	ax, word ptr es:[si]	;@39BCE
	mov	word ptr [bp-2], ax	;@39BD1
	mov	cx, 0Ah	;@39BD4
	mov	bx, 0DD2h	;@39BD7
@@3:	mov	ax, word ptr cs:[bx]	;@39BDA
	cmp	ax, word ptr [bp-2]	;@39BDD
	je	@@4	;@39BE0
	inc	bx	;@39BE2
	inc	bx	;@39BE3
	loop	@@3	;@39BE4
	jmp	short @@5	;@39BE6
@@4:	jmp	word ptr cs:[bx+14h]	;@39BE8
	db	0B0h, 1, 0EBh, 2Bh, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 74h, 0Ah, 0Eh	;@39BEC
	db	0E8h, 0B5h, 0FFh, 0Ah, 0C0h, 74h, 15h, 8Eh, 6, 0A2h, 83h, 26h
	db	0FFh, 74h, 0Ch, 0Eh, 0E8h, 0A5h, 0FFh, 0Ah, 0C0h, 74h, 5, 0B8h
	db	1, 0, 0EBh, 2, 33h, 0C0h, 0EBh, 2
@@5:	mov	al, 0	;@39C19
	pop	si	;@39C1B
	mov	sp, bp	;@39C1C
	pop	bp	;@39C1E
	retf	2	;@39C1F
	db	1, 0, 31h, 0, 38h, 0, 39h, 0, 3Ah, 0, 3Bh, 0, 3Ch, 0, 3Dh, 0, 3Eh	;@39C22
	db	0, 4Ah, 0, 9Ch, 0Dh, 9Ch, 0Dh, 9Ch, 0Dh, 9Ch, 0Dh, 9Ch, 0Dh, 0A0h
	db	0Dh, 0A0h, 0Dh, 9Ch, 0Dh, 9Ch, 0Dh, 9Ch, 0Dh
X023_00:	push	bp	;@39C4A
	mov	bp, sp	;@39C4B
	dec	sp	;@39C4D
	dec	sp	;@39C4E
	push	si	;@39C4F
	mov	si, word ptr [bp+6]	;@39C50
	or	si, si	;@39C53
	je	@@1	;@39C55
	mov	es, word ptr ds:[83A2h]	;@39C57
	cmp	word ptr es:[si], 0	;@39C5B
	jne	@@4	;@39C5F
@@1:	or	si, si	;@39C61
	jne	@@3	;@39C63
@@2:	mov	ax, 1	;@39C65
	jmp	short @@9	;@39C68
@@3:	jmp	short @@8	;@39C6A
	db	0EBh, 58h	;@39C6C
@@4:	mov	es, word ptr ds:[83A2h]	;@39C6E
	mov	ax, word ptr es:[si]	;@39C72
	mov	word ptr [bp-2], ax	;@39C75
	mov	cx, 5	;@39C78
	mov	bx, 0E7Dh	;@39C7B
@@5:	mov	ax, word ptr cs:[bx]	;@39C7E
	cmp	ax, word ptr [bp-2]	;@39C81
	je	@@6	;@39C84
	inc	bx	;@39C86
	inc	bx	;@39C87
	loop	@@5	;@39C88
	jmp	short @@7	;@39C8A
@@6:	jmp	word ptr cs:[bx+0Ah]	;@39C8C
	db	0B0h, 1, 0EBh, 32h	;@39C90
@@7:	mov	es, word ptr ds:[83A2h]	;@39C94
	mov	bx, word ptr es:[si]	;@39C98
	mov	al, byte ptr [bx+788h]	;@39C9B
	mov	ah, 0	;@39C9F
	test	ax, 1	;@39CA1
	jne	@@8	;@39CA4
	push	word ptr es:[si+0Ah]	;@39CA6
	push	cs	;@39CAA
	call	X023_00	;@39CAB
	or	al, al	;@39CAE
	je	@@8	;@39CB0
	mov	es, word ptr ds:[83A2h]	;@39CB2
	push	word ptr es:[si+0Ch]	;@39CB6
	push	cs	;@39CBA
	call	X023_00	;@39CBB
	or	al, al	;@39CBE
	je	@@8	;@39CC0
	jmp	@@2	;@39CC2
@@8:	xor	ax, ax	;@39CC4
@@9:	pop	si	;@39CC6
	mov	sp, bp	;@39CC7
	pop	bp	;@39CC9
	retf	2	;@39CCA
	db	1, 0, 2, 0, 3, 0, 7, 0, 39h, 0, 40h, 0Eh, 40h, 0Eh, 40h, 0Eh, 40h	;@39CCD
	db	0Eh, 40h, 0Eh
X023_1C:	push	bp	;@39CE1
	mov	bp, sp	;@39CE2
	dec	sp	;@39CE4
	dec	sp	;@39CE5
	push	si	;@39CE6
	mov	si, word ptr [bp+6]	;@39CE7
	or	si, si	;@39CEA
	je	@@1	;@39CEC
	mov	es, word ptr ds:[83A2h]	;@39CEE
	cmp	word ptr es:[si], 0	;@39CF2
	jne	@@2	;@39CF6
@@1:	mov	al, 1	;@39CF8
	jmp	@@8	;@39CFA
@@2:	mov	es, word ptr ds:[83A2h]	;@39CFD
	mov	ax, word ptr es:[si]	;@39D01
	mov	word ptr [bp-2], ax	;@39D04
	mov	cx, 11h	;@39D07
	mov	bx, 0F58h	;@39D0A
@@3:	mov	ax, word ptr cs:[bx]	;@39D0D
	cmp	ax, word ptr [bp-2]	;@39D10
	je	@@4	;@39D13
	inc	bx	;@39D15
	inc	bx	;@39D16
	loop	@@3	;@39D17
	jmp	short @@6	;@39D19
@@4:	jmp	word ptr cs:[bx+22h]	;@39D1B
	db	8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 8, 8Eh, 6, 0B6h, 65h, 26h, 8Bh	;@39D1F
	db	1Fh, 0F6h, 87h, 0EAh, 9, 1, 74h, 30h, 8Eh, 6, 0A2h, 83h, 26h, 8Bh
	db	5Ch, 0Ah, 26h, 8Bh, 5Fh, 8, 8Eh, 6, 0B6h, 65h, 26h, 8Bh, 1Fh, 0F6h
	db	87h, 0EAh, 9, 3, 74h, 16h, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 74h, 0Ah
	db	90h, 0Eh, 0E8h, 90h, 0, 0Ah, 0C0h, 74h, 5
@@5:	mov	ax, 1	;@39D60
	jmp	short @@8	;@39D63
	db	0EBh, 38h, 0EBh, 38h, 0B0h, 0, 0EBh, 34h, 0EBh, 89h	;@39D65
@@6:	mov	es, word ptr ds:[83A2h]	;@39D6F
	mov	bx, word ptr es:[si]	;@39D73
	mov	al, byte ptr [bx+788h]	;@39D76
	mov	ah, 0	;@39D7A
	test	ax, 1	;@39D7C
	jne	@@7	;@39D7F
	push	word ptr es:[si+0Ah]	;@39D81
	push	cs	;@39D85
	call	X023_1C	;@39D86
	or	al, al	;@39D89
	je	@@7	;@39D8B
	mov	es, word ptr ds:[83A2h]	;@39D8D
	push	word ptr es:[si+0Ch]	;@39D91
	push	cs	;@39D95
	call	X023_1C	;@39D96
	or	al, al	;@39D99
	je	@@7	;@39D9B
	jmp	@@5	;@39D9D
@@7:	xor	ax, ax	;@39D9F
@@8:	pop	si	;@39DA1
	mov	sp, bp	;@39DA2
	pop	bp	;@39DA4
	retf	2	;@39DA5
	db	1, 0, 2, 0, 3, 0, 7, 0, 2Ah, 0, 31h, 0, 32h, 0, 35h, 0, 38h, 0	;@39DA8
	db	39h, 0, 3Ah, 0, 3Bh, 0, 3Ch, 0, 3Dh, 0, 3Eh, 0, 44h, 0, 48h, 0
	db	19h, 0Fh, 1Dh, 0Fh, 19h, 0Fh, 19h, 0Fh, 19h, 0Fh, 19h, 0Fh, 19h
	db	0Fh, 0CFh, 0Eh, 19h, 0Fh, 19h, 0Fh, 19h, 0Fh, 19h, 0Fh, 19h, 0Fh
	db	19h, 0Fh, 19h, 0Fh, 1Dh, 0Fh, 19h, 0Fh
L39DEC:	push	bp	;@39DEC
	mov	bp, sp	;@39DED
	dec	sp	;@39DEF
	dec	sp	;@39DF0
	push	si	;@39DF1
	push	di	;@39DF2
	mov	di, word ptr [bp+6]	;@39DF3
	or	di, di	;@39DF6
	je	@@1	;@39DF8
	mov	es, word ptr ds:[83A2h]	;@39DFA
	cmp	word ptr es:[di], 0	;@39DFE
	jne	@@2	;@39E02
@@1:	mov	al, 1	;@39E04
	jmp	@@8	;@39E06
@@2:	mov	es, word ptr ds:[83A2h]	;@39E09
	mov	ax, word ptr es:[di]	;@39E0D
	mov	word ptr [bp-2], ax	;@39E10
	mov	cx, 10h	;@39E13
	mov	bx, 1107h	;@39E16
@@3:	mov	ax, word ptr cs:[bx]	;@39E19
	cmp	ax, word ptr [bp-2]	;@39E1C
	je	@@4	;@39E1F
	inc	bx	;@39E21
	inc	bx	;@39E22
	loop	@@3	;@39E23
	jmp	@@6	;@39E25
@@4:	jmp	word ptr cs:[bx+20h]	;@39E28
	db	8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Dh, 0Ah, 26h, 83h, '?1u', 0Ah, 26h	;@39E2C
	db	8Bh, 5Dh, 0Ah, 26h, 0FFh, 77h, 0Ah, 0EBh, 79h, 8Eh, 6, 0A2h, 83h
	db	26h, 8Bh, 5Dh, 0Ah, 26h, 83h, 3Fh, 1, 'u)&', 8Bh, 5Dh, 0Ah, 26h
	db	8Bh, 5Fh, 0Ah, 8Eh, 6, ',f&', 8Ah, 47h, 7, 0B4h, 0, 0D1h, 0F8h
	db	0D1h, 0F8h, 0D1h, 0F8h, 3Dh, 5, 0, 7Dh, 6
@@5:	mov	ax, 1	;@39E6F
	jmp	@@8	;@39E72
	db	0E9h, 0D5h, 0, 0E9h, 0D4h, 0, 0EBh, 38h, 0B0h, 0, 0E9h, 0CDh, 0	;@39E75
	db	8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Dh, 0Ah, 26h, 83h, 3Fh, 1, 'u%&'
	db	8Bh, 5Dh, 0Ah, 26h, 8Bh, 5Fh, 0Ah, 8Eh, 6, ',f&', 8Ah, 47h, 7
	db	0B4h, 0, 0D1h, 0F8h, 0D1h, 0F8h, 0D1h, 0F8h, 3Dh, 5, 0, 7Dh, 2
	db	0EBh, 0C0h, 0E9h, 9Bh, 0, 0E9h, 9Ah, 0, 8Eh, 6, 0A2h, 83h, 26h
	db	0FFh, 75h, 0Ah, 0Eh, 0E8h, 2Bh, 0FFh, 0E9h, 8Bh, 0, 8Eh, 6, 0A2h
	db	83h, 26h, 8Bh, 75h, 0Ah, 8Eh, 6, ',f&', 8Ah, 44h, 7, 0B4h, 0, 0D1h
	db	0F8h, 0D1h, 0F8h, 0D1h, 0F8h, 3Dh, 9, 0, 't1&', 8Bh, 5Ch, 4, 8Eh
	db	6, 0B6h, 65h, 26h, 83h, 3Fh, 12h, 74h, 23h, 8Eh, 6, ',f&', 8Ah
	db	44h, 7, 0B4h, 0, 0D1h, 0F8h, 0D1h, 0F8h, 0D1h, 0F8h, 3Dh, 5, 0
	db	7Dh, 11h, 26h, 8Bh, 5Ch, 4, 8Eh, 6, 0B6h, 65h, 26h, 83h, 3Fh, 11h
	db	75h, 3, 0E9h, 5Ah, 0FFh, 0EBh, 36h, 0EBh, 36h, 0E9h, 0E8h, 0FEh
@@6:	mov	es, word ptr ds:[83A2h]	;@39F1C
	mov	bx, word ptr es:[di]	;@39F20
	mov	al, byte ptr [bx+788h]	;@39F23
	mov	ah, 0	;@39F27
	test	ax, 1	;@39F29
	jne	@@7	;@39F2C
	push	word ptr es:[di+0Ah]	;@39F2E
	push	cs	;@39F32
	call	L39DEC	;@39F33
	or	al, al	;@39F36
	je	@@7	;@39F38
	mov	es, word ptr ds:[83A2h]	;@39F3A
	push	word ptr es:[di+0Ch]	;@39F3E
	push	cs	;@39F42
	call	L39DEC	;@39F43
	or	al, al	;@39F46
	je	@@7	;@39F48
	jmp	@@5	;@39F4A
@@7:	xor	ax, ax	;@39F4D
@@8:	pop	di	;@39F4F
	pop	si	;@39F50
	mov	sp, bp	;@39F51
	pop	bp	;@39F53
	retf	2	;@39F54
	db	1, 0, 2, 0, 3, 0, 7, 0, 2Ah, 0, 31h, 0, 32h, 0, 38h, 0, 39h, 0	;@39F57
	db	3Ah, 0, 3Bh, 0, 3Ch, 0, 3Dh, 0, 3Eh, 0, 44h, 0, 48h, 0, 74h, 10h
	db	0C9h, 10h, 0C9h, 10h, 2Dh, 10h, 2Dh, 10h, 2Dh, 10h, 0DCh, 0Fh
	db	2Dh, 10h, 2Dh, 10h, 2Dh, 10h, 32h, 10h, 2Dh, 10h, 2Dh, 10h, 2Dh
	db	10h, 0C9h, 10h, 0C9h, 10h
L39F97:	push	bp	;@39F97
	mov	bp, sp	;@39F98
	dec	sp	;@39F9A
	dec	sp	;@39F9B
	push	si	;@39F9C
	push	di	;@39F9D
	mov	si, word ptr [bp+6]	;@39F9E
	xor	di, di	;@39FA1
	mov	dx, 32h	;@39FA3
	or	si, si	;@39FA6
	je	@@1	;@39FA8
	mov	es, word ptr ds:[83A2h]	;@39FAA
	cmp	word ptr es:[si], 0	;@39FAE
	jne	@@2	;@39FB2
@@1:	mov	al, 0	;@39FB4
	jmp	@@10	;@39FB6
@@2:	mov	es, word ptr ds:[83A2h]	;@39FB9
	mov	ax, word ptr es:[si+8]	;@39FBD
	mov	word ptr [bp-2], ax	;@39FC1
@@3:	mov	es, word ptr ds:[83A2h]	;@39FC4
	cmp	word ptr es:[si], 31h	;@39FC8
	je	@@4	;@39FCC
	cmp	word ptr es:[si], 42h	;@39FCE
	je	@@4	;@39FD2
	cmp	word ptr es:[si], 32h	;@39FD4
	jne	@@7	;@39FD8
@@4:	mov	es, word ptr ds:[83A2h]	;@39FDA
	mov	ax, word ptr es:[si]	;@39FDE
	mov	dx, ax	;@39FE1
	cmp	word ptr es:[si], 31h	;@39FE3
	jne	@@5	;@39FE7
	mov	ax, 1	;@39FE9
	jmp	short @@6	;@39FEC
@@5:	mov	ax, 0FFFFh	;@39FEE
@@6:	add	di, ax	;@39FF1
	mov	es, word ptr ds:[83A2h]	;@39FF3
	mov	si, word ptr es:[si+0Ah]	;@39FF7
	jmp	@@3	;@39FFB
@@7:	mov	es, word ptr ds:[83A2h]	;@39FFD
	cmp	word ptr es:[si], 2Ah	;@3A001
	jne	@@8	;@3A005
	mov	si, word ptr es:[si+0Ch]	;@3A007
	jmp	@@3	;@3A00B
@@8:	mov	es, word ptr ds:[83A2h]	;@3A00D
	cmp	word ptr es:[si], 1	;@3A011
	jne	@@9	;@3A015
	mov	bx, word ptr es:[si+0Ah]	;@3A017
	mov	es, word ptr ds:[662Ch]	;@3A01B
	test	byte ptr es:[bx+6], 20h	;@3A01F
	je	@@9	;@3A024
	mov	es, word ptr ds:[83A2h]	;@3A026
	mov	bx, word ptr es:[si+0Ah]	;@3A02A
	mov	es, word ptr ds:[662Ch]	;@3A02E
	mov	al, byte ptr es:[bx+7]	;@3A032
	mov	ah, 0	;@3A036
	sar	ax, 1	;@3A038
	sar	ax, 1	;@3A03A
	sar	ax, 1	;@3A03C
	cmp	ax, 6	;@3A03E
	je	@@9	;@3A041
	or	di, di	;@3A043
	jne	@@9	;@3A045
	cmp	dx, 32h	;@3A047
	jne	@@9	;@3A04A
	mov	es, word ptr ds:[83A2h]	;@3A04C
	mov	bx, word ptr es:[si+0Ah]	;@3A050
	mov	es, word ptr ds:[662Ch]	;@3A054
	mov	ax, word ptr es:[bx+4]	;@3A058
	cmp	ax, word ptr [bp-2]	;@3A05C
	jne	@@9	;@3A05F
	mov	ax, 1	;@3A061
	jmp	short @@10	;@3A064
@@9:	xor	ax, ax	;@3A066
@@10:	pop	di	;@3A068
	pop	si	;@3A069
	mov	sp, bp	;@3A06A
	pop	bp	;@3A06C
	retf	2	;@3A06D
@@11:	push	bp	;@3A070
	mov	bp, sp	;@3A071
	sub	sp, 1Ah	;@3A073
	push	si	;@3A076
	push	di	;@3A077
	mov	si, word ptr [bp+0Ah]	;@3A078
	mov	di, word ptr [bp+8]	;@3A07B
	or	si, si	;@3A07E
	je	@@12	;@3A080
	or	di, di	;@3A082
	jne	@@15	;@3A084
@@12:	cmp	si, di	;@3A086
	jne	@@14	;@3A088
@@13:	mov	ax, 1	;@3A08A
	jmp	@@25	;@3A08D
@@14:	jmp	@@24	;@3A090
	db	0E9h, 93h, 2	;@3A093
@@15:	mov	es, word ptr ds:[83A2h]	;@3A096
	mov	ax, word ptr es:[si+8]	;@3A09A
	cmp	ax, word ptr es:[di+8]	;@3A09E
	jne	@@16	;@3A0A2
	mov	ax, word ptr es:[si]	;@3A0A4
	cmp	ax, word ptr es:[di]	;@3A0A7
	je	@@17	;@3A0AA
@@16:	mov	al, 0	;@3A0AC
	jmp	@@25	;@3A0AE
@@17:	mov	es, word ptr ds:[83A2h]	;@3A0B1
	mov	ax, word ptr es:[si]	;@3A0B5
	mov	word ptr [bp-6], ax	;@3A0B8
	mov	cx, 9	;@3A0BB
	mov	bx, 14E1h	;@3A0BE
@@18:	mov	ax, word ptr cs:[bx]	;@3A0C1
	cmp	ax, word ptr [bp-6]	;@3A0C4
	je	@@19	;@3A0C7
	inc	bx	;@3A0C9
	inc	bx	;@3A0CA
	loop	@@18	;@3A0CB
	jmp	@@20	;@3A0CD
@@19:	jmp	word ptr cs:[bx+12h]	;@3A0D0
	db	8Ah, 46h, 6, 0B4h, 0, 0Bh, 0C0h, 75h, 2, 0EBh, 0CDh, 8Eh, 6, 0A2h	;@3A0D4
	db	83h, 26h, 0FFh, 74h, 0Ah, 26h, 0FFh, 75h, 0Ah, 0B0h, 1, 50h, 0Eh
	db	0E8h, 7Eh, 0FFh, 0B4h, 0, 0Bh, 0C0h, 75h, 2, 0EBh, 0B2h, 8Eh, 6
	db	0A2h, 83h, 26h, 8Bh, 44h, 0Ch, 89h, 46h, 0FEh, 26h, 8Bh, 45h, 0Ch
	db	0EBh, 36h, 8Bh, 5Eh, 0FEh, 8Eh, 6, 0A2h, 83h, 26h, 0FFh, 77h, 0Ch
	db	8Bh, 5Eh, 0FCh, 26h, 0FFh, 77h, 0Ch, 0B0h, 1, 50h, 0Eh, 0E8h, 4Ch
	db	0FFh, 0B4h, 0, 0Bh, 0C0h, 75h, 2, 0EBh, 80h, 8Bh, 5Eh, 0FEh, 8Eh
	db	6, 0A2h, 83h, 26h, 8Bh, 47h, 0Ah, 89h, 46h, 0FEh, 8Bh, 5Eh, 0FCh
	db	26h, 8Bh, 47h, 0Ah, 89h, 46h, 0FCh, 83h, 7Eh, 0FEh, 0, 74h, 6
	db	83h, 7Eh, 0FCh, 0, 75h, 0BBh, 83h, 7Eh, 0FEh, 0, 75h, 9, 83h, 7Eh
	db	0FCh, 0, 75h, 3, 0E9h, 2Bh, 0FFh, 0E9h, 0C5h, 1, 0E9h, 0C4h, 1
	db	80h, 7Eh, 6, 0, 74h, 31h, 8Eh, 6, 0A2h, 83h, 26h, 8Ah, 44h, 6
	db	0B4h, 0, 25h, 2, 0, 26h, 8Ah, 55h, 6, 0B6h, 0, 81h, 0E2h, 2, 0
	db	3Bh, 0C2h, 75h, 16h, 26h, 0FFh, 74h, 0Ah, 26h, 0FFh, 75h, 0Ah
	db	0B0h, 1, 50h, 0Eh, 0E8h, 0DBh, 0FEh, 0Ah, 0C0h, 74h, 3, 0E9h, 0EEh
	db	0FEh, 0E9h, 88h, 1, 0E9h, 87h, 1, 8Eh, 6, 0A2h, 83h, 26h, 8Bh
	db	44h, 0Ch, 26h, 8Bh, 54h, 0Ah, '&;E', 0Ch, 75h, 9, '&;U', 0Ah, 75h
	db	3, 0E9h, 0CDh, 0FEh, 0E9h, 67h, 1, 0E9h, 66h, 1, 16h, 8Dh, 46h
	db	0F0h, 50h, 0FFh, 36h, 0A2h, 83h, 8Bh, 0C6h, 5, 0Ah, 0, 50h, 0B8h
	db	0Ah, 0, 50h, 9Ah, 3, 0, 68h, 1, 16h, 8Dh, 46h, 0E6h, 50h, 0FFh
	db	36h, 0A2h, 83h, 8Bh, 0C7h, 5, 0Ah, 0, 50h, 0B8h, 0Ah, 0, 50h, 9Ah
	db	3, 0, 68h, 1, 16h, 8Dh, 46h, 0F0h, 50h, 16h, 8Dh, 46h, 0E6h, 50h
	db	9Ah, 6, 0, 50h, 0, 0Bh, 0C0h, 75h, 3, 0E9h, 81h, 0FEh, 0E9h, 1Bh
	db	1, 0E9h, 1Ah, 1, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 44h, 0Ah, '&;E'
	db	0Ah, 75h, 17h, 26h, 8Bh, 44h, 0Ch, '&;E', 0Ch, 75h, 0Dh, 26h, 8Bh
	db	44h, 0Eh, '&;E', 0Eh, 75h, 3, 0E9h, 56h, 0FEh, 0E9h, 0F0h, 0, 0E9h
	db	0EFh, 0, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 44h, 0Ah, '&;E', 0Ah, 75h
	db	0Dh, 26h, 8Bh, 44h, 0Ch, '&;E', 0Ch, 75h, 3, 0E9h, 35h, 0FEh, 0E9h
	db	0CFh, 0, 0E9h, 0CEh, 0, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 44h, 0Ah
	db	'&;E', 0Ah, 'u.&', 8Ah, 44h, 0Ch, '&:E', 0Ch, 'u$&', 8Ah, 44h
	db	0Dh, '&:E', 0Dh, 75h, 1Ah, 26h, 8Ah, 44h, 6, 0B4h, 0, 25h, 6, 0
	db	26h, 8Ah, 55h, 6, 0B6h, 0, 81h, 0E2h, 6, 0, 3Bh, 0C2h, 75h, 3
	db	0E9h, 0F3h, 0FDh, 0E9h, 8Dh, 0, 0E9h, 8Ch, 0, 0E9h, 0Ch, 0FEh
@@20:	mov	es, word ptr ds:[83A2h]	;@3A2A0
	mov	bx, word ptr es:[si]	;@3A2A4
	test	byte ptr [bx+788h], 1	;@3A2A7
	je	@@21	;@3A2AC
	mov	al, byte ptr [bp+6]	;@3A2AE
	mov	ah, 0	;@3A2B1
	or	ax, ax	;@3A2B3
	jne	@@21	;@3A2B5
	jmp	@@16	;@3A2B7
@@21:	mov	es, word ptr ds:[83A2h]	;@3A2BA
	push	word ptr es:[si+0Ah]	;@3A2BE
	push	word ptr es:[di+0Ah]	;@3A2C2
	mov	al, byte ptr [bp+6]	;@3A2C6
	push	ax	;@3A2C9
	push	cs	;@3A2CA
	call	@@11	;@3A2CB
	or	al, al	;@3A2CE
	je	@@22	;@3A2D0
	mov	es, word ptr ds:[83A2h]	;@3A2D2
	push	word ptr es:[si+0Ch]	;@3A2D6
	push	word ptr es:[di+0Ch]	;@3A2DA
	mov	al, byte ptr [bp+6]	;@3A2DE
	push	ax	;@3A2E1
	push	cs	;@3A2E2
	call	@@11	;@3A2E3
	or	al, al	;@3A2E6
	jne	@@23	;@3A2E8
@@22:	mov	es, word ptr ds:[83A2h]	;@3A2EA
	mov	bx, word ptr es:[si]	;@3A2EE
	test	byte ptr [bx+788h], 2	;@3A2F1
	je	@@24	;@3A2F6
	push	word ptr es:[si+0Ah]	;@3A2F8
	push	word ptr es:[di+0Ch]	;@3A2FC
	mov	al, byte ptr [bp+6]	;@3A300
	push	ax	;@3A303
	push	cs	;@3A304
	call	@@11	;@3A305
	or	al, al	;@3A308
	je	@@24	;@3A30A
	mov	es, word ptr ds:[83A2h]	;@3A30C
	push	word ptr es:[si+0Ch]	;@3A310
	push	word ptr es:[di+0Ah]	;@3A314
	mov	al, byte ptr [bp+6]	;@3A318
	push	ax	;@3A31B
	push	cs	;@3A31C
	call	@@11	;@3A31D
	or	al, al	;@3A320
	je	@@24	;@3A322
@@23:	jmp	@@13	;@3A324
@@24:	xor	ax, ax	;@3A327
@@25:	pop	di	;@3A329
	pop	si	;@3A32A
	mov	sp, bp	;@3A32B
	pop	bp	;@3A32D
	retf	6	;@3A32E
	db	0, 0, 1, 0, 2, 0, 3, 0, 36h, 0, 39h, 0, 3Fh, 0, 40h, 0, 48h, 0	;@3A331
	db	4Dh, 14h, 0EAh, 13h, 52h, 13h, 73h, 13h, 84h, 12h, 0Bh, 14h, 15h
	db	13h, 15h, 13h, 0BFh, 13h
X023_1E:	push	bp	;@3A355
	mov	bp, sp	;@3A356
	push	si	;@3A358
	push	di	;@3A359
	mov	di, word ptr [bp+6]	;@3A35A
	or	di, di	;@3A35D
	jne	@@1	;@3A35F
	xor	ax, ax	;@3A361
	jmp	short @@3	;@3A363
@@1:	push	cs	;@3A365
	call	L38EB1	;@3A366
	mov	si, ax	;@3A369
	push	word ptr ds:[83A2h]	;@3A36B
	push	si	;@3A36F
	push	word ptr ds:[83A2h]	;@3A370
	push	di	;@3A374
	mov	cx, 1Ah	;@3A375
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@3A378
	mov	es, word ptr ds:[83A2h]	;@3A37D
	mov	bx, word ptr es:[si]	;@3A381
	mov	al, byte ptr [bx+788h]	;@3A384
	mov	ah, 0	;@3A388
	test	ax, 4	;@3A38A
	jne	@@2	;@3A38D
	push	word ptr es:[di+0Ah]	;@3A38F
	push	cs	;@3A393
	call	X023_1E	;@3A394
	mov	es, word ptr ds:[83A2h]	;@3A397
	mov	word ptr es:[si+0Ah], ax	;@3A39B
	push	word ptr es:[di+0Ch]	;@3A39F
	push	cs	;@3A3A3
	call	X023_1E	;@3A3A4
	mov	es, word ptr ds:[83A2h]	;@3A3A7
	mov	word ptr es:[si+0Ch], ax	;@3A3AB
@@2:	mov	ax, si	;@3A3AF
@@3:	pop	di	;@3A3B1
	pop	si	;@3A3B2
	pop	bp	;@3A3B3
	retf	2	;@3A3B4
FIND_BASE_SYMBOL:	push	bp	;@3A3B7
	mov	bp, sp	;@3A3B8
	push	si	;@3A3BA
	mov	si, word ptr [bp+6]	;@3A3BB
	jmp	short @@6	;@3A3BE
@@1:	mov	es, word ptr ds:[83A2h]	;@3A3C0
	cmp	word ptr es:[si], 32h	;@3A3C4
	je	@@2	;@3A3C8
	cmp	word ptr es:[si], 42h	;@3A3CA
	je	@@2	;@3A3CE
	cmp	word ptr es:[si], 31h	;@3A3D0
	jne	@@3	;@3A3D4
@@2:	mov	es, word ptr ds:[83A2h]	;@3A3D6
	mov	si, word ptr es:[si+0Ah]	;@3A3DA
	jmp	short @@6	;@3A3DE
@@3:	mov	es, word ptr ds:[83A2h]	;@3A3E0
	cmp	word ptr es:[si], 2Ah	;@3A3E4
	jne	@@4	;@3A3E8
	mov	si, word ptr es:[si+0Ch]	;@3A3EA
	jmp	short @@6	;@3A3EE
@@4:	mov	es, word ptr ds:[83A2h]	;@3A3F0
	cmp	word ptr es:[si], 1	;@3A3F4
	jne	@@5	;@3A3F8
	mov	ax, word ptr es:[si+0Ah]	;@3A3FA
	jmp	short @@8	;@3A3FE
@@5:	jmp	short @@7	;@3A400
@@6:	or	si, si	;@3A402
	jne	@@1	;@3A404
@@7:	xor	ax, ax	;@3A406
@@8:	pop	si	;@3A408
	pop	bp	;@3A409
	retf	2	;@3A40A
X023_1B:	push	bp	;@3A40D
	mov	bp, sp	;@3A40E
	sub	sp, 4	;@3A410
	push	si	;@3A413
	push	di	;@3A414
	les	bx, dword ptr [bp+0Ah]	;@3A415
	mov	si, word ptr es:[bx]	;@3A418
	push	si	;@3A41B
	push	cs	;@3A41C
	call	X023_00	;@3A41D
	or	al, al	;@3A420
	jne	@@1	;@3A422
	mov	es, word ptr ds:[83A2h]	;@3A424
	push	word ptr es:[si+8]	;@3A428
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3A42C
	or	ax, dx	;@3A431
	jne	@@2	;@3A433
@@1:	mov	word ptr [bp-4], 0	;@3A435
	jmp	@@12	;@3A43A
@@2:	push	si	;@3A43D
	push	cs	;@3A43E
	call	X023_06	;@3A43F
	or	al, al	;@3A442
	jne	@@3	;@3A444
	jmp	@@9	;@3A446
@@3:	mov	es, word ptr ds:[83A2h]	;@3A449
	cmp	word ptr es:[si], 31h	;@3A44D
	jne	@@4	;@3A451
	push	word ptr es:[si+0Ah]	;@3A453
	push	cs	;@3A457
	call	L39F97	;@3A458
	or	al, al	;@3A45B
	je	@@4	;@3A45D
	mov	ax, 1	;@3A45F
	jmp	short @@5	;@3A462
@@4:	xor	ax, ax	;@3A464
@@5:	mov	byte ptr [bp-1], al	;@3A466
	cmp	byte ptr [bp-1], 0	;@3A469
	jne	@@6	;@3A46D
	push	si	;@3A46F
	push	cs	;@3A470
	call	L39F97	;@3A471
	or	al, al	;@3A474
	je	@@7	;@3A476
@@6:	push	si	;@3A478
	push	cs	;@3A479
	call	FIND_BASE_SYMBOL	;@3A47A
	mov	di, ax	;@3A47D
	mov	word ptr [bp-4], si	;@3A47F
	jmp	short @@8	;@3A482
@@7:	push	si	;@3A484
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@3A485
	mov	si, ax	;@3A48A
	mov	es, word ptr ds:[83A2h]	;@3A48C
	push	word ptr es:[si+8]	;@3A490
	push	cs	;@3A494
	call	X023_04	;@3A495
	mov	di, ax	;@3A498
	mov	byte ptr [bp-1], 1	;@3A49A
	mov	ax, 0Bh	;@3A49E
	push	ax	;@3A4A1
	push	di	;@3A4A2
	push	cs	;@3A4A3
	call	X023_17	;@3A4A4
	push	ax	;@3A4A7
	push	si	;@3A4A8
	push	cs	;@3A4A9
	call	X023_05	;@3A4AA
	mov	word ptr [bp-4], ax	;@3A4AD
@@8:	push	di	;@3A4B0
	push	cs	;@3A4B1
	call	X023_17	;@3A4B2
	mov	si, ax	;@3A4B5
	cmp	byte ptr [bp-1], 0	;@3A4B7
	je	@@12	;@3A4BB
	mov	ax, 18h	;@3A4BD
	push	ax	;@3A4C0
	push	si	;@3A4C1
	push	cs	;@3A4C2
	call	X023_0E	;@3A4C3
	mov	si, ax	;@3A4C6
	jmp	short @@12	;@3A4C8
@@9:	push	si	;@3A4CA
	push	cs	;@3A4CB
	call	L39F97	;@3A4CC
	or	al, al	;@3A4CF
	je	@@10	;@3A4D1
	push	si	;@3A4D3
	push	cs	;@3A4D4
	call	FIND_BASE_SYMBOL	;@3A4D5
	jmp	short @@11	;@3A4D8
@@10:	mov	es, word ptr ds:[83A2h]	;@3A4DA
	push	word ptr es:[si+8]	;@3A4DE
	push	cs	;@3A4E2
	call	X023_04	;@3A4E3
@@11:	mov	di, ax	;@3A4E6
	mov	ax, 0Bh	;@3A4E8
	push	ax	;@3A4EB
	push	di	;@3A4EC
	push	cs	;@3A4ED
	call	X023_17	;@3A4EE
	push	ax	;@3A4F1
	push	si	;@3A4F2
	push	cs	;@3A4F3
	call	X023_05	;@3A4F4
	mov	word ptr [bp-4], ax	;@3A4F7
	push	di	;@3A4FA
	push	cs	;@3A4FB
	call	X023_17	;@3A4FC
	mov	si, ax	;@3A4FF
@@12:	les	bx, dword ptr [bp+0Ah]	;@3A501
	mov	word ptr es:[bx], si	;@3A504
	les	bx, dword ptr [bp+6]	;@3A507
	mov	ax, word ptr [bp-4]	;@3A50A
	mov	word ptr es:[bx], ax	;@3A50D
	pop	di	;@3A510
	pop	si	;@3A511
	mov	sp, bp	;@3A512
	pop	bp	;@3A514
	retf	8	;@3A515
	push	bp	;@3A518
	mov	bp, sp	;@3A519
	dec	sp	;@3A51B
	dec	sp	;@3A51C
	push	si	;@3A51D
	push	di	;@3A51E
	mov	bx, word ptr ds:[65B4h]	;@3A51F
	mov	es, word ptr ds:[7A46h]	;@3A523
	push	word ptr es:[bx+10h]	;@3A527
	push	word ptr [bp+6]	;@3A52B
	db	9Ah, 61h, 0, 38h, 2	; lcall 0x238, 0x61	;@3A52E
	mov	si, ax	;@3A533
	jmp	short @@14	;@3A535
@@13:	mov	bx, word ptr ds:[65B4h]	;@3A537
	mov	es, word ptr ds:[7A46h]	;@3A53B
	mov	di, word ptr es:[bx+10h]	;@3A53F
	mov	es, word ptr ds:[65C2h]	;@3A543
	mov	ax, word ptr es:[di]	;@3A547
	mov	es, word ptr ds:[7A46h]	;@3A54A
	mov	word ptr es:[bx+10h], ax	;@3A54E
	push	di	;@3A552
	db	9Ah, 0F2h, 0, 38h, 2	; lcall 0x238, 0xf2	;@3A553
@@14:	mov	bx, word ptr ds:[65B4h]	;@3A558
	mov	es, word ptr ds:[7A46h]	;@3A55C
	mov	ax, word ptr es:[bx+10h]	;@3A560
	cmp	ax, word ptr [bp+6]	;@3A564
	jne	@@13	;@3A567
	or	si, si	;@3A569
	jne	@@15	;@3A56B
	mov	ax, word ptr [bp+8]	;@3A56D
	jmp	short @@18	;@3A570
@@15:	mov	bx, word ptr [bp+8]	;@3A572
	mov	es, word ptr ds:[83A2h]	;@3A575
	push	word ptr es:[bx+8]	;@3A579
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3A57D
	or	ax, dx	;@3A582
	jne	@@16	;@3A584
	push	word ptr [bp+8]	;@3A586
	push	si	;@3A589
	jmp	short @@17	;@3A58A
@@16:	mov	word ptr [bp-2], 0	;@3A58C
	push	ss	;@3A591
	lea	ax, [bp+8]	;@3A592
	push	ax	;@3A595
	push	ss	;@3A596
	lea	ax, [bp-2]	;@3A597
	push	ax	;@3A59A
	push	cs	;@3A59B
	call	X023_1B	;@3A59C
	push	word ptr [bp-2]	;@3A59F
	push	si	;@3A5A2
	push	cs	;@3A5A3
	call	X023_0C	;@3A5A4
	push	ax	;@3A5A7
	push	word ptr [bp+8]	;@3A5A8
@@17:	push	cs	;@3A5AB
	call	X023_0C	;@3A5AC
	push	ax	;@3A5AF
	xor	ax, ax	;@3A5B0
	push	ax	;@3A5B2
	push	ax	;@3A5B3
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@3A5B4
@@18:	pop	di	;@3A5B9
	pop	si	;@3A5BA
	mov	sp, bp	;@3A5BB
	pop	bp	;@3A5BD
	retf	4	;@3A5BE
O091	ends

G3A5C1	segment byte public 'CODE'
	db	7Eh, 3, 0A2h, 2, 0E2h, 1, 43h, 1, 29h, 1, 0F0h, 0, 84h, 0, 71h	;@3A5C1
	db	0, 0A5h, 7, 86h, 7, 0EBh, 6, 0C1h, 6, 0B3h, 6, 8Eh, 6, 62h, 6
	db	46h, 6, 0F0h, 5, 0D9h, 5, 64h, 5, 3Dh, 5, 34h, 5, 6Fh, 4, 0E7h
	db	0Bh, 0D4h, 0Bh, 84h, 0Ah, 48h, 0Ah, 1Bh, 0Ah, 42h, 9, 17h, 9, 49h
	db	0Dh, 0B0h, 0Ch, 44h, 0Ch, 0B0h, 13h, 0A1h, 13h, 89h, 13h, 67h
	db	17h, 30h, 17h, 6, 17h, 0E1h, 16h, 38h, 16h, 0DFh, 15h, 2Bh, 15h
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G3A5C1	ends

O092	segment para public 'CODE'
	assume	cs:O092
END_BRACE_INIT:	inc	bp	;@3A620
	push	bp	;@3A621
	mov	bp, sp	;@3A622
	cmp	word ptr ds:[60DEh], 6	;@3A624
	je	@@5	;@3A629
	mov	bx, word ptr ds:[60DEh]	;@3A62B
	shl	bx, 1	;@3A62F
	mov	ax, word ptr ds:[6616h]	;@3A631
	test	word ptr [bx+7D3h], ax	;@3A634
	je	@@1	;@3A638
	mov	ax, 46h	;@3A63A
	jmp	short @@2	;@3A63D
@@1:	mov	ax, 0E6h	;@3A63F
@@2:	push	ax	;@3A642
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@3A643
	mov	byte ptr ds:[6694h], 1	;@3A648
	jmp	short @@4	;@3A64D
@@3:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3A64F
@@4:	mov	bx, word ptr ds:[60DEh]	;@3A654
	shl	bx, 1	;@3A658
	test	word ptr [bx+7D3h], 200h	;@3A65A
	je	@@3	;@3A660
@@5:	cmp	word ptr ds:[60DEh], 6	;@3A662
	jne	@@6	;@3A667
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3A669
@@6:	pop	bp	;@3A66E
	dec	bp	;@3A66F
	ret	;@3A670
PAD_INIT_DATA:	inc	bp	;@3A671
	push	bp	;@3A672
	mov	bp, sp	;@3A673
	les	bx, dword ptr [bp+4]	;@3A675
	mov	ax, word ptr es:[bx+2]	;@3A678
	mov	dx, word ptr es:[bx]	;@3A67C
	cmp	ax, word ptr [bp+0Ah]	;@3A67F
	jg	@@2	;@3A682
	jl	@@1	;@3A684
	cmp	dx, word ptr [bp+8]	;@3A686
	jae	@@2	;@3A689
@@1:	les	bx, dword ptr [bp+4]	;@3A68B
	mov	ax, word ptr [bp+8]	;@3A68E
	sub	ax, word ptr es:[bx]	;@3A691
	push	ax	;@3A694
	db	9Ah, 4Dh, 0, 0D0h, 1	; lcall 0x1d0, 0x4d	;@3A695
	les	bx, dword ptr [bp+4]	;@3A69A
	mov	ax, word ptr [bp+0Ah]	;@3A69D
	mov	dx, word ptr [bp+8]	;@3A6A0
	mov	word ptr es:[bx+2], ax	;@3A6A3
	mov	word ptr es:[bx], dx	;@3A6A7
@@2:	pop	bp	;@3A6AA
	dec	bp	;@3A6AB
	ret	8	;@3A6AC
L3A6AF:	push	bp	;@3A6AF
	mov	bp, sp	;@3A6B0
	push	si	;@3A6B2
	mov	si, word ptr [bp+6]	;@3A6B3
	jmp	short @@2	;@3A6B6
@@1:	mov	es, word ptr ds:[83A2h]	;@3A6B8
	mov	si, word ptr es:[si+0Ah]	;@3A6BC
@@2:	mov	es, word ptr ds:[83A2h]	;@3A6C0
	cmp	word ptr es:[si], 35h	;@3A6C4
	je	@@1	;@3A6C8
	cmp	word ptr es:[si], 2	;@3A6CA
	je	@@3	;@3A6CE
	cmp	word ptr es:[si], 3	;@3A6D0
	je	@@3	;@3A6D4
	cmp	word ptr es:[si], 48h	;@3A6D6
	jne	@@4	;@3A6DA
@@3:	mov	al, 1	;@3A6DC
	jmp	@@12	;@3A6DE
@@4:	mov	es, word ptr ds:[83A2h]	;@3A6E1
	cmp	word ptr es:[si], 8	;@3A6E5
	jne	@@6	;@3A6E9
	mov	bx, word ptr es:[si+0Ah]	;@3A6EB
	cmp	word ptr es:[bx], 2	;@3A6EF
	jne	@@5	;@3A6F3
	mov	si, word ptr es:[si+0Ch]	;@3A6F5
	jmp	short @@7	;@3A6F9
@@5:	mov	es, word ptr ds:[83A2h]	;@3A6FB
	mov	si, word ptr es:[si+0Ah]	;@3A6FF
	jmp	short @@7	;@3A703
@@6:	mov	es, word ptr ds:[83A2h]	;@3A705
	cmp	word ptr es:[si], 9	;@3A709
	jne	@@7	;@3A70D
	mov	bx, word ptr es:[si+0Ch]	;@3A70F
	cmp	word ptr es:[bx], 2	;@3A713
	jne	@@7	;@3A717
	mov	si, word ptr es:[si+0Ah]	;@3A719
@@7:	mov	es, word ptr ds:[83A2h]	;@3A71D
	cmp	word ptr es:[si], 32h	;@3A721
	je	@@8	;@3A725
	jmp	short @@11	;@3A727
@@8:	mov	es, word ptr ds:[83A2h]	;@3A729
	mov	si, word ptr es:[si+0Ah]	;@3A72D
	cmp	word ptr es:[si], 1	;@3A731
	jne	@@11	;@3A735
	mov	bx, word ptr es:[si+0Ah]	;@3A737
	mov	es, word ptr ds:[662Ch]	;@3A73B
	mov	al, byte ptr es:[bx+7]	;@3A73F
	mov	ah, 0	;@3A743
	sar	ax, 1	;@3A745
	sar	ax, 1	;@3A747
	sar	ax, 1	;@3A749
	cmp	ax, 5	;@3A74B
	jne	@@9	;@3A74E
	jmp	short @@11	;@3A750
@@9:	mov	es, word ptr ds:[83A2h]	;@3A752
	mov	bx, word ptr es:[si+8]	;@3A756
	mov	es, word ptr ds:[65B6h]	;@3A75A
	cmp	word ptr es:[bx], 12h	;@3A75E
	jne	@@10	;@3A762
	mov	es, word ptr ds:[83A2h]	;@3A764
	push	word ptr es:[si+0Ah]	;@3A768
	db	9Ah, 52h, 0, 38h, 2	; lcall 0x238, 0x52	;@3A76C
	jmp	@@3	;@3A771
@@10:	jmp	@@3	;@3A774
@@11:	mov	al, 0	;@3A777
@@12:	pop	si	;@3A779
	pop	bp	;@3A77A
	retf	2	;@3A77B
L3A77E:	push	bp	;@3A77E
	mov	bp, sp	;@3A77F
	sub	sp, 10h	;@3A781
	push	si	;@3A784
	push	di	;@3A785
	mov	si, word ptr [bp+6]	;@3A786
	mov	al, byte ptr ds:[65CAh]	;@3A789
	mov	byte ptr [bp-0Fh], al	;@3A78C
	mov	bx, word ptr [bp+0Eh]	;@3A78F
	mov	es, word ptr ds:[662Ch]	;@3A792
	mov	al, byte ptr es:[bx+7]	;@3A796
	mov	ah, 0	;@3A79A
	sar	ax, 1	;@3A79C
	sar	ax, 1	;@3A79E
	sar	ax, 1	;@3A7A0
	cmp	ax, 5	;@3A7A2
	jne	@@1	;@3A7A5
	mov	ax, 1	;@3A7A7
	jmp	short @@2	;@3A7AA
@@1:	xor	ax, ax	;@3A7AC
@@2:	mov	byte ptr [bp-8], al	;@3A7AE
	mov	byte ptr [bp-3], 0	;@3A7B1
	cmp	word ptr ds:[60DEh], 5	;@3A7B5
	jne	@@3	;@3A7BA
	or	si, si	;@3A7BC
	jne	@@3	;@3A7BE
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3A7C0
	mov	byte ptr [bp-3], 1	;@3A7C5
@@3:	or	si, si	;@3A7C9
	jne	@@4	;@3A7CB
	mov	ax, 8	;@3A7CD
	push	ax	;@3A7D0
	db	9Ah, 25h, 0, 0D0h, 2	; lcall 0x2d0, 0x25	;@3A7D1
	mov	si, ax	;@3A7D6
@@4:	mov	byte ptr ds:[65CAh], 0	;@3A7D8
	mov	ax, 5	;@3A7DD
	push	ax	;@3A7E0
	push	word ptr [bp+0Ch]	;@3A7E1
	db	9Ah, 0C0h, 0, 0D8h, 2	; lcall 0x2d8, 0xc0	;@3A7E4
	push	ax	;@3A7E9
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@3A7EA
	push	ax	;@3A7EF
	push	si	;@3A7F0
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@3A7F1
	push	ax	;@3A7F6
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@3A7F7
	mov	di, ax	;@3A7FC
	push	di	;@3A7FE
	push	word ptr ds:[64BAh]	;@3A7FF
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@3A803
	push	ax	;@3A808
	mov	al, 0	;@3A809
	push	ax	;@3A80B
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@3A80C
	mov	di, ax	;@3A811
	cmp	byte ptr ds:[64BCh], 0	;@3A813
	je	@@6	;@3A818
	mov	es, word ptr ds:[65B6h]	;@3A81A
	mov	bx, word ptr [bp+0Ch]	;@3A81E
	mov	bx, word ptr es:[bx]	;@3A821
	test	byte ptr [bx+9EAh], 40h	;@3A824
	jne	@@5	;@3A829
	mov	es, word ptr ds:[83A2h]	;@3A82B
	mov	bx, word ptr es:[di+8]	;@3A82F
	mov	es, word ptr ds:[65B6h]	;@3A833
	mov	bx, word ptr es:[bx]	;@3A837
	test	byte ptr [bx+9EAh], 40h	;@3A83A
	je	@@6	;@3A83F
@@5:	mov	ax, 1	;@3A841
	jmp	short @@7	;@3A844
@@6:	xor	ax, ax	;@3A846
@@7:	mov	byte ptr [bp-7], al	;@3A848
	cmp	byte ptr [bp-0Fh], 0	;@3A84B
	je	@@8	;@3A84F
	cmp	word ptr ds:[8860h], 0	;@3A851
	jne	@@8	;@3A856
	mov	ax, 1	;@3A858
	jmp	short @@9	;@3A85B
@@8:	xor	ax, ax	;@3A85D
@@9:	mov	byte ptr ds:[65CAh], al	;@3A85F
	mov	es, word ptr ds:[83A2h]	;@3A862
	cmp	word ptr es:[di], 12h	;@3A866
	jne	@@10	;@3A86A
	push	word ptr es:[di+0Ch]	;@3A86C
	push	cs	;@3A870
	call	L3A6AF	;@3A871
	or	al, al	;@3A874
	je	@@10	;@3A876
	mov	ax, 1	;@3A878
	jmp	short @@11	;@3A87B
@@10:	xor	ax, ax	;@3A87D
@@11:	mov	byte ptr [bp-9], al	;@3A87F
	cmp	byte ptr ds:[65CAh], 0	;@3A882
	jne	@@12	;@3A887
	jmp	@@24	;@3A889
@@12:	cmp	byte ptr [bp-7], 0	;@3A88C
	jne	@@13	;@3A890
	cmp	byte ptr [bp-8], 0	;@3A892
	jne	@@13	;@3A896
	mov	ah, 0	;@3A898
	or	ax, ax	;@3A89A
	je	@@13	;@3A89C
	jmp	@@17	;@3A89E
@@13:	cmp	byte ptr ds:[64BCh], 0	;@3A8A1
	jne	@@14	;@3A8A6
	jmp	@@16	;@3A8A8
@@14:	mov	al, byte ptr [bp-8]	;@3A8AB
	mov	ah, 0	;@3A8AE
	or	ax, ax	;@3A8B0
	jne	@@15	;@3A8B2
	push	word ptr [bp+0Ch]	;@3A8B4
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3A8B7
	push	ax	;@3A8BC
	db	9Ah, 4Dh, 0, 0D0h, 1	; lcall 0x1d0, 0x4d	;@3A8BD
@@15:	push	word ptr ds:[6618h]	;@3A8C2
	mov	ax, 1Dh	;@3A8C6
	push	ax	;@3A8C9
	push	word ptr [bp+0Eh]	;@3A8CA
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@3A8CD
	push	ax	;@3A8D2
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@3A8D3
	push	ax	;@3A8D8
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@3A8D9
	mov	word ptr [bp-2], ax	;@3A8DE
	mov	ax, 16h	;@3A8E1
	push	ax	;@3A8E4
	push	word ptr [bp-2]	;@3A8E5
	push	word ptr ds:[60E4h]	;@3A8E8
	les	bx, dword ptr [bp+8]	;@3A8EC
	push	word ptr es:[bx+2]	;@3A8EF
	push	word ptr es:[bx]	;@3A8F3
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3A8F6
	push	ax	;@3A8FB
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@3A8FC
	mov	word ptr [bp-2], ax	;@3A901
	push	word ptr [bp+0Ch]	;@3A904
	xor	ax, ax	;@3A907
	push	ax	;@3A909
	mov	al, 0	;@3A90A
	push	ax	;@3A90C
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@3A90D
	push	ax	;@3A912
	push	word ptr [bp-2]	;@3A913
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@3A916
	mov	word ptr [bp-2], ax	;@3A91B
	mov	ax, 18h	;@3A91E
	push	ax	;@3A921
	push	word ptr [bp-2]	;@3A922
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@3A925
	mov	word ptr [bp-2], ax	;@3A92A
	mov	ax, 5	;@3A92D
	push	ax	;@3A930
	push	word ptr [bp-2]	;@3A931
	push	si	;@3A934
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@3A935
	mov	word ptr [bp-2], ax	;@3A93A
	push	word ptr [bp-2]	;@3A93D
	db	9Ah, 34h, 0, 0A8h, 2	; lcall 0x2a8, 0x34	;@3A940
	push	di	;@3A945
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@3A946
	jmp	@@24	;@3A94B
@@16:	mov	ax, 38h	;@3A94E
	push	ax	;@3A951
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@3A952
	push	di	;@3A957
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@3A958
	push	si	;@3A95D
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@3A95E
	jmp	@@24	;@3A963
@@17:	mov	es, word ptr ds:[83A2h]	;@3A966
	mov	ax, word ptr es:[di+0Ch]	;@3A96A
	mov	word ptr [bp-2], ax	;@3A96E
	mov	word ptr es:[di+0Ch], 0	;@3A971
	push	si	;@3A977
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@3A978
	push	di	;@3A97D
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@3A97E
	mov	si, word ptr [bp-2]	;@3A983
	mov	es, word ptr ds:[83A2h]	;@3A986
	cmp	word ptr es:[si], 48h	;@3A98A
	je	@@18	;@3A98E
	jmp	@@22	;@3A990
@@18:	mov	ax, word ptr es:[si+0Ch]	;@3A993
	mov	word ptr [bp-6], ax	;@3A997
	mov	ax, word ptr es:[si+0Ah]	;@3A99A
	mov	word ptr [bp-0Ch], ax	;@3A99E
	mov	ax, word ptr es:[si+0Eh]	;@3A9A1
	mov	word ptr [bp-0Eh], ax	;@3A9A5
	push	word ptr ds:[60E4h]	;@3A9A8
	mov	ax, word ptr [bp-0Ch]	;@3A9AC
	cwd	;@3A9AF
	push	dx	;@3A9B0
	push	ax	;@3A9B1
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3A9B2
	push	ax	;@3A9B7
	db	9Ah, 6Bh, 0, 0D0h, 1	; lcall 0x1d0, 0x6b	;@3A9B8
	cmp	word ptr [bp-0Eh], 0	;@3A9BD
	jne	@@19	;@3A9C1
	jmp	@@21	;@3A9C3
@@19:	push	word ptr ds:[60E4h]	;@3A9C6
	mov	bx, word ptr [bp-0Eh]	;@3A9CA
	mov	es, word ptr ds:[662Ch]	;@3A9CD
	xor	ax, ax	;@3A9D1
	push	ax	;@3A9D3
	push	word ptr es:[bx+15h]	;@3A9D4
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3A9D8
	push	ax	;@3A9DD
	db	9Ah, 6Bh, 0, 0D0h, 1	; lcall 0x1d0, 0x6b	;@3A9DE
	mov	bx, word ptr [bp-0Eh]	;@3A9E3
	mov	es, word ptr ds:[662Ch]	;@3A9E6
	cmp	word ptr es:[bx+15h], 0	;@3A9EA
	je	@@20	;@3A9EF
	push	word ptr ds:[60E4h]	;@3A9F1
	mov	ax, word ptr [bp-6]	;@3A9F5
	cwd	;@3A9F8
	push	dx	;@3A9F9
	push	ax	;@3A9FA
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3A9FB
	push	ax	;@3AA00
	db	9Ah, 6Bh, 0, 0D0h, 1	; lcall 0x1d0, 0x6b	;@3AA01
	push	word ptr ds:[60E4h]	;@3AA06
	xor	ax, ax	;@3AA0A
	xor	dx, dx	;@3AA0C
	push	ax	;@3AA0E
	push	dx	;@3AA0F
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3AA10
	push	ax	;@3AA15
	jmp	short @@23	;@3AA16
@@20:	push	word ptr [bp-0Eh]	;@3AA18
	db	9Ah, 9Dh, 0, 0D8h, 2	; lcall 0x2d8, 0x9d	;@3AA1B
	push	ax	;@3AA20
	db	9Ah, 6Bh, 0, 0D0h, 1	; lcall 0x1d0, 0x6b	;@3AA21
	mov	bx, word ptr [bp-0Eh]	;@3AA26
	mov	es, word ptr ds:[662Ch]	;@3AA29
	mov	bx, word ptr es:[bx+4]	;@3AA2D
	mov	es, word ptr ds:[65B6h]	;@3AA31
	test	byte ptr es:[bx+0Ch], 40h	;@3AA35
	je	@@24	;@3AA3A
	push	word ptr ds:[60E4h]	;@3AA3C
	xor	ax, ax	;@3AA40
	xor	dx, dx	;@3AA42
	push	ax	;@3AA44
	push	dx	;@3AA45
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3AA46
	push	ax	;@3AA4B
	db	9Ah, 6Bh, 0, 0D0h, 1	; lcall 0x1d0, 0x6b	;@3AA4C
	jmp	short @@24	;@3AA51
@@21:	push	word ptr ds:[60E4h]	;@3AA53
	xor	ax, ax	;@3AA57
	xor	dx, dx	;@3AA59
	push	ax	;@3AA5B
	push	dx	;@3AA5C
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3AA5D
	push	ax	;@3AA62
	db	9Ah, 6Bh, 0, 0D0h, 1	; lcall 0x1d0, 0x6b	;@3AA63
	push	word ptr ds:[60E4h]	;@3AA68
	xor	ax, ax	;@3AA6C
	xor	dx, dx	;@3AA6E
	push	ax	;@3AA70
	push	dx	;@3AA71
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3AA72
	push	ax	;@3AA77
	db	9Ah, 6Bh, 0, 0D0h, 1	; lcall 0x1d0, 0x6b	;@3AA78
	push	word ptr ds:[60E4h]	;@3AA7D
	xor	ax, ax	;@3AA81
	xor	dx, dx	;@3AA83
	push	ax	;@3AA85
	push	dx	;@3AA86
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3AA87
	push	ax	;@3AA8C
	db	9Ah, 6Bh, 0, 0D0h, 1	; lcall 0x1d0, 0x6b	;@3AA8D
	jmp	short @@24	;@3AA92
@@22:	push	si	;@3AA94
@@23:	db	9Ah, 6Bh, 0, 0D0h, 1	; lcall 0x1d0, 0x6b	;@3AA95
@@24:	push	word ptr [bp+0Ch]	;@3AA9A
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3AA9D
	les	bx, dword ptr [bp+8]	;@3AAA2
	mov	cx, word ptr es:[bx+2]	;@3AAA5
	mov	bx, word ptr es:[bx]	;@3AAA9
	add	bx, ax	;@3AAAC
	adc	cx, dx	;@3AAAE
	push	bx	;@3AAB0
	mov	bx, word ptr [bp+8]	;@3AAB1
	mov	word ptr es:[bx+2], cx	;@3AAB4
	pop	ax	;@3AAB8
	mov	word ptr es:[bx], ax	;@3AAB9
	cmp	byte ptr [bp-3], 0	;@3AABC
	je	@@26	;@3AAC0
	cmp	word ptr ds:[60DEh], 8	;@3AAC2
	jne	@@25	;@3AAC7
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3AAC9
@@25:	call	END_BRACE_INIT	;@3AACE
@@26:	pop	di	;@3AAD1
	pop	si	;@3AAD2
	mov	sp, bp	;@3AAD3
	pop	bp	;@3AAD5
	retf	0Ah	;@3AAD6
INIT_UNSIZED_ARRAY:	push	bp	;@3AAD9
	mov	bp, sp	;@3AADA
	sub	sp, 0Ah	;@3AADC
	push	si	;@3AADF
	push	di	;@3AAE0
	mov	di, word ptr [bp+16h]	;@3AAE1
	mov	si, word ptr [bp+14h]	;@3AAE4
	les	bx, dword ptr [bp+0Eh]	;@3AAE7
	mov	word ptr es:[bx+2], 0	;@3AAEA
	mov	word ptr es:[bx], 0	;@3AAF0
	mov	byte ptr [bp-1], 0	;@3AAF5
	les	bx, dword ptr [bp+6]	;@3AAF9
	mov	ax, word ptr es:[bx+2]	;@3AAFC
	mov	dx, word ptr es:[bx]	;@3AB00
	mov	word ptr [bp-4], ax	;@3AB03
	mov	word ptr [bp-6], dx	;@3AB06
	cmp	word ptr ds:[60DEh], 5	;@3AB09
	jne	@@1	;@3AB0E
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3AB10
	mov	byte ptr [bp-1], 1	;@3AB15
	cmp	word ptr ds:[60DEh], 6	;@3AB19
	jne	@@1	;@3AB1E
	mov	ax, 0CFh	;@3AB20
	push	ax	;@3AB23
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@3AB24
@@1:	cmp	word ptr ds:[60DEh], 34h	;@3AB29
	jne	@@6	;@3AB2E
	mov	es, word ptr ds:[65B6h]	;@3AB30
	cmp	word ptr es:[si], 1	;@3AB34
	je	@@5	;@3AB38
	cmp	word ptr es:[si], 2	;@3AB3A
	jne	@@6	;@3AB3E
	jmp	short @@5	;@3AB40
@@2:	mov	word ptr [bp-0Ah], 0	;@3AB42
	jmp	short @@4	;@3AB47
@@3:	les	bx, dword ptr [bp+0Eh]	;@3AB49
	add	word ptr es:[bx], 1	;@3AB4C
	adc	word ptr es:[bx+2], 0	;@3AB50
	mov	al, byte ptr [bp-8]	;@3AB55
	push	ax	;@3AB58
	db	9Ah, 7Fh, 0, 0D0h, 1	; lcall 0x1d0, 0x7f	;@3AB59
@@4:	mov	ax, word ptr [bp-0Ah]	;@3AB5E
	inc	word ptr [bp-0Ah]	;@3AB61
	push	ax	;@3AB64
	db	9Ah, 2Ah, 0, 30h, 3	; lcall 0x330, 0x2a	;@3AB65
	mov	word ptr [bp-8], ax	;@3AB6A
	cmp	ax, 0FFFFh	;@3AB6D
	jne	@@3	;@3AB70
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3AB72
@@5:	cmp	word ptr ds:[60DEh], 34h	;@3AB77
	je	@@2	;@3AB7C
	mov	al, 0	;@3AB7E
	push	ax	;@3AB80
	db	9Ah, 7Fh, 0, 0D0h, 1	; lcall 0x1d0, 0x7f	;@3AB81
	les	bx, dword ptr [bp+0Eh]	;@3AB86
	add	word ptr es:[bx], 1	;@3AB89
	adc	word ptr es:[bx+2], 0	;@3AB8D
	mov	ax, word ptr es:[bx+2]	;@3AB92
	mov	dx, word ptr es:[bx]	;@3AB96
	les	bx, dword ptr [bp+6]	;@3AB99
	add	word ptr es:[bx], dx	;@3AB9C
	adc	word ptr es:[bx+2], ax	;@3AB9F
	jmp	@@14	;@3ABA3
@@6:	mov	al, byte ptr [bp-1]	;@3ABA6
	mov	ah, 0	;@3ABA9
	or	ax, ax	;@3ABAB
	je	@@7	;@3ABAD
	jmp	@@12	;@3ABAF
@@7:	mov	ax, 15Dh	;@3ABB2
	jmp	@@11	;@3ABB5
@@8:	mov	es, word ptr ds:[662Ch]	;@3ABB8
	mov	al, byte ptr es:[di+7]	;@3ABBC
	mov	ah, 0	;@3ABC0
	sar	ax, 1	;@3ABC2
	sar	ax, 1	;@3ABC4
	sar	ax, 1	;@3ABC6
	cmp	ax, 5	;@3ABC8
	jne	@@9	;@3ABCB
	les	bx, dword ptr [bp+6]	;@3ABCD
	mov	ax, word ptr [bp-4]	;@3ABD0
	mov	dx, word ptr [bp-6]	;@3ABD3
	mov	word ptr es:[bx+2], ax	;@3ABD6
	mov	word ptr es:[bx], dx	;@3ABDA
	jmp	short @@10	;@3ABDD
@@9:	push	word ptr [bp-4]	;@3ABDF
	push	word ptr [bp-6]	;@3ABE2
	push	word ptr [bp+8]	;@3ABE5
	push	word ptr [bp+6]	;@3ABE8
	call	PAD_INIT_DATA	;@3ABEB
@@10:	push	di	;@3ABEE
	push	si	;@3ABEF
	push	word ptr [bp+8]	;@3ABF0
	push	word ptr [bp+6]	;@3ABF3
	mov	al, byte ptr [bp+12h]	;@3ABF6
	push	ax	;@3ABF9
	mov	al, 1	;@3ABFA
	push	ax	;@3ABFC
	nop	;@3ABFD
	push	cs	;@3ABFE
	call	L3B228	;@3ABFF
	les	bx, dword ptr [bp+0Eh]	;@3AC02
	add	word ptr es:[bx], 1	;@3AC05
	adc	word ptr es:[bx+2], 0	;@3AC09
	mov	ax, word ptr [bp-4]	;@3AC0E
	mov	dx, word ptr [bp-6]	;@3AC11
	add	dx, word ptr [bp+0Ah]	;@3AC14
	adc	ax, word ptr [bp+0Ch]	;@3AC17
	mov	word ptr [bp-4], ax	;@3AC1A
	mov	word ptr [bp-6], dx	;@3AC1D
	cmp	word ptr ds:[60DEh], 6	;@3AC20
	je	@@12	;@3AC25
	mov	ax, 8	;@3AC27
	push	ax	;@3AC2A
	mov	ax, 0CAh	;@3AC2B
	push	ax	;@3AC2E
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@3AC2F
	cmp	word ptr ds:[60DEh], 8	;@3AC34
	jne	@@12	;@3AC39
	mov	ax, 0CFh	;@3AC3B
@@11:	push	ax	;@3AC3E
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@3AC3F
@@12:	cmp	word ptr ds:[60DEh], 5	;@3AC44
	jne	@@13	;@3AC49
	jmp	@@8	;@3AC4B
@@13:	mov	bx, word ptr ds:[60DEh]	;@3AC4E
	shl	bx, 1	;@3AC52
	mov	ax, word ptr ds:[6616h]	;@3AC54
	test	word ptr [bx+7D3h], ax	;@3AC57
	je	@@14	;@3AC5B
	jmp	@@8	;@3AC5D
@@14:	cmp	byte ptr [bp-1], 0	;@3AC60
	je	@@16	;@3AC64
	cmp	word ptr ds:[60DEh], 8	;@3AC66
	jne	@@15	;@3AC6B
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3AC6D
@@15:	call	END_BRACE_INIT	;@3AC72
@@16:	pop	di	;@3AC75
	pop	si	;@3AC76
	mov	sp, bp	;@3AC77
	pop	bp	;@3AC79
	retf	12h	;@3AC7A
INIT_SIZED_ARRAY:	push	bp	;@3AC7D
	mov	bp, sp	;@3AC7E
	sub	sp, 0Ah	;@3AC80
	push	si	;@3AC83
	push	di	;@3AC84
	mov	di, word ptr [bp+16h]	;@3AC85
	mov	byte ptr [bp-1], 0	;@3AC88
	les	bx, dword ptr [bp+6]	;@3AC8C
	mov	ax, word ptr es:[bx+2]	;@3AC8F
	mov	dx, word ptr es:[bx]	;@3AC93
	mov	word ptr [bp-4], ax	;@3AC96
	mov	word ptr [bp-6], dx	;@3AC99
	cmp	word ptr ds:[60DEh], 5	;@3AC9C
	jne	@@1	;@3ACA1
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3ACA3
	mov	byte ptr [bp-1], 1	;@3ACA8
	cmp	word ptr ds:[60DEh], 6	;@3ACAC
	jne	@@1	;@3ACB1
	mov	ax, 0CFh	;@3ACB3
	push	ax	;@3ACB6
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@3ACB7
@@1:	cmp	word ptr ds:[60DEh], 34h	;@3ACBC
	je	@@2	;@3ACC1
	jmp	@@16	;@3ACC3
@@2:	mov	es, word ptr ds:[65B6h]	;@3ACC6
	cmp	word ptr es:[di], 1	;@3ACCA
	je	@@3	;@3ACCE
	cmp	word ptr es:[di], 2	;@3ACD0
	je	@@3	;@3ACD4
	jmp	@@16	;@3ACD6
@@3:	xor	si, si	;@3ACD9
	jmp	short @@10	;@3ACDB
@@4:	mov	word ptr [bp-0Ah], 0	;@3ACDD
	jmp	short @@7	;@3ACE2
@@5:	inc	si	;@3ACE4
	xor	ax, ax	;@3ACE5
	cmp	ax, word ptr [bp+10h]	;@3ACE7
	jg	@@7	;@3ACEA
	jne	@@6	;@3ACEC
	cmp	si, word ptr [bp+0Eh]	;@3ACEE
	ja	@@7	;@3ACF1
@@6:	mov	al, byte ptr [bp-8]	;@3ACF3
	push	ax	;@3ACF6
	db	9Ah, 7Fh, 0, 0D0h, 1	; lcall 0x1d0, 0x7f	;@3ACF7
@@7:	mov	ax, word ptr [bp-0Ah]	;@3ACFC
	inc	word ptr [bp-0Ah]	;@3ACFF
	push	ax	;@3AD02
	db	9Ah, 2Ah, 0, 30h, 3	; lcall 0x330, 0x2a	;@3AD03
	mov	word ptr [bp-8], ax	;@3AD08
	cmp	ax, 0FFFFh	;@3AD0B
	jne	@@5	;@3AD0E
	or	si, si	;@3AD10
	jne	@@9	;@3AD12
	cmp	word ptr [bp+10h], 0	;@3AD14
	jl	@@9	;@3AD18
	jg	@@8	;@3AD1A
	cmp	word ptr [bp+0Eh], 0	;@3AD1C
	jbe	@@9	;@3AD20
@@8:	mov	si, 1	;@3AD22
	mov	al, 0	;@3AD25
	push	ax	;@3AD27
	db	9Ah, 7Fh, 0, 0D0h, 1	; lcall 0x1d0, 0x7f	;@3AD28
@@9:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3AD2D
@@10:	cmp	word ptr ds:[60DEh], 34h	;@3AD32
	je	@@4	;@3AD37
	xor	ax, ax	;@3AD39
	cmp	ax, word ptr [bp+10h]	;@3AD3B
	jg	@@12	;@3AD3E
	jne	@@11	;@3AD40
	cmp	si, word ptr [bp+0Eh]	;@3AD42
	ja	@@12	;@3AD45
@@11:	cmp	byte ptr ds:[64BCh], 0	;@3AD47
	je	@@13	;@3AD4C
	xor	ax, ax	;@3AD4E
	mov	dx, word ptr [bp+10h]	;@3AD50
	mov	bx, word ptr [bp+0Eh]	;@3AD53
	add	bx, -1	;@3AD56
	adc	dx, -1	;@3AD59
	cmp	ax, dx	;@3AD5C
	jl	@@13	;@3AD5E
	jg	@@12	;@3AD60
	cmp	si, bx	;@3AD62
	jbe	@@13	;@3AD64
@@12:	mov	ax, 38h	;@3AD66
	push	ax	;@3AD69
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@3AD6A
	jmp	short @@15	;@3AD6F
@@13:	xor	ax, ax	;@3AD71
	cmp	ax, word ptr [bp+10h]	;@3AD73
	jg	@@15	;@3AD76
	jl	@@14	;@3AD78
	cmp	si, word ptr [bp+0Eh]	;@3AD7A
	jae	@@15	;@3AD7D
@@14:	mov	word ptr [bp+10h], 0	;@3AD7F
	mov	word ptr [bp+0Eh], si	;@3AD84
@@15:	les	bx, dword ptr [bp+6]	;@3AD87
	mov	ax, word ptr [bp+10h]	;@3AD8A
	mov	dx, word ptr [bp+0Eh]	;@3AD8D
	add	word ptr es:[bx], dx	;@3AD90
	adc	word ptr es:[bx+2], ax	;@3AD93
	jmp	@@30	;@3AD97
@@16:	mov	al, byte ptr [bp-1]	;@3AD9A
	mov	ah, 0	;@3AD9D
	or	ax, ax	;@3AD9F
	je	@@17	;@3ADA1
	jmp	@@23	;@3ADA3
@@17:	mov	ax, 15Dh	;@3ADA6
	jmp	@@22	;@3ADA9
@@18:	mov	bx, word ptr [bp+18h]	;@3ADAC
	mov	es, word ptr ds:[662Ch]	;@3ADAF
	mov	al, byte ptr es:[bx+7]	;@3ADB3
	mov	ah, 0	;@3ADB7
	sar	ax, 1	;@3ADB9
	sar	ax, 1	;@3ADBB
	sar	ax, 1	;@3ADBD
	cmp	ax, 5	;@3ADBF
	jne	@@19	;@3ADC2
	les	bx, dword ptr [bp+6]	;@3ADC4
	mov	ax, word ptr [bp-4]	;@3ADC7
	mov	dx, word ptr [bp-6]	;@3ADCA
	mov	word ptr es:[bx+2], ax	;@3ADCD
	mov	word ptr es:[bx], dx	;@3ADD1
	jmp	short @@20	;@3ADD4
@@19:	push	word ptr [bp-4]	;@3ADD6
	push	word ptr [bp-6]	;@3ADD9
	push	word ptr [bp+8]	;@3ADDC
	push	word ptr [bp+6]	;@3ADDF
	call	PAD_INIT_DATA	;@3ADE2
@@20:	push	word ptr [bp+18h]	;@3ADE5
	push	di	;@3ADE8
	push	word ptr [bp+8]	;@3ADE9
	push	word ptr [bp+6]	;@3ADEC
	mov	al, byte ptr [bp+14h]	;@3ADEF
	push	ax	;@3ADF2
	mov	al, byte ptr [bp+12h]	;@3ADF3
	push	ax	;@3ADF6
	nop	;@3ADF7
	push	cs	;@3ADF8
	call	L3B228	;@3ADF9
	mov	ax, word ptr [bp+10h]	;@3ADFC
	mov	dx, word ptr [bp+0Eh]	;@3ADFF
	add	dx, -1	;@3AE02
	adc	ax, 0FFFFh	;@3AE05
	mov	word ptr [bp+10h], ax	;@3AE08
	mov	word ptr [bp+0Eh], dx	;@3AE0B
	mov	ax, word ptr [bp-4]	;@3AE0E
	mov	dx, word ptr [bp-6]	;@3AE11
	add	dx, word ptr [bp+0Ah]	;@3AE14
	adc	ax, word ptr [bp+0Ch]	;@3AE17
	mov	word ptr [bp-4], ax	;@3AE1A
	mov	word ptr [bp-6], dx	;@3AE1D
	cmp	word ptr [bp+10h], 0	;@3AE20
	jl	@@23	;@3AE24
	jg	@@21	;@3AE26
	cmp	word ptr [bp+0Eh], 0	;@3AE28
	jbe	@@23	;@3AE2C
@@21:	cmp	word ptr ds:[60DEh], 6	;@3AE2E
	je	@@23	;@3AE33
	mov	ax, 8	;@3AE35
	push	ax	;@3AE38
	mov	ax, 0CAh	;@3AE39
	push	ax	;@3AE3C
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@3AE3D
	cmp	word ptr ds:[60DEh], 8	;@3AE42
	jne	@@23	;@3AE47
	mov	ax, 0CFh	;@3AE49
@@22:	push	ax	;@3AE4C
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@3AE4D
@@23:	cmp	word ptr [bp+10h], 0	;@3AE52
	jl	@@26	;@3AE56
	jg	@@24	;@3AE58
	cmp	word ptr [bp+0Eh], 0	;@3AE5A
	jbe	@@26	;@3AE5E
@@24:	cmp	word ptr ds:[60DEh], 5	;@3AE60
	jne	@@25	;@3AE65
	jmp	@@18	;@3AE67
@@25:	mov	bx, word ptr ds:[60DEh]	;@3AE6A
	shl	bx, 1	;@3AE6E
	mov	ax, word ptr ds:[6616h]	;@3AE70
	test	word ptr [bx+7D3h], ax	;@3AE73
	je	@@26	;@3AE77
	jmp	@@18	;@3AE79
@@26:	cmp	byte ptr ds:[64BCh], 0	;@3AE7C
	je	@@30	;@3AE81
	cmp	word ptr [bp+10h], 0	;@3AE83
	jl	@@30	;@3AE87
	jg	@@27	;@3AE89
	cmp	word ptr [bp+0Eh], 0	;@3AE8B
	jbe	@@30	;@3AE8F
@@27:	mov	es, word ptr ds:[65B6h]	;@3AE91
	test	byte ptr es:[di+2], 4	;@3AE95
	je	@@30	;@3AE9A
	mov	bx, word ptr [bp+18h]	;@3AE9C
	mov	es, word ptr ds:[662Ch]	;@3AE9F
	mov	al, byte ptr es:[bx+7]	;@3AEA3
	mov	ah, 0	;@3AEA7
	sar	ax, 1	;@3AEA9
	sar	ax, 1	;@3AEAB
	sar	ax, 1	;@3AEAD
	cmp	ax, 5	;@3AEAF
	jne	@@28	;@3AEB2
	les	bx, dword ptr [bp+6]	;@3AEB4
	mov	ax, word ptr [bp-4]	;@3AEB7
	mov	dx, word ptr [bp-6]	;@3AEBA
	mov	word ptr es:[bx+2], ax	;@3AEBD
	mov	word ptr es:[bx], dx	;@3AEC1
	jmp	short @@29	;@3AEC4
@@28:	push	word ptr [bp-4]	;@3AEC6
	push	word ptr [bp-6]	;@3AEC9
	push	word ptr [bp+8]	;@3AECC
	push	word ptr [bp+6]	;@3AECF
	call	PAD_INIT_DATA	;@3AED2
@@29:	push	word ptr [bp+10h]	;@3AED5
	push	word ptr [bp+0Eh]	;@3AED8
	push	word ptr [bp+18h]	;@3AEDB
	push	di	;@3AEDE
	push	word ptr [bp+8]	;@3AEDF
	push	word ptr [bp+6]	;@3AEE2
	mov	al, byte ptr [bp+14h]	;@3AEE5
	push	ax	;@3AEE8
	mov	al, byte ptr [bp+12h]	;@3AEE9
	push	ax	;@3AEEC
	db	9Ah, 39h, 0, 0A8h, 2	; lcall 0x2a8, 0x39	;@3AEED
@@30:	cmp	byte ptr [bp-1], 0	;@3AEF2
	je	@@32	;@3AEF6
	cmp	word ptr ds:[60DEh], 8	;@3AEF8
	jne	@@31	;@3AEFD
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3AEFF
@@31:	call	END_BRACE_INIT	;@3AF04
@@32:	pop	di	;@3AF07
	pop	si	;@3AF08
	mov	sp, bp	;@3AF09
	pop	bp	;@3AF0B
	retf	14h	;@3AF0C
BITFIELD_UNIT_SIZE:	push	bp	;@3AF0F
	mov	bp, sp	;@3AF10
	dec	sp	;@3AF12
	dec	sp	;@3AF13
	push	si	;@3AF14
	push	di	;@3AF15
	mov	si, word ptr [bp+6]	;@3AF16
	mov	es, word ptr ds:[7AC0h]	;@3AF19
	mov	di, word ptr es:[si+6]	;@3AF1D
	jmp	short @@2	;@3AF21
@@1:	mov	es, word ptr ds:[7AC0h]	;@3AF23
	mov	si, word ptr es:[si]	;@3AF27
@@2:	mov	es, word ptr ds:[7AC0h]	;@3AF2A
	cmp	word ptr es:[si], 0	;@3AF2E
	je	@@3	;@3AF32
	test	byte ptr es:[si+4], 3	;@3AF34
	jne	@@1	;@3AF39
	cmp	word ptr es:[si+6], di	;@3AF3B
	je	@@1	;@3AF3F
@@3:	mov	es, word ptr ds:[7AC0h]	;@3AF41
	cmp	word ptr es:[si+6], di	;@3AF45
	je	@@4	;@3AF49
	mov	ax, word ptr es:[si+6]	;@3AF4B
	sub	ax, di	;@3AF4F
	jmp	short @@6	;@3AF51
@@4:	push	word ptr [bp+8]	;@3AF53
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3AF56
	sub	ax, di	;@3AF5B
	mov	word ptr [bp-2], ax	;@3AF5D
	cmp	ax, word ptr ds:[6370h]	;@3AF60
	jbe	@@5	;@3AF64
	mov	ax, word ptr ds:[6370h]	;@3AF66
	jmp	short @@6	;@3AF69
@@5:	mov	ax, word ptr [bp-2]	;@3AF6B
@@6:	pop	di	;@3AF6E
	pop	si	;@3AF6F
	mov	sp, bp	;@3AF70
	pop	bp	;@3AF72
	retf	4	;@3AF73
INIT_STRUCT_MEMBERS:	push	bp	;@3AF76
	mov	bp, sp	;@3AF77
	sub	sp, 1Ch	;@3AF79
	push	si	;@3AF7C
	push	di	;@3AF7D
	mov	word ptr [bp-0Ch], 0	;@3AF7E
	mov	word ptr [bp-0Eh], 0	;@3AF83
	xor	di, di	;@3AF88
	mov	byte ptr [bp-19h], 0	;@3AF8A
	cmp	word ptr ds:[60DEh], 5	;@3AF8E
	jne	@@1	;@3AF93
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3AF95
	mov	byte ptr [bp-19h], 1	;@3AF9A
	cmp	word ptr ds:[60DEh], 6	;@3AF9E
	jne	@@2	;@3AFA3
	mov	ax, 0CFh	;@3AFA5
	push	ax	;@3AFA8
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@3AFA9
	jmp	short @@2	;@3AFAE
@@1:	mov	ax, 15Dh	;@3AFB0
	push	ax	;@3AFB3
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@3AFB4
@@2:	mov	byte ptr [bp-1], 0	;@3AFB9
	les	bx, dword ptr [bp+6]	;@3AFBD
	mov	ax, word ptr es:[bx+2]	;@3AFC0
	mov	dx, word ptr es:[bx]	;@3AFC4
	mov	word ptr [bp-4], ax	;@3AFC7
	mov	word ptr [bp-6], dx	;@3AFCA
	mov	word ptr [bp-1Ch], 0	;@3AFCD
	mov	bx, word ptr [bp+0Ah]	;@3AFD2
	mov	es, word ptr ds:[65B6h]	;@3AFD5
	mov	bx, word ptr es:[bx+5]	;@3AFD9
	mov	es, word ptr ds:[615Ah]	;@3AFDD
	mov	si, word ptr es:[bx+2]	;@3AFE1
	jmp	@@19	;@3AFE5
@@3:	mov	es, word ptr ds:[7AC0h]	;@3AFE8
	mov	byte ptr es:[4], 0	;@3AFEC
	jmp	short @@5	;@3AFF2
@@4:	mov	es, word ptr ds:[7AC0h]	;@3AFF4
	mov	si, word ptr es:[si]	;@3AFF8
@@5:	mov	es, word ptr ds:[7AC0h]	;@3AFFB
	test	byte ptr es:[si+4], 3	;@3AFFF
	jne	@@4	;@3B004
	test	byte ptr es:[si+4], 20h	;@3B006
	je	@@6	;@3B00B
	mov	al, byte ptr es:[si+4]	;@3B00D
	mov	ah, 0	;@3B011
	test	ax, 80h	;@3B013
	je	@@4	;@3B016
@@6:	or	si, si	;@3B018
	jne	@@7	;@3B01A
	jmp	@@19	;@3B01C
@@7:	mov	es, word ptr ds:[7AC0h]	;@3B01F
	mov	ax, word ptr [bp-4]	;@3B023
	mov	dx, word ptr [bp-6]	;@3B026
	add	dx, word ptr es:[si+6]	;@3B029
	adc	ax, 0	;@3B02D
	mov	word ptr [bp-8], ax	;@3B030
	mov	word ptr [bp-0Ah], dx	;@3B033
	test	byte ptr es:[si+4], 40h	;@3B036
	jne	@@8	;@3B03B
	jmp	@@14	;@3B03D
@@8:	mov	al, byte ptr es:[si+5]	;@3B040
	mov	ah, 0	;@3B044
	and	ax, 7	;@3B046
	mov	word ptr [bp-16h], ax	;@3B049
	mov	al, byte ptr es:[si+5]	;@3B04C
	mov	ah, 0	;@3B050
	sar	ax, 1	;@3B052
	sar	ax, 1	;@3B054
	sar	ax, 1	;@3B056
	mov	word ptr [bp-18h], ax	;@3B058
	mov	al, byte ptr [bp-1]	;@3B05B
	mov	ah, 0	;@3B05E
	or	ax, ax	;@3B060
	je	@@9	;@3B062
	les	bx, dword ptr [bp+6]	;@3B064
	mov	ax, word ptr es:[bx+2]	;@3B067
	mov	dx, word ptr es:[bx]	;@3B06B
	cmp	ax, word ptr [bp-8]	;@3B06E
	jne	@@9	;@3B071
	cmp	dx, word ptr [bp-0Ah]	;@3B073
	je	@@13	;@3B076
@@9:	cmp	byte ptr [bp-1], 0	;@3B078
	je	@@12	;@3B07C
	mov	al, byte ptr [bp-1Ch]	;@3B07E
	and	al, 0FFh	;@3B081
	push	ax	;@3B083
	db	9Ah, 7Fh, 0, 0D0h, 1	; lcall 0x1d0, 0x7f	;@3B084
	mov	cl, 8	;@3B089
	shr	word ptr [bp-1Ch], cl	;@3B08B
	sub	di, 8	;@3B08E
	cmp	word ptr [bp-0Ch], 0	;@3B091
	jl	@@11	;@3B095
	jg	@@10	;@3B097
	cmp	word ptr [bp-0Eh], 1	;@3B099
	jbe	@@11	;@3B09D
@@10:	mov	al, byte ptr [bp-1Ch]	;@3B09F
	push	ax	;@3B0A2
	db	9Ah, 7Fh, 0, 0D0h, 1	; lcall 0x1d0, 0x7f	;@3B0A3
	mov	word ptr [bp-1Ch], 0	;@3B0A8
	xor	di, di	;@3B0AD
@@11:	les	bx, dword ptr [bp+6]	;@3B0AF
	mov	ax, word ptr [bp-0Ch]	;@3B0B2
	mov	dx, word ptr [bp-0Eh]	;@3B0B5
	add	word ptr es:[bx], dx	;@3B0B8
	adc	word ptr es:[bx+2], ax	;@3B0BB
@@12:	mov	byte ptr [bp-1], 1	;@3B0BF
	push	word ptr [bp-8]	;@3B0C3
	push	word ptr [bp-0Ah]	;@3B0C6
	push	word ptr [bp+8]	;@3B0C9
	push	word ptr [bp+6]	;@3B0CC
	call	PAD_INIT_DATA	;@3B0CF
	push	word ptr [bp+0Ah]	;@3B0D2
	push	si	;@3B0D5
	push	cs	;@3B0D6
	call	BITFIELD_UNIT_SIZE	;@3B0D7
	mov	word ptr [bp-0Ch], 0	;@3B0DA
	mov	word ptr [bp-0Eh], ax	;@3B0DF
@@13:	mov	ax, 8	;@3B0E2
	push	ax	;@3B0E5
	push	ss	;@3B0E6
	lea	ax, [bp-12h]	;@3B0E7
	push	ax	;@3B0EA
	db	9Ah, 2Fh, 0, 0B0h, 3	; lcall 0x3b0, 0x2f	;@3B0EB
	mov	ax, 1	;@3B0F0
	mov	cl, byte ptr [bp-18h]	;@3B0F3
	shl	ax, cl	;@3B0F6
	dec	ax	;@3B0F8
	and	ax, word ptr [bp-12h]	;@3B0F9
	mov	word ptr [bp-14h], ax	;@3B0FC
	mov	cl, byte ptr [bp-16h]	;@3B0FF
	shl	ax, cl	;@3B102
	or	word ptr [bp-1Ch], ax	;@3B104
	mov	ax, word ptr [bp-18h]	;@3B107
	add	ax, word ptr [bp-16h]	;@3B10A
	mov	di, ax	;@3B10D
	jmp	short @@18	;@3B10F
@@14:	cmp	byte ptr [bp-1], 0	;@3B111
	je	@@17	;@3B115
	mov	al, byte ptr [bp-1Ch]	;@3B117
	and	al, 0FFh	;@3B11A
	push	ax	;@3B11C
	db	9Ah, 7Fh, 0, 0D0h, 1	; lcall 0x1d0, 0x7f	;@3B11D
	cmp	word ptr [bp-0Ch], 0	;@3B122
	jl	@@16	;@3B126
	jg	@@15	;@3B128
	cmp	word ptr [bp-0Eh], 1	;@3B12A
	jbe	@@16	;@3B12E
@@15:	mov	ax, word ptr [bp-1Ch]	;@3B130
	mov	cl, 8	;@3B133
	shr	ax, cl	;@3B135
	push	ax	;@3B137
	db	9Ah, 7Fh, 0, 0D0h, 1	; lcall 0x1d0, 0x7f	;@3B138
@@16:	mov	word ptr [bp-1Ch], 0	;@3B13D
	les	bx, dword ptr [bp+6]	;@3B142
	mov	ax, word ptr [bp-0Ch]	;@3B145
	mov	dx, word ptr [bp-0Eh]	;@3B148
	add	word ptr es:[bx], dx	;@3B14B
	adc	word ptr es:[bx+2], ax	;@3B14E
	mov	byte ptr [bp-1], 0	;@3B152
	xor	di, di	;@3B156
@@17:	push	word ptr [bp-8]	;@3B158
	push	word ptr [bp-0Ah]	;@3B15B
	push	word ptr [bp+8]	;@3B15E
	push	word ptr [bp+6]	;@3B161
	call	PAD_INIT_DATA	;@3B164
	push	word ptr [bp+0Ch]	;@3B167
	mov	es, word ptr ds:[7AC0h]	;@3B16A
	push	word ptr es:[si+8]	;@3B16E
	push	word ptr [bp+8]	;@3B172
	push	word ptr [bp+6]	;@3B175
	mov	al, 0	;@3B178
	push	ax	;@3B17A
	push	ax	;@3B17B
	nop	;@3B17C
	push	cs	;@3B17D
	call	L3B228	;@3B17E
@@18:	mov	es, word ptr ds:[7AC0h]	;@3B181
	mov	si, word ptr es:[si]	;@3B185
	cmp	word ptr ds:[60DEh], 6	;@3B188
	je	@@19	;@3B18D
	or	si, si	;@3B18F
	je	@@19	;@3B191
	mov	ax, 8	;@3B193
	push	ax	;@3B196
	mov	ax, 0CAh	;@3B197
	push	ax	;@3B19A
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@3B19B
	cmp	word ptr ds:[60DEh], 8	;@3B1A0
	jne	@@19	;@3B1A5
	mov	ax, 0CFh	;@3B1A7
	push	ax	;@3B1AA
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@3B1AB
@@19:	or	si, si	;@3B1B0
	je	@@21	;@3B1B2
	cmp	word ptr ds:[60DEh], 5	;@3B1B4
	jne	@@20	;@3B1B9
	jmp	@@3	;@3B1BB
@@20:	mov	bx, word ptr ds:[60DEh]	;@3B1BE
	shl	bx, 1	;@3B1C2
	mov	ax, word ptr ds:[6616h]	;@3B1C4
	test	word ptr [bx+7D3h], ax	;@3B1C7
	je	@@21	;@3B1CB
	jmp	@@3	;@3B1CD
@@21:	cmp	byte ptr [bp-1], 0	;@3B1D0
	je	@@22	;@3B1D4
	mov	al, byte ptr [bp-1Ch]	;@3B1D6
	and	al, 0FFh	;@3B1D9
	push	ax	;@3B1DB
	db	9Ah, 7Fh, 0, 0D0h, 1	; lcall 0x1d0, 0x7f	;@3B1DC
	les	bx, dword ptr [bp+6]	;@3B1E1
	add	word ptr es:[bx], 1	;@3B1E4
	adc	word ptr es:[bx+2], 0	;@3B1E8
	cmp	di, 8	;@3B1ED
	jle	@@22	;@3B1F0
	mov	ax, word ptr [bp-1Ch]	;@3B1F2
	mov	cl, 8	;@3B1F5
	shr	ax, cl	;@3B1F7
	push	ax	;@3B1F9
	db	9Ah, 7Fh, 0, 0D0h, 1	; lcall 0x1d0, 0x7f	;@3B1FA
	les	bx, dword ptr [bp+6]	;@3B1FF
	add	word ptr es:[bx], 1	;@3B202
	adc	word ptr es:[bx+2], 0	;@3B206
@@22:	cmp	byte ptr [bp-19h], 0	;@3B20B
	je	@@24	;@3B20F
	cmp	word ptr ds:[60DEh], 8	;@3B211
	jne	@@23	;@3B216
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3B218
@@23:	call	END_BRACE_INIT	;@3B21D
@@24:	pop	di	;@3B220
	pop	si	;@3B221
	mov	sp, bp	;@3B222
	pop	bp	;@3B224
	retf	8	;@3B225
L3B228:	push	bp	;@3B228
	mov	bp, sp	;@3B229
	sub	sp, 6	;@3B22B
	push	si	;@3B22E
	push	di	;@3B22F
	mov	di, word ptr [bp+10h]	;@3B230
	mov	si, word ptr [bp+0Eh]	;@3B233
	mov	es, word ptr ds:[65B6h]	;@3B236
	cmp	word ptr es:[si], 11h	;@3B23A
	je	@@1	;@3B23E
	jmp	@@6	;@3B240
@@1:	cmp	byte ptr [bp+8], 0	;@3B243
	jne	@@2	;@3B247
	test	byte ptr es:[si+2], 40h	;@3B249
	je	@@3	;@3B24E
@@2:	mov	ax, 1	;@3B250
	jmp	short @@4	;@3B253
@@3:	xor	ax, ax	;@3B255
@@4:	mov	byte ptr [bp+8], al	;@3B257
	push	si	;@3B25A
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3B25B
	or	ax, dx	;@3B260
	jne	@@5	;@3B262
	push	di	;@3B264
	mov	es, word ptr ds:[65B6h]	;@3B265
	push	word ptr es:[si+7]	;@3B269
	mov	al, byte ptr [bp+8]	;@3B26D
	push	ax	;@3B270
	push	ss	;@3B271
	lea	ax, [bp-4]	;@3B272
	push	ax	;@3B275
	push	word ptr es:[si+7]	;@3B276
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3B27A
	push	dx	;@3B27F
	push	ax	;@3B280
	push	word ptr [bp+0Ch]	;@3B281
	push	word ptr [bp+0Ah]	;@3B284
	push	cs	;@3B287
	call	INIT_UNSIZED_ARRAY	;@3B288
	mov	es, word ptr ds:[65B6h]	;@3B28B
	mov	ax, word ptr [bp-2]	;@3B28F
	mov	dx, word ptr [bp-4]	;@3B292
	mov	word ptr es:[si+0Bh], ax	;@3B295
	mov	word ptr es:[si+9], dx	;@3B299
	jmp	@@14	;@3B29D
@@5:	push	di	;@3B2A0
	mov	es, word ptr ds:[65B6h]	;@3B2A1
	push	word ptr es:[si+7]	;@3B2A5
	mov	al, byte ptr [bp+8]	;@3B2A9
	push	ax	;@3B2AC
	mov	al, byte ptr [bp+6]	;@3B2AD
	push	ax	;@3B2B0
	push	word ptr es:[si+0Bh]	;@3B2B1
	push	word ptr es:[si+9]	;@3B2B5
	push	word ptr es:[si+7]	;@3B2B9
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3B2BD
	push	dx	;@3B2C2
	push	ax	;@3B2C3
	push	word ptr [bp+0Ch]	;@3B2C4
	push	word ptr [bp+0Ah]	;@3B2C7
	push	cs	;@3B2CA
	call	INIT_SIZED_ARRAY	;@3B2CB
	jmp	@@14	;@3B2CE
@@6:	mov	es, word ptr ds:[65B6h]	;@3B2D1
	mov	bx, word ptr es:[si]	;@3B2D5
	test	byte ptr [bx+9EAh], 40h	;@3B2D8
	jne	@@7	;@3B2DD
	jmp	@@13	;@3B2DF
@@7:	push	si	;@3B2E2
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3B2E3
	or	ax, dx	;@3B2E8
	jne	@@8	;@3B2EA
	mov	byte ptr ds:[6694h], 1	;@3B2EC
	call	END_BRACE_INIT	;@3B2F1
	jmp	@@15	;@3B2F4
@@8:	mov	es, word ptr ds:[65B6h]	;@3B2F7
	cmp	word ptr es:[si], 14h	;@3B2FB
	jne	@@11	;@3B2FF
	mov	bx, word ptr es:[si+5]	;@3B301
	mov	es, word ptr ds:[615Ah]	;@3B305
	mov	ax, word ptr es:[bx+2]	;@3B309
	mov	word ptr [bp-6], ax	;@3B30D
	mov	es, word ptr ds:[7AC0h]	;@3B310
	mov	byte ptr es:[4], 0	;@3B314
	jmp	short @@10	;@3B31A
@@9:	mov	es, word ptr ds:[7AC0h]	;@3B31C
	mov	bx, word ptr [bp-6]	;@3B320
	mov	ax, word ptr es:[bx]	;@3B323
	mov	word ptr [bp-6], ax	;@3B326
@@10:	mov	bx, word ptr [bp-6]	;@3B329
	mov	es, word ptr ds:[7AC0h]	;@3B32C
	test	byte ptr es:[bx+4], 3	;@3B330
	jne	@@9	;@3B335
	mov	si, word ptr es:[bx+8]	;@3B337
	push	di	;@3B33B
	push	si	;@3B33C
	push	word ptr [bp+0Ch]	;@3B33D
	push	word ptr [bp+0Ah]	;@3B340
	mov	al, 0	;@3B343
	push	ax	;@3B345
	push	ax	;@3B346
	push	cs	;@3B347
	call	L3B228	;@3B348
	jmp	short @@14	;@3B34B
@@11:	mov	es, word ptr ds:[65B6h]	;@3B34D
	test	byte ptr es:[si+2], 4	;@3B351
	je	@@12	;@3B356
	jmp	short @@13	;@3B358
@@12:	push	di	;@3B35A
	push	si	;@3B35B
	push	word ptr [bp+0Ch]	;@3B35C
	push	word ptr [bp+0Ah]	;@3B35F
	push	cs	;@3B362
	call	INIT_STRUCT_MEMBERS	;@3B363
	jmp	short @@14	;@3B366
@@13:	push	di	;@3B368
	push	si	;@3B369
	push	word ptr [bp+0Ch]	;@3B36A
	push	word ptr [bp+0Ah]	;@3B36D
	xor	ax, ax	;@3B370
	push	ax	;@3B372
	push	cs	;@3B373
	call	L3A77E	;@3B374
@@14:	cmp	byte ptr [bp+8], 0	;@3B377
	je	@@15	;@3B37B
	mov	al, byte ptr [bp+6]	;@3B37D
	push	ax	;@3B380
	db	9Ah, 2Ah, 0, 48h, 2	; lcall 0x248, 0x2a	;@3B381
@@15:	pop	di	;@3B386
	pop	si	;@3B387
	mov	sp, bp	;@3B388
	pop	bp	;@3B38A
	retf	0Ch	;@3B38B
	push	bp	;@3B38E
	mov	bp, sp	;@3B38F
	sub	sp, 8	;@3B391
	push	si	;@3B394
	push	di	;@3B395
	mov	di, word ptr [bp+8]	;@3B396
	mov	si, word ptr [bp+6]	;@3B399
	cmp	byte ptr ds:[64BCh], 0	;@3B39C
	je	@@17	;@3B3A1
	mov	es, word ptr ds:[65B6h]	;@3B3A3
	mov	bx, word ptr es:[si]	;@3B3A7
	test	byte ptr [bx+9EAh], 40h	;@3B3AA
	je	@@17	;@3B3AF
	cmp	word ptr ds:[60DEh], 5	;@3B3B1
	jne	@@17	;@3B3B6
	mov	bx, word ptr es:[si+5]	;@3B3B8
	mov	es, word ptr ds:[615Ah]	;@3B3BC
	test	word ptr es:[bx+18h], 40h	;@3B3C0
	je	@@17	;@3B3C6
	mov	ax, 89h	;@3B3C8
@@16:	push	ax	;@3B3CB
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@3B3CC
	mov	byte ptr ds:[6694h], 1	;@3B3D1
	jmp	short @@20	;@3B3D6
@@17:	mov	es, word ptr ds:[65B6h]	;@3B3D8
	mov	bx, word ptr es:[si]	;@3B3DC
	test	byte ptr [bx+9EAh], 40h	;@3B3DF
	jne	@@18	;@3B3E4
	cmp	word ptr es:[si], 11h	;@3B3E6
	jne	@@19	;@3B3EA
	cmp	word ptr ds:[60DEh], 34h	;@3B3EC
	je	@@19	;@3B3F1
	mov	al, byte ptr es:[si+2]	;@3B3F3
	mov	ah, 0	;@3B3F7
	test	ax, 4	;@3B3F9
	jne	@@19	;@3B3FC
@@18:	cmp	word ptr ds:[60DEh], 5	;@3B3FE
	je	@@19	;@3B403
	mov	ax, 0D8h	;@3B405
	jmp	@@16	;@3B408
@@19:	mov	byte ptr ds:[6694h], 0	;@3B40A
@@20:	mov	word ptr [bp-2], 0	;@3B40F
	mov	word ptr [bp-4], 0	;@3B414
	mov	es, word ptr ds:[65B6h]	;@3B419
	cmp	word ptr es:[si], 11h	;@3B41D
	jne	@@21	;@3B421
	test	byte ptr es:[si+2], 40h	;@3B423
	je	@@21	;@3B428
	mov	ax, 1	;@3B42A
	jmp	short @@22	;@3B42D
@@21:	xor	ax, ax	;@3B42F
@@22:	mov	byte ptr [bp-7], al	;@3B431
	cmp	byte ptr [bp-7], 0	;@3B434
	je	@@23	;@3B438
	push	si	;@3B43A
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3B43B
	or	ax, dx	;@3B440
	jne	@@23	;@3B442
	mov	ax, 1	;@3B444
	jmp	short @@24	;@3B447
@@23:	xor	ax, ax	;@3B449
@@24:	mov	byte ptr [bp-8], al	;@3B44B
	mov	es, word ptr ds:[662Ch]	;@3B44E
	mov	al, byte ptr es:[di+7]	;@3B452
	mov	ah, 0	;@3B456
	sar	ax, 1	;@3B458
	sar	ax, 1	;@3B45A
	sar	ax, 1	;@3B45C
	cmp	ax, 5	;@3B45E
	je	@@27	;@3B461
	cmp	byte ptr [bp-7], 0	;@3B463
	je	@@25	;@3B467
	push	di	;@3B469
	db	9Ah, 34h, 0, 48h, 2	; lcall 0x248, 0x34	;@3B46A
	jmp	short @@26	;@3B46F
@@25:	push	di	;@3B471
	db	9Ah, 89h, 0, 0D0h, 1	; lcall 0x1d0, 0x89	;@3B472
@@26:	mov	word ptr [bp-6], ax	;@3B477
@@27:	push	di	;@3B47A
	push	si	;@3B47B
	push	ss	;@3B47C
	lea	ax, [bp-4]	;@3B47D
	push	ax	;@3B480
	mov	al, byte ptr [bp-7]	;@3B481
	push	ax	;@3B484
	mov	al, byte ptr [bp-8]	;@3B485
	push	ax	;@3B488
	push	cs	;@3B489
	call	L3B228	;@3B48A
	mov	es, word ptr ds:[662Ch]	;@3B48D
	mov	al, byte ptr es:[di+7]	;@3B491
	mov	ah, 0	;@3B495
	sar	ax, 1	;@3B497
	sar	ax, 1	;@3B499
	sar	ax, 1	;@3B49B
	cmp	ax, 5	;@3B49D
	je	@@30	;@3B4A0
	cmp	byte ptr [bp-7], 0	;@3B4A2
	je	@@28	;@3B4A6
	push	si	;@3B4A8
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3B4A9
	sub	ax, word ptr [bp-4]	;@3B4AE
	sbb	dx, word ptr [bp-2]	;@3B4B1
	push	dx	;@3B4B4
	push	ax	;@3B4B5
	mov	al, byte ptr [bp-8]	;@3B4B6
	push	ax	;@3B4B9
	db	9Ah, 2Fh, 0, 48h, 2	; lcall 0x248, 0x2f	;@3B4BA
	jmp	short @@29	;@3B4BF
@@28:	push	si	;@3B4C1
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3B4C2
	push	dx	;@3B4C7
	push	ax	;@3B4C8
	push	ss	;@3B4C9
	lea	ax, [bp-4]	;@3B4CA
	push	ax	;@3B4CD
	call	PAD_INIT_DATA	;@3B4CE
@@29:	mov	byte ptr ds:[6694h], 0	;@3B4D1
	push	word ptr [bp-6]	;@3B4D6
	db	9Ah, 25h, 0, 0D0h, 1	; lcall 0x1d0, 0x25	;@3B4D9
@@30:	pop	di	;@3B4DE
	pop	si	;@3B4DF
	mov	sp, bp	;@3B4E0
	pop	bp	;@3B4E2
	retf	4	;@3B4E3
	push	bp	;@3B4E6
	mov	bp, sp	;@3B4E7
	sub	sp, 8	;@3B4E9
	push	si	;@3B4EC
	mov	si, word ptr [bp+8]	;@3B4ED
	mov	word ptr [bp-6], 0	;@3B4F0
	mov	word ptr [bp-8], 0	;@3B4F5
	mov	byte ptr [bp-1], 0	;@3B4FA
	cmp	word ptr ds:[60DEh], 5	;@3B4FE
	jne	@@31	;@3B503
	mov	byte ptr [bp-1], 1	;@3B505
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3B509
@@31:	mov	es, word ptr ds:[662Ch]	;@3B50E
	mov	al, byte ptr es:[si+7]	;@3B512
	mov	ah, 0	;@3B516
	sar	ax, 1	;@3B518
	sar	ax, 1	;@3B51A
	sar	ax, 1	;@3B51C
	cmp	ax, 5	;@3B51E
	je	@@32	;@3B521
	push	si	;@3B523
	db	9Ah, 89h, 0, 0D0h, 1	; lcall 0x1d0, 0x89	;@3B524
	mov	word ptr [bp-4], ax	;@3B529
@@32:	push	si	;@3B52C
	push	word ptr [bp+6]	;@3B52D
	push	ss	;@3B530
	lea	ax, [bp-8]	;@3B531
	push	ax	;@3B534
	xor	ax, ax	;@3B535
	push	ax	;@3B537
	push	cs	;@3B538
	call	L3A77E	;@3B539
	mov	es, word ptr ds:[662Ch]	;@3B53C
	mov	al, byte ptr es:[si+7]	;@3B540
	mov	ah, 0	;@3B544
	sar	ax, 1	;@3B546
	sar	ax, 1	;@3B548
	sar	ax, 1	;@3B54A
	cmp	ax, 5	;@3B54C
	je	@@33	;@3B54F
	push	word ptr [bp-4]	;@3B551
	db	9Ah, 25h, 0, 0D0h, 1	; lcall 0x1d0, 0x25	;@3B554
@@33:	cmp	byte ptr [bp-1], 0	;@3B559
	je	@@35	;@3B55D
	cmp	word ptr ds:[60DEh], 8	;@3B55F
	jne	@@34	;@3B564
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3B566
@@34:	call	END_BRACE_INIT	;@3B56B
@@35:	pop	si	;@3B56E
	mov	sp, bp	;@3B56F
	pop	bp	;@3B571
	retf	4	;@3B572
O092	ends

G3B575	segment byte public 'CODE'
	db	0FEh, 3, 0F3h, 3, 0E4h, 3, 0DEh, 3, 0C1h, 3, 0BBh, 3, 9Bh, 3, 95h	;@3B575
	db	3, 61h, 3, 5Bh, 3, 41h, 3, 3Bh, 3, 35h, 3, 29h, 3, 23h, 3, 18h
	db	3, 8, 3, 0F9h, 2, 0F0h, 2, 0DFh, 2, 0D9h, 2, 0BCh, 2, 0B6h, 2
	db	0B0h, 2, 0A0h, 2, 9Ah, 2, 0EFh, 1, 0E6h, 1, 0DAh, 1, 0D4h, 1, 0CDh
	db	1, 0C7h, 1, 0B4h, 1, 0A3h, 1, 4Fh, 1, 78h, 0, 4Ch, 0, 32h, 0, 26h
	db	0, 4Dh, 7, 10h, 7, 0Bh, 7, 0E6h, 6, 0DAh, 6, 9Ah, 6, 86h, 6, 50h
	db	6, 22h, 6, 12h, 6, 64h, 5, 55h, 5, 48h, 5, 3Ch, 5, 7, 5, 0F3h
	db	4, 0ACh, 4, 80h, 4, 78h, 4, 70h, 4, 6Ah, 4, 5Bh, 4, 55h, 4, 46h
	db	4, 40h, 4, 2Fh, 4, 29h, 4, 4, 4, 0FBh, 0Bh, 0DDh, 0Bh, 0BFh, 0Bh
	db	8Eh, 0Bh, 7Eh, 0Bh, 1Bh, 0Bh, 0, 0Bh, 0CEh, 0Ah, 86h, 0Ah, 67h
	db	0Ah, 97h, 9, 8Ch, 9, 78h, 9, 39h, 9, 0E2h, 8, 0D0h, 8, 30h, 8
	db	20h, 8, 49h, 0Fh, 37h, 0Fh, 7, 0Fh, 0ECh, 0Eh, 0BCh, 0Eh, 0A5h
	db	0Eh, 9Dh, 0Eh, 8Ch, 0Eh, 55h, 0Eh, 4Dh, 0Eh, 1Eh, 0Eh, 0AFh, 0Dh
	db	64h, 0Dh, 0C6h, 0Ch, 0A0h, 0Ch, 5Dh, 0Ch, 3Eh, 0Ch, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G3B575	ends

O093	segment para public 'CODE'
	assume	cs:O093
PARSE_INLINE_STATEMENTS:	push	bp	;@3B650
	mov	bp, sp	;@3B651
	dec	sp	;@3B653
	dec	sp	;@3B654
	push	si	;@3B655
	push	di	;@3B656
	xor	si, si	;@3B657
	les	bx, dword ptr [bp+0Ah]	;@3B659
	mov	byte ptr es:[bx], 0	;@3B65C
	jmp	short @@4	;@3B660
@@1:	push	ds	;@3B662
	mov	ax, 659Eh	;@3B663
	push	ax	;@3B666
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@3B667
	or	al, al	;@3B66C
	je	@@2	;@3B66E
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@3B670
	cmp	word ptr ds:[847Ch], 67h	;@3B675
	je	@@2	;@3B67A
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@3B67C
	cmp	word ptr ds:[847Ch], 1	;@3B681
	je	@@2	;@3B686
	mov	byte ptr ds:[6694h], 0	;@3B688
	mov	al, 1	;@3B68D
	push	ax	;@3B68F
	db	9Ah, 2Fh, 0, 0, 2	; lcall 0x200, 0x2f	;@3B690
	mov	di, ax	;@3B695
	jmp	short @@3	;@3B697
@@2:	push	ss	;@3B699
	lea	ax, [bp-1]	;@3B69A
	push	ax	;@3B69D
	push	word ptr [bp+8]	;@3B69E
	push	word ptr [bp+6]	;@3B6A1
	nop	;@3B6A4
	push	cs	;@3B6A5
	call	L3BA04	;@3B6A6
	mov	di, ax	;@3B6A9
	cmp	byte ptr [bp-1], 0	;@3B6AB
	je	@@3	;@3B6AF
	les	bx, dword ptr [bp+0Ah]	;@3B6B1
	mov	byte ptr es:[bx], 1	;@3B6B4
@@3:	push	si	;@3B6B8
	push	di	;@3B6B9
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@3B6BA
	mov	si, ax	;@3B6BF
@@4:	mov	bx, word ptr ds:[60DEh]	;@3B6C1
	shl	bx, 1	;@3B6C5
	test	word ptr [bx+7D3h], 108h	;@3B6C7
	jne	@@1	;@3B6CD
	mov	ax, si	;@3B6CF
	pop	di	;@3B6D1
	pop	si	;@3B6D2
	mov	sp, bp	;@3B6D3
	pop	bp	;@3B6D5
	retf	8	;@3B6D6
APPEND_EXPR_CHAIN:	inc	bp	;@3B6D9
	push	bp	;@3B6DA
	mov	bp, sp	;@3B6DB
	push	si	;@3B6DD
	push	di	;@3B6DE
	mov	di, word ptr [bp+6]	;@3B6DF
	mov	dx, word ptr [bp+4]	;@3B6E2
	mov	si, di	;@3B6E5
	or	di, di	;@3B6E7
	jne	@@2	;@3B6E9
	mov	ax, dx	;@3B6EB
	jmp	short @@3	;@3B6ED
@@1:	mov	es, word ptr ds:[83A2h]	;@3B6EF
	mov	si, word ptr es:[si+0Ah]	;@3B6F3
@@2:	mov	es, word ptr ds:[83A2h]	;@3B6F7
	cmp	word ptr es:[si+0Ah], 0	;@3B6FB
	jne	@@1	;@3B700
	mov	ax, dx	;@3B702
	mov	word ptr es:[si+0Ah], ax	;@3B704
	mov	ax, di	;@3B708
@@3:	pop	di	;@3B70A
	pop	si	;@3B70B
	pop	bp	;@3B70C
	dec	bp	;@3B70D
	ret	4	;@3B70E
APPEND_TAIL_TO_BRANCHES:	inc	bp	;@3B711
	push	bp	;@3B712
	mov	bp, sp	;@3B713
	dec	sp	;@3B715
	dec	sp	;@3B716
	push	si	;@3B717
	push	di	;@3B718
	mov	si, word ptr [bp+8]	;@3B719
	cmp	word ptr [bp+6], 0	;@3B71C
	jne	@@4	;@3B720
	jmp	short @@5	;@3B722
@@1:	mov	es, word ptr ds:[83A2h]	;@3B724
	cmp	word ptr es:[si+0Ch], 0	;@3B728
	je	@@3	;@3B72D
	mov	es, word ptr ds:[83A2h]	;@3B72F
	mov	bx, word ptr es:[si+0Ch]	;@3B733
	mov	ax, word ptr es:[bx+0Ch]	;@3B737
	mov	word ptr [bp-2], ax	;@3B73B
	push	word ptr [bp+6]	;@3B73E
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@3B741
	mov	di, ax	;@3B746
	mov	bx, word ptr [bp-2]	;@3B748
	mov	es, word ptr ds:[83A2h]	;@3B74B
	push	word ptr es:[bx+0Ch]	;@3B74F
	push	di	;@3B753
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@3B754
	mov	bx, word ptr [bp-2]	;@3B759
	mov	es, word ptr ds:[83A2h]	;@3B75C
	mov	word ptr es:[bx+0Ch], ax	;@3B760
	cmp	byte ptr [bp+4], 0	;@3B764
	je	@@2	;@3B768
	mov	word ptr es:[si+0Ch], 0	;@3B76A
	jmp	short @@3	;@3B770
@@2:	mov	es, word ptr ds:[83A2h]	;@3B772
	cmp	word ptr es:[di], 45h	;@3B776
	jne	@@3	;@3B77A
	mov	word ptr es:[si+0Ch], di	;@3B77C
@@3:	mov	es, word ptr ds:[83A2h]	;@3B780
	mov	si, word ptr es:[si+0Ah]	;@3B784
@@4:	or	si, si	;@3B788
	jne	@@1	;@3B78A
@@5:	pop	di	;@3B78C
	pop	si	;@3B78D
	mov	sp, bp	;@3B78E
	pop	bp	;@3B790
	dec	bp	;@3B791
	ret	6	;@3B792
PARSE_INLINE_IF:	push	bp	;@3B795
	mov	bp, sp	;@3B796
	sub	sp, 0Eh	;@3B798
	push	si	;@3B79B
	push	di	;@3B79C
	mov	byte ptr [bp-0Ah], 0	;@3B79D
	les	bx, dword ptr [bp+6]	;@3B7A1
	mov	al, byte ptr es:[bx]	;@3B7A4
	mov	byte ptr [bp-7], al	;@3B7A7
	mov	byte ptr [bp-8], 0	;@3B7AA
	mov	byte ptr [bp-9], 0	;@3B7AE
	les	bx, dword ptr [bp+0Ah]	;@3B7B2
	mov	byte ptr es:[bx], 0	;@3B7B5
	les	bx, dword ptr [bp+6]	;@3B7B9
	mov	di, word ptr es:[bx+4]	;@3B7BC
	mov	word ptr es:[bx+4], 0	;@3B7C0
	mov	byte ptr ds:[6694h], 0	;@3B7C6
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3B7CB
	mov	ax, 1	;@3B7D0
	push	ax	;@3B7D3
	mov	ax, 3Eh	;@3B7D4
	push	ax	;@3B7D7
	push	ds	;@3B7D8
	mov	ax, 1460h	;@3B7D9
	push	ax	;@3B7DC
	db	9Ah, 34h, 0, 0B0h, 3	; lcall 0x3b0, 0x34	;@3B7DD
	mov	ax, 2	;@3B7E2
	push	ax	;@3B7E5
	db	9Ah, 20h, 0, 0D0h, 2	; lcall 0x2d0, 0x20	;@3B7E6
	mov	word ptr [bp-2], ax	;@3B7EB
	mov	ax, 2	;@3B7EE
	push	ax	;@3B7F1
	mov	ax, 3Fh	;@3B7F2
	push	ax	;@3B7F5
	push	ds	;@3B7F6
	mov	ax, 1460h	;@3B7F7
	push	ax	;@3B7FA
	db	9Ah, 34h, 0, 0B0h, 3	; lcall 0x3b0, 0x34	;@3B7FB
	push	ss	;@3B800
	lea	ax, [bp-8]	;@3B801
	push	ax	;@3B804
	push	word ptr [bp+8]	;@3B805
	push	word ptr [bp+6]	;@3B808
	nop	;@3B80B
	push	cs	;@3B80C
	call	L3BA04	;@3B80D
	mov	word ptr [bp-4], ax	;@3B810
	les	bx, dword ptr [bp+6]	;@3B813
	mov	al, byte ptr [bp-7]	;@3B816
	mov	byte ptr es:[bx], al	;@3B819
	cmp	byte ptr [bp-8], 0	;@3B81C
	je	@@1	;@3B820
	cmp	word ptr es:[bx+4], 0	;@3B822
	je	@@1	;@3B827
	mov	ax, 1	;@3B829
	jmp	short @@2	;@3B82C
@@1:	xor	ax, ax	;@3B82E
@@2:	mov	byte ptr [bp-0Ah], al	;@3B830
	les	bx, dword ptr [bp+6]	;@3B833
	push	word ptr es:[bx+4]	;@3B836
	push	di	;@3B83A
	call	APPEND_EXPR_CHAIN	;@3B83B
	mov	di, ax	;@3B83E
	les	bx, dword ptr [bp+6]	;@3B840
	mov	word ptr es:[bx+4], 0	;@3B843
	xor	si, si	;@3B849
	cmp	word ptr ds:[60DEh], 5Ah	;@3B84B
	jne	@@8	;@3B850
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3B852
	mov	byte ptr ds:[6694h], 0	;@3B857
	cmp	word ptr ds:[60DEh], 59h	;@3B85C
	jne	@@3	;@3B861
	mov	al, 0	;@3B863
	push	ax	;@3B865
	push	ss	;@3B866
	lea	ax, [bp-9]	;@3B867
	push	ax	;@3B86A
	push	word ptr [bp+8]	;@3B86B
	push	word ptr [bp+6]	;@3B86E
	push	cs	;@3B871
	call	PARSE_INLINE_IF	;@3B872
	jmp	short @@4	;@3B875
@@3:	push	ss	;@3B877
	lea	ax, [bp-9]	;@3B878
	push	ax	;@3B87B
	push	word ptr [bp+8]	;@3B87C
	push	word ptr [bp+6]	;@3B87F
	nop	;@3B882
	push	cs	;@3B883
	call	L3BA04	;@3B884
@@4:	mov	si, ax	;@3B887
	les	bx, dword ptr [bp+6]	;@3B889
	mov	al, byte ptr [bp-7]	;@3B88C
	mov	byte ptr es:[bx], al	;@3B88F
	cmp	byte ptr [bp-0Ah], 0	;@3B892
	jne	@@5	;@3B896
	cmp	byte ptr [bp-9], 0	;@3B898
	je	@@6	;@3B89C
	cmp	word ptr es:[bx+4], 0	;@3B89E
	je	@@6	;@3B8A3
@@5:	mov	ax, 1	;@3B8A5
	jmp	short @@7	;@3B8A8
@@6:	xor	ax, ax	;@3B8AA
@@7:	mov	byte ptr [bp-0Ah], al	;@3B8AC
	les	bx, dword ptr [bp+6]	;@3B8AF
	push	word ptr es:[bx+4]	;@3B8B2
	push	di	;@3B8B6
	call	APPEND_EXPR_CHAIN	;@3B8B7
	mov	di, ax	;@3B8BA
	les	bx, dword ptr [bp+6]	;@3B8BC
	mov	word ptr es:[bx+4], 0	;@3B8BF
@@8:	cmp	byte ptr [bp-9], 0	;@3B8C5
	je	@@9	;@3B8C9
	mov	al, byte ptr [bp-8]	;@3B8CB
	mov	ah, 0	;@3B8CE
	or	ax, ax	;@3B8D0
	jne	@@9	;@3B8D2
	mov	ax, word ptr [bp-4]	;@3B8D4
	mov	word ptr [bp-0Ch], ax	;@3B8D7
	mov	word ptr [bp-4], si	;@3B8DA
	mov	si, word ptr [bp-0Ch]	;@3B8DD
	mov	ax, 2Ah	;@3B8E0
	push	ax	;@3B8E3
	push	word ptr [bp-2]	;@3B8E4
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@3B8E7
	mov	word ptr [bp-2], ax	;@3B8EC
	mov	byte ptr [bp-8], 1	;@3B8EF
	mov	byte ptr [bp-9], 0	;@3B8F3
@@9:	cmp	byte ptr [bp+0Eh], 0	;@3B8F7
	je	@@15	;@3B8FB
	cmp	byte ptr [bp-0Ah], 0	;@3B8FD
	jne	@@10	;@3B901
	mov	al, byte ptr [bp-8]	;@3B903
	mov	ah, 0	;@3B906
	mov	dl, byte ptr [bp-9]	;@3B908
	mov	dh, 0	;@3B90B
	neg	dx	;@3B90D
	sbb	dx, dx	;@3B90F
	inc	dx	;@3B911
	test	ax, dx	;@3B912
	je	@@15	;@3B914
@@10:	mov	byte ptr [bp-0Bh], 0	;@3B916
	push	ss	;@3B91A
	lea	ax, [bp-0Bh]	;@3B91B
	push	ax	;@3B91E
	push	word ptr [bp+8]	;@3B91F
	push	word ptr [bp+6]	;@3B922
	push	cs	;@3B925
	call	PARSE_INLINE_STATEMENTS	;@3B926
	mov	word ptr [bp-0Eh], ax	;@3B929
	push	di	;@3B92C
	push	word ptr [bp-0Eh]	;@3B92D
	mov	al, byte ptr [bp-0Bh]	;@3B930
	push	ax	;@3B933
	call	APPEND_TAIL_TO_BRANCHES	;@3B934
	les	bx, dword ptr [bp+6]	;@3B937
	push	word ptr es:[bx+4]	;@3B93A
	push	di	;@3B93E
	call	APPEND_EXPR_CHAIN	;@3B93F
	mov	di, ax	;@3B942
	mov	al, byte ptr [bp-9]	;@3B944
	mov	ah, 0	;@3B947
	or	ax, ax	;@3B949
	jne	@@11	;@3B94B
	push	si	;@3B94D
	push	word ptr [bp-0Eh]	;@3B94E
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@3B951
	mov	si, ax	;@3B956
@@11:	cmp	byte ptr [bp-9], 0	;@3B958
	jne	@@12	;@3B95C
	cmp	byte ptr [bp-0Bh], 0	;@3B95E
	je	@@13	;@3B962
@@12:	mov	ax, 1	;@3B964
	jmp	short @@14	;@3B967
@@13:	xor	ax, ax	;@3B969
@@14:	mov	byte ptr [bp-9], al	;@3B96B
@@15:	les	bx, dword ptr [bp+6]	;@3B96E
	mov	word ptr es:[bx+4], di	;@3B971
	cmp	byte ptr [bp-7], 0	;@3B975
	je	@@16	;@3B979
	push	word ptr [bp-2]	;@3B97B
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@3B97E
	xor	ax, ax	;@3B983
	jmp	short @@22	;@3B985
@@16:	cmp	word ptr [bp-4], 0	;@3B987
	jne	@@17	;@3B98B
	push	word ptr ds:[60E4h]	;@3B98D
	xor	ax, ax	;@3B991
	xor	dx, dx	;@3B993
	push	ax	;@3B995
	push	dx	;@3B996
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3B997
	mov	word ptr [bp-4], ax	;@3B99C
@@17:	or	si, si	;@3B99F
	jne	@@18	;@3B9A1
	push	word ptr ds:[60E4h]	;@3B9A3
	xor	ax, ax	;@3B9A7
	xor	dx, dx	;@3B9A9
	push	ax	;@3B9AB
	push	dx	;@3B9AC
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3B9AD
	mov	si, ax	;@3B9B2
@@18:	mov	ax, 6Bh	;@3B9B4
	push	ax	;@3B9B7
	push	word ptr [bp-2]	;@3B9B8
	push	word ptr [bp-4]	;@3B9BB
	push	si	;@3B9BE
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@3B9BF
	mov	word ptr [bp-6], ax	;@3B9C4
	cmp	byte ptr [bp-9], 0	;@3B9C7
	je	@@19	;@3B9CB
	les	bx, dword ptr [bp+6]	;@3B9CD
	mov	byte ptr es:[bx], 1	;@3B9D0
	jmp	short @@20	;@3B9D4
@@19:	cmp	byte ptr [bp-8], 0	;@3B9D6
	je	@@21	;@3B9DA
	push	word ptr [bp-6]	;@3B9DC
	les	bx, dword ptr [bp+6]	;@3B9DF
	push	word ptr es:[bx+4]	;@3B9E2
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@3B9E6
	les	bx, dword ptr [bp+6]	;@3B9EB
	mov	word ptr es:[bx+4], ax	;@3B9EE
@@20:	les	bx, dword ptr [bp+0Ah]	;@3B9F2
	mov	byte ptr es:[bx], 1	;@3B9F5
@@21:	mov	ax, word ptr [bp-6]	;@3B9F9
@@22:	pop	di	;@3B9FC
	pop	si	;@3B9FD
	mov	sp, bp	;@3B9FE
	pop	bp	;@3BA00
	retf	0Ah	;@3BA01
L3BA04:	push	bp	;@3BA04
	mov	bp, sp	;@3BA05
	sub	sp, 4	;@3BA07
	push	si	;@3BA0A
	les	bx, dword ptr [bp+6]	;@3BA0B
	mov	al, byte ptr es:[bx]	;@3BA0E
	mov	byte ptr [bp-1], al	;@3BA11
	jmp	short @@3	;@3BA14
@@1:	cmp	word ptr ds:[60DEh], 21h	;@3BA16
	je	@@2	;@3BA1B
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3BA1D
@@2:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3BA22
@@3:	cmp	word ptr ds:[60DEh], 31h	;@3BA27
	jne	@@4	;@3BA2C
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@3BA2E
	cmp	word ptr ds:[847Ch], 21h	;@3BA33
	je	@@1	;@3BA38
@@4:	cmp	word ptr ds:[60DEh], 21h	;@3BA3A
	je	@@1	;@3BA3F
	les	bx, dword ptr [bp+0Ah]	;@3BA41
	mov	byte ptr es:[bx], 0	;@3BA44
	mov	ax, word ptr ds:[60DEh]	;@3BA48
	mov	word ptr [bp-4], ax	;@3BA4B
	mov	cx, 1Ah	;@3BA4E
	mov	bx, 52Dh	;@3BA51
@@5:	mov	ax, word ptr cs:[bx]	;@3BA54
	cmp	ax, word ptr [bp-4]	;@3BA57
	je	@@6	;@3BA5A
	inc	bx	;@3BA5C
	inc	bx	;@3BA5D
	loop	@@5	;@3BA5E
	jmp	@@7	;@3BA60
@@6:	jmp	word ptr cs:[bx+34h]	;@3BA63
	db	9Ah, 25h, 0, 30h, 3, 0FFh, 36h, 0E4h, 60h, 33h, 0C0h, 33h, 0D2h	;@3BA67
	db	50h, 52h, 9Ah, 0C5h, 0, 0D8h, 2, 8Bh, 0F0h, 0E9h, 0E4h, 0, 0FFh
	db	76h, 0Ch, 0FFh, 76h, 0Ah, 0FFh, 76h, 8, 0FFh, 76h, 6, 90h, 0Eh
	db	0E8h, 54h, 1, 0EBh, 0E8h, 0B0h, 1, 50h, 0FFh, 76h, 0Ch, 0FFh, 76h
	db	0Ah, 0FFh, 76h, 8, 0FFh, 76h, 6, 0Eh, 0E8h, 0EFh, 0FCh, 0EBh, 0D3h
	db	9Ah, 25h, 0, 30h, 3, 0E9h, 0B4h, 0, 9Ah, 20h, 0, 30h, 3, 8Bh, 1Eh
	db	7Ch, 84h, 0D1h, 0E3h, 0A1h, 16h, 66h, 85h, 87h, 0D3h, 7, 74h, 12h
	db	9Ah, 25h, 0, 30h, 3, 0B8h, 7, 0, 50h, 9Ah, 20h, 0, 0D0h, 2, 8Bh
	db	0F0h, 0EBh, 16h, 0FFh, 36h, 0E4h, 60h, 33h, 0C0h, 33h, 0D2h, 50h
	db	52h, 9Ah, 0C5h, 0, 0D8h, 2, 8Bh, 0F0h, 9Ah, 25h, 0, 30h, 3, 0B8h
	db	7, 0, 50h, 0B8h, 0EAh, 0, 50h, 9Ah, 3Eh, 0, 0B0h, 3, 0C4h, 5Eh
	db	6, 26h, 8Ah, 7, 0B4h, 0, 0Bh, 0C0h, 'u_&', 80h, 7Fh, 3, 0, 74h
	db	0Ch, 0B8h, 1Dh, 0, 50h, 56h, 9Ah, 2Fh, 0, 0D8h, 2, 0EBh, 0Dh, 0C4h
	db	5Eh, 6, 26h, 0FFh, 77h, 1, 56h, 9Ah, 84h, 0, 0D8h, 2, 8Bh, 0F0h
	db	0C4h, 5Eh, 0Ah, 26h, 0C6h, 7, 1, 0C4h, 5Eh, 6, 26h, 0C6h, 7, 1
	db	0EBh, 2Dh, 0FFh, 36h, 0BAh, 64h, 0B8h, 7, 0, 50h, 9Ah, 20h, 0
	db	0D0h, 2, 50h, 9Ah, 84h, 0, 0D8h, 2, 8Bh, 0F0h, 0B8h, 7, 0, 50h
	db	0B8h, 0EAh, 0, 50h, 9Ah, 3Eh, 0, 0B0h, 3, 0EBh, 9
@@7:	mov	ax, 7	;@3BB5B
	push	ax	;@3BB5E
	db	9Ah, 20h, 0, 88h, 2	; lcall 0x288, 0x20	;@3BB5F
	cmp	byte ptr [bp-1], 0	;@3BB64
	je	@@8	;@3BB68
	push	si	;@3BB6A
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@3BB6B
	xor	ax, ax	;@3BB70
	jmp	short @@9	;@3BB72
@@8:	mov	ax, si	;@3BB74
@@9:	pop	si	;@3BB76
	mov	sp, bp	;@3BB77
	pop	bp	;@3BB79
	retf	8	;@3BB7A
	db	1, 0, 5, 0, 7, 0, 16h, 0, 17h, 0, 18h, 0, 1Bh, 0, 21h, 0, 2Ah	;@3BB7D
	db	0, 2Bh, 0, 2Ch, 0, 2Dh, 0, 2Eh, 0, 31h, 0, 32h, 0, 33h, 0, 34h
	db	0, 59h, 0, 5Ah, 0, 5Fh, 0, 65h, 0, 67h, 0, 69h, 0, 6Ch, 0, 6Dh
	db	0, 72h, 0, 0E7h, 4, 30h, 4, 17h, 4, 0E7h, 4, 0E7h, 4, 0E7h, 4
	db	0E7h, 4, 0E7h, 4, 0E7h, 4, 0E7h, 4, 0E7h, 4, 0E7h, 4, 0E7h, 4
	db	0E7h, 4, 0E7h, 4, 0E7h, 4, 0E7h, 4, 43h, 4, 58h, 4, 60h, 4, 0E7h
	db	4, 0E7h, 4, 0E7h, 4, 0E7h, 4, 0E7h, 4, 0E7h, 4
	push	bp	;@3BBE5
	mov	bp, sp	;@3BBE6
	dec	sp	;@3BBE8
	dec	sp	;@3BBE9
	cmp	word ptr ds:[60DEh], 5	;@3BBEA
	jne	@@10	;@3BBEF
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3BBF1
@@10:	inc	word ptr ds:[6126h]	;@3BBF6
	push	word ptr [bp+0Ch]	;@3BBFA
	push	word ptr [bp+0Ah]	;@3BBFD
	push	word ptr [bp+8]	;@3BC00
	push	word ptr [bp+6]	;@3BC03
	push	cs	;@3BC06
	call	PARSE_INLINE_STATEMENTS	;@3BC07
	mov	word ptr [bp-2], ax	;@3BC0A
	mov	bx, word ptr ds:[65B4h]	;@3BC0D
	mov	es, word ptr ds:[7A46h]	;@3BC11
	mov	ax, word ptr es:[bx+2]	;@3BC15
	cmp	ax, word ptr ds:[6126h]	;@3BC19
	jne	@@11	;@3BC1D
	mov	al, 1	;@3BC1F
	push	ax	;@3BC21
	db	9Ah, 75h, 0, 28h, 3	; lcall 0x328, 0x75	;@3BC22
@@11:	cmp	word ptr ds:[60DEh], 6	;@3BC27
	jne	@@12	;@3BC2C
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3BC2E
@@12:	dec	word ptr ds:[6126h]	;@3BC33
	mov	ax, word ptr [bp-2]	;@3BC37
	mov	sp, bp	;@3BC3A
	pop	bp	;@3BC3C
	retf	8	;@3BC3D
EXPR_REGISTER_NEED:	push	bp	;@3BC40
	mov	bp, sp	;@3BC41
	push	si	;@3BC43
	xor	si, si	;@3BC44
	jmp	short @@2	;@3BC46
@@1:	inc	si	;@3BC48
@@2:	les	bx, dword ptr [bp+6]	;@3BC49
	cmp	word ptr es:[bx+99h], si	;@3BC4C
	jle	@@3	;@3BC51
	mov	ax, si	;@3BC53
	mov	dx, 9	;@3BC55
	imul	dx	;@3BC58
	add	bx, ax	;@3BC5A
	mov	ax, word ptr es:[bx]	;@3BC5C
	cmp	ax, word ptr [bp+0Ah]	;@3BC5F
	jne	@@1	;@3BC62
@@3:	les	bx, dword ptr [bp+6]	;@3BC64
	cmp	word ptr es:[bx+99h], si	;@3BC67
	jne	@@4	;@3BC6C
	mov	si, 0FFFFh	;@3BC6E
@@4:	mov	ax, si	;@3BC71
	pop	si	;@3BC73
	pop	bp	;@3BC74
	retf	6	;@3BC75
L3BC78:	push	bp	;@3BC78
	mov	bp, sp	;@3BC79
	sub	sp, 8	;@3BC7B
	push	si	;@3BC7E
	push	di	;@3BC7F
	mov	si, word ptr [bp+0Ch]	;@3BC80
	mov	es, word ptr ds:[83A2h]	;@3BC83
	cmp	word ptr es:[si], 3Bh	;@3BC87
	jne	@@2	;@3BC8B
	push	word ptr es:[si+0Ah]	;@3BC8D
	push	word ptr [bp+0Ah]	;@3BC91
	push	word ptr [bp+8]	;@3BC94
	mov	al, byte ptr [bp+6]	;@3BC97
	push	ax	;@3BC9A
	push	cs	;@3BC9B
	call	L3BC78	;@3BC9C
@@1:	mov	es, word ptr ds:[83A2h]	;@3BC9F
	mov	word ptr es:[si+0Ah], ax	;@3BCA3
	jmp	@@13	;@3BCA7
@@2:	mov	es, word ptr ds:[83A2h]	;@3BCAA
	cmp	word ptr es:[si], 1	;@3BCAE
	je	@@3	;@3BCB2
	jmp	@@12	;@3BCB4
@@3:	push	word ptr es:[si+0Ah]	;@3BCB7
	push	word ptr [bp+0Ah]	;@3BCBB
	push	word ptr [bp+8]	;@3BCBE
	push	cs	;@3BCC1
	call	EXPR_REGISTER_NEED	;@3BCC2
	mov	di, ax	;@3BCC5
	cmp	di, -1	;@3BCC7
	jne	@@4	;@3BCCA
	jmp	@@13	;@3BCCC
@@4:	mov	dx, 9	;@3BCCF
	imul	dx	;@3BCD2
	mov	dx, word ptr [bp+0Ah]	;@3BCD4
	mov	bx, word ptr [bp+8]	;@3BCD7
	add	bx, ax	;@3BCDA
	mov	word ptr [bp-6], dx	;@3BCDC
	mov	word ptr [bp-8], bx	;@3BCDF
	mov	es, word ptr [bp-6]	;@3BCE2
	cmp	byte ptr es:[bx+8], 0	;@3BCE5
	jne	@@5	;@3BCEA
	push	word ptr es:[bx+4]	;@3BCEC
	db	9Ah, 0A7h, 0, 0D8h, 2	; lcall 0x2d8, 0xa7	;@3BCF0
	or	al, al	;@3BCF5
	je	@@9	;@3BCF7
@@5:	mov	es, word ptr ds:[83A2h]	;@3BCF9
	test	byte ptr es:[si+6], 1	;@3BCFD
	je	@@6	;@3BD02
	or	di, di	;@3BD04
	jne	@@6	;@3BD06
	cmp	word ptr ds:[6654h], 0	;@3BD08
	jne	@@9	;@3BD0D
@@6:	les	bx, dword ptr [bp-8]	;@3BD0F
	cmp	word ptr es:[bx+6], 0	;@3BD12
	je	@@7	;@3BD17
	mov	ax, word ptr es:[bx+6]	;@3BD19
	jmp	@@1	;@3BD1D
@@7:	push	si	;@3BD1F
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3BD20
	les	bx, dword ptr [bp-8]	;@3BD25
	push	word ptr es:[bx+4]	;@3BD28
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@3BD2C
	mov	si, ax	;@3BD31
	les	bx, dword ptr [bp-8]	;@3BD33
	cmp	byte ptr es:[bx+8], 0	;@3BD36
	jne	@@8	;@3BD3B
	jmp	@@13	;@3BD3D
@@8:	mov	ax, word ptr es:[bx+2]	;@3BD40
	mov	es, word ptr ds:[83A2h]	;@3BD44
	mov	word ptr es:[si+8], ax	;@3BD48
	jmp	@@13	;@3BD4C
@@9:	les	bx, dword ptr [bp-8]	;@3BD4F
	cmp	word ptr es:[bx+6], 0	;@3BD52
	jne	@@10	;@3BD57
	mov	ax, word ptr es:[bx+2]	;@3BD59
	mov	word ptr [bp-4], ax	;@3BD5D
	push	word ptr [bp-4]	;@3BD60
	db	9Ah, 0C0h, 0, 0D8h, 2	; lcall 0x2d8, 0xc0	;@3BD63
	les	bx, dword ptr [bp-8]	;@3BD68
	mov	word ptr es:[bx+6], ax	;@3BD6B
	mov	ax, 5	;@3BD6F
	push	ax	;@3BD72
	push	word ptr es:[bx+6]	;@3BD73
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@3BD77
	push	ax	;@3BD7C
	les	bx, dword ptr [bp-8]	;@3BD7D
	push	word ptr es:[bx+4]	;@3BD80
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@3BD84
	push	ax	;@3BD89
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@3BD8A
	mov	word ptr [bp-2], ax	;@3BD8F
	les	bx, dword ptr [bp+8]	;@3BD92
	push	word ptr es:[bx+9Bh]	;@3BD95
	push	word ptr [bp-2]	;@3BD9A
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@3BD9D
	les	bx, dword ptr [bp+8]	;@3BDA2
	mov	word ptr es:[bx+9Bh], ax	;@3BDA5
@@10:	or	di, di	;@3BDAA
	jne	@@11	;@3BDAC
	cmp	word ptr ds:[6654h], 0	;@3BDAE
	je	@@11	;@3BDB3
	les	bx, dword ptr [bp-8]	;@3BDB5
	mov	ax, word ptr es:[bx+6]	;@3BDB8
	les	bx, dword ptr [bp+8]	;@3BDBC
	mov	word ptr es:[bx+9Dh], ax	;@3BDBF
	mov	al, byte ptr [bp+6]	;@3BDC4
	mov	byte ptr ds:[6130h], al	;@3BDC7
@@11:	les	bx, dword ptr [bp-8]	;@3BDCA
	mov	ax, word ptr es:[bx+6]	;@3BDCD
	mov	es, word ptr ds:[83A2h]	;@3BDD1
	mov	word ptr es:[si+0Ah], ax	;@3BDD5
	jmp	short @@13	;@3BDD9
@@12:	push	si	;@3BDDB
	push	word ptr [bp+0Ah]	;@3BDDC
	push	word ptr [bp+8]	;@3BDDF
	nop	;@3BDE2
	push	cs	;@3BDE3
	call	L3BEEE	;@3BDE4
	mov	si, ax	;@3BDE7
@@13:	mov	ax, si	;@3BDE9
	pop	di	;@3BDEB
	pop	si	;@3BDEC
	mov	sp, bp	;@3BDED
	pop	bp	;@3BDEF
	retf	8	;@3BDF0
SUBSTITUTE_PARAMETER:	push	bp	;@3BDF3
	mov	bp, sp	;@3BDF4
	sub	sp, 6	;@3BDF6
	push	si	;@3BDF9
	push	di	;@3BDFA
	mov	si, word ptr [bp+0Ah]	;@3BDFB
	mov	es, word ptr ds:[83A2h]	;@3BDFE
	push	word ptr es:[si+0Ah]	;@3BE02
	push	word ptr [bp+8]	;@3BE06
	push	word ptr [bp+6]	;@3BE09
	push	cs	;@3BE0C
	call	EXPR_REGISTER_NEED	;@3BE0D
	mov	di, ax	;@3BE10
	cmp	di, -1	;@3BE12
	jne	@@1	;@3BE15
	jmp	@@7	;@3BE17
@@1:	mov	es, word ptr ds:[83A2h]	;@3BE1A
	mov	bx, word ptr es:[si+0Ah]	;@3BE1E
	mov	es, word ptr ds:[662Ch]	;@3BE22
	or	byte ptr es:[bx+6], 4	;@3BE26
	mov	es, word ptr ds:[83A2h]	;@3BE2B
	test	byte ptr es:[si+6], 1	;@3BE2F
	je	@@3	;@3BE34
	or	di, di	;@3BE36
	jne	@@3	;@3BE38
	cmp	word ptr ds:[6654h], 0	;@3BE3A
	je	@@3	;@3BE3F
	mov	bx, word ptr es:[si+8]	;@3BE41
	mov	es, word ptr ds:[65B6h]	;@3BE45
	mov	bx, word ptr es:[bx]	;@3BE49
	test	byte ptr [bx+9EAh], 14h	;@3BE4C
	je	@@2	;@3BE51
	mov	es, word ptr ds:[83A2h]	;@3BE53
	mov	bx, word ptr es:[si+8]	;@3BE57
	mov	es, word ptr ds:[65B6h]	;@3BE5B
	test	byte ptr es:[bx+2], 20h	;@3BE5F
	jne	@@3	;@3BE64
@@2:	mov	ax, 1	;@3BE66
	jmp	short @@4	;@3BE69
@@3:	xor	ax, ax	;@3BE6B
@@4:	mov	byte ptr [bp-1], al	;@3BE6D
	mov	ax, di	;@3BE70
	mov	dx, 9	;@3BE72
	imul	dx	;@3BE75
	mov	dx, word ptr [bp+8]	;@3BE77
	mov	bx, word ptr [bp+6]	;@3BE7A
	add	bx, ax	;@3BE7D
	mov	word ptr [bp-4], dx	;@3BE7F
	mov	word ptr [bp-6], bx	;@3BE82
	mov	es, word ptr [bp-4]	;@3BE85
	cmp	word ptr es:[bx+6], 0	;@3BE88
	je	@@5	;@3BE8D
	mov	ax, word ptr es:[bx+6]	;@3BE8F
	mov	es, word ptr ds:[83A2h]	;@3BE93
	mov	word ptr es:[si+0Ah], ax	;@3BE97
	jmp	short @@7	;@3BE9B
@@5:	push	si	;@3BE9D
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@3BE9E
	les	bx, dword ptr [bp-6]	;@3BEA3
	push	word ptr es:[bx+4]	;@3BEA6
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@3BEAA
	mov	si, ax	;@3BEAF
	les	bx, dword ptr [bp-6]	;@3BEB1
	cmp	byte ptr es:[bx+8], 0	;@3BEB4
	je	@@6	;@3BEB9
	mov	al, byte ptr [bp-1]	;@3BEBB
	mov	ah, 0	;@3BEBE
	or	ax, ax	;@3BEC0
	jne	@@6	;@3BEC2
	mov	ax, word ptr es:[bx+2]	;@3BEC4
	mov	es, word ptr ds:[83A2h]	;@3BEC8
	mov	word ptr es:[si+8], ax	;@3BECC
@@6:	cmp	byte ptr [bp-1], 0	;@3BED0
	je	@@7	;@3BED4
	push	si	;@3BED6
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@3BED7
	push	ax	;@3BEDC
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@3BEDD
	mov	si, ax	;@3BEE2
@@7:	mov	ax, si	;@3BEE4
	pop	di	;@3BEE6
	pop	si	;@3BEE7
	mov	sp, bp	;@3BEE8
	pop	bp	;@3BEEA
	retf	6	;@3BEEB
L3BEEE:	push	bp	;@3BEEE
	mov	bp, sp	;@3BEEF
	push	si	;@3BEF1
	mov	si, word ptr [bp+0Ah]	;@3BEF2
	cmp	sp, 912Ch	;@3BEF5
	jae	@@1	;@3BEF9
	mov	ax, 6	;@3BEFB
	push	ax	;@3BEFE
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@3BEFF
	pop	cx	;@3BF04
@@1:	or	si, si	;@3BF05
	je	@@2	;@3BF07
	mov	es, word ptr ds:[83A2h]	;@3BF09
	cmp	word ptr es:[si], 0	;@3BF0D
	jne	@@3	;@3BF11
@@2:	jmp	@@11	;@3BF13
@@3:	mov	es, word ptr ds:[83A2h]	;@3BF16
	cmp	word ptr es:[si], 1	;@3BF1A
	jne	@@4	;@3BF1E
	push	si	;@3BF20
	push	word ptr [bp+8]	;@3BF21
	push	word ptr [bp+6]	;@3BF24
	push	cs	;@3BF27
	call	SUBSTITUTE_PARAMETER	;@3BF28
	jmp	@@12	;@3BF2B
@@4:	mov	es, word ptr ds:[83A2h]	;@3BF2E
	mov	bx, word ptr es:[si]	;@3BF32
	test	byte ptr [bx+788h], 4	;@3BF35
	je	@@5	;@3BF3A
	jmp	@@11	;@3BF3C
@@5:	mov	es, word ptr ds:[83A2h]	;@3BF3F
	cmp	word ptr es:[si], 3Fh	;@3BF43
	je	@@6	;@3BF47
	cmp	word ptr es:[si], 40h	;@3BF49
	je	@@6	;@3BF4D
	cmp	word ptr es:[si], 12h	;@3BF4F
	jl	@@8	;@3BF53
	cmp	word ptr es:[si], 1Ch	;@3BF55
	jg	@@8	;@3BF59
@@6:	mov	es, word ptr ds:[83A2h]	;@3BF5B
	push	word ptr es:[si+0Ah]	;@3BF5F
	push	word ptr [bp+8]	;@3BF63
	push	word ptr [bp+6]	;@3BF66
	mov	al, 1	;@3BF69
@@7:	push	ax	;@3BF6B
	push	cs	;@3BF6C
	call	L3BC78	;@3BF6D
	jmp	short @@10	;@3BF70
@@8:	mov	es, word ptr ds:[83A2h]	;@3BF72
	cmp	word ptr es:[si], 32h	;@3BF76
	jne	@@9	;@3BF7A
	mov	bx, word ptr es:[si+0Ah]	;@3BF7C
	cmp	word ptr es:[bx], 1	;@3BF80
	jne	@@9	;@3BF84
	push	word ptr es:[si+0Ah]	;@3BF86
	push	word ptr [bp+8]	;@3BF8A
	push	word ptr [bp+6]	;@3BF8D
	mov	al, 0	;@3BF90
	jmp	@@7	;@3BF92
@@9:	mov	es, word ptr ds:[83A2h]	;@3BF94
	push	word ptr es:[si+0Ah]	;@3BF98
	push	word ptr [bp+8]	;@3BF9C
	push	word ptr [bp+6]	;@3BF9F
	push	cs	;@3BFA2
	call	L3BEEE	;@3BFA3
@@10:	mov	es, word ptr ds:[83A2h]	;@3BFA6
	mov	word ptr es:[si+0Ah], ax	;@3BFAA
	mov	es, word ptr ds:[83A2h]	;@3BFAE
	push	word ptr es:[si+0Ch]	;@3BFB2
	push	word ptr [bp+8]	;@3BFB6
	push	word ptr [bp+6]	;@3BFB9
	push	cs	;@3BFBC
	call	L3BEEE	;@3BFBD
	mov	es, word ptr ds:[83A2h]	;@3BFC0
	mov	word ptr es:[si+0Ch], ax	;@3BFC4
@@11:	mov	ax, si	;@3BFC8
@@12:	pop	si	;@3BFCA
	pop	bp	;@3BFCB
	retf	6	;@3BFCC
FIND_LVALUE_SYMBOL:	push	bp	;@3BFCF
	mov	bp, sp	;@3BFD0
	push	si	;@3BFD2
	mov	si, word ptr [bp+6]	;@3BFD3
	jmp	short @@3	;@3BFD6
@@1:	mov	es, word ptr ds:[83A2h]	;@3BFD8
	cmp	word ptr es:[si], 2Ah	;@3BFDC
	jne	@@2	;@3BFE0
	mov	si, word ptr es:[si+0Ch]	;@3BFE2
	jmp	short @@3	;@3BFE6
@@2:	mov	es, word ptr ds:[83A2h]	;@3BFE8
	mov	si, word ptr es:[si+0Ah]	;@3BFEC
@@3:	mov	es, word ptr ds:[83A2h]	;@3BFF0
	cmp	word ptr es:[si], 1	;@3BFF4
	jne	@@1	;@3BFF8
	mov	ax, word ptr es:[si+0Ah]	;@3BFFA
	pop	si	;@3BFFE
	pop	bp	;@3BFFF
	retf	2	;@3C000
IS_TRIVIAL_ARGUMENT:	push	bp	;@3C003
	mov	bp, sp	;@3C004
	dec	sp	;@3C006
	dec	sp	;@3C007
	push	si	;@3C008
	mov	si, word ptr [bp+6]	;@3C009
	mov	es, word ptr ds:[83A2h]	;@3C00C
	mov	ax, word ptr es:[si]	;@3C010
	mov	word ptr [bp-2], ax	;@3C013
	mov	cx, 5	;@3C016
	mov	bx, 0A02h	;@3C019
@@1:	mov	ax, word ptr cs:[bx]	;@3C01C
	cmp	ax, word ptr [bp-2]	;@3C01F
	je	@@2	;@3C022
	inc	bx	;@3C024
	inc	bx	;@3C025
	loop	@@1	;@3C026
	jmp	short @@3	;@3C028
@@2:	jmp	word ptr cs:[bx+0Ah]	;@3C02A
	db	0B0h, 1, 0EBh, 19h, 8Eh, 6, 0A2h, 83h, 26h, 8Bh, 5Ch, 0Ah, 26h	;@3C02E
	db	83h, 3Fh, 1, 75h, 5, 0B8h, 1, 0, 0EBh, 2, 33h, 0C0h, 0EBh, 2
@@3:	mov	al, 0	;@3C049
	pop	si	;@3C04B
	mov	sp, bp	;@3C04C
	pop	bp	;@3C04E
	retf	2	;@3C04F
	db	1, 0, 2, 0, 3, 0, 32h, 0, 48h, 0, 0DEh, 9, 0DEh, 9, 0DEh, 9, 0E2h	;@3C052
	db	9, 0DEh, 9
L3C066:	push	bp	;@3C066
	mov	bp, sp	;@3C067
	push	si	;@3C069
	push	di	;@3C06A
	mov	di, word ptr [bp+8]	;@3C06B
	mov	si, word ptr [bp+6]	;@3C06E
	or	si, si	;@3C071
	je	@@1	;@3C073
	mov	es, word ptr ds:[83A2h]	;@3C075
	cmp	word ptr es:[si], 0	;@3C079
	jne	@@2	;@3C07D
@@1:	xor	ax, ax	;@3C07F
	jmp	short @@7	;@3C081
@@2:	mov	es, word ptr ds:[83A2h]	;@3C083
	cmp	word ptr es:[si], 1	;@3C087
	jne	@@5	;@3C08B
	cmp	word ptr es:[si+0Ah], di	;@3C08D
	jne	@@3	;@3C091
	mov	ax, 1	;@3C093
	jmp	short @@4	;@3C096
@@3:	xor	ax, ax	;@3C098
@@4:	jmp	short @@7	;@3C09A
@@5:	mov	es, word ptr ds:[83A2h]	;@3C09C
	mov	bx, word ptr es:[si]	;@3C0A0
	test	byte ptr [bx+788h], 4	;@3C0A3
	je	@@6	;@3C0A8
	jmp	@@1	;@3C0AA
@@6:	push	di	;@3C0AC
	mov	es, word ptr ds:[83A2h]	;@3C0AD
	push	word ptr es:[si+0Ah]	;@3C0B1
	push	cs	;@3C0B5
	call	L3C066	;@3C0B6
	push	ax	;@3C0B9
	push	di	;@3C0BA
	mov	es, word ptr ds:[83A2h]	;@3C0BB
	push	word ptr es:[si+0Ch]	;@3C0BF
	push	cs	;@3C0C3
	call	L3C066	;@3C0C4
	mov	dx, ax	;@3C0C7
	pop	ax	;@3C0C9
	add	ax, dx	;@3C0CA
@@7:	pop	di	;@3C0CC
	pop	si	;@3C0CD
	pop	bp	;@3C0CE
	retf	4	;@3C0CF
BIND_INLINE_PARAMETERS:	push	bp	;@3C0D2
	mov	bp, sp	;@3C0D3
	sub	sp, 0A8h	;@3C0D5
	push	si	;@3C0D9
	push	di	;@3C0DA
	mov	word ptr [bp-0Dh], 0	;@3C0DB
	mov	bx, word ptr [bp+8]	;@3C0E0
	mov	es, word ptr ds:[83A2h]	;@3C0E3
	mov	si, word ptr es:[bx+0Ch]	;@3C0E7
	mov	word ptr [bp-0Fh], 0	;@3C0EB
	mov	word ptr [bp-0Bh], 0	;@3C0F0
	mov	byte ptr ds:[6130h], 0	;@3C0F5
	mov	bx, word ptr ds:[60F8h]	;@3C0FA
	mov	es, word ptr ds:[662Ch]	;@3C0FE
	mov	bx, word ptr es:[bx+4]	;@3C102
	mov	es, word ptr ds:[65B6h]	;@3C106
	mov	di, word ptr es:[bx+9]	;@3C10A
	jmp	@@11	;@3C10E
@@1:	mov	ax, word ptr [bp-0Fh]	;@3C111
	mov	dx, 9	;@3C114
	imul	dx	;@3C117
	lea	dx, [bp-0A8h]	;@3C119
	add	ax, dx	;@3C11D
	mov	word ptr [bp-6], ss	;@3C11F
	mov	word ptr [bp-8], ax	;@3C122
	inc	word ptr [bp-0Fh]	;@3C125
	mov	es, word ptr ds:[6644h]	;@3C128
	push	word ptr es:[di+4]	;@3C12C
	mov	bx, word ptr ds:[65B4h]	;@3C130
	mov	es, word ptr ds:[7A46h]	;@3C134
	push	word ptr es:[bx+4]	;@3C138
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@3C13C
	les	bx, dword ptr [bp-8]	;@3C141
	mov	word ptr es:[bx], ax	;@3C144
	mov	es, word ptr ds:[6644h]	;@3C147
	mov	ax, word ptr es:[di+2]	;@3C14B
	mov	es, word ptr [bp-6]	;@3C14F
	mov	word ptr es:[bx+2], ax	;@3C152
	mov	bx, word ptr es:[bx+2]	;@3C156
	mov	es, word ptr ds:[65B6h]	;@3C15A
	mov	bx, word ptr es:[bx]	;@3C15E
	test	byte ptr [bx+9EAh], 14h	;@3C161
	je	@@2	;@3C166
	les	bx, dword ptr [bp-8]	;@3C168
	mov	bx, word ptr es:[bx+2]	;@3C16B
	mov	es, word ptr ds:[65B6h]	;@3C16F
	test	byte ptr es:[bx+2], 20h	;@3C173
	je	@@2	;@3C178
	mov	ax, 1	;@3C17A
	jmp	short @@3	;@3C17D
@@2:	xor	ax, ax	;@3C17F
@@3:	les	bx, dword ptr [bp-8]	;@3C181
	mov	byte ptr es:[bx+8], al	;@3C184
	mov	bx, word ptr es:[bx+2]	;@3C188
	mov	es, word ptr ds:[65B6h]	;@3C18C
	mov	bx, word ptr es:[bx]	;@3C190
	test	byte ptr [bx+9EAh], 40h	;@3C193
	je	@@4	;@3C198
	les	bx, dword ptr [bp-8]	;@3C19A
	mov	bx, word ptr es:[bx+2]	;@3C19D
	mov	es, word ptr ds:[65B6h]	;@3C1A1
	test	byte ptr es:[bx+2], 4	;@3C1A5
	je	@@4	;@3C1AA
	mov	ax, 1	;@3C1AC
	jmp	short @@5	;@3C1AF
@@4:	xor	ax, ax	;@3C1B1
@@5:	mov	byte ptr [bp-1], al	;@3C1B3
	cmp	byte ptr [bp-1], 0	;@3C1B6
	je	@@6	;@3C1BA
	mov	ax, 18h	;@3C1BC
	push	ax	;@3C1BF
	mov	es, word ptr ds:[83A2h]	;@3C1C0
	push	word ptr es:[si+0Ch]	;@3C1C4
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@3C1C8
	push	ax	;@3C1CD
	xor	ax, ax	;@3C1CE
	push	ax	;@3C1D0
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@3C1D1
	mov	es, word ptr ds:[83A2h]	;@3C1D6
	mov	word ptr es:[si+0Ch], ax	;@3C1DA
@@6:	mov	es, word ptr ds:[83A2h]	;@3C1DE
	push	word ptr es:[si+0Ch]	;@3C1E2
	mov	al, 0	;@3C1E6
	push	ax	;@3C1E8
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@3C1E9
	mov	es, word ptr ds:[83A2h]	;@3C1EE
	mov	word ptr es:[si+0Ch], ax	;@3C1F2
	mov	ax, word ptr es:[si+0Ch]	;@3C1F6
	les	bx, dword ptr [bp-8]	;@3C1FA
	mov	word ptr es:[bx+4], ax	;@3C1FD
	push	word ptr es:[bx]	;@3C201
	push	word ptr [bp+6]	;@3C204
	push	cs	;@3C207
	call	L3C066	;@3C208
	cmp	ax, 1	;@3C20B
	ja	@@7	;@3C20E
	jmp	@@9	;@3C210
@@7:	les	bx, dword ptr [bp-8]	;@3C213
	push	word ptr es:[bx+4]	;@3C216
	push	cs	;@3C21A
	call	IS_TRIVIAL_ARGUMENT	;@3C21B
	mov	ah, 0	;@3C21E
	or	ax, ax	;@3C220
	jne	@@9	;@3C222
	les	bx, dword ptr [bp-8]	;@3C224
	push	word ptr es:[bx+4]	;@3C227
	db	9Ah, 0A7h, 0, 0D8h, 2	; lcall 0x2d8, 0xa7	;@3C22B
	or	al, al	;@3C230
	je	@@8	;@3C232
	les	bx, dword ptr [bp-8]	;@3C234
	push	word ptr es:[bx+4]	;@3C237
	push	cs	;@3C23B
	call	FIND_LVALUE_SYMBOL	;@3C23C
	les	bx, dword ptr [bp-8]	;@3C23F
	mov	word ptr es:[bx+6], ax	;@3C242
	push	word ptr [bp-0Dh]	;@3C246
	push	word ptr es:[bx+4]	;@3C249
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@3C24D
	push	ax	;@3C252
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@3C253
	mov	word ptr [bp-0Dh], ax	;@3C258
	jmp	short @@10	;@3C25B
@@8:	les	bx, dword ptr [bp-8]	;@3C25D
	push	word ptr es:[bx+2]	;@3C260
	db	9Ah, 0C0h, 0, 0D8h, 2	; lcall 0x2d8, 0xc0	;@3C264
	les	bx, dword ptr [bp-8]	;@3C269
	mov	word ptr es:[bx+6], ax	;@3C26C
	push	word ptr [bp-0Dh]	;@3C270
	mov	ax, 5	;@3C273
	push	ax	;@3C276
	push	word ptr es:[bx+6]	;@3C277
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@3C27B
	push	ax	;@3C280
	les	bx, dword ptr [bp-8]	;@3C281
	push	word ptr es:[bx+4]	;@3C284
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@3C288
	push	ax	;@3C28D
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@3C28E
	push	ax	;@3C293
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@3C294
	mov	word ptr [bp-0Dh], ax	;@3C299
	jmp	short @@10	;@3C29C
@@9:	les	bx, dword ptr [bp-8]	;@3C29E
	mov	word ptr es:[bx+6], 0	;@3C2A1
@@10:	mov	es, word ptr ds:[83A2h]	;@3C2A7
	mov	si, word ptr es:[si+0Ah]	;@3C2AB
	mov	es, word ptr ds:[6644h]	;@3C2AF
	mov	di, word ptr es:[di]	;@3C2B3
@@11:	or	di, di	;@3C2B6
	je	@@12	;@3C2B8
	jmp	@@1	;@3C2BA
@@12:	cmp	word ptr [bp+6], 0	;@3C2BD
	je	@@13	;@3C2C1
	push	word ptr [bp+6]	;@3C2C3
	push	ss	;@3C2C6
	lea	ax, [bp-0A8h]	;@3C2C7
	push	ax	;@3C2CB
	push	cs	;@3C2CC
	call	L3BEEE	;@3C2CD
	mov	word ptr [bp+6], ax	;@3C2D0
@@13:	push	word ptr [bp-0Dh]	;@3C2D3
	push	word ptr [bp+6]	;@3C2D6
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@3C2D9
	mov	word ptr [bp-4], ax	;@3C2DE
	cmp	byte ptr ds:[6130h], 0	;@3C2E1
	je	@@14	;@3C2E6
	cmp	word ptr ds:[68F4h], 0	;@3C2E8
	je	@@14	;@3C2ED
	mov	word ptr [bp-0Dh], 0	;@3C2EF
	push	word ptr ds:[68F4h]	;@3C2F4
	push	ss	;@3C2F8
	lea	ax, [bp-0A8h]	;@3C2F9
	push	ax	;@3C2FD
	push	cs	;@3C2FE
	call	L3BEEE	;@3C2FF
	mov	word ptr ds:[68F4h], ax	;@3C302
@@14:	mov	ax, word ptr [bp-4]	;@3C305
	pop	di	;@3C308
	pop	si	;@3C309
	mov	sp, bp	;@3C30A
	pop	bp	;@3C30C
	retf	4	;@3C30D
EXPAND_FUNCTION_BODY:	push	bp	;@3C310
	mov	bp, sp	;@3C311
	dec	sp	;@3C313
	dec	sp	;@3C314
	push	si	;@3C315
	mov	byte ptr ds:[6694h], 0	;@3C316
	mov	ax, 5	;@3C31B
	push	ax	;@3C31E
	mov	ax, 0D8h	;@3C31F
	push	ax	;@3C322
	xor	ax, ax	;@3C323
	xor	dx, dx	;@3C325
	push	ax	;@3C327
	push	dx	;@3C328
	db	9Ah, 34h, 0, 0B0h, 3	; lcall 0x3b0, 0x34	;@3C329
	inc	word ptr ds:[6126h]	;@3C32E
	push	ss	;@3C332
	lea	ax, [bp-1]	;@3C333
	push	ax	;@3C336
	push	word ptr [bp+8]	;@3C337
	push	word ptr [bp+6]	;@3C33A
	push	cs	;@3C33D
	call	PARSE_INLINE_STATEMENTS	;@3C33E
	mov	si, ax	;@3C341
	or	si, si	;@3C343
	jne	@@1	;@3C345
	push	word ptr ds:[60E4h]	;@3C347
	xor	ax, ax	;@3C34B
	xor	dx, dx	;@3C34D
	push	ax	;@3C34F
	push	dx	;@3C350
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3C351
	mov	si, ax	;@3C356
@@1:	push	word ptr [bp+0Ah]	;@3C358
	push	si	;@3C35B
	push	cs	;@3C35C
	call	BIND_INLINE_PARAMETERS	;@3C35D
	mov	si, ax	;@3C360
	pop	si	;@3C362
	mov	sp, bp	;@3C363
	pop	bp	;@3C365
	retf	6	;@3C366
ASSIGNS_TO_THIS:	push	bp	;@3C369
	mov	bp, sp	;@3C36A
	push	si	;@3C36C
	mov	si, word ptr [bp+6]	;@3C36D
	or	si, si	;@3C370
	je	@@1	;@3C372
	mov	es, word ptr ds:[83A2h]	;@3C374
	cmp	word ptr es:[si], 0	;@3C378
	je	@@1	;@3C37C
	mov	bx, word ptr es:[si]	;@3C37E
	test	byte ptr [bx+788h], 4	;@3C381
	je	@@2	;@3C386
@@1:	mov	al, 0	;@3C388
	jmp	short @@9	;@3C38A
@@2:	mov	es, word ptr ds:[83A2h]	;@3C38C
	cmp	word ptr es:[si], 12h	;@3C390
	je	@@3	;@3C394
	cmp	word ptr es:[si], 5	;@3C396
	jne	@@6	;@3C39A
@@3:	mov	es, word ptr ds:[83A2h]	;@3C39C
	cmp	word ptr es:[si+0Ah], 0	;@3C3A0
	je	@@6	;@3C3A5
	mov	bx, word ptr es:[si+0Ah]	;@3C3A7
	cmp	word ptr es:[bx], 1	;@3C3AB
	jne	@@6	;@3C3AF
	mov	bx, word ptr es:[si+0Ah]	;@3C3B1
	test	byte ptr es:[bx+6], 1	;@3C3B5
	je	@@6	;@3C3BA
	mov	bx, word ptr es:[si+0Ah]	;@3C3BC
	mov	ax, word ptr es:[bx+0Ah]	;@3C3C0
	cmp	ax, word ptr ds:[612Eh]	;@3C3C4
	jne	@@5	;@3C3C8
@@4:	mov	ax, 1	;@3C3CA
	jmp	short @@9	;@3C3CD
@@5:	jmp	short @@8	;@3C3CF
	db	0EBh, 24h	;@3C3D1
@@6:	mov	es, word ptr ds:[83A2h]	;@3C3D3
	push	word ptr es:[si+0Ah]	;@3C3D7
	push	cs	;@3C3DB
	call	ASSIGNS_TO_THIS	;@3C3DC
	or	al, al	;@3C3DF
	jne	@@7	;@3C3E1
	mov	es, word ptr ds:[83A2h]	;@3C3E3
	push	word ptr es:[si+0Ch]	;@3C3E7
	push	cs	;@3C3EB
	call	ASSIGNS_TO_THIS	;@3C3EC
	or	al, al	;@3C3EF
	je	@@8	;@3C3F1
@@7:	jmp	@@4	;@3C3F3
@@8:	xor	ax, ax	;@3C3F5
@@9:	pop	si	;@3C3F7
	pop	bp	;@3C3F8
	retf	2	;@3C3F9
SAVE_THIS_ARG_IN_TEMP:	push	bp	;@3C3FC
	mov	bp, sp	;@3C3FD
	dec	sp	;@3C3FF
	dec	sp	;@3C400
	push	si	;@3C401
	push	di	;@3C402
	mov	si, word ptr [bp+6]	;@3C403
	mov	es, word ptr ds:[83A2h]	;@3C406
	mov	bx, word ptr es:[si+0Ch]	;@3C40A
	mov	bx, word ptr es:[bx+0Ch]	;@3C40E
	mov	ax, word ptr es:[bx+8]	;@3C412
	mov	word ptr [bp-2], ax	;@3C416
	mov	bx, word ptr es:[si+0Ch]	;@3C419
	mov	bx, word ptr es:[bx+0Ch]	;@3C41D
	push	word ptr es:[bx+8]	;@3C421
	db	9Ah, 0C0h, 0, 0D8h, 2	; lcall 0x2d8, 0xc0	;@3C425
	mov	word ptr ds:[612Eh], ax	;@3C42A
	mov	ax, 5	;@3C42D
	push	ax	;@3C430
	push	word ptr ds:[612Eh]	;@3C431
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@3C435
	push	ax	;@3C43A
	mov	es, word ptr ds:[83A2h]	;@3C43B
	mov	bx, word ptr es:[si+0Ch]	;@3C43F
	push	word ptr es:[bx+0Ch]	;@3C443
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@3C447
	mov	di, ax	;@3C44C
	push	di	;@3C44E
	push	word ptr ds:[612Eh]	;@3C44F
	db	9Ah, 0BBh, 0, 38h, 2	; lcall 0x238, 0xbb	;@3C453
	push	ax	;@3C458
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@3C459
	push	ax	;@3C45E
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@3C45F
	mov	di, ax	;@3C464
	mov	ax, 18h	;@3C466
	push	ax	;@3C469
	push	di	;@3C46A
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@3C46B
	push	ax	;@3C470
	xor	ax, ax	;@3C471
	push	ax	;@3C473
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@3C474
	mov	es, word ptr ds:[83A2h]	;@3C479
	mov	bx, word ptr es:[si+0Ch]	;@3C47D
	mov	word ptr es:[bx+0Ch], ax	;@3C481
	mov	bx, word ptr es:[si+0Ch]	;@3C485
	mov	bx, word ptr es:[bx+0Ch]	;@3C489
	mov	ax, word ptr [bp-2]	;@3C48D
	mov	word ptr es:[bx+8], ax	;@3C490
	mov	ax, si	;@3C494
	pop	di	;@3C496
	pop	si	;@3C497
	mov	sp, bp	;@3C498
	pop	bp	;@3C49A
	retf	2	;@3C49B
FINISH_CONSTRUCTOR_BODY:	push	bp	;@3C49E
	mov	bp, sp	;@3C49F
	dec	sp	;@3C4A1
	dec	sp	;@3C4A2
	push	si	;@3C4A3
	mov	byte ptr [bp-1], 0	;@3C4A4
	les	bx, dword ptr [bp+6]	;@3C4A8
	mov	bx, word ptr es:[bx]	;@3C4AB
	mov	es, word ptr ds:[83A2h]	;@3C4AE
	mov	bx, word ptr es:[bx+0Ch]	;@3C4B2
	mov	si, word ptr es:[bx+0Ch]	;@3C4B6
	cmp	word ptr es:[si], 35h	;@3C4BA
	jne	@@1	;@3C4BE
	push	word ptr es:[si+0Ah]	;@3C4C0
	push	ss	;@3C4C4
	lea	ax, [bp-1]	;@3C4C5
	push	ax	;@3C4C8
	db	9Ah, 75h, 0, 0D8h, 2	; lcall 0x2d8, 0x75	;@3C4C9
	mov	es, word ptr ds:[83A2h]	;@3C4CE
	mov	word ptr es:[si+0Ah], ax	;@3C4D2
	jmp	short @@2	;@3C4D6
@@1:	mov	es, word ptr ds:[83A2h]	;@3C4D8
	cmp	word ptr es:[si], 32h	;@3C4DC
	jne	@@2	;@3C4E0
	mov	bx, word ptr es:[si+0Ah]	;@3C4E2
	cmp	word ptr es:[bx], 31h	;@3C4E6
	jne	@@2	;@3C4EA
	mov	bx, word ptr es:[si+0Ah]	;@3C4EC
	push	word ptr es:[bx+0Ah]	;@3C4F0
	push	ss	;@3C4F4
	lea	ax, [bp-1]	;@3C4F5
	push	ax	;@3C4F8
	db	9Ah, 75h, 0, 0D8h, 2	; lcall 0x2d8, 0x75	;@3C4F9
	mov	es, word ptr ds:[83A2h]	;@3C4FE
	mov	bx, word ptr es:[si+0Ah]	;@3C502
	mov	word ptr es:[bx+0Ah], ax	;@3C506
@@2:	cmp	byte ptr [bp+0Eh], 0	;@3C50A
	je	@@3	;@3C50E
	les	bx, dword ptr [bp+0Ah]	;@3C510
	push	word ptr es:[bx]	;@3C513
	push	cs	;@3C516
	call	ASSIGNS_TO_THIS	;@3C517
	or	al, al	;@3C51A
	je	@@3	;@3C51C
	les	bx, dword ptr [bp+6]	;@3C51E
	push	word ptr es:[bx]	;@3C521
	push	cs	;@3C524
	call	SAVE_THIS_ARG_IN_TEMP	;@3C525
	les	bx, dword ptr [bp+6]	;@3C528
	mov	word ptr es:[bx], ax	;@3C52B
	jmp	@@7	;@3C52E
@@3:	cmp	byte ptr [bp-1], 0	;@3C531
	je	@@4	;@3C535
	push	word ptr ds:[612Eh]	;@3C537
	push	word ptr ds:[6654h]	;@3C53B
	db	9Ah, 93h, 0, 38h, 2	; lcall 0x238, 0x93	;@3C53F
	mov	si, ax	;@3C544
	push	word ptr ds:[68F4h]	;@3C546
	les	bx, dword ptr [bp+0Ah]	;@3C54A
	push	word ptr es:[bx]	;@3C54D
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@3C550
	les	bx, dword ptr [bp+0Ah]	;@3C555
	mov	word ptr es:[bx], ax	;@3C558
	mov	ax, 6Bh	;@3C55B
	push	ax	;@3C55E
	push	si	;@3C55F
	push	word ptr es:[bx]	;@3C560
	push	word ptr ds:[60E4h]	;@3C563
	xor	ax, ax	;@3C567
	xor	dx, dx	;@3C569
	push	ax	;@3C56B
	push	dx	;@3C56C
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3C56D
	push	ax	;@3C572
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@3C573
	les	bx, dword ptr [bp+0Ah]	;@3C578
	jmp	short @@5	;@3C57B
@@4:	push	word ptr ds:[68F4h]	;@3C57D
	les	bx, dword ptr [bp+0Ah]	;@3C581
	push	word ptr es:[bx]	;@3C584
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@3C587
	les	bx, dword ptr [bp+0Ah]	;@3C58C
	mov	word ptr es:[bx], ax	;@3C58F
	cmp	byte ptr [bp+0Eh], 0	;@3C592
	je	@@6	;@3C596
	push	word ptr ds:[68F4h]	;@3C598
	push	cs	;@3C59C
	call	ASSIGNS_TO_THIS	;@3C59D
	or	al, al	;@3C5A0
	je	@@6	;@3C5A2
	les	bx, dword ptr [bp+6]	;@3C5A4
	push	word ptr es:[bx]	;@3C5A7
	push	cs	;@3C5AA
	call	SAVE_THIS_ARG_IN_TEMP	;@3C5AB
	les	bx, dword ptr [bp+6]	;@3C5AE
@@5:	mov	word ptr es:[bx], ax	;@3C5B1
@@6:	mov	word ptr ds:[68F4h], 0	;@3C5B4
@@7:	les	bx, dword ptr [bp+0Ah]	;@3C5BA
	push	word ptr es:[bx]	;@3C5BD
	push	word ptr ds:[612Eh]	;@3C5C0
	db	9Ah, 0BBh, 0, 38h, 2	; lcall 0x238, 0xbb	;@3C5C4
	push	ax	;@3C5C9
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@3C5CA
	les	bx, dword ptr [bp+0Ah]	;@3C5CF
	mov	word ptr es:[bx], ax	;@3C5D2
	pop	si	;@3C5D5
	mov	sp, bp	;@3C5D6
	pop	bp	;@3C5D8
	retf	0Ah	;@3C5D9
EXPAND_CONSTRUCTOR_BODY:	push	bp	;@3C5DC
	mov	bp, sp	;@3C5DD
	sub	sp, 8	;@3C5DF
	mov	word ptr ds:[612Ch], 1	;@3C5E2
	mov	byte ptr ds:[6694h], 0	;@3C5E8
	push	word ptr ds:[6482h]	;@3C5ED
	mov	bx, word ptr ds:[65B4h]	;@3C5F1
	mov	es, word ptr ds:[7A46h]	;@3C5F5
	push	word ptr es:[bx+4]	;@3C5F9
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@3C5FD
	mov	word ptr ds:[612Eh], ax	;@3C602
	mov	bx, word ptr ds:[6654h]	;@3C605
	mov	es, word ptr ds:[65B6h]	;@3C609
	mov	bx, word ptr es:[bx+5]	;@3C60D
	mov	es, word ptr ds:[615Ah]	;@3C611
	test	word ptr es:[bx+18h], 2	;@3C615
	je	@@1	;@3C61B
	mov	ax, 1	;@3C61D
	jmp	short @@2	;@3C620
@@1:	xor	ax, ax	;@3C622
@@2:	mov	byte ptr [bp-5], al	;@3C624
	push	word ptr ds:[6484h]	;@3C627
	mov	bx, word ptr ds:[65B4h]	;@3C62B
	mov	es, word ptr ds:[7A46h]	;@3C62F
	push	word ptr es:[bx+4]	;@3C633
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@3C637
	mov	word ptr [bp-8], ax	;@3C63C
	mov	al, byte ptr [bp-5]	;@3C63F
	push	ax	;@3C642
	push	word ptr [bp-8]	;@3C643
	db	9Ah, 20h, 0, 18h, 2	; lcall 0x218, 0x20	;@3C646
	mov	word ptr ds:[68F4h], ax	;@3C64B
	mov	ax, 5	;@3C64E
	push	ax	;@3C651
	mov	ax, 0D8h	;@3C652
	push	ax	;@3C655
	xor	ax, ax	;@3C656
	xor	dx, dx	;@3C658
	push	ax	;@3C65A
	push	dx	;@3C65B
	db	9Ah, 34h, 0, 0B0h, 3	; lcall 0x3b0, 0x34	;@3C65C
	inc	word ptr ds:[6126h]	;@3C661
	push	ss	;@3C665
	lea	ax, [bp-1]	;@3C666
	push	ax	;@3C669
	push	word ptr [bp+8]	;@3C66A
	push	word ptr [bp+6]	;@3C66D
	push	cs	;@3C670
	call	PARSE_INLINE_STATEMENTS	;@3C671
	mov	word ptr [bp-4], ax	;@3C674
	mov	byte ptr ds:[6130h], 0	;@3C677
	mov	al, byte ptr [bp-5]	;@3C67C
	mov	byte ptr ds:[6131h], al	;@3C67F
	mov	al, byte ptr [bp-5]	;@3C682
	push	ax	;@3C685
	push	ss	;@3C686
	lea	ax, [bp-4]	;@3C687
	push	ax	;@3C68A
	push	ss	;@3C68B
	lea	ax, [bp+0Ah]	;@3C68C
	push	ax	;@3C68F
	push	cs	;@3C690
	call	FINISH_CONSTRUCTOR_BODY	;@3C691
	push	word ptr [bp+0Ah]	;@3C694
	push	word ptr [bp-4]	;@3C697
	push	cs	;@3C69A
	call	BIND_INLINE_PARAMETERS	;@3C69B
	mov	word ptr [bp-4], ax	;@3C69E
	mov	sp, bp	;@3C6A1
	pop	bp	;@3C6A3
	retf	6	;@3C6A4
EXPAND_DESTRUCTOR_BODY:	push	bp	;@3C6A7
	mov	bp, sp	;@3C6A8
	sub	sp, 8	;@3C6AA
	push	si	;@3C6AD
	push	di	;@3C6AE
	mov	word ptr ds:[612Ch], 2	;@3C6AF
	push	word ptr ds:[6482h]	;@3C6B5
	mov	bx, word ptr ds:[65B4h]	;@3C6B9
	mov	es, word ptr ds:[7A46h]	;@3C6BD
	push	word ptr es:[bx+4]	;@3C6C1
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@3C6C5
	mov	word ptr [bp-4], ax	;@3C6CA
	push	word ptr ds:[6470h]	;@3C6CD
	mov	bx, word ptr ds:[65B4h]	;@3C6D1
	mov	es, word ptr ds:[7A46h]	;@3C6D5
	push	word ptr es:[bx+4]	;@3C6D9
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@3C6DD
	mov	word ptr [bp-6], ax	;@3C6E2
	mov	byte ptr ds:[6694h], 0	;@3C6E5
	mov	ax, 5	;@3C6EA
	push	ax	;@3C6ED
	mov	ax, 0D8h	;@3C6EE
	push	ax	;@3C6F1
	xor	ax, ax	;@3C6F2
	xor	dx, dx	;@3C6F4
	push	ax	;@3C6F6
	push	dx	;@3C6F7
	db	9Ah, 34h, 0, 0B0h, 3	; lcall 0x3b0, 0x34	;@3C6F8
	inc	word ptr ds:[6126h]	;@3C6FD
	push	ss	;@3C701
	lea	ax, [bp-7]	;@3C702
	push	ax	;@3C705
	push	word ptr [bp+8]	;@3C706
	push	word ptr [bp+6]	;@3C709
	push	cs	;@3C70C
	call	PARSE_INLINE_STATEMENTS	;@3C70D
	mov	si, ax	;@3C710
	push	si	;@3C712
	push	word ptr ds:[6654h]	;@3C713
	push	word ptr [bp-4]	;@3C717
	push	si	;@3C71A
	push	cs	;@3C71B
	call	ASSIGNS_TO_THIS	;@3C71C
	push	ax	;@3C71F
	push	word ptr [bp-6]	;@3C720
	db	9Ah, 34h, 0, 38h, 2	; lcall 0x238, 0x34	;@3C723
	push	ax	;@3C728
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@3C729
	mov	si, ax	;@3C72E
	push	word ptr [bp-4]	;@3C730
	db	9Ah, 0BBh, 0, 38h, 2	; lcall 0x238, 0xbb	;@3C733
	mov	word ptr [bp-2], ax	;@3C738
	mov	ax, 6Bh	;@3C73B
	push	ax	;@3C73E
	push	word ptr [bp-2]	;@3C73F
	push	si	;@3C742
	push	word ptr ds:[64BAh]	;@3C743
	xor	ax, ax	;@3C747
	xor	dx, dx	;@3C749
	push	ax	;@3C74B
	push	dx	;@3C74C
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3C74D
	push	ax	;@3C752
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@3C753
	mov	di, ax	;@3C758
	mov	bx, word ptr ds:[6654h]	;@3C75A
	mov	es, word ptr ds:[65B6h]	;@3C75E
	mov	bx, word ptr es:[bx+5]	;@3C762
	mov	es, word ptr ds:[615Ah]	;@3C766
	test	word ptr es:[bx+18h], 2	;@3C76A
	je	@@1	;@3C770
	mov	ax, 1	;@3C772
	jmp	short @@2	;@3C775
@@1:	xor	ax, ax	;@3C777
@@2:	mov	byte ptr ds:[6131h], al	;@3C779
	push	word ptr [bp+0Ah]	;@3C77C
	push	di	;@3C77F
	push	cs	;@3C780
	call	BIND_INLINE_PARAMETERS	;@3C781
	mov	di, ax	;@3C784
	pop	di	;@3C786
	pop	si	;@3C787
	mov	sp, bp	;@3C788
	pop	bp	;@3C78A
	retf	6	;@3C78B
MAKE_RVALUE:	push	bp	;@3C78E
	mov	bp, sp	;@3C78F
	push	si	;@3C791
	mov	si, word ptr [bp+6]	;@3C792
	push	si	;@3C795
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@3C796
	or	al, al	;@3C79B
	je	@@1	;@3C79D
	push	word ptr ds:[60E4h]	;@3C79F
	xor	ax, ax	;@3C7A3
	xor	dx, dx	;@3C7A5
	push	ax	;@3C7A7
	push	dx	;@3C7A8
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@3C7A9
	push	ax	;@3C7AE
	push	si	;@3C7AF
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@3C7B0
	mov	si, ax	;@3C7B5
@@1:	mov	ax, si	;@3C7B7
	pop	si	;@3C7B9
	pop	bp	;@3C7BA
	retf	2	;@3C7BB
CHECK_RECURSIVE_EXPANSION:	push	bp	;@3C7BE
	mov	bp, sp	;@3C7BF
	push	si	;@3C7C1
	mov	si, word ptr [bp+6]	;@3C7C2
	push	si	;@3C7C5
	push	word ptr ds:[64CAh]	;@3C7C6
	db	9Ah, 7Fh, 0, 38h, 2	; lcall 0x238, 0x7f	;@3C7CA
	or	al, al	;@3C7CF
	je	@@1	;@3C7D1
	mov	al, 1	;@3C7D3
	jmp	short @@2	;@3C7D5
@@1:	push	word ptr ds:[64CAh]	;@3C7D7
	push	si	;@3C7DB
	db	9Ah, 0CFh, 0, 28h, 3	; lcall 0x328, 0xcf	;@3C7DC
	mov	word ptr ds:[64CAh], ax	;@3C7E1
	mov	al, 0	;@3C7E4
@@2:	pop	si	;@3C7E6
	pop	bp	;@3C7E7
	retf	2	;@3C7E8
REPLAY_FUNCTION_BODY:	push	bp	;@3C7EB
	mov	bp, sp	;@3C7EC
	sub	sp, 2Eh	;@3C7EE
	push	si	;@3C7F1
	push	di	;@3C7F2
	mov	si, word ptr [bp+0Ah]	;@3C7F3
	lea	ax, [bp-1Ah]	;@3C7F6
	push	ss	;@3C7F9
	push	ax	;@3C7FA
	mov	ax, 659Eh	;@3C7FB
	push	ds	;@3C7FE
	push	ax	;@3C7FF
	mov	cx, 13h	;@3C800
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@3C803
	lea	ax, [bp-2Eh]	;@3C808
	push	ss	;@3C80B
	push	ax	;@3C80C
	mov	ax, 847Ch	;@3C80D
	push	ds	;@3C810
	push	ax	;@3C811
	mov	cx, 13h	;@3C812
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@3C815
	mov	ax, word ptr ds:[68E0h]	;@3C81A
	mov	word ptr [bp-2], ax	;@3C81D
	mov	ax, word ptr ds:[60C8h]	;@3C820
	mov	word ptr [bp-4], ax	;@3C823
	mov	bx, word ptr ds:[60C8h]	;@3C826
	shl	bx, 1	;@3C82A
	mov	ax, word ptr ds:[639Ch]	;@3C82C
	mov	word ptr [bx+614Ch], ax	;@3C82F
	inc	word ptr ds:[60C8h]	;@3C833
	push	word ptr ds:[639Ch]	;@3C837
	mov	es, word ptr ds:[83A2h]	;@3C83B
	mov	bx, word ptr es:[si+0Ah]	;@3C83F
	mov	bx, word ptr es:[bx+0Ah]	;@3C843
	mov	es, word ptr ds:[662Ch]	;@3C847
	push	word ptr es:[bx+0Dh]	;@3C84B
	db	9Ah, 57h, 0, 0A0h, 2	; lcall 0x2a0, 0x57	;@3C84F
	push	word ptr ds:[639Ch]	;@3C854
	push	ds	;@3C858
	mov	ax, 659Eh	;@3C859
	push	ax	;@3C85C
	db	9Ah, 20h, 0, 0A0h, 2	; lcall 0x2a0, 0x20	;@3C85D
	mov	ax, word ptr ds:[659Eh]	;@3C862
	mov	word ptr ds:[60DEh], ax	;@3C865
	mov	word ptr ds:[847Ch], 82h	;@3C868
	les	bx, dword ptr [bp+6]	;@3C86E
	mov	byte ptr es:[bx], 0	;@3C871
	db	9Ah, 20h, 0, 20h, 3	; lcall 0x320, 0x20	;@3C875
	mov	word ptr [bp-6], ax	;@3C87A
	mov	bx, word ptr ds:[60F8h]	;@3C87D
	mov	es, word ptr ds:[662Ch]	;@3C881
	cmp	word ptr es:[bx+0Fh], 3	;@3C885
	jne	@@1	;@3C88A
	push	si	;@3C88C
	push	word ptr [bp+8]	;@3C88D
	push	word ptr [bp+6]	;@3C890
	push	cs	;@3C893
	call	EXPAND_CONSTRUCTOR_BODY	;@3C894
	jmp	short @@3	;@3C897
@@1:	mov	bx, word ptr ds:[60F8h]	;@3C899
	mov	es, word ptr ds:[662Ch]	;@3C89D
	cmp	word ptr es:[bx+0Fh], 4	;@3C8A1
	jne	@@2	;@3C8A6
	push	si	;@3C8A8
	push	word ptr [bp+8]	;@3C8A9
	push	word ptr [bp+6]	;@3C8AC
	push	cs	;@3C8AF
	call	EXPAND_DESTRUCTOR_BODY	;@3C8B0
	jmp	short @@3	;@3C8B3
@@2:	push	si	;@3C8B5
	push	word ptr [bp+8]	;@3C8B6
	push	word ptr [bp+6]	;@3C8B9
	push	cs	;@3C8BC
	call	EXPAND_FUNCTION_BODY	;@3C8BD
@@3:	mov	di, ax	;@3C8C0
	cmp	word ptr ds:[60DEh], 6	;@3C8C2
	jne	@@4	;@3C8C7
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@3C8C9
@@4:	mov	ax, word ptr [bp-4]	;@3C8CE
	mov	word ptr ds:[60C8h], ax	;@3C8D1
	mov	ax, 659Eh	;@3C8D4
	push	ds	;@3C8D7
	push	ax	;@3C8D8
	lea	ax, [bp-1Ah]	;@3C8D9
	push	ss	;@3C8DC
	push	ax	;@3C8DD
	mov	cx, 13h	;@3C8DE
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@3C8E1
	mov	ax, word ptr ds:[659Eh]	;@3C8E6
	mov	word ptr ds:[60DEh], ax	;@3C8E9
	mov	ax, 847Ch	;@3C8EC
	push	ds	;@3C8EF
	push	ax	;@3C8F0
	lea	ax, [bp-2Eh]	;@3C8F1
	push	ss	;@3C8F4
	push	ax	;@3C8F5
	mov	cx, 13h	;@3C8F6
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@3C8F9
	mov	ax, word ptr [bp-2]	;@3C8FE
	mov	word ptr ds:[68E0h], ax	;@3C901
	mov	bx, word ptr ds:[60F8h]	;@3C904
	mov	es, word ptr ds:[662Ch]	;@3C908
	cmp	word ptr es:[bx+0Fh], 3	;@3C90C
	jne	@@5	;@3C911
	push	word ptr ds:[68F4h]	;@3C913
	push	word ptr ds:[64BAh]	;@3C917
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@3C91B
	mov	word ptr ds:[68F4h], ax	;@3C920
	push	word ptr ds:[68F4h]	;@3C923
	db	9Ah, 2Fh, 0, 20h, 3	; lcall 0x320, 0x2f	;@3C927
	mov	word ptr ds:[6132h], ax	;@3C92C
	push	word ptr ds:[68F4h]	;@3C92F
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@3C933
@@5:	push	di	;@3C938
	push	word ptr ds:[60FAh]	;@3C939
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@3C93D
	mov	di, ax	;@3C942
	push	word ptr [bp-6]	;@3C944
	db	9Ah, 25h, 0, 20h, 3	; lcall 0x320, 0x25	;@3C947
	mov	al, 1	;@3C94C
	push	ax	;@3C94E
	db	9Ah, 75h, 0, 28h, 3	; lcall 0x328, 0x75	;@3C94F
	dec	word ptr ds:[6126h]	;@3C954
	mov	ax, di	;@3C958
	pop	di	;@3C95A
	pop	si	;@3C95B
	mov	sp, bp	;@3C95C
	pop	bp	;@3C95E
	retf	6	;@3C95F
EXPAND_SPECIAL_MEMBER_BODY:	push	bp	;@3C962
	mov	bp, sp	;@3C963
	dec	sp	;@3C965
	dec	sp	;@3C966
	mov	bx, word ptr [bp+6]	;@3C967
	mov	es, word ptr ds:[83A2h]	;@3C96A
	mov	bx, word ptr es:[bx+0Ah]	;@3C96E
	push	word ptr es:[bx+0Ah]	;@3C972
	db	9Ah, 25h, 0, 38h, 5	; lcall 0x538, 0x25	;@3C976
	mov	word ptr [bp-2], ax	;@3C97B
	mov	bx, word ptr [bp+6]	;@3C97E
	mov	es, word ptr ds:[83A2h]	;@3C981
	mov	bx, word ptr es:[bx+0Ah]	;@3C985
	mov	bx, word ptr es:[bx+0Ah]	;@3C989
	mov	es, word ptr ds:[662Ch]	;@3C98D
	cmp	word ptr es:[bx+0Fh], 3	;@3C991
	jne	@@1	;@3C996
	mov	al, 0	;@3C998
	push	ax	;@3C99A
	push	ss	;@3C99B
	lea	ax, [bp-2]	;@3C99C
	push	ax	;@3C99F
	push	ss	;@3C9A0
	lea	ax, [bp+6]	;@3C9A1
	push	ax	;@3C9A4
	push	cs	;@3C9A5
	call	FINISH_CONSTRUCTOR_BODY	;@3C9A6
@@1:	push	word ptr [bp+6]	;@3C9A9
	push	word ptr [bp-2]	;@3C9AC
	push	cs	;@3C9AF
	call	BIND_INLINE_PARAMETERS	;@3C9B0
	push	ax	;@3C9B3
	xor	ax, ax	;@3C9B4
	push	ax	;@3C9B6
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@3C9B7
	mov	word ptr [bp-2], ax	;@3C9BC
	mov	al, 1	;@3C9BF
	push	ax	;@3C9C1
	db	9Ah, 75h, 0, 28h, 3	; lcall 0x328, 0x75	;@3C9C2
	mov	ax, word ptr [bp-2]	;@3C9C7
	mov	sp, bp	;@3C9CA
	pop	bp	;@3C9CC
	retf	2	;@3C9CD
	push	bp	;@3C9D0
	mov	bp, sp	;@3C9D1
	sub	sp, 1Ch	;@3C9D3
	push	si	;@3C9D6
	push	di	;@3C9D7
	mov	si, word ptr [bp+6]	;@3C9D8
	mov	es, word ptr ds:[83A2h]	;@3C9DB
	mov	bx, word ptr es:[si+0Ah]	;@3C9DF
	mov	ax, word ptr es:[bx+0Ah]	;@3C9E3
	mov	word ptr [bp-12h], ax	;@3C9E7
	push	word ptr [bp-12h]	;@3C9EA
	push	cs	;@3C9ED
	call	CHECK_RECURSIVE_EXPANSION	;@3C9EE
	or	al, al	;@3C9F1
	db	74h, 4Bh	; je @@3	;@3C9F3
	push	word ptr [bp-12h]	;@3C9F5
	db	9Ah, 52h, 0, 38h, 2	; lcall 0x238, 0x52	;@3C9F8
	mov	bx, word ptr [bp-12h]	;@3C9FD
	mov	es, word ptr ds:[662Ch]	;@3CA00
	db	26h, 81h, 67h, 0Ah, 0FBh, 0FFh	; and word ptr es:[bx+0Ah], 0FFFBh	;@3CA04
	db	56h	; push si	;@3CA0A
	mov	bx, word ptr es:[bx+4]	;@3CA0B
	mov	es, word ptr ds:[65B6h]	;@3CA0F
	push	word ptr es:[bx+7]	;@3CA13
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@3CA17
	mov	si, ax	;@3CA1C
	mov	es, word ptr ds:[83A2h]	;@3CA1E
	cmp	word ptr es:[si], 36h	;@3CA22
	je	@@2	;@3CA26
	db	0E9h, 2Dh, 2	; jmp @@20	;@3CA28
@@2:	mov	bx, word ptr es:[si+0Ah]	;@3CA2B
	mov	bx, word ptr es:[bx+0Ah]	;@3CA2F
	mov	es, word ptr ds:[662Ch]	;@3CA33
	db	26h, 81h, 4Fh, 0Ah, 4, 0	; or word ptr es:[bx+0Ah], 4	;@3CA37
	db	0E9h, 18h, 2	; jmp @@20	;@3CA3D
@@3:	inc	word ptr ds:[64B0h]	;@3CA40
	mov	ax, word ptr ds:[6654h]	;@3CA44
	mov	word ptr [bp-10h], ax	;@3CA47
	mov	ax, word ptr ds:[60F8h]	;@3CA4A
	mov	word ptr [bp-12h], ax	;@3CA4D
	mov	ax, word ptr ds:[60FAh]	;@3CA50
	mov	word ptr [bp-14h], ax	;@3CA53
	mov	ax, word ptr ds:[612Ch]	;@3CA56
	mov	word ptr [bp-16h], ax	;@3CA59
	mov	ax, word ptr ds:[612Eh]	;@3CA5C
	mov	word ptr [bp-1Ah], ax	;@3CA5F
	mov	al, byte ptr ds:[6130h]	;@3CA62
	mov	byte ptr [bp-17h], al	;@3CA65
	mov	al, byte ptr ds:[6131h]	;@3CA68
	mov	byte ptr [bp-18h], al	;@3CA6B
	mov	ax, word ptr ds:[6132h]	;@3CA6E
	mov	word ptr [bp-1Ch], ax	;@3CA71
	mov	al, 1	;@3CA74
	push	ax	;@3CA76
	db	9Ah, 52h, 0, 28h, 3	; lcall 0x328, 0x52	;@3CA77
	mov	es, word ptr ds:[7A46h]	;@3CA7C
	mov	bx, word ptr ds:[65B4h]	;@3CA80
	mov	bx, word ptr es:[bx]	;@3CA84
	mov	ax, word ptr es:[bx+8]	;@3CA87
	mov	bx, word ptr ds:[65B4h]	;@3CA8B
	mov	word ptr es:[bx+8], ax	;@3CA8F
	mov	es, word ptr ds:[83A2h]	;@3CA93
	mov	bx, word ptr es:[si+0Ah]	;@3CA97
	mov	ax, word ptr es:[bx+0Ah]	;@3CA9B
	mov	word ptr ds:[60F8h], ax	;@3CA9F
	mov	bx, word ptr ds:[60F8h]	;@3CAA2
	mov	es, word ptr ds:[662Ch]	;@3CAA6
	mov	al, byte ptr es:[bx+0Ch]	;@3CAAA
	mov	ah, 0	;@3CAAE
	and	ax, 3	;@3CAB0
	cmp	ax, 2	;@3CAB3
	jne	@@4	;@3CAB6
	mov	ax, 1	;@3CAB8
	jmp	short @@5	;@3CABB
@@4:	xor	ax, ax	;@3CABD
@@5:	mov	byte ptr [bp-7], al	;@3CABF
	mov	bx, word ptr ds:[60F8h]	;@3CAC2
	mov	es, word ptr ds:[662Ch]	;@3CAC6
	test	byte ptr es:[bx+6], 10h	;@3CACA
	je	@@6	;@3CACF
	mov	bx, word ptr es:[bx]	;@3CAD1
	mov	ax, word ptr es:[bx+4]	;@3CAD4
	jmp	short @@7	;@3CAD8
@@6:	xor	ax, ax	;@3CADA
@@7:	mov	word ptr ds:[6654h], ax	;@3CADC
	mov	bx, word ptr ds:[60F8h]	;@3CADF
	mov	es, word ptr ds:[662Ch]	;@3CAE3
	mov	ax, word ptr es:[bx+4]	;@3CAE7
	mov	word ptr ds:[60FAh], ax	;@3CAEB
	mov	word ptr ds:[612Ch], 0	;@3CAEE
	mov	byte ptr ds:[6130h], 0	;@3CAF4
	mov	byte ptr ds:[6131h], 0	;@3CAF9
	mov	word ptr ds:[6132h], 0	;@3CAFE
	mov	di, word ptr ds:[60DAh]	;@3CB04
	jmp	short @@10	;@3CB08
@@8:	mov	es, word ptr ds:[66ACh]	;@3CB0A
	mov	ax, word ptr es:[di+2]	;@3CB0E
	cmp	ax, word ptr ds:[60F8h]	;@3CB12
	jne	@@9	;@3CB16
	mov	ax, word ptr es:[di+4]	;@3CB18
	mov	word ptr ds:[60FCh], ax	;@3CB1C
	jmp	short @@11	;@3CB1F
@@9:	mov	es, word ptr ds:[66ACh]	;@3CB21
	mov	di, word ptr es:[di]	;@3CB25
@@10:	or	di, di	;@3CB28
	jne	@@8	;@3CB2A
@@11:	mov	bx, word ptr ds:[60FAh]	;@3CB2C
	mov	es, word ptr ds:[65B6h]	;@3CB30
	mov	ax, word ptr es:[bx+7]	;@3CB34
	mov	word ptr [bp-0Dh], ax	;@3CB38
	mov	ax, word ptr es:[bx+9]	;@3CB3B
	mov	word ptr [bp-4], ax	;@3CB3F
	mov	bx, word ptr es:[bx+7]	;@3CB42
	mov	bx, word ptr es:[bx]	;@3CB46
	test	byte ptr [bx+9EAh], 40h	;@3CB49
	je	@@12	;@3CB4E
	push	word ptr ds:[60FAh]	;@3CB50
	mov	al, 1	;@3CB54
	push	ax	;@3CB56
	db	9Ah, 2Fh, 0, 98h, 2	; lcall 0x298, 0x2f	;@3CB57
@@12:	push	word ptr [bp-4]	;@3CB5C
	mov	al, 1	;@3CB5F
	push	ax	;@3CB61
	db	9Ah, 2Ah, 0, 98h, 2	; lcall 0x298, 0x2a	;@3CB62
	push	word ptr ds:[6482h]	;@3CB67
	db	9Ah, 0CAh, 0, 28h, 3	; lcall 0x328, 0xca	;@3CB6B
	mov	word ptr ds:[612Eh], ax	;@3CB70
	mov	es, word ptr ds:[65B6h]	;@3CB73
	mov	bx, word ptr [bp-0Dh]	;@3CB77
	mov	bx, word ptr es:[bx]	;@3CB7A
	test	byte ptr [bx+9EAh], 14h	;@3CB7D
	je	@@13	;@3CB82
	mov	bx, word ptr [bp-0Dh]	;@3CB84
	test	byte ptr es:[bx+2], 20h	;@3CB87
	je	@@13	;@3CB8C
	mov	ax, 1	;@3CB8E
	jmp	short @@14	;@3CB91
@@13:	xor	ax, ax	;@3CB93
@@14:	mov	byte ptr [bp-0Bh], al	;@3CB95
	cmp	byte ptr [bp-0Bh], 0	;@3CB98
	je	@@15	;@3CB9C
	mov	bx, word ptr [bp-0Dh]	;@3CB9E
	mov	es, word ptr ds:[65B6h]	;@3CBA1
	mov	ax, word ptr es:[bx+7]	;@3CBA5
	mov	word ptr [bp-0Dh], ax	;@3CBA9
@@15:	mov	word ptr [bp-0Ah], 0	;@3CBAC
	cmp	byte ptr [bp-7], 0	;@3CBB1
	je	@@16	;@3CBB5
	push	si	;@3CBB7
	push	cs	;@3CBB8
	call	EXPAND_SPECIAL_MEMBER_BODY	;@3CBB9
	jmp	short @@17	;@3CBBC
@@16:	mov	bx, word ptr ds:[65B4h]	;@3CBBE
	mov	es, word ptr ds:[7A46h]	;@3CBC2
	inc	word ptr es:[bx+2]	;@3CBC6
	push	si	;@3CBCA
	push	ss	;@3CBCB
	lea	ax, [bp-0Eh]	;@3CBCC
	push	ax	;@3CBCF
	push	cs	;@3CBD0
	call	REPLAY_FUNCTION_BODY	;@3CBD1
@@17:	mov	word ptr [bp-2], ax	;@3CBD4
	push	si	;@3CBD7
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@3CBD8
	cmp	byte ptr [bp-0Bh], 0	;@3CBDD
	je	@@18	;@3CBE1
	mov	ax, 18h	;@3CBE3
	push	ax	;@3CBE6
	push	word ptr [bp-2]	;@3CBE7
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@3CBEA
	jmp	short @@19	;@3CBEF
@@18:	push	word ptr [bp-2]	;@3CBF1
	push	cs	;@3CBF4
	call	MAKE_RVALUE	;@3CBF5
@@19:	mov	word ptr [bp-2], ax	;@3CBF8
	push	word ptr [bp-2]	;@3CBFB
	xor	ax, ax	;@3CBFE
	push	ax	;@3CC00
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@3CC01
	mov	si, ax	;@3CC06
	mov	ax, word ptr [bp-10h]	;@3CC08
	mov	word ptr ds:[6654h], ax	;@3CC0B
	mov	ax, word ptr [bp-12h]	;@3CC0E
	mov	word ptr ds:[60F8h], ax	;@3CC11
	mov	ax, word ptr [bp-14h]	;@3CC14
	mov	word ptr ds:[60FAh], ax	;@3CC17
	mov	ax, word ptr [bp-16h]	;@3CC1A
	mov	word ptr ds:[612Ch], ax	;@3CC1D
	mov	ax, word ptr [bp-1Ah]	;@3CC20
	mov	word ptr ds:[612Eh], ax	;@3CC23
	mov	al, byte ptr [bp-17h]	;@3CC26
	mov	byte ptr ds:[6130h], al	;@3CC29
	mov	al, byte ptr [bp-18h]	;@3CC2C
	mov	byte ptr ds:[6131h], al	;@3CC2F
	mov	ax, word ptr [bp-1Ch]	;@3CC32
	mov	word ptr ds:[6132h], ax	;@3CC35
	dec	word ptr ds:[64B0h]	;@3CC38
	mov	ax, word ptr ds:[64CAh]	;@3CC3C
	mov	word ptr [bp-6], ax	;@3CC3F
	mov	es, word ptr ds:[6606h]	;@3CC42
	mov	bx, word ptr ds:[64CAh]	;@3CC46
	mov	ax, word ptr es:[bx]	;@3CC4A
	mov	word ptr ds:[64CAh], ax	;@3CC4D
	push	word ptr [bp-6]	;@3CC50
	db	9Ah, 0D9h, 0, 28h, 3	; lcall 0x328, 0xd9	;@3CC53
@@20:	mov	ax, si	;@3CC58
	pop	di	;@3CC5A
	pop	si	;@3CC5B
	mov	sp, bp	;@3CC5C
	pop	bp	;@3CC5E
	retf	2	;@3CC5F
O093	ends

G3CC62	segment byte public 'CODE'
	db	0E1h, 3, 0D5h, 3, 0D0h, 3, 99h, 3, 72h, 3, 60h, 3, 4Ah, 3, 31h	;@3CC62
	db	3, 4, 3, 9Ah, 2, 5, 2, 0AEh, 1, 99h, 1, 90h, 1, 7Eh, 1, 7, 1, 0F4h
	db	0, 6Dh, 0, 43h, 0, 2Fh, 0, 23h, 0, 1Ah, 0, 50h, 7, 3Dh, 7, 37h
	db	7, 2Ah, 7, 16h, 7, 0DFh, 6, 0D3h, 6, 0A3h, 6, 0E1h, 5, 0D5h, 5
	db	0A4h, 5, 1Eh, 5, 12h, 5, 7, 5, 0F8h, 4, 0F2h, 4, 0D3h, 4, 0C4h
	db	4, 0A7h, 4, 9Ah, 4, 93h, 4, 80h, 4, 77h, 4, 63h, 4, 5Bh, 4, 29h
	db	4, 1Ah, 4, 0DEh, 0Bh, 9Ch, 0Bh, 84h, 0Bh, 7Bh, 0Bh, 0EFh, 0Ah
	db	0B2h, 8, 90h, 8, 8Ah, 8, 5Dh, 8, 51h, 8, 0F9h, 0Fh, 0EAh, 0Fh
	db	0B0h, 0Fh, 7Dh, 0Fh, 77h, 0Fh, 3Ah, 0Fh, 26h, 0Fh, 20h, 0Fh, 3
	db	0Fh, 0F2h, 0Eh, 0ACh, 0Eh, 7Ch, 0Eh, 27h, 0Eh, 1Eh, 0Eh, 12h, 0Eh
	db	0Ch, 0Eh, 6, 0Eh, 0FAh, 0Dh, 0E8h, 0Dh, 0D8h, 0Dh, 4, 0Dh, 0DCh
	db	0Ch, 8Ch, 0Ch, 47h, 0Ch, 41h, 0Ch, 3Bh, 0Ch, 2Eh, 0Ch, 17h, 0Ch
	db	6, 0Ch, 0, 0Ch, 0CAh, 13h, 0ABh, 13h, 75h, 13h, 6Ah, 13h, 29h
	db	13h, 2, 13h, 0FAh, 12h, 0F0h, 12h, 0E6h, 12h, 0DAh, 12h, 0CEh
	db	12h, 0ACh, 12h, 94h, 12h, 7Ch, 12h, 28h, 12h, 10h, 12h, 2, 12h
	db	0C8h, 11h, 0B6h, 11h, 8Fh, 11h, 7Dh, 11h, 63h, 11h, 5Ch, 11h, 49h
	db	11h, 6, 11h, 0, 11h, 0E6h, 10h, 0DCh, 10h, 0D6h, 10h, 0ABh, 10h
	db	90h, 10h, 78h, 10h, 0Fh, 10h, 6, 16h, 0B4h, 15h, 9Dh, 15h, 8Bh
	db	15h, 1Eh, 15h, 15h, 15h, 0Ah, 15h, 2Ah, 14h, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G3CC62	ends

O096	segment para public 'CODE'
	assume	cs:O096
L3CD80:	push	bp	;@3CD80
	mov	bp, sp	;@3CD81
	sub	sp, 4	;@3CD83
	les	bx, dword ptr [bp+0Eh]	;@3CD86
	mov	ax, word ptr es:[bx+2]	;@3CD89
	mov	dx, word ptr es:[bx]	;@3CD8D
	les	bx, dword ptr [bp+0Ah]	;@3CD90
	push	ax	;@3CD93
	mov	ax, word ptr es:[bx]	;@3CD94
	add	ax, 7	;@3CD97
	sar	ax, 1	;@3CD9A
	sar	ax, 1	;@3CD9C
	sar	ax, 1	;@3CD9E
	push	dx	;@3CDA0
	cwd	;@3CDA1
	pop	bx	;@3CDA2
	add	bx, ax	;@3CDA3
	pop	ax	;@3CDA5
	adc	ax, dx	;@3CDA6
	mov	word ptr [bp-2], ax	;@3CDA8
	mov	word ptr [bp-4], bx	;@3CDAB
	cmp	word ptr [bp+14h], 0	;@3CDAE
	db	7Ch, 28h	; jl @@2	;@3CDB2
	jg	@@1	;@3CDB4
	cmp	word ptr [bp+12h], 1	;@3CDB6
	db	76h, 20h	; jbe @@2	;@3CDBA
@@1:	cmp	byte ptr ds:[1712h], 0	;@3CDBC
	db	74h, 19h	; je @@2	;@3CDC1
	mov	ax, word ptr [bp-2]	;@3CDC3
	mov	dx, word ptr [bp-4]	;@3CDC6
	add	dx, 1	;@3CDC9
	adc	ax, 0	;@3CDCC
	db	81h, 0E2h, 0FEh, 0FFh	; and dx, 0FFFEh	;@3CDCF
	db	25h, 0FFh, 0FFh	; and ax, 0FFFFh	;@3CDD3
	mov	word ptr [bp-2], ax	;@3CDD6
	mov	word ptr [bp-4], dx	;@3CDD9
@@2:	les	bx, dword ptr [bp+6]	;@3CDDC
	mov	ax, word ptr [bp-4]	;@3CDDF
	mov	word ptr es:[bx], ax	;@3CDE2
	mov	ax, word ptr [bp-2]	;@3CDE5
	mov	dx, word ptr [bp-4]	;@3CDE8
	add	dx, word ptr [bp+12h]	;@3CDEB
	adc	ax, word ptr [bp+14h]	;@3CDEE
	les	bx, dword ptr [bp+0Eh]	;@3CDF1
	mov	word ptr es:[bx+2], ax	;@3CDF4
	mov	word ptr es:[bx], dx	;@3CDF8
	les	bx, dword ptr [bp+0Ah]	;@3CDFB
	mov	word ptr es:[bx], 0	;@3CDFE
	mov	sp, bp	;@3CE03
	pop	bp	;@3CE05
	retf	10h	;@3CE06
	push	bp	;@3CE09
	mov	bp, sp	;@3CE0A
	sub	sp, 4	;@3CE0C
	push	si	;@3CE0F
	push	di	;@3CE10
	les	bx, dword ptr [bp+12h]	;@3CE11
	mov	ax, word ptr es:[bx+2]	;@3CE14
	mov	dx, word ptr es:[bx]	;@3CE18
	mov	word ptr [bp-2], ax	;@3CE1B
	mov	word ptr [bp-4], dx	;@3CE1E
	les	bx, dword ptr [bp+0Eh]	;@3CE21
	mov	si, word ptr es:[bx]	;@3CE24
	mov	di, word ptr [bp+16h]	;@3CE27
	mov	ax, si	;@3CE2A
	add	ax, di	;@3CE2C
	cmp	ax, 10h	;@3CE2E
	jg	@@3	;@3CE31
	or	di, di	;@3CE33
	db	75h, 34h	; jne @@5	;@3CE35
@@3:	mov	ax, si	;@3CE37
	add	ax, 7	;@3CE39
	sar	ax, 1	;@3CE3C
	sar	ax, 1	;@3CE3E
	sar	ax, 1	;@3CE40
	cwd	;@3CE42
	add	word ptr [bp-4], ax	;@3CE43
	adc	word ptr [bp-2], dx	;@3CE46
	cmp	byte ptr ds:[1712h], 0	;@3CE49
	db	74h, 19h	; je @@4	;@3CE4E
	mov	ax, word ptr [bp-2]	;@3CE50
	mov	dx, word ptr [bp-4]	;@3CE53
	add	dx, 1	;@3CE56
	adc	ax, 0	;@3CE59
	db	81h, 0E2h, 0FEh, 0FFh	; and dx, 0FFFEh	;@3CE5C
	db	25h, 0FFh, 0FFh	; and ax, 0FFFFh	;@3CE60
	mov	word ptr [bp-2], ax	;@3CE63
	mov	word ptr [bp-4], dx	;@3CE66
@@4:	xor	si, si	;@3CE69
@@5:	cmp	si, 8	;@3CE6B
	jl	@@6	;@3CE6E
	add	word ptr [bp-4], 1	;@3CE70
	adc	word ptr [bp-2], 0	;@3CE74
	sub	si, 8	;@3CE78
@@6:	les	bx, dword ptr [bp+0Ah]	;@3CE7B
	mov	ax, word ptr [bp-4]	;@3CE7E
	mov	word ptr es:[bx], ax	;@3CE81
	les	bx, dword ptr [bp+6]	;@3CE84
	mov	word ptr es:[bx], si	;@3CE87
	mov	al, byte ptr ds:[1712h]	;@3CE8A
	cbw	;@3CE8D
	or	ax, ax	;@3CE8E
	je	@@8	;@3CE90
	mov	ax, si	;@3CE92
	add	ax, di	;@3CE94
	cmp	ax, 10h	;@3CE96
	jne	@@9	;@3CE99
	jmp	short @@8	;@3CE9B
@@7:	add	word ptr [bp-4], 1	;@3CE9D
	adc	word ptr [bp-2], 0	;@3CEA1
	sub	di, 8	;@3CEA5
@@8:	mov	ax, si	;@3CEA8
	add	ax, di	;@3CEAA
	cmp	ax, 8	;@3CEAC
	jge	@@7	;@3CEAF
@@9:	add	si, di	;@3CEB1
	les	bx, dword ptr [bp+12h]	;@3CEB3
	mov	ax, word ptr [bp-2]	;@3CEB6
	mov	dx, word ptr [bp-4]	;@3CEB9
	mov	word ptr es:[bx+2], ax	;@3CEBC
	mov	word ptr es:[bx], dx	;@3CEC0
	les	bx, dword ptr [bp+0Eh]	;@3CEC3
	mov	word ptr es:[bx], si	;@3CEC6
	pop	di	;@3CEC9
	pop	si	;@3CECA
	mov	sp, bp	;@3CECB
	pop	bp	;@3CECD
	retf	12h	;@3CECE
	push	bp	;@3CED1
	mov	bp, sp	;@3CED2
	sub	sp, 4	;@3CED4
	push	si	;@3CED7
	push	di	;@3CED8
	mov	di, word ptr [bp+6]	;@3CED9
	mov	es, word ptr ds:[662Ch]	;@3CEDC
	mov	bx, word ptr es:[di+4]	;@3CEE0
	mov	es, word ptr ds:[65B6h]	;@3CEE4
	mov	si, word ptr es:[bx+7]	;@3CEE8
	cmp	word ptr es:[si], 0Dh	;@3CEEC
	jne	@@10	;@3CEF0
	cmp	byte ptr es:[si+0Dh], 0Bh	;@3CEF2
	jne	@@10	;@3CEF7
	mov	bx, word ptr es:[si]	;@3CEF9
	test	byte ptr [bx+9EAh], 14h	;@3CEFC
	je	@@10	;@3CF01
	mov	bx, word ptr es:[si+7]	;@3CF03
	cmp	word ptr es:[bx], 12h	;@3CF07
	jne	@@10	;@3CF0B
	mov	si, word ptr ds:[6378h]	;@3CF0D
@@10:	push	si	;@3CF11
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@3CF12
	mov	word ptr [bp-2], ax	;@3CF17
	mov	es, word ptr ds:[65B6h]	;@3CF1A
	mov	bx, word ptr es:[si]	;@3CF1E
	mov	al, byte ptr [bx+9EAh]	;@3CF21
	mov	ah, 0	;@3CF25
	test	ax, 40h	;@3CF27
	je	@@11	;@3CF2A
	cmp	word ptr [bp-2], 4	;@3CF2C
	ja	@@12	;@3CF30
	cmp	word ptr [bp-2], 3	;@3CF32
	je	@@12	;@3CF36
	mov	al, byte ptr es:[si+2]	;@3CF38
	mov	ah, 0	;@3CF3C
	test	ax, 4	;@3CF3E
	jne	@@12	;@3CF41
@@11:	xor	ax, ax	;@3CF43
	jmp	short @@13	;@3CF45
@@12:	push	word ptr ds:[645Ch]	;@3CF47
	mov	bx, word ptr ds:[60FEh]	;@3CF4B
	mov	es, word ptr ds:[7A46h]	;@3CF4F
	push	word ptr es:[bx+4]	;@3CF53
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@3CF57
	push	ax	;@3CF5C
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@3CF5D
	mov	word ptr [bp-4], ax	;@3CF62
	mov	ax, 18h	;@3CF65
	push	ax	;@3CF68
	push	word ptr [bp-4]	;@3CF69
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@3CF6C
@@13:	pop	di	;@3CF71
	pop	si	;@3CF72
	mov	sp, bp	;@3CF73
	pop	bp	;@3CF75
	retf	2	;@3CF76
O096	ends
	end
