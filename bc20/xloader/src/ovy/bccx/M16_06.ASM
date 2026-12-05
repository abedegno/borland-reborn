	.286p
	locals

O078	segment byte public 'CODE'
	assume	cs:O078
O078	ends

G3386E	segment byte public 'CODE'
	db	3Bh, 2, 2Eh, 2, 0E3h, 1, 0BDh, 1, 0B2h, 1, 7Ch, 1, 6Fh, 1, 47h	;@3386E
	db	1, 37h, 1, 2Ah, 1, 0F6h, 0, 0E5h, 0, 0D0h, 0, 0C8h, 0, 86h, 0
	db	79h, 0, 68h, 0
G3386E	ends
	end
