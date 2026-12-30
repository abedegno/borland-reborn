; opts: /T /MX
; library: GRAPHICS
; models: s
; GRAPH.ASM: the graphics functions that call the driver, and the search for the graphics card. A driver is
; called at __DDO_ADD, with the function's number in SI and its arguments in registers; GRAPHC calls the
; functions __gr_ .. of this module after checks of its own.
; status: same link: two fixups in __autodetect are in another order.
	LOCALS
IFDEF TC101
BGI_CODE	equ	<_TEXT>
DATA_SEGMENT	equ	<DGROUP@>		; the start-up module's: DGROUP
	EXTRN	DGROUP@:WORD
ELSE
BGI_CODE	equ	<_BGI_TEXT>
DATA_SEGMENT	equ	<@DGROUP>
ENDIF

; the driver's functions
DEV_INSTALL	equ	0
DEV_INIT	equ	2
DEV_CLEAR	equ	4
DEV_POST	equ	6		; leaves graphics
DEV_MOVE	equ	8
DEV_DRAW	equ	0Ah
DEV_VECT	equ	0Ch
DEV_POLY	equ	0Eh
DEV_BAR		equ	10h
DEV_PATBAR	equ	12h
DEV_ARC		equ	14h
DEV_PIESLICE	equ	16h
DEV_FILLED_ELLIPSE equ	18h
DEV_PALETTE	equ	1Ah
DEV_ALLPALETTE	equ	1Ch
DEV_COLOR	equ	1Eh
DEV_FILLSTYLE	equ	20h
DEV_LINESTYLE	equ	22h
DEV_TEXTSTYLE	equ	24h
DEV_TEXT	equ	26h
DEV_TEXTSIZE	equ	28h
DEV_JUSTIFY	equ	2Ah
DEV_FLOODFILL	equ	2Ch
DEV_GETPIXEL	equ	2Eh
DEV_PUTPIXEL	equ	30h
DEV_BITMAPUTIL	equ	32h
DEV_SAVEBITMAP	equ	34h
DEV_RESTOREBITMAP equ	36h
DEV_SETCLIP	equ	38h
DEV_COLOR_QUERY	equ	3Ah

; what DEV_BITMAPUTIL returns a pointer to: offsets of far functions in the driver
bitmapUtil	STRUC
buGraphics	dw	?
buText		dw	?
buPutPixel	dw	?
buGetPixel	dw	?
buPixelSize	dw	?		; returns the bits of a pixel
buSetDrawPage	dw	?
buSetVisualPage	dw	?
buSetWriteMode	dw	?
bitmapUtil	ENDS

; the driver's status table, at __StatOfs
driverStatus	STRUC
dsStatus	db	?
dsDevice	db	?
dsSizes		dw	7 dup (?)
dsCharWidth	db	?		; of the built-in font
dsCharHeight	db	?
driverStatus	ENDS

; the table that is given to the driver, at deviceTable: fields used here
deviceInfo	STRUC
		dw	6 dup (?)
diBuffer	dd	?		; the drivers' work memory (_graphbufsize)
diBufferSize	dw	?
		dw	2 dup (?)
diUserDriver	db	?		; not 0: the driver's status table is its own
deviceInfo	ENDS

; graphics.h's numbers of the cards
DETECT		equ	0
CGA		equ	1
MCGA		equ	2
EGA		equ	3
EGA64		equ	4
EGAMONO		equ	5
IBM8514		equ	6
HERCMONO	equ	7
ATT400		equ	8
VGA		equ	9
PC3270		equ	10

EQUIPMENT	equ	10h		; the BIOS's word at 40h:10h. Bits 5 and 4 of its low byte:
COLOR_80	equ	20h		; the display is a colour one
DISPLAY_BITS	equ	30h
MODE_UNKNOWN	equ	-1

_DATA	SEGMENT	WORD PUBLIC 'DATA'
	EXTRN	__StatOfs:WORD, __StatSeg:WORD
	EXTRN	__drawcolor:BYTE, __fillcolor:BYTE, __linestyle:BYTE, __fillstyle:BYTE
	EXTRN	__DDO_ADD:DWORD, __BGI_ADD:DWORD, __FON_ADD:WORD, __BGI_auto:BYTE
driver		db	-1		; the driver's number in GRAPHC's table
mode		db	0
card		db	0
highestMode	db	0
thickness	db	0
deviceTable	dw	0, 0		; far pointer to the deviceInfo
oldMode		db	MODE_UNKNOWN	; the text mode from before
oldEquipment	db	0
_DATA	ENDS
DGROUP	GROUP	_DATA

; a C function: DS = DGROUP, and BP to the arguments
Enter@	MACRO
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, cs:DATA_SEGMENT
	push	si
	push	di
	ENDM
Leave@	MACRO
	pop	di
	pop	si
	pop	ds
	pop	bp
	ret
	ENDM
Driver@	MACRO	function
	mov	si, function
	call	__DDO_ADD
	ENDM

	PUBLIC	_postdevice, __installdevice, __reinstalldevice, __gr_setviewport, __gr_setgraphmode
	PUBLIC	__gr_restorecrtmode, _setvisualpage, _setactivepage, _setwritemode, __gr_setfillpattern
	PUBLIC	__gr_settextjustify, __gr_imagesize, __autodetect, __gr_detectgraph, __initdevice
	PUBLIC	__gr_cleardevice, __gr_moveto, __gr_lineto, _line, _drawpoly, _fillpoly, _bar, _bar3d
	PUBLIC	_ellipse, _fillellipse, _sector, _getarccoords, _setcolor, _getmaxcolor
	PUBLIC	_getpalettesize, _getdefaultpalette, __gr_getmodename, _getmaxmode, __gr_setbkcolor
	PUBLIC	_setrgbpalette, __gr_setpalette, __gr_setallpalette, __gr_setlinestyle, _floodfill
	PUBLIC	__gr_setfillstyle, _outtextxy, __gr_settextstyle, __gr_setusercharsize, _textwidth
	PUBLIC	__gr_textheight, _getpixel, _putpixel, _getimage, __gr_putimage
IFNDEF TC101
	PUBLIC	@DGROUP
ENDIF

BGI_CODE	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:BGI_CODE, DS:DGROUP

IFNDEF TC101
@DGROUP		dw	DGROUP
ENDIF

; calls the far function ES:BX: its return goes to this one's caller, which must have pushed CS.
callFar	PROC	NEAR
	push	es
	push	bx
	retf
callFar	ENDP

; notes the text mode, and tells the BIOS that the display is a colour one unless the card is monochrome.
saveMode	PROC	NEAR
	cmp	oldMode, MODE_UNKNOWN
	jne	@@end
	cmp	__BGI_auto, 0A5h	; the program does not want the mode changed
	jne	@@save
	mov	oldMode, 0
	ret
@@save:
	mov	ah, 0Fh
	int	10h
	mov	oldMode, al
	mov	ax, 40h
	mov	es, ax
	mov	bx, EQUIPMENT
	mov	al, es:[bx]
	mov	oldEquipment, al
	cmp	card, EGAMONO
	je	@@end
	cmp	card, HERCMONO
	je	@@end
	and	al, not DISPLAY_BITS and 0FFh
	or	al, COLOR_80
	mov	es:[bx], al
@@end:
	ret
saveMode	ENDP

; void far postdevice(void): leaves graphics.
_postdevice	PROC	FAR
	Enter@
	Driver@	DEV_POST
	Leave@
_postdevice	ENDP

; void far __installdevice(struct deviceInfo far *info): for a new driver, so the text mode is not known
; (goes on into __reinstalldevice).
__installdevice	PROC	FAR
	mov	oldMode, MODE_UNKNOWN
__installdevice	ENDP

; void far __reinstalldevice(struct deviceInfo far *info): tells the driver the mode, and gets the
; address of its status table.
__reinstalldevice	PROC	FAR
@@info		equ	dword ptr [bp+6]
	Enter@
	xor	ax, ax			; AL = 0: install
	mov	ch, highestMode
	cmp	card, EGAMONO
	jne	@@limit
	mov	ch, 3
@@limit:
	mov	cl, mode
	les	bx, @@info
	mov	ah, 1
	cmp	es:[bx].diUserDriver, 0
	jne	@@call
	xor	ah, ah
	les	bx, __BGI_ADD
@@call:
	Driver@	DEV_INSTALL
	mov	__StatOfs, bx
	mov	__StatSeg, es
	Leave@
__reinstalldevice	ENDP

; void far __gr_setviewport(int left, int top, int right, int bottom, int clip)
__gr_setviewport	PROC	FAR
@@left		equ	word ptr [bp+6]
@@top		equ	word ptr [bp+8]
@@right		equ	word ptr [bp+0Ah]
@@bottom	equ	word ptr [bp+0Ch]
@@clip		equ	byte ptr [bp+0Eh]
	Enter@
	mov	ax, @@left
	mov	bx, @@top
	mov	cx, @@right
	mov	dx, @@bottom
	cmp	@@clip, 0
	jne	@@call
	or	ah, 80h
@@call:
	Driver@	DEV_SETCLIP
	Leave@
__gr_setviewport	ENDP

; void far __gr_setgraphmode(int mode)
__gr_setgraphmode	PROC	FAR
@@mode		equ	byte ptr [bp+6]
	Enter@
	call	saveMode
	mov	al, @@mode
	cmp	al, 10
	jae	@@init
	mov	mode, al
	push	deviceTable+2
	push	deviceTable
	push	cs
	call	near ptr __reinstalldevice
	pop	ax
	pop	ax
@@init:
	les	bx, dword ptr deviceTable
	Driver@	DEV_INIT
	Leave@
__gr_setgraphmode	ENDP

; void far __gr_restorecrtmode(void): leaves graphics and sets the text mode from before.
__gr_restorecrtmode	PROC	FAR
	Enter@
	cmp	oldMode, MODE_UNKNOWN
	je	@@end
	Driver@	DEV_POST
	cmp	__BGI_auto, 0A5h
	je	@@end
	mov	ax, 40h
	mov	es, ax
	mov	bx, EQUIPMENT
	mov	al, oldEquipment
	mov	es:[bx], al
	xor	ah, ah
	mov	al, oldMode
	int	10h
@@end:
	mov	oldMode, MODE_UNKNOWN
	Leave@
__gr_restorecrtmode	ENDP

; void far setvisualpage(int page). This and _setwritemode jump into _setactivepage.
_setvisualpage	PROC	FAR
@@page		equ	byte ptr [bp+6]
	Enter@
	mov	al, @@page
	xor	ah, ah
	push	ax
	Driver@	DEV_BITMAPUTIL
	mov	bx, es:[bx].buSetVisualPage
	jmp	short callUtil
	Leave@
_setvisualpage	ENDP

; void far setactivepage(int page)
_setactivepage	PROC	FAR
@@page		equ	byte ptr [bp+6]
	Enter@
	mov	al, @@page
	xor	ah, ah
	push	ax
	Driver@	DEV_BITMAPUTIL
	mov	bx, es:[bx].buSetDrawPage
callUtil:
	pop	ax
	push	cs
	call	callFar
	Leave@
_setactivepage	ENDP

; void far setwritemode(int mode)
_setwritemode	PROC	FAR
@@mode		equ	byte ptr [bp+6]
	Enter@
	mov	al, @@mode
	xor	ah, ah
	push	ax
	Driver@	DEV_BITMAPUTIL
	mov	bx, es:[bx].buSetWriteMode
	jmp	short callUtil
	Leave@
_setwritemode	ENDP

; void far __gr_setfillpattern(char far *pattern, int color)
__gr_setfillpattern	PROC	FAR
@@pattern	equ	dword ptr [bp+6]
@@color		equ	byte ptr [bp+0Ah]
	Enter@
	mov	ah, @@color
	mov	__fillcolor, ah
	mov	al, __drawcolor
	Driver@	DEV_COLOR
	mov	__fillstyle, 12		; USER_FILL
	les	bx, @@pattern
	mov	ax, 0FFFFh
	Driver@	DEV_FILLSTYLE
	Leave@
__gr_setfillpattern	ENDP

; void far __gr_settextjustify(int horizontal, int vertical)
__gr_settextjustify	PROC	FAR
@@horizontal	equ	byte ptr [bp+6]
@@vertical	equ	byte ptr [bp+8]
	Enter@
	mov	ah, @@horizontal
	mov	al, @@vertical
	Driver@	DEV_JUSTIFY
	Leave@
__gr_settextjustify	ENDP

; unsigned long far __gr_imagesize(int left, int top, int right, int bottom): the bytes that getimage
; needs, 0 for 64K and more.
__gr_imagesize	PROC	FAR
@@left		equ	word ptr [bp+6]
@@top		equ	word ptr [bp+8]
@@right		equ	word ptr [bp+0Ah]
@@bottom	equ	word ptr [bp+0Ch]
	Enter@
	mov	ax, @@right
	sub	ax, @@left
	jns	@@width
	neg	ax
@@width:
	inc	ax
	add	ax, 7
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	push	ax
	Driver@	DEV_BITMAPUTIL
	mov	bx, es:[bx].buPixelSize
	push	cs
	call	callFar
	pop	bx
	mul	bx
	mov	cx, @@bottom
	sub	cx, @@top
	jns	@@height
	neg	cx
@@height:
	inc	cx
	mul	cx
	add	ax, 6
	jc	@@too_large
	and	dx, dx
	jz	@@end
@@too_large:
	xor	ax, ax
	mov	dx, ax
@@end:
	Leave@
__gr_imagesize	ENDP

; void far __autodetect(int far *driver, int far *card, int far *mode): finds the driver for a card, for
; initgraph. *card = DETECT: looks which card there is and sets *card and *mode; else they say which.
; *driver is the driver's number in GRAPHC's table, or for a card over 10 (a driver that the program
; installed) the card's number less 10. A card under 0 sets nothing.
__autodetect	PROC	FAR
@@driver	equ	dword ptr [bp+6]
@@card		equ	dword ptr [bp+0Ah]
@@mode		equ	dword ptr [bp+0Eh]
	Enter@
	mov	driver, -1
	mov	mode, 0
	mov	highestMode, 10
	les	di, @@card
	mov	al, es:[di]
	mov	card, al
	and	al, al
	jnz	@@given
	add	bp, 4			; detectCard's arguments are 4 bytes on in ours
	call	detectCard
	sub	bp, 4
	mov	al, driver
	jmp	short @@set
@@given:
	les	di, @@mode
	mov	al, es:[di]
	mov	mode, al
	les	di, @@card
	mov	bl, es:[di]
	and	bl, bl
	js	@@end
	mov	al, 10
	sub	al, bl
	jnc	@@standard
	neg	al
	jmp	short @@set
@@standard:
	xor	bh, bh
	mov	al, cs:highestModes[bx]
	mov	highestMode, al
	mov	al, cs:drivers[bx]
	mov	driver, al
@@set:
	les	di, @@driver
	xor	ah, ah
	mov	es:[di], ax
@@end:
	Leave@
__autodetect	ENDP

; void far __gr_detectgraph(int far *card, int far *mode)
__gr_detectgraph	PROC	FAR
@@card		equ	dword ptr [bp+6]
@@mode		equ	dword ptr [bp+0Ah]
	Enter@
	push	word ptr driver		; and mode
	call	detectCard
	pop	word ptr driver
	Leave@
__gr_detectgraph	ENDP

; looks which card there is: *card, -1 for none, and *mode are its number and the mode to use. BP is the
; caller's, whose arguments they are.
detectCard	PROC	NEAR
@@card		equ	dword ptr [bp+6]
@@mode		equ	dword ptr [bp+0Ah]
	push	bp
	call	findCard
	pop	bp
	les	di, @@card
	mov	al, card
	xor	ah, ah
	cmp	al, -1
	jne	@@set
	mov	ah, al
@@set:
	mov	es:[di], ax
	xor	ah, ah
	mov	al, mode
	les	di, @@mode
	mov	es:[di], ax
	ret
detectCard	ENDP

; void far __initdevice(struct deviceInfo far *info): starts graphics.
__initdevice	PROC	FAR
@@info		equ	dword ptr [bp+6]
	Enter@
	call	saveMode
	les	bx, @@info
	mov	deviceTable, bx
	mov	deviceTable+2, es
	Driver@	DEV_INIT
	Leave@
__initdevice	ENDP

; void far __gr_cleardevice(void)
__gr_cleardevice	PROC	FAR
	Enter@
	Driver@	DEV_CLEAR
	Leave@
__gr_cleardevice	ENDP

; void far __gr_moveto(int x, int y)
__gr_moveto	PROC	FAR
@@x		equ	word ptr [bp+6]
@@y		equ	word ptr [bp+8]
	Enter@
	mov	ax, @@x
	mov	bx, @@y
	Driver@	DEV_MOVE
	Leave@
__gr_moveto	ENDP

; void far __gr_lineto(int x, int y)
__gr_lineto	PROC	FAR
@@x		equ	word ptr [bp+6]
@@y		equ	word ptr [bp+8]
	Enter@
	mov	ax, @@x
	mov	bx, @@y
	Driver@	DEV_DRAW
	Leave@
__gr_lineto	ENDP

; void far line(int x1, int y1, int x2, int y2)
_line	PROC	FAR
@@x1		equ	word ptr [bp+6]
@@y1		equ	word ptr [bp+8]
@@x2		equ	word ptr [bp+0Ah]
@@y2		equ	word ptr [bp+0Ch]
	Enter@
	mov	ax, @@x1
	mov	bx, @@y1
	mov	cx, @@x2
	mov	dx, @@y2
	Driver@	DEV_VECT
	Leave@
_line	ENDP

; void far drawpoly(int points, int far *polygon)
_drawpoly	PROC	FAR
@@points	equ	word ptr [bp+6]
@@polygon	equ	dword ptr [bp+8]
	Enter@
	mov	cx, @@points
	les	bx, @@polygon
	mov	ax, 6			; the outline
	Driver@	DEV_POLY
	Leave@
_drawpoly	ENDP

; void far fillpoly(int points, int far *polygon)
_fillpoly	PROC	FAR
@@points	equ	word ptr [bp+6]
@@polygon	equ	dword ptr [bp+8]
	Enter@
	mov	cx, @@points
	les	bx, @@polygon
	mov	ax, 7			; filled
	Driver@	DEV_POLY
	Leave@
_fillpoly	ENDP

; void far bar(int left, int top, int right, int bottom)
_bar	PROC	FAR
@@left		equ	word ptr [bp+6]
@@top		equ	word ptr [bp+8]
@@right		equ	word ptr [bp+0Ah]
@@bottom	equ	word ptr [bp+0Ch]
	Enter@
	mov	ax, @@left
	mov	bx, @@top
	mov	cx, @@right
	mov	dx, @@bottom
	Driver@	DEV_PATBAR
	Leave@
_bar	ENDP

; void far bar3d(int left, int top, int right, int bottom, int depth, int topflag)
_bar3d	PROC	FAR
@@left		equ	word ptr [bp+6]
@@top		equ	word ptr [bp+8]
@@right		equ	word ptr [bp+0Ah]
@@bottom	equ	word ptr [bp+0Ch]
@@depth		equ	word ptr [bp+0Eh]
@@topFlag	equ	byte ptr [bp+010h]
	Enter@
	mov	ax, @@left
	mov	bx, @@top
	mov	cx, @@right
	mov	dx, @@bottom
	cmp	ax, cx
	jb	@@x_order
	xchg	cx, ax
@@x_order:
	cmp	bx, dx
	jae	@@y_order
	xchg	bx, dx
@@y_order:
	push	cx
	push	dx
	Driver@	DEV_MOVE		; to the lower left corner
	pop	bx
	pop	ax
	mov	cx, @@depth
	mov	dl, @@topFlag
	xor	dh, dh
	Driver@	DEV_BAR
	Leave@
_bar3d	ENDP

; void far ellipse(int x, int y, int start, int stop, int xradius, int yradius)
_ellipse	PROC	FAR
@@x		equ	word ptr [bp+6]
@@y		equ	word ptr [bp+8]
@@start		equ	word ptr [bp+0Ah]
@@stop		equ	word ptr [bp+0Ch]
@@xradius	equ	word ptr [bp+0Eh]
@@yradius	equ	word ptr [bp+010h]
	Enter@
	mov	ax, @@x
	mov	bx, @@y
	Driver@	DEV_MOVE
	mov	ax, @@start
	mov	bx, @@stop
	mov	cx, @@xradius
	mov	dx, @@yradius
	Driver@	DEV_ARC
	Leave@
_ellipse	ENDP

; void far fillellipse(int x, int y, int xradius, int yradius)
_fillellipse	PROC	FAR
@@x		equ	word ptr [bp+6]
@@y		equ	word ptr [bp+8]
@@xradius	equ	word ptr [bp+0Ah]
@@yradius	equ	word ptr [bp+0Ch]
	Enter@
	mov	ax, @@x
	mov	bx, @@y
	Driver@	DEV_MOVE
	mov	ax, @@xradius
	mov	bx, @@yradius
	Driver@	DEV_FILLED_ELLIPSE
	mov	ax, 0			; the outline
	mov	bx, 360
	mov	cx, @@xradius
	mov	dx, @@yradius
	Driver@	DEV_ARC
	Leave@
_fillellipse	ENDP

; void far sector(int x, int y, int start, int stop, int xradius, int yradius)
_sector	PROC	FAR
@@x		equ	word ptr [bp+6]
@@y		equ	word ptr [bp+8]
@@start		equ	word ptr [bp+0Ah]
@@stop		equ	word ptr [bp+0Ch]
@@xradius	equ	word ptr [bp+0Eh]
@@yradius	equ	word ptr [bp+010h]
	Enter@
	mov	ax, @@x
	mov	bx, @@y
	Driver@	DEV_MOVE
	mov	ax, @@start
	mov	bx, @@stop
	mov	cx, @@xradius
	mov	dx, @@yradius
	Driver@	DEV_PIESLICE
	Leave@
_sector	ENDP

; void far getarccoords(struct arccoordstype far *coords)
_getarccoords	PROC	FAR
@@coords	equ	dword ptr [bp+6]
	Enter@
	push	ds
	mov	ax, 0FFFFh		; where are they?
	Driver@	DEV_ARC
	mov	si, bx
	push	es
	pop	ds
	les	di, @@coords
	cld
	mov	cx, 6
	rep	movsw
	pop	ds
	Leave@
_getarccoords	ENDP

; void far setcolor(int color)
_setcolor	PROC	FAR
@@color		equ	byte ptr [bp+6]
	Enter@
	mov	al, @@color
	mov	__drawcolor, al
	mov	ah, __fillcolor
	Driver@	DEV_COLOR
	Leave@
_setcolor	ENDP

; int far getmaxcolor(void)
_getmaxcolor	PROC	FAR
	Enter@
	xor	al, al
	Driver@	DEV_COLOR_QUERY
	mov	ax, cx
	Leave@
_getmaxcolor	ENDP

; int far getpalettesize(void)
_getpalettesize	PROC	FAR
	Enter@
	xor	al, al
	Driver@	DEV_COLOR_QUERY
	mov	ax, bx
	Leave@
_getpalettesize	ENDP

; struct palettetype far *far getdefaultpalette(void)
_getdefaultpalette	PROC	FAR
	Enter@
	mov	al, 1
	Driver@	DEV_COLOR_QUERY
	mov	dx, es
	mov	ax, bx
	Leave@
_getdefaultpalette	ENDP

; char far *far __gr_getmodename(int mode)
__gr_getmodename	PROC	FAR
@@mode		equ	word ptr [bp+6]
	Enter@
	mov	al, 2
	mov	cx, @@mode
	Driver@	DEV_INSTALL
	mov	dx, es
	mov	ax, bx
	inc	ax			; over the length
	Leave@
__gr_getmodename	ENDP

; int far getmaxmode(void)
_getmaxmode	PROC	FAR
	Enter@
	mov	al, 1
	Driver@	DEV_INSTALL
	mov	ax, cx
	dec	ax
	Leave@
_getmaxmode	ENDP

; void far __gr_setbkcolor(int color)
__gr_setbkcolor	PROC	FAR
@@color		equ	byte ptr [bp+6]
	Enter@
	mov	bl, @@color
	xor	bh, bh
	mov	ax, 0FFFFh
	Driver@	DEV_PALETTE
	Leave@
__gr_setbkcolor	ENDP

; void far setrgbpalette(int number, int red, int green, int blue)
_setrgbpalette	PROC	FAR
@@number	equ	word ptr [bp+6]
@@red		equ	word ptr [bp+8]
@@green		equ	word ptr [bp+0Ah]
@@blue		equ	word ptr [bp+0Ch]
	Enter@
	mov	ax, @@number
	or	ah, 80h
	mov	bx, @@red
	mov	cx, @@green
	mov	dx, @@blue
	Driver@	DEV_PALETTE
	Leave@
_setrgbpalette	ENDP

; void far __gr_setpalette(int number, int color)
__gr_setpalette	PROC	FAR
@@number	equ	word ptr [bp+6]
@@color		equ	word ptr [bp+8]
	Enter@
	mov	ax, @@number
	xor	ah, ah
	mov	bx, @@color
	Driver@	DEV_PALETTE
	Leave@
__gr_setpalette	ENDP

; void far __gr_setallpalette(struct palettetype far *palette)
__gr_setallpalette	PROC	FAR
@@palette	equ	dword ptr [bp+6]
	Enter@
	les	bx, @@palette
	inc	bx			; over the size
	Driver@	DEV_ALLPALETTE
	Leave@
__gr_setallpalette	ENDP

; void far __gr_setlinestyle(int style, unsigned pattern, int thickness)
__gr_setlinestyle	PROC	FAR
@@style		equ	word ptr [bp+6]
@@pattern	equ	word ptr [bp+8]
@@thickness	equ	byte ptr [bp+0Ah]
	Enter@
	mov	ax, @@style
	mov	__linestyle, al
	mov	bx, @@pattern
	mov	cl, @@thickness
	mov	thickness, cl
	xor	ch, ch
	Driver@	DEV_LINESTYLE
	Leave@
__gr_setlinestyle	ENDP

; void far floodfill(int x, int y, int border): with the stack at the end of the driver's work memory.
_floodfill	PROC	FAR
@@x		equ	word ptr [bp+6]
@@y		equ	word ptr [bp+8]
@@border	equ	word ptr [bp+0Ah]
	Enter@
	mov	ax, @@x
	mov	bx, @@y
	mov	cx, @@border
	les	si, dword ptr deviceTable
	mov	di, word ptr es:[si].diBuffer
	mov	dx, word ptr es:[si].diBuffer+2
	add	di, es:[si].diBufferSize
	sub	di, 2
	cli
	xchg	sp, di
	mov	bp, ss
	mov	ss, dx
	sti
	push	di
	push	bp
	Driver@	DEV_FLOODFILL
	pop	bx
	pop	ax
	cli
	mov	ss, bx
	mov	sp, ax
	sti
	Leave@
_floodfill	ENDP

; void far __gr_setfillstyle(int style, int color)
__gr_setfillstyle	PROC	FAR
@@style		equ	byte ptr [bp+6]
@@color		equ	byte ptr [bp+8]
	Enter@
	mov	ah, @@color
	mov	__fillcolor, ah
	mov	al, __drawcolor
	Driver@	DEV_COLOR
	mov	al, @@style
	mov	__fillstyle, al
	mov	ah, al
	Driver@	DEV_FILLSTYLE
	Leave@
__gr_setfillstyle	ENDP

; void far outtextxy(int x, int y, char far *text)
_outtextxy	PROC	FAR
@@x		equ	word ptr [bp+6]
@@y		equ	word ptr [bp+8]
@@text		equ	dword ptr [bp+0Ah]
	Enter@
	mov	ax, @@x
	mov	bx, @@y
	Driver@	DEV_MOVE
	les	bx, @@text
	mov	di, bx			; CX = its length
	xor	al, al
	mov	cx, 0FFFFh
	cld
	repne	scasb
	mov	cx, di
	sub	cx, bx
	dec	cx
	Driver@	DEV_TEXT
	Leave@
_outtextxy	ENDP

; void far __gr_settextstyle(int font, int direction, int size)
__gr_settextstyle	PROC	FAR
@@font		equ	byte ptr [bp+6]
@@direction	equ	byte ptr [bp+8]
@@size		equ	byte ptr [bp+0Ah]
	Enter@
	les	bx, dword ptr __StatOfs
	mov	bx, word ptr es:[bx].dsCharWidth
	and	bx, 7F7Fh
	mov	dl, @@size
	mov	al, bh
	mul	dl
	mov	cx, ax
	mov	al, bl
	mul	dl
	mov	bx, ax
	mov	al, @@font
	mov	ah, @@direction
	and	al, al
	jz	@@call			; the built-in font: BX and CX = the size in pixels
	les	di, dword ptr __StatOfs
	cmp	es:[di].dsDevice, 3
	je	@@call
	mov	cl, dl			; a font from a file: the size as it is
	xor	ch, ch
	mov	bx, cx
	mov	dx, __FON_ADD+2
@@call:
	Driver@	DEV_TEXTSTYLE
	Leave@
__gr_settextstyle	ENDP

; void far __gr_setusercharsize(int multx, int divx, int multy, int divy)
__gr_setusercharsize	PROC	FAR
@@multX		equ	word ptr [bp+6]
@@divX		equ	word ptr [bp+8]
@@multY		equ	word ptr [bp+0Ah]
@@divY		equ	word ptr [bp+0Ch]
	Enter@
	mov	ax, @@multX
	mov	bx, @@divX
	mov	cx, @@multY
	mov	dx, @@divY
	or	ah, 80h
	Driver@	DEV_TEXTSTYLE
	Leave@
__gr_setusercharsize	ENDP

; int far textwidth(char far *text)
_textwidth	PROC	FAR
@@text		equ	dword ptr [bp+6]
	Enter@
	les	bx, @@text
	mov	di, bx			; CX = its length
	xor	al, al
	mov	cx, 0FFFFh
	cld
	repne	scasb
	mov	cx, di
	sub	cx, bx
	dec	cx
	Driver@	DEV_TEXTSIZE
	mov	ax, bx
	Leave@
_textwidth	ENDP

letter	db	'M', 0

; int far __gr_textheight(void)
__gr_textheight	PROC	FAR
	Enter@
	mov	cx, 1
	push	cs
	pop	es
	mov	bx, offset letter
	Driver@	DEV_TEXTSIZE
	mov	ax, cx
	Leave@
__gr_textheight	ENDP

; unsigned far getpixel(int x, int y)
_getpixel	PROC	FAR
@@x		equ	word ptr [bp+6]
@@y		equ	word ptr [bp+8]
	Enter@
	mov	ax, @@x
	mov	bx, @@y
	Driver@	DEV_GETPIXEL
	xor	ah, ah
	mov	al, dl
	Leave@
_getpixel	ENDP

; void far putpixel(int x, int y, int color)
_putpixel	PROC	FAR
@@x		equ	word ptr [bp+6]
@@y		equ	word ptr [bp+8]
@@color		equ	byte ptr [bp+0Ah]
	Enter@
	mov	ax, @@x
	mov	bx, @@y
	mov	dl, @@color
	Driver@	DEV_PUTPIXEL
	Leave@
_putpixel	ENDP

; void far getimage(int left, int top, int right, int bottom, void far *image)
_getimage	PROC	FAR
@@left		equ	word ptr [bp+6]
@@top		equ	word ptr [bp+8]
@@right		equ	word ptr [bp+0Ah]
@@bottom	equ	word ptr [bp+0Ch]
@@image		equ	dword ptr [bp+0Eh]
	Enter@
	les	bx, @@image
	mov	cx, @@left
	mov	dx, @@top
	mov	si, @@right
	mov	di, @@bottom
	cmp	cx, si
	jb	@@x_order
	xchg	si, cx
@@x_order:
	cmp	dx, di
	jb	@@y_order
	xchg	di, dx
@@y_order:
	sub	si, cx			; the image starts with its width and height, less 1
	mov	es:[bx], si
	sub	di, dx
	mov	es:[bx+2], di
	Driver@	DEV_SAVEBITMAP
	Leave@
_getimage	ENDP

; void far __gr_putimage(int left, int top, void far *image, int op)
__gr_putimage	PROC	FAR
@@left		equ	word ptr [bp+6]
@@top		equ	word ptr [bp+8]
@@image		equ	dword ptr [bp+0Ah]
@@op		equ	byte ptr [bp+0Eh]
	Enter@
	les	bx, @@image
	mov	cx, @@left
	mov	dx, @@top
	mov	al, @@op
	Driver@	DEV_RESTOREBITMAP
	Leave@
__gr_putimage	ENDP

; by card, DETECT to PC3270 (and 3 more without a name in graphics.h): the driver's number, the mode to
; use when the card was found, and the highest mode that a program can ask for.
drivers		db	0, 0, 0, 1, 1, 1, 2, 3, 4, 1, 5, 6, 7, -1
bestModes	db	0, 4, 5, 1, 0, 0, 0, 0, 5, 2, 0, 0, 0, 0
highestModes	db	0, 4, 5, 1, 1, 0, 1, 0, 5, 2, 0, 0, 0, 7Fh

; sets driver, card, mode and highestMode for the card that is there.
findCard	PROC	NEAR
	mov	driver, -1
	mov	card, -1
	mov	mode, 0
	call	probe
	mov	bl, card
	cmp	bl, -1
	je	@@end
	xor	bh, bh
	mov	al, cs:drivers[bx]
	mov	driver, al
	mov	al, cs:bestModes[bx]
	mov	mode, al
	mov	al, cs:highestModes[bx]
	mov	highestMode, al
@@end:
	ret
findCard	ENDP

; sets card.
probe	PROC	NEAR
	mov	ah, 0Fh			; the display in use
	int	10h
	cmp	al, 7
	je	@@monochrome
	call	probe8514
	jnc	@@not_8514
	mov	card, IBM8514
	ret
@@not_8514:
	call	probeEGA
	jnc	@@not_EGA
@@which_EGA:
	call	setEGA
	ret
@@not_EGA:
	call	probe3270
	and	ax, ax
	jz	@@CGA
	mov	card, PC3270
	ret
@@CGA:
	mov	card, CGA
	call	probeVGA
	jnc	@@end
	mov	card, MCGA		; the VGA's BIOS functions, but not the EGA's
@@end:
	ret
@@monochrome:
	call	probeEGA
	jc	@@which_EGA
	call	probeHercules
	and	al, al
	jz	@@not_Hercules
	mov	card, HERCMONO
	ret
@@not_Hercules:				; is there a CGA besides?
	mov	si, 0B800h
	mov	es, si
	xor	si, si
	mov	ax, es:[si]
	not	ax
	not	word ptr es:[si]	; bug: not put back
	nop
	nop
	cmp	ax, es:[si]
	jne	@@none
	mov	card, CGA
@@none:
	ret
probe	ENDP

; carry set: there is an EGA or a VGA, with its memory's size in BL (0: 64K) and its switches in CL. BH = 1:
; with a monochrome display.
probeEGA	PROC	NEAR
	mov	ax, 1200h
	mov	bl, 10h
	mov	bh, 0FFh
	mov	cl, 0Fh
	int	10h
	cmp	cl, 0Ch			; what no EGA answers
	jge	@@no
	cmp	bh, 1
	jg	@@no
	cmp	bl, 3
	jg	@@no
	stc
	ret
@@no:
	clc
	ret
probeEGA	ENDP

; sets card from what probeEGA found.
setEGA	PROC	NEAR
	mov	card, EGA64
	cmp	bh, 1
	je	@@monochrome
	call	checkSwitches
	jc	@@end
	and	bl, bl
	jz	@@end
	mov	card, EGA
	call	probeVGA
	jc	@@VGA
	mov	bx, 0C000h		; or a Zenith Z-449 card, by its BIOS
	mov	es, bx
	mov	bx, 39h
	cmp	word ptr es:[bx], '4Z'
	jne	@@end
	cmp	word ptr es:[bx+2], '94'
	jne	@@end
@@VGA:
	mov	card, VGA
@@end:
	ret
@@monochrome:
	mov	card, EGAMONO
	ret
setEGA	ENDP

; carry set: the EGA's switches CL are 0, 1, 6 or 7.
checkSwitches	PROC	NEAR
	cmp	cl, 2
	jb	@@end
	cmp	cl, 6
	cmc
	jnc	@@end
	cmp	cl, 8
@@end:
	ret
checkSwitches	ENDP

; carry set: the display in use is a VGA's or an MCGA's.
probeVGA	PROC	NEAR
	mov	ax, 1A00h		; the display combination: BL = the one in use
	int	10h
	cmp	al, 1Ah
	jne	@@no
	cmp	bl, 7
	je	@@yes
	cmp	bl, 8
	je	@@yes
	cmp	bl, 0Bh
	jb	@@no
	cmp	bl, 0Ch
	ja	@@no
@@yes:
	stc
	ret
@@no:
	clc
	ret
probeVGA	ENDP

; carry set: there is an 8514. This is never so: a program has to ask for the 8514 itself.
probe8514	PROC	NEAR
	xor	al, al
	ret
probe8514	ENDP

; AL = 1: there is a Hercules card, 2: a Hercules Plus, 0: neither. The status port's bit 7, the vertical
; retrace, only changes on these.
probeHercules	PROC	NEAR
	mov	dx, 3BAh
	xor	bl, bl
	in	al, dx
	and	al, 80h
	mov	ah, al
	mov	cx, 8000h
@@retrace:
	in	al, dx
	and	al, 80h
	cmp	al, ah
	je	@@same
	inc	bl
	cmp	bl, 10
	jae	@@found
@@same:
	loop	@@retrace
	xor	al, al
	ret
@@found:
	mov	cx, 8000h
@@identify:
	in	al, dx
	and	al, 30h
	cmp	al, 10h
	jne	@@plain
	loop	@@identify
	mov	al, 2
	ret
@@plain:
	mov	al, 1
	ret
probeHercules	ENDP

; AX = 1: this is an IBM 3270 PC that can show graphics; else 0.
probe3270	PROC	NEAR
	mov	al, 6
	xor	cx, cx
	xor	dx, dx
	mov	ah, 30h			; the 3270 control program's: CX:DX = its information
	int	10h
	mov	ax, cx
	or	ax, dx
	jz	@@no
	push	ds
	mov	ds, cx
	mov	bx, dx
	mov	al, [bx+2]
	pop	ds
	or	al, al
	jz	@@check_port
	cmp	al, 2
	jne	@@no
@@check_port:
	mov	dx, 188h
	in	al, dx
	test	al, 4
	jz	@@no
	mov	ax, 1
	ret
@@no:
	xor	ax, ax
	ret
probe3270	ENDP
BGI_CODE	ENDS
	END
