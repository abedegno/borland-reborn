	.286p
	locals

O076	segment byte public 'CODE'
	assume	cs:O076
O076	ends

; the relocation table of overlay O076: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G31527	segment byte public 'CODE'
	dw	03FEh, 03F3h, 0396h, 036Eh, 033Ah, 0311h, 02C6h, 0233h	;@31527
	dw	022Ah, 01DAh, 01CEh, 01C8h, 01A2h, 019Ah, 018Bh, 0163h
	dw	0155h, 0143h, 00D7h, 00CAh, 0090h, 0087h, 0069h, 07F2h
	dw	07E9h, 07DAh, 07C8h, 07C2h, 07ACh, 07A3h, 0770h, 0768h
	dw	0760h, 074Eh, 072Bh, 071Ch, 0701h, 06F2h, 06CDh, 06BEh
	dw	0692h, 0683h, 066Eh, 0639h, 061Eh, 05F6h, 05D8h, 05B5h
	dw	04F3h, 04A7h, 0437h, 0431h, 0427h, 0417h, 040Ch, 0997h
	dw	098Dh, 0982h, 0975h, 096Fh, 0965h, 0957h, 094Ah, 0944h
	dw	093Ah, 092Ch, 091Fh, 0919h, 090Fh, 0901h, 08FBh, 08DDh
	dw	089Ah, 0865h, 085Fh, 0843h, 0817h, 0811h
G31527	ends

O077	segment para public 'CODE'
	assume	cs:O077
O077	ends
	end