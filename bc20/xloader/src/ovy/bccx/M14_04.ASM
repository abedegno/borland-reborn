	.286p
	locals

O064	segment byte public 'CODE'
	assume	cs:O064
O064	ends

; the relocation table of overlay O064: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G25350	segment byte public 'CODE'
	dw	03FEh, 03E8h, 03E1h, 03D1h, 03C3h, 03BCh, 03B6h, 03AAh	;@25350
	dw	03A2h, 039Ah, 0394h, 0388h, 037Dh, 0356h, 034Fh, 0341h
	dw	0336h, 0326h, 0320h, 0317h, 030Bh, 02F9h, 02E7h, 02C4h
	dw	02ACh, 029Eh, 0295h, 0257h, 022Bh, 0216h, 0202h, 01EAh
	dw	01C8h, 01A2h, 0197h, 0188h, 0169h, 0144h, 0139h, 0116h
	dw	010Ah, 00F9h, 00F4h, 00E3h, 0093h, 0068h, 0052h, 0042h
	dw	003Ch, 07FCh, 07E1h, 07CEh, 07AEh, 07A6h, 0787h, 076Ch
	dw	0743h, 072Bh, 06F1h, 06E5h, 06D8h, 06B4h, 066Ah, 0654h
	dw	0636h, 05BEh, 05B1h, 0546h, 0525h, 04E3h, 04BFh, 047Dh
	dw	0472h, 0469h, 044Ah, 043Eh, 0438h, 0425h, 040Eh, 0BE9h
	dw	0BE0h, 0BCEh, 0BC5h, 0BAEh, 0BA2h, 0B8Bh, 0B76h, 0B56h
	dw	0B3Fh, 0B3Ah, 0B2Ah, 0B21h, 0B05h, 0AEFh, 0AE2h, 0ACBh
	dw	0AC6h, 0AB6h, 0AADh, 0A7Ah, 0A62h, 0A5Dh, 0A4Dh, 0A44h
	dw	0A0Dh, 0A08h, 09EAh, 09CFh, 0988h, 0983h, 0945h, 0940h
	dw	090Dh, 0900h, 08E9h, 08E4h, 0804h, 0FF2h, 0FE4h, 0FAFh
	dw	0F59h, 0F4Ch, 0F47h, 0EF7h, 0ED9h, 0EC7h, 0E6Eh, 0E39h
	dw	0E2Ch, 0DECh, 0DABh, 0DA6h, 0D96h, 0D8Bh, 0D72h, 0D57h
	dw	0D52h, 0CD7h, 0C43h, 0C2Dh, 0C11h, 13F5h, 13E9h, 13DFh
	dw	13ABh, 1395h, 1389h, 1384h, 137Fh, 136Fh, 1369h, 1349h
	dw	1305h, 12B0h, 1276h, 126Fh, 1233h, 121Eh, 11D5h, 11BAh
	dw	1181h, 117Ch, 115Dh, 1150h, 114Bh, 113Fh, 1137h, 1115h
	dw	10E2h, 108Eh, 107Dh, 1064h, 1056h, 17F6h, 17EDh, 17DDh
	dw	17D1h, 179Dh, 1788h, 1783h, 171Ah, 16D8h, 16C4h, 16BAh
	dw	1660h, 164Eh, 1644h, 1625h, 1613h, 15E2h, 15DDh, 15BFh
	dw	1570h, 1565h, 155Dh, 1558h, 1545h, 1511h, 14FFh, 14FAh
	dw	14E6h, 14B4h, 14ACh, 1498h, 147Ch, 146Ah, 143Bh, 142Eh
	dw	1429h, 1419h, 1410h, 1BFAh, 1BF5h, 1BE3h, 1BD1h, 1B9Ch
	dw	1B8Ah, 1B74h, 1B68h, 1B5Ah, 1B4Fh, 1B3Dh, 1B38h, 1B1Ah
	dw	1B15h, 1AFBh, 1AF3h, 1ADDh, 1ABEh, 1AACh, 1A7Ch, 1A6Dh
	dw	1A68h, 1A60h, 1A36h, 1A2Eh, 1A29h, 19D0h, 19BEh, 19B5h
	dw	199Eh, 1999h, 197Bh, 194Fh, 193Dh, 1931h, 192Ch, 190Fh
	dw	190Ah, 18F2h, 18D4h, 18BEh, 189Fh, 188Dh, 1885h, 1878h
	dw	1870h, 186Bh, 1808h, 1FFAh, 1FDFh, 1FD9h, 1F8Eh, 1F89h
	dw	1F78h, 1F72h, 1F3Ah, 1F2Dh, 1F23h, 1F1Eh, 1F0Dh, 1F07h
	dw	1ED7h, 1EA3h, 1E91h, 1E88h, 1E71h, 1E6Ch, 1E4Eh, 1E46h
	dw	1E3Eh, 1DF5h, 1DE9h, 1DE4h, 1DCCh, 1DBBh, 1DA6h, 1DA1h
	dw	1D89h, 1D80h, 1D65h, 1D59h, 1D47h, 1D3Dh, 1D01h, 1CEBh
	dw	1CD8h, 1CD3h, 1CBBh, 1CA9h, 1CA2h, 1C8Ch, 1C29h, 1C16h
	dw	1C02h, 23F2h, 23E9h, 23DFh, 2374h, 2369h, 2337h, 22F1h
	dw	22E7h, 22E2h, 22DDh, 22CDh, 22ABh, 2286h, 2279h, 2274h
	dw	2264h, 225Bh, 2251h, 224Bh, 2229h, 2224h, 2213h, 220Dh
	dw	21E2h, 21A3h, 218Fh, 217Eh, 2167h, 2161h, 2150h, 2147h
	dw	2137h, 2131h, 2127h, 2114h, 20EDh, 20DAh, 20AFh, 2093h
	dw	2086h, 2049h, 2021h, 200Fh, 200Ah, 1FFFh, 2693h, 2686h
	dw	266Bh, 2605h, 25F9h, 25F0h, 25E0h, 25C6h, 25B9h, 25B1h
	dw	2580h, 2549h, 253Bh, 2521h
G25350	ends

O065	segment para public 'CODE'
	assume	cs:O065
O065	ends
	end