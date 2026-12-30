; opts: /T
; F_PCMP@: compares two huge pointers, DX:AX with CX:BX, by linear address, for the compiler. Far twin of N_PCMP@.
	INCLUDE	CODERULE.ASI

Code_Seg@
	PUBLIC	F_PCMP@, PCMP@
PCMP@	PROC	FAR
F_PCMP@	LABEL	FAR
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
PCMP@	ENDP
Code_EndS@
	END
