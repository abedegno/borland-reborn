	.286p
	locals

O149	segment byte public 'CODE'
	assume	cs:O149
O149	ends

G683E5	segment byte public 'CODE'
	db	18h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@683E5
	db	0, 0, 0, 0, 0, 0
G683E5	ends

O151	segment para public 'CODE'
	assume	cs:O151
O151	ends
	end