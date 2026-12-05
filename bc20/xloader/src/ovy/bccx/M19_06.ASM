	.286p
	locals

O098	segment byte public 'CODE'
	assume	cs:O098
O098	ends

; the relocation table of overlay O098: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G3E789	segment byte public 'CODE'
	dw	03E2h, 03D1h, 03B7h, 0330h, 0259h, 0238h, 0227h, 01FBh	;@3E789
	dw	01D3h, 01C0h, 0180h, 0179h, 015Eh, 0157h, 0135h, 012Eh
	dw	011Bh, 0114h, 00F5h, 00DAh, 00D3h, 009Eh, 0097h, 0039h
	dw	0017h
G3E789	ends
	end
