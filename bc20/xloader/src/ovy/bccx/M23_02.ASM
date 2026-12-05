	.286p
	locals
S0288	segment at 288h
	org	20h
PM_0AEC0	label	far
	org	25h
PM_0AEC5	label	far
	org	2Ah
PM_0AECA	label	far
	org	2Fh
PM_0AECF	label	far
	org	39h
PM_0AED9	label	far
	org	3Eh
PM_0AEDE	label	far
S0288	ends
S0330	segment at 330h
	org	20h
PM_0B6E0	label	far
	org	25h
PM_0B6E5	label	far
	org	2Ah
PM_0B6EA	label	far
S0330	ends

O118	segment byte public 'CODE'
	assume	cs:O118
REQUIRE_TOKEN_BODY:	push	bp	;@4D2E6
	mov	bp, sp	;@4D2E7
	mov	ax, word ptr ds:[60DEh]	;@4D2E9
	cmp	ax, word ptr [bp+8]	;@4D2EC
	jne	@@1	;@4D2EF
	call	far ptr PM_0B6E5	;@4D2F1
	jmp	short @@2	;@4D2F6
@@1:	push	word ptr [bp+6]	;@4D2F8
	call	far ptr PM_0AED9	;@4D2FB
@@2:	pop	bp	;@4D300
	retf	4	;@4D301
O118	ends
	end