	.286p
	locals

O059	segment byte public 'CODE'
	assume	cs:O059
O059	ends

; the relocation table of overlay O059: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G1E5BD	segment byte public 'CODE'
	dw	03CCh, 03BAh, 030Fh, 02F7h, 02B1h, 029Ah, 01FAh, 01F0h	;@1E5BD
	dw	0140h, 0103h, 00F4h, 0073h, 005Fh, 0042h, 07EFh, 078Eh
	dw	077Ch, 0772h, 076Ah, 0762h, 0759h, 074Ch, 0738h, 0730h
	dw	0727h, 071Dh, 0713h, 0706h, 06F9h, 06EFh, 06D5h, 06C0h
	dw	06B7h, 06ABh, 06A1h, 0698h, 068Ch, 067Fh, 0676h, 0669h
	dw	060Fh, 055Dh, 054Dh, 04FEh, 04B1h, 048Dh, 09A1h, 08A8h
	dw	089Ah, 088Fh, 0886h, 086Eh, 0860h, 0847h
	db	23 dup (0)		; zeros up to the next overlay
G1E5BD	ends

O060	segment para public 'CODE'
	assume	cs:O060
O060	ends
	end