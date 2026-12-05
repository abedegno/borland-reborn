	.286p
	locals

O146	segment byte public 'CODE'
	assume	cs:O146
O146	ends

; the relocation table of overlay O146: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G65C1E	segment byte public 'CODE'
	dw	03FEh, 02FBh, 02F6h, 0246h, 022Fh, 020Ah, 0112h, 00F4h	;@65C1E
	dw	006Fh, 004Bh, 0023h, 0010h, 0756h, 0722h, 06FDh, 0687h
	dw	0672h, 0652h, 060Ch, 05AFh, 0531h, 050Ch, 0475h, 043Ch
	dw	041Eh, 0AB9h, 090Fh, 08E4h, 0EDCh, 0E93h
	db	38 dup (0)		; zeros up to the next overlay
G65C1E	ends

O147	segment para public 'CODE'
	assume	cs:O147
O147	ends
	end