	.286p
	locals

O148	segment byte public 'CODE'
	assume	cs:O148
O148	ends

; the relocation table of overlay O148: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G681A1	segment byte public 'CODE'
	dw	03EDh, 03BEh, 0396h, 0349h, 0339h, 02B4h, 01F2h, 0102h	;@681A1
	dw	00C4h, 0018h, 07F6h, 07E3h, 07DBh, 072Ah, 0715h, 0702h
	dw	06DDh, 06CAh, 06AEh, 069Ah, 0688h, 0670h, 064Dh, 04E4h
	dw	04BCh, 0498h, 0486h, 0477h, 0461h, 044Fh, 0427h, 0415h
	dw	0B99h, 0B84h, 0B5Bh, 0AF0h, 0AB5h, 0A89h, 0A3Dh, 09CDh
	dw	09C7h, 098Ah, 096Fh, 0957h, 0948h, 0943h, 093Ah, 090Fh
	dw	08F4h, 08C5h, 08C0h, 08B7h, 08B1h, 08A2h, 0877h, 085Ch
	dw	082Dh, 0828h, 081Ch, 0FADh, 0F08h, 0EFDh, 0EE1h, 0EC9h
	dw	0EC4h, 0EA2h, 0E81h, 0E49h, 0E18h, 0E03h, 0D37h, 0CEBh
	dw	0C82h, 0C7Ch, 0C4Dh, 0C38h, 0C10h, 13FAh, 13F2h, 13E2h
	dw	13B5h, 1399h, 11BDh, 10E8h, 10D6h, 1097h, 1046h, 102Ah
	dw	17FEh, 17F0h, 1711h, 16F4h, 16EEh, 16D5h, 16C3h, 16A0h
	dw	168Eh, 166Dh, 162Eh, 1610h, 160Ah, 15ECh, 1594h, 1584h
	dw	1559h, 1554h, 153Ch, 1523h, 1510h, 14F6h, 14E3h, 14CFh
	dw	14ABh, 145Ah, 1455h, 143Bh, 1428h, 1413h, 1BEDh, 1BC6h
	dw	1BB4h, 1BA2h, 1B90h, 1B6Ch, 1B4Dh, 1B3Bh, 1B26h, 1B07h
	dw	1AF8h, 1AEFh, 1AD4h, 1AC2h, 1AADh, 1A98h, 1A83h, 1A74h
	dw	1A6Bh, 1A44h, 19B3h, 1963h, 1954h, 194Eh, 193Ah, 1920h
	dw	191Ah, 1906h, 18B9h, 18B3h, 1827h, 1FBFh, 1F8Bh, 1F70h
	dw	1F5Bh, 1EDEh, 1ECCh, 1EA2h, 1E90h, 1E7Eh, 1E57h, 1E45h
	dw	1E33h, 1E21h, 1DFDh, 1DDEh, 1DCCh, 1DB7h, 1D98h, 1D89h
	dw	1D80h, 1D65h, 1D53h, 1D3Eh, 1D29h, 1D14h, 1D05h, 1CF7h
	dw	1CD5h, 1C4Dh, 1C3Bh, 1C11h, 1BFFh, 223Eh, 2229h, 2217h
	dw	2208h, 216Ch, 2147h, 210Fh, 20FAh, 20D4h, 20C5h, 207Fh
	dw	206Ah, 2055h
	db	27 dup (0)		; zeros up to the next overlay
G681A1	ends

O149	segment para public 'CODE'
	assume	cs:O149
O149	ends
	end