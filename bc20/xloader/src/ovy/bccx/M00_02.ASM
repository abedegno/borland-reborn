	.286p
	locals

	extrn	CTRL_C_HANDLER_ENTRY:near
	extrn	EXIT:near
F00410	segment byte public 'CODE'
	assume	cs:F00410
LINE_HOOK:	push	bp	;@004CF
	mov	bp, sp	;@004D0
	push	cs	;@004D2
	call	CTRL_C_HANDLER_ENTRY	;@004D3
	mov	ax, 100h	;@004D6
	push	ax	;@004D9
	push	cs	;@004DA
	call	EXIT	;@004DB
	pop	bp	;@004DE
	retf	;@004DF
F00410	ends
	end