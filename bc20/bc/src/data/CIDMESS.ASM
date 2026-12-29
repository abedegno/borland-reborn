; /* target: seg384 */
; /* place: _BSS DS:A6B8 */
; /* opts: /mu */
; _BSS of MESSAGE.C: its messages, and the place that the compiler reports. The sources declare these names extern: in C the compiler would order them by
; a hash of the names, and Borland's names are not known. A size is the distance to the next known name
DGROUP	group	_BSS
_BSS	segment word public 'BSS'
	public	MESSAGEINDEX
	public	LOGICAL_LINE
	public	MESSAGEGROUP
	public	TRACKEDLINES
	public	CURRENT_FILE_POOL
	public	MESSAGENUMBER
	public	LINKLIMITNUMBER
	public	MESSAGESFULL
	public	DIAGNOSTIC_COUNT
	public	ERROR_TOTAL
	public	FUNCTION_NAME_TEXT
	public	DIAG_FUNC_NAME_HIGH
	public	CURRENT_FILE_NAME
	public	MESSAGECOUNT
	public	LINKMODULE
	public	MESSAGEFILE
	public	MESSAGEFUNCTION
	public	MESSAGEPOSITION
	public	MESSAGES
	public	LOGICAL_COLUMN

MESSAGEINDEX	label	byte
	db	2 dup (?)
LOGICAL_LINE	label	byte
	db	2 dup (?)
MESSAGEGROUP	label	byte
	db	2 dup (?)
TRACKEDLINES	label	byte
	db	2 dup (?)
CURRENT_FILE_POOL	label	byte
	db	4 dup (?)
MESSAGENUMBER	label	byte
	db	2 dup (?)
LINKLIMITNUMBER	label	byte
	db	2 dup (?)
MESSAGESFULL	label	byte
	db	2 dup (?)
DIAGNOSTIC_COUNT	label	byte
	db	2 dup (?)
ERROR_TOTAL	label	byte
	db	2 dup (?)
FUNCTION_NAME_TEXT	label	byte
	db	2 dup (?)
DIAG_FUNC_NAME_HIGH	label	byte
	db	2 dup (?)
CURRENT_FILE_NAME	label	byte
	db	4 dup (?)
MESSAGECOUNT	label	byte
	db	2 dup (?)
LINKMODULE	label	byte
	db	4 dup (?)
MESSAGEFILE	label	byte
	db	2 dup (?)
MESSAGEFUNCTION	label	byte
	db	2 dup (?)
MESSAGEPOSITION	label	byte
	db	2 dup (?)
MESSAGES	label	byte
	db	8 dup (?)
LOGICAL_COLUMN	label	byte
	db	2 dup (?)
_BSS	ends
	end
