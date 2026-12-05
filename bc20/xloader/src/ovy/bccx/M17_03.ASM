	.286p
	locals

O081	segment byte public 'CODE'
	assume	cs:O081
O081	ends

G33F07	segment byte public 'CODE'
	db	58h, 2, 2Eh, 2, 2, 2, 17h, 1, 0FCh, 0, 0E2h, 0, 0ABh, 0, 0, 0	;@33F07
	db	0, 0, 0, 0, 0, 0, 0, 0, 0
G33F07	ends

O082	segment para public 'CODE'
	assume	cs:O082
O082	ends
	end