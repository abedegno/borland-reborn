; USAGE.ASM: PRINT_USAGE_AND_EXIT writes the usage text and ends the program with exit code 0.
; The same as bcc's USAGE.C, but in the resident code of BCCX.OVY a far call within the segment is push cs and a near call.
	.286p

STR_SYNTAX_IS_BCC_OPTIONS	equ	7Eh	; the text's offset in DGROUP

	extrn	C0_TERMINATE_1F:far
	extrn	WRITE_STDOUT_STRING:near
F00410	segment byte public 'CODE'
	assume	cs:F00410
PRINT_USAGE_AND_EXIT:
	push	bp
	mov	bp, sp
	push	ds
	mov	ax, STR_SYNTAX_IS_BCC_OPTIONS
	push	ax
	push	cs
	call	WRITE_STDOUT_STRING
	xor	ax, ax
	push	ax
	call	C0_TERMINATE_1F
	pop	cx
	pop	bp
	retf
F00410	ends
	end
