; PATTERNS.ASM: the fill patterns, eight rows of eight pixels each. All drivers have this module.

	public	fillPatterns, userPattern

CODE	segment	para public 'CODE'

fillPatterns	db	0FFh, 0FFh, 0, 0, 0FFh, 0FFh, 0, 0	; 2: lines
		db	1, 2, 4, 8, 10h, 20h, 40h, 80h		; 3: light slashes
		db	0E0h, 0C1h, 83h, 7, 0Eh, 1Ch, 38h, 70h	; 4: slashes
		db	0F0h, 78h, 3Ch, 1Eh, 0Fh, 87h, 0C3h, 0E1h ; 5: backslashes
		db	0A5h, 0D2h, 69h, 0B4h, 5Ah, 2Dh, 96h, 4Bh ; 6: light backslashes
		db	0FFh, 88h, 88h, 88h, 0FFh, 88h, 88h, 88h ; 7: hatch
		db	81h, 42h, 24h, 18h, 18h, 24h, 42h, 81h	; 8: cross hatch
		db	0CCh, 33h, 0CCh, 33h, 0CCh, 33h, 0CCh, 33h ; 9: interleaved
		db	80h, 0, 8, 0, 80h, 0, 8, 0		; 10: wide dots
		db	88h, 0, 22h, 0, 88h, 0, 22h, 0		; 11: close dots
userPattern	db	8 dup (0FFh)				; 12: the program's own
CODE	ends

	end
