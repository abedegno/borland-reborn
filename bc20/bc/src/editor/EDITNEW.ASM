; /* target: ovr381 */
; /* place: EDIT1_TEXT ovr381:0000 */
; /* opts: /ml /m3 */
; EDITNEW.ASM: new blocks for a text

	locals
	include EDIT.INC

_DATA	segment	word public 'DATA'
	extrn	SAVINGROOM:word
_DATA	ends

	extrn	EK_LOAD_EDIT:far, EK_NEW_BLOCK:far, RESIZE_POOL_BLOCK:far

EDIT1_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT1_TEXT, ds:EDITDATA, ss:DGROUP
	public	EK_ADD_LAST_SEGMENT, EK_ADD_SEGMENT, EK_NEXT_SEGMENT

; EK_ADD_SEGMENT behind the last TEXT; the present TEXT stays the same
EK_ADD_LAST_SEGMENT	proc	far
	EDITPROC
	push	current
	mov	ax, textsEnd
	mov	current, ax
	call	EK_ADD_SEGMENT
	call	EK_LOAD_EDIT
	pop	current
	LEAVEPROC
EK_ADD_LAST_SEGMENT	endp

; puts a TEXT with a new, empty block before the present one, and makes it the present one: the old one is behind
; it now. Carry: there is no room
EK_ADD_SEGMENT	proc	far
	EDITPROC
	push	si
	push	di
	push	es
	mov	ax, editSize
	sub	ax, size TEXT
	sub	ax, textsEnd
	jae	@@room
	mov	ax, editSize
	add	ax, 16
	jb	@@1
	cmp	ax, 8000h
	jbe	@@grow
@@1:
	or	failures, TOO_MANY_TEXTS
	jmp	@@failed
@@grow:
	les	bx, win.edit
	push	es
	push	bx
	push	ax
	push	ss
	pop	ds
	call	RESIZE_POOL_BLOCK
	call	EK_LOAD_EDIT
	add	editSize, 16
@@room:
	push	ds
	push	ss
	pop	ds
	assume	ds:DGROUP
	cmp	SAVINGROOM, 0
	pop	ds
	assume	ds:EDITDATA
	jne	@@block
	mov	ax, NO_ROOM
	mov	result, ax
	or	failures, al
	jmp	@@failed
@@block:
	call	EK_NEW_BLOCK
	call	EK_LOAD_EDIT
	mov	bx, ax
	or	bx, dx
	jne	@@insert
@@failed:
	sub	ax, ax
	sub	dx, dx
	stc
	jmp	@@leave
@@insert:
	push	dx
	push	ax
	push	ds
	pop	es
	mov	si, textsEnd
	lea	di, [si+size TEXT]
	mov	textsEnd, di
	mov	cx, si
	sub	cx, current
	je	@@last
	sub	cx, size TEXT
	shr	cx, 1
@@last:
	dec	si
	dec	si
	dec	di
	dec	di
	std
	rep movsw
	cld
	pop	ax
	pop	dx
	inc	si
	inc	si
	mov	word ptr [si].textBlock, ax
	mov	word ptr [si].textBlock+2, dx
	sub	di, di
	mov	[si].textLines, di
	mov	[si].textNumber, di
	mov	[si].textEnd, size NEAR_LINE
	or	win.redraw, JOIN_TEXTS
	clc
@@leave:
	pop	es
	pop	di
	pop	si
	LEAVEPROC
EK_ADD_SEGMENT	endp

; the next TEXT becomes the present one, which was BX. Carry: there is none
EK_NEXT_SEGMENT	proc	far
	EDITPROC
	mov	ax, current
	mov	bx, ax
	add	ax, size TEXT
	cmp	ax, textsEnd
	jae	@@none
	mov	ax, [bx].textLines
	add	firstLine, ax
	add	current, 0ah
	clc
	jmp	@@leave
@@none:
	stc
@@leave:
	LEAVEPROC
EK_NEXT_SEGMENT	endp

EDIT1_TEXT	ends
	end
