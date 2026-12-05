	.286p
	locals

O145	segment byte public 'CODE'
	assume	cs:O145
O145	ends

; the relocation table of overlay O145: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G64CB3	segment byte public 'CODE'
	dw	0373h, 02A7h, 027Ch, 0225h, 0212h, 00FFh, 00ECh, 00C5h	;@64CB3
	dw	00A3h, 0048h, 0027h, 06C5h, 06C0h, 065Eh, 061Dh, 05B9h
	dw	0581h, 0522h, 04C8h, 0439h
	db	21 dup (0)		; zeros up to the next overlay
G64CB3	ends

O146	segment para public 'CODE'
	assume	cs:O146
O146	ends
	end