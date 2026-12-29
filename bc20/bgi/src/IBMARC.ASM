; IBMARC.ASM: the points of an ellipse or of a part of one, for the 8514/A driver's pie slices.

	include	BGI.INC

	public	ellipse

CODE	segment	para public 'CODE'
	assume	cs:CODE, ds:CODE, es:nothing, ss:nothing

	extrn	moveTo:near

; CF = 0: the point SI, DI is to be drawn. There is no clipping here
clipPoint:
	clc
	ret

; ellipse's arguments, on the stack in this order. It takes them off
elCenterX	equ	word ptr [bp+16h]
elCenterY	equ	word ptr [bp+14h]
elRadiusX	equ	word ptr [bp+12h]
elRadiusY	equ	word ptr [bp+10h]
elColor		equ	word ptr [bp+0Eh]
elPart		equ	word ptr [bp+0Ch]	; bit 15: only the arc between the two points, not all
elFromX		equ	word ptr [bp+0Ah]	; from the centre
elFromY		equ	word ptr [bp+8]
elToX		equ	word ptr [bp+6]
elToY		equ	word ptr [bp+4]
; its variables. Double words: E = 100 * the larger radius squared; U = E/rx/rx, V = E/ry/ry;
; the point x, y is on the ellipse when U*x*x + V*y*y = E
elX		equ	word ptr [bp-2]
elY		equ	word ptr [bp-4]
elUHigh		equ	word ptr [bp-6]
elU		equ	word ptr [bp-8]
elVHigh		equ	word ptr [bp-0Ah]
elV		equ	word ptr [bp-0Ch]
elErrorHigh	equ	word ptr [bp-0Eh]	; U*x*x + V*y*y - E
elError		equ	word ptr [bp-10h]
elSumXHigh	equ	word ptr [bp-12h]	; 2*U*x
elSumX		equ	word ptr [bp-14h]
elSumYHigh	equ	word ptr [bp-16h]	; 2*V*y
elSumY		equ	word ptr [bp-18h]
elStepXHigh	equ	word ptr [bp-1Ah]	; what the error grows by when x does
elStepX		equ	word ptr [bp-1Ch]
elStepYHigh	equ	word ptr [bp-1Eh]	; .. and shrinks by when y does
elStepY		equ	word ptr [bp-20h]
elEHigh		equ	word ptr [bp-22h]
elE		equ	word ptr [bp-24h]
elFrom		equ	word ptr [bp-26h]	; pointAngle of the arc's ends
elTo		equ	word ptr [bp-28h]
elWraps		equ	byte ptr [bp-2Ah]	; not 0: the arc goes over the angle 0
elLocals	equ	2Ah
elArguments	equ	14h

; moves to every point of an ellipse, four at a time, from the top and the bottom to the sides
ellipse:
	push	bp
	mov	bp, sp
	sub	sp, elLocals
	mov	ax, 0B800h		; not used: from a driver that wrote to memory (inferred)
	mov	es, ax
	mov	ax, elFromX
	mov	bx, elFromY
	call	pointAngle
	mov	elFrom, ax
	mov	ax, elToX
	mov	bx, elToY
	call	pointAngle
	mov	elWraps, 0
	cmp	ax, elFrom
	jg	@@radii
	mov	elWraps, 0FFh
@@radii:
	mov	elTo, ax
	test	elRadiusX, 0FFFFh	; a radius is 1 at least
	jnz	@@radiusY
	inc	elRadiusX
@@radiusY:
	test	elRadiusY, 0FFFFh
	jnz	@@larger
	inc	elRadiusY
@@larger:
	mov	ax, elRadiusY
	mov	bx, elRadiusX
	cmp	ax, bx
	ja	@@square
	mov	ax, bx
@@square:
	mul	ax
	mov	bx, 100
	call	multiplyLong		; DX:AX = the square, times 100
	jnc	@@step
	jmp	@@end
@@step:
	mov	elE, ax
	mov	elEHigh, dx
	mov	bx, elRadiusX
	call	divideLong
	call	divideLong
	mov	elU, ax
	mov	elUHigh, dx
	xor	ax, ax			; x = 0, y = the radius
	mov	elX, ax
	mov	elSumX, ax
	mov	elSumXHigh, ax
	mov	ax, elE
	mov	dx, elEHigh
	mov	bx, elRadiusY
	mov	elY, bx
	call	divideLong
	call	divideLong
	mov	elV, ax
	mov	elVHigh, dx
	call	multiplyLong
	jnc	@@sum
	jmp	@@end
@@sum:
	mov	si, dx
	mov	di, ax			; V * y
	call	multiplyLong
	jnc	@@error
	jmp	@@end
@@error:
	sub	ax, elE
	sbb	dx, elEHigh
	mov	elError, ax
	mov	elErrorHigh, dx
	shl	di, 1
	rcl	si, 1
	mov	elSumY, di
	mov	elSumYHigh, si
@@flat:
	call	fourPoints		; first a point in every column: is the error smaller with y one lower?
	call	nextSteps
	mov	ax, elError
	mov	bx, elErrorHigh
	add	ax, ax
	adc	bx, bx
	add	ax, elStepX
	adc	bx, elStepXHigh
	add	ax, elStepX
	adc	bx, elStepXHigh
	cmp	bx, elStepYHigh
	jl	@@column
	jnz	@@lower
	cmp	ax, elStepY
	jb	@@column
@@lower:
	call	lessY
@@column:
	call	moreX
	mov	ax, elSumXHigh
	cmp	ax, elSumYHigh
	jl	@@flat
	jnz	@@steep
	mov	ax, elSumX
	cmp	ax, elSumY
	jb	@@flat
@@steep:
	call	fourPoints		; then a point in every row
	call	nextSteps
	mov	ax, elStepX
	mov	bx, elStepXHigh
	shr	bx, 1
	rcr	ax, 1
	add	ax, elError
	adc	bx, elErrorHigh
	cmp	bx, elStepYHigh
	jg	@@row
	jnz	@@wider
	cmp	ax, elStepY
	ja	@@row
@@wider:
	call	moreX
@@row:
	call	lessY
	test	elY, 8000h		; until y is negative
	jz	@@steep
@@end:
	mov	sp, bp
	pop	bp
	ret	elArguments

; elStepX = 2*U*x + U, elStepY = 2*V*y - V
nextSteps:
	mov	ax, elSumX
	add	ax, elU
	mov	elStepX, ax
	mov	ax, elSumXHigh
	adc	ax, elUHigh
	mov	elStepXHigh, ax
	mov	ax, elSumY
	sub	ax, elV
	mov	elStepY, ax
	mov	ax, elSumYHigh
	sbb	ax, elVHigh
	mov	elStepYHigh, ax
	ret

moreX:
	inc	elX
	mov	ax, elStepX
	add	elError, ax
	mov	ax, elStepXHigh
	adc	elErrorHigh, ax
	mov	ax, elStepX
	add	ax, elU
	mov	elSumX, ax
	mov	ax, elStepXHigh
	adc	ax, elUHigh
	mov	elSumXHigh, ax
	ret

lessY:
	dec	elY
	mov	ax, elStepY
	sub	elError, ax
	mov	ax, elStepYHigh
	sbb	elErrorHigh, ax
	mov	ax, elStepY
	sub	ax, elV
	mov	elSumY, ax
	mov	ax, elStepYHigh
	sbb	ax, elVHigh
	mov	elSumYHigh, ax
	ret

; the points with x and -x, y and -y
fourPoints:
	mov	dx, elColor		; not used
	mov	si, elX
	mov	di, elY
	test	elPart, 8000h
	jnz	fourInArc
	call	plotPoint
	neg	si
	call	plotPoint
	neg	si
	neg	di
	call	plotPoint
	neg	si

plotPoint:
	push	di
	push	si
	add	si, elCenterX
	add	di, elCenterY
	call	clipPoint
	jc	@@end
	call	drawPoint
@@end:
	pop	si
	pop	di
	ret

fourInArc:
	call	plotInArc
	neg	si
	call	plotInArc
	neg	si
	neg	di
	call	plotInArc
	neg	si

; the point, if it is inside the arc
plotInArc:
	mov	ax, si
	mov	bx, di
	call	pointAngle
	cmp	elWraps, 0
	jne	@@wraps
	cmp	ax, elFrom
	jl	@@end
	cmp	ax, elTo
	jle	plotPoint
@@end:
	ret
@@wraps:
	cmp	ax, elFrom
	jge	plotPoint
	cmp	ax, elTo
	jle	plotPoint
	ret

; AX = a number from 0 to 8000 that grows with the angle of the point AX, BX (in place of the angle), if
; the points are of one ellipse
pointAngle:
	neg	bx
	or	ah, ah
	js	@@left
	or	bh, bh
	js	@@fourth
	sub	bx, ax
	mov	ax, bx
	ret
@@fourth:
	add	ax, 6000
	add	ax, bx
	ret
@@left:
	or	bh, bh
	js	@@third
	neg	ax
	add	ax, 2000
	sub	ax, bx
	ret
@@third:
	add	ax, 4000
	sub	ax, bx
	ret

; DX:AX = DX:AX / BX; CF = 1 if BX is 0. The product has CF = 1 if it is too large
divideLong:
	or	bx, bx
	stc
	jz	@@end
	xor	cx, cx
	xchg	cx, dx
	xchg	cx, ax
	div	bx
	xchg	cx, ax
	div	bx
	xchg	cx, dx
@@end:
	ret

; DX:AX = DX:AX * BX
multiplyLong:
	mov	cx, ax
	mov	ax, dx
	mul	bx
	jc	@@end
	xchg	cx, ax
	mul	bx
	add	dx, cx
@@end:
	ret

drawPoint:
	mov	ax, si
	mov	bx, di
	jmp	moveTo

; not used: the tables of the drivers that write to memory (BANKFILL and BANKLINE)
twoBitPixels	db	3Fh, 0, 3Fh, 40h, 3Fh, 80h, 3Fh, 0C0h
		db	0CFh, 0, 0CFh, 10h, 0CFh, 20h, 0CFh, 30h
		db	0F3h, 0, 0F3h, 4, 0F3h, 8, 0F3h, 0Ch
		db	0FCh, 0, 0FCh, 1, 0FCh, 2, 0FCh, 3
oneBitPixels	db	7Fh, 0, 7Fh, 80h, 0BFh, 0, 0BFh, 40h
		db	0DFh, 0, 0DFh, 20h, 0EFh, 0, 0EFh, 10h
		db	0F7h, 0, 0F7h, 8, 0FBh, 0, 0FBh, 4
		db	0FDh, 0, 0FDh, 2, 0FEh, 0, 0FEh, 1
colorBytes	db	0, 55h, 0AAh, 0FFh
twoBitParts	dw	0FF00h, 0FFC0h, 0FFF0h, 0FFFCh, 0FFFFh	; the pixels from one on (high byte) and up
		dw	3FC0h, 3FF0h, 3FFCh, 3FFFh		; to another one
		dw	0FC0h, 0FF0h, 0FFCh, 0FFFh
		dw	3C0h, 3F0h, 3FCh, 3FFh
fromPixel	db	0FFh, 7Fh, 3Fh, 1Fh, 0Fh, 7, 3, 1
upToPixel	db	80h, 0C0h, 0E0h, 0F0h, 0F8h, 0FCh, 0FEh, 0FFh
CODE	ends

	end
