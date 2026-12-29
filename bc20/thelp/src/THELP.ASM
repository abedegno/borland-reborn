; THELP.ASM: Turbo Help 2.0 of Borland C++ 2.0, by David Stafford.
;
; A TSR that shows the help file of Turbo C++ (TCHELP.TCH) over any program:
; the hot key (keypad 5) pops up a window with the help for the word under the
; cursor, with links between topics, an index, a history and pasting of
; examples into the program underneath.
;
; The resident part (the viewer) comes first, then its options, then the
; transient part, which reads the command line, checks the help file and calls
; TsrInstall (TSRINST.ASM). THELP.COM keeps no symbols: all names are
; descriptive.
	locals
	.186
code	segment	byte public 'CODE'
	assume	cs:code,ds:code,es:code,ss:code

; the keyboard buffer in the BIOS data area
bios	segment	at 40h
	org	17h
kbflag	db	?		; the shift state
	org	1Ah
kbhead	dw	?		; the next key to read
kbtail	dw	?		; where the next key goes
kbbuf	dw	16 dup (?)	; the buffer itself
kbend	label	word		; its end
bios	ends

; memory past the end of THELP.COM, kept resident
TEXTMAX	equ	0C13Fh		; end of the topic text buffer (text up to here)
SCREENBUF	equ	0C140h		; the screen under the window
LINKS	equ	0CBE0h		; the file position of each link's target
LINKTOP	equ	0E350h		; where the next link position goes
TSRSTACK	equ	0E552h		; TesSeRact's stack pointers
KBSAVE	equ	0E556h		; the keyboard buffer tail before INT 9
RESEND	equ	0E558h		; the end of the resident part

; the window: a frame of 17 rows from row 4, and the text in it. With /D it is as wide as the screen
SCRCOLS	equ	80
WINROW	equ	4
WINROWS	equ	17
TEXTROWS	equ	15
WINCOL	equ	14
WINCOLS	equ	52
TEXTCOLS	equ	50
WIDECOLS	equ	80
WIDETEXTCOLS	equ	78
WINPOS	equ	(WINROW*SCRCOLS+WINCOL)*2	; the places of the corner in video memory, and
WIDEPOS	equ	WINROW*SCRCOLS*2		; those of the text
TEXTPOS	equ	((WINROW+1)*SCRCOLS+WINCOL+1)*2
WIDETEXTPOS	equ	((WINROW+1)*SCRCOLS+1)*2
MAXCOL	equ	80h		; the cursor goes no farther to the right
MONOSEG	equ	0B000h
WORDMAX	equ	21		; characters in searchword

; characters
CR	equ	0Dh
LF	equ	0Ah
CTRL_Z	equ	1Ah
BOX_LINE	equ	0C4h		; of the frame
BOX_TOPLEFT	equ	0DAh
BOX_TOPRIGHT	equ	0BFh
BOX_SIDE	equ	0B3h

; codes in the text of a topic; bytes below 0Ah are not shown
T_LINK	equ	2		; a link starts
T_LINKEND	equ	3
T_PASTE	equ	5		; an example starts, which Ctrl-P pastes
T_PASTEEND	equ	6
; in the text of the index, the first and the last character of an entry have this bit
INDEXMARK	equ	80h

; records of the help file
R_TOPICS	equ	1		; the topic table: 3 bytes a topic, its place
R_TEXT	equ	2
R_LINKS	equ	3
R_INDEX	equ	4
R_NIBBLES	equ	5		; the table header, filehdr
RECHDRLEN	equ	3
INDEXMAX	equ	9E00h		; the index must be smaller than this, and have
ENTRYMAX	equ	3000		; fewer entries than this

; keys, as the BIOS gives them
K_ESC	equ	11Bh
K_BACKSPACE	equ	0E08h
K_ENTER	equ	1C0Dh
K_SPACE	equ	3920h
K_TAB	equ	0F09h
K_SHIFTTAB	equ	0F00h
K_CTRLP	equ	1910h
K_UP	equ	4800h
K_DOWN	equ	5000h
K_LEFT	equ	4B00h
K_RIGHT	equ	4D00h
K_HOME	equ	4700h
K_END	equ	4F00h
K_PGUP	equ	4900h
K_PGDN	equ	5100h
K_CTRLPGUP	equ	8400h
K_CTRLPGDN	equ	7600h
K_F1	equ	3B00h
K_SHIFTF1	equ	5400h
K_ALTF1	equ	6800h
K_MARK	equ	0FFh		; the low byte of a marking key, which newint09 makes
KEYS_KNOWN	equ	27		; entries of keyproc
KP5_SC	equ	4Ch		; the scan code of keypad 5

; TesSeRact (TESS.ASM)
TSR_MUX	equ	'TS'
TSR_UNLOAD	equ	12h
TF_CAN_POP_UP	equ	10h
TF_TEXT_ONLY	equ	1000h
HANDLERLEN	equ	27		; /U checks so many bytes of the INT 9 handler:
HANDLERSUM	equ	9DAh		; what they add up to

; DOS functions (INT 21h)
DOS_PRINT		equ	9
DOS_SET_VECTOR		equ	25h
DOS_VERSION		equ	30h
DOS_GET_VECTOR		equ	35h
DOS_OPEN		equ	3Dh
DOS_CLOSE		equ	3Eh
DOS_READ		equ	3Fh
DOS_WRITE		equ	40h
DOS_SEEK		equ	42h

; the PSP and the BIOS data area seen from segment 0
PSPCMDLEN	equ	80h		; the length of the command line, which follows it
PSPENV	equ	2Ch		; the environment segment
CRTPORT	equ	463h		; 0:463h = 40:63h, the CRT controller's port (3B4h or 3D4h)
	public	popup_main
	public	tsrdone
	public	beep
	public	tsrsetup
	public	main
	extrn	tsrinstall:near
	extrn	tsrcheck:near
	extrn	tsrstacks:near

; four jumps whose targets showtopic and showindex patch, so that the
; viewer can draw and move in a topic or in the index
vgetchar:	db	0E9h		; jmp near: the character to draw: tgetchar or igetchar
	dw	0
vfindlink:	db	0E9h		; jmp near: find the link at the cursor: tfindlink or ifindlink
	dw	0
vnextlink:	db	0E9h		; jmp near: Tab: tnextlink or inextlink
	dw	0
vprevlink:	db	0E9h		; jmp near: Shift-Tab: tprevlink or iprevlink
	dw	0

; the viewer's state
indexpos	dw	0, 0
topicbase	dw	0, 0

; the file positions of the last 20 topics, newest first (Alt-F1)
history	db	80 dup (0)
contents	db	0, 0, 0, 0
pushhist	db	0

; the help file's handle
helpfile	db	0, 0
rechdr	db	0, 0
reclinks	db	0, 0
reclinks2	db	0, 0
pasting	db	0
readpos	db	0, 0, 0, 0

; the word typed or picked up from the screen
searchword	db	22 dup (0)
wordlen	db	0, 0
; the table header: its version (2), then the 14 characters nibbles 0-0Dh stand for
filehdr	db	0
nibchars	db	14 dup (0)

; the header of each record in the help file: its type, then its length
rec	db	0
reclen	db	0, 0
oldint16	dw	0, 0
oldint09	dw	0, 0
textlen	db	0, 0
textend	db	0, 0
lastline	db	0, 0
topline	db	0, 0
leftcol	db	0, 0
topptr	db	0, 0
drawptr	db	0, 0
haspaste	db	0
pasteptr	db	0, 0
marking	db	0
markrow1	db	0, 0
markcol1	db	0, 0
markrow2	db	0, 0
markcol2	db	0, 0
pasterow	db	0, 0
pastecol	db	0, 0
currow	db	0, 0
curcol	db	0, 0
curptr	db	0, 0
curlink	db	0, 0

; the bottom line of the window: narrow, then wide (/D)
status1	db	0C0h, 0C4h, 0C4h, 0C4h, 'F1=Help', 0C4h, 0C4h, 0C4h, 0C4h, 0C4h
	db	0C4h, 'Alt F1=Last', 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 'Shift F1=Index'
	db	0C4h, 0C4h, 0C4h, 0D9h
status2	db	0C0h, 0C4h, 0C4h, 0C4h, 'F1=Help', 0C4h, 0C4h, 0C4h, 0C4h, 0C4h
	db	0C4h, 'Alt F1=Last', 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 'Shift F1=Index'
	db	0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h
	db	0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h
	db	0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0C4h, 0D9h

; Shift and a cursor key: the shift state and scan code of each, and the code
; newint09 puts into the keyboard buffer for it
shiftkeys	db	3, 48h, 3, 4Bh, 3, 4Dh, 3, 50h, 3, 47h, 3, 4Fh
	db	3, 49h, 3, 51h
shiftcodes	dw	600h+K_MARK, 700h+K_MARK, 800h+K_MARK, 900h+K_MARK
	dw	0A00h+K_MARK, 0B00h+K_MARK, 0C00h+K_MARK, 0D00h+K_MARK

; the keys the viewer knows
keys	dw	K_UP, K_DOWN, K_LEFT, K_RIGHT, K_HOME, K_END
	dw	K_PGUP, K_PGDN, K_CTRLPGUP, K_CTRLPGDN, K_F1, K_SHIFTF1
	dw	K_ALTF1, K_ENTER, K_SPACE, K_TAB, K_CTRLP, K_SHIFTTAB
	dw	600h+K_MARK, 900h+K_MARK, 700h+K_MARK, 800h+K_MARK	; those of shiftcodes
	dw	0A00h+K_MARK, 0B00h+K_MARK, 0C00h+K_MARK, 0D00h+K_MARK

; what each key does; the last entry is for any other key
keyproc	dw	offset lineup, offset linedown, offset colleft, offset colright, offset colhome, offset colend
	dw	offset pageup, offset pagedown, offset gototop, offset gotoend, offset showcontents, offset showindex
	dw	offset goback, offset follow, offset follow, offset vnextlink, offset paste, offset vprevlink
	dw	offset lineup, offset linedown, offset colleft, offset colright, offset colhome, offset colend
	dw	offset pageup, offset pagedown, offset noop

; the screen as THELP found it
oldcursor	db	0, 0
oldpos	db	0, 0
vpage	db	0
vseg	db	0, 0
crtstatus	db	0, 0

; the characters that can be part of a word besides letters and digits
wordchars	db	'+-*/|^&%!~<>=:?'
wordchars2	db	'$#._'

; waits for a key, then falls into iswordch (carry clear when it is a word character)
getkey:	mov	ah, 0
	int	16h
; carry clear when AL can be part of a word; upper-cases it unless the help file is case-sensitive
iswordch:	cmp	byte ptr cs:casesens, 0
	jne	iswordch2
upcase:	cmp	al, 'a'		; AL to upper case, then the word test
	jb	iswordch2
	cmp	al, 'z'
	ja	iswordch2
	and	al, 5Fh
iswordch2:	push	cx		; a letter, a digit or one of wordchars2
	push	di
	mov	di, offset wordchars2
	mov	cx, 4
	call	isalnum
	pop	di
	pop	cx
	ret

; carry clear when AL is a letter, a digit or one of the CX characters at DI
isalnum:	cmp	al, '0'
	jb	@@1
	cmp	al, '9'
	jbe	@@4
@@1:	cmp	al, 'A'
	jb	@@2
	cmp	al, 'Z'
	jbe	@@4
@@2:	cmp	al, 'a'
	jb	@@3
	cmp	al, 'z'
	jbe	@@4
@@3:	repne scasb
	jne	@@5
	jcxz	@@5
@@4:	clc
	ret
@@5:	stc
	ret

; writes AX CX+1 times at ES:DI
putchars:	jcxz	noop
	dec	cx
	call	putchars

; writes AX at ES:DI, waiting for the retrace first (CGA snow)
putchar:	push	dx
	push	bx
	mov	dx, word ptr crtstatus
	xchg	ax, bx
@@1:	in	al, dx
	shr	al, 1
	jae	@@1
	xchg	ax, bx
	stosw
	pop	bx
	pop	dx
noop:	ret		; also the key table's entry for other keys

; draws the frame and the bottom line. videosetup patches the calls marked
; snowN into plain stosw when snow checking is off
drawframe:	push	ax
	push	cx
	push	si
	push	di
	push	es
	mov	es, word ptr vseg
	cmp	byte ptr cs:wide, 0
	jne	@@1
	mov	di, WINPOS
	jmp	@@2
@@1:	mov	di, WIDEPOS
@@2:	mov	ah, byte ptr frameattr
	mov	al, BOX_TOPLEFT
snow1:	call	putchar		; snow1 to snow7: become stosw under /S-
	cmp	byte ptr cs:wide, 0
	jne	@@1
	mov	cx, TEXTCOLS
	jmp	@@2
@@1:	mov	cx, WIDETEXTCOLS
@@2:	mov	al, BOX_LINE
snow2:	call	putchars		; the top line
	mov	al, BOX_TOPRIGHT
snow3:	call	putchar		; the top right corner
	mov	al, BOX_SIDE
	mov	cl, TEXTROWS
framesides:	cmp	byte ptr cs:wide, 0		; 15 rows of the two sides
	jne	@@1
	add	di, (SCRCOLS-WINCOLS)*2
	jmp	snow4
@@1:	add	di, (SCRCOLS-WIDECOLS)*2
snow4:	call	putchar		; the left side
	cmp	byte ptr cs:wide, 0
	jne	@@1
	add	di, TEXTCOLS*2
	jmp	snow5
@@1:	add	di, WIDETEXTCOLS*2
snow5:	call	putchar		; the right side
	loop	framesides
	cmp	byte ptr cs:wide, 0
	jne	@@1
	add	di, (SCRCOLS-WINCOLS)*2
	jmp	@@2
@@1:	add	di, (SCRCOLS-WIDECOLS)*2
@@2:	cmp	byte ptr cs:wide, 0
	jne	@@3
	mov	si, offset status1
	mov	cx, WINCOLS
	jmp	statusloop
@@3:	mov	si, offset status2
	mov	cx, WIDECOLS
statusloop:	lodsb		; the bottom line
snow6:	call	putchar		; each character of it
	loop	statusloop
	pop	es
	pop	di
	pop	si
	pop	cx
	pop	ax
	ret

; draws the text in the window from topptr
drawtext:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	es
	call	vfindlink
	mov	es, word ptr vseg
	mov	ah, 2			; set the cursor
	mov	bh, byte ptr vpage
	mov	dh, byte ptr currow
	sub	dh, byte ptr topline
	add	dh, WINROW+1
	mov	dl, byte ptr curcol
	sub	dl, byte ptr leftcol
	cmp	byte ptr cs:wide, 0
	jne	@@1
	add	dl, WINCOL+1
	jmp	@@2
@@1:	add	dl, 1
@@2:	int	10h
	mov	es, word ptr vseg
	cmp	byte ptr cs:wide, 0
	jne	drawwide
	mov	di, TEXTPOS
	jmp	drawrows
drawwide:	mov	di, WIDETEXTPOS
drawrows:	mov	bx, TEXTROWS
	call	drawstart
drawrow:	cmp	byte ptr cs:wide, 0		; one row
	jne	drawrowwide
	mov	cx, TEXTCOLS
	jmp	drawcols
drawrowwide:	mov	cx, WIDETEXTCOLS
drawcols:	mov	dx, word ptr leftcol		; skip leftcol characters
drawcol:	call	vgetchar		; the next character
	dec	dx
	jns	drawcol
snow7:	call	putchar		; the character, in its colour
drawnext:	loop	drawcol		; the next column
	call	drawline
	cmp	byte ptr cs:wide, 0
	jne	@@1
	add	di, (SCRCOLS-TEXTCOLS)*2
	jmp	@@2
@@1:	add	di, (SCRCOLS-WIDETEXTCOLS)*2
@@2:	dec	bx
	mov	ah, byte ptr textattr
	mov	byte ptr curattr, ah
	jne	drawrow
	pop	es
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; saves the screen under the window, finds the video segment and sets the
; cursor
savescreen:	push	ds
	mov	dx, MONOSEG
	mov	ah, 0Fh			; the video mode
	int	10h
	mov	byte ptr vpage, bh
	cmp	al, 7
	je	@@1
	mov	dh, 0B8h
	add	dh, bh
	cmp	byte ptr swapped, 0
	jmp	@@2
@@1:	cmp	byte ptr swapped, 1
@@2:	je	@@4
	mov	di, offset frameattr
	mov	cx, 6
@@3:	mov	ax, word ptr [di]
	xchg	ah, al
	stosw
	loop	@@3
	xor	byte ptr swapped, 1
@@4:	mov	word ptr vseg, dx
	mov	ds, dx
	cmp	byte ptr cs:wide, 0
	jne	@@5
	mov	si, WINPOS
	jmp	@@6
@@5:	mov	si, WIDEPOS
@@6:	mov	di, offset SCREENBUF
	mov	bx, WINROWS
@@7:	cmp	byte ptr cs:wide, 0
	jne	@@8
	mov	cx, WINCOLS
	jmp	@@9
@@8:	mov	cx, WIDECOLS
@@9:	rep movsw
	cmp	byte ptr cs:wide, 0
	jne	@@10
	add	si, (SCRCOLS-WINCOLS)*2
	jmp	@@11
@@10:	add	si, (SCRCOLS-WIDECOLS)*2
@@11:	dec	bx
	jne	@@7
	pop	ds
	mov	ah, 3			; read the cursor
	mov	bh, byte ptr vpage
	int	10h
	mov	word ptr oldcursor, cx
	mov	word ptr oldpos, dx
	mov	cx, 607h		; the cursor: an underline
	cmp	word ptr vseg, MONOSEG
	jne	@@12
	mov	cx, 0B0Ch
@@12:	mov	ah, 1			; and its shape
	int	10h
	ret

; puts the screen back
restscreen:	push	es
	mov	es, word ptr vseg
	cmp	byte ptr cs:wide, 0
	jne	@@1
	mov	di, WINPOS
	jmp	@@2
@@1:	mov	di, WIDEPOS
@@2:	mov	si, offset SCREENBUF
	mov	bx, WINROWS
@@3:	cmp	byte ptr cs:wide, 0
	jne	@@4
	mov	cx, WINCOLS
	jmp	@@5
@@4:	mov	cx, WIDECOLS
@@5:	rep movsw
	cmp	byte ptr cs:wide, 0
	jne	@@6
	add	di, (SCRCOLS-WINCOLS)*2
	jmp	@@7
@@6:	add	di, (SCRCOLS-WIDECOLS)*2
@@7:	dec	bx
	jne	@@3
	pop	es
	mov	ah, 2			; set the cursor
	mov	bh, byte ptr vpage
	mov	dx, word ptr oldpos
	int	10h
	mov	ah, 1			; and its shape
	mov	cx, word ptr oldcursor
	int	10h
	ret

; picks up the word under the cursor from linebuf
getword:	push	ax
	push	bx
	push	cx
	push	si
	push	di
	mov	al, byte ptr oldpos
	cbw
	mov	si, offset linebuf
	add	si, ax
	push	si
@@1:	cmp	byte ptr [si], 0
	jne	@@2
	cmp	byte ptr [si+1], 0
	jne	@@6
@@2:	dec	si
	cmp	si, offset linebuf-1
	jae	@@1
	pop	si
	mov	cx, SCRCOLS
	sub	cl, byte ptr oldpos
	jle	@@5
@@3:	lodsb
	or	al, al
	je	@@4
	dec	si
	jmp	short @@7
@@4:	loop	@@3
@@5:	mov	byte ptr searchword, 0
	jmp	short @@9
@@6:	pop	ax
	inc	si
@@7:	mov	di, offset searchword
	mov	cx, WORDMAX
	xor	ax, ax
	mov	word ptr wordlen, ax
@@8:	lodsb
	mov	byte ptr [si-1], 0
	stosb
	or	al, al
	je	@@9
	inc	word ptr wordlen
	loop	@@8
@@9:	pop	di
	pop	si
	pop	cx
	pop	bx
	pop	ax
	ret

; copies the cursor's screen line into linebuf, marking word starts
readline:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	mov	bl, SCRCOLS*2
	mov	al, byte ptr oldpos+1
	mul	bl
	xchg	ax, si
	mov	ds, word ptr vseg
	mov	di, offset linebuf
	mov	cx, SCRCOLS
	mov	bl, 80h		; marks the first character of a word
	mov	dl, 0
@@1:	lodsw
	call	iswordch
	jae	@@2
	or	byte ptr es:[di-1], dl
	mov	al, 0
	mov	bl, 80h
	mov	dl, 0
	jmp	short @@3
@@2:	or	al, bl
	mov	bl, 0
	mov	dl, 80h
@@3:	stosb
	loop	@@1
	push	es
	pop	ds
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; looks the word up in the index; AX = its topic's position, 0 if none
findindex:	push	bx
	push	cx
	push	dx
	push	si
	push	di
	mov	bx, offset textbuf
	mov	dx, word ptr textlen
	mov	di, offset text
	mov	cx, word ptr textlen
@@1:	cmp	di, word ptr textend
	jae	@@4
	mov	si, offset searchword
	lodsb
	repne scasb
	jne	@@4
	push	di
	push	cx
	mov	cx, word ptr wordlen
	dec	cx
	repe cmpsb
	pop	cx
	pop	di
	jne	@@1
	mov	si, offset LINKS-1
@@2:	dec	di
	mov	al, byte ptr [di]
	test	al, 80h
	je	@@3
	inc	si
@@3:	cmp	di, offset text
	jne	@@2
	mov	ax, word ptr [si]
	jmp	short @@5
@@4:	xor	ax, ax
@@5:	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	ret

; cursor movement, from the key table
linedown:	push	ax
	push	si
	mov	ax, word ptr currow
	cmp	ax, word ptr lastline
	je	@@2
	sub	ax, word ptr topline
	cmp	ax, TEXTROWS-1
	jl	@@1
	mov	si, word ptr topptr
	call	nextline
	mov	word ptr topptr, si
	inc	word ptr topline
@@1:	mov	si, word ptr curptr
	call	nextline
	mov	word ptr curptr, si
	inc	word ptr currow
@@2:	pop	si
	pop	ax
	ret
; Up
lineup:	push	cx
	push	si
	mov	cx, word ptr currow
	jcxz	@@2
	cmp	cx, word ptr topline
	jg	@@1
	mov	si, word ptr topptr
	call	prevline
	mov	word ptr topptr, si
	dec	word ptr topline
@@1:	mov	si, word ptr curptr
	call	prevline
	mov	word ptr curptr, si
	dec	word ptr currow
@@2:	pop	si
	pop	cx
	ret
; PgUp
pageup:	push	cx
	push	si
	mov	cx, TEXTROWS
@@1:	cmp	word ptr topline, 0
	je	@@2
	mov	si, word ptr topptr
	call	prevline
	mov	word ptr topptr, si
	dec	word ptr topline
@@2:	call	lineup
	loop	@@1
	pop	si
	pop	cx
	ret
; PgDn
pagedown:	push	ax
	push	cx
	push	si
	mov	ax, word ptr lastline
	sub	ax, word ptr topline
	mov	cx, TEXTROWS
	sub	ax, cx
@@1:	sahf
	js	@@2
	mov	si, word ptr topptr
	call	nextline
	mov	word ptr topptr, si
	inc	word ptr topline
@@2:	call	linedown
	loop	@@1
	pop	si
	pop	cx
	pop	ax
	ret
; Right
colright:	push	ax
	mov	ax, word ptr curcol
	cmp	ax, MAXCOL
	jge	@@4
	sub	ax, word ptr leftcol
	cmp	byte ptr cs:wide, 0
	jne	@@1
	cmp	ax, TEXTCOLS-1
	jmp	@@2
@@1:	cmp	ax, WIDETEXTCOLS-1
@@2:	jl	@@3
	inc	word ptr leftcol
@@3:	inc	word ptr curcol
@@4:	pop	ax
	ret
; Left
colleft:	push	cx
	mov	cx, word ptr curcol
	jcxz	colleft3
colleft2:	cmp	cx, word ptr leftcol		; scroll when at the left edge
	jg	@@1
	dec	word ptr leftcol
@@1:	dec	word ptr curcol
colleft3:	pop	cx		; done
	ret
; Home
colhome:	push	ax
	xor	ax, ax
	mov	word ptr leftcol, ax
	mov	word ptr curcol, ax
	pop	ax
	ret
; End: past the last character of the line
colend:	push	ax
	push	si
	xor	ax, ax
	mov	word ptr leftcol, ax
	mov	word ptr curcol, ax
	mov	si, word ptr curptr
@@1:	lodsb
	or	al, al
	je	@@2
	cmp	al, LF
	jbe	@@1
	call	colright
	jmp	@@1
@@2:	pop	si
	pop	ax
	ret

; DX, CX = the row and column of the position at SI in the text
poscoord:	push	ax
	push	bx
	push	si
	push	di
	mov	di, offset text
	lea	bx, [di-1]
	xor	dx, dx
@@1:	cmp	byte ptr [di], 0
	jne	@@2
	inc	dx
	mov	bx, di
@@2:	inc	di
	cmp	di, si
	jne	@@1
	xor	cx, cx
@@3:	inc	bx
	cmp	bx, si
	je	@@4
	cmp	byte ptr [bx], LF
	jb	@@3
	inc	cx
	jmp	@@3
@@4:	pop	di
	pop	si
	pop	bx
	pop	ax
	ret

; Tab and Shift-Tab between links, in a topic and in the index
tprevlink:	push	cx
	push	dx
	push	bp
	push	si
	xor	cx, cx
	call	vfindlink
	mov	bp, si
	jmp	short @@2
@@1:	cmp	si, bp
	je	@@6
@@2:	cmp	si, offset textbuf
	jne	@@3
	mov	si, word ptr textend
@@3:	cmp	byte ptr [si], T_LINK
	jne	@@4
	cmp	word ptr curlink, cx
	je	@@5
	mov	word ptr curlink, cx
@@4:	dec	si
	jmp	@@1
@@5:	call	poscoord
	call	gotorowcol
@@6:	pop	si
	pop	bp
	pop	dx
	pop	cx
	ret
; Tab in a topic: the next link, round to the first
tnextlink:	push	cx
	push	dx
	push	bp
	push	si
	call	vfindlink
	mov	bp, si
	jmp	short @@2
@@1:	cmp	si, bp
	je	@@6
@@2:	cmp	si, word ptr textend
	jne	@@3
	mov	si, offset textbuf
@@3:	cmp	byte ptr [si], T_LINK
	jne	@@4
	cmp	word ptr curlink, si
	jne	@@5
@@4:	inc	si
	jmp	@@1
@@5:	call	poscoord
	call	gotorowcol
@@6:	pop	si
	pop	bp
	pop	dx
	pop	cx
	ret
; Shift-Tab in the index: the previous entry
iprevlink:	push	cx
	push	dx
	push	bp
	push	si
	push	di
	call	vfindlink
	xor	cx, cx
	mov	dx, word ptr curlink
	or	dx, dx
	je	@@1
	inc	byte ptr linkflag
	inc	cx
@@1:	mov	bp, si
	jmp	short @@3
@@2:	cmp	si, bp
	je	@@7
@@3:	cmp	si, offset textbuf
	jne	@@4
	mov	si, word ptr textend
@@4:	test	byte ptr [si], INDEXMARK
	je	@@5
	xor	byte ptr linkflag, 1
	jne	@@5
	jcxz	@@6
	dec	cx
@@5:	dec	si
	jmp	@@2
@@6:	call	poscoord
	call	gotorowcol
@@7:	mov	byte ptr linkflag, 0
	nop
	pop	si
	pop	di
	pop	bp
	pop	dx
	pop	cx
	ret
; Tab in the index: the next entry
inextlink:	push	cx
	push	dx
	push	bp
	push	si
	push	di
	call	vfindlink
	cmp	si, word ptr curlink
	jae	@@1
	inc	si
@@1:	cmp	word ptr curlink, 0
	je	@@2
	inc	byte ptr linkflag
	mov	bp, si
	jmp	short @@3
@@2:	cmp	si, bp
	je	@@7
@@3:	cmp	si, word ptr textend
	jne	@@4
	mov	si, offset textbuf
@@4:	test	byte ptr [si], INDEXMARK
	je	@@5
	xor	byte ptr linkflag, 1
	jne	@@6
@@5:	inc	si
	jmp	@@2
@@6:	call	poscoord
	call	gotorowcol
@@7:	mov	byte ptr linkflag, 0
	nop
	pop	si
	pop	di
	pop	bp
	pop	dx
	pop	cx
	ret
; Ctrl-PgDn: to the last line
gotoend:	push	ax
@@1:	mov	ax, K_PGDN
	call	keyhandler
	mov	ax, word ptr lastline
	cmp	word ptr currow, ax
	jne	@@1
	pop	ax
	ret
; Ctrl-PgUp: to the first line
gototop:	xor	ax, ax
	mov	word ptr topline, ax
	mov	word ptr leftcol, ax
	mov	word ptr currow, ax
	mov	word ptr curcol, ax
	mov	ax, offset text
	mov	word ptr topptr, ax
	mov	word ptr curptr, ax
	ret

; the procedure for the key in AX, through the key tables
keyhandler:	push	ax
	push	ax
	push	cx
	push	di
	push	bp
	mov	bp, sp
	mov	di, offset keys
	mov	cx, KEYS_KNOWN
	repne scasw
	cmp	ax, K_CTRLP
	je	@@1
	mov	byte ptr marking, ch
	cmp	al, K_MARK
	jne	@@1
	inc	byte ptr marking
@@1:	mov	ax, word ptr [di+keyproc-keys-2]
	mov	word ptr [bp+8], ax
	pop	bp
	pop	di
	pop	cx
	pop	ax
	ret

; Ctrl-P: pastes the topic's example (or the marked block) into the
; program underneath, through newint16
paste:	push	bx
	push	cx
	push	dx
	push	si
	push	di
	cmp	byte ptr marking, 0
	jne	@@6
	cmp	byte ptr haspaste, 0
	je	@@9
	mov	word ptr markcol1, 0
	mov	word ptr markcol2, 999
	mov	si, offset text
	mov	bx, 0
@@1:	lodsb
	cmp	al, T_PASTE
	je	@@2
	or	al, al
	jne	@@1
	inc	bx
	jmp	@@1
@@2:	mov	word ptr markrow1, bx
@@3:	lodsb
	cmp	al, T_PASTEEND
	jne	@@4
	mov	word ptr markrow2, bx
@@4:	or	al, al
	jne	@@5
	inc	bx
@@5:	cmp	si, word ptr textend
	jb	@@3
@@6:	mov	ax, word ptr markcol1
	mov	word ptr pastecol, ax
	mov	ax, word ptr markrow1
	mov	word ptr pasterow, ax
	xchg	ax, cx
	mov	si, offset text
	jcxz	@@8
@@7:	lodsb
	or	al, al
	jne	@@7
	loop	@@7
@@8:	mov	word ptr pasteptr, si
	inc	byte ptr pasting
	mov	ax, K_ESC		; closes the window
	mov	byte ptr marking, 0
@@9:	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	ret

; the next character to paste; peekpaste leaves it, nextpaste takes it
peekpaste:	push	cx
	push	si
	xor	ax, ax
	mov	cx, word ptr pasterow
	cmp	cx, word ptr markrow2
	ja	@@2
	mov	si, word ptr pasteptr
	mov	cx, word ptr pastecol
	cmp	cx, word ptr markcol2
	ja	@@3
	inc	cx
@@1:	lodsb
	or	al, al
	je	@@3
	cmp	al, LF
	jb	@@1
	loop	@@1
@@2:	pop	si
	pop	cx
	ret
@@3:	mov	ax, K_ENTER
	jmp	@@2
nextpaste:	push	si		; takes it, moving to the next line after CR
	call	peekpaste
	or	al, al
	je	@@2
	inc	word ptr pastecol
	cmp	al, CR
	jne	@@2
	mov	si, word ptr markcol1
	mov	word ptr pastecol, si
	inc	word ptr pasterow
	mov	si, word ptr pasteptr
@@1:	lodsb
	or	al, al
	jne	@@1
	mov	word ptr pasteptr, si
	mov	al, CR
@@2:	pop	si
	ret

; typing a word in the index moves to the first entry that starts with it
typesearch:	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	bp
	cmp	word ptr vgetchar+1, offset tgetchar - offset vfindlink
	je	@@7
	cmp	ax, K_BACKSPACE
	jne	@@1
	cmp	word ptr wordlen, 0
	je	@@1
	dec	word ptr wordlen
	jmp	short @@2
@@1:	mov	di, offset wordchars
	mov	cx, 19		; wordchars and wordchars2
	call	isalnum
	jb	@@7
	cmp	word ptr wordlen, WORDMAX
	je	@@7
	mov	di, word ptr wordlen
	mov	byte ptr [di+searchword], al
	inc	word ptr wordlen
@@2:	mov	bx, offset textbuf
	mov	ax, word ptr textlen
	mov	word ptr readpos, ax
	xor	dx, dx
@@3:	inc	bx
	dec	word ptr readpos
	je	@@6
	cmp	byte ptr [bx], 0
	jne	@@3
@@4:	inc	dx
	inc	bx
	dec	word ptr readpos
	je	@@6
	cmp	byte ptr [bx], 0
	je	@@4
	mov	si, bx
	mov	di, offset searchword
	mov	cx, word ptr wordlen
@@5:	lodsb
	and	al, 5Fh
	push	bx
	mov	bl, byte ptr [di]
	and	bl, 5Fh
	cmp	al, bl
	pop	bx
	jne	@@3
	inc	di
	loop	@@5
	mov	cx, word ptr wordlen
	dec	cx
	call	gotorowcol
	xor	ax, ax
@@6:	pop	bp
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	ret
@@7:	mov	word ptr wordlen, 0
	jmp	@@6

; marking a block: where the cursor was before the last key, and the two ends of the block, one of
; which moves with the cursor (row, column)
mark	dw	0, 0
markend1	db	0, 0, 0, 0
markend2	db	0, 0, 0, 0

; the viewer: draws and handles keys until Esc
viewer:	call	drawframe
@@1:	call	drawtext
	cmp	byte ptr marking, 0
	jne	@@2
	mov	ax, word ptr currow
	mov	word ptr markend1, ax
	mov	word ptr markend2, ax
	mov	ax, word ptr curcol
	mov	word ptr markend1+2, ax
	mov	word ptr markend2+2, ax
@@2:	mov	ax, word ptr currow
	mov	word ptr mark, ax
	mov	ax, word ptr curcol
	mov	word ptr mark+2, ax
	call	getkey
	call	typesearch
	call	keyhandler
	cmp	ax, K_ESC
	je	@@4
	cmp	byte ptr marking, 0
	je	@@1
	mov	bx, offset markend1
	mov	ax, word ptr mark
	cmp	word ptr markend2, ax
	jne	@@3
	mov	ax, word ptr mark+2
	cmp	word ptr markend2+2, ax
	jne	@@3
	mov	bx, offset markend2
@@3:	mov	ax, word ptr currow
	mov	word ptr [bx], ax
	mov	ax, word ptr curcol
	mov	word ptr [bx+2], ax
	call	@@5
	jmp	@@1
@@4:	ret
@@5:	mov	ax, word ptr markend1
	mov	bx, word ptr markend2
	mov	cx, word ptr markend1+2
	mov	dx, word ptr markend2+2
	cmp	ax, bx
	jle	@@6
	xchg	ax, bx
@@6:	cmp	cx, dx
	jle	@@7
	xchg	cx, dx
@@7:	mov	word ptr markrow1, ax
	mov	word ptr markrow2, bx
	mov	word ptr markcol1, cx
	mov	word ptr markcol2, dx
	ret
drawy	dw	0
drawx	db	0, 0

; the drawing position
drawstart:	push	word ptr topptr
	pop	word ptr drawptr
	push	word ptr topline
	pop	word ptr drawy
	mov	word ptr drawx, 0
	ret
; moves drawptr to the next line
drawline:	push	bx
	mov	bx, word ptr drawptr
	dec	bx
@@1:	inc	bx
	cmp	byte ptr [bx], 0
	jne	@@1
	inc	bx
	mov	word ptr drawptr, bx
	mov	word ptr drawx, 0
	inc	word ptr drawy
	pop	bx
	ret

; SI to the next or previous line of the text
nextline:	push	ax
	push	si
@@1:	lodsb
	or	al, al
	jne	@@1
	cmp	si, word ptr textend
	je	@@2
	pop	ax
	pop	ax
	ret
@@2:	pop	si
	pop	ax
	ret
prevline:	cmp	si, offset text		; SI to the start of the line before
	je	@@2
	push	ax
	std
	dec	si
	dec	si
@@1:	lodsb
	or	al, al
	jne	@@1
	inc	si
	inc	si
	cld
	pop	ax
@@2:	ret

; moves the cursor to column CX, row DX
gotorowcol:	cmp	cx, word ptr curcol
	je	@@2
	jg	@@1
	call	colleft
	jmp	gotorowcol
@@1:	call	colright
	jmp	gotorowcol
@@2:	or	dx, dx
	jns	@@3
	xor	dx, dx
@@3:	cmp	dx, word ptr lastline
	jle	gotorow
	mov	dx, word ptr lastline
gotorow:	cmp	dx, word ptr currow		; the row in DX
gotorow2:	je	@@2		; (the row loop)
	jg	@@1
	call	lineup
	jmp	gotorow
@@1:	call	linedown
	jmp	gotorow
@@2:	ret

; inside a link while drawing, and the attribute
inlink	db	0
curattr	db	0

; the next character to draw, with its attribute: index (igetchar), topic (tgetchar)
igetchar:	push	si
	mov	si, word ptr drawptr
	lodsb
	or	al, al
	je	@@2
	inc	word ptr drawptr
	mov	ah, byte ptr curattr
	test	al, INDEXMARK
	je	@@4
	and	al, not INDEXMARK
	xor	byte ptr inlink, 1
	je	@@5
	cmp	si, word ptr curlink
	je	@@1
	mov	ah, byte ptr linkattr
	jmp	short @@3
@@1:	mov	ah, byte ptr curlinkattr
	jmp	short @@3
@@2:	mov	ah, byte ptr textattr
@@3:	mov	byte ptr curattr, ah
@@4:	pop	si
	ret
@@5:	push	ax
	mov	al, byte ptr textattr
	mov	byte ptr curattr, al
	pop	ax
	jmp	@@4
; the next character of a topic, in the marked block's colour when inside it. The codes T_...
; change the colour and are not shown
tgetchar:	push	si
	mov	si, word ptr drawptr
	lodsb
	or	al, al
	jne	@@1
	mov	ah, byte ptr textattr
	mov	al, ' '
	jmp	short @@2
@@1:	call	@@4
@@2:	cmp	byte ptr marking, 0
	je	@@3
	mov	si, word ptr drawx
	cmp	si, word ptr markcol1
	jb	@@3
	cmp	si, word ptr markcol2
	ja	@@3
	mov	si, word ptr drawy
	cmp	si, word ptr markrow1
	jb	@@3
	cmp	si, word ptr markrow2
	ja	@@3
	mov	ah, byte ptr markattr
@@3:	inc	word ptr drawx
	pop	si
	ret
@@4:	push	si
	mov	si, word ptr drawptr
tattr:	inc	word ptr drawptr		; skip control codes, setting curattr
	lodsb
	or	al, al
	je	tattrend
	mov	ah, byte ptr curattr
	cmp	al, T_LINK
	jne	tattrcode
	mov	al, byte ptr curlinkattr
tattrlink:	cmp	si, word ptr curlink		; a link: its colour
	je	tattrset
	mov	al, byte ptr linkattr
	jmp	short tattrset
tattrcode:	cmp	al, T_LINKEND
	je	@@1
	cmp	al, T_PASTE
	je	tattrexample
	cmp	al, T_PASTEEND
	jne	tattrdone
@@1:	mov	al, byte ptr textattr
	jmp	short tattrset
tattrend:	mov	ah, byte ptr textattr		; the end of the line
	mov	byte ptr curattr, ah
	dec	word ptr drawptr
tattrdone:	pop	si		; done
	ret
tattrexample:	mov	al, byte ptr exampleattr		; an example
tattrset:	mov	byte ptr curattr, al		; the colour for what follows
	jmp	tattr

; expands a topic's compressed text: nibbles, with codes for runs and
; for the most common characters
nibflag	db	0
; AL = the next nibble at SI, the low one first
getnibble:	xor	byte ptr nibflag, 1
	je	@@1
	mov	al, byte ptr [si]
	and	al, 0Fh
	ret
@@1:	lodsb
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	ret
linkflag	db	0
exampleflag	db	0
; expands the record at SI into DI: nibble 0-0Dh is one of nibchars, 0Eh n repeats the next
; character n+2 times, 0Fh lo hi is the byte hi*16+lo, and byte 1 ends it
expand:	push	ax
	push	bx
	push	cx
	mov	byte ptr nibflag, 0
	mov	bx, offset nibchars
@@1:	mov	cx, 1
@@2:	call	getnibble
	cmp	al, 0Fh
	jne	@@3
	call	getnibble
	mov	ah, al
	call	getnibble
	shl	al, 1
	shl	al, 1
	shl	al, 1
	shl	al, 1
	or	al, ah
	cmp	al, 1
	je	@@9
	cmp	al, T_PASTE
	jne	@@5
	mov	byte ptr haspaste, al
	add	al, byte ptr exampleflag
	xor	byte ptr exampleflag, 1
	jmp	short @@5
@@3:	cmp	al, 0Eh
	jne	@@4
	call	getnibble
	mov	cl, al
	inc	cx
	inc	cx
	jmp	@@2
@@4:	xlat
@@5:	or	al, al
	jne	@@7
	cmp	byte ptr exampleflag, 0
	je	@@8
@@6:	jcxz	@@1
	mov	al, T_PASTEEND
	stosb
	mov	al, 0
	stosb
	mov	al, T_PASTE
	stosb
	dec	cx
	jmp	@@6
@@7:	cmp	al, T_LINK
	jne	@@8
	add	al, byte ptr linkflag
	xor	byte ptr linkflag, 1
@@8:	rep stosb
	jmp	@@1
@@9:	pop	cx
	pop	bx
	pop	ax
	ret

; the link on the cursor's line at or after the cursor
ifindlink:	push	ax
	push	cx
	xor	ax, ax
	mov	word ptr curlink, ax
	mov	si, word ptr curptr
	mov	cx, word ptr curcol
@@1:	lodsb
	or	al, al
	je	@@4
	test	al, INDEXMARK
	je	@@3
	xor	byte ptr linkflag, 1
	je	@@2
	mov	word ptr curlink, si
	jmp	short @@3
@@2:	jcxz	@@4
	xor	ax, ax
	mov	word ptr curlink, ax
@@3:	dec	cx
	jns	@@1
@@4:	mov	byte ptr linkflag, 0
	dec	si
	pop	cx
	pop	ax
	ret
; in a topic: SI = the cursor's place, curlink = the link it is on
tfindlink:	push	ax
	push	cx
	mov	si, word ptr curptr
tfindlink2:	mov	cx, word ptr curcol		; from SI: links before the cursor column
@@1:	xor	ax, ax
	mov	word ptr curlink, ax
@@2:	lodsb
	cmp	byte ptr marking, 0
	jne	@@4
	or	al, al
	je	@@4
	cmp	al, T_LINK
	jne	@@3
	mov	word ptr curlink, si
	jmp	@@2
@@3:	cmp	al, T_LINKEND
	je	@@1
	dec	cx
	jns	@@2
@@4:	dec	si
	pop	cx
	pop	ax
	ret

; reads the topic, or index entry, whose number is in AX
gototopic:	push	si
	mov	si, offset showtopic
	jmp	short gotoentry
gotoindex:	push	si		; index entry: the record is read, not shown
	mov	si, offset readtopic
gotoentry:	push	bx		; the topic table has 3 bytes an entry
	push	cx
	push	dx
	or	ax, ax
	je	@@2
	mov	dx, word ptr topicbase
	mov	cx, word ptr topicbase+2
	mov	bx, 3
@@1:	add	dx, ax
	adc	cx, 0
	dec	bx
	jne	@@1
	call	fseek
	mov	cx, 3
	mov	dx, offset readpos
	call	fread
	mov	dx, word ptr readpos
	mov	cx, word ptr readpos+2
	call	fseek
	call	si
@@2:	pop	si
	pop	dx
	pop	cx
	pop	bx
	ret

; Enter or space: follows the link under the cursor
follow:	cmp	word ptr curlink, 0
	je	@@4
	mov	byte ptr pushhist, 1
	push	ax
	push	bx
	push	si
	mov	si, offset text
	mov	bx, offset LINKS
	cmp	word ptr vgetchar+1, offset tgetchar - offset vfindlink
	je	@@2
@@1:	lodsb
	cmp	si, word ptr curlink
	je	@@3
	test	al, INDEXMARK
	je	@@1
	inc	bx
	jmp	@@1
@@2:	lodsb
	cmp	si, word ptr curlink
	je	@@3
	cmp	al, T_LINKEND
	jne	@@2
	inc	bx
	inc	bx
	jmp	@@2
@@3:	pop	si
	mov	ax, word ptr [bx]
	pop	bx
	call	gototopic
	pop	ax
@@4:	ret

; counts the text's lines
countlines:	push	ax
	push	cx
	push	di
	mov	word ptr lastline, 0FFFFh
	mov	di, offset text
	mov	al, 0
@@1:	mov	cl, 0FFh
	repne scasb
	inc	word ptr lastline
	cmp	di, word ptr textend
	jb	@@1
	pop	di
	pop	cx
	pop	ax
	ret

; looks up the word under the cursor; shows the contents if it is not found
lookup:	call	showindex2
	call	readline
@@1:	call	getword
	cmp	byte ptr searchword, 0
	je	showcontents
	cmp	byte ptr searchword+1, 0
	je	@@1
	call	findindex
	or	ax, ax
	je	@@1
	inc	byte ptr pushhist
	jmp	gototopic

; F1: the contents
showcontents:	push	cx
	push	dx
	mov	dx, word ptr contents
	mov	cx, word ptr contents+2
	call	fseek
	mov	byte ptr pushhist, 1
	pop	dx
	pop	cx

; shows the topic at the file position: the topic jumps, the text, its links
showtopic:	push	ax
	push	bx
	push	cx
	push	di
	mov	word ptr vgetchar+1, offset tgetchar - offset vfindlink
	mov	word ptr vfindlink+1, offset tfindlink - offset vnextlink
	mov	word ptr vprevlink+1, offset tprevlink - offset indexpos
	mov	word ptr vnextlink+1, offset tnextlink - offset vprevlink
	mov	byte ptr haspaste, 0
	mov	ax, DOS_SEEK*256+1
	mov	bx, word ptr helpfile
	xor	cx, cx
	mov	dx, cx
	int	21h
	mov	cx, dx
	xchg	ax, dx
	call	savehist
	call	gototop
	mov	word ptr drawptr, offset text
	mov	word ptr ds:[LINKTOP], offset LINKS
	call	readtopic
	mov	di, word ptr textend
	xor	ax, ax
	mov	cx, 8
	rep stosw
	mov	ax, offset text
	mov	word ptr drawptr, ax
	call	countlines
	pop	di
	pop	cx
	pop	bx
	pop	ax
	ret

; reads the record into the top of the text buffer (it ends at TEXTMAX); SI = its start
readtable:	push	ax
	push	bx
	push	cx
	push	dx
	call	readrec
	mov	dx, offset TEXTMAX
	mov	cx, word ptr reclen
	sub	dx, cx
	mov	si, dx
	call	fread
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; reads a topic's text and its link table
readtopic:	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	call	readtable
	xor	ax, ax
	mov	word ptr reclinks, ax
	call	readrec
	cmp	byte ptr rec, R_LINKS
	jne	@@1
	mov	cx, 6
	mov	dx, offset rechdr
	call	fread
	mov	cx, word ptr reclinks2
	add	cx, cx
	mov	dx, word ptr ds:[LINKTOP]
	add	word ptr ds:[LINKTOP], cx
	call	fread
@@1:	mov	di, word ptr drawptr
	call	expand
	mov	word ptr drawptr, di
	mov	word ptr textend, di
	mov	word ptr textlen, di
	sub	word ptr textlen, offset text
	mov	ax, word ptr reclinks
	call	gotoindex
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; Shift-F1: the index
showindex:	mov	byte ptr pushhist, 1
showindex2:	push	ax		; the index without a history entry
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	push	bp
	mov	word ptr vgetchar+1, offset igetchar - offset vfindlink
	mov	word ptr vfindlink+1, offset ifindlink - offset vnextlink
	mov	word ptr vprevlink+1, offset iprevlink - offset indexpos
	mov	word ptr vnextlink+1, offset inextlink - offset vprevlink
	xor	dx, dx
	mov	cx, dx
	call	savehist
	mov	byte ptr haspaste, cl
	mov	dx, word ptr indexpos
	mov	cx, word ptr indexpos+2
	call	fseek
	call	readtable
	call	gototop
	mov	bp, offset LINKS
	lodsw
	xchg	ax, dx
	mov	bx, si
	mov	di, offset text
@@1:	mov	cl, byte ptr [bx]
	mov	ch, 0
	shr	cl, 1
	shr	cl, 1
	shr	cl, 1
	shr	cl, 1
	shr	cl, 1
	or	cl, cl
	jne	@@3
	mov	al, byte ptr [bx+1]
	xor	al, byte ptr [si]
	cmp	al, 0A0h
	je	@@2
	mov	al, 0
	stosb
@@2:	push	di
	jmp	short @@4
@@3:	push	di
	rep movsb
	and	byte ptr [di-1], not INDEXMARK
@@4:	mov	cl, byte ptr [bx]
	inc	bx
	and	cl, 1Fh
@@5:	mov	al, byte ptr [bx]
	inc	bx
	stosb
	loop	@@5
	pop	si
	or	byte ptr [si], INDEXMARK
	dec	di
	cmp	si, di
	jne	@@6
	inc	di
	mov	byte ptr [di], ' '
@@6:	or	byte ptr [di], INDEXMARK
	inc	di
	mov	al, 0
	stosb
	mov	ax, word ptr [bx]
	inc	bx
	inc	bx
	mov	word ptr ds:[bp], ax
	inc	bp
	inc	bp
	dec	dx
	jne	@@1
	mov	word ptr textend, di
	mov	word ptr textlen, di
	sub	word ptr textlen, offset text
	xor	ax, ax
	mov	cx, 8
	rep stosw
	call	countlines
	pop	bp
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; reads a record header; then the file routines (DOS calls on helpfile)
readrec:	push	cx
	push	dx
	mov	dx, offset rec
	mov	cx, RECHDRLEN
	call	fread
	pop	dx
	pop	cx
	ret
fread:	push	ax		; reads CX bytes to DX
	mov	ah, DOS_READ
fdos:	push	bx		; the DOS call on helpfile
	mov	bx, word ptr helpfile
	int	21h
	pop	bx
	pop	ax
	ret
fseek:	push	ax		; to CX:DX from the start
	mov	ax, DOS_SEEK*256
	jmp	fdos
fseekcur:	push	ax		; CX:DX on from here
	mov	ax, DOS_SEEK*256+1
	jmp	fdos
fopen:	push	ax		; opens the file named at DX
	mov	ax, DOS_OPEN*256
	int	21h
	mov	word ptr helpfile, ax
	pop	ax
	ret
fclose:	push	ax		; closes helpfile
	mov	ah, DOS_CLOSE
	jmp	fdos

; popped up: opens the help file, hooks INT 9, saves the screen, runs the
; viewer and puts everything back
popup_main:	cld
	mov	di, offset history
	mov	cx, 20
@@1:	mov	ax, word ptr contents
	stosw
	mov	ax, word ptr contents+2
	stosw
	loop	@@1
	mov	byte ptr pushhist, cl
	mov	byte ptr textbuf, cl
	mov	dx, offset helpname
	call	fopen
	jb	beep
	push	es
	mov	ax, DOS_GET_VECTOR*256+9
	int	21h
	mov	word ptr oldint09, bx
	mov	word ptr oldint09+2, es
	pop	es
	mov	ax, DOS_SET_VECTOR*256+9
	mov	dx, offset newint09
	int	21h
	call	savescreen
	mov	al, byte ptr textattr
	mov	byte ptr curattr, al
	call	lookup
	call	viewer
	call	restscreen
	push	ds
	mov	ax, DOS_SET_VECTOR*256+9
	mov	dx, word ptr oldint09
	mov	ds, word ptr oldint09+2
	int	21h
	pop	ds
	jmp	fclose
; TesSeRact's background routine: THELP has none
tsrdone:	ret

; beeps (the help file could not be opened)
beep:	mov	ax, 0E07h		; writes the bell character
	xor	bx, bx
	int	10h
	ret

; hooks (CX 0) or unhooks INT 16h, for pasting
tsrsetup:	xchg	ax, cx
	jcxz	@@1
	push	ds
	mov	ax, DOS_SET_VECTOR*256+16h
	mov	dx, word ptr oldint16
	mov	ds, word ptr oldint16+2
	int	21h
	pop	ds
	ret
@@1:	mov	ax, DOS_GET_VECTOR*256+16h
	int	21h
	mov	word ptr oldint16, bx
	mov	word ptr oldint16+2, es
	mov	ax, DOS_SET_VECTOR*256+16h
	mov	dx, offset newint16
	int	21h
	ret

; INT 16h while pasting: hands out the paste text as keystrokes
newint16:	sti
	push	bx
	push	cx
	push	dx
	push	bp
	push	si
	push	di
	push	ds
	push	es
	push	ax
	push	cs
	pop	ds
	push	cs
	pop	es
	cld
	cmp	byte ptr pasting, 0
	je	@@2
	cmp	ah, 0
	je	@@3
	cmp	ah, 1
	je	@@4
	cmp	ah, 10h
	je	@@3
	cmp	ah, 11h
	je	@@4
	jmp	short @@2
@@1:	mov	byte ptr pasting, 0
@@2:	pop	ax
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	pop	dx
	pop	cx
	pop	bx
	jmp	dword ptr cs:oldint16
@@3:	call	nextpaste
	or	al, al
	je	@@1
	jmp	short @@5
@@4:	call	peekpaste
	or	al, al
	je	@@1
	mov	bx, sp
	and	byte ptr ss:[bx+16h], 0BFh	; ZF off in the caller's flags: a key is ready
@@5:	pop	bx
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	bp
	pop	dx
	pop	cx
	pop	bx
	iret

; INT 9 while popped up: Shift with a cursor key becomes a marking key
newint09:	push	ax
	push	cx
	push	di
	push	ds
	push	es
	push	cs
	pop	ds
	mov	ax, 40h
	mov	es, ax
	mov	ax, word ptr es:kbtail
	mov	word ptr ds:[KBSAVE], ax
	in	al, 60h
	mov	ah, byte ptr es:kbflag
	push	ax
	xor	ah, ah
	pushf
	call	dword ptr oldint09
	sti
	pop	ax
	test	al, 80h
	jne	@@6
	mov	di, offset shiftkeys
	mov	cx, 8
@@1:	cmp	al, byte ptr [di+1]
	jne	@@2
	test	byte ptr [di], ah
	jne	@@3
@@2:	inc	di
	inc	di
	loop	@@1
	jmp	short @@6
@@3:	mov	ax, word ptr [di+shiftcodes-shiftkeys]
	mov	di, word ptr ds:[KBSAVE]
	cmp	di, word ptr es:kbtail
	jne	@@5
	mov	cx, di
	inc	di
	inc	di
	cmp	di, offset kbend
	jne	@@4
	mov	di, offset kbbuf
@@4:	cmp	di, word ptr es:kbhead
	je	@@6
	mov	word ptr es:kbtail, di
	mov	di, cx
@@5:	mov	word ptr es:[di], ax
@@6:	pop	es
	pop	ds
	pop	di
	pop	cx
	pop	ax
	iret

; Alt-F1: back to the previous topic
goback:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	mov	si, offset history+4
	mov	di, offset history
	mov	cx, 80
	rep movsb
	mov	dx, word ptr history
	mov	ax, word ptr history+2
	mov	cx, ax
	or	ax, dx
	je	@@1
	call	fseek
	call	showtopic
	jmp	short @@2
@@1:	call	showindex2
@@2:	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; pushes the current topic onto the history
savehist:	cmp	byte ptr pushhist, 0
	je	@@1
	push	si
	push	di
	push	cx
	std
	mov	di, offset history+79	; the last byte
	mov	si, offset history+79-4
	mov	cx, 80-4
	rep movsb
	cld
	mov	byte ptr pushhist, cl
	pop	cx
	mov	word ptr history, dx
	mov	word ptr history+2, cx
	pop	di
	pop	si
@@1:	ret

; THELP's options. /W writes them back into THELP.COM from hotkey on
tsrid	db	'THELP2.0'
tsrnum	db	0, 0

; the hot key: shift state and scan code (/K); 4Ch is keypad 5
hotkey	db	KP5_SC, 0
snowcheck	db	0
casesens	db	1
wide	db	0
swapped	db	0

; the colours, each a colour and a monochrome attribute (/C): frame, text,
; link, link under the cursor, example, marked block
frameattr	db	30h, 7
textattr	db	30h, 7
linkattr	db	3Eh, 71h
curlinkattr	db	1Eh, 70h
exampleattr	db	31h, 2Fh
markattr	db	70h, 71h

; the help file (/F)
helpname	db	'C:\BORLANDC\BIN\TCHELP.TCH', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0

; from here on the transient part's data, which the resident part reuses as
; buffers
linebuf	db	0, 0
hdrcontents	db	7 dup (0)
installed	db	0
quiet	db	0
saveopts	db	0
progname	db	'THELP.COM', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
textbuf	db	0

; the text of the current topic or index runs from here up to TEXTMAX
text	db	0
idblock	db	'$*$*$*', 1, 0Fh, 0, 2, 'THELP', 0, '2.0  '
sigword	db	'TURBO'
sigrest	db	'$*$* &&&&$*$', 0, 0
hdrbuf	db	14 dup (0)

; messages
banner	db	'Turbo Help  Version 2.0   Copyright (c) 1991 Borland International.'
	db	CR, LF, LF, '$'
msgindex	db	'Index too large for THelp', CR, LF, '$'
msgactivate	db	'To activate THelp, Press 5 on the numeric keypad.', CR, LF
	db	'$'
msgunloaded	db	'THelp has been unloaded.', CR, LF, '$'
msgcantunload	db	'Cannot unload until TSRs loaded after THelp are removed.', CR
	db	LF, '$'
msgloaded	db	'THelp already installed.', CR, LF, '$'
msgsaved	db	'Options saved in THELP.COM.', CR, LF, '$'
msgcantopen	db	'Cannot open $'
msginvalid	db	'Invalid help file.', CR, LF, '$'
msgauthor	db	'Written by David Stafford', CR, LF, '$'
msgoption	db	'Unrecognized option.', CR, LF, LF

; /H
usage	db	'USAGE:', 9, 'THELP [options]', CR, LF, LF, '/C#xx', 9, 'Select color: #=color number, xx=hex color value'
	db	CR, LF, '/Fname', 9, 'Full pathname of help file', CR, LF
	db	'/H,/?', 9, 'Display this help screen', CR, LF, '/Kxxyy', 9
	db	'Hotkey: xx=shift state, yy=scan code', CR, LF, '/S+-', 9, 'Snow checking for video switch (default=S'
snowdefault	db	'-)', CR, LF, '/U', 9, 'Remove THELP from memory', CR
	db	LF, '/W', 9, 'Write Options to THELP.COM and exit', CR, LF
	db	'/D', 9, 'Increase THELP Display Width', CR, LF, '$'

; the command line
options:	mov	al, '-'
	cmp	byte ptr snowcheck, 0
	je	@@1
	mov	al, '+'
@@1:	mov	byte ptr snowdefault, al
	mov	si, PSPCMDLEN+1
	mov	ch, 0
	mov	cl, byte ptr ds:[PSPCMDLEN]
	jcxz	@@13
@@2:	lodsb
	cmp	al, '/'
	jbe	@@12
	call	upcase
	cmp	al, 'H'
	jne	@@3
	dec	byte ptr quiet
	mov	ah, DOS_PRINT
	mov	dx, offset usage
	int	21h
	jmp	short @@12
@@3:	cmp	al, 'D'
	jne	@@4
	mov	byte ptr wide, 1
	jmp	short @@12
@@4:	cmp	al, 'U'
	jne	@@5
	call	unload
	jmp	short @@12
@@5:	cmp	al, 'W'
	jne	@@6
	inc	byte ptr saveopts
	dec	byte ptr quiet
	jmp	short @@12
@@6:	cmp	al, 'F'
	jne	@@9
	mov	di, offset helpname
@@7:	dec	cx
	jcxz	@@8
	lodsb
	stosb
	cmp	al, ' '
	jne	@@7
	dec	di
@@8:	mov	byte ptr [di], 0
	jmp	short @@12
@@9:	cmp	al, 'K'
	jne	@@10
	mov	bx, 4
	sub	cx, bx
	jb	@@14
	call	@@17
	jmp	short @@12
@@10:	cmp	al, 'C'
	jne	@@11
	sub	cx, 3
	jb	@@14
	call	@@18
	jmp	short @@12
@@11:	cmp	al, 'S'
	jne	@@14
	lodsb
	sub	al, '-'
	mov	byte ptr snowcheck, al
	dec	cx
@@12:	dec	cx
	jg	@@2
@@13:	ret
@@14:	dec	byte ptr quiet
	mov	ah, DOS_PRINT
	mov	dx, offset msgoption
	cmp	al, 'I'
	jne	@@15
	mov	dx, offset msgauthor
@@15:	int	21h
	ret
@@16:	lodsb
	and	al, 4Fh
	aam	41h
	aad	0Ah
	shl	dx, 1
	shl	dx, 1
	shl	dx, 1
	shl	dx, 1
	or	dl, al
	ret
@@17:	call	@@16
	dec	bx
	jne	@@17
	mov	word ptr hotkey, dx
	ret
@@18:	call	@@16
	mov	bx, offset frameattr
	add	bx, ax
	call	@@16
	call	@@16
	mov	byte ptr [bx], dl
	ret

; /W: writes the options into THELP.COM
writeopts:	mov	dx, offset progname
	mov	ax, DOS_OPEN*256+1
	int	21h
	jb	@@1
	mov	word ptr helpfile, ax
	xor	cx, cx
	mov	dx, offset hotkey-100h	; its place in the file
	call	fseek
	mov	ah, DOS_WRITE
	mov	bx, word ptr helpfile
	mov	cx, helpname+80-hotkey
	mov	dx, offset hotkey
	int	21h
	call	fclose
	mov	ah, DOS_PRINT
	mov	dx, offset msgsaved
	int	21h
	ret
@@1:	mov	di, offset progname
cantopen:	push	di		; 'Cannot open ' and the name at DI
	mov	cl, 0FFh
	mov	al, 0
	repne scasb
	mov	byte ptr [di], '$'
	mov	ah, DOS_PRINT
	mov	dx, offset msgcantopen
	int	21h
	pop	dx
	int	21h
	ret

; /U: unloads the resident copy through INT 2Fh
unload:	push	cx
	dec	byte ptr quiet
	cmp	byte ptr installed, 0
	je	@@4
	push	es
	mov	ax, DOS_GET_VECTOR*256+9
	int	21h
	mov	cx, HANDLERLEN
	xor	ax, ax
@@1:	xor	ax, word ptr es:[bx]
	add	ax, word ptr es:[bx]
	inc	bx
	loop	@@1
	pop	es
	cmp	ax, HANDLERSUM
	je	@@2
	mov	dx, offset msgcantunload
	jmp	short @@3
@@2:	mov	ax, TSR_MUX
	mov	bx, TSR_UNLOAD
	mov	cx, word ptr tsrnum
	int	2Fh
	mov	dx, offset msgunloaded
@@3:	mov	ah, DOS_PRINT
	int	21h
@@4:	pop	cx
	ret

; the program's own path, from the environment (DOS 3 and later)
getprogname:	mov	ah, DOS_VERSION
	int	21h
	cmp	al, 3
	jb	@@3
	push	ds
	mov	ds, word ptr ds:[PSPENV]
	xor	si, si
@@1:	lodsb
	or	al, al
	jne	@@1
	lodsb
	or	al, al
	jne	@@1
	lodsw
	mov	di, offset progname
@@2:	lodsb
	stosb
	or	al, al
	jne	@@2
	pop	ds
@@3:	ret
; skips the record just read (reclen bytes)
skiprec:	xor	cx, cx
	mov	dx, word ptr reclen
	jmp	fseekcur
; DX:AX = the file position
ftell:	mov	ax, DOS_SEEK*256+1
	mov	bx, word ptr helpfile
	xor	cx, cx
	mov	dx, cx
	int	21h
	ret

; checks the help file's signature
checksig:	mov	cx, 5
	mov	dx, offset hdrbuf
	call	fread
	jb	@@2
	mov	si, offset hdrbuf
	mov	di, offset sigword
	mov	cx, 5
	repe cmpsb
	jne	@@2
@@1:	mov	cx, 1
	call	fread
	jb	@@2
	cmp	byte ptr hdrbuf, CTRL_Z
	jne	@@1
	mov	cx, 0Fh
	call	fread
	jb	@@2
	mov	si, offset hdrbuf
	mov	di, offset sigrest
	mov	cx, 0Dh
	repe cmpsb
	jne	@@2
	lodsb
	cmp	al, 5
	je	@@3
	cmp	al, 33h
	je	@@3
@@2:	stc
	ret
@@3:	clc
	ret
; reads the position of the contents topic (topic hdrcontents of the topic table) into contents
readcontents:	mov	ax, word ptr hdrcontents
	mov	bx, 3
	mul	bx
	add	ax, word ptr topicbase
	adc	dx, word ptr topicbase+2
	mov	cx, dx
	xchg	ax, dx
	call	fseek
	mov	cx, 3
	mov	dx, offset contents
	jmp	fread
; reads the table header into filehdr; carry set unless its version is 2
readfilehdr:	mov	cx, 0Fh
	mov	dx, offset filehdr
	call	fread
	jb	@@1
	cmp	byte ptr filehdr, 2
	je	@@1
	stc
@@1:	ret

; opens the help file and finds its index, contents and tables
openhelp:	mov	dx, offset helpname
	call	fopen
	jae	@@1
	mov	di, offset helpname
	call	cantopen
	stc
	ret
@@1:	call	checksig
	jb	@@2
	call	readrec
	jb	@@2
	cmp	byte ptr rec, 0
	jne	@@3
	mov	cx, 9
	mov	dx, offset linebuf
	call	fread
	jb	@@4
	mov	al, byte ptr linebuf
	and	al, 4
	mov	byte ptr casesens, al
	call	readrec
@@2:	jb	@@4
	cmp	byte ptr rec, R_NIBBLES
	jne	@@4
	call	readfilehdr
	jb	@@4
	call	readrec
	jb	@@4
	cmp	byte ptr rec, R_TOPICS
@@3:	jne	@@4
	call	ftell
	add	ax, 2
	adc	dx, 0
	mov	word ptr topicbase, ax
	mov	word ptr topicbase+2, dx
	call	skiprec
	jb	@@4
	call	ftell
	mov	word ptr indexpos, ax
	mov	word ptr indexpos+2, dx
	call	readrec
	jb	@@4
	cmp	byte ptr rec, R_INDEX
	jne	@@4
	mov	ax, word ptr reclen
	cmp	ax, INDEXMAX
	jae	@@7
	sub	ax, 3
	call	readrec			; not a record: the first bytes of the index, its number of entries
	cmp	word ptr rec, ENTRYMAX
	mov	word ptr reclen, ax
	jae	@@7
	call	skiprec
	jb	@@4
	call	readrec
	jb	@@4
	cmp	byte ptr rec, R_TEXT
	je	@@6
@@4:	mov	dx, offset msginvalid
@@5:	call	fclose
	mov	ah, DOS_PRINT
	int	21h
	stc
	ret
@@6:	call	readcontents
	call	fclose
	clc
	ret
@@7:	mov	dx, offset msgindex
	jmp	@@5

; finds the CRT status port. Without snow checking, puts stosw in place of the calls of putchar
; and putchars (snow1 to snow7)
videosetup:	push	ds
	xor	ax, ax
	mov	ds, ax
	mov	ax, word ptr ds:[CRTPORT]
	pop	ds
	add	ax, 6
	mov	word ptr crtstatus, ax
	cmp	byte ptr snowcheck, 0
	jne	@@1
	mov	ax, 0ABF3h		; rep stosw, nop
	mov	word ptr snow2, ax
	mov	al, 90h
	mov	byte ptr snow2+2, al
	mov	al, 0ABh		; stosw
	mov	byte ptr snow1, al
	mov	byte ptr snow3, al
	mov	byte ptr snow4, al
	mov	byte ptr snow5, al
	mov	byte ptr snow6, al
	mov	byte ptr snow7, al
	mov	ax, 0E489h		; mov sp, sp: two bytes that do nothing
	mov	word ptr snow1+1, ax
	mov	word ptr snow3+1, ax
	mov	word ptr snow4+1, ax
	mov	word ptr snow5+1, ax
	mov	word ptr snow6+1, ax
	mov	word ptr snow7+1, ax
@@1:	ret

; THELP starts here
main:	mov	ah, DOS_PRINT
	mov	dx, offset banner
	int	21h
	call	getprogname
	mov	si, offset tsrid
	mov	di, offset tsrnum
	call	tsrcheck
	mov	byte ptr installed, al
	push	cs
	pop	es
	call	options
	call	videosetup
	cmp	byte ptr saveopts, 0
	je	@@1
	call	writeopts
@@1:	cmp	byte ptr quiet, 0
	jne	@@4
	cmp	byte ptr installed, 0
	je	@@2
	mov	ah, DOS_PRINT
	mov	dx, offset msgloaded
	int	21h
	ret
@@2:	mov	di, offset TSRSTACK
	mov	si, offset KBSAVE
	call	tsrstacks
	call	openhelp
	jb	@@4
	cmp	word ptr hotkey, KP5_SC
	jne	@@3
	mov	ah, DOS_PRINT
	mov	dx, offset msgactivate
	int	21h
@@3:	mov	ax, word ptr hotkey
	mov	bx, TF_TEXT_ONLY+TF_CAN_POP_UP
	mov	dx, offset RESEND
	call	tsrinstall
@@4:	ret
code	ends
	end
