	.286p
	locals

O161	segment byte public 'CODE'
	assume	cs:O161
O161	ends

G6F773	segment byte public 'CODE'
	db	0BFh, 3, 0DBh, 2, 0C0h, 2, 0A3h, 2, 10h, 2, 70h, 0, 2Bh, 0, 9Dh	;@6F773
	db	5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G6F773	ends

O162	segment para public 'CODE'
	assume	cs:O162
O162	ends
	end