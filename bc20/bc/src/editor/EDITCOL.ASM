; /* target: ovr381 */
; /* place: EDIT1_TEXT ovr381:0CD8 */
; /* opts: /ml /m3 */
; EDITCOL.ASM: columns and characters. A tab goes to the next multiple of tabSize

	locals
	include EDIT.INC

	extrn	FindCursorLine:far, LoadEdit:far, LoadText:far

EDIT1_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT1_TEXT, ds:EDITDATA, ss:DGROUP
	public	ColumnOfChar, FindCursor, WidthOfLine

; ES:DI = the line at ES:BX, ES:BX = its character that covers column AX, which counts from 0 here. Carry: AX is
; inside a tab. AX = 0, or how many columns AX is behind the end of the line, or behind the begin of the tab
CharAtColumn	proc	near
	call	LoadText
	push	si
	mov	cx, es:[bx].lineLength
	mov	di, bx
	lea	bx, [bx].lineText
	mov	dx, ax
	sub	ax, ax
	jcxz	@@found
@@next:
	cmp	ax, dx
	jae	@@found
	cmp	byte ptr es:[bx].lineLength, 9
	je	@@tab
	inc	bx
	inc	ax
	loop	@@next
	jmp	@@found
@@tab:
	mov	si, ax
	push	dx
	push	cx
	mov	cx, win.tabSize
	cmp	cx, 1
	jg	@@tabStop
	inc	ax
	jmp	@@tabbed
@@tabStop:
	add	ax, cx
	push	ax
	sub	dx, dx
	div	cx
	pop	ax
	sub	ax, dx
@@tabbed:
	pop	cx
	pop	dx
	inc	bx
	loop	@@next
@@found:
	xchg	dx, ax
	sub	ax, dx			; how far behind
	jae	@@leave
	dec	bx
	add	ax, dx
	sub	ax, si
@@leave:
	pop	si
	ret
CharAtColumn	endp

; AX = the columns of the line of the cursor
WidthOfLine	proc	far
	EDITPROC
	push	di
	call	FindCursorLine
	call	LoadText
	mov	ax, 0			; the carry flag stays
	jb	@@leave
	cmp	bx, dx
	jae	@@leave
	dec	ax			; no line has 65535: AX = minus the width, less 1
	call	CharAtColumn
	not	ax
@@leave:
	pop	di
	LEAVEPROC
WidthOfLine	endp

; ES:BX = the character at the cursor, ES:DI = its line, AX as CharAtColumn has it. Carry: there is no text
FindCursor	proc	far
	EDITPROC
	call	FindCursorLine
	call	LoadText
	jb	@@none
	mov	di, bx
	cmp	bx, dx			; the line after the last one
	mov	ax, win.column
	jae	@@behind
	dec	ax
	call	CharAtColumn
	clc
	jmp	@@leave
@@behind:
	dec	ax
	jmp	@@leave
@@none:
	sub	ax, ax
	mov	es, ax
	mov	di, ax
	mov	bx, ax
	stc
@@leave:
	LEAVEPROC
FindCursor	endp

; AX = the column, from 1, of the character at ES:BX in the line at ES:DI
ColumnOfChar	proc	far
	EDITPROC
	call	LoadText
	sub	ax, ax
	cmp	di, bx
	je	@@first
	mov	cx, bx
	lea	bx, [di].lineText
	sub	cx, bx
	jcxz	@@first
@@next:
	cmp	byte ptr es:[bx].lineLength, 9
	je	@@tab
	inc	bx
	inc	ax
	loop	@@next
	inc	ax
	jmp	@@leave
@@tab:
	push	cx
	mov	cx, win.tabSize
	cmp	cx, 1
	jg	@@tabStop
	inc	ax
	jmp	@@tabbed
@@tabStop:
	add	ax, cx
	sub	dx, dx
	push	ax
	div	cx
	pop	ax
	sub	ax, dx
@@tabbed:
	pop	cx
	inc	bx
	loop	@@next
@@first:
	inc	ax
@@leave:
	LEAVEPROC
ColumnOfChar	endp

EDIT1_TEXT	ends
	end
