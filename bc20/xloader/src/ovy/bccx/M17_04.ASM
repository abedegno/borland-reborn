	.286p
	locals

O082	segment byte public 'CODE'
	assume	cs:O082
O082	ends

; the relocation table of overlay O082: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G342D3	segment byte public 'CODE'
	dw	036Ch, 0354h, 0336h, 032Dh, 030Eh, 029Eh, 028Ah, 027Ch	;@342D3
	dw	026Bh, 024Ah, 0238h, 01E7h, 01D5h, 01B0h, 01A1h, 0198h
	dw	018Fh, 0167h, 015Eh, 0151h, 013Ch, 0133h, 00F4h, 00C3h
	dw	00B0h, 00A2h
G342D3	ends

O083	segment para public 'CODE'
	assume	cs:O083
O083	ends
	end