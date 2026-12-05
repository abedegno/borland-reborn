	.286p
	locals

O066	segment byte public 'CODE'
	assume	cs:O066
O066	ends

; the relocation table of overlay O066: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G26D2D	segment byte public 'CODE'
	dw	02D4h, 00A9h, 006Ah, 05B7h	;@26D2D
G26D2D	ends
	end
