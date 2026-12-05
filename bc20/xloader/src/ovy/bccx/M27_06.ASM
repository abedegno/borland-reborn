	.286p
	locals

O151	segment byte public 'CODE'
	assume	cs:O151
O151	ends

; the relocation table of overlay O151: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G68554	segment byte public 'CODE'
	dw	0117h, 0112h, 010Dh, 0108h, 0103h, 00F8h, 00F3h, 00EEh	;@68554
	dw	00E5h, 00D2h, 0081h, 007Ch, 0070h, 006Bh, 005Fh, 0056h
	dw	0051h, 0049h, 0041h, 0035h, 0030h, 001Fh, 001Ah, 0015h
	dw	0148h
G68554	ends
	end
