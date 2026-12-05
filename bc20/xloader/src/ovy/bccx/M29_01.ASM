	.286p
	locals

O158	segment byte public 'CODE'
	assume	cs:O158
O158	ends

; the relocation table of overlay O158: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G6D8AA	segment byte public 'CODE'
	dw	03F1h, 03E7h, 03C1h, 039Ch, 0388h, 0363h, 0310h, 02F5h	;@6D8AA
	dw	02E1h, 02CDh, 02BBh, 02AAh, 0294h, 0275h, 0250h, 023Fh
	dw	0229h, 021Ah, 01F3h, 01C6h, 01B4h, 0192h, 0183h, 0167h
	dw	0158h, 013Ah, 0123h, 0114h, 010Bh, 00EDh, 00CAh, 009Dh
	dw	07EAh, 070Bh, 06EEh, 06A5h, 064Ah, 04DDh, 04BDh, 04AFh
	dw	049Fh, 0486h, 047Ch, 045Dh, 0447h, 0424h, 09F8h, 09EDh
	dw	09A7h, 0973h, 0965h, 0952h, 0945h, 092Fh
G6D8AA	ends

O159	segment para public 'CODE'
	assume	cs:O159
O159	ends
	end