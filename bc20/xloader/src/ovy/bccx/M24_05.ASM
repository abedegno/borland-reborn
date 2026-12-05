	.286p
	locals

O129	segment byte public 'CODE'
	assume	cs:O129
O129	ends

; the relocation table of overlay O129: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G5A1DB	segment byte public 'CODE'
	dw	003Eh, 002Ah, 001Dh, 000Ah	;@5A1DB
G5A1DB	ends
	end
