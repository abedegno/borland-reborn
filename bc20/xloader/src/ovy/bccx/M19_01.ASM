	.286p
	locals

O091	segment byte public 'CODE'
	assume	cs:O091
O091	ends

; the relocation table of overlay O091: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G3A5C1	segment byte public 'CODE'
	dw	037Eh, 02A2h, 01E2h, 0143h, 0129h, 00F0h, 0084h, 0071h	;@3A5C1
	dw	07A5h, 0786h, 06EBh, 06C1h, 06B3h, 068Eh, 0662h, 0646h
	dw	05F0h, 05D9h, 0564h, 053Dh, 0534h, 046Fh, 0BE7h, 0BD4h
	dw	0A84h, 0A48h, 0A1Bh, 0942h, 0917h, 0D49h, 0CB0h, 0C44h
	dw	13B0h, 13A1h, 1389h, 1767h, 1730h, 1706h, 16E1h, 1638h
	dw	15DFh, 152Bh
G3A5C1	ends

O092	segment para public 'CODE'
	assume	cs:O092
O092	ends
	end