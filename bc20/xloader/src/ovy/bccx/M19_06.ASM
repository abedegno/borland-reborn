	.286p
	locals

O098	segment byte public 'CODE'
	assume	cs:O098
O098	ends

G3E789	segment byte public 'CODE'
	db	0E2h, 3, 0D1h, 3, 0B7h, 3, 30h, 3, 59h, 2, 38h, 2, 27h, 2, 0FBh	;@3E789
	db	1, 0D3h, 1, 0C0h, 1, 80h, 1, 79h, 1, 5Eh, 1, 57h, 1, 35h, 1, 2Eh
	db	1, 1Bh, 1, 14h, 1, 0F5h, 0, 0DAh, 0, 0D3h, 0, 9Eh, 0, 97h, 0, 39h
	db	0, 17h, 0, 0, 0, 0, 0, 0
G3E789	ends
	end
