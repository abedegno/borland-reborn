	.286p
	locals

O133	segment byte public 'CODE'
	assume	cs:O133
O133	ends

G5F3B9	segment byte public 'CODE'
	db	9Ch, 3, 4Ch, 3, 0C7h, 2, 5Ch, 2, 3Eh, 2, 0F7h, 1, 89h, 1, 17h	;@5F3B9
	db	1, 0A8h, 0, 38h, 0, 53h, 6, 47h, 6, 2Fh, 6, 17h, 6, 6, 6, 0EEh
	db	5, 0DFh, 5, 52h, 5, 45h, 5, 34h, 5, 23h, 5, 14h, 5, 0FCh, 4, 79h
	db	0Fh, 62h, 0Dh, 4Ch, 0Dh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0
G5F3B9	ends

O134	segment para public 'CODE'
	assume	cs:O134
O134	ends
	end