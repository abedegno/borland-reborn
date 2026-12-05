	.286p
	locals

O182	segment byte public 'CODE'
	assume	cs:O182
O182	ends

G79F30	segment byte public 'CODE'
	db	0B8h, 2, 0AFh, 2, 0A7h, 2, 94h, 2, 8Bh, 2, 83h, 2, 70h, 2, 67h	;@79F30
	db	2, 5Fh, 2, 4Ch, 2, 44h, 2, 31h, 2, 28h, 2, 20h, 2, 0D6h, 1, 0C9h
	db	1, 0C1h, 1, 8Ah, 1, 71h, 1, 4Dh, 1, 0, 0, 0, 0, 0, 0, 0, 0
G79F30	ends
	end
