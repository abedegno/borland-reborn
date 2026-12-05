	.286p
	locals

O161	segment byte public 'CODE'
	assume	cs:O161
O161	ends

; the relocation table of overlay O161: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G6F773	segment byte public 'CODE'
	dw	03BFh, 02DBh, 02C0h, 02A3h, 0210h, 0070h, 002Bh, 059Dh	;@6F773
G6F773	ends

O162	segment para public 'CODE'
	assume	cs:O162
O162	ends
	end