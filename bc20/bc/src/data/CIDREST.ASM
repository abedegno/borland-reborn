; /* target: seg384 */
; /* place: _BSS DS:D83E */
; /* opts: /mu */
; 48 bytes that no instruction addresses, behind the heap's variables and before the end of _BSS; whose they are is not known
DGROUP	group	_BSS
_BSS	segment word public 'BSS'

	db	48 dup (?)
_BSS	ends
	end
