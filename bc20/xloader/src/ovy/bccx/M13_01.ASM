	.286p
	locals

O095	segment byte public 'CODE'

O095	ends

G1B60E	segment byte public 'CODE'
	db	12h dup (0)	;@1B60E
G1B60E	ends

O056	segment para public 'CODE'
	assume	cs:O056
O056	ends
	end