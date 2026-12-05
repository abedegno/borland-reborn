	.286p
	locals

O082	segment byte public 'CODE'
	assume	cs:O082
O082	ends

G342D3	segment byte public 'CODE'
	db	6Ch, 3, 54h, 3, 36h, 3, 2Dh, 3, 0Eh, 3, 9Eh, 2, 8Ah, 2, 7Ch, 2	;@342D3
	db	6Bh, 2, 4Ah, 2, 38h, 2, 0E7h, 1, 0D5h, 1, 0B0h, 1, 0A1h, 1, 98h
	db	1, 8Fh, 1, 67h, 1, 5Eh, 1, 51h, 1, 3Ch, 1, 33h, 1, 0F4h, 0, 0C3h
	db	0, 0B0h, 0, 0A2h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G342D3	ends

O083	segment para public 'CODE'
	assume	cs:O083
O083	ends
	end