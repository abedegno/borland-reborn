; EGALINE.ASM: the screen modes of the EGAVGA driver, its lines and bars.

	include	BGI.INC
	include	EGA.INC

	public	address40, address80, clipBottom, clipLeft, clipRight, clipTop, crtMode
	public	drawPage, endWriting, fourColors, fromPixel, lastY, line, pageSize
	public	patternBar, pixelAddress, planeColor, rowBytes, screen, selectPage
	public	start200, start350, start480, startColor, startMono, upToPixel

CODE	segment	para public 'CODE'
	assume	cs:CODE, ds:CODE, es:nothing, ss:nothing

	extrn	fillColor:byte, patternBits:byte, writeMode:byte

clipLeft	dw	0			; setClip's
clipTop		dw	0
clipRight	dw	639
clipBottom	dw	MAX_350
lastY		dw	0
drawPage	dw	0			; the page to draw in
pageSize	dw	0			; .. its size in paragraphs
rowBytes	dw	40
dotPattern	dw	0FFFFh			; the pattern of the line that is being drawn
fourColors	db	0			; FFh: only colours 0 to 3: monochrome, or 640 x 350 with 64K
screen		dw	0A000h			; the segment of the page to draw in
crtMode		db	BIOS_320		; the BIOS's number of the mode

; ES:DI = the byte of the pixel SI, DI, CH = its bit, BX = the bit's number from the left, CL = DL
pixelAddress:
	cmp	byte ptr cs:rowBytes, 40
	je	address40

; .. with 80 bytes to a row
address80:
	shl	di, 1

; .. with 40: DI*(4+1)*8
address40:
	mov	bx, di
	mov	cl, 2
	shl	di, cl
	add	di, bx
	inc	cl
	shl	di, cl
	mov	bx, si
	shr	si, cl
	add	di, si
	and	bx, 7
	mov	ch, cs:pixelBit[bx]
	mov	cl, dl
	mov	ax, cs:screen
	mov	es, ax
	ret

; the procedures for the modes. Nothing starts this one: 320 x 200, in pages of 8K
start320:
	mov	dx, MAX_200
	mov	al, BIOS_320
	mov	rowBytes, 40
	mov	di, 200h
	jmp	short selectMode

start200:
	mov	dx, MAX_200
	mov	al, BIOS_200
	mov	di, 400h
	jmp	short selectWide

start350:
	mov	dx, MAX_350
	mov	al, BIOS_350
	jmp	short selectPaged

startMono:
	mov	dx, MAX_350
	mov	al, BIOS_MONO
	jmp	short selectPaged

start480:
	mov	dx, MAX_480
	mov	al, BIOS_480
	mov	di, (MAX_480+1)*ROW_BYTES/16
	jmp	short selectWide

selectPaged:
	mov	di, 800h

selectWide:
	mov	rowBytes, ROW_BYTES

; starts the BIOS's mode AL. DX = the last row, DI = the size of a page. Clips to the whole screen
selectMode:
	mov	crtMode, al
	mov	cx, 639
	cmp	al, BIOS_320
	jne	@@width
	mov	cx, 319
@@width:
	mov	clipRight, cx
	mov	clipBottom, dx
	mov	lastY, dx
	mov	fourColors, 0
	cmp	al, BIOS_MONO
	je	@@four
	cmp	al, BIOS_350
	jne	@@set
	push	es
	mov	ax, BIOS_DATA
	mov	es, ax
	mov	bx, BIOS_EGA_INFO
	mov	al, es:[bx]
	pop	es
	and	al, 60h
	jnz	@@set			; more than 64K
@@four:
	mov	fourColors, 0FFh
@@set:
	mov	pageSize, di
	call	selectPage
	mov	al, crtMode
	xor	ah, ah
	int	10h
	ret

; screen = the segment of drawPage
selectPage:
	mov	ax, pageSize
	mul	drawPage
	add	ax, 0A000h
	mov	screen, ax
	ret

pairs		db	0, 3, 0Ch, 0Fh		; colours 0 to 3: planes 0 and 1 are one, 2 and 3 the other

; AL = colour AL as the planes have it
planeColor:
	cmp	cs:fourColors, 0
	je	@@end
	push	bx
	cmp	al, 4
	jb	@@known
	mov	al, 3			; at most 3
@@known:
	mov	bl, al
	xor	bh, bh
	mov	al, cs:pairs[bx]
	pop	bx
@@end:
	ret

; AL = colour AL for the planes; then sets the card for writing colours
startColor:
	call	planeColor

; Sets write mode 2, and leaves the graphics controller at the bit mask register: that goes to GC_DATA
startWriting:
	push	ax
	push	dx
	mov	dx, GC_INDEX
	mov	al, GC_MODE
	out	dx, al
	inc	dx
	mov	al, WRITE_COLOR
	out	dx, al
	dec	dx
	mov	al, GC_BIT_MASK
	out	dx, al
	pop	dx
	pop	ax
	ret

; sets the card back to what the BIOS expects
endWriting:
	push	dx
	mov	dx, GC_INDEX
	mov	al, GC_MODE
	xor	ah, ah
	cmp	cs:fourColors, 0
	je	@@set
	add	ah, ODD_EVEN
@@set:
	out	dx, ax
	mov	ax, GC_FUNCTION		; replace
	out	dx, ax
	mov	ax, 0FF00h+GC_BIT_MASK
	out	dx, ax
	mov	ax, 0F00h+SEQ_PLANES
	mov	dx, SEQ_INDEX
	out	dx, ax
	pop	dx
	ret

; XOR, if writeMode says so
setLineMode:
	cmp	cs:writeMode, 0
	je	@@end
	push	ax
	push	dx
	mov	dx, GC_INDEX
	mov	al, GC_FUNCTION
	mov	ah, FN_XOR
	out	dx, ax
	pop	dx
	pop	ax
@@end:
	ret

; a line from AX, BX to CX, DX in colour SI (low byte) with the pattern DI
line:
	xchg	si, ax
	call	planeColor
	xchg	si, ax
	push	si			; drawLine's arguments
	mov	dotPattern, di
	push	dx
	push	cx
	push	bx
	push	ax
	call	drawLine
	add	sp, 10
	ret

; drawLine's arguments
fromX		equ	<[bp+4]>
fromY		equ	<[bp+6]>
toX		equ	<[bp+8]>
toY		equ	<[bp+0Ah]>
colorArg	equ	<[bp+0Ch]>

; Bresenham's algorithm, one loop for each quarter of the directions. The card fills in the colour by
; itself (GC_SET_RESET), so that any byte can be written; AL or AH = the pixels, for the bit mask
drawLine:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, screen
	call	setLineMode
	mov	dx, GC_INDEX
	mov	al, GC_SET_RESET
	out	dx, al
	inc	dx
	mov	al, colorArg
	out	dx, al
	dec	dx
	mov	al, GC_ENABLE
	out	dx, al
	inc	dx
	mov	al, 0FFh		; all planes
	out	dx, al
	mov	si, toY			; SI = the height
	sub	si, fromY
	jns	@@down			; always downwards
	mov	ax, fromY
	xchg	toY, ax
	mov	fromY, ax
	mov	ax, fromX
	xchg	toX, ax
	mov	fromX, ax
	neg	si
@@down:
	mov	ax, fromY		; DI = fromY*(16+64)
	shl	ax, 1
	shl	ax, 1
	shl	ax, 1
	shl	ax, 1
	mov	di, ax
	shl	ax, 1
	shl	ax, 1
	add	di, ax
	mov	dx, fromX
	mov	cl, dl			; the bit
	and	cl, 7
	shr	dx, 1			; the byte
	shr	dx, 1
	shr	dx, 1
	add	di, dx
	mov	dx, GC_INDEX
	mov	al, GC_BIT_MASK
	out	dx, al
	inc	dx
	mov	al, 80h
	shr	al, cl
	mov	bx, toX			; BX = the width
	sub	bx, fromX
	js	@@left
	cmp	bx, si
	jb	@@steepRight
	mov	cx, bx			; flat, to the right: a pixel for each column
	inc	cx
	shl	si, 1
	mov	bp, si
	sub	bp, bx			; BP decides when to go down
	shl	bx, 1
	sub	si, bx
	add	bx, si
	mov	ah, al			; AH = the pixel's bit,
	sub	al, al			; AL = the pixels of this byte
@@right:
	ror	cs:dotPattern, 1
	jnc	@@rightMove
	or	al, ah
@@rightMove:
	and	bp, bp
	jns	@@rightDown
	add	bp, bx
	jmp	short @@rightSame
@@rightDown:
	out	dx, al
	xchg	[di], al		; the latches, and all of AL's pixels
	sub	al, al
	add	di, ROW_BYTES
	add	bp, si
	ror	ah, 1
	adc	di, 0
	jmp	short @@rightNext
@@rightSame:
	ror	ah, 1			; the same row: write when the byte is full
	jnc	@@rightNext
	out	dx, al
	xchg	[di], al
	inc	di
	sub	al, al
@@rightNext:
	loop	@@right
	out	dx, al
	xchg	[di], al
	jmp	@@end
@@steepRight:
	mov	cx, si			; steep: a pixel for each row
	inc	cx
	shl	bx, 1
	mov	bp, bx
	sub	bp, si
	shl	si, 1
	sub	bx, si
	add	si, bx
	out	dx, al
@@downRight:
	ror	cs:dotPattern, 1
	jnc	@@downMove
	xchg	[di], ah
@@downMove:
	and	bp, bp
	jns	@@columnRight
	add	bp, si
	jmp	short @@downNext
@@columnRight:
	ror	al, 1
	adc	di, 0
	out	dx, al
	add	bp, bx
@@downNext:
	add	di, ROW_BYTES
	loop	@@downRight
	jmp	short @@end
@@left:
	neg	bx			; the same to the left
	cmp	bx, si
	jb	@@steepLeft
	mov	cx, bx
	inc	cx
	shl	si, 1
	mov	bp, si
	sub	bp, bx
	shl	bx, 1
	sub	si, bx
	add	bx, si
	mov	ah, al
	sub	al, al
@@leftward:
	ror	cs:dotPattern, 1
	jnc	@@leftMove
	or	al, ah
@@leftMove:
	and	bp, bp
	jns	@@leftDown
	add	bp, bx
	jmp	short @@leftSame
@@leftDown:
	out	dx, al
	xchg	[di], al
	sub	al, al
	add	di, ROW_BYTES
	add	bp, si
	rol	ah, 1
	sbb	di, 0
	jmp	short @@leftNext
@@leftSame:
	rol	ah, 1
	jnc	@@leftNext
	out	dx, al
	xchg	[di], al
	dec	di
	sub	al, al
@@leftNext:
	loop	@@leftward
	out	dx, al
	xchg	[di], al
	jmp	short @@end
@@steepLeft:
	mov	cx, si
	inc	cx
	shl	bx, 1
	mov	bp, bx
	sub	bp, si
	shl	si, 1
	sub	bx, si
	add	si, bx
	out	dx, al
@@downLeft:
	ror	cs:dotPattern, 1
	jnc	@@downLeftMove
	xchg	[di], ah
@@downLeftMove:
	and	bp, bp
	jns	@@columnLeft
	add	bp, si
	jmp	short @@downLeftNext
@@columnLeft:
	rol	al, 1
	sbb	di, 0
	out	dx, al
	add	bp, bx
@@downLeftNext:
	add	di, ROW_BYTES
	loop	@@downLeft
@@end:
	pop	ds
	call	endWriting		; leaves GC_BIT_MASK chosen, DX = GC_DATA
	mov	al, 0FFh
	out	dx, al
	dec	dx
	mov	al, GC_ENABLE
	out	dx, al
	inc	dx
	sub	al, al
	out	dx, al
	pop	bp
	ret

barRows		dw	0			; rows that are left
		db	0, 3			; not used

; 12h: fill AX, BX to CX, DX with the pattern
patternBar:
	push	ds
	cmp	ax, cx
	jb	@@columns
	xchg	cx, ax
@@columns:
	cmp	bx, dx
	jb	@@rows
	xchg	bx, dx
@@rows:
	mov	si, ax
	mov	di, bx
	mov	al, 3			; not used
	and	bx, 7
	add	bx, offset patternBits	; the pattern's row
	sub	dx, di
	inc	dx
	mov	barRows, dx
	push	bx
	mov	bx, si
	mov	ax, cx
	push	cx
	mov	cl, 3			; the bytes, less 1
	shr	ax, cl
	shr	bx, cl
	pop	cx
	sub	ax, bx
	pop	bx
	push	ax
	push	si
	push	cx
	push	bx
	call	pixelAddress
	cld
	pop	si			; the pattern's row
	mov	cl, bl
	pop	bx			; the last column: CH = its byte's part
	and	bx, 7
	mov	al, bl
	mov	ch, upToPixel[bx]
	pop	bx			; the first one: BH = its byte's part
	and	bx, 7
	mov	al, bl
	mov	bh, fromPixel[bx]
	mov	bl, ch
	call	startWriting
	pop	bp			; the bytes, less 1
	mov	al, fillColor
	call	planeColor
	mov	ah, al
@@row:
	push	bx
	push	di
	lodsb
	call	barRow
	pop	di
	pop	bx
	cmp	si, offset patternBits+8
	jb	@@next
	mov	si, offset patternBits
@@next:
	add	di, rowBytes
	dec	barRows
	jnz	@@row
	pop	ds
	jmp	endWriting

; one row: AL = the pattern, AH = the colour, BH, BL = the parts of the first and last byte,
; BP = the bytes, less 1. The rest of the pattern is drawn in black
barRow:
	mov	cx, bp
	mov	dx, GC_DATA
	push	bx
	mov	bl, bh
	mov	bh, al
	jcxz	@@last
	call	barPart
	mov	bl, 0FFh
	dec	cx
	jcxz	@@last
	call	barBytes
@@last:
	pop	cx
	and	bl, cl

; the pixels BL of one byte
barPart:
	mov	al, bh
	and	al, bl
	out	dx, al
	mov	al, ah
	xchg	es:[di], al		; the latches, and the colour
	mov	al, bh
	not	al
	and	al, bl
	out	dx, al
	xor	al, al
	xchg	es:[di], al
	inc	di
	ret

; CX whole bytes
barBytes:
	mov	al, 0FFh
	out	dx, al
	cmp	bh, al
	jne	@@pattern
	mov	al, ah
	rep	stosb
	ret
@@pattern:
	push	cx			; first black, then the pattern's pixels
	push	di
	xor	al, al
	rep	stosb
	pop	di
	pop	cx
	mov	al, bh
	out	dx, al
@@next:
	mov	al, ah
	xchg	es:[di], al
	inc	di
	loop	@@next
	ret

fromPixel	db	0FFh, 7Fh, 3Fh, 1Fh, 0Fh, 7, 3, 1	; the bits from this pixel to the end of its byte
upToPixel	db	80h, 0C0h, 0E0h, 0F0h, 0F8h, 0FCh, 0FEh, 0FFh	; .. from the start to it
pixelBit	db	80h, 40h, 20h, 10h, 8, 4, 2, 1
CODE	ends

	end
