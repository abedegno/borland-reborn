	.286p
	locals

O175	segment byte public 'CODE'
	assume	cs:O175
O175	ends

G76D3F	segment byte public 'CODE'
	db	0Fh, 2, 0DAh, 1, 4Dh, 1, 3Eh, 1, 12h, 1, 3, 1, 0C1h, 0, 9Dh, 0	;@76D3F
	db	77h, 0, 14h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G76D3F	ends

O176	segment para public 'CODE'
	assume	cs:O176
O176	ends
	end