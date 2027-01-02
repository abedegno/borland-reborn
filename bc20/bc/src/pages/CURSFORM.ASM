; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:0405 */
; /* opts: /mu */
; /* in 3.0: 70 at 0AD1 */
; CURSFORM.ASM: int cursorShape(char kind): the shape for setCursor; kind is CURSOR_HIDDEN, CURSOR_LINE or CURSOR_BLOCK
	include	PAGES.INC
	extrn	formOfCursor:far

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	cursorShape

cursorShape	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	push	word ptr [bp+6]
	call	formOfCursor
	pop	bp
	ret	2
cursorShape	endp

PAGES_TEXT	ends
	end
