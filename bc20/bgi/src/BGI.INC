; BGI.INC: what the graphics drivers have in common: their numbers, the form of their tables, and the start of
; every driver.
;
; The graphics library loads a driver on a paragraph and calls its first byte, far, with the function's
; number in SI: 0, 2, 4 .. The arguments are in registers. The numbers and names of the functions are the
; library's (bc20/rtl/lib/graphics/GRAPH.ASM); the names in the drivers are descriptive.

	locals

; the drivers' numbers, in their file header
D_CGA		equ	0
D_EGAVGA	equ	1
D_IBM8514	equ	2
D_HERC		equ	3
D_ATT		equ	4
D_PC3270	equ	5

HEADER_SIZE	equ	0A0h		; the file header, before the image

; setPattern's numbers: empty, solid in the fill colour, lines in it .. and the program's own
LINE_FILL	equ	2
USER_FILL	equ	12

; what INSTALL returns a pointer to. After the size of a character come the colours to start with
; (inferred: the library reads only the first of them) and, in most tables, 90h
driverStatus	struc
dsError		db	0		; 0: no error
dsDevice	db	0
dsMaxX		dw	0		; the last column and row
dsMaxY		dw	0
dsEffMaxX	dw	0		; the same in all drivers
dsEffMaxY	dw	0
dsInchX		dw	9000		; the screen's size in thousandths of an inch
dsInchY		dw	7000
dsAspect	dw	0		; 10000 times the width of a pixel by its height
dsCharWidth	db	8		; of the built-in font
dsCharHeight	db	8
driverStatus	ends

; the first 16h bytes of every image. Functions that a driver does not have go to `emulate`: the driver
; manager (BGIOVR) puts a far call to itself there, at 10h, and does the function out of lines and bars
DriverEntry	macro
entry		proc	far
	push	ds
	push	cs
	pop	ds
	cld
	push	bp
	db	0FFh, 94h		; call word ptr functions[si]. match: with a word as displacement,
	dw	offset functions	; where TASM takes a byte
	pop	bp
	pop	ds
	ret
entry		endp

	db	'CB', 0, 0
emulate:
	ret
	db	4 dup (0)
unsupported:
	ret
	endm
