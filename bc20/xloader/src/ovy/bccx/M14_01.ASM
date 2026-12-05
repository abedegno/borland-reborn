	.286p
	locals

O061	segment byte public 'CODE'
	assume	cs:O061
O061	ends

G20DDB	segment byte public 'CODE'
	db	0EFh, 3, 74h, 3, 33h, 3, 18h, 3, 2, 3, 6Ch, 2, 51h, 2, 41h, 2	;@20DDB
	db	25h, 2, 2, 2, 0E6h, 1, 0EEh, 0, 84h, 0, 76h, 0, 39h, 0, 1Bh, 0
	db	15h, 0, 0Fh, 0, 52h, 7, 19h, 7, 0C9h, 6, 0BEh, 6, 0B1h, 6, 54h
	db	6, 26h, 6, 1Ch, 6, 16h, 6, 0F8h, 5, 0EAh, 5, 0DFh, 5, 0D5h, 5
	db	0CFh, 5, 0C6h, 5, 0AFh, 5, 9Bh, 5, 81h, 5, 6Fh, 5, 65h, 5, 5Ah
	db	5, 41h, 5, 0F9h, 4, 0D8h, 4, 0BBh, 4, 0B2h, 4, 0A7h, 4, 94h, 4
	db	74h, 4, 6Eh, 4, 49h, 4, 15h, 4, 0Bh, 4, 0F1h, 0Ah, 0E7h, 0Ah, 0C8h
	db	0Ah, 88h, 0Ah, 69h, 0Ah, 46h, 0Ah, 3Ch, 0Ah, 0A5h, 9, 7Dh, 9, 62h
	db	9, 58h, 9, 0Fh, 9, 0E2h, 8, 8Bh, 8, 36h, 8, 0Fh, 8, 5, 8, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G20DDB	ends

O062	segment para public 'CODE'
	assume	cs:O062
O062	ends
	end