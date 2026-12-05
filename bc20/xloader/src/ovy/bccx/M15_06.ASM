	.286p
	locals

O072	segment byte public 'CODE'
	assume	cs:O072
O072	ends

; the relocation table of overlay O072: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G2E45E	segment byte public 'CODE'
	dw	03F6h, 03D3h, 0363h, 0353h, 034Bh, 0343h, 033Bh, 032Ch	;@2E45E
	dw	031Ch, 030Ah, 02FFh, 02F6h, 02EBh, 02E2h, 02C9h, 02BAh
	dw	0293h, 0286h, 024Ch, 01E6h, 0196h, 018Eh, 017Fh, 0142h
	dw	0118h, 00F3h, 00E7h, 00D9h, 00BAh, 00A8h, 0091h, 007Ch
	dw	0077h, 006Ah, 0019h, 07E4h, 07D4h, 07B1h, 0799h, 0783h
	dw	076Dh, 0747h, 0730h, 070Ah, 0705h, 06ABh, 069Dh, 067Eh
	dw	0653h, 0641h, 062Fh, 05FDh, 05E3h, 05CAh, 05AAh, 04F6h
	dw	04A5h, 0499h, 048Bh, 047Bh, 0452h, 0449h, 043Fh, 0431h
	dw	041Fh, 0412h, 0406h, 0BF9h, 0B73h, 0B68h, 0B46h, 0B27h
	dw	0B02h, 0A6Dh, 0A14h, 093Eh, 092Fh, 0915h, 08E4h, 08D0h
	dw	08BEh, 089Fh, 089Ah, 088Eh, 086Ah, 0FE3h, 0FCBh, 0FADh
	dw	0F82h, 0F70h, 0F50h, 0F3Fh, 0F22h, 0F0Ah, 0EF9h, 0EDFh
	dw	0EC6h, 0EB6h, 0E97h, 0E85h, 0E1Ch, 0E11h, 0DF6h, 0DE1h
	dw	0DC6h, 0DAFh, 0D9Ch, 0CFEh, 0CA4h, 0C90h, 0C1Bh, 13D4h
	dw	13CAh, 13AAh, 1376h, 1316h, 12F7h, 12EAh, 126Fh, 124Bh
	dw	1237h, 122Ah, 1214h, 11E0h, 11C7h, 11ACh, 1195h, 1187h
	dw	1167h, 1101h, 10F3h, 10D4h, 10C6h, 10ABh, 1086h, 1061h
	dw	1015h, 0FFFh, 17F1h, 17E4h, 17D1h, 17B6h, 17ADh, 176Fh
	dw	172Eh, 1719h, 1714h, 16F2h, 16E6h, 16CBh, 1682h, 15F5h
	dw	15CDh, 15C8h, 1571h, 153Dh, 14EBh, 14CBh, 144Ch, 1403h
	dw	1B5Eh, 1B28h, 1AF0h, 19CCh, 197Fh, 197Ah, 192Ah, 18EAh
	dw	1848h, 1817h, 1803h, 1F83h, 1F69h, 1F5Ch, 1F40h, 1F3Bh
	dw	1F04h, 1EF4h, 1EC1h, 1E74h, 1E2Fh, 1E11h, 1DE2h, 1D32h
	dw	1D05h
	db	16 dup (0)		; zeros up to the next overlay
G2E45E	ends
	end
