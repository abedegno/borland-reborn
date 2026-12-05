	.286p
	locals

O060	segment byte public 'CODE'
	assume	cs:O060
O060	ends

; the relocation table of overlay O060: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G20194	segment byte public 'CODE'
	dw	035Ch, 0327h, 0312h, 028Dh, 0258h, 0225h, 01FFh, 01BAh	;@20194
	dw	01B4h, 01AEh, 0199h, 0193h, 018Dh, 015Ah, 0115h, 006Fh
	dw	0066h, 005Eh, 003Ch, 001Fh, 0019h, 07F5h, 07E5h, 07B2h
	dw	0798h, 0784h, 0754h, 0702h, 06D8h, 06AAh, 0699h, 0686h
	dw	067Ch, 066Ah, 064Ch, 0630h, 0616h, 05C4h, 05A9h, 058Eh
	dw	0574h, 053Fh, 050Fh, 0509h, 04BEh, 04B8h, 0490h, 0465h
	dw	0BD1h, 0BC7h, 0BB9h, 0B9Fh, 0B88h, 0B69h, 0B21h, 0B13h
	dw	0AFEh, 0A9Eh, 0A94h, 0A8Ch, 0A7Ch, 0A63h, 098Ah, 095Ch
	dw	0951h, 093Fh, 0929h, 091Eh, 0916h, 0900h, 08F8h, 08DDh
	dw	08ABh, 08A5h, 089Fh, 0874h, 086Eh, 0839h, 0828h, 0815h
	dw	080Bh, 0FF5h, 0FEDh, 0FE3h, 0FC9h, 0FB0h, 0F72h, 0F68h
	dw	0EFDh, 0EC5h, 0E93h, 0E56h, 0E43h, 0E1Ah, 0D3Dh, 0D0Fh
	dw	0CEEh, 0CC6h, 0CA4h, 0C70h, 0C5Ch, 0C3Ch, 0C1Ch, 13AFh
	dw	1380h, 1315h, 12F8h, 1285h, 126Ah, 1238h, 1227h, 1216h
	dw	11D8h, 11CEh, 11A0h, 1182h, 117Ch, 1156h, 1124h, 110Bh
	dw	1105h, 10D6h, 106Ch, 1028h, 1023h, 100Fh, 17F5h, 17DEh
	dw	17C8h, 1776h, 172Eh, 1728h, 1722h, 16F4h, 16EEh, 16E8h
	dw	16C9h, 1667h, 15E8h, 15CDh, 15A1h, 1577h, 1552h, 1536h
	dw	14B5h, 1472h, 1432h, 1409h, 1B01h, 1A9Dh, 1A97h, 1A41h
	dw	19F1h, 19E3h, 19C1h, 1930h, 18F8h, 18C9h, 1809h
G20194	ends
	end
