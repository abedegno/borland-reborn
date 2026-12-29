; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:0284 */
; /* place: _BSS DS:D5C6 */
; /* opts: /mu */
; LINES.ASM: lines of a page one after another, quickly.  An editor window paints its text with these calls:
;
; void startLineDrawing(char line, char down)		the first line, from 1 (0 is the same), and the direction
; void drawLine(char far *text, char count)	the next line: count cells; the segment of text is a handle
; void stopLineDrawing(void)
;
; When nothing covers the text of the page, the lines go straight to the screen, and the mouse is hidden from startLineDrawing
; to stopLineDrawing.  The lines of the screen are taken to be 80 columns wide.  Otherwise each line goes to writeCells.
	include	PAGES.INC
	extrn	writeCells:far, handleAddress:far, copyToScreen:far

LINE_BYTES	equ	2*MAX_COLUMNS
TO_SCREEN	equ	80h		; for copyToScreen: the target is the screen

_BSS	segment	word public 'BSS'
linesIndirect	db	?		; not 0: with writeCells
lineRow		db	?		; the next line in the page, from 0
lineStep	db	?		; 1 or -1
linesLeft	db	?
lineWidth	db	?
lineOffset	dw	?		; the next line in the video memory
lineBytes	dw	?		; LINE_BYTES or -LINE_BYTES
_BSS	ends

count	equ	<byte ptr [bp+0ah]>
firstLine	equ	<byte ptr [bp+8]>
textHandle	equ	<word ptr [bp+8]>
down	equ	<byte ptr [bp+6]>
textOffset	equ	<word ptr [bp+6]>

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	startLineDrawing, drawLine, stopLineDrawing

startLineDrawing	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	sub	al, al
	LOAD_PAGE	bx
	cmp	es:[bx].state, SHOWN
	jne	@@indirect
	cmp	textCovered, 0
	je	@@direct
@@indirect:
	inc	ax
@@direct:
	mov	linesIndirect, al
	mov	al, firstLine
	sub	al, 1
	adc	al, 0			; 0 for the first line, too
	mov	dx, word ptr es:[bx].textRight	; the size of the text less 1
	sub	dx, word ptr es:[bx].textLeft
	cmp	al, dh
	jbe	@@lineGood
	mov	al, dh
@@lineGood:
	mov	lineRow, al
	mov	al, down
	cmp	al, 1
	sbb	al, al			; 1 or -1
	add	al, al
	inc	ax
	mov	lineStep, al
	and	al, al
	mov	al, lineRow
	js	@@left
	mov	ah, dh
	xchg	al, ah
	sub	al, ah
@@left:
	inc	al
	mov	linesLeft, al
	mov	al, dl
	inc	al
	mov	lineWidth, al
	cmp	linesIndirect, 0
	jne	@@leave
	mov	al, lineRow
	mov	dx, word ptr es:[bx].textLeft
	add	al, dh
	mov	ah, LINE_BYTES
	mul	ah
	sub	dh, dh
	add	ax, dx
	add	ax, dx
	mov	lineOffset, ax
	mov	ax, LINE_BYTES
	cmp	lineStep, 0
	jns	@@down
	neg	ax
@@down:
	mov	lineBytes, ax
	mov	ax, MOUSE_HIDE
	int	33h
@@leave:
	pop	bp
	ret	4
startLineDrawing	endp

drawLine	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	WHOLE_CELLS
	dec	linesLeft
	js	@@next
	mov	al, count
	or	al, al
	je	@@next
	cmp	al, lineWidth
	jbe	@@widthGood
	mov	al, lineWidth
@@widthGood:
	cmp	linesIndirect, 0
	jne	@@indirect
	push	ax
	push	textHandle
	call	handleAddress
	add	ax, textOffset
	xchg	si, ax
	pop	cx
	sub	ch, ch			; CX = the number of cells
	mov	es, videoSegment
	mov	di, lineOffset
	push	ds
	mov	ds, dx
	mov	dx, TO_SCREEN
	call	copyToScreen
	pop	ds
	jmp	short @@next
@@indirect:
	mov	dl, 1
	push	dx			; onlyCharacters comes last: these are the columns 1 to count of this line
	mov	dl, lineRow
	inc	dx
	push	dx
	push	ax
	push	dx
	les	bx, dword ptr textOffset
	push	es
	push	bx
	sub	ax, ax
	push	ax
	call	writeCells
@@next:
	mov	ax, lineBytes
	add	lineOffset, ax
	mov	al, lineStep
	add	lineRow, al
	pop	di
	pop	si
	pop	bp
	ret	6
drawLine	endp

stopLineDrawing	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	cmp	linesIndirect, 0
	jne	@@leave
	mov	ax, MOUSE_SHOW
	int	33h
@@leave:
	pop	bp
	ret
stopLineDrawing	endp

PAGES_TEXT	ends
	end
