; /* target: ovr380 */
; /* place: EDIT0_TEXT ovr380:099D */
; /* opts: /ml /m3 */
; /* in 3.0: 65 at 09B8 */
; EDITMOVE.ASM: moves lines between neighbouring blocks, to make room in one of them. Carry: it cannot be done

	locals
	include EDIT.INC

	extrn	EK_LOAD_EDIT:far, EK_LOAD_SEGMENT:far, EK_SPREAD_NUMBERS:far

nextBlock	equ	dword ptr [bp-4]	; the word of the next block

EDIT0_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT0_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
	extrn	EK_FIND_CURSOR_LINE:far, EK_GET_NEXT_SEGMENT:near, EK_SKIP_EMPTY_SEGMENT:near
	public	EK_MOVE_LAST_LINE, EK_SPLIT_SEGMENT, EK_TAKE_LINE_UP

; the last line of the present block becomes the first one of the next
EK_MOVE_LAST_LINE	proc	far
	EDITPROC	4
	call	EK_GET_NEXT_SEGMENT
	jb	@@jumpFailed
	mov	word ptr nextBlock, ax
	mov	word ptr nextBlock+2, dx
; is there room for it in the next block?
	mov	ax, ds:textSize
	sub	ax, [bx+size TEXT].textEnd
	jbe	@@jumpFailed
	les	si, ds:keptText
	mov	es, es:[si]
	mov	cx, [bx].textEnd
	mov	si, cx
	mov	bx, size NEAR_LINE
	mov	dx, bx
@@next:
	cmp	bx, si
	jae	@@last
	mov	dx, bx
	add	bx, es:[bx].lineLength
	add	bx, LINE_HEAD+1
	and	bl, low (not 1)
	loop	@@next
; DX = the last line, BX = its size
@@last:
	sub	bx, dx
	cmp	ax, bx
	jae	@@room
@@jumpFailed:
	jmp	@@failed
@@room:
	mov	ax, bx
	les	bx, nextBlock
	mov	es, es:[bx]
	mov	bx, ds:current
	add	bx, size TEXT
	call	EK_SPREAD_NUMBERS	; the TEXT of the next block
	mov	bx, ds:current
	mov	si, [bx+size TEXT].textEnd
	inc	[bx+size TEXT].textLines
	add	[bx+size TEXT].textEnd, ax
	dec	[bx].textLines
	sub	[bx].textEnd, ax
; room at the beginning of the next block
	push	ds
	push	es
	pop	ds
	mov	ds:[nearLines], NO_NEAR_LINE
	mov	cx, si
	sub	cx, size NEAR_LINE
	shr	cx, 1
	dec	si
	dec	si
	mov	bx, ax
	lea	di, [bx+si]
	std
	rep movsw
	pop	ds
; and the line goes there
	push	ds
	lds	si, ds:keptText
	mov	ds, [si]
	mov	ds:[nearLines], NO_NEAR_LINE
	mov	si, dx
	add	si, bx
	dec	si
	dec	si
	mov	cx, bx
	shr	cx, 1
	rep movsw
	cld
	pop	ds
	clc
	jmp	@@leave
@@failed:
	stc
@@leave:
	LEAVEPROC
EK_MOVE_LAST_LINE	endp

; the lines from the present one to the end of the block go to the next block
EK_SPLIT_SEGMENT	proc	far
	EDITPROC
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	jb	@@jumpFailed
	mov	ax, ds:current
	mov	si, ax
	add	ax, size TEXT
	cmp	ax, ds:textsEnd
	jae	@@jumpFailed
	mov	cx, [si].textEnd
	sub	cx, bx
	jbe	@@jumpGood		; nothing is behind the line
	mov	ax, ds:textSize
	sub	ax, [si+size TEXT].textEnd
	jbe	@@jumpFailed
	cmp	ax, cx
	jb	@@jumpFailed
	push	bx
	push	cx
	call	EK_GET_NEXT_SEGMENT
	pop	cx
	pop	bx
	jae	@@move
@@jumpFailed:
	jmp	@@failed
@@jumpGood:
	jmp	@@good
@@move:
	mov	si, bx
	mov	es, dx
	mov	bx, ax
	mov	es, es:[bx]
	mov	bx, ds:current
	add	bx, size TEXT
	call	EK_SPREAD_NUMBERS
	mov	bx, si
	mov	si, ds:current
	mov	dx, [si+size TEXT].textEnd
	xchg	[si].textEnd, bx
	add	[si+size TEXT].textEnd, cx
	push	ds
	push	es
	pop	ds
	mov	si, dx
	mov	di, si
	add	di, cx
; room at the beginning of the next block
	push	cx
	mov	cx, si
	sub	cx, size NEAR_LINE
	shr	cx, 1
	std
	dec	si
	dec	si
	dec	di
	dec	di
	rep movsw
	pop	cx
	pop	ds
; and the lines go there
	push	ds
	lds	si, ds:keptText
	mov	ds, [si]
	mov	si, bx
	dec	si
	dec	si
	shr	cx, 1
	rep movsw
	cld
	mov	es:[nearLines], NO_NEAR_LINE
	pop	ds
; firstLine is still that of the present TEXT
	mov	ax, ds:win.line
	sub	ax, ds:firstLine
	mov	bx, ds:current
	xchg	[bx].textLines, ax
	sub	ax, [bx].textLines
	add	[bx+size TEXT].textLines, ax
@@good:
	clc
	jmp	@@leave
@@failed:
	stc
@@leave:
	LEAVEPROC
EK_SPLIT_SEGMENT	endp

; the first line of the next block becomes the last one of the present one. Carry with CX = 0: there is no next
; block, with CX = 1: there is no room
EK_TAKE_LINE_UP	proc	far
	EDITPROC	4
	call	EK_SKIP_EMPTY_SEGMENT
	jae	@@haveNext
	sub	cx, cx
	stc
	jmp	@@leave
@@haveNext:
	mov	word ptr nextBlock, ax
	mov	word ptr nextBlock+2, dx
	mov	ax, ds:textSize
	sub	ax, [bx].textEnd
	jbe	@@noRoom
	les	si, nextBlock
	mov	es, es:[si]
	mov	cx, es:[size NEAR_LINE].lineLength
	add	cx, LINE_HEAD+1
	and	cl, low (not 1)
	cmp	ax, cx
	jb	@@noRoom
	les	si, ds:keptText
	mov	es, es:[si]
	call	EK_SPREAD_NUMBERS
	les	si, nextBlock
	mov	es, es:[si]
	add	bx, size TEXT
	call	EK_SPREAD_NUMBERS
	call	EK_LOAD_EDIT
	les	si, nextBlock
	mov	es, es:[si]
	sub	bx, size TEXT
	mov	di, [bx].textEnd
	mov	si, size NEAR_LINE
	mov	dx, [bx+size TEXT].textEnd
	add	[bx].textEnd, cx
	inc	[bx].textLines
	sub	[bx+size TEXT].textEnd, cx
	dec	[bx+size TEXT].textLines
	push	ds
	push	es
	les	bx, ds:keptText
	mov	es, es:[bx]
	pop	ds
	cld
	shr	cx, 1
	rep movsw
	push	ds
	pop	es
	mov	di, size NEAR_LINE
	mov	ds:[nearLines], NO_NEAR_LINE
	mov	cx, dx
	sub	cx, si
	shr	cx, 1
	rep movsw
	pop	ds
	clc
	jmp	@@leave
@@noRoom:
	mov	cx, 1
	stc
@@leave:
	LEAVEPROC
EK_TAKE_LINE_UP	endp

EDIT0_TEXT	ends
	end
