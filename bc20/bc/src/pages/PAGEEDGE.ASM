; /* target: ovr356 */
; /* place: PAGEEDGE_TEXT ovr356:0000 */
; /* place: _DATA DS:866E */
; /* opts: /mu */
; PAGEEDGE.ASM: void movePageEdge(char edge, char amount): moves one edge of the page in use, outwards when amount is positive and
; inwards when it is negative.  The page must be shown and the highest one, and somebody has to take care that it stays
; on the screen and does not get too small.  The new part has the page's colour and border; the text does not move,
; and a title stays where it is.
;
; The block of the page grows or shrinks with it.  Its lines get longer or shorter, so they are all moved in the block,
; from the last one when they get longer.  The screen changes column by column, each in one vertical retrace.
	include	PAGES.INC
	extrn	handleAddress:far, resizeHandle:far
	extrn	copyCells:far, copyOnScreen:far, readScreenPlace:far, writeScreenPlace:far
	extrn	cursorPlaceOf:far, setScreenCursor:far

; edges
TOP		equ	0
BOTTOM		equ	1
LEFT		equ	2
RIGHT		equ	3

STATUS_PORT	equ	3dah
VERTICAL_RETRACE equ	8
HORIZONTAL	equ	4		; in a record of borderTable: the character of the horizontal lines
VERTICAL	equ	5

_DATA	segment	word public 'DATA'
outwards	dd	growTopEdge, growBottomSide, extendLeftEdge, growRightEdge
inwards		dd	trimTopEdge, reduceBottomEdge, trimLeftEdge, reduceRightEdge
_DATA	ends

edge	equ	<byte ptr [bp+8]>
amount	equ	<byte ptr [bp+6]>
moreCells	equ	<word ptr [bp-2]>
oldWidth	equ	<word ptr [bp-4]>
newWidth	equ	<word ptr [bp-6]>
oldSize	equ	<word ptr [bp-8]>
newSize	equ	<word ptr [bp-0ah]>
step	equ	<byte ptr [bp-0ch]>
fromInBlock	equ	<word ptr [bp-0eh]>
toInBlock	equ	<word ptr [bp-10h]>
verticalLine	equ	<byte ptr [bp-12h]>
horizontalLine	equ	<byte ptr [bp-14h]>
blockSegment	equ	<word ptr [bp-16h]>
blockOffset	equ	<[bp-18h]>
lineCells	equ	<[bp-0b8h]>
newColumn	equ	<[bp-11ch]>
screenColumn	equ	<[bp-180h]>

PAGEEDGE_TEXT	segment	byte public 'CODE'
	assume	cs:PAGEEDGE_TEXT, ds:DGROUP
	public	movePageEdge, growTopEdge, growBottomSide, extendLeftEdge, growRightEdge, trimTopEdge, reduceBottomEdge
	public	trimLeftEdge, reduceRightEdge

movePageEdge	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 180h
	push	si
	push	di
	WHOLE_CELLS
	LOAD_PAGE	bx
	mov	al, amount
	or	al, al
	jne	@@begin
	jmp	@@leave
@@begin:
	mov	ax, word ptr es:[bx].outerRight
	sub	ax, word ptr es:[bx].outerLeft
	inc	ax
	inc	ah
	mov	cl, al
	sub	ch, ch
	mov	oldWidth, cx		; the columns; there is a second copy for the change
	mov	newWidth, cx
	mov	cl, ah			; AH = the lines
	mul	ah
	shl	ax, 1
	mov	oldSize, ax
	mov	ax, oldWidth		; lines times amount, or columns times amount
	cmp	edge, LEFT
	jb	@@haveOther
	xchg	cx, ax
@@haveOther:
	imul	amount
	mov	moreCells, ax
	shl	ax, 1
	add	ax, oldSize
	mov	newSize, ax
	cmp	amount, 0
	jg	@@outwards
	jmp	@@inwards
@@outwards:
; outwards.  The characters of the border are wanted for the new lines and columns
	mov	di, es:[bx].savedCells
	mov	al, es:[bx].borderKind
	cmp	al, 0
	je	@@resize
	push	ax
	push	word ptr borderTable+2
	call	handleAddress
	mov	es, dx
	mov	si, word ptr borderTable	; the record of the border
	add	si, ax
	pop	ax
	mul	borderSize
	add	si, ax
	mov	al, es:[si+HORIZONTAL]
	mov	horizontalLine, al
	mov	al, es:[si+VERTICAL]
	mov	verticalLine, al
@@resize:
	push	di
	push	newSize
	call	resizeHandle
	or	ax, ax
	je	@@haveMemory
	mov	lastError, NO_MEMORY
	jmp	@@leave
@@haveMemory:
	push	di
	call	handleAddress
	mov	blockSegment, dx
	mov	blockOffset, ax
	LOAD_PAGE	bx
	mov	al, edge
	sub	ah, ah
	shl	ax, 1
	shl	ax, 1
	xchg	si, ax
	jmp	dword ptr outwards[si]

; the four functions for growing leave by @@leave.  ES:BX = the page, DL and DH are lines or columns of the screen.
; Growing up or down: first room in the block, then the lines that come under the page go into the block
growTopEdge	label	far
	mov	ax, oldSize
	shr	ax, 1			; cells of the block, which makes room in front
	mov	di, moreCells
	sub	si, si
	call	moveInBlock
	mov	al, amount
	mov	dh, es:[bx].outerTop
	mov	dl, dh
	sub	dl, al
	mov	es:[bx].outerTop, dl
	sub	es:[bx].textTop, al
	mov	step, -1
	jmp	short @@newLines

growBottomSide	label	far
	mov	al, amount
	mov	dh, es:[bx].outerBottom
	mov	dl, dh
	add	dl, al
	mov	es:[bx].outerBottom, dl
	add	es:[bx].textBottom, al
	mov	step, 1
@@newLines:
	call	keepLines
	cmp	es:[bx].borderKind, 0
	je	@@flat
	call	moveBorder
	jmp	short @@blankLine
@@flat:
	add	dl, step
	add	dh, step
@@blankLine:
	mov	cx, oldWidth		; the new lines are blank and have the two sides of the border
	mov	al, es:[bx].borderKind
	cmp	al, 0
	je	@@haveWidth
	dec	cx
	dec	cx
	test	es:[bx].flags, WIDE_BORDER
	je	@@haveWidth
	dec	cx
	dec	cx
@@haveWidth:
	push	ds
	push	es
	pop	ds
	push	ss
	pop	es
	lea	di, lineCells
	cmp	al, 0
	je	@@text
	mov	ah, [bx].borderColour
	test	[bx].flags, WIDE_BORDER
	je	@@leftSide
	mov	al, BLANK
	stosw
@@leftSide:
	mov	al, verticalLine
	stosw
	push	ax			; the same character for the right side
@@text:
	mov	ah, [bx].textColour
	mov	al, BLANK
	rep	stosw
	cmp	[bx].borderKind, 0
	je	@@show
	pop	ax
	stosw
	test	[bx].flags, WIDE_BORDER
	je	@@show
	mov	al, BLANK
	stosw
@@show:
	mov	cl, [bx].outerLeft
	pop	ds
@@nextLine:
	push	dx
	push	cx
	mov	ch, dh
	push	cx
	push	ss
	lea	ax, lineCells
	push	ax
	push	oldWidth
	call	writeScreenPlace
	pop	cx
	pop	dx
	add	dh, step
	cmp	dh, dl
	jne	@@nextLine
	jmp	@@leave

; growing to the left or right: the lines get longer in the block, the last one first, and take the cells of the new columns
; from the screen.  Then the old edge goes over the screen column by column
extendLeftEdge	label	far
	mov	al, amount
	sub	es:[bx].outerLeft, al
	sub	es:[bx].textLeft, al
	call	fromLastLine
	mov	al, amount
	sub	ah, ah
	shl	ax, 1
	add	toInBlock, ax
	push	dx
@@nextLeft:
	mov	cx, oldWidth
	call	moveLineInBlock
	push	bx
	push	es
	push	dx
	mov	ah, dl
	mov	al, es:[bx].outerLeft
	push	ax
	push	blockSegment
	mov	al, amount
	sub	ah, ah
	mov	cx, ax
	shl	ax, 1
	neg	ax
	add	ax, toInBlock
	push	ax
	push	cx
	call	readScreenPlace
	pop	dx
	pop	es
	pop	bx
	call	lineBefore
	jge	@@nextLeft
	pop	dx			; the first and the last line again
	mov	ch, dh
	mov	cl, dl			; CX: the first line and the number of lines
	sub	cl, dh
	inc	cx
	mov	dl, es:[bx].outerLeft	; DL is the old edge, DH the new one
	mov	dh, dl
	add	dl, amount
	call	hideMouse
	call	readColumn
	call	makeColumn
	call	waitForRetrace
	mov	bx, ss
	sub	ax, ax
@@columnLeft:
	dec	dl			; the edge moves one column on
	lea	si, screenColumn
	call	columnToScreen
	inc	dl			; and leaves an empty column behind
	lea	si, newColumn
	call	columnToScreen
	dec	dl
	cmp	dl, dh
	ja	@@columnLeft
	call	showMouse
	jmp	@@leave

growRightEdge	label	far
	mov	al, amount
	add	es:[bx].outerRight, al
	add	es:[bx].textRight, al
	call	fromLastLine
	push	dx
@@nextRight:
	mov	cx, oldWidth
	call	moveLineInBlock
	push	bx
	push	es
	push	dx
	mov	ah, dl
	mov	al, es:[bx].outerRight
	sub	al, amount
	inc	ax
	push	ax
	push	blockSegment
	mov	ax, oldWidth
	shl	ax, 1
	add	ax, toInBlock
	push	ax
	mov	al, amount
	sub	ah, ah
	push	ax
	call	readScreenPlace
	pop	dx
	pop	es
	pop	bx
	call	lineBefore
	jge	@@nextRight
	pop	dx
	mov	ch, dh
	mov	cl, dl
	sub	cl, dh
	inc	cx
	mov	dl, es:[bx].outerRight
	mov	dh, dl
	sub	dl, amount
	call	hideMouse
	call	readColumn
	call	makeColumn
	call	waitForRetrace
	mov	bx, ss
	sub	ax, ax
@@columnRight:
	inc	dl
	lea	si, screenColumn
	call	columnToScreen
	dec	dl
	lea	si, newColumn
	call	columnToScreen
	inc	dl
	cmp	dl, dh
	jb	@@columnRight
	call	showMouse
	jmp	@@leave
@@inwards:
; inwards.  The block gets smaller in the end
	push	bx
	push	es:[bx].savedCells
	call	handleAddress
	mov	blockSegment, dx
	mov	blockOffset, ax
	pop	bx
	mov	es, pageSeg
	mov	al, edge
	sub	ah, ah
	shl	ax, 1
	shl	ax, 1
	xchg	si, ax
	jmp	dword ptr inwards[si]

; shrinking up or down: the border goes to its new line, and the lines that are free come back from the block
trimTopEdge	label	far
	mov	dh, es:[bx].outerTop
	mov	dl, dh
	mov	al, amount
	sub	dl, al
	mov	es:[bx].outerTop, dl
	sub	es:[bx].textTop, al
	cmp	es:[bx].borderKind, 0	; the border first
	je	@@freeUpper
	call	moveBorder
@@freeUpper:
	sub	di, di
	dec	dx
	call	linesToScreen
	mov	ax, newSize		; the rest of the block begins at its start
	shr	ax, 1
	sub	di, di
	mov	si, moreCells
	neg	si
	call	moveInBlock
	jmp	@@cursor

reduceBottomEdge	label	far
	mov	dh, es:[bx].outerBottom
	mov	dl, dh
	mov	al, amount
	add	dl, al
	mov	es:[bx].outerBottom, dl
	add	es:[bx].textBottom, al
	cmp	es:[bx].borderKind, 0
	je	@@freeLower
	call	moveBorder
@@freeLower:
	mov	di, newSize
	inc	dx
	xchg	dl, dh
	call	linesToScreen
	jmp	@@cursor

; shrinking to the left or right: the edge goes back over the screen, and each column that it leaves comes from the block.
; Then the lines get shorter in the block, the first one first
trimLeftEdge	label	far
	call	fromFirstLine
	push	dx
	push	es
	push	bx
	mov	ch, dl
	mov	cl, dh
	sub	cl, dl
	inc	cx
	mov	dl, es:[bx].outerLeft
	mov	dh, dl
	sub	dh, amount
	call	hideMouse
	call	readColumn
	call	waitForRetrace
	lea	si, screenColumn
	mov	di, blockOffset
@@backLeft:
	sub	ax, ax
	inc	dl
	mov	bx, ss
	call	columnToScreen
	dec	dl
	mov	bx, blockSegment
	xchg	si, di			; now BX:DI = lineCells, SI is the block
	mov	ax, oldWidth		; between two lines of the block
	dec	ax
	shl	ax, 1
	call	columnToScreen
	xchg	si, di
	inc	di			; the next column of the block
	inc	di
	inc	dl
	cmp	dl, dh
	jb	@@backLeft
	call	showMouse
	pop	bx
	pop	es
	pop	dx
	mov	al, amount
	cbw
	shl	ax, 1
	sub	fromInBlock, ax
@@shorterLeft:
	mov	cx, newWidth
	call	moveLineInBlock
	call	lineAfter
	jbe	@@shorterLeft
	mov	al, amount
	sub	es:[bx].outerLeft, al
	sub	es:[bx].textLeft, al
	jmp	short @@cursor

reduceRightEdge	label	far
	call	fromFirstLine
	push	dx
	push	es
	push	bx
	mov	ch, dl
	mov	cl, dh
	sub	cl, dl
	inc	cx
	mov	dl, es:[bx].outerRight
	mov	dh, dl
	add	dh, amount
	call	hideMouse
	call	readColumn
	call	waitForRetrace
	lea	si, screenColumn
	mov	di, blockOffset
	mov	ax, oldWidth
	dec	ax
	shl	ax, 1
	add	di, ax
@@backRight:
	sub	ax, ax
	dec	dl
	mov	bx, ss
	call	columnToScreen
	inc	dl
	mov	bx, blockSegment
	xchg	si, di
	mov	ax, oldWidth
	dec	ax
	shl	ax, 1
	call	columnToScreen
	xchg	si, di
	dec	di
	dec	di
	dec	dl
	cmp	dl, dh
	ja	@@backRight
	call	showMouse
	pop	bx
	pop	es
	pop	dx
@@shorterRight:
	mov	cx, newWidth
	call	moveLineInBlock
	call	lineAfter
	jbe	@@shorterRight
	mov	al, amount
	add	es:[bx].outerRight, al
	add	es:[bx].textRight, al
@@cursor:
; the cursor stays inside of the text
	push	es
	push	bx
	push	bx
	call	cursorPlaceOf
	pop	bx
	pop	es
	mov	cx, word ptr es:[bx].textRight
	cmp	ah, ch
	jbe	@@bottom
	mov	ah, ch
@@bottom:
	cmp	al, cl
	jbe	@@right
	mov	al, cl
@@right:
	mov	cx, word ptr es:[bx].textLeft
	cmp	ah, ch
	jae	@@top
	mov	ah, ch
@@top:
	cmp	al, cl
	jae	@@left
	mov	al, cl
@@left:
	push	es:[bx].savedCells
	mov	es:[bx].cursorAt, ax
	push	ax
	call	setScreenCursor
	push	newSize
	call	resizeHandle
@@leave:
	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret	4
movePageEdge	endp

; keepLines: the lines DL to DH of the screen, in the direction -step, go to their places in the block
keepLines	proc	near
	push	dx
@@next:
	push	dx
	push	es
	push	bx
	mov	cx, word ptr es:[bx].outerLeft
	mov	ah, dl
	mov	al, cl
	push	ax
	push	blockSegment
	mov	al, dl
	sub	al, ch
	mov	cx, oldWidth
	mul	cl
	shl	ax, 1
	add	ax, blockOffset
	push	ax
	push	cx
	call	readScreenPlace
	pop	bx
	pop	es
	pop	dx
	sub	dl, step
	cmp	dl, dh
	jne	@@next
	pop	dx
	ret
keepLines	endp

; linesToScreen: the lines DH to DL of the screen come from the block, which has them from byte DI on
linesToScreen	proc	near
	push	bx
	push	es
	mov	cl, es:[bx].outerLeft
@@next:
	push	cx
	push	dx
	mov	ch, dh
	push	cx
	push	blockSegment
	mov	ax, di
	add	ax, blockOffset
	push	ax
	mov	ax, oldWidth
	push	ax
	shl	ax, 1
	add	di, ax
	call	writeScreenPlace
	pop	dx
	pop	cx
	inc	dh
	cmp	dh, dl
	jbe	@@next
	pop	es
	pop	bx
	ret
linesToScreen	endp

; lineBefore, lineAfter: the two offsets in the block go to the line before or after; so does DL, and the flags say how it is
; to DH
lineBefore	proc	near
	push	bx
	push	es
	mov	ax, oldWidth
	shl	ax, 1
	sub	fromInBlock, ax
	mov	ax, newWidth
	shl	ax, 1
	sub	toInBlock, ax
	dec	dl
	cmp	dl, dh
	pop	es
	pop	bx
	ret
lineBefore	endp

lineAfter	proc	near
	push	bx
	push	es
	mov	ax, oldWidth
	shl	ax, 1
	add	fromInBlock, ax
	mov	ax, newWidth
	shl	ax, 1
	add	toInBlock, ax
	inc	dl
	cmp	dl, dh
	pop	es
	pop	bx
	ret
lineAfter	endp

; moveLineInBlock: CX cells from fromInBlock to toInBlock
moveLineInBlock	proc	near
	push	bx
	push	dx
	push	es
	mov	ax, blockSegment
	push	ax
	push	fromInBlock
	push	ax
	push	toInBlock
	push	cx
	call	copyCells
	pop	es
	pop	dx
	pop	bx
	ret
moveLineInBlock	endp

; fromLastLine: sets the two offsets for the last line and newWidth; DL = the last line, DH = the first
fromLastLine	proc	near
	mov	dl, es:[bx].outerBottom
	mov	dh, es:[bx].outerTop
	sub	ah, ah
	mov	al, dl
	sub	al, dh
	shl	ax, 1
	mov	cx, ax
	mul	byte ptr oldWidth
	add	ax, blockOffset
	mov	fromInBlock, ax
	xchg	cx, ax
	mul	amount
	add	ax, cx
	mov	toInBlock, ax
	mov	al, amount
	add	byte ptr newWidth, al
	ret
fromLastLine	endp

; fromFirstLine: the same for the first line; DL = the first line, DH = the last.  A title that is too long now loses its end
fromFirstLine	proc	near
	mov	dh, es:[bx].outerBottom
	mov	dl, es:[bx].outerTop
	mov	ax, blockOffset
	mov	fromInBlock, ax
	mov	toInBlock, ax
	mov	al, amount
	add	byte ptr newWidth, al
	cmp	es:[bx].borderKind, 0
	je	@@leave
	mov	al, byte ptr newWidth
	dec	ax
	dec	ax
	test	es:[bx].flags, WIDE_BORDER
	je	@@haveRoom
	dec	ax
	dec	ax
@@haveRoom:
	cmp	al, es:[bx].titleLength
	jae	@@leave
	mov	es:[bx].titleLength, al
@@leave:
	ret
fromFirstLine	endp

; moveInBlock: AX cells from cell SI to cell DI
moveInBlock	proc	near
	push	bx
	push	cx
	push	dx
	push	es
	shl	si, 1
	les	bx, blockOffset
	add	si, bx
	push	es
	push	si
	shl	di, 1
	add	di, bx
	push	es
	push	di
	push	ax
	call	copyCells
	pop	es
	pop	dx
	pop	cx
	pop	bx
	ret
moveInBlock	endp

; moveBorder: the page's line DH of the screen to line DL
moveBorder	proc	near
	push	bx
	push	dx
	push	es
	mov	al, es:[bx].outerLeft
	mov	ah, dh
	push	ax
	mov	ah, dl
	push	ax
	push	oldWidth
	call	copyOnScreen
	pop	es
	pop	dx
	pop	bx
	ret
moveBorder	endp

; readColumn: column DL of the screen into screenColumn.  CL lines from line CH on, as for all that follows
readColumn	proc	near
	push	ax
	push	di
	push	es
	push	ss
	pop	es
	lea	di, screenColumn
	sub	ax, ax
	call	columnFromScreen
	pop	es
	pop	di
	pop	ax
	ret
readColumn	endp

; makeColumn: newColumn = the border's horizontal lines with blank text in between
makeColumn	proc	near
	push	ax
	push	bx
	push	cx
	push	di
	push	es
	mov	ah, es:[bx].borderColour
	mov	bh, es:[bx].textColour
	mov	al, horizontalLine
	mov	bl, BLANK
	push	ss
	pop	es
	lea	di, newColumn
	sub	ch, ch
	dec	cx
	dec	cx
	stosw
	xchg	bx, ax
	rep	stosw
	xchg	bx, ax
	stosw
	pop	es
	pop	di
	pop	cx
	pop	bx
	pop	ax
	ret
makeColumn	endp

; hideMouse, showMouse: if there is one
hideMouse	proc	near
	cmp	mousePresent, 0
	je	@@leave
	push	ax
	mov	ax, MOUSE_HIDE
	int	33h
	pop	ax
@@leave:
	ret
hideMouse	endp

showMouse	proc	near
	cmp	mousePresent, 0
	je	@@leave
	mov	ax, MOUSE_SHOW
	int	33h
@@leave:
	ret
showMouse	endp

; columnFromScreen: column DL of the screen to ES:DI.  AX = the distance of the cells there, less a word
columnFromScreen	proc	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	es
	push	ds
	xchg	si, ax
	mov	al, ch
	sub	ch, ch
	mov	dh, textColumns
	mul	dh
	add	al, dl
	adc	ah, 0
	shl	ax, 1
	xchg	si, ax
	mov	dl, dh
	sub	dh, dh
	dec	dx
	shl	dx, 1
	xchg	dx, ax
	cmp	snow, 0
	mov	ds, videoSegment
	jmp	@@begin

; columnToScreen: the other way, from BX:SI
columnToScreen	label	near
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	es
	push	ds
	xchg	di, ax
	mov	al, ch
	sub	ch, ch
	mov	dh, textColumns
	mul	dh
	add	al, dl
	adc	ah, 0
	shl	ax, 1
	xchg	di, ax
	mov	dl, dh
	sub	dh, dh
	dec	dx
	shl	dx, 1
	mov	es, videoSegment
	cmp	snow, 0
	mov	ds, bx
@@begin:
	je	@@quick			; the flags are still those of the comparison of snow
	xchg	bx, ax
	mov	ah, cl
	mov	cx, dx
	mov	dx, STATUS_PORT
@@snow:
	cli				; one word in each horizontal retrace
@@wait1:
	in	al, dx
	ror	al, 1
	jb	@@wait1
@@wait2:
	in	al, dx
	ror	al, 1
	jae	@@wait2
	movsw
	sti
	add	di, cx
	add	si, bx
	dec	ah
	jne	@@snow
	jmp	short @@done
@@quick:
	movsw
	add	di, dx
	add	si, ax
	loop	@@quick
@@done:
	pop	ds
	pop	es
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
columnFromScreen	endp

; waitForRetrace: to the beginning of the vertical retrace
waitForRetrace	proc	near
	push	ax
	push	dx
	mov	dx, crtcPort
	add	dl, 6
@@inRetrace:
	in	al, dx
	and	al, VERTICAL_RETRACE
	jne	@@inRetrace
@@waiting:
	in	al, dx
	and	al, VERTICAL_RETRACE
	je	@@waiting
	pop	dx
	pop	ax
	ret
waitForRetrace	endp

PAGEEDGE_TEXT	ends
	end
