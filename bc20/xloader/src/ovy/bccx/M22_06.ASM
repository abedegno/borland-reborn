	.286p
	locals

O116	segment byte public 'CODE'
	assume	cs:O116
O116	ends

; the relocation table of overlay O116: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G4C7A7	segment byte public 'CODE'
	dw	03EEh, 03D8h, 0175h, 0107h, 0095h, 0025h	;@4C7A7
G4C7A7	ends
	end
