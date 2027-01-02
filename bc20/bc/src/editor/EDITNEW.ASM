; /* target: ovr381 */
; /* place: EDIT1_TEXT ovr381:0000 */
; /* opts: /ml /m3 */
; /* in 3.0: 66 at 0000 */
; EDITNEW.ASM: new blocks for a text

	locals
	include EDIT.INC

_DATA	segment	word public 'DATA'
ifdef	TC101
	extrn	EDITBLOCKSLEFT:word
endif
	extrn	SAVINGROOM:word
_DATA	ends

ifdef	TC101
	extrn	EK_ERROR:far, EK_LOAD_EDIT:far, HEAP_MODE_SET_BIT13:far, RESIZE_POOL_BLOCK:far, TAKEEDITMEMORY:far
else
	extrn	EK_LOAD_EDIT:far, EK_NEW_BLOCK:far, RESIZE_POOL_BLOCK:far
endif

EDIT1_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT1_TEXT, ds:nothing, ss:DGROUP
	public	EK_ADD_LAST_SEGMENT, EK_ADD_SEGMENT, EK_NEXT_SEGMENT
ifdef	TC101
	public	EK_NEW_BLOCK
endif

ifdef	TC101
; DX:AX = the word of a new block of textSize bytes. Carry: there is none, and the engine may go on as long as the
; IDE has blocks that it can take back (EDITBLOCKSLEFT)
EK_NEW_BLOCK	proc	far
	EDITPROC
	push	ds:textSize
	push	ss
	pop	ds
	call	TAKEEDITMEMORY
	mov	bx, ax
	or	bx, dx
	je	@@none
	push	di
	mov	es, dx
	mov	di, ax
	mov	bx, es:[di]
	cmp	bx, SWAPPED_OUT
	ja	@@inMemory
	push	dx
	push	ax
	push	dx
	push	ax
	call	HEAP_MODE_SET_BIT13
	pop	ax
	pop	dx
	mov	es, dx
	mov	di, ax
	mov	bx, es:[di]
	cmp	bx, SWAPPED_OUT
	jbe	@@giveUp
@@inMemory:
	xor	di, di
	mov	es, bx
	mov	es:[di].nearLines, NO_NEAR_LINE
	pop	di
	clc
	jmp	@@leave
@@none:
	assume	ds:DGROUP
	cmp	EDITBLOCKSLEFT, 0
	je	@@noneLeft
@@giveUp:
	jmp	EK_ERROR
@@noneLeft:
	sub	ax, ax
	sub	dx, dx
	stc
@@leave:
	LEAVEPROC
EK_NEW_BLOCK	endp
	assume	ds:nothing

endif

; EK_ADD_SEGMENT behind the last TEXT; the present TEXT stays the same
EK_ADD_LAST_SEGMENT	proc	far
	EDITPROC
	push	ds:current
	mov	ax, ds:textsEnd
	mov	ds:current, ax
	call	EK_ADD_SEGMENT
	call	EK_LOAD_EDIT
	pop	ds:current
	LEAVEPROC
EK_ADD_LAST_SEGMENT	endp

; puts a TEXT with a new, empty block before the present one, and makes it the present one: the old one is behind
; it now. Carry: there is no room
EK_ADD_SEGMENT	proc	far
	EDITPROC
	push	si
	push	di
ifdef	BC30
	nop				; 3.0 does not keep ES: a selector may be gone, and must not be loaded then
else
	push	es
endif
	mov	ax, ds:editSize
	sub	ax, size TEXT
	sub	ax, ds:textsEnd
	jae	@@room
	mov	ax, ds:editSize
	add	ax, 16
	jb	@@tooMany
	cmp	ax, MOST_EDIT_DATA
ifdef	TC101
	ja	@@tooMany
else
	jbe	@@grow
@@tooMany:
	or	ds:failures, TOO_MANY_TEXTS
	jmp	@@failed
@@grow:
endif
	PUSH_POINTER	ds:win.edit
	push	ax
	push	ss
	pop	ds
	call	RESIZE_POOL_BLOCK
	call	EK_LOAD_EDIT
	add	ds:editSize, 16
@@room:
	push	ds
	push	ss
	pop	ds
	assume	ds:DGROUP
	cmp	SAVINGROOM, 0
	pop	ds
	assume	ds:nothing
	jne	@@block
	mov	ax, NO_ROOM
	mov	ds:result, ax
	or	ds:failures, al
	jmp	@@failed
@@block:
	call	EK_NEW_BLOCK
	call	EK_LOAD_EDIT
	mov	bx, ax
	or	bx, dx
	jne	@@insert
ifdef	TC101
@@tooMany:
endif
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
	mov	si, ds:textsEnd
	lea	di, [si+size TEXT]
	mov	ds:textsEnd, di
ifdef	TC101
	std
endif
	mov	cx, si
	sub	cx, ds:current
	je	@@last
	sub	cx, size TEXT
	shr	cx, 1
@@last:
	dec	si
	dec	si
	dec	di
	dec	di
ifndef	TC101
	std
endif
	rep movsw
	cld
ifdef	BC30
	inc	si
	inc	si
	sub	ax, ax
	mov	[si].textLines, ax
	mov	[si].textState, al
	mov	[si].textState+1, al
	mov	[si].textNumber, ax
	mov	[si].textEnd, size NEAR_LINE
	pop	ax
	pop	dx
	mov	word ptr [si].textBlock, ax
	mov	word ptr [si].textBlock+2, dx
else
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
endif
	or	ds:win.redraw, JOIN_TEXTS
	clc
@@leave:
ifdef	BC30
	nop
else
	pop	es
endif
	pop	di
	pop	si
	LEAVEPROC
EK_ADD_SEGMENT	endp

; the next TEXT becomes the present one, which was BX. Carry: there is none
EK_NEXT_SEGMENT	proc	far
	EDITPROC
	mov	ax, ds:current
	mov	bx, ax
	add	ax, size TEXT
	cmp	ax, ds:textsEnd
	jae	@@none
	mov	ax, [bx].textLines
	add	ds:firstLine, ax
	add	ds:current, size TEXT
	clc
	jmp	@@leave
@@none:
	stc
@@leave:
	LEAVEPROC
EK_NEXT_SEGMENT	endp

EDIT1_TEXT	ends
	end
