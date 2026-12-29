; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:0777 */
; /* opts: /ml /m3 */
; EDITDEL.ASM: deletes characters and lines

	locals
	include EDIT.INC

	extrn	EK_ADD_SEGMENT:far, EK_BLOCK_VISIBLE:far, EK_CHECK_LAST_LINE:far
	extrn	EK_FIND_CURSOR:far, EK_FIND_CURSOR_LINE:far, EK_FIRST_CHAR:far
	extrn	EK_GET_COLUMN:far, EK_INSERT_BLANK:far, EK_LOAD_EDIT:far, EK_LOAD_SEGMENT:far
	extrn	EK_MOVE_LAST_LINE:far, EK_NOTE_BACKSPACE:far, EK_NOTE_DELETE:far
	extrn	EK_NOTE_PLACE:far, EK_PACK_SEGMENTS:far, EK_SPREAD_NUMBERS:far
	extrn	EK_TAKE_LINE_UP:far, EK_TYPE_CHAR:far, EK_UPDATE_FOR_DELETE_CHAR:far
	extrn	EK_UPDATE_LINES_JOIN:far, EK_WIDTH_OF_LINE:far, MCMD_MARK_BUF_MODIFIED:far

newColumn	equ	word ptr [bp-2]

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
	extrn	EK_CHECK_WHITESPACE:far, EK_CURSOR_SWITCHED_LEFT:far, EK_CURSOR_UP:far
	extrn	EK_FIX_SCREEN_POS:far, EK_IS_WORD_CHARACTER:far, EK_RIGHT_OF_LINE:far
	extrn	MCMD_DELETE_BLOCK:far, MCMD_HIDE_BLOCK:far, MCMD_SET_BLOCK_BEG:far
	extrn	MCMD_SET_BLOCK_END:far
	public	EK_BACKSPACE_DELETE, EK_DELETE_CHARACTER, EK_DELETE_LINE
	public	EK_DELETE_TO_END_OF_LINE, EK_OPTIMAL_FILL, EK_TRIM_END_OF_LINE
	public	MCMD_BACKSPACE_DELETE, MCMD_DELETE_CHARACTER, MCMD_DELETE_LINE
	public	MCMD_DELETE_TO_END_OF_LINE, MCMD_DELETE_WORD

; carry: REPLACE_BLOCK is set and there is a block to see
IsSelection	proc	near
	test	ds:win.options, REPLACE_BLOCK
	je	@@no
	call	EK_BLOCK_VISIBLE
	call	EK_LOAD_EDIT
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
	call	MCMD_HIDE_BLOCK
	call	MCMD_SET_BLOCK_BEG
	call	MCMD_SET_BLOCK_END
	call	EK_LOAD_EDIT
@@leave:
	ret
HideSelection	endp

; deletes it. Carry: there was one
DeleteSelection	proc	near
	call	IsSelection
	jae	@@leave
	push	ds:win.options
	and	ds:win.options, not REPLACE_BLOCK
	call	MCMD_DELETE_BLOCK
	call	EK_LOAD_EDIT
	pop	ds:win.options
	stc
	jmp	@@leave
@@notUsed:
	clc				; not reached
@@leave:
	ret
DeleteSelection	endp

; deletes the end of the line before
JoinToPrevious	proc	near
	cmp	ds:win.line, 1
	ja	@@go
	clc				; nothing is before the first line
	jmp	@@leave
@@go:
	call	EK_CURSOR_UP
	call	EK_RIGHT_OF_LINE
	call	EK_DELETE_CHARACTER
	call	EK_LOAD_EDIT
@@leave:
	ret
JoinToPrevious	endp

; command: deletes the character before the cursor. With AUTO_OUTDENT, when only blanks are before the cursor, it
; goes back to where a line above begins
MCMD_BACKSPACE_DELETE	proc	far
	EDITPROC	2
	call	DeleteSelection
	jb	@@jumpLeave
	cmp	ds:win.column, 1
	jbe	@@firstColumn
	test	ds:win.options, AUTO_OUTDENT
	je	@@jumpOne
	push	ds:win.column
	call	EK_FIRST_CHAR
	call	EK_LOAD_EDIT
	pop	ds:win.column
	jb	@@jumpOne
	jcxz	@@emptyLine
	inc	dx
	cmp	dx, ds:win.column
	je	@@outdent		; the cursor is on the first character
@@jumpOne:
	jmp	@@one
@@firstColumn:
	call	JoinToPrevious
@@jumpLeave:
	jmp	@@leave
@@emptyLine:
	mov	dx, ds:win.column
@@outdent:
	mov	newColumn, dx
	push	ds:win.line
; the nearest line above that begins further to the left
@@previous:
	sub	ds:win.line, 1
	jbe	@@noneFound
	call	EK_FIRST_CHAR
	call	EK_LOAD_EDIT
	jb	@@previous
	jcxz	@@previous
	inc	dx
	cmp	dx, newColumn
	jae	@@previous
	pop	ds:win.line
	mov	ax, newColumn
	mov	ds:win.column, ax
	mov	newColumn, dx
@@next:
	mov	ax, ds:win.column
	cmp	ax, newColumn
	je	@@good
	jb	@@insert
	call	EK_BACKSPACE_DELETE
	call	EK_LOAD_EDIT
	jmp	@@next
@@insert:
	mov	ax, ds:win.column
	cmp	ax, newColumn
	jae	@@good
	mov	byte ptr ds:key, ' '	; a tab was wider than that
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	jae	@@insert
	jmp	@@leave
@@noneFound:
	mov	ax, newColumn
	mov	ds:win.column, ax
	pop	ds:win.line
@@one:
	call	EK_BACKSPACE_DELETE
	jmp	@@leave
@@good:
	clc
@@leave:
	LEAVEPROC
MCMD_BACKSPACE_DELETE	endp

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
	mov	bx, ds:current
	mov	[bx].textEnd, di
	dec	[bx].textLines
	or	ds:win.redraw, DRAW_BELOW or JOIN_TEXTS
	clc
	ret
CloseGap	endp

; the text changes: a record for undo. Keeps the registers, but loads DS and ES
BeforeDelete	proc	near
	call	MCMD_MARK_BUF_MODIFIED
	call	EK_LOAD_SEGMENT
	test	ds:win.options, NO_UNDO
	jne	@@leave
	call	EK_NOTE_DELETE
	call	EK_LOAD_SEGMENT
@@leave:
	ret
BeforeDelete	endp

; deletes the character at the cursor, or the end of the line. Carry: nothing is there, or the lines cannot be
; joined
DeleteHere	proc	near
@@next:
	call	EK_FIND_CURSOR
	test	di, di
	je	@@jumpNothing
	cmp	di, bx
	jne	@@haveLine
@@jumpNothing:
	jmp	@@nothing
@@haveLine:
	push	ax
	call	EK_FIND_CURSOR
	call	EK_LOAD_SEGMENT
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
	mov	byte ptr ds:key, 'x'
	call	EK_INSERT_BLANK
	call	EK_BACKSPACE_DELETE
	jmp	@@again
@@insideTab:
	test	ds:win.options, CURSOR_IN_TABS
	je	@@found
; a tab becomes blanks. When the character is the last column of a tab it goes as a whole
	cmp	byte ptr es:[bx+1], 9
	je	@@found
	dec	ds:win.column
	mov	byte ptr ds:key, ' '
	call	EK_INSERT_BLANK
@@again:
	call	EK_FIND_CURSOR
	call	EK_LOAD_SEGMENT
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
	call	EK_UPDATE_FOR_DELETE_CHAR
	call	EK_LOAD_SEGMENT
	sub	cx, dx
	dec	cx
	mov	bx, ds:current
	call	EK_SPREAD_NUMBERS
	mov	bx, [bx].textEnd
	mov	dx, ds
	mov	ax, es
	mov	ds, ax
	dec	[di].lineLength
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
	mov	bx, ds:current
	mov	[bx].textEnd, di
@@sameSize:
	mov	ds, dx
	or	ds:win.redraw, DRAW_LINE or JOIN_TEXTS
	call	EK_FIX_SCREEN_POS
	clc
	jmp	@@leave
; the next line, at ES:BX, comes behind this one
@@endOfLine:
	inc	bx
	and	bl, low (not 1)
	push	si
	mov	si, ds:current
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
	call	EK_UPDATE_LINES_JOIN
	call	EK_LOAD_SEGMENT
	push	bx
	push	dx
	mov	bx, ds:current
	call	EK_SPREAD_NUMBERS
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
	mov	si, ds:current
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
	call	EK_TAKE_LINE_UP
	jae	@@jumpAgain
	jcxz	@@nothing
	call	EK_MOVE_LAST_LINE
	jae	@@jumpAgain
	call	EK_PACK_SEGMENTS
	test	ax, ax
	jne	@@jumpAgain
	call	EK_FIND_CURSOR_LINE
	call	EK_ADD_SEGMENT
	jb	@@nothing
	call	EK_MOVE_LAST_LINE
	call	EK_FIND_CURSOR_LINE
	call	EK_TAKE_LINE_UP
	jb	@@tooLong
@@jumpAgain:
	jmp	@@next
@@tooLong:
	call	EK_LOAD_EDIT
	mov	ax, LINE_TOO_LONG
	or	ds:failures, al
	mov	ds:result, ax
@@nothing:
	stc
@@leave:
	ret
DeleteHere	endp

; command: deletes the character at the cursor
MCMD_DELETE_CHARACTER	proc	far
	EDITPROC
	call	DeleteSelection
	jb	@@leave
	call	DeleteHere
@@leave:
	LEAVEPROC
MCMD_DELETE_CHARACTER	endp

EK_DELETE_CHARACTER	proc	far
	EDITPROC
	call	DeleteHere
	LEAVEPROC
EK_DELETE_CHARACTER	endp

; deletes the character before the cursor, and writes that for undo
EK_BACKSPACE_DELETE	proc	far
	EDITPROC
	cmp	ds:win.column, 1
	jbe	@@firstColumn
	call	EK_CURSOR_SWITCHED_LEFT
	call	EK_WIDTH_OF_LINE
	call	EK_LOAD_EDIT
	inc	ax
	cmp	ds:win.column, ax
	jae	@@behind		; behind the end of the line: only the cursor moves
	call	EK_DELETE_CHARACTER
	call	EK_NOTE_BACKSPACE
	jmp	@@leave
@@firstColumn:
	call	JoinToPrevious
	call	EK_NOTE_BACKSPACE
	jmp	@@leave
@@behind:
	clc
@@leave:
	LEAVEPROC
EK_BACKSPACE_DELETE	endp

; deletes from the cursor to the end of the line
DeleteRest	proc	near
	call	EK_FIND_CURSOR
	call	EK_LOAD_SEGMENT
	test	di, di
	je	@@leave
	sub	ds:win.column, ax		; to the beginning of the tab, or the end of the line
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
	call	EK_DELETE_CHARACTER
	pop	cx
	loop	@@next
@@leave:
	ret
DeleteRest	endp

; command: the same
MCMD_DELETE_TO_END_OF_LINE	proc	far
	EDITPROC
	call	HideSelection
	call	DeleteRest
	LEAVEPROC
MCMD_DELETE_TO_END_OF_LINE	endp

EK_DELETE_TO_END_OF_LINE	proc	far
	EDITPROC
	call	DeleteRest
	LEAVEPROC
EK_DELETE_TO_END_OF_LINE	endp

; takes the blanks away that the line ends with
EK_TRIM_END_OF_LINE	proc	far
	EDITPROC
	test	ds:win.options, KEEP_PLACES
	jne	@@leave
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	jb	@@leave
	cmp	bx, dx
	je	@@leave
	mov	di, bx
	mov	bx, es:[di].lineLength
	test	bx, bx
	je	@@leave
	mov	cx, bx
	lea	bx, [bx+di+LINE_HEAD-1]
	call	EK_CHECK_WHITESPACE
	call	EK_LOAD_EDIT
	jne	@@leave
	jmp	@@next
@@check:
	call	EK_CHECK_WHITESPACE
	call	EK_LOAD_EDIT
	jne	@@found
@@next:
	dec	bx
	loop	@@check
@@found:
	inc	bx
	push	ds:win.column
	call	EK_GET_COLUMN
	call	EK_LOAD_EDIT
	mov	ds:win.column, ax
	call	EK_DELETE_TO_END_OF_LINE
	call	EK_LOAD_EDIT
	pop	ds:win.column
@@leave:
	LEAVEPROC
EK_TRIM_END_OF_LINE	endp

; writes the blanks that the line begins with anew, with as many tabs as possible
EK_OPTIMAL_FILL	proc	far
	EDITPROC
	test	ds:win.options, OPTIMAL_FILL
	je	@@jumpLeave
	test	ds:win.options, TAB_MODE
	je	@@jumpLeave
	push	ds:win.column
	call	EK_FIRST_CHAR
	call	EK_FIND_CURSOR
	call	EK_LOAD_EDIT
	jb	@@jumpDone
	cmp	di, bx
	je	@@jumpDone
	mov	ax, ds:win.column
	dec	ax
	jle	@@jumpDone
	sub	dx, dx
	mov	cx, ds:win.tabSize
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
	or	ds:win.redraw, DRAW_LINE or JOIN_TEXTS
	push	ds:win.options
	push	bx
	or	ds:win.options, OVERWRITE_MODE
	mov	ds:win.column, 1
	push	dx
	jcxz	@@blanks
	mov	byte ptr ds:key, 9
@@nextTab:
	push	cx
	call	EK_TYPE_CHAR
	call	EK_LOAD_EDIT
	pop	cx
	loop	@@nextTab
@@blanks:
	mov	byte ptr ds:key, ' '
	pop	cx
	jcxz	@@old
@@nextBlank:
	push	cx
	call	EK_TYPE_CHAR
	call	EK_LOAD_EDIT
	pop	cx
	loop	@@nextBlank
@@old:
	pop	cx			; the old ones are behind the new ones
	jcxz	@@restore
@@nextOld:
	push	cx
	call	EK_DELETE_CHARACTER
	call	EK_LOAD_EDIT
	pop	cx
	loop	@@nextOld
@@restore:
	pop	ds:win.options
@@done:
	pop	ds:win.column
@@leave:
	LEAVEPROC
EK_OPTIMAL_FILL	endp

; deletes the line of the cursor
RemoveLine	proc	near
	call	HideSelection
	call	EK_FIND_CURSOR
	jb	@@leave
	call	EK_NOTE_PLACE
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	mov	bx, ds:current
	call	EK_SPREAD_NUMBERS
	mov	ds:win.column, 1
	call	EK_DELETE_TO_END_OF_LINE
	call	EK_CHECK_LAST_LINE
	jb	@@leave
	call	EK_DELETE_CHARACTER
@@leave:
	ret
RemoveLine	endp

; command: the same
MCMD_DELETE_LINE	proc	far
	EDITPROC
	call	HideSelection
	call	RemoveLine
	LEAVEPROC
MCMD_DELETE_LINE	endp

EK_DELETE_LINE	proc	far
	EDITPROC
	call	RemoveLine
	LEAVEPROC
EK_DELETE_LINE	endp

; command: deletes the word at the cursor, or one other character, and the blanks behind it
MCMD_DELETE_WORD	proc	far
	EDITPROC
	call	HideSelection
	call	EK_FIND_CURSOR
	call	EK_IS_WORD_CHARACTER
	jne	@@word
	call	EK_DELETE_CHARACTER
	jmp	@@blanks
@@word:
	call	EK_DELETE_CHARACTER
	call	EK_FIND_CURSOR
	call	EK_IS_WORD_CHARACTER
	jne	@@word
@@blanks:
	call	EK_FIND_CURSOR
	call	EK_CHECK_WHITESPACE
	jne	@@leave
	call	EK_DELETE_CHARACTER
	jmp	@@blanks
@@leave:
	LEAVEPROC
MCMD_DELETE_WORD	endp

EDIT2_TEXT	ends
	end
