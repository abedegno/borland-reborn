; /* target: ovr381 */
; /* place: EDIT1_TEXT ovr381:029D */
; /* opts: /ml /m3 */
; EDITINS.ASM: writes the character in key into the text at the cursor. 13 is the end of a line, and so is 10, but
; without INSERT_MODE that one only goes to the next line.
;
; WriteChar and what it calls return with carry when there is no room. PutChar then makes room and tries again.

	locals
	include EDIT.INC

	extrn	BlockVisible:far, CheckPlace:far, CountLines:far, CurrentText:far, DeleteBlock:far
	extrn	DoCursorDown:far, DoDeleteChar:far, DoLeftOfLine:far, DoRightOfLine:far, DropText:far
	extrn	EditError:far, FindCursorLine:far, FirstText:far, HEAP_MODE_SET_BIT13:far
	extrn	KeepText:far, LineFollows:far, LoadEdit:far, LoadText:far, MarkBufModified:far
	extrn	MoveLastLine:far, NoteInsert:far, NotePlace:far, NoteReplace:far, PackTexts:far
	extrn	SplitText:far, SpreadNumbers:far

oldText		equ	dword ptr [bp-4]	; the word of the present block

EDIT1_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT1_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	AddText:far, ColumnOfChar:far, CursorToFirstChar:far, DivideText:far, FindCursor:far
	extrn	MarksInsertChar:far, MarksSplitLine:far
	public	InsertBlank, InsertChar, InsertKey, InsertPlain, JoinPreviousText

; the text changes: a record for undo. Keeps the registers, but loads DS and ES
BeforeInsert	proc	near
	or	win.redraw, DRAW_LINE
	call	MarkBufModified
	call	LoadEdit
	test	win.options, NO_UNDO
	jne	@@leave
	call	NoteInsert
	call	LoadText
@@leave:
	ret
BeforeInsert	endp

; the same for a character that is written over another
BeforeReplace	proc	near
	or	win.redraw, DRAW_LINE
	call	MarkBufModified
	call	LoadText
	test	win.options, NO_UNDO
	jne	@@leave
	call	NoteReplace
	call	LoadText
@@leave:
	ret
BeforeReplace	endp

; a text without lines gets an empty one. Carry: it has lines, or there is no room
AddFirstLine	proc	near
@@next:
	mov	bx, offset texts
	cmp	bx, textsEnd
	je	@@newText
	cmp	[bx].textLines, 0
	jne	@@notEmpty
	call	FirstText		; an empty TEXT: take it out and look again
	call	DropText
	call	LoadEdit
	jmp	@@next
@@newText:
	call	AddText
	jb	@@leave
	call	CurrentText
	call	LoadText
	jb	@@leave
	mov	bx, [bx].textEnd
	mov	es:[bx].lineLength, 0
	mov	es:[bx].lineNumber, 0
	lea	ax, [bx].textBlock
	mov	bx, current
	mov	[bx].textEnd, ax
	inc	[bx].textLines
	clc
	jmp	@@leave
@@notEmpty:
	stc
@@leave:
	ret
AddFirstLine	endp

; Splits the line at ES:DI before the character at ES:SI, which is character CX of DX. The cursor goes to the
; begin of the second line
SplitLine	proc	near
; how much longer the two lines are than the one
	mov	ax, dx
	sub	ax, cx
	add	ax, LINE_HEAD+1
	and	al, low (not 1)
	add	ax, cx
	add	ax, LINE_HEAD+1
	and	al, low (not 1)
	sub	ax, 5
	sub	ax, dx
	and	al, low (not 1)
	mov	bx, current
	add	ax, [bx].textEnd
	cmp	ax, textSize
	jbe	@@fits
	stc
	jmp	@@leave
@@fits:
	call	BeforeInsert
	call	MarksSplitLine
	call	LoadText
	call	SpreadNumbers
; the first line gets its length. The second one has the number only when the first one is empty
	push	ds
	xchg	[bx].textEnd, ax
	inc	[bx].textLines
	mov	es:[di].lineLength, cx
	sub	bx, bx
	test	cx, cx
	jne	@@numbered
	xchg	es:[di].lineNumber, bx
@@numbered:
	push	bx
	mov	bx, di
	add	bx, 6
	add	bx, cx
	and	bl, low (not 1)
	add	di, 6
	add	di, dx
	and	di, not 1
	sub	dx, cx
; what is behind the line moves up, then the second half of the line
	mov	cx, ax
	sub	cx, di
	shr	cx, 1
	push	bx
	mov	bx, current
	mov	di, [bx].textEnd
	pop	bx
	dec	di
	dec	di
	push	es
	pop	ds
	push	si
	mov	si, ax
	std
	lodsw
	rep movsw
	pop	ax
	mov	cx, dx
	test	al, 1
	jne	@@copy
	test	cl, 1
	jne	@@odd
	inc	si
	inc	si
@@odd:
	dec	si
@@copy:
	mov	cx, di
	sub	cx, bx
	shr	cx, 1
	rep movsw
	cld
	mov	[di].textEnd, dx
	pop	ax
	mov	[di].textLines, ax
	pop	ds
	mov	win.column, 1
	or	win.redraw, DRAW_FROM_ABOVE
	call	DoCursorDown
	call	LoadEdit
	clc
@@leave:
	ret
SplitLine	endp

; inserts the character at ES:SI into the line at ES:DI, which has DX
InsertInLine	proc	near
	mov	ax, dx
	add	ax, 10h
	cmp	ax, textSize
	jae	@@noRoom
	test	dl, 1			; with an odd length there is a byte free behind the line
	je	@@insert
	mov	bx, current
	mov	ax, [bx].textEnd
	cmp	ax, textSize
	jb	@@grow
@@noRoom:
	stc
	jmp	@@leave
@@grow:
	mov	cx, ax
	add	[bx].textEnd, 2
	push	si
	push	di
	mov	ax, es:[di].lineLength
	add	ax, di
	add	ax, 5
	push	ds
	push	es
	pop	ds
	mov	di, cx
	sub	cx, ax
	jae	@@1
@@move:
	sub	cx, cx
@@1:
	shr	cx, 1
	lea	si, [di-size TEXT].textBlock+2
	std
	rep movsw
	cld
	pop	ds
	pop	di
	pop	si
@@insert:
	call	BeforeInsert
; backwards by words, and the odd byte
	mov	al, byte ptr key
	push	di
	push	ds
	push	es
	pop	ds
	mov	cx, [di].textEnd
	inc	[di].textEnd
	sub	cx, si
	add	cx, di
	add	cx, 5
	add	si, cx
	mov	di, si
	dec	si
	shr	cx, 1
	std
	dec	si
	dec	di
	rep movsw
	inc	si
	inc	di
	rcl	cx, 1
	rep movsb
	cld
	inc	si
	stosb
	pop	ds
	pop	di
	call	MarksInsertChar
	inc	si
	mov	bx, si
	call	ColumnOfChar
	call	LoadEdit
	mov	win.column, ax
	clc
@@leave:
	ret
InsertInLine	endp

; writes the character at ES:BX, in the line at ES:DI
WriteChar	proc	near
	test	di, di
	jne	@@haveLine
	jmp	@@noRoom
@@haveLine:
	mov	si, bx
	cmp	di, bx			; behind the last line: a new one
	je	@@emptyLine
	mov	dx, es:[di].lineLength
	mov	cx, si
	sub	cx, di
	sub	cx, 5
	test	win.options, INSERT_MODE
	je	@@insert
; over the old character
	mov	al, byte ptr key
	cmp	al, 13
	je	@@nextLine
	cmp	al, 10
	je	@@nextLine
	cmp	cx, dx
	jae	@@insert
	call	BeforeReplace
	mov	byte ptr es:[si].lineLength, al
	inc	si
	mov	bx, si
	call	ColumnOfChar
	call	LoadEdit
	mov	win.column, ax
	clc
	jmp	@@leave
@@emptyLine:
	lea	ax, [si].lineText
	inc	ax
	and	al, low (not 1)
	cmp	ax, textSize
	ja	@@noRoom
	sub	dx, dx
	mov	es:[di].lineLength, dx
	mov	win.column, 1
	or	win.redraw, DRAW_FROM_ABOVE
	mov	bx, current
	mov	[bx].textEnd, ax
	inc	[bx].textLines
	mov	dx, es:[di].lineLength
	sub	cx, cx
@@insert:
	cmp	byte ptr key, 10
	je	@@leave
	cmp	byte ptr key, 13
	je	@@split
	call	InsertInLine
	jmp	@@leave
@@split:
	call	SplitLine
	jmp	@@leave
@@noRoom:
	stc
	jmp	@@leave
; over the end of the line: to the begin of the next one
@@nextLine:
	call	LineFollows
	jb	@@lastLine
	call	DoCursorDown
	call	DoLeftOfLine
	call	LoadEdit
	test	win.options, AUTO_INDENT
	je	@@leave
	call	CursorToFirstChar
	call	LoadEdit
	jmp	@@leave
@@lastLine:
	call	DoRightOfLine
	call	LoadEdit
	push	win.options
	and	win.options, not INSERT_MODE
	call	InsertKey
	call	LoadEdit
	pop	win.options
@@leave:
	ret
WriteChar	endp

; WriteChar at the cursor. When it is behind the end of its line, blanks fill the gap: with undo one by one, else
; all at once
InsertHere	proc	near
	call	FindCursor
	call	LoadText
	jb	@@jumpLeave
	cmp	byte ptr key, 13
	je	@@write
	mov	cx, ax
	mov	ax, bx
	sub	ax, di
	sub	ax, 5
	sub	ax, es:[di].lineLength
	je	@@atEnd
	jcxz	@@write
	cmp	byte ptr key, 9
	je	@@write
	test	win.options, NO_UNDO
	jne	@@write
	call	NotePlace
	call	LoadText
	sub	win.column, cx
	mov	al, byte ptr key
	push	ax
	push	win.options
	and	win.options, not INSERT_MODE
	mov	byte ptr key, ' '
@@nextBlank:
	push	cx
	call	WriteChar
	call	FindCursor
	call	LoadText
	pop	cx
	loop	@@nextBlank
	pop	win.options
	pop	ax
	mov	byte ptr key, al
@@write:
	call	WriteChar
	jmp	@@jumpLeave
@@atEnd:
	inc	cx
	mov	ax, cx
	add	ax, es:[di].lineLength
	jb	@@jumpLeave
	add	ax, 10h
	jb	@@jumpLeave
	cmp	ax, textSize
	jb	@@room
	stc
@@jumpLeave:
	jmp	@@leave
@@room:
	mov	si, current
	mov	ax, textSize
	sub	ax, [si].textEnd
	cmp	ax, cx
	jb	@@noRoom
	jmp	@@fill
; the block is full: the lines behind this one go to another block
@@noRoom:
	add	ax, di
	sub	ax, 4
	cmp	ax, cx
	jae	@@splitText
	mov	ax, textSize
	sub	ax, di
	sub	ax, 5
	sub	ax, es:[di].lineLength
	cmp	ax, cx
	jae	@@nextText
	call	DivideText
	call	LoadEdit
	jae	@@nextText
@@jumpFailed:
	jmp	@@jumpLeave
@@nextText:
	call	FindCursorLine
	call	LoadText
	mov	ax, es:[bx].lineLength
	add	ax, bx
	add	ax, 6
	mov	bx, current
	cmp	ax, [bx].textEnd
	jae	@@again
	inc	win.line
	call	SplitText
	call	LoadEdit
	dec	win.line
	jae	@@splitText
	call	AddText
	call	LoadEdit
	jb	@@jumpLeave
	inc	win.line
	call	SplitText
	call	LoadEdit
	dec	win.line
	jae	@@again
	jmp	@@jumpFailed
@@splitText:
	call	DivideText
	call	LoadEdit
	jb	@@jumpFailed
@@again:
	call	FindCursor
	call	LoadText
	mov	cx, ax
	inc	cx
; CX = the blanks and the character
@@fill:
	mov	bx, es:[di].lineLength
	lea	ax, [bx+di].textBlock
	and	al, low (not 1)
	add	bx, cx
	lea	bx, [bx+di].textBlock
	and	bl, low (not 1)
	sub	bx, ax
	push	di
	push	cx
	mov	di, current
	mov	si, [di].textEnd
	mov	cx, si
	sub	cx, ax
	shr	cx, 1
	add	[di].textEnd, bx
	dec	si
	dec	si
	lea	di, [bx+si].textEnd
	push	ds
	push	es
	pop	ds
	std
	rep movsw
	pop	ds
	cld
	pop	cx
	pop	di
	mov	bx, es:[di].lineLength
	add	es:[di].lineLength, cx
	lea	si, [bx+di].lineText
	mov	al, 20h
	dec	cx
	mov	ah, byte ptr key
	jcxz	@@last
	mov	byte ptr key, al
	call	NotePlace		; the place before the blanks
	call	LoadText
@@count:
	call	BeforeInsert		; one record for each
	xchg	si, di
	stosb
	xchg	si, di
	loop	@@count
	mov	byte ptr key, ah
@@last:
	mov	al, ah
	mov	byte ptr es:[si].lineLength, al
	call	BeforeInsert
	call	MarksInsertChar
	inc	si
	mov	bx, si
	call	ColumnOfChar
	call	LoadEdit
	mov	win.column, ax
	clc
@@leave:
	ret
InsertHere	endp

; makes room by moving the first line of the present block to the end of the one before. Carry: it cannot be done
JoinPreviousText	proc	far
	EDITPROC	4
	mov	bx, current
	cmp	bx, offset texts
	jbe	@@failed
	call	KeepText
	jb	@@failed
	mov	bx, current
	les	bx, [bx-size TEXT].textBlock
	mov	word ptr oldText, bx
	mov	word ptr oldText+2, es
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
	call	LoadEdit
	pop	bx
	pop	es
	mov	ax, es:[bx]
	cmp	ax, SWAPPED_OUT
	ja	@@loaded
	jmp	EditError
@@loaded:
	mov	bx, current
	mov	ax, textSize
	sub	ax, [bx-size TEXT].textEnd
	jbe	@@failed
	les	si, keptText
	mov	es, es:[si]
	mov	cx, es:[size NEAR_LINE].lineLength
	add	cx, LINE_HEAD+1
	and	cl, low (not 1)
	cmp	ax, cx
	jae	@@move
@@failed:
	stc
	jmp	@@leave
@@move:
	call	SpreadNumbers
	les	bx, oldText
	mov	es, es:[bx]
	mov	bx, current
	sub	bx, size TEXT
	call	SpreadNumbers
	add	bx, size TEXT
	inc	[bx-size TEXT].textLines
	dec	[bx].textLines
	mov	di, [bx-size TEXT].textEnd
	add	[bx-size TEXT].textEnd, cx
	sub	[bx].textEnd, cx
	mov	bx, [bx].textEnd
	push	ds
	lds	si, keptText
	mov	ds, [si]
	mov	si, size NEAR_LINE
	cld
	shr	cx, 1
	rep movsw
	push	ds
	pop	es
	mov	di, size NEAR_LINE
	mov	ds:[nearLines], 0
	mov	cx, bx
	sub	cx, di
	shr	cx, 1
	rep movsw
	pop	ds
	inc	firstLine
	clc
@@leave:
	LEAVEPROC
JoinPreviousText	endp

; with REPLACE_BLOCK: deletes the block that the character replaces
ReplaceBlock	proc	near
	test	win.options, REPLACE_BLOCK
	je	@@leave
	call	BlockVisible
	call	LoadEdit
	je	@@leave
	push	win.options
	and	win.options, not REPLACE_BLOCK
	mov	al, byte ptr key
	push	ax
	call	DeleteBlock
	call	LoadEdit
	pop	ax
	mov	byte ptr key, al
	pop	win.options
@@leave:
	ret
ReplaceBlock	endp

; writes the character at the cursor, and makes room when there is none. Carry: failed, result has the reason
PutChar	proc	near
	test	win.options, INSERT_MODE
	jne	@@begin
	cmp	byte ptr key, 13
	jne	@@checkLength
	call	CountLines
	call	LoadEdit
	cmp	ax, -1			; not more than 65534 lines
	jb	@@nextLine
	mov	ax, TOO_MANY_LINES
	or	failures, al
	mov	result, ax
	stc
	jmp	@@leave
@@checkLength:
	call	FindCursorLine
	call	LoadText
	jb	@@begin
	cmp	es:[bx].lineLength, MAX_LINE
	jle	@@begin
	mov	ax, LINE_TOO_LONG
	or	failures, al
	mov	result, ax
	stc
	jmp	@@leave
@@nextLine:
	inc	ax
; twice: as the text is, then with all blocks filled up
@@begin:
	mov	cx, 2
	push	cx
	jmp	@@inner
@@againOuter:
	push	cx
	call	PackTexts
@@inner:
	mov	cx, 4
@@again:
	push	cx
	call	InsertHere
	jae	@@done
	call	JoinPreviousText
	jb	@@split
	call	InsertHere
	jae	@@done
	jmp	@@newText
@@split:
	call	MoveLastLine
	jae	@@retry
	call	AddFirstLine
	jae	@@retry
@@newText:
	call	AddText
	jb	@@noRoom
	call	MoveLastLine
	jb	@@noRoom
@@retry:
	pop	cx
	loop	@@again
	jmp	@@nextOuter
@@noRoom:
	pop	cx
@@nextOuter:
	pop	cx
	loop	@@againOuter
	stc
	jmp	@@leaveLoaded
@@done:
	pop	cx
	pop	cx
	sub	ax, ax
@@leaveLoaded:
	call	LoadEdit
@@leave:
	ret
PutChar	endp

; the character is written at the cursor, with nothing else. Carry: failed
InsertChar	proc	far
	EDITPROC
	push	si
	push	di
	call	ReplaceBlock
	call	CheckPlace
	call	LoadEdit
	call	PutChar
	pop	di
	pop	si
	LEAVEPROC
InsertChar	endp

; the same as the engine needs it: always inserted, without looking at the block or the width of a tab
InsertPlain	proc	far
	EDITPROC
	call	ReplaceBlock
	push	win.options
	and	win.options, not (INSERT_MODE or OPTIMAL_FILL)
	or	win.options, TAB_MODE or KEEP_PLACES
	call	InsertChar
	call	LoadEdit
	pop	win.options
	LEAVEPROC
InsertPlain	endp

; the character as the user types it: after the end of a line the new one can begin with the blanks of the one
; before. Carry: failed
InsertKey	proc	far
	EDITPROC
	push	si
	push	di
	call	ReplaceBlock
	push	win.options
	call	CheckPlace
	call	LoadEdit
	cmp	byte ptr key, 13
	jne	@@noIndent
	test	win.options, AUTO_INDENT
	je	@@noIndent
	test	win.options, INSERT_MODE
	jne	@@noIndent
	push	win.column
	call	CursorToFirstChar
	call	LoadEdit
	pop	ax
	jcxz	@@newLine
	cmp	ax, win.column
	jg	@@newLine
; only blanks before the cursor: the new line goes above them
	push	win.column
	mov	win.column, 1
	call	PutChar
	pop	win.column
@@jumpLeave:
	jmp	@@leave
@@noIndent:
	call	PutChar
	jmp	@@jumpLeave
@@newLine:
	mov	win.column, ax
	call	PutChar
	jb	@@jumpLeave
; the blanks of the nearest line above that has something else
	push	win.line
@@previous:
	dec	win.line
	je	@@found
	call	CursorToFirstChar
	call	LoadEdit
	jcxz	@@previous
@@found:
	pop	win.line
	call	FindCursorLine
	call	LoadText
	cmp	es:[bx].lineLength, 0
	je	@@good
	mov	cx, win.column
	mov	win.column, 1
	dec	cx
	je	@@good
	and	win.options, not INSERT_MODE
	push	cx
	mov	byte ptr key, 'x'	; holds the line while the blanks are inserted: blanks at the end would be taken away
	call	PutChar
	mov	win.column, 1
	pop	cx
	test	win.options, TAB_MODE
	je	@@nextBlank
@@nextTab:
	sub	cx, win.tabSize
	jb	@@restTab
	push	cx
	mov	byte ptr key, 9
	call	PutChar
	pop	cx
	jb	@@leave
	jmp	@@nextTab
@@restTab:
	add	cx, win.tabSize
	je	@@deleteMark
@@nextBlank:
	push	cx
	mov	byte ptr key, ' '
	call	PutChar
	pop	cx
	jb	@@leave
	loop	@@nextBlank
@@deleteMark:
	call	DoDeleteChar
	call	LoadEdit
@@good:
	clc
@@leave:
	pop	win.options
	pop	di
	pop	si
	LEAVEPROC
InsertKey	endp

; InsertChar that always inserts, but without the rest: used for the blanks of a tab
InsertBlank	proc	far
	EDITPROC
	call	ReplaceBlock
	push	win.options
	and	win.options, not INSERT_MODE
	call	InsertChar
	call	LoadEdit
	pop	win.options
	LEAVEPROC
InsertBlank	endp

EDIT1_TEXT	ends
	end
