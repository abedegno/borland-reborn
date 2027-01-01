; /* target: ovr344 */
; /* place: PAGETYPE_TEXT ovr344:0000 */
; /* opts: /mu */
; /* in 3.0: 70 at 1852 */
; CURSPLAC.ASM: unsigned cursorPlace(void): where the cursor of the page in use is, in its text, from 1
	include	PAGES.INC
	extrn	cursorPlaceOf:far

PAGETYPE_TEXT	segment	byte public 'CODE'
	assume	cs:PAGETYPE_TEXT, ds:DGROUP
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

PAGETYPE_TEXT	ends
	end
