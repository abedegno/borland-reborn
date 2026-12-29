; EGAFILL.ASM: images, pixels and flood fills of the EGAVGA driver.

	include	BGI.INC
	include	EGA.INC

	public	flood, imageEnd, readImage, readPixel, writeImage, writePixel

CODE	segment	para public 'CODE'
	assume	cs:CODE, ds:CODE, es:nothing, ss:nothing

	extrn	address40:near, address80:near, clipBottom:word, clipLeft:word
	extrn	clipRight:word, clipTop:word, crtMode:byte, endWriting:near
	extrn	fourColors:byte, fromPixel:byte, lastY:word, patternPlanes:byte
	extrn	patternSize:word, pixelAddress:near, planeColor:near, rowBytes:word
	extrn	upToPixel:byte

; the flood fill's variables. It counts rows from the bottom of the screen
		dw	0			; not used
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
curRow		dw	0			; the row of the pixel SI
wasFilled	db	0			; FFh: part of the area had the fill colour before
stackFull	db	0
minWhole	dw	0			; set, but not used
endWhole	dw	0			; a whole byte to the right is free if the column is less
bottomRow	dw	0			; the clipping rectangle's
topRow		dw	0
savedX		dw	0			; a position: column,
savedRow	dw	0			; .. row,
savedAddress	dw	0			; .. address
savedPixel	db	0			; .. and pixel of the byte

pixelMasks	db	80h, 40h, 20h, 10h, 8, 4, 2, 1	; BX is here for xlat: pixel AL's bit,
pixelColors	db	8 dup (0)		; .. and 8 further on what to fill it with
rowShows	db	0			; 0: the row is all black: does not show whether it has been filled
rowPlanes	db	4 dup (0)		; what to fill a byte of the row with, for each plane
rowIsOther	db	0			; FFh: the row is otherPlanes
testOther	db	0			; always 0 (BL of flood). Else otherPlanes counts as filled, too
otherPlanes	dw	0, 0			; AX and CX of flood

imageRows	dw	0			; rows that are left

; copy the pixels from SI, DI to CX, DX to ES:BX: each row plane by plane, from plane 3 down, and each
; from a new byte on. Returns BX behind them
readImage:
	sub	cx, si
	sub	dx, di
	inc	dx
	mov	imageRows, dx
	push	cx
	push	es
	push	bx
	call	pixelAddress		; ES:DI = the screen, BL = the first pixel's shift
	cld
	push	es
	pop	ds
	mov	si, di
	pop	di
	pop	es
	mov	cl, bl
	pop	bx
	mov	dx, bx			; DX = the bytes, less 1; BL = the last byte's part
	call	bitInByte
	mov	bl, cs:upToPixel[bx]
	shr	dx, 1
	shr	dx, 1
	shr	dx, 1
@@row:
	mov	ch, 4
@@plane:
	push	cx
	push	dx
	push	si
	call	readPlane
	call	readRow
	pop	si
	pop	dx
	pop	cx
	dec	ch
	jnz	@@plane
	add	si, cs:rowBytes
	dec	cs:imageRows
	jnz	@@row
	mov	bx, di
	push	cs
	pop	ds
	push	bx
	call	endWriting
	pop	bx
	ret

; one plane of a row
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

imageWidth	db	0			; less 1, its low byte
imageRule	db	0			; restoreBitmap's AL: copy, XOR, OR, AND, or
PUT_NOT		equ	4			; .. copy inverted

; put the image at ES:BX on the screen, from SI, DI to CX, DX, combined as AL says. Returns BX behind it
writeImage:
	mov	imageRule, al
	sub	dx, di
	inc	dx
	mov	imageRows, dx
	push	bx
	mov	bx, si
	mov	ax, cx
	sub	ax, bx
	mov	imageWidth, al
	shr	ax, 1			; the bytes
	shr	ax, 1
	shr	ax, 1
	inc	ax
	pop	bx
	push	ax
	push	si
	push	cx
	push	es
	push	bx
	call	pixelAddress
	cld
	pop	si
	pop	ds
	mov	cl, bl
	pop	bx
	call	bitInByte
	mov	ch, cs:upToPixel[bx]	; the last byte's part
	pop	bx
	call	bitInByte
	mov	bh, cs:fromPixel[bx]	; the first byte's part
	mov	bl, ch
	call	setImageRule
	pop	bp
	mov	dx, GC_INDEX
	mov	al, GC_BIT_MASK
	out	dx, al
@@row:
	mov	ch, 4
@@plane:
	push	bx
	push	cx
	push	bp
	push	di
	call	writePlane
	mov	dx, GC_DATA
	call	writeRow
	pop	di
	pop	bp
	pop	cx
	pop	bx
	dec	ch
	jnz	@@plane
	add	di, cs:rowBytes
	dec	cs:imageRows
	jnz	@@row
	mov	bx, si
	push	cs
	pop	ds
	push	bx
	call	endWriting
	pop	bx
	ret

; one plane of a row
writeRow:
	push	bx
	lodsb
	dec	bp
	xor	ah, ah			; the bits of two bytes in AX
	mov	ch, al
	mov	bl, bh
@@byte:
	shr	ax, cl
	and	bp, bp
	jz	@@last
	mov	ah, al
	mov	al, bl
	out	dx, al
	mov	al, ah
	cmp	cs:imageRule, PUT_NOT
	jne	@@put
	not	al
@@put:
	mov	ah, es:[di]		; the latches
	mov	es:[di], al
	mov	bl, 0FFh
	inc	di
	mov	ah, ch
	lodsb
	mov	ch, al
	dec	bp
	jmp	@@byte
@@last:
	mov	dh, 7
	mov	dl, cs:imageWidth	; does the last byte end before the image?
	and	dl, dh
	sub	dh, dl
	cmp	dh, cl
	pop	dx
	jge	@@end
	push	dx
	mov	dx, GC_DATA
	mov	ah, al
	mov	al, bl
	out	dx, al
	mov	al, ah
	cmp	cs:imageRule, PUT_NOT
	jne	@@putNext
	not	al
@@putNext:
	mov	ah, es:[di]
	mov	es:[di], al
	pop	dx
	inc	di
	mov	ah, ch
	xor	al, al
	shr	ax, cl
	mov	bl, 0FFh
@@end:
	and	bl, dl
	mov	dx, GC_DATA
	mov	ah, al
	mov	al, bl
	out	dx, al
	mov	al, ah
	cmp	cs:imageRule, PUT_NOT
	jne	@@putLast
	not	al
@@putLast:
	mov	ah, es:[di]
	mov	es:[di], al
	ret

; AL, BL = the bit of column BX in its byte
bitInByte:
	and	bx, 7
	mov	al, bl
	ret

; choose plane CH-1 for reading
readPlane:
	push	dx
	push	ax
	mov	dx, GC_INDEX
	mov	al, GC_READ_PLANE
	mov	ah, ch
	dec	ah
	out	dx, ax
	pop	ax
	pop	dx
	ret

imageFunctions	db	0, FN_XOR, FN_OR, FN_AND, 0	; for imageRule

; let the card combine the image with the screen as imageRule says
setImageRule:
	push	bx
	push	dx
	mov	dx, GC_INDEX
	mov	al, GC_FUNCTION
	mov	bl, cs:imageRule
	xor	bh, bh
	mov	ah, cs:imageFunctions[bx]
	out	dx, ax
	pop	dx
	pop	bx
	ret

planeMasks	db	1, 2, 4, 8

; choose plane CH-1 for writing
writePlane:
	push	bx
	mov	dx, SEQ_INDEX
	mov	al, SEQ_PLANES
	mov	bl, ch
	dec	bl
	xor	bh, bh
	mov	ah, cs:planeMasks[bx]
	out	dx, ax
	pop	bx
	ret

; set the pixel SI, DI to colour DL, after startWriting: with 40 bytes to a row (not used), and with 80
writePixel40:
	call	address40
	jmp	short writeBit

writePixel:
	call	address80
	jmp	short writeBit

; AL = the colour of the pixel SI, DI: with 40 bytes to a row (not used), and with 80
readPixel40:
	call	address40
	jmp	short readBit

readPixel:
	call	address80
	jmp	short readBit

writeBit:
	push	dx
	mov	dx, GC_DATA
	mov	al, ch
	out	dx, al
	mov	al, es:[di]		; the latches
	mov	es:[di], cl
	pop	dx
	ret

readBit:
	mov	cl, 7			; CL = the shift to bit 0
	sub	cl, bl
	mov	dx, GC_INDEX
	mov	al, GC_READ_PLANE
	mov	ah, 3			; from plane 3 down
	mov	ch, 1
	shl	ch, cl
	xor	bl, bl
@@plane:
	out	dx, ax
	mov	bh, es:[di]
	and	bh, ch
	shr	bh, cl
	shl	bl, 1			; BL = the colour
	or	bl, bh
	dec	ah
	jge	@@plane
	cmp	fourColors, 0
	je	@@end
	test	di, 1			; four colours: an odd address has planes 1 and 3
	jz	@@even
	shr	bl, 1
@@even:
	mov	al, bl			; planes 0 and 2 become bits 0 and 1
	and	bl, 1
	test	al, 4
	jz	@@end
	or	bl, 2
@@end:
	mov	al, bl
	ret

; one pixel to the left: SI, DI, CL and the bit mask
stepLeft:
	dec	si
	dec	cl
	jns	@@set
	mov	cl, 7
	dec	di
	cmp	fourColors, 0
	je	@@set
	call	carePlanes		; of an even address, or of an odd one
@@set:
	mov	al, cl
	xlatb
	mov	bx, dx
	mov	dx, GC_DATA
	out	dx, al
	mov	dx, bx
	mov	bx, offset pixelMasks
	ret

; Fills the area around the pixel SI, DI up to the colour DH. DL = the colour, or FFh for the pattern;
; BL = 0 (testOther). Returns AL with bit 7 set if the stack was too small.
;
; The stack below SP-80h, down to the start of its segment, holds stretches to look at: flags and pixel,
; address, column, row. Each is filled to both sides, then the rows above and below it are searched for
; free pixels. In the loops: SI = the column, DI = its byte, CL = the pixel of the byte, CH = flags,
; DH = the border, BX = pixelMasks for xlat. The card compares the pixels with the border by itself (read
; mode 1): a byte read from the screen has a 1 for each pixel of the border
flood:
	call	checkPattern
	mov	fillWith, dl
	mov	testOther, bl
	mov	otherPlanes, ax
	mov	otherPlanes+2, cx
	or	dl, dl
	js	@@border
	call	prepareColor
@@border:
	mov	savedSP, sp
	mov	stackFull, 0
	mov	bp, sp
	sub	bp, 80h			; for calls
	mov	al, dh
	call	planeColor
	mov	dh, al
	push	dx
	mov	ax, 0FFFFh		; the end
	dec	bp
	dec	bp
	mov	[bp], ax
	call	setLimits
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
	pop	dx
	call	startCompare
	and	al, es:[di]		; is the pixel the border's?
	jnz	@@end
	xor	ch, ch			; CH = 0: search downwards
	jmp	short @@fill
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
	call	endWriting
	mov	sp, savedSP
	mov	al, stackFull
	ror	al, 1			; bit 7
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
	push	bx
	mov	curRow, bx
	mov	al, ch
	push	ax			; its flags
	mov	bx, offset pixelMasks
	mov	al, cl
	xlatb
	call	setBitMask
	call	fillRight
	call	fillLeft
	pop	ax
	test	al, 2			; found from a stretch in the fill colour: only go on in that direction
	jz	@@fresh
	test	al, 4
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
	cmp	ax, curRow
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
	cmp	ax, curRow
	je	withinParent

notWithin:
	xor	al, al
	ret

searchUp:
	mov	ax, topRow
	cmp	curRow, ax
	jae	@@end
	inc	curRow
	sub	di, rowBytes
	call	preparePattern
	mov	ch, 4			; flags: upwards
	jmp	searchRow
@@end:
	ret

searchDown:
	call	restorePosition
	mov	ax, curRow
	cmp	ax, bottomRow
	je	@@end
	dec	curRow
	add	di, rowBytes
	call	preparePattern
	xor	ch, ch
	jmp	searchRow
@@end:
	ret

; from the pixel after SI to the left, up to the border; sets spanLeft and saves the position there
fillLeft:
	cmp	si, clipLeft
	je	@@stop
	call	stepLeft
@@pixel:
	mov	al, cl
	xlatb
	and	al, es:[di]
	jnz	@@stop			; the border
	mov	al, cl
	add	al, 8			; the pixel's colour
	xlatb
	mov	dl, al
	mov	es:[di], dl
	cmp	si, clipLeft
	je	@@stop
	call	stepLeft
	jmp	@@pixel
@@stop:
	inc	si			; one too far
	inc	cl
	cmp	cl, 8
	jne	@@back
	xor	cl, cl
	inc	di
	cmp	fourColors, 0
	je	@@back
	call	carePlanes
@@back:
	mov	al, cl
	xlatb
	mov	bx, dx
	mov	dx, GC_DATA
	out	dx, al
	mov	dx, bx
	mov	bx, offset pixelMasks
	mov	spanLeft, si
	jmp	savePosition

; from SI to the right, up to the border; sets spanRight and returns to SI
fillRight:
	call	savePosition
	call	preparePattern
@@pixel:
	mov	al, cl
	xlatb
	and	al, es:[di]
	jnz	@@stop
	mov	al, cl
	add	al, 8
	xlatb
	mov	dl, al
	mov	es:[di], dl
	cmp	si, clipRight
	jge	@@stop
	inc	si
	inc	cl
	cmp	cl, 8
	jne	@@moved
	xor	cl, cl
	inc	di
	cmp	fourColors, 0
	je	@@moved
	call	carePlanes
@@moved:
	mov	al, cl
	xlatb
	mov	bx, dx
	mov	dx, GC_DATA
	out	dx, al
	mov	dx, bx
	mov	bx, offset pixelMasks
	and	cl, cl			; a byte starts
	jnz	@@pixel
	call	wholeRight
	jmp	@@pixel
@@stop:
	dec	si
	mov	spanRight, si
	jmp	restorePosition

; fills whole bytes to the right that have no pixel of the border
wholeRight:
	cmp	byte ptr es:[di], 0
	je	@@free
	ret
@@free:
	cmp	fourColors, 0
	jne	wholeRightFour
	cld
	push	dx
	call	startBytes
	xor	cx, cx			; CX = how many
	mov	ax, endWhole
	push	di
@@count:
	cmp	byte ptr es:[di], 0
	jne	@@counted
	cmp	si, ax
	jae	@@counted
	add	si, 8
	inc	di
	inc	cx
	jmp	@@count
@@counted:
	pop	di
	jcxz	@@none
	call	fillBytes
@@none:
	cld
	xor	cl, cl

wholeRightEnd:
	pop	dx
	jmp	startCompare

; Sets write mode 0, for planes: still comparing when read, and all pixels of a byte
startBytes:
	push	dx
	mov	dx, GC_INDEX
	mov	al, GC_MODE
	out	dx, al
	inc	dx
	mov	al, READ_COMPARE
	cmp	fourColors, 0
	je	@@set
	add	al, ODD_EVEN
@@set:
	out	dx, al
	pop	dx
	mov	al, 0FFh
	jmp	setBitMask

; .. with four colours: byte by byte
wholeRightFour:
	push	dx
	call	startBytes
	mov	dx, GC_INDEX
	mov	al, GC_CARE
	out	dx, al
@@next:
	cmp	byte ptr es:[di], 0
	jne	wholeRightEnd
	cmp	si, endWhole
	jae	wholeRightEnd
	call	fillByte
	add	si, 8
	inc	di
	mov	al, 0Ah			; planes 1 and 3 at odd addresses
	test	di, 1
	jnz	@@care
	mov	al, 5			; .. 0 and 2 at even ones
@@care:
	mov	dx, GC_DATA
	out	dx, al
	jmp	@@next

; one byte of the row, plane by plane
fillByte:
	mov	dx, SEQ_INDEX
	mov	al, SEQ_PLANES
	out	dx, al
	inc	dx
	mov	al, 1
	out	dx, al
	mov	ax, word ptr rowPlanes
	mov	es:[di], al
	mov	al, 2
	out	dx, al
	mov	es:[di], ah
	mov	al, 4
	out	dx, al
	mov	ax, word ptr rowPlanes+2
	mov	es:[di], al
	mov	al, 8
	out	dx, al
	mov	es:[di], ah
	ret

; CX bytes
fillBytes:
	cld
	push	bp
	push	si
	mov	dx, SEQ_INDEX
	mov	al, SEQ_PLANES
	out	dx, al
	inc	dx
	mov	al, 1
	out	dx, al
	mov	ax, word ptr rowPlanes
	mov	si, di
	mov	bp, cx
	rep	stosb
	mov	cx, bp
	mov	di, si
	mov	al, 2
	out	dx, al
	mov	al, ah
	rep	stosb
	mov	al, 4
	out	dx, al
	mov	ax, word ptr rowPlanes+2
	mov	cx, bp
	mov	di, si
	rep	stosb
	mov	al, 8
	out	dx, al
	mov	cx, bp
	mov	di, si
	mov	al, ah
	rep	stosb
	pop	si
	pop	bp
	ret

; Looks through the row from SI to spanRight for pixels to fill, and puts the first of each run on the
; stack. CH = 4 for upwards; bit 0: in a run, bit 1: the fill colour was there. Bit 7 is never set
searchRow:
	mov	al, 0FFh
	call	setBitMask
	push	dx
	mov	dx, GC_INDEX
	mov	al, GC_COMPARE
	out	dx, al
	pop	dx
	and	ch, 4
	jmp	short @@pixel
@@next:
	cmp	si, spanRight
	jb	@@right
@@end:
	mov	al, cl
	xlatb
	jmp	setBitMask
@@right:
	inc	si
	inc	cl
	cmp	cl, 8
	jne	@@pixel
	xor	cl, cl
	inc	di
	cmp	fourColors, 0
	je	@@test
	call	carePlanesCompare
@@test:
	test	ch, 81h
	jz	@@pixel
	call	skipFree
@@pixel:
	mov	al, cl
	xlatb
	and	al, es:[di]
	jz	@@free
	and	ch, 6			; the border: the run ends
	jmp	@@next
@@free:
	test	ch, 1			; in a run already
	jnz	@@next
	xor	al, al
	cmp	rowShows, al		; the pattern is empty here
	je	@@filled
	cmp	testOther, al
	je	@@compare
	cmp	rowIsOther, al
	je	@@compare
@@filled:
	or	ch, 2
	mov	wasFilled, 0FFh
	jmp	short @@found
@@compare:
	test	ch, 80h
	jnz	@@next
	mov	al, cl
	xlatb				; AH = its bit, DL = its colour
	mov	ah, al
	mov	al, cl
	add	al, 8
	xlatb
	mov	dl, al
	mov	bx, dx
	mov	dx, GC_DATA
	out	dx, al
	and	ah, es:[di]
	lahf
	mov	al, bh			; .. and with the border again
	out	dx, al
	mov	dx, bx
	mov	bx, offset pixelMasks
	sahf
	jnz	@@again			; filled
@@found:
	or	ch, 1
	cmp	bp, 0Eh			; room for four words?
	jb	@@full
	mov	ax, curRow
	dec	bp
	dec	bp
	mov	[bp], ax
	dec	bp
	dec	bp
	mov	[bp], si
	dec	bp
	dec	bp
	mov	[bp], di
	dec	bp
	dec	bp
	mov	[bp], cx
@@again:
	jmp	@@next
@@full:
	mov	stackFull, 0FFh
	jmp	@@end

; in a run: goes over bytes without a pixel of the border
skipFree:
	cmp	byte ptr es:[di], 0
	jne	@@end
	push	dx
	mov	dx, GC_INDEX
	mov	al, GC_CARE
	out	dx, al
	inc	dx
	mov	bx, spanRight
	sub	bx, 8
@@next:
	cmp	byte ptr es:[di], 0
	jne	@@done
	cmp	si, bx
	jae	@@done
	add	si, 8
	inc	di
	cmp	fourColors, 0
	je	@@next
	mov	al, 0Ah			; planes 1 and 3 at odd addresses
	test	di, 1
	jnz	@@care
	mov	al, 5
@@care:
	out	dx, al
	jmp	@@next
@@done:
	mov	al, GC_COMPARE
	dec	dx
	out	dx, al
	pop	dx
	mov	bx, offset pixelMasks
@@end:
	ret

savePosition:
	mov	savedX, si
	mov	ax, curRow
	mov	savedRow, ax
	mov	savedAddress, di
	mov	savedPixel, cl
	ret

restorePosition:
	mov	si, savedX
	mov	ax, savedRow
	mov	curRow, ax
	mov	di, savedAddress
	mov	cl, savedPixel
	cmp	fourColors, 0
	je	@@end
	call	carePlanes
@@end:
	ret

; rowPlanes, pixelColors = what to fill the row with
preparePattern:
	mov	al, fillWith
	cmp	al, 0FFh
	je	@@pattern
	jmp	@@ready
@@pattern:
	push	cx
	push	dx
	mov	ax, lastY		; its row from the top, modulo the pattern's rows
	sub	ax, curRow
	xor	dx, dx
	mov	cx, patternSize
	inc	cx
	add	cx, 2
	shr	cx, 1
	shr	cx, 1
	div	cx
	shl	dx, 1
	shl	dx, 1
	mov	bx, offset patternPlanes
	add	bx, dx
	mov	cx, [bx]
	mov	dx, [bx+2]
	cmp	fourColors, 0FFh	; four colours: bit 0 of the colour is planes 0 and 1, bit 1 planes 2 and 3
	jne	@@set
	mov	dl, ch
	mov	ch, cl
	mov	dh, dl
@@set:
	mov	word ptr rowPlanes, cx
	mov	word ptr rowPlanes+2, dx
	xor	al, al
	cmp	cx, otherPlanes
	jne	@@other
	cmp	dx, otherPlanes+2
	jne	@@other
	mov	al, 0FFh
@@other:
	mov	rowIsOther, al
	mov	ax, dx
	or	ax, cx
	or	ah, al
	mov	rowShows, ah
	mov	bx, offset pixelColors
	mov	ah, 8
@@pixel:
	xor	al, al
	rcl	dh, 1
	rcl	al, 1
	rcl	dl, 1
	rcl	al, 1
	rcl	ch, 1
	rcl	al, 1
	rcl	cl, 1
	rcl	al, 1
	mov	[bx], al
	inc	bx
	dec	ah
	jnz	@@pixel
	pop	dx
	pop	cx
@@ready:
	mov	bx, offset pixelMasks
	cmp	fourColors, 0
	je	@@end
	call	carePlanes
@@end:
	ret

; .. with the colour fillWith: the same for all rows
prepareColor:
	push	dx
	push	di
	push	si
	mov	al, fillWith
	mov	rowShows, al
	call	planeColor
	mov	ah, al
	mov	bx, offset pixelColors
	mov	[bx], ax
	mov	[bx+2], ax
	mov	[bx+4], ax
	mov	[bx+6], ax
	mov	bx, offset rowPlanes
	mov	ah, 4
@@plane:
	shr	al, 1
	jnc	@@empty
	mov	byte ptr [bx], 0FFh
	jmp	short @@next
@@empty:
	mov	byte ptr [bx], 0
@@next:
	inc	bx
	dec	ah
	jnz	@@plane
	mov	bx, offset pixelMasks
	pop	si
	pop	di
	pop	dx
	ret

; the address of the pixel SI, DI: ES:DI, CL = the pixel of the byte
firstAddress:
	cmp	crtMode, BIOS_320
	je	@@narrow
	call	address80
	jmp	short @@end
@@narrow:
	call	address40
@@end:
	mov	cl, bl
	ret

; the last row of the mode, and the limits
setLimits:
	mov	lastY, MAX_480
	cmp	crtMode, BIOS_VGA
	jae	@@set
	mov	lastY, MAX_350
	cmp	crtMode, BIOS_MONO
	jae	@@set
	mov	lastY, MAX_200
@@set:
	mov	ax, clipLeft
	add	ax, 8
	mov	minWhole, ax
	mov	ax, clipRight
	sub	ax, 7
	mov	endWhole, ax
	mov	ax, lastY
	sub	ax, clipBottom
	mov	bottomRow, ax
	mov	ax, lastY
	sub	ax, clipTop
	mov	topRow, ax
	ret

; Sets write mode 2 and read mode 1, all planes, and DH as the colour to compare with. AL and the bit mask
; = the pixel CL's bit
startCompare:
	push	dx
	mov	dx, SEQ_INDEX
	mov	al, SEQ_PLANES
	out	dx, al
	inc	dx
	mov	al, 0Fh
	out	dx, al
	mov	dx, GC_INDEX
	mov	al, GC_MODE
	out	dx, al
	inc	dx
	mov	al, READ_COMPARE+WRITE_COLOR
	cmp	fourColors, 0
	je	@@set
	add	al, ODD_EVEN
@@set:
	out	dx, al
	pop	dx
	mov	al, dh
	push	dx
	push	ax
	mov	dx, GC_INDEX
	mov	al, GC_COMPARE
	out	dx, al
	inc	dx
	pop	ax
	out	dx, al
	cmp	fourColors, 0
	je	@@mask
	call	carePlanes
@@mask:
	pop	dx
	mov	al, cl
	mov	bx, offset pixelMasks
	xlatb

setBitMask:
	push	dx
	mov	ah, al
	mov	dx, GC_INDEX
	mov	al, GC_BIT_MASK
	out	dx, al
	inc	dx
	mov	al, ah
	out	dx, al
	pop	dx
	ret

; Four colours: compares only the planes that the address DI has. Leaves the graphics controller at
; GC_COMPARE, or at the bit mask
carePlanesCompare:
	mov	ah, GC_COMPARE
	jmp	short setCare

carePlanes:
	mov	ah, GC_BIT_MASK

setCare:
	push	dx
	mov	dx, GC_INDEX
	mov	al, GC_CARE
	out	dx, al
	mov	al, 0Ah
	test	di, 1
	jnz	@@set
	mov	al, 5
@@set:
	inc	dx
	out	dx, al
	mov	dx, GC_INDEX
	mov	al, ah
	out	dx, al
	pop	dx
	ret

; a pattern of zeros is taken for colour 0
checkPattern:
	cmp	dl, 0FFh
	jne	@@end
	push	bx
	push	cx
	push	ax
	mov	bx, offset patternPlanes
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

imageEnd	label	near
CODE	ends

	end
