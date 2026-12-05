	.286p
	locals

O117	segment byte public 'CODE'
	assume	cs:O117
O117	ends

G4D165	segment byte public 'CODE'
	db	83h, 2, 62h, 2, 38h, 2, 26h, 2, 9, 2, 0DBh, 1, 0A0h, 1, 6Eh, 1	;@4D165
	db	3Eh, 1, 2Eh, 1, 10h, 1, 4, 1, 0E3h, 0, 9Ch, 0, 7Bh, 0, 5Bh, 0
	db	3Fh, 0, 37h, 0, 1Bh, 0, 13h, 0, 46h, 7, 2Dh, 7, 20h, 7, 0ACh, 5
	db	0A4h, 5, 93h, 5, 8Bh, 5, 6Fh, 5, 5Ch, 5, 50h, 5, 46h, 5, 0BDh
	db	4, 0B2h, 4, 0A4h, 4, 7Dh, 4, 96h, 9, 89h, 9, 68h, 9, 37h, 9, 0F8h
	db	8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0
G4D165	ends

O118	segment para public 'CODE'
	assume	cs:O118
O118	ends
	end