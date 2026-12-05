	.286p
	locals

O129	segment byte public 'CODE'
	assume	cs:O129
O129	ends

G5A1DB	segment byte public 'CODE'
	db	3Eh, 0, 2Ah, 0, 1Dh, 0, 0Ah, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@5A1DB
	db	0, 0
G5A1DB	ends
	end
