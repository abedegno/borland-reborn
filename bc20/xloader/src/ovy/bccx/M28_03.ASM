	.286p
	locals

O154	segment byte public 'CODE'
	assume	cs:O154
O154	ends

G6A271	segment byte public 'CODE'
	db	0Fh dup (0)	;@6A271
G6A271	ends

O155	segment para public 'CODE'
	assume	cs:O155
O155	ends
	end