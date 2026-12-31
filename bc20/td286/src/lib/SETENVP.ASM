; td286: seg001
; td286 bc30: seg001
; td286 part: 0731-0783
; td286 bc30 part: 07B4-0806
; td286l: 0000
; td286l part: 044C-049C
; td286l bc30: 0000
; td286l bc30 part: 0436-0486
; td286l opts: /ml /dTD286L
; SETENVP.ASM: makes the array environ at start-up, a module of the library's segment. It is Turbo C's module for
; the medium model (SETENVP.ASM of Turbo C 1.5 is the nearest released source, and the labels are its labels); the
; one difference from that source is that DI is kept over the second call of malloc(). TD286L, the real-mode program
; in front of the protected-mode image, has the module too, without that difference (the lines `td286l:`).
; The environment is copied to the heap, and environ points to the copies.

DGROUP	GROUP	_DATA
	EXTRN	_malloc:FAR, _abort:FAR

_DATA	SEGMENT	WORD PUBLIC 'DATA'
	EXTRN	__envseg:WORD, __envLng:WORD, __envSize:WORD
	EXTRN	_environ:WORD
_DATA	ENDS

_TEXT	SEGMENT	BYTE PUBLIC 'CODE'
	ASSUME	CS:_TEXT, DS:DGROUP

	PUBLIC	__setenvp
__setenvp	PROC	FAR
	; a buffer for the variables
	mov	cx, __envLng
	push	cx
	call	_malloc
	pop	cx
	mov	di, ax
	or	ax, ax
	jz	_Failed
	push	ds
	push	ds
	pop	es
	mov	ds, __envseg
	xor	si, si
	cld
	rep	movsb
	pop	ds
	mov	di, ax

	; a buffer for the array
	push	es
ifndef TD286L				; TD286L, the real-mode program, has the module without this pair, as Turbo C 1.5's source
	push	di
endif
	push	__envSize
	call	_malloc
	add	sp, 2
	mov	bx, ax
ifndef TD286L
	pop	di
endif
	pop	es
	mov	_environ, ax
	or	ax, ax
	jnz	SetEnviron
_Failed:
	jmp	_abort

; the address of each variable
SetEnviron:
	xor	ax, ax
	mov	cx, -1
SetEnviron0:
	mov	[bx], di
	add	bx, 2
	repnz	scasb
	cmp	es:[di], al
	jne	SetEnviron0
	mov	[bx], ax
	ret
__setenvp	ENDP
_TEXT	ENDS
	END
