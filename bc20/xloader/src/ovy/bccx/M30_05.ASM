	.286p
	locals

O170	segment byte public 'CODE'
	assume	cs:O170
O170	ends

G75366	segment byte public 'CODE'
	db	0FEh, 3, 0A8h, 3, 80h, 3, 6Ch, 3, 48h, 3, 3Bh, 3, 2Eh, 3, 28h	;@75366
	db	3, 8, 3, 0CFh, 2, 0C4h, 2, 9Ah, 2, 86h, 2, 72h, 2, 56h, 2, 39h
	db	2, 32h, 2, 2, 2, 0B7h, 1, 0ADh, 1, 9Eh, 1, 54h, 1, 5Eh, 0, 26h
	db	0, 14h, 0, 0Ch, 5, 0EBh, 4, 0C0h, 4, 0B9h, 4, 9Bh, 4, 89h, 4, 7Bh
	db	4, 45h, 4, 3Bh, 4, 31h, 4, 0Eh, 4, 0, 0
G75366	ends

O171	segment para public 'CODE'
	assume	cs:O171
O171	ends
	end