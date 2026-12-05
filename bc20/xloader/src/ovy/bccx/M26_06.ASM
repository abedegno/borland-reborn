	.286p
	locals

O144	segment byte public 'CODE'
	assume	cs:O144
O144	ends

G64539	segment byte public 'CODE'
	db	84h, 3, 21h, 2, 17h, 2, 0FFh, 0, 60h, 0, 9Dh, 5, 72h, 5, 68h, 5	;@64539
	db	1, 5, 0DAh, 4, 63h, 8, 55h, 8, 7Dh, 0Dh, 0E5h, 0Ch, 8Ch, 0Ch, 9
	db	0Ch, 0, 0, 0, 0, 0, 0, 0
G64539	ends
	end
