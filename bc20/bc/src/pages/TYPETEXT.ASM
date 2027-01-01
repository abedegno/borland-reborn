; /* target: ovr344 */
; /* place: PAGETYPE_TEXT ovr344:0125 */
; /* opts: /mu */
; /* in 3.0: 70 at 1977 */
; TYPETEXT.ASM: void typeText(char far *text): at the cursor of the page in use, with its write options
	include	PAGES.INC
	extrn	writeWith:far

textSegment	equ	<word ptr [bp+8]>
textOffset	equ	<word ptr [bp+6]>

PAGETYPE_TEXT	segment	byte public 'CODE'
	assume	cs:PAGETYPE_TEXT, ds:DGROUP
	public	typeText

typeText	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	sub	ax, ax			; column 0, line 0: where the cursor is
	push	ax
	push	ax
	push	textSegment
	push	textOffset
	LOAD_PAGE	bx
	push	es:[bx].writeOptions
	call	writeWith
	pop	bp
	ret	4
typeText	endp

PAGETYPE_TEXT	ends
	end
