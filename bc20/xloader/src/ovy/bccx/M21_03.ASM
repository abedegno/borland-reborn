	.286p
	locals

O107	segment byte public 'CODE'
	assume	cs:O107
O107	ends

; the relocation table of overlay O107: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G48B88	segment byte public 'CODE'
	dw	0389h, 02ADh, 0260h, 0219h, 01F3h, 01DAh, 014Bh, 0121h	;@48B88
	dw	010Bh, 0104h, 00B5h, 009Bh, 07E7h, 076Ah, 0743h, 06FDh
	dw	05A4h, 0532h, 050Ch, 04E5h, 04BCh, 0428h, 0BDEh, 0BCAh
	dw	0BBDh, 0B66h, 0B58h, 0B07h, 0AD3h, 0ABAh, 0A19h, 09B6h
	dw	0C04h
G48B88	ends

O108	segment para public 'CODE'
	assume	cs:O108
O108	ends
	end