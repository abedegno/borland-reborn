; /* target: seg384 */
; /* place: _BSS DS:A954 */
; /* opts: /mu */
; _BSS of SHOWVAL.C. The sources declare these names extern: in C the compiler would order them by
; a hash of the names, and Borland's names are not known. A size is the distance to the next known name
DGROUP	group	_BSS
_BSS	segment word public 'BSS'
	public	REPEATCOUNT
	public	NEARSEGMENT
	public	MOREROOM
	public	OUTPUTSEGMENT
	public	OUTPUTEND
	public	OUTPUTAT

REPEATCOUNT	label	byte
	db	2 dup (?)
NEARSEGMENT	label	byte
	db	4 dup (?)
MOREROOM	label	byte
	db	4 dup (?)
OUTPUTSEGMENT	label	byte
	db	4 dup (?)
OUTPUTEND	label	byte
	db	4 dup (?)
OUTPUTAT	label	byte
	db	2 dup (?)
_BSS	ends
	end
