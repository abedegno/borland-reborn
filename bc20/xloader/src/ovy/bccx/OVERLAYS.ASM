; OVERLAYS.ASM: BCCX.OVY's overlay block, which follows the data segment: its header, and the overlays' segments in
; their order.  It is linked before the overlays' objects, so it fixes that order.
; Behind the code of an overlay comes its relocation table: the offsets of the segment words in the code, which the
; overlay manager corrects when it loads the overlay (OVRMGR.ASM).  The tables are here as TLINK's /o wrote them for
; Borland: one record of code (1 KB) after another, most with their offsets falling.
; O and a number is an overlay's segment, R and the same number its relocation table; the names are ours.
	.286p
G181A0	segment para public 'CODE'		; the block's header; bccx_ovy.py finds the image's end by this name
	db	'FBOV', 0B0h, 1Dh, 6, 0, 30h, 0C6h, 0, 0, 0BCh, 0, 0, 0
G181A0	ends

O095	segment para public 'CODE'
O095	ends
R095	segment byte public 'CODE'
	db	18 dup (0)		; zeros up to the next overlay
R095	ends

O056	segment para public 'CODE'
O056	ends
R056	segment byte public 'CODE'
	dw	02E8h, 0274h, 0231h, 01B6h, 014Ch, 013Bh, 0106h, 00FBh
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
R056	ends

O057	segment para public 'CODE'
O057	ends
R057	segment byte public 'CODE'
	dw	03C3h, 03A7h, 0395h, 038Fh, 0355h, 0335h, 032Bh, 030Bh
	dw	02E5h, 005Dh, 0523h, 051Dh, 04B9h, 0495h, 0476h, 0428h
R057	ends

O058	segment para public 'CODE'
O058	ends
R058	segment byte public 'CODE'
	dw	03F6h, 03E8h, 03CCh, 03BDh, 03B4h, 039Eh, 037Eh, 0377h
	dw	0364h, 0350h, 032Eh, 0327h, 0319h, 02FDh, 02DEh, 02CBh
	dw	02A5h, 029Eh, 028Bh, 0274h, 0254h, 024Dh, 023Ah, 0219h
	dw	01FCh, 01F5h, 01E2h, 01CBh, 01B0h, 018Fh, 0188h, 0178h
	dw	0164h, 014Fh, 0145h, 0114h, 00F7h, 00D3h, 00AAh, 0099h
	dw	0064h, 0039h, 000Dh, 0626h, 0608h, 0601h, 05F8h, 057Bh
	dw	055Dh, 0537h, 0508h, 04F3h, 04ECh, 04D9h, 04CDh, 04B0h
	dw	04A7h, 048Fh, 0489h, 0468h, 0442h, 043Bh, 0428h, 0414h
R058	ends

O059	segment para public 'CODE'
O059	ends
R059	segment byte public 'CODE'
	dw	03CCh, 03BAh, 030Fh, 02F7h, 02B1h, 029Ah, 01FAh, 01F0h
	dw	0140h, 0103h, 00F4h, 0073h, 005Fh, 0042h, 07EFh, 078Eh
	dw	077Ch, 0772h, 076Ah, 0762h, 0759h, 074Ch, 0738h, 0730h
	dw	0727h, 071Dh, 0713h, 0706h, 06F9h, 06EFh, 06D5h, 06C0h
	dw	06B7h, 06ABh, 06A1h, 0698h, 068Ch, 067Fh, 0676h, 0669h
	dw	060Fh, 055Dh, 054Dh, 04FEh, 04B1h, 048Dh, 09A1h, 08A8h
	dw	089Ah, 088Fh, 0886h, 086Eh, 0860h, 0847h
	db	23 dup (0)		; zeros up to the next overlay
R059	ends

O060	segment para public 'CODE'
O060	ends
R060	segment byte public 'CODE'
	dw	035Ch, 0327h, 0312h, 028Dh, 0258h, 0225h, 01FFh, 01BAh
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
R060	ends

O061	segment para public 'CODE'
O061	ends
R061	segment byte public 'CODE'
	dw	03EFh, 0374h, 0333h, 0318h, 0302h, 026Ch, 0251h, 0241h
	dw	0225h, 0202h, 01E6h, 00EEh, 0084h, 0076h, 0039h, 001Bh
	dw	0015h, 000Fh, 0752h, 0719h, 06C9h, 06BEh, 06B1h, 0654h
	dw	0626h, 061Ch, 0616h, 05F8h, 05EAh, 05DFh, 05D5h, 05CFh
	dw	05C6h, 05AFh, 059Bh, 0581h, 056Fh, 0565h, 055Ah, 0541h
	dw	04F9h, 04D8h, 04BBh, 04B2h, 04A7h, 0494h, 0474h, 046Eh
	dw	0449h, 0415h, 040Bh, 0AF1h, 0AE7h, 0AC8h, 0A88h, 0A69h
	dw	0A46h, 0A3Ch, 09A5h, 097Dh, 0962h, 0958h, 090Fh, 08E2h
	dw	088Bh, 0836h, 080Fh, 0805h
R061	ends

O062	segment para public 'CODE'
O062	ends
R062	segment byte public 'CODE'
	dw	025Ch, 020Ah, 01A6h, 012Dh, 0100h, 00D6h, 00BBh, 008Ah
	dw	004Ch, 002Ch, 0026h, 07E2h, 07BDh, 07ADh, 079Bh, 078Ch
	dw	072Dh, 0658h, 063Eh, 061Eh, 05FBh, 05D3h, 05B8h, 0596h
	dw	055Eh, 0538h, 04E1h, 0488h, 0472h, 0B9Bh, 0B7Bh, 0B65h
	dw	0B5Dh, 0AD3h, 0ABAh, 0A8Eh, 0A7Fh, 0A07h, 0970h, 095Dh
	dw	094Bh, 0930h, 08D0h, 08ABh, 0887h, 0833h, 0816h, 0C9Bh
	dw	0C4Ah, 0C30h
R062	ends

O063	segment para public 'CODE'
O063	ends
R063	segment byte public 'CODE'
	dw	03FBh, 03F3h, 03D3h, 0370h, 0352h, 0339h, 0331h, 0311h
	dw	02DEh, 0225h, 0103h, 00E7h, 0095h, 0083h, 002Ch, 0010h
	dw	05DAh, 05BCh, 05B0h, 0562h, 0556h, 04D8h, 04CAh, 0494h
	dw	0488h, 047Ch, 043Ah, 0411h, 0A1Bh, 09E1h, 099Ch, 0994h
	dw	098Ch, 096Bh, 0958h, 08FAh, 0F70h, 0F5Ch, 0F48h, 0EC1h
	dw	0EB7h, 0EB0h, 0E6Ch, 0E62h, 0E5Bh, 0D9Eh, 0D8Eh, 1094h
	dw	107Bh, 1069h, 105Eh, 1055h, 1050h, 1037h
R063	ends

O064	segment para public 'CODE'
O064	ends
R064	segment byte public 'CODE'
	dw	03FEh, 03E8h, 03E1h, 03D1h, 03C3h, 03BCh, 03B6h, 03AAh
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
R064	ends

O065	segment para public 'CODE'
O065	ends
R065	segment byte public 'CODE'
	dw	03E7h, 03D8h, 03A1h, 0393h, 0378h, 0319h, 02E4h, 02A9h
	dw	0241h, 023Ch, 0221h, 0204h, 01C5h, 01A9h, 018Ch, 0172h
	dw	016Dh, 0147h, 0142h, 0127h, 011Eh, 0103h, 00FEh, 00F6h
	dw	00D0h, 00C7h, 00ACh, 008Fh, 0081h, 0066h, 005Dh, 0042h
	dw	001Fh, 07E2h, 07CFh, 07B8h, 075Bh, 06C7h, 0694h, 068Bh
	dw	0620h, 060Eh, 05FAh, 059Fh, 055Ah, 04B3h, 048Ah, 0477h
	dw	044Dh, 0AF1h, 0A03h, 09DAh, 09A0h, 099Bh, 0982h, 095Dh
	dw	0817h, 0F7Ch, 0F6Eh, 0F61h, 0F54h, 0F47h, 0F3Ah, 0F23h
	dw	0D72h, 0D32h, 0C88h, 1031h, 100Eh
R065	ends

O066	segment para public 'CODE'
O066	ends
R066	segment byte public 'CODE'
	dw	02D4h, 00A9h, 006Ah, 05B7h
R066	ends

O067	segment para public 'CODE'
O067	ends
R067	segment byte public 'CODE'
	dw	03B5h, 03A3h, 0385h, 0379h, 0361h, 0344h, 02FFh, 0291h
	dw	027Eh, 0277h, 0268h, 0261h, 023Fh, 0233h, 0227h, 0213h
	dw	01E9h, 01C4h, 015Ch, 0151h, 0147h, 0131h, 012Bh, 0124h
	dw	0104h, 00E4h, 001Dh, 0017h, 07F1h, 07E3h, 07DDh, 07D1h
	dw	07C5h, 078Dh, 0785h, 0776h, 0756h, 0741h, 072Bh, 0720h
	dw	0717h, 070Eh, 06F6h, 06F1h, 06E3h, 06DAh, 06D1h, 06CBh
	dw	06B2h, 06ADh, 0697h, 068Fh, 0687h, 067Fh, 0667h, 0662h
	dw	0654h, 0648h, 0643h, 0632h, 0627h, 0621h, 0615h, 0610h
	dw	0600h, 05F7h, 05EDh, 05DDh, 05D8h, 05C6h, 05B7h, 05AFh
	dw	05A7h, 059Fh, 0596h, 0588h, 0581h, 0578h, 056Ah, 0548h
	dw	0530h, 0501h, 04D4h, 04CEh, 04C3h, 04BDh, 04ADh, 04A7h
	dw	0498h, 0479h, 045Eh, 041Bh, 0414h, 0409h, 086Ah, 0865h
	dw	085Fh, 0859h, 0845h, 083Fh, 0826h, 081Dh, 0818h, 0812h
	dw	0805h, 0800h
R067	ends

O068	segment para public 'CODE'
O068	ends
R068	segment byte public 'CODE'
	dw	03EFh, 03D8h, 0388h, 0370h, 02F2h, 02E0h, 0299h, 01F6h
	dw	01E9h, 01D2h, 01C0h, 016Eh, 0146h, 0084h, 0074h, 0066h
	dw	005Fh, 0055h, 0033h, 07F9h, 07F2h, 07E7h, 07D1h, 0795h
	dw	0719h, 06FDh, 06D0h, 0675h, 0645h, 062Fh, 0606h, 058Fh
	dw	0580h, 0558h, 0523h, 051Ah, 0509h, 04D9h, 04C8h, 04A8h
	dw	0484h, 0473h, 0453h, 0439h, 0412h, 0409h, 0BF4h, 0BB1h
	dw	0B94h, 0A02h, 09E5h, 08F9h, 0887h, 0CB6h, 0C59h, 0C30h
	dw	0C0Fh
R068	ends

O069	segment para public 'CODE'
O069	ends
R069	segment byte public 'CODE'
	dw	03F6h, 03EAh, 03B1h, 03A9h, 0365h, 0349h, 0343h, 0326h
	dw	02CEh, 02B2h, 023Ch, 0237h, 0232h, 0222h, 0219h, 0202h
	dw	01F3h, 01E7h, 01E1h, 01CFh, 01BEh, 01A6h, 019Dh, 0132h
	dw	0122h, 011Ch, 010Dh, 00D8h, 00C7h, 00C1h, 00B2h, 0067h
	dw	0061h, 0016h, 0778h, 0755h, 059Eh, 0583h, 04DAh, 04CCh
	dw	04B9h, 041Fh, 0404h, 0BF0h, 0BDBh, 0B2Fh, 0B0Fh, 0B09h
	dw	0AE8h, 0AC7h, 0A81h, 0A3Bh, 0A11h, 099Dh, 0903h, 0849h
	dw	0FD2h, 0F83h, 0F65h, 0F43h, 0F1Bh, 0F15h, 0F0Eh, 0ED7h
	dw	0E8Eh, 0E88h, 0E7Fh, 0E71h, 0E63h, 0E5Dh, 0E4Dh, 0E19h
	dw	0E0Fh, 0E02h, 0DF9h, 0DEDh, 0D78h, 0D6Eh, 0D61h, 0D58h
	dw	0D4Fh, 0D49h, 0D0Eh, 0D08h, 0CA0h, 0C9Ah, 0C4Ch, 0C27h
	dw	0C00h, 10B6h, 109Bh
R069	ends

O070	segment para public 'CODE'
O070	ends
R070	segment byte public 'CODE'
	dw	0386h, 00DCh, 00BBh, 0459h, 0950h, 0940h
R070	ends

O071	segment para public 'CODE'
O071	ends
R071	segment byte public 'CODE'
	dw	03F4h, 03C3h, 03B7h, 0397h, 038Eh, 037Ch, 0361h, 034Fh
	dw	02D9h, 02D0h, 02B1h, 02ABh, 02A4h, 028Fh, 027Fh, 0279h
	dw	0263h, 025Dh, 023Fh, 0239h, 022Ch, 0226h, 0210h, 020Ah
	dw	01F8h, 01E3h, 01B6h, 0187h, 0161h, 013Fh, 012Bh, 010Ah
	dw	0101h, 00FBh, 00F4h, 0020h, 0758h, 0752h, 0710h, 0702h
	dw	06FAh, 06F1h, 06B5h, 069Ah, 0649h, 0632h, 0615h, 05F8h
	dw	05D8h, 05D2h, 05C9h, 0576h, 055Ah, 0509h, 0503h, 04F9h
	dw	04F3h, 04EDh, 04D8h, 04A9h, 04A2h, 0497h, 0491h, 0480h
	dw	045Dh, 0450h, 0431h, 0422h, 0416h, 0410h, 0BECh, 0B96h
	dw	0B68h, 0B3Fh, 0B29h, 0B23h, 0B07h, 0AE4h, 0AD6h, 0AD0h
	dw	0AB4h, 0AAEh, 0A9Dh, 0A8Eh, 0A7Fh, 0A78h, 0A3Bh, 09F2h
	dw	09E0h, 09D1h, 09C6h, 09C0h, 09A6h, 09A0h, 098Fh, 0968h
	dw	093Ah, 090Ah, 08CBh, 08C4h, 0888h, 0873h, 086Ch, 085Eh
	dw	083Fh, 082Ch, 081Ah, 080Dh, 0806h, 0FE9h, 0FAEh, 0F96h
	dw	0E42h, 0E32h, 0E23h, 0E01h, 0DF0h, 0DDAh, 0D4Ch, 0D45h
	dw	0D00h, 0CF9h, 0CB4h, 0CA2h, 0C9Ch, 0C38h, 0C22h, 1359h
	dw	1334h, 1308h, 1208h, 11A0h, 118Ch, 10FDh, 17D6h, 16E5h
	dw	16D1h, 1626h, 155Dh, 149Fh, 1471h, 1446h, 143Ah, 1BB8h
	dw	1BB2h, 1BACh, 1B82h, 1B62h, 1AEAh, 1ADDh, 1AA8h, 1A90h
	dw	1A87h, 1A50h, 1A44h, 1A32h, 1A06h, 1975h, 1941h, 192Eh
	dw	1904h, 18B0h, 18A9h, 18A1h, 1885h, 1869h, 1863h, 185Ch
	dw	1837h, 1831h, 181Dh, 1817h, 1810h, 1FF6h, 1FDCh, 1FC8h
	dw	1F7Ah, 1F36h, 1EDBh, 1EC9h, 1EC3h, 1EBDh, 1EAAh, 1E97h
	dw	1E91h, 1E76h, 1E5Fh, 1E4Eh, 1E2Fh, 1E25h, 1D8Eh, 1D87h
	dw	1D77h, 1D57h, 1D3Dh, 1D30h, 1D01h, 1CE0h, 1CD5h, 1CC3h
	dw	1C9Ah, 1C3Ch, 2108h, 20F7h, 20C6h, 20B2h, 2055h, 204Ah
	dw	203Bh, 2024h
	db	27 dup (0)		; zeros up to the next overlay
R071	ends

O072	segment para public 'CODE'
O072	ends
R072	segment byte public 'CODE'
	dw	03F6h, 03D3h, 0363h, 0353h, 034Bh, 0343h, 033Bh, 032Ch
	dw	031Ch, 030Ah, 02FFh, 02F6h, 02EBh, 02E2h, 02C9h, 02BAh
	dw	0293h, 0286h, 024Ch, 01E6h, 0196h, 018Eh, 017Fh, 0142h
	dw	0118h, 00F3h, 00E7h, 00D9h, 00BAh, 00A8h, 0091h, 007Ch
	dw	0077h, 006Ah, 0019h, 07E4h, 07D4h, 07B1h, 0799h, 0783h
	dw	076Dh, 0747h, 0730h, 070Ah, 0705h, 06ABh, 069Dh, 067Eh
	dw	0653h, 0641h, 062Fh, 05FDh, 05E3h, 05CAh, 05AAh, 04F6h
	dw	04A5h, 0499h, 048Bh, 047Bh, 0452h, 0449h, 043Fh, 0431h
	dw	041Fh, 0412h, 0406h, 0BF9h, 0B73h, 0B68h, 0B46h, 0B27h
	dw	0B02h, 0A6Dh, 0A14h, 093Eh, 092Fh, 0915h, 08E4h, 08D0h
	dw	08BEh, 089Fh, 089Ah, 088Eh, 086Ah, 0FE3h, 0FCBh, 0FADh
	dw	0F82h, 0F70h, 0F50h, 0F3Fh, 0F22h, 0F0Ah, 0EF9h, 0EDFh
	dw	0EC6h, 0EB6h, 0E97h, 0E85h, 0E1Ch, 0E11h, 0DF6h, 0DE1h
	dw	0DC6h, 0DAFh, 0D9Ch, 0CFEh, 0CA4h, 0C90h, 0C1Bh, 13D4h
	dw	13CAh, 13AAh, 1376h, 1316h, 12F7h, 12EAh, 126Fh, 124Bh
	dw	1237h, 122Ah, 1214h, 11E0h, 11C7h, 11ACh, 1195h, 1187h
	dw	1167h, 1101h, 10F3h, 10D4h, 10C6h, 10ABh, 1086h, 1061h
	dw	1015h, 0FFFh, 17F1h, 17E4h, 17D1h, 17B6h, 17ADh, 176Fh
	dw	172Eh, 1719h, 1714h, 16F2h, 16E6h, 16CBh, 1682h, 15F5h
	dw	15CDh, 15C8h, 1571h, 153Dh, 14EBh, 14CBh, 144Ch, 1403h
	dw	1B5Eh, 1B28h, 1AF0h, 19CCh, 197Fh, 197Ah, 192Ah, 18EAh
	dw	1848h, 1817h, 1803h, 1F83h, 1F69h, 1F5Ch, 1F40h, 1F3Bh
	dw	1F04h, 1EF4h, 1EC1h, 1E74h, 1E2Fh, 1E11h, 1DE2h, 1D32h
	dw	1D05h
	db	16 dup (0)		; zeros up to the next overlay
R072	ends

O073	segment para public 'CODE'
O073	ends
R073	segment byte public 'CODE'
	dw	0316h, 02EAh, 02D6h, 02BCh, 02A6h, 0295h, 0250h, 015Bh
	dw	011Fh, 0115h, 00D6h, 00B0h, 0089h, 0060h, 0049h, 002Bh
R073	ends

O074	segment para public 'CODE'
O074	ends
R074	segment byte public 'CODE'
	dw	03ECh, 03DFh, 037Bh, 036Fh, 0363h, 035Dh, 0331h, 032Bh
	dw	0319h, 02F7h, 02DCh, 02CEh, 02B8h, 0292h, 026Eh, 0263h
	dw	025Dh, 0249h, 01C4h, 0175h, 016Ah, 014Dh, 0136h, 0105h
	dw	00F7h, 00E0h, 07A2h, 0799h, 076Bh, 0745h, 073Ch, 0731h
	dw	072Bh, 071Ah, 070Eh, 0705h, 06E9h, 06BFh, 0692h, 0669h
	dw	0655h, 05F2h, 05E5h, 05CCh, 056Ah, 0564h, 054Ah, 0544h
	dw	0535h, 052Fh, 051Dh, 0517h, 04F4h, 04E8h, 04D4h, 04C8h
	dw	04B5h, 04A4h, 0483h, 047Dh, 044Ch, 0BDEh, 0BD1h, 0BCBh
	dw	0BBAh, 0BACh, 0B9Dh, 0B94h, 0B77h, 0B70h, 0B62h, 0B5Ch
	dw	0B52h, 0B40h, 0B3Ah, 0B30h, 0B1Eh, 0B0Fh, 0B09h, 0AFFh
	dw	0AEDh, 0AE7h, 0ACEh, 0AC4h, 0AB6h, 0A14h, 0A09h, 09DBh
	dw	09B2h, 09A9h, 099Eh, 0992h, 0962h, 0956h, 094Bh, 092Eh
	dw	0906h, 08D2h, 08C2h, 08BBh, 084Eh, 083Ah, 0824h, 0F71h
	dw	0F17h, 0EEAh, 0EC8h, 0EBEh, 0EB8h, 0EA7h, 0E74h, 0E60h
	dw	0E4Ch, 0E43h, 0DF7h, 0DCEh, 0CF8h, 0CC1h, 0CB5h, 0CA9h
	dw	0CA0h, 0C81h, 0C6Fh, 0C69h, 0C58h, 0C3Fh, 0C39h, 0C19h
	dw	0C0Dh, 0C06h, 13F7h, 13DAh, 13CFh, 13B8h, 13A8h, 1397h
	dw	1376h, 134Ah, 132Dh, 1320h, 1313h, 12F0h, 12D4h, 12CAh
	dw	12B8h, 12AEh, 129Fh, 1289h, 1281h, 1272h, 125Fh, 1259h
	dw	1240h, 1232h, 121Bh, 1215h, 11EBh, 11DDh, 11D3h, 11CDh
	dw	11C7h, 11BAh, 1198h, 1191h, 1179h, 1166h, 115Bh, 1152h
	dw	113Dh, 1133h, 1129h, 1115h, 1104h, 10EDh, 10E7h, 108Eh
	dw	1044h, 102Fh, 15A6h, 159Dh, 1576h, 156Dh, 1558h, 154Fh
	dw	1548h, 1536h, 152Eh, 1517h, 14F7h, 14C0h, 14A1h, 148Ah
	dw	1484h, 145Bh, 1451h, 144Bh, 1445h, 1438h, 1416h, 140Fh
R074	ends

O075	segment para public 'CODE'
O075	ends
R075	segment byte public 'CODE'
	dw	03F6h, 03CFh, 03C2h, 0383h, 0339h, 0318h, 030Ch, 0302h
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
R075	ends

O076	segment para public 'CODE'
O076	ends
R076	segment byte public 'CODE'
	dw	03FEh, 03F3h, 0396h, 036Eh, 033Ah, 0311h, 02C6h, 0233h
	dw	022Ah, 01DAh, 01CEh, 01C8h, 01A2h, 019Ah, 018Bh, 0163h
	dw	0155h, 0143h, 00D7h, 00CAh, 0090h, 0087h, 0069h, 07F2h
	dw	07E9h, 07DAh, 07C8h, 07C2h, 07ACh, 07A3h, 0770h, 0768h
	dw	0760h, 074Eh, 072Bh, 071Ch, 0701h, 06F2h, 06CDh, 06BEh
	dw	0692h, 0683h, 066Eh, 0639h, 061Eh, 05F6h, 05D8h, 05B5h
	dw	04F3h, 04A7h, 0437h, 0431h, 0427h, 0417h, 040Ch, 0997h
	dw	098Dh, 0982h, 0975h, 096Fh, 0965h, 0957h, 094Ah, 0944h
	dw	093Ah, 092Ch, 091Fh, 0919h, 090Fh, 0901h, 08FBh, 08DDh
	dw	089Ah, 0865h, 085Fh, 0843h, 0817h, 0811h
R076	ends

O077	segment para public 'CODE'
O077	ends
R077	segment byte public 'CODE'
	dw	03EFh, 03E9h, 03E0h, 0390h, 0379h, 035Ch, 034Fh, 0345h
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
R077	ends

O078	segment para public 'CODE'
O078	ends
R078	segment byte public 'CODE'
	dw	023Bh, 022Eh, 01E3h, 01BDh, 01B2h, 017Ch, 016Fh, 0147h
	dw	0137h, 012Ah, 00F6h, 00E5h, 00D0h, 00C8h, 0086h, 0079h
	dw	0068h
R078	ends

O079	segment para public 'CODE'
O079	ends
R079	segment byte public 'CODE'
	dw	01E1h, 01D7h, 01CFh, 01C1h, 01B9h, 0199h, 0178h, 0154h
	dw	014Eh, 011Bh, 00FDh, 00BCh, 00A1h, 0099h, 007Fh, 006Fh
	dw	005Dh, 0036h
R079	ends

O080	segment para public 'CODE'
O080	ends
R080	segment byte public 'CODE'
	dw	0127h, 00F1h, 00DDh, 00D7h, 00BFh, 00B8h, 00AAh, 007Fh
	dw	0066h, 005Dh, 0053h, 0039h, 0027h, 0015h
R080	ends

O081	segment para public 'CODE'
O081	ends
R081	segment byte public 'CODE'
	dw	0258h, 022Eh, 0202h, 0117h, 00FCh, 00E2h, 00ABh
R081	ends

O082	segment para public 'CODE'
O082	ends
R082	segment byte public 'CODE'
	dw	036Ch, 0354h, 0336h, 032Dh, 030Eh, 029Eh, 028Ah, 027Ch
	dw	026Bh, 024Ah, 0238h, 01E7h, 01D5h, 01B0h, 01A1h, 0198h
	dw	018Fh, 0167h, 015Eh, 0151h, 013Ch, 0133h, 00F4h, 00C3h
	dw	00B0h, 00A2h
R082	ends

O083	segment para public 'CODE'
O083	ends
R083	segment byte public 'CODE'
	dw	0398h, 0382h, 036Bh, 0349h, 0339h, 030Ah, 02DFh, 02D3h
	dw	02C5h, 0258h, 024Fh, 0245h, 0227h, 0215h, 020Ch, 0202h
	dw	01EBh, 01C8h, 01A6h, 016Ah, 010Ch, 0104h, 00EBh, 00D6h
	dw	00C4h, 009Bh, 0086h, 0079h, 0042h, 077Fh, 071Ah, 06E2h
	dw	0630h, 05D8h, 0568h, 0557h, 04D5h, 04C9h, 04BEh, 04ADh
	dw	04A6h, 049Fh, 047Bh, 0426h, 0414h, 0409h, 0401h, 092Bh
	dw	0923h, 091Eh, 0919h, 090Ah, 0829h, 081Eh, 0816h
R083	ends

O084	segment para public 'CODE'
O084	ends
R084	segment byte public 'CODE'
	dw	03D9h, 02EDh, 0150h, 0047h, 0776h, 0693h, 0624h, 05C6h
	dw	05A3h, 050Bh, 040Eh
	db	22 dup (0)		; zeros up to the next overlay
R084	ends

O085	segment para public 'CODE'
O085	ends
R085	segment byte public 'CODE'
	dw	03F4h, 03EEh, 03E4h, 03D8h, 03A7h, 039Fh, 0399h, 038Fh
	dw	037Ah, 036Dh, 0367h, 035Eh, 0355h, 0343h, 033Dh, 0336h
	dw	032Ch, 02DFh, 02BEh, 02B5h, 02ACh, 029Ch, 028Dh, 0285h
	dw	027Dh, 026Dh, 0264h, 0258h, 0252h, 0243h, 0232h, 021Ch
	dw	01FBh, 01F2h, 01E7h, 01E0h, 01D4h, 01C7h, 0163h, 0153h
	dw	0146h, 0123h, 0116h, 00FEh, 00F4h, 00E5h, 00CCh, 00C3h
	dw	00B9h, 00A9h, 00A0h, 0075h, 001Fh, 0017h, 000Fh, 07F1h
	dw	07E1h, 07DAh, 07CFh, 07C9h, 07B8h, 0779h, 0770h, 0763h
	dw	0749h, 0728h, 070Eh, 06EBh, 06CDh, 06C1h, 066Dh, 0665h
	dw	065Bh, 0648h, 063Fh, 062Fh, 0619h, 05FEh, 05F6h, 05EDh
	dw	05D4h, 05C5h, 05B6h, 059Bh, 0595h, 0541h, 0536h, 0529h
	dw	0517h, 0504h, 04CBh, 04C1h, 04A9h, 04A2h, 0496h, 046Ch
	dw	0453h, 0445h, 0439h, 0432h, 0428h, 0405h, 0854h, 0845h
	dw	0820h, 081Ah, 0814h, 0807h, 07FFh
R085	ends

O086	segment para public 'CODE'
O086	ends
R086	segment byte public 'CODE'
	dw	03DEh, 03D9h, 03CFh, 03B8h, 03A9h, 0393h, 038Ah, 034Bh
	dw	02FCh, 0230h, 022Bh, 021Fh, 0213h, 01FDh, 01EBh, 01AFh
	dw	019Ah, 0191h, 018Ch, 0180h, 0166h, 0149h, 0140h, 012Ch
	dw	0123h, 0119h, 00D4h, 00C8h, 00BCh, 0052h, 000Fh, 0407h
R086	ends

O087	segment para public 'CODE'
O087	ends
R087	segment byte public 'CODE'
	dw	03B2h, 03A1h, 039Ch, 0397h, 037Eh, 0361h, 030Fh, 02F2h
	dw	02D5h, 02B8h, 029Bh, 027Eh, 0261h, 0258h, 0227h, 0201h
	dw	01E2h, 01CAh, 01AFh, 018Eh, 0184h, 017Ah, 014Dh, 0148h
	dw	013Ah, 0127h, 0116h, 0100h, 00F9h, 00E9h, 00E4h, 00C6h
	dw	00C1h, 00B8h, 00AFh, 0072h, 0063h, 0055h, 0031h, 002Bh
	dw	0016h, 0401h
R087	ends

O088	segment para public 'CODE'
O088	ends
R088	segment byte public 'CODE'
	dw	03F9h, 03C1h, 03B6h, 0354h, 034Eh, 0348h, 033Eh, 0336h
	dw	032Fh, 0323h, 02F8h, 02CDh, 0283h, 0279h, 026Ah, 01D3h
	dw	01CDh, 01C7h, 01BDh, 01ABh, 0197h, 0186h, 0175h, 0164h
	dw	00F9h, 00EEh, 009Bh, 0026h, 0616h, 05F5h, 05B7h, 05A5h
	dw	0577h, 0569h, 0507h, 04FDh, 04F3h, 04CFh, 04B6h, 0481h
	dw	0453h, 0439h, 0432h, 0423h, 0414h, 040Ah
R088	ends

O089	segment para public 'CODE'
O089	ends
R089	segment byte public 'CODE'
	dw	0469h, 098Fh
R089	ends

O090	segment para public 'CODE'
O090	ends
R090	segment byte public 'CODE'
	dw	0366h, 02D8h, 02C3h, 02B2h, 0234h, 022Dh, 01BDh, 017Fh
	dw	0105h, 00CCh, 00B0h, 0092h, 006Eh, 0031h, 0022h, 0016h
	dw	07E8h, 07D6h, 0762h, 0735h, 0728h, 06C1h, 06BAh, 06ACh
	dw	0697h, 068Ah, 0683h, 055Dh, 054Ah, 0538h, 051Bh, 050Fh
	dw	0443h, 0BF8h, 0BC9h, 0BBAh, 0BA2h, 0B98h, 0B8Bh, 0B62h
	dw	0B59h, 0B48h, 0B43h, 0B31h, 0B21h, 0B10h, 0B00h, 0ADFh
	dw	0AD5h, 0ABBh, 0AABh, 0A8Ah, 0A66h, 0A59h, 0A1Ah, 09CEh
	dw	09A7h, 099Eh, 098Dh, 095Fh, 08FAh, 08E3h, 08CEh, 08B7h
	dw	08A2h, 0897h, 0874h, 085Dh, 0853h, 0845h, 082Fh, 0F74h
	dw	0F12h, 0E74h, 0DA9h, 0D9Fh, 0D89h, 0D7Fh, 0D72h, 0D3Eh
	dw	0D30h, 0D29h, 0D1Eh, 0CF8h, 0CD0h, 0CC4h, 0CB5h, 0CA9h
	dw	0CA2h, 0C9Bh, 0C8Eh, 0C89h, 0C6Eh, 0C62h, 135Dh, 1337h
	dw	1302h, 12EFh, 12E4h, 12CAh, 11A0h, 114Dh, 111Eh, 10EDh
	dw	10DCh, 10B9h, 1047h, 103Dh
R090	ends

O091	segment para public 'CODE'
O091	ends
R091	segment byte public 'CODE'
	dw	037Eh, 02A2h, 01E2h, 0143h, 0129h, 00F0h, 0084h, 0071h
	dw	07A5h, 0786h, 06EBh, 06C1h, 06B3h, 068Eh, 0662h, 0646h
	dw	05F0h, 05D9h, 0564h, 053Dh, 0534h, 046Fh, 0BE7h, 0BD4h
	dw	0A84h, 0A48h, 0A1Bh, 0942h, 0917h, 0D49h, 0CB0h, 0C44h
	dw	13B0h, 13A1h, 1389h, 1767h, 1730h, 1706h, 16E1h, 1638h
	dw	15DFh, 152Bh
R091	ends

O092	segment para public 'CODE'
O092	ends
R092	segment byte public 'CODE'
	dw	03FEh, 03F3h, 03E4h, 03DEh, 03C1h, 03BBh, 039Bh, 0395h
	dw	0361h, 035Bh, 0341h, 033Bh, 0335h, 0329h, 0323h, 0318h
	dw	0308h, 02F9h, 02F0h, 02DFh, 02D9h, 02BCh, 02B6h, 02B0h
	dw	02A0h, 029Ah, 01EFh, 01E6h, 01DAh, 01D4h, 01CDh, 01C7h
	dw	01B4h, 01A3h, 014Fh, 0078h, 004Ch, 0032h, 0026h, 074Dh
	dw	0710h, 070Bh, 06E6h, 06DAh, 069Ah, 0686h, 0650h, 0622h
	dw	0612h, 0564h, 0555h, 0548h, 053Ch, 0507h, 04F3h, 04ACh
	dw	0480h, 0478h, 0470h, 046Ah, 045Bh, 0455h, 0446h, 0440h
	dw	042Fh, 0429h, 0404h, 0BFBh, 0BDDh, 0BBFh, 0B8Eh, 0B7Eh
	dw	0B1Bh, 0B00h, 0ACEh, 0A86h, 0A67h, 0997h, 098Ch, 0978h
	dw	0939h, 08E2h, 08D0h, 0830h, 0820h, 0F49h, 0F37h, 0F07h
	dw	0EECh, 0EBCh, 0EA5h, 0E9Dh, 0E8Ch, 0E55h, 0E4Dh, 0E1Eh
	dw	0DAFh, 0D64h, 0CC6h, 0CA0h, 0C5Dh, 0C3Eh
R092	ends

O093	segment para public 'CODE'
O093	ends
R093	segment byte public 'CODE'
	dw	03E1h, 03D5h, 03D0h, 0399h, 0372h, 0360h, 034Ah, 0331h
	dw	0304h, 029Ah, 0205h, 01AEh, 0199h, 0190h, 017Eh, 0107h
	dw	00F4h, 006Dh, 0043h, 002Fh, 0023h, 001Ah, 0750h, 073Dh
	dw	0737h, 072Ah, 0716h, 06DFh, 06D3h, 06A3h, 05E1h, 05D5h
	dw	05A4h, 051Eh, 0512h, 0507h, 04F8h, 04F2h, 04D3h, 04C4h
	dw	04A7h, 049Ah, 0493h, 0480h, 0477h, 0463h, 045Bh, 0429h
	dw	041Ah, 0BDEh, 0B9Ch, 0B84h, 0B7Bh, 0AEFh, 08B2h, 0890h
	dw	088Ah, 085Dh, 0851h, 0FF9h, 0FEAh, 0FB0h, 0F7Dh, 0F77h
	dw	0F3Ah, 0F26h, 0F20h, 0F03h, 0EF2h, 0EACh, 0E7Ch, 0E27h
	dw	0E1Eh, 0E12h, 0E0Ch, 0E06h, 0DFAh, 0DE8h, 0DD8h, 0D04h
	dw	0CDCh, 0C8Ch, 0C47h, 0C41h, 0C3Bh, 0C2Eh, 0C17h, 0C06h
	dw	0C00h, 13CAh, 13ABh, 1375h, 136Ah, 1329h, 1302h, 12FAh
	dw	12F0h, 12E6h, 12DAh, 12CEh, 12ACh, 1294h, 127Ch, 1228h
	dw	1210h, 1202h, 11C8h, 11B6h, 118Fh, 117Dh, 1163h, 115Ch
	dw	1149h, 1106h, 1100h, 10E6h, 10DCh, 10D6h, 10ABh, 1090h
	dw	1078h, 100Fh, 1606h, 15B4h, 159Dh, 158Bh, 151Eh, 1515h
	dw	150Ah, 142Ah
	db	26 dup (0)		; zeros up to the next overlay
R093	ends

O096	segment para public 'CODE'
O096	ends
R096	segment byte public 'CODE'
	dw	01EFh, 01E0h, 01DAh, 0195h
R096	ends

O097	segment para public 'CODE'
O097	ends
R097	segment byte public 'CODE'
	dw	039Fh, 034Bh, 0323h, 02C7h, 02BBh, 02AAh, 025Fh, 020Eh
	dw	00E8h, 0048h, 0712h, 06FFh, 05AEh, 059Ch, 0BD9h, 0BC3h
	dw	0BB9h, 0BAFh, 0FE1h, 0FC9h, 0FC2h, 0FB3h, 0FACh, 0F87h
	dw	0F7Eh, 0EEFh, 0EDBh, 0ECBh, 0EA2h, 0D6Eh, 0CB2h, 0C90h
	dw	0C50h, 1142h, 1136h, 1129h, 10FCh, 108Bh, 107Eh, 1074h
	dw	1031h, 0FFFh
R097	ends

O098	segment para public 'CODE'
O098	ends
R098	segment byte public 'CODE'
	dw	03E2h, 03D1h, 03B7h, 0330h, 0259h, 0238h, 0227h, 01FBh
	dw	01D3h, 01C0h, 0180h, 0179h, 015Eh, 0157h, 0135h, 012Eh
	dw	011Bh, 0114h, 00F5h, 00DAh, 00D3h, 009Eh, 0097h, 0039h
	dw	0017h
R098	ends

O099	segment para public 'CODE'
O099	ends
R099	segment byte public 'CODE'
	dw	03E7h, 0377h, 0371h, 0348h, 033Fh, 0318h, 030Dh, 02CDh
	dw	02BEh, 01A7h, 0197h, 0172h, 0162h, 0104h, 00DEh, 00C6h
	dw	009Eh, 0076h, 005Eh, 078Fh, 0705h, 06F2h, 06CCh, 06B4h
	dw	069Ch, 0627h, 061Bh, 05FBh, 052Ah, 04E9h, 042Eh, 041Ah
	dw	0404h, 0BEBh, 0B8Fh, 0B89h, 0B80h, 0B66h, 0B4Eh, 0B34h
	dw	0A8Bh, 0A11h, 09CEh, 09B1h, 09A2h, 0971h, 094Dh, 083Ah
	dw	0832h, 082Ch, 0ED2h, 0EB8h, 0EA3h, 0E9Ah, 0E84h, 0E75h
	dw	0DF1h, 0DB8h, 0DB0h, 0D75h, 0D56h, 0D3Fh, 0D0Ah, 0D04h
	dw	0CCFh, 0C25h, 13ABh, 138Ah, 126Fh, 1182h, 116Dh, 115Eh
	dw	1101h, 17E8h, 178Fh, 1747h, 167Ah, 165Eh, 1658h, 1624h
	dw	15D4h, 1533h, 1516h, 14BFh, 146Ah, 1413h, 1BEEh, 1B27h
	dw	1AEEh, 1AB4h, 1A45h, 19EEh, 1999h, 1942h, 18A0h, 1FEBh
	dw	1F00h, 1E54h, 1DAAh, 1D6Ah, 1D21h, 1CD6h, 1C53h, 1C4Bh
	dw	1C33h, 1C1Bh, 237Ah, 236Bh, 2353h, 229Fh, 2262h, 21CDh
	dw	20A3h, 2085h, 207Eh, 2790h, 2690h, 2676h, 2622h, 2563h
	dw	255Dh, 24DBh, 2424h, 241Eh, 2AE0h, 2A48h, 2A3Fh, 29B5h
	dw	2904h, 28DAh, 2DF1h, 2DE7h, 2DCAh, 2DB1h, 2CC8h, 2CA0h
	dw	2C7Eh, 2C5Eh, 2C32h, 2C0Dh
R099	ends

O100	segment para public 'CODE'
O100	ends
R100	segment byte public 'CODE'
	dw	034Bh, 02EEh, 02A0h, 025Eh, 01EAh, 01A8h, 017Eh, 012Bh
	dw	00E8h, 00A5h, 0094h, 0077h, 004Ch
R100	ends

O101	segment para public 'CODE'
O101	ends
R101	segment byte public 'CODE'
	dw	0016h, 002Bh, 0052h, 0070h, 02CFh, 02E4h, 0307h, 031Ah
	dw	0342h, 0352h, 0467h, 0487h, 04D8h, 056Fh, 08E3h, 0974h
	dw	0A07h, 0B7Ch, 0B89h, 0BE3h, 0D21h, 0D34h, 0D5Fh, 0D72h
	dw	0DEDh, 0E49h, 0EF3h, 0F15h, 0F25h, 0F48h, 105Dh, 1087h
	dw	109Dh, 10FDh, 1110h
	db	19 dup (0)		; zeros up to the next overlay
R101	ends

O102	segment para public 'CODE'
O102	ends
R102	segment byte public 'CODE'
	dw	00F4h, 00BAh, 009Fh, 008Ah, 0074h, 005Fh, 0018h, 000Eh
R102	ends

O103	segment para public 'CODE'
O103	ends
R103	segment byte public 'CODE'
	dw	02AFh, 0290h, 0287h, 026Ah, 0251h, 0243h, 0229h, 0214h
	dw	01FCh, 01D0h, 01B3h, 01A6h, 0197h, 0191h, 018Dh, 0188h
	dw	0184h, 0160h, 015Ah, 0145h, 012Eh, 010Ah, 00EDh, 00E0h
	dw	00B0h, 0095h, 007Ch, 006Dh, 0061h, 004Bh, 0046h, 0036h
	dw	0020h, 07F0h, 0754h, 0731h, 06D2h, 06C9h, 0689h, 0671h
	dw	0635h, 061Dh, 05D8h, 05C1h, 05BAh, 0BFDh, 0BF2h, 0BDDh
	dw	0BD2h, 0BACh, 0BA0h, 0B94h, 0B68h, 0B17h, 0AF9h, 0A79h
	dw	08B7h, 087Fh, 0812h, 0801h, 0FEAh, 0FDDh, 0F80h, 0F5Bh
	dw	0EF3h, 0EDEh, 0E85h, 0E7Bh, 0E6Bh, 0E39h, 0E25h, 0E0Eh
	dw	0E05h, 0DBDh, 0C89h, 1056h, 104Fh
R103	ends

O104	segment para public 'CODE'
O104	ends
R104	segment byte public 'CODE'
	dw	0049h, 0055h, 00DEh, 00EFh, 018Ah, 019Bh
R104	ends

O105	segment para public 'CODE'
O105	ends
R105	segment byte public 'CODE'
	dw	0016h, 0098h, 00DDh, 0125h, 01F2h, 022Ah, 023Bh, 02BCh
	dw	0313h, 031Eh, 0397h, 03D9h, 03F7h, 0413h, 047Fh, 0510h
	dw	051Ah, 0540h, 0558h, 0562h, 057Ch, 058Bh, 05B9h, 05C3h
	dw	05D8h, 05FBh, 0633h, 0641h, 068Eh, 06E4h, 0710h, 073Dh
	dw	074Bh, 0790h, 07E4h, 0847h, 0855h, 0870h, 08A7h, 08C9h
	dw	08D5h, 08FCh, 0909h, 0918h, 0920h, 0943h, 099Ch, 09B8h
	dw	09C5h, 09D5h, 09E7h, 09FCh, 0A47h, 0A59h, 0A68h, 0A80h
	dw	0A87h, 0A98h, 0AEBh, 0B00h, 0B2Fh, 0B55h, 0B8Fh, 0BBAh
	dw	0BEFh, 0C0Ch, 0C19h, 0C24h, 0C3Dh, 0CDAh, 0CF7h, 0D98h
	dw	0DFBh, 0E29h, 0E53h, 0E81h, 0EC0h, 0EDAh, 0EF0h, 0F00h
	dw	0F07h, 0F19h, 0F62h, 0FBCh, 0FECh, 1047h, 1062h, 1096h
	dw	10C4h, 10F8h, 117Ch, 11D3h, 11FEh, 1221h, 127Dh, 12CBh
	dw	12F8h, 1310h, 132Bh, 13A2h, 13EFh, 141Ch, 1432h, 1444h
	dw	14C5h, 150Eh, 152Eh, 1574h, 1594h
	db	99 dup (0)		; zeros up to the next overlay
R105	ends

O106	segment para public 'CODE'
O106	ends
R106	segment byte public 'CODE'
	dw	000Ah, 0027h, 0042h, 005Fh, 007Ch, 0099h, 00B6h, 0114h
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
R106	ends

O107	segment para public 'CODE'
O107	ends
R107	segment byte public 'CODE'
	dw	0389h, 02ADh, 0260h, 0219h, 01F3h, 01DAh, 014Bh, 0121h
	dw	010Bh, 0104h, 00B5h, 009Bh, 07E7h, 076Ah, 0743h, 06FDh
	dw	05A4h, 0532h, 050Ch, 04E5h, 04BCh, 0428h, 0BDEh, 0BCAh
	dw	0BBDh, 0B66h, 0B58h, 0B07h, 0AD3h, 0ABAh, 0A19h, 09B6h
	dw	0C04h
R107	ends

O108	segment para public 'CODE'
O108	ends
R108	segment byte public 'CODE'
	dw	02CFh, 0281h, 025Ch, 022Ah, 020Ch, 01E6h, 01CCh, 01C1h
	dw	019Ah, 0188h, 0156h, 0136h, 0110h, 00E2h, 0090h, 0023h
R108	ends

O109	segment para public 'CODE'
O109	ends
R109	segment byte public 'CODE'
	dw	03E2h, 03B5h, 0391h, 0380h, 036Bh, 035Fh, 0346h, 032Eh
	dw	0304h, 02CDh, 02B3h, 029Dh, 0281h, 0231h, 0197h, 0186h
	dw	016Fh, 0165h, 0159h, 0149h, 0122h, 0109h, 0102h, 00CAh
	dw	009Dh, 008Eh, 0084h, 0076h, 005Ch, 0055h, 0031h, 0022h
	dw	0642h, 061Dh, 0596h, 058Ch, 0555h, 0546h, 04D5h, 04B0h
	dw	0492h, 046Dh, 044Eh, 0445h, 0437h, 0424h, 0418h, 040Ch
	dw	0403h, 0A40h, 09F9h, 09CCh, 09C1h, 099Fh, 0994h, 0972h
	dw	0967h, 092Eh, 08F5h, 08EBh, 0F99h, 0F84h, 0F7Bh, 0F6Ah
	dw	0F48h, 0F2Fh, 0F02h, 0EF0h, 0EE0h, 0EBCh, 0E7Ch, 0E5Ch
	dw	0E52h, 0E32h, 0E1Eh, 0DF5h, 0DC8h, 0DAFh, 0D8Eh, 0D66h
	dw	0D39h, 0D20h, 0CEBh, 0CDEh, 0CCFh, 0CB6h, 0CA4h, 1163h
	dw	1101h, 10E6h, 10DDh, 10D5h, 10AFh
R109	ends

O110	segment para public 'CODE'
O110	ends
R110	segment byte public 'CODE'
	dw	03E7h, 03A7h, 038Bh, 0376h, 035Ah, 0345h, 0330h, 030Dh
	dw	02F1h, 02D6h, 02BAh, 026Dh, 0249h, 0224h, 0206h, 01F4h
	dw	01DFh, 01D6h, 019Bh, 0189h, 0174h, 016Bh, 00C5h, 0049h
	dw	0036h, 07CBh, 0786h, 0778h, 074Ch, 0732h, 0723h, 0714h
	dw	0703h, 06F7h, 06ECh, 06D9h, 06C1h, 0685h, 0673h, 066Ch
	dw	0646h, 0639h, 062Ch, 061Fh, 0612h, 0605h, 05F8h, 05EBh
	dw	05DEh, 05D1h, 05BFh, 05B2h, 059Ah, 058Eh, 0583h, 0532h
	db	52 dup (0)		; zeros up to the next overlay
R110	ends

O111	segment para public 'CODE'
O111	ends
R111	segment byte public 'CODE'
	dw	03FBh, 03C6h, 03B2h, 039Eh, 038Ah, 036Fh, 035Bh, 02EEh
	dw	02C7h, 02A9h, 0272h, 026Ch, 0256h, 0247h, 0237h, 021Eh
	dw	0210h, 01E2h, 01D9h, 01D1h, 01AFh, 015Eh, 0142h, 0122h
	dw	011Ch, 00E5h, 00CCh, 00C5h, 00BBh, 007Ah, 0026h, 000Fh
	dw	051Bh, 0512h, 050Ah, 04DAh
R111	ends

O112	segment para public 'CODE'
O112	ends
R112	segment byte public 'CODE'
	dw	0017h
R112	ends

O113	segment para public 'CODE'
O113	ends
R113	segment byte public 'CODE'
	db	20 dup (0)		; zeros up to the next overlay
R113	ends

O114	segment para public 'CODE'
O114	ends
R114	segment byte public 'CODE'
	dw	03FEh, 03F3h, 03EAh, 03E4h, 03D7h, 03C9h, 038Eh, 0386h
	dw	035Ah, 0343h, 0324h, 027Ah, 0270h, 0265h, 0225h, 0216h
	dw	01F6h, 01C1h, 01B3h, 01A6h, 019Ah, 0169h, 00F1h, 00E9h
	dw	0093h, 0073h, 0068h, 0050h, 0721h, 0716h, 06F2h, 06ECh
	dw	06D8h, 06D0h, 06C5h, 06ACh, 0664h, 0656h, 064Ah, 061Ch
	dw	0607h, 0465h, 045Bh, 0443h, 042Dh, 0424h, 0408h
R114	ends

O115	segment para public 'CODE'
O115	ends
R115	segment byte public 'CODE'
	dw	03F7h, 03EDh, 03CFh, 03C7h, 03BDh, 03B5h, 03ADh, 03A3h
	dw	039Bh, 034Fh, 0329h, 02F9h, 02E2h, 02DDh, 029Fh, 0280h
	dw	027Bh, 0273h, 0253h, 024Bh, 0245h, 0236h, 022Dh, 0228h
	dw	021Ch, 01EFh, 01EAh, 01AAh, 0194h, 00DCh, 00D1h, 00BDh
	dw	00B5h, 00ABh, 00A6h, 001Ah, 000Ah, 07A0h, 078Fh, 0780h
	dw	0778h, 0751h, 074Bh, 0739h, 071Dh, 06EFh, 069Dh, 0695h
	dw	0684h, 067Bh, 0672h, 0661h, 0659h, 061Ah, 0614h, 060Ch
	dw	0603h, 05FEh, 05DCh, 05CEh, 0587h, 0575h, 056Dh, 0531h
	dw	0528h, 051Fh, 04F3h, 04D5h, 04B7h, 04B2h, 049Fh, 049Ah
	dw	0492h, 048Ch, 0484h, 047Bh, 0476h, 0454h, 0446h, 041Dh
	dw	03FFh
R115	ends

O116	segment para public 'CODE'
O116	ends
R116	segment byte public 'CODE'
	dw	03EEh, 03D8h, 0175h, 0107h, 0095h, 0025h
R116	ends

O117	segment para public 'CODE'
O117	ends
R117	segment byte public 'CODE'
	dw	0283h, 0262h, 0238h, 0226h, 0209h, 01DBh, 01A0h, 016Eh
	dw	013Eh, 012Eh, 0110h, 0104h, 00E3h, 009Ch, 007Bh, 005Bh
	dw	003Fh, 0037h, 001Bh, 0013h, 0746h, 072Dh, 0720h, 05ACh
	dw	05A4h, 0593h, 058Bh, 056Fh, 055Ch, 0550h, 0546h, 04BDh
	dw	04B2h, 04A4h, 047Dh, 0996h, 0989h, 0968h, 0937h, 08F8h
	db	27 dup (0)		; zeros up to the next overlay
R117	ends

O118	segment para public 'CODE'
O118	ends
R118	segment byte public 'CODE'
	dw	0256h, 0250h, 022Bh, 0209h, 0200h, 01F4h, 01DAh, 01C1h
	dw	01A2h, 0195h, 018Ch, 016Fh, 0158h, 0142h, 012Eh, 0124h
	dw	0104h, 00B2h, 009Eh, 0087h, 0020h, 000Dh
R118	ends

O119	segment para public 'CODE'
O119	ends
R119	segment byte public 'CODE'
	dw	03FBh, 03C1h, 02BEh, 0274h, 026Ch, 0266h, 025Bh, 0248h
	dw	023Dh, 021Bh, 01FCh, 01EDh, 0192h, 0185h, 016Ah, 013Eh
	dw	0137h, 012Dh, 011Bh, 0110h, 00E7h, 00DCh, 0087h, 0074h
	dw	005Bh, 0042h, 07EDh, 07DBh, 076Fh, 0755h, 0743h, 0715h
	dw	06DAh, 0611h, 0604h, 05EFh, 05E8h, 05D3h, 0573h, 056Ch
	dw	0564h, 053Ch, 050Eh, 04F4h, 043Ah, 0BEDh, 0B9Dh, 0B96h
	dw	0B8Eh, 0B6Fh, 0B34h, 0A3Eh, 0A31h, 0995h, 0988h, 0940h
	dw	0933h, 08CEh, 0893h, 0880h, 0873h, 0860h, 0E27h, 0E12h
	dw	0DEAh, 0DDBh, 0DC6h, 0D6Fh, 0D20h, 0CB0h, 0C3Ch, 0C00h
R119	ends

O120	segment para public 'CODE'
O120	ends
R120	segment byte public 'CODE'
	dw	03ECh, 03D3h, 03A9h, 039Ch, 035Dh, 0323h, 0317h, 02FFh
	dw	02DBh, 02AFh, 029Ah, 028Bh, 026Bh, 0266h, 024Ah, 023Bh
	dw	022Ch, 020Eh, 0201h, 01FCh, 01D9h, 01D4h, 01C6h, 019Ah
	dw	0185h, 0169h, 0151h, 013Eh, 0131h, 012Ch, 010Ch, 0107h
	dw	00F4h, 00CAh, 006Ah, 005Bh, 004Ch, 0035h, 0029h, 001Dh
	dw	0010h, 07F7h, 07F0h, 07DEh, 0794h, 078Bh, 0749h, 0737h
	dw	072Bh, 071Ah, 06F3h, 06E9h, 06BDh, 0698h, 0677h, 0668h
	dw	065Ch, 0649h, 063Dh, 0611h, 05F5h, 05E5h, 05D0h, 0597h
	dw	0587h, 04F4h, 04EFh, 04E4h, 04BBh, 0487h, 0477h, 0460h
	dw	044Ch, 043Ah, 0435h, 0BD5h, 0BB8h, 0B96h, 0B5Eh, 0B34h
	dw	09C6h, 0942h, 0935h, 0FC2h, 0F8Ch, 0F36h, 0F27h, 0F0Ch
	dw	0EF2h, 0EE9h, 0EC1h, 0EBCh, 0EB7h, 0EB0h, 0EA5h, 0E35h
	dw	0E22h, 0E0Ah, 0DFFh, 0DDCh, 0DB4h, 0D95h, 0D73h, 0D37h
	dw	0D13h, 0CE8h, 0CCAh, 0CBBh, 0C88h, 0C4Eh, 0C0Dh, 13F4h
	dw	13E7h, 134Ch, 1336h, 131Ah, 130Ch, 1307h, 12CFh, 1266h
	dw	11ACh, 11A5h, 119Dh, 118Bh, 114Ch, 112Ch, 10D2h, 1099h
	dw	1074h, 1056h, 1047h, 1014h, 17C0h, 1794h, 178Fh, 1784h
	dw	175Ah, 174Dh, 1723h, 16EDh, 16DCh, 1607h, 15CFh, 15BDh
	dw	15B0h, 157Bh, 1528h, 14F9h, 14DEh, 14D2h, 14A9h, 1470h
	dw	1463h, 1BF5h, 1BD3h, 1BC6h, 1B15h, 1AF6h, 1AEAh, 1AD4h
	dw	1ACFh, 1ABFh, 1A81h, 1A7Ch, 1A6Eh, 1A58h, 1A53h, 1A4Ch
	dw	1A3Ch, 1A13h, 19E9h, 19D6h, 19C1h, 1973h, 1950h, 1928h
	dw	18D4h, 18C7h, 18BCh, 18AFh, 1899h, 1886h, 186Ch, 1821h
	dw	1812h, 1F3Eh, 1F0Eh, 1EE1h, 1ED1h, 1EBCh, 1E7Ah, 1E6Ah
	dw	1E37h, 1E18h, 1E0Ch, 1E04h, 1DE0h, 1DDBh, 1DCBh, 1DABh
	dw	1D9Eh, 1D46h, 1D21h, 1D12h, 1CD1h, 1CB4h, 1C95h, 1C76h
	dw	1C6Ch, 1C66h, 1C3Eh, 1C39h, 1C29h, 1C11h, 1C08h, 21B5h
	dw	218Fh, 217Fh, 215Dh, 2140h, 2124h, 20E6h, 2090h, 2073h
	dw	2048h, 2001h
R120	ends

O121	segment para public 'CODE'
O121	ends
R121	segment byte public 'CODE'
	dw	03C0h, 036Ah, 030Eh, 02D9h, 02ACh, 02A0h, 0293h, 027Eh
	dw	019Dh, 013Ah, 0114h, 00E2h, 00CBh, 00B2h, 00A7h, 009Ah
	dw	0081h, 0050h, 004Bh, 003Ah, 07F0h, 07E9h, 07E2h, 07DBh
	dw	07D4h, 07BAh, 07A5h, 079Eh, 077Eh, 0777h, 075Fh, 0705h
	dw	06EAh, 06BFh, 06B5h, 063Ah, 0613h, 060Eh, 05F7h, 05E0h
	dw	05D5h, 05C6h, 05BEh, 05A4h, 0593h, 0575h, 053Fh, 052Fh
	dw	0511h, 04F6h, 04A6h, 042Bh, 0B84h, 0B7Bh, 0B69h, 0B60h
	dw	0B42h, 0B27h, 0ACAh, 0A88h, 0A7Ah, 0A6Eh, 0A60h, 0991h
	dw	0986h, 0978h, 0966h, 0904h, 08E1h, 08BDh, 083Ah, 0815h
	dw	080Ah, 0C39h
R121	ends

O122	segment para public 'CODE'
O122	ends
R122	segment byte public 'CODE'
	dw	03C1h, 03B8h, 03A4h, 02E0h, 02D7h, 02C1h, 01C2h, 01B9h
	dw	007Bh, 0020h, 0018h, 0013h, 0006h, 075Bh, 0755h, 06E6h
	dw	069Eh, 067Dh, 063Eh, 0636h, 062Eh, 0627h, 05C3h, 055Eh
	dw	054Ch, 053Bh, 0531h, 0523h, 051Bh, 0514h, 048Fh, 0BE8h
	dw	0BE2h, 0BD5h, 0BCDh, 0BC7h, 0BC1h, 0BB7h, 0BB1h, 0BABh
	dw	0BA2h, 0B98h, 0B7Ah, 0B2Eh, 0B26h, 0B0Fh, 0B06h, 0B00h
	dw	0AF3h, 0ACAh, 0AC4h, 0AB7h, 0A89h, 0A83h, 0A76h, 0A6Bh
	dw	0A5Ah, 0A30h, 0A29h, 0A0Dh, 0A07h, 09FAh, 09AEh, 09A1h
	dw	0996h, 0955h, 094Ch, 0943h, 093Bh, 091Ah, 0914h, 090Eh
	dw	0900h, 08DCh, 08D6h, 08D0h, 08C7h, 0FE6h, 0F9Eh, 0F96h
	dw	0F48h, 0F3Eh, 0F25h, 0F1Dh, 0F14h, 0F0Fh, 0F07h, 0EEEh
	dw	0EC3h, 0EAFh, 0E9Bh, 0E8Eh, 0E87h, 0E5Bh, 0E0Ch, 0DFFh
	dw	0DF8h, 0DF2h, 0DBAh, 0DB1h, 0D9Bh, 0D93h, 0D83h, 0D61h
	dw	0D5Bh, 0D44h, 0CF0h, 0CCAh, 0CC4h, 0CB7h, 0CAFh, 0CA9h
	dw	0CA3h, 0C99h, 0C93h, 0C8Dh, 0C84h, 0C7Ah, 0C5Ah, 0C39h
	dw	0C31h, 0C29h, 0C23h, 0C16h, 0C0Eh, 13FAh, 13E5h, 13DEh
	dw	13D1h, 13B0h, 13A8h, 13A1h, 1399h, 138Ah, 131Ah, 12E3h
	dw	12DCh, 12A8h, 129Bh, 1282h, 125Dh, 1255h, 124Dh, 121Bh
	dw	1213h, 120Bh, 11EEh, 11E6h, 11DEh, 11D1h, 11C6h, 10C0h
	dw	10B7h, 17F8h, 17D5h, 17C5h, 17BFh, 1793h, 178Dh, 1780h
	dw	1772h, 172Ah, 1678h, 166Fh, 1642h, 156Ch, 1564h, 155Ch
	dw	1553h, 154Ah, 1539h, 152Ch, 151Fh, 1500h, 14F3h, 14EAh
	dw	14E4h, 14D7h, 1477h, 1451h, 1449h, 1441h, 1439h, 142Ch
	dw	1421h, 1416h, 1400h, 1B44h, 1AEDh, 1AE5h, 1ADDh, 1AD4h
	dw	1AB7h, 1A92h, 1A89h, 1A5Ch, 1A54h, 1A48h, 1A3Fh, 1A23h
	dw	1A18h, 1A0Dh, 19F4h, 19D3h, 19CDh, 19BEh, 1991h, 1983h
	dw	1903h, 18E7h, 18D9h, 18CCh, 18B5h, 1889h, 1881h, 1874h
	dw	186Ah, 185Dh, 1850h, 1845h, 1831h, 1820h, 1815h, 1808h
	dw	1FBBh, 1FB3h, 1F90h, 1F8Ah, 1F82h, 1F7Ch, 1F74h, 1F69h
	dw	1F60h, 1F4Bh, 1F18h, 1F0Fh, 1EFAh, 1E18h, 1E0Fh, 1DFCh
	dw	1D86h, 1D7Dh, 1D0Ch, 1D04h, 1CDCh, 1CD6h, 1CBEh, 1CB8h
	dw	1CABh, 1CA2h, 1C99h, 1C6Ch, 1C66h, 1C52h, 1C4Ah, 1C44h
	dw	1C37h, 1C2Eh, 1C25h, 2211h, 21D2h, 21CAh, 21C2h, 21BBh
	dw	2156h, 20F7h, 20EFh, 20E7h, 20E0h, 2082h
R122	ends
O123	segment para public 'CODE'
	db	0
O123	ends
G53801	segment byte public 'CODE'
G53801	ends

O124	segment para public 'CODE'
O124	ends
R124	segment byte public 'CODE'
	dw	013Bh, 0109h, 00CAh, 0087h
R124	ends
MARK_53970	segment para public 'CODE'
	db	0			; an overlay of one byte: a mark (bcc's OPTIONS.C)
MARK_53970	ends

O126	segment para public 'CODE'
O126	ends
R126	segment byte public 'CODE'
	dw	03EBh, 03C9h, 03B1h, 03A7h, 0375h, 0370h, 0362h, 034Fh
	dw	033Eh, 0328h, 0321h, 0311h, 030Ch, 02A1h, 0296h, 0259h
	dw	020Ah, 01FFh, 01BDh, 01B2h, 015Fh, 0154h, 0096h, 0091h
	dw	0088h, 007Fh, 0039h, 0026h, 0021h, 0013h, 07ECh, 07D6h
	dw	072Fh, 0708h, 06E8h, 06CBh, 06AEh, 0691h, 0674h, 0622h
	dw	0605h, 05E8h, 05CBh, 05AEh, 0591h, 0574h, 055Fh, 0542h
	dw	0525h, 051Ch, 04FCh, 04DAh, 04B9h, 048Eh, 0473h, 0452h
	dw	0448h, 042Bh, 040Fh, 0402h, 08F6h, 089Eh, 0885h, 0877h
	dw	0860h, 0852h, 084Dh, 0848h
R126	ends

O127	segment para public 'CODE'
O127	ends
R127	segment byte public 'CODE'
	dw	03E1h, 037Fh, 0354h, 032Ch, 02FFh, 02EAh, 02D5h, 02A0h
	dw	028Bh, 0274h, 025Ah, 023Fh, 0224h, 0209h, 01EEh, 01D3h
	dw	01ADh, 01A0h, 019Bh, 0110h, 00CAh, 007Dh, 006Ah, 0040h
	dw	0039h, 001Eh, 07EBh, 07C7h, 079Bh, 077Eh, 076Bh, 0760h
	dw	0712h, 06F5h, 06E3h, 0697h, 068Ch, 0651h, 062Eh, 061Ch
	dw	060Bh, 05DBh, 05BAh, 0577h, 054Eh, 048Bh, 0469h, 0413h
	dw	0BF4h, 0BB5h, 0B71h, 0B51h, 0ACBh, 0A5Fh, 09F8h, 09D2h
	dw	098Ch, 0973h, 0957h, 094Eh, 092Ch, 090Fh, 0904h, 0839h
	dw	0820h, 0817h, 0FB5h, 0F9Fh, 0F90h, 0F63h, 0F2Ch, 0F0Ah
	dw	0EB5h, 0E9Ah, 0E90h, 0E76h, 0E35h, 0DF9h, 0DB5h, 0D96h
	dw	0D7Bh, 0D5Dh, 0D54h, 0D37h, 0D00h, 0CD4h, 0CB9h, 0CA8h
	dw	0C84h, 0C65h, 0C28h, 13E4h, 1397h, 138Ch, 1363h, 1318h
	dw	1311h, 11EDh, 11D0h, 11B1h, 1183h, 1158h, 1099h, 1080h
	dw	1073h, 1040h, 17F3h, 178Eh, 175Bh, 1730h, 1729h, 16FFh
	dw	1697h, 167Ah, 1633h, 1628h, 15ABh, 15A0h, 154Ch, 14E0h
	dw	147Eh, 1456h, 142Eh, 1BD8h, 1BAAh, 1B8Dh, 1B72h, 1B59h
	dw	1B2Dh, 1B22h, 1AFFh, 1AF4h, 1AAAh, 1A9Fh, 1A88h, 1A70h
	dw	1A65h, 1A3Ah, 19ADh, 1996h, 198Ch, 197Dh, 193Ch, 18D3h
	dw	18C6h, 1857h, 1FBCh, 1F7Dh, 1F72h, 1F39h, 1F2Eh, 1EF6h
	dw	1ED5h, 1EA4h, 1E76h, 1E64h, 1E44h, 1DEAh, 1D64h, 1CEDh
	dw	1CE2h, 1CB1h, 1C53h, 1C2Dh, 1C18h, 2339h, 230Ah, 22CBh
	dw	22B2h, 2290h, 2281h, 2260h, 2243h, 21E2h, 21B0h, 218Eh
	dw	20FFh, 20BCh, 2097h, 2083h, 2051h, 2037h, 27F6h, 27ADh
	dw	2769h, 2757h, 274Fh, 2744h, 272Ch, 271Bh, 26CEh, 26BFh
	dw	2662h, 254Dh, 240Fh, 2B90h, 2B69h, 2B62h, 2B55h, 2AE9h
	dw	2AD6h, 2AC2h, 2AB1h, 2A6Bh, 2A5Dh, 2A2Bh, 2A1Fh, 2958h
	dw	28B8h, 2850h, 2828h, 2822h, 2809h
	db	39 dup (0)		; zeros up to the next overlay
R127	ends

O128	segment para public 'CODE'
O128	ends
R128	segment byte public 'CODE'
	dw	03C6h, 038Ch, 0352h, 0318h, 01DEh, 0183h, 0165h, 0133h
	dw	00F6h, 002Eh, 07EDh, 07DCh, 07A9h, 078Bh, 074Eh, 0734h
	dw	0700h, 06FAh, 06ABh, 067Ch, 0654h, 05FDh, 05DFh, 057Bh
	dw	0545h, 053Fh, 0521h, 04D8h, 048Fh, 0455h, 041Bh, 0BEDh
	dw	0BD9h, 0BB6h, 0BABh, 0B6Bh, 0B1Dh, 0AE7h, 0AB7h, 0AA3h
	dw	0A75h, 0A3Ah, 0A12h, 09E6h, 0964h, 0925h, 090Eh, 08FFh
	dw	08ECh, 08D0h, 08C0h, 08B8h, 08A0h, 0884h, 0864h, 0833h
	dw	0814h, 0FECh, 0FCCh, 0FC1h, 0F98h, 0F56h, 0F23h, 0F0Dh
	dw	0ED6h, 0EADh, 0E8Ah, 0E4Bh, 0E11h, 0DF3h, 0DB9h, 0DAAh
	dw	0DA3h, 0D86h, 0D66h, 0D56h, 0D39h, 0D28h, 0CDCh, 0CD1h
	dw	0CBAh, 0C91h, 0C6Bh, 0C60h, 0C34h, 13EBh, 13D2h, 13C5h
	dw	13AEh, 13A1h, 1372h, 1333h, 1308h, 1264h, 1258h, 11ECh
	dw	11ACh, 1154h, 1136h, 17FBh, 175Ah, 1687h, 166Ch, 1660h
	dw	1652h, 1647h, 15F6h, 15CFh, 1505h, 147Ch, 13FFh, 1BDDh
	dw	1B27h, 1A04h, 19C5h, 19BDh, 196Eh, 1958h, 193Bh, 191Fh
	dw	18FDh, 18EEh, 180Fh, 1FBEh, 1F69h, 1EF3h, 1EB4h, 1E30h
	dw	1D34h, 1CC3h, 1CA4h, 1C5Ah, 1C4Eh, 23D7h, 23CAh, 2367h
	dw	21DDh, 2194h, 2168h, 2152h, 208Dh, 2024h, 27E5h, 27CEh
	dw	27C6h, 2786h, 2779h, 273Fh, 270Eh, 26B3h, 2696h, 268Bh
	dw	261Eh, 25E6h, 25A7h, 255Bh, 24FFh, 24DDh, 249Ch, 248Fh
	dw	2440h, 2418h, 2BD5h, 2B98h, 2B76h, 2AD7h, 29BFh, 2994h
	dw	289Eh, 2E83h, 2E71h, 2E61h, 2E39h, 2E23h, 2E0Ah, 2D15h
	dw	2D0Ah, 2C8Eh, 2C5Bh, 2C27h
	db	85 dup (0)		; zeros up to the next overlay
R128	ends

O129	segment para public 'CODE'
O129	ends
R129	segment byte public 'CODE'
	dw	003Eh, 002Ah, 001Dh, 000Ah
R129	ends

O130	segment para public 'CODE'
O130	ends
R130	segment byte public 'CODE'
	dw	02FAh, 0179h, 015Dh, 00E4h, 00C8h, 0733h, 0645h, 0616h
	dw	05D1h, 0BE0h, 0BBAh, 0BA9h, 0B98h, 0B87h, 0AECh, 0A90h
	dw	0A71h, 099Eh, 096Bh, 0937h, 0924h, 08F6h, 0E3Ah, 0E23h
	dw	0DFDh, 0DE6h, 0DCCh, 0DA7h, 0D8Dh, 0D73h, 0D4Eh, 0D34h
	dw	0D08h, 11AEh, 1773h, 16DBh, 161Fh, 183Ah
	db	26 dup (0)		; zeros up to the next overlay
R130	ends

O131	segment para public 'CODE'
O131	ends
R131	segment byte public 'CODE'
	dw	03D7h, 03C1h, 037Bh, 0370h, 0360h, 02E4h, 02D9h, 02C9h
	dw	0027h, 0014h, 07E0h, 07D5h, 0767h, 075Ch, 06D0h, 06BDh
	dw	068Dh, 0682h, 0672h, 052Ah, 0517h, 0451h, 043Eh, 0BF9h
	dw	0B37h, 09D5h, 0888h, 087Dh, 085Dh, 0852h, 0833h, 0828h
	dw	0D5Eh, 0D53h, 0CE0h, 0C96h, 0C56h
R131	ends

O132	segment para public 'CODE'
O132	ends
R132	segment byte public 'CODE'
	dw	03EEh, 03E2h, 03CFh, 03BEh, 03AAh, 03A0h, 038Bh, 036Fh
	dw	0361h, 0340h, 02EEh, 02DDh, 02A1h, 0270h, 0257h, 024Eh
	dw	01C1h, 01A6h, 0191h, 013Bh, 0131h, 0123h, 0107h, 00E3h
	dw	00A8h, 00A2h, 0089h, 0073h, 006Eh, 005Ah, 0040h, 002Dh
	dw	0027h, 07D8h, 07CAh, 07A8h, 0772h, 0746h, 0718h, 06F3h
	dw	06D4h, 06A2h, 067Eh, 065Ch, 0649h, 0633h, 061Eh, 0610h
	dw	05F4h, 05E0h, 05C7h, 05B7h, 05AFh, 0589h, 0548h, 052Fh
	dw	050Ch, 04E4h, 04B3h, 046Ah, 045Bh, 044Fh, 044Ah, 042Eh
	dw	041Ah, 0BF6h, 0BD0h, 0BC1h, 0BA2h, 0B8Ah, 0B82h, 0B62h
	dw	0B46h, 0B32h, 0B05h, 0AEEh, 0AD2h, 0ABCh, 0A7Ah, 0A6Bh
	dw	0A62h, 0A45h, 0A29h, 0A15h, 09EDh, 09D9h, 09BCh, 0981h
	dw	096Eh, 0962h, 095Ah, 0926h, 08E2h, 08D2h, 08BCh, 08A6h
	dw	088Fh, 0859h, 083Ah, 080Bh, 0FF2h, 0FA3h, 0F80h, 0F6Dh
	dw	0F1Dh, 0EFAh, 0EE7h, 0EABh, 0E8Fh, 0E6Fh, 0E5Bh, 0DEAh
	dw	0DDFh, 0DC9h, 0DB6h, 0DA0h, 0D7Ah, 0D4Eh, 0D45h, 0D29h
	dw	0D15h, 0CEBh, 0CB9h, 0CA3h, 0C7Ch, 0C30h, 0C09h, 13C2h
	dw	13BAh, 139Dh, 135Dh, 1305h, 12EFh, 12DCh, 12C6h, 12B4h
	dw	129Dh, 1272h, 1267h, 123Ch, 1234h, 1202h, 11EBh, 11C1h
	dw	11AEh, 116Bh, 1163h, 1141h, 112Bh, 1117h, 10DFh, 10CCh
	dw	10A2h, 108Dh, 105Ch, 1040h, 102Eh, 1020h, 1000h, 1653h
	dw	15BCh, 14BCh, 14B2h, 148Bh, 1478h, 143Bh, 1433h, 1417h
	dw	1404h
	db	31 dup (0)		; zeros up to the next overlay
R132	ends

O133	segment para public 'CODE'
O133	ends
R133	segment byte public 'CODE'
	dw	039Ch, 034Ch, 02C7h, 025Ch, 023Eh, 01F7h, 0189h, 0117h
	dw	00A8h, 0038h, 0653h, 0647h, 062Fh, 0617h, 0606h, 05EEh
	dw	05DFh, 0552h, 0545h, 0534h, 0523h, 0514h, 04FCh, 0F79h
	dw	0D62h, 0D4Ch
	db	19 dup (0)		; zeros up to the next overlay
R133	ends

O134	segment para public 'CODE'
O134	ends
R134	segment byte public 'CODE'
	dw	03C9h, 03A8h, 0391h, 035Ah, 033Ch, 031Eh, 02E3h, 02B7h
	dw	027Fh, 0266h, 0254h, 0225h, 0214h, 01FBh, 01AFh, 0193h
	dw	0176h, 0159h, 013Ch, 0124h, 010Fh, 07B6h, 0763h, 0741h
	dw	0731h, 0714h, 06EDh, 067Ah, 062Fh, 0622h, 0605h, 05BFh
	dw	05A4h, 057Bh, 054Ch, 0524h, 050Eh, 04F6h, 04C2h, 049Ch
	dw	042Dh, 0403h, 0BC7h, 0BAAh, 0B38h, 0A74h, 09F6h, 0979h
	dw	0933h, 091Ch, 08FAh, 08E3h, 08ACh, 0886h, 0869h, 0851h
	dw	0833h, 081Bh, 0805h, 0D26h, 0C72h
	db	16 dup (0)		; zeros up to the next overlay
R134	ends

O135	segment para public 'CODE'
O135	ends
R135	segment byte public 'CODE'
	db	16 dup (0)		; zeros up to the next overlay
R135	ends

O136	segment para public 'CODE'
O136	ends
R136	segment byte public 'CODE'
	dw	02BDh, 027Fh, 0274h, 0223h, 01D3h, 01C0h, 0181h, 016Eh
	dw	0131h, 011Eh, 00F0h, 00DDh, 00A0h, 008Dh, 007Dh, 0069h
	dw	0054h, 003Eh, 07C9h, 07A8h, 0790h, 0767h, 0737h, 050Ah
	dw	0978h, 096Dh, 0908h, 080Fh, 0805h
R136	ends

O137	segment para public 'CODE'
O137	ends
R137	segment byte public 'CODE'
	dw	03FDh, 03EAh, 037Fh, 0377h, 0369h, 0360h, 0357h, 0327h
	dw	031Fh, 02EBh, 02DBh, 02D2h, 02B5h, 02ADh, 02A5h, 0292h
	dw	0289h, 025Dh, 0233h, 021Ah, 0207h, 01FFh, 01F5h, 01F0h
	dw	01CAh, 01C5h, 01B1h, 019Ch, 0193h, 0183h, 0173h, 016Bh
	dw	0161h, 014Ah, 0140h, 0138h, 0130h, 0126h, 011Eh, 00DCh
	dw	00B9h, 0091h, 007Dh, 0078h, 001Ah, 07F9h, 07E8h, 07CEh
	dw	07BDh, 07A8h, 079Fh, 0796h, 078Eh, 0769h, 075Eh, 0753h
	dw	0746h, 073Dh, 05F8h, 05D9h, 05D1h, 05ACh, 05A3h, 059Eh
	dw	0552h, 054Ah, 0522h, 0519h, 0514h, 04CFh, 04C6h, 04C1h
	dw	049Dh, 0494h, 0455h, 044Dh, 0445h, 0432h, 0429h, 0BCCh
	dw	0BBFh, 0BB2h, 0B93h, 0B86h, 0B7Dh, 0B05h, 0AEFh, 0AA8h
	dw	0A70h, 0A53h, 0A4Ah, 0A45h, 0A38h, 0A26h, 0A1Eh, 0A16h
	dw	09DDh, 09D4h, 0996h, 0983h, 096Bh, 0955h, 094Ch, 0947h
	dw	093Ah, 0928h, 091Fh, 08E9h, 08E1h, 08CAh, 08C1h, 08B0h
	dw	0888h, 0877h, 086Bh, 085Ah, 084Dh, 083Ch, 0831h, 0820h
	dw	0816h, 0FBBh, 0FB2h, 0F4Fh, 0F33h, 0F25h, 0F18h, 0F0Eh
	dw	0F00h, 0EEAh, 0EDDh, 0ED3h, 0EC5h, 0EAEh, 0EA1h, 0E94h
	dw	0E75h, 0E68h, 0E42h, 0E1Ah, 0E11h, 0E0Ch, 0D92h, 0D89h
	dw	0CFDh, 0CF5h, 0CEDh, 0CE4h, 0CDBh, 0CC3h, 0CB2h, 0CA3h
	dw	0C9Bh, 0C7Eh, 0C6Bh, 0C63h, 0C40h, 0C3Ah, 0C28h, 0C0Bh
	dw	1359h, 134Fh, 1329h, 1310h, 1308h, 12E5h, 12DCh, 12D7h
	dw	128Dh, 1285h, 1261h, 1258h, 1253h, 1213h, 120Ah, 1205h
	dw	11E4h, 11DBh, 11B4h, 11ACh, 116Fh, 1155h, 114Ch, 1132h
	dw	112Ah, 1110h, 1107h, 10C7h, 10BFh, 10B7h, 10AEh, 1090h
	dw	107Bh, 106Eh, 1066h, 104Fh, 1018h, 100Fh, 100Ah
	db	17 dup (0)		; zeros up to the next overlay
R137	ends
MARK_62260	segment para public 'CODE'
	db	0			; an overlay of one byte: a mark (bcc's OPTIONS.C)
MARK_62260	ends

O139	segment para public 'CODE'
O139	ends
R139	segment byte public 'CODE'
	dw	0196h, 018Dh, 0184h, 017Bh, 0172h, 0167h, 0155h, 014Ah
	dw	012Fh, 0112h, 00F7h, 00DCh, 00C1h, 00A6h, 0089h, 006Ch
	dw	004Fh, 0032h, 0025h, 001Ch, 0012h
R139	ends

O140	segment para public 'CODE'
O140	ends
R140	segment byte public 'CODE'
	dw	01F5h, 01E8h, 01B9h, 01A2h, 0187h, 016Ah, 014Fh, 0134h
	dw	0119h, 00FEh, 00E3h, 00C8h, 00ADh, 0090h, 0073h, 0056h
	dw	0039h, 001Ch
	db	17 dup (0)		; zeros up to the next overlay
R140	ends

O142	segment para public 'CODE'
O142	ends
R142	segment byte public 'CODE'
	dw	0374h, 0294h, 0289h, 0274h, 0261h, 0257h, 0240h, 022Eh
	dw	0210h, 0208h, 0200h, 01F6h, 01ECh, 01E3h, 01D7h, 01C5h
	dw	01B0h, 01A7h, 0196h, 018Dh, 0170h, 0158h, 0150h, 0148h
	dw	0130h, 00D3h, 00BEh, 006Dh, 0018h, 079Dh, 0485h, 0475h
	dw	0A9Fh, 092Ch
	db	24 dup (0)		; zeros up to the next overlay
R142	ends

O144	segment para public 'CODE'
O144	ends
R144	segment byte public 'CODE'
	dw	0384h, 0221h, 0217h, 00FFh, 0060h, 059Dh, 0572h, 0568h
	dw	0501h, 04DAh, 0863h, 0855h, 0D7Dh, 0CE5h, 0C8Ch, 0C09h
R144	ends

O145	segment para public 'CODE'
O145	ends
R145	segment byte public 'CODE'
	dw	0373h, 02A7h, 027Ch, 0225h, 0212h, 00FFh, 00ECh, 00C5h
	dw	00A3h, 0048h, 0027h, 06C5h, 06C0h, 065Eh, 061Dh, 05B9h
	dw	0581h, 0522h, 04C8h, 0439h
	db	21 dup (0)		; zeros up to the next overlay
R145	ends

O146	segment para public 'CODE'
O146	ends
R146	segment byte public 'CODE'
	dw	03FEh, 02FBh, 02F6h, 0246h, 022Fh, 020Ah, 0112h, 00F4h
	dw	006Fh, 004Bh, 0023h, 0010h, 0756h, 0722h, 06FDh, 0687h
	dw	0672h, 0652h, 060Ch, 05AFh, 0531h, 050Ch, 0475h, 043Ch
	dw	041Eh, 0AB9h, 090Fh, 08E4h, 0EDCh, 0E93h
	db	38 dup (0)		; zeros up to the next overlay
R146	ends

O147	segment para public 'CODE'
O147	ends
R147	segment byte public 'CODE'
	dw	01B4h, 01A4h, 0160h, 0150h, 011Fh, 00FBh, 00EBh, 0026h
	dw	0016h
R147	ends

O148	segment para public 'CODE'
O148	ends
R148	segment byte public 'CODE'
	dw	03EDh, 03BEh, 0396h, 0349h, 0339h, 02B4h, 01F2h, 0102h
	dw	00C4h, 0018h, 07F6h, 07E3h, 07DBh, 072Ah, 0715h, 0702h
	dw	06DDh, 06CAh, 06AEh, 069Ah, 0688h, 0670h, 064Dh, 04E4h
	dw	04BCh, 0498h, 0486h, 0477h, 0461h, 044Fh, 0427h, 0415h
	dw	0B99h, 0B84h, 0B5Bh, 0AF0h, 0AB5h, 0A89h, 0A3Dh, 09CDh
	dw	09C7h, 098Ah, 096Fh, 0957h, 0948h, 0943h, 093Ah, 090Fh
	dw	08F4h, 08C5h, 08C0h, 08B7h, 08B1h, 08A2h, 0877h, 085Ch
	dw	082Dh, 0828h, 081Ch, 0FADh, 0F08h, 0EFDh, 0EE1h, 0EC9h
	dw	0EC4h, 0EA2h, 0E81h, 0E49h, 0E18h, 0E03h, 0D37h, 0CEBh
	dw	0C82h, 0C7Ch, 0C4Dh, 0C38h, 0C10h, 13FAh, 13F2h, 13E2h
	dw	13B5h, 1399h, 11BDh, 10E8h, 10D6h, 1097h, 1046h, 102Ah
	dw	17FEh, 17F0h, 1711h, 16F4h, 16EEh, 16D5h, 16C3h, 16A0h
	dw	168Eh, 166Dh, 162Eh, 1610h, 160Ah, 15ECh, 1594h, 1584h
	dw	1559h, 1554h, 153Ch, 1523h, 1510h, 14F6h, 14E3h, 14CFh
	dw	14ABh, 145Ah, 1455h, 143Bh, 1428h, 1413h, 1BEDh, 1BC6h
	dw	1BB4h, 1BA2h, 1B90h, 1B6Ch, 1B4Dh, 1B3Bh, 1B26h, 1B07h
	dw	1AF8h, 1AEFh, 1AD4h, 1AC2h, 1AADh, 1A98h, 1A83h, 1A74h
	dw	1A6Bh, 1A44h, 19B3h, 1963h, 1954h, 194Eh, 193Ah, 1920h
	dw	191Ah, 1906h, 18B9h, 18B3h, 1827h, 1FBFh, 1F8Bh, 1F70h
	dw	1F5Bh, 1EDEh, 1ECCh, 1EA2h, 1E90h, 1E7Eh, 1E57h, 1E45h
	dw	1E33h, 1E21h, 1DFDh, 1DDEh, 1DCCh, 1DB7h, 1D98h, 1D89h
	dw	1D80h, 1D65h, 1D53h, 1D3Eh, 1D29h, 1D14h, 1D05h, 1CF7h
	dw	1CD5h, 1C4Dh, 1C3Bh, 1C11h, 1BFFh, 223Eh, 2229h, 2217h
	dw	2208h, 216Ch, 2147h, 210Fh, 20FAh, 20D4h, 20C5h, 207Fh
	dw	206Ah, 2055h
	db	27 dup (0)		; zeros up to the next overlay
R148	ends

O149	segment para public 'CODE'
O149	ends
R149	segment byte public 'CODE'
	dw	0018h
	db	25 dup (0)		; zeros up to the next overlay
R149	ends

O151	segment para public 'CODE'
O151	ends
R151	segment byte public 'CODE'
	dw	0117h, 0112h, 010Dh, 0108h, 0103h, 00F8h, 00F3h, 00EEh
	dw	00E5h, 00D2h, 0081h, 007Ch, 0070h, 006Bh, 005Fh, 0056h
	dw	0051h, 0049h, 0041h, 0035h, 0030h, 001Fh, 001Ah, 0015h
	dw	0148h
R151	ends

O152	segment para public 'CODE'
O152	ends
R152	segment byte public 'CODE'
	dw	03EDh, 03CFh, 03CAh, 03A2h, 039Ch, 037Fh, 0379h, 0359h
	dw	0353h, 0341h, 0324h, 030Fh, 02E6h, 02E0h, 02C4h, 02BEh
	dw	02AAh, 028Dh, 0286h, 0246h, 0237h, 0231h, 0218h, 0203h
	dw	01E7h, 01D2h, 01C0h, 01B8h, 0161h, 013Ch, 00E0h, 00C5h
	dw	009Eh, 07F1h, 07C3h, 07ABh, 07A2h, 0765h, 075Dh, 0730h
	dw	072Ah, 0706h, 06FEh, 06D1h, 069Eh, 0683h, 066Fh, 060Ch
	dw	05FEh, 05D3h, 05C2h, 0594h, 058Eh, 056Dh, 0568h, 0543h
	dw	053Dh, 051Dh, 0515h, 04C2h, 04B1h, 04A8h, 0492h, 0462h
	dw	0443h, 0435h, 0410h, 040Ah, 0ACFh, 0A80h, 09D9h, 09D4h
	dw	098Ah, 0985h, 0957h, 0942h, 091Dh, 090Ah, 08F2h, 08DDh
	dw	08BAh, 088Fh, 0874h, 085Fh, 084Ah, 0832h
R152	ends

O153	segment para public 'CODE'
O153	ends
R153	segment byte public 'CODE'
	dw	03FEh, 03EDh, 03C9h, 03B7h, 03ADh, 03A7h, 0380h, 0302h
	dw	02F8h, 02F0h, 02E8h, 02DFh, 02C0h, 0135h, 0045h, 077Eh
	dw	0764h, 0757h, 074Ch, 0744h, 073Ch, 0730h, 071Dh, 0703h
	dw	06B3h, 0660h, 05BBh, 0526h, 050Bh, 0501h, 04F4h, 04E4h
	dw	04DAh, 04CAh, 04C2h, 04B9h, 04A0h, 0496h, 048Dh, 0483h
	dw	0476h, 046Bh, 0458h, 0445h, 0434h, 042Ch, 0BE3h, 0BA9h
	dw	0B3Dh, 0B0Ch, 0AFEh, 0AF0h, 0AE2h, 0AD4h, 0AC6h, 0AB8h
	dw	0AAAh, 0A9Ch, 0A8Eh, 0A80h, 0A72h, 0A64h, 0A31h, 0A1Ch
	dw	09A2h, 092Fh, 0904h, 0CDAh, 0C8Eh
	db	27 dup (0)		; zeros up to the next overlay
R153	ends

O154	segment para public 'CODE'
O154	ends
G6A271	segment byte public 'CODE'
G6A271	ends

O155	segment para public 'CODE'
O155	ends
R155	segment byte public 'CODE'
	db	19 dup (0)		; zeros up to the next overlay
R155	ends

O156	segment para public 'CODE'
O156	ends
R156	segment byte public 'CODE'
	dw	03FDh, 0239h, 0011h, 052Fh, 0410h
R156	ends

O157	segment para public 'CODE'
O157	ends
R157	segment byte public 'CODE'
	dw	03C0h, 02C8h, 0288h, 0202h, 00CEh, 00A6h, 0086h, 0053h
	dw	06DDh, 06A7h, 061Bh, 0604h, 0580h, 0562h, 051Fh, 04C4h
	dw	0B5Bh, 0F13h, 0EBEh, 0E1Eh, 0CF5h, 0CE0h, 1156h, 107Fh
	dw	1574h, 146Dh
R157	ends

O158	segment para public 'CODE'
O158	ends
R158	segment byte public 'CODE'
	dw	03F1h, 03E7h, 03C1h, 039Ch, 0388h, 0363h, 0310h, 02F5h
	dw	02E1h, 02CDh, 02BBh, 02AAh, 0294h, 0275h, 0250h, 023Fh
	dw	0229h, 021Ah, 01F3h, 01C6h, 01B4h, 0192h, 0183h, 0167h
	dw	0158h, 013Ah, 0123h, 0114h, 010Bh, 00EDh, 00CAh, 009Dh
	dw	07EAh, 070Bh, 06EEh, 06A5h, 064Ah, 04DDh, 04BDh, 04AFh
	dw	049Fh, 0486h, 047Ch, 045Dh, 0447h, 0424h, 09F8h, 09EDh
	dw	09A7h, 0973h, 0965h, 0952h, 0945h, 092Fh
R158	ends

O159	segment para public 'CODE'
O159	ends
R159	segment byte public 'CODE'
	dw	03FCh, 03E3h, 0330h, 0320h, 0309h, 02FAh, 02DCh, 02D0h
	dw	02C4h, 02B8h, 02ACh, 02A0h, 0294h, 0288h, 027Ch, 0270h
	dw	022Ch, 0224h, 020Ah, 0202h, 01C2h, 01A9h, 0187h, 016Eh
	dw	0153h, 0141h, 0126h, 010Eh, 00D3h, 00BFh, 0078h, 0069h
	dw	005Dh, 07F0h, 07D2h, 07C6h, 07BAh, 07AEh, 07A2h, 0796h
	dw	078Ah, 077Eh, 0772h, 0766h, 072Ah, 0713h, 06E8h, 06D2h
	dw	06C6h, 06BAh, 06AEh, 06A2h, 0696h, 068Ah, 067Eh, 0672h
	dw	05C4h, 05BCh, 059Ah, 0583h, 0562h, 0556h, 0504h, 04F0h
	dw	04C7h, 04BEh, 048Ah, 047Eh, 0472h, 0466h, 045Ah, 044Eh
	dw	0442h, 0436h, 042Ah, 041Eh, 0412h, 0BF1h, 0BE5h, 0BD9h
	dw	0BCDh, 0BC1h, 0BB5h, 0BA9h, 0B9Dh, 0B91h, 0B85h, 0B79h
	dw	0B63h, 0B4Ah, 0AD4h, 0AC8h, 0ABCh, 0AB0h, 0AA4h, 0A98h
	dw	0A8Ch, 0A80h, 0A71h, 0A11h, 09FBh, 09EFh, 09DEh, 0990h
	dw	098Bh, 0973h, 0967h, 0951h, 0938h, 0918h, 08FFh, 08DDh
	dw	08C6h, 08B7h, 08ABh, 0816h, 07FFh, 0D07h, 0CFFh, 0CCBh
	dw	0C8Fh, 0C74h, 0C60h, 0C4Ch, 0C2Eh, 0C25h, 1197h, 1178h
	dw	1141h, 1122h, 1113h, 10B6h, 10ADh, 10A3h, 1086h, 105Dh
R159	ends

O160	segment para public 'CODE'
O160	ends
R160	segment byte public 'CODE'
	dw	00FFh, 007Ah, 0010h
	db	17 dup (0)		; zeros up to the next overlay
R160	ends

O161	segment para public 'CODE'
O161	ends
R161	segment byte public 'CODE'
	dw	03BFh, 02DBh, 02C0h, 02A3h, 0210h, 0070h, 002Bh, 059Dh
R161	ends

O162	segment para public 'CODE'
O162	ends
R162	segment byte public 'CODE'
	dw	03FBh, 03DFh, 03D3h, 03C7h, 03A5h, 035Bh, 0137h, 004Fh
	dw	002Ch, 07DAh, 07B2h, 0798h, 0776h, 0742h, 0720h, 06FBh
	dw	06D7h, 06B2h, 0698h, 067Fh, 0665h, 0628h, 05E7h, 0555h
	dw	0524h, 050Ah, 04CFh, 049Eh, 0472h, 0447h, 0430h, 041Eh
	dw	0407h, 0BE4h, 0BBCh, 0BAAh, 0B89h, 0B4Ah, 0B30h, 0B08h
	dw	0AA9h, 0A95h, 0A84h, 0A6Ch, 0A39h, 0A20h, 09D5h, 099Ah
	dw	096Bh, 0941h, 08DAh, 08ABh, 088Fh, 087Fh, 086Ah, 0834h
	dw	0FC7h, 0F91h, 0F6Eh, 0F4Ah, 0F26h, 0F05h, 0ED8h, 0E9Ch
	dw	0E8Dh, 0E5Eh, 0E40h, 0E20h, 0D26h, 0CD0h, 0CBFh, 0C9Dh
	dw	0C6Bh, 0C5Ah, 0C19h, 0C07h, 11CBh, 11B4h, 1192h, 1166h
	dw	114Bh, 110Fh, 1094h, 107Bh, 1045h
R162	ends
MARK_70A50	segment para public 'CODE'
	db	0			; an overlay of one byte: a mark (bcc's OPTIONS.C)
MARK_70A50	ends
MARK_70A60	segment para public 'CODE'
	db	0			; an overlay of one byte: a mark (bcc's OPTIONS.C)
MARK_70A60	ends

O165	segment para public 'CODE'
O165	ends
R165	segment byte public 'CODE'
	dw	03C6h, 0395h, 038Dh, 0375h, 0363h, 035Ch, 0232h, 015Bh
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
R165	ends

O166	segment para public 'CODE'
O166	ends
R166	segment byte public 'CODE'
	dw	03F2h, 0244h, 023Eh, 0222h, 0205h, 01FFh, 01EDh, 01E1h
	dw	01C3h, 01B8h, 012Fh, 00B6h, 0056h, 07F9h, 07E3h, 076Fh
	dw	0761h, 0717h, 070Dh, 0707h, 06FCh, 06F3h, 06E3h, 06DDh
	dw	06CDh, 06BDh, 06AFh, 06A9h, 068Eh, 0684h, 066Bh, 0660h
	dw	0656h, 0650h, 0642h, 05D7h, 05C9h, 058Bh, 0585h, 057Ch
	dw	055Ah, 054Bh, 0545h, 053Eh, 052Dh, 0527h, 0521h, 0513h
	dw	04ECh, 0491h, 048Bh, 0482h, 0460h, 0451h, 044Bh, 0442h
	dw	0430h, 042Ah, 0424h, 0414h, 0BB4h, 0BAAh, 0B95h, 0B8Fh
	dw	0B89h, 0B80h, 0B6Ch, 0B60h, 0B37h, 0B21h, 0AFAh, 0ACEh
	dw	0A2Ah, 0A09h, 09DBh, 0985h, 096Fh, 095Ah, 0950h, 0940h
	dw	0939h, 0929h, 0919h, 090Eh, 0906h, 0900h, 08ECh, 08E0h
	dw	08AFh, 0873h, 086Bh, 0814h, 0808h, 07FFh
R166	ends

O167	segment para public 'CODE'
O167	ends
R167	segment byte public 'CODE'
	dw	03D7h, 0390h, 0359h, 0353h, 034Dh, 0342h, 033Ah, 032Eh
	dw	031Eh, 0317h, 030Ch, 0306h, 02F5h, 02DFh, 02D1h, 0261h
	dw	0225h, 01F2h, 01ECh, 01E3h, 01ACh, 0166h, 010Fh, 00C9h
	dw	008Eh, 007Eh, 0061h, 0054h, 07FDh, 07F7h, 07EAh, 07CEh
	dw	07C8h, 07B4h, 07AEh, 0781h, 077Bh, 0764h, 06BCh, 06B6h
	dw	069Fh, 0699h, 0693h, 0668h, 0656h, 064Bh, 0639h, 062Fh
	dw	0620h, 060Eh, 0603h, 05F4h, 05E2h, 05ACh, 058Ah, 053Dh
	dw	052Ch, 0515h, 050Fh, 0509h, 04FEh, 04F6h, 04EAh, 04DAh
	dw	04D3h, 04C8h, 04C2h, 04B1h, 04ABh, 0498h, 048Ah, 0462h
	dw	0BB9h, 0BA5h, 0B86h, 0B51h, 0B4Bh, 0B45h, 0B36h, 0B30h
	dw	0B22h, 0B1Ch, 0B11h, 0B0Bh, 0AFDh, 0AF6h, 0AE6h, 0AD4h
	dw	0ABFh, 0A89h, 0A53h, 0A4Dh, 0A47h, 0A38h, 0A32h, 0A0Eh
	dw	0A08h, 09FEh, 0960h, 0954h, 0948h, 092Fh, 091Dh, 0912h
	dw	0900h, 08F6h, 08B6h, 08A1h, 0865h, 083Dh, 0803h, 0C03h
R167	ends

O168	segment para public 'CODE'
O168	ends
R168	segment byte public 'CODE'
	dw	03F5h, 03E1h, 03A3h, 022Ah, 021Ah, 01D1h, 01CAh, 01C0h
	dw	014Bh, 0133h, 005Bh, 04EBh, 0425h, 0411h
R168	ends

O169	segment para public 'CODE'
O169	ends
R169	segment byte public 'CODE'
	dw	03FEh, 03B9h, 03AFh, 03A4h, 039Bh, 0386h, 037Dh, 0376h
	dw	0369h, 030Ah, 0300h, 02E8h, 02DEh, 02D5h, 02A3h, 028Bh
	dw	01FFh, 01F5h, 01E8h, 01BCh, 01ADh, 0173h, 013Dh, 012Fh
	dw	0122h, 00E2h, 0053h, 0033h, 0028h, 0010h, 04C3h, 04B8h
	dw	0489h, 0483h, 0455h, 0426h, 0419h, 0410h
R169	ends

O170	segment para public 'CODE'
O170	ends
R170	segment byte public 'CODE'
	dw	03FEh, 03A8h, 0380h, 036Ch, 0348h, 033Bh, 032Eh, 0328h
	dw	0308h, 02CFh, 02C4h, 029Ah, 0286h, 0272h, 0256h, 0239h
	dw	0232h, 0202h, 01B7h, 01ADh, 019Eh, 0154h, 005Eh, 0026h
	dw	0014h, 050Ch, 04EBh, 04C0h, 04B9h, 049Bh, 0489h, 047Bh
	dw	0445h, 043Bh, 0431h, 040Eh
R170	ends

O171	segment para public 'CODE'
O171	ends
R171	segment byte public 'CODE'
	dw	013Bh, 0108h
	db	20 dup (0)		; zeros up to the next overlay
R171	ends

O172	segment para public 'CODE'
O172	ends
R172	segment byte public 'CODE'
	dw	0624h, 0508h
R172	ends

O173	segment para public 'CODE'
O173	ends
R173	segment byte public 'CODE'
	dw	03F6h
	db	35 dup (0)		; zeros up to the next overlay
R173	ends

O175	segment para public 'CODE'
O175	ends
R175	segment byte public 'CODE'
	dw	020Fh, 01DAh, 014Dh, 013Eh, 0112h, 0103h, 00C1h, 009Dh
	dw	0077h, 0014h
R175	ends

O176	segment para public 'CODE'
O176	ends
G76E63	segment byte public 'CODE'
G76E63	ends

O177	segment para public 'CODE'
O177	ends
R177	segment byte public 'CODE'
	dw	03E1h, 03C2h, 03B1h, 036Ah, 0344h, 031Eh, 0301h, 02E6h
	dw	02D2h, 0299h, 0285h, 0271h, 025Dh, 0257h, 0238h, 021Eh
	dw	0206h, 01F2h, 01DCh, 01A9h, 00FEh, 00E9h, 005Dh, 05EDh
	dw	05E7h, 0560h, 055Ah, 04F7h, 04DFh, 04D3h, 04CDh, 04ABh
	dw	049Ch, 0496h, 047Ah, 0474h, 043Dh, 0418h
R177	ends

O178	segment para public 'CODE'
O178	ends
R178	segment byte public 'CODE'
	dw	039Ah, 0375h, 035Ah, 0316h, 02FBh, 02E9h, 02E0h, 02B5h
	dw	0299h, 028Fh, 013Ch, 0127h, 010Fh, 00FAh, 006Ch, 0012h
	dw	0694h, 0682h, 0668h, 065Fh, 0643h, 0634h, 062Bh, 05FBh
	dw	059Ch, 0594h, 058Ch, 0574h, 0568h, 0550h, 0544h, 0532h
	dw	051Ah, 050Dh, 04F8h, 04E9h, 04D1h, 04ACh, 0494h, 048Ah
	dw	0481h, 0463h
R178	ends

O179	segment para public 'CODE'
O179	ends
R179	segment byte public 'CODE'
	dw	03EAh, 03DCh, 03BDh, 03ACh, 03A2h, 036Dh, 0351h, 0347h
	dw	033Eh, 0334h, 032Bh, 0321h, 02F8h, 02EFh, 02E5h, 02BCh
	dw	02B3h, 028Ah, 0282h, 0267h, 024Fh, 023Eh, 0222h, 0218h
	dw	01F2h, 01E8h, 01DDh, 01D3h, 01C2h, 01AFh, 019Eh, 018Ah
	dw	0177h, 016Dh, 0158h, 0151h, 0142h, 012Bh, 0119h, 00FCh
	dw	00EBh, 00D8h, 00D0h, 00C6h, 00AFh, 00A5h, 0090h, 007Bh
	dw	006Ch, 0062h, 0055h, 0042h, 0026h, 06D7h, 06CBh, 0664h
	dw	0651h, 0638h, 061Ah, 05EAh, 05E0h, 05D8h, 05C6h, 05BCh
	dw	0594h, 058Bh, 0581h, 057Ah, 056Eh, 055Ch, 0552h, 054Bh
	dw	053Fh, 0526h, 051Ch, 0514h, 050Ah, 0501h, 04F8h, 04D5h
	dw	04CBh, 04C3h, 04B9h, 04B0h, 049Dh, 048Fh, 047Dh, 0475h
	dw	0463h, 044Fh, 0445h, 0435h, 0423h, 0BFCh, 0B3Ah, 0B01h
	dw	0A8Fh, 0A7Bh, 0A6Bh, 0A5Bh, 0A51h, 0A39h, 0A2Fh, 0A05h
	dw	094Fh, 0946h, 0937h, 092Dh, 0923h, 08ECh, 08E3h, 08AFh
	dw	086Bh, 0FFCh, 0FF3h, 0FEDh, 0FD8h, 0FCAh, 0FBDh, 0FA3h
	dw	0F95h, 0F80h, 0F42h, 0F38h, 0F2Dh, 0F1Ah, 0F11h, 0EEFh
	dw	0E9Bh, 0E93h, 0E7Eh, 0E75h, 0E6Dh, 0E51h, 0E4Ah, 0E3Eh
	dw	0E28h, 0E21h, 0E0Dh, 0DF5h, 0DECh, 0DE4h, 0DDBh, 0DA3h
	dw	0D9Ah, 0D93h, 0D81h, 0D77h, 0D1Ah, 0D0Dh, 0CF6h, 0CD4h
	dw	0CCAh, 0C91h, 0C89h, 0C55h, 0C48h, 0C30h, 0C29h, 0C10h
	dw	0C06h, 104Fh, 1045h, 1030h, 1017h
R179	ends

O180	segment para public 'CODE'
O180	ends
R180	segment byte public 'CODE'
	dw	03DBh, 03CBh, 03B9h, 03B3h, 0398h, 0354h, 0339h, 032Fh
	dw	0315h, 0304h, 02E4h, 02D5h, 02CBh, 02A2h, 028Ch, 0283h
	dw	0256h, 0243h, 022Eh, 020Dh, 01AFh, 018Fh, 0170h, 0121h
	dw	0117h, 00F5h, 00EBh, 00E2h, 00D1h, 00B6h, 00ACh, 0080h
	dw	0076h, 0063h, 0041h, 0016h, 0637h, 05F5h, 05D1h, 05C7h
	dw	05B4h, 0598h, 058Eh, 0567h, 054Eh, 0540h, 052Eh, 051Ch
	dw	050Ah, 0501h, 04F4h, 04D8h, 04C3h, 04BEh, 049Dh, 048Bh
	dw	0478h, 0466h, 0456h, 0444h, 043Eh, 0423h
	db	22 dup (0)		; zeros up to the next overlay
R180	ends

O181	segment para public 'CODE'
O181	ends
R181	segment byte public 'CODE'
	dw	03F8h, 03F2h, 03D5h, 03CFh, 03A3h, 0383h, 035Fh, 0350h
	dw	0347h, 032Ah, 0312h, 0303h, 02FAh, 02DDh, 02C5h, 02B0h
	dw	029Bh, 0285h, 0235h, 021Ch, 01D6h, 0198h, 00C8h, 07BBh
	dw	075Ah, 0708h, 06FFh, 06EBh, 06D1h, 06B7h, 0686h, 067Ah
	dw	0661h, 0644h, 0628h, 05F5h, 05D9h, 05C5h, 059Eh, 04C6h
	dw	04ADh, 04A4h, 0482h, 0469h, 0454h, 043Fh, 042Ah, 041Bh
	dw	040Bh
R181	ends

O182	segment para public 'CODE'
O182	ends
R182	segment byte public 'CODE'
	dw	02B8h, 02AFh, 02A7h, 0294h, 028Bh, 0283h, 0270h, 0267h
	dw	025Fh, 024Ch, 0244h, 0231h, 0228h, 0220h, 01D6h, 01C9h
	dw	01C1h, 018Ah, 0171h, 014Dh
	db	8 dup (0)		; the overlay block ends at a paragraph
R182	ends
	end
