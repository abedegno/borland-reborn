	.286p
	locals

O162	segment byte public 'CODE'
	assume	cs:O162
O162	ends

; the relocation table of overlay O162: the offsets of the segment words in its code,
; for the overlay manager to fix when it loads it (as TLINK's /o wrote them, one 1 KB data
; record after another, each in descending order)
G70999	segment byte public 'CODE'
	dw	03FBh, 03DFh, 03D3h, 03C7h, 03A5h, 035Bh, 0137h, 004Fh	;@70999
	dw	002Ch, 07DAh, 07B2h, 0798h, 0776h, 0742h, 0720h, 06FBh
	dw	06D7h, 06B2h, 0698h, 067Fh, 0665h, 0628h, 05E7h, 0555h
	dw	0524h, 050Ah, 04CFh, 049Eh, 0472h, 0447h, 0430h, 041Eh
	dw	0407h, 0BE4h, 0BBCh, 0BAAh, 0B89h, 0B4Ah, 0B30h, 0B08h
	dw	0AA9h, 0A95h, 0A84h, 0A6Ch, 0A39h, 0A20h, 09D5h, 099Ah
	dw	096Bh, 0941h, 08DAh, 08ABh, 088Fh, 087Fh, 086Ah, 0834h
	dw	0FC7h, 0F91h, 0F6Eh, 0F4Ah, 0F26h, 0F05h, 0ED8h, 0E9Ch
	dw	0E8Dh, 0E5Eh, 0E40h, 0E20h, 0D26h, 0CD0h, 0CBFh, 0C9Dh
	dw	0C6Bh, 0C5Ah, 0C19h, 0C07h, 11CBh, 11B4h, 1192h, 1166h
	dw	114Bh, 110Fh, 1094h, 107Bh, 1045h
G70999	ends

MARK_70A50	segment para public 'CODE'
	db	0			; an overlay of one byte: a mark (bcc's OPTIONS.C)	;@70A50
MARK_70A50	ends

MARK_70A60	segment para public 'CODE'
	db	0			; an overlay of one byte: a mark (bcc's OPTIONS.C)	;@70A60
MARK_70A60	ends

O165	segment para public 'CODE'
	assume	cs:O165
O165	ends
	end