; FINDCHAR.INC: the 8 x 8 pixels of a character, for all drivers. The driver has the letters (FONT.INC),
; charTurned, 1 for characters that are written upwards, and turnedChar, 8 bytes.

; ES:BP = the 8 bytes of the character AL. The digit 0 is drawn as the letter O; letters are the driver's
; own, the others the BIOS's; from 80h on they are the font at interrupt 1Fh, or blank without one
findChar:
	cmp	al, '0'
	jne	@@found
	mov	al, 'O'
@@found:
	xor	ah, ah
	mov	bp, ax			; 8 bytes each
	shl	bp, 1
	shl	bp, 1
	shl	bp, 1
	cmp	al, 'A'
	jb	@@noLetter
	cmp	al, 'z'+1
	jb	@@letter
@@noLetter:

	if	DRIVER ne D_IBM8514		; its outText leaves no numbers from 80h on
	cmp	al, 80h
	jb	@@bios
	if	DRIVER ne D_PC3270
	mov	ax, 0
	mov	es, ax
	mov	bx, 1Fh*4
	sub	bp, 80h*8
	mov	ax, es:[bx]
	if	BC30
	mov	dx, es:[bx+2]
	mov	bx, ax
	or	bx, dx
	jz	@@blank
	add	bp, ax
	mov	es, dx
	jmp	@@turn
	else
	and	ax, ax
	jz	@@blank			; bug: a font at offset 0 of its segment is taken for none
	add	bp, ax
	mov	ax, es:[bx+2]
	mov	es, ax
	and	ax, ax
	jnz	@@turn
	endif
	endif
@@blank:
	mov	bp, ' '*8
	endif

@@bios:
	add	bp, 0FA6Eh		; F000:FA6E, the font for 0 to 7Fh
	mov	ax, 0F000h
	mov	es, ax
	jmp	short @@turn
@@letter:
	push	cs
	pop	es
	add	bp, offset letters-'A'*8
@@turn:
	cmp	charTurned, 0
	je	@@end
	mov	ax, es:[bp]		; upwards: rows become columns
	mov	bx, es:[bp+2]
	mov	cx, es:[bp+4]
	mov	dx, es:[bp+6]
	push	cs
	pop	es
	mov	di, offset turnedChar
	mov	bp, 8
@@column:
	shr	al, 1
	rcl	si, 1
	shr	ah, 1
	rcl	si, 1
	shr	bl, 1
	rcl	si, 1
	shr	bh, 1
	rcl	si, 1
	shr	cl, 1
	rcl	si, 1
	shr	ch, 1
	rcl	si, 1
	shr	dl, 1
	rcl	si, 1
	shr	dh, 1
	rcl	si, 1
	xchg	si, ax
	stosb
	xchg	si, ax
	dec	bp
	jnz	@@column
	mov	bp, offset turnedChar
@@end:
findCharEnd:
	ret
