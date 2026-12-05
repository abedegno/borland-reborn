	.286p
	locals

O136	segment byte public 'CODE'
	assume	cs:O136
O136	ends

; the relocation table of overlay O136: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G60D1B	segment byte public 'CODE'
	dw	02BDh, 027Fh, 0274h, 0223h, 01D3h, 01C0h, 0181h, 016Eh	;@60D1B
	dw	0131h, 011Eh, 00F0h, 00DDh, 00A0h, 008Dh, 007Dh, 0069h
	dw	0054h, 003Eh, 07C9h, 07A8h, 0790h, 0767h, 0737h, 050Ah
	dw	0978h, 096Dh, 0908h, 080Fh, 0805h
G60D1B	ends

O137	segment para public 'CODE'
	assume	cs:O137
O137	ends
	end