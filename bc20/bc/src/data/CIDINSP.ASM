; /* target: seg384 */
; /* place: _BSS DS:A89C */
; /* opts: /mu */
; _BSS of INSPITEM.C. The sources declare these names extern: in C the compiler would order them by
; a hash of the names, and Borland's names are not known. A size is the distance to the next known name
DGROUP	group	_BSS
_BSS	segment word public 'BSS'
	public	SYMBOLAGAIN
	public	NEXTNAME
	public	DATASEGMENT
	public	STACKSEGMENT
	public	NAMESARESAVED
	public	NAMESAREREPEATED
	public	SAVEDNAMES
	public	MAINSEGMENT
	public	ITEMUSED
	public	ITEMSIZE
	public	EVALUATION_JUMP_BUFFER
	public	ITEMBLOCK
	public	ROOMLEFT
	public	SHOWNSIZE
	public	ERRNOSEGMENT
	public	DECLARATIONLENGTH
	public	DECLARATIONTEXT
	public	DECLARATIONEND
	public	VALUESTART

SYMBOLAGAIN	label	byte
	db	50 dup (?)
NEXTNAME	label	byte
	db	2 dup (?)
DATASEGMENT	label	byte
	db	2 dup (?)
STACKSEGMENT	label	byte
	db	2 dup (?)
NAMESARESAVED	label	byte
	db	1 dup (?)
NAMESAREREPEATED	label	byte
	db	1 dup (?)
SAVEDNAMES	label	byte
	db	2 dup (?)
MAINSEGMENT	label	byte
	db	2 dup (?)
ITEMUSED	label	byte
	db	2 dup (?)
ITEMSIZE	label	byte
	db	2 dup (?)
EVALUATION_JUMP_BUFFER	label	byte
	db	14 dup (?)
ITEMBLOCK	label	byte
	db	4 dup (?)
ROOMLEFT	label	byte
	db	2 dup (?)
SHOWNSIZE	label	byte
	db	2 dup (?)
ERRNOSEGMENT	label	byte
	db	2 dup (?)
DECLARATIONLENGTH	label	byte
	db	2 dup (?)
DECLARATIONTEXT	label	byte
	db	2 dup (?)
DECLARATIONEND	label	byte
	db	2 dup (?)
VALUESTART	label	byte
	db	2 dup (?)
_BSS	ends
	end
