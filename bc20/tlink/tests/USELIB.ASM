; USELIB.ASM: names LIBA.LIB as its default library (INCLUDELIB), so TLINK
; finds FUNA without being told the library (padtest input for TLINK).
	includelib	LIBA
	extrn	FUNA:far
_TEXT	segment byte public 'CODE'
	assume	cs:_TEXT
	public	_uselib
_uselib	proc	near
	call	FUNA
	ret
_uselib	endp
_TEXT	ends
	end
