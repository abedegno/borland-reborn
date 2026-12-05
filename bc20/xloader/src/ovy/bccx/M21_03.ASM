	.286p
	locals

O107	segment byte public 'CODE'
	assume	cs:O107
O107	ends

G48B88	segment byte public 'CODE'
	db	89h, 3, 0ADh, 2, 60h, 2, 19h, 2, 0F3h, 1, 0DAh, 1, 4Bh, 1, 21h	;@48B88
	db	1, 0Bh, 1, 4, 1, 0B5h, 0, 9Bh, 0, 0E7h, 7, 6Ah, 7, 43h, 7, 0FDh
	db	6, 0A4h, 5, 32h, 5, 0Ch, 5, 0E5h, 4, 0BCh, 4, 28h, 4, 0DEh, 0Bh
	db	0CAh, 0Bh, 0BDh, 0Bh, 66h, 0Bh, 58h, 0Bh, 7, 0Bh, 0D3h, 0Ah, 0BAh
	db	0Ah, 19h, 0Ah, 0B6h, 9, 4, 0Ch, 0, 0, 0, 0, 0, 0
G48B88	ends

O108	segment para public 'CODE'
	assume	cs:O108
O108	ends
	end