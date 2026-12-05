	.286p
	locals

O106	segment byte public 'CODE'
	assume	cs:O106
O106	ends

G47DCA	segment byte public 'CODE'
	db	0Ah, 0, 27h, 0, 42h, 0, 5Fh, 0, 7Ch, 0, 99h, 0, 0B6h, 0, 14h, 1	;@47DCA
	db	60h, 1, 9Dh, 1, 0B1h, 1, 5Eh, 2, 81h, 2, 0C2h, 2, 0EBh, 2, 0F9h
	db	2, 2Fh, 3, 76h, 3, 91h, 3, 0B4h, 3, 0C9h, 3, 17h, 4, 32h, 4, 8Fh
	db	4, 0B0h, 4, 0D1h, 4, 0ECh, 4, 2Bh, 5, 46h, 5, 90h, 5, 0DCh, 5
	db	0F7h, 5, 45h, 6, 6Ch, 6, 0ABh, 6, 0C6h, 6, 1, 7, 4Dh, 7, 68h, 7
	db	0A3h, 7, 0F2h, 7, 22h, 8, 3Fh, 8, 6Ch, 8, 89h, 8, 0ACh, 8, 0C9h
	db	8, 0DEh, 8, 0FBh, 8, 0Ah, 9, 2Ah, 9, 36h, 9, 4Eh, 9, 72h, 9, 8Dh
	db	9, 0CBh, 9, 0D4h, 9, 0E2h, 9, 0EAh, 9, 0FCh, 9, 65h, 0Ah, 77h
	db	0Ah, 0C2h, 0Ah, 0D4h, 0Ah, 0E0h, 0Ah, 1, 0Bh, 33h, 0Bh, 58h, 0Bh
	db	8Eh, 0Bh, 0ADh, 0Bh, 0E0h, 0Bh, 0EAh, 0Bh, 28h, 0Ch, 31h, 0Ch
	db	58h, 0Ch, 0B4h, 0Ch, 0CAh, 0Ch, 0D5h, 0Ch, 7, 0Dh, 28h, 0Dh, 45h
	db	0Dh, 5Eh, 0Dh, 77h, 0Dh, 90h, 0Dh, 0C7h, 0Dh, 22h, 0Eh, 45h, 0Eh
	db	60h, 0Eh, 71h, 0Eh, 0B9h, 0Eh, 0DAh, 0Eh, 0EAh, 0Eh, 14h, 0Fh
	db	20h, 0Fh, 31h, 0Fh, 58h, 0Fh, 7Dh, 0Fh, 0B8h, 0Fh, 0BFh, 0Fh, 0D0h
	db	0Fh, 0E0h, 0Fh, 0Bh, 10h, 17h, 10h, 1Eh, 10h, 32h, 10h, 3Fh, 10h
	db	56h, 10h, 66h, 10h, 76h, 10h, 0C5h, 10h, 0CCh, 10h, 0E1h, 10h
	db	0F8h, 10h, 1Ah, 11h, 9Ch, 11h, 0E3h, 11h, 0E8h, 11h, 42h, 12h
	db	0A5h, 12h, 0F2h, 12h, 64h, 13h, 0A9h, 13h, 0B5h, 13h, 0CDh, 13h
	db	0D4h, 13h, 0E2h, 13h, 0FEh, 13h, 8, 14h, 31h, 14h, 63h, 14h, 0D4h
	db	14h, 0DBh, 14h, 0ECh, 14h, 5, 15h, 13h, 15h, 31h, 15h, 6Fh, 15h
	db	7Fh, 15h, 93h, 15h, 0ADh, 15h, 0B9h, 15h, 0C9h, 15h, 0DEh, 15h
	db	10h, 16h, 1Eh, 16h, 4Eh, 16h, 5Ch, 16h, 0A3h, 16h, 0B1h, 16h, 0F5h
	db	16h, 1, 17h, 26h, 17h, 34h, 17h, 43h, 17h, 77h, 17h, 86h, 17h
	db	94h, 17h, 0BFh, 17h, 0CDh, 17h, 0Ch, 18h, 56h, 18h, 65h, 18h, 82h
	db	18h, 0A6h, 18h, 0D6h, 18h, 0FAh, 18h, 0Dh, 19h, 3Dh, 19h, 70h
	db	19h, 8Eh, 1Ah, 9Fh, 1Ah, 0B2h, 1Ah, 0CFh, 1Ah, 0E1h, 1Ah, 0Ch
	db	1Bh, 3Bh, 1Bh, 51h, 1Ch, 97h, 1Ch, 9, 1Dh, 62h, 1Dh, 0D3h, 1Dh
	db	25h, 1Eh, 50h, 1Eh, 66h, 1Eh, 9Dh, 1Eh, 0EDh, 1Eh, 3, 1Fh, 48h
	db	1Fh, 0B7h, 1Fh, 61h, 20h, 88h, 20h, 0BEh, 20h, 2, '!%"', 90h, 22h
	db	0CCh, 22h, 0ECh, 23h, 10h, 24h, 27h, '$3$:$K$', 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0
G47DCA	ends

O107	segment para public 'CODE'
	assume	cs:O107
O107	ends
	end