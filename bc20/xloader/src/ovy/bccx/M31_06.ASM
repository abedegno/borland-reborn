	.286p
	locals

O178	segment byte public 'CODE'
	assume	cs:O178
O178	ends

G77B5D	segment byte public 'CODE'
	db	9Ah, 3, 75h, 3, 5Ah, 3, 16h, 3, 0FBh, 2, 0E9h, 2, 0E0h, 2, 0B5h	;@77B5D
	db	2, 99h, 2, 8Fh, 2, 3Ch, 1, 27h, 1, 0Fh, 1, 0FAh, 0, 6Ch, 0, 12h
	db	0, 94h, 6, 82h, 6, 68h, 6, 5Fh, 6, 43h, 6, 34h, 6, 2Bh, 6, 0FBh
	db	5, 9Ch, 5, 94h, 5, 8Ch, 5, 74h, 5, 68h, 5, 50h, 5, 44h, 5, 32h
	db	5, 1Ah, 5, 0Dh, 5, 0F8h, 4, 0E9h, 4, 0D1h, 4, 0ACh, 4, 94h, 4
	db	8Ah, 4, 81h, 4, 63h, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0
G77B5D	ends
	end
