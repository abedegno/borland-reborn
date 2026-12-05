	.286p
	locals

O080	segment byte public 'CODE'
	assume	cs:O080
O080	ends

G33BD2	segment byte public 'CODE'
	db	27h, 1, 0F1h, 0, 0DDh, 0, 0D7h, 0, 0BFh, 0, 0B8h, 0, 0AAh, 0, 7Fh	;@33BD2
	db	0, 66h, 0, 5Dh, 0, 53h, 0, 39h, 0, 27h, 0, 15h, 0, 0, 0
G33BD2	ends

O081	segment para public 'CODE'
	assume	cs:O081
O081	ends
	end