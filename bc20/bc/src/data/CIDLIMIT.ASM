; /* target: seg384 */
; /* place: _BSS DS:C7EA */
; /* opts: /mu */
; _BSS of OPTIONS.C. The sources declare these names extern: in C the compiler would order them by
; a hash of the names, and Borland's names are not known. A size is the distance to the next known name
DGROUP	group	_BSS
_BSS	segment word public 'BSS'
	public	IDE_MEMORY_LIMIT

IDE_MEMORY_LIMIT	label	byte
	db	4 dup (?)
_BSS	ends
	end
