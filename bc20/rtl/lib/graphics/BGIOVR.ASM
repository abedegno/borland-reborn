; opts: /T /MX
; library: GRAPHICS
; models: s
; BGIOVR.ASM: what stands between GRAPHC and the .BGI driver. GRAPH calls __GRP_ovr with a function number of the
; driver interface in SI. The code here does the viewport, clipping, stroked fonts and polygons itself, and hands
; the rest to the driver with the same number in SI. A driver can also call back for a function that it does not
; do: install puts a far call to forDriver in the driver for that. Those are done here out of lines and bars.
; status: same link: the library's data records are 1024 bytes each, without LIDATA.
;
; This is a program of its own: a header of 32 bytes, then an image that is loaded on a paragraph and that has
; its own offsets, from `image` on. match: Borland's module has these offsets as plain numbers without fixups, so
; every variable's name below is its distance from `image`, for use as ds:[name] while DS = the image's segment.
	LOCALS
IFDEF TC101
BGI_CODE	equ	<_TEXT>
ELSE
BGI_CODE	equ	<_BGI_TEXT>
ENDIF

; SI for the driver
DRV_INIT	equ	2		; (and 0 is install)
DRV_MOVE	equ	8
DRV_DRAW	equ	0Ah
DRV_VECT	equ	0Ch		; a line from AX, BX to CX, DX
DRV_POLY	equ	0Eh
DRV_PATBAR	equ	12h		; a bar without outline
DRV_ARC		equ	14h
DRV_COLOR	equ	1Eh		; AL = for lines, AH = to fill with
DRV_FILLSTYLE	equ	20h
DRV_LINESTYLE	equ	22h
DRV_TEXTSTYLE	equ	24h
DRV_TEXT	equ	26h
DRV_FLOODFILL	equ	2Ch
DRV_PUTPIX	equ	30h
DRV_BITMAPUTIL	equ	32h		; ES:BX = a table of far procedures' offsets

; the driver's status table
ST_MAX_X	equ	2
ST_MAX_Y	equ	4
ST_X_SIZE	equ	0Ah		; of the screen, in thousandths of an inch
ST_Y_SIZE	equ	0Ch

GR_NO_SCAN_MEM	equ	-6		; graphresult's numbers
GR_NO_FLOOD_MEM	equ	-7
FINE_Y		equ	180		; dots per inch from which on lines are drawn thicker

; polygonMode's AX
POLY_RECORD	equ	0		; from now on lines go to the caller's buffer
POLY_OUTLINE	equ	1		; stop, and draw what is in the buffer
POLY_FILL_LINES	equ	2		; stop, fill it and draw it
POLY_FILL	equ	3		; stop, fill it
POLY_POINTS	equ	4		; from now on only the ends of lines are drawn
POLY_NORMAL	equ	5		; stop

; recording
REC_OFF		equ	0
REC_ON		equ	1
REC_POINTS	equ	2

; in place of an x coordinate in the buffer: with y = POLY_END the end, with y = POLY_NEXT another figure follows
POLY_BREAK	equ	80h		; its high byte
POLY_END	equ	8000h
POLY_NEXT	equ	8001h

FONT_LINES	equ	2Bh		; '+', the first byte of a stroked font
FONT_HEADER	equ	10h		; the size of its header; the offsets of the characters come next

INSN_CALL_FAR	equ	9Ah

BGI_CODE	SEGMENT PARA PUBLIC 'CODE'
	ASSUME	CS:BGI_CODE, DS:NOTHING, ES:NOTHING
	PUBLIC	__GRP_ovr

__GRP_ovr	LABEL	FAR
		dw	image - __GRP_ovr	; where the image is,
		dw	imageEnd - image	; its size,
		dw	0Eh dup (0)		; and the rest of the header

image	LABEL	BYTE

; SI = the function. The other registers are its arguments
entry	PROC	FAR
	push	ds
	push	cs
	pop	ds
	push	si
	db	0FFh, 94h		; call word ptr [si+functions]. match: with a word as displacement, where
	dw	functions		; TASM takes a byte
	pop	si
	pop	ds
	jmp	dword ptr cs:[driver]	; the function returned: the driver does it (too)
	nop
entry	ENDP

		db	20h, 20h, 0		; match: not used
; for entry, by the function. toDriver: only the driver does it
functions	equ	$ - image
		dw	doInstall - image	; 00h: install
		dw	doInit - image		; 02h: init
		dw	toDriver - image	; 04h: clear
		dw	toDriver - image	; 06h: post
		dw	doMove - image		; 08h: move
		dw	doDraw - image		; 0Ah: draw
		dw	doLine - image		; 0Ch: line
		dw	doPolygon - image	; 0Eh: poly
		dw	addView - image		; 10h: bar3d
		dw	doPatternBar - image	; 12h: bar
		dw	doArc - image		; 14h: arc
		dw	toDriver - image	; 16h: pieslice
		dw	toDriver - image	; 18h: fillellipse
		dw	toDriver - image	; 1Ah: palette
		dw	toDriver - image	; 1Ch: allpalette
		dw	forDriverColor - image	; 1Eh: color
		dw	doFillStyle - image	; 20h: fillstyle
		dw	doLineStyle - image	; 22h: linestyle
		dw	doTextStyle - image	; 24h: textstyle
		dw	doText - image		; 26h: outtext
		dw	doTextSize - image	; 28h: textsize
		dw	doJustify - image	; 2Ah: settextjustify
		dw	doFloodFill - image	; 2Ch: floodfill
		dw	addView - image		; 2Eh: getpixel
		dw	doPutPixel - image	; 30h: putpixel
		dw	toDriver - image	; 32h: bitmaputil
		dw	addViewCD - image	; 34h: savebitmap
		dw	addViewCD - image	; 36h: restorebitmap
		dw	doSetClip - image	; 38h: setclip
		dw	toDriver - image	; 3Ah: color_query
		dw	alsoToDriver - image	; 3Ch
		dw	justToCaller - image	; 3Eh
		dw	toDriver - image	; 40h
		dw	toDriver - image	; 42h
		dw	toDriver - image	; 44h
		dw	toDriver - image	; 46h
		dw	toDriver - image	; 48h
		dw	toDriver - image	; 4Ah
		dw	toDriver - image	; 4Ch
		dw	toDriver - image	; 4Eh
		dw	toDriver - image	; 50h
		dw	toDriver - image	; 52h
		dw	toDriver - image	; 54h
		dw	toDriver - image	; 56h
		dw	toDriver - image	; 58h
		dw	toDriver - image	; 5Ah
device		equ	$ - image
		db	0			; what install got: always 0, though there is code for other values
driver		equ	$ - image
		dd	0			; the driver's entry
statusTable	equ	$ - image
		dd	0			; what it returned from install
resultPointer	equ	$ - image
		dd	0			; graphresult's variable
textMode	equ	$ - image
		db	0			; match: always 0. 3 would mean no stroked fonts
maxX		equ	$ - image
		dw	0
maxY		equ	$ - image
		dw	0
aspect		equ	$ - image
		dw	2710h			; 10000 times the width of a dot by its height
lineState	equ	$ - image
		db	0			; clipLine: 1 not cut, 2 cut, 0 nothing left
viewX		equ	$ - image
		dw	0
viewY		equ	$ - image
		dw	0
clipLeft	equ	$ - image
		dw	0
clipTop		equ	$ - image
		dw	0
clipRight	equ	$ - image
		dw	800h
clipBottom	equ	$ - image
		dw	800h
fillStyle	equ	$ - image
		dw	1			; the pattern, and its color
turned		equ	$ - image
		db	0			; match: always 0. Else the device is on its side
arcAngle	equ	$ - image
		dw	0			; from the start to the end of the arc, in degrees
xDensity	equ	$ - image
		dw	64h			; dots per inch
yDensity	equ	$ - image
		dw	64h
strokedFont	equ	$ - image
		db	0			; not 0: the font in use is one
color		equ	$ - image
		dw	1			; for lines, and for filling
		dw	0
lineStyle	equ	$ - image
		db	0
lineWidth	equ	$ - image
		db	1
		db	0
linePattern	equ	$ - image
		dw	0

; jumped to by a function that has done it all: drops its return address and SI, and returns to entry's caller
toCaller:
	pop	si
	pop	si
	pop	ds
	retf
toDriver:
	ret
alsoToDriver:
	ret

; 0Eh: AX = POLY_..
doPolygon:
	call	polygonMode
	jmp	toCaller
justToCaller:
	jmp	toCaller

; 38h: the viewport is AX, BX to CX, DX. AH's highest bit: do not clip at its edges
doSetClip	PROC	NEAR
	push	ax
	mov	word ptr ds:[viewX], 0
	mov	word ptr ds:[viewY], 0
	and	ah, 7Fh			; put them in order
	cmp	ax, cx
	jb	@@1
	xchg	cx, ax
@@1:
	cmp	bx, dx
	jb	@@ordered
	xchg	bx, dx
@@ordered:
	and	ax, ax
	js	@@bad
	and	bx, bx
	js	@@bad
	mov	ds:[viewX], ax
	mov	ds:[viewY], bx
	call	setClip
	pop	ax
	and	ah, ah
	jns	@@done
	call	clipToScreen
@@done:
	ret
@@bad:
	pop	ax
clipToScreen:
	xor	ax, ax
	mov	bx, ax
	mov	cx, ds:[maxX]
	mov	dx, ds:[maxY]
setClip:
	mov	ds:[clipLeft], ax
	mov	ds:[clipTop], bx
	mov	ds:[clipRight], cx
	mov	ds:[clipBottom], dx
	ret
doSetClip	ENDP

; 08h: the current position is AX, BX in the viewport
doMove	PROC	NEAR
	call	addView
	mov	ds:[currentX], ax
	mov	ds:[currentY], bx
	ret
doMove	ENDP

; 0Ah: a line from the current position to AX, BX
doDraw	PROC	NEAR
	mov	cx, ds:[currentX]
	mov	dx, ds:[currentY]
	call	doMove
	push	ax
	push	bx
	call	drawWideLine
	pop	bx
	pop	ax
	mov	si, DRV_MOVE
	call	dword ptr ds:[driver]
	jmp	toCaller
doDraw	ENDP

; 2Ch: from the point AX, BX
doFloodFill	PROC	NEAR
	call	addView
	call	pointInside
	jae	toCaller2
	mov	si, DRV_FLOODFILL
	call	dword ptr ds:[driver]
	cmp	al, 0FFh		; the driver has no room
	jne	toCaller2
	les	bx, ds:[resultPointer]
	mov	word ptr es:[bx], GR_NO_FLOOD_MEM
toCaller2:
	jmp	toCaller
doFloodFill	ENDP

; 30h: the point AX, BX, only if it is in the clipping rectangle
doPutPixel	PROC	NEAR
	call	addView
	call	pointInside
	jae	toCaller2
	ret
doPutPixel	ENDP

; AX, BX = that point of the viewport on the screen. This does all of 2Eh, get a pixel
addView	PROC	NEAR
	add	ax, ds:[viewX]
	add	bx, ds:[viewY]
	ret
addView	ENDP

; 0Ch: a line from AX, BX to CX, DX
doLine	PROC	NEAR
	call	addView2
	call	drawWideLine
	jmp	toCaller
doLine	ENDP

; the same for two points
addView2	PROC	NEAR
	call	addView
addViewCD:
	xchg	cx, ax			; only for CX, DX. This does all of 34h and 36h, save and restore a bitmap at that point
	xchg	bx, dx
	call	addView
	xchg	cx, ax
	xchg	bx, dx
	ret
addView2	ENDP

; 12h: a bar without outline
doPatternBar	PROC	NEAR
	call	addView2
	call	clipBar
	jae	toCaller2
	ret
doPatternBar	ENDP

; 14h: AX, BX = the angles, CX, DX = the radii. AX = -1: ES:BX = where the last one was
doArc	PROC	NEAR
	cmp	ax, 0FFFFh
	je	@@where
	push	word ptr ds:[currentX]
	push	word ptr ds:[currentY]
	mov	si, DRV_ARC
	call	dword ptr ds:[driver]
	pop	word ptr ds:[currentY]
	pop	word ptr ds:[currentX]
	jmp	toCaller
@@where:
	push	cs
	pop	es
	mov	bx, offset arcX
	jmp	toCaller
doArc	ENDP

; 26h: the CX characters at ES:BX
doText	PROC	NEAR
	call	writeText
	jmp	toCaller
doText	ENDP

; 28h: BX, CX = the size of the CX characters at ES:BX
doTextSize	PROC	NEAR
	cmp	byte ptr ds:[strokedFont], 0
	je	@@bitmap
	call	textSize
	jmp	toCaller
@@bitmap:
	cmp	byte ptr ds:[device], 0
	je	@@driver
	mov	ax, cx
	mul	word ptr ds:[charWidth]
	mov	bx, ax
	mov	cx, ds:[charHeight]
	jmp	toCaller
@@driver:
	ret
doTextSize	ENDP

; 2Ah: AH = horizontal, AL = vertical
doJustify	PROC	NEAR
	mov	ds:[textJustify], ah
	mov	ds:[textJustify+1], al
	jmp	toCaller
doJustify	ENDP

; 00h: ES:BX = the driver's entry, AL = 0. Any other AL goes on to the driver there is
doInstall	PROC	NEAR
	and	al, al
	jz	@@take
	ret
@@take:
	mov	byte ptr ds:[turned], 0
	mov	byte ptr ds:[textMode], 0
	mov	ds:[driver], bx
	mov	ds:[driver+2], es
	mov	ds:[device], al
	xor	ax, ax
	mov	si, ax
	call	dword ptr ds:[driver]	; ES:BX = its status table
	mov	ds:[statusTable], bx
	mov	ds:[statusTable+2], es
	push	es
	push	bx
	les	di, ds:[driver]		; the driver gets a far call to forDriver 16 bytes after its entry
	add	di, 10h
	mov	al, INSN_CALL_FAR
	cld
	stosb
	mov	ax, forDriver - image
	stosw
	mov	ax, cs
	stosw
	les	si, cs:[statusTable]	; the screen's size in dots
	add	si, ST_MAX_X
	mov	ax, es:[si]
	mov	ds:[maxX], ax
	les	si, cs:[statusTable]
	add	si, ST_MAX_Y
	mov	ax, es:[si]
	mov	ds:[maxY], ax
	mov	ax, ds:[maxX]		; and its dots to an inch
	mov	cx, 3E8h
	mul	cx
	les	si, cs:[statusTable]
	add	si, ST_X_SIZE
	div	word ptr es:[si]
	inc	ax
	mov	ds:[xDensity], ax
	mov	ax, ds:[maxY]
	mul	cx
	les	si, cs:[statusTable]
	add	si, ST_Y_SIZE
	div	word ptr es:[si]
	inc	ax
	mov	ds:[yDensity], ax
	pop	bx
	pop	es
	jmp	toCaller
doInstall	ENDP

; 02h: ES:BX = GRAPHC's block for the driver
doInit	PROC	NEAR
	push	ax
	push	bx
	push	cx
	push	dx
	push	es
	mov	ax, es:[bx+0Ch]		; its buffer: polygons go there, from its second word on
	inc	ax
	inc	ax
	mov	ds:[polyBuffer], ax
	mov	ax, es:[bx+0Eh]
	mov	ds:[polyBuffer+2], ax
	mov	ax, es:[bx+10h]		; 4 bytes for each point, and 2 for the places where a scan line crosses
	xor	dx, dx
	mov	cx, 6
	div	cx
	mov	ds:[polyRoom], ax
	les	bx, es:[bx+1Ah]
	mov	ds:[resultPointer], bx
	mov	ds:[resultPointer+2], es
	pop	es
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	call	dword ptr ds:[driver]
	mov	byte ptr ds:[strokedFont], 0
	jmp	toCaller
doInit	ENDP

; 1Eh: AL = for lines, AH = to fill with
setColor	PROC	NEAR
	mov	ds:[color], ax
	mov	si, DRV_COLOR
	call	dword ptr ds:[driver]
	ret
setColor	ENDP

forDriverColor	PROC	NEAR
	mov	ds:[color], ax
	ret
forDriverColor	ENDP

; 20h: AL = the pattern, AH = its color
setFillStyle	PROC	NEAR
	mov	ds:[fillStyle], ax
	mov	si, DRV_FILLSTYLE
	call	dword ptr ds:[driver]
	ret
setFillStyle	ENDP

; the same, when it comes from GRAPHC. The user's own pattern, 0FFh, is known as 12 here
doFillStyle	PROC	NEAR
	cmp	al, 0FFh
	jne	@@known
	mov	word ptr ds:[fillStyle], 0C0Ch
	ret
@@known:
	mov	ds:[fillStyle], ax
	ret
doFillStyle	ENDP

; sets a solid line, of width 1 or 3
setLineSolid	PROC	NEAR
	xor	al, al
setLineType:
	mov	bx, ds:[linePattern]
	mov	cx, 1
	jmp	short setLineStyle
setLineThick:
	xor	al, al
	mov	cx, 3
setLineStyle:
	mov	ds:[lineStyle], al
	mov	ds:[lineWidth], cl
	mov	cx, 1
	mov	si, DRV_LINESTYLE
	call	dword ptr ds:[driver]
	ret
setLineSolid	ENDP

; 22h: AL = the style, CX = the width, BX = the user's pattern
doLineStyle	PROC	NEAR
	mov	ds:[lineStyle], al
	mov	ds:[lineWidth], cl
	mov	ds:[linePattern], bx
	ret
doLineStyle	ENDP

		dw	5 dup (0)
currentX	equ	$ - image
		dw	0			; the current position, on the screen
currentY	equ	$ - image
		dw	0
; what getarccoords gets
arcX		equ	$ - image
		dw	0
arcY		equ	$ - image
		dw	0
		dw	4 dup (0)		; its start and its end
; for bars and arcs:
radiusX		equ	$ - image
		dw	0			; or the bar's x at the current position
radiusY		equ	$ - image
		dw	0			; its y there
startX		equ	$ - image
		dw	0			; of the arc, from its middle; or the bar's other x
startY		equ	$ - image
		dw	0			; and other y
endX		equ	$ - image
		dw	0
endY		equ	$ - image
		dw	0
pointX		equ	$ - image
		dw	0
barX1		equ	radiusX
barY1		equ	radiusY
barX2		equ	startX
barY2		equ	startY
; for forDriver: the function and the procedure for it
emulated	equ	$ - image
		dw	10h, emulateBar3d - image	; bar3d
		dw	12h, emulateBar - image	; bar
		dw	20h, emulateFillStyle - image	; fillstyle
		dw	26h, drawStrokes - image	; outtext
		dw	24h, setTextStyle - image	; textstyle
		dw	28h, textSize - image	; textsize
		dw	16h, emulatePieSlice - image	; pieslice
		dw	18h, emulateEllipse - image	; fillellipse
		dw	0Eh, emulatePoly - image	; poly
		dw	14h, emulateArc - image	; arc
		dw	0

; a driver calls this for a function it does not do. SI = the function
forDriver	PROC	FAR
	push	ds
	push	cs
	pop	ds
	push	ax
	mov	di, si
	mov	si, emulated
@@next:
	lodsw
	and	ax, ax
	jz	@@unknown
	cmp	ax, di
	lodsw
	jne	@@next
	mov	di, ax
	pop	ax
	call	di
	pop	ds
	ret
@@unknown:
	pop	ax
	pop	ds
	ret
forDriver	ENDP

; moves to the current position again
moveAgain	PROC	NEAR
	mov	ax, ds:[currentX]
	mov	bx, ds:[currentY]
	jmp	short moveTo
moveAgain	ENDP

; match: nothing calls it
setPosition	PROC	NEAR
	mov	cs:[currentX], ax
	mov	cs:[currentY], bx
	ret
setPosition	ENDP

; the current position is AX, BX on the screen. While a polygon is recorded that is a point of it
moveTo	PROC	NEAR
	call	recordPoint
	jb	@@done
	mov	ds:[currentX], ax
	mov	ds:[currentY], bx
	mov	si, DRV_MOVE
	call	dword ptr ds:[driver]
@@done:
	ret
moveTo	ENDP

; match: nothing calls it
moveRelative	PROC	NEAR
	add	ax, ds:[currentX]
	add	bx, ds:[currentY]
	mov	ds:[currentX], ax
	mov	ds:[currentY], bx
	jmp	moveTo
moveRelative	ENDP

; match: nothing calls it
lineRelative	PROC	NEAR
	add	ax, ds:[currentX]
	add	bx, ds:[currentY]
	push	ax
	push	bx
	call	lineTo
	pop	bx
	pop	ax
	mov	ds:[currentX], ax
	mov	ds:[currentY], bx
	ret
lineRelative	ENDP

; a line from the current position to AX, BX
lineTo	PROC	NEAR
	call	recordPoint
	jb	@@done
	push	cx
	push	dx
	mov	cx, ax
	mov	dx, bx
	xchg	ax, ds:[currentX]
	xchg	bx, ds:[currentY]
	call	drawWideLine
	pop	dx
	pop	cx
@@done:
	ret
lineTo	ENDP

; fills AX, BX to CX, DX as far as it is in the clipping rectangle
patternBar	PROC	NEAR
	call	clipBar
	jae	@@done
	mov	si, DRV_PATBAR
	call	dword ptr ds:[driver]
@@done:
	ret
patternBar	ENDP

; for the driver: 20h. From now on areas are filled with lines
emulateFillStyle	PROC	NEAR
	mov	ds:[fillStyle], ax
	mov	byte ptr ds:[byLines], 0FFh
	ret
emulateFillStyle	ENDP

barCorners	equ	$ - image
		dw	24 dup (0)		; for emulateBar

; for the driver: 12h, a bar as a polygon of four corners
emulateBar	PROC	NEAR
	push	cs
	pop	es
	inc	bx
	inc	cx
	mov	di, bx
	mov	bx, barCorners
	mov	[bx], ax
	mov	[bx+2], di
	mov	[bx+4], ax
	mov	[bx+6], dx
	mov	[bx+8], cx
	mov	[bx+0Ah], dx
	mov	[bx+0Ch], cx
	mov	[bx+0Eh], di
	mov	[bx+10h], ax
	mov	[bx+12h], di
	mov	ax, POLY_END		; the end
	mov	[bx+14h], ax
	mov	[bx+16h], ax
	mov	ax, 6
	mov	cx, 8
	mov	si, DRV_POLY
	call	dword ptr ds:[driver]
	ret
emulateBar	ENDP

; a line from AX, BX to CX, DX with the current width
drawLine	PROC	NEAR
	call	recordPoint
	jb	@@done
drawWideLine:
	cmp	byte ptr ds:[lineWidth], 3
	jae	@@wide
drawThinLine:
	call	clipLine
	jae	@@done
	mov	si, DRV_VECT
	call	dword ptr ds:[driver]
@@done:
	ret
@@wide:
	call	drawOne			; three lines beside each other
	mov	di, ax
	sub	di, cx
	jns	@@dx_positive
	neg	di
@@dx_positive:
	mov	si, bx
	sub	si, dx
	jns	@@dy_positive
	neg	si
@@dy_positive:
	cmp	di, si
	mov	di, ds:[lineDistance]
	jae	@@flat
	sub	ax, di			; more high than wide: to the left and to the right
	sub	cx, di
	call	drawOne
	shl	di, 1
	add	ax, di
	add	cx, di
	jmp	short drawOne
@@flat:
	sub	bx, di
	sub	dx, di
	call	drawOne
	shl	di, 1
	add	bx, di
	add	dx, di
drawOne:
	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	call	drawThinLine
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
drawLine	ENDP

recording	equ	$ - image
		db	0			; REC_..
polyRoom	equ	$ - image
		dw	0			; the points for which there is room in the buffer
polyCount	equ	$ - image
		dw	0			; the points in it
polyBuffer	equ	$ - image
		dd	0
figureCount	equ	$ - image
		dw	0			; the points of this figure
firstX		equ	$ - image
		dw	0			; where it starts
firstY		equ	$ - image
		dw	0

; AX = one of POLY_.., or 6 and 7: outline or fill the CX points at ES:BX
polygonMode	PROC	NEAR
	cmp	al, 8
	jb	@@valid
	mov	al, 5
@@valid:
	xor	ah, ah
	shl	al, 1
	mov	di, ax
	jmp	word ptr [di+polyModes]
polygonMode	ENDP

; for polygonMode
polyModes	equ	$ - image
		dw	polyRecord - image	; POLY_RECORD
		dw	polyOutline - image	; POLY_OUTLINE
		dw	polyFillLines - image	; POLY_FILL_LINES
		dw	polyFill - image	; POLY_FILL
		dw	polyPoints - image	; POLY_POINTS
		dw	polyNormal - image	; POLY_NORMAL
		dw	polyOutlineArray - image
		dw	polyFillArray - image

polyRecord:
	mov	byte ptr ds:[recording], REC_ON
	mov	word ptr ds:[polyCount], 0
	mov	word ptr ds:[figureCount], 0
	ret

polyPoints:
	mov	byte ptr ds:[recording], REC_POINTS
	ret

polyOutlineArray:
	xor	al, al
	jmp	short polyArray
polyFillArray:
	mov	al, 0FFh
polyArray:
	jcxz	@@done
	push	ax
	push	es
	push	bx
	push	cx
	xor	ax, ax
	call	polygonMode
	pop	cx
	pop	di
	pop	es
@@point:
	call	nextPoint
	call	addView
	call	moveSaved
	and	cx, cx
	jnz	@@point
	pop	ax
	and	al, al
	mov	ax, POLY_OUTLINE
	je	@@finish
	les	bx, ds:[polyBuffer]	; fill: close it
	mov	ax, es:[bx]
	mov	bx, es:[bx+2]
	mov	word ptr ds:[figureCount], 0
	call	moveTo
	mov	ax, POLY_FILL		; outlined too unless the color is 0
	cmp	byte ptr ds:[color], 0
	je	@@finish
	dec	ax
@@finish:
	call	polygonMode
@@done:
	ret

polyOutline:
	call	endRecording
	jmp	short outlineRecorded

polyFill:
	call	endRecording
fillRecorded:
	mov	ax, ds:[polyCount]
	cmp	ax, ds:[polyRoom]
	jae	polyNormal
	cmp	ax, 4
	jb	polyNormal
	les	bx, ds:[polyBuffer]
	mov	cx, ds:[polyRoom]	; the driver gets the number of points in AX, and in CX for how many there is room
	mov	byte ptr ds:[recording], REC_OFF
	mov	si, DRV_POLY
	call	dword ptr ds:[driver]
polyNormal:
	mov	byte ptr ds:[recording], REC_OFF
	ret

endRecording	PROC	NEAR
	mov	ax, POLY_END
	mov	bx, ax
	call	moveTo
	mov	byte ptr ds:[recording], REC_OFF
	ret
endRecording	ENDP

polyFillLines:
	cmp	word ptr ds:[yDensity], FINE_Y
	jb	@@check
	mov	byte ptr ds:[byLines], 0FFh
@@check:
	cmp	byte ptr ds:[byLines], 0
	je	@@fill_first
	call	endRecording		; made of lines: draw the outline first
	call	outlineRecorded
	jmp	fillRecorded
@@fill_first:
	call	polyFill

outlineRecorded	PROC	NEAR
	mov	byte ptr ds:[recording], REC_OFF
	les	di, ds:[polyBuffer]
	mov	cx, ds:[polyCount]
	cmp	cx, ds:[polyRoom]
	jb	@@enough
	jmp	polyFull
@@enough:
	cmp	cx, 2
	jb	polyNormal
	push	word ptr ds:[currentX]
	push	word ptr ds:[currentY]
@@figure:
	call	moveToNext
@@next:
	call	nextPoint
	cmp	bh, POLY_BREAK
	jne	@@line
	and	bl, bl
	jz	@@done
	call	moveToNext
	and	cx, cx
	jnz	@@next
	jmp	short @@done
@@line:
	push	es
	push	di
	push	cx
	call	lineTo
	pop	cx
	pop	di
	pop	es
	and	cx, cx
	jnz	@@next
@@done:
	pop	word ptr ds:[currentY]
	pop	word ptr ds:[currentX]
	ret
outlineRecorded	ENDP

; moves to the next point at ES:DI
moveToNext	PROC	NEAR
	call	nextPoint
moveSaved:
	push	es
	push	di
	push	cx
	call	moveTo
	pop	cx
	pop	di
	pop	es
	ret
moveToNext	ENDP

; AX, BX = the next of the CX points at ES:DI. BX = POLY_END when there is none
nextPoint	PROC	NEAR
	mov	bx, POLY_END
	jcxz	@@done
	mov	ax, es:[di]
	inc	di
	inc	di
	mov	bx, es:[di]
	inc	di
	inc	di
	dec	cx
@@done:
	ret
nextPoint	ENDP

; match: nothing calls it
recordPointFar	PROC	NEAR
	push	ds
	push	cs
	pop	ds
	call	recordPoint
	pop	ds
	ret
recordPointFar	ENDP

; AX, BX = a point to which lines go. Carry clear: it is to be drawn; set: it has been kept, or drawn as a point
recordPoint	PROC	NEAR
	cmp	byte ptr ds:[recording], REC_OFF
	je	@@return
	cmp	byte ptr ds:[recording], REC_POINTS
	je	@@points
	cmp	word ptr ds:[figureCount], 0
	jne	@@not_first
	mov	ds:[firstX], ax
	mov	ds:[firstY], bx
	jmp	short @@add
@@points:
	mov	dl, ds:[color]
	call	pointInside
	jae	@@done
	mov	si, DRV_PUTPIX
	call	dword ptr ds:[driver]
@@done:
	ret
@@not_first:
	cmp	ax, ds:[firstX]
	jne	@@add
	cmp	bx, ds:[firstY]
	jne	@@add
	cmp	word ptr ds:[figureCount], 1 ; back at the start. A single point does not count
	je	@@kept
	call	@@add			; closed: another figure can follow
	mov	ax, POLY_NEXT
	mov	bx, ax
	call	@@add
	mov	word ptr ds:[figureCount], 0
	ret
@@add:
	inc	word ptr ds:[figureCount]
	mov	di, ds:[polyCount]
	cmp	di, ds:[polyRoom]
	jae	polyFull
	shl	di, 1
	shl	di, 1
	les	si, ds:[polyBuffer]
	add	di, si
	stosw
	mov	es:[di], bx
	inc	word ptr ds:[polyCount]
@@kept:
	stc
@@return:
	ret
polyFull:
	push	es
	push	bx
	les	bx, ds:[resultPointer]
	mov	word ptr es:[bx], GR_NO_SCAN_MEM
	pop	bx
	pop	es
	stc
	ret
recordPoint	ENDP

; for the driver: 10h, a bar from the current position to AX, BX, with a depth of CX and with a top if DX is not 0
emulateBar3d	PROC	NEAR
	push	cx
	push	dx
	mov	ds:[barX2], ax
	mov	ds:[barY2], bx
	mov	cx, ds:[currentX]
	mov	dx, ds:[currentY]
	mov	ds:[barX1], cx
	mov	ds:[barY1], dx
	call	barInside
	mov	ax, ds:[color]		; the front. match: barInside always says done, so it never gets the color for fills
	jb	@@outline
	xchg	ah, al
	mov	si, DRV_COLOR
	call	dword ptr ds:[driver]
@@outline:
	mov	bx, ds:[barY2]
	push	bx
	mov	ax, ds:[barX1]
	call	lineTo
	mov	ax, ds:[barX2]
	pop	bx
	push	ax
	call	lineTo
	pop	ax
	mov	bx, ds:[barY1]
	push	bx
	call	lineTo
	pop	bx
	mov	ax, ds:[barX1]
	call	lineTo
	mov	ax, ds:[barX2]
	mov	bx, ds:[barY1]
	push	ax
	call	moveTo
	pop	ax
	pop	dx
	pop	cx
	or	cx, cx			; and the sides
	jz	@@done
	push	dx
	mov	dx, cx
	mov	di, dx			; three quarters of the depth up
	shl	dx, 1
	add	dx, di
	shr	dx, 1
	shr	dx, 1
	cmp	byte ptr ds:[turned], 0
	je	@@right
	mov	cx, dx
	neg	cx			; to the left on a turned screen
	pop	di
	and	di, di
	jnz	@@with_top
	call	barTopTurned
	jmp	short @@done
@@with_top:
	push	di
@@right:
	add	ax, cx
	sub	bx, dx
	push	ax
	call	lineTo
	pop	ax
	mov	bx, ds:[barY2]
	sub	bx, dx
	push	bx
	call	lineTo
	pop	bx
	pop	di
	and	di, di
	jz	@@done
	call	barTop
@@done:
	mov	ax, ds:[color]
	mov	si, DRV_COLOR
	call	dword ptr ds:[driver]
	ret
emulateBar3d	ENDP

barTop	PROC	NEAR
	mov	ax, ds:[barX1]
	add	ax, cx
	call	lineTo
	mov	ax, ds:[barX1]
	mov	bx, ds:[barY2]
	push	bx
	call	lineTo
	pop	bx
	mov	ax, ds:[barX2]
	push	ax
	push	bx
	call	moveTo
	pop	bx
	pop	ax
	add	ax, cx
	sub	bx, dx
	jmp	lineTo
barTop	ENDP

barTopTurned	PROC	NEAR
	mov	ax, ds:[barX1]
	mov	bx, ds:[barY2]
	push	bx
	push	ax
	call	moveTo
	pop	ax
	pop	bx
	sub	bx, dx
	add	ax, cx
	push	bx
	call	lineTo
	mov	ax, ds:[barX2]
	add	ax, cx
	pop	bx
	jmp	lineTo
barTopTurned	ENDP

; fills the inside of the bar AX, BX to CX, DX. Carry set: done
barInside	PROC	NEAR
	cmp	ax, cx
	jl	@@x_ordered
	xchg	cx, ax
@@x_ordered:
	cmp	bx, dx
	jge	@@y_ordered
	xchg	bx, dx
@@y_ordered:
	inc	ax
	dec	cx
	dec	bx
	inc	dx
	call	patternBar
	stc
	ret
	clc				; match: nothing comes here
	ret
barInside	ENDP

sliceX		equ	$ - image
		dw	0			; where the whole arc of emulatePieSlice starts
sliceY		equ	$ - image
		dw	0
sliceStarted	equ	$ - image
		db	0			; these two are set
isSlice		equ	$ - image
		db	0FFh			; 0: an arc without the lines to the middle

; for the driver: 14h, from angle AX to BX around the current position, with the radii CX and DX
emulateArc	PROC	NEAR
	mov	byte ptr ds:[isSlice], 0
	call	keepArc
	cmp	byte ptr ds:[lineWidth], 3
	jae	@@by_lines
	mov	si, 4
	cmp	byte ptr ds:[byLines], 0
	jne	@@by_lines
	cmp	word ptr ds:[yDensity], FINE_Y
	jb	@@by_dots
@@by_lines:
	push	ax
	push	bx
	xor	al, al
	mov	cx, 1
	mov	si, DRV_LINESTYLE
	call	dword ptr ds:[driver]
	xor	ax, ax
	call	polygonMode
	pop	bx
	pop	ax
	call	pointArc
	call	finishArc
	mov	ax, POLY_OUTLINE
	call	polygonMode
	mov	al, ds:[lineStyle]
	mov	cx, 1
	mov	si, DRV_LINESTYLE
	call	dword ptr ds:[driver]
	ret
@@by_dots:
	call	arcPart
	call	finishArc
	mov	ax, POLY_NORMAL
	jmp	polygonMode
emulateArc	ENDP

; for the driver: 18h, a filled ellipse with the radii AX and BX
emulateEllipse	PROC	NEAR
	push	word ptr ds:[currentX]
	push	word ptr ds:[currentY]
	push	ax
	push	bx
	push	word ptr ds:[color]
	xor	di, di			; drawEllipse's arguments
	push	di
	mov	di, ds:[currentX]
	add	di, ax
	mov	si, ds:[currentY]
	push	di
	push	si
	push	di
	push	si
	call	drawEllipse
	ret
emulateEllipse	ENDP

; for the driver: 16h, as an arc, but filled and with lines to the middle
emulatePieSlice	PROC	NEAR
	mov	byte ptr ds:[isSlice], 0FFh
	cmp	byte ptr ds:[turned], 0
	je	@@radii
	xchg	cx, dx
@@radii:
	call	keepArc
	cmp	byte ptr ds:[byLines], 0
	jne	@@to_wide
	cmp	word ptr ds:[yDensity], FINE_Y
	jb	@@slow
@@to_wide:
	jmp	wideSlice
@@slow:
	xor	dx, dx
	mov	ds:[sliceStarted], dl
	mov	ds:[sliceX], dx
	mov	ds:[sliceY], dx
	mov	ds:[startX], dx
	mov	ds:[startY], dx
	mov	ds:[endX], dx
	mov	ds:[endY], dx
	call	normalizeAngles
@@quadrant:
	push	ax
	push	bx
	xor	dx, dx			; does it go on beyond this quadrant?
	mov	cx, 5Ah
	div	cx
	mov	di, ax
	mov	ax, bx
	xor	dx, dx
	div	cx
	cmp	ax, 4
	jb	@@last_quadrant
	mov	ax, 3
@@last_quadrant:
	mov	si, ax
	pop	bx
	pop	ax
	cmp	si, di
	je	@@same
	push	bx			; yes: up to the quadrant's end
	push	ax
	mov	ax, 5Ah
	inc	di
	mul	di
	mov	bx, ax
	pop	ax
	push	bx
	xor	si, si
	cmp	ax, bx
	pushf
	call	arcPart
	popf
	je	@@next_quadrant
	call	closePart
@@next_quadrant:
	pop	ax
	pop	bx
	jmp	@@quadrant
@@same:
	xor	si, si
	cmp	ax, bx
	pushf
	call	arcPart
	popf
	je	@@lines
	call	closePart
@@lines:
	mov	ax, ds:[currentX]
	mov	bx, ds:[currentY]
	mov	cx, ds:[sliceX]
	mov	ds:[startX], cx
	mov	dx, ds:[sliceY]
	mov	ds:[startY], dx
	cmp	byte ptr ds:[isSlice], 0
	je	@@done
	add	cx, ax
	add	dx, bx
	push	ax
	push	bx
	call	drawLine
	pop	bx
	pop	ax
	mov	cx, ds:[endX]
	mov	dx, ds:[endY]
	add	cx, ax
	add	dx, bx
	call	drawLine
@@done:
	call	finishArc
	ret
emulatePieSlice	ENDP

; notes the radii and the middle of an arc
keepArc	PROC	NEAR
	mov	ds:[radiusX], cx
	mov	ds:[radiusY], dx
	push	ax
	mov	ax, ds:[currentX]
	mov	ds:[arcX], ax
	mov	ax, ds:[currentY]
	mov	ds:[arcY], ax
	pop	ax
	ret
keepArc	ENDP

; the arc from AX to BX, SI = polygonMode for it. Notes where it starts and ends
arcPart	PROC	NEAR
	mov	cx, ds:[radiusX]
	mov	dx, ds:[radiusY]
	cmp	byte ptr ds:[turned], 0
	je	@@angles
	add	ax, 5Ah
	add	bx, 5Ah
@@angles:
	mov	di, bx
	sub	di, ax
	mov	ds:[arcAngle], di
	and	di, di
	jnz	@@not_empty
	jmp	keepStart
@@not_empty:
	push	word ptr ds:[currentX]
	push	word ptr ds:[currentY]
	push	cx
	push	dx
	push	word ptr ds:[color]
	mov	di, 0FFFFh
	push	di
	push	si
	push	bx
	push	bx
	push	ax
	push	ax
	call	circleX
	mov	ds:[startX], ax		; the start's x, and so on
	pop	ax
	call	circleY
	mov	ds:[startY], ax
	pop	ax
	call	circleX
	mov	ds:[endX], ax
	pop	ax
	call	circleY
	mov	ds:[endY], ax
	pop	si
	pop	si
	push	word ptr ds:[startX]
	push	word ptr ds:[startY]
	push	word ptr ds:[endX]
	push	ax
	mov	ax, si
	call	polygonMode
	mov	ax, ds:[startX]		; start = end: a whole ellipse from 350 degrees on, else a point
	cmp	ax, ds:[endX]
	jne	@@short
	mov	ax, ds:[startY]
	cmp	ax, ds:[endY]
	jne	@@short
	cmp	word ptr ds:[arcAngle], 15Eh
	jae	@@draw
	add	sp, 14h
	jmp	short @@point_only
@@short:
	cmp	word ptr ds:[arcAngle], 2
	jae	@@draw
	add	sp, 14h
@@point_only:
	mov	ax, ds:[endX]
	mov	bx, ds:[endY]
	add	ax, ds:[currentX]
	add	bx, ds:[currentY]
	jmp	moveTo
@@draw:
	call	drawEllipse
	ret
arcPart	ENDP

; ends the arc of a part: a pie slice's is made a polygon with the middle as a corner
closePart	PROC	NEAR
	cmp	byte ptr ds:[isSlice], 0
	jne	@@slice
	mov	ax, POLY_OUTLINE
	call	polygonMode
	jmp	short keepStart
@@slice:
	call	moveAgain
	les	bx, ds:[polyBuffer]
	mov	ax, es:[bx]
	mov	bx, es:[bx+2]
	mov	word ptr ds:[figureCount], 0
	call	moveTo
	mov	ax, POLY_FILL
	call	polygonMode
	mov	ax, ds:[polyCount]
	sub	ax, 3
	jb	keepStart
	mov	ds:[polyCount], ax
	call	outlineRecorded
keepStart:
	cmp	byte ptr ds:[sliceStarted], 0
	jne	@@done
	mov	byte ptr ds:[sliceStarted], 0FFh
	mov	ax, ds:[startX]
	mov	ds:[sliceX], ax
	mov	ax, ds:[startY]
	mov	ds:[sliceY], ax
@@done:
	ret
closePart	ENDP

; (angle): AX = its x, from the middle. The argument stays on the stack
circleX	PROC	NEAR
	pop	di
	call	cosine
	mov	cx, ds:[radiusX]
	call	scaleRadius
	jmp	di
circleX	ENDP

; (angle): AX = its y, which goes down. The argument stays on the stack
circleY	PROC	NEAR
	pop	di
	call	sine
	mov	cx, ds:[radiusY]
	call	scaleRadius
	neg	ax
	jmp	di
circleY	ENDP

; AX = CX * AX:BX, sine's or cosine's result, without the fraction
scaleRadius	PROC	NEAR
	mov	dx, ax
	mov	ax, bx
	mov	bx, cx
	call	multiply32
	mov	ax, dx
	ret
scaleRadius	ENDP

; DX:AX = DX:AX * BX
multiply32	PROC	NEAR
	mov	cx, ax
	mov	ax, dx
	mul	bx
	xchg	cx, ax
	mul	bx
	add	dx, cx
	ret
multiply32	ENDP

; AX, BX = both angles from 0 up to 360, the smaller in AX
normalizeAngles	PROC	NEAR
	push	cx
	push	dx
	mov	cx, 168h
	xor	dx, dx
	div	cx
	push	dx
	cmp	bx, cx
	je	@@same
	xor	dx, dx
	mov	ax, bx
	div	cx
	mov	bx, dx
@@same:
	pop	ax
	cmp	ax, bx
	jb	@@ordered
	xchg	bx, ax
@@ordered:
	pop	dx
	pop	cx
	ret
normalizeAngles	ENDP

; makes the arc's coordinates what getarccoords wants: the middle in the viewport, then the ends
finishArc	PROC	NEAR
	push	cs
	pop	es
	cld
	mov	si, arcX
	mov	di, si
	lodsw
	sub	ax, ds:[viewX]
	stosw
	mov	bx, ax
	lodsw
	sub	ax, ds:[viewY]
	stosw
	mov	cx, ax
	mov	si, startX
	lodsw
	add	ax, bx
	stosw
	lodsw
	add	ax, cx
	stosw
	lodsw
	add	ax, bx
	stosw
	lodsw
	add	ax, cx
	stosw
	ret
finishArc	ENDP

; goes along the arc from AX to BX degree by degree
pointArc	PROC	NEAR
	cmp	ax, bx
	jb	@@ordered
	add	bx, 168h
	jmp	short @@ordered
pointPart:
	cmp	ax, bx
	jb	@@ordered
	xchg	bx, ax
@@ordered:
	cmp	byte ptr ds:[turned], 0
	je	@@angles
	add	ax, 5Ah
	add	bx, 5Ah
@@angles:
	mov	cx, ds:[radiusX]
	mov	ds:[radiusX], cx
	mov	cx, ds:[radiusY]
	mov	ds:[radiusY], cx
@@degree:
	push	bx
	push	ax
	push	ax
	push	ax
	call	circleX
	mov	ds:[pointX], ax
	pop	ax
	call	circleY
	mov	bx, ax
	mov	ax, ds:[pointX]
	add	ax, ds:[currentX]
	add	bx, ds:[currentY]
	call	moveTo
	pop	ax
	pop	ax
	pop	bx
	inc	ax
	cmp	ax, bx
	jle	@@degree
	ret
pointArc	ENDP

; a pie slice for printers and plotters: points instead of an arc
wideSlice	PROC	NEAR
	push	ax
	push	bx
	xor	ax, ax
	call	polygonMode
	pop	bx
	pop	ax
	call	pointPart
	call	moveAgain
	les	bx, ds:[polyBuffer]
	mov	ax, es:[bx]
	mov	bx, es:[bx+2]
	call	moveTo
	mov	ax, POLY_FILL_LINES
	jmp	polygonMode
wideSlice	ENDP

		db	9 dup (0)
lineDistance	equ	$ - image
		dw	1			; how far apart the lines of a wide one are
byLines		equ	$ - image
		db	0			; not 0: fill with lines, as for a printer or a plotter

; for the driver: 0Eh, fills the AX points at ES:BX (POLY_NEXT and POLY_END are in between) scan line by scan
; line. After them is room for CX x coordinates.
points	equ	word ptr [bp-2]		; the points, as an offset
crossings	equ	word ptr [bp-4]	; the x coordinates where a scan line crosses the polygon, in order
crossingCount	equ	word ptr [bp-6]
pointCount	equ	word ptr [bp-8]
scanY	equ	word ptr [bp-0Ah]
lowestY	equ	word ptr [bp-0Ch]
highestY	equ	word ptr [bp-0Eh]
room	equ	word ptr [bp-10h]	; for crossings
lineNumber	equ	word ptr [bp-12h]
lineStep	equ	word ptr [bp-14h]
groupLines	equ	word ptr [bp-16h]
patternKind	equ	byte ptr [bp-18h]
emulatePoly	PROC	NEAR
	cmp	word ptr ds:[yDensity], FINE_Y
	jb	@@start
	mov	byte ptr ds:[byLines], 0FFh
@@start:
	mov	bp, sp
	sub	sp, 18h
	cmp	ax, 3
	jb	@@done
	mov	room, cx
	mov	points, bx
	mov	pointCount, ax
	shl	ax, 1
	shl	ax, 1
	add	bx, ax
	mov	crossings, bx
	push	word ptr ds:[color]
	call	firstPass
	jae	@@done
	call	hatch			; one pass, and maybe another
	call	secondPass
	jae	@@done
	call	hatch
@@done:
	pop	ax			; bug: for less than 3 points the color was not pushed, and the ret goes astray. fillRecorded asks for 4 or more
	add	sp, 18h
	jmp	setColor
emulatePoly	ENDP

hatch	PROC	NEAR
	push	es
	pop	ds
	call	findRange
	mov	ax, lowestY
	mov	scanY, ax
	mov	lineNumber, 0
@@line:
	call	findCrossings
	call	drawCrossings
	mov	ax, lineStep
	cmp	patternKind, 2		; kinds from 2 up make groups of lines
	jb	@@step
	inc	lineNumber
	mov	bx, groupLines
	cmp	bx, lineNumber
	jne	@@step
	mov	lineNumber, 0
	imul	bx
@@step:
	add	scanY, ax
	mov	ax, scanY
	cmp	ax, highestY
	jl	@@line
	push	ds
	pop	es
	push	cs
	pop	ds
	ret
hatch	ENDP

; crossings = where the scan line meets the polygon's sides
findCrossings	PROC	NEAR
	mov	crossingCount, 0
	mov	bx, points
	inc	bx
	inc	bx
	mov	cx, [bx]
@@side:
	mov	ax, scanY
@@next:
	add	bx, 4
	mov	di, cx
	mov	dx, [bx]
	mov	cx, dx
	cmp	dh, POLY_BREAK
	je	@@break
	cmp	dx, di
	jl	@@ordered
	xchg	dx, di
@@ordered:
	cmp	ax, dx
	jl	@@next
	cmp	ax, di
	jge	@@next
	push	bx
	push	cx
	call	crossingX
	call	addCrossing
	pop	cx
	pop	bx
	jmp	@@side
@@break:
	cmp	dl, 1
	jne	@@done
	add	bx, 4
	mov	cx, [bx]
	cmp	ch, POLY_BREAK
	jne	@@side
@@done:
	ret
findCrossings	ENDP

; AX = where the side with its second point at BX crosses scanY
crossingX	PROC	NEAR
	mov	si, [bx-6]
	mov	di, [bx-4]
	mov	cx, [bx-2]
	mov	dx, [bx]
	cmp	dx, di
	jl	@@ordered
	xchg	cx, si
	xchg	dx, di
@@ordered:
	mov	ax, cx
	sub	di, dx
	je	@@done
	mov	ax, scanY
	sub	ax, dx
	sub	si, cx
	imul	si
	idiv	di
	add	ax, cx
@@done:
	ret
crossingX	ENDP

; puts AX in its place among the crossings
addCrossing	PROC	NEAR
	mov	dx, ax
	mov	si, crossings
	mov	ax, crossingCount
	cmp	ax, room
	jae	@@full
	inc	crossingCount
	and	ax, ax
	jz	@@here
@@shift:
	dec	ax
	mov	bx, ax
	shl	bx, 1
	mov	cx, [bx+si]
	inc	ax
	cmp	cx, dx
	jl	@@here
	mov	bx, ax
	shl	bx, 1
	mov	[bx+si], cx
	dec	ax
	jnz	@@shift
@@here:
	mov	bx, ax
	shl	bx, 1
	mov	[bx+si], dx
@@full:
	ret
addCrossing	ENDP

; lowestY and highestY of the polygon
findRange	PROC	NEAR
	mov	lowestY, 7FFFh
	mov	highestY, 8000h
	mov	bx, points
@@next:
	inc	bx
	inc	bx
	mov	ax, [bx]
	inc	bx
	inc	bx
	cmp	ah, POLY_BREAK
	jne	@@not_break
	cmp	al, 1
	je	@@next
	ret
@@not_break:
	cmp	ax, lowestY
	jge	@@not_lowest
	mov	lowestY, ax
@@not_lowest:
	cmp	ax, highestY
	jl	@@next
	mov	highestY, ax
	jmp	@@next
findRange	ENDP

; a line between each pair of crossings
drawCrossings	PROC	NEAR
	mov	si, crossings
	xor	ax, ax
	mov	cx, crossingCount
	jcxz	@@done
@@next:
	mov	bx, ax
	shl	bx, 1
	push	ax
	push	si
	push	ds
	push	bp
	test	ax, 1
	mov	ax, [bx+si]
	mov	bx, scanY
	push	cs
	pop	ds
	jne	@@second
	call	hatchStart
	jmp	short @@done_one
@@second:
	call	hatchEnd
@@done_one:
	pop	bp
	pop	ds
	pop	si
	pop	ax
	inc	ax
	cmp	ax, crossingCount
	jb	@@next
@@done:
	ret
drawCrossings	ENDP

hatchX		equ	$ - image
		dw	0			; where the line starts
hatchY		equ	$ - image
		dw	0

; AX, BX = where a line starts
hatchStart	PROC	NEAR
	cmp	word ptr ds:[rotation], 0
	je	@@plain
	call	secondPass
@@plain:
	mov	ds:[hatchX], ax
	mov	ds:[hatchY], bx
	ret
hatchStart	ENDP

; and ends: draws it, as a bar or as a line
hatchEnd	PROC	NEAR
	cmp	word ptr ds:[rotation], 0
	je	@@plain
	call	secondPass
@@plain:
	mov	cx, ax
	mov	dx, bx
	xchg	cx, ds:[hatchX]
	xchg	dx, ds:[hatchY]
	cmp	ax, cx
	jb	@@ordered
	xchg	cx, ax
@@ordered:
	cmp	byte ptr ds:[byLines], 0
	jne	@@line
	jmp	patternBar
@@line:
	mov	si, DRV_VECT
	call	dword ptr ds:[driver]
	ret
hatchEnd	ENDP

; for fills by lines, 5 bytes for each pattern: its kind, the lines in a group (an angle for kind 1), the distance
; between lines and two angles, the second for a turned screen. match: the angles are not used
patterns	equ	$ - image
		db	0, 0, 1, 0, 0		; SOLID_FILL
		db	2, 4, 2, 0, 5Ah		; LINE_FILL
		db	0, 0, 0Ah, 0E1h, 87h		; LTSLASH_FILL
		db	2, 0Ah, 1, 0E1h, 87h		; SLASH_FILL
		db	2, 2, 5, 87h, 0E1h		; BKSLASH_FILL
		db	3, 2, 5, 87h, 87h		; LTBKSLASH_FILL
		db	1, 5Ah, 0Ah, 0, 0		; HATCH_FILL
		db	1, 87h, 11h, 0E1h, 0E1h		; XHATCH_FILL
		db	3, 5, 1, 0, 0		; INTERLEAVE_FILL
		db	3, 0Ah, 1, 0, 0		; WIDE_DOT_FILL
		db	3, 5, 2, 0, 0		; CLOSE_DOT_FILL
		db	0, 0, 1, 0, 0		; USER_FILL

; sets up the pattern. Carry clear: nothing is to be drawn
firstPass	PROC	NEAR
	mov	word ptr ds:[rotation], 0
	mov	al, ds:[fillStyle]
	dec	al			; an empty pattern
	clc
	js	@@done
	cmp	byte ptr ds:[byLines], 0
	jne	@@by_lines
	xor	al, al			; bars take the driver's pattern
@@by_lines:
	mov	bl, al
	shl	bl, 1			; 5 bytes for each
	shl	bl, 1
	add	bl, al
	xor	bh, bh
	add	bx, patterns
	mov	si, bx
	lodsb
	mov	patternKind, al
	lodsb
	xor	ah, ah
	mov	groupLines, ax
	lodsb
	imul	word ptr ds:[lineDistance]
	mov	lineStep, ax
	lodsb
	xor	ah, ah
	cmp	byte ptr ds:[turned], 0
	je	@@have_all
	cmp	byte ptr ds:[byLines], 0
	je	@@have_all
	lodsb
@@have_all:
	call	secondPass
	push	es
	mov	al, ds:[color+1]
	mov	ah, al
	mov	si, DRV_COLOR
	call	dword ptr ds:[driver]
	pop	es
	stc
@@done:
	ret
firstPass	ENDP

rotation	equ	$ - image
		dw	0			; match: always 0, as secondPass leaves it

; match: a second pass, and rotated coordinates, are left out here: carry clear
secondPass	PROC	NEAR
	xor	al, al
	ret
secondPass	ENDP

		db	8 dup (0)

; (x, y, radiusX, radiusY, color, whole, xStart, yStart, xEnd, yEnd): an arc or a whole ellipse, by the midpoint
; method: region 1 goes along x while the curve is flat, region 2 along y.
centerX	equ	word ptr [bp+16h]
centerY	equ	word ptr [bp+14h]
radiusX_	equ	word ptr [bp+12h]
radiusY_	equ	word ptr [bp+10h]
ellipseColor	equ	word ptr [bp+0Eh]
whole	equ	word ptr [bp+0Ch]	; the highest bit clear: all of it, and filled
fromX	equ	word ptr [bp+0Ah]
fromY	equ	word ptr [bp+8]
toX	equ	word ptr [bp+6]
toY	equ	word ptr [bp+4]
curX	equ	word ptr [bp-2]
curY	equ	word ptr [bp-4]
xTermLow	equ	word ptr [bp-8]	; scale / radiusX / radiusX: for the steps along x
xTermHigh	equ	word ptr [bp-6]
yTermLow	equ	word ptr [bp-0Ch] ; scale / radiusY / radiusY: for the steps along y
yTermHigh	equ	word ptr [bp-0Ah]
errorLow	equ	word ptr [bp-10h] ; the decision
errorHigh	equ	word ptr [bp-0Eh]
dxLow	equ	word ptr [bp-14h]	; 2 * xTerm * curX
dxHigh	equ	word ptr [bp-12h]
dyLow	equ	word ptr [bp-18h]	; 2 * yTerm * curY
dyHigh	equ	word ptr [bp-16h]
nextDxLow	equ	word ptr [bp-1Ch]
nextDxHigh	equ	word ptr [bp-1Ah]
nextDyLow	equ	word ptr [bp-20h]
nextDyHigh	equ	word ptr [bp-1Eh]
scaleLow	equ	word ptr [bp-24h] ; the larger radius' square, times 100
scaleHigh	equ	word ptr [bp-22h]
fromPlace	equ	word ptr [bp-26h] ; the start and the end as slopePlace has them
toPlace	equ	word ptr [bp-28h]
pastZero	equ	byte ptr [bp-2Ah] ; the arc goes through 0 degrees
drawEllipse	PROC	NEAR
	push	bp
	mov	bp, sp
	sub	sp, 2Ah
	mov	ax, ellipseColor
	call	enterPixels
	mov	ellipseColor, ax
	mov	ds:[color], ax
	mov	ax, fromX
	mov	bx, fromY
	call	slopePlace
	mov	fromPlace, ax
	mov	ax, toX
	mov	bx, toY
	call	slopePlace
	mov	pastZero, 0
	cmp	ax, fromPlace
	jg	@@have_ends
	mov	pastZero, 0FFh
@@have_ends:
	mov	toPlace, ax
	test	radiusX_, 0FFFFh	; no radius is 0
	jnz	@@x_ok
	inc	radiusX_
@@x_ok:
	test	radiusY_, 0FFFFh
	jnz	@@y_ok
	inc	radiusY_
@@y_ok:
	mov	ax, radiusY_
	mov	bx, radiusX_
	cmp	ax, bx
	ja	@@larger
	mov	ax, bx
@@larger:
	mul	ax
	mov	bx, 64h
	call	multiplyLong
	jae	@@scaled
	jmp	@@done
@@scaled:
	mov	scaleLow, ax
	mov	scaleHigh, dx
	mov	bx, radiusX_
	call	divide32
	call	divide32
	mov	xTermLow, ax
	mov	xTermHigh, dx
	xor	ax, ax
	mov	curX, ax
	mov	dxLow, ax
	mov	dxHigh, ax
	mov	ax, scaleLow
	mov	dx, scaleHigh
	mov	bx, radiusY_
	mov	curY, bx
	call	divide32
	call	divide32
	mov	yTermLow, ax
	mov	yTermHigh, dx
	call	multiplyLong
	jae	@@fits1
	jmp	@@done
@@fits1:
	mov	si, dx
	mov	di, ax
	call	multiplyLong
	jae	@@fits2
	jmp	@@done
@@fits2:
	sub	ax, scaleLow
	sbb	dx, scaleHigh
	mov	errorLow, ax
	mov	errorHigh, dx
	shl	di, 1
	rcl	si, 1
	mov	dyLow, di
	mov	dyHigh, si
@@region1:
	call	plotFour
	call	nextTerms
	mov	ax, errorLow		; go down too?
	mov	bx, errorHigh
	add	ax, ax
	adc	bx, bx
	add	ax, nextDxLow
	adc	bx, nextDxHigh
	add	ax, nextDxLow
	adc	bx, nextDxHigh
	cmp	bx, nextDyHigh
	jl	@@right
	jne	@@down
	cmp	ax, nextDyLow
	jb	@@right
@@down:
	call	stepY
@@right:
	call	stepX
	mov	ax, dxHigh
	cmp	ax, dyHigh
	jl	@@region1
	jne	@@region2
	mov	ax, dxLow
	cmp	ax, dyLow
	jb	@@region1
@@region2:
	call	plotFour
	call	nextTerms
	mov	ax, nextDxLow
	mov	bx, nextDxHigh
	shr	bx, 1
	rcr	ax, 1
	add	ax, errorLow
	adc	bx, errorHigh
	cmp	bx, nextDyHigh
	jg	@@down_only
	jne	@@right_too
	cmp	ax, nextDyLow
	ja	@@down_only
@@right_too:
	call	stepX
@@down_only:
	call	stepY
	test	curY, 8000h
	jz	@@region2
@@done:
	mov	sp, bp
	pop	bp
	call	leavePixels
	ret	14h
drawEllipse	ENDP

nextTerms	PROC	NEAR
	mov	ax, dxLow
	add	ax, xTermLow
	mov	nextDxLow, ax
	mov	ax, dxHigh
	adc	ax, xTermHigh
	mov	nextDxHigh, ax
	mov	ax, dyLow
	sub	ax, yTermLow
	mov	nextDyLow, ax
	mov	ax, dyHigh
	sbb	ax, yTermHigh
	mov	nextDyHigh, ax
	ret
nextTerms	ENDP

stepX	PROC	NEAR
	inc	curX
	mov	ax, nextDxLow
	add	errorLow, ax
	mov	ax, nextDxHigh
	adc	errorHigh, ax
	mov	ax, nextDxLow
	add	ax, xTermLow
	mov	dxLow, ax
	mov	ax, nextDxHigh
	adc	ax, xTermHigh
	mov	dxHigh, ax
	ret
stepX	ENDP

stepY	PROC	NEAR
	dec	curY
	mov	ax, nextDyLow
	sub	errorLow, ax
	mov	ax, nextDyHigh
	sbb	errorHigh, ax
	mov	ax, nextDyLow
	sub	ax, yTermLow
	mov	dyLow, ax
	mov	ax, nextDyHigh
	sbb	ax, yTermHigh
	mov	dyHigh, ax
	ret
stepY	ENDP

; draws the point in all four quarters; a whole ellipse is filled with two bars
plotFour	PROC	NEAR
	mov	dx, ellipseColor
	mov	si, curX
	mov	di, curY
	test	whole, 8000h
	jnz	@@points
	push	si
	push	di
	mov	ax, si
	mov	bx, di
	mov	cx, ax
	mov	dx, bx
	neg	ax
	call	fillRow
	pop	di
	pop	si
	push	si
	push	di
	neg	di
	mov	ax, si
	mov	bx, di
	mov	cx, ax
	mov	dx, bx
	neg	ax
	call	fillRow
	pop	di
	pop	si
	ret
fillRow:
	add	ax, centerX
	add	bx, centerY
	add	cx, centerX
	add	dx, centerY
	push	bp
	call	patternBar
	pop	bp
	ret
@@points:
	call	plotPart
	neg	si
	call	plotPart
	neg	si
	neg	di
	call	plotPart
	neg	si
plotPart:
	mov	ax, si
	mov	bx, di
	call	slopePlace
	cmp	pastZero, 0
	jne	@@past_zero
	cmp	ax, fromPlace
	jl	@@outside
	cmp	ax, toPlace
	jle	@@plot
@@outside:
	ret
@@past_zero:
	cmp	ax, fromPlace
	jge	@@plot
	cmp	ax, toPlace
	jle	@@plot
@@outside2:
	ret
@@plot:
	push	di
	push	si
	add	si, centerX
	add	di, centerY
	call	plotPoint
	pop	si
	pop	di
	ret
plotFour	ENDP

; AX = a number that goes up along the circle, for the point AX, BX: with it a point is found to be on the arc
slopePlace	PROC	NEAR
	neg	bx
	or	ah, ah
	js	@@left
	or	bh, bh
	js	@@fourth
	sub	bx, ax
	mov	ax, bx
	ret
@@fourth:
	add	ax, 1770h
	add	ax, bx
	ret
@@left:
	or	bh, bh
	js	@@third
	neg	ax
	add	ax, 7D0h
	sub	ax, bx
	ret
@@third:
	add	ax, 0FA0h
	sub	ax, bx
	ret
slopePlace	ENDP

; DX:AX = DX:AX / BX. Carry: BX is 0
divide32	PROC	NEAR
	or	bx, bx
	stc
	je	@@done
	xor	cx, cx
	xchg	cx, dx
	xchg	cx, ax
	div	bx
	xchg	cx, ax
	div	bx
	xchg	cx, dx
@@done:
	ret
divide32	ENDP

; DX:AX = DX:AX * BX. Carry: too large
multiplyLong	PROC	NEAR
	mov	cx, ax
	mov	ax, dx
	mul	bx
	jb	@@done
	xchg	cx, ax
	mul	bx
	add	dx, cx
@@done:
	ret
multiplyLong	ENDP

; the point SI, DI: a move, while only points are drawn
plotPoint	PROC	NEAR
	mov	ax, si
	mov	bx, di
	jmp	moveTo
plotPoint	ENDP

; calls the first or the second procedure of the driver's table: before and after many points
enterPixels	PROC	NEAR
	cmp	byte ptr ds:[device], 0
	jne	pixelsDone
	push	ax
	mov	si, DRV_BITMAPUTIL
	call	dword ptr ds:[driver]
	mov	bx, es:[bx]
	pop	ax
	jmp	short callDriver
enterPixels	ENDP

leavePixels	PROC	NEAR
	cmp	byte ptr ds:[device], 0
	jne	pixelsDone
	mov	si, DRV_BITMAPUTIL
	call	dword ptr ds:[driver]
	mov	bx, es:[bx+2]
callDriver:
	push	cs
	call	jumpToDriver
pixelsDone:
	ret
leavePixels	ENDP

; goes to the driver's far procedure at ES:BX, which returns to pixelsDone
jumpToDriver	PROC	NEAR
	push	es
	push	bx
	retf
jumpToDriver	ENDP

		db	3 dup (0)
negative	equ	$ - image
		db	0			; not 0: the sine is below zero
sines		equ	$ - image
; the sines of 0 to 90 degrees, times 8000h
		dw	0, 23Bh, 477h, 6B2h, 8EDh, 0B27h, 0D61h, 0F99h, 11D0h, 1406h
		dw	163Ah, 186Ch, 1A9Ch, 1CCBh, 1EF7h, 2120h, 2348h, 256Ch, 278Dh, 29ACh
		dw	2BC7h, 2DDFh, 2FF3h, 3203h, 340Fh, 3618h, 381Ch, 3A1Ch, 3C17h, 3E0Eh
		dw	4000h, 41ECh, 43D4h, 45B6h, 4793h, 496Ah, 4B3Ch, 4D08h, 4ECDh, 508Dh
		dw	5246h, 53F9h, 55A6h, 574Bh, 58EAh, 5A82h, 5C13h, 5D9Ch, 5F1Fh, 609Ah
		dw	620Dh, 6379h, 64DDh, 6639h, 678Dh, 68D9h, 6A1Dh, 6B59h, 6C8Ch, 6DB7h
		dw	6ED9h, 6FF3h, 7104h, 720Ch, 730Bh, 7401h, 74EFh, 75D3h, 76ADh, 777Fh
		dw	7847h, 7906h, 79BCh, 7A68h, 7B0Ah, 7BA3h, 7C32h, 7CB8h, 7D33h, 7DA5h
		dw	7E0Eh, 7E6Ch, 7EC1h, 7F0Bh, 7F4Ch, 7F83h, 7FB0h, 7FD3h, 7FECh, 7FFBh
		dw	8000h

; (angle): BX and AX as for sine
angle	equ	word ptr [bp+4]
cosine	PROC	NEAR
	push	bp
	sub	sp, 0
	mov	bp, sp
	add	angle, 5Ah
	jmp	sineOf
cosine	ENDP

; (angle): AX:BX = the sine, with the point after AX's lowest bit. For angles in degrees
sine	PROC	NEAR
	push	bp
	sub	sp, 0
	mov	bp, sp
sineOf:
	mov	byte ptr ds:[negative], 0
	mov	ax, angle
	test	ax, ax
	jge	@@positive
	neg	ax
	not	byte ptr ds:[negative]
@@positive:
	xor	dx, dx
	mov	cx, 168h
	idiv	cx
	mov	ax, dx
	cmp	ax, 0B4h
	jle	@@half
	sub	ax, 0B4h
	not	byte ptr ds:[negative]
@@half:
	cmp	ax, 5Ah
	jle	@@quarter
	neg	ax
	add	ax, 0B4h
@@quarter:
	shl	ax, 1
	mov	si, ax
	mov	bx, [si+sines]
	mov	cx, bx
	xor	ax, ax
	clc
	rcl	bx, 1
	rcl	ax, 1
	cmp	byte ptr ds:[negative], 0
	je	@@done
	not	bx
	not	ax
	add	bx, 1
	adc	ax, 0
@@done:
	add	sp, 0
	pop	bp
	ret
sine	ENDP

		dw	7 dup (0)
lineDX		equ	$ - image
		dw	0
lineDY		equ	$ - image
		dw	0
; the line
x1		equ	$ - image
		dw	0
y1		equ	$ - image
		dw	0
x2		equ	$ - image
		dw	0
y2		equ	$ - image
		dw	0

; cuts the line AX, BX to CX, DX at the clipping rectangle. Carry clear: nothing is left
clipLine	PROC	NEAR
	mov	byte ptr ds:[lineState], 1
	call	pointInside
	jae	@@cut
	xchg	cx, ax
	xchg	bx, dx
	call	pointInside
	xchg	cx, ax
	xchg	bx, dx
	jae	@@cut
	ret
@@cut:
	mov	ds:[x1], ax
	mov	ds:[y1], bx
	mov	ds:[x2], cx
	mov	ds:[y2], dx
	call	cutLine
	cmp	byte ptr ds:[lineState], 0
	je	clipNothing
	mov	ax, ds:[x1]
	mov	bx, ds:[y1]
	mov	cx, ds:[x2]
	mov	dx, ds:[y2]
	stc
	ret
clipNothing:
	mov	ax, 0FFFFh
	mov	bx, ax
	mov	cx, ax
	mov	dx, ax
	mov	byte ptr ds:[lineState], 0
	clc
	ret
clipLine	ENDP

cutLine	PROC	NEAR
	mov	bx, x1
	call	outCode
	mov	ch, al
	mov	bx, x2
	call	outCode
	or	al, ch
	jnz	@@outside		; both ends inside?
	ret
@@outside:
	mov	ax, ds:[x2]
	sub	ax, ds:[x1]
	jo	clipNothing
	mov	ds:[lineDX], ax
	mov	ax, ds:[y2]
	sub	ax, ds:[y1]
	jo	clipNothing
	mov	ds:[lineDY], ax
cutAgain:
	mov	bx, x1
	call	outCode
	mov	ch, al
	mov	bx, x2
	call	outCode
	mov	dl, al
	or	al, ch
	jnz	@@still_outside
	ret
@@still_outside:
	and	dl, ch
	jz	@@not_beyond		; both beyond the same edge?
	mov	byte ptr ds:[lineState], 0
	ret
@@not_beyond:
	and	ch, ch
	jnz	@@first_outside		; make the first point the one that is outside
	call	exchangeEnds
@@first_outside:
	mov	byte ptr ds:[lineState], 2
	cmp	word ptr ds:[lineDX], 0
	jne	@@not_upright
	mov	ax, ds:[y1]		; upright
	cmp	ax, ds:[clipTop]
	jge	@@top_done
	mov	ax, ds:[clipTop]
	mov	ds:[y1], ax
@@top_done:
	mov	ax, ds:[clipBottom]
	cmp	ax, ds:[y1]
	jge	@@to_next
	mov	ds:[y1], ax
@@to_next:
	jmp	@@next
@@not_upright:
	cmp	word ptr ds:[lineDY], 0
	jne	@@slanted
	mov	ax, ds:[x1]		; level
	cmp	ax, ds:[clipLeft]
	jge	@@left_done
	mov	ax, ds:[clipLeft]
	mov	ds:[x1], ax
@@left_done:
	mov	ax, ds:[clipRight]
	cmp	ax, ds:[x1]
	jge	@@to_next2
	mov	ds:[x1], ax
@@to_next2:
	jmp	@@next
@@slanted:
	mov	ax, ds:[x1]
	cmp	ax, ds:[clipLeft]
	jge	@@not_left
	mov	ax, ds:[clipLeft]
	push	ax
	call	moveToColumn
	pop	word ptr ds:[x1]
	jmp	short @@next
@@not_left:
	mov	ax, ds:[clipRight]
	cmp	ax, ds:[x1]
	jge	@@not_right
	push	ax
	call	moveToColumn
	pop	word ptr ds:[x1]
	jmp	short @@next
@@not_right:
	mov	ax, ds:[y1]
	cmp	ax, ds:[clipTop]
	jge	@@not_above
	mov	ax, ds:[clipTop]
	push	ax
	call	moveToRow
	pop	word ptr ds:[y1]
	jmp	short @@next
@@not_above:
	mov	ax, ds:[clipBottom]
	cmp	ax, ds:[y1]
	jge	@@next
	push	ax
	call	moveToRow
	pop	word ptr ds:[y1]
@@next:
	and	ch, ch			; put them back in order
	jnz	@@again
	call	exchangeEnds
@@again:
	jmp	cutAgain
cutLine	ENDP

; AL = the edges the point at BX is beyond: 1 left, 2 right, 4 top, 8 bottom
outCode	PROC	NEAR
	xor	dl, dl
	mov	ax, [bx]
	cmp	ax, ds:[clipLeft]
	jge	@@not_left
	mov	dl, 1
@@not_left:
	cmp	ax, ds:[clipRight]
	jle	@@not_right
	mov	dl, 2
@@not_right:
	mov	ax, [bx+2]
	cmp	ax, ds:[clipTop]
	jge	@@not_above
	add	dl, 4
@@not_above:
	cmp	ax, ds:[clipBottom]
	jle	@@done
	add	dl, 8
@@done:
	mov	al, dl
	ret
outCode	ENDP

exchangeEnds	PROC	NEAR
	mov	ax, ds:[x1]
	xchg	ax, ds:[x2]
	mov	ds:[x1], ax
	mov	ax, ds:[y1]
	xchg	ax, ds:[y2]
	mov	ds:[y1], ax
	ret
exchangeEnds	ENDP

; moves the first point along the line to the row AX
moveToRow	PROC	NEAR
	sub	ax, ds:[y1]
	imul	word ptr ds:[lineDX]
	idiv	word ptr ds:[lineDY]
	add	ds:[x1], ax
	ret
moveToRow	ENDP

; or to the column AX
moveToColumn	PROC	NEAR
	sub	ax, ds:[x1]
	imul	word ptr ds:[lineDY]
	idiv	word ptr ds:[lineDX]
	add	ds:[y1], ax
	ret
moveToColumn	ENDP

; cuts the bar AX, BX to CX, DX at the clipping rectangle. Carry clear: nothing is left
clipBar	PROC	NEAR
	call	orderCorners
	mov	di, ds:[clipLeft]
	cmp	ax, di
	jge	@@not_left
	cmp	cx, di
	jl	@@nothing
@@not_left:
	mov	di, ds:[clipRight]
	cmp	ax, di
	jle	@@not_right
	cmp	cx, di
	jg	@@nothing
@@not_right:
	mov	di, ds:[clipTop]
	cmp	bx, di
	jge	@@not_above
	cmp	dx, di
	jl	@@nothing
@@not_above:
	mov	di, ds:[clipBottom]
	cmp	bx, di
	jle	@@inside
	cmp	dx, di
	jg	@@nothing
@@inside:
	mov	di, ds:[clipLeft]
	mov	si, ds:[clipRight]
	call	limit
	xchg	cx, ax
	call	limit
	xchg	cx, ax
	mov	di, ds:[clipTop]
	mov	si, ds:[clipBottom]
	xchg	bx, ax
	call	limit
	xchg	bx, ax
	xchg	dx, ax
	call	limit
	xchg	dx, ax
	stc
	ret
@@nothing:
	clc
	ret
clipBar	ENDP

; AX is put between DI and SI
limit	PROC	NEAR
	cmp	ax, di
	jge	@@not_low
	mov	ax, di
	ret
@@not_low:
	cmp	ax, si
	jle	@@done
	mov	ax, si
@@done:
	ret
limit	ENDP

; carry set: the point AX, BX is in the clipping rectangle
pointInside	PROC	NEAR
	cmp	ax, ds:[clipRight]
	ja	@@outside
	cmp	bx, ds:[clipBottom]
	ja	@@outside
	cmp	ax, ds:[clipLeft]
	jl	@@outside
	cmp	bx, ds:[clipTop]
	jl	@@outside
	stc
	ret
@@outside:
	clc
	ret
pointInside	ENDP

orderCorners	PROC	NEAR
	cmp	ax, cx
	jl	@@x_ordered
	xchg	cx, ax
@@x_ordered:
	cmp	bx, dx
	jl	@@done
	xchg	bx, dx
@@done:
	ret
orderCorners	ENDP

		dw	4 dup (0)
textFont	equ	$ - image
		dw	0			; the font, and the direction: 0 to the right, 1 up
textJustify	equ	$ - image
		dw	0			; horizontal: 0 left, 1 middle, 2 right; vertical: 0 bottom, 1 middle, 2 top
charWidth	equ	$ - image
		dw	0			; of a font of the driver
charHeight	equ	$ - image
		dw	0
charSize	equ	$ - image
		dw	8			; settextstyle's, or 0 for the user's factors
noJustify	equ	$ - image
		dw	0			; not 0: x, y are not to be changed for the justification here
charCount	equ	$ - image
		db	0

; writes the CX characters at ES:BX at the current position
writeText	PROC	NEAR
	xor	ch, ch
	jcxz	@@done
	push	bx
	push	es
	mov	ds:[charCount], cl
	call	justify
	pop	es
	pop	bx
	call	drawText
@@done:
	ret
writeText	ENDP

; 24h, see setTextStyle
doTextStyle	PROC	NEAR
	cmp	byte ptr ds:[device], 0
	jne	@@driver
	call	setTextStyle
	jmp	toCaller
@@driver:
	mov	si, DRV_TEXTSTYLE
	call	dword ptr ds:[driver]
	jmp	toCaller
doTextStyle	ENDP

; with AH's highest bit AX / BX and CX / DX are the user's factors for a stroked font. Else AL = the font, AH = the
; direction, BX = the size, or BX and CX, and DX = the segment of a stroked font
setTextStyle	PROC	NEAR
	and	ah, ah
	jns	@@font
	cmp	byte ptr ds:[device], 0
	jne	keepSize
	push	ax
	push	bx
	push	cx
	push	dx
	mov	si, DRV_TEXTSTYLE
	call	dword ptr ds:[driver]
	call	keepSize
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	and	ah, 7Fh
	jmp	setUserFactors
keepSize:
	mov	ds:[charWidth], bx
	mov	ds:[charHeight], cx
	ret
@@font:
	mov	ds:[textFont], ax
	mov	ds:[charWidth], bx
	mov	ds:[charHeight], cx
	mov	word ptr ds:[charSize], 8
	mov	byte ptr ds:[strokedFont], 0
	mov	word ptr ds:[noJustify], 0
	mov	word ptr ds:[fontSegment], 0
	cmp	byte ptr ds:[textMode], 3
	je	@@stroked
	and	al, al
	jz	@@size
	call	findFont		; is there a stroked font?
	cmp	word ptr ds:[fontSegment], 0
	je	@@size
	mov	byte ptr ds:[strokedFont], 0FFh
	mov	ds:[charSize], bx
@@stroked:
	mov	word ptr ds:[noJustify], 0FFFFh
@@size:
	mov	bx, ds:[charWidth]
	mov	cx, ds:[charHeight]
	cmp	byte ptr ds:[strokedFont], 0
	je	@@have_size
	call	fontFactors
@@have_size:
	mov	ax, ds:[textFont]
	mov	dx, ds:[textJustify]
	cmp	byte ptr ds:[strokedFont], 0
	je	@@bitmap
	call	useFont
	jmp	short @@done
@@bitmap:
	or	bx, bx
	jnz	@@have_bitmap_size
	mov	bx, 8
	mov	cx, bx
@@have_bitmap_size:
	xor	dx, dx
	cmp	byte ptr ds:[device], 0
	jne	@@done
	mov	si, DRV_TEXTSTYLE
	call	dword ptr ds:[driver]
@@done:
	mov	ds:[charWidth], bx
	mov	ds:[charHeight], cx
	ret
setTextStyle	ENDP

; settextstyle's sizes as fractions
sizes		equ	$ - image
		db	0, 0		; 0
		db	3, 5
		db	2, 3
		db	3, 4
		db	1, 1
		db	4, 3		; 5
		db	5, 3
		db	2, 1
		db	5, 2
		db	3, 1
		db	4, 1		; 10

; match: nothing calls it
reloadFont	PROC	NEAR
	call	fontFactors
	mov	ax, ds:[textFont]
	jmp	useFont
reloadFont	ENDP

; BX / CX = the factor for charSize
fontFactors	PROC	NEAR
	mov	bx, ds:[charSize]
	cmp	bx, 0Ah
	jb	@@have_size
	mov	bx, 0Ah
@@have_size:
	shl	bl, 1
	mov	bx, [bx+sizes]
	mov	cl, bh
	xor	ch, ch
	xor	bh, bh
	ret
fontFactors	ENDP

; moves the current position as settextjustify wants for a font of the driver
justify	PROC	NEAR
	mov	ax, ds:[currentX]
	mov	bx, ds:[currentY]
	push	bx
	mov	bx, ax
	cmp	byte ptr ds:[noJustify], 0
	jne	@@x_done
	call	justifyX
@@x_done:
	pop	ax
	push	bx
	mov	bx, ax
	cmp	byte ptr ds:[noJustify+1], 0
	jne	@@y_done
	call	justifyY
@@y_done:
	pop	ax
	mov	ds:[currentX], ax
	mov	ds:[currentY], bx
	mov	si, DRV_MOVE
	call	dword ptr ds:[driver]
	ret
justify	ENDP

drawText	PROC	NEAR
	cmp	byte ptr ds:[noJustify], 0
	jne	@@write
	mov	ax, ds:[currentX]	; beyond the left edge there is nothing to see
	and	ax, ax
	jns	@@write
	ret
@@write:
	mov	cl, ds:[charCount]
	xor	ch, ch
	mov	ax, ds:[textJustify]
	cmp	byte ptr ds:[textMode], 0
	jne	@@driver
	cmp	byte ptr ds:[strokedFont], 0
	je	@@driver
	jmp	drawStrokes
@@driver:
	mov	si, DRV_TEXT
	call	dword ptr ds:[driver]
	ret
drawText	ENDP

; BX = less by what the direction and the justification ask for
justifyX	PROC	NEAR
	mov	ax, ds:[charHeight]
	cmp	byte ptr ds:[textFont+1], 1
	je	@@have_size
	cmp	byte ptr ds:[textJustify], 0
	je	@@done
	mov	al, ds:[charCount]
	xor	ah, ah
	mul	word ptr ds:[charWidth]
@@have_size:
	cmp	byte ptr ds:[textJustify], 1
	jne	@@take_off
	shr	ax, 1
	dec	ax
@@take_off:
	sub	bx, ax
@@done:
	ret
justifyX	ENDP

justifyY	PROC	NEAR
	mov	ax, ds:[charHeight]
	cmp	byte ptr ds:[textFont+1], 1
	jne	@@have_size
	mov	al, ds:[charCount]
	xor	ah, ah
	mul	word ptr ds:[charWidth]
@@have_size:
	cmp	byte ptr ds:[textJustify+1], 2
	je	@@done
	cmp	byte ptr ds:[textJustify+1], 1
	jne	@@take_off
	shr	ax, 1
@@take_off:
	sub	bx, ax
@@done:
	ret
justifyY	ENDP

		dw	4 dup (0)
loadedFont	equ	$ - image
		db	0FFh			; the stroked font in use, 0FFh none
direction	equ	$ - image
		db	0			; 0 to the right, 1 up
xMultiply	equ	$ - image
		dw	1
xDivide		equ	$ - image
		dw	1
yMultiply	equ	$ - image
		dw	1
yDivide		equ	$ - image
		dw	1
; setusercharsize's
userXMultiply	equ	$ - image
		dw	1
userXDivide	equ	$ - image
		dw	1
userYMultiply	equ	$ - image
		dw	1
userYDivide	equ	$ - image
		dw	1
; the header of the stroked font
fontHeader	equ	$ - image
		db	2Bh			; FONT_LINES
fontCount	equ	$ - image
		dw	0			; how many characters it has
		db	0
fontFirst	equ	$ - image
		db	0			; the first one
fontStrokes	equ	$ - image
		dw	0			; where the strokes start
fontFilled	equ	$ - image
		db	0			; its characters are to be filled
fontTop		equ	$ - image
		db	0			; the height of a capital above the base line
		db	0
fontBottom	equ	$ - image
		db	0			; and of a descender, below 0
		db	5 dup (0)
penX		equ	$ - image
		dw	0			; the pen in the character
penY		equ	$ - image
		dw	0
fontOffset	equ	$ - image
		dw	0			; dword: the font, 0 as segment when there is none
fontSegment	equ	$ - image
		dw	0
strokedWidth	equ	$ - image
		dw	0
strokedHeight	equ	$ - image
		dw	0
textWidth	equ	$ - image
		dw	0
strokeJustify	equ	$ - image
		dw	0			; as textJustify

; AL = the stroked font, AH = the direction, BX / CX = the factor, or BX = 0 for the user's factors. BX, CX = the
; size of a character
useFont	PROC	NEAR
	cmp	byte ptr ds:[textMode], 3
	je	@@done
	mov	ds:[direction], ah
	cmp	al, ds:[loadedFont]
	je	setFactors
	mov	ds:[loadedFont], al
	push	bx
	push	cx
	call	loadFont
	pop	cx
	pop	bx
	jb	setFactors
	mov	byte ptr ds:[loadedFont], 0FFh
@@done:
	ret
useFont	ENDP

; the user's factors: AX / BX for the width and CX / DX for the height
setUserFactors	PROC	NEAR
	mov	ds:[userXMultiply], ax
	mov	ds:[userXDivide], bx
	mov	ds:[userYMultiply], cx
	mov	ds:[userYDivide], dx
	xor	bx, bx
	mov	ds:[charSize], bx
setFactors:
	and	bx, bx
	jnz	@@same
	mov	ax, ds:[userXMultiply]
	mov	ds:[xMultiply], ax
	mov	ax, ds:[userYMultiply]
	mov	ds:[yMultiply], ax
	mov	ax, ds:[userXDivide]
	and	ax, ax
	jnz	@@width
	inc	ax
@@width:
	mov	ds:[xDivide], ax
	mov	ax, ds:[userYDivide]
	and	ax, ax
	jnz	@@height
	inc	ax
@@height:
	mov	ds:[yDivide], ax
	jmp	short @@have_factors
@@same:
	mov	ds:[xMultiply], bx
	mov	ds:[yMultiply], bx
	mov	ds:[xDivide], cx
	mov	ds:[yDivide], cx
	cmp	byte ptr ds:[direction], 0
	jne	@@have_factors
	mov	bx, ds:[aspect]		; make up for dots that are not square. match: aspect is always 10000, so this does nothing
	mov	cx, 2710h
	cmp	bx, cx
	jae	@@have_factors
	mul	cx
	div	bx
	mov	bx, ax
	and	bx, bx
	jnz	@@have_aspect
	inc	bx
@@have_aspect:
	mov	ds:[xMultiply], bx
@@have_factors:
	call	characterSize
	mov	bx, ds:[strokedWidth]
	mov	cx, ds:[strokedHeight]
	stc
	ret
setUserFactors	ENDP

; copies the header of the font at fontSegment. Carry clear: that is no font
loadFont	PROC	NEAR
	mov	ax, ds:[fontSegment]
	and	ax, ax
	jnz	@@there
	mov	byte ptr ds:[loadedFont], 0FFh
	ret
@@there:
	mov	word ptr ds:[fontOffset], 0
	lds	si, ds:[fontOffset]
	mov	cx, FONT_HEADER
	mov	di, fontHeader
	push	cs
	pop	es
	rep	movsb
	push	cs
	pop	ds
	cmp	byte ptr ds:[fontHeader], FONT_LINES
IFNDEF BC30				; (so fonts are never filled in 2.0)
	mov	byte ptr ds:[fontFilled], 0
ENDIF
	stc
	je	@@done
	cmc
@@done:
	ret
loadFont	ENDP

; DX = the segment of a font. fontSegment = it, if it starts with a '+'
findFont	PROC	NEAR
	mov	es, dx
	xor	si, si
	cmp	byte ptr es:[si], FONT_LINES
	jne	@@done
	mov	ds:[fontSegment], dx
@@done:
	ret
findFont	ENDP

; strokedWidth and strokedHeight = the height of a capital in the font, times both factors
characterSize	PROC	NEAR
	mov	al, ds:[fontTop]
	sub	al, ds:[fontBottom]
	xor	ah, ah
	push	ax
	mul	word ptr ds:[xMultiply]
	div	word ptr ds:[xDivide]
	mov	ds:[strokedWidth], ax
	pop	ax
	mul	word ptr ds:[yMultiply]
	div	word ptr ds:[yDivide]
	mov	ds:[strokedHeight], ax
	ret
characterSize	ENDP

; BX, CX = the size of the CX characters at ES:BX in a stroked font
textSize	PROC	NEAR
	call	measureText
	mov	bx, ds:[textWidth]
	mov	cx, ds:[strokedHeight]
	ret
textSize	ENDP

; textWidth = the width of the CX characters at ES:BX
measureText	PROC	NEAR
	push	bx
	push	cx
	call	characterSize
	mov	ax, ds:[fontCount]	; the widths, a byte for each character, come after the offsets
	shl	ax, 1
	add	ax, FONT_HEADER
	lds	di, ds:[fontOffset]
	add	di, ax
	xor	dx, dx
	jcxz	@@done
@@character:
	mov	al, es:[bx]
	inc	bx
	sub	al, cs:[fontFirst]
	cmp	al, cs:[fontCount]
	jae	@@next
	xor	ah, ah
	mov	si, di
	add	si, ax
	add	dl, [si]
	jae	@@next
	inc	dh
@@next:
	loop	@@character
@@done:
	push	cs
	pop	ds
	mov	ax, dx
	mul	word ptr ds:[xMultiply]
	div	word ptr ds:[xDivide]
	mov	ds:[textWidth], ax
	pop	cx
	pop	bx
	ret
measureText	ENDP

; draws the character AL
drawCharacter	PROC	NEAR
	mov	word ptr ds:[penX], 0
	mov	word ptr ds:[penY], 0
	sub	al, ds:[fontFirst]
	cmp	al, ds:[fontCount]
	jb	@@in_font
	ret
@@in_font:
	xor	ah, ah
	shl	ax, 1
	les	di, ds:[fontOffset]
	mov	bx, di
	add	bx, FONT_HEADER
	add	bx, ax
	add	di, es:[bx]
	add	di, ds:[fontStrokes]
	cmp	byte ptr ds:[fontFilled], 0
	je	@@stroke
	jmp	filledCharacter
strokeDone:
	pop	di
	pop	es
@@stroke:
	call	nextStroke
	push	es
	push	di
	shl	al, 1
	xor	ah, ah
	mov	di, ax
	jmp	word ptr [di+strokes]
drawCharacter	ENDP

strokes		equ	$ - image
		dw	strokeEnd - image	; by nextStroke's AL
		dw	strokeNothing - image
		dw	strokeMove - image
		dw	strokeLine - image

; the end: the current position moves on by the width
strokeEnd:
	mov	ax, ds:[penX]
	mov	bx, ds:[penY]
	mov	cl, ds:[turned]
	and	cl, 1
	mov	ch, ds:[direction]
	cmp	cl, ch
	jne	@@turned
	and	cl, cl
	jz	@@move
	neg	ax
	jmp	short @@move
@@turned:
	xchg	bx, ax
@@move:
	call	moveBy
	pop	di
	pop	es
	ret

strokeMove:
	call	strokePoint
	mov	ds:[penX], ax
	mov	ds:[penY], bx
strokeNothing:
	jmp	strokeDone

strokeLine:
	call	strokePoint
	mov	cx, ax
	mov	dx, bx
	xchg	cx, ds:[penX]
	xchg	dx, ds:[penY]
	call	strokeVector
	jmp	strokeDone

; CL, CH = the two bytes of the next stroke at ES:DI, AL = what their highest bits say: 0 the end, 1 scan, 2 move,
; 3 line
nextStroke	PROC	NEAR
	mov	cx, es:[di]
	xchg	ch, cl
	inc	di
	inc	di
	xor	al, al
	test	ch, 80h
	jz	@@not_move
	add	al, 2
@@not_move:
	test	cl, 80h
	jz	@@done
	inc	al
@@done:
	ret
nextStroke	ENDP

; a font whose characters are filled: the strokes make a polygon
filledCharacter:
	push	es
	push	di
	xor	ax, ax
	call	polygonMode
	pop	di
	pop	es
@@stroke:
	call	nextStroke
	push	es
	push	di
	shl	al, 1
	xor	ah, ah
	mov	di, ax
	call	word ptr [di+filledStrokes]
	pop	di
	pop	es
	jmp	@@stroke

filledStrokes	equ	$ - image
		dw	filledEnd - image	; the same for characters that are filled
		dw	filledNext - image
		dw	filledPoint - image
		dw	filledPoint - image

filledEnd:
	dec	word ptr ds:[polyCount]
	mov	ax, POLY_FILL
	call	polygonMode
	pop	ax
	jmp	strokeEnd

filledNext	PROC	NEAR
	mov	ax, POLY_FILL
	call	polygonMode
	xor	ax, ax
	jmp	polygonMode
filledNext	ENDP

filledPoint	PROC	NEAR
	call	strokePoint
	mov	ds:[penX], ax
	mov	ds:[penY], bx
	neg	bx
	cmp	byte ptr ds:[turned], 0
	je	@@position
	neg	ax
	xchg	bx, ax
@@position:
	add	ax, ds:[currentX]
	add	bx, ds:[currentY]
	jmp	moveTo
filledPoint	ENDP

; AX, BX = the point CH, CL with the factors
strokePoint	PROC	NEAR
	mov	al, ch
	call	signed7
	call	scaleX
	push	ax
	mov	al, cl
	call	signed7
	call	scaleY
	mov	bx, ax
	pop	ax
	ret
strokePoint	ENDP

; DX:AX = the 7 bits in AL as a number with a sign
signed7	PROC	NEAR
	xor	dx, dx
	and	al, 7Fh
	mov	bl, al
	xor	bh, bh
	and	al, 40h
	jz	@@positive
	dec	bh
	dec	dx
	or	bl, 80h
@@positive:
	mov	ax, bx
	ret
signed7	ENDP

scaleX	PROC	NEAR
	mov	bx, ds:[xMultiply]
	cmp	bx, 1
	je	@@divide
	imul	bx
@@divide:
	mov	bx, ds:[xDivide]
	cmp	bx, 1
	je	@@done
	idiv	bx
@@done:
	ret
scaleX	ENDP

scaleY	PROC	NEAR
	mov	bx, ds:[yMultiply]
	cmp	bx, 1
	je	@@divide
	imul	bx
@@divide:
	mov	bx, ds:[yDivide]
	cmp	bx, 1
	je	@@done
	idiv	bx
@@done:
	ret
scaleY	ENDP

; draws the CX characters at ES:BX in the stroked font, AX = the justification
drawStrokes	PROC	NEAR
	cmp	byte ptr ds:[loadedFont], 0FFh
	je	@@done
	jcxz	@@done
	push	word ptr ds:[lineStyle]	; with a solid line, and filled ones in the lines' color
	mov	ds:[strokeJustify], ax
	push	es
	push	bx
	call	justifyStrokes
	push	cx
	xor	al, al
	mov	cx, 1
	call	setLineType
	cmp	byte ptr ds:[fontFilled], 0
	je	@@start
	mov	ax, ds:[color]
	xchg	al, ah
	call	setColor
@@start:
	pop	cx
	pop	bx
	pop	es
@@character:
	mov	al, es:[bx]
	and	al, al
	jz	@@end
	push	es
	push	bx
	push	cx
	call	drawCharacter
	pop	cx
	pop	bx
	pop	es
	inc	bx
	loop	@@character
@@end:
	pop	ax
	push	ax
	call	setLineType
IFDEF BC30
	cmp	byte ptr ds:[fontFilled], 0
	je	@@unfilled
	mov	ax, ds:[color]		; the color to fill with again
	xchg	al, ah
	call	setColor
@@unfilled:
ENDIF
	pop	word ptr ds:[lineStyle]
@@done:
	ret
drawStrokes	ENDP

justifyStrokes	PROC	NEAR
	push	cx
	call	measureText
	call	justifyStrokesX
	call	justifyStrokesY
	pop	cx
	ret
justifyStrokes	ENDP

justifyStrokesX	PROC	NEAR
	mov	ax, ds:[textWidth]
	cmp	byte ptr ds:[direction], 0
	je	@@have_size
	mov	ax, ds:[strokedHeight]
	add	ds:[currentX], ax
@@have_size:
	cmp	byte ptr ds:[strokeJustify], 0
	je	@@done
	cmp	byte ptr ds:[strokeJustify], 1
	jne	@@take_off
	shr	ax, 1
	dec	ax
@@take_off:
	cmp	byte ptr ds:[turned], 0
	je	@@level
	add	ds:[currentY], ax
	ret
@@level:
	sub	ds:[currentX], ax
@@done:
	ret
justifyStrokesX	ENDP

justifyStrokesY	PROC	NEAR
	mov	ax, ds:[textWidth]
	cmp	byte ptr ds:[direction], 0
	jne	@@have_size
	mov	ax, ds:[strokedHeight]
@@have_size:
	cmp	byte ptr ds:[strokeJustify+1], 0
	je	@@done
	cmp	byte ptr ds:[strokeJustify+1], 1
	jne	@@take_off
	shr	ax, 1
@@take_off:
	cmp	byte ptr ds:[turned], 0
	je	@@level
	add	ds:[currentX], ax
	ret
@@level:
	add	ds:[currentY], ax
@@done:
	ret
justifyStrokesY	ENDP

; moves the current position by AX to the right and BX up
moveBy	PROC	NEAR
	neg	bx
	add	ds:[currentY], bx
	add	ds:[currentX], ax
	ret
moveBy	ENDP

; the line AX, BX to CX, DX from the current position, turned for the text's direction
strokeVector	PROC	NEAR
	push	ax
	mov	al, ds:[turned]
	and	al, 1
	mov	ah, ds:[direction]
	cmp	al, ah
	jne	@@turn
	and	al, al
	pop	ax
	je	@@flip
	neg	ax
	neg	cx
	jmp	short @@draw
@@turn:
	pop	ax
	xchg	bx, ax
	xchg	cx, dx
	neg	ax
	neg	cx
@@flip:
	neg	bx
	neg	dx
@@draw:
	add	ax, ds:[currentX]
	add	bx, ds:[currentY]
	add	cx, ds:[currentX]
	add	dx, ds:[currentY]
	call	clipLine
	jae	@@done
	mov	si, DRV_VECT
	call	dword ptr ds:[driver]
@@done:
	ret
strokeVector	ENDP
imageEnd	LABEL	BYTE
BGI_CODE	ENDS
	END
