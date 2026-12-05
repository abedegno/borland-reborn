	.286p
	locals

O135	segment byte public 'CODE'
	assume	cs:O135
O135	ends

G60200	segment byte public 'CODE'
	db	10h dup (0)	;@60200
G60200	ends
	end
