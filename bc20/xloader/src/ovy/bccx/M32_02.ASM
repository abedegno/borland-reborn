	.286p
	locals

O180	segment byte public 'CODE'
	assume	cs:O180
O180	ends

; the relocation table of overlay O180: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G793AE	segment byte public 'CODE'
	dw	03DBh, 03CBh, 03B9h, 03B3h, 0398h, 0354h, 0339h, 032Fh	;@793AE
	dw	0315h, 0304h, 02E4h, 02D5h, 02CBh, 02A2h, 028Ch, 0283h
	dw	0256h, 0243h, 022Eh, 020Dh, 01AFh, 018Fh, 0170h, 0121h
	dw	0117h, 00F5h, 00EBh, 00E2h, 00D1h, 00B6h, 00ACh, 0080h
	dw	0076h, 0063h, 0041h, 0016h, 0637h, 05F5h, 05D1h, 05C7h
	dw	05B4h, 0598h, 058Eh, 0567h, 054Eh, 0540h, 052Eh, 051Ch
	dw	050Ah, 0501h, 04F4h, 04D8h, 04C3h, 04BEh, 049Dh, 048Bh
	dw	0478h, 0466h, 0456h, 0444h, 043Eh, 0423h
	db	22 dup (0)		; zeros up to the next overlay
G793AE	ends

O181	segment para public 'CODE'
	assume	cs:O181
O181	ends
	end