	.286p
	locals

O077	segment byte public 'CODE'
	assume	cs:O077
O077	ends

; the relocation table of overlay O077: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G3338B	segment byte public 'CODE'
	dw	03EFh, 03E9h, 03E0h, 0390h, 0379h, 035Ch, 034Fh, 0345h	;@3338B
	dw	033Ch, 0332h, 0328h, 031Ah, 02F8h, 02EBh, 02CBh, 0269h
	dw	0255h, 024Fh, 0240h, 0235h, 022Fh, 021Eh, 020Bh, 01F6h
	dw	0197h, 0182h, 0151h, 013Bh, 0133h, 0121h, 0107h, 00FDh
	dw	00F5h, 00E3h, 00AFh, 0074h, 006Eh, 0062h, 004Fh, 0039h
	dw	0028h, 07DFh, 0797h, 0782h, 0771h, 0757h, 071Dh, 06C2h
	dw	06BCh, 06ADh, 0697h, 0683h, 0670h, 065Eh, 064Eh, 063Dh
	dw	0629h, 0615h, 05E1h, 05C6h, 05B1h, 05A7h, 0597h, 0568h
	dw	055Fh, 0555h, 0535h, 052Dh, 0507h, 0501h, 04E7h, 04DAh
	dw	04B7h, 047Bh, 046Ah, 0417h, 0403h, 0BF7h, 0BE8h, 0BD8h
	dw	0BD2h, 0BC4h, 0BB6h, 0BADh, 0B9Eh, 0B6Ah, 0B56h, 0B4Ah
	dw	0B17h, 0AF9h, 0ADBh, 0ACCh, 0AC6h, 0AAFh, 0AA4h, 0A9Eh
	dw	0A72h, 0A49h, 0A25h, 0A1Fh, 0A04h, 09F5h, 09B1h, 099Ch
	dw	0992h, 0982h, 0957h, 0928h, 0922h, 0917h, 0900h, 08DCh
	dw	08C5h, 08B5h, 0872h, 0849h, 0837h, 082Fh, 0829h, 081Ah
	dw	0FF1h, 0FE6h, 0FCBh, 0F98h, 0F54h, 0F11h, 0F03h, 0EF1h
	dw	0EC0h, 0E8Ah, 0E74h, 0E6Ah, 0E58h, 0E3Dh, 0E16h, 0E0Ch
	dw	0DEBh, 0D71h, 0D58h, 0D00h, 0CDAh, 0CBEh, 0CB4h, 0CAAh
	dw	0CA0h, 0C6Fh, 0C4Fh, 13FDh, 13F3h, 13DAh, 13BCh, 13A4h
	dw	133Bh, 1333h, 1329h, 1322h, 1307h, 1301h, 12EAh, 12E4h
	dw	12D3h, 1291h, 1286h, 127Ah, 1261h, 1233h, 11BBh, 11ACh
	dw	1199h, 116Eh, 1153h, 114Dh, 1116h, 10F0h, 10ABh, 108Eh
	dw	1079h, 1053h, 1012h, 100Dh, 17D6h, 1792h, 1783h, 1774h
	dw	176Eh, 174Ah, 1744h, 1718h, 16D0h, 1694h, 1689h, 1658h
	dw	1652h, 1646h, 1631h, 162Bh, 1624h, 160Fh, 15DEh, 15D2h
	dw	15C9h, 15BBh, 15A2h, 1593h, 158Dh, 1587h, 1576h, 1570h
	dw	1559h, 154Ah, 1544h, 153Eh, 1534h, 1527h, 1521h, 1517h
	dw	1504h, 14F5h, 14EFh, 14E9h, 14DFh, 14D2h, 14CCh, 14C2h
	dw	14AFh, 14A9h, 14A3h, 1499h, 148Ch, 1486h, 147Ch, 1469h
	dw	145Eh, 143Ah, 1413h, 140Dh, 1BCDh, 1BC7h, 1B72h, 1B46h
	dw	1B40h, 1ADAh, 1AA7h, 1A9Bh, 1A90h, 1A8Ah, 1A7Fh, 1A79h
	dw	1A70h, 1A6Ah, 1A57h, 1A51h, 1A47h, 1A38h, 1A2Ah, 1A0Bh
	dw	19D1h, 19B4h, 19AAh, 1988h, 1972h, 1967h, 1961h, 195Bh
	dw	194Eh, 1946h, 1935h, 1911h, 1909h, 18EBh, 18B2h, 189Dh
	dw	187Ah, 1851h, 181Dh, 180Dh, 1DB1h, 1D87h, 1D76h, 1D66h
	dw	1D60h, 1D59h, 1D08h, 1CFDh, 1CF7h, 1CF1h, 1CDCh, 1CC5h
	dw	1CB9h, 1CADh, 1CA4h, 1C93h, 1C78h, 1C72h, 1C67h, 1C5Bh
	dw	1C12h
G3338B	ends

O078	segment para public 'CODE'
	assume	cs:O078
O078	ends
	end