	.286p
	locals

O173	segment byte public 'CODE'
	assume	cs:O173
O173	ends

G76AAB	segment byte public 'CODE'
	db	0F6h, 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@76AAB
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G76AAB	ends

O175	segment para public 'CODE'
	assume	cs:O175
O175	ends
	end