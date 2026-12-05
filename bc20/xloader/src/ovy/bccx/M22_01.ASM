	.286p
	locals

O111	segment byte public 'CODE'
	assume	cs:O111
O111	ends

G4B092	segment byte public 'CODE'
	db	0FBh, 3, 0C6h, 3, 0B2h, 3, 9Eh, 3, 8Ah, 3, 6Fh, 3, 5Bh, 3, 0EEh	;@4B092
	db	2, 0C7h, 2, 0A9h, 2, 72h, 2, 6Ch, 2, 56h, 2, 47h, 2, 37h, 2, 1Eh
	db	2, 10h, 2, 0E2h, 1, 0D9h, 1, 0D1h, 1, 0AFh, 1, 5Eh, 1, 42h, 1
	db	22h, 1, 1Ch, 1, 0E5h, 0, 0CCh, 0, 0C5h, 0, 0BBh, 0, 7Ah, 0, 26h
	db	0, 0Fh, 0, 1Bh, 5, 12h, 5, 0Ah, 5, 0DAh, 4, 0, 0, 0, 0, 0, 0
G4B092	ends

O112	segment para public 'CODE'
	assume	cs:O112
O112	ends
	end