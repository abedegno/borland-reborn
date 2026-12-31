; opts: /T /e
; library: MATHW
; FBSTP.ASM: _fbstp(), the 8087's FBSTP by the processor, for XCVT.C. WIN87EM, Windows' emulator, does not have it.
	INCLUDE	RULES.ASI
	EMUL

LARGEST	EQU	0DE0BH			; the top words of 10^18 - 1 as a long double
LARGE2	EQU	6B3AH
LARGE3	EQU	763FH
LARGE4	EQU	0FFF0H

Code_Seg@
Code_EndS@
Data_Seg@
Data_EndS@

Code_Seg@
; stores DX, 0 to 9999, as four BCD digits at ES:DI, which goes on by 2
fourDigits	PROC	NEAR
	push	ax
	push	cx
	mov	al, 100
	mov	cl, 4
	xchg	ax, dx
	div	dl
	mov	dl, ah
	aam
	shl	ah, cl
	or	ah, al
	xchg	ax, dx
	aam
	shl	ah, cl
	or	al, ah
	mov	ah, dh
	stosw
	pop	cx
	pop	ax
	ret
fourDigits	ENDP

; ST(0) = a number: its 18 digits and sign go to the 10 bytes at ES:DI, and it is popped. A number that is too large
; gives 99...9, one below 1/2 gives 0.
	PUBLIC	__fbstp
__fbstp	PROC	NEAR
	push	bp
	mov	bp, sp
	push	si
	push	di
	cld
	fstp	tbyte ptr es:[di]
	mov	ax, es:[di+8]
	and	ax, 7FFFh
	sub	ax, 3FFEh			; AX = the bits before the binary point
	mov	bx, es:[di]			; DX SI CX BX = the significand
	mov	cx, es:[di+2]
	mov	dx, es:[di+6]
	mov	si, es:[di+4]
	cmp	ax, 0
	jl	small
	sub	ax, 60				; 10^18 has 60 bits
	jl	shift
	jg	large
	cmp	dx, LARGEST
	jb	shift
	ja	large
	cmp	si, LARGE2
	jb	shift
	ja	large
	cmp	cx, LARGE3
	jb	shift
	ja	large
	cmp	bx, LARGE4
	ja	large

shift:	mov	ah, 0				; shift right by -AX, plus 4 for the 64 bits: AH gets the last ones out
	sub	al, 4
words:	add	al, 16				; by 16 at a time
	jg	bits
	mov	ah, bh
	mov	bx, cx
	mov	cx, si
	mov	si, dx
	sub	dx, dx
	jmp	short words
small:	jmp	short zero
large:	jmp	short nines
bits:	sub	al, 16
	jge	round
bit:	shr	dx, 1
	rcr	si, 1
	rcr	cx, 1
	rcr	bx, 1
	rcr	ah, 1
	inc	al
	jl	bit
round:	add	ah, ah
	adc	bx, 0
	adc	cx, 0
	adc	si, 0
	adc	dx, 0

	xchg	ax, si				; divide by 10000 four times: the remainders are the digits
	mov	si, 10000
	div	si
	xchg	ax, cx
	div	si
	xchg	ax, bx
	div	si
	call	fourDigits
	sub	dx, dx
	xchg	ax, cx
	div	si
	xchg	ax, bx
	div	si
	xchg	ax, cx
	div	si
	call	fourDigits
	mov	dx, bx
	xchg	ax, cx
	div	si
	xchg	ax, cx
	div	si
	call	fourDigits
	mov	dx, cx
	div	si
	call	fourDigits
	aam					; and the last two
	mov	cl, 4
	shl	ah, cl
	or	al, ah
	stosb

sign:	mov	si, [bp-4]			; DI as it was: the last byte still has the sign
	mov	al, es:[si+9]
	and	al, 80h
	stosb
	pop	di
	pop	si
	pop	bp
	ret
zero:	mov	al, 0
fill:	mov	cx, 9
	rep	stosb
	jmp	short sign
nines:	mov	al, 99h
	jmp	short fill
__fbstp	ENDP
Code_EndS@
	END
