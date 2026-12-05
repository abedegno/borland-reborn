	.286p
	locals

O109	segment byte public 'CODE'
	assume	cs:O109
O109	ends

; the relocation table of overlay O109: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G4A16F	segment byte public 'CODE'
	dw	03E2h, 03B5h, 0391h, 0380h, 036Bh, 035Fh, 0346h, 032Eh	;@4A16F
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
G4A16F	ends

O110	segment para public 'CODE'
	assume	cs:O110
O110	ends
	end