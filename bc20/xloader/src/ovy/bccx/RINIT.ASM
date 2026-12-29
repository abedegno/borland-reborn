; RINIT.ASM: ABORT_AFTER_BREAK, what BCC does after Ctrl-Break: the Ctrl-C handler's work, then exit code 100h.
; The same as bcc's RINIT.C, but in the resident code of BCCX.OVY a far call within the segment is push cs and a near call.
	.286p

	extrn	CTRL_C_HANDLER_ENTRY:near
	extrn	EXIT:near
F00410	segment byte public 'CODE'
	assume	cs:F00410
ABORT_AFTER_BREAK:
	push	bp
	mov	bp, sp
	push	cs
	call	CTRL_C_HANDLER_ENTRY
	mov	ax, 100h
	push	ax
	push	cs
	call	EXIT
	pop	bp
	retf
F00410	ends
	end
