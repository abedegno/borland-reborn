; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:0020 */
; /* opts: /mu */
; /* in 3.0: 70 at 06EC */
; PAGECELL.ASM: a rectangle of the page in use, from and to memory.
;
; void readCells(char left, char top, char right, char bottom, void far *text, char onlyCharacters)
; void writeCells(char left, char top, char right, char bottom, void far *text, char onlyCharacters)
;
; The places are in the page, from 1; lastError says BAD_PLACE when they are not all in its text.  The text has a
; word for each cell, or with onlyCharacters a byte; its segment may be a handle.
	include	PAGES.INC
	extrn	farAddress:far, readLine:far, writeLine:far

left	equ	<byte ptr [bp+12h]>
top	equ	<byte ptr [bp+10h]>
right	equ	<byte ptr [bp+0eh]>
bottom	equ	<byte ptr [bp+0ch]>
text	equ	<word ptr [bp+8]>
onlyCharacters	equ	<byte ptr [bp+6]>
writing	equ	<byte ptr [bp-2]>

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	readCells, writeCells

readCells	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 2
	sub	al, al
	jmp	short readOrWrite

writeCells	label	far
	push	bp
	mov	bp, sp
	dec	sp
	dec	sp
	mov	al, 1
readOrWrite:
	mov	writing, al
	WHOLE_CELLS
	LOAD_PAGE	bx
	mov	al, left
	mov	ah, top
	mov	cl, right
	mov	ch, bottom
	cmp	es:[bx].borderKind, 0
	jne	@@inBorder
	dec	ah			; no border: line 1 is the first one of the rectangle
	dec	ax
	dec	ch
	dec	cx
@@inBorder:
	mov	dx, word ptr es:[bx].outerLeft
	add	ax, dx
	add	cx, dx
	mov	dx, word ptr es:[bx].outerRight
	test	es:[bx].flags, WIDE_BORDER
	je	@@check
	inc	ax
	inc	cx
	dec	dx
@@check:				; against the rectangle: the border's own cells pass
	cmp	al, cl
	ja	@@bad
	cmp	cl, dl
	ja	@@bad
	cmp	ah, ch
	ja	@@bad
	cmp	ch, dh
	jbe	@@good
@@bad:
	mov	lastError, BAD_PLACE
	jmp	short @@leave
@@good:
	mov	bl, cl
	sub	bl, al
	sub	bh, bh
	inc	bx
	shl	bx, 1			; bytes of a line
	mov	dl, al
	sub	dh, dh
	shl	dx, 1
	cmp	onlyCharacters, 0
	je	@@begin
	mov	cellParts, CHARACTERS
	shr	bx, 1
	shr	dx, 1
@@begin:
	sub	text, dx		; readLine wants the address of column 0
	jmp	short @@enough
@@line:
	push	ax
	push	bx
	push	cx
	xchg	al, ah
	push	ax
	xchg	al, ah
	push	ax
	push	cx
	push	text+2
	push	text
	call	farAddress
	push	dx
	push	ax
	cmp	writing, 0
	jne	@@write
	call	readLine
	jmp	short @@next
@@write:
	call	writeLine
@@next:
	pop	cx
	pop	bx
	pop	ax
	add	text, bx
	inc	ah
@@enough:
	cmp	ah, ch
	jbe	@@line
@@leave:
	mov	sp, bp
	pop	bp
	ret	0eh
readCells	endp

PAGES_TEXT	ends
	end
