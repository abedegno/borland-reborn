; REPORT.ASM: writing the REF file: pages, headings, the global and module reports, numbers,
; the date and time.
;
; The REF buffer (a heap block at REF_BUFFER_SEGMENT) starts with four column
; buffers, each a REF_COLUMN header and the column's text, then the output that
; goes to the file, from OUTPUT_START up to REF_BUFFER_END.

REF_COLUMN	struc			; a column buffer's header
COL_LENGTH	dw	?		; the length of the text in it
COL_TEXT	dw	?		; where the text starts (moves on as lines wrap)
COL_WIDTH	dw	?		; the column's width on the page
COL_GAP		dw	?		; the blanks after it
REF_COLUMN	ends
COL_DATA	equ	8		; the text starts after the header

NAME_COLUMN	equ	0		; the symbol name, or the module heading
TITLE_COLUMN	equ	108h		; the page heading: title, date and time
SUBTITLE_COLUMN	equ	210h		; the heading's second line (left empty)
REFS_COLUMN	equ	318h		; the references
OUTPUT_START	equ	720h		; the output buffer
REFS_LIMIT	equ	716h		; REFS_COLUMN text past here: flush the line first

REF_BUFFER_MIN	equ	0F2h		; the REF buffer's size in paragraphs: at least
REF_BUFFER_MAX	equ	472h		; the columns and 800h bytes, at most 4000h bytes

COLUMN_LAYOUT_ENTRY	struc		; COLUMN_LAYOUT in MAIN.ASM
LAY_COLUMN	dw	?		; the column (-1 ends the table)
LAY_WIDTH	db	?
LAY_GAP		db	?
COLUMN_LAYOUT_ENTRY	ends

COLUMN_WIDTH_ENTRY	struc		; COLUMN_WIDTHS in MAIN.ASM
CW_COLUMN	dw	?
CW_SHARE	dw	?		; width = COLUMNS * 100 / this; -1: the last column
CW_MAX		db	?		; (for the last one: the gaps to add)
CW_MIN		db	?
COLUMN_WIDTH_ENTRY	ends

XRF_NODE	struc			; a queued XRF file, a heap block
XN_PREV		dw	?		; the segment of the one before
XN_NEXT		dw	?		; and of the one after (0 at the end)
XN_NAME		db	?		; its name, ASCIIZ
XRF_NODE	ends

CRLF		equ	0A0Dh
CTRL_Z		equ	1Ah		; ends a text file
NO_DIGIT	equ	0FFh		; PUT_DIGIT: skip nothing

XRF_HEADER_SIZE	equ	3		; an XRF record: a type byte and a length word,
XRF_RECORD_MAX	equ	401h		; then the data, shorter than this (the buffer)


	public	FAR_CREF_INIT, FAR_QUEUE_XRF_FILE, FAR_CREF, FAR_CREF_FINISH, NO_REF_FILE, BEGIN_REPORT, CLOSE_REF_FILE, END_REPORT, GLOBAL_REPORT_HEADING, NEW_PAGE, MODULE_REPORT_HEADING, NEW_PAGE_2, PUT_SYMBOL_NAME, PUT_DEFINITION, PUT_REFERENCES, END_SYMBOL, XRF_LIST_INIT, CLOSE_XRF_FILE, RECLAIM_NONE, FOR_EACH_XRF_FILE, ADD_XRF_FILE, OPEN_XRF_FILE, READ_XRF_RECORD
	extrn	HEAP_FREE_SPACE:far
	extrn	HEAP_ALLOC:far
	extrn	HEAP_ALLOC_UPTO:far
	extrn	CREF_INIT:near
	extrn	CREF_FINISH:near
	extrn	QUEUE_XRF_FILE:near
	extrn	cref:near
	extrn	dostime:far
	extrn	dosdate:far
	extrn	dosopen:far
	extrn	doscreate:far
	extrn	dosclose:far
	extrn	dosread:far
	extrn	doswrite:far
	locals
DATA	segment word public 'DATA'
	extrn	headReferences:byte
	extrn	headGlobalSymbols:byte
	extrn	headModule:byte
	extrn	headModuleSymbols:byte
	extrn	OPTIONS:byte
	extrn	SAVED_SP:byte
	extrn	REPORT_OPTIONS:byte
	extrn	PAGE_LENGTH:byte
	extrn	PAGE_WIDTH:byte
	extrn	ERROR_CODE:byte
	extrn	REF_BUFFER_POINTER:byte
	extrn	REF_BUFFER_SEGMENT:byte
	extrn	REF_BUFFER_END:byte
	extrn	REF_BUFFER_SIZE:byte
	extrn	REF_HANDLE:byte
	extrn	PAGE_NUMBER:byte
	extrn	PAGE_SECTION:byte
	extrn	LINE_NUMBER:byte
	extrn	HEX_VALUE:byte
	extrn	HEX_VALUE_HIGH:byte
	extrn	LINES_PER_PAGE:byte
	extrn	COLUMNS:byte
	extrn	PAGE_PENDING:byte
	extrn	LINE_WRAPPED:byte
	extrn	DEFINED_MARK:byte
	extrn	REPORT_TITLE:byte
	extrn	TAB_WIDTH:byte
	extrn	XRF_FIRST:byte
	extrn	XRF_LAST:byte
	extrn	XRF_HANDLE:byte
	extrn	XRF_NAME_SEGMENT:byte
	extrn	XRF_RECORD_TYPE:byte
	extrn	XRF_RECORD_LENGTH:byte
	extrn	XRF_RECORD:byte
	extrn	COLUMN_LAYOUT:byte
	extrn	COLUMN_WIDTHS:byte
	extrn	headPage:byte
DATA	ends

CODE	segment word public 'CODE'
	assume	cs:CODE,ds:DATA
; The far entries MAIN calls: each saves SP in SAVED_SP, so that a fatal error
; deep inside can return to MAIN at once (MOV SP, SAVED_SP / RETF) with CF set.
; Starts CREF with the options; BX = the hash table's size.
FAR_CREF_INIT:	mov	word ptr SAVED_SP, sp
	mov	ax, word ptr OPTIONS
	mov	word ptr REPORT_OPTIONS, ax
	call	CREF_INIT
	clc
	retf
; Queues the XRF file named at DX.
FAR_QUEUE_XRF_FILE:	mov	word ptr SAVED_SP, sp
	call	QUEUE_XRF_FILE
	clc
	retf
; Reads the XRF files and writes the REF file named at DX, titled BX.
FAR_CREF:	mov	word ptr SAVED_SP, sp
	call	cref
	clc
	retf
; Closes the files (Ctrl-C).
FAR_CREF_FINISH:	mov	word ptr SAVED_SP, sp
	call	CREF_FINISH
	clc
	retf
; Marks the REF file as not open.
NO_REF_FILE:	mov	word ptr REF_HANDLE, 0
	retf
; Clears the report state, sizes the page, allocates the REF buffer, creates the
; REF file named at DX and builds the page heading (title, date, time).
BEGIN_REPORT:	mov	word ptr REPORT_TITLE, bx
	xor	ax, ax
	mov	cx, 1Ch		; REF_BUFFER_POINTER up to REPORT_TITLE
	push	ds
	pop	es
	mov	di, offset REF_BUFFER_POINTER
	rep stosb
	mov	ax, word ptr PAGE_LENGTH
	mov	word ptr LINES_PER_PAGE, ax
	mov	ax, word ptr PAGE_WIDTH
	mov	word ptr COLUMNS, ax
	mov	byte ptr PAGE_PENDING, 1
	mov	word ptr TAB_WIDTH, 8
	nosmart
	call	far ptr HEAP_FREE_SPACE
	smart
	cmp	ax, REF_BUFFER_MAX
	jae	@@1
	cmp	ax, REF_BUFFER_MIN
	jae	@@2
	mov	ax, REF_BUFFER_MIN
	jmp	short @@2
@@1:	mov	ax, REF_BUFFER_MAX
@@2:	mov	cx, ax
	nosmart
	call	far ptr HEAP_ALLOC
	smart
	mov	word ptr REF_BUFFER_SEGMENT, ax
	mov	es, ax
	xor	ax, ax
	xor	di, di
	mov	word ptr REF_BUFFER_SIZE, cx
	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	push	cx
	shl	cx, 1
	mov	word ptr REF_BUFFER_END, cx
	pop	cx
	rep stosw
	call	far ptr doscreate
	jae	@@3
	jmp	short REF_WRITE_FAILED
@@3:	mov	word ptr REF_HANDLE, bx
	mov	word ptr REF_BUFFER_POINTER, OUTPUT_START
	mov	si, offset COLUMN_LAYOUT
	call	INIT_COLUMNS
	call	SET_COLUMN_WIDTHS
	mov	di, TITLE_COLUMN+COL_DATA
	mov	si, word ptr REPORT_TITLE
	call	PUT_STRING
	mov	cx, 8
	mov	al, ' '
	rep stosb
	call	PUT_DATE
	mov	al, ' '
	stosb
	call	PUT_TIME
	sub	di, TITLE_COLUMN+COL_DATA
	mov	word ptr es:[TITLE_COLUMN].COL_LENGTH, di
	retf
; Closes the REF file if it is open; a fatal error if that fails.
CLOSE_REF_FILE:	mov	bx, word ptr REF_HANDLE
	and	bx, bx
	jne	@@1
	retf
@@1:	call	far ptr dosclose
	mov	word ptr REF_HANDLE, 0
	jb	REF_WRITE_FAILED
	retf
; The fatal error "Can't write REF file" (ERROR_CODE 2).
REF_WRITE_FAILED:	mov	byte ptr ERROR_CODE, 2
	stc
	mov	sp, word ptr SAVED_SP
	retf
; Writes out the output buffer and closes the REF file.
END_REPORT:	call	FLUSH_REF_BUFFER
	push	cs
	call	CLOSE_REF_FILE
	retf
; Starts the global report: its column headings.
GLOBAL_REPORT_HEADING:	call	GLOBAL_HEADING
	call	PRINT_HEADING_LINE
	retf
; Ends the global report with a form feed.
NEW_PAGE:	call	PAGE_BREAK
	retf
; Starts a module's report: its headings, with the module name at DX.
MODULE_REPORT_HEADING:	call	MODULE_HEADING
	call	PRINT_HEADING_LINE
	retf
; Ends a module's report with a form feed.
NEW_PAGE_2:	call	PAGE_BREAK
	retf
; Puts the symbol name at DX in the name column.
PUT_SYMBOL_NAME:	mov	si, dx
	mov	bx, NAME_COLUMN
	call	COLUMN_START
	call	PUT_STRING
	call	COLUMN_END
	retf
; Starts a source file's references (file name at DX, AL nonzero if the symbol
; is defined there: "#"), on a new line if the column already has some.
PUT_DEFINITION:	push	ax
	call	FLUSH_PENDING_LINE
	mov	si, dx
	mov	bx, REFS_COLUMN
	call	COLUMN_START
	pop	ax
	or	al, al
	mov	ax, '  '
	je	@@1
	mov	ax, 2023h		; "# "
@@1:	stosw
	call	PUT_STRING
	mov	al, ':'
	stosb
	call	COLUMN_APPEND
	retf
; Adds a line number DX to the references ("#" first if AL says it is where the
; symbol is defined), flushing the line when the column is full.
PUT_REFERENCES:	mov	byte ptr DEFINED_MARK, al
@@3:	mov	bx, REFS_COLUMN
	call	COLUMN_START
	cmp	di, REFS_LIMIT
	ja	@@2
	mov	ax, '  '
	stosw
	cmp	byte ptr DEFINED_MARK, 0
	je	@@1
	mov	al, '#'
	stosb
@@1:	mov	cx, dx
	call	PUT_NUMBER
	call	COLUMN_APPEND
	retf
@@2:	push	dx
	call	FLUSH_LINE
	pop	dx
	jmp	short @@3
; Ends a symbol: prints its lines.
END_SYMBOL:	call	FLUSH_LINE
	retf
; Starts a new numbered section of pages ("Page 2-1"), with a new page (never
; called).
NEW_SECTION:
	inc	word ptr PAGE_SECTION
	mov	word ptr PAGE_NUMBER, 0
	cmp	byte ptr PAGE_PENDING, 1
	je	@@1
	call	PAGE_BREAK
@@1:	retf
; If a page is due, starts it: the heading line (title, date, time, "Page n")
; and the subtitle line.
START_PAGE_IF_NEEDED:	cmp	byte ptr PAGE_PENDING, 0
	je	@@1
	push	si
	mov	byte ptr PAGE_PENDING, 0
	mov	word ptr LINE_NUMBER, 0
	inc	word ptr PAGE_NUMBER
	call	HEADER_WIDTH
	call	REF_BUFFER_ROOM
	mov	bx, TITLE_COLUMN
	call	PUT_COLUMN
	mov	si, offset headPage
	call	PUT_STRING
	call	PUT_PAGE_NUMBER
	call	PUT_NEWLINE
	mov	bx, SUBTITLE_COLUMN
	call	PUT_COLUMN_LEFT
	call	PUT_NEWLINE
	add	word ptr LINE_NUMBER, 3
	mov	word ptr REF_BUFFER_POINTER, di
	pop	si
@@1:	ret
; Writes a form feed; the next line starts a page.
PAGE_BREAK:	mov	cx, 2
	call	REF_BUFFER_ROOM
	mov	al, 12
	stosb
	mov	word ptr REF_BUFFER_POINTER, di
	mov	byte ptr PAGE_PENDING, 1
	ret
; Puts the global report's headings in the columns.
GLOBAL_HEADING:	mov	bx, NAME_COLUMN
	mov	si, offset headGlobalSymbols
	call	PUT_COLUMN_TEXT
; Puts "Cref (defined at #)" in the references column.
DEFINED_AT_HEADING:	mov	bx, REFS_COLUMN
	mov	si, offset headReferences
	call	PUT_COLUMN_TEXT
	ret
; Puts 'Module "name" Symbol Name' (name at DX) and the references heading.
MODULE_HEADING:	push	dx
	mov	bx, NAME_COLUMN
	call	COLUMN_START
	mov	si, offset headModule
	call	PUT_STRING
	pop	si
	call	PUT_STRING
	mov	si, offset headModuleSymbols
	call	PUT_STRING
	call	COLUMN_END
	jmp	short DEFINED_AT_HEADING
; Prints the symbol's line if the references column has anything in it.
FLUSH_PENDING_LINE:	push	dx
	mov	es, word ptr REF_BUFFER_SEGMENT
	cmp	word ptr es:[REFS_COLUMN].COL_LENGTH, 0
	je	@@1
	call	FLUSH_LINE
@@1:	pop	dx
	ret
; Prints the name and references columns as lines (wrapping as needed) and
; empties the columns.
FLUSH_LINE:	mov	es, word ptr REF_BUFFER_SEGMENT
	mov	word ptr es:[REFS_COLUMN].COL_TEXT, REFS_COLUMN+COL_DATA
	mov	si, offset PUT_LINE
	call	PUT_WRAPPED_LINE
	jmp	RESET_COLUMNS
; Writes one line: the name column, padded, then the references.
PUT_LINE:	call	LINE_WIDTH
	call	REF_BUFFER_ROOM
	mov	bx, NAME_COLUMN
	call	PUT_COLUMN
	mov	bx, REFS_COLUMN
	call	PUT_COLUMN_LEFT
	call	PUT_NEWLINE
	mov	word ptr REF_BUFFER_POINTER, di
	ret
; Prints the column headings (a new page if fewer than 6 lines are left).
PRINT_HEADING_LINE:	mov	es, word ptr REF_BUFFER_SEGMENT
	cmp	byte ptr PAGE_PENDING, 1
	je	@@1
	mov	ax, word ptr LINE_NUMBER
	add	ax, 6
	cmp	ax, word ptr LINES_PER_PAGE
	jbe	@@1
	call	PAGE_BREAK
@@1:	call	START_PAGE_IF_NEEDED
	call	LINE_WIDTH
	call	REF_BUFFER_ROOM
	call	PUT_NEWLINE
	mov	bx, NAME_COLUMN
	call	PUT_COLUMN
	mov	bx, REFS_COLUMN
	call	PUT_COLUMN
	call	TRIM_TRAILING_SPACES
	call	PUT_NEWLINE
	call	PUT_NEWLINE
	mov	word ptr REF_BUFFER_POINTER, di
	add	word ptr LINE_NUMBER, 3
	jmp	RESET_COLUMNS
; Calls the line writer at SI until the columns have no more wrapped text,
; counting lines and breaking pages.
PUT_WRAPPED_LINE:	call	START_PAGE_IF_NEEDED
	push	si
	call	si
	pop	si
	inc	word ptr LINE_NUMBER
	mov	ax, word ptr LINE_NUMBER
	cmp	ax, word ptr LINES_PER_PAGE
	jb	@@1
	push	si
	call	PAGE_BREAK
	pop	si
@@1:	cmp	byte ptr LINE_WRAPPED, 0
	je	@@2
	mov	byte ptr LINE_WRAPPED, 0
	jmp	short PUT_WRAPPED_LINE
@@2:	ret
; Copies the ASCIIZ string at SI to DI; CX = its length.
PUT_STRING:	mov	dx, di
@@1:	lodsb
	or	al, al
	je	@@2
	stosb
	jmp	short @@1
@@2:	mov	cx, di
	sub	cx, dx
	ret
; Copies a text line at SI to DI up to CR, expanding tabs to TAB_WIDTH and
; dropping LF and ^Z; CX = the length (never called).
PUT_EXPANDED_LINE:	mov	dx, di
@@5:	lodsb
	cmp	al, 9
	je	@@3
	cmp	al, 10
	je	@@5
	cmp	al, CTRL_Z
	je	@@5
	cmp	al, 13
	je	@@6
	stosb
	jmp	short @@5
@@3:	mov	cx, di
	sub	cx, dx
	mov	ax, word ptr TAB_WIDTH
@@4:	sub	cx, ax
	jae	@@4
	add	cx, ax
	neg	cx
	add	cx, ax
	mov	al, ' '
	rep stosb
	jmp	short @@5
@@6:	mov	cx, di
	sub	cx, dx
	ret
; Writes CR LF.
PUT_NEWLINE:	mov	ax, CRLF
	stosw
	ret
; Writes today's date (three two-digit numbers and the separator).
PUT_DATE:	push	es
	push	di
	call	far ptr dosdate
	pop	di
	pop	es
; Writes CH, CL, DH as two-digit numbers separated by AL.
PUT_DATE_PARTS:	push	cx
	mov	cl, ch
	call	PUT_TWO_DIGITS
	stosb
	pop	cx
	call	PUT_TWO_DIGITS
	stosb
	mov	cl, dh
	call	PUT_TWO_DIGITS
	ret
; Writes the time (hours, minutes, seconds).
PUT_TIME:	push	es
	push	di
	call	far ptr dostime
	pop	di
	pop	es
	jmp	short PUT_DATE_PARTS
; Writes the page number, after "section-" when sections are numbered.
PUT_PAGE_NUMBER:	mov	cx, word ptr PAGE_SECTION
	jcxz	@@1
	call	PUT_NUMBER
	mov	al, '-'
	stosb
@@1:	mov	cx, word ptr PAGE_NUMBER
	call	PUT_NUMBER
	ret
; Writes the column at BX without padding it.
PUT_COLUMN_LEFT:	mov	bp, 0
	jmp	short PUT_COLUMN_BODY
; Writes the column at BX padded to its width and gap; text that does not fit
; is cut at a blank, '(', '[', '+' or after ',' and left for the next line,
; indented by 4 (LINE_WRAPPED, CF).
PUT_COLUMN:	mov	bp, 1
PUT_COLUMN_BODY:	mov	ax, es	; BP = 1: pad the column
	mov	ds, ax
	mov	si, word ptr [bx].COL_TEXT
	mov	cx, word ptr [bx].COL_LENGTH
	mov	dx, word ptr [bx].COL_WIDTH
	or	dx, dx
	je	PUT_COLUMN_DONE
	cmp	cx, dx
	ja	PUT_COLUMN_BREAK
	mov	ax, cx
	rep movsb
	cmp	bx, REFS_COLUMN
	je	@@1
	cmp	bx, TITLE_COLUMN		; the headings are written on every page
	jae	@@2
@@1:	mov	word ptr [bx].COL_LENGTH, cx
@@2:	cmp	bp, 0
	je	PUT_COLUMN_DONE
	mov	cx, word ptr [bx].COL_WIDTH
	sub	cx, ax
	add	cx, word ptr [bx].COL_GAP
PUT_COLUMN_PAD:	mov	al, 20h	; CX blanks
	rep stosb
PUT_COLUMN_DONE:	mov	ax, ss	; DS = DATA again
	mov	ds, ax
	ret
PUT_COLUMN_BREAK:	mov	cx, dx	; too long: look back from the width for a break
	add	si, dx
	inc	cx
	jmp	short PUT_COLUMN_SCAN
PUT_COLUMN_BACK:	dec	si	; one character further back
	cmp	byte ptr [si], ','
	je	PUT_COLUMN_AFTER_COMMA
PUT_COLUMN_SCAN:	cmp	byte ptr [si], ' '	; a break here?
	je	PUT_COLUMN_SPLIT
	cmp	byte ptr [si], '('
	je	PUT_COLUMN_SPLIT
	cmp	byte ptr [si], '['
	je	PUT_COLUMN_SPLIT
	cmp	byte ptr [si], '+'
	loopne	PUT_COLUMN_BACK
	jcxz	PUT_COLUMN_WHOLE
PUT_COLUMN_SPLIT:	mov	cx, si	; write up to the break, skip blanks after it
	mov	si, word ptr [bx].COL_TEXT
	sub	cx, si
	sub	dx, cx
	mov	ax, cx
	rep movsb
	mov	cx, word ptr [bx].COL_LENGTH
	sub	cx, ax
@@1:	cmp	byte ptr [si], ' '
	jne	@@2
	inc	si
	loop	@@1
@@2:	mov	cx, dx
	mov	al, ' '
	rep stosb
PUT_COLUMN_CONTINUE:	sub	si, word ptr [bx].COL_TEXT	; keep the rest for the next line
	add	word ptr [bx].COL_TEXT, si
	sub	word ptr [bx].COL_LENGTH, si
	mov	cx, word ptr [bx].COL_GAP
	je	PUT_COLUMN_PAD
	jcxz	@@1
	mov	al, '+'
	stosb
	dec	cx
	mov	al, ' '
	rep stosb
@@1:	mov	ax, 4			; the rest, indented by four blanks
	sub	word ptr [bx].COL_TEXT, ax
	add	word ptr [bx].COL_LENGTH, ax
	mov	si, word ptr [bx].COL_TEXT
	mov	ax, '  '
	mov	word ptr [si], ax
	mov	word ptr [si+2], ax
	stc
	mov	ax, ss
	mov	ds, ax
	mov	byte ptr LINE_WRAPPED, 1
	ret
PUT_COLUMN_AFTER_COMMA:	inc	si	; break after the comma
	jmp	short PUT_COLUMN_SPLIT
PUT_COLUMN_WHOLE:	mov	cx, dx	; no break found: cut at the width
	rep movsb
	jmp	short PUT_COLUMN_CONTINUE
; Writes the column at BX right-aligned in its width (only its last characters if
; it is too long: CF), then its gap, and empties it (never called).
PUT_FIELD_RIGHT:	mov	ax, es
	mov	ds, ax
	mov	si, word ptr [bx].COL_TEXT
	mov	cx, word ptr [bx].COL_LENGTH
	mov	dx, word ptr [bx].COL_WIDTH
	or	dx, dx
	je	PUT_FIELD_DONE
	cmp	cx, dx
	ja	PUT_FIELD_TRUNCATE
	sub	dx, cx
	xchg	dx, cx
	mov	al, ' '
	rep stosb
	mov	cx, dx
	rep movsb
	clc
PUT_FIELD_PAD:	mov	al, 20h	; the gap
	mov	cx, word ptr [bx].COL_GAP
	rep stosb
PUT_FIELD_DONE:	mov	word ptr [bx].COL_LENGTH, 0	; empty the column
	mov	ax, ss
	mov	ds, ax
	ret
PUT_FIELD_TRUNCATE:	sub	cx, dx	; too long: its last characters
	add	si, cx
	mov	cx, dx
	rep movsb
	stc
	jmp	short PUT_FIELD_PAD
; Moves DI back over the blanks before it.
TRIM_TRAILING_SPACES:	mov	cx, di
	jcxz	@@1
	dec	di
	std
	mov	al, ' '
	repe scasb
	cld
	inc	di
	inc	di
@@1:	ret
; Sets up the column headers from the COLUMN_LAYOUT table at SI: empty, with
; their widths and gaps.
INIT_COLUMNS:	mov	es, word ptr REF_BUFFER_SEGMENT
@@1:	xor	ax, ax
	mov	bx, word ptr [si].LAY_COLUMN
	cmp	bx, -1
	je	@@2
	mov	word ptr es:[bx].COL_LENGTH, ax
	mov	cx, bx
	add	cx, COL_DATA
	mov	word ptr es:[bx].COL_TEXT, cx
	mov	al, byte ptr [si].LAY_WIDTH
	mov	word ptr es:[bx].COL_WIDTH, ax
	mov	al, byte ptr [si].LAY_GAP
	mov	word ptr es:[bx].COL_GAP, ax
	add	si, size COLUMN_LAYOUT_ENTRY
	jmp	short @@1
@@2:	ret
; CX += the room a report line needs (name and references columns and 6).
LINE_WIDTH:	call	NAME_COLUMN_WIDTH
	add	cx, word ptr es:[REFS_COLUMN].COL_WIDTH
	add	cx, 4
	ret
; CX += the name column's width and 2.
NAME_COLUMN_WIDTH:	mov	es, word ptr REF_BUFFER_SEGMENT
	add	cx, word ptr es:[NAME_COLUMN].COL_WIDTH
	add	cx, 2
	ret
; CX = the room the page heading needs (title width, subtitle length and 32).
HEADER_WIDTH:	mov	es, word ptr REF_BUFFER_SEGMENT
	mov	cx, word ptr es:[TITLE_COLUMN].COL_WIDTH
	add	cx, word ptr es:[SUBTITLE_COLUMN].COL_LENGTH
	add	cx, 32
	ret
; Shares the page width (COLUMNS) out among the columns by COLUMN_WIDTHS.
SET_COLUMN_WIDTHS:	mov	si, offset COLUMN_WIDTHS
	mov	es, word ptr REF_BUFFER_SEGMENT
	xor	di, di
@@3:	cmp	word ptr [si].CW_SHARE, -1
	je	@@4
	mov	bx, 100
	mov	ax, word ptr COLUMNS
	mul	bx
	div	word ptr [si].CW_SHARE
	xor	bx, bx
	mov	bl, byte ptr [si].CW_MAX
	cmp	ax, bx
	ja	@@1
	mov	bl, byte ptr [si].CW_MIN
	cmp	ax, bx
	ja	@@2
@@1:	mov	ax, bx
@@2:	mov	bx, word ptr [si].CW_COLUMN
	mov	word ptr es:[bx].COL_WIDTH, ax
	add	di, ax
	add	si, size COLUMN_WIDTH_ENTRY
	jmp	short @@3
@@4:	mov	cl, byte ptr [si].CW_MAX
	xor	ch, ch
	add	di, cx
	mov	ax, word ptr COLUMNS
	sub	ax, di
	jb	@@5
	mov	cl, byte ptr [si].CW_MIN
	cmp	ax, cx
	ja	@@6
@@5:	mov	ax, cx
@@6:	mov	bx, word ptr [si].CW_COLUMN
	mov	word ptr es:[bx].COL_WIDTH, ax
	ret
; ES:DI = where the column at BX takes text.
COLUMN_START:	mov	es, word ptr REF_BUFFER_SEGMENT
	mov	di, word ptr es:[bx].COL_TEXT
	ret
; Sets the column's length to what was written up to DI.
COLUMN_END:	sub	di, word ptr es:[bx].COL_TEXT
	mov	word ptr es:[bx].COL_LENGTH, di
	ret
; Adds what was written up to DI to the column and moves its text pointer on.
COLUMN_APPEND:	sub	di, word ptr es:[bx].COL_TEXT
	add	word ptr es:[bx].COL_LENGTH, di
	add	word ptr es:[bx].COL_TEXT, di
	ret
; Empties the name and references columns.
RESET_COLUMNS:	mov	es, word ptr REF_BUFFER_SEGMENT
	xor	ax, ax
	mov	byte ptr LINE_WRAPPED, al
	mov	word ptr es:[NAME_COLUMN].COL_LENGTH, ax
	mov	word ptr es:[NAME_COLUMN].COL_TEXT, NAME_COLUMN+COL_DATA
	mov	word ptr es:[REFS_COLUMN].COL_LENGTH, ax
	mov	word ptr es:[REFS_COLUMN].COL_TEXT, REFS_COLUMN+COL_DATA
	ret
; Writes out the whole output buffer (by asking for all its room).
FLUSH_REF_BUFFER:	mov	cx, word ptr REF_BUFFER_END
	sub	cx, OUTPUT_START
; ES:DI = the output position, with room for CX bytes: if they would not fit,
; the buffer is written to the REF file first.
REF_BUFFER_ROOM:	les	di, dword ptr REF_BUFFER_POINTER
	add	cx, di
	cmp	cx, word ptr REF_BUFFER_END
	jbe	@@2
	mov	cx, word ptr REF_BUFFER_POINTER
	sub	cx, OUTPUT_START
	mov	ax, word ptr REF_BUFFER_SEGMENT
	mov	dx, OUTPUT_START
	mov	bx, word ptr REF_HANDLE
	call	far ptr doswrite
	jae	@@1
	jmp	REF_WRITE_FAILED
@@1:	mov	es, word ptr REF_BUFFER_SEGMENT
	mov	di, OUTPUT_START
	mov	word ptr REF_BUFFER_POINTER, di
@@2:	ret
; Adds DX:AX in hex to the column at BX, negated after '-' if CL = 0FFh (four
; digits, or eight when DX is not 0) (never called).
PUT_HEX_NUMBER:	call	COLUMN_START
	cmp	cl, 0FFh
	jne	@@3
	not	ax
	not	dx
	add	ax, 1
	adc	dx, 0
	push	ax
	mov	al, '-'
	stosb
	pop	ax
@@3:	mov	word ptr HEX_VALUE, ax
	mov	cx, 2
	or	dx, dx
	je	@@4
	mov	word ptr HEX_VALUE_HIGH, dx
	add	cx, cx
@@4:	mov	si, offset HEX_VALUE
	call	PUT_HEX_BYTES
	call	COLUMN_APPEND
	ret
; Writes CX in decimal without leading zeros.
PUT_NUMBER:	push	ax
	push	si
	mov	ah, '0'			; leading zeros are skipped
	mov	si, 10000
	call	PUT_DIGIT
	mov	si, 1000
	call	PUT_DIGIT
	mov	si, 100
	call	PUT_DIGIT
	mov	si, 10
	call	PUT_DIGIT
	mov	si, 1
	mov	ah, NO_DIGIT
	call	PUT_DIGIT
	pop	si
	pop	ax
	ret
; Writes the digit of CX for the power of ten SI and leaves the remainder in
; CX; the digit is skipped if it equals AH (AH = '0' while leading, NO_DIGIT after that).
PUT_DIGIT:	mov	al, '0'-1
@@1:	inc	al
	sub	cx, si
	jae	@@1
	add	cx, si
	cmp	al, ah
	je	@@2
	mov	ah, NO_DIGIT
	stosb
@@2:	ret
; Writes CL (0-99) as two digits.
PUT_TWO_DIGITS:	push	ax
	push	si
	mov	ah, '0'
	cmp	cl, 99
	ja	@@1
	mov	ch, 0
	mov	ah, NO_DIGIT
	mov	si, 10
	call	PUT_DIGIT
	mov	si, 1
	call	PUT_DIGIT
@@1:	pop	si
	pop	ax
	ret
; Writes the CX bytes at SI in hex, most significant first, skipping leading zero
; bytes (never called).
PUT_HEX_TRIMMED:	add	si, cx
	dec	si
	std
@@2:	lodsb
	or	al, al
	loope	@@2
	inc	cx
	inc	si
	jmp	short PUT_HEX_BYTE
; Writes the CX bytes at SI in hex, the last (most significant) first.
PUT_HEX_BYTES:	add	si, cx
	dec	si
PUT_HEX_LOOP:	std	; each byte, backwards
PUT_HEX_BYTE:	lodsb	; two hex digits
	cld
	push	ax
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	call	@@1
	pop	ax
	call	@@1
	loop	PUT_HEX_LOOP
	ret
@@1:	and	al, 15
	cmp	al, 10
	jae	@@2
	add	al, '0'
	stosb
	ret
@@2:	add	al, 'A'-10
	stosb
	ret
; Puts the ASCIIZ string at SI in the column at BX.
PUT_COLUMN_TEXT:	call	COLUMN_START
	call	PUT_STRING
	jmp	COLUMN_END
; Empties the XRF file queue; no XRF file open.
XRF_LIST_INIT:	xor	ax, ax
	mov	word ptr XRF_FIRST, ax
	mov	word ptr XRF_LAST, ax
	mov	word ptr XRF_HANDLE, -1
	ret
; Closes the open XRF file, if any.
CLOSE_XRF_FILE:	mov	bx, word ptr XRF_HANDLE
	cmp	bx, -1
	je	@@1
	mov	word ptr XRF_HANDLE, -1
	call	far ptr dosclose
@@1:	ret
; The memory reclaimer: nothing to give back (CF).
RECLAIM_NONE:	stc
	ret
; Calls SI for each queued XRF file, ES = its node.
FOR_EACH_XRF_FILE:	mov	cx, word ptr XRF_FIRST
@@1:	jcxz	@@2
	mov	es, cx
	push	es
	push	si
	call	si
	pop	si
	pop	es
	mov	cx, word ptr es:[XN_NEXT]
	jmp	short @@1
@@2:	ret
; Appends the XRF file named at DX to the queue.
ADD_XRF_FILE:	mov	di, dx
	push	ss
	pop	es
	mov	cx, 0FFFFh
	xor	al, al
	repne scasb
	neg	cx
	dec	cx
	mov	ax, cx
	add	ax, XN_NAME+15	; the node and the name in paragraphs
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	push	cx
	mov	cx, ax
	nosmart
	call	far ptr HEAP_ALLOC_UPTO
	smart
	pop	cx
	mov	es, ax
	mov	di, XN_NAME
	mov	si, dx
	rep movsb
	mov	cx, word ptr XRF_LAST
	mov	dx, es
	mov	word ptr XRF_LAST, dx
	mov	word ptr es:[XN_PREV], cx
	mov	word ptr es:[XN_NEXT], 0
	jcxz	@@1
	push	ds
	mov	ds, cx
	mov	word ptr ds:[XN_NEXT], dx
	pop	ds
	jmp	short @@2
@@1:	mov	word ptr XRF_FIRST, dx
@@2:	ret
; Opens the XRF file of the node at ES for reading (CF if it cannot).
OPEN_XRF_FILE:	call	CLOSE_XRF_FILE
	mov	word ptr XRF_NAME_SEGMENT, es
	push	es
	pop	ds
	mov	dx, XN_NAME
	xor	al, al
	call	far ptr dosopen
	mov	ax, ss
	mov	ds, ax
	jb	@@1
	mov	word ptr XRF_HANDLE, bx
	clc
@@1:	ret
; Reads the next XRF record: AL = its type, SI = its data, CF at the end of the
; file or when it does not fit in XRF_RECORD.
READ_XRF_RECORD:	mov	dx, offset XRF_RECORD_TYPE
	mov	cx, XRF_HEADER_SIZE
	mov	bx, word ptr XRF_HANDLE
	mov	ax, ds
	call	far ptr dosread
	jb	READ_XRF_RETURN
	cmp	ax, cx
	jb	READ_XRF_RETURN
	mov	cx, word ptr XRF_RECORD_LENGTH
	cmp	cx, XRF_RECORD_MAX
	cmc
	jb	READ_XRF_RETURN
	mov	dx, offset XRF_RECORD
	mov	ax, ds
	call	far ptr dosread
	jb	READ_XRF_RETURN
	cmp	ax, cx
	jb	READ_XRF_RETURN
	mov	si, offset XRF_RECORD
	mov	al, byte ptr XRF_RECORD_TYPE
READ_XRF_RETURN:	ret
CODE	ends
	end
