	.286p
	locals

O116	segment byte public 'CODE'
	assume	cs:O116
O116	ends

G4C7A7	segment byte public 'CODE'
	db	0EEh, 3, 0D8h, 3, 75h, 1, 7, 1, 95h, 0, 25h, 0, 0, 0, 0, 0, 0	;@4C7A7
	db	0, 0, 0, 0, 0, 0, 0, 0
G4C7A7	ends
	end
