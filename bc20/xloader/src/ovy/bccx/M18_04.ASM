	.286p
	locals

O088	segment byte public 'CODE'
	assume	cs:O088
O088	ends

; the relocation table of overlay O088: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G36D80	segment byte public 'CODE'
	dw	03F9h, 03C1h, 03B6h, 0354h, 034Eh, 0348h, 033Eh, 0336h	;@36D80
	dw	032Fh, 0323h, 02F8h, 02CDh, 0283h, 0279h, 026Ah, 01D3h
	dw	01CDh, 01C7h, 01BDh, 01ABh, 0197h, 0186h, 0175h, 0164h
	dw	00F9h, 00EEh, 009Bh, 0026h, 0616h, 05F5h, 05B7h, 05A5h
	dw	0577h, 0569h, 0507h, 04FDh, 04F3h, 04CFh, 04B6h, 0481h
	dw	0453h, 0439h, 0432h, 0423h, 0414h, 040Ah
G36D80	ends

O089	segment para public 'CODE'
	assume	cs:O089
O089	ends
	end