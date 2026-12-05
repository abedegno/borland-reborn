	.286p
	locals

O149	segment byte public 'CODE'
	assume	cs:O149
O149	ends

; the relocation table of overlay O149: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G683E5	segment byte public 'CODE'
	dw	0018h	;@683E5
	db	25 dup (0)		; zeros up to the next overlay
G683E5	ends

O151	segment para public 'CODE'
	assume	cs:O151
O151	ends
	end