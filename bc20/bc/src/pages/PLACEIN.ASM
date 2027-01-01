; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:0550 */
; /* opts: /mu */
; /* in 3.0: 70 at 0C1C */
; PLACEIN.ASM: unsigned placeInPage(unsigned place): from a place on the screen to one in the text of the page in use,
; both counted from 0
	include	PAGES.INC

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	placeInPage

placeInPage	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	LOAD_PAGE	bx
	mov	cx, word ptr es:[bx].textLeft
	mov	ax, [bp+6]
	sub	ax, cx
	pop	bp
	ret	2
placeInPage	endp

PAGES_TEXT	ends
	end
