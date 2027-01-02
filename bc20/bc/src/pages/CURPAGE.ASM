; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:0000 */
; /* opts: /mu */
; /* in 3.0: 70 at 06CC */
; CURPAGE.ASM: unsigned currentPage(void): the page in use
	include	PAGES.INC

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	currentPage

currentPage	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	mov	ax, pageInUse
	pop	bp
	ret
currentPage	endp

PAGES_TEXT	ends
	end
