	.286p
	locals

O147	segment byte public 'CODE'
	assume	cs:O147
O147	ends

; the relocation table of overlay O147: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G65F31	segment byte public 'CODE'
	dw	01B4h, 01A4h, 0160h, 0150h, 011Fh, 00FBh, 00EBh, 0026h	;@65F31
	dw	0016h
G65F31	ends

O148	segment para public 'CODE'
	assume	cs:O148
O148	ends
	end