	.286p
	locals

O153	segment byte public 'CODE'
	assume	cs:O153
O153	ends

G69F1B	segment byte public 'CODE'
	db	0FEh, 3, 0EDh, 3, 0C9h, 3, 0B7h, 3, 0ADh, 3, 0A7h, 3, 80h, 3, 2	;@69F1B
	db	3, 0F8h, 2, 0F0h, 2, 0E8h, 2, 0DFh, 2, 0C0h, 2, 35h, 1, 45h, 0
	db	7Eh, 7, 64h, 7, 57h, 7, 4Ch, 7, 44h, 7, 3Ch, 7, 30h, 7, 1Dh, 7
	db	3, 7, 0B3h, 6, 60h, 6, 0BBh, 5, 26h, 5, 0Bh, 5, 1, 5, 0F4h, 4
	db	0E4h, 4, 0DAh, 4, 0CAh, 4, 0C2h, 4, 0B9h, 4, 0A0h, 4, 96h, 4, 8Dh
	db	4, 83h, 4, 76h, 4, 6Bh, 4, 58h, 4, 45h, 4, 34h, 4, 2Ch, 4, 0E3h
	db	0Bh, 0A9h, 0Bh, 3Dh, 0Bh, 0Ch, 0Bh, 0FEh, 0Ah, 0F0h, 0Ah, 0E2h
	db	0Ah, 0D4h, 0Ah, 0C6h, 0Ah, 0B8h, 0Ah, 0AAh, 0Ah, 9Ch, 0Ah, 8Eh
	db	0Ah, 80h, 0Ah, 72h, 0Ah, 64h, 0Ah, 31h, 0Ah, 1Ch, 0Ah, 0A2h, 9
	db	2Fh, 9, 4, 9, 0DAh, 0Ch, 8Eh, 0Ch, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G69F1B	ends

O154	segment para public 'CODE'
	assume	cs:O154
O154	ends
	end