	.286p
	locals

O157	segment byte public 'CODE'
	assume	cs:O157
O157	ends

; the relocation table of overlay O157: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G6CE69	segment byte public 'CODE'
	dw	03C0h, 02C8h, 0288h, 0202h, 00CEh, 00A6h, 0086h, 0053h	;@6CE69
	dw	06DDh, 06A7h, 061Bh, 0604h, 0580h, 0562h, 051Fh, 04C4h
	dw	0B5Bh, 0F13h, 0EBEh, 0E1Eh, 0CF5h, 0CE0h, 1156h, 107Fh
	dw	1574h, 146Dh
G6CE69	ends
	end
