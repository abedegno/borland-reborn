	.286p
	locals

O092	segment byte public 'CODE'
	assume	cs:O092
O092	ends

G3B575	segment byte public 'CODE'
	db	0FEh, 3, 0F3h, 3, 0E4h, 3, 0DEh, 3, 0C1h, 3, 0BBh, 3, 9Bh, 3, 95h	;@3B575
	db	3, 61h, 3, 5Bh, 3, 41h, 3, 3Bh, 3, 35h, 3, 29h, 3, 23h, 3, 18h
	db	3, 8, 3, 0F9h, 2, 0F0h, 2, 0DFh, 2, 0D9h, 2, 0BCh, 2, 0B6h, 2
	db	0B0h, 2, 0A0h, 2, 9Ah, 2, 0EFh, 1, 0E6h, 1, 0DAh, 1, 0D4h, 1, 0CDh
	db	1, 0C7h, 1, 0B4h, 1, 0A3h, 1, 4Fh, 1, 78h, 0, 4Ch, 0, 32h, 0, 26h
	db	0, 4Dh, 7, 10h, 7, 0Bh, 7, 0E6h, 6, 0DAh, 6, 9Ah, 6, 86h, 6, 50h
	db	6, 22h, 6, 12h, 6, 64h, 5, 55h, 5, 48h, 5, 3Ch, 5, 7, 5, 0F3h
	db	4, 0ACh, 4, 80h, 4, 78h, 4, 70h, 4, 6Ah, 4, 5Bh, 4, 55h, 4, 46h
	db	4, 40h, 4, 2Fh, 4, 29h, 4, 4, 4, 0FBh, 0Bh, 0DDh, 0Bh, 0BFh, 0Bh
	db	8Eh, 0Bh, 7Eh, 0Bh, 1Bh, 0Bh, 0, 0Bh, 0CEh, 0Ah, 86h, 0Ah, 67h
	db	0Ah, 97h, 9, 8Ch, 9, 78h, 9, 39h, 9, 0E2h, 8, 0D0h, 8, 30h, 8
	db	20h, 8, 49h, 0Fh, 37h, 0Fh, 7, 0Fh, 0ECh, 0Eh, 0BCh, 0Eh, 0A5h
	db	0Eh, 9Dh, 0Eh, 8Ch, 0Eh, 55h, 0Eh, 4Dh, 0Eh, 1Eh, 0Eh, 0AFh, 0Dh
	db	64h, 0Dh, 0C6h, 0Ch, 0A0h, 0Ch, 5Dh, 0Ch, 3Eh, 0Ch, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G3B575	ends

O093	segment para public 'CODE'
	assume	cs:O093
O093	ends
	end