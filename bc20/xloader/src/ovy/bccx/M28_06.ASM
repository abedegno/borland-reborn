	.286p
	locals

O157	segment byte public 'CODE'
	assume	cs:O157
O157	ends

G6CE69	segment byte public 'CODE'
	db	0C0h, 3, 0C8h, 2, 88h, 2, 2, 2, 0CEh, 0, 0A6h, 0, 86h, 0, 53h	;@6CE69
	db	0, 0DDh, 6, 0A7h, 6, 1Bh, 6, 4, 6, 80h, 5, 62h, 5, 1Fh, 5, 0C4h
	db	4, 5Bh, 0Bh, 13h, 0Fh, 0BEh, 0Eh, 1Eh, 0Eh, 0F5h, 0Ch, 0E0h, 0Ch
	db	56h, 11h, 7Fh, 10h, 74h, 15h, 6Dh, 14h, 0, 0, 0
G6CE69	ends
	end
