; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:04D4 */
; /* opts: /mu */
; /* in 3.0: 70 at 0BA0 */
; SETCURS.ASM: void setCursor(int shape): the cursor of the page in use; it is on the screen when this page has it
	include	PAGES.INC
	extrn	setCursorForm:far

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	setCursor

setCursor	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	LOAD_PAGE	bx
	mov	ax, [bp+6]
	mov	es:[bx].cursorForm, ax
	cmp	bx, cursorPage
	jne	@@leave
	push	ax
	call	setCursorForm
@@leave:
	pop	bp
	ret	2
setCursor	endp

PAGES_TEXT	ends
	end
