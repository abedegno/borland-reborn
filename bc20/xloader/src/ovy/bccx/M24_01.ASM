	.286p
	locals

O124	segment byte public 'CODE'
	assume	cs:O124
O124	ends

; the relocation table of overlay O124: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G53961	segment byte public 'CODE'
	dw	013Bh, 0109h, 00CAh, 0087h	;@53961
G53961	ends

MARK_53970	segment para public 'CODE'
	db	0			; an overlay of one byte: a mark (bcc's OPTIONS.C)	;@53970
MARK_53970	ends

O126	segment para public 'CODE'
	assume	cs:O126
O126	ends
	end