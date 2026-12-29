; TCHECK.ASM: REQUIRE_TOKEN_BODY(token, error), the parser's "this token must come here": takes it, or reports the error.
; The same as bcc's TCHECK.C.
	.286p
	locals

CURRENT_TOKEN	equ	60DEh		; its offset in DGROUP

	extrn	OV@ADVANCE_TOKEN:far
	extrn	OV@REPORT_CURRENT_TOKEN:far
O118	segment byte public 'CODE'
	assume	cs:O118
REQUIRE_TOKEN_BODY:
	push	bp
	mov	bp, sp
	mov	ax, word ptr ds:[CURRENT_TOKEN]
	cmp	ax, word ptr [bp+8]	; token
	jne	@@1
	call	OV@ADVANCE_TOKEN
	jmp	short @@2
@@1:	push	word ptr [bp+6]	; error
	call	OV@REPORT_CURRENT_TOKEN
@@2:	pop	bp
	retf	4
O118	ends
	end
