	.286p
	locals

O142	segment byte public 'CODE'
	assume	cs:O142
O142	ends

G63734	segment byte public 'CODE'
	db	74h, 3, 94h, 2, 89h, 2, 74h, 2, 61h, 2, 57h, 2, 40h, 2, 2Eh, 2	;@63734
	db	10h, 2, 8, 2, 0, 2, 0F6h, 1, 0ECh, 1, 0E3h, 1, 0D7h, 1, 0C5h, 1
	db	0B0h, 1, 0A7h, 1, 96h, 1, 8Dh, 1, 70h, 1, 58h, 1, 50h, 1, 48h
	db	1, 30h, 1, 0D3h, 0, 0BEh, 0, 6Dh, 0, 18h, 0, 9Dh, 7, 85h, 4, 75h
	db	4, 9Fh, 0Ah, 2Ch, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G63734	ends

O144	segment para public 'CODE'
	assume	cs:O144
O144	ends
	end