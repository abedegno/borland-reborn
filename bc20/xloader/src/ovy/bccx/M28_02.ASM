	.286p
	locals

O153	segment byte public 'CODE'
	assume	cs:O153
O153	ends

; the relocation table of overlay O153: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G69F1B	segment byte public 'CODE'
	dw	03FEh, 03EDh, 03C9h, 03B7h, 03ADh, 03A7h, 0380h, 0302h	;@69F1B
	dw	02F8h, 02F0h, 02E8h, 02DFh, 02C0h, 0135h, 0045h, 077Eh
	dw	0764h, 0757h, 074Ch, 0744h, 073Ch, 0730h, 071Dh, 0703h
	dw	06B3h, 0660h, 05BBh, 0526h, 050Bh, 0501h, 04F4h, 04E4h
	dw	04DAh, 04CAh, 04C2h, 04B9h, 04A0h, 0496h, 048Dh, 0483h
	dw	0476h, 046Bh, 0458h, 0445h, 0434h, 042Ch, 0BE3h, 0BA9h
	dw	0B3Dh, 0B0Ch, 0AFEh, 0AF0h, 0AE2h, 0AD4h, 0AC6h, 0AB8h
	dw	0AAAh, 0A9Ch, 0A8Eh, 0A80h, 0A72h, 0A64h, 0A31h, 0A1Ch
	dw	09A2h, 092Fh, 0904h, 0CDAh, 0C8Eh
	db	27 dup (0)		; zeros up to the next overlay
G69F1B	ends

O154	segment para public 'CODE'
	assume	cs:O154
O154	ends
	end