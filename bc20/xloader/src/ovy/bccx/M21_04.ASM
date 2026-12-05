	.286p
	locals

O108	segment byte public 'CODE'
	assume	cs:O108
O108	ends

; the relocation table of overlay O108: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G48EF2	segment byte public 'CODE'
	dw	02CFh, 0281h, 025Ch, 022Ah, 020Ch, 01E6h, 01CCh, 01C1h	;@48EF2
	dw	019Ah, 0188h, 0156h, 0136h, 0110h, 00E2h, 0090h, 0023h
G48EF2	ends

O109	segment para public 'CODE'
	assume	cs:O109
O109	ends
	end