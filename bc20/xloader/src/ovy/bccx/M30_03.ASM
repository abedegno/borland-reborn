	.286p
	locals

O168	segment byte public 'CODE'
	assume	cs:O168
O168	ends

G74907	segment byte public 'CODE'
	db	0F5h, 3, 0E1h, 3, 0A3h, 3, 2Ah, 2, 1Ah, 2, 0D1h, 1, 0CAh, 1, 0C0h	;@74907
	db	1, 4Bh, 1, 33h, 1, 5Bh, 0, 0EBh, 4, 25h, 4, 11h, 4, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0
G74907	ends

O169	segment para public 'CODE'
	assume	cs:O169
O169	ends
	end