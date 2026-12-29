; /* target: ovr380 */
; /* place: EDIT0_TEXT ovr380:0C3F */
; /* opts: /ml /m3 */
; EDITSHOW.ASM: paints the window. A row is made on the stack, characters and attributes, and DRAWLINE puts it on
; the screen.
;
; Several windows can show the same text. The record of the IDE for this window is one of an array, which ends
; with the page -1, and the others with the same text are painted as well: their records take the place of the
; one in EDITDATA for that time.

	locals
	include EDIT.INC

_DATA	segment	word public 'DATA'
	extrn	editData:dword
	extrn	editorWindow:dword
_DATA	ends

	extrn	CURRENTPAGE:far, DRAWLINE:far, EK_ERROR:far, EK_LOAD_EDIT:far
	extrn	EK_LOAD_SEGMENT:far, HANDLEADDRESS:far, KEYISWAITING:far, PLACEEDITCURSOR:far
	extrn	STARTLINEDRAWING:far, STOPLINEDRAWING:far, USEPAGE:far

; variables on the stack, set up by the far procedures and used by all
row		equ	word ptr [bp-2]
toNextColour	equ	word ptr [bp-4]	; characters until the colour changes, -1: it does not
runLength	equ	word ptr [bp-6]	; and then until it changes back
colours		equ	word ptr [bp-8]	; the present one, and the other one in the high byte
oldPage		equ	word ptr [bp-0ah]
foundFrom	equ	word ptr [bp-0eh]	; what MCMD_SEARCH has found, as a pair of columns and lines, from 0; -1: nothing
foundFromLine	equ	word ptr [bp-10h]
foundTo		equ	word ptr [bp-12h]
foundToLine	equ	word ptr [bp-14h]
stopForKey	equ	byte ptr [bp-16h]	; painting can stop when a key waits
thisWindow	equ	word ptr [bp-18h]	; offset of the record of the window with the cursor
redrawAll	equ	word ptr [bp-1ch]	; its redraw
otherWindow	equ	word ptr [bp-1eh]	; 0: the window with the cursor. What was found is shown there alone

thisWindow	equ	word ptr [bp-18h]

EDIT0_TEXT	segment	byte public 'CODE'
	assume	cs:EDIT0_TEXT, ds:EDITDATA, ss:DGROUP
; the other modules of this segment
	extrn	EK_BLOCK_VISIBLE:far, EK_FIND_A_LINE:far
	public	EK_PAINT_ALL_WINDOWS, EK_PAINT_IF_NO_KEY, MCMD_FULL_PAINT_SCREEN
	public	MCMD_PAINT_SCREEN, MCMD_SMART_REFRESH_SCREEN

; looks for line BX in the list of MARKs at the word ES:SI. AL = AH = its colour. Carry: found
FindMark	proc	near
	mov	ax, es
	or	ax, si
	je	@@none
	mov	es, es:[si]
	mov	si, 2
	mov	cx, es:[nearOffset]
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

; command: paints all, also what should be there already
MCMD_FULL_PAINT_SCREEN	proc	far
	EDITPROC
	push	ds
	pop	es
	mov	di, offset win.rowLength
	mov	cx, leftColumn-rowLength-4
	mov	al, 0ffh
	cld
	rep stosb
	call	MCMD_PAINT_SCREEN
	LEAVEPROC
MCMD_FULL_PAINT_SCREEN	endp

; command: paints all rows
MCMD_PAINT_SCREEN	proc	far
	EDITPROC
	or	win.redraw, DRAW_ALL
	call	MCMD_SMART_REFRESH_SCREEN
	LEAVEPROC
MCMD_PAINT_SCREEN	endp

; sets foundFrom to foundToLine: from tempColumn to foundColumn, whichever is first
FoundRange	proc	near
	cmp	otherWindow, 0
	jne	@@none
	mov	bx, foundColumn
	test	bx, bx
	jle	@@none
	mov	ax, win.tempLine
	cmp	ax, win.line
	jb	@@backward
	ja	@@forward
	cmp	bx, win.tempColumn
	je	@@none
	jb	@@backward
@@forward:
	dec	bx
	mov	foundTo, bx
	mov	foundToLine, ax
	mov	ax, win.line
	mov	bx, win.tempColumn
	dec	bx
	js	@@none
	mov	foundFrom, bx
	mov	foundFromLine, ax
	jmp	@@leave
@@backward:
	dec	bx
	mov	foundFrom, bx
	mov	foundFromLine, ax
	mov	ax, win.line
	mov	bx, win.tempColumn
	dec	bx
	js	@@none
	mov	foundTo, bx
	mov	foundToLine, ax
	jmp	@@leave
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
	mov	ax, word ptr win.textColour
	mov	colours, ax
	mov	ax, -1
	mov	toNextColour, ax
	mov	runLength, ax
	push	si
	push	di
	cld
	sub	bx, bx
	mov	ax, row
	add	ax, win.topLine
	cmp	ax, foundFromLine
	jb	@@notFound
	ja	@@checkFoundEnd
	mov	bx, foundFrom
@@checkFoundEnd:
	cmp	ax, foundToLine
	ja	@@notFound
	mov	toNextColour, bx
	mov	bx, foundTo
	jne	@@jumpColoured
	mov	runLength, bx
@@jumpColoured:
	jmp	@@coloured
@@notFound:
	cmp	ax, runLine
	jne	@@checkMarks
	mov	al, win.runColour
	mov	ah, al
	mov	colours, ax
	mov	toNextColour, 0
	jmp	@@coloured
; a line with a colour of its own
@@checkMarks:
	mov	bx, ax
	les	si, colouredLines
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
	mov	ax, win.blockColumn
	mov	bx, win.blockLine
	mov	cx, win.endColumn
	mov	dx, win.endLine
	dec	ax
	dec	cx
	mov	si, win.topLine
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
	mov	ax, win.topLine
	add	ax, row
	call	EK_FIND_A_LINE
	call	EK_LOAD_SEGMENT
	jb	@@emptyRow
	cmp	bx, dx
	jae	@@emptyRow
	mov	cx, es:[bx].lineLength
	lea	si, [bx].lineText
	sub	dx, dx
	mov	di, win.leftColumn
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
	cmp	al, 9
	je	@@hiddenTab
	inc	dx
	loop	@@nextHidden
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
	mov	cx, win.tabSize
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
	push	ss
	pop	es
	mov	cx, win.columns
	lea	di, [bp-1eh]		; the row lies below the variables
	mov	bx, di
	sub	di, cx
	sub	di, cx
	jmp	@@fill
@@visible:
	inc	bx
	mov	toNextColour, bx
; the first character that can be seen. It may be a tab that began to the left, and AX is its rest
	mov	ax, dx
	sub	ax, di
	lea	di, [bp-1eh]
	mov	bx, win.columns
	sub	di, bx
	sub	di, bx
	cmp	ax, bx
	jbe	@@firstColumn
	mov	ax, bx
@@firstColumn:
	shl	bx, 1
	add	bx, di
	mov	ah, byte ptr colours
	push	ds
	push	ss
	push	es
	pop	ds
	pop	es
	inc	cx
	cmp	al, 0
	je	@@counted
	push	cx
	mov	cl, al
	mov	ch, 0
	mov	al, 20h
	rep stosw
	pop	cx
	jmp	@@counted
; from here DS:SI = the text, ES:DI = the row
@@nextChar:
	cmp	di, bx
	jae	@@endOfLine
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
@@tab:
	pop	es
	push	es
	push	cx
	push	ax
	mov	ax, dx
	sub	dx, dx
	mov	cx, es:[16h]
	push	ss
	pop	es
	cmp	cx, 1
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
	mov	al, 20h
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
	pop	ds
	mov	cx, bx
	sub	cx, di
	shr	cx, 1
; The rest of the row is blank. In another colour than that of the text it is written, else only as far as
; characters were there before
@@fill:
	mov	ax, colours
	cmp	al, win.textColour
	je	@@length
	mov	ah, al
	mov	al, 20h
	rep stosw
@@length:
	lea	ax, [di+1eh]		; DI - (BP - 1Eh - 2 * columns), in characters
	sub	ax, bp
	add	ax, win.columns
	add	ax, win.columns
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
	mov	ah, win.textColour
	mov	al, 20h
	rep stosw
@@write:
	lea	bx, [bp-1eh]
	sub	bx, win.columns
	sub	bx, win.columns
	sub	di, bx
	shr	di, 1
	cmp	di, win.columns
	jbe	@@allColumns
	mov	di, win.columns
@@allColumns:
	mov	ax, row
	inc	ax
	push	di
	push	es
	push	bx
	push	ss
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
	mov	ax, win.pageNumber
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
	mov	ax, foundFrom
	test	ax, ax
	js	@@whichRows
	or	win.redraw, DRAW_ALL
; BX = the first row to paint, CX = the row behind the last one
@@whichRows:
	sub	bx, bx
	mov	cx, win.rows
	mov	ax, win.topLine
	cmp	win.paintedTop, ax
	jne	@@all
	mov	ax, win.leftColumn
	test	ax, ax
	jg	@@haveLeft
	mov	ax, 1
	mov	win.leftColumn, ax
@@haveLeft:
	cmp	win.paintedLeft, ax
	jne	@@all
	mov	ax, win.redraw
	test	ax, 20h
	jne	@@all
	mov	bx, paintLine
	sub	bx, win.topLine
	je	@@someRows
	dec	bx
@@someRows:
	test	ax, 10h
	jne	@@join
	mov	bx, paintLine
	sub	bx, win.topLine
	test	ax, 8
	jne	@@join
	mov	cx, bx
	inc	cx
	test	ax, 4
	jne	@@join
	mov	ax, word ptr win.repaintFrom	; repaintFrom and repaintTo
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
	mov	ax, word ptr win.repaintFrom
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
	cmp	cx, win.rows
	jbe	@@all
	mov	cx, win.rows
@@all:
	mov	win.repaintFrom, bl
	mov	win.repaintTo, cl
	cmp	bl, cl
	jb	@@paint
	jmp	@@nothingLeft
@@paint:
	mov	ax, paintLine
	sub	ax, win.topLine
	cmp	al, bl
	jbe	@@down
	cmp	al, cl
	jae	@@up
	sub	cx, bx
	shr	cl, 1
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
	or	status, KEY_WAITS
	pop	ax			; leaves repaintFrom and repaintTo for the next time
	jmp	@@nothingLeft
@@noKey:
	pop	ax
	cmp	al, ah
	ja	@@up
@@down:
	mov	al, win.repaintFrom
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
	mov	al, win.repaintFrom
	sub	ah, ah
	call	PaintRow
	inc	win.repaintFrom
	mov	al, win.repaintFrom
	cmp	al, win.repaintTo
	jb	@@nextDown
	jmp	@@painted
@@up:
	mov	al, win.repaintTo
	sub	ah, ah
	push	ax
	sub	ax, ax
	push	ax
	push	ss
	pop	ds
	call	STARTLINEDRAWING
	call	EK_LOAD_EDIT
@@nextUp:
	dec	win.repaintTo
	js	@@painted
	mov	al, win.repaintTo
	mov	ah, 0
	call	PaintRow
	mov	al, win.repaintFrom
	cmp	al, win.repaintTo
	jbe	@@nextUp
@@painted:
	push	ss
	pop	ds
	call	STOPLINEDRAWING
	call	EK_LOAD_EDIT
@@nothingLeft:
	sub	ax, ax
	mov	word ptr win.repaintFrom, ax
; the cursor, or 0 when it is outside
@@cursor:
	mov	ax, win.column
	sub	ax, win.leftColumn
	js	@@noCursor
	inc	ax
	cmp	ax, win.columns
	ja	@@noCursor
	push	ax
	mov	ax, win.line
	sub	ax, win.topLine
	js	@@dropColumn
	inc	ax
	cmp	ax, win.rows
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
	mov	ax, win.topLine
	mov	win.paintedTop, ax
	mov	ax, win.leftColumn
	mov	win.paintedLeft, ax
@@leave:
	ret
PaintWindow	endp

; copies the record of the window back to the IDE, and paints the other windows with this text
EK_PAINT_ALL_WINDOWS	proc	far
	EDITPROC	1eh
	mov	ax, win.redraw
	test	ax, 3ch
	jne	@@paint
	jmp	@@leave
@@paint:
	mov	redrawAll, ax
	mov	otherWindow, 1
	mov	ax, win.line
	mov	paintLine, ax
	push	ss
	pop	ds
	assume	ds:DGROUP
	push	word ptr editorWindow+2
	call	HANDLEADDRESS
	mov	es, dx
	mov	di, word ptr editorWindow
	lds	bx, editData
	mov	ds, [bx]
	assume	ds:EDITDATA
	sub	si, si
	mov	cx, size EDWINDOW / 2
	cld
	rep movsw
	sub	si, si
@@next:
	test	status, KEY_WAITS
	jne	@@restore
	push	si
	push	ss
	pop	ds
	assume	ds:DGROUP
	mov	ax, word ptr editorWindow
	mov	thisWindow, ax
	push	word ptr editorWindow+2
	call	HANDLEADDRESS
	cmp	dx, SWAPPED_OUT
	ja	@@loaded
	jmp	EK_ERROR
@@loaded:
	mov	es, dx
	lds	si, editData
	mov	ds, [si]
	assume	ds:EDITDATA
	pop	si
@@search:
	cmp	si, thisWindow
	je	@@another
	mov	ax, es:[si].pageNumber
	inc	ax			; -1: the end of the array
	je	@@restore
	js	@@another		; not on the screen
	mov	ax, word ptr es:[si].edit
	cmp	ax, word ptr win.edit
	jne	@@another
	mov	ax, word ptr es:[si].edit+2
	cmp	ax, word ptr win.edit+2
	jne	@@another
	mov	ax, redrawAll
	mov	es:[si].redraw, ax
	jmp	@@found
@@another:
	add	si, size EDWINDOW	; the next record
	jmp	@@search
; back to the window with the cursor
@@restore:
	push	ss
	pop	ds
	assume	ds:DGROUP
	push	word ptr editorWindow+2
	call	HANDLEADDRESS
	mov	si, word ptr editorWindow
	les	bx, editData
	mov	ds, dx
	assume	ds:EDITDATA
	mov	es, es:[bx]
	sub	di, di
	mov	cx, size EDWINDOW / 2
	cld
	rep movsw
	jmp	@@leave
; its record comes into EDITDATA, with the redraw of the first one
@@found:
	mov	ax, es:[si].columns
	shl	ax, 1
	sub	sp, ax			; the row of PaintRow
	push	ax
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
	mov	stopForKey, 0
	call	PaintWindow
	push	ss
	pop	ds
	assume	ds:DGROUP
	push	word ptr editorWindow+2
	call	HANDLEADDRESS
	cmp	dx, SWAPPED_OUT
	ja	@@loadedAgain
	jmp	EK_ERROR
@@loadedAgain:
	lds	si, editData
	mov	ds, [si]
	assume	ds:EDITDATA
	and	win.redraw, not (DRAW_LINE or DRAW_BELOW or DRAW_FROM_ABOVE or DRAW_ALL)
	mov	es, dx
	pop	di
	sub	si, si
	mov	cx, size EDWINDOW / 2
	cld
	rep movsw
	mov	si, di
	pop	ax
	add	sp, ax
	jmp	@@next
@@leave:
	LEAVEPROC
EK_PAINT_ALL_WINDOWS	endp

; paints what redraw asks for, unless a key waits
EK_PAINT_IF_NO_KEY	proc	far
	EDITPROC	1eh
	and	status, low (not KEY_WAITS)
	mov	ax, win.columns
	shl	ax, 1
	sub	sp, ax
	push	ax
	mov	otherWindow, 0
	mov	stopForKey, 1
	call	PaintWindow
	pop	ax
	add	sp, ax
	call	EK_PAINT_ALL_WINDOWS
	call	EK_LOAD_EDIT
	and	win.redraw, not (DRAW_LINE or DRAW_BELOW or DRAW_FROM_ABOVE or DRAW_ALL)
	LEAVEPROC
EK_PAINT_IF_NO_KEY	endp

; command: paints what redraw asks for
MCMD_SMART_REFRESH_SCREEN	proc	far
	EDITPROC	1eh
	mov	ax, win.columns
	shl	ax, 1
	sub	sp, ax
	push	ax
	and	status, low (not KEY_WAITS)
	mov	stopForKey, 0
	mov	otherWindow, 0
	call	PaintWindow
	pop	ax
	add	sp, ax
	call	EK_PAINT_ALL_WINDOWS
	call	EK_LOAD_EDIT
	and	win.redraw, not (DRAW_LINE or DRAW_BELOW or DRAW_FROM_ABOVE or DRAW_ALL)
	LEAVEPROC
MCMD_SMART_REFRESH_SCREEN	endp

EDIT0_TEXT	ends
	end
