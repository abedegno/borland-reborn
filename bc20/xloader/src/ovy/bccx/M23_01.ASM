	.286p
	locals

O117	segment byte public 'CODE'
	assume	cs:O117
O117	ends

; the relocation table of overlay O117: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G4D165	segment byte public 'CODE'
	dw	0283h, 0262h, 0238h, 0226h, 0209h, 01DBh, 01A0h, 016Eh	;@4D165
	dw	013Eh, 012Eh, 0110h, 0104h, 00E3h, 009Ch, 007Bh, 005Bh
	dw	003Fh, 0037h, 001Bh, 0013h, 0746h, 072Dh, 0720h, 05ACh
	dw	05A4h, 0593h, 058Bh, 056Fh, 055Ch, 0550h, 0546h, 04BDh
	dw	04B2h, 04A4h, 047Dh, 0996h, 0989h, 0968h, 0937h, 08F8h
	db	27 dup (0)		; zeros up to the next overlay
G4D165	ends

O118	segment para public 'CODE'
	assume	cs:O118
O118	ends
	end