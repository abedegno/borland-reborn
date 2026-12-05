	.286p
	locals

O146	segment byte public 'CODE'
	assume	cs:O146
O146	ends

G65C1E	segment byte public 'CODE'
	db	0FEh, 3, 0FBh, 2, 0F6h, 2, 46h, 2, 2Fh, 2, 0Ah, 2, 12h, 1, 0F4h	;@65C1E
	db	0, 6Fh, 0, 4Bh, 0, 23h, 0, 10h, 0, 56h, 7, 22h, 7, 0FDh, 6, 87h
	db	6, 72h, 6, 52h, 6, 0Ch, 6, 0AFh, 5, 31h, 5, 0Ch, 5, 75h, 4, 3Ch
	db	4, 1Eh, 4, 0B9h, 0Ah, 0Fh, 9, 0E4h, 8, 0DCh, 0Eh, 93h, 0Eh, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G65C1E	ends

O147	segment para public 'CODE'
	assume	cs:O147
O147	ends
	end