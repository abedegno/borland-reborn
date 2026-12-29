; EGADEV.ASM: the device functions of the EGAVGA driver: the entry, choosing and starting a mode, colours,
; positions and styles. EGALINE.ASM has the screen modes and draws lines and bars, EGATEXT.ASM characters,
; EGAFILL.ASM images, pixels and flood fills.

	include	BGI.INC
	include	EGA.INC

	public	fillColor, graphMode, lineColor, patternBits, patternPlanes, patternSize
	public	writeMode

CODE	segment	para public 'CODE'
	assume	cs:CODE, ds:CODE, es:nothing, ss:nothing

	extrn	clipBottom:word, clipLeft:word, clipRight:word, clipTop:word
	extrn	drawChar:near, drawPage:word, endWriting:near, fillPatterns:byte
	extrn	flood:near, fourColors:byte, line:near, pageSize:word, patternBar:near
	extrn	readImage:near, readPixel:near, screen:word, selectPage:near
	extrn	setCharSize:near, start200:near, start350:near, start480:near
	extrn	startColor:near, startMono:near, userPattern:byte, writeImage:near
	extrn	writePixel:near

	DriverEntry

functions	dw	offset install		; 00h
		dw	offset init		; 02h
		dw	offset clear		; 04h
		dw	offset unsupported	; 06h: post
		dw	offset moveTo		; 08h
		dw	offset drawTo		; 0Ah
		dw	offset vector		; 0Ch
		dw	offset emulate		; 0Eh: poly
		dw	offset emulate		; 10h: bar3d
		dw	offset patternBar	; 12h
		dw	offset emulate		; 14h: arc
		dw	offset emulate		; 16h: pieslice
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
		dw	offset floodFill	; 2Ch
		dw	offset getPixel		; 2Eh
		dw	offset putPixel		; 30h
		dw	offset bitmapUtil	; 32h
		dw	offset saveBitmap	; 34h
		dw	offset restoreBitmap	; 36h
		dw	offset setClip		; 38h
		dw	offset colorQuery	; 3Ah
		dw	16 dup (offset unsupported)

; 38h: clip characters and flood fills to AX, BX to CX, DX. The driver manager has clipped the rest.
setClip:
	mov	clipLeft, ax
	mov	clipTop, bx
	mov	clipRight, cx
	mov	clipBottom, dx
	ret

; BITMAPUTIL's table: far functions that the library calls for itself, with any DS
bitmapFunctions	dw	offset bmuGraphics
		dw	offset bmuText
		dw	offset bmuNothing	; putpixel
		dw	offset bmuNothing	; getpixel
		dw	offset bmuPixelSize
		dw	offset bmuDrawPage
		dw	offset bmuShowPage
		dw	offset bmuWriteMode

; 32h: ES:BX = the table of the functions for bitmaps
bitmapUtil:
	push	cs
	pop	es
	mov	bx, offset bitmapFunctions
	ret

; AX = the bits to a pixel
bmuPixelSize:
	mov	ax, 4
	retf

; the page to draw in, AL
bmuDrawPage:
	push	ds
	push	cs
	pop	ds
	xor	ah, ah
	mov	drawPage, ax
	call	selectPage
	pop	ds
	retf

; the page to show, AL
bmuShowPage:
	mov	ah, 5
	int	10h
	retf

pixelsReady	db	0			; FFh: the card is set for putPixel

; to graphics: sets the card for many calls of putPixel. bug: getPixel ends that,
; but leaves the flag, so the next putPixel does not set the card again: it writes black (seen in a run)
bmuGraphics:
	mov	cs:pixelsReady, 0FFh
	call	startColor
	retf

; .. and back
bmuText:
	call	endWriting
	mov	cs:pixelsReady, 0
	retf

bmuNothing:
	retf

; AL = 0: lines replace what is there, 1: they are XORed
bmuWriteMode:
	and	al, 1
	mov	cs:writeMode, al
	retf

; 34h: read the image at CX, DX into ES:BX, which starts with its width and height, less 1
saveBitmap:
	call	corners
	jmp	readImage

; SI, DI = CX, DX, the upper left corner; CX, DX = the lower right one; BX goes over the image's size
corners:
	mov	si, cx
	mov	di, dx
	add	cx, es:[bx]
	inc	bx
	inc	bx
	add	dx, es:[bx]
	inc	bx
	inc	bx
	ret

; 36h: put the image ES:BX at CX, DX, combined as AL says
restoreBitmap:
	call	corners
	jmp	writeImage

; 2Ch: fill from AX, BX up to the colour CL. SS:SP is the end of the graphics buffer
floodFill:
	mov	si, ax
	mov	di, bx
	mov	dl, 0FFh		; FFh: with the pattern
	mov	al, byte ptr fillPattern
	cmp	al, LINE_FILL
	jae	@@border
	xor	dl, dl			; empty: in black
	and	al, al
	jz	@@border
	mov	dl, fillColor		; solid: in the fill colour
@@border:
	mov	dh, cl			; the border
	xor	bl, bl
	jmp	flood

; 1Ah: colour number AL becomes BL; AH = 80h: becomes red BL, green CL, blue DL (in the registers of the
; VGA that hold the colours); AH = C0h: the background becomes BL
palette:
	mov	bh, bl
	mov	bl, al
	and	ah, ah
	jns	@@set
	test	ah, 40h
	jz	setRGB			; AH = 80h
	xor	bl, bl			; colour 0
	mov	background, bh
@@set:
	xor	al, al			; one palette register

callPalette:
	mov	ah, 10h
	int	10h
	ret

setRGB:
	mov	dh, bh
	xor	bh, bh
	mov	ch, cl
	mov	cl, dl
	mov	ax, 1010h		; one of the VGA's colour registers
	int	10h
	ret

; 1Ch: ES:BX = the 16 colours and the border's
allPalette:
	mov	al, 2
	mov	dx, bx
	jmp	callPalette

patternPlanes	db	32 dup (0)		; the fill pattern in the fill colour: for each row a byte for
						; each plane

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
	call	setPattern
	mov	si, offset patternBits
	mov	di, offset patternPlanes
	mov	dl, fillColor
	push	cs
	pop	es
	mov	cx, 8			; rows
@@row:
	lodsb
	mov	bl, al
	mov	ah, dl
	mov	dh, 4			; planes
@@plane:
	xor	al, al
	ror	ah, 1
	jnc	@@store
	mov	al, bl
@@store:
	stosb
	dec	dh
	jnz	@@plane
	loop	@@row
	ret

; AL with its bits in the opposite order. Not used
mirrorBits:
	push	cx
	mov	cx, 8
@@next:
	shl	al, 1
	rcr	ah, 1
	loop	@@next
	mov	al, ah
	pop	cx
	ret

; 28h: BX, CX = the size of the CX characters at ES:BX
textSize:
	mov	ax, cx
	mul	charWidth
	mov	bx, ax
	mov	cx, charHeight
	ret

; 2Eh: DX = the colour of the pixel AX, BX
getPixel:
	mov	si, ax
	mov	di, bx
	call	startColor
	call	readPixel
	push	ax
	call	endWriting
	pop	dx
	ret

; 30h: set the pixel AX, BX to colour DL
putPixel:
	mov	si, ax
	mov	di, bx
	cmp	pixelsReady, 0
	je	@@prepare
	jmp	writePixel
@@prepare:
	mov	al, dl
	call	startColor
	mov	dl, al
	call	writePixel
	call	endWriting
	ret

palette200	db	16			; the usual palettes, for each mode
		db	0, 1, 2, 3, 4, 5, 6, 7, 10h, 11h, 12h, 13h, 14h, 15h, 16h, 17h
palette350	db	16
		db	0, 1, 2, 3, 4, 5, 14h, 7, 38h, 39h, 3Ah, 3Bh, 3Ch, 3Dh, 3Eh, 3Fh
palette64K	db	16			; 640 x 350 with four colours
		db	0, 1, 0, 0, 4, 7, 0, 0, 0, 1, 0, 0, 4, 7, 0, 0
paletteMono	db	16
		db	0, 8, 0, 0, 18h, 18h, 0, 0, 0, 8, 0, 0, 0, 18h, 0, 3Fh

; 3Ah: AL = 0: BX = the size of the palette, CX = the highest colour. AL = 1: ES:BX = the usual palette
colorQuery:
	cmp	al, 1
	je	@@palette
	mov	bx, 16
	mov	cx, 15
	cmp	fourColors, 0
	je	@@end
	mov	bx, 4
	mov	cx, 3
@@end:
	ret
@@palette:
	push	cs
	pop	es
	mov	bx, offset palette200
	mov	al, graphMode
	and	al, al
	jz	@@found			; EGA_200
	mov	bx, offset paletteMono
	cmp	al, EGA_MONO
	je	@@found
	mov	bx, offset palette350
	cmp	fourColors, 0
	je	@@found
	mov	bx, offset palette64K
@@found:
	ret

graphMode	db	EGA_200			; the mode that INSTALL has chosen
lineColor	db	1			; these two are set as a word
fillColor	db	1
writeMode	db	0			; 1: XOR lines
background	db	0			; the BIOS's colour number
curX		dw	0
curY		dw	0
charWidth	dw	8			; of a character as it is drawn
charHeight	dw	8
textFont	db	0
textUp		db	0			; 1: written upwards
		db	12 dup (0)		; not used
statusTable	dw	0			; the mode's

modes		dw	3			; how many
modeNames	db	13, '640 x 200 EGA', 0
MODE_NAME	equ	$-modeNames
		db	13, '640 x 350 EGA', 0
		db	13, '640 x 480 VGA', 0
monoName	db	18, '640 X 350 EGA MONO', 0

statusTables	dw	offset status200, offset status350, offset status480, offset statusMono
status200	driverStatus	<0, 0, 639, MAX_200, 639, MAX_200, , , 4500>
		db	90h, 90h
status350	driverStatus	<0, 0, 639, MAX_350, 639, MAX_350, , , 7750>
		db	90h, 90h
status480	driverStatus	<0, 0, 639, MAX_480, 639, MAX_480, , , 10000>
		db	90h, 90h
statusMono	driverStatus	<0, 0, 639, MAX_350, 639, MAX_350, , , 7750>
		db	1, 7, 1, 7

startModes	dw	offset start200, offset start350, offset start480, offset startMono

; 02h: start the mode; ES:BX = the library's table, which begins with the background colour
init:
	mov	al, es:[bx]
	and	al, 0Fh
	mov	background, al
	mov	bl, graphMode
	cmp	bl, GRAPH_MODES
	jae	@@end
	xor	bh, bh
	shl	bl, 1
	call	startModes[bx]
	mov	bh, background
	xor	al, al			; palette register 0
	xor	bl, bl
	mov	ah, 10h
	int	10h
@@end:
	ret

; 04h: clear the page
clear:
	call	startColor
	mov	dx, GC_DATA		; all pixels of a byte
	mov	al, 0FFh
	out	dx, al
	mov	es, screen
	mov	cx, pageSize
	shl	cx, 1			; words: 8 for each paragraph
	shl	cx, 1
	shl	cx, 1
	xor	ax, ax
	mov	di, ax
	cld
	rep	stosw
	call	endWriting
	ret

; 00h: AL = 0: choose the mode CL (CH = the highest one to offer), ES:BX = its status table.
; AL = 1: CX = the number of modes. AL = 2: ES:BX = the name of mode CL, with its length
install:
	cmp	al, 1
	jne	@@tables
	mov	cx, modes
	ret
@@tables:
	push	cs
	pop	es
	cmp	al, 2
	jne	@@choose
	mov	bx, offset monoName
	cmp	graphMode, EGA_MONO
	je	@@named
	mov	al, MODE_NAME
	mul	cl
	mov	bl, al
	xor	bh, bh
	add	bx, offset modeNames
@@named:
	ret
@@choose:
	cmp	cl, EGA_MONO
	je	@@mono
	cmp	ch, EGA_MONO
	jne	@@color
@@mono:
	mov	modes, 1		; monochrome: only that mode
	mov	cl, EGA_MONO
	jmp	short @@set
@@color:
	mov	al, ch
	xor	ah, ah
	inc	ax
	mov	modes, ax
@@set:
	mov	drawPage, 0
	mov	graphMode, cl
	mov	bl, cl
	shl	bl, 1
	xor	bh, bh
	mov	bx, statusTables[bx]
	mov	statusTable, bx
	mov	writeMode, 0
	ret

; 1Eh: AL = the colour of lines, AH = to fill with
setColor:
	and	ax, 0F0Fh
	cmp	fourColors, 0FFh
	jne	@@set
	and	ax, 303h		; 0 to 3
@@set:
	mov	word ptr lineColor, ax
	ret

; To where it is already. Not used
moveHere:
	mov	ax, curX
	mov	bx, curY

; 08h: to AX, BX
moveTo:
	mov	curX, ax
	mov	curY, bx
	ret

; 0Ah: a line to AX, BX
drawTo:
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

; 0Ch: a line from AX, BX to CX, DX
vector:
	mov	si, word ptr lineColor
	mov	di, linePattern
	jmp	line

fillPattern	dw	101h			; the number of the pattern in patternBits, twice

; the 8 rows of patternBits = pattern AL. 0 is empty, 1 solid
setPattern:
	mov	fillPattern, ax
	mov	bl, fillColor		; not used
	push	cs
	pop	es
	cld
	cmp	al, LINE_FILL
	jb	@@oneColor
	sub	al, LINE_FILL
	xor	ah, ah
	mov	cl, 3			; 8 bytes for each
	shl	ax, cl
	mov	si, offset fillPatterns
	add	si, ax
	mov	di, offset patternBits
	mov	cx, 4			; words
	rep	movsw
	ret
@@oneColor:
	cmp	al, 1
	mov	al, 0FFh
	jz	@@fill
	xor	al, al
@@fill:
	mov	di, offset patternBits
	mov	cx, 8
	rep	stosb
	ret

patternSize	dw	32			; the bytes in patternPlanes
patternBits	db	8 dup (0)		; the fill pattern, a bit to a pixel

	include	STYLES.INC
CODE	ends

	end
