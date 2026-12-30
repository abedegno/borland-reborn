; opts: /T
; LDIV@, LUDIV@, LMOD@, LUMOD@: long division and remainder, signed and unsigned, for the compiler.
; Both numbers are on the stack, and they are removed. The result is in DX:AX.
	INCLUDE	CODERULE.ASI

; what is wanted, in DI
UNSIGNED	EQU	1
REMAINDER	EQU	2
NEG_QUOTIENT	EQU	4
NEG_REMAINDER	EQU	8

Code_Seg@
	PUBLIC	LDIV@, F_LDIV@, N_LDIV@
	PUBLIC	LUDIV@, F_LUDIV@, N_LUDIV@
	PUBLIC	LMOD@, F_LMOD@, N_LMOD@
	PUBLIC	LUMOD@, F_LUMOD@, N_LUMOD@

; a near call: put CS under the return address and go on as a far one
NearEntry	MACRO
	pop	cx
	push	cs
	push	cx
	ENDM

LDIVIDE	PROC	FAR
	ARG	number:DWORD, divisor:DWORD = ARGS

N_LDIV@	LABEL	NEAR
	NearEntry
LDIV@	LABEL	FAR
F_LDIV@	LABEL	FAR
	xor	cx, cx
	jmp	SHORT common

N_LUDIV@	LABEL	NEAR
	NearEntry
LUDIV@	LABEL	FAR
F_LUDIV@	LABEL	FAR
	mov	cx, UNSIGNED
	jmp	SHORT common

N_LMOD@	LABEL	NEAR
	NearEntry
LMOD@	LABEL	FAR
F_LMOD@	LABEL	FAR
	mov	cx, REMAINDER
	jmp	SHORT common

N_LUMOD@	LABEL	NEAR
	NearEntry
LUMOD@	LABEL	FAR
F_LUMOD@	LABEL	FAR
	mov	cx, UNSIGNED+REMAINDER

common:
	push	bp
	push	si
	push	di
	mov	bp, sp
	mov	di, cx
FRAME	EQU	4			; si and di were pushed after bp
	mov	ax, WORD PTR number+FRAME
	mov	dx, WORD PTR number+FRAME+2
	mov	bx, WORD PTR divisor+FRAME
	mov	cx, WORD PTR divisor+FRAME+2
	or	cx, cx
	jnz	@@long
	or	dx, dx
	jz	@@short
	or	bx, bx
	jz	@@short			; division by zero: let DIV raise the interrupt
@@long:
	test	di, UNSIGNED
	jnz	@@positive
	or	dx, dx
	jns	@@numberDone
	neg	dx
	neg	ax
	sbb	dx, 0
	or	di, NEG_QUOTIENT+NEG_REMAINDER
@@numberDone:
	or	cx, cx
	jns	@@positive
	neg	cx
	neg	bx
	sbb	cx, 0
	xor	di, NEG_QUOTIENT
@@positive:
	mov	bp, cx			; bp:bx = divisor
	mov	cx, 32
	push	di
	xor	di, di			; di:si = remainder so far
	xor	si, si
@@nextBit:
	shl	ax, 1
	rcl	dx, 1
	rcl	si, 1
	rcl	di, 1
	cmp	di, bp
	jb	@@tooSmall
	ja	@@subtract
	cmp	si, bx
	jb	@@tooSmall
@@subtract:
	sub	si, bx
	sbb	di, bp
	inc	ax
@@tooSmall:
	loop	@@nextBit
	pop	bx
	test	bx, REMAINDER
	jz	@@sign
	mov	ax, si
	mov	dx, di
	shr	bx, 1			; NEG_REMAINDER moves to where NEG_QUOTIENT is
@@sign:
	test	bx, NEG_QUOTIENT
	jz	@@done
	neg	dx
	neg	ax
	sbb	dx, 0
@@done:
	pop	di
	pop	si
	pop	bp
	ret	ARGS

@@short:				; both high words are 0
	div	bx
	test	di, REMAINDER
	jz	@@quotient
	xchg	ax, dx
@@quotient:
	xor	dx, dx
	jmp	SHORT @@done
LDIVIDE	ENDP
Code_EndS@
	END
