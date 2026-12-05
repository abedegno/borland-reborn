	.286p
	locals

O120	segment byte public 'CODE'
	assume	cs:O120
O120	ends

; the relocation table of overlay O120: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G50518	segment byte public 'CODE'
	dw	03ECh, 03D3h, 03A9h, 039Ch, 035Dh, 0323h, 0317h, 02FFh	;@50518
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
G50518	ends

O121	segment para public 'CODE'
	assume	cs:O121
O121	ends
	end