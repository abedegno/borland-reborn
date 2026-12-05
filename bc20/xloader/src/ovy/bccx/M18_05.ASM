	.286p
	locals

O089	segment byte public 'CODE'
	assume	cs:O089
O089	ends

; the relocation table of overlay O089: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G379F7	segment byte public 'CODE'
	dw	0469h, 098Fh	;@379F7
G379F7	ends

O090	segment para public 'CODE'
	assume	cs:O090
O090	ends
	end