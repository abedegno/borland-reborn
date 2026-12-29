; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:0000 */
; /* opts: /ml /m3 */
; EDITCURS.ASM: the commands that move the cursor or the window.
;
; Most of them exist twice: the command itself first writes a record for undo and gives up the selection
; (BeginMove), and the other one, whose name begins with Do, is for the rest of the engine.

	locals
	include EDIT.INC

	extrn	BlockVisible:far, CheckPlace:far, ColumnOfChar:far, FindCursor:far, FindText:far
	extrn	FirstText:far, LineFollows:far, LoadEdit:far, LoadText:far, NotePlace:far
	extrn	WidthOfLine:far

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	FillWithTabs:far, HideBlock:far, SetBlockBeg:far, SetBlockEnd:far, TrimLine:far
	public	BottomOfScreen, CursorCharLeft, CursorCharRight, CursorDown, CursorLeft, CursorOffset
	public	CursorRight, CursorSwitchedLeft, CursorSwitchedRight, CursorUp, DoCursorCharLeft
	public	DoCursorCharRight, DoCursorDown, DoCursorLeft, DoCursorRight, DoCursorUp, DoEndCursor
	public	DoHomeCursor, DoLeftOfLine, DoRightOfLine, DoSwitchedLeft, DoSwitchedRight, EndCursor
	public	FixCursorPos, FixScreenPos, GotoPosition, HomeCursor, IsBlank, IsWordChar, LeaveLine
	public	LeftOfLine, PageDown, PageScreenDown, PageScreenUp, PageUp, RightOfLine, RightOfWord
	public	ScrollScreenDown, ScrollScreenUp, ShowPlace, TopOfScreen, WordLeft, WordRight

; writes the place of the cursor for undo. With REPLACE_BLOCK the block goes away
BeginMove	proc	near
	call	NotePlace
	call	LoadEdit
	test	win.options, REPLACE_BLOCK
	je	@@leave
	call	BlockVisible
	call	LoadEdit
	je	@@leave
	call	HideBlock
	call	SetBlockBeg
	call	SetBlockEnd
	call	LoadEdit
@@leave:
	ret
BeginMove	endp

; puts the cursor on the character ES:BX of the line ES:DI
CursorToChar	proc	near
	call	ColumnOfChar
	call	LoadEdit
	mov	win.column, ax
	call	ShowPlace
	call	LoadEdit
	ret
CursorToChar	endp

; ES:BX goes back by one character. AL = 0, 1: now the first one of the line, -1: now the end of the line before.
; Carry: it was the first one of the text
PreviousChar	proc	near
	test	di, di
	je	@@none
	call	LoadText
	cmp	di, bx
	je	@@lineBefore
	lea	ax, [di].lineText
	cmp	bx, ax
	jbe	@@lineBefore
	dec	bx
	cmp	bx, ax
	mov	al, 0
	jne	@@leave
	inc	al
	jmp	@@leave
@@lineBefore:
	cmp	win.line, 1
	jbe	@@none
	call	LeaveLine
	call	LoadEdit
	dec	win.line
	mov	ax, win.line
	mov	paintLine, ax
	mov	win.column, -1		; behind the end; FindCursor says how far
	call	FindCursor
	call	LoadText
	sub	win.column, ax
	mov	al, 0ffh
	clc
	jmp	@@leave
@@none:
	stc
@@leave:
	ret
PreviousChar	endp

; ES:BX goes to the next character. AL = 0, -1: now the end of the line, 1: now the first one of the next line.
; Carry: there is no more
NextChar	proc	near
	test	di, di
	je	@@none
	cmp	di, bx
	je	@@none
	call	LoadText
	mov	ax, es:[di].lineLength
	add	ax, LINE_HEAD
	add	ax, di
	cmp	bx, ax
	jae	@@lineBehind
	inc	bx
	cmp	bx, ax
	mov	al, 0ffh
	adc	al, 0
	clc
	jmp	@@leave
@@lineBehind:
	call	LineFollows
	jb	@@none
	call	LeaveLine
	call	LoadEdit
	inc	win.line
	mov	win.column, 1
	mov	ax, win.line
	mov	paintLine, ax
	call	FindCursor
	call	LoadText
	mov	al, 1
	clc
	jmp	@@leave
@@none:
	stc
@@leave:
	ret
NextChar	endp

; command: to the begin of the word, or of the word before
WordLeft	proc	far
	EDITPROC
	call	BeginMove
	call	FindCursor
@@blanks:
	call	PreviousChar
	jb	@@done
	cmp	al, 0ffh
	je	@@done
	call	IsWordChar
	je	@@blanks
@@word:
	call	PreviousChar
	jb	@@done
	cmp	al, 0ffh
	je	@@begin
	call	IsWordChar
	jne	@@word
@@begin:
	call	NextChar
@@done:
	call	CursorToChar
	LEAVEPROC
WordLeft	endp

; command: to the begin of the next word
WordRight	proc	far
	EDITPROC
	call	BeginMove
	call	FindCursor
	jmp	@@check
@@word:
	call	NextChar
	jb	@@done
	cmp	al, 0ffh
	je	@@done
@@check:
	call	IsWordChar
	jne	@@word
@@blanks:
	call	NextChar
	jb	@@done
	cmp	al, 0ffh
	je	@@done
	call	IsWordChar
	je	@@blanks
@@done:
	call	CursorToChar
	LEAVEPROC
WordRight	endp

; command: behind the word, or the next word
RightOfWord	proc	far
	EDITPROC
	call	BeginMove
	call	FindCursor
	jmp	@@check
@@blanks:
	call	NextChar
	jb	@@done
@@check:
	call	IsWordChar
	je	@@blanks
@@word:
	call	NextChar
	jb	@@done
	cmp	al, 0ffh
	je	@@done
	call	IsWordChar
	jne	@@word
@@done:
	call	CursorToChar
	LEAVEPROC
RightOfWord	endp

CharRight	proc	near
	call	FindCursor
	call	NextChar
	call	CursorToChar
	ret
CharRight	endp

; command: to the next character, also into the next line
CursorCharRight	proc	far
	EDITPROC
	call	BeginMove
	call	CharRight
	LEAVEPROC
CursorCharRight	endp

DoCursorCharRight	proc	far
	EDITPROC
	call	CharRight
	LEAVEPROC
DoCursorCharRight	endp

CharLeft	proc	near
	call	FindCursor
	call	PreviousChar
	call	CursorToChar
	ret
CharLeft	endp

; command: to the character before, also into the line before
CursorCharLeft	proc	far
	EDITPROC
	call	BeginMove
	call	CharLeft
	LEAVEPROC
CursorCharLeft	endp

DoCursorCharLeft	proc	far
	EDITPROC
	call	FindCursor
	call	PreviousChar
	call	CursorToChar
	LEAVEPROC
DoCursorCharLeft	endp

; Is the character ES:BX of the line ES:DI one of a word, as the table of keys has it? Zero flag: no
IsWordChar	proc	far
	push	bp
	mov	bp, sp
	test	di, di
	je	@@leave
	cmp	di, bx
	je	@@leave
	call	LoadText
	mov	ax, es:[di].lineLength
	add	ax, LINE_HEAD
	add	ax, di
	cmp	bx, ax
	mov	al, byte ptr es:[bx].lineLength
	jb	@@haveChar		; the end of the line: CR
	mov	al, 13
@@haveChar:
	mov	ah, 0
	mov	cl, al
	and	cl, 7
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	xchg	si, ax
	mov	ch, 80h
	shr	ch, cl
	push	es
	push	bx
	les	bx, win.keyTable
	mov	es, es:[bx]
	and	ch, es:[si+4]		; KEYTABLE.wordChars
	pop	bx
	pop	es
	xchg	si, ax
@@leave:
	LEAVEPROC
IsWordChar	endp

; Is the character ES:BX of the line ES:DI a blank or a tab? Zero flag: yes. Carry: it is the end of the line
IsBlank	proc	far
	push	bp
	mov	bp, sp
	test	di, di
	je	@@no
	cmp	di, bx
	je	@@no
	call	LoadText
	mov	ax, es:[di].lineLength
	add	ax, LINE_HEAD
	add	ax, di
	cmp	bx, ax
	mov	al, byte ptr es:[bx].lineLength
	jb	@@check
	or	al, 1
	stc
	jmp	@@leave
@@check:
	cmp	al, 20h
	je	@@inLine
	cmp	al, 9
@@inLine:
	clc
	jmp	@@leave
@@no:
	or	al, 1
@@leave:
	LEAVEPROC
IsBlank	endp

ColumnRight	proc	near
	mov	ax, win.column
	inc	ax
	cmp	ax, 4000h
	jae	@@leave
	mov	win.column, ax
	call	ShowPlace
@@leave:
	ret
ColumnRight	endp

; command: to the next column
CursorSwitchedRight	label	far
CursorRight	proc	far
	EDITPROC
	call	BeginMove
	call	ColumnRight
	LEAVEPROC
CursorRight	endp

DoSwitchedRight	label	far
DoCursorRight	proc	far
	EDITPROC
	call	ColumnRight
	LEAVEPROC
DoCursorRight	endp

ColumnLeft	proc	near
	mov	ax, win.column
	dec	ax
	jbe	@@leave
	mov	win.column, ax
	call	ShowPlace
@@leave:
	ret
ColumnLeft	endp

; command: to the column before
CursorLeft	proc	far
	EDITPROC
	call	BeginMove
	call	ColumnLeft
	LEAVEPROC
CursorLeft	endp

DoCursorLeft	proc	far
	EDITPROC
	call	ColumnLeft
	LEAVEPROC
DoCursorLeft	endp

; a column to the left, but without CURSOR_IN_TABS to the begin of a tab
SwitchedLeft	proc	near
	test	win.options, CURSOR_IN_TABS
	je	@@wholeTabs
	mov	ax, win.column
	dec	ax
	jbe	@@leave
	mov	win.column, ax
	jmp	@@fix
@@wholeTabs:
	cmp	win.column, 1
	jle	@@fix
	dec	win.column
	call	FindCursor
	call	LoadText
	test	di, di
	je	@@fix
	cmp	di, bx
	je	@@fix
	test	ax, ax			; inside a tab?
	je	@@fix
	mov	cx, es:[di].lineLength
	mov	dx, bx
	sub	dx, di
	sub	dx, LINE_HEAD
	cmp	dx, cx			; not when it is behind the end of the line
	jae	@@fix
	sub	win.column, ax
@@fix:
	call	ShowPlace
@@leave:
	ret
SwitchedLeft	endp

; command: the same
CursorSwitchedLeft	proc	far
	EDITPROC
	call	BeginMove
	call	SwitchedLeft
	LEAVEPROC
CursorSwitchedLeft	endp

DoSwitchedLeft	proc	far
	EDITPROC
	call	SwitchedLeft
	LEAVEPROC
DoSwitchedLeft	endp

; behind the last character of the line that is not a blank
ToEndOfLine	proc	near
	call	WidthOfLine
	call	LoadEdit
	inc	ax
	mov	win.column, ax
	test	win.options, KEEP_PLACES
	jne	@@fix
	push	ax
	call	FindCursor
	pop	cx
@@next:
	dec	cx
	je	@@found
	call	PreviousChar
	jb	@@found
	call	IsBlank
	je	@@next
	call	NextChar
@@found:
	call	ColumnOfChar
	call	LoadEdit
	mov	win.column, ax
@@fix:
	call	ShowPlace
	ret
ToEndOfLine	endp

DoRightOfLine	proc	far
	EDITPROC
	call	ToEndOfLine
	LEAVEPROC
DoRightOfLine	endp

; command
RightOfLine	proc	far
	EDITPROC
	call	BeginMove
	call	ToEndOfLine
	LEAVEPROC
RightOfLine	endp

ToBeginOfLine	proc	near
	mov	win.column, 1
	call	ShowPlace
	ret
ToBeginOfLine	endp

DoLeftOfLine	proc	far
	EDITPROC
	call	ToBeginOfLine
	LEAVEPROC
DoLeftOfLine	endp

; command
LeftOfLine	proc	far
	EDITPROC
	call	BeginMove
	call	ToBeginOfLine
	LEAVEPROC
LeftOfLine	endp

; moves the window so that it shows the cursor. Without CURSOR_IN_TABS a cursor inside a tab goes behind it
MakeVisible	proc	near
	test	win.options, CURSOR_IN_TABS
	jne	@@column
	call	FindCursor
	call	LoadText
	test	ax, ax
	je	@@column
	mov	cx, es:[di].lineLength
	mov	dx, bx
	sub	dx, di
	sub	dx, LINE_HEAD
	cmp	dx, cx
	jae	@@column
	mov	ax, win.column
	mov	cx, win.tabSize
	cmp	cx, 1
	jg	@@tabStop
	inc	ax
	jmp	@@setColumn
@@tabStop:
	add	ax, cx
	push	ax
	dec	ax
	sub	dx, dx
	div	cx
	pop	ax
	sub	ax, dx
@@setColumn:
	mov	win.column, ax
@@column:
	mov	ax, win.column
	cmp	ax, 1
	adc	ax, 0
	mov	win.column, ax
	sub	ax, win.leftColumn
	jb	@@scroll
	sub	ax, win.columns
	jb	@@lines
	inc	ax
@@scroll:
	add	win.leftColumn, ax
@@lines:
	call	CheckPlace
	call	LoadEdit
	mov	ax, win.line
	sub	ax, win.topLine
	jb	@@scrollLines
	sub	ax, win.rows
	jb	@@leave
	inc	ax
@@scrollLines:
	add	win.topLine, ax
@@leave:
	clc
	ret
MakeVisible	endp

; MakeVisible for the rest of the engine
ShowPlace	proc	far
	EDITPROC
	call	MakeVisible
	LEAVEPROC
ShowPlace	endp

; command: the same
FixScreenPos	proc	far
	EDITPROC
	call	MakeVisible
	LEAVEPROC
FixScreenPos	endp

; the cursor goes to line AX
ToLine	proc	near
	push	ax
	call	LeaveLine
	call	LoadEdit
	pop	ax
	cmp	ax, 1
	adc	ax, 0
	mov	win.line, ax
	mov	paintLine, ax
	call	ShowPlace
	call	LoadEdit
	ret
ToLine	endp

; command
TopOfScreen	proc	far
	EDITPROC
	call	BeginMove
	mov	ax, win.topLine
	call	ToLine
	LEAVEPROC
TopOfScreen	endp

; command
BottomOfScreen	proc	far
	EDITPROC
	call	BeginMove
	mov	ax, win.topLine
	add	ax, win.rows
	dec	ax
	call	ToLine
	LEAVEPROC
BottomOfScreen	endp

ToHome	proc	near
	call	FirstText
	call	LoadEdit
	mov	ax, 1
	mov	win.column, ax
	call	ToLine
	ret
ToHome	endp

; command: to the begin of the text
HomeCursor	proc	far
	EDITPROC
	call	BeginMove
	call	ToHome
	LEAVEPROC
HomeCursor	endp

DoHomeCursor	proc	far
	EDITPROC
	call	ToHome
	LEAVEPROC
DoHomeCursor	endp

ToEnd	proc	near
	mov	ax, -1			; CheckPlace makes the last line of it
	call	ToLine
	call	DoRightOfLine
	ret
ToEnd	endp

; command: to the end of the text
EndCursor	proc	far
	EDITPROC
	call	BeginMove
	call	ToEnd
	LEAVEPROC
EndCursor	endp

DoEndCursor	proc	far
	EDITPROC
	call	ToEnd
	LEAVEPROC
DoEndCursor	endp

LineUp	proc	near
	mov	ax, win.line
	cmp	ax, 1
	je	@@go
	dec	ax
@@go:
	call	ToLine
	ret
LineUp	endp

DoCursorUp	proc	far
	EDITPROC
	call	LineUp
	LEAVEPROC
DoCursorUp	endp

; command
CursorUp	proc	far
	EDITPROC
	call	BeginMove
	call	LineUp
	LEAVEPROC
CursorUp	endp

LineDown	proc	near
	mov	ax, win.line
	cmp	ax, -1
	jae	@@go
	inc	ax
@@go:
	call	ToLine
	ret
LineDown	endp

DoCursorDown	proc	far
	EDITPROC
	call	LineDown
	LEAVEPROC
DoCursorDown	endp

; command
CursorDown	proc	far
	EDITPROC
	call	BeginMove
	call	LineDown
	LEAVEPROC
CursorDown	endp

; line AX becomes the first one of the window, if the text has it
ScrollTo	proc	near
	cmp	ax, 1
	adc	ax, 0
	push	ax
	call	FindText
	call	LoadEdit
	pop	ax
	mov	cx, firstLine
	add	cx, [bx].textLines
	cmp	ax, cx
	jae	@@leave
	mov	cx, ax
	mov	win.topLine, ax
@@leave:
	mov	ax, win.line
	mov	paintLine, ax
	ret
ScrollTo	endp

; command: the text moves down by a line; the cursor stays where it is in the text
ScrollScreenDown	proc	far
	EDITPROC
	mov	ax, win.topLine
	test	ax, ax
	je	@@go
	dec	ax
@@go:
	call	ScrollTo
	LEAVEPROC
ScrollScreenDown	endp

; command: the text moves up
ScrollScreenUp	proc	far
	EDITPROC
	mov	ax, win.topLine
	cmp	ax, -1
	jae	@@go
	inc	ax
@@go:
	call	ScrollTo
	LEAVEPROC
ScrollScreenUp	endp

; command: a page back, without the cursor
PageScreenUp	proc	far
	EDITPROC
	mov	ax, win.topLine
	sub	ax, win.rows
	jae	@@go
	sub	ax, ax
@@go:
	inc	ax
	call	ScrollTo
	LEAVEPROC
PageScreenUp	endp

; command: a page forward, without the cursor
PageScreenDown	proc	far
	EDITPROC
	mov	ax, win.topLine
	dec	ax
	add	ax, win.rows
	cmp	ax, -1
	jbe	@@go
	mov	ax, -1
@@go:
	call	ScrollTo
	LEAVEPROC
PageScreenDown	endp

; command: a page back, less one line
PageUp	proc	far
	EDITPROC
	call	BeginMove
	call	LeaveLine
	call	LoadEdit
	mov	bx, win.rows
	dec	bx
	mov	ax, win.topLine
	sub	ax, bx
	ja	@@haveTop
	mov	ax, 1
@@haveTop:
	mov	bx, ax
	sub	bx, win.topLine		; as many lines as the window goes
	add	win.line, bx
	jb	@@checkLine
	mov	win.line, 1
@@checkLine:
	cmp	win.line, 1
	jae	@@go
	inc	win.line
@@go:
	call	ScrollTo
	LEAVEPROC
PageUp	endp

; command: a page forward, less one line
PageDown	proc	far
	EDITPROC
	call	BeginMove
	call	LeaveLine
	call	LoadEdit
	mov	bx, win.rows
	dec	bx
	mov	ax, win.topLine
	add	ax, bx
	add	win.line, bx
	jae	@@check
	mov	ax, -1
	mov	win.line, ax
@@check:
	push	ax
	call	CheckPlace
	call	LoadEdit
	pop	ax
	cmp	ax, win.line
	jbe	@@go
	mov	ax, win.line
@@go:
	call	ScrollTo
	LEAVEPROC
PageDown	endp

; command: when the window has moved away from the cursor, the cursor follows
FixCursorPos	proc	far
	EDITPROC
	call	BeginMove
	mov	ax, win.column
	cmp	ax, 1
	adc	ax, 0
	mov	win.column, ax
	sub	ax, win.leftColumn
	jb	@@setColumn
	sub	ax, win.columns
	jb	@@lines
	inc	ax
@@setColumn:
	sub	win.column, ax
@@lines:
	call	CheckPlace
	call	LoadEdit
	mov	ax, win.line
	sub	ax, win.topLine
	jb	@@setLine
	sub	ax, win.rows
	jb	@@leave
	inc	ax
@@setLine:
	je	@@leave
	push	ax
	call	LeaveLine
	call	LoadEdit
	pop	ax
	sub	win.line, ax
	sub	paintLine, ax
@@leave:
	LEAVEPROC
FixCursorPos	endp

; The cursor leaves its line. If the text was changed the line is tidied up: tabs instead of the blanks at its
; begin (OPTIMAL_FILL), and none at its end
LeaveLine	proc	far
	EDITPROC
	test	status, MODIFIED
	je	@@leave
	call	FillWithTabs
	call	TrimLine
	call	LoadEdit
	test	win.redraw, DRAW_ANY	; what was to paint is not one line any more
	je	@@leave
	and	win.redraw, not DRAW_ANY
	or	win.redraw, DRAW_ALL
@@leave:
	LEAVEPROC
LeaveLine	endp

; command: result = the number of the character at the cursor in its line, from 1
CursorOffset	proc	far
	EDITPROC
	call	CheckPlace
	call	FindCursor
	call	LoadEdit
	mov	ax, bx
	sub	ax, di
	sub	ax, LINE_HEAD-1
	jg	@@set
	mov	ax, 1
@@set:
	mov	result, ax
	LEAVEPROC
CursorOffset	endp

; command: argument = the line and the column
GotoPosition	proc	far
	EDITPROC
	call	BeginMove
	mov	ax, argument
	cmp	ax, win.line
	je	@@column
	push	ax
	call	LeaveLine
	call	LoadEdit
	pop	ax
	mov	win.line, ax
@@column:
	mov	ax, argument+2
	mov	win.column, ax
	call	CheckPlace
	LEAVEPROC
GotoPosition	endp

EDIT2_TEXT	ends
	end
