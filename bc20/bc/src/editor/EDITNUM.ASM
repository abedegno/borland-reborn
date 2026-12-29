; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:1DE8 */
; /* opts: /ml /m3 */
; EDITNUM.ASM: the old numbers of the lines. NumberLines gives each line its present number, and it keeps it when
; lines are inserted or deleted. So the IDE finds the line of a message although the text was changed since.

	locals
	include EDIT.INC

	extrn	CurrentText:far, FindCursorLine:far, FindText:far, FirstText:far, LoadEdit:far
	extrn	LoadText:far, NextText:far

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:EDITDATA, ss:DGROUP
	public	GotoOldLine, NumberLines, OldLineNumber

; command: numbers the lines anew
NumberLines	proc	far
	EDITPROC
	mov	bx, offset texts
	mov	ax, 1
	jmp	@@check
@@next:
	mov	[bx].textNumber, ax
	add	ax, [bx].textLines
	add	bx, size TEXT
@@check:
	cmp	bx, textsEnd
	jb	@@next
	LEAVEPROC
NumberLines	endp

; command: the cursor goes to the line whose old number is argument. Carry: it is deleted
GotoOldLine	proc	far
	EDITPROC
	mov	ax, argument
	mov	bx, offset texts
	mov	dx, 1
	jmp	@@check
; first the TEXTs with one number for all lines, then those whose lines have their own
@@nextNumbered:
	mov	cx, [bx].textNumber
	jcxz	@@notHere
	cmp	ax, cx
	jb	@@notHere
	add	cx, [bx].textLines
	cmp	ax, cx
	jae	@@notHere
	mov	cx, [bx].textNumber
	sub	ax, cx
	add	ax, dx
	jmp	@@found
@@notHere:
	add	dx, [bx].textLines
	add	bx, size TEXT
@@check:
	cmp	bx, textsEnd
	jb	@@nextNumbered
	call	FirstText
	call	LoadEdit
@@nextText:
	mov	bx, current
	mov	cx, [bx].textNumber
	jcxz	@@lines
@@following:
	call	NextText
	call	LoadEdit
	jae	@@nextText
	stc
	jmp	@@leave
@@jumpLeave:
	jmp	@@leave
@@lines:
	call	CurrentText
	call	LoadText
	jb	@@jumpLeave
	mov	dx, [bx].textEnd
	mov	bx, size NEAR_LINE
	mov	cx, argument
	mov	ax, firstLine
	jmp	@@checkLine
@@nextLine:
	cmp	cx, es:[bx].lineNumber
	je	@@found
	add	bx, es:[bx].lineLength
	add	bx, LINE_HEAD+1
	and	bl, low (not 1)
	inc	ax
@@checkLine:
	cmp	bx, dx
	jb	@@nextLine
	jmp	@@following
@@found:
	mov	win.line, ax
	mov	paintLine, ax
	mov	win.column, 1
	clc
@@leave:
	LEAVEPROC
GotoOldLine	endp

; command: result = the old number of the line that is argument now, 0: it is new
OldLineNumber	proc	far
	EDITPROC
	mov	ax, argument
	call	FindText
	call	LoadEdit
	jb	@@none
	mov	ax, [bx].textNumber
	test	ax, ax
	jne	@@numbered
	call	FindCursorLine
	call	LoadText
	jb	@@none
	cmp	bx, dx
	je	@@none
	mov	ax, es:[bx].lineNumber
	jmp	@@set
@@none:
	sub	ax, ax
	jmp	@@set
@@numbered:
	add	ax, cx
@@set:
	mov	result, ax
	LEAVEPROC
OldLineNumber	endp

EDIT2_TEXT	ends
	end
