; opts: /T
; LXRSH@: signed long shift right for the compiler, DX:AX by CL bits.
	INCLUDE	CODERULE.ASI

Code_Seg@
	PUBLIC	LXRSH@, F_LXRSH@, N_LXRSH@

N_LXRSH@:				; the near call: put CS under the return address and go on
	pop	bx
	push	cs
	push	bx
LXRSH@	PROC	FAR
F_LXRSH@	LABEL	FAR
	cmp	cl, 16
	jae	@@words
	mov	bx, dx			; the bits that cross from one word to the other
	shr	ax, cl
	sar	dx, cl
	neg	cl
	add	cl, 16
	shl	bx, cl
	or	ax, bx
	ret
@@words:
	sub	cl, 16
	xchg	ax, dx
	cwd
	sar	ax, cl
	ret
LXRSH@	ENDP
Code_EndS@
	END
