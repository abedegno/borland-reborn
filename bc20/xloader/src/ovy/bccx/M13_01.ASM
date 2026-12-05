	.286p
	locals

O095	segment byte public 'CODE'

O095	ends

; the relocation table of overlay O095: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G1B60E	segment byte public 'CODE'
	db	18 dup (0)		; zeros up to the next overlay
G1B60E	ends

O056	segment para public 'CODE'
	assume	cs:O056
O056	ends
	end