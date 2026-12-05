	.286p
	locals

O177	segment byte public 'CODE'
	assume	cs:O177
O177	ends

G77465	segment byte public 'CODE'
	db	0E1h, 3, 0C2h, 3, 0B1h, 3, 6Ah, 3, 44h, 3, 1Eh, 3, 1, 3, 0E6h	;@77465
	db	2, 0D2h, 2, 99h, 2, 85h, 2, 71h, 2, 5Dh, 2, 57h, 2, 38h, 2, 1Eh
	db	2, 6, 2, 0F2h, 1, 0DCh, 1, 0A9h, 1, 0FEh, 0, 0E9h, 0, 5Dh, 0, 0EDh
	db	5, 0E7h, 5, 60h, 5, 5Ah, 5, 0F7h, 4, 0DFh, 4, 0D3h, 4, 0CDh, 4
	db	0ABh, 4, 9Ch, 4, 96h, 4, 7Ah, 4, 74h, 4, 3Dh, 4, 18h, 4, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G77465	ends

O178	segment para public 'CODE'
	assume	cs:O178
O178	ends
	end