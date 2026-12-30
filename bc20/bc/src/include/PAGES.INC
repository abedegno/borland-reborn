; PAGES.INC: the text pages of the screen library, for its assembler modules; SCREEN.H is the same for C.
;
; A page is a rectangle of the screen with text of its own and perhaps a border.  Pages lie one over another, the
; screen itself is the lowest one.  A page has a record in the segment pageSeg, and the offset of the record is its
; number.  Most calls work on one page, pageInUse.
;
; A page can have a block of memory with a word (character, colour) for each cell of the rectangle, border included.
; While the page is hidden, the block has the page's text.  While it is shown, the block has what the page covers:
; the text of the next page below at this place.  So a page that is partly covered has the covered part of its text
; in the block of the lowest page over it; PAGELOW.ASM (firstPiece) finds these pieces for each line.
;
; A line and a column come from C counted from 1 and are bytes.  In the records and between the modules they are
; counted from 0, and a place is a word: the column in the low byte, the line in the high byte.

	locals

PAGE_RECORD	struc
textLeft	db	?		; the rectangle of the text, inside of the border
textTop		db	?
textRight	db	?
textBottom	db	?
borderKind	db	?		; 0: no border; else the number of a record in borderTable
borderColour	db	?
outerLeft	db	?		; the whole rectangle
outerTop	db	?
outerRight	db	?
outerBottom	db	?
titleLength	db	?
textColour	db	?
cursorAt	dw	?		; place on the screen
cursorForm	dw	?		; first and last line of the cursor, as INT 10h, function 1 has them
writeOptions	dw	?		; WRITE_... for typeText and writeAt
savedCells	dw	?		; handle of the block, or NO_BLOCK
above		dw	?		; the next page over this one, 0 for the highest
below		dw	?		; the next page under it
		dw	2 dup (?)	; nobody uses these
state		db	?
flags		db	?
	ifndef	TC101
bottomShadow	dw	?		; two pages for the shadow
rightShadow	dw	?
	endif
PAGE_RECORD	ends

NO_BLOCK	equ	0ffffh
NO_PAGE		equ	0ffffh

; state
HIDDEN		equ	1
SHOWN		equ	2

; flags; openPage takes the first one together with the kind of the border
BORDER_KIND	equ	0fh
WIDE_BORDER	equ	10h		; an empty column on the left and right of the border
HAS_SHADOW	equ	20h		; 1.01 has no shadows
IS_SHADOW	equ	40h
SAME_COLOUR	equ	0ffh		; for a colour: leave it

; cellParts, the parts of a cell that a call reads or writes; with one of them the caller's text has a byte for a cell
CHARACTERS	equ	1
COLOURS		equ	2
CELLS		equ	3

; writeOptions
WRITE_NEWLINE	equ	1		; go to the beginning of the next line afterwards
WRITE_STAY	equ	2		; do not move the cursor
WRITE_TEXT	equ	4		; the text's characters, up to a 0
WRITE_COLOUR	equ	8		; in the colour given.  Without WRITE_TEXT: the first byte of the text is a count
WRITE_WRAP	equ	10h		; after the last line go on in the first one, do not scroll
WRITE_CUT	equ	20h		; end at the right border, do not go on in the next line

; lastError
BAD_PLACE	equ	3
NO_MEMORY	equ	4
NOT_POSSIBLE	equ	7

; for cursorShape
CURSOR_HIDDEN	equ	0
CURSOR_LINE	equ	1
CURSOR_BLOCK	equ	2

BLANK		equ	' '
MAX_COLUMNS	equ	80
SCREEN_LINES	equ	25		; with letters of the usual size
TO_SCREEN	equ	80h		; in DL for copyToScreen: one of the two sides is the screen
STATUS_PORT	equ	3dah		; of the adapter, for its retrace bits
MOUSE_SHOW	equ	1		; INT 33h
MOUSE_HIDE	equ	2

DGROUP	group	_DATA, _BSS
_DATA	segment	word public 'DATA'
_DATA	ends
_BSS	segment	word public 'BSS'
	ifndef	STARTPGS_ASM		; which defines these
	extrn	pageInUse:word, cursorPage:word, topPage:word, lastError:word
	extrn	videoSegment:word
	extrn	textCovered:byte	; another page covers some of the text of pageInUse
	extrn	pageCovered:byte	; or some of its rectangle
	extrn	adapterKind:word	; VA_... of ADAPTER.INC
	extrn	crtcPort:word		; 3B4h or 3D4h
	extrn	snow:byte		; not 0: wait for the retrace before each word
	extrn	snowPossible:byte	; the adapter shows snow without that
	extrn	textColumns:byte, textRows:byte
	extrn	cellParts:byte
	extrn	mousePresent:byte
	extrn	borderSize:byte		; bytes of a record in borderTable
	extrn	borderTable:dword	; the segment is a handle
	endif
	ifndef	RECORDS_ASM		; which defines it
	extrn	pageSeg:word
	endif
_BSS	ends

; a call from C begins with whole cells; the assembler's own calls keep the parts that are set
WHOLE_CELLS	macro
	mov	cellParts, CELLS
	cld
	endm

; es:REG = the record of the page in use
LOAD_PAGE	macro	reg
	mov	es, pageSeg
	mov	reg, pageInUse
	endm
