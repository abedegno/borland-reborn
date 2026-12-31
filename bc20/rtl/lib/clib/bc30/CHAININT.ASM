; opts: /T
; void _chain_intr(void interrupt (far *target)())
; Called by an interrupt function: leaves it for the handler target, as if that one had got the interrupt.
; BP is at the registers that the interrupt function has pushed: BP, DI, SI, DS, ES, DX, CX, BX, AX. BX and AX are
; loaded from there and target goes in their place, so that RETF goes to it with everything else restored.
	INCLUDE	CODERULE.ASI

SAVED_BX	EQU	14
SAVED_AX	EQU	16

Code_Seg@
PubProc@	_chain_intr, __CDECL__
	pop	ax			; the return address
IF LPROG
	pop	ax
ENDIF
	mov	bx, [bp + SAVED_BX]
	mov	ax, [bp + SAVED_AX]
	pop	word ptr [bp + SAVED_BX]
	pop	word ptr [bp + SAVED_AX]
	mov	sp, bp
	pop	bp
	pop	di
	pop	si
	pop	ds
	pop	es
	pop	dx
	pop	cx
	cli
	retf
EndProc@	_chain_intr, __CDECL__
Code_EndS@
	END
