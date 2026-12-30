; opts: /T
; LXLSH@: long shift left for the compiler, DX:AX by CL bits.
	INCLUDE	CODERULE.ASI

Code_Seg@
	PUBLIC	LXLSH@, F_LXLSH@, N_LXLSH@

N_LXLSH@:				; the near call: put CS under the return address and go on
	pop	bx
	push	cs
	push	bx
LXLSH@	PROC	FAR
F_LXLSH@	LABEL	FAR
	cmp	cl, 16
	jae	@@words
	mov	bx, ax			; the bits that cross from one word to the other
	shl	ax, cl
	shl	dx, cl
	neg	cl
	add	cl, 16
	shr	bx, cl
	or	dx, bx
	ret
@@words:
	sub	cl, 16
	xchg	ax, dx
	xor	ax, ax
	shl	dx, cl
	ret
LXLSH@	ENDP
Code_EndS@
	END
