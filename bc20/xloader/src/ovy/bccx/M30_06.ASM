	.286p
	locals

O171	segment byte public 'CODE'
	assume	cs:O171
O171	ends

; the relocation table of overlay O171: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G75C18	segment byte public 'CODE'
	dw	013Bh, 0108h	;@75C18
	db	20 dup (0)		; zeros up to the next overlay
G75C18	ends
	end
