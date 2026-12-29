; /* target: ovr381 */
; /* place: EDIT1_TEXT ovr381:09DD */
; /* opts: /ml /m3 */
; EDITMARK.ASM: keeps places in the text where they belong when lines and characters come and go: the marks and
; the block of all windows with this text, and the lines that others have marked, breakpoints for example.
;
; AdjustMarks calls a procedure for each list: DS:SI = the first entry, CX = how many, DI = the size of one, BX =
; the column and DX = the line of the change. Carry is set for the first call: the entries before SI are the
; cursor of the window.

	locals
	include EDIT.INC

_BSS	segment	word public 'BSS'
	extrn	editData:dword
	extrn	editorWindow:dword
_BSS	ends

	extrn	EditError:far, FindLine:far, HANDLEADDRESS:far, IsBlank:far, LoadEdit:far
	extrn	LoadText:far

adjust		equ	word ptr [bp+6]	; the procedure
thisWindow	equ	word ptr [bp-2]
editOffset	equ	word ptr [bp-6]	; editData
editHandle	equ	word ptr [bp-8]
editSegment	equ	word ptr [bp-0ah]	; DS
firstColumn	equ	word ptr [bp-0ch]	; column of the first character of the line

EDIT1_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT1_TEXT, ds:EDITDATA, ss:DGROUP
	public	MarksCutLine, MarksDeleteChar, MarksDeleteLine, MarksInsertChar, MarksJoinLines
	public	MarksSplitLine

AdjustMarks	proc	far
	push	bp
	mov	bp, sp
	sub	sp, 0ch
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	lea	bx, [di].lineZero
@@nextBlank:
	inc	bx
	call	IsBlank			; zero flag: a blank
	je	@@nextBlank
	sub	bx, di
	sub	bx, 3
	mov	firstColumn, bx
	call	LoadEdit
	mov	editSegment, ds
	mov	bx, si
	sub	bx, di
	sub	bx, 4
	mov	dx, win.line
	les	si, trackedLines
	mov	ax, es
	or	ax, si
	je	@@coloured
	mov	ax, es:[si].lineLength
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
	les	si, colouredLines
	mov	ax, es
	or	ax, si
	je	@@own
	mov	ds, es:[si]
	sub	si, si
	cld
	lodsw
	mov	cx, ax
	jcxz	@@colouredDone
	push	si
	push	cx
	mov	di, size MARK
; a breakpoint stands at the first character
	mov	ax, firstColumn
@@nextColoured:
	cmp	dx, [si].markLine
	jne	@@notThis
	cmp	[si].markState, -2
	je	@@notThis
	mov	[si].markState, ax
@@notThis:
	add	si, di
	loop	@@nextColoured
	pop	cx
	pop	si
	stc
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
	mov	ax, word ptr ds:editData
	mov	editOffset, ax
	mov	ax, word ptr ds:editData+2
	mov	editHandle, ax
	mov	ax, word ptr ds:editorWindow
	mov	thisWindow, ax
	mov	ax, word ptr ds:editorWindow+2
	push	ax
	call	HANDLEADDRESS
	cmp	dx, SWAPPED_OUT
	ja	@@loaded
	jmp	EditError
@@loaded:
	mov	ds, dx
	sub	si, si
	pop	dx
	pop	bx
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
	mov	ax, win.line
	call	FindLine
	call	LoadText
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
	cmp	dx, [si-size POS].posLine	; line, and topLine
	jae	@@next
	inc	word ptr [si-2]
	cmp	dx, [si-6]
	jae	@@next
	inc	word ptr [si-6]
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
	cmp	runLine, 0
	je	@@leave
	push	ax
	mov	ax, win.line
	cmp	ax, runLine
	jae	@@leaveAX
	inc	runLine
@@leaveAX:
	pop	ax
@@leave:
	ret
RunLineDown	endp

; and when a line goes
RunLineUp	proc	near
	cmp	runLine, 0
	je	@@leave
	push	ax
	mov	ax, win.line
	cmp	ax, runLine
	jae	@@leaveAX
	dec	runLine
@@leaveAX:
	pop	ax
@@leave:
	ret
RunLineUp	endp

; the line of the cursor was split at column BX
MarksSplitLine	proc	far
	EDITPROC
	call	RunLineDown
	push	ax
	mov	ax, offset SplitAt
	xchg	ax, [bp-2]		; puts the argument on the stack without a register
	call	AdjustMarks
	LEAVEPROC
MarksSplitLine	endp

; the line gets the next one behind the column
JoinAt	proc	near
	jb	@@next
	cmp	dx, [si-2]
	jae	@@next
	dec	word ptr [si-2]
	cmp	dx, [si-6]
	jae	@@next
	dec	word ptr [si-6]
@@next:
	mov	ax, [si].posLine
	cmp	ax, dx
	jne	@@other
	cmp	di, 4			; not a MARK
	je	@@notThis
	cmp	bx, [si].posColumn
	jg	@@notThis
	mov	[si].posColumn, -2
	jmp	@@notThis
@@other:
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
MarksJoinLines	proc	far
	EDITPROC
	call	RunLineUp
	push	ax
	mov	ax, offset JoinAt
	xchg	ax, [bp-2]
	call	AdjustMarks
	LEAVEPROC
MarksJoinLines	endp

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
MarksInsertChar	proc	far
	EDITPROC
	push	ax
	mov	ax, offset InsertAt
	xchg	ax, [bp-2]
	call	AdjustMarks
	LEAVEPROC
MarksInsertChar	endp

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
MarksDeleteChar	proc	far
	EDITPROC
	push	ax
	mov	ax, offset DeleteAt
	xchg	ax, [bp-2]
	call	AdjustMarks
	LEAVEPROC
MarksDeleteChar	endp

; the whole line goes
RemoveLineAt	proc	near
	jb	@@next
	cmp	dx, [si-2]
	jae	@@next
	dec	word ptr [si-2]
	cmp	dx, [si-6]
	jae	@@next
	dec	word ptr [si-6]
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
	cmp	di, 4
	je	@@notThis
	mov	[si].posColumn, -2
	jmp	@@notThis
RemoveLineAt	endp

; the line of the cursor was deleted
MarksDeleteLine	proc	far
	EDITPROC
	push	ax
	call	RunLineUp
	mov	ax, offset RemoveLineAt
	xchg	ax, [bp-2]
	call	AdjustMarks
	LEAVEPROC
MarksDeleteLine	endp

; the line loses what is behind the column
CutAt	proc	near
	mov	ax, bx
@@next:
	cmp	[si].posLine, dx
	jne	@@notThis
	cmp	[si].posColumn, bx
	jl	@@notThis
	cmp	di, 4
	je	@@notThis
	mov	[si].posColumn, -2
@@notThis:
	add	si, di
	loop	@@next
	ret
CutAt	endp

; the line of the cursor was cut off at column BX
MarksCutLine	proc	far
	EDITPROC
	push	ax
	mov	ax, offset CutAt
	xchg	ax, [bp-2]
	call	AdjustMarks
	LEAVEPROC
MarksCutLine	endp

EDIT1_TEXT	ends
	end
