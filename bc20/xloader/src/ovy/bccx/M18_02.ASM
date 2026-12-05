	.286p
	locals

O086	segment byte public 'CODE'
	assume	cs:O086
O086	ends

; the relocation table of overlay O086: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G36293	segment byte public 'CODE'
	dw	03DEh, 03D9h, 03CFh, 03B8h, 03A9h, 0393h, 038Ah, 034Bh	;@36293
	dw	02FCh, 0230h, 022Bh, 021Fh, 0213h, 01FDh, 01EBh, 01AFh
	dw	019Ah, 0191h, 018Ch, 0180h, 0166h, 0149h, 0140h, 012Ch
	dw	0123h, 0119h, 00D4h, 00C8h, 00BCh, 0052h, 000Fh, 0407h
G36293	ends

O087	segment para public 'CODE'
	assume	cs:O087
O087	ends
	end