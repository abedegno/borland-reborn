; /* target: seg384 */
; /* place: _DATA DS:852C */
; /* opts: /mu */
; the assignment operators of ++ and --: POST_TO_ASSIGN_OP[23h] and [24h]. The label stands 23h before them, among the texts
DGROUP	group	_DATA
_DATA	segment word public 'DATA'

	db	13h,14h
_DATA	ends
	end
