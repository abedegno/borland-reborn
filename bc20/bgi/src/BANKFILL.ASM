; BANKFILL.ASM: images, pixels and flood fills of the CGA, ATT, HERC and PC3270 drivers.

	include	BGI.INC
	include	BANK.INC

	public	flood, getPixel, imageEnd, putPixel, readImage, writeImage

CODE	segment	para public 'CODE'
	assume	cs:CODE, ds:CODE, es:nothing, ss:nothing

	extrn	attBanks:word, clipBottom:word, clipLeft:word, clipRight:word
	extrn	clipTop:word, colorBytes:byte, crtMode:byte, fromPixel:byte
	extrn	hercBanks:word, lastY:word, nextRow:word, oneBit:byte, patternBits:byte
	extrn	patternSize:word, pixelAddress:near, pixelStepAddress:near, screen:word
	extrn	screenMode:byte, upToPixel:byte

; the flood fill's variables. It counts rows from the bottom of the screen
goDown		dw	0			; the procedures for the next row
goUp		dw	0
minWhole	dw	0			; a whole byte to the left is free if the column is not less
endWhole	dw	0			; .. and to the right if it is less
bottomRow	dw	0			; the clipping rectangle's
topRow		dw	0
bytePixels	dw	0			; pixels to a byte
savedSP		dw	0
spanRight	dw	0			; the stretch of the row that is being filled
spanLeft	dw	0
		dw	0			; not used
parentRow	dw	0			; the stretch it was found from
		dw	0
parentLeft	dw	0
		dw	0
parentRight	dw	0
		dw	0
fillWith	db	0			; the colour, or FFh for the pattern
testOther	db	0			; always 0 (AL and BL of flood). Else otherColor counts as filled, too
otherColor	db	0
freeByte	db	0			; a byte without a pixel of the border: 0 or FFh
wasFilled	db	0			; FFh: part of the area had the fill colour before
nextBits	db	0			; the pattern for the next byte; DL has this one's
savedBits	dw	0			; a position: both of them,
stackFull	db	0
savedX		dw	0			; .. column,
savedRow	dw	0			; .. row,
savedAddress	dw	0			; .. address and mask
savedMask	db	0

imageRows	dw	0			; rows that are left
imageRow	db	0			; the row's number, for nextRow

; copy the pixels from SI, DI to CX, DX to ES:BX, each row from a new byte on. Returns BX behind them
readImage:
	sub	cx, si
	sub	dx, di
	inc	dx
	mov	imageRows, dx
	push	cx
	push	es
	push	bx
	call	pixelAddress		; ES:DI = the screen, CL = the first pixel's shift
	mov	imageRow, bl
	cld
	push	es
	pop	ds
	mov	si, di
	pop	di
	pop	es
	mov	cl, al
	pop	bx
	mov	dx, bx			; DX = the bytes, less 1; BL = the last byte's part
	call	bitInByte
	inc	bl
	shr	dx, 1
	shr	dx, 1
	cmp	cs:oneBit, 0
	je	@@width
	dec	bl
	shr	dx, 1
@@width:
	mov	bl, cs:upToPixel[bx]
	mov	al, cs:imageRow
@@row:
	push	ax
	push	dx
	push	si
	call	readRow
	pop	si
	pop	dx
	pop	ax
	xchg	bx, si
	cmp	cs:screenMode, MODE_HERC
	jb	@@oneSegment
	push	es
	call	cs:nextRow
	push	es
	pop	ds
	pop	es
	jmp	short @@next
@@oneSegment:
	call	cs:nextRow
@@next:
	xchg	bx, si
	dec	cs:imageRows
	jnz	@@row
	mov	bx, di
	push	cs
	pop	ds
	ret

readRow:
	lodsb
	mov	ah, al
@@byte:
	lodsb
	mov	ch, al
	shl	ax, cl
	and	dx, dx
	jz	@@last
	mov	es:[di], ah
	inc	di
	mov	ah, ch
	dec	dx
	jmp	@@byte
@@last:
	and	ah, bl
	mov	es:[di], ah
	inc	di
	ret

imagePut	dw	0			; one of these five, by restoreBitmap's AL
imageWidth	db	0			; less 1, its low byte
imagePuts	dw	offset putCopy, offset putXor, offset putOr, offset putAnd, offset putNot

; for these: AL = the image's bits, BL = the bits of the byte that belong to the image
putXor:
	xor	es:[di], al
	ret

putOr:
	or	es:[di], al
	ret

putAnd:
	not	bl
	or	al, bl
	and	es:[di], al
	ret

putCopy:
	and	al, bl
	not	bl
	and	bl, es:[di]
	or	al, bl
	mov	es:[di], al
	ret

putNot:
	not	al
	jmp	putCopy

; put the image at ES:BX on the screen, from SI, DI to CX, DX, combined as AL says. Returns BX behind it
writeImage:
	sub	dx, di
	inc	dx
	mov	imageRows, dx
	push	bx
	xor	bh, bh
	mov	bl, al
	shl	bl, 1
	add	bx, offset imagePuts
	mov	bx, [bx]
	mov	imagePut, bx
	mov	bx, si
	mov	ax, cx
	sub	ax, bx
	mov	imageWidth, al
	shr	ax, 1			; the bytes, less 1
	shr	ax, 1
	cmp	oneBit, 0
	je	@@width
	shr	ax, 1
@@width:
	inc	ax
	pop	bx
	push	ax
	push	si
	push	cx
	push	es
	push	bx
	call	pixelAddress
	mov	imageRow, bl
	cld
	pop	si
	pop	ds
	mov	cl, al
	pop	bx
	call	bitInByte
	cmp	cs:oneBit, 0
	jne	@@right
	inc	bl
@@right:
	mov	ch, cs:upToPixel[bx]	; the last byte's part
	pop	bx
	call	bitInByte
	mov	bh, cs:fromPixel[bx]	; the first byte's part
	mov	bl, ch
	pop	dx
	mov	al, cs:imageRow
@@row:
	push	ax
	push	bx
	push	dx
	push	di
	call	writeRow
	pop	di
	pop	dx
	pop	bx
	pop	ax
	xchg	bx, di
	call	cs:nextRow
	xchg	bx, di
	dec	cs:imageRows
	jnz	@@row
	mov	bx, si
	push	cs
	pop	ds
	ret

writeRow:
	push	bx
	lodsb
	dec	dx
	xor	ah, ah
	mov	ch, al
	mov	bl, bh			; the bits of two bytes in AX
@@byte:
	shr	ax, cl
	and	dx, dx
	jz	@@last
	call	cs:imagePut
	mov	bl, 0FFh
	inc	di
	mov	ah, ch
	lodsb
	mov	ch, al
	dec	dx
	jmp	@@byte
@@last:
	mov	dh, 3
	cmp	cs:oneBit, 0
	je	@@bits
	mov	dh, 7
@@bits:
	mov	dl, cs:imageWidth
	and	dl, dh			; does the last byte end before the image?
	sub	dh, dl
	mov	dl, cl
	cmp	cs:oneBit, 0
	jne	@@shift
	shr	dl, 1
@@shift:
	cmp	dh, dl
	pop	dx
	jge	@@end
	call	cs:imagePut
	inc	di
	mov	ah, ch
	xor	al, al
	shr	ax, cl
	mov	bl, 0FFh
@@end:
	and	bl, dl
	call	cs:imagePut
	ret

; AL, BL = the first bit of column BX in its byte: pixelInByte again
bitInByte:
	and	bx, 7
	cmp	cs:oneBit, 0
	jne	@@oneBit
	and	bl, 3
	shl	bl, 1
@@oneBit:
	mov	al, bl
	ret

putPixels	dw	offset put320, offset put320, offset put640, offset putMCGA	; by crtMode
		dw	offset putHerc, offset putATT, offset put3270
getPixels	dw	offset get320, offset get320, offset get640, offset getMCGA
		dw	offset getHerc, offset getATT, offset get3270

; 2Eh: DX = the colour of the pixel AX, BX
getPixel:
	mov	si, ax
	mov	di, bx
	mov	es, screen
	mov	bl, crtMode
	xor	bh, bh
	shl	bl, 1
	call	getPixels[bx]
	mov	dl, al
	xor	dh, dh
	ret

; 30h: set the pixel AX, BX to colour DL
putPixel:
	and	dx, 3
	cmp	oneBit, 0
	je	@@put
	and	dl, 1
@@put:
	mov	si, ax
	mov	di, bx
	mov	es, screen
	mov	bl, crtMode
	xor	bh, bh
	shl	bl, 1
	jmp	putPixels[bx]

put320:
	call	rowAddress
	mov	ax, si
	shr	ax, 1
	shr	ax, 1
	add	di, ax			; the byte
	and	si, 3			; the row of twoBitPixels, with the colour a table of words
	shl	si, 1
	shl	si, 1
	add	si, dx
	shl	si, 1
	mov	ax, word ptr twoBitPixels[si]
	and	al, es:[di]
	or	al, ah
	mov	es:[di], al
	ret

; four banks: their procedures differ in the bytes to a row
putATT:
	mov	bx, dx
	mov	ax, di
	and	di, 3
	shl	di, 1
	mov	es, attBanks[di]
	shr	ax, 1
	shr	ax, 1
	mov	di, 80
	jmp	short putInBank

putHerc:
	mov	bx, dx
	mov	ax, di
	and	di, 3
	shl	di, 1
	mov	es, hercBanks[di]
	shr	ax, 1
	shr	ax, 1
	mov	di, 90

putInBank:
	mul	di
	mov	di, ax
	mov	ax, si
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	add	di, ax
	and	si, 7
	shl	si, 1
	add	si, bx
	shl	si, 1
	mov	ax, word ptr oneBitPixels[si]
	and	al, es:[di]
	or	al, ah
	mov	es:[di], al
	ret

put3270:
	mov	ax, 90
	jmp	short putInRow

putMCGA:
	mov	ax, 80

putInRow:
	push	dx
	mul	di
	pop	dx
	mov	di, ax
	jmp	short putBit

put640:
	call	rowAddress

putBit:
	mov	ax, si
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	add	di, ax
	and	si, 7
	shl	si, 1
	add	si, dx
	shl	si, 1
	mov	ax, word ptr oneBitPixels[si]
	and	al, es:[di]
	or	al, ah
	mov	es:[di], al
	ret

get320:
	call	rowAddress
	mov	ax, si
	shr	ax, 1
	shr	ax, 1
	add	di, ax
	mov	cx, si
	and	cx, 3			; turn the pixel down to bits 1 and 0
	inc	cx
	shl	cx, 1
	mov	al, es:[di]
	rol	al, cl
	and	al, 3
	ret

getATT:
	mov	ax, di
	and	di, 3
	shl	di, 1
	mov	es, attBanks[di]
	shr	ax, 1
	shr	ax, 1
	mov	di, 80
	jmp	short bankPixel

getHerc:
	mov	ax, di
	and	di, 3
	shl	di, 1
	mov	es, hercBanks[di]
	shr	ax, 1
	shr	ax, 1
	mov	di, 90

bankPixel:
	mul	di
	mov	di, ax

bitPixel:
	mov	ax, si
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	add	di, ax
	mov	cx, si
	and	cl, 7
	inc	cl
	mov	al, es:[di]
	rol	al, cl
	and	al, 1
	ret

get3270:
	mov	ax, 90
	jmp	short getInRow

getMCGA:
	mov	ax, 80

getInRow:
	push	dx
	mul	di
	pop	dx
	mov	di, ax
	jmp	bitPixel

get640:
	call	rowAddress
	jmp	bitPixel

; DI = the address of row DI, in two banks: the lowest bit is the bank
rowAddress:
	push	dx
	mov	ax, di
	shr	ax, 1			; the bank
	pushf
	mov	di, 80
	mul	di
	popf
	jnc	@@even
	add	ax, BANK_SIZE
@@even:
	mov	di, ax
	pop	dx
	ret

; Fills the area around the pixel SI, DI up to the colour DH. DL = the colour, or FFh for the pattern;
; BL = 0 (testOther), AL = the pattern's number. Returns AL with bit 7 set if the stack was too small.
;
; The stack below SP-80h, down to the start of its segment, holds stretches to look at: address and mask,
; column, row. Each is filled to both sides, then the rows above and below it are searched for free pixels.
; In the loops: SI = the column, BX = the row from the bottom, DI = its byte, CL = the pixel's bits,
; CH = the byte or flags, DL = the pattern for this byte, DH = the border in all pixels
flood:
	push	cs
	pop	ds
	call	chooseMoves
	call	checkPattern
	cmp	dl, 0FFh
	je	@@border
	cmp	dl, 4
	jb	@@colors		; the colour: at most 3, or 1
	mov	dl, 3
@@colors:
	cmp	oneBit, 0
	je	@@border
	cmp	dl, 2
	jb	@@border
	mov	dl, 1
@@border:
	mov	fillWith, dl
	mov	bh, al
	mov	word ptr testOther, bx
	mov	savedSP, sp
	mov	stackFull, 0
	mov	bp, sp
	sub	bp, 80h			; for calls
	mov	bl, dh
	and	bx, 3
	mov	dh, colorBytes[bx]
	cmp	oneBit, 0
	je	@@stack
	and	dh, dh
	jz	@@stack
	mov	dh, 0FFh
@@stack:
	push	dx
	mov	ax, 0FFFFh		; the end
	dec	bp
	dec	bp
	mov	[bp], ax
	mov	ax, lastY		; the first stretch: the row
	sub	ax, di
	dec	bp
	dec	bp
	mov	[bp], ax
	mov	parentRow, ax
	mov	parentLeft, 0		; its parent has any width
	mov	ax, clipRight
	mov	parentRight, ax
	dec	bp			; .. the column
	dec	bp
	mov	[bp], si
	mov	wasFilled, 0
	call	firstAddress		; .. and the address
	dec	bp
	dec	bp
	mov	[bp], di
	not	cl
	pop	dx
	call	findFreeByte
	call	rowBits
	mov	al, es:[di]
	and	al, cl			; is the pixel the border's?
	mov	ah, dh
	and	ah, cl
	cmp	al, ah
	je	@@end
	xor	ch, ch
	jmp	short @@fill		; CH = 0: search downwards
@@next:
	pop	bx
	mov	parentRow, bx
	mov	ax, spanLeft
	mov	parentLeft, ax
	mov	ax, spanRight
	mov	parentRight, ax
	mov	cx, [bp]
	inc	bp
	inc	bp
	cmp	cx, -1			; the end?
	jne	@@fill
@@end:
	mov	sp, savedSP
	mov	al, stackFull		; bit 7
	ror	al, 1
	ret
@@fill:
	mov	di, [bp]
	inc	bp
	inc	bp
	mov	si, [bp]
	inc	bp
	inc	bp
	mov	bx, [bp]
	inc	bp
	inc	bp
	call	rowSegment
	push	bx
	mov	al, ch
	push	ax			; its flags
	call	fillRight
	call	fillLeft
	pop	ax
	test	al, 2			; found from a stretch in the fill colour: only go on in that direction
	jz	@@fresh
	test	al, 80h
	jnz	@@upOnly
	jmp	short @@downOnly
@@fresh:
	cmp	wasFilled, 0		; crossed the fill colour: look everywhere
	jne	@@both
	call	aboveParent
	jnc	@@below
@@upOnly:
	call	searchUp		; above its parent and no wider: no need to look back
	jmp	@@next
@@below:
	call	belowParent
	jc	@@downOnly
@@both:
	call	searchUp
@@downOnly:
	call	searchDown
	jmp	@@next

; CF = 1 if the stretch is just above its parent and not wider
aboveParent:
	mov	ax, parentRow
	inc	ax
	cmp	ax, bx
	jne	notWithin

withinParent:
	mov	ax, parentLeft
	dec	ax
	cmp	spanLeft, ax
	jle	notWithin
	mov	ax, parentRight
	inc	ax
	cmp	spanRight, ax
	ret

; .. just below its parent
belowParent:
	mov	ax, parentRow
	dec	ax
	cmp	ax, bx
	je	withinParent

notWithin:
	xor	al, al
	ret

searchUp:
	cmp	bx, topRow
	jae	@@end
	call	goUp
	call	rowBits
	mov	ch, 80h			; flags: upwards
	call	searchRow
@@end:
	ret

searchDown:
	call	restorePosition
	cmp	bx, bottomRow
	je	@@end
	call	goDown
	call	rowBits
	xor	ch, ch
	call	searchRow
@@end:
	ret

; from the pixel after SI to the left, up to the border; sets spanLeft and saves the position there
fillLeft:
	mov	ch, es:[di]
	cmp	si, clipLeft
	je	@@pixel
	dec	si
	rol	cl, 1
	cmp	oneBit, 0
	jne	@@test
	rol	cl, 1
@@test:
	test	cl, 1
	jz	@@pixel
	dec	di			; the next byte: its pattern
	xchg	nextBits, dl
	mov	ch, es:[di]
@@pixel:
	mov	al, ch
	and	al, cl
	mov	ah, dh
	and	ah, cl
	cmp	al, ah
	je	@@stop			; the border
	mov	al, dl			; a pixel of the pattern into CH
	and	al, cl
	mov	ah, cl
	not	ah
	and	ch, ah
	or	ch, al
	cmp	si, clipLeft
	je	@@stop
	dec	si
	rol	cl, 1
	cmp	oneBit, 0
	jne	@@moved
	rol	cl, 1
@@moved:
	test	cl, 1
	jz	@@whole
	mov	es:[di], ch
	dec	di
	xchg	nextBits, dl
	mov	ch, es:[di]
@@whole:
	test	cl, 1			; CL = 1: a byte starts
	jz	@@pixel
	call	wholeLeft
	jmp	@@pixel
@@stop:
	mov	es:[di], ch		; one too far
	inc	si
	ror	cl, 1
	cmp	oneBit, 0
	jne	@@back
	ror	cl, 1
@@back:
	test	cl, 80h
	jz	@@save
	inc	di
	xchg	nextBits, dl
	mov	ch, es:[di]
@@save:
	mov	spanLeft, si
	call	savePosition
	ret

; fills whole bytes to the left, as long as they are like freeByte
wholeLeft:
	mov	al, freeByte
@@next:
	mov	ch, es:[di]
	cmp	ch, al
	jne	@@end
	mov	es:[di], dl
	cmp	si, minWhole
	jl	@@end
	sub	si, bytePixels
	dec	di
	xchg	nextBits, dl
	jmp	@@next
@@end:
	ret

; from SI to the right, up to the border; sets spanRight and returns to SI
fillRight:
	call	savePosition
	mov	ch, es:[di]
@@pixel:
	mov	al, ch
	and	al, cl
	mov	ah, dh
	and	ah, cl
	cmp	al, ah
	je	@@stop
	mov	al, dl
	and	al, cl
	mov	ah, cl
	not	ah
	and	ch, ah
	or	ch, al
	cmp	si, clipRight
	jge	@@stop
	inc	si
	ror	cl, 1
	cmp	oneBit, 0
	jne	@@moved
	ror	cl, 1
@@moved:
	test	cl, 80h
	jz	@@whole
	mov	es:[di], ch
	inc	di
	xchg	nextBits, dl
	mov	ch, es:[di]
@@whole:
	test	cl, 80h
	jz	@@pixel
	call	wholeRight
	jmp	@@pixel
@@stop:
	mov	es:[di], ch
	dec	si
	mov	spanRight, si
	jmp	restorePosition

wholeRight:
	mov	al, freeByte
@@next:
	mov	ch, es:[di]
	cmp	ch, al
	jne	@@end
	mov	es:[di], dl
	cmp	si, endWhole
	jae	@@end
	add	si, bytePixels
	inc	di
	xchg	nextBits, dl
	jmp	@@next
@@end:
	ret

; Looks through the row from SI to spanRight for pixels to fill, and puts the first of each run on the
; stack. CH = 80h for upwards; bit 0: in a run, bit 1: the fill colour was there
searchRow:
	and	ch, 80h
	jmp	short @@pixel
@@next:
	inc	si
	ror	cl, 1
	cmp	oneBit, 0
	jne	@@moved
	ror	cl, 1
@@moved:
	test	cl, 80h
	jz	@@pixel
	xchg	nextBits, dl
	inc	di
	call	skipFree
@@pixel:
	mov	al, es:[di]
	and	al, cl
	mov	ah, dh
	and	ah, cl
	cmp	al, ah
	jne	@@free
	and	ch, 0FEh		; the border: the run ends
	jmp	short @@continue
@@free:
	cmp	fillWith, 0FFh
	jne	@@other
	mov	ah, dl			; an empty part of the pattern: does not show whether it has been filled
	or	ah, nextBits
	jz	@@filled
@@other:
	cmp	testOther, 0
	je	@@compare
	cmp	dl, otherColor
	jne	@@compare
@@filled:
	or	ch, 2
	mov	wasFilled, 0FFh
	jmp	short @@found
@@compare:
	test	cl, 80h
	jz	@@one
	call	skipFilled		; skip bytes that are filled
	jnz	@@one
	and	ch, 0FEh
	jmp	short @@continue
@@one:
	mov	ah, dl
	and	ah, cl
	cmp	ah, al
	je	@@continue		; filled: goes on without a new run
@@found:
	test	ch, 1
	jnz	@@continue
	or	ch, 1
	cmp	bp, 0Eh			; room for four words?
	jb	@@full
	dec	bp
	dec	bp
	mov	[bp], bx
	dec	bp
	dec	bp
	mov	[bp], si
	dec	bp
	dec	bp
	mov	[bp], di
	dec	bp
	dec	bp
	mov	[bp], cx
@@continue:
	cmp	si, spanRight
	jae	@@end
	jmp	@@next
@@full:
	mov	stackFull, 0FFh
@@end:
	ret

; goes over bytes that have the pattern. NZ: the first one has not, or the pixel after them is not the border's
skipFilled:
	cmp	dl, es:[di]
	jne	@@end
	mov	ax, spanRight
	sub	ax, bytePixels
@@next:
	cmp	dl, es:[di]
	jne	@@test
	cmp	si, ax
	jg	@@test
	add	si, bytePixels
	inc	di
	xchg	nextBits, dl
	jmp	@@next
@@test:
	mov	al, es:[di]
	and	al, cl
	mov	ah, dh
	and	ah, cl
	cmp	ah, al
@@end:
	ret

; in a run: goes over bytes like freeByte
skipFree:
	test	ch, 1
	jz	@@end
	mov	ax, spanRight
	sub	ax, bytePixels
	push	cx
	mov	ch, freeByte
@@next:
	cmp	ch, es:[di]
	jne	@@done
	cmp	si, ax
	jae	@@done
	add	si, bytePixels
	inc	di
	xchg	nextBits, dl
	jmp	@@next
@@done:
	pop	cx
@@end:
	ret

savePosition:
	mov	savedX, si
	mov	savedRow, bx
	mov	savedAddress, di
	mov	savedMask, cl
	call	rowBits
	mov	al, dl
	mov	ah, nextBits
	mov	savedBits, ax
	ret

; DL, nextBits = what to fill row BX with: this byte's and the other one's
rowBits:
	mov	ax, bx
	mov	bl, fillWith
	cmp	bl, 0FFh
	je	@@pattern		; the pattern
	and	bx, 3
	mov	dl, colorBytes[bx]
	mov	bx, ax
	cmp	oneBit, 0
	je	@@set
	and	dl, dl
	jz	@@set
	mov	dl, 0FFh
@@set:
	mov	nextBits, dl
	ret
@@pattern:
	push	ax
	push	dx
	neg	ax
	add	ax, lastY		; its row from the top
	and	ax, 7
	cmp	oneBit, 0
	jne	@@oneBit
	shl	ax, 1
@@oneBit:
	mov	bx, ax
	pop	dx
	mov	ax, word ptr patternBits[bx]
	mov	dl, al
	cmp	oneBit, 0
	je	@@order
	mov	ah, al
@@order:
	test	si, 4			; two bits to a pixel: two bytes for 8 pixels
	jnz	@@next
	xchg	ah, dl
@@next:
	mov	nextBits, ah
	pop	bx
	ret

restorePosition:
	mov	si, savedX
	mov	bx, savedRow
	mov	di, savedAddress
	mov	cl, savedMask
	mov	ax, savedBits
	mov	nextBits, ah
	mov	dl, al
	ret

; freeByte = the byte at DI if it has no pixel of the border, or else 0 or FFh
findFreeByte:
	mov	al, es:[di]
	cmp	oneBit, 0
	jne	@@oneBit
	mov	freeByte, al
	xor	al, dh
	mov	ah, 3
@@pixel:
	test	al, ah			; one like the border?
	jz	@@border
	shl	ah, 1
	shl	ah, 1
	jnc	@@pixel
	ret
@@zero:
	mov	freeByte, 0
	ret
@@oneBit:
	and	al, al
	jz	@@zero
@@border:
	and	dh, dh			; the border is black
	jnz	@@zero
	mov	freeByte, 0FFh
	ret

; a pattern of zeros is taken for colour 0
checkPattern:
	cmp	dl, 0FFh
	jne	@@end
	push	bx
	push	cx
	push	ax
	mov	bx, offset patternBits
	mov	cx, patternSize
	jcxz	@@black
	xor	al, al
@@next:
	or	al, [bx]
	inc	bx
	loop	@@next
	and	al, al
	jnz	@@done
@@black:
	xor	dl, dl
@@done:
	pop	ax
	pop	cx
	pop	bx
@@end:
	ret

; the address of the first pixel, and the limits
firstAddress:
	call	pixelStepAddress
	push	ax
	mov	bytePixels, 4		; pixels to a byte
	cmp	oneBit, 0
	je	@@set
	mov	bytePixels, 8
@@set:
	mov	ax, clipLeft
	add	ax, bytePixels
	mov	minWhole, ax
	mov	ax, clipRight
	sub	ax, bytePixels
	inc	ax
	mov	endWhole, ax
	mov	ax, lastY
	sub	ax, clipBottom
	mov	bottomRow, ax
	mov	ax, lastY
	sub	ax, clipTop
	mov	topRow, ax
	pop	ax
	ret

rowMoves	dw	offset fillDown2, offset fillUp2	; by crtMode
		dw	offset fillDown2, offset fillUp2
		dw	offset fillDown2, offset fillUp2
		dw	offset fillDownMCGA, offset fillUpMCGA
		dw	offset fillDownHerc, offset fillUpHerc
		dw	offset fillDownATT, offset fillUpATT
		dw	offset fillDown3270, offset fillUp3270

; goDown, goUp = the procedures for crtMode. They change BX, DI and ES
chooseMoves:
	push	ax
	push	bx
	mov	bl, crtMode
	shl	bl, 1
	shl	bl, 1
	xor	bh, bh
	add	bx, offset rowMoves	; two words for each mode
	mov	ax, [bx]
	mov	goDown, ax
	mov	ax, [bx+2]
	mov	goUp, ax
	pop	bx
	pop	ax
	ret

fillDown2:
	dec	bx
	test	bl, 1
	jnz	@@even
	add	di, BANK_SIZE
	ret
@@even:
	sub	di, BANK_SIZE-80
	ret

fillUp2:
	inc	bx
	test	bl, 1
	jnz	@@odd
	add	di, BANK_SIZE-80
	ret
@@odd:
	sub	di, BANK_SIZE
	ret

fillDownMCGA:
	dec	bx
	add	di, 80
	ret

fillUpMCGA:
	inc	bx
	sub	di, 80
	ret

fillDown3270:
	dec	bx
	add	di, 90
	ret

fillUp3270:
	inc	bx
	sub	di, 90
	ret

; ES = the bank of row BX, if there are four
rowSegment:
	mov	al, crtMode
	cmp	al, MODE_HERC
	jb	segmentSet
	cmp	al, MODE_ATT+1
	jae	segmentSet
	push	bx
	not	bl			; its number from the top
	and	bx, 3
	cmp	al, MODE_ATT
	je	attSegment
	jmp	short hercSegment

fillDownHerc:
	dec	bx
	push	bx
	not	bl
	and	bx, 3
	jnz	hercSegment
	add	di, 90

hercSegment:
	shl	bl, 1
	mov	es, cs:hercBanks[bx]
	pop	bx

segmentSet:
	ret

fillUpHerc:
	inc	bx
	push	bx
	not	bl
	and	bx, 3
	cmp	bl, 3
	jne	hercSegment
	sub	di, 90
	jmp	hercSegment

fillDownATT:
	dec	bx
	push	bx
	not	bl
	and	bx, 3
	jnz	attSegment
	add	di, 80

attSegment:
	shl	bl, 1
	mov	es, cs:attBanks[bx]
	pop	bx
	ret

fillUpATT:
	inc	bx
	push	bx
	not	bl
	and	bx, 3
	cmp	bl, 3
	jne	attSegment
	sub	di, 80
	jmp	attSegment

; for each pixel of a byte and each colour: the bits that stay, and the ones to set
twoBitPixels	db	3Fh, 0, 3Fh, 40h, 3Fh, 80h, 3Fh, 0C0h
		db	0CFh, 0, 0CFh, 10h, 0CFh, 20h, 0CFh, 30h
		db	0F3h, 0, 0F3h, 4, 0F3h, 8, 0F3h, 0Ch
		db	0FCh, 0, 0FCh, 1, 0FCh, 2, 0FCh, 3
oneBitPixels	db	7Fh, 0, 7Fh, 80h, 0BFh, 0, 0BFh, 40h
		db	0DFh, 0, 0DFh, 20h, 0EFh, 0, 0EFh, 10h
		db	0F7h, 0, 0F7h, 8, 0FBh, 0, 0FBh, 4
		db	0FDh, 0, 0FDh, 2, 0FEh, 0, 0FEh, 1

imageEnd	label	near
CODE	ends

	end
