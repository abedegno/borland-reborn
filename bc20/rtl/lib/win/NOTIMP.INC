; NOTIMP.INC: a function that is not there under Windows. A program that uses it does not link: TLINK reports the
; undefined name <function>_Not_Windows.

NotImp	MACRO	name
_TEXT	SEGMENT
	ASSUME	CS:_TEXT
	EXTRN	name&_Not_Windows:WORD
	PUBLIC	_&name
_&name	PROC	NEAR
	call	name&_Not_Windows
_&name	ENDP
_TEXT	ENDS
	ENDM
