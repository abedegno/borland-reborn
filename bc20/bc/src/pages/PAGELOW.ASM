; /* target: seg110 */
; /* place: PAGELOW_TEXT seg110:0006 */
; /* place: _DATA DS:8744 */
; /* place: _BSS DS:D5D6 */
; /* opts: /mu */
; PAGELOW.ASM: the text pages, the part that is always in memory: lines of a page wherever they are, showing and hiding,
; the border, the cursor.  All functions work on the page in use, unless they get another.
;
; void firstPiece(unsigned coveredPage, char line, char left, char right)	divides a part of a line of the screen into pieces,
; int nextPiece(void)			see PIECES.INC.  The cells of the next piece, or 0
; void readLine(char line, char left, char right, void far *text)	cells left to right of a line of the screen; text is
; void writeLine(char line, char left, char right, void far *text)	where column 0 would be.  What cellParts says is moved
; unsigned cursorPlaceOf(unsigned ofPage)
; unsigned placeInText(unsigned place)	from a place in the text, from 1, to one of the screen, from 0
; int cursorFormOf(unsigned ofPage)
; int formOfCursor(char kind)		CURSOR_...
; void placeCursor(void)		gives the cursor to the highest page that is shown
; void exchangeText(void)		the page's block and the place of the page on the screen
; void moveBlock(char newState)		only in one direction, and only for a page that nothing covers: HIDDEN gives the
;					screen what was under the page, SHOWN keeps it in the block
; void exchangeAndShow(void), exchangeAndHide(void)
; void clearText(void)
; void drawBorder(char onlyTitle)	with onlyTitle just the line that has the title
; void findCovers(void)			sets textCovered and pageCovered
	include	PAGES.INC
	extrn	handleAddress:far
	extrn	readBlock:far, readScreenAt:far, readScreenPlace:far
	extrn	writeBlock:far, writeScreenAt:far, writeScreenPlace:far
	extrn	screenCursor:far, screenCursorForm:far, setScreenCursor:far, setCursorForm:far

SCREEN_LINES	equ	25
EGA		equ	4		; adapterKind
EGA_MONOCHROME	equ	20h
MONOCHROME_PORT	equ	3b4h
CURSOR_OFF	equ	2000h		; in the form

; the characters of a border, a record of borderTable
BORDER		struc
leftUpper	db	?
rightUpper	db	?
leftLower	db	?
rightLower	db	?
horizontal	db	?
vertical	db	?
BORDER		ends
pattern	equ	<[bp-1ah]>		; in drawBorder: the record
flagsNow equ	<byte ptr [bp-0bch]>
borderCells equ	<[bp-0bah]>

_DATA	segment	word public 'DATA'
; three functions each: for a block, for an offset in the video memory, for a place on the screen
writers	dd	writeBlock, writeScreenAt, writeScreenPlace
readers	dd	readBlock, readScreenAt, readScreenPlace
FOR_OFFSET	equ	4
FOR_PLACE	equ	8
_DATA	ends

_BSS	segment	word public 'BSS'
	public	ownCells, coverCells, pieceWidth, screenOffset, ownOffset, coverOffset, pieceColumn
ownCells	dw	?		; see PIECES.INC
coverCells	dw	?
pieceWidth	dw	?
screenOffset	dw	?
ownOffset	dw	?
coverOffset	dw	?
pieceColumn	dw	?
coverMap	db	MAX_COLUMNS dup (?)	; for each column of the line the number of the lowest page over this one, or 0
columnsLeft	dw	?
pieceLine	db	?
_BSS	ends

fromLine	equ	<byte ptr [bp+0eh]>
coveredPage	equ	<word ptr [bp+0ch]>
fromColumn	equ	<byte ptr [bp+0ch]>
line	equ	<byte ptr [bp+0ah]>
toColumn	equ	<byte ptr [bp+0ah]>
left	equ	<byte ptr [bp+8]>
textSegment	equ	<word ptr [bp+8]>
right	equ	<byte ptr [bp+6]>
textOffset	equ	<word ptr [bp+6]>
ofPage	equ	<word ptr [bp+6]>
place	equ	<word ptr [bp+6]>
kind	equ	<byte ptr [bp+6]>
newState	equ	<byte ptr [bp+6]>
onlyTitle	equ	<byte ptr [bp+6]>
movers	equ	<word ptr [bp-2]>
textWidth	equ	<word ptr [bp-2]>
blockSegment	equ	<word ptr [bp-2]>
colour	equ	<byte ptr [bp-2]>
rightBottom	equ	<word ptr [bp-2]>
lowest	equ	<byte ptr [bp-3]>
block	equ	<word ptr [bp-4]>
blockOffset	equ	<[bp-4]>
rightmost	equ	<byte ptr [bp-4]>
leftTop	equ	<word ptr [bp-4]>
lineNow	equ	<byte ptr [bp-5]>
inBlock	equ	<word ptr [bp-6]>
toOffset	equ	<word ptr [bp-6]>
leftmost	equ	<byte ptr [bp-6]>
outerRightBottom	equ	<word ptr [bp-6]>
bottom	equ	<byte ptr [bp-7]>
exRight	equ	<byte ptr [bp-8]>
lineWidth	equ	<word ptr [bp-8]>
outerLeftTop	equ	<word ptr [bp-8]>
exLine	equ	<byte ptr [bp-9]>
exLeft	equ	<byte ptr [bp-0ah]>
linesToMove	equ	<byte ptr [bp-0ah]>
rightCharacter	equ	<byte ptr [bp-0ah]>
leftCharacter	equ	<byte ptr [bp-0ch]>
linesToDraw	equ	<byte ptr [bp-0eh]>
titleEnd	equ	<byte ptr [bp-10h]>
titleStart	equ	<byte ptr [bp-12h]>
titleCells	equ	<byte ptr [bp-14h]>
blanks	equ	<[bp-0a0h]>
blankBottom	equ	<byte ptr [bp-0a1h]>
blankRight	equ	<byte ptr [bp-0a2h]>
blankLine	equ	<byte ptr [bp-0a3h]>
blankLeft	equ	<byte ptr [bp-0a4h]>
blockCells	equ	<[bp-0aah]>
shownCells	equ	<[bp-14ah]>

PAGELOW_TEXT	segment	byte public 'code'
	assume	cs:PAGELOW_TEXT, ds:DGROUP
	public	firstPiece, nextPiece, readLine, writeLine, cursorPlaceOf, placeInText, cursorFormOf
	public	formOfCursor, placeCursor, exchangeText, moveBlock, exchangeAndShow, exchangeAndHide
	public	clearText, drawBorder, findCovers

; where a cell of the screen is in a page's block: ES:SI the page, AL the line, BL the column.  Gives AX = the offset and
; BX = the block
blockPlace	proc	near
	sub	al, es:[si].outerTop
	mov	ah, es:[si].outerRight
	sub	ah, es:[si].outerLeft
	inc	ah
	mul	ah
	add	al, bl
	adc	ah, 0
	sub	al, es:[si].outerLeft
	sbb	ah, 0
	shl	ax, 1
	mov	bx, es:[si].savedCells
	ret
blockPlace	endp

firstPiece	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	al, line
	mul	textColumns
	add	al, left
	adc	ah, 0
	shl	ax, 1
	mov	screenOffset, ax
	mov	es, pageSeg		; ES:SI = the page
	mov	si, coveredPage
	mov	al, line
	sub	ah, ah
	mov	pieceLine, al
	mov	bl, left
	call	blockPlace
	mov	ownOffset, ax
	mov	ownCells, bx
	push	ds
	push	ds
	push	es
	pop	ds
	pop	es
	mov	di, offset DGROUP:coverMap
	sub	ax, ax			; coverMap = 0
	mov	cx, MAX_COLUMNS/2
	cld
	rep	stosw
	assume	es:DGROUP
	mov	bx, es:topPage		; from the highest page down, so that the lowest one over the page is the last to write its number
	assume	es:nothing
	jmp	short @@enough
@@page:
	cmp	[bx].state, SHOWN
	jne	@@next
	mov	al, [bx].outerTop
	cmp	al, line
	ja	@@next
	mov	al, [bx].outerBottom
	cmp	al, line
	jb	@@next
	mov	dl, [bx].outerLeft
	sub	dh, dh
	mov	di, offset DGROUP:coverMap
	add	di, dx			; the columns of this page
	mov	ax, bx
	mov	dl, size PAGE_RECORD
	div	dl
	mov	cl, [bx].outerRight
	sub	cl, [bx].outerLeft
	inc	cx
	sub	ch, ch
	rep	stosb
@@next:
	mov	bx, [bx].below
@@enough:
	cmp	bx, si
	jne	@@page
	pop	ds
	sub	ax, ax
	mov	pieceWidth, ax
	mov	al, left
	mov	pieceColumn, ax
	neg	ax			; how many columns the pieces have together
	add	al, right
	adc	ah, 0
	inc	ax
	mov	columnsLeft, ax
	pop	di
	pop	si
	pop	bp
	ret	8
firstPiece	endp

nextPiece	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	ax, pieceWidth
	add	pieceColumn, ax
	shl	ax, 1
	add	screenOffset, ax
	add	ownOffset, ax
	push	ds
	pop	es
	mov	di, pieceColumn
	add	di, offset DGROUP:coverMap
	mov	cx, columnsLeft
	mov	dx, cx
	jcxz	@@haveEnd
	mov	al, es:[di]		; the first column of the piece
	cld
	repe	scasb
	je	@@haveEnd
	inc	cx
@@haveEnd:
	sub	dx, cx			; DX = the columns with the same number
	je	@@none
	mov	coverCells, NO_BLOCK
	or	al, al
	je	@@counted		; no page: the screen has it
	mov	ah, size PAGE_RECORD
	mul	ah
	mov	es, pageSeg
	mov	si, ax
	mov	al, pieceLine
	mov	bl, byte ptr pieceColumn
	call	blockPlace
	mov	coverCells, bx
	mov	coverOffset, ax
@@counted:
	sub	columnsLeft, dx
@@none:
	xchg	dx, ax
	mov	pieceWidth, ax
	pop	di
	pop	si
	pop	bp
	ret
nextPiece	endp

readLine	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 2
	push	si
	mov	ax, offset DGROUP:readers
	jmp	short @@begin

writeLine	label	far
	push	bp
	mov	bp, sp
	dec	sp
	dec	sp
	push	si
	mov	ax, offset DGROUP:writers
@@begin:
	mov	movers, ax
	LOAD_PAGE	si
	cmp	es:[si].state, HIDDEN
	je	@@hidden
	cmp	pageCovered, 0
	jne	@@pieces
	mov	ah, fromLine
	mov	al, fromColumn
	push	ax
	mov	cl, toColumn
	sub	cl, al
	inc	cx
	sub	ch, ch
	push	textSegment
	sub	ah, ah
	mov	bl, cellParts
	and	bl, CELLS
	cmp	bl, CELLS
	jne	@@toScreen
	shl	ax, 1
@@toScreen:
	add	ax, textOffset
	push	ax
	push	cx
	mov	bx, movers
	add	bx, FOR_PLACE
	call	dword ptr [bx]
	jmp	@@done
@@hidden:
	cmp	es:[si].savedCells, NO_BLOCK
	je	@@done
; a hidden page: its block has the text
	mov	al, fromLine
	mov	bl, fromColumn
	mov	cl, toColumn
	sub	cl, bl
	inc	cx
	call	blockPlace
	push	ax
	push	bx
	push	textSegment
	mov	al, fromColumn
	sub	ah, ah
	mov	bl, cellParts
	and	bl, CELLS
	cmp	bl, CELLS
	jne	@@haveText
	shl	ax, 1
@@haveText:
	add	ax, textOffset
	push	ax
	sub	ch, ch
	push	cx
	mov	bx, movers
	call	dword ptr [bx]
@@done:
	jmp	short @@leave
@@pieces:
	push	pageInUse
	push	word ptr fromLine
	push	word ptr fromColumn
	push	word ptr toColumn
	call	firstPiece
	jmp	short @@next
@@piece:
	mov	ax, coverCells
	cmp	ax, NO_BLOCK
	mov	bx, movers
	je	@@onScreen
	push	coverOffset
	push	coverCells
	jmp	short @@haveTarget
@@onScreen:
	push	screenOffset
	add	bx, FOR_OFFSET
@@haveTarget:
	push	textSegment
	mov	ax, pieceColumn
	mov	cl, cellParts
	and	cl, CELLS
	cmp	cl, CELLS
	jne	@@haveColumn
	shl	ax, 1
@@haveColumn:
	add	ax, textOffset
	push	ax
	push	pieceWidth
	call	dword ptr [bx]
@@next:
	call	nextPiece
	or	ax, ax
	jne	@@piece
@@leave:
	pop	si
	mov	sp, bp
	pop	bp
	ret	0ah
readLine	endp

cursorPlaceOf	proc	far
	push	bp
	mov	bp, sp
	mov	es, pageSeg
	mov	bx, ofPage
	cmp	bx, cursorPage
	je	@@onScreen
	mov	ax, es:[bx].cursorAt
	jmp	short @@leave
@@onScreen:
	push	es
	push	bx
	call	screenCursor
	pop	bx
	pop	es
	mov	es:[bx].cursorAt, ax
@@leave:
	pop	bp
	ret	2
cursorPlaceOf	endp

placeInText	proc	far
	push	bp
	mov	bp, sp
	push	ds
	mov	bx, pageInUse
	mov	ds, pageSeg
	mov	ax, place
	mov	cx, word ptr [bx].textLeft
	mov	dx, word ptr [bx].textRight
	mov	bx, [bx].cursorAt
	pop	ds
	or	al, al
	jne	@@column
	mov	al, bl
	jmp	short @@haveColumn
@@column:
	dec	ax
	add	al, cl
	cmp	al, dl
	jbe	@@haveColumn
	mov	al, dl
@@haveColumn:
	or	ah, ah
	jne	@@line
	mov	ah, bh
	jmp	short @@leave
@@line:
	dec	ah
	add	ah, ch
	cmp	ah, dh
	jbe	@@leave
	mov	ah, dh
@@leave:
	pop	bp
	ret	2
placeInText	endp

cursorFormOf	proc	far
	push	bp
	mov	bp, sp
	mov	es, pageSeg
	mov	bx, ofPage
	cmp	bx, cursorPage
	je	@@onScreen
	mov	ax, es:[bx].cursorForm
	jmp	short @@leave
@@onScreen:
	push	es
	push	bx
	call	screenCursorForm
	pop	bx
	pop	es
	mov	es:[bx].cursorForm, ax
@@leave:
	pop	bp
	ret	2
cursorFormOf	endp

formOfCursor	proc	far
	push	bp
	mov	bp, sp
	mov	cl, kind
	cmp	cl, CURSOR_HIDDEN
	jne	@@visible
	push	pageInUse
	call	cursorFormOf
	or	ax, CURSOR_OFF
	jmp	short @@leave
@@visible:
	mov	ax, 7			; the last line of a letter: 8 lines, or 14 on a monochrome screen with 25 lines
	cmp	crtcPort, MONOCHROME_PORT
	jne	@@haveLast
	mov	al, 0dh
	cmp	textRows, SCREEN_LINES
	je	@@haveLast
	mov	al, 7
@@haveLast:
	cmp	cl, CURSOR_BLOCK
	je	@@leave
	mov	ah, al
	dec	ah
	cmp	textRows, SCREEN_LINES
	je	@@leave
	test	adapterKind, EGA
	je	@@leave
	test	adapterKind, EGA_MONOCHROME
	jne	@@leave
	mov	ax, 600h		; an EGA with 8 lines to a letter wants the last line 0 for a cursor at the foot
@@leave:
	pop	bp
	ret	2
formOfCursor	endp

placeCursor	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	es, pageSeg
	mov	di, topPage
	jmp	short @@enough
@@look:
	cmp	es:[di].state, SHOWN
	jne	@@next
	test	es:[di].flags, IS_SHADOW
	je	@@found
@@next:
	mov	di, es:[di].below
@@enough:
	or	di, di
	jne	@@look
@@found:
	mov	si, cursorPage
	cmp	di, si
	je	@@leave
	push	es			; the old page keeps its cursor
	push	si
	call	cursorPlaceOf
	push	si
	call	cursorFormOf
	pop	es
	mov	es:[si].cursorForm, ax
	mov	cursorPage, di
	push	es
	push	es:[di].cursorAt
	call	setScreenCursor
	pop	es
	push	es:[di].cursorForm
	call	setCursorForm
@@leave:
	pop	di
	pop	si
	pop	bp
	ret
placeCursor	endp

exchangeText	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 14ah
	push	si
	push	di
	LOAD_PAGE	bx
	mov	ax, word ptr es:[bx].outerLeft
	mov	word ptr exLeft, ax
	xchg	cx, ax
	mov	ax, word ptr es:[bx].outerRight
	mov	word ptr exRight, ax
	sub	al, cl
	sub	ah, ah
	inc	ax
	mov	textWidth, ax
	mov	ax, es:[bx].savedCells
	mov	block, ax
	sub	ax, ax
	mov	inBlock, ax
@@line:
	mov	al, exLine
	cmp	al, bottom
	jbe	@@begin
	jmp	@@leave
@@begin:
	push	word ptr exLine
	push	word ptr exLeft
	push	word ptr exRight
	push	ss
	lea	ax, shownCells
	push	ax
	call	readLine
	push	block
	call	handleAddress
	push	ds
	mov	ds, dx
	mov	si, inBlock
	push	ss
	pop	es
	lea	di, blockCells
	mov	al, exLeft
	sub	ah, ah
	shl	ax, 1
	add	di, ax
	mov	cx, textWidth
	cld
	rep	movsw
	pop	ds
	push	word ptr exLine
	push	word ptr exLeft
	push	word ptr exRight
	push	ss
	lea	ax, blockCells
	push	ax
	call	writeLine
	push	block
	call	handleAddress
	mov	es, dx
	mov	di, inBlock
	push	ds
	push	ss
	pop	ds
	lea	si, shownCells
	mov	al, exLeft
	sub	ah, ah
	shl	ax, 1
	add	si, ax
	mov	cx, textWidth
	cld
	rep	movsw
	pop	ds
	mov	ax, textWidth
	shl	ax, 1
	add	inBlock, ax
	inc	exLine
	jmp	@@line
@@leave:
	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret
exchangeText	endp

moveBlock	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 0ah
	LOAD_PAGE	bx
	mov	al, newState
	mov	es:[bx].state, al
	mov	ax, es:[bx].savedCells
	cmp	ax, NO_BLOCK
	je	@@cursor
	mov	ax, word ptr es:[bx].outerRight
	mov	cx, word ptr es:[bx].outerLeft
	sub	ax, cx
	inc	ah
	inc	ax
	mov	linesToMove, ah
	sub	ah, ah
	mov	lineWidth, ax
	mov	al, ch
	mul	textColumns
	add	al, cl
	adc	ah, 0
	shl	ax, 1
	mov	toOffset, ax
	push	es:[bx].savedCells
	call	handleAddress
	mov	blockSegment, dx
	mov	blockOffset, ax
@@line:
	push	toOffset
	les	ax, blockOffset
	push	es
	push	ax
	push	lineWidth
	cmp	newState, HIDDEN
	je	@@hide
	call	readScreenAt
	jmp	short @@next
@@hide:
	call	writeScreenAt
@@next:
	mov	ax, lineWidth
	shl	ax, 1
	add	blockOffset, ax
	mov	al, textColumns
	sub	ah, ah
	shl	ax, 1
	add	toOffset, ax
	dec	linesToMove
	jne	@@line
@@cursor:
	call	placeCursor
	mov	sp, bp
	pop	bp
	ret	2
moveBlock	endp

exchangeAndShow	proc	far
	push	bp
	mov	bp, sp
	LOAD_PAGE	bx
	cmp	es:[bx].state, SHOWN
	je	@@leave
	mov	es:[bx].state, SHOWN
	call	exchangeText
	call	placeCursor
@@leave:
	pop	bp
	ret
exchangeAndShow	endp

exchangeAndHide	proc	far
	push	bp
	mov	bp, sp
	LOAD_PAGE	bx
	cmp	es:[bx].state, HIDDEN
	je	@@leave
	push	es
	push	bx
	call	exchangeText
	pop	bx
	pop	es
	mov	es:[bx].state, HIDDEN
	call	placeCursor
@@leave:
	pop	bp
	ret
exchangeAndHide	endp

clearText	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 0a4h
	push	di
	LOAD_PAGE	bx
	mov	ax, word ptr es:[bx].textRight
	mov	word ptr blankRight, ax
	mov	ax, word ptr es:[bx].textLeft
	mov	word ptr blankLeft, ax
	mov	es:[bx].cursorAt, ax	; the cursor goes to the first place of the text
	cmp	bx, cursorPage
	jne	@@blanks
	push	bx
	push	es
	push	ax
	call	setScreenCursor
	pop	es
	pop	bx
@@blanks:
	mov	al, BLANK
	mov	ah, es:[bx].textColour
	mov	cx, MAX_COLUMNS
	push	ss
	pop	es
	lea	di, blanks
	cld
	rep	stosw
@@line:
	push	word ptr blankLine
	push	word ptr blankLeft
	push	word ptr blankRight
	push	ss
	lea	ax, blanks
	push	ax
	call	writeLine
	mov	al, blankLine
	inc	al
	mov	blankLine, al
	cmp	al, blankBottom
	jbe	@@line
	pop	di
	mov	sp, bp
	pop	bp
	ret
clearText	endp

drawBorder	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 0bch
	push	si
	push	di
	LOAD_PAGE	bx
	mov	ax, word ptr es:[bx].outerLeft
	mov	word ptr leftmost, ax
	mov	ax, word ptr es:[bx].outerRight
	mov	word ptr rightmost, ax
	mov	al, es:[bx].borderColour
	mov	colour, al
	mov	al, es:[bx].titleLength
	mov	titleCells, al
	mov	al, es:[bx].flags
	mov	flagsNow, al
	mov	al, es:[bx].borderKind
	cmp	al, 0
	je	@@leave
	mul	borderSize
	add	ax, word ptr borderTable
	mov	si, ax
	push	word ptr borderTable+2
	call	handleAddress
	push	ds
	mov	ds, dx
	add	si, ax
	push	ss
	pop	es
	lea	di, pattern
	mov	cx, size BORDER
	cld
	rep	movsb
	pop	ds
	mov	linesToDraw, 1		; the upper line: a corner, horizontal lines with a gap for the title, a corner
	mov	al, pattern.leftUpper
	mov	leftCharacter, al
	mov	al, pattern.rightUpper
	mov	rightCharacter, al
	call	borderLines
	cmp	onlyTitle, 0
	jne	@@leave
	mov	al, lowest		; the lines in between: the gap takes all of them
	sub	al, lineNow
	mov	linesToDraw, al
	mov	al, pattern.vertical
	mov	leftCharacter, al
	mov	rightCharacter, al
	mov	al, rightmost
	sub	al, leftmost
	dec	ax
	test	flagsNow, WIDE_BORDER
	je	@@haveGap
	dec	ax
	dec	ax
@@haveGap:
	mov	titleCells, al
	call	borderLines
	mov	linesToDraw, 1
	mov	al, pattern.leftLower
	mov	leftCharacter, al
	mov	al, pattern.rightLower
	mov	rightCharacter, al
	mov	titleCells, 0		; the lower line has no title
	call	borderLines
@@leave:
	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret	2
drawBorder	endp

; linesToDraw lines of the border from lineNow on: leftCharacter, horizontal lines, rightCharacter.  Each is written in two
; parts, up to titleStart and from titleEnd on, and what is between them stays as it is
borderLines	proc	near
	mov	bl, leftmost
	mov	bh, rightmost
	mov	al, bh
	sub	al, bl
	dec	ax
	sub	ch, ch
	mov	cl, al
	test	flagsNow, WIDE_BORDER
	pushf
	je	@@narrow
	dec	cx
	dec	cx
@@narrow:
	sub	al, titleCells		; the columns that are left without the title, half of them on each side
	shr	al, 1
	mov	ah, al
	adc	al, ch
	add	bl, ah
	mov	titleStart, bl
	sub	bh, al
	mov	titleEnd, bh
	push	ss			; the line in memory, from the left side of the page
	pop	es
	lea	di, borderCells
	mov	al, leftmost
	sub	ah, ah
	shl	ax, 1
	add	di, ax
	mov	ah, colour
	popf
	pushf
	je	@@corner
	mov	al, BLANK
	stosw
@@corner:
	mov	al, leftCharacter
	stosw
	mov	al, pattern.horizontal
	rep	stosw
	mov	al, rightCharacter
	stosw
	popf
	je	@@begin
	mov	al, BLANK
	stosw
@@begin:
	jmp	short @@enough
@@line:
	mov	bl, lineNow
	push	bx
	push	word ptr titleEnd
	push	word ptr rightmost
	push	ss
	lea	cx, borderCells
	push	cx			; first for the part on the right, then for the one on the left
	push	bx
	push	word ptr leftmost
	push	word ptr titleStart
	push	ss
	push	cx
	call	writeLine
	call	writeLine
	inc	lineNow
@@enough:
	dec	linesToDraw
	jns	@@line
	ret
borderLines	endp

findCovers	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 8
	push	di
	push	si
	LOAD_PAGE	di
	mov	ax, word ptr es:[di].textLeft
	mov	leftTop, ax
	mov	ax, word ptr es:[di].textRight
	mov	rightBottom, ax
	mov	ax, word ptr es:[di].outerLeft
	mov	outerLeftTop, ax
	mov	ax, word ptr es:[di].outerRight
	mov	outerRightBottom, ax
	sub	al, al
	mov	textCovered, al
	mov	pageCovered, al
	mov	si, topPage
	jmp	short @@enough
@@page:
	mov	es, pageSeg
	cmp	es:[si].state, SHOWN
	jne	@@next
	mov	ax, rightBottom
	mov	cx, word ptr es:[si].outerLeft
	cmp	al, cl
	jb	@@notText
	cmp	ah, ch
	jb	@@notText
	mov	ax, leftTop
	mov	cx, word ptr es:[si].outerRight
	cmp	al, cl
	ja	@@notText
	cmp	ah, ch
	ja	@@notText
	mov	al, -1			; it covers the text, and so the rectangle, too: nothing more to find
	mov	textCovered, al
	mov	pageCovered, al
	jmp	short @@leave
@@notText:
	cmp	pageCovered, 0
	jne	@@next
	mov	ax, outerRightBottom
	mov	cx, word ptr es:[si].outerLeft
	cmp	al, cl
	jb	@@next
	cmp	ah, ch
	jb	@@next
	mov	ax, outerLeftTop
	mov	cx, word ptr es:[si].outerRight
	cmp	al, cl
	ja	@@next
	cmp	ah, ch
	ja	@@next
	mov	pageCovered, -1
@@next:
	mov	si, es:[si].below
@@enough:
	cmp	di, si
	jne	@@page
@@leave:
	pop	si
	pop	di
	mov	sp, bp
	pop	bp
	ret
findCovers	endp

PAGELOW_TEXT	ends
	end
