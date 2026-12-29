; /* target: ovr344 */
; /* place: PAGES_TEXT ovr344:0024 */
; /* opts: /mu */
; MOVECURS.ASM: void moveCursor(char column, char line): the cursor of the page in use, in its text, from 1.  0 leaves the
; column or the line as it is
	include	PAGES.INC
	extrn	placeInText:far, setScreenCursor:far

column	equ	<byte ptr [bp+8]>
line	equ	<byte ptr [bp+6]>

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	moveCursor

moveCursor	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	mov	al, column
	mov	ah, line
	push	ax
	call	placeInText
	LOAD_PAGE	bx
	mov	es:[bx].cursorAt, ax
	cmp	bx, cursorPage
	jne	@@leave
	push	ax
	call	setScreenCursor
@@leave:
	pop	bp
	ret	4
moveCursor	endp

PAGES_TEXT	ends
	end
