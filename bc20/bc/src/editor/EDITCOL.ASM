; /* target: ovr381 */
; /* place: EDIT1_TEXT ovr381:0CD8 */
; /* opts: /ml /m3 */
; /* in 3.0: 66 at 0D55 */
; EDITCOL.ASM: columns and characters. A tab goes to the next multiple of tabSize

	locals
	include EDIT.INC

	extrn	EK_FIND_CURSOR_LINE:far, EK_LOAD_EDIT:far, EK_LOAD_SEGMENT:far

EDIT1_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT1_TEXT, ds:nothing, ss:DGROUP
	public	EK_FIND_CURSOR, EK_GET_COLUMN, EK_WIDTH_OF_LINE

; ES:DI = the line at ES:BX, ES:BX = its character that covers column AX, which counts from 0 here. Carry: AX is
; inside a tab. AX = 0, or how many columns AX is behind the end of the line, or behind the beginning of the tab
CharAtColumn	proc	near
	call	EK_LOAD_SEGMENT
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
	cmp	byte ptr es:[bx], 9
	je	@@tab
	inc	bx
	inc	ax
	loop	@@next
	jmp	@@found
@@tab:
	mov	si, ax
	push	dx
	push	cx
	mov	cx, ds:win.tabSize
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
EK_WIDTH_OF_LINE	proc	far
	EDITPROC
	push	di
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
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
EK_WIDTH_OF_LINE	endp

; ES:BX = the character at the cursor, ES:DI = its line, AX as CharAtColumn has it. Carry: there is no text
EK_FIND_CURSOR	proc	far
	EDITPROC
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
	jb	@@none
	mov	di, bx
	cmp	bx, dx			; the line after the last one
	mov	ax, ds:win.column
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
EK_FIND_CURSOR	endp

; AX = the column, from 1, of the character at ES:BX in the line at ES:DI
EK_GET_COLUMN	proc	far
	EDITPROC
	call	EK_LOAD_SEGMENT
	sub	ax, ax
	cmp	di, bx
	je	@@first
	mov	cx, bx
	lea	bx, [di].lineText
	sub	cx, bx
	jcxz	@@first
@@next:
	cmp	byte ptr es:[bx], 9
	je	@@tab
	inc	bx
	inc	ax
	loop	@@next
	inc	ax
	jmp	@@leave
@@tab:
	push	cx
	mov	cx, ds:win.tabSize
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
EK_GET_COLUMN	endp

EDIT1_TEXT	ends
	end
