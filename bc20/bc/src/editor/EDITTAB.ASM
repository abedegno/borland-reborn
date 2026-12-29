; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:1EE9 */
; /* opts: /ml /m3 */
; EDITTAB.ASM: commands that write more than one character

	locals
	include EDIT.INC

	extrn	ColumnOfChar:far, FindCursor:far, InsertKey:far, InsertPlain:far, LoadEdit:far
	extrn	NextMacroByte:far, ShowCursor:far, WidthOfLine:far

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	IsBlank:far
	public	InsertString, InsertText, SmartTab

; command: argument = a string with 0 at the end
InsertString	proc	far
	EDITPROC
	sub	si, si
@@next:
	les	bx, dword ptr argument
	mov	al, es:[bx+si]
	cmp	al, 0
	je	@@done
	mov	byte ptr key, al
	push	si
	call	InsertPlain
	call	LoadEdit
	pop	si
	inc	si
	jmp	@@next
@@done:
	LEAVEPROC
InsertString	endp

; command: the string that follows in the macro
InsertText	proc	far
	EDITPROC
	push	win.options
	and	win.options, not (INSERT_MODE or OPTIMAL_FILL)
	or	win.options, TAB_MODE or KEEP_PLACES
@@next:
	call	NextMacroByte
	call	LoadEdit
	cmp	al, 0
	je	@@done
	mov	byte ptr key, al
	call	InsertKey
	call	LoadEdit
	jmp	@@next
@@done:
	pop	win.options
	LEAVEPROC
InsertText	endp

; command: a tab with TAB_MODE. Else blanks up to the place where a word begins in the nearest line above that is
; long enough, or to the next multiple of tabSize
SmartTab	proc	far
	EDITPROC
	test	win.options, TAB_MODE
	je	@@blanks
	mov	byte ptr key, 9
	call	InsertKey
	jmp	@@done
@@blanks:
	mov	ax, win.column
	push	ax
	mov	cx, win.tabSize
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
	push	win.line
	push	ax
@@previous:
	dec	win.line
	je	@@noLine
	call	WidthOfLine
	call	LoadEdit
	test	ax, ax
	je	@@previous
	cmp	ax, win.column
	ja	@@found
@@noLine:
	pop	ax
	jmp	@@insert
@@found:
	call	FindCursor
	dec	bx
@@word:
	inc	bx
	call	IsBlank
	jb	@@haveColumn
	jne	@@word
@@gap:
	inc	bx
	call	IsBlank
	je	@@gap
@@haveColumn:
	call	ColumnOfChar
	call	LoadEdit
	pop	bx
	cmp	ax, win.column
	ja	@@insert
	mov	ax, bx			; no word begins behind the cursor
@@insert:
	pop	win.line
	sub	ax, win.column
	mov	cx, ax
@@nextBlank:
	push	cx
	mov	byte ptr key, ' '
	call	InsertKey
	call	LoadEdit
	pop	cx
	jb	@@done
	loop	@@nextBlank
@@done:
	call	ShowCursor
	LEAVEPROC
SmartTab	endp

EDIT2_TEXT	ends
	end
