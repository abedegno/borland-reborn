	.286p
	locals

O068	segment byte public 'CODE'
	assume	cs:O068
O068	ends

G28357	segment byte public 'CODE'
	db	0EFh, 3, 0D8h, 3, 88h, 3, 70h, 3, 0F2h, 2, 0E0h, 2, 99h, 2, 0F6h	;@28357
	db	1, 0E9h, 1, 0D2h, 1, 0C0h, 1, 6Eh, 1, 46h, 1, 84h, 0, 74h, 0, 66h
	db	0, 5Fh, 0, 55h, 0, 33h, 0, 0F9h, 7, 0F2h, 7, 0E7h, 7, 0D1h, 7
	db	95h, 7, 19h, 7, 0FDh, 6, 0D0h, 6, 75h, 6, 45h, 6, 2Fh, 6, 6, 6
	db	8Fh, 5, 80h, 5, 58h, 5, 23h, 5, 1Ah, 5, 9, 5, 0D9h, 4, 0C8h, 4
	db	0A8h, 4, 84h, 4, 73h, 4, 53h, 4, 39h, 4, 12h, 4, 9, 4, 0F4h, 0Bh
	db	0B1h, 0Bh, 94h, 0Bh, 2, 0Ah, 0E5h, 9, 0F9h, 8, 87h, 8, 0B6h, 0Ch
	db	59h, 0Ch, 30h, 0Ch, 0Fh, 0Ch, 0, 0, 0, 0, 0, 0, 0
G28357	ends

O069	segment para public 'CODE'
	assume	cs:O069
O069	ends
	end