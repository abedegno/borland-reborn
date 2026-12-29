; STYLES.INC: writing text, and the text and line styles. The same in all drivers but IBM8514, which has its own.
; The driver has curX, curY, charWidth, charHeight, textFont, textUp, lineColor, setCharSize and drawChar.

; 26h: write the CX characters at ES:BX, and move on. Upwards it starts with the last one, since the
; driver manager has moved to where that belongs (inferred)
outText:
	cmp	textUp, 1
	jne	@@next
	add	bx, cx
	dec	bx
@@next:
	mov	al, es:[bx]
	and	al, al
	jz	@@end			; it ends at a zero, too
	push	es
	push	bx
	push	cx
	mov	bx, curX
	mov	cx, curY
	call	drawChar
	pop	cx
	pop	bx
	pop	es
	mov	dx, charWidth
	cmp	textUp, 1
	jne	@@right
	add	curY, dx
	dec	bx
	jmp	short @@moved
@@right:
	add	curX, dx
	inc	bx
@@moved:
	loop	@@next
@@end:
	ret

; 24h: AL = the font, AH = 1 for upwards, or 80h for no change; BX, CX = the size of characters.
; Returns BX, CX = the size that they get, in steps of 8
textStyle:
	and	ah, ah
	js	@@end
	mov	textFont, al
	mov	textUp, ah
	and	bx, 0F8h
	mov	charWidth, bx
	and	cx, 0F8h
	mov	charHeight, cx
	push	bx
	push	cx
	mov	al, lineColor		; its colour
	shr	bl, 1
	shr	bl, 1
	shr	bl, 1
	shr	cl, 1
	shr	cl, 1
	shr	cl, 1
	if	DRIVER eq D_HERC
	cmp	bl, 2			; larger ones become a step higher: the pixels are not square
	jb	@@size
	inc	cl
	pop	dx
	add	dx, 8
	mov	charHeight, dx
	push	dx
@@size:
	endif
	call	setCharSize
	pop	cx
	pop	bx
@@end:
	ret

linePattern	dw	0FFFFh			; solid
lineWidth	dw	1
linePatterns	dw	0FFFFh, 0CCCCh, 0FC78h, 0F8F8h	; solid, dotted, center and dashed lines

; 22h: AL = the style, 4 for the pattern in BX; CX = the thickness, which the driver manager sees to
lineStyle:
	cmp	al, 4
	je	@@set
	xor	ah, ah
	shl	al, 1
	mov	bx, ax
	mov	bx, linePatterns[bx]
@@set:
	mov	linePattern, bx
	mov	lineWidth, cx
	ret
