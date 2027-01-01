; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:1DE8 */
; /* opts: /ml /m3 */
; /* in 3.0: 67 at 1ED1 */
; EDITNUM.ASM: the old numbers of the lines. MCMD_NUMBER_LINES gives each line its present number, and it keeps
; it when lines are inserted or deleted. So the IDE finds the line of a message although the text was changed
; since.

	locals
	include EDIT.INC

	extrn	EK_CURRENT_SEGMENT:far, EK_FIND_CURSOR_LINE:far, EK_FIND_LINE_SEGMENT:far
	extrn	EK_GOTO_FIRST_SEGMENT:far, EK_LOAD_EDIT:far, EK_LOAD_SEGMENT:far
	extrn	EK_NEXT_SEGMENT:far

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:nothing, ss:DGROUP
	public	MCMD_GOTO_OLD_LINE, MCMD_NUMBER_LINES, MCMD_OLD_LINE_NUMBER

; command: numbers the lines anew
MCMD_NUMBER_LINES	proc	far
	EDITPROC
	mov	bx, offset texts
	mov	ax, 1
	jmp	@@check
@@next:
	mov	[bx].textNumber, ax
	add	ax, [bx].textLines
	add	bx, size TEXT
@@check:
	cmp	bx, ds:textsEnd
	jb	@@next
	LEAVEPROC
MCMD_NUMBER_LINES	endp

; command: the cursor goes to the line whose old number is argument. Carry: it is deleted
MCMD_GOTO_OLD_LINE	proc	far
	EDITPROC
	mov	ax, ds:argument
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
	cmp	bx, ds:textsEnd
	jb	@@nextNumbered
	call	EK_GOTO_FIRST_SEGMENT
	call	EK_LOAD_EDIT
@@nextText:
	mov	bx, ds:current
	mov	cx, [bx].textNumber
	jcxz	@@lines
@@following:
	call	EK_NEXT_SEGMENT
	call	EK_LOAD_EDIT
	jae	@@nextText
	stc
	jmp	@@leave
@@jumpLeave:
	jmp	@@leave
@@lines:
	call	EK_CURRENT_SEGMENT
	call	EK_LOAD_SEGMENT
	jb	@@jumpLeave
	mov	dx, [bx].textEnd
	mov	bx, size NEAR_LINE
	mov	cx, ds:argument
	mov	ax, ds:firstLine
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
	mov	ds:win.line, ax
	mov	ds:paintLine, ax
	mov	ds:win.column, 1
	clc
@@leave:
	LEAVEPROC
MCMD_GOTO_OLD_LINE	endp

; command: result = the old number of the line that is argument now, 0: it is new.
; bug (read, not run): when the lines of the block have their own numbers it takes the line of the cursor instead
MCMD_OLD_LINE_NUMBER	proc	far
	EDITPROC
	mov	ax, ds:argument
	call	EK_FIND_LINE_SEGMENT
	call	EK_LOAD_EDIT
	jb	@@none
	mov	ax, [bx].textNumber
	test	ax, ax
	jne	@@numbered
	call	EK_FIND_CURSOR_LINE
	call	EK_LOAD_SEGMENT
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
	mov	ds:result, ax
	LEAVEPROC
MCMD_OLD_LINE_NUMBER	endp

EDIT2_TEXT	ends
	end
