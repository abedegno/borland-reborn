	.286p
	locals

O059	segment byte public 'CODE'
	assume	cs:O059
O059	ends

G1E5BD	segment byte public 'CODE'
	db	0CCh, 3, 0BAh, 3, 0Fh, 3, 0F7h, 2, 0B1h, 2, 9Ah, 2, 0FAh, 1, 0F0h	;@1E5BD
	db	1, 40h, 1, 3, 1, 0F4h, 0, 73h, 0, 5Fh, 0, 42h, 0, 0EFh, 7, 8Eh
	db	7, 7Ch, 7, 72h, 7, 6Ah, 7, 62h, 7, 59h, 7, 4Ch, 7, 38h, 7, 30h
	db	7, 27h, 7, 1Dh, 7, 13h, 7, 6, 7, 0F9h, 6, 0EFh, 6, 0D5h, 6, 0C0h
	db	6, 0B7h, 6, 0ABh, 6, 0A1h, 6, 98h, 6, 8Ch, 6, 7Fh, 6, 76h, 6, 69h
	db	6, 0Fh, 6, 5Dh, 5, 4Dh, 5, 0FEh, 4, 0B1h, 4, 8Dh, 4, 0A1h, 9, 0A8h
	db	8, 9Ah, 8, 8Fh, 8, 86h, 8, 6Eh, 8, 60h, 8, 47h, 8, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G1E5BD	ends

O060	segment para public 'CODE'
	assume	cs:O060
O060	ends
	end