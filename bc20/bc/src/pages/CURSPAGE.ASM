; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:0264 */
; /* opts: /mu */
; /* in 3.0: 70 at 0000 */
; CURSPAGE.ASM: unsigned pageOfCursor(void): the page that has the cursor, the highest one that is shown
	include	PAGES.INC

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	pageOfCursor

pageOfCursor	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	mov	ax, cursorPage
	pop	bp
	ret
pageOfCursor	endp

PAGES_TEXT	ends
	end
