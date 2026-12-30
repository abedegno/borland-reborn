; opts: /T
; F_LXMUL@: long multiplication for the compiler, DX:AX = DX:AX * CX:BX. Far version.
	INCLUDE	CODERULE.ASI

Code_Seg@
	PUBLIC	F_LXMUL@, LXMUL@
LXMUL@	PROC	FAR
F_LXMUL@	LABEL	FAR
	push	si
	xchg	ax, si			; si = low half of the first number
	xchg	ax, dx			; ax = its high half
	test	ax, ax
	jz	@@noHigh1
	mul	bx
@@noHigh1:
	jcxz	@@noHigh2
	xchg	ax, cx			; cx = high1 * low2, ax = high2
	mul	si
	add	ax, cx
@@noHigh2:
	xchg	ax, si			; si = sum of the cross products
	mul	bx
	add	dx, si
	pop	si
	ret
LXMUL@	ENDP
Code_EndS@
	END
