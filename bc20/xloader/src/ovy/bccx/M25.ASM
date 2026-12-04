	.286p
	locals

G4B95B	segment byte public 'CODE'
	db	0FEh, 3, 0F3h, 3, 0EAh, 3, 0E4h, 3, 0D7h, 3, 0C9h, 3, 8Eh, 3, 86h	;@4B95B
	db	3, 5Ah, 3, 43h, 3, 24h, 3, 7Ah, 2, 70h, 2, 65h, 2, 25h, 2, 16h
	db	2, 0F6h, 1, 0C1h, 1, 0B3h, 1, 0A6h, 1, 9Ah, 1, 69h, 1, 0F1h, 0
	db	0E9h, 0, 93h, 0, 73h, 0, 68h, 0, 50h, 0, 21h, 7, 16h, 7, 0F2h
	db	6, 0ECh, 6, 0D8h, 6, 0D0h, 6, 0C5h, 6, 0ACh, 6, 64h, 6, 56h, 6
	db	4Ah, 6, 1Ch, 6, 7, 6, 65h, 4, 5Bh, 4, 43h, 4, 2Dh, 4, 24h, 4, 8
	db	4, 0, 0, 0, 0, 0, 0, 0
G4B95B	ends

O115	segment para public 'CODE'
	assume	cs:O115
L4B9C0:	push	bp	;@4B9C0
	mov	bp, sp	;@4B9C1
	dec	sp	;@4B9C3
	dec	sp	;@4B9C4
	push	si	;@4B9C5
	push	di	;@4B9C6
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@4B9C7
	mov	word ptr ds:[8538h], 0	;@4B9CC
	xor	si, si	;@4B9D2
	jmp	short @@6	;@4B9D4
@@1:	push	si	;@4B9D6
	db	9Ah, 6Bh, 0, 28h, 3	; lcall 0x328, 0x6b	;@4B9D7
	mov	di, ax	;@4B9DC
	mov	es, word ptr ds:[662Ch]	;@4B9DE
	mov	al, byte ptr es:[di+7]	;@4B9E2
	mov	ah, 0	;@4B9E6
	sar	ax, 1	;@4B9E8
	sar	ax, 1	;@4B9EA
	sar	ax, 1	;@4B9EC
	cmp	ax, 2	;@4B9EE
	jne	@@4	;@4B9F1
	mov	es, word ptr ds:[65DEh]	;@4B9F3
	test	word ptr es:[si+8], 100h	;@4B9F7
	je	@@2	;@4B9FD
	jmp	short @@5	;@4B9FF
@@2:	mov	es, word ptr ds:[662Ch]	;@4BA01
	test	byte ptr es:[di+6], 6	;@4BA05
	jne	@@3	;@4BA0A
	mov	es, word ptr ds:[65DEh]	;@4BA0C
	test	word ptr es:[si+8], 80h	;@4BA10
	je	@@6	;@4BA16
@@3:	push	si	;@4BA18
	call	ADD_EXTDEF_ENTRY	;@4BA19
	mov	word ptr [bp-2], ax	;@4BA1C
	jmp	short @@6	;@4BA1F
@@4:	mov	es, word ptr ds:[662Ch]	;@4BA21
	mov	al, byte ptr es:[di+7]	;@4BA25
	mov	ah, 0	;@4BA29
	sar	ax, 1	;@4BA2B
	sar	ax, 1	;@4BA2D
	sar	ax, 1	;@4BA2F
	cmp	ax, 3	;@4BA31
	jne	@@6	;@4BA34
	mov	es, word ptr ds:[65DEh]	;@4BA36
	test	word ptr es:[si+8], 100h	;@4BA3A
	je	@@6	;@4BA40
@@5:	push	si	;@4BA42
	call	EMIT_FUNCTION_DEBUG_RECORD	;@4BA43
@@6:	add	si, 0Ah	;@4BA46
	cmp	si, word ptr ds:[65E2h]	;@4BA49
	jb	@@1	;@4BA4D
	test	word ptr ds:[88EEh], 2	;@4BA4F
	je	@@8	;@4BA55
	cmp	word ptr ds:[8538h], 0B0h	;@4BA57
	jne	@@7	;@4BA5D
	mov	al, byte ptr [bp-2]	;@4BA5F
	push	ax	;@4BA62
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@4BA63
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@4BA68
@@7:	push	ds	;@4BA6D
	mov	ax, 2AC0h	;@4BA6E
	push	ax	;@4BA71
	db	9Ah, 25h, 0, 80h, 4	; lcall 0x480, 0x25	;@4BA72
	mov	al, 0	;@4BA77
	push	ax	;@4BA79
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@4BA7A
	mov	al, 8Ch	;@4BA7F
	jmp	short @@9	;@4BA81
@@8:	cmp	word ptr ds:[8538h], 0	;@4BA83
	je	@@10	;@4BA88
	mov	al, byte ptr ds:[8538h]	;@4BA8A
@@9:	push	ax	;@4BA8D
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@4BA8E
@@10:	xor	si, si	;@4BA93
	jmp	@@16	;@4BA95
@@11:	push	si	;@4BA98
	db	9Ah, 6Bh, 0, 28h, 3	; lcall 0x328, 0x6b	;@4BA99
	mov	di, ax	;@4BA9E
	mov	es, word ptr ds:[662Ch]	;@4BAA0
	mov	al, byte ptr es:[di+7]	;@4BAA4
	mov	ah, 0	;@4BAA8
	sar	ax, 1	;@4BAAA
	sar	ax, 1	;@4BAAC
	sar	ax, 1	;@4BAAE
	cmp	ax, 1	;@4BAB0
	je	@@12	;@4BAB3
	cmp	ax, 3	;@4BAB5
	je	@@13	;@4BAB8
	jmp	@@16	;@4BABA
@@12:	push	si	;@4BABD
	xor	ax, ax	;@4BABE
	push	ax	;@4BAC0
	call	EMIT_PUBDEF_RECORD	;@4BAC1
	jmp	short @@16	;@4BAC4
@@13:	mov	es, word ptr ds:[662Ch]	;@4BAC6
	test	byte ptr es:[di+6], 20h	;@4BACA
	je	@@14	;@4BACF
	mov	al, byte ptr es:[di+6]	;@4BAD1
	mov	ah, 0	;@4BAD5
	test	ax, 4	;@4BAD7
	je	@@16	;@4BADA
@@14:	push	si	;@4BADC
	call	dword ptr ds:[8350h]	;@4BADD
	or	ax, ax	;@4BAE1
	jne	@@15	;@4BAE3
	push	si	;@4BAE5
	push	word ptr ds:[88E4h]	;@4BAE6
	call	dword ptr ds:[835Ch]	;@4BAEA
	push	si	;@4BAEE
	push	si	;@4BAEF
	call	dword ptr ds:[8334h]	;@4BAF0
	add	ax, word ptr [bp+6]	;@4BAF4
	push	ax	;@4BAF7
	call	dword ptr ds:[8358h]	;@4BAF8
@@15:	mov	al, byte ptr ds:[1729h]	;@4BAFC
	or	al, byte ptr ds:[1796h]	;@4BAFF
	je	@@16	;@4BB03
	mov	es, word ptr ds:[662Ch]	;@4BB05
	mov	bx, word ptr es:[di+4]	;@4BB09
	mov	es, word ptr ds:[65B6h]	;@4BB0D
	cmp	word ptr es:[bx], 12h	;@4BB11
	jne	@@16	;@4BB15
	mov	es, word ptr ds:[662Ch]	;@4BB17
	mov	bx, word ptr es:[di+4]	;@4BB1B
	mov	es, word ptr ds:[65B6h]	;@4BB1F
	test	byte ptr es:[bx+0Ch], 1	;@4BB23
	je	@@16	;@4BB28
	mov	es, word ptr ds:[662Ch]	;@4BB2A
	test	word ptr es:[di+0Ah], 8	;@4BB2E
	je	@@16	;@4BB34
	push	si	;@4BB36
	mov	ax, 1	;@4BB37
	push	ax	;@4BB3A
	call	EMIT_PUBDEF_RECORD	;@4BB3B
@@16:	add	si, 0Ah	;@4BB3E
	cmp	si, word ptr ds:[65E2h]	;@4BB41
	jae	@@17	;@4BB45
	jmp	@@11	;@4BB47
@@17:	cmp	byte ptr ds:[1720h], 0	;@4BB4A
	je	@@18	;@4BB4F
	db	9Ah, 43h, 0, 0D0h, 3	; lcall 0x3d0, 0x43	;@4BB51
@@18:	pop	di	;@4BB56
	pop	si	;@4BB57
	mov	sp, bp	;@4BB58
	pop	bp	;@4BB5A
	retf	2	;@4BB5B
EMIT_FUNCTION_DEBUG_RECORD:	inc	bp	;@4BB5E
	push	bp	;@4BB5F
	mov	bp, sp	;@4BB60
	push	si	;@4BB62
	push	di	;@4BB63
	push	word ptr [bp+4]	;@4BB64
	db	9Ah, 6Bh, 0, 28h, 3	; lcall 0x328, 0x6b	;@4BB67
	mov	si, ax	;@4BB6C
	mov	es, word ptr ds:[662Ch]	;@4BB6E
	mov	di, word ptr es:[si+4]	;@4BB72
	mov	al, byte ptr es:[si+7]	;@4BB76
	mov	ah, 0	;@4BB7A
	sar	ax, 1	;@4BB7C
	sar	ax, 1	;@4BB7E
	sar	ax, 1	;@4BB80
	cmp	ax, 3	;@4BB82
	jne	@@1	;@4BB85
	test	byte ptr es:[si+6], 20h	;@4BB87
	je	@@1	;@4BB8C
	mov	al, byte ptr es:[si+6]	;@4BB8E
	mov	ah, 0	;@4BB92
	test	ax, 4	;@4BB94
	jne	@@1	;@4BB97
	jmp	@@10	;@4BB99
@@1:	cmp	word ptr ds:[8538h], 0	;@4BB9C
	je	@@2	;@4BBA1
	mov	al, byte ptr ds:[8538h]	;@4BBA3
	push	ax	;@4BBA6
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@4BBA7
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@4BBAC
@@2:	cmp	byte ptr ds:[1720h], 0	;@4BBB1
	je	@@5	;@4BBB6
	cmp	byte ptr ds:[64BCh], 0	;@4BBB8
	je	@@3	;@4BBBD
	mov	es, word ptr ds:[65B6h]	;@4BBBF
	cmp	word ptr es:[di], 12h	;@4BBC3
	jne	@@3	;@4BBC7
	mov	es, word ptr ds:[662Ch]	;@4BBC9
	test	byte ptr es:[si+6], 10h	;@4BBCD
	je	@@3	;@4BBD2
	push	si	;@4BBD4
	push	word ptr ds:[60E2h]	;@4BBD5
	db	9Ah, 39h, 0, 0D0h, 3	; lcall 0x3d0, 0x39	;@4BBD9
	jmp	short @@4	;@4BBDE
@@3:	push	di	;@4BBE0
	push	word ptr ds:[60E2h]	;@4BBE1
	db	9Ah, 34h, 0, 0D0h, 3	; lcall 0x3d0, 0x34	;@4BBE5
@@4:	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@4BBEA
@@5:	mov	ax, 0EC00h	;@4BBEF
	push	ax	;@4BBF2
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@4BBF3
	push	si	;@4BBF8
	xor	ax, ax	;@4BBF9
	push	ax	;@4BBFB
	nop	;@4BBFC
	push	cs	;@4BBFD
	call	L4C068	;@4BBFE
	push	di	;@4BC01
	db	9Ah, 48h, 0, 28h, 3	; lcall 0x328, 0x48	;@4BC02
	push	ax	;@4BC07
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@4BC08
	push	word ptr [bp+4]	;@4BC0D
	db	9Ah, 89h, 0, 28h, 3	; lcall 0x328, 0x89	;@4BC10
	test	ax, 20h	;@4BC15
	je	@@8	;@4BC18
	mov	es, word ptr ds:[65B6h]	;@4BC1A
	cmp	byte ptr es:[di+0Bh], 4	;@4BC1E
	jne	@@6	;@4BC23
	mov	al, 98h	;@4BC25
	jmp	short @@7	;@4BC27
@@6:	mov	al, 18h	;@4BC29
@@7:	jmp	short @@9	;@4BC2B
@@8:	mov	al, 0	;@4BC2D
@@9:	push	ax	;@4BC2F
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@4BC30
	mov	al, 88h	;@4BC35
	push	ax	;@4BC37
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@4BC38
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@4BC3D
	mov	word ptr ds:[8538h], 0	;@4BC42
@@10:	pop	di	;@4BC48
	pop	si	;@4BC49
	pop	bp	;@4BC4A
	dec	bp	;@4BC4B
	ret	2	;@4BC4C
ADD_EXTDEF_ENTRY:	inc	bp	;@4BC4F
	push	bp	;@4BC50
	mov	bp, sp	;@4BC51
	sub	sp, 8	;@4BC53
	push	si	;@4BC56
	push	di	;@4BC57
	mov	di, word ptr [bp+4]	;@4BC58
	push	di	;@4BC5B
	db	9Ah, 6Bh, 0, 28h, 3	; lcall 0x328, 0x6b	;@4BC5C
	mov	si, ax	;@4BC61
	mov	es, word ptr ds:[65DEh]	;@4BC63
	test	word ptr es:[di+8], 80h	;@4BC67
	je	@@1	;@4BC6D
	mov	ax, 0B0h	;@4BC6F
	jmp	short @@2	;@4BC72
@@1:	mov	ax, 8Ch	;@4BC74
@@2:	mov	word ptr [bp-2], ax	;@4BC77
	push	di	;@4BC7A
	mov	ax, word ptr ds:[2ABEh]	;@4BC7B
	inc	word ptr ds:[2ABEh]	;@4BC7E
	push	ax	;@4BC82
	call	dword ptr ds:[8358h]	;@4BC83
	cmp	word ptr ds:[8538h], 0	;@4BC87
	je	@@3	;@4BC8C
	mov	ax, word ptr ds:[8538h]	;@4BC8E
	cmp	ax, word ptr [bp-2]	;@4BC91
	je	@@3	;@4BC94
	mov	al, byte ptr ds:[8538h]	;@4BC96
	push	ax	;@4BC99
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@4BC9A
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@4BC9F
@@3:	mov	ax, word ptr [bp-2]	;@4BCA4
	mov	word ptr ds:[8538h], ax	;@4BCA7
	push	si	;@4BCAA
	xor	ax, ax	;@4BCAB
	push	ax	;@4BCAD
	nop	;@4BCAE
	push	cs	;@4BCAF
	call	L4C068	;@4BCB0
	mov	al, 0	;@4BCB3
	push	ax	;@4BCB5
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@4BCB6
	mov	es, word ptr ds:[65DEh]	;@4BCBB
	test	word ptr es:[di+8], 80h	;@4BCBF
	jne	@@4	;@4BCC5
	jmp	@@17	;@4BCC7
@@4:	mov	es, word ptr ds:[662Ch]	;@4BCCA
	mov	ax, word ptr es:[si+4]	;@4BCCE
	mov	word ptr [bp-4], ax	;@4BCD2
	push	di	;@4BCD5
	call	dword ptr ds:[8350h]	;@4BCD6
	cmp	ax, word ptr ds:[886Eh]	;@4BCDA
	jne	@@5	;@4BCDE
	jmp	@@12	;@4BCE0
@@5:	mov	al, 61h	;@4BCE3
	push	ax	;@4BCE5
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@4BCE6
	mov	word ptr [bp-6], 0	;@4BCEB
	mov	word ptr [bp-8], 1	;@4BCF0
	jmp	short @@7	;@4BCF5
@@6:	mov	bx, word ptr [bp-4]	;@4BCF7
	mov	es, word ptr ds:[65B6h]	;@4BCFA
	mov	cx, word ptr es:[bx+0Bh]	;@4BCFE
	mov	bx, word ptr es:[bx+9]	;@4BD02
	mov	dx, word ptr [bp-6]	;@4BD06
	mov	ax, word ptr [bp-8]	;@4BD09
	db	9Ah, 0A9h, 3, 0, 0	; lcall 0, 0x3a9	;@4BD0C
	mov	word ptr [bp-6], dx	;@4BD11
	mov	word ptr [bp-8], ax	;@4BD14
	mov	bx, word ptr [bp-4]	;@4BD17
	mov	es, word ptr ds:[65B6h]	;@4BD1A
	mov	ax, word ptr es:[bx+7]	;@4BD1E
	mov	word ptr [bp-4], ax	;@4BD22
@@7:	mov	es, word ptr ds:[65B6h]	;@4BD25
	mov	bx, word ptr [bp-4]	;@4BD29
	cmp	word ptr es:[bx], 11h	;@4BD2C
	je	@@6	;@4BD30
	cmp	word ptr [bp-6], 0	;@4BD32
	ja	@@9	;@4BD36
	jne	@@8	;@4BD38
	cmp	word ptr [bp-8], 80h	;@4BD3A
	ja	@@9	;@4BD3F
@@8:	mov	al, byte ptr [bp-8]	;@4BD41
	jmp	short @@13	;@4BD44
@@9:	cmp	word ptr [bp-6], 0	;@4BD46
	ja	@@11	;@4BD4A
	jne	@@10	;@4BD4C
	cmp	word ptr [bp-8], 7FFFh	;@4BD4E
	ja	@@11	;@4BD53
@@10:	mov	al, 81h	;@4BD55
	push	ax	;@4BD57
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@4BD58
	push	word ptr [bp-8]	;@4BD5D
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@4BD60
	jmp	short @@14	;@4BD65
@@11:	mov	al, 88h	;@4BD67
	push	ax	;@4BD69
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@4BD6A
	push	word ptr [bp-8]	;@4BD6F
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@4BD72
	push	word ptr [bp-6]	;@4BD77
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@4BD7A
	jmp	short @@14	;@4BD7F
@@12:	mov	al, 62h	;@4BD81
@@13:	push	ax	;@4BD83
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@4BD84
@@14:	push	word ptr [bp-4]	;@4BD89
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@4BD8C
	mov	word ptr [bp-6], dx	;@4BD91
	mov	word ptr [bp-8], ax	;@4BD94
	cmp	word ptr [bp-6], 0	;@4BD97
	ja	@@16	;@4BD9B
	jne	@@15	;@4BD9D
	cmp	word ptr [bp-8], 80h	;@4BD9F
	ja	@@16	;@4BDA4
@@15:	mov	al, byte ptr [bp-8]	;@4BDA6
	push	ax	;@4BDA9
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@4BDAA
	jmp	short @@17	;@4BDAF
@@16:	mov	al, 81h	;@4BDB1
	push	ax	;@4BDB3
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@4BDB4
	push	word ptr [bp-8]	;@4BDB9
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@4BDBC
@@17:	cmp	byte ptr ds:[1720h], 0	;@4BDC1
	jne	@@18	;@4BDC6
	jmp	@@22	;@4BDC8
@@18:	mov	es, word ptr ds:[662Ch]	;@4BDCB
	mov	ax, word ptr es:[si+4]	;@4BDCF
	mov	word ptr [bp-4], ax	;@4BDD3
	mov	al, byte ptr [bp-2]	;@4BDD6
	push	ax	;@4BDD9
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@4BDDA
	cmp	byte ptr ds:[64BCh], 0	;@4BDDF
	je	@@19	;@4BDE4
	mov	es, word ptr ds:[65B6h]	;@4BDE6
	mov	bx, word ptr [bp-4]	;@4BDEA
	cmp	word ptr es:[bx], 12h	;@4BDED
	jne	@@19	;@4BDF1
	mov	es, word ptr ds:[662Ch]	;@4BDF3
	test	byte ptr es:[si+6], 10h	;@4BDF7
	je	@@19	;@4BDFC
	push	si	;@4BDFE
	push	word ptr ds:[60E2h]	;@4BDFF
	db	9Ah, 39h, 0, 0D0h, 3	; lcall 0x3d0, 0x39	;@4BE03
	jmp	short @@20	;@4BE08
@@19:	push	word ptr [bp-4]	;@4BE0A
	push	word ptr ds:[60E2h]	;@4BE0D
	db	9Ah, 34h, 0, 0D0h, 3	; lcall 0x3d0, 0x34	;@4BE11
@@20:	cmp	byte ptr ds:[64BCh], 0	;@4BE16
	je	@@21	;@4BE1B
	mov	es, word ptr ds:[662Ch]	;@4BE1D
	test	byte ptr es:[si+6], 10h	;@4BE21
	je	@@21	;@4BE26
	mov	bx, word ptr es:[si]	;@4BE28
	push	word ptr es:[bx+4]	;@4BE2B
	push	word ptr ds:[60E2h]	;@4BE2F
	db	9Ah, 34h, 0, 0D0h, 3	; lcall 0x3d0, 0x34	;@4BE33
@@21:	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@4BE38
	mov	ax, 0E000h	;@4BE3D
	push	ax	;@4BE40
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@4BE41
	push	word ptr [bp-4]	;@4BE46
	db	9Ah, 48h, 0, 28h, 3	; lcall 0x328, 0x48	;@4BE49
	push	ax	;@4BE4E
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@4BE4F
	mov	al, 88h	;@4BE54
	push	ax	;@4BE56
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@4BE57
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@4BE5C
	jmp	short @@23	;@4BE61
@@22:	test	word ptr ds:[2ABEh], 7Fh	;@4BE63
	jne	@@23	;@4BE69
	mov	al, byte ptr [bp-2]	;@4BE6B
	push	ax	;@4BE6E
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@4BE6F
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@4BE74
@@23:	mov	ax, word ptr [bp-2]	;@4BE79
	pop	di	;@4BE7C
	pop	si	;@4BE7D
	mov	sp, bp	;@4BE7E
	pop	bp	;@4BE80
	dec	bp	;@4BE81
	ret	2	;@4BE82
EMIT_PUBDEF_RECORD:	inc	bp	;@4BE85
	push	bp	;@4BE86
	mov	bp, sp	;@4BE87
	sub	sp, 8	;@4BE89
	push	si	;@4BE8C
	push	di	;@4BE8D
	mov	si, word ptr [bp+6]	;@4BE8E
	push	si	;@4BE91
	db	9Ah, 6Bh, 0, 28h, 3	; lcall 0x328, 0x6b	;@4BE92
	mov	di, ax	;@4BE97
	push	si	;@4BE99
	call	dword ptr ds:[8350h]	;@4BE9A
	mov	word ptr [bp-4], ax	;@4BE9E
	cmp	word ptr [bp-4], 0	;@4BEA1
	jne	@@1	;@4BEA5
	mov	ax, word ptr ds:[88E4h]	;@4BEA7
	mov	word ptr [bp-4], ax	;@4BEAA
@@1:	push	word ptr [bp-4]	;@4BEAD
	db	9Ah, 61h, 0, 88h, 4	; lcall 0x488, 0x61	;@4BEB0
	mov	word ptr [bp-6], ax	;@4BEB5
	mov	bx, word ptr [bp-6]	;@4BEB8
	mov	es, word ptr ds:[8AB0h]	;@4BEBB
	cmp	word ptr es:[bx+2], 0	;@4BEBF
	je	@@2	;@4BEC4
	mov	bx, word ptr es:[bx+2]	;@4BEC6
	mov	ax, word ptr es:[bx+2]	;@4BECA
	jmp	short @@3	;@4BECE
@@2:	xor	ax, ax	;@4BED0
@@3:	mov	word ptr [bp-2], ax	;@4BED2
	cmp	word ptr [bp-4], 4000h	;@4BED5
	jge	@@7	;@4BEDA
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@4BEDC
	mov	al, byte ptr [bp-2]	;@4BEE1
	push	ax	;@4BEE4
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@4BEE5
	mov	al, byte ptr [bp-4]	;@4BEEA
	push	ax	;@4BEED
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@4BEEE
	push	si	;@4BEF3
	call	dword ptr ds:[8350h]	;@4BEF4
	or	ax, ax	;@4BEF8
	jne	@@4	;@4BEFA
	push	si	;@4BEFC
	push	word ptr ds:[88E4h]	;@4BEFD
	call	dword ptr ds:[835Ch]	;@4BF01
	push	si	;@4BF05
	push	si	;@4BF06
	call	dword ptr ds:[8334h]	;@4BF07
	mov	bx, word ptr [bp-6]	;@4BF0B
	mov	es, word ptr ds:[8AB0h]	;@4BF0E
	add	ax, word ptr es:[bx+0Ch]	;@4BF12
	push	ax	;@4BF16
	call	dword ptr ds:[8358h]	;@4BF17
@@4:	push	di	;@4BF1B
	xor	ax, ax	;@4BF1C
	push	ax	;@4BF1E
	nop	;@4BF1F
	push	cs	;@4BF20
	call	L4C068	;@4BF21
	push	si	;@4BF24
	call	dword ptr ds:[8334h]	;@4BF25
	push	ax	;@4BF29
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@4BF2A
	mov	al, 0	;@4BF2F
	push	ax	;@4BF31
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@4BF32
	cmp	word ptr [bp+4], 0	;@4BF37
	je	@@5	;@4BF3B
	mov	al, 0B6h	;@4BF3D
	jmp	short @@6	;@4BF3F
@@5:	mov	al, 90h	;@4BF41
@@6:	push	ax	;@4BF43
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@4BF44
@@7:	cmp	word ptr [bp+4], 0	;@4BF49
	je	@@8	;@4BF4D
	jmp	@@17	;@4BF4F
@@8:	cmp	byte ptr ds:[1720h], 0	;@4BF52
	jne	@@9	;@4BF57
	jmp	@@17	;@4BF59
@@9:	mov	es, word ptr ds:[662Ch]	;@4BF5C
	mov	ax, word ptr es:[di+4]	;@4BF60
	mov	word ptr [bp-8], ax	;@4BF64
	cmp	byte ptr ds:[64BCh], 0	;@4BF67
	je	@@10	;@4BF6C
	mov	es, word ptr ds:[65B6h]	;@4BF6E
	mov	bx, word ptr [bp-8]	;@4BF72
	cmp	word ptr es:[bx], 12h	;@4BF75
	jne	@@10	;@4BF79
	mov	es, word ptr ds:[662Ch]	;@4BF7B
	test	byte ptr es:[di+6], 10h	;@4BF7F
	je	@@10	;@4BF84
	push	di	;@4BF86
	push	word ptr ds:[60E2h]	;@4BF87
	db	9Ah, 39h, 0, 0D0h, 3	; lcall 0x3d0, 0x39	;@4BF8B
	jmp	short @@11	;@4BF90
@@10:	push	word ptr [bp-8]	;@4BF92
	push	word ptr ds:[60E2h]	;@4BF95
	db	9Ah, 34h, 0, 0D0h, 3	; lcall 0x3d0, 0x34	;@4BF99
@@11:	cmp	byte ptr ds:[64BCh], 0	;@4BF9E
	je	@@12	;@4BFA3
	mov	es, word ptr ds:[662Ch]	;@4BFA5
	test	byte ptr es:[di+6], 10h	;@4BFA9
	je	@@12	;@4BFAE
	mov	bx, word ptr es:[di]	;@4BFB0
	push	word ptr es:[bx+4]	;@4BFB3
	push	word ptr ds:[60E2h]	;@4BFB7
	db	9Ah, 34h, 0, 0D0h, 3	; lcall 0x3d0, 0x34	;@4BFBB
@@12:	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@4BFC0
	mov	ax, 0E100h	;@4BFC5
	push	ax	;@4BFC8
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@4BFC9
	push	word ptr [bp-8]	;@4BFCE
	db	9Ah, 48h, 0, 28h, 3	; lcall 0x328, 0x48	;@4BFD1
	push	ax	;@4BFD6
	db	9Ah, 4Dh, 0, 80h, 4	; lcall 0x480, 0x4d	;@4BFD7
	mov	es, word ptr ds:[65B6h]	;@4BFDC
	mov	bx, word ptr [bp-8]	;@4BFE0
	cmp	word ptr es:[bx], 12h	;@4BFE3
	jne	@@15	;@4BFE7
	mov	es, word ptr ds:[65DEh]	;@4BFE9
	test	word ptr es:[si+8], 20h	;@4BFED
	je	@@15	;@4BFF3
	mov	es, word ptr ds:[65B6h]	;@4BFF5
	cmp	byte ptr es:[bx+0Bh], 4	;@4BFF9
	jne	@@13	;@4BFFE
	mov	ax, 98h	;@4C000
	jmp	short @@14	;@4C003
@@13:	mov	ax, 18h	;@4C005
@@14:	mov	word ptr [bp-2], ax	;@4C008
	jmp	short @@16	;@4C00B
@@15:	mov	word ptr [bp-2], 0	;@4C00D
@@16:	mov	al, byte ptr [bp-2]	;@4C012
	push	ax	;@4C015
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@4C016
	mov	al, 88h	;@4C01B
	push	ax	;@4C01D
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@4C01E
@@17:	mov	es, word ptr ds:[65DEh]	;@4C023
	test	word ptr es:[si+8], 200h	;@4C027
	je	@@18	;@4C02D
	db	9Ah, 2Fh, 0, 80h, 4	; lcall 0x480, 0x2f	;@4C02F
	mov	ax, 0A000h	;@4C034
	push	ax	;@4C037
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@4C038
	mov	ax, 2	;@4C03D
	push	ax	;@4C040
	db	9Ah, 66h, 0, 80h, 4	; lcall 0x480, 0x66	;@4C041
	push	di	;@4C046
	xor	ax, ax	;@4C047
	push	ax	;@4C049
	nop	;@4C04A
	push	cs	;@4C04B
	call	L4C068	;@4C04C
	mov	al, 0	;@4C04F
	push	ax	;@4C051
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@4C052
	mov	al, 88h	;@4C057
	push	ax	;@4C059
	db	9Ah, 3Eh, 0, 80h, 4	; lcall 0x480, 0x3e	;@4C05A
@@18:	pop	di	;@4C05F
	pop	si	;@4C060
	mov	sp, bp	;@4C061
	pop	bp	;@4C063
	dec	bp	;@4C064
	ret	4	;@4C065
L4C068:	push	bp	;@4C068
	mov	bp, sp	;@4C069
	sub	sp, 4	;@4C06B
	push	si	;@4C06E
	push	di	;@4C06F
	mov	si, word ptr [bp+8]	;@4C070
	cmp	byte ptr ds:[64BCh], 0	;@4C073
	je	@@2	;@4C078
	mov	es, word ptr ds:[662Ch]	;@4C07A
	test	byte ptr es:[si+6], 10h	;@4C07E
	jne	@@1	;@4C083
	mov	bx, word ptr es:[si+4]	;@4C085
	mov	es, word ptr ds:[65B6h]	;@4C089
	cmp	word ptr es:[bx], 12h	;@4C08D
	jne	@@2	;@4C091
	mov	es, word ptr ds:[662Ch]	;@4C093
	cmp	word ptr es:[si+11h], 1	;@4C097
	jne	@@2	;@4C09C
@@1:	mov	ax, 1	;@4C09E
	jmp	short @@3	;@4C0A1
@@2:	xor	ax, ax	;@4C0A3
@@3:	mov	di, ax	;@4C0A5
	or	di, di	;@4C0A7
	je	@@4	;@4C0A9
	push	si	;@4C0AB
	db	9Ah, 2Ah, 0, 30h, 2	; lcall 0x230, 0x2a	;@4C0AC
	jmp	short @@5	;@4C0B1
@@4:	push	ds	;@4C0B3
	mov	ax, 616Ch	;@4C0B4
	push	ax	;@4C0B7
	mov	es, word ptr ds:[662Ch]	;@4C0B8
	mov	bx, word ptr es:[si+2]	;@4C0BC
	mov	es, word ptr ds:[7A4Eh]	;@4C0C0
	mov	bx, word ptr es:[bx+4]	;@4C0C4
	push	word ptr [bx]	;@4C0C8
	mov	es, word ptr ds:[662Ch]	;@4C0CA
	mov	bx, word ptr es:[si+2]	;@4C0CE
	mov	es, word ptr ds:[7A4Eh]	;@4C0D2
	push	word ptr es:[bx+2]	;@4C0D6
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@4C0DA
@@5:	mov	word ptr [bp-2], dx	;@4C0DF
	mov	word ptr [bp-4], ax	;@4C0E2
	mov	es, word ptr ds:[662Ch]	;@4C0E5
	test	byte ptr es:[si+6], 40h	;@4C0E9
	je	@@8	;@4C0EE
	push	word ptr [bp-2]	;@4C0F0
	push	word ptr [bp-4]	;@4C0F3
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4C0F6
	jmp	short @@7	;@4C0FB
@@6:	les	bx, dword ptr [bp-4]	;@4C0FD
	inc	word ptr [bp-4]	;@4C100
	mov	al, byte ptr es:[bx]	;@4C103
	cbw	;@4C106
	push	ax	;@4C107
	db	9Ah, 33h, 0, 28h, 1	; lcall 0x128, 0x33	;@4C108
@@7:	push	ax	;@4C10D
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@4C10E
	les	bx, dword ptr [bp-4]	;@4C113
	cmp	byte ptr es:[bx], 0	;@4C116
	jne	@@6	;@4C11A
	jmp	short @@12	;@4C11C
@@8:	or	di, di	;@4C11E
	jne	@@9	;@4C120
	cmp	word ptr [bp+6], 0	;@4C122
	jne	@@9	;@4C126
	cmp	byte ptr ds:[1736h], 0	;@4C128
	je	@@9	;@4C12D
	push	word ptr [bp-2]	;@4C12F
	push	word ptr [bp-4]	;@4C132
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4C135
	inc	al	;@4C13A
	push	ax	;@4C13C
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@4C13D
	mov	al, 5Fh	;@4C142
	jmp	short @@11	;@4C144
@@9:	push	word ptr [bp-2]	;@4C146
	push	word ptr [bp-4]	;@4C149
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4C14C
	jmp	short @@11	;@4C151
@@10:	les	bx, dword ptr [bp-4]	;@4C153
	inc	word ptr [bp-4]	;@4C156
	mov	al, byte ptr es:[bx]	;@4C159
@@11:	push	ax	;@4C15C
	db	9Ah, 34h, 0, 80h, 4	; lcall 0x480, 0x34	;@4C15D
	les	bx, dword ptr [bp-4]	;@4C162
	cmp	byte ptr es:[bx], 0	;@4C165
	jne	@@10	;@4C169
@@12:	pop	di	;@4C16B
	pop	si	;@4C16C
	mov	sp, bp	;@4C16D
	pop	bp	;@4C16F
	retf	4	;@4C170
O115	ends

G4C173	segment byte public 'CODE'
	db	0F7h, 3, 0EDh, 3, 0CFh, 3, 0C7h, 3, 0BDh, 3, 0B5h, 3, 0ADh, 3	;@4C173
	db	0A3h, 3, 9Bh, 3, 4Fh, 3, 29h, 3, 0F9h, 2, 0E2h, 2, 0DDh, 2, 9Fh
	db	2, 80h, 2, 7Bh, 2, 73h, 2, 53h, 2, 4Bh, 2, 45h, 2, 36h, 2, 2Dh
	db	2, 28h, 2, 1Ch, 2, 0EFh, 1, 0EAh, 1, 0AAh, 1, 94h, 1, 0DCh, 0
	db	0D1h, 0, 0BDh, 0, 0B5h, 0, 0ABh, 0, 0A6h, 0, 1Ah, 0, 0Ah, 0, 0A0h
	db	7, 8Fh, 7, 80h, 7, 78h, 7, 51h, 7, 4Bh, 7, 39h, 7, 1Dh, 7, 0EFh
	db	6, 9Dh, 6, 95h, 6, 84h, 6, 7Bh, 6, 72h, 6, 61h, 6, 59h, 6, 1Ah
	db	6, 14h, 6, 0Ch, 6, 3, 6, 0FEh, 5, 0DCh, 5, 0CEh, 5, 87h, 5, 75h
	db	5, 6Dh, 5, 31h, 5, 28h, 5, 1Fh, 5, 0F3h, 4, 0D5h, 4, 0B7h, 4, 0B2h
	db	4, 9Fh, 4, 9Ah, 4, 92h, 4, 8Ch, 4, 84h, 4, 7Bh, 4, 76h, 4, 54h
	db	4, 46h, 4, 1Dh, 4, 0FFh, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G4C173	ends

O116	segment para public 'CODE'
	assume	cs:O116
L4C220:	push	bp	;@4C220
	mov	bp, sp	;@4C221
	mov	word ptr ds:[83A8h], 0	;@4C223
	mov	word ptr ds:[83A6h], 2	;@4C229
	pop	bp	;@4C22F
	retf	;@4C230
	push	bp	;@4C231
	mov	bp, sp	;@4C232
	push	si	;@4C234
	push	di	;@4C235
	mov	di, word ptr [bp+0Ah]	;@4C236
	push	ds	;@4C239
	mov	ax, 83A2h	;@4C23A
	push	ax	;@4C23D
	mov	ax, 14h	;@4C23E
	push	ax	;@4C241
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4C242
	mov	si, ax	;@4C247
	mov	es, word ptr ds:[83A2h]	;@4C249
	mov	word ptr es:[si+8], di	;@4C24D
	mov	al, byte ptr [bp+0Ch]	;@4C251
	cbw	;@4C254
	mov	word ptr es:[si], ax	;@4C255
	mov	word ptr es:[si+4], 0	;@4C258
	mov	byte ptr es:[si+6], 0	;@4C25E
	mov	byte ptr es:[si+7], 0	;@4C263
	or	di, di	;@4C268
	je	@@1	;@4C26A
	push	di	;@4C26C
	call	dword ptr ds:[8378h]	;@4C26D
	mov	ah, 0	;@4C271
	mov	es, word ptr ds:[83A2h]	;@4C273
	mov	word ptr es:[si+2], ax	;@4C277
	jmp	short @@2	;@4C27B
@@1:	mov	es, word ptr ds:[83A2h]	;@4C27D
	mov	word ptr es:[si+2], 0	;@4C281
@@2:	mov	es, word ptr ds:[83A2h]	;@4C287
	mov	ax, word ptr [bp+8]	;@4C28B
	mov	word ptr es:[si+0Ah], ax	;@4C28E
	mov	ax, word ptr [bp+6]	;@4C292
	mov	word ptr es:[si+0Ch], ax	;@4C295
	mov	ax, si	;@4C299
	pop	di	;@4C29B
	pop	si	;@4C29C
	pop	bp	;@4C29D
	retf	8	;@4C29E
	push	bp	;@4C2A1
	mov	bp, sp	;@4C2A2
	push	si	;@4C2A4
	push	di	;@4C2A5
	mov	di, word ptr [bp+0Ch]	;@4C2A6
	push	ds	;@4C2A9
	mov	ax, 83A2h	;@4C2AA
	push	ax	;@4C2AD
	mov	ax, 14h	;@4C2AE
	push	ax	;@4C2B1
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4C2B2
	mov	si, ax	;@4C2B7
	mov	es, word ptr ds:[83A2h]	;@4C2B9
	mov	word ptr es:[si+8], di	;@4C2BD
	mov	al, byte ptr [bp+0Eh]	;@4C2C1
	cbw	;@4C2C4
	mov	word ptr es:[si], ax	;@4C2C5
	mov	al, byte ptr [bp+6]	;@4C2C8
	cbw	;@4C2CB
	mov	word ptr es:[si+4], ax	;@4C2CC
	mov	byte ptr es:[si+6], 0	;@4C2D0
	mov	byte ptr es:[si+7], 0	;@4C2D5
	or	di, di	;@4C2DA
	je	@@3	;@4C2DC
	push	di	;@4C2DE
	call	dword ptr ds:[8378h]	;@4C2DF
	mov	ah, 0	;@4C2E3
	mov	es, word ptr ds:[83A2h]	;@4C2E5
	mov	word ptr es:[si+2], ax	;@4C2E9
	jmp	short @@4	;@4C2ED
@@3:	mov	es, word ptr ds:[83A2h]	;@4C2EF
	mov	word ptr es:[si+2], 0	;@4C2F3
@@4:	mov	es, word ptr ds:[83A2h]	;@4C2F9
	mov	ax, word ptr [bp+0Ah]	;@4C2FD
	mov	word ptr es:[si+0Ah], ax	;@4C300
	mov	ax, word ptr [bp+8]	;@4C304
	mov	word ptr es:[si+0Ch], ax	;@4C307
	mov	ax, si	;@4C30B
	pop	di	;@4C30D
	pop	si	;@4C30E
	pop	bp	;@4C30F
	retf	0Ah	;@4C310
	push	bp	;@4C313
	mov	bp, sp	;@4C314
	push	si	;@4C316
	push	di	;@4C317
	mov	di, word ptr [bp+0Ah]	;@4C318
	push	ds	;@4C31B
	mov	ax, 83A2h	;@4C31C
	push	ax	;@4C31F
	mov	ax, 14h	;@4C320
	push	ax	;@4C323
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4C324
	mov	si, ax	;@4C329
	mov	es, word ptr ds:[83A2h]	;@4C32B
	mov	word ptr es:[si+8], di	;@4C32F
	mov	word ptr es:[si], 2	;@4C333
	mov	word ptr es:[si+4], 0	;@4C338
	mov	byte ptr es:[si+6], 0	;@4C33E
	mov	byte ptr es:[si+7], 0	;@4C343
	or	di, di	;@4C348
	je	@@5	;@4C34A
	push	di	;@4C34C
	call	dword ptr ds:[8378h]	;@4C34D
	mov	ah, 0	;@4C351
	mov	es, word ptr ds:[83A2h]	;@4C353
	mov	word ptr es:[si+2], ax	;@4C357
	jmp	short @@6	;@4C35B
@@5:	mov	es, word ptr ds:[83A2h]	;@4C35D
	mov	word ptr es:[si+2], 0	;@4C361
@@6:	mov	es, word ptr ds:[83A2h]	;@4C367
	mov	ax, word ptr [bp+8]	;@4C36B
	mov	dx, word ptr [bp+6]	;@4C36E
	mov	word ptr es:[si+0Ch], ax	;@4C371
	mov	word ptr es:[si+0Ah], dx	;@4C375
	mov	ax, si	;@4C379
	pop	di	;@4C37B
	pop	si	;@4C37C
	pop	bp	;@4C37D
	retf	6	;@4C37E
	push	bp	;@4C381
	mov	bp, sp	;@4C382
	push	si	;@4C384
	push	di	;@4C385
	mov	di, word ptr [bp+0Ah]	;@4C386
	push	ds	;@4C389
	mov	ax, 83A2h	;@4C38A
	push	ax	;@4C38D
	mov	ax, 14h	;@4C38E
	push	ax	;@4C391
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4C392
	mov	si, ax	;@4C397
	mov	es, word ptr ds:[83A2h]	;@4C399
	mov	word ptr es:[si+8], di	;@4C39D
	mov	word ptr es:[si], 33h	;@4C3A1
	push	di	;@4C3A6
	call	dword ptr ds:[8378h]	;@4C3A7
	mov	ah, 0	;@4C3AB
	mov	es, word ptr ds:[83A2h]	;@4C3AD
	mov	word ptr es:[si+2], ax	;@4C3B1
	mov	word ptr es:[si+4], 0	;@4C3B5
	mov	byte ptr es:[si+6], 0	;@4C3BB
	mov	byte ptr es:[si+7], 0	;@4C3C0
	mov	ax, word ptr [bp+0Ch]	;@4C3C5
	mov	word ptr es:[si+0Ah], ax	;@4C3C8
	mov	al, byte ptr [bp+8]	;@4C3CC
	mov	byte ptr es:[si+0Ch], al	;@4C3CF
	mov	al, byte ptr [bp+6]	;@4C3D3
	mov	byte ptr es:[si+0Dh], al	;@4C3D6
	mov	ax, si	;@4C3DA
	pop	di	;@4C3DC
	pop	si	;@4C3DD
	pop	bp	;@4C3DE
	retf	8	;@4C3DF
	push	bp	;@4C3E2
	mov	bp, sp	;@4C3E3
	push	si	;@4C3E5
	push	di	;@4C3E6
	mov	si, word ptr [bp+6]	;@4C3E7
	mov	es, word ptr ds:[83A2h]	;@4C3EA
	mov	di, word ptr es:[si+0Ah]	;@4C3EE
	add	word ptr es:[si], -0Bh	;@4C3F2
	push	di	;@4C3F6
	call	BCC_NODE_TEST2	;@4C3F7
	or	ax, ax	;@4C3FA
	je	@@7	;@4C3FC
	push	di	;@4C3FE
	call	BCC_NODE_NORMALIZE	;@4C3FF
	mov	es, word ptr ds:[83A2h]	;@4C402
	mov	word ptr es:[si+0Ah], ax	;@4C406
	jmp	short @@8	;@4C40A
@@7:	push	di	;@4C40C
	call	BCC_NODE_REBUILD	;@4C40D
	mov	es, word ptr ds:[83A2h]	;@4C410
	mov	word ptr es:[si+0Ah], ax	;@4C414
	push	di	;@4C418
	call	BCC_NODE_CLONE	;@4C419
	mov	di, ax	;@4C41C
@@8:	mov	ax, 12h	;@4C41E
	push	ax	;@4C421
	mov	es, word ptr ds:[83A2h]	;@4C422
	push	word ptr es:[si+8]	;@4C426
	push	di	;@4C42A
	call	BCC_NODE_CLONE	;@4C42B
	push	ax	;@4C42E
	push	si	;@4C42F
	call	dword ptr ds:[82D4h]	;@4C430
	pop	di	;@4C434
	pop	si	;@4C435
	pop	bp	;@4C436
	retf	2	;@4C437
	push	bp	;@4C43A
	mov	bp, sp	;@4C43B
	dec	sp	;@4C43D
	dec	sp	;@4C43E
	push	si	;@4C43F
	push	di	;@4C440
	mov	si, word ptr [bp+6]	;@4C441
	mov	es, word ptr ds:[83A2h]	;@4C444
	mov	di, word ptr es:[si+0Ah]	;@4C448
	add	word ptr es:[si], -10h	;@4C44C
	push	di	;@4C450
	call	BCC_NODE_TEST2	;@4C451
	or	ax, ax	;@4C454
	je	@@9	;@4C456
	push	di	;@4C458
	call	BCC_NODE_NORMALIZE	;@4C459
	mov	word ptr [bp-2], ax	;@4C45C
	jmp	short @@10	;@4C45F
@@9:	push	di	;@4C461
	call	BCC_NODE_REBUILD	;@4C462
	mov	word ptr [bp-2], ax	;@4C465
	push	di	;@4C468
	call	BCC_NODE_CLONE	;@4C469
	mov	es, word ptr ds:[83A2h]	;@4C46C
	mov	word ptr es:[si+0Ah], ax	;@4C470
@@10:	mov	ax, 29h	;@4C474
	push	ax	;@4C477
	mov	es, word ptr ds:[83A2h]	;@4C478
	push	word ptr es:[si+8]	;@4C47C
	push	word ptr [bp-2]	;@4C480
	push	si	;@4C483
	call	dword ptr ds:[82D4h]	;@4C484
	pop	di	;@4C488
	pop	si	;@4C489
	mov	sp, bp	;@4C48A
	pop	bp	;@4C48C
	retf	2	;@4C48D
BCC_NODE_TEST2:	inc	bp	;@4C490
	push	bp	;@4C491
	mov	bp, sp	;@4C492
	push	si	;@4C494
	mov	si, word ptr [bp+4]	;@4C495
	or	si, si	;@4C498
	jne	@@2	;@4C49A
@@1:	xor	ax, ax	;@4C49C
	jmp	short @@8	;@4C49E
@@2:	mov	es, word ptr ds:[83A2h]	;@4C4A0
	cmp	word ptr es:[si], 7	;@4C4A4
	jg	@@3	;@4C4A8
	jmp	@@1	;@4C4AA
@@3:	mov	es, word ptr ds:[83A2h]	;@4C4AC
	cmp	word ptr es:[si], 33h	;@4C4B0
	jne	@@4	;@4C4B4
	push	word ptr es:[si+0Ah]	;@4C4B6
	call	BCC_NODE_TEST2	;@4C4BA
	jmp	short @@8	;@4C4BD
@@4:	mov	es, word ptr ds:[83A2h]	;@4C4BF
	cmp	word ptr es:[si], 36h	;@4C4C3
	jne	@@5	;@4C4C7
	mov	ax, 1	;@4C4C9
	jmp	short @@8	;@4C4CC
@@5:	mov	es, word ptr ds:[83A2h]	;@4C4CE
	push	word ptr es:[si+0Ah]	;@4C4D2
	call	BCC_NODE_TEST2	;@4C4D6
	or	ax, ax	;@4C4D9
	jne	@@6	;@4C4DB
	mov	es, word ptr ds:[83A2h]	;@4C4DD
	push	word ptr es:[si+0Ch]	;@4C4E1
	call	BCC_NODE_TEST2	;@4C4E5
	or	ax, ax	;@4C4E8
	je	@@7	;@4C4EA
@@6:	mov	ax, 1	;@4C4EC
	jmp	short @@8	;@4C4EF
@@7:	xor	ax, ax	;@4C4F1
@@8:	pop	si	;@4C4F3
	pop	bp	;@4C4F4
	dec	bp	;@4C4F5
	ret	2	;@4C4F6
BCC_NODE_REBUILD:	inc	bp	;@4C4F9
	push	bp	;@4C4FA
	mov	bp, sp	;@4C4FB
	push	si	;@4C4FD
	mov	si, word ptr [bp+4]	;@4C4FE
	or	si, si	;@4C501
	jne	@@1	;@4C503
	xor	ax, ax	;@4C505
	jmp	short @@8	;@4C507
@@1:	push	si	;@4C509
	call	BCC_NODE_COPY_NEAR	;@4C50A
	mov	si, ax	;@4C50D
	mov	es, word ptr ds:[83A2h]	;@4C50F
	cmp	word ptr es:[si], 7	;@4C513
	jg	@@2	;@4C517
	jmp	short @@7	;@4C519
@@2:	mov	es, word ptr ds:[83A2h]	;@4C51B
	cmp	word ptr es:[si], 33h	;@4C51F
	jne	@@3	;@4C523
	jmp	short @@6	;@4C525
@@3:	mov	es, word ptr ds:[83A2h]	;@4C527
	cmp	word ptr es:[si], 23h	;@4C52B
	je	@@4	;@4C52F
	cmp	word ptr es:[si], 24h	;@4C531
	jne	@@5	;@4C535
@@4:	mov	es, word ptr ds:[83A2h]	;@4C537
	push	word ptr es:[si+0Ah]	;@4C53B
	call	BCC_NODE_REBUILD	;@4C53F
	jmp	short @@8	;@4C542
@@5:	mov	es, word ptr ds:[83A2h]	;@4C544
	push	word ptr es:[si+0Ch]	;@4C548
	call	BCC_NODE_REBUILD	;@4C54C
	mov	es, word ptr ds:[83A2h]	;@4C54F
	mov	word ptr es:[si+0Ch], ax	;@4C553
@@6:	mov	es, word ptr ds:[83A2h]	;@4C557
	push	word ptr es:[si+0Ah]	;@4C55B
	call	BCC_NODE_REBUILD	;@4C55F
	mov	es, word ptr ds:[83A2h]	;@4C562
	mov	word ptr es:[si+0Ah], ax	;@4C566
@@7:	mov	ax, si	;@4C56A
@@8:	pop	si	;@4C56C
	pop	bp	;@4C56D
	dec	bp	;@4C56E
	ret	2	;@4C56F
BCC_NODE_CLONE:	inc	bp	;@4C572
	push	bp	;@4C573
	mov	bp, sp	;@4C574
	push	si	;@4C576
	mov	si, word ptr [bp+4]	;@4C577
	or	si, si	;@4C57A
	jne	@@1	;@4C57C
	xor	ax, ax	;@4C57E
	jmp	short @@7	;@4C580
@@1:	push	si	;@4C582
	call	BCC_NODE_COPY_NEAR	;@4C583
	mov	si, ax	;@4C586
	mov	es, word ptr ds:[83A2h]	;@4C588
	cmp	word ptr es:[si], 7	;@4C58C
	jg	@@2	;@4C590
	jmp	short @@6	;@4C592
@@2:	mov	es, word ptr ds:[83A2h]	;@4C594
	cmp	word ptr es:[si], 33h	;@4C598
	jne	@@3	;@4C59C
	jmp	short @@5	;@4C59E
@@3:	mov	es, word ptr ds:[83A2h]	;@4C5A0
	cmp	word ptr es:[si], 12h	;@4C5A4
	jl	@@4	;@4C5A8
	cmp	word ptr es:[si], 1Ch	;@4C5AA
	jg	@@4	;@4C5AE
	push	word ptr es:[si+0Ah]	;@4C5B0
	call	BCC_NODE_CLONE	;@4C5B4
	jmp	short @@7	;@4C5B7
@@4:	mov	es, word ptr ds:[83A2h]	;@4C5B9
	push	word ptr es:[si+0Ch]	;@4C5BD
	call	BCC_NODE_CLONE	;@4C5C1
	mov	es, word ptr ds:[83A2h]	;@4C5C4
	mov	word ptr es:[si+0Ch], ax	;@4C5C8
@@5:	mov	es, word ptr ds:[83A2h]	;@4C5CC
	push	word ptr es:[si+0Ah]	;@4C5D0
	call	BCC_NODE_CLONE	;@4C5D4
	mov	es, word ptr ds:[83A2h]	;@4C5D7
	mov	word ptr es:[si+0Ah], ax	;@4C5DB
@@6:	mov	ax, si	;@4C5DF
@@7:	pop	si	;@4C5E1
	pop	bp	;@4C5E2
	dec	bp	;@4C5E3
	ret	2	;@4C5E4
BCC_NODE_COPY_NEAR:	inc	bp	;@4C5E7
	push	bp	;@4C5E8
	mov	bp, sp	;@4C5E9
	push	si	;@4C5EB
	push	ds	;@4C5EC
	mov	ax, 83A2h	;@4C5ED
	push	ax	;@4C5F0
	mov	ax, 14h	;@4C5F1
	push	ax	;@4C5F4
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4C5F5
	mov	si, ax	;@4C5FA
	push	word ptr ds:[83A2h]	;@4C5FC
	push	si	;@4C600
	push	word ptr ds:[83A2h]	;@4C601
	push	word ptr [bp+4]	;@4C605
	mov	cx, 14h	;@4C608
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@4C60B
	mov	ax, si	;@4C610
	pop	si	;@4C612
	pop	bp	;@4C613
	dec	bp	;@4C614
	ret	2	;@4C615
BCC_NODE_NORMALIZE:	inc	bp	;@4C618
	push	bp	;@4C619
	mov	bp, sp	;@4C61A
	sub	sp, 0Ah	;@4C61C
	push	si	;@4C61F
	push	di	;@4C620
	mov	si, word ptr [bp+4]	;@4C621
	mov	es, word ptr ds:[83A2h]	;@4C624
	cmp	word ptr es:[si], 33h	;@4C628
	jne	@@1	;@4C62C
	mov	ax, word ptr es:[si+0Ah]	;@4C62E
	mov	word ptr [bp-2], ax	;@4C632
	jmp	short @@2	;@4C635
@@1:	mov	word ptr [bp-2], si	;@4C637
@@2:	mov	bx, word ptr [bp-2]	;@4C63A
	mov	es, word ptr ds:[83A2h]	;@4C63D
	mov	di, word ptr es:[bx+0Ah]	;@4C641
	push	word ptr es:[di+8]	;@4C645
	call	dword ptr ds:[82E0h]	;@4C649
	mov	word ptr [bp-0Ah], ax	;@4C64D
	mov	ax, 5	;@4C650
	push	ax	;@4C653
	mov	es, word ptr ds:[83A2h]	;@4C654
	push	word ptr es:[di+8]	;@4C658
	push	word ptr [bp-0Ah]	;@4C65C
	xor	ax, ax	;@4C65F
	push	ax	;@4C661
	push	ax	;@4C662
	call	dword ptr ds:[82D8h]	;@4C663
	mov	word ptr [bp-4], ax	;@4C667
	mov	ax, 5	;@4C66A
	push	ax	;@4C66D
	mov	es, word ptr ds:[83A2h]	;@4C66E
	push	word ptr es:[di+8]	;@4C672
	push	word ptr [bp-0Ah]	;@4C676
	xor	ax, ax	;@4C679
	push	ax	;@4C67B
	push	ax	;@4C67C
	call	dword ptr ds:[82D8h]	;@4C67D
	mov	bx, word ptr [bp-2]	;@4C681
	mov	es, word ptr ds:[83A2h]	;@4C684
	mov	word ptr es:[bx+0Ah], ax	;@4C688
	mov	ax, 12h	;@4C68C
	push	ax	;@4C68F
	push	word ptr es:[di+8]	;@4C690
	push	word ptr [bp-4]	;@4C694
	push	di	;@4C697
	call	dword ptr ds:[82D4h]	;@4C698
	mov	word ptr [bp-6], ax	;@4C69C
	mov	ax, 31h	;@4C69F
	push	ax	;@4C6A2
	mov	bx, word ptr [bp-2]	;@4C6A3
	mov	es, word ptr ds:[83A2h]	;@4C6A6
	push	word ptr es:[bx+8]	;@4C6AA
	push	word ptr [bp-6]	;@4C6AE
	xor	ax, ax	;@4C6B1
	push	ax	;@4C6B3
	call	dword ptr ds:[82D4h]	;@4C6B4
	mov	word ptr [bp-8], ax	;@4C6B8
	mov	es, word ptr ds:[83A2h]	;@4C6BB
	cmp	word ptr es:[si], 33h	;@4C6BF
	jne	@@3	;@4C6C3
	push	word ptr [bp-8]	;@4C6C5
	push	word ptr es:[si+8]	;@4C6C8
	mov	al, byte ptr es:[si+0Ch]	;@4C6CC
	push	ax	;@4C6D0
	mov	al, byte ptr es:[si+0Dh]	;@4C6D1
	push	ax	;@4C6D5
	call	dword ptr ds:[82CCh]	;@4C6D6
	mov	word ptr [bp-8], ax	;@4C6DA
@@3:	mov	ax, word ptr [bp-8]	;@4C6DD
	pop	di	;@4C6E0
	pop	si	;@4C6E1
	mov	sp, bp	;@4C6E2
	pop	bp	;@4C6E4
	dec	bp	;@4C6E5
	ret	2	;@4C6E6
	push	bp	;@4C6E9
	mov	bp, sp	;@4C6EA
	push	si	;@4C6EC
	mov	si, word ptr [bp+6]	;@4C6ED
	jmp	short @@8	;@4C6F0
@@4:	mov	es, word ptr ds:[83A2h]	;@4C6F2
	mov	bx, word ptr es:[si]	;@4C6F6
	dec	bx	;@4C6F9
	cmp	bx, 35h	;@4C6FA
	ja	@@6	;@4C6FD
	shl	bx, 1	;@4C6FF
	jmp	word ptr cs:[bx+51Bh]	;@4C701
	jmp	short @@9	;@4C706
@@5:	mov	ax, 1	;@4C708
	jmp	short @@10	;@4C70B
	jmp	short @@7	;@4C70D
@@6:	mov	es, word ptr ds:[83A2h]	;@4C70F
	cmp	word ptr es:[si+0Ch], 0	;@4C713
	je	@@7	;@4C718
	push	word ptr es:[si+0Ch]	;@4C71A
	call	dword ptr ds:[8304h]	;@4C71E
	or	ax, ax	;@4C722
	je	@@7	;@4C724
	jmp	@@5	;@4C726
@@7:	mov	es, word ptr ds:[83A2h]	;@4C728
	mov	si, word ptr es:[si+0Ah]	;@4C72C
@@8:	or	si, si	;@4C730
	jne	@@4	;@4C732
@@9:	xor	ax, ax	;@4C734
@@10:	pop	si	;@4C736
	pop	bp	;@4C737
	retf	2	;@4C738
	db	0E6h, 4, 0E6h, 4, 0E6h, 4, 0E6h, 4, 0E6h, 4, 0E6h, 4, 0E6h, 4	;@4C73B
	db	0EFh, 4, 0EFh, 4, 0EFh, 4, 0EFh, 4, 0EFh, 4, 0EFh, 4, 0EFh, 4
	db	0EFh, 4, 0EFh, 4, 0EFh, 4, 0E8h, 4, 0E8h, 4, 0E8h, 4, 0E8h, 4
	db	0E8h, 4, 0E8h, 4, 0E8h, 4, 0E8h, 4, 0E8h, 4, 0E8h, 4, 0E8h, 4
	db	0EFh, 4, 0EFh, 4, 0EFh, 4, 0EFh, 4, 0EFh, 4, 0EFh, 4, 0E8h, 4
	db	0E8h, 4, 0EFh, 4, 0EFh, 4, 0EFh, 4, 0EFh, 4, 0EFh, 4, 0EFh, 4
	db	0EFh, 4, 0EFh, 4, 0EFh, 4, 0EFh, 4, 0EFh, 4, 0EFh, 4, 0EFh, 4
	db	0EFh, 4, 0EDh, 4, 0EFh, 4, 0EFh, 4, 0E8h, 4
O116	ends

G4C7A7	segment byte public 'CODE'
	db	0EEh, 3, 0D8h, 3, 75h, 1, 7, 1, 95h, 0, 25h, 0, 0, 0, 0, 0, 0	;@4C7A7
	db	0, 0, 0, 0, 0, 0, 0, 0
G4C7A7	ends

O117	segment para public 'CODE'
	assume	cs:O117
BCC_PARSE_DIAGNOSTIC:	inc	bp	;@4C7C0
	push	bp	;@4C7C1
	mov	bp, sp	;@4C7C2
	push	si	;@4C7C4
	mov	si, word ptr [bp+4]	;@4C7C5
	cmp	byte ptr ds:[64BCh], 0	;@4C7C8
	je	@@1	;@4C7CD
	push	si	;@4C7CF
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4C7D0
	jmp	short @@2	;@4C7D5
@@1:	push	si	;@4C7D7
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@4C7D8
	pop	cx	;@4C7DD
@@2:	pop	si	;@4C7DE
	pop	bp	;@4C7DF
	dec	bp	;@4C7E0
	ret	2	;@4C7E1
BCC_NODE_ERROR:	inc	bp	;@4C7E4
	push	bp	;@4C7E5
	mov	bp, sp	;@4C7E6
	push	si	;@4C7E8
	mov	si, word ptr [bp+4]	;@4C7E9
	cmp	byte ptr ds:[64BCh], 0	;@4C7EC
	je	@@1	;@4C7F1
	push	si	;@4C7F3
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4C7F4
	jmp	short @@2	;@4C7F9
@@1:	push	si	;@4C7FB
	db	9Ah, 0Dh, 1, 20h, 0	; lcall 0x20, 0x10d	;@4C7FC
	pop	cx	;@4C801
@@2:	pop	si	;@4C802
	pop	bp	;@4C803
	dec	bp	;@4C804
	ret	2	;@4C805
	push	bp	;@4C808
	mov	bp, sp	;@4C809
	push	word ptr [bp+0Ch]	;@4C80B
	push	word ptr [bp+0Ah]	;@4C80E
	push	ds	;@4C811
	les	bx, dword ptr [bp+6]	;@4C812
	push	word ptr es:[bx]	;@4C815
	db	9Ah, 0Ah, 0, 18h, 1	; lcall 0x118, 0xa	;@4C818
	pop	bp	;@4C81D
	retf	8	;@4C81E
L4C821:	push	bp	;@4C821
	mov	bp, sp	;@4C822
	sub	sp, 8	;@4C824
	push	si	;@4C827
	push	di	;@4C828
@@1:	mov	word ptr ds:[8470h], 69BAh	;@4C829
	mov	ax, word ptr ds:[84AEh]	;@4C82F
	cmp	ax, word ptr ds:[84A8h]	;@4C832
	jb	@@2	;@4C836
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@4C838
	jmp	short @@3	;@4C83D
@@2:	mov	bx, word ptr ds:[8498h]	;@4C83F
	mov	es, word ptr [bx]	;@4C843
	mov	bx, word ptr ds:[84AEh]	;@4C845
	inc	word ptr ds:[84AEh]	;@4C849
	mov	al, byte ptr es:[bx]	;@4C84D
@@3:	mov	ah, 0	;@4C850
	mov	word ptr [bp-4], ax	;@4C852
@@4:	mov	al, byte ptr [bp-4]	;@4C855
	push	ax	;@4C858
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@4C859
	xor	di, di	;@4C85E
	mov	ax, word ptr [bp-4]	;@4C860
	mov	word ptr [bp-2], ax	;@4C863
	mov	cx, 4Eh	;@4C866
	mov	bx, 299h	;@4C869
@@5:	mov	ax, word ptr cs:[bx]	;@4C86C
	cmp	ax, word ptr [bp-2]	;@4C86F
	je	@@6	;@4C872
	inc	bx	;@4C874
	inc	bx	;@4C875
	loop	@@5	;@4C876
	jmp	@@30	;@4C878
@@6:	jmp	word ptr cs:[bx+9Ch]	;@4C87B
	mov	al, byte ptr [bp-4]	;@4C880
	push	ax	;@4C883
	nop	;@4C884
	push	cs	;@4C885
	call	L4D07C	;@4C886
	jmp	@@1	;@4C889
	mov	ax, 5	;@4C88B
	jmp	@@31	;@4C88E
	mov	ax, 6	;@4C891
	jmp	@@31	;@4C894
	mov	ax, word ptr ds:[84AEh]	;@4C897
	cmp	ax, word ptr ds:[84A8h]	;@4C89A
	jb	@@7	;@4C89E
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@4C8A0
	jmp	short @@8	;@4C8A5
@@7:	mov	bx, word ptr ds:[8498h]	;@4C8A7
	mov	es, word ptr [bx]	;@4C8AB
	mov	bx, word ptr ds:[84AEh]	;@4C8AD
	inc	word ptr ds:[84AEh]	;@4C8B1
	mov	al, byte ptr es:[bx]	;@4C8B5
@@8:	mov	ah, 0	;@4C8B8
	mov	si, ax	;@4C8BA
	cmp	si, 2Ah	;@4C8BC
	jne	@@9	;@4C8BF
	db	9Ah, 43h, 0, 48h, 3	; lcall 0x348, 0x43	;@4C8C1
	jmp	short @@10	;@4C8C6
@@9:	cmp	si, 2Fh	;@4C8C8
	jne	@@11	;@4C8CB
	db	9Ah, 20h, 0, 48h, 3	; lcall 0x348, 0x20	;@4C8CD
@@10:	mov	word ptr ds:[8470h], 69BAh	;@4C8D2
	jmp	@@1	;@4C8D8
@@11:	dec	word ptr ds:[84AEh]	;@4C8DB
	jmp	@@30	;@4C8DF
	mov	word ptr ds:[8470h], 69BAh	;@4C8E2
	push	word ptr [bp-4]	;@4C8E8
	db	9Ah, 2Fh, 0, 50h, 3	; lcall 0x350, 0x2f	;@4C8EB
	mov	al, byte ptr ds:[171Bh]	;@4C8F0
	cbw	;@4C8F3
	mov	bx, ax	;@4C8F4
	mov	byte ptr [bx+69BAh], 0	;@4C8F6
	db	9Ah, 5Ch, 0, 50h, 3	; lcall 0x350, 0x5c	;@4C8FB
	mov	word ptr [bp-4], ax	;@4C900
	cmp	ax, 0FFFEh	;@4C903
	je	@@12	;@4C906
	cmp	word ptr [bp-4], -1	;@4C908
	je	@@12	;@4C90C
	jmp	@@4	;@4C90E
@@12:	push	ds	;@4C911
	mov	ax, 69BAh	;@4C912
	push	ax	;@4C915
	push	ds	;@4C916
	mov	ax, 2ACEh	;@4C917
	push	ax	;@4C91A
	mov	ax, 0F5h	;@4C91B
	push	ax	;@4C91E
	mov	ax, 4	;@4C91F
	push	ax	;@4C922
	push	word ptr ds:[2EA4h]	;@4C923
	push	word ptr ds:[2EA2h]	;@4C927
	db	9Ah, 9, 0, 0A0h, 0	; lcall 0xa0, 9	;@4C92B
	mov	word ptr [bp-6], dx	;@4C930
	mov	word ptr [bp-8], ax	;@4C933
	or	ax, word ptr [bp-6]	;@4C936
	je	@@13	;@4C939
	les	bx, dword ptr [bp-8]	;@4C93B
	mov	al, byte ptr es:[bx+3]	;@4C93E
	mov	byte ptr ds:[853Ah], al	;@4C942
	mov	al, byte ptr es:[bx+2]	;@4C945
	mov	ah, 0	;@4C949
	jmp	@@31	;@4C94B
@@13:	mov	ax, 31h	;@4C94E
	jmp	@@31	;@4C951
	mov	ax, word ptr ds:[84AEh]	;@4C954
	cmp	ax, word ptr ds:[84A8h]	;@4C957
	jb	@@14	;@4C95B
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@4C95D
	jmp	short @@15	;@4C962
@@14:	mov	bx, word ptr ds:[8498h]	;@4C964
	mov	es, word ptr [bx]	;@4C968
	mov	bx, word ptr ds:[84AEh]	;@4C96A
	inc	word ptr ds:[84AEh]	;@4C96E
	mov	al, byte ptr es:[bx]	;@4C972
@@15:	mov	ah, 0	;@4C975
	mov	word ptr [bp-4], ax	;@4C977
	cmp	word ptr [bp-4], 78h	;@4C97A
	je	@@16	;@4C97E
	cmp	word ptr [bp-4], 58h	;@4C980
	jne	@@17	;@4C984
@@16:	mov	di, 1	;@4C986
	jmp	short @@18	;@4C989
@@17:	dec	word ptr ds:[84AEh]	;@4C98B
@@18:	mov	ax, word ptr ds:[84AEh]	;@4C98F
	cmp	ax, word ptr ds:[84A8h]	;@4C992
	jb	@@19	;@4C996
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@4C998
	jmp	short @@20	;@4C99D
@@19:	mov	bx, word ptr ds:[8498h]	;@4C99F
	mov	es, word ptr [bx]	;@4C9A3
	mov	bx, word ptr ds:[84AEh]	;@4C9A5
	inc	word ptr ds:[84AEh]	;@4C9A9
	mov	al, byte ptr es:[bx]	;@4C9AD
@@20:	mov	ah, 0	;@4C9B0
	mov	word ptr [bp-4], ax	;@4C9B2
	mov	bx, word ptr [bp-4]	;@4C9B5
	mov	al, byte ptr [bx+5BA1h]	;@4C9B8
	cbw	;@4C9BC
	test	ax, 12h	;@4C9BD
	je	@@21	;@4C9C0
	mov	al, byte ptr [bp-4]	;@4C9C2
	push	ax	;@4C9C5
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@4C9C6
	jmp	@@18	;@4C9CB
@@21:	cmp	word ptr [bp-4], 2Eh	;@4C9CD
	je	@@22	;@4C9D1
	cmp	word ptr [bp-4], 68h	;@4C9D3
	je	@@22	;@4C9D7
	cmp	word ptr [bp-4], 48h	;@4C9D9
	jne	@@23	;@4C9DD
@@22:	mov	al, byte ptr [bp-4]	;@4C9DF
	push	ax	;@4C9E2
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@4C9E3
	jmp	short @@24	;@4C9E8
@@23:	dec	word ptr ds:[84AEh]	;@4C9EA
@@24:	or	di, di	;@4C9EE
	je	@@25	;@4C9F0
	mov	al, 48h	;@4C9F2
	push	ax	;@4C9F4
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@4C9F5
	jmp	short @@29	;@4C9FA
@@25:	jmp	short @@29	;@4C9FC
	mov	ax, 7	;@4C9FE
	jmp	short @@31	;@4CA01
	dec	word ptr ds:[84AEh]	;@4CA03
	mov	ax, 7Ch	;@4CA07
	jmp	short @@31	;@4CA0A
	mov	ax, 1	;@4CA0C
	jmp	short @@31	;@4CA0F
	mov	ax, 2Fh	;@4CA11
	jmp	short @@31	;@4CA14
@@26:	mov	ax, word ptr ds:[84AEh]	;@4CA16
	cmp	ax, word ptr ds:[84A8h]	;@4CA19
	jb	@@27	;@4CA1D
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@4CA1F
	jmp	short @@28	;@4CA24
@@27:	mov	bx, word ptr ds:[8498h]	;@4CA26
	mov	es, word ptr [bx]	;@4CA2A
	mov	bx, word ptr ds:[84AEh]	;@4CA2C
	inc	word ptr ds:[84AEh]	;@4CA30
	mov	al, byte ptr es:[bx]	;@4CA34
@@28:	mov	ah, 0	;@4CA37
	mov	word ptr [bp-4], ax	;@4CA39
	mov	al, byte ptr [bp-4]	;@4CA3C
	push	ax	;@4CA3F
	db	9Ah, 52h, 0, 48h, 3	; lcall 0x348, 0x52	;@4CA40
	cmp	word ptr [bp-4], 27h	;@4CA45
	jne	@@26	;@4CA49
@@29:	mov	ax, 32h	;@4CA4B
	jmp	short @@31	;@4CA4E
@@30:	mov	ax, 7Bh	;@4CA50
@@31:	pop	di	;@4CA53
	pop	si	;@4CA54
	mov	sp, bp	;@4CA55
	pop	bp	;@4CA57
	retf	;@4CA58
	db	9, 0, 0Ah, 0, 0Dh, 0, 1Ah, 0, 20h, 0, 24h, 0, 27h, 0, 28h, 0, 2Eh	;@4CA59
	db	0, 2Fh, 0, 30h, 0, 31h, 0, 32h, 0, 33h, 0, 34h, 0, 35h, 0, 36h
	db	0, 37h, 0, 38h, 0, 39h, 0, 3Bh, 0, 40h, 0, 41h, 0, 42h, 0, 43h
	db	0, 44h, 0, 45h, 0, 46h, 0, 47h, 0, 48h, 0, 49h, 0, 4Ah, 0, 4Bh
	db	0, 4Ch, 0, 4Dh, 0, 4Eh, 0, 4Fh, 0, 50h, 0, 51h, 0, 52h, 0, 53h
	db	0, 54h, 0, 55h, 0, 56h, 0, 57h, 0, 58h, 0, 59h, 0, 5Ah, 0, 5Fh
	db	0, 61h, 0, 62h, 0, 63h, 0, 64h, 0, 65h, 0, 66h, 0, 67h, 0, 68h
	db	0, 69h, 0, 6Ah, 0, 6Bh, 0, 6Ch, 0, 6Dh, 0, 6Eh, 0, 6Fh, 0, 70h
	db	0, 71h, 0, 72h, 0, 73h, 0, 74h, 0, 75h, 0, 76h, 0, 77h, 0, 78h
	db	0, 79h, 0, 7Ah, 0, 7Bh, 0, 7Dh, 0, 0FBh, 0, 0C0h, 0, 43h, 2, 43h
	db	2, 43h, 2, 0C0h, 0, 22h, 1, 56h, 2, 4Ch, 2, 51h, 2, 0D7h, 0, 94h
	db	1, 0CFh, 1, 0CFh, 1, 0CFh, 1, 0CFh, 1, 0CFh, 1, 0CFh, 1, 0CFh
	db	1, 0CFh, 1, 0CFh, 1, 3Eh, 2, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h
	db	1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h
	db	1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h
	db	1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h
	db	1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h
	db	1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h
	db	1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h, 1, 22h
	db	1, 22h, 1, 0CBh, 0, 0D1h, 0, 69h, 0
	push	bp	;@4CB91
	mov	bp, sp	;@4CB92
	sub	sp, 0Ah	;@4CB94
	push	si	;@4CB97
	push	di	;@4CB98
	mov	word ptr ds:[847Ch], 82h	;@4CB99
	xor	si, si	;@4CB9F
	mov	word ptr ds:[27B2h], 1	;@4CBA1
	mov	byte ptr ds:[79ECh], 1	;@4CBA7
@@32:	mov	word ptr [bp-4], 1	;@4CBAC
	mov	word ptr [bp-6], 0	;@4CBB1
	xor	di, di	;@4CBB6
	mov	word ptr ds:[873Eh], ds	;@4CBB8
	mov	word ptr ds:[873Ch], 853Bh	;@4CBBC
	call	BCC_LEX_TOKEN	;@4CBC2
	mov	word ptr [bp-2], ax	;@4CBC5
	mov	cx, 7	;@4CBC8
	mov	bx, 5D3h	;@4CBCB
@@33:	mov	ax, word ptr cs:[bx]	;@4CBCE
	cmp	ax, word ptr [bp-2]	;@4CBD1
	je	@@34	;@4CBD4
	inc	bx	;@4CBD6
	inc	bx	;@4CBD7
	loop	@@33	;@4CBD8
	jmp	@@35	;@4CBDA
@@34:	jmp	word ptr cs:[bx+0Eh]	;@4CBDD
	db	0B0h, 9, 50h, 90h, 0Eh, 0E8h, 93h, 4, 0C7h, 46h, 0FAh, 1, 0, 0E9h	;@4CBE1
	db	0C8h, 0, 0E8h, 0BBh, 1, 89h, 46h, 0FAh, 83h, 7Eh, 0FAh, 0, 75h
	db	3, 0E9h, 0BEh, 0, 0E8h, 97h, 2, 8Bh, 0F8h, 0E9h, 0B6h, 0, 0C7h
	db	6, 70h, 84h, 0BAh, 69h, 0BFh, 1, 0, 0E9h, 0AAh, 0, 0C7h, 6, 70h
	db	84h, 0BAh, 69h, 0Bh, 0F6h, 75h, 5, 0BEh, 1, 0, 0EBh, 8Eh, 0B8h
	db	47h, 0, 50h, 0E8h, 0BAh, 0FBh, 0EBh, 85h, 83h, 0FEh, 1, 75h, 6Fh
	db	0A1h, 0AEh, 84h, 3Bh, 6, 0A8h, 84h, 72h, 7, 9Ah, 3Eh, 0, 58h, 3
	db	0EBh, 11h, 8Bh, 1Eh, 98h, 84h, 8Eh, 7, 8Bh, 1Eh, 0AEh, 84h, 0FFh
	db	6, 0AEh, 84h, 26h, 8Ah, 7, 0B4h, 0, 89h, 46h, 0F8h, 83h, 7Eh, 0F8h
	db	1Ah, 75h, 0Eh, 0B8h, 1Dh, 0, 50h, 9Ah, 0Dh, 1, 20h, 0, 59h, 33h
	db	0F6h, 0EBh, 53h, 8Ah, 46h, 0F8h, 50h, 9Ah, 61h, 0, 50h, 3, 0A1h
	db	0EFh, 79h, 0A3h, 81h, 84h, 9Ah, 25h, 0, 58h, 3, 2Bh, 6, 56h, 84h
	db	40h, 0A3h, 83h, 84h, 0A1h, 0F1h, 79h, 0A3h, 7Fh, 84h, 8Ch, 1Eh
	db	3Eh, 87h, 0C7h, 6, 3Ch, 87h, 3Bh, 85h, 0C7h, 6, 70h, 84h, 0BAh
	db	69h, 0E9h, 11h, 0FFh, 0B8h, 65h, 1, 50h, 0E8h, 19h, 0FBh, 0C7h
	db	46h, 0FCh, 0, 0, 0C7h, 46h, 0FAh, 1, 0, 0B0h, 9, 50h, 90h, 0Eh
	db	0E8h, 0C3h, 3, 0E8h, 0DEh, 1, 8Bh, 0F8h
@@35:	mov	word ptr ds:[8470h], 69BAh	;@4CCBE
	or	si, si	;@4CCC4
	jne	@@36	;@4CCC6
	mov	si, 2	;@4CCC8
@@36:	cmp	word ptr [bp-6], 0	;@4CCCB
	jne	@@37	;@4CCCF
	jmp	@@40	;@4CCD1
@@37:	mov	al, 0	;@4CCD4
	push	ax	;@4CCD6
	nop	;@4CCD7
	push	cs	;@4CCD8
	call	L4D07C	;@4CCD9
	cmp	byte ptr ds:[65CAh], 0	;@4CCDC
	jne	@@38	;@4CCE1
	jmp	@@40	;@4CCE3
@@38:	mov	ax, word ptr ds:[65B4h]	;@4CCE6
	cmp	ax, word ptr ds:[65DCh]	;@4CCE9
	je	@@39	;@4CCED
	push	word ptr ds:[612Ah]	;@4CCEF
	push	ds	;@4CCF3
	mov	ax, 853Bh	;@4CCF4
	push	ax	;@4CCF7
	push	word ptr [bp-4]	;@4CCF8
	push	word ptr ds:[847Fh]	;@4CCFB
	push	word ptr ds:[8481h]	;@4CCFF
	db	9Ah, 2Fh, 0, 90h, 4	; lcall 0x490, 0x2f	;@4CD03
	push	ax	;@4CD08
	push	word ptr ds:[6102h]	;@4CD09
	db	9Ah, 43h, 0, 90h, 4	; lcall 0x490, 0x43	;@4CD0D
	jmp	short @@40	;@4CD12
@@39:	push	ds	;@4CD14
	mov	ax, 853Bh	;@4CD15
	push	ax	;@4CD18
	db	9Ah, 4, 0, 20h, 1	; lcall 0x120, 4	;@4CD19
	mov	word ptr [bp-8], ax	;@4CD1E
	push	ds	;@4CD21
	mov	ax, 7A62h	;@4CD22
	push	ax	;@4CD25
	mov	ax, word ptr [bp-8]	;@4CD26
	inc	ax	;@4CD29
	inc	ax	;@4CD2A
	push	ax	;@4CD2B
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4CD2C
	mov	word ptr [bp-0Ah], ax	;@4CD31
	push	word ptr ds:[88E4h]	;@4CD34
	call	dword ptr ds:[89F4h]	;@4CD38
	push	word ptr ds:[7A62h]	;@4CD3C
	push	word ptr [bp-0Ah]	;@4CD40
	push	ds	;@4CD43
	mov	ax, 853Bh	;@4CD44
	push	ax	;@4CD47
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@4CD48
	push	word ptr [bp-0Ah]	;@4CD4D
	db	9Ah, 3Eh, 0, 0C8h, 4	; lcall 0x4c8, 0x3e	;@4CD50
	push	word ptr ds:[7A62h]	;@4CD55
	push	word ptr [bp-0Ah]	;@4CD59
	push	ds	;@4CD5C
	mov	ax, 3324h	;@4CD5D
	push	ax	;@4CD60
	db	9Ah, 4, 0, 60h, 1	; lcall 0x160, 4	;@4CD61
	push	word ptr [bp-0Ah]	;@4CD66
	db	9Ah, 3Eh, 0, 0C8h, 4	; lcall 0x4c8, 0x3e	;@4CD69
@@40:	or	di, di	;@4CD6E
	je	@@41	;@4CD70
	cmp	si, 1	;@4CD72
	je	@@42	;@4CD75
	mov	ax, 47h	;@4CD77
	push	ax	;@4CD7A
	call	BCC_NODE_ERROR	;@4CD7B
	jmp	short @@42	;@4CD7E
@@41:	cmp	si, 1	;@4CD80
	jne	@@42	;@4CD83
	jmp	@@32	;@4CD85
@@42:	mov	byte ptr ds:[79ECh], 0	;@4CD88
	pop	di	;@4CD8D
	pop	si	;@4CD8E
	mov	sp, bp	;@4CD8F
	pop	bp	;@4CD91
	retf	;@4CD92
	db	1, 0, 2, 0, 3, 0, 4, 0, 5, 0, 6, 0, 7Ch, 0, 21h, 4, 31h, 4, 0E0h	;@4CD93
	db	4, 29h, 4, 54h, 4, 48h, 4, 6Ch, 4
BCC_PARSE_DECL:	inc	bp	;@4CDAF
	push	bp	;@4CDB0
	mov	bp, sp	;@4CDB1
	dec	sp	;@4CDB3
	dec	sp	;@4CDB4
	push	si	;@4CDB5
	push	di	;@4CDB6
	mov	al, byte ptr ds:[853Ah]	;@4CDB7
	mov	ah, 0	;@4CDBA
	mov	di, ax	;@4CDBC
	mov	al, 9	;@4CDBE
	push	ax	;@4CDC0
	nop	;@4CDC1
	push	cs	;@4CDC2
	call	L4D07C	;@4CDC3
	push	cs	;@4CDC6
	call	L4C821	;@4CDC7
	mov	si, ax	;@4CDCA
	cmp	ax, 7Eh	;@4CDCC
	je	@@4	;@4CDCF
	cmp	ax, 7Fh	;@4CDD1
	je	@@2	;@4CDD4
	cmp	ax, 80h	;@4CDD6
	je	@@1	;@4CDD9
	jmp	short @@7	;@4CDDB
@@1:	or	di, 100h	;@4CDDD
	call	BCC_LEX_ADVANCE	;@4CDE1
	push	cs	;@4CDE4
	call	L4C821	;@4CDE5
	mov	si, ax	;@4CDE8
	jmp	short @@7	;@4CDEA
@@2:	push	cs	;@4CDEC
	call	L4C821	;@4CDED
	mov	si, ax	;@4CDF0
	cmp	ax, 81h	;@4CDF2
	je	@@3	;@4CDF5
	jmp	short @@5	;@4CDF7
@@3:	or	di, 200h	;@4CDF9
	call	BCC_LEX_ADVANCE	;@4CDFD
	push	cs	;@4CE00
	call	L4C821	;@4CE01
	mov	si, ax	;@4CE04
	jmp	short @@7	;@4CE06
@@4:	push	cs	;@4CE08
	call	L4C821	;@4CE09
	mov	si, ax	;@4CE0C
	cmp	ax, 81h	;@4CE0E
	je	@@6	;@4CE11
@@5:	call	BCC_LEX_ADVANCE	;@4CE13
	jmp	short @@7	;@4CE16
@@6:	or	di, 400h	;@4CE18
	call	BCC_LEX_ADVANCE	;@4CE1C
	push	cs	;@4CE1F
	call	L4C821	;@4CE20
	mov	si, ax	;@4CE23
@@7:	mov	word ptr [bp-2], si	;@4CE25
	mov	cx, 0Ch	;@4CE28
	mov	bx, 6AAh	;@4CE2B
@@8:	mov	ax, word ptr cs:[bx]	;@4CE2E
	cmp	ax, word ptr [bp-2]	;@4CE31
	je	@@9	;@4CE34
	inc	bx	;@4CE36
	inc	bx	;@4CE37
	loop	@@8	;@4CE38
	jmp	short @@10	;@4CE3A
@@9:	jmp	word ptr cs:[bx+18h]	;@4CE3C
	db	0A1h, 0B4h, 65h, 3Bh, 6, 0DCh, 65h, 74h, 14h, 57h, 0FFh, 1Eh, 44h	;@4CE40
	db	83h, 0E8h, 49h, 0, 0Bh, 0C0h, 74h, 4, 0FFh, 0Eh, 0AEh, 84h, 33h
	db	0C0h, 0EBh, 6
@@10:	call	BCC_LEX_ADVANCE	;@4CE5D
	mov	ax, 1	;@4CE60
	pop	di	;@4CE63
	pop	si	;@4CE64
	mov	sp, bp	;@4CE65
	pop	bp	;@4CE67
	dec	bp	;@4CE68
	ret	;@4CE69
	db	31h, 0, 74h, 0, 75h, 0, 76h, 0, 77h, 0, 78h, 0, 7Bh, 0, 7Ch, 0	;@4CE6A
	db	7Dh, 0, 7Eh, 0, 7Fh, 0, 80h, 0, 80h, 6, 80h, 6, 80h, 6, 80h, 6
	db	80h, 6, 80h, 6, 80h, 6, 80h, 6, 80h, 6, 80h, 6, 80h, 6, 80h, 6
BCC_PARSE_EXPR:	inc	bp	;@4CE9A
	push	bp	;@4CE9B
	mov	bp, sp	;@4CE9C
	sub	sp, 6	;@4CE9E
	push	si	;@4CEA1
	push	di	;@4CEA2
@@1:	push	cs	;@4CEA3
	call	L4C821	;@4CEA4
	mov	word ptr [bp-2], ax	;@4CEA7
	mov	cx, 10h	;@4CEAA
	mov	bx, 796h	;@4CEAD
@@2:	mov	ax, word ptr cs:[bx]	;@4CEB0
	cmp	ax, word ptr [bp-2]	;@4CEB3
	je	@@3	;@4CEB6
	inc	bx	;@4CEB8
	inc	bx	;@4CEB9
	loop	@@2	;@4CEBA
	jmp	@@5	;@4CEBC
@@3:	jmp	word ptr cs:[bx+20h]	;@4CEBF
	db	33h, 0C0h, 0E9h, 87h, 0, 0B8h, 1, 0, 0EBh, 0F8h, 0EBh, 0F4h	;@4CEC3
@@4:	call	BCC_LEX_ADVANCE	;@4CECF
	jmp	@@1	;@4CED2
	db	0C6h, 46h, 0FAh, 5Fh, 0A0h, 0BAh, 69h, 98h, 50h, 9Ah, 33h, 0, 28h	;@4CED4
	db	1, 88h, 46h, 0FBh, 0A0h, 0BBh, 69h, 98h, 50h, 9Ah, 33h, 0, 28h
	db	1, 88h, 46h, 0FCh, 0C6h, 46h, 0FDh, 0, 0BEh, 0D8h, 27h, 0EBh, 22h
	db	1Eh, 0FFh, 34h, 16h, 8Dh, 46h, 0FAh, 50h, 9Ah, 9, 0, 10h, 1, 0Bh
	db	0C0h, 75h, 0Eh, 8Ah, 4Ch, 2, 0B8h, 1, 0, 0D3h, 0E0h, 9, 6, 17h
	db	89h, 0EBh, 8, 83h, 0C6h, 7, 83h, 3Ch, 0, 75h, 0D9h, 0EBh, 0ABh
	db	0E8h, 39h, 1, 0Eh, 0E8h, 0F6h, 0F8h, 0EBh, 0A2h, 0FFh, 1Eh, 0E8h
	db	82h, 0EBh, 9Ch, 0FFh, 1Eh, 40h, 83h, 8Bh, 0F8h, 0Bh, 0FFh, 75h
	db	2, 0EBh, 84h, 83h, 0FFh, 1, 74h, 3, 0E9h, 5Ch, 0FFh, 0E8h, 16h
	db	1, 0E9h, 56h, 0FFh
@@5:	jmp	@@4	;@4CF4D
	db	5Fh, 5Eh, 8Bh, 0E5h, 5Dh, 4Dh, 0C3h, 6, 0, 7, 0, 2Fh, 0, 31h, 0	;@4CF4F
	db	32h, 0, 74h, 0, 76h, 0, 77h, 0, 78h, 0, 79h, 0, 7Ah, 0, 7Ch, 0
	db	7Dh, 0, 7Eh, 0, 7Fh, 0, 80h, 0, 8, 7, 0Dh, 7, 73h, 7, 6Dh, 7, 0Fh
	db	7, 71h, 7, 71h, 7, 71h, 7, 71h, 7, 64h, 7, 14h, 7, 3, 7, 71h, 7
	db	71h, 7, 71h, 7, 71h, 7
BCC_LEX_TOKEN:	inc	bp	;@4CF96
	push	bp	;@4CF97
	mov	bp, sp	;@4CF98
	dec	sp	;@4CF9A
	dec	sp	;@4CF9B
	push	si	;@4CF9C
	mov	byte ptr [bp-1], 9	;@4CF9D
	push	cs	;@4CFA1
	call	L4C821	;@4CFA2
	mov	si, ax	;@4CFA5
	cmp	si, 7Ch	;@4CFA7
	je	@@1	;@4CFAA
	cmp	si, 5	;@4CFAC
	je	@@1	;@4CFAF
	cmp	si, 6	;@4CFB1
	jne	@@2	;@4CFB4
@@1:	mov	ax, si	;@4CFB6
	jmp	@@12	;@4CFB8
@@2:	cmp	si, 7Dh	;@4CFBB
	jne	@@3	;@4CFBE
	mov	al, byte ptr [bp-1]	;@4CFC0
	push	ax	;@4CFC3
	nop	;@4CFC4
	push	cs	;@4CFC5
	call	L4D07C	;@4CFC6
	call	BCC_LEX_ADVANCE	;@4CFC9
	push	cs	;@4CFCC
	call	L4C821	;@4CFCD
	mov	si, ax	;@4CFD0
	mov	byte ptr [bp-1], 20h	;@4CFD2
@@3:	cmp	si, 74h	;@4CFD6
	je	@@4	;@4CFD9
	cmp	si, 77h	;@4CFDB
	je	@@4	;@4CFDE
	cmp	si, 75h	;@4CFE0
	jne	@@6	;@4CFE3
@@4:	cmp	si, 75h	;@4CFE5
	jne	@@5	;@4CFE8
	or	word ptr ds:[8917h], 1055h	;@4CFEA
@@5:	mov	al, byte ptr [bp-1]	;@4CFF0
	push	ax	;@4CFF3
	nop	;@4CFF4
	push	cs	;@4CFF5
	call	L4D07C	;@4CFF6
	jmp	short @@8	;@4CFF9
@@6:	cmp	si, 78h	;@4CFFB
	jne	@@7	;@4CFFE
	mov	al, byte ptr [bp-1]	;@4D000
	push	ax	;@4D003
	nop	;@4D004
	push	cs	;@4D005
	call	L4D07C	;@4D006
	call	BCC_LEX_ADVANCE	;@4D009
	mov	ax, 2	;@4D00C
	jmp	short @@12	;@4D00F
@@7:	cmp	si, 76h	;@4D011
	jne	@@9	;@4D014
	mov	al, byte ptr [bp-1]	;@4D016
	push	ax	;@4D019
	nop	;@4D01A
	push	cs	;@4D01B
	call	L4D07C	;@4D01C
	call	BCC_LEX_ADVANCE	;@4D01F
	push	cs	;@4D022
	call	L4C821	;@4D023
	mov	si, ax	;@4D026
	cmp	si, 77h	;@4D028
	jne	@@11	;@4D02B
@@8:	call	BCC_LEX_ADVANCE	;@4D02D
	mov	ax, 1	;@4D030
	jmp	short @@12	;@4D033
@@9:	cmp	si, 2Fh	;@4D035
	jne	@@10	;@4D038
	mov	al, byte ptr [bp-1]	;@4D03A
	push	ax	;@4D03D
	nop	;@4D03E
	push	cs	;@4D03F
	call	L4D07C	;@4D040
	call	BCC_LEX_ADVANCE	;@4D043
	mov	ax, 4	;@4D046
	jmp	short @@12	;@4D049
@@10:	mov	al, byte ptr [bp-1]	;@4D04B
	push	ax	;@4D04E
	nop	;@4D04F
	push	cs	;@4D050
	call	L4D07C	;@4D051
@@11:	call	BCC_LEX_ADVANCE	;@4D054
	mov	ax, 3	;@4D057
@@12:	pop	si	;@4D05A
	mov	sp, bp	;@4D05B
	pop	bp	;@4D05D
	dec	bp	;@4D05E
	ret	;@4D05F
BCC_LEX_ADVANCE:	inc	bp	;@4D060
	push	bp	;@4D061
	mov	bp, sp	;@4D062
	push	si	;@4D064
	mov	si, 69BAh	;@4D065
	jmp	short @@2	;@4D068
@@1:	mov	al, byte ptr [si]	;@4D06A
	push	ax	;@4D06C
	nop	;@4D06D
	push	cs	;@4D06E
	call	L4D07C	;@4D06F
	inc	si	;@4D072
@@2:	cmp	byte ptr [si], 0	;@4D073
	jne	@@1	;@4D076
	pop	si	;@4D078
	pop	bp	;@4D079
	dec	bp	;@4D07A
	ret	;@4D07B
L4D07C:	push	bp	;@4D07C
	mov	bp, sp	;@4D07D
	cmp	word ptr ds:[873Ch], 871Bh	;@4D07F
	jae	@@1	;@4D085
	les	bx, dword ptr ds:[873Ch]	;@4D087
	mov	al, byte ptr [bp+6]	;@4D08B
	mov	byte ptr es:[bx], al	;@4D08E
	inc	word ptr ds:[873Ch]	;@4D091
	jmp	short @@2	;@4D095
@@1:	cmp	byte ptr [bp+6], 0	;@4D097
	jne	@@2	;@4D09B
	mov	ax, 0Eh	;@4D09D
	push	ax	;@4D0A0
	call	BCC_NODE_ERROR	;@4D0A1
@@2:	pop	bp	;@4D0A4
	retf	2	;@4D0A5
	push	bp	;@4D0A8
	mov	bp, sp	;@4D0A9
	push	si	;@4D0AB
@@3:	mov	ax, word ptr ds:[84AEh]	;@4D0AC
	cmp	ax, word ptr ds:[84A8h]	;@4D0AF
	jb	@@4	;@4D0B3
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@4D0B5
	jmp	short @@5	;@4D0BA
@@4:	mov	bx, word ptr ds:[8498h]	;@4D0BC
	mov	es, word ptr [bx]	;@4D0C0
	mov	bx, word ptr ds:[84AEh]	;@4D0C2
	inc	word ptr ds:[84AEh]	;@4D0C6
	mov	al, byte ptr es:[bx]	;@4D0CA
@@5:	mov	ah, 0	;@4D0CD
	mov	si, ax	;@4D0CF
	cmp	si, 0Dh	;@4D0D1
	jne	@@6	;@4D0D4
	jmp	@@16	;@4D0D6
@@6:	cmp	si, 0Ah	;@4D0D9
	jne	@@7	;@4D0DC
	jmp	@@16	;@4D0DE
@@7:	cmp	si, 3Bh	;@4D0E1
	je	@@16	;@4D0E4
	cmp	si, 27h	;@4D0E6
	jne	@@11	;@4D0E9
@@8:	mov	ax, word ptr ds:[84AEh]	;@4D0EB
	cmp	ax, word ptr ds:[84A8h]	;@4D0EE
	jb	@@9	;@4D0F2
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@4D0F4
	jmp	short @@10	;@4D0F9
@@9:	mov	bx, word ptr ds:[8498h]	;@4D0FB
	mov	es, word ptr [bx]	;@4D0FF
	mov	bx, word ptr ds:[84AEh]	;@4D101
	inc	word ptr ds:[84AEh]	;@4D105
	mov	al, byte ptr es:[bx]	;@4D109
@@10:	mov	ah, 0	;@4D10C
	mov	si, ax	;@4D10E
	cmp	si, 27h	;@4D110
	jne	@@8	;@4D113
	jmp	@@3	;@4D115
@@11:	cmp	si, 2Fh	;@4D117
	jne	@@3	;@4D11A
	mov	ax, word ptr ds:[84AEh]	;@4D11C
	cmp	ax, word ptr ds:[84A8h]	;@4D11F
	jb	@@12	;@4D123
	db	9Ah, 3Eh, 0, 58h, 3	; lcall 0x358, 0x3e	;@4D125
	jmp	short @@13	;@4D12A
@@12:	mov	bx, word ptr ds:[8498h]	;@4D12C
	mov	es, word ptr [bx]	;@4D130
	mov	bx, word ptr ds:[84AEh]	;@4D132
	inc	word ptr ds:[84AEh]	;@4D136
	mov	al, byte ptr es:[bx]	;@4D13A
@@13:	mov	ah, 0	;@4D13D
	mov	si, ax	;@4D13F
	cmp	si, 2Ah	;@4D141
	jne	@@14	;@4D144
	db	9Ah, 43h, 0, 48h, 3	; lcall 0x348, 0x43	;@4D146
	jmp	@@3	;@4D14B
@@14:	cmp	si, 2Fh	;@4D14E
	jne	@@15	;@4D151
	db	9Ah, 20h, 0, 48h, 3	; lcall 0x348, 0x20	;@4D153
	jmp	@@3	;@4D158
@@15:	dec	word ptr ds:[84AEh]	;@4D15B
	jmp	@@3	;@4D15F
@@16:	pop	si	;@4D162
	pop	bp	;@4D163
	retf	;@4D164
O117	ends

G4D165	segment byte public 'CODE'
	db	83h, 2, 62h, 2, 38h, 2, 26h, 2, 9, 2, 0DBh, 1, 0A0h, 1, 6Eh, 1	;@4D165
	db	3Eh, 1, 2Eh, 1, 10h, 1, 4, 1, 0E3h, 0, 9Ch, 0, 7Bh, 0, 5Bh, 0
	db	3Fh, 0, 37h, 0, 1Bh, 0, 13h, 0, 46h, 7, 2Dh, 7, 20h, 7, 0ACh, 5
	db	0A4h, 5, 93h, 5, 8Bh, 5, 6Fh, 5, 5Ch, 5, 50h, 5, 46h, 5, 0BDh
	db	4, 0B2h, 4, 0A4h, 4, 7Dh, 4, 96h, 9, 89h, 9, 68h, 9, 37h, 9, 0F8h
	db	8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0
G4D165	ends

O118	segment para public 'CODE'
	assume	cs:O118
TREE_ASSERT:	push	bp	;@4D1D0
	mov	bp, sp	;@4D1D1
	cmp	word ptr ds:[60DEh], 8	;@4D1D3
	jne	@@1	;@4D1D8
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4D1DA
	jmp	short @@2	;@4D1DF
@@1:	mov	ax, word ptr ds:[60DEh]	;@4D1E1
	cmp	ax, word ptr [bp+6]	;@4D1E4
	je	@@2	;@4D1E7
	mov	ax, 0CAh	;@4D1E9
	push	ax	;@4D1EC
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4D1ED
@@2:	pop	bp	;@4D1F2
	retf	2	;@4D1F3
TOKEN_IS_TYPE_START_BODY:	push	bp	;@4D1F6
	mov	bp, sp	;@4D1F7
	les	bx, dword ptr [bp+6]	;@4D1F9
	cmp	word ptr es:[bx], 31h	;@4D1FC
	jne	@@3	;@4D200
	push	word ptr es:[bx+9]	;@4D202
	nop	;@4D206
	push	cs	;@4D207
	call	TYPE_LOOKUP	;@4D208
	or	ax, ax	;@4D20B
	je	@@2	;@4D20D
@@1:	mov	ax, 1	;@4D20F
	jmp	short @@8	;@4D212
@@2:	jmp	short @@7	;@4D214
	db	0EBh, 2Fh	;@4D216
@@3:	les	bx, dword ptr [bp+6]	;@4D218
	mov	bx, word ptr es:[bx]	;@4D21B
	shl	bx, 1	;@4D21E
	test	word ptr [bx+7D3h], 8	;@4D220
	jne	@@6	;@4D226
	mov	al, byte ptr ds:[64BCh]	;@4D228
	mov	ah, 0	;@4D22B
	push	ax	;@4D22D
	mov	bx, word ptr [bp+6]	;@4D22E
	cmp	word ptr es:[bx], 2Bh	;@4D231
	jne	@@4	;@4D235
	mov	ax, 1	;@4D237
	jmp	short @@5	;@4D23A
@@4:	xor	ax, ax	;@4D23C
@@5:	pop	dx	;@4D23E
	test	dx, ax	;@4D23F
	je	@@7	;@4D241
@@6:	jmp	@@1	;@4D243
@@7:	xor	ax, ax	;@4D245
@@8:	pop	bp	;@4D247
	retf	4	;@4D248
TYPE_LOOKUP:	push	bp	;@4D24B
	mov	bp, sp	;@4D24C
	push	si	;@4D24E
	push	di	;@4D24F
	mov	di, word ptr [bp+6]	;@4D250
	push	di	;@4D253
	db	9Ah, 0B1h, 0, 28h, 3	; lcall 0x328, 0xb1	;@4D254
	mov	si, ax	;@4D259
	or	si, si	;@4D25B
	jne	@@1	;@4D25D
	cmp	word ptr ds:[6654h], 0	;@4D25F
	je	@@1	;@4D264
	push	di	;@4D266
	push	word ptr ds:[6654h]	;@4D267
	db	9Ah, 39h, 0, 40h, 5	; lcall 0x540, 0x39	;@4D26B
	or	ax, ax	;@4D270
	je	@@1	;@4D272
	jmp	short @@5	;@4D274
@@1:	or	si, si	;@4D276
	jne	@@2	;@4D278
	push	di	;@4D27A
	push	word ptr ds:[65F8h]	;@4D27B
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@4D27F
	mov	si, ax	;@4D284
@@2:	or	si, si	;@4D286
	je	@@4	;@4D288
	mov	es, word ptr ds:[662Ch]	;@4D28A
	mov	al, byte ptr es:[si+7]	;@4D28E
	mov	ah, 0	;@4D292
	sar	ax, 1	;@4D294
	sar	ax, 1	;@4D296
	sar	ax, 1	;@4D298
	cmp	ax, 8	;@4D29A
	je	@@3	;@4D29D
	cmp	byte ptr ds:[64BCh], 0	;@4D29F
	je	@@4	;@4D2A4
	mov	al, byte ptr es:[si+7]	;@4D2A6
	mov	ah, 0	;@4D2AA
	sar	ax, 1	;@4D2AC
	sar	ax, 1	;@4D2AE
	sar	ax, 1	;@4D2B0
	cmp	ax, 0Bh	;@4D2B2
	jne	@@4	;@4D2B5
@@3:	mov	es, word ptr ds:[662Ch]	;@4D2B7
	mov	ax, word ptr es:[si+4]	;@4D2BB
	jmp	short @@6	;@4D2BF
@@4:	cmp	byte ptr ds:[64BCh], 0	;@4D2C1
	je	@@5	;@4D2C6
	or	si, si	;@4D2C8
	jne	@@5	;@4D2CA
	push	di	;@4D2CC
	push	word ptr ds:[60E2h]	;@4D2CD
	db	9Ah, 7Fh, 0, 28h, 3	; lcall 0x328, 0x7f	;@4D2D1
	mov	si, ax	;@4D2D6
	or	si, si	;@4D2D8
	je	@@5	;@4D2DA
	jmp	@@3	;@4D2DC
@@5:	xor	ax, ax	;@4D2DE
@@6:	pop	di	;@4D2E0
	pop	si	;@4D2E1
	pop	bp	;@4D2E2
	retf	2	;@4D2E3
REQUIRE_TOKEN_BODY:	push	bp	;@4D2E6
	mov	bp, sp	;@4D2E7
	mov	ax, word ptr ds:[60DEh]	;@4D2E9
	cmp	ax, word ptr [bp+8]	;@4D2EC
	jne	@@1	;@4D2EF
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4D2F1
	jmp	short @@2	;@4D2F6
@@1:	push	word ptr [bp+6]	;@4D2F8
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4D2FB
@@2:	pop	bp	;@4D300
	retf	4	;@4D301
TREE_INVOKE:	push	bp	;@4D304
	mov	bp, sp	;@4D305
	mov	ax, word ptr ds:[60DEh]	;@4D307
	cmp	ax, word ptr [bp+0Ch]	;@4D30A
	jne	@@1	;@4D30D
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4D30F
	jmp	short @@2	;@4D314
@@1:	push	word ptr [bp+0Ah]	;@4D316
	push	word ptr [bp+8]	;@4D319
	push	word ptr [bp+6]	;@4D31C
	xor	ax, ax	;@4D31F
	xor	dx, dx	;@4D321
	push	ax	;@4D323
	push	dx	;@4D324
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4D325
	mov	byte ptr ds:[6694h], 1	;@4D32A
@@2:	pop	bp	;@4D32F
	retf	8	;@4D330
EMIT_ARGS:	push	bp	;@4D333
	mov	bp, sp	;@4D334
	dec	sp	;@4D336
	dec	sp	;@4D337
	push	si	;@4D338
	push	di	;@4D339
	xor	si, si	;@4D33A
	db	9Ah, 25h, 0, 0A8h, 4	; lcall 0x4a8, 0x25	;@4D33C
	les	bx, dword ptr [bp+0Ah]	;@4D341
	mov	word ptr es:[bx], ax	;@4D344
	jmp	short @@4	;@4D347
@@1:	xor	di, di	;@4D349
	jmp	short @@3	;@4D34B
@@2:	inc	si	;@4D34D
	cmp	byte ptr ds:[65CAh], 0	;@4D34E
	je	@@3	;@4D353
	mov	al, byte ptr [bp-2]	;@4D355
	push	ax	;@4D358
	db	9Ah, 2Ah, 0, 0A8h, 4	; lcall 0x4a8, 0x2a	;@4D359
@@3:	mov	ax, di	;@4D35E
	inc	di	;@4D360
	push	ax	;@4D361
	db	9Ah, 2Ah, 0, 30h, 3	; lcall 0x330, 0x2a	;@4D362
	mov	word ptr [bp-2], ax	;@4D367
	cmp	ax, 0FFFFh	;@4D36A
	jne	@@2	;@4D36D
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4D36F
@@4:	cmp	word ptr ds:[659Eh], 34h	;@4D374
	je	@@1	;@4D379
	mov	ax, si	;@4D37B
	inc	ax	;@4D37D
	les	bx, dword ptr [bp+6]	;@4D37E
	mov	word ptr es:[bx], ax	;@4D381
	cmp	byte ptr ds:[65CAh], 0	;@4D384
	je	@@5	;@4D389
	mov	al, 0	;@4D38B
	push	ax	;@4D38D
	db	9Ah, 2Ah, 0, 0A8h, 4	; lcall 0x4a8, 0x2a	;@4D38E
@@5:	cmp	byte ptr ds:[65CAh], 0	;@4D393
	je	@@6	;@4D398
	cmp	byte ptr ds:[1728h], 0	;@4D39A
	je	@@6	;@4D39F
	les	bx, dword ptr [bp+0Ah]	;@4D3A1
	push	word ptr es:[bx]	;@4D3A4
	db	9Ah, 20h, 0, 0A8h, 4	; lcall 0x4a8, 0x20	;@4D3A7
	les	bx, dword ptr [bp+0Ah]	;@4D3AC
	mov	word ptr es:[bx], ax	;@4D3AF
@@6:	pop	di	;@4D3B2
	pop	si	;@4D3B3
	mov	sp, bp	;@4D3B4
	pop	bp	;@4D3B6
	retf	8	;@4D3B7
CONST_EXPR_VALUE_BODY:	push	bp	;@4D3BA
	mov	bp, sp	;@4D3BB
	push	si	;@4D3BD
	push	word ptr [bp+0Ah]	;@4D3BE
	db	9Ah, 25h, 0, 0D0h, 2	; lcall 0x2d0, 0x25	;@4D3C1
	mov	si, ax	;@4D3C6
	push	si	;@4D3C8
	push	word ptr ds:[60E4h]	;@4D3C9
	db	9Ah, 20h, 0, 0D8h, 1	; lcall 0x1d8, 0x20	;@4D3CD
	push	ax	;@4D3D2
	mov	al, 0	;@4D3D3
	push	ax	;@4D3D5
	db	9Ah, 61h, 0, 18h, 3	; lcall 0x318, 0x61	;@4D3D6
	mov	si, ax	;@4D3DB
	mov	es, word ptr ds:[83A2h]	;@4D3DD
	cmp	word ptr es:[si], 0	;@4D3E1
	jne	@@1	;@4D3E5
	les	bx, dword ptr [bp+6]	;@4D3E7
	mov	word ptr es:[bx+2], 0	;@4D3EA
	mov	word ptr es:[bx], 1	;@4D3F0
	jmp	short @@3	;@4D3F5
@@1:	push	si	;@4D3F7
	db	9Ah, 57h, 0, 0D8h, 2	; lcall 0x2d8, 0x57	;@4D3F8
	or	al, al	;@4D3FD
	je	@@2	;@4D3FF
	mov	es, word ptr ds:[83A2h]	;@4D401
	mov	ax, word ptr es:[si+0Ch]	;@4D405
	mov	dx, word ptr es:[si+0Ah]	;@4D409
	les	bx, dword ptr [bp+6]	;@4D40D
	mov	word ptr es:[bx+2], ax	;@4D410
	mov	word ptr es:[bx], dx	;@4D414
	jmp	short @@3	;@4D417
@@2:	mov	ax, 0F1h	;@4D419
	push	ax	;@4D41C
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4D41D
@@3:	push	si	;@4D422
	db	9Ah, 43h, 0, 0D8h, 2	; lcall 0x2d8, 0x43	;@4D423
	pop	si	;@4D428
	pop	bp	;@4D429
	retf	6	;@4D42A
O118	ends

G4D42D	segment byte public 'CODE'
	db	56h, 2, 50h, 2, 2Bh, 2, 9, 2, 0, 2, 0F4h, 1, 0DAh, 1, 0C1h, 1	;@4D42D
	db	0A2h, 1, 95h, 1, 8Ch, 1, 6Fh, 1, 58h, 1, 42h, 1, 2Eh, 1, 24h, 1
	db	4, 1, 0B2h, 0, 9Eh, 0, 87h, 0, 20h, 0, 0Dh, 0, 0, 0, 0, 0, 0, 0
	db	0
G4D42D	ends

O119	segment para public 'CODE'
	assume	cs:O119
L4D460:	push	bp	;@4D460
	mov	bp, sp	;@4D461
	dec	sp	;@4D463
	dec	sp	;@4D464
	push	si	;@4D465
	push	di	;@4D466
	mov	si, word ptr [bp+8]	;@4D467
	or	si, si	;@4D46A
	jne	@@1	;@4D46C
	jmp	@@11	;@4D46E
@@1:	mov	es, word ptr ds:[65B6h]	;@4D471
	cmp	word ptr es:[si], 14h	;@4D475
	jne	@@8	;@4D479
	mov	bx, word ptr es:[si+5]	;@4D47B
	mov	es, word ptr ds:[615Ah]	;@4D47F
	mov	bx, word ptr es:[bx+6]	;@4D483
	mov	es, word ptr ds:[662Ch]	;@4D487
	cmp	word ptr es:[bx+2], 0	;@4D48B
	je	@@2	;@4D490
	jmp	@@11	;@4D492
@@2:	cmp	word ptr [bp+6], 35h	;@4D495
	je	@@3	;@4D499
	mov	ax, 0EEh	;@4D49B
	push	ax	;@4D49E
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4D49F
@@3:	mov	es, word ptr ds:[65B6h]	;@4D4A4
	mov	bx, word ptr es:[si+5]	;@4D4A8
	mov	es, word ptr ds:[615Ah]	;@4D4AC
	mov	di, word ptr es:[bx+2]	;@4D4B0
	push	si	;@4D4B4
	mov	al, 0	;@4D4B5
	push	ax	;@4D4B7
	db	9Ah, 34h, 0, 0D8h, 2	; lcall 0x2d8, 0x34	;@4D4B8
	mov	word ptr [bp-2], ax	;@4D4BD
	jmp	short @@7	;@4D4C0
@@4:	mov	es, word ptr ds:[7AC0h]	;@4D4C2
	test	byte ptr es:[di+4], 3	;@4D4C6
	jne	@@5	;@4D4CB
	push	di	;@4D4CD
	push	word ptr [bp-2]	;@4D4CE
	db	9Ah, 0ACh, 0, 28h, 3	; lcall 0x328, 0xac	;@4D4D1
	jmp	short @@6	;@4D4D6
@@5:	mov	ax, 112h	;@4D4D8
	push	ax	;@4D4DB
	mov	es, word ptr ds:[7AC0h]	;@4D4DC
	push	word ptr es:[di+2]	;@4D4E0
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@4D4E4
@@6:	mov	es, word ptr ds:[7AC0h]	;@4D4E9
	mov	di, word ptr es:[di]	;@4D4ED
@@7:	or	di, di	;@4D4F0
	jne	@@4	;@4D4F2
	jmp	short @@11	;@4D4F4
@@8:	mov	es, word ptr ds:[65B6h]	;@4D4F6
	cmp	word ptr es:[si], 13h	;@4D4FA
	jne	@@10	;@4D4FE
	mov	bx, word ptr es:[si+5]	;@4D500
	mov	es, word ptr ds:[615Ah]	;@4D504
	mov	bx, word ptr es:[bx+6]	;@4D508
	mov	es, word ptr ds:[662Ch]	;@4D50C
	cmp	word ptr es:[bx+2], 0	;@4D510
	jne	@@9	;@4D515
	jmp	short @@10	;@4D517
@@9:	cmp	word ptr [bp+6], 36h	;@4D519
	je	@@11	;@4D51D
	cmp	word ptr [bp+6], 35h	;@4D51F
	je	@@11	;@4D523
	cmp	word ptr [bp+6], 82h	;@4D525
	je	@@11	;@4D52A
	mov	ax, 102h	;@4D52C
	push	ax	;@4D52F
	mov	bx, word ptr [bp+6]	;@4D530
	shl	bx, 1	;@4D533
	push	word ptr [bx+639Eh]	;@4D535
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@4D539
	jmp	short @@11	;@4D53E
@@10:	mov	ax, 0B3h	;@4D540
	push	ax	;@4D543
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4D544
@@11:	pop	di	;@4D549
	pop	si	;@4D54A
	mov	sp, bp	;@4D54B
	pop	bp	;@4D54D
	retf	4	;@4D54E
	push	bp	;@4D551
	mov	bp, sp	;@4D552
	sub	sp, 6	;@4D554
	push	si	;@4D557
	push	di	;@4D558
	cmp	word ptr [bp+8], 82h	;@4D559
	je	@@12	;@4D55E
	mov	ax, 102h	;@4D560
	push	ax	;@4D563
	mov	bx, word ptr [bp+8]	;@4D564
	shl	bx, 1	;@4D567
	push	word ptr [bx+639Eh]	;@4D569
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@4D56D
@@12:	push	word ptr [bp+0Ah]	;@4D572
	push	word ptr [bp+0Ch]	;@4D575
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@4D578
	mov	di, ax	;@4D57D
	or	di, di	;@4D57F
	jne	@@13	;@4D581
	mov	ax, 0D1h	;@4D583
	push	ax	;@4D586
	push	word ptr [bp+0Ah]	;@4D587
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@4D58A
	push	dx	;@4D58F
	push	ax	;@4D590
	push	word ptr [bp+0Ch]	;@4D591
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@4D594
	push	dx	;@4D599
	push	ax	;@4D59A
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4D59B
	jmp	short @@15	;@4D5A0
@@13:	mov	es, word ptr ds:[7AC0h]	;@4D5A2
	mov	al, byte ptr es:[di+4]	;@4D5A6
	mov	ah, 0	;@4D5AA
	and	ax, 3	;@4D5AC
	cmp	ax, 2	;@4D5AF
	jne	@@14	;@4D5B2
	push	word ptr [bp+0Eh]	;@4D5B4
	mov	bx, word ptr es:[di+6]	;@4D5B7
	mov	es, word ptr ds:[662Ch]	;@4D5BB
	push	word ptr es:[bx+4]	;@4D5BF
	mov	ax, 1	;@4D5C3
	push	ax	;@4D5C6
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@4D5C7
	mov	ah, 0	;@4D5CC
	or	ax, ax	;@4D5CE
	jne	@@15	;@4D5D0
@@14:	mov	ax, 0ADh	;@4D5D2
	push	ax	;@4D5D5
	push	word ptr [bp+0Ah]	;@4D5D6
	xor	ax, ax	;@4D5D9
	push	ax	;@4D5DB
	push	word ptr [bp+0Eh]	;@4D5DC
	push	word ptr [bp+0Ch]	;@4D5DF
	db	9Ah, 2Fh, 0, 0C8h, 2	; lcall 0x2c8, 0x2f	;@4D5E2
	push	dx	;@4D5E7
	push	ax	;@4D5E8
	xor	ax, ax	;@4D5E9
	xor	dx, dx	;@4D5EB
	push	ax	;@4D5ED
	push	dx	;@4D5EE
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4D5EF
	xor	di, di	;@4D5F4
@@15:	or	di, di	;@4D5F6
	jne	@@16	;@4D5F8
	jmp	@@25	;@4D5FA
@@16:	mov	es, word ptr ds:[7AC0h]	;@4D5FD
	mov	si, word ptr es:[di+6]	;@4D601
	mov	es, word ptr ds:[662Ch]	;@4D605
	mov	bx, word ptr es:[si+4]	;@4D609
	mov	es, word ptr ds:[65B6h]	;@4D60D
	cmp	word ptr es:[bx], 11h	;@4D611
	jne	@@17	;@4D615
	mov	es, word ptr ds:[662Ch]	;@4D617
	mov	bx, word ptr es:[si+4]	;@4D61B
	mov	es, word ptr ds:[65B6h]	;@4D61F
	test	byte ptr es:[bx+2], 40h	;@4D623
	je	@@17	;@4D628
	mov	ax, 1	;@4D62A
	jmp	short @@18	;@4D62D
@@17:	xor	ax, ax	;@4D62F
@@18:	mov	byte ptr [bp-3], al	;@4D631
	mov	es, word ptr ds:[662Ch]	;@4D634
	mov	al, byte ptr es:[si+7]	;@4D638
	and	al, 7	;@4D63C
	or	al, 8	;@4D63E
	mov	byte ptr es:[si+7], al	;@4D640
	or	byte ptr es:[si+6], 1	;@4D644
	push	si	;@4D649
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@4D64A
	mov	word ptr [bp-2], ax	;@4D64F
	push	word ptr [bp-2]	;@4D652
	mov	ax, 80h	;@4D655
	push	ax	;@4D658
	db	9Ah, 70h, 0, 28h, 3	; lcall 0x328, 0x70	;@4D659
	cmp	byte ptr [bp+6], 0	;@4D65E
	je	@@22	;@4D662
	push	word ptr [bp-2]	;@4D664
	cmp	byte ptr [bp-3], 0	;@4D667
	jne	@@19	;@4D66B
	mov	es, word ptr ds:[662Ch]	;@4D66D
	test	byte ptr es:[si+6], 80h	;@4D671
	je	@@20	;@4D676
@@19:	db	9Ah, 2Ah, 0, 70h, 3	; lcall 0x370, 0x2a	;@4D678
	jmp	short @@21	;@4D67D
@@20:	mov	ax, word ptr ds:[88E4h]	;@4D67F
@@21:	push	ax	;@4D682
	call	dword ptr ds:[835Ch]	;@4D683
	jmp	short @@24	;@4D687
@@22:	cmp	byte ptr [bp-3], 0	;@4D689
	je	@@23	;@4D68D
	push	word ptr [bp-2]	;@4D68F
	mov	es, word ptr ds:[662Ch]	;@4D692
	push	word ptr es:[si+4]	;@4D696
	db	9Ah, 20h, 0, 48h, 2	; lcall 0x248, 0x20	;@4D69A
	push	ax	;@4D69F
	call	dword ptr ds:[835Ch]	;@4D6A0
	push	si	;@4D6A4
	db	9Ah, 25h, 0, 48h, 2	; lcall 0x248, 0x25	;@4D6A5
	jmp	short @@24	;@4D6AA
@@23:	push	word ptr [bp-2]	;@4D6AC
	push	word ptr ds:[88E4h]	;@4D6AF
	call	dword ptr ds:[835Ch]	;@4D6B3
	push	si	;@4D6B7
	db	9Ah, 89h, 0, 0D0h, 1	; lcall 0x1d0, 0x89	;@4D6B8
	mov	word ptr [bp-6], ax	;@4D6BD
	push	word ptr [bp+0Eh]	;@4D6C0
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@4D6C3
	push	ax	;@4D6C8
	db	9Ah, 4Dh, 0, 0D0h, 1	; lcall 0x1d0, 0x4d	;@4D6C9
	push	word ptr [bp-6]	;@4D6CE
	db	9Ah, 25h, 0, 0D0h, 1	; lcall 0x1d0, 0x25	;@4D6D1
@@24:	mov	ax, si	;@4D6D6
	jmp	short @@26	;@4D6D8
@@25:	xor	ax, ax	;@4D6DA
@@26:	pop	di	;@4D6DC
	pop	si	;@4D6DD
	mov	sp, bp	;@4D6DE
	pop	bp	;@4D6E0
	retf	0Ah	;@4D6E1
@@27:	push	bp	;@4D6E4
	mov	bp, sp	;@4D6E5
	dec	sp	;@4D6E7
	dec	sp	;@4D6E8
	push	si	;@4D6E9
	push	di	;@4D6EA
	mov	word ptr [bp-2], 0	;@4D6EB
	mov	bx, word ptr [bp+6]	;@4D6F0
	mov	es, word ptr ds:[65B6h]	;@4D6F3
	mov	di, word ptr es:[bx+9]	;@4D6F7
	mov	bx, word ptr [bp+8]	;@4D6FB
	mov	si, word ptr es:[bx+9]	;@4D6FE
	jmp	@@37	;@4D702
@@28:	mov	es, word ptr ds:[6644h]	;@4D705
	cmp	word ptr es:[di+8], 0	;@4D709
	je	@@30	;@4D70E
	cmp	word ptr es:[si+8], 0	;@4D710
	je	@@30	;@4D715
	mov	ax, 0A1h	;@4D717
@@29:	push	ax	;@4D71A
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4D71B
	jmp	short @@36	;@4D720
@@30:	cmp	word ptr [bp-2], 0	;@4D722
	je	@@31	;@4D726
	mov	es, word ptr ds:[6644h]	;@4D728
	cmp	word ptr es:[di+8], 0	;@4D72C
	jne	@@31	;@4D731
	cmp	word ptr es:[si+8], 0	;@4D733
	jne	@@31	;@4D738
	mov	ax, 7Ah	;@4D73A
	jmp	@@29	;@4D73D
@@31:	mov	es, word ptr ds:[6644h]	;@4D73F
	cmp	word ptr es:[di+8], 0	;@4D743
	jne	@@32	;@4D748
	cmp	word ptr es:[si+8], 0	;@4D74A
	je	@@36	;@4D74F
@@32:	mov	es, word ptr ds:[6644h]	;@4D751
	cmp	word ptr es:[si+8], 0	;@4D755
	je	@@33	;@4D75A
	inc	word ptr [bp-2]	;@4D75C
@@33:	mov	es, word ptr ds:[6644h]	;@4D75F
	cmp	word ptr es:[di+8], 0	;@4D763
	jne	@@34	;@4D768
	mov	ax, word ptr es:[si+8]	;@4D76A
	jmp	short @@35	;@4D76E
@@34:	mov	es, word ptr ds:[6644h]	;@4D770
	mov	ax, word ptr es:[di+8]	;@4D774
@@35:	mov	es, word ptr ds:[6644h]	;@4D778
	mov	word ptr es:[si+8], ax	;@4D77C
@@36:	mov	es, word ptr ds:[6644h]	;@4D780
	mov	di, word ptr es:[di]	;@4D784
	mov	si, word ptr es:[si]	;@4D787
@@37:	or	di, di	;@4D78A
	je	@@38	;@4D78C
	jmp	@@28	;@4D78E
@@38:	mov	bx, word ptr [bp+6]	;@4D791
	mov	es, word ptr ds:[65B6h]	;@4D794
	mov	al, 80h	;@4D798
	and	al, byte ptr es:[bx+0Ch]	;@4D79A
	mov	bx, word ptr [bp+8]	;@4D79E
	or	byte ptr es:[bx+0Ch], al	;@4D7A1
	pop	di	;@4D7A5
	pop	si	;@4D7A6
	mov	sp, bp	;@4D7A7
	pop	bp	;@4D7A9
	retf	4	;@4D7AA
@@39:	push	bp	;@4D7AD
	mov	bp, sp	;@4D7AE
	sub	sp, 4	;@4D7B0
	push	si	;@4D7B3
	push	di	;@4D7B4
	mov	bx, word ptr [bp+8]	;@4D7B5
	mov	es, word ptr ds:[65B6h]	;@4D7B8
	mov	si, word ptr es:[bx+9]	;@4D7BC
	mov	bx, word ptr [bp+6]	;@4D7C0
	mov	di, word ptr es:[bx+9]	;@4D7C3
	mov	bx, word ptr [bp+8]	;@4D7C7
	mov	ax, word ptr es:[bx+3]	;@4D7CA
	mov	bx, word ptr [bp+6]	;@4D7CE
	cmp	ax, word ptr es:[bx+3]	;@4D7D1
	jne	@@40	;@4D7D5
	jmp	@@48	;@4D7D7
@@40:	mov	bx, word ptr [bp+8]	;@4D7DA
	cmp	word ptr es:[bx+3], 0	;@4D7DD
	jne	@@41	;@4D7E2
	mov	es, word ptr ds:[6644h]	;@4D7E4
	mov	di, word ptr es:[di]	;@4D7E8
@@41:	mov	bx, word ptr [bp+6]	;@4D7EB
	mov	es, word ptr ds:[65B6h]	;@4D7EE
	cmp	word ptr es:[bx+3], 0	;@4D7F2
	je	@@42	;@4D7F7
	jmp	@@48	;@4D7F9
@@42:	mov	es, word ptr ds:[6644h]	;@4D7FC
	mov	si, word ptr es:[si]	;@4D800
	jmp	@@48	;@4D803
@@43:	mov	es, word ptr ds:[6644h]	;@4D806
	mov	ax, word ptr es:[si+2]	;@4D80A
	mov	word ptr [bp-2], ax	;@4D80E
	mov	ax, word ptr es:[di+2]	;@4D811
	mov	word ptr [bp-4], ax	;@4D815
	push	word ptr [bp-2]	;@4D818
	push	word ptr [bp-4]	;@4D81B
	db	9Ah, 89h, 0, 38h, 2	; lcall 0x238, 0x89	;@4D81E
	mov	ah, 0	;@4D823
	or	ax, ax	;@4D825
	jne	@@47	;@4D827
	mov	es, word ptr ds:[65B6h]	;@4D829
	mov	bx, word ptr [bp-2]	;@4D82D
	mov	bx, word ptr es:[bx]	;@4D830
	test	byte ptr [bx+9EAh], 3	;@4D833
	je	@@45	;@4D838
	mov	bx, word ptr [bp-4]	;@4D83A
	mov	bx, word ptr es:[bx]	;@4D83D
	test	byte ptr [bx+9EAh], 14h	;@4D840
	je	@@45	;@4D845
	mov	bx, word ptr [bp-4]	;@4D847
	test	byte ptr es:[bx+2], 20h	;@4D84A
	je	@@45	;@4D84F
	push	word ptr [bp-2]	;@4D851
	push	word ptr es:[bx+7]	;@4D854
	db	9Ah, 89h, 0, 38h, 2	; lcall 0x238, 0x89	;@4D858
	mov	ah, 0	;@4D85D
	or	ax, ax	;@4D85F
	jne	@@47	;@4D861
@@44:	mov	al, 1	;@4D863
	db	0E9h, 7Fh, 0	; jmp @@52	;@4D865
@@45:	mov	es, word ptr ds:[65B6h]	;@4D868
	mov	bx, word ptr [bp-4]	;@4D86C
	mov	bx, word ptr es:[bx]	;@4D86F
	test	byte ptr [bx+9EAh], 3	;@4D872
	je	@@46	;@4D877
	mov	bx, word ptr [bp-2]	;@4D879
	mov	bx, word ptr es:[bx]	;@4D87C
	test	byte ptr [bx+9EAh], 14h	;@4D87F
	je	@@46	;@4D884
	mov	bx, word ptr [bp-2]	;@4D886
	test	byte ptr es:[bx+2], 20h	;@4D889
	je	@@46	;@4D88E
	push	word ptr [bp-4]	;@4D890
	push	word ptr es:[bx+7]	;@4D893
	db	9Ah, 89h, 0, 38h, 2	; lcall 0x238, 0x89	;@4D897
	mov	ah, 0	;@4D89C
	or	ax, ax	;@4D89E
	jne	@@47	;@4D8A0
	jmp	@@44	;@4D8A2
@@46:	jmp	@@44	;@4D8A4
@@47:	mov	es, word ptr ds:[6644h]	;@4D8A6
	mov	si, word ptr es:[si]	;@4D8AA
	mov	di, word ptr es:[di]	;@4D8AD
@@48:	or	si, si	;@4D8B0
	je	@@49	;@4D8B2
	or	di, di	;@4D8B4
	je	@@49	;@4D8B6
	jmp	@@43	;@4D8B8
@@49:	cmp	si, di	;@4D8BB
	db	75h, 21h	; jne @@50	;@4D8BD
	mov	bx, word ptr [bp+8]	;@4D8BF
	mov	es, word ptr ds:[65B6h]	;@4D8C2
	mov	al, byte ptr es:[bx+0Ch]	;@4D8C6
	mov	ah, 0	;@4D8CA
	and	ax, 4	;@4D8CC
	mov	bx, word ptr [bp+6]	;@4D8CF
	mov	dl, byte ptr es:[bx+0Ch]	;@4D8D2
	mov	dh, 0	;@4D8D6
	db	81h, 0E2h, 4, 0	; and dx, 4	;@4D8D8
	db	3Bh, 0C2h	; cmp ax, dx	;@4D8DC
	je	@@51	;@4D8DE
@@50:	mov	ax, 1	;@4D8E0
	jmp	short @@52	;@4D8E3
@@51:	xor	ax, ax	;@4D8E5
@@52:	pop	di	;@4D8E7
	pop	si	;@4D8E8
	mov	sp, bp	;@4D8E9
	pop	bp	;@4D8EB
	retf	4	;@4D8EC
	push	bp	;@4D8EF
	mov	bp, sp	;@4D8F0
	sub	sp, 6	;@4D8F2
	push	si	;@4D8F5
	push	di	;@4D8F6
	mov	di, word ptr [bp+10h]	;@4D8F7
	or	di, di	;@4D8FA
	je	@@53	;@4D8FC
	mov	ax, 1	;@4D8FE
	jmp	short @@54	;@4D901
@@53:	xor	ax, ax	;@4D903
@@54:	mov	byte ptr [bp-5], al	;@4D905
	mov	byte ptr [bp-3], 0	;@4D908
	mov	si, word ptr [bp+12h]	;@4D90C
	mov	es, word ptr ds:[662Ch]	;@4D90F
	cmp	word ptr es:[si+0Fh], 2	;@4D913
	jne	@@55	;@4D918
	mov	ax, 1	;@4D91A
	jmp	short @@56	;@4D91D
@@55:	xor	ax, ax	;@4D91F
@@56:	mov	byte ptr [bp-4], al	;@4D921
	mov	bx, word ptr [bp+12h]	;@4D924
	mov	es, word ptr ds:[662Ch]	;@4D927
	mov	ax, word ptr es:[bx+2]	;@4D92B
	cmp	ax, word ptr ds:[65D6h]	;@4D92F
	je	@@57	;@4D933
	jmp	@@64	;@4D935
@@57:	mov	al, byte ptr es:[bx+6]	;@4D938
	mov	ah, 0	;@4D93C
	test	ax, 10h	;@4D93E
	je	@@58	;@4D941
	jmp	@@64	;@4D943
@@58:	les	bx, dword ptr [bp+6]	;@4D946
	mov	byte ptr es:[bx], 0	;@4D949
	mov	ax, 117h	;@4D94D
	push	ax	;@4D950
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4D951
	jmp	@@73	;@4D956
@@59:	mov	es, word ptr ds:[662Ch]	;@4D959
	mov	ax, word ptr es:[si+4]	;@4D95D
	mov	word ptr [bp-2], ax	;@4D961
	push	word ptr [bp-2]	;@4D964
	push	di	;@4D967
	xor	ax, ax	;@4D968
	push	ax	;@4D96A
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@4D96B
	or	al, al	;@4D970
	je	@@60	;@4D972
	mov	byte ptr [bp-3], 1	;@4D974
	les	bx, dword ptr [bp+0Ah]	;@4D978
	mov	word ptr es:[bx], si	;@4D97B
	mov	byte ptr [bp-5], 1	;@4D97E
	jmp	short @@63	;@4D982
@@60:	cmp	word ptr [bp+0Eh], 2	;@4D984
	jne	@@61	;@4D988
	mov	es, word ptr ds:[662Ch]	;@4D98A
	cmp	word ptr es:[si+11h], 2	;@4D98E
	jne	@@61	;@4D993
	mov	ax, 94h	;@4D995
	push	ax	;@4D998
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4D999
@@61:	mov	al, byte ptr [bp-4]	;@4D99E
	mov	ah, 0	;@4D9A1
	or	ax, ax	;@4D9A3
	jne	@@62	;@4D9A5
	push	word ptr [bp-2]	;@4D9A7
	push	di	;@4D9AA
	push	cs	;@4D9AB
	call	@@39	;@4D9AC
	mov	byte ptr [bp-5], al	;@4D9AF
@@62:	mov	al, byte ptr [bp-5]	;@4D9B2
	mov	ah, 0	;@4D9B5
	or	ax, ax	;@4D9B7
	jne	@@63	;@4D9B9
	mov	ax, 66h	;@4D9BB
	push	ax	;@4D9BE
	push	si	;@4D9BF
	push	di	;@4D9C0
	db	9Ah, 4Dh, 0, 0C8h, 2	; lcall 0x2c8, 0x4d	;@4D9C1
	push	dx	;@4D9C6
	push	ax	;@4D9C7
	push	si	;@4D9C8
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@4D9C9
	push	dx	;@4D9CE
	push	ax	;@4D9CF
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4D9D0
@@63:	mov	es, word ptr ds:[662Ch]	;@4D9D5
	mov	si, word ptr es:[si+13h]	;@4D9D9
@@64:	cmp	byte ptr [bp-5], 0	;@4D9DD
	je	@@65	;@4D9E1
	or	si, si	;@4D9E3
	je	@@65	;@4D9E5
	jmp	@@59	;@4D9E7
@@65:	cmp	byte ptr [bp-5], 0	;@4D9EA
	jne	@@66	;@4D9EE
	jmp	@@72	;@4D9F0
@@66:	cmp	byte ptr [bp-3], 0	;@4D9F3
	jne	@@67	;@4D9F7
	jmp	@@72	;@4D9F9
@@67:	les	bx, dword ptr [bp+0Ah]	;@4D9FC
	mov	bx, word ptr es:[bx]	;@4D9FF
	mov	es, word ptr ds:[662Ch]	;@4DA02
	mov	ax, word ptr es:[bx+4]	;@4DA06
	mov	word ptr [bp-2], ax	;@4DA0A
	cmp	word ptr [bp+0Eh], 0	;@4DA0D
	je	@@68	;@4DA11
	les	bx, dword ptr [bp+0Ah]	;@4DA13
	mov	bx, word ptr es:[bx]	;@4DA16
	mov	es, word ptr ds:[662Ch]	;@4DA19
	mov	ax, word ptr es:[bx+11h]	;@4DA1D
	cmp	ax, word ptr [bp+0Eh]	;@4DA21
	je	@@68	;@4DA24
	mov	ax, 81h	;@4DA26
	push	ax	;@4DA29
	les	bx, dword ptr [bp+0Ah]	;@4DA2A
	push	word ptr es:[bx]	;@4DA2D
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@4DA30
	push	dx	;@4DA35
	push	ax	;@4DA36
	les	bx, dword ptr [bp+0Ah]	;@4DA37
	mov	bx, word ptr es:[bx]	;@4DA3A
	mov	es, word ptr ds:[662Ch]	;@4DA3D
	push	word ptr es:[bx+11h]	;@4DA41
	db	9Ah, 25h, 0, 0C8h, 2	; lcall 0x2c8, 0x25	;@4DA45
	push	dx	;@4DA4A
	push	ax	;@4DA4B
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4DA4C
@@68:	cmp	byte ptr [bp-4], 0	;@4DA51
	je	@@69	;@4DA55
	mov	ax, 0ADh	;@4DA57
	push	ax	;@4DA5A
	les	bx, dword ptr [bp+0Ah]	;@4DA5B
	push	word ptr es:[bx]	;@4DA5E
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@4DA61
	push	dx	;@4DA66
	push	ax	;@4DA67
	xor	ax, ax	;@4DA68
	xor	dx, dx	;@4DA6A
	push	ax	;@4DA6C
	push	dx	;@4DA6D
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4DA6E
@@69:	les	bx, dword ptr [bp+0Ah]	;@4DA73
	mov	bx, word ptr es:[bx]	;@4DA76
	mov	es, word ptr ds:[662Ch]	;@4DA79
	mov	al, byte ptr es:[bx+6]	;@4DA7D
	mov	ah, 0	;@4DA81
	test	ax, 2	;@4DA83
	jne	@@70	;@4DA86
	mov	ax, word ptr ds:[65B4h]	;@4DA88
	cmp	ax, word ptr ds:[65DCh]	;@4DA8B
	jne	@@70	;@4DA8F
	les	bx, dword ptr [bp+0Ah]	;@4DA91
	mov	bx, word ptr es:[bx]	;@4DA94
	mov	es, word ptr ds:[662Ch]	;@4DA97
	mov	word ptr es:[bx+4], di	;@4DA9B
@@70:	cmp	di, word ptr [bp-2]	;@4DA9F
	je	@@71	;@4DAA2
	push	di	;@4DAA4
	push	word ptr [bp-2]	;@4DAA5
	push	cs	;@4DAA8
	call	@@27	;@4DAA9
@@71:	mov	byte ptr [bp-5], 0	;@4DAAC
@@72:	les	bx, dword ptr [bp+6]	;@4DAB0
	mov	al, byte ptr [bp-5]	;@4DAB3
	mov	byte ptr es:[bx], al	;@4DAB6
@@73:	pop	di	;@4DAB9
	pop	si	;@4DABA
	mov	sp, bp	;@4DABB
	pop	bp	;@4DABD
	retf	0Eh	;@4DABE
	push	bp	;@4DAC1
	mov	bp, sp	;@4DAC2
	sub	sp, 8	;@4DAC4
	push	si	;@4DAC7
	push	di	;@4DAC8
	mov	di, word ptr [bp+6]	;@4DAC9
	mov	word ptr [bp-4], 0	;@4DACC
	mov	byte ptr [bp-8], 0	;@4DAD1
	mov	bx, word ptr [bp+8]	;@4DAD5
	mov	es, word ptr ds:[662Ch]	;@4DAD8
	cmp	word ptr es:[bx+0Fh], 2	;@4DADC
	db	74h, 6	; je @@74	;@4DAE1
	db	26h, 81h, 4Fh, 0Ah, 1, 0	; or word ptr es:[bx+0Ah], 1	;@4DAE3
@@74:	db	0C7h, 46h, 0FEh, 0, 0	; mov word ptr [bp-2], 0	;@4DAE9
	mov	es, word ptr ds:[65B6h]	;@4DAEE
	mov	si, word ptr es:[di+9]	;@4DAF2
	jmp	short @@76	;@4DAF6
@@75:	inc	word ptr [bp-2]	;@4DAF8
	mov	es, word ptr ds:[6644h]	;@4DAFB
	mov	si, word ptr es:[si]	;@4DAFF
@@76:	or	si, si	;@4DB02
	jne	@@75	;@4DB04
	mov	bx, word ptr [bp+8]	;@4DB06
	mov	es, word ptr ds:[662Ch]	;@4DB09
	cmp	word ptr es:[bx+0Fh], 4	;@4DB0D
	jne	@@77	;@4DB12
	dec	word ptr [bp-2]	;@4DB14
@@77:	mov	es, word ptr ds:[65B6h]	;@4DB17
	cmp	word ptr es:[di+3], 0	;@4DB1B
	je	@@78	;@4DB20
	mov	ax, 1	;@4DB22
	jmp	short @@79	;@4DB25
@@78:	xor	ax, ax	;@4DB27
@@79:	mov	byte ptr [bp-7], al	;@4DB29
	mov	bx, word ptr [bp+8]	;@4DB2C
	mov	es, word ptr ds:[662Ch]	;@4DB2F
	push	word ptr es:[bx+2]	;@4DB33
	db	9Ah, 7Ah, 0, 28h, 3	; lcall 0x328, 0x7a	;@4DB37
	dec	ax	;@4DB3C
	mov	bx, ax	;@4DB3D
	cmp	bx, 6Bh	;@4DB3F
	jbe	@@80	;@4DB42
	jmp	@@100	;@4DB44
@@80:	shl	bx, 1	;@4DB47
	jmp	word ptr cs:[bx+0A48h]	;@4DB49
	mov	es, word ptr ds:[65B6h]	;@4DB4E
	mov	bx, word ptr es:[di+7]	;@4DB52
	mov	bx, word ptr es:[bx]	;@4DB56
	test	byte ptr [bx+9EAh], 14h	;@4DB59
	je	@@81	;@4DB5E
	mov	bx, word ptr es:[di+7]	;@4DB60
	mov	bx, word ptr es:[bx+7]	;@4DB64
	cmp	word ptr es:[bx], 0Ch	;@4DB68
	je	@@82	;@4DB6C
@@81:	mov	ax, 8Fh	;@4DB6E
	push	ax	;@4DB71
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4DB72
@@82:	cmp	word ptr [bp-2], 0	;@4DB77
	jne	@@83	;@4DB7B
	mov	ax, 91h	;@4DB7D
	push	ax	;@4DB80
	push	ds	;@4DB81
	mov	ax, 3328h	;@4DB82
	jmp	@@111	;@4DB85
@@83:	mov	es, word ptr ds:[65B6h]	;@4DB88
	mov	si, word ptr es:[di+9]	;@4DB8C
	mov	es, word ptr ds:[6644h]	;@4DB90
	push	word ptr es:[si+2]	;@4DB94
	push	word ptr ds:[66B4h]	;@4DB98
	mov	ax, 1	;@4DB9C
	push	ax	;@4DB9F
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@4DBA0
	mov	ah, 0	;@4DBA5
	or	ax, ax	;@4DBA7
	je	@@84	;@4DBA9
	jmp	@@112	;@4DBAB
@@84:	mov	ax, 8Eh	;@4DBAE
	push	ax	;@4DBB1
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4DBB2
	jmp	@@112	;@4DBB7
	mov	es, word ptr ds:[65B6h]	;@4DBBA
	mov	ax, word ptr es:[di+7]	;@4DBBE
	cmp	ax, word ptr ds:[64BAh]	;@4DBC2
	je	@@85	;@4DBC6
	mov	ax, 7Ch	;@4DBC8
	push	ax	;@4DBCB
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4DBCC
@@85:	cmp	word ptr [bp-2], 0	;@4DBD1
	je	@@86	;@4DBD5
	cmp	word ptr [bp-2], 2	;@4DBD7
	jle	@@87	;@4DBDB
@@86:	mov	ax, 91h	;@4DBDD
	push	ax	;@4DBE0
	push	ds	;@4DBE1
	mov	ax, 3335h	;@4DBE2
	jmp	@@111	;@4DBE5
@@87:	mov	es, word ptr ds:[65B6h]	;@4DBE8
	mov	si, word ptr es:[di+9]	;@4DBEC
	mov	es, word ptr ds:[6644h]	;@4DBF0
	mov	bx, word ptr es:[si+2]	;@4DBF4
	mov	es, word ptr ds:[65B6h]	;@4DBF8
	mov	bx, word ptr es:[bx]	;@4DBFC
	test	byte ptr [bx+9EAh], 14h	;@4DBFF
	je	@@89	;@4DC04
	mov	es, word ptr ds:[6644h]	;@4DC06
	mov	bx, word ptr es:[si+2]	;@4DC0A
	mov	es, word ptr ds:[65B6h]	;@4DC0E
	mov	bx, word ptr es:[bx+7]	;@4DC12
	cmp	word ptr es:[bx], 0Ch	;@4DC16
	jne	@@89	;@4DC1A
	cmp	word ptr [bp-2], 2	;@4DC1C
	je	@@88	;@4DC20
	jmp	@@112	;@4DC22
@@88:	mov	es, word ptr ds:[6644h]	;@4DC25
	mov	bx, word ptr es:[si]	;@4DC29
	push	word ptr es:[bx+2]	;@4DC2C
	push	word ptr ds:[66B4h]	;@4DC30
	mov	ax, 1	;@4DC34
	push	ax	;@4DC37
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@4DC38
	mov	ah, 0	;@4DC3D
	or	ax, ax	;@4DC3F
	je	@@89	;@4DC41
	jmp	@@112	;@4DC43
@@89:	mov	ax, 7Bh	;@4DC46
	push	ax	;@4DC49
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4DC4A
	jmp	@@112	;@4DC4F
	mov	byte ptr [bp-8], 1	;@4DC52
	jmp	@@100	;@4DC56
	mov	byte ptr [bp-8], 1	;@4DC59
	mov	es, word ptr ds:[65B6h]	;@4DC5D
	mov	bx, word ptr es:[di+9]	;@4DC61
	mov	es, word ptr ds:[6644h]	;@4DC65
	mov	si, word ptr es:[bx]	;@4DC69
	mov	es, word ptr ds:[65B6h]	;@4DC6C
	mov	bx, word ptr es:[di+3]	;@4DC70
	mov	bx, word ptr es:[bx+5]	;@4DC74
	mov	es, word ptr ds:[615Ah]	;@4DC78
	test	word ptr es:[bx+18h], 4	;@4DC7C
	je	@@90	;@4DC82
	mov	es, word ptr ds:[6644h]	;@4DC84
	mov	si, word ptr es:[si]	;@4DC88
@@90:	or	si, si	;@4DC8B
	jne	@@91	;@4DC8D
	jmp	@@100	;@4DC8F
@@91:	mov	es, word ptr ds:[6644h]	;@4DC92
	cmp	word ptr es:[si], 0	;@4DC96
	je	@@92	;@4DC9A
	mov	bx, word ptr es:[si]	;@4DC9C
	cmp	word ptr es:[bx+8], 0	;@4DC9F
	jne	@@92	;@4DCA4
	jmp	@@100	;@4DCA6
@@92:	mov	es, word ptr ds:[6644h]	;@4DCA9
	push	word ptr es:[si+2]	;@4DCAD
	mov	es, word ptr ds:[65B6h]	;@4DCB1
	push	word ptr es:[di+3]	;@4DCB5
	mov	ax, 1	;@4DCB9
	push	ax	;@4DCBC
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@4DCBD
	or	al, al	;@4DCC2
	jne	@@93	;@4DCC4
	jmp	@@100	;@4DCC6
@@93:	mov	ax, 0A0h	;@4DCC9
	push	ax	;@4DCCC
	push	word ptr [bp+8]	;@4DCCD
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@4DCD0
	push	dx	;@4DCD5
	push	ax	;@4DCD6
	xor	ax, ax	;@4DCD7
	xor	dx, dx	;@4DCD9
	push	ax	;@4DCDB
	push	dx	;@4DCDC
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4DCDD
	mov	es, word ptr ds:[6644h]	;@4DCE2
	push	word ptr es:[si+2]	;@4DCE6
	xor	ax, ax	;@4DCEA
	push	ax	;@4DCEC
	mov	al, 1	;@4DCED
	push	ax	;@4DCEF
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@4DCF0
	mov	es, word ptr ds:[6644h]	;@4DCF5
	mov	word ptr es:[si+2], ax	;@4DCF9
	jmp	short @@100	;@4DCFD
	mov	es, word ptr ds:[65B6h]	;@4DCFF
	mov	bx, word ptr es:[di+7]	;@4DD03
	mov	bx, word ptr es:[bx]	;@4DD07
	mov	al, byte ptr [bx+9EAh]	;@4DD0A
	mov	ah, 0	;@4DD0E
	test	ax, 40h	;@4DD10
	jne	@@94	;@4DD13
	mov	bx, word ptr es:[di+7]	;@4DD15
	mov	bx, word ptr es:[bx]	;@4DD19
	mov	al, byte ptr [bx+9EAh]	;@4DD1C
	mov	ah, 0	;@4DD20
	test	ax, 14h	;@4DD22
	jne	@@94	;@4DD25
	mov	ax, 6Ch	;@4DD27
	push	ax	;@4DD2A
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4DD2B
@@94:	mov	byte ptr [bp-8], 1	;@4DD30
	jmp	short @@95	;@4DD34
	jmp	@@94	;@4DD36
	mov	byte ptr [bp-8], 1	;@4DD38
	jmp	short @@96	;@4DD3C
@@95:	mov	word ptr [bp-4], 1	;@4DD3E
	jmp	short @@100	;@4DD43
@@96:	mov	word ptr [bp-4], 2	;@4DD45
	jmp	short @@100	;@4DD4A
	cmp	byte ptr [bp-7], 0	;@4DD4C
	je	@@97	;@4DD50
	cmp	word ptr [bp-2], 0	;@4DD52
	je	@@98	;@4DD56
@@97:	cmp	word ptr [bp-2], 1	;@4DD58
	je	@@98	;@4DD5C
	mov	al, byte ptr [bp-7]	;@4DD5E
	mov	ah, 0	;@4DD61
	or	ax, ax	;@4DD63
	jne	@@99	;@4DD65
	cmp	word ptr [bp-2], 2	;@4DD67
	jne	@@99	;@4DD6B
@@98:	mov	ax, word ptr [bp-2]	;@4DD6D
	mov	word ptr [bp-4], ax	;@4DD70
	jmp	short @@100	;@4DD73
@@99:	mov	word ptr [bp-4], 2	;@4DD75
@@100:	cmp	byte ptr [bp-8], 0	;@4DD7A
	je	@@101	;@4DD7E
	mov	al, byte ptr [bp-7]	;@4DD80
	mov	ah, 0	;@4DD83
	or	ax, ax	;@4DD85
	jne	@@101	;@4DD87
	mov	ax, 0C0h	;@4DD89
	push	ax	;@4DD8C
	push	word ptr [bp+8]	;@4DD8D
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@4DD90
	push	dx	;@4DD95
	push	ax	;@4DD96
	xor	ax, ax	;@4DD97
	xor	dx, dx	;@4DD99
	push	ax	;@4DD9B
	push	dx	;@4DD9C
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4DD9D
@@101:	cmp	word ptr [bp-4], 0	;@4DDA2
	je	@@107	;@4DDA6
	mov	ax, word ptr [bp-4]	;@4DDA8
	cmp	ax, word ptr [bp-2]	;@4DDAB
	jne	@@102	;@4DDAE
	cmp	word ptr [bp-4], 2	;@4DDB0
	jle	@@107	;@4DDB4
@@102:	cmp	word ptr [bp-4], 1	;@4DDB6
	jne	@@103	;@4DDBA
	cmp	byte ptr [bp-7], 0	;@4DDBC
	je	@@103	;@4DDC0
	mov	ax, 90h	;@4DDC2
	jmp	short @@106	;@4DDC5
@@103:	cmp	word ptr [bp-4], 1	;@4DDC7
	je	@@104	;@4DDCB
	cmp	byte ptr [bp-7], 0	;@4DDCD
	je	@@105	;@4DDD1
	cmp	word ptr [bp-4], 2	;@4DDD3
	jne	@@105	;@4DDD7
@@104:	mov	ax, 91h	;@4DDD9
	jmp	short @@106	;@4DDDC
@@105:	mov	ax, 92h	;@4DDDE
@@106:	push	ax	;@4DDE1
	push	word ptr [bp+8]	;@4DDE2
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@4DDE5
	push	dx	;@4DDEA
	push	ax	;@4DDEB
	xor	ax, ax	;@4DDEC
	xor	dx, dx	;@4DDEE
	push	ax	;@4DDF0
	push	dx	;@4DDF1
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4DDF2
@@107:	cmp	word ptr [bp-2], 0	;@4DDF7
	jg	@@108	;@4DDFB
	jmp	@@112	;@4DDFD
@@108:	mov	es, word ptr ds:[65B6h]	;@4DE00
	mov	si, word ptr es:[di+9]	;@4DE04
	mov	es, word ptr ds:[6644h]	;@4DE08
	mov	ax, word ptr es:[si+2]	;@4DE0C
	mov	word ptr [bp-6], ax	;@4DE10
	mov	es, word ptr ds:[65B6h]	;@4DE13
	mov	bx, word ptr [bp-6]	;@4DE17
	mov	bx, word ptr es:[bx]	;@4DE1A
	test	byte ptr [bx+9EAh], 14h	;@4DE1D
	je	@@109	;@4DE22
	mov	bx, word ptr [bp-6]	;@4DE24
	mov	ax, word ptr es:[bx+7]	;@4DE27
	mov	word ptr [bp-6], ax	;@4DE2B
@@109:	mov	es, word ptr ds:[65B6h]	;@4DE2E
	mov	bx, word ptr [bp-6]	;@4DE32
	mov	bx, word ptr es:[bx]	;@4DE35
	mov	al, byte ptr [bx+9EAh]	;@4DE38
	mov	ah, 0	;@4DE3C
	test	ax, 40h	;@4DE3E
	jne	@@110	;@4DE41
	cmp	word ptr [bp-2], 1	;@4DE43
	jle	@@110	;@4DE47
	mov	es, word ptr ds:[6644h]	;@4DE49
	mov	si, word ptr es:[si]	;@4DE4D
	mov	ax, word ptr es:[si+2]	;@4DE50
	mov	word ptr [bp-6], ax	;@4DE54
	mov	es, word ptr ds:[65B6h]	;@4DE57
	mov	bx, word ptr [bp-6]	;@4DE5B
	mov	bx, word ptr es:[bx]	;@4DE5E
	test	byte ptr [bx+9EAh], 14h	;@4DE61
	je	@@110	;@4DE66
	mov	bx, word ptr [bp-6]	;@4DE68
	mov	ax, word ptr es:[bx+7]	;@4DE6B
	mov	word ptr [bp-6], ax	;@4DE6F
@@110:	mov	es, word ptr ds:[65B6h]	;@4DE72
	mov	bx, word ptr [bp-6]	;@4DE76
	mov	bx, word ptr es:[bx]	;@4DE79
	mov	al, byte ptr [bx+9EAh]	;@4DE7C
	mov	ah, 0	;@4DE80
	test	ax, 40h	;@4DE82
	jne	@@112	;@4DE85
	mov	ax, 93h	;@4DE87
	push	ax	;@4DE8A
	push	word ptr [bp+8]	;@4DE8B
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@4DE8E
	push	dx	;@4DE93
@@111:	push	ax	;@4DE94
	xor	ax, ax	;@4DE95
	xor	dx, dx	;@4DE97
	push	ax	;@4DE99
	push	dx	;@4DE9A
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4DE9B
@@112:	pop	di	;@4DEA0
	pop	si	;@4DEA1
	mov	sp, bp	;@4DEA2
	pop	bp	;@4DEA4
	retf	4	;@4DEA5
	db	0F2h, 7, 1Ah, 9, 0F2h, 7, 1Ah, 9, 0F9h, 7, 0D6h, 8, 1Ah, 9, 0E5h	;@4DEA8
	db	8, 1Ah, 9, 1Ah, 9, 0D8h, 8, 0E5h, 8, 0E5h, 8, 0E5h, 8, 0E5h, 8
	db	0E5h, 8, 0E5h, 8, 0E5h, 8, 0E5h, 8, 0E5h, 8, 0E5h, 8, 0ECh, 8
	db	0ECh, 8, 0ECh, 8, 0E5h, 8, 0E5h, 8, 0ECh, 8, 0E5h, 8, 0E5h, 8
	db	0E5h, 8, 0E5h, 8, 1Ah, 9, 1Ah, 9, 0E5h, 8, 0E5h, 8, 0E5h, 8, 0E5h
	db	8, 0E5h, 8, 0E5h, 8, 0E5h, 8, 0E5h, 8, 0ECh, 8, 0DEh, 8, 1Ah, 9
	db	0DEh, 8, 0DEh, 8, 1Ah, 9, 9Fh, 8, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah
	db	9, 1Ah, 9, 1Ah, 9, 0D6h, 8, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah
	db	9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah
	db	9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah
	db	9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah
	db	9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah
	db	9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah, 9, 1Ah
	db	9, 1Ah, 9, 0E5h, 8, 1Ah, 9, 1Ah, 9, 5Ah, 7, 1Ah, 9, 1Ah, 9, 0EEh
	db	6
	push	bp	;@4DF80
	mov	bp, sp	;@4DF81
	sub	sp, 8	;@4DF83
	push	si	;@4DF86
	push	di	;@4DF87
	mov	di, word ptr [bp+0Ch]	;@4DF88
	mov	si, word ptr [bp+0Ah]	;@4DF8B
	push	word ptr [bp+8]	;@4DF8E
	db	9Ah, 0CAh, 0, 28h, 3	; lcall 0x328, 0xca	;@4DF91
	mov	word ptr [bp-4], ax	;@4DF96
	cmp	word ptr [bp-4], 0	;@4DF99
	je	@@113	;@4DF9D
	mov	bx, word ptr [bp-4]	;@4DF9F
	mov	es, word ptr ds:[662Ch]	;@4DFA2
	mov	al, byte ptr es:[bx+7]	;@4DFA6
	mov	ah, 0	;@4DFAA
	sar	ax, 1	;@4DFAC
	sar	ax, 1	;@4DFAE
	sar	ax, 1	;@4DFB0
	cmp	ax, 0Bh	;@4DFB2
	jne	@@113	;@4DFB5
	cmp	word ptr es:[bx+4], di	;@4DFB7
	jne	@@113	;@4DFBB
	mov	word ptr [bp+6], 3	;@4DFBD
	mov	ax, word ptr ds:[63A8h]	;@4DFC2
	mov	word ptr [bp+8], ax	;@4DFC5
@@113:	push	word ptr [bp+8]	;@4DFC8
	push	di	;@4DFCB
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@4DFCC
	mov	word ptr [bp-6], ax	;@4DFD1
	mov	word ptr [bp-4], 0	;@4DFD4
	cmp	word ptr [bp-6], 0	;@4DFD9
	jne	@@115	;@4DFDD
@@114:	mov	ax, 0D1h	;@4DFDF
	push	ax	;@4DFE2
	push	word ptr [bp+8]	;@4DFE3
	push	word ptr [bp+6]	;@4DFE6
	push	si	;@4DFE9
	push	di	;@4DFEA
	db	9Ah, 2Fh, 0, 0C8h, 2	; lcall 0x2c8, 0x2f	;@4DFEB
	push	dx	;@4DFF0
	push	ax	;@4DFF1
	push	di	;@4DFF2
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@4DFF3
	push	dx	;@4DFF8
	push	ax	;@4DFF9
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4DFFA
	jmp	@@128	;@4DFFF
@@115:	mov	bx, word ptr [bp-6]	;@4E002
	mov	es, word ptr ds:[7AC0h]	;@4E005
	mov	al, byte ptr es:[bx+4]	;@4E009
	mov	ah, 0	;@4E00D
	and	ax, 3	;@4E00F
	cmp	ax, 3	;@4E012
	je	@@116	;@4E015
	jmp	@@125	;@4E017
@@116:	mov	ax, word ptr es:[bx+6]	;@4E01A
	mov	word ptr [bp-4], ax	;@4E01E
	mov	es, word ptr ds:[662Ch]	;@4E021
	mov	word ptr es:[4], si	;@4E025
	jmp	short @@118	;@4E02A
@@117:	mov	bx, word ptr [bp-4]	;@4E02C
	mov	es, word ptr ds:[662Ch]	;@4E02F
	mov	ax, word ptr es:[bx+13h]	;@4E033
	mov	word ptr [bp-4], ax	;@4E037
@@118:	push	si	;@4E03A
	mov	bx, word ptr [bp-4]	;@4E03B
	mov	es, word ptr ds:[662Ch]	;@4E03E
	push	word ptr es:[bx+4]	;@4E042
	mov	ax, 1	;@4E046
	push	ax	;@4E049
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@4E04A
	mov	ah, 0	;@4E04F
	or	ax, ax	;@4E051
	je	@@117	;@4E053
	cmp	word ptr [bp-4], 0	;@4E055
	jne	@@121	;@4E059
	push	di	;@4E05B
	push	si	;@4E05C
	db	9Ah, 8Eh, 0, 38h, 2	; lcall 0x238, 0x8e	;@4E05D
	mov	bx, word ptr [bp-6]	;@4E062
	mov	es, word ptr ds:[7AC0h]	;@4E065
	mov	ax, word ptr es:[bx+6]	;@4E069
	mov	word ptr [bp-4], ax	;@4E06D
	mov	es, word ptr ds:[662Ch]	;@4E070
	mov	word ptr es:[4], si	;@4E074
	jmp	short @@120	;@4E079
@@119:	mov	bx, word ptr [bp-4]	;@4E07B
	mov	es, word ptr ds:[662Ch]	;@4E07E
	mov	ax, word ptr es:[bx+13h]	;@4E082
	mov	word ptr [bp-4], ax	;@4E086
@@120:	push	si	;@4E089
	mov	bx, word ptr [bp-4]	;@4E08A
	mov	es, word ptr ds:[662Ch]	;@4E08D
	push	word ptr es:[bx+4]	;@4E091
	mov	ax, 1	;@4E095
	push	ax	;@4E098
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@4E099
	mov	ah, 0	;@4E09E
	or	ax, ax	;@4E0A0
	je	@@119	;@4E0A2
@@121:	cmp	word ptr [bp-4], 0	;@4E0A4
	je	@@122	;@4E0A8
	jmp	@@126	;@4E0AA
@@122:	mov	es, word ptr ds:[65B6h]	;@4E0AD
	mov	bx, word ptr es:[di+5]	;@4E0B1
	mov	es, word ptr ds:[615Ah]	;@4E0B5
	test	word ptr es:[bx+18h], 800h	;@4E0B9
	je	@@126	;@4E0BF
	mov	es, word ptr ds:[65B6h]	;@4E0C1
	test	byte ptr es:[si+0Ch], 40h	;@4E0C5
	je	@@126	;@4E0CA
	and	byte ptr es:[si+0Ch], 0BFh	;@4E0CC
	or	byte ptr es:[si+0Ch], 1	;@4E0D1
	mov	bx, word ptr [bp-6]	;@4E0D6
	mov	es, word ptr ds:[7AC0h]	;@4E0D9
	mov	ax, word ptr es:[bx+6]	;@4E0DD
	mov	word ptr [bp-4], ax	;@4E0E1
	mov	es, word ptr ds:[662Ch]	;@4E0E4
	mov	word ptr es:[4], si	;@4E0E8
	jmp	short @@124	;@4E0ED
@@123:	mov	bx, word ptr [bp-4]	;@4E0EF
	mov	es, word ptr ds:[662Ch]	;@4E0F2
	mov	ax, word ptr es:[bx+13h]	;@4E0F6
	mov	word ptr [bp-4], ax	;@4E0FA
@@124:	push	si	;@4E0FD
	mov	bx, word ptr [bp-4]	;@4E0FE
	mov	es, word ptr ds:[662Ch]	;@4E101
	push	word ptr es:[bx+4]	;@4E105
	mov	ax, 1	;@4E109
	push	ax	;@4E10C
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@4E10D
	mov	ah, 0	;@4E112
	or	ax, ax	;@4E114
	je	@@123	;@4E116
	cmp	word ptr [bp-4], 0	;@4E118
	je	@@126	;@4E11C
	mov	bx, word ptr [bp-4]	;@4E11E
	mov	es, word ptr ds:[662Ch]	;@4E121
	test	word ptr es:[bx+0Ah], 100h	;@4E125
	jne	@@126	;@4E12B
	mov	word ptr [bp-4], 0	;@4E12D
	jmp	short @@126	;@4E132
@@125:	mov	word ptr [bp-4], 0	;@4E134
@@126:	cmp	word ptr [bp-4], 0	;@4E139
	jne	@@127	;@4E13D
	jmp	@@114	;@4E13F
@@127:	mov	bx, word ptr [bp-4]	;@4E142
	mov	es, word ptr ds:[662Ch]	;@4E145
	cmp	word ptr es:[bx+4], si	;@4E149
	je	@@128	;@4E14D
	mov	ax, word ptr es:[bx+4]	;@4E14F
	mov	word ptr [bp-2], ax	;@4E153
	mov	word ptr es:[bx+4], si	;@4E156
	push	si	;@4E15A
	push	word ptr [bp-2]	;@4E15B
	push	cs	;@4E15E
	call	@@27	;@4E15F
@@128:	cmp	word ptr [bp-4], 0	;@4E162
	db	75h, 3Fh	; jne @@129	;@4E166
	push	si	;@4E168
	push	word ptr [bp+8]	;@4E169
	push	word ptr [bp+6]	;@4E16C
	mov	ax, 36h	;@4E16F
	push	ax	;@4E172
	push	ss	;@4E173
	lea	ax, [bp-4]	;@4E174
	push	ax	;@4E177
	push	ss	;@4E178
	lea	ax, [bp-7]	;@4E179
	push	ax	;@4E17C
	db	9Ah, 25h, 0, 0C0h, 1	; lcall 0x1c0, 0x25	;@4E17D
	mov	es, word ptr ds:[65B6h]	;@4E182
	mov	bx, word ptr es:[di+5]	;@4E186
	mov	es, word ptr ds:[615Ah]	;@4E18A
	mov	ax, word ptr es:[bx+6]	;@4E18E
	mov	es, word ptr ds:[662Ch]	;@4E192
	mov	bx, word ptr [bp-4]	;@4E196
	mov	word ptr es:[bx], ax	;@4E199
	or	byte ptr es:[bx+6], 10h	;@4E19C
	db	26h, 81h, 4Fh, 0Ah, 1, 0	; or word ptr es:[bx+0Ah], 1	;@4E1A1
@@129:	db	8Bh, 46h, 0FCh	; mov ax, word ptr [bp-4]	;@4E1A7
	pop	di	;@4E1AA
	pop	si	;@4E1AB
	mov	sp, bp	;@4E1AC
	pop	bp	;@4E1AE
	retf	8	;@4E1AF
	push	bp	;@4E1B2
	mov	bp, sp	;@4E1B3
	push	si	;@4E1B5
	push	di	;@4E1B6
	mov	di, word ptr [bp+0Eh]	;@4E1B7
	mov	ax, word ptr [bp+10h]	;@4E1BA
	mov	word ptr ds:[6654h], ax	;@4E1BD
	les	bx, dword ptr [bp+8]	;@4E1C0
	cmp	word ptr es:[bx], 0	;@4E1C3
	jne	@@130	;@4E1C7
	push	word ptr [bp+0Ch]	;@4E1C9
	db	9Ah, 0CAh, 0, 28h, 3	; lcall 0x328, 0xca	;@4E1CC
	mov	si, ax	;@4E1D1
	or	si, si	;@4E1D3
	je	@@130	;@4E1D5
	mov	es, word ptr ds:[662Ch]	;@4E1D7
	mov	al, byte ptr es:[si+7]	;@4E1DB
	mov	ah, 0	;@4E1DF
	sar	ax, 1	;@4E1E1
	sar	ax, 1	;@4E1E3
	sar	ax, 1	;@4E1E5
	cmp	ax, 0Bh	;@4E1E7
	jne	@@130	;@4E1EA
	mov	ax, word ptr es:[si+4]	;@4E1EC
	cmp	ax, word ptr ds:[6654h]	;@4E1F0
	jne	@@130	;@4E1F4
	les	bx, dword ptr [bp+8]	;@4E1F6
	mov	word ptr es:[bx], 3	;@4E1F9
@@130:	les	bx, dword ptr [bp+8]	;@4E1FE
	cmp	word ptr es:[bx], 3	;@4E201
	jne	@@133	;@4E205
	mov	bx, word ptr [bp+10h]	;@4E207
	mov	es, word ptr ds:[65B6h]	;@4E20A
	mov	bx, word ptr es:[bx+5]	;@4E20E
	mov	es, word ptr ds:[615Ah]	;@4E212
	test	word ptr es:[bx+18h], 4	;@4E216
	je	@@131	;@4E21C
	push	di	;@4E21E
	mov	ax, 73h	;@4E21F
	push	ax	;@4E222
	db	9Ah, 0D4h, 0, 38h, 2	; lcall 0x238, 0xd4	;@4E223
@@131:	mov	al, byte ptr [bp+6]	;@4E228
	mov	ah, 0	;@4E22B
	or	ax, ax	;@4E22D
	jne	@@132	;@4E22F
	mov	ax, 76h	;@4E231
	push	ax	;@4E234
	push	word ptr [bp+0Ch]	;@4E235
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@4E238
@@132:	push	word ptr ds:[6654h]	;@4E23D
	xor	ax, ax	;@4E241
	push	ax	;@4E243
	mov	al, 0	;@4E244
	push	ax	;@4E246
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@4E247
	mov	es, word ptr ds:[65B6h]	;@4E24C
	mov	word ptr es:[di+7], ax	;@4E250
	jmp	short @@135	;@4E254
@@133:	les	bx, dword ptr [bp+8]	;@4E256
	cmp	word ptr es:[bx], 4	;@4E259
	jne	@@135	;@4E25D
	mov	al, byte ptr [bp+6]	;@4E25F
	mov	ah, 0	;@4E262
	or	ax, ax	;@4E264
	jne	@@134	;@4E266
	mov	ax, 7Eh	;@4E268
	push	ax	;@4E26B
	push	word ptr [bp+0Ch]	;@4E26C
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@4E26F
@@134:	mov	es, word ptr ds:[65B6h]	;@4E274
	mov	ax, word ptr ds:[64BAh]	;@4E278
	mov	word ptr es:[di+7], ax	;@4E27B
	push	di	;@4E27F
	mov	ax, 69h	;@4E280
	push	ax	;@4E283
	db	9Ah, 0D4h, 0, 38h, 2	; lcall 0x238, 0xd4	;@4E284
@@135:	pop	di	;@4E289
	pop	si	;@4E28A
	pop	bp	;@4E28B
	retf	0Ch	;@4E28C
O119	ends

G4E28F	segment byte public 'CODE'
	db	0FBh, 3, 0C1h, 3, 0BEh, 2, 74h, 2, 6Ch, 2, 66h, 2, 5Bh, 2, 48h	;@4E28F
	db	2, 3Dh, 2, 1Bh, 2, 0FCh, 1, 0EDh, 1, 92h, 1, 85h, 1, 6Ah, 1, 3Eh
	db	1, 37h, 1, 2Dh, 1, 1Bh, 1, 10h, 1, 0E7h, 0, 0DCh, 0, 87h, 0, 74h
	db	0, 5Bh, 0, 42h, 0, 0EDh, 7, 0DBh, 7, 6Fh, 7, 55h, 7, 43h, 7, 15h
	db	7, 0DAh, 6, 11h, 6, 4, 6, 0EFh, 5, 0E8h, 5, 0D3h, 5, 73h, 5, 6Ch
	db	5, 64h, 5, 3Ch, 5, 0Eh, 5, 0F4h, 4, 3Ah, 4, 0EDh, 0Bh, 9Dh, 0Bh
	db	96h, 0Bh, 8Eh, 0Bh, 6Fh, 0Bh, 34h, 0Bh, 3Eh, 0Ah, 31h, 0Ah, 95h
	db	9, 88h, 9, 40h, 9, 33h, 9, 0CEh, 8, 93h, 8, 80h, 8, 73h, 8, 60h
	db	8, 27h, 0Eh, 12h, 0Eh, 0EAh, 0Dh, 0DBh, 0Dh, 0C6h, 0Dh, 6Fh, 0Dh
	db	20h, 0Dh, 0B0h, 0Ch, 3Ch, 0Ch, 0, 0Ch, 0
G4E28F	ends

O120	segment para public 'CODE'
	assume	cs:O120
BCC_RF_8000_83B0:	push	bp	;@4E320
	mov	bp, sp	;@4E321
	dec	sp	;@4E323
	dec	sp	;@4E324
	mov	byte ptr [bp-1], 0	;@4E325
	mov	ax, 1	;@4E329
	push	ax	;@4E32C
	db	9Ah, 43h, 0, 0A0h, 2	; lcall 0x2a0, 0x43	;@4E32D
	or	al, al	;@4E332
	je	@@2	;@4E334
	mov	ax, 1	;@4E336
	push	ax	;@4E339
	db	9Ah, 2Ah, 0, 0A0h, 2	; lcall 0x2a0, 0x2a	;@4E33A
	cmp	word ptr ds:[60DEh], 1	;@4E33F
	jne	@@1	;@4E344
	db	9Ah, 34h, 0, 0B0h, 2	; lcall 0x2b0, 0x34	;@4E346
	mov	byte ptr [bp-1], al	;@4E34B
@@1:	mov	ax, 1	;@4E34E
	push	ax	;@4E351
	db	9Ah, 34h, 0, 0A0h, 2	; lcall 0x2a0, 0x34	;@4E352
@@2:	mov	al, byte ptr [bp-1]	;@4E357
	mov	sp, bp	;@4E35A
	pop	bp	;@4E35C
	retf	;@4E35D
L4E35E:	push	bp	;@4E35E
	mov	bp, sp	;@4E35F
	push	si	;@4E361
	push	di	;@4E362
	xor	di, di	;@4E363
	push	word ptr ds:[65A7h]	;@4E365
	db	9Ah, 39h, 0, 28h, 3	; lcall 0x328, 0x39	;@4E369
	mov	si, ax	;@4E36E
	or	si, si	;@4E370
	jne	@@1	;@4E372
	push	word ptr ds:[65A7h]	;@4E374
	db	9Ah, 0CAh, 0, 28h, 3	; lcall 0x328, 0xca	;@4E378
	mov	si, ax	;@4E37D
@@1:	or	si, si	;@4E37F
	jne	@@2	;@4E381
	mov	ax, 5Ah	;@4E383
	push	ax	;@4E386
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4E387
	jmp	short @@5	;@4E38C
@@2:	mov	es, word ptr ds:[662Ch]	;@4E38E
	mov	al, byte ptr es:[si+7]	;@4E392
	mov	ah, 0	;@4E396
	sar	ax, 1	;@4E398
	sar	ax, 1	;@4E39A
	sar	ax, 1	;@4E39C
	cmp	ax, 0Bh	;@4E39E
	je	@@3	;@4E3A1
	mov	al, byte ptr es:[si+7]	;@4E3A3
	mov	ah, 0	;@4E3A7
	sar	ax, 1	;@4E3A9
	sar	ax, 1	;@4E3AB
	sar	ax, 1	;@4E3AD
	cmp	ax, 8	;@4E3AF
	jne	@@4	;@4E3B2
@@3:	mov	es, word ptr ds:[662Ch]	;@4E3B4
	cmp	word ptr es:[si+4], 0	;@4E3B8
	je	@@4	;@4E3BD
	mov	bx, word ptr es:[si+4]	;@4E3BF
	mov	es, word ptr ds:[65B6h]	;@4E3C3
	mov	bx, word ptr es:[bx]	;@4E3C7
	test	byte ptr [bx+9EAh], 40h	;@4E3CA
	je	@@4	;@4E3CF
	mov	es, word ptr ds:[662Ch]	;@4E3D1
	mov	di, word ptr es:[si+4]	;@4E3D5
	jmp	short @@5	;@4E3D9
@@4:	mov	ax, 96h	;@4E3DB
	push	ax	;@4E3DE
	mov	es, word ptr ds:[662Ch]	;@4E3DF
	push	word ptr es:[si+2]	;@4E3E3
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@4E3E7
@@5:	mov	ax, di	;@4E3EC
	pop	di	;@4E3EE
	pop	si	;@4E3EF
	pop	bp	;@4E3F0
	retf	;@4E3F1
TYPE_PATH:	push	bp	;@4E3F2
	mov	bp, sp	;@4E3F3
	sub	sp, 0Ch	;@4E3F5
	push	si	;@4E3F8
	push	di	;@4E3F9
	mov	si, word ptr [bp+14h]	;@4E3FA
	xor	di, di	;@4E3FD
	mov	byte ptr [bp-1], 0	;@4E3FF
	push	word ptr [bp+8]	;@4E403
	push	word ptr [bp+6]	;@4E406
	mov	ax, 65EAh	;@4E409
	push	ds	;@4E40C
	push	ax	;@4E40D
	mov	cx, 3	;@4E40E
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@4E411
	les	bx, dword ptr [bp+0Eh]	;@4E416
	mov	word ptr es:[bx], 0	;@4E419
	jmp	short @@2	;@4E41E
@@1:	mov	ax, 75h	;@4E420
	push	ax	;@4E423
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4E424
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4E429
@@2:	cmp	word ptr ds:[60DEh], 67h	;@4E42E
	je	@@1	;@4E433
	push	word ptr [bp+0Ch]	;@4E435
	push	word ptr [bp+0Ah]	;@4E438
	push	ss	;@4E43B
	lea	ax, [bp-8]	;@4E43C
	push	ax	;@4E43F
	mov	dx, word ptr [bp+0Ch]	;@4E440
	mov	ax, word ptr [bp+0Ah]	;@4E443
	mov	cx, 4	;@4E446
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@4E449
	db	9Ah, 43h, 0, 40h, 2	; lcall 0x240, 0x43	;@4E44E
	lea	ax, [bp-8]	;@4E453
	push	ss	;@4E456
	push	ax	;@4E457
	mov	cx, 3	;@4E458
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@4E45B
	lea	ax, [bp-4]	;@4E460
	push	ss	;@4E463
	push	ax	;@4E464
	push	word ptr [bp+0Ch]	;@4E465
	push	word ptr [bp+0Ah]	;@4E468
	mov	cx, 3	;@4E46B
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@4E46E
	jmp	@@15	;@4E473
@@3:	cmp	word ptr ds:[60DEh], 18h	;@4E476
	jne	@@8	;@4E47B
	or	di, di	;@4E47D
	je	@@8	;@4E47F
	or	si, si	;@4E481
	je	@@6	;@4E483
	push	si	;@4E485
	db	9Ah, 5Ch, 0, 28h, 3	; lcall 0x328, 0x5c	;@4E486
	mov	si, ax	;@4E48B
	mov	es, word ptr ds:[65B6h]	;@4E48D
	cmp	word ptr es:[si+3], 0	;@4E491
	jne	@@4	;@4E496
	mov	word ptr es:[si+3], di	;@4E498
	jmp	short @@5	;@4E49C
@@4:	mov	ax, 0BEh	;@4E49E
	push	ax	;@4E4A1
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4E4A2
@@5:	xor	di, di	;@4E4A7
@@6:	les	bx, dword ptr [bp+0Ah]	;@4E4A9
	cmp	byte ptr es:[bx+1], 0	;@4E4AC
	je	@@7	;@4E4B1
	mov	ax, 31h	;@4E4B3
	push	ax	;@4E4B6
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4E4B7
@@7:	mov	byte ptr [bp-3], 0Bh	;@4E4BC
@@8:	cmp	word ptr ds:[60DEh], 18h	;@4E4C0
	je	@@9	;@4E4C5
	cmp	word ptr ds:[60DEh], 1Bh	;@4E4C7
	je	@@9	;@4E4CC
	jmp	@@10	;@4E4CE
@@9:	mov	byte ptr [bp-1], 1	;@4E4D1
	push	word ptr [bp+8]	;@4E4D5
	push	word ptr [bp+6]	;@4E4D8
	lea	ax, [bp-4]	;@4E4DB
	push	ss	;@4E4DE
	push	ax	;@4E4DF
	mov	cx, 3	;@4E4E0
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@4E4E3
	push	si	;@4E4E8
	lea	ax, [bp-4]	;@4E4E9
	mov	dx, ss	;@4E4EC
	mov	cx, 4	;@4E4EE
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@4E4F1
	db	9Ah, 25h, 0, 40h, 2	; lcall 0x240, 0x25	;@4E4F6
	mov	si, ax	;@4E4FB
	mov	es, word ptr ds:[65B6h]	;@4E4FD
	mov	word ptr es:[si+0Bh], di	;@4E501
	xor	di, di	;@4E505
	lea	ax, [bp-4]	;@4E507
	push	ss	;@4E50A
	push	ax	;@4E50B
	push	ss	;@4E50C
	lea	ax, [bp-0Ch]	;@4E50D
	push	ax	;@4E510
	mov	ax, 65EAh	;@4E511
	mov	dx, ds	;@4E514
	mov	cx, 4	;@4E516
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@4E519
	db	9Ah, 43h, 0, 40h, 2	; lcall 0x240, 0x43	;@4E51E
	lea	ax, [bp-0Ch]	;@4E523
	push	ss	;@4E526
	push	ax	;@4E527
	mov	cx, 3	;@4E528
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@4E52B
	mov	es, word ptr ds:[65B6h]	;@4E530
	cmp	word ptr es:[si+0Bh], 0	;@4E534
	je	@@15	;@4E539
	push	word ptr [bp+8]	;@4E53B
	push	word ptr [bp+6]	;@4E53E
	lea	ax, [bp-4]	;@4E541
	push	ss	;@4E544
	push	ax	;@4E545
	mov	cx, 3	;@4E546
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@4E549
	jmp	short @@15	;@4E54E
@@10:	or	di, di	;@4E550
	je	@@11	;@4E552
	mov	ax, 0BEh	;@4E554
	push	ax	;@4E557
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4E558
@@11:	push	cs	;@4E55D
	call	L4E35E	;@4E55E
	mov	di, ax	;@4E561
	mov	byte ptr [bp-1], 0	;@4E563
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4E567
	cmp	word ptr ds:[60DEh], 2Fh	;@4E56C
	jne	@@12	;@4E571
	mov	ax, 15Eh	;@4E573
	jmp	short @@13	;@4E576
@@12:	cmp	word ptr ds:[60DEh], 21h	;@4E578
	jne	@@14	;@4E57D
	mov	ax, 10Ch	;@4E57F
@@13:	push	ax	;@4E582
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4E583
@@14:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4E588
@@15:	cmp	word ptr ds:[60DEh], 18h	;@4E58D
	jne	@@16	;@4E592
	jmp	@@3	;@4E594
@@16:	cmp	word ptr ds:[60DEh], 1Bh	;@4E597
	jne	@@17	;@4E59C
	jmp	@@3	;@4E59E
@@17:	cmp	word ptr ds:[60DEh], 31h	;@4E5A1
	jne	@@20	;@4E5A6
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@4E5A8
	cmp	word ptr ds:[847Ch], 67h	;@4E5AD
	jne	@@18	;@4E5B2
	jmp	@@3	;@4E5B4
@@18:	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@4E5B7
	cmp	word ptr ds:[847Ch], 2Fh	;@4E5BC
	jne	@@19	;@4E5C1
	jmp	@@3	;@4E5C3
@@19:	cmp	word ptr [bp+12h], 0	;@4E5C6
	jne	@@20	;@4E5CA
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@4E5CC
	cmp	word ptr ds:[847Ch], 21h	;@4E5D1
	jne	@@20	;@4E5D6
	jmp	@@3	;@4E5D8
@@20:	mov	al, byte ptr [bp-1]	;@4E5DB
	mov	ah, 0	;@4E5DE
	or	ax, ax	;@4E5E0
	jne	@@21	;@4E5E2
	les	bx, dword ptr [bp+0Eh]	;@4E5E4
	mov	word ptr es:[bx], di	;@4E5E7
@@21:	push	word ptr [bp+0Ch]	;@4E5EA
	push	word ptr [bp+0Ah]	;@4E5ED
	lea	ax, [bp-4]	;@4E5F0
	push	ss	;@4E5F3
	push	ax	;@4E5F4
	mov	cx, 3	;@4E5F5
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@4E5F8
	mov	ax, si	;@4E5FD
	pop	di	;@4E5FF
	pop	si	;@4E600
	mov	sp, bp	;@4E601
	pop	bp	;@4E603
	retf	10h	;@4E604
TYPE_OPERATOR:	push	bp	;@4E607
	mov	bp, sp	;@4E608
	sub	sp, 16h	;@4E60A
	push	si	;@4E60D
	push	di	;@4E60E
	mov	si, 82h	;@4E60F
	cmp	word ptr ds:[60DEh], 6Dh	;@4E612
	je	@@1	;@4E617
	jmp	@@16	;@4E619
@@1:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4E61C
	mov	si, word ptr ds:[60DEh]	;@4E621
	cmp	word ptr ds:[60DEh], 2Bh	;@4E625
	jne	@@2	;@4E62A
	jmp	@@11	;@4E62C
@@2:	push	ds	;@4E62F
	mov	ax, 659Eh	;@4E630
	push	ax	;@4E633
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@4E634
	or	al, al	;@4E639
	jne	@@3	;@4E63B
	jmp	@@11	;@4E63D
@@3:	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@4E640
	cmp	word ptr ds:[847Ch], 67h	;@4E645
	jne	@@4	;@4E64A
	jmp	@@11	;@4E64C
@@4:	mov	si, 37h	;@4E64F
	mov	ax, word ptr ds:[60E4h]	;@4E652
	mov	word ptr [bp-16h], ax	;@4E655
	mov	ax, 6	;@4E658
	push	ax	;@4E65B
	push	ss	;@4E65C
	lea	ax, [bp-4]	;@4E65D
	push	ax	;@4E660
	push	ss	;@4E661
	lea	ax, [bp-1]	;@4E662
	push	ax	;@4E665
	push	ss	;@4E666
	lea	ax, [bp-2]	;@4E667
	push	ax	;@4E66A
	push	ss	;@4E66B
	lea	ax, [bp-16h]	;@4E66C
	push	ax	;@4E66F
	push	ss	;@4E670
	lea	ax, [bp-0Eh]	;@4E671
	push	ax	;@4E674
	push	ss	;@4E675
	lea	ax, [bp-13h]	;@4E676
	push	ax	;@4E679
	db	9Ah, 34h, 0, 40h, 2	; lcall 0x240, 0x34	;@4E67A
	cmp	word ptr [bp-4], 82h	;@4E67F
	jne	@@5	;@4E684
	cmp	byte ptr [bp-1], 0	;@4E686
	jne	@@5	;@4E68A
	cmp	byte ptr [bp-2], 0	;@4E68C
	je	@@9	;@4E690
@@5:	mov	ax, 102h	;@4E692
	push	ax	;@4E695
	cmp	byte ptr [bp-1], 0	;@4E696
	je	@@6	;@4E69A
	mov	dx, ds	;@4E69C
	mov	ax, 3346h	;@4E69E
	jmp	short @@8	;@4E6A1
@@6:	cmp	byte ptr [bp-2], 0	;@4E6A3
	je	@@7	;@4E6A7
	mov	dx, ds	;@4E6A9
	mov	ax, 334Dh	;@4E6AB
	jmp	short @@8	;@4E6AE
@@7:	mov	bx, word ptr [bp-4]	;@4E6B0
	shl	bx, 1	;@4E6B3
	push	word ptr [bx+639Eh]	;@4E6B5
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@4E6B9
@@8:	push	dx	;@4E6BE
	push	ax	;@4E6BF
	xor	ax, ax	;@4E6C0
	xor	dx, dx	;@4E6C2
	push	ax	;@4E6C4
	push	dx	;@4E6C5
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4E6C6
@@9:	push	word ptr [bp-16h]	;@4E6CB
	mov	ax, 6	;@4E6CE
	push	ax	;@4E6D1
	push	ss	;@4E6D2
	lea	ax, [bp-16h]	;@4E6D3
	push	ax	;@4E6D6
	push	ss	;@4E6D7
	lea	ax, [bp-0Ah]	;@4E6D8
	push	ax	;@4E6DB
	push	ss	;@4E6DC
	lea	ax, [bp-6]	;@4E6DD
	push	ax	;@4E6E0
	push	ss	;@4E6E1
	lea	ax, [bp-8]	;@4E6E2
	push	ax	;@4E6E5
	push	ss	;@4E6E6
	lea	ax, [bp-0Eh]	;@4E6E7
	push	ax	;@4E6EA
	push	ss	;@4E6EB
	lea	ax, [bp-12h]	;@4E6EC
	push	ax	;@4E6EF
	db	9Ah, 3Eh, 0, 40h, 2	; lcall 0x240, 0x3e	;@4E6F0
	cmp	word ptr ds:[60F6h], 0	;@4E6F5
	je	@@10	;@4E6FA
	mov	al, byte ptr ds:[6522h]	;@4E6FC
	mov	ah, 0	;@4E6FF
	or	ax, ax	;@4E701
	jne	@@10	;@4E703
	mov	ax, 10Eh	;@4E705
	push	ax	;@4E708
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4E709
@@10:	les	bx, dword ptr [bp+6]	;@4E70E
	mov	word ptr es:[bx], 2	;@4E711
	mov	bx, si	;@4E716
	shl	bx, 1	;@4E718
	mov	ax, word ptr [bx+639Eh]	;@4E71A
	les	bx, dword ptr [bp+0Ah]	;@4E71E
	mov	word ptr es:[bx], ax	;@4E721
	mov	ax, word ptr [bp-16h]	;@4E724
	jmp	@@21	;@4E727
@@11:	les	bx, dword ptr [bp+6]	;@4E72A
	mov	word ptr es:[bx], 1	;@4E72D
	mov	bx, si	;@4E732
	shl	bx, 1	;@4E734
	mov	ax, word ptr [bx+639Eh]	;@4E736
	les	bx, dword ptr [bp+0Ah]	;@4E73A
	mov	word ptr es:[bx], ax	;@4E73D
	mov	bx, word ptr ds:[60DEh]	;@4E740
	shl	bx, 1	;@4E744
	test	word ptr [bx+7D3h], 400h	;@4E746
	jne	@@12	;@4E74C
	mov	ax, 9Fh	;@4E74E
	push	ax	;@4E751
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4E752
@@12:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4E757
	cmp	si, 1	;@4E75C
	jne	@@13	;@4E75F
	mov	ax, 2	;@4E761
	push	ax	;@4E764
	mov	ax, 0E9h	;@4E765
	push	ax	;@4E768
	db	9Ah, 3Eh, 0, 0B0h, 3	; lcall 0x3b0, 0x3e	;@4E769
	jmp	@@20	;@4E76E
@@13:	cmp	si, 3	;@4E771
	jne	@@15	;@4E774
	cmp	word ptr ds:[60DEh], 4	;@4E776
	jne	@@14	;@4E77B
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4E77D
	jmp	@@20	;@4E782
@@14:	mov	ax, 0E5h	;@4E785
	push	ax	;@4E788
	push	ds	;@4E789
	mov	ax, 3355h	;@4E78A
	push	ax	;@4E78D
	xor	ax, ax	;@4E78E
	xor	dx, dx	;@4E790
	push	ax	;@4E792
	push	dx	;@4E793
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4E794
	jmp	short @@20	;@4E799
@@15:	jmp	short @@20	;@4E79B
@@16:	cmp	word ptr ds:[60DEh], 2Bh	;@4E79D
	jne	@@20	;@4E7A2
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4E7A4
	les	bx, dword ptr [bp+0Ah]	;@4E7A9
	mov	ax, word ptr ds:[63AAh]	;@4E7AC
	mov	word ptr es:[bx], ax	;@4E7AF
	les	bx, dword ptr [bp+6]	;@4E7B2
	mov	word ptr es:[bx], 4	;@4E7B5
	cmp	word ptr ds:[60DEh], 31h	;@4E7BA
	jne	@@20	;@4E7BF
	cmp	word ptr [bp+0Eh], 0	;@4E7C1
	jne	@@17	;@4E7C5
	cmp	word ptr ds:[60F6h], 0	;@4E7C7
	je	@@17	;@4E7CC
	mov	ax, word ptr ds:[6504h]	;@4E7CE
	mov	word ptr [bp+0Eh], ax	;@4E7D1
@@17:	push	word ptr ds:[65A7h]	;@4E7D4
	db	9Ah, 0CAh, 0, 28h, 3	; lcall 0x328, 0xca	;@4E7D8
	mov	di, ax	;@4E7DD
	mov	es, word ptr ds:[662Ch]	;@4E7DF
	mov	al, byte ptr es:[di+7]	;@4E7E3
	mov	ah, 0	;@4E7E7
	sar	ax, 1	;@4E7E9
	sar	ax, 1	;@4E7EB
	sar	ax, 1	;@4E7ED
	cmp	ax, 0Bh	;@4E7EF
	jne	@@18	;@4E7F2
	mov	ax, word ptr es:[di+4]	;@4E7F4
	cmp	ax, word ptr [bp+0Eh]	;@4E7F8
	je	@@19	;@4E7FB
	mov	ax, 7Dh	;@4E7FD
	push	ax	;@4E800
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4E801
	jmp	short @@19	;@4E806
@@18:	mov	ax, 0F7h	;@4E808
	push	ax	;@4E80B
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4E80C
@@19:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4E811
@@20:	mov	ax, word ptr [bp+10h]	;@4E816
@@21:	pop	di	;@4E819
	pop	si	;@4E81A
	mov	sp, bp	;@4E81B
	pop	bp	;@4E81D
	retf	0Ch	;@4E81E
LIST_FIND:	inc	bp	;@4E821
	push	bp	;@4E822
	mov	bp, sp	;@4E823
	push	si	;@4E825
	push	di	;@4E826
	mov	di, word ptr [bp+6]	;@4E827
	mov	si, word ptr [bp+4]	;@4E82A
	jmp	short @@3	;@4E82D
@@1:	cmp	si, di	;@4E82F
	je	@@2	;@4E831
	mov	es, word ptr ds:[6624h]	;@4E833
	mov	bx, word ptr es:[di+2]	;@4E837
	mov	es, word ptr ds:[65B6h]	;@4E83B
	mov	ax, word ptr es:[bx+5]	;@4E83F
	mov	es, word ptr ds:[6624h]	;@4E843
	mov	bx, word ptr es:[si+2]	;@4E847
	mov	es, word ptr ds:[65B6h]	;@4E84B
	cmp	ax, word ptr es:[bx+5]	;@4E84F
	jne	@@2	;@4E853
	mov	es, word ptr ds:[6624h]	;@4E855
	cmp	byte ptr es:[di+7], 0	;@4E859
	je	@@4	;@4E85E
	cmp	byte ptr es:[si+7], 0	;@4E860
	je	@@4	;@4E865
@@2:	push	di	;@4E867
	mov	es, word ptr ds:[6624h]	;@4E868
	mov	bx, word ptr es:[si+2]	;@4E86C
	mov	es, word ptr ds:[65B6h]	;@4E870
	mov	bx, word ptr es:[bx+5]	;@4E874
	mov	es, word ptr ds:[615Ah]	;@4E878
	push	word ptr es:[bx+0Ch]	;@4E87C
	call	LIST_FIND	;@4E880
	or	ax, ax	;@4E883
	jne	@@4	;@4E885
	mov	es, word ptr ds:[6624h]	;@4E887
	mov	si, word ptr es:[si]	;@4E88B
@@3:	or	si, si	;@4E88E
	jne	@@1	;@4E890
@@4:	mov	ax, si	;@4E892
	pop	di	;@4E894
	pop	si	;@4E895
	pop	bp	;@4E896
	dec	bp	;@4E897
	ret	4	;@4E898
LIST_PARSE:	inc	bp	;@4E89B
	push	bp	;@4E89C
	mov	bp, sp	;@4E89D
	sub	sp, 14h	;@4E89F
	push	si	;@4E8A2
	push	di	;@4E8A3
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4E8A4
	cmp	word ptr ds:[60DEh], 5	;@4E8A9
	jne	@@1	;@4E8AE
	mov	ax, 0F7h	;@4E8B0
	push	ax	;@4E8B3
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4E8B4
@@1:	cmp	word ptr ds:[6510h], 0	;@4E8B9
	jne	@@2	;@4E8BE
	mov	ax, 1	;@4E8C0
	jmp	short @@3	;@4E8C3
@@2:	xor	ax, ax	;@4E8C5
@@3:	mov	byte ptr [bp-2], al	;@4E8C7
	mov	byte ptr [bp-3], 0	;@4E8CA
	mov	word ptr [bp-6], 0	;@4E8CE
	jmp	@@24	;@4E8D3
@@4:	mov	byte ptr [bp-1], 0	;@4E8D6
	jmp	short @@14	;@4E8DA
@@5:	cmp	word ptr ds:[60DEh], 73h	;@4E8DC
	jne	@@7	;@4E8E1
	cmp	byte ptr [bp-1], 0	;@4E8E3
	je	@@6	;@4E8E7
	mov	ax, 0B1h	;@4E8E9
	push	ax	;@4E8EC
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4E8ED
@@6:	mov	byte ptr [bp-1], 1	;@4E8F2
	jmp	short @@13	;@4E8F6
@@7:	cmp	byte ptr [bp-3], 0	;@4E8F8
	je	@@8	;@4E8FC
	mov	ax, 0A9h	;@4E8FE
	push	ax	;@4E901
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4E902
@@8:	cmp	word ptr ds:[60DEh], 70h	;@4E907
	jne	@@9	;@4E90C
	mov	ax, 6Fh	;@4E90E
	push	ax	;@4E911
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4E912
	jmp	short @@12	;@4E917
@@9:	cmp	word ptr ds:[60DEh], 71h	;@4E919
	jne	@@10	;@4E91E
	mov	ax, 1	;@4E920
	jmp	short @@11	;@4E923
@@10:	xor	ax, ax	;@4E925
@@11:	mov	byte ptr [bp-2], al	;@4E927
@@12:	mov	byte ptr [bp-3], 1	;@4E92A
@@13:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4E92E
@@14:	cmp	word ptr ds:[60DEh], 71h	;@4E933
	je	@@5	;@4E938
	cmp	word ptr ds:[60DEh], 6Fh	;@4E93A
	je	@@5	;@4E93F
	cmp	word ptr ds:[60DEh], 70h	;@4E941
	je	@@5	;@4E946
	cmp	word ptr ds:[60DEh], 73h	;@4E948
	je	@@5	;@4E94D
	cmp	word ptr ds:[60DEh], 31h	;@4E94F
	je	@@17	;@4E954
	mov	ax, 0D4h	;@4E956
	push	ax	;@4E959
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4E95A
	cmp	word ptr ds:[60DEh], 8	;@4E95F
	jne	@@15	;@4E964
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4E966
@@15:	cmp	word ptr ds:[60DEh], 31h	;@4E96B
	jne	@@16	;@4E970
	jmp	@@22	;@4E972
@@16:	mov	ax, 5	;@4E975
	push	ax	;@4E978
	db	9Ah, 20h, 0, 88h, 2	; lcall 0x288, 0x20	;@4E979
	jmp	@@22	;@4E97E
@@17:	push	word ptr ds:[65A7h]	;@4E981
	db	9Ah, 2Ah, 0, 0B0h, 3	; lcall 0x3b0, 0x2a	;@4E985
	mov	di, ax	;@4E98A
	or	di, di	;@4E98C
	jne	@@18	;@4E98E
	mov	ax, 0F7h	;@4E990
	push	ax	;@4E993
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4E994
	jmp	@@22	;@4E999
@@18:	mov	es, word ptr ds:[65B6h]	;@4E99C
	mov	bx, word ptr es:[di]	;@4E9A0
	mov	al, byte ptr [bx+9EAh]	;@4E9A3
	mov	ah, 0	;@4E9A7
	test	ax, 40h	;@4E9A9
	je	@@19	;@4E9AC
	cmp	word ptr es:[di], 14h	;@4E9AE
	je	@@19	;@4E9B2
	push	di	;@4E9B4
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@4E9B5
	or	ax, dx	;@4E9BA
	jne	@@20	;@4E9BC
@@19:	mov	ax, 6Eh	;@4E9BE
	push	ax	;@4E9C1
	mov	es, word ptr ds:[65B6h]	;@4E9C2
	mov	bx, word ptr es:[di+5]	;@4E9C6
	mov	es, word ptr ds:[615Ah]	;@4E9CA
	mov	bx, word ptr es:[bx+6]	;@4E9CE
	mov	es, word ptr ds:[662Ch]	;@4E9D2
	push	word ptr es:[bx+2]	;@4E9D6
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@4E9DA
	jmp	short @@22	;@4E9DF
@@20:	mov	word ptr [bp-0Eh], di	;@4E9E1
	mov	word ptr [bp-0Ch], 0	;@4E9E4
	mov	al, byte ptr [bp-2]	;@4E9E9
	mov	byte ptr [bp-0Ah], al	;@4E9EC
	mov	al, byte ptr [bp-1]	;@4E9EF
	mov	byte ptr [bp-9], al	;@4E9F2
	mov	byte ptr [bp-8], 0	;@4E9F5
	push	ss	;@4E9F9
	lea	ax, [bp-6]	;@4E9FA
	push	ax	;@4E9FD
	lea	ax, [bp-10h]	;@4E9FE
	mov	dx, ss	;@4EA01
	mov	cx, 0Ah	;@4EA03
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@4EA06
	push	ss	;@4EA0B
	lea	ax, [bp-13h]	;@4EA0C
	push	ax	;@4EA0F
	db	9Ah, 0D9h, 0, 38h, 2	; lcall 0x238, 0xd9	;@4EA10
	cmp	byte ptr [bp-13h], 0	;@4EA15
	je	@@21	;@4EA19
	mov	ax, 0AAh	;@4EA1B
	push	ax	;@4EA1E
	mov	es, word ptr ds:[65B6h]	;@4EA1F
	mov	bx, word ptr es:[di+5]	;@4EA23
	mov	es, word ptr ds:[615Ah]	;@4EA27
	mov	bx, word ptr es:[bx+6]	;@4EA2B
	mov	es, word ptr ds:[662Ch]	;@4EA2F
	push	word ptr es:[bx+2]	;@4EA33
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@4EA37
@@21:	mov	byte ptr [bp-1], 0	;@4EA3C
	mov	byte ptr [bp-2], 0	;@4EA40
	mov	byte ptr [bp-3], 0	;@4EA44
@@22:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4EA48
	cmp	word ptr ds:[60DEh], 8	;@4EA4D
	jne	@@23	;@4EA52
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4EA54
	jmp	short @@24	;@4EA59
@@23:	cmp	word ptr ds:[60DEh], 5	;@4EA5B
	je	@@24	;@4EA60
	mov	ax, 0CAh	;@4EA62
	push	ax	;@4EA65
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4EA66
@@24:	cmp	word ptr ds:[60DEh], 71h	;@4EA6B
	jne	@@25	;@4EA70
	jmp	@@4	;@4EA72
@@25:	cmp	word ptr ds:[60DEh], 6Fh	;@4EA75
	jne	@@26	;@4EA7A
	jmp	@@4	;@4EA7C
@@26:	cmp	word ptr ds:[60DEh], 70h	;@4EA7F
	jne	@@27	;@4EA84
	jmp	@@4	;@4EA86
@@27:	cmp	word ptr ds:[60DEh], 73h	;@4EA89
	jne	@@28	;@4EA8E
	jmp	@@4	;@4EA90
@@28:	cmp	word ptr ds:[60DEh], 31h	;@4EA93
	jne	@@29	;@4EA98
	jmp	@@4	;@4EA9A
@@29:	cmp	word ptr ds:[60DEh], 5	;@4EA9D
	je	@@30	;@4EAA2
	mov	ax, 0D8h	;@4EAA4
	push	ax	;@4EAA7
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4EAA8
	mov	ax, 5	;@4EAAD
	push	ax	;@4EAB0
	db	9Ah, 20h, 0, 88h, 2	; lcall 0x288, 0x20	;@4EAB1
@@30:	xor	si, si	;@4EAB6
	jmp	short @@32	;@4EAB8
@@31:	mov	ax, word ptr [bp-6]	;@4EABA
	mov	word ptr [bp-12h], ax	;@4EABD
	mov	es, word ptr ds:[6624h]	;@4EAC0
	mov	bx, word ptr [bp-12h]	;@4EAC4
	mov	ax, word ptr es:[bx]	;@4EAC7
	mov	word ptr [bp-6], ax	;@4EACA
	mov	word ptr es:[bx], si	;@4EACD
	mov	si, word ptr [bp-12h]	;@4EAD0
@@32:	cmp	word ptr [bp-6], 0	;@4EAD3
	jne	@@31	;@4EAD7
	mov	word ptr [bp-6], si	;@4EAD9
	mov	si, word ptr [bp-6]	;@4EADC
	jmp	short @@35	;@4EADF
@@33:	push	si	;@4EAE1
	push	word ptr [bp-6]	;@4EAE2
	call	LIST_FIND	;@4EAE5
	mov	word ptr [bp-12h], ax	;@4EAE8
	or	ax, ax	;@4EAEB
	je	@@34	;@4EAED
	mov	ax, 67h	;@4EAEF
	push	ax	;@4EAF2
	mov	es, word ptr ds:[6624h]	;@4EAF3
	push	word ptr es:[si+2]	;@4EAF7
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@4EAFB
	push	dx	;@4EB00
	push	ax	;@4EB01
	mov	bx, word ptr [bp-12h]	;@4EB02
	mov	es, word ptr ds:[6624h]	;@4EB05
	push	word ptr es:[bx+2]	;@4EB09
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@4EB0D
	push	dx	;@4EB12
	push	ax	;@4EB13
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4EB14
@@34:	mov	es, word ptr ds:[6624h]	;@4EB19
	mov	si, word ptr es:[si]	;@4EB1D
@@35:	or	si, si	;@4EB20
	jne	@@33	;@4EB22
	mov	ax, word ptr [bp-6]	;@4EB24
	pop	di	;@4EB27
	pop	si	;@4EB28
	mov	sp, bp	;@4EB29
	pop	bp	;@4EB2B
	dec	bp	;@4EB2C
	ret	;@4EB2D
LIST_FINISH:	inc	bp	;@4EB2E
	push	bp	;@4EB2F
	mov	bp, sp	;@4EB30
	sub	sp, 0Ah	;@4EB32
	push	si	;@4EB35
	push	di	;@4EB36
	mov	di, word ptr ds:[6504h]	;@4EB37
	mov	es, word ptr ds:[65B6h]	;@4EB3B
	mov	bx, word ptr es:[di+5]	;@4EB3F
	mov	es, word ptr ds:[615Ah]	;@4EB43
	test	word ptr es:[bx+18h], 8	;@4EB47
	je	@@1	;@4EB4D
	mov	ax, 1	;@4EB4F
	jmp	short @@2	;@4EB52
@@1:	xor	ax, ax	;@4EB54
@@2:	mov	byte ptr [bp-8], al	;@4EB56
	mov	es, word ptr ds:[65B6h]	;@4EB59
	mov	bx, word ptr es:[di+5]	;@4EB5D
	mov	es, word ptr ds:[615Ah]	;@4EB61
	test	word ptr es:[bx+18h], 10h	;@4EB65
	je	@@3	;@4EB6B
	mov	ax, 1	;@4EB6D
	jmp	short @@4	;@4EB70
@@3:	xor	ax, ax	;@4EB72
@@4:	mov	byte ptr [bp-9], al	;@4EB74
	mov	es, word ptr ds:[65B6h]	;@4EB77
	mov	bx, word ptr es:[di+5]	;@4EB7B
	mov	es, word ptr ds:[615Ah]	;@4EB7F
	test	word ptr es:[bx+18h], 100h	;@4EB83
	je	@@5	;@4EB89
	mov	ax, 1	;@4EB8B
	jmp	short @@6	;@4EB8E
@@5:	xor	ax, ax	;@4EB90
@@6:	mov	byte ptr [bp-0Ah], al	;@4EB92
	mov	word ptr [bp-2], 0	;@4EB95
	mov	word ptr [bp-4], 0	;@4EB9A
	mov	si, word ptr [bp+4]	;@4EB9F
	mov	word ptr ds:[652Bh], 0	;@4EBA2
	mov	byte ptr [bp-7], 0	;@4EBA8
	db	0E9h, 0D2h, 1	; jmp @@25	;@4EBAC
@@7:	mov	es, word ptr ds:[6624h]	;@4EBAF
	mov	ax, word ptr [bp-4]	;@4EBB3
	mov	word ptr es:[si+4], ax	;@4EBB6
	mov	ax, word ptr es:[si+2]	;@4EBBA
	mov	word ptr [bp-6], ax	;@4EBBE
	mov	bx, word ptr [bp-6]	;@4EBC1
	mov	es, word ptr ds:[65B6h]	;@4EBC4
	mov	bx, word ptr es:[bx+5]	;@4EBC8
	mov	es, word ptr ds:[615Ah]	;@4EBCC
	db	26h, 81h, 4Fh, 18h, 1, 0	; or word ptr es:[bx+18h], 1	;@4EBD0
	db	8Bh, 5Eh, 0FAh	; mov bx, word ptr [bp-6]	;@4EBD6
	mov	es, word ptr ds:[65B6h]	;@4EBD9
	mov	bx, word ptr es:[bx+5]	;@4EBDD
	mov	es, word ptr ds:[615Ah]	;@4EBE1
	mov	ax, word ptr es:[bx+18h]	;@4EBE5
	and	ax, 400h	;@4EBE9
	mov	es, word ptr ds:[65B6h]	;@4EBEC
	mov	bx, word ptr es:[di+5]	;@4EBF0
	mov	es, word ptr ds:[615Ah]	;@4EBF4
	or	word ptr es:[bx+18h], ax	;@4EBF8
	mov	bx, word ptr [bp-6]	;@4EBFC
	mov	es, word ptr ds:[65B6h]	;@4EBFF
	mov	bx, word ptr es:[bx+5]	;@4EC03
	mov	es, word ptr ds:[615Ah]	;@4EC07
	test	word ptr es:[bx+18h], 800h	;@4EC0B
	je	@@8	;@4EC11
	mov	es, word ptr ds:[65B6h]	;@4EC13
	mov	bx, word ptr es:[di+5]	;@4EC17
	mov	es, word ptr ds:[615Ah]	;@4EC1B
	or	word ptr es:[bx+18h], 800h	;@4EC1F
	mov	es, word ptr ds:[6624h]	;@4EC25
	mov	byte ptr es:[si+8], 1	;@4EC29
@@8:	mov	bx, word ptr [bp-6]	;@4EC2E
	mov	es, word ptr ds:[65B6h]	;@4EC31
	mov	bx, word ptr es:[bx+5]	;@4EC35
	mov	es, word ptr ds:[615Ah]	;@4EC39
	test	word ptr es:[bx+18h], 8	;@4EC3D
	je	@@12	;@4EC43
	cmp	byte ptr [bp-9], 0	;@4EC45
	je	@@10	;@4EC49
	mov	ax, 0A5h	;@4EC4B
@@9:	push	ax	;@4EC4E
	push	word ptr [bp-6]	;@4EC4F
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@4EC52
	push	dx	;@4EC57
	push	ax	;@4EC58
	xor	ax, ax	;@4EC59
	xor	dx, dx	;@4EC5B
	push	ax	;@4EC5D
	push	dx	;@4EC5E
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4EC5F
	jmp	short @@18	;@4EC64
@@10:	cmp	byte ptr [bp-0Ah], 0	;@4EC66
	je	@@11	;@4EC6A
	mov	ax, 134h	;@4EC6C
	jmp	@@9	;@4EC6F
@@11:	mov	byte ptr [bp-8], 1	;@4EC71
	jmp	short @@18	;@4EC75
@@12:	mov	bx, word ptr [bp-6]	;@4EC77
	mov	es, word ptr ds:[65B6h]	;@4EC7A
	mov	bx, word ptr es:[bx+5]	;@4EC7E
	mov	es, word ptr ds:[615Ah]	;@4EC82
	test	word ptr es:[bx+18h], 100h	;@4EC86
	je	@@15	;@4EC8C
	cmp	byte ptr [bp-9], 0	;@4EC8E
	je	@@13	;@4EC92
	mov	ax, 137h	;@4EC94
	jmp	@@9	;@4EC97
@@13:	cmp	byte ptr [bp-8], 0	;@4EC99
	je	@@14	;@4EC9D
	mov	ax, 135h	;@4EC9F
	jmp	@@9	;@4ECA2
@@14:	mov	byte ptr [bp-0Ah], 1	;@4ECA4
	jmp	short @@18	;@4ECA8
@@15:	cmp	byte ptr [bp-8], 0	;@4ECAA
	je	@@16	;@4ECAE
	mov	ax, 0A4h	;@4ECB0
	jmp	@@9	;@4ECB3
@@16:	cmp	byte ptr [bp-0Ah], 0	;@4ECB5
	je	@@17	;@4ECB9
	mov	ax, 136h	;@4ECBB
	jmp	@@9	;@4ECBE
@@17:	mov	byte ptr [bp-9], 1	;@4ECC0
@@18:	mov	es, word ptr ds:[6624h]	;@4ECC4
	cmp	byte ptr es:[si+7], 0	;@4ECC8
	je	@@19	;@4ECCD
	mov	bx, word ptr es:[si+2]	;@4ECCF
	mov	es, word ptr ds:[65B6h]	;@4ECD3
	mov	bx, word ptr es:[bx+5]	;@4ECD7
	mov	es, word ptr ds:[615Ah]	;@4ECDB
	push	word ptr es:[bx+14h]	;@4ECDF
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@4ECE3
	add	word ptr [bp-4], ax	;@4ECE8
	adc	word ptr [bp-2], dx	;@4ECEB
	mov	byte ptr [bp-7], 1	;@4ECEE
	jmp	@@24	;@4ECF2
@@19:	cmp	byte ptr [bp-7], 0	;@4ECF5
	jne	@@20	;@4ECF9
	mov	es, word ptr ds:[6624h]	;@4ECFB
	mov	bx, word ptr es:[si+2]	;@4ECFF
	mov	es, word ptr ds:[65B6h]	;@4ED03
	mov	bx, word ptr es:[bx+5]	;@4ED07
	mov	es, word ptr ds:[615Ah]	;@4ED0B
	test	word ptr es:[bx+18h], 4	;@4ED0F
	je	@@21	;@4ED15
@@20:	mov	ax, 1	;@4ED17
	jmp	short @@22	;@4ED1A
@@21:	xor	ax, ax	;@4ED1C
@@22:	mov	byte ptr [bp-7], al	;@4ED1E
	cmp	word ptr ds:[652Bh], 0	;@4ED21
	jne	@@23	;@4ED26
	mov	ax, word ptr [bp-4]	;@4ED28
	or	ax, word ptr [bp-2]	;@4ED2B
	jne	@@23	;@4ED2E
	mov	es, word ptr ds:[6624h]	;@4ED30
	mov	bx, word ptr es:[si+2]	;@4ED34
	mov	es, word ptr ds:[65B6h]	;@4ED38
	mov	bx, word ptr es:[bx+5]	;@4ED3C
	mov	es, word ptr ds:[615Ah]	;@4ED40
	mov	ax, word ptr es:[bx+10h]	;@4ED44
	mov	word ptr ds:[652Bh], ax	;@4ED48
	cmp	word ptr ds:[652Bh], 0	;@4ED4B
	je	@@23	;@4ED50
	mov	es, word ptr ds:[6624h]	;@4ED52
	mov	byte ptr es:[si+8], 1	;@4ED56
@@23:	mov	es, word ptr ds:[6624h]	;@4ED5B
	mov	bx, word ptr es:[si+2]	;@4ED5F
	mov	es, word ptr ds:[65B6h]	;@4ED63
	mov	bx, word ptr es:[bx+5]	;@4ED67
	mov	es, word ptr ds:[615Ah]	;@4ED6B
	mov	ax, word ptr es:[bx+16h]	;@4ED6F
	add	word ptr [bp-4], ax	;@4ED73
	adc	word ptr [bp-2], 0	;@4ED76
@@24:	mov	es, word ptr ds:[6624h]	;@4ED7A
	mov	si, word ptr es:[si]	;@4ED7E
@@25:	or	si, si	;@4ED81
	je	@@26	;@4ED83
	jmp	@@7	;@4ED85
@@26:	mov	es, word ptr ds:[65B6h]	;@4ED88
	mov	bx, word ptr es:[di+5]	;@4ED8C
	mov	es, word ptr ds:[615Ah]	;@4ED90
	mov	ax, word ptr [bp+4]	;@4ED94
	mov	word ptr es:[bx+0Ch], ax	;@4ED97
	cmp	byte ptr [bp-7], 0	;@4ED9B
	db	74h, 12h	; je @@27	;@4ED9F
	mov	es, word ptr ds:[65B6h]	;@4EDA1
	mov	bx, word ptr es:[di+5]	;@4EDA5
	mov	es, word ptr ds:[615Ah]	;@4EDA9
	db	26h, 81h, 4Fh, 18h, 4, 0	; or word ptr es:[bx+18h], 4	;@4EDAD
@@27:	db	8Ah, 46h, 0F8h	; mov al, byte ptr [bp-8]	;@4EDB3
	mov	ah, 0	;@4EDB6
	or	ax, ax	;@4EDB8
	jne	@@29	;@4EDBA
	mov	al, byte ptr [bp-9]	;@4EDBC
	mov	ah, 0	;@4EDBF
	or	ax, ax	;@4EDC1
	jne	@@29	;@4EDC3
	mov	al, byte ptr [bp-0Ah]	;@4EDC5
	mov	ah, 0	;@4EDC8
	or	ax, ax	;@4EDCA
	jne	@@29	;@4EDCC
	cmp	byte ptr ds:[1798h], 0	;@4EDCE
	je	@@28	;@4EDD3
	mov	byte ptr [bp-0Ah], 1	;@4EDD5
	jmp	short @@29	;@4EDD9
@@28:	mov	al, byte ptr ds:[79EEh]	;@4EDDB
	mov	byte ptr [bp-8], al	;@4EDDE
@@29:	cmp	byte ptr [bp-8], 0	;@4EDE1
	je	@@30	;@4EDE5
	mov	ax, 8	;@4EDE7
	jmp	short @@32	;@4EDEA
@@30:	cmp	byte ptr [bp-0Ah], 0	;@4EDEC
	je	@@31	;@4EDF0
	mov	ax, 100h	;@4EDF2
	jmp	short @@32	;@4EDF5
@@31:	mov	ax, 10h	;@4EDF7
@@32:	mov	es, word ptr ds:[65B6h]	;@4EDFA
	mov	bx, word ptr es:[di+5]	;@4EDFE
	mov	es, word ptr ds:[615Ah]	;@4EE02
	or	word ptr es:[bx+18h], ax	;@4EE06
	mov	ax, word ptr [bp-2]	;@4EE0A
	mov	dx, word ptr [bp-4]	;@4EE0D
	mov	word ptr ds:[650Ah], ax	;@4EE10
	mov	word ptr ds:[6508h], dx	;@4EE13
	pop	di	;@4EE17
	pop	si	;@4EE18
	mov	sp, bp	;@4EE19
	pop	bp	;@4EE1B
	dec	bp	;@4EE1C
	ret	2	;@4EE1D
CACHE_ADD:	inc	bp	;@4EE20
	push	bp	;@4EE21
	mov	bp, sp	;@4EE22
	push	si	;@4EE24
	push	di	;@4EE25
	mov	di, word ptr [bp+6]	;@4EE26
	mov	si, word ptr ds:[60DAh]	;@4EE29
	jmp	short @@2	;@4EE2D
@@1:	mov	es, word ptr ds:[66ACh]	;@4EE2F
	cmp	word ptr es:[si+2], di	;@4EE33
	je	@@3	;@4EE37
	mov	es, word ptr ds:[66ACh]	;@4EE39
	mov	si, word ptr es:[si]	;@4EE3D
@@2:	or	si, si	;@4EE40
	jne	@@1	;@4EE42
@@3:	or	si, si	;@4EE44
	jne	@@4	;@4EE46
	push	ds	;@4EE48
	mov	ax, 66ACh	;@4EE49
	push	ax	;@4EE4C
	mov	ax, 6	;@4EE4D
	push	ax	;@4EE50
	db	9Ah, 2Fh, 0, 0E0h, 3	; lcall 0x3e0, 0x2f	;@4EE51
	mov	si, ax	;@4EE56
	mov	es, word ptr ds:[66ACh]	;@4EE58
	mov	ax, word ptr ds:[60DAh]	;@4EE5C
	mov	word ptr es:[si], ax	;@4EE5F
	mov	word ptr es:[si+2], di	;@4EE62
	mov	word ptr es:[si+4], 0	;@4EE66
	mov	word ptr ds:[60DAh], si	;@4EE6C
@@4:	mov	es, word ptr ds:[66ACh]	;@4EE70
	push	word ptr es:[si+4]	;@4EE74
	push	word ptr [bp+4]	;@4EE78
	db	9Ah, 0CFh, 0, 28h, 3	; lcall 0x328, 0xcf	;@4EE7B
	mov	es, word ptr ds:[66ACh]	;@4EE80
	mov	word ptr es:[si+4], ax	;@4EE84
	pop	di	;@4EE88
	pop	si	;@4EE89
	pop	bp	;@4EE8A
	dec	bp	;@4EE8B
	ret	4	;@4EE8C
TYPE_FINALIZE:	push	bp	;@4EE8F
	mov	bp, sp	;@4EE90
	sub	sp, 4	;@4EE92
	push	si	;@4EE95
	cmp	byte ptr ds:[651Eh], 0	;@4EE96
	je	@@1	;@4EE9B
	cmp	word ptr ds:[651Ch], 0	;@4EE9D
	jne	@@1	;@4EEA2
	mov	ax, 102h	;@4EEA4
	push	ax	;@4EEA7
	push	ds	;@4EEA8
	mov	ax, 334Dh	;@4EEA9
	push	ax	;@4EEAC
	xor	ax, ax	;@4EEAD
	xor	dx, dx	;@4EEAF
	push	ax	;@4EEB1
	push	dx	;@4EEB2
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4EEB3
@@1:	mov	es, word ptr ds:[65B6h]	;@4EEB8
	mov	bx, word ptr ds:[651Ah]	;@4EEBC
	mov	bx, word ptr es:[bx]	;@4EEC0
	test	byte ptr [bx+9EAh], 40h	;@4EEC3
	je	@@3	;@4EEC8
	cmp	word ptr ds:[6512h], 0	;@4EECA
	je	@@2	;@4EECF
	mov	ax, 0D2h	;@4EED1
	push	ax	;@4EED4
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4EED5
@@2:	mov	bx, word ptr ds:[651Ah]	;@4EEDA
	mov	es, word ptr ds:[65B6h]	;@4EEDE
	mov	bx, word ptr es:[bx+5]	;@4EEE2
	mov	es, word ptr ds:[615Ah]	;@4EEE6
	push	word ptr es:[bx+0Ah]	;@4EEEA
	push	word ptr ds:[6506h]	;@4EEEE
	db	9Ah, 0CFh, 0, 28h, 3	; lcall 0x328, 0xcf	;@4EEF2
	mov	bx, word ptr ds:[651Ah]	;@4EEF7
	mov	es, word ptr ds:[65B6h]	;@4EEFB
	mov	bx, word ptr es:[bx+5]	;@4EEFF
	mov	es, word ptr ds:[615Ah]	;@4EF03
	mov	word ptr es:[bx+0Ah], ax	;@4EF07
	jmp	@@25	;@4EF0B
@@3:	mov	es, word ptr ds:[65B6h]	;@4EF0E
	mov	bx, word ptr ds:[651Ah]	;@4EF12
	cmp	word ptr es:[bx], 12h	;@4EF16
	je	@@4	;@4EF1A
	jmp	@@16	;@4EF1C
@@4:	cmp	word ptr ds:[6516h], 0	;@4EF1F
	jne	@@6	;@4EF24
	push	word ptr ds:[6512h]	;@4EF26
	db	9Ah, 0CAh, 0, 28h, 3	; lcall 0x328, 0xca	;@4EF2A
	mov	si, ax	;@4EF2F
	or	si, si	;@4EF31
	je	@@6	;@4EF33
	mov	es, word ptr ds:[662Ch]	;@4EF35
	mov	al, byte ptr es:[si+7]	;@4EF39
	mov	ah, 0	;@4EF3D
	sar	ax, 1	;@4EF3F
	sar	ax, 1	;@4EF41
	sar	ax, 1	;@4EF43
	cmp	ax, 0Bh	;@4EF45
	jne	@@6	;@4EF48
	mov	ax, word ptr es:[si+4]	;@4EF4A
	cmp	ax, word ptr ds:[651Ch]	;@4EF4E
	jne	@@6	;@4EF52
	mov	word ptr ds:[6516h], 3	;@4EF54
	mov	al, byte ptr ds:[6522h]	;@4EF5A
	mov	ah, 0	;@4EF5D
	or	ax, ax	;@4EF5F
	jne	@@5	;@4EF61
	mov	ax, 76h	;@4EF63
	push	ax	;@4EF66
	push	word ptr ds:[6512h]	;@4EF67
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@4EF6B
@@5:	mov	ax, word ptr ds:[63A8h]	;@4EF70
	mov	word ptr ds:[6512h], ax	;@4EF73
@@6:	cmp	word ptr ds:[6516h], 1	;@4EF76
	jne	@@9	;@4EF7B
	cmp	word ptr ds:[6514h], 6Ch	;@4EF7D
	je	@@7	;@4EF82
	cmp	word ptr ds:[6514h], 69h	;@4EF84
	je	@@7	;@4EF89
	jmp	@@13	;@4EF8B
@@7:	cmp	word ptr ds:[6518h], 6Bh	;@4EF8E
	je	@@8	;@4EF93
	cmp	word ptr ds:[6518h], 82h	;@4EF95
	je	@@8	;@4EF9B
	mov	ax, 8Dh	;@4EF9D
	push	ax	;@4EFA0
	push	word ptr ds:[6512h]	;@4EFA1
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@4EFA5
@@8:	mov	byte ptr ds:[6520h], 1	;@4EFAA
	jmp	short @@13	;@4EFAF
@@9:	cmp	word ptr ds:[6516h], 3	;@4EFB1
	jne	@@11	;@4EFB6
	mov	bx, word ptr ds:[651Ch]	;@4EFB8
	mov	es, word ptr ds:[65B6h]	;@4EFBC
	mov	bx, word ptr es:[bx+5]	;@4EFC0
	mov	es, word ptr ds:[615Ah]	;@4EFC4
	test	word ptr es:[bx+18h], 4	;@4EFC8
	je	@@10	;@4EFCE
	push	word ptr ds:[651Ah]	;@4EFD0
	mov	ax, 73h	;@4EFD4
	push	ax	;@4EFD7
	db	9Ah, 0D4h, 0, 38h, 2	; lcall 0x238, 0xd4	;@4EFD8
@@10:	push	word ptr ds:[651Ch]	;@4EFDD
	xor	ax, ax	;@4EFE1
	push	ax	;@4EFE3
	mov	al, 0	;@4EFE4
	push	ax	;@4EFE6
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@4EFE7
	mov	bx, word ptr ds:[651Ah]	;@4EFEC
	mov	es, word ptr ds:[65B6h]	;@4EFF0
	jmp	short @@12	;@4EFF4
@@11:	cmp	word ptr ds:[6516h], 4	;@4EFF6
	jne	@@13	;@4EFFB
	push	word ptr ds:[651Ah]	;@4EFFD
	mov	ax, 69h	;@4F001
	push	ax	;@4F004
	db	9Ah, 0D4h, 0, 38h, 2	; lcall 0x238, 0xd4	;@4F005
	mov	bx, word ptr ds:[651Ah]	;@4F00A
	mov	es, word ptr ds:[65B6h]	;@4F00E
	mov	ax, word ptr ds:[64BAh]	;@4F012
@@12:	mov	word ptr es:[bx+7], ax	;@4F015
@@13:	cmp	word ptr ds:[651Ch], 0	;@4F019
	je	@@14	;@4F01E
	push	word ptr ds:[651Ch]	;@4F020
	push	word ptr ds:[651Ah]	;@4F024
	push	word ptr ds:[6512h]	;@4F028
	push	word ptr ds:[6516h]	;@4F02C
	db	9Ah, 39h, 0, 0B8h, 3	; lcall 0x3b8, 0x39	;@4F030
	mov	word ptr [bp-4], ax	;@4F035
	jmp	short @@15	;@4F038
@@14:	push	word ptr ds:[651Ah]	;@4F03A
	push	word ptr ds:[6512h]	;@4F03E
	push	word ptr ds:[6516h]	;@4F042
	mov	ax, 82h	;@4F046
	push	ax	;@4F049
	push	ss	;@4F04A
	lea	ax, [bp-4]	;@4F04B
	push	ax	;@4F04E
	push	ss	;@4F04F
	lea	ax, [bp-1]	;@4F050
	push	ax	;@4F053
	db	9Ah, 25h, 0, 0C0h, 1	; lcall 0x1c0, 0x25	;@4F054
@@15:	push	word ptr [bp-4]	;@4F059
	push	word ptr ds:[6506h]	;@4F05C
	call	CACHE_ADD	;@4F060
	mov	ax, word ptr [bp-4]	;@4F063
	jmp	@@26	;@4F066
@@16:	mov	ax, word ptr ds:[651Ah]	;@4F069
	cmp	ax, word ptr ds:[60E4h]	;@4F06C
	je	@@17	;@4F070
	jmp	@@23	;@4F072
@@17:	cmp	word ptr ds:[6512h], 0	;@4F075
	jne	@@18	;@4F07A
	jmp	@@23	;@4F07C
@@18:	cmp	word ptr ds:[651Ch], 0	;@4F07F
	je	@@20	;@4F084
@@19:	mov	ax, 114h	;@4F086
	jmp	@@24	;@4F089
@@20:	push	word ptr ds:[6512h]	;@4F08C
	db	9Ah, 0CAh, 0, 28h, 3	; lcall 0x328, 0xca	;@4F090
	mov	word ptr [bp-4], ax	;@4F095
	cmp	word ptr [bp-4], 0	;@4F098
	je	@@21	;@4F09C
	jmp	@@19	;@4F09E
@@21:	cmp	word ptr ds:[651Ch], 0	;@4F0A0
	jne	@@22	;@4F0A5
	cmp	word ptr ds:[6516h], 0	;@4F0A7
	jne	@@22	;@4F0AC
	push	word ptr ds:[6512h]	;@4F0AE
	db	9Ah, 98h, 0, 28h, 3	; lcall 0x328, 0x98	;@4F0B2
	mov	si, ax	;@4F0B7
	mov	es, word ptr ds:[662Ch]	;@4F0B9
	mov	al, byte ptr es:[si+7]	;@4F0BD
	and	al, 7	;@4F0C1
	or	al, 58h	;@4F0C3
	mov	byte ptr es:[si+7], al	;@4F0C5
	mov	ax, 42h	;@4F0C9
	push	ax	;@4F0CC
	mov	ax, 82h	;@4F0CD
	push	ax	;@4F0D0
	db	9Ah, 2Fh, 0, 40h, 2	; lcall 0x240, 0x2f	;@4F0D1
	mov	es, word ptr ds:[662Ch]	;@4F0D6
	mov	word ptr es:[si+4], ax	;@4F0DA
	mov	bx, word ptr es:[si+4]	;@4F0DE
	mov	es, word ptr ds:[65B6h]	;@4F0E2
	mov	bx, word ptr es:[bx+5]	;@4F0E6
	mov	es, word ptr ds:[615Ah]	;@4F0EA
	mov	word ptr es:[bx+6], si	;@4F0EE
	xor	ax, ax	;@4F0F2
	push	ax	;@4F0F4
	push	word ptr ds:[6506h]	;@4F0F5
	db	9Ah, 0CFh, 0, 28h, 3	; lcall 0x328, 0xcf	;@4F0F9
	mov	es, word ptr ds:[662Ch]	;@4F0FE
	mov	bx, word ptr es:[si+4]	;@4F102
	mov	es, word ptr ds:[65B6h]	;@4F106
	mov	bx, word ptr es:[bx+5]	;@4F10A
	mov	es, word ptr ds:[615Ah]	;@4F10E
	mov	word ptr es:[bx+0Ah], ax	;@4F112
	jmp	short @@25	;@4F116
@@22:	mov	ax, 0D2h	;@4F118
	push	ax	;@4F11B
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4F11C
	jmp	short @@25	;@4F121
@@23:	mov	ax, 0D2h	;@4F123
@@24:	push	ax	;@4F126
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4F127
@@25:	xor	ax, ax	;@4F12C
@@26:	pop	si	;@4F12E
	mov	sp, bp	;@4F12F
	pop	bp	;@4F131
	retf	;@4F132
TYPE_DECLARE:	push	bp	;@4F133
	mov	bp, sp	;@4F134
	sub	sp, 8	;@4F136
	push	si	;@4F139
	push	di	;@4F13A
	push	word ptr ds:[65A7h]	;@4F13B
	db	9Ah, 2Ah, 0, 0B0h, 3	; lcall 0x3b0, 0x2a	;@4F13F
	mov	word ptr [bp-2], ax	;@4F144
	cmp	word ptr ds:[6510h], 2	;@4F147
	jne	@@2	;@4F14C
	mov	ax, 104h	;@4F14E
@@1:	push	ax	;@4F151
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4F152
	jmp	@@6	;@4F157
@@2:	cmp	word ptr [bp-2], 0	;@4F15A
	jne	@@3	;@4F15E
	mov	ax, 0F7h	;@4F160
	jmp	@@1	;@4F163
@@3:	mov	bx, word ptr ds:[6504h]	;@4F165
	mov	es, word ptr ds:[65B6h]	;@4F169
	mov	bx, word ptr es:[bx+5]	;@4F16D
	mov	es, word ptr ds:[615Ah]	;@4F171
	mov	si, word ptr es:[bx+0Ch]	;@4F175
	mov	es, word ptr ds:[6624h]	;@4F179
	mov	ax, word ptr [bp-2]	;@4F17D
	mov	word ptr es:[2], ax	;@4F180
	jmp	short @@5	;@4F184
@@4:	mov	es, word ptr ds:[6624h]	;@4F186
	mov	si, word ptr es:[si]	;@4F18A
@@5:	mov	es, word ptr ds:[6624h]	;@4F18D
	mov	bx, word ptr es:[si+2]	;@4F191
	mov	es, word ptr ds:[65B6h]	;@4F195
	mov	ax, word ptr es:[bx+5]	;@4F199
	mov	bx, word ptr [bp-2]	;@4F19D
	cmp	ax, word ptr es:[bx+5]	;@4F1A0
	jne	@@4	;@4F1A4
	or	si, si	;@4F1A6
	jne	@@6	;@4F1A8
	mov	ax, 0BFh	;@4F1AA
	push	ax	;@4F1AD
	mov	bx, word ptr es:[bx+5]	;@4F1AE
	mov	es, word ptr ds:[615Ah]	;@4F1B2
	mov	bx, word ptr es:[bx+6]	;@4F1B6
	mov	es, word ptr ds:[662Ch]	;@4F1BA
	push	word ptr es:[bx+2]	;@4F1BE
	db	9Ah, 2Ah, 0, 88h, 2	; lcall 0x288, 0x2a	;@4F1C2
	push	dx	;@4F1C7
	push	ax	;@4F1C8
	push	word ptr ds:[6504h]	;@4F1C9
	db	9Ah, 43h, 0, 0C8h, 2	; lcall 0x2c8, 0x43	;@4F1CD
	push	dx	;@4F1D2
	push	ax	;@4F1D3
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4F1D4
@@6:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4F1D9
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4F1DE
	cmp	word ptr ds:[60DEh], 6Dh	;@4F1E3
	jne	@@8	;@4F1E8
	xor	ax, ax	;@4F1EA
	push	ax	;@4F1EC
	push	ax	;@4F1ED
	push	ss	;@4F1EE
	lea	ax, [bp-4]	;@4F1EF
	push	ax	;@4F1F2
	push	ss	;@4F1F3
	lea	ax, [bp-6]	;@4F1F4
	push	ax	;@4F1F7
	push	cs	;@4F1F8
	call	TYPE_OPERATOR	;@4F1F9
	cmp	word ptr [bp-6], 2	;@4F1FC
	jne	@@10	;@4F200
	mov	ax, 9Fh	;@4F202
@@7:	push	ax	;@4F205
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4F206
	mov	ax, 7	;@4F20B
	push	ax	;@4F20E
	db	9Ah, 20h, 0, 88h, 2	; lcall 0x288, 0x20	;@4F20F
	jmp	@@19	;@4F214
@@8:	cmp	word ptr ds:[60DEh], 31h	;@4F217
	jne	@@9	;@4F21C
	mov	ax, word ptr ds:[65A7h]	;@4F21E
	mov	word ptr [bp-4], ax	;@4F221
	mov	word ptr [bp-6], 0	;@4F224
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4F229
	jmp	short @@10	;@4F22E
@@9:	mov	ax, 0D4h	;@4F230
	jmp	@@7	;@4F233
@@10:	cmp	word ptr [bp-2], 0	;@4F235
	jne	@@11	;@4F239
	jmp	@@19	;@4F23B
@@11:	push	word ptr [bp-4]	;@4F23E
	push	word ptr [bp-2]	;@4F241
	db	9Ah, 25h, 0, 40h, 5	; lcall 0x540, 0x25	;@4F244
	mov	di, ax	;@4F249
	or	di, di	;@4F24B
	jne	@@13	;@4F24D
	mov	ax, 0D0h	;@4F24F
@@12:	push	ax	;@4F252
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4F253
	jmp	short @@18	;@4F258
@@13:	mov	es, word ptr ds:[7AC0h]	;@4F25A
	mov	al, byte ptr es:[di+4]	;@4F25E
	mov	ah, 0	;@4F262
	sar	ax, 1	;@4F264
	sar	ax, 1	;@4F266
	and	ax, 7	;@4F268
	cmp	ax, word ptr ds:[6510h]	;@4F26B
	je	@@14	;@4F26F
	mov	ax, 69h	;@4F271
	jmp	@@12	;@4F274
@@14:	mov	es, word ptr ds:[7AC0h]	;@4F276
	mov	al, byte ptr es:[di+4]	;@4F27A
	mov	ah, 0	;@4F27E
	and	ax, 3	;@4F280
	cmp	ax, 3	;@4F283
	jne	@@18	;@4F286
	mov	ax, word ptr es:[di+6]	;@4F288
	jmp	short @@17	;@4F28C
@@15:	mov	bx, word ptr [bp-8]	;@4F28E
	mov	es, word ptr ds:[662Ch]	;@4F291
	mov	al, byte ptr es:[bx+0Ch]	;@4F295
	mov	ah, 0	;@4F299
	sar	ax, 1	;@4F29B
	sar	ax, 1	;@4F29D
	cmp	ax, word ptr ds:[6510h]	;@4F29F
	je	@@16	;@4F2A3
	mov	ax, 69h	;@4F2A5
	push	ax	;@4F2A8
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4F2A9
	xor	di, di	;@4F2AE
	jmp	short @@18	;@4F2B0
@@16:	mov	bx, word ptr [bp-8]	;@4F2B2
	mov	es, word ptr ds:[662Ch]	;@4F2B5
	mov	ax, word ptr es:[bx+13h]	;@4F2B9
@@17:	mov	word ptr [bp-8], ax	;@4F2BD
	cmp	word ptr [bp-8], 0	;@4F2C0
	jne	@@15	;@4F2C4
@@18:	or	di, di	;@4F2C6
	je	@@19	;@4F2C8
	mov	bx, word ptr ds:[6504h]	;@4F2CA
	mov	es, word ptr ds:[65B6h]	;@4F2CE
	mov	bx, word ptr es:[bx+5]	;@4F2D2
	mov	es, word ptr ds:[615Ah]	;@4F2D6
	push	word ptr es:[bx+0Eh]	;@4F2DA
	push	di	;@4F2DE
	db	9Ah, 2Ah, 0, 28h, 3	; lcall 0x328, 0x2a	;@4F2DF
	mov	bx, word ptr ds:[6504h]	;@4F2E4
	mov	es, word ptr ds:[65B6h]	;@4F2E8
	mov	bx, word ptr es:[bx+5]	;@4F2EC
	mov	es, word ptr ds:[615Ah]	;@4F2F0
	mov	word ptr es:[bx+0Eh], ax	;@4F2F4
@@19:	pop	di	;@4F2F8
	pop	si	;@4F2F9
	mov	sp, bp	;@4F2FA
	pop	bp	;@4F2FC
	retf	;@4F2FD
TYPE_COMMIT:	inc	bp	;@4F2FE
	push	bp	;@4F2FF
	mov	bp, sp	;@4F300
	cmp	word ptr ds:[6516h], 1	;@4F302
	jne	@@3	;@4F307
	cmp	word ptr ds:[6514h], 6Ch	;@4F309
	je	@@1	;@4F30E
	cmp	word ptr ds:[6514h], 69h	;@4F310
	je	@@1	;@4F315
	jmp	@@7	;@4F317
@@1:	cmp	word ptr ds:[6518h], 6Bh	;@4F31A
	je	@@2	;@4F31F
	cmp	word ptr ds:[6518h], 82h	;@4F321
	je	@@2	;@4F327
	mov	ax, 8Dh	;@4F329
	push	ax	;@4F32C
	push	word ptr ds:[6512h]	;@4F32D
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@4F331
@@2:	mov	byte ptr ds:[6520h], 1	;@4F336
	jmp	short @@7	;@4F33B
@@3:	cmp	word ptr ds:[6516h], 3	;@4F33D
	jne	@@5	;@4F342
	mov	bx, word ptr ds:[6504h]	;@4F344
	mov	es, word ptr ds:[65B6h]	;@4F348
	mov	bx, word ptr es:[bx+5]	;@4F34C
	mov	es, word ptr ds:[615Ah]	;@4F350
	test	word ptr es:[bx+18h], 4	;@4F354
	je	@@4	;@4F35A
	push	word ptr ds:[651Ah]	;@4F35C
	mov	ax, 73h	;@4F360
	push	ax	;@4F363
	db	9Ah, 0D4h, 0, 38h, 2	; lcall 0x238, 0xd4	;@4F364
@@4:	push	word ptr ds:[6504h]	;@4F369
	xor	ax, ax	;@4F36D
	push	ax	;@4F36F
	mov	al, 0	;@4F370
	push	ax	;@4F372
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@4F373
	mov	bx, word ptr ds:[651Ah]	;@4F378
	mov	es, word ptr ds:[65B6h]	;@4F37C
	jmp	short @@6	;@4F380
@@5:	cmp	word ptr ds:[6516h], 4	;@4F382
	jne	@@7	;@4F387
	push	word ptr ds:[651Ah]	;@4F389
	mov	ax, 69h	;@4F38D
	push	ax	;@4F390
	db	9Ah, 0D4h, 0, 38h, 2	; lcall 0x238, 0xd4	;@4F391
	mov	bx, word ptr ds:[651Ah]	;@4F396
	mov	es, word ptr ds:[65B6h]	;@4F39A
	mov	ax, word ptr ds:[64BAh]	;@4F39E
@@6:	mov	word ptr es:[bx+7], ax	;@4F3A1
@@7:	mov	al, byte ptr ds:[6520h]	;@4F3A5
	mov	ah, 0	;@4F3A8
	or	ax, ax	;@4F3AA
	jne	@@8	;@4F3AC
	push	word ptr ds:[6504h]	;@4F3AE
	push	word ptr ds:[651Ah]	;@4F3B2
	db	9Ah, 8Eh, 0, 38h, 2	; lcall 0x238, 0x8e	;@4F3B6
@@8:	pop	bp	;@4F3BB
	dec	bp	;@4F3BC
	ret	;@4F3BD
TYPE_RESOLVE:	inc	bp	;@4F3BE
	push	bp	;@4F3BF
	mov	bp, sp	;@4F3C0
	sub	sp, 6	;@4F3C2
	push	si	;@4F3C5
	push	di	;@4F3C6
	mov	bx, word ptr [bp+8]	;@4F3C7
	mov	es, word ptr ds:[65B6h]	;@4F3CA
	mov	bx, word ptr es:[bx+5]	;@4F3CE
	mov	es, word ptr ds:[615Ah]	;@4F3D2
	mov	si, word ptr es:[bx+0Ch]	;@4F3D6
	mov	bx, word ptr [bp+6]	;@4F3DA
	mov	es, word ptr ds:[662Ch]	;@4F3DD
	mov	ax, word ptr es:[bx+4]	;@4F3E1
	mov	word ptr [bp-6], ax	;@4F3E5
	push	word ptr es:[bx+2]	;@4F3E8
	push	word ptr [bp+8]	;@4F3EC
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@4F3EF
	mov	word ptr [bp-2], ax	;@4F3F4
	mov	bx, word ptr [bp-2]	;@4F3F7
	mov	es, word ptr ds:[7AC0h]	;@4F3FA
	mov	al, byte ptr es:[bx+4]	;@4F3FE
	mov	ah, 0	;@4F402
	and	ax, 3	;@4F404
	cmp	ax, 3	;@4F407
	je	@@1	;@4F40A
	jmp	@@13	;@4F40C
@@1:	mov	di, word ptr es:[bx+6]	;@4F40F
	mov	es, word ptr ds:[662Ch]	;@4F413
	mov	ax, word ptr [bp-6]	;@4F417
	mov	word ptr es:[4], ax	;@4F41A
	cmp	word ptr es:[di+0Fh], 2	;@4F41E
	jne	@@5	;@4F423
	jmp	short @@3	;@4F425
@@2:	mov	es, word ptr ds:[662Ch]	;@4F427
	mov	di, word ptr es:[di+13h]	;@4F42B
@@3:	mov	es, word ptr ds:[662Ch]	;@4F42F
	mov	bx, word ptr es:[di+4]	;@4F433
	mov	es, word ptr ds:[65B6h]	;@4F437
	push	word ptr es:[bx+7]	;@4F43B
	mov	bx, word ptr [bp-6]	;@4F43F
	push	word ptr es:[bx+7]	;@4F442
	xor	ax, ax	;@4F446
	push	ax	;@4F448
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@4F449
	mov	ah, 0	;@4F44E
	or	ax, ax	;@4F450
	je	@@2	;@4F452
	jmp	short @@6	;@4F454
@@4:	mov	es, word ptr ds:[662Ch]	;@4F456
	mov	di, word ptr es:[di+13h]	;@4F45A
@@5:	mov	es, word ptr ds:[662Ch]	;@4F45E
	push	word ptr es:[di+4]	;@4F462
	push	word ptr [bp-6]	;@4F466
	db	9Ah, 48h, 0, 38h, 2	; lcall 0x238, 0x48	;@4F469
	mov	ah, 0	;@4F46E
	or	ax, ax	;@4F470
	je	@@4	;@4F472
@@6:	or	di, di	;@4F474
	jne	@@7	;@4F476
	jmp	@@13	;@4F478
@@7:	mov	es, word ptr ds:[662Ch]	;@4F47B
	cmp	word ptr es:[di+15h], 0	;@4F47F
	jne	@@8	;@4F484
	test	word ptr es:[di+0Ah], 100h	;@4F486
	je	@@13	;@4F48C
@@8:	mov	es, word ptr ds:[662Ch]	;@4F48E
	mov	bx, word ptr es:[di+4]	;@4F492
	mov	es, word ptr ds:[65B6h]	;@4F496
	push	word ptr es:[bx+7]	;@4F49A
	mov	bx, word ptr [bp-6]	;@4F49E
	push	word ptr es:[bx+7]	;@4F4A1
	xor	ax, ax	;@4F4A5
	push	ax	;@4F4A7
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@4F4A8
	mov	ah, 0	;@4F4AD
	or	ax, ax	;@4F4AF
	jne	@@9	;@4F4B1
	mov	ax, 9Ch	;@4F4B3
	push	ax	;@4F4B6
	push	word ptr [bp+6]	;@4F4B7
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@4F4BA
	push	dx	;@4F4BF
	push	ax	;@4F4C0
	push	di	;@4F4C1
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@4F4C2
	push	dx	;@4F4C7
	push	ax	;@4F4C8
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4F4C9
@@9:	mov	ax, di	;@4F4CE
	jmp	short @@14	;@4F4D0
@@10:	mov	es, word ptr ds:[6624h]	;@4F4D2
	cmp	byte ptr es:[si+8], 0	;@4F4D6
	jne	@@11	;@4F4DB
	mov	al, byte ptr [bp+4]	;@4F4DD
	mov	ah, 0	;@4F4E0
	or	ax, ax	;@4F4E2
	jne	@@12	;@4F4E4
@@11:	mov	es, word ptr ds:[6624h]	;@4F4E6
	push	word ptr es:[si+2]	;@4F4EA
	push	word ptr [bp+6]	;@4F4EE
	mov	al, byte ptr [bp+4]	;@4F4F1
	push	ax	;@4F4F4
	call	TYPE_RESOLVE	;@4F4F5
	mov	word ptr [bp-4], ax	;@4F4F8
	cmp	word ptr [bp-4], 0	;@4F4FB
	je	@@12	;@4F4FF
	jmp	short @@14	;@4F501
@@12:	mov	es, word ptr ds:[6624h]	;@4F503
	mov	si, word ptr es:[si]	;@4F507
@@13:	or	si, si	;@4F50A
	jne	@@10	;@4F50C
	xor	ax, ax	;@4F50E
@@14:	pop	di	;@4F510
	pop	si	;@4F511
	mov	sp, bp	;@4F512
	pop	bp	;@4F514
	dec	bp	;@4F515
	ret	6	;@4F516
TYPE_OFFSET:	push	bp	;@4F519
	mov	bp, sp	;@4F51A
	dec	sp	;@4F51C
	dec	sp	;@4F51D
	push	si	;@4F51E
	push	di	;@4F51F
	mov	si, word ptr [bp+6]	;@4F520
	push	word ptr ds:[6504h]	;@4F523
	push	si	;@4F527
	mov	al, 1	;@4F528
	push	ax	;@4F52A
	call	TYPE_RESOLVE	;@4F52B
	mov	di, ax	;@4F52E
	or	di, di	;@4F530
	je	@@1	;@4F532
	mov	es, word ptr ds:[662Ch]	;@4F534
	cmp	word ptr es:[di+15h], 0	;@4F538
	jbe	@@1	;@4F53D
	mov	ax, word ptr es:[di+15h]	;@4F53F
	jmp	short @@5	;@4F543
@@1:	mov	al, byte ptr [bp+8]	;@4F545
	mov	ah, 0	;@4F548
	or	ax, ax	;@4F54A
	jne	@@2	;@4F54C
	push	word ptr ds:[6504h]	;@4F54E
	push	si	;@4F552
	mov	al, 0	;@4F553
	push	ax	;@4F555
	call	TYPE_RESOLVE	;@4F556
	or	ax, ax	;@4F559
	jne	@@2	;@4F55B
	xor	ax, ax	;@4F55D
	jmp	short @@5	;@4F55F
@@2:	mov	ax, word ptr ds:[652Bh]	;@4F561
	mov	word ptr [bp-2], ax	;@4F564
	mov	es, word ptr ds:[662Ch]	;@4F567
	mov	bx, word ptr es:[si+4]	;@4F56B
	mov	es, word ptr ds:[65B6h]	;@4F56F
	test	byte ptr es:[bx+0Ch], 1	;@4F573
	je	@@3	;@4F578
	mov	ax, word ptr ds:[6698h]	;@4F57A
	jmp	short @@4	;@4F57D
@@3:	mov	ax, word ptr ds:[6696h]	;@4F57F
@@4:	push	ax	;@4F582
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@4F583
	add	word ptr ds:[652Bh], ax	;@4F588
	mov	ax, word ptr [bp-2]	;@4F58C
	inc	ax	;@4F58F
@@5:	pop	di	;@4F590
	pop	si	;@4F591
	mov	sp, bp	;@4F592
	pop	bp	;@4F594
	retf	4	;@4F595
TYPE_SETUP:	push	bp	;@4F598
	mov	bp, sp	;@4F599
	sub	sp, 4	;@4F59B
	push	si	;@4F59E
	mov	bx, word ptr ds:[6504h]	;@4F59F
	mov	es, word ptr ds:[65B6h]	;@4F5A3
	mov	bx, word ptr es:[bx+5]	;@4F5A7
	mov	es, word ptr ds:[615Ah]	;@4F5AB
	test	word ptr es:[bx+18h], 800h	;@4F5AF
	jne	@@4	;@4F5B5
	mov	si, word ptr ds:[6504h]	;@4F5B7
@@1:	mov	es, word ptr ds:[65B6h]	;@4F5BB
	mov	bx, word ptr es:[si+5]	;@4F5BF
	mov	es, word ptr ds:[615Ah]	;@4F5C3
	cmp	word ptr es:[bx+0Ch], 0	;@4F5C7
	je	@@3	;@4F5CC
	mov	es, word ptr ds:[65B6h]	;@4F5CE
	mov	bx, word ptr es:[si+5]	;@4F5D2
	mov	es, word ptr ds:[615Ah]	;@4F5D6
	mov	bx, word ptr es:[bx+0Ch]	;@4F5DA
	mov	es, word ptr ds:[6624h]	;@4F5DE
	cmp	word ptr es:[bx], 0	;@4F5E2
	je	@@2	;@4F5E6
	mov	ax, 13Dh	;@4F5E8
	push	ax	;@4F5EB
	db	9Ah, 6Fh, 1, 20h, 0	; lcall 0x20, 0x16f	;@4F5EC
	pop	cx	;@4F5F1
	jmp	short @@3	;@4F5F2
@@2:	mov	es, word ptr ds:[65B6h]	;@4F5F4
	mov	bx, word ptr es:[si+5]	;@4F5F8
	mov	es, word ptr ds:[615Ah]	;@4F5FC
	mov	bx, word ptr es:[bx+0Ch]	;@4F600
	mov	es, word ptr ds:[6624h]	;@4F604
	mov	si, word ptr es:[bx+2]	;@4F608
	jmp	@@1	;@4F60C
@@3:	mov	bx, word ptr ds:[6504h]	;@4F60E
	mov	es, word ptr ds:[65B6h]	;@4F612
	mov	bx, word ptr es:[bx+5]	;@4F616
	mov	es, word ptr ds:[615Ah]	;@4F61A
	or	word ptr es:[bx+18h], 800h	;@4F61E
@@4:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4F624
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4F629
	mov	ax, 4	;@4F62E
	push	ax	;@4F631
	push	ss	;@4F632
	lea	ax, [bp-4]	;@4F633
	push	ax	;@4F636
	db	9Ah, 2Fh, 0, 0B0h, 3	; lcall 0x3b0, 0x2f	;@4F637
	mov	ax, word ptr [bp-4]	;@4F63C
	mov	word ptr ds:[6524h], ax	;@4F63F
	mov	byte ptr ds:[6523h], 1	;@4F642
	mov	byte ptr ds:[651Eh], 0	;@4F647
	cmp	word ptr ds:[60DEh], 4	;@4F64C
	jne	@@5	;@4F651
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4F653
	jmp	short @@6	;@4F658
@@5:	mov	ax, 0E5h	;@4F65A
	push	ax	;@4F65D
	push	ds	;@4F65E
	mov	ax, 3361h	;@4F65F
	push	ax	;@4F662
	xor	ax, ax	;@4F663
	xor	dx, dx	;@4F665
	push	ax	;@4F667
	push	dx	;@4F668
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4F669
@@6:	pop	si	;@4F66E
	mov	sp, bp	;@4F66F
	pop	bp	;@4F671
	retf	;@4F672
TYPE_INHERIT:	push	bp	;@4F673
	mov	bp, sp	;@4F674
	push	si	;@4F676
	push	di	;@4F677
	mov	si, word ptr [bp+6]	;@4F678
	push	word ptr ds:[6504h]	;@4F67B
	push	si	;@4F67F
	mov	al, 0	;@4F680
	push	ax	;@4F682
	call	TYPE_RESOLVE	;@4F683
	mov	di, ax	;@4F686
	or	di, di	;@4F688
	jne	@@1	;@4F68A
	jmp	@@4	;@4F68C
@@1:	mov	es, word ptr ds:[662Ch]	;@4F68F
	test	word ptr es:[di+0Ah], 100h	;@4F693
	je	@@4	;@4F699
	or	word ptr es:[si+0Ah], 100h	;@4F69B
	mov	ax, word ptr es:[di+15h]	;@4F6A1
	mov	word ptr es:[si+15h], ax	;@4F6A5
	mov	bx, word ptr ds:[6504h]	;@4F6A9
	mov	es, word ptr ds:[65B6h]	;@4F6AD
	mov	bx, word ptr es:[bx+5]	;@4F6B1
	mov	es, word ptr ds:[615Ah]	;@4F6B5
	inc	word ptr es:[bx+1Ah]	;@4F6B9
	mov	es, word ptr ds:[662Ch]	;@4F6BD
	mov	bx, word ptr es:[si+4]	;@4F6C1
	mov	es, word ptr ds:[65B6h]	;@4F6C5
	and	byte ptr es:[bx+0Ch], 0BFh	;@4F6C9
	mov	es, word ptr ds:[662Ch]	;@4F6CE
	mov	bx, word ptr es:[si+4]	;@4F6D2
	mov	es, word ptr ds:[65B6h]	;@4F6D6
	or	byte ptr es:[bx+0Ch], 1	;@4F6DA
	mov	es, word ptr ds:[662Ch]	;@4F6DF
	or	byte ptr es:[si+6], 80h	;@4F6E3
	cmp	byte ptr ds:[6523h], 0	;@4F6E8
	jne	@@2	;@4F6ED
	jmp	@@6	;@4F6EF
@@2:	mov	ax, word ptr es:[si+15h]	;@4F6F2
	cmp	ax, word ptr ds:[6524h]	;@4F6F6
	jne	@@3	;@4F6FA
	jmp	@@6	;@4F6FC
@@3:	mov	ax, 13Eh	;@4F6FF
	push	ax	;@4F702
	push	si	;@4F703
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@4F704
	push	dx	;@4F709
	push	ax	;@4F70A
	xor	ax, ax	;@4F70B
	xor	dx, dx	;@4F70D
	push	ax	;@4F70F
	push	dx	;@4F710
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4F711
	jmp	@@6	;@4F716
@@4:	cmp	byte ptr ds:[6523h], 0	;@4F719
	je	@@5	;@4F71E
	mov	es, word ptr ds:[662Ch]	;@4F720
	or	word ptr es:[si+0Ah], 100h	;@4F724
	mov	ax, word ptr ds:[6524h]	;@4F72A
	mov	word ptr es:[si+15h], ax	;@4F72D
	mov	bx, word ptr ds:[6504h]	;@4F731
	mov	es, word ptr ds:[65B6h]	;@4F735
	mov	bx, word ptr es:[bx+5]	;@4F739
	mov	es, word ptr ds:[615Ah]	;@4F73D
	inc	word ptr es:[bx+1Ah]	;@4F741
	mov	es, word ptr ds:[662Ch]	;@4F745
	mov	bx, word ptr es:[si+4]	;@4F749
	mov	es, word ptr ds:[65B6h]	;@4F74D
	and	byte ptr es:[bx+0Ch], 0BFh	;@4F751
	mov	es, word ptr ds:[662Ch]	;@4F756
	mov	bx, word ptr es:[si+4]	;@4F75A
	mov	es, word ptr ds:[65B6h]	;@4F75E
	or	byte ptr es:[bx+0Ch], 1	;@4F762
	mov	es, word ptr ds:[662Ch]	;@4F767
	or	byte ptr es:[si+6], 80h	;@4F76B
	or	di, di	;@4F770
	je	@@6	;@4F772
	cmp	word ptr es:[di+15h], 0	;@4F774
	je	@@6	;@4F779
	mov	ax, 13Fh	;@4F77B
	push	ax	;@4F77E
	push	si	;@4F77F
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@4F780
	push	dx	;@4F785
	push	ax	;@4F786
	xor	ax, ax	;@4F787
	xor	dx, dx	;@4F789
	push	ax	;@4F78B
	push	dx	;@4F78C
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4F78D
	jmp	short @@6	;@4F792
@@5:	mov	al, byte ptr ds:[651Eh]	;@4F794
	push	ax	;@4F797
	push	si	;@4F798
	push	cs	;@4F799
	call	TYPE_OFFSET	;@4F79A
	mov	es, word ptr ds:[662Ch]	;@4F79D
	mov	word ptr es:[si+15h], ax	;@4F7A1
@@6:	pop	di	;@4F7A5
	pop	si	;@4F7A6
	pop	bp	;@4F7A7
	retf	2	;@4F7A8
TYPE_DEFINE:	push	bp	;@4F7AB
	mov	bp, sp	;@4F7AC
	sub	sp, 6	;@4F7AE
	push	si	;@4F7B1
	push	di	;@4F7B2
	cmp	word ptr ds:[6518h], 6Bh	;@4F7B3
	je	@@1	;@4F7B8
	cmp	word ptr ds:[6518h], 82h	;@4F7BA
	je	@@1	;@4F7C0
	mov	ax, 8Dh	;@4F7C2
	push	ax	;@4F7C5
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4F7C6
@@1:	cmp	byte ptr ds:[651Eh], 0	;@4F7CB
	je	@@3	;@4F7D0
	cmp	word ptr ds:[6516h], 3	;@4F7D2
	je	@@2	;@4F7D7
	cmp	byte ptr ds:[6520h], 0	;@4F7D9
	je	@@3	;@4F7DE
@@2:	mov	ax, 102h	;@4F7E0
	push	ax	;@4F7E3
	push	ds	;@4F7E4
	mov	ax, 334Dh	;@4F7E5
	push	ax	;@4F7E8
	xor	ax, ax	;@4F7E9
	xor	dx, dx	;@4F7EB
	push	ax	;@4F7ED
	push	dx	;@4F7EE
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4F7EF
@@3:	cmp	word ptr ds:[60DEh], 0Bh	;@4F7F4
	jne	@@4	;@4F7F9
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@4F7FB
	cmp	word ptr ds:[847Ch], 3	;@4F800
	jne	@@4	;@4F805
	push	cs	;@4F807
	call	TYPE_SETUP	;@4F808
@@4:	call	TYPE_COMMIT	;@4F80B
	push	word ptr ds:[6512h]	;@4F80E
	push	word ptr ds:[6504h]	;@4F812
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@4F816
	mov	si, ax	;@4F81B
	or	si, si	;@4F81D
	je	@@5	;@4F81F
	mov	es, word ptr ds:[7AC0h]	;@4F821
	mov	al, byte ptr es:[si+4]	;@4F825
	mov	ah, 0	;@4F829
	and	ax, 3	;@4F82B
	cmp	ax, 3	;@4F82E
	jne	@@5	;@4F831
	mov	di, word ptr es:[si+6]	;@4F833
	jmp	short @@7	;@4F837
@@5:	or	si, si	;@4F839
	je	@@6	;@4F83B
	mov	ax, 0ADh	;@4F83D
	push	ax	;@4F840
	push	word ptr ds:[6512h]	;@4F841
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@4F845
@@6:	xor	si, si	;@4F84A
	xor	di, di	;@4F84C
@@7:	mov	word ptr [bp-4], 0	;@4F84E
	or	di, di	;@4F853
	db	74h, 4Ch	; je @@11	;@4F855
	mov	es, word ptr ds:[662Ch]	;@4F857
	cmp	word ptr es:[di+0Fh], 2	;@4F85B
	db	74h, 6	; je @@8	;@4F860
	db	26h, 81h, 4Dh, 0Ah, 1, 0	; or word ptr es:[di+0Ah], 1	;@4F862
@@8:	db	89h, 7Eh, 0FCh	; mov word ptr [bp-4], di	;@4F868
	mov	es, word ptr ds:[662Ch]	;@4F86B
	mov	ax, word ptr ds:[651Ah]	;@4F86F
	mov	word ptr es:[4], ax	;@4F872
	jmp	short @@10	;@4F876
@@9:	mov	bx, word ptr [bp-4]	;@4F878
	mov	es, word ptr ds:[662Ch]	;@4F87B
	mov	ax, word ptr es:[bx+13h]	;@4F87F
	mov	word ptr [bp-4], ax	;@4F883
@@10:	mov	bx, word ptr [bp-4]	;@4F886
	mov	es, word ptr ds:[662Ch]	;@4F889
	push	word ptr es:[bx+4]	;@4F88D
	push	word ptr ds:[651Ah]	;@4F891
	xor	ax, ax	;@4F895
	push	ax	;@4F897
	db	9Ah, 20h, 0, 10h, 2	; lcall 0x210, 0x20	;@4F898
	mov	ah, 0	;@4F89D
	or	ax, ax	;@4F89F
	je	@@9	;@4F8A1
@@11:	cmp	word ptr [bp-4], 0	;@4F8A3
	je	@@13	;@4F8A7
	mov	bx, word ptr [bp-4]	;@4F8A9
	mov	es, word ptr ds:[662Ch]	;@4F8AC
	cmp	word ptr es:[bx+0Fh], 2	;@4F8B0
	jne	@@12	;@4F8B5
	mov	bx, word ptr ds:[651Ah]	;@4F8B7
	mov	es, word ptr ds:[65B6h]	;@4F8BB
	cmp	word ptr es:[bx+7], 0	;@4F8BF
	je	@@13	;@4F8C4
@@12:	mov	ax, 0ADh	;@4F8C6
	push	ax	;@4F8C9
	push	word ptr [bp-4]	;@4F8CA
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@4F8CD
	push	dx	;@4F8D2
	push	ax	;@4F8D3
	xor	ax, ax	;@4F8D4
	xor	dx, dx	;@4F8D6
	push	ax	;@4F8D8
	push	dx	;@4F8D9
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4F8DA
	xor	ax, ax	;@4F8DF
	db	0E9h, 0D5h, 1	; jmp @@28	;@4F8E1
@@13:	push	word ptr ds:[6512h]	;@4F8E4
	mov	ax, 6	;@4F8E8
	push	ax	;@4F8EB
	db	9Ah, 0B6h, 0, 28h, 3	; lcall 0x328, 0xb6	;@4F8EC
	mov	word ptr [bp-2], ax	;@4F8F1
	mov	bx, word ptr [bp-2]	;@4F8F4
	mov	es, word ptr ds:[662Ch]	;@4F8F7
	mov	ax, word ptr ds:[6516h]	;@4F8FB
	mov	word ptr es:[bx+0Fh], ax	;@4F8FE
	or	byte ptr es:[bx+6], 10h	;@4F902
	mov	ax, word ptr ds:[6506h]	;@4F907
	mov	word ptr es:[bx], ax	;@4F90A
	push	word ptr ds:[6516h]	;@4F90D
	push	word ptr ds:[651Ah]	;@4F911
	push	ss	;@4F915
	lea	ax, [bp-2]	;@4F916
	push	ax	;@4F919
	push	di	;@4F91A
	push	word ptr ds:[6518h]	;@4F91B
	push	ss	;@4F91F
	lea	ax, [bp-5]	;@4F920
	push	ax	;@4F923
	db	9Ah, 39h, 0, 0C0h, 1	; lcall 0x1c0, 0x39	;@4F924
	mov	bx, word ptr [bp-2]	;@4F929
	mov	es, word ptr ds:[662Ch]	;@4F92C
	mov	al, byte ptr es:[bx+0Ch]	;@4F930
	and	al, 0E3h	;@4F934
	mov	dl, byte ptr ds:[6510h]	;@4F936
	and	dl, 7	;@4F93A
	shl	dl, 1	;@4F93D
	shl	dl, 1	;@4F93F
	or	al, dl	;@4F941
	mov	byte ptr es:[bx+0Ch], al	;@4F943
	or	di, di	;@4F947
	db	74h, 0Dh	; je @@14	;@4F949
	cmp	word ptr ds:[6516h], 2	;@4F94B
	db	74h, 6	; je @@14	;@4F950
	db	26h, 81h, 4Fh, 0Ah, 1, 0	; or word ptr es:[bx+0Ah], 1	;@4F952
@@14:	db	83h, 3Eh, 16h, 65h, 3	; cmp word ptr ds:[6516h], 3	;@4F958
	db	75h, 0Dh	; jne @@15	;@4F95D
	mov	bx, word ptr [bp-2]	;@4F95F
	mov	es, word ptr ds:[662Ch]	;@4F962
	db	26h, 81h, 4Fh, 0Ah, 10h, 0	; or word ptr es:[bx+0Ah], 10h	;@4F966
@@15:	db	80h, 3Eh, 20h, 65h, 0	; cmp byte ptr ds:[6520h], 0	;@4F96C
	db	74h, 0Dh	; je @@16	;@4F971
	mov	bx, word ptr [bp-2]	;@4F973
	mov	es, word ptr ds:[662Ch]	;@4F976
	db	26h, 81h, 4Fh, 0Ah, 40h, 0	; or word ptr es:[bx+0Ah], 40h	;@4F97A
@@16:	db	80h, 3Eh, 2Fh, 65h, 0	; cmp byte ptr ds:[652Fh], 0	;@4F980
	je	@@17	;@4F985
	mov	bx, word ptr ds:[651Ah]	;@4F987
	mov	es, word ptr ds:[65B6h]	;@4F98B
	or	byte ptr es:[bx+0Ch], 80h	;@4F98F
@@17:	mov	bx, word ptr ds:[6504h]	;@4F994
	mov	es, word ptr ds:[65B6h]	;@4F998
	mov	bx, word ptr es:[bx+5]	;@4F99C
	mov	es, word ptr ds:[615Ah]	;@4F9A0
	test	word ptr es:[bx+18h], 800h	;@4F9A4
	je	@@18	;@4F9AA
	push	word ptr [bp-2]	;@4F9AC
	push	cs	;@4F9AF
	call	TYPE_INHERIT	;@4F9B0
	jmp	short @@19	;@4F9B3
@@18:	mov	al, byte ptr ds:[651Eh]	;@4F9B5
	push	ax	;@4F9B8
	push	word ptr [bp-2]	;@4F9B9
	push	cs	;@4F9BC
	call	TYPE_OFFSET	;@4F9BD
	mov	bx, word ptr [bp-2]	;@4F9C0
	mov	es, word ptr ds:[662Ch]	;@4F9C3
	mov	word ptr es:[bx+15h], ax	;@4F9C7
@@19:	mov	bx, word ptr [bp-2]	;@4F9CB
	mov	es, word ptr ds:[662Ch]	;@4F9CE
	mov	word ptr es:[bx+11h], 1	;@4F9D2
	mov	bx, word ptr ds:[651Ah]	;@4F9D8
	mov	es, word ptr ds:[65B6h]	;@4F9DC
	cmp	byte ptr es:[bx+0Bh], 2	;@4F9E0
	jne	@@20	;@4F9E5
	mov	bx, word ptr [bp-2]	;@4F9E7
	mov	es, word ptr ds:[662Ch]	;@4F9EA
	cmp	word ptr es:[bx+15h], 0	;@4F9EE
	je	@@20	;@4F9F3
	mov	ax, 31h	;@4F9F5
	push	ax	;@4F9F8
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4F9F9
@@20:	or	si, si	;@4F9FE
	jne	@@21	;@4FA00
	push	word ptr ds:[6512h]	;@4FA02
	mov	ax, 3	;@4FA06
	push	ax	;@4FA09
	db	9Ah, 8Eh, 0, 28h, 3	; lcall 0x328, 0x8e	;@4FA0A
	mov	si, ax	;@4FA0F
@@21:	cmp	byte ptr [bp-5], 0	;@4FA11
	jne	@@22	;@4FA15
	or	di, di	;@4FA17
	jne	@@23	;@4FA19
@@22:	mov	es, word ptr ds:[7AC0h]	;@4FA1B
	mov	ax, word ptr es:[si+6]	;@4FA1F
	mov	bx, word ptr [bp-2]	;@4FA23
	mov	es, word ptr ds:[662Ch]	;@4FA26
	mov	word ptr es:[bx+13h], ax	;@4FA2A
	mov	es, word ptr ds:[7AC0h]	;@4FA2E
	mov	ax, word ptr [bp-2]	;@4FA32
	mov	word ptr es:[si+6], ax	;@4FA35
@@23:	cmp	word ptr ds:[60DEh], 0Bh	;@4FA39
	db	75h, 76h	; jne @@27	;@4FA3E
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4FA40
	cmp	word ptr ds:[60DEh], 32h	;@4FA45
	db	75h, 5Ch	; jne @@26	;@4FA4A
	mov	ax, word ptr ds:[65A7h]	;@4FA4C
	or	ax, word ptr ds:[65A9h]	;@4FA4F
	db	75h, 53h	; jne @@26	;@4FA53
	mov	bx, word ptr [bp-2]	;@4FA55
	mov	es, word ptr ds:[662Ch]	;@4FA58
	cmp	word ptr es:[bx+15h], 0	;@4FA5C
	jne	@@24	;@4FA61
	mov	ax, 118h	;@4FA63
	push	ax	;@4FA66
	push	word ptr [bp-2]	;@4FA67
	db	9Ah, 39h, 0, 0C8h, 2	; lcall 0x2c8, 0x39	;@4FA6A
	push	dx	;@4FA6F
	push	ax	;@4FA70
	xor	ax, ax	;@4FA71
	xor	dx, dx	;@4FA73
	push	ax	;@4FA75
	push	dx	;@4FA76
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4FA77
	db	0EBh, 23h	; jmp short @@25	;@4FA7C
@@24:	mov	bx, word ptr [bp-2]	;@4FA7E
	mov	es, word ptr ds:[662Ch]	;@4FA81
	db	26h, 81h, 4Fh, 0Ah, 20h, 0	; or word ptr es:[bx+0Ah], 20h	;@4FA85
	db	8Bh, 1Eh, 4, 65h	; mov bx, word ptr ds:[6504h]	;@4FA8B
	mov	es, word ptr ds:[65B6h]	;@4FA8F
	mov	bx, word ptr es:[bx+5]	;@4FA93
	mov	es, word ptr ds:[615Ah]	;@4FA97
	or	word ptr es:[bx+18h], 80h	;@4FA9B
@@25:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4FAA1
	jmp	short @@27	;@4FAA6
@@26:	mov	ax, 119h	;@4FAA8
	push	ax	;@4FAAB
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4FAAC
	db	9Ah, 25h, 0, 88h, 2	; lcall 0x288, 0x25	;@4FAB1
@@27:	mov	ax, word ptr [bp-2]	;@4FAB6
@@28:	pop	di	;@4FAB9
	pop	si	;@4FABA
	mov	sp, bp	;@4FABB
	pop	bp	;@4FABD
	retf	;@4FABE
TYPE_VIRTUAL:	push	bp	;@4FABF
	mov	bp, sp	;@4FAC0
	sub	sp, 4	;@4FAC2
	push	si	;@4FAC5
	push	di	;@4FAC6
	cmp	word ptr ds:[60DCh], 0	;@4FAC7
	jle	@@1	;@4FACC
	mov	ax, 13Ah	;@4FACE
	push	ax	;@4FAD1
	push	ds	;@4FAD2
	mov	ax, 337Bh	;@4FAD3
	push	ax	;@4FAD6
	xor	ax, ax	;@4FAD7
	xor	dx, dx	;@4FAD9
	push	ax	;@4FADB
	push	dx	;@4FADC
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4FADD
@@1:	mov	bx, word ptr ds:[6504h]	;@4FAE2
	mov	es, word ptr ds:[65B6h]	;@4FAE6
	mov	bx, word ptr es:[bx+5]	;@4FAEA
	mov	es, word ptr ds:[615Ah]	;@4FAEE
	test	word ptr es:[bx+18h], 108h	;@4FAF2
	je	@@2	;@4FAF8
	cmp	byte ptr ds:[6527h], 8	;@4FAFA
	jne	@@3	;@4FAFF
@@2:	cmp	byte ptr ds:[6527h], 9	;@4FB01
	je	@@3	;@4FB06
	mov	es, word ptr ds:[65B6h]	;@4FB08
	mov	bx, word ptr ds:[651Ah]	;@4FB0C
	cmp	word ptr es:[bx], 11h	;@4FB10
	jne	@@4	;@4FB14
	test	byte ptr es:[bx+2], 40h	;@4FB16
	je	@@4	;@4FB1B
@@3:	mov	ax, 1	;@4FB1D
	jmp	short @@5	;@4FB20
@@4:	xor	ax, ax	;@4FB22
@@5:	mov	byte ptr [bp-3], al	;@4FB24
	push	word ptr ds:[6512h]	;@4FB27
	mov	ax, 2	;@4FB2B
	push	ax	;@4FB2E
	db	9Ah, 8Eh, 0, 28h, 3	; lcall 0x328, 0x8e	;@4FB2F
	mov	di, ax	;@4FB34
	push	word ptr ds:[6512h]	;@4FB36
	mov	ax, 5	;@4FB3A
	push	ax	;@4FB3D
	db	9Ah, 0B6h, 0, 28h, 3	; lcall 0x328, 0xb6	;@4FB3E
	mov	si, ax	;@4FB43
	mov	es, word ptr ds:[7AC0h]	;@4FB45
	mov	word ptr es:[di+6], ax	;@4FB49
	mov	es, word ptr ds:[662Ch]	;@4FB4D
	mov	ax, word ptr ds:[651Ah]	;@4FB51
	mov	word ptr es:[si+4], ax	;@4FB54
	mov	ax, word ptr ds:[6506h]	;@4FB58
	mov	word ptr es:[si], ax	;@4FB5B
	mov	al, byte ptr es:[si+7]	;@4FB5E
	and	al, 7	;@4FB62
	or	al, 10h	;@4FB64
	mov	byte ptr es:[si+7], al	;@4FB66
	cmp	byte ptr [bp-3], 0	;@4FB6A
	je	@@6	;@4FB6E
	mov	al, 80h	;@4FB70
	jmp	short @@7	;@4FB72
@@6:	mov	al, 0	;@4FB74
@@7:	mov	dl, 12h	;@4FB76
	or	dl, al	;@4FB78
	mov	es, word ptr ds:[662Ch]	;@4FB7A
	or	byte ptr es:[si+6], dl	;@4FB7E
	mov	word ptr es:[si+8], 0	;@4FB82
	push	si	;@4FB88
	db	9Ah, 66h, 0, 28h, 3	; lcall 0x328, 0x66	;@4FB89
	mov	word ptr [bp-2], ax	;@4FB8E
	push	word ptr [bp-2]	;@4FB91
	cmp	byte ptr [bp-3], 0	;@4FB94
	je	@@8	;@4FB98
	mov	ax, 10h	;@4FB9A
	jmp	short @@9	;@4FB9D
@@8:	mov	ax, 4	;@4FB9F
@@9:	push	ax	;@4FBA2
	db	9Ah, 84h, 0, 28h, 3	; lcall 0x328, 0x84	;@4FBA3
	cmp	byte ptr ds:[652Fh], 0	;@4FBA8
	je	@@10	;@4FBAD
	push	word ptr [bp-2]	;@4FBAF
	mov	ax, 200h	;@4FBB2
	push	ax	;@4FBB5
	db	9Ah, 84h, 0, 28h, 3	; lcall 0x328, 0x84	;@4FBB6
@@10:	pop	di	;@4FBBB
	pop	si	;@4FBBC
	mov	sp, bp	;@4FBBD
	pop	bp	;@4FBBF
	retf	;@4FBC0
TYPE_RELINK:	push	bp	;@4FBC1
	mov	bp, sp	;@4FBC2
	dec	sp	;@4FBC4
	dec	sp	;@4FBC5
	push	si	;@4FBC6
	push	di	;@4FBC7
	push	word ptr ds:[651Ah]	;@4FBC8
	db	9Ah, 2Fh, 0, 10h, 2	; lcall 0x210, 0x2f	;@4FBCC
	or	ax, dx	;@4FBD1
	jne	@@1	;@4FBD3
	mov	ax, 10Ah	;@4FBD5
	push	ax	;@4FBD8
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4FBD9
@@1:	mov	ax, word ptr ds:[6424h]	;@4FBDE
	mov	word ptr ds:[6512h], ax	;@4FBE1
	db	9Ah, 2Ah, 0, 0C8h, 3	; lcall 0x3c8, 0x2a	;@4FBE4
	push	word ptr ds:[6512h]	;@4FBE9
	push	word ptr ds:[6504h]	;@4FBED
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@4FBF1
	mov	si, ax	;@4FBF6
	mov	es, word ptr ds:[7AC0h]	;@4FBF8
	or	byte ptr es:[si+4], 0A0h	;@4FBFC
	mov	ax, word ptr es:[si+6]	;@4FC01
	mov	word ptr [bp-2], ax	;@4FC05
	mov	bx, word ptr ds:[651Ah]	;@4FC08
	mov	es, word ptr ds:[65B6h]	;@4FC0C
	mov	bx, word ptr es:[bx+5]	;@4FC10
	mov	es, word ptr ds:[615Ah]	;@4FC14
	mov	si, word ptr es:[bx+2]	;@4FC18
	jmp	short @@5	;@4FC1C
@@2:	mov	es, word ptr ds:[7AC0h]	;@4FC1E
	test	byte ptr es:[si+4], 3	;@4FC22
	jne	@@3	;@4FC27
	push	si	;@4FC29
	push	word ptr [bp-2]	;@4FC2A
	mov	bx, word ptr ds:[6504h]	;@4FC2D
	mov	es, word ptr ds:[65B6h]	;@4FC31
	mov	bx, word ptr es:[bx+5]	;@4FC35
	mov	es, word ptr ds:[615Ah]	;@4FC39
	push	word ptr es:[bx+2]	;@4FC3D
	push	word ptr ds:[6510h]	;@4FC41
	db	9Ah, 75h, 0, 38h, 2	; lcall 0x238, 0x75	;@4FC45
	mov	di, ax	;@4FC4A
	mov	bx, word ptr ds:[6504h]	;@4FC4C
	mov	es, word ptr ds:[65B6h]	;@4FC50
	mov	bx, word ptr es:[bx+5]	;@4FC54
	mov	es, word ptr ds:[615Ah]	;@4FC58
	mov	word ptr es:[bx+2], di	;@4FC5C
	mov	es, word ptr ds:[7AC0h]	;@4FC60
	push	word ptr es:[di+2]	;@4FC64
	push	word ptr ds:[6504h]	;@4FC68
	push	di	;@4FC6C
	db	9Ah, 0A2h, 0, 28h, 3	; lcall 0x328, 0xa2	;@4FC6D
	mov	es, word ptr ds:[7AC0h]	;@4FC72
	mov	ax, word ptr ds:[6504h]	;@4FC76
	mov	word ptr es:[di+0Ah], ax	;@4FC79
	or	byte ptr es:[di+4], 20h	;@4FC7D
	jmp	short @@4	;@4FC82
@@3:	mov	ax, 112h	;@4FC84
	push	ax	;@4FC87
	mov	es, word ptr ds:[7AC0h]	;@4FC88
	push	word ptr es:[si+2]	;@4FC8C
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@4FC90
@@4:	mov	es, word ptr ds:[7AC0h]	;@4FC95
	mov	si, word ptr es:[si]	;@4FC99
@@5:	or	si, si	;@4FC9C
	je	@@6	;@4FC9E
	jmp	@@2	;@4FCA0
@@6:	pop	di	;@4FCA3
	pop	si	;@4FCA4
	mov	sp, bp	;@4FCA5
	pop	bp	;@4FCA7
	retf	;@4FCA8
TYPE_BASE:	push	bp	;@4FCA9
	mov	bp, sp	;@4FCAA
	push	si	;@4FCAC
	xor	si, si	;@4FCAD
	cmp	word ptr ds:[650Eh], 68h	;@4FCAF
	jne	@@1	;@4FCB4
	mov	ax, 2	;@4FCB6
	jmp	short @@2	;@4FCB9
@@1:	xor	ax, ax	;@4FCBB
@@2:	mov	word ptr ds:[6510h], ax	;@4FCBD
	mov	word ptr ds:[652Bh], 0	;@4FCC0
	mov	word ptr ds:[652Dh], 0	;@4FCC6
	cmp	word ptr ds:[60DEh], 21h	;@4FCCC
	jne	@@4	;@4FCD1
	cmp	word ptr ds:[650Eh], 43h	;@4FCD3
	jne	@@3	;@4FCD8
	mov	ax, 0F8h	;@4FCDA
	push	ax	;@4FCDD
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4FCDE
@@3:	call	LIST_PARSE	;@4FCE3
	mov	si, ax	;@4FCE6
	cmp	word ptr ds:[60DEh], 5	;@4FCE8
	je	@@4	;@4FCED
	mov	ax, 0C3h	;@4FCEF
	push	ax	;@4FCF2
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4FCF3
@@4:	push	si	;@4FCF8
	call	LIST_FINISH	;@4FCF9
	push	word ptr ds:[6504h]	;@4FCFC
	xor	ax, ax	;@4FD00
	push	ax	;@4FD02
	mov	al, 1	;@4FD03
	push	ax	;@4FD05
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@4FD06
	mov	bx, word ptr ds:[6504h]	;@4FD0B
	mov	es, word ptr ds:[65B6h]	;@4FD0F
	mov	bx, word ptr es:[bx+5]	;@4FD13
	mov	es, word ptr ds:[615Ah]	;@4FD17
	mov	word ptr es:[bx+14h], ax	;@4FD1B
	pop	si	;@4FD1F
	pop	bp	;@4FD20
	retf	;@4FD21
TYPE_SCOPE:	push	bp	;@4FD22
	mov	bp, sp	;@4FD23
	cmp	word ptr ds:[650Eh], 43h	;@4FD25
	jne	@@1	;@4FD2A
	mov	ax, 111h	;@4FD2C
	push	ax	;@4FD2F
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4FD30
@@1:	cmp	word ptr ds:[60DEh], 6Fh	;@4FD35
	jne	@@2	;@4FD3A
	mov	word ptr ds:[6510h], 2	;@4FD3C
	jmp	short @@4	;@4FD42
@@2:	cmp	word ptr ds:[60DEh], 70h	;@4FD44
	jne	@@3	;@4FD49
	mov	word ptr ds:[6510h], 1	;@4FD4B
	jmp	short @@4	;@4FD51
@@3:	mov	word ptr ds:[6510h], 0	;@4FD53
@@4:	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@4FD59
	cmp	word ptr ds:[847Ch], 21h	;@4FD5E
	je	@@5	;@4FD63
	mov	ax, 0C8h	;@4FD65
	push	ax	;@4FD68
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4FD69
	jmp	short @@6	;@4FD6E
@@5:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4FD70
@@6:	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4FD75
	pop	bp	;@4FD7A
	retf	;@4FD7B
TYPE_ENUM:	push	bp	;@4FD7C
	mov	bp, sp	;@4FD7D
	dec	sp	;@4FD7F
	dec	sp	;@4FD80
	push	word ptr ds:[6504h]	;@4FD81
	xor	ax, ax	;@4FD85
	push	ax	;@4FD87
	mov	al, 0	;@4FD88
	push	ax	;@4FD8A
	db	9Ah, 25h, 0, 10h, 2	; lcall 0x210, 0x25	;@4FD8B
	push	ax	;@4FD90
	mov	ax, 6526h	;@4FD91
	mov	dx, ds	;@4FD94
	mov	cx, 4	;@4FD96
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@4FD99
	db	9Ah, 20h, 0, 40h, 2	; lcall 0x240, 0x20	;@4FD9E
	mov	word ptr ds:[651Ah], ax	;@4FDA3
	cmp	word ptr ds:[6518h], 82h	;@4FDA6
	jne	@@2	;@4FDAC
	cmp	word ptr ds:[60DEh], 5	;@4FDAE
	je	@@1	;@4FDB3
	cmp	word ptr ds:[60DEh], 21h	;@4FDB5
	jne	@@2	;@4FDBA
@@1:	mov	word ptr ds:[6518h], 6Bh	;@4FDBC
@@2:	mov	word ptr ds:[6516h], 3	;@4FDC2
	mov	ax, word ptr ds:[63A8h]	;@4FDC8
	mov	word ptr ds:[6512h], ax	;@4FDCB
	push	cs	;@4FDCE
	call	TYPE_DEFINE	;@4FDCF
	mov	word ptr [bp-2], ax	;@4FDD2
	cmp	word ptr ds:[60DEh], 7	;@4FDD5
	jne	@@3	;@4FDDA
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@4FDDC
	cmp	word ptr ds:[847Ch], 5	;@4FDE1
	jne	@@3	;@4FDE6
	mov	ax, 78h	;@4FDE8
	push	ax	;@4FDEB
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4FDEC
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4FDF1
@@3:	cmp	word ptr ds:[60DEh], 5	;@4FDF6
	je	@@4	;@4FDFB
	cmp	word ptr ds:[60DEh], 21h	;@4FDFD
	jne	@@6	;@4FE02
@@4:	push	word ptr [bp-2]	;@4FE04
	db	9Ah, 25h, 0, 90h, 2	; lcall 0x290, 0x25	;@4FE07
	cmp	word ptr ds:[60DEh], 7	;@4FE0C
	jne	@@5	;@4FE11
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4FE13
@@5:	mov	al, 1	;@4FE18
	jmp	short @@8	;@4FE1A
@@6:	cmp	word ptr ds:[60DCh], 0	;@4FE1C
	jle	@@7	;@4FE21
	mov	ax, 13Ah	;@4FE23
	push	ax	;@4FE26
	push	ds	;@4FE27
	mov	ax, 3389h	;@4FE28
	push	ax	;@4FE2B
	xor	ax, ax	;@4FE2C
	xor	dx, dx	;@4FE2E
	push	ax	;@4FE30
	push	dx	;@4FE31
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4FE32
@@7:	mov	al, 0	;@4FE37
@@8:	mov	sp, bp	;@4FE39
	pop	bp	;@4FE3B
	retf	;@4FE3C
TYPE_DEFER:	push	bp	;@4FE3D
	mov	bp, sp	;@4FE3E
	push	si	;@4FE40
	push	di	;@4FE41
	cmp	word ptr ds:[652Bh], 0	;@4FE42
	jne	@@1	;@4FE47
	mov	bx, word ptr ds:[6504h]	;@4FE49
	mov	es, word ptr ds:[65B6h]	;@4FE4D
	mov	bx, word ptr es:[bx+5]	;@4FE51
	mov	es, word ptr ds:[615Ah]	;@4FE55
	test	word ptr es:[bx+18h], 0C00h	;@4FE59
	jne	@@1	;@4FE5F
	jmp	@@6	;@4FE61
@@1:	mov	bx, word ptr ds:[6504h]	;@4FE64
	mov	es, word ptr ds:[65B6h]	;@4FE68
	mov	bx, word ptr es:[bx+5]	;@4FE6C
	mov	es, word ptr ds:[615Ah]	;@4FE70
	mov	ax, word ptr ds:[652Bh]	;@4FE74
	mov	word ptr es:[bx+10h], ax	;@4FE77
	mov	bx, word ptr ds:[6504h]	;@4FE7B
	mov	es, word ptr ds:[65B6h]	;@4FE7F
	mov	bx, word ptr es:[bx+5]	;@4FE83
	mov	es, word ptr ds:[615Ah]	;@4FE87
	mov	si, word ptr es:[bx+0Ch]	;@4FE8B
	mov	es, word ptr ds:[6624h]	;@4FE8F
	mov	byte ptr es:[8], 1	;@4FE93
	jmp	short @@3	;@4FE99
@@2:	mov	es, word ptr ds:[6624h]	;@4FE9B
	mov	si, word ptr es:[si]	;@4FE9F
@@3:	mov	es, word ptr ds:[6624h]	;@4FEA2
	mov	al, byte ptr es:[si+8]	;@4FEA6
	mov	ah, 0	;@4FEAA
	or	ax, ax	;@4FEAC
	je	@@2	;@4FEAE
	or	si, si	;@4FEB0
	jne	@@6	;@4FEB2
	mov	ax, word ptr ds:[6484h]	;@4FEB4
	mov	word ptr ds:[6512h], ax	;@4FEB7
	mov	bx, word ptr ds:[6504h]	;@4FEBA
	mov	es, word ptr ds:[65B6h]	;@4FEBE
	mov	bx, word ptr es:[bx+5]	;@4FEC2
	mov	es, word ptr ds:[615Ah]	;@4FEC6
	test	word ptr es:[bx+18h], 100h	;@4FECA
	je	@@4	;@4FED0
	mov	ax, word ptr ds:[6148h]	;@4FED2
	jmp	short @@5	;@4FED5
@@4:	mov	ax, word ptr ds:[661Ah]	;@4FED7
@@5:	mov	word ptr ds:[651Ah], ax	;@4FEDA
	mov	word ptr ds:[6510h], 4	;@4FEDD
	db	9Ah, 2Ah, 0, 0C8h, 3	; lcall 0x3c8, 0x2a	;@4FEE3
	push	word ptr ds:[6512h]	;@4FEE8
	push	word ptr ds:[6504h]	;@4FEEC
	db	9Ah, 0C5h, 0, 28h, 3	; lcall 0x328, 0xc5	;@4FEF0
	mov	di, ax	;@4FEF5
	mov	es, word ptr ds:[7AC0h]	;@4FEF7
	or	byte ptr es:[di+4], 80h	;@4FEFB
@@6:	pop	di	;@4FF00
	pop	si	;@4FF01
	pop	bp	;@4FF02
	retf	;@4FF03
TYPE_APPLY:	push	bp	;@4FF04
	mov	bp, sp	;@4FF05
	cmp	word ptr ds:[6516h], 0	;@4FF07
	je	@@1	;@4FF0C
	mov	ax, 79h	;@4FF0E
	push	ax	;@4FF11
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4FF12
	jmp	short @@2	;@4FF17
@@1:	push	word ptr ds:[651Ah]	;@4FF19
	mov	ax, 6526h	;@4FF1D
	mov	dx, ds	;@4FF20
	mov	cx, 4	;@4FF22
	db	9Ah, 0C2h, 3, 0, 0	; lcall 0, 0x3c2	;@4FF25
	push	word ptr ds:[6512h]	;@4FF2A
	db	9Ah, 3Eh, 0, 0C0h, 1	; lcall 0x1c0, 0x3e	;@4FF2E
@@2:	pop	bp	;@4FF33
	retf	;@4FF34
TYPE_ARRAY:	push	bp	;@4FF35
	mov	bp, sp	;@4FF36
	push	si	;@4FF38
	push	cs	;@4FF39
	call	TYPE_FINALIZE	;@4FF3A
	mov	si, ax	;@4FF3D
	cmp	word ptr ds:[60DEh], 7	;@4FF3F
	jne	@@1	;@4FF44
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@4FF46
	cmp	word ptr ds:[847Ch], 5	;@4FF4B
	jne	@@1	;@4FF50
	mov	ax, 78h	;@4FF52
	push	ax	;@4FF55
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4FF56
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4FF5B
@@1:	cmp	word ptr ds:[60DEh], 5	;@4FF60
	jne	@@4	;@4FF65
	mov	es, word ptr ds:[662Ch]	;@4FF67
	mov	bx, word ptr es:[si+4]	;@4FF6B
	mov	es, word ptr ds:[65B6h]	;@4FF6F
	cmp	word ptr es:[bx], 12h	;@4FF73
	jne	@@4	;@4FF77
	cmp	word ptr [bp+6], 1	;@4FF79
	jbe	@@2	;@4FF7D
	mov	ax, 0FCh	;@4FF7F
	push	ax	;@4FF82
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@4FF83
@@2:	push	si	;@4FF88
	db	9Ah, 25h, 0, 90h, 2	; lcall 0x290, 0x25	;@4FF89
	push	word ptr ds:[64AEh]	;@4FF8E
	push	si	;@4FF92
	db	9Ah, 0CFh, 0, 28h, 3	; lcall 0x328, 0xcf	;@4FF93
	mov	word ptr ds:[64AEh], ax	;@4FF98
	mov	es, word ptr ds:[662Ch]	;@4FF9B
	mov	al, byte ptr es:[si+7]	;@4FF9F
	and	al, 7	;@4FFA3
	or	al, 18h	;@4FFA5
	mov	byte ptr es:[si+7], al	;@4FFA7
	cmp	word ptr ds:[60DEh], 7	;@4FFAB
	jne	@@3	;@4FFB0
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@4FFB2
@@3:	mov	al, 1	;@4FFB7
	jmp	short @@6	;@4FFB9
@@4:	cmp	word ptr ds:[60DCh], 0	;@4FFBB
	jle	@@5	;@4FFC0
	mov	ax, 13Ah	;@4FFC2
	push	ax	;@4FFC5
	push	ds	;@4FFC6
	mov	ax, 3389h	;@4FFC7
	push	ax	;@4FFCA
	xor	ax, ax	;@4FFCB
	xor	dx, dx	;@4FFCD
	push	ax	;@4FFCF
	push	dx	;@4FFD0
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@4FFD1
@@5:	mov	al, 0	;@4FFD6
@@6:	pop	si	;@4FFD8
	pop	bp	;@4FFD9
	retf	2	;@4FFDA
TYPE_RECORD:	push	bp	;@4FFDD
	mov	bp, sp	;@4FFDE
	dec	sp	;@4FFE0
	dec	sp	;@4FFE1
	push	si	;@4FFE2
	cmp	word ptr ds:[6516h], 0	;@4FFE3
	jne	@@2	;@4FFE8
	push	word ptr ds:[6512h]	;@4FFEA
	db	9Ah, 0CAh, 0, 28h, 3	; lcall 0x328, 0xca	;@4FFEE
	mov	si, ax	;@4FFF3
	or	si, si	;@4FFF5
	je	@@2	;@4FFF7
	mov	es, word ptr ds:[662Ch]	;@4FFF9
	mov	al, byte ptr es:[si+7]	;@4FFFD
	mov	ah, 0	;@50001
	sar	ax, 1	;@50003
	sar	ax, 1	;@50005
	sar	ax, 1	;@50007
	cmp	ax, 0Bh	;@50009
	jne	@@2	;@5000C
	mov	ax, word ptr es:[si+4]	;@5000E
	cmp	ax, word ptr ds:[6504h]	;@50012
	jne	@@2	;@50016
	mov	word ptr ds:[6516h], 3	;@50018
	mov	al, byte ptr ds:[6522h]	;@5001E
	mov	ah, 0	;@50021
	or	ax, ax	;@50023
	jne	@@1	;@50025
	mov	ax, 76h	;@50027
	push	ax	;@5002A
	push	word ptr ds:[6512h]	;@5002B
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@5002F
@@1:	mov	ax, word ptr ds:[63A8h]	;@50034
	mov	word ptr ds:[6512h], ax	;@50037
@@2:	push	word ptr ds:[6512h]	;@5003A
	db	9Ah, 7Ah, 0, 28h, 3	; lcall 0x328, 0x7a	;@5003E
	mov	word ptr ds:[6514h], ax	;@50043
	mov	byte ptr ds:[6520h], 0	;@50046
	cmp	word ptr ds:[651Ch], 0	;@5004B
	je	@@3	;@50050
	mov	ax, word ptr ds:[651Ch]	;@50052
	cmp	ax, word ptr ds:[6504h]	;@50055
	je	@@3	;@50059
	mov	ax, 0FDh	;@5005B
	push	ax	;@5005E
	push	word ptr ds:[6512h]	;@5005F
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@50063
@@3:	cmp	word ptr ds:[6518h], 82h	;@50068
	jne	@@5	;@5006E
	cmp	word ptr ds:[60DEh], 5	;@50070
	je	@@4	;@50075
	cmp	word ptr ds:[60DEh], 21h	;@50077
	jne	@@5	;@5007C
	cmp	word ptr ds:[6516h], 3	;@5007E
	jne	@@5	;@50083
@@4:	mov	word ptr ds:[6518h], 6Bh	;@50085
@@5:	cmp	word ptr ds:[6518h], 35h	;@5008B
	jne	@@8	;@50090
	cmp	word ptr ds:[6516h], 0	;@50092
	je	@@6	;@50097
	cmp	word ptr ds:[6514h], 6Ch	;@50099
	je	@@6	;@5009E
	cmp	word ptr ds:[6514h], 69h	;@500A0
	je	@@6	;@500A5
	mov	ax, 115h	;@500A7
	push	ax	;@500AA
	push	word ptr ds:[6512h]	;@500AB
	push	word ptr ds:[6516h]	;@500AF
	push	word ptr ds:[651Ah]	;@500B3
	push	word ptr ds:[6504h]	;@500B7
	db	9Ah, 2Fh, 0, 0C8h, 2	; lcall 0x2c8, 0x2f	;@500BB
	push	dx	;@500C0
	push	ax	;@500C1
	xor	ax, ax	;@500C2
	xor	dx, dx	;@500C4
	push	ax	;@500C6
	push	dx	;@500C7
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@500C8
	jmp	short @@7	;@500CD
@@6:	mov	byte ptr ds:[6520h], 1	;@500CF
@@7:	mov	word ptr ds:[6518h], 82h	;@500D4
@@8:	push	cs	;@500DA
	call	TYPE_DEFINE	;@500DB
	mov	word ptr [bp-2], ax	;@500DE
	cmp	word ptr ds:[60DEh], 7	;@500E1
	jne	@@9	;@500E6
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@500E8
	cmp	word ptr ds:[847Ch], 5	;@500ED
	jne	@@9	;@500F2
	mov	ax, 78h	;@500F4
	push	ax	;@500F7
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@500F8
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@500FD
@@9:	cmp	word ptr ds:[60DEh], 5	;@50102
	je	@@10	;@50107
	cmp	word ptr ds:[60DEh], 21h	;@50109
	jne	@@13	;@5010E
	cmp	word ptr ds:[6516h], 3	;@50110
	jne	@@13	;@50115
@@10:	cmp	word ptr [bp+6], 1	;@50117
	jbe	@@11	;@5011B
	mov	ax, 0FCh	;@5011D
	push	ax	;@50120
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@50121
@@11:	push	word ptr [bp-2]	;@50126
	db	9Ah, 25h, 0, 90h, 2	; lcall 0x290, 0x25	;@50129
	cmp	word ptr ds:[60DEh], 7	;@5012E
	jne	@@12	;@50133
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@50135
@@12:	mov	al, 1	;@5013A
	jmp	short @@15	;@5013C
@@13:	cmp	word ptr ds:[60DCh], 0	;@5013E
	jle	@@14	;@50143
	mov	ax, 13Ah	;@50145
	push	ax	;@50148
	push	ds	;@50149
	mov	ax, 3389h	;@5014A
	push	ax	;@5014D
	xor	ax, ax	;@5014E
	xor	dx, dx	;@50150
	push	ax	;@50152
	push	dx	;@50153
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@50154
@@14:	mov	al, 0	;@50159
@@15:	pop	si	;@5015B
	mov	sp, bp	;@5015C
	pop	bp	;@5015E
	retf	2	;@5015F
TYPE_CLASSIFY:	push	bp	;@50162
	mov	bp, sp	;@50163
	cmp	word ptr ds:[60DEh], 6Fh	;@50165
	je	@@1	;@5016A
	cmp	word ptr ds:[60DEh], 71h	;@5016C
	je	@@1	;@50171
	cmp	word ptr ds:[60DEh], 70h	;@50173
	jne	@@2	;@50178
@@1:	mov	ax, 2	;@5017A
	jmp	@@13	;@5017D
@@2:	cmp	word ptr ds:[60DEh], 31h	;@50180
	jne	@@3	;@50185
	db	9Ah, 20h, 0, 30h, 3	; lcall 0x330, 0x20	;@50187
	cmp	word ptr ds:[847Ch], 67h	;@5018C
	jne	@@3	;@50191
	push	word ptr ds:[65A7h]	;@50193
	db	9Ah, 2Ah, 0, 0B0h, 3	; lcall 0x3b0, 0x2a	;@50197
	cmp	ax, word ptr ds:[6504h]	;@5019C
	je	@@3	;@501A0
	mov	ax, 3	;@501A2
	jmp	@@13	;@501A5
@@3:	mov	word ptr ds:[6518h], 82h	;@501A8
	mov	al, 0	;@501AE
	mov	byte ptr ds:[651Eh], al	;@501B0
	mov	byte ptr ds:[651Fh], al	;@501B3
	mov	word ptr ds:[651Ah], 0	;@501B6
	mov	byte ptr ds:[6521h], 0	;@501BC
	mov	word ptr ds:[6512h], 0	;@501C1
	mov	byte ptr ds:[6520h], 0	;@501C7
	mov	ax, 6526h	;@501CC
	push	ds	;@501CF
	push	ax	;@501D0
	mov	ax, 65EAh	;@501D1
	push	ds	;@501D4
	push	ax	;@501D5
	mov	cx, 3	;@501D6
	db	9Ah, 2, 4, 0, 0	; lcall 0, 0x402	;@501D9
	mov	word ptr ds:[651Ch], 0	;@501DE
	mov	byte ptr ds:[6523h], 0	;@501E4
	push	ds	;@501E9
	mov	ax, 659Eh	;@501EA
	push	ax	;@501ED
	db	9Ah, 25h, 0, 0B0h, 3	; lcall 0x3b0, 0x25	;@501EE
	or	al, al	;@501F3
	je	@@5	;@501F5
	cmp	word ptr ds:[60DEh], 6Bh	;@501F7
	jne	@@4	;@501FC
	db	9Ah, 25h, 0, 30h, 3	; lcall 0x330, 0x25	;@501FE
	mov	word ptr ds:[6518h], 6Bh	;@50203
@@4:	mov	ax, 2	;@50209
	push	ax	;@5020C
	push	ds	;@5020D
	mov	ax, 6518h	;@5020E
	push	ax	;@50211
	push	ds	;@50212
	mov	ax, 651Fh	;@50213
	push	ax	;@50216
	push	ds	;@50217
	mov	ax, 651Eh	;@50218
	push	ax	;@5021B
	push	ds	;@5021C
	mov	ax, 651Ah	;@5021D
	push	ax	;@50220
	push	ds	;@50221
	mov	ax, 6526h	;@50222
	push	ax	;@50225
	push	ds	;@50226
	mov	ax, 6521h	;@50227
	push	ax	;@5022A
	db	9Ah, 34h, 0, 40h, 2	; lcall 0x240, 0x34	;@5022B
	cmp	word ptr ds:[6518h], 82h	;@50230
	je	@@5	;@50236
	cmp	word ptr ds:[6518h], 35h	;@50238
	je	@@5	;@5023D
	cmp	word ptr ds:[6518h], 6Bh	;@5023F
	je	@@5	;@50244
	cmp	word ptr ds:[6518h], 37h	;@50246
	je	@@5	;@5024B
	mov	ax, 82h	;@5024D
	push	ax	;@50250
	mov	bx, word ptr ds:[6518h]	;@50251
	shl	bx, 1	;@50255
	push	word ptr [bx+639Eh]	;@50257
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@5025B
	mov	word ptr ds:[6518h], 82h	;@50260
@@5:	mov	ax, word ptr ds:[651Ah]	;@50266
	cmp	ax, word ptr ds:[6504h]	;@50269
	jne	@@6	;@5026D
	cmp	word ptr ds:[60DEh], 1	;@5026F
	jne	@@6	;@50274
	push	cs	;@50276
	call	BCC_RF_8000_83B0	;@50277
	or	al, al	;@5027A
	je	@@6	;@5027C
	mov	ax, 6	;@5027E
	jmp	@@13	;@50281
@@6:	mov	bx, word ptr ds:[60DEh]	;@50284
	shl	bx, 1	;@50288
	test	word ptr [bx+7D3h], 10h	;@5028A
	jne	@@7	;@50290
	cmp	word ptr ds:[60DEh], 21h	;@50292
	je	@@7	;@50297
	cmp	word ptr ds:[60DEh], 2Bh	;@50299
	jne	@@8	;@5029E
@@7:	mov	ax, 1	;@502A0
	jmp	@@13	;@502A3
@@8:	cmp	byte ptr ds:[651Fh], 0	;@502A6
	je	@@9	;@502AB
	mov	ax, 5	;@502AD
	jmp	short @@13	;@502B0
@@9:	cmp	word ptr ds:[651Ah], 0	;@502B2
	je	@@10	;@502B7
	mov	es, word ptr ds:[65B6h]	;@502B9
	mov	bx, word ptr ds:[651Ah]	;@502BD
	cmp	word ptr es:[bx], 14h	;@502C1
	jne	@@10	;@502C5
	mov	bx, word ptr es:[bx+5]	;@502C7
	mov	es, word ptr ds:[615Ah]	;@502CB
	mov	bx, word ptr es:[bx+6]	;@502CF
	mov	es, word ptr ds:[662Ch]	;@502D3
	cmp	word ptr es:[bx+2], 0	;@502D7
	jne	@@10	;@502DC
	mov	ax, 4	;@502DE
	jmp	short @@13	;@502E1
@@10:	mov	es, word ptr ds:[65B6h]	;@502E3
	mov	bx, word ptr ds:[651Ah]	;@502E7
	cmp	word ptr es:[bx], 15h	;@502EB
	je	@@12	;@502EF
	mov	bx, word ptr es:[bx]	;@502F1
	mov	al, byte ptr [bx+9EAh]	;@502F4
	mov	ah, 0	;@502F8
	test	ax, 40h	;@502FA
	je	@@11	;@502FD
	mov	bx, word ptr ds:[651Ah]	;@502FF
	mov	bx, word ptr es:[bx+5]	;@50303
	mov	es, word ptr ds:[615Ah]	;@50307
	mov	bx, word ptr es:[bx+6]	;@5030B
	mov	es, word ptr ds:[662Ch]	;@5030F
	cmp	word ptr es:[bx+2], 0	;@50313
	jne	@@12	;@50318
@@11:	mov	ax, 0B3h	;@5031A
	push	ax	;@5031D
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@5031E
@@12:	xor	ax, ax	;@50323
@@13:	pop	bp	;@50325
	retf	;@50326
TYPE_DISPATCH:	push	bp	;@50327
	mov	bp, sp	;@50328
	sub	sp, 4	;@5032A
	push	si	;@5032D
	mov	si, word ptr ds:[651Ah]	;@5032E
	mov	byte ptr ds:[6522h], 0	;@50332
	mov	word ptr ds:[651Ch], 0	;@50337
	or	si, si	;@5033D
	jne	@@3	;@5033F
	cmp	word ptr ds:[60DEh], 2Bh	;@50341
	jne	@@1	;@50346
	mov	ax, word ptr ds:[64BAh]	;@50348
	jmp	short @@2	;@5034B
@@1:	mov	ax, word ptr ds:[60E4h]	;@5034D
@@2:	mov	word ptr ds:[651Ah], ax	;@50350
	mov	byte ptr ds:[6522h], 1	;@50353
	jmp	short @@4	;@50358
@@3:	cmp	word ptr ds:[60DEh], 2Bh	;@5035A
	jne	@@4	;@5035F
	mov	ax, 7Eh	;@50361
	push	ax	;@50364
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@50365
@@4:	push	word ptr ds:[651Ah]	;@5036A
	mov	ax, 2	;@5036E
	push	ax	;@50371
	push	ds	;@50372
	mov	ax, 651Ah	;@50373
	push	ax	;@50376
	push	ds	;@50377
	mov	ax, 6512h	;@50378
	push	ax	;@5037B
	push	ds	;@5037C
	mov	ax, 6516h	;@5037D
	push	ax	;@50380
	push	ds	;@50381
	mov	ax, 651Ch	;@50382
	push	ax	;@50385
	push	ds	;@50386
	mov	ax, 6526h	;@50387
	push	ax	;@5038A
	push	ss	;@5038B
	lea	ax, [bp-4]	;@5038C
	push	ax	;@5038F
	db	9Ah, 3Eh, 0, 40h, 2	; lcall 0x240, 0x3e	;@50390
	cmp	word ptr ds:[6512h], 0	;@50395
	jne	@@7	;@5039A
	cmp	word ptr ds:[60DEh], 21h	;@5039C
	jne	@@6	;@503A1
@@5:	mov	ax, 2	;@503A3
	jmp	@@20	;@503A6
@@6:	mov	ax, 0D4h	;@503A9
	push	ax	;@503AC
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@503AD
	mov	bx, word ptr ds:[659Eh]	;@503B2
	shl	bx, 1	;@503B6
	mov	ax, word ptr [bx+639Eh]	;@503B8
	mov	word ptr ds:[6512h], ax	;@503BC
	jmp	short @@9	;@503BF
@@7:	cmp	byte ptr ds:[6522h], 0	;@503C1
	je	@@9	;@503C6
	mov	es, word ptr ds:[65B6h]	;@503C8
	mov	bx, word ptr ds:[651Ah]	;@503CC
	cmp	word ptr es:[bx], 12h	;@503D0
	je	@@9	;@503D4
	mov	al, byte ptr ds:[651Fh]	;@503D6
	mov	ah, 0	;@503D9
	or	ax, ax	;@503DB
	jne	@@9	;@503DD
	mov	bx, word ptr es:[bx]	;@503DF
	test	byte ptr [bx+9EAh], 14h	;@503E2
	je	@@8	;@503E7
	mov	bx, word ptr ds:[651Ah]	;@503E9
	mov	bx, word ptr es:[bx+7]	;@503ED
	cmp	word ptr es:[bx], 12h	;@503F1
	je	@@9	;@503F5
@@8:	cmp	word ptr ds:[6518h], 82h	;@503F7
	jne	@@9	;@503FD
	mov	ax, 0F7h	;@503FF
	push	ax	;@50402
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@50403
@@9:	cmp	word ptr ds:[6518h], 37h	;@50408
	jne	@@10	;@5040D
	mov	ax, 4	;@5040F
	jmp	@@20	;@50412
@@10:	cmp	byte ptr ds:[651Fh], 0	;@50415
	je	@@11	;@5041A
	mov	ax, 5	;@5041C
	jmp	@@20	;@5041F
@@11:	mov	es, word ptr ds:[65B6h]	;@50422
	mov	bx, word ptr ds:[651Ah]	;@50426
	cmp	word ptr es:[bx], 12h	;@5042A
	jne	@@13	;@5042E
	cmp	si, word ptr ds:[651Ah]	;@50430
	jne	@@12	;@50434
	cmp	byte ptr ds:[6521h], 0	;@50436
	je	@@12	;@5043B
	mov	ax, 0F3h	;@5043D
	push	ax	;@50440
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@50441
@@12:	mov	ax, 6	;@50446
	jmp	short @@20	;@50449
@@13:	cmp	word ptr ds:[6518h], 35h	;@5044B
	jne	@@16	;@50450
	cmp	word ptr ds:[60DEh], 21h	;@50452
	jne	@@14	;@50457
	mov	ax, 0EDh	;@50459
	push	ax	;@5045C
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@5045D
	jmp	short @@16	;@50462
@@14:	cmp	word ptr ds:[650Eh], 43h	;@50464
	jne	@@15	;@50469
	mov	ax, 82h	;@5046B
	push	ax	;@5046E
	push	ds	;@5046F
	mov	ax, 339Dh	;@50470
	push	ax	;@50473
	xor	ax, ax	;@50474
	xor	dx, dx	;@50476
	push	ax	;@50478
	push	dx	;@50479
	db	9Ah, 3Eh, 0, 88h, 2	; lcall 0x288, 0x3e	;@5047A
	jmp	short @@16	;@5047F
@@15:	mov	ax, 7	;@50481
	jmp	short @@20	;@50484
@@16:	cmp	word ptr ds:[6518h], 82h	;@50486
	je	@@17	;@5048C
	mov	ax, 82h	;@5048E
	push	ax	;@50491
	mov	bx, word ptr ds:[6518h]	;@50492
	shl	bx, 1	;@50496
	push	word ptr [bx+639Eh]	;@50498
	db	9Ah, 2Fh, 0, 88h, 2	; lcall 0x288, 0x2f	;@5049C
@@17:	cmp	word ptr ds:[6516h], 0	;@504A1
	je	@@18	;@504A6
	mov	ax, 0D4h	;@504A8
	push	ax	;@504AB
	db	9Ah, 39h, 0, 88h, 2	; lcall 0x288, 0x39	;@504AC
@@18:	cmp	word ptr ds:[60DEh], 21h	;@504B1
	jne	@@19	;@504B6
	jmp	@@5	;@504B8
@@19:	mov	ax, 3	;@504BB
@@20:	pop	si	;@504BE
	mov	sp, bp	;@504BF
	pop	bp	;@504C1
	retf	;@504C2
TYPE_ATTACH:	push	bp	;@504C3
	mov	bp, sp	;@504C4
	push	si	;@504C6
	push	di	;@504C7
	mov	si, word ptr [bp+0Ch]	;@504C8
	push	word ptr [bp+0Ah]	;@504CB
	mov	ax, 1	;@504CE
	push	ax	;@504D1
	db	9Ah, 8Eh, 0, 28h, 3	; lcall 0x328, 0x8e	;@504D2
	mov	di, ax	;@504D7
	mov	es, word ptr ds:[7AC0h]	;@504D9
	mov	word ptr es:[di+8], si	;@504DD
	mov	ax, word ptr [bp+6]	;@504E1
	mov	word ptr es:[di+6], ax	;@504E4
	mov	ax, word ptr ds:[6504h]	;@504E8
	mov	word ptr es:[di+0Ah], ax	;@504EB
	mov	es, word ptr ds:[65B6h]	;@504EF
	mov	bx, word ptr es:[si+5]	;@504F3
	mov	es, word ptr ds:[615Ah]	;@504F7
	cmp	word ptr es:[bx+2], 0	;@504FB
	jne	@@1	;@50500
	mov	es, word ptr ds:[65B6h]	;@50502
	mov	bx, word ptr es:[si+5]	;@50506
	mov	es, word ptr ds:[615Ah]	;@5050A
	mov	word ptr es:[bx+2], di	;@5050E
@@1:	pop	di	;@50512
	pop	si	;@50513
	pop	bp	;@50514
	retf	8	;@50515
O120	ends
	end
