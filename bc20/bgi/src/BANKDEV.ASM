; BANKDEV.ASM: the device functions of the CGA, ATT, HERC and PC3270 drivers.
;
; The four drivers are one program. They draw in memory with one or two bits to a pixel, in rows that take
; turns between two or four banks; DRIVER chooses the tables of modes and the few other differences. Here:
; the entry, choosing and starting a mode, colours, positions and styles. BANKLINE.ASM has the screen modes
; and draws lines and bars, BANKTEXT.ASM characters, BANKFILL.ASM images, pixels and flood fills.

	include	BGI.INC
	include	BANK.INC

	public	background, lineColor, oneBit, patternBits, patternSize, screenMode
	public	writeMode

CODE	segment	para public 'CODE'
	assume	cs:CODE, ds:CODE, es:nothing, ss:nothing

	extrn	clear3270:near, clipBottom:word, clipLeft:word, clipRight:word
	extrn	clipTop:word, colorBytes:byte, crtMode:byte, drawChar:near
	extrn	fillPatterns:byte, flood:near, getPixel:near, hercBanks:word, line:near
	extrn	patternBar:near, putPixel:near, readImage:near, selectMode:near
	extrn	setCharSize:near, showBackground:near, userPattern:byte, writeImage:near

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
		dw	offset bmuNothing	; to text mode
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

; to graphics: only takes the colours in AX
bmuGraphics:
	push	ds
	push	cs
	pop	ds
	call	setColor
	pop	ds
	retf

; AX = the bits to a pixel
bmuPixelSize:
	cmp	cs:oneBit, 0
	jne	@@oneBit
	mov	ax, 2
	retf
@@oneBit:
	mov	ax, 1

bmuNothing:
	retf

; the page to draw in, AL = 0 or 1
bmuDrawPage:
	if	DRIVER eq D_HERC
	push	ds
	push	cs
	pop	ds
	and	al, al
	mov	ax, 0B000h
	jz	@@fill
	mov	ax, 0B800h
@@fill:
	mov	cx, 4			; the table of its banks
	mov	di, offset hercBanks
	push	ds
	pop	es
	cld
@@next:
	stosw
	add	ax, BANK_SIZE/16
	loop	@@next
	pop	ds
	endif
	retf

; the page to show, AL
bmuShowPage:
	if	DRIVER eq D_HERC
	mov	dx, HERC_CONTROL
	ror	al, 1
	and	al, 80h
	or	al, 0Ah			; graphics, screen on
	out	dx, al
	mov	bx, BIOS_DATA
	mov	es, bx
	mov	bx, BIOS_CRT_MODE
	mov	es:[bx], al
	else
	mov	ah, 5
	int	10h
	endif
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

; 1Ah: colour number AL becomes BL; AH = 80h: becomes red, green, blue; AH = C0h: the background becomes BL
palette:
	mov	bh, bl
	mov	bl, al
	and	ah, ah
	jns	@@end
	test	ah, 40h
	jnz	setBackground
@@end:
	ret				; a palette entry: these cards have none

; BH = the background
setBackground:
	and	bh, 0Fh
	jnz	@@bright
	cmp	oneBit, 0
	je	@@bright
	ret				; there it would be the colour of the dots: black is left out
@@bright:
	cmp	darkColors, 0
	jne	@@set
	or	bh, 10h			; the bright colours
@@set:
	mov	background, bh
	jmp	showBackground

; 1Ch: ES:BX = the colours: only the first is used
allPalette:
	mov	bh, es:[bx]
	jmp	setBackground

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
	ret

; 28h: BX, CX = the size of the CX characters at ES:BX
textSize:
	mov	ax, cx
	mul	charWidth
	mov	bx, ax
	mov	cx, charHeight
	ret

defaultPalette	db	16
		db	0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15

; 3Ah: AL = 0: BX = the size of the palette, CX = the highest colour. AL = 1: ES:BX = the usual palette
colorQuery:
	cmp	al, 1
	je	@@palette
	mov	bx, 1
	mov	cx, 1
	cmp	oneBit, 0
	jne	@@colors
	mov	cx, 3
@@colors:
	ret
@@palette:
	push	cs
	pop	es
	mov	bx, offset defaultPalette
	ret

oneBit		db	0			; 0: two bits to a pixel, FFh: one
screenMode	db	0			; how to draw: MODE_..
lineColor	db	0			; these two are set as a word
fillColor	db	0
writeMode	db	0			; 1: XOR lines
background	db	0			; the BIOS's colour number, 10h for the bright colours
darkColors	db	0			; not 0: palette 2 or 3, the darker colours
curX		dw	0
curY		dw	0
charWidth	dw	8			; of a character as it is drawn
charHeight	dw	8
textFont	db	0
textUp		db	0			; 1: written upwards
		db	12 dup (0)		; not used
statusTable	dw	0			; the mode's

	if	DRIVER eq D_HERC
status720	driverStatus	<0, 0, 719, 347, 719, 347, , , 7500>
		db	1, 7, 1, 0
statusTables	dw	offset status720
modes		dw	1			; how many
modeNames	db	18, '720 x 348 HERCULES', 0
MODE_NAME	equ	$-modeNames
	elseif	DRIVER eq D_PC3270
status720	driverStatus	<0, 0, 719, 349, 719, 349, , , 6481>
		db	1, 7, 1, 0
statusTables	dw	offset status720
modes		dw	1
modeNames	db	17, '720 x 350 3270 PC', 0
MODE_NAME	equ	$-modeNames
	else
status320A	driverStatus	<0, 0, 319, 199, 319, 199, , , 8333>
		db	3, 2, 4, 14, 90h
status320B	driverStatus	<0, 0, 319, 199, 319, 199, , , 8333>
		db	3, 3, 5, 7, 90h
status640	driverStatus	<0, 0, 639, 199, 639, 199, , , 4167>
		db	1, 7, 90h
	if	DRIVER eq D_ATT
statusHigh	driverStatus	<0, 0, 639, 399, 639, 399, , , 8750>
	else
statusHigh	driverStatus	<0, 0, 639, 479, 639, 479, , , 10000>
	endif
		db	1, 7, 90h
statusTables	dw	offset status320A, offset status320B, offset status640, offset statusHigh
modes		dw	6			; how many: with one table for each two palettes
	if	DRIVER eq D_ATT
modeNames	db	18, '320 x 200 CGA P0  ', 0
MODE_NAME	equ	$-modeNames
		db	18, '320 x 200 CGA P1  ', 0
		db	18, '320 x 200 CGA P2  ', 0
		db	18, '320 x 200 CGA P3  ', 0
		db	18, '640 x 200 CGA     ', 0
		db	18, '640 x 400 AT&T    ', 0
	else
modeNames	db	18, '320 x 200 CGA C0  ', 0
MODE_NAME	equ	$-modeNames
		db	18, '320 x 200 CGA C1  ', 0
		db	18, '320 x 200 CGA C2  ', 0
		db	18, '320 x 200 CGA C3  ', 0
		db	18, '640 x 200 CGA     ', 0
		db	18, '640 x 480 MCGA    ', 0
	endif
	endif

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
	mov	al, MODE_NAME
	mul	cl
	mov	bl, al
	xor	bh, bh
	add	bx, offset modeNames
	ret
@@choose:
	mov	al, ch
	xor	ah, ah
	inc	ax
	mov	modes, ax
	mov	al, cl
	if	DRIVER eq D_HERC
	mov	al, MODE_HERC
	elseif	DRIVER eq D_PC3270
	mov	al, MODE_MCGA		; drawn in like that one: the rows are in one piece
	else
	xor	bl, bl
	cmp	al, 4			; the 640-dot modes
	jae	@@less
	cmp	al, 2			; CGA C0 and C1, with the bright colours
	jb	@@set
	inc	bl
@@less:
	sub	al, 2
@@set:
	mov	darkColors, bl
	mov	cl, al
	if	DRIVER eq D_ATT
	cmp	al, MODE_MCGA
	jne	@@known
	mov	al, MODE_ATT
@@known:
	endif
	endif
	mov	screenMode, al
	mov	oneBit, 0FFh
	cmp	al, MODE_640
	jae	@@table
	mov	oneBit, 0
@@table:
	mov	bl, cl
	shl	bl, 1
	xor	bh, bh
	mov	bx, statusTables[bx]
	mov	statusTable, bx
	mov	writeMode, 0
	ret

; 02h: start the mode; ES:BX = the library's table, which begins with the background colour
init:
	mov	al, es:[bx]
	and	al, 0Fh
	cmp	darkColors, 0
	jne	@@dark
	or	al, 10h			; the bright colours
@@dark:
	mov	background, al

startMode:
	mov	al, screenMode
	if	DRIVER eq D_PC3270
	mov	al, MODE_3270
	endif
	jmp	selectMode

; 04h: clear the screen
clear:
	mov	al, crtMode
	if	DRIVER eq D_PC3270
	cmp	al, MODE_3270
	jne	@@bios
	jmp	clear3270
@@bios:
	endif
	cmp	al, MODE_MCGA		; CGA: with the BIOS
	jb	@@scroll
	cmp	al, MODE_MCGA
	je	@@mcga
	push	clipRight		; start the mode again, but keep the clipping
	push	clipBottom
	call	startMode
	pop	clipBottom
	pop	clipRight
	ret
@@scroll:
	xor	cx, cx
	mov	dh, 18h			; rows 0 to 24, 80 columns
	mov	dl, 4Fh
	xor	bh, bh			; attribute 0
	xor	al, al
	mov	ah, 6			; scroll up, AL = 0: all of it
	int	10h
	ret
@@mcga:
	mov	ax, 0A000h
	mov	es, ax
	mov	cx, 4B00h		; 640 x 480 bits
	cld
	xor	ax, ax
	mov	di, ax
	rep	stosw
	ret

; 1Eh: AL = the colour of lines, AH = to fill with. One-bit modes know 0 and the rest
setColor:
	cmp	oneBit, 0
	je	@@twoBits
	xor	bx, bx
	and	ah, ah
	jz	@@line
	inc	bh
@@line:
	and	al, al
	jz	@@set
	inc	bl
@@set:
	mov	word ptr lineColor, bx
	ret
@@twoBits:
	mov	bl, 3
	cmp	ah, bl
	jbe	@@lineLimit
	mov	ah, bl
@@lineLimit:
	cmp	al, bl
	jbe	@@setWord
	mov	al, bl
@@setWord:
	mov	word ptr lineColor, ax
	ret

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

fillPattern	dw	0			; the number of the pattern in patternBits, twice (or 0C0Ch)
		dw	0			; not used

; Makes the 8 rows of patternBits from pattern AL and the fill colour. With two bits to a pixel, 16
; pixels to a row: each bit of the pattern becomes the fill colour or black
setPattern:
	mov	fillPattern, ax
	mov	bl, fillColor
	push	cs
	pop	es
	cld
	cmp	al, LINE_FILL
	jb	oneColor
	sub	al, LINE_FILL
	xor	ah, ah
	mov	cl, 3			; 8 bytes for each
	shl	ax, cl
	mov	si, offset fillPatterns
	add	si, ax
	mov	di, offset patternBits
	cmp	oneBit, 0
	je	@@twoBits
	mov	cx, 4			; words
	rep	movsw
	mov	patternSize, 8
	ret
@@twoBits:
	mov	patternSize, 10h
	mov	bh, fillColor
	mov	cx, 8
@@row:
	lodsb
	call	doubleBits
	xchg	dl, al
	stosb
	mov	al, dl
	call	doubleBits
	mov	al, dl
	stosb
	loop	@@row
	ret

; DL = the first four bits of AL, each as BH or 00
doubleBits:
	xor	dl, dl
	mov	bl, 4			; pixels
@@pixel:
	rol	dl, 1
	rol	dl, 1
	rcl	al, 1
	jnc	@@empty
	or	dl, bh
@@empty:
	dec	bl
	jnz	@@pixel
	ret

; pattern 0 is empty, 1 solid
oneColor:
	cmp	oneBit, 0
	je	@@pattern
	and	bl, bl
	jz	@@pattern
	mov	bx, 3			; one bit: all of the byte is set
@@pattern:
	cmp	al, 1
	je	@@fill
	xor	bx, bx
@@fill:
	and	bx, 3
	mov	al, colorBytes[bx]
	mov	di, offset patternBits
	mov	cx, 10h
	rep	stosb
	ret

patternSize	dw	8			; the bytes in patternBits: 8, or 16 with two bits to a pixel
patternBits	db	16 dup (0)

	include	STYLES.INC
CODE	ends

	end
