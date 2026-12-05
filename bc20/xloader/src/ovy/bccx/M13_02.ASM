	.286p
	locals

O056	segment byte public 'CODE'
	assume	cs:O056
O056	ends

; the relocation table of overlay O056: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G1CEC9	segment byte public 'CODE'
	dw	02E8h, 0274h, 0231h, 01B6h, 014Ch, 013Bh, 0106h, 00FBh	;@1CEC9
	dw	00BAh, 07D1h, 07BFh, 079Eh, 0739h, 06C1h, 067Dh, 066Ah
	dw	0653h, 0619h, 0599h, 056Ah, 052Ah, 04CBh, 04BEh, 0485h
	dw	042Dh, 041Eh, 0BEAh, 0B2Ch, 0AD8h, 0A8Fh, 0A82h, 0A34h
	dw	0A26h, 09F8h, 09C5h, 09A1h, 099Bh, 091Fh, 0915h, 08E6h
	dw	08DAh, 08B6h, 0888h, 0876h, 0FEBh, 0FB7h, 0FABh, 0F91h
	dw	0F6Dh, 0F61h, 0F50h, 0F45h, 0F10h, 0ED3h, 0EC1h, 0EA1h
	dw	0E94h, 0E7Fh, 0E45h, 0E34h, 0DFAh, 0DDBh, 0DD4h, 0D92h
	dw	0D86h, 0D33h, 0CFEh, 0CD8h, 0CCEh, 0CC1h, 0CBAh, 0C85h
	dw	0C75h, 0C39h, 13E7h, 13DBh, 13A4h, 135Bh, 134Eh, 130Ah
	dw	12DDh, 12CAh, 12C0h, 129Ch, 1293h, 1289h, 126Fh, 1264h
	dw	1242h, 1235h, 121Fh, 120Ch, 11E8h, 11D6h, 11ADh, 1187h
	dw	1178h, 1159h, 1152h, 1109h, 10E4h, 10D4h, 10CEh, 10ADh
	dw	10A0h, 108Bh, 105Eh, 1045h, 103Bh, 102Eh, 17ECh, 17E4h
	dw	17C5h, 17B9h, 1797h, 177Bh, 1776h, 175Bh, 1740h, 1722h
	dw	16E3h, 16C4h, 16A6h, 1694h, 1687h, 164Fh, 161Ch, 15B6h
	dw	158Dh, 1588h, 1574h, 1540h, 1529h, 14E6h, 1498h, 1480h
	dw	146Eh, 1456h, 1447h, 1404h, 18A5h, 18A0h, 188Ah, 1881h
	dw	1877h, 1859h, 1832h, 1823h, 1817h
G1CEC9	ends

O057	segment para public 'CODE'
	assume	cs:O057
O057	ends
	end