; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:041A */
; /* opts: /mu */
; /* in 3.0: 70 at 0AE6 */
; PAGEAT.ASM: unsigned pageAt(unsigned at, unsigned far *place): the highest shown page that has the place at of the
; screen, counted from 1; NO_PAGE if none has.  *place becomes the place in the page, as writeCells counts it: the
; text begins with 1, and 0 is the border.  Shadows do not count.
	include	PAGES.INC

at	equ	<word ptr [bp+0ah]>
place	equ	<dword ptr [bp+6]>

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	pageAt

pageAt	proc	far
	push	bp
	mov	bp, sp
	push	si
	WHOLE_CELLS
	mov	ax, at
	dec	ah
	dec	ax
	mov	si, topPage
	jmp	short @@look
@@next:
	or	si, si
	je	@@none			; that was the screen itself
	mov	si, es:[si].below
@@look:
	mov	es, pageSeg
	cmp	es:[si].state, SHOWN
	jne	@@next
	ifndef	TC101
	test	es:[si].flags, IS_SHADOW
	jne	@@next
	endif
	mov	bx, word ptr es:[si].outerLeft
	mov	cx, word ptr es:[si].outerRight
	cmp	al, bl
	jb	@@next
	cmp	al, cl
	ja	@@next
	cmp	ah, bh
	jb	@@next
	cmp	ah, ch
	ja	@@next
	sub	ax, bx
	cmp	es:[si].borderKind, 0
	jne	@@border
	inc	ah
	inc	ax
	jmp	short @@found
@@border:				; the empty column counts as a part of the border
	test	es:[si].flags, WIDE_BORDER
	je	@@found
	or	al, al
	je	@@found
	dec	al
	mov	bl, es:[si].outerRight
	sub	bl, es:[si].outerLeft
	dec	bx
	cmp	al, bl
	jne	@@found
	dec	al
@@found:
	les	bx, place
	mov	es:[bx], ax
	xchg	si, ax
	jmp	short @@leave
@@none:
	mov	ax, NO_PAGE
@@leave:
	pop	si
	pop	bp
	ret	6
pageAt	endp

PAGES_TEXT	ends
	end
