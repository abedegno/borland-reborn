; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:04FC */
; /* opts: /mu */
; /* in 3.0: 70 at 0A8B */
; SHOWPAGE.ASM: void showPage(char withText): puts the page in use and its shadow on the screen.  With withText the page
; appears with the text it has; without, its place on the screen stays as it is until somebody writes there.
	include	PAGES.INC
	ifndef	TC101
	extrn	showShadows:far
	endif
	extrn	moveBlock:far, exchangeAndShow:far

withText	equ	<byte ptr [bp+6]>

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	showPage

showPage	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	LOAD_PAGE	bx
	cmp	es:[bx].state, HIDDEN
	jne	@@leave
	ifndef	TC101
	test	es:[bx].flags, HAS_SHADOW
	je	@@shadowDone
	call	showShadows
	LOAD_PAGE	bx
@@shadowDone:
	endif
	cmp	withText, 0
	jne	@@withText
	mov	ax, SHOWN
	push	ax
	call	moveBlock
	jmp	short @@leave
@@withText:
	call	exchangeAndShow
@@leave:
	pop	bp
	ret	2
showPage	endp

PAGES_TEXT	ends
	end
