; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:1EE9 */
; /* opts: /ml /m3 */
; /* in 3.0: 67 at 20D6 */
; EDITTAB.ASM: commands that write more than one character

	locals
	include EDIT.INC

	extrn	EK_CENTER_FIX_SCREEN_POS:far, EK_FIND_CURSOR:far, EK_GET_COLUMN:far
	extrn	EK_INSERT_LITERAL:far, EK_LOAD_EDIT:far, EK_NEXT_COMMAND_BYTE:far
	extrn	EK_TYPE_CHAR:far, EK_WIDTH_OF_LINE:far

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
	extrn	EK_CHECK_WHITESPACE:far
	public	MCMD_INSERT_STRING, MCMD_INSERT_TEXT, MCMD_SMART_TAB

; command: argument = a string with 0 at the end
MCMD_INSERT_STRING	proc	far
	EDITPROC
	sub	si, si
@@next:
	les	bx, dword ptr ds:argument
	mov	al, es:[bx+si]
	cmp	al, 0
	je	@@done
	mov	byte ptr ds:key, al
	push	si
	call	EK_INSERT_LITERAL
	call	EK_LOAD_EDIT
	pop	si
	inc	si
	jmp	@@next
@@done:
	LEAVEPROC
MCMD_INSERT_STRING	endp

; command: the string that follows in the macro
MCMD_INSERT_TEXT	proc	far
	EDITPROC
	push	ds:win.options
ifdef	TC101
	and	ds:win.options, not OVERWRITE_MODE
else
	and	ds:win.options, not (OVERWRITE_MODE or OPTIMAL_FILL)
endif
	or	ds:win.options, TAB_MODE or KEEP_PLACES
@@next:
	call	EK_NEXT_COMMAND_BYTE
	call	EK_LOAD_EDIT
	cmp	al, 0
	je	@@done
	mov	byte ptr ds:key, al
	call	EK_TYPE_CHAR
	call	EK_LOAD_EDIT
	jmp	@@next
@@done:
	pop	ds:win.options
	LEAVEPROC
MCMD_INSERT_TEXT	endp

; command: a tab with TAB_MODE. Else blanks up to the place where a word begins in the nearest line above that is
; long enough, or to the next multiple of tabSize
MCMD_SMART_TAB	proc	far
	EDITPROC
	test	ds:win.options, TAB_MODE
	je	@@blanks
	mov	byte ptr ds:key, 9
	call	EK_TYPE_CHAR
	jmp	@@done
@@blanks:
	mov	ax, ds:win.column
	push	ax
	mov	cx, ds:win.tabSize
	cmp	cx, 1
	jg	@@tabStop
	inc	ax
	jmp	@@haveStop
@@tabStop:
	add	ax, cx
	push	ax
	dec	ax
	sub	dx, dx
	div	cx
	pop	ax
	sub	ax, dx
@@haveStop:
	pop	cx
	push	ds:win.line
	push	ax
@@previous:
	dec	ds:win.line
	je	@@noLine
	call	EK_WIDTH_OF_LINE
	call	EK_LOAD_EDIT
	test	ax, ax
	je	@@previous
	cmp	ax, ds:win.column
	ja	@@found
@@noLine:
	pop	ax
	jmp	@@insert
@@found:
	call	EK_FIND_CURSOR
	dec	bx
@@word:
	inc	bx
	call	EK_CHECK_WHITESPACE
	jb	@@haveColumn
	jne	@@word
@@gap:
	inc	bx
	call	EK_CHECK_WHITESPACE
	je	@@gap
@@haveColumn:
	call	EK_GET_COLUMN
	call	EK_LOAD_EDIT
	pop	bx
	cmp	ax, ds:win.column
	ja	@@insert
	mov	ax, bx			; no word begins behind the cursor
@@insert:
	pop	ds:win.line
	sub	ax, ds:win.column
	mov	cx, ax
@@nextBlank:
	push	cx
	mov	byte ptr ds:key, ' '
	call	EK_TYPE_CHAR
	call	EK_LOAD_EDIT
	pop	cx
	jb	@@done
	loop	@@nextBlank
@@done:
	call	EK_CENTER_FIX_SCREEN_POS
	LEAVEPROC
MCMD_SMART_TAB	endp

EDIT2_TEXT	ends
	end
