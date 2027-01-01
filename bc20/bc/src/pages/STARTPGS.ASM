; /* target: ovr339 */
; /* place: PAGEINIT_TEXT ovr339:0561 */
; /* place: _BSS DS:D5A8 */
; /* opts: /mu */
; /* in 3.0: 70 at 178A */
; STARTPGS.ASM: void far *startPages(char far *borders, int size): begins the work with pages. The screen as it is becomes the
; lowest page. borders is the table of the kinds of borders, size the length of a record in it. Returns the address of the
; variables below, or 0 without memory
STARTPGS_ASM	equ	1
	include	PAGES.INC
	include	VIDEO.INC
	extrn	startRecords:far, identifyVideo:far

_BSS	segment	word public 'BSS'
	public	pageInUse, cursorPage, topPage, lastError, videoSegment, textCovered, pageCovered, adapterKind, crtcPort, snow
	public	snowPossible, textColumns, textRows, cellParts, mousePresent, borderSize, borderTable
pageInUse	dw	?
cursorPage	dw	?		; the one that the cursor is in
topPage		dw	?
lastError	dw	?
videoSegment	dw	?
textCovered	db	?		; PAGES.INC explains the others
pageCovered	db	?
screenCells	dw	?		; how many the screen has; nobody asks
adapterKind	dw	?
crtcPort	dw	?
snow		db	?
snowPossible	db	?
textColumns	db	?
textRows	db	?
cellParts	db	?
mousePresent	db	?
borderSize	db	?
borderTable	dd	?
_BSS	ends

USUAL_COLOUR	equ	7		; light grey on black

borders		equ	<bp+8>
borderBytes	equ	<byte ptr [bp+6]>
now		equ	<[bp - size videoState]>

PAGEINIT_TEXT	segment	byte public 'CODE'
	assume	cs:PAGEINIT_TEXT, ds:DGROUP
	public	startPages

startPages	proc	far
	push	bp
	mov	bp, sp
	sub	sp, size videoState
	call	startRecords
	or	ax, ax
	je	@@haveRecords
	sub	ax, ax
	mov	dx, ax
	jmp	@@leave
@@haveRecords:
	mov	lastError, 0
	mov	ax, word ptr [borders]
	mov	word ptr borderTable, ax
	mov	ax, word ptr [borders+2]
	mov	word ptr borderTable+2, ax
	mov	al, borderBytes
	mov	borderSize, al
	push	ss
	lea	ax, now
	push	ax
	call	identifyVideo
	mov	ax, now.adapter
	mov	adapterKind, ax
	mov	ax, now.port
	mov	crtcPort, ax
	mov	al, now.snowy
	mov	ah, al
	mov	word ptr snow, ax	; and snowPossible
	mov	al, byte ptr now.columns
	mov	ah, now.rows
	mov	word ptr textColumns, ax	; and textRows
	mul	ah
	mov	screenCells, ax
	mov	ax, now.screenSegment
	mov	videoSegment, ax
	mov	al, now.mouse
	mov	mousePresent, al
	sub	ax, ax
	mov	topPage, ax
	mov	cursorPage, ax
	mov	pageInUse, ax
	mov	textCovered, al
	mov	pageCovered, al

; the record of the screen, number 0
	xchg	bx, ax
	mov	ax, word ptr textColumns
	push	ds
	mov	ds, pageSeg
	mov	word ptr [bx].textLeft, bx	; and textTop
	mov	word ptr [bx].outerLeft, bx
	dec	ah
	dec	ax
	mov	word ptr [bx].textRight, ax
	mov	word ptr [bx].outerRight, ax
	mov	[bx].writeOptions, bx
	mov	[bx].borderKind, 0
	mov	[bx].textColour, USUAL_COLOUR
	mov	ax, now.cursors
	mov	[bx].cursorAt, ax
	mov	ax, now.shape
	mov	[bx].cursorForm, ax
	mov	[bx].flags, 0
	mov	[bx].state, SHOWN
	mov	[bx].savedCells, NO_BLOCK
	mov	[bx].above, bx
	mov	[bx].below, bx
	pop	ds
	mov	dx, ds
	mov	ax, offset DGROUP:pageInUse
@@leave:
	mov	sp, bp
	pop	bp
	ret	6
startPages	endp

PAGEINIT_TEXT	ends
	end
