	.286p
	locals

O168	segment byte public 'CODE'
	assume	cs:O168
O168	ends

; the relocation table of overlay O168: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G74907	segment byte public 'CODE'
	dw	03F5h, 03E1h, 03A3h, 022Ah, 021Ah, 01D1h, 01CAh, 01C0h	;@74907
	dw	014Bh, 0133h, 005Bh, 04EBh, 0425h, 0411h
G74907	ends

O169	segment para public 'CODE'
	assume	cs:O169
O169	ends
	end