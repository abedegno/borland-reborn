	.286p
	locals

O088	segment byte public 'CODE'
	assume	cs:O088
O088	ends

G36D80	segment byte public 'CODE'
	db	0F9h, 3, 0C1h, 3, 0B6h, 3, 54h, 3, 4Eh, 3, 48h, 3, 3Eh, 3, 36h	;@36D80
	db	3, 2Fh, 3, 23h, 3, 0F8h, 2, 0CDh, 2, 83h, 2, 79h, 2, 6Ah, 2, 0D3h
	db	1, 0CDh, 1, 0C7h, 1, 0BDh, 1, 0ABh, 1, 97h, 1, 86h, 1, 75h, 1
	db	64h, 1, 0F9h, 0, 0EEh, 0, 9Bh, 0, 26h, 0, 16h, 6, 0F5h, 5, 0B7h
	db	5, 0A5h, 5, 77h, 5, 69h, 5, 7, 5, 0FDh, 4, 0F3h, 4, 0CFh, 4, 0B6h
	db	4, 81h, 4, 53h, 4, 39h, 4, 32h, 4, 23h, 4, 14h, 4, 0Ah, 4, 0, 0
	db	0, 0
G36D80	ends

O089	segment para public 'CODE'
	assume	cs:O089
O089	ends
	end