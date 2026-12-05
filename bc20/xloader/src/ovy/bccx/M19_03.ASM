	.286p
	locals

O093	segment byte public 'CODE'
	assume	cs:O093
O093	ends

; the relocation table of overlay O093: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G3CC62	segment byte public 'CODE'
	dw	03E1h, 03D5h, 03D0h, 0399h, 0372h, 0360h, 034Ah, 0331h	;@3CC62
	dw	0304h, 029Ah, 0205h, 01AEh, 0199h, 0190h, 017Eh, 0107h
	dw	00F4h, 006Dh, 0043h, 002Fh, 0023h, 001Ah, 0750h, 073Dh
	dw	0737h, 072Ah, 0716h, 06DFh, 06D3h, 06A3h, 05E1h, 05D5h
	dw	05A4h, 051Eh, 0512h, 0507h, 04F8h, 04F2h, 04D3h, 04C4h
	dw	04A7h, 049Ah, 0493h, 0480h, 0477h, 0463h, 045Bh, 0429h
	dw	041Ah, 0BDEh, 0B9Ch, 0B84h, 0B7Bh, 0AEFh, 08B2h, 0890h
	dw	088Ah, 085Dh, 0851h, 0FF9h, 0FEAh, 0FB0h, 0F7Dh, 0F77h
	dw	0F3Ah, 0F26h, 0F20h, 0F03h, 0EF2h, 0EACh, 0E7Ch, 0E27h
	dw	0E1Eh, 0E12h, 0E0Ch, 0E06h, 0DFAh, 0DE8h, 0DD8h, 0D04h
	dw	0CDCh, 0C8Ch, 0C47h, 0C41h, 0C3Bh, 0C2Eh, 0C17h, 0C06h
	dw	0C00h, 13CAh, 13ABh, 1375h, 136Ah, 1329h, 1302h, 12FAh
	dw	12F0h, 12E6h, 12DAh, 12CEh, 12ACh, 1294h, 127Ch, 1228h
	dw	1210h, 1202h, 11C8h, 11B6h, 118Fh, 117Dh, 1163h, 115Ch
	dw	1149h, 1106h, 1100h, 10E6h, 10DCh, 10D6h, 10ABh, 1090h
	dw	1078h, 100Fh, 1606h, 15B4h, 159Dh, 158Bh, 151Eh, 1515h
	dw	150Ah, 142Ah
	db	26 dup (0)		; zeros up to the next overlay
G3CC62	ends

O096	segment para public 'CODE'
	assume	cs:O096
O096	ends
	end