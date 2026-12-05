	.286p
	locals

O126	segment byte public 'CODE'
	assume	cs:O126
O126	ends

; the relocation table of overlay O126: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G542BC	segment byte public 'CODE'
	dw	03EBh, 03C9h, 03B1h, 03A7h, 0375h, 0370h, 0362h, 034Fh	;@542BC
	dw	033Eh, 0328h, 0321h, 0311h, 030Ch, 02A1h, 0296h, 0259h
	dw	020Ah, 01FFh, 01BDh, 01B2h, 015Fh, 0154h, 0096h, 0091h
	dw	0088h, 007Fh, 0039h, 0026h, 0021h, 0013h, 07ECh, 07D6h
	dw	072Fh, 0708h, 06E8h, 06CBh, 06AEh, 0691h, 0674h, 0622h
	dw	0605h, 05E8h, 05CBh, 05AEh, 0591h, 0574h, 055Fh, 0542h
	dw	0525h, 051Ch, 04FCh, 04DAh, 04B9h, 048Eh, 0473h, 0452h
	dw	0448h, 042Bh, 040Fh, 0402h, 08F6h, 089Eh, 0885h, 0877h
	dw	0860h, 0852h, 084Dh, 0848h
G542BC	ends

O127	segment para public 'CODE'
	assume	cs:O127
O127	ends
	end