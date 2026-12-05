	.286p
	locals

O130	segment byte public 'CODE'
	assume	cs:O130
O130	ends

G5BB3A	segment byte public 'CODE'
	db	0FAh, 2, 79h, 1, 5Dh, 1, 0E4h, 0, 0C8h, 0, 33h, 7, 45h, 6, 16h	;@5BB3A
	db	6, 0D1h, 5, 0E0h, 0Bh, 0BAh, 0Bh, 0A9h, 0Bh, 98h, 0Bh, 87h, 0Bh
	db	0ECh, 0Ah, 90h, 0Ah, 71h, 0Ah, 9Eh, 9, 6Bh, 9, 37h, 9, 24h, 9
	db	0F6h, 8, 3Ah, 0Eh, 23h, 0Eh, 0FDh, 0Dh, 0E6h, 0Dh, 0CCh, 0Dh, 0A7h
	db	0Dh, 8Dh, 0Dh, 73h, 0Dh, 4Eh, 0Dh, 34h, 0Dh, 8, 0Dh, 0AEh, 11h
	db	73h, 17h, 0DBh, 16h, 1Fh, 16h, 3Ah, 18h, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G5BB3A	ends

O131	segment para public 'CODE'
	assume	cs:O131
O131	ends
	end