	.286p
	locals

O092	segment byte public 'CODE'
	assume	cs:O092
O092	ends

; the relocation table of overlay O092: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G3B575	segment byte public 'CODE'
	dw	03FEh, 03F3h, 03E4h, 03DEh, 03C1h, 03BBh, 039Bh, 0395h	;@3B575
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
G3B575	ends

O093	segment para public 'CODE'
	assume	cs:O093
O093	ends
	end