; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:2555 */
; /* opts: /ml /m3 */
; /* in 3.0: 67 at 285F */
; EDITBLK.ASM: deletes, moves and copies the block.
;
; When it has more than one line, whole TEXTs are taken out of the list or go to another place in it. To make that
; possible the lines are split where the block begins and ends, and the blocks between lines. blockBreaks says where
; a line was split, and there an x and the end of the line are deleted again afterwards.

	locals
	include EDIT.INC

SEPARATOR	equ	'x'		; see EDITREAD.ASM
BREAK_TEMP	equ	1		; blockBreaks: at tempColumn
BREAK_BEGIN	equ	2		; the beginning of the block
BREAK_END	equ	4

heldText	equ	byte ptr [bp-size TEXT]
bytesLeft	equ	word ptr [bp-size TEXT-2]	; of the list
cycleStart	equ	word ptr [bp-size TEXT-4]
lowPart		equ	word ptr [bp-size TEXT-6]	; the first part begins here
highPart	equ	word ptr [bp-size TEXT-8]	; the second part, and later where the first one will be
partsEnd	equ	word ptr [bp-size TEXT-0ah]
freePlace	equ	word ptr [bp-size TEXT-0ch]
ifdef	TC101
copyLine	equ	word ptr [bp-2]	; the line that is copied
skipped		equ	word ptr [bp-4]	; characters of the first line before the block
lastLength	equ	word ptr [bp-6]	; those of the last line that are in the block
firstCopied	equ	word ptr [bp-8]	; the line where the copy begins
copiedLength	equ	word ptr [bp-0ah]
noRoom		equ	word ptr [bp-0ch]
else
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
endif
foundBehind	equ	word ptr [bp-2]	; the cursor is before the found text
savedOptions	equ	word ptr [bp-6]

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
	extrn	EK_BACKSPACE_DELETE:far, EK_DELETE_CHARACTER:far, EK_END_CURSOR:far
	extrn	EK_MOVE_TO_BLOCK_BEG:far, EK_MOVE_TO_BLOCK_END:far, EK_MOVE_TO_TEMP_POS:far
ifdef	TC101
	extrn	EK_DELETE_LINE:far, EK_DELETE_TO_END_OF_LINE:far, EK_UPDATE_AFTER_MOVE:far
	extrn	MCMD_SET_BLOCK_BEG:far, MCMD_SET_BLOCK_END:far, MCMD_SET_TEMP_POS:far
else
	extrn	EK_UPDATE_AFTER_MOVE:far, EK_UPDATE_ON_DELETE:far, MCMD_SET_BLOCK_BEG:far
	extrn	MCMD_SET_BLOCK_END:far, MCMD_SET_TEMP_POS:far
endif
	public	MCMD_COPY_BLOCK, MCMD_DELETE_BLOCK, MCMD_MOVE_BLOCK, MCMD_REPLACE_FOUND

ifdef	TC101
; command: the lines in the block go one by one, and MCMD_RESTORE_LINE can bring back the one that is left
MCMD_DELETE_BLOCK	proc	far
	EDITPROC
	call	EK_BLOCK_VISIBLE
	je	@@leave
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_KEEP_LINE
	call	EK_LOAD_EDIT
	push	ds:win.options
	or	ds:win.options, NO_UNDO
	call	EK_MOVE_TO_BLOCK_END	; what is behind the block becomes a line
	call	EK_LOAD_EDIT
@@split:
	mov	byte ptr ds:key, 13
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	jae	@@isSplit
	call	EK_MOVE_TO_BLOCK_END	; no room: the block gets shorter
	call	EK_BACKSPACE_DELETE
	call	EK_LOAD_EDIT
	jmp	@@split
@@isSplit:
	mov	ax, ds:win.blockLine
	mov	cx, ds:win.endLine
	sub	cx, ax
	jbe	@@firstLine
	inc	ax
	mov	ds:win.line, ax
@@nextLine:
	push	cx
	call	EK_DELETE_LINE
	pop	cx
	loop	@@nextLine
@@firstLine:
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_DELETE_TO_END_OF_LINE
	call	EK_DELETE_CHARACTER
	call	EK_LOAD_EDIT
	or	ds:win.redraw, DRAW_ALL or JOIN_TEXTS
	pop	ds:win.options
	clc
@@leave:
	LEAVEPROC
MCMD_DELETE_BLOCK	endp

endif
; splits the line of the cursor. Carry: failed
BreakTemp	proc	near
	mov	ds:blockBreaks, 0
	cmp	ds:win.column, 1
	jbe	@@leave
	mov	byte ptr ds:key, SEPARATOR
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	jb	@@leave
	mov	byte ptr ds:key, 13
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	jb	@@leave
	mov	ds:blockBreaks, BREAK_TEMP
	call	MCMD_SET_TEMP_POS
	call	EK_LOAD_EDIT
	clc
@@leave:
	ret
BreakTemp	endp

; splits the lines where the block begins and ends. Carry: failed. When the block ends at the beginning of a line
; there is carry too, and nothing is wrong
BreakBlock	proc	near
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_LOAD_EDIT
	cmp	ds:win.column, 1
	jbe	@@endOfBlock
	mov	byte ptr ds:key, SEPARATOR
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	jb	@@checked
	mov	byte ptr ds:key, 13
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	jb	@@leave
	or	ds:blockBreaks, BREAK_BEGIN
	call	MCMD_SET_BLOCK_BEG
@@endOfBlock:
	call	EK_MOVE_TO_BLOCK_END
	call	EK_LOAD_EDIT
	cmp	ds:win.column, 1
	jbe	@@leave
	mov	byte ptr ds:key, SEPARATOR
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
@@checked:
	jb	@@leave
	mov	byte ptr ds:key, 13
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	jb	@@leave
	or	ds:blockBreaks, BREAK_END
	call	MCMD_SET_BLOCK_END
	call	EK_LOAD_EDIT
	clc
@@leave:
	ret
BreakBlock	endp

; joins the lines again. The cursor is at tempColumn then
JoinBreaks	proc	near
	test	ds:blockBreaks, BREAK_END
	je	@@begin
	call	EK_MOVE_TO_BLOCK_END
	call	EK_BACKSPACE_DELETE
	call	EK_BACKSPACE_DELETE
	call	EK_LOAD_EDIT
@@begin:
	test	ds:blockBreaks, BREAK_BEGIN
	je	@@temp
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_BACKSPACE_DELETE
	call	EK_BACKSPACE_DELETE
@@temp:
	call	EK_MOVE_TO_TEMP_POS
	call	EK_LOAD_EDIT
	test	ds:blockBreaks, BREAK_TEMP
	je	@@done
	call	EK_BACKSPACE_DELETE
	call	EK_BACKSPACE_DELETE
	call	EK_LOAD_EDIT
@@done:
ifndef	TC101
	mov	ds:blockBreaks, 0
endif
	ret
JoinBreaks	endp

ifndef	TC101
; command
MCMD_DELETE_BLOCK	proc	far
	EDITPROC
	call	EK_BLOCK_VISIBLE
	jne	@@visible
	jmp	@@leave
@@jumpRestore:
	jmp	@@restore
@@visible:
	push	ds:win.options
	and	ds:win.options, not REPLACE_BLOCK
	call	EK_NOTE_PLACE
	call	EK_NOTE_BLOCK
	call	MCMD_MARK_BUF_MODIFIED
	call	EK_LOAD_EDIT
	mov	ax, ds:win.blockLine
	cmp	ax, ds:win.endLine
	jne	@@lines
	call	EK_MOVE_TO_BLOCK_BEG	; in one line: character by character
	call	EK_LOAD_EDIT
	mov	cx, ds:win.endColumn
	sub	cx, ds:win.blockColumn
@@nextChar:
	push	cx
	call	EK_DELETE_CHARACTER
	pop	cx
	loop	@@nextChar
	jmp	@@jumpRestore
@@lines:
	mov	ds:blockBreaks, 0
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
	push	ds:win.blockLine
	push	ds:win.endLine
	push	ds:win.line
	call	EK_UPDATE_ON_DELETE
	call	EK_LOAD_EDIT
	pop	ds:win.line
	pop	ds:win.endLine
	pop	ds:win.blockLine
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_LOAD_EDIT
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
; takes the TEXTs out one by one
@@nextText:
	mov	ax, ds:win.endLine
	mov	bx, ds:current
	sub	ax, [bx].textLines
	jb	@@lastText
	cmp	ax, ds:win.blockLine
	jb	@@lastText
	mov	ds:win.endLine, ax
	call	EK_CUT_TEXT
	call	EK_LOAD_EDIT
	jmp	@@nextText
; a part of the last one is left when the block did not end with it
@@lastText:
	mov	ax, ds:firstLine
	mov	ds:win.line, ax
	mov	ds:win.column, 1
	call	EK_LOAD_SEGMENT
	mov	es:[nearLines], NO_NEAR_LINE
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_LOAD_EDIT
	test	ds:blockBreaks, BREAK_BEGIN
	je	@@draw
	call	EK_BACKSPACE_DELETE
	call	EK_BACKSPACE_DELETE
	call	EK_LOAD_EDIT
@@draw:
ifdef	BC30
	call	EK_NOTE_PLACE
endif
	or	ds:win.redraw, DRAW_ALL or JOIN_TEXTS
@@restore:
	pop	ds:win.options
@@leave:
	LEAVEPROC
MCMD_DELETE_BLOCK	endp
endif

EDIT2_TEXT	ends

; declared here, not at the end, for the order of the relocations: see EDIT.INC
	extrn	EK_DIVIDE_SEGMENT:far

EDIT2_TEXT	segment	byte public 'CODE'

; divides the blocks at the three places, the one that is first in the text first. Carry: no room
DivideTexts	proc	near
	call	EK_LOAD_EDIT
	mov	ax, ds:win.tempLine
	cmp	ax, ds:win.blockLine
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
	mov	ax, ds:win.blockLine
	call	EK_FIND_LINE_SEGMENT
	call	EK_LOAD_EDIT
	jb	@@jumpLeave
	mov	lowPart, bx
	jcxz	@@beginFound		; the block must begin with a TEXT
@@jumpLeave:
	jmp	@@jumpLeave2
@@beginFound:
	mov	ax, ds:win.endLine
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
	mov	ax, ds:win.tempLine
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
ifdef	TC101
	mov	ax, ss
else
	mov	ax, DGROUP
endif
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
	cmp	ax, ds:win.column
	adc	cx, 0
	cmp	ax, ds:win.blockColumn
	adc	cx, 0
	cmp	ax, ds:win.endColumn
	adc	cx, 0
ifdef	TC101
	pop	ax
	add	cx, ax
else
	mov	ax, cx
	mov	cx, -1
	sub	cx, ax
	pop	ax
	cmp	cx, ax
endif
	ret
RoomForLines	endp

; command: moves the block to the cursor. Carry: failed, or the cursor is in the block
MCMD_MOVE_BLOCK	proc	far
	EDITPROC	<size TEXT+0ch>
	call	EK_BLOCK_VISIBLE
	call	EK_LOAD_EDIT
	jne	@@visible
	jmp	@@leave
@@visible:
	call	RoomForLines
	jae	@@haveRoom
	mov	ax, TOO_MANY_LINES
	or	ds:failures, al
	mov	ds:result, ax
ifdef	TC101
	jmp	@@leave
else
@@jumpFailed:
	jmp	@@failedNow
endif
; where the window will be: lines above it that go away count
@@haveRoom:
	mov	ax, ds:win.topLine
	cmp	ax, ds:win.blockLine
	jbe	@@keepTop
	mov	bx, ds:win.endLine
	cmp	ax, bx
	ja	@@haveLast
	mov	bx, ax
@@haveLast:
	sub	bx, ds:win.blockLine
	sub	ax, bx
	jne	@@keepTop
	inc	ax
@@keepTop:
	push	ax
ifdef	TC101
	push	ds:win.options
	or	ds:win.options, NO_UNDO
	and	ds:win.options, not OVERWRITE_MODE
endif
	call	MCMD_SET_TEMP_POS
	call	EK_LOAD_EDIT
	mov	ax, ds:win.tempLine
	mov	bx, ds:win.tempColumn
	cmp	ax, ds:win.blockLine
	jb	@@outside
	jne	@@checkEnd
	cmp	bx, ds:win.blockColumn
	jb	@@outside
@@checkEnd:
	cmp	ax, ds:win.endLine
	ja	@@outside
ifdef	TC101
	jb	@@failed
	cmp	bx, ds:win.endColumn
	jbe	@@failed
else
	jb	@@jumpFailed
	cmp	bx, ds:win.endColumn
	jbe	@@jumpFailed
endif
@@outside:
ifdef	TC101
	or	ds:status, MODIFIED or MODIFIED_NOW
else
	call	MCMD_MARK_BUF_MODIFIED
	call	EK_NOTE_MOVE
	call	EK_LOAD_EDIT
	push	ds:win.options
	or	ds:win.options, NO_UNDO
	and	ds:win.options, not (OVERWRITE_MODE or REPLACE_BLOCK)
endif
	or	ds:win.redraw, DRAW_ALL or JOIN_TEXTS
	mov	ax, ds:win.tempLine
	call	EK_FIND_LINE_SEGMENT
	call	EK_LOAD_SEGMENT
	jb	@@number
	call	EK_SPREAD_NUMBERS
@@number:
	mov	ax, ds:win.blockLine
	mov	cx, ds:win.endLine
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
ifdef	TC101
	call	EK_LOAD_EDIT
@@failed:
	stc
	jmp	@@restoreTop
@@divide:
else
	call	EK_LOAD_EDIT
	jmp	@@failed
@@divide:
endif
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
	add	ax, ds:win.blockLine
	mov	ds:win.endLine, ax
	test	ds:blockBreaks, BREAK_BEGIN
	je	@@join
	call	EK_BACKSPACE_DELETE
	call	EK_BACKSPACE_DELETE
	call	EK_LOAD_EDIT
	and	ds:blockBreaks, low (not BREAK_BEGIN)
@@join:
	mov	ax, ds:win.blockLine
	mov	ds:win.tempLine, ax
	call	JoinBreaks
ifdef	TC101
	call	EK_CLEAR_UNDO
	call	EK_LOAD_EDIT
	clc
@@restoreTop:
	pop	ds:win.options
	pop	ds:win.topLine
	lahf				; the carry flag
	or	ds:win.redraw, DRAW_ALL or JOIN_TEXTS
	sahf
else
	pop	ds:win.options
	call	EK_NOTE_BLOCK
	call	EK_LOAD_EDIT
	or	ds:win.redraw, DRAW_ALL or JOIN_TEXTS
	clc
	jmp	@@restoreTop
@@failed:
	pop	ds:win.options
	or	ds:win.redraw, DRAW_ALL or JOIN_TEXTS
@@failedNow:
	stc
@@restoreTop:
	pop	ds:win.topLine
endif
@@leave:
	LEAVEPROC
MCMD_MOVE_BLOCK	endp

; command: copies the block to the cursor. The copy is made behind the end of the text and then moved
MCMD_COPY_BLOCK	proc	far
ifdef	TC101
	EDITPROC	0ch
else
	EDITPROC	18h
endif
	call	EK_BLOCK_VISIBLE
	jne	@@visible
	jmp	@@leave
@@visible:
	call	RoomForLines
	jb	@@tooMany
	mov	cx, ax
	mov	ax, ds:win.endLine
	sub	ax, ds:win.blockLine
	inc	ax
	je	@@tooMany
	add	ax, cx
ifdef	TC101
	jae	@@haveRoom
else
	jb	@@tooMany
	cmp	ax, -1
	jb	@@haveRoom
endif
@@tooMany:
	mov	ax, TOO_MANY_LINES
	or	ds:failures, al
	mov	ds:result, ax
	jmp	@@leave
@@haveRoom:
	inc	cx
	mov	firstCopied, cx
ifdef	TC101
	call	EK_FIND_CURSOR_LINE
else
	call	MCMD_MARK_BUF_MODIFIED
	call	EK_NOTE_BLOCK
	call	EK_FIND_CURSOR_LINE
endif
	call	EK_LOAD_SEGMENT
	mov	bx, ds:current
	call	EK_SPREAD_NUMBERS
ifdef	TC101
	call	EK_KEEP_LINE
endif
	call	EK_LOAD_EDIT
	push	ds:win.options
	or	ds:win.options, NO_UNDO
ifdef	TC101
	and	ds:win.options, not OVERWRITE_MODE
	mov	ax, ds:win.blockLine
	mov	copyLine, ax
	mov	ax, ds:win.blockColumn
	dec	ax
	mov	skipped, ax
	mov	ax, ds:win.endColumn
	dec	ax
	mov	lastLength, ax
else
	and	ds:win.options, not (OVERWRITE_MODE or REPLACE_BLOCK)
	mov	ax, ds:win.blockLine
	mov	oldBlockLine, ax
	mov	copyLine, ax
	mov	ax, ds:win.blockColumn
	mov	oldBlockColumn, ax
	dec	ax
	mov	skipped, ax
	mov	ax, ds:win.endColumn
	mov	oldEndColumn, ax
	dec	ax
	mov	lastLength, ax
	mov	ax, ds:win.endLine
	mov	oldEndLine, ax
	mov	ax, ds:win.column
	mov	oldColumn, ax
	mov	ax, ds:win.line
	mov	oldLine, ax
endif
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
	cmp	ax, ds:win.endLine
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
	mov	bx, ds:textsEnd
	mov	di, [bx-size TEXT].textEnd
	add	ax, di
	inc	ax
	and	al, low (not 1)
	cmp	ax, ds:textSize
	ja	@@newText
	mov	[bx-size TEXT].textEnd, ax
	inc	[bx-size TEXT].textLines
	push	ds
	push	es
	les	bx, ds:keptText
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
	cmp	ax, ds:win.endLine
	ja	@@copied
	jmp	@@nextLine
@@failed:
	inc	noRoom
@@copied:
	mov	cx, copyLine
	dec	cx
	sub	cx, ds:win.blockLine
	jb	@@good
; the copy is the block for MCMD_MOVE_BLOCK
	mov	ax, firstCopied
	mov	ds:win.blockLine, ax
	add	ax, cx
	mov	ds:win.endLine, ax
	mov	ds:win.blockColumn, 1
	mov	ax, copiedLength
	inc	ax
	mov	ds:win.endColumn, ax
	cmp	noRoom, 0
	jne	@@undo
	call	MCMD_MOVE_BLOCK
	call	EK_LOAD_EDIT
	jae	@@good
ifdef	TC101
; deletes the copy
else
; deletes the copy, and the block is where it was
endif
@@undo:
	call	MCMD_DELETE_BLOCK
ifdef	TC101
	call	EK_LOAD_EDIT
else
	call	EK_END_CURSOR
	call	EK_BACKSPACE_DELETE
	call	EK_LOAD_EDIT
	mov	ax, oldBlockLine
	mov	ds:win.blockLine, ax
	mov	ax, oldBlockColumn
	mov	ds:win.blockColumn, ax
	mov	ax, oldEndColumn
	mov	ds:win.endColumn, ax
	mov	ax, oldEndLine
	mov	ds:win.endLine, ax
	mov	ax, oldColumn
	mov	ds:win.column, ax
	mov	ax, oldLine
	mov	ds:win.line, ax
	pop	ds:win.options
	jmp	@@leave
endif
; deletes the line that is left at the end
@@good:
	push	ds:win.topLine
	call	MCMD_SET_TEMP_POS
	call	EK_END_CURSOR
	call	EK_BACKSPACE_DELETE
	call	EK_MOVE_TO_TEMP_POS
	call	EK_LOAD_EDIT
	pop	ds:win.topLine
	pop	ds:win.options
ifndef	TC101
	call	EK_NOTE_COPY
	call	EK_LOAD_EDIT
endif
@@leave:
	LEAVEPROC
MCMD_COPY_BLOCK	endp

; command: argument = a FIND, whose text replaces what MCMD_SEARCH has found. The block stays where it is
MCMD_REPLACE_FOUND	proc	far
	EDITPROC	6
ifndef	TC101
	call	EK_NOTE_BLOCK
	call	EK_LOAD_EDIT
endif
	mov	ax, ds:win.endColumn	; savedColumn and tempColumn keep the block, and the found text is the block
	mov	ds:win.savedColumn, ax
	mov	ax, ds:win.endLine
	mov	ds:win.savedLine, ax
	mov	ax, ds:win.blockColumn
	mov	bx, ds:win.blockLine
	xchg	ds:win.tempColumn, ax
	xchg	ds:win.tempLine, bx
	mov	cx, ds:win.line
	mov	foundBehind, 0
	mov	ds:win.endColumn, ax
	mov	ds:win.endLine, cx
	cmp	bx, cx
	mov	cx, ds:foundColumn
	jb	@@deleteFound
	ja	@@swap
	cmp	cx, ax
	jle	@@deleteFound
@@swap:
	inc	foundBehind
	xchg	ds:win.endLine, bx
	xchg	ds:win.endColumn, cx
@@deleteFound:
	mov	ds:win.blockLine, bx
	mov	ds:win.blockColumn, cx
	mov	ax, ds:win.options
	mov	savedOptions, ax
	and	ds:win.options, not HIDE_BLOCK
	call	MCMD_DELETE_BLOCK
	call	EK_LOAD_EDIT
	les	si, dword ptr ds:argument
	mov	cl, es:[si].findLength
	mov	ch, 0
	jcxz	@@inserted
	lea	si, [si].findText
@@nextChar:
	push	ds
	push	es
	pop	ds
	lodsb
	pop	ds
	mov	byte ptr ds:key, al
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
	mov	bx, ds:win.blockColumn
	mov	ax, ds:win.endColumn
	mov	cx, ds:win.endLine
	jmp	@@restore
@@forward:
	mov	bx, ds:win.endColumn
	mov	ax, ds:win.blockColumn
	mov	cx, ds:win.blockLine
@@restore:
	mov	ds:foundColumn, ax
	mov	ax, ds:win.tempColumn
	mov	ds:win.blockColumn, ax
	mov	ax, ds:win.tempLine
	mov	ds:win.blockLine, ax
	mov	ds:win.tempColumn, bx
	mov	ds:win.tempLine, cx
	mov	ax, ds:win.savedColumn
	mov	ds:win.endColumn, ax
	mov	ax, ds:win.savedLine
	mov	ds:win.endLine, ax
	mov	ax, savedOptions
	mov	ds:win.options, ax
	LEAVEPROC
MCMD_REPLACE_FOUND	endp

EDIT2_TEXT	ends

ifdef	TC101
	extrn	EK_ADD_LAST_SEGMENT:far, EK_BLOCK_VISIBLE:far, EK_CLEAR_UNDO:far, EK_COUNT_TEXT_LINES:far
	extrn	EK_FIND_A_LINE:far, EK_FIND_CURSOR_LINE:far, EK_FIND_LINE_SEGMENT:far
	extrn	EK_GOTO_FIRST_SEGMENT:far, EK_INSERT_BLANK:far, EK_KEEP_LINE:far, EK_KEEP_THE_BLOCK:far
	extrn	EK_LOAD_EDIT:far, EK_LOAD_SEGMENT:far, EK_PACK_SEGMENTS:far, EK_SPREAD_NUMBERS:far
else
	extrn	EK_ADD_LAST_SEGMENT:far, EK_BLOCK_VISIBLE:far, EK_COUNT_TEXT_LINES:far, EK_CUT_TEXT:far
	extrn	EK_FIND_A_LINE:far, EK_FIND_CURSOR_LINE:far, EK_FIND_LINE_SEGMENT:far
	extrn	EK_GOTO_FIRST_SEGMENT:far, EK_INSERT_BLANK:far, EK_KEEP_THE_BLOCK:far, EK_LOAD_EDIT:far
	extrn	EK_LOAD_SEGMENT:far, EK_NOTE_BLOCK:far, EK_NOTE_COPY:far, EK_NOTE_MOVE:far, EK_NOTE_PLACE:far
	extrn	EK_PACK_SEGMENTS:far, EK_SPREAD_NUMBERS:far, MCMD_MARK_BUF_MODIFIED:far
endif

	end
