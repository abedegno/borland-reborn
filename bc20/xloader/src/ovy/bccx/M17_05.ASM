	.286p
	locals

O083	segment byte public 'CODE'
	assume	cs:O083
O083	ends

; the relocation table of overlay O083: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G34C79	segment byte public 'CODE'
	dw	0398h, 0382h, 036Bh, 0349h, 0339h, 030Ah, 02DFh, 02D3h	;@34C79
	dw	02C5h, 0258h, 024Fh, 0245h, 0227h, 0215h, 020Ch, 0202h
	dw	01EBh, 01C8h, 01A6h, 016Ah, 010Ch, 0104h, 00EBh, 00D6h
	dw	00C4h, 009Bh, 0086h, 0079h, 0042h, 077Fh, 071Ah, 06E2h
	dw	0630h, 05D8h, 0568h, 0557h, 04D5h, 04C9h, 04BEh, 04ADh
	dw	04A6h, 049Fh, 047Bh, 0426h, 0414h, 0409h, 0401h, 092Bh
	dw	0923h, 091Eh, 0919h, 090Ah, 0829h, 081Eh, 0816h
G34C79	ends

O084	segment para public 'CODE'
	assume	cs:O084
O084	ends
	end