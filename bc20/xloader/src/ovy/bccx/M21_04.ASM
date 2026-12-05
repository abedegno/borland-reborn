	.286p
	locals

O108	segment byte public 'CODE'
	assume	cs:O108
O108	ends

G48EF2	segment byte public 'CODE'
	db	0CFh, 2, 81h, 2, 5Ch, 2, 2Ah, 2, 0Ch, 2, 0E6h, 1, 0CCh, 1, 0C1h	;@48EF2
	db	1, 9Ah, 1, 88h, 1, 56h, 1, 36h, 1, 10h, 1, 0E2h, 0, 90h, 0, 23h
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G48EF2	ends

O109	segment para public 'CODE'
	assume	cs:O109
O109	ends
	end