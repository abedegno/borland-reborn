	.286p
	locals

O085	segment byte public 'CODE'
	assume	cs:O085
O085	ends

; the relocation table of overlay O085: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G35D97	segment byte public 'CODE'
	dw	03F4h, 03EEh, 03E4h, 03D8h, 03A7h, 039Fh, 0399h, 038Fh	;@35D97
	dw	037Ah, 036Dh, 0367h, 035Eh, 0355h, 0343h, 033Dh, 0336h
	dw	032Ch, 02DFh, 02BEh, 02B5h, 02ACh, 029Ch, 028Dh, 0285h
	dw	027Dh, 026Dh, 0264h, 0258h, 0252h, 0243h, 0232h, 021Ch
	dw	01FBh, 01F2h, 01E7h, 01E0h, 01D4h, 01C7h, 0163h, 0153h
	dw	0146h, 0123h, 0116h, 00FEh, 00F4h, 00E5h, 00CCh, 00C3h
	dw	00B9h, 00A9h, 00A0h, 0075h, 001Fh, 0017h, 000Fh, 07F1h
	dw	07E1h, 07DAh, 07CFh, 07C9h, 07B8h, 0779h, 0770h, 0763h
	dw	0749h, 0728h, 070Eh, 06EBh, 06CDh, 06C1h, 066Dh, 0665h
	dw	065Bh, 0648h, 063Fh, 062Fh, 0619h, 05FEh, 05F6h, 05EDh
	dw	05D4h, 05C5h, 05B6h, 059Bh, 0595h, 0541h, 0536h, 0529h
	dw	0517h, 0504h, 04CBh, 04C1h, 04A9h, 04A2h, 0496h, 046Ch
	dw	0453h, 0445h, 0439h, 0432h, 0428h, 0405h, 0854h, 0845h
	dw	0820h, 081Ah, 0814h, 0807h, 07FFh
G35D97	ends

O086	segment para public 'CODE'
	assume	cs:O086
O086	ends
	end