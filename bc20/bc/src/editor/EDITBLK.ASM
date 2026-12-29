; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:2555 */
; /* opts: /ml /m3 */
; EDITBLK.ASM: deletes, moves and copies the block.
;
; When it has more than one line, whole TEXTs are taken out of the list or go to another place in it. To make that
; possible the lines are split where the block begins and ends, and the blocks between lines. blockBreaks says where
; a line was split, and there an x and the end of the line are deleted again afterwards.

	locals
	include EDIT.INC

	extrn	AddLastText:far, BlockVisible:far, CountLines:far, CutText:far, DivideText:far
	extrn	FindCursorLine:far, FindLine:far, FindText:far, FirstText:far, InsertBlank:far
	extrn	KeepBlockFar:far, LoadEdit:far, LoadText:far, MarkBufModified:far, NoteBlock:far
	extrn	NoteCopy:far, NoteMove:far, NotePlace:far, PackTexts:far, SpreadNumbers:far

SEPARATOR	equ	'x'		; see EDITREAD.ASM
BREAK_TEMP	equ	1		; blockBreaks: at tempColumn
BREAK_BEGIN	equ	2		; the begin of the block
BREAK_END	equ	4

heldText	equ	byte ptr [bp-0ah]
bytesLeft	equ	word ptr [bp-0ch]	; of the list
cycleStart	equ	word ptr [bp-0eh]
lowPart		equ	word ptr [bp-10h]	; the first part begins here
highPart	equ	word ptr [bp-12h]	; the second part, and later where the first one will be
partsEnd	equ	word ptr [bp-14h]
freePlace	equ	word ptr [bp-16h]
oldBlockColumn	equ	word ptr [bp-2]
oldBlockLine	equ	word ptr [bp-4]
oldEndColumn	equ	word ptr [bp-6]
oldEndLine	equ	word ptr [bp-8]
oldColumn	equ	word ptr [bp-0ah]
oldLine		equ	word ptr [bp-0ch]
copyLine	equ	word ptr [bp-0eh]	; the line that is copied
skipped		equ	word ptr [bp-10h]	; characters of the first line before the block
lastLength	equ	word ptr [bp-12h]	; those of the last line that are in the block
firstCopied	equ	word ptr [bp-14h]	; the line where the copy begins
copiedLength	equ	word ptr [bp-16h]
noRoom		equ	word ptr [bp-18h]
foundBehind	equ	word ptr [bp-2]	; the cursor is before the found text
savedOptions	equ	word ptr [bp-6]

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	DeleteLeft:far, DoDeleteChar:far, DoEndCursor:far, DoMoveToBlockBeg:far
	extrn	DoMoveToBlockEnd:far, DoMoveToTempPos:far, MarksDeleteBlock:far, MarksMoveBlock:far
	extrn	SetBlockBeg:far, SetBlockEnd:far, SetTempPos:far
	public	CopyBlock, DeleteBlock, MoveBlock, ReplaceFound

; splits the line of the cursor. Carry: failed
BreakTemp	proc	near
	mov	blockBreaks, 0
	cmp	win.column, 1
	jbe	@@leave
	mov	byte ptr key, SEPARATOR
	call	InsertBlank
	call	LoadEdit
	jb	@@leave
	mov	byte ptr key, 13
	call	InsertBlank
	call	LoadEdit
	jb	@@leave
	mov	blockBreaks, BREAK_TEMP
	call	SetTempPos
	call	LoadEdit
	clc
@@leave:
	ret
BreakTemp	endp

; splits the lines where the block begins and ends. Carry: failed. When the block ends at the begin of a line
; there is carry too, and nothing is wrong
BreakBlock	proc	near
	call	DoMoveToBlockBeg
	call	LoadEdit
	cmp	win.column, 1
	jbe	@@endOfBlock
	mov	byte ptr key, SEPARATOR
	call	InsertBlank
	call	LoadEdit
	jb	@@checked
	mov	byte ptr key, 13
	call	InsertBlank
	call	LoadEdit
	jb	@@leave
	or	blockBreaks, BREAK_BEGIN
	call	SetBlockBeg
@@endOfBlock:
	call	DoMoveToBlockEnd
	call	LoadEdit
	cmp	win.column, 1
	jbe	@@leave
	mov	byte ptr key, SEPARATOR
	call	InsertBlank
	call	LoadEdit
@@checked:
	jb	@@leave
	mov	byte ptr key, 13
	call	InsertBlank
	call	LoadEdit
	jb	@@leave
	or	blockBreaks, BREAK_END
	call	SetBlockEnd
	call	LoadEdit
	clc
@@leave:
	ret
BreakBlock	endp

; joins the lines again. The cursor is at tempColumn then
JoinBreaks	proc	near
	test	blockBreaks, BREAK_END
	je	@@begin
	call	DoMoveToBlockEnd
	call	DeleteLeft
	call	DeleteLeft
	call	LoadEdit
@@begin:
	test	blockBreaks, BREAK_BEGIN
	je	@@temp
	call	DoMoveToBlockBeg
	call	DeleteLeft
	call	DeleteLeft
@@temp:
	call	DoMoveToTempPos
	call	LoadEdit
	test	blockBreaks, BREAK_TEMP
	je	@@done
	call	DeleteLeft
	call	DeleteLeft
	call	LoadEdit
@@done:
	mov	blockBreaks, 0
	ret
JoinBreaks	endp

; command
DeleteBlock	proc	far
	EDITPROC
	call	BlockVisible
	jne	@@visible
	jmp	@@leave
@@jumpRestore:
	jmp	@@restore
@@visible:
	push	win.options
	and	win.options, not REPLACE_BLOCK
	call	NotePlace
	call	NoteBlock
	call	MarkBufModified
	call	LoadEdit
	mov	ax, win.blockLine
	cmp	ax, win.endLine
	jne	@@lines
	call	DoMoveToBlockBeg	; in one line: character by character
	call	LoadEdit
	mov	cx, win.endColumn
	sub	cx, win.blockColumn
@@nextChar:
	push	cx
	call	DoDeleteChar
	pop	cx
	loop	@@nextChar
	jmp	@@jumpRestore
@@lines:
	mov	blockBreaks, 0
	call	BreakBlock
	jb	@@jumpRestore
	call	NoteBlock
	call	DoMoveToBlockBeg
	call	PackTexts
	call	DivideText
	jb	@@jumpRestore
	call	DoMoveToBlockEnd
	call	DivideText
	call	LoadEdit
	jb	@@jumpRestore
	push	win.blockLine
	push	win.endLine
	push	win.line
	call	MarksDeleteBlock
	call	LoadEdit
	pop	win.line
	pop	win.endLine
	pop	win.blockLine
	call	DoMoveToBlockBeg
	call	LoadEdit
	call	FindCursorLine
	call	LoadText
; takes the TEXTs out one by one
@@nextText:
	mov	ax, win.endLine
	mov	bx, current
	sub	ax, [bx].textLines
	jb	@@lastText
	cmp	ax, win.blockLine
	jb	@@lastText
	mov	win.endLine, ax
	call	CutText
	call	LoadEdit
	jmp	@@nextText
; a part of the last one is left when the block did not end with it
@@lastText:
	mov	ax, firstLine
	mov	win.line, ax
	mov	win.column, 1
	call	LoadText
	mov	es:[nearLines], 0
	call	DoMoveToBlockBeg
	call	LoadEdit
	test	blockBreaks, BREAK_BEGIN
	je	@@draw
	call	DeleteLeft
	call	DeleteLeft
	call	LoadEdit
@@draw:
	or	win.redraw, DRAW_ALL or JOIN_TEXTS
@@restore:
	pop	win.options
@@leave:
	LEAVEPROC
DeleteBlock	endp

; divides the blocks at the three places, the one that is first in the text first. Carry: no room
DivideTexts	proc	near
	call	LoadEdit
	mov	ax, win.tempLine
	cmp	ax, win.blockLine
	jae	@@block
	call	DoMoveToTempPos
	call	DivideText
	jb	@@leave
@@block:
	call	DoMoveToBlockBeg
	call	DivideText
	jb	@@leave
	call	DoMoveToBlockEnd
	call	DivideText
	jb	@@leave
	call	DoMoveToTempPos
	call	DivideText
@@leave:
	call	LoadEdit
	ret
DivideTexts	endp

; moves the TEXTs of the block before the TEXT with tempLine, or behind the block when that is further down: two
; parts of the list next to each other change places. Each TEXT goes to the place that the one before left free
MoveTexts	proc	near
	call	LoadEdit
	mov	ax, win.blockLine
	call	FindText
	call	LoadEdit
	jb	@@jumpLeave
	mov	lowPart, bx
	jcxz	@@beginFound		; the block must begin with a TEXT
@@jumpLeave:
	jmp	@@jumpLeave2
@@beginFound:
	mov	ax, win.endLine
	call	FindText
	call	LoadEdit
	jb	@@jumpLeave
	test	cx, cx
	je	@@haveEnd
	add	bx, size TEXT
@@haveEnd:
	mov	highPart, bx
	mov	partsEnd, bx
	cmp	bx, lowPart
	jbe	@@jumpLeave
	mov	ax, win.tempLine
	call	FindText
	call	LoadEdit
	jb	@@jumpLeave
	test	cx, cx
	je	@@haveTemp
	add	bx, size TEXT
@@haveTemp:
	cmp	bx, highPart
	ja	@@behind
	mov	ax, lowPart
	mov	highPart, ax
	mov	lowPart, bx
	cmp	bx, ax
	jb	@@turn
@@behind:
	mov	partsEnd, bx
	cmp	bx, highPart
	jbe	@@jumpLeave
@@turn:
	push	ds
	pop	es
	cld
	mov	ax, lowPart
	add	ax, partsEnd
	sub	ax, highPart
	mov	highPart, ax
	mov	ax, partsEnd
	sub	ax, lowPart
	mov	bytesLeft, ax
	mov	ax, lowPart
	mov	cycleStart, ax
	mov	freePlace, ax
	jmp	@@nextCycle
@@next:
	sub	bytesLeft, size TEXT
	jb	@@jumpLeave2
	mov	si, freePlace
	mov	di, si
	cmp	di, highPart
	jae	@@fromBehind
	add	si, partsEnd
	jmp	@@haveSource
@@fromBehind:
	add	si, lowPart
@@haveSource:
	sub	si, highPart
	mov	cx, size TEXT / 2
	cmp	si, cycleStart
	je	@@cycleDone
	mov	freePlace, si
	rep movsw
	jmp	@@next
@@cycleDone:
	push	ss
	pop	ds
	lea	si, heldText
	rep movsw
	push	es
	pop	ds
	cmp	bytesLeft, 0
	je	@@leave
	mov	ax, cycleStart
	add	ax, size TEXT
	mov	cycleStart, ax
	mov	freePlace, ax
@@nextCycle:
	mov	si, ax
	lea	di, heldText
	mov	ax, DGROUP
	mov	es, ax
	mov	cx, size TEXT / 2
	rep movsw
	mov	ax, ds
	mov	es, ax
	jmp	@@next
@@leave:
	ret
@@jumpLeave2:
	jmp	@@leave
MoveTexts	endp

; AX = the lines of the text. Carry: there is no room for the three that the breaks may add
RoomForLines	proc	near
	call	CountLines
	call	LoadEdit
	push	ax
	sub	cx, cx
	mov	ax, 1			; one for each place that is inside a line
	cmp	ax, win.column
	adc	cx, 0
	cmp	ax, win.blockColumn
	adc	cx, 0
	cmp	ax, win.endColumn
	adc	cx, 0
	mov	ax, cx
	mov	cx, -1
	sub	cx, ax
	pop	ax
	cmp	cx, ax
	ret
RoomForLines	endp

; command: moves the block to the cursor. Carry: failed, or the cursor is in the block
MoveBlock	proc	far
	EDITPROC	16h
	call	BlockVisible
	call	LoadEdit
	jne	@@visible
	jmp	@@leave
@@visible:
	call	RoomForLines
	jae	@@haveRoom
	mov	ax, TOO_MANY_LINES
	or	failures, al
	mov	result, ax
@@jumpFailed:
	jmp	@@failedNow
; where the window will be: lines above it that go away count
@@haveRoom:
	mov	ax, win.topLine
	cmp	ax, win.blockLine
	jbe	@@keepTop
	mov	bx, win.endLine
	cmp	ax, bx
	ja	@@haveLast
	mov	bx, ax
@@haveLast:
	sub	bx, win.blockLine
	sub	ax, bx
	jne	@@keepTop
	inc	ax
@@keepTop:
	push	ax
	call	SetTempPos
	call	LoadEdit
	mov	ax, win.tempLine
	mov	bx, win.tempColumn
	cmp	ax, win.blockLine
	jb	@@outside
	jne	@@checkEnd
	cmp	bx, win.blockColumn
	jb	@@outside
@@checkEnd:
	cmp	ax, win.endLine
	ja	@@outside
	jb	@@jumpFailed
	cmp	bx, win.endColumn
	jbe	@@jumpFailed
@@outside:
	call	MarkBufModified
	call	NoteMove
	call	LoadEdit
	push	win.options
	or	win.options, NO_UNDO
	and	win.options, not (INSERT_MODE or REPLACE_BLOCK)
	or	win.redraw, DRAW_ALL or JOIN_TEXTS
	mov	ax, win.tempLine
	call	FindText
	call	LoadText
	jb	@@number
	call	SpreadNumbers
@@number:
	mov	ax, win.blockLine
	mov	cx, win.endLine
	sub	cx, ax
	inc	cx
@@nextNumber:
	push	ax
	push	cx
	call	FindText
	call	LoadText
	jb	@@split
	call	SpreadNumbers		; each line keeps its old number on its way
	pop	cx
	pop	ax
	inc	ax
	loop	@@nextNumber
@@split:
	call	BreakTemp
	jb	@@undo
	call	BreakBlock
	jae	@@divide
@@undo:
	call	JoinBreaks
	call	DeleteLeft
	call	LoadEdit
	jmp	@@failed
@@divide:
	call	DivideTexts
	jae	@@move
; not enough blocks: fill up the others and try again
	call	PackTexts
	call	DivideTexts
	jb	@@undo
@@move:
	call	MoveTexts
	call	FirstText
	call	MarksMoveBlock
	push	ax
	call	DoMoveToBlockEnd
	call	LoadEdit
	pop	ax
	add	ax, win.blockLine
	mov	win.endLine, ax
	test	blockBreaks, BREAK_BEGIN
	je	@@join
	call	DeleteLeft
	call	DeleteLeft
	call	LoadEdit
	and	blockBreaks, low (not BREAK_BEGIN)
@@join:
	mov	ax, win.blockLine
	mov	win.tempLine, ax
	call	JoinBreaks
	pop	win.options
	call	NoteBlock
	call	LoadEdit
	or	win.redraw, DRAW_ALL or JOIN_TEXTS
	clc
	jmp	@@restoreTop
@@failed:
	pop	win.options
	or	win.redraw, DRAW_ALL or JOIN_TEXTS
@@failedNow:
	stc
@@restoreTop:
	pop	win.topLine
@@leave:
	LEAVEPROC
MoveBlock	endp

; command: copies the block to the cursor. The copy is made behind the end of the text and then moved
CopyBlock	proc	far
	EDITPROC	18h
	call	BlockVisible
	jne	@@visible
	jmp	@@leave
@@visible:
	call	RoomForLines
	jb	@@tooMany
	mov	cx, ax
	mov	ax, win.endLine
	sub	ax, win.blockLine
	inc	ax
	je	@@tooMany
	add	ax, cx
	jb	@@tooMany
	cmp	ax, -1
	jb	@@haveRoom
@@tooMany:
	mov	ax, TOO_MANY_LINES
	or	failures, al
	mov	result, ax
	jmp	@@leave
@@haveRoom:
	inc	cx
	mov	firstCopied, cx
	call	MarkBufModified
	call	NoteBlock
	call	FindCursorLine
	call	LoadText
	mov	bx, current
	call	SpreadNumbers
	call	LoadEdit
	push	win.options
	or	win.options, NO_UNDO
	and	win.options, not (INSERT_MODE or REPLACE_BLOCK)
	mov	ax, win.blockLine
	mov	oldBlockLine, ax
	mov	copyLine, ax
	mov	ax, win.blockColumn
	mov	oldBlockColumn, ax
	dec	ax
	mov	skipped, ax
	mov	ax, win.endColumn
	mov	oldEndColumn, ax
	dec	ax
	mov	lastLength, ax
	mov	ax, win.endLine
	mov	oldEndLine, ax
	mov	ax, win.column
	mov	oldColumn, ax
	mov	ax, win.line
	mov	oldLine, ax
	mov	noRoom, 0
@@newText:
	call	AddLastText
	call	LoadEdit
	jae	@@keep
	jmp	@@failed
@@keep:
	call	KeepBlockFar
@@nextLine:
	mov	ax, copyLine
	call	FindLine
	call	LoadText
	jb	@@failed
	cmp	bx, dx
	jae	@@failed
	mov	si, bx
	mov	ax, copyLine
	cmp	ax, win.endLine
	mov	ax, es:[si].lineLength
	jne	@@haveLength
	mov	ax, lastLength
@@haveLength:
	sub	ax, skipped
	jae	@@fits
	sub	ax, ax
@@fits:
	mov	copiedLength, ax
	add	ax, LINE_HEAD
	mov	bx, textsEnd
	mov	di, [bx-size TEXT].textEnd
	add	ax, di
	inc	ax
	and	al, low (not 1)
	cmp	ax, textSize
	ja	@@newText
	mov	[bx-size TEXT].textEnd, ax
	inc	[bx-size TEXT].textLines
	push	ds
	push	es
	les	bx, keptText
	mov	es, es:[bx]
	pop	ds
	cld
	mov	cx, copiedLength
	mov	es:[di].lineLength, cx
	mov	es:[di].lineNumber, 0
	mov	ax, LINE_HEAD
	add	di, ax
	add	ax, skipped
	mov	skipped, 0		; the first line only
	add	si, ax
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	ds
	inc	copyLine
	mov	ax, copyLine
	cmp	ax, win.endLine
	ja	@@copied
	jmp	@@nextLine
@@failed:
	inc	noRoom
@@copied:
	mov	cx, copyLine
	dec	cx
	sub	cx, win.blockLine
	jb	@@good
; the copy is the block for MoveBlock
	mov	ax, firstCopied
	mov	win.blockLine, ax
	add	ax, cx
	mov	win.endLine, ax
	mov	win.blockColumn, 1
	mov	ax, copiedLength
	inc	ax
	mov	win.endColumn, ax
	cmp	noRoom, 0
	jne	@@undo
	call	MoveBlock
	call	LoadEdit
	jae	@@good
; deletes the copy, and the block is where it was
@@undo:
	call	DeleteBlock
	call	DoEndCursor
	call	DeleteLeft
	call	LoadEdit
	mov	ax, oldBlockLine
	mov	win.blockLine, ax
	mov	ax, oldBlockColumn
	mov	win.blockColumn, ax
	mov	ax, oldEndColumn
	mov	win.endColumn, ax
	mov	ax, oldEndLine
	mov	win.endLine, ax
	mov	ax, oldColumn
	mov	win.column, ax
	mov	ax, oldLine
	mov	win.line, ax
	pop	win.options
	jmp	@@leave
; deletes the line that is left at the end
@@good:
	push	win.topLine
	call	SetTempPos
	call	DoEndCursor
	call	DeleteLeft
	call	DoMoveToTempPos
	call	LoadEdit
	pop	win.topLine
	pop	win.options
	call	NoteCopy
	call	LoadEdit
@@leave:
	LEAVEPROC
CopyBlock	endp

; command: argument = a FIND, whose text replaces what Search has found. The block stays where it is
ReplaceFound	proc	far
	EDITPROC	6
	call	NoteBlock
	call	LoadEdit
	mov	ax, win.endColumn	; savedColumn and tempColumn keep the block, and the found text is the block
	mov	win.savedColumn, ax
	mov	ax, win.endLine
	mov	win.savedLine, ax
	mov	ax, win.blockColumn
	mov	bx, win.blockLine
	xchg	win.tempColumn, ax
	xchg	win.tempLine, bx
	mov	cx, win.line
	mov	foundBehind, 0
	mov	win.endColumn, ax
	mov	win.endLine, cx
	cmp	bx, cx
	mov	cx, foundColumn
	jb	@@deleteFound
	ja	@@swap
	cmp	cx, ax
	jle	@@deleteFound
@@swap:
	inc	foundBehind
	xchg	win.endLine, bx
	xchg	win.endColumn, cx
@@deleteFound:
	mov	win.blockLine, bx
	mov	win.blockColumn, cx
	mov	ax, win.options
	mov	savedOptions, ax
	and	win.options, not HIDE_BLOCK
	call	DeleteBlock
	call	LoadEdit
	les	si, dword ptr argument
	mov	cl, es:[si+2]		; FIND: findLength and findText
	mov	ch, 0
	jcxz	@@inserted
	lea	si, [si+3]
@@nextChar:
	push	ds
	push	es
	pop	ds
	lodsb
	pop	ds
	mov	byte ptr key, al
	push	cx
	push	es
	push	si
	call	InsertBlank
	pop	si
	pop	es
	pop	cx
	loop	@@nextChar
@@inserted:
	call	SetBlockEnd
	call	LoadEdit
	cmp	foundBehind, 0
	je	@@forward
; Search goes on at the cursor: before the new text, or behind it
	call	DoMoveToBlockBeg
	call	LoadEdit
	mov	bx, win.blockColumn
	mov	ax, win.endColumn
	mov	cx, win.endLine
	jmp	@@restore
@@forward:
	mov	bx, win.endColumn
	mov	ax, win.blockColumn
	mov	cx, win.blockLine
@@restore:
	mov	foundColumn, ax
	mov	ax, win.tempColumn
	mov	win.blockColumn, ax
	mov	ax, win.tempLine
	mov	win.blockLine, ax
	mov	win.tempColumn, bx
	mov	win.tempLine, cx
	mov	ax, win.savedColumn
	mov	win.endColumn, ax
	mov	ax, win.savedLine
	mov	win.endLine, ax
	mov	ax, savedOptions
	mov	win.options, ax
	LEAVEPROC
ReplaceFound	endp

EDIT2_TEXT	ends
	end
