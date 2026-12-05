	.286p
	locals

O131	segment byte public 'CODE'
	assume	cs:O131
O131	ends

G5CA1B	segment byte public 'CODE'
	db	0D7h, 3, 0C1h, 3, 7Bh, 3, 70h, 3, 60h, 3, 0E4h, 2, 0D9h, 2, 0C9h	;@5CA1B
	db	2, 27h, 0, 14h, 0, 0E0h, 7, 0D5h, 7, 67h, 7, 5Ch, 7, 0D0h, 6, 0BDh
	db	6, 8Dh, 6, 82h, 6, 72h, 6, 2Ah, 5, 17h, 5, 51h, 4, 3Eh, 4, 0F9h
	db	0Bh, 37h, 0Bh, 0D5h, 9, 88h, 8, 7Dh, 8, 5Dh, 8, 52h, 8, 33h, 8
	db	28h, 8, 5Eh, 0Dh, 53h, 0Dh, 0E0h, 0Ch, 96h, 0Ch, 56h, 0Ch, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0
G5CA1B	ends

O132	segment para public 'CODE'
	assume	cs:O132
O132	ends
	end