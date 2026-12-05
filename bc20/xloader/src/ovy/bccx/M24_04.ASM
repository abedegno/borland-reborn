	.286p
	locals

O128	segment byte public 'CODE'
	assume	cs:O128
O128	ends

; the relocation table of overlay O128: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G59FA3	segment byte public 'CODE'
	dw	03C6h, 038Ch, 0352h, 0318h, 01DEh, 0183h, 0165h, 0133h	;@59FA3
	dw	00F6h, 002Eh, 07EDh, 07DCh, 07A9h, 078Bh, 074Eh, 0734h
	dw	0700h, 06FAh, 06ABh, 067Ch, 0654h, 05FDh, 05DFh, 057Bh
	dw	0545h, 053Fh, 0521h, 04D8h, 048Fh, 0455h, 041Bh, 0BEDh
	dw	0BD9h, 0BB6h, 0BABh, 0B6Bh, 0B1Dh, 0AE7h, 0AB7h, 0AA3h
	dw	0A75h, 0A3Ah, 0A12h, 09E6h, 0964h, 0925h, 090Eh, 08FFh
	dw	08ECh, 08D0h, 08C0h, 08B8h, 08A0h, 0884h, 0864h, 0833h
	dw	0814h, 0FECh, 0FCCh, 0FC1h, 0F98h, 0F56h, 0F23h, 0F0Dh
	dw	0ED6h, 0EADh, 0E8Ah, 0E4Bh, 0E11h, 0DF3h, 0DB9h, 0DAAh
	dw	0DA3h, 0D86h, 0D66h, 0D56h, 0D39h, 0D28h, 0CDCh, 0CD1h
	dw	0CBAh, 0C91h, 0C6Bh, 0C60h, 0C34h, 13EBh, 13D2h, 13C5h
	dw	13AEh, 13A1h, 1372h, 1333h, 1308h, 1264h, 1258h, 11ECh
	dw	11ACh, 1154h, 1136h, 17FBh, 175Ah, 1687h, 166Ch, 1660h
	dw	1652h, 1647h, 15F6h, 15CFh, 1505h, 147Ch, 13FFh, 1BDDh
	dw	1B27h, 1A04h, 19C5h, 19BDh, 196Eh, 1958h, 193Bh, 191Fh
	dw	18FDh, 18EEh, 180Fh, 1FBEh, 1F69h, 1EF3h, 1EB4h, 1E30h
	dw	1D34h, 1CC3h, 1CA4h, 1C5Ah, 1C4Eh, 23D7h, 23CAh, 2367h
	dw	21DDh, 2194h, 2168h, 2152h, 208Dh, 2024h, 27E5h, 27CEh
	dw	27C6h, 2786h, 2779h, 273Fh, 270Eh, 26B3h, 2696h, 268Bh
	dw	261Eh, 25E6h, 25A7h, 255Bh, 24FFh, 24DDh, 249Ch, 248Fh
	dw	2440h, 2418h, 2BD5h, 2B98h, 2B76h, 2AD7h, 29BFh, 2994h
	dw	289Eh, 2E83h, 2E71h, 2E61h, 2E39h, 2E23h, 2E0Ah, 2D15h
	dw	2D0Ah, 2C8Eh, 2C5Bh, 2C27h
	db	85 dup (0)		; zeros up to the next overlay
G59FA3	ends

O129	segment para public 'CODE'
	assume	cs:O129
O129	ends
	end