	.286p
	locals

O121	segment byte public 'CODE'
	assume	cs:O121
O121	ends

; the relocation table of overlay O121: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G51325	segment byte public 'CODE'
	dw	03C0h, 036Ah, 030Eh, 02D9h, 02ACh, 02A0h, 0293h, 027Eh	;@51325
	dw	019Dh, 013Ah, 0114h, 00E2h, 00CBh, 00B2h, 00A7h, 009Ah
	dw	0081h, 0050h, 004Bh, 003Ah, 07F0h, 07E9h, 07E2h, 07DBh
	dw	07D4h, 07BAh, 07A5h, 079Eh, 077Eh, 0777h, 075Fh, 0705h
	dw	06EAh, 06BFh, 06B5h, 063Ah, 0613h, 060Eh, 05F7h, 05E0h
	dw	05D5h, 05C6h, 05BEh, 05A4h, 0593h, 0575h, 053Fh, 052Fh
	dw	0511h, 04F6h, 04A6h, 042Bh, 0B84h, 0B7Bh, 0B69h, 0B60h
	dw	0B42h, 0B27h, 0ACAh, 0A88h, 0A7Ah, 0A6Eh, 0A60h, 0991h
	dw	0986h, 0978h, 0966h, 0904h, 08E1h, 08BDh, 083Ah, 0815h
	dw	080Ah, 0C39h
G51325	ends

O122	segment para public 'CODE'
	assume	cs:O122
O122	ends
	end