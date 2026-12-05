	.286p
	locals

O109	segment byte public 'CODE'
	assume	cs:O109
O109	ends

G4A16F	segment byte public 'CODE'
	db	0E2h, 3, 0B5h, 3, 91h, 3, 80h, 3, 6Bh, 3, 5Fh, 3, 46h, 3, 2Eh	;@4A16F
	db	3, 4, 3, 0CDh, 2, 0B3h, 2, 9Dh, 2, 81h, 2, 31h, 2, 97h, 1, 86h
	db	1, 6Fh, 1, 65h, 1, 59h, 1, 49h, 1, 22h, 1, 9, 1, 2, 1, 0CAh, 0
	db	9Dh, 0, 8Eh, 0, 84h, 0, 76h, 0, 5Ch, 0, 55h, 0, 31h, 0, 22h, 0
	db	42h, 6, 1Dh, 6, 96h, 5, 8Ch, 5, 55h, 5, 46h, 5, 0D5h, 4, 0B0h
	db	4, 92h, 4, 6Dh, 4, 4Eh, 4, 45h, 4, 37h, 4, 24h, 4, 18h, 4, 0Ch
	db	4, 3, 4, 40h, 0Ah, 0F9h, 9, 0CCh, 9, 0C1h, 9, 9Fh, 9, 94h, 9, 72h
	db	9, 67h, 9, 2Eh, 9, 0F5h, 8, 0EBh, 8, 99h, 0Fh, 84h, 0Fh, 7Bh, 0Fh
	db	6Ah, 0Fh, 48h, 0Fh, 2Fh, 0Fh, 2, 0Fh, 0F0h, 0Eh, 0E0h, 0Eh, 0BCh
	db	0Eh, 7Ch, 0Eh, 5Ch, 0Eh, 52h, 0Eh, 32h, 0Eh, 1Eh, 0Eh, 0F5h, 0Dh
	db	0C8h, 0Dh, 0AFh, 0Dh, 8Eh, 0Dh, 66h, 0Dh, 39h, 0Dh, 20h, 0Dh, 0EBh
	db	0Ch, 0DEh, 0Ch, 0CFh, 0Ch, 0B6h, 0Ch, 0A4h, 0Ch, 63h, 11h, 1, 11h
	db	0E6h, 10h, 0DDh, 10h, 0D5h, 10h, 0AFh, 10h, 0, 0, 0, 0, 0, 0, 0
G4A16F	ends

O110	segment para public 'CODE'
	assume	cs:O110
O110	ends
	end