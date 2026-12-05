	.286p
	locals

O159	segment byte public 'CODE'
	assume	cs:O159
O159	ends

; the relocation table of overlay O159: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G6EAD5	segment byte public 'CODE'
	dw	03FCh, 03E3h, 0330h, 0320h, 0309h, 02FAh, 02DCh, 02D0h	;@6EAD5
	dw	02C4h, 02B8h, 02ACh, 02A0h, 0294h, 0288h, 027Ch, 0270h
	dw	022Ch, 0224h, 020Ah, 0202h, 01C2h, 01A9h, 0187h, 016Eh
	dw	0153h, 0141h, 0126h, 010Eh, 00D3h, 00BFh, 0078h, 0069h
	dw	005Dh, 07F0h, 07D2h, 07C6h, 07BAh, 07AEh, 07A2h, 0796h
	dw	078Ah, 077Eh, 0772h, 0766h, 072Ah, 0713h, 06E8h, 06D2h
	dw	06C6h, 06BAh, 06AEh, 06A2h, 0696h, 068Ah, 067Eh, 0672h
	dw	05C4h, 05BCh, 059Ah, 0583h, 0562h, 0556h, 0504h, 04F0h
	dw	04C7h, 04BEh, 048Ah, 047Eh, 0472h, 0466h, 045Ah, 044Eh
	dw	0442h, 0436h, 042Ah, 041Eh, 0412h, 0BF1h, 0BE5h, 0BD9h
	dw	0BCDh, 0BC1h, 0BB5h, 0BA9h, 0B9Dh, 0B91h, 0B85h, 0B79h
	dw	0B63h, 0B4Ah, 0AD4h, 0AC8h, 0ABCh, 0AB0h, 0AA4h, 0A98h
	dw	0A8Ch, 0A80h, 0A71h, 0A11h, 09FBh, 09EFh, 09DEh, 0990h
	dw	098Bh, 0973h, 0967h, 0951h, 0938h, 0918h, 08FFh, 08DDh
	dw	08C6h, 08B7h, 08ABh, 0816h, 07FFh, 0D07h, 0CFFh, 0CCBh
	dw	0C8Fh, 0C74h, 0C60h, 0C4Ch, 0C2Eh, 0C25h, 1197h, 1178h
	dw	1141h, 1122h, 1113h, 10B6h, 10ADh, 10A3h, 1086h, 105Dh
G6EAD5	ends

O160	segment para public 'CODE'
	assume	cs:O160
O160	ends
	end