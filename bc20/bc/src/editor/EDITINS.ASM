; /* target: ovr381 */
; /* place: EDIT1_TEXT ovr381:029D */
; /* opts: /ml /m3 */
; /* in 3.0: 66 at 02A5 */
; EDITINS.ASM: writes the character in key into the text at the cursor. 13 is the end of a line; with
; OVERWRITE_MODE it only goes to the next line, and so does 10. Else 10 does nothing.
;
; WriteChar and what it calls return with carry when there is no room. PutChar then makes room and tries again.

	locals
	include EDIT.INC

oldText		equ	dword ptr [bp-4]	; the word of the present block

; the rest is at the end: see EDIT.INC
	extrn	EK_MOVE_LAST_LINE:far

EDIT1_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT1_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
	extrn	EK_ADD_SEGMENT:far, EK_DIVIDE_SEGMENT:far, EK_FIND_CURSOR:far, EK_FIRST_CHAR:far
	extrn	EK_GET_COLUMN:far, EK_UPDATE_FOR_INSERT_CHAR:far, EK_UPDATE_FOR_SPLIT_LINE:far
	public	EK_INSERT_BLANK, EK_INSERT_LITERAL, EK_TYPE_CHAR, EK_USE_PREVIOUS_SEGMENT
	public	EK_WRITE_CHAR
ifdef	TC101
	extrn	EK_KEEP_LINE:far
endif

ifdef	TC101
; the text has changed
TextChanged	proc	near
	or	ds:win.redraw, DRAW_LINE
	or	ds:status, MODIFIED or MODIFIED_NOW
	ret
TextChanged	endp
else
; the text changes: a record for undo. Keeps the registers, but loads DS and ES
BeforeInsert	proc	near
	or	ds:win.redraw, DRAW_LINE
	call	MCMD_MARK_BUF_MODIFIED
	call	EK_LOAD_EDIT
	test	ds:win.options, NO_UNDO
	jne	@@leave
	call	EK_NOTE_INSERT
	call	EK_LOAD_SEGMENT
@@leave:
	ret
BeforeInsert	endp

; the same for a character that is written over another
BeforeReplace	proc	near
	or	ds:win.redraw, DRAW_LINE
	call	MCMD_MARK_BUF_MODIFIED
	call	EK_LOAD_SEGMENT
	test	ds:win.options, NO_UNDO
	jne	@@leave
	call	EK_NOTE_REPLACE
	call	EK_LOAD_SEGMENT
@@leave:
	ret
BeforeReplace	endp
endif

; a text without lines gets an empty one. Carry: it has lines, or there is no room
AddFirstLine	proc	near
@@next:
	mov	bx, offset texts
	cmp	bx, ds:textsEnd
	je	@@newText
	cmp	[bx].textLines, 0
	jne	@@notEmpty
	call	EK_GOTO_FIRST_SEGMENT	; an empty TEXT: take it out and look again
	call	EK_DELETE_CURRENT_SEGMENT
	call	EK_LOAD_EDIT
	jmp	@@next
@@newText:
	call	EK_ADD_SEGMENT
	jb	@@leave
	call	EK_CURRENT_SEGMENT
	call	EK_LOAD_SEGMENT
	jb	@@leave
	mov	bx, [bx].textEnd
	mov	es:[bx].lineLength, 0
	mov	es:[bx].lineNumber, 0
	lea	ax, [bx].lineText+1
	mov	bx, ds:current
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
	sub	ax, LINE_HEAD
	sub	ax, dx
	and	al, low (not 1)
	mov	bx, ds:current
	add	ax, [bx].textEnd
	cmp	ax, ds:textSize
	jbe	@@fits
	stc
	jmp	@@leave
@@fits:
ifndef	TC101
	call	BeforeInsert
endif
	call	EK_UPDATE_FOR_SPLIT_LINE
	call	EK_LOAD_SEGMENT
	call	EK_SPREAD_NUMBERS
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
	add	bx, LINE_HEAD+1
	add	bx, cx
	and	bl, low (not 1)
	add	di, LINE_HEAD+1
	add	di, dx
	and	di, not 1
	sub	dx, cx
; what is behind the line moves up, then the second half of the line
	mov	cx, ax
	sub	cx, di
	shr	cx, 1
	push	bx
	mov	bx, ds:current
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
	mov	[di].lineLength, dx
	pop	ax
	mov	[di].lineNumber, ax
	pop	ds
	mov	ds:win.column, 1
	or	ds:win.redraw, DRAW_FROM_ABOVE
	call	EK_CURSOR_DOWN
ifdef	TC101
	call	EK_CLEAR_UNDO
endif
	call	EK_LOAD_EDIT
	clc
@@leave:
	ret
SplitLine	endp

; inserts the character at ES:SI into the line at ES:DI, which has DX
InsertInLine	proc	near
	mov	ax, dx
ifdef	BC30
	cmp	ax, MAX_LINE
	jb	@@notTooLong
	mov	ax, LINE_TOO_LONG
	or	ds:failures, al
	mov	ds:result, ax
	jmp	@@noRoom
@@notTooLong:
endif
	add	ax, 10h
	cmp	ax, ds:textSize
	jae	@@noRoom
	test	dl, 1			; with an odd length there is a byte free behind the line
	je	@@insert
	mov	bx, ds:current
	mov	ax, [bx].textEnd
	cmp	ax, ds:textSize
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
	add	ax, LINE_HEAD
	push	ds
	push	es
	pop	ds
	mov	di, cx
	sub	cx, ax
	jae	@@haveCount
@@move:
	sub	cx, cx
@@haveCount:
	shr	cx, 1
	lea	si, [di-2]
	std
	rep movsw
	cld
	pop	ds
	pop	di
	pop	si
@@insert:
ifndef	TC101
	call	BeforeInsert
endif
; backwards by words, and the odd byte
	mov	al, byte ptr ds:key
	push	di
	push	ds
	push	es
	pop	ds
	mov	cx, [di].lineLength
	inc	[di].lineLength
	sub	cx, si
	add	cx, di
	add	cx, LINE_HEAD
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
	call	EK_UPDATE_FOR_INSERT_CHAR
	inc	si
	mov	bx, si
	call	EK_GET_COLUMN
	call	EK_LOAD_EDIT
ifdef	BC30
	LIMIT_COLUMN
endif
	mov	ds:win.column, ax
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
	sub	cx, LINE_HEAD
	test	ds:win.options, OVERWRITE_MODE
	je	@@insert
; over the old character
	mov	al, byte ptr ds:key
	cmp	al, 13
	je	@@nextLine
	cmp	al, 10
	je	@@nextLine
	cmp	cx, dx
	jae	@@insert
ifdef	TC101
	mov	byte ptr es:[si], al
	call	TextChanged
else
	call	BeforeReplace
	mov	byte ptr es:[si], al
endif
	inc	si
	mov	bx, si
	call	EK_GET_COLUMN
	call	EK_LOAD_EDIT
ifdef	BC30
	LIMIT_COLUMN
endif
	mov	ds:win.column, ax
	clc
	jmp	@@leave
@@emptyLine:
	lea	ax, [si].lineText
	inc	ax
	and	al, low (not 1)
	cmp	ax, ds:textSize
	ja	@@noRoom
	sub	dx, dx
	mov	es:[di].lineLength, dx
	mov	ds:win.column, 1
	or	ds:win.redraw, DRAW_FROM_ABOVE
	mov	bx, ds:current
	mov	[bx].textEnd, ax
	inc	[bx].textLines
	mov	dx, es:[di].lineLength
	sub	cx, cx
@@insert:
	cmp	byte ptr ds:key, 10
	je	@@leave
ifdef	TC101
	call	TextChanged
endif
	cmp	byte ptr ds:key, 13
	je	@@split
	call	InsertInLine
	jmp	@@leave
@@split:
	call	SplitLine
	jmp	@@leave
@@noRoom:
	stc
	jmp	@@leave
; over the end of the line: to the beginning of the next one
@@nextLine:
	call	EK_CHECK_LAST_LINE
	jb	@@lastLine
	call	EK_CURSOR_DOWN
	call	EK_LEFT_OF_LINE
	call	EK_LOAD_EDIT
	test	ds:win.options, AUTO_INDENT
	je	@@leave
	call	EK_FIRST_CHAR
	call	EK_LOAD_EDIT
	jmp	@@leave
@@lastLine:
	call	EK_RIGHT_OF_LINE
	call	EK_LOAD_EDIT
	push	ds:win.options
	and	ds:win.options, not OVERWRITE_MODE
	call	EK_TYPE_CHAR
	call	EK_LOAD_EDIT
	pop	ds:win.options
@@leave:
	ret
WriteChar	endp

ifdef	TC101
; WriteChar at the cursor. When it is behind the end of its line, blanks fill the gap
else
; WriteChar at the cursor. When it is behind the end of its line, blanks fill the gap: with undo one by one, else
; all at once
endif
; where its jump to the end stands: 2.0 has it further down
ifdef	TC101
LATE_LEAVE	equ	0
elseifdef	BC30
LATE_LEAVE	equ	0
else
LATE_LEAVE	equ	1
endif
InsertHere	proc	near
	call	EK_FIND_CURSOR
	call	EK_LOAD_SEGMENT
	jb	@@jumpLeave
	cmp	byte ptr ds:key, 13
	je	@@write
	mov	cx, ax
	mov	ax, bx
	sub	ax, di
	sub	ax, LINE_HEAD
	sub	ax, es:[di].lineLength
	je	@@atEnd
ifdef	TC101
	test	cx, cx
	je	@@write
	cmp	byte ptr ds:key, 9
else
	jcxz	@@write
	cmp	byte ptr ds:key, 9
endif
	je	@@write
ifndef	TC101
	test	ds:win.options, NO_UNDO
	jne	@@write
	call	EK_NOTE_PLACE
	call	EK_LOAD_SEGMENT
	sub	ds:win.column, cx
endif
	mov	al, byte ptr ds:key
	push	ax
	push	ds:win.options
	and	ds:win.options, not OVERWRITE_MODE
	mov	byte ptr ds:key, ' '
@@nextBlank:
	push	cx
	call	WriteChar
	call	EK_FIND_CURSOR
	call	EK_LOAD_SEGMENT
	pop	cx
	loop	@@nextBlank
	pop	ds:win.options
	pop	ax
	mov	byte ptr ds:key, al
@@write:
	call	WriteChar
ife	LATE_LEAVE
@@jumpLeave:
	jmp	@@leave
else
	jmp	@@jumpLeave
endif
@@atEnd:
	inc	cx
	mov	ax, cx
	add	ax, es:[di].lineLength
	jb	@@jumpLeave
ifdef	BC30
	cmp	ax, MAX_LINE
	jbe	@@notTooLong
	mov	ax, LINE_TOO_LONG
	or	ds:failures, al
	mov	ds:result, ax
	jmp	@@tooLong
@@notTooLong:
endif
	add	ax, 10h
	jb	@@jumpLeave
	cmp	ax, ds:textSize
	jb	@@room
ifdef	BC30
@@tooLong:
endif
	stc
ife	LATE_LEAVE
	jmp	@@jumpLeave
else
@@jumpLeave:
	jmp	@@leave
endif
@@room:
	mov	si, ds:current
	mov	ax, ds:textSize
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
	mov	ax, ds:textSize
	sub	ax, di
	sub	ax, LINE_HEAD
	sub	ax, es:[di].lineLength
	cmp	ax, cx
	jae	@@nextText
	call	EK_DIVIDE_SEGMENT
	call	EK_LOAD_EDIT
ifdef	TC101
	jb	@@jumpFailed
else
	jae	@@nextText
@@jumpFailed:
ifdef	BC30
	jmp	@@leave
else
	jmp	@@jumpLeave
endif
endif
@@nextText:
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	mov	ax, es:[bx].lineLength
	add	ax, bx
	add	ax, LINE_HEAD+1
	mov	bx, ds:current
	cmp	ax, [bx].textEnd
	jae	@@again
	inc	ds:win.line
	call	EK_SPLIT_SEGMENT
	call	EK_LOAD_EDIT
	dec	ds:win.line
	jae	@@splitText
	call	EK_ADD_SEGMENT
	call	EK_LOAD_EDIT
if	LATE_LEAVE
	jb	@@jumpLeave
else
	jb	@@jumpFailed
endif
	inc	ds:win.line
	call	EK_SPLIT_SEGMENT
	call	EK_LOAD_EDIT
	dec	ds:win.line
ifdef	TC101
	jae	@@again
@@jumpFailed:
	jmp	@@leave
else
	jae	@@again
	jmp	@@jumpFailed
endif
@@splitText:
ifdef	BC30
	call	EK_ADD_SEGMENT
	jb	@@jumpFailed
	call	EK_SPLIT_SEGMENT
else
	call	EK_DIVIDE_SEGMENT
	call	EK_LOAD_EDIT
endif
	jb	@@jumpFailed
@@again:
	call	EK_FIND_CURSOR
	call	EK_LOAD_SEGMENT
	mov	cx, ax
	inc	cx
; CX = the blanks and the character
@@fill:
	mov	bx, es:[di].lineLength
	lea	ax, [bx+di].lineText+1
	and	al, low (not 1)
	add	bx, cx
	lea	bx, [bx+di].lineText+1
	and	bl, low (not 1)
	sub	bx, ax
	push	di
	push	cx
	mov	di, ds:current
	mov	si, [di].textEnd
	mov	cx, si
	sub	cx, ax
	shr	cx, 1
	add	[di].textEnd, bx
	dec	si
	dec	si
	lea	di, [bx+si]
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
ifdef	TC101
	mov	si, di
	lea	di, [bx+di].lineText
	mov	al, ' '
	dec	cx
	rep stosb
	mov	al, byte ptr ds:key
	mov	di, si
	lea	bx, [di+LINE_HEAD-1]
	add	bx, es:[di].lineLength
	mov	si, bx
	mov	byte ptr es:[si], al
	call	TextChanged
else
	lea	si, [bx+di].lineText
	mov	al, ' '
	dec	cx
	mov	ah, byte ptr ds:key
	jcxz	@@last
	mov	byte ptr ds:key, al
	call	EK_NOTE_PLACE		; the place before the blanks
	call	EK_LOAD_SEGMENT
@@count:
	call	BeforeInsert		; one record for each
	xchg	si, di
	stosb
	xchg	si, di
	loop	@@count
	mov	byte ptr ds:key, ah
@@last:
	mov	al, ah
	mov	byte ptr es:[si], al
	call	BeforeInsert
endif
	call	EK_UPDATE_FOR_INSERT_CHAR
	inc	si
	mov	bx, si
	call	EK_GET_COLUMN
	call	EK_LOAD_EDIT
ifdef	BC30
	LIMIT_COLUMN
endif
	mov	ds:win.column, ax
	clc
@@leave:
	ret
InsertHere	endp

; makes room by moving the first line of the present block to the end of the one before. Carry: it cannot be done
EK_USE_PREVIOUS_SEGMENT	proc	far
	EDITPROC	4
	mov	bx, ds:current
	cmp	bx, offset texts
	jbe	@@failed
	call	EK_KEEP_CURRENT_SEGMENT
	jb	@@failed
	mov	bx, ds:current
	les	bx, [bx-size TEXT].textBlock
	mov	word ptr oldText, bx
	mov	word ptr oldText+2, es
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
	JUMP_PRESENT	<word ptr es:[bx]>, @@loaded
	jmp	EK_ERROR
@@loaded:
	mov	bx, ds:current
	mov	ax, ds:textSize
	sub	ax, [bx-size TEXT].textEnd
	jbe	@@failed
	les	si, ds:keptText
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
	call	EK_SPREAD_NUMBERS
	les	bx, oldText
	mov	es, es:[bx]
	mov	bx, ds:current
	sub	bx, size TEXT
	call	EK_SPREAD_NUMBERS
	add	bx, size TEXT
	inc	[bx-size TEXT].textLines
	dec	[bx].textLines
	mov	di, [bx-size TEXT].textEnd
	add	[bx-size TEXT].textEnd, cx
	sub	[bx].textEnd, cx
	mov	bx, [bx].textEnd
	push	ds
	lds	si, ds:keptText
	mov	ds, [si]
	mov	si, size NEAR_LINE
	cld
	shr	cx, 1
	rep movsw
	push	ds
	pop	es
	mov	di, size NEAR_LINE
	mov	ds:[nearLines], NO_NEAR_LINE
	mov	cx, bx
	sub	cx, di
	shr	cx, 1
	rep movsw
	pop	ds
	inc	ds:firstLine
	clc
@@leave:
	LEAVEPROC
EK_USE_PREVIOUS_SEGMENT	endp

ifndef	TC101
; with REPLACE_BLOCK: deletes the block that the character replaces
ReplaceBlock	proc	near
	test	ds:win.options, REPLACE_BLOCK
	je	@@leave
ifdef	BC30
	test	ds:win.options, EXTENDING
	jne	@@leave
endif
	call	EK_BLOCK_VISIBLE
	call	EK_LOAD_EDIT
	je	@@leave
ifdef	BC30
	test	ds:win.options, OVERWRITE_BLOCK
	jne	@@replace
	call	MCMD_HIDE_BLOCK
	call	MCMD_SET_BLOCK_BEG
	call	MCMD_SET_BLOCK_END
	call	EK_LOAD_EDIT
	jmp	@@leave
@@replace:
endif
	push	ds:win.options
	and	ds:win.options, not REPLACE_BLOCK
	mov	al, byte ptr ds:key
	push	ax
	call	MCMD_DELETE_BLOCK
	call	EK_LOAD_EDIT
	pop	ax
	mov	byte ptr ds:key, al
	pop	ds:win.options
@@leave:
	ret
ReplaceBlock	endp
endif

; writes the character at the cursor, and makes room when there is none. Carry: failed, result has the reason
PutChar	proc	near
	test	ds:win.options, OVERWRITE_MODE
	jne	@@begin
	cmp	byte ptr ds:key, 13
	jne	@@checkLength
	call	EK_COUNT_TEXT_LINES
	call	EK_LOAD_EDIT
ifdef	TC101
	inc	ax			; not more than 65534 lines
	jne	@@begin
else
	cmp	ax, -1			; not more than 65534 lines
	jb	@@nextLine
endif
	mov	ax, TOO_MANY_LINES
	or	ds:failures, al
	mov	ds:result, ax
	stc
	jmp	@@leave
@@checkLength:
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	jb	@@begin
ifdef	BC30
	cmp	ds:win.column, MAX_LINE
	jge	@@tooLong
	cmp	es:[bx].lineLength, MAX_LINE
	jl	@@begin
@@tooLong:
else
	cmp	es:[bx].lineLength, MAX_LINE
	jle	@@begin
endif
	mov	ax, LINE_TOO_LONG
	or	ds:failures, al
	mov	ds:result, ax
	stc
	jmp	@@leave
ifndef	TC101
@@nextLine:
	inc	ax
endif
; twice: as the text is, then with all blocks filled up
@@begin:
	mov	cx, 2
	push	cx
	jmp	@@inner
@@againOuter:
	push	cx
	call	EK_PACK_SEGMENTS
@@inner:
	mov	cx, 4
@@again:
	push	cx
	call	InsertHere
	jae	@@done
	call	EK_USE_PREVIOUS_SEGMENT
	jb	@@split
	call	InsertHere
	jae	@@done
	jmp	@@newText
@@split:
	call	EK_MOVE_LAST_LINE
	jae	@@retry
	call	AddFirstLine
	jae	@@retry
@@newText:
	call	EK_ADD_SEGMENT
	jb	@@noRoom
	call	EK_MOVE_LAST_LINE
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
	call	EK_LOAD_EDIT
@@leave:
	ret
PutChar	endp

; the character is written at the cursor, with nothing else. Carry: failed
EK_WRITE_CHAR	proc	far
	EDITPROC
	push	si
	push	di
ifndef	TC101
	call	ReplaceBlock
endif
	call	EK_CHECK_PLACE
	call	EK_LOAD_EDIT
ifdef	TC101
	test	ds:win.options, NO_UNDO
	jne	@@keptLine
	call	EK_FIND_CURSOR
	call	EK_LOAD_SEGMENT
	jb	@@keptLine
	cmp	di, bx
	je	@@forget
	mov	ax, es:[di].lineLength
	test	ax, ax
	jne	@@keep
@@forget:
	call	EK_CLEAR_UNDO		; the line is empty
@@keep:
	call	EK_KEEP_LINE
@@keptLine:
endif
	call	PutChar
	pop	di
	pop	si
	LEAVEPROC
EK_WRITE_CHAR	endp

; the same as the engine needs it: always inserted, without looking at the block or the width of a tab
EK_INSERT_LITERAL	proc	far
	EDITPROC
ifndef	TC101
	call	ReplaceBlock
endif
	push	ds:win.options
ifdef	TC101
	and	ds:win.options, not OVERWRITE_MODE
else
	and	ds:win.options, not (OVERWRITE_MODE or OPTIMAL_FILL)
endif
	or	ds:win.options, TAB_MODE or KEEP_PLACES
	call	EK_WRITE_CHAR
	call	EK_LOAD_EDIT
	pop	ds:win.options
	LEAVEPROC
EK_INSERT_LITERAL	endp

; the character as the user types it: after the end of a line the new one can begin with the blanks of the one
; before. Carry: failed
EK_TYPE_CHAR	proc	far
	EDITPROC
	push	si
	push	di
ifndef	TC101
	call	ReplaceBlock
endif
	push	ds:win.options
	call	EK_CHECK_PLACE
	call	EK_LOAD_EDIT
ifdef	TC101
	test	ds:win.options, NO_UNDO
	jne	@@keptLine
	call	EK_FIND_CURSOR
	call	EK_LOAD_SEGMENT
	jb	@@forget
	cmp	di, bx
	je	@@forget
	mov	ax, es:[di].lineLength
	test	ax, ax
	jne	@@keep
@@forget:
	call	EK_CLEAR_UNDO		; the line is empty
@@keep:
	call	EK_KEEP_LINE
	call	EK_LOAD_EDIT
@@keptLine:
endif
	cmp	byte ptr ds:key, 13
	jne	@@noIndent
	test	ds:win.options, AUTO_INDENT
	je	@@noIndent
	test	ds:win.options, OVERWRITE_MODE
	jne	@@noIndent
	push	ds:win.column
	call	EK_FIRST_CHAR
	call	EK_LOAD_EDIT
	pop	ax
	jcxz	@@newLine
	cmp	ax, ds:win.column
	jg	@@newLine
; only blanks before the cursor: the new line goes above them
	push	ds:win.column
	mov	ds:win.column, 1
	call	PutChar
	pop	ds:win.column
@@jumpLeave:
	jmp	@@leave
@@noIndent:
	call	PutChar
	jmp	@@jumpLeave
@@newLine:
	mov	ds:win.column, ax
	call	PutChar
	jb	@@jumpLeave
; the blanks of the nearest line above that has something else
	push	ds:win.line
@@previous:
	dec	ds:win.line
	je	@@found
	call	EK_FIRST_CHAR
	call	EK_LOAD_EDIT
	jcxz	@@previous
@@found:
	pop	ds:win.line
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	cmp	es:[bx].lineLength, 0
	je	@@good
	mov	cx, ds:win.column
	mov	ds:win.column, 1
	dec	cx
	je	@@good
	and	ds:win.options, not OVERWRITE_MODE
	push	cx
	mov	byte ptr ds:key, 'x'	; holds the line while the blanks are inserted: blanks at the end would be taken away
	call	PutChar
	mov	ds:win.column, 1
	pop	cx
	test	ds:win.options, TAB_MODE
	je	@@nextBlank
@@nextTab:
	sub	cx, ds:win.tabSize
	jb	@@restTab
	push	cx
	mov	byte ptr ds:key, 9
	call	PutChar
	pop	cx
	jb	@@leave
	jmp	@@nextTab
@@restTab:
	add	cx, ds:win.tabSize
	je	@@deleteMark
@@nextBlank:
	push	cx
	mov	byte ptr ds:key, ' '
	call	PutChar
	pop	cx
	jb	@@leave
	loop	@@nextBlank
@@deleteMark:
	call	EK_DELETE_CHARACTER
	call	EK_LOAD_EDIT
@@good:
	clc
@@leave:
	pop	ds:win.options
	pop	di
	pop	si
	LEAVEPROC
EK_TYPE_CHAR	endp

; EK_WRITE_CHAR that always inserts, but without the rest: used for the blanks of a tab
EK_INSERT_BLANK	proc	far
	EDITPROC
ifndef	TC101
	call	ReplaceBlock
endif
	push	ds:win.options
	and	ds:win.options, not OVERWRITE_MODE
	call	EK_WRITE_CHAR
	call	EK_LOAD_EDIT
	pop	ds:win.options
	LEAVEPROC
EK_INSERT_BLANK	endp

EDIT1_TEXT	ends

ifdef	TC101
	extrn	EK_CHECK_LAST_LINE:far, EK_CHECK_PLACE:far, EK_CLEAR_UNDO:far, EK_COUNT_TEXT_LINES:far
else
	extrn	EK_BLOCK_VISIBLE:far, EK_CHECK_LAST_LINE:far, EK_CHECK_PLACE:far, EK_COUNT_TEXT_LINES:far
endif
	extrn	EK_CURRENT_SEGMENT:far, EK_CURSOR_DOWN:far, EK_DELETE_CHARACTER:far
	extrn	EK_DELETE_CURRENT_SEGMENT:far, EK_ERROR:far, EK_FIND_CURSOR_LINE:far
	extrn	EK_GOTO_FIRST_SEGMENT:far, EK_KEEP_CURRENT_SEGMENT:far, EK_LEFT_OF_LINE:far, EK_LOAD_EDIT:far
ifdef	TC101
	extrn	EK_LOAD_SEGMENT:far, EK_PACK_SEGMENTS:far, EK_RIGHT_OF_LINE:far, EK_SPLIT_SEGMENT:far
	extrn	EK_SPREAD_NUMBERS:far, HEAP_MODE_SET_BIT13:far
else
	extrn	EK_LOAD_SEGMENT:far, EK_NOTE_INSERT:far, EK_NOTE_PLACE:far, EK_NOTE_REPLACE:far
	extrn	EK_PACK_SEGMENTS:far, EK_RIGHT_OF_LINE:far, EK_SPLIT_SEGMENT:far, EK_SPREAD_NUMBERS:far
	extrn	HEAP_MODE_SET_BIT13:far, MCMD_DELETE_BLOCK:far, MCMD_MARK_BUF_MODIFIED:far
endif
ifdef	BC30
	extrn	MCMD_HIDE_BLOCK:far, MCMD_SET_BLOCK_BEG:far, MCMD_SET_BLOCK_END:far
endif

	end
