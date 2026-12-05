	.286p
	locals

O156	segment byte public 'CODE'
	assume	cs:O156
O156	ends

; the relocation table of overlay O156: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G6B834	segment byte public 'CODE'
	dw	03FDh, 0239h, 0011h, 052Fh, 0410h	;@6B834
G6B834	ends

O157	segment para public 'CODE'
	assume	cs:O157
O157	ends
	end