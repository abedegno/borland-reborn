	.286p
	locals

O065	segment byte public 'CODE'
	assume	cs:O065
O065	ends

; the relocation table of overlay O065: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G26667	segment byte public 'CODE'
	dw	03E7h, 03D8h, 03A1h, 0393h, 0378h, 0319h, 02E4h, 02A9h	;@26667
	dw	0241h, 023Ch, 0221h, 0204h, 01C5h, 01A9h, 018Ch, 0172h
	dw	016Dh, 0147h, 0142h, 0127h, 011Eh, 0103h, 00FEh, 00F6h
	dw	00D0h, 00C7h, 00ACh, 008Fh, 0081h, 0066h, 005Dh, 0042h
	dw	001Fh, 07E2h, 07CFh, 07B8h, 075Bh, 06C7h, 0694h, 068Bh
	dw	0620h, 060Eh, 05FAh, 059Fh, 055Ah, 04B3h, 048Ah, 0477h
	dw	044Dh, 0AF1h, 0A03h, 09DAh, 09A0h, 099Bh, 0982h, 095Dh
	dw	0817h, 0F7Ch, 0F6Eh, 0F61h, 0F54h, 0F47h, 0F3Ah, 0F23h
	dw	0D72h, 0D32h, 0C88h, 1031h, 100Eh
G26667	ends

O066	segment para public 'CODE'
	assume	cs:O066
O066	ends
	end