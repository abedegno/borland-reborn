	.286p
	locals

O080	segment byte public 'CODE'
	assume	cs:O080
O080	ends

; the relocation table of overlay O080: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G33BD2	segment byte public 'CODE'
	dw	0127h, 00F1h, 00DDh, 00D7h, 00BFh, 00B8h, 00AAh, 007Fh	;@33BD2
	dw	0066h, 005Dh, 0053h, 0039h, 0027h, 0015h
G33BD2	ends

O081	segment para public 'CODE'
	assume	cs:O081
O081	ends
	end