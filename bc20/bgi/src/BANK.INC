; BANK.INC: what the modules of the CGA, ATT, HERC and PC3270 drivers share.

; screenMode, the way to draw, and crtMode, the mode the screen is in
MODE_320A	equ	0		; 320 x 200, two bits to a pixel, palettes 0 and 2
MODE_320B	equ	1		; the same, palettes 1 and 3
MODE_640	equ	2		; 640 x 200; the rows of modes 0 to 2 are in two banks
MODE_MCGA	equ	3		; 640 x 480, and all rows in one piece
MODE_HERC	equ	4		; 720 x 348, rows in four banks
MODE_ATT	equ	5		; 640 x 400, rows in four banks
MODE_3270	equ	6		; 720 x 350, one piece. Drawn in as MODE_MCGA

BANK_SIZE	equ	2000h		; bytes from one bank to the next

; a row of BANKLINE's table
displayMode	struc
dmMaxX		dw	?		; the last column and row
dmMaxY		dw	?
dmRowBytes	dw	?		; to a row; half of it in modes 0 to 2, where the row's number
					; is multiplied without its lowest bit
dmSegment	dw	?		; the screen
dmStart		dw	?		; its procedure
displayMode	ends

; setPattern's numbers: empty, solid in the fill colour, lines in it .. and the program's own
LINE_FILL	equ	2
USER_FILL	equ	12

; how images and bars are combined with the screen
PUT_COPY	equ	0
PUT_XOR		equ	1
PUT_OR		equ	2
PUT_AND		equ	3
PUT_NOT		equ	4

HERC_INDEX	equ	3B4h		; the Hercules card's ports: the 6845's
HERC_CONTROL	equ	3B8h		; mode control
HERC_CONFIG	equ	3BFh		; allows graphics and the second page

BIOS_DATA	equ	40h		; the BIOS's segment
BIOS_CRT_MODE	equ	65h		; its copy of the mode control port
