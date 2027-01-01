; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:03AB */
; /* opts: /mu */
; /* in 3.0: 70 at 0A77 */
; CURSNOW.ASM: int cursorNow(void): the shape of the cursor in the page in use
	include	PAGES.INC
	extrn	cursorFormOf:far

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	cursorNow

cursorNow	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	push	pageInUse
	call	cursorFormOf
	pop	bp
	ret
cursorNow	endp

PAGES_TEXT	ends
	end
