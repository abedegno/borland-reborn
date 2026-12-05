	.286p
	locals

O081	segment byte public 'CODE'
	assume	cs:O081
O081	ends

; the relocation table of overlay O081: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G33F07	segment byte public 'CODE'
	dw	0258h, 022Eh, 0202h, 0117h, 00FCh, 00E2h, 00ABh	;@33F07
G33F07	ends

O082	segment para public 'CODE'
	assume	cs:O082
O082	ends
	end