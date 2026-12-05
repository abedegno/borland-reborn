	.286p
	locals

O087	segment byte public 'CODE'
	assume	cs:O087
O087	ends

; the relocation table of overlay O087: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G3670A	segment byte public 'CODE'
	dw	03B2h, 03A1h, 039Ch, 0397h, 037Eh, 0361h, 030Fh, 02F2h	;@3670A
	dw	02D5h, 02B8h, 029Bh, 027Eh, 0261h, 0258h, 0227h, 0201h
	dw	01E2h, 01CAh, 01AFh, 018Eh, 0184h, 017Ah, 014Dh, 0148h
	dw	013Ah, 0127h, 0116h, 0100h, 00F9h, 00E9h, 00E4h, 00C6h
	dw	00C1h, 00B8h, 00AFh, 0072h, 0063h, 0055h, 0031h, 002Bh
	dw	0016h, 0401h
G3670A	ends

O088	segment para public 'CODE'
	assume	cs:O088
O088	ends
	end