; opts: /T
; void *alloca(size_t size): memory on the caller's stack, which its return frees; NULL if there is not enough.
; The caller must have a stack frame, as it is that which puts SP back.
	INCLUDE	CODERULE.ASI

IFDEF __HUGE__
RESERVE	EQU	12
ELSEIF LPROG
RESERVE	EQU	10
ELSE
RESERVE	EQU	8
ENDIF

IF LDATA EQ 0
	ExtSym@	__brklvl, WORD, __CDECL__
ENDIF

Code_Seg@
PubProc@	alloca, __CDECL__
	pop	bx			; the return address
IF LPROG
	pop	es
ENDIF
	pop	ax			; the size
	add	ax, 1			; to a whole number of words
	and	ax, 0FFFEh
	neg	ax
	add	ax, sp			; the new top of the stack, and the block
	mov	cx, ax
	sub	cx, RESERVE
	cmp	cx, sp
	ja	@@none
IF LDATA EQ 0
	cmp	__brklvl@, cx
	ja	@@none
ENDIF
	mov	cx, bp			; the caller's saved SI and DI go to the new top, where its POPs will look
	mov	bp, sp
	mov	sp, ax
IFDEF __HUGE__
	push	word ptr [bp + 4]	; and DS
ENDIF
	push	word ptr [bp + 2]
	push	word ptr [bp]
IF LDATA
	mov	dx, ss
ENDIF
	mov	bp, cx
@@done:	sub	sp, 2			; the caller takes the argument off
IF LPROG
	push	es
	push	bx
	ret
ELSE
	jmp	bx
ENDIF
@@none:	xor	ax, ax
IF LDATA
	mov	dx, ax
ENDIF
	jmp	@@done
EndProc@	alloca, __CDECL__
Code_EndS@
	END
