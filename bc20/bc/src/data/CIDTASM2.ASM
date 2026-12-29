; /* target: seg384 */
; /* place: _BSS DS:C806 */
; /* opts: /mu */
; _BSS of OPTIONS.C: for TASM. The sources declare these names extern: in C the compiler would order them by
; a hash of the names, and Borland's names are not known. A size is the distance to the next known name
DGROUP	group	_BSS
_BSS	segment word public 'BSS'
	public	TASM_OPTIONS
	public	TASM_SOURCE_NAME

TASM_OPTIONS	label	byte
	db	4 dup (?)
TASM_SOURCE_NAME	label	byte
	db	4 dup (?)
_BSS	ends
	end
