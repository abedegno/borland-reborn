	.286p
	locals

O169	segment byte public 'CODE'
	assume	cs:O169
O169	ends

; the relocation table of overlay O169: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G74DFC	segment byte public 'CODE'
	dw	03FEh, 03B9h, 03AFh, 03A4h, 039Bh, 0386h, 037Dh, 0376h	;@74DFC
	dw	0369h, 030Ah, 0300h, 02E8h, 02DEh, 02D5h, 02A3h, 028Bh
	dw	01FFh, 01F5h, 01E8h, 01BCh, 01ADh, 0173h, 013Dh, 012Fh
	dw	0122h, 00E2h, 0053h, 0033h, 0028h, 0010h, 04C3h, 04B8h
	dw	0489h, 0483h, 0455h, 0426h, 0419h, 0410h
G74DFC	ends

O170	segment para public 'CODE'
	assume	cs:O170
O170	ends
	end