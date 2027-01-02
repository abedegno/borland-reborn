; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:0777 */
; /* opts: /ml /m3 */
; /* in 3.0: 67 at 07B5 */
; EDITDEL.ASM: deletes characters and lines

	locals
	include EDIT.INC

ifdef	TC101
	extrn	EK_ADD_SEGMENT:far, EK_CHECK_LAST_LINE:far, EK_FIND_CURSOR:far
	extrn	EK_FIND_CURSOR_LINE:far, EK_FIRST_CHAR:far, EK_GET_COLUMN:far
	extrn	EK_INSERT_BLANK:far, EK_KEEP_LINE:far, EK_LOAD_EDIT:far, EK_LOAD_SEGMENT:far
	extrn	EK_MOVE_LAST_LINE:far, EK_PACK_SEGMENTS:far, EK_SPREAD_NUMBERS:far
	extrn	EK_TAKE_LINE_UP:far, EK_UPDATE_DELETE_LINE:far, EK_UPDATE_FOR_CUT_BLANKS:far
	extrn	EK_UPDATE_FOR_CUT_LINE:far, EK_UPDATE_FOR_DELETE_CHAR:far
	extrn	EK_UPDATE_LINES_JOIN:far, EK_WIDTH_OF_LINE:far
else
	extrn	EK_ADD_SEGMENT:far, EK_BLOCK_VISIBLE:far, EK_CHECK_LAST_LINE:far
	extrn	EK_FIND_CURSOR:far, EK_FIND_CURSOR_LINE:far, EK_FIRST_CHAR:far
	extrn	EK_GET_COLUMN:far, EK_INSERT_BLANK:far, EK_LOAD_EDIT:far, EK_LOAD_SEGMENT:far
	extrn	EK_MOVE_LAST_LINE:far, EK_NOTE_BACKSPACE:far, EK_NOTE_DELETE:far
	extrn	EK_NOTE_PLACE:far, EK_PACK_SEGMENTS:far, EK_SPREAD_NUMBERS:far
	extrn	EK_TAKE_LINE_UP:far, EK_TYPE_CHAR:far, EK_UPDATE_FOR_DELETE_CHAR:far
	extrn	EK_UPDATE_LINES_JOIN:far, EK_WIDTH_OF_LINE:far, MCMD_MARK_BUF_MODIFIED:far
endif

newColumn	equ	word ptr [bp-2]

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
	extrn	EK_CHECK_WHITESPACE:far, EK_CURSOR_SWITCHED_LEFT:far, EK_CURSOR_UP:far
	extrn	EK_FIX_SCREEN_POS:far, EK_IS_WORD_CHARACTER:far, EK_RIGHT_OF_LINE:far
ifndef	TC101
	extrn	MCMD_DELETE_BLOCK:far, MCMD_HIDE_BLOCK:far, MCMD_SET_BLOCK_BEG:far
	extrn	MCMD_SET_BLOCK_END:far
endif
	public	EK_BACKSPACE_DELETE, EK_DELETE_CHARACTER, EK_DELETE_LINE
	public	EK_DELETE_TO_END_OF_LINE, EK_OPTIMAL_FILL, EK_TRIM_END_OF_LINE
	public	MCMD_BACKSPACE_DELETE, MCMD_DELETE_CHARACTER, MCMD_DELETE_LINE
	public	MCMD_DELETE_TO_END_OF_LINE, MCMD_DELETE_WORD

ifndef	TC101
; carry: REPLACE_BLOCK is set and there is a block to see
IsSelection	proc	near
	test	ds:win.options, REPLACE_BLOCK
	je	@@no
ifdef	BC30
	test	ds:win.options, EXTENDING
	jne	@@no
endif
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
ifdef	BC30
; Without OVERWRITE_BLOCK it is only given up
endif
DeleteSelection	proc	near
ifdef	BC30
	test	ds:win.options, OVERWRITE_BLOCK
	jne	@@delete
	call	HideSelection
	jmp	@@none
@@delete:
endif
	call	IsSelection
	jae	@@leave
	push	ds:win.options
	and	ds:win.options, not REPLACE_BLOCK
	call	MCMD_DELETE_BLOCK
ifdef	BC30
	call	EK_FIX_SCREEN_POS
endif
	call	EK_LOAD_EDIT
	pop	ds:win.options
	stc
	jmp	@@leave
@@none:
	clc				; 2.0 does not get here
@@leave:
	ret
DeleteSelection	endp
endif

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
ifndef	TC101
	call	DeleteSelection
	jb	@@jumpLeave
endif
	cmp	ds:win.column, 1
	jbe	@@firstColumn
	test	ds:win.options, AUTO_OUTDENT
	je	@@jumpOne
	push	ds:win.column
	call	EK_FIRST_CHAR
	call	EK_LOAD_EDIT
	pop	ds:win.column
ifdef	BC30
	jb	@@emptyLine
else
	jb	@@jumpOne
endif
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
ifdef	BC30
	mov	dx, 1			; when there is none
	sub	ds:win.line, 1
	jbe	@@found
else
	sub	ds:win.line, 1
	jbe	@@noneFound
endif
	call	EK_FIRST_CHAR
	call	EK_LOAD_EDIT
	jb	@@previous
	jcxz	@@previous
	inc	dx
	cmp	dx, newColumn
	jae	@@previous
@@found:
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
ifndef	BC30
@@noneFound:
	mov	ax, newColumn
	mov	ds:win.column, ax
	pop	ds:win.line
endif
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
	mov	ds:[nearLines], NO_NEAR_LINE
	mov	ds, dx
	mov	bx, ds:current
	mov	[bx].textEnd, di
	dec	[bx].textLines
	or	ds:win.redraw, DRAW_BELOW or JOIN_TEXTS
ifdef	TC101
	or	ds:status, MODIFIED or MODIFIED_NOW
endif
	clc
	ret
CloseGap	endp

ifndef	TC101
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
endif

; deletes the character at the cursor, or the end of the line. Carry: nothing is there, or the lines cannot be
; joined
ifdef	TC101
MCMD_DELETE_CHARACTER	proc	far
	EDITPROC
else
DeleteHere	proc	near
endif
@@next:
	call	EK_FIND_CURSOR
ifdef	BC30
	call	EK_LOAD_SEGMENT
endif
	test	di, di
	je	@@jumpNothing
	cmp	di, bx
	jne	@@haveLine
@@jumpNothing:
	jmp	@@nothing
@@haveLine:
ifndef	BC30
	push	ax
ifdef	TC101
	call	EK_KEEP_LINE
endif
	call	EK_FIND_CURSOR
	call	EK_LOAD_SEGMENT
	pop	ax
endif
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
ifdef	TC101
	call	EK_UPDATE_FOR_DELETE_CHAR
else
	call	BeforeDelete
	call	EK_UPDATE_FOR_DELETE_CHAR
endif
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
ifdef	TC101
	or	ds:status, MODIFIED or MODIFIED_NOW
endif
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
ifndef	TC101
	push	bx
	mov	bx, si
	call	BeforeDelete
	pop	bx
endif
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
ifdef	TC101
	LEAVEPROC
MCMD_DELETE_CHARACTER	endp
else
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
endif

ifdef	TC101
; deletes the character before the cursor
else
; deletes the character before the cursor, and writes that for undo
endif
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
ifndef	TC101
	call	EK_NOTE_BACKSPACE
endif
	jmp	@@leave
@@firstColumn:
	call	JoinToPrevious
ifndef	TC101
	call	EK_NOTE_BACKSPACE
endif
	jmp	@@leave
@@behind:
	clc
@@leave:
	LEAVEPROC
EK_BACKSPACE_DELETE	endp

; deletes from the cursor to the end of the line
ifdef	TC101
MCMD_DELETE_TO_END_OF_LINE	proc	far
	EDITPROC
else
DeleteRest	proc	near
endif
	call	EK_FIND_CURSOR
	call	EK_LOAD_SEGMENT
ifdef	BC30
	jb	@@leave
	cmp	di, bx
else
	test	di, di
endif
ifdef	TC101
	je	@@check
else
	je	@@leave
endif
	sub	ds:win.column, ax		; to the beginning of the tab, or the end of the line
	mov	si, bx
	cmp	di, bx
ifdef	TC101
@@check:
endif
	je	@@leave
	mov	dx, es:[di].lineLength
	test	dx, dx
	je	@@leave
ifdef	TC101
	mov	cx, si
	sub	cx, di
	sub	cx, LINE_HEAD
	cmp	cx, dx
	jae	@@leave
	push	dx
	push	cx
	call	EK_KEEP_LINE
	call	EK_LOAD_EDIT
	pop	cx
	pop	dx
	or	ds:win.redraw, DRAW_LINE or JOIN_TEXTS
	or	ds:status, MODIFIED or MODIFIED_NOW
	call	EK_UPDATE_FOR_CUT_LINE
	call	EK_LOAD_SEGMENT
	mov	es:[di].lineLength, cx
; the lines behind it move down
	inc	si
	and	si, not 1
	add	dx, LINE_HEAD
	inc	dx
	and	dl, low (not 1)
	add	di, dx
	xchg	si, di
	cmp	si, di
	je	@@leave
	mov	bx, ds:current
	mov	cx, [bx].textEnd
	sub	cx, si
	jbe	@@lastLine
	push	ds
	push	es
	pop	ds
	shr	cx, 1
	cld
	rep movsw
	pop	ds
@@lastLine:
	mov	[bx].textEnd, di
else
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
endif
@@leave:
ifdef	TC101
	clc
	LEAVEPROC
MCMD_DELETE_TO_END_OF_LINE	endp
else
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
endif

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
ifdef	TC101
; CX = the tabs, DX = the blanks behind them
else
; CX = the tabs, DX = the blanks behind them, BX = how many characters there are too many
endif
@@haveTabs:
	mov	si, di
	add	di, LINE_HEAD
	mov	cx, ax
	add	ax, di
	add	ax, dx
ifdef	TC101
	cmp	ax, bx
	je	@@done
	push	dx
	push	cx
	call	EK_KEEP_LINE
	call	EK_LOAD_SEGMENT
	pop	cx
	or	ds:win.redraw, DRAW_LINE or JOIN_TEXTS
	or	ds:status, MODIFIED or MODIFIED_NOW
	mov	al, 9
	cld
	rep stosb
	mov	al, ' '
	pop	cx
	rep stosb
	cmp	di, bx
	je	@@done
; the rest of the line comes behind them, and what is over at its end is deleted
	lea	cx, [si].lineText
	add	cx, es:[si].lineLength
	sub	cx, bx
	mov	ax, bx
	sub	ax, di
	push	ax
	push	si
	mov	si, bx
	push	es
	pop	ds
	rep movsb
	mov	bx, di
	pop	di
	pop	si
	add	si, LINE_HEAD-1
	add	si, di
	push	bx
	call	EK_UPDATE_FOR_CUT_BLANKS
	pop	bx
	call	EK_GET_COLUMN
	call	EK_LOAD_EDIT
	mov	ds:win.column, ax
	call	EK_DELETE_TO_END_OF_LINE
	call	EK_LOAD_EDIT
else
	sub	bx, ax
	jle	@@done
	or	ds:win.redraw, DRAW_LINE or JOIN_TEXTS
	push	ds:win.options
	push	bx
	or	ds:win.options, OVERWRITE_MODE
ifdef	BC30
	and	ds:win.options, not REPLACE_BLOCK
endif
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
endif
@@done:
	pop	ds:win.column
@@leave:
	LEAVEPROC
EK_OPTIMAL_FILL	endp

; deletes the line of the cursor
ifdef	TC101
MCMD_DELETE_LINE	proc	far
	EDITPROC
else
RemoveLine	proc	near
endif
ifdef	TC101
	call	EK_FIND_CURSOR
	jb	@@jumpLeave
	call	EK_CHECK_LAST_LINE
	call	EK_LOAD_EDIT
	jae	@@notLast
	mov	ds:win.column, 1
	call	EK_DELETE_TO_END_OF_LINE
@@jumpLeave:
	jmp	@@leave
@@notLast:
	call	EK_KEEP_LINE
	call	EK_FIND_CURSOR_LINE
	mov	di, bx
	call	EK_UPDATE_DELETE_LINE
	call	EK_LOAD_SEGMENT
	mov	bx, ds:current
	call	EK_SPREAD_NUMBERS
	mov	bx, es:[di].lineLength
	add	bx, LINE_HEAD+1
	and	bl, low (not 1)
	lea	si, [bx+di]
	mov	cx, dx
	mov	dx, ds
	mov	ax, es
	mov	ds, ax
	call	CloseGap
else
ifdef	BC30
	cmp	ds:win.column, 1
	je	@@firstColumn
	call	EK_FIND_CURSOR
	jb	@@leave
	cmp	di, bx
	je	@@leave
else
	call	HideSelection
	call	EK_FIND_CURSOR
	jb	@@leave
endif
	call	EK_NOTE_PLACE
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	mov	bx, ds:current
	call	EK_SPREAD_NUMBERS
	mov	ds:win.column, 1
ifdef	BC30
@@firstColumn:
	call	DeleteRest
else
	call	EK_DELETE_TO_END_OF_LINE
endif
	call	EK_CHECK_LAST_LINE
	jb	@@leave
	call	EK_DELETE_CHARACTER
endif
@@leave:
ifdef	TC101
	LEAVEPROC
MCMD_DELETE_LINE	endp
else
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
endif

; command: deletes the word at the cursor, or one other character, and the blanks behind it
MCMD_DELETE_WORD	proc	far
	EDITPROC
ifndef	TC101
	call	HideSelection
endif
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
