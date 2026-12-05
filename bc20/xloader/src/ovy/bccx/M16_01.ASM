	.286p
	locals

O073	segment byte public 'CODE'
	assume	cs:O073
O073	ends

; the relocation table of overlay O073: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G2E974	segment byte public 'CODE'
	dw	0316h, 02EAh, 02D6h, 02BCh, 02A6h, 0295h, 0250h, 015Bh	;@2E974
	dw	011Fh, 0115h, 00D6h, 00B0h, 0089h, 0060h, 0049h, 002Bh
G2E974	ends

O074	segment para public 'CODE'
	assume	cs:O074
O074	ends
	end