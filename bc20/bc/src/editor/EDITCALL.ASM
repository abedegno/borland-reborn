; /* target: ovr380 */
; /* place: EDIT0_TEXT ovr380:0000 */
; /* place: _DATA DS:8760 */
; /* opts: /ml /m3 */
; /* in 3.0: 65 at 0000 */
; EDITCALL.ASM: the entry of the editor engine. The engine came as a unit of its own: it knows nothing of the IDE
; but some functions that it calls, and the IDE calls nothing else in it.

	locals
EDIT_VARIABLES	equ	1
	include EDIT.INC

_DATA	segment
	public	editorWindow, editData, errorFrame
editorWindow	dd	?		; the window of the call: offset and handle of its record
editData	dd	?		; the word that has the segment of its data, see EDIT.INC
errorFrame	dw	?		; BP of CallEditor, for EK_ERROR
ifdef	BC30
	public	paintUntil
paintUntil	dd	?		; clock ticks, for EDITSHOW.ASM: until then a key that waits stops the painting
		dw	?
else
		dw	3 dup (?)	; to a full paragraph; nothing uses them
endif
	extrn	NOMEMORYMODE:word
_DATA	ends

	extrn	EK_LOAD_EDIT:far, HANDLEADDRESS:far, HEAP_MODE_SET_BIT5:far
	extrn	KEEPNODEINMEMORY:far, MCMD_CLEAR_TEXT:far, TAKEEDITMEMORY:far

EDIT_SIZE	equ	800h		; of EDITDATA at first; EK_GROW_BUFFER makes it larger
TEXT_SIZE	equ	2000h

EDIT0_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT0_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
	extrn	EK_CHECK_PLACE:far, EK_DO_KEY:far, EK_RUN_CMD:far, EK_UNLOCK_THIS_SEGMENT:far
ifdef	TC101
	extrn	EK_PAINT_ALL_WINDOWS:far
endif
	extrn	MCMD_PAINT_SCREEN:far
	public	_CallEditor

; what the first bytes mean is not known; no code of the IDE reads them
ifdef	TC101
editorMark	db	'$*$*$*', 1, 13, 1, 1, 'TEDIT', 0
elseifdef	BC30
editorMark	db	'$*$*$*', 1, 'l', 1, 1, 'TEDIT', 0
else
editorMark	db	'$*$*$*', 1, '@', 1, 1, 'TEDIT', 0
endif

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
	assume	ds:DGROUP
	push	errorFrame
	push	word ptr editorWindow+2
	push	word ptr editorWindow
	push	word ptr editData+2
	push	word ptr editData
	push	si
	push	di
ifdef	BC30
	FAR_POINTER	ax, [bp+6]
	mov	word ptr editorWindow+2, dx
	mov	word ptr editorWindow, ax
	push	ax
	push	dx
else
	les	ax, [bp+6]
	mov	word ptr editorWindow+2, es
	mov	word ptr editorWindow, ax
	push	ax
	push	es
endif
	call	HANDLEADDRESS
	mov	es, dx
	pop	si
	FAR_POINTER	bx, es:[si].edit
	test	dx, dx
	je	@@newText
	jmp	@@haveText
; a new text: its data
@@newText:
	mov	ax, EDIT_SIZE
	push	ax
	call	TAKEEDITMEMORY
	mov	word ptr editData, ax
	mov	word ptr editData+2, dx
	mov	bx, ax
	or	ax, dx
	jne	@@allocated
@@noMemory:
	push	word ptr editorWindow+2
	call	HANDLEADDRESS
	mov	si, word ptr editorWindow
	mov	es, dx
	mov	ax, ENGINE_ERROR
	push	ax
	cmp	word ptr es:[si].errorRoutine+2, 0
	je	@@told
	mov	ax, NO_ROOM
	push	ax
	call	es:[si].errorRoutine
@@told:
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
ifdef	BC30
	IS_PRESENT	<word ptr es:[bx]>
	je	@@noMemory
	mov	es, es:[bx]
else
	mov	ax, es:[bx]
	cmp	ax, SWAPPED_OUT
	jbe	@@noMemory
	mov	es, ax
endif
	xor	di, di
	push	di
	xor	ax, ax
	mov	cx, EDIT_SIZE / 2
	cld
	rep stosw
	pop	di
	mov	es:[di+ds:textSize], TEXT_SIZE
	mov	es:[di+ds:editSize], EDIT_SIZE
	mov	ax, offset texts
	mov	es:[di+ds:textsEnd], ax
	mov	es:[di+ds:current], ax
	mov	es:[di+ds:firstLine], 1
	mov	es:[di+ds:foundColumn], -1
	push	dx
	push	bx
	push	word ptr editorWindow+2
	call	HANDLEADDRESS
	mov	si, word ptr editorWindow
	pop	ax
	pop	bx
	mov	es, dx
	mov	word ptr es:[si].edit, ax
	mov	word ptr es:[si].edit+2, bx
	jmp	@@copy
@@haveText:
	mov	word ptr editData, bx
	mov	word ptr editData+2, dx
	push	dx
	push	bx
	call	KEEPNODEINMEMORY
@@copy:
	push	word ptr editorWindow+2
	call	HANDLEADDRESS
	mov	si, word ptr editorWindow
	les	bx, editData
ifdef	BC30
	IS_PRESENT	<word ptr es:[bx]>
	jne	@@inMemory
	jmp	@@noMemory
@@inMemory:
	mov	es, es:[bx]
else
	mov	ax, es:[bx]
	cmp	ax, SWAPPED_OUT
	ja	@@inMemory
	jmp	@@noMemory
@@inMemory:
	mov	es, ax
endif
	sub	di, di
	mov	ds, dx
	assume	ds:nothing
	mov	cx, size EDWINDOW / 2
	cld
	rep movsw			; the window
	lea	si, [bp+6]
	mov	di, offset callWindow
	mov	cx, 8
	push	ss
	pop	ds
ifndef	TC101
	rep movsw			; and the arguments
	push	ss
	pop	ds
endif
	assume	ds:DGROUP
	push	NOMEMORYMODE
	mov	NOMEMORYMODE, 2	; the heap returns, and the engine looks at what it got
; EK_ERROR jumps to failed from any depth
	mov	ax, offset @@failed
	push	cs
	push	ax
	push	bp
	mov	bp, sp
	mov	errorFrame, bp
ifdef	TC101
	rep movsw			; and the arguments
endif
	push	es
	pop	ds
	assume	ds:nothing
	cmp	ds:win.tabSize, 1
	adc	ds:win.tabSize, 0		; 0 counts as 1
	call	EK_CHECK_PLACE
	call	EK_LOAD_EDIT
	mov	ax, ds:win.line
	mov	ds:paintLine, ax		; painted before and after
	mov	ax, ds:key
	cmp	ah, 0ffh
	je	@@command
	call	EK_DO_KEY
	jmp	@@returned
@@command:
	call	EK_RUN_CMD
	jmp	@@returned
@@failed:
	call	MCMD_CLEAR_TEXT
	call	EK_LOAD_EDIT
	or	ds:status, MODIFIED or MODIFIED_NOW
	call	MCMD_PAINT_SCREEN
	call	EK_LOAD_EDIT
	mov	ax, NO_ROOM
	mov	ds:result, ax
	or	ds:failures, al
	mov	ax, ENGINE_ERROR
	jmp	@@finish
@@returned:
	mov	sp, bp
	pop	bp
	pop	di			; the address of failed
	pop	di
@@finish:
	push	ss
	pop	ds
	assume	ds:DGROUP
	pop	NOMEMORYMODE
	push	ax
	call	EK_UNLOCK_THIS_SEGMENT
	push	ss
	pop	ds
	push	word ptr editorWindow+2
	call	HANDLEADDRESS
	mov	es, dx
	mov	di, word ptr editorWindow
	lds	bx, editData
ifdef	TC101
	mov	ax, [bx]
	mov	ds, ax
	assume	ds:nothing
	sub	si, si
	mov	ax, ds:win.redraw
	and	ds:win.redraw, not DRAW_ANY
	mov	cx, size EDWINDOW / 2
	cld
	rep movsw
	mov	ds:win.redraw, ax
	call	EK_PAINT_ALL_WINDOWS	; what is still to be drawn, in the other windows with this text
	call	EK_LOAD_EDIT
else
	mov	ds, [bx]
	assume	ds:nothing
	sub	si, si
	mov	cx, size EDWINDOW / 2
	cld
	rep movsw
endif
	cmp	ds:failures, 0
	je	@@leave
	cmp	word ptr ds:win.errorRoutine+2, 0
	je	@@leave
; tells the IDE. After an error the block of the text is gone, but the window goes on with an empty one
	push	ds
	pop	es
	mov	ax, ds:result
	push	ax
	push	ss
	pop	ds
	call	es:win.errorRoutine
@@leave:
	push	ss
	pop	ds
	assume	ds:DGROUP
ifdef	BC30
	mov	ax, word ptr editData+2
	mov	di, word ptr editData
	test	ax, ax
	je	@@unlocked
	push	ax
else
	les	di, editData
	mov	ax, es
	test	ax, ax
	je	@@unlocked
	push	es
endif
	push	di
	call	HEAP_MODE_SET_BIT5
@@unlocked:
	pop	ax
	pop	di
	pop	si
	push	ss
	pop	ds
	pop	word ptr editData
	pop	word ptr editData+2
	pop	word ptr editorWindow
	pop	word ptr editorWindow+2
	pop	errorFrame
	LEAVEPROC
_CallEditor	endp
	assume	ds:nothing

EDIT0_TEXT	ends
	end
