; /* target: ovr337 */
; /* place: PAGEPILE_TEXT ovr337:0000 */
; /* opts: /mu */
; /* in 3.0: 70 at 0C3A */
; CLOSPAGE.ASM: void closePage(void): the page in use disappears with its shadow, its block and its record are free
; again.  Then the page that has the cursor is in use.
	include	PAGES.INC
	ifndef	TC101
	extrn	closeBothShadows:far
	endif
	extrn	moveBlock:far, exchangeAndHide:far, freeHandle:far, freeRecord:far

PAGEPILE_TEXT	segment	byte public 'CODE'
	assume	cs:PAGEPILE_TEXT, ds:DGROUP
	public	closePage

closePage	proc	far
	push	bp
	mov	bp, sp
	push	di
	push	si
	WHOLE_CELLS
	mov	ax, pageInUse
	or	ax, ax
	jne	@@page
	jmp	@@leave
@@page:
	mov	es, pageSeg
	mov	di, ax
	ifndef	TC101
	test	es:[di].flags, HAS_SHADOW
	je	@@shadowDone
	call	closeBothShadows
	LOAD_PAGE	di
@@shadowDone:
	endif
	cmp	es:[di].state, SHOWN
	jne	@@hidden
	cmp	es:[di].savedCells, NO_BLOCK
	je	@@uncovered
	mov	al, pageCovered
	or	al, al
	jne	@@covered
@@uncovered:
	push	es
	mov	ax, HIDDEN
	push	ax
	call	moveBlock
	jmp	short @@hiddenNow
@@covered:
	push	es
	call	exchangeAndHide
@@hiddenNow:
	pop	es
@@hidden:
	mov	ax, es:[di].savedCells
	cmp	ax, NO_BLOCK
	je	@@blockDone
	push	es
	push	ax
	call	freeHandle
	pop	es
@@blockDone:
	mov	ax, cursorPage
	mov	pageInUse, ax
	sub	al, al
	mov	textCovered, al
	mov	pageCovered, al
	mov	si, es:[di].above
	push	es:[di].below
	push	di
	call	freeRecord		; keeps the number of the page below on the stack
	pop	ax			; the page below
	cmp	topPage, di
	jne	@@below
	mov	topPage, ax
@@below:
	mov	es, pageSeg
	mov	di, ax
	mov	es:[di].above, si
	or	si, si
	je	@@leave
	mov	es, pageSeg
	mov	es:[si].below, di
@@leave:
	pop	si
	pop	di
	pop	bp
	ret
closePage	endp

PAGEPILE_TEXT	ends
	end
