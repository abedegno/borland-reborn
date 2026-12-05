	.286p
	locals

O103	segment byte public 'CODE'
	assume	cs:O103
O103	ends

G43FE7	segment byte public 'CODE'
	db	0AFh, 2, 90h, 2, 87h, 2, 6Ah, 2, 51h, 2, 43h, 2, 29h, 2, 14h, 2	;@43FE7
	db	0FCh, 1, 0D0h, 1, 0B3h, 1, 0A6h, 1, 97h, 1, 91h, 1, 8Dh, 1, 88h
	db	1, 84h, 1, 60h, 1, 5Ah, 1, 45h, 1, 2Eh, 1, 0Ah, 1, 0EDh, 0, 0E0h
	db	0, 0B0h, 0, 95h, 0, 7Ch, 0, 6Dh, 0, 61h, 0, 4Bh, 0, 46h, 0, 36h
	db	0, 20h, 0, 0F0h, 7, 54h, 7, 31h, 7, 0D2h, 6, 0C9h, 6, 89h, 6, 71h
	db	6, 35h, 6, 1Dh, 6, 0D8h, 5, 0C1h, 5, 0BAh, 5, 0FDh, 0Bh, 0F2h
	db	0Bh, 0DDh, 0Bh, 0D2h, 0Bh, 0ACh, 0Bh, 0A0h, 0Bh, 94h, 0Bh, 68h
	db	0Bh, 17h, 0Bh, 0F9h, 0Ah, 79h, 0Ah, 0B7h, 8, 7Fh, 8, 12h, 8, 1
	db	8, 0EAh, 0Fh, 0DDh, 0Fh, 80h, 0Fh, 5Bh, 0Fh, 0F3h, 0Eh, 0DEh, 0Eh
	db	85h, 0Eh, 7Bh, 0Eh, 6Bh, 0Eh, 39h, 0Eh, 25h, 0Eh, 0Eh, 0Eh, 5
	db	0Eh, 0BDh, 0Dh, 89h, 0Ch, 56h, 10h, 4Fh, 10h, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0
G43FE7	ends

O104	segment para public 'CODE'
	assume	cs:O104
O104	ends
	end