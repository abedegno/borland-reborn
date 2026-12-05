	.286p
	locals

O058	segment byte public 'CODE'
	assume	cs:O058
O058	ends

G1DB8C	segment byte public 'CODE'
	db	0F6h, 3, 0E8h, 3, 0CCh, 3, 0BDh, 3, 0B4h, 3, 9Eh, 3, 7Eh, 3, 77h	;@1DB8C
	db	3, 64h, 3, 50h, 3, 2Eh, 3, 27h, 3, 19h, 3, 0FDh, 2, 0DEh, 2, 0CBh
	db	2, 0A5h, 2, 9Eh, 2, 8Bh, 2, 74h, 2, 54h, 2, 4Dh, 2, 3Ah, 2, 19h
	db	2, 0FCh, 1, 0F5h, 1, 0E2h, 1, 0CBh, 1, 0B0h, 1, 8Fh, 1, 88h, 1
	db	78h, 1, 64h, 1, 4Fh, 1, 45h, 1, 14h, 1, 0F7h, 0, 0D3h, 0, 0AAh
	db	0, 99h, 0, 64h, 0, 39h, 0, 0Dh, 0, 26h, 6, 8, 6, 1, 6, 0F8h, 5
	db	7Bh, 5, 5Dh, 5, 37h, 5, 8, 5, 0F3h, 4, 0ECh, 4, 0D9h, 4, 0CDh
	db	4, 0B0h, 4, 0A7h, 4, 8Fh, 4, 89h, 4, 68h, 4, 42h, 4, 3Bh, 4, 28h
	db	4, 14h, 4, 0, 0, 0, 0
G1DB8C	ends

O059	segment para public 'CODE'
	assume	cs:O059
O059	ends
	end