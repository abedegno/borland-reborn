	.286p
	locals

O181	segment byte public 'CODE'
	assume	cs:O181
O181	ends

; the relocation table of overlay O181: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G79C07	segment byte public 'CODE'
	dw	03F8h, 03F2h, 03D5h, 03CFh, 03A3h, 0383h, 035Fh, 0350h	;@79C07
	dw	0347h, 032Ah, 0312h, 0303h, 02FAh, 02DDh, 02C5h, 02B0h
	dw	029Bh, 0285h, 0235h, 021Ch, 01D6h, 0198h, 00C8h, 07BBh
	dw	075Ah, 0708h, 06FFh, 06EBh, 06D1h, 06B7h, 0686h, 067Ah
	dw	0661h, 0644h, 0628h, 05F5h, 05D9h, 05C5h, 059Eh, 04C6h
	dw	04ADh, 04A4h, 0482h, 0469h, 0454h, 043Fh, 042Ah, 041Bh
	dw	040Bh
G79C07	ends

O182	segment para public 'CODE'
	assume	cs:O182
O182	ends
	end