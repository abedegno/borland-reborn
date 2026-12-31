; opts: /T
; SETENVP: builds environ, the array of pointers to the environment's strings, at start-up. With
; near data the strings are first copied into the near heap.
	INCLUDE	RULES.ASI

	PUBLIC	__setenvp__		; named by the program to pull this module in
__setenvp__	EQU	0

ExtProc@	malloc, __CDECL__
ExtProc@	abort, __CDECL__

	EXTRN	__envseg:WORD		; segment of the environment
	EXTRN	__envLng:WORD		; bytes of it
	EXTRN	__envSize:WORD		; bytes the array of pointers needs
dPtrExt@	_C0environ, __CDECL__

Code_Seg@
	ASSUME	DS:DGROUP
setEnv	PROC	NEAR
	push	si
	push	di
IF LDATA
	mov	es, __envseg
	xor	di, di
ELSE
	mov	cx, __envLng
	push	cx
	call	malloc@
	pop	cx
	mov	di, ax
	or	ax, ax
	jz	@@noMemory
	push	ds
	push	ds
	pop	es
	mov	ds, __envseg
	xor	si, si
	cld
	rep movsb
	pop	ds
	mov	di, ax
ENDIF
	push	es			; es:di = the strings
	push	__envSize
	call	malloc@
	pop	bx
	mov	bx, ax
	pop	es
	mov	WORD PTR _environ, ax
IF LDATA
	mov	WORD PTR _environ+2, dx
	push	ds
	mov	ds, dx
	or	ax, dx
ELSE
	or	ax, ax
ENDIF
	jnz	@@haveMemory
@@noMemory:
	jmp	abort@

@@haveMemory:
	xor	ax, ax
	mov	cx, -1
IFDEF BC30
IF LDATA
	cmp	BYTE PTR es:[di], 0	; is there any string?
ELSE
	cmp	BYTE PTR [di], 0
ENDIF
	je	@@noStrings
ENDIF
@@nextString:
	mov	[bx], di
IF LDATA
	mov	[bx+2], es
ENDIF
	add	bx, dPtrSize
	repne scasb			; past the string's end
	cmp	es:[di], al
	jne	@@nextString		; an empty string ends the environment
@@noStrings:
	mov	[bx], ax
IF LDATA
	mov	[bx+2], ax
	pop	ds
ENDIF
	pop	di
	pop	si
IF LDATA
	mov	ax, WORD PTR _environ+2
	mov	WORD PTR _C0environ@+2, ax
ENDIF
	mov	ax, WORD PTR _environ
	mov	WORD PTR _C0environ@, ax
	ret
setEnv	ENDP
Code_EndS@

Init_Seg@				; C0 calls setEnv before main
	DB	0			; near call
	DB	16			; priority
	DW	OFFSET _TEXT:setEnv
	DW	?
Init_EndS@

; match: after the code, or the fixups change order
Data_Seg@
dPtrPub@	environ, 0, __CDECL__
Data_EndS@
	END
