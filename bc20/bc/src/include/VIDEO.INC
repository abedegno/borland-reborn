; VIDEO.INC: the state of the video adapter; VIDEO.H explains the members.
videoState	struc
adapter		dw	?		; VA_...
monitor		dw	?		; VD_...
otherAdapter	dw	?
otherMonitor	dw	?
biosData	db	49h dup (?)	; 0040:0000 to 0040:0048
biosMode	db	?
columns		dw	?
pageSize	dw	?
pageStart	dw	?
cursors		dw	8 dup (?)
cursorShape	dw	?
activePage	db	?
port		dw	?
modeRegister	db	?
palette		db	?
		db	1dh dup (?)
lastRow		db	?
charHeight	dw	?
egaInfo		db	?
		db	8 dup (?)
screenSegment	dw	?
realMode	db	?
rows		db	?
shape		dw	?
scanLines	dw	?
tableNumber	db	?
computer	db	?
snowy		db	?
mouse		db	?
videoState	ends
BIOS_WORDS	equ	48h		; from biosData to screenSegment

CRTC_MONO	equ	3b4h		; the 6845's index register
CRTC_COLOUR	equ	3d4h
