	.286p
	locals

O119	segment byte public 'CODE'
	assume	cs:O119
O119	ends

; the relocation table of overlay O119: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G4E28F	segment byte public 'CODE'
	dw	03FBh, 03C1h, 02BEh, 0274h, 026Ch, 0266h, 025Bh, 0248h	;@4E28F
	dw	023Dh, 021Bh, 01FCh, 01EDh, 0192h, 0185h, 016Ah, 013Eh
	dw	0137h, 012Dh, 011Bh, 0110h, 00E7h, 00DCh, 0087h, 0074h
	dw	005Bh, 0042h, 07EDh, 07DBh, 076Fh, 0755h, 0743h, 0715h
	dw	06DAh, 0611h, 0604h, 05EFh, 05E8h, 05D3h, 0573h, 056Ch
	dw	0564h, 053Ch, 050Eh, 04F4h, 043Ah, 0BEDh, 0B9Dh, 0B96h
	dw	0B8Eh, 0B6Fh, 0B34h, 0A3Eh, 0A31h, 0995h, 0988h, 0940h
	dw	0933h, 08CEh, 0893h, 0880h, 0873h, 0860h, 0E27h, 0E12h
	dw	0DEAh, 0DDBh, 0DC6h, 0D6Fh, 0D20h, 0CB0h, 0C3Ch, 0C00h
G4E28F	ends

O120	segment para public 'CODE'
	assume	cs:O120
O120	ends
	end