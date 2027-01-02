; /* target: ovr380 */
; /* place: EDIT0_TEXT ovr380:0C3F */
; /* opts: /ml /m3 */
; /* in 3.0: 65 at 0C62 */
; EDITSHOW.ASM: paints the window. A row is made on the stack, characters and attributes, and DRAWLINE puts it on
; the screen. In Turbo C++ 1.01 the row is made behind the list of TEXTs in EDITDATA.
;
; Several windows can show the same text. The record of the IDE for this window is one of an array, which ends
; with the page -1, and the others with the same text are painted as well: their records take the place of the
; one in EDITDATA for that time.

	locals
	include EDIT.INC

_DATA	segment	word public 'DATA'
	extrn	editData:dword
	extrn	editorWindow:dword
ifdef	BC30
	extrn	paintUntil:dword
endif
_DATA	ends

ifdef	BC30
; for the colours of words (inferred). In 3.0 it is empty, and nobody uses it but PaintWindow, which has its segment in a variable
SYNTAX_DATA	segment	para public 'FAR_DATA'
syntaxTable	db	400h dup (0)
SYNTAX_DATA	ends
	extrn	CLOCKTICKS:far
endif

	extrn	CURRENTPAGE:far, DRAWLINE:far, EK_ERROR:far, EK_LOAD_EDIT:far
	extrn	EK_LOAD_SEGMENT:far, HANDLEADDRESS:far, KEYISWAITING:far, PLACEEDITCURSOR:far
	extrn	STARTLINEDRAWING:far, STOPLINEDRAWING:far, USEPAGE:far

ifdef	TC101
; variables on the stack, set up by the far procedures and used by all
FRAME		equ	18h
else
; variables on the stack, set up by the far procedures and used by all. The row lies below them
ifdef	BC30
FRAME		equ	24h
firstState	equ	byte ptr [bp-20h]	; lineZero of the first line that is painted
syntaxSegment	equ	word ptr [bp-22h]	; of syntaxTable with SHOW_SYNTAX, or 0. Nothing reads these three
hiddenLength	equ	word ptr [bp-24h]	; characters to the left of the window
else
FRAME		equ	1eh
endif
endif
row		equ	word ptr [bp-2]
toNextColour	equ	word ptr [bp-4]	; characters until the colour changes, -1: it does not
runLength	equ	word ptr [bp-6]	; and then until it changes back
colours		equ	word ptr [bp-8]	; the present one, and the other one in the high byte
oldPage		equ	word ptr [bp-0ah]
ifdef	TC101
foundFrom	equ	word ptr [bp-0ch]	; what MCMD_SEARCH has found, as a pair of columns and lines, from 0; -1: nothing
foundFromLine	equ	word ptr [bp-0eh]
foundTo		equ	word ptr [bp-10h]
foundToLine	equ	word ptr [bp-12h]
thisWindow	equ	word ptr [bp-14h]	; offset of the record of the window with the cursor
redrawAll	equ	word ptr [bp-16h]	; its redraw
otherWindow	equ	word ptr [bp-18h]	; 0: the window with the cursor. What was found is shown there alone
else
foundFrom	equ	word ptr [bp-0eh]	; what MCMD_SEARCH has found, as a pair of columns and lines, from 0; -1: nothing
foundFromLine	equ	word ptr [bp-10h]
foundTo		equ	word ptr [bp-12h]
foundToLine	equ	word ptr [bp-14h]
stopForKey	equ	byte ptr [bp-16h]	; painting can stop when a key waits
thisWindow	equ	word ptr [bp-18h]	; offset of the record of the window with the cursor
redrawAll	equ	word ptr [bp-1ch]	; its redraw
otherWindow	equ	word ptr [bp-1eh]	; 0: the window with the cursor. What was found is shown there alone
endif

EDIT0_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT0_TEXT, ds:nothing, ss:DGROUP
ifdef	TC101
; the other modules of this segment
	extrn	EK_BLOCK_VISIBLE:far, EK_FIND_A_LINE:far, EK_GROW_BUFFER:far
else
; the other modules of this segment
	extrn	EK_BLOCK_VISIBLE:far, EK_FIND_A_LINE:far
endif
	public	EK_PAINT_ALL_WINDOWS, EK_PAINT_IF_NO_KEY, MCMD_FULL_PAINT_SCREEN
	public	MCMD_PAINT_SCREEN, MCMD_SMART_REFRESH_SCREEN
ifdef	BC30
	public	MCMD_EMPTY_91, MCMD_EMPTY_92
endif

; looks for line BX in the list of MARKs at the word ES:SI. AL = AH = its colour. Carry: found
FindMark	proc	near
	mov	ax, es
	or	ax, si
	je	@@none
	mov	es, es:[si]
	mov	si, 2
	mov	cx, es:[0]
	jcxz	@@none
	mov	di, size MARK
@@next:
	cmp	es:[si].markState, 0
	jle	@@notThis
	cmp	bx, es:[si].markLine
	je	@@found
@@notThis:
	add	si, di
	loop	@@next
@@none:
	clc
	ret
@@found:
	mov	al, es:[si].markColour
	mov	ah, al
	stc
	ret
FindMark	endp

ifdef	BC30
; no row is known to be blank anywhere
ForgetLengths	proc	near
	push	es
	push	di
	push	cx
	push	ax
	push	ds
	pop	es
	mov	di, offset win.rowLength
	mov	cx, errorRoutine-rowLength
	mov	al, 0ffh
	cld
	rep stosb
	pop	ax
	pop	cx
	pop	di
	pop	es
	ret
ForgetLengths	endp
endif

; command: paints all, also what should be there already
MCMD_FULL_PAINT_SCREEN	proc	far
	EDITPROC
ifdef	BC30
	call	ForgetLengths
else
	push	ds
	pop	es
	mov	di, offset win.rowLength
ifdef	TC101
	mov	cx, restoreLength-rowLength
else
	mov	cx, errorRoutine-rowLength
endif
	mov	al, 0ffh
	cld
	rep stosb
endif
	call	MCMD_PAINT_SCREEN
	LEAVEPROC
MCMD_FULL_PAINT_SCREEN	endp

; command: paints all rows
MCMD_PAINT_SCREEN	proc	far
	EDITPROC
	or	ds:win.redraw, DRAW_ALL
	call	MCMD_SMART_REFRESH_SCREEN
	LEAVEPROC
MCMD_PAINT_SCREEN	endp

; sets foundFrom to foundToLine: from tempColumn to foundColumn, whichever is first
FoundRange	proc	near
	cmp	otherWindow, 0
	jne	@@none
	mov	bx, ds:foundColumn
	test	bx, bx
	jle	@@none
	mov	ax, ds:win.tempLine
	cmp	ax, ds:win.line
	jb	@@backward
	ja	@@forward
	cmp	bx, ds:win.tempColumn
ifdef	BC30
	je	@@empty
else
	je	@@none
endif
	jb	@@backward
@@forward:
	dec	bx
	mov	foundTo, bx
	mov	foundToLine, ax
	mov	ax, ds:win.line
	mov	bx, ds:win.tempColumn
	dec	bx
	js	@@none
	mov	foundFrom, bx
	mov	foundFromLine, ax
	jmp	@@leave
@@backward:
	dec	bx
	mov	foundFrom, bx
	mov	foundFromLine, ax
	mov	ax, ds:win.line
	mov	bx, ds:win.tempColumn
	dec	bx
	js	@@none
	mov	foundTo, bx
	mov	foundToLine, ax
	jmp	@@leave
ifdef	BC30
; what was found has no characters
@@empty:
	mov	foundTo, bx
	mov	foundToLine, ax
	dec	bx
	mov	foundFrom, bx
	mov	foundFromLine, ax
	jmp	@@leave
endif
@@none:
	sub	ax, ax
	mov	foundFromLine, ax
	mov	foundToLine, ax
	dec	ax
	mov	foundFrom, ax
	mov	foundTo, ax
@@leave:
	ret
FoundRange	endp

; paints row AX of the window
PaintRow	proc	near
	mov	row, ax
ifdef	TC101
	mov	ax, ds:win.columns
	shl	ax, 1
	call	EK_GROW_BUFFER
	call	EK_LOAD_EDIT
	jae	@@haveRoom
	ret
@@haveRoom:
endif
	mov	ax, word ptr ds:win.textColour
	mov	colours, ax
	mov	ax, -1
	mov	toNextColour, ax
	mov	runLength, ax
	push	si
	push	di
	cld
	sub	bx, bx
	mov	ax, row
	add	ax, ds:win.topLine
ifdef	BC30
	jb	@@jumpColoured		; no text is so long
	cmp	foundFrom, -1
	je	@@notFound
	cmp	ax, foundFromLine
	jb	@@jumpColoured
else
	cmp	ax, foundFromLine
	jb	@@notFound
endif
	ja	@@checkFoundEnd
	mov	bx, foundFrom
@@checkFoundEnd:
	cmp	ax, foundToLine
ifdef	BC30
	ja	@@jumpColoured
else
	ja	@@notFound
endif
	mov	toNextColour, bx
	mov	bx, foundTo
	jne	@@jumpColoured
	mov	runLength, bx
@@jumpColoured:
	jmp	@@coloured
@@notFound:
	cmp	ax, ds:runLine
	jne	@@checkMarks
	mov	al, ds:win.runColour
	mov	ah, al
	mov	colours, ax
	mov	toNextColour, 0
	jmp	@@coloured
; a line with a colour of its own
@@checkMarks:
	mov	bx, ax
	les	si, ds:colouredLines
	call	FindMark
	jae	@@checkBlock
	mov	colours, ax
	mov	toNextColour, 0
	jmp	@@coloured
; the block. toNextColour and runLength get the columns where it begins and ends in this row
@@checkBlock:
	mov	ax, -1
	mov	toNextColour, ax
	call	EK_BLOCK_VISIBLE
	call	EK_LOAD_EDIT
	je	@@coloured
	mov	ax, ds:win.blockColumn
	mov	bx, ds:win.blockLine
	mov	cx, ds:win.endColumn
	mov	dx, ds:win.endLine
	dec	ax
	dec	cx
	mov	si, ds:win.topLine
	add	si, row
	cmp	si, bx
	jb	@@coloured
	jne	@@checkBlockEnd
	mov	toNextColour, ax
@@checkBlockEnd:
	cmp	si, dx
	ja	@@coloured
	jne	@@checkInside
	mov	runLength, cx
@@checkInside:
	cmp	si, bx
	je	@@coloured
	mov	toNextColour, 0
@@coloured:
	mov	ax, toNextColour
	sub	runLength, ax
; the line. First what is to the left of the window: DX = the column, BX = what is left of toNextColour
	mov	ax, ds:win.topLine
	add	ax, row
ifdef	BC30
	jb	@@jumpEmpty
	call	EK_FIND_A_LINE
	call	EK_LOAD_SEGMENT
	jb	@@jumpEmpty
	cmp	bx, dx
	jae	@@jumpEmpty
else
	call	EK_FIND_A_LINE
	call	EK_LOAD_SEGMENT
	jb	@@emptyRow
	cmp	bx, dx
	jae	@@emptyRow
endif
	mov	cx, es:[bx].lineLength
	lea	si, [bx].lineText
	sub	dx, dx
	mov	di, ds:win.leftColumn
	dec	di
	mov	bx, toNextColour
@@nextRun:
	inc	bx
@@nextHidden:
	dec	bx
	je	@@changeHidden
	jcxz	@@emptyRow
	cmp	dx, di
	jae	@@visible
	lods	byte ptr es:[si]
ifdef	BC30
	inc	hiddenLength
endif
	cmp	al, 9
	je	@@hiddenTab
	inc	dx
ifdef	BC30
	dec	cx
	jmp	@@nextHidden
else
	loop	@@nextHidden
endif
@@jumpEmpty:
	jmp	@@emptyRow
@@changeHidden:
	mov	ax, colours
	xchg	ah, al
	mov	colours, ax
	mov	bx, runLength
	mov	runLength, -1
	jmp	@@nextRun
@@hiddenTab:
	mov	ax, dx
	push	cx
	mov	cx, ds:win.tabSize
	cmp	cx, 1
	jg	@@tabStop
	inc	ax
	jmp	@@tabbed
@@tabStop:
	add	ax, cx
	sub	dx, dx
	push	ax
	div	cx
	pop	ax
	sub	ax, dx
@@tabbed:
	pop	cx
	mov	dx, ax
	loop	@@nextHidden
@@emptyRow:
ifdef	TC101
	push	ds
	pop	es
	mov	di, ds:textsEnd
	mov	cx, ds:win.columns
	mov	bx, di
	add	bx, cx
	add	bx, cx
else
	push	ss
	pop	es
	mov	cx, ds:win.columns
	lea	di, [bp-FRAME]		; the row lies below the variables
	mov	bx, di
	sub	di, cx
	sub	di, cx
endif
	jmp	@@fill
@@visible:
	inc	bx
	mov	toNextColour, bx
; the first character that can be seen. It may be a tab that began to the left, and AX is its rest
	mov	ax, dx
	sub	ax, di
ifdef	TC101
	mov	di, ds:textsEnd
	mov	bx, ds:win.columns
	cmp	ax, bx
	jb	@@firstColumn
else
	lea	di, [bp-FRAME]
	mov	bx, ds:win.columns
	sub	di, bx
	sub	di, bx
	cmp	ax, bx
	jbe	@@firstColumn
endif
	mov	ax, bx
@@firstColumn:
	shl	bx, 1
	add	bx, di
	mov	ah, byte ptr colours
	push	ds
ifndef	TC101
	push	ss
endif
	push	es
	pop	ds
	pop	es
	inc	cx
	cmp	al, 0
	je	@@counted
	push	cx
	mov	cl, al
	mov	ch, 0
	mov	al, ' '
	rep stosw
	pop	cx
	jmp	@@counted
; from here DS:SI = the text, ES:DI = the row
ifdef	BC30
@@nextVisible:
else
@@nextChar:
	cmp	di, bx
	jae	@@endOfLine
endif
	lodsb
	cmp	al, 9
	je	@@tab
	stosw
	inc	dx
@@counted:
	dec	toNextColour
	je	@@change
	loop	@@nextChar
	jmp	@@endOfLine
ifdef	BC30
@@nextChar:
	cmp	di, bx
	jae	@@endOfLine
	jmp	@@nextVisible
endif
ifdef	TC101
@@tab:
else
@@tab:
	pop	es
	push	es
endif
	push	cx
	push	ax
	mov	ax, dx
	sub	dx, dx
	mov	cx, es:[ds:win.tabSize]
ifdef	TC101
	cmp	cx, 1
else
	push	ss
	pop	es
	cmp	cx, 1
endif
	jle	@@haveWidth
	div	cx
	sub	cx, dx
@@haveWidth:
	mov	ax, bx
	sub	ax, di
	shr	ax, 1
	cmp	ax, cx
	jae	@@fits
	mov	cx, ax
@@fits:
	pop	ax
	mov	al, ' '
	rep stosw
	pop	cx
	sub	dx, dx
	jmp	@@counted
@@change:
	mov	ax, -1
	xchg	ax, runLength
	mov	toNextColour, ax
	mov	ax, colours
	xchg	ah, al
	mov	colours, ax
	xchg	ah, al
	loop	@@nextChar
@@endOfLine:
ifdef	TC101
	push	es
endif
	pop	ds
	mov	cx, bx
	sub	cx, di
	shr	cx, 1
; The rest of the row is blank. In another colour than that of the text it is written, else only as far as
; characters were there before
@@fill:
	mov	ax, colours
	cmp	al, ds:win.textColour
	je	@@length
	mov	ah, al
	mov	al, ' '
	rep stosw
@@length:
ifdef	TC101
	mov	ax, di
	sub	ax, ds:textsEnd
else
	lea	ax, [di+FRAME]		; DI - (BP - FRAME - 2 * columns), in characters
	sub	ax, bp
	add	ax, ds:win.columns
	add	ax, ds:win.columns
endif
	shr	ax, 1
	mov	si, row
	xchg	al, [si].rowLength	; the new length, and the old one
	sub	al, [si].rowLength
	jb	@@write
	mov	cx, bx
	sub	cx, di
	shr	cx, 1
	cmp	ax, cx
	ja	@@blanks
	mov	cx, ax
@@blanks:
	mov	ah, ds:win.textColour
	mov	al, ' '
	rep stosw
@@write:
ifdef	TC101
	mov	bx, ds:textsEnd
else
	lea	bx, [bp-FRAME]
	sub	bx, ds:win.columns
	sub	bx, ds:win.columns
endif
	sub	di, bx
	shr	di, 1
	cmp	di, ds:win.columns
	jbe	@@allColumns
	mov	di, ds:win.columns
@@allColumns:
	mov	ax, row
	inc	ax
	push	di
ifdef	TC101
	push	ds
	push	bx
	push	ss
else
	push	es
	push	bx
	push	ss
endif
	pop	ds
	call	DRAWLINE
	call	EK_LOAD_EDIT
	pop	di
	pop	si
	ret
PaintRow	endp

; paints the rows of the present window that redraw asks for. It begins with the line of the cursor and goes to
; the nearer end first
PaintWindow	proc	near
	mov	ax, ds:win.pageNumber
	test	ax, ax
	jns	@@onScreen
	jmp	@@leave
@@onScreen:
	push	ax
	push	ss
	pop	ds
	call	CURRENTPAGE
	mov	oldPage, ax
	push	ss
	pop	ds
	call	USEPAGE
	call	EK_LOAD_EDIT
	call	FoundRange
ifdef	BC30
	cmp	foundFrom, -1
	je	@@whichRows
	mov	ds:win.paintedTop, 0	; no line: all rows are painted
else
	mov	ax, foundFrom
	test	ax, ax
	js	@@whichRows
	or	ds:win.redraw, DRAW_ALL
endif
; BX = the first row to paint, CX = the row behind the last one
@@whichRows:
	sub	bx, bx
	mov	cx, ds:win.rows
	mov	ax, ds:win.topLine
	cmp	ds:win.paintedTop, ax
ifdef	BC30
	je	@@sameTop
	call	ForgetLengths
	jmp	@@all
@@sameTop:
else
	jne	@@all
endif
	mov	ax, ds:win.leftColumn
	test	ax, ax
	jg	@@haveLeft
	mov	ax, 1
	mov	ds:win.leftColumn, ax
@@haveLeft:
	cmp	ds:win.paintedLeft, ax
	jne	@@all
	mov	ax, ds:win.redraw
	test	ax, DRAW_ALL
	jne	@@all
	mov	bx, ds:paintLine
	sub	bx, ds:win.topLine
	je	@@someRows
	dec	bx
@@someRows:
	test	ax, DRAW_FROM_ABOVE
	jne	@@join
	mov	bx, ds:paintLine
	sub	bx, ds:win.topLine
	test	ax, DRAW_BELOW
	jne	@@join
	mov	cx, bx
	inc	cx
	test	ax, DRAW_LINE
	jne	@@join
	mov	ax, word ptr ds:win.repaintFrom	; repaintFrom and repaintTo
	test	ax, ax
	jne	@@oldRows
	jmp	@@cursor
@@oldRows:
	mov	cl, ah
	mov	bl, al
	mov	ch, 0
	mov	bh, 0
; and what was not painted last time
@@join:
	mov	ax, word ptr ds:win.repaintFrom
	test	ax, ax
	je	@@limit
	cmp	al, bl
	jae	@@joinEnd
	mov	bl, al
@@joinEnd:
	cmp	ah, cl
	jbe	@@limit
	mov	cl, ah
@@limit:
	cmp	cx, ds:win.rows
	jbe	@@all
	mov	cx, ds:win.rows
@@all:
	mov	ds:win.repaintFrom, bl
	mov	ds:win.repaintTo, cl
	cmp	bl, cl
ifdef	TC101
	jae	@@nothingLeft
else
	jb	@@paint
	jmp	@@nothingLeft
@@paint:
endif
ifdef	BC30
; It begins with the first row now. A key that waits can stop it when something was painted less than four ticks before
	push	bx
	push	ss
	pop	ds
	assume	ds:DGROUP
	call	CLOCKTICKS
	cmp	stopForKey, 0
	je	@@noKey
	cmp	dx, word ptr paintUntil+2
	jg	@@noKey
	jl	@@askForKey
	cmp	ax, word ptr paintUntil
	jae	@@noKey
@@askForKey:
	push	ax
	push	dx
	call	KEYISWAITING
	test	ax, ax
	pop	dx
	pop	ax
	je	@@noKey
	pop	bx
	assume	ds:nothing
	call	EK_LOAD_EDIT
	or	ds:status, KEY_WAITS
	jmp	@@nothingLeft
@@noKey:
	pop	bx
	assume	ds:DGROUP
	add	ax, 4
	adc	dx, 0
	mov	word ptr paintUntil+2, dx
	mov	word ptr paintUntil, ax
	assume	ds:nothing
	mov	al, bl
	sub	ah, ah
	inc	ax
	push	ax
	mov	al, 1
	push	ax
	call	STARTLINEDRAWING
	call	EK_LOAD_EDIT
	sub	ah, ah
	mov	firstState, ah
	mov	al, ds:win.repaintFrom
	add	ax, ds:win.topLine
	dec	ax
	je	@@haveState
	call	EK_FIND_A_LINE
	call	EK_LOAD_SEGMENT
	jb	@@haveState
	cmp	bx, dx
	jae	@@haveState
	mov	al, es:[bx].lineZero
	mov	firstState, al
@@haveState:
	sub	ax, ax
	test	ds:win.options, SHOW_SYNTAX
	je	@@haveSyntax
	mov	ax, seg syntaxTable
@@haveSyntax:
	mov	syntaxSegment, ax
@@nextDown:
	mov	al, ds:win.repaintFrom
	sub	ah, ah
	call	PaintRow
	inc	ds:win.repaintFrom
	mov	al, ds:win.repaintFrom
	cmp	al, ds:win.repaintTo
	jb	@@nextDown
else
	mov	ax, ds:paintLine
	sub	ax, ds:win.topLine
	cmp	al, bl
	jbe	@@down
	cmp	al, cl
	jae	@@up
	sub	cx, bx
	shr	cl, 1
ifdef	TC101
	sub	al, bl
	cmp	al, cl
else
	mov	ah, cl
	sub	al, bl
	push	ax
	cmp	stopForKey, 0
	je	@@noKey
	push	ss
	pop	ds
	call	KEYISWAITING
	call	EK_LOAD_EDIT
	test	ax, ax
	je	@@noKey
	or	ds:status, KEY_WAITS
	pop	ax			; leaves repaintFrom and repaintTo for the next time
	jmp	@@nothingLeft
@@noKey:
	pop	ax
	cmp	al, ah
endif
	ja	@@up
@@down:
	mov	al, ds:win.repaintFrom
	sub	ah, ah
	inc	ax
	push	ax
	mov	al, 1
	push	ax
	push	ss
	pop	ds
	call	STARTLINEDRAWING
	call	EK_LOAD_EDIT
@@nextDown:
	mov	al, ds:win.repaintFrom
	sub	ah, ah
	call	PaintRow
	inc	ds:win.repaintFrom
	mov	al, ds:win.repaintFrom
	cmp	al, ds:win.repaintTo
	jb	@@nextDown
	jmp	@@painted
@@up:
	mov	al, ds:win.repaintTo
	sub	ah, ah
	push	ax
	sub	ax, ax
	push	ax
	push	ss
	pop	ds
	call	STARTLINEDRAWING
	call	EK_LOAD_EDIT
@@nextUp:
	dec	ds:win.repaintTo
	js	@@painted
	mov	al, ds:win.repaintTo
	mov	ah, 0
	call	PaintRow
	mov	al, ds:win.repaintFrom
	cmp	al, ds:win.repaintTo
	jbe	@@nextUp
@@painted:
endif
	push	ss
	pop	ds
	call	STOPLINEDRAWING
	call	EK_LOAD_EDIT
@@nothingLeft:
	sub	ax, ax
	mov	word ptr ds:win.repaintFrom, ax
; the cursor, or 0 when it is outside
@@cursor:
	mov	ax, ds:win.column
	sub	ax, ds:win.leftColumn
	js	@@noCursor
	inc	ax
	cmp	ax, ds:win.columns
	ja	@@noCursor
	push	ax
	mov	ax, ds:win.line
	sub	ax, ds:win.topLine
	js	@@dropColumn
	inc	ax
	cmp	ax, ds:win.rows
	jbe	@@place
@@dropColumn:
	pop	ax
@@noCursor:
	sub	ax, ax
	push	ax
@@place:
	push	ax
	push	ss
	pop	ds
	call	PLACEEDITCURSOR
	push	oldPage
	push	ss
	pop	ds
	call	USEPAGE
	call	EK_LOAD_EDIT
	mov	ax, ds:win.topLine
	mov	ds:win.paintedTop, ax
	mov	ax, ds:win.leftColumn
	mov	ds:win.paintedLeft, ax
@@leave:
	ret
PaintWindow	endp

ifdef	TC101
; paints what redraw asks for, unless a key waits
EK_PAINT_IF_NO_KEY	proc	far
	EDITPROC	FRAME
	and	ds:status, low (not KEY_WAITS)
	push	ss
	pop	ds
	call	KEYISWAITING
	call	EK_LOAD_EDIT
	test	ax, ax
	je	@@paint
	or	ds:status, KEY_WAITS
	jmp	@@leave
@@paint:
	mov	otherWindow, 0
	call	PaintWindow
@@leave:
	LEAVEPROC
EK_PAINT_IF_NO_KEY	endp

; command: paints what redraw asks for
MCMD_SMART_REFRESH_SCREEN	proc	far
	EDITPROC	FRAME
	and	ds:status, low (not KEY_WAITS)
	mov	otherWindow, 0
	call	PaintWindow
	LEAVEPROC
MCMD_SMART_REFRESH_SCREEN	endp

; paints the other windows with this text
else
; copies the record of the window back to the IDE, and paints the other windows with this text
endif
EK_PAINT_ALL_WINDOWS	proc	far
	EDITPROC	FRAME
	mov	ax, ds:win.redraw
	test	ax, DRAW_ANY
ifdef	TC101
	je	@@restore
else
	jne	@@paint
	jmp	@@leave
@@paint:
endif
	mov	redrawAll, ax
	mov	otherWindow, 1
	mov	ax, ds:win.line
	mov	ds:paintLine, ax
ifndef	TC101
	push	ss
	pop	ds
	assume	ds:DGROUP
	push	word ptr editorWindow+2
	call	HANDLEADDRESS
	mov	es, dx
	mov	di, word ptr editorWindow
	lds	bx, editData
	mov	ds, [bx]
	assume	ds:nothing
	sub	si, si
	mov	cx, size EDWINDOW / 2
	cld
	rep movsw
endif
	sub	si, si
@@next:
	test	ds:status, KEY_WAITS
	jne	@@restore
	push	si
	push	ss
	pop	ds
	assume	ds:DGROUP
	mov	ax, word ptr editorWindow
	mov	thisWindow, ax
	push	word ptr editorWindow+2
	call	HANDLEADDRESS
	JUMP_PRESENT	dx, @@loaded, direct
	jmp	EK_ERROR
@@loaded:
	mov	es, dx
	lds	si, editData
	mov	ds, [si]
	assume	ds:nothing
	pop	si
@@search:
	cmp	si, thisWindow
	je	@@another
	mov	ax, es:[si].pageNumber
	inc	ax			; -1: the end of the array
	je	@@restore
	js	@@another		; not on the screen
	mov	ax, word ptr es:[si].edit
	cmp	ax, word ptr ds:win.edit
	jne	@@another
	mov	ax, word ptr es:[si].edit+2
	cmp	ax, word ptr ds:win.edit+2
	jne	@@another
	mov	ax, redrawAll
	mov	es:[si].redraw, ax
	jmp	@@found
@@another:
	add	si, size EDWINDOW	; the next record
	jmp	@@search
; back to the window with the cursor
@@restore:
ifndef	TC101
	push	ss
	pop	ds
	assume	ds:DGROUP
	push	word ptr editorWindow+2
	call	HANDLEADDRESS
	mov	si, word ptr editorWindow
	les	bx, editData
	mov	ds, dx
	assume	ds:nothing
	mov	es, es:[bx]
	sub	di, di
	mov	cx, size EDWINDOW / 2
	cld
	rep movsw
endif
	jmp	@@leave
; its record comes into EDITDATA, with the redraw of the first one
@@found:
ifndef	TC101
	mov	ax, es:[si].columns
	shl	ax, 1
	sub	sp, ax			; the row of PaintRow
	push	ax
endif
	push	si
	sub	di, di
	mov	ax, ds
	mov	bx, es
	mov	es, ax
	mov	ds, bx
	mov	cx, size EDWINDOW / 2
	cld
	rep movsw
	mov	ds, ax
ifdef	TC101
	call	PaintWindow
	push	ss
else
	mov	stopForKey, 0
	call	PaintWindow
	push	ss
endif
	pop	ds
	assume	ds:DGROUP
	push	word ptr editorWindow+2
	call	HANDLEADDRESS
	JUMP_PRESENT	dx, @@loadedAgain, direct
	jmp	EK_ERROR
@@loadedAgain:
	lds	si, editData
	mov	ds, [si]
	assume	ds:nothing
	and	ds:win.redraw, not DRAW_ANY
	mov	es, dx
	pop	di
	sub	si, si
	mov	cx, size EDWINDOW / 2
	cld
	rep movsw
ifdef	TC101
	mov	si, di
else
	mov	si, di
	pop	ax
	add	sp, ax
endif
	jmp	@@next
@@leave:
	LEAVEPROC
EK_PAINT_ALL_WINDOWS	endp

ifndef	TC101
; paints what redraw asks for, unless a key waits
EK_PAINT_IF_NO_KEY	proc	far
	EDITPROC	FRAME
	and	ds:status, low (not KEY_WAITS)
	mov	ax, ds:win.columns
	shl	ax, 1
	sub	sp, ax
	push	ax
	mov	otherWindow, 0
ifdef	BC30
	mov	stopForKey, 0
	test	ds:win.redraw, DRAW_ALL	; one line is painted at once
	je	@@paint
	inc	stopForKey
@@paint:
else
	mov	stopForKey, 1
endif
	call	PaintWindow
	pop	ax
	add	sp, ax
	call	EK_PAINT_ALL_WINDOWS
	call	EK_LOAD_EDIT
ifdef	BC30
	test	ds:status, KEY_WAITS	; the rest is painted next time
	jne	@@leave
	and	ds:win.redraw, not DRAW_ANY
@@leave:
else
	and	ds:win.redraw, not DRAW_ANY
endif
	LEAVEPROC
EK_PAINT_IF_NO_KEY	endp

; command: paints what redraw asks for
MCMD_SMART_REFRESH_SCREEN	proc	far
	EDITPROC	FRAME
	mov	ax, ds:win.columns
	shl	ax, 1
	sub	sp, ax
	push	ax
	and	ds:status, low (not KEY_WAITS)
	mov	stopForKey, 0
	mov	otherWindow, 0
	call	PaintWindow
	pop	ax
	add	sp, ax
	call	EK_PAINT_ALL_WINDOWS
	call	EK_LOAD_EDIT
	and	ds:win.redraw, not DRAW_ANY
	LEAVEPROC
MCMD_SMART_REFRESH_SCREEN	endp
endif

ifdef	BC30
; commands 91 and 92: they do nothing. TEMC has no names for them
MCMD_EMPTY_91	proc	far
	EDITPROC
	LEAVEPROC
MCMD_EMPTY_91	endp

MCMD_EMPTY_92	proc	far
	EDITPROC
	LEAVEPROC
MCMD_EMPTY_92	endp
endif

EDIT0_TEXT	ends
	end
