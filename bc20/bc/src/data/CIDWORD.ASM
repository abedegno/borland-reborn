; /* target: seg385 */
; /* place: _BSS DS:A19A */
; /* opts: /mu */
; a word that no instruction addresses, between the data of PROJITEM.C and INPUTLIN.C; in BC.EXE at 9FD8
DGROUP	group	_BSS
_BSS	segment word public 'BSS'
	dw	?
_BSS	ends
	end
