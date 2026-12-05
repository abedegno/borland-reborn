	.286p
	locals

O172	segment byte public 'CODE'
	assume	cs:O172
O172	ends

; the relocation table of overlay O172: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G76430	segment byte public 'CODE'
	dw	0624h, 0508h	;@76430
G76430	ends

O173	segment para public 'CODE'
	assume	cs:O173
O173	ends
	end