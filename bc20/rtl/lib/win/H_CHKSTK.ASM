; opts: /T
; library: CWIN
; N_CHKSTK@ and F_CHKSTK@: functions compiled with -N call these on entry, with the size of their variables in AX:
; they make the room on the stack, or end the program when it is not there. Microsoft C's names for them are
; there too.
	INCLUDE	RULES.ASI

STACK_TOP	EQU	0Ah		; in Windows' part of the stack segment: the lowest address it may reach
SPARE		EQU	400h		; to be left for Windows

ExtProc@	_errorExitBox, __CDECL__

Data_Seg@
message		DB	'Runtime Error: Stack Overflow', 0
Data_EndS@

Code_Seg@
	ASSUME	DS:DGROUP
	PUBLIC	N_CHKSTK@, F_CHKSTK@, __aNchkstk, __aFchkstk

N_CHKSTK@	PROC	NEAR		; called near: put CS over the return address, and go on
__aNchkstk	LABEL	NEAR
	pop	bx
	push	cs
	push	bx
N_CHKSTK@	ENDP

F_CHKSTK@	PROC	FAR
__aFchkstk	LABEL	FAR
	pop	bx			; DX:BX = the return address
	pop	dx
	sub	ax, sp
	jae	@@overflow
	neg	ax			; the new SP
	mov	cx, ss:[STACK_TOP]
	add	cx, SPARE
	cmp	ax, cx
	jbe	@@overflow
	mov	sp, ax
	push	dx
	push	bx
	ret
@@overflow:
	mov	ax, 3			; the exit code
	push	ax
IF LDATA
	push	ds
ENDIF
	mov	ax, OFFSET message
	push	ax
	call	_errorExitBox@		; does not come back
F_CHKSTK@	ENDP
Code_EndS@
	END
