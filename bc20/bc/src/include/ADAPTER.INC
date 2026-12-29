; ADAPTER.INC: the adapters and monitors as numbers, one bit for each; VIDEO.H has them for C.
; adapters
VA_MDA		equ	1
VA_CGA		equ	2
VA_EGA		equ	4
VA_MCGA		equ	8
VA_VGA		equ	10h
VA_ATI		equ	20h		; an EGA with ATI's BIOS
VA_HERCULES	equ	40h
VA_HERCPLUS	equ	80h
VA_INCOLOR	equ	100h
VA_VIDEO7	equ	200h		; a VGA with the functions 6Fxxh of Video Seven

; monitors
VD_MONO		equ	1
VD_COLOUR	equ	2
VD_EGA		equ	4
VD_ANALOG	equ	8		; with VD_MONO: black and white
VD_VGA		equ	10h

CRTC_MONO	equ	3b4h		; the 6845's index register
CRTC_COLOUR	equ	3d4h
