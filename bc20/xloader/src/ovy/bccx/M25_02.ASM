	.286p
	locals

O131	segment byte public 'CODE'
	assume	cs:O131
O131	ends

; the relocation table of overlay O131: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G5CA1B	segment byte public 'CODE'
	dw	03D7h, 03C1h, 037Bh, 0370h, 0360h, 02E4h, 02D9h, 02C9h	;@5CA1B
	dw	0027h, 0014h, 07E0h, 07D5h, 0767h, 075Ch, 06D0h, 06BDh
	dw	068Dh, 0682h, 0672h, 052Ah, 0517h, 0451h, 043Eh, 0BF9h
	dw	0B37h, 09D5h, 0888h, 087Dh, 085Dh, 0852h, 0833h, 0828h
	dw	0D5Eh, 0D53h, 0CE0h, 0C96h, 0C56h
G5CA1B	ends

O132	segment para public 'CODE'
	assume	cs:O132
O132	ends
	end