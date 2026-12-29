; /* target: ovr344 */
; /* place: PAGES_TEXT ovr344:014D */
; /* opts: /mu */
; WRITECOL.ASM: void writeInColour(char column, char line, char far *text, char colour): with the options of the page in use,
; but in this colour.  When they name neither WRITE_TEXT nor WRITE_COLOUR, both are taken.
	include	PAGES.INC
	extrn	writeWith:far

column	equ	<word ptr [bp+0eh]>
line	equ	<word ptr [bp+0ch]>
textSegment	equ	<word ptr [bp+0ah]>
textOffset	equ	<word ptr [bp+8]>
colour	equ	<byte ptr [bp+6]>

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	writeInColour

writeInColour	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	push	column
	push	line
	push	textSegment
	push	textOffset
	LOAD_PAGE	bx
	mov	al, byte ptr es:[bx].writeOptions
	test	al, WRITE_TEXT+WRITE_COLOUR
	jne	@@colour
	or	al, WRITE_TEXT
@@colour:
	or	al, WRITE_COLOUR
	mov	ah, colour
	push	ax
	call	writeWith
	pop	bp
	ret	0ah
writeInColour	endp

PAGES_TEXT	ends
	end
