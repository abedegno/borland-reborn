	.286p
	locals

O181	segment byte public 'CODE'
	assume	cs:O181
O181	ends

G79C07	segment byte public 'CODE'
	db	0F8h, 3, 0F2h, 3, 0D5h, 3, 0CFh, 3, 0A3h, 3, 83h, 3, 5Fh, 3, 50h	;@79C07
	db	3, 47h, 3, 2Ah, 3, 12h, 3, 3, 3, 0FAh, 2, 0DDh, 2, 0C5h, 2, 0B0h
	db	2, 9Bh, 2, 85h, 2, 35h, 2, 1Ch, 2, 0D6h, 1, 98h, 1, 0C8h, 0, 0BBh
	db	7, 5Ah, 7, 8, 7, 0FFh, 6, 0EBh, 6, 0D1h, 6, 0B7h, 6, 86h, 6, 7Ah
	db	6, 61h, 6, 44h, 6, 28h, 6, 0F5h, 5, 0D9h, 5, 0C5h, 5, 9Eh, 5, 0C6h
	db	4, 0ADh, 4, 0A4h, 4, 82h, 4, 69h, 4, 54h, 4, 3Fh, 4, 2Ah, 4, 1Bh
	db	4, 0Bh, 4, 0, 0, 0, 0, 0, 0, 0
G79C07	ends

O182	segment para public 'CODE'
	assume	cs:O182
O182	ends
	end