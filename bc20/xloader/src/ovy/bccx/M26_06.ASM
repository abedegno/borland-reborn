	.286p
	locals

O144	segment byte public 'CODE'
	assume	cs:O144
O144	ends

; the relocation table of overlay O144: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G64539	segment byte public 'CODE'
	dw	0384h, 0221h, 0217h, 00FFh, 0060h, 059Dh, 0572h, 0568h	;@64539
	dw	0501h, 04DAh, 0863h, 0855h, 0D7Dh, 0CE5h, 0C8Ch, 0C09h
G64539	ends
	end
