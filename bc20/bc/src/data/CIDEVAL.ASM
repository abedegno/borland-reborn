; /* target: seg384 */
; /* place: _BSS DS:A930 */
; /* opts: /mu */
; _BSS of EVALUATE.C. The sources declare these names extern: in C the compiler would order them by
; a hash of the names, and Borland's names are not known. A size is the distance to the next known name
DGROUP	group	_BSS
_BSS	segment word public 'BSS'
	public	TEXTSEGMENT
	public	CONSTANTVALUE
	public	CONDITIONSEGMENT
	public	NEWVALUESEGMENT
	public	EVALUATION_COUNT
	public	RESULTTYPE
	public	EVALDEPTH
	public	RESULTWIDTH
	public	RESULTAT
	public	RESULTSHIFT
	public	DIGITSWANTED
	public	RESULTISERROR
	public	RESULTTEXT
	public	CALLER_OWNER_TAG

TEXTSEGMENT	label	byte
	db	2 dup (?)
CONSTANTVALUE	label	byte
	db	10 dup (?)
CONDITIONSEGMENT	label	byte
	db	2 dup (?)
NEWVALUESEGMENT	label	byte
	db	2 dup (?)
EVALUATION_COUNT	label	byte
	db	2 dup (?)
RESULTTYPE	label	byte
	db	2 dup (?)
EVALDEPTH	label	byte
	db	1 dup (?)
RESULTWIDTH	label	byte
	db	1 dup (?)
RESULTAT	label	byte
	db	4 dup (?)
RESULTSHIFT	label	byte
	db	1 dup (?)
DIGITSWANTED	label	byte
	db	1 dup (?)
RESULTISERROR	label	byte
	db	2 dup (?)
RESULTTEXT	label	byte
	db	4 dup (?)
CALLER_OWNER_TAG	label	byte
	db	2 dup (?)
_BSS	ends
	end
