	.286p
	locals

O075	segment byte public 'CODE'
	assume	cs:O075
O075	ends

; the relocation table of overlay O075: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G30ABE	segment byte public 'CODE'
	dw	03F6h, 03CFh, 03C2h, 0383h, 0339h, 0318h, 030Ch, 0302h	;@30ABE
	dw	02EEh, 02DAh, 02D2h, 02C6h, 0287h, 0262h, 0259h, 0240h
	dw	0225h, 0217h, 0207h, 01F9h, 01D7h, 01CAh, 01A3h, 0196h
	dw	0157h, 0120h, 0114h, 010Ah, 0100h, 00D9h, 00D2h, 00BAh
	dw	007Ah, 006Bh, 005Fh, 004Ch, 0034h, 002Fh, 0027h, 001Bh
	dw	07C4h, 07BBh, 0790h, 076Dh, 0760h, 0750h, 0743h, 0730h
	dw	0723h, 0710h, 06FFh, 06D7h, 06CEh, 0677h, 066Ah, 0660h
	dw	0634h, 05DFh, 05D2h, 05B6h, 05B1h, 0582h, 0551h, 0538h
	dw	052Bh, 0513h, 04F7h, 04E4h, 04D9h, 04C2h, 04A1h, 049Ch
	dw	048Bh, 047Dh, 0462h, 0446h, 041Dh, 09B5h, 0982h, 0954h
	dw	0949h, 093Ah, 0931h, 091Ah, 090Ch, 08FCh, 08EEh, 08E0h
	dw	08CEh, 08B2h, 087Ch, 086Dh, 0865h, 0858h, 0819h
G30ABE	ends

O076	segment para public 'CODE'
	assume	cs:O076
O076	ends
	end