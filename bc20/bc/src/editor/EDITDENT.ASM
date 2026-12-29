; /* target: ovr381 */
; /* place: EDIT1_TEXT ovr381:0105 */
; /* opts: /ml /m3 */
; EDITDENT.ASM: the blanks that a line begins with, and moving the lines of the block by one column

	locals
	include EDIT.INC

	extrn	BlockVisible:far, DeleteLeft:far, DoMoveToBlockBeg:far, FindCursorLine:far
	extrn	LeaveLine:far, LoadEdit:far, LoadText:far, ShowCursor:far

EDIT1_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT1_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	InsertBlank:far
	public	CursorToFirstChar, IndentBlock, OutdentBlock

; puts the cursor on the first character of the line at ES:DI that is neither blank nor tab. DX = how many columns
; are before it, ES:BX = it, CX = how many characters from it on
ToFirstChar	proc	near
	lea	bx, [di].lineText
	mov	cx, es:[di].lineLength
	sub	dx, dx
	jcxz	@@done
	mov	ax, 9*256+' '
@@next:
	cmp	byte ptr es:[bx].lineLength, al
	jne	@@tab
	inc	dx
	inc	bx
	loop	@@next
	jmp	@@done
@@tab:
	cmp	byte ptr es:[bx].lineLength, ah
	jne	@@done
	push	cx
	mov	cx, win.tabSize
	cmp	cx, 1
	jg	@@tabStop
	inc	dx
	jmp	@@tabbed
@@tabStop:
	add	dx, cx
	push	dx
	mov	ax, dx
	sub	dx, dx
	div	cx
	pop	ax
	sub	ax, dx
	mov	dx, ax
@@tabbed:
	pop	cx
	mov	ax, 9*256+' '
	inc	bx
	loop	@@next
@@done:
	inc	dx
	mov	win.column, dx
	dec	dx
	clc
	ret
ToFirstChar	endp

; the same for the line of the cursor. Carry: there is none
CursorToFirstChar	proc	far
	EDITPROC
	call	FindCursorLine
	call	LoadText
	mov	di, bx
	cmp	bx, dx
	je	@@none
	call	ToFirstChar
	jmp	@@leave
@@none:
	stc
@@leave:
	LEAVEPROC
CursorToFirstChar	endp

; command: a blank before the first character of each line of the block
IndentBlock	proc	far
	EDITPROC
	call	BlockVisible
	call	LoadEdit
	je	@@leave
	push	win.options
	and	win.options, not REPLACE_BLOCK
	mov	ax, win.blockLine
	mov	win.line, ax
@@next:
	mov	ax, win.line
	cmp	ax, win.endLine
	jb	@@line
	ja	@@done
	cmp	win.endColumn, 1
	jbe	@@done
@@line:
	call	CursorToFirstChar
	call	LoadEdit
	jb	@@done
	jcxz	@@nextLine
	or	win.redraw, DRAW_BELOW
	mov	byte ptr key, ' '
	push	win.blockColumn		; InsertBlank must not move the begin of the block
	call	InsertBlank
	call	LoadEdit
	pop	win.blockColumn
@@nextLine:
	call	LeaveLine
	call	LoadEdit
	inc	win.line
	jne	@@next
@@done:
	call	DoMoveToBlockBeg
	call	ShowCursor
	call	LoadEdit
	pop	win.options
@@leave:
	LEAVEPROC
IndentBlock	endp

; command: takes a column away there. A tab becomes blanks, one less than it was wide
OutdentBlock	proc	far
	EDITPROC
	call	BlockVisible
	call	LoadEdit
	jne	@@visible
	jmp	@@leave
@@visible:
	push	win.options
	and	win.options, not REPLACE_BLOCK
	mov	ax, win.blockLine
	mov	win.line, ax
@@next:
	mov	ax, win.line
	cmp	ax, win.endLine
	jb	@@line
	ja	@@jumpDone
	cmp	win.endColumn, 1
	ja	@@line
@@jumpDone:
	jmp	@@done
@@line:
	call	CursorToFirstChar
	call	LoadText
	jb	@@done
	jcxz	@@nextLine
	test	dx, dx
	je	@@nextLine
	or	win.redraw, DRAW_BELOW
	cmp	byte ptr es:[bx-1], 9
	jne	@@deleteBlank
	dec	dx
	mov	byte ptr es:[bx-1], 20h
	mov	bx, di
	push	dx
	call	ToFirstChar
	pop	ax
	sub	ax, dx
	mov	cx, ax
	je	@@nextLine
	jb	@@deleteBlank
@@blanks:
	mov	byte ptr key, ' '
	push	cx
	call	InsertBlank
	pop	cx
	loop	@@blanks
	jmp	@@nextLine
@@deleteBlank:
	call	DeleteLeft
@@nextLine:
	call	LeaveLine
	call	LoadEdit
	inc	win.line
	je	@@done
	jmp	@@next
@@done:
	call	DoMoveToBlockBeg
	call	ShowCursor
	call	LoadEdit
	pop	win.options
@@leave:
	LEAVEPROC
OutdentBlock	endp

EDIT1_TEXT	ends
	end
