	.286p
	locals

O119	segment byte public 'CODE'
	assume	cs:O119
O119	ends

G4E28F	segment byte public 'CODE'
	db	0FBh, 3, 0C1h, 3, 0BEh, 2, 74h, 2, 6Ch, 2, 66h, 2, 5Bh, 2, 48h	;@4E28F
	db	2, 3Dh, 2, 1Bh, 2, 0FCh, 1, 0EDh, 1, 92h, 1, 85h, 1, 6Ah, 1, 3Eh
	db	1, 37h, 1, 2Dh, 1, 1Bh, 1, 10h, 1, 0E7h, 0, 0DCh, 0, 87h, 0, 74h
	db	0, 5Bh, 0, 42h, 0, 0EDh, 7, 0DBh, 7, 6Fh, 7, 55h, 7, 43h, 7, 15h
	db	7, 0DAh, 6, 11h, 6, 4, 6, 0EFh, 5, 0E8h, 5, 0D3h, 5, 73h, 5, 6Ch
	db	5, 64h, 5, 3Ch, 5, 0Eh, 5, 0F4h, 4, 3Ah, 4, 0EDh, 0Bh, 9Dh, 0Bh
	db	96h, 0Bh, 8Eh, 0Bh, 6Fh, 0Bh, 34h, 0Bh, 3Eh, 0Ah, 31h, 0Ah, 95h
	db	9, 88h, 9, 40h, 9, 33h, 9, 0CEh, 8, 93h, 8, 80h, 8, 73h, 8, 60h
	db	8, 27h, 0Eh, 12h, 0Eh, 0EAh, 0Dh, 0DBh, 0Dh, 0C6h, 0Dh, 6Fh, 0Dh
	db	20h, 0Dh, 0B0h, 0Ch, 3Ch, 0Ch, 0, 0Ch, 0
G4E28F	ends

O120	segment para public 'CODE'
	assume	cs:O120
O120	ends
	end