	.286p
	locals

O177	segment byte public 'CODE'
	assume	cs:O177
O177	ends

; the relocation table of overlay O177: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G77465	segment byte public 'CODE'
	dw	03E1h, 03C2h, 03B1h, 036Ah, 0344h, 031Eh, 0301h, 02E6h	;@77465
	dw	02D2h, 0299h, 0285h, 0271h, 025Dh, 0257h, 0238h, 021Eh
	dw	0206h, 01F2h, 01DCh, 01A9h, 00FEh, 00E9h, 005Dh, 05EDh
	dw	05E7h, 0560h, 055Ah, 04F7h, 04DFh, 04D3h, 04CDh, 04ABh
	dw	049Ch, 0496h, 047Ah, 0474h, 043Dh, 0418h
G77465	ends

O178	segment para public 'CODE'
	assume	cs:O178
O178	ends
	end