; opts: /T
; library: CWIN
; FPERR.ASM: _fperr(), which WIN87EM.DLL calls with a floating point error's number in AX (FPINIT.ASM gives it the
; address). It loads the program's data segment and passes the number on to _FpeHandler (SIGNAL.C).
	INCLUDE	RULES.ASI

ExtProc@	_FpeHandler, __CDECL__

Code_Seg@
	PUBLIC	__fperr

__fperr	PROC	FAR
	push	ds
	push	ax
	mov	ax, DGROUP
	mov	ds, ax
	call	_FpeHandler@
	pop	ax
	pop	ds
	ret
__fperr	ENDP
Code_EndS@
	END
