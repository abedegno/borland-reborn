; /* target: ovr372 */
; /* place: PLACEOUT_TEXT ovr372:0000 */
; /* opts: /mu */
; /* in 3.0: 71 at 06C2 */
; PLACEOUT.ASM: unsigned placeOnScreen(unsigned place): from a place in the text of the page in use to one on the screen,
; both counted from 0
	include	PAGES.INC

PLACEOUT_TEXT	segment	byte public 'CODE'
	assume	cs:PLACEOUT_TEXT, ds:DGROUP
	public	placeOnScreen

placeOnScreen	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	LOAD_PAGE	bx
	mov	cx, word ptr es:[bx].textLeft
	mov	ax, [bp+6]
	add	ax, cx
	pop	bp
	ret	2
placeOnScreen	endp

PLACEOUT_TEXT	ends
	end
