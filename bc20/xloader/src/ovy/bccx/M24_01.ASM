	.286p
	locals

O124	segment byte public 'CODE'
	assume	cs:O124
O124	ends

G53961	segment byte public 'CODE'
	db	3Bh, 1, 9, 1, 0CAh, 0, 87h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@53961
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G53961	ends

O126	segment para public 'CODE'
	assume	cs:O126
O126	ends
	end