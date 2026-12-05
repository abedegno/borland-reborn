	.286p
	locals

O057	segment byte public 'CODE'
	assume	cs:O057
O057	ends

G1D533	segment byte public 'CODE'
	db	0C3h, 3, 0A7h, 3, 95h, 3, 8Fh, 3, 55h, 3, 35h, 3, 2Bh, 3, 0Bh	;@1D533
	db	3, 0E5h, 2, 5Dh, 0, 23h, 5, 1Dh, 5, 0B9h, 4, 95h, 4, 76h, 4, 28h
	db	4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G1D533	ends

O058	segment para public 'CODE'
	assume	cs:O058
O058	ends
	end