; /* target: ovr352 */
; /* place: MOVEPAGE_TEXT ovr352:0000 */
; /* opts: /mu */
; /* in 3.0: 70 at 1BB6 */
; MOVEPAGE.ASM: void movePage(char direction, char distance): moves the page in use with its border over the screen, up, down, left
; or right.  A page that is shown must be the highest one, and somebody has to take care that it stays on the screen.
;
; The page goes up or down line by line: the lines that come under it are kept in its block and the ones that it leaves
; go back to the screen.  To the left and right all lines move by the whole distance at once.
	include	PAGES.INC
	extrn	handleAddress:far, copyCells:far, copyOnScreen:far, readScreenPlace:far, writeScreenPlace:far
	extrn	cursorPlaceOf:far, setScreenCursor:far

; directions
UP		equ	0
DOWN		equ	1
LEFT		equ	2
RIGHT		equ	3

direction	equ	<byte ptr [bp+8]>
distance	equ	<byte ptr [bp+6]>
blockSegment	equ	<word ptr [bp-2]>
blockOffset	equ	<[bp-4]>
lineStart	equ	<word ptr [bp-6]>
linesLeft	equ	<byte ptr [bp-8]>
uncovered	equ	<word ptr [bp-0ah]>
textWidth	equ	<word ptr [bp-0ch]>
lineCells	equ	<[bp-0ach]>

MOVEPAGE_TEXT	segment	byte public 'CODE'
	assume	cs:MOVEPAGE_TEXT, ds:DGROUP
	public	movePage

movePage	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 0ach
	push	si
	push	di
	WHOLE_CELLS
	mov	al, distance
	or	al, al
	jne	@@move
	jmp	@@leave
@@move:
	mov	linesLeft, al
	LOAD_PAGE	bx
	cmp	es:[bx].state, SHOWN
	je	@@shown
	jmp	@@places
@@shown:
	push	es:[bx].savedCells
	call	handleAddress
	mov	blockSegment, dx
	mov	blockOffset, ax
	LOAD_PAGE	bx
	mov	cl, es:[bx].outerRight	; the number of cells of a line
	sub	cl, es:[bx].outerLeft
	inc	cl
	sub	ch, ch
	mov	textWidth, cx
	cmp	direction, LEFT
	jb	@@vertical
	jmp	@@horizontal
@@vertical:
	jmp	@@next			; DL = the last line
@@up:
; up: the last line in the block goes to the screen in the end, the line over the page goes into the block as the first
	mov	di, lineStart
	shl	di, 1
	call	lineFromBlock
	mov	di, textWidth
	sub	si, si
	mov	ax, lineStart
	call	moveInBlock
	sub	di, di
	mov	al, es:[bx].outerTop
	dec	al
	call	keepLine		; the line over the page
	mov	dl, es:[bx].outerTop
	mov	dh, es:[bx].outerBottom
	mov	al, -1
	call	moveLines
	mov	ah, es:[bx].outerBottom
	mov	al, -1
	jmp	short @@moved
@@down:
	sub	di, di
	call	lineFromBlock
	sub	di, di
	mov	si, textWidth
	mov	ax, lineStart
	call	moveInBlock
	mov	di, lineStart
	mov	al, es:[bx].outerBottom
	inc	al			; the line under the page
	call	keepLine
	mov	dl, es:[bx].outerBottom
	mov	dh, es:[bx].outerTop
	mov	al, 1
	call	moveLines
	mov	ah, es:[bx].outerTop
	mov	al, 1
@@moved:
	add	es:[bx].outerTop, al
	add	es:[bx].outerBottom, al
	push	es
	push	bx
	mov	al, es:[bx].outerLeft	; the line that the page has left
	push	ax
	push	ss
	lea	ax, lineCells
	push	ax
	push	textWidth
	call	writeScreenPlace
	pop	bx
	pop	es
	dec	linesLeft
	je	@@linesDone
@@next:
	mov	dl, es:[bx].outerBottom
	call	startOfLine
	cmp	direction, DOWN
	je	@@down
	jmp	@@up
@@linesDone:
	jmp	@@places
@@horizontal:
	mov	al, distance
	sub	ah, ah
	mov	cx, textWidth
	cmp	ax, cx
	jbe	@@haveWidth
	xchg	cx, ax
@@haveWidth:
	mov	uncovered, ax		; no more than the page has columns
	mov	dl, es:[bx].outerTop
	cmp	direction, LEFT
	je	@@checkLeft
	jmp	@@checkRight
@@left:
	call	startOfLine
	add	ax, textWidth
	sub	ax, uncovered
	call	partFromBlock
	mov	di, lineStart
	mov	si, di
	add	di, uncovered
	mov	ax, textWidth
	sub	ax, uncovered
	call	moveInBlock
	mov	di, lineStart
	mov	al, es:[bx].outerLeft
	sub	al, distance
	call	keepPart
	mov	al, es:[bx].outerLeft
	mov	ah, al
	sub	ah, distance
	call	moveLine
	mov	al, es:[bx].outerRight
	sub	al, byte ptr uncovered
	inc	ax
	call	partToScreen
	inc	dl
@@checkLeft:
	cmp	dl, es:[bx].outerBottom
	jbe	@@left
	jmp	short @@places
@@right:
	call	startOfLine
	call	partFromBlock
	mov	di, lineStart
	mov	si, di
	add	si, uncovered
	mov	ax, textWidth
	sub	ax, uncovered
	call	moveInBlock
	mov	di, lineStart
	add	di, textWidth
	sub	di, uncovered
	mov	al, es:[bx].outerRight
	add	al, distance
	sub	al, byte ptr uncovered
	inc	ax
	call	keepPart
	mov	al, es:[bx].outerLeft
	mov	ah, al
	add	ah, distance
	call	moveLine
	mov	al, es:[bx].outerLeft
	call	partToScreen
	inc	dl
@@checkRight:
	cmp	dl, es:[bx].outerBottom
	jbe	@@right
@@places:
	sub	dx, dx			; from here on the places in the record; DX = the distance in both directions
	cmp	direction, LEFT
	jb	@@lines
	mov	dl, distance
	cmp	direction, RIGHT
	je	@@columns
	neg	dl
@@columns:
	add	es:[bx].outerLeft, dl
	add	es:[bx].outerRight, dl
	add	es:[bx].textLeft, dl
	add	es:[bx].textRight, dl
	jmp	short @@cursor
@@lines:
	mov	dh, distance
	cmp	direction, DOWN
	je	@@haveLines
	neg	dh
@@haveLines:
	cmp	es:[bx].state, SHOWN
	je	@@text
	add	es:[bx].outerTop, dh
	add	es:[bx].outerBottom, dh
@@text:
	add	es:[bx].textTop, dh	; the rectangle is right already when the page is shown and went up or down
	add	es:[bx].textBottom, dh
@@cursor:
	push	es
	push	bx
	push	dx
	push	bx
	call	cursorPlaceOf
	pop	dx
	pop	bx
	pop	es
	add	al, dl
	add	ah, dh
	mov	es:[bx].cursorAt, ax
	cmp	bx, cursorPage
	jne	@@leave
	push	ax
	call	setScreenCursor
@@leave:
	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret	4
movePage	endp

; moveLine: on the screen the line DL of the page from column AL to column AH
moveLine	proc	near
	push	bx
	push	dx
	push	es
	mov	bx, ax
	mov	ah, dl
	push	ax
	mov	al, bh
	push	ax
	push	textWidth
	call	copyOnScreen
	pop	es
	pop	dx
	pop	bx
	ret
moveLine	endp

; keepPart: what the screen has in line DL from column AL on, uncovered cells, goes into the block at cell DI
keepPart	proc	near
	push	bx
	push	dx
	push	es
	mov	ah, dl
	push	ax
	push	blockSegment
	shl	di, 1
	add	di, blockOffset
	push	di
	push	uncovered
	call	readScreenPlace
	pop	es
	pop	dx
	pop	bx
	ret
keepPart	endp

; keepLine: the same for the page's columns of line AL
keepLine	proc	near
	push	bx
	push	es
	xchg	al, ah
	mov	al, es:[bx].outerLeft
	push	ax
	push	blockSegment
	shl	di, 1
	add	di, blockOffset
	push	di
	push	textWidth
	call	readScreenPlace
	pop	es
	pop	bx
	ret
keepLine	endp

; partFromBlock: uncovered cells of the block from cell AX on, to lineCells
partFromBlock	proc	near
	push	es
	push	ds
	shl	ax, 1
	lds	si, blockOffset
	add	si, ax
	push	ss
	pop	es
	lea	di, lineCells
	mov	cx, uncovered
	cld
	rep	movsw
	pop	ds
	pop	es
	ret
partFromBlock	endp

; lineFromBlock: a line of the block from byte DI on, to lineCells
lineFromBlock	proc	near
	push	ds
	push	es
	lds	si, blockOffset
	add	si, di
	push	ss
	pop	es
	lea	di, lineCells
	mov	cx, textWidth
	cld
	rep	movsw
	pop	es
	pop	ds
	ret
lineFromBlock	endp

; partToScreen: uncovered cells of lineCells to line DL from column AL on
partToScreen	proc	near
	push	bx
	push	dx
	push	es
	mov	ah, dl
	push	ax
	push	ss
	lea	ax, lineCells
	push	ax
	push	uncovered
	call	writeScreenPlace
	pop	es
	pop	dx
	pop	bx
	ret
partToScreen	endp

; startOfLine: AX and lineStart = the first cell of line DL in the block
startOfLine	proc	near
	mov	al, dl
	sub	al, es:[bx].outerTop
	mul	byte ptr textWidth
	mov	lineStart, ax
	ret
startOfLine	endp

; moveInBlock: AX cells from cell SI to cell DI
moveInBlock	proc	near
	push	bx
	push	dx
	push	es
	or	ax, ax
	je	@@leave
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
@@leave:
	pop	es
	pop	dx
	pop	bx
	ret
moveInBlock	endp

; moveLines: moves the page's lines DL to DH on the screen by AL, up or down
moveLines	proc	near
	push	bx
	push	es
	mov	bl, es:[bx].outerLeft
	jmp	short @@move
@@next:
	sub	dl, al
@@move:
	push	ax
	push	bx
	push	dx
	mov	bh, dl
	push	bx
	add	bh, al
	push	bx
	push	textWidth
	call	copyOnScreen
	pop	dx
	pop	bx
	pop	ax
	cmp	dl, dh
	jne	@@next
	pop	es
	pop	bx
	ret
moveLines	endp

MOVEPAGE_TEXT	ends
	end
