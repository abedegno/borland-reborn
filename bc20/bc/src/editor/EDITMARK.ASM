; /* target: ovr381 */
; /* place: EDIT1_TEXT ovr381:09DD */
; /* opts: /ml /m3 */
; /* in 3.0: 66 at 0A56 */
; EDITMARK.ASM: keeps places in the text where they belong when lines and characters come and go: the marks and
; the block of all windows with this text, and the lines that others have marked, breakArray for example.
;
; AdjustMarks calls a procedure for each list: DS:SI = the first entry, CX = how many, DI = the size of one, BX =
; the column and DX = the line of the change. Carry is clear for
; the places of another window: topLine and line lie before SI there, and the procedure moves them as well. For
; this window it is set, because the cursor is the caller's business, and for the marked lines, which have nothing
; before them.

	locals
	include EDIT.INC

_DATA	segment	word public 'DATA'
	extrn	editData:dword
	extrn	editorWindow:dword
_DATA	ends

	extrn	EK_CHECK_WHITESPACE:far, EK_ERROR:far, EK_FIND_A_LINE:far, EK_LOAD_EDIT:far
	extrn	EK_LOAD_SEGMENT:far, HANDLEADDRESS:far

adjust		equ	word ptr [bp+6]	; the procedure
thisWindow	equ	word ptr [bp-2]
ifdef	TC101
editOffset	equ	word ptr [bp-4]	; editData
editHandle	equ	word ptr [bp-6]
editSegment	equ	word ptr [bp-8]	; DS
firstColumn	equ	word ptr [bp-0ah]	; column of the first character of the line
else
editOffset	equ	word ptr [bp-6]	; editData
editHandle	equ	word ptr [bp-8]
editSegment	equ	word ptr [bp-0ah]	; DS
firstColumn	equ	word ptr [bp-0ch]	; column of the first character of the line
endif

EDIT1_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT1_TEXT, ds:nothing, ss:DGROUP
	public	EK_UPDATE_DELETE_LINE, EK_UPDATE_FOR_CUT_LINE, EK_UPDATE_FOR_DELETE_CHAR
	public	EK_UPDATE_FOR_INSERT_CHAR, EK_UPDATE_FOR_SPLIT_LINE, EK_UPDATE_LINES_JOIN
ifdef	TC101
	public	EK_UPDATE_FOR_CUT_BLANKS
endif

AdjustMarks	proc	far
	push	bp
	mov	bp, sp
ifdef	TC101
	sub	sp, 0ah
else
	sub	sp, 0ch
endif
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	lea	bx, [di].lineZero
@@nextBlank:
	inc	bx
	call	EK_CHECK_WHITESPACE	; zero flag: a blank
	je	@@nextBlank
	sub	bx, di
	sub	bx, 3
	mov	firstColumn, bx
	call	EK_LOAD_EDIT
	mov	editSegment, ds
	mov	bx, si
	sub	bx, di
	sub	bx, LINE_HEAD-1
	mov	dx, ds:win.line
	les	si, ds:trackedLines
	mov	ax, es
	or	ax, si
	je	@@coloured
	mov	ax, es:[si]
	test	ax, ax
	je	@@coloured
	mov	ds, ax
	sub	si, si
	cld
	lodsw
	mov	cx, ax
	jcxz	@@trackedDone
	mov	di, size MARK
	stc
	call	adjust
@@trackedDone:
	mov	ds, editSegment
@@coloured:
	les	si, ds:colouredLines
	mov	ax, es
	or	ax, si
	je	@@own
	mov	ds, es:[si]
	sub	si, si
	cld
	lodsw
	mov	cx, ax
	jcxz	@@colouredDone
ifdef	TC101
	mov	di, size MARK
else
	push	si
	push	cx
	mov	di, size MARK
endif
; a breakpoint stands at the first character
	mov	ax, firstColumn
@@nextColoured:
	cmp	dx, [si].markLine
	jne	@@notThis
	cmp	[si].markState, DELETED
	je	@@notThis
	mov	[si].markState, ax
@@notThis:
	add	si, di
	loop	@@nextColoured
ifdef	TC101
	sub	si, si
	lodsw
	mov	cx, ax
	stc
else
	pop	cx
	pop	si
	stc
endif
	call	adjust
@@colouredDone:
	mov	ds, editSegment
@@own:
	mov	si, offset win.prevColumn
	mov	cx, PLACES
	mov	di, size POS
	stc
	call	adjust
; the other windows with this text
	push	bx
	push	dx
	push	ss
	pop	ds
	assume	ds:DGROUP
	mov	ax, word ptr editData
	mov	editOffset, ax
	mov	ax, word ptr editData+2
	mov	editHandle, ax
	mov	ax, word ptr editorWindow
	mov	thisWindow, ax
	mov	ax, word ptr editorWindow+2
	push	ax
	call	HANDLEADDRESS
	JUMP_PRESENT	dx, @@loaded, direct
	jmp	EK_ERROR
@@loaded:
	mov	ds, dx
	assume	ds:nothing
ifdef	TC101
	pop	dx
	pop	bx
	sub	si, si
else
	sub	si, si
	pop	dx
	pop	bx
endif
@@nextWindow:
	cmp	si, thisWindow
	je	@@notSame
	cmp	[si].pageNumber, -1
	je	@@done
	mov	ax, editOffset
	cmp	ax, word ptr [si].edit
	jne	@@notSame
	mov	ax, editHandle
	cmp	ax, word ptr [si].edit+2
	jne	@@notSame
	push	si
	add	si, prevColumn
	mov	cx, PLACES
	mov	di, size POS
	clc
	call	adjust
	pop	si
@@notSame:
	add	si, size EDWINDOW
	jmp	@@nextWindow
@@done:
	mov	ds, editSegment
	pop	bx
	pop	ax
	sub	ax, bx
	push	ax
	mov	ax, ds:win.line
	call	EK_FIND_A_LINE
	call	EK_LOAD_SEGMENT
	mov	di, bx
	pop	si
	add	si, bx
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	LEAVEPROC	2
AdjustMarks	endp

; the line is split at the column
SplitAt	proc	near
	jb	@@next
	cmp	dx, [si-size POS].posLine	; line, and topLine before it
	jae	@@next
	inc	[si-size POS].posLine
	cmp	dx, [si-2*size POS].posLine
	jae	@@next
	inc	[si-2*size POS].posLine
@@next:
	mov	ax, [si].posLine
	cmp	ax, dx
	jb	@@notThis
	je	@@sameLine
	inc	ax			; the last number is no line
	je	@@notThis
	mov	[si].posLine, ax
	add	si, di
	loop	@@next
	jmp	@@leave
@@sameLine:
	cmp	[si].posColumn, bx
	jle	@@notThis
	inc	ax
	je	@@notThis
	sub	[si].posColumn, bx
	inc	[si].posColumn
	mov	[si].posLine, ax
@@notThis:
	add	si, di
	loop	@@next
@@leave:
	ret
SplitAt	endp

; the same for runLine
RunLineDown	proc	near
	cmp	ds:runLine, 0
	je	@@leave
	push	ax
	mov	ax, ds:win.line
	cmp	ax, ds:runLine
	jae	@@leaveAX
	inc	ds:runLine
@@leaveAX:
	pop	ax
@@leave:
	ret
RunLineDown	endp

; and when a line goes
RunLineUp	proc	near
	cmp	ds:runLine, 0
	je	@@leave
	push	ax
	mov	ax, ds:win.line
	cmp	ax, ds:runLine
	jae	@@leaveAX
	dec	ds:runLine
@@leaveAX:
	pop	ax
@@leave:
	ret
RunLineUp	endp

; the line of the cursor was split at column BX
EK_UPDATE_FOR_SPLIT_LINE	proc	far
	EDITPROC
	call	RunLineDown
	push	ax
	mov	ax, offset SplitAt
	xchg	ax, [bp-2]		; puts the argument on the stack without a register
	call	AdjustMarks
	LEAVEPROC
EK_UPDATE_FOR_SPLIT_LINE	endp

; the line gets the next one behind the column
JoinAt	proc	near
	jb	@@next
	cmp	dx, [si-size POS].posLine
	jae	@@next
	dec	[si-size POS].posLine
	cmp	dx, [si-2*size POS].posLine
	jae	@@next
	dec	[si-2*size POS].posLine
@@next:
	mov	ax, [si].posLine
	cmp	ax, dx
ifndef	TC101
	jne	@@other
	cmp	di, size POS			; not a MARK
	je	@@notThis
	cmp	bx, [si].posColumn
	jg	@@notThis
	mov	[si].posColumn, DELETED
	jmp	@@notThis
@@other:
endif
	jbe	@@notThis
	inc	ax
	je	@@notThis
	dec	ax
	dec	ax
	cmp	ax, dx
	jne	@@store
	add	[si].posColumn, bx
	dec	[si].posColumn		; the column counts from 1
@@store:
	mov	[si].posLine, ax
@@notThis:
	add	si, di
	loop	@@next
	ret
JoinAt	endp

; the line of the cursor was joined with the next one at column BX
EK_UPDATE_LINES_JOIN	proc	far
	EDITPROC
	call	RunLineUp
	push	ax
	mov	ax, offset JoinAt
	xchg	ax, [bp-2]
	call	AdjustMarks
	LEAVEPROC
EK_UPDATE_LINES_JOIN	endp

; a character comes in at the column
InsertAt	proc	near
@@next:
	cmp	[si].posLine, dx
	je	@@sameLine
@@notThis:
	add	si, di
	loop	@@next
	ret
@@sameLine:
	mov	ax, [si].posColumn
	cmp	ax, bx
	jle	@@notThis
	inc	ax
	je	@@notThis
	mov	[si].posColumn, ax
	jmp	@@notThis
InsertAt	endp

; a character was inserted at column BX
EK_UPDATE_FOR_INSERT_CHAR	proc	far
	EDITPROC
	push	ax
	mov	ax, offset InsertAt
	xchg	ax, [bp-2]
	call	AdjustMarks
	LEAVEPROC
EK_UPDATE_FOR_INSERT_CHAR	endp

; the character at the column goes
DeleteAt	proc	near
@@next:
	cmp	[si].posLine, dx
	je	@@sameLine
@@notThis:
	add	si, di
	loop	@@next
	ret
@@sameLine:
	cmp	[si].posColumn, bx
	jle	@@notThis
	dec	[si].posColumn
	jmp	@@notThis
DeleteAt	endp

; a character was deleted at column BX
EK_UPDATE_FOR_DELETE_CHAR	proc	far
	EDITPROC
	push	ax
	mov	ax, offset DeleteAt
	xchg	ax, [bp-2]
	call	AdjustMarks
	LEAVEPROC
EK_UPDATE_FOR_DELETE_CHAR	endp

ifdef	TC101
; the line loses BX characters at its beginning
DeleteFirstAt	proc	near
@@next:
	cmp	[si].posLine, dx
	je	@@sameLine
@@notThis:
	add	si, di
	loop	@@next
	ret
@@sameLine:
	sub	[si].posColumn, bx
	jg	@@notThis
	mov	[si].posColumn, 1
	jmp	@@notThis
DeleteFirstAt	endp

; BX characters were deleted at the beginning of the line of the cursor
EK_UPDATE_FOR_CUT_BLANKS	proc	far
	EDITPROC
	push	ax
	mov	ax, offset DeleteFirstAt
	xchg	ax, [bp-2]
	call	AdjustMarks
	LEAVEPROC
EK_UPDATE_FOR_CUT_BLANKS	endp
endif

; the whole line goes
RemoveLineAt	proc	near
	jb	@@next
	cmp	dx, [si-size POS].posLine
	jae	@@next
	dec	[si-size POS].posLine
	cmp	dx, [si-2*size POS].posLine
	jae	@@next
	dec	[si-2*size POS].posLine
@@next:
	cmp	[si].posLine, dx
	jae	@@sameLine
@@notThis:
	add	si, di
	loop	@@next
	jmp	@@leave
@@sameLine:
	je	@@deleted
	dec	[si].posLine
	add	si, di
	loop	@@next
@@leave:
	ret
@@deleted:
	mov	[si].posColumn, 1
	cmp	di, size POS
	je	@@notThis
	mov	[si].posColumn, DELETED
	jmp	@@notThis
RemoveLineAt	endp

; the line of the cursor was deleted
EK_UPDATE_DELETE_LINE	proc	far
	EDITPROC
	push	ax
	call	RunLineUp
	mov	ax, offset RemoveLineAt
	xchg	ax, [bp-2]
	call	AdjustMarks
	LEAVEPROC
EK_UPDATE_DELETE_LINE	endp

; the line loses what is behind the column
CutAt	proc	near
	mov	ax, bx
@@next:
	cmp	[si].posLine, dx
	jne	@@notThis
	cmp	[si].posColumn, bx
ifdef	TC101
	jl	@@notThis
	mov	[si].posColumn, bx
else
	jl	@@notThis
	cmp	di, size POS
	je	@@notThis
	mov	[si].posColumn, DELETED
endif
@@notThis:
	add	si, di
	loop	@@next
	ret
CutAt	endp

; the line of the cursor was cut off at column BX
EK_UPDATE_FOR_CUT_LINE	proc	far
	EDITPROC
	push	ax
	mov	ax, offset CutAt
	xchg	ax, [bp-2]
	call	AdjustMarks
	LEAVEPROC
EK_UPDATE_FOR_CUT_LINE	endp

EDIT1_TEXT	ends
	end
