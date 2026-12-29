; /* target: ovr344 */
; /* place: PAGES_TEXT ovr344:0183 */
; /* opts: /mu */
; WRITEOPT.ASM: void writeWithOptions(char column, char line, char far *text, unsigned options): the low byte of options is
; WRITE_..., the high byte the colour
	include	PAGES.INC
	extrn	writeWith:far

column	equ	<word ptr [bp+0eh]>
line	equ	<word ptr [bp+0ch]>
textSegment	equ	<word ptr [bp+0ah]>
textOffset	equ	<word ptr [bp+8]>
options	equ	<word ptr [bp+6]>

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	writeWithOptions

writeWithOptions	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	push	column
	push	line
	push	textSegment
	push	textOffset
	push	options
	call	writeWith
	pop	bp
	ret	0ah
writeWithOptions	endp

PAGES_TEXT	ends
	end
