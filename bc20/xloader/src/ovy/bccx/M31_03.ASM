	.286p
	locals

O175	segment byte public 'CODE'
	assume	cs:O175
O175	ends

; the relocation table of overlay O175: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G76D3F	segment byte public 'CODE'
	dw	020Fh, 01DAh, 014Dh, 013Eh, 0112h, 0103h, 00C1h, 009Dh	;@76D3F
	dw	0077h, 0014h
G76D3F	ends

O176	segment para public 'CODE'
	assume	cs:O176
O176	ends
	end