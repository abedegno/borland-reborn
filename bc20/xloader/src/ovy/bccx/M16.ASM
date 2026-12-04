	.286p
	locals

G1DB8C	segment byte public 'CODE'
	db	0F6h, 3, 0E8h, 3, 0CCh, 3, 0BDh, 3, 0B4h, 3, 9Eh, 3, 7Eh, 3, 77h	;@1DB8C
	db	3, 64h, 3, 50h, 3, 2Eh, 3, 27h, 3, 19h, 3, 0FDh, 2, 0DEh, 2, 0CBh
	db	2, 0A5h, 2, 9Eh, 2, 8Bh, 2, 74h, 2, 54h, 2, 4Dh, 2, 3Ah, 2, 19h
	db	2, 0FCh, 1, 0F5h, 1, 0E2h, 1, 0CBh, 1, 0B0h, 1, 8Fh, 1, 88h, 1
	db	78h, 1, 64h, 1, 4Fh, 1, 45h, 1, 14h, 1, 0F7h, 0, 0D3h, 0, 0AAh
	db	0, 99h, 0, 64h, 0, 39h, 0, 0Dh, 0, 26h, 6, 8, 6, 1, 6, 0F8h, 5
	db	7Bh, 5, 5Dh, 5, 37h, 5, 8, 5, 0F3h, 4, 0ECh, 4, 0D9h, 4, 0CDh
	db	4, 0B0h, 4, 0A7h, 4, 8Fh, 4, 89h, 4, 68h, 4, 42h, 4, 3Bh, 4, 28h
	db	4, 14h, 4, 0, 0, 0, 0
G1DB8C	ends

O059	segment para public 'CODE'
	assume	cs:O059
L1DC10:	push	bp	;@1DC10
	mov	bp, sp	;@1DC11
	push	si	;@1DC13
	push	di	;@1DC14
	mov	si, word ptr [bp+8]	;@1DC15
	mov	es, word ptr ds:[83A2h]	;@1DC18
	test	byte ptr es:[si+6], 1	;@1DC1C
	jne	@@1	;@1DC21
	cmp	word ptr es:[si+0Ah], 0	;@1DC23
	jne	@@2	;@1DC28
@@1:	jmp	short @@5	;@1DC2A
@@2:	mov	es, word ptr ds:[83A2h]	;@1DC2C
	mov	di, word ptr es:[si+0Ah]	;@1DC30
	mov	es, word ptr ds:[662Ch]	;@1DC34
	mov	ax, word ptr es:[di+4]	;@1DC38
	mov	es, word ptr ds:[83A2h]	;@1DC3C
	mov	word ptr es:[si+8], ax	;@1DC40
	cmp	byte ptr ds:[64BCh], 0	;@1DC44
	je	@@3	;@1DC49
	push	si	;@1DC4B
	push	word ptr [bp+6]	;@1DC4C
	db	9Ah, 34h, 0, 60h, 2	; lcall 0x260, 0x34	;@1DC4F
	jmp	short @@6	;@1DC54
@@3:	mov	es, word ptr ds:[662Ch]	;@1DC56
	mov	al, byte ptr es:[di+7]	;@1DC5A
	mov	ah, 0	;@1DC5E
	sar	ax, 1	;@1DC60
	sar	ax, 1	;@1DC62
	sar	ax, 1	;@1DC64
	cmp	ax, 0Fh	;@1DC66
	jne	@@4	;@1DC69
	push	si	;@1DC6B
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@1DC6C
	mov	es, word ptr ds:[662Ch]	;@1DC71
	push	word ptr es:[di+4]	;@1DC75
	mov	ax, word ptr es:[di+8]	;@1DC79
	cwd	;@1DC7D
	push	dx	;@1DC7E
	push	ax	;@1DC7F
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@1DC80
	mov	si, ax	;@1DC85
@@4:	mov	es, word ptr ds:[83A2h]	;@1DC87
	or	byte ptr es:[si+6], 1	;@1DC8B
@@5:	mov	ax, si	;@1DC90
@@6:	pop	di	;@1DC92
	pop	si	;@1DC93
	pop	bp	;@1DC94
	retf	4	;@1DC95
@@7:	inc	bp	;@1DC98
	push	bp	;@1DC99
	mov	bp, sp	;@1DC9A
	push	si	;@1DC9C
	mov	si, word ptr [bp+4]	;@1DC9D
	mov	es, word ptr ds:[83A2h]	;@1DCA0
	cmp	word ptr es:[si], 1	;@1DCA4
	jne	@@8	;@1DCA8
	mov	bx, word ptr es:[si+0Ah]	;@1DCAA
	mov	es, word ptr ds:[662Ch]	;@1DCAE
	mov	al, byte ptr es:[bx+7]	;@1DCB2
	mov	ah, 0	;@1DCB6
	sar	ax, 1	;@1DCB8
	sar	ax, 1	;@1DCBA
	sar	ax, 1	;@1DCBC
	cmp	ax, 6	;@1DCBE
	jne	@@8	;@1DCC1
	mov	es, word ptr ds:[83A2h]	;@1DCC3
	mov	bx, word ptr es:[si+0Ah]	;@1DCC7
	mov	es, word ptr ds:[662Ch]	;@1DCCB
	test	byte ptr es:[bx+6], 20h	;@1DCCF
	je	@@8	;@1DCD4
	mov	ax, 1	;@1DCD6
	jmp	short @@9	;@1DCD9
@@8:	xor	ax, ax	;@1DCDB
@@9:	pop	si	;@1DCDD
	pop	bp	;@1DCDE
	dec	bp	;@1DCDF
	ret	2	;@1DCE0
@@10:	inc	bp	;@1DCE3
	push	bp	;@1DCE4
	mov	bp, sp	;@1DCE5
	sub	sp, 0Ah	;@1DCE7
	push	si	;@1DCEA
	push	di	;@1DCEB
	mov	bx, word ptr [bp+6]	;@1DCEC
	mov	es, word ptr ds:[83A2h]	;@1DCEF
	push	word ptr es:[bx+0Ah]	;@1DCF3
	xor	ax, ax	;@1DCF7
	push	ax	;@1DCF9
	push	ax	;@1DCFA
	nop	;@1DCFB
	push	cs	;@1DCFC
	call	@@53	;@1DCFD
	push	ax	;@1DD00
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@1DD01
	mov	di, ax	;@1DD06
	cmp	byte ptr ds:[64BCh], 0	;@1DD08
	je	@@11	;@1DD0D
	push	di	;@1DD0F
	db	9Ah, 2Ah, 0, 60h, 2	; lcall 0x260, 0x2a	;@1DD10
	mov	di, ax	;@1DD15
@@11:	mov	es, word ptr ds:[83A2h]	;@1DD17
	mov	bx, word ptr es:[di+8]	;@1DD1B
	mov	es, word ptr ds:[65B6h]	;@1DD1F
	cmp	word ptr es:[bx], 0Ch	;@1DD23
	jne	@@12	;@1DD27
	mov	ax, 0FAh	;@1DD29
	jmp	short @@13	;@1DD2C
@@12:	mov	es, word ptr ds:[83A2h]	;@1DD2E
	mov	bx, word ptr es:[di+8]	;@1DD32
	mov	es, word ptr ds:[65B6h]	;@1DD36
	mov	bx, word ptr es:[bx]	;@1DD3A
	mov	al, byte ptr [bx+9EAh]	;@1DD3D
	mov	ah, 0	;@1DD41
	test	ax, 7	;@1DD43
	jne	@@14	;@1DD46
	mov	ax, 0FFh	;@1DD48
@@13:	push	ax	;@1DD4B
	push	di	;@1DD4C
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1DD4D
	mov	di, ax	;@1DD52
@@14:	mov	bx, word ptr [bp+6]	;@1DD54
	mov	es, word ptr ds:[83A2h]	;@1DD57
	mov	word ptr es:[bx+0Ah], di	;@1DD5B
	mov	si, word ptr es:[bx+0Ch]	;@1DD5F
	inc	word ptr ds:[65D8h]	;@1DD63
	push	word ptr es:[si+0Ah]	;@1DD67
	push	word ptr [bp+4]	;@1DD6B
	xor	ax, ax	;@1DD6E
	push	ax	;@1DD70
	nop	;@1DD71
	push	cs	;@1DD72
	call	@@53	;@1DD73
	mov	di, ax	;@1DD76
	mov	es, word ptr ds:[83A2h]	;@1DD78
	push	word ptr es:[si+0Ch]	;@1DD7C
	push	word ptr [bp+4]	;@1DD80
	xor	ax, ax	;@1DD83
	push	ax	;@1DD85
	nop	;@1DD86
	push	cs	;@1DD87
	call	@@53	;@1DD88
	mov	word ptr [bp-2], ax	;@1DD8B
	dec	word ptr ds:[65D8h]	;@1DD8E
	mov	es, word ptr ds:[83A2h]	;@1DD92
	mov	bx, word ptr es:[di+8]	;@1DD96
	mov	es, word ptr ds:[65B6h]	;@1DD9A
	mov	bx, word ptr es:[bx]	;@1DD9E
	test	byte ptr [bx+9EAh], 14h	;@1DDA1
	je	@@15	;@1DDA6
	mov	es, word ptr ds:[83A2h]	;@1DDA8
	mov	bx, word ptr es:[di+8]	;@1DDAC
	mov	es, word ptr ds:[65B6h]	;@1DDB0
	test	byte ptr es:[bx+2], 20h	;@1DDB4
	je	@@15	;@1DDB9
	mov	bx, word ptr [bp-2]	;@1DDBB
	mov	es, word ptr ds:[83A2h]	;@1DDBE
	mov	bx, word ptr es:[bx+8]	;@1DDC2
	mov	es, word ptr ds:[65B6h]	;@1DDC6
	mov	bx, word ptr es:[bx]	;@1DDCA
	test	byte ptr [bx+9EAh], 14h	;@1DDCD
	je	@@15	;@1DDD2
	mov	bx, word ptr [bp-2]	;@1DDD4
	mov	es, word ptr ds:[83A2h]	;@1DDD7
	mov	bx, word ptr es:[bx+8]	;@1DDDB
	mov	es, word ptr ds:[65B6h]	;@1DDDF
	test	byte ptr es:[bx+2], 20h	;@1DDE3
	je	@@15	;@1DDE8
	push	di	;@1DDEA
	call	@@7	;@1DDEB
	or	al, al	;@1DDEE
	jne	@@15	;@1DDF0
	push	word ptr [bp-2]	;@1DDF2
	call	@@7	;@1DDF5
	or	al, al	;@1DDF8
	je	@@16	;@1DDFA
@@15:	push	di	;@1DDFC
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@1DDFD
	mov	di, ax	;@1DE02
	push	word ptr [bp-2]	;@1DE04
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@1DE07
	mov	word ptr [bp-2], ax	;@1DE0C
@@16:	mov	es, word ptr ds:[83A2h]	;@1DE0F
	mov	word ptr es:[si+0Ah], di	;@1DE13
	mov	ax, word ptr [bp-2]	;@1DE17
	mov	word ptr es:[si+0Ch], ax	;@1DE1A
	or	di, di	;@1DE1E
	je	@@17	;@1DE20
	mov	bx, word ptr es:[di+8]	;@1DE22
	mov	es, word ptr ds:[65B6h]	;@1DE26
	cmp	word ptr es:[bx], 0Ch	;@1DE2A
	jne	@@18	;@1DE2E
@@17:	mov	ax, 1	;@1DE30
	jmp	short @@19	;@1DE33
@@18:	xor	ax, ax	;@1DE35
@@19:	mov	byte ptr [bp-3], al	;@1DE37
	cmp	word ptr [bp-2], 0	;@1DE3A
	je	@@20	;@1DE3E
	mov	bx, word ptr [bp-2]	;@1DE40
	mov	es, word ptr ds:[83A2h]	;@1DE43
	mov	bx, word ptr es:[bx+8]	;@1DE47
	mov	es, word ptr ds:[65B6h]	;@1DE4B
	cmp	word ptr es:[bx], 0Ch	;@1DE4F
	jne	@@21	;@1DE53
@@20:	mov	ax, 1	;@1DE55
	jmp	short @@22	;@1DE58
@@21:	xor	ax, ax	;@1DE5A
@@22:	mov	byte ptr [bp-4], al	;@1DE5C
	mov	es, word ptr ds:[83A2h]	;@1DE5F
	mov	ax, word ptr es:[di+8]	;@1DE63
	mov	word ptr [bp-0Ah], ax	;@1DE67
	cmp	byte ptr [bp-3], 0	;@1DE6A
	je	@@24	;@1DE6E
	cmp	byte ptr [bp-4], 0	;@1DE70
	je	@@24	;@1DE74
	mov	ax, word ptr ds:[64BAh]	;@1DE76
@@23:	mov	word ptr [bp-0Ah], ax	;@1DE79
	jmp	@@27	;@1DE7C
@@24:	mov	es, word ptr ds:[83A2h]	;@1DE7F
	mov	bx, word ptr [bp+6]	;@1DE83
	cmp	word ptr es:[bx], 25h	;@1DE86
	je	@@25	;@1DE8A
	mov	es, word ptr ds:[65B6h]	;@1DE8C
	mov	bx, word ptr [bp+4]	;@1DE90
	cmp	word ptr es:[bx], 0Ch	;@1DE93
	jne	@@25	;@1DE97
	mov	ax, word ptr ds:[64BAh]	;@1DE99
	mov	word ptr [bp-0Ah], ax	;@1DE9C
	push	word ptr ds:[64BAh]	;@1DE9F
	push	di	;@1DEA3
	xor	ax, ax	;@1DEA4
	push	ax	;@1DEA6
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@1DEA7
	mov	es, word ptr ds:[83A2h]	;@1DEAC
	mov	word ptr es:[si+0Ah], ax	;@1DEB0
	push	word ptr ds:[64BAh]	;@1DEB4
	push	word ptr [bp-2]	;@1DEB8
	xor	ax, ax	;@1DEBB
	push	ax	;@1DEBD
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@1DEBE
	mov	es, word ptr ds:[83A2h]	;@1DEC3
	mov	word ptr es:[si+0Ch], ax	;@1DEC7
	jmp	short @@27	;@1DECB
@@25:	mov	al, byte ptr [bp-3]	;@1DECD
	mov	ah, 0	;@1DED0
	or	ax, ax	;@1DED2
	jne	@@27	;@1DED4
	mov	al, byte ptr [bp-4]	;@1DED6
	mov	ah, 0	;@1DED9
	or	ax, ax	;@1DEDB
	jne	@@27	;@1DEDD
	mov	es, word ptr ds:[83A2h]	;@1DEDF
	mov	bx, word ptr es:[di+8]	;@1DEE3
	mov	es, word ptr ds:[65B6h]	;@1DEE7
	cmp	word ptr es:[bx], 15h	;@1DEEB
	jne	@@26	;@1DEEF
	mov	es, word ptr ds:[83A2h]	;@1DEF1
	push	word ptr es:[di+8]	;@1DEF5
	mov	bx, word ptr [bp-2]	;@1DEF9
	push	word ptr es:[bx+8]	;@1DEFC
	mov	ax, 1	;@1DF00
	push	ax	;@1DF03
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@1DF04
	or	al, al	;@1DF09
	je	@@26	;@1DF0B
	mov	es, word ptr ds:[83A2h]	;@1DF0D
	mov	ax, word ptr es:[di+8]	;@1DF11
	jmp	@@23	;@1DF15
@@26:	push	word ptr [bp+4]	;@1DF18
	push	si	;@1DF1B
	db	9Ah, 43h, 0, 0F8h, 1	; lcall 0x1f8, 0x43	;@1DF1C
	mov	si, ax	;@1DF21
	mov	es, word ptr ds:[83A2h]	;@1DF23
	mov	ax, word ptr es:[si+8]	;@1DF27
	mov	word ptr [bp-0Ah], ax	;@1DF2B
	mov	di, word ptr es:[si+0Ah]	;@1DF2E
	mov	ax, word ptr es:[si+0Ch]	;@1DF32
	mov	word ptr [bp-2], ax	;@1DF36
@@27:	mov	ax, word ptr [bp-0Ah]	;@1DF39
	cmp	ax, word ptr ds:[64BAh]	;@1DF3C
	jne	@@28	;@1DF40
	jmp	@@32	;@1DF42
@@28:	mov	es, word ptr ds:[83A2h]	;@1DF45
	mov	bx, word ptr [bp+6]	;@1DF49
	cmp	word ptr es:[bx], 25h	;@1DF4C
	je	@@29	;@1DF50
	jmp	@@32	;@1DF52
@@29:	mov	bx, word ptr es:[di+8]	;@1DF55
	mov	es, word ptr ds:[65B6h]	;@1DF59
	mov	bx, word ptr es:[bx]	;@1DF5D
	test	byte ptr [bx+9EAh], 14h	;@1DF60
	je	@@30	;@1DF65
	mov	bx, word ptr [bp-2]	;@1DF67
	mov	es, word ptr ds:[83A2h]	;@1DF6A
	mov	bx, word ptr es:[bx+8]	;@1DF6E
	mov	es, word ptr ds:[65B6h]	;@1DF72
	mov	bx, word ptr es:[bx]	;@1DF76
	test	byte ptr [bx+9EAh], 14h	;@1DF79
	je	@@30	;@1DF7E
	mov	es, word ptr ds:[83A2h]	;@1DF80
	mov	bx, word ptr es:[di+8]	;@1DF84
	mov	es, word ptr ds:[65B6h]	;@1DF88
	mov	ax, word ptr es:[bx+7]	;@1DF8C
	mov	word ptr [bp-6], ax	;@1DF90
	mov	bx, word ptr [bp-2]	;@1DF93
	mov	es, word ptr ds:[83A2h]	;@1DF96
	mov	bx, word ptr es:[bx+8]	;@1DF9A
	mov	es, word ptr ds:[65B6h]	;@1DF9E
	mov	ax, word ptr es:[bx+7]	;@1DFA2
	jmp	short @@31	;@1DFA6
@@30:	mov	es, word ptr ds:[83A2h]	;@1DFA8
	mov	ax, word ptr es:[di+8]	;@1DFAC
	mov	word ptr [bp-6], ax	;@1DFB0
	mov	bx, word ptr [bp-2]	;@1DFB3
	mov	ax, word ptr es:[bx+8]	;@1DFB6
@@31:	mov	word ptr [bp-8], ax	;@1DFBA
	push	word ptr [bp-6]	;@1DFBD
	push	word ptr [bp-8]	;@1DFC0
	mov	ax, 1	;@1DFC3
	push	ax	;@1DFC6
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@1DFC7
	mov	ah, 0	;@1DFCC
	or	ax, ax	;@1DFCE
	jne	@@32	;@1DFD0
	mov	ax, 97h	;@1DFD2
	push	ax	;@1DFD5
	push	word ptr [bp+6]	;@1DFD6
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1DFD9
	jmp	@@41	;@1DFDE
@@32:	mov	es, word ptr ds:[83A2h]	;@1DFE1
	mov	bx, word ptr [bp+6]	;@1DFE5
	mov	word ptr es:[bx], 25h	;@1DFE8
	mov	es, word ptr ds:[65B6h]	;@1DFED
	mov	bx, word ptr [bp-0Ah]	;@1DFF1
	mov	bx, word ptr es:[bx]	;@1DFF4
	test	byte ptr [bx+9EAh], 14h	;@1DFF7
	jne	@@33	;@1DFFC
	jmp	@@40	;@1DFFE
@@33:	mov	es, word ptr ds:[83A2h]	;@1E001
	mov	ax, word ptr es:[di+8]	;@1E005
	mov	word ptr [bp-6], ax	;@1E009
	mov	es, word ptr ds:[65B6h]	;@1E00C
	mov	bx, word ptr [bp-6]	;@1E010
	mov	bx, word ptr es:[bx]	;@1E013
	test	byte ptr [bx+9EAh], 14h	;@1E016
	je	@@35	;@1E01B
	mov	bx, word ptr [bp-6]	;@1E01D
	mov	bx, word ptr es:[bx+7]	;@1E020
	cmp	word ptr es:[bx], 12h	;@1E024
	jne	@@35	;@1E028
	mov	bx, word ptr [bp-6]	;@1E02A
	mov	bx, word ptr es:[bx+7]	;@1E02D
	test	byte ptr es:[bx+0Ch], 8	;@1E031
	je	@@34	;@1E036
	mov	bx, word ptr [bp-2]	;@1E038
	mov	es, word ptr ds:[83A2h]	;@1E03B
	mov	ax, word ptr es:[bx+8]	;@1E03F
	jmp	short @@38	;@1E043
@@34:	mov	ax, word ptr [bp-6]	;@1E045
	mov	word ptr [bp-0Ah], ax	;@1E048
	jmp	short @@39	;@1E04B
@@35:	mov	bx, word ptr [bp-6]	;@1E04D
	mov	es, word ptr ds:[65B6h]	;@1E050
	mov	ax, word ptr es:[bx+7]	;@1E054
	mov	word ptr [bp-6], ax	;@1E058
	mov	bx, word ptr [bp-2]	;@1E05B
	mov	es, word ptr ds:[83A2h]	;@1E05E
	mov	bx, word ptr es:[bx+8]	;@1E062
	mov	es, word ptr ds:[65B6h]	;@1E066
	mov	ax, word ptr es:[bx+7]	;@1E06A
	mov	word ptr [bp-8], ax	;@1E06E
	mov	bx, word ptr [bp-0Ah]	;@1E071
	push	word ptr es:[bx+7]	;@1E074
	mov	bx, word ptr [bp-6]	;@1E078
	mov	al, byte ptr es:[bx+2]	;@1E07B
	mov	bx, word ptr [bp-8]	;@1E07F
	or	al, byte ptr es:[bx+2]	;@1E082
	and	al, 2	;@1E086
	push	ax	;@1E088
	mov	bx, word ptr [bp-6]	;@1E089
	mov	al, byte ptr es:[bx+2]	;@1E08C
	mov	bx, word ptr [bp-8]	;@1E090
	or	al, byte ptr es:[bx+2]	;@1E093
	and	al, 1	;@1E097
	push	ax	;@1E099
	db	9Ah, 39h, 0, 40h, 2	; lcall 0x240, 0x39	;@1E09A
	mov	word ptr [bp-6], ax	;@1E09F
	push	word ptr [bp-6]	;@1E0A2
	mov	es, word ptr ds:[65B6h]	;@1E0A5
	mov	bx, word ptr [bp-0Ah]	;@1E0A9
	push	word ptr es:[bx]	;@1E0AC
	test	byte ptr es:[bx+2], 20h	;@1E0AF
	je	@@36	;@1E0B4
	mov	ax, 1	;@1E0B6
	jmp	short @@37	;@1E0B9
@@36:	xor	ax, ax	;@1E0BB
@@37:	push	ax	;@1E0BD
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@1E0BE
@@38:	mov	word ptr [bp-0Ah], ax	;@1E0C3
@@39:	mov	es, word ptr ds:[83A2h]	;@1E0C6
	mov	ax, word ptr [bp-0Ah]	;@1E0CA
	mov	word ptr es:[si+8], ax	;@1E0CD
@@40:	mov	bx, word ptr [bp+6]	;@1E0D1
	mov	es, word ptr ds:[83A2h]	;@1E0D4
	mov	ax, word ptr [bp-0Ah]	;@1E0D8
	mov	word ptr es:[bx+8], ax	;@1E0DB
	or	byte ptr es:[si+6], 1	;@1E0DF
	or	byte ptr es:[bx+6], 1	;@1E0E4
	mov	ax, word ptr [bp+6]	;@1E0E9
@@41:	pop	di	;@1E0EC
	pop	si	;@1E0ED
	mov	sp, bp	;@1E0EE
	pop	bp	;@1E0F0
	dec	bp	;@1E0F1
	ret	4	;@1E0F2
@@42:	inc	bp	;@1E0F5
	push	bp	;@1E0F6
	mov	bp, sp	;@1E0F7
	push	si	;@1E0F9
	push	di	;@1E0FA
	mov	si, word ptr [bp+6]	;@1E0FB
	xor	di, di	;@1E0FE
	cmp	byte ptr ds:[64BCh], 0	;@1E100
	je	@@43	;@1E105
	push	si	;@1E107
	push	word ptr [bp+4]	;@1E108
	db	9Ah, 2Fh, 0, 60h, 2	; lcall 0x260, 0x2f	;@1E10B
	jmp	short @@44	;@1E110
@@43:	xor	ax, ax	;@1E112
@@44:	mov	di, ax	;@1E114
	or	di, di	;@1E116
	jne	@@47	;@1E118
	mov	es, word ptr ds:[83A2h]	;@1E11A
	push	word ptr es:[si+0Ah]	;@1E11E
	push	word ptr es:[si+8]	;@1E122
	xor	ax, ax	;@1E126
	push	ax	;@1E128
	nop	;@1E129
	push	cs	;@1E12A
	call	@@53	;@1E12B
	mov	di, ax	;@1E12E
	mov	es, word ptr ds:[83A2h]	;@1E130
	mov	bx, word ptr es:[si+8]	;@1E134
	mov	es, word ptr ds:[65B6h]	;@1E138
	mov	bx, word ptr es:[bx]	;@1E13C
	test	byte ptr [bx+9EAh], 14h	;@1E13F
	je	@@45	;@1E144
	mov	es, word ptr ds:[83A2h]	;@1E146
	mov	bx, word ptr es:[si+8]	;@1E14A
	mov	es, word ptr ds:[65B6h]	;@1E14E
	test	byte ptr es:[bx+2], 20h	;@1E152
	jne	@@46	;@1E157
@@45:	push	di	;@1E159
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@1E15A
	mov	di, ax	;@1E15F
@@46:	mov	es, word ptr ds:[83A2h]	;@1E161
	mov	word ptr es:[si+0Ah], di	;@1E165
	push	si	;@1E169
	db	9Ah, 25h, 0, 0F8h, 1	; lcall 0x1f8, 0x25	;@1E16A
	mov	di, ax	;@1E16F
@@47:	mov	ax, di	;@1E171
	pop	di	;@1E173
	pop	si	;@1E174
	pop	bp	;@1E175
	dec	bp	;@1E176
	ret	4	;@1E177
@@48:	inc	bp	;@1E17A
	push	bp	;@1E17B
	mov	bp, sp	;@1E17C
	sub	sp, 4	;@1E17E
	push	si	;@1E181
	push	di	;@1E182
	mov	si, word ptr [bp+6]	;@1E183
	mov	di, word ptr [bp+4]	;@1E186
	or	di, di	;@1E189
	je	@@49	;@1E18B
	mov	es, word ptr ds:[65B6h]	;@1E18D
	mov	bx, word ptr es:[di]	;@1E191
	mov	al, byte ptr [bx+9EAh]	;@1E194
	mov	ah, 0	;@1E198
	test	ax, 1	;@1E19A
	je	@@49	;@1E19D
	cmp	word ptr es:[di], 5	;@1E19F
	jge	@@49	;@1E1A3
	mov	es, word ptr ds:[83A2h]	;@1E1A5
	mov	bx, word ptr es:[si+8]	;@1E1A9
	mov	es, word ptr ds:[65B6h]	;@1E1AD
	cmp	word ptr es:[bx], 5	;@1E1B1
	je	@@50	;@1E1B5
@@49:	jmp	short @@52	;@1E1B7
@@50:	mov	es, word ptr ds:[83A2h]	;@1E1B9
	push	word ptr es:[si+0Ch]	;@1E1BD
	push	word ptr es:[si+0Ah]	;@1E1C1
	mov	es, word ptr ds:[65B6h]	;@1E1C5
	push	word ptr es:[di]	;@1E1C9
	call	dword ptr ds:[830Ch]	;@1E1CC
	mov	word ptr [bp-2], dx	;@1E1D0
	mov	word ptr [bp-4], ax	;@1E1D3
	mov	es, word ptr ds:[83A2h]	;@1E1D6
	mov	ax, word ptr es:[si+0Ch]	;@1E1DA
	mov	dx, word ptr es:[si+0Ah]	;@1E1DE
	cmp	ax, word ptr [bp-2]	;@1E1E2
	jne	@@51	;@1E1E5
	cmp	dx, word ptr [bp-4]	;@1E1E7
	jne	@@51	;@1E1EA
	mov	word ptr es:[si+8], di	;@1E1EC
@@51:	mov	es, word ptr ds:[83A2h]	;@1E1F0
	or	byte ptr es:[si+6], 1	;@1E1F4
@@52:	mov	ax, si	;@1E1F9
	pop	di	;@1E1FB
	pop	si	;@1E1FC
	mov	sp, bp	;@1E1FD
	pop	bp	;@1E1FF
	dec	bp	;@1E200
	ret	4	;@1E201
@@53:	push	bp	;@1E204
	mov	bp, sp	;@1E205
	sub	sp, 6	;@1E207
	push	si	;@1E20A
	push	di	;@1E20B
	mov	si, word ptr [bp+0Ah]	;@1E20C
	mov	di, word ptr [bp+6]	;@1E20F
	cmp	sp, 912Ch	;@1E212
	jae	@@54	;@1E216
	mov	ax, 6	;@1E218
	push	ax	;@1E21B
	db	9Ah, 0C6h, 0, 20h, 0	; lcall 0x20, 0xc6	;@1E21C
	pop	cx	;@1E221
@@54:	or	si, si	;@1E222
	je	@@55	;@1E224
	mov	es, word ptr ds:[83A2h]	;@1E226
	test	byte ptr es:[si+6], 1	;@1E22A
	je	@@56	;@1E22F
	cmp	word ptr es:[si], 2	;@1E231
	je	@@56	;@1E235
@@55:	jmp	@@73	;@1E237
@@56:	mov	es, word ptr ds:[83A2h]	;@1E23A
	mov	bx, word ptr es:[si]	;@1E23E
	dec	bx	;@1E241
	cmp	bx, 49h	;@1E242
	jbe	@@57	;@1E245
	jmp	@@72	;@1E247
@@57:	shl	bx, 1	;@1E24A
	jmp	word ptr cs:[bx+8EEh]	;@1E24C
	push	si	;@1E251
	push	di	;@1E252
	mov	es, word ptr ds:[65B6h]	;@1E253
	mov	bx, word ptr [bp+8]	;@1E257
	mov	bx, word ptr es:[bx]	;@1E25A
	test	byte ptr [bx+9EAh], 14h	;@1E25D
	je	@@58	;@1E262
	mov	bx, word ptr [bp+8]	;@1E264
	test	byte ptr es:[bx+2], 20h	;@1E267
	je	@@58	;@1E26C
	mov	ax, 1	;@1E26E
	jmp	short @@59	;@1E271
@@58:	xor	ax, ax	;@1E273
@@59:	push	ax	;@1E275
	db	9Ah, 2Ah, 0, 0F0h, 1	; lcall 0x1f0, 0x2a	;@1E276
@@60:	jmp	@@71	;@1E27B
	push	si	;@1E27E
	push	di	;@1E27F
	push	word ptr [bp+8]	;@1E280
	db	9Ah, 25h, 0, 0F0h, 1	; lcall 0x1f0, 0x25	;@1E283
	jmp	@@60	;@1E288
	push	si	;@1E28A
	push	di	;@1E28B
	db	9Ah, 39h, 0, 0F0h, 1	; lcall 0x1f0, 0x39	;@1E28C
	jmp	@@71	;@1E291
	push	si	;@1E294
	push	di	;@1E295
	push	word ptr [bp+8]	;@1E296
	db	9Ah, 20h, 0, 0F0h, 1	; lcall 0x1f0, 0x20	;@1E299
	jmp	@@60	;@1E29E
	push	si	;@1E2A0
	push	di	;@1E2A1
	push	word ptr [bp+8]	;@1E2A2
	db	9Ah, 34h, 0, 0F0h, 1	; lcall 0x1f0, 0x34	;@1E2A5
	jmp	@@60	;@1E2AA
	push	si	;@1E2AC
	push	di	;@1E2AD
	db	9Ah, 2Fh, 0, 0F0h, 1	; lcall 0x1f0, 0x2f	;@1E2AE
	jmp	@@71	;@1E2B3
	push	si	;@1E2B6
	push	di	;@1E2B7
	db	9Ah, 5Ch, 0, 0E0h, 1	; lcall 0x1e0, 0x5c	;@1E2B8
	jmp	@@71	;@1E2BD
	push	si	;@1E2C0
	mov	al, 0	;@1E2C1
	push	ax	;@1E2C3
	db	9Ah, 4Dh, 0, 0E0h, 1	; lcall 0x1e0, 0x4d	;@1E2C4
	jmp	@@71	;@1E2C9
	push	si	;@1E2CC
	db	9Ah, 43h, 0, 68h, 2	; lcall 0x268, 0x43	;@1E2CD
	jmp	@@64	;@1E2D2
	push	si	;@1E2D5
	push	di	;@1E2D6
	mov	ax, 3Bh	;@1E2D7
	jmp	short @@61	;@1E2DA
	push	si	;@1E2DC
	push	di	;@1E2DD
	mov	ax, 3Ch	;@1E2DE
@@61:	push	ax	;@1E2E1
	db	9Ah, 66h, 0, 0E0h, 1	; lcall 0x1e0, 0x66	;@1E2E2
	jmp	@@60	;@1E2E7
	push	si	;@1E2E9
	push	di	;@1E2EA
	push	word ptr [bp+8]	;@1E2EB
	mov	ax, 3	;@1E2EE
	jmp	short @@62	;@1E2F1
	push	si	;@1E2F3
	push	di	;@1E2F4
	push	word ptr [bp+8]	;@1E2F5
	mov	ax, 1	;@1E2F8
@@62:	push	ax	;@1E2FB
	db	9Ah, 48h, 0, 0E0h, 1	; lcall 0x1e0, 0x48	;@1E2FC
	jmp	@@71	;@1E301
	push	si	;@1E304
	push	di	;@1E305
	db	9Ah, 57h, 0, 0E0h, 1	; lcall 0x1e0, 0x57	;@1E306
	jmp	@@71	;@1E30B
	push	si	;@1E30E
	push	di	;@1E30F
	push	word ptr [bp+8]	;@1E310
	db	9Ah, 2Fh, 0, 0E0h, 1	; lcall 0x1e0, 0x2f	;@1E313
	jmp	@@60	;@1E318
	push	si	;@1E31B
	push	di	;@1E31C
	push	word ptr [bp+8]	;@1E31D
	db	9Ah, 3Eh, 0, 0E0h, 1	; lcall 0x1e0, 0x3e	;@1E320
	jmp	@@60	;@1E325
	push	si	;@1E328
	push	di	;@1E329
	db	9Ah, 20h, 0, 0E0h, 1	; lcall 0x1e0, 0x20	;@1E32A
	jmp	@@71	;@1E32F
	push	si	;@1E332
	push	di	;@1E333
	db	9Ah, 2Ah, 0, 0E0h, 1	; lcall 0x1e0, 0x2a	;@1E334
	jmp	@@71	;@1E339
	push	si	;@1E33C
	db	9Ah, 34h, 0, 0E0h, 1	; lcall 0x1e0, 0x34	;@1E33D
	jmp	short @@64	;@1E342
	push	si	;@1E344
	db	9Ah, 43h, 0, 0E0h, 1	; lcall 0x1e0, 0x43	;@1E345
	jmp	short @@64	;@1E34A
	push	si	;@1E34C
	push	di	;@1E34D
	mov	ax, 7	;@1E34E
	jmp	short @@63	;@1E351
	push	si	;@1E353
	push	di	;@1E354
	mov	ax, 1	;@1E355
@@63:	push	ax	;@1E358
	db	9Ah, 39h, 0, 0E0h, 1	; lcall 0x1e0, 0x39	;@1E359
	jmp	@@60	;@1E35E
	push	si	;@1E361
	push	di	;@1E362
	push	word ptr [bp+8]	;@1E363
	db	9Ah, 61h, 0, 0E0h, 1	; lcall 0x1e0, 0x61	;@1E366
	jmp	@@60	;@1E36B
	push	si	;@1E36E
	db	9Ah, 25h, 0, 68h, 2	; lcall 0x268, 0x25	;@1E36F
	jmp	short @@64	;@1E374
	push	si	;@1E376
	db	9Ah, 2Ah, 0, 68h, 2	; lcall 0x268, 0x2a	;@1E377
	jmp	short @@64	;@1E37C
	push	si	;@1E37E
	db	9Ah, 25h, 0, 0E0h, 1	; lcall 0x1e0, 0x25	;@1E37F
@@64:	jmp	@@71	;@1E384
	push	si	;@1E387
	push	di	;@1E388
	db	9Ah, 25h, 0, 0E8h, 1	; lcall 0x1e8, 0x25	;@1E389
	jmp	@@71	;@1E38E
	push	si	;@1E391
	push	di	;@1E392
	call	@@42	;@1E393
	jmp	@@71	;@1E396
	push	si	;@1E399
	push	di	;@1E39A
	db	9Ah, 20h, 0, 60h, 2	; lcall 0x260, 0x20	;@1E39B
	jmp	@@71	;@1E3A0
	push	si	;@1E3A3
	push	word ptr [bp+8]	;@1E3A4
	call	@@10	;@1E3A7
	jmp	@@71	;@1E3AA
	mov	es, word ptr ds:[83A2h]	;@1E3AD
	push	word ptr es:[si+0Ah]	;@1E3B1
	xor	ax, ax	;@1E3B5
	push	ax	;@1E3B7
	push	ax	;@1E3B8
	push	cs	;@1E3B9
	call	@@53	;@1E3BA
	mov	word ptr [bp-4], ax	;@1E3BD
	mov	es, word ptr ds:[83A2h]	;@1E3C0
	mov	word ptr es:[si+0Ah], ax	;@1E3C4
	mov	bx, word ptr [bp-4]	;@1E3C8
	cmp	word ptr es:[bx], 3Bh	;@1E3CB
	jne	@@65	;@1E3CF
	mov	bx, word ptr es:[bx+0Ch]	;@1E3D1
	cmp	word ptr es:[bx], 39h	;@1E3D5
	jne	@@65	;@1E3D9
	mov	bx, word ptr [bp-4]	;@1E3DB
	mov	bx, word ptr es:[bx+0Ch]	;@1E3DE
	test	byte ptr es:[bx+6], 4	;@1E3E2
	je	@@65	;@1E3E7
	mov	ax, 100h	;@1E3E9
	jmp	short @@69	;@1E3EC
@@65:	mov	es, word ptr ds:[83A2h]	;@1E3EE
	mov	bx, word ptr [bp-4]	;@1E3F2
	cmp	word ptr es:[bx], 0	;@1E3F5
	jne	@@66	;@1E3F9
	push	si	;@1E3FB
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@1E3FC
	mov	si, word ptr [bp-4]	;@1E401
	jmp	@@72	;@1E404
@@66:	mov	bx, word ptr [bp-4]	;@1E407
	mov	es, word ptr ds:[83A2h]	;@1E40A
	mov	ax, word ptr es:[bx+8]	;@1E40E
	mov	word ptr [bp-6], ax	;@1E412
	mov	es, word ptr ds:[65B6h]	;@1E415
	mov	bx, word ptr [bp-6]	;@1E419
	mov	bx, word ptr es:[bx]	;@1E41C
	test	byte ptr [bx+9EAh], 14h	;@1E41F
	je	@@67	;@1E424
	mov	bx, word ptr [bp-6]	;@1E426
	test	byte ptr es:[bx+2], 20h	;@1E429
	je	@@67	;@1E42E
	mov	ax, word ptr es:[bx+7]	;@1E430
	mov	word ptr [bp-6], ax	;@1E434
@@67:	mov	es, word ptr ds:[83A2h]	;@1E437
	mov	bx, word ptr [bp-4]	;@1E43B
	cmp	word ptr es:[bx], 3Bh	;@1E43E
	jne	@@68	;@1E442
	mov	bx, word ptr es:[bx+0Ch]	;@1E444
	test	byte ptr es:[bx+6], 4	;@1E448
	je	@@68	;@1E44D
	mov	ax, 100h	;@1E44F
	push	ax	;@1E452
	push	si	;@1E453
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1E454
	mov	si, ax	;@1E459
@@68:	mov	es, word ptr ds:[65B6h]	;@1E45B
	mov	bx, word ptr [bp-6]	;@1E45F
	cmp	word ptr es:[bx], 12h	;@1E462
	jne	@@70	;@1E466
	mov	ax, 101h	;@1E468
@@69:	push	ax	;@1E46B
	push	si	;@1E46C
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1E46D
	jmp	short @@71	;@1E472
@@70:	push	word ptr ds:[66B4h]	;@1E474
	push	word ptr [bp-6]	;@1E478
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1E47B
	push	dx	;@1E480
	push	ax	;@1E481
	mov	es, word ptr ds:[65B6h]	;@1E482
	mov	bx, word ptr ds:[66B4h]	;@1E486
	push	word ptr es:[bx]	;@1E48A
	call	dword ptr ds:[830Ch]	;@1E48D
	push	dx	;@1E491
	push	ax	;@1E492
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@1E493
	mov	word ptr [bp-2], ax	;@1E498
	push	si	;@1E49B
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@1E49C
	mov	si, word ptr [bp-2]	;@1E4A1
	push	word ptr [bp-6]	;@1E4A4
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1E4A7
	or	ax, dx	;@1E4AC
	jne	@@72	;@1E4AE
	mov	ax, 108h	;@1E4B0
	push	ax	;@1E4B3
	push	si	;@1E4B4
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1E4B5
	mov	si, ax	;@1E4BA
	jmp	short @@72	;@1E4BC
	mov	es, word ptr ds:[83A2h]	;@1E4BE
	mov	bx, word ptr es:[si+0Ah]	;@1E4C2
	mov	es, word ptr ds:[7AC0h]	;@1E4C6
	mov	ax, word ptr es:[bx+8]	;@1E4CA
	mov	es, word ptr ds:[83A2h]	;@1E4CE
	mov	word ptr es:[si+8], ax	;@1E4D2
	jmp	short @@72	;@1E4D6
	push	si	;@1E4D8
	push	word ptr [bp+8]	;@1E4D9
	push	cs	;@1E4DC
	call	L1DC10	;@1E4DD
	jmp	short @@71	;@1E4E0
	push	si	;@1E4E2
	push	word ptr [bp+8]	;@1E4E3
	call	@@48	;@1E4E6
@@71:	mov	si, ax	;@1E4E9
@@72:	mov	es, word ptr ds:[83A2h]	;@1E4EB
	or	byte ptr es:[si+6], 1	;@1E4EF
@@73:	mov	ax, si	;@1E4F4
	pop	di	;@1E4F6
	pop	si	;@1E4F7
	mov	sp, bp	;@1E4F8
	pop	bp	;@1E4FA
	retf	6	;@1E4FB
	db	0C8h, 8, 0D2h, 8, 0DBh, 8, 0DBh, 8, 0DBh, 8, 0DBh, 8, 0DBh, 8	;@1E4FE
	db	0FEh, 6, 0Bh, 7, 0D9h, 6, 0D9h, 6, 0E3h, 6, 0F4h, 6, 0F4h, 6, 0E3h
	db	6, 0E3h, 6, 0E3h, 6, 2Ch, 7, 3Ch, 7, 3Ch, 7, 3Ch, 7, 3Ch, 7, 43h
	db	7, 43h, 7, 43h, 7, 43h, 7, 43h, 7, 43h, 7, 22h, 7, 22h, 7, 22h
	db	7, 22h, 7, 22h, 7, 22h, 7, 0DBh, 8, 0DBh, 8, 93h, 7, 0DBh, 8, 18h
	db	7, 18h, 7, 0DBh, 8, 51h, 7, 0DBh, 8, 0DBh, 8, 0DBh, 8, 84h, 6
	db	90h, 6, 9Ch, 6, 41h, 6, 6Eh, 6, 0DBh, 8, 0DBh, 8, 81h, 7, 77h
	db	7, 89h, 7, 0DBh, 8, 0DBh, 8, 0A6h, 6, 0B0h, 6, 0BCh, 6, 0C5h, 6
	db	0CCh, 6, 7Ah, 6, 7Ah, 6, 5Eh, 7, 6Eh, 6, 66h, 7, 9Dh, 7, 93h, 7
	db	6Eh, 7, 34h, 7, 0DBh, 8, 84h, 6, 0AEh, 8
	push	bp	;@1E592
	mov	bp, sp	;@1E593
	push	si	;@1E595
	push	di	;@1E596
	mov	di, word ptr [bp+6]	;@1E597
	push	word ptr [bp+8]	;@1E59A
	push	di	;@1E59D
	xor	ax, ax	;@1E59E
	push	ax	;@1E5A0
	push	cs	;@1E5A1
	call	@@53	;@1E5A2
	mov	si, ax	;@1E5A5
	cmp	di, word ptr ds:[64BAh]	;@1E5A7
	je	@@74	;@1E5AB
	push	si	;@1E5AD
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@1E5AE
	mov	si, ax	;@1E5B3
@@74:	mov	ax, si	;@1E5B5
	pop	di	;@1E5B7
	pop	si	;@1E5B8
	pop	bp	;@1E5B9
	retf	4	;@1E5BA
O059	ends

G1E5BD	segment byte public 'CODE'
	db	0CCh, 3, 0BAh, 3, 0Fh, 3, 0F7h, 2, 0B1h, 2, 9Ah, 2, 0FAh, 1, 0F0h	;@1E5BD
	db	1, 40h, 1, 3, 1, 0F4h, 0, 73h, 0, 5Fh, 0, 42h, 0, 0EFh, 7, 8Eh
	db	7, 7Ch, 7, 72h, 7, 6Ah, 7, 62h, 7, 59h, 7, 4Ch, 7, 38h, 7, 30h
	db	7, 27h, 7, 1Dh, 7, 13h, 7, 6, 7, 0F9h, 6, 0EFh, 6, 0D5h, 6, 0C0h
	db	6, 0B7h, 6, 0ABh, 6, 0A1h, 6, 98h, 6, 8Ch, 6, 7Fh, 6, 76h, 6, 69h
	db	6, 0Fh, 6, 5Dh, 5, 4Dh, 5, 0FEh, 4, 0B1h, 4, 8Dh, 4, 0A1h, 9, 0A8h
	db	8, 9Ah, 8, 8Fh, 8, 86h, 8, 6Eh, 8, 60h, 8, 47h, 8, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G1E5BD	ends

O060	segment para public 'CODE'
	assume	cs:O060
SCALE_BY_ELEMENT_SIZE:	inc	bp	;@1E640
	push	bp	;@1E641
	mov	bp, sp	;@1E642
	push	si	;@1E644
	push	di	;@1E645
	mov	di, word ptr [bp+4]	;@1E646
	push	word ptr [bp+0Ch]	;@1E649
	push	word ptr [bp+6]	;@1E64C
	push	di	;@1E64F
	push	word ptr [bp+0Ah]	;@1E650
	push	word ptr [bp+8]	;@1E653
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@1E656
	push	ax	;@1E65B
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@1E65C
	mov	si, ax	;@1E661
	add	ax, 14h	;@1E663
	push	word ptr ds:[83A2h]	;@1E666
	push	ax	;@1E66A
	mov	ax, word ptr [bp+6]	;@1E66B
	add	ax, 14h	;@1E66E
	push	word ptr ds:[83A2h]	;@1E671
	push	ax	;@1E675
	mov	cx, 6	;@1E676
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@1E679
	mov	es, word ptr ds:[83A2h]	;@1E67E
	mov	ax, word ptr es:[si+0Ch]	;@1E682
	add	ax, 14h	;@1E686
	push	word ptr ds:[83A2h]	;@1E689
	push	ax	;@1E68D
	mov	ax, si	;@1E68E
	add	ax, 14h	;@1E690
	push	word ptr ds:[83A2h]	;@1E693
	push	ax	;@1E697
	mov	cx, 6	;@1E698
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@1E69B
	push	di	;@1E6A0
	push	di	;@1E6A1
	push	si	;@1E6A2
	db	9Ah, 2Fh, 0, 0F8h, 1	; lcall 0x1f8, 0x2f	;@1E6A3
	push	ax	;@1E6A8
	xor	ax, ax	;@1E6A9
	push	ax	;@1E6AB
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@1E6AC
	mov	si, ax	;@1E6B1
	mov	es, word ptr ds:[83A2h]	;@1E6B3
	or	byte ptr es:[si+6], 1	;@1E6B7
	pop	di	;@1E6BC
	pop	si	;@1E6BD
	pop	bp	;@1E6BE
	dec	bp	;@1E6BF
	ret	0Ah	;@1E6C0
CHECK_OPERAND_KINDS:	inc	bp	;@1E6C3
	push	bp	;@1E6C4
	mov	bp, sp	;@1E6C5
	dec	sp	;@1E6C7
	dec	sp	;@1E6C8
	push	si	;@1E6C9
	push	di	;@1E6CA
	mov	bx, word ptr [bp+6]	;@1E6CB
	mov	es, word ptr ds:[83A2h]	;@1E6CE
	mov	bx, word ptr es:[bx+0Ah]	;@1E6D2
	mov	bx, word ptr es:[bx+8]	;@1E6D6
	mov	es, word ptr ds:[65B6h]	;@1E6DA
	mov	si, word ptr es:[bx]	;@1E6DE
	mov	bx, word ptr [bp+6]	;@1E6E1
	mov	es, word ptr ds:[83A2h]	;@1E6E4
	mov	bx, word ptr es:[bx+0Ch]	;@1E6E8
	mov	bx, word ptr es:[bx+8]	;@1E6EC
	mov	es, word ptr ds:[65B6h]	;@1E6F0
	mov	di, word ptr es:[bx]	;@1E6F4
	mov	al, byte ptr [si+9EAh]	;@1E6F7
	mov	ah, 0	;@1E6FB
	test	word ptr [bp+4], ax	;@1E6FD
	je	@@1	;@1E700
	mov	al, byte ptr [di+9EAh]	;@1E702
	mov	ah, 0	;@1E706
	test	word ptr [bp+4], ax	;@1E708
	je	@@1	;@1E70B
	mov	al, 1	;@1E70D
	jmp	@@10	;@1E70F
@@1:	mov	al, byte ptr [si+9EAh]	;@1E712
	mov	ah, 0	;@1E716
	test	word ptr [bp+4], ax	;@1E718
	jne	@@5	;@1E71B
	test	byte ptr [si+9EAh], 14h	;@1E71D
	je	@@2	;@1E722
	mov	ax, 13h	;@1E724
	jmp	short @@4	;@1E727
@@2:	test	byte ptr [si+9EAh], 2	;@1E729
	je	@@3	;@1E72E
	mov	ax, 2Fh	;@1E730
	jmp	short @@4	;@1E733
@@3:	mov	ax, 6Ah	;@1E735
@@4:	mov	word ptr [bp-2], ax	;@1E738
	push	word ptr [bp-2]	;@1E73B
	xor	ax, ax	;@1E73E
	xor	dx, dx	;@1E740
	push	ax	;@1E742
	push	dx	;@1E743
	push	ax	;@1E744
	push	dx	;@1E745
	mov	bx, word ptr [bp+6]	;@1E746
	mov	es, word ptr ds:[83A2h]	;@1E749
	push	word ptr es:[bx+16h]	;@1E74D
	push	ax	;@1E751
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@1E752
@@5:	mov	al, byte ptr [di+9EAh]	;@1E757
	mov	ah, 0	;@1E75B
	test	word ptr [bp+4], ax	;@1E75D
	jne	@@9	;@1E760
	test	byte ptr [di+9EAh], 14h	;@1E762
	je	@@6	;@1E767
	mov	ax, 13h	;@1E769
	jmp	short @@8	;@1E76C
@@6:	test	byte ptr [di+9EAh], 2	;@1E76E
	je	@@7	;@1E773
	mov	ax, 2Fh	;@1E775
	jmp	short @@8	;@1E778
@@7:	mov	ax, 6Ah	;@1E77A
@@8:	mov	word ptr [bp-2], ax	;@1E77D
	push	word ptr [bp-2]	;@1E780
	xor	ax, ax	;@1E783
	xor	dx, dx	;@1E785
	push	ax	;@1E787
	push	dx	;@1E788
	push	ax	;@1E789
	push	dx	;@1E78A
	mov	bx, word ptr [bp+6]	;@1E78B
	mov	es, word ptr ds:[83A2h]	;@1E78E
	push	word ptr es:[bx+16h]	;@1E792
	push	ax	;@1E796
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@1E797
@@9:	mov	al, 0	;@1E79C
@@10:	pop	di	;@1E79E
	pop	si	;@1E79F
	mov	sp, bp	;@1E7A0
	pop	bp	;@1E7A2
	dec	bp	;@1E7A3
	ret	4	;@1E7A4
PREPARE_BINARY_OPERANDS:	inc	bp	;@1E7A7
	push	bp	;@1E7A8
	mov	bp, sp	;@1E7A9
	push	si	;@1E7AB
	push	di	;@1E7AC
	mov	di, word ptr [bp+6]	;@1E7AD
	les	bx, dword ptr [bp+0Ah]	;@1E7B0
	mov	si, word ptr es:[bx]	;@1E7B3
	cmp	di, word ptr ds:[64BAh]	;@1E7B6
	jne	@@1	;@1E7BA
	xor	di, di	;@1E7BC
@@1:	mov	es, word ptr ds:[83A2h]	;@1E7BE
	push	word ptr es:[si+0Ah]	;@1E7C2
	push	di	;@1E7C6
	xor	ax, ax	;@1E7C7
	push	ax	;@1E7C9
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1E7CA
	push	ax	;@1E7CF
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@1E7D0
	push	ax	;@1E7D5
	db	9Ah, 5Ch, 0, 0F8h, 1	; lcall 0x1f8, 0x5c	;@1E7D6
	mov	es, word ptr ds:[83A2h]	;@1E7DB
	mov	word ptr es:[si+0Ah], ax	;@1E7DF
	push	word ptr es:[si+0Ch]	;@1E7E3
	push	di	;@1E7E7
	xor	ax, ax	;@1E7E8
	push	ax	;@1E7EA
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1E7EB
	push	ax	;@1E7F0
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@1E7F1
	push	ax	;@1E7F6
	db	9Ah, 5Ch, 0, 0F8h, 1	; lcall 0x1f8, 0x5c	;@1E7F7
	mov	es, word ptr ds:[83A2h]	;@1E7FC
	mov	word ptr es:[si+0Ch], ax	;@1E800
	mov	bx, word ptr es:[si+0Ah]	;@1E804
	mov	ax, word ptr es:[bx+8]	;@1E808
	mov	word ptr es:[si+8], ax	;@1E80C
	mov	bx, word ptr es:[si+0Ah]	;@1E810
	mov	bx, word ptr es:[bx+8]	;@1E814
	mov	es, word ptr ds:[65B6h]	;@1E818
	cmp	word ptr es:[bx], 0	;@1E81C
	je	@@2	;@1E820
	mov	es, word ptr ds:[83A2h]	;@1E822
	mov	bx, word ptr es:[si+0Ch]	;@1E826
	mov	bx, word ptr es:[bx+8]	;@1E82A
	mov	es, word ptr ds:[65B6h]	;@1E82E
	cmp	word ptr es:[bx], 0	;@1E832
	jne	@@5	;@1E836
@@2:	xor	ax, ax	;@1E838
@@3:	push	ax	;@1E83A
	push	si	;@1E83B
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1E83C
	les	bx, dword ptr [bp+0Ah]	;@1E841
	mov	word ptr es:[bx], ax	;@1E844
@@4:	mov	al, 1	;@1E847
	jmp	@@13	;@1E849
@@5:	cmp	byte ptr ds:[64BCh], 0	;@1E84C
	jne	@@6	;@1E851
	jmp	@@9	;@1E853
@@6:	push	word ptr [bp+0Ch]	;@1E856
	push	word ptr [bp+0Ah]	;@1E859
	push	word ptr [bp+4]	;@1E85C
	push	word ptr [bp+8]	;@1E85F
	db	9Ah, 20h, 0, 50h, 2	; lcall 0x250, 0x20	;@1E862
	or	al, al	;@1E867
	je	@@7	;@1E869
	jmp	@@4	;@1E86B
@@7:	mov	es, word ptr ds:[83A2h]	;@1E86D
	mov	bx, word ptr es:[si+0Ah]	;@1E871
	mov	bx, word ptr es:[bx+8]	;@1E875
	mov	es, word ptr ds:[65B6h]	;@1E879
	mov	bx, word ptr es:[bx]	;@1E87D
	test	byte ptr [bx+9EAh], 40h	;@1E880
	je	@@8	;@1E885
	mov	es, word ptr ds:[83A2h]	;@1E887
	push	word ptr es:[si+0Ah]	;@1E88B
	push	word ptr [bp+4]	;@1E88F
	xor	ax, ax	;@1E892
	push	ax	;@1E894
	db	9Ah, 20h, 0, 8, 3	; lcall 0x308, 0x20	;@1E895
	mov	es, word ptr ds:[83A2h]	;@1E89A
	mov	word ptr es:[si+0Ah], ax	;@1E89E
@@8:	mov	es, word ptr ds:[83A2h]	;@1E8A2
	mov	bx, word ptr es:[si+0Ch]	;@1E8A6
	mov	bx, word ptr es:[bx+8]	;@1E8AA
	mov	es, word ptr ds:[65B6h]	;@1E8AE
	mov	bx, word ptr es:[bx]	;@1E8B2
	test	byte ptr [bx+9EAh], 40h	;@1E8B5
	je	@@9	;@1E8BA
	mov	es, word ptr ds:[83A2h]	;@1E8BC
	push	word ptr es:[si+0Ch]	;@1E8C0
	push	word ptr [bp+4]	;@1E8C4
	xor	ax, ax	;@1E8C7
	push	ax	;@1E8C9
	db	9Ah, 20h, 0, 8, 3	; lcall 0x308, 0x20	;@1E8CA
	mov	es, word ptr ds:[83A2h]	;@1E8CF
	mov	word ptr es:[si+0Ch], ax	;@1E8D3
@@9:	mov	es, word ptr ds:[83A2h]	;@1E8D7
	mov	bx, word ptr es:[si+0Ah]	;@1E8DB
	mov	bx, word ptr es:[bx+8]	;@1E8DF
	mov	es, word ptr ds:[65B6h]	;@1E8E3
	cmp	word ptr es:[bx], 0Ch	;@1E8E7
	je	@@10	;@1E8EB
	mov	es, word ptr ds:[83A2h]	;@1E8ED
	mov	bx, word ptr es:[si+0Ch]	;@1E8F1
	mov	bx, word ptr es:[bx+8]	;@1E8F5
	mov	es, word ptr ds:[65B6h]	;@1E8F9
	cmp	word ptr es:[bx], 0Ch	;@1E8FD
	jne	@@11	;@1E901
@@10:	mov	ax, 0FAh	;@1E903
	jmp	@@3	;@1E906
@@11:	push	si	;@1E909
	push	word ptr [bp+4]	;@1E90A
	call	CHECK_OPERAND_KINDS	;@1E90D
	mov	ah, 0	;@1E910
	or	ax, ax	;@1E912
	jne	@@12	;@1E914
	jmp	@@2	;@1E916
@@12:	les	bx, dword ptr [bp+0Ah]	;@1E919
	mov	word ptr es:[bx], si	;@1E91C
	mov	al, 0	;@1E91F
@@13:	pop	di	;@1E921
	pop	si	;@1E922
	pop	bp	;@1E923
	dec	bp	;@1E924
	ret	0Ah	;@1E925
SCALE_POINTER_OPERAND:	inc	bp	;@1E928
	push	bp	;@1E929
	mov	bp, sp	;@1E92A
	sub	sp, 4	;@1E92C
	push	si	;@1E92F
	mov	si, word ptr [bp+4]	;@1E930
	mov	es, word ptr ds:[83A2h]	;@1E933
	mov	bx, word ptr es:[si+0Ah]	;@1E937
	mov	ax, word ptr es:[bx+8]	;@1E93B
	mov	word ptr es:[si+8], ax	;@1E93F
	mov	bx, word ptr es:[si+8]	;@1E943
	mov	es, word ptr ds:[65B6h]	;@1E947
	push	word ptr es:[bx+7]	;@1E94B
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1E94F
	mov	word ptr [bp-2], dx	;@1E954
	mov	word ptr [bp-4], ax	;@1E957
	or	ax, word ptr [bp-2]	;@1E95A
	jne	@@1	;@1E95D
	mov	ax, 108h	;@1E95F
	push	ax	;@1E962
	push	si	;@1E963
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1E964
	jmp	short @@5	;@1E969
@@1:	mov	es, word ptr ds:[83A2h]	;@1E96B
	mov	bx, word ptr es:[si+8]	;@1E96F
	mov	es, word ptr ds:[65B6h]	;@1E973
	cmp	word ptr es:[bx], 0Eh	;@1E977
	jne	@@2	;@1E97B
	mov	es, word ptr ds:[83A2h]	;@1E97D
	mov	word ptr es:[si], 2Dh	;@1E981
	mov	bx, word ptr es:[si+8]	;@1E986
	mov	es, word ptr ds:[65B6h]	;@1E98A
	push	word ptr es:[bx+7]	;@1E98E
	mov	ax, 0Fh	;@1E992
	push	ax	;@1E995
	mov	al, 0	;@1E996
	push	ax	;@1E998
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@1E999
	mov	es, word ptr ds:[83A2h]	;@1E99E
	mov	word ptr es:[si+8], ax	;@1E9A2
@@2:	mov	ax, 18h	;@1E9A6
	push	ax	;@1E9A9
	push	word ptr [bp-2]	;@1E9AA
	push	word ptr [bp-4]	;@1E9AD
	mov	es, word ptr ds:[83A2h]	;@1E9B0
	push	word ptr es:[si+0Ch]	;@1E9B4
	mov	bx, word ptr es:[si+8]	;@1E9B8
	mov	es, word ptr ds:[65B6h]	;@1E9BC
	cmp	word ptr es:[bx], 10h	;@1E9C0
	jne	@@3	;@1E9C4
	mov	ax, word ptr ds:[64B8h]	;@1E9C6
	jmp	short @@4	;@1E9C9
@@3:	mov	ax, word ptr ds:[60E4h]	;@1E9CB
@@4:	push	ax	;@1E9CE
	call	SCALE_BY_ELEMENT_SIZE	;@1E9CF
	mov	es, word ptr ds:[83A2h]	;@1E9D2
	mov	word ptr es:[si+0Ch], ax	;@1E9D6
	mov	ax, si	;@1E9DA
@@5:	pop	si	;@1E9DC
	mov	sp, bp	;@1E9DD
	pop	bp	;@1E9DF
	dec	bp	;@1E9E0
	ret	2	;@1E9E1
@@6:	push	bp	;@1E9E4
	mov	bp, sp	;@1E9E5
	dec	sp	;@1E9E7
	dec	sp	;@1E9E8
	push	si	;@1E9E9
	push	di	;@1E9EA
	les	bx, dword ptr [bp+6]	;@1E9EB
	mov	bx, word ptr es:[bx]	;@1E9EE
	mov	es, word ptr ds:[83A2h]	;@1E9F1
	cmp	word ptr es:[bx+0Ah], 0	;@1E9F5
	je	@@7	;@1E9FA
	les	bx, dword ptr [bp+6]	;@1E9FC
	mov	bx, word ptr es:[bx]	;@1E9FF
	mov	es, word ptr ds:[83A2h]	;@1EA02
	cmp	word ptr es:[bx+0Ch], 0	;@1EA06
	jne	@@8	;@1EA0B
@@7:	jmp	@@16	;@1EA0D
@@8:	les	bx, dword ptr [bp+6]	;@1EA10
	mov	bx, word ptr es:[bx]	;@1EA13
	mov	es, word ptr ds:[83A2h]	;@1EA16
	mov	si, word ptr es:[bx+0Ch]	;@1EA1A
	mov	byte ptr [bp-1], 0	;@1EA1E
	cmp	word ptr es:[si], 31h	;@1EA22
	jne	@@10	;@1EA26
	jmp	short @@9	;@1EA28
@@9:	mov	es, word ptr ds:[83A2h]	;@1EA2A
	mov	si, word ptr es:[si+0Ah]	;@1EA2E
	mov	es, word ptr ds:[83A2h]	;@1EA32
	cmp	word ptr es:[si], 35h	;@1EA36
	je	@@9	;@1EA3A
	mov	byte ptr [bp-1], 1	;@1EA3C
@@10:	mov	byte ptr [bp-2], 0	;@1EA40
	or	si, si	;@1EA44
	je	@@13	;@1EA46
	mov	es, word ptr ds:[83A2h]	;@1EA48
	cmp	word ptr es:[si], 2Ah	;@1EA4C
	jne	@@13	;@1EA50
	mov	byte ptr [bp-2], 1	;@1EA52
	mov	si, word ptr es:[si+0Ch]	;@1EA56
	jmp	short @@12	;@1EA5A
@@11:	mov	es, word ptr ds:[83A2h]	;@1EA5C
	mov	si, word ptr es:[si+0Ah]	;@1EA60
@@12:	mov	es, word ptr ds:[83A2h]	;@1EA64
	cmp	word ptr es:[si], 35h	;@1EA68
	je	@@11	;@1EA6C
@@13:	cmp	byte ptr [bp-1], 0	;@1EA6E
	je	@@15	;@1EA72
	or	si, si	;@1EA74
	je	@@15	;@1EA76
	mov	es, word ptr ds:[83A2h]	;@1EA78
	cmp	word ptr es:[si], 32h	;@1EA7C
	jne	@@14	;@1EA80
	mov	si, word ptr es:[si+0Ah]	;@1EA82
	jmp	short @@15	;@1EA86
@@14:	jmp	short @@16	;@1EA88
@@15:	cmp	byte ptr [bp-2], 0	;@1EA8A
	je	@@16	;@1EA8E
	les	bx, dword ptr [bp+6]	;@1EA90
	mov	bx, word ptr es:[bx]	;@1EA93
	mov	es, word ptr ds:[83A2h]	;@1EA96
	push	word ptr es:[bx+0Ah]	;@1EA9A
	push	si	;@1EA9E
	mov	al, 0	;@1EA9F
	push	ax	;@1EAA1
	db	9Ah, 0B1h, 0, 0D8h, 2	; lcall 0x2d8, 0xb1	;@1EAA2
	or	al, al	;@1EAA7
	je	@@16	;@1EAA9
	les	bx, dword ptr [bp+6]	;@1EAAB
	mov	di, word ptr es:[bx]	;@1EAAE
	mov	bx, word ptr es:[bx]	;@1EAB1
	mov	es, word ptr ds:[83A2h]	;@1EAB4
	mov	ax, word ptr es:[bx+0Ch]	;@1EAB8
	les	bx, dword ptr [bp+6]	;@1EABC
	mov	word ptr es:[bx], ax	;@1EABF
	mov	es, word ptr ds:[83A2h]	;@1EAC2
	mov	word ptr es:[di+0Ch], 0	;@1EAC6
	push	di	;@1EACC
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@1EACD
	mov	al, 1	;@1EAD2
	jmp	short @@17	;@1EAD4
@@16:	mov	al, 0	;@1EAD6
@@17:	pop	di	;@1EAD8
	pop	si	;@1EAD9
	mov	sp, bp	;@1EADA
	pop	bp	;@1EADC
	retf	4	;@1EADD
	push	bp	;@1EAE0
	mov	bp, sp	;@1EAE1
	dec	sp	;@1EAE3
	dec	sp	;@1EAE4
	push	si	;@1EAE5
	mov	bx, word ptr [bp+6]	;@1EAE6
	mov	es, word ptr ds:[83A2h]	;@1EAE9
	push	word ptr es:[bx+0Ah]	;@1EAED
	xor	ax, ax	;@1EAF1
	push	ax	;@1EAF3
	push	ax	;@1EAF4
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1EAF5
	push	ax	;@1EAFA
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@1EAFB
	mov	bx, word ptr [bp+6]	;@1EB00
	mov	es, word ptr ds:[83A2h]	;@1EB03
	mov	word ptr es:[bx+0Ah], ax	;@1EB07
	mov	bx, word ptr es:[bx+0Ah]	;@1EB0B
	mov	si, word ptr es:[bx+8]	;@1EB0F
	mov	bx, word ptr [bp+6]	;@1EB13
	mov	word ptr es:[bx+8], si	;@1EB16
	mov	es, word ptr ds:[65B6h]	;@1EB1A
	test	byte ptr es:[si+2], 18h	;@1EB1E
	je	@@18	;@1EB23
	xor	ax, ax	;@1EB25
	jmp	short @@19	;@1EB27
@@18:	mov	bx, word ptr [bp+6]	;@1EB29
	mov	es, word ptr ds:[83A2h]	;@1EB2C
	mov	ax, word ptr es:[bx+0Ah]	;@1EB30
@@19:	mov	word ptr [bp-2], ax	;@1EB34
	mov	bx, word ptr [bp+6]	;@1EB37
	mov	es, word ptr ds:[83A2h]	;@1EB3A
	push	word ptr es:[bx+0Ch]	;@1EB3E
	push	si	;@1EB42
	push	word ptr [bp-2]	;@1EB43
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1EB46
	push	ax	;@1EB4B
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@1EB4C
	mov	bx, word ptr [bp+6]	;@1EB51
	mov	es, word ptr ds:[83A2h]	;@1EB54
	mov	word ptr es:[bx+0Ch], ax	;@1EB58
	push	ss	;@1EB5C
	lea	ax, [bp+6]	;@1EB5D
	push	ax	;@1EB60
	push	cs	;@1EB61
	call	@@6	;@1EB62
	or	al, al	;@1EB65
	je	@@20	;@1EB67
	jmp	@@33	;@1EB69
@@20:	cmp	byte ptr ds:[64BCh], 0	;@1EB6C
	je	@@21	;@1EB71
	push	ss	;@1EB73
	lea	ax, [bp+6]	;@1EB74
	push	ax	;@1EB77
	xor	ax, ax	;@1EB78
	push	ax	;@1EB7A
	push	ax	;@1EB7B
	db	9Ah, 20h, 0, 50h, 2	; lcall 0x250, 0x20	;@1EB7C
	or	al, al	;@1EB81
	je	@@21	;@1EB83
	jmp	@@33	;@1EB85
@@21:	mov	bx, word ptr [bp+6]	;@1EB88
	mov	es, word ptr ds:[83A2h]	;@1EB8B
	or	byte ptr es:[bx+6], 1	;@1EB8F
	mov	bx, word ptr es:[bx+0Ah]	;@1EB94
	cmp	word ptr es:[bx], 0	;@1EB98
	je	@@22	;@1EB9C
	mov	bx, word ptr [bp+6]	;@1EB9E
	mov	bx, word ptr es:[bx+0Ch]	;@1EBA1
	cmp	word ptr es:[bx], 0	;@1EBA5
	jne	@@24	;@1EBA9
@@22:	xor	ax, ax	;@1EBAB
@@23:	push	ax	;@1EBAD
	push	word ptr [bp+6]	;@1EBAE
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1EBB1
	jmp	@@34	;@1EBB6
@@24:	cmp	byte ptr ds:[64BCh], 0	;@1EBB9
	je	@@25	;@1EBBE
	mov	bx, word ptr [bp+6]	;@1EBC0
	mov	es, word ptr ds:[83A2h]	;@1EBC3
	push	word ptr es:[bx+0Ah]	;@1EBC7
	db	9Ah, 20h, 0, 30h, 5	; lcall 0x530, 0x20	;@1EBCB
	mov	bx, word ptr [bp+6]	;@1EBD0
	mov	es, word ptr ds:[83A2h]	;@1EBD3
	mov	word ptr es:[bx+0Ah], ax	;@1EBD7
@@25:	mov	bx, word ptr [bp+6]	;@1EBDB
	mov	es, word ptr ds:[83A2h]	;@1EBDE
	push	word ptr es:[bx+0Ah]	;@1EBE2
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@1EBE6
	mov	ah, 0	;@1EBEB
	or	ax, ax	;@1EBED
	jne	@@26	;@1EBEF
	mov	ax, 3Ch	;@1EBF1
	jmp	@@23	;@1EBF4
@@26:	mov	bx, word ptr [bp+6]	;@1EBF6
	mov	es, word ptr ds:[83A2h]	;@1EBF9
	push	word ptr es:[bx+0Ah]	;@1EBFD
	db	9Ah, 34h, 0, 0F8h, 1	; lcall 0x1f8, 0x34	;@1EC01
	mov	ah, 0	;@1EC06
	or	ax, ax	;@1EC08
	jne	@@27	;@1EC0A
	mov	ax, 1Eh	;@1EC0C
	jmp	@@23	;@1EC0F
@@27:	mov	bx, word ptr [bp+6]	;@1EC11
	mov	es, word ptr ds:[83A2h]	;@1EC14
	mov	bx, word ptr es:[bx+0Ch]	;@1EC18
	mov	bx, word ptr es:[bx+8]	;@1EC1C
	mov	es, word ptr ds:[65B6h]	;@1EC20
	cmp	word ptr es:[bx], 0Ch	;@1EC24
	jne	@@28	;@1EC28
	mov	ax, 0FAh	;@1EC2A
	jmp	@@23	;@1EC2D
@@28:	mov	bx, word ptr [bp+6]	;@1EC30
	mov	es, word ptr ds:[83A2h]	;@1EC33
	mov	bx, word ptr es:[bx+8]	;@1EC37
	mov	es, word ptr ds:[65B6h]	;@1EC3B
	cmp	word ptr es:[bx], 11h	;@1EC3F
	jne	@@29	;@1EC43
	jmp	short @@31	;@1EC45
@@29:	push	si	;@1EC47
	mov	bx, word ptr [bp+6]	;@1EC48
	mov	es, word ptr ds:[83A2h]	;@1EC4B
	push	word ptr es:[bx+0Ch]	;@1EC4F
	db	9Ah, 0D4h, 0, 0D8h, 2	; lcall 0x2d8, 0xd4	;@1EC53
	mov	bx, word ptr [bp+6]	;@1EC58
	mov	es, word ptr ds:[83A2h]	;@1EC5B
	mov	word ptr es:[bx+0Ch], ax	;@1EC5F
	cmp	byte ptr ds:[64BCh], 0	;@1EC63
	je	@@30	;@1EC68
	push	word ptr [bp+6]	;@1EC6A
	db	9Ah, 20h, 0, 68h, 2	; lcall 0x268, 0x20	;@1EC6D
	jmp	@@34	;@1EC72
@@30:	push	si	;@1EC75
	mov	bx, word ptr [bp+6]	;@1EC76
	mov	es, word ptr ds:[83A2h]	;@1EC79
	mov	bx, word ptr es:[bx+0Ch]	;@1EC7D
	push	word ptr es:[bx+8]	;@1EC81
	mov	al, byte ptr ds:[60E8h]	;@1EC85
	push	ax	;@1EC88
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@1EC89
	mov	ah, 0	;@1EC8E
	or	ax, ax	;@1EC90
	jne	@@32	;@1EC92
@@31:	mov	ax, 6Dh	;@1EC94
	push	ax	;@1EC97
	mov	bx, word ptr [bp+6]	;@1EC98
	mov	es, word ptr ds:[83A2h]	;@1EC9B
	mov	bx, word ptr es:[bx+0Ch]	;@1EC9F
	push	word ptr es:[bx+8]	;@1ECA3
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@1ECA7
	push	dx	;@1ECAC
	push	ax	;@1ECAD
	mov	bx, word ptr [bp+6]	;@1ECAE
	mov	es, word ptr ds:[83A2h]	;@1ECB1
	push	word ptr es:[bx+8]	;@1ECB5
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@1ECB9
	push	dx	;@1ECBE
	push	ax	;@1ECBF
	push	word ptr [bp+6]	;@1ECC0
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@1ECC3
	jmp	short @@34	;@1ECC8
@@32:	push	si	;@1ECCA
	mov	bx, word ptr [bp+6]	;@1ECCB
	mov	es, word ptr ds:[83A2h]	;@1ECCE
	push	word ptr es:[bx+0Ch]	;@1ECD2
	db	9Ah, 5Ch, 0, 0F8h, 1	; lcall 0x1f8, 0x5c	;@1ECD6
	push	ax	;@1ECDB
	mov	bx, word ptr [bp+6]	;@1ECDC
	mov	es, word ptr ds:[83A2h]	;@1ECDF
	push	word ptr es:[bx+0Ah]	;@1ECE3
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@1ECE7
	mov	bx, word ptr [bp+6]	;@1ECEC
	mov	es, word ptr ds:[83A2h]	;@1ECEF
	mov	word ptr es:[bx+0Ch], ax	;@1ECF3
@@33:	mov	ax, word ptr [bp+6]	;@1ECF7
@@34:	pop	si	;@1ECFA
	mov	sp, bp	;@1ECFB
	pop	bp	;@1ECFD
	retf	2	;@1ECFE
	push	bp	;@1ED01
	mov	bp, sp	;@1ED02
	push	si	;@1ED04
	push	di	;@1ED05
	mov	bx, word ptr [bp+6]	;@1ED06
	mov	es, word ptr ds:[83A2h]	;@1ED09
	push	word ptr es:[bx+0Ah]	;@1ED0D
	xor	ax, ax	;@1ED11
	push	ax	;@1ED13
	push	ax	;@1ED14
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1ED15
	mov	bx, word ptr [bp+6]	;@1ED1A
	mov	es, word ptr ds:[83A2h]	;@1ED1D
	mov	word ptr es:[bx+0Ah], ax	;@1ED21
	mov	bx, word ptr es:[bx+0Ah]	;@1ED25
	mov	ax, word ptr es:[bx+8]	;@1ED29
	mov	si, ax	;@1ED2D
	mov	bx, word ptr [bp+6]	;@1ED2F
	mov	word ptr es:[bx+8], ax	;@1ED32
	push	word ptr es:[bx+0Ch]	;@1ED36
	push	si	;@1ED3A
	push	word ptr es:[bx+0Ah]	;@1ED3B
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1ED3F
	mov	bx, word ptr [bp+6]	;@1ED44
	mov	es, word ptr ds:[83A2h]	;@1ED47
	mov	word ptr es:[bx+0Ch], ax	;@1ED4B
	push	ss	;@1ED4F
	lea	ax, [bp+6]	;@1ED50
	push	ax	;@1ED53
	push	cs	;@1ED54
	call	@@6	;@1ED55
	or	al, al	;@1ED58
	je	@@35	;@1ED5A
	jmp	@@42	;@1ED5C
@@35:	mov	bx, word ptr [bp+6]	;@1ED5F
	mov	es, word ptr ds:[83A2h]	;@1ED62
	or	byte ptr es:[bx+6], 1	;@1ED66
	mov	es, word ptr ds:[65B6h]	;@1ED6B
	cmp	word ptr es:[si], 11h	;@1ED6F
	je	@@37	;@1ED73
	mov	bx, word ptr es:[si]	;@1ED75
	test	byte ptr [bx+9EAh], 14h	;@1ED78
	je	@@36	;@1ED7D
	test	byte ptr es:[si+2], 20h	;@1ED7F
	jne	@@37	;@1ED84
@@36:	mov	bx, word ptr [bp+6]	;@1ED86
	mov	es, word ptr ds:[83A2h]	;@1ED89
	push	word ptr es:[bx+0Ch]	;@1ED8D
	db	9Ah, 52h, 0, 0F8h, 1	; lcall 0x1f8, 0x52	;@1ED91
	mov	bx, word ptr [bp+6]	;@1ED96
	mov	es, word ptr ds:[83A2h]	;@1ED99
	mov	word ptr es:[bx+0Ch], ax	;@1ED9D
@@37:	mov	bx, word ptr [bp+6]	;@1EDA1
	mov	es, word ptr ds:[83A2h]	;@1EDA4
	mov	bx, word ptr es:[bx+0Ch]	;@1EDA8
	mov	di, word ptr es:[bx+8]	;@1EDAC
	mov	es, word ptr ds:[65B6h]	;@1EDB0
	cmp	word ptr es:[di], 0Ch	;@1EDB4
	jne	@@38	;@1EDB8
	mov	ax, 0FAh	;@1EDBA
	push	ax	;@1EDBD
	push	word ptr [bp+6]	;@1EDBE
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1EDC1
	jmp	@@43	;@1EDC6
@@38:	push	si	;@1EDC9
	mov	bx, word ptr [bp+6]	;@1EDCA
	mov	es, word ptr ds:[83A2h]	;@1EDCD
	push	word ptr es:[bx+0Ch]	;@1EDD1
	db	9Ah, 0D4h, 0, 0D8h, 2	; lcall 0x2d8, 0xd4	;@1EDD5
	mov	bx, word ptr [bp+6]	;@1EDDA
	mov	es, word ptr ds:[83A2h]	;@1EDDD
	mov	word ptr es:[bx+0Ch], ax	;@1EDE1
	cmp	byte ptr ds:[64BCh], 0	;@1EDE5
	je	@@39	;@1EDEA
	push	word ptr [bp+6]	;@1EDEC
	db	9Ah, 34h, 0, 68h, 2	; lcall 0x268, 0x34	;@1EDEF
	jmp	@@43	;@1EDF4
@@39:	mov	es, word ptr ds:[65B6h]	;@1EDF7
	cmp	word ptr es:[si], 12h	;@1EDFB
	je	@@40	;@1EDFF
	push	si	;@1EE01
	mov	bx, word ptr [bp+6]	;@1EE02
	mov	es, word ptr ds:[83A2h]	;@1EE05
	mov	bx, word ptr es:[bx+0Ch]	;@1EE09
	push	word ptr es:[bx+8]	;@1EE0D
	mov	al, byte ptr ds:[64BCh]	;@1EE11
	mov	ah, 0	;@1EE14
	neg	ax	;@1EE16
	sbb	ax, ax	;@1EE18
	inc	ax	;@1EE1A
	mov	dl, byte ptr ds:[60E8h]	;@1EE1B
	and	dl, al	;@1EE1F
	push	dx	;@1EE21
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@1EE22
	mov	ah, 0	;@1EE27
	or	ax, ax	;@1EE29
	jne	@@41	;@1EE2B
@@40:	mov	ax, 88h	;@1EE2D
	push	ax	;@1EE30
	push	si	;@1EE31
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@1EE32
	push	dx	;@1EE37
	push	ax	;@1EE38
	mov	bx, word ptr [bp+6]	;@1EE39
	mov	es, word ptr ds:[83A2h]	;@1EE3C
	mov	bx, word ptr es:[bx+0Ch]	;@1EE40
	push	word ptr es:[bx+8]	;@1EE44
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@1EE48
	push	dx	;@1EE4D
	push	ax	;@1EE4E
	push	word ptr [bp+6]	;@1EE4F
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@1EE52
	jmp	short @@43	;@1EE57
@@41:	push	si	;@1EE59
	mov	bx, word ptr [bp+6]	;@1EE5A
	mov	es, word ptr ds:[83A2h]	;@1EE5D
	push	word ptr es:[bx+0Ch]	;@1EE61
	db	9Ah, 5Ch, 0, 0F8h, 1	; lcall 0x1f8, 0x5c	;@1EE65
	push	ax	;@1EE6A
	mov	bx, word ptr [bp+6]	;@1EE6B
	mov	es, word ptr ds:[83A2h]	;@1EE6E
	push	word ptr es:[bx+0Ah]	;@1EE72
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@1EE76
	mov	bx, word ptr [bp+6]	;@1EE7B
	mov	es, word ptr ds:[83A2h]	;@1EE7E
	mov	word ptr es:[bx+0Ch], ax	;@1EE82
	mov	word ptr es:[bx], 12h	;@1EE86
@@42:	mov	ax, word ptr [bp+6]	;@1EE8B
@@43:	pop	di	;@1EE8E
	pop	si	;@1EE8F
	pop	bp	;@1EE90
	retf	2	;@1EE91
	push	bp	;@1EE94
	mov	bp, sp	;@1EE95
	sub	sp, 8	;@1EE97
	push	si	;@1EE9A
	push	di	;@1EE9B
	mov	bx, word ptr [bp+0Ah]	;@1EE9C
	mov	es, word ptr ds:[83A2h]	;@1EE9F
	push	word ptr es:[bx+0Ah]	;@1EEA3
	xor	ax, ax	;@1EEA7
	push	ax	;@1EEA9
	push	ax	;@1EEAA
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1EEAB
	push	ax	;@1EEB0
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@1EEB1
	mov	word ptr [bp-2], ax	;@1EEB6
	mov	bx, word ptr [bp+0Ah]	;@1EEB9
	mov	es, word ptr ds:[83A2h]	;@1EEBC
	mov	word ptr es:[bx+0Ah], ax	;@1EEC0
	mov	bx, word ptr [bp-2]	;@1EEC4
	mov	ax, word ptr es:[bx+8]	;@1EEC7
	mov	si, ax	;@1EECB
	mov	bx, word ptr [bp+0Ah]	;@1EECD
	mov	word ptr es:[bx+8], ax	;@1EED0
	push	word ptr es:[bx+0Ch]	;@1EED4
	push	si	;@1EED8
	xor	ax, ax	;@1EED9
	push	ax	;@1EEDB
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1EEDC
	push	ax	;@1EEE1
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@1EEE2
	push	ax	;@1EEE7
	db	9Ah, 5Ch, 0, 0F8h, 1	; lcall 0x1f8, 0x5c	;@1EEE8
	mov	word ptr [bp-4], ax	;@1EEED
	mov	bx, word ptr [bp+0Ah]	;@1EEF0
	mov	es, word ptr ds:[83A2h]	;@1EEF3
	mov	word ptr es:[bx+0Ch], ax	;@1EEF7
	mov	ax, word ptr es:[bx]	;@1EEFB
	mov	word ptr [bp-6], ax	;@1EEFE
	mov	bx, word ptr [bp-4]	;@1EF01
	mov	di, word ptr es:[bx+8]	;@1EF04
	cmp	byte ptr ds:[64BCh], 0	;@1EF08
	je	@@46	;@1EF0D
	push	ss	;@1EF0F
	lea	ax, [bp+0Ah]	;@1EF10
	push	ax	;@1EF13
	xor	ax, ax	;@1EF14
	push	ax	;@1EF16
	push	word ptr [bp+8]	;@1EF17
	db	9Ah, 20h, 0, 50h, 2	; lcall 0x250, 0x20	;@1EF1A
	or	al, al	;@1EF1F
	je	@@44	;@1EF21
	jmp	@@68	;@1EF23
@@44:	mov	es, word ptr ds:[65B6h]	;@1EF26
	cmp	word ptr es:[si], 15h	;@1EF2A
	jne	@@45	;@1EF2E
	mov	ax, 184h	;@1EF30
	push	ax	;@1EF33
	push	di	;@1EF34
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@1EF35
	push	dx	;@1EF3A
	push	ax	;@1EF3B
	push	si	;@1EF3C
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@1EF3D
	push	dx	;@1EF42
	push	ax	;@1EF43
	mov	bx, word ptr [bp+0Ah]	;@1EF44
	mov	es, word ptr ds:[83A2h]	;@1EF47
	push	word ptr es:[bx+16h]	;@1EF4B
	push	word ptr es:[bx+18h]	;@1EF4F
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@1EF53
@@45:	push	word ptr [bp-2]	;@1EF58
	db	9Ah, 20h, 0, 30h, 5	; lcall 0x530, 0x20	;@1EF5B
	mov	word ptr [bp-2], ax	;@1EF60
@@46:	push	word ptr [bp-2]	;@1EF63
	db	9Ah, 5Ch, 0, 0F8h, 1	; lcall 0x1f8, 0x5c	;@1EF66
	mov	word ptr [bp-2], ax	;@1EF6B
	mov	bx, word ptr [bp+0Ah]	;@1EF6E
	mov	es, word ptr ds:[83A2h]	;@1EF71
	mov	word ptr es:[bx+0Ah], ax	;@1EF75
	push	word ptr [bp-2]	;@1EF79
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@1EF7C
	mov	ah, 0	;@1EF81
	or	ax, ax	;@1EF83
	jne	@@49	;@1EF85
	mov	ax, 3Ch	;@1EF87
@@47:	push	ax	;@1EF8A
@@48:	push	word ptr [bp+0Ah]	;@1EF8B
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1EF8E
	jmp	@@69	;@1EF93
@@49:	push	word ptr [bp-2]	;@1EF96
	db	9Ah, 34h, 0, 0F8h, 1	; lcall 0x1f8, 0x34	;@1EF99
	mov	ah, 0	;@1EF9E
	or	ax, ax	;@1EFA0
	jne	@@50	;@1EFA2
	mov	ax, 1Eh	;@1EFA4
	jmp	@@47	;@1EFA7
@@50:	cmp	byte ptr ds:[64BCh], 0	;@1EFA9
	je	@@51	;@1EFAE
	mov	es, word ptr ds:[65B6h]	;@1EFB0
	mov	bx, word ptr es:[di]	;@1EFB4
	test	byte ptr [bx+9EAh], 40h	;@1EFB7
	je	@@51	;@1EFBC
	push	word ptr [bp-4]	;@1EFBE
	push	word ptr [bp+6]	;@1EFC1
	xor	ax, ax	;@1EFC4
	push	ax	;@1EFC6
	db	9Ah, 20h, 0, 8, 3	; lcall 0x308, 0x20	;@1EFC7
	mov	word ptr [bp-4], ax	;@1EFCC
	mov	bx, word ptr [bp+0Ah]	;@1EFCF
	mov	es, word ptr ds:[83A2h]	;@1EFD2
	mov	word ptr es:[bx+0Ch], ax	;@1EFD6
	mov	bx, word ptr [bp-4]	;@1EFDA
	mov	di, word ptr es:[bx+8]	;@1EFDD
@@51:	mov	es, word ptr ds:[65B6h]	;@1EFE1
	mov	bx, word ptr es:[di]	;@1EFE5
	test	byte ptr [bx+9EAh], 14h	;@1EFE8
	je	@@54	;@1EFED
	mov	word ptr [bp-8], 13h	;@1EFEF
	cmp	word ptr [bp-6], 13h	;@1EFF4
	jne	@@52	;@1EFF8
	mov	word ptr [bp-8], 52h	;@1EFFA
	jmp	short @@53	;@1EFFF
@@52:	cmp	word ptr [bp-6], 14h	;@1F001
	jne	@@53	;@1F005
	mov	word ptr [bp-8], 53h	;@1F007
@@53:	push	word ptr [bp-8]	;@1F00C
	jmp	@@48	;@1F00F
@@54:	mov	es, word ptr ds:[65B6h]	;@1F012
	mov	bx, word ptr es:[si]	;@1F016
	test	byte ptr [bx+9EAh], 14h	;@1F019
	je	@@57	;@1F01E
	cmp	word ptr [bp-6], 13h	;@1F020
	je	@@55	;@1F024
	cmp	word ptr [bp-6], 14h	;@1F026
	jne	@@56	;@1F02A
@@55:	mov	es, word ptr ds:[65B6h]	;@1F02C
	mov	bx, word ptr es:[di]	;@1F030
	mov	al, byte ptr [bx+9EAh]	;@1F033
	mov	ah, 0	;@1F037
	test	ax, 1	;@1F039
	jne	@@57	;@1F03C
@@56:	mov	ax, 13h	;@1F03E
	jmp	@@47	;@1F041
@@57:	push	word ptr [bp+0Ah]	;@1F044
	push	word ptr [bp+6]	;@1F047
	call	CHECK_OPERAND_KINDS	;@1F04A
	mov	ah, 0	;@1F04D
	or	ax, ax	;@1F04F
	jne	@@58	;@1F051
	xor	ax, ax	;@1F053
	jmp	@@47	;@1F055
@@58:	mov	es, word ptr ds:[65B6h]	;@1F058
	cmp	word ptr es:[di], 0Ch	;@1F05C
	jne	@@59	;@1F060
	mov	ax, 0FAh	;@1F062
	jmp	@@47	;@1F065
@@59:	mov	es, word ptr ds:[65B6h]	;@1F068
	mov	bx, word ptr es:[si]	;@1F06C
	test	byte ptr [bx+9EAh], 14h	;@1F06F
	je	@@60	;@1F074
	push	word ptr [bp+0Ah]	;@1F076
	call	SCALE_POINTER_OPERAND	;@1F079
	jmp	@@69	;@1F07C
@@60:	mov	es, word ptr ds:[83A2h]	;@1F07F
	mov	bx, word ptr [bp+0Ah]	;@1F083
	cmp	word ptr es:[bx], 18h	;@1F086
	je	@@61	;@1F08A
	cmp	word ptr es:[bx], 19h	;@1F08C
	jne	@@62	;@1F090
@@61:	les	bx, dword ptr ds:[6638h]	;@1F092
	push	word ptr es:[bx+4]	;@1F096
	push	word ptr [bp-4]	;@1F09A
	xor	ax, ax	;@1F09D
	push	ax	;@1F09F
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@1F0A0
	mov	bx, word ptr [bp+0Ah]	;@1F0A5
	mov	es, word ptr ds:[83A2h]	;@1F0A8
	mov	word ptr es:[bx+0Ch], ax	;@1F0AC
	jmp	@@68	;@1F0B0
@@62:	push	si	;@1F0B3
	push	di	;@1F0B4
	mov	al, byte ptr ds:[60E8h]	;@1F0B5
	push	ax	;@1F0B8
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@1F0B9
	mov	ah, 0	;@1F0BE
	or	ax, ax	;@1F0C0
	jne	@@63	;@1F0C2
	mov	ax, 6Dh	;@1F0C4
	push	ax	;@1F0C7
	push	di	;@1F0C8
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@1F0C9
	push	dx	;@1F0CE
	push	ax	;@1F0CF
	push	si	;@1F0D0
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@1F0D1
	push	dx	;@1F0D6
	push	ax	;@1F0D7
	push	word ptr [bp+0Ah]	;@1F0D8
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@1F0DB
	jmp	@@69	;@1F0E0
@@63:	mov	es, word ptr ds:[83A2h]	;@1F0E3
	mov	bx, word ptr [bp+0Ah]	;@1F0E7
	cmp	word ptr es:[bx], 17h	;@1F0EA
	je	@@64	;@1F0EE
	cmp	word ptr es:[bx], 16h	;@1F0F0
	je	@@64	;@1F0F4
	cmp	word ptr es:[bx], 15h	;@1F0F6
	jne	@@65	;@1F0FA
@@64:	mov	es, word ptr ds:[65B6h]	;@1F0FC
	cmp	word ptr es:[si], 2	;@1F100
	jg	@@65	;@1F104
	mov	si, word ptr ds:[60E4h]	;@1F106
@@65:	mov	es, word ptr ds:[65B6h]	;@1F10A
	mov	bx, word ptr es:[si]	;@1F10E
	test	byte ptr [bx+9EAh], 1	;@1F111
	je	@@66	;@1F116
	mov	bx, word ptr es:[di]	;@1F118
	test	byte ptr [bx+9EAh], 1	;@1F11B
	je	@@66	;@1F120
	cmp	word ptr [bp-6], 15h	;@1F122
	je	@@66	;@1F126
	cmp	word ptr [bp-6], 16h	;@1F128
	je	@@66	;@1F12C
	cmp	word ptr [bp-6], 17h	;@1F12E
	je	@@66	;@1F132
	push	si	;@1F134
	push	word ptr [bp-4]	;@1F135
	xor	ax, ax	;@1F138
	push	ax	;@1F13A
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@1F13B
	mov	bx, word ptr [bp+0Ah]	;@1F140
	mov	es, word ptr ds:[83A2h]	;@1F143
	mov	word ptr es:[bx+0Ch], ax	;@1F147
	jmp	@@68	;@1F14B
@@66:	push	si	;@1F14E
	push	di	;@1F14F
	db	9Ah, 20h, 0, 0D8h, 2	; lcall 0x2d8, 0x20	;@1F150
	mov	si, ax	;@1F155
	push	si	;@1F157
	push	word ptr [bp-4]	;@1F158
	xor	ax, ax	;@1F15B
	push	ax	;@1F15D
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@1F15E
	mov	bx, word ptr [bp+0Ah]	;@1F163
	mov	es, word ptr ds:[83A2h]	;@1F166
	mov	word ptr es:[bx+0Ch], ax	;@1F16A
	mov	bx, word ptr [bp-2]	;@1F16E
	mov	bx, word ptr es:[bx+8]	;@1F171
	mov	es, word ptr ds:[65B6h]	;@1F175
	mov	ax, word ptr es:[bx]	;@1F179
	mov	bx, word ptr [bp+0Ah]	;@1F17C
	mov	es, word ptr ds:[83A2h]	;@1F17F
	mov	bx, word ptr es:[bx+0Ch]	;@1F183
	mov	bx, word ptr es:[bx+8]	;@1F187
	mov	es, word ptr ds:[65B6h]	;@1F18B
	cmp	ax, word ptr es:[bx]	;@1F18F
	jl	@@67	;@1F192
	jmp	@@68	;@1F194
@@67:	mov	word ptr [bp-8], 0	;@1F197
	push	ss	;@1F19C
	lea	ax, [bp-2]	;@1F19D
	push	ax	;@1F1A0
	push	ss	;@1F1A1
	lea	ax, [bp-8]	;@1F1A2
	push	ax	;@1F1A5
	db	9Ah, 61h, 0, 0D8h, 2	; lcall 0x2d8, 0x61	;@1F1A6
	mov	bx, word ptr [bp+0Ah]	;@1F1AB
	mov	es, word ptr ds:[83A2h]	;@1F1AE
	mov	ax, word ptr [bp-2]	;@1F1B2
	mov	word ptr es:[bx+0Ah], ax	;@1F1B5
	mov	ax, word ptr [bp-6]	;@1F1B9
	add	ax, 0FFF5h	;@1F1BC
	mov	word ptr es:[bx], ax	;@1F1BF
	push	word ptr [bp-2]	;@1F1C2
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@1F1C5
	mov	word ptr [bp-2], ax	;@1F1CA
	push	si	;@1F1CD
	mov	bx, word ptr [bp+0Ah]	;@1F1CE
	mov	es, word ptr ds:[83A2h]	;@1F1D1
	push	word ptr es:[bx+0Ah]	;@1F1D5
	xor	ax, ax	;@1F1D9
	push	ax	;@1F1DB
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@1F1DC
	mov	bx, word ptr [bp+0Ah]	;@1F1E1
	mov	es, word ptr ds:[83A2h]	;@1F1E4
	mov	word ptr es:[bx+0Ah], ax	;@1F1E8
	mov	ax, 0Bh	;@1F1EC
	push	ax	;@1F1EF
	push	word ptr [bp-2]	;@1F1F0
	push	word ptr [bp+0Ah]	;@1F1F3
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@1F1F6
	mov	word ptr [bp+0Ah], ax	;@1F1FB
	push	word ptr [bp-8]	;@1F1FE
	push	word ptr [bp+0Ah]	;@1F201
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@1F204
	push	ax	;@1F209
	xor	ax, ax	;@1F20A
	push	ax	;@1F20C
	push	ax	;@1F20D
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1F20E
	mov	word ptr [bp+0Ah], ax	;@1F213
@@68:	mov	ax, word ptr [bp+0Ah]	;@1F216
@@69:	pop	di	;@1F219
	pop	si	;@1F21A
	mov	sp, bp	;@1F21B
	pop	bp	;@1F21D
	retf	6	;@1F21E
	push	bp	;@1F221
	mov	bp, sp	;@1F222
	sub	sp, 4	;@1F224
	push	si	;@1F227
	push	di	;@1F228
	mov	bx, word ptr [bp+6]	;@1F229
	mov	es, word ptr ds:[83A2h]	;@1F22C
	mov	si, word ptr es:[bx+8]	;@1F230
	mov	bx, word ptr ds:[65B4h]	;@1F234
	mov	es, word ptr ds:[7A46h]	;@1F238
	mov	ax, word ptr es:[bx+10h]	;@1F23C
	mov	word ptr [bp-4], ax	;@1F240
	mov	bx, word ptr [bp+6]	;@1F243
	mov	es, word ptr ds:[83A2h]	;@1F246
	cmp	word ptr es:[bx+0Ah], 0	;@1F24A
	je	@@70	;@1F24F
	push	word ptr es:[bx+0Ah]	;@1F251
	push	si	;@1F255
	xor	ax, ax	;@1F256
	push	ax	;@1F258
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1F259
	mov	bx, word ptr [bp+6]	;@1F25E
	mov	es, word ptr ds:[83A2h]	;@1F261
	mov	word ptr es:[bx+0Ah], ax	;@1F265
@@70:	mov	bx, word ptr [bp+6]	;@1F269
	mov	es, word ptr ds:[83A2h]	;@1F26C
	push	word ptr es:[bx+0Ch]	;@1F270
	push	si	;@1F274
	push	word ptr es:[bx+0Ah]	;@1F275
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1F279
	mov	bx, word ptr [bp+6]	;@1F27E
	mov	es, word ptr ds:[83A2h]	;@1F281
	mov	word ptr es:[bx+0Ch], ax	;@1F285
	mov	bx, word ptr es:[bx+0Ch]	;@1F289
	cmp	word ptr es:[bx], 0	;@1F28D
	jne	@@73	;@1F291
	xor	ax, ax	;@1F293
@@71:	push	ax	;@1F295
	push	word ptr [bp+6]	;@1F296
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1F299
@@72:	jmp	@@81	;@1F29E
@@73:	push	si	;@1F2A1
	mov	bx, word ptr [bp+6]	;@1F2A2
	mov	es, word ptr ds:[83A2h]	;@1F2A5
	push	word ptr es:[bx+0Ch]	;@1F2A9
	db	9Ah, 0D4h, 0, 0D8h, 2	; lcall 0x2d8, 0xd4	;@1F2AD
	mov	bx, word ptr [bp+6]	;@1F2B2
	mov	es, word ptr ds:[83A2h]	;@1F2B5
	mov	word ptr es:[bx+0Ch], ax	;@1F2B9
	mov	bx, word ptr es:[bx+0Ch]	;@1F2BD
	mov	di, word ptr es:[bx+8]	;@1F2C1
	mov	es, word ptr ds:[65B6h]	;@1F2C5
	cmp	word ptr es:[di], 0Ch	;@1F2C9
	jne	@@74	;@1F2CD
	mov	ax, 0FAh	;@1F2CF
	jmp	@@71	;@1F2D2
@@74:	cmp	byte ptr ds:[64BCh], 0	;@1F2D4
	je	@@75	;@1F2D9
	push	word ptr [bp+6]	;@1F2DB
	push	word ptr [bp-4]	;@1F2DE
	db	9Ah, 3Eh, 0, 68h, 2	; lcall 0x268, 0x3e	;@1F2E1
	jmp	@@72	;@1F2E6
@@75:	push	ss	;@1F2E8
	lea	ax, [bp+6]	;@1F2E9
	push	ax	;@1F2EC
	push	cs	;@1F2ED
	call	@@6	;@1F2EE
	or	al, al	;@1F2F1
	je	@@76	;@1F2F3
	jmp	@@80	;@1F2F5
@@76:	mov	bx, word ptr [bp+6]	;@1F2F8
	mov	es, word ptr ds:[83A2h]	;@1F2FB
	push	word ptr es:[bx+0Ch]	;@1F2FF
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@1F303
	mov	bx, word ptr [bp+6]	;@1F308
	mov	es, word ptr ds:[83A2h]	;@1F30B
	mov	word ptr es:[bx+0Ch], ax	;@1F30F
	mov	bx, word ptr es:[bx+0Ch]	;@1F313
	mov	di, word ptr es:[bx+8]	;@1F317
	mov	es, word ptr ds:[65B6h]	;@1F31B
	cmp	word ptr es:[si], 0Ch	;@1F31F
	je	@@78	;@1F323
	push	si	;@1F325
	push	di	;@1F326
	mov	al, byte ptr ds:[60E8h]	;@1F327
	push	ax	;@1F32A
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@1F32B
	mov	ah, 0	;@1F330
	or	ax, ax	;@1F332
	jne	@@77	;@1F334
	mov	ax, 98h	;@1F336
	jmp	@@71	;@1F339
@@77:	push	si	;@1F33C
	mov	bx, word ptr [bp+6]	;@1F33D
	mov	es, word ptr ds:[83A2h]	;@1F340
	push	word ptr es:[bx+0Ch]	;@1F344
	push	word ptr es:[bx+0Ah]	;@1F348
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@1F34C
	mov	bx, word ptr [bp+6]	;@1F351
	mov	es, word ptr ds:[83A2h]	;@1F354
	mov	word ptr es:[bx+0Ch], ax	;@1F358
@@78:	mov	bx, word ptr [bp+6]	;@1F35C
	mov	es, word ptr ds:[83A2h]	;@1F35F
	cmp	word ptr es:[bx+0Ah], 0	;@1F363
	jne	@@79	;@1F368
	mov	ax, word ptr [bp+6]	;@1F36A
	mov	word ptr [bp-2], ax	;@1F36D
	mov	ax, word ptr es:[bx+0Ch]	;@1F370
	mov	word ptr [bp+6], ax	;@1F374
	push	word ptr [bp-2]	;@1F377
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@1F37A
	jmp	short @@80	;@1F37F
@@79:	mov	es, word ptr ds:[83A2h]	;@1F381
	mov	bx, word ptr [bp+6]	;@1F385
	mov	word ptr es:[bx], 12h	;@1F388
@@80:	mov	ax, word ptr [bp+6]	;@1F38D
@@81:	pop	di	;@1F390
	pop	si	;@1F391
	mov	sp, bp	;@1F392
	pop	bp	;@1F394
	retf	2	;@1F395
	push	bp	;@1F398
	mov	bp, sp	;@1F399
	push	si	;@1F39B
	mov	si, word ptr [bp+8]	;@1F39C
	push	ss	;@1F39F
	lea	ax, [bp+0Ch]	;@1F3A0
	push	ax	;@1F3A3
	push	word ptr [bp+0Ah]	;@1F3A4
	push	si	;@1F3A7
	push	word ptr [bp+6]	;@1F3A8
	call	PREPARE_BINARY_OPERANDS	;@1F3AB
	or	al, al	;@1F3AE
	je	@@83	;@1F3B0
@@82:	mov	ax, word ptr [bp+0Ch]	;@1F3B2
	jmp	@@90	;@1F3B5
@@83:	mov	es, word ptr ds:[83A2h]	;@1F3B8
	mov	bx, word ptr [bp+0Ch]	;@1F3BC
	cmp	word ptr es:[bx], 0Ch	;@1F3BF
	je	@@84	;@1F3C3
	cmp	word ptr es:[bx], 0Bh	;@1F3C5
	je	@@84	;@1F3C9
	cmp	word ptr es:[bx], 0Ah	;@1F3CB
	jne	@@85	;@1F3CF
@@84:	mov	es, word ptr ds:[65B6h]	;@1F3D1
	cmp	word ptr es:[si], 5	;@1F3D5
	jge	@@85	;@1F3D9
	mov	si, word ptr ds:[60E4h]	;@1F3DB
@@85:	mov	bx, word ptr [bp+0Ch]	;@1F3DF
	mov	es, word ptr ds:[83A2h]	;@1F3E2
	mov	bx, word ptr es:[bx+0Ah]	;@1F3E6
	mov	bx, word ptr es:[bx+8]	;@1F3EA
	mov	es, word ptr ds:[65B6h]	;@1F3EE
	mov	bx, word ptr es:[bx]	;@1F3F2
	test	byte ptr [bx+9EAh], 3	;@1F3F5
	jne	@@86	;@1F3FA
	mov	bx, word ptr [bp+0Ch]	;@1F3FC
	mov	es, word ptr ds:[83A2h]	;@1F3FF
	mov	bx, word ptr es:[bx+0Ah]	;@1F403
	mov	bx, word ptr es:[bx+8]	;@1F407
	mov	es, word ptr ds:[65B6h]	;@1F40B
	mov	bx, word ptr es:[bx]	;@1F40F
	test	byte ptr [bx+9EAh], 40h	;@1F412
	je	@@88	;@1F417
@@86:	mov	bx, word ptr [bp+0Ch]	;@1F419
	mov	es, word ptr ds:[83A2h]	;@1F41C
	mov	bx, word ptr es:[bx+0Ch]	;@1F420
	mov	bx, word ptr es:[bx+8]	;@1F424
	mov	es, word ptr ds:[65B6h]	;@1F428
	mov	bx, word ptr es:[bx]	;@1F42C
	test	byte ptr [bx+9EAh], 3	;@1F42F
	jne	@@87	;@1F434
	mov	bx, word ptr [bp+0Ch]	;@1F436
	mov	es, word ptr ds:[83A2h]	;@1F439
	mov	bx, word ptr es:[bx+0Ch]	;@1F43D
	mov	bx, word ptr es:[bx+8]	;@1F441
	mov	es, word ptr ds:[65B6h]	;@1F445
	mov	bx, word ptr es:[bx]	;@1F449
	test	byte ptr [bx+9EAh], 40h	;@1F44C
	je	@@88	;@1F451
@@87:	push	si	;@1F453
	push	word ptr [bp+0Ch]	;@1F454
	db	9Ah, 2Fh, 0, 0F8h, 1	; lcall 0x1f8, 0x2f	;@1F457
	mov	word ptr [bp+0Ch], ax	;@1F45C
	jmp	@@82	;@1F45F
@@88:	mov	bx, word ptr [bp+0Ch]	;@1F462
	mov	es, word ptr ds:[83A2h]	;@1F465
	mov	bx, word ptr es:[bx+0Ah]	;@1F469
	push	word ptr es:[bx+8]	;@1F46D
	mov	bx, word ptr [bp+0Ch]	;@1F471
	mov	bx, word ptr es:[bx+0Ch]	;@1F474
	push	word ptr es:[bx+8]	;@1F478
	mov	ax, 1	;@1F47C
	push	ax	;@1F47F
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@1F480
	or	al, al	;@1F485
	je	@@89	;@1F487
	jmp	@@82	;@1F489
@@89:	mov	ax, 107h	;@1F48C
	push	ax	;@1F48F
	push	word ptr [bp+0Ch]	;@1F490
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1F493
@@90:	pop	si	;@1F498
	pop	bp	;@1F499
	retf	8	;@1F49A
	push	bp	;@1F49D
	mov	bp, sp	;@1F49E
	push	si	;@1F4A0
	push	di	;@1F4A1
	push	ss	;@1F4A2
	lea	ax, [bp+8]	;@1F4A3
	push	ax	;@1F4A6
	push	word ptr [bp+6]	;@1F4A7
	xor	ax, ax	;@1F4AA
	push	ax	;@1F4AC
	mov	ax, 1	;@1F4AD
	push	ax	;@1F4B0
	call	PREPARE_BINARY_OPERANDS	;@1F4B1
	or	al, al	;@1F4B4
	je	@@91	;@1F4B6
	jmp	@@95	;@1F4B8
@@91:	mov	bx, word ptr [bp+8]	;@1F4BB
	mov	es, word ptr ds:[83A2h]	;@1F4BE
	mov	di, word ptr es:[bx+0Ah]	;@1F4C2
	cmp	word ptr es:[di], 0	;@1F4C6
	je	@@94	;@1F4CA
	push	word ptr es:[di+8]	;@1F4CC
	db	9Ah, 57h, 0, 0F8h, 1	; lcall 0x1f8, 0x57	;@1F4D0
	mov	es, word ptr ds:[83A2h]	;@1F4D5
	mov	word ptr es:[di+8], ax	;@1F4D9
	mov	si, ax	;@1F4DD
	mov	es, word ptr ds:[65B6h]	;@1F4DF
	cmp	word ptr es:[si], 4	;@1F4E3
	jge	@@92	;@1F4E7
	mov	si, word ptr ds:[60E4h]	;@1F4E9
	jmp	short @@93	;@1F4ED
@@92:	mov	es, word ptr ds:[65B6h]	;@1F4EF
	cmp	word ptr es:[si], 4	;@1F4F3
	jne	@@93	;@1F4F7
	mov	si, word ptr ds:[658Ah]	;@1F4F9
@@93:	push	si	;@1F4FD
	push	di	;@1F4FE
	xor	ax, ax	;@1F4FF
	push	ax	;@1F501
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@1F502
	mov	bx, word ptr [bp+8]	;@1F507
	mov	es, word ptr ds:[83A2h]	;@1F50A
	mov	word ptr es:[bx+0Ah], ax	;@1F50E
	mov	word ptr es:[bx+8], si	;@1F512
@@94:	mov	bx, word ptr [bp+8]	;@1F516
	mov	es, word ptr ds:[83A2h]	;@1F519
	cmp	word ptr es:[bx+0Ch], 0	;@1F51D
	je	@@95	;@1F522
	les	bx, dword ptr ds:[6638h]	;@1F524
	push	word ptr es:[bx+4]	;@1F528
	mov	bx, word ptr [bp+8]	;@1F52C
	mov	es, word ptr ds:[83A2h]	;@1F52F
	push	word ptr es:[bx+0Ch]	;@1F533
	xor	ax, ax	;@1F537
	push	ax	;@1F539
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@1F53A
	mov	bx, word ptr [bp+8]	;@1F53F
	mov	es, word ptr ds:[83A2h]	;@1F542
	mov	word ptr es:[bx+0Ch], ax	;@1F546
@@95:	mov	ax, word ptr [bp+8]	;@1F54A
	pop	di	;@1F54D
	pop	si	;@1F54E
	pop	bp	;@1F54F
	retf	4	;@1F550
	push	bp	;@1F553
	mov	bp, sp	;@1F554
	push	si	;@1F556
	mov	si, word ptr [bp+6]	;@1F557
	cmp	byte ptr ds:[64BCh], 0	;@1F55A
	je	@@96	;@1F55F
	push	ss	;@1F561
	lea	ax, [bp+8]	;@1F562
	push	ax	;@1F565
	push	si	;@1F566
	xor	ax, ax	;@1F567
	push	ax	;@1F569
	mov	ax, 17h	;@1F56A
	push	ax	;@1F56D
	call	PREPARE_BINARY_OPERANDS	;@1F56E
	or	al, al	;@1F571
	je	@@96	;@1F573
	jmp	short @@97	;@1F575
@@96:	mov	es, word ptr ds:[83A2h]	;@1F577
	mov	bx, word ptr [bp+8]	;@1F57B
	mov	word ptr es:[bx], 8	;@1F57E
	push	word ptr [bp+8]	;@1F583
	push	si	;@1F586
	xor	ax, ax	;@1F587
	push	ax	;@1F589
	nop	;@1F58A
	push	cs	;@1F58B
	call	L1F964	;@1F58C
	mov	word ptr [bp+8], ax	;@1F58F
	mov	bx, word ptr [bp+8]	;@1F592
	mov	es, word ptr ds:[83A2h]	;@1F595
	or	byte ptr es:[bx+6], 1	;@1F599
	mov	ax, 18h	;@1F59E
	push	ax	;@1F5A1
	push	word ptr [bp+8]	;@1F5A2
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@1F5A5
	push	ax	;@1F5AA
	xor	ax, ax	;@1F5AB
	push	ax	;@1F5AD
	push	ax	;@1F5AE
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1F5AF
	mov	word ptr [bp+8], ax	;@1F5B4
@@97:	mov	ax, word ptr [bp+8]	;@1F5B7
	pop	si	;@1F5BA
	pop	bp	;@1F5BB
	retf	4	;@1F5BC
BUILD_MEMBER_ACCESS:	inc	bp	;@1F5BF
	push	bp	;@1F5C0
	mov	bp, sp	;@1F5C1
	sub	sp, 6	;@1F5C3
	push	si	;@1F5C6
	push	di	;@1F5C7
	mov	si, word ptr [bp+4]	;@1F5C8
	mov	word ptr [bp-2], 0	;@1F5CB
	mov	es, word ptr ds:[83A2h]	;@1F5D0
	mov	bx, word ptr es:[si+0Ah]	;@1F5D4
	mov	ax, word ptr es:[bx+8]	;@1F5D8
	mov	word ptr [bp-4], ax	;@1F5DC
	mov	di, word ptr es:[si+0Ch]	;@1F5DF
	cmp	word ptr es:[di], 0	;@1F5E3
	jne	@@1	;@1F5E7
	xor	ax, ax	;@1F5E9
	push	ax	;@1F5EB
	push	si	;@1F5EC
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1F5ED
	jmp	@@11	;@1F5F2
@@1:	mov	es, word ptr ds:[83A2h]	;@1F5F5
	cmp	word ptr es:[di], 38h	;@1F5F9
	jne	@@2	;@1F5FD
	push	word ptr es:[di+0Ah]	;@1F5FF
	push	word ptr [bp-4]	;@1F603
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@1F606
	mov	word ptr [bp-2], ax	;@1F60B
	cmp	word ptr [bp-2], 0	;@1F60E
	jne	@@3	;@1F612
	mov	ax, 0D1h	;@1F614
	push	ax	;@1F617
	mov	es, word ptr ds:[83A2h]	;@1F618
	push	word ptr es:[di+0Ah]	;@1F61C
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@1F620
	push	dx	;@1F625
	push	ax	;@1F626
	push	word ptr [bp-4]	;@1F627
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@1F62A
	push	dx	;@1F62F
	push	ax	;@1F630
	push	si	;@1F631
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@1F632
	jmp	@@11	;@1F637
@@2:	mov	es, word ptr ds:[83A2h]	;@1F63A
	cmp	word ptr es:[di], 4Ah	;@1F63E
	jne	@@3	;@1F642
	mov	ax, word ptr es:[di+0Ah]	;@1F644
	mov	word ptr [bp-2], ax	;@1F648
@@3:	push	di	;@1F64B
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@1F64C
	push	word ptr [bp-2]	;@1F651
	mov	ax, di	;@1F654
	add	ax, 14h	;@1F656
	mov	dx, word ptr ds:[83A2h]	;@1F659
	mov	cx, 6	;@1F65D
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@1F660
	db	9Ah, 52h, 0, 0D8h, 2	; lcall 0x2d8, 0x52	;@1F665
	mov	es, word ptr ds:[83A2h]	;@1F66A
	mov	word ptr es:[si+0Ch], ax	;@1F66E
	mov	bx, word ptr [bp-2]	;@1F672
	mov	es, word ptr ds:[7AC0h]	;@1F675
	push	word ptr es:[bx+8]	;@1F679
	mov	bx, word ptr [bp-4]	;@1F67D
	mov	es, word ptr ds:[65B6h]	;@1F680
	test	byte ptr es:[bx+2], 2	;@1F684
	je	@@4	;@1F689
	mov	ax, 1	;@1F68B
	jmp	short @@5	;@1F68E
@@4:	xor	ax, ax	;@1F690
@@5:	push	ax	;@1F692
	mov	bx, word ptr [bp-4]	;@1F693
	mov	es, word ptr ds:[65B6h]	;@1F696
	test	byte ptr es:[bx+2], 1	;@1F69A
	je	@@6	;@1F69F
	mov	ax, 1	;@1F6A1
	jmp	short @@7	;@1F6A4
@@6:	xor	ax, ax	;@1F6A6
@@7:	push	ax	;@1F6A8
	db	9Ah, 39h, 0, 40h, 2	; lcall 0x240, 0x39	;@1F6A9
	mov	es, word ptr ds:[83A2h]	;@1F6AE
	mov	word ptr es:[si+8], ax	;@1F6B2
	mov	bx, word ptr [bp-2]	;@1F6B6
	mov	es, word ptr ds:[7AC0h]	;@1F6B9
	test	byte ptr es:[bx+4], 40h	;@1F6BD
	je	@@10	;@1F6C2
	mov	es, word ptr ds:[83A2h]	;@1F6C4
	mov	bx, word ptr es:[si+8]	;@1F6C8
	mov	es, word ptr ds:[65B6h]	;@1F6CC
	cmp	word ptr es:[bx], 6	;@1F6D0
	jle	@@10	;@1F6D4
	mov	es, word ptr ds:[83A2h]	;@1F6D6
	mov	ax, word ptr es:[si+8]	;@1F6DA
	mov	word ptr [bp-6], ax	;@1F6DE
	mov	es, word ptr ds:[65B6h]	;@1F6E1
	mov	bx, word ptr [bp-6]	;@1F6E5
	mov	bx, word ptr es:[bx]	;@1F6E8
	test	byte ptr [bx+9EAh], 20h	;@1F6EB
	je	@@8	;@1F6F0
	les	bx, dword ptr ds:[6638h]	;@1F6F2
	mov	ax, word ptr es:[bx+0Ch]	;@1F6F6
	jmp	short @@9	;@1F6FA
@@8:	mov	ax, word ptr ds:[60E4h]	;@1F6FC
@@9:	mov	es, word ptr ds:[83A2h]	;@1F6FF
	mov	word ptr es:[si+8], ax	;@1F703
	or	byte ptr es:[si+6], 1	;@1F707
	push	word ptr [bp-6]	;@1F70C
	push	si	;@1F70F
	xor	ax, ax	;@1F710
	push	ax	;@1F712
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@1F713
	jmp	short @@11	;@1F718
@@10:	mov	es, word ptr ds:[83A2h]	;@1F71A
	or	byte ptr es:[si+6], 1	;@1F71E
	mov	ax, si	;@1F723
@@11:	pop	di	;@1F725
	pop	si	;@1F726
	mov	sp, bp	;@1F727
	pop	bp	;@1F729
	dec	bp	;@1F72A
	ret	2	;@1F72B
	push	bp	;@1F72E
	mov	bp, sp	;@1F72F
	push	si	;@1F731
	push	di	;@1F732
	mov	si, word ptr [bp+8]	;@1F733
	mov	es, word ptr ds:[83A2h]	;@1F736
	push	word ptr es:[si+0Ah]	;@1F73A
	xor	ax, ax	;@1F73E
	push	ax	;@1F740
	push	ax	;@1F741
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1F742
	push	ax	;@1F747
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@1F748
	mov	es, word ptr ds:[83A2h]	;@1F74D
	mov	word ptr es:[si+0Ah], ax	;@1F751
	mov	di, ax	;@1F755
	cmp	word ptr es:[di], 0	;@1F757
	jne	@@14	;@1F75B
	xor	ax, ax	;@1F75D
@@12:	push	ax	;@1F75F
	push	si	;@1F760
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1F761
@@13:	jmp	short @@17	;@1F766
@@14:	mov	es, word ptr ds:[83A2h]	;@1F768
	mov	bx, word ptr es:[di+8]	;@1F76C
	mov	es, word ptr ds:[65B6h]	;@1F770
	mov	bx, word ptr es:[bx]	;@1F774
	mov	al, byte ptr [bx+9EAh]	;@1F777
	mov	ah, 0	;@1F77B
	test	ax, 40h	;@1F77D
	jne	@@15	;@1F780
	mov	ax, 0EFh	;@1F782
	jmp	@@12	;@1F785
@@15:	cmp	byte ptr ds:[64BCh], 0	;@1F787
	je	@@16	;@1F78C
	push	si	;@1F78E
	mov	al, byte ptr [bp+6]	;@1F78F
	push	ax	;@1F792
	db	9Ah, 39h, 0, 68h, 2	; lcall 0x268, 0x39	;@1F793
	jmp	@@13	;@1F798
@@16:	push	si	;@1F79A
	call	BUILD_MEMBER_ACCESS	;@1F79B
@@17:	pop	di	;@1F79E
	pop	si	;@1F79F
	pop	bp	;@1F7A0
	retf	4	;@1F7A1
	push	bp	;@1F7A4
	mov	bp, sp	;@1F7A5
	dec	sp	;@1F7A7
	dec	sp	;@1F7A8
	push	si	;@1F7A9
	mov	bx, word ptr [bp+0Ah]	;@1F7AA
	mov	es, word ptr ds:[83A2h]	;@1F7AD
	push	word ptr es:[bx+0Ah]	;@1F7B1
	xor	ax, ax	;@1F7B5
	push	ax	;@1F7B7
	push	ax	;@1F7B8
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1F7B9
	push	ax	;@1F7BE
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@1F7BF
	mov	si, ax	;@1F7C4
	mov	bx, word ptr [bp+0Ah]	;@1F7C6
	mov	es, word ptr ds:[83A2h]	;@1F7C9
	mov	word ptr es:[bx+0Ah], ax	;@1F7CD
	cmp	word ptr es:[si], 0	;@1F7D1
	jne	@@20	;@1F7D5
@@18:	xor	ax, ax	;@1F7D7
@@19:	push	ax	;@1F7D9
	push	word ptr [bp+0Ah]	;@1F7DA
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1F7DD
	jmp	@@33	;@1F7E2
@@20:	mov	es, word ptr ds:[83A2h]	;@1F7E5
	mov	bx, word ptr es:[si+8]	;@1F7E9
	mov	es, word ptr ds:[65B6h]	;@1F7ED
	cmp	word ptr es:[bx], 0Dh	;@1F7F1
	jne	@@21	;@1F7F5
	mov	es, word ptr ds:[83A2h]	;@1F7F7
	mov	bx, word ptr es:[si+8]	;@1F7FB
	mov	es, word ptr ds:[65B6h]	;@1F7FF
	cmp	word ptr es:[bx+9], 0	;@1F803
	je	@@21	;@1F808
	push	si	;@1F80A
	db	9Ah, 4Dh, 0, 0F8h, 1	; lcall 0x1f8, 0x4d	;@1F80B
	push	ax	;@1F810
	xor	ax, ax	;@1F811
	push	ax	;@1F813
	push	ax	;@1F814
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1F815
	mov	si, ax	;@1F81A
@@21:	cmp	byte ptr ds:[64BCh], 0	;@1F81C
	jne	@@22	;@1F821
	jmp	@@28	;@1F823
@@22:	mov	es, word ptr ds:[83A2h]	;@1F826
	mov	bx, word ptr es:[si+8]	;@1F82A
	mov	es, word ptr ds:[65B6h]	;@1F82E
	mov	bx, word ptr es:[bx]	;@1F832
	test	byte ptr [bx+9EAh], 40h	;@1F835
	jne	@@23	;@1F83A
	jmp	@@28	;@1F83C
@@23:	mov	es, word ptr ds:[83A2h]	;@1F83F
	mov	bx, word ptr [bp+0Ah]	;@1F843
	cmp	word ptr es:[bx], 3Dh	;@1F846
	jne	@@27	;@1F84A
	jmp	short @@26	;@1F84C
@@24:	mov	ax, 30h	;@1F84E
	push	ax	;@1F851
	push	si	;@1F852
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@1F853
	mov	word ptr [bp-2], ax	;@1F858
	push	ss	;@1F85B
	lea	ax, [bp-2]	;@1F85C
	push	ax	;@1F85F
	xor	ax, ax	;@1F860
	push	ax	;@1F862
	push	ax	;@1F863
	db	9Ah, 39h, 0, 50h, 2	; lcall 0x250, 0x39	;@1F864
	or	al, al	;@1F869
	je	@@25	;@1F86B
	mov	si, word ptr [bp-2]	;@1F86D
	jmp	short @@26	;@1F870
@@25:	push	word ptr [bp-2]	;@1F872
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@1F875
	jmp	short @@28	;@1F87A
@@26:	mov	es, word ptr ds:[83A2h]	;@1F87C
	mov	bx, word ptr es:[si+8]	;@1F880
	mov	es, word ptr ds:[65B6h]	;@1F884
	mov	bx, word ptr es:[bx]	;@1F888
	mov	al, byte ptr [bx+9EAh]	;@1F88B
	mov	ah, 0	;@1F88F
	test	ax, 40h	;@1F891
	jne	@@24	;@1F894
	jmp	short @@28	;@1F896
@@27:	mov	bx, word ptr [bp+0Ah]	;@1F898
	mov	es, word ptr ds:[83A2h]	;@1F89B
	push	word ptr es:[bx+0Ch]	;@1F89F
	xor	ax, ax	;@1F8A3
	push	ax	;@1F8A5
	push	ax	;@1F8A6
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1F8A7
	mov	bx, word ptr [bp+0Ah]	;@1F8AC
	mov	es, word ptr ds:[83A2h]	;@1F8AF
	mov	word ptr es:[bx+0Ch], ax	;@1F8B3
	push	ss	;@1F8B7
	lea	ax, [bp+0Ah]	;@1F8B8
	push	ax	;@1F8BB
	xor	ax, ax	;@1F8BC
	push	ax	;@1F8BE
	push	word ptr [bp+8]	;@1F8BF
	db	9Ah, 20h, 0, 50h, 2	; lcall 0x250, 0x20	;@1F8C2
	or	al, al	;@1F8C7
	je	@@28	;@1F8C9
	jmp	@@32	;@1F8CB
@@28:	mov	es, word ptr ds:[83A2h]	;@1F8CE
	cmp	word ptr es:[si], 0	;@1F8D2
	jne	@@29	;@1F8D6
	jmp	@@18	;@1F8D8
@@29:	mov	bx, word ptr [bp+0Ah]	;@1F8DB
	mov	es, word ptr ds:[83A2h]	;@1F8DE
	mov	word ptr es:[bx+0Ah], si	;@1F8E2
	mov	bx, word ptr es:[si+8]	;@1F8E6
	mov	es, word ptr ds:[65B6h]	;@1F8EA
	mov	bx, word ptr es:[bx]	;@1F8EE
	mov	al, byte ptr [bx+9EAh]	;@1F8F1
	mov	ah, 0	;@1F8F5
	test	ax, 14h	;@1F8F7
	jne	@@30	;@1F8FA
	mov	ax, 51h	;@1F8FC
	jmp	@@19	;@1F8FF
@@30:	mov	es, word ptr ds:[83A2h]	;@1F902
	mov	bx, word ptr es:[si+8]	;@1F906
	mov	es, word ptr ds:[65B6h]	;@1F90A
	mov	bx, word ptr es:[bx]	;@1F90E
	test	byte ptr [bx+9EAh], 14h	;@1F911
	je	@@31	;@1F916
	mov	es, word ptr ds:[83A2h]	;@1F918
	mov	bx, word ptr es:[si+8]	;@1F91C
	mov	es, word ptr ds:[65B6h]	;@1F920
	mov	bx, word ptr es:[bx+7]	;@1F924
	cmp	word ptr es:[bx], 0Ch	;@1F928
	jne	@@31	;@1F92C
	mov	ax, 0FAh	;@1F92E
	jmp	@@19	;@1F931
@@31:	push	si	;@1F934
	db	9Ah, 3Eh, 0, 0F8h, 1	; lcall 0x1f8, 0x3e	;@1F935
	mov	bx, word ptr [bp+0Ah]	;@1F93A
	mov	es, word ptr ds:[83A2h]	;@1F93D
	mov	word ptr es:[bx+0Ah], ax	;@1F941
	mov	ax, word ptr [bp+6]	;@1F945
	mov	word ptr es:[bx], ax	;@1F948
	push	word ptr [bp+0Ah]	;@1F94B
	xor	ax, ax	;@1F94E
	push	ax	;@1F950
	push	ax	;@1F951
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1F952
	mov	word ptr [bp+0Ah], ax	;@1F957
@@32:	mov	ax, word ptr [bp+0Ah]	;@1F95A
@@33:	pop	si	;@1F95D
	mov	sp, bp	;@1F95E
	pop	bp	;@1F960
	retf	6	;@1F961
L1F964:	push	bp	;@1F964
	mov	bp, sp	;@1F965
	dec	sp	;@1F967
	dec	sp	;@1F968
	push	si	;@1F969
	push	di	;@1F96A
	push	ss	;@1F96B
	lea	ax, [bp+0Ah]	;@1F96C
	push	ax	;@1F96F
	push	word ptr [bp+8]	;@1F970
	push	word ptr [bp+6]	;@1F973
	mov	ax, 17h	;@1F976
	push	ax	;@1F979
	call	PREPARE_BINARY_OPERANDS	;@1F97A
	or	al, al	;@1F97D
	je	@@1	;@1F97F
	jmp	@@14	;@1F981
@@1:	mov	bx, word ptr [bp+0Ah]	;@1F984
	mov	es, word ptr ds:[83A2h]	;@1F987
	mov	bx, word ptr es:[bx+0Ah]	;@1F98B
	mov	bx, word ptr es:[bx+8]	;@1F98F
	mov	es, word ptr ds:[65B6h]	;@1F993
	cmp	word ptr es:[bx], 0Eh	;@1F997
	je	@@2	;@1F99B
	mov	bx, word ptr [bp+0Ah]	;@1F99D
	mov	es, word ptr ds:[83A2h]	;@1F9A0
	mov	bx, word ptr es:[bx+0Ch]	;@1F9A4
	mov	bx, word ptr es:[bx+8]	;@1F9A8
	mov	es, word ptr ds:[65B6h]	;@1F9AC
	mov	bx, word ptr es:[bx]	;@1F9B0
	test	byte ptr [bx+9EAh], 14h	;@1F9B3
	je	@@2	;@1F9B8
	push	word ptr [bp+0Ah]	;@1F9BA
	db	9Ah, 48h, 0, 0D8h, 2	; lcall 0x2d8, 0x48	;@1F9BD
	mov	word ptr [bp+0Ah], ax	;@1F9C2
@@2:	mov	bx, word ptr [bp+0Ah]	;@1F9C5
	mov	es, word ptr ds:[83A2h]	;@1F9C8
	mov	bx, word ptr es:[bx+0Ah]	;@1F9CC
	mov	di, word ptr es:[bx+8]	;@1F9D0
	mov	es, word ptr ds:[65B6h]	;@1F9D4
	mov	bx, word ptr es:[di]	;@1F9D8
	mov	al, byte ptr [bx+9EAh]	;@1F9DB
	mov	ah, 0	;@1F9DF
	test	ax, 14h	;@1F9E1
	jne	@@4	;@1F9E4
	push	word ptr [bp+6]	;@1F9E6
	push	word ptr [bp+0Ah]	;@1F9E9
	db	9Ah, 2Fh, 0, 0F8h, 1	; lcall 0x1f8, 0x2f	;@1F9EC
@@3:	jmp	@@15	;@1F9F1
@@4:	mov	bx, word ptr [bp+0Ah]	;@1F9F4
	mov	es, word ptr ds:[83A2h]	;@1F9F7
	mov	bx, word ptr es:[bx+0Ch]	;@1F9FB
	mov	si, word ptr es:[bx+8]	;@1F9FF
	mov	es, word ptr ds:[65B6h]	;@1FA03
	mov	bx, word ptr es:[si]	;@1FA07
	test	byte ptr [bx+9EAh], 1	;@1FA0A
	je	@@5	;@1FA0F
	push	word ptr [bp+0Ah]	;@1FA11
	call	SCALE_POINTER_OPERAND	;@1FA14
	jmp	@@15	;@1FA17
@@5:	mov	es, word ptr ds:[65B6h]	;@1FA1A
	mov	bx, word ptr es:[si]	;@1FA1E
	mov	al, byte ptr [bx+9EAh]	;@1FA21
	mov	ah, 0	;@1FA25
	test	ax, 14h	;@1FA27
	jne	@@6	;@1FA2A
	mov	ax, 107h	;@1FA2C
	jmp	short @@10	;@1FA2F
@@6:	mov	es, word ptr ds:[65B6h]	;@1FA31
	cmp	word ptr es:[si], 0Eh	;@1FA35
	jne	@@7	;@1FA39
	mov	word ptr [bp-2], si	;@1FA3B
	mov	si, di	;@1FA3E
	mov	di, word ptr [bp-2]	;@1FA40
	push	word ptr [bp+0Ah]	;@1FA43
	db	9Ah, 48h, 0, 0D8h, 2	; lcall 0x2d8, 0x48	;@1FA46
	mov	word ptr [bp+0Ah], ax	;@1FA4B
@@7:	mov	es, word ptr ds:[65B6h]	;@1FA4E
	cmp	word ptr es:[di], 0Eh	;@1FA52
	jne	@@9	;@1FA56
	cmp	word ptr es:[si], 0Eh	;@1FA58
	je	@@9	;@1FA5C
	cmp	word ptr es:[si], 0Fh	;@1FA5E
	je	@@9	;@1FA62
	push	word ptr es:[di+7]	;@1FA64
	push	word ptr es:[si+7]	;@1FA68
	xor	ax, ax	;@1FA6C
	push	ax	;@1FA6E
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@1FA6F
	or	al, al	;@1FA74
	jne	@@11	;@1FA76
	mov	es, word ptr ds:[65B6h]	;@1FA78
	mov	bx, word ptr es:[di]	;@1FA7C
	test	byte ptr [bx+9EAh], 14h	;@1FA7F
	je	@@8	;@1FA84
	mov	bx, word ptr es:[di+7]	;@1FA86
	cmp	word ptr es:[bx], 0Ch	;@1FA8A
	je	@@11	;@1FA8E
@@8:	mov	es, word ptr ds:[65B6h]	;@1FA90
	mov	bx, word ptr es:[si]	;@1FA94
	test	byte ptr [bx+9EAh], 14h	;@1FA97
	je	@@9	;@1FA9C
	mov	bx, word ptr es:[si+7]	;@1FA9E
	cmp	word ptr es:[bx], 0Ch	;@1FAA2
	je	@@11	;@1FAA6
@@9:	mov	ax, 52h	;@1FAA8
@@10:	push	ax	;@1FAAB
	push	word ptr [bp+0Ah]	;@1FAAC
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1FAAF
	jmp	@@3	;@1FAB4
@@11:	mov	es, word ptr ds:[83A2h]	;@1FAB7
	mov	bx, word ptr [bp+0Ah]	;@1FABB
	mov	word ptr es:[bx], 2Dh	;@1FABE
	mov	es, word ptr ds:[65B6h]	;@1FAC3
	mov	bx, word ptr es:[di]	;@1FAC7
	test	byte ptr [bx+9EAh], 14h	;@1FACA
	je	@@12	;@1FACF
	mov	bx, word ptr es:[di+7]	;@1FAD1
	cmp	word ptr es:[bx], 0Ch	;@1FAD5
	jne	@@12	;@1FAD9
	mov	ax, si	;@1FADB
	jmp	short @@13	;@1FADD
@@12:	mov	ax, di	;@1FADF
@@13:	mov	es, word ptr ds:[65B6h]	;@1FAE1
	mov	bx, ax	;@1FAE5
	push	word ptr es:[bx+7]	;@1FAE7
	mov	ax, 0Fh	;@1FAEB
	push	ax	;@1FAEE
	mov	al, 0	;@1FAEF
	push	ax	;@1FAF1
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@1FAF2
	mov	bx, word ptr [bp+0Ah]	;@1FAF7
	mov	es, word ptr ds:[83A2h]	;@1FAFA
	mov	word ptr es:[bx+8], ax	;@1FAFE
@@14:	mov	ax, word ptr [bp+0Ah]	;@1FB02
@@15:	pop	di	;@1FB05
	pop	si	;@1FB06
	mov	sp, bp	;@1FB07
	pop	bp	;@1FB09
	retf	6	;@1FB0A
	push	bp	;@1FB0D
	mov	bp, sp	;@1FB0E
	push	si	;@1FB10
	push	di	;@1FB11
	mov	si, word ptr [bp+6]	;@1FB12
	push	ss	;@1FB15
	lea	ax, [bp+0Ah]	;@1FB16
	push	ax	;@1FB19
	push	word ptr [bp+8]	;@1FB1A
	push	si	;@1FB1D
	mov	ax, 7	;@1FB1E
	push	ax	;@1FB21
	call	PREPARE_BINARY_OPERANDS	;@1FB22
	or	al, al	;@1FB25
	je	@@17	;@1FB27
@@16:	mov	ax, word ptr [bp+0Ah]	;@1FB29
	jmp	@@33	;@1FB2C
@@17:	mov	bx, word ptr [bp+0Ah]	;@1FB2F
	mov	es, word ptr ds:[83A2h]	;@1FB32
	mov	bx, word ptr es:[bx+0Ah]	;@1FB36
	mov	bx, word ptr es:[bx+8]	;@1FB3A
	mov	es, word ptr ds:[65B6h]	;@1FB3E
	mov	bx, word ptr es:[bx]	;@1FB42
	test	byte ptr [bx+9EAh], 14h	;@1FB45
	jne	@@18	;@1FB4A
	jmp	@@31	;@1FB4C
@@18:	mov	bx, word ptr [bp+0Ah]	;@1FB4F
	mov	es, word ptr ds:[83A2h]	;@1FB52
	mov	bx, word ptr es:[bx+0Ch]	;@1FB56
	mov	bx, word ptr es:[bx+8]	;@1FB5A
	mov	es, word ptr ds:[65B6h]	;@1FB5E
	mov	bx, word ptr es:[bx]	;@1FB62
	test	byte ptr [bx+9EAh], 14h	;@1FB65
	jne	@@19	;@1FB6A
	jmp	@@29	;@1FB6C
@@19:	push	si	;@1FB6F
	push	word ptr [bp+0Ah]	;@1FB70
	db	9Ah, 43h, 0, 0F8h, 1	; lcall 0x1f8, 0x43	;@1FB73
	mov	bx, word ptr [bp+0Ah]	;@1FB78
	mov	es, word ptr ds:[83A2h]	;@1FB7B
	mov	bx, word ptr es:[bx+0Ah]	;@1FB7F
	mov	bx, word ptr es:[bx+8]	;@1FB83
	mov	es, word ptr ds:[65B6h]	;@1FB87
	push	word ptr es:[bx+7]	;@1FB8B
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1FB8F
	mov	di, ax	;@1FB94
	mov	bx, word ptr [bp+0Ah]	;@1FB96
	mov	es, word ptr ds:[83A2h]	;@1FB99
	mov	bx, word ptr es:[bx+0Ah]	;@1FB9D
	push	word ptr es:[bx+8]	;@1FBA1
	mov	bx, word ptr [bp+0Ah]	;@1FBA5
	mov	bx, word ptr es:[bx+0Ch]	;@1FBA8
	push	word ptr es:[bx+8]	;@1FBAC
	mov	ax, 2	;@1FBB0
	push	ax	;@1FBB3
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@1FBB4
	or	al, al	;@1FBB9
	jne	@@22	;@1FBBB
	cmp	byte ptr ds:[60E8h], 0	;@1FBBD
	jne	@@20	;@1FBC2
	jmp	@@28	;@1FBC4
@@20:	mov	bx, word ptr [bp+0Ah]	;@1FBC7
	mov	es, word ptr ds:[83A2h]	;@1FBCA
	mov	bx, word ptr es:[bx+0Ch]	;@1FBCE
	mov	bx, word ptr es:[bx+8]	;@1FBD2
	mov	es, word ptr ds:[65B6h]	;@1FBD6
	push	word ptr es:[bx+7]	;@1FBDA
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@1FBDE
	or	dx, dx	;@1FBE3
	je	@@21	;@1FBE5
	jmp	@@28	;@1FBE7
@@21:	cmp	ax, di	;@1FBEA
	je	@@22	;@1FBEC
	jmp	@@28	;@1FBEE
@@22:	mov	bx, word ptr [bp+0Ah]	;@1FBF1
	mov	es, word ptr ds:[83A2h]	;@1FBF4
	mov	bx, word ptr es:[bx+0Ch]	;@1FBF8
	push	word ptr es:[bx+8]	;@1FBFC
	mov	bx, word ptr [bp+0Ah]	;@1FC00
	push	word ptr es:[bx+0Ah]	;@1FC03
	xor	ax, ax	;@1FC07
	push	ax	;@1FC09
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@1FC0A
	mov	bx, word ptr [bp+0Ah]	;@1FC0F
	mov	es, word ptr ds:[83A2h]	;@1FC12
	mov	word ptr es:[bx+0Ah], ax	;@1FC16
	or	di, di	;@1FC1A
	jne	@@24	;@1FC1C
	mov	ax, 108h	;@1FC1E
@@23:	push	ax	;@1FC21
	push	word ptr [bp+0Ah]	;@1FC22
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1FC25
	jmp	@@33	;@1FC2A
@@24:	mov	bx, word ptr [bp+0Ah]	;@1FC2D
	mov	es, word ptr ds:[83A2h]	;@1FC30
	or	byte ptr es:[bx+6], 1	;@1FC34
	mov	bx, word ptr es:[bx+0Ah]	;@1FC39
	mov	bx, word ptr es:[bx+8]	;@1FC3D
	mov	es, word ptr ds:[65B6h]	;@1FC41
	cmp	word ptr es:[bx], 0Dh	;@1FC45
	jne	@@25	;@1FC49
	mov	ax, word ptr ds:[60E4h]	;@1FC4B
	jmp	short @@26	;@1FC4E
@@25:	mov	ax, word ptr ds:[64B8h]	;@1FC50
@@26:	mov	bx, word ptr [bp+0Ah]	;@1FC53
	mov	es, word ptr ds:[83A2h]	;@1FC56
	mov	word ptr es:[bx+8], ax	;@1FC5A
	mov	ax, 19h	;@1FC5E
	push	ax	;@1FC61
	xor	ax, ax	;@1FC62
	push	ax	;@1FC64
	push	di	;@1FC65
	push	word ptr [bp+0Ah]	;@1FC66
	push	word ptr es:[bx+8]	;@1FC69
	call	SCALE_BY_ELEMENT_SIZE	;@1FC6D
	mov	word ptr [bp+0Ah], ax	;@1FC70
	mov	es, word ptr ds:[65B6h]	;@1FC73
	mov	ax, word ptr es:[si]	;@1FC77
	mov	bx, word ptr ds:[65FCh]	;@1FC7A
	cmp	ax, word ptr es:[bx]	;@1FC7E
	jl	@@27	;@1FC81
	mov	ax, word ptr es:[bx]	;@1FC83
	mov	bx, word ptr [bp+0Ah]	;@1FC86
	mov	es, word ptr ds:[83A2h]	;@1FC89
	mov	bx, word ptr es:[bx+8]	;@1FC8D
	mov	es, word ptr ds:[65B6h]	;@1FC91
	cmp	ax, word ptr es:[bx]	;@1FC95
	jle	@@27	;@1FC98
	push	word ptr ds:[65FCh]	;@1FC9A
	push	word ptr [bp+0Ah]	;@1FC9E
	xor	ax, ax	;@1FCA1
	push	ax	;@1FCA3
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@1FCA4
	mov	word ptr [bp+0Ah], ax	;@1FCA9
	jmp	@@16	;@1FCAC
@@27:	jmp	@@16	;@1FCAF
@@28:	jmp	short @@30	;@1FCB2
@@29:	mov	bx, word ptr [bp+0Ah]	;@1FCB4
	mov	es, word ptr ds:[83A2h]	;@1FCB7
	mov	bx, word ptr es:[bx+0Ch]	;@1FCBB
	mov	bx, word ptr es:[bx+8]	;@1FCBF
	mov	es, word ptr ds:[65B6h]	;@1FCC3
	mov	bx, word ptr es:[bx]	;@1FCC7
	test	byte ptr [bx+9EAh], 1	;@1FCCA
	je	@@30	;@1FCCF
	push	word ptr [bp+0Ah]	;@1FCD1
	call	SCALE_POINTER_OPERAND	;@1FCD4
	jmp	short @@33	;@1FCD7
@@30:	mov	ax, 107h	;@1FCD9
	jmp	@@23	;@1FCDC
@@31:	mov	bx, word ptr [bp+0Ah]	;@1FCDF
	mov	es, word ptr ds:[83A2h]	;@1FCE2
	mov	bx, word ptr es:[bx+0Ch]	;@1FCE6
	mov	bx, word ptr es:[bx+8]	;@1FCEA
	mov	es, word ptr ds:[65B6h]	;@1FCEE
	mov	bx, word ptr es:[bx]	;@1FCF2
	test	byte ptr [bx+9EAh], 14h	;@1FCF5
	je	@@32	;@1FCFA
	mov	ax, 53h	;@1FCFC
	jmp	@@23	;@1FCFF
@@32:	push	si	;@1FD02
	push	word ptr [bp+0Ah]	;@1FD03
	db	9Ah, 2Fh, 0, 0F8h, 1	; lcall 0x1f8, 0x2f	;@1FD06
@@33:	pop	di	;@1FD0B
	pop	si	;@1FD0C
	pop	bp	;@1FD0D
	retf	6	;@1FD0E
	push	bp	;@1FD11
	mov	bp, sp	;@1FD12
	dec	sp	;@1FD14
	dec	sp	;@1FD15
	mov	bx, word ptr [bp+8]	;@1FD16
	mov	es, word ptr ds:[83A2h]	;@1FD19
	push	word ptr es:[bx+0Ah]	;@1FD1D
	xor	ax, ax	;@1FD21
	push	ax	;@1FD23
	push	ax	;@1FD24
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1FD25
	push	ax	;@1FD2A
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@1FD2B
	push	ax	;@1FD30
	db	9Ah, 5Ch, 0, 0F8h, 1	; lcall 0x1f8, 0x5c	;@1FD31
	mov	bx, word ptr [bp+8]	;@1FD36
	mov	es, word ptr ds:[83A2h]	;@1FD39
	mov	word ptr es:[bx+0Ah], ax	;@1FD3D
	mov	bx, word ptr ds:[65B4h]	;@1FD41
	mov	es, word ptr ds:[7A46h]	;@1FD45
	mov	ax, word ptr es:[bx+10h]	;@1FD49
	mov	word ptr [bp-2], ax	;@1FD4D
	mov	bx, word ptr [bp+8]	;@1FD50
	mov	es, word ptr ds:[83A2h]	;@1FD53
	push	word ptr es:[bx+0Ch]	;@1FD57
	xor	ax, ax	;@1FD5B
	push	ax	;@1FD5D
	push	ax	;@1FD5E
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@1FD5F
	push	ax	;@1FD64
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@1FD65
	push	ax	;@1FD6A
	db	9Ah, 5Ch, 0, 0F8h, 1	; lcall 0x1f8, 0x5c	;@1FD6B
	mov	bx, word ptr [bp+8]	;@1FD70
	mov	es, word ptr ds:[83A2h]	;@1FD73
	mov	word ptr es:[bx+0Ch], ax	;@1FD77
	mov	ax, word ptr ds:[60E4h]	;@1FD7B
	mov	word ptr es:[bx+8], ax	;@1FD7E
	mov	bx, word ptr es:[bx+0Ah]	;@1FD82
	mov	bx, word ptr es:[bx+8]	;@1FD86
	mov	es, word ptr ds:[65B6h]	;@1FD8A
	cmp	word ptr es:[bx], 0	;@1FD8E
	je	@@34	;@1FD92
	mov	bx, word ptr [bp+8]	;@1FD94
	mov	es, word ptr ds:[83A2h]	;@1FD97
	mov	bx, word ptr es:[bx+0Ch]	;@1FD9B
	mov	bx, word ptr es:[bx+8]	;@1FD9F
	mov	es, word ptr ds:[65B6h]	;@1FDA3
	cmp	word ptr es:[bx], 0	;@1FDA7
	jne	@@36	;@1FDAB
@@34:	xor	ax, ax	;@1FDAD
@@35:	push	ax	;@1FDAF
	push	word ptr [bp+8]	;@1FDB0
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@1FDB3
	jmp	@@43	;@1FDB8
@@36:	mov	bx, word ptr [bp+8]	;@1FDBB
	mov	es, word ptr ds:[83A2h]	;@1FDBE
	mov	bx, word ptr es:[bx+0Ah]	;@1FDC2
	mov	bx, word ptr es:[bx+8]	;@1FDC6
	mov	es, word ptr ds:[65B6h]	;@1FDCA
	cmp	word ptr es:[bx], 0Ch	;@1FDCE
	je	@@37	;@1FDD2
	mov	bx, word ptr [bp+8]	;@1FDD4
	mov	es, word ptr ds:[83A2h]	;@1FDD7
	mov	bx, word ptr es:[bx+0Ch]	;@1FDDB
	mov	bx, word ptr es:[bx+8]	;@1FDDF
	mov	es, word ptr ds:[65B6h]	;@1FDE3
	cmp	word ptr es:[bx], 0Ch	;@1FDE7
	jne	@@38	;@1FDEB
@@37:	mov	ax, 0FAh	;@1FDED
	jmp	@@35	;@1FDF0
@@38:	cmp	byte ptr ds:[64BCh], 0	;@1FDF2
	je	@@40	;@1FDF7
	push	ss	;@1FDF9
	lea	ax, [bp+8]	;@1FDFA
	push	ax	;@1FDFD
	mov	ax, 7	;@1FDFE
	push	ax	;@1FE01
	push	word ptr [bp+6]	;@1FE02
	db	9Ah, 20h, 0, 50h, 2	; lcall 0x250, 0x20	;@1FE05
	or	al, al	;@1FE0A
	je	@@39	;@1FE0C
	jmp	short @@42	;@1FE0E
@@39:	mov	bx, word ptr [bp+8]	;@1FE10
	mov	es, word ptr ds:[83A2h]	;@1FE13
	push	word ptr es:[bx+0Ch]	;@1FE17
	db	9Ah, 2Ah, 0, 60h, 2	; lcall 0x260, 0x2a	;@1FE1B
	mov	bx, word ptr [bp+8]	;@1FE20
	mov	es, word ptr ds:[83A2h]	;@1FE23
	mov	word ptr es:[bx+0Ch], ax	;@1FE27
	push	word ptr es:[bx+0Ch]	;@1FE2B
	push	word ptr [bp-2]	;@1FE2F
	db	9Ah, 5Ch, 0, 0D8h, 2	; lcall 0x2d8, 0x5c	;@1FE32
	mov	bx, word ptr [bp+8]	;@1FE37
	mov	es, word ptr ds:[83A2h]	;@1FE3A
	mov	word ptr es:[bx+0Ch], ax	;@1FE3E
	push	word ptr es:[bx+0Ah]	;@1FE42
	db	9Ah, 2Ah, 0, 60h, 2	; lcall 0x260, 0x2a	;@1FE46
	mov	bx, word ptr [bp+8]	;@1FE4B
	mov	es, word ptr ds:[83A2h]	;@1FE4E
	mov	word ptr es:[bx+0Ah], ax	;@1FE52
@@40:	push	word ptr [bp+8]	;@1FE56
	mov	ax, 7	;@1FE59
	push	ax	;@1FE5C
	call	CHECK_OPERAND_KINDS	;@1FE5D
	mov	ah, 0	;@1FE60
	or	ax, ax	;@1FE62
	jne	@@41	;@1FE64
	jmp	@@34	;@1FE66
@@41:	mov	bx, word ptr [bp+8]	;@1FE69
	mov	es, word ptr ds:[83A2h]	;@1FE6C
	mov	ax, word ptr ds:[60E4h]	;@1FE70
	mov	word ptr es:[bx+8], ax	;@1FE73
@@42:	mov	ax, word ptr [bp+8]	;@1FE77
@@43:	mov	sp, bp	;@1FE7A
	pop	bp	;@1FE7C
	retf	4	;@1FE7D
	push	bp	;@1FE80
	mov	bp, sp	;@1FE81
	push	si	;@1FE83
	push	di	;@1FE84
	push	ss	;@1FE85
	lea	ax, [bp+8]	;@1FE86
	push	ax	;@1FE89
	push	word ptr [bp+6]	;@1FE8A
	push	word ptr ds:[60E4h]	;@1FE8D
	mov	ax, 7	;@1FE91
	push	ax	;@1FE94
	call	PREPARE_BINARY_OPERANDS	;@1FE95
	or	al, al	;@1FE98
	je	@@44	;@1FE9A
	jmp	@@54	;@1FE9C
@@44:	mov	bx, word ptr [bp+8]	;@1FE9F
	mov	es, word ptr ds:[83A2h]	;@1FEA2
	mov	bx, word ptr es:[bx+0Ah]	;@1FEA6
	mov	si, word ptr es:[bx+8]	;@1FEAA
	mov	bx, word ptr [bp+8]	;@1FEAE
	mov	bx, word ptr es:[bx+0Ch]	;@1FEB1
	mov	di, word ptr es:[bx+8]	;@1FEB5
	cmp	byte ptr ds:[64BCh], 0	;@1FEB9
	jne	@@45	;@1FEBE
	mov	es, word ptr ds:[65B6h]	;@1FEC0
	mov	bx, word ptr es:[si]	;@1FEC4
	test	byte ptr [bx+9EAh], 14h	;@1FEC7
	je	@@45	;@1FECC
	mov	bx, word ptr es:[si+7]	;@1FECE
	cmp	word ptr es:[bx], 12h	;@1FED2
	jne	@@45	;@1FED6
	mov	bx, word ptr es:[di]	;@1FED8
	test	byte ptr [bx+9EAh], 14h	;@1FEDB
	je	@@45	;@1FEE0
	mov	bx, word ptr es:[di+7]	;@1FEE2
	cmp	word ptr es:[bx], 12h	;@1FEE6
	jne	@@45	;@1FEEA
	mov	es, word ptr ds:[83A2h]	;@1FEEC
	mov	bx, word ptr [bp+8]	;@1FEF0
	cmp	word ptr es:[bx], 1Dh	;@1FEF3
	je	@@45	;@1FEF7
	cmp	word ptr es:[bx], 1Eh	;@1FEF9
	jne	@@47	;@1FEFD
@@45:	push	word ptr ds:[65B2h]	;@1FEFF
	push	word ptr [bp+8]	;@1FF03
	db	9Ah, 43h, 0, 0F8h, 1	; lcall 0x1f8, 0x43	;@1FF06
	mov	word ptr [bp+8], ax	;@1FF0B
	mov	bx, word ptr [bp+8]	;@1FF0E
	mov	es, word ptr ds:[83A2h]	;@1FF11
	mov	ax, word ptr ds:[60E4h]	;@1FF15
	mov	word ptr es:[bx+8], ax	;@1FF18
	mov	bx, word ptr es:[bx+0Ah]	;@1FF1C
	mov	si, word ptr es:[bx+8]	;@1FF20
	mov	bx, word ptr [bp+8]	;@1FF24
	mov	bx, word ptr es:[bx+0Ch]	;@1FF27
	mov	di, word ptr es:[bx+8]	;@1FF2B
	push	si	;@1FF2F
	push	di	;@1FF30
	mov	ax, 2	;@1FF31
	push	ax	;@1FF34
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@1FF35
	or	al, al	;@1FF3A
	je	@@47	;@1FF3C
	cmp	byte ptr ds:[64BCh], 0	;@1FF3E
	je	@@46	;@1FF43
	mov	es, word ptr ds:[65B6h]	;@1FF45
	cmp	word ptr es:[si], 0Dh	;@1FF49
	jne	@@46	;@1FF4D
	cmp	byte ptr es:[si+0Dh], 0Bh	;@1FF4F
	jne	@@46	;@1FF54
	mov	bx, word ptr es:[si]	;@1FF56
	test	byte ptr [bx+9EAh], 14h	;@1FF59
	je	@@46	;@1FF5E
	mov	bx, word ptr es:[si+7]	;@1FF60
	cmp	word ptr es:[bx], 12h	;@1FF64
	jne	@@46	;@1FF68
	push	word ptr [bp+8]	;@1FF6A
	db	9Ah, 2Fh, 0, 68h, 2	; lcall 0x268, 0x2f	;@1FF6D
	jmp	@@55	;@1FF72
@@46:	jmp	@@54	;@1FF75
@@47:	mov	al, byte ptr ds:[64BCh]	;@1FF78
	mov	ah, 0	;@1FF7B
	or	ax, ax	;@1FF7D
	je	@@48	;@1FF7F
	jmp	@@53	;@1FF81
@@48:	mov	es, word ptr ds:[65B6h]	;@1FF84
	mov	bx, word ptr es:[si]	;@1FF88
	test	byte ptr [bx+9EAh], 14h	;@1FF8B
	jne	@@49	;@1FF90
	mov	bx, word ptr es:[di]	;@1FF92
	test	byte ptr [bx+9EAh], 14h	;@1FF95
	jne	@@49	;@1FF9A
	jmp	@@53	;@1FF9C
@@49:	mov	es, word ptr ds:[65B6h]	;@1FF9F
	mov	bx, word ptr es:[si]	;@1FFA3
	test	byte ptr [bx+9EAh], 14h	;@1FFA6
	je	@@52	;@1FFAB
	mov	bx, word ptr es:[di]	;@1FFAD
	test	byte ptr [bx+9EAh], 14h	;@1FFB0
	je	@@52	;@1FFB5
	mov	bx, word ptr es:[si+7]	;@1FFB7
	cmp	word ptr es:[bx], 2	;@1FFBB
	jne	@@50	;@1FFBF
	mov	bx, word ptr es:[di+7]	;@1FFC1
	cmp	word ptr es:[bx], 1	;@1FFC5
	je	@@51	;@1FFC9
@@50:	mov	es, word ptr ds:[65B6h]	;@1FFCB
	mov	bx, word ptr es:[si+7]	;@1FFCF
	cmp	word ptr es:[bx], 1	;@1FFD3
	jne	@@52	;@1FFD7
	mov	bx, word ptr es:[di+7]	;@1FFD9
	cmp	word ptr es:[bx], 2	;@1FFDD
	jne	@@52	;@1FFE1
@@51:	mov	ax, 17Bh	;@1FFE3
	push	ax	;@1FFE6
	xor	ax, ax	;@1FFE7
	xor	dx, dx	;@1FFE9
	push	ax	;@1FFEB
	push	dx	;@1FFEC
	push	ax	;@1FFED
	push	dx	;@1FFEE
	mov	bx, word ptr [bp+8]	;@1FFEF
	mov	es, word ptr ds:[83A2h]	;@1FFF2
	push	word ptr es:[bx+16h]	;@1FFF6
	push	word ptr es:[bx+18h]	;@1FFFA
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@1FFFE
	jmp	short @@54	;@20003
@@52:	mov	ax, 16Ah	;@20005
	push	ax	;@20008
	xor	ax, ax	;@20009
	xor	dx, dx	;@2000B
	push	ax	;@2000D
	push	dx	;@2000E
	push	ax	;@2000F
	push	dx	;@20010
	mov	bx, word ptr [bp+8]	;@20011
	mov	es, word ptr ds:[83A2h]	;@20014
	push	word ptr es:[bx+16h]	;@20018
	push	word ptr es:[bx+18h]	;@2001C
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@20020
	jmp	short @@54	;@20025
@@53:	mov	ax, 107h	;@20027
	push	ax	;@2002A
	push	word ptr [bp+8]	;@2002B
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@2002E
	mov	word ptr [bp+8], ax	;@20033
@@54:	mov	ax, word ptr [bp+8]	;@20036
@@55:	pop	di	;@20039
	pop	si	;@2003A
	pop	bp	;@2003B
	retf	4	;@2003C
	push	bp	;@2003F
	mov	bp, sp	;@20040
	sub	sp, 4	;@20042
	push	si	;@20045
	push	di	;@20046
	xor	di, di	;@20047
	mov	word ptr [bp-2], 0	;@20049
@@56:	mov	bx, word ptr [bp+0Ah]	;@2004E
	mov	es, word ptr ds:[83A2h]	;@20051
	mov	si, word ptr es:[bx+0Ah]	;@20055
	mov	al, byte ptr es:[si+6]	;@20059
	mov	ah, 0	;@2005D
	test	ax, 1	;@2005F
	jne	@@58	;@20062
	cmp	word ptr es:[si], 2Ah	;@20064
	jne	@@57	;@20068
	mov	word ptr es:[bx+0Ah], di	;@2006A
	mov	di, word ptr [bp+0Ah]	;@2006E
	mov	word ptr [bp+0Ah], si	;@20071
	jmp	@@56	;@20074
@@57:	push	si	;@20076
	push	word ptr ds:[64BAh]	;@20077
	xor	ax, ax	;@2007B
	push	ax	;@2007D
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2007E
	mov	bx, word ptr [bp+0Ah]	;@20083
	mov	es, word ptr ds:[83A2h]	;@20086
	mov	word ptr es:[bx+0Ah], ax	;@2008A
@@58:	mov	bx, word ptr [bp+0Ah]	;@2008E
	mov	es, word ptr ds:[83A2h]	;@20091
	mov	si, word ptr es:[bx+0Ch]	;@20095
	mov	al, byte ptr es:[si+6]	;@20099
	mov	ah, 0	;@2009D
	test	ax, 1	;@2009F
	jne	@@62	;@200A2
	cmp	word ptr es:[si], 2Ah	;@200A4
	jne	@@59	;@200A8
	mov	ax, word ptr [bp-2]	;@200AA
	mov	word ptr es:[bx+0Ch], ax	;@200AD
	mov	ax, word ptr [bp+0Ah]	;@200B1
	mov	word ptr [bp-2], ax	;@200B4
	mov	word ptr [bp+0Ah], si	;@200B7
	mov	bx, word ptr [bp+0Ah]	;@200BA
	or	byte ptr es:[bx+6], 80h	;@200BD
	jmp	@@56	;@200C2
@@59:	push	si	;@200C4
	or	di, di	;@200C5
	je	@@60	;@200C7
	xor	ax, ax	;@200C9
	jmp	short @@61	;@200CB
@@60:	mov	ax, word ptr [bp+6]	;@200CD
@@61:	push	ax	;@200D0
	xor	ax, ax	;@200D1
	push	ax	;@200D3
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@200D4
	push	ax	;@200D9
	db	9Ah, 52h, 0, 0F8h, 1	; lcall 0x1f8, 0x52	;@200DA
	mov	bx, word ptr [bp+0Ah]	;@200DF
	mov	es, word ptr ds:[83A2h]	;@200E2
	mov	word ptr es:[bx+0Ch], ax	;@200E6
@@62:	mov	bx, word ptr [bp+0Ah]	;@200EA
	mov	es, word ptr ds:[83A2h]	;@200ED
	mov	bx, word ptr es:[bx+0Ch]	;@200F1
	mov	ax, word ptr es:[bx+8]	;@200F5
	mov	bx, word ptr [bp+0Ah]	;@200F9
	mov	word ptr es:[bx+8], ax	;@200FC
	or	byte ptr es:[bx+6], 1	;@20100
	mov	al, byte ptr es:[bx+6]	;@20105
	mov	ah, 0	;@20109
	and	ax, 80h	;@2010B
	mov	word ptr [bp-4], ax	;@2010E
	and	byte ptr es:[bx+6], 7Fh	;@20111
	cmp	byte ptr ds:[64BCh], 0	;@20116
	je	@@66	;@2011B
	test	byte ptr es:[bx+6], 20h	;@2011D
	je	@@66	;@20122
	push	ss	;@20124
	lea	ax, [bp+0Ah]	;@20125
	push	ax	;@20128
	xor	ax, ax	;@20129
	push	ax	;@2012B
	or	di, di	;@2012C
	jne	@@63	;@2012E
	cmp	word ptr [bp-2], 0	;@20130
	je	@@64	;@20134
@@63:	xor	ax, ax	;@20136
	jmp	short @@65	;@20138
@@64:	mov	ax, word ptr [bp+8]	;@2013A
@@65:	push	ax	;@2013D
	db	9Ah, 20h, 0, 50h, 2	; lcall 0x250, 0x20	;@2013E
@@66:	cmp	word ptr [bp-4], 0	;@20143
	je	@@67	;@20147
	mov	ax, word ptr [bp-2]	;@20149
	mov	dx, ax	;@2014C
	mov	bx, dx	;@2014E
	mov	es, word ptr ds:[83A2h]	;@20150
	mov	ax, word ptr es:[bx+0Ch]	;@20154
	mov	word ptr [bp-2], ax	;@20158
	mov	ax, word ptr [bp+0Ah]	;@2015B
	mov	word ptr es:[bx+0Ch], ax	;@2015E
	mov	ax, dx	;@20162
	mov	word ptr [bp+0Ah], ax	;@20164
	jmp	@@56	;@20167
@@67:	or	di, di	;@2016A
	je	@@68	;@2016C
	mov	dx, di	;@2016E
	mov	bx, dx	;@20170
	mov	es, word ptr ds:[83A2h]	;@20172
	mov	di, word ptr es:[bx+0Ah]	;@20176
	mov	ax, word ptr [bp+0Ah]	;@2017A
	mov	word ptr es:[bx+0Ah], ax	;@2017D
	mov	ax, dx	;@20181
	mov	word ptr [bp+0Ah], ax	;@20183
	jmp	@@56	;@20186
@@68:	mov	ax, word ptr [bp+0Ah]	;@20189
	pop	di	;@2018C
	pop	si	;@2018D
	mov	sp, bp	;@2018E
	pop	bp	;@20190
	retf	6	;@20191
O060	ends

G20194	segment byte public 'CODE'
	db	5Ch, 3, 27h, 3, 12h, 3, 8Dh, 2, 58h, 2, 25h, 2, 0FFh, 1, 0BAh	;@20194
	db	1, 0B4h, 1, 0AEh, 1, 99h, 1, 93h, 1, 8Dh, 1, 5Ah, 1, 15h, 1, 6Fh
	db	0, 66h, 0, 5Eh, 0, 3Ch, 0, 1Fh, 0, 19h, 0, 0F5h, 7, 0E5h, 7, 0B2h
	db	7, 98h, 7, 84h, 7, 54h, 7, 2, 7, 0D8h, 6, 0AAh, 6, 99h, 6, 86h
	db	6, 7Ch, 6, 6Ah, 6, 4Ch, 6, 30h, 6, 16h, 6, 0C4h, 5, 0A9h, 5, 8Eh
	db	5, 74h, 5, 3Fh, 5, 0Fh, 5, 9, 5, 0BEh, 4, 0B8h, 4, 90h, 4, 65h
	db	4, 0D1h, 0Bh, 0C7h, 0Bh, 0B9h, 0Bh, 9Fh, 0Bh, 88h, 0Bh, 69h, 0Bh
	db	21h, 0Bh, 13h, 0Bh, 0FEh, 0Ah, 9Eh, 0Ah, 94h, 0Ah, 8Ch, 0Ah, 7Ch
	db	0Ah, 63h, 0Ah, 8Ah, 9, 5Ch, 9, 51h, 9, 3Fh, 9, 29h, 9, 1Eh, 9
	db	16h, 9, 0, 9, 0F8h, 8, 0DDh, 8, 0ABh, 8, 0A5h, 8, 9Fh, 8, 74h
	db	8, 6Eh, 8, 39h, 8, 28h, 8, 15h, 8, 0Bh, 8, 0F5h, 0Fh, 0EDh, 0Fh
	db	0E3h, 0Fh, 0C9h, 0Fh, 0B0h, 0Fh, 72h, 0Fh, 68h, 0Fh, 0FDh, 0Eh
	db	0C5h, 0Eh, 93h, 0Eh, 56h, 0Eh, 43h, 0Eh, 1Ah, 0Eh, 3Dh, 0Dh, 0Fh
	db	0Dh, 0EEh, 0Ch, 0C6h, 0Ch, 0A4h, 0Ch, 70h, 0Ch, 5Ch, 0Ch, 3Ch
	db	0Ch, 1Ch, 0Ch, 0AFh, 13h, 80h, 13h, 15h, 13h, 0F8h, 12h, 85h, 12h
	db	6Ah, 12h, 38h, 12h, 27h, 12h, 16h, 12h, 0D8h, 11h, 0CEh, 11h, 0A0h
	db	11h, 82h, 11h, 7Ch, 11h, 56h, 11h, 24h, 11h, 0Bh, 11h, 5, 11h
	db	0D6h, 10h, 6Ch, 10h, 28h, 10h, 23h, 10h, 0Fh, 10h, 0F5h, 17h, 0DEh
	db	17h, 0C8h, 17h, 76h, 17h, 2Eh, 17h, 28h, 17h, 22h, 17h, 0F4h, 16h
	db	0EEh, 16h, 0E8h, 16h, 0C9h, 16h, 67h, 16h, 0E8h, 15h, 0CDh, 15h
	db	0A1h, 15h, 77h, 15h, 52h, 15h, 36h, 15h, 0B5h, 14h, 72h, 14h, 32h
	db	14h, 9, 14h, 1, 1Bh, 9Dh, 1Ah, 97h, 1Ah, 41h, 1Ah, 0F1h, 19h, 0E3h
	db	19h, 0C1h, 19h, 30h, 19h, 0F8h, 18h, 0C9h, 18h, 9, 18h, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G20194	ends

O061	segment para public 'CODE'
	assume	cs:O061
C5WRAP:	push	bp	;@202E0
	mov	bp, sp	;@202E1
	push	si	;@202E3
	mov	si, word ptr [bp+6]	;@202E4
	push	si	;@202E7
	xor	ax, ax	;@202E8
	push	ax	;@202EA
	push	ax	;@202EB
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@202EC
	push	ax	;@202F1
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@202F2
	push	ax	;@202F7
	db	9Ah, 5Ch, 0, 0F8h, 1	; lcall 0x1f8, 0x5c	;@202F8
	mov	si, ax	;@202FD
	mov	es, word ptr ds:[83A2h]	;@202FF
	mov	bx, word ptr es:[si+8]	;@20303
	mov	es, word ptr ds:[65B6h]	;@20307
	cmp	word ptr es:[bx], 0Ch	;@2030B
	jne	@@1	;@2030F
	mov	ax, 0FAh	;@20311
	push	ax	;@20314
	push	si	;@20315
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@20316
	jmp	@@7	;@2031B
@@1:	mov	es, word ptr ds:[83A2h]	;@2031E
	mov	bx, word ptr es:[si+8]	;@20322
	mov	es, word ptr ds:[65B6h]	;@20326
	mov	bx, word ptr es:[bx]	;@2032A
	test	byte ptr [bx+9EAh], 40h	;@2032D
	je	@@2	;@20332
	mov	es, word ptr ds:[83A2h]	;@20334
	mov	bx, word ptr es:[si+8]	;@20338
	mov	es, word ptr ds:[65B6h]	;@2033C
	test	byte ptr es:[bx+2], 4	;@20340
	je	@@2	;@20345
	mov	ax, 127h	;@20347
	push	ax	;@2034A
	mov	es, word ptr ds:[83A2h]	;@2034B
	push	word ptr es:[si+8]	;@2034F
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@20353
	push	dx	;@20358
	push	ax	;@20359
	xor	ax, ax	;@2035A
	xor	dx, dx	;@2035C
	push	ax	;@2035E
	push	dx	;@2035F
	push	si	;@20360
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@20361
	jmp	short @@7	;@20366
@@2:	mov	es, word ptr ds:[83A2h]	;@20368
	mov	bx, word ptr es:[si+8]	;@2036C
	mov	es, word ptr ds:[65B6h]	;@20370
	mov	bx, word ptr es:[bx]	;@20374
	test	byte ptr [bx+9EAh], 1	;@20377
	je	@@5	;@2037C
	mov	es, word ptr ds:[83A2h]	;@2037E
	mov	bx, word ptr es:[si+8]	;@20382
	mov	es, word ptr ds:[65B6h]	;@20386
	cmp	word ptr es:[bx], 6	;@2038A
	jle	@@3	;@2038E
	mov	ax, word ptr ds:[64B8h]	;@20390
	jmp	short @@4	;@20393
@@3:	mov	ax, word ptr ds:[60E4h]	;@20395
@@4:	push	ax	;@20398
	jmp	short @@6	;@20399
@@5:	mov	es, word ptr ds:[83A2h]	;@2039B
	mov	bx, word ptr es:[si+8]	;@2039F
	mov	es, word ptr ds:[65B6h]	;@203A3
	mov	bx, word ptr es:[bx]	;@203A7
	test	byte ptr [bx+9EAh], 2	;@203AA
	je	@@8	;@203AF
	mov	es, word ptr ds:[83A2h]	;@203B1
	mov	bx, word ptr es:[si+8]	;@203B5
	mov	es, word ptr ds:[65B6h]	;@203B9
	cmp	word ptr es:[bx], 0Bh	;@203BD
	jge	@@8	;@203C1
	push	word ptr ds:[64CEh]	;@203C3
@@6:	push	si	;@203C7
	xor	ax, ax	;@203C8
	push	ax	;@203CA
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@203CB
@@7:	mov	si, ax	;@203D0
@@8:	mov	ax, si	;@203D2
	pop	si	;@203D4
	pop	bp	;@203D5
	retf	2	;@203D6
C5CHECK:	push	bp	;@203D9
	mov	bp, sp	;@203DA
	sub	sp, 8	;@203DC
	push	si	;@203DF
	push	di	;@203E0
	mov	di, word ptr [bp+16h]	;@203E1
	les	bx, dword ptr [bp+12h]	;@203E4
	mov	word ptr es:[bx], 0	;@203E7
	les	bx, dword ptr [bp+0Eh]	;@203EC
	mov	byte ptr es:[bx], 0	;@203EF
	mov	es, word ptr ds:[83A2h]	;@203F3
	mov	ax, word ptr es:[di+0Ah]	;@203F7
	mov	word ptr [bp-4], ax	;@203FB
	mov	bx, word ptr [bp-4]	;@203FE
	cmp	word ptr es:[bx], 1	;@20401
	jne	@@1	;@20405
	mov	ax, word ptr es:[bx+0Ah]	;@20407
	jmp	short @@2	;@2040B
@@1:	xor	ax, ax	;@2040D
@@2:	mov	si, ax	;@2040F
	les	bx, dword ptr [bp+0Ah]	;@20411
	mov	word ptr es:[bx], si	;@20414
	cmp	byte ptr ds:[64BCh], 0	;@20417
	jne	@@3	;@2041C
	jmp	@@24	;@2041E
@@3:	mov	bx, word ptr [bp-4]	;@20421
	mov	es, word ptr ds:[83A2h]	;@20424
	mov	bx, word ptr es:[bx+8]	;@20428
	mov	es, word ptr ds:[65B6h]	;@2042C
	cmp	word ptr es:[bx], 12h	;@20430
	je	@@4	;@20434
	jmp	@@24	;@20436
@@4:	mov	es, word ptr ds:[83A2h]	;@20439
	cmp	word ptr es:[di+0Ch], 0	;@2043D
	je	@@5	;@20442
	mov	bx, word ptr es:[di+0Ch]	;@20444
	mov	ax, word ptr es:[bx+0Ch]	;@20448
	jmp	short @@6	;@2044C
@@5:	xor	ax, ax	;@2044E
@@6:	mov	word ptr [bp-2], ax	;@20450
	mov	bx, word ptr [bp-4]	;@20453
	mov	es, word ptr ds:[83A2h]	;@20456
	mov	bx, word ptr es:[bx+8]	;@2045A
	mov	es, word ptr ds:[65B6h]	;@2045E
	cmp	word ptr es:[bx+3], 0	;@20462
	jne	@@7	;@20467
	jmp	@@15	;@20469
@@7:	cmp	word ptr [bp-2], 0	;@2046C
	jne	@@8	;@20470
	jmp	@@15	;@20472
@@8:	mov	bx, word ptr [bp-2]	;@20475
	mov	es, word ptr ds:[83A2h]	;@20478
	mov	bx, word ptr es:[bx+8]	;@2047C
	mov	es, word ptr ds:[65B6h]	;@20480
	mov	al, byte ptr es:[bx+2]	;@20484
	mov	ah, 0	;@20488
	mov	word ptr [bp-6], ax	;@2048A
	mov	bx, word ptr [bp-4]	;@2048D
	mov	es, word ptr ds:[83A2h]	;@20490
	mov	bx, word ptr es:[bx+8]	;@20494
	mov	es, word ptr ds:[65B6h]	;@20498
	mov	al, byte ptr es:[bx+2]	;@2049C
	mov	ah, 0	;@204A0
	mov	word ptr [bp-8], ax	;@204A2
	test	word ptr [bp-6], 1	;@204A5
	je	@@11	;@204AA
	test	word ptr [bp-8], 1	;@204AC
	jne	@@11	;@204B1
	mov	ax, 186h	;@204B3
	push	ax	;@204B6
	or	si, si	;@204B7
	jne	@@9	;@204B9
	mov	dx, ds	;@204BB
	mov	ax, 73Eh	;@204BD
	jmp	short @@10	;@204C0
@@9:	push	si	;@204C2
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@204C3
@@10:	push	dx	;@204C8
	push	ax	;@204C9
	xor	ax, ax	;@204CA
	xor	dx, dx	;@204CC
	push	ax	;@204CE
	push	dx	;@204CF
	mov	bx, word ptr [bp-2]	;@204D0
	mov	es, word ptr ds:[83A2h]	;@204D3
	push	word ptr es:[bx+16h]	;@204D7
	push	word ptr es:[bx+18h]	;@204DB
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@204DF
@@11:	test	word ptr [bp-6], 2	;@204E4
	je	@@14	;@204E9
	test	word ptr [bp-8], 2	;@204EB
	jne	@@14	;@204F0
	mov	ax, 187h	;@204F2
	push	ax	;@204F5
	or	si, si	;@204F6
	jne	@@12	;@204F8
	mov	dx, ds	;@204FA
	mov	ax, 73Eh	;@204FC
	jmp	short @@13	;@204FF
@@12:	push	si	;@20501
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@20502
@@13:	push	dx	;@20507
	push	ax	;@20508
	xor	ax, ax	;@20509
	xor	dx, dx	;@2050B
	push	ax	;@2050D
	push	dx	;@2050E
	mov	bx, word ptr [bp-2]	;@2050F
	mov	es, word ptr ds:[83A2h]	;@20512
	push	word ptr es:[bx+16h]	;@20516
	push	word ptr es:[bx+18h]	;@2051A
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@2051E
@@14:	mov	bx, word ptr [bp-2]	;@20523
	mov	es, word ptr ds:[83A2h]	;@20526
	push	word ptr es:[bx+8]	;@2052A
	db	9Ah, 2Ah, 0, 40h, 2	; lcall 0x240, 0x2a	;@2052E
	mov	bx, word ptr [bp-2]	;@20533
	mov	es, word ptr ds:[83A2h]	;@20536
	mov	word ptr es:[bx+8], ax	;@2053A
@@15:	or	si, si	;@2053E
	je	@@16	;@20540
	push	di	;@20542
	push	word ptr [bp+14h]	;@20543
	push	word ptr [bp+12h]	;@20546
	db	9Ah, 34h, 0, 50h, 2	; lcall 0x250, 0x34	;@20549
@@16:	mov	es, word ptr ds:[83A2h]	;@2054E
	mov	bx, word ptr es:[di+0Ah]	;@20552
	cmp	word ptr es:[bx], 1	;@20556
	je	@@17	;@2055A
	jmp	@@24	;@2055C
@@17:	mov	es, word ptr ds:[662Ch]	;@2055F
	mov	al, byte ptr es:[si+7]	;@20563
	mov	ah, 0	;@20567
	sar	ax, 1	;@20569
	sar	ax, 1	;@2056B
	sar	ax, 1	;@2056D
	cmp	ax, 0Ah	;@2056F
	jne	@@18	;@20572
	jmp	@@24	;@20574
@@18:	mov	al, byte ptr es:[si+0Ch]	;@20577
	mov	ah, 0	;@2057B
	and	ax, 3	;@2057D
	cmp	ax, 1	;@20580
	je	@@19	;@20583
	mov	al, byte ptr es:[si+0Ch]	;@20585
	mov	ah, 0	;@20589
	and	ax, 3	;@2058B
	cmp	ax, 2	;@2058E
	je	@@19	;@20591
	jmp	@@24	;@20593
@@19:	mov	es, word ptr ds:[662Ch]	;@20596
	test	word ptr es:[si+0Ah], 4	;@2059A
	je	@@21	;@205A0
	cmp	byte ptr ds:[65CAh], 0	;@205A2
	je	@@21	;@205A7
	cmp	byte ptr ds:[638Ah], 0	;@205A9
	jne	@@20	;@205AE
	mov	al, byte ptr es:[si+0Ch]	;@205B0
	mov	ah, 0	;@205B4
	and	ax, 3	;@205B6
	cmp	ax, 2	;@205B9
	jne	@@21	;@205BC
@@20:	mov	ax, 1	;@205BE
	jmp	short @@22	;@205C1
@@21:	xor	ax, ax	;@205C3
@@22:	les	bx, dword ptr [bp+0Eh]	;@205C5
	mov	byte ptr es:[bx], al	;@205C8
	mov	es, word ptr ds:[662Ch]	;@205CB
	mov	al, byte ptr es:[si+6]	;@205CF
	mov	ah, 0	;@205D3
	test	ax, 2	;@205D5
	jne	@@23	;@205D8
	mov	ax, 0D7h	;@205DA
	push	ax	;@205DD
	push	si	;@205DE
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@205DF
	push	dx	;@205E4
	push	ax	;@205E5
	xor	ax, ax	;@205E6
	xor	dx, dx	;@205E8
	push	ax	;@205EA
	push	dx	;@205EB
	mov	es, word ptr ds:[83A2h]	;@205EC
	push	word ptr es:[di+16h]	;@205F0
	push	ax	;@205F4
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@205F5
	les	bx, dword ptr [bp+0Eh]	;@205FA
	mov	byte ptr es:[bx], 0	;@205FD
	jmp	short @@24	;@20601
@@23:	les	bx, dword ptr [bp+0Eh]	;@20603
	mov	al, byte ptr es:[bx]	;@20606
	mov	ah, 0	;@20609
	or	ax, ax	;@2060B
	jne	@@24	;@2060D
	push	si	;@2060F
	db	9Ah, 52h, 0, 38h, 2	; lcall 0x238, 0x52	;@20610
@@24:	mov	es, word ptr ds:[83A2h]	;@20615
	mov	bx, word ptr es:[di+0Ah]	;@20619
	mov	bx, word ptr es:[bx+8]	;@2061D
	mov	es, word ptr ds:[65B6h]	;@20621
	mov	bx, word ptr es:[bx]	;@20625
	test	byte ptr [bx+9EAh], 14h	;@20628
	je	@@25	;@2062D
	mov	es, word ptr ds:[83A2h]	;@2062F
	mov	bx, word ptr es:[di+0Ah]	;@20633
	mov	bx, word ptr es:[bx+8]	;@20637
	mov	es, word ptr ds:[65B6h]	;@2063B
	mov	bx, word ptr es:[bx+7]	;@2063F
	cmp	word ptr es:[bx], 12h	;@20643
	jne	@@25	;@20647
	mov	es, word ptr ds:[83A2h]	;@20649
	push	word ptr es:[di+0Ah]	;@2064D
	db	9Ah, 3Eh, 0, 0F8h, 1	; lcall 0x1f8, 0x3e	;@20651
	mov	es, word ptr ds:[83A2h]	;@20656
	mov	word ptr es:[di+0Ah], ax	;@2065A
@@25:	mov	es, word ptr ds:[83A2h]	;@2065E
	mov	bx, word ptr es:[di+0Ah]	;@20662
	mov	ax, word ptr es:[bx+8]	;@20666
	les	bx, dword ptr [bp+6]	;@2066A
	mov	word ptr es:[bx], ax	;@2066D
	mov	bx, word ptr es:[bx]	;@20670
	mov	es, word ptr ds:[65B6h]	;@20673
	cmp	word ptr es:[bx], 12h	;@20677
	jne	@@26	;@2067B
	les	bx, dword ptr [bp+6]	;@2067D
	mov	bx, word ptr es:[bx]	;@20680
	mov	es, word ptr ds:[65B6h]	;@20683
	mov	ax, word ptr es:[bx+7]	;@20687
	jmp	short @@27	;@2068B
@@26:	xor	ax, ax	;@2068D
@@27:	mov	es, word ptr ds:[83A2h]	;@2068F
	mov	word ptr es:[di+8], ax	;@20693
	pop	di	;@20697
	pop	si	;@20698
	mov	sp, bp	;@20699
	pop	bp	;@2069B
	retf	12h	;@2069C
L2069F:	push	bp	;@2069F
	mov	bp, sp	;@206A0
	sub	sp, 8	;@206A2
	push	si	;@206A5
	push	di	;@206A6
	mov	di, word ptr [bp+0Ch]	;@206A7
	mov	si, word ptr [bp+6]	;@206AA
	mov	es, word ptr ds:[6644h]	;@206AD
	cmp	word ptr es:[di+4], 0	;@206B1
	jne	@@1	;@206B6
	mov	ax, word ptr [bp+8]	;@206B8
	cwd	;@206BB
	mov	word ptr [bp-2], dx	;@206BC
	mov	word ptr [bp-4], ax	;@206BF
	jmp	short @@2	;@206C2
@@1:	mov	es, word ptr ds:[6644h]	;@206C4
	push	word ptr es:[di+4]	;@206C8
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@206CC
	mov	word ptr [bp-2], dx	;@206D1
	mov	word ptr [bp-4], ax	;@206D4
	inc	si	;@206D7
@@2:	cmp	word ptr [bp+0Ah], 0	;@206D8
	je	@@5	;@206DC
	cmp	byte ptr ds:[64BCh], 0	;@206DE
	je	@@3	;@206E3
	push	word ptr [bp+0Ah]	;@206E5
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@206E8
	jmp	short @@4	;@206ED
@@3:	push	word ptr [bp+0Ah]	;@206EF
	db	9Ah, 4Dh, 0, 88h, 2	; lcall 0x288, 0x4d	;@206F2
@@4:	mov	word ptr [bp-6], dx	;@206F7
	mov	word ptr [bp-8], ax	;@206FA
	jmp	short @@6	;@206FD
@@5:	mov	word ptr [bp-6], 0	;@206FF
	mov	word ptr [bp-8], 0	;@20704
	inc	si	;@20709
	inc	si	;@2070A
@@6:	push	si	;@2070B
	push	word ptr [bp-2]	;@2070C
	push	word ptr [bp-4]	;@2070F
	push	word ptr [bp-6]	;@20712
	push	word ptr [bp-8]	;@20715
	mov	bx, word ptr [bp+0Eh]	;@20718
	mov	es, word ptr ds:[83A2h]	;@2071B
	push	word ptr es:[bx+16h]	;@2071F
	xor	ax, ax	;@20723
	push	ax	;@20725
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@20726
	pop	di	;@2072B
	pop	si	;@2072C
	mov	sp, bp	;@2072D
	pop	bp	;@2072F
	retf	0Ah	;@20730
C5ARG:	push	bp	;@20733
	mov	bp, sp	;@20734
	push	si	;@20736
	push	di	;@20737
	mov	si, word ptr [bp+0Ch]	;@20738
	mov	bx, word ptr [bp+0Ah]	;@2073B
	mov	es, word ptr ds:[6644h]	;@2073E
	mov	di, word ptr es:[bx+2]	;@20742
	push	si	;@20746
	push	di	;@20747
	xor	ax, ax	;@20748
	push	ax	;@2074A
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2074B
	push	ax	;@20750
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@20751
	mov	si, ax	;@20756
	mov	es, word ptr ds:[83A2h]	;@20758
	mov	bx, word ptr es:[si+8]	;@2075C
	mov	es, word ptr ds:[65B6h]	;@20760
	cmp	word ptr es:[bx], 0Ch	;@20764
	jne	@@1	;@20768
	mov	ax, 0FAh	;@2076A
	jmp	short @@3	;@2076D
@@1:	push	di	;@2076F
	push	si	;@20770
	db	9Ah, 0D4h, 0, 0D8h, 2	; lcall 0x2d8, 0xd4	;@20771
	mov	si, ax	;@20776
	push	di	;@20778
	mov	es, word ptr ds:[83A2h]	;@20779
	push	word ptr es:[si+8]	;@2077D
	mov	al, 1	;@20781
	push	ax	;@20783
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@20784
	or	al, al	;@20789
	je	@@2	;@2078B
	push	di	;@2078D
	push	si	;@2078E
	db	9Ah, 5Ch, 0, 0F8h, 1	; lcall 0x1f8, 0x5c	;@2078F
	push	ax	;@20794
	xor	ax, ax	;@20795
	push	ax	;@20797
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@20798
	jmp	short @@4	;@2079D
@@2:	push	si	;@2079F
	push	word ptr [bp+0Ah]	;@207A0
	push	word ptr [bp+8]	;@207A3
	push	word ptr [bp+6]	;@207A6
	mov	ax, 4Dh	;@207A9
	push	ax	;@207AC
	push	cs	;@207AD
	call	L2069F	;@207AE
	xor	ax, ax	;@207B1
@@3:	push	ax	;@207B3
	push	si	;@207B4
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@207B5
@@4:	pop	di	;@207BA
	pop	si	;@207BB
	pop	bp	;@207BC
	retf	8	;@207BD
C5VALUE:	push	bp	;@207C0
	mov	bp, sp	;@207C1
	sub	sp, 8	;@207C3
	push	si	;@207C6
	push	di	;@207C7
	mov	si, word ptr [bp+8]	;@207C8
	mov	di, word ptr [bp+6]	;@207CB
	mov	es, word ptr ds:[83A2h]	;@207CE
	push	word ptr es:[si+8]	;@207D2
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@207D6
	mov	word ptr [bp-6], ax	;@207DB
	mov	es, word ptr ds:[83A2h]	;@207DE
	mov	bx, word ptr es:[si+8]	;@207E2
	mov	es, word ptr ds:[65B6h]	;@207E6
	mov	al, byte ptr es:[bx+2]	;@207EA
	mov	ah, 0	;@207EE
	test	ax, 4	;@207F0
	jne	@@2	;@207F3
	cmp	word ptr [bp-6], 1	;@207F5
	je	@@1	;@207F9
	cmp	word ptr [bp-6], 2	;@207FB
	je	@@1	;@207FF
	cmp	word ptr [bp-6], 4	;@20801
	jne	@@2	;@20805
@@1:	jmp	@@6	;@20807
@@2:	or	di, di	;@2080A
	je	@@3	;@2080C
	mov	es, word ptr ds:[83A2h]	;@2080E
	push	word ptr es:[di+8]	;@20812
	push	word ptr es:[si+8]	;@20816
	mov	ax, 1	;@2081A
	push	ax	;@2081D
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@2081E
	mov	ah, 0	;@20823
	or	ax, ax	;@20825
	jne	@@3	;@20827
	xor	di, di	;@20829
@@3:	or	di, di	;@2082B
	jne	@@4	;@2082D
	mov	es, word ptr ds:[83A2h]	;@2082F
	push	word ptr es:[si+8]	;@20833
	db	9Ah, 0C0h, 0, 0D8h, 2	; lcall 0x2d8, 0xc0	;@20837
	mov	word ptr [bp-8], ax	;@2083C
	push	word ptr [bp-8]	;@2083F
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@20842
	push	ax	;@20847
	xor	ax, ax	;@20848
	push	ax	;@2084A
	push	ax	;@2084B
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@2084C
	mov	word ptr [bp-2], ax	;@20851
	cmp	byte ptr ds:[64BCh], 0	;@20854
	je	@@5	;@20859
	push	word ptr [bp-8]	;@2085B
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2085E
	push	ax	;@20863
	mov	es, word ptr ds:[83A2h]	;@20864
	push	word ptr es:[si+8]	;@20868
	mov	bx, word ptr ds:[65B4h]	;@2086C
	mov	es, word ptr ds:[7A46h]	;@20870
	push	word ptr es:[bx+10h]	;@20874
	db	9Ah, 84h, 0, 38h, 2	; lcall 0x238, 0x84	;@20878
	mov	bx, word ptr ds:[65B4h]	;@2087D
	mov	es, word ptr ds:[7A46h]	;@20881
	mov	word ptr es:[bx+10h], ax	;@20885
	jmp	short @@5	;@20889
@@4:	push	di	;@2088B
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@2088C
	mov	word ptr [bp-2], ax	;@20891
@@5:	mov	es, word ptr ds:[83A2h]	;@20894
	push	word ptr es:[si+8]	;@20898
	mov	ax, 0Fh	;@2089C
	push	ax	;@2089F
	mov	al, 0	;@208A0
	push	ax	;@208A2
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@208A3
	push	ax	;@208A8
	push	word ptr [bp-2]	;@208A9
	db	9Ah, 2Ah, 0, 0F8h, 1	; lcall 0x1f8, 0x2a	;@208AC
	push	ax	;@208B1
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@208B2
	push	ax	;@208B7
	xor	ax, ax	;@208B8
	push	ax	;@208BA
	push	ax	;@208BB
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@208BC
	mov	word ptr [bp-4], ax	;@208C1
	push	word ptr [bp-4]	;@208C4
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@208C7
	push	ax	;@208CC
	mov	es, word ptr ds:[83A2h]	;@208CD
	push	word ptr es:[si+0Ch]	;@208D1
	db	9Ah, 0B6h, 0, 0D8h, 2	; lcall 0x2d8, 0xb6	;@208D5
	mov	es, word ptr ds:[83A2h]	;@208DA
	mov	word ptr es:[si+0Ch], ax	;@208DE
	mov	bx, word ptr es:[si+0Ch]	;@208E2
	or	byte ptr es:[bx+6], 1	;@208E6
	mov	ax, 18h	;@208EB
	push	ax	;@208EE
	push	si	;@208EF
	push	word ptr [bp-4]	;@208F0
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@208F3
	push	ax	;@208F8
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@208F9
	push	ax	;@208FE
	xor	ax, ax	;@208FF
	push	ax	;@20901
	push	ax	;@20902
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@20903
	mov	si, ax	;@20908
@@6:	mov	ax, si	;@2090A
	pop	di	;@2090C
	pop	si	;@2090D
	mov	sp, bp	;@2090E
	pop	bp	;@20910
	retf	4	;@20911
@@7:	push	bp	;@20914
	mov	bp, sp	;@20915
	sub	sp, 12h	;@20917
	push	si	;@2091A
	push	di	;@2091B
	mov	si, word ptr [bp+8]	;@2091C
	mov	es, word ptr ds:[83A2h]	;@2091F
	mov	bx, word ptr es:[si+0Ah]	;@20923
	cmp	word ptr es:[bx], 0	;@20927
	jne	@@9	;@2092B
	xor	ax, ax	;@2092D
@@8:	push	ax	;@2092F
	push	si	;@20930
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@20931
	jmp	@@51	;@20936
@@9:	push	si	;@20939
	push	ss	;@2093A
	lea	ax, [bp-8]	;@2093B
	push	ax	;@2093E
	push	ss	;@2093F
	lea	ax, [bp-6]	;@20940
	push	ax	;@20943
	push	ss	;@20944
	lea	ax, [bp-0Ch]	;@20945
	push	ax	;@20948
	push	ss	;@20949
	lea	ax, [bp-2]	;@2094A
	push	ax	;@2094D
	push	cs	;@2094E
	call	C5CHECK	;@2094F
	mov	al, byte ptr ds:[64BCh]	;@20952
	mov	ah, 0	;@20955
	or	ax, ax	;@20957
	jne	@@11	;@20959
	mov	bx, word ptr [bp-2]	;@2095B
	mov	es, word ptr ds:[65B6h]	;@2095E
	test	byte ptr es:[bx+0Ch], 8	;@20962
	je	@@11	;@20967
	cmp	word ptr [bp-0Ch], 0	;@20969
	je	@@10	;@2096D
	mov	bx, word ptr [bp-0Ch]	;@2096F
	mov	es, word ptr ds:[662Ch]	;@20972
	mov	al, byte ptr es:[bx+7]	;@20976
	mov	ah, 0	;@2097A
	sar	ax, 1	;@2097C
	sar	ax, 1	;@2097E
	sar	ax, 1	;@20980
	cmp	ax, 0Ah	;@20982
	je	@@11	;@20985
	mov	ax, 167h	;@20987
	push	ax	;@2098A
	push	word ptr [bp-0Ch]	;@2098B
	db	9Ah, 4Dh, 0, 88h, 2	; lcall 0x288, 0x4d	;@2098E
	push	dx	;@20993
	push	ax	;@20994
	xor	ax, ax	;@20995
	xor	dx, dx	;@20997
	push	ax	;@20999
	push	dx	;@2099A
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@2099B
	jmp	short @@11	;@209A0
@@10:	mov	ax, 168h	;@209A2
	push	ax	;@209A5
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@209A6
@@11:	mov	bx, word ptr [bp-2]	;@209AB
	mov	es, word ptr ds:[65B6h]	;@209AE
	test	byte ptr es:[bx+0Ch], 4	;@209B2
	jne	@@12	;@209B7
	test	byte ptr es:[bx+0Ch], 8	;@209B9
	je	@@13	;@209BE
@@12:	mov	ax, 1	;@209C0
	jmp	short @@14	;@209C3
@@13:	xor	ax, ax	;@209C5
@@14:	mov	byte ptr [bp-5], al	;@209C7
	mov	bx, word ptr [bp-2]	;@209CA
	mov	es, word ptr ds:[65B6h]	;@209CD
	test	byte ptr es:[bx+0Ch], 8	;@209D1
	je	@@15	;@209D6
	xor	ax, ax	;@209D8
	jmp	short @@16	;@209DA
@@15:	mov	bx, word ptr [bp-2]	;@209DC
	mov	es, word ptr ds:[65B6h]	;@209DF
	mov	ax, word ptr es:[bx+9]	;@209E3
@@16:	mov	word ptr [bp-4], ax	;@209E7
	mov	es, word ptr ds:[83A2h]	;@209EA
	mov	di, word ptr es:[si+0Ch]	;@209EE
	push	word ptr es:[si+8]	;@209F2
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@209F6
	or	ax, dx	;@209FB
	jne	@@17	;@209FD
	mov	es, word ptr ds:[83A2h]	;@209FF
	mov	ax, word ptr es:[si+8]	;@20A03
	cmp	ax, word ptr ds:[64BAh]	;@20A07
	je	@@17	;@20A0B
	mov	bx, word ptr es:[si+8]	;@20A0D
	mov	es, word ptr ds:[65B6h]	;@20A11
	cmp	word ptr es:[bx], 0	;@20A15
	je	@@17	;@20A19
	mov	ax, 108h	;@20A1B
	jmp	@@8	;@20A1E
@@17:	cmp	byte ptr ds:[64BCh], 0	;@20A21
	je	@@18	;@20A26
	or	di, di	;@20A28
	jne	@@18	;@20A2A
	push	word ptr [bp-4]	;@20A2C
	db	9Ah, 3Eh, 0, 50h, 2	; lcall 0x250, 0x3e	;@20A2F
	mov	di, ax	;@20A34
	mov	es, word ptr ds:[83A2h]	;@20A36
	mov	word ptr es:[si+0Ch], di	;@20A3A
@@18:	mov	word ptr [bp-0Ah], 1	;@20A3E
	cmp	byte ptr ds:[64BCh], 0	;@20A43
	jne	@@19	;@20A48
	jmp	@@38	;@20A4A
@@19:	mov	bx, word ptr [bp-2]	;@20A4D
	mov	es, word ptr ds:[65B6h]	;@20A50
	cmp	word ptr es:[bx+3], 0	;@20A54
	jne	@@20	;@20A59
	jmp	@@38	;@20A5B
@@20:	mov	word ptr [bp-0Ah], 0	;@20A5E
	cmp	word ptr [bp-0Ch], 0	;@20A63
	jne	@@21	;@20A67
	jmp	@@38	;@20A69
@@21:	mov	bx, word ptr [bp-0Ch]	;@20A6C
	mov	es, word ptr ds:[662Ch]	;@20A6F
	cmp	word ptr es:[bx+0Fh], 3	;@20A73
	je	@@22	;@20A78
	jmp	@@38	;@20A7A
@@22:	mov	bx, word ptr [bp-2]	;@20A7D
	mov	es, word ptr ds:[65B6h]	;@20A80
	mov	bx, word ptr es:[bx+3]	;@20A84
	mov	bx, word ptr es:[bx+5]	;@20A88
	mov	es, word ptr ds:[615Ah]	;@20A8C
	test	word ptr es:[bx+18h], 4	;@20A90
	jne	@@23	;@20A96
	jmp	@@38	;@20A98
@@23:	mov	word ptr [bp-0Ah], 0FFFFh	;@20A9B
	jmp	@@38	;@20AA0
@@24:	mov	es, word ptr ds:[83A2h]	;@20AA3
	or	byte ptr es:[di+6], 1	;@20AA7
	cmp	word ptr [bp-4], 0	;@20AAC
	je	@@25	;@20AB0
	jmp	@@31	;@20AB2
@@25:	mov	al, byte ptr [bp-5]	;@20AB5
	mov	ah, 0	;@20AB8
	or	ax, ax	;@20ABA
	jne	@@29	;@20ABC
	mov	word ptr [bp-0Eh], 0	;@20ABE
	mov	word ptr [bp-10h], 0	;@20AC3
	mov	word ptr [bp-12h], 60h	;@20AC8
	cmp	word ptr [bp-0Ch], 0	;@20ACD
	je	@@28	;@20AD1
	mov	word ptr [bp-12h], 61h	;@20AD3
	cmp	byte ptr ds:[64BCh], 0	;@20AD8
	je	@@26	;@20ADD
	push	word ptr [bp-0Ch]	;@20ADF
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@20AE2
	jmp	short @@27	;@20AE7
@@26:	push	word ptr [bp-0Ch]	;@20AE9
	db	9Ah, 4Dh, 0, 88h, 2	; lcall 0x288, 0x4d	;@20AEC
@@27:	mov	word ptr [bp-0Eh], dx	;@20AF1
	mov	word ptr [bp-10h], ax	;@20AF4
@@28:	push	word ptr [bp-12h]	;@20AF7
	push	word ptr [bp-0Eh]	;@20AFA
	push	word ptr [bp-10h]	;@20AFD
	xor	ax, ax	;@20B00
	xor	dx, dx	;@20B02
	push	ax	;@20B04
	push	dx	;@20B05
	mov	es, word ptr ds:[83A2h]	;@20B06
	mov	bx, word ptr es:[di+0Ch]	;@20B0A
	push	word ptr es:[bx+16h]	;@20B0E
	push	ax	;@20B12
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@20B13
	mov	byte ptr [bp-5], 1	;@20B18
@@29:	cmp	word ptr [bp-0Ch], 0	;@20B1C
	je	@@30	;@20B20
	mov	bx, word ptr [bp-0Ch]	;@20B22
	mov	es, word ptr ds:[662Ch]	;@20B25
	mov	al, byte ptr es:[bx+7]	;@20B29
	mov	ah, 0	;@20B2D
	sar	ax, 1	;@20B2F
	sar	ax, 1	;@20B31
	sar	ax, 1	;@20B33
	cmp	ax, 0Ah	;@20B35
	je	@@34	;@20B38
@@30:	mov	es, word ptr ds:[83A2h]	;@20B3A
	push	word ptr es:[di+0Ch]	;@20B3E
	push	cs	;@20B42
	call	C5WRAP	;@20B43
	mov	es, word ptr ds:[83A2h]	;@20B46
	mov	word ptr es:[di+0Ch], ax	;@20B4A
	jmp	short @@34	;@20B4E
@@31:	cmp	byte ptr ds:[64BCh], 0	;@20B50
	je	@@32	;@20B55
	mov	es, word ptr ds:[83A2h]	;@20B57
	push	word ptr es:[di+0Ch]	;@20B5B
	push	word ptr [bp-4]	;@20B5F
	push	word ptr [bp-0Ch]	;@20B62
	push	word ptr [bp-0Ah]	;@20B65
	db	9Ah, 2Ah, 0, 50h, 2	; lcall 0x250, 0x2a	;@20B68
	jmp	short @@33	;@20B6D
@@32:	mov	es, word ptr ds:[83A2h]	;@20B6F
	push	word ptr es:[di+0Ch]	;@20B73
	push	word ptr [bp-4]	;@20B77
	push	word ptr [bp-0Ch]	;@20B7A
	push	word ptr [bp-0Ah]	;@20B7D
	push	cs	;@20B80
	call	C5ARG	;@20B81
@@33:	mov	es, word ptr ds:[83A2h]	;@20B84
	mov	word ptr es:[di+0Ch], ax	;@20B88
@@34:	mov	es, word ptr ds:[83A2h]	;@20B8C
	mov	bx, word ptr es:[di+0Ch]	;@20B90
	mov	bx, word ptr es:[bx+8]	;@20B94
	mov	es, word ptr ds:[65B6h]	;@20B98
	mov	bx, word ptr es:[bx]	;@20B9C
	test	byte ptr [bx+9EAh], 40h	;@20B9F
	je	@@35	;@20BA4
	mov	ax, 178h	;@20BA6
	push	ax	;@20BA9
	xor	ax, ax	;@20BAA
	xor	dx, dx	;@20BAC
	push	ax	;@20BAE
	push	dx	;@20BAF
	push	ax	;@20BB0
	push	dx	;@20BB1
	mov	es, word ptr ds:[83A2h]	;@20BB2
	mov	bx, word ptr es:[di+0Ch]	;@20BB6
	push	word ptr es:[bx+16h]	;@20BBA
	push	ax	;@20BBE
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@20BBF
@@35:	cmp	word ptr [bp-4], 0	;@20BC4
	je	@@36	;@20BC8
	mov	es, word ptr ds:[6644h]	;@20BCA
	mov	bx, word ptr [bp-4]	;@20BCE
	mov	ax, word ptr es:[bx]	;@20BD1
	mov	word ptr [bp-4], ax	;@20BD4
@@36:	cmp	byte ptr ds:[64BCh], 0	;@20BD7
	je	@@37	;@20BDC
	mov	es, word ptr ds:[83A2h]	;@20BDE
	cmp	word ptr es:[di+0Ah], 0	;@20BE2
	jne	@@37	;@20BE7
	push	word ptr [bp-4]	;@20BE9
	db	9Ah, 3Eh, 0, 50h, 2	; lcall 0x250, 0x3e	;@20BEC
	mov	es, word ptr ds:[83A2h]	;@20BF1
	mov	word ptr es:[di+0Ah], ax	;@20BF5
@@37:	mov	es, word ptr ds:[83A2h]	;@20BF9
	mov	di, word ptr es:[di+0Ah]	;@20BFD
	inc	word ptr [bp-0Ah]	;@20C01
@@38:	or	di, di	;@20C04
	je	@@39	;@20C06
	jmp	@@24	;@20C08
@@39:	cmp	word ptr [bp-4], 0	;@20C0B
	je	@@43	;@20C0F
	mov	word ptr [bp-0Eh], 0	;@20C11
	mov	word ptr [bp-10h], 0	;@20C16
	mov	word ptr [bp-12h], 2Dh	;@20C1B
	cmp	word ptr [bp-0Ch], 0	;@20C20
	je	@@42	;@20C24
	mov	word ptr [bp-12h], 2Eh	;@20C26
	cmp	byte ptr ds:[64BCh], 0	;@20C2B
	je	@@40	;@20C30
	push	word ptr [bp-0Ch]	;@20C32
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@20C35
	jmp	short @@41	;@20C3A
@@40:	push	word ptr [bp-0Ch]	;@20C3C
	db	9Ah, 4Dh, 0, 88h, 2	; lcall 0x288, 0x4d	;@20C3F
@@41:	mov	word ptr [bp-0Eh], dx	;@20C44
	mov	word ptr [bp-10h], ax	;@20C47
@@42:	push	word ptr [bp-12h]	;@20C4A
	push	word ptr [bp-0Eh]	;@20C4D
	push	word ptr [bp-10h]	;@20C50
	xor	ax, ax	;@20C53
	xor	dx, dx	;@20C55
	push	ax	;@20C57
	push	dx	;@20C58
	push	si	;@20C59
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@20C5A
	mov	si, ax	;@20C5F
@@43:	mov	es, word ptr ds:[83A2h]	;@20C61
	or	byte ptr es:[si+6], 1	;@20C65
	cmp	byte ptr [bp-6], 0	;@20C6A
	je	@@44	;@20C6E
	cmp	word ptr es:[si], 36h	;@20C70
	jne	@@44	;@20C74
	cmp	byte ptr ds:[65CAh], 0	;@20C76
	je	@@44	;@20C7B
	inc	word ptr ds:[60E6h]	;@20C7D
	push	si	;@20C81
	db	9Ah, 2Fh, 0, 0E8h, 2	; lcall 0x2e8, 0x2f	;@20C82
	mov	si, ax	;@20C87
	dec	word ptr ds:[60E6h]	;@20C89
	jmp	@@50	;@20C8D
@@44:	mov	es, word ptr ds:[83A2h]	;@20C90
	mov	bx, word ptr es:[si+8]	;@20C94
	mov	es, word ptr ds:[65B6h]	;@20C98
	mov	bx, word ptr es:[bx]	;@20C9C
	test	byte ptr [bx+9EAh], 40h	;@20C9F
	jne	@@49	;@20CA4
	mov	es, word ptr ds:[83A2h]	;@20CA6
	mov	bx, word ptr es:[si+8]	;@20CAA
	mov	es, word ptr ds:[65B6h]	;@20CAE
	mov	bx, word ptr es:[bx]	;@20CB2
	test	byte ptr [bx+9EAh], 14h	;@20CB5
	je	@@45	;@20CBA
	mov	es, word ptr ds:[83A2h]	;@20CBC
	mov	bx, word ptr es:[si+8]	;@20CC0
	mov	es, word ptr ds:[65B6h]	;@20CC4
	mov	bx, word ptr es:[bx+7]	;@20CC8
	cmp	word ptr es:[bx], 12h	;@20CCC
	jne	@@45	;@20CD0
	mov	ax, 1	;@20CD2
	jmp	short @@46	;@20CD5
@@45:	xor	ax, ax	;@20CD7
@@46:	push	ax	;@20CD9
	mov	es, word ptr ds:[83A2h]	;@20CDA
	mov	bx, word ptr es:[si+8]	;@20CDE
	mov	es, word ptr ds:[65B6h]	;@20CE2
	cmp	word ptr es:[bx], 0Dh	;@20CE6
	jne	@@47	;@20CEA
	mov	es, word ptr ds:[83A2h]	;@20CEC
	mov	bx, word ptr es:[si+8]	;@20CF0
	mov	es, word ptr ds:[65B6h]	;@20CF4
	cmp	byte ptr es:[bx+0Dh], 0Bh	;@20CF8
	jne	@@47	;@20CFD
	mov	ax, 1	;@20CFF
	jmp	short @@48	;@20D02
@@47:	xor	ax, ax	;@20D04
@@48:	pop	dx	;@20D06
	test	dx, ax	;@20D07
	je	@@50	;@20D09
@@49:	push	si	;@20D0B
	push	word ptr [bp+6]	;@20D0C
	push	cs	;@20D0F
	call	C5VALUE	;@20D10
	mov	si, ax	;@20D13
@@50:	push	word ptr [bp-8]	;@20D15
	push	si	;@20D18
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@20D19
	push	ax	;@20D1E
	xor	ax, ax	;@20D1F
	push	ax	;@20D21
	push	ax	;@20D22
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@20D23
@@51:	pop	di	;@20D28
	pop	si	;@20D29
	mov	sp, bp	;@20D2A
	pop	bp	;@20D2C
	retf	4	;@20D2D
	push	bp	;@20D30
	mov	bp, sp	;@20D31
	dec	sp	;@20D33
	dec	sp	;@20D34
	push	si	;@20D35
	push	di	;@20D36
	mov	si, word ptr [bp+8]	;@20D37
	mov	es, word ptr ds:[83A2h]	;@20D3A
	push	word ptr es:[si+0Ah]	;@20D3E
	xor	ax, ax	;@20D42
	push	ax	;@20D44
	push	ax	;@20D45
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@20D46
	mov	es, word ptr ds:[83A2h]	;@20D4B
	mov	word ptr es:[si+0Ah], ax	;@20D4F
	mov	word ptr [bp-2], 0	;@20D53
	cmp	byte ptr ds:[64BCh], 0	;@20D58
	je	@@52	;@20D5D
	push	si	;@20D5F
	push	ss	;@20D60
	lea	ax, [bp-2]	;@20D61
	push	ax	;@20D64
	db	9Ah, 2Fh, 0, 50h, 2	; lcall 0x250, 0x2f	;@20D65
	mov	si, ax	;@20D6A
@@52:	mov	es, word ptr ds:[83A2h]	;@20D6C
	mov	bx, word ptr es:[si+0Ah]	;@20D70
	mov	di, word ptr es:[bx+8]	;@20D74
	mov	es, word ptr ds:[65B6h]	;@20D78
	cmp	word ptr es:[di], 12h	;@20D7C
	je	@@54	;@20D80
	mov	bx, word ptr es:[di]	;@20D82
	test	byte ptr [bx+9EAh], 14h	;@20D85
	je	@@53	;@20D8A
	mov	bx, word ptr es:[di+7]	;@20D8C
	cmp	word ptr es:[bx], 12h	;@20D90
	je	@@54	;@20D94
@@53:	mov	es, word ptr ds:[65B6h]	;@20D96
	cmp	word ptr es:[di], 0	;@20D9A
	je	@@54	;@20D9E
	mov	ax, 0F4h	;@20DA0
	push	ax	;@20DA3
	push	si	;@20DA4
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@20DA5
	jmp	short @@56	;@20DAA
@@54:	mov	es, word ptr ds:[83A2h]	;@20DAC
	cmp	word ptr es:[si], 36h	;@20DB0
	jne	@@55	;@20DB4
	push	si	;@20DB6
	push	word ptr [bp+6]	;@20DB7
	push	cs	;@20DBA
	call	@@7	;@20DBB
	mov	si, ax	;@20DBE
@@55:	push	word ptr [bp-2]	;@20DC0
	push	si	;@20DC3
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@20DC4
	push	ax	;@20DC9
	xor	ax, ax	;@20DCA
	push	ax	;@20DCC
	push	ax	;@20DCD
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@20DCE
@@56:	pop	di	;@20DD3
	pop	si	;@20DD4
	mov	sp, bp	;@20DD5
	pop	bp	;@20DD7
	retf	4	;@20DD8
O061	ends

G20DDB	segment byte public 'CODE'
	db	0EFh, 3, 74h, 3, 33h, 3, 18h, 3, 2, 3, 6Ch, 2, 51h, 2, 41h, 2	;@20DDB
	db	25h, 2, 2, 2, 0E6h, 1, 0EEh, 0, 84h, 0, 76h, 0, 39h, 0, 1Bh, 0
	db	15h, 0, 0Fh, 0, 52h, 7, 19h, 7, 0C9h, 6, 0BEh, 6, 0B1h, 6, 54h
	db	6, 26h, 6, 1Ch, 6, 16h, 6, 0F8h, 5, 0EAh, 5, 0DFh, 5, 0D5h, 5
	db	0CFh, 5, 0C6h, 5, 0AFh, 5, 9Bh, 5, 81h, 5, 6Fh, 5, 65h, 5, 5Ah
	db	5, 41h, 5, 0F9h, 4, 0D8h, 4, 0BBh, 4, 0B2h, 4, 0A7h, 4, 94h, 4
	db	74h, 4, 6Eh, 4, 49h, 4, 15h, 4, 0Bh, 4, 0F1h, 0Ah, 0E7h, 0Ah, 0C8h
	db	0Ah, 88h, 0Ah, 69h, 0Ah, 46h, 0Ah, 3Ch, 0Ah, 0A5h, 9, 7Dh, 9, 62h
	db	9, 58h, 9, 0Fh, 9, 0E2h, 8, 8Bh, 8, 36h, 8, 0Fh, 8, 5, 8, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G20DDB	ends

O062	segment para public 'CODE'
	assume	cs:O062
C6PRE:	inc	bp	;@20E70
	push	bp	;@20E71
	mov	bp, sp	;@20E72
	push	si	;@20E74
	push	di	;@20E75
	mov	di, word ptr [bp+6]	;@20E76
	les	bx, dword ptr [bp+0Ah]	;@20E79
	mov	si, word ptr es:[bx]	;@20E7C
	cmp	di, word ptr ds:[64BAh]	;@20E7F
	jne	@@1	;@20E83
	xor	di, di	;@20E85
@@1:	mov	es, word ptr ds:[83A2h]	;@20E87
	push	word ptr es:[si+0Ah]	;@20E8B
	push	di	;@20E8F
	xor	ax, ax	;@20E90
	push	ax	;@20E92
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@20E93
	push	ax	;@20E98
	db	9Ah, 48h, 0, 0F8h, 1	; lcall 0x1f8, 0x48	;@20E99
	mov	es, word ptr ds:[83A2h]	;@20E9E
	mov	word ptr es:[si+0Ah], ax	;@20EA2
	mov	bx, word ptr es:[si+0Ah]	;@20EA6
	cmp	word ptr es:[bx], 0	;@20EAA
	jne	@@4	;@20EAE
	xor	ax, ax	;@20EB0
@@2:	push	ax	;@20EB2
	les	bx, dword ptr [bp+0Ah]	;@20EB3
	push	word ptr es:[bx]	;@20EB6
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@20EB9
	les	bx, dword ptr [bp+0Ah]	;@20EBE
	mov	word ptr es:[bx], ax	;@20EC1
@@3:	mov	al, 1	;@20EC4
	jmp	@@8	;@20EC6
@@4:	mov	es, word ptr ds:[83A2h]	;@20EC9
	mov	bx, word ptr es:[si+0Ah]	;@20ECD
	mov	bx, word ptr es:[bx+8]	;@20ED1
	mov	es, word ptr ds:[65B6h]	;@20ED5
	cmp	word ptr es:[bx], 0Ch	;@20ED9
	jne	@@5	;@20EDD
	mov	ax, 0FAh	;@20EDF
	jmp	@@2	;@20EE2
@@5:	cmp	byte ptr ds:[64BCh], 0	;@20EE4
	je	@@7	;@20EE9
	push	word ptr [bp+0Ch]	;@20EEB
	push	word ptr [bp+0Ah]	;@20EEE
	push	word ptr [bp+4]	;@20EF1
	push	word ptr [bp+8]	;@20EF4
	db	9Ah, 39h, 0, 50h, 2	; lcall 0x250, 0x39	;@20EF7
	or	al, al	;@20EFC
	je	@@6	;@20EFE
	jmp	@@3	;@20F00
@@6:	mov	es, word ptr ds:[83A2h]	;@20F02
	mov	bx, word ptr es:[si+0Ah]	;@20F06
	mov	bx, word ptr es:[bx+8]	;@20F0A
	mov	es, word ptr ds:[65B6h]	;@20F0E
	mov	bx, word ptr es:[bx]	;@20F12
	test	byte ptr [bx+9EAh], 40h	;@20F15
	je	@@7	;@20F1A
	mov	es, word ptr ds:[83A2h]	;@20F1C
	push	word ptr es:[si+0Ah]	;@20F20
	push	word ptr [bp+4]	;@20F24
	push	di	;@20F27
	db	9Ah, 20h, 0, 8, 3	; lcall 0x308, 0x20	;@20F28
	mov	es, word ptr ds:[83A2h]	;@20F2D
	mov	word ptr es:[si+0Ah], ax	;@20F31
@@7:	les	bx, dword ptr [bp+0Ah]	;@20F35
	mov	bx, word ptr es:[bx]	;@20F38
	mov	es, word ptr ds:[83A2h]	;@20F3B
	push	word ptr es:[bx+0Ah]	;@20F3F
	db	9Ah, 5Ch, 0, 0F8h, 1	; lcall 0x1f8, 0x5c	;@20F43
	mov	es, word ptr ds:[83A2h]	;@20F48
	mov	word ptr es:[si+0Ah], ax	;@20F4C
	mov	al, 0	;@20F50
@@8:	pop	di	;@20F52
	pop	si	;@20F53
	pop	bp	;@20F54
	dec	bp	;@20F55
	ret	0Ah	;@20F56
L20F59:	push	bp	;@20F59
	mov	bp, sp	;@20F5A
	push	si	;@20F5C
	push	di	;@20F5D
	mov	bx, word ptr [bp+0Ah]	;@20F5E
	mov	es, word ptr ds:[83A2h]	;@20F61
	push	word ptr es:[bx+0Ah]	;@20F65
	xor	ax, ax	;@20F69
	push	ax	;@20F6B
	push	ax	;@20F6C
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@20F6D
	mov	si, ax	;@20F72
	mov	es, word ptr ds:[83A2h]	;@20F74
	mov	bx, word ptr es:[si+8]	;@20F78
	mov	es, word ptr ds:[65B6h]	;@20F7C
	cmp	word ptr es:[bx], 0Dh	;@20F80
	jne	@@1	;@20F84
	mov	es, word ptr ds:[83A2h]	;@20F86
	mov	bx, word ptr es:[si+8]	;@20F8A
	mov	es, word ptr ds:[65B6h]	;@20F8E
	cmp	word ptr es:[bx+9], 0	;@20F92
	je	@@1	;@20F97
	push	si	;@20F99
	db	9Ah, 4Dh, 0, 0F8h, 1	; lcall 0x1f8, 0x4d	;@20F9A
	mov	si, ax	;@20F9F
@@1:	mov	bx, word ptr [bp+0Ah]	;@20FA1
	mov	es, word ptr ds:[83A2h]	;@20FA4
	mov	word ptr es:[bx+0Ah], si	;@20FA8
	push	ss	;@20FAC
	lea	ax, [bp+0Ah]	;@20FAD
	push	ax	;@20FB0
	push	word ptr [bp+8]	;@20FB1
	xor	ax, ax	;@20FB4
	push	ax	;@20FB6
	mov	ax, 14h	;@20FB7
	push	ax	;@20FBA
	call	C6PRE	;@20FBB
	or	al, al	;@20FBE
	je	@@2	;@20FC0
	jmp	@@11	;@20FC2
@@2:	mov	bx, word ptr [bp+0Ah]	;@20FC5
	mov	es, word ptr ds:[83A2h]	;@20FC8
	mov	si, word ptr es:[bx+0Ah]	;@20FCC
	mov	bx, word ptr es:[si+8]	;@20FD0
	mov	es, word ptr ds:[65B6h]	;@20FD4
	mov	di, word ptr es:[bx]	;@20FD8
	mov	es, word ptr ds:[83A2h]	;@20FDB
	mov	bx, word ptr es:[si+8]	;@20FDF
	mov	es, word ptr ds:[65B6h]	;@20FE3
	mov	bx, word ptr es:[bx]	;@20FE7
	test	byte ptr [bx+9EAh], 14h	;@20FEA
	je	@@3	;@20FEF
	mov	es, word ptr ds:[83A2h]	;@20FF1
	mov	bx, word ptr es:[si+8]	;@20FF5
	mov	es, word ptr ds:[65B6h]	;@20FF9
	mov	bx, word ptr es:[bx+7]	;@20FFD
	cmp	word ptr es:[bx], 12h	;@21001
	jne	@@3	;@21005
	mov	al, byte ptr [bp+6]	;@21007
	mov	ah, 0	;@2100A
	or	ax, ax	;@2100C
	jne	@@6	;@2100E
	push	word ptr [bp+0Ah]	;@21010
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@21013
	mov	ax, si	;@21018
	jmp	@@12	;@2101A
@@3:	mov	al, byte ptr [di+9EAh]	;@2101D
	mov	ah, 0	;@21021
	test	ax, 14h	;@21023
	jne	@@6	;@21026
	or	di, di	;@21028
	jne	@@4	;@2102A
	xor	ax, ax	;@2102C
	jmp	short @@5	;@2102E
@@4:	mov	ax, 12h	;@21030
@@5:	jmp	@@9	;@21033
@@6:	mov	es, word ptr ds:[83A2h]	;@21036
	mov	bx, word ptr es:[si+8]	;@2103A
	mov	es, word ptr ds:[65B6h]	;@2103E
	mov	bx, word ptr es:[bx]	;@21042
	test	byte ptr [bx+9EAh], 14h	;@21045
	je	@@7	;@2104A
	mov	es, word ptr ds:[83A2h]	;@2104C
	mov	bx, word ptr es:[si+8]	;@21050
	mov	es, word ptr ds:[65B6h]	;@21054
	mov	bx, word ptr es:[bx+7]	;@21058
	cmp	word ptr es:[bx], 0Ch	;@2105C
	jne	@@7	;@21060
	mov	ax, 0FAh	;@21062
	jmp	short @@9	;@21065
@@7:	mov	es, word ptr ds:[83A2h]	;@21067
	mov	bx, word ptr es:[si+8]	;@2106B
	mov	es, word ptr ds:[65B6h]	;@2106F
	push	word ptr es:[bx+7]	;@21073
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@21077
	or	ax, dx	;@2107C
	jne	@@10	;@2107E
	mov	es, word ptr ds:[83A2h]	;@21080
	mov	bx, word ptr es:[si+8]	;@21084
	mov	es, word ptr ds:[65B6h]	;@21088
	mov	bx, word ptr es:[bx]	;@2108C
	test	byte ptr [bx+9EAh], 14h	;@2108F
	je	@@8	;@21094
	mov	es, word ptr ds:[83A2h]	;@21096
	mov	bx, word ptr es:[si+8]	;@2109A
	mov	es, word ptr ds:[65B6h]	;@2109E
	mov	bx, word ptr es:[bx+7]	;@210A2
	cmp	word ptr es:[bx], 12h	;@210A6
	je	@@10	;@210AA
@@8:	mov	es, word ptr ds:[83A2h]	;@210AC
	mov	bx, word ptr es:[si+8]	;@210B0
	mov	es, word ptr ds:[65B6h]	;@210B4
	mov	bx, word ptr es:[bx+7]	;@210B8
	cmp	word ptr es:[bx], 11h	;@210BC
	je	@@10	;@210C0
	mov	ax, 108h	;@210C2
@@9:	push	ax	;@210C5
	push	word ptr [bp+0Ah]	;@210C6
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@210C9
	jmp	short @@12	;@210CE
@@10:	mov	es, word ptr ds:[83A2h]	;@210D0
	mov	bx, word ptr es:[si+8]	;@210D4
	mov	es, word ptr ds:[65B6h]	;@210D8
	mov	ax, word ptr es:[bx+7]	;@210DC
	mov	bx, word ptr [bp+0Ah]	;@210E0
	mov	es, word ptr ds:[83A2h]	;@210E3
	mov	word ptr es:[bx+8], ax	;@210E7
	or	byte ptr es:[bx+6], 1	;@210EB
@@11:	mov	ax, word ptr [bp+0Ah]	;@210F0
@@12:	pop	di	;@210F3
	pop	si	;@210F4
	pop	bp	;@210F5
	retf	6	;@210F6
C6PRED:	inc	bp	;@210F9
	push	bp	;@210FA
	mov	bp, sp	;@210FB
	push	si	;@210FD
	mov	si, word ptr [bp+4]	;@210FE
	jmp	short @@2	;@21101
@@1:	mov	es, word ptr ds:[83A2h]	;@21103
	mov	si, word ptr es:[si+0Ah]	;@21107
@@2:	or	si, si	;@2110B
	je	@@3	;@2110D
	mov	es, word ptr ds:[83A2h]	;@2110F
	cmp	word ptr es:[si], 3Bh	;@21113
	je	@@1	;@21117
@@3:	or	si, si	;@21119
	jne	@@4	;@2111B
	jmp	@@11	;@2111D
@@4:	mov	es, word ptr ds:[83A2h]	;@21120
	cmp	word ptr es:[si], 1	;@21124
	jne	@@11	;@21128
	cmp	byte ptr ds:[64BCh], 0	;@2112A
	je	@@7	;@2112F
	mov	bx, word ptr es:[si+0Ah]	;@21131
	mov	es, word ptr ds:[662Ch]	;@21135
	mov	al, byte ptr es:[bx+7]	;@21139
	mov	ah, 0	;@2113D
	sar	ax, 1	;@2113F
	sar	ax, 1	;@21141
	sar	ax, 1	;@21143
	cmp	ax, 7	;@21145
	jne	@@5	;@21148
	jmp	short @@9	;@2114A
@@5:	xor	ax, ax	;@2114C
@@6:	jmp	short @@12	;@2114E
@@7:	mov	es, word ptr ds:[83A2h]	;@21150
	mov	bx, word ptr es:[si+0Ah]	;@21154
	mov	es, word ptr ds:[662Ch]	;@21158
	mov	al, byte ptr es:[bx+7]	;@2115C
	mov	ah, 0	;@21160
	sar	ax, 1	;@21162
	sar	ax, 1	;@21164
	sar	ax, 1	;@21166
	cmp	ax, 5	;@21168
	je	@@8	;@2116B
	mov	es, word ptr ds:[83A2h]	;@2116D
	mov	bx, word ptr es:[si+0Ah]	;@21171
	mov	es, word ptr ds:[662Ch]	;@21175
	mov	al, byte ptr es:[bx+7]	;@21179
	mov	ah, 0	;@2117D
	sar	ax, 1	;@2117F
	sar	ax, 1	;@21181
	sar	ax, 1	;@21183
	cmp	ax, 6	;@21185
	jne	@@10	;@21188
@@8:	mov	es, word ptr ds:[83A2h]	;@2118A
	mov	bx, word ptr es:[si+0Ah]	;@2118E
	mov	es, word ptr ds:[662Ch]	;@21192
	test	byte ptr es:[bx+6], 8	;@21196
	je	@@10	;@2119B
@@9:	mov	ax, 1	;@2119D
	jmp	@@6	;@211A0
@@10:	jmp	@@5	;@211A2
	db	0EBh, 0A8h	;@211A4
@@11:	mov	al, 0	;@211A6
@@12:	pop	si	;@211A8
	pop	bp	;@211A9
	dec	bp	;@211AA
	ret	2	;@211AB
C6KIND:	push	bp	;@211AE
	mov	bp, sp	;@211AF
	push	si	;@211B1
	mov	si, word ptr [bp+6]	;@211B2
	jmp	short @@2	;@211B5
@@1:	mov	es, word ptr ds:[83A2h]	;@211B7
	mov	si, word ptr es:[si+0Ah]	;@211BB
@@2:	mov	es, word ptr ds:[83A2h]	;@211BF
	cmp	word ptr es:[si], 3Bh	;@211C3
	je	@@1	;@211C7
	cmp	word ptr es:[si], 1	;@211C9
	jne	@@4	;@211CD
	mov	bx, word ptr es:[si+0Ah]	;@211CF
	mov	es, word ptr ds:[662Ch]	;@211D3
	test	byte ptr es:[bx+6], 80h	;@211D7
	je	@@6	;@211DC
@@3:	mov	ax, 0Fh	;@211DE
	jmp	short @@7	;@211E1
@@4:	mov	es, word ptr ds:[83A2h]	;@211E3
	cmp	word ptr es:[si], 31h	;@211E7
	jne	@@6	;@211EB
	mov	bx, word ptr es:[si+0Ah]	;@211ED
	mov	bx, word ptr es:[bx+8]	;@211F1
	mov	es, word ptr ds:[65B6h]	;@211F5
	cmp	word ptr es:[bx], 0Eh	;@211F9
	jne	@@5	;@211FD
	jmp	@@3	;@211FF
@@5:	mov	es, word ptr ds:[83A2h]	;@21201
	mov	bx, word ptr es:[si+0Ah]	;@21205
	mov	bx, word ptr es:[bx+8]	;@21209
	mov	es, word ptr ds:[65B6h]	;@2120D
	mov	ax, word ptr es:[bx]	;@21211
	jmp	short @@7	;@21214
@@6:	xor	ax, ax	;@21216
@@7:	pop	si	;@21218
	pop	bp	;@21219
	retf	2	;@2121A
	push	bp	;@2121D
	mov	bp, sp	;@2121E
	sub	sp, 8	;@21220
	push	si	;@21223
	push	di	;@21224
	mov	es, word ptr ds:[83A2h]	;@21225
	mov	bx, word ptr [bp+0Ah]	;@21229
	cmp	word ptr es:[bx], 32h	;@2122C
	je	@@8	;@21230
	mov	ax, 1	;@21232
	jmp	short @@9	;@21235
@@8:	xor	ax, ax	;@21237
@@9:	mov	byte ptr [bp-2], al	;@21239
	mov	es, word ptr ds:[83A2h]	;@2123C
	mov	bx, word ptr [bp+0Ah]	;@21240
	mov	word ptr es:[bx], 32h	;@21243
	mov	byte ptr [bp-3], 0	;@21248
	cmp	byte ptr ds:[64BCh], 0	;@2124C
	je	@@12	;@21251
	cmp	word ptr es:[bx+0Ah], 0	;@21253
	je	@@12	;@21258
	mov	bx, word ptr es:[bx+0Ah]	;@2125A
	cmp	word ptr es:[bx], 1	;@2125E
	jne	@@12	;@21262
	mov	bx, word ptr [bp+0Ah]	;@21264
	mov	bx, word ptr es:[bx+0Ah]	;@21267
	mov	bx, word ptr es:[bx+0Ah]	;@2126B
	mov	es, word ptr ds:[662Ch]	;@2126F
	mov	al, byte ptr es:[bx+7]	;@21273
	mov	ah, 0	;@21277
	sar	ax, 1	;@21279
	sar	ax, 1	;@2127B
	sar	ax, 1	;@2127D
	cmp	ax, 9	;@2127F
	jne	@@10	;@21282
	mov	ax, 1	;@21284
	jmp	short @@11	;@21287
@@10:	xor	ax, ax	;@21289
@@11:	mov	byte ptr [bp-3], al	;@2128B
@@12:	mov	bx, word ptr [bp+0Ah]	;@2128E
	mov	es, word ptr ds:[83A2h]	;@21291
	mov	bx, word ptr es:[bx+0Ah]	;@21295
	mov	al, byte ptr es:[bx+6]	;@21299
	mov	ah, 0	;@2129D
	test	ax, 1	;@2129F
	jne	@@16	;@212A2
	mov	bx, word ptr [bp+0Ah]	;@212A4
	mov	bx, word ptr es:[bx+0Ah]	;@212A7
	cmp	word ptr es:[bx], 31h	;@212AB
	jne	@@13	;@212AF
	mov	bx, word ptr [bp+0Ah]	;@212B1
	push	word ptr es:[bx+0Ah]	;@212B4
	xor	ax, ax	;@212B8
	push	ax	;@212BA
	mov	al, 1	;@212BB
	push	ax	;@212BD
	push	cs	;@212BE
	call	L20F59	;@212BF
	jmp	short @@15	;@212C2
@@13:	mov	bx, word ptr [bp+0Ah]	;@212C4
	mov	es, word ptr ds:[83A2h]	;@212C7
	mov	bx, word ptr es:[bx+0Ah]	;@212CB
	cmp	word ptr es:[bx], 3Bh	;@212CF
	jne	@@14	;@212D3
	mov	bx, word ptr [bp+0Ah]	;@212D5
	push	word ptr es:[bx+0Ah]	;@212D8
	mov	al, 1	;@212DC
	push	ax	;@212DE
	db	9Ah, 4Dh, 0, 0E0h, 1	; lcall 0x1e0, 0x4d	;@212DF
	jmp	short @@15	;@212E4
@@14:	mov	bx, word ptr [bp+0Ah]	;@212E6
	mov	es, word ptr ds:[83A2h]	;@212E9
	push	word ptr es:[bx+0Ah]	;@212ED
	xor	ax, ax	;@212F1
	push	ax	;@212F3
	push	ax	;@212F4
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@212F5
@@15:	mov	bx, word ptr [bp+0Ah]	;@212FA
	mov	es, word ptr ds:[83A2h]	;@212FD
	mov	word ptr es:[bx+0Ah], ax	;@21301
@@16:	cmp	byte ptr ds:[64BCh], 0	;@21305
	je	@@17	;@2130A
	mov	bx, word ptr [bp+0Ah]	;@2130C
	mov	es, word ptr ds:[83A2h]	;@2130F
	mov	bx, word ptr es:[bx+0Ah]	;@21313
	mov	bx, word ptr es:[bx+8]	;@21317
	mov	es, word ptr ds:[65B6h]	;@2131B
	mov	bx, word ptr es:[bx]	;@2131F
	test	byte ptr [bx+9EAh], 14h	;@21322
	je	@@17	;@21327
	mov	bx, word ptr [bp+0Ah]	;@21329
	mov	es, word ptr ds:[83A2h]	;@2132C
	mov	bx, word ptr es:[bx+0Ah]	;@21330
	mov	bx, word ptr es:[bx+8]	;@21334
	mov	es, word ptr ds:[65B6h]	;@21338
	test	byte ptr es:[bx+2], 20h	;@2133C
	je	@@17	;@21341
	mov	bx, word ptr [bp+0Ah]	;@21343
	mov	es, word ptr ds:[83A2h]	;@21346
	push	word ptr es:[bx+0Ah]	;@2134A
	db	9Ah, 48h, 0, 30h, 5	; lcall 0x530, 0x48	;@2134E
	mov	bx, word ptr [bp+0Ah]	;@21353
	mov	es, word ptr ds:[83A2h]	;@21356
	mov	word ptr es:[bx+0Ah], ax	;@2135A
@@17:	mov	bx, word ptr [bp+0Ah]	;@2135E
	mov	es, word ptr ds:[83A2h]	;@21361
	mov	bx, word ptr es:[bx+0Ah]	;@21365
	mov	bx, word ptr es:[bx+8]	;@21369
	mov	es, word ptr ds:[65B6h]	;@2136D
	cmp	word ptr es:[bx], 12h	;@21371
	jne	@@19	;@21375
	cmp	byte ptr ds:[64BCh], 0	;@21377
	je	@@18	;@2137C
	mov	bx, word ptr [bp+0Ah]	;@2137E
	mov	es, word ptr ds:[83A2h]	;@21381
	mov	bx, word ptr es:[bx+0Ah]	;@21385
	cmp	word ptr es:[bx], 1	;@21389
	jne	@@18	;@2138D
	mov	bx, word ptr [bp+0Ah]	;@2138F
	mov	bx, word ptr es:[bx+0Ah]	;@21392
	and	byte ptr es:[bx+6], 0FEh	;@21396
	mov	bx, word ptr [bp+0Ah]	;@2139B
	push	word ptr es:[bx+0Ah]	;@2139E
	push	word ptr [bp+6]	;@213A2
	db	9Ah, 25h, 0, 0D8h, 1	; lcall 0x1d8, 0x25	;@213A5
	mov	bx, word ptr [bp+0Ah]	;@213AA
	mov	es, word ptr ds:[83A2h]	;@213AD
	mov	word ptr es:[bx+0Ah], ax	;@213B1
@@18:	mov	al, byte ptr ds:[64BCh]	;@213B5
	mov	ah, 0	;@213B8
	or	ax, ax	;@213BA
	jne	@@20	;@213BC
	mov	al, byte ptr [bp-2]	;@213BE
	mov	ah, 0	;@213C1
	or	ax, ax	;@213C3
	jne	@@20	;@213C5
	mov	ax, 162h	;@213C7
	push	ax	;@213CA
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@213CB
	jmp	short @@20	;@213D0
@@19:	mov	bx, word ptr [bp+0Ah]	;@213D2
	mov	es, word ptr ds:[83A2h]	;@213D5
	mov	bx, word ptr es:[bx+0Ah]	;@213D9
	mov	bx, word ptr es:[bx+8]	;@213DD
	mov	es, word ptr ds:[65B6h]	;@213E1
	cmp	word ptr es:[bx], 11h	;@213E5
	je	@@20	;@213E9
	mov	bx, word ptr [bp+0Ah]	;@213EB
	mov	es, word ptr ds:[83A2h]	;@213EE
	mov	bx, word ptr es:[bx+0Ah]	;@213F2
	cmp	word ptr es:[bx], 4Ah	;@213F6
	je	@@20	;@213FA
	mov	bx, word ptr [bp+0Ah]	;@213FC
	push	word ptr es:[bx+0Ah]	;@213FF
	db	9Ah, 52h, 0, 0F8h, 1	; lcall 0x1f8, 0x52	;@21403
	mov	bx, word ptr [bp+0Ah]	;@21408
	mov	es, word ptr ds:[83A2h]	;@2140B
	mov	word ptr es:[bx+0Ah], ax	;@2140F
@@20:	cmp	byte ptr ds:[64BCh], 0	;@21413
	je	@@21	;@21418
	mov	bx, word ptr [bp+0Ah]	;@2141A
	mov	es, word ptr ds:[83A2h]	;@2141D
	push	word ptr es:[bx+0Ah]	;@21421
	db	9Ah, 20h, 0, 30h, 5	; lcall 0x530, 0x20	;@21425
	mov	bx, word ptr [bp+0Ah]	;@2142A
	mov	es, word ptr ds:[83A2h]	;@2142D
	mov	word ptr es:[bx+0Ah], ax	;@21431
@@21:	mov	bx, word ptr [bp+0Ah]	;@21435
	mov	es, word ptr ds:[83A2h]	;@21438
	push	word ptr es:[bx+0Ah]	;@2143C
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@21440
	mov	byte ptr [bp-1], al	;@21445
	mov	bx, word ptr [bp+0Ah]	;@21448
	mov	es, word ptr ds:[83A2h]	;@2144B
	mov	bx, word ptr es:[bx+0Ah]	;@2144F
	mov	si, word ptr es:[bx+8]	;@21453
	mov	es, word ptr ds:[65B6h]	;@21457
	cmp	word ptr es:[si], 0Ch	;@2145B
	jne	@@24	;@2145F
	mov	ax, 0FAh	;@21461
@@22:	push	ax	;@21464
	push	word ptr [bp+0Ah]	;@21465
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@21468
@@23:	db	0E9h, 0FAh, 2	; jmp @@48	;@2146D
@@24:	cmp	byte ptr ds:[64BCh], 0	;@21470
	je	@@25	;@21475
	mov	al, byte ptr [bp-2]	;@21477
	mov	ah, 0	;@2147A
	or	ax, ax	;@2147C
	jne	@@25	;@2147E
	push	ss	;@21480
	lea	ax, [bp+0Ah]	;@21481
	push	ax	;@21484
	xor	ax, ax	;@21485
	push	ax	;@21487
	push	word ptr [bp+8]	;@21488
	db	9Ah, 39h, 0, 50h, 2	; lcall 0x250, 0x39	;@2148B
	or	al, al	;@21490
	je	@@25	;@21492
	db	0E9h, 0D0h, 2	; jmp @@47	;@21494
@@25:	push	si	;@21497
	mov	bx, word ptr [bp+0Ah]	;@21498
	mov	es, word ptr ds:[83A2h]	;@2149B
	push	word ptr es:[bx+0Ah]	;@2149F
	push	cs	;@214A3
	call	C6KIND	;@214A4
	push	ax	;@214A7
	mov	al, 0	;@214A8
	push	ax	;@214AA
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@214AB
	mov	bx, word ptr [bp+0Ah]	;@214B0
	mov	es, word ptr ds:[83A2h]	;@214B3
	mov	word ptr es:[bx+8], ax	;@214B7
	cmp	byte ptr [bp-3], 0	;@214BB
	je	@@26	;@214BF
	push	word ptr es:[bx+0Ah]	;@214C1
	db	9Ah, 25h, 0, 78h, 2	; lcall 0x278, 0x25	;@214C5
	mov	bx, word ptr [bp+0Ah]	;@214CA
	mov	es, word ptr ds:[83A2h]	;@214CD
	mov	word ptr es:[bx+0Ah], ax	;@214D1
	mov	byte ptr [bp-1], 1	;@214D5
@@26:	mov	al, byte ptr [bp-1]	;@214D9
	mov	ah, 0	;@214DC
	or	ax, ax	;@214DE
	jne	@@27	;@214E0
	db	0E9h, 0DAh, 0	; jmp @@36	;@214E2
@@27:	mov	bx, word ptr [bp+0Ah]	;@214E5
	mov	es, word ptr ds:[83A2h]	;@214E8
	push	word ptr es:[bx+0Ah]	;@214EC
	call	C6PRED	;@214F0
	or	al, al	;@214F3
	je	@@28	;@214F5
	mov	ax, 0E7h	;@214F7
	jmp	@@22	;@214FA
@@28:	mov	bx, word ptr [bp+0Ah]	;@214FD
	mov	es, word ptr ds:[83A2h]	;@21500
	mov	bx, word ptr es:[bx+0Ah]	;@21504
	cmp	word ptr es:[bx], 1	;@21508
	je	@@29	;@2150C
	db	0E9h, 0B4h, 0	; jmp @@37	;@2150E
@@29:	mov	bx, word ptr [bp+0Ah]	;@21511
	mov	bx, word ptr es:[bx+0Ah]	;@21514
	mov	di, word ptr es:[bx+0Ah]	;@21518
	mov	es, word ptr ds:[662Ch]	;@2151C
	mov	al, byte ptr es:[di+7]	;@21520
	mov	ah, 0	;@21524
	sar	ax, 1	;@21526
	sar	ax, 1	;@21528
	sar	ax, 1	;@2152A
	cmp	ax, 5	;@2152C
	je	@@30	;@2152F
	mov	al, byte ptr es:[di+7]	;@21531
	mov	ah, 0	;@21535
	sar	ax, 1	;@21537
	sar	ax, 1	;@21539
	sar	ax, 1	;@2153B
	cmp	ax, 6	;@2153D
	jne	@@32	;@21540
@@30:	cmp	byte ptr ds:[1733h], 0	;@21542
	jne	@@31	;@21547
	mov	al, byte ptr ds:[79EEh]	;@21549
	cbw	;@2154C
	push	ax	;@2154D
	mov	al, byte ptr ds:[179Ah]	;@2154E
	cbw	;@21551
	neg	ax	;@21552
	sbb	ax, ax	;@21554
	inc	ax	;@21556
	pop	dx	;@21557
	test	dx, ax	;@21558
	je	@@32	;@2155A
@@31:	mov	bx, word ptr [bp+0Ah]	;@2155C
	mov	es, word ptr ds:[83A2h]	;@2155F
	mov	bx, word ptr es:[bx+8]	;@21563
	mov	es, word ptr ds:[65B6h]	;@21567
	mov	byte ptr es:[bx+0Dh], 3	;@2156B
@@32:	mov	es, word ptr ds:[662Ch]	;@21570
	mov	bx, word ptr es:[di+4]	;@21574
	mov	es, word ptr ds:[65B6h]	;@21578
	cmp	word ptr es:[bx], 12h	;@2157C
	db	75h, 25h	; jne @@35	;@21580
	mov	es, word ptr ds:[662Ch]	;@21582
	db	26h, 81h, 4Dh, 0Ah, 8, 0	; or word ptr es:[di+0Ah], 8	;@21586
	db	80h, 3Eh, 0BCh, 64h, 0	; cmp byte ptr ds:[64BCh], 0	;@2158C
	je	@@33	;@21591
	push	word ptr [bp+0Ah]	;@21593
	mov	al, byte ptr [bp-2]	;@21596
	push	ax	;@21599
	db	9Ah, 20h, 0, 78h, 2	; lcall 0x278, 0x20	;@2159A
	jmp	short @@34	;@2159F
@@33:	mov	ax, word ptr [bp+0Ah]	;@215A1
@@34:	db	0E9h, 0C3h, 1	; jmp @@48	;@215A4
@@35:	mov	es, word ptr ds:[662Ch]	;@215A7
	mov	al, byte ptr es:[di+7]	;@215AB
	mov	ah, 0	;@215AF
	sar	ax, 1	;@215B1
	sar	ax, 1	;@215B3
	sar	ax, 1	;@215B5
	cmp	ax, 6	;@215B7
	jg	@@36	;@215BA
	db	0E9h, 0A8h, 1	; jmp @@47	;@215BC
@@36:	mov	ax, 10Dh	;@215BF
	jmp	@@22	;@215C2
@@37:	mov	bx, word ptr [bp+0Ah]	;@215C5
	mov	es, word ptr ds:[83A2h]	;@215C8
	mov	bx, word ptr es:[bx+0Ah]	;@215CC
	cmp	word ptr es:[bx], 4Ah	;@215D0
	je	@@38	;@215D4
	jmp	@@42	;@215D6
@@38:	mov	bx, word ptr [bp+0Ah]	;@215D9
	mov	bx, word ptr es:[bx+0Ah]	;@215DC
	mov	ax, word ptr es:[bx+0Ah]	;@215E0
	mov	word ptr [bp-6], ax	;@215E4
	mov	bx, word ptr [bp+0Ah]	;@215E7
	mov	bx, word ptr es:[bx+0Ah]	;@215EA
	push	word ptr es:[bx+8]	;@215EE
	mov	ax, 0Dh	;@215F2
	push	ax	;@215F5
	mov	al, 0	;@215F6
	push	ax	;@215F8
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@215F9
	mov	word ptr [bp-8], ax	;@215FE
	push	word ptr [bp-6]	;@21601
	push	word ptr ds:[6654h]	;@21604
	db	9Ah, 34h, 0, 40h, 5	; lcall 0x540, 0x34	;@21608
	mov	ah, 0	;@2160D
	or	ax, ax	;@2160F
	jne	@@39	;@21611
	mov	ax, 0B6h	;@21613
	push	ax	;@21616
	push	word ptr [bp-6]	;@21617
	db	9Ah, 3Eh, 0, 0C8h, 2	; lcall 0x2c8, 0x3e	;@2161A
	push	dx	;@2161F
	push	ax	;@21620
	xor	ax, ax	;@21621
	xor	dx, dx	;@21623
	push	ax	;@21625
	push	dx	;@21626
	push	word ptr [bp+0Ah]	;@21627
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@2162A
	db	0E9h, 38h, 1	; jmp @@48	;@2162F
@@39:	mov	bx, word ptr [bp-6]	;@21632
	mov	es, word ptr ds:[7AC0h]	;@21635
	test	byte ptr es:[bx+4], 40h	;@21639
	je	@@40	;@2163E
	db	0E9h, 1Eh, 1	; jmp @@46	;@21640
@@40:	mov	es, word ptr ds:[65B6h]	;@21643
	cmp	word ptr es:[si+3], 0	;@21647
	jne	@@41	;@2164C
	push	si	;@2164E
	db	9Ah, 5Ch, 0, 28h, 3	; lcall 0x328, 0x5c	;@2164F
	mov	si, ax	;@21654
	mov	bx, word ptr [bp+0Ah]	;@21656
	mov	es, word ptr ds:[83A2h]	;@21659
	mov	bx, word ptr es:[bx+0Ah]	;@2165D
	mov	ax, word ptr es:[bx+0Ch]	;@21661
	mov	es, word ptr ds:[65B6h]	;@21665
	mov	word ptr es:[si+3], ax	;@21669
	mov	bx, word ptr [bp-8]	;@2166D
	mov	word ptr es:[bx+7], si	;@21670
@@41:	mov	bx, word ptr [bp-8]	;@21674
	mov	es, word ptr ds:[65B6h]	;@21677
	mov	byte ptr es:[bx+0Dh], 0Bh	;@2167B
	push	word ptr [bp+0Ah]	;@21680
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@21683
	push	word ptr [bp-8]	;@21688
	mov	bx, word ptr [bp-6]	;@2168B
	mov	es, word ptr ds:[7AC0h]	;@2168E
	mov	ax, word ptr es:[bx+6]	;@21692
	xor	dx, dx	;@21696
	add	ax, 1	;@21698
	adc	dx, 0	;@2169B
	push	dx	;@2169E
	push	ax	;@2169F
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@216A0
	db	0E9h, 0C2h, 0	; jmp @@48	;@216A5
@@42:	mov	bx, word ptr [bp+0Ah]	;@216A8
	mov	es, word ptr ds:[83A2h]	;@216AB
	mov	bx, word ptr es:[bx+0Ah]	;@216AF
	cmp	word ptr es:[bx], 3Bh	;@216B3
	je	@@43	;@216B7
	db	0E9h, 0ABh, 0	; jmp @@47	;@216B9
@@43:	mov	bx, word ptr [bp+0Ah]	;@216BC
	mov	bx, word ptr es:[bx+0Ah]	;@216BF
	mov	bx, word ptr es:[bx+8]	;@216C3
	mov	es, word ptr ds:[65B6h]	;@216C7
	cmp	word ptr es:[bx], 12h	;@216CB
	db	75h, 7Ah	; jne @@45	;@216CF
	mov	bx, word ptr [bp+0Ah]	;@216D1
	mov	es, word ptr ds:[83A2h]	;@216D4
	mov	bx, word ptr es:[bx+0Ah]	;@216D8
	mov	ax, word ptr es:[bx+0Ah]	;@216DC
	mov	word ptr [bp-6], ax	;@216E0
	mov	bx, word ptr [bp+0Ah]	;@216E3
	mov	bx, word ptr es:[bx+0Ah]	;@216E6
	test	byte ptr es:[bx+6], 2	;@216EA
	db	74h, 54h	; je @@44	;@216EF
	push	word ptr [bp-6]	;@216F1
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@216F4
	mov	bx, word ptr [bp+0Ah]	;@216F9
	mov	es, word ptr ds:[83A2h]	;@216FC
	mov	ax, word ptr es:[bx+0Ah]	;@21700
	mov	word ptr [bp-6], ax	;@21704
	mov	bx, word ptr [bp-6]	;@21707
	mov	ax, word ptr es:[bx+0Ch]	;@2170A
	mov	bx, word ptr [bp+0Ah]	;@2170E
	mov	word ptr es:[bx+0Ah], ax	;@21711
	push	word ptr [bp-6]	;@21715
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@21718
	mov	bx, word ptr [bp+0Ah]	;@2171D
	mov	es, word ptr ds:[83A2h]	;@21720
	mov	bx, word ptr es:[bx+0Ah]	;@21724
	mov	bx, word ptr es:[bx+0Ah]	;@21728
	mov	es, word ptr ds:[662Ch]	;@2172C
	db	26h, 81h, 4Fh, 0Ah, 8, 0	; or word ptr es:[bx+0Ah], 8	;@21730
	db	0FFh, 76h, 0Ah	; push word ptr [bp+0Ah]	;@21736
	mov	al, byte ptr [bp-2]	;@21739
	push	ax	;@2173C
	db	9Ah, 20h, 0, 78h, 2	; lcall 0x278, 0x20	;@2173D
	jmp	@@23	;@21742
@@44:	mov	ax, 0DEh	;@21745
	jmp	@@22	;@21748
@@45:	mov	bx, word ptr [bp+0Ah]	;@2174B
	mov	es, word ptr ds:[83A2h]	;@2174E
	mov	bx, word ptr es:[bx+0Ah]	;@21752
	mov	bx, word ptr es:[bx+0Ch]	;@21756
	test	byte ptr es:[bx+6], 4	;@2175A
	je	@@47	;@2175F
@@46:	mov	ax, 0C6h	;@21761
	jmp	@@22	;@21764
@@47:	mov	ax, word ptr [bp+0Ah]	;@21767
@@48:	pop	di	;@2176A
	pop	si	;@2176B
	mov	sp, bp	;@2176C
	pop	bp	;@2176E
	retf	6	;@2176F
	push	bp	;@21772
	mov	bp, sp	;@21773
	push	ss	;@21775
	lea	ax, [bp+8]	;@21776
	push	ax	;@21779
	push	word ptr [bp+6]	;@2177A
	xor	ax, ax	;@2177D
	push	ax	;@2177F
	push	ax	;@21780
	call	C6PRE	;@21781
	or	al, al	;@21784
	je	@@49	;@21786
	jmp	@@57	;@21788
@@49:	cmp	byte ptr ds:[64BCh], 0	;@2178B
	je	@@50	;@21790
	mov	bx, word ptr [bp+8]	;@21792
	mov	es, word ptr ds:[83A2h]	;@21795
	push	word ptr es:[bx+0Ah]	;@21799
	db	9Ah, 20h, 0, 30h, 5	; lcall 0x530, 0x20	;@2179D
	mov	bx, word ptr [bp+8]	;@217A2
	mov	es, word ptr ds:[83A2h]	;@217A5
	mov	word ptr es:[bx+0Ah], ax	;@217A9
@@50:	mov	bx, word ptr [bp+8]	;@217AD
	mov	es, word ptr ds:[83A2h]	;@217B0
	push	word ptr es:[bx+0Ah]	;@217B4
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@217B8
	mov	ah, 0	;@217BD
	or	ax, ax	;@217BF
	jne	@@52	;@217C1
	mov	ax, 3Ch	;@217C3
@@51:	push	ax	;@217C6
	push	word ptr [bp+8]	;@217C7
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@217CA
	jmp	@@58	;@217CF
@@52:	mov	bx, word ptr [bp+8]	;@217D2
	mov	es, word ptr ds:[83A2h]	;@217D5
	push	word ptr es:[bx+0Ah]	;@217D9
	db	9Ah, 34h, 0, 0F8h, 1	; lcall 0x1f8, 0x34	;@217DD
	mov	ah, 0	;@217E2
	or	ax, ax	;@217E4
	jne	@@53	;@217E6
	mov	ax, 1Eh	;@217E8
	jmp	@@51	;@217EB
@@53:	mov	bx, word ptr [bp+8]	;@217ED
	mov	es, word ptr ds:[83A2h]	;@217F0
	mov	bx, word ptr es:[bx+0Ah]	;@217F4
	mov	bx, word ptr es:[bx+8]	;@217F8
	mov	es, word ptr ds:[65B6h]	;@217FC
	mov	bx, word ptr es:[bx]	;@21800
	mov	al, byte ptr [bx+9EAh]	;@21803
	mov	ah, 0	;@21807
	test	ax, 7	;@21809
	jne	@@56	;@2180C
	mov	bx, word ptr [bp+8]	;@2180E
	mov	es, word ptr ds:[83A2h]	;@21811
	mov	bx, word ptr es:[bx+0Ah]	;@21815
	mov	bx, word ptr es:[bx+8]	;@21819
	mov	es, word ptr ds:[65B6h]	;@2181D
	mov	bx, word ptr es:[bx]	;@21821
	test	byte ptr [bx+9EAh], 40h	;@21824
	je	@@54	;@21829
	mov	ax, 54h	;@2182B
	jmp	short @@55	;@2182E
@@54:	mov	ax, 0FFh	;@21830
@@55:	jmp	@@51	;@21833
@@56:	mov	bx, word ptr [bp+8]	;@21835
	mov	es, word ptr ds:[83A2h]	;@21838
	mov	bx, word ptr es:[bx+0Ah]	;@2183C
	mov	ax, word ptr es:[bx+8]	;@21840
	mov	bx, word ptr [bp+8]	;@21844
	mov	word ptr es:[bx+8], ax	;@21847
	mov	bx, word ptr es:[bx+0Ah]	;@2184B
	mov	bx, word ptr es:[bx+8]	;@2184F
	mov	es, word ptr ds:[65B6h]	;@21853
	mov	bx, word ptr es:[bx]	;@21857
	test	byte ptr [bx+9EAh], 14h	;@2185A
	je	@@57	;@2185F
	mov	bx, word ptr [bp+8]	;@21861
	mov	es, word ptr ds:[83A2h]	;@21864
	mov	bx, word ptr es:[bx+8]	;@21868
	mov	es, word ptr ds:[65B6h]	;@2186C
	push	word ptr es:[bx+7]	;@21870
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@21874
	or	ax, dx	;@21879
	jne	@@57	;@2187B
	mov	ax, 108h	;@2187D
	jmp	@@51	;@21880
@@57:	mov	ax, word ptr [bp+8]	;@21883
@@58:	pop	bp	;@21886
	retf	4	;@21887
	push	bp	;@2188A
	mov	bp, sp	;@2188B
	push	si	;@2188D
	push	di	;@2188E
	mov	di, word ptr [bp+6]	;@2188F
	push	ss	;@21892
	lea	ax, [bp+0Ah]	;@21893
	push	ax	;@21896
	push	word ptr [bp+8]	;@21897
	push	di	;@2189A
	mov	ax, 3	;@2189B
	push	ax	;@2189E
	call	C6PRE	;@2189F
	or	al, al	;@218A2
	je	@@59	;@218A4
	jmp	@@66	;@218A6
@@59:	mov	bx, word ptr [bp+0Ah]	;@218A9
	mov	es, word ptr ds:[83A2h]	;@218AC
	mov	si, word ptr es:[bx+0Ah]	;@218B0
	mov	bx, word ptr es:[si+8]	;@218B4
	mov	es, word ptr ds:[65B6h]	;@218B8
	mov	bx, word ptr es:[bx]	;@218BC
	mov	al, byte ptr [bx+9EAh]	;@218BF
	mov	ah, 0	;@218C3
	test	ax, 3	;@218C5
	jne	@@62	;@218C8
	mov	es, word ptr ds:[83A2h]	;@218CA
	mov	bx, word ptr es:[si+8]	;@218CE
	mov	es, word ptr ds:[65B6h]	;@218D2
	mov	bx, word ptr es:[bx]	;@218D6
	test	byte ptr [bx+9EAh], 40h	;@218D9
	je	@@60	;@218DE
	mov	ax, 54h	;@218E0
	jmp	short @@61	;@218E3
@@60:	mov	ax, 68h	;@218E5
@@61:	push	ax	;@218E8
	push	word ptr [bp+0Ah]	;@218E9
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@218EC
	jmp	short @@67	;@218F1
@@62:	mov	es, word ptr ds:[83A2h]	;@218F3
	push	word ptr es:[si+8]	;@218F7
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@218FB
	or	dx, dx	;@21900
	jg	@@65	;@21902
	jl	@@63	;@21904
	cmp	ax, word ptr ds:[6370h]	;@21906
	jae	@@65	;@2190A
@@63:	mov	es, word ptr ds:[83A2h]	;@2190C
	mov	bx, word ptr es:[si+8]	;@21910
	mov	es, word ptr ds:[65B6h]	;@21914
	mov	bx, word ptr es:[bx]	;@21918
	test	byte ptr [bx+9EAh], 20h	;@2191B
	jne	@@64	;@21920
	or	di, di	;@21922
	je	@@64	;@21924
	push	di	;@21926
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@21927
	or	dx, dx	;@2192C
	jl	@@65	;@2192E
	jne	@@64	;@21930
	cmp	ax, word ptr ds:[6370h]	;@21932
	jb	@@65	;@21936
@@64:	push	word ptr ds:[60E4h]	;@21938
	push	si	;@2193C
	xor	ax, ax	;@2193D
	push	ax	;@2193F
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@21940
	mov	si, ax	;@21945
	mov	bx, word ptr [bp+0Ah]	;@21947
	mov	es, word ptr ds:[83A2h]	;@2194A
	mov	word ptr es:[bx+0Ah], ax	;@2194E
@@65:	mov	es, word ptr ds:[83A2h]	;@21952
	mov	ax, word ptr es:[si+8]	;@21956
	mov	bx, word ptr [bp+0Ah]	;@2195A
	mov	word ptr es:[bx+8], ax	;@2195D
@@66:	mov	ax, word ptr [bp+0Ah]	;@21961
@@67:	pop	di	;@21964
	pop	si	;@21965
	pop	bp	;@21966
	retf	6	;@21967
	push	bp	;@2196A
	mov	bp, sp	;@2196B
	push	si	;@2196D
	mov	si, word ptr [bp+6]	;@2196E
	or	si, si	;@21971
	je	@@68	;@21973
	mov	es, word ptr ds:[65B6h]	;@21975
	mov	bx, word ptr es:[si]	;@21979
	mov	al, byte ptr [bx+9EAh]	;@2197C
	mov	ah, 0	;@21980
	test	ax, 1	;@21982
	jne	@@69	;@21985
@@68:	mov	si, word ptr ds:[60E4h]	;@21987
@@69:	push	ss	;@2198B
	lea	ax, [bp+0Ah]	;@2198C
	push	ax	;@2198F
	push	word ptr [bp+8]	;@21990
	push	si	;@21993
	mov	ax, 1	;@21994
	push	ax	;@21997
	call	C6PRE	;@21998
	or	al, al	;@2199B
	je	@@70	;@2199D
	jmp	@@74	;@2199F
@@70:	mov	bx, word ptr [bp+0Ah]	;@219A2
	mov	es, word ptr ds:[83A2h]	;@219A5
	mov	bx, word ptr es:[bx+0Ah]	;@219A9
	mov	bx, word ptr es:[bx+8]	;@219AD
	mov	es, word ptr ds:[65B6h]	;@219B1
	mov	bx, word ptr es:[bx]	;@219B5
	mov	al, byte ptr [bx+9EAh]	;@219B8
	mov	ah, 0	;@219BC
	test	ax, 1	;@219BE
	jne	@@71	;@219C1
	mov	ax, 0B9h	;@219C3
	push	ax	;@219C6
	push	word ptr [bp+0Ah]	;@219C7
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@219CA
	jmp	short @@75	;@219CF
@@71:	push	si	;@219D1
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@219D2
	push	ax	;@219D7
	push	dx	;@219D8
	mov	bx, word ptr [bp+0Ah]	;@219D9
	mov	es, word ptr ds:[83A2h]	;@219DC
	mov	bx, word ptr es:[bx+0Ah]	;@219E0
	push	word ptr es:[bx+8]	;@219E4
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@219E8
	pop	bx	;@219ED
	cmp	bx, dx	;@219EE
	pop	dx	;@219F0
	jl	@@73	;@219F1
	jg	@@72	;@219F3
	cmp	dx, ax	;@219F5
	jbe	@@73	;@219F7
@@72:	push	si	;@219F9
	mov	bx, word ptr [bp+0Ah]	;@219FA
	mov	es, word ptr ds:[83A2h]	;@219FD
	push	word ptr es:[bx+0Ah]	;@21A01
	xor	ax, ax	;@21A05
	push	ax	;@21A07
	db	9Ah, 20h, 0, 0F8h, 1	; lcall 0x1f8, 0x20	;@21A08
	mov	bx, word ptr [bp+0Ah]	;@21A0D
	mov	es, word ptr ds:[83A2h]	;@21A10
	mov	word ptr es:[bx+0Ah], ax	;@21A14
@@73:	mov	bx, word ptr [bp+0Ah]	;@21A18
	mov	es, word ptr ds:[83A2h]	;@21A1B
	mov	bx, word ptr es:[bx+0Ah]	;@21A1F
	mov	ax, word ptr es:[bx+8]	;@21A23
	mov	bx, word ptr [bp+0Ah]	;@21A27
	mov	word ptr es:[bx+8], ax	;@21A2A
@@74:	mov	ax, word ptr [bp+0Ah]	;@21A2E
@@75:	pop	si	;@21A31
	pop	bp	;@21A32
	retf	6	;@21A33
	push	bp	;@21A36
	mov	bp, sp	;@21A37
	push	ss	;@21A39
	lea	ax, [bp+8]	;@21A3A
	push	ax	;@21A3D
	push	word ptr [bp+6]	;@21A3E
	push	word ptr ds:[65B2h]	;@21A41
	mov	ax, 7	;@21A45
	push	ax	;@21A48
	call	C6PRE	;@21A49
	or	al, al	;@21A4C
	je	@@76	;@21A4E
	jmp	@@82	;@21A50
@@76:	mov	bx, word ptr [bp+8]	;@21A53
	mov	es, word ptr ds:[83A2h]	;@21A56
	mov	bx, word ptr es:[bx+0Ah]	;@21A5A
	mov	bx, word ptr es:[bx+8]	;@21A5E
	mov	es, word ptr ds:[65B6h]	;@21A62
	mov	bx, word ptr es:[bx]	;@21A66
	mov	al, byte ptr [bx+9EAh]	;@21A69
	mov	ah, 0	;@21A6D
	test	ax, 7	;@21A6F
	jne	@@79	;@21A72
	mov	bx, word ptr [bp+8]	;@21A74
	mov	es, word ptr ds:[83A2h]	;@21A77
	mov	bx, word ptr es:[bx+0Ah]	;@21A7B
	mov	bx, word ptr es:[bx+8]	;@21A7F
	mov	es, word ptr ds:[65B6h]	;@21A83
	mov	bx, word ptr es:[bx]	;@21A87
	test	byte ptr [bx+9EAh], 40h	;@21A8A
	je	@@77	;@21A8F
	mov	ax, 54h	;@21A91
	jmp	short @@78	;@21A94
@@77:	mov	ax, 0FFh	;@21A96
@@78:	push	ax	;@21A99
	push	word ptr [bp+8]	;@21A9A
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@21A9D
	jmp	@@83	;@21AA2
@@79:	cmp	byte ptr ds:[64BCh], 0	;@21AA5
	je	@@80	;@21AAA
	mov	bx, word ptr [bp+8]	;@21AAC
	mov	es, word ptr ds:[83A2h]	;@21AAF
	push	word ptr es:[bx+0Ah]	;@21AB3
	db	9Ah, 2Ah, 0, 60h, 2	; lcall 0x260, 0x2a	;@21AB7
	mov	bx, word ptr [bp+8]	;@21ABC
	mov	es, word ptr ds:[83A2h]	;@21ABF
	mov	word ptr es:[bx+0Ah], ax	;@21AC3
@@80:	mov	bx, word ptr [bp+8]	;@21AC7
	mov	es, word ptr ds:[83A2h]	;@21ACA
	mov	bx, word ptr es:[bx+0Ah]	;@21ACE
	mov	bx, word ptr es:[bx+8]	;@21AD2
	mov	es, word ptr ds:[65B6h]	;@21AD6
	cmp	word ptr es:[bx], 5	;@21ADA
	jge	@@81	;@21ADE
	mov	bx, word ptr [bp+8]	;@21AE0
	mov	es, word ptr ds:[83A2h]	;@21AE3
	mov	bx, word ptr es:[bx+0Ah]	;@21AE7
	mov	bx, word ptr es:[bx+8]	;@21AEB
	mov	es, word ptr ds:[65B6h]	;@21AEF
	cmp	word ptr es:[bx], 0	;@21AF3
	je	@@81	;@21AF7
	push	word ptr ds:[60E4h]	;@21AF9
	mov	bx, word ptr [bp+8]	;@21AFD
	mov	es, word ptr ds:[83A2h]	;@21B00
	push	word ptr es:[bx+0Ah]	;@21B04
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@21B08
	mov	bx, word ptr [bp+8]	;@21B0D
	mov	es, word ptr ds:[83A2h]	;@21B10
	mov	word ptr es:[bx+0Ah], ax	;@21B14
	mov	bx, word ptr es:[bx+0Ah]	;@21B18
	or	byte ptr es:[bx+6], 1	;@21B1C
@@81:	mov	bx, word ptr [bp+8]	;@21B21
	mov	es, word ptr ds:[83A2h]	;@21B24
	mov	ax, word ptr ds:[60E4h]	;@21B28
	mov	word ptr es:[bx+8], ax	;@21B2B
@@82:	mov	ax, word ptr [bp+8]	;@21B2F
@@83:	pop	bp	;@21B32
	retf	4	;@21B33
O062	ends

G21B36	segment byte public 'CODE'
	db	5Ch, 2, 0Ah, 2, 0A6h, 1, 2Dh, 1, 0, 1, 0D6h, 0, 0BBh, 0, 8Ah, 0	;@21B36
	db	4Ch, 0, 2Ch, 0, 26h, 0, 0E2h, 7, 0BDh, 7, 0ADh, 7, 9Bh, 7, 8Ch
	db	7, 2Dh, 7, 58h, 6, 3Eh, 6, 1Eh, 6, 0FBh, 5, 0D3h, 5, 0B8h, 5, 96h
	db	5, 5Eh, 5, 38h, 5, 0E1h, 4, 88h, 4, 72h, 4, 9Bh, 0Bh, 7Bh, 0Bh
	db	65h, 0Bh, 5Dh, 0Bh, 0D3h, 0Ah, 0BAh, 0Ah, 8Eh, 0Ah, 7Fh, 0Ah, 7
	db	0Ah, 70h, 9, 5Dh, 9, 4Bh, 9, 30h, 9, 0D0h, 8, 0ABh, 8, 87h, 8
	db	33h, 8, 16h, 8, 9Bh, 0Ch, 4Ah, 0Ch, 30h, 0Ch, 0, 0, 0, 0, 0, 0
G21B36	ends

O063	segment para public 'CODE'
	assume	cs:O063
L21BA0:	push	bp	;@21BA0
	mov	bp, sp	;@21BA1
	push	si	;@21BA3
	push	di	;@21BA4
	mov	di, word ptr [bp+6]	;@21BA5
	mov	ax, 18h	;@21BA8
	push	ax	;@21BAB
	push	di	;@21BAC
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@21BAD
	mov	si, ax	;@21BB2
	add	ax, 14h	;@21BB4
	push	word ptr ds:[83A2h]	;@21BB7
	push	ax	;@21BBB
	mov	ax, di	;@21BBC
	add	ax, 14h	;@21BBE
	push	word ptr ds:[83A2h]	;@21BC1
	push	ax	;@21BC5
	mov	cx, 6	;@21BC6
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@21BC9
	mov	es, word ptr ds:[83A2h]	;@21BCE
	mov	bx, word ptr es:[di+8]	;@21BD2
	mov	es, word ptr ds:[65B6h]	;@21BD6
	mov	ax, word ptr es:[bx+7]	;@21BDA
	mov	es, word ptr ds:[83A2h]	;@21BDE
	mov	word ptr es:[si+8], ax	;@21BE2
	or	byte ptr es:[si+6], 1	;@21BE6
	mov	ax, si	;@21BEB
	pop	di	;@21BED
	pop	si	;@21BEE
	pop	bp	;@21BEF
	retf	2	;@21BF0
	push	bp	;@21BF3
	mov	bp, sp	;@21BF4
	push	si	;@21BF6
	push	di	;@21BF7
	mov	si, word ptr [bp+6]	;@21BF8
	mov	es, word ptr ds:[83A2h]	;@21BFB
	cmp	word ptr es:[si], 32h	;@21BFF
	jne	@@1	;@21C03
	mov	bx, word ptr es:[si+8]	;@21C05
	mov	es, word ptr ds:[65B6h]	;@21C09
	push	word ptr es:[bx+7]	;@21C0D
	mov	es, word ptr ds:[83A2h]	;@21C11
	mov	bx, word ptr es:[si+0Ah]	;@21C15
	push	word ptr es:[bx+8]	;@21C19
	xor	ax, ax	;@21C1D
	push	ax	;@21C1F
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@21C20
	or	al, al	;@21C25
	je	@@1	;@21C27
	mov	es, word ptr ds:[83A2h]	;@21C29
	mov	di, word ptr es:[si+0Ah]	;@21C2D
	push	si	;@21C31
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@21C32
	jmp	short @@2	;@21C37
@@1:	push	si	;@21C39
	push	cs	;@21C3A
	call	L21BA0	;@21C3B
	mov	di, ax	;@21C3E
@@2:	mov	ax, di	;@21C40
	pop	di	;@21C42
	pop	si	;@21C43
	pop	bp	;@21C44
	retf	2	;@21C45
C7CHAIN:	inc	bp	;@21C48
	push	bp	;@21C49
	mov	bp, sp	;@21C4A
	sub	sp, 8	;@21C4C
	push	si	;@21C4F
	push	di	;@21C50
	mov	di, word ptr [bp+6]	;@21C51
	mov	es, word ptr ds:[83A2h]	;@21C54
	cmp	word ptr es:[di], 2Ah	;@21C58
	jne	@@3	;@21C5C
	mov	word ptr [bp-8], di	;@21C5E
	jmp	short @@2	;@21C61
@@1:	mov	word ptr [bp-6], di	;@21C63
	mov	es, word ptr ds:[83A2h]	;@21C66
	mov	di, word ptr es:[di+0Ch]	;@21C6A
@@2:	mov	es, word ptr ds:[83A2h]	;@21C6E
	cmp	word ptr es:[di], 2Ah	;@21C72
	je	@@1	;@21C76
	jmp	short @@4	;@21C78
@@3:	mov	word ptr [bp-6], 0	;@21C7A
@@4:	mov	ax, 1Bh	;@21C7F
	push	ax	;@21C82
	push	di	;@21C83
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@21C84
	mov	si, ax	;@21C89
	add	ax, 14h	;@21C8B
	push	word ptr ds:[83A2h]	;@21C8E
	push	ax	;@21C92
	mov	ax, di	;@21C93
	add	ax, 14h	;@21C95
	push	word ptr ds:[83A2h]	;@21C98
	push	ax	;@21C9C
	mov	cx, 6	;@21C9D
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@21CA0
	jmp	short @@6	;@21CA5
@@5:	mov	es, word ptr ds:[83A2h]	;@21CA7
	mov	di, word ptr es:[di+0Ah]	;@21CAB
@@6:	mov	es, word ptr ds:[83A2h]	;@21CAF
	cmp	word ptr es:[di], 3Bh	;@21CB3
	je	@@5	;@21CB7
	mov	word ptr [bp-2], 0	;@21CB9
	mov	es, word ptr ds:[65B6h]	;@21CBE
	mov	bx, word ptr [bp+4]	;@21CC2
	cmp	word ptr es:[bx], 12h	;@21CC5
	jne	@@7	;@21CC9
	mov	ax, 2	;@21CCB
	jmp	short @@8	;@21CCE
@@7:	mov	ax, 4	;@21CD0
@@8:	mov	word ptr [bp-4], ax	;@21CD3
	mov	es, word ptr ds:[83A2h]	;@21CD6
	cmp	word ptr es:[di], 31h	;@21CDA
	jne	@@10	;@21CDE
	mov	bx, word ptr es:[di+0Ah]	;@21CE0
	mov	bx, word ptr es:[bx+8]	;@21CE4
	mov	es, word ptr ds:[65B6h]	;@21CE8
	mov	al, byte ptr es:[bx+0Dh]	;@21CEC
	cbw	;@21CF0
	mov	word ptr [bp-4], ax	;@21CF1
	mov	es, word ptr ds:[83A2h]	;@21CF4
	mov	bx, word ptr es:[di+0Ah]	;@21CF8
	mov	bx, word ptr es:[bx+8]	;@21CFC
	mov	es, word ptr ds:[65B6h]	;@21D00
	cmp	word ptr es:[bx], 0Eh	;@21D04
	jne	@@9	;@21D08
	mov	word ptr [bp-2], 0Fh	;@21D0A
	jmp	short @@13	;@21D0F
@@9:	mov	es, word ptr ds:[83A2h]	;@21D11
	mov	bx, word ptr es:[di+0Ah]	;@21D15
	mov	bx, word ptr es:[bx+8]	;@21D19
	mov	es, word ptr ds:[65B6h]	;@21D1D
	mov	ax, word ptr es:[bx]	;@21D21
	mov	word ptr [bp-2], ax	;@21D24
	jmp	short @@13	;@21D27
@@10:	mov	es, word ptr ds:[83A2h]	;@21D29
	cmp	word ptr es:[di], 1	;@21D2D
	jne	@@13	;@21D31
	mov	bx, word ptr es:[di+0Ah]	;@21D33
	mov	es, word ptr ds:[662Ch]	;@21D37
	test	byte ptr es:[bx+6], 80h	;@21D3B
	je	@@11	;@21D40
	mov	word ptr [bp-2], 0Fh	;@21D42
	mov	word ptr [bp-4], 0	;@21D47
	jmp	short @@13	;@21D4C
@@11:	mov	es, word ptr ds:[83A2h]	;@21D4E
	mov	bx, word ptr es:[di+0Ah]	;@21D52
	mov	es, word ptr ds:[662Ch]	;@21D56
	mov	al, byte ptr es:[bx+7]	;@21D5A
	mov	ah, 0	;@21D5E
	sar	ax, 1	;@21D60
	sar	ax, 1	;@21D62
	sar	ax, 1	;@21D64
	cmp	ax, 5	;@21D66
	jne	@@13	;@21D69
	cmp	byte ptr ds:[1733h], 0	;@21D6B
	jne	@@12	;@21D70
	mov	al, byte ptr ds:[79EEh]	;@21D72
	cbw	;@21D75
	push	ax	;@21D76
	mov	al, byte ptr ds:[179Ah]	;@21D77
	cbw	;@21D7A
	neg	ax	;@21D7B
	sbb	ax, ax	;@21D7D
	inc	ax	;@21D7F
	pop	dx	;@21D80
	test	dx, ax	;@21D81
	je	@@13	;@21D83
@@12:	mov	word ptr [bp-4], 3	;@21D85
@@13:	mov	es, word ptr ds:[83A2h]	;@21D8A
	mov	bx, word ptr es:[di+8]	;@21D8E
	mov	es, word ptr ds:[65B6h]	;@21D92
	cmp	word ptr es:[bx], 11h	;@21D96
	jne	@@14	;@21D9A
	mov	es, word ptr ds:[83A2h]	;@21D9C
	mov	bx, word ptr es:[di+8]	;@21DA0
	mov	es, word ptr ds:[65B6h]	;@21DA4
	test	byte ptr es:[bx+2], 40h	;@21DA8
	je	@@14	;@21DAD
	mov	word ptr [bp-2], 10h	;@21DAF
	mov	word ptr [bp-4], 0	;@21DB4
@@14:	push	word ptr [bp+4]	;@21DB9
	push	word ptr [bp-2]	;@21DBC
	mov	al, 0	;@21DBF
	push	ax	;@21DC1
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@21DC2
	mov	es, word ptr ds:[83A2h]	;@21DC7
	mov	word ptr es:[si+8], ax	;@21DCB
	mov	bx, word ptr es:[si+8]	;@21DCF
	mov	es, word ptr ds:[65B6h]	;@21DD3
	mov	al, byte ptr [bp-4]	;@21DD7
	mov	byte ptr es:[bx+0Dh], al	;@21DDA
	mov	es, word ptr ds:[83A2h]	;@21DDE
	or	byte ptr es:[si+6], 1	;@21DE2
	cmp	word ptr [bp-6], 0	;@21DE7
	jne	@@15	;@21DEB
	mov	ax, si	;@21DED
	jmp	short @@18	;@21DEF
@@15:	mov	bx, word ptr [bp-6]	;@21DF1
	mov	es, word ptr ds:[83A2h]	;@21DF4
	mov	word ptr es:[bx+0Ch], si	;@21DF8
	mov	di, word ptr [bp-8]	;@21DFC
	jmp	short @@17	;@21DFF
@@16:	mov	es, word ptr ds:[83A2h]	;@21E01
	mov	ax, word ptr es:[si+8]	;@21E05
	mov	word ptr es:[di+8], ax	;@21E09
	mov	di, word ptr es:[di+0Ch]	;@21E0D
@@17:	mov	es, word ptr ds:[83A2h]	;@21E11
	cmp	word ptr es:[di], 2Ah	;@21E15
	je	@@16	;@21E19
	mov	ax, word ptr [bp-8]	;@21E1B
@@18:	pop	di	;@21E1E
	pop	si	;@21E1F
	mov	sp, bp	;@21E20
	pop	bp	;@21E22
	dec	bp	;@21E23
	ret	4	;@21E24
	push	bp	;@21E27
	mov	bp, sp	;@21E28
	push	si	;@21E2A
	mov	si, word ptr [bp+6]	;@21E2B
	push	si	;@21E2E
	mov	es, word ptr ds:[83A2h]	;@21E2F
	push	word ptr es:[si+8]	;@21E33
	call	C7CHAIN	;@21E37
	pop	si	;@21E3A
	pop	bp	;@21E3B
	retf	2	;@21E3C
L21E3F:	push	bp	;@21E3F
	mov	bp, sp	;@21E40
	dec	sp	;@21E42
	dec	sp	;@21E43
	push	si	;@21E44
	push	di	;@21E45
	mov	di, word ptr [bp+0Ah]	;@21E46
	mov	bx, word ptr [bp+8]	;@21E49
	mov	es, word ptr ds:[83A2h]	;@21E4C
	mov	si, word ptr es:[bx+8]	;@21E50
	cmp	word ptr [bp+8], 0	;@21E54
	jne	@@1	;@21E58
	xor	ax, ax	;@21E5A
	jmp	@@22	;@21E5C
@@1:	mov	es, word ptr ds:[65B6h]	;@21E5F
	cmp	word ptr es:[si], 15h	;@21E63
	jne	@@2	;@21E67
	mov	bx, word ptr es:[si+5]	;@21E69
	mov	es, word ptr ds:[615Ah]	;@21E6D
	mov	si, word ptr es:[bx+4]	;@21E71
@@2:	push	di	;@21E75
	push	si	;@21E76
	mov	ax, 2	;@21E77
	push	ax	;@21E7A
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@21E7B
	or	al, al	;@21E80
	je	@@3	;@21E82
	mov	bx, word ptr [bp+8]	;@21E84
	mov	es, word ptr ds:[83A2h]	;@21E87
	mov	word ptr es:[bx+8], di	;@21E8B
	mov	ax, word ptr [bp+8]	;@21E8F
	jmp	@@22	;@21E92
@@3:	mov	es, word ptr ds:[65B6h]	;@21E95
	mov	bx, word ptr es:[di]	;@21E99
	test	byte ptr [bx+9EAh], 14h	;@21E9C
	jne	@@4	;@21EA1
	jmp	@@13	;@21EA3
@@4:	push	word ptr [bp+8]	;@21EA6
	push	ss	;@21EA9
	lea	ax, [bp-1]	;@21EAA
	push	ax	;@21EAD
	db	9Ah, 75h, 0, 0D8h, 2	; lcall 0x2d8, 0x75	;@21EAE
	mov	word ptr [bp+8], ax	;@21EB3
	mov	al, byte ptr [bp-1]	;@21EB6
	mov	ah, 0	;@21EB9
	or	ax, ax	;@21EBB
	jne	@@7	;@21EBD
	mov	es, word ptr ds:[65B6h]	;@21EBF
	mov	bx, word ptr es:[si]	;@21EC3
	test	byte ptr [bx+9EAh], 1	;@21EC6
	je	@@7	;@21ECB
	push	di	;@21ECD
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@21ECE
	push	ax	;@21ED3
	push	dx	;@21ED4
	push	si	;@21ED5
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@21ED6
	pop	bx	;@21EDB
	cmp	bx, dx	;@21EDC
	pop	dx	;@21EDE
	jne	@@6	;@21EDF
	cmp	dx, ax	;@21EE1
	jne	@@6	;@21EE3
@@5:	mov	ax, 177h	;@21EE5
	jmp	@@15	;@21EE8
@@6:	mov	ax, 5Eh	;@21EEB
	push	ax	;@21EEE
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@21EEF
	jmp	@@16	;@21EF4
@@7:	mov	es, word ptr ds:[65B6h]	;@21EF7
	mov	bx, word ptr es:[si]	;@21EFB
	test	byte ptr [bx+9EAh], 14h	;@21EFE
	jne	@@8	;@21F03
	jmp	@@16	;@21F05
@@8:	push	di	;@21F08
	push	si	;@21F09
	mov	al, 0	;@21F0A
	push	ax	;@21F0C
	db	9Ah, 2Ah, 0, 0D8h, 2	; lcall 0x2d8, 0x2a	;@21F0D
	mov	ah, 0	;@21F12
	or	ax, ax	;@21F14
	je	@@9	;@21F16
	jmp	@@16	;@21F18
@@9:	mov	es, word ptr ds:[65B6h]	;@21F1B
	mov	ax, word ptr es:[di]	;@21F1F
	cmp	ax, word ptr es:[si]	;@21F22
	jne	@@12	;@21F25
	mov	al, byte ptr es:[di+0Dh]	;@21F27
	cmp	al, byte ptr es:[si+0Dh]	;@21F2B
	jne	@@12	;@21F2F
	mov	ax, word ptr es:[di+9]	;@21F31
	cmp	ax, word ptr es:[si+9]	;@21F35
	jne	@@12	;@21F39
	mov	bx, word ptr es:[si+7]	;@21F3B
	cmp	word ptr es:[bx], 1	;@21F3F
	je	@@10	;@21F43
	mov	bx, word ptr es:[si+7]	;@21F45
	cmp	word ptr es:[bx], 2	;@21F49
	jne	@@12	;@21F4D
@@10:	mov	es, word ptr ds:[65B6h]	;@21F4F
	mov	bx, word ptr es:[di+7]	;@21F53
	cmp	word ptr es:[bx], 1	;@21F57
	je	@@11	;@21F5B
	mov	bx, word ptr es:[di+7]	;@21F5D
	cmp	word ptr es:[bx], 2	;@21F61
	jne	@@12	;@21F65
@@11:	mov	ax, 17Bh	;@21F67
	jmp	short @@15	;@21F6A
@@12:	mov	ax, 175h	;@21F6C
	push	ax	;@21F6F
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@21F70
	jmp	short @@16	;@21F75
@@13:	mov	es, word ptr ds:[65B6h]	;@21F77
	mov	bx, word ptr es:[di]	;@21F7B
	test	byte ptr [bx+9EAh], 1	;@21F7E
	je	@@16	;@21F83
	mov	bx, word ptr es:[si]	;@21F85
	test	byte ptr [bx+9EAh], 14h	;@21F88
	je	@@16	;@21F8D
	push	di	;@21F8F
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@21F90
	push	ax	;@21F95
	push	dx	;@21F96
	push	si	;@21F97
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@21F98
	pop	bx	;@21F9D
	cmp	bx, dx	;@21F9E
	pop	dx	;@21FA0
	jne	@@14	;@21FA1
	cmp	dx, ax	;@21FA3
	jne	@@14	;@21FA5
	jmp	@@5	;@21FA7
@@14:	mov	ax, 5Eh	;@21FAA
@@15:	push	ax	;@21FAD
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@21FAE
@@16:	mov	es, word ptr ds:[65B6h]	;@21FB3
	cmp	word ptr es:[si], 8	;@21FB7
	je	@@17	;@21FBB
	cmp	word ptr es:[si], 7	;@21FBD
	jne	@@18	;@21FC1
@@17:	mov	es, word ptr ds:[65B6h]	;@21FC3
	cmp	word ptr es:[di], 6	;@21FC7
	jg	@@18	;@21FCB
	cmp	word ptr es:[di], 3	;@21FCD
	jl	@@18	;@21FD1
	mov	ax, 170h	;@21FD3
	push	ax	;@21FD6
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@21FD7
@@18:	cmp	byte ptr ds:[64BCh], 0	;@21FDC
	je	@@21	;@21FE1
	mov	es, word ptr ds:[65B6h]	;@21FE3
	mov	bx, word ptr es:[si]	;@21FE7
	test	byte ptr [bx+9EAh], 40h	;@21FEA
	je	@@21	;@21FEF
	mov	bx, word ptr es:[di]	;@21FF1
	test	byte ptr [bx+9EAh], 3	;@21FF4
	je	@@19	;@21FF9
	push	word ptr [bp+8]	;@21FFB
	mov	ax, 3	;@21FFE
	jmp	short @@20	;@22001
@@19:	mov	es, word ptr ds:[65B6h]	;@22003
	mov	bx, word ptr es:[di]	;@22007
	test	byte ptr [bx+9EAh], 14h	;@2200A
	je	@@21	;@2200F
	push	word ptr [bp+8]	;@22011
	mov	ax, 14h	;@22014
@@20:	push	ax	;@22017
	push	di	;@22018
	db	9Ah, 20h, 0, 8, 3	; lcall 0x308, 0x20	;@22019
	mov	word ptr [bp+8], ax	;@2201E
@@21:	push	di	;@22021
	push	word ptr [bp+8]	;@22022
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@22025
	push	ax	;@2202A
	xor	ax, ax	;@2202B
	push	ax	;@2202D
	push	word ptr [bp+6]	;@2202E
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@22031
@@22:	pop	di	;@22036
	pop	si	;@22037
	mov	sp, bp	;@22038
	pop	bp	;@2203A
	retf	6	;@2203B
@@23:	push	bp	;@2203E
	mov	bp, sp	;@2203F
	push	si	;@22041
	push	di	;@22042
	mov	si, word ptr [bp+6]	;@22043
	or	si, si	;@22046
	jne	@@24	;@22048
	db	0E9h, 13h, 1	; jmp @@33	;@2204A
@@24:	mov	es, word ptr ds:[83A2h]	;@2204D
	cmp	word ptr es:[si], 4Ah	;@22051
	jne	@@25	;@22055
	mov	ax, 12Ch	;@22057
	push	ax	;@2205A
	mov	bx, word ptr es:[si+0Ah]	;@2205B
	mov	es, word ptr ds:[7AC0h]	;@2205F
	push	word ptr es:[bx+2]	;@22063
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@22067
	push	dx	;@2206C
	push	ax	;@2206D
	xor	ax, ax	;@2206E
	xor	dx, dx	;@22070
	push	ax	;@22072
	push	dx	;@22073
	push	si	;@22074
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@22075
	db	0E9h, 0E5h, 0	; jmp @@34	;@2207A
@@25:	mov	es, word ptr ds:[83A2h]	;@2207D
	or	byte ptr es:[si+6], 1	;@22081
	mov	bx, word ptr es:[si+8]	;@22086
	mov	es, word ptr ds:[65B6h]	;@2208A
	cmp	word ptr es:[bx], 11h	;@2208E
	jne	@@26	;@22092
	push	si	;@22094
	mov	es, word ptr ds:[83A2h]	;@22095
	mov	bx, word ptr es:[si+8]	;@22099
	mov	es, word ptr ds:[65B6h]	;@2209D
	push	word ptr es:[bx+7]	;@220A1
	call	C7CHAIN	;@220A5
	db	0E9h, 0B7h, 0	; jmp @@34	;@220A8
@@26:	mov	es, word ptr ds:[83A2h]	;@220AB
	mov	bx, word ptr es:[si+8]	;@220AF
	mov	es, word ptr ds:[65B6h]	;@220B3
	cmp	word ptr es:[bx], 12h	;@220B7
	je	@@27	;@220BB
	db	0E9h, 0A0h, 0	; jmp @@33	;@220BD
@@27:	mov	es, word ptr ds:[83A2h]	;@220C0
	cmp	word ptr es:[si], 3Bh	;@220C4
	jne	@@29	;@220C8
	cmp	byte ptr ds:[64BCh], 0	;@220CA
	je	@@28	;@220CF
	mov	bx, word ptr es:[si+0Ch]	;@220D1
	cmp	word ptr es:[bx], 1	;@220D5
	jne	@@28	;@220D9
	mov	bx, word ptr es:[si+0Ch]	;@220DB
	cmp	word ptr es:[bx+0Eh], 0	;@220DF
	je	@@28	;@220E4
	mov	di, si	;@220E6
	mov	si, word ptr es:[si+0Ch]	;@220E8
	mov	word ptr es:[di+0Ch], 0	;@220EC
	push	di	;@220F2
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@220F3
	jmp	short @@29	;@220F8
@@28:	mov	ax, 0DEh	;@220FA
	push	ax	;@220FD
	push	si	;@220FE
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@220FF
	mov	si, ax	;@22104
@@29:	mov	es, word ptr ds:[83A2h]	;@22106
	mov	bx, word ptr es:[si+8]	;@2210A
	mov	es, word ptr ds:[65B6h]	;@2210E
	cmp	word ptr es:[bx], 12h	;@22112
	db	75h, 48h	; jne @@33	;@22116
	mov	es, word ptr ds:[83A2h]	;@22118
	cmp	word ptr es:[si], 1	;@2211C
	db	75h, 0Eh	; jne @@30	;@22120
	mov	bx, word ptr es:[si+0Ah]	;@22122
	mov	es, word ptr ds:[662Ch]	;@22126
	db	26h, 81h, 4Fh, 0Ah, 8, 0	; or word ptr es:[bx+0Ah], 8	;@2212A
@@30:	db	8Eh, 6, 0A2h, 83h	; mov es, word ptr ds:[83A2h]	;@22130
	mov	bx, word ptr es:[si+8]	;@22134
	mov	es, word ptr ds:[65B6h]	;@22138
	cmp	word ptr es:[bx+3], 0	;@2213C
	jne	@@31	;@22141
	mov	ax, 1Dh	;@22143
	jmp	short @@32	;@22146
@@31:	mov	ax, 1Bh	;@22148
@@32:	push	ax	;@2214B
	push	si	;@2214C
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@2214D
	mov	si, ax	;@22152
	push	si	;@22154
	xor	ax, ax	;@22155
	push	ax	;@22157
	push	ax	;@22158
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@22159
	mov	si, ax	;@2215E
@@33:	mov	ax, si	;@22160
@@34:	pop	di	;@22162
	pop	si	;@22163
	pop	bp	;@22164
	retf	2	;@22165
	push	bp	;@22168
	mov	bp, sp	;@22169
	push	si	;@2216B
	mov	si, word ptr [bp+6]	;@2216C
	cmp	byte ptr ds:[64BCh], 0	;@2216F
	je	@@35	;@22174
	push	si	;@22176
	db	9Ah, 48h, 0, 30h, 5	; lcall 0x530, 0x48	;@22177
	jmp	short @@36	;@2217C
@@35:	mov	ax, si	;@2217E
@@36:	push	ax	;@22180
	push	cs	;@22181
	call	@@23	;@22182
	pop	si	;@22185
	pop	bp	;@22186
	retf	2	;@22187
L2218A:	push	bp	;@2218A
	mov	bp, sp	;@2218B
	push	si	;@2218D
	mov	si, word ptr [bp+6]	;@2218E
	mov	es, word ptr ds:[65B6h]	;@22191
	cmp	word ptr es:[si], 15h	;@22195
	jne	@@1	;@22199
	mov	bx, word ptr es:[si+5]	;@2219B
	mov	es, word ptr ds:[615Ah]	;@2219F
	mov	ax, word ptr es:[bx+4]	;@221A3
	jmp	short @@2	;@221A7
@@1:	mov	ax, si	;@221A9
@@2:	pop	si	;@221AB
	pop	bp	;@221AC
	retf	2	;@221AD
	push	bp	;@221B0
	mov	bp, sp	;@221B1
	push	si	;@221B3
	mov	si, word ptr [bp+6]	;@221B4
	or	si, si	;@221B7
	jne	@@3	;@221B9
	jmp	short @@4	;@221BB
@@3:	mov	es, word ptr ds:[83A2h]	;@221BD
	mov	bx, word ptr es:[si+8]	;@221C1
	mov	es, word ptr ds:[65B6h]	;@221C5
	cmp	word ptr es:[bx], 15h	;@221C9
	jne	@@4	;@221CD
	mov	es, word ptr ds:[83A2h]	;@221CF
	mov	bx, word ptr es:[si+8]	;@221D3
	mov	es, word ptr ds:[65B6h]	;@221D7
	mov	bx, word ptr es:[bx+5]	;@221DB
	mov	es, word ptr ds:[615Ah]	;@221DF
	mov	ax, word ptr es:[bx+4]	;@221E3
	mov	es, word ptr ds:[83A2h]	;@221E7
	mov	word ptr es:[si+8], ax	;@221EB
@@4:	mov	ax, si	;@221EF
	pop	si	;@221F1
	pop	bp	;@221F2
	retf	2	;@221F3
C7CONST:	push	bp	;@221F6
	mov	bp, sp	;@221F7
	dec	sp	;@221F9
	dec	sp	;@221FA
	push	si	;@221FB
	push	di	;@221FC
	mov	si, word ptr [bp+6]	;@221FD
	mov	es, word ptr ds:[65B6h]	;@22200
	mov	bx, word ptr es:[si]	;@22204
	mov	al, byte ptr [bx+9EAh]	;@22207
	mov	ah, 0	;@2220B
	test	ax, 40h	;@2220D
	je	@@1	;@22210
	test	byte ptr es:[si+2], 1	;@22212
	je	@@2	;@22217
@@1:	mov	es, word ptr ds:[65B6h]	;@22219
	mov	al, byte ptr es:[si+2]	;@2221D
	and	al, 1	;@22221
	jmp	@@12	;@22223
@@2:	mov	es, word ptr ds:[65B6h]	;@22226
	mov	bx, word ptr es:[si+5]	;@2222A
	mov	es, word ptr ds:[615Ah]	;@2222E
	mov	di, word ptr es:[bx+2]	;@22232
	jmp	short @@5	;@22236
@@3:	mov	es, word ptr ds:[7AC0h]	;@22238
	test	byte ptr es:[di+4], 3	;@2223C
	jne	@@4	;@22241
	push	word ptr es:[di+8]	;@22243
	push	cs	;@22247
	call	C7CONST	;@22248
	or	al, al	;@2224B
	je	@@4	;@2224D
	jmp	short @@8	;@2224F
@@4:	mov	es, word ptr ds:[7AC0h]	;@22251
	mov	di, word ptr es:[di]	;@22255
@@5:	or	di, di	;@22258
	jne	@@3	;@2225A
	mov	al, byte ptr ds:[64BCh]	;@2225C
	mov	ah, 0	;@2225F
	or	ax, ax	;@22261
	jne	@@6	;@22263
	jmp	short @@11	;@22265
@@6:	mov	es, word ptr ds:[65B6h]	;@22267
	mov	bx, word ptr es:[si+5]	;@2226B
	mov	es, word ptr ds:[615Ah]	;@2226F
	mov	ax, word ptr es:[bx+0Ch]	;@22273
	jmp	short @@10	;@22277
@@7:	mov	bx, word ptr [bp-2]	;@22279
	mov	es, word ptr ds:[6624h]	;@2227C
	push	word ptr es:[bx+2]	;@22280
	push	cs	;@22284
	call	C7CONST	;@22285
	or	al, al	;@22288
	je	@@9	;@2228A
@@8:	mov	al, 1	;@2228C
	jmp	short @@12	;@2228E
@@9:	mov	es, word ptr ds:[6624h]	;@22290
	mov	bx, word ptr [bp-2]	;@22294
	mov	ax, word ptr es:[bx]	;@22297
@@10:	mov	word ptr [bp-2], ax	;@2229A
	cmp	word ptr [bp-2], 0	;@2229D
	jne	@@7	;@222A1
@@11:	mov	al, 0	;@222A3
@@12:	pop	di	;@222A5
	pop	si	;@222A6
	mov	sp, bp	;@222A7
	pop	bp	;@222A9
	retf	2	;@222AA
	push	bp	;@222AD
	mov	bp, sp	;@222AE
	push	si	;@222B0
	mov	si, word ptr [bp+6]	;@222B1
	mov	es, word ptr ds:[83A2h]	;@222B4
	cmp	word ptr es:[si], 0	;@222B8
	jne	@@13	;@222BC
	mov	al, 1	;@222BE
	jmp	short @@16	;@222C0
@@13:	mov	es, word ptr ds:[83A2h]	;@222C2
	push	word ptr es:[si+8]	;@222C6
	push	cs	;@222CA
	call	C7CONST	;@222CB
	or	al, al	;@222CE
	je	@@14	;@222D0
	mov	al, 0	;@222D2
	jmp	short @@16	;@222D4
@@14:	mov	es, word ptr ds:[83A2h]	;@222D6
	mov	bx, word ptr es:[si+8]	;@222DA
	mov	es, word ptr ds:[65B6h]	;@222DE
	test	byte ptr es:[bx+2], 1	;@222E2
	jne	@@15	;@222E7
	mov	ax, 1	;@222E9
	jmp	short @@16	;@222EC
@@15:	xor	ax, ax	;@222EE
@@16:	pop	si	;@222F0
	pop	bp	;@222F1
	retf	2	;@222F2
	push	bp	;@222F5
	mov	bp, sp	;@222F6
	push	si	;@222F8
	mov	si, word ptr [bp+6]	;@222F9
	mov	es, word ptr ds:[83A2h]	;@222FC
	cmp	word ptr es:[si], 3Bh	;@22300
	je	@@17	;@22304
	mov	al, 0	;@22306
	jmp	short @@19	;@22308
@@17:	mov	es, word ptr ds:[83A2h]	;@2230A
	mov	si, word ptr es:[si+0Ch]	;@2230E
	test	byte ptr es:[si+6], 4	;@22312
	je	@@18	;@22317
	mov	ax, 1	;@22319
	jmp	short @@19	;@2231C
@@18:	xor	ax, ax	;@2231E
@@19:	pop	si	;@22320
	pop	bp	;@22321
	retf	2	;@22322
C7COMPAT:	push	bp	;@22325
	mov	bp, sp	;@22326
	push	si	;@22328
	push	di	;@22329
	mov	si, word ptr [bp+8]	;@2232A
	mov	di, word ptr [bp+6]	;@2232D
	mov	es, word ptr ds:[65B6h]	;@22330
	cmp	word ptr es:[di], 0Ch	;@22334
	jne	@@3	;@22338
	cmp	byte ptr ds:[60E8h], 0	;@2233A
	je	@@2	;@2233F
	cmp	word ptr es:[si], 0Ch	;@22341
	jne	@@2	;@22345
@@1:	mov	al, 1	;@22347
	jmp	short @@11	;@22349
@@2:	jmp	short @@6	;@2234B
@@3:	cmp	si, di	;@2234D
	je	@@4	;@2234F
	mov	es, word ptr ds:[65B6h]	;@22351
	cmp	word ptr es:[si], 0Ch	;@22355
	jne	@@5	;@22359
@@4:	jmp	@@1	;@2235B
@@5:	mov	es, word ptr ds:[65B6h]	;@2235D
	mov	bx, word ptr es:[si]	;@22361
	test	byte ptr [bx+9EAh], 14h	;@22364
	je	@@7	;@22369
	test	byte ptr es:[si+2], 20h	;@2236B
	je	@@7	;@22370
	mov	bx, word ptr es:[di]	;@22372
	test	byte ptr [bx+9EAh], 14h	;@22375
	je	@@6	;@2237A
	test	byte ptr es:[di+2], 20h	;@2237C
	jne	@@7	;@22381
@@6:	mov	al, 0	;@22383
	jmp	short @@11	;@22385
@@7:	mov	es, word ptr ds:[65B6h]	;@22387
	mov	bx, word ptr es:[di]	;@2238B
	test	byte ptr [bx+9EAh], 15h	;@2238E
	je	@@8	;@22393
	mov	bx, word ptr es:[si]	;@22395
	test	byte ptr [bx+9EAh], 15h	;@22398
	jne	@@9	;@2239D
@@8:	mov	es, word ptr ds:[65B6h]	;@2239F
	mov	bx, word ptr es:[di]	;@223A3
	test	byte ptr [bx+9EAh], 3	;@223A6
	je	@@10	;@223AB
	mov	bx, word ptr es:[si]	;@223AD
	test	byte ptr [bx+9EAh], 3	;@223B0
	je	@@10	;@223B5
@@9:	mov	ax, 1	;@223B7
	jmp	short @@11	;@223BA
@@10:	xor	ax, ax	;@223BC
@@11:	pop	di	;@223BE
	pop	si	;@223BF
	pop	bp	;@223C0
	retf	4	;@223C1
C7RANK:	push	bp	;@223C4
	mov	bp, sp	;@223C5
	push	si	;@223C7
	push	di	;@223C8
	mov	si, word ptr [bp+8]	;@223C9
	mov	di, word ptr [bp+6]	;@223CC
	test	byte ptr [si+9EAh], 1	;@223CF
	je	@@1	;@223D4
	test	byte ptr [di+9EAh], 15h	;@223D6
	jne	@@2	;@223DB
@@1:	test	byte ptr [si+9EAh], 15h	;@223DD
	je	@@5	;@223E2
	test	byte ptr [di+9EAh], 1	;@223E4
	je	@@5	;@223E9
@@2:	mov	bx, si	;@223EB
	shl	bx, 1	;@223ED
	shl	bx, 1	;@223EF
	mov	al, byte ptr [bx+394Bh]	;@223F1
	mov	bx, di	;@223F5
	shl	bx, 1	;@223F7
	shl	bx, 1	;@223F9
	cmp	al, byte ptr [bx+394Bh]	;@223FB
	jg	@@3	;@223FF
	jmp	short @@6	;@22401
@@3:	xor	ax, ax	;@22403
@@4:	jmp	short @@9	;@22405
@@5:	test	byte ptr [si+9EAh], 14h	;@22407
	je	@@8	;@2240C
	test	byte ptr [di+9EAh], 14h	;@2240E
	je	@@8	;@22413
	cmp	si, di	;@22415
	je	@@6	;@22417
	cmp	si, 0Eh	;@22419
	je	@@7	;@2241C
	cmp	di, 0Eh	;@2241E
	je	@@7	;@22421
	mov	bx, si	;@22423
	shl	bx, 1	;@22425
	shl	bx, 1	;@22427
	mov	al, byte ptr [bx+394Bh]	;@22429
	mov	bx, di	;@2242D
	shl	bx, 1	;@2242F
	shl	bx, 1	;@22431
	cmp	al, byte ptr [bx+394Bh]	;@22433
	jg	@@7	;@22437
@@6:	mov	ax, 1	;@22439
	jmp	@@4	;@2243C
@@7:	jmp	@@3	;@2243E
	db	0EBh, 0C3h	;@22440
@@8:	mov	al, 0	;@22442
@@9:	pop	di	;@22444
	pop	si	;@22445
	pop	bp	;@22446
	retf	4	;@22447
	push	bp	;@2244A
	mov	bp, sp	;@2244B
	sub	sp, 4	;@2244D
	push	si	;@22450
	push	di	;@22451
	mov	si, word ptr [bp+6]	;@22452
	mov	es, word ptr ds:[83A2h]	;@22455
	mov	bx, word ptr es:[si+0Ah]	;@22459
	mov	ax, word ptr es:[bx+8]	;@2245D
	mov	word ptr [bp-4], ax	;@22461
	mov	di, word ptr es:[si+8]	;@22464
	mov	word ptr [bp-2], si	;@22468
	mov	es, word ptr ds:[65B6h]	;@2246B
	cmp	word ptr es:[di], 0Fh	;@2246F
	jne	@@11	;@22473
	mov	bx, word ptr [bp-4]	;@22475
	cmp	word ptr es:[bx], 0Dh	;@22478
	jne	@@10	;@2247C
	cmp	word ptr es:[bx+9], 0	;@2247E
	je	@@10	;@22483
	mov	es, word ptr ds:[83A2h]	;@22485
	push	word ptr es:[si+0Ah]	;@22489
	nop	;@2248D
	push	cs	;@2248E
	call	L22BBC	;@2248F
	push	ax	;@22492
	push	di	;@22493
	xor	ax, ax	;@22494
	push	ax	;@22496
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@22497
	mov	es, word ptr ds:[83A2h]	;@2249C
	mov	word ptr es:[si+0Ah], ax	;@224A0
	mov	bx, word ptr es:[si+0Ah]	;@224A4
	mov	ax, word ptr es:[bx+8]	;@224A8
	mov	word ptr [bp-4], ax	;@224AC
	jmp	short @@11	;@224AF
@@10:	mov	es, word ptr ds:[65B6h]	;@224B1
	mov	bx, word ptr [bp-4]	;@224B5
	mov	bx, word ptr es:[bx]	;@224B8
	test	byte ptr [bx+9EAh], 1	;@224BB
	je	@@11	;@224C0
	push	word ptr ds:[64B8h]	;@224C2
	mov	es, word ptr ds:[83A2h]	;@224C6
	push	word ptr es:[si+0Ah]	;@224CA
	xor	ax, ax	;@224CE
	push	ax	;@224D0
	push	cs	;@224D1
	call	L21E3F	;@224D2
	mov	es, word ptr ds:[83A2h]	;@224D5
	mov	word ptr es:[si+0Ah], ax	;@224D9
@@11:	mov	es, word ptr ds:[65B6h]	;@224DD
	mov	bx, word ptr [bp-4]	;@224E1
	cmp	word ptr es:[bx], 0Ch	;@224E4
	jne	@@13	;@224E8
	cmp	word ptr es:[di], 0Ch	;@224EA
	je	@@13	;@224EE
	mov	ax, 0FAh	;@224F0
	push	ax	;@224F3
	push	si	;@224F4
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@224F5
@@12:	mov	word ptr [bp-2], ax	;@224FA
	jmp	@@18	;@224FD
@@13:	push	di	;@22500
	push	word ptr [bp-4]	;@22501
	mov	ax, 1	;@22504
	push	ax	;@22507
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@22508
	or	al, al	;@2250D
	je	@@14	;@2250F
	jmp	@@17	;@22511
@@14:	push	di	;@22514
	push	word ptr [bp-4]	;@22515
	push	cs	;@22518
	call	C7COMPAT	;@22519
	mov	ah, 0	;@2251C
	or	ax, ax	;@2251E
	jne	@@15	;@22520
	mov	ax, 73h	;@22522
	push	ax	;@22525
	push	word ptr [bp-4]	;@22526
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@22529
	push	dx	;@2252E
	push	ax	;@2252F
	push	di	;@22530
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@22531
	push	dx	;@22536
	push	ax	;@22537
	push	si	;@22538
	db	9Ah, 3Eh, 0, 0D8h, 2	; lcall 0x2d8, 0x3e	;@22539
	jmp	@@12	;@2253E
@@15:	mov	al, byte ptr ds:[64BCh]	;@22540
	mov	ah, 0	;@22543
	or	ax, ax	;@22545
	je	@@16	;@22547
	mov	es, word ptr ds:[65B6h]	;@22549
	mov	bx, word ptr es:[di]	;@2254D
	test	byte ptr [bx+9EAh], 14h	;@22550
	je	@@16	;@22555
	mov	bx, word ptr es:[di+7]	;@22557
	cmp	word ptr es:[bx], 12h	;@2255B
	je	@@18	;@2255F
@@16:	mov	es, word ptr ds:[65B6h]	;@22561
	push	word ptr es:[di]	;@22565
	mov	bx, word ptr [bp-4]	;@22568
	push	word ptr es:[bx]	;@2256B
	push	cs	;@2256E
	call	C7RANK	;@2256F
	or	al, al	;@22572
	je	@@18	;@22574
	mov	es, word ptr ds:[83A2h]	;@22576
	push	word ptr es:[si+0Ah]	;@2257A
	db	9Ah, 0CAh, 0, 0D8h, 2	; lcall 0x2d8, 0xca	;@2257E
	or	al, al	;@22583
	je	@@18	;@22585
	mov	es, word ptr ds:[83A2h]	;@22587
	mov	bx, word ptr es:[si+0Ah]	;@2258B
	cmp	word ptr es:[bx], 3Bh	;@2258F
	jne	@@17	;@22593
	mov	bx, word ptr es:[si+0Ah]	;@22595
	mov	bx, word ptr es:[bx+0Ch]	;@22599
	test	byte ptr es:[bx+6], 4	;@2259D
	jne	@@18	;@225A2
@@17:	mov	es, word ptr ds:[83A2h]	;@225A4
	mov	bx, word ptr es:[si+0Ah]	;@225A8
	mov	word ptr es:[bx+8], di	;@225AC
	mov	ax, word ptr es:[si+0Ah]	;@225B0
	mov	word ptr [bp-2], ax	;@225B4
	push	si	;@225B7
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@225B8
@@18:	mov	bx, word ptr [bp-2]	;@225BD
	mov	es, word ptr ds:[83A2h]	;@225C0
	or	byte ptr es:[bx+6], 1	;@225C4
	mov	ax, word ptr [bp-2]	;@225C9
	pop	di	;@225CC
	pop	si	;@225CD
	mov	sp, bp	;@225CE
	pop	bp	;@225D0
	retf	2	;@225D1
C7RANGE:	inc	bp	;@225D4
	push	bp	;@225D5
	mov	bp, sp	;@225D6
	sub	sp, 4	;@225D8
	push	si	;@225DB
	push	di	;@225DC
	mov	si, word ptr [bp+6]	;@225DD
	mov	cx, word ptr [bp+4]	;@225E0
	mov	es, word ptr ds:[65B6h]	;@225E3
	mov	bx, cx	;@225E7
	mov	di, word ptr es:[bx]	;@225E9
	cmp	di, 1	;@225EC
	je	@@1	;@225EF
	cmp	di, 2	;@225F1
	jne	@@4	;@225F4
@@1:	mov	es, word ptr ds:[83A2h]	;@225F6
	mov	ax, word ptr es:[si+0Ch]	;@225FA
	mov	dx, word ptr es:[si+0Ah]	;@225FE
	mov	word ptr [bp-2], ax	;@22602
	mov	word ptr [bp-4], dx	;@22605
	mov	bx, di	;@22608
	shl	bx, 1	;@2260A
	shl	bx, 1	;@2260C
	shl	bx, 1	;@2260E
	mov	ax, word ptr [bx+399Ah]	;@22610
	mov	dx, word ptr [bx+3998h]	;@22614
	cmp	ax, word ptr [bp-2]	;@22618
	jg	@@4	;@2261B
	jne	@@2	;@2261D
	cmp	dx, word ptr [bp-4]	;@2261F
	ja	@@4	;@22622
@@2:	mov	bx, di	;@22624
	shl	bx, 1	;@22626
	shl	bx, 1	;@22628
	shl	bx, 1	;@2262A
	mov	ax, word ptr [bx+399Eh]	;@2262C
	mov	dx, word ptr [bx+399Ch]	;@22630
	cmp	ax, word ptr [bp-2]	;@22634
	jl	@@4	;@22637
	jne	@@3	;@22639
	cmp	dx, word ptr [bp-4]	;@2263B
	jb	@@4	;@2263E
@@3:	mov	es, word ptr ds:[83A2h]	;@22640
	mov	ax, cx	;@22644
	mov	word ptr es:[si+8], ax	;@22646
@@4:	pop	di	;@2264A
	pop	si	;@2264B
	mov	sp, bp	;@2264C
	pop	bp	;@2264E
	dec	bp	;@2264F
	ret	4	;@22650
@@5:	push	bp	;@22653
	mov	bp, sp	;@22654
	sub	sp, 12h	;@22656
	push	si	;@22659
	push	di	;@2265A
	mov	bx, word ptr [bp+6]	;@2265B
	mov	es, word ptr ds:[83A2h]	;@2265E
	mov	si, word ptr es:[bx+0Ah]	;@22662
	mov	di, word ptr es:[bx+0Ch]	;@22666
	cmp	word ptr es:[si], 0	;@2266A
	je	@@6	;@2266E
	cmp	word ptr es:[di], 0	;@22670
	jne	@@7	;@22674
@@6:	jmp	@@28	;@22676
@@7:	cmp	word ptr [bp+8], 0	;@22679
	jne	@@8	;@2267D
	mov	ax, 5	;@2267F
	jmp	short @@9	;@22682
@@8:	mov	es, word ptr ds:[65B6h]	;@22684
	mov	bx, word ptr [bp+8]	;@22688
	mov	ax, word ptr es:[bx]	;@2268B
@@9:	mov	word ptr [bp-0Ah], ax	;@2268E
	cmp	word ptr [bp-0Ah], 1	;@22691
	je	@@10	;@22695
	cmp	word ptr [bp-0Ah], 2	;@22697
	jne	@@12	;@2269B
@@10:	mov	es, word ptr ds:[83A2h]	;@2269D
	cmp	word ptr es:[si], 2	;@226A1
	jne	@@11	;@226A5
	push	si	;@226A7
	push	word ptr es:[di+8]	;@226A8
	call	C7RANGE	;@226AC
@@11:	mov	es, word ptr ds:[83A2h]	;@226AF
	cmp	word ptr es:[di], 2	;@226B3
	jne	@@12	;@226B7
	push	di	;@226B9
	push	word ptr es:[si+8]	;@226BA
	call	C7RANGE	;@226BE
@@12:	mov	es, word ptr ds:[83A2h]	;@226C1
	push	word ptr es:[si+8]	;@226C5
	push	cs	;@226C9
	call	L2218A	;@226CA
	mov	es, word ptr ds:[83A2h]	;@226CD
	mov	word ptr es:[si+8], ax	;@226D1
	mov	ax, word ptr es:[si+8]	;@226D5
	mov	word ptr [bp-2], ax	;@226D9
	mov	es, word ptr ds:[65B6h]	;@226DC
	mov	bx, word ptr [bp-2]	;@226E0
	mov	ax, word ptr es:[bx]	;@226E3
	mov	word ptr [bp-6], ax	;@226E6
	mov	es, word ptr ds:[83A2h]	;@226E9
	push	word ptr es:[di+8]	;@226ED
	push	cs	;@226F1
	call	L2218A	;@226F2
	mov	es, word ptr ds:[83A2h]	;@226F5
	mov	word ptr es:[di+8], ax	;@226F9
	mov	ax, word ptr es:[di+8]	;@226FD
	mov	word ptr [bp-4], ax	;@22701
	mov	es, word ptr ds:[65B6h]	;@22704
	mov	bx, word ptr [bp-4]	;@22708
	mov	ax, word ptr es:[bx]	;@2270B
	mov	word ptr [bp-8], ax	;@2270E
	mov	word ptr [bp-0Eh], 0	;@22711
	mov	bx, word ptr [bp-6]	;@22716
	test	byte ptr [bx+9EAh], 2	;@22719
	jne	@@13	;@2271E
	mov	bx, word ptr [bp-8]	;@22720
	test	byte ptr [bx+9EAh], 2	;@22723
	je	@@19	;@22728
@@13:	mov	bx, word ptr [bp-6]	;@2272A
	test	byte ptr [bx+9EAh], 2	;@2272D
	je	@@14	;@22732
	mov	ax, word ptr [bp-2]	;@22734
	mov	word ptr [bp-0Ch], ax	;@22737
	mov	ax, word ptr [bp-6]	;@2273A
	mov	word ptr [bp-0Eh], ax	;@2273D
@@14:	mov	bx, word ptr [bp-8]	;@22740
	test	byte ptr [bx+9EAh], 2	;@22743
	je	@@15	;@22748
	mov	ax, word ptr [bp-8]	;@2274A
	cmp	ax, word ptr [bp-0Eh]	;@2274D
	jle	@@15	;@22750
	mov	ax, word ptr [bp-4]	;@22752
	mov	word ptr [bp-0Ch], ax	;@22755
	mov	ax, word ptr [bp-8]	;@22758
	mov	word ptr [bp-0Eh], ax	;@2275B
@@15:	cmp	word ptr [bp+8], 0	;@2275E
	jne	@@16	;@22762
	jmp	@@27	;@22764
@@16:	mov	es, word ptr ds:[65B6h]	;@22767
	mov	bx, word ptr [bp+8]	;@2276B
	mov	bx, word ptr es:[bx]	;@2276E
	test	byte ptr [bx+9EAh], 2	;@22771
	jne	@@17	;@22776
	jmp	@@27	;@22778
@@17:	mov	bx, word ptr [bp+8]	;@2277B
	mov	ax, word ptr es:[bx]	;@2277E
	cmp	ax, word ptr [bp-0Eh]	;@22781
	jg	@@18	;@22784
	jmp	@@27	;@22786
@@18:	mov	ax, word ptr [bp+8]	;@22789
	mov	word ptr [bp-0Ch], ax	;@2278C
	jmp	@@27	;@2278F
@@19:	mov	bx, word ptr [bp-6]	;@22792
	shl	bx, 1	;@22795
	shl	bx, 1	;@22797
	mov	al, byte ptr [bx+394Bh]	;@22799
	cbw	;@2279D
	mov	word ptr [bp-10h], ax	;@2279E
	mov	bx, word ptr [bp-8]	;@227A1
	shl	bx, 1	;@227A4
	shl	bx, 1	;@227A6
	mov	al, byte ptr [bx+394Bh]	;@227A8
	cbw	;@227AC
	mov	word ptr [bp-12h], ax	;@227AD
	mov	ax, word ptr [bp-10h]	;@227B0
	cmp	ax, word ptr [bp-12h]	;@227B3
	ja	@@20	;@227B6
	cmp	ax, word ptr [bp-12h]	;@227B8
	jne	@@21	;@227BB
	mov	bx, word ptr [bp-6]	;@227BD
	test	byte ptr [bx+9EAh], 20h	;@227C0
	je	@@21	;@227C5
	mov	bx, word ptr [bp-8]	;@227C7
	mov	al, byte ptr [bx+9EAh]	;@227CA
	mov	ah, 0	;@227CE
	test	ax, 20h	;@227D0
	jne	@@21	;@227D3
@@20:	mov	ax, word ptr [bp-2]	;@227D5
	mov	word ptr [bp-0Ch], ax	;@227D8
	mov	ax, word ptr [bp-6]	;@227DB
	jmp	short @@22	;@227DE
@@21:	mov	ax, word ptr [bp-4]	;@227E0
	mov	word ptr [bp-0Ch], ax	;@227E3
	mov	ax, word ptr [bp-8]	;@227E6
@@22:	mov	word ptr [bp-0Eh], ax	;@227E9
	cmp	word ptr [bp+8], 0	;@227EC
	je	@@23	;@227F0
	mov	es, word ptr ds:[65B6h]	;@227F2
	mov	bx, word ptr [bp+8]	;@227F6
	mov	ax, word ptr es:[bx]	;@227F9
	jmp	short @@24	;@227FC
@@23:	mov	ax, word ptr [bp-0Eh]	;@227FE
@@24:	mov	word ptr [bp-0Ah], ax	;@22801
	cmp	word ptr [bp-0Ah], 5	;@22804
	jl	@@27	;@22808
	cmp	word ptr [bp-0Eh], 4	;@2280A
	jge	@@25	;@2280E
	mov	ax, word ptr ds:[60E4h]	;@22810
	jmp	short @@26	;@22813
@@25:	cmp	word ptr [bp-0Eh], 4	;@22815
	jne	@@27	;@22819
	mov	ax, word ptr ds:[658Ah]	;@2281B
@@26:	mov	word ptr [bp-0Ch], ax	;@2281E
@@27:	push	word ptr [bp-0Ch]	;@22821
	push	di	;@22824
	xor	ax, ax	;@22825
	push	ax	;@22827
	push	cs	;@22828
	call	L21E3F	;@22829
	mov	bx, word ptr [bp+6]	;@2282C
	mov	es, word ptr ds:[83A2h]	;@2282F
	mov	word ptr es:[bx+0Ch], ax	;@22833
	push	word ptr [bp-0Ch]	;@22837
	push	si	;@2283A
	xor	ax, ax	;@2283B
	push	ax	;@2283D
	push	cs	;@2283E
	call	L21E3F	;@2283F
	mov	bx, word ptr [bp+6]	;@22842
	mov	es, word ptr ds:[83A2h]	;@22845
	mov	word ptr es:[bx+0Ah], ax	;@22849
	mov	ax, word ptr [bp-0Ch]	;@2284D
	mov	word ptr es:[bx+8], ax	;@22850
@@28:	mov	ax, word ptr [bp+6]	;@22854
	pop	di	;@22857
	pop	si	;@22858
	mov	sp, bp	;@22859
	pop	bp	;@2285B
	retf	4	;@2285C
	push	bp	;@2285F
	mov	bp, sp	;@22860
	sub	sp, 0Ch	;@22862
	push	si	;@22865
	push	di	;@22866
	mov	bx, word ptr [bp+6]	;@22867
	mov	es, word ptr ds:[83A2h]	;@2286A
	mov	di, word ptr es:[bx+0Ah]	;@2286E
	mov	si, word ptr es:[bx+0Ch]	;@22872
	mov	byte ptr [bp-5], 0	;@22876
	mov	bx, word ptr es:[di+8]	;@2287A
	mov	es, word ptr ds:[65B6h]	;@2287E
	mov	bx, word ptr es:[bx]	;@22882
	test	byte ptr [bx+9EAh], 3	;@22885
	je	@@32	;@2288A
	mov	es, word ptr ds:[83A2h]	;@2288C
	mov	bx, word ptr es:[si+8]	;@22890
	mov	es, word ptr ds:[65B6h]	;@22894
	mov	bx, word ptr es:[bx]	;@22898
	test	byte ptr [bx+9EAh], 3	;@2289B
	jne	@@29	;@228A0
	mov	es, word ptr ds:[83A2h]	;@228A2
	mov	bx, word ptr es:[si+8]	;@228A6
	mov	es, word ptr ds:[65B6h]	;@228AA
	mov	bx, word ptr es:[bx]	;@228AE
	test	byte ptr [bx+9EAh], 40h	;@228B1
	je	@@30	;@228B6
@@29:	mov	ax, 1	;@228B8
	jmp	short @@31	;@228BB
@@30:	xor	ax, ax	;@228BD
@@31:	jmp	short @@33	;@228BF
@@32:	mov	es, word ptr ds:[83A2h]	;@228C1
	mov	bx, word ptr es:[si+8]	;@228C5
	mov	es, word ptr ds:[65B6h]	;@228C9
	mov	bx, word ptr es:[bx]	;@228CD
	test	byte ptr [bx+9EAh], 3	;@228D0
	je	@@34	;@228D5
	mov	es, word ptr ds:[83A2h]	;@228D7
	mov	bx, word ptr es:[di+8]	;@228DB
	mov	es, word ptr ds:[65B6h]	;@228DF
	mov	bx, word ptr es:[bx]	;@228E3
	mov	al, byte ptr [bx+9EAh]	;@228E6
	and	al, 40h	;@228EA
@@33:	mov	byte ptr [bp-5], al	;@228EC
@@34:	cmp	byte ptr [bp-5], 0	;@228EF
	je	@@35	;@228F3
	push	word ptr [bp+8]	;@228F5
	push	word ptr [bp+6]	;@228F8
	push	cs	;@228FB
	call	@@5	;@228FC
	jmp	@@53	;@228FF
@@35:	mov	es, word ptr ds:[83A2h]	;@22902
	push	word ptr es:[di+8]	;@22906
	push	cs	;@2290A
	call	L2218A	;@2290B
	mov	es, word ptr ds:[83A2h]	;@2290E
	mov	word ptr es:[di+8], ax	;@22912
	push	word ptr es:[si+8]	;@22916
	push	cs	;@2291A
	call	L2218A	;@2291B
	mov	es, word ptr ds:[83A2h]	;@2291E
	mov	word ptr es:[si+8], ax	;@22922
	push	word ptr es:[di+8]	;@22926
	push	si	;@2292A
	db	9Ah, 0D4h, 0, 0D8h, 2	; lcall 0x2d8, 0xd4	;@2292B
	mov	si, ax	;@22930
	mov	es, word ptr ds:[83A2h]	;@22932
	push	word ptr es:[si+8]	;@22936
	push	di	;@2293A
	db	9Ah, 0D4h, 0, 0D8h, 2	; lcall 0x2d8, 0xd4	;@2293B
	mov	di, ax	;@22940
	mov	es, word ptr ds:[83A2h]	;@22942
	mov	bx, word ptr es:[si+8]	;@22946
	mov	es, word ptr ds:[65B6h]	;@2294A
	mov	bx, word ptr es:[bx]	;@2294E
	test	byte ptr [bx+9EAh], 14h	;@22951
	jne	@@36	;@22956
	jmp	@@52	;@22958
@@36:	mov	es, word ptr ds:[83A2h]	;@2295B
	mov	bx, word ptr es:[di+8]	;@2295F
	mov	es, word ptr ds:[65B6h]	;@22963
	mov	bx, word ptr es:[bx]	;@22967
	test	byte ptr [bx+9EAh], 14h	;@2296A
	jne	@@37	;@2296F
	jmp	@@52	;@22971
@@37:	mov	es, word ptr ds:[83A2h]	;@22974
	mov	bx, word ptr es:[si+8]	;@22978
	mov	es, word ptr ds:[65B6h]	;@2297C
	mov	ax, word ptr es:[bx]	;@22980
	mov	word ptr [bp-8], ax	;@22983
	mov	es, word ptr ds:[83A2h]	;@22986
	mov	bx, word ptr es:[di+8]	;@2298A
	mov	es, word ptr ds:[65B6h]	;@2298E
	mov	ax, word ptr es:[bx]	;@22992
	mov	word ptr [bp-0Ah], ax	;@22995
	mov	ax, word ptr [bp-8]	;@22998
	cmp	ax, word ptr [bp-0Ah]	;@2299B
	jle	@@38	;@2299E
	jmp	short @@39	;@229A0
@@38:	mov	ax, word ptr [bp-0Ah]	;@229A2
@@39:	mov	word ptr [bp-0Ch], ax	;@229A5
	cmp	word ptr [bp-0Ch], 0Eh	;@229A8
	jne	@@40	;@229AC
	mov	ax, word ptr [bp-8]	;@229AE
	cmp	ax, word ptr [bp-0Ah]	;@229B1
	je	@@40	;@229B4
	mov	word ptr [bp-0Ch], 0Fh	;@229B6
@@40:	mov	es, word ptr ds:[83A2h]	;@229BB
	mov	bx, word ptr es:[si+8]	;@229BF
	mov	es, word ptr ds:[65B6h]	;@229C3
	push	word ptr es:[bx+7]	;@229C7
	push	cs	;@229CB
	call	L2218A	;@229CC
	mov	word ptr [bp-4], ax	;@229CF
	mov	es, word ptr ds:[83A2h]	;@229D2
	mov	bx, word ptr es:[si+8]	;@229D6
	mov	es, word ptr ds:[65B6h]	;@229DA
	mov	ax, word ptr es:[bx+7]	;@229DE
	cmp	ax, word ptr [bp-4]	;@229E2
	jne	@@41	;@229E5
	mov	ax, word ptr [bp-0Ch]	;@229E7
	cmp	ax, word ptr [bp-8]	;@229EA
	je	@@42	;@229ED
@@41:	push	word ptr [bp-4]	;@229EF
	push	word ptr [bp-0Ch]	;@229F2
	mov	al, 0	;@229F5
	push	ax	;@229F7
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@229F8
	push	ax	;@229FD
	push	si	;@229FE
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@229FF
	push	ax	;@22A04
	xor	ax, ax	;@22A05
	push	ax	;@22A07
	push	ax	;@22A08
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@22A09
	mov	si, ax	;@22A0E
@@42:	mov	es, word ptr ds:[83A2h]	;@22A10
	mov	bx, word ptr es:[di+8]	;@22A14
	mov	es, word ptr ds:[65B6h]	;@22A18
	push	word ptr es:[bx+7]	;@22A1C
	push	cs	;@22A20
	call	L2218A	;@22A21
	mov	word ptr [bp-2], ax	;@22A24
	mov	es, word ptr ds:[83A2h]	;@22A27
	mov	bx, word ptr es:[di+8]	;@22A2B
	mov	es, word ptr ds:[65B6h]	;@22A2F
	mov	ax, word ptr es:[bx+7]	;@22A33
	cmp	ax, word ptr [bp-2]	;@22A37
	jne	@@43	;@22A3A
	mov	ax, word ptr [bp-0Ch]	;@22A3C
	cmp	ax, word ptr [bp-0Ah]	;@22A3F
	je	@@44	;@22A42
@@43:	push	word ptr [bp-2]	;@22A44
	push	word ptr [bp-0Ch]	;@22A47
	mov	al, 0	;@22A4A
	push	ax	;@22A4C
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@22A4D
	push	ax	;@22A52
	push	di	;@22A53
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@22A54
	push	ax	;@22A59
	xor	ax, ax	;@22A5A
	push	ax	;@22A5C
	push	ax	;@22A5D
	db	9Ah, 2Ah, 0, 0D8h, 1	; lcall 0x1d8, 0x2a	;@22A5E
	mov	di, ax	;@22A63
@@44:	mov	es, word ptr ds:[83A2h]	;@22A65
	mov	bx, word ptr es:[di+8]	;@22A69
	mov	es, word ptr ds:[65B6h]	;@22A6D
	mov	bx, word ptr es:[bx]	;@22A71
	test	byte ptr [bx+9EAh], 14h	;@22A74
	je	@@45	;@22A79
	mov	es, word ptr ds:[83A2h]	;@22A7B
	mov	bx, word ptr es:[di+8]	;@22A7F
	mov	es, word ptr ds:[65B6h]	;@22A83
	mov	bx, word ptr es:[bx+7]	;@22A87
	cmp	word ptr es:[bx], 0Ch	;@22A8B
	jne	@@45	;@22A8F
	jmp	@@49	;@22A91
@@45:	mov	es, word ptr ds:[83A2h]	;@22A94
	mov	bx, word ptr es:[si+8]	;@22A98
	mov	es, word ptr ds:[65B6h]	;@22A9C
	mov	bx, word ptr es:[bx]	;@22AA0
	test	byte ptr [bx+9EAh], 14h	;@22AA3
	je	@@47	;@22AA8
	mov	es, word ptr ds:[83A2h]	;@22AAA
	mov	bx, word ptr es:[si+8]	;@22AAE
	mov	es, word ptr ds:[65B6h]	;@22AB2
	mov	bx, word ptr es:[bx+7]	;@22AB6
	cmp	word ptr es:[bx], 0Ch	;@22ABA
	jne	@@47	;@22ABE
@@46:	mov	es, word ptr ds:[83A2h]	;@22AC0
	push	word ptr es:[si+8]	;@22AC4
	push	di	;@22AC8
	xor	ax, ax	;@22AC9
	push	ax	;@22ACB
	push	cs	;@22ACC
	call	L21E3F	;@22ACD
	mov	di, ax	;@22AD0
	jmp	short @@50	;@22AD2
@@47:	cmp	byte ptr ds:[64BCh], 0	;@22AD4
	je	@@50	;@22AD9
	push	word ptr [bp-4]	;@22ADB
	push	word ptr [bp-2]	;@22ADE
	mov	ax, 1	;@22AE1
	push	ax	;@22AE4
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@22AE5
	mov	ah, 0	;@22AEA
	or	ax, ax	;@22AEC
	jne	@@50	;@22AEE
	push	word ptr [bp-4]	;@22AF0
	push	word ptr [bp-2]	;@22AF3
	mov	al, 1	;@22AF6
	push	ax	;@22AF8
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@22AF9
	or	al, al	;@22AFE
	je	@@48	;@22B00
	jmp	@@46	;@22B02
@@48:	push	word ptr [bp-2]	;@22B04
	push	word ptr [bp-4]	;@22B07
	mov	al, 1	;@22B0A
	push	ax	;@22B0C
	db	9Ah, 0A2h, 0, 38h, 2	; lcall 0x238, 0xa2	;@22B0D
	or	al, al	;@22B12
	je	@@50	;@22B14
@@49:	mov	es, word ptr ds:[83A2h]	;@22B16
	push	word ptr es:[di+8]	;@22B1A
	push	si	;@22B1E
	xor	ax, ax	;@22B1F
	push	ax	;@22B21
	push	cs	;@22B22
	call	L21E3F	;@22B23
	mov	si, ax	;@22B26
@@50:	mov	es, word ptr ds:[83A2h]	;@22B28
	mov	bx, word ptr es:[di+8]	;@22B2C
	mov	es, word ptr ds:[65B6h]	;@22B30
	cmp	word ptr es:[bx+9], 0	;@22B34
	je	@@51	;@22B39
	mov	es, word ptr ds:[83A2h]	;@22B3B
	mov	bx, word ptr es:[si+8]	;@22B3F
	mov	es, word ptr ds:[65B6h]	;@22B43
	cmp	word ptr es:[bx+9], 0	;@22B47
	jne	@@51	;@22B4C
	mov	es, word ptr ds:[83A2h]	;@22B4E
	push	word ptr es:[si+8]	;@22B52
	push	di	;@22B56
	xor	ax, ax	;@22B57
	push	ax	;@22B59
	push	cs	;@22B5A
	call	L21E3F	;@22B5B
	mov	di, ax	;@22B5E
	jmp	short @@52	;@22B60
@@51:	mov	es, word ptr ds:[83A2h]	;@22B62
	mov	bx, word ptr es:[si+8]	;@22B66
	mov	es, word ptr ds:[65B6h]	;@22B6A
	cmp	word ptr es:[bx+9], 0	;@22B6E
	je	@@52	;@22B73
	mov	es, word ptr ds:[83A2h]	;@22B75
	mov	bx, word ptr es:[di+8]	;@22B79
	mov	es, word ptr ds:[65B6h]	;@22B7D
	cmp	word ptr es:[bx+9], 0	;@22B81
	jne	@@52	;@22B86
	mov	es, word ptr ds:[83A2h]	;@22B88
	push	word ptr es:[di+8]	;@22B8C
	push	si	;@22B90
	xor	ax, ax	;@22B91
	push	ax	;@22B93
	push	cs	;@22B94
	call	L21E3F	;@22B95
	mov	si, ax	;@22B98
@@52:	mov	es, word ptr ds:[83A2h]	;@22B9A
	mov	ax, word ptr es:[si+8]	;@22B9E
	mov	bx, word ptr [bp+6]	;@22BA2
	mov	word ptr es:[bx+8], ax	;@22BA5
	mov	word ptr es:[bx+0Ah], di	;@22BA9
	mov	word ptr es:[bx+0Ch], si	;@22BAD
	mov	ax, word ptr [bp+6]	;@22BB1
@@53:	pop	di	;@22BB4
	pop	si	;@22BB5
	mov	sp, bp	;@22BB6
	pop	bp	;@22BB8
	retf	4	;@22BB9
L22BBC:	push	bp	;@22BBC
	mov	bp, sp	;@22BBD
	sub	sp, 14h	;@22BBF
	push	si	;@22BC2
	push	di	;@22BC3
	mov	si, word ptr [bp+6]	;@22BC4
	lea	ax, [bp-14h]	;@22BC7
	push	ss	;@22BCA
	push	ax	;@22BCB
	mov	ax, 659Eh	;@22BCC
	push	ds	;@22BCF
	push	ax	;@22BD0
	mov	cx, 13h	;@22BD1
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@22BD4
	mov	ax, 7AB8h	;@22BD9
	push	ax	;@22BDC
	mov	es, word ptr ds:[83A2h]	;@22BDD
	mov	bx, word ptr es:[si+8]	;@22BE1
	mov	es, word ptr ds:[65B6h]	;@22BE5
	push	word ptr es:[bx+9]	;@22BE9
	db	9Ah, 4Dh, 0, 58h, 3	; lcall 0x358, 0x4d	;@22BED
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@22BF2
	mov	ax, 7	;@22BF7
	push	ax	;@22BFA
	db	9Ah, 25h, 0, 0D0h, 2	; lcall 0x2d0, 0x25	;@22BFB
	mov	di, ax	;@22C00
	mov	ax, 1	;@22C02
	push	ax	;@22C05
	db	9Ah, 34h, 0, 58h, 3	; lcall 0x358, 0x34	;@22C06
	mov	ax, 659Eh	;@22C0B
	push	ds	;@22C0E
	push	ax	;@22C0F
	lea	ax, [bp-14h]	;@22C10
	push	ss	;@22C13
	push	ax	;@22C14
	mov	cx, 13h	;@22C15
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@22C18
	mov	ax, word ptr ds:[659Eh]	;@22C1D
	mov	word ptr ds:[60DEh], ax	;@22C20
	or	di, di	;@22C23
	jne	@@1	;@22C25
	mov	ax, si	;@22C27
	jmp	short @@2	;@22C29
@@1:	mov	ax, 16h	;@22C2B
	push	ax	;@22C2E
	push	di	;@22C2F
	push	si	;@22C30
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@22C31
@@2:	pop	di	;@22C36
	pop	si	;@22C37
	mov	sp, bp	;@22C38
	pop	bp	;@22C3A
	retf	2	;@22C3B
O063	ends

G22C3E	segment byte public 'CODE'
	db	0FBh, 3, 0F3h, 3, 0D3h, 3, 70h, 3, 52h, 3, 39h, 3, 31h, 3, 11h	;@22C3E
	db	3, 0DEh, 2, 25h, 2, 3, 1, 0E7h, 0, 95h, 0, 83h, 0, 2Ch, 0, 10h
	db	0, 0DAh, 5, 0BCh, 5, 0B0h, 5, 62h, 5, 56h, 5, 0D8h, 4, 0CAh, 4
	db	94h, 4, 88h, 4, 7Ch, 4, 3Ah, 4, 11h, 4, 1Bh, 0Ah, 0E1h, 9, 9Ch
	db	9, 94h, 9, 8Ch, 9, 6Bh, 9, 58h, 9, 0FAh, 8, 70h, 0Fh, 5Ch, 0Fh
	db	48h, 0Fh, 0C1h, 0Eh, 0B7h, 0Eh, 0B0h, 0Eh, 6Ch, 0Eh, 62h, 0Eh
	db	5Bh, 0Eh, 9Eh, 0Dh, 8Eh, 0Dh, 94h, 10h, 7Bh, 10h, 69h, 10h, 5Eh
	db	10h, 55h, 10h, 50h, 10h, 37h, 10h, 0, 0, 0, 0, 0, 0
G22C3E	ends

O064	segment para public 'CODE'
	assume	cs:O064
L22CB0:	push	bp	;@22CB0
	mov	bp, sp	;@22CB1
	dec	sp	;@22CB3
	dec	sp	;@22CB4
	push	si	;@22CB5
	push	di	;@22CB6
	jmp	short @@5	;@22CB7
@@1:	mov	bx, word ptr ds:[65B4h]	;@22CB9
	mov	es, word ptr ds:[7A46h]	;@22CBD
	mov	si, word ptr es:[bx+10h]	;@22CC1
	mov	ax, word ptr [bp+6]	;@22CC5
	mov	word ptr es:[bx+10h], ax	;@22CC8
	mov	word ptr [bp-2], 0	;@22CCC
	jmp	short @@4	;@22CD1
@@2:	mov	di, si	;@22CD3
	mov	al, byte ptr ds:[6100h]	;@22CD5
	mov	ah, 0	;@22CD8
	or	ax, ax	;@22CDA
	jne	@@3	;@22CDC
	push	word ptr [bp-2]	;@22CDE
	mov	es, word ptr ds:[65C2h]	;@22CE1
	push	word ptr es:[di+4]	;@22CE5
	db	9Ah, 2Ah, 0, 20h, 3	; lcall 0x320, 0x2a	;@22CE9
	push	ax	;@22CEE
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@22CEF
	mov	word ptr [bp-2], ax	;@22CF4
@@3:	mov	es, word ptr ds:[65C2h]	;@22CF7
	mov	si, word ptr es:[di]	;@22CFB
	push	di	;@22CFE
	db	9Ah, 0F2h, 0, 38h, 2	; lcall 0x238, 0xf2	;@22CFF
@@4:	cmp	si, word ptr [bp+6]	;@22D04
	jne	@@2	;@22D07
	mov	al, byte ptr ds:[6100h]	;@22D09
	mov	ah, 0	;@22D0C
	or	ax, ax	;@22D0E
	jne	@@5	;@22D10
	push	word ptr [bp-2]	;@22D12
	db	9Ah, 93h, 0, 0D0h, 1	; lcall 0x1d0, 0x93	;@22D15
@@5:	mov	bx, word ptr ds:[65B4h]	;@22D1A
	mov	es, word ptr ds:[7A46h]	;@22D1E
	mov	ax, word ptr es:[bx+10h]	;@22D22
	cmp	ax, word ptr [bp+6]	;@22D26
	jne	@@1	;@22D29
	pop	di	;@22D2B
	pop	si	;@22D2C
	mov	sp, bp	;@22D2D
	pop	bp	;@22D2F
	retf	2	;@22D30
IS_DECLARATION_AHEAD:	inc	bp	;@22D33
	push	bp	;@22D34
	mov	bp, sp	;@22D35
	dec	sp	;@22D37
	dec	sp	;@22D38
	cmp	word ptr ds:[60DEh], 31h	;@22D39
	jne	@@2	;@22D3E
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@22D40
	cmp	word ptr ds:[847Ch], 67h	;@22D45
	jne	@@2	;@22D4A
@@1:	mov	al, 0	;@22D4C
	jmp	short @@7	;@22D4E
@@2:	mov	bx, word ptr ds:[60DEh]	;@22D50
	shl	bx, 1	;@22D54
	test	word ptr [bx+7D3h], 1	;@22D56
	jne	@@3	;@22D5C
	cmp	word ptr ds:[60DEh], 42h	;@22D5E
	je	@@3	;@22D63
	cmp	word ptr ds:[60DEh], 43h	;@22D65
	je	@@3	;@22D6A
	cmp	word ptr ds:[60DEh], 68h	;@22D6C
	je	@@3	;@22D71
	cmp	word ptr ds:[60DEh], 44h	;@22D73
	je	@@3	;@22D78
	cmp	word ptr ds:[60DEh], 4Ah	;@22D7A
	je	@@3	;@22D7F
	cmp	word ptr ds:[60DEh], 4Bh	;@22D81
	jne	@@4	;@22D86
@@3:	mov	al, 1	;@22D88
	jmp	short @@7	;@22D8A
@@4:	mov	ax, 2	;@22D8C
	push	ax	;@22D8F
	db	9Ah, 43h, 0, 0A0h, 2	; lcall 0x2a0, 0x43	;@22D90
	mov	ah, 0	;@22D95
	or	ax, ax	;@22D97
	jne	@@5	;@22D99
	jmp	@@1	;@22D9B
@@5:	mov	ax, 2	;@22D9D
	push	ax	;@22DA0
	db	9Ah, 2Ah, 0, 0A0h, 2	; lcall 0x2a0, 0x2a	;@22DA1
	db	9Ah, 25h, 0, 0B0h, 2	; lcall 0x2b0, 0x25	;@22DA6
	mov	byte ptr [bp-1], al	;@22DAB
	cmp	byte ptr [bp-1], 0	;@22DAE
	je	@@6	;@22DB2
	xor	ax, ax	;@22DB4
	push	ax	;@22DB6
	db	9Ah, 2Fh, 0, 0B0h, 2	; lcall 0x2b0, 0x2f	;@22DB7
	mov	byte ptr [bp-1], al	;@22DBC
@@6:	mov	ax, 2	;@22DBF
	push	ax	;@22DC2
	db	9Ah, 34h, 0, 0A0h, 2	; lcall 0x2a0, 0x34	;@22DC3
	mov	al, byte ptr [bp-1]	;@22DC8
@@7:	mov	sp, bp	;@22DCB
	pop	bp	;@22DCD
	dec	bp	;@22DCE
	ret	;@22DCF
CHECK_SWITCH_SELECTOR:	inc	bp	;@22DD0
	push	bp	;@22DD1
	mov	bp, sp	;@22DD2
	push	si	;@22DD4
	mov	si, word ptr [bp+4]	;@22DD5
	or	si, si	;@22DD8
	jne	@@1	;@22DDA
	jmp	short @@3	;@22DDC
@@1:	cmp	byte ptr ds:[64BCh], 0	;@22DDE
	je	@@2	;@22DE3
	push	si	;@22DE5
	db	9Ah, 25h, 0, 60h, 2	; lcall 0x260, 0x25	;@22DE6
	mov	si, ax	;@22DEB
@@2:	push	si	;@22DED
	mov	al, 0	;@22DEE
	push	ax	;@22DF0
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@22DF1
	mov	si, ax	;@22DF6
	mov	es, word ptr ds:[83A2h]	;@22DF8
	mov	bx, word ptr es:[si+8]	;@22DFC
	mov	es, word ptr ds:[65B6h]	;@22E00
	mov	bx, word ptr es:[bx]	;@22E04
	mov	al, byte ptr [bx+9EAh]	;@22E07
	mov	ah, 0	;@22E0B
	test	ax, 1	;@22E0D
	jne	@@3	;@22E10
	mov	ax, 72h	;@22E12
	push	ax	;@22E15
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@22E16
@@3:	mov	ax, si	;@22E1B
	pop	si	;@22E1D
	pop	bp	;@22E1E
	dec	bp	;@22E1F
	ret	2	;@22E20
CHECK_CONDITION_EXPR:	inc	bp	;@22E23
	push	bp	;@22E24
	mov	bp, sp	;@22E25
	push	si	;@22E27
	mov	si, word ptr [bp+4]	;@22E28
	or	si, si	;@22E2B
	jne	@@1	;@22E2D
	jmp	short @@4	;@22E2F
@@1:	push	si	;@22E31
	xor	ax, ax	;@22E32
	push	ax	;@22E34
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@22E35
	mov	si, ax	;@22E3A
	cmp	byte ptr ds:[64BCh], 0	;@22E3C
	je	@@2	;@22E41
	push	si	;@22E43
	db	9Ah, 2Ah, 0, 60h, 2	; lcall 0x260, 0x2a	;@22E44
	mov	si, ax	;@22E49
@@2:	push	si	;@22E4B
	mov	al, 0	;@22E4C
	push	ax	;@22E4E
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@22E4F
	mov	si, ax	;@22E54
	mov	es, word ptr ds:[83A2h]	;@22E56
	mov	bx, word ptr es:[si+8]	;@22E5A
	mov	es, word ptr ds:[65B6h]	;@22E5E
	mov	bx, word ptr es:[bx]	;@22E62
	mov	al, byte ptr [bx+9EAh]	;@22E65
	mov	ah, 0	;@22E69
	test	ax, 7	;@22E6B
	jne	@@3	;@22E6E
	mov	ax, 0FFh	;@22E70
	push	ax	;@22E73
	push	si	;@22E74
	db	9Ah, 0CFh, 0, 0D8h, 2	; lcall 0x2d8, 0xcf	;@22E75
	jmp	short @@5	;@22E7A
@@3:	mov	es, word ptr ds:[83A2h]	;@22E7C
	cmp	word ptr es:[si], 12h	;@22E80
	jne	@@4	;@22E84
	mov	ax, 16Eh	;@22E86
	push	ax	;@22E89
	xor	ax, ax	;@22E8A
	xor	dx, dx	;@22E8C
	push	ax	;@22E8E
	push	dx	;@22E8F
	push	ax	;@22E90
	push	dx	;@22E91
	push	word ptr es:[si+16h]	;@22E92
	push	ax	;@22E96
	db	9Ah, 52h, 0, 88h, 2	; lcall 0x288, 0x52	;@22E97
@@4:	mov	ax, si	;@22E9C
@@5:	pop	si	;@22E9E
	pop	bp	;@22E9F
	dec	bp	;@22EA0
	ret	2	;@22EA1
REVERSE_LIST_TO_COMMA:	inc	bp	;@22EA4
	push	bp	;@22EA5
	mov	bp, sp	;@22EA6
	dec	sp	;@22EA8
	dec	sp	;@22EA9
	push	si	;@22EAA
	push	di	;@22EAB
	push	word ptr [bp+4]	;@22EAC
	db	9Ah, 2Ah, 0, 20h, 3	; lcall 0x320, 0x2a	;@22EAF
	mov	si, ax	;@22EB4
	xor	di, di	;@22EB6
	jmp	short @@2	;@22EB8
@@1:	mov	es, word ptr ds:[83A2h]	;@22EBA
	push	word ptr es:[si+0Ch]	;@22EBE
	push	di	;@22EC2
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@22EC3
	mov	di, ax	;@22EC8
	mov	word ptr [bp-2], si	;@22ECA
	mov	es, word ptr ds:[83A2h]	;@22ECD
	mov	si, word ptr es:[si+0Ah]	;@22ED1
	push	word ptr [bp-2]	;@22ED5
	db	9Ah, 6Bh, 0, 0D8h, 2	; lcall 0x2d8, 0x6b	;@22ED8
@@2:	or	si, si	;@22EDD
	jne	@@1	;@22EDF
	mov	ax, di	;@22EE1
	pop	di	;@22EE3
	pop	si	;@22EE4
	mov	sp, bp	;@22EE5
	pop	bp	;@22EE7
	dec	bp	;@22EE8
	ret	2	;@22EE9
PARSE_INITIALIZER:	inc	bp	;@22EEC
	push	bp	;@22EED
	mov	bp, sp	;@22EEE
	dec	sp	;@22EF0
	dec	sp	;@22EF1
	push	si	;@22EF2
	push	di	;@22EF3
	mov	si, word ptr [bp+4]	;@22EF4
	cmp	word ptr ds:[60DEh], 1	;@22EF7
	jne	@@1	;@22EFC
	mov	ax, 2	;@22EFE
	jmp	@@11	;@22F01
@@1:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@22F04
	cmp	word ptr ds:[60DEh], 5	;@22F09
	je	@@3	;@22F0E
	mov	es, word ptr ds:[65B6h]	;@22F10
	cmp	word ptr es:[si], 11h	;@22F14
	je	@@2	;@22F18
	jmp	@@10	;@22F1A
@@2:	cmp	word ptr ds:[60DEh], 34h	;@22F1D
	je	@@3	;@22F22
	test	byte ptr es:[si+2], 4	;@22F24
	jne	@@3	;@22F29
	jmp	@@10	;@22F2B
@@3:	mov	es, word ptr ds:[65B6h]	;@22F2E
	mov	bx, word ptr es:[si]	;@22F32
	test	byte ptr [bx+9EAh], 7	;@22F35
	je	@@7	;@22F3A
	cmp	word ptr es:[si], 0	;@22F3C
	je	@@7	;@22F40
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@22F42
	mov	ax, 7	;@22F47
	push	ax	;@22F4A
	db	9Ah, 25h, 0, 0D0h, 2	; lcall 0x2d0, 0x25	;@22F4B
	mov	di, ax	;@22F50
	cmp	word ptr ds:[60DEh], 6	;@22F52
	jne	@@4	;@22F57
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@22F59
	jmp	@@12	;@22F5E
@@4:	cmp	word ptr ds:[60DEh], 8	;@22F61
	jne	@@5	;@22F66
	mov	ax, 46h	;@22F68
	jmp	short @@6	;@22F6B
@@5:	mov	ax, 0E6h	;@22F6D
@@6:	push	ax	;@22F70
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@22F71
	jmp	short @@12	;@22F76
@@7:	mov	es, word ptr ds:[65B6h]	;@22F78
	test	byte ptr es:[si+2], 4	;@22F7C
	jne	@@8	;@22F81
	cmp	word ptr ds:[64B0h], 0	;@22F83
	jbe	@@9	;@22F88
@@8:	mov	word ptr ds:[6146h], 0	;@22F8A
	push	word ptr [bp+6]	;@22F90
	push	si	;@22F93
	db	9Ah, 34h, 0, 0E0h, 2	; lcall 0x2e0, 0x34	;@22F94
	push	word ptr ds:[6146h]	;@22F99
	call	REVERSE_LIST_TO_COMMA	;@22F9D
	jmp	short @@13	;@22FA0
@@9:	push	si	;@22FA2
	mov	al, 1	;@22FA3
	push	ax	;@22FA5
	db	9Ah, 34h, 0, 0D8h, 2	; lcall 0x2d8, 0x34	;@22FA6
	mov	word ptr [bp-2], ax	;@22FAB
	mov	word ptr ds:[6146h], 0	;@22FAE
	push	word ptr [bp-2]	;@22FB4
	push	si	;@22FB7
	db	9Ah, 34h, 0, 0E0h, 2	; lcall 0x2e0, 0x34	;@22FB8
	mov	ax, 5	;@22FBD
	push	ax	;@22FC0
	push	word ptr [bp+6]	;@22FC1
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@22FC4
	push	ax	;@22FC9
	push	word ptr [bp-2]	;@22FCA
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@22FCD
	push	ax	;@22FD2
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@22FD3
	mov	di, ax	;@22FD8
	push	word ptr ds:[6146h]	;@22FDA
	call	REVERSE_LIST_TO_COMMA	;@22FDE
	push	ax	;@22FE1
	push	di	;@22FE2
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@22FE3
	jmp	short @@13	;@22FE8
@@10:	mov	ax, 8	;@22FEA
@@11:	push	ax	;@22FED
	db	9Ah, 25h, 0, 0D0h, 2	; lcall 0x2d0, 0x25	;@22FEE
	mov	di, ax	;@22FF3
@@12:	mov	ax, 5	;@22FF5
	push	ax	;@22FF8
	push	word ptr [bp+6]	;@22FF9
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@22FFC
	push	ax	;@23001
	push	di	;@23002
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@23003
@@13:	pop	di	;@23008
	pop	si	;@23009
	mov	sp, bp	;@2300A
	pop	bp	;@2300C
	dec	bp	;@2300D
	ret	4	;@2300E
GUARD_STATIC_LOCAL_INIT:	inc	bp	;@23011
	push	bp	;@23012
	mov	bp, sp	;@23013
	sub	sp, 6	;@23015
	push	si	;@23018
	push	di	;@23019
	push	word ptr ds:[6146h]	;@2301A
	call	REVERSE_LIST_TO_COMMA	;@2301E
	mov	si, ax	;@23021
	push	word ptr ds:[60E4h]	;@23023
	mov	al, 1	;@23027
	push	ax	;@23029
	db	9Ah, 34h, 0, 0D8h, 2	; lcall 0x2d8, 0x34	;@2302A
	mov	word ptr [bp-2], ax	;@2302F
	push	word ptr [bp-2]	;@23032
	db	9Ah, 89h, 0, 0D0h, 1	; lcall 0x1d0, 0x89	;@23035
	mov	word ptr [bp-6], ax	;@2303A
	push	word ptr ds:[60E4h]	;@2303D
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@23041
	push	ax	;@23046
	db	9Ah, 4Dh, 0, 0D0h, 1	; lcall 0x1d0, 0x4d	;@23047
	push	word ptr [bp-6]	;@2304C
	db	9Ah, 25h, 0, 0D0h, 1	; lcall 0x1d0, 0x25	;@2304F
	mov	al, 1	;@23054
	push	ax	;@23056
	db	9Ah, 0D4h, 0, 28h, 3	; lcall 0x328, 0xd4	;@23057
	mov	ax, 2Dh	;@2305C
	push	ax	;@2305F
	push	word ptr [bp-2]	;@23060
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@23063
	push	ax	;@23068
	db	9Ah, 2Fh, 0, 0D8h, 2	; lcall 0x2d8, 0x2f	;@23069
	push	ax	;@2306E
	push	si	;@2306F
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@23070
	mov	si, ax	;@23075
	mov	ax, 6Bh	;@23077
	push	ax	;@2307A
	push	word ptr [bp-2]	;@2307B
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2307E
	push	ax	;@23083
	push	word ptr ds:[64BAh]	;@23084
	xor	ax, ax	;@23088
	xor	dx, dx	;@2308A
	push	ax	;@2308C
	push	dx	;@2308D
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@2308E
	push	ax	;@23093
	push	si	;@23094
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@23095
	mov	si, ax	;@2309A
	mov	al, byte ptr ds:[65CAh]	;@2309C
	mov	ah, 0	;@2309F
	or	ax, ax	;@230A1
	jne	@@1	;@230A3
	jmp	@@3	;@230A5
@@1:	push	word ptr [bp+6]	;@230A8
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@230AB
	push	ax	;@230B0
	push	word ptr [bp+4]	;@230B1
	xor	ax, ax	;@230B4
	push	ax	;@230B6
	mov	ax, 2	;@230B7
	push	ax	;@230BA
	db	9Ah, 57h, 0, 38h, 2	; lcall 0x238, 0x57	;@230BB
	mov	word ptr [bp-4], ax	;@230C0
	cmp	word ptr [bp-4], 0	;@230C3
	jne	@@2	;@230C7
	jmp	short @@3	;@230C9
@@2:	mov	ax, 6Bh	;@230CB
	push	ax	;@230CE
	push	word ptr [bp-2]	;@230CF
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@230D2
	push	ax	;@230D7
	push	word ptr [bp-4]	;@230D8
	push	word ptr ds:[64BAh]	;@230DB
	xor	ax, ax	;@230DF
	xor	dx, dx	;@230E1
	push	ax	;@230E3
	push	dx	;@230E4
	db	9Ah, 0C5h, 0, 0D8h, 2	; lcall 0x2d8, 0xc5	;@230E5
	push	ax	;@230EA
	db	9Ah, 39h, 0, 0D8h, 2	; lcall 0x2d8, 0x39	;@230EB
	mov	word ptr [bp-4], ax	;@230F0
	inc	word ptr ds:[66A6h]	;@230F3
	db	9Ah, 0E8h, 0, 38h, 2	; lcall 0x238, 0xe8	;@230F7
	mov	di, ax	;@230FC
	mov	es, word ptr ds:[65C2h]	;@230FE
	mov	ax, word ptr ds:[65E6h]	;@23102
	mov	word ptr es:[di], ax	;@23105
	mov	ax, word ptr ds:[66A6h]	;@23108
	mov	word ptr es:[di+2], ax	;@2310B
	push	word ptr [bp-4]	;@2310F
	push	word ptr ds:[64BAh]	;@23112
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@23116
	push	ax	;@2311B
	mov	al, 1	;@2311C
	push	ax	;@2311E
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@2311F
	mov	word ptr [bp-4], ax	;@23124
	push	word ptr [bp-4]	;@23127
	db	9Ah, 2Fh, 0, 20h, 3	; lcall 0x320, 0x2f	;@2312A
	mov	es, word ptr ds:[65C2h]	;@2312F
	mov	word ptr es:[di+4], ax	;@23133
	mov	word ptr ds:[65E6h], di	;@23137
@@3:	mov	ax, si	;@2313B
	pop	di	;@2313D
	pop	si	;@2313E
	mov	sp, bp	;@2313F
	pop	bp	;@23141
	dec	bp	;@23142
	ret	4	;@23143
L23146:	push	bp	;@23146
	mov	bp, sp	;@23147
	sub	sp, 2Eh	;@23149
	push	si	;@2314C
	push	di	;@2314D
	mov	byte ptr [bp-14h], 0	;@2314E
	mov	word ptr [bp-2], 0	;@23152
	mov	bx, word ptr ds:[65B4h]	;@23157
	mov	es, word ptr ds:[7A46h]	;@2315B
	mov	ax, word ptr es:[bx+2]	;@2315F
	cmp	ax, word ptr ds:[6126h]	;@23163
	je	@@2	;@23167
	mov	al, 0	;@23169
	push	ax	;@2316B
	db	9Ah, 52h, 0, 28h, 3	; lcall 0x328, 0x52	;@2316C
	cmp	byte ptr [bp+6], 0	;@23171
	je	@@1	;@23175
	mov	es, word ptr ds:[7A46h]	;@23177
	mov	bx, word ptr ds:[65B4h]	;@2317B
	mov	bx, word ptr es:[bx]	;@2317F
	mov	ax, word ptr es:[bx+8]	;@23182
	mov	bx, word ptr ds:[65B4h]	;@23186
	mov	word ptr es:[bx+8], ax	;@2318A
	jmp	short @@2	;@2318E
@@1:	db	9Ah, 43h, 0, 0D0h, 1	; lcall 0x1d0, 0x43	;@23190
@@2:	mov	ax, word ptr ds:[65A1h]	;@23195
	mov	word ptr [bp-2Ch], ax	;@23198
	mov	ax, word ptr ds:[65A3h]	;@2319B
	mov	word ptr [bp-2Ah], ax	;@2319E
	mov	ax, word ptr ds:[65A5h]	;@231A1
	mov	word ptr [bp-28h], ax	;@231A4
	mov	byte ptr [bp-17h], 0	;@231A7
	mov	ax, word ptr ds:[60E4h]	;@231AB
	mov	word ptr [bp-6], ax	;@231AE
	xor	ax, ax	;@231B1
	push	ax	;@231B3
	push	ss	;@231B4
	lea	ax, [bp-4]	;@231B5
	push	ax	;@231B8
	push	ss	;@231B9
	lea	ax, [bp-25h]	;@231BA
	push	ax	;@231BD
	push	ss	;@231BE
	lea	ax, [bp-26h]	;@231BF
	push	ax	;@231C2
	push	ss	;@231C3
	lea	ax, [bp-6]	;@231C4
	push	ax	;@231C7
	push	ss	;@231C8
	lea	ax, [bp-1Ch]	;@231C9
	push	ax	;@231CC
	push	ss	;@231CD
	lea	ax, [bp-18h]	;@231CE
	push	ax	;@231D1
	db	9Ah, 34h, 0, 40h, 2	; lcall 0x240, 0x34	;@231D2
	cmp	word ptr ds:[64CAh], 0	;@231D7
	db	74h, 28h	; je @@3	;@231DC
	cmp	word ptr [bp-4], 35h	;@231DE
	db	75h, 22h	; jne @@3	;@231E2
	mov	ax, 159h	;@231E4
	push	ax	;@231E7
	push	ds	;@231E8
	mov	ax, 746h	;@231E9
	push	ax	;@231EC
	xor	ax, ax	;@231ED
	xor	dx, dx	;@231EF
	push	ax	;@231F1
	push	dx	;@231F2
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@231F3
	mov	bx, word ptr ds:[60F8h]	;@231F8
	mov	es, word ptr ds:[662Ch]	;@231FC
	db	26h, 81h, 67h, 0Ah, 0FBh, 0FFh	; and word ptr es:[bx+0Ah], 0FFFBh	;@23200
@@3:	db	80h, 7Eh, 0DBh, 0	; cmp byte ptr [bp-25h], 0	;@23206
	jne	@@4	;@2320A
	cmp	byte ptr [bp-26h], 0	;@2320C
	jne	@@4	;@23210
	cmp	word ptr [bp-4], 39h	;@23212
	je	@@8	;@23216
	cmp	word ptr [bp-4], 36h	;@23218
	je	@@8	;@2321C
	cmp	word ptr [bp-4], 38h	;@2321E
	je	@@8	;@23222
	cmp	word ptr [bp-4], 35h	;@23224
	je	@@8	;@23228
	cmp	word ptr [bp-4], 37h	;@2322A
	je	@@8	;@2322E
	cmp	word ptr [bp-4], 82h	;@23230
	je	@@8	;@23235
@@4:	mov	ax, 102h	;@23237
	push	ax	;@2323A
	cmp	byte ptr [bp-25h], 0	;@2323B
	je	@@5	;@2323F
	mov	dx, ds	;@23241
	mov	ax, 757h	;@23243
	jmp	short @@7	;@23246
@@5:	cmp	byte ptr [bp-26h], 0	;@23248
	je	@@6	;@2324C
	mov	dx, ds	;@2324E
	mov	ax, 75Eh	;@23250
	jmp	short @@7	;@23253
@@6:	mov	bx, word ptr [bp-4]	;@23255
	shl	bx, 1	;@23258
	push	word ptr [bx+639Eh]	;@2325A
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@2325E
@@7:	push	dx	;@23263
	push	ax	;@23264
	xor	ax, ax	;@23265
	xor	dx, dx	;@23267
	push	ax	;@23269
	push	dx	;@2326A
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@2326B
@@8:	cmp	word ptr [bp-4], 82h	;@23270
	jne	@@9	;@23275
	mov	si, 39h	;@23277
	jmp	short @@10	;@2327A
@@9:	mov	si, word ptr [bp-4]	;@2327C
@@10:	mov	bx, word ptr ds:[60DEh]	;@2327F
	shl	bx, 1	;@23283
	test	word ptr [bx+7D3h], 10h	;@23285
	je	@@11	;@2328B
	jmp	@@73	;@2328D
@@11:	mov	es, word ptr ds:[65B6h]	;@23290
	mov	bx, word ptr [bp-6]	;@23294
	cmp	word ptr es:[bx], 15h	;@23297
	jne	@@12	;@2329B
	jmp	@@73	;@2329D
@@12:	cmp	byte ptr ds:[64BCh], 0	;@232A0
	jne	@@13	;@232A5
	jmp	@@24	;@232A7
@@13:	cmp	word ptr es:[bx], 14h	;@232AA
	je	@@14	;@232AE
	jmp	@@19	;@232B0
@@14:	mov	bx, word ptr es:[bx+5]	;@232B3
	mov	es, word ptr ds:[615Ah]	;@232B7
	mov	bx, word ptr es:[bx+6]	;@232BB
	mov	es, word ptr ds:[662Ch]	;@232BF
	cmp	word ptr es:[bx+2], 0	;@232C3
	jne	@@19	;@232C8
	mov	bx, word ptr [bp-6]	;@232CA
	mov	es, word ptr ds:[65B6h]	;@232CD
	mov	bx, word ptr es:[bx+5]	;@232D1
	mov	es, word ptr ds:[615Ah]	;@232D5
	mov	ax, word ptr es:[bx+2]	;@232D9
	mov	word ptr [bp-2Eh], ax	;@232DD
	push	word ptr [bp-6]	;@232E0
	db	9Ah, 0C0h, 0, 0D8h, 2	; lcall 0x2d8, 0xc0	;@232E3
	mov	word ptr [bp-12h], ax	;@232E8
	jmp	short @@18	;@232EB
@@15:	mov	bx, word ptr [bp-2Eh]	;@232ED
	mov	es, word ptr ds:[7AC0h]	;@232F0
	test	byte ptr es:[bx+4], 3	;@232F4
	jne	@@16	;@232F9
	push	word ptr [bp-2Eh]	;@232FB
	push	word ptr [bp-12h]	;@232FE
	db	9Ah, 0ACh, 0, 28h, 3	; lcall 0x328, 0xac	;@23301
	jmp	short @@17	;@23306
@@16:	mov	ax, 112h	;@23308
	push	ax	;@2330B
	mov	bx, word ptr [bp-2Eh]	;@2330C
	mov	es, word ptr ds:[7AC0h]	;@2330F
	push	word ptr es:[bx+2]	;@23313
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@23317
@@17:	mov	es, word ptr ds:[7AC0h]	;@2331C
	mov	bx, word ptr [bp-2Eh]	;@23320
	mov	ax, word ptr es:[bx]	;@23323
	mov	word ptr [bp-2Eh], ax	;@23326
@@18:	cmp	word ptr [bp-2Eh], 0	;@23329
	jne	@@15	;@2332D
	jmp	@@73	;@2332F
@@19:	mov	es, word ptr ds:[65B6h]	;@23332
	mov	bx, word ptr [bp-6]	;@23336
	mov	bx, word ptr es:[bx]	;@23339
	test	byte ptr [bx+9EAh], 40h	;@2333C
	je	@@23	;@23341
	mov	bx, word ptr [bp-6]	;@23343
	mov	bx, word ptr es:[bx+5]	;@23346
	mov	es, word ptr ds:[615Ah]	;@2334A
	mov	bx, word ptr es:[bx+6]	;@2334E
	mov	es, word ptr ds:[662Ch]	;@23352
	cmp	word ptr es:[bx+2], 0	;@23356
	jne	@@21	;@2335B
@@20:	mov	ax, 0B3h	;@2335D
	push	ax	;@23360
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@23361
	jmp	@@73	;@23366
@@21:	cmp	word ptr [bp-4], 36h	;@23369
	je	@@22	;@2336D
	cmp	word ptr [bp-4], 35h	;@2336F
	je	@@22	;@23373
	jmp	@@73	;@23375
@@22:	mov	ax, 102h	;@23378
	push	ax	;@2337B
	mov	bx, word ptr [bp-4]	;@2337C
	shl	bx, 1	;@2337F
	push	word ptr [bx+639Eh]	;@23381
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@23385
	push	dx	;@2338A
	push	ax	;@2338B
	xor	ax, ax	;@2338C
	xor	dx, dx	;@2338E
	push	ax	;@23390
	push	dx	;@23391
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@23392
	jmp	@@73	;@23397
@@23:	mov	ax, 0B3h	;@2339A
	push	ax	;@2339D
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2339E
	jmp	@@73	;@233A3
@@24:	mov	es, word ptr ds:[65B6h]	;@233A6
	mov	bx, word ptr [bp-6]	;@233AA
	mov	bx, word ptr es:[bx]	;@233AD
	test	byte ptr [bx+9EAh], 40h	;@233B0
	je	@@26	;@233B5
	mov	bx, word ptr [bp-6]	;@233B7
	mov	bx, word ptr es:[bx+5]	;@233BA
	mov	es, word ptr ds:[615Ah]	;@233BE
	mov	bx, word ptr es:[bx+6]	;@233C2
	mov	es, word ptr ds:[662Ch]	;@233C6
	cmp	word ptr es:[bx+2], 0	;@233CA
	je	@@25	;@233CF
	jmp	@@73	;@233D1
@@25:	mov	ax, 160h	;@233D4
	push	ax	;@233D7
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@233D8
	jmp	@@73	;@233DD
@@26:	jmp	@@20	;@233E0
@@27:	lea	ax, [bp-20h]	;@233E3
	push	ss	;@233E6
	push	ax	;@233E7
	lea	ax, [bp-1Ch]	;@233E8
	push	ss	;@233EB
	push	ax	;@233EC
	mov	cx, 3	;@233ED
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@233F0
	push	word ptr [bp-6]	;@233F5
	xor	ax, ax	;@233F8
	push	ax	;@233FA
	push	ss	;@233FB
	lea	ax, [bp-0Ah]	;@233FC
	push	ax	;@233FF
	push	ss	;@23400
	lea	ax, [bp-0Ch]	;@23401
	push	ax	;@23404
	push	ss	;@23405
	lea	ax, [bp-0Eh]	;@23406
	push	ax	;@23409
	push	ss	;@2340A
	lea	ax, [bp-10h]	;@2340B
	push	ax	;@2340E
	push	ss	;@2340F
	lea	ax, [bp-20h]	;@23410
	push	ax	;@23413
	push	ss	;@23414
	lea	ax, [bp-24h]	;@23415
	push	ax	;@23418
	db	9Ah, 3Eh, 0, 40h, 2	; lcall 0x240, 0x3e	;@23419
	cmp	word ptr [bp-0Ch], 0	;@2341E
	jne	@@28	;@23422
	jmp	@@70	;@23424
@@28:	cmp	word ptr [bp-10h], 0	;@23427
	je	@@29	;@2342B
	mov	ax, 0FDh	;@2342D
	push	ax	;@23430
	push	word ptr [bp-0Ch]	;@23431
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@23434
@@29:	cmp	word ptr [bp-4], 37h	;@23439
	jne	@@31	;@2343D
	cmp	word ptr [bp-0Eh], 0	;@2343F
	je	@@30	;@23443
	jmp	@@70	;@23445
@@30:	push	word ptr [bp-0Ah]	;@23448
	lea	ax, [bp-20h]	;@2344B
	mov	dx, ss	;@2344E
	mov	cx, 4	;@23450
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@23453
	push	word ptr [bp-0Ch]	;@23458
	db	9Ah, 3Eh, 0, 0C0h, 1	; lcall 0x1c0, 0x3e	;@2345B
	jmp	@@71	;@23460
@@31:	mov	es, word ptr ds:[65B6h]	;@23463
	mov	bx, word ptr [bp-0Ah]	;@23467
	cmp	word ptr es:[bx], 12h	;@2346A
	jne	@@34	;@2346E
	test	byte ptr es:[bx+2], 40h	;@23470
	je	@@32	;@23475
	mov	ax, 86h	;@23477
	push	ax	;@2347A
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2347B
@@32:	cmp	word ptr [bp-4], 35h	;@23480
	jne	@@33	;@23484
	mov	ax, 102h	;@23486
	push	ax	;@23489
	push	word ptr ds:[6408h]	;@2348A
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@2348E
@@33:	push	word ptr [bp-0Ah]	;@23493
	push	word ptr [bp-0Ch]	;@23496
	push	word ptr [bp-0Eh]	;@23499
	push	word ptr [bp-4]	;@2349C
	push	ss	;@2349F
	lea	ax, [bp-12h]	;@234A0
	push	ax	;@234A3
	push	ss	;@234A4
	lea	ax, [bp-7]	;@234A5
	push	ax	;@234A8
	db	9Ah, 25h, 0, 0C0h, 1	; lcall 0x1c0, 0x25	;@234A9
	mov	al, 1	;@234AE
	push	ax	;@234B0
	db	9Ah, 0D4h, 0, 28h, 3	; lcall 0x328, 0xd4	;@234B1
	jmp	@@71	;@234B6
@@34:	cmp	word ptr [bp-0Eh], 0	;@234B9
	je	@@35	;@234BD
	jmp	@@70	;@234BF
@@35:	cmp	byte ptr ds:[64BCh], 0	;@234C2
	je	@@36	;@234C7
	mov	bx, word ptr [bp-0Ah]	;@234C9
	mov	es, word ptr ds:[65B6h]	;@234CC
	test	byte ptr es:[bx+2], 1	;@234D0
	je	@@36	;@234D5
	mov	bx, word ptr es:[bx]	;@234D7
	test	byte ptr [bx+9EAh], 3	;@234DA
	je	@@36	;@234DF
	cmp	si, 39h	;@234E1
	jne	@@36	;@234E4
	mov	si, 35h	;@234E6
@@36:	cmp	word ptr [bp-4], 36h	;@234E9
	je	@@37	;@234ED
	mov	bx, word ptr [bp-0Ah]	;@234EF
	mov	es, word ptr ds:[65B6h]	;@234F2
	test	byte ptr es:[bx+2], 4	;@234F6
	je	@@37	;@234FB
	mov	ax, 1	;@234FD
	jmp	short @@38	;@23500
@@37:	xor	ax, ax	;@23502
@@38:	mov	byte ptr [bp-13h], al	;@23504
	cmp	word ptr ds:[60DEh], 0Bh	;@23507
	je	@@39	;@2350C
	cmp	word ptr ds:[60DEh], 1	;@2350E
	je	@@39	;@23513
	cmp	byte ptr [bp-13h], 0	;@23515
	je	@@40	;@23519
@@39:	mov	ax, 1	;@2351B
	jmp	short @@41	;@2351E
@@40:	xor	ax, ax	;@23520
@@41:	mov	byte ptr [bp-16h], al	;@23522
	mov	ax, word ptr ds:[65A1h]	;@23525
	mov	word ptr [bp-2Ch], ax	;@23528
	mov	ax, word ptr ds:[65A3h]	;@2352B
	mov	word ptr [bp-2Ah], ax	;@2352E
	mov	ax, word ptr ds:[65A5h]	;@23531
	mov	word ptr [bp-28h], ax	;@23534
	cmp	si, 36h	;@23537
	je	@@42	;@2353A
	cmp	si, 35h	;@2353C
	je	@@42	;@2353F
	mov	ax, 1	;@23541
	jmp	short @@43	;@23544
@@42:	xor	ax, ax	;@23546
@@43:	mov	byte ptr [bp-15h], al	;@23548
	cmp	byte ptr [bp-17h], 0	;@2354B
	jne	@@44	;@2354F
	cmp	byte ptr [bp-16h], 0	;@23551
	je	@@45	;@23555
@@44:	mov	ax, 1	;@23557
	jmp	short @@46	;@2355A
@@45:	xor	ax, ax	;@2355C
@@46:	mov	byte ptr [bp-17h], al	;@2355E
	cmp	byte ptr [bp-13h], 0	;@23561
	je	@@49	;@23565
	mov	es, word ptr ds:[65B6h]	;@23567
	mov	bx, word ptr [bp-0Ah]	;@2356B
	mov	bx, word ptr es:[bx]	;@2356E
	test	byte ptr [bx+9EAh], 40h	;@23571
	jne	@@47	;@23576
	cmp	word ptr ds:[60DEh], 0Bh	;@23578
	je	@@49	;@2357D
@@47:	push	word ptr [bp-0Ah]	;@2357F
	push	word ptr [bp-0Ch]	;@23582
	push	si	;@23585
	mov	al, 1	;@23586
	push	ax	;@23588
	lea	ax, [bp-20h]	;@23589
	mov	dx, ss	;@2358C
	mov	cx, 4	;@2358E
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@23591
	db	9Ah, 20h, 0, 0C0h, 1	; lcall 0x1c0, 0x20	;@23596
	mov	word ptr [bp-12h], ax	;@2359B
	cmp	byte ptr [bp-15h], 0	;@2359E
	jne	@@48	;@235A2
	jmp	@@53	;@235A4
@@48:	push	word ptr [bp-12h]	;@235A7
	push	word ptr [bp-0Ah]	;@235AA
	db	9Ah, 2Ah, 0, 0A8h, 2	; lcall 0x2a8, 0x2a	;@235AD
	mov	di, ax	;@235B2
	jmp	@@53	;@235B4
@@49:	push	word ptr [bp-0Ah]	;@235B7
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@235BA
	or	ax, dx	;@235BF
	jne	@@50	;@235C1
	mov	es, word ptr ds:[65B6h]	;@235C3
	mov	bx, word ptr [bp-0Ah]	;@235C7
	cmp	word ptr es:[bx], 11h	;@235CA
	jne	@@50	;@235CE
	mov	ax, 1	;@235D0
	jmp	short @@51	;@235D3
@@50:	xor	ax, ax	;@235D5
@@51:	mov	byte ptr [bp-14h], al	;@235D7
	push	word ptr [bp-0Ah]	;@235DA
	push	word ptr [bp-0Ch]	;@235DD
	push	si	;@235E0
	mov	al, byte ptr [bp-16h]	;@235E1
	push	ax	;@235E4
	lea	ax, [bp-20h]	;@235E5
	mov	dx, ss	;@235E8
	mov	cx, 4	;@235EA
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@235ED
	db	9Ah, 20h, 0, 0C0h, 1	; lcall 0x1c0, 0x20	;@235F2
	mov	word ptr [bp-12h], ax	;@235F7
	cmp	byte ptr [bp-16h], 0	;@235FA
	je	@@52	;@235FE
	cmp	byte ptr [bp-15h], 0	;@23600
	je	@@52	;@23604
	push	word ptr [bp-12h]	;@23606
	push	word ptr [bp-0Ah]	;@23609
	call	PARSE_INITIALIZER	;@2360C
	mov	di, ax	;@2360F
@@52:	cmp	byte ptr [bp-15h], 0	;@23611
	je	@@53	;@23615
	cmp	byte ptr [bp-14h], 0	;@23617
	je	@@53	;@2361B
	push	word ptr [bp-0Ah]	;@2361D
	push	word ptr [bp-0Ch]	;@23620
	push	si	;@23623
	mov	al, byte ptr [bp-16h]	;@23624
	push	ax	;@23627
	lea	ax, [bp-20h]	;@23628
	mov	dx, ss	;@2362B
	mov	cx, 4	;@2362D
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@23630
	db	9Ah, 20h, 0, 0C0h, 1	; lcall 0x1c0, 0x20	;@23635
	mov	word ptr [bp-12h], ax	;@2363A
@@53:	cmp	si, 36h	;@2363D
	je	@@54	;@23640
	cmp	si, 35h	;@23642
	je	@@54	;@23645
	jmp	@@67	;@23647
@@54:	cmp	byte ptr [bp-16h], 0	;@2364A
	jne	@@57	;@2364E
	cmp	byte ptr ds:[64BCh], 0	;@23650
	jne	@@55	;@23655
	jmp	@@64	;@23657
@@55:	cmp	si, 35h	;@2365A
	je	@@56	;@2365D
	jmp	@@64	;@2365F
@@56:	mov	bx, word ptr [bp-0Ah]	;@23662
	mov	es, word ptr ds:[65B6h]	;@23665
	test	byte ptr es:[bx+2], 8	;@23669
	jne	@@57	;@2366E
	jmp	@@64	;@23670
@@57:	cmp	si, 36h	;@23673
	jne	@@58	;@23676
	mov	ax, 87h	;@23678
	push	ax	;@2367B
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2367C
@@58:	mov	word ptr ds:[6146h], 0	;@23681
	cmp	byte ptr [bp-16h], 0	;@23687
	je	@@59	;@2368B
	mov	al, byte ptr [bp-13h]	;@2368D
	push	ax	;@23690
	push	word ptr [bp-0Ah]	;@23691
	push	word ptr [bp-12h]	;@23694
	db	9Ah, 34h, 0, 0C0h, 1	; lcall 0x1c0, 0x34	;@23697
@@59:	cmp	byte ptr [bp-14h], 0	;@2369C
	je	@@60	;@236A0
	push	word ptr [bp-0Ah]	;@236A2
	push	word ptr [bp-0Ch]	;@236A5
	push	si	;@236A8
	mov	al, byte ptr [bp-16h]	;@236A9
	push	ax	;@236AC
	lea	ax, [bp-20h]	;@236AD
	mov	dx, ss	;@236B0
	mov	cx, 4	;@236B2
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@236B5
	db	9Ah, 20h, 0, 0C0h, 1	; lcall 0x1c0, 0x20	;@236BA
	mov	word ptr [bp-12h], ax	;@236BF
@@60:	mov	bx, word ptr [bp-12h]	;@236C2
	mov	es, word ptr ds:[662Ch]	;@236C5
	mov	al, byte ptr es:[bx+7]	;@236C9
	mov	ah, 0	;@236CD
	sar	ax, 1	;@236CF
	sar	ax, 1	;@236D1
	sar	ax, 1	;@236D3
	cmp	ax, 5	;@236D5
	jne	@@62	;@236D8
	push	word ptr ds:[6146h]	;@236DA
	call	REVERSE_LIST_TO_COMMA	;@236DE
	mov	di, ax	;@236E1
	mov	al, byte ptr [bp+6]	;@236E3
	mov	ah, 0	;@236E6
	or	ax, ax	;@236E8
	jne	@@61	;@236EA
	push	di	;@236EC
	push	word ptr ds:[64BAh]	;@236ED
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@236F1
	push	ax	;@236F6
	mov	al, 1	;@236F7
	push	ax	;@236F9
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@236FA
	mov	di, ax	;@236FF
	push	di	;@23701
	lea	ax, [bp-2Ch]	;@23702
	mov	dx, ss	;@23705
	mov	cx, 6	;@23707
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@2370A
	db	9Ah, 2Ah, 0, 0D0h, 1	; lcall 0x1d0, 0x2a	;@2370F
	mov	bx, word ptr [bp-12h]	;@23714
	mov	es, word ptr ds:[662Ch]	;@23717
	and	byte ptr es:[bx+6], 0FBh	;@2371B
	jmp	@@71	;@23720
@@61:	push	word ptr [bp-2]	;@23723
	push	di	;@23726
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@23727
	mov	word ptr [bp-2], ax	;@2372C
	jmp	@@71	;@2372F
@@62:	cmp	word ptr ds:[6146h], 0	;@23732
	jne	@@63	;@23737
	mov	bx, word ptr [bp-0Ah]	;@23739
	mov	es, word ptr ds:[65B6h]	;@2373C
	test	byte ptr es:[bx+2], 8	;@23740
	jne	@@63	;@23745
	jmp	@@71	;@23747
@@63:	push	word ptr [bp-12h]	;@2374A
	push	word ptr [bp-0Ah]	;@2374D
	call	GUARD_STATIC_LOCAL_INIT	;@23750
	mov	di, ax	;@23753
	push	di	;@23755
	push	word ptr ds:[64BAh]	;@23756
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@2375A
	push	ax	;@2375F
	mov	al, 1	;@23760
	push	ax	;@23762
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@23763
	mov	di, ax	;@23768
	push	di	;@2376A
	lea	ax, [bp-2Ch]	;@2376B
	mov	dx, ss	;@2376E
	mov	cx, 6	;@23770
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@23773
	db	9Ah, 2Ah, 0, 0D0h, 1	; lcall 0x1d0, 0x2a	;@23778
	jmp	@@71	;@2377D
@@64:	cmp	si, 35h	;@23780
	jne	@@65	;@23783
	cmp	byte ptr ds:[64BCh], 0	;@23785
	je	@@65	;@2378A
	push	word ptr [bp-12h]	;@2378C
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@2378F
	push	ax	;@23794
	push	word ptr [bp-0Ah]	;@23795
	push	word ptr ds:[65E6h]	;@23798
	db	9Ah, 84h, 0, 38h, 2	; lcall 0x238, 0x84	;@2379C
	mov	word ptr ds:[65E6h], ax	;@237A1
	jmp	@@71	;@237A4
@@65:	cmp	si, 36h	;@237A7
	je	@@66	;@237AA
	jmp	@@71	;@237AC
@@66:	mov	al, 1	;@237AF
	push	ax	;@237B1
	db	9Ah, 0D4h, 0, 28h, 3	; lcall 0x328, 0xd4	;@237B2
	jmp	@@71	;@237B7
@@67:	cmp	byte ptr [bp-16h], 0	;@237BA
	je	@@69	;@237BE
	mov	al, byte ptr [bp+6]	;@237C0
	mov	ah, 0	;@237C3
	or	ax, ax	;@237C5
	jne	@@68	;@237C7
	push	di	;@237C9
	push	word ptr ds:[64BAh]	;@237CA
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@237CE
	push	ax	;@237D3
	mov	al, 1	;@237D4
	push	ax	;@237D6
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@237D7
	mov	di, ax	;@237DC
	push	di	;@237DE
	lea	ax, [bp-2Ch]	;@237DF
	mov	dx, ss	;@237E2
	mov	cx, 6	;@237E4
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@237E7
	db	9Ah, 2Ah, 0, 0D0h, 1	; lcall 0x1d0, 0x2a	;@237EC
	mov	bx, word ptr [bp-12h]	;@237F1
	mov	es, word ptr ds:[662Ch]	;@237F4
	and	byte ptr es:[bx+6], 0FBh	;@237F8
	jmp	short @@69	;@237FD
@@68:	push	word ptr [bp-2]	;@237FF
	push	di	;@23802
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@23803
	mov	word ptr [bp-2], ax	;@23808
@@69:	cmp	byte ptr ds:[64BCh], 0	;@2380B
	je	@@71	;@23810
	mov	bx, word ptr [bp-0Ah]	;@23812
	mov	es, word ptr ds:[65B6h]	;@23815
	test	byte ptr es:[bx+2], 8	;@23819
	je	@@71	;@2381E
	push	word ptr [bp-12h]	;@23820
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@23823
	push	ax	;@23828
	push	word ptr [bp-0Ah]	;@23829
	mov	bx, word ptr ds:[65B4h]	;@2382C
	mov	es, word ptr ds:[7A46h]	;@23830
	push	word ptr es:[bx+10h]	;@23834
	db	9Ah, 84h, 0, 38h, 2	; lcall 0x238, 0x84	;@23838
	mov	bx, word ptr ds:[65B4h]	;@2383D
	mov	es, word ptr ds:[7A46h]	;@23841
	mov	word ptr es:[bx+10h], ax	;@23845
	jmp	short @@71	;@23849
@@70:	mov	ax, 79h	;@2384B
	push	ax	;@2384E
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2384F
@@71:	cmp	word ptr ds:[60DEh], 8	;@23854
	jne	@@72	;@23859
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2385B
	mov	bx, word ptr ds:[60DEh]	;@23860
	shl	bx, 1	;@23864
	test	word ptr [bx+7D3h], 10h	;@23866
	jne	@@73	;@2386C
	mov	ax, 0CDh	;@2386E
	push	ax	;@23871
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@23872
	mov	ax, 7	;@23877
	push	ax	;@2387A
	db	9Ah, 20h, 0, 88h, 2	; lcall 0x288, 0x20	;@2387B
	jmp	short @@73	;@23880
@@72:	cmp	word ptr ds:[60DEh], 7	;@23882
	je	@@73	;@23887
	mov	ax, 0CAh	;@23889
	push	ax	;@2388C
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2388D
	mov	ax, 7	;@23892
	push	ax	;@23895
	db	9Ah, 20h, 0, 88h, 2	; lcall 0x288, 0x20	;@23896
@@73:	mov	bx, word ptr ds:[60DEh]	;@2389B
	shl	bx, 1	;@2389F
	test	word ptr [bx+7D3h], 10h	;@238A1
	je	@@74	;@238A7
	jmp	@@27	;@238A9
@@74:	cmp	byte ptr [bp-17h], 0	;@238AC
	je	@@75	;@238B0
	inc	word ptr ds:[6128h]	;@238B2
@@75:	mov	ax, 7	;@238B6
	push	ax	;@238B9
	mov	ax, 1Fh	;@238BA
	push	ax	;@238BD
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@238BE
	mov	ax, word ptr [bp-2]	;@238C3
	pop	di	;@238C6
	pop	si	;@238C7
	mov	sp, bp	;@238C8
	pop	bp	;@238CA
	retf	2	;@238CB
COPY_NODE_LIST:	inc	bp	;@238CE
	push	bp	;@238CF
	mov	bp, sp	;@238D0
	dec	sp	;@238D2
	dec	sp	;@238D3
	push	si	;@238D4
	push	di	;@238D5
	xor	di, di	;@238D6
	jmp	short @@2	;@238D8
@@1:	db	9Ah, 0E8h, 0, 38h, 2	; lcall 0x238, 0xe8	;@238DA
	mov	si, ax	;@238DF
	push	word ptr ds:[65C2h]	;@238E1
	push	si	;@238E5
	push	word ptr ds:[65C2h]	;@238E6
	push	word ptr [bp+4]	;@238EA
	mov	cx, 6	;@238ED
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@238F0
	mov	es, word ptr ds:[65C2h]	;@238F5
	mov	bx, word ptr [bp+4]	;@238F9
	mov	ax, word ptr es:[bx]	;@238FC
	mov	word ptr [bp+4], ax	;@238FF
	mov	word ptr es:[si], di	;@23902
	mov	di, si	;@23905
@@2:	cmp	word ptr [bp+4], 0	;@23907
	jne	@@1	;@2390B
	mov	word ptr [bp-2], 0	;@2390D
	jmp	short @@4	;@23912
@@3:	mov	si, di	;@23914
	mov	es, word ptr ds:[65C2h]	;@23916
	mov	di, word ptr es:[di]	;@2391A
	mov	ax, word ptr [bp-2]	;@2391D
	mov	word ptr es:[si], ax	;@23920
	mov	word ptr [bp-2], si	;@23923
@@4:	or	di, di	;@23926
	jne	@@3	;@23928
	mov	ax, word ptr [bp-2]	;@2392A
	pop	di	;@2392D
	pop	si	;@2392E
	mov	sp, bp	;@2392F
	pop	bp	;@23931
	dec	bp	;@23932
	ret	2	;@23933
RESOLVE_PENDING_GOTOS:	inc	bp	;@23936
	push	bp	;@23937
	mov	bp, sp	;@23938
	sub	sp, 0Ah	;@2393A
	push	si	;@2393D
	push	di	;@2393E
	mov	byte ptr [bp-5], 0	;@2393F
	mov	word ptr [bp-4], 0	;@23943
	mov	word ptr [bp-2], 0	;@23948
	mov	si, word ptr ds:[6122h]	;@2394D
	jmp	@@12	;@23951
@@1:	mov	es, word ptr ds:[65CEh]	;@23954
	mov	ax, word ptr es:[si+4]	;@23958
	cmp	ax, word ptr [bp+6]	;@2395C
	jne	@@11	;@2395F
	mov	ax, word ptr es:[si+2]	;@23961
	cmp	ax, word ptr [bp+4]	;@23965
	jg	@@2	;@23968
	mov	ax, word ptr es:[si+2]	;@2396A
	cmp	ax, word ptr ds:[6128h]	;@2396E
	jge	@@5	;@23972
@@2:	cmp	byte ptr ds:[64BCh], 0	;@23974
	je	@@3	;@23979
	mov	ax, 85h	;@2397B
	jmp	short @@4	;@2397E
@@3:	mov	ax, 166h	;@23980
@@4:	push	ax	;@23983
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@23984
@@5:	mov	di, si	;@23989
	mov	es, word ptr ds:[65CEh]	;@2398B
	mov	si, word ptr es:[si]	;@2398F
	cmp	word ptr [bp-2], 0	;@23992
	jne	@@6	;@23996
	mov	word ptr ds:[6122h], si	;@23998
	jmp	short @@7	;@2399C
@@6:	mov	es, word ptr ds:[65CEh]	;@2399E
	mov	bx, word ptr [bp-2]	;@239A2
	mov	word ptr es:[bx], si	;@239A5
@@7:	mov	es, word ptr ds:[65CEh]	;@239A8
	mov	ax, word ptr [bp-4]	;@239AC
	mov	word ptr es:[di], ax	;@239AF
	mov	word ptr [bp-4], di	;@239B2
	cmp	byte ptr [bp-5], 0	;@239B5
	jne	@@8	;@239B9
	mov	ax, word ptr es:[di+6]	;@239BB
	cmp	ax, word ptr [bp+6]	;@239BF
	je	@@9	;@239C2
@@8:	mov	ax, 1	;@239C4
	jmp	short @@10	;@239C7
@@9:	xor	ax, ax	;@239C9
@@10:	mov	byte ptr [bp-5], al	;@239CB
	jmp	short @@12	;@239CE
@@11:	mov	word ptr [bp-2], si	;@239D0
	mov	es, word ptr ds:[65CEh]	;@239D3
	mov	si, word ptr es:[si]	;@239D7
@@12:	or	si, si	;@239DA
	je	@@13	;@239DC
	jmp	@@1	;@239DE
@@13:	cmp	byte ptr ds:[64BCh], 0	;@239E1
	jne	@@14	;@239E6
	jmp	@@23	;@239E8
@@14:	cmp	byte ptr [bp-5], 0	;@239EB
	jne	@@15	;@239EF
	jmp	@@22	;@239F1
@@15:	push	word ptr [bp+6]	;@239F4
	mov	ax, 738h	;@239F7
	mov	dx, ds	;@239FA
	mov	cx, 6	;@239FC
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@239FF
	db	9Ah, 66h, 0, 0D0h, 1	; lcall 0x1d0, 0x66	;@23A04
	mov	si, word ptr [bp-4]	;@23A09
	jmp	short @@18	;@23A0C
@@16:	mov	es, word ptr ds:[65CEh]	;@23A0E
	mov	ax, word ptr es:[si+6]	;@23A12
	cmp	ax, word ptr [bp+6]	;@23A16
	je	@@17	;@23A19
	push	word ptr es:[si+6]	;@23A1B
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@23A1F
	mov	es, word ptr ds:[65CEh]	;@23A24
	push	word ptr es:[si+8]	;@23A28
	mov	bx, word ptr ds:[65B4h]	;@23A2C
	mov	es, word ptr ds:[7A46h]	;@23A30
	push	word ptr es:[bx+10h]	;@23A34
	db	9Ah, 61h, 0, 38h, 2	; lcall 0x238, 0x61	;@23A38
	mov	word ptr [bp-0Ah], ax	;@23A3D
	push	word ptr [bp-0Ah]	;@23A40
	db	9Ah, 93h, 0, 0D0h, 1	; lcall 0x1d0, 0x93	;@23A43
	push	word ptr [bp+6]	;@23A48
	mov	ax, 738h	;@23A4B
	mov	dx, ds	;@23A4E
	mov	cx, 6	;@23A50
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@23A53
	db	9Ah, 66h, 0, 0D0h, 1	; lcall 0x1d0, 0x66	;@23A58
@@17:	mov	es, word ptr ds:[65CEh]	;@23A5D
	mov	si, word ptr es:[si]	;@23A61
@@18:	or	si, si	;@23A64
	jne	@@16	;@23A66
	jmp	short @@22	;@23A68
@@19:	mov	di, word ptr [bp-4]	;@23A6A
	mov	es, word ptr ds:[65CEh]	;@23A6D
	mov	ax, word ptr es:[di]	;@23A71
	mov	word ptr [bp-4], ax	;@23A74
	jmp	short @@21	;@23A77
@@20:	mov	es, word ptr ds:[65CEh]	;@23A79
	mov	ax, word ptr es:[di+8]	;@23A7D
	mov	word ptr [bp-8], ax	;@23A81
	mov	es, word ptr ds:[65C2h]	;@23A84
	mov	bx, word ptr [bp-8]	;@23A88
	mov	ax, word ptr es:[bx]	;@23A8B
	mov	es, word ptr ds:[65CEh]	;@23A8E
	mov	word ptr es:[di+8], ax	;@23A92
	push	word ptr [bp-8]	;@23A96
	db	9Ah, 0F2h, 0, 38h, 2	; lcall 0x238, 0xf2	;@23A99
@@21:	mov	es, word ptr ds:[65CEh]	;@23A9E
	cmp	word ptr es:[di+8], 0	;@23AA2
	jne	@@20	;@23AA7
@@22:	cmp	word ptr [bp-4], 0	;@23AA9
	jne	@@19	;@23AAD
@@23:	pop	di	;@23AAF
	pop	si	;@23AB0
	mov	sp, bp	;@23AB1
	pop	bp	;@23AB3
	dec	bp	;@23AB4
	ret	4	;@23AB5
L23AB8:	push	bp	;@23AB8
	mov	bp, sp	;@23AB9
	push	si	;@23ABB
	push	di	;@23ABC
	mov	si, word ptr ds:[6124h]	;@23ABD
	jmp	short @@3	;@23AC1
@@1:	mov	es, word ptr ds:[65CEh]	;@23AC3
	mov	al, byte ptr es:[si+0Ah]	;@23AC7
	mov	ah, 0	;@23ACB
	or	ax, ax	;@23ACD
	jne	@@2	;@23ACF
	mov	ax, 0BBh	;@23AD1
	push	ax	;@23AD4
	push	word ptr es:[si+2]	;@23AD5
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@23AD9
	push	dx	;@23ADE
	push	ax	;@23ADF
	xor	ax, ax	;@23AE0
	xor	dx, dx	;@23AE2
	push	ax	;@23AE4
	push	dx	;@23AE5
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@23AE6
@@2:	mov	es, word ptr ds:[65CEh]	;@23AEB
	mov	si, word ptr es:[si]	;@23AEF
@@3:	or	si, si	;@23AF2
	jne	@@1	;@23AF4
	cmp	byte ptr ds:[64BCh], 0	;@23AF6
	je	@@7	;@23AFB
	jmp	short @@6	;@23AFD
@@4:	mov	bx, word ptr ds:[6122h]	;@23AFF
	mov	es, word ptr ds:[65CEh]	;@23B03
	mov	di, word ptr es:[bx+8]	;@23B07
	mov	es, word ptr ds:[65C2h]	;@23B0B
	mov	ax, word ptr es:[di]	;@23B0F
	mov	es, word ptr ds:[65CEh]	;@23B12
	mov	word ptr es:[bx+8], ax	;@23B16
	push	di	;@23B1A
	db	9Ah, 0F2h, 0, 38h, 2	; lcall 0x238, 0xf2	;@23B1B
@@5:	mov	bx, word ptr ds:[6122h]	;@23B20
	mov	es, word ptr ds:[65CEh]	;@23B24
	cmp	word ptr es:[bx+8], 0	;@23B28
	jne	@@4	;@23B2D
	mov	ax, word ptr es:[bx]	;@23B2F
	mov	word ptr ds:[6122h], ax	;@23B32
@@6:	cmp	word ptr ds:[6122h], 0	;@23B35
	jne	@@5	;@23B3A
@@7:	pop	di	;@23B3C
	pop	si	;@23B3D
	pop	bp	;@23B3E
	retf	;@23B3F
PARSE_LABEL:	inc	bp	;@23B40
	push	bp	;@23B41
	mov	bp, sp	;@23B42
	push	si	;@23B44
	mov	byte ptr ds:[6101h], 0	;@23B45
	mov	es, word ptr ds:[65CEh]	;@23B4A
	mov	ax, word ptr ds:[65A7h]	;@23B4E
	mov	word ptr es:[2], ax	;@23B51
	mov	si, word ptr ds:[6124h]	;@23B55
	jmp	short @@2	;@23B59
@@1:	mov	es, word ptr ds:[65CEh]	;@23B5B
	mov	si, word ptr es:[si]	;@23B5F
@@2:	mov	es, word ptr ds:[65CEh]	;@23B62
	mov	ax, word ptr es:[si+2]	;@23B66
	cmp	ax, word ptr ds:[65A7h]	;@23B6A
	jne	@@1	;@23B6E
	or	si, si	;@23B70
	jne	@@3	;@23B72
	db	9Ah, 25h, 0, 28h, 3	; lcall 0x328, 0x25	;@23B74
	mov	si, ax	;@23B79
	mov	es, word ptr ds:[65CEh]	;@23B7B
	mov	ax, word ptr ds:[65A7h]	;@23B7F
	mov	word ptr es:[si+2], ax	;@23B82
	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@23B86
	mov	es, word ptr ds:[65CEh]	;@23B8B
	mov	word ptr es:[si+4], ax	;@23B8F
	jmp	short @@4	;@23B93
@@3:	mov	es, word ptr ds:[65CEh]	;@23B95
	cmp	byte ptr es:[si+0Ah], 0	;@23B99
	je	@@4	;@23B9E
	mov	ax, 0ADh	;@23BA0
	push	ax	;@23BA3
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@23BA4
@@4:	mov	es, word ptr ds:[65CEh]	;@23BA9
	mov	byte ptr es:[si+0Ah], 1	;@23BAD
	mov	word ptr es:[si+8], 7FFFh	;@23BB2
	cmp	byte ptr ds:[64BCh], 0	;@23BB8
	je	@@5	;@23BBD
	mov	bx, word ptr ds:[65B4h]	;@23BBF
	mov	es, word ptr ds:[7A46h]	;@23BC3
	push	word ptr es:[bx+10h]	;@23BC7
	call	COPY_NODE_LIST	;@23BCB
	mov	es, word ptr ds:[65CEh]	;@23BCE
	mov	word ptr es:[si+0Bh], ax	;@23BD2
@@5:	mov	es, word ptr ds:[65CEh]	;@23BD6
	push	word ptr es:[si+4]	;@23BDA
	push	word ptr es:[si+8]	;@23BDE
	call	RESOLVE_PENDING_GOTOS	;@23BE2
	mov	es, word ptr ds:[65CEh]	;@23BE5
	mov	ax, word ptr ds:[6128h]	;@23BE9
	mov	word ptr es:[si+6], ax	;@23BEC
	push	word ptr es:[si+4]	;@23BF0
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@23BF4
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@23BF9
	mov	ax, 21h	;@23BFE
	push	ax	;@23C01
	mov	ax, 0C8h	;@23C02
	push	ax	;@23C05
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@23C06
	pop	si	;@23C0B
	pop	bp	;@23C0C
	dec	bp	;@23C0D
	ret	;@23C0E
CHECK_CASE_BYPASS:	inc	bp	;@23C0F
	push	bp	;@23C10
	mov	bp, sp	;@23C11
	mov	al, byte ptr ds:[6100h]	;@23C13
	mov	ah, 0	;@23C16
	or	ax, ax	;@23C18
	jne	@@3	;@23C1A
	mov	ax, word ptr ds:[6112h]	;@23C1C
	cmp	ax, word ptr ds:[6128h]	;@23C1F
	je	@@3	;@23C23
	cmp	byte ptr ds:[64BCh], 0	;@23C25
	je	@@1	;@23C2A
	mov	ax, 103h	;@23C2C
	jmp	short @@2	;@23C2F
@@1:	mov	ax, 17Eh	;@23C31
@@2:	jmp	short @@4	;@23C34
@@3:	cmp	byte ptr ds:[64BCh], 0	;@23C36
	je	@@5	;@23C3B
	mov	al, byte ptr ds:[6100h]	;@23C3D
	mov	ah, 0	;@23C40
	or	ax, ax	;@23C42
	jne	@@5	;@23C44
	mov	bx, word ptr ds:[65B4h]	;@23C46
	mov	es, word ptr ds:[7A46h]	;@23C4A
	mov	ax, word ptr es:[bx+10h]	;@23C4E
	cmp	ax, word ptr ds:[610Eh]	;@23C52
	je	@@5	;@23C56
	mov	ax, 103h	;@23C58
@@4:	push	ax	;@23C5B
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@23C5C
@@5:	cmp	byte ptr ds:[64BCh], 0	;@23C61
	je	@@6	;@23C66
	push	word ptr ds:[610Eh]	;@23C68
	push	cs	;@23C6C
	call	L22CB0	;@23C6D
@@6:	mov	ax, word ptr ds:[6128h]	;@23C70
	mov	word ptr ds:[6112h], ax	;@23C73
	mov	byte ptr ds:[6117h], 0	;@23C76
	pop	bp	;@23C7B
	dec	bp	;@23C7C
	ret	;@23C7D
PARSE_CASE:	inc	bp	;@23C7E
	push	bp	;@23C7F
	mov	bp, sp	;@23C80
	sub	sp, 6	;@23C82
	push	si	;@23C85
	push	di	;@23C86
	cmp	byte ptr ds:[6116h], 0	;@23C87
	je	@@1	;@23C8C
	call	CHECK_CASE_BYPASS	;@23C8E
@@1:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@23C91
	mov	ax, 21h	;@23C96
	push	ax	;@23C99
	push	ss	;@23C9A
	lea	ax, [bp-6]	;@23C9B
	push	ax	;@23C9E
	db	9Ah, 2Fh, 0, 0B0h, 3	; lcall 0x3b0, 0x2f	;@23C9F
	mov	bx, word ptr ds:[6114h]	;@23CA4
	test	byte ptr [bx+9EAh], 20h	;@23CA8
	je	@@2	;@23CAD
	push	word ptr [bp-4]	;@23CAF
	push	word ptr [bp-6]	;@23CB2
	push	word ptr ds:[6114h]	;@23CB5
	call	dword ptr ds:[830Ch]	;@23CB9
	mov	word ptr [bp-4], dx	;@23CBD
	mov	word ptr [bp-6], ax	;@23CC0
@@2:	mov	bx, word ptr ds:[6114h]	;@23CC3
	shl	bx, 1	;@23CC7
	shl	bx, 1	;@23CC9
	shl	bx, 1	;@23CCB
	mov	ax, word ptr [bx+399Ah]	;@23CCD
	mov	dx, word ptr [bx+3998h]	;@23CD1
	cmp	ax, word ptr [bp-4]	;@23CD5
	jg	@@4	;@23CD8
	jne	@@3	;@23CDA
	cmp	dx, word ptr [bp-6]	;@23CDC
	ja	@@4	;@23CDF
@@3:	mov	bx, word ptr ds:[6114h]	;@23CE1
	shl	bx, 1	;@23CE5
	shl	bx, 1	;@23CE7
	shl	bx, 1	;@23CE9
	mov	ax, word ptr [bx+399Eh]	;@23CEB
	mov	dx, word ptr [bx+399Ch]	;@23CEF
	cmp	ax, word ptr [bp-4]	;@23CF3
	jg	@@5	;@23CF6
	jl	@@4	;@23CF8
	cmp	dx, word ptr [bp-6]	;@23CFA
	jae	@@5	;@23CFD
@@4:	mov	ax, 12Bh	;@23CFF
	push	ax	;@23D02
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@23D03
@@5:	push	ds	;@23D08
	mov	ax, 88A4h	;@23D09
	push	ax	;@23D0C
	mov	ax, 8	;@23D0D
	push	ax	;@23D10
	db	9Ah, 25h, 0, 0E0h, 3	; lcall 0x3e0, 0x25	;@23D11
	mov	si, ax	;@23D16
	mov	es, word ptr ds:[88A4h]	;@23D18
	mov	ax, word ptr [bp-4]	;@23D1C
	mov	dx, word ptr [bp-6]	;@23D1F
	mov	word ptr es:[si+4], ax	;@23D22
	mov	word ptr es:[si+2], dx	;@23D26
	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@23D2A
	mov	es, word ptr ds:[88A4h]	;@23D2F
	mov	word ptr es:[si+6], ax	;@23D33
	push	word ptr es:[si+6]	;@23D37
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@23D3B
	mov	di, word ptr ds:[610Ah]	;@23D40
	mov	word ptr [bp-2], 0	;@23D44
	jmp	short @@7	;@23D49
@@6:	mov	word ptr [bp-2], di	;@23D4B
	mov	es, word ptr ds:[88A4h]	;@23D4E
	mov	di, word ptr es:[di]	;@23D52
@@7:	or	di, di	;@23D55
	je	@@8	;@23D57
	mov	es, word ptr ds:[88A4h]	;@23D59
	mov	ax, word ptr es:[di+4]	;@23D5D
	mov	dx, word ptr es:[di+2]	;@23D61
	cmp	ax, word ptr [bp-4]	;@23D65
	jl	@@6	;@23D68
	jne	@@8	;@23D6A
	cmp	dx, word ptr [bp-6]	;@23D6C
	jb	@@6	;@23D6F
@@8:	or	di, di	;@23D71
	je	@@9	;@23D73
	mov	es, word ptr ds:[88A4h]	;@23D75
	mov	ax, word ptr es:[di+4]	;@23D79
	mov	dx, word ptr es:[di+2]	;@23D7D
	cmp	ax, word ptr [bp-4]	;@23D81
	jne	@@9	;@23D84
	cmp	dx, word ptr [bp-6]	;@23D86
	jne	@@9	;@23D89
	mov	ax, 0ABh	;@23D8B
	push	ax	;@23D8E
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@23D8F
@@9:	cmp	word ptr [bp-2], 0	;@23D94
	jne	@@10	;@23D98
	mov	es, word ptr ds:[88A4h]	;@23D9A
	mov	ax, word ptr ds:[610Ah]	;@23D9E
	mov	word ptr es:[si], ax	;@23DA1
	mov	word ptr ds:[610Ah], si	;@23DA4
	jmp	short @@11	;@23DA8
@@10:	mov	es, word ptr ds:[88A4h]	;@23DAA
	mov	bx, word ptr [bp-2]	;@23DAE
	mov	ax, word ptr es:[bx]	;@23DB1
	mov	word ptr es:[si], ax	;@23DB4
	mov	word ptr es:[bx], si	;@23DB7
@@11:	mov	ax, 21h	;@23DBA
	push	ax	;@23DBD
	mov	ax, 1Bh	;@23DBE
	push	ax	;@23DC1
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@23DC2
	pop	di	;@23DC7
	pop	si	;@23DC8
	mov	sp, bp	;@23DC9
	pop	bp	;@23DCB
	dec	bp	;@23DCC
	ret	;@23DCD
PARSE_DEFAULT:	inc	bp	;@23DCE
	push	bp	;@23DCF
	mov	bp, sp	;@23DD0
	cmp	byte ptr ds:[6116h], 0	;@23DD2
	je	@@2	;@23DD7
	cmp	word ptr ds:[610Ch], 0	;@23DD9
	je	@@1	;@23DDE
	mov	ax, 0A8h	;@23DE0
	push	ax	;@23DE3
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@23DE4
@@1:	call	CHECK_CASE_BYPASS	;@23DE9
	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@23DEC
	mov	word ptr ds:[610Ch], ax	;@23DF1
	push	word ptr ds:[610Ch]	;@23DF4
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@23DF8
@@2:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@23DFD
	mov	ax, 21h	;@23E02
	push	ax	;@23E05
	mov	ax, 17h	;@23E06
	push	ax	;@23E09
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@23E0A
	pop	bp	;@23E0F
	dec	bp	;@23E10
	ret	;@23E11
PARSE_LABELS:	inc	bp	;@23E12
	push	bp	;@23E13
	mov	bp, sp	;@23E14
	dec	sp	;@23E16
	dec	sp	;@23E17
	mov	byte ptr [bp-1], 0	;@23E18
	jmp	short @@8	;@23E1C
@@1:	cmp	word ptr ds:[60DEh], 21h	;@23E1E
	jne	@@2	;@23E23
	mov	ax, 74h	;@23E25
	push	ax	;@23E28
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@23E29
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@23E2E
	jmp	short @@8	;@23E33
@@2:	cmp	word ptr ds:[60DEh], 31h	;@23E35
	jne	@@3	;@23E3A
	call	PARSE_LABEL	;@23E3C
	jmp	short @@8	;@23E3F
@@3:	mov	al, byte ptr ds:[6116h]	;@23E41
	mov	ah, 0	;@23E44
	or	ax, ax	;@23E46
	jne	@@6	;@23E48
	mov	al, byte ptr [bp-1]	;@23E4A
	mov	ah, 0	;@23E4D
	or	ax, ax	;@23E4F
	jne	@@6	;@23E51
	mov	byte ptr [bp-1], 1	;@23E53
	cmp	word ptr ds:[60DEh], 63h	;@23E57
	jne	@@4	;@23E5C
	mov	ax, 0F5h	;@23E5E
	jmp	short @@5	;@23E61
@@4:	mov	ax, 42h	;@23E63
@@5:	push	ax	;@23E66
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@23E67
@@6:	cmp	word ptr ds:[60DEh], 63h	;@23E6C
	jne	@@7	;@23E71
	call	PARSE_CASE	;@23E73
	jmp	short @@8	;@23E76
@@7:	call	PARSE_DEFAULT	;@23E78
@@8:	cmp	word ptr ds:[60DEh], 31h	;@23E7B
	jne	@@9	;@23E80
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@23E82
	cmp	word ptr ds:[847Ch], 21h	;@23E87
	je	@@1	;@23E8C
@@9:	cmp	word ptr ds:[60DEh], 63h	;@23E8E
	je	@@1	;@23E93
	cmp	word ptr ds:[60DEh], 62h	;@23E95
	je	@@1	;@23E9A
	cmp	word ptr ds:[60DEh], 21h	;@23E9C
	jne	@@10	;@23EA1
	jmp	@@1	;@23EA3
@@10:	mov	byte ptr ds:[6100h], 0	;@23EA6
	mov	sp, bp	;@23EAB
	pop	bp	;@23EAD
	dec	bp	;@23EAE
	ret	;@23EAF
PARSE_GOTO:	inc	bp	;@23EB0
	push	bp	;@23EB1
	mov	bp, sp	;@23EB2
	sub	sp, 8	;@23EB4
	push	si	;@23EB7
	push	di	;@23EB8
	mov	ax, word ptr ds:[65A1h]	;@23EB9
	mov	word ptr [bp-8], ax	;@23EBC
	mov	ax, word ptr ds:[65A3h]	;@23EBF
	mov	word ptr [bp-6], ax	;@23EC2
	mov	ax, word ptr ds:[65A5h]	;@23EC5
	mov	word ptr [bp-4], ax	;@23EC8
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@23ECB
	mov	byte ptr ds:[6101h], 0	;@23ED0
	cmp	word ptr ds:[60DEh], 31h	;@23ED5
	je	@@1	;@23EDA
	mov	ax, 33h	;@23EDC
	push	ax	;@23EDF
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@23EE0
	mov	byte ptr ds:[6694h], 1	;@23EE5
	jmp	@@12	;@23EEA
@@1:	mov	byte ptr ds:[6694h], 0	;@23EED
	mov	es, word ptr ds:[65CEh]	;@23EF2
	mov	ax, word ptr ds:[65A7h]	;@23EF6
	mov	word ptr es:[2], ax	;@23EF9
	mov	si, word ptr ds:[6124h]	;@23EFD
	jmp	short @@3	;@23F01
@@2:	mov	es, word ptr ds:[65CEh]	;@23F03
	mov	si, word ptr es:[si]	;@23F07
@@3:	mov	es, word ptr ds:[65CEh]	;@23F0A
	mov	ax, word ptr es:[si+2]	;@23F0E
	cmp	ax, word ptr ds:[65A7h]	;@23F12
	jne	@@2	;@23F16
	or	si, si	;@23F18
	jne	@@4	;@23F1A
	db	9Ah, 25h, 0, 28h, 3	; lcall 0x328, 0x25	;@23F1C
	mov	si, ax	;@23F21
	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@23F23
	mov	word ptr [bp-2], ax	;@23F28
	mov	es, word ptr ds:[65CEh]	;@23F2B
	mov	ax, word ptr ds:[65A7h]	;@23F2F
	mov	word ptr es:[si+2], ax	;@23F32
	mov	ax, word ptr [bp-2]	;@23F36
	mov	word ptr es:[si+4], ax	;@23F39
	mov	word ptr es:[si+0Bh], 0	;@23F3D
	mov	word ptr es:[si+6], 0	;@23F43
	mov	word ptr es:[si+8], 7FFFh	;@23F49
@@4:	mov	es, word ptr ds:[65CEh]	;@23F4F
	mov	al, byte ptr es:[si+0Ah]	;@23F53
	mov	ah, 0	;@23F57
	or	ax, ax	;@23F59
	jne	@@6	;@23F5B
	db	9Ah, 20h, 0, 28h, 3	; lcall 0x328, 0x20	;@23F5D
	mov	di, ax	;@23F62
	mov	es, word ptr ds:[65CEh]	;@23F64
	mov	ax, word ptr es:[si+4]	;@23F68
	mov	word ptr es:[di+4], ax	;@23F6C
	mov	ax, word ptr es:[di+4]	;@23F70
	mov	word ptr [bp-2], ax	;@23F74
	mov	ax, word ptr ds:[6128h]	;@23F77
	mov	word ptr es:[di+2], ax	;@23F7A
	cmp	byte ptr ds:[64BCh], 0	;@23F7E
	je	@@5	;@23F83
	mov	bx, word ptr ds:[65B4h]	;@23F85
	mov	es, word ptr ds:[7A46h]	;@23F89
	push	word ptr es:[bx+10h]	;@23F8D
	call	COPY_NODE_LIST	;@23F91
	mov	es, word ptr ds:[65CEh]	;@23F94
	mov	word ptr es:[di+8], ax	;@23F98
	mov	bx, word ptr ds:[65B4h]	;@23F9C
	mov	es, word ptr ds:[7A46h]	;@23FA0
	mov	ax, word ptr es:[bx+10h]	;@23FA4
	mov	bx, word ptr ds:[65DCh]	;@23FA8
	cmp	ax, word ptr es:[bx+10h]	;@23FAC
	je	@@5	;@23FB0
	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@23FB2
	mov	word ptr [bp-2], ax	;@23FB7
@@5:	mov	es, word ptr ds:[65CEh]	;@23FBA
	mov	ax, word ptr [bp-2]	;@23FBE
	mov	word ptr es:[di+6], ax	;@23FC1
	jmp	short @@11	;@23FC5
@@6:	mov	es, word ptr ds:[65CEh]	;@23FC7
	mov	ax, word ptr es:[si+4]	;@23FCB
	mov	word ptr [bp-2], ax	;@23FCF
	mov	ax, word ptr es:[si+8]	;@23FD2
	cmp	ax, word ptr ds:[6128h]	;@23FD6
	jl	@@7	;@23FDA
	mov	ax, word ptr es:[si+6]	;@23FDC
	cmp	ax, word ptr ds:[6128h]	;@23FE0
	jle	@@10	;@23FE4
@@7:	cmp	byte ptr ds:[64BCh], 0	;@23FE6
	je	@@8	;@23FEB
	mov	ax, 85h	;@23FED
	jmp	short @@9	;@23FF0
@@8:	mov	ax, 166h	;@23FF2
@@9:	push	ax	;@23FF5
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@23FF6
@@10:	cmp	byte ptr ds:[64BCh], 0	;@23FFB
	je	@@11	;@24000
	mov	bx, word ptr ds:[65B4h]	;@24002
	mov	es, word ptr ds:[7A46h]	;@24006
	push	word ptr es:[bx+10h]	;@2400A
	mov	es, word ptr ds:[65CEh]	;@2400E
	push	word ptr es:[si+0Bh]	;@24012
	db	9Ah, 61h, 0, 38h, 2	; lcall 0x238, 0x61	;@24016
	push	ax	;@2401B
	db	9Ah, 93h, 0, 0D0h, 1	; lcall 0x1d0, 0x93	;@2401C
@@11:	push	word ptr [bp-2]	;@24021
	lea	ax, [bp-8]	;@24024
	mov	dx, ss	;@24027
	mov	cx, 6	;@24029
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@2402C
	db	9Ah, 66h, 0, 0D0h, 1	; lcall 0x1d0, 0x66	;@24031
@@12:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@24036
	cmp	word ptr ds:[60DEh], 7	;@2403B
	jne	@@13	;@24040
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@24042
	jmp	short @@14	;@24047
@@13:	mov	ax, 40h	;@24049
	push	ax	;@2404C
	push	ds	;@2404D
	mov	ax, 766h	;@2404E
	push	ax	;@24051
	xor	ax, ax	;@24052
	xor	dx, dx	;@24054
	push	ax	;@24056
	push	dx	;@24057
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@24058
@@14:	mov	byte ptr ds:[6100h], 1	;@2405D
	pop	di	;@24062
	pop	si	;@24063
	mov	sp, bp	;@24064
	pop	bp	;@24066
	dec	bp	;@24067
	ret	;@24068
PARSE_EXPRESSION_STATEMENT:	inc	bp	;@24069
	push	bp	;@2406A
	mov	bp, sp	;@2406B
	sub	sp, 6	;@2406D
	push	si	;@24070
	mov	byte ptr ds:[6694h], 0	;@24071
	mov	ax, word ptr ds:[65A1h]	;@24076
	mov	word ptr [bp-6], ax	;@24079
	mov	ax, word ptr ds:[65A3h]	;@2407C
	mov	word ptr [bp-4], ax	;@2407F
	mov	ax, word ptr ds:[65A5h]	;@24082
	mov	word ptr [bp-2], ax	;@24085
	mov	ax, 7	;@24088
	push	ax	;@2408B
	db	9Ah, 20h, 0, 0D0h, 2	; lcall 0x2d0, 0x20	;@2408C
	push	ax	;@24091
	push	word ptr ds:[64BAh]	;@24092
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@24096
	mov	si, ax	;@2409B
	or	si, si	;@2409D
	je	@@1	;@2409F
	push	si	;@240A1
	db	9Ah, 0ACh, 0, 0D8h, 2	; lcall 0x2d8, 0xac	;@240A2
	or	al, al	;@240A7
	je	@@1	;@240A9
	mov	es, word ptr ds:[83A2h]	;@240AB
	mov	ax, word ptr es:[si+8]	;@240AF
	cmp	ax, word ptr ds:[64BAh]	;@240B3
	je	@@1	;@240B7
	mov	ax, 172h	;@240B9
	push	ax	;@240BC
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@240BD
@@1:	push	si	;@240C2
	mov	al, 1	;@240C3
	push	ax	;@240C5
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@240C6
	mov	si, ax	;@240CB
	push	si	;@240CD
	lea	ax, [bp-6]	;@240CE
	mov	dx, ss	;@240D1
	mov	cx, 6	;@240D3
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@240D6
	db	9Ah, 2Ah, 0, 0D0h, 1	; lcall 0x1d0, 0x2a	;@240DB
	mov	ax, 7	;@240E0
	push	ax	;@240E3
	mov	ax, 0EAh	;@240E4
	push	ax	;@240E7
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@240E8
	pop	si	;@240ED
	mov	sp, bp	;@240EE
	pop	bp	;@240F0
	dec	bp	;@240F1
	ret	;@240F2
PARSE_IF_STATEMENT:	inc	bp	;@240F3
	push	bp	;@240F4
	mov	bp, sp	;@240F5
	sub	sp, 10h	;@240F7
	push	si	;@240FA
	push	di	;@240FB
	mov	byte ptr ds:[6694h], 0	;@240FC
	inc	word ptr ds:[6106h]	;@24101
	mov	ax, word ptr ds:[65A1h]	;@24105
	mov	word ptr [bp-0Ch], ax	;@24108
	mov	ax, word ptr ds:[65A3h]	;@2410B
	mov	word ptr [bp-0Ah], ax	;@2410E
	mov	ax, word ptr ds:[65A5h]	;@24111
	mov	word ptr [bp-8], ax	;@24114
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@24117
	mov	ax, 1	;@2411C
	push	ax	;@2411F
	mov	ax, 3Eh	;@24120
	push	ax	;@24123
	push	ds	;@24124
	mov	ax, 76Bh	;@24125
	push	ax	;@24128
	db	9Ah, 34h, 0, 0B0h, 3	; lcall 0x3b0, 0x34	;@24129
	cmp	byte ptr ds:[64BCh], 0	;@2412E
	je	@@1	;@24133
	mov	bx, word ptr ds:[65B4h]	;@24135
	mov	es, word ptr ds:[7A46h]	;@24139
	mov	si, word ptr es:[bx+10h]	;@2413D
@@1:	mov	ax, 2	;@24141
	push	ax	;@24144
	db	9Ah, 20h, 0, 0D0h, 2	; lcall 0x2d0, 0x20	;@24145
	push	ax	;@2414A
	call	CHECK_CONDITION_EXPR	;@2414B
	mov	di, ax	;@2414E
	cmp	byte ptr ds:[64BCh], 0	;@24150
	je	@@2	;@24155
	push	di	;@24157
	push	si	;@24158
	db	9Ah, 5Ch, 0, 0D8h, 2	; lcall 0x2d8, 0x5c	;@24159
	mov	di, ax	;@2415E
@@2:	push	di	;@24160
	db	9Ah, 75h, 0, 18h, 3	; lcall 0x318, 0x75	;@24161
	mov	word ptr [bp-0Eh], ax	;@24166
	mov	al, byte ptr ds:[6101h]	;@24169
	mov	byte ptr [bp-1], al	;@2416C
	cmp	word ptr ds:[6102h], 1	;@2416F
	jne	@@3	;@24174
	mov	ax, 1	;@24176
	jmp	short @@4	;@24179
@@3:	xor	ax, ax	;@2417B
@@4:	mov	byte ptr ds:[6101h], al	;@2417D
	cmp	byte ptr ds:[64BCh], 0	;@24180
	je	@@5	;@24185
	mov	bx, word ptr ds:[65B4h]	;@24187
	mov	es, word ptr ds:[7A46h]	;@2418B
	mov	si, word ptr es:[bx+10h]	;@2418F
@@5:	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@24193
	mov	word ptr [bp-4], ax	;@24198
	push	di	;@2419B
	push	word ptr [bp-4]	;@2419C
	lea	ax, [bp-0Ch]	;@2419F
	mov	dx, ss	;@241A2
	mov	cx, 6	;@241A4
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@241A7
	db	9Ah, 70h, 0, 0D0h, 1	; lcall 0x1d0, 0x70	;@241AC
	mov	ax, 2	;@241B1
	push	ax	;@241B4
	mov	ax, 3Fh	;@241B5
	push	ax	;@241B8
	push	ds	;@241B9
	mov	ax, 76Bh	;@241BA
	push	ax	;@241BD
	db	9Ah, 34h, 0, 0B0h, 3	; lcall 0x3b0, 0x34	;@241BE
	cmp	word ptr [bp-0Eh], 0	;@241C3
	jne	@@6	;@241C7
	mov	byte ptr ds:[6100h], 1	;@241C9
@@6:	mov	al, 0	;@241CE
	push	ax	;@241D0
	call	PARSE_STATEMENT_CPP	;@241D1
	mov	al, byte ptr ds:[6100h]	;@241D4
	mov	byte ptr [bp-0Fh], al	;@241D7
	cmp	byte ptr ds:[64BCh], 0	;@241DA
	je	@@7	;@241DF
	push	si	;@241E1
	push	cs	;@241E2
	call	L22CB0	;@241E3
@@7:	mov	byte ptr ds:[6100h], 0	;@241E6
	cmp	word ptr ds:[60DEh], 5Ah	;@241EB
	jne	@@10	;@241F0
	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@241F2
	mov	word ptr [bp-6], ax	;@241F7
	push	word ptr [bp-6]	;@241FA
	mov	ax, 738h	;@241FD
	mov	dx, ds	;@24200
	mov	cx, 6	;@24202
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@24205
	db	9Ah, 66h, 0, 0D0h, 1	; lcall 0x1d0, 0x66	;@2420A
	push	word ptr [bp-4]	;@2420F
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@24212
	mov	ax, word ptr [bp-6]	;@24217
	mov	word ptr [bp-4], ax	;@2421A
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2421D
	cmp	byte ptr ds:[64BCh], 0	;@24222
	je	@@8	;@24227
	mov	bx, word ptr ds:[65B4h]	;@24229
	mov	es, word ptr ds:[7A46h]	;@2422D
	mov	si, word ptr es:[bx+10h]	;@24231
@@8:	cmp	word ptr [bp-0Eh], 1	;@24235
	jne	@@9	;@24239
	mov	byte ptr ds:[6100h], 1	;@2423B
@@9:	mov	al, 0	;@24240
	push	ax	;@24242
	call	PARSE_STATEMENT_CPP	;@24243
	cmp	byte ptr ds:[64BCh], 0	;@24246
	je	@@10	;@2424B
	push	si	;@2424D
	push	cs	;@2424E
	call	L22CB0	;@2424F
@@10:	cmp	byte ptr ds:[6100h], 0	;@24252
	je	@@11	;@24257
	cmp	byte ptr [bp-0Fh], 0	;@24259
	je	@@11	;@2425D
	mov	ax, 1	;@2425F
	jmp	short @@12	;@24262
@@11:	xor	ax, ax	;@24264
@@12:	mov	byte ptr ds:[6100h], al	;@24266
	push	word ptr [bp-4]	;@24269
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@2426C
	mov	al, byte ptr [bp-1]	;@24271
	mov	byte ptr ds:[6101h], al	;@24274
	dec	word ptr ds:[6106h]	;@24277
	pop	di	;@2427B
	pop	si	;@2427C
	mov	sp, bp	;@2427D
	pop	bp	;@2427F
	dec	bp	;@24280
	ret	;@24281
REPORT_MISPLACED_ELSE:	inc	bp	;@24282
	push	bp	;@24283
	mov	bp, sp	;@24284
	mov	ax, 7Fh	;@24286
	push	ax	;@24289
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2428A
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2428F
	mov	al, 0	;@24294
	push	ax	;@24296
	call	PARSE_STATEMENT_CPP	;@24297
	pop	bp	;@2429A
	dec	bp	;@2429B
	ret	;@2429C
PARSE_SWITCH:	inc	bp	;@2429D
	push	bp	;@2429E
	mov	bp, sp	;@2429F
	sub	sp, 20h	;@242A1
	push	si	;@242A4
	mov	byte ptr ds:[6694h], 0	;@242A5
	inc	word ptr ds:[6106h]	;@242AA
	mov	ax, word ptr ds:[65A1h]	;@242AE
	mov	word ptr [bp-0Ch], ax	;@242B1
	mov	ax, word ptr ds:[65A3h]	;@242B4
	mov	word ptr [bp-0Ah], ax	;@242B7
	mov	ax, word ptr ds:[65A5h]	;@242BA
	mov	word ptr [bp-8], ax	;@242BD
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@242C0
	mov	ax, 1	;@242C5
	push	ax	;@242C8
	mov	ax, 3Eh	;@242C9
	push	ax	;@242CC
	push	ds	;@242CD
	mov	ax, 76Eh	;@242CE
	push	ax	;@242D1
	db	9Ah, 34h, 0, 0B0h, 3	; lcall 0x3b0, 0x34	;@242D2
	cmp	byte ptr ds:[64BCh], 0	;@242D7
	je	@@1	;@242DC
	mov	bx, word ptr ds:[65B4h]	;@242DE
	mov	es, word ptr ds:[7A46h]	;@242E2
	mov	ax, word ptr es:[bx+10h]	;@242E6
	mov	word ptr [bp-0Eh], ax	;@242EA
@@1:	mov	ax, 2	;@242ED
	push	ax	;@242F0
	db	9Ah, 20h, 0, 0D0h, 2	; lcall 0x2d0, 0x20	;@242F1
	push	ax	;@242F6
	push	word ptr ds:[60E4h]	;@242F7
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@242FB
	mov	si, ax	;@24300
	cmp	byte ptr ds:[64BCh], 0	;@24302
	je	@@2	;@24307
	push	si	;@24309
	push	word ptr [bp-0Eh]	;@2430A
	db	9Ah, 5Ch, 0, 0D8h, 2	; lcall 0x2d8, 0x5c	;@2430D
	mov	si, ax	;@24312
@@2:	or	si, si	;@24314
	je	@@4	;@24316
	mov	es, word ptr ds:[83A2h]	;@24318
	cmp	word ptr es:[si], 0	;@2431C
	je	@@4	;@24320
	mov	bx, word ptr es:[si+8]	;@24322
	mov	es, word ptr ds:[65B6h]	;@24326
	cmp	word ptr es:[bx], 15h	;@2432A
	jne	@@3	;@2432E
	mov	es, word ptr ds:[83A2h]	;@24330
	mov	bx, word ptr es:[si+8]	;@24334
	mov	es, word ptr ds:[65B6h]	;@24338
	mov	bx, word ptr es:[bx+5]	;@2433C
	mov	es, word ptr ds:[615Ah]	;@24340
	mov	ax, word ptr es:[bx+4]	;@24344
	mov	es, word ptr ds:[83A2h]	;@24348
	mov	word ptr es:[si+8], ax	;@2434C
@@3:	mov	es, word ptr ds:[83A2h]	;@24350
	mov	bx, word ptr es:[si+8]	;@24354
	mov	es, word ptr ds:[65B6h]	;@24358
	cmp	word ptr es:[bx], 3	;@2435C
	jge	@@4	;@24360
	push	word ptr ds:[60E4h]	;@24362
	push	si	;@24366
	db	9Ah, 84h, 0, 0D8h, 2	; lcall 0x2d8, 0x84	;@24367
	push	ax	;@2436C
	push	word ptr ds:[60E4h]	;@2436D
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@24371
	mov	si, ax	;@24376
@@4:	lea	ax, [bp-20h]	;@24378
	push	ss	;@2437B
	push	ax	;@2437C
	mov	ax, 6108h	;@2437D
	push	ds	;@24380
	push	ax	;@24381
	mov	cx, 11h	;@24382
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@24385
	mov	byte ptr ds:[6116h], 1	;@2438A
	mov	word ptr ds:[610Ah], 0	;@2438F
	mov	word ptr ds:[610Ch], 0	;@24395
	mov	ax, word ptr ds:[6128h]	;@2439B
	mov	word ptr ds:[6112h], ax	;@2439E
	mov	byte ptr ds:[6117h], 0	;@243A1
	mov	byte ptr ds:[6118h], 0	;@243A6
	mov	ax, word ptr ds:[6106h]	;@243AB
	mov	word ptr ds:[6108h], ax	;@243AE
	cmp	byte ptr ds:[64BCh], 0	;@243B1
	je	@@5	;@243B6
	mov	bx, word ptr ds:[65B4h]	;@243B8
	mov	es, word ptr ds:[7A46h]	;@243BC
	mov	ax, word ptr es:[bx+10h]	;@243C0
	mov	word ptr ds:[610Eh], ax	;@243C4
@@5:	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@243C7
	mov	word ptr ds:[6110h], ax	;@243CC
	push	si	;@243CF
	call	CHECK_SWITCH_SELECTOR	;@243D0
	mov	si, ax	;@243D3
	mov	es, word ptr ds:[83A2h]	;@243D5
	mov	bx, word ptr es:[si+8]	;@243D9
	mov	es, word ptr ds:[65B6h]	;@243DD
	mov	ax, word ptr es:[bx]	;@243E1
	mov	word ptr ds:[6114h], ax	;@243E4
	cmp	word ptr ds:[6114h], 15h	;@243E7
	jne	@@6	;@243EC
	mov	es, word ptr ds:[83A2h]	;@243EE
	mov	bx, word ptr es:[si+8]	;@243F2
	mov	es, word ptr ds:[65B6h]	;@243F6
	mov	bx, word ptr es:[bx+5]	;@243FA
	mov	es, word ptr ds:[615Ah]	;@243FE
	mov	bx, word ptr es:[bx+4]	;@24402
	mov	es, word ptr ds:[65B6h]	;@24406
	mov	ax, word ptr es:[bx]	;@2440A
	mov	word ptr ds:[6114h], ax	;@2440D
@@6:	mov	al, byte ptr ds:[6101h]	;@24410
	mov	byte ptr [bp-1], al	;@24413
	cmp	word ptr ds:[6102h], 1	;@24416
	jne	@@7	;@2441B
	mov	ax, 1	;@2441D
	jmp	short @@8	;@24420
@@7:	xor	ax, ax	;@24422
@@8:	mov	byte ptr ds:[6101h], al	;@24424
	push	si	;@24427
	lea	ax, [bp-0Ch]	;@24428
	mov	dx, ss	;@2442B
	mov	cx, 6	;@2442D
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@24430
	db	9Ah, 61h, 0, 0D0h, 1	; lcall 0x1d0, 0x61	;@24435
	mov	word ptr [bp-6], ax	;@2443A
	mov	ax, 2	;@2443D
	push	ax	;@24440
	mov	ax, 3Fh	;@24441
	push	ax	;@24444
	push	ds	;@24445
	mov	ax, 76Eh	;@24446
	push	ax	;@24449
	db	9Ah, 34h, 0, 0B0h, 3	; lcall 0x3b0, 0x34	;@2444A
	mov	ax, word ptr ds:[6104h]	;@2444F
	mov	word ptr [bp-4], ax	;@24452
	mov	word ptr ds:[6104h], 1	;@24455
	mov	byte ptr ds:[6100h], 1	;@2445B
	mov	al, 0	;@24460
	push	ax	;@24462
	call	PARSE_STATEMENT_CPP	;@24463
	cmp	byte ptr ds:[6118h], 0	;@24466
	je	@@9	;@2446B
	mov	byte ptr ds:[6100h], 0	;@2446D
@@9:	cmp	word ptr ds:[610Ch], 0	;@24472
	jne	@@10	;@24477
	mov	byte ptr ds:[6100h], 0	;@24479
	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@2447E
	mov	word ptr ds:[610Ch], ax	;@24483
	push	word ptr ds:[610Ch]	;@24486
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@2448A
@@10:	push	word ptr [bp-6]	;@2448F
	push	word ptr ds:[610Ch]	;@24492
	push	word ptr ds:[610Ah]	;@24496
	db	9Ah, 5Ch, 0, 0D0h, 1	; lcall 0x1d0, 0x5c	;@2449A
	push	word ptr ds:[6110h]	;@2449F
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@244A3
	mov	ax, 6108h	;@244A8
	push	ds	;@244AB
	push	ax	;@244AC
	lea	ax, [bp-20h]	;@244AD
	push	ss	;@244B0
	push	ax	;@244B1
	mov	cx, 11h	;@244B2
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@244B5
	mov	ax, word ptr [bp-4]	;@244BA
	mov	word ptr ds:[6104h], ax	;@244BD
	mov	al, byte ptr [bp-1]	;@244C0
	mov	byte ptr ds:[6101h], al	;@244C3
	dec	word ptr ds:[6106h]	;@244C6
	pop	si	;@244CA
	mov	sp, bp	;@244CB
	pop	bp	;@244CD
	dec	bp	;@244CE
	ret	;@244CF
PARSE_WHILE:	inc	bp	;@244D0
	push	bp	;@244D1
	mov	bp, sp	;@244D2
	sub	sp, 18h	;@244D4
	push	si	;@244D7
	push	di	;@244D8
	mov	byte ptr ds:[6694h], 0	;@244D9
	inc	word ptr ds:[6106h]	;@244DE
	mov	ax, word ptr ds:[65A1h]	;@244E2
	mov	word ptr [bp-12h], ax	;@244E5
	mov	ax, word ptr ds:[65A3h]	;@244E8
	mov	word ptr [bp-10h], ax	;@244EB
	mov	ax, word ptr ds:[65A5h]	;@244EE
	mov	word ptr [bp-0Eh], ax	;@244F1
	mov	dx, 3	;@244F4
	mov	ax, word ptr ds:[6102h]	;@244F7
	imul	dx	;@244FA
	mov	word ptr ds:[6102h], ax	;@244FC
	mov	ax, word ptr ds:[6104h]	;@244FF
	mov	word ptr [bp-2], ax	;@24502
	mov	word ptr ds:[6104h], 2	;@24505
	lea	ax, [bp-0Ch]	;@2450B
	push	ss	;@2450E
	push	ax	;@2450F
	mov	ax, 6119h	;@24510
	push	ds	;@24513
	push	ax	;@24514
	mov	cx, 9	;@24515
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@24518
	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@2451D
	mov	word ptr ds:[611Bh], ax	;@24522
	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@24525
	mov	word ptr ds:[611Fh], ax	;@2452A
	mov	byte ptr ds:[6121h], 0	;@2452D
	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@24532
	mov	word ptr [bp-16h], ax	;@24537
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2453A
	mov	ax, 1	;@2453F
	push	ax	;@24542
	mov	ax, 3Eh	;@24543
	push	ax	;@24546
	push	ds	;@24547
	mov	ax, 775h	;@24548
	push	ax	;@2454B
	db	9Ah, 34h, 0, 0B0h, 3	; lcall 0x3b0, 0x34	;@2454C
	cmp	byte ptr ds:[64BCh], 0	;@24551
	je	@@1	;@24556
	mov	bx, word ptr ds:[65B4h]	;@24558
	mov	es, word ptr ds:[7A46h]	;@2455C
	mov	ax, word ptr es:[bx+10h]	;@24560
	mov	word ptr [bp-18h], ax	;@24564
@@1:	mov	ax, 2	;@24567
	push	ax	;@2456A
	db	9Ah, 20h, 0, 0D0h, 2	; lcall 0x2d0, 0x20	;@2456B
	push	ax	;@24570
	call	CHECK_CONDITION_EXPR	;@24571
	mov	di, ax	;@24574
	cmp	byte ptr ds:[64BCh], 0	;@24576
	je	@@2	;@2457B
	push	di	;@2457D
	push	word ptr [bp-18h]	;@2457E
	db	9Ah, 5Ch, 0, 0D8h, 2	; lcall 0x2d8, 0x5c	;@24581
	mov	di, ax	;@24586
	mov	bx, word ptr ds:[65B4h]	;@24588
	mov	es, word ptr ds:[7A46h]	;@2458C
	mov	ax, word ptr es:[bx+10h]	;@24590
	mov	word ptr ds:[611Dh], ax	;@24594
	mov	ax, word ptr es:[bx+10h]	;@24597
	mov	word ptr ds:[6119h], ax	;@2459B
@@2:	push	di	;@2459E
	db	9Ah, 75h, 0, 18h, 3	; lcall 0x318, 0x75	;@2459F
	mov	si, ax	;@245A4
	cmp	si, 2	;@245A6
	jne	@@3	;@245A9
	push	di	;@245AB
	push	word ptr [bp-16h]	;@245AC
	lea	ax, [bp-12h]	;@245AF
	mov	dx, ss	;@245B2
	mov	cx, 6	;@245B4
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@245B7
	db	9Ah, 7Ah, 0, 0D0h, 1	; lcall 0x1d0, 0x7a	;@245BC
	jmp	short @@4	;@245C1
@@3:	xor	ax, ax	;@245C3
@@4:	mov	word ptr [bp-14h], ax	;@245C5
	cmp	si, 1	;@245C8
	je	@@5	;@245CB
	push	word ptr ds:[611Fh]	;@245CD
	mov	ax, 738h	;@245D1
	mov	dx, ds	;@245D4
	mov	cx, 6	;@245D6
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@245D9
	db	9Ah, 66h, 0, 0D0h, 1	; lcall 0x1d0, 0x66	;@245DE
@@5:	or	si, si	;@245E3
	je	@@6	;@245E5
	push	word ptr [bp-16h]	;@245E7
	db	9Ah, 98h, 0, 0D0h, 1	; lcall 0x1d0, 0x98	;@245EA
@@6:	mov	ax, 2	;@245EF
	push	ax	;@245F2
	mov	ax, 3Fh	;@245F3
	push	ax	;@245F6
	push	ds	;@245F7
	mov	ax, 775h	;@245F8
	push	ax	;@245FB
	db	9Ah, 34h, 0, 0B0h, 3	; lcall 0x3b0, 0x34	;@245FC
	or	si, si	;@24601
	jne	@@7	;@24603
	mov	byte ptr ds:[6100h], 1	;@24605
@@7:	mov	al, 0	;@2460A
	push	ax	;@2460C
	call	PARSE_STATEMENT_CPP	;@2460D
	mov	byte ptr ds:[6100h], 0	;@24610
	cmp	byte ptr ds:[64BCh], 0	;@24615
	je	@@8	;@2461A
	push	word ptr ds:[611Dh]	;@2461C
	push	cs	;@24620
	call	L22CB0	;@24621
@@8:	push	word ptr ds:[611Fh]	;@24624
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@24628
	mov	ax, si	;@2462D
	cmp	ax, 1	;@2462F
	je	@@9	;@24632
	cmp	ax, 2	;@24634
	je	@@10	;@24637
	jmp	short @@11	;@24639
@@9:	push	word ptr [bp-16h]	;@2463B
	lea	ax, [bp-12h]	;@2463E
	mov	dx, ss	;@24641
	mov	cx, 6	;@24643
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@24646
	db	9Ah, 66h, 0, 0D0h, 1	; lcall 0x1d0, 0x66	;@2464B
	mov	al, byte ptr ds:[6121h]	;@24650
	mov	ah, 0	;@24653
	neg	ax	;@24655
	sbb	ax, ax	;@24657
	inc	ax	;@24659
	mov	byte ptr ds:[6100h], al	;@2465A
	jmp	short @@11	;@2465D
@@10:	push	word ptr [bp-14h]	;@2465F
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@24662
@@11:	push	word ptr ds:[611Bh]	;@24667
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@2466B
	mov	ax, 6119h	;@24670
	push	ds	;@24673
	push	ax	;@24674
	lea	ax, [bp-0Ch]	;@24675
	push	ss	;@24678
	push	ax	;@24679
	mov	cx, 9	;@2467A
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@2467D
	mov	ax, word ptr [bp-2]	;@24682
	mov	word ptr ds:[6104h], ax	;@24685
	mov	bx, 3	;@24688
	mov	ax, word ptr ds:[6102h]	;@2468B
	xor	dx, dx	;@2468E
	div	bx	;@24690
	mov	word ptr ds:[6102h], ax	;@24692
	dec	word ptr ds:[6106h]	;@24695
	pop	di	;@24699
	pop	si	;@2469A
	mov	sp, bp	;@2469B
	pop	bp	;@2469D
	dec	bp	;@2469E
	ret	;@2469F
PARSE_DO:	inc	bp	;@246A0
	push	bp	;@246A1
	mov	bp, sp	;@246A2
	sub	sp, 14h	;@246A4
	push	si	;@246A7
	push	di	;@246A8
	mov	byte ptr ds:[6694h], 0	;@246A9
	inc	word ptr ds:[6106h]	;@246AE
	mov	ax, word ptr ds:[6104h]	;@246B2
	mov	word ptr [bp-2], ax	;@246B5
	mov	word ptr ds:[6104h], 2	;@246B8
	mov	dx, 3	;@246BE
	mov	ax, word ptr ds:[6102h]	;@246C1
	imul	dx	;@246C4
	mov	word ptr ds:[6102h], ax	;@246C6
	lea	ax, [bp-0Ch]	;@246C9
	push	ss	;@246CC
	push	ax	;@246CD
	mov	ax, 6119h	;@246CE
	push	ds	;@246D1
	push	ax	;@246D2
	mov	cx, 9	;@246D3
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@246D6
	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@246DB
	mov	word ptr ds:[611Bh], ax	;@246E0
	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@246E3
	mov	word ptr ds:[611Fh], ax	;@246E8
	mov	byte ptr ds:[6121h], 0	;@246EB
	cmp	byte ptr ds:[64BCh], 0	;@246F0
	je	@@1	;@246F5
	mov	bx, word ptr ds:[65B4h]	;@246F7
	mov	es, word ptr ds:[7A46h]	;@246FB
	mov	ax, word ptr es:[bx+10h]	;@246FF
	mov	word ptr ds:[611Dh], ax	;@24703
	mov	ax, word ptr es:[bx+10h]	;@24706
	mov	word ptr ds:[6119h], ax	;@2470A
@@1:	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@2470D
	mov	di, ax	;@24712
	push	di	;@24714
	db	9Ah, 98h, 0, 0D0h, 1	; lcall 0x1d0, 0x98	;@24715
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2471A
	mov	al, 0	;@2471F
	push	ax	;@24721
	call	PARSE_STATEMENT_CPP	;@24722
	push	word ptr ds:[611Fh]	;@24725
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@24729
	cmp	byte ptr ds:[64BCh], 0	;@2472E
	je	@@2	;@24733
	push	word ptr ds:[611Dh]	;@24735
	push	cs	;@24739
	call	L22CB0	;@2473A
@@2:	cmp	word ptr ds:[60DEh], 5Ch	;@2473D
	je	@@3	;@24742
	jmp	@@9	;@24744
@@3:	mov	ax, word ptr ds:[65A1h]	;@24747
	mov	word ptr [bp-12h], ax	;@2474A
	mov	ax, word ptr ds:[65A3h]	;@2474D
	mov	word ptr [bp-10h], ax	;@24750
	mov	ax, word ptr ds:[65A5h]	;@24753
	mov	word ptr [bp-0Eh], ax	;@24756
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@24759
	mov	ax, 1	;@2475E
	push	ax	;@24761
	mov	ax, 3Eh	;@24762
	push	ax	;@24765
	push	ds	;@24766
	mov	ax, 77Bh	;@24767
	push	ax	;@2476A
	db	9Ah, 34h, 0, 0B0h, 3	; lcall 0x3b0, 0x34	;@2476B
	cmp	byte ptr ds:[64BCh], 0	;@24770
	je	@@4	;@24775
	mov	bx, word ptr ds:[65B4h]	;@24777
	mov	es, word ptr ds:[7A46h]	;@2477B
	mov	ax, word ptr es:[bx+10h]	;@2477F
	mov	word ptr [bp-14h], ax	;@24783
@@4:	mov	ax, 2	;@24786
	push	ax	;@24789
	db	9Ah, 20h, 0, 0D0h, 2	; lcall 0x2d0, 0x20	;@2478A
	push	ax	;@2478F
	call	CHECK_CONDITION_EXPR	;@24790
	mov	si, ax	;@24793
	cmp	byte ptr ds:[64BCh], 0	;@24795
	je	@@5	;@2479A
	push	si	;@2479C
	push	word ptr [bp-14h]	;@2479D
	db	9Ah, 5Ch, 0, 0D8h, 2	; lcall 0x2d8, 0x5c	;@247A0
	mov	si, ax	;@247A5
@@5:	push	si	;@247A7
	db	9Ah, 75h, 0, 18h, 3	; lcall 0x318, 0x75	;@247A8
	cmp	ax, 1	;@247AD
	je	@@6	;@247B0
	cmp	ax, 2	;@247B2
	je	@@7	;@247B5
	jmp	short @@8	;@247B7
@@6:	push	di	;@247B9
	lea	ax, [bp-12h]	;@247BA
	mov	dx, ss	;@247BD
	mov	cx, 6	;@247BF
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@247C2
	db	9Ah, 66h, 0, 0D0h, 1	; lcall 0x1d0, 0x66	;@247C7
	mov	al, byte ptr ds:[6121h]	;@247CC
	mov	ah, 0	;@247CF
	neg	ax	;@247D1
	sbb	ax, ax	;@247D3
	inc	ax	;@247D5
	mov	byte ptr ds:[6100h], al	;@247D6
	jmp	short @@8	;@247D9
@@7:	push	si	;@247DB
	push	di	;@247DC
	lea	ax, [bp-12h]	;@247DD
	mov	dx, ss	;@247E0
	mov	cx, 6	;@247E2
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@247E5
	db	9Ah, 75h, 0, 0D0h, 1	; lcall 0x1d0, 0x75	;@247EA
@@8:	mov	ax, 2	;@247EF
	push	ax	;@247F2
	mov	ax, 3Fh	;@247F3
	push	ax	;@247F6
	push	ds	;@247F7
	mov	ax, 77Bh	;@247F8
	push	ax	;@247FB
	db	9Ah, 34h, 0, 0B0h, 3	; lcall 0x3b0, 0x34	;@247FC
	jmp	short @@10	;@24801
@@9:	mov	ax, 0FBh	;@24803
	push	ax	;@24806
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@24807
	mov	byte ptr ds:[6694h], 1	;@2480C
@@10:	push	word ptr ds:[611Bh]	;@24811
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@24815
	cmp	word ptr ds:[60DEh], 7	;@2481A
	jne	@@11	;@2481F
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@24821
	jmp	short @@12	;@24826
@@11:	mov	ax, 40h	;@24828
	push	ax	;@2482B
	push	ds	;@2482C
	mov	ax, 77Bh	;@2482D
	push	ax	;@24830
	xor	ax, ax	;@24831
	xor	dx, dx	;@24833
	push	ax	;@24835
	push	dx	;@24836
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@24837
@@12:	mov	ax, 6119h	;@2483C
	push	ds	;@2483F
	push	ax	;@24840
	lea	ax, [bp-0Ch]	;@24841
	push	ss	;@24844
	push	ax	;@24845
	mov	cx, 9	;@24846
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@24849
	mov	bx, 3	;@2484E
	mov	ax, word ptr ds:[6102h]	;@24851
	xor	dx, dx	;@24854
	div	bx	;@24856
	mov	word ptr ds:[6102h], ax	;@24858
	mov	ax, word ptr [bp-2]	;@2485B
	mov	word ptr ds:[6104h], ax	;@2485E
	dec	word ptr ds:[6106h]	;@24861
	pop	di	;@24865
	pop	si	;@24866
	mov	sp, bp	;@24867
	pop	bp	;@24869
	dec	bp	;@2486A
	ret	;@2486B
PARSE_FOR:	inc	bp	;@2486C
	push	bp	;@2486D
	mov	bp, sp	;@2486E
	sub	sp, 1Ch	;@24870
	push	si	;@24873
	push	di	;@24874
	mov	byte ptr ds:[6694h], 0	;@24875
	inc	word ptr ds:[6106h]	;@2487A
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@2487E
	mov	ax, 1	;@24883
	push	ax	;@24886
	mov	ax, 3Eh	;@24887
	push	ax	;@2488A
	push	ds	;@2488B
	mov	ax, 784h	;@2488C
	push	ax	;@2488F
	db	9Ah, 34h, 0, 0B0h, 3	; lcall 0x3b0, 0x34	;@24890
	lea	ax, [bp-10h]	;@24895
	push	ss	;@24898
	push	ax	;@24899
	mov	ax, 6119h	;@2489A
	push	ds	;@2489D
	push	ax	;@2489E
	mov	cx, 9	;@2489F
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@248A2
	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@248A7
	mov	word ptr ds:[611Bh], ax	;@248AC
	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@248AF
	mov	word ptr ds:[611Fh], ax	;@248B4
	mov	byte ptr ds:[6121h], 0	;@248B7
	cmp	word ptr ds:[60DEh], 7	;@248BC
	jne	@@1	;@248C1
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@248C3
	jmp	short @@3	;@248C8
@@1:	cmp	byte ptr ds:[64BCh], 0	;@248CA
	je	@@2	;@248CF
	push	ds	;@248D1
	mov	ax, 659Eh	;@248D2
	push	ax	;@248D5
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@248D6
	or	al, al	;@248DB
	je	@@2	;@248DD
	call	IS_DECLARATION_AHEAD	;@248DF
	or	al, al	;@248E2
	je	@@2	;@248E4
	mov	byte ptr ds:[6694h], 0	;@248E6
	mov	al, 0	;@248EB
	push	ax	;@248ED
	push	cs	;@248EE
	call	L23146	;@248EF
	jmp	short @@3	;@248F2
@@2:	call	PARSE_EXPRESSION_STATEMENT	;@248F4
@@3:	mov	dx, 3	;@248F7
	mov	ax, word ptr ds:[6102h]	;@248FA
	imul	dx	;@248FD
	mov	word ptr ds:[6102h], ax	;@248FF
	mov	ax, word ptr ds:[65A1h]	;@24902
	mov	word ptr [bp-1Ah], ax	;@24905
	mov	ax, word ptr ds:[65A3h]	;@24908
	mov	word ptr [bp-18h], ax	;@2490B
	mov	ax, word ptr ds:[65A5h]	;@2490E
	mov	word ptr [bp-16h], ax	;@24911
	cmp	byte ptr ds:[64BCh], 0	;@24914
	je	@@4	;@24919
	mov	bx, word ptr ds:[65B4h]	;@2491B
	mov	es, word ptr ds:[7A46h]	;@2491F
	mov	ax, word ptr es:[bx+10h]	;@24923
	mov	word ptr [bp-1Ch], ax	;@24927
@@4:	cmp	word ptr ds:[60DEh], 7	;@2492A
	jne	@@5	;@2492F
	xor	ax, ax	;@24931
	jmp	short @@6	;@24933
@@5:	mov	ax, 2	;@24935
	push	ax	;@24938
	db	9Ah, 20h, 0, 0D0h, 2	; lcall 0x2d0, 0x20	;@24939
	push	ax	;@2493E
	call	CHECK_CONDITION_EXPR	;@2493F
@@6:	mov	si, ax	;@24942
	cmp	byte ptr ds:[64BCh], 0	;@24944
	je	@@7	;@24949
	push	si	;@2494B
	push	word ptr [bp-1Ch]	;@2494C
	db	9Ah, 5Ch, 0, 0D8h, 2	; lcall 0x2d8, 0x5c	;@2494F
	mov	si, ax	;@24954
@@7:	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@24956
	mov	word ptr [bp-12h], ax	;@2495B
	or	si, si	;@2495E
	jne	@@8	;@24960
	mov	ax, 1	;@24962
	jmp	short @@9	;@24965
@@8:	push	si	;@24967
	db	9Ah, 75h, 0, 18h, 3	; lcall 0x318, 0x75	;@24968
@@9:	mov	di, ax	;@2496D
	cmp	di, 2	;@2496F
	jne	@@10	;@24972
	push	si	;@24974
	push	word ptr [bp-12h]	;@24975
	lea	ax, [bp-1Ah]	;@24978
	mov	dx, ss	;@2497B
	mov	cx, 6	;@2497D
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@24980
	db	9Ah, 7Ah, 0, 0D0h, 1	; lcall 0x1d0, 0x7a	;@24985
	jmp	short @@11	;@2498A
@@10:	xor	ax, ax	;@2498C
@@11:	mov	word ptr [bp-4], ax	;@2498E
	cmp	word ptr ds:[60DEh], 7	;@24991
	jne	@@12	;@24996
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@24998
	jmp	short @@13	;@2499D
@@12:	mov	ax, 40h	;@2499F
	push	ax	;@249A2
	push	ds	;@249A3
	mov	ax, 784h	;@249A4
	push	ax	;@249A7
	xor	ax, ax	;@249A8
	xor	dx, dx	;@249AA
	push	ax	;@249AC
	push	dx	;@249AD
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@249AE
@@13:	mov	ax, word ptr ds:[65A1h]	;@249B3
	mov	word ptr [bp-1Ah], ax	;@249B6
	mov	ax, word ptr ds:[65A3h]	;@249B9
	mov	word ptr [bp-18h], ax	;@249BC
	mov	ax, word ptr ds:[65A5h]	;@249BF
	mov	word ptr [bp-16h], ax	;@249C2
	cmp	byte ptr ds:[64BCh], 0	;@249C5
	je	@@14	;@249CA
	mov	bx, word ptr ds:[65B4h]	;@249CC
	mov	es, word ptr ds:[7A46h]	;@249D0
	mov	ax, word ptr es:[bx+10h]	;@249D4
	mov	word ptr [bp-1Ch], ax	;@249D8
@@14:	cmp	word ptr ds:[60DEh], 2	;@249DB
	jne	@@15	;@249E0
	xor	ax, ax	;@249E2
	jmp	short @@16	;@249E4
@@15:	mov	ax, 2	;@249E6
	push	ax	;@249E9
	db	9Ah, 20h, 0, 0D0h, 2	; lcall 0x2d0, 0x20	;@249EA
	push	ax	;@249EF
	push	word ptr ds:[64BAh]	;@249F0
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@249F4
@@16:	mov	si, ax	;@249F9
	cmp	byte ptr ds:[64BCh], 0	;@249FB
	je	@@17	;@24A00
	push	si	;@24A02
	push	word ptr [bp-1Ch]	;@24A03
	db	9Ah, 5Ch, 0, 0D8h, 2	; lcall 0x2d8, 0x5c	;@24A06
	mov	si, ax	;@24A0B
@@17:	or	si, si	;@24A0D
	je	@@18	;@24A0F
	push	si	;@24A11
	db	9Ah, 0ACh, 0, 0D8h, 2	; lcall 0x2d8, 0xac	;@24A12
	or	al, al	;@24A17
	je	@@18	;@24A19
	mov	es, word ptr ds:[83A2h]	;@24A1B
	mov	ax, word ptr es:[si+8]	;@24A1F
	cmp	ax, word ptr ds:[64BAh]	;@24A23
	je	@@18	;@24A27
	mov	ax, 172h	;@24A29
	push	ax	;@24A2C
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@24A2D
@@18:	push	si	;@24A32
	mov	al, 1	;@24A33
	push	ax	;@24A35
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@24A36
	mov	si, ax	;@24A3B
	or	si, si	;@24A3D
	jne	@@19	;@24A3F
	xor	ax, ax	;@24A41
	jmp	short @@20	;@24A43
@@19:	push	si	;@24A45
	lea	ax, [bp-1Ah]	;@24A46
	mov	dx, ss	;@24A49
	mov	cx, 6	;@24A4B
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@24A4E
	db	9Ah, 2Fh, 0, 0D0h, 1	; lcall 0x1d0, 0x2f	;@24A53
@@20:	mov	word ptr [bp-6], ax	;@24A58
	mov	ax, 2	;@24A5B
	push	ax	;@24A5E
	mov	ax, 3Fh	;@24A5F
	push	ax	;@24A62
	push	ds	;@24A63
	mov	ax, 784h	;@24A64
	push	ax	;@24A67
	db	9Ah, 34h, 0, 0B0h, 3	; lcall 0x3b0, 0x34	;@24A68
	mov	ax, word ptr ds:[6104h]	;@24A6D
	mov	word ptr [bp-2], ax	;@24A70
	mov	word ptr ds:[6104h], 2	;@24A73
	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@24A79
	mov	word ptr [bp-14h], ax	;@24A7E
	cmp	di, 1	;@24A81
	je	@@21	;@24A84
	push	word ptr [bp-14h]	;@24A86
	mov	ax, 738h	;@24A89
	mov	dx, ds	;@24A8C
	mov	cx, 6	;@24A8E
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@24A91
	db	9Ah, 66h, 0, 0D0h, 1	; lcall 0x1d0, 0x66	;@24A96
@@21:	or	di, di	;@24A9B
	je	@@22	;@24A9D
	push	word ptr [bp-12h]	;@24A9F
	db	9Ah, 98h, 0, 0D0h, 1	; lcall 0x1d0, 0x98	;@24AA2
@@22:	or	di, di	;@24AA7
	jne	@@23	;@24AA9
	mov	byte ptr ds:[6100h], 1	;@24AAB
@@23:	cmp	byte ptr ds:[64BCh], 0	;@24AB0
	je	@@24	;@24AB5
	mov	bx, word ptr ds:[65B4h]	;@24AB7
	mov	es, word ptr ds:[7A46h]	;@24ABB
	mov	ax, word ptr es:[bx+10h]	;@24ABF
	mov	word ptr ds:[6119h], ax	;@24AC3
	mov	ax, word ptr es:[bx+10h]	;@24AC6
	mov	word ptr ds:[611Dh], ax	;@24ACA
@@24:	mov	al, 0	;@24ACD
	push	ax	;@24ACF
	call	PARSE_STATEMENT_CPP	;@24AD0
	mov	byte ptr ds:[6100h], 0	;@24AD3
	cmp	byte ptr ds:[64BCh], 0	;@24AD8
	je	@@25	;@24ADD
	push	word ptr ds:[611Dh]	;@24ADF
	push	cs	;@24AE3
	call	L22CB0	;@24AE4
@@25:	push	word ptr ds:[611Fh]	;@24AE7
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@24AEB
	push	word ptr [bp-6]	;@24AF0
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@24AF3
	push	word ptr [bp-14h]	;@24AF8
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@24AFB
	mov	ax, di	;@24B00
	cmp	ax, 1	;@24B02
	je	@@26	;@24B05
	cmp	ax, 2	;@24B07
	je	@@27	;@24B0A
	jmp	short @@28	;@24B0C
@@26:	push	word ptr [bp-12h]	;@24B0E
	mov	ax, 738h	;@24B11
	mov	dx, ds	;@24B14
	mov	cx, 6	;@24B16
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@24B19
	db	9Ah, 66h, 0, 0D0h, 1	; lcall 0x1d0, 0x66	;@24B1E
	mov	al, byte ptr ds:[6121h]	;@24B23
	mov	ah, 0	;@24B26
	neg	ax	;@24B28
	sbb	ax, ax	;@24B2A
	inc	ax	;@24B2C
	mov	byte ptr ds:[6100h], al	;@24B2D
	jmp	short @@28	;@24B30
@@27:	push	word ptr [bp-4]	;@24B32
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@24B35
@@28:	push	word ptr ds:[611Bh]	;@24B3A
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@24B3E
	mov	ax, 6119h	;@24B43
	push	ds	;@24B46
	push	ax	;@24B47
	lea	ax, [bp-10h]	;@24B48
	push	ss	;@24B4B
	push	ax	;@24B4C
	mov	cx, 9	;@24B4D
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@24B50
	mov	bx, 3	;@24B55
	mov	ax, word ptr ds:[6102h]	;@24B58
	xor	dx, dx	;@24B5B
	div	bx	;@24B5D
	mov	word ptr ds:[6102h], ax	;@24B5F
	mov	ax, word ptr [bp-2]	;@24B62
	mov	word ptr ds:[6104h], ax	;@24B65
	dec	word ptr ds:[6106h]	;@24B68
	pop	di	;@24B6C
	pop	si	;@24B6D
	mov	sp, bp	;@24B6E
	pop	bp	;@24B70
	dec	bp	;@24B71
	ret	2	;@24B72
PARSE_CONTINUE:	inc	bp	;@24B75
	push	bp	;@24B76
	mov	bp, sp	;@24B77
	cmp	word ptr ds:[6102h], 1	;@24B79
	jne	@@1	;@24B7E
	mov	ax, 77h	;@24B80
	push	ax	;@24B83
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@24B84
	jmp	short @@2	;@24B89
@@1:	mov	byte ptr ds:[6694h], 0	;@24B8B
@@2:	mov	al, byte ptr ds:[64BCh]	;@24B90
	mov	ah, 0	;@24B93
	mov	dl, byte ptr ds:[6100h]	;@24B95
	mov	dh, 0	;@24B99
	neg	dx	;@24B9B
	sbb	dx, dx	;@24B9D
	inc	dx	;@24B9F
	test	ax, dx	;@24BA0
	je	@@3	;@24BA2
	mov	bx, word ptr ds:[65B4h]	;@24BA4
	mov	es, word ptr ds:[7A46h]	;@24BA8
	push	word ptr es:[bx+10h]	;@24BAC
	push	word ptr ds:[611Dh]	;@24BB0
	db	9Ah, 61h, 0, 38h, 2	; lcall 0x238, 0x61	;@24BB4
	push	ax	;@24BB9
	db	9Ah, 93h, 0, 0D0h, 1	; lcall 0x1d0, 0x93	;@24BBA
@@3:	push	word ptr ds:[611Fh]	;@24BBF
	mov	ax, 738h	;@24BC3
	mov	dx, ds	;@24BC6
	mov	cx, 6	;@24BC8
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@24BCB
	db	9Ah, 66h, 0, 0D0h, 1	; lcall 0x1d0, 0x66	;@24BD0
	mov	byte ptr ds:[6100h], 1	;@24BD5
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@24BDA
	mov	ax, 7	;@24BDF
	push	ax	;@24BE2
	mov	ax, 0EAh	;@24BE3
	push	ax	;@24BE6
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@24BE7
	pop	bp	;@24BEC
	dec	bp	;@24BED
	ret	;@24BEE
PARSE_BREAK:	inc	bp	;@24BEF
	push	bp	;@24BF0
	mov	bp, sp	;@24BF1
	cmp	word ptr ds:[6104h], 2	;@24BF3
	jne	@@2	;@24BF8
	mov	byte ptr ds:[6694h], 0	;@24BFA
	cmp	byte ptr ds:[64BCh], 0	;@24BFF
	je	@@1	;@24C04
	mov	al, byte ptr ds:[6100h]	;@24C06
	mov	ah, 0	;@24C09
	or	ax, ax	;@24C0B
	jne	@@1	;@24C0D
	mov	bx, word ptr ds:[65B4h]	;@24C0F
	mov	es, word ptr ds:[7A46h]	;@24C13
	push	word ptr es:[bx+10h]	;@24C17
	push	word ptr ds:[6119h]	;@24C1B
	db	9Ah, 61h, 0, 38h, 2	; lcall 0x238, 0x61	;@24C1F
	push	ax	;@24C24
	db	9Ah, 93h, 0, 0D0h, 1	; lcall 0x1d0, 0x93	;@24C25
@@1:	push	word ptr ds:[611Bh]	;@24C2A
	mov	ax, 738h	;@24C2E
	mov	dx, ds	;@24C31
	mov	cx, 6	;@24C33
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@24C36
	db	9Ah, 66h, 0, 0D0h, 1	; lcall 0x1d0, 0x66	;@24C3B
	mov	byte ptr ds:[6121h], 1	;@24C40
	jmp	short @@6	;@24C45
@@2:	cmp	word ptr ds:[6104h], 1	;@24C47
	jne	@@5	;@24C4C
	mov	byte ptr ds:[6694h], 0	;@24C4E
	cmp	byte ptr ds:[64BCh], 0	;@24C53
	je	@@4	;@24C58
	mov	ax, word ptr ds:[6108h]	;@24C5A
	cmp	ax, word ptr ds:[6106h]	;@24C5D
	jne	@@3	;@24C61
	push	word ptr ds:[610Eh]	;@24C63
	push	cs	;@24C67
	call	L22CB0	;@24C68
	jmp	short @@4	;@24C6B
@@3:	mov	al, byte ptr ds:[6100h]	;@24C6D
	mov	ah, 0	;@24C70
	or	ax, ax	;@24C72
	jne	@@4	;@24C74
	mov	bx, word ptr ds:[65B4h]	;@24C76
	mov	es, word ptr ds:[7A46h]	;@24C7A
	push	word ptr es:[bx+10h]	;@24C7E
	push	word ptr ds:[610Eh]	;@24C82
	db	9Ah, 61h, 0, 38h, 2	; lcall 0x238, 0x61	;@24C86
	push	ax	;@24C8B
	db	9Ah, 93h, 0, 0D0h, 1	; lcall 0x1d0, 0x93	;@24C8C
@@4:	mov	byte ptr ds:[6117h], 1	;@24C91
	mov	byte ptr ds:[6118h], 1	;@24C96
	push	word ptr ds:[6110h]	;@24C9B
	mov	ax, 738h	;@24C9F
	mov	dx, ds	;@24CA2
	mov	cx, 6	;@24CA4
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@24CA7
	db	9Ah, 66h, 0, 0D0h, 1	; lcall 0x1d0, 0x66	;@24CAC
	jmp	short @@6	;@24CB1
@@5:	mov	ax, 71h	;@24CB3
	push	ax	;@24CB6
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@24CB7
@@6:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@24CBC
	mov	byte ptr ds:[6100h], 1	;@24CC1
	mov	ax, 7	;@24CC6
	push	ax	;@24CC9
	mov	ax, 0EAh	;@24CCA
	push	ax	;@24CCD
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@24CCE
	pop	bp	;@24CD3
	dec	bp	;@24CD4
	ret	;@24CD5
PARSE_RETURN:	inc	bp	;@24CD6
	push	bp	;@24CD7
	mov	bp, sp	;@24CD8
	sub	sp, 0Ch	;@24CDA
	push	si	;@24CDD
	push	di	;@24CDE
	mov	byte ptr ds:[6694h], 0	;@24CDF
	mov	ax, word ptr ds:[65A1h]	;@24CE4
	mov	word ptr [bp-0Ch], ax	;@24CE7
	mov	ax, word ptr ds:[65A3h]	;@24CEA
	mov	word ptr [bp-0Ah], ax	;@24CED
	mov	ax, word ptr ds:[65A5h]	;@24CF0
	mov	word ptr [bp-8], ax	;@24CF3
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@24CF6
	mov	bx, word ptr ds:[60FAh]	;@24CFB
	mov	es, word ptr ds:[65B6h]	;@24CFF
	mov	di, word ptr es:[bx+7]	;@24D03
	mov	bx, word ptr ds:[60DEh]	;@24D07
	shl	bx, 1	;@24D0B
	mov	ax, word ptr ds:[6616h]	;@24D0D
	test	word ptr [bx+7D3h], ax	;@24D10
	jne	@@1	;@24D14
	jmp	@@13	;@24D16
@@1:	cmp	di, word ptr ds:[64BAh]	;@24D19
	jne	@@4	;@24D1D
	cmp	byte ptr ds:[64BCh], 0	;@24D1F
	je	@@2	;@24D24
	mov	ax, 0E2h	;@24D26
	jmp	short @@3	;@24D29
@@2:	mov	ax, 179h	;@24D2B
@@3:	push	ax	;@24D2E
	push	word ptr ds:[60F8h]	;@24D2F
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@24D33
	push	dx	;@24D38
	push	ax	;@24D39
	xor	ax, ax	;@24D3A
	xor	dx, dx	;@24D3C
	push	ax	;@24D3E
	push	dx	;@24D3F
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@24D40
	jmp	short @@6	;@24D45
@@4:	cmp	word ptr ds:[612Ch], 1	;@24D47
	jne	@@5	;@24D4C
	mov	ax, 0E2h	;@24D4E
	jmp	@@3	;@24D51
@@5:	mov	byte ptr ds:[6143h], 1	;@24D53
@@6:	mov	ax, 7	;@24D58
	push	ax	;@24D5B
	db	9Ah, 20h, 0, 0D0h, 2	; lcall 0x2d0, 0x20	;@24D5C
	mov	si, ax	;@24D61
	cmp	byte ptr ds:[64BCh], 0	;@24D63
	je	@@7	;@24D68
	mov	al, byte ptr ds:[6100h]	;@24D6A
	mov	ah, 0	;@24D6D
	or	ax, ax	;@24D6F
	jne	@@7	;@24D71
	mov	bx, word ptr ds:[65B4h]	;@24D73
	mov	es, word ptr ds:[7A46h]	;@24D77
	push	word ptr es:[bx+10h]	;@24D7B
	mov	bx, word ptr ds:[65DCh]	;@24D7F
	push	word ptr es:[bx+10h]	;@24D83
	db	9Ah, 61h, 0, 38h, 2	; lcall 0x238, 0x61	;@24D87
	mov	word ptr [bp-4], ax	;@24D8C
	jmp	short @@8	;@24D8F
@@7:	mov	word ptr [bp-4], 0	;@24D91
@@8:	push	word ptr ds:[60F8h]	;@24D96
	db	9Ah, 2Ah, 0, 0, 3	; lcall 0x300, 0x2a	;@24D9A
	mov	word ptr [bp-6], ax	;@24D9F
	cmp	word ptr [bp-4], 0	;@24DA2
	jne	@@9	;@24DA6
	jmp	@@11	;@24DA8
@@9:	mov	es, word ptr ds:[65B6h]	;@24DAB
	mov	bx, word ptr es:[di]	;@24DAF
	test	byte ptr [bx+9EAh], 40h	;@24DB2
	je	@@10	;@24DB7
	mov	ax, 5Fh	;@24DB9
	push	ax	;@24DBC
	push	word ptr [bp-6]	;@24DBD
	push	si	;@24DC0
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@24DC1
	mov	si, ax	;@24DC6
	mov	es, word ptr ds:[83A2h]	;@24DC8
	mov	word ptr es:[si+8], di	;@24DCC
	push	si	;@24DD0
	push	word ptr [bp-4]	;@24DD1
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@24DD4
	mov	si, ax	;@24DD9
	jmp	short @@12	;@24DDB
@@10:	push	di	;@24DDD
	db	9Ah, 0C0h, 0, 0D8h, 2	; lcall 0x2d8, 0xc0	;@24DDE
	push	ax	;@24DE3
	db	9Ah, 93h, 0, 0D8h, 2	; lcall 0x2d8, 0x93	;@24DE4
	mov	word ptr [bp-2], ax	;@24DE9
	mov	ax, 5	;@24DEC
	push	ax	;@24DEF
	push	word ptr [bp-2]	;@24DF0
	push	si	;@24DF3
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@24DF4
	push	ax	;@24DF9
	push	word ptr [bp-4]	;@24DFA
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@24DFD
	mov	si, ax	;@24E02
	mov	ax, 5Fh	;@24E04
	push	ax	;@24E07
	push	word ptr [bp-6]	;@24E08
	push	word ptr [bp-2]	;@24E0B
	db	9Ah, 66h, 0, 0D8h, 2	; lcall 0x2d8, 0x66	;@24E0E
	push	ax	;@24E13
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@24E14
	mov	word ptr [bp-2], ax	;@24E19
	mov	bx, word ptr [bp-2]	;@24E1C
	mov	es, word ptr ds:[83A2h]	;@24E1F
	mov	word ptr es:[bx+8], di	;@24E23
	push	si	;@24E27
	push	word ptr [bp-2]	;@24E28
	db	9Ah, 25h, 0, 0D8h, 2	; lcall 0x2d8, 0x25	;@24E2B
	mov	si, ax	;@24E30
	jmp	short @@12	;@24E32
@@11:	mov	ax, 5Fh	;@24E34
	push	ax	;@24E37
	push	word ptr [bp-6]	;@24E38
	push	si	;@24E3B
	db	9Ah, 0BBh, 0, 0D8h, 2	; lcall 0x2d8, 0xbb	;@24E3C
	mov	si, ax	;@24E41
	mov	es, word ptr ds:[83A2h]	;@24E43
	mov	word ptr es:[si+8], di	;@24E47
@@12:	push	si	;@24E4B
	push	word ptr ds:[64BAh]	;@24E4C
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@24E50
	push	ax	;@24E55
	mov	al, 0	;@24E56
	jmp	@@23	;@24E58
@@13:	mov	byte ptr ds:[6144h], 1	;@24E5B
	cmp	word ptr ds:[612Ch], 1	;@24E60
	je	@@14	;@24E65
	cmp	word ptr ds:[612Ch], 2	;@24E67
	jne	@@15	;@24E6C
@@14:	jmp	short @@19	;@24E6E
@@15:	cmp	di, word ptr ds:[64BAh]	;@24E70
	je	@@19	;@24E74
	mov	al, byte ptr ds:[6145h]	;@24E76
	mov	ah, 0	;@24E79
	or	ax, ax	;@24E7B
	jne	@@18	;@24E7D
	cmp	byte ptr ds:[64BCh], 0	;@24E7F
	je	@@16	;@24E84
	mov	ax, 0E8h	;@24E86
	jmp	short @@17	;@24E89
@@16:	mov	ax, 16Fh	;@24E8B
@@17:	push	ax	;@24E8E
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@24E8F
@@18:	jmp	short @@19	;@24E94
@@19:	xor	si, si	;@24E96
	cmp	word ptr ds:[612Ch], 2	;@24E98
	je	@@20	;@24E9D
	cmp	word ptr ds:[612Ch], 1	;@24E9F
	jne	@@21	;@24EA4
@@20:	mov	bx, word ptr ds:[65B4h]	;@24EA6
	mov	es, word ptr ds:[7A46h]	;@24EAA
	push	word ptr es:[bx+10h]	;@24EAE
	mov	bx, word ptr ds:[60FEh]	;@24EB2
	push	word ptr es:[bx+10h]	;@24EB6
	db	9Ah, 61h, 0, 38h, 2	; lcall 0x238, 0x61	;@24EBA
	push	ax	;@24EBF
	db	9Ah, 93h, 0, 0D0h, 1	; lcall 0x1d0, 0x93	;@24EC0
	push	word ptr ds:[6138h]	;@24EC5
	mov	ax, 738h	;@24EC9
	mov	dx, ds	;@24ECC
	mov	cx, 6	;@24ECE
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@24ED1
	db	9Ah, 66h, 0, 0D0h, 1	; lcall 0x1d0, 0x66	;@24ED6
	jmp	short @@24	;@24EDB
@@21:	cmp	byte ptr ds:[64BCh], 0	;@24EDD
	je	@@22	;@24EE2
	mov	bx, word ptr ds:[65B4h]	;@24EE4
	mov	es, word ptr ds:[7A46h]	;@24EE8
	push	word ptr es:[bx+10h]	;@24EEC
	mov	bx, word ptr ds:[65DCh]	;@24EF0
	push	word ptr es:[bx+10h]	;@24EF4
	db	9Ah, 61h, 0, 38h, 2	; lcall 0x238, 0x61	;@24EF8
	push	ax	;@24EFD
	db	9Ah, 93h, 0, 0D0h, 1	; lcall 0x1d0, 0x93	;@24EFE
@@22:	push	si	;@24F03
	push	word ptr ds:[64BAh]	;@24F04
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@24F08
	push	ax	;@24F0D
	mov	al, 1	;@24F0E
@@23:	push	ax	;@24F10
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@24F11
	mov	si, ax	;@24F16
	push	si	;@24F18
	lea	ax, [bp-0Ch]	;@24F19
	mov	dx, ss	;@24F1C
	mov	cx, 6	;@24F1E
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@24F21
	db	9Ah, 84h, 0, 0D0h, 1	; lcall 0x1d0, 0x84	;@24F26
@@24:	mov	ax, 7	;@24F2B
	push	ax	;@24F2E
	mov	ax, 0EAh	;@24F2F
	push	ax	;@24F32
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@24F33
	mov	byte ptr ds:[6100h], 1	;@24F38
	mov	byte ptr ds:[6145h], 0	;@24F3D
	pop	di	;@24F42
	pop	si	;@24F43
	mov	sp, bp	;@24F44
	pop	bp	;@24F46
	dec	bp	;@24F47
	ret	;@24F48
REPORT_UNREACHABLE_CODE:	inc	bp	;@24F49
	push	bp	;@24F4A
	mov	bp, sp	;@24F4B
	cmp	byte ptr ds:[6100h], 0	;@24F4D
	je	@@1	;@24F52
	mov	ax, 176h	;@24F54
	push	ax	;@24F57
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@24F58
	mov	byte ptr ds:[6100h], 0	;@24F5D
@@1:	pop	bp	;@24F62
	dec	bp	;@24F63
	ret	;@24F64
PARSE_STATEMENT_CPP:	inc	bp	;@24F65
	push	bp	;@24F66
	mov	bp, sp	;@24F67
	call	PARSE_LABELS	;@24F69
	cmp	byte ptr ds:[64BCh], 0	;@24F6C
	je	@@1	;@24F71
	cmp	word ptr ds:[60DEh], 36h	;@24F73
	jne	@@1	;@24F78
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@24F7A
	cmp	word ptr ds:[847Ch], 34h	;@24F7F
	jne	@@1	;@24F84
	mov	ax, 10Fh	;@24F86
	push	ax	;@24F89
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@24F8A
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@24F8F
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@24F94
@@1:	push	ds	;@24F99
	mov	ax, 659Eh	;@24F9A
	push	ax	;@24F9D
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@24F9E
	or	al, al	;@24FA3
	je	@@5	;@24FA5
	mov	al, byte ptr ds:[64BCh]	;@24FA7
	mov	ah, 0	;@24FAA
	or	ax, ax	;@24FAC
	je	@@2	;@24FAE
	call	IS_DECLARATION_AHEAD	;@24FB0
	or	al, al	;@24FB3
	je	@@5	;@24FB5
@@2:	mov	byte ptr ds:[6694h], 0	;@24FB7
	mov	al, byte ptr [bp+4]	;@24FBC
	mov	ah, 0	;@24FBF
	or	ax, ax	;@24FC1
	je	@@3	;@24FC3
	mov	al, byte ptr ds:[64BCh]	;@24FC5
	mov	ah, 0	;@24FC8
	or	ax, ax	;@24FCA
	jne	@@4	;@24FCC
	mov	bx, word ptr ds:[65B4h]	;@24FCE
	mov	es, word ptr ds:[7A46h]	;@24FD2
	mov	ax, word ptr es:[bx+0Eh]	;@24FD6
	cmp	ax, word ptr ds:[6126h]	;@24FDA
	jb	@@4	;@24FDE
@@3:	mov	ax, 0A2h	;@24FE0
	push	ax	;@24FE3
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@24FE4
@@4:	mov	al, 0	;@24FE9
	push	ax	;@24FEB
	push	cs	;@24FEC
	call	L23146	;@24FED
	jmp	@@8	;@24FF0
@@5:	mov	bx, word ptr ds:[65B4h]	;@24FF3
	mov	es, word ptr ds:[7A46h]	;@24FF7
	mov	ax, word ptr ds:[6126h]	;@24FFB
	mov	word ptr es:[bx+0Eh], ax	;@24FFE
	mov	bx, word ptr ds:[60DEh]	;@25002
	dec	bx	;@25006
	cmp	bx, 71h	;@25007
	ja	@@7	;@2500A
	shl	bx, 1	;@2500C
	jmp	word ptr cs:[bx+23F9h]	;@2500E
	call	REPORT_UNREACHABLE_CODE	;@25013
	db	9Ah, 2Fh, 0, 0A8h, 3	; lcall 0x3a8, 0x2f	;@25016
	mov	word ptr ds:[847Ch], 82h	;@2501B
@@6:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@25021
	jmp	short @@8	;@25026
	jmp	@@6	;@25028
	call	REPORT_UNREACHABLE_CODE	;@2502A
	call	PARSE_GOTO	;@2502D
	jmp	short @@8	;@25030
	call	PARSE_COMPOUND_STATEMENT	;@25032
	jmp	short @@8	;@25035
	call	REPORT_UNREACHABLE_CODE	;@25037
	call	PARSE_IF_STATEMENT	;@2503A
	jmp	short @@8	;@2503D
	call	REPORT_MISPLACED_ELSE	;@2503F
	jmp	short @@8	;@25042
	call	REPORT_UNREACHABLE_CODE	;@25044
	call	PARSE_SWITCH	;@25047
	jmp	short @@8	;@2504A
	call	REPORT_UNREACHABLE_CODE	;@2504C
	call	PARSE_WHILE	;@2504F
	jmp	short @@8	;@25052
	call	REPORT_UNREACHABLE_CODE	;@25054
	call	PARSE_DO	;@25057
	jmp	short @@8	;@2505A
	call	REPORT_UNREACHABLE_CODE	;@2505C
	mov	al, byte ptr [bp+4]	;@2505F
	push	ax	;@25062
	call	PARSE_FOR	;@25063
	jmp	short @@8	;@25066
	call	REPORT_UNREACHABLE_CODE	;@25068
	call	PARSE_CONTINUE	;@2506B
	jmp	short @@8	;@2506E
	call	REPORT_UNREACHABLE_CODE	;@25070
	call	PARSE_BREAK	;@25073
	jmp	short @@8	;@25076
	call	REPORT_UNREACHABLE_CODE	;@25078
	call	PARSE_RETURN	;@2507B
	jmp	short @@8	;@2507E
	call	REPORT_UNREACHABLE_CODE	;@25080
	call	PARSE_EXPRESSION_STATEMENT	;@25083
	jmp	short @@8	;@25086
@@7:	mov	ax, 0ECh	;@25088
	push	ax	;@2508B
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@2508C
	mov	byte ptr ds:[6694h], 1	;@25091
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@25096
	mov	ax, 7	;@2509B
	push	ax	;@2509E
	db	9Ah, 20h, 0, 88h, 2	; lcall 0x288, 0x20	;@2509F
@@8:	pop	bp	;@250A4
	dec	bp	;@250A5
	ret	2	;@250A6
	db	0D0h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 82h, 23h, 0D8h, '#x#'	;@250A9
	db	0D8h, 23h, 0D0h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h
	db	0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h
	db	0D8h, 23h, 0D8h, 23h, 0D0h, 23h, 0D0h, 23h, 0D0h, 23h, 0D8h, 23h
	db	0D8h, 23h, 0D0h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h
	db	0D8h, 23h, 0D0h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h
	db	0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D0h, 23h, 0D0h, 23h
	db	0D0h, 23h, 0D0h, 23h, 0D0h, 23h, 0D8h, 23h, 0D8h, 23h, 0D0h, 23h
	db	0D0h, 23h, 0D0h, 23h, 0D0h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h
	db	0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D0h, 23h, 0D0h, 23h, 0D8h, 23h
	db	0D8h, 23h, 0D0h, 23h, 0D0h, 23h, 0D0h, 23h, 0D8h, 23h, 0D8h, 23h
	db	0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h
	db	0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h
	db	0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h, 0D8h, 23h
	db	0D8h, '#c#z#', 87h, 23h, 8Fh, 23h, 0ACh, 23h, 9Ch, 23h, 0A4h, 23h
	db	94h, 23h, 0C8h, 23h, 0C0h, 23h, 0B8h, 23h, 0D0h, 23h, 0D0h, 23h
	db	0D8h, 23h, 0D0h, 23h, 0D8h, 23h, 0D0h, 23h, 0D8h, 23h, 0D0h, 23h
	db	0D8h, 23h, 0D8h, 23h, 0D0h, 23h, 0D0h, 23h, 0D8h, 23h, 0D8h, 23h
	db	0D8h, 23h, 0D8h, 23h, 0D0h, 23h
L2518D:	push	bp	;@2518D
	mov	bp, sp	;@2518E
	dec	sp	;@25190
	dec	sp	;@25191
	mov	ax, word ptr ds:[6112h]	;@25192
	mov	word ptr [bp-2], ax	;@25195
	jmp	short @@2	;@25198
@@1:	mov	al, 1	;@2519A
	push	ax	;@2519C
	call	PARSE_STATEMENT_CPP	;@2519D
@@2:	mov	bx, word ptr ds:[60DEh]	;@251A0
	shl	bx, 1	;@251A4
	test	word ptr [bx+7D3h], 100h	;@251A6
	jne	@@1	;@251AC
	mov	bx, word ptr ds:[60DEh]	;@251AE
	shl	bx, 1	;@251B2
	test	word ptr [bx+7D3h], 8	;@251B4
	jne	@@1	;@251BA
	mov	bx, word ptr ds:[60DEh]	;@251BC
	shl	bx, 1	;@251C0
	test	word ptr [bx+7D3h], 10h	;@251C2
	je	@@3	;@251C8
	mov	ax, 31h	;@251CA
	push	ax	;@251CD
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@251CE
	mov	byte ptr ds:[6694h], 1	;@251D3
	mov	ax, 7	;@251D8
	jmp	short @@4	;@251DB
@@3:	cmp	word ptr ds:[60DEh], 6	;@251DD
	je	@@5	;@251E2
	mov	ax, 1Dh	;@251E4
	push	ax	;@251E7
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@251E8
	mov	byte ptr ds:[6694h], 1	;@251ED
	mov	ax, 6	;@251F2
@@4:	push	ax	;@251F5
	db	9Ah, 20h, 0, 88h, 2	; lcall 0x288, 0x20	;@251F6
@@5:	mov	bx, word ptr ds:[60DEh]	;@251FB
	shl	bx, 1	;@251FF
	test	word ptr [bx+7D3h], 100h	;@25201
	jne	@@2	;@25207
	mov	bx, word ptr ds:[60DEh]	;@25209
	shl	bx, 1	;@2520D
	test	word ptr [bx+7D3h], 8	;@2520F
	jne	@@2	;@25215
	mov	ax, word ptr [bp-2]	;@25217
	mov	word ptr ds:[6112h], ax	;@2521A
	mov	sp, bp	;@2521D
	pop	bp	;@2521F
	retf	;@25220
PARSE_COMPOUND_STATEMENT:	inc	bp	;@25221
	push	bp	;@25222
	mov	bp, sp	;@25223
	mov	ax, 5	;@25225
	push	ax	;@25228
	mov	ax, 0D8h	;@25229
	push	ax	;@2522C
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@2522D
	inc	word ptr ds:[6126h]	;@25232
	push	cs	;@25236
	call	L2518D	;@25237
	mov	bx, word ptr ds:[65B4h]	;@2523A
	mov	es, word ptr ds:[7A46h]	;@2523E
	mov	ax, word ptr es:[bx+2]	;@25242
	cmp	ax, word ptr ds:[6126h]	;@25246
	jne	@@2	;@2524A
	cmp	byte ptr ds:[64BCh], 0	;@2524C
	je	@@1	;@25251
	mov	bx, word ptr es:[bx]	;@25253
	push	word ptr es:[bx+10h]	;@25256
	push	cs	;@2525A
	call	L22CB0	;@2525B
@@1:	db	9Ah, 34h, 0, 0D0h, 1	; lcall 0x1d0, 0x34	;@2525E
	mov	al, 0	;@25263
	push	ax	;@25265
	db	9Ah, 75h, 0, 28h, 3	; lcall 0x328, 0x75	;@25266
@@2:	mov	ax, 6	;@2526B
	push	ax	;@2526E
	mov	ax, 1Dh	;@2526F
	push	ax	;@25272
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@25273
	dec	word ptr ds:[6126h]	;@25278
	pop	bp	;@2527C
	dec	bp	;@2527D
	ret	;@2527E
	push	bp	;@2527F
	mov	bp, sp	;@25280
	cmp	byte ptr ds:[64BCh], 0	;@25282
	je	@@3	;@25287
	push	word ptr ds:[6482h]	;@25289
	db	9Ah, 0CAh, 0, 28h, 3	; lcall 0x328, 0xca	;@2528D
	mov	word ptr ds:[612Eh], ax	;@25292
@@3:	mov	ax, 5	;@25295
	push	ax	;@25298
	mov	ax, 0D8h	;@25299
	push	ax	;@2529C
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@2529D
	inc	word ptr ds:[6126h]	;@252A2
	db	9Ah, 57h, 0, 0D0h, 1	; lcall 0x1d0, 0x57	;@252A6
	mov	word ptr ds:[6138h], ax	;@252AB
	push	word ptr ds:[6138h]	;@252AE
	db	9Ah, 52h, 0, 0D0h, 1	; lcall 0x1d0, 0x52	;@252B2
	push	cs	;@252B7
	call	L2518D	;@252B8
	cmp	byte ptr ds:[64BCh], 0	;@252BB
	je	@@4	;@252C0
	mov	bx, word ptr ds:[60F8h]	;@252C2
	mov	es, word ptr ds:[662Ch]	;@252C6
	mov	ax, word ptr es:[bx+2]	;@252CA
	cmp	ax, word ptr ds:[65D6h]	;@252CE
	jne	@@4	;@252D2
	cmp	word ptr ds:[6654h], 0	;@252D4
	je	@@7	;@252D9
@@4:	mov	bx, word ptr ds:[60FAh]	;@252DB
	mov	es, word ptr ds:[65B6h]	;@252DF
	mov	ax, word ptr es:[bx+7]	;@252E3
	cmp	ax, word ptr ds:[64BAh]	;@252E7
	je	@@7	;@252EB
	mov	al, byte ptr ds:[6143h]	;@252ED
	mov	ah, 0	;@252F0
	or	ax, ax	;@252F2
	jne	@@7	;@252F4
	mov	al, byte ptr ds:[6144h]	;@252F6
	mov	ah, 0	;@252F9
	or	ax, ax	;@252FB
	jne	@@7	;@252FD
	mov	al, byte ptr ds:[6145h]	;@252FF
	mov	ah, 0	;@25302
	or	ax, ax	;@25304
	jne	@@7	;@25306
	cmp	byte ptr ds:[64BCh], 0	;@25308
	je	@@5	;@2530D
	mov	ax, 0E8h	;@2530F
	jmp	short @@6	;@25312
@@5:	mov	ax, 16Fh	;@25314
@@6:	push	ax	;@25317
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@25318
@@7:	cmp	byte ptr ds:[6143h], 0	;@2531D
	je	@@8	;@25322
	cmp	byte ptr ds:[6144h], 0	;@25324
	je	@@8	;@25329
	mov	ax, 157h	;@2532B
	push	ax	;@2532E
	push	word ptr ds:[60F8h]	;@2532F
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@25333
	push	dx	;@25338
	push	ax	;@25339
	xor	ax, ax	;@2533A
	xor	dx, dx	;@2533C
	push	ax	;@2533E
	push	dx	;@2533F
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@25340
@@8:	mov	byte ptr ds:[6145h], 0	;@25345
	push	cs	;@2534A
	call	L23AB8	;@2534B
	pop	bp	;@2534E
	retf	;@2534F
O064	ends
	end
