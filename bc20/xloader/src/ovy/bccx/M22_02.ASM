	.286p
	locals

O112	segment byte public 'CODE'
	assume	cs:O112
O112	ends

G4B10F	segment byte public 'CODE'
	db	17h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@4B10F
G4B10F	ends

O113	segment para public 'CODE'
	assume	cs:O113
O113	ends
	end