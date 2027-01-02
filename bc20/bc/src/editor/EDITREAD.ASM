; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:0CE3 */
; /* opts: /ml /m3 */
; /* in 3.0: 67 at 0D3B */
; EDITREAD.ASM: reads a file into the text. The lines go straight into the blocks, without a record for undo of
; each character. An end of a line is CR, LF, or both in any order.

	locals
	include EDIT.INC

_DATA	segment	word public 'DATA'
	extrn	SAVINGROOM:word
_DATA	ends

ifdef	TC101
	extrn	EK_ADD_SEGMENT:far, EK_BLOCK_VISIBLE:far, EK_CENTER_FIX_SCREEN_POS:far
	extrn	EK_CHECK_PLACE:far, EK_CURRENT_SEGMENT:far, EK_ERROR:far, EK_FIND_A_LINE:far
	extrn	EK_FIND_CURSOR_LINE:far, EK_FREE_BLOCK:far, EK_KEEP_LINE:far, EK_LOAD_EDIT:far
	extrn	EK_LOAD_SEGMENT:far, EK_MOVE_LAST_LINE:far, EK_NEW_BLOCK:far, EK_NEXT_SEGMENT:far
	extrn	EK_WRITE_CHAR:far, KEEPNODEINMEMORY:far, MCMD_CLEAR_TEXT:far, READEDITORPART:far
else
	extrn	EK_ADD_SEGMENT:far, EK_BLOCK_VISIBLE:far, EK_CENTER_FIX_SCREEN_POS:far
	extrn	EK_CHECK_PLACE:far, EK_CLEAR_UNDO:far, EK_CURRENT_SEGMENT:far
	extrn	EK_DIVIDE_SEGMENT:far, EK_ERROR:far, EK_FIND_A_LINE:far, EK_FIND_CURSOR_LINE:far
	extrn	EK_FREE_BLOCK:far, EK_INSERT_BLANK:far, EK_LOAD_EDIT:far, EK_LOAD_SEGMENT:far
	extrn	EK_MOVE_LAST_LINE:far, EK_NEW_BLOCK:far, EK_NEXT_SEGMENT:far, EK_NOTE_BLOCK:far
	extrn	EK_NOTE_PUT:far, EK_PACK_SEGMENTS:far, EK_WRITE_CHAR:far, KEEPNODEINMEMORY:far
	extrn	MCMD_CLEAR_TEXT:far, MCMD_MARK_BUF_MODIFIED:far, MCMD_MARK_BUF_UNMODIFIED:far
	extrn	READEDITORPART:far
endif

CTRL_Z		equ	1ah
SEPARATOR	equ	'x'		; a character that is written and deleted again. While it is there its line
					; is not empty, and blanks in it are not at the end

; variables on the stack, set up by the far procedures and used by all
oldOptions	equ	word ptr [bp-2]
textLimit	equ	word ptr [bp-4]	; the end of a block; the first line leaves some bytes free
newLines	equ	word ptr [bp-6]	; lines that the present TEXT does not count yet
readPlace	equ	word ptr [bp-8]	; in the buffer
readLength	equ	word ptr [bp-0ah]	; what the last read gave
readBuffer	equ	dword ptr [bp-0eh]	; the word of its block
afterCR		equ	word ptr [bp-10h]
afterLF		equ	word ptr [bp-12h]
readFailures	equ	word ptr [bp-14h]
ifdef	BC30
; for the unfinished syntax colours: nothing changes them yet, and only MCMD_READ_FILE sets state
lineState	equ	word ptr [bp-16h]	; (inferred)
state		equ	word ptr [bp-18h]	; textState of the present TEXT
VARIABLES	equ	18h
else
VARIABLES	equ	14h
endif

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
	extrn	EK_BACKSPACE_DELETE:far, EK_END_CURSOR:far, EK_HOME_CURSOR:far
ifdef	TC101
	extrn	EK_MOVE_TO_BLOCK_BEG:far, EK_RIGHT_OF_LINE:far, MCMD_DELETE_BLOCK:far, MCMD_MOVE_BLOCK:far
else
	extrn	EK_MOVE_TO_BLOCK_BEG:far, EK_MOVE_TO_BLOCK_END:far, EK_RIGHT_OF_LINE:far
	extrn	MCMD_DELETE_BLOCK:far, MCMD_HIDE_BLOCK:far, MCMD_MOVE_BLOCK:far
endif
	extrn	MCMD_SET_BLOCK_BEG:far, MCMD_SET_BLOCK_END:far, MCMD_SHOW_BLOCK:far
	public	MCMD_READ_BLOCK, MCMD_READ_CHAR_AT_TEMP, MCMD_READ_FILE

; command: result = the character at tempColumn, which goes to the next one. The end of a line gives CR and LF,
; the end of the text 0
MCMD_READ_CHAR_AT_TEMP	proc	far
	EDITPROC
	mov	ax, ds:win.tempLine
	call	EK_FIND_A_LINE
	call	EK_LOAD_SEGMENT
	sub	ax, ax
	cmp	bx, dx
	je	@@leave
	mov	ax, ds:win.tempColumn
	dec	ax
	cmp	ax, es:[bx].lineLength
	je	@@atEnd
	ja	@@behind
	add	bx, ax
	mov	al, es:[bx].lineText
	jmp	@@next
@@atEnd:
	mov	al, 13
@@next:
	inc	ds:win.tempColumn
	jmp	@@leave
@@behind:
	inc	ds:win.tempLine
	mov	ds:win.tempColumn, 1
	mov	al, 10
@@leave:
	mov	ah, 0
	mov	ds:result, ax
	LEAVEPROC
MCMD_READ_CHAR_AT_TEMP	endp

; the present TEXT ends at DI, and gets the lines that were counted
EndText	proc	near
	inc	di
	and	di, not 1
	mov	bx, ds:current
	mov	[bx].textEnd, di
ifdef	BC30
	mov	ax, state
	mov	[bx].textState+1, al
endif
	sub	ax, ax
	xchg	newLines, ax
	add	[bx].textLines, ax
	ret
EndText	endp

; reads the file with the handle in argument to the cursor, which is in an empty line at the end of a block
ReadLines	proc	near
	sub	ax, ax
	mov	newLines, ax
	mov	readFailures, ax
	mov	afterCR, ax
	mov	afterLF, ax
ifdef	BC30
	mov	lineState, ax
endif
	mov	ax, ds:textSize
ifdef	TC101
	mov	textLimit, ax
	mov	ax, ds:win.options
else
	mov	readLength, ax
	mov	textLimit, ax
	mov	ax, ds:win.options
endif
	mov	oldOptions, ax
ifdef	TC101
	or	ds:win.options, TAB_MODE or NO_UNDO or KEEP_PLACES
else
	or	ds:win.options, TAB_MODE or KEEP_PLACES
endif
	and	ds:win.options, not (OVERWRITE_MODE or AUTO_INDENT or OPTIMAL_FILL)
	or	ds:win.redraw, DRAW_ALL
	push	ds
	push	ss
	pop	ds
	assume	ds:DGROUP
	cmp	SAVINGROOM, 0
	pop	ds
	assume	ds:nothing
	jne	@@room
	mov	readFailures, NO_ROOM
	jmp	@@finish
@@room:
	call	EK_NEW_BLOCK
	call	EK_LOAD_EDIT
	jae	@@allocated
ifdef	BC30
	mov	readFailures, READ_ERROR
endif
	jmp	@@finish
@@allocated:
	mov	word ptr readBuffer, ax
	mov	word ptr readBuffer+2, dx
	push	dx
	push	ax
	push	dx
	push	ax
	push	ss
	pop	ds
	call	KEEPNODEINMEMORY
	call	EK_LOAD_EDIT
	pop	bx
	pop	es
	JUMP_ABSENT	<word ptr es:[bx]>, @@swappedOut
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_EDIT
	jae	@@more
	jmp	@@done
@@more:
ifndef	TC101
	mov	ax, ds:textSize
	cmp	ax, readLength		; less than a buffer: that was the end
	ja	@@endOfFile
endif
	les	bx, readBuffer
	JUMP_PRESENT	<word ptr es:[bx]>, @@read, direct
@@swappedOut:
	mov	bx, word ptr readBuffer
	mov	dx, word ptr readBuffer+2
	call	EK_FREE_BLOCK
	jmp	EK_ERROR
@@read:
	push	ds:argument
	push	es
	push	bx
	push	ds:textSize
	push	ss
	pop	ds
	call	READEDITORPART
	call	EK_LOAD_EDIT
	mov	readLength, ax
	test	ax, ax
ifdef	TC101
	jg	@@begin
else
	je	@@endOfFile
	jg	@@begin
	or	readFailures, FILE_ERROR
endif
@@endOfFile:
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	jb	@@jumpDone
; a Ctrl-Z at the end does not belong to the text
	mov	ax, es:[bx].lineLength
	test	ax, ax
	jle	@@jumpDone
	mov	si, bx
	add	si, ax
	cmp	es:[si].lineText-1, CTRL_Z
	jne	@@jumpDone
	dec	es:[bx].lineLength
	add	si, LINE_HEAD-1
	test	si, 1
	jne	@@jumpDone
	mov	bx, ds:current
	sub	[bx].textEnd, 2
@@jumpDone:
	jmp	@@done
@@begin:
	mov	readPlace, 0
	cld
@@nextText:
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	jb	@@jumpDone
; DS:SI = the buffer, ES:DI = the text, ES:BX = the present line, CX = what is left in the buffer
	lea	di, [bx].lineText
	add	di, es:[bx].lineLength
	mov	dx, textLimit
	cmp	bx, size NEAR_LINE
	ja	@@haveLimit
	sub	dx, LINE_HEAD+1
@@haveLimit:
	push	ds
	lds	si, readBuffer
ifdef	BC30
	mov	ax, [si]
	mov	cx, ax
	IS_PRESENT	cx
	mov	ax, cx
	jne	@@loaded
else
	cmp	word ptr [si], SWAPPED_OUT
	ja	@@loaded
endif
	pop	ds
	jmp	@@swappedOut
@@loaded:
ifdef	BC30
	mov	ds, ax
else
	mov	ds, [si]
endif
	mov	si, readPlace
	mov	cx, readLength
	sub	cx, si
	jbe	@@bufferDone
@@nextChar:
	lodsb
	cmp	al, 13
	jne	@@notCR
	cmp	afterLF, 0
	je	@@crFirst
	mov	afterLF, 0
	jmp	@@nextLoop
@@crFirst:
	mov	afterCR, 1
	jmp	@@newLine
@@notCR:
	cmp	al, 10
	jne	@@character
	cmp	afterCR, 0
	je	@@lfFirst
	mov	afterCR, 0
	jmp	@@nextLoop
@@lfFirst:
	mov	afterLF, 1
	jmp	@@newLine
@@character:
	cmp	es:[bx].lineLength, MAX_LINE
	jl	@@store
	or	readFailures, LINE_TOO_LONG
	jmp	@@stored
@@store:
	cmp	di, dx
	jae	@@blockFull
	stosb
	inc	es:[bx].lineLength
@@stored:
	sub	ax, ax
	mov	afterCR, ax
	mov	afterLF, ax
@@nextLoop:
	loop	@@nextChar
@@bufferDone:
	pop	ds
	call	EndText
	jmp	@@more
@@newLine:
ifdef	BC30
	sub	al, al
	mov	es:[bx].lineZero, al
endif
	mov	ax, ds
	pop	ds
	cmp	ds:win.line, -1
	jne	@@lineAllowed
	call	EndText
	mov	ax, TOO_MANY_LINES
	or	ds:failures, al
	mov	ds:result, ax
	jmp	@@jumpEnd
ifdef	BC30
; The line goes on in a new block. A line that has a block of its own already loses the rest
@@blockFull:
	cmp	bx, size NEAR_LINE
	jbe	@@nextLoop
	dec	si
	mov	readPlace, si
	pop	ds
	call	EndText
	call	EK_ADD_SEGMENT
	jb	@@noRoom
	call	EK_MOVE_LAST_LINE
	jb	@@noRoom
	call	EK_RIGHT_OF_LINE
	call	EK_LOAD_EDIT
	mov	bx, ds:current
	mov	ax, state
	mov	[bx].textState, al
	jmp	@@nextText
endif
@@lineAllowed:
	push	ds
	mov	ds, ax
	inc	di
	and	di, not 1
	mov	bx, di
	lea	di, [bx].lineText
	mov	dx, textLimit
	sub	ax, ax
	cmp	di, dx
	ja	@@lineToNewText
	mov	es:[bx].lineLength, ax
	mov	es:[bx].lineNumber, ax
	mov	es:[bx].lineZero, al
	inc	newLines
	mov	ax, ds
	pop	ds
	push	ds
	inc	ds:win.line
	mov	ds, ax
	jmp	@@nextLoop
ifndef	BC30
; The line goes on in a new block. A line that has a block of its own already loses the rest
@@blockFull:
	cmp	bx, size NEAR_LINE
	jbe	@@nextLoop
	dec	si
	mov	readPlace, si
	pop	ds
	call	EndText
	call	EK_ADD_SEGMENT		; changes DS
	jb	@@jumpEnd
	call	EK_MOVE_LAST_LINE
	jb	@@jumpEnd
	call	EK_RIGHT_OF_LINE
	jmp	@@nextText
else
@@noRoom:
	mov	readFailures, READ_ERROR
endif
@@jumpEnd:
	jmp	@@done
; the block has no room for the new line
@@lineToNewText:
	mov	di, bx
	mov	readPlace, si
	pop	ds
	call	EndText
ifdef	BC30
	call	EK_ADD_SEGMENT
	jb	@@noRoom
	call	EK_NEXT_SEGMENT
	jb	@@noRoom
	call	EK_CURRENT_SEGMENT
	call	EK_LOAD_SEGMENT
	jb	@@noRoom
else
	call	EK_ADD_SEGMENT
	jb	@@done
	call	EK_NEXT_SEGMENT
	jb	@@done
	call	EK_CURRENT_SEGMENT
	call	EK_LOAD_SEGMENT
	jb	@@done
endif
	mov	bx, size NEAR_LINE
	lea	di, [bx].lineText
	inc	di
	and	di, not 1
	sub	ax, ax
	mov	es:[bx].lineLength, ax
	mov	es:[bx].lineNumber, ax
ifdef	BC30
	mov	es:[bx].lineZero, al
endif
	inc	ds:win.line
	mov	bx, ds:current
ifdef	BC30
	mov	ax, state
	mov	[bx].textState, al
endif
	mov	[bx].textLines, 1
	mov	[bx].textEnd, di
	jmp	@@nextText
@@done:
	mov	bx, word ptr readBuffer
	mov	dx, word ptr readBuffer+2
	call	EK_FREE_BLOCK
	call	EK_LOAD_EDIT
@@finish:
	mov	ax, oldOptions
	mov	ds:win.options, ax
	mov	ax, readFailures
	or	ds:failures, al
	ret
ReadLines	endp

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

; command: reads the file with the handle in argument, and puts it into the text at the cursor as the block. It
; is read behind the end of the text first, and then moved
ifdef	TC101
MCMD_READ_BLOCK	proc	far
	EDITPROC	VARIABLES
	call	EK_CHECK_PLACE
	call	EK_KEEP_LINE
	call	EK_LOAD_EDIT
	push	ds:win.options
	or	ds:win.options, TAB_MODE or NO_UNDO or KEEP_PLACES
	and	ds:win.options, not (OVERWRITE_MODE or AUTO_INDENT or HIDE_BLOCK or OPTIMAL_FILL)
	push	ds:win.topLine
	push	ds:win.column
	push	ds:win.line
	call	EK_END_CURSOR
	mov	byte ptr ds:key, 13
	call	EK_WRITE_CHAR
	call	MCMD_SET_BLOCK_BEG
	call	EK_LOAD_EDIT
	dec	ds:win.blockLine		; the block begins in the line before the one that is read
	call	ReadLines
	inc	ds:win.blockLine
	call	EK_END_CURSOR
	call	MCMD_SET_BLOCK_END
	call	EK_LOAD_EDIT
	test	ds:failures, NO_ROOM or READ_ERROR
	je	@@good
	call	MCMD_DELETE_BLOCK
	call	EK_LOAD_EDIT
	pop	ds:win.line
	pop	ds:win.column
	jmp	@@restoreTop
@@good:
	pop	ds:win.line
	pop	ds:win.column
	call	EK_BLOCK_VISIBLE	; nothing was read
	jne	@@move
	call	MCMD_SET_BLOCK_BEG
	call	MCMD_SET_BLOCK_END
	jmp	@@moved
@@move:
	call	MCMD_MOVE_BLOCK
; takes the line at the end away
@@moved:
	call	EK_END_CURSOR
	call	EK_BACKSPACE_DELETE
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_LOAD_EDIT
@@restoreTop:
	pop	ds:win.topLine
	pop	ds:win.options
	call	EK_CENTER_FIX_SCREEN_POS
	call	MCMD_SHOW_BLOCK
	LEAVEPROC
else
MCMD_READ_BLOCK	proc	far
	EDITPROC	VARIABLES
	call	DeleteSelection
	call	EK_CHECK_PLACE
	call	EK_LOAD_EDIT
	mov	byte ptr ds:key, SEPARATOR
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	jb	@@jumpLeave
	mov	byte ptr ds:key, 13
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	jae	@@ready
@@jumpLeave:
	jmp	@@leave
@@ready:
	push	ds:win.options
	or	ds:win.options, TAB_MODE or NO_UNDO or KEEP_PLACES
	and	ds:win.options, not (OVERWRITE_MODE or AUTO_INDENT or HIDE_BLOCK or OPTIMAL_FILL or REPLACE_BLOCK)
	push	ds:win.topLine
	push	ds:win.column
	push	ds:win.line
	call	EK_END_CURSOR
	call	EK_LOAD_EDIT
	mov	byte ptr ds:key, 13
	call	EK_WRITE_CHAR
	call	MCMD_SET_BLOCK_BEG
	call	EK_LOAD_EDIT
	dec	ds:win.blockLine		; the block begins in the line before the one that is read
	call	ReadLines
	inc	ds:win.blockLine
	call	EK_END_CURSOR
	call	EK_LOAD_EDIT
	mov	byte ptr ds:key, SEPARATOR
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	mov	byte ptr ds:key, 13
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	call	MCMD_SET_BLOCK_END
	call	EK_LOAD_EDIT
	test	ds:failures, NO_ROOM or READ_ERROR
	je	@@good
	call	MCMD_DELETE_BLOCK
	call	EK_LOAD_EDIT
	pop	ds:win.line
	pop	ds:win.column
	pop	ds:win.topLine
	pop	ds:win.options
	jmp	@@leave
@@good:
	pop	ds:win.line
	pop	ds:win.column
	call	EK_BLOCK_VISIBLE	; nothing was read
	jne	@@move
	call	MCMD_SET_BLOCK_BEG
	call	MCMD_SET_BLOCK_END
	jmp	@@moved
@@move:
	call	MCMD_MOVE_BLOCK
; takes the line at the end away, and the separators around the block
@@moved:
	call	EK_END_CURSOR
	call	EK_BACKSPACE_DELETE
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_PACK_SEGMENTS
	call	EK_DIVIDE_SEGMENT
	jb	@@leave
	call	EK_MOVE_TO_BLOCK_END
	call	EK_DIVIDE_SEGMENT
	jb	@@leave
	pop	ds:win.topLine
	call	EK_CENTER_FIX_SCREEN_POS
	call	EK_LOAD_EDIT
	pop	ds:win.options
	push	ds:win.options
	and	ds:win.options, not REPLACE_BLOCK
	call	EK_NOTE_PUT
	call	EK_NOTE_BLOCK
	call	EK_MOVE_TO_BLOCK_END
	call	EK_BACKSPACE_DELETE
	call	EK_BACKSPACE_DELETE
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_BACKSPACE_DELETE
	call	EK_BACKSPACE_DELETE
	call	EK_LOAD_EDIT
	pop	ds:win.options
	call	MCMD_SHOW_BLOCK
	call	HideSelection
@@leave:
	LEAVEPROC
endif
MCMD_READ_BLOCK	endp

; command: the file with the handle in argument becomes the text
MCMD_READ_FILE	proc	far
	EDITPROC	VARIABLES
	push	ds
	pop	es
	mov	di, offset win.prevColumn
	mov	cx, PLACES*2
	sub	ax, ax
	cld
	rep stosw
	dec	ax
ifdef	TC101
	mov	ds:win.restoreLength, ax
endif
	push	ds:win.options
	or	ds:win.options, TAB_MODE or NO_UNDO or KEEP_PLACES
ifdef	TC101
	and	ds:win.options, not (OVERWRITE_MODE or AUTO_INDENT or OPTIMAL_FILL)
else
	and	ds:win.options, not (OVERWRITE_MODE or AUTO_INDENT or OPTIMAL_FILL or REPLACE_BLOCK)
endif
	mov	di, offset win.rowLength
ifdef	TC101
	mov	cx, restoreLength-rowLength
else
	mov	cx, errorRoutine-rowLength
endif
	mov	al, 0ffh
	rep stosb
	call	MCMD_CLEAR_TEXT
	call	EK_LOAD_EDIT
	mov	ax, 1
	mov	ds:win.column, ax
	mov	ds:win.line, ax
	mov	byte ptr ds:key, SEPARATOR
	call	EK_WRITE_CHAR
	call	EK_BACKSPACE_DELETE
	call	EK_LOAD_EDIT
ifdef	BC30
	mov	state, 0
endif
	call	ReadLines
	test	ds:failures, NO_ROOM
	je	@@good
	jmp	EK_ERROR
@@good:
	call	EK_HOME_CURSOR
ifdef	TC101
	call	EK_LOAD_EDIT
	sub	ax, ax
	cmp	al, ds:failures
	je	@@setStatus
	mov	al, MODIFIED or MODIFIED_NOW	; a part of the file is missing: the text is not what is on the disk
@@setStatus:
	mov	ds:status, al
	pop	ds:win.options
	and	ds:win.options, not NO_UNDO
else
	call	MCMD_MARK_BUF_UNMODIFIED
	call	EK_CLEAR_UNDO
	call	EK_LOAD_EDIT
	and	ds:status, low (not (MODIFIED or MODIFIED_NOW))
	pop	ds:win.options
	cmp	ds:failures, 0
	je	@@leave
	call	MCMD_MARK_BUF_MODIFIED	; a part of the file is missing: the text is not what is on the disk
@@leave:
endif
	LEAVEPROC
MCMD_READ_FILE	endp

EDIT2_TEXT	ends
	end
