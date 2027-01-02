; /* target: ovr382 */
; /* place: EDIT2_TEXT ovr382:0000 */
; /* opts: /ml /m3 */
; /* in 3.0: 67 at 0000 */
; EDITCURS.ASM: the commands that move the cursor or the window.
;
ifdef	TC101
; Some of them have a second name, or exist twice, for the rest of the engine.
else
; Most of them exist twice: the command itself first writes a record for undo and gives up the selection
; (BeginMove), and the other one, whose name begins with Do, is for the rest of the engine.
endif

	locals
	include EDIT.INC
	include KEYTABLE.INC

EDIT2_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT2_TEXT, ds:nothing, ss:DGROUP
; the other modules of this segment
ifdef	TC101
	extrn	EK_OPTIMAL_FILL:far, EK_TRIM_END_OF_LINE:far
else
	extrn	EK_OPTIMAL_FILL:far, EK_TRIM_END_OF_LINE:far, MCMD_HIDE_BLOCK:far
	extrn	MCMD_SET_BLOCK_BEG:far, MCMD_SET_BLOCK_END:far
endif
	public	EK_CHECK_WHITESPACE, EK_CLEAN_LINE_UP, EK_CURSOR_CHAR_LEFT, EK_CURSOR_CHAR_RIGHT
	public	EK_CURSOR_DOWN, EK_CURSOR_LEFT, EK_CURSOR_RIGHT, EK_CURSOR_SWITCHED_LEFT
	public	EK_CURSOR_SWITCHED_RIGHT, EK_CURSOR_UP, EK_END_CURSOR, EK_FIX_SCREEN_POS
	public	EK_HOME_CURSOR, EK_IS_WORD_CHARACTER, EK_LEFT_OF_LINE, EK_RIGHT_OF_LINE
	public	MCMD_BOTTOM_OF_SCREEN, MCMD_CURSOR_CHAR_LEFT, MCMD_CURSOR_CHAR_RIGHT
	public	MCMD_CURSOR_DOWN, MCMD_CURSOR_LEFT, MCMD_CURSOR_RIGHT, MCMD_CURSOR_SWITCHED_LEFT
	public	MCMD_CURSOR_SWITCHED_RIGHT, MCMD_CURSOR_UP, MCMD_END_CURSOR, MCMD_FIX_CURSOR_POS
ifdef	TC101
	public	MCMD_FIX_SCREEN_POS, MCMD_GET_CURSOR, MCMD_HOME_CURSOR
else
	public	MCMD_FIX_SCREEN_POS, MCMD_GET_CURSOR, MCMD_GO_TO_POSITION, MCMD_HOME_CURSOR
endif
	public	MCMD_LEFT_OF_LINE, MCMD_PAGE_DOWN, MCMD_PAGE_UP, MCMD_RIGHT_OF_LINE
	public	MCMD_RIGHT_OF_WORD, MCMD_SCROLL_DOWN, MCMD_SCROLL_FORWARD_PAGE
	public	MCMD_SCROLL_PRIOR_PAGE, MCMD_SCROLL_UP, MCMD_TOP_OF_SCREEN, MCMD_WORD_LEFT
	public	MCMD_WORD_RIGHT

ifndef	TC101
; writes the place of the cursor for undo. With REPLACE_BLOCK the block goes away
BeginMove	proc	near
	call	EK_NOTE_PLACE
	call	EK_LOAD_EDIT
	test	ds:win.options, REPLACE_BLOCK
	je	@@leave
ifdef	BC30
	test	ds:win.options, EXTENDING
	jne	@@leave
	and	ds:win.options, not REPLACE_BLOCK
endif
	call	EK_BLOCK_VISIBLE
	call	EK_LOAD_EDIT
ifdef	BC30
	je	@@hidden
else
	je	@@leave
endif
	call	MCMD_HIDE_BLOCK
	call	MCMD_SET_BLOCK_BEG
	call	MCMD_SET_BLOCK_END
	call	EK_LOAD_EDIT
ifdef	BC30
@@hidden:
	or	ds:win.options, REPLACE_BLOCK
endif
@@leave:
	ret
BeginMove	endp
endif

; puts the cursor on the character ES:BX of the line ES:DI
CursorToChar	proc	near
	call	EK_GET_COLUMN
	call	EK_LOAD_EDIT
	mov	ds:win.column, ax
	call	EK_FIX_SCREEN_POS
	call	EK_LOAD_EDIT
	ret
CursorToChar	endp

; ES:BX goes back by one character. AL = 0, 1: now the first one of the line, -1: now the end of the line before.
; Carry: it was the first one of the text
PreviousChar	proc	near
	test	di, di
	je	@@none
	call	EK_LOAD_SEGMENT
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
	cmp	ds:win.line, 1
	jbe	@@none
	call	EK_CLEAN_LINE_UP
	call	EK_LOAD_EDIT
	dec	ds:win.line
	mov	ax, ds:win.line
	mov	ds:paintLine, ax
	mov	ds:win.column, -1		; behind the end; EK_FIND_CURSOR says how far
	call	EK_FIND_CURSOR
	call	EK_LOAD_SEGMENT
	sub	ds:win.column, ax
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
	call	EK_LOAD_SEGMENT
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
	call	EK_CHECK_LAST_LINE
	jb	@@none
	call	EK_CLEAN_LINE_UP
	call	EK_LOAD_EDIT
	inc	ds:win.line
	mov	ds:win.column, 1
	mov	ax, ds:win.line
	mov	ds:paintLine, ax
	call	EK_FIND_CURSOR
	call	EK_LOAD_SEGMENT
	mov	al, 1
	clc
	jmp	@@leave
@@none:
	stc
@@leave:
	ret
NextChar	endp

; command: to the beginning of the word, or of the word before
MCMD_WORD_LEFT	proc	far
	EDITPROC
ifndef	TC101
	call	BeginMove
endif
	call	EK_FIND_CURSOR
@@blanks:
	call	PreviousChar
	jb	@@done
	cmp	al, 0ffh
	je	@@done
	call	EK_IS_WORD_CHARACTER
	je	@@blanks
@@word:
	call	PreviousChar
	jb	@@done
	cmp	al, 0ffh
	je	@@begin
	call	EK_IS_WORD_CHARACTER
	jne	@@word
@@begin:
	call	NextChar
@@done:
	call	CursorToChar
	LEAVEPROC
MCMD_WORD_LEFT	endp

; command: to the beginning of the next word
MCMD_WORD_RIGHT	proc	far
	EDITPROC
ifndef	TC101
	call	BeginMove
endif
	call	EK_FIND_CURSOR
	jmp	@@check
@@word:
	call	NextChar
	jb	@@done
	cmp	al, 0ffh
	je	@@done
@@check:
	call	EK_IS_WORD_CHARACTER
	jne	@@word
@@blanks:
	call	NextChar
	jb	@@done
	cmp	al, 0ffh
	je	@@done
	call	EK_IS_WORD_CHARACTER
	je	@@blanks
@@done:
	call	CursorToChar
	LEAVEPROC
MCMD_WORD_RIGHT	endp

; command: behind the word, or the next word
MCMD_RIGHT_OF_WORD	proc	far
	EDITPROC
ifndef	TC101
	call	BeginMove
endif
	call	EK_FIND_CURSOR
	jmp	@@check
@@blanks:
	call	NextChar
	jb	@@done
@@check:
	call	EK_IS_WORD_CHARACTER
	je	@@blanks
@@word:
	call	NextChar
	jb	@@done
	cmp	al, 0ffh
	je	@@done
	call	EK_IS_WORD_CHARACTER
	jne	@@word
@@done:
	call	CursorToChar
	LEAVEPROC
MCMD_RIGHT_OF_WORD	endp

ifdef	TC101
MCMD_CURSOR_CHAR_RIGHT	proc	far
	EDITPROC
else
CharRight	proc	near
endif
	call	EK_FIND_CURSOR
	call	NextChar
	call	CursorToChar
ifdef	TC101
	LEAVEPROC
MCMD_CURSOR_CHAR_RIGHT	endp
else
	ret
CharRight	endp

; command: to the next character, also into the next line
MCMD_CURSOR_CHAR_RIGHT	proc	far
	EDITPROC
	call	BeginMove
	call	CharRight
	LEAVEPROC
MCMD_CURSOR_CHAR_RIGHT	endp

EK_CURSOR_CHAR_RIGHT	proc	far
	EDITPROC
	call	CharRight
	LEAVEPROC
EK_CURSOR_CHAR_RIGHT	endp
endif

ifdef	TC101
MCMD_CURSOR_CHAR_LEFT	proc	far
	EDITPROC
else
CharLeft	proc	near
endif
	call	EK_FIND_CURSOR
	call	PreviousChar
	call	CursorToChar
ifdef	TC101
	LEAVEPROC
MCMD_CURSOR_CHAR_LEFT	endp
else
	ret
CharLeft	endp

; command: to the character before, also into the line before
MCMD_CURSOR_CHAR_LEFT	proc	far
	EDITPROC
	call	BeginMove
	call	CharLeft
	LEAVEPROC
MCMD_CURSOR_CHAR_LEFT	endp

EK_CURSOR_CHAR_LEFT	proc	far
	EDITPROC
	call	EK_FIND_CURSOR
	call	PreviousChar
	call	CursorToChar
	LEAVEPROC
EK_CURSOR_CHAR_LEFT	endp
endif

; Is the character ES:BX of the line ES:DI one of a word, as the table of keys has it? Zero flag: no
EK_IS_WORD_CHARACTER	proc	far
	push	bp
	mov	bp, sp
	test	di, di
	je	@@leave
	cmp	di, bx
	je	@@leave
	call	EK_LOAD_SEGMENT
	mov	ax, es:[di].lineLength
	add	ax, LINE_HEAD
	add	ax, di
	cmp	bx, ax
	mov	al, byte ptr es:[bx]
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
	les	bx, ds:win.keyTable
ifndef	BC30
	mov	es, es:[bx]
endif
	and	ch, es:[si].wordChars
	pop	bx
	pop	es
	xchg	si, ax
@@leave:
	LEAVEPROC
EK_IS_WORD_CHARACTER	endp

; Is the character ES:BX of the line ES:DI a blank or a tab? Zero flag: yes. Carry: it is the end of the line
EK_CHECK_WHITESPACE	proc	far
	push	bp
	mov	bp, sp
	test	di, di
	je	@@no
	cmp	di, bx
	je	@@no
	call	EK_LOAD_SEGMENT
	mov	ax, es:[di].lineLength
	add	ax, LINE_HEAD
	add	ax, di
	cmp	bx, ax
ifndef	BC30
	mov	al, byte ptr es:[bx]
endif
	jb	@@check
	or	al, 1
	stc
	jmp	@@leave
@@check:
ifdef	BC30
	mov	al, byte ptr es:[bx]
endif
	cmp	al, ' '
	je	@@inLine
	cmp	al, 9
@@inLine:
	clc
	jmp	@@leave
@@no:
	or	al, 1
@@leave:
	LEAVEPROC
EK_CHECK_WHITESPACE	endp

ifdef	TC101
MCMD_CURSOR_SWITCHED_RIGHT	label	far
MCMD_CURSOR_RIGHT	proc	far
	EDITPROC
else
ColumnRight	proc	near
endif
	mov	ax, ds:win.column
	inc	ax
ifdef	BC30
	cmp	ax, MAX_LINE
	ja	@@leave
else
	cmp	ax, MOST_COLUMNS
	jae	@@leave
endif
	mov	ds:win.column, ax
	call	EK_FIX_SCREEN_POS
@@leave:
ifdef	TC101
	LEAVEPROC
MCMD_CURSOR_RIGHT	endp
else
	ret
ColumnRight	endp

; command: to the next column
MCMD_CURSOR_SWITCHED_RIGHT	label	far
MCMD_CURSOR_RIGHT	proc	far
	EDITPROC
	call	BeginMove
	call	ColumnRight
	LEAVEPROC
MCMD_CURSOR_RIGHT	endp

EK_CURSOR_SWITCHED_RIGHT	label	far
EK_CURSOR_RIGHT	proc	far
	EDITPROC
	call	ColumnRight
	LEAVEPROC
EK_CURSOR_RIGHT	endp
endif

ifdef	TC101
MCMD_CURSOR_LEFT	proc	far
	EDITPROC
else
ColumnLeft	proc	near
endif
	mov	ax, ds:win.column
	dec	ax
	jbe	@@leave
	mov	ds:win.column, ax
	call	EK_FIX_SCREEN_POS
@@leave:
ifdef	TC101
	LEAVEPROC
MCMD_CURSOR_LEFT	endp
else
	ret
ColumnLeft	endp

; command: to the column before
MCMD_CURSOR_LEFT	proc	far
	EDITPROC
	call	BeginMove
	call	ColumnLeft
	LEAVEPROC
MCMD_CURSOR_LEFT	endp

EK_CURSOR_LEFT	proc	far
	EDITPROC
	call	ColumnLeft
	LEAVEPROC
EK_CURSOR_LEFT	endp
endif

; a column to the left, but without CURSOR_IN_TABS to the beginning of a tab
ifdef	TC101
MCMD_CURSOR_SWITCHED_LEFT	proc	far
	EDITPROC
else
SwitchedLeft	proc	near
endif
	test	ds:win.options, CURSOR_IN_TABS
	je	@@wholeTabs
	mov	ax, ds:win.column
	dec	ax
	jbe	@@leave
	mov	ds:win.column, ax
	jmp	@@fix
@@wholeTabs:
	cmp	ds:win.column, 1
	jle	@@fix
	dec	ds:win.column
	call	EK_FIND_CURSOR
	call	EK_LOAD_SEGMENT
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
	sub	ds:win.column, ax
@@fix:
	call	EK_FIX_SCREEN_POS
@@leave:
ifdef	TC101
	LEAVEPROC
MCMD_CURSOR_SWITCHED_LEFT	endp
else
	ret
SwitchedLeft	endp

; command: the same
MCMD_CURSOR_SWITCHED_LEFT	proc	far
	EDITPROC
	call	BeginMove
	call	SwitchedLeft
	LEAVEPROC
MCMD_CURSOR_SWITCHED_LEFT	endp

EK_CURSOR_SWITCHED_LEFT	proc	far
	EDITPROC
	call	SwitchedLeft
	LEAVEPROC
EK_CURSOR_SWITCHED_LEFT	endp
endif

; behind the last character of the line that is not a blank
ToEndOfLine	proc	near
	call	EK_WIDTH_OF_LINE
	call	EK_LOAD_EDIT
	inc	ax
	mov	ds:win.column, ax
	test	ds:win.options, KEEP_PLACES
	jne	@@fix
	push	ax
	call	EK_FIND_CURSOR
	pop	cx
@@next:
	dec	cx
	je	@@found
	call	PreviousChar
	jb	@@found
	call	EK_CHECK_WHITESPACE
	je	@@next
	call	NextChar
@@found:
	call	EK_GET_COLUMN
	call	EK_LOAD_EDIT
	mov	ds:win.column, ax
@@fix:
	call	EK_FIX_SCREEN_POS
	ret
ToEndOfLine	endp

EK_RIGHT_OF_LINE	proc	far
	EDITPROC
	call	ToEndOfLine
	LEAVEPROC
EK_RIGHT_OF_LINE	endp

; command
MCMD_RIGHT_OF_LINE	proc	far
	EDITPROC
ifndef	TC101
	call	BeginMove
endif
	call	ToEndOfLine
	LEAVEPROC
MCMD_RIGHT_OF_LINE	endp

ToBeginOfLine	proc	near
ifdef	BC30
	cmp	ds:win.column, 1
	je	@@leave
endif
	mov	ds:win.column, 1
	call	EK_FIX_SCREEN_POS
@@leave:
	ret
ToBeginOfLine	endp

EK_LEFT_OF_LINE	proc	far
	EDITPROC
	call	ToBeginOfLine
	LEAVEPROC
EK_LEFT_OF_LINE	endp

; command
MCMD_LEFT_OF_LINE	proc	far
	EDITPROC
ifdef	BC30
	cmp	ds:win.column, 1		; nothing to move: the selection stays
	je	@@leave
endif
ifndef	TC101
	call	BeginMove
endif
	call	ToBeginOfLine
@@leave:
	LEAVEPROC
MCMD_LEFT_OF_LINE	endp

; moves the window so that it shows the cursor. Without CURSOR_IN_TABS a cursor inside a tab goes behind it
MakeVisible	proc	near
ifdef	BC30
	cmp	ds:win.column, MAX_LINE
	jbe	@@notTooFar
	mov	ds:win.column, MAX_LINE
@@notTooFar:
endif
	test	ds:win.options, CURSOR_IN_TABS
	jne	@@column
	call	EK_FIND_CURSOR
	call	EK_LOAD_SEGMENT
	test	ax, ax
	je	@@column
	mov	cx, es:[di].lineLength
	mov	dx, bx
	sub	dx, di
	sub	dx, LINE_HEAD
	cmp	dx, cx
	jae	@@column
	mov	ax, ds:win.column
	mov	cx, ds:win.tabSize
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
ifdef	BC30
	cmp	ax, MAX_LINE
	jbe	@@inside
	sub	ax, ds:win.tabSize
@@inside:
endif
	mov	ds:win.column, ax
@@column:
	mov	ax, ds:win.column
	cmp	ax, 1
	adc	ax, 0
	mov	ds:win.column, ax
	sub	ax, ds:win.leftColumn
	jb	@@scroll
	sub	ax, ds:win.columns
	jb	@@lines
	inc	ax
@@scroll:
	add	ds:win.leftColumn, ax
@@lines:
	call	EK_CHECK_PLACE
	call	EK_LOAD_EDIT
	mov	ax, ds:win.line
	sub	ax, ds:win.topLine
	jb	@@scrollLines
	sub	ax, ds:win.rows
	jb	@@leave
	inc	ax
@@scrollLines:
	add	ds:win.topLine, ax
@@leave:
	clc
	ret
MakeVisible	endp

; MakeVisible for the rest of the engine
EK_FIX_SCREEN_POS	proc	far
	EDITPROC
	call	MakeVisible
	LEAVEPROC
EK_FIX_SCREEN_POS	endp

; command: the same
MCMD_FIX_SCREEN_POS	proc	far
	EDITPROC
	call	MakeVisible
	LEAVEPROC
MCMD_FIX_SCREEN_POS	endp

; the cursor goes to line AX
ToLine	proc	near
	push	ax
	call	EK_CLEAN_LINE_UP
	call	EK_LOAD_EDIT
	pop	ax
	cmp	ax, 1
	adc	ax, 0
	mov	ds:win.line, ax
	mov	ds:paintLine, ax
	call	EK_FIX_SCREEN_POS
	call	EK_LOAD_EDIT
	ret
ToLine	endp

; command
MCMD_TOP_OF_SCREEN	proc	far
	EDITPROC
ifndef	TC101
	call	BeginMove
endif
	mov	ax, ds:win.topLine
	call	ToLine
	LEAVEPROC
MCMD_TOP_OF_SCREEN	endp

; command
MCMD_BOTTOM_OF_SCREEN	proc	far
	EDITPROC
ifndef	TC101
	call	BeginMove
endif
	mov	ax, ds:win.topLine
	add	ax, ds:win.rows
	dec	ax
	call	ToLine
	LEAVEPROC
MCMD_BOTTOM_OF_SCREEN	endp

ifdef	TC101
MCMD_HOME_CURSOR	proc	far
	EDITPROC
else
ToHome	proc	near
endif
	call	EK_GOTO_FIRST_SEGMENT
	call	EK_LOAD_EDIT
	mov	ax, 1
	mov	ds:win.column, ax
	call	ToLine
ifdef	TC101
	LEAVEPROC
MCMD_HOME_CURSOR	endp
else
	ret
ToHome	endp

; command: to the beginning of the text
MCMD_HOME_CURSOR	proc	far
	EDITPROC
	call	BeginMove
	call	ToHome
	LEAVEPROC
MCMD_HOME_CURSOR	endp

EK_HOME_CURSOR	proc	far
	EDITPROC
	call	ToHome
	LEAVEPROC
EK_HOME_CURSOR	endp
endif

ifdef	TC101
MCMD_END_CURSOR	proc	far
	EDITPROC
else
ToEnd	proc	near
endif
	mov	ax, -1			; EK_CHECK_PLACE makes the last line of it
	call	ToLine
ifdef	TC101
	call	MCMD_RIGHT_OF_LINE
else
	call	EK_RIGHT_OF_LINE
endif
ifdef	TC101
	LEAVEPROC
MCMD_END_CURSOR	endp
else
	ret
ToEnd	endp

; command: to the end of the text
MCMD_END_CURSOR	proc	far
	EDITPROC
	call	BeginMove
	call	ToEnd
	LEAVEPROC
MCMD_END_CURSOR	endp

EK_END_CURSOR	proc	far
	EDITPROC
	call	ToEnd
	LEAVEPROC
EK_END_CURSOR	endp
endif

LineUp	proc	near
	mov	ax, ds:win.line
	cmp	ax, 1
	je	@@go
	dec	ax
@@go:
	call	ToLine
	ret
LineUp	endp

EK_CURSOR_UP	proc	far
	EDITPROC
	call	LineUp
	LEAVEPROC
EK_CURSOR_UP	endp

; command
MCMD_CURSOR_UP	proc	far
	EDITPROC
ifndef	TC101
	call	BeginMove
endif
	call	LineUp
	LEAVEPROC
MCMD_CURSOR_UP	endp

LineDown	proc	near
	mov	ax, ds:win.line
	cmp	ax, -1
	jae	@@go
	inc	ax
@@go:
	call	ToLine
	ret
LineDown	endp

EK_CURSOR_DOWN	proc	far
	EDITPROC
	call	LineDown
	LEAVEPROC
EK_CURSOR_DOWN	endp

; command
MCMD_CURSOR_DOWN	proc	far
	EDITPROC
ifndef	TC101
	call	BeginMove
endif
	call	LineDown
	LEAVEPROC
MCMD_CURSOR_DOWN	endp

ifdef	BC30
; line AX becomes the first one of the window, or the last line, if the text ends before
ScrollTo	proc	near
	push	ax
	test	ax, ax
	je	@@firstLine
	call	EK_FIND_LINE_SEGMENT
	call	EK_LOAD_EDIT
	jb	@@firstLine
	mov	cx, ds:firstLine
	add	cx, [bx].textLines
	dec	cx
	je	@@firstLine
	pop	ax
	cmp	cx, ax
	jae	@@setTop
	jmp	@@useCX
@@firstLine:
	pop	ax
	mov	cx, 1
@@useCX:
	mov	ax, cx
@@setTop:
	mov	ds:win.topLine, ax
else
; line AX becomes the first one of the window, if the text has it
ScrollTo	proc	near
	cmp	ax, 1
	adc	ax, 0
	push	ax
	call	EK_FIND_LINE_SEGMENT
	call	EK_LOAD_EDIT
	pop	ax
	mov	cx, ds:firstLine
	add	cx, [bx].textLines
	cmp	ax, cx
	jae	@@leave
	mov	cx, ax
	mov	ds:win.topLine, ax
@@leave:
endif
	mov	ax, ds:win.line
	mov	ds:paintLine, ax
	ret
ScrollTo	endp

; command: the text moves down by a line; the cursor stays where it is in the text
MCMD_SCROLL_DOWN	proc	far
	EDITPROC
	mov	ax, ds:win.topLine
	test	ax, ax
	je	@@go
	dec	ax
@@go:
	call	ScrollTo
	LEAVEPROC
MCMD_SCROLL_DOWN	endp

; command: the text moves up
MCMD_SCROLL_UP	proc	far
	EDITPROC
	mov	ax, ds:win.topLine
	cmp	ax, -1
	jae	@@go
	inc	ax
@@go:
	call	ScrollTo
	LEAVEPROC
MCMD_SCROLL_UP	endp

; command: a page back, without the cursor
MCMD_SCROLL_PRIOR_PAGE	proc	far
	EDITPROC
	mov	ax, ds:win.topLine
	sub	ax, ds:win.rows
	jae	@@go
	sub	ax, ax
@@go:
	inc	ax
	call	ScrollTo
	LEAVEPROC
MCMD_SCROLL_PRIOR_PAGE	endp

; command: a page forward, without the cursor
MCMD_SCROLL_FORWARD_PAGE	proc	far
	EDITPROC
	mov	ax, ds:win.topLine
	dec	ax
	add	ax, ds:win.rows
	cmp	ax, -1
	jbe	@@go
	mov	ax, -1
@@go:
	call	ScrollTo
	LEAVEPROC
MCMD_SCROLL_FORWARD_PAGE	endp

; command: a page back, less one line
MCMD_PAGE_UP	proc	far
	EDITPROC
ifndef	TC101
	call	BeginMove
endif
	call	EK_CLEAN_LINE_UP
	call	EK_LOAD_EDIT
	mov	bx, ds:win.rows
	dec	bx
	mov	ax, ds:win.topLine
	sub	ax, bx
	ja	@@haveTop
	mov	ax, 1
@@haveTop:
	mov	bx, ax
	sub	bx, ds:win.topLine		; as many lines as the window goes
	add	ds:win.line, bx
	jb	@@checkLine
	mov	ds:win.line, 1
@@checkLine:
	cmp	ds:win.line, 1
	jae	@@go
	inc	ds:win.line
@@go:
	call	ScrollTo
	LEAVEPROC
MCMD_PAGE_UP	endp

; command: a page forward, less one line
MCMD_PAGE_DOWN	proc	far
	EDITPROC
ifndef	TC101
	call	BeginMove
endif
	call	EK_CLEAN_LINE_UP
	call	EK_LOAD_EDIT
	mov	bx, ds:win.rows
	dec	bx
	mov	ax, ds:win.topLine
	add	ax, bx
ifdef	TC101
	jae	@@haveTop
	mov	ax, -1
@@haveTop:
	cmp	ax, 1
	adc	ax, 0
	mov	bx, ax
	sub	bx, ds:win.topLine		; as many lines as the window goes
	add	ds:win.line, bx
	jae	@@check
	mov	ds:win.line, -1
else
	add	ds:win.line, bx
	jae	@@check
	mov	ax, -1
	mov	ds:win.line, ax
endif
@@check:
	push	ax
	call	EK_CHECK_PLACE
ifdef	TC101
	pop	ax
else
	call	EK_LOAD_EDIT
	pop	ax
	cmp	ax, ds:win.line
	jbe	@@go
	mov	ax, ds:win.line
@@go:
endif
	call	ScrollTo
	LEAVEPROC
MCMD_PAGE_DOWN	endp

; command: when the window has moved away from the cursor, the cursor follows
MCMD_FIX_CURSOR_POS	proc	far
	EDITPROC
ifndef	TC101
	call	BeginMove
endif
	mov	ax, ds:win.column
	cmp	ax, 1
	adc	ax, 0
	mov	ds:win.column, ax
	sub	ax, ds:win.leftColumn
	jb	@@setColumn
	sub	ax, ds:win.columns
	jb	@@lines
	inc	ax
@@setColumn:
	sub	ds:win.column, ax
@@lines:
	call	EK_CHECK_PLACE
	call	EK_LOAD_EDIT
	mov	ax, ds:win.line
	sub	ax, ds:win.topLine
	jb	@@setLine
	sub	ax, ds:win.rows
	jb	@@leave
	inc	ax
@@setLine:
	je	@@leave
	push	ax
	call	EK_CLEAN_LINE_UP
	call	EK_LOAD_EDIT
	pop	ax
	sub	ds:win.line, ax
	sub	ds:paintLine, ax
@@leave:
	LEAVEPROC
MCMD_FIX_CURSOR_POS	endp

EDIT2_TEXT	ends

; declared here, not at the end, for the order of the relocations: see EDIT.INC
	extrn	EK_CHECK_PLACE:far

EDIT2_TEXT	segment	byte public 'CODE'

; The cursor leaves its line. If the text was changed the line is tidied up: tabs instead of the blanks at its
; begin (OPTIMAL_FILL), and none at its end
EK_CLEAN_LINE_UP	proc	far
	EDITPROC
ifdef	TC101
	test	ds:status, MODIFIED or MODIFIED_NOW
	je	@@leave
	mov	ax, ds:win.line
	cmp	ax, ds:win.restoreLine		; only what EK_KEEP_LINE has seen
	jb	@@leave
	cmp	ax, ds:win.restoreEndLine
	ja	@@leave
else
	test	ds:status, MODIFIED
	je	@@leave
endif
	call	EK_OPTIMAL_FILL
	call	EK_TRIM_END_OF_LINE
	call	EK_LOAD_EDIT
	test	ds:win.redraw, DRAW_ANY	; what was to paint is not one line any more
	je	@@leave
	and	ds:win.redraw, not DRAW_ANY
	or	ds:win.redraw, DRAW_ALL
@@leave:
	LEAVEPROC
EK_CLEAN_LINE_UP	endp

; command: result = the number of the character at the cursor in its line, from 1
MCMD_GET_CURSOR	proc	far
	EDITPROC
	call	EK_CHECK_PLACE
	call	EK_FIND_CURSOR
	call	EK_LOAD_EDIT
	mov	ax, bx
	sub	ax, di
	sub	ax, LINE_HEAD-1
	jg	@@set
	mov	ax, 1
@@set:
	mov	ds:result, ax
	LEAVEPROC
MCMD_GET_CURSOR	endp

ifndef	TC101
; command: argument = the line and the column
MCMD_GO_TO_POSITION	proc	far
	EDITPROC
ifndef	TC101
	call	BeginMove
endif
	mov	ax, ds:argument
	cmp	ax, ds:win.line
	je	@@column
	push	ax
	call	EK_CLEAN_LINE_UP
	call	EK_LOAD_EDIT
	pop	ax
	mov	ds:win.line, ax
@@column:
	mov	ax, ds:argument+2
	mov	ds:win.column, ax
ifdef	BC30
	call	EK_FIX_SCREEN_POS
else
	call	EK_CHECK_PLACE
endif
	LEAVEPROC
MCMD_GO_TO_POSITION	endp
endif

EDIT2_TEXT	ends

ifdef	TC101
	extrn	EK_CHECK_LAST_LINE:far, EK_FIND_CURSOR:far, EK_FIND_LINE_SEGMENT:far
else
	extrn	EK_BLOCK_VISIBLE:far, EK_CHECK_LAST_LINE:far, EK_FIND_CURSOR:far, EK_FIND_LINE_SEGMENT:far
endif
	extrn	EK_GET_COLUMN:far, EK_GOTO_FIRST_SEGMENT:far, EK_LOAD_EDIT:far, EK_LOAD_SEGMENT:far
ifdef	TC101
	extrn	EK_WIDTH_OF_LINE:far
else
	extrn	EK_NOTE_PLACE:far, EK_WIDTH_OF_LINE:far
endif

	end
