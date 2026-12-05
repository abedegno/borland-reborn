	.286p
	locals

O097	segment byte public 'CODE'
	assume	cs:O097
O097	ends

G3E0E0	segment byte public 'CODE'
	db	9Fh, 3, 4Bh, 3, 23h, 3, 0C7h, 2, 0BBh, 2, 0AAh, 2, 5Fh, 2, 0Eh	;@3E0E0
	db	2, 0E8h, 0, 48h, 0, 12h, 7, 0FFh, 6, 0AEh, 5, 9Ch, 5, 0D9h, 0Bh
	db	0C3h, 0Bh, 0B9h, 0Bh, 0AFh, 0Bh, 0E1h, 0Fh, 0C9h, 0Fh, 0C2h, 0Fh
	db	0B3h, 0Fh, 0ACh, 0Fh, 87h, 0Fh, 7Eh, 0Fh, 0EFh, 0Eh, 0DBh, 0Eh
	db	0CBh, 0Eh, 0A2h, 0Eh, 6Eh, 0Dh, 0B2h, 0Ch, 90h, 0Ch, 50h, 0Ch
	db	42h, 11h, 36h, 11h, 29h, 11h, 0FCh, 10h, 8Bh, 10h, 7Eh, 10h, 74h
	db	10h, 31h, 10h, 0FFh, 0Fh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
G3E0E0	ends

O098	segment para public 'CODE'
	assume	cs:O098
O098	ends
	end