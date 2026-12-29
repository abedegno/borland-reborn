; /* target: ovr380 */
; /* place: EDIT0_TEXT ovr380:021F */
; /* opts: /ml /m3 */
; EDITTEXT.ASM: the list of blocks that a text is made of. The present block, that of the TEXT at current, is kept
; in memory by the heap (keptText); the others can be swapped out.

	locals
	include EDIT.INC

	extrn	EK_ERROR:far, EK_FREE_BLOCK:far, EK_LOAD_EDIT:far, EK_LOAD_SEGMENT:far
	extrn	EK_NEXT_SEGMENT:far, EK_SPREAD_NUMBERS:far, HEAP_MODE_SET_BIT13:far
	extrn	HEAP_MODE_SET_BIT5:far, KEEPNODEINMEMORY:far, RESIZE_POOL_BLOCK:far

EDIT0_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT0_TEXT, ds:EDITDATA, ss:DGROUP
	public	EK_COMBINE_TWO_SEGMENTS, EK_CURRENT_SEGMENT, EK_DELETE_CURRENT_SEGMENT
	public	EK_DROP_NEXT_SEGMENT, EK_GET_NEXT_SEGMENT, EK_GOTO_FIRST_SEGMENT, EK_GROW_BUFFER
	public	EK_KEEP_CURRENT_SEGMENT, EK_KEEP_THE_BLOCK, EK_PACK_SEGMENTS
	public	EK_SKIP_EMPTY_SEGMENT, EK_UNLOCK_THIS_SEGMENT, MCMD_PACK_SEGMENTS

; back to the first TEXT
EK_GOTO_FIRST_SEGMENT	proc	far
	EDITPROC
	mov	current, offset texts
	mov	firstLine, 1
	LEAVEPROC
EK_GOTO_FIRST_SEGMENT	endp

; makes room for AX more bytes in EDITDATA. Carry: there is none, and no more than 8000h bytes
EK_GROW_BUFFER	proc	far
	EDITPROC
	add	ax, textsEnd
	jb	@@failed
	cmp	ax, editSize
	jbe	@@good
	cmp	ax, 8000h
	ja	@@failed
	push	ax
	les	bx, win.edit
	push	es
	push	bx
	push	ax
	push	ss
	pop	ds
	call	RESIZE_POOL_BLOCK
	call	EK_LOAD_EDIT
	pop	editSize
@@good:
	clc
	jmp	@@leave
@@failed:
	or	failures, TOO_MANY_TEXTS
	stc
@@leave:
	LEAVEPROC
EK_GROW_BUFFER	endp

; takes the TEXT behind the present one out of the list and frees its block
EK_DROP_NEXT_SEGMENT	proc	far
	EDITPROC
	mov	bx, current
	add	bx, size TEXT
	cmp	bx, textsEnd
	jae	@@leave
	mov	dx, word ptr [bx].textBlock+2
	mov	bx, word ptr [bx].textBlock
	call	EK_FREE_BLOCK		; changes DS
	call	EK_LOAD_EDIT
	push	ds
	pop	es
	mov	di, current
	add	di, size TEXT
	lea	si, [di+size TEXT]
	mov	cx, textsEnd
	sub	cx, si
	jb	@@leave
	shr	cx, 1
	cld
	rep movsw
	mov	textsEnd, di
	jmp	@@leave
@@leave:
	LEAVEPROC
EK_DROP_NEXT_SEGMENT	endp

; Puts neighbours together that fit into one block. Called after each command, when JOIN_TEXTS says that blocks
; have become smaller
EK_COMBINE_TWO_SEGMENTS	proc	far
	EDITPROC
	test	win.redraw, JOIN_TEXTS
	je	@@leaveNow
	mov	bx, offset texts
@@next:
	lea	si, [bx+size TEXT]
	cmp	si, textsEnd
	jae	@@done
	mov	ax, [bx].textEnd
	add	ax, [si].textEnd
	jb	@@tooBig
	sub	ax, size NEAR_LINE
	cmp	ax, textSize
	jbe	@@join
@@tooBig:
	add	bx, size TEXT
	jmp	@@next
@@done:
	cmp	firstLine, 0
	jne	@@joined
	call	EK_GOTO_FIRST_SEGMENT
	call	EK_UNLOCK_THIS_SEGMENT
	call	EK_LOAD_EDIT
@@joined:
	and	win.redraw, not JOIN_TEXTS
@@leaveNow:
	jmp	@@leave
@@join:
	mov	firstLine, 0
	mov	current, bx
	call	EK_CURRENT_SEGMENT
	call	EK_LOAD_SEGMENT
	jb	@@done
; both get numbers in their lines, as they do not follow each other any more
	push	dx
	push	ax
	call	EK_SPREAD_NUMBERS
	call	EK_GET_NEXT_SEGMENT
	jb	@@done
	add	bx, size TEXT
	mov	es, dx
	mov	si, ax
	mov	es, es:[si]
	push	dx
	push	ax
	call	EK_SPREAD_NUMBERS
	call	EK_LOAD_EDIT
	mov	bx, current
	mov	ax, [bx+size TEXT].textLines
	add	[bx].textLines, ax
	mov	di, [bx].textEnd
	mov	si, size NEAR_LINE
	mov	cx, [bx+size TEXT].textEnd
	sub	cx, si
	add	[bx].textEnd, cx
	pop	bx
	pop	ds
	mov	ds, [bx]
	pop	bx
	pop	es
	mov	es, es:[bx]
	cld
	shr	cx, 1
	rep movsw
	call	EK_DROP_NEXT_SEGMENT
	call	EK_LOAD_EDIT
	mov	bx, current
	jmp	@@next
@@leave:
	LEAVEPROC
EK_COMBINE_TWO_SEGMENTS	endp

; moves the lines together so that each block but the last is as full as it can be. AL = 0: there was nothing
; to move
FillTexts	proc	near
	push	si
	push	di
	sub	ax, ax
	push	ax
	call	EK_GOTO_FIRST_SEGMENT
	call	EK_LOAD_EDIT
@@nextText:
	mov	bx, current
	cmp	bx, textsEnd
	jae	@@done
	cmp	[bx].textEnd, size NEAR_LINE
	ja	@@fill
	call	EK_DELETE_CURRENT_SEGMENT
	call	EK_LOAD_EDIT
	jmp	@@nextText
@@fill:
	call	EK_GET_NEXT_SEGMENT
	jae	@@copy
@@done:
	pop	ax
	pop	di
	pop	si
	jmp	@@leave
@@copy:
	mov	es, dx
	mov	bx, ax
	mov	es, es:[bx]
	mov	ax, es
	les	bx, keptText
	mov	es, es:[bx]
	mov	bx, current
	mov	di, [bx].textEnd
	mov	bx, [bx+size TEXT].textEnd
; DS:SI = the next block, ES:DI = the end of the present one, AX counts the lines
	mov	dx, textSize
	push	ds
	mov	ds, ax
	mov	si, size NEAR_LINE
	sub	ax, ax
@@nextLine:
	cmp	si, bx
	jae	@@empty
	mov	cx, [si].lineLength
	add	cx, LINE_HEAD+1
	and	cl, low (not 1)
	add	cx, di
	cmp	cx, dx
	ja	@@full
	sub	cx, di
	shr	cx, 1
	rep movsw
	inc	ax
	jmp	@@nextLine
@@full:
	mov	cx, ds
	pop	ds
	test	ax, ax
; the rest of the next block goes to its begin
	je	@@forward
	push	bx
	mov	bx, current
	mov	[bx].textEnd, di
	add	[bx].textLines, ax
	sub	[bx+size TEXT].textLines, ax
	pop	bx
	mov	di, size NEAR_LINE
	push	ds
	mov	ds, cx
	mov	es, cx
	mov	ds:[nearLines], 0
	mov	cx, bx
	sub	cx, si
	jae	@@rest
	sub	cx, cx
@@rest:
	shr	cx, 1
	rep movsw
	pop	ds
	mov	bx, current
	mov	[bx+size TEXT].textEnd, di
	pop	ax
	mov	al, 1
	push	ax
@@forward:
	call	EK_NEXT_SEGMENT		; changes DS
	call	EK_LOAD_EDIT
	jmp	@@nextText
@@empty:
	pop	ds
; the next block is empty now
	mov	bx, current
	mov	[bx].textEnd, di
	add	[bx].textLines, ax
	pop	ax
	mov	al, 1
	push	ax
	call	EK_DROP_NEXT_SEGMENT
	call	EK_LOAD_EDIT
	jmp	@@nextText
@@leave:
	ret
FillTexts	endp

; the same for other modules
EK_PACK_SEGMENTS	proc	far
	EDITPROC
	call	FillTexts
	LEAVEPROC
EK_PACK_SEGMENTS	endp

; the same as a command
MCMD_PACK_SEGMENTS	proc	far
	EDITPROC
	call	FillTexts
	LEAVEPROC
MCMD_PACK_SEGMENTS	endp

; frees the present TEXT and takes it out of the list. Carry: there is none
EK_DELETE_CURRENT_SEGMENT	proc	far
	EDITPROC
	mov	bx, current
	cmp	bx, textsEnd
	jae	@@none
	les	bx, [bx].textBlock
	mov	dx, es
	call	EK_FREE_BLOCK
	call	EK_LOAD_EDIT
	push	ds
	pop	es
	mov	di, current
	lea	si, [di+size TEXT]
	mov	cx, textsEnd
	sub	cx, si
	shr	cx, 1
	cld
	rep movsw
	mov	textsEnd, di
	clc
	jmp	@@leave
@@none:
	stc
@@leave:
	LEAVEPROC
EK_DELETE_CURRENT_SEGMENT	endp

; DX:AX = the word of the block behind the present one; empty ones are taken out. Carry: there is none
EK_SKIP_EMPTY_SEGMENT	proc	near
	call	EK_LOAD_EDIT
@@next:
	mov	bx, current
	add	bx, size TEXT
	cmp	bx, textsEnd
	jae	@@none
	cmp	[bx].textEnd, size NEAR_LINE
	ja	@@found
	call	EK_DROP_NEXT_SEGMENT
	call	EK_LOAD_EDIT
	jmp	@@next
@@found:
	call	EK_GET_NEXT_SEGMENT
	jmp	@@leave
@@none:
	stc
@@leave:
	ret
EK_SKIP_EMPTY_SEGMENT	endp

; DX:AX = the word of the present block, BX = its TEXT. Carry: there is none
EK_CURRENT_SEGMENT	proc	far
	EDITPROC
	mov	bx, current
	cmp	bx, textsEnd
	jae	@@none
	les	ax, [bx].textBlock
	mov	dx, es
	mov	bx, current
	clc
	jmp	@@leave
@@none:
	sub	ax, ax
	stc
@@leave:
	LEAVEPROC
EK_CURRENT_SEGMENT	endp

; the block of the word DX:AX stays in memory from now on, instead of the one before
KeepBlock	proc	near
	push	dx
	push	ax
	push	dx
	push	ax
	call	EK_UNLOCK_THIS_SEGMENT
	push	ss
	pop	ds
	call	KEEPNODEINMEMORY
	call	EK_LOAD_EDIT
	pop	bx
	pop	es
	mov	word ptr keptText, bx
	mov	word ptr keptText+2, es
	mov	ax, es:[bx]
	cmp	ax, SWAPPED_OUT
	ja	@@kept
	jmp	EK_ERROR
@@kept:
	clc
	ret
KeepBlock	endp

; the same for the present block. Carry: there is none
EK_KEEP_CURRENT_SEGMENT	proc	far
	EDITPROC
	mov	bx, current
	cmp	bx, textsEnd
	jb	@@keep
	stc
	jmp	@@leave
@@keep:
	les	bx, [bx].textBlock
	mov	dx, es
	mov	ax, bx
	call	KeepBlock
@@leave:
	LEAVEPROC
EK_KEEP_CURRENT_SEGMENT	endp

; KeepBlock for other modules
EK_KEEP_THE_BLOCK	proc	far
	EDITPROC
	call	KeepBlock
	LEAVEPROC
EK_KEEP_THE_BLOCK	endp

; the heap may swap the present block out again
EK_UNLOCK_THIS_SEGMENT	proc	far
	EDITPROC
	mov	bx, current
	cmp	bx, textsEnd
	jae	@@clear
	les	bx, keptText
	mov	ax, es
	or	ax, bx
	je	@@leave
	push	es
	push	bx
	push	ss
	pop	ds
	call	HEAP_MODE_SET_BIT5
	call	EK_LOAD_EDIT
@@clear:
	sub	ax, ax
	mov	word ptr keptText, ax
	mov	word ptr keptText+2, ax
@@leave:
	LEAVEPROC
EK_UNLOCK_THIS_SEGMENT	endp

; Brings the block behind the present one into memory, and keeps the present one there. DX:AX = its word, BX =
; the present TEXT. Carry: there is none, and all are 0
EK_GET_NEXT_SEGMENT	proc	near
	call	EK_LOAD_EDIT
	mov	bx, current
	add	bx, size TEXT
	cmp	bx, textsEnd
	jae	@@none
	call	EK_KEEP_CURRENT_SEGMENT
	call	EK_LOAD_EDIT
	jb	@@none
	mov	bx, current
	les	bx, [bx+size TEXT].textBlock
	mov	dx, es
	mov	ax, es:[bx]
	cmp	ax, SWAPPED_OUT
	ja	@@loaded
	push	es
	push	bx
	push	es
	push	bx
	push	ss
	pop	ds
	call	HEAP_MODE_SET_BIT13
	call	EK_LOAD_EDIT
	pop	bx
	pop	es
	mov	dx, es
	mov	ax, es:[bx]
	cmp	ax, SWAPPED_OUT
	ja	@@loaded
	jmp	EK_ERROR
@@loaded:
	mov	ax, bx
	mov	bx, current
	clc
	jmp	@@leave
@@none:
	sub	ax, ax
	mov	dx, ax
	mov	bx, ax
	stc
@@leave:
	ret
EK_GET_NEXT_SEGMENT	endp

EDIT0_TEXT	ends
	end
