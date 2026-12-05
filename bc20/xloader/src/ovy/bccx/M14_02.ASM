	.286p
	locals

O062	segment byte public 'CODE'
	assume	cs:O062
O062	ends

G21B36	segment byte public 'CODE'
	db	5Ch, 2, 0Ah, 2, 0A6h, 1, 2Dh, 1, 0, 1, 0D6h, 0, 0BBh, 0, 8Ah, 0	;@21B36
	db	4Ch, 0, 2Ch, 0, 26h, 0, 0E2h, 7, 0BDh, 7, 0ADh, 7, 9Bh, 7, 8Ch
	db	7, 2Dh, 7, 58h, 6, 3Eh, 6, 1Eh, 6, 0FBh, 5, 0D3h, 5, 0B8h, 5, 96h
	db	5, 5Eh, 5, 38h, 5, 0E1h, 4, 88h, 4, 72h, 4, 9Bh, 0Bh, 7Bh, 0Bh
	db	65h, 0Bh, 5Dh, 0Bh, 0D3h, 0Ah, 0BAh, 0Ah, 8Eh, 0Ah, 7Fh, 0Ah, 7
	db	0Ah, 70h, 9, 5Dh, 9, 4Bh, 9, 30h, 9, 0D0h, 8, 0ABh, 8, 87h, 8
	db	33h, 8, 16h, 8, 9Bh, 0Ch, 4Ah, 0Ch, 30h, 0Ch, 0, 0, 0, 0, 0, 0
G21B36	ends

O063	segment para public 'CODE'
	assume	cs:O063
O063	ends
	end