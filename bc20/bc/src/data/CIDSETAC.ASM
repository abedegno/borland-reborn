; /* target: seg385 */
; /* place: _DATA DS:2ED2 */
; /* opts: /mu */
; /* in 3.0: 76 at 29F8 */
; the message of the screen library's WinSetActive, whose code is not a source with data of its own yet; in BC.EXE at 868E
DGROUP	group	_DATA
_DATA	segment word public 'DATA'
	db	'SETACT:WinSetActive(): Bad hWind.',0
_DATA	ends
	end
