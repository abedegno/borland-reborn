; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:0777 */
; /* opts: /ml /m3 */
; EDITDEL.ASM: deletes characters and lines

	locals
	include EDIT.INC

	extrn	AddText:far, BlockVisible:far, ColumnOfChar:far, CursorToFirstChar:far, FindCursor:far
	extrn	FindCursorLine:far, InsertBlank:far, InsertKey:far, LineFollows:far, LoadEdit:far
	extrn	LoadText:far, MarkBufModified:far, MarksDeleteChar:far, MarksJoinLines:far
	extrn	MoveLastLine:far, NoteBackspace:far, NoteDelete:far, NotePlace:far, PackTexts:far
	extrn	SpreadNumbers:far, TakeFirstLine:far, WidthOfLine:far

newColumn	equ	word ptr [bp-2]

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	DeleteBlock:far, DoCursorUp:far, DoRightOfLine:far, DoSwitchedLeft:far, HideBlock:far
	extrn	IsBlank:far, IsWordChar:far, SetBlockBeg:far, SetBlockEnd:far, ShowPlace:far
	public	BackspaceDelete, DeleteChar, DeleteLeft, DeleteLine, DeleteToEOL, DeleteWord
	public	DoDeleteChar, DoDeleteLine, DoDeleteToEOL, FillWithTabs, TrimLine

; carry: REPLACE_BLOCK is set and there is a block to see
IsSelection	proc	near
	test	win.options, REPLACE_BLOCK
	je	@@no
	call	BlockVisible
	call	LoadEdit
	je	@@no
	stc
	jmp	@@leave
@@no:
	clc
@@leave:
	ret
IsSelection	endp

; gives it up
HideSelection	proc	near
	call	IsSelection
	jae	@@leave
	call	HideBlock
	call	SetBlockBeg
	call	SetBlockEnd
	call	LoadEdit
@@leave:
	ret
HideSelection	endp

; deletes it. Carry: there was one
DeleteSelection	proc	near
	call	IsSelection
	jae	@@leave
	push	win.options
	and	win.options, not REPLACE_BLOCK
	call	DeleteBlock
	call	LoadEdit
	pop	win.options
	stc
	jmp	@@leave
@@notUsed:
	clc				; not reached
@@leave:
	ret
DeleteSelection	endp

; deletes the end of the line before
JoinToPrevious	proc	near
	cmp	win.line, 1
	ja	@@go
	clc				; nothing is before the first line
	jmp	@@leave
@@go:
	call	DoCursorUp
	call	DoRightOfLine
	call	DoDeleteChar
	call	LoadEdit
@@leave:
	ret
JoinToPrevious	endp

; command: deletes the character before the cursor. With AUTO_OUTDENT, when only blanks are before the cursor, it
; goes back to where a line above begins
BackspaceDelete	proc	far
	EDITPROC	2
	call	DeleteSelection
	jb	@@jumpLeave
	cmp	win.column, 1
	jbe	@@firstColumn
	test	win.options, AUTO_OUTDENT
	je	@@jumpOne
	push	win.column
	call	CursorToFirstChar
	call	LoadEdit
	pop	win.column
	jb	@@jumpOne
	jcxz	@@emptyLine
	inc	dx
	cmp	dx, win.column
	je	@@outdent		; the cursor is on the first character
@@jumpOne:
	jmp	@@one
@@firstColumn:
	call	JoinToPrevious
@@jumpLeave:
	jmp	@@leave
@@emptyLine:
	mov	dx, win.column
@@outdent:
	mov	newColumn, dx
	push	win.line
; the nearest line above that begins further to the left
@@previous:
	sub	win.line, 1
	jbe	@@noneFound
	call	CursorToFirstChar
	call	LoadEdit
	jb	@@previous
	jcxz	@@previous
	inc	dx
	cmp	dx, newColumn
	jae	@@previous
	pop	win.line
	mov	ax, newColumn
	mov	win.column, ax
	mov	newColumn, dx
@@next:
	mov	ax, win.column
	cmp	ax, newColumn
	je	@@good
	jb	@@insert
	call	DeleteLeft
	call	LoadEdit
	jmp	@@next
@@insert:
	mov	ax, win.column
	cmp	ax, newColumn
	jae	@@good
	mov	byte ptr key, ' '	; a tab was wider than that
	call	InsertBlank
	call	LoadEdit
	jae	@@insert
	jmp	@@leave
@@noneFound:
	mov	ax, newColumn
	mov	win.column, ax
	pop	win.line
@@one:
	call	DeleteLeft
	jmp	@@leave
@@good:
	clc
@@leave:
	LEAVEPROC
BackspaceDelete	endp

; moves the rest of the block, from DS:SI to CX, down to ES:DI, and takes a line off the TEXT. DX = EDITDATA
CloseGap	proc	near
	sub	cx, si
	jae	@@move
	sub	cx, cx
@@move:
	shr	cx, 1
	rep movsw
	mov	ds:[nearLines], 0
	mov	ds, dx
	mov	bx, current
	mov	[bx].textEnd, di
	dec	[bx].textLines
	or	win.redraw, DRAW_BELOW or JOIN_TEXTS
	clc
	ret
CloseGap	endp

; the text changes: a record for undo. Keeps the registers, but loads DS and ES
BeforeDelete	proc	near
	call	MarkBufModified
	call	LoadText
	test	win.options, NO_UNDO
	jne	@@leave
	call	NoteDelete
	call	LoadText
@@leave:
	ret
BeforeDelete	endp

; deletes the character at the cursor, or the end of the line. Carry: nothing is there, or the lines cannot be
; joined
DeleteHere	proc	near
@@next:
	call	FindCursor
	test	di, di
	je	@@jumpNothing
	cmp	di, bx
	jne	@@haveLine
@@jumpNothing:
	jmp	@@nothing
@@haveLine:
	push	ax
	call	FindCursor
	call	LoadText
	pop	ax
	test	ax, ax			; behind the end of the line, or inside a tab
	je	@@found
	mov	cx, es:[di].lineLength
	mov	dx, bx
	sub	dx, di
	sub	dx, LINE_HEAD
	cmp	dx, cx
	jb	@@insideTab
; blanks up to the cursor. The x behind them keeps them from being taken away
	mov	byte ptr key, 'x'
	call	InsertBlank
	call	DeleteLeft
	jmp	@@again
@@insideTab:
	test	win.options, CURSOR_IN_TABS
	je	@@found
; a tab becomes blanks. When the character is the last column of a tab it goes as a whole
	cmp	byte ptr es:[bx].lineLength+1, 9
	je	@@found
	dec	win.column
	mov	byte ptr key, ' '
	call	InsertBlank
@@again:
	call	FindCursor
	call	LoadText
; DS:SI = the character, DX = how many are before it
@@found:
	mov	si, bx
	mov	cx, es:[di].lineLength
	mov	dx, bx
	sub	dx, di
	sub	dx, LINE_HEAD
	cmp	dx, cx
	jae	@@endOfLine
	call	BeforeDelete
	call	MarksDeleteChar
	call	LoadText
	sub	cx, dx
	dec	cx
	mov	bx, current
	call	SpreadNumbers
	mov	bx, [bx].textEnd
	mov	dx, ds
	mov	ax, es
	mov	ds, ax
	dec	[di].textEnd
	mov	di, si
	inc	si
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
; The line is shorter by a word now: the lines behind it move down
	test	di, 1
	jne	@@sameSize
	inc	si
	mov	cx, bx
	sub	cx, si
	jbe	@@lastLine
	shr	cx, 1
	rep movsw
@@lastLine:
	mov	ds, dx
	mov	bx, current
	mov	[bx].textEnd, di
@@sameSize:
	mov	ds, dx
	or	win.redraw, DRAW_LINE or JOIN_TEXTS
	call	ShowPlace
	clc
	jmp	@@leave
; the next line, at ES:BX, comes behind this one
@@endOfLine:
	inc	bx
	and	bl, low (not 1)
	push	si
	mov	si, current
	cmp	bx, [si].textEnd
	pop	si
	jae	@@lastInText
	mov	dx, es:[bx].lineLength
	add	dx, cx
	cmp	dx, MAX_LINE
	jle	@@join
	jmp	@@tooLong
@@join:
	push	bx
	mov	bx, si
	call	BeforeDelete
	pop	bx
	call	MarksJoinLines
	call	LoadText
	push	bx
	push	dx
	mov	bx, current
	call	SpreadNumbers
	pop	dx
	pop	bx
	mov	es:[di].lineLength, dx
	mov	ax, es:[di].lineNumber
	test	ax, ax
	jne	@@numbered
	mov	ax, es:[bx].lineNumber
	mov	es:[di].lineNumber, ax
@@numbered:
	lea	di, [di].lineText
	add	di, cx
	sub	dx, cx
	mov	cx, dx
	mov	si, current
	mov	ax, [si].textEnd
	lea	si, [bx].lineText
	mov	dx, ds
	mov	bx, es
	mov	ds, bx
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	inc	di
	and	di, not 1
	inc	si
	and	si, not 1
	mov	cx, ax
	call	CloseGap
	jmp	@@leave
; the next line is in the next block: it must come into this one, or the line of the cursor goes there
@@lastInText:
	call	TakeFirstLine
	jae	@@jumpAgain
	jcxz	@@nothing
	call	MoveLastLine
	jae	@@jumpAgain
	call	PackTexts
	test	ax, ax
	jne	@@jumpAgain
	call	FindCursorLine
	call	AddText
	jb	@@nothing
	call	MoveLastLine
	call	FindCursorLine
	call	TakeFirstLine
	jb	@@tooLong
@@jumpAgain:
	jmp	@@next
@@tooLong:
	call	LoadEdit
	mov	ax, LINE_TOO_LONG
	or	failures, al
	mov	result, ax
@@nothing:
	stc
@@leave:
	ret
DeleteHere	endp

; command: deletes the character at the cursor
DeleteChar	proc	far
	EDITPROC
	call	DeleteSelection
	jb	@@leave
	call	DeleteHere
@@leave:
	LEAVEPROC
DeleteChar	endp

DoDeleteChar	proc	far
	EDITPROC
	call	DeleteHere
	LEAVEPROC
DoDeleteChar	endp

; deletes the character before the cursor, and writes that for undo
DeleteLeft	proc	far
	EDITPROC
	cmp	win.column, 1
	jbe	@@firstColumn
	call	DoSwitchedLeft
	call	WidthOfLine
	call	LoadEdit
	inc	ax
	cmp	win.column, ax
	jae	@@behind		; behind the end of the line: only the cursor moves
	call	DoDeleteChar
	call	NoteBackspace
	jmp	@@leave
@@firstColumn:
	call	JoinToPrevious
	call	NoteBackspace
	jmp	@@leave
@@behind:
	clc
@@leave:
	LEAVEPROC
DeleteLeft	endp

; deletes from the cursor to the end of the line
DeleteRest	proc	near
	call	FindCursor
	call	LoadText
	test	di, di
	je	@@leave
	sub	win.column, ax		; to the begin of the tab, or the end of the line
	mov	si, bx
	cmp	di, bx
	je	@@leave
	mov	dx, es:[di].lineLength
	test	dx, dx
	je	@@leave
	mov	cx, dx
	sub	cx, si
	add	cx, di
	add	cx, LINE_HEAD
	jle	@@leave
@@next:
	push	cx
	call	DoDeleteChar
	pop	cx
	loop	@@next
@@leave:
	ret
DeleteRest	endp

; command: the same
DeleteToEOL	proc	far
	EDITPROC
	call	HideSelection
	call	DeleteRest
	LEAVEPROC
DeleteToEOL	endp

DoDeleteToEOL	proc	far
	EDITPROC
	call	DeleteRest
	LEAVEPROC
DoDeleteToEOL	endp

; takes the blanks away that the line ends with
TrimLine	proc	far
	EDITPROC
	test	win.options, KEEP_PLACES
	jne	@@leave
	call	FindCursorLine
	call	LoadText
	jb	@@leave
	cmp	bx, dx
	je	@@leave
	mov	di, bx
	mov	bx, es:[di].lineLength
	test	bx, bx
	je	@@leave
	mov	cx, bx
	lea	bx, [bx+di+LINE_HEAD-1]
	call	IsBlank
	call	LoadEdit
	jne	@@leave
	jmp	@@next
@@check:
	call	IsBlank
	call	LoadEdit
	jne	@@found
@@next:
	dec	bx
	loop	@@check
@@found:
	inc	bx
	push	win.column
	call	ColumnOfChar
	call	LoadEdit
	mov	win.column, ax
	call	DoDeleteToEOL
	call	LoadEdit
	pop	win.column
@@leave:
	LEAVEPROC
TrimLine	endp

; writes the blanks that the line begins with anew, with as many tabs as possible
FillWithTabs	proc	far
	EDITPROC
	test	win.options, OPTIMAL_FILL
	je	@@jumpLeave
	test	win.options, TAB_MODE
	je	@@jumpLeave
	push	win.column
	call	CursorToFirstChar
	call	FindCursor
	call	LoadEdit
	jb	@@jumpDone
	cmp	di, bx
	je	@@jumpDone
	mov	ax, win.column
	dec	ax
	jle	@@jumpDone
	sub	dx, dx
	mov	cx, win.tabSize
	cmp	cx, 1
	jg	@@divide
	mov	dx, ax
	sub	ax, ax
	jmp	@@haveTabs
@@jumpDone:
	jmp	@@done
@@jumpLeave:
	jmp	@@leave
@@divide:
	div	cx
; CX = the tabs, DX = the blanks behind them, BX = how many characters there are too many
@@haveTabs:
	mov	si, di
	add	di, LINE_HEAD
	mov	cx, ax
	add	ax, di
	add	ax, dx
	sub	bx, ax
	jle	@@done
	or	win.redraw, DRAW_LINE or JOIN_TEXTS
	push	win.options
	push	bx
	or	win.options, INSERT_MODE
	mov	win.column, 1
	push	dx
	jcxz	@@blanks
	mov	byte ptr key, 9
@@nextTab:
	push	cx
	call	InsertKey
	call	LoadEdit
	pop	cx
	loop	@@nextTab
@@blanks:
	mov	byte ptr key, ' '
	pop	cx
	jcxz	@@old
@@nextBlank:
	push	cx
	call	InsertKey
	call	LoadEdit
	pop	cx
	loop	@@nextBlank
@@old:
	pop	cx			; the old ones are behind the new ones
	jcxz	@@restore
@@nextOld:
	push	cx
	call	DoDeleteChar
	call	LoadEdit
	pop	cx
	loop	@@nextOld
@@restore:
	pop	win.options
@@done:
	pop	win.column
@@leave:
	LEAVEPROC
FillWithTabs	endp

; deletes the line of the cursor
RemoveLine	proc	near
	call	HideSelection
	call	FindCursor
	jb	@@leave
	call	NotePlace
	call	FindCursorLine
	call	LoadText
	mov	bx, current
	call	SpreadNumbers
	mov	win.column, 1
	call	DoDeleteToEOL
	call	LineFollows
	jb	@@leave
	call	DoDeleteChar
@@leave:
	ret
RemoveLine	endp

; command: the same
DeleteLine	proc	far
	EDITPROC
	call	HideSelection
	call	RemoveLine
	LEAVEPROC
DeleteLine	endp

DoDeleteLine	proc	far
	EDITPROC
	call	RemoveLine
	LEAVEPROC
DoDeleteLine	endp

; command: deletes the word at the cursor, or one other character, and the blanks behind it
DeleteWord	proc	far
	EDITPROC
	call	HideSelection
	call	FindCursor
	call	IsWordChar
	jne	@@word
	call	DoDeleteChar
	jmp	@@blanks
@@word:
	call	DoDeleteChar
	call	FindCursor
	call	IsWordChar
	jne	@@word
@@blanks:
	call	FindCursor
	call	IsBlank
	jne	@@leave
	call	DoDeleteChar
	jmp	@@blanks
@@leave:
	LEAVEPROC
DeleteWord	endp

EDIT2_TEXT	ends
	end
