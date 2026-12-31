; opts: /T
; size_t stackavail(void): the bytes still free on the stack; with near data, down to the end of the heap
	INCLUDE	CODERULE.ASI

IFDEF __HUGE__
RESERVE	EQU	6
ELSE
RESERVE	EQU	4
ENDIF

IF LDATA EQ 0
	ExtSym@	__brklvl, WORD, __CDECL__
ENDIF

Code_Seg@
PubProc@	stackavail, __CDECL__
	mov	ax, sp
IF LDATA EQ 0
	mov	cx, __brklvl@
	add	cx, RESERVE
ELSE
	mov	cx, RESERVE
ENDIF
	sub	ax, cx
	jb	@@none
	ret
@@none:	xor	ax, ax
	ret
EndProc@	stackavail, __CDECL__
Code_EndS@
	END
