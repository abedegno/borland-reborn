	.286p
	locals
S0000	segment at 0
	org	3A9h
PM_003A9	label	far
	org	402h
PM_BCC_RUNTIME_COPY	label	far
S0000	ends
S0008	segment at 8
	org	9Fh
PM_0009F	label	far
S0008	ends
S0010	segment at 10h
	org	1D7Bh
PM_01E7B	label	far
	org	1E8Ah
PM_01F8A	label	far
	org	2F99h
PM_03099	label	far
S0010	ends
S0020	segment at 20h
	org	10Dh
PM_0061D	label	far
S0020	ends
S0028	segment at 28h
	org	10Fh
PM_0061F	label	far
S0028	ends
S0088	segment at 88h
	org	1
PM_06281	label	far
S0088	ends
S0098	segment at 98h
	org	3Bh
PM_07A9B	label	far
	org	204h
PM_07C64	label	far
S0098	ends
S00B0	segment at 0B0h
	org	6
PM_0A0B6	label	far
S00B0	ends
S00D0	segment at 0D0h
	org	4
PM_0A2F4	label	far
S00D0	ends
S00F0	segment at 0F0h
	org	0
PM_0A530	label	far
S00F0	ends
S00F8	segment at 0F8h
	org	3
PM_0A533	label	far
S00F8	ends
S0100	segment at 100h
	org	2
PM_0A652	label	far
S0100	ends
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
S0160	segment at 160h
	org	4
PM_0AAA4	label	far
S0160	ends
S0210	segment at 210h
	org	2Fh
PM_0AD1F	label	far
S0210	ends
S0230	segment at 230h
	org	2Ah
PM_0ADBA_230	label	far
S0230	ends
S0328	segment at 328h
	org	48h
PM_0B6E8	label	far
	org	57h
PM_0B6F7	label	far
	org	66h
PM_0B706	label	far
	org	6Bh
PM_0B70B	label	far
	org	89h
PM_0B729	label	far
S0328	ends
S0338	segment at 338h
	org	39h
PM_0B6F9	label	far
	org	3Eh
PM_0B6FE	label	far
	org	4Dh
PM_0B70D	label	far
S0338	ends
S03D0	segment at 3D0h
	org	34h
PM_0BF24	label	far
	org	39h
PM_0BF29	label	far
	org	43h
PM_0BF33	label	far
S03D0	ends
S03E0	segment at 3E0h
	org	2Fh
PM_0BF8F	label	far
S03E0	ends
S0480	segment at 480h
	org	25h
PM_PARSE_POINTER_DECLARATOR_480	label	far
	org	2Fh
PM_NEW_RECORD_TYPE	label	far
	org	34h
PM_PARSE_DECL_SPECIFIERS	label	far
	org	3Eh
PM_PARSE_DECLARATOR	label	far
	org	4Dh
PM_0C20D	label	far
	org	52h
PM_0C212	label	far
	org	66h
PM_0C226_480	label	far
S0480	ends
S0488	segment at 488h
	org	61h
PM_0C221	label	far
S0488	ends
S04C8	segment at 4C8h
	org	43h
PM_0C3E3	label	far
	org	52h
PM_0C3F2	label	far
S04C8	ends
S0598	segment at 598h
	org	39h
PM_0C729	label	far
	org	3Eh
PM_0C72E	label	far
S0598	ends
S05A0	segment at 5A0h
	org	25h
PM_0C755	label	far
	org	34h
PM_0C764	label	far
S05A0	ends

O111	segment para public 'CODE'
	assume	cs:O111
READ_CONFIG_AND_ARGS:	push	bp	;@4AB70
	mov	bp, sp	;@4AB71
	sub	sp, 12Eh	;@4AB73
	push	si	;@4AB77
	push	di	;@4AB78
	mov	si, word ptr [bp+0Ah]	;@4AB79
	call	far ptr PM_0B6FE	;@4AB7C
	mov	word ptr [bp-10h], 0	;@4AB81
	mov	word ptr [bp-12h], 0	;@4AB86
	mov	ax, 30h	;@4AB8B
	push	ax	;@4AB8E
	xor	ax, ax	;@4AB8F
	push	ax	;@4AB91
	push	ax	;@4AB92
	call	far ptr PM_06281	;@4AB93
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
	call	far ptr PM_07A9B	;@4ABE7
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
	call	far ptr PM_07C64	;@4AC28
	push	ds	;@4AC2D
	mov	ax, 69BAh	;@4AC2E
	push	ax	;@4AC31
	call	far ptr PM_0A764	;@4AC32
	inc	ax	;@4AC37
	push	ax	;@4AC38
	call	far ptr PM_0061F	;@4AC39
	mov	word ptr ds:[1788h], dx	;@4AC3E
	mov	word ptr ds:[1786h], ax	;@4AC42
	push	word ptr ds:[1788h]	;@4AC45
	push	word ptr ds:[1786h]	;@4AC49
	push	ds	;@4AC4D
	mov	ax, 69BAh	;@4AC4E
	push	ax	;@4AC51
	call	far ptr PM_0AAA4	;@4AC52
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
	call	far ptr PM_0A764	;@4AC89
	push	ax	;@4AC8E
	call	far ptr PM_0061F	;@4AC8F
	mov	word ptr ds:[24E2h], dx	;@4AC94
	mov	word ptr ds:[24E0h], ax	;@4AC98
	push	word ptr ds:[24E2h]	;@4AC9B
	push	word ptr ds:[24E0h]	;@4AC9F
	les	bx, dword ptr [bp-4]	;@4ACA3
	mov	ax, word ptr es:[bx]	;@4ACA6
	inc	ax	;@4ACA9
	push	word ptr es:[bx+2]	;@4ACAA
	push	ax	;@4ACAE
	call	far ptr PM_0AAA4	;@4ACAF
	mov	word ptr [bp-0Eh], 1	;@4ACB4
	jmp	short @@7	;@4ACB9
@@6:	les	bx, dword ptr [bp-4]	;@4ACBB
	mov	ax, word ptr es:[bx]	;@4ACBE
	inc	ax	;@4ACC1
	push	word ptr es:[bx+2]	;@4ACC2
	push	ax	;@4ACC6
	mov	ax, 0FFFFh	;@4ACC7
	push	ax	;@4ACCA
	call	far ptr PM_0B70D	;@4ACCB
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
	call	far ptr PM_0A533	;@4AD1C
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
	call	far ptr PM_0061D	;@4AD3E
	add	sp, 6	;@4AD43
	call	far ptr PM_03099	;@4AD46
	mov	ax, 1	;@4AD4B
	push	ax	;@4AD4E
	call	far ptr PM_0009F	;@4AD4F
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
	call	far ptr PM_07C64	;@4AD7D
	push	ss	;@4AD82
	lea	ax, [bp-12Eh]	;@4AD83
	push	ax	;@4AD87
	xor	ax, ax	;@4AD88
	push	ax	;@4AD8A
	call	far ptr PM_0A533	;@4AD8B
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
	call	far ptr PM_0A530	;@4ADA4
	mov	word ptr [bp-0Ch], ax	;@4ADA9
	push	di	;@4ADAC
	xor	ax, ax	;@4ADAD
	xor	dx, dx	;@4ADAF
	push	ax	;@4ADB1
	push	dx	;@4ADB2
	push	ax	;@4ADB3
	call	far ptr PM_0A530	;@4ADB4
	push	ds	;@4ADB9
	mov	ax, 8536h	;@4ADBA
	push	ax	;@4ADBD
	mov	ax, word ptr [bp-0Ch]	;@4ADBE
	inc	ax	;@4ADC1
	push	ax	;@4ADC2
	call	far ptr PM_01E7B	;@4ADC3
	mov	word ptr ds:[8534h], 0	;@4ADC8
	push	di	;@4ADCE
	push	word ptr ds:[8536h]	;@4ADCF
	xor	ax, ax	;@4ADD3
	push	ax	;@4ADD5
	push	word ptr [bp-0Ch]	;@4ADD6
	call	far ptr PM_0A652	;@4ADD9
	push	di	;@4ADDE
	call	far ptr PM_0A0B6	;@4ADDF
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
	call	far ptr PM_0B70D	;@4AE16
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
	call	far ptr PM_01F8A	;@4AE34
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
	call	far ptr PM_0B70D	;@4AE5B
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
	call	far ptr PM_0A709	;@4AEC8
	or	ax, ax	;@4AECD
	je	@@24	;@4AECF
	push	word ptr [bp-14h]	;@4AED1
	push	word ptr [bp-16h]	;@4AED4
	push	ds	;@4AED7
	mov	ax, 2A45h	;@4AED8
	push	ax	;@4AEDB
	call	far ptr PM_0A709	;@4AEDC
	or	ax, ax	;@4AEE1
	jne	@@25	;@4AEE3
@@24:	mov	byte ptr ds:[1729h], 1	;@4AEE5
	jmp	short @@26	;@4AEEA
@@25:	push	word ptr [bp-14h]	;@4AEEC
	push	word ptr [bp-16h]	;@4AEEF
	push	ds	;@4AEF2
	mov	ax, 2A49h	;@4AEF3
	push	ax	;@4AEF6
	call	far ptr PM_0A709	;@4AEF7
	or	ax, ax	;@4AEFC
	je	@@26	;@4AEFE
	push	word ptr [bp-14h]	;@4AF00
	push	word ptr [bp-16h]	;@4AF03
	push	ds	;@4AF06
	mov	ax, 2A4Bh	;@4AF07
	push	ax	;@4AF0A
	call	far ptr PM_0A709	;@4AF0B
	or	ax, ax	;@4AF10
	je	@@26	;@4AF12
	push	word ptr [bp-14h]	;@4AF14
	push	word ptr [bp-16h]	;@4AF17
	push	ds	;@4AF1A
	mov	ax, 2A4Eh	;@4AF1B
	push	ax	;@4AF1E
	call	far ptr PM_0A709	;@4AF1F
	or	ax, ax	;@4AF24
	je	@@26	;@4AF26
	push	word ptr [bp-14h]	;@4AF28
	push	word ptr [bp-16h]	;@4AF2B
	push	ds	;@4AF2E
	mov	ax, 2A51h	;@4AF2F
	push	ax	;@4AF32
	call	far ptr PM_0A709	;@4AF33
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
	call	far ptr PM_0B6F9	;@4AF68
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
	call	far ptr PM_0A2F4	;@4B047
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
	call	far ptr PM_0061D	;@4B077
	add	sp, 0Ah	;@4B07C
	call	far ptr PM_03099	;@4B07F
	mov	ax, 1	;@4B084
	push	ax	;@4B087
	call	far ptr PM_0009F	;@4B088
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
	call	far ptr PM_0A2F4	;@4B0F4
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
DEBUG_NUMBERS_O114:	push	bp	;@4B270
	mov	bp, sp	;@4B271
	dec	sp	;@4B273
	dec	sp	;@4B274
	push	si	;@4B275
	push	di	;@4B276
	mov	ax, word ptr ds:[5944h]	;@4B277
	mov	word ptr [bp-2], ax	;@4B27A
	call	far ptr PM_0C212	;@4B27D
	inc	ax	;@4B282
	mov	si, ax	;@4B283
	cmp	byte ptr [si], 0E6h	;@4B285
	je	@@1	;@4B288
	mov	word ptr ds:[5944h], 0FFFFh	;@4B28A
@@1:	push	ds	;@4B290
	mov	ax, 2A56h	;@4B291
@@2:	push	ax	;@4B294
	call	far ptr PM_0C3F2	;@4B295
	xor	di, di	;@4B29A
@@3:	mov	al, byte ptr [si]	;@4B29C
	cbw	;@4B29E
	push	ax	;@4B29F
	call	far ptr PM_0C729	;@4B2A0
	inc	di	;@4B2A5
	inc	si	;@4B2A6
	dec	word ptr [bp+6]	;@4B2A7
	cmp	word ptr [bp+6], 1	;@4B2AA
	jle	@@4	;@4B2AE
	cmp	di, 14h	;@4B2B0
	jl	@@3	;@4B2B3
	push	ds	;@4B2B5
	mov	ax, 2A61h	;@4B2B6
	jmp	@@2	;@4B2B9
@@4:	push	ds	;@4B2BB
	mov	ax, 2A6Fh	;@4B2BC
	push	ax	;@4B2BF
	call	far ptr PM_0C3F2	;@4B2C0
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
	call	far ptr PM_0B706	;@4B316
	mov	di, ax	;@4B31B
	push	di	;@4B31D
	call	far ptr PM_0B729	;@4B31E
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
	call	far ptr PM_003A9	;@4B396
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
	call	far ptr PM_0AD1F	;@4B3C7
	push	ax	;@4B3CC
	push	word ptr [bp-4]	;@4B3CD
	push	word ptr [bp-6]	;@4B3D0
	call	far ptr PM_0C72E	;@4B3D3
	jmp	@@17	;@4B3D8
@@9:	push	ds	;@4B3DB
	mov	ax, 2A72h	;@4B3DC
	push	ax	;@4B3DF
	call	far ptr PM_0C3F2	;@4B3E0
	push	di	;@4B3E5
	call	dword ptr ds:[82DCh]	;@4B3E6
	mov	ax, 3Ah	;@4B3EA
	push	ax	;@4B3ED
	call	far ptr PM_0C3E3	;@4B3EE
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
@@11:	call	far ptr PM_0C3F2	;@4B423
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
	call	far ptr PM_0C3F2	;@4B443
	push	di	;@4B448
	call	dword ptr ds:[82DCh]	;@4B449
	push	ds	;@4B44D
	mov	ax, 2A6Fh	;@4B44E
	push	ax	;@4B451
	call	far ptr PM_0C3F2	;@4B452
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
	call	far ptr PM_0C3F2	;@4B492
	push	di	;@4B497
	call	dword ptr ds:[8334h]	;@4B498
	push	ax	;@4B49C
	call	far ptr PM_0C755	;@4B49D
@@17:	push	ds	;@4B4A2
	mov	ax, 2A6Fh	;@4B4A3
	push	ax	;@4B4A6
	call	far ptr PM_0C3F2	;@4B4A7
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
	call	far ptr PM_0C3F2	;@4B551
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
	call	far ptr PM_0C3F2	;@4B570
@@26:	pop	di	;@4B575
	pop	si	;@4B576
	mov	sp, bp	;@4B577
	pop	bp	;@4B579
	dec	bp	;@4B57A
	ret	2	;@4B57B
DUMP_ALL_O114:	push	bp	;@4B57E
	mov	bp, sp	;@4B57F
	push	si	;@4B581
	xor	si, si	;@4B582
	jmp	short @@2	;@4B584
@@1:	push	si	;@4B586
	call	far ptr PM_0B70B	;@4B587
	push	ax	;@4B58C
	call	DUMP_ONE	;@4B58D
@@2:	add	si, 0Ah	;@4B590
	cmp	si, word ptr ds:[65E2h]	;@4B593
	jb	@@1	;@4B597
	cmp	byte ptr ds:[1720h], 0	;@4B599
	je	@@3	;@4B59E
	call	DUMP_FINISH	;@4B5A0
@@3:	pop	si	;@4B5A3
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
	call	far ptr PM_0B706	;@4B5B3
	mov	di, ax	;@4B5B8
	push	di	;@4B5BA
	call	far ptr PM_0B729	;@4B5BB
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
	call	far ptr PM_0C3F2	;@4B5F6
	push	di	;@4B5FB
	call	dword ptr ds:[82DCh]	;@4B5FC
	mov	ax, 20h	;@4B600
	push	ax	;@4B603
	call	far ptr PM_0C3E3	;@4B604
	mov	es, word ptr ds:[662Ch]	;@4B609
	push	word ptr es:[si+4]	;@4B60D
	call	far ptr PM_0B6E8	;@4B611
	push	ax	;@4B616
	call	far ptr PM_0C764	;@4B617
	mov	ax, 20h	;@4B61C
	push	ax	;@4B61F
	call	far ptr PM_0C3E3	;@4B620
	mov	al, byte ptr [bp-1]	;@4B625
	mov	ah, 0	;@4B628
	push	ax	;@4B62A
	call	far ptr PM_0C764	;@4B62B
	push	ds	;@4B630
	mov	ax, 2A6Fh	;@4B631
	push	ax	;@4B634
	call	far ptr PM_0C3F2	;@4B635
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
	call	far ptr PM_0C3F2	;@4B651
	mov	ax, 0EAh	;@4B656
	push	ax	;@4B659
	call	far ptr PM_0C729	;@4B65A
	push	ds	;@4B65F
	cmp	byte ptr ds:[64BCh], 0	;@4B660
	je	@@1	;@4B665
	mov	ax, 2AAEh	;@4B667
	jmp	short @@2	;@4B66A
@@1:	mov	ax, 2AB1h	;@4B66C
@@2:	push	ax	;@4B66F
	call	far ptr PM_0C3F2	;@4B670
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
	call	far ptr PM_0C729	;@4B688
	push	ds	;@4B68D
	mov	ax, 2A6Fh	;@4B68E
	push	ax	;@4B691
	call	far ptr PM_0C3F2	;@4B692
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
C56_EMIT_NAME_O114:	push	bp	;@4B828
	mov	bp, sp	;@4B829
	sub	sp, 6	;@4B82B
	push	si	;@4B82E
	push	di	;@4B82F
	mov	di, word ptr [bp+6]	;@4B830
	push	di	;@4B833
	call	far ptr PM_0B70B	;@4B834
	mov	si, ax	;@4B839
	push	si	;@4B83B
	call	NEEDS_CPP_MANGLING	;@4B83C
	mov	word ptr [bp-6], ax	;@4B83F
	cmp	word ptr [bp-6], 0	;@4B842
	je	@@1	;@4B846
	push	si	;@4B848
	call	far ptr PM_0ADBA_230	;@4B849
	jmp	short @@2	;@4B84E
@@1:	push	ds	;@4B850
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
	call	far ptr PM_0AAA4	;@4B877
@@2:	mov	word ptr [bp-2], dx	;@4B87C
	mov	word ptr [bp-4], ax	;@4B87F
	push	di	;@4B882
	call	far ptr PM_0B729	;@4B883
	test	ax, 100h	;@4B888
	je	@@3	;@4B88B
	mov	ax, 40h	;@4B88D
	push	ax	;@4B890
	call	far ptr PM_0C3E3	;@4B891
@@3:	mov	es, word ptr ds:[662Ch]	;@4B896
	mov	al, byte ptr es:[si+7]	;@4B89A
	mov	ah, 0	;@4B89E
	sar	ax, 1	;@4B8A0
	sar	ax, 1	;@4B8A2
	sar	ax, 1	;@4B8A4
	cmp	ax, 3	;@4B8A6
	jne	@@4	;@4B8A9
	jmp	@@13	;@4B8AB
@@4:	mov	es, word ptr ds:[662Ch]	;@4B8AE
	mov	al, byte ptr es:[si+7]	;@4B8B2
	mov	ah, 0	;@4B8B6
	sar	ax, 1	;@4B8B8
	sar	ax, 1	;@4B8BA
	sar	ax, 1	;@4B8BC
	cmp	ax, 4	;@4B8BE
	jne	@@9	;@4B8C1
	push	di	;@4B8C3
	call	dword ptr ds:[8350h]	;@4B8C4
	cmp	ax, word ptr ds:[88E4h]	;@4B8C8
	jne	@@5	;@4B8CC
	push	ds	;@4B8CE
	mov	ax, 2AB4h	;@4B8CF
	jmp	short @@6	;@4B8D2
@@5:	push	ds	;@4B8D4
	mov	ax, 2AB7h	;@4B8D5
@@6:	push	ax	;@4B8D8
	call	far ptr PM_0C3F2	;@4B8D9
	push	di	;@4B8DE
	call	dword ptr ds:[837Ch]	;@4B8DF
	cmp	al, 2	;@4B8E3
	ja	@@7	;@4B8E5
	push	ds	;@4B8E7
	mov	ax, 2A9Bh	;@4B8E8
	jmp	short @@8	;@4B8EB
@@7:	push	ds	;@4B8ED
	mov	ax, 2ABAh	;@4B8EE
@@8:	push	ax	;@4B8F1
	call	far ptr PM_0C3F2	;@4B8F2
	push	di	;@4B8F7
	call	dword ptr ds:[8334h]	;@4B8F8
	push	ax	;@4B8FC
	call	far ptr PM_0C764	;@4B8FD
	jmp	short @@14	;@4B902
@@9:	push	di	;@4B904
	call	far ptr PM_0B6F7	;@4B905
	test	ax, 40h	;@4B90A
	je	@@12	;@4B90D
	jmp	short @@11	;@4B90F
@@10:	les	bx, dword ptr [bp-4]	;@4B911
	mov	al, byte ptr es:[bx]	;@4B914
	cbw	;@4B917
	push	ax	;@4B918
	call	far ptr PM_0A793	;@4B919
	push	ax	;@4B91E
	call	far ptr PM_0C3E3	;@4B91F
	inc	word ptr [bp-4]	;@4B924
@@11:	les	bx, dword ptr [bp-4]	;@4B927
	cmp	byte ptr es:[bx], 0	;@4B92A
	jne	@@10	;@4B92E
	jmp	short @@14	;@4B930
@@12:	cmp	word ptr [bp-6], 0	;@4B932
	jne	@@13	;@4B936
	cmp	byte ptr ds:[1736h], 0	;@4B938
	je	@@13	;@4B93D
	mov	ax, 5Fh	;@4B93F
	push	ax	;@4B942
	call	far ptr PM_0C3E3	;@4B943
@@13:	push	word ptr [bp-2]	;@4B948
	push	word ptr [bp-4]	;@4B94B
	call	far ptr PM_0C3F2	;@4B94E
@@14:	pop	di	;@4B953
	pop	si	;@4B954
	mov	sp, bp	;@4B955
	pop	bp	;@4B957
	retf	2	;@4B958
O114	ends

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
EMIT_EXTDEF_PUBDEF_RECORDS_O115:	push	bp	;@4B9C0
	mov	bp, sp	;@4B9C1
	dec	sp	;@4B9C3
	dec	sp	;@4B9C4
	push	si	;@4B9C5
	push	di	;@4B9C6
	call	far ptr PM_NEW_RECORD_TYPE	;@4B9C7
	mov	word ptr ds:[8538h], 0	;@4B9CC
	xor	si, si	;@4B9D2
	jmp	short @@6	;@4B9D4
@@1:	push	si	;@4B9D6
	call	far ptr PM_0B70B	;@4B9D7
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
	call	far ptr PM_PARSE_DECLARATOR	;@4BA63
	call	far ptr PM_NEW_RECORD_TYPE	;@4BA68
@@7:	push	ds	;@4BA6D
	mov	ax, 2AC0h	;@4BA6E
	push	ax	;@4BA71
	call	far ptr PM_PARSE_POINTER_DECLARATOR_480	;@4BA72
	mov	al, 0	;@4BA77
	push	ax	;@4BA79
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@4BA7A
	mov	al, 8Ch	;@4BA7F
	jmp	short @@9	;@4BA81
@@8:	cmp	word ptr ds:[8538h], 0	;@4BA83
	je	@@10	;@4BA88
	mov	al, byte ptr ds:[8538h]	;@4BA8A
@@9:	push	ax	;@4BA8D
	call	far ptr PM_PARSE_DECLARATOR	;@4BA8E
@@10:	xor	si, si	;@4BA93
	jmp	@@16	;@4BA95
@@11:	push	si	;@4BA98
	call	far ptr PM_0B70B	;@4BA99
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
	call	far ptr PM_0BF33	;@4BB51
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
	call	far ptr PM_0B70B	;@4BB67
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
	call	far ptr PM_PARSE_DECLARATOR	;@4BBA7
	call	far ptr PM_NEW_RECORD_TYPE	;@4BBAC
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
	call	far ptr PM_0BF29	;@4BBD9
	jmp	short @@4	;@4BBDE
@@3:	push	di	;@4BBE0
	push	word ptr ds:[60E2h]	;@4BBE1
	call	far ptr PM_0BF24	;@4BBE5
@@4:	call	far ptr PM_NEW_RECORD_TYPE	;@4BBEA
@@5:	mov	ax, 0EC00h	;@4BBEF
	push	ax	;@4BBF2
	call	far ptr PM_0C226_480	;@4BBF3
	push	si	;@4BBF8
	xor	ax, ax	;@4BBF9
	push	ax	;@4BBFB
	nop	;@4BBFC
	push	cs	;@4BBFD
	call	OBJ_PUT_SYMBOL_NAME_O115	;@4BBFE
	push	di	;@4BC01
	call	far ptr PM_0B6E8	;@4BC02
	push	ax	;@4BC07
	call	far ptr PM_0C20D	;@4BC08
	push	word ptr [bp+4]	;@4BC0D
	call	far ptr PM_0B729	;@4BC10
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
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@4BC30
	mov	al, 88h	;@4BC35
	push	ax	;@4BC37
	call	far ptr PM_PARSE_DECLARATOR	;@4BC38
	call	far ptr PM_NEW_RECORD_TYPE	;@4BC3D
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
	call	far ptr PM_0B70B	;@4BC5C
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
	call	far ptr PM_PARSE_DECLARATOR	;@4BC9A
	call	far ptr PM_NEW_RECORD_TYPE	;@4BC9F
@@3:	mov	ax, word ptr [bp-2]	;@4BCA4
	mov	word ptr ds:[8538h], ax	;@4BCA7
	push	si	;@4BCAA
	xor	ax, ax	;@4BCAB
	push	ax	;@4BCAD
	nop	;@4BCAE
	push	cs	;@4BCAF
	call	OBJ_PUT_SYMBOL_NAME_O115	;@4BCB0
	mov	al, 0	;@4BCB3
	push	ax	;@4BCB5
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@4BCB6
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
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@4BCE6
	mov	word ptr [bp-6], 0	;@4BCEB
	mov	word ptr [bp-8], 1	;@4BCF0
	jmp	short @@7	;@4BCF5
@@6:	mov	bx, word ptr [bp-4]	;@4BCF7
	mov	es, word ptr ds:[65B6h]	;@4BCFA
	mov	cx, word ptr es:[bx+0Bh]	;@4BCFE
	mov	bx, word ptr es:[bx+9]	;@4BD02
	mov	dx, word ptr [bp-6]	;@4BD06
	mov	ax, word ptr [bp-8]	;@4BD09
	call	far ptr PM_003A9	;@4BD0C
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
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@4BD58
	push	word ptr [bp-8]	;@4BD5D
	call	far ptr PM_0C226_480	;@4BD60
	jmp	short @@14	;@4BD65
@@11:	mov	al, 88h	;@4BD67
	push	ax	;@4BD69
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@4BD6A
	push	word ptr [bp-8]	;@4BD6F
	call	far ptr PM_0C226_480	;@4BD72
	push	word ptr [bp-6]	;@4BD77
	call	far ptr PM_0C226_480	;@4BD7A
	jmp	short @@14	;@4BD7F
@@12:	mov	al, 62h	;@4BD81
@@13:	push	ax	;@4BD83
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@4BD84
@@14:	push	word ptr [bp-4]	;@4BD89
	call	far ptr PM_0AD1F	;@4BD8C
	mov	word ptr [bp-6], dx	;@4BD91
	mov	word ptr [bp-8], ax	;@4BD94
	cmp	word ptr [bp-6], 0	;@4BD97
	ja	@@16	;@4BD9B
	jne	@@15	;@4BD9D
	cmp	word ptr [bp-8], 80h	;@4BD9F
	ja	@@16	;@4BDA4
@@15:	mov	al, byte ptr [bp-8]	;@4BDA6
	push	ax	;@4BDA9
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@4BDAA
	jmp	short @@17	;@4BDAF
@@16:	mov	al, 81h	;@4BDB1
	push	ax	;@4BDB3
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@4BDB4
	push	word ptr [bp-8]	;@4BDB9
	call	far ptr PM_0C226_480	;@4BDBC
@@17:	cmp	byte ptr ds:[1720h], 0	;@4BDC1
	jne	@@18	;@4BDC6
	jmp	@@22	;@4BDC8
@@18:	mov	es, word ptr ds:[662Ch]	;@4BDCB
	mov	ax, word ptr es:[si+4]	;@4BDCF
	mov	word ptr [bp-4], ax	;@4BDD3
	mov	al, byte ptr [bp-2]	;@4BDD6
	push	ax	;@4BDD9
	call	far ptr PM_PARSE_DECLARATOR	;@4BDDA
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
	call	far ptr PM_0BF29	;@4BE03
	jmp	short @@20	;@4BE08
@@19:	push	word ptr [bp-4]	;@4BE0A
	push	word ptr ds:[60E2h]	;@4BE0D
	call	far ptr PM_0BF24	;@4BE11
@@20:	cmp	byte ptr ds:[64BCh], 0	;@4BE16
	je	@@21	;@4BE1B
	mov	es, word ptr ds:[662Ch]	;@4BE1D
	test	byte ptr es:[si+6], 10h	;@4BE21
	je	@@21	;@4BE26
	mov	bx, word ptr es:[si]	;@4BE28
	push	word ptr es:[bx+4]	;@4BE2B
	push	word ptr ds:[60E2h]	;@4BE2F
	call	far ptr PM_0BF24	;@4BE33
@@21:	call	far ptr PM_NEW_RECORD_TYPE	;@4BE38
	mov	ax, 0E000h	;@4BE3D
	push	ax	;@4BE40
	call	far ptr PM_0C226_480	;@4BE41
	push	word ptr [bp-4]	;@4BE46
	call	far ptr PM_0B6E8	;@4BE49
	push	ax	;@4BE4E
	call	far ptr PM_0C20D	;@4BE4F
	mov	al, 88h	;@4BE54
	push	ax	;@4BE56
	call	far ptr PM_PARSE_DECLARATOR	;@4BE57
	call	far ptr PM_NEW_RECORD_TYPE	;@4BE5C
	jmp	short @@23	;@4BE61
@@22:	test	word ptr ds:[2ABEh], 7Fh	;@4BE63
	jne	@@23	;@4BE69
	mov	al, byte ptr [bp-2]	;@4BE6B
	push	ax	;@4BE6E
	call	far ptr PM_PARSE_DECLARATOR	;@4BE6F
	call	far ptr PM_NEW_RECORD_TYPE	;@4BE74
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
	call	far ptr PM_0B70B	;@4BE92
	mov	di, ax	;@4BE97
	push	si	;@4BE99
	call	dword ptr ds:[8350h]	;@4BE9A
	mov	word ptr [bp-4], ax	;@4BE9E
	cmp	word ptr [bp-4], 0	;@4BEA1
	jne	@@1	;@4BEA5
	mov	ax, word ptr ds:[88E4h]	;@4BEA7
	mov	word ptr [bp-4], ax	;@4BEAA
@@1:	push	word ptr [bp-4]	;@4BEAD
	call	far ptr PM_0C221	;@4BEB0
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
	call	far ptr PM_NEW_RECORD_TYPE	;@4BEDC
	mov	al, byte ptr [bp-2]	;@4BEE1
	push	ax	;@4BEE4
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@4BEE5
	mov	al, byte ptr [bp-4]	;@4BEEA
	push	ax	;@4BEED
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@4BEEE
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
	call	OBJ_PUT_SYMBOL_NAME_O115	;@4BF21
	push	si	;@4BF24
	call	dword ptr ds:[8334h]	;@4BF25
	push	ax	;@4BF29
	call	far ptr PM_0C226_480	;@4BF2A
	mov	al, 0	;@4BF2F
	push	ax	;@4BF31
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@4BF32
	cmp	word ptr [bp+4], 0	;@4BF37
	je	@@5	;@4BF3B
	mov	al, 0B6h	;@4BF3D
	jmp	short @@6	;@4BF3F
@@5:	mov	al, 90h	;@4BF41
@@6:	push	ax	;@4BF43
	call	far ptr PM_PARSE_DECLARATOR	;@4BF44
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
	call	far ptr PM_0BF29	;@4BF8B
	jmp	short @@11	;@4BF90
@@10:	push	word ptr [bp-8]	;@4BF92
	push	word ptr ds:[60E2h]	;@4BF95
	call	far ptr PM_0BF24	;@4BF99
@@11:	cmp	byte ptr ds:[64BCh], 0	;@4BF9E
	je	@@12	;@4BFA3
	mov	es, word ptr ds:[662Ch]	;@4BFA5
	test	byte ptr es:[di+6], 10h	;@4BFA9
	je	@@12	;@4BFAE
	mov	bx, word ptr es:[di]	;@4BFB0
	push	word ptr es:[bx+4]	;@4BFB3
	push	word ptr ds:[60E2h]	;@4BFB7
	call	far ptr PM_0BF24	;@4BFBB
@@12:	call	far ptr PM_NEW_RECORD_TYPE	;@4BFC0
	mov	ax, 0E100h	;@4BFC5
	push	ax	;@4BFC8
	call	far ptr PM_0C226_480	;@4BFC9
	push	word ptr [bp-8]	;@4BFCE
	call	far ptr PM_0B6E8	;@4BFD1
	push	ax	;@4BFD6
	call	far ptr PM_0C20D	;@4BFD7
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
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@4C016
	mov	al, 88h	;@4C01B
	push	ax	;@4C01D
	call	far ptr PM_PARSE_DECLARATOR	;@4C01E
@@17:	mov	es, word ptr ds:[65DEh]	;@4C023
	test	word ptr es:[si+8], 200h	;@4C027
	je	@@18	;@4C02D
	call	far ptr PM_NEW_RECORD_TYPE	;@4C02F
	mov	ax, 0A000h	;@4C034
	push	ax	;@4C037
	call	far ptr PM_0C226_480	;@4C038
	mov	ax, 2	;@4C03D
	push	ax	;@4C040
	call	far ptr PM_0C226_480	;@4C041
	push	di	;@4C046
	xor	ax, ax	;@4C047
	push	ax	;@4C049
	nop	;@4C04A
	push	cs	;@4C04B
	call	OBJ_PUT_SYMBOL_NAME_O115	;@4C04C
	mov	al, 0	;@4C04F
	push	ax	;@4C051
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@4C052
	mov	al, 88h	;@4C057
	push	ax	;@4C059
	call	far ptr PM_PARSE_DECLARATOR	;@4C05A
@@18:	pop	di	;@4C05F
	pop	si	;@4C060
	mov	sp, bp	;@4C061
	pop	bp	;@4C063
	dec	bp	;@4C064
	ret	4	;@4C065
OBJ_PUT_SYMBOL_NAME_O115:	push	bp	;@4C068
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
	call	far ptr PM_0ADBA_230	;@4C0AC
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
	call	far ptr PM_0AAA4	;@4C0DA
@@5:	mov	word ptr [bp-2], dx	;@4C0DF
	mov	word ptr [bp-4], ax	;@4C0E2
	mov	es, word ptr ds:[662Ch]	;@4C0E5
	test	byte ptr es:[si+6], 40h	;@4C0E9
	je	@@8	;@4C0EE
	push	word ptr [bp-2]	;@4C0F0
	push	word ptr [bp-4]	;@4C0F3
	call	far ptr PM_0A764	;@4C0F6
	jmp	short @@7	;@4C0FB
@@6:	les	bx, dword ptr [bp-4]	;@4C0FD
	inc	word ptr [bp-4]	;@4C100
	mov	al, byte ptr es:[bx]	;@4C103
	cbw	;@4C106
	push	ax	;@4C107
	call	far ptr PM_0A793	;@4C108
@@7:	push	ax	;@4C10D
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@4C10E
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
	call	far ptr PM_0A764	;@4C135
	inc	al	;@4C13A
	push	ax	;@4C13C
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@4C13D
	mov	al, 5Fh	;@4C142
	jmp	short @@11	;@4C144
@@9:	push	word ptr [bp-2]	;@4C146
	push	word ptr [bp-4]	;@4C149
	call	far ptr PM_0A764	;@4C14C
	jmp	short @@11	;@4C151
@@10:	les	bx, dword ptr [bp-4]	;@4C153
	inc	word ptr [bp-4]	;@4C156
	mov	al, byte ptr es:[bx]	;@4C159
@@11:	push	ax	;@4C15C
	call	far ptr PM_PARSE_DECL_SPECIFIERS	;@4C15D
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
BCC_NODE_RESET_O116:	push	bp	;@4C220
	mov	bp, sp	;@4C221
	mov	word ptr ds:[83A8h], 0	;@4C223
	mov	word ptr ds:[83A6h], 2	;@4C229
	pop	bp	;@4C22F
	retf	;@4C230
BCC_NODE_BINARY_O116:	push	bp	;@4C231
	mov	bp, sp	;@4C232
	push	si	;@4C234
	push	di	;@4C235
	mov	di, word ptr [bp+0Ah]	;@4C236
	push	ds	;@4C239
	mov	ax, 83A2h	;@4C23A
	push	ax	;@4C23D
	mov	ax, 14h	;@4C23E
	push	ax	;@4C241
	call	far ptr PM_0BF8F	;@4C242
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
BCC_NODE_MODE_O116:	push	bp	;@4C2A1
	mov	bp, sp	;@4C2A2
	push	si	;@4C2A4
	push	di	;@4C2A5
	mov	di, word ptr [bp+0Ch]	;@4C2A6
	push	ds	;@4C2A9
	mov	ax, 83A2h	;@4C2AA
	push	ax	;@4C2AD
	mov	ax, 14h	;@4C2AE
	push	ax	;@4C2B1
	call	far ptr PM_0BF8F	;@4C2B2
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
	je	@@1	;@4C2DC
	push	di	;@4C2DE
	call	dword ptr ds:[8378h]	;@4C2DF
	mov	ah, 0	;@4C2E3
	mov	es, word ptr ds:[83A2h]	;@4C2E5
	mov	word ptr es:[si+2], ax	;@4C2E9
	jmp	short @@2	;@4C2ED
@@1:	mov	es, word ptr ds:[83A2h]	;@4C2EF
	mov	word ptr es:[si+2], 0	;@4C2F3
@@2:	mov	es, word ptr ds:[83A2h]	;@4C2F9
	mov	ax, word ptr [bp+0Ah]	;@4C2FD
	mov	word ptr es:[si+0Ah], ax	;@4C300
	mov	ax, word ptr [bp+8]	;@4C304
	mov	word ptr es:[si+0Ch], ax	;@4C307
	mov	ax, si	;@4C30B
	pop	di	;@4C30D
	pop	si	;@4C30E
	pop	bp	;@4C30F
	retf	0Ah	;@4C310
BCC_NODE_INTEGER_O116:	push	bp	;@4C313
	mov	bp, sp	;@4C314
	push	si	;@4C316
	push	di	;@4C317
	mov	di, word ptr [bp+0Ah]	;@4C318
	push	ds	;@4C31B
	mov	ax, 83A2h	;@4C31C
	push	ax	;@4C31F
	mov	ax, 14h	;@4C320
	push	ax	;@4C323
	call	far ptr PM_0BF8F	;@4C324
	mov	si, ax	;@4C329
	mov	es, word ptr ds:[83A2h]	;@4C32B
	mov	word ptr es:[si+8], di	;@4C32F
	mov	word ptr es:[si], 2	;@4C333
	mov	word ptr es:[si+4], 0	;@4C338
	mov	byte ptr es:[si+6], 0	;@4C33E
	mov	byte ptr es:[si+7], 0	;@4C343
	or	di, di	;@4C348
	je	@@1	;@4C34A
	push	di	;@4C34C
	call	dword ptr ds:[8378h]	;@4C34D
	mov	ah, 0	;@4C351
	mov	es, word ptr ds:[83A2h]	;@4C353
	mov	word ptr es:[si+2], ax	;@4C357
	jmp	short @@2	;@4C35B
@@1:	mov	es, word ptr ds:[83A2h]	;@4C35D
	mov	word ptr es:[si+2], 0	;@4C361
@@2:	mov	es, word ptr ds:[83A2h]	;@4C367
	mov	ax, word ptr [bp+8]	;@4C36B
	mov	dx, word ptr [bp+6]	;@4C36E
	mov	word ptr es:[si+0Ch], ax	;@4C371
	mov	word ptr es:[si+0Ah], dx	;@4C375
	mov	ax, si	;@4C379
	pop	di	;@4C37B
	pop	si	;@4C37C
	pop	bp	;@4C37D
	retf	6	;@4C37E
NEW_BITFIELD_NODE_ALT_O116:	push	bp	;@4C381
	mov	bp, sp	;@4C382
	push	si	;@4C384
	push	di	;@4C385
	mov	di, word ptr [bp+0Ah]	;@4C386
	push	ds	;@4C389
	mov	ax, 83A2h	;@4C38A
	push	ax	;@4C38D
	mov	ax, 14h	;@4C38E
	push	ax	;@4C391
	call	far ptr PM_0BF8F	;@4C392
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
EXPAND_COMPOUND_ASSIGN_ALT_O116:	push	bp	;@4C3E2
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
	je	@@1	;@4C3FC
	push	di	;@4C3FE
	call	BCC_NODE_NORMALIZE	;@4C3FF
	mov	es, word ptr ds:[83A2h]	;@4C402
	mov	word ptr es:[si+0Ah], ax	;@4C406
	jmp	short @@2	;@4C40A
@@1:	push	di	;@4C40C
	call	BCC_NODE_REBUILD	;@4C40D
	mov	es, word ptr ds:[83A2h]	;@4C410
	mov	word ptr es:[si+0Ah], ax	;@4C414
	push	di	;@4C418
	call	BCC_NODE_CLONE	;@4C419
	mov	di, ax	;@4C41C
@@2:	mov	ax, 12h	;@4C41E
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
BCC_NODE_CONVERT_O116:	push	bp	;@4C43A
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
	je	@@1	;@4C456
	push	di	;@4C458
	call	BCC_NODE_NORMALIZE	;@4C459
	mov	word ptr [bp-2], ax	;@4C45C
	jmp	short @@2	;@4C45F
@@1:	push	di	;@4C461
	call	BCC_NODE_REBUILD	;@4C462
	mov	word ptr [bp-2], ax	;@4C465
	push	di	;@4C468
	call	BCC_NODE_CLONE	;@4C469
	mov	es, word ptr ds:[83A2h]	;@4C46C
	mov	word ptr es:[si+0Ah], ax	;@4C470
@@2:	mov	ax, 29h	;@4C474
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
	call	far ptr PM_0BF8F	;@4C5F5
	mov	si, ax	;@4C5FA
	push	word ptr ds:[83A2h]	;@4C5FC
	push	si	;@4C600
	push	word ptr ds:[83A2h]	;@4C601
	push	word ptr [bp+4]	;@4C605
	mov	cx, 14h	;@4C608
	call	far ptr PM_BCC_RUNTIME_COPY	;@4C60B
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
TREE_HAS_SIDE_EFFECTS_ALT_O116:	push	bp	;@4C6E9
	mov	bp, sp	;@4C6EA
	push	si	;@4C6EC
	mov	si, word ptr [bp+6]	;@4C6ED
	jmp	short @@5	;@4C6F0
@@1:	mov	es, word ptr ds:[83A2h]	;@4C6F2
	mov	bx, word ptr es:[si]	;@4C6F6
	dec	bx	;@4C6F9
	cmp	bx, 35h	;@4C6FA
	ja	@@3	;@4C6FD
	shl	bx, 1	;@4C6FF
	jmp	word ptr cs:[bx+51Bh]	;@4C701
	jmp	short @@6	;@4C706
@@2:	mov	ax, 1	;@4C708
	jmp	short @@7	;@4C70B
	jmp	short @@4	;@4C70D
@@3:	mov	es, word ptr ds:[83A2h]	;@4C70F
	cmp	word ptr es:[si+0Ch], 0	;@4C713
	je	@@4	;@4C718
	push	word ptr es:[si+0Ch]	;@4C71A
	call	dword ptr ds:[8304h]	;@4C71E
	or	ax, ax	;@4C722
	je	@@4	;@4C724
	jmp	@@2	;@4C726
@@4:	mov	es, word ptr ds:[83A2h]	;@4C728
	mov	si, word ptr es:[si+0Ah]	;@4C72C
@@5:	or	si, si	;@4C730
	jne	@@1	;@4C732
@@6:	xor	ax, ax	;@4C734
@@7:	pop	si	;@4C736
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
	end
