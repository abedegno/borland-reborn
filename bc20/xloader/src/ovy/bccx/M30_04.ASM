	.286p
	locals

O169	segment byte public 'CODE'
	assume	cs:O169
O169	ends

G74DFC	segment byte public 'CODE'
	db	0FEh, 3, 0B9h, 3, 0AFh, 3, 0A4h, 3, 9Bh, 3, 86h, 3, 7Dh, 3, 76h	;@74DFC
	db	3, 69h, 3, 0Ah, 3, 0, 3, 0E8h, 2, 0DEh, 2, 0D5h, 2, 0A3h, 2, 8Bh
	db	2, 0FFh, 1, 0F5h, 1, 0E8h, 1, 0BCh, 1, 0ADh, 1, 73h, 1, 3Dh, 1
	db	2Fh, 1, 22h, 1, 0E2h, 0, 53h, 0, 33h, 0, 28h, 0, 10h, 0, 0C3h
	db	4, 0B8h, 4, 89h, 4, 83h, 4, 55h, 4, 26h, 4, 19h, 4, 10h, 4, 0
	db	0, 0, 0, 0, 0, 0, 0
G74DFC	ends

O170	segment para public 'CODE'
	assume	cs:O170
O170	ends
	end