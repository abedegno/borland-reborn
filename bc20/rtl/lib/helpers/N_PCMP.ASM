; opts: /T
; N_PCMP@: compares two huge pointers, DX:AX with CX:BX, by linear address, for the compiler.
	INCLUDE	CODERULE.ASI

Code_Seg@
	PUBLIC	N_PCMP@
N_PCMP@	PROC	NEAR
	push	cx
	mov	ch, al
	mov	cl, 4
	shr	ax, cl
	add	dx, ax
	mov	al, ch
	mov	ah, bl
	shr	bx, cl
	pop	cx
	add	cx, bx
	mov	bl, ah
	and	ax, 0Fh
	and	bx, 0Fh
	cmp	dx, cx
	jne	@@done
	cmp	ax, bx
@@done:	ret
N_PCMP@	ENDP
Code_EndS@
	END
