	.286p
	locals

O079	segment byte public 'CODE'
	assume	cs:O079
O079	ends

G33A7B	segment byte public 'CODE'
	db	0E1h, 1, 0D7h, 1, 0CFh, 1, 0C1h, 1, 0B9h, 1, 99h, 1, 78h, 1, 54h	;@33A7B
	db	1, 4Eh, 1, 1Bh, 1, 0FDh, 0, 0BCh, 0, 0A1h, 0, 99h, 0, 7Fh, 0, 6Fh
	db	0, 5Dh, 0, 36h, 0, 0
G33A7B	ends

O080	segment para public 'CODE'
	assume	cs:O080
O080	ends
	end