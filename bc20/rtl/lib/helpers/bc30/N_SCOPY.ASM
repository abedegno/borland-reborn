; opts: /T
; N_SCOPY@: copies a structure of CX bytes, for the compiler, in the models with near code. Both addresses are on
; the stack, and it removes them.
	INCLUDE	CODERULE.ASI

Code_Seg@
	PUBLIC	N_SCOPY@

N_SCOPY@	PROC	NEAR
	ARG	source:DWORD, dest:DWORD = ARGS
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	lds	si, source
	les	di, dest
	cld
	shr	cx, 1
	rep movsw
	adc	cx, cx			; the odd byte
	rep movsb
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	ARGS
N_SCOPY@	ENDP
Code_EndS@
	END
