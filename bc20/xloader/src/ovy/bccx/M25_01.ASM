	.286p
	locals

O130	segment byte public 'CODE'
	assume	cs:O130
O130	ends

; the relocation table of overlay O130: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G5BB3A	segment byte public 'CODE'
	dw	02FAh, 0179h, 015Dh, 00E4h, 00C8h, 0733h, 0645h, 0616h	;@5BB3A
	dw	05D1h, 0BE0h, 0BBAh, 0BA9h, 0B98h, 0B87h, 0AECh, 0A90h
	dw	0A71h, 099Eh, 096Bh, 0937h, 0924h, 08F6h, 0E3Ah, 0E23h
	dw	0DFDh, 0DE6h, 0DCCh, 0DA7h, 0D8Dh, 0D73h, 0D4Eh, 0D34h
	dw	0D08h, 11AEh, 1773h, 16DBh, 161Fh, 183Ah
	db	26 dup (0)		; zeros up to the next overlay
G5BB3A	ends

O131	segment para public 'CODE'
	assume	cs:O131
O131	ends
	end