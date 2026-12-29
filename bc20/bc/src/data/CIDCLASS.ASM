; /* target: seg384 */
; /* place: _BSS DS:A8FE */
; /* opts: /mu */
; _BSS of CLASSES.C. The sources declare these names extern: in C the compiler would order them by
; a hash of the names, and Borland's names are not known. A size is the distance to the next known name
DGROUP	group	_BSS
_BSS	segment word public 'BSS'
	public	MEMBERSFOUND
	public	FUNCTIONSFOUND
	public	POINTSTONEAR
	public	SEENLIMIT
	public	CURRENTCLASS
	public	NOTVIRTUAL
	public	FOUNDAT
	public	HASFARTABLE
	public	SEENSTART
	public	FOUNDMEMBER
	public	SEENEND
	public	MEMBERWANTED
	public	FOUNDTYPE
	public	FOUNDBITS
	public	POINTSTOFUNCTION
	public	OBJECTAT
	public	POINTED
	public	FOUNDINCLASS
	public	FREEMEMBERS

MEMBERSFOUND	label	byte
	db	2 dup (?)
FUNCTIONSFOUND	label	byte
	db	2 dup (?)
POINTSTONEAR	label	byte
	db	2 dup (?)
SEENLIMIT	label	byte
	db	2 dup (?)
CURRENTCLASS	label	byte
	db	2 dup (?)
NOTVIRTUAL	label	byte
	db	2 dup (?)
FOUNDAT	label	byte
	db	4 dup (?)
HASFARTABLE	label	byte
	db	2 dup (?)
SEENSTART	label	byte
	db	2 dup (?)
FOUNDMEMBER	label	byte
	db	2 dup (?)
SEENEND	label	byte
	db	2 dup (?)
MEMBERWANTED	label	byte
	db	4 dup (?)
FOUNDTYPE	label	byte
	db	2 dup (?)
FOUNDBITS	label	byte
	db	2 dup (?)
POINTSTOFUNCTION	label	byte
	db	2 dup (?)
OBJECTAT	label	byte
	db	4 dup (?)
POINTED	label	byte
	db	8 dup (?)
FOUNDINCLASS	label	byte
	db	2 dup (?)
FREEMEMBERS	label	byte
	db	2 dup (?)
_BSS	ends
	end
