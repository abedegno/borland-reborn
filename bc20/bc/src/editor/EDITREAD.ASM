; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:0CE3 */
; /* opts: /ml /m3 */
; EDITREAD.ASM: reads a file into the text. The lines go straight into the blocks, without a record for undo of
; each character. An end of a line is CR, LF, or both in any order.

	locals
	include EDIT.INC

_BSS	segment	word public 'BSS'
	extrn	SAVINGROOM:word
_BSS	ends

	extrn	AddText:far, BlockVisible:far, CheckPlace:far, ClearText:far, ClearUndo:far
	extrn	CurrentText:far, DivideText:far, EditError:far, FindCursorLine:far, FindLine:far
	extrn	FreeBlock:far, InsertBlank:far, InsertChar:far, KEEPNODEINMEMORY:far, LoadEdit:far
	extrn	LoadText:far, MarkBufModified:far, MarkBufUnModified:far, MoveLastLine:far
	extrn	NewBlock:far, NextText:far, NoteBlock:far, NotePut:far, PackTexts:far
	extrn	READEDITTEXT:far, ShowCursor:far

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

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	DeleteBlock:far, DeleteLeft:far, DoEndCursor:far, DoHomeCursor:far
	extrn	DoMoveToBlockBeg:far, DoMoveToBlockEnd:far, DoRightOfLine:far, HideBlock:far
	extrn	HighlightBlock:far, MoveBlock:far, SetBlockBeg:far, SetBlockEnd:far
	public	LoadTextFile, ReadBlock, ReadCharAtTemp

; command: result = the character at tempColumn, which goes to the next one. The end of a line gives CR and LF,
; the end of the text 0
ReadCharAtTemp	proc	far
	EDITPROC
	mov	ax, win.tempLine
	call	FindLine
	call	LoadText
	sub	ax, ax
	cmp	bx, dx
	je	@@leave
	mov	ax, win.tempColumn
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
	inc	win.tempColumn
	jmp	@@leave
@@behind:
	inc	win.tempLine
	mov	win.tempColumn, 1
	mov	al, 10
@@leave:
	mov	ah, 0
	mov	result, ax
	LEAVEPROC
ReadCharAtTemp	endp

; the present TEXT ends at DI, and gets the lines that were counted
EndText	proc	near
	inc	di
	and	di, not 1
	mov	bx, current
	mov	[bx].textEnd, di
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
	mov	ax, textSize
	mov	readLength, ax
	mov	textLimit, ax
	mov	ax, win.options
	mov	oldOptions, ax
	or	win.options, TAB_MODE or KEEP_PLACES
	and	win.options, not (INSERT_MODE or AUTO_INDENT or OPTIMAL_FILL)
	or	win.redraw, DRAW_ALL
	push	ds
	push	ss
	pop	ds
	cmp	ds:SAVINGROOM, 0
	pop	ds
	jne	@@room
	mov	readFailures, NO_ROOM
	jmp	@@finish
@@room:
	call	NewBlock
	call	LoadEdit
	jae	@@allocated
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
	call	LoadEdit
	pop	bx
	pop	es
	mov	ax, es:[bx]
	cmp	ax, SWAPPED_OUT
	jbe	@@swappedOut
	call	FindCursorLine
	call	LoadEdit
	jae	@@more
	jmp	@@done
@@more:
	mov	ax, textSize
	cmp	ax, readLength		; less than a buffer: that was the end
	ja	@@endOfFile
	les	bx, readBuffer
	cmp	word ptr es:[bx], 1000h
	ja	@@read
@@swappedOut:
	mov	bx, word ptr readBuffer
	mov	dx, word ptr readBuffer+2
	call	FreeBlock
	jmp	EditError
@@read:
	push	argument
	push	es
	push	bx
	push	textSize
	push	ss
	pop	ds
	call	READEDITTEXT
	call	LoadEdit
	mov	readLength, ax
	test	ax, ax
	je	@@endOfFile
	jg	@@begin
	or	readFailures, FILE_ERROR
@@endOfFile:
	call	FindCursorLine
	call	LoadText
	jb	@@jumpDone
; a Ctrl-Z at the end does not belong to the text
	mov	ax, es:[bx].lineLength
	test	ax, ax
	jle	@@jumpDone
	mov	si, bx
	add	si, ax
	cmp	es:[si].lineText-1, 1ah
	jne	@@jumpDone
	dec	es:[bx].lineLength
	add	si, LINE_HEAD-1
	test	si, 1
	jne	@@jumpDone
	mov	bx, current
	sub	[bx].textEnd, 2
@@jumpDone:
	jmp	@@done
@@begin:
	mov	readPlace, 0
	cld
@@nextText:
	call	FindCursorLine
	call	LoadText
	jb	@@jumpDone
; DS:SI = the buffer, ES:DI = the text, ES:BX = the present line, CX = what is left in the buffer
	lea	di, [bx].lineText
	add	di, es:[bx].lineLength
	mov	dx, textLimit
	cmp	bx, size NEAR_LINE
	ja	@@haveLimit
	sub	dx, 6
@@haveLimit:
	push	ds
	lds	si, readBuffer
	cmp	word ptr [si], 1000h
	ja	@@loaded
	pop	ds
	jmp	@@swappedOut
@@loaded:
	mov	ds, [si]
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
	cmp	es:[bx].lineLength, 0ffah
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
	mov	ax, ds
	pop	ds
	cmp	win.line, -1
	jne	@@lineAllowed
	call	EndText
	mov	ax, TOO_MANY_LINES
	or	failures, al
	mov	result, ax
	jmp	@@jumpEnd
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
	inc	win.line
	mov	ds, ax
	jmp	@@nextLoop
; The line goes on in a new block. A line that has a block of its own already loses the rest
@@blockFull:
	cmp	bx, size NEAR_LINE
	jbe	@@nextLoop
	dec	si
	mov	readPlace, si
	pop	ds
	call	EndText
	call	AddText			; changes DS
	jb	@@jumpEnd
	call	MoveLastLine
	jb	@@jumpEnd
	call	DoRightOfLine
	jmp	@@nextText
@@jumpEnd:
	jmp	@@done
; the block has no room for the new line
@@lineToNewText:
	mov	di, bx
	mov	readPlace, si
	pop	ds
	call	EndText
	call	AddText
	jb	@@done
	call	NextText
	jb	@@done
	call	CurrentText
	call	LoadText
	jb	@@done
	mov	bx, size NEAR_LINE
	lea	di, [bx].lineText
	inc	di
	and	di, not 1
	sub	ax, ax
	mov	es:[bx].lineLength, ax
	mov	es:[bx].lineNumber, ax
	inc	win.line
	mov	bx, current
	mov	[bx].textLines, 1
	mov	[bx].textEnd, di
	jmp	@@nextText
@@done:
	mov	bx, word ptr readBuffer
	mov	dx, word ptr readBuffer+2
	call	FreeBlock
	call	LoadEdit
@@finish:
	mov	ax, oldOptions
	mov	win.options, ax
	mov	ax, readFailures
	or	failures, al
	ret
ReadLines	endp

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

; command: reads the file with the handle in argument, and puts it into the text at the cursor as the block. It
; is read behind the end of the text first, and then moved
ReadBlock	proc	far
	EDITPROC	14h
	call	DeleteSelection
	call	CheckPlace
	call	LoadEdit
	mov	byte ptr key, SEPARATOR
	call	InsertBlank
	call	LoadEdit
	jb	@@jumpLeave
	mov	byte ptr key, 13
	call	InsertBlank
	call	LoadEdit
	jae	@@ready
@@jumpLeave:
	jmp	@@leave
@@ready:
	push	win.options
	or	win.options, TAB_MODE or NO_UNDO or KEEP_PLACES
	and	win.options, not (INSERT_MODE or AUTO_INDENT or HIDE_BLOCK or OPTIMAL_FILL or REPLACE_BLOCK)
	push	win.topLine
	push	win.column
	push	win.line
	call	DoEndCursor
	call	LoadEdit
	mov	byte ptr key, 13
	call	InsertChar
	call	SetBlockBeg
	call	LoadEdit
	dec	win.blockLine		; the block begins in the line before the one that is read
	call	ReadLines
	inc	win.blockLine
	call	DoEndCursor
	call	LoadEdit
	mov	byte ptr key, SEPARATOR
	call	InsertBlank
	call	LoadEdit
	mov	byte ptr key, 13
	call	InsertBlank
	call	LoadEdit
	call	SetBlockEnd
	call	LoadEdit
	test	failures, NO_ROOM or READ_ERROR
	je	@@good
	call	DeleteBlock
	call	LoadEdit
	pop	win.line
	pop	win.column
	pop	win.topLine
	pop	win.options
	jmp	@@leave
@@good:
	pop	win.line
	pop	win.column
	call	BlockVisible		; nothing was read
	jne	@@move
	call	SetBlockBeg
	call	SetBlockEnd
	jmp	@@moved
@@move:
	call	MoveBlock
; takes the line at the end away, and the separators around the block
@@moved:
	call	DoEndCursor
	call	DeleteLeft
	call	DoMoveToBlockBeg
	call	PackTexts
	call	DivideText
	jb	@@leave
	call	DoMoveToBlockEnd
	call	DivideText
	jb	@@leave
	pop	win.topLine
	call	ShowCursor
	call	LoadEdit
	pop	win.options
	push	win.options
	and	win.options, not REPLACE_BLOCK
	call	NotePut
	call	NoteBlock
	call	DoMoveToBlockEnd
	call	DeleteLeft
	call	DeleteLeft
	call	DoMoveToBlockBeg
	call	DeleteLeft
	call	DeleteLeft
	call	LoadEdit
	pop	win.options
	call	HighlightBlock
	call	HideSelection
@@leave:
	LEAVEPROC
ReadBlock	endp

; command: the file with the handle in argument becomes the text
LoadTextFile	proc	far
	EDITPROC	14h
	push	ds
	pop	es
	mov	di, offset win.prevColumn
	mov	cx, PLACES*2
	sub	ax, ax
	cld
	rep stosw
	dec	ax
	push	win.options
	or	win.options, TAB_MODE or NO_UNDO or KEEP_PLACES
	and	win.options, not (INSERT_MODE or AUTO_INDENT or OPTIMAL_FILL or REPLACE_BLOCK)
	mov	di, offset win.rowLength
	mov	cx, leftColumn-rowLength-4
	mov	al, 0ffh
	rep stosb
	call	ClearText
	call	LoadEdit
	mov	ax, 1
	mov	win.column, ax
	mov	win.line, ax
	mov	byte ptr key, SEPARATOR
	call	InsertChar
	call	DeleteLeft
	call	LoadEdit
	call	ReadLines
	test	failures, NO_ROOM
	je	@@good
	jmp	EditError
@@good:
	call	DoHomeCursor
	call	MarkBufUnModified
	call	ClearUndo
	call	LoadEdit
	and	status, low (not (MODIFIED or MODIFIED_NOW))
	pop	win.options
	cmp	failures, 0
	je	@@leave
	call	MarkBufModified		; a part of the file is missing: the text is not what is on the disk
@@leave:
	LEAVEPROC
LoadTextFile	endp

EDIT2_TEXT	ends
	end
