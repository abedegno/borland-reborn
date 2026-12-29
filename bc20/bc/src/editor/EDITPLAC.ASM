; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:1FFD */
; /* opts: /ml /m3 */
; EDITPLAC.ASM: the places in the text that the editor remembers: the block, the marks, the previous place and the
; temporary one. What happens to them when a block is moved or deleted is here as well; EDITMARK.ASM has the rest.

	locals
	include EDIT.INC

_BSS	segment	word public 'BSS'
	extrn	editData:dword
	extrn	editorWindow:dword
_BSS	ends

	extrn	BlockNotEmptyFar:far, ColumnOfChar:far, EditError:far, FindCursor:far
	extrn	FindCursorLine:far, HANDLEADDRESS:far, LoadEdit:far, LoadText:far, NextMacroByte:far
	extrn	NotePlace:far

thisWindow	equ	word ptr [bp+6]	; of the frame that is made for one instruction

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	LeaveLine:far
	public	DoMoveToBlockBeg, DoMoveToBlockEnd, DoMoveToTempPos, DoSetTempPos, HideBlock
	public	HighlightBlock, MarksDeleteBlock, MarksMoveBlock, MoveToBlockBeg, MoveToBlockEnd
	public	MoveToMark, MoveToPrevPos, MoveToTempPos, SetBlockBeg, SetBlockEnd, SetMark
	public	SetPrevPos, SetTempPos, SwapPrevPos, ToggleHideBlock

; command: the block is not shown any more
HideBlock	proc	far
	EDITPROC
	test	win.options, HIDE_BLOCK
	jne	@@leave
	or	win.options, HIDE_BLOCK
	call	BlockNotEmptyFar
	call	LoadEdit
	je	@@leave
	or	win.redraw, DRAW_ALL
@@leave:
	LEAVEPROC
HideBlock	endp

; command
ToggleHideBlock	proc	far
	EDITPROC
	xor	win.options, HIDE_BLOCK
	call	BlockNotEmptyFar
	call	LoadEdit
	je	@@leave
	or	win.redraw, DRAW_ALL
@@leave:
	LEAVEPROC
ToggleHideBlock	endp

; command: the block is shown again
HighlightBlock	proc	far
	EDITPROC
	test	win.options, HIDE_BLOCK
	je	@@leave
	and	win.options, not HIDE_BLOCK
	call	BlockNotEmptyFar
	call	LoadEdit
	je	@@leave
	or	win.redraw, DRAW_ALL
@@leave:
	LEAVEPROC
HighlightBlock	endp

; the cursor becomes the POS at DI. The column is that of the character, and at most one behind the last one
PutPlace	proc	near
	push	di
	call	FindCursor
	call	LoadEdit
	mov	ax, bx
	sub	ax, di
	je	@@haveColumn
	sub	ax, LINE_HEAD-1
@@haveColumn:
	test	di, di
	pop	di
	je	@@leave			; no text
	mov	[di].posColumn, ax
	mov	ax, win.line
	mov	[di].posLine, ax
@@leave:
	ret
PutPlace	endp

; command
SetBlockBeg	proc	far
	EDITPROC
	mov	di, offset win.blockColumn
	call	PutPlace
	call	BlockNotEmptyFar
	call	LoadEdit
	je	@@leave
	or	win.redraw, DRAW_ALL
@@leave:
	LEAVEPROC
SetBlockBeg	endp

; command
SetBlockEnd	proc	far
	EDITPROC
	mov	di, offset win.endColumn
	call	PutPlace
	call	BlockNotEmptyFar
	call	LoadEdit
	je	@@leave
	or	win.redraw, DRAW_ALL
@@leave:
	LEAVEPROC
SetBlockEnd	endp

; command
SetPrevPos	proc	far
	EDITPROC
	mov	di, offset win.prevColumn
	call	PutPlace
	LEAVEPROC
SetPrevPos	endp

; command
DoSetTempPos	label	far
SetTempPos	proc	far
	EDITPROC
	mov	di, offset win.tempColumn
	call	PutPlace
	LEAVEPROC
SetTempPos	endp

; SI = the mark whose number follows in the macro. Carry: there is no such mark
MarkFromMacro	proc	near
	call	NextMacroByte
	call	LoadEdit
	cmp	al, 10
	jae	@@none
	mov	ah, 0
	shl	ax, 1
	shl	ax, 1
	add	ax, offset win.marks
	mov	si, ax
	clc
	ret
@@none:
	stc
	ret
MarkFromMacro	endp

; command
SetMark	proc	far
	EDITPROC
	call	MarkFromMacro
	jb	@@leave
	mov	di, si
	call	PutPlace
@@leave:
	LEAVEPROC
SetMark	endp

; the cursor goes to the POS at SI, if it is set
GoToPlace	proc	near
	mov	ax, [si].posColumn
	test	ax, ax
	jle	@@leave
	mov	ax, [si].posLine
	test	ax, ax
	je	@@leave
	push	si
	cmp	ax, win.line
	je	@@sameLine
	push	ax
	call	LeaveLine
	call	LoadEdit
	pop	ax
@@sameLine:
	mov	win.line, ax
	mov	paintLine, ax
	call	FindCursorLine
	call	LoadText
	pop	si
	mov	ax, 1
	jb	@@setColumn
	cmp	bx, dx
	jae	@@setColumn
	mov	di, bx
	mov	bx, es:[di].lineLength
	inc	bx
	cmp	bx, [si].posColumn
	ja	@@inLine
	mov	[si].posColumn, bx	; the line is shorter now
@@inLine:
	lea	bx, [di+LINE_HEAD-1]
	add	bx, [si].posColumn
	call	ColumnOfChar
	call	LoadEdit
@@setColumn:
	mov	win.column, ax
@@leave:
	ret
GoToPlace	endp

; the same with a record for undo
GoToPlaceNoted	proc	near
	push	si
	call	NotePlace
	call	LoadEdit
	pop	si
	call	GoToPlace
	ret
GoToPlaceNoted	endp

; command: the cursor and the previous place change places
SwapPrevPos	proc	far
	EDITPROC
	mov	di, offset win.prevColumn
	mov	ax, [di].posColumn
	inc	ax
	je	@@leave
	mov	ax, [di].posLine
	test	ax, ax
	je	@@leave
	push	ax
	push	[di].posColumn
	call	PutPlace
	mov	si, offset win.column
	pop	[si].posColumn
	pop	[si].posLine
	call	GoToPlaceNoted
@@leave:
	LEAVEPROC
SwapPrevPos	endp

; command
MoveToBlockBeg	proc	far
	EDITPROC
	mov	si, offset win.blockColumn
	call	GoToPlaceNoted
	LEAVEPROC
MoveToBlockBeg	endp

DoMoveToBlockBeg	proc	far
	EDITPROC
	mov	si, offset win.blockColumn
	call	GoToPlace
	LEAVEPROC
DoMoveToBlockBeg	endp

; command
MoveToBlockEnd	proc	far
	EDITPROC
	mov	si, offset win.endColumn
	call	GoToPlaceNoted
	LEAVEPROC
MoveToBlockEnd	endp

DoMoveToBlockEnd	proc	far
	EDITPROC
	mov	si, offset win.endColumn
	call	GoToPlace
	LEAVEPROC
DoMoveToBlockEnd	endp

; command
MoveToPrevPos	proc	far
	EDITPROC
	mov	si, offset win.prevColumn
	call	GoToPlaceNoted
	LEAVEPROC
MoveToPrevPos	endp

; command
MoveToTempPos	proc	far
	EDITPROC
	mov	si, offset win.tempColumn
	call	GoToPlaceNoted
	LEAVEPROC
MoveToTempPos	endp

DoMoveToTempPos	proc	far
	EDITPROC
	mov	si, offset win.tempColumn
	call	GoToPlace
	LEAVEPROC
DoMoveToTempPos	endp

; command
MoveToMark	proc	far
	EDITPROC
	call	MarkFromMacro
	jb	@@leave
	call	GoToPlaceNoted
@@leave:
	LEAVEPROC
MoveToMark	endp

; The lines from DI to DX-1 are moved before line BX: changes CX entries of a list at DS:SI, BP = the size of one
MoveEntries	proc	near
@@1:
	mov	ax, [si].posLine
	cmp	ax, dx
	jb	@@before
	cmp	ax, bx
	jae	@@notBetween
	sub	ax, dx			; behind the block and before BX: up by the size of the block
	add	ax, di
	jmp	@@store
@@before:
	cmp	ax, bx
	jb	@@aboveBlock
@@notBetween:
	cmp	ax, di
	jae	@@inBlock
	add	ax, dx			; behind BX and before the block: down
	sub	ax, di
	jmp	@@store
@@aboveBlock:
	cmp	ax, di
	jb	@@next
@@inBlock:
	cmp	ax, dx
	jae	@@next
	cmp	bx, di			; in the block
	jae	@@moveDown
	sub	ax, di
	jmp	@@addTarget
@@moveDown:
	sub	ax, dx
@@addTarget:
	add	ax, bx
@@store:
	mov	[si].posLine, ax
@@next:
	add	si, bp
	loop	@@1
	ret
MoveEntries	endp

; all lists, when the block was moved before tempLine. AX = how many lines it has
MarksMoveBlock	proc	far
	EDITPROC
	mov	bx, win.tempLine
	mov	di, win.blockLine
	mov	dx, win.endLine
	mov	si, offset runLine-2	; a list of one
	mov	cx, 1
	push	bp
	call	MoveEntries
	pop	bp
	les	si, trackedLines
	mov	ax, es
	or	ax, si
	je	@@coloured
	mov	ax, es:[si].lineLength
	test	ax, ax
	je	@@coloured
	push	ds
	mov	ds, ax
	sub	si, si
	cld
	lodsw
	mov	cx, ax
	jcxz	@@trackedDone
	push	bp
	mov	bp, size MARK
	clc
	call	MoveEntries
	pop	bp
@@trackedDone:
	pop	ds
@@coloured:
	les	si, colouredLines
	mov	ax, es
	or	ax, si
	je	@@own
	push	ds
	mov	ds, es:[si]
	sub	si, si
	cld
	lodsw
	mov	cx, ax
	jcxz	@@colouredDone
	push	bp
	mov	bp, size MARK
	clc
	call	MoveEntries
	pop	bp
@@colouredDone:
	pop	ds
@@own:
	mov	si, offset win.prevColumn
	mov	cx, PLACES
	push	bp
	mov	bp, size POS
	stc
	call	MoveEntries
	pop	bp
	mov	ax, DGROUP
	mov	ds, ax
; the other windows with this text. The stack has editData, and before it the offset of this window
	push	word ptr ds:editorWindow
	push	word ptr ds:editData+2
	push	word ptr ds:editData
	push	bx
	push	di
	push	dx
	push	word ptr ds:editorWindow+2
	call	HANDLEADDRESS
	cmp	dx, SWAPPED_OUT
	ja	@@loaded
	jmp	EditError
@@loaded:
	mov	ds, dx
	pop	dx
	pop	di
	pop	bx
	sub	si, si
@@nextWindow:
	push	bp
	mov	bp, sp
	cmp	si, thisWindow
	pop	bp
	je	@@notSame
	cmp	[si].pageNumber, -1
	je	@@done
	pop	ax
	pop	cx
	push	cx
	push	ax
	cmp	ax, word ptr [si].edit
	jne	@@notSame
	cmp	cx, word ptr [si].edit+2
	jne	@@notSame
	or	[si].redraw, DRAW_ALL
	push	si
	add	si, leftColumn
	mov	cx, PLACES+2		; topLine and line as well
	push	bp
	mov	bp, size POS
	clc
	call	MoveEntries
	pop	bp
	pop	si
@@notSame:
	add	si, size EDWINDOW
	jmp	@@nextWindow
@@done:
	pop	bx
	pop	ds
	mov	ds, [bx]
	pop	bx
	mov	ax, dx
	sub	ax, di
	LEAVEPROC
MarksMoveBlock	endp

; the lines from DI to DX-1 are deleted
DeleteEntries	proc	near
@@1:
	mov	ax, [si].posLine
	cmp	ax, dx
	jb	@@before
	sub	ax, dx
	add	ax, di
	jmp	@@store
@@before:
	cmp	ax, di
	jb	@@next
	cmp	bp, size POS
	je	@@place
	mov	[si].posColumn, -2	; a MARK
	jmp	@@next
@@place:
	mov	ax, di
	mov	[si].posColumn, 1
@@store:
	mov	[si].posLine, ax
@@next:
	add	si, bp
	loop	@@1
	ret
DeleteEntries	endp

; all lists, when the block was deleted. AX = how many lines it had
MarksDeleteBlock	proc	far
	EDITPROC
	mov	di, win.blockLine
	mov	dx, win.endLine
	mov	si, offset runLine-2
	mov	cx, 1
	push	bp
	call	DeleteEntries
	pop	bp
	les	si, trackedLines
	mov	ax, es
	or	ax, si
	je	@@coloured
	mov	ax, es:[si].lineLength
	test	ax, ax
	je	@@coloured
	push	ds
	mov	ds, ax
	sub	si, si
	cld
	lodsw
	mov	cx, ax
	jcxz	@@trackedDone
	push	bp
	mov	bp, size MARK
	clc
	call	DeleteEntries
	pop	bp
@@trackedDone:
	pop	ds
@@coloured:
	les	si, colouredLines
	mov	ax, es
	or	ax, si
	je	@@own
	push	ds
	mov	ds, es:[si]
	sub	si, si
	cld
	lodsw
	mov	cx, ax
	jcxz	@@colouredDone
	push	bp
	mov	bp, size MARK
	clc
	call	DeleteEntries
	pop	bp
@@colouredDone:
	pop	ds
@@own:
	mov	si, offset win.prevColumn
	mov	cx, PLACES
	push	bp
	mov	bp, size POS
	stc
	call	DeleteEntries
	pop	bp
	mov	ax, DGROUP
	mov	ds, ax
	push	word ptr ds:editorWindow
	push	word ptr ds:editData+2
	push	word ptr ds:editData
	push	di
	push	dx
	push	word ptr ds:editorWindow+2
	call	HANDLEADDRESS
	cmp	dx, SWAPPED_OUT
	ja	@@loaded
	jmp	EditError
@@loaded:
	mov	ds, dx
	pop	dx
	pop	di
	sub	si, si
@@nextWindow:
	push	bp
	mov	bp, sp
	cmp	si, [bp+6]
	pop	bp
	je	@@notSame
	cmp	[si].pageNumber, -1
	je	@@done
	pop	ax
	pop	cx
	push	cx
	push	ax
	cmp	ax, word ptr [si].edit
	jne	@@notSame
	cmp	cx, word ptr [si].edit+2
	jne	@@notSame
	or	[si].redraw, DRAW_ALL
	push	si
	add	si, leftColumn
	mov	cx, PLACES+2
	push	bp
	mov	bp, size POS
	clc
	call	DeleteEntries
	pop	bp
	pop	si
@@notSame:
	add	si, size EDWINDOW
	jmp	@@nextWindow
@@done:
	pop	bx
	pop	ds
	mov	ds, [bx]
	pop	bx
	mov	ax, dx
	sub	ax, di
	LEAVEPROC
MarksDeleteBlock	endp

EDIT2_TEXT	ends
	end
