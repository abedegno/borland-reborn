	.286p
	locals

O127	segment byte public 'CODE'
	assume	cs:O127
O127	ends

; the relocation table of overlay O127: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G56EFF	segment byte public 'CODE'
	dw	03E1h, 037Fh, 0354h, 032Ch, 02FFh, 02EAh, 02D5h, 02A0h	;@56EFF
	dw	028Bh, 0274h, 025Ah, 023Fh, 0224h, 0209h, 01EEh, 01D3h
	dw	01ADh, 01A0h, 019Bh, 0110h, 00CAh, 007Dh, 006Ah, 0040h
	dw	0039h, 001Eh, 07EBh, 07C7h, 079Bh, 077Eh, 076Bh, 0760h
	dw	0712h, 06F5h, 06E3h, 0697h, 068Ch, 0651h, 062Eh, 061Ch
	dw	060Bh, 05DBh, 05BAh, 0577h, 054Eh, 048Bh, 0469h, 0413h
	dw	0BF4h, 0BB5h, 0B71h, 0B51h, 0ACBh, 0A5Fh, 09F8h, 09D2h
	dw	098Ch, 0973h, 0957h, 094Eh, 092Ch, 090Fh, 0904h, 0839h
	dw	0820h, 0817h, 0FB5h, 0F9Fh, 0F90h, 0F63h, 0F2Ch, 0F0Ah
	dw	0EB5h, 0E9Ah, 0E90h, 0E76h, 0E35h, 0DF9h, 0DB5h, 0D96h
	dw	0D7Bh, 0D5Dh, 0D54h, 0D37h, 0D00h, 0CD4h, 0CB9h, 0CA8h
	dw	0C84h, 0C65h, 0C28h, 13E4h, 1397h, 138Ch, 1363h, 1318h
	dw	1311h, 11EDh, 11D0h, 11B1h, 1183h, 1158h, 1099h, 1080h
	dw	1073h, 1040h, 17F3h, 178Eh, 175Bh, 1730h, 1729h, 16FFh
	dw	1697h, 167Ah, 1633h, 1628h, 15ABh, 15A0h, 154Ch, 14E0h
	dw	147Eh, 1456h, 142Eh, 1BD8h, 1BAAh, 1B8Dh, 1B72h, 1B59h
	dw	1B2Dh, 1B22h, 1AFFh, 1AF4h, 1AAAh, 1A9Fh, 1A88h, 1A70h
	dw	1A65h, 1A3Ah, 19ADh, 1996h, 198Ch, 197Dh, 193Ch, 18D3h
	dw	18C6h, 1857h, 1FBCh, 1F7Dh, 1F72h, 1F39h, 1F2Eh, 1EF6h
	dw	1ED5h, 1EA4h, 1E76h, 1E64h, 1E44h, 1DEAh, 1D64h, 1CEDh
	dw	1CE2h, 1CB1h, 1C53h, 1C2Dh, 1C18h, 2339h, 230Ah, 22CBh
	dw	22B2h, 2290h, 2281h, 2260h, 2243h, 21E2h, 21B0h, 218Eh
	dw	20FFh, 20BCh, 2097h, 2083h, 2051h, 2037h, 27F6h, 27ADh
	dw	2769h, 2757h, 274Fh, 2744h, 272Ch, 271Bh, 26CEh, 26BFh
	dw	2662h, 254Dh, 240Fh, 2B90h, 2B69h, 2B62h, 2B55h, 2AE9h
	dw	2AD6h, 2AC2h, 2AB1h, 2A6Bh, 2A5Dh, 2A2Bh, 2A1Fh, 2958h
	dw	28B8h, 2850h, 2828h, 2822h, 2809h
	db	39 dup (0)		; zeros up to the next overlay
G56EFF	ends

O128	segment para public 'CODE'
	assume	cs:O128
O128	ends
	end