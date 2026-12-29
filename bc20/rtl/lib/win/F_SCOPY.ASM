; opts: /T
; library: CWIN
; F_SCOPY@: copies a structure of CX bytes, for the compiler, called far. Both addresses are on the stack, and it
; removes them.
	INCLUDE	RULES.ASI

Code_Seg@
	PUBLIC	SCOPY@, F_SCOPY@

F_SCOPY@	PROC	FAR
SCOPY@	LABEL	FAR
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
F_SCOPY@	ENDP
Code_EndS@
	END
