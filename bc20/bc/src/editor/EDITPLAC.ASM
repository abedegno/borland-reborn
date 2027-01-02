; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:1FFD */
; /* opts: /ml /m3 */
; /* in 3.0: 67 at 21EA */
; EDITPLAC.ASM: the places in the text that the editor remembers: the block, the marks, the previous place and the
; temporary one. What happens to them when a block is moved or deleted is here as well; EDITMARK.ASM has the rest.

	locals
	include EDIT.INC

_DATA	segment	word public 'DATA'
	extrn	editData:dword
	extrn	editorWindow:dword
_DATA	ends

thisWindow	equ	word ptr [bp+6]	; of the frame that is made for one instruction

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
	extrn	EK_CLEAN_LINE_UP:far
	public	EK_MOVE_TO_BLOCK_BEG, EK_MOVE_TO_BLOCK_END, EK_MOVE_TO_TEMP_POS, EK_SET_TEMP_POS
ifdef	TC101
	public	EK_UPDATE_AFTER_MOVE, MCMD_HIDE_BLOCK
else
	public	EK_UPDATE_AFTER_MOVE, EK_UPDATE_ON_DELETE, MCMD_HIDE_BLOCK
endif
	public	MCMD_MOVE_TO_BLOCK_BEG, MCMD_MOVE_TO_BLOCK_END, MCMD_MOVE_TO_MARK
	public	MCMD_MOVE_TO_PREV_POS, MCMD_MOVE_TO_TEMP_POS, MCMD_SET_BLOCK_BEG
	public	MCMD_SET_BLOCK_END, MCMD_SET_MARK, MCMD_SET_PREV_POS, MCMD_SET_TEMP_POS
	public	MCMD_SHOW_BLOCK, MCMD_SWAP_PREV_POS, MCMD_TOGGLE_HIDE_BLOCK
ifdef	BC30
	public	MCMD_EXTEND_BLOCK_BEG, MCMD_EXTEND_BLOCK_END
endif

; command: the block is not shown any more
MCMD_HIDE_BLOCK	proc	far
	EDITPROC
	test	ds:win.options, HIDE_BLOCK
	jne	@@leave
	or	ds:win.options, HIDE_BLOCK
	call	EK_BLOCK_NOT_EMPTY
	call	EK_LOAD_EDIT
	je	@@leave
	or	ds:win.redraw, DRAW_ALL
@@leave:
	LEAVEPROC
MCMD_HIDE_BLOCK	endp

; command
MCMD_TOGGLE_HIDE_BLOCK	proc	far
	EDITPROC
	xor	ds:win.options, HIDE_BLOCK
	call	EK_BLOCK_NOT_EMPTY
	call	EK_LOAD_EDIT
	je	@@leave
	or	ds:win.redraw, DRAW_ALL
@@leave:
	LEAVEPROC
MCMD_TOGGLE_HIDE_BLOCK	endp

; command: the block is shown again
MCMD_SHOW_BLOCK	proc	far
	EDITPROC
	test	ds:win.options, HIDE_BLOCK
	je	@@leave
	and	ds:win.options, not HIDE_BLOCK
	call	EK_BLOCK_NOT_EMPTY
	call	EK_LOAD_EDIT
	je	@@leave
	or	ds:win.redraw, DRAW_ALL
@@leave:
	LEAVEPROC
MCMD_SHOW_BLOCK	endp

; the cursor becomes the POS at DI. The column is that of the character, and at most one behind the last one
PutPlace	proc	near
	push	di
	call	EK_FIND_CURSOR
	call	EK_LOAD_EDIT
	mov	ax, bx
	sub	ax, di
	je	@@haveColumn
	sub	ax, LINE_HEAD-1
@@haveColumn:
	test	di, di
	pop	di
	je	@@leave			; no text
	mov	[di].posColumn, ax
	mov	ax, ds:win.line
	mov	[di].posLine, ax
@@leave:
	ret
PutPlace	endp

ifdef	BC30
; the same for one end of the block
PutBlockPlace	proc	near
	call	PutPlace
	call	EK_BLOCK_VISIBLE
	call	EK_LOAD_EDIT
	je	@@leave
	or	ds:win.redraw, DRAW_ALL
@@leave:
	ret
PutBlockPlace	endp
endif

; command
MCMD_SET_BLOCK_BEG	proc	far
	EDITPROC
	mov	di, offset win.blockColumn
ifdef	BC30
	call	PutBlockPlace
else
	call	PutPlace
	call	EK_BLOCK_NOT_EMPTY
	call	EK_LOAD_EDIT
	je	@@leave
	or	ds:win.redraw, DRAW_ALL
@@leave:
endif
	LEAVEPROC
MCMD_SET_BLOCK_BEG	endp

; command
MCMD_SET_BLOCK_END	proc	far
	EDITPROC
	mov	di, offset win.endColumn
ifdef	BC30
	call	PutBlockPlace
else
	call	PutPlace
	call	EK_BLOCK_NOT_EMPTY
	call	EK_LOAD_EDIT
	je	@@leave
	or	ds:win.redraw, DRAW_ALL
@@leave:
endif
	LEAVEPROC
MCMD_SET_BLOCK_END	endp

ifdef	BC30
; command: the commands that follow, up to MCMD_EXTEND_BLOCK_END, move the cursor and one end of the block with
; it. The previous place keeps the other end: that of the block that is seen, when the cursor is at one of its
; ends, else the cursor. Shift and a key for the cursor do that
MCMD_EXTEND_BLOCK_BEG	proc	far
	EDITPROC
	mov	di, offset win.prevColumn
	call	PutPlace
	call	EK_BLOCK_VISIBLE
	call	EK_LOAD_EDIT
	je	@@newBlock
	mov	ax, ds:win.blockLine
	cmp	ax, ds:win.line
	jne	@@notAtBegin
	mov	ax, ds:win.blockColumn
	cmp	ax, ds:win.prevColumn
	je	@@atBegin
@@notAtBegin:
	mov	ax, ds:win.endLine
	cmp	ax, ds:win.line
	jne	@@elsewhere
	mov	ax, ds:win.endColumn
	cmp	ax, ds:win.prevColumn
	je	@@atEnd
@@elsewhere:
	or	ds:win.redraw, DRAW_ALL
@@newBlock:
	call	MCMD_SET_BLOCK_END
	call	MCMD_SET_BLOCK_BEG
	call	EK_LOAD_EDIT
	jmp	@@setOption
@@atEnd:
	mov	ax, ds:win.blockColumn
	mov	ds:win.prevColumn, ax
	mov	ax, ds:win.blockLine
	mov	ds:win.prevLine, ax
	jmp	@@setOption
@@atBegin:
	mov	ax, ds:win.endColumn
	mov	ds:win.prevColumn, ax
	mov	ax, ds:win.endLine
	mov	ds:win.prevLine, ax
@@setOption:
	or	ds:win.options, EXTENDING
	LEAVEPROC
MCMD_EXTEND_BLOCK_BEG	endp

; command: the block goes from the previous place to the cursor. Only the rows that look different are painted
MCMD_EXTEND_BLOCK_END	proc	far
	EDITPROC
	mov	di, offset win.tempColumn
	call	PutPlace
	mov	ax, ds:win.tempLine
	mov	bx, ds:win.tempColumn
	mov	cx, ds:win.prevLine
	mov	dx, ds:win.prevColumn
	mov	di, ds:win.endLine		; DI is not used
	cmp	ax, cx
	jb	@@exchange
	ja	@@inOrder
	cmp	bx, dx
	jg	@@inOrder
@@exchange:
	xchg	cx, ax
	xchg	bx, dx
	mov	di, ds:win.blockLine
@@inOrder:
	xchg	cx, ds:win.blockLine
	xchg	dx, ds:win.blockColumn
	xchg	ax, ds:win.endLine
	xchg	bx, ds:win.endColumn
	and	ds:win.options, not EXTENDING
; which end is another one now? CX and AX get the lines between which the text looks different
	cmp	cx, ds:win.blockLine
	jne	@@beginMoved
	cmp	dx, ds:win.blockColumn
	jne	@@beginMoved
	cmp	ax, ds:win.endLine
	jne	@@endMoved
	cmp	bx, ds:win.endColumn
	je	@@leave
@@beginMoved:
	cmp	ax, ds:win.endLine
	jne	@@bothMoved
	cmp	bx, ds:win.endColumn
	jne	@@bothMoved
	mov	ax, ds:win.blockLine
	jmp	@@haveLines
@@endMoved:
	mov	cx, ds:win.endLine
	jmp	@@haveLines
@@bothMoved:
	cmp	ax, ds:win.endLine
	jae	@@lastKnown
	mov	ax, ds:win.endLine
@@lastKnown:
	cmp	cx, ds:win.blockLine
	jbe	@@haveLines
	mov	cx, ds:win.blockLine
@@haveLines:
	cmp	cx, ax
	ja	@@sorted
	xchg	cx, ax
@@sorted:
	sub	ax, ds:win.topLine
	jae	@@haveFirst
	sub	ax, ax
@@haveFirst:
	sub	cx, ds:win.topLine
	jae	@@haveLast
	mov	cx, -1
@@haveLast:
	inc	cx
	mov	ah, cl
	mov	word ptr ds:win.repaintFrom, ax
	test	ax, ax				; match: nothing depends on it
	je	@@leave
@@leave:
	LEAVEPROC
MCMD_EXTEND_BLOCK_END	endp
endif

; command
MCMD_SET_PREV_POS	proc	far
	EDITPROC
	mov	di, offset win.prevColumn
	call	PutPlace
	LEAVEPROC
MCMD_SET_PREV_POS	endp

; command
ifndef	TC101
EK_SET_TEMP_POS	label	far
endif
MCMD_SET_TEMP_POS	proc	far
	EDITPROC
	mov	di, offset win.tempColumn
	call	PutPlace
	LEAVEPROC
MCMD_SET_TEMP_POS	endp

; SI = the mark whose number follows in the macro. Carry: there is no such mark
MarkFromMacro	proc	near
	call	EK_NEXT_COMMAND_BYTE
	call	EK_LOAD_EDIT
	cmp	al, 10
	jae	@@none
	mov	ah, 0
	shl	ax, 1
	shl	ax, 1
	add	ax, offset win.marks
	mov	si, ax
	clc
	ret
@@none:
	stc
	ret
MarkFromMacro	endp

; command
MCMD_SET_MARK	proc	far
	EDITPROC
	call	MarkFromMacro
	jb	@@leave
	mov	di, si
	call	PutPlace
@@leave:
	LEAVEPROC
MCMD_SET_MARK	endp

; the cursor goes to the POS at SI, if it is set
GoToPlace	proc	near
	mov	ax, [si].posColumn
	test	ax, ax
	jle	@@leave
	mov	ax, [si].posLine
	test	ax, ax
	je	@@leave
	push	si
	cmp	ax, ds:win.line
	je	@@sameLine
	push	ax
	call	EK_CLEAN_LINE_UP
	call	EK_LOAD_EDIT
	pop	ax
@@sameLine:
	mov	ds:win.line, ax
	mov	ds:paintLine, ax
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	pop	si
	mov	ax, 1
	jb	@@setColumn
	cmp	bx, dx
	jae	@@setColumn
	mov	di, bx
	mov	bx, es:[di].lineLength
	inc	bx
	cmp	bx, [si].posColumn
	ja	@@inLine
	mov	[si].posColumn, bx	; the line is shorter now
@@inLine:
	lea	bx, [di+LINE_HEAD-1]
	add	bx, [si].posColumn
	call	EK_GET_COLUMN
	call	EK_LOAD_EDIT
@@setColumn:
	mov	ds:win.column, ax
@@leave:
	ret
GoToPlace	endp

ifndef	TC101
; the same with a record for undo
GoToPlaceNoted	proc	near
	push	si
	call	EK_NOTE_PLACE
	call	EK_LOAD_EDIT
	pop	si
	call	GoToPlace
	ret
GoToPlaceNoted	endp
endif

; command: the cursor and the previous place change places
MCMD_SWAP_PREV_POS	proc	far
	EDITPROC
	mov	di, offset win.prevColumn
	mov	ax, [di].posColumn
	inc	ax
	je	@@leave
	mov	ax, [di].posLine
	test	ax, ax
	je	@@leave
	push	ax
	push	[di].posColumn
	call	PutPlace
	mov	si, offset win.column
	pop	[si].posColumn
	pop	[si].posLine
ifdef	TC101
	call	GoToPlace
else
	call	GoToPlaceNoted
endif
@@leave:
	LEAVEPROC
MCMD_SWAP_PREV_POS	endp

; command
ifdef	TC101
MCMD_MOVE_TO_BLOCK_BEG	proc	far
	EDITPROC
	mov	si, offset win.blockColumn
	call	GoToPlace
	LEAVEPROC
MCMD_MOVE_TO_BLOCK_BEG	endp
else
MCMD_MOVE_TO_BLOCK_BEG	proc	far
	EDITPROC
	mov	si, offset win.blockColumn
	call	GoToPlaceNoted
	LEAVEPROC
MCMD_MOVE_TO_BLOCK_BEG	endp

EK_MOVE_TO_BLOCK_BEG	proc	far
	EDITPROC
	mov	si, offset win.blockColumn
	call	GoToPlace
	LEAVEPROC
EK_MOVE_TO_BLOCK_BEG	endp
endif

; command
ifdef	TC101
MCMD_MOVE_TO_BLOCK_END	proc	far
	EDITPROC
	mov	si, offset win.endColumn
	call	GoToPlace
	LEAVEPROC
MCMD_MOVE_TO_BLOCK_END	endp
else
MCMD_MOVE_TO_BLOCK_END	proc	far
	EDITPROC
	mov	si, offset win.endColumn
	call	GoToPlaceNoted
	LEAVEPROC
MCMD_MOVE_TO_BLOCK_END	endp

EK_MOVE_TO_BLOCK_END	proc	far
	EDITPROC
	mov	si, offset win.endColumn
	call	GoToPlace
	LEAVEPROC
EK_MOVE_TO_BLOCK_END	endp
endif

; command
MCMD_MOVE_TO_PREV_POS	proc	far
	EDITPROC
	mov	si, offset win.prevColumn
ifdef	TC101
	call	GoToPlace
else
	call	GoToPlaceNoted
endif
	LEAVEPROC
MCMD_MOVE_TO_PREV_POS	endp

; command
ifdef	TC101
MCMD_MOVE_TO_TEMP_POS	proc	far
	EDITPROC
	mov	si, offset win.tempColumn
	call	GoToPlace
	LEAVEPROC
MCMD_MOVE_TO_TEMP_POS	endp
else
MCMD_MOVE_TO_TEMP_POS	proc	far
	EDITPROC
	mov	si, offset win.tempColumn
	call	GoToPlaceNoted
	LEAVEPROC
MCMD_MOVE_TO_TEMP_POS	endp

EK_MOVE_TO_TEMP_POS	proc	far
	EDITPROC
	mov	si, offset win.tempColumn
	call	GoToPlace
	LEAVEPROC
EK_MOVE_TO_TEMP_POS	endp
endif

; command
MCMD_MOVE_TO_MARK	proc	far
	EDITPROC
	call	MarkFromMacro
	jb	@@leave
ifdef	TC101
	call	GoToPlace
else
	call	GoToPlaceNoted
endif
@@leave:
	LEAVEPROC
MCMD_MOVE_TO_MARK	endp

; The lines from DI to DX-1 are moved before line BX: changes CX entries of a list at DS:SI, BP = the size of one
MoveEntries	proc	near
@@nextEntry:
	mov	ax, [si].posLine
	cmp	ax, dx
	jb	@@before
	cmp	ax, bx
	jae	@@notBetween
	sub	ax, dx			; behind the block and before BX: up by the size of the block
	add	ax, di
	jmp	@@store
@@before:
	cmp	ax, bx
	jb	@@aboveBlock
@@notBetween:
	cmp	ax, di
	jae	@@inBlock
	add	ax, dx			; behind BX and before the block: down
	sub	ax, di
	jmp	@@store
@@aboveBlock:
	cmp	ax, di
	jb	@@next
@@inBlock:
	cmp	ax, dx
	jae	@@next
	cmp	bx, di			; in the block
	jae	@@moveDown
	sub	ax, di
	jmp	@@addTarget
@@moveDown:
	sub	ax, dx
@@addTarget:
	add	ax, bx
@@store:
	mov	[si].posLine, ax
@@next:
	add	si, bp
	loop	@@nextEntry
	ret
MoveEntries	endp

; all lists, when the block was moved before tempLine. AX = how many lines it has
EK_UPDATE_AFTER_MOVE	proc	far
	EDITPROC
	mov	bx, ds:win.tempLine
	mov	di, ds:win.blockLine
	mov	dx, ds:win.endLine
	mov	si, offset runLine-posLine	; a list of one
	mov	cx, 1
	push	bp
	call	MoveEntries
	pop	bp
	les	si, ds:trackedLines
	mov	ax, es
	or	ax, si
	je	@@coloured
	mov	ax, es:[si]
	test	ax, ax
	je	@@coloured
	push	ds
	mov	ds, ax
	sub	si, si
	cld
	lodsw
	mov	cx, ax
	jcxz	@@trackedDone
	push	bp
	mov	bp, size MARK
	clc
	call	MoveEntries
	pop	bp
@@trackedDone:
	pop	ds
@@coloured:
	les	si, ds:colouredLines
	mov	ax, es
	or	ax, si
	je	@@own
	push	ds
	mov	ds, es:[si]
	sub	si, si
	cld
	lodsw
	mov	cx, ax
	jcxz	@@colouredDone
	push	bp
	mov	bp, size MARK
	clc
	call	MoveEntries
	pop	bp
@@colouredDone:
	pop	ds
@@own:
	mov	si, offset win.prevColumn
	mov	cx, PLACES
	push	bp
	mov	bp, size POS
	stc
	call	MoveEntries
	pop	bp
	mov	ax, DGROUP
	mov	ds, ax
; the other windows with this text. The stack has editData, and before it the offset of this window
	assume	ds:DGROUP
	push	word ptr editorWindow
	push	word ptr editData+2
	push	word ptr editData
	push	bx
	push	di
	push	dx
	push	word ptr editorWindow+2
	call	HANDLEADDRESS
	JUMP_PRESENT	dx, @@loaded, direct
	jmp	EK_ERROR
@@loaded:
	mov	ds, dx
	assume	ds:nothing
	pop	dx
	pop	di
	pop	bx
	sub	si, si
@@nextWindow:
	push	bp
	mov	bp, sp
	cmp	si, thisWindow
	pop	bp
	je	@@notSame
	cmp	[si].pageNumber, -1
	je	@@done
	pop	ax
	pop	cx
	push	cx
	push	ax
	cmp	ax, word ptr [si].edit
	jne	@@notSame
	cmp	cx, word ptr [si].edit+2
	jne	@@notSame
	or	[si].redraw, DRAW_ALL
	push	si
	add	si, leftColumn
	mov	cx, PLACES+2		; topLine and line as well
	push	bp
	mov	bp, size POS
	clc
	call	MoveEntries
	pop	bp
	pop	si
@@notSame:
	add	si, size EDWINDOW
	jmp	@@nextWindow
@@done:
	pop	bx
	pop	ds
	mov	ds, [bx]
	pop	bx
	mov	ax, dx
	sub	ax, di
	LEAVEPROC
EK_UPDATE_AFTER_MOVE	endp

ifndef	TC101
; the lines from DI to DX-1 are deleted
DeleteEntries	proc	near
@@nextEntry:
	mov	ax, [si].posLine
	cmp	ax, dx
	jb	@@before
	sub	ax, dx
	add	ax, di
	jmp	@@store
@@before:
	cmp	ax, di
	jb	@@next
	cmp	bp, size POS
	je	@@place
	mov	[si].posColumn, DELETED	; a MARK
	jmp	@@next
@@place:
	mov	ax, di
	mov	[si].posColumn, 1
@@store:
	mov	[si].posLine, ax
@@next:
	add	si, bp
	loop	@@nextEntry
	ret
DeleteEntries	endp

; all lists, when the block was deleted. AX = how many lines it had
EK_UPDATE_ON_DELETE	proc	far
	EDITPROC
	mov	di, ds:win.blockLine
	mov	dx, ds:win.endLine
	mov	si, offset runLine-posLine
	mov	cx, 1
	push	bp
	call	DeleteEntries
	pop	bp
	les	si, ds:trackedLines
	mov	ax, es
	or	ax, si
	je	@@coloured
	mov	ax, es:[si]
	test	ax, ax
	je	@@coloured
	push	ds
	mov	ds, ax
	sub	si, si
	cld
	lodsw
	mov	cx, ax
	jcxz	@@trackedDone
	push	bp
	mov	bp, size MARK
	clc
	call	DeleteEntries
	pop	bp
@@trackedDone:
	pop	ds
@@coloured:
	les	si, ds:colouredLines
	mov	ax, es
	or	ax, si
	je	@@own
	push	ds
	mov	ds, es:[si]
	sub	si, si
	cld
	lodsw
	mov	cx, ax
	jcxz	@@colouredDone
	push	bp
	mov	bp, size MARK
	clc
	call	DeleteEntries
	pop	bp
@@colouredDone:
	pop	ds
@@own:
	mov	si, offset win.prevColumn
	mov	cx, PLACES
	push	bp
	mov	bp, size POS
	stc
	call	DeleteEntries
	pop	bp
	mov	ax, DGROUP
	mov	ds, ax
	assume	ds:DGROUP
	push	word ptr editorWindow
	push	word ptr editData+2
	push	word ptr editData
	push	di
	push	dx
	push	word ptr editorWindow+2
	call	HANDLEADDRESS
	JUMP_PRESENT	dx, @@loaded, direct
	jmp	EK_ERROR
@@loaded:
	mov	ds, dx
	assume	ds:nothing
	pop	dx
	pop	di
	sub	si, si
@@nextWindow:
	push	bp
	mov	bp, sp
	cmp	si, thisWindow
	pop	bp
	je	@@notSame
	cmp	[si].pageNumber, -1
	je	@@done
	pop	ax
	pop	cx
	push	cx
	push	ax
	cmp	ax, word ptr [si].edit
	jne	@@notSame
	cmp	cx, word ptr [si].edit+2
	jne	@@notSame
	or	[si].redraw, DRAW_ALL
	push	si
	add	si, leftColumn
	mov	cx, PLACES+2
	push	bp
	mov	bp, size POS
	clc
	call	DeleteEntries
	pop	bp
	pop	si
@@notSame:
	add	si, size EDWINDOW
	jmp	@@nextWindow
@@done:
	pop	bx
	pop	ds
	mov	ds, [bx]
	pop	bx
	mov	ax, dx
	sub	ax, di
	LEAVEPROC
EK_UPDATE_ON_DELETE	endp
endif

EDIT2_TEXT	ends

ifdef	BC30
	extrn	EK_BLOCK_VISIBLE:far
endif
	extrn	EK_BLOCK_NOT_EMPTY:far, EK_ERROR:far, EK_FIND_CURSOR:far, EK_FIND_CURSOR_LINE:far
	extrn	EK_GET_COLUMN:far, EK_LOAD_EDIT:far, EK_LOAD_SEGMENT:far, EK_NEXT_COMMAND_BYTE:far
ifdef	TC101
	extrn	HANDLEADDRESS:far
else
	extrn	EK_NOTE_PLACE:far, HANDLEADDRESS:far
endif

	end
