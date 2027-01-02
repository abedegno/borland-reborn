; /* target: ovr380 */
; /* place: EDIT0_TEXT ovr380:021F */
; /* opts: /ml /m3 */
; /* in 3.0: 65 at 022D */
; EDITTEXT.ASM: the list of blocks that a text is made of. The present block, that of the TEXT at current, is kept
; in memory by the heap (keptText); the others can be swapped out.

	locals
	include EDIT.INC

; the rest is at the end: see EDIT.INC
	extrn	EK_ERROR:far, EK_NEXT_SEGMENT:far

EDIT0_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT0_TEXT, ds:nothing, ss:DGROUP
	public	EK_COMBINE_TWO_SEGMENTS, EK_CURRENT_SEGMENT, EK_DELETE_CURRENT_SEGMENT
	public	EK_DROP_NEXT_SEGMENT, EK_GET_NEXT_SEGMENT, EK_GOTO_FIRST_SEGMENT, EK_GROW_BUFFER
	public	EK_KEEP_CURRENT_SEGMENT, EK_KEEP_THE_BLOCK, EK_PACK_SEGMENTS
	public	EK_SKIP_EMPTY_SEGMENT, EK_UNLOCK_THIS_SEGMENT, MCMD_PACK_SEGMENTS

; back to the first TEXT
EK_GOTO_FIRST_SEGMENT	proc	far
	EDITPROC
	mov	ds:current, offset texts
	mov	ds:firstLine, 1
	LEAVEPROC
EK_GOTO_FIRST_SEGMENT	endp

; makes room for AX more bytes in EDITDATA. Carry: there is none, and no more than MOST_EDIT_DATA
EK_GROW_BUFFER	proc	far
	EDITPROC
	add	ax, ds:textsEnd
	jb	@@failed
	cmp	ax, ds:editSize
	jbe	@@good
ifndef	TC101
	cmp	ax, MOST_EDIT_DATA
	ja	@@failed
endif
	push	ax
	PUSH_POINTER	ds:win.edit
	push	ax
	push	ss
	pop	ds
	call	RESIZE_POOL_BLOCK
	call	EK_LOAD_EDIT
	pop	ds:editSize
@@good:
	clc
	jmp	@@leave
@@failed:
ifndef	TC101
	or	ds:failures, TOO_MANY_TEXTS
endif
	stc
@@leave:
	LEAVEPROC
EK_GROW_BUFFER	endp

; takes the TEXT behind the present one out of the list and frees its block
EK_DROP_NEXT_SEGMENT	proc	far
	EDITPROC
	mov	bx, ds:current
	add	bx, size TEXT
	cmp	bx, ds:textsEnd
	jae	@@leave
	mov	dx, word ptr [bx].textBlock+2
	mov	bx, word ptr [bx].textBlock
	call	EK_FREE_BLOCK		; changes DS
	call	EK_LOAD_EDIT
	push	ds
	pop	es
	mov	di, ds:current
	add	di, size TEXT
	lea	si, [di+size TEXT]
	mov	cx, ds:textsEnd
	sub	cx, si
	jb	@@leave
	shr	cx, 1
	cld
	rep movsw
	mov	ds:textsEnd, di
	jmp	@@leave
@@leave:
	LEAVEPROC
EK_DROP_NEXT_SEGMENT	endp

; Puts neighbours together that fit into one block. Called after each command, when JOIN_TEXTS says that blocks
; have become smaller
EK_COMBINE_TWO_SEGMENTS	proc	far
	EDITPROC
	test	ds:win.redraw, JOIN_TEXTS
	je	@@leaveNow
	mov	bx, offset texts
@@next:
	lea	si, [bx+size TEXT]
	cmp	si, ds:textsEnd
	jae	@@done
	mov	ax, [bx].textEnd
	add	ax, [si].textEnd
	jb	@@tooBig
	sub	ax, size NEAR_LINE
	cmp	ax, ds:textSize
	jbe	@@join
@@tooBig:
	add	bx, size TEXT
	jmp	@@next
@@done:
	cmp	ds:firstLine, 0
	jne	@@joined
	call	EK_GOTO_FIRST_SEGMENT
	call	EK_UNLOCK_THIS_SEGMENT
	call	EK_LOAD_EDIT
@@joined:
	and	ds:win.redraw, not JOIN_TEXTS
@@leaveNow:
	jmp	@@leave
@@join:
	mov	ds:firstLine, 0
	mov	ds:current, bx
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
	mov	bx, ds:current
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
	mov	bx, ds:current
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
	mov	bx, ds:current
	cmp	bx, ds:textsEnd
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
	les	bx, ds:keptText
	mov	es, es:[bx]
	mov	bx, ds:current
	mov	di, [bx].textEnd
	mov	bx, [bx+size TEXT].textEnd
; DS:SI = the next block, ES:DI = the end of the present one, AX counts the lines
	mov	dx, ds:textSize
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
; the rest of the next block goes to its beginning
	je	@@forward
	push	bx
	mov	bx, ds:current
	mov	[bx].textEnd, di
	add	[bx].textLines, ax
	sub	[bx+size TEXT].textLines, ax
	pop	bx
	mov	di, size NEAR_LINE
	push	ds
	mov	ds, cx
	mov	es, cx
	mov	ds:[nearLines], NO_NEAR_LINE
	mov	cx, bx
	sub	cx, si
	jae	@@rest
	sub	cx, cx
@@rest:
	shr	cx, 1
	rep movsw
	pop	ds
	mov	bx, ds:current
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
	mov	bx, ds:current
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
	mov	bx, ds:current
	cmp	bx, ds:textsEnd
	jae	@@none
	FAR_POINTER	bx, [bx].textBlock
	call	EK_FREE_BLOCK
	call	EK_LOAD_EDIT
	push	ds
	pop	es
	mov	di, ds:current
	lea	si, [di+size TEXT]
	mov	cx, ds:textsEnd
	sub	cx, si
	shr	cx, 1
	cld
	rep movsw
	mov	ds:textsEnd, di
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
	mov	bx, ds:current
	add	bx, size TEXT
	cmp	bx, ds:textsEnd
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

EDIT0_TEXT	ends

; declared here, not at the end, for the order of the relocations: see EDIT.INC
	extrn	EK_LOAD_EDIT:far

EDIT0_TEXT	segment	byte public 'CODE'

; DX:AX = the word of the present block, BX = its TEXT. Carry: there is none
EK_CURRENT_SEGMENT	proc	far
	EDITPROC
	mov	bx, ds:current
	cmp	bx, ds:textsEnd
	jae	@@none
	FAR_POINTER	ax, [bx].textBlock
	mov	bx, ds:current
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
ifdef	BC30
	IS_PRESENT	<word ptr es:[bx]>
	jne	@@kept
	jmp	EK_ERROR
@@kept:
	mov	word ptr ds:keptText, bx
	mov	word ptr ds:keptText+2, es
	mov	ax, es:[bx]
	clc
	ret
else
	mov	word ptr ds:keptText, bx
	mov	word ptr ds:keptText+2, es
	mov	ax, es:[bx]
	cmp	ax, SWAPPED_OUT
	ja	@@kept
	jmp	EK_ERROR
ifdef	TC101
	clc
@@kept:
else
@@kept:
	clc
endif
	ret
endif
KeepBlock	endp

; the same for the present block. Carry: there is none
EK_KEEP_CURRENT_SEGMENT	proc	far
	EDITPROC
	mov	bx, ds:current
	cmp	bx, ds:textsEnd
	jb	@@keep
	stc
	jmp	@@leave
@@keep:
ifdef	BC30
	FAR_POINTER	ax, [bx].textBlock
else
	les	bx, [bx].textBlock
	mov	dx, es
	mov	ax, bx
endif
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
	mov	bx, ds:current
	cmp	bx, ds:textsEnd
	jae	@@clear
ifdef	BC30
	FAR_POINTER	bx, ds:keptText
	mov	ax, dx
	or	ax, bx
	je	@@leave
	push	dx
else
	les	bx, ds:keptText
	mov	ax, es
	or	ax, bx
	je	@@leave
	push	es
endif
	push	bx
	push	ss
	pop	ds
	call	HEAP_MODE_SET_BIT5
	call	EK_LOAD_EDIT
@@clear:
	sub	ax, ax
	mov	word ptr ds:keptText, ax
	mov	word ptr ds:keptText+2, ax
@@leave:
	LEAVEPROC
EK_UNLOCK_THIS_SEGMENT	endp

; Brings the block behind the present one into memory, and keeps the present one there. DX:AX = its word, BX =
; the present TEXT. Carry: there is none, and all are 0
EK_GET_NEXT_SEGMENT	proc	near
	call	EK_LOAD_EDIT
	mov	bx, ds:current
	add	bx, size TEXT
	cmp	bx, ds:textsEnd
	jae	@@none
	call	EK_KEEP_CURRENT_SEGMENT
	call	EK_LOAD_EDIT
	jb	@@none
	mov	bx, ds:current
	les	bx, [bx+size TEXT].textBlock
	mov	dx, es
	JUMP_PRESENT	<word ptr es:[bx]>, @@loaded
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
	JUMP_PRESENT	<word ptr es:[bx]>, @@loaded
	jmp	EK_ERROR
@@loaded:
	mov	ax, bx
	mov	bx, ds:current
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

	extrn	EK_FREE_BLOCK:far, EK_LOAD_SEGMENT:far, EK_SPREAD_NUMBERS:far, HEAP_MODE_SET_BIT13:far
	extrn	HEAP_MODE_SET_BIT5:far, KEEPNODEINMEMORY:far, RESIZE_POOL_BLOCK:far

	end
