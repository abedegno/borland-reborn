; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:0154 */
; /* opts: /mu */
; /* in 3.0: 70 at 0820 */
; SETTITLE.ASM: void setTitle(char far *title, char colour): puts a title in the middle of the page's upper border.
; Without a border nothing happens.  A long title is cut to the width of the text; SAME_COLOUR stands for the
; border's colour.
	include	PAGES.INC
	extrn	farAddress:far, writeLine:far, drawBorder:far

titleText	equ	<word ptr [bp+8]>
colour	equ	<byte ptr [bp+6]>
titleSize	equ	<byte ptr [bp-2]>		; characters of the title
columns	equ	<byte ptr [bp-4]>
left	equ	<byte ptr [bp-6]>
lineCells	equ	<bp-0a6h>			; a whole line
from	equ	<bp-0a8h>

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	setTitle

setTitle	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 0a8h
	push	si
	push	di
	WHOLE_CELLS
	LOAD_PAGE	bx
	cmp	es:[bx].borderKind, 0
	jne	@@border
	jmp	@@leave
@@border:
	mov	al, es:[bx].textLeft
	mov	left, al
	neg	al
	add	al, es:[bx].textRight
	inc	ax
	mov	columns, al
	cmp	colour, SAME_COLOUR
	jne	@@length
	mov	al, es:[bx].borderColour
	mov	colour, al
@@length:
	push	titleText+2
	push	titleText
	call	farAddress
	mov	es, dx
	xchg	di, ax
	mov	cx, 0ffffh
	sub	ax, ax
	cld
	repne	scasb
	not	cx
	sub	di, cx			; back to the beginning
	dec	cx
	mov	ch, columns
	cmp	cl, ch
	jbe	@@fits
	mov	cl, ch
@@fits:
	mov	titleSize, cl
	sub	ch, cl
	shr	ch, 1
	add	ch, left
	mov	[from], ch
	push	ds
	mov	si, di
	push	es
	pop	ds
	push	ss
	pop	es
	lea	di, [lineCells]
	mov	cl, ch
	sub	ch, ch
	shl	cx, 1
	add	di, cx
	mov	cl, titleSize
	sub	ch, ch
	mov	al, colour
	jcxz	@@copied
@@next:
	movsb
	stosb
	loop	@@next
@@copied:
	pop	ds
	LOAD_PAGE	bx
	mov	al, titleSize
	mov	es:[bx].titleLength, al
	or	al, al
	je	@@drawn
	push	word ptr es:[bx].outerTop
	push	word ptr [from]
	add	al, [from]
	dec	al
	push	ax
	push	ss
	lea	ax, [lineCells]
	push	ax
	call	writeLine
@@drawn:
	mov	al, 0ffh		; only the upper border: the line beside the title
	push	ax
	call	drawBorder
@@leave:
	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret	6
setTitle	endp

PAGES_TEXT	ends
	end
