; /* target: ovr344 */
; /* place: PAGETYPE_TEXT ovr344:0055 */
; /* opts: /mu */
; /* in 3.0: 70 at 18A7 */
; ROLLLINE.ASM: void rollLines(char from, char to, char down): moves the lines from to to of the page in use by one, only
; between its left and right border.  They go up, and the last one becomes blank, or with down they go down, and the first
; one becomes blank.  Lines of the screen, from 0.
	include	PAGES.INC
	extrn	copyOnScreen:far, readLine:far, writeLine:far

from	equ	<byte ptr [bp+0ah]>
to	equ	<byte ptr [bp+8]>
down	equ	<byte ptr [bp+6]>
colour	equ	<byte ptr [bp-2]>
right	equ	<byte ptr [bp-4]>
left	equ	<byte ptr [bp-6]>
partsBefore	equ	<byte ptr [bp-8]>
lineCells	equ	<[bp-0a8h]>

PAGETYPE_TEXT	segment	byte public 'CODE'
	assume	cs:PAGETYPE_TEXT, ds:DGROUP
	public	rollLines

rollLines	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 0a8h
	push	di
	mov	al, CELLS
	xchg	al, cellParts
	mov	partsBefore, al
	LOAD_PAGE	bx
	mov	al, es:[bx].textLeft
	mov	left, al
	mov	al, es:[bx].textRight
	mov	right, al
	mov	al, es:[bx].textColour
	mov	colour, al
	mov	dl, from
	xor	dh, dh
	mov	cl, to
	xor	ch, ch
	sub	cx, dx			; how many lines move
	jcxz	@@blank
	mov	dh, 1			; the step
	cmp	down, 0
	je	@@check
	mov	dl, to
	neg	dh
@@check:
	cmp	es:[bx].state, SHOWN
	jne	@@byLines
	cmp	textCovered, 0
	jne	@@byLines
@@onScreen:
; nothing is in the way: from line to line in the video memory
	mov	bl, dl
	add	dl, dh
	push	cx
	push	dx
	mov	al, left
	mov	ah, dl
	push	ax
	mov	ah, bl
	push	ax
	mov	al, right
	sub	al, left
	inc	ax
	sub	ah, ah
	push	ax
	call	copyOnScreen
	pop	dx
	pop	cx
	loop	@@onScreen
	jmp	short @@blank
@@byLines:
; else through memory.  The words for writeLine come first, then those for readLine
	push	cx
	push	dx
	push	dx
	push	word ptr left
	push	word ptr right
	push	ss
	lea	ax, lineCells
	push	ax
	add	dl, dh
	push	dx
	push	word ptr left
	push	word ptr right
	push	ss
	push	ax
	call	readLine
	call	writeLine
	pop	dx
	pop	cx
	add	dl, dh
	loop	@@byLines
@@blank:
	push	dx
	push	word ptr left
	push	word ptr right
	mov	cx, MAX_COLUMNS
	push	ss
	push	ss
	pop	es
	lea	di, lineCells
	push	di
	mov	al, BLANK
	mov	ah, colour
	cld
	rep	stosw
	call	writeLine
	mov	al, partsBefore
	mov	cellParts, al
	pop	di
	mov	sp, bp
	pop	bp
	ret	6
rollLines	endp

PAGETYPE_TEXT	ends
	end
