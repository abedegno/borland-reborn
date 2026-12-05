	.286p
	locals

O073	segment byte public 'CODE'
	assume	cs:O073
O073	ends

G2E974	segment byte public 'CODE'
	db	16h, 3, 0EAh, 2, 0D6h, 2, 0BCh, 2, 0A6h, 2, 95h, 2, 50h, 2, 5Bh	;@2E974
	db	1, 1Fh, 1, 15h, 1, 0D6h, 0, 0B0h, 0, 89h, 0, 60h, 0, 49h, 0, 2Bh
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G2E974	ends

O074	segment para public 'CODE'
	assume	cs:O074
O074	ends
	end