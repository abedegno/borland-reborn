; opts: /T
; F_SCOPY@: copies a structure of CX bytes, for the compiler, in the models with far code. Both addresses are on
; the stack, and it removes them. SCOPY@ is its name in 2.0.
	INCLUDE	CODERULE.ASI

Code_Seg@
	PUBLIC	SCOPY@, F_SCOPY@

SCOPY@	PROC	FAR
F_SCOPY@	LABEL	FAR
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
SCOPY@	ENDP
Code_EndS@
	END
