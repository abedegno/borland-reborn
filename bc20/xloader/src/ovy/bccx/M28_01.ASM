	.286p
	locals

O152	segment byte public 'CODE'
	assume	cs:O152
O152	ends

; the relocation table of overlay O152: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G6917E	segment byte public 'CODE'
	dw	03EDh, 03CFh, 03CAh, 03A2h, 039Ch, 037Fh, 0379h, 0359h	;@6917E
	dw	0353h, 0341h, 0324h, 030Fh, 02E6h, 02E0h, 02C4h, 02BEh
	dw	02AAh, 028Dh, 0286h, 0246h, 0237h, 0231h, 0218h, 0203h
	dw	01E7h, 01D2h, 01C0h, 01B8h, 0161h, 013Ch, 00E0h, 00C5h
	dw	009Eh, 07F1h, 07C3h, 07ABh, 07A2h, 0765h, 075Dh, 0730h
	dw	072Ah, 0706h, 06FEh, 06D1h, 069Eh, 0683h, 066Fh, 060Ch
	dw	05FEh, 05D3h, 05C2h, 0594h, 058Eh, 056Dh, 0568h, 0543h
	dw	053Dh, 051Dh, 0515h, 04C2h, 04B1h, 04A8h, 0492h, 0462h
	dw	0443h, 0435h, 0410h, 040Ah, 0ACFh, 0A80h, 09D9h, 09D4h
	dw	098Ah, 0985h, 0957h, 0942h, 091Dh, 090Ah, 08F2h, 08DDh
	dw	08BAh, 088Fh, 0874h, 085Fh, 084Ah, 0832h
G6917E	ends

O153	segment para public 'CODE'
	assume	cs:O153
O153	ends
	end