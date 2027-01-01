; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:00E7 */
; /* opts: /mu */
; /* in 3.0: 70 at 07B3 */
; SETCOLOR.ASM: char setColour(char colour, char repaint): the colour for what is written to the page in use from now on.
; With repaint the text that is there gets it too.  Returns the old colour.
	include	PAGES.INC
	extrn	writeLine:far

colour	equ	<byte ptr [bp+8]>
repaint	equ	<byte ptr [bp+6]>
; two places
left	equ	<bp-54h>
line	equ	<bp-53h>
right	equ	<bp-52h>
lastLine equ	<bp-51h>
lineColours	equ	<bp-50h>		; MAX_COLUMNS bytes

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	setColour

setColour	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 54h
	push	di
	WHOLE_CELLS
	LOAD_PAGE	bx
	mov	al, colour
	xchg	al, es:[bx].textColour
	sub	ah, ah
	push	ax
	cmp	repaint, 0
	je	@@leave
	mov	ax, word ptr es:[bx].textLeft
	mov	[left], ax
	mov	ax, word ptr es:[bx].textRight
	mov	[right], ax
	push	ss
	pop	es
	lea	di, [lineColours]
	mov	cx, MAX_COLUMNS
	mov	al, colour
	cld
	rep	stosb
	mov	al, COLOURS
	mov	cellParts, al
	jmp	short @@enough
@@line:
	push	word ptr [line]
	push	word ptr [left]
	push	word ptr [right]
	push	ss
	lea	ax, [lineColours]
	push	ax
	call	writeLine
	inc	byte ptr [line]
@@enough:
	mov	al, [line]
	cmp	al, [lastLine]
	jbe	@@line
@@leave:
	pop	ax
	pop	di
	mov	sp, bp
	pop	bp
	ret	4
setColour	endp

PAGES_TEXT	ends
	end
