	.286p
	locals

O063	segment byte public 'CODE'
	assume	cs:O063
O063	ends

; the relocation table of overlay O063: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G22C3E	segment byte public 'CODE'
	dw	03FBh, 03F3h, 03D3h, 0370h, 0352h, 0339h, 0331h, 0311h	;@22C3E
	dw	02DEh, 0225h, 0103h, 00E7h, 0095h, 0083h, 002Ch, 0010h
	dw	05DAh, 05BCh, 05B0h, 0562h, 0556h, 04D8h, 04CAh, 0494h
	dw	0488h, 047Ch, 043Ah, 0411h, 0A1Bh, 09E1h, 099Ch, 0994h
	dw	098Ch, 096Bh, 0958h, 08FAh, 0F70h, 0F5Ch, 0F48h, 0EC1h
	dw	0EB7h, 0EB0h, 0E6Ch, 0E62h, 0E5Bh, 0D9Eh, 0D8Eh, 1094h
	dw	107Bh, 1069h, 105Eh, 1055h, 1050h, 1037h
G22C3E	ends

O064	segment para public 'CODE'
	assume	cs:O064
O064	ends
	end