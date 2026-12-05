	.286p
	locals

O162	segment byte public 'CODE'
	assume	cs:O162
O162	ends

G70999	segment byte public 'CODE'
	db	0FBh, 3, 0DFh, 3, 0D3h, 3, 0C7h, 3, 0A5h, 3, 5Bh, 3, 37h, 1, 4Fh	;@70999
	db	0, 2Ch, 0, 0DAh, 7, 0B2h, 7, 98h, 7, 76h, 7, 42h, 7, 20h, 7, 0FBh
	db	6, 0D7h, 6, 0B2h, 6, 98h, 6, 7Fh, 6, 65h, 6, 28h, 6, 0E7h, 5, 55h
	db	5, 24h, 5, 0Ah, 5, 0CFh, 4, 9Eh, 4, 72h, 4, 47h, 4, 30h, 4, 1Eh
	db	4, 7, 4, 0E4h, 0Bh, 0BCh, 0Bh, 0AAh, 0Bh, 89h, 0Bh, 4Ah, 0Bh, 30h
	db	0Bh, 8, 0Bh, 0A9h, 0Ah, 95h, 0Ah, 84h, 0Ah, 6Ch, 0Ah, 39h, 0Ah
	db	20h, 0Ah, 0D5h, 9, 9Ah, 9, 6Bh, 9, 41h, 9, 0DAh, 8, 0ABh, 8, 8Fh
	db	8, 7Fh, 8, 6Ah, 8, 34h, 8, 0C7h, 0Fh, 91h, 0Fh, 6Eh, 0Fh, 4Ah
	db	0Fh, 26h, 0Fh, 5, 0Fh, 0D8h, 0Eh, 9Ch, 0Eh, 8Dh, 0Eh, 5Eh, 0Eh
	db	40h, 0Eh, 20h, 0Eh, 26h, 0Dh, 0D0h, 0Ch, 0BFh, 0Ch, 9Dh, 0Ch, 6Bh
	db	0Ch, 5Ah, 0Ch, 19h, 0Ch, 7, 0Ch, 0CBh, 11h, 0B4h, 11h, 92h, 11h
	db	66h, 11h, 4Bh, 11h, 0Fh, 11h, 94h, 10h, 7Bh, 10h, 45h, 10h, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0
G70999	ends

O165	segment para public 'CODE'
	assume	cs:O165
O165	ends
	end