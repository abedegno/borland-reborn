	.286p
	locals

O151	segment byte public 'CODE'
	assume	cs:O151
O151	ends

G68554	segment byte public 'CODE'
	db	17h, 1, 12h, 1, 0Dh, 1, 8, 1, 3, 1, 0F8h, 0, 0F3h, 0, 0EEh, 0	;@68554
	db	0E5h, 0, 0D2h, 0, 81h, 0, 7Ch, 0, 70h, 0, 6Bh, 0, 5Fh, 0, 56h
	db	0, 51h, 0, 49h, 0, 41h, 0, 35h, 0, 30h, 0, 1Fh, 0, 1Ah, 0, 15h
	db	0, 48h, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G68554	ends
	end
