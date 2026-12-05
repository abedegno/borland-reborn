	.286p
	locals

O083	segment byte public 'CODE'
	assume	cs:O083
O083	ends

G34C79	segment byte public 'CODE'
	db	98h, 3, 82h, 3, 6Bh, 3, 49h, 3, 39h, 3, 0Ah, 3, 0DFh, 2, 0D3h	;@34C79
	db	2, 0C5h, 2, 58h, 2, 4Fh, 2, 45h, 2, 27h, 2, 15h, 2, 0Ch, 2, 2
	db	2, 0EBh, 1, 0C8h, 1, 0A6h, 1, 6Ah, 1, 0Ch, 1, 4, 1, 0EBh, 0, 0D6h
	db	0, 0C4h, 0, 9Bh, 0, 86h, 0, 79h, 0, 42h, 0, 7Fh, 7, 1Ah, 7, 0E2h
	db	6, 30h, 6, 0D8h, 5, 68h, 5, 57h, 5, 0D5h, 4, 0C9h, 4, 0BEh, 4
	db	0ADh, 4, 0A6h, 4, 9Fh, 4, 7Bh, 4, 26h, 4, 14h, 4, 9, 4, 1, 4, 2Bh
	db	9, 23h, 9, 1Eh, 9, 19h, 9, 0Ah, 9, 29h, 8, 1Eh, 8, 16h, 8, 0, 0
	db	0, 0, 0, 0, 0, 0, 0
G34C79	ends

O084	segment para public 'CODE'
	assume	cs:O084
O084	ends
	end