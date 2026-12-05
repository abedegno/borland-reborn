	.286p
	locals

O133	segment byte public 'CODE'
	assume	cs:O133
O133	ends

; the relocation table of overlay O133: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G5F3B9	segment byte public 'CODE'
	dw	039Ch, 034Ch, 02C7h, 025Ch, 023Eh, 01F7h, 0189h, 0117h	;@5F3B9
	dw	00A8h, 0038h, 0653h, 0647h, 062Fh, 0617h, 0606h, 05EEh
	dw	05DFh, 0552h, 0545h, 0534h, 0523h, 0514h, 04FCh, 0F79h
	dw	0D62h, 0D4Ch
	db	19 dup (0)		; zeros up to the next overlay
G5F3B9	ends

O134	segment para public 'CODE'
	assume	cs:O134
O134	ends
	end