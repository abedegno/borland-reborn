; IBM8514.ASM: the device functions of the 8514/A driver: everything but the shape of ellipses and characters.
;
; The driver does not touch the adapter. It calls IBM's adapter interface, a resident program, for lines,
; rectangles, areas and blocks of pixels (IBM8514.INC).

	include	BGI.INC
	include	IBM8514.INC

MAX_POINTS	equ	400
ELLIPSE_ARGS	equ	10*2		; the bytes of ellipse's arguments

	public	callAI, clipBottom, clipRight, moveTo, points

CODE	segment	para public 'CODE'
	assume	cs:CODE, ds:CODE, es:nothing, ss:nothing

	extrn	cosine:near, drawChar:near, ellipse:near, fillPatterns:byte
	extrn	setCharSize:near, sine:near, userPattern:byte

	DriverEntry

functions	dw	offset install		; 00h
		dw	offset init		; 02h
		dw	offset clear		; 04h
		dw	offset post		; 06h
		dw	offset moveTo		; 08h
		dw	offset drawTo		; 0Ah
		dw	offset vector		; 0Ch
		dw	offset polygon		; 0Eh
		dw	offset emulate		; 10h: bar3d
		dw	offset patternBar	; 12h
		dw	offset emulate		; 14h: arc
		dw	offset pieSlice		; 16h
		dw	offset emulate		; 18h: filled ellipse
		dw	offset palette		; 1Ah
		dw	offset allPalette	; 1Ch
		dw	offset setColor		; 1Eh
		dw	offset fillStyle	; 20h
		dw	offset lineStyle	; 22h
		dw	offset textStyle	; 24h
		dw	offset outText		; 26h
		dw	offset textSize		; 28h
		dw	offset emulate		; 2Ah: text justification
		dw	offset unsupported	; 2Ch: flood fill
		dw	offset getPixel		; 2Eh
		dw	offset putPixel		; 30h
		dw	offset bitmapUtil	; 32h
		dw	offset saveBitmap	; 34h
		dw	offset restoreBitmap	; 36h
		dw	offset setClip		; 38h
		dw	offset colorQuery	; 3Ah
		dw	16 dup (offset unsupported)

; 38h: clip to AX, BX to CX, DX. Only drawChar looks at it, and only at the right and lower side
setClip:
	mov	clipLeft, ax
	mov	clipTop, bx
	mov	clipRight, cx
	mov	clipBottom, dx
	ret

; BITMAPUTIL's table: far functions that the library calls for itself, with any DS
bitmapFunctions	dw	offset bmuNothing	; to graphics
		dw	offset bmuNothing	; to text mode
		dw	offset bmuPutPixel
		dw	offset bmuGetPixel
		dw	offset bmuPixelSize
		dw	offset bmuNothing	; the page to draw in
		dw	offset bmuNothing	; the page to show
		dw	offset bmuWriteMode

; 32h: ES:BX = the table of the functions for bitmaps
bitmapUtil:
	push	cs
	pop	es
	mov	bx, offset bitmapFunctions
	ret

; AX = the bits to a pixel
bmuPixelSize:
	mov	ax, 8

bmuNothing:
	retf

bmuGetPixel:
	call	getPixel
	retf

bmuPutPixel:
	call	putPixel
	retf

; AL = 0: lines replace what is there, 1: they are XORed
bmuWriteMode:
	and	al, 1
	mov	cs:writeMode, al
	retf

; 30h: set the pixel AX, BX to colour DL: a line of one pixel
putPixel:
	push	ds
	push	cs
	pop	ds
	push	ax
	push	bx
	mov	al, dl
	call	useColor
	pop	bx
	pop	ax
	mov	cx, ax
	mov	dx, bx
	call	lineOnly
	call	useLineColor
	pop	ds
	ret

pixelBlock	dw	12, 8, 1, 1		; HBBR: 8 bits to a pixel, one by one of them,
		db	0, 0
pixelX		dw	0			; .. from here
pixelY		dw	0
pixelMemory	dw	6			; HBBCHN: to colorByte, which is one byte long
		dw	offset colorByte
pixelSegment	dw	0
		dw	1

; 2Eh: DX = the colour of the pixel AX, BX
getPixel:
	push	ds
	push	cs
	pop	ds
	mov	pixelX, ax
	mov	pixelY, bx
	mov	al, HBBR
	mov	bx, offset pixelBlock
	call	callAI
	mov	pixelSegment, cs
	mov	al, HBBCHN
	mov	bx, offset pixelMemory
	call	callAI
	mov	dl, colorByte
	xor	dh, dh
	pop	ds
	ret

readBlock	dw	12, 8			; HBBR: 8 bits to a pixel
readWidth	dw	0
readHeight	dw	0
		dw	0
readX		dw	0
readY		dw	0
imageMemory	dw	6			; HBBCHN
imageOffset	dw	0
imageSegment	dw	0
imageLength	dw	0
writeBlock	dw	10, 8			; HBBW: 8 bits to a pixel
writeWidth	dw	0
writeHeight	dw	0
writeX		dw	0
writeY		dw	0

; 34h: read the image at CX, DX into ES:BX, which starts with its width and height, less 1.
; It asks for these, 40 x 30 for an image of 41 x 31. bug, if the adapter interface takes them as counts: the
; last column and row are left out. The definition of the interface was not at hand
saveBitmap:
	mov	readX, cx
	mov	readY, dx
	mov	ax, es:[bx]
	mov	readWidth, ax
	inc	bx
	inc	bx
	mov	cx, es:[bx]
	mov	readHeight, cx
	mul	cx
	mov	imageLength, ax
	inc	bx
	inc	bx
	mov	imageOffset, bx
	mov	imageSegment, es
	mov	al, HBBR
	mov	bx, offset readBlock
	call	callAI
	mov	al, HBBCHN
	mov	bx, offset imageMemory
	call	callAI
	ret

putMixes	db	MIX_COPY, MIX_XOR, MIX_OR, MIX_AND, MIX_NOT	; by restoreBitmap's AL

; 36h: put the image ES:BX at CX, DX, combined as AL says
restoreBitmap:
	push	ax
	mov	writeX, cx
	mov	writeY, dx
	mov	ax, es:[bx]
	mov	writeWidth, ax
	inc	bx
	inc	bx
	mov	cx, es:[bx]
	mov	writeHeight, cx
	mul	cx
	mov	imageLength, ax
	inc	bx
	inc	bx
	mov	imageOffset, bx
	mov	imageSegment, es
	pop	bx
	and	bx, 7
	mov	al, putMixes[bx]
	mov	ah, al
	call	setMix
	mov	al, HBBW
	mov	bx, offset writeBlock
	call	callAI
	mov	al, HBBCHN
	mov	bx, offset imageMemory
	call	callAI
	ret

colorBlock	dw	10, 0			; HLDPAL:
colorNumber	dw	0			; from this colour on
		dw	1			; so many
		dw	offset colorEntry
colorSegment	dw	0
colorEntry	db	0, 0, 0, 0		; red, blue, green

; 1Ah: AH = 80h: colour number AL becomes red BL, green CL, blue DL; AH = C0h: the background becomes BL.
; AH = 0, the colour number of setpalette, does nothing
palette:
	and	ah, ah
	jns	@@end
	test	ah, 40h
	jz	@@rgb
	mov	background, bl
	jmp	setBackground
@@rgb:
	xor	ah, ah
	mov	colorNumber, ax
	push	cs
	pop	es
	mov	di, offset colorEntry
	mov	al, bl
	stosb
	mov	al, dl
	stosb
	mov	al, cl
	stosb
	mov	colorSegment, cs
	mov	al, HLDPAL
	mov	bx, offset colorBlock
	call	callAI
@@end:
	ret
	ret				; nothing jumps here

; 20h: AL = the pattern, or FFh for the one at ES:BX, 8 bytes
fillStyle:
	cmp	al, 0FFh
	jne	@@set
	mov	cx, 8
	mov	di, offset userPattern
@@copy:
	mov	al, es:[bx]
	mov	[di], al
	inc	di
	inc	bx
	loop	@@copy
	mov	ax, USER_FILL*101h
@@set:
	jmp	setPattern

; 28h: BX, CX = the size of the CX characters at ES:BX
textSize:
	mov	ax, cx
	mul	charWidth
	mov	bx, ax
	mov	cx, charHeight
	ret

; 1Ch: does nothing
allPalette:
	ret

screenMode	db	0			; 0: 640 x 480, 1: 1024 x 768
lineColor	db	0			; these two are set as a word
fillColor	db	0
writeMode	db	0			; 1: XOR lines
background	db	0
curX		dw	0
curY		dw	0
charWidth	dw	8			; of a character as it is drawn
charHeight	dw	8
textFont	db	0
textUp		db	0			; 1: written upwards
radiusX		dw	0			; the pie slice's
radiusY		dw	0
arcStartX	dw	0			; the ends of its arc, from the centre
arcStartY	dw	0
arcEndX		dw	0
arcEndY		dw	0
statusTable	dw	0			; the mode's
clipLeft	dw	0
clipTop		dw	0
clipRight	dw	639
clipBottom	dw	479
modes		dw	2			; how many
statusTables	dw	offset status640, offset status1024
modeNames	db	20, '640 x 480  8514/A AI', 0
MODE_NAME	equ	$-modeNames
		db	20, '1024 x 768 8514/A AI', 0
status640	driverStatus	<0, 0, 639, 479, 639, 479, , , 10000>
		db	90h, 90h
status1024	driverStatus	<0, 0, 1023, 767, 1023, 767, , , 10000>
		db	90h, 90h

; the adapter interface
aiTable		dw	0, 0			; far pointer to its procedures; segment 0: there is none
aiBlock		dw	0			; a parameter block: its length,
aiData		dw	4 dup (0)		; .. and the data
dashCount	dw	0			; .. in which this is a line type of the program's own
dashes		db	54 dup (0)

; calls procedure AL of the adapter interface with the block at BX
callAI:
	mov	cx, 0FFFFh

; .. with the CX bytes in aiData; CX = FFFFh: with the block at BX
callAIBlock:
	cmp	aiTable+2, 0
	je	@@end
	push	bp
	mov	bp, sp
	push	di
	push	si
	push	cs
	mov	aiBlock, cx
	inc	cx			; BX is the block?
	jz	@@call
	mov	bx, offset aiBlock
@@call:
	push	bx
	xor	ah, ah
	shl	ax, 1
	shl	ax, 1
	mov	si, ax
	les	bx, dword ptr aiTable
	call	dword ptr es:[bx+si]
	stc
	cld
	pop	si
	pop	di
	pop	bp
@@end:
	ret

; gets the address of the interface's procedures. CF = 1 if it is there
findAI:
	push	bp
	mov	bp, sp
	push	di
	push	si
	mov	aiTable+2, 0
	mov	ax, 3500h+AI_INTERRUPT
	int	21h
	mov	ax, es
	or	ax, bx
	jz	@@end
	mov	ax, AI_GET_TABLE
	int	AI_INTERRUPT
	cmc
	jnc	@@end
	mov	aiTable, dx
	mov	aiTable+2, cx
	stc
@@end:
	cld
	pop	si
	pop	di
	pop	bp
	ret

deviceTable	dw	0, 0			; far pointer to the library's table; not used

; 02h: start the mode; ES:BX = the library's table, which begins with the background colour
init:
	mov	al, es:[bx]
	mov	background, al
	mov	byte ptr usedColor, 0FFh ; no colour has been set
	mov	deviceTable, bx
	mov	deviceTable+2, es
	xor	al, al			; HOPEN: no flags, mode 1 or 2
	mov	ah, screenMode
	inc	ah
	mov	aiData, ax
	mov	al, HOPEN
	mov	cx, 3
	call	callAIBlock
	mov	ax, offset stateMemory+15 ; the first paragraph in it
	mov	cl, 4
	shr	ax, cl
	mov	bx, cs
	add	ax, bx
	mov	aiData, ax
	mov	al, HINIT
	mov	cx, 2
	call	callAIBlock
	call	setBackground
	call	copyMix
	mov	ah, 8			; HSGQ: 800h
	xor	al, al
	mov	aiData, ax
	mov	al, HSGQ
	mov	cx, 2
	call	callAIBlock
	ret

; 00h: AL = 0: choose the mode CL (CH = the highest one to offer), ES:BX = its status table.
; AL = 1: CX = the number of modes. AL = 2: ES:BX = the name of mode CL, with its length
install:
	cmp	al, 1
	jne	@@tables
	mov	cx, 2
	ret
@@tables:
	cmp	al, 2
	jne	@@choose
	mov	al, MODE_NAME
	mul	cl
	mov	bl, al
	xor	bh, bh
	add	bx, offset modeNames
	push	cs
	pop	es
	ret
@@choose:
	mov	al, ch
	xor	ah, ah
	inc	ax
	mov	modes, ax
	and	cl, 1
	mov	screenMode, cl
	call	findAI			; bug: that there is none is not reported: dsError stays 0
	push	cs
	pop	es
	mov	bl, screenMode
	shl	bl, 1
	xor	bh, bh
	mov	bx, statusTables[bx]
	mov	statusTable, bx
	mov	ax, [bx].dsMaxX
	mov	clipRight, ax
	mov	ax, [bx].dsMaxY
	mov	clipBottom, ax
	mov	writeMode, 0
	ret

; colour 0 becomes the one that has the number in `background` in the first palette
setBackground:
	mov	ax, cs
	mov	paletteSegment, ax
	xor	ax, ax
	mov	bx, offset paletteData
	mov	[bx], ax		; black, for background 0
	mov	[bx+2], ax
	mov	al, background
	and	ax, 0Fh
	shl	ax, 1			; four bytes for each
	shl	ax, 1
	mov	si, ax
	add	si, bx
	mov	ax, [si]
	mov	[bx], ax
	mov	ax, [si+2]
	mov	[bx+2], ax
	mov	al, HLDPAL
	mov	bx, offset paletteBlock
	call	callAI
	ret

paletteBlock	dw	10, 0			; HLDPAL:
		dw	0			; from colour 0 on
		dw	16
		dw	offset paletteData
paletteSegment	dw	0
; red, blue, green: the EGA's colours
paletteData	db	0, 0, 0, 0, 0, 0FCh, 0, 0, 24h, 24h, 0FCh, 0, 0, 0FCh, 0FCh, 0
		db	0FCh, 14h, 14h, 0, 0B0h, 0FCh, 0, 0, 70h, 0, 48h, 0, 0C4h, 0C4h, 0C4h, 0
		db	34h, 34h, 34h, 0, 0, 70h, 0, 0, 0, 0, 70h, 0, 0, 70h, 70h, 0
		db	70h, 0, 0, 0, 70h, 70h, 0, 0, 0FCh, 24h, 0FCh, 0, 0FCh, 0FCh, 0FCh, 0
		db	8 dup (0)

; new pixels replace the old ones
copyMix:
	mov	ax, MIX_COPY*101h

; the mix AX. Keeps BX, CX and ES
setMix:
	push	es
	push	bx
	push	cx
	mov	aiData, ax
	mov	al, HSMX
	mov	cx, 2
	call	callAIBlock
	pop	cx
	pop	bx
	pop	es
	ret

; 04h: clear the screen
clear:
	mov	al, HEGS
	mov	cx, 0
	call	callAIBlock
	ret

; 1Eh: AL = the colour of lines, AH = to fill with
setColor:
	mov	word ptr lineColor, ax

useLineColor:
	mov	al, lineColor

; the adapter's colour becomes AL. Keeps AX
useColor:
	cmp	al, byte ptr usedColor
	je	@@end
	mov	byte ptr usedColor, al
	push	ax
	mov	al, HSCOL
	mov	bx, offset useBlock
	call	callAI
	pop	ax
@@end:
	ret

useFillColor:
	mov	al, fillColor
	jmp	useColor

useBlock	dw	4			; HSCOL: the colour, a double word
usedColor	dw	0
		dw	255			; not used: with 4 bytes it is outside the block

; the current point, again
moveToHere:
	mov	ax, curX
	mov	bx, curY

; 08h: to AX, BX
moveTo:
	call	recordPoint
	mov	curX, ax
	mov	curY, bx
	ret

; 0Ah: a line to AX, BX
drawTo:
	call	recordPoint
	push	cx
	push	dx
	mov	cx, ax
	mov	dx, bx
	xchg	curX, ax
	xchg	curY, bx
	call	vector
	pop	dx
	pop	cx
	ret

; not used
moveToSIDI:
	mov	ax, si
	mov	bx, di
	jmp	moveTo

; 0Ch: a line from AX, BX to CX, DX
vector:
	cmp	writeMode, 1
	jne	@@line
	mov	ax, MIX_XOR*101h
	call	setMix
@@line:
	call	recordPoint

; .. without the write mode, and never taken for a polygon
lineOnly:
	mov	di, offset aiData
	mov	[di], ax
	mov	[di+2], bx
	mov	[di+4], cx
	mov	[di+6], dx
	mov	al, HLINE
	mov	cx, AI_LINE
	call	callAIBlock
	cmp	writeMode, 1
	jne	@@end
	call	copyMix
@@end:
	ret

recording	db	0			; not 0: points go to the list

; 0Eh: AL = 0: from now on points are recorded, not drawn; 2: fill the polygon, then draw it; 3: fill it;
; 6 and more: fill the one at ES:BX, which ends with a y of 80xxh; the others: stop recording
polygon:
	cmp	al, 2
	je	outlinePolygon
	cmp	al, 3
	je	fillPoints
	cmp	al, 6
	jae	fillGiven
	and	al, al
	jnz	stopRecording
	call	useFillColor
	mov	recording, 1
	mov	pointBytes, 0
	ret

fillPoints:
	mov	ax, pointBytes
	cmp	ax, 3*4			; three points at least
	jb	@@skip
	mov	byte ptr aiData, 0
	mov	al, HBAR
	mov	cx, 0
	call	callAIBlock
	mov	al, HLINE
	mov	bx, offset pointBytes
	call	callAI
	mov	byte ptr aiData, 0	; no flags
	mov	al, HEAR
	mov	cx, 1
	call	callAIBlock
@@skip:
	call	useLineColor

stopRecording:
	mov	recording, 0
	ret

outlinePolygon:
	call	fillPoints
	mov	ax, pointBytes
	cmp	ax, 2*4			; two points
	jb	@@end
	mov	al, HLINE
	mov	bx, offset pointBytes
	call	callAI
@@end:
	ret

; puts AX, BX in the list if points are recorded, and then returns to the caller's caller
recordPoint:
	cmp	recording, 0
	je	@@end
	mov	di, pointBytes
	cmp	di, 4*(MAX_POINTS-1)
	jae	@@drop			; full: the point is dropped
	add	di, offset points
	mov	[di], ax
	mov	[di+2], bx
	add	pointBytes, 4
@@drop:
	pop	di
@@end:
	ret

fillGiven:
	call	polygonBytes
	cmp	ax, 4*100		; 100 points and more: too much for the adapter
	jb	@@fill
	jmp	emulate
@@fill:
	dec	bx			; the length goes in front of the points: into the word before ES:BX
	dec	bx
	mov	es:[bx], ax
	push	es
	push	bx
	call	useFillColor
	mov	byte ptr aiData, 0
	mov	al, HBAR
	mov	cx, 0
	call	callAIBlock
	pop	bx
	pop	es
	mov	al, HLINE
	push	bp			; callAI's work, but with the block in ES. bug: it does not look whether there is
					; an interface, and calls the address in interrupt 0's vector
	mov	bp, sp
	push	di
	push	si
	push	es
	push	bx
	xor	ah, ah
	shl	ax, 1
	shl	ax, 1
	mov	si, ax
	les	bx, dword ptr aiTable
	call	dword ptr es:[bx+si]
	stc
	cld
	pop	si
	pop	di
	pop	bp
	mov	byte ptr aiData, 0
	mov	al, HEAR
	mov	cx, 1
	call	callAIBlock
	call	useLineColor
	ret

; AX = the bytes of the points at ES:BX, before the end
polygonBytes:
	push	bx
	xor	cx, cx
@@next:
	inc	cx
	inc	bx
	inc	bx
	mov	ax, es:[bx]
	inc	bx
	inc	bx
	cmp	ah, 80h
	jne	@@next
	mov	ax, cx
	shl	ax, 1
	shl	ax, 1
	pop	bx
	ret

fillPattern	dw	0			; the pattern's number is only stored

; gives the adapter pattern AL: 0 empty, 1 solid
setPattern:
	mov	fillPattern, ax
	push	cs
	pop	es
	cld
	cmp	al, LINE_FILL
	jb	@@plain
	sub	al, LINE_FILL
	xor	ah, ah
	mov	cl, 3
	shl	ax, cl
	mov	si, offset fillPatterns
	add	si, ax
	mov	di, offset patternBits
	mov	cx, 4
	rep	movsw
	jmp	short @@send
@@plain:
	cmp	al, 1
	mov	al, 0FFh
	jz	@@fill
	xor	al, al
@@fill:
	mov	di, offset patternBits
	mov	cx, 8
	rep	stosb
@@send:
	mov	ax, cs
	mov	patternSegment, ax
	mov	al, HSPATT
	mov	bx, offset patternBlock
	call	callAI
	ret

patternBlock	dw	14			; HSPATT:
		db	8, 8			; 8 x 8 pixels
		dw	0
		dw	8			; bytes
		dw	offset patternBits
patternSegment	dw	0
		dw	0, 0
patternSize	dw	32			; not used
patternBits	db	8 dup (0)

; 26h: write the CX characters at ES:BX, and move on
outText:
	mov	ax, MIX_LEAVE*100h+MIX_COPY
	call	setMix
	cmp	textUp, 1
	jne	@@next
	add	bx, cx
	dec	bx
@@next:
	mov	al, es:[bx]
	and	al, 7Fh
	jz	@@end			; it ends at a zero, too. Characters from 80h on lose bit 7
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
	jmp	copyMix

; 06h: leave graphics
post:
	mov	byte ptr aiData, 0
	mov	al, HCLOSE
	mov	cx, 1
	call	callAIBlock
	ret

; 24h: AL = the font, AH = 1 for upwards, or 80h for no change; BX, CX = the size of characters,
; doubled with 1024 x 768. Returns BX, CX = the size
textStyle:
	and	ah, ah
	js	@@end
	mov	textFont, al
	mov	textUp, ah
	cmp	screenMode, 0
	je	@@size
	shl	bx, 1
	shl	cx, 1
@@size:
	mov	charWidth, bx
	mov	charHeight, cx
	push	bx
	push	cx
	mov	al, lineColor
	shr	bl, 1
	shr	bl, 1
	shr	bl, 1
	shr	cl, 1
	shr	cl, 1
	shr	cl, 1
	call	setCharSize
	pop	cx
	pop	bx
@@end:
	ret

defaultPalette	db	17			; its size; all colours are 0
		db	17 dup (0)

; 3Ah: AL = 0: BX = the size of the palette, CX = the highest colour. AL = 1: ES:BX = the usual palette
colorQuery:
	cmp	al, 1
	je	@@palette
	mov	bx, 256
	mov	cx, 15
	ret
@@palette:
	push	cs
	pop	es
	mov	bx, offset defaultPalette
	ret

; 12h: fill AX, BX to CX, DX with the pattern
patternBar:
	push	ax
	push	bx
	push	cx
	push	dx
	call	useFillColor
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	call	order
	call	fillRectangle
	jmp	useLineColor

; AX, BX becomes the upper left corner, CX, DX the lower right one
order:
	cmp	ax, cx
	jb	@@rows
	xchg	cx, ax
@@rows:
	cmp	bx, dx
	jb	ordered
	xchg	bx, dx

ordered:
	ret

; not used: the rectangle without its border
fillInside:
	call	order
	inc	ax
	dec	cx
	cmp	ax, cx
	ja	ordered
	inc	bx
	dec	dx
	cmp	bx, dx
	ja	ordered

fillRectangle:
	mov	di, offset aiData
	mov	[di], ax
	mov	[di+2], bx
	sub	cx, ax
	inc	cx
	mov	[di+4], cx
	sub	dx, bx
	inc	dx
	mov	[di+6], dx
	mov	al, HRECT
	mov	cx, 8
	call	callAIBlock
	stc
	ret

sliceAngle	dw	0			; the slice's angle, or that of its part in one quadrant
firstX		dw	0			; where the arc of the whole slice starts
firstY		dw	0
sliceRadiusX	dw	0
sliceRadiusY	dw	0
firstDone	db	0			; FFh: firstX and firstY are set

; 16h: a pie slice around the current point, from the angle AX to BX, with the radii CX, DX.
; It is drawn in parts, one for each quadrant, then the two straight sides
pieSlice:
	mov	sliceRadiusX, cx
	mov	sliceRadiusY, dx
	xor	dx, dx
	mov	firstDone, dl
	mov	firstX, dx
	mov	firstY, dx
	mov	arcStartX, dx
	mov	arcStartY, dx
	mov	arcEndX, dx
	mov	arcEndY, dx
@@next:
	push	ax
	push	bx
	xor	dx, dx
	mov	cx, 90
	div	cx
	mov	di, ax
	mov	ax, bx
	xor	dx, dx
	div	cx
	cmp	ax, 4
	jb	@@quadrant		; an end at 360 belongs to the last quadrant
	mov	ax, 3
@@quadrant:
	mov	si, ax
	pop	bx
	pop	ax
	cmp	si, di
	je	@@last
	push	bx
	push	ax
	mov	ax, 90
	inc	di			; up to the end of the quadrant
	mul	di
	mov	bx, ax
	pop	ax
	push	bx
	call	slicePart
	pop	ax
	pop	bx
	jmp	@@next
@@last:
	call	slicePart
	mov	ax, curX
	mov	bx, curY
	mov	cx, firstX
	mov	dx, firstY
	add	cx, ax
	add	dx, bx
	push	ax
	push	bx
	call	vector
	pop	bx
	pop	ax
	mov	cx, arcEndX		; to both ends of the arc
	mov	dx, arcEndY
	add	cx, ax
	add	dx, bx
	jmp	vector

; fills the part from the angle AX to BX, inside one quadrant
slicePart:
	mov	cx, sliceRadiusX
	mov	dx, sliceRadiusY
	mov	di, bx
	sub	di, ax
	mov	sliceAngle, di
	and	di, di
	jnz	@@draw
	jmp	@@done

; ellipse's arguments: the centre, the radii, the colour, FFFFh for an arc only, and the arc's ends
@@draw:
	push	curX
	push	curY
	push	cx
	push	dx
	mov	radiusX, cx
	mov	radiusY, dx
	push	word ptr lineColor
	mov	di, 0FFFFh
	push	di
	push	bx
	push	bx
	push	ax			; the angles, twice, to compute the ends
	push	ax
	call	cosineX
	mov	arcStartX, ax
	pop	ax
	call	sineY
	mov	arcStartY, ax
	pop	ax
	call	cosineX
	mov	arcEndX, ax
	pop	ax
	call	sineY
	mov	arcEndY, ax
	pop	di
	push	arcStartX
	push	arcStartY
	push	arcEndX
	push	ax
	xor	ax, ax
	call	polygon			; record points
	cmp	sliceAngle, 2
	jae	@@arc
	add	sp, ELLIPSE_ARGS	; one degree: only the ends; the arguments are dropped
	mov	ax, arcStartX
	mov	bx, arcStartY
	add	ax, curX
	add	bx, curY
	call	moveTo
	mov	ax, arcEndX
	mov	bx, arcEndY
	add	ax, curX
	add	bx, curY
	call	moveTo
	jmp	short @@fill
@@arc:
	call	ellipse
@@fill:
	call	moveToHere		; the centre, twice; then fill
	call	moveTo
	mov	ax, 3
	call	polygon
	mov	ax, pointBytes
	sub	ax, 2*4			; without the last two points, the centre: the arc alone
	jb	@@done
	mov	pointBytes, ax
	mov	al, HLINE
	mov	bx, offset pointBytes
	call	callAI
@@done:
	cmp	firstDone, 0
	jne	@@end
	mov	firstDone, 0FFh
	mov	ax, arcStartX
	mov	firstX, ax
	mov	ax, arcStartY
	mov	firstY, ax
@@end:
	ret

; AX = the x of the angle on the stack
cosineX:
	pop	di
	call	cosine
	mov	cx, radiusX
	call	scale
	jmp	di

; AX = the y of the angle on the stack
sineY:
	pop	di
	call	sine
	mov	cx, radiusY
	call	scale
	neg	ax
	jmp	di

; AX = AX:BX / 65536 * CX
scale:
	mov	dx, ax
	mov	ax, bx
	mov	bx, cx
	call	multiply
	mov	ax, dx
	ret

; DX:AX = DX:AX * BX
multiply:
	mov	cx, ax
	mov	ax, dx
	mul	bx
	xchg	cx, ax
	mul	bx
	add	dx, cx
	ret
	ret				; nothing jumps here

lineWidth	dw	1			; not used
lineTypes	db	7, 1, 3, 2		; solid, dotted, center and dashed lines

; 22h: AL = the style, 4 for the pattern in BX; CX = the thickness
lineStyle:
	push	cx
	cmp	al, 4
	je	@@own
	xor	ah, ah
	mov	bx, ax
	mov	al, lineTypes[bx]
@@type:
	mov	byte ptr aiData, al
	mov	al, HSLT
	mov	cx, 1
	call	callAIBlock
@@width:
	pop	cx
	mov	byte ptr aiData, cl
	mov	al, HSLW
	mov	cx, 1
	call	callAIBlock
	ret
@@own:
	mov	al, 8			; no line at all
	and	bx, bx
	jz	@@type
	push	cs
	pop	es
	mov	di, offset dashes
	xor	dx, dx
	mov	cx, 16
@@turn:
	and	bh, bh			; a line type starts with a dash: turn the pattern until bit 15 is set
	js	@@dash
	rol	bx, 1
	jmp	@@turn
@@dash:
	call	countDots
	stosb
	inc	dx
	call	countBlanks
	stosb
	inc	dx
	and	cx, cx
	jnz	@@dash
	mov	dashCount, dx
	mov	aiData, 0
	mov	ax, offset dashCount	; type 0: the one at dashCount
	mov	aiData+2, ax
	mov	ax, cs
	mov	aiData+4, ax
	mov	al, HSLT
	mov	cx, 6
	call	callAIBlock
	jmp	@@width

; AL = the number of set bits BX starts with; shifts them out. CX = bits that are left
countDots:
	xor	al, al
@@next:
	jcxz	@@end
	and	bh, bh
	jns	@@end
	shl	bx, 1
	inc	al
	loop	@@next
@@end:
	ret

; .. of clear bits
countBlanks:
	xor	al, al
@@next:
	jcxz	@@end
	and	bh, bh
	js	@@end
	shl	bx, 1
	inc	al
	loop	@@next
@@end:
	ret

stateMemory	db	516 dup (0)		; for HINIT, from the first paragraph on
; a list of points, 400 at most: a block for HLINE
pointBytes	dw	0
points		dw	800 dup (0)
colorByte	equ	byte ptr points		; getPixel's
CODE	ends

	end
