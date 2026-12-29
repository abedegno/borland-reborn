; /* target: seg111 */
; /* place: EDITRES_TEXT seg111:019D */
; /* opts: /ml /m3 */
; EDITUNDO.ASM: undo and redo.
;
; Each change of the text writes a record of 5 bytes: a character, a word with the column in its low 10 bits and
; the kind above them (UNDO_), and the line. The records lie in up to MAX_BLOCKS blocks of the heap, linked both
; ways; when these are full the oldest block is used again. undoNow and undoOffset are the place of the present
; record. What lies behind it was undone and can be done again, until a new record is written.
;
; UnDo reads backwards and does the opposite of each record, ReDo reads forwards. Most records are turned into
; their opposite then, so that the same procedures serve for both. The records of one command are a group: the
; first record of the next group has the bit UNDO_GROUP.
;
; A deleted block is not copied: its TEXTs are taken out of the list, and the record has the word of the block in
; the place of the character, the column and the line.

	locals
	include EDIT.INC

	extrn	BlockNotEmptyFar:far, CopyBlock:far, DeleteBlock:far, DivideText:far
	extrn	DoCursorCharLeft:far, DoCursorCharRight:far, DoDeleteChar:far, DoMoveToBlockBeg:far
	extrn	DoMoveToBlockEnd:far, DoMoveToTempPos:far, FindCursor:far, FindCursorLine:far
	extrn	GrowEdit:far, HEAP_MODE_SET_BIT13:far, InsertPlain:far, LoadEdit:far, LoadText:far
	extrn	MoveBlock:far, PackTexts:far, ReleaseText:far, ShowPlace:far

UNDO_SIZE	equ	2000h		; of a block of records
UBLOCK		struc			; what it begins with
undoNewer	dd	?		; the words of the blocks before and behind it
undoOlder	dd	?
UBLOCK		ends
MAX_BLOCKS	equ	8

UNDO		struc
undoChar	db	?
undoColumn	db	?		; a word: the column, and the kind in the upper 6 bits
undoKind	db	?
undoLine	dw	?
UNDO		ends
FIRST_UNDO	equ	size UBLOCK
LAST_UNDO	equ	1ff7h		; the last one that fits into a block

; undoKind. What the text is given for is the command; undo does the opposite
UNDO_COLUMN	equ	3		; no kind: the upper bits of the column
UNDO_PLACE	equ	4		; the cursor was here
UNDO_INSERTED	equ	8		; a character was inserted before the cursor,
UNDO_INSERTED_HERE equ	0ch		; or behind it
UNDO_REPLACED	equ	10h
UNDO_DELETED	equ	14h		; the character behind the cursor
UNDO_BACKSPACED	equ	18h		; the character before it
UNDO_BLOCK_BEGIN equ	1ch		; the block was here
UNDO_BLOCK_END	equ	20h
UNDO_COPIED	equ	24h
UNDO_MOVED	equ	28h
UNDO_CUT	equ	2ch		; a whole TEXT was deleted
UNDO_PUT	equ	30h		; or put in
UNDO_SAVED	equ	34h		; the text was saved: it was MODIFIED before
UNDO_CHANGED	equ	38h		; the first change after that
UNDO_VOID	equ	7ch		; nothing
UNDO_GROUP	equ	80h		; the first record of a command

; variables on the stack, set up by the far procedures and used by all
linkBlock	equ	dword ptr [bp-4]	; the word of another block of records
newBlock	equ	dword ptr [bp-8]	; and of the next one
undoneChar	equ	byte ptr [bp-0ah]	; the present record, taken apart by ReadUndo
undoneKind	equ	byte ptr [bp-0ch]
undoneColumn	equ	word ptr [bp-0eh]
undoneLine	equ	word ptr [bp-10h]
groupKind	equ	byte ptr [bp-14h]	; for GROUP_UNDO: the kind that is being undone, or 0
textsDone	equ	byte ptr [bp-16h]	; how many UNDO_CUT or UNDO_PUT came one after the other
noteColumn	equ	word ptr [bp-18h]
noteChar	equ	byte ptr [bp-1ah]

EDITRES_TEXT	segment	byte public 'code'
	assume	cs:EDITRES_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	FreeBlock:far, NewBlock:far
	public	ClearUndo, CutText, EndUndoGroup, MarkBufModified, MarkBufUnModified, NoteBackspace
	public	NoteBlock, NoteCopy, NoteDelete, NoteInsert, NoteMove, NotePlace, NotePut, NoteReplace
	public	ReDo, UnDo

; takes the present record apart. ES:BX = the record. Carry: there is none, and undoneKind is 0
ReadUndo	proc	near
	and	status, low (not UNDO_READ)
	sub	ax, ax
	mov	undoneKind, ah
	mov	undoneChar, ah
	mov	undoneColumn, ax
	mov	undoneLine, ax
	cmp	undoOffset, FIRST_UNDO
	jb	@@none
	les	bx, undoNow
	mov	ax, es
	test	ax, ax
	jne	@@read
@@none:
	stc
	jmp	@@leave
@@read:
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
	jbe	@@swappedOut
@@loaded:
	mov	bx, undoOffset
	cmp	bx, LAST_UNDO
	jbe	@@inBlock
	mov	bx, LAST_UNDO
@@inBlock:
	mov	es, ax
	mov	ah, es:[bx].undoChar
	mov	undoneChar, ah
	mov	ah, es:[bx].undoKind
	and	ah, low (not UNDO_COLUMN)
	mov	undoneKind, ah
	mov	ax, word ptr es:[bx].undoColumn
	and	ah, UNDO_COLUMN
	mov	undoneColumn, ax
	mov	ax, es:[bx].undoLine
	mov	undoneLine, ax
	or	status, UNDO_READ
	clc
	jmp	@@leave
@@swappedOut:
	clc				; not an error for the caller. The heap has just read the block, so it does not happen
@@leave:
	ret
ReadUndo	endp

; goes one record forwards. Carry: there is no newer one, and undo is at its end
NextUndo	proc	near
	cmp	word ptr undoNow+2, 0
	je	@@none
	mov	ax, undoOffset
	add	ax, 5
	cmp	ax, LAST_UNDO
	ja	@@nextBlock
	mov	undoOffset, ax
	call	ReadUndo
	jb	@@back
	cmp	undoneKind, 0
	jne	@@found
@@back:
	sub	undoOffset, size UNDO
	jmp	@@none
@@found:
	clc
	jmp	@@leave
@@nextBlock:
	call	ReadUndo
	jb	@@none
	sub	bx, undoOffset
	cmp	word ptr es:[bx].undoNewer+2, 0
	je	@@none
	les	bx, es:[bx].undoNewer
	mov	ax, es
	mov	word ptr undoNow+2, ax
	mov	word ptr undoNow, bx
	mov	undoOffset, FIRST_UNDO
	call	ReadUndo
	jb	@@none
	cmp	undoneKind, 0
	jne	@@found
	sub	bx, undoOffset
	les	bx, es:[bx].undoOlder
	mov	ax, es
	mov	word ptr undoNow, bx
	mov	word ptr undoNow+2, ax
	mov	undoOffset, LAST_UNDO
	call	ReadUndo
@@none:
	and	status, low (not UNDOING)
	stc
@@leave:
	ret
NextUndo	endp

; Forgets what is newer than the present record at ES:BX: the rest of its block becomes zero, the blocks behind
; it are freed
CutNewer	proc	near
	mov	cx, LAST_UNDO
	sub	cx, undoOffset
	jle	@@blocks
	mov	di, bx
	add	di, 5			; the size of a record
	sub	ax, ax
	shr	cx, 1
	rep stosw
@@blocks:
	mov	di, bx
	sub	di, undoOffset
	mov	bx, word ptr es:[di].undoNewer
	mov	dx, word ptr es:[di].undoNewer+2
	sub	ax, ax
	mov	word ptr es:[di].undoNewer, ax
	mov	word ptr es:[di].undoNewer+2, ax
@@next:
	mov	ax, dx
	or	ax, bx
	je	@@done
	mov	word ptr linkBlock, bx
	mov	word ptr linkBlock+2, dx
	push	dx
	push	bx
	push	dx
	push	bx
	push	ss
	pop	ds
	call	HEAP_MODE_SET_BIT13
	call	LoadEdit
	pop	bx
	pop	es
	mov	ax, es:[bx]
	cmp	ax, SWAPPED_OUT
	jbe	@@done
	mov	es, ax
	sub	di, di
	mov	ax, word ptr es:[di].undoNewer
	mov	dx, word ptr es:[di].undoNewer+2
	mov	word ptr newBlock, ax
	mov	word ptr newBlock+2, dx
	mov	dx, word ptr linkBlock+2
	mov	bx, word ptr linkBlock
	push	cs
	call	near ptr FreeBlock
	call	LoadEdit
	cmp	undoBlocks, 0
	je	@@following
	dec	undoBlocks
@@following:
	mov	bx, word ptr newBlock
	mov	dx, word ptr newBlock+2
	jmp	@@next
@@done:
	call	ReadUndo
	ret
CutNewer	endp

; newBlock = the oldest block, taken out of the chain and cleared
ReuseOldest	proc	near
	mov	ax, word ptr undoOldest
	mov	dx, word ptr undoOldest+2
	mov	word ptr newBlock, ax
	mov	word ptr newBlock+2, dx
	mov	word ptr undoNow, ax
	mov	word ptr undoNow+2, dx
	call	ReadUndo
	mov	di, bx
	sub	di, undoOffset
	mov	ax, word ptr es:[di].undoNewer
	mov	dx, word ptr es:[di].undoNewer+2
	mov	word ptr undoOldest, ax
	mov	word ptr undoOldest+2, dx
	mov	word ptr undoNow, ax
	mov	word ptr undoNow+2, dx
	mov	cx, UNDO_SIZE
	sub	ax, ax
	shr	cx, 1
	rep stosw
	call	ReadUndo
	mov	di, bx
	sub	di, undoOffset
	sub	ax, ax
	mov	word ptr es:[di].undoOlder, ax
	mov	word ptr es:[di].undoOlder+2, ax
	mov	ax, word ptr linkBlock
	mov	dx, word ptr linkBlock+2
	mov	word ptr undoNow, ax
	mov	word ptr undoNow+2, dx
	ret
ReuseOldest	endp

; a new block behind the present one. It becomes the present one
AddUndoBlock	proc	near
	mov	undoOffset, FIRST_UNDO
	mov	ax, word ptr undoNow
	mov	word ptr linkBlock, ax
	mov	ax, word ptr undoNow+2
	mov	word ptr linkBlock+2, ax
	cmp	undoBlocks, MAX_BLOCKS
	jae	@@full
	push	cs
	call	near ptr NewBlock
	call	LoadEdit
	jb	@@full
	inc	undoBlocks
	mov	word ptr newBlock, ax
	mov	word ptr newBlock+2, dx
	jmp	@@link
@@full:
	call	ReuseOldest
@@link:
	cmp	word ptr linkBlock+2, 0
	je	@@linked
	call	ReadUndo
	mov	ax, word ptr newBlock
	mov	dx, word ptr newBlock+2
	jb	@@linked
	mov	di, bx
	sub	di, undoOffset
	mov	word ptr es:[di].undoNewer, ax
	mov	word ptr es:[di].undoNewer+2, dx
@@linked:
	cmp	word ptr undoOldest+2, 0
	jne	@@notFirst
	mov	word ptr undoOldest, ax
	mov	word ptr undoOldest+2, dx
@@notFirst:
	mov	word ptr undoNow, ax
	mov	word ptr undoNow+2, dx
	call	ReadUndo
	mov	di, bx
	sub	di, undoOffset
	mov	ax, word ptr linkBlock
	mov	word ptr es:[di].undoOlder, ax
	mov	ax, word ptr linkBlock+2
	mov	word ptr es:[di].undoOlder+2, ax
	ret
AddUndoBlock	endp

; makes room for a record behind the present one. ES:BX = the record, all zero. What was undone cannot be done
; again after this
NewUndo	proc	near
	cmp	word ptr undoNow+2, 0
	je	@@newBlock
	mov	bx, undoOffset
	cmp	bx, LAST_UNDO-size UNDO
	ja	@@newBlock
	mov	ax, 8
	cmp	bx, ax			; before the first record of the block
	jae	@@following
	mov	undoOffset, ax
	call	ReadUndo
	jb	@@newBlock
	call	CutNewer
	jmp	@@clear
@@following:
	call	ReadUndo
	jb	@@newBlock
	call	CutNewer
	add	bx, 5
	mov	undoOffset, bx
	jmp	@@clear
@@newBlock:
	call	AddUndoBlock
@@clear:
	and	status, low (not UNDOING)
	sub	ax, ax
	mov	undoneKind, ah
	mov	undoneChar, ah
	mov	undoneColumn, ax
	mov	undoneLine, ax
	mov	es:[bx].undoChar, ah
	mov	word ptr es:[bx].undoColumn, ax
	mov	es:[bx].undoLine, ax
	ret
NewUndo	endp

; goes one record backwards. Carry: there is no older one
PreviousUndo	proc	near
	call	ReadUndo
	jb	@@leave
	mov	ax, undoOffset
	cmp	ax, 8
	jb	@@none
	cmp	ax, 0dh
	jae	@@back
	mov	cx, word ptr undoOldest	; is it the oldest block?
	cmp	cx, word ptr undoNow
	jne	@@previousBlock
	mov	cx, word ptr undoOldest+2
	cmp	cx, word ptr undoNow+2
	jne	@@previousBlock
@@back:
	sub	ax, 5
	mov	undoOffset, ax
	clc
	jmp	@@leave
@@previousBlock:
	sub	bx, undoOffset
	les	bx, es:[bx].undoOlder
	mov	ax, es
	mov	word ptr undoNow, bx
	mov	word ptr undoNow+2, ax
	mov	undoOffset, LAST_UNDO
; the caller goes on with the record it had
	mov	ah, undoneKind
	mov	al, undoneChar
	push	ax
	push	undoneColumn
	push	undoneLine
	call	ReadUndo
	pop	undoneLine
	pop	undoneColumn
	pop	ax
	mov	undoneKind, ah
	mov	undoneChar, al
	jmp	@@leave
@@none:
	stc
@@leave:
	ret
PreviousUndo	endp

; frees all records
ClearUndo	proc	far
	EDITPROC	1ch
	and	status, low (not (UNDO_READ or UNDOING))
	les	bx, undoOldest
	mov	ax, es
	test	ax, ax
	je	@@leave
	push	bx
	push	ax
	mov	word ptr undoNow, bx
	mov	word ptr undoNow+2, ax
	mov	undoOffset, LAST_UNDO
	call	ReadUndo
	call	CutNewer
	pop	dx
	pop	bx
	mov	ax, bx
	or	ax, dx
	je	@@clear
	push	cs
	call	near ptr FreeBlock
	call	LoadEdit
@@clear:
	sub	ax, ax
	mov	undoBlocks, al
	mov	word ptr undoOldest, ax
	mov	word ptr undoOldest+2, ax
	mov	word ptr undoNow, ax
	mov	word ptr undoNow+2, ax
	mov	undoOffset, ax
@@leave:
	LEAVEPROC
ClearUndo	endp

; UNDO_PLACE: the cursor goes back, and the record gets the place where it was
SwapPlace	proc	near
	mov	ax, undoneColumn
	mov	dx, undoneLine
	xchg	win.line, dx
	xchg	win.column, ax
	and	ah, UNDO_COLUMN
	or	ah, undoneKind
	mov	word ptr es:[bx].undoColumn, ax
	mov	es:[bx].undoLine, dx
	call	ShowPlace
	call	LoadEdit
	ret
SwapPlace	endp

; writes the place of the cursor. Keeps the registers but ES
NotePlace	proc	far
	EDITPROC	1ch
	test	win.options, NO_UNDO
	jne	@@leave
	push	di
	push	si
	push	ax
	push	bx
	push	cx
	push	dx
	call	NewUndo
	jb	@@full
	mov	ax, win.column
	and	ah, UNDO_COLUMN
	or	ah, UNDO_PLACE
	mov	word ptr es:[bx].undoColumn, ax
	mov	ax, win.line
	mov	es:[bx].undoLine, ax
@@full:
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	si
	pop	di
@@leave:
	LEAVEPROC
NotePlace	endp

; before the character at ES:BX goes; ES:DI = its line. Behind the line it is the end of the line that goes
NoteDelete	proc	far
	EDITPROC	1ch
	test	win.options, NO_UNDO
	jne	@@leave
	push	di
	push	si
	push	ax
	push	bx
	push	cx
	push	dx
	mov	al, byte ptr es:[bx].lineLength
	mov	cx, bx
	sub	cx, di
	sub	cx, 4
	mov	noteColumn, cx
	cmp	cx, es:[di].lineLength
	jle	@@inLine
	mov	al, 13
@@inLine:
	mov	noteChar, al
	call	NewUndo
	jb	@@full
	mov	ax, noteColumn
	and	ah, UNDO_COLUMN
	or	ah, UNDO_DELETED
	mov	word ptr es:[bx].undoColumn, ax
	mov	ax, win.line
	mov	es:[bx].undoLine, ax
	mov	al, noteChar
	mov	es:[bx].undoChar, al
@@full:
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	si
	pop	di
@@leave:
	LEAVEPROC
NoteDelete	endp

; the last record was of DeleteChar, but the cursor stood behind the character
NoteBackspace	proc	far
	EDITPROC	1ch
	test	win.options, NO_UNDO
	jne	@@leave
	call	ReadUndo
	test	undoneKind, UNDO_DELETED
	je	@@leave
	and	es:[bx].undoKind, low (not UNDO_DELETED)
	or	es:[bx].undoKind, UNDO_BACKSPACED
@@leave:
	LEAVEPROC
NoteBackspace	endp

; the character in key was inserted at ES:SI; ES:DI = its line
NoteInsert	proc	far
	EDITPROC	1ch
	test	win.options, NO_UNDO
	jne	@@leave
	push	di
	push	si
	push	ax
	push	bx
	push	cx
	push	dx
	mov	cx, si
	sub	cx, di
	sub	cx, 4
	mov	noteColumn, cx
	call	NewUndo
	jb	@@full
	mov	ax, noteColumn
	and	ah, UNDO_COLUMN
	or	ah, UNDO_INSERTED
	mov	word ptr es:[bx].undoColumn, ax
	mov	ax, win.line
	mov	es:[bx].undoLine, ax
	mov	al, byte ptr key
	mov	es:[bx].undoChar, al
@@full:
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	si
	pop	di
@@leave:
	LEAVEPROC
NoteInsert	endp

; before the character at ES:BX is replaced by another; ES:DI = its line
NoteReplace	proc	far
	EDITPROC	1ch
	test	win.options, NO_UNDO
	jne	@@leave
	push	di
	push	si
	push	ax
	push	bx
	push	cx
	push	dx
	mov	al, es:[bx]
	mov	noteChar, al
	mov	cx, bx
	sub	cx, di
	sub	cx, 4
	mov	noteColumn, cx
	call	NewUndo
	jb	@@full
	mov	ax, noteColumn
	and	ah, UNDO_COLUMN
	or	ah, UNDO_REPLACED
	mov	word ptr es:[bx].undoColumn, ax
	mov	ax, win.line
	mov	es:[bx].undoLine, ax
	mov	al, noteChar
	mov	es:[bx].undoChar, al
@@full:
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	si
	pop	di
@@leave:
	LEAVEPROC
NoteReplace	endp

; two records with the begin and the end of the block
AddBlockPlace	proc	near
	call	NewUndo
	jb	@@leave
	mov	ax, win.blockColumn
	and	ah, UNDO_COLUMN
	or	ah, UNDO_BLOCK_BEGIN
	mov	word ptr es:[bx].undoColumn, ax
	mov	ax, win.blockLine
	mov	es:[bx].undoLine, ax
	call	NewUndo
	jb	@@leave
	mov	ax, win.endColumn
	and	ah, UNDO_COLUMN
	or	ah, UNDO_BLOCK_END
	mov	word ptr es:[bx].undoColumn, ax
	mov	ax, win.endLine
	mov	es:[bx].undoLine, ax
@@leave:
	ret
AddBlockPlace	endp

; writes where the block is. Keeps the registers but ES
NoteBlock	proc	far
	EDITPROC	1ch
	test	win.options, NO_UNDO
	jne	@@leave
	push	di
	push	si
	push	ax
	push	bx
	push	cx
	push	dx
	call	BlockNotEmptyFar
	call	LoadEdit
	je	@@none
	call	AddBlockPlace
@@none:
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	si
	pop	di
@@leave:
	LEAVEPROC
NoteBlock	endp

; the block was copied to where it is now
NoteCopy	proc	far
	EDITPROC	1ch
	test	win.options, NO_UNDO
	jne	@@leave
	call	BlockNotEmptyFar
	call	LoadEdit
	je	@@leave
	call	NewUndo
	jb	@@leave
	mov	ax, win.blockColumn
	and	ah, UNDO_COLUMN
	or	ah, UNDO_COPIED
	mov	word ptr es:[bx].undoColumn, ax
	mov	ax, win.blockLine
	mov	es:[bx].undoLine, ax
	call	NewUndo
	jb	@@leave
	mov	ax, win.endColumn
	and	ah, UNDO_COLUMN
	or	ah, UNDO_BLOCK_END
	mov	word ptr es:[bx].undoColumn, ax
	mov	ax, win.endLine
	mov	es:[bx].undoLine, ax
@@leave:
	LEAVEPROC
NoteCopy	endp

; before the block is moved to tempLine and tempColumn. The record has the place where it begins, or, when it
; comes from above the new place, where it ends
NoteMove	proc	far
	EDITPROC	1ch
	test	win.options, NO_UNDO
	jne	@@leave
	call	BlockNotEmptyFar
	call	LoadEdit
	je	@@leave
	call	AddBlockPlace
	call	NewUndo
	jb	@@leave
	mov	ax, win.blockColumn
	mov	dx, win.blockLine
	cmp	dx, win.tempLine
	jb	@@fromBelow
	mov	dx, win.endLine
	jne	@@fromBelow
	cmp	ax, win.tempColumn
	jle	@@fromBelow
	mov	ax, win.endColumn
@@fromBelow:
	and	ah, UNDO_COLUMN
	or	ah, UNDO_MOVED
; not used: DX has the line
	mov	word ptr es:[bx].undoColumn, ax
	mov	ax, win.blockLine
	mov	es:[bx].undoLine, dx
@@leave:
	LEAVEPROC
NoteMove	endp

; Takes the present TEXT out of the list. The block stays, and its first words, which had the place of a line,
; now have textEnd and textLines
TakeTextOut	proc	near
	push	cs
	call	near ptr LoadText
	mov	bx, current
	mov	ax, [bx].textEnd
	mov	es:[nearOffset], ax
	mov	ax, [bx].textLines
	mov	es:[nearLines], ax
	push	ds
	pop	es
	mov	di, current
	lea	si, [di+size TEXT]
	mov	cx, textsEnd
	sub	cx, si
	shr	cx, 1
	cld
	rep movsw
	mov	textsEnd, di
	ret
TakeTextOut	endp

; ReDo of UNDO_CUT: takes the text out once more. Before the first of several the text is split where the block
; begins and ends
CutAgain	proc	near
	cmp	textsDone, 0
	jne	@@split
	call	DoMoveToBlockBeg
	call	PackTexts
	call	DivideText
	jb	@@leave
	call	DoMoveToBlockEnd
	call	DivideText
	jb	@@leave
	call	DoMoveToBlockBeg
	call	LoadEdit
	mov	ax, win.blockLine
	mov	win.endLine, ax
@@split:
	inc	textsDone
	mov	bx, current
	les	si, [bx].textBlock
	push	es
	push	si
	call	TakeTextOut
	call	ReadUndo
	pop	ax
	pop	dx
	jb	@@leave
	mov	es:[bx].undoColumn, al
	mov	es:[bx].undoChar, ah
	mov	es:[bx].undoLine, dx
@@leave:
	ret
CutAgain	endp

; UnDo of UNDO_PUT, in the same way
TakeBack	proc	near
	cmp	textsDone, 0
	jne	@@split
	call	DoMoveToBlockBeg
	call	PackTexts
	call	DivideText
	jb	@@leave
	call	DoMoveToBlockEnd
	call	DivideText
	jb	@@leave
	call	DoMoveToBlockBeg
	call	LoadEdit
	mov	ax, win.blockLine
	mov	win.endLine, ax
@@split:
	inc	textsDone
	mov	bx, current
	les	si, [bx].textBlock
	push	es
	push	si
	call	TakeTextOut
	call	ReadUndo
	pop	ax
	pop	dx
	jb	@@leave
	mov	es:[bx].undoColumn, al
	mov	es:[bx].undoChar, ah
	mov	es:[bx].undoLine, dx
@@leave:
	ret
TakeBack	endp

; Texts were put in from blockLine to endLine: a record for each TEXT there
NotePut	proc	far
	EDITPROC	1ch
	test	win.options, NO_UNDO
	jne	@@leave
	call	DoMoveToBlockBeg
	call	LoadEdit
	mov	ax, win.line
	mov	bx, current
@@next:
	cmp	ax, win.endLine
	jae	@@leave
	cmp	bx, textsEnd
	jae	@@leave
	les	si, [bx].textBlock
	add	ax, [bx].textLines	; the line behind this TEXT
	add	bx, size TEXT
	push	ax
	push	bx
	push	es
	push	si
	call	NewUndo
	jb	@@full
	pop	ax
	mov	cl, ah
	mov	ah, UNDO_PUT
	mov	word ptr es:[bx].undoColumn, ax
	mov	es:[bx].undoChar, cl
	pop	ax
	mov	es:[bx].undoLine, ax
	pop	bx
	pop	ax
	jmp	@@next
@@full:
	add	sp, 4*2			; what was pushed for this record and the next round
@@leave:
	LEAVEPROC
NotePut	endp

; takes the present TEXT, all of which is in the block, out of the list, and writes a record with its block
CutText	proc	far
	EDITPROC	1ch
	call	ReleaseText
	call	LoadEdit
	mov	bx, current
	les	si, [bx].textBlock
	push	es
	push	si
	call	TakeTextOut
	test	win.options, NO_UNDO
	jne	@@leave
	call	NewUndo
	jb	@@leave
	pop	ax
	mov	cl, ah
	mov	ah, UNDO_CUT
	mov	word ptr es:[bx].undoColumn, ax
	mov	es:[bx].undoChar, cl
	pop	ax
	mov	es:[bx].undoLine, ax
; with NO_UNDO, or without room for the record, nothing has the block any more: it is lost until the IDE ends
@@leave:
	LEAVEPROC
CutText	endp

; The text is changed from now on. Writes a record if it was not
MarkBufModified	proc	far
	EDITPROC	1ch
	or	status, MODIFIED_NOW
	test	status, MODIFIED
	jne	@@leave
	or	status, MODIFIED
	test	win.options, NO_UNDO
	jne	@@leave
	push	di
	push	si
	push	ax
	push	bx
	push	cx
	push	dx
	call	NewUndo
	jb	@@full
	mov	ah, UNDO_CHANGED
	sub	al, al
	mov	word ptr es:[bx].undoColumn, ax
@@full:
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	si
	pop	di
@@leave:
	LEAVEPROC
MarkBufModified	endp

; The text was saved. Writes a record, and makes all older ones of this kind void: undo cannot come back to the
; text as it was saved at that time
MarkBufUnModified	proc	far
	EDITPROC	1ch
	or	status, MODIFIED_NOW
	test	status, MODIFIED
	je	@@leave
	and	status, low (not MODIFIED)
	test	win.options, NO_UNDO
	jne	@@leave
	push	di
	push	si
	push	ax
	push	bx
	push	cx
	push	dx
	call	NewUndo
	jb	@@full
	mov	ah, UNDO_SAVED
	sub	al, al
	mov	word ptr es:[bx].undoColumn, ax
	call	PreviousUndo
	jb	@@forward
@@next:
	call	PreviousUndo
	jb	@@forward
	mov	ah, es:[bx].undoKind
	and	ah, UNDO_VOID
	cmp	ah, UNDO_SAVED
	je	@@void
	cmp	ah, UNDO_CHANGED
	jne	@@next
@@void:
	and	es:[bx].undoKind, UNDO_COLUMN
	or	es:[bx].undoKind, UNDO_VOID
	jmp	@@next
@@forward:
	call	NextUndo
	jae	@@forward
@@full:
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	si
	pop	di
@@leave:
	LEAVEPROC
MarkBufUnModified	endp

SetUnmodified	proc	near
	or	status, MODIFIED_NOW
	and	status, low (not MODIFIED)
	ret
SetUnmodified	endp

SetModified	proc	near
	or	status, MODIFIED or MODIFIED_NOW
	ret
SetModified	endp

; UNDO_INSERTED: deletes the character; the record becomes UNDO_BACKSPACED
TakeInsertBack	proc	near
; the end of a line is a group of its own
	cmp	undoneChar, 0dh
	jne	@@notEnd
	mov	groupKind, 0
@@notEnd:
	mov	ax, word ptr es:[bx].undoColumn
	and	ah, UNDO_COLUMN
	mov	win.tempColumn, ax
	mov	ax, es:[bx].undoLine
	mov	win.tempLine, ax
	and	es:[bx].undoKind, UNDO_GROUP
	or	es:[bx].undoKind, UNDO_BACKSPACED
	call	DoMoveToTempPos
	call	DoDeleteChar
	call	LoadEdit
	ret
TakeInsertBack	endp

; UNDO_INSERTED_HERE: the same, and the record becomes UNDO_DELETED
TakeInsertHere	proc	near
	call	TakeInsertBack
	call	ReadUndo
	and	es:[bx].undoKind, low (not UNDO_BACKSPACED)
	or	es:[bx].undoKind, UNDO_DELETED
	ret
TakeInsertHere	endp

; UNDO_BACKSPACED: inserts the character; the record becomes UNDO_INSERTED
PutCharBack	proc	near
	mov	ax, word ptr es:[bx].undoColumn
	and	ah, UNDO_COLUMN
	mov	win.tempColumn, ax
	mov	ax, es:[bx].undoLine
	mov	win.tempLine, ax
	and	es:[bx].undoKind, UNDO_GROUP
	or	es:[bx].undoKind, UNDO_INSERTED
	mov	al, es:[bx].undoChar
	mov	byte ptr key, al
	call	DoMoveToTempPos
	call	InsertPlain
	call	LoadEdit
	ret
PutCharBack	endp

; UNDO_DELETED: the same with the cursor before the character; the record becomes UNDO_INSERTED_HERE
PutCharHere	proc	near
	call	PutCharBack
	call	ReadUndo
	and	es:[bx].undoKind, low (not UNDO_INSERTED)
	or	es:[bx].undoKind, UNDO_INSERTED_HERE
	call	DoCursorCharLeft
	ret
PutCharHere	endp

; UNDO_REPLACED: the character of the text and that of the record change places
SwapChar	proc	near
	call	ReadUndo
	jb	@@leave
	mov	ax, undoneColumn
	mov	win.tempColumn, ax
	mov	ax, undoneLine
	mov	win.tempLine, ax
	call	DoMoveToTempPos
	call	FindCursor
	call	LoadText
	jb	@@leave
	mov	al, undoneChar
	xchg	es:[bx], al
	push	ax
	call	ReadUndo
	jb	@@none
	pop	ax
	mov	es:[bx], al
	jmp	@@leave
@@none:
	pop	ax
@@leave:
	ret
SwapChar	endp

SetBlockBegin	proc	near
	mov	ax, undoneColumn
	mov	dx, undoneLine
	mov	win.blockLine, dx
	mov	win.blockColumn, ax
	and	win.options, not HIDE_BLOCK
	ret
SetBlockBegin	endp

SetBlockFinish	proc	near
	mov	ax, undoneColumn
	mov	dx, undoneLine
	mov	win.endLine, dx
	mov	win.endColumn, ax
	and	win.options, not HIDE_BLOCK
	ret
SetBlockFinish	endp

; UnDo of UNDO_COPIED. The record before it has the end of the block
DeleteCopy	proc	near
	mov	ax, undoneColumn
	mov	dx, undoneLine
	mov	win.blockLine, dx
	mov	win.blockColumn, ax
	and	win.options, not HIDE_BLOCK
	call	DoMoveToBlockBeg
	call	DeleteBlock
	call	LoadEdit
	ret
DeleteCopy	endp

CopyAgain	proc	near
	mov	ax, undoneColumn
	mov	dx, undoneLine
	mov	win.tempLine, dx
	mov	win.tempColumn, ax
	and	win.options, not HIDE_BLOCK
	call	DoMoveToTempPos
	call	CopyBlock
	call	LoadEdit
	ret
CopyAgain	endp

; UNDO_MOVED, for UnDo and ReDo: the block goes to the place in the record, which gets the present one
MoveBack	proc	near
	mov	ax, undoneColumn
	mov	dx, undoneLine
	mov	win.tempLine, dx
	mov	win.tempColumn, ax
	mov	ax, win.blockColumn
	mov	dx, win.blockLine
	cmp	dx, undoneLine
	jb	@@fromBelow
	mov	dx, win.endLine
	jne	@@fromBelow
	cmp	ax, undoneColumn
	jle	@@fromBelow
	mov	ax, win.endColumn
@@fromBelow:
	and	ah, UNDO_COLUMN
	or	ah, undoneKind
	mov	word ptr es:[bx].undoColumn, ax
	mov	es:[bx].undoLine, dx
	and	win.options, not HIDE_BLOCK
	call	DoMoveToTempPos
	call	MoveBlock
	call	LoadEdit
	ret
MoveBack	endp

; UnDo of UNDO_CUT: a TEXT for the block in the record goes into the list, at the cursor
PutTextBack	proc	near
	call	DivideText
	mov	ax, 0ah
	call	GrowEdit
	jae	@@room
	push	cs
	call	near ptr LoadText
	jmp	@@leave
@@room:
	call	FindCursorLine
	call	LoadText
	mov	word ptr es:[nearLines], 0
	mov	si, textsEnd
	lea	di, [si+size TEXT]
	mov	textsEnd, di
	mov	cx, si
	sub	cx, current
	je	@@count
	shr	cx, 1
@@count:
	dec	si
	dec	si
	dec	di
	dec	di
	push	ds
	pop	es
	std
	rep movsw
	cld
	inc	si
	inc	si
	mov	ax, undoneColumn
	mov	ah, undoneChar		; the word of the block, as CutText wrote it
	mov	dx, undoneLine
	mov	word ptr [si].textBlock, ax
	mov	word ptr [si].textBlock+2, dx
	push	cs
	call	near ptr LoadText
	mov	bx, current
	mov	ax, es:[nearOffset]
	mov	[bx].textEnd, ax
	mov	ax, es:[nearLines]
	mov	[bx].textLines, ax
	mov	word ptr es:[nearLines], 0
@@leave:
	ret
PutTextBack	endp

; ReDo of UNDO_PUT, the same
PutTextAgain	proc	near
	call	DivideText
	mov	ax, 0ah
	call	GrowEdit
	jae	@@room
	push	cs
	call	near ptr LoadText
	jmp	@@leave
@@room:
	call	FindCursorLine
	call	LoadText
	mov	word ptr es:[nearLines], 0
	push	ds
	pop	es
	mov	si, textsEnd
	lea	di, [si+size TEXT]
	mov	textsEnd, di
	mov	cx, si
	sub	cx, current
	je	@@count
	shr	cx, 1
@@count:
	dec	si
	dec	si
	dec	di
	dec	di
	std
	rep movsw
	cld
	inc	si
	inc	si
	mov	ax, undoneColumn
	mov	ah, undoneChar
	mov	dx, undoneLine
	mov	word ptr [si].textBlock, ax
	mov	word ptr [si].textBlock+2, dx
	push	cs
	call	near ptr LoadText
	mov	bx, current
	mov	ax, es:[nearOffset]
	mov	[bx].textEnd, ax
	mov	ax, es:[nearLines]
	mov	[bx].textLines, ax
	mov	word ptr es:[nearLines], 0
@@leave:
	ret
PutTextAgain	endp

; does the opposite of the present record, whose kind is AH, and goes to the one before
UndoRecord	proc	near
	cmp	ah, UNDO_VOID
	je	@@last
	cmp	ah, UNDO_PLACE
	jne	@@k2
	call	SwapPlace
	jmp	@@last
@@k2:
	cmp	ah, UNDO_INSERTED
	jne	@@k3
	call	TakeInsertBack
	jmp	@@done
@@k3:
	cmp	ah, UNDO_INSERTED_HERE
	jne	@@k4
	call	TakeInsertHere
	jmp	@@done
@@k4:
	cmp	ah, UNDO_DELETED
	jne	@@k5
	call	PutCharHere
	jmp	@@done
@@k5:
	cmp	ah, UNDO_BACKSPACED
	jne	@@k6
	call	PutCharBack
	jmp	@@done
@@k6:
	cmp	ah, UNDO_REPLACED
	jne	@@k7
	call	SwapChar
	jmp	@@done
@@k7:
	cmp	ah, UNDO_BLOCK_BEGIN
	jne	@@k8
	call	SetBlockBegin
	jmp	@@done
@@k8:
	cmp	ah, UNDO_BLOCK_END
	jne	@@k9
	call	SetBlockFinish
	jmp	@@done
@@k9:
	cmp	ah, UNDO_COPIED
	jne	@@k10
	call	DeleteCopy
	jmp	@@done
@@k10:
	cmp	ah, UNDO_MOVED
	jne	@@k11
	call	MoveBack
@@last:
	jmp	@@done
@@k11:
	cmp	ah, UNDO_CUT
	jne	@@k12
	call	PutTextBack
	jmp	@@done
@@k12:
	cmp	ah, UNDO_PUT
	jne	@@k13
	call	TakeBack
	jmp	@@back
@@k13:
	cmp	ah, UNDO_SAVED
	jne	@@k14
	call	SetModified
	jmp	@@done
@@k14:
	cmp	ah, UNDO_CHANGED
	jne	@@done
	call	SetUnmodified
	jmp	@@done
@@done:
	mov	textsDone, 0
@@back:
	call	PreviousUndo
	ret
UndoRecord	endp

; goes to the next record and does it once more
RedoRecord	proc	near
	call	NextUndo
	jb	@@done1
	mov	ah, es:[bx].undoKind
	test	ah, ah
	je	@@done1
	and	ah, low (not UNDO_GROUP)
	cmp	ah, UNDO_VOID
	je	@@done1
	cmp	ah, UNDO_PLACE
	jne	@@k2
	call	SwapPlace
	jmp	@@done1
@@k2:
	cmp	ah, UNDO_DELETED
	jne	@@k3
	call	PutCharHere
	jmp	@@done1
@@k3:
	cmp	ah, UNDO_BACKSPACED
	jne	@@k4
	call	PutCharBack
	jmp	@@done
@@k4:
	cmp	ah, UNDO_INSERTED
	jne	@@k5
	call	TakeInsertBack
	jmp	@@done
@@k5:
	cmp	ah, UNDO_INSERTED_HERE
	jne	@@k6
	call	TakeInsertHere
	jmp	@@done
@@k6:
	cmp	ah, UNDO_REPLACED
	jne	@@k7
	call	SwapChar
	call	DoCursorCharRight
	jmp	@@done
@@k7:
	cmp	ah, UNDO_BLOCK_BEGIN
	jne	@@k8
	call	SetBlockBegin
@@done1:
	jmp	@@done
@@k8:
	cmp	ah, UNDO_BLOCK_END
	jne	@@k9
	call	SetBlockFinish
	jmp	@@done
@@k9:
	cmp	ah, UNDO_COPIED
	jne	@@k10
	call	CopyAgain
	jmp	@@done
@@k10:
	cmp	ah, UNDO_MOVED
	jne	@@k11
	call	MoveBack
	jmp	@@done
@@k11:
	cmp	ah, UNDO_CUT
	jne	@@k12
	call	CutAgain
	jmp	@@leave
@@k12:
	cmp	ah, UNDO_PUT
	jne	@@k13
	call	PutTextAgain
	jmp	@@done
@@k13:
	cmp	ah, UNDO_SAVED
	jne	@@k14
	call	SetUnmodified
	jmp	@@done
@@k14:
	cmp	ah, UNDO_CHANGED
	jne	@@done
	call	SetModified
	jmp	@@done
@@done:
	mov	textsDone, 0
@@leave:
	ret
RedoRecord	endp

; takes the last command back; with GROUP_UNDO also those before it, as long as they did the same
UnDo	proc	far
	EDITPROC	1ch
	mov	textsDone, 0
	call	ReadUndo
	jb	@@leave
	mov	ah, undoneKind
	test	ah, ah
	je	@@leave
	push	win.options
	or	win.options, NO_UNDO or KEEP_PLACES
	and	win.options, not (OPTIMAL_FILL or REPLACE_BLOCK)
	test	ah, UNDO_GROUP		; the block must not be hidden or replaced meanwhile
	jne	@@group
	call	UndoRecord
	jmp	@@done
@@group:
	and	ah, low (not UNDO_GROUP)
	mov	groupKind, 0
	test	win.options, GROUP_UNDO
	je	@@next
	mov	groupKind, ah
	jmp	@@next
@@another:
	and	ah, low (not UNDO_GROUP)
	mov	undoneKind, ah
	and	es:[bx].undoKind, ah
@@next:
	call	UndoRecord
	call	ReadUndo
	jb	@@done
	mov	ah, undoneKind
	and	ah, low (not UNDO_GROUP)
	cmp	ah, groupKind
	je	@@another
	mov	groupKind, 0
	test	undoneKind, UNDO_GROUP
	je	@@next
; the block may be hidden or shown now; the other options are as before
@@done:
	push	cs
	call	near ptr LoadEdit
	and	win.options, 8
	pop	ax
	and	ax, 0fff7h
	or	win.options, ax
	or	status, UNDOING
	or	win.redraw, DRAW_ALL or JOIN_TEXTS
@@leave:
	LEAVEPROC
UnDo	endp

; the next record begins a new group
EndUndoGroup	proc	far
	EDITPROC	1ch
	call	ReadUndo
	jb	@@leave
	cmp	undoneKind, 0
	je	@@leave
	or	es:[bx].undoKind, UNDO_GROUP
@@leave:
	LEAVEPROC
EndUndoGroup	endp

; does again what UnDo took back
ReDo	proc	far
	EDITPROC	1ch
	push	win.options
	or	win.options, NO_UNDO or KEEP_PLACES
	and	win.options, not (OPTIMAL_FILL or REPLACE_BLOCK)
	mov	textsDone, 0
@@next:
	call	RedoRecord
	call	ReadUndo
	jb	@@end
	mov	ah, undoneKind
	test	ah, UNDO_GROUP
	jne	@@group
	test	ah, ah
	jne	@@next
@@end:
	and	status, low (not UNDOING)
	jmp	@@done
; it has read the first record of the next group, unless there is no more
@@group:
	call	NextUndo
	jb	@@end
	call	PreviousUndo
@@done:
	and	win.options, 8
	pop	ax
	and	ax, 0fff7h
	or	win.options, ax
	or	win.redraw, DRAW_ALL or JOIN_TEXTS
	LEAVEPROC
ReDo	endp

EDITRES_TEXT	ends
	end
