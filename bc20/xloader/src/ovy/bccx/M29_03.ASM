	.286p
	locals

O160	segment byte public 'CODE'
	assume	cs:O160
O160	ends

G6ED69	segment byte public 'CODE'
	db	0FFh, 0, 7Ah, 0, 10h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@6ED69
	db	0, 0, 0, 0
G6ED69	ends

O161	segment para public 'CODE'
	assume	cs:O161
O161	ends
	end