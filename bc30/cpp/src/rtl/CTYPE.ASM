; segment: 19 at 2134
; in BCC: 8 at 5DCE
; opts: /ml
; CTYPE.ASM: what each character is, for the macros isalpha() and so on, and a text that DVPRINTF needs.
; 1 space, 2 digit, 4 upper case, 8 lower case, 10h hexadecimal digit, 20h control character
DGROUP		group	_DATA
_DATA		segment	word public 'DATA'
		public	_CTYPE, CHAR_TYPES, LONG_MIN_DIGITS
_CTYPE		db	0		; for EOF, -1
CHAR_TYPES	label	byte
		db	20h, 20h, 20h, 20h, 20h, 20h, 20h, 20h, 20h, 21h, 21h, 20h, 20h, 20h, 20h, 20h	; 00h
		db	20h, 20h, 20h, 20h, 20h, 20h, 20h, 20h, 20h, 20h, 20h, 20h, 20h, 20h, 20h, 20h	; 10h
		db	1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	; 20h
		db	2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0	; 30h
		db	0, 14h, 14h, 14h, 14h, 14h, 14h, 4, 4, 4, 4, 4, 4, 4, 4, 4	; 40h
		db	4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 0, 0, 0, 0, 0	; 50h
		db	0, 18h, 18h, 18h, 18h, 18h, 18h, 8, 8, 8, 8, 8, 8, 8, 8, 8	; 60h
		db	8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 8, 0, 0, 0, 0, 20h	; 70h
		db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	; 80h
		db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	; 90h
		db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	; A0h
		db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	; B0h
		db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	; C0h
		db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	; D0h
		db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	; E0h
		db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	; F0h
		even
LONG_MIN_DIGITS	db	'2147483648', 0
_DATA		ends
		end
