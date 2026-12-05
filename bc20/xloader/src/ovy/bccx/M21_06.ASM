	.286p
	locals

O110	segment byte public 'CODE'
	assume	cs:O110
O110	ends

; the relocation table of overlay O110: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G4AACC	segment byte public 'CODE'
	dw	03E7h, 03A7h, 038Bh, 0376h, 035Ah, 0345h, 0330h, 030Dh	;@4AACC
	dw	02F1h, 02D6h, 02BAh, 026Dh, 0249h, 0224h, 0206h, 01F4h
	dw	01DFh, 01D6h, 019Bh, 0189h, 0174h, 016Bh, 00C5h, 0049h
	dw	0036h, 07CBh, 0786h, 0778h, 074Ch, 0732h, 0723h, 0714h
	dw	0703h, 06F7h, 06ECh, 06D9h, 06C1h, 0685h, 0673h, 066Ch
	dw	0646h, 0639h, 062Ch, 061Fh, 0612h, 0605h, 05F8h, 05EBh
	dw	05DEh, 05D1h, 05BFh, 05B2h, 059Ah, 058Eh, 0583h, 0532h
	db	52 dup (0)		; zeros up to the next overlay
G4AACC	ends
	end
