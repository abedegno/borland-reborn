; segment: 1 at 031D
; in BCC: 1 at 031D
; opts: /ml
; RPSBP.ASM: the difference of two huge pointers in bytes, dx:ax - cx:bx, for the compiler

CODE0		segment	byte public 'CODE'
		assume	cs:CODE0
		public	F_PSBP@
F_PSBP@		proc	far
		push	di
		mov	di, cx
		mov	ch, dh			; ch:dx = the first one's address, 20 bits
		mov	cl, 4
		shl	dx, cl
		shr	ch, cl
		add	dx, ax
		adc	ch, 0
		mov	ax, di			; ah:bx = the second one's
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
F_PSBP@		endp
CODE0		ends
		end
