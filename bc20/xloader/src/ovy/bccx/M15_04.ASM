	.286p
	locals

O070	segment byte public 'CODE'
	assume	cs:O070
O070	ends

G2A199	segment byte public 'CODE'
	db	86h, 3, 0DCh, 0, 0BBh, 0, 59h, 4, 50h, 9, 40h, 9, 0, 0, 0, 0, 0	;@2A199
	db	0, 0, 0, 0, 0, 0
G2A199	ends

O071	segment para public 'CODE'
	assume	cs:O071
O071	ends
	end