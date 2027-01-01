; /* target: ovr327 */
; /* place: PAGES_TEXT ovr327:0254 */
; /* opts: /mu */
; /* in 3.0: 70 at 0920 */
; CLRPAGE.ASM: void clearPage(void): the text of the page in use becomes blank, the cursor goes to its first place
	include	PAGES.INC
	extrn	clearText:far

PAGES_TEXT	segment	byte public 'CODE'
	assume	cs:PAGES_TEXT, ds:DGROUP
	public	clearPage

clearPage	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	call	clearText
	pop	bp
	ret
clearPage	endp

PAGES_TEXT	ends
	end
