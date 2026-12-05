	.286p
	locals

O139	segment byte public 'CODE'
	assume	cs:O139
O139	ends

G6240C	segment byte public 'CODE'
	db	96h, 1, 8Dh, 1, 84h, 1, 7Bh, 1, 72h, 1, 67h, 1, 55h, 1, 4Ah, 1	;@6240C
	db	2Fh, 1, 12h, 1, 0F7h, 0, 0DCh, 0, 0C1h, 0, 0A6h, 0, 89h, 0, 6Ch
	db	0, 4Fh, 0, 32h, 0, 25h, 0, 1Ch, 0, 12h, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0
G6240C	ends

O140	segment para public 'CODE'
	assume	cs:O140
O140	ends
	end