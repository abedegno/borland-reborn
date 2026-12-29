; /* target: ovr344 */
; /* place: PAGES_TEXT ovr344:033A */
; /* opts: /mu */
; WRITEAT.ASM: void writeAt(char column, char line, char far *text): with the write options of the page in use
	include	PAGES.INC
	extrn	writeWith:far

column	equ	<word ptr [bp+0ch]>
line	equ	<word ptr [bp+0ah]>
textSegment	equ	<word ptr [bp+8]>
textOffset	equ	<word ptr [bp+6]>

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	writeAt

writeAt	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	push	column
	push	line
	push	textSegment
	push	textOffset
	LOAD_PAGE	bx
	push	es:[bx].writeOptions
	call	writeWith
	pop	bp
	ret	8
writeAt	endp

PAGES_TEXT	ends
	end
