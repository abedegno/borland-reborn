; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:049D */
; /* opts: /mu */
; /* in 3.0: 70 at 0B69 */
; SETWRITE.ASM: int setWriteOptions(int options): for typeText and writeAt in the page in use.  Returns the old ones.
	include	PAGES.INC

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	setWriteOptions

setWriteOptions	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	LOAD_PAGE	bx
	mov	ax, [bp+6]
	xchg	ax, es:[bx].writeOptions
	pop	bp
	ret	2
setWriteOptions	endp

PAGES_TEXT	ends
	end
