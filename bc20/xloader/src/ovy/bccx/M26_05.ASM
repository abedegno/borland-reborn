	.286p
	locals

O142	segment byte public 'CODE'
	assume	cs:O142
O142	ends

; the relocation table of overlay O142: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G63734	segment byte public 'CODE'
	dw	0374h, 0294h, 0289h, 0274h, 0261h, 0257h, 0240h, 022Eh	;@63734
	dw	0210h, 0208h, 0200h, 01F6h, 01ECh, 01E3h, 01D7h, 01C5h
	dw	01B0h, 01A7h, 0196h, 018Dh, 0170h, 0158h, 0150h, 0148h
	dw	0130h, 00D3h, 00BEh, 006Dh, 0018h, 079Dh, 0485h, 0475h
	dw	0A9Fh, 092Ch
	db	24 dup (0)		; zeros up to the next overlay
G63734	ends

O144	segment para public 'CODE'
	assume	cs:O144
O144	ends
	end