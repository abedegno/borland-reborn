	.286p
	locals

O176	segment byte public 'CODE'
	assume	cs:O176
O176	ends

; the relocation table of overlay O176: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G76E63	segment byte public 'CODE'
G76E63	ends

O177	segment para public 'CODE'
	assume	cs:O177
O177	ends
	end