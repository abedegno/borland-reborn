; /* target: seg384 */
; /* place: _DATA DS:852C */
; /* opts: /mu */
; the assignment operators of ++ and --: for the operators 23h and 24h (DATA.H)
DGROUP	group	_DATA
_DATA	segment word public 'DATA'
	public	POST_TO_ASSIGN_VALUES
POST_TO_ASSIGN_VALUES	label	byte
	db	13h,14h
_DATA	ends
	end
