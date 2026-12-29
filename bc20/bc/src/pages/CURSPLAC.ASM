; /* target: ovr344 */
; /* place: PAGES_TEXT ovr344:0000 */
; /* opts: /mu */
; CURSPLAC.ASM: unsigned cursorPlace(void): where the cursor of the page in use is, in its text, from 1
	include	PAGES.INC
	extrn	cursorPlaceOf:far

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	cursorPlace

cursorPlace	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	push	pageInUse
	call	cursorPlaceOf
	LOAD_PAGE	bx
	mov	bx, word ptr es:[bx].textLeft
	sub	ax, bx
	inc	ah
	inc	ax
	pop	bp
	ret
cursorPlace	endp

PAGES_TEXT	ends
	end
