	.286p
	locals

O118	segment byte public 'CODE'
	assume	cs:O118
O118	ends

; the relocation table of overlay O118: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G4D42D	segment byte public 'CODE'
	dw	0256h, 0250h, 022Bh, 0209h, 0200h, 01F4h, 01DAh, 01C1h	;@4D42D
	dw	01A2h, 0195h, 018Ch, 016Fh, 0158h, 0142h, 012Eh, 0124h
	dw	0104h, 00B2h, 009Eh, 0087h, 0020h, 000Dh
G4D42D	ends

O119	segment para public 'CODE'
	assume	cs:O119
O119	ends
	end