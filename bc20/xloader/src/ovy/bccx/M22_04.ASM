	.286p
	locals

O114	segment byte public 'CODE'
	assume	cs:O114
O114	ends

; the relocation table of overlay O114: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G4B95B	segment byte public 'CODE'
	dw	03FEh, 03F3h, 03EAh, 03E4h, 03D7h, 03C9h, 038Eh, 0386h	;@4B95B
	dw	035Ah, 0343h, 0324h, 027Ah, 0270h, 0265h, 0225h, 0216h
	dw	01F6h, 01C1h, 01B3h, 01A6h, 019Ah, 0169h, 00F1h, 00E9h
	dw	0093h, 0073h, 0068h, 0050h, 0721h, 0716h, 06F2h, 06ECh
	dw	06D8h, 06D0h, 06C5h, 06ACh, 0664h, 0656h, 064Ah, 061Ch
	dw	0607h, 0465h, 045Bh, 0443h, 042Dh, 0424h, 0408h
G4B95B	ends

O115	segment para public 'CODE'
	assume	cs:O115
O115	ends
	end