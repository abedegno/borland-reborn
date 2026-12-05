	.286p
	public	RH_DISPATCH_NODE
	public	REGISTER_FAR_CALLBACK
	public	PM_BANK0_FINISH
	public	HOOK_IRQ3_VECTOR
	public	EMS_CALL
	public	CODE_ALIAS_SELECTOR
	locals
S003F	segment at 3Fh
	org	1B83h
PM_025C3	label	far
	org	1B96h
PM_025D6	label	far
	org	1CF1h
PM_02731	label	far
	org	1D7Bh
PM_027BB	label	far
	org	1E8Ah
PM_028CA	label	far
	org	1EFEh
PM_0293E	label	far
	org	2090h
PM_02AD0	label	far
	org	2100h
PM_02B40	label	far
	org	22CBh
PM_02D0B	label	far
	org	22FEh
PM_02D3E	label	far
	org	25A2h
PM_02FE2	label	far
	org	2A85h
PM_034C5	label	far
	org	2DEEh
PM_0382E	label	far
	org	2E02h
PM_03842	label	far
	org	2EE9h
PM_03929	label	far
	org	2F99h
PM_039D9	label	far
	org	2FDEh
PM_03A1E	label	far
	org	3249h
PM_03C89	label	far
	org	40CEh
PM_04B0E	label	far
	org	422Bh
PM_04C6B	label	far
	org	425Eh
PM_04C9E	label	far
	org	4314h
PM_04D54	label	far
	org	437Ch
PM_04DBC	label	far
	org	47D8h
PM_05218	label	far
	org	47E6h
PM_05226	label	far
	org	47EDh
PM_0522D	label	far
	org	48FAh
PM_0533A	label	far
	org	4A3Fh
PM_0547F	label	far
	org	4A94h
PM_054D4	label	far
	org	4D9Fh
PM_057DF	label	far
	org	50B3h
PM_05AF3	label	far
	org	5129h
PM_05B69	label	far
S003F	ends

	extrn	TOGGLE_HEAP_LOCK:near
F00940	segment byte public 'CODE'
	assume	cs:F00940
L04B63:
@@1:	push	bp	;@04B63
	mov	bp, sp	;@04B64
	call	@@1	;@04B66
	pop	bp	;@04B69
	ret	;@04B6A
	push	bp	;@04B6B
	mov	bp, sp	;@04B6C
	push	ds	;@04B6E
	mov	ax, 0B87h	;@04B6F
	mov	ds, ax	;@04B72
	mov	ax, word ptr [bp+0Ch]	;@04B74
	mov	dx, word ptr [bp+0Ah]	;@04B77
	mov	word ptr [bp+0Ch], ax	;@04B7A
	mov	word ptr [bp+0Ah], dx	;@04B7D
	mov	ax, word ptr [bp+8]	;@04B80
	mov	dx, word ptr [bp+6]	;@04B83
	mov	word ptr [bp+8], ax	;@04B86
	mov	word ptr [bp+6], dx	;@04B89
	xor	dx, dx	;@04B8C
	xor	ax, ax	;@04B8E
	pop	ds	;@04B90
	pop	bp	;@04B91
	retf	8	;@04B92
	db	'EMMXXXX0', 0	;@04B95
	push	bp	;@04B9E
	mov	bp, sp	;@04B9F
	sub	sp, 102h	;@04BA1
	push	ds	;@04BA5
	mov	ds, word ptr cs:[48EFh]	;@04BA6
	push	si	;@04BAB
	push	di	;@04BAC
	test	byte ptr ds:[28h], 1	;@04BAD
	je	@@3	;@04BB2
	test	byte ptr ds:[28h], 2	;@04BB4
	jne	@@2	;@04BB9
	jmp	@@7	;@04BBB
@@2:	mov	ax, word ptr ds:[26h]	;@04BBE
	jmp	@@9	;@04BC1
@@3:	push	ds	;@04BC4
	push	cs	;@04BC5
	pop	ds	;@04BC6
	mov	dx, 4255h	;@04BC7
	mov	ax, 3D00h	;@04BCA
	int	21h	;@04BCD
	pop	ds	;@04BCF
	mov	bx, ax	;@04BD0
	jb	@@5	;@04BD2
	mov	ax, 4400h	;@04BD4
	int	21h	;@04BD7
	jb	@@4	;@04BD9
	test	dx, 80h	;@04BDB
	je	@@4	;@04BDF
	mov	ax, 4407h	;@04BE1
	int	21h	;@04BE4
	jb	@@4	;@04BE6
	push	ax	;@04BE8
	mov	ah, 3Eh	;@04BE9
	int	21h	;@04BEB
	pop	ax	;@04BED
	cmp	al, 0FFh	;@04BEE
	je	@@6	;@04BF0
@@4:	mov	ah, 3Eh	;@04BF2
	int	21h	;@04BF4
@@5:	jmp	@@8	;@04BF6
@@6:	mov	ax, 3567h	;@04BF9
	int	21h	;@04BFC
	mov	ax, es	;@04BFE
	or	ax, bx	;@04C00
	je	@@5	;@04C02
	mov	ah, 40h	;@04C04
	call	EMS_CALL	;@04C06
	or	ah, ah	;@04C09
	jne	@@5	;@04C0B
	mov	byte ptr ds:[28h], 1	;@04C0D
	mov	ah, 46h	;@04C12
	call	EMS_CALL	;@04C14
	or	ah, ah	;@04C17
	jne	@@5	;@04C19
	cmp	al, 32h	;@04C1B
	jb	@@5	;@04C1D
	mov	byte ptr ds:[29h], al	;@04C1F
	mov	ah, 41h	;@04C22
	call	EMS_CALL	;@04C24
	or	ah, ah	;@04C27
	jne	@@5	;@04C29
	mov	word ptr ds:[20h], bx	;@04C2B
@@7:	mov	ah, 42h	;@04C2F
	call	EMS_CALL	;@04C31
	or	ah, ah	;@04C34
	jne	@@8	;@04C36
	mov	word ptr ds:[26h], bx	;@04C38
	mov	word ptr ds:[22h], 0FFFFh	;@04C3C
	mov	ax, bx	;@04C42
	jmp	short @@9	;@04C44
@@8:	xor	ax, ax	;@04C46
	mov	byte ptr ds:[28h], 0	;@04C48
@@9:	pop	di	;@04C4D
	pop	si	;@04C4E
	pop	ds	;@04C4F
	mov	sp, bp	;@04C50
	pop	bp	;@04C52
	retf	;@04C53
ALLOCATE_EMS_PAGES:	push	bp	;@04C54
	mov	bp, sp	;@04C55
	push	ds	;@04C57
	mov	ds, word ptr cs:[48EFh]	;@04C58
	test	byte ptr ds:[28h], 1	;@04C5D
	jne	@@1	;@04C62
	jmp	@@4	;@04C64
@@1:	test	byte ptr ds:[28h], 2	;@04C67
	je	@@2	;@04C6C
	xor	ax, ax	;@04C6E
	jmp	@@5	;@04C70
@@2:	or	byte ptr ds:[28h], 2	;@04C73
	mov	ax, word ptr [bp+8]	;@04C78
	mov	word ptr ds:[24h], ax	;@04C7B
	mov	bx, word ptr [bp+6]	;@04C7E
	mov	word ptr ds:[26h], bx	;@04C81
	mov	dx, word ptr [bp+0Ah]	;@04C85
	or	dx, dx	;@04C88
	jne	@@3	;@04C8A
	mov	ah, 43h	;@04C8C
	call	EMS_CALL	;@04C8E
	or	ah, ah	;@04C91
	jne	@@4	;@04C93
	or	byte ptr ds:[28h], 4	;@04C95
@@3:	mov	word ptr ds:[22h], dx	;@04C9A
	mov	ah, 47h	;@04C9E
	call	EMS_CALL	;@04CA0
	or	ah, ah	;@04CA3
	jne	@@4	;@04CA5
	mov	dx, word ptr ds:[22h]	;@04CA7
	mov	ah, 48h	;@04CAB
	call	EMS_CALL	;@04CAD
	mov	al, ah	;@04CB0
	jmp	short @@5	;@04CB2
@@4:	mov	ax, 0FFFFh	;@04CB4
@@5:	pop	ds	;@04CB7
	pop	bp	;@04CB8
	retf	6	;@04CB9
FREE_EMS_HANDLE:	push	bp	;@04CBC
	mov	bp, sp	;@04CBD
	push	ds	;@04CBF
	mov	ds, word ptr cs:[48EFh]	;@04CC0
	test	byte ptr ds:[28h], 4	;@04CC5
	je	@@1	;@04CCA
	mov	dx, word ptr ds:[22h]	;@04CCC
	or	dx, dx	;@04CD0
	js	@@1	;@04CD2
	mov	ah, 45h	;@04CD4
	call	EMS_CALL	;@04CD6
	mov	word ptr ds:[22h], 0FFFFh	;@04CD9
	mov	byte ptr ds:[28h], 0	;@04CDF
@@1:	pop	ds	;@04CE4
	pop	bp	;@04CE5
	retf	;@04CE6
EMS_CALL:
EMS_CALL:	push	es	;@04CE7
	push	ds	;@04CE8
	push	di	;@04CE9
	push	si	;@04CEA
	pushf	;@04CEB
	push	dx	;@04CEC
	push	cx	;@04CED
	push	bx	;@04CEE
	push	ax	;@04CEF
	mov	dx, sp	;@04CF0
	push	ss	;@04CF2
	pop	ds	;@04CF3
	mov	bx, 8	;@04CF4
	mov	ax, 0E367h	;@04CF7
	int	21h	;@04CFA
	pop	ax	;@04CFC
	pop	bx	;@04CFD
	pop	cx	;@04CFE
	pop	dx	;@04CFF
	popf	;@04D00
	pop	si	;@04D01
	pop	di	;@04D02
	pop	ds	;@04D03
	pop	es	;@04D04
	ret	;@04D05
	db	33h, 0C0h, 8Bh, 0D2h, 0CBh	;@04D06
CLAIM_EXTENDED_MEMORY:	push	bp	;@04D0B
	mov	bp, sp	;@04D0C
	push	ds	;@04D0E
	mov	ds, word ptr cs:[48EFh]	;@04D0F
	push	si	;@04D14
	push	di	;@04D15
	test	byte ptr ds:[0C2h], 1	;@04D16
	jne	@@1	;@04D1B
	jmp	@@6	;@04D1D
@@1:	test	byte ptr ds:[0C2h], 2	;@04D20
	je	@@2	;@04D25
	xor	ax, ax	;@04D27
	jmp	@@7	;@04D29
@@2:	or	byte ptr ds:[0C2h], 2	;@04D2C
	mov	ax, word ptr [bp+0Ah]	;@04D31
	mov	dx, word ptr [bp+0Ch]	;@04D34
	mov	si, word ptr [bp+6]	;@04D37
	mov	di, word ptr [bp+8]	;@04D3A
	mov	bx, word ptr ds:[0C3h]	;@04D3D
	or	bx, word ptr ds:[0C5h]	;@04D41
	je	@@4	;@04D45
	mov	ax, si	;@04D47
	mov	dx, di	;@04D49
	add	ax, 3FFh	;@04D4B
	adc	dx, 0	;@04D4E
	mov	bx, 400h	;@04D51
	div	bx	;@04D54
	xchg	ax, dx	;@04D56
	mov	ah, 9	;@04D57
	call	dword ptr ds:[0C3h]	;@04D59
	or	ax, ax	;@04D5D
	je	@@3	;@04D5F
	mov	word ptr ds:[0C7h], dx	;@04D61
	mov	ah, 0Ch	;@04D65
	call	dword ptr ds:[0C3h]	;@04D67
	or	ax, ax	;@04D6B
	je	@@3	;@04D6D
	mov	word ptr ds:[0BAh], bx	;@04D6F
	mov	word ptr ds:[0BCh], dx	;@04D73
	mov	word ptr ds:[0C9h], bx	;@04D77
	mov	word ptr ds:[0CBh], dx	;@04D7B
	mov	ax, bx	;@04D7F
	add	ax, si	;@04D81
	adc	dx, di	;@04D83
	jmp	short @@5	;@04D85
@@3:	jmp	@@6	;@04D87
@@4:	mov	word ptr ds:[0BAh], ax	;@04D8A
	mov	word ptr ds:[0BCh], dx	;@04D8D
	xor	bx, bx	;@04D91
	mov	es, bx	;@04D93
	push	ds	;@04D95
	mov	bx, 367h	;@04D96
	mov	ds, bx	;@04D99
	mov	bx, word ptr es:[64h]	;@04D9B
	mov	word ptr ds:[2Fh], bx	;@04DA0
	mov	bx, word ptr es:[66h]	;@04DA4
	mov	word ptr ds:[31h], bx	;@04DA9
	mov	word ptr es:[64h], 3Fh	;@04DAD
	mov	word ptr es:[66h], 367h	;@04DB4
	mov	word ptr ds:[3Ah], ax	;@04DBB
	mov	byte ptr ds:[3Ch], dl	;@04DBE
	add	ax, si	;@04DC2
	adc	dx, di	;@04DC4
	mov	word ptr ds:[2Ch], ax	;@04DC6
	mov	byte ptr ds:[2Eh], dl	;@04DC9
	pop	ds	;@04DCD
@@5:	mov	word ptr ds:[0BEh], ax	;@04DCE
	mov	word ptr ds:[0C0h], dx	;@04DD1
	xor	ax, ax	;@04DD5
	jmp	short @@7	;@04DD7
@@6:	mov	ax, 0FFFFh	;@04DD9
@@7:	pop	di	;@04DDC
	pop	si	;@04DDD
	pop	ds	;@04DDE
	pop	bp	;@04DDF
	retf	8	;@04DE0
OVR_RELEASE_EXT_MEMORY:	push	bp	;@04DE3
	mov	bp, sp	;@04DE4
	push	ds	;@04DE6
	mov	ds, word ptr cs:[48EFh]	;@04DE7
	cmp	byte ptr ds:[0C2h], 0	;@04DEC
	je	OVR_FREE_XMS_2	;@04DF1
	cmp	word ptr ds:[0C7h], 0	;@04DF3
	je	OVR_FREE_XMS_1	;@04DF8
	mov	ah, 0Dh	;@04DFA
	mov	dx, word ptr ds:[0C7h]	;@04DFC
OVR_FREE_XMS:	call	dword ptr ds:[0C3h]	;@04E00
	mov	ah, 0Ah	;@04E04
	mov	dx, word ptr ds:[0C7h]	;@04E06
	call	dword ptr ds:[0C3h]	;@04E0A
	jmp	short OVR_FREE_XMS_2	;@04E0E
OVR_FREE_XMS_1:	xor	ax, ax	;@04E10
	mov	es, ax	;@04E12
	mov	ax, word ptr es:[66h]	;@04E14
	cmp	ax, 367h	;@04E18
	jne	OVR_FREE_XMS_2	;@04E1B
	push	ds	;@04E1D
	mov	ds, ax	;@04E1E
	mov	ax, word ptr ds:[2Fh]	;@04E20
	mov	word ptr es:[64h], ax	;@04E23
	mov	ax, word ptr ds:[31h]	;@04E27
	mov	word ptr es:[66h], ax	;@04E2A
	pop	ds	;@04E2E
	mov	byte ptr ds:[0C2h], 0	;@04E2F
OVR_FREE_XMS_2:	pop	ds	;@04E34
	pop	bp	;@04E35
	retf	;@04E36
MOVE_EXTENDED_MEMORY:	push	ds	;@04E37
	push	es	;@04E38
	add	si, 1	;@04E39
	adc	di, 0	;@04E3C
	and	si, -2	;@04E3F
	cld	;@04E42
	mov	ds, word ptr cs:[48EFh]	;@04E43
	cmp	word ptr ds:[0C7h], 0	;@04E48
	je	@@5	;@04E4D
	mov	word ptr ds:[0CDh], si	;@04E4F
	mov	word ptr ds:[0CFh], di	;@04E53
	cmp	dl, 10h	;@04E57
	jb	@@1	;@04E5A
	mov	si, word ptr ds:[0C7h]	;@04E5C
	mov	word ptr ds:[0D1h], si	;@04E60
	sub	ax, word ptr ds:[0C9h]	;@04E64
	sbb	dx, word ptr ds:[0CBh]	;@04E68
	jmp	@@2	;@04E6C
@@1:	mov	word ptr ds:[0D1h], 0	;@04E6F
	ror	dx, 4	;@04E75
@@2:	mov	word ptr ds:[0D3h], ax	;@04E78
	mov	word ptr ds:[0D5h], dx	;@04E7B
	cmp	cl, 10h	;@04E7F
	jb	@@3	;@04E82
	mov	si, word ptr ds:[0C7h]	;@04E84
	mov	word ptr ds:[0D7h], si	;@04E88
	sub	bx, word ptr ds:[0C9h]	;@04E8C
	sbb	cx, word ptr ds:[0CBh]	;@04E90
	jmp	@@4	;@04E94
@@3:	mov	word ptr ds:[0D7h], 0	;@04E97
	ror	cx, 4	;@04E9D
@@4:	mov	word ptr ds:[0D9h], bx	;@04EA0
	mov	word ptr ds:[0DBh], cx	;@04EA4
	mov	ah, 0Bh	;@04EA8
	nosmart
	lea	si, ds:[0CDh]	;@04EAA
	smart
	call	dword ptr ds:[0C3h]	;@04EAE
	or	ax, ax	;@04EB2
	jne	@@7	;@04EB4
	stc	;@04EB6
	jmp	short @@6	;@04EB7
@@5:	shr	di, 1	;@04EB9
	rcr	si, 1	;@04EBB
	mov	word ptr ds:[0DFh], ax	;@04EBD
	mov	byte ptr ds:[0E1h], dl	;@04EC0
	mov	word ptr ds:[0E7h], bx	;@04EC4
	mov	byte ptr ds:[0E9h], cl	;@04EC8
	mov	cx, si	;@04ECC
	nosmart
	lea	si, ds:[0CDh]	;@04ECE
	smart
	push	ds	;@04ED2
	pop	es	;@04ED3
	mov	ah, 87h	;@04ED4
	int	15h	;@04ED6
	jae	@@7	;@04ED8
@@6:	sbb	ax, ax	;@04EDA
	stc	;@04EDC
	jmp	short @@8	;@04EDD
@@7:	xor	ax, ax	;@04EDF
@@8:	pop	es	;@04EE1
	pop	ds	;@04EE2
	ret	;@04EE3
	db	0CBh, 0CBh	;@04EE4
CALLBACK_TABLE_SEG:	add	byte ptr [bx+si], al	;@04EE6
CODE_ALIAS_SELECTOR:
CALLBACK_TABLE_PTR_SEG:	add	byte ptr [bx+si], al	;@04EE8
RH_DISPATCH_NODE:
RH_DISPATCH_NODE:	pop	ax	;@04EEA
	mov	bx, sp	;@04EEB
	xchg	word ptr ss:[bx+8], ax	;@04EED
	mov	bx, ax	;@04EF1
	mov	bl, byte ptr [bx+16h]	;@04EF3
	xor	bh, bh	;@04EF6
	shl	bx, 1	;@04EF8
	shl	bx, 1	;@04EFA
	mov	es, word ptr cs:[45A6h]	;@04EFC
	call	dword ptr es:[bx]	;@04F01
	ret	;@04F04
REGISTER_FAR_CALLBACK:
REGISTER_FAR_CALLBACK:	push	bp	;@04F05
	mov	bp, sp	;@04F06
	push	ds	;@04F08
	mov	ds, word ptr cs:[48EFh]	;@04F09
	mov	cx, word ptr cs:[45A6h]	;@04F0E
	jcxz	@@7	;@04F13
	mov	es, cx	;@04F15
	mov	ax, word ptr [bp+4]	;@04F17
	mov	dx, word ptr [bp+6]	;@04F1A
	mov	cx, word ptr ds:[12h]	;@04F1D
	shr	cx, 1	;@04F21
	shr	cx, 1	;@04F23
	xor	bx, bx	;@04F25
@@1:	cmp	word ptr es:[bx+2], dx	;@04F27
	jne	@@2	;@04F2B
	cmp	word ptr es:[bx], ax	;@04F2D
	je	@@5	;@04F30
@@2:	add	bx, 4	;@04F32
	loop	@@1	;@04F35
	mov	bx, word ptr ds:[12h]	;@04F37
	cmp	bx, word ptr ds:[10h]	;@04F3B
	jb	@@4	;@04F3F
	cmp	bx, 100h	;@04F41
	jb	@@3	;@04F45
	xor	bx, bx	;@04F47
	jmp	@@6	;@04F49
@@3:	mov	ax, 1000h	;@04F4C
	push	ax	;@04F4F
	push	ax	;@04F50
	push	word ptr cs:[45A8h]	;@04F51
	mov	ax, 45A6h	;@04F56
	push	ax	;@04F59
	add	bx, 10h	;@04F5A
	push	bx	;@04F5D
	call	far ptr PM_02FE2	;@04F5E
	xor	bx, bx	;@04F63
	or	ax, ax	;@04F65
	jne	@@6	;@04F67
@@4:	mov	es, word ptr cs:[45A6h]	;@04F69
	mov	bx, word ptr ds:[12h]	;@04F6E
	mov	ax, word ptr [bp+4]	;@04F72
	mov	word ptr es:[bx], ax	;@04F75
	mov	ax, word ptr [bp+6]	;@04F78
	mov	word ptr es:[bx+2], ax	;@04F7B
	add	word ptr ds:[12h], 4	;@04F7F
@@5:	shr	bx, 1	;@04F84
	shr	bx, 1	;@04F86
@@6:	mov	ax, bx	;@04F88
	pop	ds	;@04F8A
	pop	bp	;@04F8B
	ret	4	;@04F8C
@@7:	mov	es, word ptr cs:[48F1h]	;@04F8F
	mov	al, byte ptr es:[6CCh]	;@04F94
	push	ax	;@04F98
	mov	byte ptr es:[6CCh], 0	;@04F99
	push	word ptr cs:[45A8h]	;@04F9F
	mov	ax, 45A6h	;@04FA4
	push	ax	;@04FA7
	mov	ax, 10h	;@04FA8
	push	ax	;@04FAB
	call	far ptr PM_027BB	;@04FAC
	mov	es, word ptr cs:[48F1h]	;@04FB1
	pop	bx	;@04FB6
	mov	byte ptr es:[6CCh], bl	;@04FB7
	xor	bx, bx	;@04FBC
	or	ax, ax	;@04FBE
	jne	@@6	;@04FC0
	mov	word ptr ds:[10h], 10h	;@04FC2
	mov	word ptr ds:[12h], 4	;@04FC8
	jmp	@@4	;@04FCE
	db	0FFh, 0BBh, 46h, 3Fh, 0	;@04FD0
PM_BANK0_FINISH:
HOOK_IRQ3_VECTOR:
HOOK_IRQ3_VECTOR:	push	ds	;@04FD5
	mov	ax, 350Bh	;@04FD6
	int	21h	;@04FD9
	push	es	;@04FDB
	push	bx	;@04FDC
	mov	ax, 250Bh	;@04FDD
	mov	dx, word ptr cs:[4691h]	;@04FE0
	mov	ds, word ptr cs:[4693h]	;@04FE5
	int	21h	;@04FEA
	mov	ds, word ptr cs:[45A8h]	;@04FEC
	pop	word ptr ds:[4691h]	;@04FF1
	pop	word ptr ds:[4693h]	;@04FF5
	pop	ds	;@04FF9
	ret	;@04FFA
	db	50h, 0B0h, 0Bh, 0E6h, 20h, 0E4h, 20h, 0A8h, 8, 74h, 13h, 58h, 1Eh	;@04FFB
	db	6, 60h, 8Bh, 0D4h, 16h, 1Fh, 33h, 0DBh, 0B8h, 0Bh, 0E3h, 0CDh
	db	21h, 61h, 7, 1Fh, 0CFh, 58h
	push	bp	;@0501A
	mov	bp, sp	;@0501B
	push	ds	;@0501D
	push	bx	;@0501E
	mov	bx, word ptr [bp+2]	;@0501F
	mov	ds, word ptr cs:[48F1h]	;@05022
	cmp	bx, word ptr ds:[60C2h]	;@05027
	jb	@@1	;@0502B
	cmp	bx, word ptr ds:[60BEh]	;@0502D
	jae	@@1	;@05031
	and	bx, 7	;@05033
	cmp	bl, 4	;@05036
	je	@@2	;@05039
@@1:	jmp	@@8	;@0503B
@@2:	pusha	;@0503E
	push	es	;@0503F
	push	word ptr [bp+2]	;@05040
	call	far ptr PM_03C89	;@05043
	mov	es, word ptr cs:[48EFh]	;@05048
	mov	bx, word ptr es:[1B0h]	;@0504D
	mov	es, dx	;@05052
	cmp	bx, word ptr es:[0]	;@05054
	jne	@@9	;@05059
	push	word ptr es:[10h]	;@0505B
	push	es	;@05060
	push	2000h	;@05061
	push	2000h	;@05064
	push	dx	;@05067
	push	ax	;@05068
	push	0	;@05069
	call	TOGGLE_HEAP_LOCK	;@0506B
	call	far ptr PM_02FE2	;@0506E
	push	ax	;@05073
	call	TOGGLE_HEAP_LOCK	;@05074
	pop	ax	;@05077
	or	ax, ax	;@05078
	je	@@3	;@0507A
	int	3	;@0507C
@@3:	pop	es	;@0507D
	pop	ax	;@0507E
	mov	dx, es	;@0507F
	xor	dl, 8	;@05081
	mov	es, dx	;@05084
	cmp	dx, word ptr [bp+6]	;@05086
	je	@@5	;@05089
	lds	bx, dword ptr [bp+4]	;@0508B
	cmp	byte ptr [bx], 0CBh	;@0508E
	jne	@@4	;@05091
	mov	word ptr [bp+4], 47A1h	;@05093
	mov	word ptr [bp+6], cs	;@05098
@@4:	mov	bx, word ptr [bp+0Ah]	;@0509B
	jmp	short @@6	;@0509E
@@5:	mov	bx, word ptr [bp+4]	;@050A0
	mov	bx, word ptr es:[bx+1]	;@050A3
@@6:	or	ax, ax	;@050A7
	cmp	ax, 1	;@050A9
	sbb	ax, ax	;@050AC
	mov	ds, word ptr cs:[48EFh]	;@050AE
	call	dword ptr ds:[120h]	;@050B3
@@7:	pop	es	;@050B7
	popa	;@050B8
	pop	bx	;@050B9
	pop	ds	;@050BA
	pop	bp	;@050BB
	add	sp, 2	;@050BC
	iret	;@050BF
@@8:	pop	bx	;@050C0
	pop	ds	;@050C1
	pop	bp	;@050C2
	int	3	;@050C3
	add	sp, 2	;@050C4
	iret	;@050C7
@@9:	les	bx, dword ptr [bp+4]	;@050C8
	mov	al, byte ptr es:[bx]	;@050CB
	cmp	al, 1Fh	;@050CE
	je	@@10	;@050D0
	cmp	al, 7	;@050D2
	jne	@@11	;@050D4
@@10:	mov	word ptr [bp+0Ah], 0	;@050D6
	jmp	@@7	;@050DB
@@11:	pop	es	;@050DD
	popa	;@050DE
	jmp	@@8	;@050DF
	db	0CBh	;@050E1
FIND_LINEAR_ENTRY_1:	mov	bx, sp	;@050E2
	xchg	word ptr ss:[bx+8], dx	;@050E4
	xchg	word ptr ss:[bx+6], ax	;@050E8
	pop	bx	;@050EC
	pop	es	;@050ED
	pop	cx	;@050EE
	push	dx	;@050EF
	push	ax	;@050F0
	push	cx	;@050F1
	push	es	;@050F2
	push	bx	;@050F3
	jmp	far ptr PM_02FE2	;@050F4
FIND_LINEAR_ENTRY_2:	mov	bx, sp	;@050F9
	xchg	word ptr ss:[bx+6], dx	;@050FB
	xchg	word ptr ss:[bx+4], ax	;@050FF
	pop	bx	;@05103
	pop	es	;@05104
	push	dx	;@05105
	push	ax	;@05106
	xor	cx, cx	;@05107
	push	cx	;@05109
	push	es	;@0510A
	push	bx	;@0510B
	jmp	far ptr PM_02FE2	;@0510C
RESIZE_POOL_BLOCK:	mov	dx, 1000h	;@05111
	mov	ax, dx	;@05114
	jmp	FIND_LINEAR_ENTRY_1	;@05116
HEAP_MODE_SET_BIT5:	mov	dx, 20h	;@05118
	mov	ax, dx	;@0511B
	jmp	FIND_LINEAR_ENTRY_2	;@0511D
	db	33h, 0D2h, 0B8h, 20h, 0, 0EBh, 0D3h	;@0511F
HEAP_MODE_SET_BIT13:	mov	dx, 2000h	;@05126
	mov	ax, dx	;@05129
	jmp	FIND_LINEAR_ENTRY_2	;@0512B
FIX_HEAP_NODE_LOW:	mov	dx, 8	;@0512D
	mov	ax, dx	;@05130
	jmp	FIND_LINEAR_ENTRY_2	;@05132
	db	0BAh, 10h, 0, 8Bh, 0C2h, 0EBh, 0BEh, 33h, 0D2h, 0B8h, 18h, 0, 0EBh	;@05134
	db	0B7h, 0BAh, 8, 8, 8Bh, 0C2h, 0EBh, 99h, 0BAh, 10h, 8, 8Bh, 0C2h
	db	0EBh, 92h, 0BAh, 8, 20h, 8Bh, 0C2h, 0EBh, 0A2h, 0BAh, 40h, 0, 8Bh
	db	0C2h, 0EBh, 9Bh, 0BAh, 60h, 0, 8Bh, 0C2h, 0EBh, 94h, 33h, 0D2h
	db	0B8h, 40h, 0, 0EBh, 8Dh, 0EAh, 8Ah, 1Eh, 3Fh, 0
F00940	ends
	end