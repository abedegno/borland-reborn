	.286p
	locals

O062	segment byte public 'CODE'
	assume	cs:O062
O062	ends

; the relocation table of overlay O062: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G21B36	segment byte public 'CODE'
	dw	025Ch, 020Ah, 01A6h, 012Dh, 0100h, 00D6h, 00BBh, 008Ah	;@21B36
	dw	004Ch, 002Ch, 0026h, 07E2h, 07BDh, 07ADh, 079Bh, 078Ch
	dw	072Dh, 0658h, 063Eh, 061Eh, 05FBh, 05D3h, 05B8h, 0596h
	dw	055Eh, 0538h, 04E1h, 0488h, 0472h, 0B9Bh, 0B7Bh, 0B65h
	dw	0B5Dh, 0AD3h, 0ABAh, 0A8Eh, 0A7Fh, 0A07h, 0970h, 095Dh
	dw	094Bh, 0930h, 08D0h, 08ABh, 0887h, 0833h, 0816h, 0C9Bh
	dw	0C4Ah, 0C30h
G21B36	ends

O063	segment para public 'CODE'
	assume	cs:O063
O063	ends
	end