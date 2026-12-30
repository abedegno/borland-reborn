; opts: /T /E
; library: MATH
; N_FTOL@: the number on top of the 8087's stack to a long in DX:AX, towards 0, for the compiler
; (a near call).
	INCLUDE	CODERULE.ASI

control	EQU	WORD PTR [bp-2]
round	EQU	BYTE PTR [bp-1]		; the half with the rounding control
result	EQU	[bp-10]

Code_Seg@

	PUBLIC	N_FTOL@

N_FTOL@	PROC	NEAR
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
N_FTOL@	ENDP
Code_EndS@
	END
