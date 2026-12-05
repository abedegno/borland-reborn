	.286p
	locals

O084	segment byte public 'CODE'
	assume	cs:O084
O084	ends

G354F4	segment byte public 'CODE'
	db	0D9h, 3, 0EDh, 2, 50h, 1, 47h, 0, 76h, 7, 93h, 6, 24h, 6, 0C6h	;@354F4
	db	5, 0A3h, 5, 0Bh, 5, 0Eh, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G354F4	ends
	end
