	.286p
	locals

O078	segment byte public 'CODE'
	assume	cs:O078
O078	ends

; the relocation table of overlay O078: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G3386E	segment byte public 'CODE'
	dw	023Bh, 022Eh, 01E3h, 01BDh, 01B2h, 017Ch, 016Fh, 0147h	;@3386E
	dw	0137h, 012Ah, 00F6h, 00E5h, 00D0h, 00C8h, 0086h, 0079h
	dw	0068h
G3386E	ends
	end
