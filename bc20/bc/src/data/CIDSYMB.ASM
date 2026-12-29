; /* target: seg384 */
; /* place: _BSS DS:A6EC */
; /* opts: /mu */
; _BSS of SYMBOLS.C and FRAMES.C: the tables of the debug information, and the function in question. The sources declare these names extern: in C the compiler would order them by
; a hash of the names, and Borland's names are not known. A size is the distance to the next known name
DGROUP	group	_BSS
_BSS	segment word public 'BSS'
	public	FOUNDLINE
	public	FOUNDSYMBOL
	public	FOUNDTHIS
	public	FRAMEBP
	public	FRAMECS
	public	SEGMENTS
	public	FRAMEIP
	public	SHOWFLAGS
	public	CALLERSI
	public	CALLERDI
	public	MEMBERNAME
	public	FRAMESP
	public	CURRENTMODULE
	public	CURRENTSCOPE
	public	SCOPEFUNCTION
	public	PLACEFLAGS
	public	CALLERBP
	public	CALLERCS
	public	DEBUG_PROGRAM_STATE
	public	FOUNDNUMBER
	public	CALLERIP
	public	DEBUG_LANGUAGE
	public	FOUNDSCOPE
	public	OVERLOADS
	public	CALLERSP
	public	SCOPES
	public	CORRELATIONS
	public	FUNCTIONNUMBER
	public	MODULES
	public	SYMBOLSLOADED
	public	FILES
	public	CURRENTFUNCTION
	public	CLASSES
	public	DEBUG_PLACE
	public	OUTERSCOPE
	public	FRAMESI
	public	FRAMEDI
	public	LINES
	public	NAMES
	public	TYPES
	public	MODULEOFLINE
	public	SEGMENTOFLINE
	public	NAMELENGTH
	public	NEARESTLINE
	public	NAMEOFFSETS
	public	NOFRAME
	public	MEMBERS
	public	PARENTS
	public	SYMBOLS
	public	SAVEDREGISTERS
	public	DEBUGGED_REGISTERS
	public	DEBUG_DATA_SEGMENT

FOUNDLINE	label	byte
	db	4 dup (?)
FOUNDSYMBOL	label	byte
	db	9 dup (?)
FOUNDTHIS	label	byte
	db	9 dup (?)
FRAMEBP	label	byte
	db	2 dup (?)
FRAMECS	label	byte
	db	2 dup (?)
SEGMENTS	label	byte
	db	2 dup (?)
FRAMEIP	label	byte
	db	2 dup (?)
SHOWFLAGS	label	byte
	db	2 dup (?)
CALLERSI	label	byte
	db	4 dup (?)
CALLERDI	label	byte
	db	4 dup (?)
MEMBERNAME	label	byte
	db	4 dup (?)
FRAMESP	label	byte
	db	2 dup (?)
CURRENTMODULE	label	byte
	db	2 dup (?)
CURRENTSCOPE	label	byte
	db	2 dup (?)
SCOPEFUNCTION	label	byte
	db	2 dup (?)
PLACEFLAGS	label	byte
	db	2 dup (?)
CALLERBP	label	byte
	db	2 dup (?)
CALLERCS	label	byte
	db	2 dup (?)
DEBUG_PROGRAM_STATE	label	byte
	db	2 dup (?)
FOUNDNUMBER	label	byte
	db	2 dup (?)
CALLERIP	label	byte
	db	2 dup (?)
DEBUG_LANGUAGE	label	byte
	db	2 dup (?)
FOUNDSCOPE	label	byte
	db	2 dup (?)
OVERLOADS	label	byte
	db	2 dup (?)
CALLERSP	label	byte
	db	2 dup (?)
SCOPES	label	byte
	db	2 dup (?)
CORRELATIONS	label	byte
	db	2 dup (?)
FUNCTIONNUMBER	label	byte
	db	2 dup (?)
MODULES	label	byte
	db	2 dup (?)
SYMBOLSLOADED	label	byte
	db	2 dup (?)
FILES	label	byte
	db	2 dup (?)
CURRENTFUNCTION	label	byte
	db	10 dup (?)
CLASSES	label	byte
	db	2 dup (?)
DEBUG_PLACE	label	byte
	db	2 dup (?)
OUTERSCOPE	label	byte
	db	6 dup (?)
FRAMESI	label	byte
	db	4 dup (?)
FRAMEDI	label	byte
	db	4 dup (?)
LINES	label	byte
	db	2 dup (?)
NAMES	label	byte
	db	2 dup (?)
TYPES	label	byte
	db	2 dup (?)
MODULEOFLINE	label	byte
	db	4 dup (?)
SEGMENTOFLINE	label	byte
	db	4 dup (?)
NAMELENGTH	label	byte
	db	2 dup (?)
NEARESTLINE	label	byte
	db	2 dup (?)
NAMEOFFSETS	label	byte
	db	2 dup (?)
NOFRAME	label	byte
	db	2 dup (?)
MEMBERS	label	byte
	db	2 dup (?)
PARENTS	label	byte
	db	2 dup (?)
SYMBOLS	label	byte
	db	2 dup (?)
SAVEDREGISTERS	label	byte
DEBUGGED_REGISTERS	label	byte
	db	14 dup (?)
DEBUG_DATA_SEGMENT	label	byte
	db	14 dup (?)
_BSS	ends
	end
