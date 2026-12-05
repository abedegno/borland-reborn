	.286p
	locals

O091	segment byte public 'CODE'
	assume	cs:O091
O091	ends

G3A5C1	segment byte public 'CODE'
	db	7Eh, 3, 0A2h, 2, 0E2h, 1, 43h, 1, 29h, 1, 0F0h, 0, 84h, 0, 71h	;@3A5C1
	db	0, 0A5h, 7, 86h, 7, 0EBh, 6, 0C1h, 6, 0B3h, 6, 8Eh, 6, 62h, 6
	db	46h, 6, 0F0h, 5, 0D9h, 5, 64h, 5, 3Dh, 5, 34h, 5, 6Fh, 4, 0E7h
	db	0Bh, 0D4h, 0Bh, 84h, 0Ah, 48h, 0Ah, 1Bh, 0Ah, 42h, 9, 17h, 9, 49h
	db	0Dh, 0B0h, 0Ch, 44h, 0Ch, 0B0h, 13h, 0A1h, 13h, 89h, 13h, 67h
	db	17h, 30h, 17h, 6, 17h, 0E1h, 16h, 38h, 16h, 0DFh, 15h, 2Bh, 15h
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G3A5C1	ends

O092	segment para public 'CODE'
	assume	cs:O092
O092	ends
	end