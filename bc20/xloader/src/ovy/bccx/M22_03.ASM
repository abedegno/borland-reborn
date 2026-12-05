	.286p
	locals

O113	segment byte public 'CODE'
	assume	cs:O113
O113	ends

; the relocation table of overlay O113: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G4B21C	segment byte public 'CODE'
	db	20 dup (0)		; zeros up to the next overlay
G4B21C	ends

O114	segment para public 'CODE'
	assume	cs:O114
O114	ends
	end