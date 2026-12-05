	.286p
	locals

O110	segment byte public 'CODE'
	assume	cs:O110
O110	ends

G4AACC	segment byte public 'CODE'
	db	0E7h, 3, 0A7h, 3, 8Bh, 3, 76h, 3, 5Ah, 3, 45h, 3, 30h, 3, 0Dh	;@4AACC
	db	3, 0F1h, 2, 0D6h, 2, 0BAh, 2, 6Dh, 2, 49h, 2, 24h, 2, 6, 2, 0F4h
	db	1, 0DFh, 1, 0D6h, 1, 9Bh, 1, 89h, 1, 74h, 1, 6Bh, 1, 0C5h, 0, 49h
	db	0, 36h, 0, 0CBh, 7, 86h, 7, 78h, 7, 4Ch, 7, 32h, 7, 23h, 7, 14h
	db	7, 3, 7, 0F7h, 6, 0ECh, 6, 0D9h, 6, 0C1h, 6, 85h, 6, 73h, 6, 6Ch
	db	6, 46h, 6, 39h, 6, 2Ch, 6, 1Fh, 6, 12h, 6, 5, 6, 0F8h, 5, 0EBh
	db	5, 0DEh, 5, 0D1h, 5, 0BFh, 5, 0B2h, 5, 9Ah, 5, 8Eh, 5, 83h, 5
	db	32h, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G4AACC	ends
	end
