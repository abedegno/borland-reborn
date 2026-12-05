	.286p
	locals

O057	segment byte public 'CODE'
	assume	cs:O057
O057	ends

; the relocation table of overlay O057: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G1D533	segment byte public 'CODE'
	dw	03C3h, 03A7h, 0395h, 038Fh, 0355h, 0335h, 032Bh, 030Bh	;@1D533
	dw	02E5h, 005Dh, 0523h, 051Dh, 04B9h, 0495h, 0476h, 0428h
G1D533	ends

O058	segment para public 'CODE'
	assume	cs:O058
O058	ends
	end