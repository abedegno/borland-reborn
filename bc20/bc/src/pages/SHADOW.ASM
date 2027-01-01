; /* target: ovr337 */
; /* place: PAGEPILE_TEXT ovr337:01D4 */
; /* opts: /mu */
; /* in 3.0: 70 at 0E0E */
; SHADOW.ASM: the shadow of a page.  It is two pages, one under the lower border and one beside the right one, which have
; the characters that are on the screen there, but in the shadow's colour.  They are flat copies: what changes under a
; shadow while it is shown does not come through.
;
; void castAShadow(char colour)	gives the page in use a shadow
; void showShadows(void)
; void hideShadow(void)
; void closeBothShadows(void)	the page has no shadow any more
; The other functions are for this file.  A shadow can be missing when there was no memory or no room: then its number is
; NO_PAGE.  1.01 has no shadows.
	include	PAGES.INC
	ifndef	TC101
	extrn	usePage:far, showPage:far, hidePage:far, closePage:far, openPage:far
	extrn	writeCells:far, readScreen:far

leftTop	equ	<word ptr [bp+0ah]>
given	equ	<word ptr [bp+8]>
rightBottom	equ	<word ptr [bp+8]>
show	equ	<byte ptr [bp+6]>
other	equ	<word ptr [bp+6]>
colour	equ	<word ptr [bp+6]>
before	equ	<word ptr [bp-2]>
textUnder	equ	<[bp-0a0h]>
pageBefore	equ	<word ptr [bp-0a2h]>

PAGEPILE_TEXT	segment	byte public 'CODE'
	assume	cs:PAGEPILE_TEXT, ds:DGROUP
	public	showGivenPage, showShadows, hideShadow, closeShadowPage, closeBothShadows, makeHalfShadow, castAShadow

; showGivenPage(unsigned page, char show): shows or hides a page and comes back to the one in use
showGivenPage	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 2
	cmp	given, NO_PAGE
	je	@@leave
	mov	ax, pageInUse
	mov	before, ax
	push	given
	call	usePage
	cmp	show, 0
	je	@@hide
	call	showPage
	jmp	short @@back
@@hide:
	call	hidePage
@@back:
	push	before
	call	usePage
@@leave:
	mov	sp, bp
	pop	bp
	ret	4
showGivenPage	endp

showShadows	proc	far
	push	bp
	mov	bp, sp
	LOAD_PAGE	bx
	mov	ax, 1
	push	es:[bx].bottomShadow
	push	ax
	push	es:[bx].rightShadow
	push	ax
	call	showGivenPage
	call	showGivenPage
	pop	bp
	ret
showShadows	endp

hideShadow	proc	far
	push	bp
	mov	bp, sp
	LOAD_PAGE	bx
	sub	ax, ax
	push	es:[bx].bottomShadow
	push	ax
	push	es:[bx].rightShadow
	push	ax
	call	showGivenPage
	call	showGivenPage
	pop	bp
	ret
hideShadow	endp

; closeShadowPage(unsigned page): closes a page and comes back to the one in use
closeShadowPage	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 2
	cmp	other, NO_PAGE
	je	@@leave
	mov	ax, pageInUse
	mov	before, ax
	push	other
	call	usePage
	call	closePage
	push	before
	call	usePage
@@leave:
	mov	sp, bp
	pop	bp
	ret	2
closeShadowPage	endp

closeBothShadows	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	LOAD_PAGE	bx
	test	es:[bx].flags, HAS_SHADOW
	je	@@leave
	and	es:[bx].flags, 0ffh-HAS_SHADOW
	push	es:[bx].bottomShadow
	push	es:[bx].rightShadow
	call	closeShadowPage
	call	closeShadowPage
@@leave:
	pop	bp
	ret
closeBothShadows	endp

; unsigned makeHalfShadow(unsigned leftTop, unsigned rightBottom, char colour): one of the two pages.  The places are
; those of the screen, from 1.  What lies outside of the screen is cut off
makeHalfShadow	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 0a2h
	mov	ax, pageInUse
	mov	pageBefore, ax
	mov	ax, rightBottom
	cmp	al, textColumns
	jbe	@@columnGood
	mov	al, textColumns
@@columnGood:
	mov	dl, textRows
	dec	dx			; DL = the last line but one.  The status line stays free
	cmp	ah, dl
	jbe	@@lineGood
	mov	ah, dl
@@lineGood:
	mov	rightBottom, ax
	mov	dx, leftTop
	cmp	al, dl
	jb	@@noRoom
	cmp	ah, dh
	jae	@@room
@@noRoom:
	mov	ax, NO_PAGE
	jmp	short @@leave
@@room:
	push	dx
	mov	dl, dh
	push	dx
	push	ax
	mov	al, ah
	push	ax
	mov	al, 0			; no border, and its colour
	push	ax
	push	ax
	push	colour
	mov	al, 0			; the cursor: CURSOR_HIDDEN
	push	ax
	mov	al, 1			; with a block, swappable
	push	ax
	mov	al, 1
	push	ax
	call	openPage
	cmp	ax, NO_PAGE
	je	@@leave
	LOAD_PAGE	bx
	or	es:[bx].flags, IS_SHADOW
	mov	ax, leftTop
	push	ax
	mov	al, ah
	push	ax
	mov	ax, rightBottom
	push	ax
	mov	al, ah
	push	ax
	push	ss
	lea	ax, textUnder
	push	ax
	mov	al, 1
	push	ax
	call	readScreen
	mov	al, 1			; from 1, 1
	push	ax
	push	ax
	mov	ax, rightBottom
	sub	ax, leftTop
	add	ax, 101h
	push	ax
	mov	al, ah
	push	ax
	push	ss
	lea	ax, textUnder
	push	ax
	mov	al, 1
	push	ax
	call	writeCells
	mov	ax, pageInUse
@@leave:
	push	ax
	push	pageBefore
	call	usePage
	pop	ax
	mov	sp, bp
	pop	bp
	ret	6
makeHalfShadow	endp

castAShadow	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	LOAD_PAGE	bx
	test	es:[bx].flags, HAS_SHADOW
	jne	@@leave
	mov	cx, word ptr es:[bx].outerLeft
	mov	dx, word ptr es:[bx].outerRight
; under the lower border: from the third column of the page to two columns right of it.  With small letters (more
; than 25 lines) a shadow is one column wide, not two
	add	cl, 3
	add	dx, 203h
	mov	ch, dh
	cmp	textRows, SCREEN_LINES
	jbe	@@below
	dec	cx
	dec	dx
@@below:
	push	cx
	push	dx
	push	cx
	push	dx
	push	colour
	call	makeHalfShadow
	LOAD_PAGE	bx
	mov	es:[bx].bottomShadow, ax
	pop	dx
	pop	cx
	dec	dh
	mov	cl, dl			; beside the right border: from the second line of the page
	mov	ch, es:[bx].outerTop
	add	ch, 2
	cmp	textRows, SCREEN_LINES
	ja	@@right
	dec	cx
@@right:
	push	cx
	push	dx
	push	colour
	call	makeHalfShadow
	LOAD_PAGE	bx
	mov	es:[bx].rightShadow, ax
	or	es:[bx].flags, HAS_SHADOW
	cmp	es:[bx].state, SHOWN
	jne	@@leave
	call	showShadows
@@leave:
	pop	bp
	ret	2
castAShadow	endp

PAGEPILE_TEXT	ends
	endif
	end
