	.286p
	locals

O087	segment byte public 'CODE'
	assume	cs:O087
O087	ends

G3670A	segment byte public 'CODE'
	db	0B2h, 3, 0A1h, 3, 9Ch, 3, 97h, 3, 7Eh, 3, 61h, 3, 0Fh, 3, 0F2h	;@3670A
	db	2, 0D5h, 2, 0B8h, 2, 9Bh, 2, 7Eh, 2, 61h, 2, 58h, 2, 27h, 2, 1
	db	2, 0E2h, 1, 0CAh, 1, 0AFh, 1, 8Eh, 1, 84h, 1, 7Ah, 1, 4Dh, 1, 48h
	db	1, 3Ah, 1, 27h, 1, 16h, 1, 0, 1, 0F9h, 0, 0E9h, 0, 0E4h, 0, 0C6h
	db	0, 0C1h, 0, 0B8h, 0, 0AFh, 0, 72h, 0, 63h, 0, 55h, 0, 31h, 0, 2Bh
	db	0, 16h, 0, 1, 4, 0, 0
G3670A	ends

O088	segment para public 'CODE'
	assume	cs:O088
O088	ends
	end