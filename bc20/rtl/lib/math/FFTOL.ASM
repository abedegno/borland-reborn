; opts: /T /E
; library: MATH
; F_FTOL@: the number on top of the 8087's stack to a long in DX:AX, towards 0, for the compiler
; (a far call). FTOL@ is its older name.
	INCLUDE	CODERULE.ASI

control	EQU	WORD PTR [bp-2]
round	EQU	BYTE PTR [bp-1]		; the half with the rounding control
result	EQU	[bp-10]

Code_Seg@
	PUBLIC	FTOL@
	PUBLIC	F_FTOL@
FTOL@	LABEL	FAR
F_FTOL@	PROC	FAR
	push	bp
	mov	bp, sp
	sub	sp, 10
	fstcw	control
	fwait
	mov	al, round
	or	round, 0Ch		; round towards 0
	fldcw	control
	fistp	QWORD PTR result
	mov	round, al
	fldcw	control
	mov	ax, WORD PTR result
	mov	dx, WORD PTR result+2
	mov	sp, bp
	pop	bp
	ret
F_FTOL@	ENDP
Code_EndS@
	END
