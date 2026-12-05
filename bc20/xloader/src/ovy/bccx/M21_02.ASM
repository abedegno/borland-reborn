	.286p
	locals

O106	segment byte public 'CODE'
	assume	cs:O106
O106	ends

; the relocation table of overlay O106: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G47DCA	segment byte public 'CODE'
	dw	000Ah, 0027h, 0042h, 005Fh, 007Ch, 0099h, 00B6h, 0114h	;@47DCA
	dw	0160h, 019Dh, 01B1h, 025Eh, 0281h, 02C2h, 02EBh, 02F9h
	dw	032Fh, 0376h, 0391h, 03B4h, 03C9h, 0417h, 0432h, 048Fh
	dw	04B0h, 04D1h, 04ECh, 052Bh, 0546h, 0590h, 05DCh, 05F7h
	dw	0645h, 066Ch, 06ABh, 06C6h, 0701h, 074Dh, 0768h, 07A3h
	dw	07F2h, 0822h, 083Fh, 086Ch, 0889h, 08ACh, 08C9h, 08DEh
	dw	08FBh, 090Ah, 092Ah, 0936h, 094Eh, 0972h, 098Dh, 09CBh
	dw	09D4h, 09E2h, 09EAh, 09FCh, 0A65h, 0A77h, 0AC2h, 0AD4h
	dw	0AE0h, 0B01h, 0B33h, 0B58h, 0B8Eh, 0BADh, 0BE0h, 0BEAh
	dw	0C28h, 0C31h, 0C58h, 0CB4h, 0CCAh, 0CD5h, 0D07h, 0D28h
	dw	0D45h, 0D5Eh, 0D77h, 0D90h, 0DC7h, 0E22h, 0E45h, 0E60h
	dw	0E71h, 0EB9h, 0EDAh, 0EEAh, 0F14h, 0F20h, 0F31h, 0F58h
	dw	0F7Dh, 0FB8h, 0FBFh, 0FD0h, 0FE0h, 100Bh, 1017h, 101Eh
	dw	1032h, 103Fh, 1056h, 1066h, 1076h, 10C5h, 10CCh, 10E1h
	dw	10F8h, 111Ah, 119Ch, 11E3h, 11E8h, 1242h, 12A5h, 12F2h
	dw	1364h, 13A9h, 13B5h, 13CDh, 13D4h, 13E2h, 13FEh, 1408h
	dw	1431h, 1463h, 14D4h, 14DBh, 14ECh, 1505h, 1513h, 1531h
	dw	156Fh, 157Fh, 1593h, 15ADh, 15B9h, 15C9h, 15DEh, 1610h
	dw	161Eh, 164Eh, 165Ch, 16A3h, 16B1h, 16F5h, 1701h, 1726h
	dw	1734h, 1743h, 1777h, 1786h, 1794h, 17BFh, 17CDh, 180Ch
	dw	1856h, 1865h, 1882h, 18A6h, 18D6h, 18FAh, 190Dh, 193Dh
	dw	1970h, 1A8Eh, 1A9Fh, 1AB2h, 1ACFh, 1AE1h, 1B0Ch, 1B3Bh
	dw	1C51h, 1C97h, 1D09h, 1D62h, 1DD3h, 1E25h, 1E50h, 1E66h
	dw	1E9Dh, 1EEDh, 1F03h, 1F48h, 1FB7h, 2061h, 2088h, 20BEh
	dw	2102h, 2225h, 2290h, 22CCh, 23ECh, 2410h, 2427h, 2433h
	dw	243Ah, 244Bh
	db	34 dup (0)		; zeros up to the next overlay
G47DCA	ends

O107	segment para public 'CODE'
	assume	cs:O107
O107	ends
	end