	.286p
	locals

O158	segment byte public 'CODE'
	assume	cs:O158
O158	ends

G6D8AA	segment byte public 'CODE'
	db	0F1h, 3, 0E7h, 3, 0C1h, 3, 9Ch, 3, 88h, 3, 63h, 3, 10h, 3, 0F5h	;@6D8AA
	db	2, 0E1h, 2, 0CDh, 2, 0BBh, 2, 0AAh, 2, 94h, 2, 75h, 2, 50h, 2
	db	3Fh, 2, 29h, 2, 1Ah, 2, 0F3h, 1, 0C6h, 1, 0B4h, 1, 92h, 1, 83h
	db	1, 67h, 1, 58h, 1, 3Ah, 1, 23h, 1, 14h, 1, 0Bh, 1, 0EDh, 0, 0CAh
	db	0, 9Dh, 0, 0EAh, 7, 0Bh, 7, 0EEh, 6, 0A5h, 6, 4Ah, 6, 0DDh, 4
	db	0BDh, 4, 0AFh, 4, 9Fh, 4, 86h, 4, 7Ch, 4, 5Dh, 4, 47h, 4, 24h
	db	4, 0F8h, 9, 0EDh, 9, 0A7h, 9, 73h, 9, 65h, 9, 52h, 9, 45h, 9, 2Fh
	db	9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G6D8AA	ends

O159	segment para public 'CODE'
	assume	cs:O159
O159	ends
	end