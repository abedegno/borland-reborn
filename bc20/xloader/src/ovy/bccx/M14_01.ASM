	.286p
	locals

O061	segment byte public 'CODE'
	assume	cs:O061
O061	ends

; the relocation table of overlay O061: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G20DDB	segment byte public 'CODE'
	dw	03EFh, 0374h, 0333h, 0318h, 0302h, 026Ch, 0251h, 0241h	;@20DDB
	dw	0225h, 0202h, 01E6h, 00EEh, 0084h, 0076h, 0039h, 001Bh
	dw	0015h, 000Fh, 0752h, 0719h, 06C9h, 06BEh, 06B1h, 0654h
	dw	0626h, 061Ch, 0616h, 05F8h, 05EAh, 05DFh, 05D5h, 05CFh
	dw	05C6h, 05AFh, 059Bh, 0581h, 056Fh, 0565h, 055Ah, 0541h
	dw	04F9h, 04D8h, 04BBh, 04B2h, 04A7h, 0494h, 0474h, 046Eh
	dw	0449h, 0415h, 040Bh, 0AF1h, 0AE7h, 0AC8h, 0A88h, 0A69h
	dw	0A46h, 0A3Ch, 09A5h, 097Dh, 0962h, 0958h, 090Fh, 08E2h
	dw	088Bh, 0836h, 080Fh, 0805h
G20DDB	ends

O062	segment para public 'CODE'
	assume	cs:O062
O062	ends
	end