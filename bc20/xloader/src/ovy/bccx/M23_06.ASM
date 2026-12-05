	.286p
	locals

O121	segment byte public 'CODE'
	assume	cs:O121
O121	ends

G51325	segment byte public 'CODE'
	db	0C0h, 3, 6Ah, 3, 0Eh, 3, 0D9h, 2, 0ACh, 2, 0A0h, 2, 93h, 2, 7Eh	;@51325
	db	2, 9Dh, 1, 3Ah, 1, 14h, 1, 0E2h, 0, 0CBh, 0, 0B2h, 0, 0A7h, 0
	db	9Ah, 0, 81h, 0, 50h, 0, 4Bh, 0, 3Ah, 0, 0F0h, 7, 0E9h, 7, 0E2h
	db	7, 0DBh, 7, 0D4h, 7, 0BAh, 7, 0A5h, 7, 9Eh, 7, 7Eh, 7, 77h, 7
	db	5Fh, 7, 5, 7, 0EAh, 6, 0BFh, 6, 0B5h, 6, 3Ah, 6, 13h, 6, 0Eh, 6
	db	0F7h, 5, 0E0h, 5, 0D5h, 5, 0C6h, 5, 0BEh, 5, 0A4h, 5, 93h, 5, 75h
	db	5, 3Fh, 5, 2Fh, 5, 11h, 5, 0F6h, 4, 0A6h, 4, 2Bh, 4, 84h, 0Bh
	db	7Bh, 0Bh, 69h, 0Bh, 60h, 0Bh, 42h, 0Bh, 27h, 0Bh, 0CAh, 0Ah, 88h
	db	0Ah, 7Ah, 0Ah, 6Eh, 0Ah, 60h, 0Ah, 91h, 9, 86h, 9, 78h, 9, 66h
	db	9, 4, 9, 0E1h, 8, 0BDh, 8, 3Ah, 8, 15h, 8, 0Ah, 8, 39h, 0Ch, 0
	db	0, 0, 0, 0, 0, 0
G51325	ends

O122	segment para public 'CODE'
	assume	cs:O122
O122	ends
	end