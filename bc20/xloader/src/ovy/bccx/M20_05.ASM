	.286p
	locals

O103	segment byte public 'CODE'
	assume	cs:O103
O103	ends

; the relocation table of overlay O103: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G43FE7	segment byte public 'CODE'
	dw	02AFh, 0290h, 0287h, 026Ah, 0251h, 0243h, 0229h, 0214h	;@43FE7
	dw	01FCh, 01D0h, 01B3h, 01A6h, 0197h, 0191h, 018Dh, 0188h
	dw	0184h, 0160h, 015Ah, 0145h, 012Eh, 010Ah, 00EDh, 00E0h
	dw	00B0h, 0095h, 007Ch, 006Dh, 0061h, 004Bh, 0046h, 0036h
	dw	0020h, 07F0h, 0754h, 0731h, 06D2h, 06C9h, 0689h, 0671h
	dw	0635h, 061Dh, 05D8h, 05C1h, 05BAh, 0BFDh, 0BF2h, 0BDDh
	dw	0BD2h, 0BACh, 0BA0h, 0B94h, 0B68h, 0B17h, 0AF9h, 0A79h
	dw	08B7h, 087Fh, 0812h, 0801h, 0FEAh, 0FDDh, 0F80h, 0F5Bh
	dw	0EF3h, 0EDEh, 0E85h, 0E7Bh, 0E6Bh, 0E39h, 0E25h, 0E0Eh
	dw	0E05h, 0DBDh, 0C89h, 1056h, 104Fh
G43FE7	ends

O104	segment para public 'CODE'
	assume	cs:O104
O104	ends
	end