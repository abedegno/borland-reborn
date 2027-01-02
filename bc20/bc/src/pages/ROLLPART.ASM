; /* target: ovr358 */
; /* place: ROLLPART_TEXT ovr358:0000 */
; /* opts: /mu */
; /* in 3.0: 71 at 0672 */
; ROLLPART.ASM: void rollPart(char from, char to, char down): rollLines for lines of the page's text, from 1; 0 stands for the
; first line in from and for the last one in to
	include	PAGES.INC
	extrn	rollLines:far

from	equ	<byte ptr [bp+0ah]>
to	equ	<byte ptr [bp+8]>
down	equ	<word ptr [bp+6]>

ROLLPART_TEXT	segment	byte public 'CODE'
	assume	cs:ROLLPART_TEXT, ds:DGROUP
	public	rollPart

rollPart	proc	far
	push	bp
	mov	bp, sp
	WHOLE_CELLS
	LOAD_PAGE	bx
	mov	al, es:[bx].textTop	; AL, AH: the first and the last line of the text
	mov	ah, es:[bx].textBottom
	mov	cl, from
	mov	ch, to
	mov	dx, ax
	dec	cl
	js	@@to
	add	dl, cl
@@to:
	dec	ch
	js	@@check
	add	ch, al
	mov	dh, ch
@@check:
	cmp	dh, ah
	ja	@@bad
	cmp	dl, dh
	jbe	@@good
@@bad:
	mov	lastError, BAD_PLACE
	jmp	short @@leave
@@good:
	push	dx
	xchg	dl, dh
	push	dx
	push	down
	call	rollLines
@@leave:
	pop	bp
	ret	6
rollPart	endp

ROLLPART_TEXT	ends
	end
