; opts: /T /MX /e
; library: EMU
; models: s
; EMU086.ASM: the emulator proper, for machines without a coprocessor. The program has int 34h to 3Bh with the rest
; of an 8087 instruction behind it; e086_Entry gets them all, does what the instruction asks for on the
; registers in __emu, and goes on after it. e086_Shortcut (int 3Eh) has the functions the 8087 does not have.
;
; An emulated register is 12 bytes: a mantissa of 64 bits, which is a fraction from 1/2 up to 1 (the highest bit
; is always set), the power of 2 to multiply it by as a word, and the sign as a byte. Zero, and infinity with the
; numbers that are none, have exponents of their own. ST(0) is at __emu.emTop, ST(1) after it, and so on.
; Everything below works with DS = SS and the registers' offsets in SS; ES:DI and ES:SI are the program's memory.
; Turbo C++ 1.01 and Borland C++ 3.0 have some instructions on words where 2.0 has them on bytes.
IFDEF TC101
NOT_BC20	equ	1
ENDIF
IFDEF BC30
NOT_BC20	equ	1
ENDIF
	INCLUDE	_EMULATE.INC
	LOCALS

	EXTRN	__emu:emuData		; in the stack segment
IFDEF BC30
	EXTRN	__fpuint:FAR
ENDIF

EXP_ZERO	equ	0C001h		; exponent of zero
EXP_INFINITY	equ	4001h		; of infinity (mantissa 0 or 8000000000000000h) and of what is not a number

; exceptions, as in the status word: what raise gets in CH
EX_INVALID	equ	1
EX_ZERO_DIVIDE	equ	4
EX_OVERFLOW	equ	8
EX_UNDERFLOW	equ	10h
EX_PRECISION	equ	20h
EX_STACK	equ	40h

; the control word's high byte
PC_MASK		equ	3		; precision: 0 24 bits, 2 53 bits, 3 64 bits
RC_CHOP		equ	0Ch		; rounding: 0 to nearest, 4 down, 8 up, 0Ch to zero. Also the mask for it

; condition codes, in the status word's high byte: C0 1, C1 2, C2 4, C3 40h
CC_LESS		equ	100h
CC_EQUAL	equ	4000h
CC_NONE		equ	4500h		; they cannot be compared

E86_FIRST_INT	equ	34h		; int 34h to 3Bh stand for the ESC byte 0D8h to 0DFh
MOV_SP_SP	equ	0E489h		; an instruction of two bytes that does nothing

KIND_PUSH	equ	0		; indexes in kinds
KIND_DROP	equ	2
KIND_TOP	equ	4
KIND_PUSH_ALSO	equ	6
KIND_TWO_POP	equ	8
KIND_TWO	equ	0Ah

EMU_PROG	SEGMENT PARA PUBLIC 'CODE'
	ASSUME	CS:EMU_PROG, DS:NOTHING, SS:NOTHING
	PUBLIC	e086_Entry, e086_Shortcut
IFNDEF BC30
	PUBLIC	EmuVectorException
ENDIF

		xchg	sp, dx			; match: nothing comes here
; where a register is, for the low three bits of an address byte with a word behind it: 12 times the number
REGISTER_OFFSET	db	0, 12, 24, 36, 48, 60, 72, 84
		db	96, 108, 120, 132, 144, 156, 168, 180

; for an operand of which the exponent says infinity or NaN: BX = 0FFFFh and SI = it, or BX and SI = the two
; operands. If one is a NaN it goes (the one with the larger mantissa) to ES:DI as the result, invalid operation
; is raised, and carry is set. Carry clear: only infinities.
pickNaN	PROC	NEAR
	push	dx
	push	si
	mov	dx, [si+6]		; only infinity: a mantissa of 0 but for its highest bit
	and	dh, 7Fh
	or	dx, [si]
	or	dx, [si+2]
	or	dx, [si+4]
	jnz	@@si_nan
@@si_infinity:
	cmp	bx, 0FFFFh
	je	@@no_nan
	cmp	word ptr [bx+REG_EXPONENT], EXP_INFINITY
	jl	@@no_nan
	mov	dx, [bx+6]
	and	dh, 7Fh
	or	dx, [bx]
	or	dx, [bx+2]
	or	dx, [bx+4]
	jnz	@@take_bx
@@no_nan:
	clc
@@done:
	pop	si
	pop	dx
	ret
@@si_nan:
	cmp	bx, 0FFFFh
	je	@@take_si
	cmp	word ptr [bx+REG_EXPONENT], EXP_INFINITY
	jl	@@take_si
	mov	dx, [bx+6]
	and	dh, 7Fh
	or	dx, [bx]
	or	dx, [bx+2]
	or	dx, [bx+4]
	jz	@@take_si
	mov	dx, [si+6]		; two: compare the mantissas
	cmp	dx, [bx+6]
	ja	@@take_si
	jb	@@take_bx
	mov	dx, [si+4]
	cmp	dx, [bx+4]
	ja	@@take_si
	jb	@@take_bx
	mov	dx, [si+2]
	cmp	dx, [bx+2]
	ja	@@take_si
	jb	@@take_bx
	mov	dx, [si]
	cmp	dx, [bx]
	ja	@@take_si
@@take_bx:
	mov	si, bx
@@take_si:
	push	di
	mov	ch, EX_INVALID
	call	raise
	mov	cx, 6
	cld
	rep	movsw
	stc
	pop	di
	jmp	@@done
pickNaN	ENDP

; the ends of addNumbers for operands with special exponents. BP is set up already.
; the result is a, with the sign that is due
addCopyA:
	mov	al, [si+REG_SIGN]
addCopyWithSign:
	mov	[bp-5], al
	mov	word ptr [bp-4], EXP_INFINITY
	nop				; match: the nops up to addTakeA, and in divideNumbers' ends, are what TASM leaves of forms it kept room for
	jmp	short addTakeA
addInfinities:
	mov	di, [bp+4]
	nop
	call	setNoNumber		; infinity less infinity is no number
addToExit:
	jmp	addExit
addInfiniteA:
	push	bx
	push	di
	mov	bx, di
	mov	di, [bp+4]
	nop
	call	pickNaN
	pop	di
	pop	bx
	jb	addToExit
	cmp	bx, EXP_INFINITY
	jl	addCopyA
	mov	al, [bp-6]		; infinity plus infinity,
	or	al, al
	jnz	addInfinities		; of the same sign?
	jmp	addCopyA
addInfiniteB:
	mov	bx, 0FFFFh
	mov	al, [di+REG_SIGN]
	xor	al, cl
	mov	si, di
	mov	di, [bp+4]
	nop
	call	pickNaN
	jb	addToExit
	jmp	addCopyWithSign
addTakeA:
	mov	ax, [si]
	mov	bx, [si+2]
	mov	cx, [si+4]
	mov	dx, [si+6]
	jmp	addStore

; (a, b, result): offsets of registers in SS, taken off by the callee. result = a - b
subtractNumbers	PROC	NEAR
	mov	cl, 1
	jmp	short addSetUp
subtractNumbers	ENDP

; (a, b, result): result = a + b
a	equ	word ptr [bp+8]
b	equ	word ptr [bp+6]
result	equ	word ptr [bp+4]
guard	equ	byte ptr [bp-2]		; the bits shifted out of the smaller mantissa
exponent	equ	word ptr [bp-4]
sign	equ	byte ptr [bp-5]
opposite	equ	byte ptr [bp-6]	; 1: the signs differ, so that the mantissas are subtracted
addNumbers	PROC	NEAR
	mov	cl, 0
addSetUp:
	push	bp
	mov	bp, sp
	lea	sp, opposite
	push	si
	push	di
	mov	si, a
	mov	di, b
	mov	al, cl
	xor	al, [di+REG_SIGN]
	xor	al, [si+REG_SIGN]
	mov	opposite, al
	mov	ax, [si+REG_EXPONENT]
	mov	bx, [di+REG_EXPONENT]
	cmp	ax, EXP_INFINITY
	jge	addInfiniteA
	cmp	bx, EXP_INFINITY
	jge	addInfiniteB
	cmp	ax, bx			; SI = the one with the larger exponent
	jge	@@a_larger
	xor	cl, [di+REG_SIGN]
	xchg	bx, ax
	xchg	si, di
	jmp	short @@ordered
@@a_larger:
	mov	cl, [si+REG_SIGN]
@@ordered:
	mov	sign, cl
	mov	cx, [si+REG_EXPONENT]
	mov	exponent, cx
	cmp	bx, EXP_ZERO		; the smaller is zero, or too small to matter?
	jle	addTakeA
	sub	ax, bx
	cmp	ax, 41h
	jg	addTakeA
	mov	bx, [di+2]		; DX:CX:BX:AX = the smaller mantissa, DI = by how much to shift it
	mov	cx, [di+4]
	mov	dx, [di+6]
	mov	di, [di]
	xchg	di, ax
	mov	guard, 0
	sub	di, 8			; first by whole bytes
	jl	@@bits
@@byte:
	mov	guard, al
	mov	al, ah
	mov	ah, bl
	mov	bl, bh
	mov	bh, cl
	mov	cl, ch
	mov	ch, dl
	mov	dl, dh
	mov	dh, 0
	sub	di, 8
	jge	@@byte
@@bits:
	and	di, 7
	jz	@@aligned
@@bit:
	shr	dx, 1
	rcr	cx, 1
	rcr	bx, 1
	rcr	ax, 1
	rcr	guard, 1
	dec	di
	jnz	@@bit
@@aligned:
	cmp	opposite, 0
	jne	@@subtract
	add	ax, [si]
	adc	bx, [si+2]
	adc	cx, [si+4]
	adc	dx, [si+6]
	jae	@@round
	rcr	dx, 1			; a carry: one bit to the right
	rcr	cx, 1
	rcr	bx, 1
	rcr	ax, 1
	rcr	guard, 1
	inc	exponent
	jmp	short @@round
@@subtract:
	xor	sign, 1
	sub	ax, [si]
	sbb	bx, [si+2]
	sbb	cx, [si+4]
	sbb	dx, [si+6]
	jae	@@normalize
	xor	sign, 1			; below zero: the other sign, and negate
	not	dx
	not	cx
	not	bx
	not	ax
	neg	guard
	cmc
	adc	ax, di
	adc	bx, di
	adc	cx, di
	adc	dx, di
@@normalize:
	mov	si, 8
@@byte_left:
	or	dh, dh
	jnz	@@check_top
	mov	dh, dl
	mov	dl, ch
	mov	ch, cl
	mov	cl, bh
	mov	bh, bl
	mov	bl, ah
	mov	ah, al
	mov	al, guard
	mov	guard, 0
	sub	exponent, 8
	dec	si
	jge	@@byte_left
	mov	exponent, EXP_ZERO	; nothing left: zero
	mov	sign, 0
	jmp	short addStore
@@bit_left:
	dec	exponent
	shl	guard, 1
	rcl	ax, 1
	rcl	bx, 1
	rcl	cx, 1
	adc	dx, dx
@@check_top:
	jns	@@bit_left
@@round:
	shl	guard, 1
	adc	ax, di
	adc	bx, di
	adc	cx, di
	adc	dx, di
	jae	@@check_range
	rcr	dx, 1
	inc	exponent
@@check_range:
	cmp	exponent, EXP_INFINITY
	jge	@@overflow
	cmp	exponent, EXP_ZERO
	jle	@@underflow
addStore:
	cld
	mov	di, result
	stosw
	xchg	bx, ax
	stosw
	xchg	cx, ax
	stosw
	xchg	dx, ax
	stosw
	mov	ax, exponent
	stosw
	mov	al, sign
	stosb
addExit:
	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret	6
@@overflow:
	mov	ch, 8
	mov	exponent, EXP_INFINITY
	jmp	short @@raise
@@underflow:
	mov	ch, 10h
	mov	exponent, EXP_ZERO
@@raise:
	call	raise
	mov	sign, 0
	sub	ax, ax
	mov	bx, ax
	mov	cx, ax
	cwd
	jmp	addStore
addNumbers	ENDP

; the ends of multiplyNumbers for special operands. CX with the sign is still on the stack.
mulInfinity:
	mov	ax, EXP_INFINITY
mulSpecial:
	mov	di, [bp+4]
	mov	cl, [bp-6]
	call	setSpecial
mulToExit:
	pop	ax
	jmp	mulExit
mulInfiniteB:
	push	di
	mov	bx, di
	mov	di, [bp+4]
	call	pickNaN
	pop	di
	jb	mulToExit
	cmp	word ptr [di+REG_EXPONENT], EXP_ZERO ; times zero?
	jle	mulNoNumber
	jmp	mulInfinity
mulInfiniteA:
	push	si
	mov	bx, 0FFFFh
	mov	si, di
	mov	di, [bp+4]
	call	pickNaN
	pop	si
	jb	mulToExit
	cmp	word ptr [si+REG_EXPONENT], EXP_ZERO
	jg	mulInfinity
mulNoNumber:
	mov	di, [bp+4]
	call	setNoNumber
	jmp	mulToExit
mulOverflow:
	mov	ch, EX_OVERFLOW
	call	raise
	jmp	mulInfinity
mulUnderflow:
	mov	ch, EX_UNDERFLOW
	call	raise
mulZero:
	mov	ax, EXP_ZERO
	jmp	mulSpecial

; (a, b, result): result = a * b
a	equ	word ptr [bp+8]
b	equ	word ptr [bp+6]
multiplyNumbers	PROC	NEAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	cld
	mov	si, a
	mov	di, b
	mov	cl, [si+REG_SIGN]
	xor	cl, [di+REG_SIGN]
	push	cx			; the sign
	mov	dx, EXP_INFINITY
	mov	bx, [di+REG_EXPONENT]
	mov	cx, EXP_ZERO
	mov	ax, [si+REG_EXPONENT]
	cmp	ax, dx
	jge	mulInfiniteB
	cmp	bx, dx
	jge	mulInfiniteA
	cmp	ax, cx
	jle	mulZero
	cmp	bx, cx
	jle	mulZero
	add	ax, bx			; the exponents add up
	dec	ax
	cmp	ax, EXP_INFINITY
	jge	mulOverflow
	inc	ax
	cmp	ax, EXP_ZERO
	jle	mulUnderflow
	push	word ptr [si+6]		; the mantissas for multiply64, which wants BP at them
	push	word ptr [si+4]
	push	word ptr [si+2]
	push	word ptr [si]
	sub	sp, 4
	push	word ptr [di+6]
	push	word ptr [di+4]
	push	word ptr [di+2]
	push	word ptr [di]
	xchg	di, ax			; DI = the exponent
	mov	bp, sp
	call	multiply64
	add	sp, 14h
	or	dx, dx			; the highest bit may be clear
	js	@@round
	dec	di
	shl	si, 1
	rcl	ax, 1
	rcl	bx, 1
	rcl	cx, 1
	rcl	dx, 1
@@round:
	shl	si, 1
	adc	ax, 0
	jae	@@store
	adc	bx, ax
	adc	cx, ax
	adc	dx, ax
	jae	@@store
	rcr	dx, 1
	inc	di
@@store:
	mov	si, di
	mov	di, [bp+1Eh]
	stosw
	xchg	bx, ax
	stosw
	xchg	cx, ax
	stosw
	xchg	dx, ax
	stosw
	xchg	si, ax
	stosw
	pop	ax
	stosb
mulExit:
	pop	di
	pop	si
	pop	bp
	ret	6
multiplyNumbers	ENDP

; DX:CX:BX:AX = the high 64 bits of the product of the fractions at [BP] (8 bytes) and [BP+12], SI the 16 bits
; below them. The lowest partial product is left out but for a guess at its carry. DI is kept.
x0	equ	word ptr [bp]
x1	equ	word ptr [bp+2]
x2	equ	word ptr [bp+4]
x3	equ	word ptr [bp+6]
y0	equ	word ptr [bp+0Ch]
y1	equ	word ptr [bp+0Eh]
y2	equ	word ptr [bp+10h]
y3	equ	word ptr [bp+12h]
multiply64	PROC	NEAR
	push	di
	sub	di, di
	mov	cx, di
	mov	si, di
	test	byte ptr [bp+0Fh], 80h	; instead of x0 * y1 and x1 * y0: half of the other factor
	jz	@@1
	mov	cx, x0
	mov	si, x1
@@1:
	test	byte ptr [bp+3], 80h
	jz	@@column2
	add	cx, y0
	adc	si, y1
	adc	di, di
	test	byte ptr [bp+0Fh], 80h
	jz	@@column2
	dec	di
@@column2:
	sub	bx, bx
	mov	ax, y0
	mul	x2
	add	cx, ax
	adc	si, dx
	adc	di, 0
	mov	ax, y2
	or	ax, ax			; y is often a short number: words that are zero are passed over
	jz	@@no_y2
	mul	x0
	add	cx, ax
	adc	si, dx
	adc	di, 0
	mov	ax, y2
	mul	x1
	add	si, ax
	adc	di, dx
	adc	bx, 0
@@no_y2:
	mov	ax, y0
	mul	x3
	add	si, ax
	adc	di, dx
	adc	bx, 0
	mov	ax, y1
	mul	x2
	add	si, ax
	adc	di, dx
	adc	bx, 0
	mov	ax, y3
	or	ax, ax
	jz	@@column4
	mul	x0
	add	si, ax
	adc	di, dx
	adc	bx, 0
@@column4:
	sub	cx, cx
	push	si
	mov	si, cx
	mov	ax, y1
	mul	x3
	add	di, ax
	adc	bx, dx
	adc	cx, 0
	mov	ax, y2
	or	ax, ax
	jz	@@no_y2_again
	mul	x2
	add	di, ax
	adc	bx, dx
	adc	cx, 0
	mov	ax, y2
	mul	x3
	add	bx, ax
	adc	cx, dx
	adc	si, 0
@@no_y2_again:
	mov	ax, y3
	or	ax, ax
	jz	@@done
	mul	x1
	add	di, ax
	adc	bx, dx
	adc	cx, 0
	adc	si, 0
	mov	ax, y3
	mul	x2
	add	bx, ax
	adc	cx, dx
	adc	si, 0
	mov	ax, y3
	mul	x3
	add	cx, ax
	adc	si, dx
@@done:
	mov	dx, si
	xchg	di, ax
	pop	si
	pop	di
	ret
multiply64	ENDP

; the ends of divideNumbers for special operands. BX = a, DI = b
divInfiniteB:
	mov	si, di
	mov	di, [bp+4]
	nop
	call	pickNaN
	jb	divToExit
	cmp	word ptr [bx+REG_EXPONENT], EXP_INFINITY
	jl	divZero
	call	setNoNumber		; infinity / infinity
	jmp	short divToExit
divInfiniteA:
	mov	si, bx
	mov	bx, 0FFFFh
	mov	di, [bp+4]
	nop
	call	pickNaN
	jb	divToExit
	jmp	short divInfinity
divByZero:
	mov	ch, EX_ZERO_DIVIDE
divRaise:
	call	raise
divInfinity:
	mov	ax, EXP_INFINITY
divSpecial:
	mov	cl, [bp-7]
	nop
	mov	di, [bp+4]
	nop
	call	setSpecial
divToExit:
	jmp	divExit
divUnderflow:
	mov	ch, EX_UNDERFLOW
	call	raise
divZero:
	mov	ax, EXP_ZERO
	jmp	divSpecial
divOverflow:
	mov	ch, 8
	jmp	divRaise
divShort:
	mov	ax, [bp-12h]
	or	ax, [bp-14h]
	jnz	divLong
	jmp	divByWord

; (a, b, result): result = a / b. The mantissa comes in four words, each from a division by b's highest word
; which is then corrected; every remainder can be left below zero, for the next step to make up for.
a	equ	word ptr [bp+8]
b	equ	word ptr [bp+6]
result	equ	word ptr [bp+4]
exponent	equ	word ptr [bp-6]
sign	equ	byte ptr [bp-7]
quotientTop	equ	byte ptr [bp-8]	; 1: the quotient has a 65th bit
quotient3	equ	word ptr [bp-0Ah]
quotient2	equ	word ptr [bp-0Ch]
b3	equ	word ptr [bp-0Eh]
b2	equ	word ptr [bp-10h]
b1	equ	word ptr [bp-12h]
b0	equ	word ptr [bp-14h]
divideNumbers	PROC	NEAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	lea	sp, quotient2
	mov	di, b
	mov	bx, a
	cld
	mov	al, [bx+REG_SIGN]
	xor	al, [di+REG_SIGN]
	mov	sign, al
	mov	si, [di+REG_EXPONENT]
	mov	ax, [bx+REG_EXPONENT]
	cmp	si, EXP_INFINITY
	jge	divInfiniteB
	cmp	ax, EXP_INFINITY
	jge	divInfiniteA
	cmp	si, EXP_ZERO
	jle	divByZero
	cmp	ax, EXP_ZERO
	jle	divZero
	sub	ax, si			; the exponents subtract
	cmp	ax, EXP_INFINITY
	jge	divOverflow
	cmp	ax, EXP_ZERO
	jle	divUnderflow
	mov	dx, [di+6]
	push	dx
	mov	cx, [di+4]
	push	cx
	push	word ptr [di+2]
	push	word ptr [di]
	mov	exponent, ax
	mov	quotientTop, 0
	mov	di, [bx+6]		; DI:SI:CX:BX = a's mantissa. Its lowest words may be all there is of b
	mov	si, [bx+4]
	jcxz	divShort		; b has 16 bits only?
divLong:
	xchg	cx, ax
	mov	cx, [bx+2]
	mov	bx, [bx]
	cmp	di, dx			; a's mantissa the larger: take b off once
	jb	@@word3
	mov	quotientTop, 1
	sub	bx, b0
	sbb	cx, b1
	sbb	si, ax
	sbb	di, dx
	jae	@@word3
	sub	ax, ax			; the remainder is negative: divide it negated
	cwd
	sub	ax, si
	sbb	dx, di
	div	b3
	mov	quotient3, ax
	mul	b3
	add	si, ax
	adc	di, dx
	mov	ax, b2
	mul	quotient3
	add	cx, ax
	adc	si, dx
	adc	di, 0
	mov	ax, b1
	mul	quotient3
	add	bx, ax
	adc	cx, dx
	adc	si, 0
	adc	di, 0
	mov	ax, b0
	mul	quotient3
	neg	quotient3		; and take the quotient off
	sbb	quotientTop, 0
	add	bx, dx
	adc	cx, 0
	adc	si, 0
	adc	di, 0
	xchg	di, ax			; from here on SI:CX:BX:DI is the remainder
IFDEF BC30
	jl	@@to_negative
ELSE
	jl	@@word2_negative
ENDIF
	cmp	si, b3
	jb	@@to_word2
	add	quotient3, 1		; still at least b: once more
	adc	quotientTop, 0
	sub	di, b0
	sbb	bx, b1
	sbb	cx, b2
	sbb	si, b3
@@to_negative:
	jl	@@word2_negative
@@to_word2:
	jmp	@@word2
@@word3:
	mov	ax, si
	mov	dx, di
	div	b3
	mov	quotient3, ax
	mul	b3
	sub	si, ax
	sbb	di, dx
	mov	ax, b2
	mul	quotient3
	sub	cx, ax
	sbb	si, dx
	sbb	di, 0
	mov	ax, b1
	mul	quotient3
	sub	bx, ax
	sbb	cx, dx
	sbb	si, 0
	sbb	di, 0
	mov	ax, b0
	mul	quotient3
	neg	ax
	sbb	bx, dx
	sbb	cx, 0
	sbb	si, 0
	sbb	di, 0
	xchg	di, ax
	jge	@@to_word2		; below zero: b was taken off once too often,
	mov	dx, si			; or more often than that
IFDEF BC30
	neg	dx
	cmp	dx, b3
ELSE
	add	dx, b3
ENDIF
	jb	@@word2_negative
	sub	quotient3, 1
	sbb	quotientTop, 0
	add	di, b0
	adc	bx, b1
	adc	cx, b2
	adc	si, b3
	jge	@@word2
@@word2_negative:
	sub	ax, ax
	cwd
	sub	ax, cx
	sbb	dx, si
	div	b3
	mov	quotient2, ax
	mul	b3
	add	cx, ax
	adc	si, dx
	mov	ax, b2
	mul	quotient2
	add	bx, ax
	adc	cx, dx
	adc	si, 0
	mov	ax, b1
	mul	quotient2
	add	di, ax
	adc	bx, dx
	adc	cx, 0
	adc	si, 0
	mov	ax, b0
	mul	quotient2
	sub	ax, ax
	neg	quotient2
	sbb	quotient3, ax
	sbb	quotientTop, al
	add	di, dx
	adc	bx, ax
	adc	cx, ax
	adc	si, ax
	jl	@@word1_negative
	cmp	cx, b3
	jb	@@to_word1
	add	quotient2, 1
	adc	quotient3, ax
	adc	quotientTop, al
	sub	di, b1
	sbb	bx, b2
	sbb	cx, b3
	jl	@@word1_negative
@@to_word1:
	jmp	@@word1
@@word2:
	mov	ax, cx
	mov	dx, si
	div	b3
	mov	quotient2, ax
	mul	b3
	sub	cx, ax
	sbb	si, dx
	mov	ax, b2
	mul	quotient2
	sub	bx, ax
	sbb	cx, dx
	sbb	si, 0
	mov	ax, b1
	mul	quotient2
	sub	di, ax
	sbb	bx, dx
	sbb	cx, 0
	sbb	si, 0
	mov	ax, b0
	mul	quotient2
	sub	ax, ax
	sub	di, dx
	sbb	bx, ax
	sbb	cx, ax
	sbb	si, ax
	jge	@@word1
	mov	dx, cx
IFDEF BC30
	neg	dx
	cmp	dx, b3
ELSE
	add	dx, b3
ENDIF
	jb	@@word1_negative
	sub	quotient2, 1
	sbb	quotient3, ax
	sbb	quotientTop, al
	add	di, b1
	adc	bx, b2
	adc	cx, b3
	jge	@@word1
@@word1_negative:
	sub	ax, ax
	cwd
	sub	ax, bx
	sbb	dx, cx
	div	b3
	mov	si, ax
	mul	b3
	add	bx, ax
	adc	cx, dx
	mov	ax, b2
	mul	si
	add	di, ax
	adc	bx, dx
	adc	cx, 0
	mov	ax, b1
	mul	si
	sub	ax, ax
	neg	si
	sbb	quotient2, ax
	sbb	quotient3, ax
	sbb	quotientTop, al
	add	di, dx
	adc	bx, ax
	adc	cx, ax
	jl	@@word0_negative
	cmp	bx, b3
	jb	@@to_word0
	add	si, 1
	adc	quotient2, ax
	adc	quotient3, ax
	adc	quotientTop, al
	sub	di, b2
	sbb	bx, b3
	jl	@@word0_negative
@@to_word0:
	jmp	@@word0
@@word1:
	mov	ax, bx
	mov	dx, cx
	div	b3
	mov	si, ax
	mul	b3
	sub	bx, ax
	sbb	cx, dx
	mov	ax, b2
	mul	si
	sub	di, ax
	sbb	bx, dx
	sbb	cx, 0
	mov	ax, b1
	mul	si
	sub	ax, ax
	sub	di, dx
	sbb	bx, ax
	sbb	cx, ax
	jge	@@word0
	mov	dx, bx
IFDEF BC30
	neg	dx
	cmp	dx, b3
ELSE
	add	dx, b3
ENDIF
	jb	@@word0_negative
	sub	si, 1
	sbb	quotient2, ax
	sbb	quotient3, ax
	sbb	quotientTop, al
	add	di, b2
	adc	bx, b3
	jge	@@word0
@@word0_negative:
	mov	ax, b2
	shr	ax, 1			; the last word: only b's two highest words count
	neg	ax
	mov	cx, b3
	add	ax, cx
	sub	dx, dx
	sub	ax, di
	sbb	dx, bx
	mov	bx, quotient2
	mov	di, quotient3
	cmp	dx, cx
	jae	@@word0_most
	div	cx
	sub	dx, cx
	neg	dx
	neg	ax
@@take_off:
	mov	dl, quotientTop
	sbb	si, 0
	jae	@@shift
	sbb	bx, 0
	sbb	di, 0
	sbb	dl, 0
	jmp	short @@shift
@@word0_most:
	sub	ax, ax
	cwd
	stc
	jmp	@@take_off
@@word0_overflow:
	sub	ax, ax
	cwd
	jmp	short @@have_all
@@word0:
	mov	ax, b2
	shr	ax, 1
	neg	ax
	cwd
	add	ax, di
	adc	dx, bx
	mov	bx, quotient2
	mov	di, quotient3
	mov	cx, b3
	cmp	dx, cx
	jae	@@word0_overflow
	div	cx
@@have_all:
	mov	dl, quotientTop
@@shift:
	shr	dl, 1
	jae	@@round
	rcr	di, 1
	rcr	bx, 1
	rcr	si, 1
	rcr	ax, 1
	rcr	dh, 1			; the bit that falls out, for the rounding
	inc	exponent
@@round:
	shr	cx, 1
	sub	ch, dh
	mov	cx, exponent
	adc	ax, 0
	jae	@@check
	adc	si, ax
	adc	bx, ax
	adc	di, ax
	jae	@@check
	rcr	di, 1
	inc	cx
@@check:
	cmp	cx, EXP_INFINITY
	jge	@@too_large
	mov	dx, di
	mov	di, result
	cld
	stosw
	xchg	si, ax
	stosw
	xchg	bx, ax
	stosw
	xchg	dx, ax
	stosw
	xchg	cx, ax
	stosw
	mov	al, sign
	stosb
divExit:
	lea	sp, [bp-4]
	pop	di
	pop	si
	pop	bp
	ret	6
@@too_large:
	jmp	divInfinity
divByWord:
	mov	cx, dx
	mov	dx, di
	xchg	si, ax
	cmp	dx, cx			; b is one word: simple divisions
	jb	@@divide
	sub	dx, cx
	mov	quotientTop, 1
@@divide:
	div	cx
	xchg	di, ax
	mov	ax, [bx+2]
	div	cx
	mov	bx, [bx]
	xchg	bx, ax
	div	cx
	xchg	si, ax
	sub	ax, ax
	div	cx
	jmp	@@have_all
divideNumbers	ENDP

; ST(0) = its square root. match: nothing calls it here
squareRootOfTop	PROC	NEAR
	mov	si, __emu.emTop
squareRootOfTop	ENDP

; the register at SI = its square root
squareRoot	PROC	NEAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	ax, [si+REG_EXPONENT]
	cmp	ax, EXP_ZERO
	jle	@@done
	cmp	ax, EXP_INFINITY
	jge	@@infinity
	cmp	byte ptr [si+REG_SIGN], 0
	jne	@@negative
	call	pushNumber		; an estimate, and one step of Newton's method: (estimate + number / estimate) / 2
	call	estimateRoot
	mov	di, __emu.emTop
	push	si
	push	di
	push	si
	call	divideNumbers
	push	di
	push	si
	push	si
	call	addNumbers
	dec	word ptr [si+REG_EXPONENT] ; halve it
	add	__emu.emTop, EMU_REGISTER
@@done:
	pop	di
	pop	si
	pop	bp
	ret
@@infinity:
	mov	bx, 0FFFFh
	mov	di, si
	call	pickNaN
	jmp	@@done
@@negative:
	mov	ch, EX_INVALID
	call	raise
	mov	di, si
	call	loadZero
	mov	word ptr [di+REG_EXPONENT], EXP_INFINITY ; not a number: the exponent of infinity, with 0 as mantissa. bug: that is infinity
	jmp	@@done
squareRoot	ENDP

; the register at SI = the root of ST(0), to some 32 bits
estimateRoot	PROC	NEAR
	push	si
	push	di
	mov	di, __emu.emTop
	mov	bx, [di+REG_EXPONENT]
	mov	dx, [di+6]
	mov	ax, [di+4]
	mov	cx, [di+2]
	sar	bx, 1			; half the exponent, rounded up
	jae	@@even
	inc	bx
	shr	dx, 1			; odd: half the mantissa
	rcr	ax, 1
	rcr	cx, 1
@@even:
	cmp	dx, 0FFFEh
	jae	@@near_one
	push	bx
	push	cx
	mov	cx, dx
	mov	bx, ax
	mov	si, dx
	stc				; the first guess: (1 + number) / 2
	rcr	si, 1
@@again:
	div	si
	dec	si
	cmp	si, ax
	jbe	@@found
	inc	si
	add	si, ax
	rcr	si, 1
	mov	dx, cx
	mov	ax, bx
	jmp	@@again
@@near_one:
	stc
	rcr	dx, 1
	rcr	ax, 1
	jmp	short @@store
@@found:
	inc	si
	cmp	si, ax
	jae	@@divide
	xchg	si, ax
@@divide:
	pop	cx
	pop	bx
	xchg	cx, ax
	div	si			; one more word
	sub	dx, dx
	add	si, cx
	rcr	si, 1
	rcr	ax, 1
	adc	ax, dx
	adc	dx, si
@@store:
	cld
	sub	cx, cx
	xchg	cx, ax
	stosw
	stosw
	xchg	cx, ax
	stosw
	xchg	dx, ax
	stosw
	xchg	bx, ax
	stosw
	mov	al, 0
	stosb
	pop	di
	pop	si
	ret
estimateRoot	ENDP

; the condition codes for the low three bits of FPREM's quotient: C0 is bit 2, C3 bit 1, C1 bit 0
QUOTIENT_CC	db	0, 2, 40h, 42h, 1, 3, 41h, 43h

; the register at DI = what is left of it after a division by the one at SI, to the end (FPREM stops after 64
; bits). The low three bits of the quotient are in AL and, scattered, in the condition codes.
sign	equ	byte ptr [bp-2]
quotient	equ	word ptr [bp-4]
partialRemainder	PROC	NEAR
	push	bp
	mov	bp, sp
	push	word ptr [di+REG_SIGN]
	lea	sp, [bp-6]
	push	si
	push	di
	mov	ax, [di]
	mov	bx, [di+2]
	mov	cx, [di+4]
	mov	dx, [di+6]
	mov	quotient, 0
	mov	di, [di+REG_EXPONENT]	; DI = how much larger its exponent is
	sub	di, [si+REG_EXPONENT]
	jge	@@compare
	jmp	short @@done
@@back:
	inc	di
	jmp	short @@normalize
@@next_bit:
	dec	di
	jl	@@back
	shl	quotient, 1
	shl	ax, 1
	rcl	bx, 1
	rcl	cx, 1
	adc	dx, dx
	jb	@@fits
	jns	@@next_bit
@@compare:
	cmp	dx, [si+6]
	ja	@@fits
	jb	@@next_bit
	cmp	cx, [si+4]
	ja	@@fits
	jb	@@next_bit
	cmp	bx, [si+2]
	ja	@@fits
	jb	@@next_bit
	cmp	ax, [si]
	jb	@@next_bit
@@fits:
	inc	quotient
	sub	ax, [si]
	sbb	bx, [si+2]
	sbb	cx, [si+4]
	sbb	dx, [si+6]
	or	di, di
	jg	@@next_bit
@@normalize:
	or	dx, dx
	js	@@done
	je	@@word_left
@@left:
	dec	di
	shl	ax, 1
	rcl	bx, 1
	rcl	cx, 1
	adc	dx, dx
	jns	@@left
@@done:
	add	di, [si+REG_EXPONENT]
@@store:
	push	di
	mov	di, [bp-0Ah]
	stosw
	xchg	bx, ax
	stosw
	xchg	cx, ax
	stosw
	xchg	dx, ax
	stosw
	pop	ax
	stosw
	mov	al, sign
	stosb
	and	byte ptr __emu.emStatus+1, 0B8h
	mov	di, 7
	mov	ax, quotient
	cmp	sign, 1
	jne	@@1
	neg	ax
@@1:
	and	di, ax
	mov	dl, byte ptr cs:QUOTIENT_CC[di]
	or	byte ptr __emu.emStatus+1, dl
	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret
@@word_left:
	xchg	dx, cx
	xchg	cx, bx
	xchg	bx, ax
	sub	di, 10h
	or	dx, dx
	jnz	@@normalize
	xchg	dx, cx
	xchg	cx, bx
	sub	di, 10h
IFDEF BC30
	or	dx, dx
	jnz	@@normalize
ENDIF				; bug in 2.0: without this it loses 16 bits
	xchg	dx, cx
	sub	di, 10h
	or	dx, dx
	jnz	@@normalize
@@zero:
	mov	di, EXP_ZERO
	sub	dx, dx
	sub	cx, cx
	sub	bx, bx
	sub	ax, ax
	jmp	@@store
partialRemainder	ENDP

; the ends of compareNumbers for special exponents
compareInfiniteA:
	mov	dx, [si+6]
	and	dh, 7Fh
	or	dx, [si]
	or	dx, [si+2]
	or	dx, [si+4]
	jz	compareCheckB
compareNaN:
	mov	ch, EX_INVALID
	call	raise
	mov	ax, CC_NONE
	jmp	compareSet
compareInfiniteB:
	mov	dx, [di+6]
	and	dh, 7Fh
	or	dx, [di]
	or	dx, [di+2]
	or	dx, [di+4]
	jnz	compareNaN
	jmp	short compareFinite

; (a, b): sets the condition codes, which are also in AX: 0 for a > b, CC_LESS, CC_EQUAL or CC_NONE. With less
; than 64 bits of precision, numbers that differ only a little beyond it are equal.
a	equ	word ptr [bp+6]
b	equ	word ptr [bp+4]
compareNumbers	PROC	NEAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	si, a
	mov	di, b
	mov	ax, [si+REG_EXPONENT]
	mov	bx, [di+REG_EXPONENT]
	cmp	ax, EXP_INFINITY
	jge	compareInfiniteA
compareCheckB:
	cmp	bx, EXP_INFINITY
	jge	compareInfiniteB
compareFinite:
	mov	dx, ax
	cmp	ax, bx
	jg	@@both
	mov	dx, bx
@@both:
	cmp	dx, EXP_ZERO
	jle	@@equal
	mov	cl, [si+REG_SIGN]
	cmp	cl, [di+REG_SIGN]
	jl	@@greater
	jg	@@less
	cmp	ax, bx
	jl	@@a_nearer
	jg	@@a_farther
	mov	ax, [si+6]		; the same exponent
	cmp	ax, [di+6]
	jne	@@differ
	mov	ch, PC_MASK
	and	ch, byte ptr __emu.emControl+1
	jz	@@single
	mov	ax, [si+4]		; 24 bits
	cmp	ax, [di+4]
	jne	@@differ
	mov	ax, [si+2]
	cmp	ax, [di+2]
	jne	@@differ
	cmp	ch, 2
	je	@@double
	mov	ax, [si]
	cmp	ax, [di]
	jne	@@differ
@@equal:
	mov	ax, CC_EQUAL
	jmp	short compareSet
@@differ:
	ja	@@a_farther
@@a_nearer:
	cmp	cl, 0
	jne	@@greater
@@less:
	mov	ax, CC_LESS
	jmp	short compareSet
@@a_farther:
	cmp	cl, 0
	jne	@@less
@@greater:
	mov	ax, 0
compareSet:
	mov	byte ptr __emu.emStatus+1, ah
	pop	di
	pop	si
	pop	bp
	ret	4
@@single:
	mov	bx, [si]
	sub	bx, [di]
	mov	bx, [si+2]
	sbb	bx, [di+2]
	mov	bx, [si+4]
	sbb	bx, [di+4]
	ja	@@single_above
	neg	bx
IFDEF NOT_BC20
	and	bx, 0FF80h
ELSE
	and	bl, 80h
ENDIF
	jz	@@equal
	jmp	@@a_nearer
@@single_above:
IFDEF NOT_BC20
	and	bx, 0FF80h
ELSE
	and	bl, 80h
ENDIF
	jz	@@equal
	jmp	@@a_farther
@@double:
	mov	bx, [si]
	sub	bx, [di]
	ja	@@double_above
	neg	bx
	and	bh, 0FCh
	jz	@@equal
	jmp	@@a_nearer
@@double_above:
	and	bh, 0FCh
	jz	@@equal
	jmp	@@a_farther
compareNumbers	ENDP

; FTST: compares the register at SI with 0
testNumber	PROC	NEAR
	mov	ax, CC_EQUAL
	cmp	word ptr [si+REG_EXPONENT], EXP_ZERO
	jle	@@set
	cmp	word ptr [si+REG_EXPONENT], EXP_INFINITY
	jge	@@special
@@finite:
	mov	ax, CC_LESS
	cmp	byte ptr [si+REG_SIGN], 1
	je	@@set
	mov	ax, 0
@@set:
	mov	byte ptr __emu.emStatus+1, ah
	ret
@@special:
	mov	dx, [si+6]
	and	dh, 7Fh
	or	dx, [si]
	or	dx, [si+2]
	or	dx, [si+4]
	jz	@@finite
	mov	ch, EX_INVALID
	call	raise
	mov	ax, CC_NONE
	jmp	@@set
testNumber	ENDP

; FXAM: the condition codes say what the register at SI holds: C2 a number, C3 zero, C0 not a number, C0 and C2
; infinity; and C1 is the sign
examineNumber	PROC	NEAR
	mov	ax, 4000h
	cmp	word ptr [si+REG_EXPONENT], EXP_ZERO
	jle	@@set
	cmp	word ptr [si+REG_EXPONENT], EXP_INFINITY
	jge	@@special
	mov	ax, 400h
@@sign:
	cmp	byte ptr [si+REG_SIGN], 1
	jne	@@set
IFDEF NOT_BC20
	or	ax, 200h
ELSE
	or	ah, 2
ENDIF
@@set:
	mov	byte ptr __emu.emStatus+1, ah
	ret
@@special:
	mov	ax, 500h
	mov	dx, [si+6]
	and	dh, 7Fh
	or	dx, [si]
	or	dx, [si+2]
	or	dx, [si+4]
	jz	@@sign
	mov	ax, 100h
	jmp	@@sign
examineNumber	ENDP

; ES:DI = the register at SI, as a float. Always rounded to the nearest
storeSingle	PROC	NEAR
	mov	ax, [si+4]
	mov	dx, [si+6]
	mov	bx, [si+REG_EXPONENT]
	mov	cl, [si+REG_SIGN]
	cmp	word ptr [si], 0	; exactly between two: to the even one
	jne	@@round
	cmp	word ptr [si+2], 0
	jne	@@round
	test	al, 7Fh
	jnz	@@round
	test	ah, 1
	jz	@@range
@@round:
	add	al, al
	adc	ah, 0
	adc	dx, 0
	jae	@@range
	rcr	dx, 1
	rcr	ax, 1
	inc	bx
@@range:
	add	bx, 7Eh
	jle	@@too_small
	cmp	bx, 0FFh
	jge	@@too_large
@@pack:
	shl	dx, 1
	shr	cl, 1
	rcr	bl, 1
	rcr	dx, 1
	mov	al, ah
	mov	ah, dl
	mov	dl, dh
	mov	dh, bl
	stosw
	xchg	dx, ax
	stosw
	sub	di, 4
	ret
@@too_large:
	cmp	word ptr [si+REG_EXPONENT], EXP_INFINITY
	jge	@@infinite
	mov	ch, EX_OVERFLOW
	call	raise
	sub	dx, dx
	sub	ax, ax
@@infinite:
	mov	bx, 0FFh
	jmp	@@pack
@@too_small:
	cmp	word ptr [si+REG_EXPONENT], EXP_ZERO
	jle	@@zero
	mov	ch, EX_UNDERFLOW
	call	raise
@@zero:
	sub	bx, bx
	mov	dx, bx
	mov	ax, bx
	jmp	@@pack
storeSingle	ENDP

; the register at DI = the float at ES:SI
loadSingle	PROC	NEAR
	mov	ax, es:[si]
	mov	dx, es:[si+2]
	push	si
	sub	si, si
	shl	dx, 1
	rcl	si, 1
	sub	bx, bx
	add	bl, dh
	je	@@small
	cmp	dh, 0FFh
	je	@@special
	sub	bx, 7Eh
@@normal:
	stc
	rcr	dl, 1
@@store:
	mov	dh, dl
	mov	dl, ah
	mov	ch, al
	mov	cl, 0
	sub	ax, ax
	mov	[di], ax
	mov	[di+2], ax
	mov	[di+4], cx
	mov	[di+6], dx
	mov	[di+REG_EXPONENT], bx
	xchg	si, ax
	mov	[di+REG_SIGN], al
	pop	si
	ret
@@special:
	mov	bx, EXP_INFINITY
	jmp	@@normal
@@small:
	mov	cx, dx
	or	cx, ax
	jz	@@zero
	sub	bx, 7Eh			; a denormal: shift until the highest bit is set
	shr	dl, 1
@@left:
	add	ax, ax
	adc	dl, dl
	js	@@store
	dec	bx
	jmp	@@left
@@zero:
	mov	bx, EXP_ZERO
	jmp	@@store
loadSingle	ENDP

; match: nothing comes here
storeDoubleTo:
	mov	es, cx

; ES:DI = the register at SI, as a double. Always rounded to the nearest
storeDouble	PROC	NEAR
	push	di
	mov	ax, [si+1]
	mov	di, [si+3]
	mov	cx, [si+5]
	mov	dl, [si+7]
	mov	bx, [si+REG_EXPONENT]
	mov	dh, 3			; exactly between two: to the even one
	and	dh, al
	or	dh, [si]
	jnz	@@round
	test	al, 8
	jz	@@range
@@round:
	add	ax, 4
	adc	di, 0
	adc	cx, 0
	adc	dl, 0
	jae	@@range
	rcr	dl, 1
	inc	bx
@@range:
	add	bx, 3FEh
	jle	@@too_small
	cmp	bx, 7FFh
	jge	@@too_large
@@pack:
	and	al, 0F8h
	shl	dl, 1
	shr	bx, 1
	rcr	dl, 1
	or	al, bh
	mov	dh, bl
	mov	bx, di			; three bits to the right
	shr	di, 1
	rcr	ax, 1
	rcr	dx, 1
	rcr	cx, 1
	rcr	bx, 1
	shr	di, 1
	rcr	ax, 1
	rcr	dx, 1
	rcr	cx, 1
	rcr	bx, 1
	or	al, [si+REG_SIGN]
	shr	di, 1
	rcr	ax, 1
	rcr	dx, 1
	rcr	cx, 1
	rcr	bx, 1
@@store:
	pop	di
	cld
	stosw
	xchg	bx, ax
	stosw
	xchg	cx, ax
	stosw
	xchg	dx, ax
	stosw
	sub	di, 8
	ret
@@too_small:
	sub	dx, dx
	cmp	word ptr [si+REG_EXPONENT], EXP_ZERO
	jle	@@special
	mov	ch, EX_UNDERFLOW
	jmp	short @@raise
@@too_large:
	cmp	word ptr [si+REG_EXPONENT], EXP_INFINITY
	jge	@@infinite
	mov	dx, 0FFE0h
	mov	ch, EX_OVERFLOW
@@raise:
	call	raise
@@special:
	or	dl, [si+REG_SIGN]
	ror	dx, 1
	sub	cx, cx
	mov	bx, cx
	mov	ax, cx
	jmp	@@store
@@infinite:
	mov	bx, 7FFh
	jmp	@@pack
storeDouble	ENDP

; match: nothing comes here
loadDoubleFrom:
	mov	si, bx
	mov	es, ax

; the register at DI = the double at ES:SI
loadDouble	PROC	NEAR
	mov	dx, es:[si+6]
	mov	cx, 5
	shl	dx, 1
	rcl	ch, 1			; the sign
	mov	[di+REG_SIGN], ch
	shr	dx, cl
	je	@@small
	cmp	dx, 7FFh
	je	@@special
	mov	bl, 10h
	sub	dx, 3FEh
@@exponent:
	mov	[di+REG_EXPONENT], dx
	mov	dx, es:[si+5]
	and	dh, 0Fh
	or	dh, bl
	mov	cx, es:[si+3]
	mov	bx, es:[si+1]
	mov	ah, es:[si]
	mov	al, 0
	shl	ax, 1			; three bits to the left
	rcl	bx, 1
	rcl	cx, 1
	rcl	dx, 1
	shl	ax, 1
	rcl	bx, 1
	rcl	cx, 1
	rcl	dx, 1
	shl	ax, 1
	rcl	bx, 1
	rcl	cx, 1
	rcl	dx, 1
@@store:
	mov	[di], ax
	mov	[di+2], bx
	mov	[di+4], cx
	mov	[di+6], dx
	ret
@@special:
	mov	bx, 0Fh
	and	bl, es:[si+6]
	or	bx, es:[si+4]
	or	bx, es:[si+2]
	or	bx, es:[si]
	mov	dx, EXP_INFINITY
	or	bl, 10h
	jmp	@@exponent
@@small:
	mov	bx, 0Fh
	and	bl, es:[si+6]
	or	bx, es:[si+4]
	or	bx, es:[si+2]
	or	bx, es:[si]
	jnz	@@denormal
	mov	dx, EXP_ZERO
	jmp	@@exponent
@@denormal:
	mov	dx, es:[si+5]
	and	dh, 0Fh
	mov	cx, es:[si+3]
	mov	bx, es:[si+1]
	mov	ah, es:[si]
	mov	al, 4
@@left:
	dec	al
	shl	ah, 1
	rcl	bx, 1
	rcl	cx, 1
	adc	dx, dx
	jns	@@left
	push	ax
	mov	ah, 0
	sub	ax, 4FEh
	mov	[di+REG_EXPONENT], ax
	pop	ax
	mov	al, 0
	jmp	@@store
loadDouble	ENDP

; match: nothing comes here
storeExtendedTo:
	mov	es, cx

; ES:DI = the register at SI, as a long double
storeExtended	PROC	NEAR
	cld
	movsw
	movsw
	movsw
	movsw
	lodsw
	mov	cl, [si]
	cmp	ax, EXP_INFINITY
	jge	@@infinite
	add	ax, 3FFEh
	jl	@@zero
@@pack:
	shl	ax, 1
	shr	cl, 1
	rcr	ax, 1
	stosw
	sub	di, 0Ah
	sub	si, 0Ah
	ret
@@infinite:
	mov	ax, 7FFFh
	jmp	@@pack
@@zero:
	sub	ax, ax
	jmp	@@pack
storeExtended	ENDP

; match: nothing comes here
loadExtendedFrom:
	mov	si, bx
	mov	es, ax

; the register at DI = the long double at ES:SI. Copies backwards, with DS and ES exchanged
loadExtended	PROC	NEAR
	push	si
	mov	cx, ds
	mov	dx, es
	mov	es, cx
	mov	ds, dx
	std
	lea	si, [si+8]
	lea	di, [di+REG_SIGN]
	lodsw
	xchg	bx, ax
	sub	ax, ax
	shl	bx, 1
	rcl	ax, 1
	stosb
	dec	di
	shr	bx, 1
	je	@@zero
	sub	bx, 3FFEh
	xchg	bx, ax
	stosw
	movsw
	movsw
	movsw
	movsw
@@done:
	cld
	mov	es, dx
	mov	ds, cx
	inc	di
	inc	di
	pop	si
	ret
@@zero:
	mov	ax, EXP_ZERO
	stosw
	sub	ax, ax
	stosw
	stosw
	stosw
	stosw
	jmp	@@done
loadExtended	ENDP

ONE		emReal	<08000000000000000h, 1, 0>	; 1

; the register at DI = 1
loadOne	PROC	NEAR
	mov	ax, offset ONE
	jmp	short loadConstant
loadOne	ENDP

LOG2_10		emReal	<0D49A784BCD1B8AFEh, 2, 0>	; log2(10)

; DI = log2(10)
loadLog2_10	PROC	NEAR
	mov	ax, offset LOG2_10
	jmp	short loadConstant
loadLog2_10	ENDP

LOG2_E		emReal	<0B8AA3B295C17F0BBh, 1, 0>	; log2(e)

; DI = log2(e)
loadLog2_e	PROC	NEAR
	mov	ax, offset LOG2_E
	jmp	short loadConstant
loadLog2_e	ENDP

PI		emReal	<0C90FDAA22168C235h, 2, 0>	; pi

; DI = pi
loadPi	PROC	NEAR
	mov	ax, offset PI
	jmp	short loadConstant
loadPi	ENDP

LOG10_2		emReal	<09A209A84FBCFF799h, -1, 0>	; log10(2)

; DI = log10(2)
loadLog10_2	PROC	NEAR
	mov	ax, offset LOG10_2
	jmp	short loadConstant
loadLog10_2	ENDP

LN2		emReal	<0B17217F7D1CF79ACh, 0, 0>	; ln(2)

; DI = ln(2)
loadLn2	PROC	NEAR
	mov	ax, offset LN2
	jmp	short loadConstant
loadLn2	ENDP

ZERO		emReal	<00000000000000000h, -16383, 0>	; 0

; DI = 0
loadZero	PROC	NEAR
	mov	ax, offset ZERO
loadConstant:
	push	ds
	mov	cx, cs
	mov	ds, cx
	xchg	si, ax
	cld
	mov	cx, 5
	rep	movsw
	movsb
	sub	di, 0Bh
	xchg	si, ax
	pop	ds
	ret
loadZero	ENDP

; the register at DI = infinity (AX = EXP_INFINITY) or zero (AX = EXP_ZERO), with the sign CL
setSpecial	PROC	NEAR
	cld
	push	di
	push	ax
	cmp	ax, EXP_ZERO
	mov	ax, 0
	stosw
	stosw
	stosw
	rcr	ax, 1			; 8000h for infinity
	stosw
	pop	ax
	stosw
	mov	al, cl
	stosb
	pop	di
	ret
setSpecial	ENDP

; raises invalid operation and makes the register at DI the NaN that stands for no result
setNoNumber	PROC	NEAR
	mov	ch, EX_INVALID
	call	raise
	push	di
	sub	ax, ax
	cld
	stosw
	stosw
	stosw
	mov	ah, 0C0h
	stosw
	mov	ax, EXP_INFINITY
	stosw
	mov	al, 1
	stosb
	pop	di
	ret
setNoNumber	ENDP

; pushes the register at DS:SI on the emulator's stack
pushNumber	PROC	NEAR
	push	di
	push	es
	mov	di, ss
	mov	es, di
	sub	__emu.emTop, EMU_REGISTER
	mov	di, __emu.emTop
	cld
	mov	cx, 5
	rep	movsw
	movsb
	pop	es
	pop	di
	sub	si, 0Bh
	ret
pushNumber	ENDP

; pushes the constant at CS:SI
pushConstant	PROC	NEAR
	push	si
	push	di
	sub	__emu.emTop, EMU_REGISTER
	mov	di, __emu.emTop
	push	ds
	push	es
	push	ds
	pop	es
	push	cs
	pop	ds
	cld
	mov	cx, 5
	rep	movsw
	movsb
	pop	es
	pop	ds
	pop	di
	pop	si
	ret
pushConstant	ENDP

; pops the emulator's stack into the register at ES:DI
popNumber	PROC	NEAR
	push	si
	mov	si, __emu.emTop
	cld
	mov	cx, 5
	rep	movsw
	movsb
	inc	si
	mov	__emu.emTop, si
	sub	di, 0Bh
	pop	si
	ret
popNumber	ENDP

; pushes ST(0) again
pushTop	PROC	NEAR
	push	si
	push	di
	push	es
	mov	si, __emu.emTop
	lea	di, [si-EMU_REGISTER]
	mov	__emu.emTop, di
	cld
	mov	cx, ss
	mov	es, cx
	mov	cx, 5
	rep	movsw
	movsb
	pop	es
	pop	di
	pop	si
	ret
pushTop	ENDP

; exchanges ST(0) and ST(1)
exchangeTop	PROC	NEAR
	push	si
	push	di
	mov	si, __emu.emTop
	mov	di, si
	cld
	push	es
	mov	cx, ss
	mov	es, cx
	mov	cx, 5
@@word:
	lodsw
	xchg	ax, [di+EMU_REGISTER]
	stosw
	loop	@@word
	lodsb
	xchg	al, [di+EMU_REGISTER]
	stosb
	pop	es
	pop	di
	pop	si
	ret
exchangeTop	ENDP

; the register at DI = the int at ES:SI
loadWord	PROC	NEAR
	mov	ax, es:[si]
	sub	cx, cx
	cwd
	xor	ax, dx
	sub	ax, dx
	je	@@zero
	and	dl, 1
@@shift:
	mov	bx, cx
	xchg	cx, ax
	shl	ax, 1
@@bit:
	rcr	ax, 1
	inc	bx
	shr	cx, 1
	rcr	ax, 1
	jcxz	@@store
	inc	bx
	shr	cx, 1
	jne	@@bit
	rcr	ax, 1
@@store:
	mov	[di+REG_SIGN], dl
	mov	[di+REG_EXPONENT], bx
	mov	[di+6], ax
	mov	[di+4], cx
	mov	[di+2], cx
	mov	[di], cx
	ret
@@unsigned:
	sub	cx, cx			; match: nothing comes here: an unsigned int in AX
	mov	dx, cx
	or	ax, ax
	jnz	@@shift
@@zero:
	mov	bx, EXP_ZERO
	jmp	@@store
loadWord	ENDP

; ES:DI = the register at SI, as an int, rounded as the control word says
storeWord	PROC	NEAR
	mov	cx, [si+REG_EXPONENT]
	cmp	cx, 10h
storeWordCheck:
	jg	@@too_large
	cmp	cx, EXP_ZERO
	jle	@@zero
	mov	bx, [si+6]
	sub	ax, ax
	or	cx, cx
	jge	@@whole
	shr	bx, 1
	rcr	dx, 1
@@whole:
	mov	dx, [si+4]
	or	cx, cx
	jle	@@fraction
@@bit:
	shl	dx, 1
	rcl	bx, 1
	rcl	ax, 1
	loop	@@bit
@@fraction:
	or	dx, [si]		; BX = the fraction, with one bit for all that is lower
	or	dx, [si+2]
	or	bl, dh
	or	bl, dl
	mov	cl, RC_CHOP
	and	cl, byte ptr __emu.emControl+1
	cmp	cl, RC_CHOP
	je	@@rounded
	cmp	cl, 0
	je	@@nearest
	add	cl, [si+REG_SIGN]
	cmp	cl, 4
	je	@@rounded
	cmp	cl, 9
	je	@@rounded
	neg	bx
	adc	ax, 0
	jb	@@too_large
	jmp	short @@rounded
@@nearest:
	mov	dl, 1
	and	dl, al
	or	bl, dl
	add	bx, 7FFFh
	adc	ax, 0
	jb	@@too_large
@@rounded:
	cmp	byte ptr [si+REG_SIGN], 1
	je	@@negative
	sahf				; match: AH, not the flags: the highest bit of the result
	jns	@@store
	cmp	__emu.emAnySign, 1
	je	@@store
@@too_large:
	mov	ch, EX_OVERFLOW
	call	raise
	mov	ax, 8000h
	jmp	short @@store
@@zero:
	sub	ax, ax
	jmp	short @@store
@@negative:
	neg	ax
	je	@@store
	jns	@@too_large
@@store:
	mov	__emu.emAnySign, 0
	mov	es:[di], ax
	ret
storeWord	ENDP

; the same, but 8000h and more are stored as an unsigned int. match: nothing calls it here
storeWordAnySign	PROC	NEAR
	mov	__emu.emAnySign, 1
	mov	cx, [si+REG_EXPONENT]
	cmp	cx, 10h
	jmp	storeWordCheck
storeWordAnySign	ENDP

; FXTRACT: the register at SI is copied to the one at DI as a number from 1 up to 2, and its power of 2 takes
; its place. Leaves SI and DI changed.
extractParts	PROC	NEAR
	push	si
	push	di
	cld
	mov	cx, 5
	rep	movsw
	movsb
	pop	di
	pop	si
	xchg	si, di
	lea	si, [si+REG_EXPONENT]
	cmp	word ptr [si], EXP_ZERO
	jle	@@done
	cmp	word ptr [si], EXP_INFINITY
	jge	@@special
	dec	word ptr [si]
	call	loadWord
	mov	word ptr [si], 1
@@done:
	ret
@@special:
	mov	word ptr [si], EXP_ZERO
	mov	word ptr [di+REG_EXPONENT], 0Dh
	mov	byte ptr [di+7], 80h
	jmp	@@done
extractParts	ENDP

; FSCALE: adds the number at SI, cut to an integer, to the exponent of the register at DI
scaleNumber	PROC	NEAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	cx, [si+REG_EXPONENT]
	cmp	cx, 0Fh
	jg	@@large
	or	cx, cx
	jg	@@integer
	sub	ax, ax
	jmp	short @@add
@@large:
	mov	ch, EX_OVERFLOW
	call	raise
	mov	ax, 7FFFh
	jmp	short @@sign
@@integer:
	mov	ax, [si+6]
	neg	cl
	add	cl, 10h
	shr	ax, cl
@@sign:
	cmp	byte ptr [si+REG_SIGN], 1
	jne	@@add
	neg	ax
@@add:
	mov	cx, [di+REG_EXPONENT]
	cmp	cx, EXP_ZERO
	jle	@@done
	cmp	cx, EXP_INFINITY
	jge	@@done
	add	ax, cx
	cmp	ax, EXP_ZERO
	jle	@@underflow
	cmp	ax, EXP_INFINITY
	jge	@@overflow
	mov	[di+REG_EXPONENT], ax
@@done:
	pop	di
	pop	si
	pop	bp
	ret
@@overflow:
	mov	ch, EX_OVERFLOW
	call	raise
	mov	ax, EXP_INFINITY
	jmp	short @@set
@@underflow:
	mov	ch, EX_UNDERFLOW
	call	raise
	mov	ax, EXP_ZERO
@@set:
	call	setSpecial		; the sign is CL. bug: that is the low byte of DI's exponent, not its sign: 1 * 2^17000 is minus infinity
	jmp	@@done
scaleNumber	ENDP

; match: nothing comes here: the long in DX:AX
loadLongFrom:
	mov	cx, dx
	xchg	bx, ax
	jmp	short loadLongValue
loadDwordFrom:
	mov	cx, dx			; and here an unsigned one
	xchg	bx, ax
	mov	dx, 0
	jmp	short loadLongSign

; the register at DI = the long at ES:SI
loadLong	PROC	NEAR
	mov	bx, es:[si]
	mov	cx, es:[si+2]
loadLongValue:
	sub	ax, ax
	mov	dx, 0
	or	cx, cx
	jns	loadLongSign
	not	cx
	neg	bx
	sbb	cx, 0FFFFh
	mov	dl, 1
loadLongSign:
	mov	[di+REG_SIGN], dl
	mov	dl, 10h
	or	cx, cx
	jnz	@@next
	xchg	bx, cx			; the high word is 0
	mov	dl, 0
	jcxz	@@zero
	jmp	short @@next
@@bit:
	rcr	bx, 1
	rcr	ax, 1
@@next:
	inc	dx
	shr	cx, 1
	jne	@@bit
	rcr	bx, 1
	rcr	ax, 1
@@store:
	mov	[di+REG_EXPONENT], dx
	mov	[di+6], bx
	mov	[di+4], ax
	mov	[di+2], cx
	mov	[di], cx
	ret
@@zero:
	mov	dx, EXP_ZERO
	jmp	@@store
loadLong	ENDP

; as storeLong, but 80000000h and more are stored as an unsigned long. match: nothing calls it here
storeLongAnySign	PROC	NEAR
	mov	__emu.emAnySign, 1
	mov	cx, [si+REG_EXPONENT]
	cmp	cx, 20h
	jmp	short storeLongCheck
storeLongAnySign	ENDP

; ES:DI = the register at SI, as a long, rounded as the control word says
storeLong	PROC	NEAR
	mov	cx, [si+REG_EXPONENT]
	cmp	cx, 20h
storeLongCheck:
	jg	@@too_large
	or	cx, cx
	jge	@@number
	cmp	cx, EXP_ZERO
	jle	@@zero
	mov	bl, RC_CHOP		; below 1/2: 0, or 1 when rounding away from zero
	and	bl, byte ptr __emu.emControl+1
	add	bl, [si+REG_SIGN]
	cmp	bl, 5
	je	@@one
	cmp	bl, 8
	je	@@one
@@zero:
	sub	dx, dx
	mov	ax, dx
	jmp	short @@to_store
@@one:
	sub	dx, dx
	mov	ax, 1
	cmp	bl, 5
	jne	@@to_store
	neg	ax
	not	dx
	jmp	short @@to_store
@@too_large:
	mov	ch, EX_OVERFLOW
	call	raise
	mov	dx, 8000h
	sub	ax, ax
@@to_store:
	jmp	storeLongValue
@@number:
	mov	bx, [si+2]
	or	bl, [si]
	or	bl, [si+1]
	mov	ax, [si+4]
	mov	dx, [si+6]
	sub	cl, 10h			; DX:AX:BX = the bits, to be shifted 32 less the exponent to the right
	ja	@@bits
@@word:
	or	al, bl
	or	al, bh
	xchg	bx, ax
	xchg	dx, ax
	sub	dx, dx
	add	cl, 10h
	jle	@@word
	and	cl, 0Fh
@@bits:
	jcxz	@@round
	push	si			; or left, by turning the words round and exchanging the bits
	mov	si, 0FFFFh
	rol	dx, cl
	rol	ax, cl
	shl	si, cl
	mov	cx, si
	and	cx, ax
	xor	ax, cx
	and	si, dx
	xor	dx, si
	or	ax, si
	or	bl, bh
	or	bl, cl
	mov	bh, ch
	pop	si
@@round:
	mov	cl, RC_CHOP
	and	cl, byte ptr __emu.emControl+1
	cmp	cl, RC_CHOP
	je	@@sign
	cmp	cl, 0
	je	@@nearest
	add	cl, [si+REG_SIGN]
	cmp	cl, 4
	je	@@sign
	cmp	cl, 9
	je	@@sign
	neg	bx
	jb	@@carry
	jmp	short @@sign
@@nearest:
	mov	cl, 1
	and	cl, al
	or	bl, cl
	add	bx, 7FFFh
@@carry:
	adc	ax, 0
	adc	dx, 0
IFDEF BC30
	jns	@@sign
ENDIF
	cmp	byte ptr [si+REG_SIGN], 1 ; 80000000h will do, for a negative number. bug in 2.0: this is not only asked with DX's highest bit set, so
	jne	@@to_too_large		; every other number rounded to the nearest, or away from 0, is too large: 5 is stored as 80000000h
	cmp	dx, 8000h
	jne	@@to_too_large
	or	ax, ax
	jz	@@sign
@@to_too_large:
	jmp	@@too_large
@@sign:
	cmp	byte ptr [si+REG_SIGN], 1 ; bug: when nothing was added, numbers from 2^31 to 2^32 are not found too large
	jne	storeLongValue
	not	dx
	neg	ax
	sbb	dx, 0FFFFh
storeLongValue:
	mov	__emu.emAnySign, 0
	mov	es:[di], ax
	mov	es:[di+2], dx
	ret
storeLong	ENDP

; the register at DI = the 64-bit integer at ES:SI
loadQword	PROC	NEAR
	push	bp
	push	si
	mov	ax, es:[si]
	mov	bx, es:[si+2]
	mov	cx, es:[si+4]
	mov	dx, es:[si+6]
	mov	bp, 0
	or	dx, dx
	jl	@@1
	jg	@@positive
	or	cx, cx
	jnz	@@positive
	or	bx, bx
	jnz	@@positive
	or	ax, ax
	jnz	@@positive
	mov	si, EXP_ZERO
	jmp	short @@store
@@1:
	not	dx
	not	cx
	not	bx
	neg	ax
	cmc
	adc	bx, 0
	adc	cx, 0
	adc	dx, 0
	mov	bp, 1
@@positive:
	mov	si, 40h
@@word:
	or	dx, dx
	jnz	@@bits
	xchg	dx, cx
	xchg	cx, bx
	xchg	bx, ax
	sub	si, 10h
	jmp	@@word
@@bits:
	js	@@store
@@bit:
	dec	si
	add	ax, ax
	adc	bx, bx
	adc	cx, cx
	adc	dx, dx
	jns	@@bit
@@store:
	mov	[di+REG_EXPONENT], si
	mov	[di+6], dx
	mov	[di+4], cx
	mov	[di+2], bx
	mov	[di], ax
	xchg	bp, ax
	mov	[di+REG_SIGN], al
	pop	si
	pop	bp
	ret
loadQword	ENDP

; ES:DI = the register at SI, as a 64-bit integer, rounded as the control word says
storeQword	PROC	NEAR
	push	bp
	push	di
	mov	cx, [si+REG_EXPONENT]
	cmp	cx, 3Fh
	jg	@@too_large
	or	cx, cx
	jge	@@number
	cmp	cx, EXP_ZERO
	jle	@@zero
	mov	bl, RC_CHOP
	and	bl, byte ptr __emu.emControl+1
	add	bl, [si+REG_SIGN]
	cmp	bl, 5
	je	@@one
	cmp	bl, 8
	je	@@one
@@zero:
	sub	bp, bp
	jmp	short @@low_zero
@@one:
	sub	bp, bp
	mov	dx, bp
	mov	ax, 1
	cmp	bl, 5
	mov	bx, bp
	jne	@@to_store
	neg	ax
	not	bx
	not	dx
	not	bp
	jmp	short @@to_store
@@too_large:
	mov	ch, EX_OVERFLOW
	call	raise
	mov	bp, 8000h
@@low_zero:
	sub	dx, dx
	mov	bx, dx
	mov	ax, bx
@@to_store:
	jmp	@@store
@@number:
	mov	bp, [si+6]
	mov	dx, [si+4]
	mov	bx, [si+2]
	mov	di, [si]
	sub	ax, ax
	sub	cl, 30h
	ja	@@bits
@@word:
	or	al, ah
	mov	ah, 0
	or	ax, di
	mov	di, bx
	mov	bx, dx
	mov	dx, bp
	sub	bp, bp
	add	cl, 10h
	jle	@@word
	and	cl, 0Fh
@@bits:
	neg	cl
	je	@@round
	add	cl, 10h
@@bit:
	or	al, ah
	shr	bp, 1
	rcr	dx, 1
	rcr	bx, 1
	rcr	di, 1
	rcr	ah, 1
	loop	@@bit
@@round:
	mov	cl, RC_CHOP
	and	cl, byte ptr __emu.emControl+1
	cmp	cl, RC_CHOP
	je	@@sign
	cmp	cl, 0
	je	@@nearest
	add	cl, [si+REG_SIGN]
	cmp	cl, 4
	je	@@sign
	cmp	cl, 9
	je	@@sign
	neg	ax
	jb	@@carry
	jmp	short @@sign
@@to_too_large:
	jmp	@@too_large
@@nearest:
	mov	cl, 1
	and	cx, di
	or	al, cl
	add	ax, 7FFFh
@@carry:
	mov	cx, 0
	adc	di, cx
	adc	bx, cx
	adc	dx, cx
	adc	bp, cx
	js	@@to_too_large
@@sign:
	xchg	di, ax
	cmp	byte ptr [si+REG_SIGN], 1
	jne	@@store
	not	bp
	not	dx
	not	bx
	neg	ax
	cmc
	adc	bx, 0
	adc	dx, 0
	adc	bp, 0
@@store:
	pop	di
	stosw
	xchg	bx, ax
	stosw
	xchg	dx, ax
	stosw
	xchg	bp, ax
	stosw
	sub	di, 8
	pop	bp
	ret
storeQword	ENDP

; match: nothing calls it here
roundTop	PROC	NEAR
	mov	si, __emu.emTop
roundTop	ENDP

; FRNDINT: the register at SI = an integer, rounded as the control word says
roundNumber	PROC	NEAR
	push	bp
	push	si
	push	di
	xchg	bp, si
	mov	cx, [bp+REG_EXPONENT]
	cmp	cx, 40h
	jge	@@large
	or	cx, cx
	jge	@@number
	cmp	cx, EXP_ZERO
	jle	@@zero
	mov	ch, EX_PRECISION	; below 1/2
	call	raise
	mov	cl, RC_CHOP
	and	cl, byte ptr __emu.emControl+1
	add	cl, [bp+REG_SIGN]
	cmp	cl, 5
	je	@@one
	cmp	cl, 8
	je	@@one
@@zero:
	sub	bx, bx
	mov	si, EXP_ZERO
	jmp	short @@store
@@one:
	mov	si, 1
	mov	bx, 8000h
	jmp	short @@store
@@large:
	je	@@to_done
	mov	ch, EX_PRECISION
	call	raise
	jmp	short @@to_done
@@store:
	sub	ax, ax
	mov	[bp], ax
	mov	[bp+2], ax
	mov	[bp+4], ax
	mov	[bp+6], bx
	mov	[bp+REG_EXPONENT], si
@@to_done:
	jmp	@@done
@@number:
	mov	si, 38h
	and	si, cx
	xor	cx, si
	shr	si, 1
	shr	si, 1
	shr	si, 1			; SI = the byte where the fraction starts
	neg	si
	add	si, 7
	cmp	si, 7
	jne	@@two_bytes
	mov	ah, 0
	mov	al, [bp+si]
	jmp	short @@below
@@two_bytes:
	mov	ax, [bp+si]
@@below:
	sub	bx, bx
	mov	di, si
@@clear:
	dec	di			; clear the bytes below, BL = their bits
	jl	@@cut
	or	bl, [bp+di]
	mov	[bp+di], bh
	jmp	@@clear
@@cut:
	mov	dx, 0FFh
	and	cl, 7
	shr	dx, cl
	mov	di, dx
	inc	di
	and	dx, ax
	jnz	@@inexact
	or	bl, bl
	jz	@@done
@@inexact:
	mov	ch, EX_PRECISION
	call	raise
	xor	ax, dx
	mov	cl, RC_CHOP
	and	cl, byte ptr __emu.emControl+1
	cmp	cl, RC_CHOP
	je	@@chop
	cmp	cl, 0
	je	@@nearest
	add	cl, [bp+REG_SIGN]
	cmp	cl, 4
	je	@@chop
	cmp	cl, 9
	je	@@chop
	or	bl, dl
	jnz	@@up
	jmp	short @@done
@@chop:
	mov	[bp+si], al
	cmp	byte ptr [bp+7], 0	; nothing left?
	jne	@@done
	jmp	@@zero
@@nearest:
	or	bl, bl
	jnz	@@half_or_more
	test	ax, di
	jne	@@half_or_more
	add	dx, dx
	cmp	dx, di
	jbe	@@chop
	jmp	short @@up
@@half_or_more:
	add	dx, dx
	cmp	dx, di
	jb	@@chop
@@up:
	sub	si, 7
	jl	@@low
	add	ax, di
	mov	[bp+si+7], al
	neg	ah
	jmp	short @@carried
@@low:
	add	ax, di
	mov	[bp+si+7], ax
	inc	si
@@carry:
	inc	si
	jg	@@carried
	adc	byte ptr [bp+si+7], 0
	jb	@@carry
@@carried:
	jae	@@done
	stc
	rcr	word ptr [bp+6], 1
	inc	word ptr [bp+REG_EXPONENT]
@@done:
	pop	di
	pop	si
	pop	bp
	ret
roundNumber	ENDP

; ST(0) = its square as a fraction without exponent, for polynomial
squareFraction	PROC	NEAR
	push	bp
	push	si
	push	di
	mov	bp, __emu.emTop
	mov	ax, [bp]
	mov	bx, [bp+2]
	mov	cx, [bp+4]
	mov	dx, [bp+6]
	sub	di, di
	mov	si, [bp+REG_EXPONENT]	; first shift the exponent into the mantissa
	cmp	si, EXP_ZERO
	je	@@shifted
	cmp	si, 0FFF0h
	jg	@@bit
	mov	di, ax
	mov	ax, bx
	mov	bx, cx
	mov	cx, dx
	sub	dx, dx
	add	si, 10h
@@bit:
	inc	si
	jg	@@shifted
	shr	dx, 1
	rcr	cx, 1
	rcr	bx, 1
	rcr	ax, 1
	rcr	di, 1
	jmp	@@bit
@@shifted:
	shl	di, 1
	mov	di, 0
	adc	ax, di
	adc	bx, di
	adc	cx, di
	adc	dx, di
	mov	[bp], ax
	mov	[bp+2], bx
	mov	[bp+4], cx
	mov	[bp+6], dx
	mov	bx, di
	mov	cx, di
	mov	si, di
	test	byte ptr [bp+3], 80h
	jz	@@column1
	mov	bx, [bp]		; as in multiply64: a guess at the lowest product
	mov	cx, [bp+2]
	shl	bx, 1
	rcl	cx, 1
@@column1:
	mov	ax, [bp]
	mul	word ptr [bp+4]
	add	bx, ax
	adc	cx, dx
	adc	si, di
	add	bx, ax
	adc	cx, dx
	adc	si, di
	mov	bx, cx
	mov	cx, si
	sub	si, si
	mov	ax, [bp+2]
	mul	word ptr [bp+4]
	add	bx, ax
	adc	cx, dx
	adc	si, di
	add	bx, ax
	adc	cx, dx
	adc	si, di
	mov	ax, [bp]
	mul	word ptr [bp+6]
	add	bx, ax
	adc	cx, dx
	adc	si, di
	add	bx, ax
	adc	cx, dx
	adc	si, di
	shl	bx, 1
	adc	cx, di
	adc	si, di
	mov	bx, cx
	mov	cx, si
	sub	si, si
	mov	ax, [bp+4]
	mul	ax
	add	bx, ax
	adc	cx, dx
	adc	si, di
	mov	ax, [bp+6]
	mul	word ptr [bp+2]
	add	bx, ax
	adc	cx, dx
	adc	si, di
	add	bx, ax
	adc	cx, dx
	adc	si, di
	mov	ax, [bp+6]
	mul	word ptr [bp+4]
	add	cx, ax
	adc	si, dx
	adc	di, di
	add	cx, ax
	adc	si, dx
	adc	di, 0
	mov	ax, [bp+6]
	mul	ax
	add	si, ax
	adc	di, dx
	mov	[bp], bx
	mov	[bp+2], cx
	mov	[bp+4], si
	mov	[bp+6], di
	mov	byte ptr [bp+REG_SIGN], 0
	mov	word ptr [bp+REG_EXPONENT], 0
	pop	di
	pop	si
	pop	bp
	ret
squareFraction	ENDP

; (terms, count): ST(0) = 1 + c[1] * x + c[2] * x^2 .. , with x = ST(0), a fraction from squareFraction with a
; sign. terms = offset in CS of the count registers c[0] (which is 0) up. They are fractions too: only their
; mantissas and signs count.
count	equ	byte ptr [bp+6]
terms	equ	word ptr [bp+4]
polynomial	PROC	NEAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	es
	mov	al, EMU_REGISTER	; start with the last
	mul	count
	sub	ax, EMU_REGISTER
	xchg	si, ax
	add	si, terms
	call	pushConstant
	mov	di, si
@@term:
	dec	count
	jle	@@add_one
	push	bp
	mov	bp, __emu.emTop		; multiply64's operands: the sum so far and x, one below it on the stack
	mov	al, [bp+16h]		; x's sign
	xor	[bp+REG_SIGN], al
	call	multiply64
	mov	[bp], ax
	mov	[bp+2], bx
	mov	[bp+4], cx
	mov	[bp+6], dx
	sub	di, EMU_REGISTER
	mov	bx, cs:[di]		; add the term before
	mov	cx, cs:[di+2]
	mov	dx, cs:[di+4]
	mov	si, cs:[di+6]
	mov	al, cs:[di+REG_SIGN]
	cmp	al, [bp+REG_SIGN]
	je	@@add
	sub	bx, [bp]		; opposite signs: subtract
	sbb	cx, [bp+2]
	sbb	dx, [bp+4]
	sbb	si, [bp+6]
	jae	@@store
	not	si
	not	dx
	not	cx
	neg	bx
	cmc
	adc	cx, 0
	adc	dx, 0
	adc	si, 0
	xor	al, 1
@@store:
	mov	[bp], bx
	mov	[bp+2], cx
	mov	[bp+4], dx
	mov	[bp+6], si
	mov	[bp+REG_SIGN], al
	pop	bp
	jmp	@@term
@@add:
	add	[bp], bx
	adc	[bp+2], cx
	adc	[bp+4], dx
	adc	[bp+6], si
	pop	bp
	jmp	@@term
@@add_one:
	mov	si, __emu.emTop
	cld
	lodsw
	xchg	bx, ax
	lodsw
	xchg	cx, ax
	lodsw
	xchg	dx, ax
	lodsw
	xchg	di, ax
	lodsw
	lodsb
	inc	si
	mov	__emu.emTop, si
	xchg	si, di
	sub	di, di
	cmp	al, 1
	jne	@@positive
	not	si			; 1 less the fraction
	not	dx
	not	cx
	neg	bx
	cmc
	adc	cx, di
	adc	dx, di
	adc	si, di
	jmp	short @@result
@@positive:
	stc
	rcr	si, 1
	rcr	dx, 1
	rcr	cx, 1
	rcr	bx, 1
	adc	bx, di
	adc	cx, di
	adc	dx, di
	adc	si, di
	inc	di
@@result:
	mov	ax, __emu.emTop
	xchg	di, ax
	xchg	bx, ax
	stosw
	xchg	cx, ax
	stosw
	xchg	dx, ax
	stosw
	xchg	si, ax
	stosw
	xchg	bx, ax
	stosw
	mov	al, 0
	stosb
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	4
polynomial	ENDP

; sin(x)/x = 1 - x^2/3! + x^4/5! - .. as terms for x^2. The numbers here and below are not
; quite those of the series: they are fitted to the range
SINE_TERMS_COUNT dw	8
SINE_TERMS	emReal	<00000000000000000h, 0, 0>	; c[0]: the 1 is added at the end
		emReal	<02AAAAAAAAAAAAAB6h, 0, 1>	; -1/3!
		emReal	<00222222222222403h, 0, 0>	; 1/5!
		emReal	<0000D00D00D00E4B3h, 0, 1>
		emReal	<000002E3BC74B086Eh, 0, 0>
		emReal	<00000006B991640C6h, 0, 1>
		emReal	<000000000B092450Ch, 0, 0>
		emReal	<00000000000D645D5h, 0, 1>
; cos(x) = 1 - x^2/2! + x^4/4! - ..
COSINE_TERMS_COUNT dw	8
COSINE_TERMS	emReal	<00000000000000000h, 0, 0>	; c[0]: the 1 is added at the end
		emReal	<07FFFFFFFFFFFFF88h, 0, 1>	; -1/2!
		emReal	<00AAAAAAAAAAA9AA6h, 0, 0>	; 1/4!
		emReal	<0005B05B05B04E67Fh, 0, 1>
		emReal	<00001A01A019B26EFh, 0, 0>
		emReal	<00000049F93DCCE1Dh, 0, 1>
		emReal	<000000008F74BB10Fh, 0, 0>
		emReal	<0000000000C7BD803h, 0, 1>

; the register at SI = its sine, for a number that is not above pi/4: x * polynomial(x^2)
sineSeries	PROC	NEAR
	call	pushNumber
	call	squareFraction
sineOfSquare:
	push	word ptr cs:SINE_TERMS_COUNT ; with x^2 on the stack
	mov	ax, offset SINE_TERMS
	push	ax
	call	polynomial
	push	__emu.emTop
	push	si
	push	si
	call	multiplyNumbers
	add	__emu.emTop, EMU_REGISTER
	ret
sineSeries	ENDP

; ST(0) = the cosine of what it was, not above pi/4
cosineSeries	PROC	NEAR
	call	squareFraction
cosineOfSquare:
	push	word ptr cs:COSINE_TERMS_COUNT
	mov	ax, offset COSINE_TERMS
	push	ax
	call	polynomial
	ret
cosineSeries	ENDP

; FPTAN: the register at SI = its sine, and its cosine is pushed
partialTangent	PROC	NEAR
	call	pushNumber
	call	squareFraction
	call	pushTop
	call	sineOfSquare
	call	cosineOfSquare
	ret
partialTangent	ENDP

PI_2		emReal	<0C90FDAA22168C235h, 1, 0>	; pi/2. match: not used
; arctan(x)/x = 1 - x^2/3 + x^4/5 - .. as terms for 64 * x^2
ARCTAN_TERMS_COUNT dw	8
ARCTAN_TERMS	emReal	<00000000000000000h, 0, 0>	; c[0]: the 1 is added at the end
		emReal	<00155555555555557h, 0, 1>	; -1/(3 * 64)
		emReal	<000033333333332BEh, 0, 0>	; 1/(5 * 64^2)
		emReal	<00000092492491E7Dh, 0, 1>
		emReal	<00000001C71C6FEBCh, 0, 0>
		emReal	<0000000005D16FF5Ch, 0, 1>
		emReal	<000000000013ABBD8h, 0, 0>
		emReal	<00000000000040C0Ah, 0, 1>
; for partialArctangent: the quotients from which on a step is worth taking, near tan((2n - 1) * pi/28),
STEP_LIMIT	emReal	<0E700000000000000h, -3, 0>
		emReal	<0B35C64EE7BD6A4BDh, -1, 0>
		emReal	<0A1113074FC4785B5h, 0, 0>
		emReal	<08000000000000000h, 1, 0>	; match: not used
; the angles of the steps,
STEP_ANGLE	emReal	<0E6071DB2B064FA9Ch, -2, 0>	; pi/14
		emReal	<0E6071DB2B064FA9Ch, -1, 0>	; 2 * pi/14
		emReal	<0AC855646044BBBF5h, 0, 0>	; 3 * pi/14
; and their tangents
STEP_TANGENT	emReal	<0E9FA09BD1FD96EE6h, -2, 0>
		emReal	<0F6DD845BBD357B8Dh, -1, 0>
		emReal	<0CC7380DB0235D57Fh, 0, 0>

; FPATAN: the register at DI = the arctangent of the one at DI divided by the one at SI, which must not be less.
; For a quotient q near tan(n * pi/14): arctan(q) = n * pi/14 + arctan((q - t) / (1 + q * t)), t = that tangent.
step	equ	word ptr [bp-2]
partialArctangent	PROC	NEAR
	push	bp
	mov	bp, sp
	lea	sp, step
	push	si
	push	di
	push	si
	push	di
	push	si
	call	divideNumbers
	mov	step, 0
	mov	di, offset STEP_LIMIT
@@find:
	cmp	step, 3
	jae	@@found
	xchg	si, di
	call	pushConstant
	xchg	di, si
	push	si
	push	__emu.emTop
	call	compareNumbers
	add	__emu.emTop, EMU_REGISTER
	cmp	ax, 0
	jne	@@found
	inc	step
	add	di, EMU_REGISTER
	jmp	@@find
@@found:
	cmp	step, 0
	jne	@@reduce
	call	arctangentSeries
	jmp	short @@done
@@reduce:
	mov	bx, step
	dec	bx
	mov	bl, byte ptr cs:REGISTER_OFFSET[bx] ; times the size of a register
	mov	step, bx
	add	bx, offset STEP_TANGENT
	mov	di, bx
	xchg	si, di
	call	pushConstant
	xchg	di, si
	push	si			; q - t
	mov	di, __emu.emTop
	push	di
	lea	ax, [di-EMU_REGISTER]
	mov	__emu.emTop, ax
	push	ax
	call	subtractNumbers
	push	si
	push	di
	push	si
	call	multiplyNumbers
	call	loadOne			; 1 + q * t
	push	di
	push	si
	push	si
	call	addNumbers
	push	__emu.emTop
	push	si
	push	si
	call	divideNumbers
	add	__emu.emTop, 2 * EMU_REGISTER
	call	arctangentSeries
	mov	di, step
	add	di, offset STEP_ANGLE
	xchg	si, di
	call	pushConstant
	xchg	di, si
	push	__emu.emTop
	push	si
	push	si
	call	addNumbers
	add	__emu.emTop, EMU_REGISTER
@@done:
	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret
partialArctangent	ENDP

; the register at SI = its arctangent, for a small one
arctangentSeries	PROC	NEAR
	push	si
	push	di
	call	pushNumber
	cmp	word ptr [si+REG_EXPONENT], 0FFE0h ; so small that it is its own arctangent
	jg	@@series
	mov	di, si
	call	popNumber
	jmp	short @@done
@@series:
	mov	di, __emu.emTop
	add	word ptr [di+REG_EXPONENT], 3 ; the terms are for 64 * x^2
	call	squareFraction
	push	word ptr cs:ARCTAN_TERMS_COUNT
	mov	ax, offset ARCTAN_TERMS
	push	ax
	call	polynomial
	push	di
	push	si
	push	si
	call	multiplyNumbers
	add	__emu.emTop, EMU_REGISTER
@@done:
	pop	di
	pop	si
	ret
arctangentSeries	ENDP

; (e^x - 1)/x = 1 + x/2! + x^2/3! + ..
POWER_TERMS_COUNT dw	13
POWER_TERMS	emReal	<00000000000000000h, 0, 0>	; c[0]: the 1 is added at the end
		emReal	<04000000000000003h, 0, 0>	; 1/2!
		emReal	<00AAAAAAAAAAAAAA9h, 0, 0>	; 1/3!
		emReal	<00155555555555578h, 0, 0>
		emReal	<00022222222222326h, 0, 0>
		emReal	<00002D82D82D82B1Ch, 0, 0>
		emReal	<0000034034033F9FCh, 0, 0>
		emReal	<00000034034035214h, 0, 0>
		emReal	<00000002E3BC76C1Eh, 0, 0>
		emReal	<0000000024FC9B04Ch, 0, 0>
		emReal	<0000000001AE60E91h, 0, 0>
		emReal	<000000000011F7651h, 0, 0>
		emReal	<000000000000B2CC5h, 0, 0>

; F2XM1: the register at SI = 2 to its power, less 1
powerSeries	PROC	NEAR
	push	bp
	push	si
	push	di
	mov	bp, __emu.emTop
	lea	di, [bp-0Ch]
	mov	__emu.emTop, di		; x * ln(2)
	call	loadLn2
	push	di
	push	si
	push	si
	call	multiplyNumbers
	mov	__emu.emTop, bp
	mov	di, [si+REG_EXPONENT]	; make it a fraction without exponent
	cmp	di, 0FFC0h
	jle	@@done
	mov	ax, [si]
	mov	bx, [si+2]
	mov	cx, [si+4]
	mov	dx, [si+6]
	inc	di
	jge	@@push
@@bit:
	shr	dx, 1
	rcr	cx, 1
	rcr	bx, 1
	rcr	ax, 1
	inc	di
	jl	@@bit
	adc	ax, 0
	adc	bx, 0
	adc	cx, 0
	adc	dx, 0
@@push:
	sub	__emu.emTop, EMU_REGISTER
	cld
	mov	di, __emu.emTop
	stosw
	xchg	bx, ax
	stosw
	xchg	cx, ax
	stosw
	xchg	dx, ax
	stosw
	sub	ax, ax
	stosw
	stosb
	sub	di, 0Bh
	push	word ptr cs:POWER_TERMS_COUNT
	mov	ax, offset POWER_TERMS
	push	ax
	call	polynomial
	mov	ax, __emu.emTop
	push	ax
	push	si
	push	si
	call	multiplyNumbers
	add	__emu.emTop, EMU_REGISTER
@@done:
	pop	di
	pop	si
	pop	bp
	ret
powerSeries	ENDP

LOG2_E_AGAIN	emReal	<0B8AA3B295C17F0BBh, 1, 0>	; log2(e)
; ln((1 + z)/(1 - z))/(2 * z) = 1 + z^2/3 + z^4/5 + .. as terms for 4 * z^2
LOG_TERMS_COUNT	dw	9
LOG_TERMS	emReal	<00000000000000000h, 0, 0>	; c[0]: the 1 is added at the end
		emReal	<00555555555555568h, 0, 0>	; 1/(3 * 4)
		emReal	<000333333333334BAh, 0, 0>	; 1/(5 * 4^2)
		emReal	<0000249249248C3A7h, 0, 0>
		emReal	<000001C71C7225D4Dh, 0, 0>
		emReal	<0000001745CEB5624h, 0, 0>
		emReal	<000000013B1ECAD39h, 0, 0>
		emReal	<0000000010F80D6FDh, 0, 0>
		emReal	<00000000010E47AB5h, 0, 0>

; FYL2X: the register at SI = it times log2 of the one at DI. bug: 0 and infinity are not looked for: log2 gives
; their exponent, -4000h and 4000h
exponent	equ	word ptr [bp-2]
y	equ	word ptr [bp-4]
logarithm	PROC	NEAR
	push	bp
	mov	bp, sp
	push	word ptr [di+REG_EXPONENT]
	push	si
	push	di
	mov	ax, [di]
	mov	bx, [di+2]
	mov	cx, [di+4]
	mov	dx, [di+6]
	cmp	dx, 0B505h		; x - 1 or 1 - x for a mantissa above or below the root of 1/2
	ja	@@above
	shl	ax, 1
	rcl	bx, 1
	rcl	cx, 1
	rcl	dx, 1
	mov	si, 0
	dec	exponent
	jmp	short @@normalize
@@above:
	not	dx
	not	cx
	not	bx
	neg	ax
	cmc
	adc	bx, 0
	adc	cx, 0
	adc	dx, 0
	mov	si, 1
@@normalize:
	sub	di, di
@@word:
	or	dx, dx
	jnz	@@check_top
	xchg	bx, ax
	xchg	cx, ax
	xchg	dx, ax
	sub	di, 10h
	cmp	di, 0FFC0h
	jg	@@word
	sub	__emu.emTop, EMU_REGISTER
	mov	di, __emu.emTop
	call	loadZero
	jmp	short @@add_exponent
@@check_top:
	js	@@series
@@bit:
	dec	di
	shl	ax, 1
	rcl	bx, 1
	rcl	cx, 1
	adc	dx, dx
	jns	@@bit
@@series:
	push	si
	push	di
	push	dx
	push	cx
	push	bx
	push	ax
	mov	si, sp			; the difference as a register, on the 8086's stack
	call	logarithmSeries
	mov	si, offset LOG2_E_AGAIN
	call	pushConstant
	mov	si, __emu.emTop
	mov	ax, sp
	push	si
	push	ax
	push	si
	call	multiplyNumbers
	add	sp, 0Ch
@@add_exponent:
	lea	si, exponent
	sub	__emu.emTop, EMU_REGISTER
	mov	di, __emu.emTop
	call	loadWord
	lea	si, [di+EMU_REGISTER]
	push	si
	push	di
	push	di
	call	addNumbers
	push	di
	push	y
	push	y
	call	multiplyNumbers
	add	__emu.emTop, 2 * EMU_REGISTER
	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret
logarithm	ENDP

; FYL2XP1: the register at SI = it times log2 of the one at DI plus 1
y	equ	word ptr [bp-2]
logarithmPlus1	PROC	NEAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	si, di
	call	pushNumber
	mov	si, __emu.emTop
	call	logarithmSeries
	mov	si, offset LOG2_E_AGAIN
	call	pushConstant
	mov	si, __emu.emTop
	push	si
	lea	si, [si+EMU_REGISTER]
	push	si
	push	si
	call	multiplyNumbers
	push	si
	push	y
	push	y
	call	multiplyNumbers
	add	__emu.emTop, 2 * EMU_REGISTER
	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret
logarithmPlus1	ENDP

; the register at SI = ln(x + 1) for its x: with z = x / (x + 2) it is 2 * z * polynomial(z^2)
logarithmSeries	PROC	NEAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	cmp	word ptr [si+REG_EXPONENT], 0FFC0h
	jle	@@done
	sub	__emu.emTop, EMU_REGISTER
	mov	di, __emu.emTop
	call	loadOne
	inc	word ptr [di+REG_EXPONENT]
	push	si
	push	di
	push	di
	call	addNumbers
	push	si
	push	di
	push	di
	call	divideNumbers
	call	pushTop
	mov	bx, __emu.emTop
	add	word ptr [bx+REG_EXPONENT], 2 ; the terms are for 4 * z^2
	call	squareFraction
	push	word ptr cs:LOG_TERMS_COUNT
	mov	ax, offset LOG_TERMS
	push	ax
	call	polynomial
	push	__emu.emTop
	push	di
	push	si
	call	multiplyNumbers
	inc	word ptr [si+REG_EXPONENT]
	add	__emu.emTop, 2 * EMU_REGISTER
@@done:
	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret
logarithmSeries	ENDP

; ST(0) = its sine, cosine or tangent. CL says which: 0, 2 or 4
sine	PROC	NEAR
	mov	cl, 0
	jmp	short trigonometric
sine	ENDP

cosine	PROC	NEAR
	mov	cl, 2
	jmp	short trigonometric
cosine	ENDP

sign	equ	byte ptr [bp-1]
function	equ	byte ptr [bp-2]
octant	equ	byte ptr [bp-4]
tangent	PROC	NEAR
	mov	cl, 4
trigonometric:
	mov	es, di
	mov	bp, sp
	mov	di, __emu.emTop
	mov	ch, [di+REG_SIGN]
	push	cx
	push	ax
	cmp	word ptr [di+REG_EXPONENT], 0FFE0h ; a very small one: the result is itself,
	jg	@@not_small
	cmp	cl, 2			; or 1 for the cosine
	jne	@@to_done
	call	loadOne
@@to_done:
	jmp	@@done
@@not_small:
	cmp	word ptr [di+REG_EXPONENT], 40h
	jle	@@reduce
	call	setNoNumber
	mov	word ptr [di+6], 21h	; the NaN says which function it was
	jmp	@@done
@@reduce:
	mov	byte ptr [di+REG_SIGN], 0
	lea	si, [di-EMU_REGISTER]
	mov	__emu.emTop, si
	xchg	di, si
	call	loadPi
	xchg	di, si
	sub	word ptr [si+REG_EXPONENT], 2 ; pi/4
	call	partialRemainder
	and	al, 7
	mov	octant, al
	mov	bl, function
	cmp	bl, 4
	je	@@tangent
	add	bl, octant		; the cosine is the sine two octants on
	and	bl, 7
	mov	octant, bl
	shr	bx, 1			; odd: pi/4 less the angle
	jae	@@series
	xchg	di, si
	call	loadPi
	xchg	di, si
	sub	word ptr [si+REG_EXPONENT], 2
	push	si
	push	di
	push	di
	call	subtractNumbers
@@series:
	mov	__emu.emTop, di
	mov	si, di
	test	octant, 3		; parity even: both bits are the same
	jp	@@sine
	call	cosineSeries
	jmp	short @@sign
@@sine:
	call	sineSeries
@@sign:
	mov	bl, octant
	shr	bl, 1
	shr	bl, 1
	jmp	short @@set_sign
@@tangent:
	test	octant, 1
	jz	@@both
	xchg	si, di
	call	loadPi
	xchg	si, di
	sub	word ptr [si+REG_EXPONENT], 2
	push	si
	push	di
	push	di
	call	subtractNumbers
@@both:
	mov	__emu.emTop, di
	mov	si, di
	call	partialTangent
	lea	di, [si-EMU_REGISTER]
	mov	ax, si
	test	octant, 3		; cotangent?
	jp	@@divide
	xchg	si, di
@@divide:
	xchg	di, ax
	push	si
	push	ax
	push	di
	call	divideNumbers
	mov	bl, octant
	shr	bl, 1
	and	bl, 1
@@set_sign:
	cmp	function, 2
	je	@@store			; the cosine has the same sign for -x
	xor	bl, sign
@@store:
	mov	[di+REG_SIGN], bl
@@done:
	mov	__emu.emTop, di
	mov	sp, bp
	ret
tangent	ENDP

; ST(0) = its arctangent
arctangent	PROC	NEAR
	mov	es, di
	mov	si, __emu.emTop
	lea	di, [si-EMU_REGISTER]
	mov	__emu.emTop, di
	call	loadOne
	mov	ax, [si+REG_EXPONENT]
	cmp	ax, EXP_INFINITY
	jge	@@infinite
	cmp	ax, EXP_ZERO
	jle	@@done
	mov	cl, 0			; above 1: pi/2 less the arctangent of 1/x
	mov	bx, si
	dec	ax
	jl	@@ordered
	call	exchangeTop
	mov	bx, di
	mov	cl, 1
@@ordered:
	mov	ch, 0
	xchg	ch, [bx+REG_SIGN]
	push	cx
	call	partialArctangent
	pop	cx
	cmp	cl, 1
	jne	@@sign
	push	cx
	call	loadPi
	dec	word ptr [di+REG_EXPONENT] ; pi/2
	push	di
	push	si
	push	si
	call	subtractNumbers
	pop	cx
@@sign:
	mov	[si+REG_SIGN], ch
@@done:
	mov	__emu.emTop, si
	ret
@@infinite:
	mov	di, si			; pi/2
	push	word ptr [si+REG_SIGN]
	call	loadPi
	pop	ax
	mov	[si+REG_SIGN], al
	dec	word ptr [si+REG_EXPONENT]
	jmp	@@done
arctangent	ENDP

; ST(0) = its logarithm: to base e, 2 or 10
naturalLog	PROC	NEAR
	mov	es, di
	mov	si, __emu.emTop
	lea	di, [si-EMU_REGISTER]
	mov	__emu.emTop, di
	call	loadLn2
	jmp	short logOfTop
naturalLog	ENDP

log2	PROC	NEAR
	mov	es, di
	mov	si, __emu.emTop
	lea	di, [si-EMU_REGISTER]
	mov	__emu.emTop, di
	call	loadOne
	jmp	short logOfTop
log2	ENDP

log10	PROC	NEAR
	mov	es, di
	mov	si, __emu.emTop
	lea	di, [si-EMU_REGISTER]
	mov	__emu.emTop, di
	call	loadLog10_2
logOfTop:
	call	exchangeTop
	cmp	byte ptr [di+REG_SIGN], 0
	jne	@@invalid
	mov	ax, [di+REG_EXPONENT]
	cmp	ax, EXP_ZERO
	jle	@@zero
	cmp	ax, EXP_INFINITY
	jge	@@invalid
	call	logarithm
@@done:
	mov	__emu.emTop, si
	ret
@@zero:
	mov	ch, EX_ZERO_DIVIDE	; bug: the result is infinity above zero, not below
	jmp	short @@raise
@@invalid:
	mov	ch, EX_INVALID		; bug: that is also what the logarithm of infinity gets
@@raise:
	call	raise
	mov	ax, EXP_INFINITY
	mov	di, si
	mov	cl, 0
	call	setSpecial
	cmp	ch, EX_INVALID
	jne	@@done
	mov	word ptr [di+6], 0C000h
	jmp	@@done
log10	ENDP

; ST(0) = e, 2 or 10 to its power
exponential	PROC	NEAR
	mov	ax, offset loadLog2_e
	jmp	short powerOfBase
exponential	ENDP

power2	PROC	NEAR
	mov	es, di
	mov	si, __emu.emTop
	lea	di, [si-EMU_REGISTER]
	jmp	short powerOfTop
power2	ENDP

whole	equ	word ptr [bp-2]		; the integer part. match: only its low byte, for the lowest bit
power10	PROC	NEAR
	mov	ax, offset loadLog2_10
powerOfBase:
	mov	es, di
	mov	si, __emu.emTop
	lea	di, [si-EMU_REGISTER]
	mov	__emu.emTop, di
	call	ax
	push	si
	push	di
	push	si
	call	multiplyNumbers
	mov	__emu.emTop, si
powerOfTop:
	mov	bp, sp
	mov	ax, 0
	push	ax
	mov	ax, [si+REG_EXPONENT]
	cmp	ax, 0Ch			; 2^4096 and more, and infinity
	jg	@@large
	cmp	ax, 0FFC0h
	jle	@@small
	call	pushTop			; round 2 * x down to an integer: n
	inc	word ptr [di+REG_EXPONENT]
	push	__emu.emControl
	and	byte ptr __emu.emControl+1, 0F3h
	or	byte ptr __emu.emControl+1, 4
	mov	si, di
	call	roundNumber
	pop	__emu.emControl
	push	ax
	mov	di, sp
	call	storeWord
	dec	word ptr [si+REG_EXPONENT] ; and x - n / 2 is left, from 0 up to 1/2
	lea	di, [si+EMU_REGISTER]
	push	di
	push	si
	push	di
	call	subtractNumbers
	pop	ax			; so 2^x = 2^(n / 2) * 2^rest
	sar	ax, 1
	jae	@@even
	mov	word ptr [si], 6485h	; an odd n: the root of 2, over 2
	mov	word ptr [si+2], 0F9DEh
	mov	word ptr [si+4], 0F333h
	mov	word ptr [si+6], 0B504h
	jmp	short @@multiply
@@large:
	cmp	ax, EXP_INFINITY
	jne	@@overflow
	mov	ax, 7FFFh
	and	ax, [si+6]
	or	ax, [si+4]
	or	ax, [si+2]
	or	ax, [si]
	jnz	@@nan
@@overflow:
	cmp	byte ptr [si+REG_SIGN], 0
	jne	@@zero
	mov	di, si
	mov	ch, EX_OVERFLOW
	call	raise
	mov	ax, EXP_INFINITY
	mov	cl, 0
	call	setSpecial
	jmp	short @@done
@@small:
	mov	di, si			; 1
	call	loadOne
	jmp	short @@done
@@nan:
	mov	word ptr [si+6], 0C000h
	mov	di, si
	mov	ch, EX_INVALID
	call	raise
	jmp	short @@done
@@zero:
	mov	di, si
	call	loadZero
	jmp	short @@done
@@even:
	mov	word ptr [si], 0
	mov	word ptr [si+2], 0
	mov	word ptr [si+4], 0
	mov	word ptr [si+6], 8000h
@@multiply:
	inc	ax
	mov	[si+REG_EXPONENT], ax
	mov	byte ptr [si+REG_SIGN], 0
	mov	di, si
	lea	si, [di+EMU_REGISTER]
	call	powerSeries
	push	si			; (2^rest - 1) * 2^(n / 2) + 2^(n / 2)
	push	di
	push	si
	call	multiplyNumbers
	push	si
	push	di
	push	si
	call	addNumbers
	cmp	byte ptr whole, 1
	jne	@@done
	xor	byte ptr [si+REG_SIGN], 1
@@done:
	mov	__emu.emTop, si
	mov	sp, bp
	ret
power10	ENDP

; AX = the binary value of the four packed decimal digits at ES:[SI]
fourDigits	PROC	NEAR
	push	bx
	push	cx
	push	dx
	mov	cl, 4
	mov	ch, 0Ah
	mov	bx, es:[si]
	mov	al, bh
	shr	al, cl
	mul	ch
	mov	dl, 0Fh
	and	dl, bh
	add	al, dl
	mul	ch
	mov	dx, 0F0h
	and	dl, bl
	shr	dx, cl
	add	ax, dx
	mov	cx, 0Ah
	mul	cx
	and	bx, 0Fh
	add	ax, bx
	pop	dx
	pop	cx
	pop	bx
	ret
fourDigits	ENDP

; FBLD: the register at DI = the packed decimal number at ES:SI
loadDecimal	PROC	NEAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	al, es:[si+9]
	and	ax, 80h
	rol	al, 1
	mov	[di+REG_SIGN], al	; its sign
	mov	cl, 4
	mov	al, es:[si+8]
	shl	ax, cl
	shr	al, cl
	aad				; the highest two digits
	mov	di, 2710h
	mul	di			; then four more at a time, times 10000
	xchg	bx, ax
	lea	si, [si+6]
	call	fourDigits
	add	ax, bx
	adc	dl, dh
	mov	bx, dx
	mul	di
	xchg	bx, ax
	mov	cx, dx
	mul	di
	add	cx, ax
	adc	dl, dh
	sub	si, 2
	call	fourDigits
	add	ax, bx
	adc	cx, 0
	adc	dl, dh
	push	si
	mov	bx, dx
	mul	di
	xchg	cx, ax
	mov	si, dx
	mul	di
	xchg	bx, ax
	xchg	di, dx
	mul	dx
	add	bx, si
	adc	di, ax
	pop	si
	sub	si, 2
	call	fourDigits
	add	ax, cx
	adc	bx, dx
	adc	di, dx
	mov	si, 2710h
	mul	si
	xchg	bx, ax
	mov	cx, dx
	mul	si
	xchg	si, ax
	xchg	di, dx
	mul	dx
	add	cx, si
	adc	di, ax
	adc	dx, 0
	mov	si, [bp-2]
	call	fourDigits
	add	bx, ax
	adc	cx, 0
	adc	di, 0
	adc	dx, 0
	mov	ax, 40h			; normalize the integer DX:DI:CX:BX
@@word:
	or	dx, dx
	jnz	@@bits
	sub	ax, 10h
	je	@@zero
	xchg	dx, di
	xchg	di, cx
	xchg	cx, bx
	jmp	@@word
@@bits:
	js	@@store
@@bit:
	dec	ax
	shl	bx, 1
	rcl	cx, 1
	rcl	di, 1
	adc	dx, dx
	jns	@@bit
@@store:
	mov	si, [bp-4]
	mov	[si], bx
	mov	[si+2], cx
	mov	[si+4], di
	mov	[si+6], dx
	mov	[si+REG_EXPONENT], ax
	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret
@@zero:
	mov	ax, EXP_ZERO
	jmp	@@store
loadDecimal	ENDP

; ES:DI = DX (below 10000) as four packed decimal digits
putFourDigits	PROC	NEAR
	push	ax
	push	cx
	mov	al, 64h
	mov	cl, 4
	xchg	dx, ax
	div	dl
	mov	dl, ah
	aam
	shl	ah, cl
	or	ah, al
	xchg	dx, ax
	aam
	shl	ah, cl
	or	al, ah
	mov	ah, dh
	stosw
	pop	cx
	pop	ax
	ret
putFourDigits	ENDP

; FBSTP's store: ES:DI = the register at SI, rounded to 18 packed decimal digits
storeDecimal	PROC	NEAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	cld
	mov	ax, [si+REG_EXPONENT]
	mov	bx, [si]
	mov	cx, [si+2]
	mov	dx, [si+6]
	mov	si, [si+4]
	cmp	ax, 0			; at least 10^18?
	jl	@@to_zero
	sub	ax, 3Ch
	jl	@@fits
	jg	@@to_too_large
	cmp	dx, 0DE0Bh
	jb	@@fits
	ja	@@to_too_large
	cmp	si, 6B3Ah
	jb	@@fits
	ja	@@to_too_large
	cmp	cx, 763Fh
	jb	@@fits
	ja	@@to_too_large
	cmp	bx, 0FFF0h
	ja	@@to_too_large
@@fits:
	mov	ah, 0
	sub	al, 4
@@word:
	add	al, 10h
	jg	@@bits
	mov	ah, bh
	mov	bx, cx
	mov	cx, si
	mov	si, dx
	sub	dx, dx
	jmp	@@word
@@to_zero:
	jmp	short @@zero
@@to_too_large:
	jmp	short @@too_large
@@bits:
	sub	al, 10h
	jge	@@round
@@bit:
	shr	dx, 1
	rcr	si, 1
	rcr	cx, 1
	rcr	bx, 1
	rcr	ah, 1
	inc	al
	jl	@@bit
@@round:
	add	ah, ah
	adc	bx, 0
	adc	cx, 0
	adc	si, 0
	adc	dx, 0
	xchg	si, ax			; divide by 10000 again and again
	mov	si, 2710h
	div	si
	xchg	cx, ax
	div	si
	xchg	bx, ax
	div	si
	call	putFourDigits
	sub	dx, dx
	xchg	cx, ax
	div	si
	xchg	bx, ax
	div	si
	xchg	cx, ax
	div	si
	call	putFourDigits
	mov	dx, bx
	xchg	cx, ax
	div	si
	xchg	cx, ax
	div	si
	call	putFourDigits
	mov	dx, cx
	div	si
	call	putFourDigits
	aam
	mov	cl, 4
	shl	ah, cl
	or	al, ah
	stosb
@@sign:
	mov	si, [bp-2]
	mov	al, [si+REG_SIGN]
	ror	al, 1
	stosb
	pop	di
	pop	si
	pop	bp
	ret
@@zero:
	mov	al, 0
@@fill:
	mov	cx, 9
	rep	stosb
	jmp	@@sign
@@too_large:
	mov	ch, EX_OVERFLOW
	call	raise
	mov	al, 99h
	jmp	@@fill
storeDecimal	ENDP

; by the low three bits of the address byte
addressModes	dw	baseBX_SI
		dw	baseBX_DI
		dw	baseBP_SI
		dw	baseBP_DI
		dw	baseSI
		dw	baseDI
		dw	baseBP
		dw	baseBX
; the instructions of the odd ESC bytes with a register and a high bit in the operation
groups		dw	functionOperation	; 0D9h
		dw	controlOperation	; 0DBh
		dw	badDD			; 0DDh
		dw	storeStatusAX		; 0DFh
; the memory operand of the arithmetic instructions
operandLoads	dw	loadSingle		; 0D8h: a float
		dw	loadLong		; 0DAh: a long
		dw	loadDouble		; 0DCh: a double
		dw	loadWord		; 0DEh: an int
; by the three bits for the operation
operations	dw	doAdd
		dw	doMultiply
		dw	doCompare
		dw	doCompareAndPop
		dw	doSubtract
		dw	doSubtractReversed
		dw	doDivide
		dw	doDivideReversed
; of the odd ESC bytes: FLD and FILD
loads		dw	loadSingle		; a float
		dw	loadLong		; a long
		dw	loadDouble		; a double
		dw	loadWord		; an int
; FST, FSTP, FIST and FISTP
stores		dw	storeSingle		; a float
		dw	storeLong		; a long
		dw	storeDouble		; a double
		dw	storeWord		; an int
; the operations 4 and 5 of each odd ESC byte
otherLoads	dw	loadEnvironment		; 4: FLDENV
		dw	badOperation
		dw	restoreState		; FRSTOR
		dw	loadDecimalTop		; FBLD
		dw	loadControl		; 5: FLDCW
		dw	loadExtendedTop		; FLD of a long double
		dw	badOperation
		dw	loadQwordTop		; FILD of 64 bits
; the operations 6 and 7
otherStores	dw	storeEnvironment	; 6: FSTENV
		dw	badOperation
		dw	saveState		; FSAVE
		dw	storeDecimalPop		; FBSTP
		dw	storeControl		; 7: FSTCW
		dw	storeExtendedPop	; FSTP of a long double
		dw	storeStatus		; FSTSW
		dw	storeQwordPop		; FISTP of 64 bits

; what came with int 3Ch is no ESC
badOverride:
	mov	ch, EX_INVALID
	call	raise
	jmp	return
otherInterrupts:
	ja	@@not_prefix		; the flags are from comparing the interrupt number less 34h with 8
	; int 3Ch: a segment prefix. The two highest bits of the ESC byte tell which segment
	test	ah, 20h
	jnz	badOverride
	inc	dx			; DL = 1: DI is the segment
	mov	al, ah
	mov	di, ds
	and	al, 0C0h
	jz	@@have_segment		; 0: DS
	cmp	al, 80h
	mov	di, ss
	jb	@@have_segment		; 40h: SS
	mov	di, [bp]
	ja	@@have_segment		; 0C0h: ES
	mov	di, [bp+14h]		; 80h: CS
@@have_segment:
	lods	byte ptr es:[si]
	xchg	ah, al
	and	al, 7
	jmp	short decode
@@not_prefix:
	cmp	al, 9
	jne	@@unknown
	; int 3Dh, FWAIT: make the interrupt an instruction that does nothing. In protected mode the code
	; segment must be made data for that: a bit in its descriptor in the LDT
	mov	al, ss:__emu.emProtected
	mov	bx, es
	and	bl, 0F8h
	mov	ds, ss:__emu.emLDT
	xor	[bx+5], al
	push	es			; load the changed descriptor
	pop	es
	mov	word ptr es:[si-3], MOV_SP_SP
	xor	[bx+5], al
	jmp	return
@@unknown:
	jmp	EmuVectorException

		dw	offset __emu.emMark	; match: not used

; int 34h to 3Dh. AH = the byte after the interrupt, AL = the number
e086_Entry:
	sti
	cld
	push	ax
	push	cx
	push	dx
	push	bx
	push	ds
	push	bp
	push	si
	push	di
	push	es
	mov	bp, sp
	mov	ss:__emu.emSP, bp
	les	si, [bp+12h]		; back to the interrupt's number
	dec	si
	mov	dl, 0
	lods	word ptr es:[si]	; AH = the byte after it
	sub	al, E86_FIRST_INT	; AL = the ESC byte's low three bits
	cmp	al, 8
	jae	otherInterrupts
decode:
	mov	bx, 0C007h
	and	bl, ah			; BL = the low three bits of the address byte
	and	bh, ah
	xchg	cx, ax
	cmp	bh, 0C0h
	jae	noMemory		; two registers?
	cmp	bh, 40h
	ja	@@word
	je	@@byte
	sub	ax, ax
	cmp	bl, 6			; no BP: an address by itself
	jne	@@have_offset
	lods	word ptr es:[si]
	mov	[bp+12h], si
	mov	si, ds
	jmp	short haveAddress
@@word:
	lods	word ptr es:[si]
	jmp	short @@have_offset
@@byte:
	lods	byte ptr es:[si]
	cbw
@@have_offset:
	mov	[bp+12h], si
	mov	bh, 0
	shl	bx, 1
	jmp	word ptr cs:addressModes[bx]
baseBX_SI:
	add	ax, [bp+0Ah]
	add	ax, [bp+4]
	mov	si, ds
	jmp	short haveAddress
baseBX_DI:
	add	ax, [bp+0Ah]
	add	ax, [bp+2]
	mov	si, ds
	jmp	short haveAddress
baseBP_SI:
	add	ax, [bp+6]
	add	ax, [bp+4]
	mov	si, ss
	jmp	short haveAddress
baseBP_DI:
	add	ax, [bp+6]
	add	ax, [bp+2]
	mov	si, ss
	jmp	short haveAddress
baseSI:
	add	ax, [bp+4]
	mov	si, ds
	jmp	short haveAddress
baseDI:
	add	ax, [bp+2]
	mov	si, ds
	jmp	short haveAddress
baseBX:
	add	ax, [bp+0Ah]
	mov	si, ds
	jmp	short haveAddress
noMemory:
	mov	[bp+12h], si
	mov	ax, ss
	mov	ds, ax
	mov	es, ax
	test	cl, 1
	jz	arithmetic
	jmp	short oddESC
baseBP:
	add	ax, [bp+6]
	mov	si, ss
haveAddress:
	xchg	si, ax			; SI = the segment, AX = the offset
	cmp	dl, 1
	jne	@@segment
	xchg	di, ax			; the prefix's segment instead
@@segment:
	mov	es, ax
	mov	ax, ss
	mov	ds, ax
	test	cl, 1
	jz	arithmetic
oddESC:
	cmp	ch, 0C0h		; 0D9h, 0DBh, 0DDh and 0DFh
	jae	@@registers
	jmp	loadOrStore
@@registers:
	test	ch, 20h
	jnz	@@group
	jmp	registerOperation
@@group:
	mov	bx, 6
	and	bl, cl
	jmp	word ptr cs:groups[bx]
; 0D8h, 0DAh, 0DCh and 0DEh. AX, BX, DX = the operands and the result, CX = where to go afterwards
arithmetic:
	mov	ax, 38h
	and	al, ch
	shr	ax, 1			; BP = the operation, times 2
	shr	ax, 1
	xchg	bp, ax
	cmp	ch, 0C0h
	jae	@@registers
	mov	di, __emu.emTop		; memory: push it, and pop it when the operation is done
	sub	di, EMU_REGISTER
	mov	__emu.emTop, di
	mov	bx, 6
	and	bl, cl
	call	word ptr cs:operandLoads[bx]
	mov	cx, ss
	mov	es, cx
	mov	si, EMU_REGISTER
	mov	bx, di
	lea	ax, [bx+si]
	mov	dx, ax
	mov	cx, offset returnPop
	jmp	word ptr cs:operations[bp]
@@registers:
	mov	bh, 0
	mov	bl, byte ptr cs:REGISTER_OFFSET[bx]
	mov	ax, __emu.emTop
	add	bx, ax
	test	cl, 4
	mov	dx, ax
	je	@@to_top
	mov	dx, bx			; the result goes to the other register
@@to_top:
	sub	si, si
	test	cl, 2
	jz	@@operate
	mov	si, EMU_REGISTER	; and one is popped
@@operate:
	mov	cx, offset returnPop
	jmp	word ptr cs:operations[bp]
doAdd:
	push	ax
	push	bx
	push	dx
	push	cx
	jmp	addNumbers
doMultiply:
	push	ax
	push	bx
	push	dx
	push	cx
	jmp	multiplyNumbers
doCompareAndPop:
	add	si, EMU_REGISTER
doCompare:
	push	ax
	push	bx
	push	cx
	jmp	compareNumbers
doSubtractReversed:
	xchg	bx, ax
doSubtract:
	push	ax
	push	bx
	push	dx
	push	cx
	jmp	subtractNumbers
doDivideReversed:
	xchg	bx, ax
doDivide:
	push	ax
	push	bx
	push	dx
	push	cx
	jmp	divideNumbers
loadOrStore:
	mov	bp, 6
	and	bp, cx
	test	ch, 20h
	jnz	@@others
	test	ch, 10h
	jnz	@@store
	test	ch, 8
	jnz	@@ignore		; there is no instruction with 1 there
	mov	di, __emu.emTop		; load
	mov	ax, -EMU_REGISTER
	add	di, ax
	mov	__emu.emPop, ax
	mov	ax, offset returnAddPop
	push	ax
	jmp	word ptr cs:loads[bp]
@@store:
	mov	di, __emu.emTop
	xchg	si, di
	test	ch, 8
	jnz	@@store_and_pop
	mov	ax, offset return
	push	ax
	jmp	word ptr cs:stores[bp]
@@store_and_pop:
	mov	__emu.emPop, EMU_REGISTER
	mov	ax, offset returnAddPop
	push	ax
	jmp	word ptr cs:stores[bp]
@@others:
	mov	ax, 8
	and	al, ch
	or	bp, ax
	mov	ax, offset return
	push	ax
	test	ch, 10h
	jnz	@@others_store
	jmp	word ptr cs:otherLoads[bp]
@@others_store:
	xchg	si, di
	jmp	word ptr cs:otherStores[bp]
@@ignore:
	jmp	return
badOperation:
	mov	ch, EX_INVALID
	call	raise
	ret
loadEnvironment:
	mov	cl, 4			; FLDENV, and the end of FRSTOR
	mov	ax, es:[si+2]
	mov	__emu.emStatus, ax

; FLDCW
loadControl:
	mov	ax, es:[si]
	mov	__emu.emControl, ax
	mov	ch, 0
	jmp	raise			; raise what the new control word lets through

; FSTENV. Only the control, status and tag words are true. All registers in use are tagged valid.
storeEnvironment	PROC	NEAR
	call	storeControl
	call	storeStatus
	mov	ax, __emu.emStackEnd
	sub	ax, __emu.emTop
	mov	cx, 8 * EMU_REGISTER
	cmp	ax, cx
	jb	@@count
	xchg	cx, ax
@@count:
	mov	dl, EMU_REGISTER
	div	dl
	xchg	cx, ax
	add	cx, cx
	mov	ax, 0FFFFh
	shr	ax, cl			; two bits 1 for each empty register
	stosw
	sub	ax, ax
	stosw
	stosw
	stosw
	stosw
	ret
storeEnvironment	ENDP

; FSAVE. The registers are gone after it. bug: the control and status words stay as they are
saveState	PROC	NEAR
	call	storeEnvironment
	mov	si, __emu.emTop
	mov	bp, es:[di-0Ah]
	neg	bp
	dec	bp
@@register:
	jz	@@done
	call	storeExtended
	add	si, EMU_REGISTER
	add	di, 0Ah
	shl	bp, 1
	shl	bp, 1
	jmp	@@register
@@done:
	mov	__emu.emTop, si
	ret
saveState	ENDP

; FRSTOR. The tag word tells how many registers there are
restoreState	PROC	NEAR
	mov	di, __emu.emTop
	mov	bp, es:[si+4]
	neg	bp
	dec	bp
	jz	loadEnvironment
	add	si, 14 + 8 * 10
@@skip:
	sub	si, 0Ah
	shr	bp, 1
	shr	bp, 1
	jae	@@skip
@@register:
	sub	di, EMU_REGISTER
	call	loadExtended
	sub	si, 0Ah
	shr	bp, 1
	shr	bp, 1
	jb	@@register
	add	si, 0FFFCh
	mov	__emu.emTop, di
	jmp	loadEnvironment
restoreState	ENDP

; FSTCW
storeControl	PROC	NEAR
	mov	ax, __emu.emControl
	stosw
	ret
storeControl	ENDP

; FSTSW. The top of the stack is put in as the 8087 has it
storeStatus	PROC	NEAR
	mov	ax, __emu.emStackEnd
	sub	ax, __emu.emTop
	mov	cx, 8 * EMU_REGISTER
	cmp	ax, cx
	jb	@@number
	xchg	cx, ax
@@number:
	neg	ax
	mov	cl, EMU_REGISTER
	idiv	cl
	and	al, 7
	mov	cl, 3
	shl	al, cl
	mov	cx, __emu.emStatus
	and	ch, 0C7h
	or	ch, al
	xchg	cx, ax
	stosw
	ret
storeStatus	ENDP

; FILD of 64 bits, FBLD and FLD of a long double; and their stores
loadQwordTop	PROC	NEAR
	mov	di, __emu.emTop
	sub	di, EMU_REGISTER
	call	loadQword
	sub	__emu.emTop, EMU_REGISTER
	ret
loadQwordTop	ENDP

loadDecimalTop	PROC	NEAR
	mov	di, __emu.emTop
	sub	di, EMU_REGISTER
	call	loadDecimal
	sub	__emu.emTop, EMU_REGISTER
	ret
loadDecimalTop	ENDP

loadExtendedTop	PROC	NEAR
	mov	di, __emu.emTop
	sub	di, EMU_REGISTER
	call	loadExtended
	sub	__emu.emTop, EMU_REGISTER
	ret
loadExtendedTop	ENDP

storeQwordPop	PROC	NEAR
	mov	si, __emu.emTop
	call	storeQword
	add	__emu.emTop, EMU_REGISTER
	ret
storeQwordPop	ENDP

storeDecimalPop	PROC	NEAR
	mov	si, __emu.emTop
	call	storeDecimal
	add	__emu.emTop, EMU_REGISTER
	ret
storeDecimalPop	ENDP

storeExtendedPop	PROC	NEAR
	mov	si, __emu.emTop
	call	storeExtended
	add	__emu.emTop, EMU_REGISTER
	ret
storeExtendedPop	ENDP

; the operations 0 to 3 of each odd ESC byte, with a register
registerOperations dw	loadRegister		; 0: 0D9h
		dw	badRegister		; 0DBh
		dw	freeRegister		; 0DDh
		dw	freeAndPop		; 0DFh
		dw	exchangeRegister	; 1: 0D9h
		dw	badRegister		; 0DBh
		dw	exchangeRegister	; 0DDh
		dw	exchangeRegister	; 0DFh
		dw	noOperation		; 2: 0D9h
		dw	badRegister		; 0DBh
		dw	storeRegister		; 0DDh
		dw	storeRegisterPop	; 0DFh
		dw	storeRegisterPop	; 3: 0D9h
		dw	badRegister		; 0DBh
		dw	storeRegisterPop	; 0DDh
		dw	storeRegisterPop	; 0DFh

; instructions of the ESC bytes 0D9h, 0DBh, 0DDh and 0DFh with a register: SI = the register
registerOperation:
	mov	bh, 0
	mov	bl, byte ptr cs:REGISTER_OFFSET[bx]
	mov	si, __emu.emTop
	add	si, bx
	mov	bl, 18h
	and	bl, ch
	and	cl, 6
	or	bl, cl
	cld
	mov	cx, 6
	jmp	word ptr cs:registerOperations[bx]
loadRegister:
	sub	__emu.emTop, EMU_REGISTER ; FLD
	mov	di, __emu.emTop
	rep	movsw
	jmp	return
freeAndPop:
	mov	di, EMU_REGISTER
	jmp	short freeCommon
freeRegister:
	mov	di, 0			; FFREE
freeCommon:
	mov	ax, __emu.emStackEnd
	sub	ax, EMU_REGISTER
	cmp	si, ax			; the last register: it is really gone
	je	@@last
	xchg	di, si			; another one: infinity
	mov	ax, EXP_INFINITY
	mov	cl, 0
	call	setSpecial
	add	__emu.emTop, si
	jmp	short toReturn
@@last:
	add	di, EMU_REGISTER
	mov	dx, di
	mov	cx, si
	sub	cx, __emu.emTop
	je	@@pop
	push	ss			; move the others up
	pop	es
	sub	si, 2
	mov	di, __emu.emStackEnd
	sub	di, 2
	std
	shr	cx, 1
	rep	movsw
	cld
@@pop:
	add	__emu.emTop, dx
	jmp	short toReturn
noOperation:
	test	ch, 7			; FNOP
	jz	toReturn
badRegister:
	mov	ch, EX_INVALID
	call	raise
	jmp	short toReturn
exchangeRegister:
	mov	di, __emu.emTop		; FXCH
@@word:
	mov	ax, [di]
	xchg	ax, [si]
	stosw
	add	si, 2
	loop	@@word
	jmp	return
storeRegister:
	mov	di, si			; FST
	mov	si, __emu.emTop
	rep	movsw
	jmp	return
storeRegisterPop:
	mov	di, si			; FSTP
	mov	si, __emu.emTop
	rep	movsw
	mov	__emu.emTop, si
toReturn:
	jmp	return

; what each function needs of the stack, as an index in kinds
functionKinds	db	8 dup (KIND_TOP)	; FCHS, FABS, FTST, FXAM
		db	7 dup (KIND_PUSH), KIND_TOP	; the constants
		db	KIND_TOP		; F2XM1
		db	KIND_TWO_POP		; FYL2X
		db	KIND_PUSH_ALSO		; FPTAN
		db	KIND_TWO_POP		; FPATAN
		db	KIND_PUSH_ALSO		; FXTRACT
		db	KIND_TOP
		db	KIND_DROP		; FDECSTP
		db	KIND_PUSH		; FINCSTP
		db	KIND_TWO		; FPREM
		db	KIND_TWO_POP		; FYL2XP1
		db	KIND_TOP		; FSQRT
		db	KIND_TOP
		db	KIND_TOP		; FRNDINT
		db	KIND_TWO		; FSCALE
		db	KIND_TOP
		db	KIND_TOP
; by the low five bits of the address byte
functions	dw	changeSign		; FCHS
		dw	absolute		; FABS
		dw	badFunction
		dw	badFunction
		dw	testNumber		; FTST
		dw	examineNumber		; FXAM
		dw	badFunction
		dw	badFunction
		dw	loadOne			; FLD1
		dw	loadLog2_10		; FLDL2T
		dw	loadLog2_e		; FLDL2E
		dw	loadPi			; FLDPI
		dw	loadLog10_2		; FLDLG2
		dw	loadLn2			; FLDLN2
		dw	loadZero		; FLDZ
		dw	badFunction
		dw	powerSeries		; F2XM1
		dw	logarithm		; FYL2X
		dw	partialTangent		; FPTAN
		dw	partialArctangent	; FPATAN
		dw	extract			; FXTRACT
		dw	badFunction
		dw	badFunction		; FDECSTP
		dw	badFunction		; FINCSTP
		dw	partialRemainder	; FPREM
		dw	logarithmPlus1		; FYL2XP1
		dw	squareRoot		; FSQRT
		dw	badFunction
		dw	roundNumber		; FRNDINT
		dw	scaleNumber		; FSCALE
		dw	badFunction
		dw	badFunction

changeSign	PROC	NEAR
	xor	byte ptr [si+REG_SIGN], 1
	ret
changeSign	ENDP

absolute	PROC	NEAR
	mov	byte ptr [si+REG_SIGN], 0
	ret
absolute	ENDP

extract	PROC	NEAR
	push	si
	push	di
	call	extractParts
	pop	di
	pop	si
	ret
extract	ENDP

; jumps to the end of the interrupt, which has the stack pointer from its start
badFunction	PROC	NEAR
	mov	ch, EX_INVALID
	call	raise
	jmp	return
	ret
badFunction	ENDP

; the kinds of functions, by KIND_..
kinds		dw	functionPush		; DI = the entry above ST(0), which becomes ST(0)
		dw	functionDrop		; drops ST(0)
		dw	functionTop		; SI = DI = ST(0)
		dw	functionPushAlso	; as the first, and SI = ST(0)
		dw	functionTwoPop		; DI = ST(0), SI = ST(1), which becomes ST(0)
		dw	functionTwo		; DI = ST(0), SI = ST(1)

; 0D9h with an address byte from 0E0h: the constants and the functions
functionOperation:
	mov	bx, 1Fh
	and	bl, ch
	mov	al, byte ptr cs:functionKinds[bx]
	cbw
	xchg	di, ax
	shl	bx, 1
	jmp	word ptr cs:kinds[di]
functionPush:
	mov	di, __emu.emTop
	sub	di, EMU_REGISTER
	call	word ptr cs:functions[bx]
	mov	__emu.emTop, di
	jmp	return
functionTop:
	mov	si, __emu.emTop
	mov	di, si
	mov	ax, offset return
	push	ax
	jmp	word ptr cs:functions[bx]
functionPushAlso:
	mov	si, __emu.emTop
	mov	di, si
	sub	di, EMU_REGISTER
	call	word ptr cs:functions[bx]
	mov	__emu.emTop, di
	jmp	return
functionDrop:
	add	__emu.emTop, EMU_REGISTER ; bug: that is what FINCSTP does, and FDECSTP comes here; FINCSTP is an invalid operation
	jmp	return
functionTwoPop:
	mov	di, __emu.emTop
	lea	si, [di+EMU_REGISTER]
	call	word ptr cs:functions[bx]
	mov	__emu.emTop, si
	jmp	return
functionTwo:
	mov	di, __emu.emTop
	lea	si, [di+EMU_REGISTER]
	mov	ax, offset return
	push	ax
	jmp	word ptr cs:functions[bx]

; 0DBh with an address byte from 0E0h
controlOperation:
	and	ch, 1Fh
	cmp	ch, 3
	jne	@@not_init
	mov	__emu.emMark2, 2	; FINIT
	mov	word ptr __emu.emMark, 6D65h
	mov	word ptr __emu.emMark+2, 8775h
	mov	__emu.emPop, 0
	mov	di, __emu.emStackEnd
	mov	__emu.emTop, di
	mov	bx, __emu.emStackLow	; an entry below the stack: infinity, with a NaN's mantissa
	sub	bx, di
	neg	bx
	mov	ax, EXP_INFINITY
	mov	cl, 0
	call	setSpecial
	mov	byte ptr [di+7], 0C0h
	lea	si, [di+0Ah]		; copied over the whole stack
	sub	di, 2
	mov	cx, __emu.emStackLow
	sub	cx, di
	neg	cx
	shr	cx, 1
	std
	rep	movsw
	mov	__emu.emStatus, 4100h
	mov	__emu.emControl, 33Fh
	jmp	short controlDone
@@not_init:
	cmp	ch, 2
	jne	badControl
	mov	byte ptr __emu.emStatus, 0 ; FCLEX
	jmp	short controlDone
badControl:
	mov	ch, EX_INVALID
	call	raise
controlDone:
	jmp	short return
badDD:
	jmp	badControl

; FSTSW AX
storeStatusAX:
	test	ch, 1Fh
	jnz	badControl
	mov	ax, __emu.emTop
	sub	ax, __emu.emStackEnd
	mov	cl, EMU_REGISTER
	idiv	cl
	and	al, 7
	mov	cl, 3
	shl	al, cl
	mov	cx, __emu.emStatus
	and	ch, 0C7h
	or	ch, al
	mov	[bp+10h], cx		; the program's AX
	jmp	short return

; the ends of an instruction: changes emTop by emPop, by SI, or not
returnAddPop:
	mov	si, ss:__emu.emPop
returnPop:
	add	ss:__emu.emTop, si
return:
	mov	ax, ss:__emu.emStackLow
	cmp	ss:__emu.emTop, ax
	jb	stackOverflow		; more than fits?
restoreRegisters:
	mov	sp, ss:__emu.emSP
	pop	es
	pop	di
	pop	si
	pop	bp
	pop	ds
	pop	bx
	pop	dx
	pop	cx
	pop	ax
	iret
stackOverflow:
	mov	ch, EX_STACK		; empty the stack
	mov	di, __emu.emStackEnd
	mov	__emu.emTop, di
	call	raise
	int	3
	jmp	restoreRegisters

; for e086_Shortcut, by the number after the interrupt, which is even and negative
shortcuts	dw	sine			; 0E6h. match: these three are here twice
		dw	cosine
		dw	tangent
		dw	sine			; 0ECh
		dw	cosine
		dw	tangent
		dw	arctangent
		dw	naturalLog
		dw	log2
		dw	log10
		dw	exponential
		dw	power2
		dw	power10

; int 3Eh with a number in the byte after it: the function of ST(0) with that number
e086_Shortcut:
	sti
	cld
	push	ax
	push	cx
	push	dx
	push	bx
	push	ds
	push	bp
	push	si
	push	di
	push	es
	mov	bp, sp
	mov	ss:__emu.emSP, sp
	lds	si, [bp+12h]
	lodsb
	mov	[bp+12h], si
	mov	di, ss
	mov	ds, di
	cbw
	xchg	bx, ax
	cmp	bl, 0E6h		; the first one there is
	jb	@@bad
	mov	ax, offset return
	push	ax
	jmp	word ptr cs:e086_Shortcut[bx]
@@bad:
	mov	ch, EX_INVALID
	call	raise
	jmp	return

; sets the exceptions CH in the status word. One that the control word does not mask ends in the program's
; handler, except for precision. Keeps all registers.
raise	PROC	NEAR
	push	ax
	push	cx
	push	ds
	push	ss
	pop	ds
	mov	al, byte ptr __emu.emStatus
	mov	cl, byte ptr __emu.emControl
	and	cl, 7Fh			; CL = the exceptions that are not masked
	xor	cl, 7Fh
	or	al, ch
	mov	ah, al
	and	ah, cl
	xor	ah, al
	test	ah, 8			; a masked overflow is also inexact
	jz	@@no_overflow
	or	al, 20h
@@no_overflow:
	test	al, cl
	jz	@@masked
	or	al, 80h
	mov	byte ptr __emu.emStatus, al
	and	al, cl
	cmp	al, 20h
	jne	EmuVectorException
	pop	ds
	pop	cx
	pop	ax
	ret
@@masked:
	and	al, 7Fh
	mov	byte ptr __emu.emStatus, al
	pop	ds
	pop	cx
	pop	ax
	ret
raise	ENDP

; goes to the handler of int 2, where a real 8087's exceptions arrive, with the registers of the program
EmuVectorException:
IFDEF BC30
	call	__fpuint		; AL = the interrupt
	mov	ah, 35h
ELSE
	mov	ax, 3502h
ENDIF
	int	21h
	mov	word ptr ss:__emu.emHandler, bx
	mov	word ptr ss:__emu.emHandler+2, es
	mov	sp, ss:__emu.emSP
	pop	es
	pop	di
	pop	si
	pop	bp
	pop	ds
	pop	bx
	pop	dx
	pop	cx
	pop	ax
	jmp	dword ptr ss:__emu.emHandler
EMU_PROG	ENDS
	END
