	.286p
	locals

O134	segment byte public 'CODE'
	assume	cs:O134
O134	ends

G60146	segment byte public 'CODE'
	db	0C9h, 3, 0A8h, 3, 91h, 3, 5Ah, 3, 3Ch, 3, 1Eh, 3, 0E3h, 2, 0B7h	;@60146
	db	2, 7Fh, 2, 66h, 2, 54h, 2, 25h, 2, 14h, 2, 0FBh, 1, 0AFh, 1, 93h
	db	1, 76h, 1, 59h, 1, 3Ch, 1, 24h, 1, 0Fh, 1, 0B6h, 7, 63h, 7, 41h
	db	7, 31h, 7, 14h, 7, 0EDh, 6, 7Ah, 6, 2Fh, 6, 22h, 6, 5, 6, 0BFh
	db	5, 0A4h, 5, 7Bh, 5, 4Ch, 5, 24h, 5, 0Eh, 5, 0F6h, 4, 0C2h, 4, 9Ch
	db	4, 2Dh, 4, 3, 4, 0C7h, 0Bh, 0AAh, 0Bh, 38h, 0Bh, 74h, 0Ah, 0F6h
	db	9, 79h, 9, 33h, 9, 1Ch, 9, 0FAh, 8, 0E3h, 8, 0ACh, 8, 86h, 8, 69h
	db	8, 51h, 8, 33h, 8, 1Bh, 8, 5, 8, 26h, 0Dh, 72h, 0Ch, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G60146	ends

O135	segment para public 'CODE'
	assume	cs:O135
O135	ends
	end