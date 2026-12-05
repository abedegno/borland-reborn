	.286p
	locals

O160	segment byte public 'CODE'
	assume	cs:O160
O160	ends

; the relocation table of overlay O160: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G6ED69	segment byte public 'CODE'
	dw	00FFh, 007Ah, 0010h	;@6ED69
	db	17 dup (0)		; zeros up to the next overlay
G6ED69	ends

O161	segment para public 'CODE'
	assume	cs:O161
O161	ends
	end