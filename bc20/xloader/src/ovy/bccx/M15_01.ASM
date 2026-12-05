	.286p
	locals

O067	segment byte public 'CODE'
	assume	cs:O067
O067	ends

; the relocation table of overlay O067: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G275B7	segment byte public 'CODE'
	dw	03B5h, 03A3h, 0385h, 0379h, 0361h, 0344h, 02FFh, 0291h	;@275B7
	dw	027Eh, 0277h, 0268h, 0261h, 023Fh, 0233h, 0227h, 0213h
	dw	01E9h, 01C4h, 015Ch, 0151h, 0147h, 0131h, 012Bh, 0124h
	dw	0104h, 00E4h, 001Dh, 0017h, 07F1h, 07E3h, 07DDh, 07D1h
	dw	07C5h, 078Dh, 0785h, 0776h, 0756h, 0741h, 072Bh, 0720h
	dw	0717h, 070Eh, 06F6h, 06F1h, 06E3h, 06DAh, 06D1h, 06CBh
	dw	06B2h, 06ADh, 0697h, 068Fh, 0687h, 067Fh, 0667h, 0662h
	dw	0654h, 0648h, 0643h, 0632h, 0627h, 0621h, 0615h, 0610h
	dw	0600h, 05F7h, 05EDh, 05DDh, 05D8h, 05C6h, 05B7h, 05AFh
	dw	05A7h, 059Fh, 0596h, 0588h, 0581h, 0578h, 056Ah, 0548h
	dw	0530h, 0501h, 04D4h, 04CEh, 04C3h, 04BDh, 04ADh, 04A7h
	dw	0498h, 0479h, 045Eh, 041Bh, 0414h, 0409h, 086Ah, 0865h
	dw	085Fh, 0859h, 0845h, 083Fh, 0826h, 081Dh, 0818h, 0812h
	dw	0805h, 0800h
G275B7	ends

O068	segment para public 'CODE'
	assume	cs:O068
O068	ends
	end