	.286p
	locals

O171	segment byte public 'CODE'
	assume	cs:O171
O171	ends

G75C18	segment byte public 'CODE'
	db	3Bh, 1, 8, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@75C18
	db	0, 0, 0
G75C18	ends
	end
