; OVREXMEM.ASM: the assembler in TLINKX.OVY's heap segment (image 0F68Dh..0FB5Bh), between
; EXTBANK and HPSTUBOV (../../../tlpm/): the protected-mode counterpart of TLINK's OVREXMEM.ASM
; (../../../../tlink/src/heap/OVREXMEM.ASM): EMS detection and page calls through EMS_CALL,
; extended-memory moves, the bank dispatcher and the far-callback table.  Linked into CODE2
; after EXTBANK.OBJ, so it lands at its place among the heap's C objects (tools/tlinkx_link.py).
; Below its first lines it is still the generated draft; each line keeps its image address (;@).
	.286p
	locals
S00DF	segment at 0DFh
	org	1518h
PM_0E348	label	far
	org	15FCh
PM_0E42C	label	far
	org	1928h
PM_0E758	label	far
S00DF	ends

CODE2	segment byte public 'CODE'
	assume	cs:CODE2
	public	HEAP_PROGRAM_DS
	public	DETECT_EMS
	public	ALLOCATE_EMS_PAGES
	public	FREE_EMS_HANDLE
	public	EMS_CALL
	public	CODE_ALIAS_SELECTOR
	public	RH_DISPATCH_NODE
	public	REGISTER_FAR_CALLBACK
	dw	137h	; the overlay data selector (FAR46/FAR50)	;@0F68D
HEAP_PROGRAM_DS	dw	1A7h	; the program's data selector (DGROUP), loaded by the heap through CS	;@0F68F
EMS_DEVICE_NAME	db	'EMMXXXX0', 0	; the EMS driver's device name	;@0F691
DETECT_EMS:	push	bp	;@0F69A
	mov	bp, sp	;@0F69B
	sub	sp, 102h	;@0F69D
	push	ds	;@0F6A1
	mov	ds, word ptr cs:[295Dh]	;@0F6A2
	push	si	;@0F6A7
	push	di	;@0F6A8
	test	byte ptr ds:[28h], 1	;@0F6A9
	je	@@2	;@0F6AE
	test	byte ptr ds:[28h], 2	;@0F6B0
	jne	@@1	;@0F6B5
	jmp	@@6	;@0F6B7
@@1:	mov	ax, word ptr ds:[26h]	;@0F6BA
	jmp	@@8	;@0F6BD
@@2:	push	ds	;@0F6C0
	push	cs	;@0F6C1
	pop	ds	;@0F6C2
	mov	dx, 2961h	;@0F6C3
	mov	ax, 3D00h	;@0F6C6
	int	21h	;@0F6C9
	pop	ds	;@0F6CB
	mov	bx, ax	;@0F6CC
	jb	@@4	;@0F6CE
	mov	ax, 4400h	;@0F6D0
	int	21h	;@0F6D3
	jb	@@3	;@0F6D5
	test	dx, 80h	;@0F6D7
	je	@@3	;@0F6DB
	mov	ax, 4407h	;@0F6DD
	int	21h	;@0F6E0
	jb	@@3	;@0F6E2
	push	ax	;@0F6E4
	mov	ah, 3Eh	;@0F6E5
	int	21h	;@0F6E7
	pop	ax	;@0F6E9
	cmp	al, 0FFh	;@0F6EA
	je	@@5	;@0F6EC
@@3:	mov	ah, 3Eh	;@0F6EE
	int	21h	;@0F6F0
@@4:	jmp	@@7	;@0F6F2
@@5:	mov	ax, 3567h	;@0F6F5
	int	21h	;@0F6F8
	mov	ax, es	;@0F6FA
	or	ax, bx	;@0F6FC
	je	@@4	;@0F6FE
	mov	ah, 40h	;@0F700
	call	EMS_CALL	;@0F702
	or	ah, ah	;@0F705
	jne	@@4	;@0F707
	mov	byte ptr ds:[28h], 1	;@0F709
	mov	ah, 46h	;@0F70E
	call	EMS_CALL	;@0F710
	or	ah, ah	;@0F713
	jne	@@4	;@0F715
	cmp	al, 32h	;@0F717
	jb	@@4	;@0F719
	mov	byte ptr ds:[29h], al	;@0F71B
	mov	ah, 41h	;@0F71E
	call	EMS_CALL	;@0F720
	or	ah, ah	;@0F723
	jne	@@4	;@0F725
	mov	word ptr ds:[20h], bx	;@0F727
@@6:	mov	ah, 42h	;@0F72B
	call	EMS_CALL	;@0F72D
	or	ah, ah	;@0F730
	jne	@@7	;@0F732
	mov	word ptr ds:[26h], bx	;@0F734
	mov	word ptr ds:[22h], 0FFFFh	;@0F738
	mov	ax, bx	;@0F73E
	jmp	short @@8	;@0F740
@@7:	xor	ax, ax	;@0F742
	mov	byte ptr ds:[28h], 0	;@0F744
@@8:	pop	di	;@0F749
	pop	si	;@0F74A
	pop	ds	;@0F74B
	mov	sp, bp	;@0F74C
	pop	bp	;@0F74E
	retf	;@0F74F
ALLOCATE_EMS_PAGES:	push	bp	;@0F750
	mov	bp, sp	;@0F751
	push	ds	;@0F753
	mov	ds, word ptr cs:[295Dh]	;@0F754
	test	byte ptr ds:[28h], 1	;@0F759
	jne	@@9	;@0F75E
	jmp	@@12	;@0F760
@@9:	test	byte ptr ds:[28h], 2	;@0F763
	je	@@10	;@0F768
	xor	ax, ax	;@0F76A
	jmp	@@13	;@0F76C
@@10:	or	byte ptr ds:[28h], 2	;@0F76F
	mov	ax, word ptr [bp+8]	;@0F774
	mov	word ptr ds:[24h], ax	;@0F777
	mov	bx, word ptr [bp+6]	;@0F77A
	mov	word ptr ds:[26h], bx	;@0F77D
	mov	dx, word ptr [bp+0Ah]	;@0F781
	or	dx, dx	;@0F784
	jne	@@11	;@0F786
	mov	ah, 43h	;@0F788
	call	EMS_CALL	;@0F78A
	or	ah, ah	;@0F78D
	jne	@@12	;@0F78F
	or	byte ptr ds:[28h], 4	;@0F791
@@11:	mov	word ptr ds:[22h], dx	;@0F796
	mov	ah, 47h	;@0F79A
	call	EMS_CALL	;@0F79C
	or	ah, ah	;@0F79F
	jne	@@12	;@0F7A1
	mov	dx, word ptr ds:[22h]	;@0F7A3
	mov	ah, 48h	;@0F7A7
	call	EMS_CALL	;@0F7A9
	mov	al, ah	;@0F7AC
	jmp	short @@13	;@0F7AE
@@12:	mov	ax, 0FFFFh	;@0F7B0
@@13:	pop	ds	;@0F7B3
	pop	bp	;@0F7B4
	retf	6	;@0F7B5
FREE_EMS_HANDLE:	push	bp	;@0F7B8
	mov	bp, sp	;@0F7B9
	push	ds	;@0F7BB
	mov	ds, word ptr cs:[295Dh]	;@0F7BC
	test	byte ptr ds:[28h], 4	;@0F7C1
	je	@@14	;@0F7C6
	mov	dx, word ptr ds:[22h]	;@0F7C8
	cmp	dx, -1	;@0F7CC
	je	@@14	;@0F7CF
	mov	ah, 45h	;@0F7D1
	call	EMS_CALL	;@0F7D3
	mov	word ptr ds:[22h], 0FFFFh	;@0F7D6
	mov	byte ptr ds:[28h], 0	;@0F7DC
@@14:	pop	ds	;@0F7E1
	pop	bp	;@0F7E2
	retf	;@0F7E3
EMS_CALL:	push	es	;@0F7E4
	push	ds	;@0F7E5
	push	di	;@0F7E6
	push	si	;@0F7E7
	pushf	;@0F7E8
	push	dx	;@0F7E9
	push	cx	;@0F7EA
	push	bx	;@0F7EB
	push	ax	;@0F7EC
	mov	dx, sp	;@0F7ED
	push	ss	;@0F7EF
	pop	ds	;@0F7F0
	mov	bx, 8	;@0F7F1
	mov	ax, 0E367h	;@0F7F4
	int	21h	;@0F7F7
	pop	ax	;@0F7F9
	pop	bx	;@0F7FA
	pop	cx	;@0F7FB
	pop	dx	;@0F7FC
	popf	;@0F7FD
	pop	si	;@0F7FE
	pop	di	;@0F7FF
	pop	ds	;@0F800
	pop	es	;@0F801
	ret	;@0F802
	xor	ax, ax	;@0F803
	mov	dx, dx	;@0F805
	retf	;@0F807
	push	bp	;@0F808
	mov	bp, sp	;@0F809
	push	ds	;@0F80B
	mov	ds, word ptr cs:[295Dh]	;@0F80C
	push	si	;@0F811
	push	di	;@0F812
	test	byte ptr ds:[32h], 1	;@0F813
	jne	@@1	;@0F818
	jmp	@@6	;@0F81A
@@1:	test	byte ptr ds:[32h], 2	;@0F81D
	je	@@2	;@0F822
	xor	ax, ax	;@0F824
	jmp	@@7	;@0F826
@@2:	or	byte ptr ds:[32h], 2	;@0F829
	mov	ax, word ptr [bp+0Ah]	;@0F82E
	mov	dx, word ptr [bp+0Ch]	;@0F831
	mov	si, word ptr [bp+6]	;@0F834
	mov	di, word ptr [bp+8]	;@0F837
	mov	bx, word ptr ds:[33h]	;@0F83A
	or	bx, word ptr ds:[35h]	;@0F83E
	je	@@4	;@0F842
	mov	ax, si	;@0F844
	mov	dx, di	;@0F846
	add	ax, 3FFh	;@0F848
	adc	dx, 0	;@0F84B
	mov	bx, 400h	;@0F84E
	div	bx	;@0F851
	xchg	ax, dx	;@0F853
	mov	ah, 9	;@0F854
	call	dword ptr ds:[33h]	;@0F856
	or	ax, ax	;@0F85A
	je	@@3	;@0F85C
	mov	word ptr ds:[37h], dx	;@0F85E
	mov	ah, 0Ch	;@0F862
	call	dword ptr ds:[33h]	;@0F864
	or	ax, ax	;@0F868
	je	@@3	;@0F86A
	mov	word ptr ds:[2Ah], bx	;@0F86C
	mov	word ptr ds:[2Ch], dx	;@0F870
	mov	word ptr ds:[39h], bx	;@0F874
	mov	word ptr ds:[3Bh], dx	;@0F878
	mov	ax, bx	;@0F87C
	add	ax, si	;@0F87E
	adc	dx, di	;@0F880
	jmp	short @@5	;@0F882
@@3:	jmp	@@6	;@0F884
@@4:	mov	word ptr ds:[2Ah], ax	;@0F887
	mov	word ptr ds:[2Ch], dx	;@0F88A
	xor	bx, bx	;@0F88E
	mov	es, bx	;@0F890
	push	ds	;@0F892
	mov	bx, 177h	;@0F893
	mov	ds, bx	;@0F896
	mov	bx, word ptr es:[64h]	;@0F898
	mov	word ptr ds:[2Fh], bx	;@0F89D
	mov	bx, word ptr es:[66h]	;@0F8A1
	mov	word ptr ds:[31h], bx	;@0F8A6
	mov	word ptr es:[64h], 3Fh	;@0F8AA
	mov	word ptr es:[66h], 177h	;@0F8B1
	mov	word ptr ds:[3Ah], ax	;@0F8B8
	mov	byte ptr ds:[3Ch], dl	;@0F8BB
	add	ax, si	;@0F8BF
	adc	dx, di	;@0F8C1
	mov	word ptr ds:[2Ch], ax	;@0F8C3
	mov	byte ptr ds:[2Eh], dl	;@0F8C6
	pop	ds	;@0F8CA
@@5:	mov	word ptr ds:[2Eh], ax	;@0F8CB
	mov	word ptr ds:[30h], dx	;@0F8CE
	xor	ax, ax	;@0F8D2
	jmp	short @@7	;@0F8D4
@@6:	mov	ax, 0FFFFh	;@0F8D6
@@7:	pop	di	;@0F8D9
	pop	si	;@0F8DA
	pop	ds	;@0F8DB
	pop	bp	;@0F8DC
	retf	8	;@0F8DD
	push	bp	;@0F8E0
	mov	bp, sp	;@0F8E1
	push	ds	;@0F8E3
	mov	ds, word ptr cs:[295Dh]	;@0F8E4
	cmp	byte ptr ds:[32h], 0	;@0F8E9
	je	@@9	;@0F8EE
	cmp	word ptr ds:[37h], 0	;@0F8F0
	je	@@8	;@0F8F5
	mov	ah, 0Dh	;@0F8F7
	mov	dx, word ptr ds:[37h]	;@0F8F9
	call	dword ptr ds:[33h]	;@0F8FD
	mov	ah, 0Ah	;@0F901
	mov	dx, word ptr ds:[37h]	;@0F903
	call	dword ptr ds:[33h]	;@0F907
	jmp	short @@9	;@0F90B
@@8:	xor	ax, ax	;@0F90D
	mov	es, ax	;@0F90F
	mov	ax, word ptr es:[66h]	;@0F911
	cmp	ax, 177h	;@0F915
	jne	@@9	;@0F918
	push	ds	;@0F91A
	mov	ds, ax	;@0F91B
	mov	ax, word ptr ds:[2Fh]	;@0F91D
	mov	word ptr es:[64h], ax	;@0F920
	mov	ax, word ptr ds:[31h]	;@0F924
	mov	word ptr es:[66h], ax	;@0F927
	pop	ds	;@0F92B
	mov	byte ptr ds:[32h], 0	;@0F92C
@@9:	pop	ds	;@0F931
	pop	bp	;@0F932
	retf	;@0F933
MOVE_EXTENDED_MEMORY:	push	ds	;@0F934
	push	es	;@0F935
	add	si, 1	;@0F936
	adc	di, 0	;@0F939
	and	si, -2	;@0F93C
	cld	;@0F93F
	mov	ds, word ptr cs:[295Dh]	;@0F940
	cmp	word ptr ds:[37h], 0	;@0F945
	je	@@5	;@0F94A
	mov	word ptr ds:[3Dh], si	;@0F94C
	mov	word ptr ds:[3Fh], di	;@0F950
	cmp	dl, 10h	;@0F954
	jb	@@1	;@0F957
	mov	si, word ptr ds:[37h]	;@0F959
	mov	word ptr ds:[41h], si	;@0F95D
	sub	ax, word ptr ds:[39h]	;@0F961
	sbb	dx, word ptr ds:[3Bh]	;@0F965
	jmp	@@2	;@0F969
@@1:	mov	word ptr ds:[41h], 0	;@0F96C
	ror	dx, 4	;@0F972
@@2:	mov	word ptr ds:[43h], ax	;@0F975
	mov	word ptr ds:[45h], dx	;@0F978
	cmp	cl, 10h	;@0F97C
	jb	@@3	;@0F97F
	mov	si, word ptr ds:[37h]	;@0F981
	mov	word ptr ds:[47h], si	;@0F985
	sub	bx, word ptr ds:[39h]	;@0F989
	sbb	cx, word ptr ds:[3Bh]	;@0F98D
	jmp	@@4	;@0F991
@@3:	mov	word ptr ds:[47h], 0	;@0F994
	ror	cx, 4	;@0F99A
@@4:	mov	word ptr ds:[49h], bx	;@0F99D
	mov	word ptr ds:[4Bh], cx	;@0F9A1
	mov	ah, 0Bh	;@0F9A5
	nosmart
	lea	si, ds:[3Dh]	;@0F9A7
	smart
	call	dword ptr ds:[33h]	;@0F9AB
	or	ax, ax	;@0F9AF
	jne	@@7	;@0F9B1
	stc	;@0F9B3
	jmp	short @@6	;@0F9B4
@@5:	shr	di, 1	;@0F9B6
	rcr	si, 1	;@0F9B8
	mov	word ptr ds:[4Fh], ax	;@0F9BA
	mov	byte ptr ds:[51h], dl	;@0F9BD
	mov	word ptr ds:[57h], bx	;@0F9C1
	mov	byte ptr ds:[59h], cl	;@0F9C5
	mov	cx, si	;@0F9C9
	nosmart
	lea	si, ds:[3Dh]	;@0F9CB
	smart
	push	ds	;@0F9CF
	pop	es	;@0F9D0
	mov	ah, 87h	;@0F9D1
	int	15h	;@0F9D3
	jae	@@7	;@0F9D5
@@6:	sbb	ax, ax	;@0F9D7
	stc	;@0F9D9
	jmp	short @@8	;@0F9DA
@@7:	xor	ax, ax	;@0F9DC
@@8:	pop	es	;@0F9DE
	pop	ds	;@0F9DF
	ret	;@0F9E0
	db	0, 0	;@0F9E1
CODE_ALIAS_SELECTOR	dw	0	; a code alias selector, set at start-up	;@0F9E3
RH_DISPATCH_NODE:	pop	ax	;@0F9E5
	mov	bx, sp	;@0F9E6
	xchg	word ptr ss:[bx+8], ax	;@0F9E8
	mov	bx, ax	;@0F9EC
	mov	bl, byte ptr [bx+16h]	;@0F9EE
	xor	bh, bh	;@0F9F1
	shl	bx, 1	;@0F9F3
	shl	bx, 1	;@0F9F5
	mov	es, word ptr cs:[2CB1h]	;@0F9F7
	call	dword ptr es:[bx]	;@0F9FC
	ret	;@0F9FF
REGISTER_FAR_CALLBACK:	push	bp	;@0FA00
	mov	bp, sp	;@0FA01
	push	ds	;@0FA03
	mov	ds, word ptr cs:[295Dh]	;@0FA04
	mov	cx, word ptr cs:[2CB1h]	;@0FA09
	jcxz	@@7	;@0FA0E
	mov	es, cx	;@0FA10
	mov	ax, word ptr [bp+4]	;@0FA12
	mov	dx, word ptr [bp+6]	;@0FA15
	mov	cx, word ptr ds:[12h]	;@0FA18
	shr	cx, 1	;@0FA1C
	shr	cx, 1	;@0FA1E
	xor	bx, bx	;@0FA20
@@1:	cmp	word ptr es:[bx+2], dx	;@0FA22
	jne	@@2	;@0FA26
	cmp	word ptr es:[bx], ax	;@0FA28
	je	@@5	;@0FA2B
@@2:	add	bx, 4	;@0FA2D
	loop	@@1	;@0FA30
	mov	bx, word ptr ds:[12h]	;@0FA32
	cmp	bx, word ptr ds:[10h]	;@0FA36
	jb	@@4	;@0FA3A
	cmp	bx, 100h	;@0FA3C
	jb	@@3	;@0FA40
	xor	bx, bx	;@0FA42
	jmp	@@6	;@0FA44
@@3:	mov	ax, 1000h	;@0FA47
	push	ax	;@0FA4A
	push	ax	;@0FA4B
	push	word ptr cs:[2CB3h]	;@0FA4C
	mov	ax, 2CB1h	;@0FA51
	push	ax	;@0FA54
	add	bx, 10h	;@0FA55
	push	bx	;@0FA58
	call	far ptr PM_0E758	;@0FA59
	xor	bx, bx	;@0FA5E
	or	ax, ax	;@0FA60
	jne	@@6	;@0FA62
@@4:	mov	es, word ptr cs:[2CB1h]	;@0FA64
	mov	bx, word ptr ds:[12h]	;@0FA69
	mov	ax, word ptr [bp+4]	;@0FA6D
	mov	word ptr es:[bx], ax	;@0FA70
	mov	ax, word ptr [bp+6]	;@0FA73
	mov	word ptr es:[bx+2], ax	;@0FA76
	add	word ptr ds:[12h], 4	;@0FA7A
@@5:	shr	bx, 1	;@0FA7F
	shr	bx, 1	;@0FA81
@@6:	mov	ax, bx	;@0FA83
	pop	ds	;@0FA85
	pop	bp	;@0FA86
	ret	4	;@0FA87
@@7:	mov	es, word ptr cs:[295Fh]	;@0FA8A
	mov	al, byte ptr es:[38Eh]	;@0FA8F
	push	ax	;@0FA93
	mov	byte ptr es:[38Eh], 0	;@0FA94
	push	word ptr cs:[2CB3h]	;@0FA9A
	mov	ax, 2CB1h	;@0FA9F
	push	ax	;@0FAA2
	mov	ax, 10h	;@0FAA3
	push	ax	;@0FAA6
	call	far ptr PM_0E348	;@0FAA7
	mov	es, word ptr cs:[295Fh]	;@0FAAC
	pop	bx	;@0FAB1
	mov	byte ptr es:[38Eh], bl	;@0FAB2
	xor	bx, bx	;@0FAB7
	or	ax, ax	;@0FAB9
	jne	@@6	;@0FABB
	mov	word ptr ds:[10h], 10h	;@0FABD
	mov	word ptr ds:[12h], 4	;@0FAC3
	jmp	@@4	;@0FAC9
FIND_LINEAR_ENTRY_1:	mov	bx, sp	;@0FACB
	xchg	word ptr ss:[bx+8], dx	;@0FACD
	xchg	word ptr ss:[bx+6], ax	;@0FAD1
	pop	bx	;@0FAD5
	pop	es	;@0FAD6
	pop	cx	;@0FAD7
	push	dx	;@0FAD8
	push	ax	;@0FAD9
	push	cx	;@0FADA
	push	es	;@0FADB
	push	bx	;@0FADC
	jmp	far ptr PM_0E758	;@0FADD
FIND_LINEAR_ENTRY_2:	mov	bx, sp	;@0FAE2
	xchg	word ptr ss:[bx+6], dx	;@0FAE4
	xchg	word ptr ss:[bx+4], ax	;@0FAE8
	pop	bx	;@0FAEC
	pop	es	;@0FAED
	push	dx	;@0FAEE
	push	ax	;@0FAEF
	xor	cx, cx	;@0FAF0
	push	cx	;@0FAF2
	push	es	;@0FAF3
	push	bx	;@0FAF4
	jmp	far ptr PM_0E758	;@0FAF5
RESIZE_POOL_BLOCK:	mov	dx, 1000h	;@0FAFA
	mov	ax, dx	;@0FAFD
	jmp	FIND_LINEAR_ENTRY_1	;@0FAFF
	mov	dx, 20h	;@0FB01
	mov	ax, dx	;@0FB04
	jmp	FIND_LINEAR_ENTRY_2	;@0FB06
	xor	dx, dx	;@0FB08
	mov	ax, 20h	;@0FB0A
	jmp	FIND_LINEAR_ENTRY_2	;@0FB0D
HEAP_MODE_SET_BIT13:	mov	dx, 2000h	;@0FB0F
	mov	ax, dx	;@0FB12
	jmp	FIND_LINEAR_ENTRY_2	;@0FB14
FIX_HEAP_NODE_LOW:	mov	dx, 8	;@0FB16
	mov	ax, dx	;@0FB19
	jmp	FIND_LINEAR_ENTRY_2	;@0FB1B
	mov	dx, 10h	;@0FB1D
	mov	ax, dx	;@0FB20
	jmp	FIND_LINEAR_ENTRY_2	;@0FB22
	xor	dx, dx	;@0FB24
	mov	ax, 18h	;@0FB26
	jmp	FIND_LINEAR_ENTRY_2	;@0FB29
	mov	dx, 808h	;@0FB2B
	mov	ax, dx	;@0FB2E
	jmp	FIND_LINEAR_ENTRY_1	;@0FB30
	mov	dx, 810h	;@0FB32
	mov	ax, dx	;@0FB35
	jmp	FIND_LINEAR_ENTRY_1	;@0FB37
	mov	dx, 2008h	;@0FB39
	mov	ax, dx	;@0FB3C
	jmp	FIND_LINEAR_ENTRY_2	;@0FB3E
	mov	dx, 40h	;@0FB40
	mov	ax, dx	;@0FB43
	jmp	FIND_LINEAR_ENTRY_2	;@0FB45
HEAP_MODE_SET_BITS56:	mov	dx, 60h	;@0FB47
	mov	ax, dx	;@0FB4A
	jmp	FIND_LINEAR_ENTRY_2	;@0FB4C
	xor	dx, dx	;@0FB4E
	mov	ax, 40h	;@0FB50
	jmp	FIND_LINEAR_ENTRY_2	;@0FB53
	retf	;@0FB55
	jmp	far ptr PM_0E42C	;@0FB56
CODE2	ends
	end
