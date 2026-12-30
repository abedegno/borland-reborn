; opts: /T
; LXURSH@: unsigned long shift right for the compiler, DX:AX by CL bits.
	INCLUDE	CODERULE.ASI

Code_Seg@
	PUBLIC	LXURSH@, F_LXURSH@, N_LXURSH@

N_LXURSH@:				; the near call: put CS under the return address and go on
	pop	bx
	push	cs
	push	bx
LXURSH@	PROC	FAR
F_LXURSH@	LABEL	FAR
	cmp	cl, 16
	jae	@@words
	mov	bx, dx			; the bits that cross from one word to the other
	shr	ax, cl
	shr	dx, cl
	neg	cl
	add	cl, 16
	shl	bx, cl
	or	ax, bx
	ret
@@words:
	sub	cl, 16
	xchg	ax, dx
	xor	dx, dx
	shr	ax, cl
	ret
LXURSH@	ENDP
Code_EndS@
	END
