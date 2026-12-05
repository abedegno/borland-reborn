	.286p
	locals

O090	segment byte public 'CODE'
	assume	cs:O090
O090	ends

; the relocation table of overlay O090: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G38D73	segment byte public 'CODE'
	dw	0366h, 02D8h, 02C3h, 02B2h, 0234h, 022Dh, 01BDh, 017Fh	;@38D73
	dw	0105h, 00CCh, 00B0h, 0092h, 006Eh, 0031h, 0022h, 0016h
	dw	07E8h, 07D6h, 0762h, 0735h, 0728h, 06C1h, 06BAh, 06ACh
	dw	0697h, 068Ah, 0683h, 055Dh, 054Ah, 0538h, 051Bh, 050Fh
	dw	0443h, 0BF8h, 0BC9h, 0BBAh, 0BA2h, 0B98h, 0B8Bh, 0B62h
	dw	0B59h, 0B48h, 0B43h, 0B31h, 0B21h, 0B10h, 0B00h, 0ADFh
	dw	0AD5h, 0ABBh, 0AABh, 0A8Ah, 0A66h, 0A59h, 0A1Ah, 09CEh
	dw	09A7h, 099Eh, 098Dh, 095Fh, 08FAh, 08E3h, 08CEh, 08B7h
	dw	08A2h, 0897h, 0874h, 085Dh, 0853h, 0845h, 082Fh, 0F74h
	dw	0F12h, 0E74h, 0DA9h, 0D9Fh, 0D89h, 0D7Fh, 0D72h, 0D3Eh
	dw	0D30h, 0D29h, 0D1Eh, 0CF8h, 0CD0h, 0CC4h, 0CB5h, 0CA9h
	dw	0CA2h, 0C9Bh, 0C8Eh, 0C89h, 0C6Eh, 0C62h, 135Dh, 1337h
	dw	1302h, 12EFh, 12E4h, 12CAh, 11A0h, 114Dh, 111Eh, 10EDh
	dw	10DCh, 10B9h, 1047h, 103Dh
G38D73	ends
	end
