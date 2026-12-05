	.286p
	locals
S001F	segment at 1Fh
	org	146h
PM_00246	label	far
	org	29Bh
PM_0039B	label	far
	org	3A9h
PM_004A9	label	far
S001F	ends

	extrn	WRITE_STDOUT_STRING:near
F00410	segment byte public 'CODE'
	assume	cs:F00410
PRINT_USAGE_AND_EXIT:	push	bp	;@00908
	mov	bp, sp	;@00909
	push	ds	;@0090B
	mov	ax, 7Eh	;@0090C
	push	ax	;@0090F
	push	cs	;@00910
	call	WRITE_STDOUT_STRING	;@00911
	xor	ax, ax	;@00914
	push	ax	;@00916
	call	far ptr PM_00246	;@00917
	pop	cx	;@0091C
	pop	bp	;@0091D
	retf	;@0091E
F00410	ends
	end