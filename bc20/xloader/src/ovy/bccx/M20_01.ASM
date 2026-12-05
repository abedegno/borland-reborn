	.286p
	locals

O099	segment byte public 'CODE'
	assume	cs:O099
O099	ends

; the relocation table of overlay O099: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G41694	segment byte public 'CODE'
	dw	03E7h, 0377h, 0371h, 0348h, 033Fh, 0318h, 030Dh, 02CDh	;@41694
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
G41694	ends

O100	segment para public 'CODE'
	assume	cs:O100
O100	ends
	end