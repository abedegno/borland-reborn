	.286p
	locals

O140	segment byte public 'CODE'
	assume	cs:O140
O140	ends

; the relocation table of overlay O140: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G6263B	segment byte public 'CODE'
	dw	01F5h, 01E8h, 01B9h, 01A2h, 0187h, 016Ah, 014Fh, 0134h	;@6263B
	dw	0119h, 00FEh, 00E3h, 00C8h, 00ADh, 0090h, 0073h, 0056h
	dw	0039h, 001Ch
	db	17 dup (0)		; zeros up to the next overlay
G6263B	ends

O142	segment para public 'CODE'
	assume	cs:O142
O142	ends
	end