	.286p
	locals

O136	segment byte public 'CODE'
	assume	cs:O136
O136	ends

G60D1B	segment byte public 'CODE'
	db	0BDh, 2, 7Fh, 2, 74h, 2, 23h, 2, 0D3h, 1, 0C0h, 1, 81h, 1, 6Eh	;@60D1B
	db	1, 31h, 1, 1Eh, 1, 0F0h, 0, 0DDh, 0, 0A0h, 0, 8Dh, 0, 7Dh, 0, 69h
	db	0, 54h, 0, 3Eh, 0, 0C9h, 7, 0A8h, 7, 90h, 7, 67h, 7, 37h, 7, 0Ah
	db	5, 78h, 9, 6Dh, 9, 8, 9, 0Fh, 8, 5, 8, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0
G60D1B	ends

O137	segment para public 'CODE'
	assume	cs:O137
O137	ends
	end