; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:03BF */
; /* opts: /mu */
; /* in 3.0: 70 at 0A8B */
; HIDEPAGE.ASM: void hidePage(char keep): takes the page in use and its shadow from the screen.  With keep the page's
; text is there when it is shown again; without, it is lost, and the page must not be covered.
	include	PAGES.INC
	ifndef	TC101
	extrn	hideShadow:far
	endif
	extrn	moveBlock:far, exchangeAndHide:far

keep	equ	<byte ptr [bp+6]>

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	hidePage

hidePage	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	LOAD_PAGE	bx
	cmp	es:[bx].state, SHOWN
	jne	@@leave
	ifndef	TC101
	test	es:[bx].flags, HAS_SHADOW
	je	@@shadowDone
	call	hideShadow
	LOAD_PAGE	bx
@@shadowDone:
	endif
	cmp	keep, 0
	jne	@@keep
	mov	ax, HIDDEN
	push	ax
	call	moveBlock
	jmp	short @@leave
@@keep:
	call	exchangeAndHide
@@leave:
	pop	bp
	ret	2
hidePage	endp

PAGES_TEXT	ends
	end
