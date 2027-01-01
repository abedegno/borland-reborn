; opts: /T
; read() for programs. The library itself calls __read(), so a program can have a function of its own with this name.
	INCLUDE	CODERULE.ASI

Code_Seg@
	; match: near in every model; the two are in one segment
	EXTRN	___read:NEAR
IFDEF _BUILDRTLDLL
	PUBLICDLL _read
ELSE
	PUBLIC	_read
ENDIF
_read	PROC	NEAR
	jmp	NEAR PTR ___read
_read	ENDP
Code_EndS@
	END
