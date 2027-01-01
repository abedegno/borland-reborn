; /* target: seg106 */
; /* place: READSCR_TEXT seg106:000C */
; /* opts: /mu */
; /* in 3.0: 74 at 0F62 */
; READSCR.ASM: a rectangle of the screen itself, whatever pages are there.
;
; void readScreen(char left, char top, char right, char bottom, void far *cells, char onlyCharacters)
; void writeScreen(char left, char top, char right, char bottom, void far *cells, char onlyCharacters)
; void exchangeScreen(char left, char top, char right, char bottom, void far *cells, char onlyCharacters)
;
; The places are from 1.  exchangeScreen writes the text and gives back what was there.  The segment of cells may be a handle.
	include	PAGES.INC
	extrn	farAddress:far, readScreenPlace:far, writeScreenPlace:far

READING		equ	0
WRITING		equ	1
EXCHANGING	equ	2

left	equ	<byte ptr [bp+12h]>
top	equ	<byte ptr [bp+10h]>
right	equ	<byte ptr [bp+0eh]>
bottom	equ	<byte ptr [bp+0ch]>
cellsSegment	equ	<word ptr [bp+0ah]>
cellsOffset	equ	<word ptr [bp+8]>
onlyCharacters	equ	<byte ptr [bp+6]>
lineCells	equ	<[bp-0a0h]>
width_	equ	<word ptr [bp-0a2h]>
lineSize	equ	<word ptr [bp-0a4h]>
way	equ	<byte ptr [bp-0a6h]>

READSCR_TEXT	segment	byte public 'code'
	assume	cs:READSCR_TEXT, ds:DGROUP
	public	readScreen, writeScreen, exchangeScreen

readScreen	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 0a6h
	sub	al, al			; READING
	jmp	short @@begin

writeScreen	label	far
	push	bp
	mov	bp, sp
	sub	sp, 0a6h
	mov	al, WRITING
	jmp	short @@begin

exchangeScreen	label	far
	push	bp
	mov	bp, sp
	sub	sp, 0a6h
	mov	al, EXCHANGING
@@begin:
	mov	way, al
	WHOLE_CELLS
	mov	al, left
	mov	ah, top
	mov	cl, right
	mov	ch, bottom
	dec	ah
	dec	ax
	dec	ch
	dec	cx
	mov	dx, word ptr textColumns
	cmp	al, cl
	ja	@@bad
	cmp	cl, dl
	jae	@@bad
	cmp	ah, ch
	ja	@@bad
	cmp	ch, dh
	jb	@@good
@@bad:
	mov	lastError, BAD_PLACE
	jmp	@@leave
@@good:
	mov	bl, cl
	sub	bl, al
	sub	bh, bh
	inc	bx
	mov	width_, bx
	shl	bx, 1
	cmp	onlyCharacters, 0
	je	@@haveSize
	mov	cellParts, CHARACTERS
	shr	bx, 1
@@haveSize:
	mov	lineSize, bx
	jmp	short @@enough
@@line:
	push	ax
	push	cx
	cmp	way, EXCHANGING
	jne	@@oneWay
; the words for writeScreenPlace come first, then those for readScreenPlace; the caller's text goes to
; lineCells in between
	push	ax
	push	ss
	lea	dx, lineCells
	push	dx
	push	width_
	push	ax
	push	cellsSegment
	push	cellsOffset
	call	farAddress
	push	dx
	push	ax
	push	width_
	push	ds
	push	si
	push	di
	cld
	mov	ds, dx
	xchg	si, ax
	push	ss
	pop	es
	lea	di, lineCells
	mov	cx, lineSize
	rep	movsb
	pop	di
	pop	si
	pop	ds
	call	readScreenPlace
	call	writeScreenPlace
	jmp	short @@next
@@oneWay:
	push	ax
	push	cellsSegment
	push	cellsOffset
	call	farAddress
	push	dx
	push	ax
	push	width_
	cmp	way, WRITING
	je	@@write
	call	readScreenPlace
	jmp	short @@next
@@write:
	call	writeScreenPlace
@@next:
	mov	ax, lineSize
	add	cellsOffset, ax
	pop	cx
	pop	ax
	inc	ah
@@enough:
	cmp	ah, ch
	jbe	@@line
@@leave:
	mov	sp, bp
	pop	bp
	ret	0eh
readScreen	endp

READSCR_TEXT	ends
	end
