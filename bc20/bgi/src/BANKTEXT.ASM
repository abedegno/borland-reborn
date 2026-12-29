; BANKTEXT.ASM: the characters of the CGA, ATT, HERC and PC3270 drivers, 8 x 8 pixels and multiples of that.

	include	BGI.INC
	include	BANK.INC

	public	drawChar, setCharSize

CODE	segment	para public 'CODE'
	assume	cs:CODE, ds:CODE, es:nothing, ss:nothing

	extrn	clipBottom:word, clipLeft:word, clipRight:word, clipTop:word
	extrn	colorBytes:byte, lineColor:byte, nextRow:word, oneBit:byte
	extrn	pixelAddress:near, screenMode:byte

colorSign	db	0			; bit 7 of setCharSize's AL; not used
charScaleX	db	1			; each pixel is so many wide
charScaleY	db	1			; .. and high
charRow		db	0			; the row's number, for nextRow
charRows	db	0			; rows of the character that are left
charTurned	db	0			; 1: turned, to be written upwards
charRight	dw	0			; the width less 2: how far before clipRight a character starts
charBottom	dw	0
	if	DRIVER ne D_PC3270
turnedChar	db	8 dup (0)
packedPlain	db	0			; drawPacked's: 0 inverts
	endif

; BL, CL = how many times 8 pixels wide and high characters are, AH = 1 to turn them, AL = the colour
setCharSize:
	mov	charTurned, ah
	mov	ah, al
	and	ah, 80h
	mov	colorSign, ah
	and	al, 3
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
	if	DRIVER eq D_PC3270
	and	bx, bx
	js	dontDraw
	else
	cmp	bx, clipLeft
	jl	dontDraw
	endif
	mov	di, clipRight
	sub	di, charRight
	cmp	bx, di
	jae	dontDraw
	if	DRIVER eq D_PC3270
	and	cx, cx
	js	dontDraw
	else
	cmp	cx, clipTop
	jl	dontDraw
	endif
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
	call	charAddress		; DS:BX = the screen, AL = the colour's bits, AH = the mask
	pop	es
	mov	cs:charRows, 8
@@row:
	mov	ch, cs:charScaleY
@@repeat:
	push	ax
	push	bx
	mov	dl, es:[bp]
	mov	di, 8
@@column:
	mov	cl, cs:charScaleX
	call	charPixel
	rol	dl, 1
	dec	di
	jnz	@@column
	pop	bx
	call	nextCharRow
	pop	ax
	dec	ch
	jnz	@@repeat
	inc	bp
	dec	cs:charRows
	jnz	@@row
	pop	ds
	ret

; CL pixels in the colour if bit 7 of DL is set; BX and the masks go on to the next
charPixel:
	test	dl, 80h
	if	DRIVER eq D_PC3270
	jz	@@next
	else
	jnz	@@set
	jmp	short @@next
	endif
@@set:
	mov	dh, [bx]
	and	dh, ah
	or	dh, al
	mov	[bx], dh
@@next:
	ror	al, 1
	ror	ah, 1
	cmp	cs:oneBit, 0
	jne	@@oneBit
	ror	al, 1
	ror	ah, 1
@@oneBit:
	and	ah, ah
	js	@@sameByte
	inc	bx
@@sameByte:
	dec	cl
	jnz	charPixel
	ret

; nextRow, but the screen's segment is in DS here
nextCharRow:
	mov	al, cs:charRow
	cmp	cs:screenMode, MODE_HERC
	jae	@@banks
	call	cs:nextRow
	mov	cs:charRow, al
	ret
@@banks:
	push	es
	call	cs:nextRow
	mov	cs:charRow, al
	mov	ax, es
	mov	ds, ax
	pop	es
	ret

	if	DRIVER eq D_PC3270
turnedChar	db	8 dup (0)
	endif

	include	FINDCHAR.INC

; DS:BX = the byte of the pixel SI, DI, AL = lineColor's bits for one pixel, AH = the mask of the others
charAddress:
	call	pixelAddress
	mov	charRow, bl
	mov	al, 0FFh
	mov	bl, lineColor
	and	bx, 3
	cmp	oneBit, 0
	je	@@bits
	and	bl, bl			; one bit: 0 or 1
	jz	@@bits
	mov	bl, 3
@@bits:
	mov	al, colorBytes[bx]
	mov	ah, cl
	not	ah
	and	al, ah
	push	es
	pop	ds
	mov	ah, cl
	mov	bx, di
	ret

	include	FONT.INC

	if	DRIVER ne D_PC3270

; Not used (inferred: from the time when the driver wrote the BIOS's text). Draws the CX characters at the
; address on the stack at the position AH, AL in characters: whole bytes, inverted if DL is 0
drawPacked:
	mov	charTurned, 0
	mov	packedPlain, dl
	push	ds
	jcxz	@@end
	push	es
	push	bx
	push	cx
	mov	bl, al
	mov	al, 8
	mul	ah
	mov	di, ax
	mov	al, 8
	mul	bl
	mov	si, ax
	call	pixelAddress
	pop	cx
@@char:
	pop	si
	pop	ds
	lodsb
	push	ds
	push	si
	push	cx
	push	es
	push	di
	push	bx
	push	cs
	pop	ds
	call	findChar
	push	es
	pop	ds
	pop	ax
	mov	cx, 8
	pop	bx
	pop	es
	push	bx
	push	es
	push	ax
	mov	dl, cs:packedPlain
@@row:
	mov	ah, ds:[bp]
	and	dl, dl
	jnz	@@put
	not	ah
@@put:
	inc	bp
	mov	es:[bx], ah
	call	cs:nextRow
	loop	@@row
	pop	bx
	pop	es
	pop	di
	inc	di
	pop	cx
	loop	@@char
	pop	ax
	pop	ax
@@end:
	pop	ds
	ret
	endif

CODE	ends

	end
