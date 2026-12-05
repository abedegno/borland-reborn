	.286p
	locals

O101	segment byte public 'CODE'
	assume	cs:O101
O101	ends

G42D97	segment byte public 'CODE'
	db	16h, 0, 2Bh, 0, 52h, 0, 70h, 0, 0CFh, 2, 0E4h, 2, 7, 3, 1Ah, 3	;@42D97
	db	42h, 3, 52h, 3, 67h, 4, 87h, 4, 0D8h, 4, 6Fh, 5, 0E3h, 8, 74h
	db	9, 7, 0Ah, 7Ch, 0Bh, 89h, 0Bh, 0E3h, 0Bh, 21h, 0Dh, 34h, 0Dh, 5Fh
	db	0Dh, 72h, 0Dh, 0EDh, 0Dh, 49h, 0Eh, 0F3h, 0Eh, 15h, 0Fh, 25h, 0Fh
	db	48h, 0Fh, 5Dh, 10h, 87h, 10h, 9Dh, 10h, 0FDh, 10h, 10h, 11h, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G42D97	ends

O102	segment para public 'CODE'
	assume	cs:O102
O102	ends
	end