; /* target: seg384 */
; /* place: _DATA DS:865C */
; /* opts: /mu */
; signature of a block of settings, as Borland's installation programs look for them (BORLANDC, IDE, DEBUG, TEDIT and TLINK have one too): version 1, length 000Dh, kind 2, name (inferred). No code uses it
DGROUP	group	_DATA
_DATA	segment word public 'DATA'

	db	'$*$*$*',1
	dw	000Dh
	db	2,'WINMAN',0,0
_DATA	ends
	end
