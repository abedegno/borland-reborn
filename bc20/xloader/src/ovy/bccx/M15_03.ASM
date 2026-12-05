	.286p
	locals

O069	segment byte public 'CODE'
	assume	cs:O069
O069	ends

G294C0	segment byte public 'CODE'
	db	0F6h, 3, 0EAh, 3, 0B1h, 3, 0A9h, 3, 65h, 3, 49h, 3, 43h, 3, 26h	;@294C0
	db	3, 0CEh, 2, 0B2h, 2, 3Ch, 2, 37h, 2, 32h, 2, 22h, 2, 19h, 2, 2
	db	2, 0F3h, 1, 0E7h, 1, 0E1h, 1, 0CFh, 1, 0BEh, 1, 0A6h, 1, 9Dh, 1
	db	32h, 1, 22h, 1, 1Ch, 1, 0Dh, 1, 0D8h, 0, 0C7h, 0, 0C1h, 0, 0B2h
	db	0, 67h, 0, 61h, 0, 16h, 0, 78h, 7, 55h, 7, 9Eh, 5, 83h, 5, 0DAh
	db	4, 0CCh, 4, 0B9h, 4, 1Fh, 4, 4, 4, 0F0h, 0Bh, 0DBh, 0Bh, 2Fh, 0Bh
	db	0Fh, 0Bh, 9, 0Bh, 0E8h, 0Ah, 0C7h, 0Ah, 81h, 0Ah, 3Bh, 0Ah, 11h
	db	0Ah, 9Dh, 9, 3, 9, 49h, 8, 0D2h, 0Fh, 83h, 0Fh, 65h, 0Fh, 43h
	db	0Fh, 1Bh, 0Fh, 15h, 0Fh, 0Eh, 0Fh, 0D7h, 0Eh, 8Eh, 0Eh, 88h, 0Eh
	db	7Fh, 0Eh, 71h, 0Eh, 63h, 0Eh, 5Dh, 0Eh, 4Dh, 0Eh, 19h, 0Eh, 0Fh
	db	0Eh, 2, 0Eh, 0F9h, 0Dh, 0EDh, 0Dh, 78h, 0Dh, 6Eh, 0Dh, 61h, 0Dh
	db	58h, 0Dh, 4Fh, 0Dh, 49h, 0Dh, 0Eh, 0Dh, 8, 0Dh, 0A0h, 0Ch, 9Ah
	db	0Ch, 4Ch, 0Ch, 27h, 0Ch, 0, 0Ch, 0B6h, 10h, 9Bh, 10h, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0
G294C0	ends

O070	segment para public 'CODE'
	assume	cs:O070
O070	ends
	end