; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:000E */
; /* opts: /mu */
; /* in 3.0: 70 at 06DA */
; PAGERECD.ASM: struct page far *pageRecord(void): the record of the page in use
	include	PAGES.INC

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	pageRecord

pageRecord	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	mov	dx, pageSeg
	mov	ax, pageInUse
	pop	bp
	ret
pageRecord	endp

PAGES_TEXT	ends
	end
