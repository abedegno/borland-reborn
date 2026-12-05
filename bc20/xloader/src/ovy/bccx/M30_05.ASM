	.286p
	locals

O170	segment byte public 'CODE'
	assume	cs:O170
O170	ends

; the relocation table of overlay O170: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G75366	segment byte public 'CODE'
	dw	03FEh, 03A8h, 0380h, 036Ch, 0348h, 033Bh, 032Eh, 0328h	;@75366
	dw	0308h, 02CFh, 02C4h, 029Ah, 0286h, 0272h, 0256h, 0239h
	dw	0232h, 0202h, 01B7h, 01ADh, 019Eh, 0154h, 005Eh, 0026h
	dw	0014h, 050Ch, 04EBh, 04C0h, 04B9h, 049Bh, 0489h, 047Bh
	dw	0445h, 043Bh, 0431h, 040Eh
G75366	ends

O171	segment para public 'CODE'
	assume	cs:O171
O171	ends
	end