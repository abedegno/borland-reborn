; /* target: seg384 */
; /* place: _BSS DS:A794 */
; /* opts: /mu */
; _BSS of LOADSYM.C. The sources declare these names extern: in C the compiler would order them by
; a hash of the names, and Borland's names are not known. A size is the distance to the next known name
DGROUP	group	_BSS
_BSS	segment word public 'BSS'
	public	PARENTBYTES
	public	SYMBOLBYTES
	public	FIRSTFREE
	public	EXTENSIONOFSYMBOLS
	public	SEGMENTBYTES
	public	TABLESINFILE
	public	PAGEPOOL
	public	LINESAT
	public	TYPESAT
	public	NAMESAT
	public	LOADSEGMENT
	public	SCOPESAT
	public	FIRSTNAME
	public	MODULESAT
	public	FILESAT
	public	CLASSESAT
	public	HEADBYTES
	public	PAGEBYTES
	public	SYMBOLSAT
	public	CORRELATIONSAT
	public	MEMBERSAT
	public	OVERLAYAT
	public	PARENTSAT
	public	OVERLOADSAT
	public	OVERLOADBYTES
	public	SEGMENTSAT
	public	FILENAMES
	public	SCOPEBYTES
	public	OVERLAID
	public	CORRELATIONBYTES
	public	MODULEBYTES
	public	FILEBYTES
	public	HASEXTENSION
	public	OWNERBEFORE
	public	CLASSBYTES
	public	FILENAMESUSED
	public	SYMBOLNUMBERS
	public	NAMESSTART
	public	NAMEHASH
	public	HASHEDNAMES
	public	LINEBYTES
	public	NAMESSIZE
	public	TYPEBYTES
	public	HEADEROFSYMBOLS
	public	TIMEOFPROGRAM
	public	HASHKEYS
	public	HASHEDSYMBOLS
	public	SYMBOLSOWNER
	public	TABLESOWNER
	public	LINKS
	public	NUMBERS
	public	MEMBERBYTES

PARENTBYTES	label	byte
	db	4 dup (?)
SYMBOLBYTES	label	byte
	db	4 dup (?)
FIRSTFREE	label	byte
	db	2 dup (?)
EXTENSIONOFSYMBOLS	label	byte
	db	32 dup (?)
SEGMENTBYTES	label	byte
	db	4 dup (?)
TABLESINFILE	label	byte
	db	2 dup (?)
PAGEPOOL	label	byte
	db	8 dup (?)
LINESAT	label	byte
	db	4 dup (?)
TYPESAT	label	byte
	db	4 dup (?)
NAMESAT	label	byte
	db	4 dup (?)
LOADSEGMENT	label	byte
	db	2 dup (?)
SCOPESAT	label	byte
	db	4 dup (?)
FIRSTNAME	label	byte
	db	2 dup (?)
MODULESAT	label	byte
	db	4 dup (?)
FILESAT	label	byte
	db	4 dup (?)
CLASSESAT	label	byte
	db	4 dup (?)
HEADBYTES	label	byte
	db	2 dup (?)
PAGEBYTES	label	byte
	db	2 dup (?)
SYMBOLSAT	label	byte
	db	4 dup (?)
CORRELATIONSAT	label	byte
	db	4 dup (?)
MEMBERSAT	label	byte
	db	4 dup (?)
OVERLAYAT	label	byte
	db	4 dup (?)
PARENTSAT	label	byte
	db	4 dup (?)
OVERLOADSAT	label	byte
	db	4 dup (?)
OVERLOADBYTES	label	byte
	db	4 dup (?)
SEGMENTSAT	label	byte
	db	4 dup (?)
FILENAMES	label	byte
	db	2 dup (?)
SCOPEBYTES	label	byte
	db	4 dup (?)
OVERLAID	label	byte
	db	2 dup (?)
CORRELATIONBYTES	label	byte
	db	4 dup (?)
MODULEBYTES	label	byte
	db	4 dup (?)
FILEBYTES	label	byte
	db	4 dup (?)
HASEXTENSION	label	byte
	db	2 dup (?)
OWNERBEFORE	label	byte
	db	2 dup (?)
CLASSBYTES	label	byte
	db	4 dup (?)
FILENAMESUSED	label	byte
	db	2 dup (?)
SYMBOLNUMBERS	label	byte
	db	8 dup (?)
NAMESSTART	label	byte
	db	2 dup (?)
NAMEHASH	label	byte
	db	2 dup (?)
HASHEDNAMES	label	byte
	db	8 dup (?)
LINEBYTES	label	byte
	db	4 dup (?)
NAMESSIZE	label	byte
	db	2 dup (?)
TYPEBYTES	label	byte
	db	4 dup (?)
HEADEROFSYMBOLS	label	byte
	db	48 dup (?)
TIMEOFPROGRAM	label	byte
	db	4 dup (?)
HASHKEYS	label	byte
	db	2 dup (?)
HASHEDSYMBOLS	label	byte
	db	2 dup (?)
SYMBOLSOWNER	label	byte
	db	2 dup (?)
TABLESOWNER	label	byte
	db	2 dup (?)
LINKS	label	byte
	db	8 dup (?)
NUMBERS	label	byte
	db	8 dup (?)
MEMBERBYTES	label	byte
	db	4 dup (?)
_BSS	ends
	end
