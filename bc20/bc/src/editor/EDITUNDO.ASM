; /* target: seg111 */
; /* place: EDITRES_TEXT seg111:019D */
; /* opts: /ml /m3 */
; /* in 3.0: 74 at 01E7 */
; EDITUNDO.ASM: undo and redo.
;
; Each change of the text writes a record of 5 bytes: a character, a word with the column in its low 10 bits and
; the kind above them (UNDO_), and the line. The records lie in up to MAX_BLOCKS blocks of the heap, linked both
; ways; when these are full the oldest block is used again. undoNow and undoOffset are the place of the present
; record. What lies behind it was undone and can be done again, until a new record is written.
;
; MCMD_UNDO reads backwards and does the opposite of each record, MCMD_REDO reads forwards. Most records are
; turned into their opposite then, so that the same procedures serve for both. The records of one command are a
; group: the first record of the next group has the bit UNDO_GROUP.
;
; A deleted block is not copied: its TEXTs are taken out of the list, and the record has the word of the block in
; the place of the character, the column and the line.

	locals
	include EDIT.INC

ifdef	TC101
; In 1.01 there is no undo, only MCMD_RESTORE_LINE: EK_KEEP_LINE takes a copy of the line of the cursor before it is
; changed, and restoreColumn to restoreEndLine are the place of what was made of it. These move with the text as the
; other PLACES do, so the user can insert lines in it, and the command deletes all of them for the one that was there.

	extrn	EK_FIND_A_LINE:far, EK_FIND_CURSOR_LINE:far, EK_INSERT_BLANK:far
	extrn	EK_KEEP_CURRENT_SEGMENT:far, EK_LOAD_EDIT:far, EK_LOAD_SEGMENT:far
	extrn	EK_UNLOCK_THIS_SEGMENT:far, DROPBLOCK:far, HEAP_MODE_SET_BIT5:far
	extrn	KEEPNODEINMEMORY:far, TAKEEDITMEMORY:far

EDIT1_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT1_TEXT, ds:nothing, ss:DGROUP
	public	EK_KEEP_LINE

; copies the line of the cursor for MCMD_RESTORE_LINE, unless the cursor is still in the one that it has. The copy
; ends with a CR when there is a line after it. Keeps the registers
EK_KEEP_LINE	proc	far
	EDITPROC
	test	ds:win.options, NO_UNDO
	je	@@wanted
	jmp	@@leave
@@wanted:
	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	mov	ax, ds:win.line
	mov	bx, ds:win.column
	cmp	ax, ds:win.restoreLine
	jb	@@newLine
	ja	@@checkEnd
	cmp	bx, ds:win.restoreColumn
	jb	@@newLine
@@checkEnd:
	cmp	ax, ds:win.restoreEndLine
	ja	@@newLine
	jb	@@same
	cmp	bx, ds:win.restoreEndColumn
	jae	@@newLine
@@same:
	jmp	@@done
@@jumpForget:
	jmp	@@forget
@@newLine:
	call	EK_CLEAR_UNDO
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	jb	@@empty
	cmp	bx, dx
	je	@@empty
	mov	cx, es:[bx].lineLength
	push	cx
	mov	ax, ds:win.line
	inc	ax
	call	EK_FIND_A_LINE
	call	EK_LOAD_EDIT
	pop	cx
	jb	@@haveLength
	cmp	bx, dx
	je	@@haveLength
	inc	cx			; the CR
@@haveLength:
	test	cx, cx
	jl	@@jumpForget
	mov	ds:win.restoreLength, cx
	push	cx
	mov	ax, ds:win.line
	call	EK_FIND_A_LINE
	call	EK_KEEP_CURRENT_SEGMENT
	call	EK_LOAD_EDIT
	pop	cx
	test	cx, cx
	jne	@@copy
@@empty:
	sub	ax, ax
	mov	ds:win.restoreLength, ax
	call	EK_UNLOCK_THIS_SEGMENT
	call	EK_LOAD_EDIT
	jmp	@@setPlace
@@copy:
	push	cx
	push	ss
	pop	ds
	call	TAKEEDITMEMORY
	mov	bx, ax
	or	bx, dx
	jne	@@haveBlock
@@noMemory:
	call	EK_UNLOCK_THIS_SEGMENT
	jmp	@@forget
@@haveBlock:
	push	dx
	push	ax
	push	dx
	push	ax
	push	ss
	pop	ds
	call	KEEPNODEINMEMORY
	call	EK_LOAD_EDIT
	pop	di
	pop	dx
	mov	word ptr ds:win.restoreText, di
	mov	word ptr ds:win.restoreText+2, dx
	mov	es, dx
	JUMP_ABSENT	<word ptr es:[di]>, @@noMemory, direct
@@setPlace:
	mov	ax, 1
	mov	ds:win.restoreColumn, ax
	mov	ds:win.restoreEndColumn, ax
	mov	ax, ds:win.line
	mov	ds:win.restoreLine, ax
	inc	ax
	mov	ds:win.restoreEndLine, ax
	dec	ax
	call	EK_FIND_A_LINE
	call	EK_LOAD_SEGMENT
	jb	@@done
	mov	cx, es:[bx].lineLength
	mov	ax, ds:win.restoreLength
	test	ax, ax
	je	@@done
	sub	ax, cx			; 1 with the CR
	push	ds
	push	ax
	push	es
	lea	si, [bx].lineText
	les	di, ds:win.restoreText
	mov	es, es:[di]
	sub	di, di
	pop	ds
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	ax
	test	ax, ax
	je	@@copied
	mov	al, 13
	stosb
@@copied:
	pop	ds
	push	word ptr ds:win.restoreText+2
	push	word ptr ds:win.restoreText
	push	ss
	pop	ds
	call	HEAP_MODE_SET_BIT5
	call	EK_UNLOCK_THIS_SEGMENT
	jmp	@@done
@@forget:
	call	EK_CLEAR_UNDO
@@done:
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
@@leave:
	LEAVEPROC
EK_KEEP_LINE	endp

EDIT1_TEXT	ends

EDITRES_TEXT	segment	byte public 'code'
	assume	cs:EDITRES_TEXT, ds:nothing, ss:DGROUP
	public	EK_CLEAR_UNDO

; forgets the line that EK_KEEP_LINE has copied
EK_CLEAR_UNDO	proc	far
	EDITPROC
	test	ds:win.options, NO_UNDO
	jne	@@leave
	mov	bx, word ptr ds:win.restoreText
	mov	dx, word ptr ds:win.restoreText+2
	mov	ax, bx
	or	ax, dx
	je	@@freed
	push	dx
	push	bx
	push	ss
	pop	ds
	call	DROPBLOCK
	call	EK_LOAD_EDIT
	xor	ax, ax
	mov	word ptr ds:win.restoreText, ax
	mov	word ptr ds:win.restoreText+2, ax
@@freed:
	mov	ds:win.restoreLine, ax
	mov	ds:win.restoreEndLine, ax
	dec	ax
	mov	ds:win.restoreColumn, ax
	mov	ds:win.restoreEndColumn, ax
	mov	ds:win.restoreLength, ax
@@leave:
	LEAVEPROC
EK_CLEAR_UNDO	endp

EDITRES_TEXT	ends

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
	extrn	EK_FIX_SCREEN_POS:far, MCMD_DELETE_BLOCK:far, MCMD_MOVE_TO_BLOCK_BEG:far
	public	MCMD_RESTORE_LINE

; command: the line as it was before the user began to change it. The marks of the block stay where they are
MCMD_RESTORE_LINE	proc	far
	EDITPROC
	mov	ax, ds:win.blockColumn
	mov	ds:win.tempColumn, ax
	mov	ax, ds:win.blockLine
	mov	ds:win.tempLine, ax
	mov	ax, ds:win.endColumn
	mov	ds:win.savedColumn, ax
	mov	ax, ds:win.endLine
	mov	ds:win.savedLine, ax
	mov	ax, ds:win.restoreLength
	test	ax, ax
	jl	@@nothing
	mov	ax, ds:win.restoreColumn
	test	ax, ax
	jle	@@nothing
	mov	ds:win.blockColumn, ax
	mov	ax, ds:win.restoreLine
	test	ax, ax
	jne	@@haveLine
@@nothing:
	jmp	@@done
@@haveLine:
	mov	ds:win.blockLine, ax
	mov	ax, ds:win.restoreEndColumn
	mov	ds:win.endColumn, ax
	mov	ax, ds:win.restoreEndLine
	mov	ds:win.endLine, ax
	call	MCMD_MOVE_TO_BLOCK_BEG
	call	EK_LOAD_EDIT
	push	ds:win.options
	or	ds:win.options, NO_UNDO		; EK_CLEAR_UNDO and EK_KEEP_LINE leave the copy alone
	and	ds:win.options, not HIDE_BLOCK
	call	MCMD_DELETE_BLOCK
	call	EK_LOAD_EDIT
	mov	cx, ds:win.restoreLength
	jcxz	@@inserted
	push	cx
	call	EK_KEEP_CURRENT_SEGMENT
	call	EK_LOAD_EDIT
	push	word ptr ds:win.restoreText+2
	push	word ptr ds:win.restoreText
	push	ss
	pop	ds
	call	KEEPNODEINMEMORY
	call	EK_LOAD_EDIT
	sub	si, si
	pop	cx
@@next:
	les	bx, ds:win.restoreText
	JUMP_ABSENT	<word ptr es:[bx]>, @@unlock, direct
	mov	es, es:[bx]
	mov	al, es:[si]
	inc	si
	mov	byte ptr ds:key, al
	push	si
	push	cx
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	pop	cx
	pop	si
	loop	@@next
@@unlock:
	call	EK_UNLOCK_THIS_SEGMENT
@@inserted:
	call	MCMD_MOVE_TO_BLOCK_BEG
	call	EK_FIX_SCREEN_POS
	call	EK_LOAD_EDIT
	and	ds:win.options, not NO_UNDO
	call	EK_CLEAR_UNDO
	call	EK_LOAD_EDIT
	pop	ds:win.options
@@done:
	mov	ax, ds:win.tempColumn
	mov	ds:win.blockColumn, ax
	mov	ax, ds:win.tempLine
	mov	ds:win.blockLine, ax
	mov	ax, ds:win.savedColumn
	mov	ds:win.endColumn, ax
	mov	ax, ds:win.savedLine
	mov	ds:win.endLine, ax
	LEAVEPROC
MCMD_RESTORE_LINE	endp

EDIT2_TEXT	ends

else
	extrn	EK_BLOCK_NOT_EMPTY:far, EK_CURSOR_CHAR_LEFT:far, EK_CURSOR_CHAR_RIGHT:far
	extrn	EK_DELETE_CHARACTER:far, EK_DIVIDE_SEGMENT:far, EK_FIND_CURSOR:far
	extrn	EK_FIND_CURSOR_LINE:far, EK_FIX_SCREEN_POS:far, EK_GROW_BUFFER:far
	extrn	EK_INSERT_LITERAL:far, EK_LOAD_EDIT:far, EK_LOAD_SEGMENT:far
	extrn	EK_MOVE_TO_BLOCK_BEG:far, EK_MOVE_TO_BLOCK_END:far, EK_MOVE_TO_TEMP_POS:far
	extrn	EK_PACK_SEGMENTS:far, EK_UNLOCK_THIS_SEGMENT:far, HEAP_MODE_SET_BIT13:far
	extrn	MCMD_COPY_BLOCK:far, MCMD_DELETE_BLOCK:far, MCMD_MOVE_BLOCK:far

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
LAST_UNDO	equ	FIRST_UNDO+((UNDO_SIZE-FIRST_UNDO)/size UNDO-1)*size UNDO		; the last one that fits into a block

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
ifdef	BC30
ownerKind	equ	byte ptr [bp-1eh]	; for CutNewer: the kind of the forgotten records that own a block
UNDO_ROOM	equ	1eh
else
UNDO_ROOM	equ	1ch
endif

EDITRES_TEXT	segment	byte public 'code'
	assume	cs:EDITRES_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
	extrn	EK_FREE_BLOCK:far, EK_NEW_BLOCK:far
	public	EK_CLEAR_UNDO, EK_CUT_TEXT, EK_END_UNDO_GROUP, EK_NOTE_BACKSPACE, EK_NOTE_BLOCK
	public	EK_NOTE_COPY, EK_NOTE_DELETE, EK_NOTE_INSERT, EK_NOTE_MOVE, EK_NOTE_PLACE
	public	EK_NOTE_PUT, EK_NOTE_REPLACE, MCMD_MARK_BUF_MODIFIED, MCMD_MARK_BUF_UNMODIFIED
	public	MCMD_REDO, MCMD_UNDO

; takes the present record apart. ES:BX = the record. Carry: there is none, and undoneKind is 0
ReadUndo	proc	near
	and	ds:status, low (not UNDO_READ)
	sub	ax, ax
	mov	undoneKind, ah
	mov	undoneChar, ah
	mov	undoneColumn, ax
	mov	undoneLine, ax
	cmp	ds:undoOffset, FIRST_UNDO
	jb	@@none
	les	bx, ds:undoNow
	mov	ax, es
	test	ax, ax
	jne	@@read
@@none:
	stc
	jmp	@@leave
@@read:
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
ifdef	BC30
	JUMP_ABSENT	<word ptr es:[bx]>, @@none
@@loaded:
	mov	ax, es:[bx]
else
	mov	ax, es:[bx]
	cmp	ax, SWAPPED_OUT
	jbe	@@swappedOut
@@loaded:
endif
	mov	bx, ds:undoOffset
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
	or	ds:status, UNDO_READ
ifndef	BC30
	clc
	jmp	@@leave
@@swappedOut:
endif
	clc				; in 2.0 not an error for the caller. The heap has just read the block, so it does not happen
@@leave:
	ret
ReadUndo	endp

; goes one record forwards. Carry: there is no newer one, and undo is at its end
NextUndo	proc	near
	cmp	word ptr ds:undoNow+2, 0
	je	@@none
	mov	ax, ds:undoOffset
	add	ax, size UNDO
	cmp	ax, LAST_UNDO
	ja	@@nextBlock
	mov	ds:undoOffset, ax
	call	ReadUndo
	jb	@@back
	cmp	undoneKind, 0
	jne	@@found
@@back:
	sub	ds:undoOffset, size UNDO
	jmp	@@none
@@found:
	clc
	jmp	@@leave
@@nextBlock:
	call	ReadUndo
	jb	@@none
	sub	bx, ds:undoOffset
	cmp	word ptr es:[bx].undoNewer+2, 0
	je	@@none
	les	bx, es:[bx].undoNewer
	mov	ax, es
	mov	word ptr ds:undoNow+2, ax
	mov	word ptr ds:undoNow, bx
	mov	ds:undoOffset, FIRST_UNDO
	call	ReadUndo
	jb	@@none
	cmp	undoneKind, 0
	jne	@@found
	sub	bx, ds:undoOffset
	les	bx, es:[bx].undoOlder
	mov	ax, es
	mov	word ptr ds:undoNow, bx
	mov	word ptr ds:undoNow+2, ax
	mov	ds:undoOffset, LAST_UNDO
	call	ReadUndo
@@none:
	and	ds:status, low (not UNDOING)
	stc
@@leave:
	ret
NextUndo	endp

ifdef	BC30
; clears the records from ES:DI to the end of their block. Those of the kind ownerKind are the only ones that know a
; block of text: it is freed. linkBlock = the word of this block
ClearRecords	proc	near
	cmp	di, LAST_UNDO
	ja	@@leave
@@next:
	mov	bx, word ptr es:[di].undoColumn
	and	bh, UNDO_VOID
	cmp	bh, ownerKind
	jne	@@clear
	push	di
	mov	bh, es:[di].undoChar	; see EK_CUT_TEXT
	mov	dx, es:[di].undoLine
	call	EK_FREE_BLOCK
	mov	dx, word ptr linkBlock+2
	mov	bx, word ptr linkBlock
	push	dx
	push	bx
	push	dx
	push	bx
	push	ss
	pop	ds
	call	HEAP_MODE_SET_BIT13
	pop	bx
	pop	es
	mov	ax, es:[bx]
	mov	es, ax
	pop	di
@@clear:
	sub	ax, ax
	mov	word ptr es:[di].undoColumn, ax
	mov	es:[di].undoLine, ax
	mov	es:[di].undoChar, al
	add	di, size UNDO
	cmp	di, LAST_UNDO
	jbe	@@next
	push	cs
	call	near ptr EK_LOAD_EDIT
@@leave:
	ret
ClearRecords	endp
endif

; Forgets what is newer than the present record at ES:BX: the rest of its block becomes zero, the blocks behind
; it are freed
CutNewer	proc	near
ifdef	BC30
	mov	ax, word ptr ds:undoNow
	mov	word ptr linkBlock, ax
	mov	ax, word ptr ds:undoNow+2
	mov	word ptr linkBlock+2, ax
	mov	di, bx
	add	di, size UNDO
	call	ClearRecords
	call	ReadUndo
else
	mov	cx, LAST_UNDO
	sub	cx, ds:undoOffset
	jle	@@blocks
	mov	di, bx
	add	di, size UNDO
	sub	ax, ax
	shr	cx, 1
	rep stosw
@@blocks:
endif
	mov	di, bx
	sub	di, ds:undoOffset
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
	call	EK_LOAD_EDIT
	pop	bx
	pop	es
	JUMP_ABSENT	<word ptr es:[bx]>, @@done
ifdef	BC30
	mov	ax, es:[bx]
endif
	mov	es, ax
	sub	di, di
	mov	ax, word ptr es:[di].undoNewer
	mov	dx, word ptr es:[di].undoNewer+2
	mov	word ptr newBlock, ax
	mov	word ptr newBlock+2, dx
ifdef	BC30
	lea	di, [di+FIRST_UNDO]
	call	ClearRecords
endif
	mov	dx, word ptr linkBlock+2
	mov	bx, word ptr linkBlock
	push	cs
	call	near ptr EK_FREE_BLOCK
	call	EK_LOAD_EDIT
	cmp	ds:undoBlocks, 0
	je	@@following
	dec	ds:undoBlocks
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
	mov	ax, word ptr ds:undoOldest
	mov	dx, word ptr ds:undoOldest+2
	mov	word ptr newBlock, ax
	mov	word ptr newBlock+2, dx
	mov	word ptr ds:undoNow, ax
	mov	word ptr ds:undoNow+2, dx
	call	ReadUndo
	mov	di, bx
	sub	di, ds:undoOffset
	mov	ax, word ptr es:[di].undoNewer
	mov	dx, word ptr es:[di].undoNewer+2
	mov	word ptr ds:undoOldest, ax
	mov	word ptr ds:undoOldest+2, dx
	mov	word ptr ds:undoNow, ax
	mov	word ptr ds:undoNow+2, dx
	mov	cx, UNDO_SIZE
	sub	ax, ax
	shr	cx, 1
	rep stosw
	call	ReadUndo
	mov	di, bx
	sub	di, ds:undoOffset
	sub	ax, ax
	mov	word ptr es:[di].undoOlder, ax
	mov	word ptr es:[di].undoOlder+2, ax
	mov	ax, word ptr linkBlock
	mov	dx, word ptr linkBlock+2
	mov	word ptr ds:undoNow, ax
	mov	word ptr ds:undoNow+2, dx
	ret
ReuseOldest	endp

; a new block behind the present one. It becomes the present one
AddUndoBlock	proc	near
	mov	ds:undoOffset, FIRST_UNDO
	mov	ax, word ptr ds:undoNow
	mov	word ptr linkBlock, ax
	mov	ax, word ptr ds:undoNow+2
	mov	word ptr linkBlock+2, ax
	cmp	ds:undoBlocks, MAX_BLOCKS
	jae	@@full
	push	cs
	call	near ptr EK_NEW_BLOCK
	call	EK_LOAD_EDIT
	jb	@@full
	inc	ds:undoBlocks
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
	sub	di, ds:undoOffset
	mov	word ptr es:[di].undoNewer, ax
	mov	word ptr es:[di].undoNewer+2, dx
@@linked:
	cmp	word ptr ds:undoOldest+2, 0
	jne	@@notFirst
	mov	word ptr ds:undoOldest, ax
	mov	word ptr ds:undoOldest+2, dx
@@notFirst:
	mov	word ptr ds:undoNow, ax
	mov	word ptr ds:undoNow+2, dx
	call	ReadUndo
	mov	di, bx
	sub	di, ds:undoOffset
	mov	ax, word ptr linkBlock
	mov	word ptr es:[di].undoOlder, ax
	mov	ax, word ptr linkBlock+2
	mov	word ptr es:[di].undoOlder+2, ax
	ret
AddUndoBlock	endp

; makes room for a record behind the present one. ES:BX = the record, all zero. What was undone cannot be done
; again after this
NewUndo	proc	near
	cmp	word ptr ds:undoNow+2, 0
	je	@@newBlock
	mov	bx, ds:undoOffset
	cmp	bx, LAST_UNDO-size UNDO
	ja	@@newBlock
ifdef	BC30
	mov	ownerKind, UNDO_PUT	; what was put in and then undone
endif
	mov	ax, FIRST_UNDO
	cmp	bx, ax			; before the first record of the block
	jae	@@following
	mov	ds:undoOffset, ax
	call	ReadUndo
	jb	@@newBlock
	call	CutNewer
	jmp	@@clear
@@following:
	call	ReadUndo
	jb	@@newBlock
	call	CutNewer
	add	bx, size UNDO
	mov	ds:undoOffset, bx
	jmp	@@clear
@@newBlock:
	call	AddUndoBlock
@@clear:
	and	ds:status, low (not UNDOING)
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
	mov	ax, ds:undoOffset
	cmp	ax, FIRST_UNDO
	jb	@@none
	cmp	ax, FIRST_UNDO+size UNDO
	jae	@@back
	mov	cx, word ptr ds:undoOldest	; is it the oldest block?
	cmp	cx, word ptr ds:undoNow
	jne	@@previousBlock
	mov	cx, word ptr ds:undoOldest+2
	cmp	cx, word ptr ds:undoNow+2
	jne	@@previousBlock
@@back:
	sub	ax, size UNDO
	mov	ds:undoOffset, ax
	clc
	jmp	@@leave
@@previousBlock:
	sub	bx, ds:undoOffset
	les	bx, es:[bx].undoOlder
	mov	ax, es
	mov	word ptr ds:undoNow, bx
	mov	word ptr ds:undoNow+2, ax
	mov	ds:undoOffset, LAST_UNDO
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
EK_CLEAR_UNDO	proc	far
	EDITPROC	UNDO_ROOM
ifdef	BC30
	call	ReadUndo
	jb	@@undoneFreed
	mov	ownerKind, UNDO_PUT
	call	CutNewer
@@undoneFreed:
endif
	and	ds:status, low (not (UNDO_READ or UNDOING))
	les	bx, ds:undoOldest
	mov	ax, es
	test	ax, ax
	je	@@leave
	push	bx
	push	ax
	mov	word ptr ds:undoNow, bx
	mov	word ptr ds:undoNow+2, ax
ifdef	BC30
	mov	ds:undoOffset, FIRST_UNDO
	call	ReadUndo
	sub	bx, size UNDO		; the first record as well
	mov	ownerKind, UNDO_CUT
else
	mov	ds:undoOffset, LAST_UNDO
	call	ReadUndo
endif
	call	CutNewer
	pop	dx
	pop	bx
	mov	ax, bx
	or	ax, dx
	je	@@clear
	push	cs
	call	near ptr EK_FREE_BLOCK
	call	EK_LOAD_EDIT
@@clear:
	sub	ax, ax
	mov	ds:undoBlocks, al
	mov	word ptr ds:undoOldest, ax
	mov	word ptr ds:undoOldest+2, ax
	mov	word ptr ds:undoNow, ax
	mov	word ptr ds:undoNow+2, ax
	mov	ds:undoOffset, ax
@@leave:
	LEAVEPROC
EK_CLEAR_UNDO	endp

; UNDO_PLACE: the cursor goes back, and the record gets the place where it was
SwapPlace	proc	near
	mov	ax, undoneColumn
	mov	dx, undoneLine
	xchg	ds:win.line, dx
	xchg	ds:win.column, ax
	and	ah, UNDO_COLUMN
	or	ah, undoneKind
	mov	word ptr es:[bx].undoColumn, ax
	mov	es:[bx].undoLine, dx
	call	EK_FIX_SCREEN_POS
	call	EK_LOAD_EDIT
	ret
SwapPlace	endp

; writes the place of the cursor. Keeps the registers but ES
EK_NOTE_PLACE	proc	far
	EDITPROC	UNDO_ROOM
	test	ds:win.options, NO_UNDO
	jne	@@leave
	push	di
	push	si
	push	ax
	push	bx
	push	cx
	push	dx
	call	NewUndo
	jb	@@full
	mov	ax, ds:win.column
	and	ah, UNDO_COLUMN
	or	ah, UNDO_PLACE
	mov	word ptr es:[bx].undoColumn, ax
	mov	ax, ds:win.line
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
EK_NOTE_PLACE	endp

; before the character at ES:BX goes; ES:DI = its line. Behind the line it is the end of the line that goes
EK_NOTE_DELETE	proc	far
	EDITPROC	UNDO_ROOM
	test	ds:win.options, NO_UNDO
	jne	@@leave
	push	di
	push	si
	push	ax
	push	bx
	push	cx
	push	dx
	mov	al, byte ptr es:[bx]
	mov	cx, bx
	sub	cx, di
	sub	cx, LINE_HEAD-1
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
	mov	ax, ds:win.line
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
EK_NOTE_DELETE	endp

; the last record was of MCMD_DELETE_CHARACTER, but the cursor stood behind the character
EK_NOTE_BACKSPACE	proc	far
	EDITPROC	UNDO_ROOM
	test	ds:win.options, NO_UNDO
	jne	@@leave
	call	ReadUndo
	test	undoneKind, UNDO_DELETED
	je	@@leave
	and	es:[bx].undoKind, low (not UNDO_DELETED)
	or	es:[bx].undoKind, UNDO_BACKSPACED
@@leave:
	LEAVEPROC
EK_NOTE_BACKSPACE	endp

; the character in key was inserted at ES:SI; ES:DI = its line
EK_NOTE_INSERT	proc	far
	EDITPROC	UNDO_ROOM
	test	ds:win.options, NO_UNDO
	jne	@@leave
	push	di
	push	si
	push	ax
	push	bx
	push	cx
	push	dx
	mov	cx, si
	sub	cx, di
	sub	cx, LINE_HEAD-1
	mov	noteColumn, cx
	call	NewUndo
	jb	@@full
	mov	ax, noteColumn
	and	ah, UNDO_COLUMN
	or	ah, UNDO_INSERTED
	mov	word ptr es:[bx].undoColumn, ax
	mov	ax, ds:win.line
	mov	es:[bx].undoLine, ax
	mov	al, byte ptr ds:key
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
EK_NOTE_INSERT	endp

; before the character at ES:BX is replaced by another; ES:DI = its line
EK_NOTE_REPLACE	proc	far
	EDITPROC	UNDO_ROOM
	test	ds:win.options, NO_UNDO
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
	sub	cx, LINE_HEAD-1
	mov	noteColumn, cx
	call	NewUndo
	jb	@@full
	mov	ax, noteColumn
	and	ah, UNDO_COLUMN
	or	ah, UNDO_REPLACED
	mov	word ptr es:[bx].undoColumn, ax
	mov	ax, ds:win.line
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
EK_NOTE_REPLACE	endp

; two records with the beginning and the end of the block
AddBlockPlace	proc	near
	call	NewUndo
	jb	@@leave
	mov	ax, ds:win.blockColumn
	and	ah, UNDO_COLUMN
	or	ah, UNDO_BLOCK_BEGIN
	mov	word ptr es:[bx].undoColumn, ax
	mov	ax, ds:win.blockLine
	mov	es:[bx].undoLine, ax
	call	NewUndo
	jb	@@leave
	mov	ax, ds:win.endColumn
	and	ah, UNDO_COLUMN
	or	ah, UNDO_BLOCK_END
	mov	word ptr es:[bx].undoColumn, ax
	mov	ax, ds:win.endLine
	mov	es:[bx].undoLine, ax
@@leave:
	ret
AddBlockPlace	endp

; writes where the block is. Keeps the registers but ES
EK_NOTE_BLOCK	proc	far
	EDITPROC	UNDO_ROOM
	test	ds:win.options, NO_UNDO
	jne	@@leave
	push	di
	push	si
	push	ax
	push	bx
	push	cx
	push	dx
	call	EK_BLOCK_NOT_EMPTY
	call	EK_LOAD_EDIT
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
EK_NOTE_BLOCK	endp

; the block was copied to where it is now
EK_NOTE_COPY	proc	far
	EDITPROC	UNDO_ROOM
	test	ds:win.options, NO_UNDO
	jne	@@leave
	call	EK_BLOCK_NOT_EMPTY
	call	EK_LOAD_EDIT
	je	@@leave
	call	NewUndo
	jb	@@leave
	mov	ax, ds:win.blockColumn
	and	ah, UNDO_COLUMN
	or	ah, UNDO_COPIED
	mov	word ptr es:[bx].undoColumn, ax
	mov	ax, ds:win.blockLine
	mov	es:[bx].undoLine, ax
	call	NewUndo
	jb	@@leave
	mov	ax, ds:win.endColumn
	and	ah, UNDO_COLUMN
	or	ah, UNDO_BLOCK_END
	mov	word ptr es:[bx].undoColumn, ax
	mov	ax, ds:win.endLine
	mov	es:[bx].undoLine, ax
@@leave:
	LEAVEPROC
EK_NOTE_COPY	endp

; before the block is moved to tempLine and tempColumn. The record has the place where it begins, or, when it
; comes from above the new place, where it ends
EK_NOTE_MOVE	proc	far
	EDITPROC	UNDO_ROOM
	test	ds:win.options, NO_UNDO
	jne	@@leave
	call	EK_BLOCK_NOT_EMPTY
	call	EK_LOAD_EDIT
	je	@@leave
	call	AddBlockPlace
	call	NewUndo
	jb	@@leave
	mov	ax, ds:win.blockColumn
	mov	dx, ds:win.blockLine
	cmp	dx, ds:win.tempLine
	jb	@@fromBelow
	mov	dx, ds:win.endLine
	jne	@@fromBelow
	cmp	ax, ds:win.tempColumn
	jle	@@fromBelow
	mov	ax, ds:win.endColumn
@@fromBelow:
	and	ah, UNDO_COLUMN
	or	ah, UNDO_MOVED
; not used: DX has the line
	mov	word ptr es:[bx].undoColumn, ax
	mov	ax, ds:win.blockLine
	mov	es:[bx].undoLine, dx
@@leave:
	LEAVEPROC
EK_NOTE_MOVE	endp

; Takes the present TEXT out of the list. The block stays, and its first words, which had the place of a line,
; now have textEnd and textLines
TakeTextOut	proc	near
	push	cs
	call	near ptr EK_LOAD_SEGMENT
	mov	bx, ds:current
	mov	ax, [bx].textEnd
	mov	es:[nearOffset], ax
	mov	ax, [bx].textLines
	mov	es:[nearLines], ax
	push	ds
	pop	es
	mov	di, ds:current
	lea	si, [di+size TEXT]
	mov	cx, ds:textsEnd
	sub	cx, si
	shr	cx, 1
	cld
	rep movsw
	mov	ds:textsEnd, di
	ret
TakeTextOut	endp

; MCMD_REDO of UNDO_CUT: takes the text out once more. Before the first of several the text is split where the block
; begins and ends
CutAgain	proc	near
	cmp	textsDone, 0
	jne	@@split
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_PACK_SEGMENTS
	call	EK_DIVIDE_SEGMENT
	jb	@@leave
	call	EK_MOVE_TO_BLOCK_END
	call	EK_DIVIDE_SEGMENT
	jb	@@leave
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_LOAD_EDIT
	mov	ax, ds:win.blockLine
	mov	ds:win.endLine, ax
@@split:
	inc	textsDone
	mov	bx, ds:current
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

; MCMD_UNDO of UNDO_PUT, in the same way
TakeBack	proc	near
	cmp	textsDone, 0
	jne	@@split
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_PACK_SEGMENTS
	call	EK_DIVIDE_SEGMENT
	jb	@@leave
	call	EK_MOVE_TO_BLOCK_END
	call	EK_DIVIDE_SEGMENT
	jb	@@leave
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_LOAD_EDIT
	mov	ax, ds:win.blockLine
	mov	ds:win.endLine, ax
@@split:
	inc	textsDone
	mov	bx, ds:current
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
EK_NOTE_PUT	proc	far
	EDITPROC	UNDO_ROOM
	test	ds:win.options, NO_UNDO
	jne	@@leave
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_LOAD_EDIT
	mov	ax, ds:win.line
	mov	bx, ds:current
@@next:
	cmp	ax, ds:win.endLine
	jae	@@leave
	cmp	bx, ds:textsEnd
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
EK_NOTE_PUT	endp

; takes the present TEXT, all of which is in the block, out of the list, and writes a record with its block
EK_CUT_TEXT	proc	far
	EDITPROC	UNDO_ROOM
	call	EK_UNLOCK_THIS_SEGMENT
	call	EK_LOAD_EDIT
	mov	bx, ds:current
	les	si, [bx].textBlock
	push	es
	push	si
	call	TakeTextOut
	test	ds:win.options, NO_UNDO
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
EK_CUT_TEXT	endp

; The text is changed from now on. Writes a record if it was not
MCMD_MARK_BUF_MODIFIED	proc	far
	EDITPROC	UNDO_ROOM
	or	ds:status, MODIFIED_NOW
	test	ds:status, MODIFIED
	jne	@@leave
	or	ds:status, MODIFIED
	test	ds:win.options, NO_UNDO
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
MCMD_MARK_BUF_MODIFIED	endp

; The text was saved. Writes a record, and makes all older ones of this kind void: undo cannot come back to the
; text as it was saved at that time
MCMD_MARK_BUF_UNMODIFIED	proc	far
	EDITPROC	UNDO_ROOM
	or	ds:status, MODIFIED_NOW
	test	ds:status, MODIFIED
	je	@@leave
	and	ds:status, low (not MODIFIED)
	test	ds:win.options, NO_UNDO
	jne	@@leave
	push	di
	push	si
	push	ax
	push	bx
	push	cx
	push	dx
ifdef	BC30
	call	ReadUndo
	jb	@@full
	mov	ah, undoneKind		; saved twice without a change: one record is enough
	and	ah, UNDO_VOID
	cmp	ah, UNDO_SAVED
	je	@@full
	and	es:[bx].undoKind, low (not UNDO_GROUP)
endif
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
MCMD_MARK_BUF_UNMODIFIED	endp

SetUnmodified	proc	near
	or	ds:status, MODIFIED_NOW
	and	ds:status, low (not MODIFIED)
	ret
SetUnmodified	endp

SetModified	proc	near
	or	ds:status, MODIFIED or MODIFIED_NOW
	ret
SetModified	endp

; UNDO_INSERTED: deletes the character; the record becomes UNDO_BACKSPACED
TakeInsertBack	proc	near
; the end of a line is a group of its own
	cmp	undoneChar, 13
	jne	@@notEnd
	mov	groupKind, 0
@@notEnd:
	mov	ax, word ptr es:[bx].undoColumn
	and	ah, UNDO_COLUMN
	mov	ds:win.tempColumn, ax
	mov	ax, es:[bx].undoLine
	mov	ds:win.tempLine, ax
	and	es:[bx].undoKind, UNDO_GROUP
	or	es:[bx].undoKind, UNDO_BACKSPACED
	call	EK_MOVE_TO_TEMP_POS
	call	EK_DELETE_CHARACTER
	call	EK_LOAD_EDIT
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
	mov	ds:win.tempColumn, ax
	mov	ax, es:[bx].undoLine
	mov	ds:win.tempLine, ax
	and	es:[bx].undoKind, UNDO_GROUP
	or	es:[bx].undoKind, UNDO_INSERTED
	mov	al, es:[bx].undoChar
	mov	byte ptr ds:key, al
	call	EK_MOVE_TO_TEMP_POS
	call	EK_INSERT_LITERAL
	call	EK_LOAD_EDIT
	ret
PutCharBack	endp

; UNDO_DELETED: the same with the cursor before the character; the record becomes UNDO_INSERTED_HERE
PutCharHere	proc	near
	call	PutCharBack
	call	ReadUndo
	and	es:[bx].undoKind, low (not UNDO_INSERTED)
	or	es:[bx].undoKind, UNDO_INSERTED_HERE
	call	EK_CURSOR_CHAR_LEFT
	ret
PutCharHere	endp

; UNDO_REPLACED: the character of the text and that of the record change places
SwapChar	proc	near
	call	ReadUndo
	jb	@@leave
	mov	ax, undoneColumn
	mov	ds:win.tempColumn, ax
	mov	ax, undoneLine
	mov	ds:win.tempLine, ax
	call	EK_MOVE_TO_TEMP_POS
	call	EK_FIND_CURSOR
	call	EK_LOAD_SEGMENT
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
	mov	ds:win.blockLine, dx
	mov	ds:win.blockColumn, ax
	and	ds:win.options, not HIDE_BLOCK
	ret
SetBlockBegin	endp

SetBlockFinish	proc	near
	mov	ax, undoneColumn
	mov	dx, undoneLine
	mov	ds:win.endLine, dx
	mov	ds:win.endColumn, ax
	and	ds:win.options, not HIDE_BLOCK
	ret
SetBlockFinish	endp

; MCMD_UNDO of UNDO_COPIED. The record before it has the end of the block
DeleteCopy	proc	near
	mov	ax, undoneColumn
	mov	dx, undoneLine
	mov	ds:win.blockLine, dx
	mov	ds:win.blockColumn, ax
	and	ds:win.options, not HIDE_BLOCK
	call	EK_MOVE_TO_BLOCK_BEG
	call	MCMD_DELETE_BLOCK
	call	EK_LOAD_EDIT
	ret
DeleteCopy	endp

CopyAgain	proc	near
	mov	ax, undoneColumn
	mov	dx, undoneLine
	mov	ds:win.tempLine, dx
	mov	ds:win.tempColumn, ax
	and	ds:win.options, not HIDE_BLOCK
	call	EK_MOVE_TO_TEMP_POS
	call	MCMD_COPY_BLOCK
	call	EK_LOAD_EDIT
	ret
CopyAgain	endp

; UNDO_MOVED, for MCMD_UNDO and MCMD_REDO: the block goes to the place in the record, which gets the present one
MoveBack	proc	near
	mov	ax, undoneColumn
	mov	dx, undoneLine
	mov	ds:win.tempLine, dx
	mov	ds:win.tempColumn, ax
	mov	ax, ds:win.blockColumn
	mov	dx, ds:win.blockLine
	cmp	dx, undoneLine
	jb	@@fromBelow
	mov	dx, ds:win.endLine
	jne	@@fromBelow
	cmp	ax, undoneColumn
	jle	@@fromBelow
	mov	ax, ds:win.endColumn
@@fromBelow:
	and	ah, UNDO_COLUMN
	or	ah, undoneKind
	mov	word ptr es:[bx].undoColumn, ax
	mov	es:[bx].undoLine, dx
	and	ds:win.options, not HIDE_BLOCK
	call	EK_MOVE_TO_TEMP_POS
	call	MCMD_MOVE_BLOCK
	call	EK_LOAD_EDIT
	ret
MoveBack	endp

; MCMD_UNDO of UNDO_CUT: a TEXT for the block in the record goes into the list, at the cursor
PutTextBack	proc	near
	call	EK_DIVIDE_SEGMENT
	mov	ax, size TEXT
	call	EK_GROW_BUFFER
	jae	@@room
	push	cs
	call	near ptr EK_LOAD_SEGMENT
	jmp	@@leave
@@room:
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	mov	word ptr es:[nearLines], 0
	mov	si, ds:textsEnd
	lea	di, [si+size TEXT]
	mov	ds:textsEnd, di
	mov	cx, si
	sub	cx, ds:current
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
	mov	ah, undoneChar		; the word of the block, as EK_CUT_TEXT wrote it
	mov	dx, undoneLine
	mov	word ptr [si].textBlock, ax
	mov	word ptr [si].textBlock+2, dx
	push	cs
	call	near ptr EK_LOAD_SEGMENT
	mov	bx, ds:current
	mov	ax, es:[nearOffset]
	mov	[bx].textEnd, ax
	mov	ax, es:[nearLines]
	mov	[bx].textLines, ax
	mov	word ptr es:[nearLines], 0
@@leave:
	ret
PutTextBack	endp

; MCMD_REDO of UNDO_PUT, the same
PutTextAgain	proc	near
	call	EK_DIVIDE_SEGMENT
	mov	ax, size TEXT
	call	EK_GROW_BUFFER
	jae	@@room
	push	cs
	call	near ptr EK_LOAD_SEGMENT
	jmp	@@leave
@@room:
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	mov	word ptr es:[nearLines], 0
	push	ds
	pop	es
	mov	si, ds:textsEnd
	lea	di, [si+size TEXT]
	mov	ds:textsEnd, di
	mov	cx, si
	sub	cx, ds:current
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
	call	near ptr EK_LOAD_SEGMENT
	mov	bx, ds:current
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
	jne	@@tryInserted
	call	SwapPlace
	jmp	@@last
@@tryInserted:
	cmp	ah, UNDO_INSERTED
	jne	@@tryInsertedHere
	call	TakeInsertBack
	jmp	@@done
@@tryInsertedHere:
	cmp	ah, UNDO_INSERTED_HERE
	jne	@@tryDeleted
	call	TakeInsertHere
	jmp	@@done
@@tryDeleted:
	cmp	ah, UNDO_DELETED
	jne	@@tryBackspaced
	call	PutCharHere
	jmp	@@done
@@tryBackspaced:
	cmp	ah, UNDO_BACKSPACED
	jne	@@tryReplaced
	call	PutCharBack
	jmp	@@done
@@tryReplaced:
	cmp	ah, UNDO_REPLACED
	jne	@@tryBlockBegin
	call	SwapChar
	jmp	@@done
@@tryBlockBegin:
	cmp	ah, UNDO_BLOCK_BEGIN
	jne	@@tryBlockEnd
	call	SetBlockBegin
	jmp	@@done
@@tryBlockEnd:
	cmp	ah, UNDO_BLOCK_END
	jne	@@tryCopied
	call	SetBlockFinish
	jmp	@@done
@@tryCopied:
	cmp	ah, UNDO_COPIED
	jne	@@tryMoved
	call	DeleteCopy
	jmp	@@done
@@tryMoved:
	cmp	ah, UNDO_MOVED
	jne	@@tryCut
	call	MoveBack
@@last:
	jmp	@@done
@@tryCut:
	cmp	ah, UNDO_CUT
	jne	@@tryPut
	call	PutTextBack
	jmp	@@done
@@tryPut:
	cmp	ah, UNDO_PUT
	jne	@@trySaved
	call	TakeBack
	jmp	@@back
@@trySaved:
	cmp	ah, UNDO_SAVED
	jne	@@tryChanged
	call	SetModified
	jmp	@@done
@@tryChanged:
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
	jne	@@tryDeleted
	call	SwapPlace
	jmp	@@done1
@@tryDeleted:
	cmp	ah, UNDO_DELETED
	jne	@@tryBackspaced
	call	PutCharHere
	jmp	@@done1
@@tryBackspaced:
	cmp	ah, UNDO_BACKSPACED
	jne	@@tryInserted
	call	PutCharBack
	jmp	@@done
@@tryInserted:
	cmp	ah, UNDO_INSERTED
	jne	@@tryInsertedHere
	call	TakeInsertBack
	jmp	@@done
@@tryInsertedHere:
	cmp	ah, UNDO_INSERTED_HERE
	jne	@@tryReplaced
	call	TakeInsertHere
	jmp	@@done
@@tryReplaced:
	cmp	ah, UNDO_REPLACED
	jne	@@tryBlockBegin
	call	SwapChar
	call	EK_CURSOR_CHAR_RIGHT
	jmp	@@done
@@tryBlockBegin:
	cmp	ah, UNDO_BLOCK_BEGIN
	jne	@@tryBlockEnd
	call	SetBlockBegin
@@done1:
	jmp	@@done
@@tryBlockEnd:
	cmp	ah, UNDO_BLOCK_END
	jne	@@tryCopied
	call	SetBlockFinish
	jmp	@@done
@@tryCopied:
	cmp	ah, UNDO_COPIED
	jne	@@tryMoved
	call	CopyAgain
	jmp	@@done
@@tryMoved:
	cmp	ah, UNDO_MOVED
	jne	@@tryCut
	call	MoveBack
	jmp	@@done
@@tryCut:
	cmp	ah, UNDO_CUT
	jne	@@tryPut
	call	CutAgain
	jmp	@@leave
@@tryPut:
	cmp	ah, UNDO_PUT
	jne	@@trySaved
	call	PutTextAgain
	jmp	@@done
@@trySaved:
	cmp	ah, UNDO_SAVED
	jne	@@tryChanged
	call	SetUnmodified
	jmp	@@done
@@tryChanged:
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
MCMD_UNDO	proc	far
	EDITPROC	UNDO_ROOM
	mov	textsDone, 0
	call	ReadUndo
	jb	@@leave
	mov	ah, undoneKind
	test	ah, ah
	je	@@leave
	push	ds:win.options		; no new records meanwhile, and the block is no selection
	or	ds:win.options, NO_UNDO or KEEP_PLACES
	and	ds:win.options, not (OPTIMAL_FILL or REPLACE_BLOCK)
	test	ah, UNDO_GROUP
	jne	@@group
	call	UndoRecord
	jmp	@@done
@@group:
	and	ah, low (not UNDO_GROUP)
	mov	groupKind, 0
	test	ds:win.options, GROUP_UNDO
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
	call	near ptr EK_LOAD_EDIT
	and	ds:win.options, HIDE_BLOCK
	pop	ax
	and	ax, not HIDE_BLOCK
	or	ds:win.options, ax
	or	ds:status, UNDOING
	or	ds:win.redraw, DRAW_ALL or JOIN_TEXTS
@@leave:
	LEAVEPROC
MCMD_UNDO	endp

; the next record begins a new group
EK_END_UNDO_GROUP	proc	far
	EDITPROC	UNDO_ROOM
	call	ReadUndo
	jb	@@leave
	cmp	undoneKind, 0
	je	@@leave
	or	es:[bx].undoKind, UNDO_GROUP
@@leave:
	LEAVEPROC
EK_END_UNDO_GROUP	endp

; does again what MCMD_UNDO took back
MCMD_REDO	proc	far
	EDITPROC	UNDO_ROOM
	push	ds:win.options
	or	ds:win.options, NO_UNDO or KEEP_PLACES
	and	ds:win.options, not (OPTIMAL_FILL or REPLACE_BLOCK)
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
	and	ds:status, low (not UNDOING)
	jmp	@@done
; it has read the first record of the next group, unless there is no more
@@group:
	call	NextUndo
	jb	@@end
	call	PreviousUndo
@@done:
	and	ds:win.options, HIDE_BLOCK
	pop	ax
	and	ax, not HIDE_BLOCK
	or	ds:win.options, ax
	or	ds:win.redraw, DRAW_ALL or JOIN_TEXTS
	LEAVEPROC
MCMD_REDO	endp

EDITRES_TEXT	ends
endif

	end
