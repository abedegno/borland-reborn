; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:0223 */
; /* opts: /mu */
; /* in 3.0: 70 at 08EF */
; SETBORDR.ASM: void setBorder(char kind, char colour): draws the border of the page in use anew.  Only for a page that
; was opened with a border, because the rectangle of the text does not change.  SAME_COLOUR keeps the colour.
	include	PAGES.INC
	extrn	drawBorder:far

kind	equ	<byte ptr [bp+8]>
colour	equ	<byte ptr [bp+6]>

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	setBorder

setBorder	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	LOAD_PAGE	bx
	mov	al, kind
	and	al, BORDER_KIND
	mov	es:[bx].borderKind, al
	mov	al, colour
	cmp	al, SAME_COLOUR
	je	@@draw
	mov	es:[bx].borderColour, al
@@draw:
	sub	ax, ax
	push	ax
	call	drawBorder
	pop	bp
	ret	4
setBorder	endp

PAGES_TEXT	ends
	end
