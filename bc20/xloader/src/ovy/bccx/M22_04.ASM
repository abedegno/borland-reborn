	.286p
	locals

O114	segment byte public 'CODE'
	assume	cs:O114
O114	ends

G4B95B	segment byte public 'CODE'
	db	0FEh, 3, 0F3h, 3, 0EAh, 3, 0E4h, 3, 0D7h, 3, 0C9h, 3, 8Eh, 3, 86h	;@4B95B
	db	3, 5Ah, 3, 43h, 3, 24h, 3, 7Ah, 2, 70h, 2, 65h, 2, 25h, 2, 16h
	db	2, 0F6h, 1, 0C1h, 1, 0B3h, 1, 0A6h, 1, 9Ah, 1, 69h, 1, 0F1h, 0
	db	0E9h, 0, 93h, 0, 73h, 0, 68h, 0, 50h, 0, 21h, 7, 16h, 7, 0F2h
	db	6, 0ECh, 6, 0D8h, 6, 0D0h, 6, 0C5h, 6, 0ACh, 6, 64h, 6, 56h, 6
	db	4Ah, 6, 1Ch, 6, 7, 6, 65h, 4, 5Bh, 4, 43h, 4, 2Dh, 4, 24h, 4, 8
	db	4, 0, 0, 0, 0, 0, 0, 0
G4B95B	ends

O115	segment para public 'CODE'
	assume	cs:O115
O115	ends
	end