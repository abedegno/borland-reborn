	.286p
	locals
S002F	segment at 2Fh
	org	9Fh
PM_005AF	label	far
	org	13Ch
PM_0064C	label	far
	org	4D6h
PM_009E6	label	far
	org	4F8h
PM_00A08	label	far
	org	50Fh
PM_00A1F	label	far
S002F	ends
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
S005F	segment at 5Fh
	org	0C6h
PM_05E56	label	far
	org	10Dh
PM_05E9D	label	far
S005F	ends

F05E60	segment byte public 'CODE'
	assume	cs:F05E60
_OUT_OF_MEMORY_HANDLER:	push	bp	;@05F8E
	mov	bp, sp	;@05F8F
	push	ds	;@05F91
	mov	ax, 7A4Eh	;@05F92
	push	ax	;@05F95
	call	far ptr PM_028CA	;@05F96
	push	ds	;@05F9B
	mov	ax, 7A56h	;@05F9C
	push	ax	;@05F9F
	call	far ptr PM_028CA	;@05FA0
	cmp	word ptr ds:[1504h], 0	;@05FA5
	jne	@@1	;@05FAA
	mov	byte ptr ds:[1719h], 0	;@05FAC
	mov	ax, 6	;@05FB1
	push	ax	;@05FB4
	call	far ptr PM_05E9D	;@05FB5
	pop	cx	;@05FBA
	mov	ax, 1	;@05FBB
	push	ax	;@05FBE
	call	far ptr PM_005AF	;@05FBF
	jmp	short @@2	;@05FC4
@@1:	mov	ax, 6	;@05FC6
	push	ax	;@05FC9
	call	far ptr PM_05E56	;@05FCA
	pop	cx	;@05FCF
@@2:	pop	bp	;@05FD0
	retf	;@05FD1
F05E60	ends
	end