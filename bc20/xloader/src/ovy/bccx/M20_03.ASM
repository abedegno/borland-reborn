	.286p
	locals

O101	segment byte public 'CODE'
	assume	cs:O101
O101	ends

; the relocation table of overlay O101: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G42D97	segment byte public 'CODE'
	dw	0016h, 002Bh, 0052h, 0070h, 02CFh, 02E4h, 0307h, 031Ah	;@42D97
	dw	0342h, 0352h, 0467h, 0487h, 04D8h, 056Fh, 08E3h, 0974h
	dw	0A07h, 0B7Ch, 0B89h, 0BE3h, 0D21h, 0D34h, 0D5Fh, 0D72h
	dw	0DEDh, 0E49h, 0EF3h, 0F15h, 0F25h, 0F48h, 105Dh, 1087h
	dw	109Dh, 10FDh, 1110h
	db	19 dup (0)		; zeros up to the next overlay
G42D97	ends

O102	segment para public 'CODE'
	assume	cs:O102
O102	ends
	end