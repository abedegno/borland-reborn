; PIECES.INC: the pieces of a line of a page, from firstPiece and nextPiece (PAGELOW.ASM).  In a piece the same page is
; the lowest one over the page, or none is
_BSS	segment	word public 'BSS'
	extrn	ownCells:word		; the page's block
	extrn	coverCells:word		; the block that has this piece of the page's text; NO_BLOCK: it is on the screen
	extrn	pieceWidth:word		; cells
	extrn	screenOffset:word	; of the piece in the video memory
	extrn	ownOffset:word		; and in the two blocks
	extrn	coverOffset:word
	extrn	pieceColumn:word	; on the screen, from 0
_BSS	ends
