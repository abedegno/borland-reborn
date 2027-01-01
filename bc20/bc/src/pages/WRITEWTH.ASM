; /* target: ovr344 */
; /* place: PAGETYPE_TEXT ovr344:01A4 */
; /* opts: /mu */
; /* in 3.0: 70 at 19F6 */
; WRITEWTH.ASM: void writeWith(char column, char line, char far *text, unsigned options): the one that writes; typeText, writeAt
; and the others come here.  options: WRITE_... in the low byte, the colour in the high byte.  The colour counts only with
; WRITE_TEXT or WRITE_COLOUR; without both it is the page's.
	include	PAGES.INC
	extrn	farAddress:far, placeInText:far, writeLine:far, setScreenCursor:far, rollLines:far

column	equ	<byte ptr [bp+0eh]>
line	equ	<byte ptr [bp+0ch]>
textSegment	equ	<word ptr [bp+0ah]>
textOffset	equ	<word ptr [bp+8]>
options	equ	<byte ptr [bp+6]>
length_	equ	<word ptr [bp-2]>
atColumn	equ	<byte ptr [bp-4]>
atLine	equ	<byte ptr [bp-6]>
charsLeft	equ	<word ptr [bp-8]>
bottom	equ	<byte ptr [bp-9]>
right	equ	<byte ptr [bp-0ah]>
top	equ	<byte ptr [bp-0bh]>
left	equ	<byte ptr [bp-0ch]>
lineCells	equ	<[bp-0ach]>

PAGETYPE_TEXT	segment	byte public 'CODE'
	assume	cs:PAGETYPE_TEXT, ds:DGROUP
	public	writeWith

writeWith	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 0ach
	push	si
	push	di
	push	textSegment
	push	textOffset
	call	farAddress
	mov	es, dx
	xchg	di, ax
	mov	dx, word ptr options
	test	dl, WRITE_TEXT
	jne	@@asText
	test	dl, WRITE_COLOUR
	jne	@@asCount
@@asText:
	mov	cx, 0ffffh
	sub	ax, ax
	cld
	repne	scasb
	not	cx
	sub	di, cx
	dec	cx
	jmp	short @@haveLength
@@asCount:
	mov	cl, es:[di]
	sub	ch, ch
@@haveLength:
	mov	length_, cx		; nobody reads this one
	mov	charsLeft, cx
	LOAD_PAGE	bx
	mov	ax, word ptr es:[bx].textLeft
	mov	word ptr left, ax
	mov	ax, word ptr es:[bx].textRight
	mov	word ptr right, ax
	test	dl, WRITE_TEXT+WRITE_COLOUR
	jne	@@parts
	or	dl, WRITE_TEXT+WRITE_COLOUR
	mov	dh, es:[bx].textColour
@@parts:
	sub	al, al
	test	dl, WRITE_TEXT
	je	@@noText
	mov	al, CHARACTERS
@@noText:
	test	dl, WRITE_COLOUR
	je	@@noColour
	or	al, COLOURS
@@noColour:
	mov	cellParts, al
	test	dl, WRITE_STAY
	je	@@go
	and	dl, 0ffh-WRITE_NEWLINE	; who wants the cursor to stay wants no new line
@@go:
	mov	word ptr options, dx
	mov	al, column		; the place that placeInText makes counts from 0 on the screen
	mov	ah, line
	push	ax
	call	placeInText
	mov	atLine, ah
	mov	atColumn, al
@@next:
	mov	ax, charsLeft
	or	ax, ax
	jne	@@more
	jmp	@@written
@@more:
	mov	cl, right
	sub	cl, atColumn
	sub	ch, ch
	inc	cx
	cmp	cx, ax
	jbe	@@fits
	mov	cx, ax
@@fits:
	push	cx			; as many as go in this line
	push	textSegment
	push	textOffset
	call	farAddress
	xchg	si, ax
	pop	cx
	push	cx
	push	ds
	mov	ds, dx
	push	ss
	pop	es
	lea	di, lineCells
	mov	al, atColumn		; the colours or characters alone are one byte for each column
	sub	ah, ah
	add	di, ax
	cld
	mov	dx, word ptr options
	test	dl, WRITE_TEXT
	jne	@@characters
	mov	al, dh
	rep	stosb
	jmp	short @@send
@@characters:
	test	dl, WRITE_COLOUR
	jne	@@both
	rep	movsb
	jmp	short @@send
@@both:
	add	di, ax
	mov	ah, dh
@@cell:
	lodsb
	stosw
	loop	@@cell
@@send:
	mov	textOffset, si
	pop	ds
	pop	cx
	sub	charsLeft, cx
	push	word ptr atLine
	mov	al, atColumn
	sub	ah, ah
	push	ax
	add	al, cl
	mov	atColumn, al
	dec	ax
	push	ax
	push	ss
	lea	ax, lineCells
	push	ax
	call	writeLine
	call	goOn
	jmp	@@next
@@written:
	test	options, WRITE_NEWLINE
	je	@@cursor
	inc	atLine
	mov	al, left
	mov	atColumn, al
	call	goOn
@@cursor:
	test	options, WRITE_STAY
	jne	@@leave
	mov	al, atColumn
	mov	ah, atLine
	LOAD_PAGE	bx
	mov	es:[bx].cursorAt, ax
	cmp	bx, cursorPage
	jne	@@leave
	push	ax
	call	setScreenCursor
@@leave:
	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret	0ah
writeWith	endp

; goOn: after a piece.  When it has reached the right border, atColumn and atLine go to the next line, and the page
; rolls if that was the last one
goOn	proc	near
	mov	al, right
	cmp	atColumn, al
	jbe	@@line
	test	options, WRITE_CUT
	je	@@nextLine
	mov	atColumn, al
	mov	charsLeft, 0
	jmp	short @@done
@@nextLine:
	mov	al, left
	mov	atColumn, al
	inc	atLine
@@line:
	mov	al, bottom
	cmp	atLine, al
	jbe	@@done
	test	options, WRITE_WRAP
	je	@@roll
	mov	al, top
	mov	atLine, al
	jmp	short @@done
@@roll:
	mov	atLine, al
	push	word ptr top
	push	word ptr bottom
	mov	al, 0
	push	ax
	call	rollLines
@@done:
	ret
goOn	endp

PAGETYPE_TEXT	ends
	end
