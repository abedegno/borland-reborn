	.286p
	locals

O180	segment byte public 'CODE'
	assume	cs:O180
O180	ends

G793AE	segment byte public 'CODE'
	db	0DBh, 3, 0CBh, 3, 0B9h, 3, 0B3h, 3, 98h, 3, 54h, 3, 39h, 3, 2Fh	;@793AE
	db	3, 15h, 3, 4, 3, 0E4h, 2, 0D5h, 2, 0CBh, 2, 0A2h, 2, 8Ch, 2, 83h
	db	2, 56h, 2, 43h, 2, 2Eh, 2, 0Dh, 2, 0AFh, 1, 8Fh, 1, 70h, 1, 21h
	db	1, 17h, 1, 0F5h, 0, 0EBh, 0, 0E2h, 0, 0D1h, 0, 0B6h, 0, 0ACh, 0
	db	80h, 0, 76h, 0, 63h, 0, 41h, 0, 16h, 0, 37h, 6, 0F5h, 5, 0D1h
	db	5, 0C7h, 5, 0B4h, 5, 98h, 5, 8Eh, 5, 67h, 5, 4Eh, 5, 40h, 5, 2Eh
	db	5, 1Ch, 5, 0Ah, 5, 1, 5, 0F4h, 4, 0D8h, 4, 0C3h, 4, 0BEh, 4, 9Dh
	db	4, 8Bh, 4, 78h, 4, 66h, 4, 56h, 4, 44h, 4, 3Eh, 4, 23h, 4, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G793AE	ends

O181	segment para public 'CODE'
	assume	cs:O181
O181	ends
	end