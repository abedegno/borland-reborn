; /* target: ovr381 */
; /* place: EDIT1_TEXT ovr381:0105 */
; /* opts: /ml /m3 */
; /* in 3.0: 66 at 010D */
; EDITDENT.ASM: the blanks that a line begins with, and moving the lines of the block by one column

	locals
	include EDIT.INC

	extrn	EK_BACKSPACE_DELETE:far, EK_BLOCK_VISIBLE:far, EK_CENTER_FIX_SCREEN_POS:far
	extrn	EK_CLEAN_LINE_UP:far, EK_FIND_CURSOR_LINE:far, EK_LOAD_EDIT:far
	extrn	EK_LOAD_SEGMENT:far, EK_MOVE_TO_BLOCK_BEG:far

EDIT1_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT1_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
	extrn	EK_INSERT_BLANK:far
	public	EK_FIRST_CHAR, MCMD_INDENT_BLOCK, MCMD_OUTDENT_BLOCK

; puts the cursor on the first character of the line at ES:DI that is neither blank nor tab. DX = how many columns
; are before it, ES:BX = it, CX = how many characters from it on
ToFirstChar	proc	near
	lea	bx, [di].lineText
	mov	cx, es:[di].lineLength
	sub	dx, dx
	jcxz	@@done
	mov	ax, 9*256+' '
@@next:
	cmp	byte ptr es:[bx], al
	jne	@@tab
	inc	dx
	inc	bx
	loop	@@next
	jmp	@@done
@@tab:
	cmp	byte ptr es:[bx], ah
	jne	@@done
	push	cx
	mov	cx, ds:win.tabSize
	cmp	cx, 1
	jg	@@tabStop
	inc	dx
	jmp	@@tabbed
@@tabStop:
	add	dx, cx
	push	dx
	mov	ax, dx
	sub	dx, dx
	div	cx
	pop	ax
	sub	ax, dx
	mov	dx, ax
@@tabbed:
	pop	cx
	mov	ax, 9*256+' '
	inc	bx
	loop	@@next
@@done:
	inc	dx
	mov	ds:win.column, dx
	dec	dx
	clc
	ret
ToFirstChar	endp

; the same for the line of the cursor. Carry: there is none
EK_FIRST_CHAR	proc	far
	EDITPROC
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	mov	di, bx
	cmp	bx, dx
	je	@@none
	call	ToFirstChar
	jmp	@@leave
@@none:
	stc
@@leave:
	LEAVEPROC
EK_FIRST_CHAR	endp

; command: a blank before the first character of each line of the block
MCMD_INDENT_BLOCK	proc	far
	EDITPROC
	call	EK_BLOCK_VISIBLE
	call	EK_LOAD_EDIT
	je	@@leave
ifndef	TC101
	push	ds:win.options
	and	ds:win.options, not REPLACE_BLOCK
endif
	mov	ax, ds:win.blockLine
	mov	ds:win.line, ax
@@next:
	mov	ax, ds:win.line
	cmp	ax, ds:win.endLine
	jb	@@line
	ja	@@done
	cmp	ds:win.endColumn, 1
	jbe	@@done
@@line:
	call	EK_FIRST_CHAR
	call	EK_LOAD_EDIT
	jb	@@done
	jcxz	@@nextLine
	or	ds:win.redraw, DRAW_BELOW
	mov	byte ptr ds:key, ' '
	push	ds:win.blockColumn		; EK_INSERT_BLANK must not move the beginning of the block
	call	EK_INSERT_BLANK
	call	EK_LOAD_EDIT
	pop	ds:win.blockColumn
@@nextLine:
	call	EK_CLEAN_LINE_UP
	call	EK_LOAD_EDIT
	inc	ds:win.line
	jne	@@next
@@done:
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_CENTER_FIX_SCREEN_POS
ifndef	TC101
	call	EK_LOAD_EDIT
	pop	ds:win.options
endif
@@leave:
	LEAVEPROC
MCMD_INDENT_BLOCK	endp

; command: takes a column away there. A tab becomes blanks, one less than it was wide
MCMD_OUTDENT_BLOCK	proc	far
	EDITPROC
	call	EK_BLOCK_VISIBLE
	call	EK_LOAD_EDIT
	jne	@@visible
	jmp	@@leave
@@visible:
ifndef	TC101
	push	ds:win.options
	and	ds:win.options, not REPLACE_BLOCK
endif
	mov	ax, ds:win.blockLine
	mov	ds:win.line, ax
@@next:
	mov	ax, ds:win.line
	cmp	ax, ds:win.endLine
	jb	@@line
	ja	@@jumpDone
	cmp	ds:win.endColumn, 1
	ja	@@line
@@jumpDone:
	jmp	@@done
@@line:
	call	EK_FIRST_CHAR
	call	EK_LOAD_SEGMENT
	jb	@@done
	jcxz	@@nextLine
	test	dx, dx
	je	@@nextLine
	or	ds:win.redraw, DRAW_BELOW
	cmp	byte ptr es:[bx-1], 9
	jne	@@deleteBlank
	dec	dx
	mov	byte ptr es:[bx-1], ' '
	mov	bx, di
	push	dx
	call	ToFirstChar
	pop	ax
	sub	ax, dx
	mov	cx, ax
	je	@@nextLine
	jb	@@deleteBlank
@@blanks:
	mov	byte ptr ds:key, ' '
	push	cx
	call	EK_INSERT_BLANK
	pop	cx
	loop	@@blanks
	jmp	@@nextLine
@@deleteBlank:
	call	EK_BACKSPACE_DELETE
@@nextLine:
	call	EK_CLEAN_LINE_UP
	call	EK_LOAD_EDIT
	inc	ds:win.line
	je	@@done
	jmp	@@next
@@done:
	call	EK_MOVE_TO_BLOCK_BEG
	call	EK_CENTER_FIX_SCREEN_POS
ifndef	TC101
	call	EK_LOAD_EDIT
	pop	ds:win.options
endif
@@leave:
	LEAVEPROC
MCMD_OUTDENT_BLOCK	endp

EDIT1_TEXT	ends
	end
