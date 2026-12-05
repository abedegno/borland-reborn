	.286p
	locals

O135	segment byte public 'CODE'
	assume	cs:O135
O135	ends

; the relocation table of overlay O135: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G60200	segment byte public 'CODE'
	db	16 dup (0)		; zeros up to the next overlay
G60200	ends
	end
