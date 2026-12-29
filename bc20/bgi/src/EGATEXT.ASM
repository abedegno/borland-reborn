; EGATEXT.ASM: the characters of the EGAVGA driver, 8 x 8 pixels and multiples of that.

	include	BGI.INC
	include	EGA.INC

	public	drawChar, setCharSize

CODE	segment	para public 'CODE'
	assume	cs:CODE, ds:CODE, es:nothing, ss:nothing

	extrn	clipBottom:word, clipLeft:word, clipRight:word, clipTop:word
	extrn	endWriting:near, fourColors:byte, graphMode:byte, lineColor:byte
	extrn	pixelAddress:near, rowBytes:word, screen:word, startColor:near

charScaleX	db	1			; each pixel is so many wide
charScaleY	db	1			; .. and high
charRows	db	0			; rows of the character that are left
charTurned	db	0			; 1: turned, to be written upwards
charRight	dw	0			; the width less 2: how far before clipRight a character starts
charBottom	dw	0
turnedChar	db	8 dup (0)

packedHeight	dw	14			; drawPacked's: the rows of a character,
packedFont	dd	0			; .. its font: nothing sets this
packedColor	db	0
packedBack	db	0

	include	FONT.INC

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
	mov	al, 8
	mul	bl
	sub	ax, 2			; 2 less: a character fits if it starts before clipRight less this
	mov	charRight, ax
	mov	al, 8
	mul	cl
	sub	ax, 2
	mov	charBottom, ax

dontDraw:
	ret

; writes the character AL at BX, CX in lineColor, if all of it is inside the clipping rectangle
drawChar:
	cmp	bx, clipLeft
	jl	dontDraw
	mov	di, clipRight
	sub	di, charRight
	cmp	bx, di
	jae	dontDraw
	cmp	cx, clipTop
	jl	dontDraw
	mov	di, clipBottom
	sub	di, charBottom
	cmp	cx, di
	jae	dontDraw
	push	ds
	push	bx
	push	cx
	call	findChar		; ES:BP
	pop	di
	pop	si
	push	es
	call	pixelAddress		; DS:DI = the screen, CH = the first pixel's bit
	push	es
	pop	ds
	mov	al, cs:lineColor
	call	startColor
	mov	dx, GC_DATA
	mov	ah, al			; AH = the colour, AL = the bit
	mov	al, ch
	pop	es
	mov	cs:charRows, 8
@@row:
	mov	ch, cs:charScaleY
@@repeat:
	push	di
	push	ax
	call	charRow
	pop	ax
	pop	di
	add	di, cs:rowBytes
	dec	ch
	jnz	@@repeat
	inc	bp
	dec	cs:charRows
	jnz	@@row
	pop	ds
	call	endWriting
	ret

; one row of pixels
charRow:
	mov	bl, es:[bp]
	mov	si, 8
@@column:
	mov	cl, cs:charScaleX
@@pixel:
	out	dx, al
	mov	bh, [di]		; the latches
	test	bl, 80h
	jz	@@next
	mov	[di], ah
@@next:
	ror	al, 1
	and	al, al
	jns	@@sameByte
	inc	di
@@sameByte:
	dec	cl
	jnz	@@pixel
	rol	bl, 1
	dec	si
	jnz	@@column
	ret

	include	FINDCHAR.INC

; Not used (inferred: from the time when the driver wrote the BIOS's text). Draws the CX characters at ES:BX
; at the position AH, AL in characters, in colour DL on DH, eight pixels wide
drawPacked:
	jcxz	findCharEnd
	mov	bp, cx
	push	es
	push	bx
	mov	word ptr packedColor, dx
	mov	bl, al			; DI = AH*packedHeight*rowBytes + AL
	mov	al, byte ptr packedHeight
	mul	ah
	mul	rowBytes
	xor	bh, bh
	add	ax, bx
	mov	di, ax
	mov	dx, GC_INDEX
	mov	al, GC_MODE
	mov	ah, WRITE_COLOR
	cmp	fourColors, 0
	je	@@set
	add	ah, ODD_EVEN
@@set:
	out	dx, ax
	mov	al, GC_BIT_MASK
	mov	ah, 0FFh
	out	dx, ax
	mov	al, packedBack		; the background goes into the latches
	mov	es, screen
	mov	es:[di], al
	mov	al, es:[di]
@@char:
	pop	bx
	pop	es
	mov	al, es:[bx]
	inc	bx
	push	es
	push	bx
	cmp	graphMode, EGA_200	; 8 x 8
	jne	@@large
	push	di
	push	bp
	call	findChar
	mov	si, bp
	pop	bp
	pop	di
	jmp	short @@found
@@large:
	mov	ah, byte ptr packedHeight
	mul	ah
	les	si, packedFont
	add	si, ax
@@found:
	mov	cx, packedHeight
	mov	bl, packedColor
	push	ds
	push	di
	mov	ds, screen
	mov	dx, GC_INDEX
	mov	al, GC_BIT_MASK
	cmp	cs:fourColors, 0
	jne	@@fourRow
@@row:
	mov	ah, es:[si]
	out	dx, ax
	inc	si
	mov	[di], bl
	add	di, ROW_BYTES
	loop	@@row
@@next:
	pop	di
	inc	di
	pop	ds
	dec	bp
	jnz	@@char
	pop	ax
	pop	ax
	call	endWriting
	ret
@@fourRow:
	mov	ah, 0FFh		; four colours: black, then the character
	out	dx, ax
	xor	bh, bh
	mov	[di], bh
	mov	bh, [di]
	mov	ah, es:[si]
	and	bl, bl
	jnz	@@bits			; colour 0: inverted
	not	ah
@@bits:
	out	dx, ax
	mov	bh, 3
	mov	[di], bh
	inc	si
	add	di, ROW_BYTES
	loop	@@fourRow
	jmp	@@next
CODE	ends

	end
