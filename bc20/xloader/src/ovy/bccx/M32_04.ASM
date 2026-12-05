	.286p
	locals

O182	segment byte public 'CODE'
	assume	cs:O182
O182	ends

; the relocation table of overlay O182: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G79F30	segment byte public 'CODE'
	dw	02B8h, 02AFh, 02A7h, 0294h, 028Bh, 0283h, 0270h, 0267h	;@79F30
	dw	025Fh, 024Ch, 0244h, 0231h, 0228h, 0220h, 01D6h, 01C9h
	dw	01C1h, 018Ah, 0171h, 014Dh
	db	8 dup (0)		; the overlay block ends at a paragraph
G79F30	ends
	end
