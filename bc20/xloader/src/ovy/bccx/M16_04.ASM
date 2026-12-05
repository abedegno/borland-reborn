	.286p
	locals

O076	segment byte public 'CODE'
	assume	cs:O076
O076	ends

G31527	segment byte public 'CODE'
	db	0FEh, 3, 0F3h, 3, 96h, 3, 6Eh, 3, 3Ah, 3, 11h, 3, 0C6h, 2, 33h	;@31527
	db	2, 2Ah, 2, 0DAh, 1, 0CEh, 1, 0C8h, 1, 0A2h, 1, 9Ah, 1, 8Bh, 1
	db	63h, 1, 55h, 1, 43h, 1, 0D7h, 0, 0CAh, 0, 90h, 0, 87h, 0, 69h
	db	0, 0F2h, 7, 0E9h, 7, 0DAh, 7, 0C8h, 7, 0C2h, 7, 0ACh, 7, 0A3h
	db	7, 70h, 7, 68h, 7, 60h, 7, 4Eh, 7, 2Bh, 7, 1Ch, 7, 1, 7, 0F2h
	db	6, 0CDh, 6, 0BEh, 6, 92h, 6, 83h, 6, 6Eh, 6, 39h, 6, 1Eh, 6, 0F6h
	db	5, 0D8h, 5, 0B5h, 5, 0F3h, 4, 0A7h, 4, 37h, 4, 31h, 4, 27h, 4
	db	17h, 4, 0Ch, 4, 97h, 9, 8Dh, 9, 82h, 9, 75h, 9, 6Fh, 9, 65h, 9
	db	57h, 9, 4Ah, 9, 44h, 9, 3Ah, 9, 2Ch, 9, 1Fh, 9, 19h, 9, 0Fh, 9
	db	1, 9, 0FBh, 8, 0DDh, 8, 9Ah, 8, 65h, 8, 5Fh, 8, 43h, 8, 17h, 8
	db	11h, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G31527	ends

O077	segment para public 'CODE'
	assume	cs:O077
O077	ends
	end