; /* target: ovr337 */
; /* place: PAGEPILE_TEXT ovr337:03EA */
; /* opts: /mu */
; /* in 3.0: 70 at 1024 */
; OPENPAGE.ASM: unsigned openPage(char left, char top, char right, char bottom, char border, char borderColour,
;			char colour, char cursor, char withBlock, char swappable)
;
; Makes a new page, the highest and the one in use, and returns it; it is not on the screen yet.  The four numbers are
; the outer rectangle, from 1.  border is the kind, with WIDE_BORDER or without: a wide border lies one column further out
; on the left and right.  A colour SAME_COLOUR leaves the border or the text undrawn.  cursor is for cursorShape.
; Without a block (withBlock 0) a hidden page has no text.  swappable: the heap may swap the block out.
; NO_PAGE when there is no memory.
	include	PAGES.INC
	extrn	takeRecord:far, freeRecord:far, allocHandle:far, allowSwap:far
	extrn	drawBorder:far, clearText:far, screenCursorForm:far, formOfCursor:far

left	equ	<byte ptr [bp+18h]>
top	equ	<byte ptr [bp+16h]>
right	equ	<byte ptr [bp+14h]>
bottom	equ	<byte ptr [bp+12h]>
border	equ	<byte ptr [bp+10h]>
borderColourArg	equ	<byte ptr [bp+0eh]>
colour	equ	<byte ptr [bp+0ch]>
cursor	equ	<byte ptr [bp+0ah]>
withBlock	equ	<byte ptr [bp+8]>
swappable	equ	<byte ptr [bp+6]>

PAGEPILE_TEXT	segment	byte public 'CODE'
	assume	cs:PAGEPILE_TEXT, ds:DGROUP
	public	openPage

openPage	proc	far
	push	bp
	mov	bp, sp
	push	si
	WHOLE_CELLS
	call	takeRecord
	or	ax, ax
	je	@@noMemory
	xchg	si, ax
	mov	al, border
	mov	ah, al
	and	al, BORDER_KIND
	cmp	al, 0
	jne	@@flags
	and	ah, 0ffh-WIDE_BORDER	; nothing is wide without a border
@@flags:
	mov	border, ah
	mov	bl, left
	mov	bh, top
	mov	cl, right
	mov	ch, bottom
	dec	bh
	dec	ch
	dec	bx
	dec	cx
	test	border, WIDE_BORDER
	je	@@block
	dec	bx
	inc	cx
@@block:
	mov	ax, NO_BLOCK
	cmp	withBlock, 0
	je	@@noBlock
	mov	ax, cx
	sub	ax, bx			; two bytes for each cell of the rectangle
	inc	ah
	inc	ax
	mul	ah
	shl	ax, 1
	push	bx
	push	cx
	push	ax
	call	allocHandle
	cmp	ax, NO_BLOCK
	jne	@@haveBlock
	pop	cx
	pop	bx
	push	si
	call	freeRecord
@@noMemory:
	mov	ax, NO_PAGE
	jmp	@@leave
@@haveBlock:
	cmp	swappable, 0
	je	@@fill
	push	ax
	push	ax
	call	allowSwap
	pop	ax
@@fill:
	pop	cx
	pop	bx
@@noBlock:
	push	ds
	push	ax
	mov	ds, pageSeg
	mov	word ptr [si].outerRight, cx
	mov	word ptr [si].outerLeft, bx
	mov	al, border
	and	al, BORDER_KIND
	cmp	al, 0
	je	@@text
	inc	bh			; the text is inside of the border
	dec	ch
	inc	bx
	dec	cx
	test	border, WIDE_BORDER
	je	@@text
	inc	bx
	dec	cx
@@text:
	mov	word ptr [si].textRight, cx
	mov	word ptr [si].textLeft, bx
	pop	ax
	mov	[si].savedCells, ax
	sub	ax, ax
	mov	[si].writeOptions, ax
	mov	[si].titleLength, al
	mov	[si].above, ax
	mov	al, border
	mov	ah, al
	and	al, BORDER_KIND
	mov	[si].borderKind, al
	mov	border, al
	and	ah, 0ffh-BORDER_KIND
	mov	[si].flags, ah
	mov	al, borderColourArg
	mov	[si].borderColour, al
	mov	al, colour
	mov	[si].textColour, al
	mov	[si].state, HIDDEN
	push	ds
	pop	es
	pop	ds
	mov	ax, topPage		; over the page that was the highest
	mov	es:[si].below, ax
	mov	es, pageSeg
	mov	bx, ax
	mov	es:[bx].above, si
	mov	topPage, si
	mov	pageInUse, si
	sub	al, al
	mov	textCovered, al
	mov	pageCovered, al
	cmp	withBlock, 0
	je	@@drawn
	cmp	border, 0
	je	@@clear
	cmp	borderColourArg, SAME_COLOUR
	je	@@clear
	sub	ax, ax
	push	ax
	call	drawBorder
@@clear:
	cmp	colour, SAME_COLOUR
	je	@@drawn
	call	clearText
@@drawn:
	mov	es, pageSeg
	mov	ax, word ptr es:[si].textLeft
	mov	es:[si].cursorAt, ax
	push	es			; the page gets the cursor of the screen, for formOfCursor
	call	screenCursorForm
	pop	es
	mov	es:[si].cursorForm, ax
	push	es
	push	word ptr cursor
	call	formOfCursor
	pop	es
	mov	es:[si].cursorForm, ax
	xchg	si, ax
@@leave:
	pop	si
	pop	bp
	ret	14h
openPage	endp

PAGEPILE_TEXT	ends
	end
