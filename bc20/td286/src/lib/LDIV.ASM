; td286: seg001
; td286 bc30: seg001
; td286 part: 04E5-0588
; td286 bc30 part: 0568-060B
; LDIV.ASM: LDIV@, LUDIV@, LMOD@, LUMOD@: long division and remainder, signed and unsigned, for the compiler.
; Both numbers are on the stack, and they are removed. The result is in DX:AX. A module of the library's segment,
; and the library's own: LDIV of Turbo C 2.01's library has the same bytes.
	LOCALS

; what is wanted, in DI
UNSIGNED	EQU	1
REMAINDER	EQU	2
NEG_QUOTIENT	EQU	4
NEG_REMAINDER	EQU	8

; the frame: bp, si and di were pushed, and the call was far
number		EQU	[bp+0Ah]
divisor		EQU	[bp+0Eh]
ARGS		EQU	8

_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT
	PUBLIC	LDIV@, LUDIV@, LMOD@, LUMOD@

LDIVIDE	PROC	FAR
LDIV@	LABEL	FAR
	xor	cx, cx
	jmp	SHORT common
LUDIV@	LABEL	FAR
	mov	cx, UNSIGNED
	jmp	SHORT common
LMOD@	LABEL	FAR
	mov	cx, REMAINDER
	jmp	SHORT common
LUMOD@	LABEL	FAR
	mov	cx, UNSIGNED+REMAINDER

common:
	push	bp
	push	si
	push	di
	mov	bp, sp
	mov	di, cx
	mov	ax, WORD PTR number
	mov	dx, WORD PTR number+2
	mov	bx, WORD PTR divisor
	mov	cx, WORD PTR divisor+2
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
	mov	ax, dx
@@quotient:
	xor	dx, dx
	jmp	SHORT @@done
LDIVIDE	ENDP
_TEXT	ENDS
	END
