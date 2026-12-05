	.286p
	locals

O058	segment byte public 'CODE'
	assume	cs:O058
O058	ends

; the relocation table of overlay O058: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G1DB8C	segment byte public 'CODE'
	dw	03F6h, 03E8h, 03CCh, 03BDh, 03B4h, 039Eh, 037Eh, 0377h	;@1DB8C
	dw	0364h, 0350h, 032Eh, 0327h, 0319h, 02FDh, 02DEh, 02CBh
	dw	02A5h, 029Eh, 028Bh, 0274h, 0254h, 024Dh, 023Ah, 0219h
	dw	01FCh, 01F5h, 01E2h, 01CBh, 01B0h, 018Fh, 0188h, 0178h
	dw	0164h, 014Fh, 0145h, 0114h, 00F7h, 00D3h, 00AAh, 0099h
	dw	0064h, 0039h, 000Dh, 0626h, 0608h, 0601h, 05F8h, 057Bh
	dw	055Dh, 0537h, 0508h, 04F3h, 04ECh, 04D9h, 04CDh, 04B0h
	dw	04A7h, 048Fh, 0489h, 0468h, 0442h, 043Bh, 0428h, 0414h
G1DB8C	ends

O059	segment para public 'CODE'
	assume	cs:O059
O059	ends
	end