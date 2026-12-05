	.286p
	locals

O179	segment byte public 'CODE'
	assume	cs:O179
O179	ends

; the relocation table of overlay O179: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G78C17	segment byte public 'CODE'
	dw	03EAh, 03DCh, 03BDh, 03ACh, 03A2h, 036Dh, 0351h, 0347h	;@78C17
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
G78C17	ends

O180	segment para public 'CODE'
	assume	cs:O180
O180	ends
	end