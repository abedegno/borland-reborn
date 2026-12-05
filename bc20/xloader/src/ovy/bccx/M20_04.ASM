	.286p
	locals

O102	segment byte public 'CODE'
	assume	cs:O102
O102	ends

G42F06	segment byte public 'CODE'
	db	0F4h, 0, 0BAh, 0, 9Fh, 0, 8Ah, 0, 74h, 0, 5Fh, 0, 18h, 0, 0Eh	;@42F06
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G42F06	ends

O103	segment para public 'CODE'
	assume	cs:O103
O103	ends
	end