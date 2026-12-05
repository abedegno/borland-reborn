	.286p
	locals
	public	L0B040
C0AE30	group	Y0AE30
C0AE80	group	Y0AE80
C0AEA0	group	Y0AEA0
C0AEC0	group	Y0AEC0
C0B150	group	Y0B150
C0B230	group	Y0B230
C0B260	group	Y0B260
C0B380	group	Y0B380
C0B400	group	Y0B400
C0B450	group	Y0B450
C0B4F0	group	Y0B4F0
C0B6A0	group	Y0B6A0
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
	extrn	L181B0:byte

Y0AE30	segment byte public 'CODE'
	assume	cs:C0AE30
	db	46h, 0FCh, 89h, 5Eh, 0FAh, 0FFh, 4Eh, 0FAh, 8Bh, 5Eh, 0FAh, 26h	;@0AE30
	db	0C6h, 7, 0, 0C4h, 5Eh, 0Ah, 26h, 80h, '?lu', 6, 0FFh, 46h, 0Ah
	db	0BEh, 1, 0, 0C4h, 5Eh, 0Ah, 26h, 8Ah, 7, 98h, 3Dh, 73h, 0, 75h
	db	3, 0E9h, 0B5h, 1, 7Fh, 10h, 3Dh, 63h, 0, 75h, 3, 0E9h, 9Bh, 1
	db	3Dh, 64h, 0, 74h, 0Eh, 0E9h, 0DDh, 1, 3Dh, 78h, 0, 75h, 3, 0E9h
	db	1, 1, 0E9h, 0D2h, 1, 0Bh, 0F6h, 74h, 16h, 0C4h, 5Eh
Y0AE30	ends

Y0AE80	segment byte public 'CODE'
	assume	cs:C0AE80
	db	6, 26h, 8Bh, 57h, 2, 26h, 8Bh, 7, 89h, 56h, 0ECh, 89h, 46h, 0EAh	;@0AE80
	db	83h, 46h, 6, 4, 0EBh, 11h, 0C4h, 5Eh, 6, 26h, 8Bh, 7, 99h, 89h
	db	56h, 0ECh, 89h, 46h
Y0AE80	ends

Y0AEA0	segment byte public 'CODE'
	assume	cs:C0AEA0
	db	0EAh, 83h, 46h, 6, 2, 81h, 7Eh, 0ECh, 0, 80h, 75h, 11h, 83h, 7Eh	;@0AEA0
	db	0EAh, 0, 75h, 0Bh, 8Ch, 5Eh, 0FCh, 0C7h, 46h, 0FAh, 0A2h, 5Ch
	db	0E9h, 84h, 0, 8Bh, 46h, 0EAh
Y0AEA0	ends

Y0AEC0	segment byte public 'CODE'
	assume	cs:C0AEC0
	db	0Bh, 46h, 0ECh, 75h, 0Ah, 0BAh, 30h, 0, 0B4h, 2, 0CDh, 21h, 0E9h	;@0AEC0
	db	6Eh, 1, 83h, 7Eh, 0ECh, 0, 7Fh, 22h, 7Ch, 6, 83h, 7Eh, 0EAh, 0
	db	73h, 1Ah, 0C7h, 46h, 0FEh, 1, 0, 8Bh, 56h, 0ECh, 8Bh, 46h, 0EAh
	db	0F7h, 0DAh, 0F7h, 0D8h, 83h, 0DAh, 0, 89h, 56h, 0ECh, 89h, 46h
	db	0EAh, 0EBh, 3Ch, 0C7h, 46h, 0FEh, 0, 0, 0EBh, 35h, 0FFh, 4Eh, 0FAh
	db	33h, 0D2h, 0B8h, 0Ah, 0, 52h, 50h, 0FFh, 76h, 0ECh, 0FFh, 76h
	db	0EAh, 9Ah, 0D2h, 2, 1Fh, 0, 4, 30h, 0C4h, 5Eh, 0FAh, 26h, 88h
	db	7, 33h, 0D2h, 0B8h, 0Ah, 0, 52h, 50h, 0FFh, 76h, 0ECh, 0FFh, 76h
	db	0EAh, 9Ah, 0C9h, 2, 1Fh, 0, 89h, 56h, 0ECh, 89h, 46h, 0EAh, 8Bh
	db	46h, 0EAh, 0Bh, 46h, 0ECh, 75h, 0C3h, 83h, 7Eh, 0FEh, 0, 74h, 7
	db	0C7h, 46h, 0FEh, 2Dh, 0, 0EBh, 5, 0C7h, 46h, 0FEh, 0, 0, 83h, 7Eh
	db	0FEh, 0, 74h, 19h, 8Bh, 56h, 0FEh, 0B4h, 2, 0CDh, 21h, 0EBh, 10h
	db	0C4h, 5Eh, 0FAh, 26h, 8Ah, 7, 98h, 8Bh, 0D0h, 0FFh, 46h, 0FAh
	db	0B4h, 2, 0CDh, 21h, 0C4h, 5Eh, 0FAh, 26h, 80h, 3Fh, 0, 75h, 0E7h
	db	0E9h, 0C5h, 0, 0Bh, 0F6h, 74h, 16h, 0C4h, 5Eh, 6, 26h, 8Bh, 57h
	db	2, 26h, 8Bh, 7, 89h, 56h, 0E8h, 89h, 46h, 0E6h, 83h, 46h, 6, 4
	db	0EBh, 4Bh, 0C4h, 5Eh, 6, 26h, 8Bh, 7, 33h, 0D2h, 89h, 56h, 0E8h
	db	89h, 46h, 0E6h, 83h, 46h, 6, 2, 0EBh, 37h, 0FFh, 4Eh, 0FAh, 8Bh
	db	46h, 0E6h, 25h, 0Fh, 0, 89h, 46h, 0FEh, 3Dh, 9, 0, 7Eh, 6, 83h
	db	46h, 0FEh, 57h, 0EBh, 4, 83h, 46h, 0FEh, 30h, 8Ah, 46h, 0FEh, 0C4h
	db	5Eh, 0FAh, 26h, 88h, 7, 8Bh, 56h, 0E8h, 8Bh, 46h, 0E6h, 0B1h, 4
	db	9Ah, 0E3h, 3, 1Fh, 0, 89h, 56h, 0E8h, 89h, 46h, 0E6h, 8Bh, 46h
	db	0E6h, 0Bh, 46h, 0E8h, 75h, 0C1h, 0EBh, 10h, 0C4h, 5Eh, 0FAh, 26h
	db	8Ah, 7, 98h, 8Bh, 0D0h, 0FFh, 46h, 0FAh, 0B4h, 2, 0CDh, 21h, 0C4h
	db	5Eh, 0FAh, 26h, 80h, 3Fh, 0, 75h, 0E7h, 0EBh, 3Bh, 0C4h, 5Eh, 6
	db	26h, 8Bh, 17h, 83h, 46h, 6, 2, 0B4h, 2, 0CDh, 21h, 0EBh, 2Bh, 0C4h
	db	5Eh, 6, 26h, 0C4h, 1Fh, 8Ch, 46h, 0FCh, 89h, 5Eh, 0FAh, 83h, 46h
	db	6, 4, 0EBh, 10h, 0C4h, 5Eh, 0FAh, 26h, 8Ah, 7, 98h, 8Bh, 0D0h
	db	0FFh, 46h, 0FAh, 0B4h, 2, 0CDh, 21h, 0C4h, 5Eh, 0FAh, 26h, 80h
	db	3Fh, 0, 75h, 0E7h, 0FFh, 46h, 0Ah
L0B040:	les	bx, dword ptr [bp+0Ah]	;@0B040
	cmp	byte ptr es:[bx], 0	;@0B043
	je	@@1	;@0B047
	db	0E9h, 0B1h, 0FDh	; jmp L181B0+11341	;@0B049
@@1:	pop	si	;@0B04C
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
	db	74h, 4	; je L0B150	;@0B14A
	db	0E3h, 9	; jcxz L0B157	;@0B14C
	stosb	;@0B14E
	dec	cx	;@0B14F
Y0AEC0	ends

Y0B150	segment byte public 'CODE'
	assume	cs:C0B150
L0B150:	shr	cx, 1	;@0B150
	rep stosw	;@0B152
	jae	L0B157	;@0B154
	stosb	;@0B156
L0B157:	mov	dx, word ptr [bp+0Ch]	;@0B157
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
	db	0E9h, 0E7h, 0	; jmp L0B269	;@0B17F
@@1:	push	ds	;@0B182
	mov	ax, 5CAEh	;@0B183
	push	ax	;@0B186
	call	far ptr PM_0ABF8	;@0B187
	mov	word ptr [bp-2], dx	;@0B18C
	mov	word ptr [bp-4], ax	;@0B18F
	or	ax, dx	;@0B192
	jne	@@2	;@0B194
	db	0E9h, 0CAh, 0	; jmp L0B263	;@0B196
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
	db	73h, 21h	; jae L0B232	;@0B20F
	cmp	byte ptr es:[bx], 3Ah	;@0B211
	db	74h, 1Bh	; je L0B232	;@0B215
	cmp	byte ptr es:[bx], 2Fh	;@0B217
	db	74h, 15h	; je L0B232	;@0B21B
	cmp	byte ptr es:[bx], 5Ch	;@0B21D
	db	74h, 0Fh	; je L0B232	;@0B221
	push	ds	;@0B223
	mov	ax, 8DEAh	;@0B224
	push	ax	;@0B227
	push	ds	;@0B228
	mov	ax, 5CB3h	;@0B229
	push	ax	;@0B22C
	call	far ptr PM_0B458	;@0B22D
Y0B150	ends

Y0B230	segment byte public 'CODE'
	assume	cs:C0B230
L0B232:	push	ds	;@0B232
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
	db	75h, 22h	; jne L0B279	;@0B255
	les	bx, dword ptr [bp-4]	;@0B257
	cmp	byte ptr es:[bx], 0	;@0B25A
	db	74h, 3	; je L0B263	;@0B25E
Y0B230	ends

Y0B260	segment byte public 'CODE'
	assume	cs:C0B260
	db	0E9h, 36h, 0FFh	;@0B260
L0B263:	xor	dx, dx	;@0B263
	mov	ax, dx	;@0B265
	jmp	short L0B27E	;@0B267
L0B269:	push	ds	;@0B269
	mov	ax, 8DEAh	;@0B26A
	push	ax	;@0B26D
	push	word ptr [bp+8]	;@0B26E
	push	word ptr [bp+6]	;@0B271
	call	far ptr PM_0B384	;@0B274
L0B279:	mov	ax, 8DEAh	;@0B279
	mov	dx, ds	;@0B27C
L0B27E:	mov	sp, bp	;@0B27E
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
Y0B260	ends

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
	end
