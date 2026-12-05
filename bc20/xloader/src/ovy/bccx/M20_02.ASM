	.286p
	locals

O100	segment byte public 'CODE'
	assume	cs:O100
O100	ends

; the relocation table of overlay O100: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G41C61	segment byte public 'CODE'
	dw	034Bh, 02EEh, 02A0h, 025Eh, 01EAh, 01A8h, 017Eh, 012Bh	;@41C61
	dw	00E8h, 00A5h, 0094h, 0077h, 004Ch
G41C61	ends

O101	segment para public 'CODE'
	assume	cs:O101
O101	ends
	end