; /* target: ovr337 */
; /* place: PAGEPILE_TEXT ovr337:0535 */
; /* opts: /mu */
; /* in 3.0: 70 at 116F */
; OVERPAGE.ASM: void putOver(unsigned lowerPage): puts the page in use directly over another one.  It must be hidden.
	include	PAGES.INC
	extrn	findCovers:far

lowerPage	equ	<word ptr [bp+6]>

PAGEPILE_TEXT	segment	byte public 'CODE'
	assume	cs:PAGEPILE_TEXT, ds:DGROUP
	public	putOver

putOver	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	WHOLE_CELLS
	mov	ax, pageInUse
	or	ax, ax
	jne	@@page
@@notPossible:
	mov	lastError, NOT_POSSIBLE
	jmp	short @@leave
@@page:
	mov	es, pageSeg
	mov	si, ax
	cmp	es:[si].state, HIDDEN
	jne	@@notPossible
	mov	di, lowerPage
	cmp	es:[di].state, 0
	je	@@notPossible		; the other one has a record that is not in use
	cmp	si, di
	je	@@leave
	mov	ax, es:[di].above
	cmp	ax, pageInUse
	je	@@leave			; it lies there already
; take it out of the chain
	mov	bx, es:[si].above
	mov	ax, es:[si].below
	or	bx, bx
	je	@@wasHighest
	mov	es:[bx].below, ax
	jmp	short @@out
@@wasHighest:
	mov	topPage, ax
@@out:
	xchg	bx, ax
	mov	es:[bx].above, ax
; and put it in again
	mov	bx, es:[di].above
	mov	es:[si].above, bx
	mov	es:[si].below, di
	mov	es:[di].above, si
	or	bx, bx
	je	@@nowHighest
	mov	es:[bx].below, si
	jmp	short @@find
@@nowHighest:
	mov	topPage, si
@@find:
	call	findCovers
@@leave:
	pop	di
	pop	si
	pop	bp
	ret	2
putOver	endp

PAGEPILE_TEXT	ends
	end
