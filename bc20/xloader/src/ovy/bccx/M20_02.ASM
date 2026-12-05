	.286p
	locals

O100	segment byte public 'CODE'
	assume	cs:O100
O100	ends

G41C61	segment byte public 'CODE'
	db	4Bh, 3, 0EEh, 2, 0A0h, 2, 5Eh, 2, 0EAh, 1, 0A8h, 1, 7Eh, 1, 2Bh	;@41C61
	db	1, 0E8h, 0, 0A5h, 0, 94h, 0, 77h, 0, 4Ch, 0, 0, 0, 0, 0, 0
G41C61	ends

O101	segment para public 'CODE'
	assume	cs:O101
O101	ends
	end