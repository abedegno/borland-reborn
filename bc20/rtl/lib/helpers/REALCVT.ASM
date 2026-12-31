; opts: /T
; windows: /T /D_Windows
; windows30: /T /D_Windows
; winmodule30: WREALCVT
; __REALCVT: printf's way to the floating point conversion. It jumps through a vector, which either
; the real conversion or CVTFAK's fault handler defines.
	INCLUDE	CODERULE.ASI

IFDEF BC30
IFNDEF _Windows
	EXTRN	__cvtfak:ABS		; brings in the fault handler if nothing else has the vector
ENDIF
ENDIF
	EXTRN	__RealCvtVector:WORD
IFDEF __HUGE__
	EXTRN	DGROUP@:WORD
ENDIF

IFNDEF _Windows
IFDEF TC101
Code_Seg@
Code_EndS@
ENDIF
CVT_Seg@				; empty here: the vector is in the module that is linked
CVT_EndS@
DGROUP	GROUP	_CVTSEG
ENDIF

Code_Seg@
	ASSUME	DS:DGROUP
	PUBLIC	__REALCVT
__REALCVT	PROC	NEAR
IFDEF __HUGE__
	mov	es, cs:DGROUP@
	jmp	WORD PTR es:__RealCvtVector
ELSE
	jmp	__RealCvtVector
ENDIF
__REALCVT	ENDP
Code_EndS@
	END
