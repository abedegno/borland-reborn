	.286p
	locals

O060	segment byte public 'CODE'
	assume	cs:O060
O060	ends

G20194	segment byte public 'CODE'
	db	5Ch, 3, 27h, 3, 12h, 3, 8Dh, 2, 58h, 2, 25h, 2, 0FFh, 1, 0BAh	;@20194
	db	1, 0B4h, 1, 0AEh, 1, 99h, 1, 93h, 1, 8Dh, 1, 5Ah, 1, 15h, 1, 6Fh
	db	0, 66h, 0, 5Eh, 0, 3Ch, 0, 1Fh, 0, 19h, 0, 0F5h, 7, 0E5h, 7, 0B2h
	db	7, 98h, 7, 84h, 7, 54h, 7, 2, 7, 0D8h, 6, 0AAh, 6, 99h, 6, 86h
	db	6, 7Ch, 6, 6Ah, 6, 4Ch, 6, 30h, 6, 16h, 6, 0C4h, 5, 0A9h, 5, 8Eh
	db	5, 74h, 5, 3Fh, 5, 0Fh, 5, 9, 5, 0BEh, 4, 0B8h, 4, 90h, 4, 65h
	db	4, 0D1h, 0Bh, 0C7h, 0Bh, 0B9h, 0Bh, 9Fh, 0Bh, 88h, 0Bh, 69h, 0Bh
	db	21h, 0Bh, 13h, 0Bh, 0FEh, 0Ah, 9Eh, 0Ah, 94h, 0Ah, 8Ch, 0Ah, 7Ch
	db	0Ah, 63h, 0Ah, 8Ah, 9, 5Ch, 9, 51h, 9, 3Fh, 9, 29h, 9, 1Eh, 9
	db	16h, 9, 0, 9, 0F8h, 8, 0DDh, 8, 0ABh, 8, 0A5h, 8, 9Fh, 8, 74h
	db	8, 6Eh, 8, 39h, 8, 28h, 8, 15h, 8, 0Bh, 8, 0F5h, 0Fh, 0EDh, 0Fh
	db	0E3h, 0Fh, 0C9h, 0Fh, 0B0h, 0Fh, 72h, 0Fh, 68h, 0Fh, 0FDh, 0Eh
	db	0C5h, 0Eh, 93h, 0Eh, 56h, 0Eh, 43h, 0Eh, 1Ah, 0Eh, 3Dh, 0Dh, 0Fh
	db	0Dh, 0EEh, 0Ch, 0C6h, 0Ch, 0A4h, 0Ch, 70h, 0Ch, 5Ch, 0Ch, 3Ch
	db	0Ch, 1Ch, 0Ch, 0AFh, 13h, 80h, 13h, 15h, 13h, 0F8h, 12h, 85h, 12h
	db	6Ah, 12h, 38h, 12h, 27h, 12h, 16h, 12h, 0D8h, 11h, 0CEh, 11h, 0A0h
	db	11h, 82h, 11h, 7Ch, 11h, 56h, 11h, 24h, 11h, 0Bh, 11h, 5, 11h
	db	0D6h, 10h, 6Ch, 10h, 28h, 10h, 23h, 10h, 0Fh, 10h, 0F5h, 17h, 0DEh
	db	17h, 0C8h, 17h, 76h, 17h, 2Eh, 17h, 28h, 17h, 22h, 17h, 0F4h, 16h
	db	0EEh, 16h, 0E8h, 16h, 0C9h, 16h, 67h, 16h, 0E8h, 15h, 0CDh, 15h
	db	0A1h, 15h, 77h, 15h, 52h, 15h, 36h, 15h, 0B5h, 14h, 72h, 14h, 32h
	db	14h, 9, 14h, 1, 1Bh, 9Dh, 1Ah, 97h, 1Ah, 41h, 1Ah, 0F1h, 19h, 0E3h
	db	19h, 0C1h, 19h, 30h, 19h, 0F8h, 18h, 0C9h, 18h, 9, 18h, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G20194	ends
	end
