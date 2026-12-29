; IBMTEXT.ASM: the characters of the 8514/A driver, 8 x 8 pixels and multiples of that.

	include	BGI.INC
	include	IBM8514.INC

	public	drawChar, setCharSize

CODE	segment	para public 'CODE'
	assume	cs:CODE, ds:CODE, es:nothing, ss:nothing

	extrn	callAI:near, clipBottom:word, clipRight:word, points:byte

charScaleX	db	1			; each pixel is so many wide
charScaleY	db	1			; .. and high
charTurned	db	0			; 1: turned, to be written upwards

; BL, CL = how many times 8 pixels wide and high characters are, AH = 1 to turn them
setCharSize:
	mov	charTurned, ah
	and	bl, bl
	jnz	@@height
	inc	bl
@@height:
	mov	charScaleX, bl
	and	cl, cl
	jnz	@@set
	inc	cl
@@set:
	mov	charScaleY, cl

dontDraw:
	ret

; writes the character AL at BX, CX, if it is inside the clipping rectangle. Only the right and lower
; edges count, and for the size of 8 pixels. bug: larger characters are drawn over them (only read)
drawChar:
	and	bx, bx
	js	dontDraw
	mov	di, clipRight
	sub	di, 6			; 8 less 2
	cmp	bx, di
	jae	dontDraw
	and	cx, cx
	js	dontDraw
	mov	di, clipBottom
	sub	di, 6
	cmp	cx, di
	jae	dontDraw
	push	bx
	push	cx
	call	findChar
	pop	di
	pop	si
	mov	cl, 8
@@row:
	mov	al, es:[bp]
	push	es
	push	bp
	push	cx
	call	drawRow			; one row of the character at a time, scaled
	pop	cx
	pop	bp
	pop	es
	inc	bp
	dec	cl
	jnz	@@row
	ret

turnedChar	db	8 dup (0)

	include	FINDCHAR.INC

; the next bit of DL is done: DH = the one after it. A full byte goes to BX
storeBit:
	ror	dh, 1
	jnc	@@end
	mov	[bx], dl
	inc	bx
	xor	dl, dl
@@end:
	ret

; draws the row of pixels AL of a character at SI, DI, scaled, and moves DI below it
drawRow:
	mov	bx, offset points
	mov	[bx], al
	xor	dl, dl
	mov	dh, 80h
	mov	cl, 8
@@bit:
	mov	ah, charScaleX
	cmp	ah, 1			; not wider: AL is the row
	je	@@draw
	rol	al, 1
	jc	@@dot
@@blank:
	call	storeBit
	dec	ah
	jnz	@@blank
	jmp	short @@next
@@dot:
	or	dl, dh
	call	storeBit
	dec	ah
	jnz	@@dot
@@next:
	dec	cl
	jnz	@@bit
@@draw:
	mov	rowX, si
	mov	rowY, di
	call	copyRow
	mov	cl, charScaleX
	xor	ch, ch
	mov	al, charScaleY
	xor	ah, ah
	mov	rowHeight, ax
	mul	cx
	mov	rowLength, ax
	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	mov	rowWidth, cx
	push	si
	push	di
	mov	al, HBBW
	mov	bx, offset rowBlock
	call	callAI
	mov	ax, cs
	mov	rowSegment, ax
	mov	al, HBBCHN
	mov	bx, offset rowMemory
	call	callAI
	pop	di
	pop	si
	ret

; the row BX is behind the first one in the buffer: fills in charScaleY rows
copyRow:
	mov	dl, charScaleY
	xor	dh, dh
	mov	cl, charScaleX
	xor	ch, ch
	add	di, dx
	cmp	dl, 1
	je	@@end
	mov	bp, bx
@@copy:
	mov	bx, offset points
	push	cx
@@byte:
	mov	al, [bx]
	mov	cs:[bp], al
	inc	bx
	inc	bp
	dec	cl
	jnz	@@byte
	pop	cx
	dec	dl
	jnz	@@copy
@@end:
	ret

rowBlock	dw	10, 0			; HBBW: one bit to a pixel
rowWidth	dw	0
rowHeight	dw	0
rowX		dw	0
rowY		dw	0
rowMemory	dw	6			; HBBCHN
		dw	offset points
rowSegment	dw	0
rowLength	dw	0

	include	FONT.INC
CODE	ends

	end
