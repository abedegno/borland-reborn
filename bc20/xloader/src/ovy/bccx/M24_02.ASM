	.286p
	locals

O126	segment byte public 'CODE'
	assume	cs:O126
O126	ends

G542BC	segment byte public 'CODE'
	db	0EBh, 3, 0C9h, 3, 0B1h, 3, 0A7h, 3, 75h, 3, 70h, 3, 62h, 3, 4Fh	;@542BC
	db	3, 3Eh, 3, 28h, 3, 21h, 3, 11h, 3, 0Ch, 3, 0A1h, 2, 96h, 2, 59h
	db	2, 0Ah, 2, 0FFh, 1, 0BDh, 1, 0B2h, 1, 5Fh, 1, 54h, 1, 96h, 0, 91h
	db	0, 88h, 0, 7Fh, 0, 39h, 0, 26h, 0, 21h, 0, 13h, 0, 0ECh, 7, 0D6h
	db	7, 2Fh, 7, 8, 7, 0E8h, 6, 0CBh, 6, 0AEh, 6, 91h, 6, 74h, 6, 22h
	db	6, 5, 6, 0E8h, 5, 0CBh, 5, 0AEh, 5, 91h, 5, 74h, 5, 5Fh, 5, 42h
	db	5, 25h, 5, 1Ch, 5, 0FCh, 4, 0DAh, 4, 0B9h, 4, 8Eh, 4, 73h, 4, 52h
	db	4, 48h, 4, 2Bh, 4, 0Fh, 4, 2, 4, 0F6h, 8, 9Eh, 8, 85h, 8, 77h
	db	8, 60h, 8, 52h, 8, 4Dh, 8, 48h, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0
G542BC	ends

O127	segment para public 'CODE'
	assume	cs:O127
O127	ends
	end