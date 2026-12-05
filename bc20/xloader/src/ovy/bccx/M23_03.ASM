	.286p
	locals

O118	segment byte public 'CODE'
	assume	cs:O118
O118	ends

G4D42D	segment byte public 'CODE'
	db	56h, 2, 50h, 2, 2Bh, 2, 9, 2, 0, 2, 0F4h, 1, 0DAh, 1, 0C1h, 1	;@4D42D
	db	0A2h, 1, 95h, 1, 8Ch, 1, 6Fh, 1, 58h, 1, 42h, 1, 2Eh, 1, 24h, 1
	db	4, 1, 0B2h, 0, 9Eh, 0, 87h, 0, 20h, 0, 0Dh, 0, 0, 0, 0, 0, 0, 0
	db	0
G4D42D	ends

O119	segment para public 'CODE'
	assume	cs:O119
O119	ends
	end