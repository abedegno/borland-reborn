	.286p
	locals

O079	segment byte public 'CODE'
	assume	cs:O079
O079	ends

; the relocation table of overlay O079: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G33A7B	segment byte public 'CODE'
	dw	01E1h, 01D7h, 01CFh, 01C1h, 01B9h, 0199h, 0178h, 0154h	;@33A7B
	dw	014Eh, 011Bh, 00FDh, 00BCh, 00A1h, 0099h, 007Fh, 006Fh
	dw	005Dh, 0036h
G33A7B	ends

O080	segment para public 'CODE'
	assume	cs:O080
O080	ends
	end