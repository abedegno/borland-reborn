	.286p
	locals

O147	segment byte public 'CODE'
	assume	cs:O147
O147	ends

G65F31	segment byte public 'CODE'
	db	0B4h, 1, 0A4h, 1, 60h, 1, 50h, 1, 1Fh, 1, 0FBh, 0, 0EBh, 0, 26h	;@65F31
	db	0, 16h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G65F31	ends

O148	segment para public 'CODE'
	assume	cs:O148
O148	ends
	end