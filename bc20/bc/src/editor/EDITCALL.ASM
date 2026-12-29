; /* target: ovr380 */
; /* place: EDIT0_TEXT ovr380:0000 */
; /* place: _BSS DS:8760 */
; /* opts: /ml /m3 */
; EDITCALL.ASM: the entry of the editor engine. The engine came as a unit of its own: it knows nothing of the IDE
; but some functions that it calls, and the IDE calls nothing else in it.

	locals
	include EDIT.INC

_BSS	segment	word public 'BSS'
	public	editorWindow, editData, errorFrame
editorWindow	dd	?		; the window of the call: offset and handle of its record
editData	dd	?		; the word that has the segment of its data, see EDIT.INC
errorFrame	dw	?		; BP of CallEditor, for EditError
	extrn	NOMEMORYMODE:word
_BSS	ends

	extrn	ClearText:far, HANDLEADDRESS:far, HEAP_MODE_SET_BIT5:far, KEEPNODEINMEMORY:far
	extrn	LoadEdit:far, TAKEEDITBLOCK:far

EDIT_SIZE	equ	800h		; of EDITDATA at first; GrowEdit makes it larger
TEXT_SIZE	equ	2000h

EDIT0_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT0_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	CheckPlace:far, DoCommand:far, KeyCommand:far, PaintScreen:far, ReleaseText:far
	public	_CallEditor

; what the first bytes mean is not known; no code of the IDE reads them
editorMark	db	'$*$*$*', 1, '@', 1, 1, 'TEDIT', 0

; int cdecl CallEditor(EDWINDOW far *window, int command, ...). The segment of the pointer is a handle. When the
; high byte of the command is 0FFh, the low one is a command of the table in EDITCMDS.ASM, else it is a key as
; the BIOS gives it. The commands have up to 10 bytes of arguments.
; Returns 0, or what the command left in result: a command of the IDE that the key stands for, -1 when it could
; not be done, or -2 after an error that errorRoutine was told
_CallEditor	proc	far
	push	bp
	mov	bp, sp
	mov	ax, DGROUP
	mov	ds, ax
	push	ds:errorFrame
	push	word ptr ds:editorWindow+2
	push	word ptr ds:editorWindow
	push	word ptr ds:editData+2
	push	word ptr ds:editData
	push	si
	push	di
	les	ax, [bp+6]
	mov	word ptr ds:editorWindow+2, es
	mov	word ptr ds:editorWindow, ax
	push	ax
	push	es
	call	HANDLEADDRESS
	mov	es, dx
	pop	si
	les	bx, es:[si].edit
	mov	dx, es
	test	dx, dx
	je	@@newText
	jmp	@@haveText
; a new text: its data
@@newText:
	mov	ax, EDIT_SIZE
	push	ax
	call	TAKEEDITBLOCK
	mov	word ptr ds:editData, ax
	mov	word ptr ds:editData+2, dx
	mov	bx, ax
	or	ax, dx
	jne	@@allocated
@@noMemory:
	push	word ptr ds:editorWindow+2
	call	HANDLEADDRESS
	mov	si, word ptr ds:editorWindow
	mov	es, dx
	mov	ax, -2
	push	ax
	cmp	word ptr es:[si].errorRoutine+2, 0
	je	@@1
	mov	ax, NO_ROOM
	push	ax
	call	es:[si].errorRoutine
@@1:
	jmp	@@leave
@@allocated:
	push	dx
	push	bx
	push	dx
	push	bx
	call	KEEPNODEINMEMORY
	pop	bx
	pop	dx
	mov	es, dx
	mov	ax, es:[bx]
	cmp	ax, SWAPPED_OUT
	jbe	@@noMemory
	mov	es, ax
	xor	di, di
	push	di
	xor	ax, ax
	mov	cx, EDIT_SIZE / 2
	cld
	rep stosw
	pop	di
	mov	es:[di+textSize], TEXT_SIZE
	mov	es:[di+editSize], EDIT_SIZE
	mov	ax, offset texts
	mov	es:[di+textsEnd], ax
	mov	es:[di+current], ax
	mov	es:[di+firstLine], 1
	mov	es:[di+foundColumn], -1
	push	dx
	push	bx
	push	word ptr ds:editorWindow+2
	call	HANDLEADDRESS
	mov	si, word ptr ds:editorWindow
	pop	ax
	pop	bx
	mov	es, dx
	mov	word ptr es:[si].edit, ax
	mov	word ptr es:[si].edit+2, bx
	jmp	@@copy
@@haveText:
	mov	word ptr ds:editData, bx
	mov	word ptr ds:editData+2, dx
	push	dx
	push	bx
	call	KEEPNODEINMEMORY
@@copy:
	push	word ptr ds:editorWindow+2
	call	HANDLEADDRESS
	mov	si, word ptr ds:editorWindow
	les	bx, ds:editData
	mov	ax, es:[bx]
	cmp	ax, SWAPPED_OUT
	ja	@@2
	jmp	@@noMemory
@@2:
	mov	es, ax
	sub	di, di
	mov	ds, dx
	mov	cx, size EDWINDOW / 2
	cld
	rep movsw			; the window
	lea	si, [bp+6]
	mov	di, offset callWindow
	mov	cx, 8
	push	ss
	pop	ds
	rep movsw			; and the arguments
	push	ss
	pop	ds
	push	ds:NOMEMORYMODE
	mov	ds:NOMEMORYMODE, 2	; the heap returns, and the engine looks at what it got
; EditError jumps to failed from any depth
	mov	ax, offset @@failed
	push	cs
	push	ax
	push	bp
	mov	bp, sp
	mov	ds:errorFrame, bp
	push	es
	pop	ds
	cmp	win.tabSize, 1
	adc	win.tabSize, 0		; 0 counts as 1
	call	CheckPlace
	call	LoadEdit
	mov	ax, win.line
	mov	paintLine, ax		; painted before and after
	mov	ax, key
	cmp	ah, 0ffh
	je	@@command
	call	KeyCommand
	jmp	@@returned
@@command:
	call	DoCommand
	jmp	@@returned
@@failed:
	call	ClearText
	call	LoadEdit
	or	status, MODIFIED or MODIFIED_NOW
	call	PaintScreen
	call	LoadEdit
	mov	ax, NO_ROOM
	mov	result, ax
	or	failures, al
	mov	ax, -2
	jmp	@@finish
@@returned:
	mov	sp, bp
	pop	bp
	pop	di			; the address of failed
	pop	di
@@finish:
	push	ss
	pop	ds
	pop	ds:NOMEMORYMODE
	push	ax
	call	ReleaseText
	push	ss
	pop	ds
	push	word ptr ds:editorWindow+2
	call	HANDLEADDRESS
	mov	es, dx
	mov	di, word ptr ds:editorWindow
	lds	bx, ds:editData
	mov	ds, [bx]
	sub	si, si
	mov	cx, size EDWINDOW / 2
	cld
	rep movsw
	cmp	failures, 0
	je	@@leave
	cmp	word ptr win.errorRoutine+2, 0
	je	@@leave
; tells the IDE. After an error the block of the text is gone, but the window goes on with an empty one
	push	ds
	pop	es
	mov	ax, result
	push	ax
	push	ss
	pop	ds
	call	es:win.errorRoutine
@@leave:
	push	ss
	pop	ds
	les	di, ds:editData
	mov	ax, es
	test	ax, ax
	je	@@3
	push	es
	push	di
	call	HEAP_MODE_SET_BIT5
@@3:
	pop	ax
	pop	di
	pop	si
	push	ss
	pop	ds
	pop	word ptr ds:editData
	pop	word ptr ds:editData+2
	pop	word ptr ds:editorWindow
	pop	word ptr ds:editorWindow+2
	pop	ds:errorFrame
	LEAVEPROC
_CallEditor	endp

EDIT0_TEXT	ends
	end
