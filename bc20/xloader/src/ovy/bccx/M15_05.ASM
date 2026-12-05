	.286p
	locals

O071	segment byte public 'CODE'
	assume	cs:O071
O071	ends

; the relocation table of overlay O071: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G2C301	segment byte public 'CODE'
	dw	03F4h, 03C3h, 03B7h, 0397h, 038Eh, 037Ch, 0361h, 034Fh	;@2C301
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
G2C301	ends

O072	segment para public 'CODE'
	assume	cs:O072
O072	ends
	end