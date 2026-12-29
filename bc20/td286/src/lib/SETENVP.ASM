; td286: seg001
; td286 part: 0731-0783
; SETENVP.ASM: makes the array environ at start-up, a module of the library's segment. It is Turbo C's module for
; the medium model (SETENVP.ASM of Turbo C 1.5 is the nearest released source, and the labels are its labels); the
; one difference from that source is that DI is kept over the second call of malloc().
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
	push	di
	push	__envSize
	call	_malloc
	add	sp, 2
	mov	bx, ax
	pop	di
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
