; M00_07: no code.  It ends the code segment F05BB0 that M00_06 opened for OVRLOAD (bcc's
; OVRLOAD.ASM, assembled from source, image 05BB6h) and opens F05C90 for MSGGET and the
; objects after it.  The segments are declared empty here so that TLINK keeps the
; original's segment order (see LINK.LST).
	.286p
	locals

F05BB0	segment byte public 'CODE'
	assume	cs:F05BB0
F05BB0	ends
F05C90	segment byte public 'CODE'
	assume	cs:F05C90
F05C90	ends
	end