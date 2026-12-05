	.286p
	locals

O112	segment byte public 'CODE'
	assume	cs:O112
O112	ends

; the relocation table of overlay O112: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G4B10F	segment byte public 'CODE'
	dw	0017h	;@4B10F
G4B10F	ends

O113	segment para public 'CODE'
	assume	cs:O113
O113	ends
	end