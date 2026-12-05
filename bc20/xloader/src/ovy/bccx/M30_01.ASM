	.286p
	locals

O166	segment byte public 'CODE'
	assume	cs:O166
O166	ends

; the relocation table of overlay O166: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G735FE	segment byte public 'CODE'
	dw	03F2h, 0244h, 023Eh, 0222h, 0205h, 01FFh, 01EDh, 01E1h	;@735FE
	dw	01C3h, 01B8h, 012Fh, 00B6h, 0056h, 07F9h, 07E3h, 076Fh
	dw	0761h, 0717h, 070Dh, 0707h, 06FCh, 06F3h, 06E3h, 06DDh
	dw	06CDh, 06BDh, 06AFh, 06A9h, 068Eh, 0684h, 066Bh, 0660h
	dw	0656h, 0650h, 0642h, 05D7h, 05C9h, 058Bh, 0585h, 057Ch
	dw	055Ah, 054Bh, 0545h, 053Eh, 052Dh, 0527h, 0521h, 0513h
	dw	04ECh, 0491h, 048Bh, 0482h, 0460h, 0451h, 044Bh, 0442h
	dw	0430h, 042Ah, 0424h, 0414h, 0BB4h, 0BAAh, 0B95h, 0B8Fh
	dw	0B89h, 0B80h, 0B6Ch, 0B60h, 0B37h, 0B21h, 0AFAh, 0ACEh
	dw	0A2Ah, 0A09h, 09DBh, 0985h, 096Fh, 095Ah, 0950h, 0940h
	dw	0939h, 0929h, 0919h, 090Eh, 0906h, 0900h, 08ECh, 08E0h
	dw	08AFh, 0873h, 086Bh, 0814h, 0808h, 07FFh
G735FE	ends

O167	segment para public 'CODE'
	assume	cs:O167
O167	ends
	end