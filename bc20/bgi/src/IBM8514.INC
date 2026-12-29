; IBM8514.INC: the 8514/A adapter interface. The resident program HDILOAD gives, through interrupt 7Fh, a table
; of far procedures. Each takes a pointer to a parameter block on the stack: a word with the number of bytes
; that follow, and those. The names are IBM's from general knowledge; what the arguments mean is inferred from
; the driver.

AI_INTERRUPT	equ	7Fh
AI_GET_TABLE	equ	105h		; AX for it: returns CX:DX = the table, CF = 1 on failure

HLINE		equ	0		; lines from point to point
HBAR		equ	5		; begin an area
HEAR		equ	6		; end it, and fill it
HSCOL		equ	7		; colour
HOPEN		equ	8		; start the adapter
HSMX		equ	9		; mix: how new pixels are combined with old ones
HSLT		equ	0Bh		; line type
HSLW		equ	0Ch		; line width
HEGS		equ	0Dh		; clear the screen
HSGQ		equ	0Eh		; graphics quality
HSPATT		equ	12h		; pattern for filling
HLDPAL		equ	13h		; palette
HBBW		equ	15h		; a block of pixels to the screen
HBBR		equ	17h		; .. from the screen
HBBCHN		equ	18h		; the memory for the last two
HRECT		equ	20h		; filled rectangle
HCLOSE		equ	22h		; leave graphics
HINIT		equ	30h		; the memory for the adapter interface's own state

; HSMX's foreground mix, and in the high byte the background's (inferred from their use)
MIX_AND		equ	11h
MIX_COPY	equ	13h
MIX_XOR		equ	16h
MIX_OR		equ	17h
MIX_NOT		equ	1Ch
MIX_LEAVE	equ	1		; the background stays

AI_LINE		equ	8		; the bytes of HLINE's block for two points
