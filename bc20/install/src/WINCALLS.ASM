; opts: /mx
; WINCALLS.ASM: functions of the window manager that WINMAN.H declares (more of them are in WINMAN.ASM)
	locals
	include	WINMAN.INC

	assume	cs:_TEXT

_TEXT	segment	byte public 'CODE'
	public	WCURRENT, WSETATTR, RECOLOUR, WBORDER, WCLEAR, WCLOSE, CLOSEWINDOW
	public	WGOTO, WCURSORSHAPE, COPYWORDS, WSETFLAGS, SCROLL, COPYSCREENLINE, WSETCURSOR
	public	WSHOW
	extrn	SAVEREGS:near, RESTOREREGS:near, ENTER_:near, LEAVE_:near, SHAPEVALUE:near, READLINE:near, WRITELINE:near
	extrn	DRAWBORDER:near, REMOVEWINDOW:near, COPYWINDOW:near, SHOWWINDOW:near, CLEARWINDOW:near, NEEDTEXT:near, NEEDBUFFER:near
	extrn	COPYSCREEN:near, PLACECURSOR:near, SHAPECURSOR:near, WHIDE:near

; unsigned WCURRENT(void): the current window
WCURRENT	proc	near
	call	ENTER_
	jb	@@1
	mov	ax, ds:[CURRENT]
@@1:
	call	LEAVE_
	ret
WCURRENT	endp

; int WSETATTR(int attribute, int now): the attribute of the current window; now: also of the text that it shows.
; Returns the old one
LINEBUF	=	2
ARGBASE	=	0a0h		; the bytes that the function reserves first
NOW	=	ARGBASE+4
ATTRIBUTE	=	ARGBASE+6
WSETATTR	proc	near
	sub	sp, 0a0h
	call	ENTER_
	jb	@@2
	push	word ptr [bx+W_ATTR]
	mov	al, [bp+ATTRIBUTE]
	mov	[bx+W_ATTR], al
	cmp	byte ptr [bp+NOW], 0
	je	@@1
	call	NEEDTEXT
	jb	@@2
	push	ss
	pop	es
	lea	di, [bp+LINEBUF]
	call	RECOLOUR
@@1:
	pop	ax
	xor	ah, ah
@@2:
	call	LEAVE_
	add	sp, 0a0h
	ret	4
WSETATTR	endp

; give the text of window BX WSETATTR's attribute; es:di is a buffer for a line. BP is still WSETATTR's
RECOLOUR	proc	near
	mov	dl, [bx+W_TOP]
	xor	dh, dh
	mov	cl, [bx+W_BOTTOM]
	xor	ch, ch
	sub	cx, dx
	inc	cx
@@1:
	push	cx
	push	es
	push	di
	push	word ptr [bx+W_RIGHT]
	push	word ptr [bx+W_LEFT]
	push	dx
	call	READLINE
	push	di
	mov	al, [bx+W_LEFT]
	xor	ah, ah
	mov	cl, [bx+W_RIGHT]
	xor	ch, ch
	sub	cx, ax
	inc	cx
	shl	ax, 1
	add	di, ax
	mov	al, [bp+ATTRIBUTE]
@@2:
	inc	di
	stosb
	loop	@@2
	pop	di
	push	es
	push	di
	push	word ptr [bx+W_RIGHT]
	push	word ptr [bx+W_LEFT]
	push	dx
	call	WRITELINE
	inc	dx
	pop	cx
	loop	@@1
	ret
RECOLOUR	endp

; void WBORDER(int border, int attribute): draw another border; attribute KEEPATTR: keep the old one
ATTRIBUTE	=	4
BORDER	=	6
WBORDER	proc	near
	call	ENTER_
	call	NEEDTEXT
	jb	@@2
	mov	al, [bp+BORDER]
	mov	[bx+W_BORDER], al
	mov	al, [bp+ATTRIBUTE]
	cmp	al, KEEPATTR
	je	@@1
	mov	[bx+W_BORDERATTR], al
@@1:
	call	DRAWBORDER
@@2:
	call	LEAVE_
	ret	4
WBORDER	endp

; void WCLEAR(void): clear the current window
WCLEAR	proc	near
	call	ENTER_
	call	NEEDTEXT
	jb	@@1
	call	CLEARWINDOW
@@1:
	call	LEAVE_
	ret
WCLEAR	endp

; void WCLOSE(void): close the current window
WCLOSE	proc	near
	call	ENTER_
	jb	@@2
	cmp	bx, SCREENWINDOW
	jne	@@1
	mov	word ptr ds:[LASTERROR], E_NOTAWINDOW
	jmp	short @@2
@@1:
	call	CLOSEWINDOW
	mov	bx, ds:[ACTIVE]
	mov	ax, bx
	mov	ds:[CURRENT], ax
@@2:
	call	LEAVE_
	ret
WCLOSE	endp

; close window BX: hide it, take it from the list, and move the buffers after its own down
CLOSEWINDOW	proc	near
	cmp	byte ptr [bx+W_STATE], ST_SHOWN
	jne	@@1
	push	bx
	push	word ptr ds:[KEEPSCREEN]
	call	WHIDE
	pop	bx
@@1:
	call	REMOVEWINDOW
	mov	di, [bx+W_BUFFER]
	or	di, di
	je	@@4
	; AX = the characters in the buffer, two bytes each
	mov	ax, [bx+W_OUTRIGHT]
	sub	ah, [bx+W_OUTTOP]
	inc	ah
	sub	al, [bx+W_OUTLEFT]
	inc	al
	mul	ah
	mov	si, di
	add	si, ax
	add	si, ax
	mov	cx, ds:[MEMUSED]
	sub	cx, si
	push	ds
	pop	es
	rep movsb
	shl	ax, 1
	sub	ds:[MEMUSED], ax
	; tell the other windows where their buffers are now
	mov	dx, [bx+W_BUFFER]
	mov	bx, ds:[BOTTOMWINDOW]
@@2:
	cmp	bx, SCREENWINDOW
	je	@@4
	cmp	[bx+W_BUFFER], dx
	jb	@@3
	sub	[bx+W_BUFFER], ax
@@3:
	mov	bx, [bx+W_BELOW]
	jmp	@@2
@@4:
	ret
CLOSEWINDOW	endp

; void WGOTO(int column, int row): put the cursor there; 0 keeps the column or the row
ROW	=	4
COLUMN	=	6
WGOTO	proc	near
	call	ENTER_
	jb	@@3
	mov	al, [bp+COLUMN]
	mov	ah, [bp+ROW]
	mov	dx, [bx+W_LEFT]
	or	al, al
	je	@@1
	dec	al
	add	dl, al
@@1:
	or	ah, ah
	je	@@2
	dec	ah
	add	dh, ah
@@2:
	mov	[bx+W_CURSOR], dx
	cmp	bx, ds:[ACTIVE]
	jne	@@3
	mov	ax, dx
	call	PLACECURSOR
@@3:
	call	LEAVE_
	ret	4
WGOTO	endp

; int WCURSORSHAPE(int shape): the BIOS's value for the shape 0 off, 1 line, 2 block on this display
SHAPE	=	4
WCURSORSHAPE	proc	near
	call	ENTER_
	jb	@@1
	mov	al, [bp+SHAPE]
	call	SHAPEVALUE
@@1:
	call	LEAVE_
	ret	2
WCURSORSHAPE	endp

; COPYWORDS(void far *from, void far *to, unsigned words): from and to may overlap
FROMP	=	4
TOP	=	8
WORDS	=	0ch
COPYWORDS	proc	near
	push	bp
	mov	bp, sp
	call	SAVEREGS
	mov	cx, [bp+WORDS]
	jcxz	@@2
	les	di, [bp+TOP]
	lds	si, [bp+FROMP]
	cmp	si, di
	jae	@@1
	mov	ax, cx
	dec	ax
	shl	ax, 1
	add	si, ax
	add	di, ax
	std
@@1:
	rep movsw
@@2:
	cld
	call	RESTOREREGS
	pop	bp
	ret	0ah
COPYWORDS	endp

; int WSETFLAGS(int flags): the flags for WPUTS and WPUTAT. Returns the old ones
FLAGS	=	4
WSETFLAGS	proc	near
	call	ENTER_
	jb	@@1
	push	word ptr [bx+W_FLAGS]
	mov	ax, [bp+FLAGS]
	mov	[bx+W_FLAGS], ax
	pop	ax
@@1:
	call	LEAVE_
	ret	2
WSETFLAGS	endp

; SCROLL(char top, char bottom, char down): scroll the lines top to bottom of window BX by one
SAVEDMODE	=	2
LINEBUF	=	4
TOP	=	0a6h
BOTTOM	=	0a8h
DOWN	=	0aah
SCROLL	proc	near
	sub	sp, 0a2h
	push	bp
	mov	bp, sp
	call	SAVEREGS
	mov	al, ds:[COPYMODE]
	mov	[bp+SAVEDMODE], al
	mov	byte ptr ds:[COPYMODE], CM_BOTH
	cmp	byte ptr [bx+W_STATE], ST_HIDDEN
	jne	@@4
	cmp	word ptr [bx+W_BUFFER], 0
	jne	@@1
	jmp	near ptr @@9
@@1:
	; hidden: move the lines in the buffer at once
	mov	dl, [bx+W_OUTRIGHT]
	sub	dl, [bx+W_OUTLEFT]
	inc	dl
	xor	dh, dh
	mov	al, [bp+BOTTOM]
	sub	al, [bp+TOP]
	mul	dl
	push	ax
	shl	dx, 1
	mov	al, [bp+TOP]
	sub	al, [bx+W_OUTTOP]
	mul	dl
	add	ax, [bx+W_BUFFER]
	mov	cx, ax
	add	ax, dx
	cmp	byte ptr [bp+DOWN], 0
	je	@@2
	xchg	cx, ax
@@2:
	push	ds
	push	cx
	push	ds
	push	ax
	call	COPYWORDS
	mov	dl, [bp+BOTTOM]
	cmp	byte ptr [bp+DOWN], 0
	je	@@3
	mov	dl, [bp+TOP]
@@3:
	jmp	short @@8
@@4:
	; on the screen: line by line
	mov	dl, [bp+TOP]
	xor	dh, dh
	mov	cl, [bp+BOTTOM]
	xor	ch, ch
	sub	cx, dx
	jcxz	@@8
	cmp	byte ptr [bp+DOWN], 0
	je	@@5
	mov	dl, [bp+BOTTOM]
@@5:
	mov	al, [bx+W_RIGHT]
	sub	al, [bx+W_LEFT]
	inc	al
	xor	ah, ah
	push	ax
	mov	al, [bx+W_LEFT]
	push	ax
	push	dx
	push	ax
	cmp	byte ptr [bp+DOWN], 0
	je	@@6
	dec	dl
	jmp	short @@7
@@6:
	inc	dl
@@7:
	push	dx
	call	COPYSCREENLINE
	loop	@@5
@@8:
	; clear the line that is free now
	lea	di, [bp+LINEBUF]
	push	ss
	push	di
	mov	al, [bx+W_LEFT]
	xor	ah, ah
	shl	ax, 1
	add	di, ax
	mov	cl, [bx+W_RIGHT]
	push	cx
	mov	al, [bx+W_LEFT]
	push	ax
	sub	cl, al
	inc	cl
	xor	ch, ch
	mov	al, ' '
	mov	ah, [bx+W_ATTR]
	push	ss
	pop	es
	rep stosw
	push	dx
	call	WRITELINE
@@9:
	mov	al, [bp+SAVEDMODE]
	mov	ds:[COPYMODE], al
	call	RESTOREREGS
	pop	bp
	add	sp, 0a2h
	ret	6
SCROLL	endp

; COPYSCREENLINE(char fromrow, char fromcolumn, char torow, char tocolumn, unsigned characters)
MODE	=	2
FROMROW	=	6
FROMCOLUMN	=	8
TOROW	=	0ah
TOCOLUMN	=	0ch
CHARACTERS	=	0eh
COPYSCREENLINE	proc	near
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
	jcxz	@@2
	mov	al, ds:[COPYMODE]
	or	al, CM_FROMTEXT or CM_TOTEXT
	mov	[bp+MODE], ax
	mov	al, [bp+TOROW]
	mul	byte ptr ds:[COLUMNS]
	add	al, [bp+TOCOLUMN]
	adc	ah, 0
	shl	ax, 1
	mov	di, ax
	mov	es, ds:[SCREENSEG]
	mov	al, [bp+FROMROW]
	mul	byte ptr ds:[COLUMNS]
	add	al, [bp+FROMCOLUMN]
	adc	ah, 0
	shl	ax, 1
	mov	si, ax
	cmp	si, di
	jae	@@1
	mov	ax, cx
	dec	ax
	shl	ax, 1
	add	si, ax
	add	di, ax
	std
@@1:
	cmp	byte ptr ds:[SNOW], 0
	mov	ds, ds:[SCREENSEG]
	mov	bp, [bp+MODE]
	call	COPYSCREEN
@@2:
	cld
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	cx
	pop	bp
	inc	sp
	inc	sp
	ret	0ah
COPYSCREENLINE	endp

; void WSETCURSOR(int shape): the shape of the current window's cursor
SHAPE	=	4
WSETCURSOR	proc	near
	call	ENTER_
	jb	@@1
	mov	ax, [bp+SHAPE]
	mov	[bx+W_SHAPE], ax
	cmp	bx, ds:[ACTIVE]
	jne	@@1
	call	SHAPECURSOR
@@1:
	call	LEAVE_
	ret	2
WSETCURSOR	endp

; void WSHOW(int keep): show the current window, and save what is under it in its buffer. keep is 0: what the window
; had is lost, and is not drawn. (The installer passes the window's number, which is never 0.)
KEEP	=	4
WSHOW	proc	near
	call	ENTER_
	jb	@@2
	cmp	byte ptr [bx+W_STATE], ST_HIDDEN
	jne	@@2
	cmp	byte ptr [bp+KEEP], 0
	jne	@@1
	xor	al, al
	push	ax
	call	COPYWINDOW
	jmp	short @@2
@@1:
	call	NEEDBUFFER
	jb	@@2
	call	SHOWWINDOW
@@2:
	call	LEAVE_
	ret	2
WSHOW	endp

_TEXT	ends
	end
