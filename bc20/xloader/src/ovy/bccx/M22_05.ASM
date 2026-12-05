	.286p
	locals

O115	segment byte public 'CODE'
	assume	cs:O115
O115	ends

; the relocation table of overlay O115: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G4C173	segment byte public 'CODE'
	dw	03F7h, 03EDh, 03CFh, 03C7h, 03BDh, 03B5h, 03ADh, 03A3h	;@4C173
	dw	039Bh, 034Fh, 0329h, 02F9h, 02E2h, 02DDh, 029Fh, 0280h
	dw	027Bh, 0273h, 0253h, 024Bh, 0245h, 0236h, 022Dh, 0228h
	dw	021Ch, 01EFh, 01EAh, 01AAh, 0194h, 00DCh, 00D1h, 00BDh
	dw	00B5h, 00ABh, 00A6h, 001Ah, 000Ah, 07A0h, 078Fh, 0780h
	dw	0778h, 0751h, 074Bh, 0739h, 071Dh, 06EFh, 069Dh, 0695h
	dw	0684h, 067Bh, 0672h, 0661h, 0659h, 061Ah, 0614h, 060Ch
	dw	0603h, 05FEh, 05DCh, 05CEh, 0587h, 0575h, 056Dh, 0531h
	dw	0528h, 051Fh, 04F3h, 04D5h, 04B7h, 04B2h, 049Fh, 049Ah
	dw	0492h, 048Ch, 0484h, 047Bh, 0476h, 0454h, 0446h, 041Dh
	dw	03FFh
G4C173	ends

O116	segment para public 'CODE'
	assume	cs:O116
O116	ends
	end