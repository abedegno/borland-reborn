	.286p
	locals

O145	segment byte public 'CODE'
	assume	cs:O145
O145	ends

G64CB3	segment byte public 'CODE'
	db	73h, 3, 0A7h, 2, 7Ch, 2, 25h, 2, 12h, 2, 0FFh, 0, 0ECh, 0, 0C5h	;@64CB3
	db	0, 0A3h, 0, 48h, 0, 27h, 0, 0C5h, 6, 0C0h, 6, 5Eh, 6, 1Dh, 6, 0B9h
	db	5, 81h, 5, 22h, 5, 0C8h, 4, 39h, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G64CB3	ends

O146	segment para public 'CODE'
	assume	cs:O146
O146	ends
	end