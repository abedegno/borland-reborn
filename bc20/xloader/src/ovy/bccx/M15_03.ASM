	.286p
	locals

O069	segment byte public 'CODE'
	assume	cs:O069
O069	ends

; the relocation table of overlay O069: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G294C0	segment byte public 'CODE'
	dw	03F6h, 03EAh, 03B1h, 03A9h, 0365h, 0349h, 0343h, 0326h	;@294C0
	dw	02CEh, 02B2h, 023Ch, 0237h, 0232h, 0222h, 0219h, 0202h
	dw	01F3h, 01E7h, 01E1h, 01CFh, 01BEh, 01A6h, 019Dh, 0132h
	dw	0122h, 011Ch, 010Dh, 00D8h, 00C7h, 00C1h, 00B2h, 0067h
	dw	0061h, 0016h, 0778h, 0755h, 059Eh, 0583h, 04DAh, 04CCh
	dw	04B9h, 041Fh, 0404h, 0BF0h, 0BDBh, 0B2Fh, 0B0Fh, 0B09h
	dw	0AE8h, 0AC7h, 0A81h, 0A3Bh, 0A11h, 099Dh, 0903h, 0849h
	dw	0FD2h, 0F83h, 0F65h, 0F43h, 0F1Bh, 0F15h, 0F0Eh, 0ED7h
	dw	0E8Eh, 0E88h, 0E7Fh, 0E71h, 0E63h, 0E5Dh, 0E4Dh, 0E19h
	dw	0E0Fh, 0E02h, 0DF9h, 0DEDh, 0D78h, 0D6Eh, 0D61h, 0D58h
	dw	0D4Fh, 0D49h, 0D0Eh, 0D08h, 0CA0h, 0C9Ah, 0C4Ch, 0C27h
	dw	0C00h, 10B6h, 109Bh
G294C0	ends

O070	segment para public 'CODE'
	assume	cs:O070
O070	ends
	end