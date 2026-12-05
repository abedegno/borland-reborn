	.286p
	locals

O075	segment byte public 'CODE'
	assume	cs:O075
O075	ends

G30ABE	segment byte public 'CODE'
	db	0F6h, 3, 0CFh, 3, 0C2h, 3, 83h, 3, 39h, 3, 18h, 3, 0Ch, 3, 2, 3	;@30ABE
	db	0EEh, 2, 0DAh, 2, 0D2h, 2, 0C6h, 2, 87h, 2, 62h, 2, 59h, 2, 40h
	db	2, 25h, 2, 17h, 2, 7, 2, 0F9h, 1, 0D7h, 1, 0CAh, 1, 0A3h, 1, 96h
	db	1, 57h, 1, 20h, 1, 14h, 1, 0Ah, 1, 0, 1, 0D9h, 0, 0D2h, 0, 0BAh
	db	0, 7Ah, 0, 6Bh, 0, 5Fh, 0, 4Ch, 0, 34h, 0, 2Fh, 0, 27h, 0, 1Bh
	db	0, 0C4h, 7, 0BBh, 7, 90h, 7, 6Dh, 7, 60h, 7, 50h, 7, 43h, 7, 30h
	db	7, 23h, 7, 10h, 7, 0FFh, 6, 0D7h, 6, 0CEh, 6, 77h, 6, 6Ah, 6, 60h
	db	6, 34h, 6, 0DFh, 5, 0D2h, 5, 0B6h, 5, 0B1h, 5, 82h, 5, 51h, 5
	db	38h, 5, 2Bh, 5, 13h, 5, 0F7h, 4, 0E4h, 4, 0D9h, 4, 0C2h, 4, 0A1h
	db	4, 9Ch, 4, 8Bh, 4, 7Dh, 4, 62h, 4, 46h, 4, 1Dh, 4, 0B5h, 9, 82h
	db	9, 54h, 9, 49h, 9, 3Ah, 9, 31h, 9, 1Ah, 9, 0Ch, 9, 0FCh, 8, 0EEh
	db	8, 0E0h, 8, 0CEh, 8, 0B2h, 8, 7Ch, 8, 6Dh, 8, 65h, 8, 58h, 8, 19h
	db	8, 0, 0, 0, 0
G30ABE	ends

O076	segment para public 'CODE'
	assume	cs:O076
O076	ends
	end