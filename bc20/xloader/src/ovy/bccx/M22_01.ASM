	.286p
	locals

O111	segment byte public 'CODE'
	assume	cs:O111
O111	ends

; the relocation table of overlay O111: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G4B092	segment byte public 'CODE'
	dw	03FBh, 03C6h, 03B2h, 039Eh, 038Ah, 036Fh, 035Bh, 02EEh	;@4B092
	dw	02C7h, 02A9h, 0272h, 026Ch, 0256h, 0247h, 0237h, 021Eh
	dw	0210h, 01E2h, 01D9h, 01D1h, 01AFh, 015Eh, 0142h, 0122h
	dw	011Ch, 00E5h, 00CCh, 00C5h, 00BBh, 007Ah, 0026h, 000Fh
	dw	051Bh, 0512h, 050Ah, 04DAh
G4B092	ends

O112	segment para public 'CODE'
	assume	cs:O112
O112	ends
	end