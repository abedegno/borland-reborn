	.286p
	locals

O167	segment byte public 'CODE'
	assume	cs:O167
O167	ends

; the relocation table of overlay O167: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G74310	segment byte public 'CODE'
	dw	03D7h, 0390h, 0359h, 0353h, 034Dh, 0342h, 033Ah, 032Eh	;@74310
	dw	031Eh, 0317h, 030Ch, 0306h, 02F5h, 02DFh, 02D1h, 0261h
	dw	0225h, 01F2h, 01ECh, 01E3h, 01ACh, 0166h, 010Fh, 00C9h
	dw	008Eh, 007Eh, 0061h, 0054h, 07FDh, 07F7h, 07EAh, 07CEh
	dw	07C8h, 07B4h, 07AEh, 0781h, 077Bh, 0764h, 06BCh, 06B6h
	dw	069Fh, 0699h, 0693h, 0668h, 0656h, 064Bh, 0639h, 062Fh
	dw	0620h, 060Eh, 0603h, 05F4h, 05E2h, 05ACh, 058Ah, 053Dh
	dw	052Ch, 0515h, 050Fh, 0509h, 04FEh, 04F6h, 04EAh, 04DAh
	dw	04D3h, 04C8h, 04C2h, 04B1h, 04ABh, 0498h, 048Ah, 0462h
	dw	0BB9h, 0BA5h, 0B86h, 0B51h, 0B4Bh, 0B45h, 0B36h, 0B30h
	dw	0B22h, 0B1Ch, 0B11h, 0B0Bh, 0AFDh, 0AF6h, 0AE6h, 0AD4h
	dw	0ABFh, 0A89h, 0A53h, 0A4Dh, 0A47h, 0A38h, 0A32h, 0A0Eh
	dw	0A08h, 09FEh, 0960h, 0954h, 0948h, 092Fh, 091Dh, 0912h
	dw	0900h, 08F6h, 08B6h, 08A1h, 0865h, 083Dh, 0803h, 0C03h
G74310	ends

O168	segment para public 'CODE'
	assume	cs:O168
O168	ends
	end