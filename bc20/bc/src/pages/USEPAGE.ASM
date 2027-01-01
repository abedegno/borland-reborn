; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:04B9 */
; /* opts: /mu */
; /* in 3.0: 70 at 0B85 */
; USEPAGE.ASM: unsigned usePage(unsigned page): the page for the calls that follow.  Returns the one before.
	include	PAGES.INC
	extrn	findCovers:far

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	usePage

usePage	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	mov	ax, [bp+6]
	xchg	ax, pageInUse
	push	ax
	call	findCovers
	pop	ax
	pop	bp
	ret	2
usePage	endp

PAGES_TEXT	ends
	end
