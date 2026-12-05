	.286p
	locals

O155	segment byte public 'CODE'
	assume	cs:O155
O155	ends

; the relocation table of overlay O155: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G6B2ED	segment byte public 'CODE'
	db	19 dup (0)		; zeros up to the next overlay
G6B2ED	ends

O156	segment para public 'CODE'
	assume	cs:O156
O156	ends
	end