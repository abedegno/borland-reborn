	.286p
	locals

O173	segment byte public 'CODE'
	assume	cs:O173
O173	ends

; the relocation table of overlay O173: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G76AAB	segment byte public 'CODE'
	dw	03F6h	;@76AAB
	db	35 dup (0)		; zeros up to the next overlay
G76AAB	ends

O175	segment para public 'CODE'
	assume	cs:O175
O175	ends
	end