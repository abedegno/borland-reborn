	.286p
	locals

O178	segment byte public 'CODE'
	assume	cs:O178
O178	ends

; the relocation table of overlay O178: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G77B5D	segment byte public 'CODE'
	dw	039Ah, 0375h, 035Ah, 0316h, 02FBh, 02E9h, 02E0h, 02B5h	;@77B5D
	dw	0299h, 028Fh, 013Ch, 0127h, 010Fh, 00FAh, 006Ch, 0012h
	dw	0694h, 0682h, 0668h, 065Fh, 0643h, 0634h, 062Bh, 05FBh
	dw	059Ch, 0594h, 058Ch, 0574h, 0568h, 0550h, 0544h, 0532h
	dw	051Ah, 050Dh, 04F8h, 04E9h, 04D1h, 04ACh, 0494h, 048Ah
	dw	0481h, 0463h
G77B5D	ends
	end
