	.286p
	locals

O063	segment byte public 'CODE'
	assume	cs:O063
O063	ends

G22C3E	segment byte public 'CODE'
	db	0FBh, 3, 0F3h, 3, 0D3h, 3, 70h, 3, 52h, 3, 39h, 3, 31h, 3, 11h	;@22C3E
	db	3, 0DEh, 2, 25h, 2, 3, 1, 0E7h, 0, 95h, 0, 83h, 0, 2Ch, 0, 10h
	db	0, 0DAh, 5, 0BCh, 5, 0B0h, 5, 62h, 5, 56h, 5, 0D8h, 4, 0CAh, 4
	db	94h, 4, 88h, 4, 7Ch, 4, 3Ah, 4, 11h, 4, 1Bh, 0Ah, 0E1h, 9, 9Ch
	db	9, 94h, 9, 8Ch, 9, 6Bh, 9, 58h, 9, 0FAh, 8, 70h, 0Fh, 5Ch, 0Fh
	db	48h, 0Fh, 0C1h, 0Eh, 0B7h, 0Eh, 0B0h, 0Eh, 6Ch, 0Eh, 62h, 0Eh
	db	5Bh, 0Eh, 9Eh, 0Dh, 8Eh, 0Dh, 94h, 10h, 7Bh, 10h, 69h, 10h, 5Eh
	db	10h, 55h, 10h, 50h, 10h, 37h, 10h, 0, 0, 0, 0, 0, 0
G22C3E	ends

O064	segment para public 'CODE'
	assume	cs:O064
O064	ends
	end