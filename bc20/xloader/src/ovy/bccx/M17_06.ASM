	.286p
	locals

O084	segment byte public 'CODE'
	assume	cs:O084
O084	ends

; the relocation table of overlay O084: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G354F4	segment byte public 'CODE'
	dw	03D9h, 02EDh, 0150h, 0047h, 0776h, 0693h, 0624h, 05C6h	;@354F4
	dw	05A3h, 050Bh, 040Eh
	db	22 dup (0)		; zeros up to the next overlay
G354F4	ends
	end
