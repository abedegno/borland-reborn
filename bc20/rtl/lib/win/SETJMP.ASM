; opts: /T
; library: CWIN
; SETJMP.ASM: setjmp() and longjmp(), which setjmp.h declares far and pascal for Windows, are Windows' own.
	INCLUDE	RULES.ASI

	EXTRN	CATCH:FAR, THROW:FAR

Code_Seg@
	PUBLIC	SETJMP, LONGJMP

SETJMP	PROC	FAR
	jmp	CATCH
SETJMP	ENDP

LONGJMP	PROC	FAR
	jmp	THROW
LONGJMP	ENDP
Code_EndS@
	END
