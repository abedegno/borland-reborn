	.286p
	locals

O154	segment byte public 'CODE'
	assume	cs:O154
O154	ends

; the relocation table of overlay O154: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G6A271	segment byte public 'CODE'
G6A271	ends

O155	segment para public 'CODE'
	assume	cs:O155
O155	ends
	end