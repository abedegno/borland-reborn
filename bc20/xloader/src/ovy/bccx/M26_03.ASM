	.286p
	locals

O139	segment byte public 'CODE'
	assume	cs:O139
O139	ends

; the relocation table of overlay O139: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G6240C	segment byte public 'CODE'
	dw	0196h, 018Dh, 0184h, 017Bh, 0172h, 0167h, 0155h, 014Ah	;@6240C
	dw	012Fh, 0112h, 00F7h, 00DCh, 00C1h, 00A6h, 0089h, 006Ch
	dw	004Fh, 0032h, 0025h, 001Ch, 0012h
G6240C	ends

O140	segment para public 'CODE'
	assume	cs:O140
O140	ends
	end