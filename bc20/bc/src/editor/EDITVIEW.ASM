; /* target: ovr380 */
; /* place: EDIT0_TEXT ovr380:05EF */
; /* opts: /ml /m3 */
; EDITVIEW.ASM: the cursor, the lines of the text and the part of it that the window shows

	locals
	include EDIT.INC

	extrn	LoadEdit:far

EDIT0_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT0_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	FindText:far
	public	CenterFixScreenPos, CheckPlace, LineFollows, ShowCursor

; carry: the present line is the last one
LineFollows	proc	far
	EDITPROC
	push	di
	push	bx
	mov	ax, win.line
	inc	ax
	call	FindText
	call	LoadEdit
	jb	@@leave
; FindLine gave BX the TEXT and CX the lines before the present one
	cmp	cx, [bx].textLines
	stc
	je	@@leave
	clc
@@leave:
	pop	bx
	pop	di
	LEAVEPROC
LineFollows	endp

; when the cursor is outside the window, it comes into its middle, or three quarters to the right
ScrollToMiddle	proc	near
	call	CheckPlace
	call	LoadEdit
	mov	ax, win.line
	sub	ax, win.topLine
	jb	@@away
	cmp	ax, win.rows
	jb	@@columns
@@away:
	mov	ax, win.rows
	dec	ax
	shr	ax, 1
	neg	ax
	add	ax, win.line
	jg	@@set
	mov	ax, 1
@@set:
	mov	win.topLine, ax
	jmp	@@wide
@@columns:
	mov	ax, win.column
	cmp	ax, 1
	adc	ax, 0
	mov	win.column, ax
	sub	ax, win.leftColumn
	jb	@@wide
	sub	ax, win.columns
	jb	@@leave
@@wide:
	mov	win.leftColumn, 1
	mov	ax, win.columns
	cmp	win.column, ax
	jb	@@leave
	shr	ax, 1
	mov	cx, ax
	shr	ax, 1
	add	ax, cx
	neg	ax
	add	ax, win.column
	mov	win.leftColumn, ax
@@leave:
	ret
ScrollToMiddle	endp

; the same for other modules
ShowCursor	proc	far
	EDITPROC
	call	ScrollToMiddle
	LEAVEPROC
ShowCursor	endp

; and as a command
CenterFixScreenPos	proc	far
	EDITPROC
	call	ScrollToMiddle
	LEAVEPROC
CenterFixScreenPos	endp

; line and column get values that the text has: a line behind the end becomes the last one, 0 becomes 1
CheckPlace	proc	far
	EDITPROC
	cmp	win.column, 0
	jne	@@line
	mov	win.column, 1
@@line:
	mov	ax, win.line
	test	ax, ax
	je	@@empty
	call	FindText
	call	LoadEdit
	jb	@@empty
	mov	ax, firstLine
	add	ax, [bx].textLines
	dec	ax
	je	@@empty
	cmp	ax, win.line
	jae	@@leave
	jmp	@@set
@@empty:
	mov	ax, 1
@@set:
	mov	win.line, ax
	mov	paintLine, ax
	mov	win.column, 1
@@leave:
	LEAVEPROC
CheckPlace	endp

EDIT0_TEXT	ends
	end
