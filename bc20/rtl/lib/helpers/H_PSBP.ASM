; opts: /T
; PSBP@: the difference of two huge pointers in bytes, DX:AX - CX:BX, for the compiler.
	INCLUDE	CODERULE.ASI

Code_Seg@
	PUBLIC	PSBP@, F_PSBP@, N_PSBP@

N_PSBP@:				; the near call: put CS under the return address and go on
	pop	es
	push	cs
	push	es
PSBP@	PROC	FAR
F_PSBP@	LABEL	FAR
	push	di
	mov	di, cx
	mov	ch, dh			; ch:dx = linear address of the first pointer
	mov	cl, 4
	shl	dx, cl
	shr	ch, cl
	add	dx, ax
	adc	ch, 0
	mov	ax, di			; ah:bx = linear address of the second
	shl	di, cl
	shr	ah, cl
	add	bx, di
	adc	ah, 0
	sub	dx, bx
	sbb	ch, ah
	mov	al, ch
	cbw
	xchg	ax, dx
	pop	di
	ret
PSBP@	ENDP
Code_EndS@
	END
