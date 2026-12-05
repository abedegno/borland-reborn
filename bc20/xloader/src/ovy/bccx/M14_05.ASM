	.286p
	locals

O065	segment byte public 'CODE'
	assume	cs:O065
O065	ends

G26667	segment byte public 'CODE'
	db	0E7h, 3, 0D8h, 3, 0A1h, 3, 93h, 3, 78h, 3, 19h, 3, 0E4h, 2, 0A9h	;@26667
	db	2, 41h, 2, 3Ch, 2, 21h, 2, 4, 2, 0C5h, 1, 0A9h, 1, 8Ch, 1, 72h
	db	1, 6Dh, 1, 47h, 1, 42h, 1, 27h, 1, 1Eh, 1, 3, 1, 0FEh, 0, 0F6h
	db	0, 0D0h, 0, 0C7h, 0, 0ACh, 0, 8Fh, 0, 81h, 0, 66h, 0, 5Dh, 0, 42h
	db	0, 1Fh, 0, 0E2h, 7, 0CFh, 7, 0B8h, 7, 5Bh, 7, 0C7h, 6, 94h, 6
	db	8Bh, 6, 20h, 6, 0Eh, 6, 0FAh, 5, 9Fh, 5, 5Ah, 5, 0B3h, 4, 8Ah
	db	4, 77h, 4, 4Dh, 4, 0F1h, 0Ah, 3, 0Ah, 0DAh, 9, 0A0h, 9, 9Bh, 9
	db	82h, 9, 5Dh, 9, 17h, 8, 7Ch, 0Fh, 6Eh, 0Fh, 61h, 0Fh, 54h, 0Fh
	db	47h, 0Fh, 3Ah, 0Fh, 23h, 0Fh, 72h, 0Dh, 32h, 0Dh, 88h, 0Ch, 31h
	db	10h, 0Eh, 10h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G26667	ends

O066	segment para public 'CODE'
	assume	cs:O066
O066	ends
	end