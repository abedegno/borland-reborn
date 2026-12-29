; /* target: seg384 */
; /* place: _BSS DS:D2F2 */
; /* opts: /mu */
; _BSS of INPUT.C. The sources declare these names extern: in C the compiler would order them by
; a hash of the names, and Borland's names are not known. A size is the distance to the next known name
DGROUP	group	_BSS
_BSS	segment word public 'BSS'
	public	LINES_COMPILED

LINES_COMPILED	label	byte
	db	2 dup (?)
_BSS	ends
	end
