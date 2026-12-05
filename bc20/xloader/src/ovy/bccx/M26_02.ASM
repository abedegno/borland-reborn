	.286p
	locals

O137	segment byte public 'CODE'
	assume	cs:O137
O137	ends

; the relocation table of overlay O137: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G620C1	segment byte public 'CODE'
	dw	03FDh, 03EAh, 037Fh, 0377h, 0369h, 0360h, 0357h, 0327h	;@620C1
	dw	031Fh, 02EBh, 02DBh, 02D2h, 02B5h, 02ADh, 02A5h, 0292h
	dw	0289h, 025Dh, 0233h, 021Ah, 0207h, 01FFh, 01F5h, 01F0h
	dw	01CAh, 01C5h, 01B1h, 019Ch, 0193h, 0183h, 0173h, 016Bh
	dw	0161h, 014Ah, 0140h, 0138h, 0130h, 0126h, 011Eh, 00DCh
	dw	00B9h, 0091h, 007Dh, 0078h, 001Ah, 07F9h, 07E8h, 07CEh
	dw	07BDh, 07A8h, 079Fh, 0796h, 078Eh, 0769h, 075Eh, 0753h
	dw	0746h, 073Dh, 05F8h, 05D9h, 05D1h, 05ACh, 05A3h, 059Eh
	dw	0552h, 054Ah, 0522h, 0519h, 0514h, 04CFh, 04C6h, 04C1h
	dw	049Dh, 0494h, 0455h, 044Dh, 0445h, 0432h, 0429h, 0BCCh
	dw	0BBFh, 0BB2h, 0B93h, 0B86h, 0B7Dh, 0B05h, 0AEFh, 0AA8h
	dw	0A70h, 0A53h, 0A4Ah, 0A45h, 0A38h, 0A26h, 0A1Eh, 0A16h
	dw	09DDh, 09D4h, 0996h, 0983h, 096Bh, 0955h, 094Ch, 0947h
	dw	093Ah, 0928h, 091Fh, 08E9h, 08E1h, 08CAh, 08C1h, 08B0h
	dw	0888h, 0877h, 086Bh, 085Ah, 084Dh, 083Ch, 0831h, 0820h
	dw	0816h, 0FBBh, 0FB2h, 0F4Fh, 0F33h, 0F25h, 0F18h, 0F0Eh
	dw	0F00h, 0EEAh, 0EDDh, 0ED3h, 0EC5h, 0EAEh, 0EA1h, 0E94h
	dw	0E75h, 0E68h, 0E42h, 0E1Ah, 0E11h, 0E0Ch, 0D92h, 0D89h
	dw	0CFDh, 0CF5h, 0CEDh, 0CE4h, 0CDBh, 0CC3h, 0CB2h, 0CA3h
	dw	0C9Bh, 0C7Eh, 0C6Bh, 0C63h, 0C40h, 0C3Ah, 0C28h, 0C0Bh
	dw	1359h, 134Fh, 1329h, 1310h, 1308h, 12E5h, 12DCh, 12D7h
	dw	128Dh, 1285h, 1261h, 1258h, 1253h, 1213h, 120Ah, 1205h
	dw	11E4h, 11DBh, 11B4h, 11ACh, 116Fh, 1155h, 114Ch, 1132h
	dw	112Ah, 1110h, 1107h, 10C7h, 10BFh, 10B7h, 10AEh, 1090h
	dw	107Bh, 106Eh, 1066h, 104Fh, 1018h, 100Fh, 100Ah
	db	17 dup (0)		; zeros up to the next overlay
G620C1	ends

MARK_62260	segment para public 'CODE'
	db	0			; an overlay of one byte: a mark (bcc's OPTIONS.C)	;@62260
MARK_62260	ends

O139	segment para public 'CODE'
	assume	cs:O139
O139	ends
	end