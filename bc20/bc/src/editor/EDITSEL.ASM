; /* target: ovr380 */
; /* place: EDIT0_TEXT ovr380:0B99 */
; /* opts: /ml /m3 */
; EDITSEL.ASM: is there a block that the user can see?

	locals
	include EDIT.INC

	extrn	FindCursor:far, LoadEdit:far

EDIT0_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT0_TEXT, ds:EDITDATA, ss:DGROUP
	public	BlockNotEmptyFar, BlockVisible

; AX = 1 when the block has at least one character, else 0; the zero flag too
BlockNotEmpty	proc	near
	mov	ax, win.blockLine
	cmp	ax, win.endLine
	je	@@sameLine
	ja	@@no
	test	ax, ax
	je	@@no
	xor	ax, ax			; the block begins in an earlier line, so only places that are not set count
	cmp	ax, win.blockColumn
	jge	@@no
	cmp	ax, win.endColumn
	jge	@@no
@@yes:
	inc	ax
	jmp	@@leave
@@sameLine:
	mov	ax, win.blockColumn
	cmp	ax, win.endColumn
	jge	@@no
	test	ax, ax
	jge	@@yes
@@no:
	sub	ax, ax
@@leave:
	ret
BlockNotEmpty	endp

; The same, but 0 when the block is hidden or when the next character would not go to it: with REPLACE_BLOCK
; the block is a selection, which must begin or end at the cursor
BlockVisible	proc	far
	EDITPROC
	test	win.options, HIDE_BLOCK
	jne	@@no
	test	win.options, REPLACE_BLOCK
	je	@@visible
	sub	bx, bx
	mov	cx, bx			; BX and CX: the columns of those ends of the block that are in the line of the cursor
	mov	ax, win.line
	cmp	ax, win.blockLine
	jne	@@checkEnd
	mov	bx, win.blockColumn
@@checkEnd:
	cmp	ax, win.endLine
	jne	@@compare
	mov	cx, win.endColumn
@@compare:
	mov	ax, bx
	or	ax, cx
	je	@@no
	push	bx
	push	cx
	call	FindCursor
	call	LoadEdit
	pop	ax			; AX = the end's column, CX = the begin's
	pop	cx
	jb	@@no
	test	di, di
	je	@@no
	sub	bx, di
	je	@@no
	sub	bx, 4
	cmp	ax, bx
	je	@@visible
	cmp	cx, bx
	jne	@@no
@@visible:
	call	BlockNotEmpty
	jmp	@@leave
@@no:
	sub	ax, ax
@@leave:
	LEAVEPROC
BlockVisible	endp

; BlockNotEmpty for other modules
BlockNotEmptyFar	proc	far
	EDITPROC
	call	BlockNotEmpty
	LEAVEPROC
BlockNotEmptyFar	endp

EDIT0_TEXT	ends
	end
