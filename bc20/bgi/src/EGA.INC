; EGA.INC: what the modules of the EGAVGA driver share: the modes, and the card's registers.
;
; The screen has four planes, one bit to a pixel in each. Most of the driver works in write mode 2: the bit mask
; register chooses pixels of a byte, reading the byte loads the card's latches with the old ones, and writing a
; colour number then sets the chosen pixels in all planes.

; graphMode, by INSTALL's numbers
EGA_200		equ	0		; 640 x 200
EGA_350		equ	1		; 640 x 350
VGA_480		equ	2		; 640 x 480
EGA_MONO	equ	3		; 640 x 350, monochrome
GRAPH_MODES	equ	4

; crtMode, the BIOS's numbers for them
BIOS_320	equ	0Dh		; 320 x 200: not offered
BIOS_200	equ	0Eh
BIOS_MONO	equ	0Fh
BIOS_350	equ	10h
BIOS_VGA	equ	11h		; from here on 480 rows
BIOS_480	equ	12h

ROW_BYTES	equ	80		; of a row, in all modes that are offered
MAX_200		equ	199		; the last rows
MAX_350		equ	349
MAX_480		equ	479

; the sequencer: a register's number goes to this port, its value to the next one
SEQ_INDEX	equ	3C4h
SEQ_PLANES	equ	2		; bits 0 to 3: the planes that are written

; the graphics controller, in the same way
GC_INDEX	equ	3CEh
GC_DATA		equ	3CFh
GC_SET_RESET	equ	0		; the colour for the planes that GC_ENABLE names
GC_ENABLE	equ	1
GC_COMPARE	equ	2		; the colour for read mode 1
GC_FUNCTION	equ	3		; how bytes are combined with the latches
GC_READ_PLANE	equ	4		; the plane that is read in read mode 0
GC_MODE		equ	5
GC_CARE		equ	7		; the planes that read mode 1 compares
GC_BIT_MASK	equ	8		; the pixels of a byte that change

FN_AND		equ	8		; GC_FUNCTION's values
FN_OR		equ	10h
FN_XOR		equ	18h

WRITE_COLOR	equ	2		; GC_MODE: write mode 2, a byte is a colour number
READ_COMPARE	equ	8		; .. read mode 1: a bit is 1 if the pixel has the colour GC_COMPARE
ODD_EVEN	equ	10h		; .. planes 0 and 2 have the even addresses, 1 and 3 the odd ones

BIOS_DATA	equ	40h		; the BIOS's segment
BIOS_EGA_INFO	equ	87h		; bits 5 and 6: the EGA's memory, 0 for 64K
