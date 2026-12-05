	.286p
	locals

O113	segment byte public 'CODE'
	assume	cs:O113
O113	ends

G4B21C	segment byte public 'CODE'
	db	14h dup (0)	;@4B21C
G4B21C	ends

O114	segment para public 'CODE'
	assume	cs:O114
O114	ends
	end