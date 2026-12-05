	.286p
	locals

O115	segment byte public 'CODE'
	assume	cs:O115
O115	ends

G4C173	segment byte public 'CODE'
	db	0F7h, 3, 0EDh, 3, 0CFh, 3, 0C7h, 3, 0BDh, 3, 0B5h, 3, 0ADh, 3	;@4C173
	db	0A3h, 3, 9Bh, 3, 4Fh, 3, 29h, 3, 0F9h, 2, 0E2h, 2, 0DDh, 2, 9Fh
	db	2, 80h, 2, 7Bh, 2, 73h, 2, 53h, 2, 4Bh, 2, 45h, 2, 36h, 2, 2Dh
	db	2, 28h, 2, 1Ch, 2, 0EFh, 1, 0EAh, 1, 0AAh, 1, 94h, 1, 0DCh, 0
	db	0D1h, 0, 0BDh, 0, 0B5h, 0, 0ABh, 0, 0A6h, 0, 1Ah, 0, 0Ah, 0, 0A0h
	db	7, 8Fh, 7, 80h, 7, 78h, 7, 51h, 7, 4Bh, 7, 39h, 7, 1Dh, 7, 0EFh
	db	6, 9Dh, 6, 95h, 6, 84h, 6, 7Bh, 6, 72h, 6, 61h, 6, 59h, 6, 1Ah
	db	6, 14h, 6, 0Ch, 6, 3, 6, 0FEh, 5, 0DCh, 5, 0CEh, 5, 87h, 5, 75h
	db	5, 6Dh, 5, 31h, 5, 28h, 5, 1Fh, 5, 0F3h, 4, 0D5h, 4, 0B7h, 4, 0B2h
	db	4, 9Fh, 4, 9Ah, 4, 92h, 4, 8Ch, 4, 84h, 4, 7Bh, 4, 76h, 4, 54h
	db	4, 46h, 4, 1Dh, 4, 0FFh, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G4C173	ends

O116	segment para public 'CODE'
	assume	cs:O116
O116	ends
	end