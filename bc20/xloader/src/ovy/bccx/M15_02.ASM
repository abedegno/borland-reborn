	.286p
	locals

O068	segment byte public 'CODE'
	assume	cs:O068
O068	ends

; the relocation table of overlay O068: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G28357	segment byte public 'CODE'
	dw	03EFh, 03D8h, 0388h, 0370h, 02F2h, 02E0h, 0299h, 01F6h	;@28357
	dw	01E9h, 01D2h, 01C0h, 016Eh, 0146h, 0084h, 0074h, 0066h
	dw	005Fh, 0055h, 0033h, 07F9h, 07F2h, 07E7h, 07D1h, 0795h
	dw	0719h, 06FDh, 06D0h, 0675h, 0645h, 062Fh, 0606h, 058Fh
	dw	0580h, 0558h, 0523h, 051Ah, 0509h, 04D9h, 04C8h, 04A8h
	dw	0484h, 0473h, 0453h, 0439h, 0412h, 0409h, 0BF4h, 0BB1h
	dw	0B94h, 0A02h, 09E5h, 08F9h, 0887h, 0CB6h, 0C59h, 0C30h
	dw	0C0Fh
G28357	ends

O069	segment para public 'CODE'
	assume	cs:O069
O069	ends
	end