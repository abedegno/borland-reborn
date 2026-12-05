	.286p
	locals

O134	segment byte public 'CODE'
	assume	cs:O134
O134	ends

; the relocation table of overlay O134: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G60146	segment byte public 'CODE'
	dw	03C9h, 03A8h, 0391h, 035Ah, 033Ch, 031Eh, 02E3h, 02B7h	;@60146
	dw	027Fh, 0266h, 0254h, 0225h, 0214h, 01FBh, 01AFh, 0193h
	dw	0176h, 0159h, 013Ch, 0124h, 010Fh, 07B6h, 0763h, 0741h
	dw	0731h, 0714h, 06EDh, 067Ah, 062Fh, 0622h, 0605h, 05BFh
	dw	05A4h, 057Bh, 054Ch, 0524h, 050Eh, 04F6h, 04C2h, 049Ch
	dw	042Dh, 0403h, 0BC7h, 0BAAh, 0B38h, 0A74h, 09F6h, 0979h
	dw	0933h, 091Ch, 08FAh, 08E3h, 08ACh, 0886h, 0869h, 0851h
	dw	0833h, 081Bh, 0805h, 0D26h, 0C72h
	db	16 dup (0)		; zeros up to the next overlay
G60146	ends

O135	segment para public 'CODE'
	assume	cs:O135
O135	ends
	end