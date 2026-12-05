	.286p
	locals

O165	segment byte public 'CODE'
	assume	cs:O165
O165	ends

; the relocation table of overlay O165: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G728DD	segment byte public 'CODE'
	dw	03C6h, 0395h, 038Dh, 0375h, 0363h, 035Ch, 0232h, 015Bh	;@728DD
	dw	0108h, 00B6h, 00ADh, 006Fh, 004Ch, 0045h, 0028h, 001Fh
	dw	075Ch, 0614h, 05CEh, 05A1h, 057Fh, 052Eh, 051Bh, 050Ch
	dw	04A5h, 0BFBh, 0BB3h, 0B9Dh, 0B68h, 0B59h, 0B3Ah, 0B15h
	dw	0ACAh, 0AB6h, 0A96h, 0A7Bh, 0A59h, 0A2Bh, 09A6h, 092Eh
	dw	08E5h, 08DEh, 083Ah, 080Ch, 0FE1h, 0FB7h, 0FAEh, 0F7Dh
	dw	0F6Eh, 0F5Bh, 0F4Fh, 0F3Bh, 0F33h, 0F1Ah, 0F13h, 0ED4h
	dw	0EC6h, 0EA0h, 0E7Bh, 0E6Ch, 0E5Ah, 0E40h, 0E37h, 0E25h
	dw	0E16h, 0E08h, 0DC7h, 0DB1h, 0D99h, 0D7Fh, 0D43h, 0D19h
	dw	0CF0h, 0CDAh, 0CC6h, 0C82h, 0C7Bh, 0C51h, 0C3Eh, 0C0Eh
	dw	13F6h, 13C5h, 13B2h, 137Bh, 1334h, 12FDh, 12EFh, 12D9h
	dw	11FEh, 11F9h, 11C1h, 11B3h, 113Fh, 1113h, 1104h, 10F5h
	dw	10DCh, 10C2h, 10B9h, 10B4h, 10A1h, 1061h, 1053h, 17E8h
	dw	17D4h, 17A7h, 163Ah, 162Dh, 1620h, 1613h, 1606h, 15ACh
	dw	159Dh, 158Eh, 156Ah, 1555h, 1525h, 14EEh, 14B0h, 14A1h
	dw	1492h, 145Ch, 1427h, 1BE0h, 1BC3h, 1BB2h, 1B87h, 1B7Ch
	dw	1B2Bh, 1B1Dh, 1B14h, 1B09h, 1AF9h, 1AE4h, 1ACDh, 1ABAh
	dw	1AA2h, 1A99h, 1A46h, 1A1Dh, 19FBh, 19E0h, 19C5h, 19A9h
	dw	1982h, 196Ah, 194Fh, 1947h, 1924h, 1907h, 18FFh, 18CAh
	dw	18ABh, 1891h, 187Dh, 1853h, 1817h, 1803h, 1E26h, 1DAEh
	dw	1D93h, 1D76h, 1D5Bh, 1D3Eh, 1CE0h, 1CD6h, 1CC5h, 1CBEh
	dw	1CA7h, 1C94h, 1C58h, 1C30h
G728DD	ends
	end
