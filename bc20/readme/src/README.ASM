; README.ASM: README.COM, Borland's viewer for README files (version 2.03).
;
;	README [file]
;
; Shows a text file, README in the current directory when none is named, a page at a time, with
; scrolling, searching and printing. The name may have wildcards: the files are shown one after
; the other. The file is read in blocks of up to 64K. F1 lists the keys.
;
; Registers: DS and ES are the program's own segment; BP is free.
;
; The tables and texts are at the end, after the code that uses them. TASM goes over a source
; once, so where it meets an unknown name it leaves room for the longest instruction and fills
; what is left with NOPs. The original has these NOPs, and this order of the source makes them;
; it is also why some constants are defined at the end.

	locals

CR		equ	13
LF		equ	10
TAB		equ	9
BELL		equ	7
CTRL_Z		equ	1Ah		; the end of the block, and of a text file
HIDDEN_LINE	equ	0Fh		; ^O: a line that begins with it is not shown
HELP_END	equ	0FFh

SCREEN_LINES	equ	23		; lines of text on the screen
BOTTOM_LINE	equ	25		; the bottom line's row, from 1
STATUS_WIDTH	equ	80		; the width of the top and bottom lines
MAX_LINE	equ	255		; the longest line shown
MAX_LEFT_COLUMN	equ	220
COLUMN_STEP	equ	20
TAB_WIDTH	equ	8
HELP_INDENT	equ	8
RULER_LINE	equ	0C2h		; the ruler's line character

FOREGROUND	equ	0Fh		; of a colour attribute
BACKGROUND	equ	70h
BACKGROUND_STEP	equ	10h

; OPTIONS
OPT_RETRACE	equ	1		; changed together with WAIT_RETRACE
OPT_RULER	equ	2		; a ruler as the top line
OPT_CLOSE_FILE	equ	4		; close the file between reads (nothing sets this)

; FLAGS
FL_END_OF_FILE	equ	1		; the last read found nothing
FL_WRAP		equ	4		; wrap long lines
FL_KEEP_HIGH_BIT equ	8		; do not strip the high bit
FL_PRINT	equ	10h		; print each line that is shown
FL_MONO		equ	20h		; a monochrome display
FL_FLUSH_KEYS	equ	40h		; throw typed-ahead keys away
FL_FINDING	equ	80h		; finding a text: show "Scanning"

FIND_ANY_CASE	equ	1		; FIND_FLAGS

SCAN_LEFT	equ	4Bh		; the scan code of the Left key

BIOS_DATA	equ	40h		; the BIOS data segment
BIOS_MODE	equ	49h
BIOS_COLUMNS	equ	4Ah
BIOS_CRT_PORT	equ	63h
MONO_MODE	equ	7
COLOR_VIDEO	equ	0B800h
MONO_VIDEO	equ	0B000h

BLOCK_SPARE	equ	20h
MAX_PARAGRAPHS	equ	0FFFh
NAME_SIZE	equ	13		; a file name with its 0
FILE_NAME_SIZE	equ	76
TIME_HOURS	equ	0F800h		; the fields of a DOS time
TIME_MINUTES	equ	7E0h

VIDEO_SET_CURSOR	equ	2	; INT 10h functions
VIDEO_SCROLL_UP	equ	6
VIDEO_SCROLL_DOWN	equ	7
VIDEO_READ_CELL	equ	8
VIDEO_GET_MODE	equ	0Fh
VIDEO_FONT	equ	11h
GET_FONT_INFO	equ	30h
VIDEO_GET_SHADOW	equ	0FEh	; DESQview and TopView: the real video buffer
KEY_READ	equ	0		; INT 16h functions
KEY_PEEK	equ	1
DOS_PUT_CHAR	equ	2		; INT 21h functions
DOS_PRINT	equ	9
DOS_READ_LINE	equ	0Ah
DOS_SET_DTA	equ	1Ah
DOS_SET_DATE	equ	2Bh
DOS_VERSION	equ	30h
DOS_OPEN	equ	3Dh
DOS_CLOSE	equ	3Eh
DOS_READ	equ	3Fh
DOS_WRITE	equ	40h
DOS_SEEK	equ	42h
DOS_ALLOCATE	equ	48h
DOS_FREE	equ	49h
DOS_RESIZE	equ	4Ah
DOS_FIND_FIRST	equ	4Eh
DOS_FIND_NEXT	equ	4Fh
DOS_FILE_TIME	equ	57h
PRINTER_HANDLE	equ	4

; What DOS's find functions leave in the disk transfer area
FIND_DATA	struc
	db	21 dup (?)		; DOS's own
DTA_ATTRIBUTES	db	?
DTA_TIME	dw	?
DTA_DATE	dw	?
DTA_SIZE	dd	?
DTA_NAME	db	13 dup (?)
	db	5 dup (?)
FIND_DATA	ends

CODE	segment byte public 'CODE'
	assume	cs:CODE, ds:CODE, es:CODE, ss:CODE

	org	80h
COMMAND_TAIL	label	byte		; the PSP's command tail: a length byte, then the text

	org	100h
START:
	mov	sp, offset STACK_TOP
	push	ds			; a far return to the PSP's INT 20h ends the program
	sub	ax, ax
	push	ax
	mov	EXIT_SP, sp
	mov	ah, DOS_VERSION
	int	21h
	cmp	al, 2			; DOS 2 or later
	jae	@@1
	mov	dx, offset WRONG_DOS
	jmp	FAIL
@@1:
	call	INIT_STATUS_LINE
	call	READ_COMMAND_LINE
	call	FIND_FILE
	call	GET_MEMORY
	jmp	SETUP_SCREEN

; ---- settings, which "S" (KEY_SAVE) writes back into README.COM ----

SETTINGS	label	byte
STATUS_ATTR	db	70h		; colours of the top and bottom lines
PAGE_AND_ATTR	db	0		; the display page; read with TEXT_ATTR as one word, for BX
TEXT_ATTR	db	30h		; colours of the text; read with DISPLAY_PAGE as one word
DISPLAY_PAGE	db	0
FOUND_ATTR	db	30h		; colours of a found line, and of control characters
DOS_ATTR	db	7		; the colours that were on the screen at the start
OPTIONS	db	0			; OPT_...
SETTINGS_END	label	byte

; ---- the state of the display ----

TEXT_POS	dw	0		; the next line to show, as an offset in the block in memory
LAST_POS	dw	0		; TEXT_POS when the screen was last filled
BLOCK_END	dw	0		; the end of the block; a ^Z stands there
LINE_STARTS	dw	SCREEN_LINES+2 dup (0)	; TEXT_POS of each line on the screen
SCREEN_COLUMNS	dw	0
VIDEO_SEGMENT	dw	0
CRT_STATUS	dw	0		; the CRT status port
STATUS_OFFSET	dw	0		; the bottom line's place in video memory (the 25th line)
WRAP_COLUMN	dw	0		; SCREEN_COLUMNS + 1
EXIT_SP	dw	0			; SP for the far return to DOS
NAME_START	dw	FILE_NAME	; two bytes before the name part of FILE_NAME
FILE_DATE	dw	0
FILE_TIME	dw	0
LINE_LENGTH	dw	0
CURSOR_ROW	db	2		; where the next line goes, from 1; read with CURSOR_COLUMN for DX
CURSOR_COLUMN	db	1
LINE_ATTR	db	2		; the next line's colours
BLOCK_NUMBER	db	0		; the next block to read
LEFT_COLUMN	dw	0		; the first column shown
UNUSED_WORD	dw	0
BLOCK_SEGMENT	dw	0
FILE_HANDLE	dw	0
PARAGRAPH	dw	10h		; a factor for MUL
BLOCK_SIZE	dw	0
LINE_FEEDS	db	1		; 1 when the line just read is complete
RETURNS	db	0			; the carriage returns in it
WAIT_RETRACE	db	1		; 1 to write only during retrace (a CGA shows snow otherwise)
FLAG_MARK	db	'*FLAG*'
FLAGS	db	FL_KEEP_HIGH_BIT	; FL_...
FIND_FLAGS	db	0		; 1 = FIND_ANY_CASE
STATUS_LINE	db	STATUS_WIDTH dup (' ')	; the bottom line
OPEN_ERRORS	dw	NO_FILE		; messages for DOS errors 2 to 5
	dw	NO_PATH
	dw	TOO_MANY_FILES
	dw	ACCESS_DENIED

; ---- the start, continued ----

; Notes the colours, the display page, the screen's width and where video memory is, puts up the
; top and bottom lines and goes on to SHOW_FILE.
SETUP_SCREEN:
	push	es
	mov	ah, VIDEO_READ_CELL
	sub	bx, bx
	int	10h
	mov	DOS_ATTR, ah
	mov	ah, VIDEO_GET_MODE
	int	10h
	mov	DISPLAY_PAGE, bh
	mov	PAGE_AND_ATTR, bh
	mov	ax, BIOS_DATA
	mov	es, ax
	mov	cx, es:[BIOS_COLUMNS]
	mov	SCREEN_COLUMNS, cx
	mov	WRAP_COLUMN, cx
	inc	WRAP_COLUMN
	mov	dx, es:[BIOS_CRT_PORT]
	add	dx, 6			; the status register is 6 past the index register
	mov	CRT_STATUS, dx
	mov	VIDEO_SEGMENT, COLOR_VIDEO
	cmp	byte ptr es:[BIOS_MODE], MONO_MODE
	jne	@@1
	mov	VIDEO_SEGMENT, MONO_VIDEO
	or	FLAGS, FL_MONO
	mov	WAIT_RETRACE, 0
@@1:
	push	bp
	sub	dl, dl
	sub	bh, bh
	mov	ax, VIDEO_FONT*256+GET_FONT_INFO
	int	10h
	or	dl, dl			; the EGA and VGA return the number of rows
	je	@@2
	mov	WAIT_RETRACE, 0
@@2:
	pop	bp
	mov	cx, 'DE'		; DESQview: "set the date" to DESQ
	mov	dx, 'SQ'
	mov	ax, DOS_SET_DATE*256+1
	int	21h			; gives FFh (invalid date) without DESQview
	cmp	al, 0FFh
	je	@@3
	mov	es, VIDEO_SEGMENT	; DESQview returns the window's own video buffer
	sub	di, di
	mov	ah, VIDEO_GET_SHADOW
	int	10h
	mov	VIDEO_SEGMENT, es
@@3:
	pop	es
	mov	ax, SCREEN_COLUMNS
	add	ax, ax
	mov	cx, SCREEN_LINES+1
	mul	cx
	mov	STATUS_OFFSET, ax
SHOW_NEW_FILE:
	call	SHOW_TOP_LINE
	call	SHOW_STATUS_LINE
	jmp	SHOW_FILE

; ---- leaving ----

; ESC and Q: closes this file and shows the next one that matches the name, or leaves.
KEY_QUIT:
	mov	sp, EXIT_SP
	mov	bx, FILE_HANDLE
	mov	ah, DOS_CLOSE
	int	21h
	mov	ah, DOS_FIND_NEXT
	int	21h
	or	al, al
	jne	KEY_EXIT
	mov	si, NAME_START		; the name of the next file
	call	USE_FOUND_NAME
	call	CLEAR_SCREEN
	sub	ax, ax
	mov	TEXT_POS, ax
	mov	CURSOR_ROW, 2
	mov	CURSOR_COLUMN, 1
	mov	BLOCK_NUMBER, al
	jmp	SHOW_NEW_FILE

; X: leaves with an empty screen.
KEY_EXIT_CLEAR:
	mov	sp, EXIT_SP
	mov	al, DOS_ATTR
	mov	TEXT_ATTR, al
	call	CLEAR_SCREEN
	mov	dx, 0
	jmp	short LEAVE_PROGRAM

; F10, and ESC or Q in the last file: leaves the text on the screen and empties the bottom line.
KEY_EXIT:
	mov	sp, EXIT_SP
	mov	di, offset LINE_TEXT
	mov	cx, SCREEN_COLUMNS
	mov	al, ' '
	rep stosb
	mov	dx, BOTTOM_LINE*256+1
	mov	cx, SCREEN_COLUMNS
	mov	si, offset LINE_TEXT
	mov	bh, DOS_ATTR
	mov	TEXT_ATTR, bh
	call	WRITE_TEXT
	mov	dx, (SCREEN_LINES)*256
LEAVE_PROGRAM:
	call	SET_CURSOR
	mov	es, BLOCK_SEGMENT
	mov	ah, DOS_FREE
	int	21h
	retf

; Prints the message DX and leaves.
FAIL:
	mov	sp, EXIT_SP
	mov	ah, DOS_PRINT
	int	21h
	retf

; ---- showing the text, and the keys ----

; Reads the next block and fills the screen from CURSOR_ROW down, unless a key is waiting.
SHOW_FILE:
	call	READ_BLOCK
	mov	al, TEXT_ATTR
	mov	LINE_ATTR, al		; (READ_BLOCK's zero flag: nothing was read)
	jne	SHOW_LINES
	jmp	AT_END
SHOW_LINES:
	dec	CURSOR_ROW		; a line that is not complete goes on where it was
	cmp	LINE_FEEDS, 0
	je	SHOW_NEXT_LINE
	inc	CURSOR_ROW
	mov	CURSOR_COLUMN, 1
SHOW_NEXT_LINE:
	mov	ax, TEXT_POS
	test	FLAGS, FL_END_OF_FILE
	je	@@1
	and	FLAGS, not FL_END_OF_FILE
	jmp	AT_END
@@1:
	call	SHOW_LINE
	mov	ah, KEY_PEEK
	int	16h
	je	@@2
	mov	SCREEN_NOT_FULL, 1	; the screen is not full: "home" has something to do
	cmp	ah, SCAN_LEFT
	jne	NEXT_KEY
@@2:
	mov	cx, LINE_LENGTH		; (the next part of the line)
	add	CURSOR_COLUMN, cl
	mov	dh, CURSOR_ROW
	cmp	dh, BOTTOM_LINE
	jne	SHOW_LINES
	cmp	LINE_FEEDS, 0
	je	SHOW_LINES
	mov	SCREEN_NOT_FULL, 0

; Reads a key and jumps to its handler. A letter counts as its capital.
NEXT_KEY:
	mov	ah, KEY_PEEK
	int	16h
	je	@@1
	mov	ah, KEY_READ
	int	16h
	test	FLAGS, FL_FLUSH_KEYS	; throw away the keys that are waiting
	jne	NEXT_KEY
	jmp	short @@2
@@1:
	mov	ah, KEY_READ
	int	16h
@@2:
	mov	si, offset STATUS_LINE+8
	call	SHOW_MESSAGE
	cmp	al, 0
	jne	@@3
	xchg	al, ah			; an extended key: look up its scan code
	mov	di, offset EXTENDED_KEYS
	mov	bp, offset EXTENDED_HANDLERS
	mov	cl, EXTENDED_COUNT	; match: the constant is defined later, so TASM adds two NOPs
	jmp	short FIND_HANDLER
@@3:
	cmp	al, 'a'
	jl	NOT_EXTENDED
	sub	al, 'a'-'A'
NOT_EXTENDED:
	mov	di, offset KEYS
	mov	bp, offset KEY_HANDLERS
	mov	cl, KEY_COUNT
FIND_HANDLER:
	mov	si, di
	sub	ch, ch
	push	ds
	pop	es
	repne scasb
	jne	@@1
	dec	di
	sub	di, si
	shl	di, 1
	mov	bx, ds:[bp+di]
	jmp	bx
@@1:
	mov	ah, DOS_PUT_CHAR	; not a key of ours: ring the bell
	mov	dl, BELL
	int	21h
	jmp	NEXT_KEY

; Shows the page again, from the line at the top.
REDRAW_PAGE:
	call	BACK_ONE_PAGE
	cmp	COLUMN_CHANGED, 0
	je	SHOW_FROM_TOP
	call	SHOW_TOP_LINE
	mov	COLUMN_CHANGED, 0
SHOW_FROM_TOP:
	call	SHOW_STATUS_LINE

; Enter, blank, D, + and PgDn: the next page.
KEY_PAGE_DOWN:
	call	IS_AT_END
	je	AT_END
	mov	ax, TEXT_POS
	mov	LAST_POS, ax
	mov	CURSOR_ROW, 2
	call	CLEAR_TEXT
	jmp	SHOW_LINES

AT_END:
	mov	si, offset END_OF_FILE
	call	SHOW_MESSAGE
	jmp	NEXT_KEY

AT_TOP:
	mov	si, offset TOP_OF_FILE
	call	SHOW_MESSAGE
	jmp	NEXT_KEY

; M: waits for the retrace or not, on a colour display.
KEY_RETRACE:
	test	FLAGS, FL_MONO
	jne	REDRAW_PAGE
	xor	OPTIONS, OPT_RETRACE
	xor	WAIT_RETRACE, 1
	jmp	REDRAW_PAGE

; K: throws typed-ahead keys away or not.
KEY_FLUSH:
	xor	FLAGS, FL_FLUSH_KEYS
	jmp	REDRAW_PAGE

; Unused: no key in the tables leads here. It would close the file between reads.
UNUSED_KEY_CLOSE:
	xor	OPTIONS, OPT_CLOSE_FILE
	jmp	REDRAW_PAGE

; Right: 20 columns to the right, unless long lines are wrapped.
KEY_RIGHT:
	test	FLAGS, FL_WRAP
	jne	@@1
	cmp	LEFT_COLUMN, MAX_LEFT_COLUMN
	jb	@@2
@@1:
	jmp	NEXT_KEY
@@2:
	add	LEFT_COLUMN, COLUMN_STEP
	mov	COLUMN_CHANGED, 1
	jmp	REDRAW_PAGE

; Ctrl-Left: back to column 0.
KEY_COLUMN_0:
	mov	LEFT_COLUMN, 0
	jmp	REDRAW_PAGE

; Left: 20 columns to the left.
KEY_LEFT:
	test	FLAGS, FL_WRAP
	jne	@@1
	cmp	LEFT_COLUMN, 0
	jne	@@2
@@1:
	jmp	NEXT_KEY
@@2:
	sub	LEFT_COLUMN, COLUMN_STEP
	mov	COLUMN_CHANGED, 1
	jmp	REDRAW_PAGE

; W: wraps long lines or not.
KEY_WRAP:
	xor	FLAGS, FL_WRAP
	mov	LEFT_COLUMN, 0
	jmp	KEY_HOME

; 7 and 8: strip the high bit from the text, or leave it.
KEY_STRIP:
	and	FLAGS, not FL_KEEP_HIGH_BIT
	jmp	REREAD_FILE
KEY_KEEP:
	or	FLAGS, FL_KEEP_HIGH_BIT
	jmp	REREAD_FILE

; P: prints each line shown, or not. A P at the end of the top line shows it.
KEY_PRINT:
	xor	FLAGS, FL_PRINT
	mov	byte ptr PRINT_MARK, ' '
	test	FLAGS, FL_PRINT
	je	@@1
	mov	byte ptr PRINT_MARK, 'P'
@@1:
	jmp	REDRAW_PAGE

; Ctrl-Home, and Home in the first block: the first line of the block.
KEY_BLOCK_TOP:
	mov	TEXT_POS, 0
	cmp	LINE_STARTS, 1
	ja	@@1
	cmp	SCREEN_NOT_FULL, 0
	je	@@2
	cmp	LEFT_COLUMN, 0
	jne	@@1
@@1:
	mov	LINE_STARTS, 1		; (1, not 0: TEXT_POS sets the first line's own start)
	mov	LEFT_COLUMN, 0
	call	UPDATE_TOP_LINE
	jmp	KEY_PAGE_DOWN
@@2:
	jmp	AT_TOP			; the first page is on the screen already

; B and Ctrl-PgDn: reads on to the last block, and goes to its end. The End key goes to the end of
; the block in memory.
KEY_END:
	call	READ_BLOCK
	jne	KEY_END
KEY_BLOCK_END:
	call	IS_AT_END
	jne	KEY_END_SHOW
	jmp	AT_END
KEY_END_SHOW:
	mov	ax, BLOCK_END
	mov	TEXT_POS, ax
	and	FLAGS, not FL_END_OF_FILE
	mov	di, offset LINE_STARTS
	push	ds
	pop	es
	sub	ax, ax
	mov	cx, SCREEN_LINES
	rep stosw
	mov	LEFT_COLUMN, 0
	mov	COLUMN_CHANGED, 1
	jmp	REDRAW_PAGE

; Home, T and Ctrl-PgUp: the start of the file.
KEY_HOME:
	cmp	LEFT_COLUMN, 0
	je	@@1
	call	UPDATE_TOP_LINE
@@1:
	cmp	BLOCK_NUMBER, 1
	je	KEY_BLOCK_TOP
REREAD_FILE:
	call	OPEN_IF_CLOSED
	sub	cx, cx
	sub	dx, dx
	mov	ax, DOS_SEEK*256
	int	21h
	call	CLOSE_IF_WANTED
	call	CLEAR_TEXT
	mov	CURSOR_ROW, 2
	mov	CURSOR_COLUMN, 1
	mov	LINE_STARTS, 0
	mov	BLOCK_NUMBER, 0
	jmp	SHOW_FILE

; R and Alt-R: a ruler as the top line, or the file's name and date.
KEY_RULER:
	xor	OPTIONS, OPT_RULER
	mov	COLUMN_CHANGED, 1
	call	UPDATE_TOP_LINE
	jmp	REDRAW_PAGE

; Gives BX the file's handle; opens the file first when it is closed between reads.
OPEN_IF_CLOSED:
	push	ax
	push	cx
	push	dx
	test	OPTIONS, OPT_CLOSE_FILE
	je	@@1
	mov	bx, FILE_HANDLE
	or	bx, bx
	jne	@@1
	mov	dx, offset FILE_NAME
	mov	ax, DOS_OPEN*256
	int	21h
	mov	FILE_HANDLE, ax
@@1:
	mov	bx, FILE_HANDLE
	pop	dx
	pop	cx
	pop	ax
	ret

; Closes the file when it is to be closed between reads.
CLOSE_IF_WANTED:
	push	ax
	push	bx
	mov	bx, FILE_HANDLE
	test	OPTIONS, OPT_CLOSE_FILE
	je	@@1
	or	bx, bx
	je	@@1
	mov	ax, DOS_CLOSE*256
	int	21h
	mov	FILE_HANDLE, 0
@@1:
	pop	bx
	pop	ax
	ret

; F6: the text's next foreground colour.
KEY_TEXT_COLOR:
	mov	al, TEXT_ATTR
	inc	al
	and	al, FOREGROUND
	and	TEXT_ATTR, BACKGROUND
	or	TEXT_ATTR, al
	jmp	COLORS_CHANGED

; F5: the text's next background colour.
KEY_TEXT_BACKGROUND:
	mov	al, TEXT_ATTR
	add	al, BACKGROUND_STEP
	and	al, BACKGROUND
	and	TEXT_ATTR, FOREGROUND
	or	TEXT_ATTR, al
	and	FOUND_ATTR, FOREGROUND
	or	FOUND_ATTR, al
COLORS_CHANGED:
	mov	ax, LINE_STARTS
	mov	TEXT_POS, ax
	mov	al, TEXT_ATTR
	mov	LINE_ATTR, al
	call	SHOW_NAME_LINE
	call	SHOW_STATUS_LINE
	jmp	KEY_PAGE_DOWN

; F8 and F7: the same for the top and bottom lines.
KEY_STATUS_COLOR:
	mov	al, STATUS_ATTR
	inc	al
	and	al, FOREGROUND
	and	STATUS_ATTR, BACKGROUND
	or	STATUS_ATTR, al
	jmp	COLORS_CHANGED
KEY_STATUS_BACKGROUND:
	mov	al, STATUS_ATTR
	add	al, BACKGROUND_STEP
	and	al, BACKGROUND
	and	STATUS_ATTR, FOREGROUND
	or	STATUS_ATTR, al
	jmp	COLORS_CHANGED

; Returns with the zero flag when TEXT_POS is at the end of the file.
IS_AT_END:
	push	si
	mov	si, BLOCK_END
	cmp	si, TEXT_POS
	jne	@@1
	push	ds
	mov	ds, cs:BLOCK_SEGMENT
	cmp	byte ptr [si], CTRL_Z
	pop	ds
@@1:
	pop	si
	ret

; Down and V: one line on.
KEY_DOWN:
	call	IS_AT_END
	jne	@@1
	jmp	AT_END
@@1:
	mov	di, offset LINE_STARTS
	mov	si, offset LINE_STARTS+2
	push	es
	push	ds
	pop	es
	mov	cx, (SCREEN_LINES+1)*2
	rep movsb
	pop	es
	call	SCROLL_TEXT_UP
	mov	CURSOR_ROW, BOTTOM_LINE-1
	mov	CURSOR_COLUMN, 1
	mov	ax, TEXT_POS
	mov	LAST_POS, ax
	jmp	SHOW_NEXT_LINE

; PgUp, U and -: the page before.
KEY_PAGE_UP:
	cmp	LINE_STARTS, 0
	jne	@@2
	cmp	SCREEN_NOT_FULL, 0
	je	@@1
	jmp	REDRAW_PAGE
@@1:
	jmp	AT_TOP
@@2:
	call	BACK_ONE_PAGE
	jmp	REDRAW_PAGE

; Puts the 23 lines before the top one into LINE_STARTS.
BACK_ONE_PAGE:
	mov	cx, SCREEN_LINES
@@1:
	call	PREVIOUS_LINE
	call	INSERT_TOP_LINE
	loop	@@1
	mov	CURSOR_COLUMN, 1
	ret

; Up: one line back.
KEY_UP:
	cmp	LINE_STARTS, 0
	je	@@1
	mov	di, LAST_POS
	cmp	di, LINE_STARTS		; the top line is in the block before this one
	jae	@@3
@@1:
	cmp	BLOCK_NUMBER, 1
	ja	@@2
	jmp	AT_TOP
@@2:
	sub	BLOCK_NUMBER, 2		; (READ_BLOCK counts on by one)
	call	READ_BLOCK
	mov	ax, BLOCK_END
	mov	LINE_STARTS, ax
	mov	TEXT_POS, ax
	call	PREVIOUS_LINE
	call	INSERT_TOP_LINE
@@3:
	call	SCROLL_TEXT_DOWN
	mov	ax, TEXT_POS
	mov	LAST_POS, ax
	mov	ax, LINE_STARTS
	mov	TEXT_POS, ax
	call	PREVIOUS_LINE
	call	INSERT_TOP_LINE
	mov	CURSOR_ROW, 2
	mov	CURSOR_COLUMN, 1
	call	SHOW_LINE
	mov	ax, LAST_POS
	mov	TEXT_POS, ax
	call	PREVIOUS_LINE
	jmp	NEXT_KEY

; Moves TEXT_POS to the start of the line before it, into the block before if need be. A wrapped
; line counts as one line for each screen width.
PREVIOUS_LINE:
	push	cx
	push	di
	push	dx
	mov	di, TEXT_POS
	or	di, di
	jne	@@1
	cmp	BLOCK_NUMBER, 1
	jbe	@@3
	sub	BLOCK_NUMBER, 2
	call	READ_BLOCK
	mov	di, BLOCK_END
	mov	TEXT_POS, di
	call	PREVIOUS_LINE
	jmp	short @@3
	db	90h
@@1:
	dec	di
	dec	di
	mov	TEXT_POS, di
	mov	cx, di
	mov	es, BLOCK_SEGMENT
	std
	mov	al, LF
	repne scasb
	cld
	mov	dx, TEXT_POS
	mov	TEXT_POS, cx
	jcxz	@@3
	inc	cx
	sub	dx, cx
	inc	cx
	mov	TEXT_POS, cx
	test	FLAGS, FL_WRAP
	je	@@3
@@2:
	mov	cx, SCREEN_COLUMNS
	sub	dx, cx
	je	@@3
	js	@@3
	add	TEXT_POS, cx
	jmp	@@2
@@3:
	pop	dx
	pop	di
	pop	cx
	ret

; Puts TEXT_POS into LINE_STARTS as the new top line.
INSERT_TOP_LINE:
	push	es
	push	cx
	push	ds
	pop	es
	mov	si, offset LINE_STARTS+(SCREEN_LINES+1)*2-1
	mov	di, offset LINE_STARTS+(SCREEN_LINES+2)*2-1
	mov	cx, (SCREEN_LINES+1)*2
	std
	rep movsb
	cld
	mov	ax, TEXT_POS
	mov	LINE_STARTS, ax
	pop	cx
	pop	es
	ret

; Reads block BLOCK_NUMBER and counts it on. Strips the high bits (or not), makes one LF of CR LF
; and of a single CR, and puts a ^Z after the last character. Returns with the zero flag and
; FL_END_OF_FILE when nothing was read.
READ_BLOCK:
	push	ds
	mov	ax, cs
	mov	es, ax
	mov	si, offset STATE_READING
	call	SHOW_STATE
	sub	cx, cx
	mov	cl, BLOCK_NUMBER
	mov	ax, BLOCK_SIZE
	mul	cx
	mov	cx, dx
	mov	dx, ax
	call	OPEN_IF_CLOSED
	mov	ax, DOS_SEEK*256
	int	21h
	push	ds
	mov	bx, FILE_HANDLE
	mov	cx, BLOCK_SIZE
	mov	ds, BLOCK_SEGMENT
	sub	dx, dx
	mov	ah, DOS_READ
	int	21h
	pop	ds
	call	CLOSE_IF_WANTED
	or	FLAGS, FL_END_OF_FILE
	or	ax, ax
	je	@@5
	and	FLAGS, not FL_END_OF_FILE
	push	es
	push	ds
	mov	es, BLOCK_SEGMENT
	mov	ds, BLOCK_SEGMENT
	mov	cx, ax
	sub	si, si
	sub	di, di
@@1:
	lodsb
	test	cs:FLAGS, FL_KEEP_HIGH_BIT
	jne	@@2
	and	al, not 80h
@@2:
	cmp	al, CR
	jne	@@3
	cmp	byte ptr [si], LF
	je	@@4
	mov	al, LF
@@3:
	stosb
@@4:
	loop	@@1
	pop	ds
	mov	BLOCK_END, di
	mov	al, CTRL_Z
	stosb
	sub	ax, ax
	mov	TEXT_POS, ax
	inc	BLOCK_NUMBER
	pop	es
@@5:
	pushf
	mov	si, offset STATE_COMMAND
	test	FLAGS, FL_FINDING
	je	@@6
	mov	si, offset STATE_SCANNING
@@6:
	call	SHOW_STATE
	popf
	pop	ds
	ret

; Shows the next line at CURSOR_ROW and CURSOR_COLUMN, prints it if wanted, and counts the row on.
SHOW_LINE:
	cmp	CURSOR_ROW, 2
	jb	@@1
	mov	ax, TEXT_POS
	sub	bx, bx
	mov	bl, CURSOR_ROW
	sub	bl, 2
	add	bl, bl
	mov	LINE_STARTS[bx], ax
@@1:
	call	GET_LINE
	mov	cx, LINE_LENGTH
	sub	cl, LINE_FEEDS
	sub	cl, RETURNS
	mov	LINE_LENGTH, cx
	mov	si, offset LINE_TEXT
	cmp	CURSOR_ROW, 2
	jae	@@2
	mov	CURSOR_ROW, 2
@@2:
	mov	dh, CURSOR_ROW
	mov	dl, CURSOR_COLUMN
	add	si, LEFT_COLUMN
	sub	cx, LEFT_COLUMN
	mov	bh, LINE_ATTR
	call	WRITE_TEXT
	test	FLAGS, FL_PRINT
	je	@@3
	mov	ah, KEY_PEEK
	int	16h
	jne	@@3
	mov	cx, LINE_LENGTH
	mov	si, offset LINE_TEXT
	mov	bx, cx
	mov	word ptr [bx+si], LF*256+CR	; print the CR and LF only at the end of a line
	mov	al, LINE_FEEDS
	sub	ah, ah
	add	cx, ax
	add	cx, ax
	je	@@3
	mov	dx, offset LINE_TEXT
	mov	ah, DOS_WRITE
	mov	bx, PRINTER_HANDLE
	int	21h
@@3:
	inc	CURSOR_ROW
	mov	al, TEXT_ATTR
	mov	LINE_ATTR, al
	ret

; Reads the next line into LINE_TEXT with its tabs expanded: up to a LF, 255 characters, or the
; screen's width when long lines are wrapped. A line that begins with ^O is left out.
GET_LINE:
	push	es
	push	cx
	push	si
	push	di
@@1:
	test	FLAGS, FL_END_OF_FILE
	je	@@3
	mov	ax, BLOCK_END
	mov	TEXT_POS, ax
	call	READ_BLOCK
	jne	@@2
	jmp	@@14
@@2:
	mov	di, LINE_LENGTH
	jmp	short @@4
@@3:
	sub	di, di
@@4:
	mov	word ptr LINE_FEEDS, 0
	mov	es, BLOCK_SEGMENT
@@5:
	mov	si, TEXT_POS
	mov	al, es:[si]
	cmp	al, CTRL_Z
	jne	@@6
	mov	LINE_LENGTH, di
	or	FLAGS, FL_END_OF_FILE
	jmp	@@1			; the end of the block: read on in the next
@@6:
	cmp	al, TAB
	jne	@@8
	mov	cx, di
	add	cx, TAB_WIDTH
	and	cx, not (TAB_WIDTH-1)
	sub	cx, di
@@7:
	mov	byte ptr LINE_TEXT[di], ' '
	inc	di
	loop	@@7
	inc	TEXT_POS
	jmp	@@5
@@8:
	mov	LINE_TEXT[di], al
	inc	di
	inc	TEXT_POS
	cmp	al, CR
	jne	@@9
	inc	RETURNS
	jmp	short @@10
@@9:
	cmp	al, LF
	jne	@@10
	inc	LINE_FEEDS
	jmp	short @@13
@@10:
	cmp	di, MAX_LINE
	jae	@@13
	test	FLAGS, FL_WRAP
	je	@@11
	cmp	di, WRAP_COLUMN
	ja	@@12
@@11:
	jmp	@@5
@@12:
	inc	LINE_FEEDS		; (two back: the last character does not fit, and one was counted)
	dec	TEXT_POS
	dec	TEXT_POS
@@13:
	mov	LINE_LENGTH, di
	cmp	LINE_TEXT, HIDDEN_LINE
	jne	@@14
	jmp	@@3
@@14:
	pop	di
	pop	si
	pop	cx
	pop	es
	ret

; Writes CX characters at SI to row DH, column DL (from 1), with attribute BH, straight to video
; memory. A 0 leaves the character on the screen, if BH is the text's own colours; other control
; characters are shown as an upside-down question mark while the high bits are stripped.
WRITE_TEXT:
	push	ax
	push	bx
	mov	bp, sp
	push	cx
	push	dx
	push	di
	push	es
	push	si
	sub	ax, ax
	xchg	al, dh
	mov	di, dx
	dec	di
	dec	ax
	or	cx, cx
	jle	@@9
	mov	dx, SCREEN_COLUMNS
	cmp	cx, dx
	jbe	@@1
	mov	cx, dx
@@1:
	mul	SCREEN_COLUMNS
	add	di, ax
	shl	di, 1
	mov	dx, CRT_STATUS
	mov	es, VIDEO_SEGMENT
@@2:
	lodsb
	mov	bh, [bp+1]		; the BH that was pushed
	cmp	al, ' '
	jae	@@4
	cmp	al, 0
	jne	@@3
	cmp	bh, TEXT_ATTR
	jne	@@4
	inc	di
	inc	di
	jmp	short @@8
@@3:
	test	FLAGS, FL_KEEP_HIGH_BIT
	jne	@@4
	cmp	di, STATUS_OFFSET	; (not in the bottom line)
	jae	@@4
	mov	al, CONTROL_SHOWN
	mov	bh, FOUND_ATTR
@@4:
	mov	bl, al
	cmp	WAIT_RETRACE, 1
	je	@@5
	mov	ah, bh
	stosw
	jmp	@@8
@@5:
	mov	ah, bh
	cli
@@6:
	in	al, dx			; wait for the start of a horizontal retrace
	rcr	al, 1
	jb	@@6
@@7:
	in	al, dx
	rcr	al, 1
	jae	@@7
	mov	al, bl
	stosw
	sti
@@8:
	loop	@@2
@@9:
	pop	si
	pop	es
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; F3 and N: finds the last text again.
KEY_FIND_NEXT:
	cmp	FIND_BUFFER, FIND_MAX	; has there been a text? (FIND sets this)
	jne	KEY_FIND_EXACT
	push	di
	push	si
	push	ds
	pop	es
	jmp	short FIND_FROM_TOP

; F and \: finds a text, capitals and small letters alike; it is made capitals.
KEY_FIND:
	or	FIND_FLAGS, FIND_ANY_CASE
	mov	ax, offset STATE_FIND
	jmp	short ASK_TEXT

; C and /: finds a text exactly as it is typed.
KEY_FIND_EXACT:
	and	FIND_FLAGS, not FIND_ANY_CASE
	mov	ax, offset STATE_SCAN
ASK_TEXT:
	push	di
	push	si
	push	ds
	pop	es
	mov	si, ax
	call	SHOW_STATE
	mov	byte ptr FIND_BUFFER, FIND_MAX
	mov	dx, offset FIND_BUFFER	; DOS reads the text at the cursor
	mov	bx, word ptr TEXT_ATTR
	xchg	bh, bl
	mov	ah, DOS_READ_LINE
	int	21h
	test	FIND_FLAGS, FIND_ANY_CASE
	je	FIND_FROM_TOP
	mov	cx, FIND_MAX
	mov	si, offset FIND_TEXT
@@1:
	lodsb
	cmp	al, 'a'
	jb	@@2
	cmp	al, 'z'
	ja	@@2
	sub	al, 'a'-'A'
	mov	[si-1], al
@@2:
	loop	@@1
FIND_FROM_TOP:
	mov	si, offset STATE_SCANNING
	call	SHOW_STATE
	or	FLAGS, FL_FINDING
	or	cl, FIND_LENGTH		; bug: OR, not MOV: CL is 80 here, so an empty text is "found" too
	je	@@6
	mov	ax, LINE_STARTS
	mov	TEXT_POS, ax
	call	GET_LINE		; (the top line itself is not looked at)
@@1:
	call	GET_LINE
	test	FLAGS, FL_END_OF_FILE
	jne	@@6
	mov	ax, TEXT_POS
	mov	dx, LINE_LENGTH
	mov	al, FIND_LENGTH
	cbw
	sub	dx, ax
	jle	@@1
	cld
	sub	ch, ch
	mov	bx, offset LINE_TEXT
	test	FIND_FLAGS, FIND_ANY_CASE
	je	@@4
	mov	cx, LINE_LENGTH
	mov	si, bx
@@2:
	lodsb
	cmp	al, 'a'
	jb	@@3
	cmp	al, 'z'
	ja	@@3
	sub	byte ptr [si-1], 'a'-'A'
@@3:
	loop	@@2
@@4:
	mov	si, bx
	mov	di, offset FIND_TEXT
	mov	cl, FIND_LENGTH
	repe cmpsb
	je	@@5
	inc	bx
	dec	dl
	jne	@@4
	jmp	@@1
@@5:
	call	SHOW_COMMAND_STATE
	mov	al, FOUND_ATTR
	mov	LINE_ATTR, al
	call	PREVIOUS_LINE		; show the page from the found line, in the other colours
	jmp	short @@7
@@6:
	mov	ax, LINE_STARTS
	mov	TEXT_POS, ax
	call	SHOW_COMMAND_STATE
	mov	si, offset NOT_FOUND
	call	SHOW_MESSAGE
	and	STATUS_ATTR, not 80h	; (the blink bit, which nothing here sets)
	and	FLAGS, not FL_END_OF_FILE
	mov	CURSOR_COLUMN, 1
@@7:
	and	FLAGS, not FL_FINDING
	pop	si
	pop	di
	jmp	KEY_PAGE_DOWN

; Three scrolls of the text lines (rows 1 to 23, the top line left alone): CLEAR_TEXT empties them,
; SCROLL_TEXT_UP and SCROLL_TEXT_DOWN move them by a line.
CLEAR_TEXT:
	push	ax
	push	bx
	push	cx
	push	dx
	mov	ax, VIDEO_SCROLL_UP*256	; (0 lines: all of them)
	jmp	SCROLL_TEXT
SCROLL_TEXT_UP:
	push	ax
	push	bx
	push	cx
	push	dx
	mov	ax, VIDEO_SCROLL_UP*256+1
	jmp	short SCROLL_TEXT
SCROLL_TEXT_DOWN:
	push	ax
	push	bx
	push	cx
	push	dx
	mov	ax, VIDEO_SCROLL_DOWN*256+1
SCROLL_TEXT:
	mov	bx, word ptr PAGE_AND_ATTR
	mov	cx, 1*256
	mov	dx, SCREEN_COLUMNS
	dec	dl
	mov	dh, SCREEN_LINES
	int	10h
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

CLEAR_SCREEN:
	mov	ax, VIDEO_SCROLL_UP*256
	mov	bx, word ptr PAGE_AND_ATTR
	sub	cx, cx
	mov	dx, (BOTTOM_LINE-1)*256+79
	int	10h
	ret

; Empties the screen and shows the top line: the ruler, or the file's date, time and name.
SHOW_TOP_LINE:
	call	CLEAR_SCREEN
UPDATE_TOP_LINE:
	test	OPTIONS, OPT_RULER
	jne	SHOW_RULER
	call	FORMAT_DATE
	call	FORMAT_COLUMN
SHOW_NAME_LINE:
	mov	NAME_MARK, 4		; a diamond
	mov	NAME_MARK_BLANK, ' '
	mov	dx, 1*256+1
	mov	si, offset TOP_LINE
	mov	cx, STATUS_WIDTH
	mov	bh, STATUS_ATTR
	call	WRITE_TEXT
	ret
SHOW_RULER:
	mov	dx, 8			; eight times ten columns
	sub	di, di
	push	es
	mov	es, VIDEO_SEGMENT
@@1:
	mov	ah, STATUS_ATTR
	mov	al, RULER_LINE
	mov	cx, 7
@@2:
	stosw
	loop	@@2
	mov	cl, 20
	mov	ax, LEFT_COLUMN
	shl	ax, 1			; the number of the column these ten end at, over 10: two bytes a character
	add	ax, di
	add	ax, 9
	div	cl
	sub	ah, ah
	aam
	xchg	ah, al
	or	ax, '00'
	push	ax
	mov	ah, STATUS_ATTR
	stosw
	pop	ax
	xchg	ah, al
	mov	ah, STATUS_ATTR
	stosw
	mov	al, '0'
	stosw
	dec	dx
	jne	@@1
	pop	es
	ret

; SHOW_COMMAND_STATE shows "Command" at the left of the bottom line, SHOW_STATE the 8 characters at SI.
SHOW_COMMAND_STATE:
	mov	si, offset STATE_COMMAND
SHOW_STATE:
	mov	di, offset STATUS_LINE
	mov	cx, STATE_WIDTH
	rep movsb
	call	SHOW_STATUS_LINE
	ret

; Shows the bottom line, and puts the cursor after the state.
SHOW_STATUS_LINE:
	mov	dx, BOTTOM_LINE*256+1
	mov	cx, STATUS_WIDTH
	mov	bh, STATUS_ATTR
	mov	si, offset STATUS_LINE
	call	WRITE_TEXT
	mov	dx, STATE_CURSOR
	call	SET_CURSOR
	ret

; Shows the MESSAGE_WIDTH characters at SI in the bottom line.
SHOW_MESSAGE:
	mov	dx, MESSAGE_PLACE
	mov	cx, MESSAGE_WIDTH
	mov	bh, STATUS_ATTR
	call	WRITE_TEXT
	ret

; Moves the cursor to row DH, column DL (from 0).
SET_CURSOR:
	mov	ah, VIDEO_SET_CURSOR
	mov	bx, word ptr TEXT_ATTR
	int	10h
	ret

; Gives back the memory after the program, then takes the largest block there is for the text:
; at most 64K less 528 bytes.
GET_MEMORY:
	mov	bx, PROGRAM_PARAGRAPHS
	mov	ah, DOS_RESIZE
	int	21h
	mov	bx, 0FFFFh
@@1:
	mov	ah, DOS_ALLOCATE
	int	21h
	jb	@@1			; BX is now the size of the largest block
	mov	BLOCK_SEGMENT, ax
	mov	cx, BLOCK_SPARE		; 32 paragraphs stay unused, and as many must be there
	mov	ax, bx
	cmp	ax, MAX_PARAGRAPHS
	jbe	@@2
	mov	ax, MAX_PARAGRAPHS
@@2:
	sub	ax, cx
	cmp	ax, cx
	jb	@@3
	mul	PARAGRAPH
	mov	BLOCK_SIZE, ax
	ret
@@3:
	mov	dx, offset NO_MEMORY
	jmp	FAIL

; Puts "Command" and the list of keys into the bottom line.
INIT_STATUS_LINE:
	mov	si, offset STATE_COMMAND
	mov	cx, STATE_WIDTH
	mov	di, STATE_COLUMN
	call	COPY_TO_STATUS_LINE
	mov	si, offset KEY_LIST
	mov	cx, KEYS_WIDTH
	mov	di, KEYS_COLUMN
COPY_TO_STATUS_LINE:
	lea	di, STATUS_LINE[di]
	rep movsb
	ret

; Copies the command tail to FILE_NAME, without its blanks. Without one, the name stays README.
READ_COMMAND_LINE:
	xor	ax, ax
	xor	cx, cx
	mov	al, ds:[COMMAND_TAIL]
	or	cx, ax
	je	@@4
	mov	di, offset FILE_NAME
	mov	si, offset COMMAND_TAIL+1
@@1:
	lodsb
	cmp	al, ' '
	je	@@2
	cmp	al, CR
	je	@@3
	stosb
@@2:
	loop	@@1
@@3:
	mov	byte ptr es:[di], 0
@@4:
	ret

; Finds the first file that matches FILE_NAME, puts its name behind the path, opens it and notes
; its date. USE_FOUND_NAME is the part for a file found by KEY_QUIT (SI = NAME_START).
FIND_FILE:
	mov	dx, offset FILE_DTA
	mov	ah, DOS_SET_DTA
	int	21h
	mov	dx, offset FILE_NAME
	sub	cx, cx
	mov	ah, DOS_FIND_FIRST
	int	21h
	jb	PAD_AND_OPEN
	or	al, al
	jne	PAD_AND_OPEN
	mov	si, offset FILE_NAME_END	; the last \ / or : in the name
	mov	cx, FILE_NAME_SIZE
	std
@@1:
	lodsb
	cmp	al, '\'
	je	@@2
	cmp	al, '/'
	je	@@2
	cmp	al, ':'
	je	@@2
	loop	@@1
	dec	si
@@2:
	mov	NAME_START, si
USE_FOUND_NAME:
	mov	di, si
	mov	si, offset FILE_DTA.DTA_NAME
	add	di, 2
	cld
	mov	cx, NAME_SIZE
@@1:
	lodsb
	stosb
	cmp	al, 0
	loopne	@@1
PAD_AND_OPEN:
	mov	al, ' '
	rep stosb
	mov	dx, offset FILE_NAME
	mov	ax, DOS_OPEN*256
	int	21h
	mov	FILE_HANDLE, ax
	jb	OPEN_FAILED
	mov	bx, ax
	mov	ax, DOS_FILE_TIME*256
	int	21h
	jb	@@1
	mov	FILE_DATE, dx
	mov	FILE_TIME, cx
@@1:
	call	OPEN_IF_CLOSED
	sub	cx, cx
	sub	dx, dx
	mov	ax, DOS_SEEK*256
	int	21h
	call	CLOSE_IF_WANTED
	ret

OPEN_FAILED:
	mov	OPEN_FAILED_CODE, ax	; (the low digit's place, OPEN_FAILED_CODE)
	cmp	al, 2
	jl	@@1
	cmp	al, 5
	ja	@@1
	sub	bx, bx
	mov	bl, al
	sub	bx, 2
	add	bx, bx
	mov	dx, OPEN_ERRORS[bx]
	jmp	FAIL
@@1:
	aam				; another error: its number in the message
	xchg	al, ah
	or	OPEN_FAILED_CODE, ax
	mov	dx, offset OPEN_FAILED_TEXT
	jmp	FAIL

; Writes the file's date and time into the top line.
FORMAT_DATE:
	push	cx
	push	dx
	push	di
	push	es
	push	si
	mov	dx, ds
	mov	es, dx
	mov	dx, FILE_DATE
	mov	di, offset DATE_TEXT
	mov	si, offset DATE_FIELDS
	mov	bl, DATE_SEPARATOR
	mov	cx, 3
@@1:
	push	cx
	mov	ax, [si]
	and	ax, dx
	mov	cl, [si+2]
	shr	ax, cl
	cmp	cl, 9			; the year?
	jne	@@2
	add	al, 80			; bug: from 2000 on this is 100 and more, which PUT_TWO_DIGITS cannot write
@@2:
	call	PUT_TWO_DIGITS
	add	si, 3
	pop	cx
	loop	@@1
	mov	byte ptr [di-1], ' '
	mov	dx, FILE_TIME
	mov	ax, dx
	and	ax, TIME_HOURS
	mov	cl, 11
	mov	bl, ':'
	call	SHIFT_AND_PUT
	mov	ax, dx
	and	ax, TIME_MINUTES
	mov	cl, 5
	mov	bl, ' '
	call	SHIFT_AND_PUT
	pop	si
	pop	es
	pop	di
	pop	dx
	pop	cx
	ret

; Writes AX (after a shift right by CL) as two digits to ES:DI, then the character BL.
SHIFT_AND_PUT:
	shr	ax, cl
PUT_TWO_DIGITS:
	aam
	or	ax, '00'
	xchg	ah, al
	stosw
	mov	al, bl
	stosb
	ret

; Writes LEFT_COLUMN into the top line as +sss, or blanks for 0.
FORMAT_COLUMN:
	push	ax
	push	cx
	mov	word ptr LEFT_COLUMN_TEXT, '  '
	mov	word ptr LEFT_COLUMN_REST, '  '
	mov	ax, LEFT_COLUMN
	or	ax, ax
	je	@@1
	inc	ax
	mov	cl, 10
	div	cl
	sub	ah, ah
	aam
	or	ax, '00'
	xchg	ah, al
	mov	word ptr LEFT_COLUMN_DIGITS, ax
	mov	byte ptr LEFT_COLUMN_UNITS, '0'
	mov	byte ptr LEFT_COLUMN_TEXT, '+'
@@1:
	pop	cx
	pop	ax
	ret

; S and Alt-C: writes the settings into README.COM in the current directory, and leaves. The first
; part of the file is read over the help text and what follows it.
KEY_SAVE:
	push	bx
	push	es
	mov	dx, offset README_COM
	mov	ax, DOS_OPEN*256+2
	int	21h
	jb	@@2
	mov	bx, ax
	mov	ah, DOS_READ
	mov	cx, PROGRAM_END-HELP_TEXT
	mov	dx, offset HELP_TEXT
	int	21h
	jb	@@1
	push	ax
	mov	ax, DOS_SEEK*256
	sub	cx, cx
	sub	dx, dx
	int	21h
	mov	ax, cs
	mov	es, ax
	mov	si, offset STATUS_ATTR
	mov	di, si			; the settings' place in the copy
	add	di, offset HELP_TEXT-offset START
	mov	cx, SETTINGS_END-SETTINGS
	rep movsb
	pop	cx
	mov	dx, offset HELP_TEXT
	mov	ah, DOS_WRITE
	int	21h
@@1:
	mov	ah, DOS_CLOSE
	int	21h
@@2:
	pop	es
	pop	bx
	jmp	KEY_EXIT

; H, ? and F1: shows the help text until a key is pressed.
KEY_HELP:
	push	es
	call	CLEAR_TEXT
	mov	si, offset HELP_TEXT
	mov	es, VIDEO_SEGMENT
	sub	di, di
	sub	bx, bx
	mov	cx, 1*256
@@1:
	sub	ax, ax
	mov	al, ch
	mul	SCREEN_COLUMNS
	mov	bl, cl
	add	ax, bx
	add	ax, ax
	mov	di, ax
@@2:
	lodsb				; CH is the row, CL the column
	cmp	al, HELP_END
	je	@@5
	cmp	al, CR
	je	@@3
	cmp	al, TAB
	je	@@4
	stosb
	inc	di			; the attribute stays
	inc	cl
	jmp	@@2
@@3:
	inc	ch
	mov	cl, HELP_INDENT
	jmp	@@1
@@4:
	add	cl, TAB_WIDTH
	and	cl, not (TAB_WIDTH-1)
	jmp	@@1
@@5:
	mov	dx, STATE_CURSOR
	call	SET_CURSOR
	call	BACK_ONE_PAGE		; the help does not disturb LINE_STARTS, so go a page back
	pop	es
	xor	ah, ah
	int	16h
	jmp	KEY_PAGE_DOWN

; ---- the texts ----

; The top line: 80 characters, with the file's name in it.
TOP_LINE	db	'           '
LEFT_COLUMN_TEXT	db	'+'	; "+sss": filled in by FORMAT_COLUMN
LEFT_COLUMN_DIGITS	db	's'
LEFT_COLUMN_REST	db	's'
LEFT_COLUMN_UNITS	db	's'
	db	' '
DATE_TEXT	db	'mm/dd/yy hh:mm '
NAME_MARK	db	'@'		; becomes a diamond
NAME_MARK_BLANK	db	0		; becomes a blank
FILE_NAME	db	'README', 0
	db	39 dup (0)
PRINT_MARK	db	0		; the 80th column: P while printing
	db	28 dup (0)
FILE_NAME_END	db	0
COLUMN_CHANGED	db	0		; 1: the top line is to be written again
SCREEN_NOT_FULL	db	0		; 1: a key stopped the last page
README_COM	db	'README.COM', 0

; The states, STATE_WIDTH characters each
STATE_COMMAND	db	'Command', 10h
STATE_SCANNING	db	'Scanning'
STATE_READING	db	'Reading '
STATE_SCAN	db	'Scan   ', 10h
STATE_FIND	db	'Find   ', 10h

; Messages of MESSAGE_WIDTH characters
NOT_FOUND	db	'*** Text not found ***'
TOP_OF_FILE	db	'   *** Top of file ***'
END_OF_FILE	db	'   *** End of file ***'
KEY_LIST	db	'Keys:', 18h, 19h, 1Bh, 1Ah, ' PgUp PgDn ESC=Exit F1=Help'
NO_MEMORY	db	CR, LF
	db	'Not enough memory', CR, LF
	db	'$'
WRONG_DOS	db	CR, LF
	db	'Wrong DOS version', CR, LF
	db	'$'
OPEN_FAILED_TEXT	db	'  Open failed, code='
OPEN_FAILED_CODE	dw	0
	db	'$'
NO_FILE	db	'File not found$'
NO_PATH	db	'Path not found$'
TOO_MANY_FILES	db	'Too many files$'
ACCESS_DENIED	db	'Access denied$'
CLONING_ERROR	db	'Error while cloning$'	; not used

; The keys, and their handlers in the same order
WHAT_MARK	db	'*WHAT*'
KEYS	db	CR
	db	' ', 1Bh, 'QDU?H/RLTPNVX'
	db	'BW78+-KF\CMS'
EXTENDED_KEYS	db	4Dh		; scan codes: Right
	db	4Bh			; Left
	db	49h			; PgUp
	db	51h			; PgDn
	db	47h			; Home
	db	48h			; Up
	db	3Dh			; F3
	db	50h			; Down
	db	3Bh			; F1
	db	44h			; F10
	db	4Fh			; End
	db	77h			; Ctrl-Home
	db	73h			; Ctrl-Left
	db	84h			; Ctrl-PgUp
	db	76h			; Ctrl-PgDn
	db	3Fh			; F5
	db	40h			; F6
	db	2Eh			; Alt-C
	db	41h			; F7
	db	42h			; F8
	db	13h			; Alt-R

WHERE_MARK	db	'*WHERE*'
KEY_HANDLERS	dw	KEY_PAGE_DOWN
	dw	KEY_PAGE_DOWN
	dw	KEY_QUIT
	dw	KEY_QUIT
	dw	KEY_PAGE_DOWN
	dw	KEY_PAGE_UP
	dw	KEY_HELP
	dw	KEY_HELP
	dw	KEY_FIND_EXACT
	dw	KEY_RULER
	dw	KEY_LEFT
	dw	KEY_HOME
	dw	KEY_PRINT
	dw	KEY_FIND_NEXT
	dw	KEY_DOWN
	dw	KEY_EXIT_CLEAR
	dw	KEY_END
	dw	KEY_WRAP
	dw	KEY_STRIP
	dw	KEY_KEEP
	dw	KEY_PAGE_DOWN
	dw	KEY_PAGE_UP
	dw	KEY_FLUSH
	dw	KEY_FIND
	dw	KEY_FIND
	dw	KEY_FIND_EXACT
	dw	KEY_RETRACE
	dw	KEY_SAVE
EXTENDED_HANDLERS	dw	KEY_RIGHT
	dw	KEY_LEFT
	dw	KEY_PAGE_UP
	dw	KEY_PAGE_DOWN
	dw	KEY_HOME
	dw	KEY_UP
	dw	KEY_FIND_NEXT
	dw	KEY_DOWN
	dw	KEY_HELP
	dw	KEY_EXIT
	dw	KEY_BLOCK_END
	dw	KEY_BLOCK_TOP
	dw	KEY_COLUMN_0
	dw	KEY_HOME
	dw	KEY_END
	dw	KEY_TEXT_BACKGROUND
	dw	KEY_TEXT_COLOR
	dw	KEY_SAVE
	dw	KEY_STATUS_BACKGROUND
	dw	KEY_STATUS_COLOR
	dw	KEY_RULER

HELP_TEXT	db	CR
	db	CR
	db	'README.COM 2.03 help screen', CR
	db	'Copyright (c) 1986, 1989 Borland International', CR
	db	CR
	db	CR
	db	'  F   Find text', CR
	db	'  C   Case-sensitive find', CR
	db	'  N   Find next', CR
	db	' F5,6 Color of text', CR
	db	' F7,8 Color of status lines', CR
	db	' Home Start of files', 0
	db	CR
	db	' End  End of file', CR
	db	'  W   Wrap long lines on/off', CR
	db	'  P   Printing on/off', CR
	db	' 7,8  Strip or leave hi-bit', CR
	db	'  S   Save defaults', CR
	db	0
	db	CR
	db	' ESC  Return to file'
	db	HELP_END
DATE_SEPARATOR	db	'-'
; The month, day and year in a DOS date: a mask and the shift
DATE_FIELDS	db	0E0h, 1, 5, 1Fh, 0, 0, 0, 0FEh
	db	9

PROGRAM_END	label	byte
; ---- not in the file ----

FILE_DTA	db	48 dup (?)
FIND_BUFFER	db	?		; DOS's line buffer: the most characters, how many there are, the text
FIND_LENGTH	db	?
FIND_TEXT	db	32 dup (?)	; bug: FIND_MAX is 36, so a long text runs into LINE_TEXT
LINE_TEXT	db	512 dup (?)	; the stack grows down towards it

STACK_TOP	label	byte

; ---- constants that must stand after their use (see the top) ----

EXTENDED_COUNT	equ	WHERE_MARK-EXTENDED_KEYS
KEY_COUNT	equ	EXTENDED_KEYS-KEYS
PROGRAM_PARAGRAPHS equ	(STACK_TOP-START+100h+15)/16
CONTROL_SHOWN	equ	0A8h
FIND_MAX	equ	36		; characters of a text to find
STATE_WIDTH	equ	8
STATE_COLUMN	equ	0
KEYS_WIDTH	equ	NO_MEMORY-KEY_LIST
KEYS_COLUMN	equ	44
STATE_CURSOR	equ	(BOTTOM_LINE-1)*256+8
MESSAGE_PLACE	equ	BOTTOM_LINE*256+11
MESSAGE_WIDTH	equ	TOP_OF_FILE-NOT_FOUND
CODE	ends
	end	START
