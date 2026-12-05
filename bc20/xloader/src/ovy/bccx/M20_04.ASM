	.286p
	locals

O102	segment byte public 'CODE'
	assume	cs:O102
O102	ends

; the relocation table of overlay O102: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G42F06	segment byte public 'CODE'
	dw	00F4h, 00BAh, 009Fh, 008Ah, 0074h, 005Fh, 0018h, 000Eh	;@42F06
G42F06	ends

O103	segment para public 'CODE'
	assume	cs:O103
O103	ends
	end