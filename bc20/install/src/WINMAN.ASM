; opts: /mx
; WINMAN.ASM: a window manager for the text screen. WINMAN.H tells what its functions do.
; Those take their arguments as Pascal does, the first one pushed first. The other functions, which only the window
; manager calls, have them the other way round, as C does. Both take them off the stack
	locals
	include	WINMAN.INC

	assume	cs:_TEXT

_TEXT	segment	byte public 'CODE'
	public	SAVEREGS, RESTOREREGS, FINDMEMORY, ENTER_, LEAVE_, GETCURSOR, GETSHAPE
	public	SHAPEVALUE, DRAWTITLE, READLINE, WRITELINE, COPYBUFFER, SKIPBYTE, VISIBLEPART
	public	DRAWBORDER, SETCHARACTER, REMOVEWINDOW, ACTIVATE, SWAPWINDOW, COPYWINDOW, SHOWWINDOW
	public	HIDEWINDOW, CLEARWINDOW, NEEDTEXT, CHECKBUFFER, NEEDBUFFER, EMPTYLIST, WRITESCREEN
	public	READSCREEN, COPYSCREEN, SKIPOTHER, READCURSOR, READSHAPE, PLACECURSOR, SHAPECURSOR
	public	TIMELINE, CHECKHERCULES, FIXSHAPE, VIDEOINFO, WTAKEERROR, WERROR, WSELECT
	public	WTITLE, WOPEN, WHIDE, WEND, WINIT, WPUTS, WPRINT
	public	WPUTFLAGS, NEXTLINE, PUTTEXT, WPUTAT
	extrn	SCROLL:near, GETVIDEOINFO:near

	db	'$*$*$*', 0, 0		; marks, for a program that looks for this code in memory
	db	5, 1
	db	'WINMAN', 0, 1
MEMORYSEG	dw	0		; the segment of the window memory

; for functions with BP as their frame: save the registers
SAVEREGS	proc	near
	push	cx
	push	dx
	push	si
	push	di
	push	ds
	push	es
	push	word ptr [bp-2]
	mov	[bp-2], bx
	ret
SAVEREGS	endp

; and get them back
RESTOREREGS	proc	near
	pop	cx
	mov	bx, [bp-2]
	mov	[bp-2], cx
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	dx
	pop	cx
	ret
RESTOREREGS	endp

; DS = the window memory, 0 before WINIT; ES = the caller's DS. AX = how far the code is from where it was
; linked, as the code works at any offset
FINDMEMORY	proc	near
	push	bx
	push	ds
	pop	es
	call	@@1
@@1:
	pop	bx
	sub	bx, offset @@1
	mov	ds, cs:[bx+MEMORYSEG]
	mov	ax, bx
	pop	bx
	ret
FINDMEMORY	endp

; at the start of each function for the caller: save the registers, make a frame, get the window memory. BX = the
; current window. Carry: there was no WINIT
ENTER_	proc	near
	pop	ax
	push	bp
	mov	bp, sp
	push	si
	push	di
	push	ds
	push	ax
	cld
	call	FINDMEMORY
	push	ax
	mov	ax, ds
	or	ax, ax
	jne	@@1
	stc
	jmp	short @@2
@@1:
	mov	byte ptr ds:[COPYMODE], CM_BOTH
	inc	byte ptr ds:[BUSY]
	mov	bx, ds:[CURRENT]
	clc
@@2:
	pop	ax
	ret
ENTER_	endp

; the end of those functions; keeps AX and the flags. HOOK is a function to call when the last one is done
LEAVE_	proc	near
	pushf
	push	ax
	mov	ax, ds
	or	ax, ax
	je	@@2
	dec	byte ptr ds:[BUSY]
	jne	@@2
	cmp	word ptr ds:[HOOK], 0
	jne	@@1
	cmp	word ptr ds:[HOOK+2], 0
	je	@@2
@@1:
	inc	byte ptr ds:[BUSY]
	push	bx
	push	cx
	push	dx
	push	bp
	push	si
	push	di
	push	ds
	push	es
	call	dword ptr ds:[HOOK]
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	pop	dx
	pop	cx
	pop	bx
	dec	byte ptr ds:[BUSY]
	mov	word ptr ds:[HOOK], 0
	mov	word ptr ds:[HOOK+2], 0
@@2:
	pop	ax
	popf
	pop	cx
	pop	ds
	pop	di
	pop	si
	pop	bp
	push	cx
	ret
LEAVE_	endp

; AX = the place of window BX's cursor
GETCURSOR	proc	near
	cmp	bx, ds:[ACTIVE]
	je	@@1
	mov	ax, [bx+W_CURSOR]
	jmp	short @@2
@@1:
	call	READCURSOR
	mov	[bx+W_CURSOR], ax
@@2:
	ret
GETCURSOR	endp

; AX = the shape of window BX's cursor
GETSHAPE	proc	near
	cmp	bx, ds:[ACTIVE]
	je	@@1
	mov	ax, [bx+W_SHAPE]
	jmp	short @@2
@@1:
	call	READSHAPE
	mov	[bx+W_SHAPE], ax
@@2:
	ret
GETSHAPE	endp

; AX = the BIOS's value for shape AL (CURSOR_... in WINMAN.H) on this display: the first and the last line of the
; cursor. They depend on the height of a character: 8 lines, or 14 on a monochrome display with 25 rows
SHAPEVALUE	proc	near
	push	cx
	mov	cl, al
	cmp	cl, 0
	jne	@@1
	call	GETSHAPE
	or	ax, 2000h		; off: this bit hides the shape it has
	jmp	short @@3
@@1:
	mov	ax, 7
	cmp	word ptr ds:[CRTPORT], MONOCRTC
	jne	@@2
	mov	al, 0dh
	cmp	byte ptr ds:[ROWS], 25
	je	@@2
	mov	al, 7
@@2:
	cmp	cl, 2
	je	@@3
	mov	ah, al
	dec	ah
	cmp	byte ptr ds:[ROWS], 25
	je	@@3
	test	word ptr ds:[DISPLAYKIND], D_EGA
	je	@@3
	test	word ptr ds:[DISPLAYKIND], D_VEGA
	jne	@@3
	mov	ax, 600h
@@3:
	pop	cx
	ret
SHAPEVALUE	endp

; DRAWTITLE(char far *title, int attribute): draw the top border of window BX with the title in its middle
TITLEBUF	=	2
LINEBUF	=	52h
TITLEP	=	0f4h
ATTRIBUTE	=	0f8h
DRAWTITLE	proc	near
	sub	sp, 0f0h
	push	bp
	mov	bp, sp
	call	SAVEREGS
	mov	dl, [bx+W_RIGHT]
	sub	dl, [bx+W_LEFT]
	inc	dl
	push	ss
	pop	es
	lea	di, [bp+LINEBUF]
	mov	al, [bx+W_LEFT]
	mov	ah, 0
	shl	ax, 1
	add	di, ax
	mov	al, [bx+W_BORDER]
	mul	byte ptr ds:[BORDERSIZE]
	push	ds
	lds	si, ds:[BORDERS]
	add	si, ax
	mov	al, [si+B_ACROSS]
	pop	ds
	mov	ah, [bx+W_BORDERATTR]
	mov	cl, dl
	mov	ch, 0
	rep stosw
	; copy the title, not more of it than there is room for
	push	ds
	lds	si, [bp+TITLEP]
	push	ss
	pop	es
	lea	di, [bp+TITLEBUF]
	push	es
	push	ds
	pop	es
	xchg	si, di
	push	di
	mov	al, 0
	mov	cx, 0ffffh
	repne scasb
	dec	di
	pop	cx
	mov	ax, di
	sub	ax, cx
	mov	di, cx
	xchg	si, di
	pop	es
	or	ax, ax
	je	@@3
	mov	cx, ax
	cmp	cx, SCREENWIDTH
	jb	@@1
	mov	cx, SCREENWIDTH
@@1:
	mov	ax, cx
	rep movsb
	cmp	al, SCREENWIDTH
	jbe	@@2
	mov	al, SCREENWIDTH
@@2:
	cmp	al, dl
	jbe	@@3
	mov	al, dl
@@3:
	pop	ds
	mov	[bx+W_TITLELEN], al
	mov	cx, ax
	jcxz	@@5
	; put it in the middle of the line
	neg	al
	add	al, dl
	shr	ax, 1
	add	al, [bx+W_LEFT]
	shl	ax, 1
	lea	di, [bp+LINEBUF]
	add	di, ax
	push	ds
	push	ss
	pop	ds
	lea	si, [bp+TITLEBUF]
	mov	al, [bp+ATTRIBUTE]
@@4:
	movsb
	stosb
	loop	@@4
	pop	ds
@@5:
	push	ss
	lea	ax, [bp+LINEBUF]
	push	ax
	push	word ptr [bx+W_RIGHT]
	push	word ptr [bx+W_LEFT]
	push	word ptr [bx+W_OUTTOP]
	call	WRITELINE
	call	RESTOREREGS
	pop	bp
	add	sp, 0f0h
	ret	6
DRAWTITLE	endp

; READLINE(int row, int left, int right, char far *line): get a part of a line of window BX; line is the buffer of
; a whole screen line
READLINE	proc	near
	mov	al, 1
	jmp	short COPYLINE
READLINE	endp

; WRITELINE(int row, int left, int right, char far *line): the other way round, write that part of the line
MODE	=	2
READING	=	4
VISIBLE	=	6
COUNT	=	8
ROW	=	0ch
LEFTCOL	=	0eh
RIGHTCOL	=	10h
LINEP	=	12h
WRITELINE	proc	near
	mov	al, 0
COPYLINE:
	sub	sp, 8
	push	bp
	mov	bp, sp
	call	SAVEREGS
	mov	[bp+READING], al
	mov	al, [bp+RIGHTCOL]
	sub	al, [bp+LEFTCOL]
	inc	al
	mov	[bp+COUNT], al
	cmp	byte ptr [bx+W_STATE], ST_HIDDEN
	jne	@@2
	mov	cl, [bp+COUNT]
	call	COPYBUFFER
	jmp	short @@6
@@2:
	mov	al, [bp+ROW]
	mov	dl, [bp+LEFTCOL]
	mov	cl, [bp+COUNT]
	call	VISIBLEPART
	mov	[bp+VISIBLE], dl
	or	al, al
	jne	@@4
	push	dx
	mov	al, [bp+LEFTCOL]
	mov	ah, 0
	shl	ax, 1
	les	di, [bp+LINEP]
	add	ax, di
	push	es
	push	ax
	push	word ptr [bp+LEFTCOL]
	push	word ptr [bp+ROW]
	cmp	byte ptr [bp+READING], 1
	je	@@3
	call	WRITESCREEN
	jmp	short @@5
@@3:
	call	READSCREEN
	jmp	short @@5
@@4:
	mov	cl, WINDOWSIZE
	mul	cl
	add	ax, SCREENWINDOW
	mov	bx, ax
	mov	cl, [bp+VISIBLE]
	call	COPYBUFFER
@@5:
	mov	al, [bp+VISIBLE]
	mov	cl, [bp+COUNT]
	sub	cl, al
	jle	@@6
	mov	[bp+COUNT], cl
	add	[bp+LEFTCOL], al
	jmp	@@2
@@6:
	call	RESTOREREGS
	pop	bp
	add	sp, 8
	ret	0ah
WRITELINE	endp

; copy CL characters between the line and window BX's own buffer (COPYLINE's arguments)
COPYBUFFER	proc	near
	mov	al, ds:[COPYMODE]
	mov	[bp+MODE], al
	mov	ch, 0
	mov	al, [bp+ROW]
	sub	al, [bx+W_OUTTOP]
	mov	dl, [bx+W_OUTRIGHT]
	sub	dl, [bx+W_OUTLEFT]
	inc	dl
	mul	dl
	mov	dl, [bp+LEFTCOL]
	sub	dl, [bx+W_OUTLEFT]
	mov	dh, 0
	add	ax, dx
	shl	ax, 1
	mov	si, [bx+W_BUFFER]
	add	si, ax
	mov	dl, [bp+LEFTCOL]
	shl	dx, 1
	les	di, [bp+LINEP]
	add	di, dx
	cmp	byte ptr [bp+READING], 1
	je	@@1
	xchg	si, di
	push	ds
	push	es
	pop	ds
	pop	es
@@1:
	test	byte ptr [bp+MODE], CM_CHAR
	je	@@2
	test	byte ptr [bp+MODE], CM_ATTR
	je	@@3
	rep movsw
	jmp	short @@4
@@2:
	call	SKIPBYTE
	movsb
	loop	@@2
	jmp	short @@4
@@3:
	movsb
	call	SKIPBYTE
	loop	@@3
@@4:
	cmp	byte ptr [bp+READING], 1
	je	@@5
	xchg	si, di
	push	ds
	push	es
	pop	ds
	pop	es
@@5:
	ret
COPYBUFFER	endp

; step over the byte in the window that is not copied
SKIPBYTE	proc	near
	cmp	byte ptr [bp+READING], 1
	je	@@1
	inc	di
	ret
@@1:
	inc	si
	ret
SKIPBYTE	endp

; DL = how many of the CL characters at AL (row), DL (column) are on the screen; AL = 0: all, on the screen.
; Windows cannot cover each other in this version
VISIBLEPART	proc	near
	mov	dl, cl
	mov	dh, 0
	mov	al, 0
	ret
VISIBLEPART	endp

; draw the border of window BX
LINEBUF	=	2
DRAWBORDER	proc	near
	sub	sp, 0a0h
	push	bp
	mov	bp, sp
	call	SAVEREGS
	mov	al, [bx+W_BORDER]
	cmp	al, 0
	jne	@@1
	jmp	near ptr @@3
@@1:
	mul	byte ptr ds:[BORDERSIZE]
	add	ax, ds:[BORDERS]
	mov	si, ax
	push	ds
	mov	ds, ds:[BORDERS+2]
	mov	al, [si+B_BOTTOMLEFT]
	mov	ah, [si+B_BOTTOMRIGHT]
	pop	ds
	push	ax
	mov	cl, [bx+W_OUTLEFT]
	call	SETCHARACTER
	pop	ax
	mov	al, ah
	mov	cl, [bx+W_OUTRIGHT]
	call	SETCHARACTER
	; the bottom line, with its corners
	lea	di, [bp+LINEBUF]
	mov	dl, [bx+W_LEFT]
	mov	dh, 0
	add	di, dx
	add	di, dx
	mov	cl, [bx+W_RIGHT]
	mov	ch, 0
	sub	cx, dx
	inc	cx
	push	ds
	mov	ds, ds:[BORDERS+2]
	mov	al, [si+B_ACROSS]
	pop	ds
	mov	ah, [bx+W_BORDERATTR]
	push	ss
	pop	es
	rep stosw
	lea	ax, [bp+LINEBUF]
	push	ss
	push	ax
	push	word ptr [bx+W_OUTRIGHT]
	push	word ptr [bx+W_OUTLEFT]
	push	word ptr [bx+W_OUTBOTTOM]
	call	WRITELINE
	; the top line, to the left and to the right of the title
	push	ds
	mov	ds, ds:[BORDERS+2]
	mov	al, [si+B_TOPLEFT]
	mov	ah, [si+B_TOPRIGHT]
	pop	ds
	push	ax
	mov	cl, [bx+W_OUTLEFT]
	call	SETCHARACTER
	pop	ax
	mov	al, ah
	mov	cl, [bx+W_OUTRIGHT]
	call	SETCHARACTER
	mov	al, [bx+W_RIGHT]
	mov	cl, [bx+W_LEFT]
	mov	ch, [bx+W_TITLELEN]
	sub	al, cl
	inc	al
	sub	al, ch
	shr	al, 1
	add	cl, al
	add	ch, cl
	dec	ch
	lea	ax, [bp+LINEBUF]
	push	ss
	push	ax
	dec	cl
	push	cx
	push	word ptr [bx+W_OUTLEFT]
	push	word ptr [bx+W_OUTTOP]
	call	WRITELINE
	lea	ax, [bp+LINEBUF]
	push	ss
	push	ax
	push	word ptr [bx+W_OUTRIGHT]
	inc	ch
	xchg	cl, ch
	push	cx
	push	word ptr [bx+W_OUTTOP]
	call	WRITELINE
	; the sides
	mov	dl, [bx+W_TOP]
	push	ds
	mov	ds, ds:[BORDERS+2]
	mov	dh, [si+B_DOWN]
	pop	ds
@@2:
	cmp	dl, [bx+W_BOTTOM]
	ja	@@3
	mov	al, dh
	mov	cl, [bx+W_OUTLEFT]
	call	SETCHARACTER
	mov	cl, [bx+W_OUTRIGHT]
	call	SETCHARACTER
	lea	ax, [bp+LINEBUF]
	push	ss
	push	ax
	mov	al, [bx+W_OUTLEFT]
	push	ax
	push	ax
	push	dx
	call	WRITELINE
	lea	ax, [bp+LINEBUF]
	push	ss
	push	ax
	mov	al, [bx+W_OUTRIGHT]
	push	ax
	push	ax
	push	dx
	call	WRITELINE
	inc	dl
	jmp	@@2
@@3:
	call	RESTOREREGS
	pop	bp
	add	sp, 0a0h
	ret
DRAWBORDER	endp

; character AL in the border's attribute at column CL of the line
LINEBUF	=	2
SETCHARACTER	proc	near
	lea	di, [bp+LINEBUF]
	mov	ch, 0
	shl	cx, 1
	add	di, cx
	mov	ah, [bx+W_BORDERATTR]
	mov	ss:[di], ax
	ret
SETCHARACTER	endp

; take window BX from the list
REMOVEWINDOW	proc	near
	push	bp
	mov	bp, sp
	call	SAVEREGS
	mov	si, SCREENWINDOW
	cmp	[bx+W_ABOVE], si
	jne	@@1
	mov	ax, [bx+W_BELOW]
	mov	ds:[BOTTOMWINDOW], ax
	mov	[si+W_BELOW], ax
	jmp	short @@2
@@1:
	mov	di, [bx+W_ABOVE]
	mov	ax, [bx+W_BELOW]
	mov	[di+W_BELOW], ax
@@2:
	cmp	word ptr [bx+W_BELOW], SCREENWINDOW
	jne	@@3
	mov	ax, [bx+W_ABOVE]
	mov	ds:[TOPWINDOW], ax
	mov	[si+W_ABOVE], ax
	jmp	short @@4
@@3:
	mov	di, [bx+W_BELOW]
	mov	ax, [bx+W_ABOVE]
	mov	[di+W_ABOVE], ax
@@4:
	mov	byte ptr [bx+W_STATE], ST_FREE
	call	RESTOREREGS
	pop	bp
	ret
REMOVEWINDOW	endp

; the highest window that is on the screen gets the cursor
ACTIVATE	proc	near
	push	si
	mov	bx, ds:[ACTIVE]
	mov	si, ds:[TOPWINDOW]
@@1:
	cmp	si, SCREENWINDOW
	je	@@2
	cmp	byte ptr [si+W_STATE], ST_SHOWN
	je	@@2
	mov	si, [si+W_ABOVE]
	jmp	@@1
@@2:
	cmp	bx, si
	je	@@3
	call	GETCURSOR
	call	READSHAPE
	mov	[bx+W_SHAPE], ax
	mov	bx, si
	mov	ds:[ACTIVE], bx
	mov	ax, [bx+W_CURSOR]
	call	PLACECURSOR
	mov	ax, [bx+W_SHAPE]
	call	SHAPECURSOR
@@3:
	pop	si
	ret
ACTIVATE	endp

; exchange the window BX and what is on the screen in its place
ROW	=	2
LINEBUF	=	4
SWAPWINDOW	proc	near
	sub	sp, 0a2h
	push	bp
	mov	bp, sp
	call	SAVEREGS
	mov	cl, [bx+W_OUTRIGHT]
	mov	ch, 0
	mov	dl, [bx+W_OUTLEFT]
	mov	dh, 0
	sub	cx, dx
	inc	cx
	mov	si, [bx+W_BUFFER]
	mov	al, [bx+W_OUTTOP]
	mov	[bp+ROW], al
@@1:
	mov	al, [bp+ROW]
	cmp	al, [bx+W_OUTBOTTOM]
	ja	@@2
	lea	ax, [bp+LINEBUF]
	push	ss
	push	ax
	push	word ptr [bx+W_OUTRIGHT]
	push	dx
	push	word ptr [bp+ROW]
	call	READLINE
	mov	ax, si
	sub	ax, dx
	sub	ax, dx
	push	ds
	push	ax
	push	word ptr [bx+W_OUTRIGHT]
	push	dx
	push	word ptr [bp+ROW]
	call	WRITELINE
	lea	di, [bp+LINEBUF]
	add	di, dx
	add	di, dx
	xchg	si, di
	push	ds
	push	ss
	pop	ds
	pop	es
	push	cx
	push	di
	rep movsw
	pop	si
	pop	cx
	push	es
	pop	ds
	add	si, cx
	add	si, cx
	inc	byte ptr [bp+ROW]
	jmp	@@1
@@2:
	call	RESTOREREGS
	pop	bp
	add	sp, 0a2h
	ret
SWAPWINDOW	endp

; COPYWINDOW(char hide): hide is not 0: put the buffer of window BX on the screen; 0: put the screen in the buffer
HIDE	=	4
COPYWINDOW	proc	near
	push	bp
	mov	bp, sp
	call	SAVEREGS
	mov	dl, [bx+W_OUTRIGHT]
	mov	dh, 0
	mov	cl, [bx+W_OUTLEFT]
	mov	ch, 0
	sub	dx, cx
	inc	dx
	mov	al, [bx+W_OUTTOP]
	mul	byte ptr ds:[COLUMNS]
	add	ax, cx
	shl	ax, 1
	mov	di, ax
	mov	es, ds:[SCREENSEG]
	mov	cl, [bx+W_OUTBOTTOM]
	sub	cl, [bx+W_OUTTOP]
	inc	cl
	mov	ch, 0
	mov	al, ds:[COLUMNS]
	mov	ah, 0
	shl	ax, 1
	mov	si, [bx+W_BUFFER]
	cmp	byte ptr [bp+HIDE], 0
	je	@@2
@@1:
	mov	byte ptr [bx+W_STATE], ST_HIDDEN
	or	si, si
	je	@@4
	push	bp
	mov	bp, ds:[COPYMODE]
	or	bp, CM_FROMTEXT
	push	ax
	push	cx
	mov	cx, dx
	cmp	byte ptr ds:[SNOW], 0
	push	di
	call	COPYSCREEN
	pop	di
	pop	cx
	pop	ax
	pop	bp
	add	di, ax
	loop	@@1
	jmp	short @@4
@@2:
	mov	byte ptr [bx+W_STATE], ST_SHOWN
	or	si, si
	je	@@4
	push	es
	push	ds
	pop	es
	pop	ds
	xchg	si, di
@@3:
	push	bp
	mov	bp, es:[COPYMODE]
	or	bp, CM_TOTEXT
	push	ax
	push	cx
	mov	cx, dx
	cmp	byte ptr es:[SNOW], 0
	push	si
	call	COPYSCREEN
	pop	si
	pop	cx
	pop	ax
	pop	bp
	add	si, ax
	loop	@@3
	push	es
	pop	ds
@@4:
	call	ACTIVATE
	call	RESTOREREGS
	pop	bp
	ret	2
COPYWINDOW	endp

; show window BX; its buffer keeps what was there
SHOWWINDOW	proc	near
	cmp	byte ptr [bx+W_STATE], ST_SHOWN
	je	@@1
	mov	byte ptr [bx+W_STATE], ST_SHOWN
	call	SWAPWINDOW
	call	ACTIVATE
@@1:
	ret
SHOWWINDOW	endp

; take it from the screen again
HIDEWINDOW	proc	near
	cmp	byte ptr [bx+W_STATE], ST_HIDDEN
	je	@@1
	call	SWAPWINDOW
	mov	byte ptr [bx+W_STATE], ST_HIDDEN
	call	ACTIVATE
@@1:
	ret
HIDEWINDOW	endp

; clear window BX
LINEBUF	=	2
CLEARWINDOW	proc	near
	sub	sp, 0a0h
	push	bp
	mov	bp, sp
	call	SAVEREGS
	mov	al, ' '
	mov	ah, [bx+W_ATTR]
	mov	cx, SCREENWIDTH
	push	ss
	pop	es
	lea	di, [bp+LINEBUF]
	push	di
	rep stosw
	pop	di
	mov	cl, [bx+W_BOTTOM]
	mov	dl, [bx+W_TOP]
	sub	cl, dl
	inc	cl
	mov	ch, 0
@@1:
	push	ss
	push	di
	push	word ptr [bx+W_RIGHT]
	push	word ptr [bx+W_LEFT]
	push	dx
	call	WRITELINE
	inc	dl
	loop	@@1
	mov	ax, [bx+W_LEFT]
	mov	[bx+W_CURSOR], ax
	cmp	bx, ds:[ACTIVE]
	jne	@@2
	call	PLACECURSOR
@@2:
	call	RESTOREREGS
	pop	bp
	add	sp, 0a0h
	ret
CLEARWINDOW	endp

; carry: window BX is hidden and has no buffer, so that nothing can be written in it
NEEDTEXT	proc	near
	jb	@@1
	cmp	byte ptr [bx+W_STATE], ST_HIDDEN
	jne	@@1
	cmp	word ptr [bx+W_BUFFER], 0
	jne	@@1
	mov	word ptr ds:[LASTERROR], E_NOBUFFER
	stc
@@1:
	ret
NEEDTEXT	endp

; the same as NEEDBUFFER; keeps a carry. Not used
CHECKBUFFER	proc	near
	jb	BUFFERCHECKED
CHECKBUFFER	endp

; carry: window BX has no buffer
NEEDBUFFER	proc	near
	cmp	word ptr [bx+W_BUFFER], 0
	jne	BUFFERCHECKED
	mov	word ptr ds:[LASTERROR], E_NOBUFFER
	stc
BUFFERCHECKED:
	ret
NEEDBUFFER	endp

; window BX is the only one
EMPTYLIST	proc	near
	mov	ds:[ACTIVE], bx
	mov	ds:[TOPWINDOW], bx
	mov	ds:[BOTTOMWINDOW], bx
	mov	ds:[CURRENT], bx
	mov	[bx+W_BELOW], bx
	mov	[bx+W_ABOVE], bx
	ret
EMPTYLIST	endp

; WRITESCREEN(char row, char column, void far *from, unsigned characters)
MODE	=	2
ROW	=	6
COLUMN	=	8
BUFFERP	=	0ah
CHARACTERS	=	0eh
WRITESCREEN	proc	near
	dec	sp
	dec	sp
	push	bp
	mov	bp, sp
	push	cx
	push	si
	push	di
	push	ds
	push	es
	mov	cx, [bp+CHARACTERS]
	jcxz	@@1
	mov	al, ds:[COPYMODE]
	or	al, CM_FROMTEXT
	mov	[bp+MODE], ax
	mov	es, ds:[SCREENSEG]
	mov	al, [bp+ROW]
	mul	byte ptr ds:[COLUMNS]
	add	al, [bp+COLUMN]
	adc	ah, 0
	shl	ax, 1
	mov	di, ax
	cmp	byte ptr ds:[SNOW], 0
	lds	si, [bp+BUFFERP]
	mov	bp, [bp+MODE]
	call	COPYSCREEN
@@1:
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	cx
	pop	bp
	inc	sp
	inc	sp
	ret	0ah
WRITESCREEN	endp

; READSCREEN(char row, char column, void far *to, unsigned characters)
MODE	=	2
ROW	=	6
COLUMN	=	8
BUFFERP	=	0ah
CHARACTERS	=	0eh
READSCREEN	proc	near
	dec	sp
	dec	sp
	push	bp
	mov	bp, sp
	push	cx
	push	si
	push	di
	push	ds
	push	es
	mov	cx, [bp+CHARACTERS]
	jcxz	@@1
	mov	al, ds:[COPYMODE]
	or	al, CM_TOTEXT
	mov	[bp+MODE], ax
	les	di, [bp+BUFFERP]
	mov	al, [bp+ROW]
	mul	byte ptr ds:[COLUMNS]
	add	al, [bp+COLUMN]
	adc	ah, 0
	shl	ax, 1
	mov	si, ax
	cmp	byte ptr ds:[SNOW], 0
	mov	ds, ds:[SCREENSEG]
	mov	bp, [bp+MODE]
	call	COPYSCREEN
@@1:
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	cx
	pop	bp
	inc	sp
	inc	sp
	ret	0ah
READSCREEN	endp

; copy CX characters from ds:si to es:di. BP is COPYMODE's bits. Zero flag off: wait for the retrace of a CGA,
; which shows snow otherwise
COPYSCREEN	proc	near
	push	dx
	jne	@@1
	test	bp, CM_CHAR
	je	COPYATTRS
	test	bp, CM_ATTR
	je	COPYCHARS
	rep movsw
	jmp	short COPIED
@@1:
	mov	dx, COLOURCRTC+6	; the CGA's status: bit 0 is the retrace
	test	bp, CM_CHAR
	je	WAITATTRS
	test	bp, CM_ATTR
	je	WAITCHARS
@@2:
	cli
@@3:
	in	al, dx
	ror	al, 1
	jb	@@3
@@4:
	in	al, dx
	ror	al, 1
	jae	@@4
	movsw
	sti
	loop	@@2
	jmp	short COPIED
COPYSCREEN	endp

; step over the byte of the text that is not copied
SKIPOTHER	proc	near
	test	bp, CM_TOTEXT
	je	@@1
	inc	si
@@1:
	test	bp, CM_FROMTEXT
	je	@@2
	inc	di
@@2:
	ret
COPYATTRS:
	call	SKIPOTHER
COPYCHARS:
	movsb
	call	SKIPOTHER
	loop	COPYCHARS
	jmp	short COPIED
WAITATTRS:
	call	SKIPOTHER
WAITCHARS:
	cli
@@7:
	in	al, dx
	ror	al, 1
	jb	@@7
@@8:
	in	al, dx
	ror	al, 1
	jae	@@8
	movsb
	sti
	call	SKIPOTHER
	loop	WAITCHARS
COPIED:
	pop	dx
	ret
SKIPOTHER	endp

; AX = the cursor's place on the screen
READCURSOR	proc	near
	push	bx
	push	cx
	push	dx
	mov	ah, 3
	mov	bh, 0
	int	10h
	mov	ax, dx
	pop	dx
	pop	cx
	pop	bx
	ret
READCURSOR	endp

; AX = its shape
READSHAPE	proc	near
	push	bx
	push	cx
	push	dx
	mov	ah, 3
	mov	bh, 0
	int	10h
	mov	ax, cx
	mov	dx, ds:[DISPLAYKIND]
	call	FIXSHAPE
	pop	dx
	pop	cx
	pop	bx
	ret
READSHAPE	endp

; put the cursor at AX
PLACECURSOR	proc	near
	push	bx
	push	dx
	mov	dx, ax
	mov	ah, 2
	mov	bh, 0
	int	10h
	pop	dx
	pop	bx
	ret
PLACECURSOR	endp

; give it the shape AX
SHAPECURSOR	proc	near
	push	cx
	mov	cx, ax
	mov	ah, 1
	int	10h
	pop	cx
	ret
SHAPECURSOR	endp

; CX = how often to look at a monochrome display's status for the vertical retrace. BP = the length of one, CX = 0:
; there was none
TIMELINE	proc	near
	push	bx
	mov	dx, 3bah
	mov	bx, cx
@@1:
	in	al, dx
	test	al, 80h
	loopne	@@1
	jne	@@4
	mov	cx, bx
	xor	bp, bp
	cli
@@2:
	in	al, dx
	inc	bp
	test	al, 80h
	loope	@@2
	je	@@4
	mov	cx, bx
@@3:
	in	al, dx
	inc	bp
	test	al, 80h
	loopne	@@3
@@4:
	sti
	pop	bx
	ret
TIMELINE	endp

; AL = the mode, AH = the display behind mode 7. Not used
CHECKHERCULES	proc	near
	push	bp
	mov	bp, sp
	call	SAVEREGS
	push	bp
	mov	ah, 0
	mov	di, ax
	cmp	al, 7
	jne	@@9
	xor	al, al
	mov	dx, 3b9h
	out	dx, al
	jmp	short @@1
@@1:
	mov	dl, 0bah
	in	al, dx
	test	al, 2
	je	@@10
	mov	dl, 0bbh
	out	dx, al
	jmp	short @@2
@@2:
	mov	dl, 0bah
	in	al, dx
	test	al, 2
	jne	@@10
	mov	cx, 5000h
	cli
@@3:
	in	al, dx
	test	al, 80h
	loope	@@3
	je	@@9
@@4:
	in	al, dx
	test	al, 80h
	loopne	@@4
	sti
	jne	@@9
	xor	al, al
	mov	dl, 0bbh
	cli
	out	dx, al
	jmp	short @@5
@@5:
	mov	dl, 0b9h
	out	dx, al
	jmp	short @@6
@@6:
	mov	al, 10h
	mov	dl, 0b4h
	out	dx, al
	jmp	short @@7
@@7:
	inc	dx
	in	al, dx
	sti
	mov	ah, 7
	cmp	al, 0ch
	mov	al, 0ffh
	jb	@@8
	mov	ah, 8
@@8:
	xchg	al, ah
	mov	di, ax
@@9:
	sti
	mov	ax, di
	pop	bp
	call	RESTOREREGS
	pop	bp
	ret
@@10:
	mov	cx, 3000h
	call	TIMELINE
	jcxz	@@11
	mov	dx, 3b4h
	mov	al, 4
	out	dx, al
	inc	dx
	xor	si, si
	mov	es, si
	les	si, es:[74h]
	mov	al, es:[si+34h]
	out	dx, al
	mov	cx, bp
	add	cx, bp
	call	TIMELINE
	mov	ax, 8ffh
	jcxz	@@8
	mov	ah, 7
	jmp	@@8
@@11:
	mov	ax, 700h
	jmp	@@8
CHECKHERCULES	endp

; put right the cursor shape AX as the BIOS has it for display DX: some BIOSes keep 607h, a CGA's shape, for an MDA too,
; and 67h for a CGA
FIXSHAPE	proc	near
	test	dx, D_MDA
	je	@@1
	cmp	ax, 607h
	jne	@@2
	mov	ax, 0b0ch
	jmp	short @@2
@@1:
	test	dx, D_CGA
	je	@@2
	cmp	ax, 67h
	jne	@@2
	mov	ax, 607h
@@2:
	ret
FIXSHAPE	endp

; void VIDEOINFO(struct videoinfo *info): what display the computer has
INFO	=	4
VIDEOINFO	proc	near
	call	ENTER_
	mov	ax, [bp+INFO]
	push	es
	push	ax
	call	GETVIDEOINFO
	call	LEAVE_
	ret	2
VIDEOINFO	endp

; int WTAKEERROR(void): the last error, and forget it
WTAKEERROR	proc	near
	call	ENTER_
	jae	@@1
	mov	ax, ds
	or	ax, ax
	jne	@@1
	mov	ax, 1
	jmp	short @@2
@@1:
	mov	ax, ds:[LASTERROR]
	mov	word ptr ds:[LASTERROR], 0
@@2:
	call	LEAVE_
	ret
WTAKEERROR	endp

; int WERROR(void): the last error
WERROR	proc	near
	call	ENTER_
	jae	@@1
	mov	ax, ds
	or	ax, ax
	jne	@@1
	mov	ax, 1
	jmp	short @@2
@@1:
	mov	ax, ds:[LASTERROR]
@@2:
	call	LEAVE_
	ret
WERROR	endp

; void WSELECT(unsigned window): make a window the current one; 0 is the screen
WINDOW	=	4
WSELECT	proc	near
	call	ENTER_
	jb	@@5
	mov	ax, [bp+WINDOW]
	or	ax, ax
	jne	@@1
	mov	ax, SCREENWINDOW
@@1:
	mov	bx, ax
	cmp	ax, SCREENWINDOW
	jb	@@2
	cmp	ax, ds:[WINDOWSEND]
	jae	@@2
	sub	ax, SCREENWINDOW
	mov	cx, WINDOWSIZE
	xor	dx, dx
	div	cx
	or	dx, dx
	je	@@3
@@2:
	mov	word ptr ds:[LASTERROR], E_NOTAWINDOW
	jmp	short @@5
@@3:
	cmp	byte ptr [bx+W_STATE], ST_FREE
	jne	@@4
	mov	word ptr ds:[LASTERROR], E_CLOSED
	jmp	short @@5
@@4:
	mov	ax, ds:[CURRENT]
	mov	ds:[CURRENT], bx
@@5:
	call	LEAVE_
	ret	2
WSELECT	endp

; void WTITLE(char *title, int attribute): attribute 0ffh: the border's
ATTRIBUTE	=	4
TITLETEXT	=	6
WTITLE	proc	near
	call	ENTER_
	call	NEEDTEXT
	jb	@@3
	cmp	byte ptr [bx+W_BORDER], 0
	jne	@@1
	mov	word ptr ds:[LASTERROR], E_NOBORDER
	jmp	short @@3
@@1:
	mov	al, [bp+ATTRIBUTE]
	cmp	al, 0ffh
	jne	@@2
	mov	al, [bx+W_BORDERATTR]
@@2:
	push	ax
	mov	di, [bp+TITLETEXT]
	push	es
	push	di
	call	DRAWTITLE
@@3:
	call	LEAVE_
	ret	4
WTITLE	endp

; unsigned WOPEN(int left, int top, int right, int bottom, int border, int borderattr, int attribute, int shape,
; 	int save): a new window, hidden. save: with a buffer. 0ffffh is an error
SAVE	=	4
SHAPE	=	6
ATTRIBUTE	=	8
BORDERATTR	=	0ah
BORDER	=	0ch
BOTTOM	=	0eh
RIGHT	=	10h
TOP	=	12h
LEFT	=	14h
WOPEN	proc	near
	call	ENTER_
	jae	@@1
	mov	bx, NOWINDOW
	jmp	near ptr @@13
@@1:
	mov	cl, [bp+LEFT]
	dec	cl
	mov	ch, [bp+TOP]
	dec	ch
	mov	dl, [bp+RIGHT]
	dec	dl
	mov	dh, [bp+BOTTOM]
	dec	dh
	mov	ax, ds:[COLUMNS]
	cmp	cl, al
	jae	@@2
	cmp	ch, ah
	jae	@@2
	cmp	dl, cl
	jb	@@2
	cmp	dl, al
	jae	@@2
	cmp	dh, ch
	jb	@@2
	cmp	dh, ah
	jae	@@2
	cmp	byte ptr [bp+BORDER], 0
	je	@@3
	cmp	cl, dl
	je	@@2
	cmp	ch, dh
	jne	@@3
@@2:
	mov	word ptr ds:[LASTERROR], E_PLACE
	mov	bx, NOWINDOW
	jmp	near ptr @@13
@@3:
	; find a free window
	push	cx
	mov	cl, ds:[WINDOWCOUNT]
	mov	ch, 0
	mov	bx, SCREENWINDOW
@@4:
	add	bx, WINDOWSIZE
	cmp	byte ptr [bx+W_STATE], ST_FREE
	je	@@5
	loop	@@4
	pop	cx
	mov	word ptr ds:[LASTERROR], E_WINDOWS
	mov	bx, NOWINDOW
	jmp	near ptr @@13
@@5:
	cmp	byte ptr [bp+SAVE], 0
	je	@@6
	pop	cx
	push	cx
	mov	al, dl
	sub	al, cl
	inc	al
	mov	ah, dh
	sub	ah, ch
	inc	ah
	mul	ah
	shl	ax, 1
	; its buffer takes two bytes for each character
	mov	cx, ds:[MEMSIZE]
	sub	cx, ds:[MEMUSED]
	cmp	cx, ax
	jae	@@6
	pop	cx
	mov	word ptr ds:[LASTERROR], E_MEMORY
	mov	bx, NOWINDOW
	jmp	near ptr @@13
@@6:
	xor	cx, cx
	cmp	byte ptr [bp+SAVE], 0
	je	@@7
	mov	cx, ds:[MEMUSED]
	add	ds:[MEMUSED], ax
@@7:
	mov	[bx+W_BUFFER], cx
	xor	ax, ax
	mov	[bx+W_FLAGS], ax
	mov	al, [bp+BORDER]
	mov	[bx+W_BORDER], al
	mov	al, [bp+BORDERATTR]
	mov	[bx+W_BORDERATTR], al
	mov	al, [bp+ATTRIBUTE]
	mov	[bx+W_ATTR], al
	pop	cx
	mov	[bx+W_OUTLEFT], cx
	mov	[bx+W_OUTRIGHT], dx
	cmp	byte ptr [bx+W_BORDER], 0
	je	@@8
	inc	cl
	inc	ch
	dec	dl
	dec	dh
@@8:
	mov	[bx+W_LEFT], cx
	mov	[bx+W_RIGHT], dx
	; it becomes the top of the list
	mov	di, ds:[TOPWINDOW]
	mov	[bx+W_ABOVE], di
	mov	word ptr [bx+W_BELOW], SCREENWINDOW
	cmp	word ptr ds:[BOTTOMWINDOW], SCREENWINDOW
	jne	@@9
	mov	ds:[BOTTOMWINDOW], bx
	mov	ds:[SCREENWINDOW+W_BELOW], bx
@@9:
	cmp	di, SCREENWINDOW
	je	@@10
	mov	[di+W_BELOW], bx
@@10:
	mov	ds:[CURRENT], bx
	mov	ds:[TOPWINDOW], bx
	mov	ds:[SCREENWINDOW+W_ABOVE], bx
	mov	byte ptr [bx+W_STATE], ST_HIDDEN
	mov	byte ptr [bx+W_TITLELEN], 0
	cmp	byte ptr [bp+SAVE], 0
	je	@@12
	cmp	byte ptr [bx+W_BORDER], 0
	je	@@11
	cmp	byte ptr [bx+W_BORDERATTR], KEEPATTR
	je	@@11
	call	DRAWBORDER
@@11:
	cmp	byte ptr [bx+W_ATTR], KEEPATTR
	je	@@12
	call	CLEARWINDOW
@@12:
	mov	ax, [bx+W_LEFT]
	mov	[bx+W_CURSOR], ax
	call	READSHAPE
	mov	[bx+W_SHAPE], ax
	mov	al, [bp+SHAPE]
	call	SHAPEVALUE
	mov	[bx+W_SHAPE], ax
@@13:
	mov	ax, bx
	call	LEAVE_
	ret	12h
WOPEN	endp

; void WHIDE(int keep): hide the current window. keep not 0: its buffer keeps what the window shows; 0: that is lost
KEEP	=	4
WHIDE	proc	near
	call	ENTER_
	jb	@@3
	cmp	bx, SCREENWINDOW
	jne	@@1
	mov	word ptr ds:[LASTERROR], E_NOTAWINDOW
	jmp	short @@3
@@1:
	cmp	byte ptr [bx+W_STATE], ST_SHOWN
	jne	@@3
	cmp	byte ptr [bp+KEEP], 0
	jne	@@2
	mov	al, 1
	push	ax
	call	COPYWINDOW
	jmp	short @@3
@@2:
	call	NEEDBUFFER
	jb	@@3
	call	HIDEWINDOW
@@3:
	call	LEAVE_
	ret	2
WHIDE	endp

; void WEND(int unload): close all windows; unload: WINIT must come again
UNLOAD	=	4
WEND	proc	near
	call	ENTER_
	jb	@@4
	mov	bx, ds:[TOPWINDOW]
@@1:
	cmp	bx, SCREENWINDOW
	je	@@3
	cmp	byte ptr [bx+W_STATE], ST_SHOWN
	jne	@@2
	push	bx
	mov	ds:[CURRENT], bx
	push	word ptr ds:[KEEPSCREEN]
	call	WHIDE
	pop	bx
@@2:
	mov	byte ptr [bx+W_STATE], ST_FREE
	mov	bx, [bx+W_ABOVE]
	jmp	@@1
@@3:
	call	EMPTYLIST
	mov	ax, ds:[WINDOWSEND]
	mov	ds:[MEMUSED], ax
	cmp	byte ptr [bp+UNLOAD], 0
	je	@@4
	mov	bx, ds:[CODEBASE]
	mov	word ptr cs:[bx+MEMORYSEG], 0
@@4:
	mov	ax, ds:[LASTERROR]
	mov	word ptr ds:[LASTERROR], 0
	call	LEAVE_
	ret	2
WEND	endp

; int WINIT(void *memory, unsigned size, int windows, void *borders, int border_size): size is that of the memory
; for the windows, borders the characters of each kind of border
INFO	=	2
ARGBASE	=	0a1h		; the bytes that the function reserves first
BORDER_SIZE	=	ARGBASE+4
BORDERSP	=	ARGBASE+6
WINDOWS	=	ARGBASE+8
MEMORYSIZE	=	ARGBASE+0ah
MEMORY	=	ARGBASE+0ch
WINIT	proc	near
	sub	sp, 0a1h
	call	ENTER_
	jb	@@1
	jmp	near ptr @@6
@@1:
	; the window memory begins at a whole paragraph
	push	ax
	mov	di, [bp+MEMORY]
	add	di, 0fh
	mov	cl, 4
	shr	di, cl
	mov	ax, es
	add	ax, di
	pop	bx
	mov	cs:[bx+MEMORYSEG], ax
	mov	ds, ax
	mov	word ptr ds:[LASTERROR], 0
	mov	ds:[CODEBASE], bx
	mov	word ptr ds:[MEMUSED], 0
	mov	di, [bp+BORDERSP]
	mov	ds:[BORDERS], di
	mov	ds:[BORDERS+2], es
	mov	al, [bp+BORDER_SIZE]
	mov	ds:[BORDERSIZE], al
	mov	ds:[OWNERSEG], es
	mov	ax, [bp+MEMORYSIZE]
	mov	di, [bp+MEMORY]
	and	di, 0fh
	je	@@2
	sub	ax, 10h
	add	ax, di
@@2:
	cmp	ax, SCREENWINDOW+1
	jae	@@3
	mov	word ptr ds:[LASTERROR], E_MEMORY
	jmp	near ptr @@6
@@3:
	mov	ds:[MEMSIZE], ax
	mov	al, [bp+WINDOWS]
	mov	ds:[WINDOWCOUNT], al
	push	ss
	lea	ax, [bp+INFO]
	push	ax
	call	GETVIDEOINFO
	mov	ax, [bp+INFO]
	mov	ds:[DISPLAYKIND], ax
	mov	ax, [bp+INFO+V_BIOSDATA+BIOS_CRTPORT]
	mov	ds:[CRTPORT], ax
	mov	al, [bp+INFO+V_SNOW]
	mov	ah, al
	mov	ds:[SNOW], ax
	mov	al, [bp+INFO+V_BIOSDATA+BIOS_COLUMNS]
	mov	ah, [bp+INFO+V_ROWS]
	mov	ds:[COLUMNS], ax
	mov	ax, [bp+INFO+V_SEGMENT]
	mov	ds:[SCREENSEG], ax
	mov	ax, WINDOWSIZE
	mov	cl, [bp+WINDOWS]
	inc	cl
	mov	ch, 0
	mul	cx
	add	ax, SCREENWINDOW+1
	dec	ax
	mov	ds:[WINDOWSEND], ax
	mov	ds:[MEMUSED], ax
	cmp	ax, ds:[MEMSIZE]
	jb	@@4
	mov	word ptr ds:[LASTERROR], E_MEMORY
	jmp	short @@6
	nop
@@4:
	mov	bx, SCREENWINDOW
	call	EMPTYLIST
	xor	ax, ax
	mov	ds:[HOOK], ax
	mov	ds:[HOOK+2], ax
	inc	al
	mov	ds:[BUSY], al
	; the first window is the whole screen
	xor	ax, ax
	mov	[bx+W_BUFFER], ax
	mov	[bx+W_FLAGS], ax
	mov	[bx+W_LEFT], ax
	mov	[bx+W_OUTLEFT], ax
	mov	ax, ds:[COLUMNS]
	dec	al
	dec	ah
	mov	[bx+W_RIGHT], ax
	mov	[bx+W_OUTRIGHT], ax
	mov	byte ptr [bx+W_BORDER], 0
	mov	byte ptr [bx+W_ATTR], 7
	mov	ax, [bp+INFO+V_BIOSDATA+BIOS_CURSORPOS]
	mov	[bx+W_CURSOR], ax
	mov	ax, [bp+INFO+V_CURSOR]
	mov	[bx+W_SHAPE], ax
	mov	byte ptr [bx+W_STATE], ST_SHOWN
	mov	al, 0
	mov	ds:[UNUSED], al
	mov	ds:[KEEPSCREEN], al
	mov	al, 0
	mov	cl, [bp+WINDOWS]
	mov	ch, 0
@@5:
	add	bx, WINDOWSIZE
	mov	[bx+W_STATE], al
	loop	@@5
	; return where the window memory begins, as an offset in the caller's data
	mov	cx, ds:[OWNERSEG]
	mov	ax, ds
	sub	ax, cx
	mov	cl, 4
	shl	ax, cl
@@6:
	call	LEAVE_
	add	sp, 0a1h
	ret	0ah
WINIT	endp

; void WPUTS(char *text): write a text at the cursor
TEXT	=	4
WPUTS	proc	near
	call	ENTER_
	call	NEEDTEXT
	jb	@@1
	push	word ptr [bx+W_FLAGS]
	mov	ax, [bp+TEXT]
	push	es
	push	ax
	xor	ax, ax
	push	ax
	push	ax
	call	PUTTEXT
@@1:
	call	LEAVE_
	ret	2
WPUTS	endp

; void WPRINT(int column, int row, char *text, int attribute): column 0, row 0: at the cursor
ATTRIBUTE	=	4
TEXT	=	6
ROW	=	8
COLUMN	=	0ah
WPRINT	proc	near
	call	ENTER_
	call	NEEDTEXT
	jb	@@3
	mov	cl, [bx+W_FLAGS]
	test	cl, PF_CHAR or PF_ATTR
	je	@@1
	or	cl, PF_ATTR
	jmp	short @@2
@@1:
	or	cl, PF_CHAR or PF_ATTR
@@2:
	mov	ch, [bp+ATTRIBUTE]
	push	cx
	mov	ax, [bp+TEXT]
	push	es
	push	ax
	push	word ptr [bp+ROW]
	push	word ptr [bp+COLUMN]
	call	PUTTEXT
@@3:
	call	LEAVE_
	ret	8
WPRINT	endp

; void WPUTFLAGS(int column, int row, char *text, int flags)
FLAGS	=	4
TEXT	=	6
ROW	=	8
COLUMN	=	0ah
WPUTFLAGS	proc	near
	call	ENTER_
	call	NEEDTEXT
	jb	@@1
	push	word ptr [bp+FLAGS]
	mov	ax, [bp+TEXT]
	push	es
	push	ax
	push	word ptr [bp+ROW]
	push	word ptr [bp+COLUMN]
	call	PUTTEXT
@@1:
	call	LEAVE_
	ret	8
WPUTFLAGS	endp

; PUTTEXT's place is past the right or the bottom edge: go on in the next line, and scroll
LEFTOVER	=	2
ROW	=	4
COLUMN	=	6
NEXTLINE	proc	near
	mov	al, [bx+W_RIGHT]
	cmp	[bp+COLUMN], al
	nop
	nop
	jbe	@@2
	test	dl, PF_CUT
	je	@@1
	mov	[bp+COLUMN], al
	nop
	nop
	mov	word ptr [bp+LEFTOVER], 0
	nop
	nop
	jmp	short @@4
@@1:
	mov	al, [bx+W_LEFT]
	mov	[bp+COLUMN], al
	nop
	nop
	inc	byte ptr [bp+ROW]
	nop
	nop
@@2:
	mov	al, [bx+W_BOTTOM]
	cmp	[bp+ROW], al
	nop
	nop
	jbe	@@4
	test	dl, PF_WRAPTOP
	je	@@3
	mov	al, [bx+W_TOP]
	mov	[bp+ROW], al
	nop
	nop
	jmp	short @@4
@@3:
	mov	[bp+ROW], al
	nop
	nop
	mov	al, 0
	push	ax
	push	word ptr [bx+W_BOTTOM]
	push	word ptr [bx+W_TOP]
	call	SCROLL
@@4:
	ret
NEXTLINE	endp

; PUTTEXT(int column, int row, void far *text, int flags): write a text in window BX. The high byte of flags is the
; attribute when PF_ATTR is set. A text with PF_ATTR alone is a list of attributes, and its first byte is the length
LEFTOVER	=	2
ROW	=	4
COLUMN	=	6
LINEBUF	=	8
LENGTH_	=	0a8h
TEXTP	=	0aah
ARGCOLUMN	=	0b0h
ARGROW	=	0b2h
ARGTEXT	=	0b4h
ARGFLAGS	=	0b8h
PUTTEXT	proc	near
	sub	sp, 0ach
	push	bp
	mov	bp, sp
	call	SAVEREGS
	mov	dx, [bp+ARGFLAGS]
	les	di, [bp+ARGTEXT]
	test	dl, PF_CHAR
	jne	@@1
	test	dl, PF_ATTR
	jne	@@2
@@1:
	push	di
	mov	cx, 0ffffh
	xor	al, al
	repne scasb
	pop	ax
	mov	cx, di
	sub	cx, ax
	dec	cx
	mov	[bp+LENGTH_], cx
	mov	[bp+TEXTP], ax
	mov	[bp+TEXTP+2], es
	jmp	short @@3
@@2:
	mov	cl, es:[di]
	xor	ch, ch
	inc	di
	mov	[bp+LENGTH_], cx
	mov	[bp+TEXTP], di
	mov	[bp+TEXTP+2], es
@@3:
	test	dl, PF_ATTR
	jne	@@4
	test	dl, PF_CHAR
	jne	@@4
	or	dl, PF_CHAR or PF_ATTR
	mov	dh, [bx+W_ATTR]
@@4:
	xor	al, al
	test	dl, PF_CHAR
	je	@@5
	mov	al, CM_CHAR
@@5:
	test	dl, PF_ATTR
	je	@@6
	or	al, CM_ATTR
@@6:
	mov	ds:[COPYMODE], al
	test	dl, PF_KEEPCURSOR
	je	@@7
	and	dl, not PF_NEWLINE and 0ffh
@@7:
	; where to begin: 0 is where the cursor is
	call	GETCURSOR
	mov	[bp+ROW], ah
	mov	[bp+COLUMN], al
	mov	cx, [bx+W_LEFT]
	mov	al, [bp+ARGROW]
	or	al, al
	je	@@8
	dec	al
	add	al, ch
	mov	[bp+ROW], al
@@8:
	mov	al, [bp+ARGCOLUMN]
	or	al, al
	je	@@9
	dec	al
	add	al, cl
	mov	[bp+COLUMN], al
@@9:
	; these four tests look for a place outside the window, but only put back the value that is there
	mov	al, [bp+ROW]
	cmp	al, [bx+W_BOTTOM]
	jbe	@@10
	mov	[bp+ROW], al
@@10:
	cmp	al, ch
	jae	@@11
	mov	[bp+ROW], al
@@11:
	mov	al, [bp+COLUMN]
	cmp	al, [bx+W_RIGHT]
	jbe	@@12
	mov	[bp+COLUMN], al
@@12:
	cmp	al, cl
	jae	@@13
	mov	[bp+COLUMN], al
@@13:
	mov	ax, [bp+LENGTH_]
	mov	[bp+LEFTOVER], ax
@@14:
	mov	ax, [bp+LEFTOVER]
	or	ax, ax
	jne	@@15
	jmp	short @@20
	nop
@@15:
	; what fits in this line
	mov	cl, [bx+W_RIGHT]
	sub	cl, [bp+COLUMN]
	xor	ch, ch
	inc	cx
	cmp	cx, ax
	jbe	@@16
	mov	cx, ax
@@16:
	push	cx
	push	ds
	lds	si, [bp+TEXTP]
	push	ss
	pop	es
	lea	di, [bp+LINEBUF]
	mov	al, [bp+COLUMN]
	xor	ah, ah
	shl	ax, 1
	add	di, ax
@@17:
	test	dl, PF_CHAR
	je	@@18
	movsb
@@18:
	test	dl, PF_ATTR
	je	@@19
	mov	al, dh
	stosb
@@19:
	loop	@@17
	mov	[bp+TEXTP], si
	pop	ds
	pop	cx
	push	ss
	lea	ax, [bp+LINEBUF]
	push	ax
	mov	al, [bp+COLUMN]
	add	al, cl
	dec	al
	push	ax
	push	word ptr [bp+COLUMN]
	push	word ptr [bp+ROW]
	call	WRITELINE
	add	[bp+COLUMN], cl
	sub	[bp+LEFTOVER], cx
	call	NEXTLINE
	jmp	@@14
@@20:
	test	dl, PF_NEWLINE
	je	@@21
	inc	byte ptr [bp+ROW]
	mov	al, [bx+W_LEFT]
	mov	[bp+COLUMN], al
	call	NEXTLINE
@@21:
	test	dl, PF_KEEPCURSOR
	jne	@@22
	mov	al, [bp+COLUMN]
	mov	ah, [bp+ROW]
	mov	[bx+W_CURSOR], ax
	cmp	bx, ds:[ACTIVE]
	jne	@@22
	call	PLACECURSOR
@@22:
	call	RESTOREREGS
	pop	bp
	add	sp, 0ach
	ret	0ah
PUTTEXT	endp

; void WPUTAT(int column, int row, char *text)
TEXT	=	4
ROW	=	6
COLUMN	=	8
WPUTAT	proc	near
	call	ENTER_
	call	NEEDTEXT
	jb	@@1
	push	word ptr [bx+W_FLAGS]
	mov	ax, [bp+TEXT]
	push	es
	push	ax
	push	word ptr [bp+ROW]
	push	word ptr [bp+COLUMN]
	call	PUTTEXT
@@1:
	call	LEAVE_
	ret	6
WPUTAT	endp

_TEXT	ends
	end
