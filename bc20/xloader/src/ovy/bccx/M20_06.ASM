	.286p
	locals

O104	segment byte public 'CODE'
	assume	cs:O104
O104	ends

; the relocation table of overlay O104: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G44282	segment byte public 'CODE'
	dw	0049h, 0055h, 00DEh, 00EFh, 018Ah, 019Bh	;@44282
G44282	ends
	end
