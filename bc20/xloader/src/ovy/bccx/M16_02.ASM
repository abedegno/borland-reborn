	.286p
	locals

O074	segment byte public 'CODE'
	assume	cs:O074
O074	ends

; the relocation table of overlay O074: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G2FF51	segment byte public 'CODE'
	dw	03ECh, 03DFh, 037Bh, 036Fh, 0363h, 035Dh, 0331h, 032Bh	;@2FF51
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
G2FF51	ends

O075	segment para public 'CODE'
	assume	cs:O075
O075	ends
	end