; /* target: ovr380 */
; /* place: EDIT0_TEXT ovr380:05EF */
; /* opts: /ml /m3 */
; EDITVIEW.ASM: the cursor, the lines of the text and the part of it that the window shows

	locals
	include EDIT.INC

	extrn	EK_LOAD_EDIT:far

EDIT0_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT0_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	EK_FIND_LINE_SEGMENT:far
	public	EK_CENTER_FIX_SCREEN_POS, EK_CHECK_LAST_LINE, EK_CHECK_PLACE
	public	MCMD_CENTER_FIX_SCREEN_POS

; carry: the present line is the last one
EK_CHECK_LAST_LINE	proc	far
	EDITPROC
	push	di
	push	bx
	mov	ax, win.line
	inc	ax
	call	EK_FIND_LINE_SEGMENT
	call	EK_LOAD_EDIT
	jb	@@leave
; EK_FIND_A_LINE gave BX the TEXT and CX the lines before the present one
	cmp	cx, [bx].textLines
	stc
	je	@@leave
	clc
@@leave:
	pop	bx
	pop	di
	LEAVEPROC
EK_CHECK_LAST_LINE	endp

; when the cursor is outside the window, it comes into its middle, or three quarters to the right
ScrollToMiddle	proc	near
	call	EK_CHECK_PLACE
	call	EK_LOAD_EDIT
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
EK_CENTER_FIX_SCREEN_POS	proc	far
	EDITPROC
	call	ScrollToMiddle
	LEAVEPROC
EK_CENTER_FIX_SCREEN_POS	endp

; and as a command
MCMD_CENTER_FIX_SCREEN_POS	proc	far
	EDITPROC
	call	ScrollToMiddle
	LEAVEPROC
MCMD_CENTER_FIX_SCREEN_POS	endp

; line and column get values that the text has: a line behind the end becomes the last one, 0 becomes 1
EK_CHECK_PLACE	proc	far
	EDITPROC
	cmp	win.column, 0
	jne	@@line
	mov	win.column, 1
@@line:
	mov	ax, win.line
	test	ax, ax
	je	@@empty
	call	EK_FIND_LINE_SEGMENT
	call	EK_LOAD_EDIT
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
EK_CHECK_PLACE	endp

EDIT0_TEXT	ends
	end
