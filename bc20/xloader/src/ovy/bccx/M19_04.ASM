	.286p
	locals

O096	segment byte public 'CODE'
	assume	cs:O096
O096	ends

G3CF79	segment byte public 'CODE'
	db	0EFh, 1, 0E0h, 1, 0DAh, 1, 95h, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@3CF79
	db	0, 0, 0, 0, 0
G3CF79	ends

O097	segment para public 'CODE'
	assume	cs:O097
O097	ends
	end