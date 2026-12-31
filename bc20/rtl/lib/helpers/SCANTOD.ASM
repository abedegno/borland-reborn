; opts: /T
; windows: /T /D_Windows
; windows30: /T /D_Windows
; winmodule30: WSCANTOD
; __scantod, __scanrslt, __scanpop: scanf's way to the floating point conversions, through a table
; of three vectors which either the real conversion or CVTFAK's fault handler defines.
	INCLUDE	CODERULE.ASI

	EXTRN	__cvtfak:ABS		; pulls in CVTFAK unless something defines it already
	EXTRN	__ScanTodVector:WORD
IFDEF __HUGE__
	EXTRN	DGROUP@:WORD
ENDIF

IFNDEF _Windows
IFDEF TC101
Code_Seg@
Code_EndS@
ENDIF
SCN_Seg@				; empty here: the table is in the module that is linked
SCN_EndS@
DGROUP	GROUP	_SCNSEG
ENDIF

; jump through a vector of the table
Through	MACRO	vector
IFDEF __HUGE__
	mov	es, cs:DGROUP@
	jmp	WORD PTR es:vector
ELSE
	jmp	vector
ENDIF
	ENDM

Code_Seg@
	ASSUME	DS:DGROUP
	PUBLIC	__scantod, __scanrslt, __scanpop

__scantod	PROC	NEAR		; text to number
	Through	__ScanTodVector
__scantod	ENDP

__scanrslt	PROC	NEAR		; store the number
	Through	__ScanTodVector+2
__scanrslt	ENDP

__scanpop	PROC	NEAR		; throw the number away
	Through	__ScanTodVector+4
__scanpop	ENDP
Code_EndS@
	END
