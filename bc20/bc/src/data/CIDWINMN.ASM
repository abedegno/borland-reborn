; /* target: seg384 */
; /* place: _DATA DS:865C */
; /* opts: /mu */
; /* in 3.0: 76 at 29C6 */
; signature of a block of settings, as Borland's installation programs look for them (BORLANDC, IDE, DEBUG, TEDIT and TLINK have one too): version 1, length 000Dh (0012h in 3.0), kind 2, name (inferred). No code uses it
DGROUP	group	_DATA
_DATA	segment word public 'DATA'

ifdef	TC101
	db	'$*$*$*',2
	dw	000Ch
else
	db	'$*$*$*',1
ifdef	BC30
	dw	0012h
else
	dw	000Dh
endif
endif
	db	2,'WINMAN',0,0
_DATA	ends
	end
