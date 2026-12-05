	.286p
	locals

O086	segment byte public 'CODE'
	assume	cs:O086
O086	ends

G36293	segment byte public 'CODE'
	db	0DEh, 3, 0D9h, 3, 0CFh, 3, 0B8h, 3, 0A9h, 3, 93h, 3, 8Ah, 3, 4Bh	;@36293
	db	3, 0FCh, 2, 30h, 2, 2Bh, 2, 1Fh, 2, 13h, 2, 0FDh, 1, 0EBh, 1, 0AFh
	db	1, 9Ah, 1, 91h, 1, 8Ch, 1, 80h, 1, 66h, 1, 49h, 1, 40h, 1, 2Ch
	db	1, 23h, 1, 19h, 1, 0D4h, 0, 0C8h, 0, 0BCh, 0, 52h, 0, 0Fh, 0, 7
	db	4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G36293	ends

O087	segment para public 'CODE'
	assume	cs:O087
O087	ends
	end