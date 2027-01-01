; opts: /T
; write() for programs. The library itself calls __write(), so a program can have a function of its own with this name.
	INCLUDE	CODERULE.ASI

Code_Seg@
	; match: near in every model; the two are in one segment
	EXTRN	___write:NEAR
IFDEF _BUILDRTLDLL
	PUBLICDLL _write
ELSE
	PUBLIC	_write
ENDIF
_write	PROC	NEAR
	jmp	NEAR PTR ___write
_write	ENDP
Code_EndS@
	END
