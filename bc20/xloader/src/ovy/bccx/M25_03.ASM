	.286p
	locals

O132	segment byte public 'CODE'
	assume	cs:O132
O132	ends

; the relocation table of overlay O132: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G5E2BF	segment byte public 'CODE'
	dw	03EEh, 03E2h, 03CFh, 03BEh, 03AAh, 03A0h, 038Bh, 036Fh	;@5E2BF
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
G5E2BF	ends

O133	segment para public 'CODE'
	assume	cs:O133
O133	ends
	end