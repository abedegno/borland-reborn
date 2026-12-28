; WINMAN.INC: the data of the window manager

; ---- the memory that WINIT gets: the variables, the windows, and the windows' buffers

CURRENT		=	0	; the current window: the one that the functions work on
ACTIVE		=	2	; the window that the cursor belongs to
LASTERROR	=	4
MEMUSED		=	6	; where the free memory begins
CODEBASE	=	8	; how far the code is from where it was linked
OWNERSEG	=	0ah	; the caller's DS
SCREENSEG	=	0ch	; the screen's memory
MEMSIZE		=	0eh
UNUSED		=	10h
KEEPSCREEN	=	11h	; WHIDE's argument when a window is closed; always 0
TOPWINDOW	=	14h	; the list of windows
BOTTOMWINDOW	=	16h
WINDOWSEND	=	1ah	; where the buffers begin
HOOK		=	1ch	; far function for LEAVE_ to call
BUSY		=	20h	; how many functions are running
COPYMODE	=	21h	; what to copy between text and screen:
CM_CHAR		=	1	;	the characters
CM_ATTR		=	2	;	the attributes
CM_FROMTEXT	=	4	;	to the screen: only the text has all its bytes ...
CM_TOTEXT	=	8	;	from the screen
DISPLAYKIND	=	22h	; videoinfo's V_KIND
CRTPORT		=	24h	; 3b4h: monochrome
SNOW		=	26h	; videoinfo's V_SNOW
COLUMNS		=	28h	; the size of the screen
ROWS		=	29h
WINDOWCOUNT	=	2ah	; how many windows there can be
BORDERSIZE	=	2bh
BORDERS		=	2ch	; far pointer to the characters of the borders
SCREENWINDOW	=	30h	; the first window is the whole screen

; an error that LASTERROR holds; 1 is: no WINIT
E_WINDOWS	=	2	; there are too many windows
E_PLACE		=	3	; the window would not be on the screen
E_MEMORY	=	4
E_CLOSED	=	5	; the window is closed
E_NOTAWINDOW	=	7
E_NOBORDER	=	9	; it has no border to put a title in
E_NOBUFFER	=	0bh

; ---- a window. A place is a column and, in the high byte, a row
W_LEFT		=	0	; the inside
W_TOP		=	1
W_RIGHT		=	2
W_BOTTOM	=	3
W_BORDER	=	4	; the kind of border, 0: none
W_BORDERATTR	=	5
W_OUTLEFT	=	6	; with the border
W_OUTTOP	=	7
W_OUTRIGHT	=	8
W_OUTBOTTOM	=	9
W_TITLELEN	=	0ah
W_ATTR		=	0bh	; the attribute of new text
W_CURSOR	=	0ch	; the place of the cursor
W_SHAPE		=	0eh	; its shape
W_FLAGS		=	10h
W_BUFFER	=	12h	; what is under the window or, when it is hidden, what is in it; 0: no buffer
W_BELOW		=	14h	; the next window in the list
W_ABOVE		=	16h
W_STATE		=	20h
ST_FREE		=	0
ST_HIDDEN	=	1
ST_SHOWN	=	2
WINDOWSIZE	=	22h

; ---- the characters of a border
B_TOPLEFT	=	0
B_TOPRIGHT	=	1
B_BOTTOMLEFT	=	2
B_BOTTOMRIGHT	=	3
B_ACROSS	=	4
B_DOWN		=	5

; ---- struct videoinfo of WINMAN.H
V_KIND		=	0
V_SCREEN	=	2
V_KIND2		=	4
V_SCREEN2	=	6
V_BIOSDATA	=	8
BIOS_MODE	=	49h
BIOS_COLUMNS	=	4ah
BIOS_CURSORPOS	=	50h
BIOS_CURSOR	=	60h
BIOS_CRTPORT	=	63h
BIOS_ROWS	=	84h
V_SEGMENT	=	98h
V_MODE		=	9ah
V_ROWS		=	9bh
V_CURSOR	=	9ch
V_COLOUR	=	9eh
V_EQUIPMENT	=	9fh
V_SNOW		=	0a0h
MONOSCREEN	=	0b000h

; the kinds of display
D_MDA		=	1
D_CGA		=	2
D_EGA		=	4
D_MCGA		=	8
D_VGA		=	10h
D_COMPAQ	=	20h	; with D_EGA
D_HERCULES	=	40h	; with D_MDA (and 80h or 100h: which one)
D_VIDEO7	=	200h	; with D_VGA
; the kinds of screen
S_MONO		=	1
S_COLOUR	=	2
S_ENHANCED	=	4
S_ANALOGMONO	=	9
S_ANALOG	=	10h
