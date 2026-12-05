	.286p
	locals

O105	segment byte public 'CODE'
	assume	cs:O105
O105	ends

; the relocation table of overlay O105: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G45833	segment byte public 'CODE'
	dw	0016h, 0098h, 00DDh, 0125h, 01F2h, 022Ah, 023Bh, 02BCh	;@45833
	dw	0313h, 031Eh, 0397h, 03D9h, 03F7h, 0413h, 047Fh, 0510h
	dw	051Ah, 0540h, 0558h, 0562h, 057Ch, 058Bh, 05B9h, 05C3h
	dw	05D8h, 05FBh, 0633h, 0641h, 068Eh, 06E4h, 0710h, 073Dh
	dw	074Bh, 0790h, 07E4h, 0847h, 0855h, 0870h, 08A7h, 08C9h
	dw	08D5h, 08FCh, 0909h, 0918h, 0920h, 0943h, 099Ch, 09B8h
	dw	09C5h, 09D5h, 09E7h, 09FCh, 0A47h, 0A59h, 0A68h, 0A80h
	dw	0A87h, 0A98h, 0AEBh, 0B00h, 0B2Fh, 0B55h, 0B8Fh, 0BBAh
	dw	0BEFh, 0C0Ch, 0C19h, 0C24h, 0C3Dh, 0CDAh, 0CF7h, 0D98h
	dw	0DFBh, 0E29h, 0E53h, 0E81h, 0EC0h, 0EDAh, 0EF0h, 0F00h
	dw	0F07h, 0F19h, 0F62h, 0FBCh, 0FECh, 1047h, 1062h, 1096h
	dw	10C4h, 10F8h, 117Ch, 11D3h, 11FEh, 1221h, 127Dh, 12CBh
	dw	12F8h, 1310h, 132Bh, 13A2h, 13EFh, 141Ch, 1432h, 1444h
	dw	14C5h, 150Eh, 152Eh, 1574h, 1594h
	db	99 dup (0)		; zeros up to the next overlay
G45833	ends

O106	segment para public 'CODE'
	assume	cs:O106
O106	ends
	end