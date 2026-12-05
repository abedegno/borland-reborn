	.286p
	locals

O120	segment byte public 'CODE'
	assume	cs:O120
O120	ends

G50518	segment byte public 'CODE'
	db	0ECh, 3, 0D3h, 3, 0A9h, 3, 9Ch, 3, 5Dh, 3, 23h, 3, 17h, 3, 0FFh	;@50518
	db	2, 0DBh, 2, 0AFh, 2, 9Ah, 2, 8Bh, 2, 6Bh, 2, 66h, 2, 4Ah, 2, 3Bh
	db	2, 2Ch, 2, 0Eh, 2, 1, 2, 0FCh, 1, 0D9h, 1, 0D4h, 1, 0C6h, 1, 9Ah
	db	1, 85h, 1, 69h, 1, 51h, 1, 3Eh, 1, 31h, 1, 2Ch, 1, 0Ch, 1, 7, 1
	db	0F4h, 0, 0CAh, 0, 6Ah, 0, 5Bh, 0, 4Ch, 0, 35h, 0, 29h, 0, 1Dh
	db	0, 10h, 0, 0F7h, 7, 0F0h, 7, 0DEh, 7, 94h, 7, 8Bh, 7, 49h, 7, 37h
	db	7, 2Bh, 7, 1Ah, 7, 0F3h, 6, 0E9h, 6, 0BDh, 6, 98h, 6, 77h, 6, 68h
	db	6, 5Ch, 6, 49h, 6, 3Dh, 6, 11h, 6, 0F5h, 5, 0E5h, 5, 0D0h, 5, 97h
	db	5, 87h, 5, 0F4h, 4, 0EFh, 4, 0E4h, 4, 0BBh, 4, 87h, 4, 77h, 4
	db	60h, 4, 4Ch, 4, 3Ah, 4, 35h, 4, 0D5h, 0Bh, 0B8h, 0Bh, 96h, 0Bh
	db	5Eh, 0Bh, 34h, 0Bh, 0C6h, 9, 42h, 9, 35h, 9, 0C2h, 0Fh, 8Ch, 0Fh
	db	36h, 0Fh, 27h, 0Fh, 0Ch, 0Fh, 0F2h, 0Eh, 0E9h, 0Eh, 0C1h, 0Eh
	db	0BCh, 0Eh, 0B7h, 0Eh, 0B0h, 0Eh, 0A5h, 0Eh, 35h, 0Eh, 22h, 0Eh
	db	0Ah, 0Eh, 0FFh, 0Dh, 0DCh, 0Dh, 0B4h, 0Dh, 95h, 0Dh, 73h, 0Dh
	db	37h, 0Dh, 13h, 0Dh, 0E8h, 0Ch, 0CAh, 0Ch, 0BBh, 0Ch, 88h, 0Ch
	db	4Eh, 0Ch, 0Dh, 0Ch, 0F4h, 13h, 0E7h, 13h, 4Ch, 13h, 36h, 13h, 1Ah
	db	13h, 0Ch, 13h, 7, 13h, 0CFh, 12h, 66h, 12h, 0ACh, 11h, 0A5h, 11h
	db	9Dh, 11h, 8Bh, 11h, 4Ch, 11h, 2Ch, 11h, 0D2h, 10h, 99h, 10h, 74h
	db	10h, 56h, 10h, 47h, 10h, 14h, 10h, 0C0h, 17h, 94h, 17h, 8Fh, 17h
	db	84h, 17h, 5Ah, 17h, 4Dh, 17h, 23h, 17h, 0EDh, 16h, 0DCh, 16h, 7
	db	16h, 0CFh, 15h, 0BDh, 15h, 0B0h, 15h, 7Bh, 15h, 28h, 15h, 0F9h
	db	14h, 0DEh, 14h, 0D2h, 14h, 0A9h, 14h, 70h, 14h, 63h, 14h, 0F5h
	db	1Bh, 0D3h, 1Bh, 0C6h, 1Bh, 15h, 1Bh, 0F6h, 1Ah, 0EAh, 1Ah, 0D4h
	db	1Ah, 0CFh, 1Ah, 0BFh, 1Ah, 81h, 1Ah, 7Ch, 1Ah, 6Eh, 1Ah, 58h, 1Ah
	db	53h, 1Ah, 4Ch, 1Ah, 3Ch, 1Ah, 13h, 1Ah, 0E9h, 19h, 0D6h, 19h, 0C1h
	db	19h, 73h, 19h, 50h, 19h, 28h, 19h, 0D4h, 18h, 0C7h, 18h, 0BCh
	db	18h, 0AFh, 18h, 99h, 18h, 86h, 18h, 6Ch, 18h, 21h, 18h, 12h, 18h
	db	3Eh, 1Fh, 0Eh, 1Fh, 0E1h, 1Eh, 0D1h, 1Eh, 0BCh, 1Eh, 7Ah, 1Eh
	db	6Ah, 1Eh, 37h, 1Eh, 18h, 1Eh, 0Ch, 1Eh, 4, 1Eh, 0E0h, 1Dh, 0DBh
	db	1Dh, 0CBh, 1Dh, 0ABh, 1Dh, 9Eh, 1Dh, 46h, 1Dh, 21h, 1Dh, 12h, 1Dh
	db	0D1h, 1Ch, 0B4h, 1Ch, 95h, 1Ch, 76h, 1Ch, 6Ch, 1Ch, 66h, 1Ch, 3Eh
	db	1Ch, 39h, 1Ch, 29h, 1Ch, 11h, 1Ch, 8, 1Ch, 0B5h, 21h, 8Fh, 21h
	db	7Fh, '!]!@!$!', 0E6h, 20h, 90h, ' s H ', 1, 20h, 0, 0, 0, 0
G50518	ends

O121	segment para public 'CODE'
	assume	cs:O121
O121	ends
	end