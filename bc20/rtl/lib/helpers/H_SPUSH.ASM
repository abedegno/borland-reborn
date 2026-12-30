; opts: /T
; SPUSH@: pushes the structure of CX bytes at DX:AX on the stack, for the compiler.
	INCLUDE	CODERULE.ASI

Code_Seg@
	PUBLIC	SPUSH@, F_SPUSH@, N_SPUSH@

N_SPUSH@:				; the near call: make room, then a far return address
	pop	bx
	sub	sp, cx
	push	cs
	jmp	SHORT copy
SPUSH@	PROC	FAR
F_SPUSH@	LABEL	FAR
	pop	bx			; move the return address below the new room
	pop	es
	sub	sp, cx
	push	es
copy:
	push	bx
	push	di
	push	ds
	mov	di, sp
	add	di, 8			; di, ds, and the return address
	mov	bx, ss
	mov	es, bx
	mov	ds, dx
	xchg	ax, si			; ax keeps si
	cld
	shr	cx, 1
	rep movsw
	adc	cx, cx			; the odd byte
	rep movsb
	xchg	ax, si
	pop	ds
	pop	di
	ret
SPUSH@	ENDP
Code_EndS@
	END
