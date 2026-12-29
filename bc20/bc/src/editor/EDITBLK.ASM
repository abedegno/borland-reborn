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

	extrn	EK_ADD_LAST_SEGMENT:far, EK_BLOCK_VISIBLE:far, EK_COUNT_TEXT_LINES:far
	extrn	EK_CUT_TEXT:far, EK_DIVIDE_SEGMENT:far, EK_FIND_A_LINE:far
	extrn	EK_FIND_CURSOR_LINE:far, EK_FIND_LINE_SEGMENT:far, EK_GOTO_FIRST_SEGMENT:far
	extrn	EK_INSERT_BLANK:far, EK_KEEP_THE_BLOCK:far, EK_LOAD_EDIT:far
	extrn	EK_LOAD_SEGMENT:far, EK_NOTE_BLOCK:far, EK_NOTE_COPY:far, EK_NOTE_MOVE:far
	extrn	EK_NOTE_PLACE:far, EK_PACK_SEGMENTS:far, EK_SPREAD_NUMBERS:far
	extrn	MCMD_MARK_BUF_MODIFIED:far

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
	extrn	EK_BACKSPACE_DELETE:far, EK_DELETE_CHARACTER:far, EK_END_CURSOR:far
	extrn	EK_MOVE_TO_BLOCK_BEG:far, EK_MOVE_TO_BLOCK_END:far, EK_MOVE_TO_TEMP_POS:far
	extrn	EK_UPDATE_AFTER_MOVE:far, EK_UPDATE_ON_DELETE:far, MCMD_SET_BLOCK_BEG:far
	extrn	MCMD_SET_BLOCK_END:far, MCMD_SET_TEMP_POS:far
	public	MCMD_COPY_BLOCK, MCMD_DELETE_BLOCK, MCMD_MOVE_BLOCK, MCMD_REPLACE_FOUND

; splits the line of the cursor. Carry: failed
BreakTemp	proc	near
	mov	blockBreaks, 0
	cmp	win.column, 1
	jbe	@@leave
	mov	byte ptr key, SEPARATOR
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	jb	@@leave
	mov	byte ptr key, 13
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	jb	@@leave
	mov	blockBreaks, BREAK_TEMP
	call	MCMD_SET_TEMP_POS
	call	EK_LOAD_EDIT
	clc
@@leave:
	ret
BreakTemp	endp

; splits the lines where the block begins and ends. Carry: failed. When the block ends at the begin of a line
; there is carry too, and nothing is wrong
BreakBlock	proc	near
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_LOAD_EDIT
	cmp	win.column, 1
	jbe	@@endOfBlock
	mov	byte ptr key, SEPARATOR
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	jb	@@checked
	mov	byte ptr key, 13
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	jb	@@leave
	or	blockBreaks, BREAK_BEGIN
	call	MCMD_SET_BLOCK_BEG
@@endOfBlock:
	call	EK_MOVE_TO_BLOCK_END
	call	EK_LOAD_EDIT
	cmp	win.column, 1
	jbe	@@leave
	mov	byte ptr key, SEPARATOR
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
@@checked:
	jb	@@leave
	mov	byte ptr key, 13
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	jb	@@leave
	or	blockBreaks, BREAK_END
	call	MCMD_SET_BLOCK_END
	call	EK_LOAD_EDIT
	clc
@@leave:
	ret
BreakBlock	endp

; joins the lines again. The cursor is at tempColumn then
JoinBreaks	proc	near
	test	blockBreaks, BREAK_END
	je	@@begin
	call	EK_MOVE_TO_BLOCK_END
	call	EK_BACKSPACE_DELETE
	call	EK_BACKSPACE_DELETE
	call	EK_LOAD_EDIT
@@begin:
	test	blockBreaks, BREAK_BEGIN
	je	@@temp
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_BACKSPACE_DELETE
	call	EK_BACKSPACE_DELETE
@@temp:
	call	EK_MOVE_TO_TEMP_POS
	call	EK_LOAD_EDIT
	test	blockBreaks, BREAK_TEMP
	je	@@done
	call	EK_BACKSPACE_DELETE
	call	EK_BACKSPACE_DELETE
	call	EK_LOAD_EDIT
@@done:
	mov	blockBreaks, 0
	ret
JoinBreaks	endp

; command
MCMD_DELETE_BLOCK	proc	far
	EDITPROC
	call	EK_BLOCK_VISIBLE
	jne	@@visible
	jmp	@@leave
@@jumpRestore:
	jmp	@@restore
@@visible:
	push	win.options
	and	win.options, not REPLACE_BLOCK
	call	EK_NOTE_PLACE
	call	EK_NOTE_BLOCK
	call	MCMD_MARK_BUF_MODIFIED
	call	EK_LOAD_EDIT
	mov	ax, win.blockLine
	cmp	ax, win.endLine
	jne	@@lines
	call	EK_MOVE_TO_BLOCK_BEG	; in one line: character by character
	call	EK_LOAD_EDIT
	mov	cx, win.endColumn
	sub	cx, win.blockColumn
@@nextChar:
	push	cx
	call	EK_DELETE_CHARACTER
	pop	cx
	loop	@@nextChar
	jmp	@@jumpRestore
@@lines:
	mov	blockBreaks, 0
	call	BreakBlock
	jb	@@jumpRestore
	call	EK_NOTE_BLOCK
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_PACK_SEGMENTS
	call	EK_DIVIDE_SEGMENT
	jb	@@jumpRestore
	call	EK_MOVE_TO_BLOCK_END
	call	EK_DIVIDE_SEGMENT
	call	EK_LOAD_EDIT
	jb	@@jumpRestore
	push	win.blockLine
	push	win.endLine
	push	win.line
	call	EK_UPDATE_ON_DELETE
	call	EK_LOAD_EDIT
	pop	win.line
	pop	win.endLine
	pop	win.blockLine
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_LOAD_EDIT
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
; takes the TEXTs out one by one
@@nextText:
	mov	ax, win.endLine
	mov	bx, current
	sub	ax, [bx].textLines
	jb	@@lastText
	cmp	ax, win.blockLine
	jb	@@lastText
	mov	win.endLine, ax
	call	EK_CUT_TEXT
	call	EK_LOAD_EDIT
	jmp	@@nextText
; a part of the last one is left when the block did not end with it
@@lastText:
	mov	ax, firstLine
	mov	win.line, ax
	mov	win.column, 1
	call	EK_LOAD_SEGMENT
	mov	es:[nearLines], 0
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_LOAD_EDIT
	test	blockBreaks, BREAK_BEGIN
	je	@@draw
	call	EK_BACKSPACE_DELETE
	call	EK_BACKSPACE_DELETE
	call	EK_LOAD_EDIT
@@draw:
	or	win.redraw, DRAW_ALL or JOIN_TEXTS
@@restore:
	pop	win.options
@@leave:
	LEAVEPROC
MCMD_DELETE_BLOCK	endp

; divides the blocks at the three places, the one that is first in the text first. Carry: no room
DivideTexts	proc	near
	call	EK_LOAD_EDIT
	mov	ax, win.tempLine
	cmp	ax, win.blockLine
	jae	@@block
	call	EK_MOVE_TO_TEMP_POS
	call	EK_DIVIDE_SEGMENT
	jb	@@leave
@@block:
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_DIVIDE_SEGMENT
	jb	@@leave
	call	EK_MOVE_TO_BLOCK_END
	call	EK_DIVIDE_SEGMENT
	jb	@@leave
	call	EK_MOVE_TO_TEMP_POS
	call	EK_DIVIDE_SEGMENT
@@leave:
	call	EK_LOAD_EDIT
	ret
DivideTexts	endp

; moves the TEXTs of the block before the TEXT with tempLine, or behind the block when that is further down: two
; parts of the list next to each other change places. Each TEXT goes to the place that the one before left free
MoveTexts	proc	near
	call	EK_LOAD_EDIT
	mov	ax, win.blockLine
	call	EK_FIND_LINE_SEGMENT
	call	EK_LOAD_EDIT
	jb	@@jumpLeave
	mov	lowPart, bx
	jcxz	@@beginFound		; the block must begin with a TEXT
@@jumpLeave:
	jmp	@@jumpLeave2
@@beginFound:
	mov	ax, win.endLine
	call	EK_FIND_LINE_SEGMENT
	call	EK_LOAD_EDIT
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
	call	EK_FIND_LINE_SEGMENT
	call	EK_LOAD_EDIT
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
	call	EK_COUNT_TEXT_LINES
	call	EK_LOAD_EDIT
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
MCMD_MOVE_BLOCK	proc	far
	EDITPROC	16h
	call	EK_BLOCK_VISIBLE
	call	EK_LOAD_EDIT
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
	call	MCMD_SET_TEMP_POS
	call	EK_LOAD_EDIT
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
	call	MCMD_MARK_BUF_MODIFIED
	call	EK_NOTE_MOVE
	call	EK_LOAD_EDIT
	push	win.options
	or	win.options, NO_UNDO
	and	win.options, not (INSERT_MODE or REPLACE_BLOCK)
	or	win.redraw, DRAW_ALL or JOIN_TEXTS
	mov	ax, win.tempLine
	call	EK_FIND_LINE_SEGMENT
	call	EK_LOAD_SEGMENT
	jb	@@number
	call	EK_SPREAD_NUMBERS
@@number:
	mov	ax, win.blockLine
	mov	cx, win.endLine
	sub	cx, ax
	inc	cx
@@nextNumber:
	push	ax
	push	cx
	call	EK_FIND_LINE_SEGMENT
	call	EK_LOAD_SEGMENT
	jb	@@split
	call	EK_SPREAD_NUMBERS	; each line keeps its old number on its way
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
	call	EK_BACKSPACE_DELETE
	call	EK_LOAD_EDIT
	jmp	@@failed
@@divide:
	call	DivideTexts
	jae	@@move
; not enough blocks: fill up the others and try again
	call	EK_PACK_SEGMENTS
	call	DivideTexts
	jb	@@undo
@@move:
	call	MoveTexts
	call	EK_GOTO_FIRST_SEGMENT
	call	EK_UPDATE_AFTER_MOVE
	push	ax
	call	EK_MOVE_TO_BLOCK_END
	call	EK_LOAD_EDIT
	pop	ax
	add	ax, win.blockLine
	mov	win.endLine, ax
	test	blockBreaks, BREAK_BEGIN
	je	@@join
	call	EK_BACKSPACE_DELETE
	call	EK_BACKSPACE_DELETE
	call	EK_LOAD_EDIT
	and	blockBreaks, low (not BREAK_BEGIN)
@@join:
	mov	ax, win.blockLine
	mov	win.tempLine, ax
	call	JoinBreaks
	pop	win.options
	call	EK_NOTE_BLOCK
	call	EK_LOAD_EDIT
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
MCMD_MOVE_BLOCK	endp

; command: copies the block to the cursor. The copy is made behind the end of the text and then moved
MCMD_COPY_BLOCK	proc	far
	EDITPROC	18h
	call	EK_BLOCK_VISIBLE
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
	call	MCMD_MARK_BUF_MODIFIED
	call	EK_NOTE_BLOCK
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	mov	bx, current
	call	EK_SPREAD_NUMBERS
	call	EK_LOAD_EDIT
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
	call	EK_ADD_LAST_SEGMENT
	call	EK_LOAD_EDIT
	jae	@@keep
	jmp	@@failed
@@keep:
	call	EK_KEEP_THE_BLOCK
@@nextLine:
	mov	ax, copyLine
	call	EK_FIND_A_LINE
	call	EK_LOAD_SEGMENT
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
; the copy is the block for MCMD_MOVE_BLOCK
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
	call	MCMD_MOVE_BLOCK
	call	EK_LOAD_EDIT
	jae	@@good
; deletes the copy, and the block is where it was
@@undo:
	call	MCMD_DELETE_BLOCK
	call	EK_END_CURSOR
	call	EK_BACKSPACE_DELETE
	call	EK_LOAD_EDIT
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
	call	MCMD_SET_TEMP_POS
	call	EK_END_CURSOR
	call	EK_BACKSPACE_DELETE
	call	EK_MOVE_TO_TEMP_POS
	call	EK_LOAD_EDIT
	pop	win.topLine
	pop	win.options
	call	EK_NOTE_COPY
	call	EK_LOAD_EDIT
@@leave:
	LEAVEPROC
MCMD_COPY_BLOCK	endp

; command: argument = a FIND, whose text replaces what MCMD_SEARCH has found. The block stays where it is
MCMD_REPLACE_FOUND	proc	far
	EDITPROC	6
	call	EK_NOTE_BLOCK
	call	EK_LOAD_EDIT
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
	call	MCMD_DELETE_BLOCK
	call	EK_LOAD_EDIT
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
	call	EK_INSERT_BLANK
	pop	si
	pop	es
	pop	cx
	loop	@@nextChar
@@inserted:
	call	MCMD_SET_BLOCK_END
	call	EK_LOAD_EDIT
	cmp	foundBehind, 0
	je	@@forward
; MCMD_SEARCH goes on at the cursor: before the new text, or behind it
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_LOAD_EDIT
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
MCMD_REPLACE_FOUND	endp

EDIT2_TEXT	ends
	end
