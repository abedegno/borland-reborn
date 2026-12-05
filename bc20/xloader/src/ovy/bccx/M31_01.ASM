	.286p
	locals

O172	segment byte public 'CODE'
	assume	cs:O172
O172	ends

G76430	segment byte public 'CODE'
	db	24h, 6, 8, 5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@76430
G76430	ends

O173	segment para public 'CODE'
	assume	cs:O173
O173	ends
	end