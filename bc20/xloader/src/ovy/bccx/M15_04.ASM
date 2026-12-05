	.286p
	locals

O070	segment byte public 'CODE'
	assume	cs:O070
O070	ends

; the relocation table of overlay O070: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G2A199	segment byte public 'CODE'
	dw	0386h, 00DCh, 00BBh, 0459h, 0950h, 0940h	;@2A199
G2A199	ends

O071	segment para public 'CODE'
	assume	cs:O071
O071	ends
	end