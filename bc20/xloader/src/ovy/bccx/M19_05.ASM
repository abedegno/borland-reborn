	.286p
	locals

O097	segment byte public 'CODE'
	assume	cs:O097
O097	ends

; the relocation table of overlay O097: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G3E0E0	segment byte public 'CODE'
	dw	039Fh, 034Bh, 0323h, 02C7h, 02BBh, 02AAh, 025Fh, 020Eh	;@3E0E0
	dw	00E8h, 0048h, 0712h, 06FFh, 05AEh, 059Ch, 0BD9h, 0BC3h
	dw	0BB9h, 0BAFh, 0FE1h, 0FC9h, 0FC2h, 0FB3h, 0FACh, 0F87h
	dw	0F7Eh, 0EEFh, 0EDBh, 0ECBh, 0EA2h, 0D6Eh, 0CB2h, 0C90h
	dw	0C50h, 1142h, 1136h, 1129h, 10FCh, 108Bh, 107Eh, 1074h
	dw	1031h, 0FFFh
G3E0E0	ends

O098	segment para public 'CODE'
	assume	cs:O098
O098	ends
	end