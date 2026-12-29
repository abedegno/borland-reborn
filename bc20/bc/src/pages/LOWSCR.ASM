; /* target: seg107 */
; /* place: LOWSCR_TEXT seg107:0006 */
; /* opts: /mu */
; LOWSCR.ASM: the video memory and the cursor.  The callers are the modules of the text pages.
;
; void copyCells(void far *from, void far *to, int count)			memory to memory
; void readBlock(int offset, unsigned handle, void far *text, int count)	from a page's block
; void writeBlock(int offset, unsigned handle, void far *text, int count)
; void copyOnScreen(unsigned from, unsigned to, int count)
; void readScreenPlace(unsigned place, void far *text, int count)
; void writeScreenPlace(unsigned place, void far *text, int count)
; void readScreenAt(int offset, void far *text, int count)
; void writeScreenAt(int offset, void far *text, int count)
; void copyToScreen(...)	in registers: DS:SI, ES:DI, CX cells, DX = TO_SCREEN
;
; The counts are cells.  When cellParts is not CELLS, only the characters or only the colours of the screen or the block take
; part, and text has a byte for each.  copyCells takes always whole cells.
;
; int screenCursor(void)	place
; int screenCursorForm(void)
; void setScreenCursor(int place)
; void setCursorForm(int form)
; int correctForm(int adapter, int form)
	include	PAGES.INC
	extrn	handleAddress:far

; in BL, for the four that share readOrWrite
WRITING		equ	1
OFFSET_GIVEN	equ	2		; not a place
; in DL
TO_SCREEN	equ	80h		; one of the two sides is the screen

STATUS_PORT	equ	3dah
MONOCHROME	equ	1		; adapterKind
CGA		equ	2

blockOffset	equ	<word ptr [bp+0eh]>
from	equ	<dword ptr [bp+0ch]>
handle	equ	<word ptr [bp+0ch]>
place	equ	<word ptr [bp+0ch]>
fromPlace	equ	<word ptr [bp+0ah]>
textSegment	equ	<word ptr [bp+0ah]>
to	equ	<dword ptr [bp+8]>
text	equ	<dword ptr [bp+8]>
toPlace	equ	<word ptr [bp+8]>
textOffset	equ	<word ptr [bp+8]>
adapter	equ	<word ptr [bp+8]>
count	equ	<word ptr [bp+6]>
newPlace	equ	<word ptr [bp+6]>
newForm	equ	<word ptr [bp+6]>
form	equ	<word ptr [bp+6]>

LOWSCR_TEXT	segment	byte public 'code'
	assume	cs:LOWSCR_TEXT, ds:DGROUP
	public	copyCells, readBlock, writeBlock, copyOnScreen, writeScreenPlace, readScreenPlace
	public	readScreenAt, writeScreenAt, copyToScreen, screenCursor, screenCursorForm, setScreenCursor
	public	setCursorForm, correctForm

copyCells	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	cx, count
	jcxz	@@leave
	sub	dx, dx			; not to or from the screen
	les	di, to
	lds	si, from
	call	moveWholeCells
@@leave:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	0ah
copyCells	endp

readBlock	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	bl, 0
	jmp	short @@readOrWrite

writeBlock	label	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	bl, WRITING
@@readOrWrite:
	mov	cx, count
	jcxz	@@leave
	push	bx
	push	cx
	push	handle
	call	handleAddress
	pop	cx
	pop	bx
	mov	si, blockOffset		; a read: from the block, which has cellParts, to text, which has all it needs
	les	di, text
	mov	al, cellParts
	mov	ds, dx
	xchg	dl, al
	mov	dh, CELLS
	test	bl, WRITING
	je	@@move
	xchg	dl, dh			; a write: the other way round
	xchg	si, di
	push	es
	push	ds
	pop	es
	pop	ds
@@move:
	call	moveCells
@@leave:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	0ah
readBlock	endp

copyOnScreen	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	cx, count
	jcxz	@@leave
	mov	dl, cellParts		; both sides have whole cells beside the parts that are moved
	mov	dh, dl
	mov	ax, fromPlace
	call	offsetOfPlace
	xchg	si, ax
	mov	ax, toPlace
	call	offsetOfPlace
	xchg	di, ax
	mov	ax, videoSegment
	mov	es, ax
	call	moveOnScreen
@@leave:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	6
copyOnScreen	endp

writeScreenPlace	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	bl, WRITING
	jmp	short @@begin

readScreenPlace	label	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	bl, 0
	jmp	short @@begin

readScreenAt	label	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	bl, OFFSET_GIVEN
	jmp	short @@begin

writeScreenAt	label	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	mov	bl, WRITING+OFFSET_GIVEN
@@begin:
	mov	cx, count
	jcxz	@@leave
	mov	ax, place
	test	bl, OFFSET_GIVEN
	jne	@@haveOffset
	call	offsetOfPlace
@@haveOffset:
	xchg	di, ax
	mov	es, videoSegment	; a write: from text to the screen
	mov	dh, cellParts
	mov	dl, CELLS
	mov	ax, textSegment
	mov	si, textOffset
	test	bl, WRITING
	jne	@@move
	xchg	dl, dh
	xchg	si, di
	push	ax
	push	es
	pop	ax
	pop	es
@@move:
	call	moveOnScreen
@@leave:
	pop	ds
	pop	di
	pop	si
	pop	bp
	ret	8
writeScreenPlace	endp

; AX = the offset of the place AX in the video memory
offsetOfPlace	proc	near
	push	bx
	sub	bx, bx
	mov	bl, al
	xchg	al, ah
	mul	textColumns
	add	ax, bx
	shl	ax, 1
	pop	bx
	ret
offsetOfPlace	endp

; the same as moveCells, but AX has the segment of the source, and one of the sides is the screen: the mouse goes away
moveOnScreen	proc	near
	push	ds
	cmp	mousePresent, 0
	mov	ds, ax
	je	@@move
	mov	ax, MOUSE_HIDE
	int	33h
@@move:
	or	dl, TO_SCREEN
	call	moveCells
	pop	ds
	cmp	mousePresent, 0
	je	@@leave
	mov	ax, MOUSE_SHOW
	int	33h
@@leave:
	ret
moveOnScreen	endp

; moves CX cells from DS:SI to ES:DI.  DL has the parts that the source has in each word, DH those of the target; a side
; with CELLS while the other has only one part has no words but a byte for each cell.  In DL also TO_SCREEN.
moveCells	proc	near
	mov	ax, dx
	and	al, ah
	and	al, CELLS
	cmp	al, CELLS
	jne	@@bytes

moveWholeCells	label	near
	cld
	mov	bx, ds
	mov	ax, es
	cmp	ax, bx
	jne	@@words
	cmp	si, di
	jae	@@words
	mov	ax, cx			; the end first when the target is behind the source in the same segment
	dec	ax
	shl	ax, 1
	add	si, ax
	add	di, ax
	std
@@words:
	test	dl, TO_SCREEN
	je	@@quick
	mov	ax, DGROUP
	mov	ds, ax
	cmp	snow, 0
	mov	ds, bx
	je	@@quick
; snow: one word in each horizontal retrace
	mov	dx, STATUS_PORT
@@nextWord:
	cli
@@wait1:
	in	al, dx
	ror	al, 1
	jb	@@wait1
@@wait2:
	in	al, dx
	ror	al, 1
	jae	@@wait2
	movsw
	sti
	loop	@@nextWord
	jmp	short @@done
@@quick:
	rep	movsw
	jmp	short @@done
@@bytes:
	cld
	sub	ax, ax			; AX and BX: how much to add to DI and SI after each byte
	mov	bx, ax
	test	dl, CHARACTERS
	jne	@@fromColours
	inc	si
	inc	bx
	jmp	short @@target
@@fromColours:
	test	dl, COLOURS
	jne	@@target
	inc	bx
@@target:
	test	dh, CHARACTERS
	jne	@@toColours
	inc	di
	inc	ax
	jmp	short @@screen
@@toColours:
	test	dh, COLOURS
	jne	@@screen
	inc	ax
@@screen:
	test	dl, TO_SCREEN
	je	@@nextByte
	push	ds
	mov	dx, DGROUP
	mov	ds, dx
	cmp	snow, 0
	pop	ds
	je	@@nextByte
	mov	dx, STATUS_PORT
	push	bp
	xchg	bp, ax
@@nextSnowByte:
	cli
@@wait3:
	in	al, dx
	ror	al, 1
	jb	@@wait3
@@wait4:
	in	al, dx
	ror	al, 1
	jae	@@wait4
	movsb
	add	si, bx
	add	di, bp
	sti
	loop	@@nextSnowByte
	pop	bp
	jmp	short @@done
@@nextByte:
	movsb
	add	si, bx
	add	di, ax
	loop	@@nextByte
@@done:
	cld
	ret
moveCells	endp

copyToScreen	proc	far
	push	bp
	mov	bp, sp
	call	moveWholeCells
	pop	bp
	ret
copyToScreen	endp

screenCursor	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	ah, 3
	sub	bh, bh
	int	10h
	xchg	dx, ax
	pop	di
	pop	si
	pop	bp
	ret
screenCursor	endp

; the BIOS of some adapters gives a wrong form at the start
screenCursorForm	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	ah, 3
	sub	bh, bh
	int	10h
	push	adapterKind
	push	cx
	push	cs
	call	near ptr correctForm
	pop	di
	pop	si
	pop	bp
	ret
screenCursorForm	endp

setScreenCursor	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	dx, newPlace
	mov	ah, 2
	sub	bh, bh
	int	10h
	pop	di
	pop	si
	pop	bp
	ret	2
setScreenCursor	endp

setCursorForm	proc	far
	push	bp
	mov	bp, sp
	push	si
	push	di
	mov	cx, newForm
	mov	ah, 1
	int	10h
	pop	di
	pop	si
	pop	bp
	ret	2
setCursorForm	endp

; the form of the cursor as it must be, when the BIOS says something else: 6-7 on a monochrome screen, whose letters have 14
; lines, or 67h on a CGA
correctForm	proc	far
	push	bp
	mov	bp, sp
	mov	dx, adapter
	mov	ax, form
	test	dx, MONOCHROME
	je	@@notMonochrome
	cmp	ax, 607h
	jne	@@leave
	mov	ax, 0b0ch
	jmp	short @@leave
@@notMonochrome:
	test	dx, CGA
	je	@@leave
	cmp	ax, 67h
	jne	@@leave
	mov	ax, 607h
@@leave:
	pop	bp
	ret	4
correctForm	endp

LOWSCR_TEXT	ends
	end
