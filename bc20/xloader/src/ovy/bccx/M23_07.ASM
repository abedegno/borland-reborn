	.286p
	locals

O122	segment byte public 'CODE'
	assume	cs:O122
O122	ends

; the relocation table of overlay O122: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G535D9	segment byte public 'CODE'
	dw	03C1h, 03B8h, 03A4h, 02E0h, 02D7h, 02C1h, 01C2h, 01B9h	;@535D9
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
G535D9	ends
	end
