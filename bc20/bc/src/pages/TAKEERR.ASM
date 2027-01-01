; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:0272 */
; /* opts: /mu */
; /* in 3.0: 70 at 093E */
; TAKEERR.ASM: int takePageError(void): the last error of the library, and forgets it; 0 is none
	include	PAGES.INC

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	takePageError

takePageError	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	mov	ax, 0
	xchg	ax, lastError
	pop	bp
	ret
takePageError	endp

PAGES_TEXT	ends
	end
