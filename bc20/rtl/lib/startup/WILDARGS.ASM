; opts: /Q
; WILDARGS.OBJ: a program linked with this object gets the names of the files that fit an argument
; with * or ? in it as its arguments. It takes the place of SETARGV.
	PUBLIC	__setargv__		; what pulls SETARGV in; as it is here, SETARGV stays out
__setargv__	EQU	0

IFDEF TC101
_DATA	SEGMENT	WORD PUBLIC 'DATA'	; match: this segment comes first in 1.01's object
_DATA	ENDS
ENDIF

_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	EXTRN	__wildargv:NEAR		; WILD.ASM
_TEXT	ENDS

_DATA	SEGMENT	WORD PUBLIC 'DATA'
	PUBLIC	__argc, __argv
__argc	DW	0			; for WILD, which sets them
__argv	DD	0
_DATA	ENDS

; C0 calls the functions in this table before main
_INIT_	SEGMENT	WORD PUBLIC 'INITDATA'
	DB	0			; a near call
	DB	1			; the priority: early
	DW	__wildargv
	DW	?
_INIT_	ENDS
IFNDEF TC101
DGROUP	GROUP	_DATA
ENDIF
	END
