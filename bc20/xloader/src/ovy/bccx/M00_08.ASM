; M00_08: no code.  It ends the code segment F05C90 (MSGGET, DIAGFMT, FATAL, ERRREPT,
; WARNREPT) and opens F05E60 for MEMINIT and the objects after it.  The segments are
; declared empty here so that TLINK keeps the original's segment order (see LINK.LST).
	.286p
	locals

F05C90	segment byte public 'CODE'
	assume	cs:F05C90
F05C90	ends
F05E60	segment byte public 'CODE'
	assume	cs:F05E60
F05E60	ends
	end