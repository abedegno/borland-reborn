; opts: /T
; SCOPY@: copies a structure of CX bytes, for the compiler. Both addresses are on the stack, and it
; removes them.
	INCLUDE	CODERULE.ASI

Code_Seg@
	PUBLIC	SCOPY@, F_SCOPY@, N_SCOPY@

N_SCOPY@:				; the near call: put CS under the return address and go on
	pop	es
	push	cs
	push	es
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
