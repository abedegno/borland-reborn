	.286p
	locals

O156	segment byte public 'CODE'
	assume	cs:O156
O156	ends

G6B834	segment byte public 'CODE'
	db	0FDh, 3, 39h, 2, 11h, 0, 2Fh, 5, 10h, 4, 0, 0	;@6B834
G6B834	ends

O157	segment para public 'CODE'
	assume	cs:O157
O157	ends
	end