; /* target: ovr380 */
; /* place: EDIT0_TEXT ovr380:05EF */
; /* opts: /ml /m3 */
; /* in 3.0: 65 at 0610 */
; EDITVIEW.ASM: the cursor, the lines of the text and the part of it that the window shows

	locals
	include EDIT.INC

	extrn	EK_LOAD_EDIT:far

EDIT0_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT0_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
	extrn	EK_FIND_LINE_SEGMENT:far
	public	EK_CENTER_FIX_SCREEN_POS, EK_CHECK_LAST_LINE, EK_CHECK_PLACE
	public	MCMD_CENTER_FIX_SCREEN_POS

; carry: the present line is the last one
EK_CHECK_LAST_LINE	proc	far
	EDITPROC
	push	di
	push	bx
	mov	ax, ds:win.line
	inc	ax
	call	EK_FIND_LINE_SEGMENT
	call	EK_LOAD_EDIT
	jb	@@leave
; EK_FIND_LINE_SEGMENT gave BX the TEXT and CX the lines before the present one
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
	mov	ax, ds:win.line
	sub	ax, ds:win.topLine
	jb	@@away
ifdef	TC101
	sub	ax, ds:win.rows
	jb	@@columns
@@away:
	mov	ax, ds:win.rows
	cmp	ax, 1
	adc	ax, 0
else
	cmp	ax, ds:win.rows
	jb	@@columns
@@away:
	mov	ax, ds:win.rows
endif
	dec	ax
	shr	ax, 1
	neg	ax
	add	ax, ds:win.line
ifdef	TC101
	jb	@@set
	mov	ax, 1
@@set:
	cmp	ax, 1
	adc	ax, 0
else
	jg	@@set
	mov	ax, 1
@@set:
endif
	mov	ds:win.topLine, ax
	jmp	@@wide
@@columns:
	mov	ax, ds:win.column
	cmp	ax, 1
	adc	ax, 0
	mov	ds:win.column, ax
	sub	ax, ds:win.leftColumn
	jb	@@wide
	sub	ax, ds:win.columns
	jb	@@leave
@@wide:
	mov	ds:win.leftColumn, 1
	mov	ax, ds:win.columns
	cmp	ds:win.column, ax
	jb	@@leave
	shr	ax, 1
	mov	cx, ax
	shr	ax, 1
	add	ax, cx
	neg	ax
	add	ax, ds:win.column
	mov	ds:win.leftColumn, ax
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
	cmp	ds:win.column, 0
	jne	@@line
	mov	ds:win.column, 1
@@line:
	mov	ax, ds:win.line
	test	ax, ax
	je	@@empty
	call	EK_FIND_LINE_SEGMENT
	call	EK_LOAD_EDIT
	jb	@@empty
	mov	ax, ds:firstLine
	add	ax, [bx].textLines
	dec	ax
	je	@@empty
	cmp	ax, ds:win.line
	jae	@@leave
	jmp	@@set
@@empty:
	mov	ax, 1
@@set:
	mov	ds:win.line, ax
	mov	ds:paintLine, ax
ifndef	BC30
	mov	ds:win.column, 1
endif
@@leave:
	LEAVEPROC
EK_CHECK_PLACE	endp

EDIT0_TEXT	ends
	end
