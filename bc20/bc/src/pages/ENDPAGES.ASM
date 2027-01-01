; /* target: ovr339 */
; /* place: PAGEINIT_TEXT ovr339:0518 */
; /* opts: /mu */
; /* in 3.0: 70 at 1741 */
; ENDPAGES.ASM: int endPages(void): hides all pages, from the highest one down, frees their blocks and records; the last error
	include	PAGES.INC
	extrn	moveBlock:far, freeHandle:far, endRecords:far

PAGEINIT_TEXT	segment	byte public 'CODE'
	assume	cs:PAGEINIT_TEXT, ds:DGROUP
	public	endPages

endPages	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	lastError
	mov	si, topPage
	jmp	short @@test
@@next:
	mov	es, pageSeg
	mov	di, es:[si].below
	mov	ax, es:[si].savedCells
	cmp	ax, NO_BLOCK
	je	@@noBlock
	push	ax
	cmp	es:[si].state, SHOWN
	jne	@@free
	mov	pageInUse, si
	mov	al, 1
	push	ax
	call	moveBlock		; what was under it back on the screen
@@free:
	call	freeHandle
@@noBlock:
	mov	si, di
@@test:
	or	si, si
	jne	@@next
	call	endRecords
	pop	ax
	pop	di
	pop	si
	pop	bp
	ret
endPages	endp

PAGEINIT_TEXT	ends
	end
