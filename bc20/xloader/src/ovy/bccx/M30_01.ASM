	.286p
	locals

O166	segment byte public 'CODE'
	assume	cs:O166
O166	ends

G735FE	segment byte public 'CODE'
	db	0F2h, 3, 44h, 2, 3Eh, 2, 22h, 2, 5, 2, 0FFh, 1, 0EDh, 1, 0E1h	;@735FE
	db	1, 0C3h, 1, 0B8h, 1, 2Fh, 1, 0B6h, 0, 56h, 0, 0F9h, 7, 0E3h, 7
	db	6Fh, 7, 61h, 7, 17h, 7, 0Dh, 7, 7, 7, 0FCh, 6, 0F3h, 6, 0E3h, 6
	db	0DDh, 6, 0CDh, 6, 0BDh, 6, 0AFh, 6, 0A9h, 6, 8Eh, 6, 84h, 6, 6Bh
	db	6, 60h, 6, 56h, 6, 50h, 6, 42h, 6, 0D7h, 5, 0C9h, 5, 8Bh, 5, 85h
	db	5, 7Ch, 5, 5Ah, 5, 4Bh, 5, 45h, 5, 3Eh, 5, 2Dh, 5, 27h, 5, 21h
	db	5, 13h, 5, 0ECh, 4, 91h, 4, 8Bh, 4, 82h, 4, 60h, 4, 51h, 4, 4Bh
	db	4, 42h, 4, 30h, 4, 2Ah, 4, 24h, 4, 14h, 4, 0B4h, 0Bh, 0AAh, 0Bh
	db	95h, 0Bh, 8Fh, 0Bh, 89h, 0Bh, 80h, 0Bh, 6Ch, 0Bh, 60h, 0Bh, 37h
	db	0Bh, 21h, 0Bh, 0FAh, 0Ah, 0CEh, 0Ah, 2Ah, 0Ah, 9, 0Ah, 0DBh, 9
	db	85h, 9, 6Fh, 9, 5Ah, 9, 50h, 9, 40h, 9, 39h, 9, 29h, 9, 19h, 9
	db	0Eh, 9, 6, 9, 0, 9, 0ECh, 8, 0E0h, 8, 0AFh, 8, 73h, 8, 6Bh, 8
	db	14h, 8, 8, 8, 0FFh, 7, 0, 0, 0, 0, 0, 0
G735FE	ends

O167	segment para public 'CODE'
	assume	cs:O167
O167	ends
	end