; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:0542 */
; /* opts: /mu */
; /* in 3.0: 70 at 0C0E */
; PAGEERR.ASM: int pageError(void): the last error of the library, 0 for none
	include	PAGES.INC

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	pageError

pageError	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	mov	ax, lastError
	pop	bp
	ret
pageError	endp

PAGES_TEXT	ends
	end
