; /* target: ovr337 */
; /* place: PAGEPILE_TEXT ovr337:00A8 */
; /* opts: /mu */
; /* in 3.0: 70 at 0CE2 */
; RAISPAGE.ASM: void raisePage(char draw): puts the page in use over all others.  Where it was covered, its text now comes
; to the screen, or with draw 0 only the blocks change and somebody has to write there.
	include	PAGES.INC
	include	PIECES.INC
	extrn	handleAddress:far, copyCells:far, readScreenAt:far, writeScreenAt:far
	extrn	firstPiece:far, nextPiece:far, placeCursor:far

draw	equ	<word ptr [bp+6]>
drawPiece	equ	<byte ptr [bp+4]>
lineCells	equ	<[bp-0a0h]>
lastLine	equ	<byte ptr [bp-0a1h]>
right	equ	<byte ptr [bp-0a2h]>
line	equ	<byte ptr [bp-0a3h]>
left	equ	<byte ptr [bp-0a4h]>

PAGEPILE_TEXT	segment	byte public 'CODE'
	assume	cs:PAGEPILE_TEXT, ds:DGROUP
	public	raisePage

raisePage	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	WHOLE_CELLS
	mov	ax, pageInUse
	or	ax, ax
	je	@@leave
	cmp	ax, topPage
	je	@@leave
	mov	es, pageSeg
	mov	di, ax
	cmp	es:[di].state, SHOWN
	jne	@@uncovered
	cmp	pageCovered, 0
	je	@@uncovered
	push	draw
	call	exchangePieces
@@uncovered:
	mov	ax, pageInUse
	mov	es, pageSeg
	mov	bx, ax
	mov	di, es:[bx].below
	mov	si, es:[bx].above
	mov	es:[di].above, si
	mov	es:[si].below, di
	mov	di, topPage
	mov	es:[di].above, bx
	mov	es:[bx].below, di
	sub	ax, ax
	mov	es:[bx].above, ax
	mov	topPage, bx
	mov	textCovered, al
	mov	pageCovered, al
	call	placeCursor
@@leave:
	pop	di
	pop	si
	pop	bp
	ret	2
raisePage	endp

; exchangePieces(char draw): for each piece of the page that is covered.  The page's text is in the block of the
; lowest page over it, and that page now covers what was under this page, so the blocks change places in a circle:
; the page's block gets what the screen shows, the block over it what the page's block had, the screen the text.
; ES:DI is the record.
exchangePieces	proc	near
	inc	bp
	push	bp
	mov	bp, sp
	sub	sp, 0a4h
	mov	ax, word ptr es:[di].outerLeft
	mov	word ptr left, ax
	mov	ax, word ptr es:[di].outerRight
	mov	word ptr right, ax
@@line:
	mov	al, line
	cmp	al, lastLine
	jbe	@@begin
	jmp	@@leave
@@begin:
	push	pageInUse
	push	word ptr line
	push	word ptr left
	push	word ptr right
	call	firstPiece
	jmp	short @@next
@@piece:
	cmp	coverCells, NO_BLOCK
	je	@@next
	push	ownCells
	call	handleAddress
	add	ax, ownOffset
	lea	bx, lineCells
	mov	cx, pieceColumn
	add	bx, cx
	add	bx, cx
; for copyCells below: what the page's block had goes to the block over it
	push	ss
	push	bx
	push	screenOffset
	push	dx
	push	ax
	mov	cx, pieceWidth
	push	cx
	push	dx
	push	ax
	push	ss
	push	bx
	push	cx
	call	copyCells
	call	readScreenAt
	push	coverCells
	call	handleAddress
	add	ax, coverOffset
	push	dx
	push	ax
	mov	cx, pieceWidth
	push	cx
	cmp	drawPiece, 0
	je	@@noDraw
	push	screenOffset
	push	dx
	push	ax
	push	cx
	call	writeScreenAt
@@noDraw:
	call	copyCells		; the arguments from above
@@next:
	call	nextPiece
	or	ax, ax
	jne	@@piece
	inc	line
	jmp	@@line
@@leave:
	mov	sp, bp
	pop	bp
	dec	bp
	ret	2
exchangePieces	endp

PAGEPILE_TEXT	ends
	end
