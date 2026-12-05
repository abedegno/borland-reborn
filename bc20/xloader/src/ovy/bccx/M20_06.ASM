	.286p
	locals

O104	segment byte public 'CODE'
	assume	cs:O104
O104	ends

G44282	segment byte public 'CODE'
	db	49h, 0, 55h, 0, 0DEh, 0, 0EFh, 0, 8Ah, 1, 9Bh, 1, 0, 0	;@44282
G44282	ends
	end
