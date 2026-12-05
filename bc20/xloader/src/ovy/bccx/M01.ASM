	.286p
	locals
C0AD90	group	Y0AD90
C0ADB0	group	Y0ADB0
C0B380	group	Y0B380
C0B400	group	Y0B400
C0B450	group	Y0B450
C0B4F0	group	Y0B4F0
C0B6A0	group	Y0B6A0
C0B6C0	group	Y0B6C0
C0B6D0	group	Y0B6D0
C0B6E0	group	Y0B6E0
C0B730	group	Y0B730
C0BD20	group	Y0BD20
S001F	segment at 1Fh
	org	2C9h
PM_003C9	label	far
	org	2D2h
PM_003D2	label	far
	org	3E3h
PM_004E3	label	far
S001F	ends
S016F	segment at 16Fh
	org	0Ch
PM_0AAAC	label	far
S016F	ends
S01DF	segment at 1DFh
	org	8
PM_0ABF8	label	far
S01DF	ends
S025F	segment at 25Fh
	org	4
PM_0AE24	label	far
S025F	ends
S029F	segment at 29Fh
	org	33h
PM_0AEF3	label	far
S029F	ends
S02BF	segment at 2BFh
	org	5
PM_0B235	label	far
S02BF	ends
S02DF	segment at 2DFh
	org	4
PM_0B384	label	far
S02DF	ends
S02EF	segment at 2EFh
	org	3
PM_0B403	label	far
S02EF	ends
S02FF	segment at 2FFh
	org	8
PM_0B458	label	far
S02FF	ends

Y0AD90	segment byte public 'CODE'
	assume	cs:C0AD90
	db	0FFh, 76h, 6, 33h, 0C0h, 50h, 9Ah, 0Dh, 0, 3Fh, 1, 8Bh, 0F0h, 83h	;@0AD92
	db	0FEh, 0FFh, 74h, 2, 33h, 0F6h, 8Bh, 0C6h, 5Eh, 5Dh, 0CAh, 4, 0
RTL_WRITE:	push	bp	;@0ADAD
	mov	bp, sp	;@0ADAE
Y0AD90	ends

Y0ADB0	segment byte public 'CODE'
	assume	cs:C0ADB0
	db	8Bh, 4Eh, 6, 8Bh, 5Eh, 0Ch, 0B4h, 40h, 1Eh, 0C5h, 56h, 8, 0CDh	;@0ADB0
	db	21h, 1Fh, 72h, 2, 0EBh, 6, 0A3h, 0, 0, 0B8h, 0FFh, 0FFh, 5Dh, 0CAh
	db	8, 0
_RTL_DPRINTF:	push	bp	;@0ADCD
	mov	bp, sp	;@0ADCE
	sub	sp, 4	;@0ADD0
	mov	bx, ss	;@0ADD3
	mov	es, bx	;@0ADD5
	lea	bx, [bp+0Ah]	;@0ADD7
	mov	word ptr [bp-2], es	;@0ADDA
	mov	word ptr [bp-4], bx	;@0ADDD
	push	word ptr [bp+8]	;@0ADE0
	push	word ptr [bp+6]	;@0ADE3
	push	word ptr [bp-2]	;@0ADE6
	push	bx	;@0ADE9
	call	far ptr PM_0AEF3	;@0ADEA
	mov	sp, bp	;@0ADEF
	pop	bp	;@0ADF1
	retf	;@0ADF2
RTL_DVPRINTF:	push	bp	;@0ADF3
	mov	bp, sp	;@0ADF4
	sub	sp, 1Ah	;@0ADF6
	push	si	;@0ADF9
	jmp	@@36	;@0ADFA
@@1:	db	0C4h, 5Eh, 0Ah	; les bx, dword ptr [bp+0Ah]	;@0ADFD
	cmp	byte ptr es:[bx], 25h	;@0AE00
	je	@@3	;@0AE04
	cmp	byte ptr es:[bx], 0Ah	;@0AE06
	jne	@@2	;@0AE0A
	mov	dx, 0Dh	;@0AE0C
	mov	ah, 2	;@0AE0F
	int	21h	;@0AE11
@@2:	les	bx, dword ptr [bp+0Ah]	;@0AE13
	mov	al, byte ptr es:[bx]	;@0AE16
	cbw	;@0AE19
	mov	dx, ax	;@0AE1A
	mov	ah, 2	;@0AE1C
	int	21h	;@0AE1E
	jmp	@@35	;@0AE20
@@3:	xor	si, si	;@0AE23
	inc	word ptr [bp+0Ah]	;@0AE25
	mov	bx, ss	;@0AE28
	mov	es, bx	;@0AE2A
	lea	bx, [bp-6]	;@0AE2C
	mov	word ptr [bp-4], es	;@0AE2F
	mov	word ptr [bp-6], bx	;@0AE32
	dec	word ptr [bp-6]	;@0AE35
	mov	bx, word ptr [bp-6]	;@0AE38
	mov	byte ptr es:[bx], 0	;@0AE3B
	les	bx, dword ptr [bp+0Ah]	;@0AE3F
	cmp	byte ptr es:[bx], 6Ch	;@0AE42
	jne	@@4	;@0AE46
	inc	word ptr [bp+0Ah]	;@0AE48
	mov	si, 1	;@0AE4B
@@4:	les	bx, dword ptr [bp+0Ah]	;@0AE4E
	mov	al, byte ptr es:[bx]	;@0AE51
	cbw	;@0AE54
	cmp	ax, 73h	;@0AE55
	jne	@@5	;@0AE58
	jmp	@@32	;@0AE5A
@@5:	jg	@@7	;@0AE5D
	cmp	ax, 63h	;@0AE5F
	jne	@@6	;@0AE62
	jmp	@@31	;@0AE64
@@6:	cmp	ax, 64h	;@0AE67
	je	@@9	;@0AE6A
	jmp	@@37	;@0AE6C
@@7:	cmp	ax, 78h	;@0AE6F
	jne	@@8	;@0AE72
	jmp	@@23	;@0AE74
@@8:	jmp	@@37	;@0AE77
@@9:	or	si, si	;@0AE7A
	je	@@10	;@0AE7C
	les	bx, dword ptr [bp+6]	;@0AE7E
	mov	dx, word ptr es:[bx+2]	;@0AE81
	mov	ax, word ptr es:[bx]	;@0AE85
	mov	word ptr [bp-14h], dx	;@0AE88
	mov	word ptr [bp-16h], ax	;@0AE8B
	add	word ptr [bp+6], 4	;@0AE8E
	jmp	short @@11	;@0AE92
@@10:	les	bx, dword ptr [bp+6]	;@0AE94
	mov	ax, word ptr es:[bx]	;@0AE97
	cwd	;@0AE9A
	mov	word ptr [bp-14h], dx	;@0AE9B
	mov	word ptr [bp-16h], ax	;@0AE9E
	add	word ptr [bp+6], 2	;@0AEA1
@@11:	cmp	word ptr [bp-14h], 8000h	;@0AEA5
	jne	@@12	;@0AEAA
	cmp	word ptr [bp-16h], 0	;@0AEAC
	jne	@@12	;@0AEB0
	mov	word ptr [bp-4], ds	;@0AEB2
	mov	word ptr [bp-6], 5CA2h	;@0AEB5
	jmp	@@18	;@0AEBA
@@12:	mov	ax, word ptr [bp-16h]	;@0AEBD
	or	ax, word ptr [bp-14h]	;@0AEC0
	jne	@@13	;@0AEC3
	mov	dx, 30h	;@0AEC5
	mov	ah, 2	;@0AEC8
	int	21h	;@0AECA
	jmp	@@35	;@0AECC
@@13:	cmp	word ptr [bp-14h], 0	;@0AECF
	jg	@@15	;@0AED3
	jl	@@14	;@0AED5
	cmp	word ptr [bp-16h], 0	;@0AED7
	jae	@@15	;@0AEDB
@@14:	mov	word ptr [bp-2], 1	;@0AEDD
	mov	dx, word ptr [bp-14h]	;@0AEE2
	mov	ax, word ptr [bp-16h]	;@0AEE5
	neg	dx	;@0AEE8
	neg	ax	;@0AEEA
	sbb	dx, 0	;@0AEEC
	mov	word ptr [bp-14h], dx	;@0AEEF
	mov	word ptr [bp-16h], ax	;@0AEF2
	jmp	short @@17	;@0AEF5
@@15:	mov	word ptr [bp-2], 0	;@0AEF7
	jmp	short @@17	;@0AEFC
@@16:	dec	word ptr [bp-6]	;@0AEFE
	xor	dx, dx	;@0AF01
	mov	ax, 0Ah	;@0AF03
	push	dx	;@0AF06
	push	ax	;@0AF07
	push	word ptr [bp-14h]	;@0AF08
	push	word ptr [bp-16h]	;@0AF0B
	call	far ptr PM_003D2	;@0AF0E
	add	al, 30h	;@0AF13
	les	bx, dword ptr [bp-6]	;@0AF15
	mov	byte ptr es:[bx], al	;@0AF18
	xor	dx, dx	;@0AF1B
	mov	ax, 0Ah	;@0AF1D
	push	dx	;@0AF20
	push	ax	;@0AF21
	push	word ptr [bp-14h]	;@0AF22
	push	word ptr [bp-16h]	;@0AF25
	call	far ptr PM_003C9	;@0AF28
	mov	word ptr [bp-14h], dx	;@0AF2D
	mov	word ptr [bp-16h], ax	;@0AF30
@@17:	mov	ax, word ptr [bp-16h]	;@0AF33
	or	ax, word ptr [bp-14h]	;@0AF36
	jne	@@16	;@0AF39
	cmp	word ptr [bp-2], 0	;@0AF3B
	je	@@19	;@0AF3F
@@18:	mov	word ptr [bp-2], 2Dh	;@0AF41
	jmp	short @@20	;@0AF46
@@19:	mov	word ptr [bp-2], 0	;@0AF48
@@20:	cmp	word ptr [bp-2], 0	;@0AF4D
	je	@@22	;@0AF51
	mov	dx, word ptr [bp-2]	;@0AF53
	mov	ah, 2	;@0AF56
	int	21h	;@0AF58
	jmp	short @@22	;@0AF5A
@@21:	les	bx, dword ptr [bp-6]	;@0AF5C
	mov	al, byte ptr es:[bx]	;@0AF5F
	cbw	;@0AF62
	mov	dx, ax	;@0AF63
	inc	word ptr [bp-6]	;@0AF65
	mov	ah, 2	;@0AF68
	int	21h	;@0AF6A
@@22:	les	bx, dword ptr [bp-6]	;@0AF6C
	cmp	byte ptr es:[bx], 0	;@0AF6F
	jne	@@21	;@0AF73
	jmp	@@35	;@0AF75
@@23:	or	si, si	;@0AF78
	je	@@24	;@0AF7A
	les	bx, dword ptr [bp+6]	;@0AF7C
	mov	dx, word ptr es:[bx+2]	;@0AF7F
	mov	ax, word ptr es:[bx]	;@0AF83
	mov	word ptr [bp-18h], dx	;@0AF86
	mov	word ptr [bp-1Ah], ax	;@0AF89
	add	word ptr [bp+6], 4	;@0AF8C
	jmp	short @@28	;@0AF90
@@24:	les	bx, dword ptr [bp+6]	;@0AF92
	mov	ax, word ptr es:[bx]	;@0AF95
	xor	dx, dx	;@0AF98
	mov	word ptr [bp-18h], dx	;@0AF9A
	mov	word ptr [bp-1Ah], ax	;@0AF9D
	add	word ptr [bp+6], 2	;@0AFA0
	jmp	short @@28	;@0AFA4
@@25:	dec	word ptr [bp-6]	;@0AFA6
	mov	ax, word ptr [bp-1Ah]	;@0AFA9
	and	ax, 0Fh	;@0AFAC
	mov	word ptr [bp-2], ax	;@0AFAF
	cmp	ax, 9	;@0AFB2
	jle	@@26	;@0AFB5
	add	word ptr [bp-2], 57h	;@0AFB7
	jmp	short @@27	;@0AFBB
@@26:	add	word ptr [bp-2], 30h	;@0AFBD
@@27:	mov	al, byte ptr [bp-2]	;@0AFC1
	les	bx, dword ptr [bp-6]	;@0AFC4
	mov	byte ptr es:[bx], al	;@0AFC7
	mov	dx, word ptr [bp-18h]	;@0AFCA
	mov	ax, word ptr [bp-1Ah]	;@0AFCD
	mov	cl, 4	;@0AFD0
	call	far ptr PM_004E3	;@0AFD2
	mov	word ptr [bp-18h], dx	;@0AFD7
	mov	word ptr [bp-1Ah], ax	;@0AFDA
@@28:	mov	ax, word ptr [bp-1Ah]	;@0AFDD
	or	ax, word ptr [bp-18h]	;@0AFE0
	jne	@@25	;@0AFE3
	jmp	short @@30	;@0AFE5
@@29:	les	bx, dword ptr [bp-6]	;@0AFE7
	mov	al, byte ptr es:[bx]	;@0AFEA
	cbw	;@0AFED
	mov	dx, ax	;@0AFEE
	inc	word ptr [bp-6]	;@0AFF0
	mov	ah, 2	;@0AFF3
	int	21h	;@0AFF5
@@30:	les	bx, dword ptr [bp-6]	;@0AFF7
	cmp	byte ptr es:[bx], 0	;@0AFFA
	jne	@@29	;@0AFFE
	jmp	short @@35	;@0B000
@@31:	les	bx, dword ptr [bp+6]	;@0B002
	mov	dx, word ptr es:[bx]	;@0B005
	add	word ptr [bp+6], 2	;@0B008
	mov	ah, 2	;@0B00C
	int	21h	;@0B00E
	jmp	short @@35	;@0B010
@@32:	les	bx, dword ptr [bp+6]	;@0B012
	les	bx, dword ptr es:[bx]	;@0B015
	mov	word ptr [bp-4], es	;@0B018
	mov	word ptr [bp-6], bx	;@0B01B
	add	word ptr [bp+6], 4	;@0B01E
	jmp	short @@34	;@0B022
@@33:	les	bx, dword ptr [bp-6]	;@0B024
	mov	al, byte ptr es:[bx]	;@0B027
	cbw	;@0B02A
	mov	dx, ax	;@0B02B
	inc	word ptr [bp-6]	;@0B02D
	mov	ah, 2	;@0B030
	int	21h	;@0B032
@@34:	les	bx, dword ptr [bp-6]	;@0B034
	cmp	byte ptr es:[bx], 0	;@0B037
	jne	@@33	;@0B03B
@@35:	inc	word ptr [bp+0Ah]	;@0B03D
@@36:	les	bx, dword ptr [bp+0Ah]	;@0B040
	cmp	byte ptr es:[bx], 0	;@0B043
	je	@@37	;@0B047
	jmp	@@1	;@0B049
@@37:	pop	si	;@0B04C
	mov	sp, bp	;@0B04D
	pop	bp	;@0B04F
	retf	8	;@0B050
RTL_ULDIV10:	xor	si, si	;@0B053
	xor	di, di	;@0B055
	mov	bx, 0Ah	;@0B057
	cmp	dx, bx	;@0B05A
	jae	@@1	;@0B05C
	div	bx	;@0B05E
	xchg	si, dx	;@0B060
	jmp	short @@5	;@0B062
@@1:	mov	cx, 20h	;@0B064
@@2:	shl	ax, 1	;@0B067
	rcl	dx, 1	;@0B069
	rcl	si, 1	;@0B06B
	rcl	di, 1	;@0B06D
	test	di, di	;@0B06F
	jne	@@3	;@0B071
	cmp	si, bx	;@0B073
	jb	@@4	;@0B075
@@3:	sub	si, bx	;@0B077
	sbb	di, 0	;@0B079
	inc	ax	;@0B07C
@@4:	loop	@@2	;@0B07D
@@5:	ret	;@0B07F
RTL_ULTOA_CORE:	mov	byte ptr es:[di], 0	;@0B080
	xor	bp, bp	;@0B084
@@1:	mov	bx, ax	;@0B086
	or	bx, dx	;@0B088
	je	@@2	;@0B08A
	push	di	;@0B08C
	call	RTL_ULDIV10	;@0B08D
	pop	di	;@0B090
	mov	bx, si	;@0B091
	add	bl, 30h	;@0B093
	mov	word ptr es:[di], bx	;@0B096
	inc	di	;@0B099
	inc	bp	;@0B09A
	jmp	@@1	;@0B09B
@@2:	or	bp, bp	;@0B09D
	jne	@@3	;@0B09F
	mov	word ptr es:[di], 30h	;@0B0A1
	inc	di	;@0B0A6
	inc	bp	;@0B0A7
@@3:	mov	bx, bp	;@0B0A8
	sub	di, bx	;@0B0AA
	dec	bx	;@0B0AC
@@4:	jle	@@5	;@0B0AD
	mov	al, byte ptr es:[di]	;@0B0AF
	mov	ah, byte ptr es:[bx+di]	;@0B0B2
	mov	byte ptr es:[di], ah	;@0B0B5
	mov	byte ptr es:[bx+di], al	;@0B0B8
	inc	di	;@0B0BB
	dec	bx	;@0B0BC
	dec	bx	;@0B0BD
	jmp	@@4	;@0B0BE
@@5:	ret	;@0B0C0
RTL_LTOA_CORE:	or	dx, dx	;@0B0C1
	jns	@@1	;@0B0C3
	mov	byte ptr es:[di], 2Dh	;@0B0C5
	inc	di	;@0B0C9
	not	dx	;@0B0CA
	not	ax	;@0B0CC
	add	ax, 1	;@0B0CE
	adc	dx, 0	;@0B0D1
@@1:	jmp	RTL_ULTOA_CORE	;@0B0D4
RTL_ULTOA10:	push	bp	;@0B0D6
	mov	bp, sp	;@0B0D7
	push	si	;@0B0D9
	push	di	;@0B0DA
	push	ds	;@0B0DB
	les	ax, dword ptr [bp+0Ah]	;@0B0DC
	mov	dx, es	;@0B0DF
	les	di, dword ptr [bp+6]	;@0B0E1
	call	RTL_ULTOA_CORE	;@0B0E4
	pop	ds	;@0B0E7
	pop	di	;@0B0E8
	pop	si	;@0B0E9
	pop	bp	;@0B0EA
	retf	8	;@0B0EB
RTL_LTOA10:	push	bp	;@0B0EE
	mov	bp, sp	;@0B0EF
	push	si	;@0B0F1
	push	di	;@0B0F2
	push	ds	;@0B0F3
	les	ax, dword ptr [bp+0Ah]	;@0B0F4
	mov	dx, es	;@0B0F7
	les	di, dword ptr [bp+6]	;@0B0F9
	call	RTL_LTOA_CORE	;@0B0FC
	pop	ds	;@0B0FF
	pop	di	;@0B100
	pop	si	;@0B101
	pop	bp	;@0B102
	retf	8	;@0B103
RTL_UTOA10:	push	bp	;@0B106
	mov	bp, sp	;@0B107
	push	si	;@0B109
	push	di	;@0B10A
	push	ds	;@0B10B
	xor	dx, dx	;@0B10C
	les	di, dword ptr [bp+6]	;@0B10E
	mov	ax, word ptr [bp+0Ah]	;@0B111
	call	RTL_ULTOA_CORE	;@0B114
	pop	ds	;@0B117
	pop	di	;@0B118
	pop	si	;@0B119
	pop	bp	;@0B11A
	retf	6	;@0B11B
RTL_ITOA10:	push	bp	;@0B11E
	mov	bp, sp	;@0B11F
	push	si	;@0B121
	push	di	;@0B122
	push	ds	;@0B123
	les	di, dword ptr [bp+6]	;@0B124
	mov	ax, word ptr [bp+0Ah]	;@0B127
	cwd	;@0B12A
	call	RTL_LTOA_CORE	;@0B12B
	pop	ds	;@0B12E
	pop	di	;@0B12F
	pop	si	;@0B130
	pop	bp	;@0B131
	retf	6	;@0B132
RTL_MEMSET:	push	bp	;@0B135
	mov	bp, sp	;@0B136
	push	si	;@0B138
	push	di	;@0B139
	les	di, dword ptr [bp+0Ah]	;@0B13A
	mov	cx, word ptr [bp+6]	;@0B13D
	mov	al, byte ptr [bp+8]	;@0B140
	mov	ah, al	;@0B143
	cld	;@0B145
	test	di, 1	;@0B146
	je	@@1	;@0B14A
	jcxz	@@2	;@0B14C
	stosb	;@0B14E
	dec	cx	;@0B14F
@@1:	shr	cx, 1	;@0B150
	rep stosw	;@0B152
	jae	@@2	;@0B154
	stosb	;@0B156
@@2:	mov	dx, word ptr [bp+0Ch]	;@0B157
	mov	ax, word ptr [bp+0Ah]	;@0B15A
	pop	di	;@0B15D
	pop	si	;@0B15E
	pop	bp	;@0B15F
	retf	8	;@0B160
RTL_SEARCHPATH:	push	bp	;@0B163
	mov	bp, sp	;@0B164
	sub	sp, 8	;@0B166
	xor	ax, ax	;@0B169
	push	ax	;@0B16B
	push	word ptr [bp+8]	;@0B16C
	push	word ptr [bp+6]	;@0B16F
	call	far ptr PM_0AAAC	;@0B172
	add	sp, 6	;@0B177
	cmp	ax, 0FFFFh	;@0B17A
	je	@@1	;@0B17D
	jmp	@@8	;@0B17F
@@1:	push	ds	;@0B182
	mov	ax, 5CAEh	;@0B183
	push	ax	;@0B186
	call	far ptr PM_0ABF8	;@0B187
	mov	word ptr [bp-2], dx	;@0B18C
	mov	word ptr [bp-4], ax	;@0B18F
	or	ax, dx	;@0B192
	jne	@@2	;@0B194
	jmp	@@7	;@0B196
@@2:	les	bx, dword ptr [bp-4]	;@0B199
	mov	word ptr [bp-6], es	;@0B19C
	mov	word ptr [bp-8], bx	;@0B19F
	jmp	short @@4	;@0B1A2
@@3:	inc	word ptr [bp-8]	;@0B1A4
@@4:	les	bx, dword ptr [bp-8]	;@0B1A7
	cmp	byte ptr es:[bx], 0	;@0B1AA
	je	@@5	;@0B1AE
	cmp	byte ptr es:[bx], 3Bh	;@0B1B0
	jne	@@3	;@0B1B4
@@5:	push	ds	;@0B1B6
	mov	ax, 8DEAh	;@0B1B7
	push	ax	;@0B1BA
	push	word ptr [bp-2]	;@0B1BB
	push	word ptr [bp-4]	;@0B1BE
	mov	ax, word ptr [bp-8]	;@0B1C1
	xor	dx, dx	;@0B1C4
	sub	ax, word ptr [bp-4]	;@0B1C6
	sbb	dx, 0	;@0B1C9
	push	ax	;@0B1CC
	call	far ptr PM_0B403	;@0B1CD
	mov	ax, word ptr [bp-8]	;@0B1D2
	xor	dx, dx	;@0B1D5
	sub	ax, word ptr [bp-4]	;@0B1D7
	sbb	dx, 0	;@0B1DA
	mov	bx, ax	;@0B1DD
	mov	byte ptr [bx-7216h], 0	;@0B1DF
	les	bx, dword ptr [bp-8]	;@0B1E4
	inc	bx	;@0B1E7
	mov	word ptr [bp-2], es	;@0B1E8
	mov	word ptr [bp-4], bx	;@0B1EB
	push	ds	;@0B1EE
	mov	ax, 8DEAh	;@0B1EF
	push	ax	;@0B1F2
	call	far ptr PM_0AE24	;@0B1F3
	mov	bx, ax	;@0B1F8
	add	bx, 8DE9h	;@0B1FA
	mov	ax, ds	;@0B1FE
	mov	es, ax	;@0B200
	mov	word ptr [bp-6], es	;@0B202
	mov	word ptr [bp-8], bx	;@0B205
	mov	ax, 8DEAh	;@0B208
	mov	dx, ds	;@0B20B
	cmp	ax, bx	;@0B20D
	jae	@@6	;@0B20F
	cmp	byte ptr es:[bx], 3Ah	;@0B211
	je	@@6	;@0B215
	cmp	byte ptr es:[bx], 2Fh	;@0B217
	je	@@6	;@0B21B
	cmp	byte ptr es:[bx], 5Ch	;@0B21D
	je	@@6	;@0B221
	push	ds	;@0B223
	mov	ax, 8DEAh	;@0B224
	push	ax	;@0B227
	push	ds	;@0B228
	mov	ax, 5CB3h	;@0B229
	push	ax	;@0B22C
	call	far ptr PM_0B458	;@0B22D
@@6:	push	ds	;@0B232
	mov	ax, 8DEAh	;@0B233
	push	ax	;@0B236
	push	word ptr [bp+8]	;@0B237
	push	word ptr [bp+6]	;@0B23A
	call	far ptr PM_0B458	;@0B23D
	xor	ax, ax	;@0B242
	push	ax	;@0B244
	push	ds	;@0B245
	mov	ax, 8DEAh	;@0B246
	push	ax	;@0B249
	call	far ptr PM_0AAAC	;@0B24A
	add	sp, 6	;@0B24F
	cmp	ax, 0FFFFh	;@0B252
	jne	@@9	;@0B255
	les	bx, dword ptr [bp-4]	;@0B257
	cmp	byte ptr es:[bx], 0	;@0B25A
	je	@@7	;@0B25E
	jmp	@@2	;@0B260
@@7:	xor	dx, dx	;@0B263
	mov	ax, dx	;@0B265
	jmp	short @@10	;@0B267
@@8:	push	ds	;@0B269
	mov	ax, 8DEAh	;@0B26A
	push	ax	;@0B26D
	push	word ptr [bp+8]	;@0B26E
	push	word ptr [bp+6]	;@0B271
	call	far ptr PM_0B384	;@0B274
@@9:	mov	ax, 8DEAh	;@0B279
	mov	dx, ds	;@0B27C
@@10:	mov	sp, bp	;@0B27E
	pop	bp	;@0B280
	retf	4	;@0B281
STRING_COPY:	push	bp	;@0B284
	mov	bp, sp	;@0B285
	push	word ptr [bp+0Ch]	;@0B287
	push	word ptr [bp+0Ah]	;@0B28A
	push	word ptr [bp+8]	;@0B28D
	push	word ptr [bp+6]	;@0B290
	push	word ptr [bp+8]	;@0B293
	push	word ptr [bp+6]	;@0B296
	call	far ptr PM_0AE24	;@0B299
	inc	ax	;@0B29E
	push	ax	;@0B29F
	call	far ptr PM_0B403	;@0B2A0
	mov	dx, word ptr [bp+0Ch]	;@0B2A5
	mov	ax, word ptr [bp+0Ah]	;@0B2A8
	pop	bp	;@0B2AB
	retf	8	;@0B2AC
RTL_STRNCPY:	push	bp	;@0B2AF
	mov	bp, sp	;@0B2B0
	push	si	;@0B2B2
	push	di	;@0B2B3
	mov	di, word ptr [bp+6]	;@0B2B4
	push	word ptr [bp+0Ah]	;@0B2B7
	push	word ptr [bp+8]	;@0B2BA
	call	far ptr PM_0AE24	;@0B2BD
	mov	si, ax	;@0B2C2
	cmp	si, di	;@0B2C4
	jbe	@@1	;@0B2C6
	mov	si, di	;@0B2C8
@@1:	push	word ptr [bp+0Eh]	;@0B2CA
	push	word ptr [bp+0Ch]	;@0B2CD
	push	word ptr [bp+0Ah]	;@0B2D0
	push	word ptr [bp+8]	;@0B2D3
	push	si	;@0B2D6
	call	far ptr PM_0B403	;@0B2D7
	cmp	si, di	;@0B2DC
	jae	@@2	;@0B2DE
	mov	dx, word ptr [bp+0Eh]	;@0B2E0
	mov	ax, word ptr [bp+0Ch]	;@0B2E3
	add	ax, si	;@0B2E6
	push	dx	;@0B2E8
	push	ax	;@0B2E9
	xor	ax, ax	;@0B2EA
	push	ax	;@0B2EC
	mov	ax, di	;@0B2ED
	sub	ax, si	;@0B2EF
	push	ax	;@0B2F1
	call	far ptr PM_0B235	;@0B2F2
@@2:	mov	dx, word ptr [bp+0Eh]	;@0B2F7
	mov	ax, word ptr [bp+0Ch]	;@0B2FA
	pop	di	;@0B2FD
	pop	si	;@0B2FE
	pop	bp	;@0B2FF
	retf	0Ah	;@0B300
RTL_MEMMOVE:	push	bp	;@0B303
	mov	bp, sp	;@0B304
	push	si	;@0B306
	push	di	;@0B307
	push	ds	;@0B308
	mov	dx, word ptr [bp+0Ah]	;@0B309
	mov	ax, word ptr [bp+8]	;@0B30C
	cmp	dx, word ptr [bp+0Eh]	;@0B30F
	ja	@@2	;@0B312
	jb	@@1	;@0B314
	cmp	ax, word ptr [bp+0Ch]	;@0B316
	jae	@@2	;@0B319
@@1:	std	;@0B31B
	mov	ax, 1	;@0B31C
	jmp	short @@3	;@0B31F
@@2:	cld	;@0B321
	xor	ax, ax	;@0B322
@@3:	lds	si, dword ptr [bp+8]	;@0B324
	les	di, dword ptr [bp+0Ch]	;@0B327
	mov	cx, word ptr [bp+6]	;@0B32A
	or	ax, ax	;@0B32D
	je	@@4	;@0B32F
	add	si, cx	;@0B331
	dec	si	;@0B333
	add	di, cx	;@0B334
	dec	di	;@0B336
@@4:	test	di, 1	;@0B337
	je	@@5	;@0B33B
	jcxz	@@6	;@0B33D
	movsb	;@0B33F
	dec	cx	;@0B340
@@5:	sub	si, ax	;@0B341
	sub	di, ax	;@0B343
	shr	cx, 1	;@0B345
	rep movsw	;@0B347
	jae	@@6	;@0B349
	add	si, ax	;@0B34B
	add	di, ax	;@0B34D
	movsb	;@0B34F
@@6:	cld	;@0B350
	pop	ds	;@0B351
	pop	di	;@0B352
	pop	si	;@0B353
	pop	bp	;@0B354
	retf	0Ah	;@0B355
STRING_APPEND:	push	bp	;@0B358
	mov	bp, sp	;@0B359
	push	word ptr [bp+0Ch]	;@0B35B
	push	word ptr [bp+0Ah]	;@0B35E
	call	far ptr PM_0AE24	;@0B361
	mov	cx, word ptr [bp+0Ch]	;@0B366
	mov	bx, word ptr [bp+0Ah]	;@0B369
	add	bx, ax	;@0B36C
	push	cx	;@0B36E
	push	bx	;@0B36F
	push	word ptr [bp+8]	;@0B370
	push	word ptr [bp+6]	;@0B373
	push	word ptr [bp+8]	;@0B376
	push	word ptr [bp+6]	;@0B379
	call	far ptr PM_0AE24	;@0B37C
Y0ADB0	ends

Y0B380	segment byte public 'CODE'
	assume	cs:C0B380
	db	40h, 50h, 9Ah, 3, 0, 0EFh, 2, 8Bh, 56h, 0Ch, 8Bh, 46h, 0Ah, 5Dh	;@0B381
	db	0CAh, 8, 0
STRING_APPEND_N:	push	bp	;@0B392
	mov	bp, sp	;@0B393
	push	si	;@0B395
	push	di	;@0B396
	push	word ptr [bp+0Eh]	;@0B397
	push	word ptr [bp+0Ch]	;@0B39A
	call	far ptr PM_0AE24	;@0B39D
	mov	di, ax	;@0B3A2
	push	word ptr [bp+0Ah]	;@0B3A4
	push	word ptr [bp+8]	;@0B3A7
	call	far ptr PM_0AE24	;@0B3AA
	mov	si, ax	;@0B3AF
	cmp	si, word ptr [bp+6]	;@0B3B1
	jbe	@@1	;@0B3B4
	mov	si, word ptr [bp+6]	;@0B3B6
@@1:	mov	dx, word ptr [bp+0Eh]	;@0B3B9
	mov	ax, word ptr [bp+0Ch]	;@0B3BC
	add	ax, di	;@0B3BF
	push	dx	;@0B3C1
	push	ax	;@0B3C2
	push	word ptr [bp+0Ah]	;@0B3C3
	push	word ptr [bp+8]	;@0B3C6
	push	si	;@0B3C9
	call	far ptr PM_0B403	;@0B3CA
	mov	ax, di	;@0B3CF
	add	ax, si	;@0B3D1
	les	bx, dword ptr [bp+0Ch]	;@0B3D3
	add	bx, ax	;@0B3D6
	mov	byte ptr es:[bx], 0	;@0B3D8
	mov	dx, word ptr [bp+0Eh]	;@0B3DC
	mov	ax, word ptr [bp+0Ch]	;@0B3DF
	pop	di	;@0B3E2
	pop	si	;@0B3E3
	pop	bp	;@0B3E4
	retf	0Ah	;@0B3E5
	db	8 dup (0)	;@0B3E8
BCC_SEG_46:	push	si	;@0B3F0
	inc	sp	;@0B3F1
	dec	cx	;@0B3F2
	push	bx	;@0B3F3
	dec	bx	;@0B3F4
	add	byte ptr [bx+si], al	;@0B3F5
	add	byte ptr [bx+si], al	;@0B3F7
	add	byte ptr [bx+si], al	;@0B3F9
	add	byte ptr [bx+si], al	;@0B3FB
	add	byte ptr [bx+si], al	;@0B3FD
	add	byte ptr [bx+si], al	;@0B3FF
Y0B380	ends

Y0B400	segment byte public 'CODE'
	assume	cs:C0B400
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0FFh, 0FFh	;@0B401
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
Y0B400	ends

Y0B450	segment byte public 'CODE'
	assume	cs:C0B450
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@0B450
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0FFh, 0FFh, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0A0h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 93h, 0, 0, 0, 0, 0, 0, 0, 93h
	db	0, 0, 0FFh, 0FFh, 0, 0, 0, 92h, 0, 0, 0FFh, 0FFh, 0, 0, 0, 92h
	db	0, 0, 0, 0, 0, 0, 0, 93h, 0, 0, 0, 0, 0, 0, 0, 93h, 0, 0, 0, 0
	db	0
Y0B450	ends

Y0B4F0	segment byte public 'CODE'
	assume	cs:C0B4F0
	db	0, 0, 0E9h, 4Eh, 3Fh, 0, 16h, 52h, 84h, 'Q6R', 16h, 'R-R', 0Eh	;@0B4F0
	db	50h, 0CFh, 4Fh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 80h, 2, 1Fh
	db	0, 0Ch, 0, 8Fh, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
BCC_SEG_50:	add	byte ptr [bx+si], al	;@0B5E0
	add	byte ptr [bx+si], al	;@0B5E2
	add	byte ptr [bx+si], al	;@0B5E4
	add	byte ptr [bx+si], al	;@0B5E6
	add	byte ptr [bx+si], al	;@0B5E8
	add	byte ptr [bx+si], al	;@0B5EA
	add	byte ptr [bx+si], al	;@0B5EC
	add	byte ptr [bx+si], al	;@0B5EE
	add	byte ptr [bx+si], al	;@0B5F0
	push	si	;@0B5F2
	inc	sp	;@0B5F3
	dec	cx	;@0B5F4
	push	bx	;@0B5F5
	dec	bx	;@0B5F6
	and	byte ptr [bp+41h], al	;@0B5F7
	dec	bx	;@0B5FA
	inc	bp	;@0B5FB
	add	byte ptr [bx+si], al	;@0B5FC
	add	byte ptr [bx+si], al	;@0B5FE
	add	byte ptr [bx+si], al	;@0B600
	add	byte ptr [bx+si], al	;@0B602
	add	byte ptr [bx+si], al	;@0B604
	add	byte ptr [bx+si], al	;@0B606
	add	byte ptr [bx+si], al	;@0B608
	add	byte ptr [bx+si], al	;@0B60A
	add	byte ptr [bx+si], al	;@0B60C
	add	byte ptr [bx+si], al	;@0B60E
	add	byte ptr [bx+si], al	;@0B610
	add	byte ptr [bx+si], al	;@0B612
	add	byte ptr [bx+si], al	;@0B614
	add	byte ptr [bx+di], al	;@0B616
	add	byte ptr [bx+si], al	;@0B618
	add	byte ptr [bx+si], al	;@0B61A
	add	byte ptr [bx+si], al	;@0B61C
	add	byte ptr ds:[2EFFh], ch	;@0B61E
	das	;@0B622
	add	byte ptr [bx+si], al	;@0B623
	add	byte ptr [bx+si], al	;@0B625
	add	byte ptr [bx+si], al	;@0B627
	add	byte ptr [bx+si], al	;@0B629
	add	byte ptr [bx+si], al	;@0B62B
	add	byte ptr [bx+si], al	;@0B62D
	add	byte ptr [bx], bl	;@0B62F
	add	byte ptr [bx+si], bl	;@0B631
	add	al, 1	;@0B633
	add	byte ptr [bx+si], al	;@0B635
	add	byte ptr [bx], ch	;@0B637
	add	byte ptr [bx], bh	;@0B639
	add	ax, 1	;@0B63B
	or	byte ptr [bx+si], al	;@0B63E
	aas	;@0B640
	add	byte ptr [bp+52h], dh	;@0B641
	add	word ptr [bx+si], ax	;@0B644
	db	0Fh, 0, 4Fh, 0	; str word ptr [bx]	;@0B646
	loopne	@@1	;@0B64A
@@1:	add	word ptr [bx+si], ax	;@0B64C
	push	es	;@0B64E
	db	0, 5Fh, 0	; add byte ptr [bx], bl	;@0B64F
	fild	word ptr [bx+di]	;@0B652
	add	word ptr [bx+si], ax	;@0B654
	add	byte ptr [bx+si], al	;@0B656
	outsw	;@0B658
	db	0, 0D4h	; add ah, dl	;@0B659
	add	word ptr [bx+di], ax	;@0B65B
	add	byte ptr [bx], cl	;@0B65D
	db	0, 7Fh, 0	; add byte ptr [bx], bh	;@0B65F
	pop	bx	;@0B662
	add	word ptr [bx+di], ax	;@0B663
	add	byte ptr [si], al	;@0B665
	add	byte ptr [bx-1A00h], cl	;@0B667
	pop	ss	;@0B66B
	add	word ptr [bx+si], ax	;@0B66C
	or	ax, word ptr [bx+si]	;@0B66E
	lahf	;@0B670
	add	byte ptr [di+11Fh], bh	;@0B671
	add	byte ptr ds:[0AF00h], al	;@0B675
	add	byte ptr [bp+106h], ah	;@0B679
	add	byte ptr [di], cl	;@0B67D
	add	byte ptr [bx+7800h], bh	;@0B67F
	add	byte ptr [bx+di], al	;@0B683
	add	byte ptr ds:[0CF00h], al	;@0B685
	db	0, 0D8h	; add al, bl	;@0B689
	add	word ptr [bx+di], ax	;@0B68B
	add	byte ptr [bx+si], cl	;@0B68D
	db	0, 0DFh	; add bh, bl	;@0B68F
	db	0, 0CEh	; add dh, cl	;@0B691
	add	word ptr [bx+di], ax	;@0B693
	add	byte ptr [bx+si], cl	;@0B695
	db	0, 0EFh	; add bh, ch	;@0B697
	add	byte ptr [bp+si+100h], cl	;@0B699
	add	byte ptr ds:[0FF00h], cl	;@0B69D
Y0B4F0	ends

Y0B6A0	segment byte public 'CODE'
	assume	cs:C0B6A0
	db	0, 2Bh, 1, 1, 0, 0Ah, 0, 0Fh, 1, 0B5h, 0, 1, 0, 0Bh, 0, 1Fh, 1	;@0B6A1
	db	61h, 0, 1, 0, 5, 0, 3Fh, 1, 0Dh, 0, 1, 0, 1, 0
Y0B6A0	ends

Y0B6C0	segment byte public 'CODE'
	assume	cs:C0B6C0
	db	3Fh, 1, 27h, 0, 1, 0, 0Dh, 0, 4Fh, 1, 0B9h, 2, 1, 0, 7, 0	;@0B6C0
Y0B6C0	ends

Y0B6D0	segment byte public 'CODE'
	assume	cs:C0B6D0
	db	5Fh, 1, 7Ch, 0, 1, 0, 9, 0, 6Fh, 1, 36h, 0, 1, 0, 0Ch, 0	;@0B6D0
Y0B6D0	ends

Y0B6E0	segment byte public 'CODE'
	assume	cs:C0B6E0
	db	7Fh, 1, 24h, 0, 1, 0, 6, 0, 8Fh, 1, 23h, 0, 1, 0, 4, 0, 0AFh, 1	;@0B6E0
	db	3, 0, 1, 0, 3, 0, 0AFh, 1, 64h, 0, 1, 0, 3, 0, 0BFh, 1, 5Eh, 0
	db	1, 0, 4, 0, 0CFh, 1, 38h, 0, 1, 0, 0Eh, 0, 0DFh, 1, 9Bh, 0, 1
	db	0, 8, 0, 0EFh, 1, 30h, 0, 1, 0, 0Bh, 0, 0FFh, 1, 23h, 0, 1, 0
	db	0, 0, 0Fh, 2, 22h, 0, 1, 0, 3, 0
Y0B6E0	ends

Y0B730	segment byte public 'CODE'
	assume	cs:C0B730
	db	1Fh, 2, 22h, 0, 1, 0, 2, 0, 2Fh, 2, 89h, 0, 1, 0, 2, 0, 3Fh, 2	;@0B730
	db	2Ah, 0, 1, 0, 9, 0, 4Fh, 2, 74h, 0, 1, 0, 0Ah, 0, 5Fh, 2, 1Fh
	db	0, 1, 0, 4, 0, 6Fh, 2, 57h, 0, 1, 0, 0Fh, 0, 7Fh, 2, 2Dh, 0, 1
	db	0, 7, 0, 8Fh, 2, 2Dh, 0, 1, 0, 0Dh, 0, 9Fh, 2, 93h, 2, 1, 0, 0Dh
	db	0, 0AFh, 2, 0E5h, 0, 1, 0, 3, 0, 0BFh, 2, 33h, 0, 1, 0, 5, 0, 0CFh
	db	2, 24h, 1, 1, 0, 3, 0, 0DFh, 2, 83h, 0, 1, 0, 4, 0, 0EFh, 2, 58h
	db	0, 1, 0, 3, 0, 0FFh, 2, 98h, 0, 1, 0, 8, 0, 17h, 3, 0, 0, 0, 0
	db	0, 0, 17h, 3, 30h, 8, 0, 0, 0, 0, 27h, 3, 0FFh, 0FFh, 4, 0, 0
	db	0, 37h, 3, 0FFh, 0FFh, 4, 0, 0, 0, 47h, 3, 0FFh, 0FFh, 4, 0, 0
	db	0, 67h, 3, 0FFh, 0FFh, 4, 0, 0, 0, 67h, 3, 0FFh, 0FFh, 4, 0, 0
	db	0, 77h, 3, 0FFh, 0FFh, 4, 0, 0, 0, 8Fh, 3, 10h, 0, 1, 0, 0, 0
	db	9Fh, 3, 43h, 0, 3, 0, 0, 0, 0AFh, 3, 9Dh, 0, 3, 0, 0, 0, 0BFh
	db	3, 9Dh, 0, 3, 0, 0, 0, 0CFh, 3, 2Fh, 0, 3, 0, 0, 0, 0DFh, 3, 6Bh
	db	0, 3, 0, 0, 0, 0EFh, 3, 2Fh, 0, 3, 0, 0, 0, 0FFh, 3, 3Eh, 0, 3
	db	0, 0, 0, 0Fh, 4, 66h, 0, 3, 0, 0, 0, 1Fh, 4, 39h, 0, 3, 0, 0, 0
	db	2Fh, 4, 25h, 0, 3, 0, 0, 0, 3Fh, 4, 34h, 0, 3, 0, 0, 0, 4Fh, 4
	db	2Fh, 0, 3, 0, 0, 0, 5Fh, 4, 25h, 0, 3, 0, 0, 0, 6Fh, 4, 2Ah, 0
	db	3, 0, 0, 0, 7Fh, 4, 39h, 0, 3, 0, 0, 0, 8Fh, 4, 0F7h, 0, 3, 0
	db	0, 0, 9Fh, 4, 48h, 0, 3, 0, 0, 0, 0AFh, 4, 39h, 0, 3, 0, 0, 0
	db	0BFh, 4, 48h, 0, 3, 0, 0, 0, 0CFh, 4, 34h, 0, 3, 0, 0, 0, 0DFh
	db	4, 39h, 0, 3, 0, 0, 0, 0EFh, 4, 48h, 0, 3, 0, 0, 0, 0FFh, 4, 25h
	db	0, 3, 0, 0, 0, 0Fh, 5, 2Ah, 0, 3, 0, 0, 0, 1Fh, 5, 2Ah, 0, 3, 0
	db	0, 0, 2Fh, 5, 57h, 0, 3, 0, 0, 0, 3Fh, 5, 2Ah, 0, 3, 0, 0, 0, 4Fh
	db	5, 39h, 0, 3, 0, 0, 0, 5Fh, 5, 5Ch, 0, 3, 0, 0, 0, 6Fh, 5, 43h
	db	0, 3, 0, 0, 0, 7Fh, 5, 39h, 0, 3, 0, 0, 0, 8Fh, 5, 2Fh, 0, 3, 0
	db	0, 0, 9Fh, 5, 34h, 0, 3, 0, 0, 0, 0AFh, 5, 52h, 0, 3, 0, 0, 0
	db	0BFh, 5, 3Eh, 0, 3, 0, 0, 0, 0CFh, 5, 0D9h, 0, 3, 0, 0, 0, 0DFh
	db	5, 39h, 0, 3, 0, 0, 0, 0EFh, 5, 39h, 0, 3, 0, 0, 0, 0FFh, 5, 20h
	db	0, 3, 0, 0, 0, 0Fh, 6, 20h, 0, 3, 0, 0, 0, 1Fh, 6, 2Fh, 0, 3, 0
	db	0, 0, 2Fh, 6, 34h, 0, 3, 0, 0, 0, 3Fh, 6, 25h, 0, 3, 0, 0, 0, 4Fh
	db	6, 7Ah, 0, 3, 0, 0, 0, 5Fh, 6, 34h, 0, 3, 0, 0, 0, 6Fh, 6, 0E3h
	db	0, 3, 0, 0, 0, 7Fh, 6, 2Fh, 0, 3, 0, 0, 0, 8Fh, 6, 57h, 0, 3, 0
	db	0, 0, 9Fh, 6, 25h, 0, 3, 0, 0, 0, 0AFh, 6, 57h, 0, 3, 0, 0, 0
	db	0BFh, 6, 6Bh, 0, 3, 0, 0, 0, 0CFh, 6, 5Ch, 0, 3, 0, 0, 0, 0DFh
	db	6, 39h, 0, 3, 0, 0, 0, 0EFh, 6, 48h, 0, 3, 0, 0, 0, 0FFh, 6, 4Dh
	db	0, 3, 0, 0, 0, 0Fh, 7, 25h, 0, 3, 0, 0, 0, 1Fh, 7, 25h, 0, 3, 0
	db	0, 0, 2Fh, 7, 25h, 0, 3, 0, 0, 0, 3Fh, 7, 2Fh, 0, 3, 0, 0, 0, 4Fh
	db	7, 2Ah, 0, 3, 0, 0, 0, 5Fh, 7, 48h, 0, 3, 0, 0, 0, 6Fh, 7, 39h
	db	0, 3, 0, 0, 0, 7Fh, 7, 43h, 0, 3, 0, 0, 0, 8Fh, 7, 48h, 0, 3, 0
	db	0, 0, 9Fh, 7, 84h, 0, 3, 0, 0, 0, 0AFh, 7, 39h, 0, 3, 0, 0, 0
	db	0BFh, 7, 48h, 0, 3, 0, 0, 0, 0CFh, 7, 25h, 0, 3, 0, 0, 0, 0DFh
	db	7, 39h, 0, 3, 0, 0, 0, 0EFh, 7, 2Ah, 0, 3, 0, 0, 0, 0FFh, 7, 2Fh
	db	0, 3, 0, 0, 0, 0Fh, 8, 57h, 0, 3, 0, 0, 0, 1Fh, 8, 66h, 0, 3, 0
	db	0, 0, 2Fh, 8, 2Ah, 0, 3, 0, 0, 0, 3Fh, 8, 39h, 0, 3, 0, 0, 0, 4Fh
	db	8, 93h, 0, 3, 0, 0, 0, 5Fh, 8, 2Fh, 0, 3, 0, 0, 0, 6Fh, 8, 6Bh
	db	0, 3, 0, 0, 0, 7Fh, 8, 4Dh, 0, 3, 0, 0, 0, 8Fh, 8, 25h, 0, 3, 0
	db	0, 0, 9Fh, 8, 84h, 0, 3, 0, 0, 0, 0AFh, 8, 3Eh, 0, 3, 0, 0, 0
	db	0BFh, 8, 25h, 0, 3, 0, 0, 0, 0CFh, 8, 2Fh, 0, 3, 0, 0, 0, 0DFh
	db	8, 25h, 0, 3, 0, 0, 0, 0EFh, 8, 20h, 0, 3, 0, 0, 0, 0FFh, 8, 61h
	db	0, 3, 0, 0, 0, 0Fh, 9, 20h, 0, 3, 0, 0, 0, 1Fh, 9, 6Bh, 0, 3, 0
	db	0, 0, 2Fh, 9, 6Bh, 0, 3, 0, 0, 0, 3Fh, 9, 84h, 0, 3, 0, 0, 0, 4Fh
	db	9, 39h, 0, 3, 0, 0, 0, 5Fh, 9, 57h, 0, 3, 0, 0, 0, 6Fh, 9, 2Fh
	db	0, 3, 0, 0, 0, 7Fh, 9, 20h, 0, 3, 0, 0, 0, 8Fh, 9, 2Fh, 0, 3, 0
	db	0, 0, 9Fh, 9, 2Ah, 0, 3, 0, 0, 0, 0AFh, 9, 6Bh, 0, 3, 0, 0, 0
	db	0BFh, 9, 25h, 0, 3, 0, 0, 0, 0CFh, 9, 61h, 0, 3, 0, 0, 0, 0DFh
	db	9, 2Fh, 0, 3, 0, 0, 0, 0EFh, 9, 34h, 0, 3, 0, 0, 0, 0FFh, 9, 84h
	db	0, 3, 0, 0, 0, 0Fh, 0Ah, 3Eh, 0, 3, 0, 0, 0, 1Fh, 0Ah, 34h, 0
	db	3, 0, 0, 0, 2Fh, 0Ah, 61h, 0, 3, 0, 0, 0, 3Fh, 0Ah, 25h, 0, 3
	db	0, 0, 0, 4Fh, 0Ah, 25h, 0, 3, 0, 0, 0, 5Fh, 0Ah, 25h, 0, 3, 0
	db	0, 0, 6Fh, 0Ah, 43h, 0, 3, 0, 0, 0, 7Fh, 0Ah, 52h, 0, 3, 0, 0
	db	0, 8Fh, 0Ah, 2Ah, 0, 3, 0, 0, 0, 9Fh, 0Ah, 48h, 0, 3, 0, 0, 0
	db	0AFh, 0Ah, 2Fh, 0, 3, 0, 0, 0, 0BFh, 0Ah, 2Fh, 0, 3, 0, 0, 0, 0CFh
	db	0Ah, 39h, 0, 3, 0, 0, 0, 0DFh, 0Ah, 25h, 0, 3, 0, 0, 0, 0EFh, 0Ah
	db	25h, 0, 3, 0, 0, 0, 0FFh, 0Ah, 20h, 0, 3, 0, 0, 0, 0Fh, 0Bh, 25h
	db	0, 3, 0, 0, 0, 1Fh, 0Bh, 2Ah, 0, 3, 0, 0, 0, 2Fh, 0Bh, 39h, 0
	db	3, 0, 0, 0, 3Fh, 0Bh, 25h, 0, 3, 0, 0, 0, 4Fh, 0Bh, 84h, 0, 3
	db	0, 0, 0, 5Fh, 0Bh, 61h, 0, 3, 0, 0, 0, 6Fh, 0Bh, 2Ah, 0, 3, 0
	db	0, 0, 7Fh, 0Bh, 3Eh, 0, 3, 0, 0, 0, 87h, 0Bh, 4, 0A0h, 0, 0, 0
	db	0, 97h, 0Bh, 5, 0, 4, 0, 6, 0, 0A7h, 0Bh, 9, 0, 4, 0, 0Ah, 0, 0B7h
	db	0Bh, 0FFh, 0FFh, 4, 0, 0, 0, 0CFh, 0Bh, 4, 0, 1, 0, 4, 0, 'bccx.exe'
	db	0, 0, 0, 62h, 1Eh, 1, 0C7h, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 70h, 34h, 0, 0, 0A9h, 18h, 2Ah
	db	1, 7, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
DECLARE_VARIABLE:	int	3Fh	;@0BC50
	dw	930h	;@0BC52
	db	0
DECLARE_FUNCTION:	int	3Fh	;@0BC55
	dw	687h	;@0BC57
	db	0
SET_FUNCTION_SYMBOL_TYPE:	int	3Fh	;@0BC5A
	dw	31Eh	;@0BC5C
	db	0
PARSE_EXTERNAL_DECLARATIONS:	int	3Fh	;@0BC5F
	dw	17BFh	;@0BC61
	db	0
PARSE_DECL_INITIALIZER:	int	3Fh	;@0BC64
	dw	1125h	;@0BC66
	db	0
MERGE_FUNCTION_DECLARATION:	int	3Fh	;@0BC69
	dw	435h	;@0BC6B
	db	0
DECLARE_TYPEDEF:	int	3Fh	;@0BC6E
	dw	784h	;@0BC70
	db	0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0CDh, 3Fh, 0, 0, 50h, 4Eh	;@0BC73
	db	0, 0, 33h, 5, 20h, 0, 19h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0
IS_BASED_NEAR_PTR:	int	3Fh	;@0BCA0
	dw	271h	;@0BCA2
	db	0
STRING_LITERAL_STORAGE:	int	3Fh	;@0BCA5
	dw	3B9h	;@0BCA7
	db	0
STORAGE_INTRINSIC_NUMBER:	int	3Fh	;@0BCAA
	dw	0	;@0BCAC
	db	0
SET_STORAGE_SEGMENT_FLAG_8:	int	3Fh	;@0BCAF
	dw	203h	;@0BCB1
	db	0
STORAGE_SEGMENT:	int	3Fh	;@0BCB4
	dw	2Ah	;@0BCB6
	db	0
STORAGE_TYPE_CLASS:	int	3Fh	;@0BCB9
	dw	0D7h	;@0BCBB
	db	0
DECLARE_RUNTIME_SYMBOL:	int	3Fh	;@0BCBE
	dw	31Bh	;@0BCC0
	db	0
BASIC_TYPE_FOR_KIND:	int	3Fh	;@0BCC3
	dw	2EBh	;@0BCC5
	db	0
TEMP_STORAGE_FOR_TYPE:	int	3Fh	;@0BCC8
	dw	514h	;@0BCCA
	db	0
STORAGE_IDENTITY:	int	3Fh	;@0BCCD
	dw	529h	;@0BCCF
	db	0
SET_STORAGE_FLAG_20:	int	3Fh	;@0BCD2
	dw	177h	;@0BCD4
	db	0
TYPE_CLASS_BYTE:	int	3Fh	;@0BCD7
	dw	75h	;@0BCD9
	db	0
STORAGE_FIRST_WORD:	int	3Fh	;@0BCDC
	dw	14Fh	;@0BCDE
	db	0
TYPE_ATTR_BYTE_0B:	int	3Fh	;@0BCE1
	dw	2C8h	;@0BCE3
	db	0
SET_STORAGE_ARG_COUNT:	int	3Fh	;@0BCE6
	dw	1A5h	;@0BCE8
	db	0
NEAR_PTR_SUBKIND:	int	3Fh	;@0BCEB
	dw	295h	;@0BCED
	db	0
TYPE_ATTR_BYTE_0C:	int	3Fh	;@0BCF0
	dw	2B4h	;@0BCF2
	db	0
PARAMETER_COUNT:	int	3Fh	;@0BCF5
	dw	3C7h	;@0BCF7
	db	0
IS_STRING_LITERAL_STORAGE:	int	3Fh	;@0BCFA
	dw	39Dh	;@0BCFC
	db	0
SET_STORAGE_SEGMENT:	int	3Fh	;@0BCFF
	dw	1D4h	;@0BD01
	db	0
SET_STORAGE_FIRST_WORD:	int	3Fh	;@0BD04
	dw	244h	;@0BD06
	db	0
SYMBOL_CATEGORY:	int	3Fh	;@0BD09
	dw	54h	;@0BD0B
	db	0
SYMBOL_TYPE_OF_STORAGE:	int	3Fh	;@0BD0E
	dw	302h	;@0BD10
	db	0
STORAGE_TYPE_SIZE:	int	3Fh	;@0BD13
	dw	2DCh	;@0BD15
	db	0
MAKE_ADDRESS_OF_TYPED:	int	3Fh	;@0BD18
	dw	45Fh	;@0BD1A
	db	0
	db	0, 0, 0	;@0BD1D
Y0B730	ends

Y0BD20	segment byte public 'CODE'
	assume	cs:C0BD20
	db	0CDh, 3Fh, 0, 0, 0B0h, 53h, 0, 0, 2Ch, 6, 80h, 0, 19h, 0, 0, 0	;@0BD20
Y0BD20	ends
	end
