	.286p
	locals

O096	segment byte public 'CODE'
	assume	cs:O096
O096	ends

; the relocation table of overlay O096: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G3CF79	segment byte public 'CODE'
	dw	01EFh, 01E0h, 01DAh, 0195h	;@3CF79
G3CF79	ends

O097	segment para public 'CODE'
	assume	cs:O097
O097	ends
	end