	.286p
	locals

O140	segment byte public 'CODE'
	assume	cs:O140
O140	ends

G6263B	segment byte public 'CODE'
	db	0F5h, 1, 0E8h, 1, 0B9h, 1, 0A2h, 1, 87h, 1, 6Ah, 1, 4Fh, 1, 34h	;@6263B
	db	1, 19h, 1, 0FEh, 0, 0E3h, 0, 0C8h, 0, 0ADh, 0, 90h, 0, 73h, 0
	db	56h, 0, 39h, 0, 1Ch, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0
G6263B	ends

O142	segment para public 'CODE'
	assume	cs:O142
O142	ends
	end