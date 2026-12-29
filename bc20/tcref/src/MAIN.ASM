; MAIN.ASM: Turbo CREF 2.0 of Borland C++ 2.0 (TCREF.EXE): the start, the command line
; (xrffiles, reffile [options], @response files) and the messages. TCREF.EXE keeps no
; symbols: every name is read from what the code does, and comments mark the
; less certain ones "inferred".

; The program segment prefix (ES at the start).
PSP_MEMORY_TOP	equ	2	; word: the first paragraph past the program's memory
PSP_TAIL_LENGTH	equ	80h	; byte: the length of the command tail
PSP_TAIL	equ	81h	; the command tail
; The stack lives in STK but is addressed from DATA (SS = DS): SP starts here.
STACK_TOP	equ	102Ah
RESPONSE_SIZE	equ	200h	; response files are read in blocks of this size
CRLF	equ	0A0Dh
DIGITS_MAX	equ	32	; READ_NUMBER: the longest number
DIGITS_END	equ	0FFh	; and what ends its digits
; A wrong command line is shown from at most this many characters before the error, at most
; SHOWN_MAX characters of it
SHOWN_BEFORE	equ	55
SHOWN_MAX	equ	75
; DOS functions (INT 21h)
DOS_PRINT		equ	9
DOS_SET_VECTOR		equ	25h
DOS_SWITCH_CHAR		equ	37h
; The columns in the REF buffer (as in REPORT.ASM).
NAME_COLUMN	equ	0
TITLE_COLUMN	equ	108h
SUBTITLE_COLUMN	equ	210h
REFS_COLUMN	equ	318h


	locals
CODE	segment word public 'CODE'
CODE	ends
DOSIO	segment byte public 'CODE'
DOSIO	ends
MAIN	segment byte public 'CODE'
MAIN	ends
DATA	segment word public 'DATA'
DATA	ends
STK	segment para stack 'STACK'
STK	ends
	extrn	FAR_CREF_INIT:far
	extrn	FAR_QUEUE_XRF_FILE:far
	extrn	FAR_CREF:far
	extrn	FAR_CREF_FINISH:far
	extrn	HEAP_INIT:far
	extrn	dosinit:far
	extrn	dosexit:far
	extrn	dosopen:far
	extrn	dosclose:far
	extrn	dosread:far
	extrn	doswrite:far
	extrn	dosseek:far
	extrn	dosdelete:far
	public	msgCopyright, headReferences, headGlobalSymbols, headModule, headModuleSymbols
	public	OPTIONS, SAVED_SP, REPORT_OPTIONS, PAGE_LENGTH, PAGE_WIDTH, ERROR_CODE
	public	REF_BUFFER_POINTER, REF_BUFFER_SEGMENT, REF_BUFFER_END, REF_BUFFER_SIZE, REF_HANDLE, PAGE_NUMBER
	public	PAGE_SECTION, LINE_NUMBER, HEX_VALUE, HEX_VALUE_HIGH, LINES_PER_PAGE, COLUMNS
	public	PAGE_PENDING, LINE_WRAPPED, DEFINED_MARK, REPORT_TITLE, TAB_WIDTH, FREE_HANDLES
	public	COUNTRY_INFO, DATE_SEPARATOR, TIME_SEPARATOR, XRF_FIRST, XRF_LAST, XRF_HANDLE
	public	XRF_NAME_SEGMENT, XRF_RECORD_TYPE, XRF_RECORD_LENGTH, HEAP_FIRST, HASH_SEGMENT, HASH_SIZE
	public	HASH_FREE, HASH_MASK, RESERVE_SIZE, RESERVE_SEGMENT, FILE_TABLE, FILE_TABLE_SEGMENT
	public	FILE_TABLE_SIZE, FILE_COUNT, SYMBOL_TABLE, SYMBOL_TABLE_SEGMENT, SYMBOL_TABLE_SIZE, SYMBOL_COUNT
	public	REFERENCE_TABLE, REFERENCE_TABLE_SEGMENT, REFERENCE_TABLE_SIZE, REFERENCE_COUNT, SYMBOL_INDEX, SYMBOL_INDEX_SEGMENT
	public	SYMBOL_INDEX_SIZE, SYMBOL_INDEX_COUNT, REFERENCE_INDEX, REFERENCE_INDEX_SEGMENT, REFERENCE_INDEX_SIZE, REFERENCE_INDEX_COUNT
	public	MODULE_NAME, XRF_RECORD, nulName, headPage, COLUMN_LAYOUT, COLUMN_WIDTHS, XRF_GLOBAL_HANDLERS, XRF_MODULE_HANDLERS
	extrn	XRF_SKIP_RECORD:near
	extrn	XRF_FILE_RECORD:near
	extrn	XRF_PUBLIC_SYMBOL:near
	extrn	XRF_MODULE_RECORD:near
	extrn	XRF_ANY_SYMBOL:near

MAIN	segment byte public 'CODE'
	assume	cs:MAIN,ds:DATA
; The entry point: set up DS = SS = DATA, note the command tail and the memory,
; show the banner, parse the command line (which runs the whole job), and exit
; with ERROR_LEVEL, deleting the half-written output on an error.
start:	cld
	mov	ax, DATA
	mov	ds, ax
	cli
	mov	ss, ax
	mov	sp, STACK_TOP
	sti
	mov	bx, PSP_TAIL
	mov	word ptr COMMAND_TAIL, bx
	mov	word ptr PSP_SEGMENT, es
	mov	ax, word ptr es:[PSP_MEMORY_TOP]
	mov	word ptr FREE_SEGMENT, ax
	add	bl, byte ptr es:[PSP_TAIL_LENGTH]
	mov	byte ptr es:[bx], 0
	push	ss
	pop	es
	mov	dx, offset msgBanner
	call	putstr
	mov	dx, offset msgCopyright
	call	putstr
	call	init
	mov	ax, word ptr ARG_BUFFER_SEGMENT
	mov	cx, word ptr ARG_BUFFER_SIZE
	push	es
	call	far ptr HEAP_INIT
	pop	es
	call	cmdline
	jb	SHOW_ERROR_CONTEXT
	cmp	word ptr XRF_FILE_COUNT, 0
	jne	CLEANUP_AND_EXIT
	mov	dx, offset msgSyntax
	call	putstr
	mov	byte ptr ERROR_LEVEL, 0
CLEANUP_AND_EXIT:	mov	al, byte ptr ERROR_LEVEL	; delete the output if needed and exit
	cmp	al, 2
	jb	@@1
	mov	dx, offset EXTRA_NAME
	call	far ptr dosdelete
	mov	al, byte ptr ERROR_LEVEL
@@1:	cmp	al, 1
	jb	@@2
	mov	dx, offset REF_NAME
	call	far ptr dosdelete
	mov	al, byte ptr ERROR_LEVEL
@@2:	jmp	far ptr dosexit
; Shows the command line around where parsing stopped (at most 4Bh characters,
; "..." where it is cut), a caret under the place, and "Invalid command line".
SHOW_ERROR_CONTEXT:	push	ds
	push	es
	mov	dx, 0
	mov	es, word ptr ARG_SEGMENT
	lds	ax, dword ptr ARG_POINTER
	mov	bx, ax
	cmp	ax, SHOWN_BEFORE+10
	jb	@@1
	mov	dx, ax
	sub	dx, SHOWN_BEFORE
	mov	bx, SHOWN_BEFORE
	mov	si, dx
	mov	word ptr [si], '..'
	mov	byte ptr [si+2], '.'
@@1:	mov	si, dx
	mov	cx, SHOWN_MAX
@@3:	mov	al, byte ptr [si]
	or	al, al
	je	@@4
	cmp	al, ' '
	jae	@@2
	mov	byte ptr [si], ' '
@@2:	inc	si
	loop	@@3
	mov	word ptr [si], '..'
	mov	word ptr [si+2], '.'
@@4:	push	dx
	push	bx
	call	putstr
	pop	bx
	pop	dx
	pop	ds
	pop	es
	mov	cx, bx
	dec	cx
	mov	ax, ss
	mov	es, ax
	mov	di, offset ITEM_TEXT
	mov	ax, CRLF
	stosw
	mov	al, ' '
	rep stosb
	mov	al, '^'
	stosb
	mov	ax, CRLF
	stosw
	xor	al, al
	stosb
	mov	dx, offset ITEM_TEXT
	call	putstr
	mov	dx, offset msgBadCommandLine
	call	putstr
	mov	byte ptr ERROR_LEVEL, 2
	jmp	CLEANUP_AND_EXIT
; Points INT 23h (Ctrl-C) at CTRL_C_HANDLER.
HOOK_CTRL_C:	push	ds
	push	cs
	pop	ds
	mov	dx, offset CTRL_C_HANDLER
	mov	ax, DOS_SET_VECTOR*256+23h
	int	21h
	pop	ds
	mov	byte ptr BREAK_ALLOWED, 0
	ret
; Ctrl-C: close the files if the job has started, and exit with error level 3.
CTRL_C_HANDLER:	push	ss
	pop	ds
	cmp	byte ptr BREAK_ALLOWED, 0
	je	@@1
	call	far ptr FAR_CREF_FINISH
@@1:	mov	byte ptr ERROR_LEVEL, 3
	jmp	CLEANUP_AND_EXIT
	ret				; never reached
; Upper-cases the letter in AL.
TO_UPPER:	cmp	al, 'a'
	jb	@@1
	cmp	al, 'z'
	ja	@@1
	sub	al, 'a'-'A'
@@1:	ret
; Returns in CX the length of the ASCIIZ string at ES:DI.
STRING_LENGTH:	push	di
	push	di
	xor	al, al
	mov	cx, 0FFFFh
	repne scasb
	dec	di
	pop	ax
	sub	di, ax
	mov	cx, di
	pop	di
	ret
; Copies the ASCIIZ string at DS:SI to ES:DI.
STRING_COPY:	push	si
	push	di
@@1:	lodsb
	stosb
	or	al, al
	jne	@@1
	pop	di
	pop	si
	ret
; ZF if AL is the switch character (with '/', also '-').
IS_SWITCH_CHAR:	cmp	byte ptr SWITCH_CHAR, '/'
	jne	@@1
	cmp	al, '-'
	je	@@2
@@1:	cmp	al, byte ptr SWITCH_CHAR
@@2:	ret
; ZF if AL separates path parts: '\', or '/' unless that is the switch character.
IS_PATH_SEPARATOR:	cmp	al, byte ptr SWITCH_CHAR
	je	@@1
	cmp	al, '/'
	je	@@2
@@1:	cmp	al, '\'
@@2:	ret
; Moves SI from the start of a path to the start of its file name.
FILE_NAME_START:	push	cx
	push	di
	push	es
	mov	ax, ds
	mov	es, ax
	mov	di, si
	xor	al, al
	mov	cx, 0FFFFh
	repne scasb
	dec	di
	std
	xchg	si, di
@@1:	lodsb
	call	IS_PATH_SEPARATOR
	je	@@2
	cmp	si, di
	jae	@@1
@@2:	inc	si
	pop	es
	pop	di
	pop	cx
	cld
	ret
; Moves SI to the '.' of the file name's extension, or to its terminating 0.
FIND_EXTENSION:	lodsb
	or	al, al
	je	@@1
	cmp	al, '.'
	jne	FIND_EXTENSION
@@1:	dec	si
	ret
; Builds at DI a name from the wildcard pattern at SI and the name at BX: '?'
; takes BX's next character, '*' the rest of BX (never called).
EXPAND_WILDCARDS:
@@6:	lodsb
	or	al, al
	je	@@7
	cmp	al, '?'
	je	@@5
	cmp	al, '*'
	je	@@2
	stosb
	jmp	short @@6
@@5:	mov	al, byte ptr [bx]
	inc	bx
	stosb
	jmp	short @@6
@@2:	xchg	si, bx
@@3:	lodsb
	or	al, al
	je	@@4
	stosb
	jmp	short @@3
@@4:	xchg	si, bx
	dec	bx
	jmp	short @@6
@@7:	xor	al, al
	stosb
	ret
; Gives the name at DI the extension at SI if it has none.
ADD_DEFAULT_EXTENSION:	push	si
	push	di
	xchg	si, di
	call	FILE_NAME_START
	call	FIND_EXTENSION
	cmp	byte ptr [si], 0
	jne	@@2
	xchg	si, di
@@1:	lodsb
	stosb
	or	al, al
	jne	@@1
@@2:	pop	di
	pop	si
	ret
; ZF if AL ends a command-line item: a control character, a space, one of
; DELIMITERS, or the switch character.
IS_DELIMITER:	cmp	al, ' '
	ja	@@1
	cmp	al, al
	ret
@@1:	push	cx
	push	di
	mov	di, offset DELIMITERS
	mov	cx, 7
	repne scasb
	je	@@2
	call	IS_SWITCH_CHAR
@@2:	pop	di
	pop	cx
	ret
; ZF if AL ends a file name: a control character, a space, or one of NAME_ENDS.
IS_NAME_END:	cmp	al, ' '
	jbe	@@1
	push	cx
	push	di
	mov	di, offset NAME_ENDS
	mov	cx, 11
	repne scasb
	pop	di
	pop	cx
	ret
@@1:	cmp	al, al
	ret
; Reads a file name into the NAME_BUFFER as ASCIIZ; ZF clear when it was empty.
READ_WORD:	mov	di, word ptr NAME_BUFFER
@@1:	call	PEEK_CHAR
	call	IS_NAME_END
	je	@@2
	call	NEXT_CHAR
	stosb
	jmp	short @@1
@@2:	cmp	di, word ptr NAME_BUFFER
	je	@@3
	mov	byte ptr es:[di], 0
	xor	al, al
	ret
@@3:	xor	al, al
	inc	al
	ret
; Classifies the next command-line item, skipping blanks: AX = 0 at the end,
; 1 a name (read), 2 a switch (its character skipped), 3 a separator (in SEPARATOR).
NEXT_ITEM:	call	PEEK_CHAR
	or	al, al
	je	@@2
	cmp	al, ' '
	ja	@@1
	call	NEXT_CHAR
	jmp	short NEXT_ITEM
@@1:	call	IS_SWITCH_CHAR
	je	@@3
	call	READ_WORD
	je	@@4
	call	NEXT_CHAR
	mov	byte ptr SEPARATOR, al
	mov	ax, 3
	ret
@@2:	mov	ax, 0
	ret
@@3:	call	NEXT_CHAR
	mov	ax, 2
	ret
@@4:	mov	ax, 1
	ret
; Peeks at the next item that is not a switch (switches are skipped): AX as
; NEXT_ITEM, the position left before the item.
NEXT_ARGUMENT:	push	word ptr LAST_CHAR
	call	GET_POSITION
	push	ax
@@1:	call	NEXT_ITEM
	cmp	ax, 2
	jne	@@2
	call	READ_SIZE_OPTION
	pop	ax
	call	GET_POSITION
	push	ax
	jmp	short @@1
@@2:	mov	bx, ax
	pop	ax
	push	bx
	call	SET_POSITION
	pop	ax
	pop	word ptr LAST_CHAR
	ret
; Skips the items up to the next one that is not a switch.
SKIP_OPTIONS:	call	NEXT_ITEM
	cmp	ax, 2
	jne	@@1
	call	READ_SIZE_OPTION
	jmp	short SKIP_OPTIONS
@@1:	ret
; Reads a decimal number, or hex with digits A-F or an 'H' suffix, into AX; CF
; when it is malformed, longer than 32 digits, or not followed by a delimiter.
READ_NUMBER:	push	bp
	sub	sp, DIGITS_MAX
	mov	bp, sp
	push	si
	mov	bl, 10
	xor	si, si
@@2:	push	si
	call	PEEK_CHAR
	call	TO_UPPER
	call	IS_DELIMITER
	pop	si
	je	@@3
	cmp	si, DIGITS_MAX
	jae	@@8
	cmp	al, '0'
	jb	@@3
	cmp	al, '9'
	jbe	@@1
	cmp	al, 'A'
	jb	@@3
	cmp	al, 'F'
	ja	@@3
	mov	bl, 16
	sub	al, 'A'-'9'-1
@@1:	sub	al, '0'
	mov	byte ptr [bp+si], al
	push	si
	call	NEXT_CHAR
	pop	si
	inc	si
	jmp	short @@2
@@3:	mov	byte ptr [bp+si], DIGITS_END
	call	PEEK_CHAR
	call	TO_UPPER
	cmp	al, 'H'
	jne	@@4
	call	NEXT_CHAR
	mov	bl, 16
	jmp	short @@5
@@4:	cmp	bl, 16
	je	@@8
@@5:	call	PEEK_CHAR
	call	IS_DELIMITER
	jne	@@8
	xor	si, si
	xor	bh, bh
	xor	ax, ax
@@6:	cmp	byte ptr [bp+si], DIGITS_END
	je	@@7
	mul	bx
	add	al, byte ptr [bp+si]
	adc	ah, 0
	inc	si
	jmp	short @@6
@@7:	or	si, si
	jne	@@9
@@8:	xor	ax, ax
	stc
	jmp	short @@10
@@9:	clc
@@10:	pop	si
	pushf
	pop	bp
	add	sp, DIGITS_MAX
	push	bp
	popf
	pop	bp
	ret
; Reads the next name into the NAME_BUFFER with DEFAULT_EXTENSION; the first time
; (ADD_EXTENSION) its base name also becomes the default REF_NAME. ZF when read.
NEXT_FILE_NAME:	call	NEXT_ARGUMENT
	cmp	ax, 1
	clc
	jne	@@2
	call	SKIP_OPTIONS
	mov	si, word ptr DEFAULT_EXTENSION
	mov	di, word ptr NAME_BUFFER
	call	ADD_DEFAULT_EXTENSION
	cmp	byte ptr ADD_EXTENSION, 1
	jne	@@1
	mov	si, word ptr NAME_BUFFER
	call	FILE_NAME_START
	mov	di, offset REF_NAME
	call	STRING_COPY
	mov	si, offset REF_NAME
	call	FIND_EXTENSION
	mov	byte ptr [si], 0
	mov	byte ptr ADD_EXTENSION, 0
@@1:	xor	ax, ax
@@2:	ret
; Reads the XRF names of the first field and queues each one.
READ_XRF_NAMES:	call	NEXT_FILE_NAME
	jb	@@1
	jne	@@1
	mov	dx, word ptr NAME_BUFFER
	inc	word ptr XRF_FILE_COUNT
	push	es
	call	far ptr FAR_QUEUE_XRF_FILE
	pop	es
	jae	READ_XRF_NAMES
	call	fatal
	jmp	CLEANUP_AND_EXIT
@@1:	xor	ax, ax
	ret
; Reads the name of the next comma-separated field, if there is one.
READ_REF_NAME:	call	NEXT_ARGUMENT
	cmp	ax, 3
	jne	@@1
	cmp	byte ptr SEPARATOR, ','
	jne	@@2
	call	SKIP_OPTIONS
	call	NEXT_ARGUMENT
@@1:	cmp	ax, 1
	jne	@@2
	call	NEXT_FILE_NAME
@@2:	xor	ax, ax
	ret
; Handles one switch: /c (case), /r (module report), /p# and /w# (page length and
; width); /x /m /s /i /l /n /d /v are accepted and ignored. CF after an error
; message.
option:	mov	al, byte ptr SWITCH_CHAR
	mov	byte ptr OPTION_TEXT, al
	call	NEXT_CHAR
	mov	byte ptr OPTION_TEXT_2, al
	call	TO_UPPER
	cmp	al, 0
	je	@@1
	cmp	al, 'C'
	je	@@3
	cmp	al, 'R'
	je	@@4
	cmp	al, 'P'
	je	@@5
	cmp	al, 'W'
	je	@@6
	cmp	al, 'X'
	je	@@2
	cmp	al, 'M'
	je	@@2
	cmp	al, 'S'
	je	@@2
	cmp	al, 'I'
	je	@@2
	cmp	al, 'L'
	je	@@2
	cmp	al, 'N'
	je	@@2
	cmp	al, 'D'
	je	@@2
	cmp	al, 'V'
	je	@@2
	mov	byte ptr OPTION_CHAR, al
	mov	dx, offset msgBadSwitch
	call	putstr
	stc
	ret
@@1:	mov	dx, offset msgNoSwitchChar
	call	putstr
	stc
	ret
@@2:	clc
	ret
@@3:	or	byte ptr OPTIONS, 1
	ret
@@4:	or	byte ptr OPTIONS, 2
	ret
@@5:	mov	word ptr NAME_BUFFER, offset ITEM_TEXT
	call	READ_NUMBER
	jb	@@7
	mov	word ptr PAGE_LENGTH, ax
	ret
@@6:	mov	word ptr NAME_BUFFER, offset ITEM_TEXT
	call	READ_NUMBER
	jb	@@7
	mov	word ptr PAGE_WIDTH, ax
	ret
@@7:	mov	dx, offset msgBadNumber
	call	putstr
	mov	byte ptr OPTION_TEXT_END, 0
	mov	dx, offset OPTION_TEXT
	call	putstr
	mov	dx, offset msgNewLine
	call	putstr
	stc
	ret
; Skips a switch, with the number after /p or /w.
READ_SIZE_OPTION:	call	NEXT_CHAR
	call	TO_UPPER
	cmp	al, 'P'
	je	@@1
	cmp	al, 'W'
	je	@@1
	clc
	ret
@@1:	push	word ptr NAME_BUFFER
	mov	word ptr NAME_BUFFER, offset ITEM_TEXT
	call	READ_NUMBER
	pop	word ptr NAME_BUFFER
	clc
	ret
; First pass over the whole command line: handle every switch, then go back.
SCAN_OPTIONS:	call	GET_POSITION
	push	ax
@@1:	call	PEEK_CHAR
	or	al, al
	je	@@2
	call	NEXT_ITEM
	cmp	ax, 2
	jne	@@1
	push	word ptr NAME_BUFFER
	call	option
	pop	word ptr NAME_BUFFER
	jae	@@1
	pop	ax
	ret
@@2:	pop	ax
	jmp	SET_POSITION
; Parses "xrffiles, reffile [options]" and runs the job: switches first, then
; the CREF tables, the XRF names, the REF name, and the cross-reference.
cmdline:	mov	byte ptr IN_RESPONSE_FILE, 1
	xor	ax, ax
	mov	word ptr XRF_FILE_COUNT, ax
	mov	byte ptr ITEM_TEXT, al
	mov	byte ptr REF_NAME, al
	mov	byte ptr EXTRA_NAME, al
	mov	word ptr NAME_BUFFER, offset ITEM_TEXT
	call	SCAN_OPTIONS
	jb	@@1
	push	es
	mov	bx, word ptr HASH_SLOTS
	call	far ptr FAR_CREF_INIT
	pop	es
	jae	PARSE_FILE_NAMES
	jmp	CMDLINE_FATAL
@@1:	clc
	ret
; The rest of cmdline.
PARSE_NAMES_FAILED:	jmp	CMDLINE_RETURN
PARSE_FILE_NAMES:	mov	byte ptr BREAK_ALLOWED, 1	; the switches are done: read the file names
	mov	word ptr NAME_BUFFER, offset ITEM_TEXT
	mov	word ptr DEFAULT_EXTENSION, offset xrfExtension
	call	READ_XRF_NAMES
	jb	PARSE_NAMES_FAILED
	jne	PARSE_NAMES_FAILED
	mov	word ptr NAME_BUFFER, offset REF_NAME
	mov	word ptr DEFAULT_EXTENSION, offset refExtension
	call	READ_REF_NAME
	mov	si, offset REF_NAME
	mov	di, offset EXTRA_NAME
	call	STRING_COPY
	mov	si, offset EXTRA_NAME
	call	FILE_NAME_START
	call	FIND_EXTENSION
	mov	byte ptr [si], 0
	mov	word ptr NAME_BUFFER, offset EXTRA_NAME
	mov	word ptr DEFAULT_EXTENSION, offset refExtension
	call	READ_REF_NAME
	mov	word ptr NAME_BUFFER, offset ITEM_TEXT
	mov	word ptr DEFAULT_EXTENSION, offset xrfExtension
	call	NEXT_ARGUMENT
	cmp	ax, 3
	jne	@@1
	cmp	byte ptr SEPARATOR, ','
	jne	@@2
	call	SKIP_OPTIONS
	call	NEXT_ARGUMENT
@@1:	cmp	ax, 1
	jne	@@2
	call	NEXT_FILE_NAME
	jmp	short @@1
@@2:	mov	byte ptr IN_RESPONSE_FILE, 0
	call	NEXT_ARGUMENT
	cmp	ax, 3
	jne	@@3
	cmp	byte ptr SEPARATOR, ';'
	jne	@@3
	call	SKIP_OPTIONS
	call	NEXT_ARGUMENT
@@3:	cmp	ax, 0
	jne	CMDLINE_FAILED
	mov	si, offset refExtension
	mov	di, offset REF_NAME
	call	ADD_DEFAULT_EXTENSION
	cmp	word ptr XRF_FILE_COUNT, 0
	je	CMDLINE_RETURN
	mov	dx, offset REF_NAME
	mov	bx, offset msgBanner
	push	es
	call	far ptr FAR_CREF
	pop	es
	jb	CMDLINE_FATAL
	clc
	ret
CMDLINE_FATAL:	call	fatal	; a fatal error from CREF
	jmp	CLEANUP_AND_EXIT
CMDLINE_FAILED:	call	SKIP_OPTIONS	; something follows the last field
	stc
CMDLINE_RETURN:	ret
; Shows the CX-byte message at SI, of severity AL (-1 to 2), raising ERROR_LEVEL
; to match (never called).
SHOW_MESSAGE:	inc	al
	mov	bl, al
	xor	bh, bh
	mov	al, byte ptr ERROR_LEVELS[bx]
	call	SET_ERROR_LEVEL
	mov	dx, si
	mov	bx, 1
	mov	ax, ds
	call	far ptr doswrite
	mov	ax, ss
	mov	es, ax
	mov	dx, offset msgNewLineAfterError
	call	putstr
	clc
	ret
; Writes the ASCIIZ string at DS:DX to standard output.
putstr:	push	si
	push	di
	mov	si, dx
	mov	di, dx
	push	ds
	pop	es
	call	STRING_LENGTH
	mov	bx, 1
	mov	ax, ds
	call	far ptr doswrite
	pop	di
	pop	si
	ret
; Copies the command tail to the ARG buffer (just past the stack), expanding
; each @file in place, and takes the buffer's paragraphs from the free memory.
BUILD_ARG_TEXT:	push	ds
	push	es
	mov	ax, word ptr ARG_BUFFER_SEGMENT
	mov	es, ax
	xor	di, di
	mov	word ptr ARG_SEGMENT, ax
	mov	word ptr ARG_POINTER, di
	mov	byte ptr LAST_CHAR, 0
	lds	si, dword ptr COMMAND_TAIL
@@2:	lodsb
	and	al, al
	je	@@3
	cmp	al, '@'
	je	@@1
	stosb
	jmp	short @@2
@@1:	call	COPY_RESPONSE_WORD
	call	respfile
	jmp	short @@2
@@3:	stosb
	mov	bx, di
	add	bx, 15
	mov	cl, 4
	shr	bx, cl
	pop	es
	pop	ds
	add	word ptr ARG_BUFFER_SEGMENT, bx
	sub	word ptr ARG_BUFFER_SIZE, bx
	ret
; Copies the response file named in ITEM_TEXT to ES:DI, 200h bytes at a time,
; following nested @files (recursively, after seeking back); a fatal error when
; it cannot be read.
respfile:	push	si
	push	ds
	mov	ax, ss
	mov	ds, ax
	mov	dx, offset ITEM_TEXT
	mov	al, 0
	call	far ptr dosopen
	jb	@@6
@@3:	mov	cx, RESPONSE_SIZE
	mov	dx, offset RESPONSE_BUFFER
	mov	ax, ds
	call	far ptr dosread
	jb	@@5
	mov	bx, ax
	mov	byte ptr RESPONSE_BUFFER[bx], 0
	mov	si, offset RESPONSE_BUFFER
@@2:	lodsb
	and	al, al
	je	@@4
	cmp	al, '@'
	je	@@1
	stosb
	cmp	si, offset RESPONSE_END
	je	@@3
	jmp	short @@2
@@1:	mov	dx, cx
	neg	dx
	mov	cx, 0FFFFh
	mov	al, 1
	call	far ptr dosseek
	mov	cx, RESPONSE_SIZE
	mov	dx, offset RESPONSE_BUFFER
	mov	ax, ds
	call	far ptr dosread
	mov	bx, ax
	mov	byte ptr RESPONSE_BUFFER[bx], 0
	call	COPY_RESPONSE_WORD
	call	respfile
	jmp	short @@2
@@4:	call	far ptr dosclose
	pop	ds
	pop	si
	ret
@@5:	call	far ptr dosclose
@@6:	mov	ax, ss
	mov	ds, ax
	mov	es, ax
	mov	dx, offset msgNoResponseFile
	call	putstr
	mov	dx, offset ITEM_TEXT
	call	putstr
	mov	dx, offset msgNewLineAfterFile
	call	putstr
	mov	byte ptr ERROR_LEVEL, 2
	jmp	CLEANUP_AND_EXIT
; Copies the @file name at DS:SI (up to a delimiter) to ITEM_TEXT.
COPY_RESPONSE_WORD:	push	di
	push	es
	mov	ax, ss
	mov	es, ax
	mov	di, offset ITEM_TEXT
@@1:	mov	al, byte ptr [si]
	and	al, al
	je	@@2
	push	ds
	mov	dx, ss
	mov	ds, dx
	call	IS_DELIMITER
	pop	ds
	je	@@2
	movsb
	jmp	short @@1
@@2:	xor	al, al
	stosb
	pop	es
	pop	di
	ret
; Reads the next command-line character into AL (0 at the end stays put); in a
; response file '+' and line ends become blanks, or ',' when a field ends there.
NEXT_CHAR:	push	ds
	lds	si, dword ptr ARG_POINTER
	lodsb
	pop	ds
	mov	ah, al
	cmp	byte ptr IN_RESPONSE_FILE, 1
	jne	NEXT_CHAR_STORE
	cmp	al, '+'
	je	NEXT_CHAR_PLUS
	cmp	al, 13
	je	NEXT_CHAR_EOL
NEXT_CHAR_STORE:	mov	byte ptr LAST_CHAR, ah	; remember the character, step past it
	or	al, al
	je	@@1
	inc	word ptr ARG_POINTER
@@1:	ret
NEXT_CHAR_PLUS:	mov	al, ' '	; '+' in a response file: a blank
	jmp	short NEXT_CHAR_STORE
NEXT_CHAR_EOL:	mov	al, ' '	; a line end: a blank, or ',' if no field ended
	cmp	byte ptr LAST_CHAR, '+'
	je	NEXT_CHAR_STORE
	cmp	byte ptr LAST_CHAR, ','
	je	NEXT_CHAR_STORE
	cmp	byte ptr LAST_CHAR, ' '
	je	NEXT_CHAR_STORE
	mov	al, ','
	jmp	short NEXT_CHAR_STORE
; Returns the next command-line character without moving past it.
PEEK_CHAR:	push	word ptr LAST_CHAR
	push	word ptr ARG_POINTER
	call	NEXT_CHAR
	pop	word ptr ARG_POINTER
	pop	word ptr LAST_CHAR
	ret
; Returns the command-line position in AX.
GET_POSITION:	mov	ax, word ptr ARG_POINTER
	ret
; Sets the command-line position to AX.
SET_POSITION:	mov	word ptr ARG_POINTER, ax
	ret
; Raises ERROR_LEVEL to AL.
SET_ERROR_LEVEL:	cmp	al, byte ptr ERROR_LEVEL
	jbe	@@1
	mov	byte ptr ERROR_LEVEL, al
@@1:	ret
; Shows "**Fatal** " and the message for ERROR_CODE; error level 2.
fatal:	mov	bl, byte ptr ERROR_CODE
	xor	bh, bh
	shl	bx, 1
	mov	dx, word ptr ERROR_MESSAGES[bx]
	or	dx, dx
	je	@@1
	push	dx
	mov	dx, offset msgFatal
	call	putstr
	pop	dx
	call	putstr
@@1:	mov	al, 2
	call	SET_ERROR_LEVEL
	stc
	ret
; Puts the ARG buffer just past the stack, checks DOS, hooks Ctrl-C, gathers the
; command line, sets the defaults (62 lines by 132 columns) and reads the switch
; character.
init:	mov	ax, STACK_TOP
	add	ax, 15
	mov	cl, 4
	shr	ax, cl
	mov	cx, ds
	add	ax, cx
	mov	word ptr ARG_BUFFER_SEGMENT, ax
	mov	ax, word ptr FREE_SEGMENT
	sub	ax, word ptr ARG_BUFFER_SEGMENT
	mov	word ptr ARG_BUFFER_SIZE, ax
	push	es
	call	far ptr dosinit
	pop	es
	jb	baddos
	call	HOOK_CTRL_C
	call	BUILD_ARG_TEXT
	mov	word ptr PAGE_LENGTH, 62
	mov	word ptr PAGE_WIDTH, 132
	mov	word ptr OPTIONS, 0
	mov	ax, DOS_SWITCH_CHAR*256
	int	21h
	mov	byte ptr SWITCH_CHAR, dl
	ret
; DOS 1: show the message and end through the PSP's INT 20h (RETF to PSP:0).
baddos:	push	word ptr PSP_SEGMENT
	xor	ax, ax
	push	ax
	push	ss
	pop	ds
	mov	dx, offset msgWrongDos
	mov	ah, DOS_PRINT
	int	21h
	retf
MAIN	ends

DATA	segment word public 'DATA'
	assume	cs:DATA,ds:DATA
; A signature and the program's name, as Borland's tools carry for their
; install/patch program to find (inferred).
	db	'$*$*$*', 1, 3, 0, 2
programId	db	'TURBOCREF', 0
OPTIONS	db	0, 0		; bit 0: /c (case matters), bit 1: /r (module report)
ERROR_LEVEL	db	0		; the exit code: 1 warning, 2 fatal, 3 Ctrl-C
SWITCH_CHAR	db	'/'		; DOS's switch character (INT 21h AX=3700h)
HASH_SLOTS	dw	1FFFh		; the hash table's size asked of CREF_INIT
SEPARATOR	db	0		; the separator NEXT_ITEM last found
ADD_EXTENSION	db	1		; 1 until the first XRF name gave REF_NAME
xrfExtension	db	'.XRF', 0
refExtension	db	'.REF', 0
msgBanner	db	'Turbo CREF  Version 2.0', 0
msgCopyright	db	'  Copyright (c) 1988, 1991 Borland International', 13, 10, 13, 10, 0
msgNewLine	db	13, 10, 0
msgBadCommandLine	db	'**Fatal** Invalid command line', 13, 10, 0
msgNoSwitchChar	db	'**Fatal** Missing switch character', 13, 10, 0
msgBadSwitch	db	'**Fatal** Bad switch: /'
OPTION_CHAR	db	0, 13, 10, 0
msgBadNumber	db	'**Fatal** Invalid number after ', 0
msgNoResponseFile	db	"**Fatal** Can't find @file ", 0
msgNewLineAfterFile	db	13, 10, 0
msgWrongDos	db	'**Fatal** Incorrect DOS version', 13, 10, '$'
msgSyntax	db	'Syntax:  TCREF xrffiles, reffile [options]', 13, 10, 13, 10, '@xxxx indicates use response file xxxx', 13, 10
	db	'Options:', 13, 10
	db	'         /c  = lower case significant in symbols', 13, 10
	db	'         /r  = full module level report', 13, 10
	db	'         /p# = page length (# in lines)', 13, 10
	db	'         /w# = page width  (# in characters)', 13, 10, 0
msgFatal	db	'**Fatal** ', 0
; The message for each ERROR_CODE (0-5), shown by fatal.
ERROR_MESSAGES	dw	msgInternalError, msgOutOfMemory, msgWriteError
	dw	msgBadFormat, msgHashFull, msgTableFull
msgInternalError	db	'Internal undefined error', 13, 10, 0
msgOutOfMemory	db	'Out of memory', 13, 10, 0
msgWriteError	db	"Can't write REF file", 13, 10, 0
msgBadFormat	db	'Invalid file format', 13, 10, 0
msgHashFull	db	'Maximum hash space exceeded', 13, 10, 0
msgTableFull	db	'Array overflowed 64K', 13, 10, 0
DELIMITERS	db	' ,;=+[]'	; IS_DELIMITER's list (7)
NAME_ENDS	db	'/+;[]"|<>=,'	; IS_NAME_END's list (11)
msgNewLineAfterError	db	13, 10, 0
ERROR_LEVELS	db	0, 0, 1, 2	; SHOW_MESSAGE: the error level of severity -1 to 2
; The REF columns (REPORT.ASM): offset in the REF buffer, width, gap after it.
COLUMN_LAYOUT	dw	NAME_COLUMN
	db	15h, 2
	dw	TITLE_COLUMN
	db	3Ch, 2
	dw	SUBTITLE_COLUMN
	db	60h, 0
	dw	REFS_COLUMN
	db	0, 1
	dw	-1
; SET_COLUMN_WIDTHS: column, the page width's share (width * 100 / this; -1 for
; the last column, which takes what is left), maximum, minimum.
COLUMN_WIDTHS	dw	NAME_COLUMN, 250
	db	40, 20
	dw	REFS_COLUMN, -1
	db	3, 40
headPage	db	'Page ', 0
headGlobalSymbols	db	'Global Symbol Name', 0
headModule	db	'Module "', 0
headModuleSymbols	db	'" Symbol Name', 0
headReferences	db	'Cref (defined at #)', 0
nulName	db	'NUL', 0
; How cref reads each XRF record type: 0 the module name, 1 (skipped), 2 a source
; file name, 3 a symbol with its references.
XRF_GLOBAL_HANDLERS	dw	XRF_SKIP_RECORD, XRF_SKIP_RECORD, XRF_FILE_RECORD, XRF_PUBLIC_SYMBOL
XRF_MODULE_HANDLERS	dw	XRF_MODULE_RECORD, XRF_SKIP_RECORD, XRF_FILE_RECORD, XRF_ANY_SYMBOL
ARG_POINTER	db	2 dup (?)
ARG_SEGMENT	db	2 dup (?)
LAST_CHAR	db	1 dup (?)
IN_RESPONSE_FILE	db	1 dup (?)
BREAK_ALLOWED	db	2 dup (?)
ARG_BUFFER_SEGMENT	db	2 dup (?)
ARG_BUFFER_SIZE	db	2 dup (?)
XRF_FILE_COUNT	db	2 dup (?)
COMMAND_TAIL	db	2 dup (?)
PSP_SEGMENT	db	2 dup (?)
FREE_SEGMENT	db	2 dup (?)
NAME_BUFFER	db	2 dup (?)
DEFAULT_EXTENSION	db	2 dup (?)
OPTION_TEXT	db	1 dup (?)	; a bad /p or /w switch, for its message:
OPTION_TEXT_2	db	1 dup (?)	;   the switch character and the letter,
OPTION_TEXT_END	db	3 dup (?)	;   then a 0
ITEM_TEXT	db	50h dup (?)	; the current item: an XRF name, a number, an @file name
REF_NAME	db	50h dup (?)	; the REF file's name
EXTRA_NAME	db	50h dup (?)	; the third field's name (inferred: TLINK-style; never opened)
RESPONSE_BUFFER	db	RESPONSE_SIZE dup (?)	; a block of a response file
RESPONSE_END	db	1 dup (?)	; room for its terminating 0
SAVED_SP	db	2 dup (?)
REPORT_OPTIONS	db	2 dup (?)
PAGE_LENGTH	db	2 dup (?)
PAGE_WIDTH	db	2 dup (?)
ERROR_CODE	db	2 dup (?)
REF_BUFFER_POINTER	db	2 dup (?)
REF_BUFFER_SEGMENT	db	2 dup (?)
REF_BUFFER_END	db	2 dup (?)
REF_BUFFER_SIZE	db	2 dup (?)
REF_HANDLE	db	2 dup (?)
PAGE_NUMBER	db	2 dup (?)
PAGE_SECTION	db	2 dup (?)
LINE_NUMBER	db	2 dup (?)
HEX_VALUE	db	2 dup (?)	; scratch for PUT_HEX_NUMBER, low word
HEX_VALUE_HIGH	db	2 dup (?)	; and high word
LINES_PER_PAGE	db	2 dup (?)
COLUMNS	db	2 dup (?)
PAGE_PENDING	db	1 dup (?)
LINE_WRAPPED	db	1 dup (?)
DEFINED_MARK	db	2 dup (?)
REPORT_TITLE	db	2 dup (?)
TAB_WIDTH	db	2 dup (?)
FREE_HANDLES	db	2 dup (?)	; file handles free at the start (dosinit)
COUNTRY_INFO	db	11 dup (?)	; DOS country information (32 bytes here, DOS 3 writes 34)
DATE_SEPARATOR	db	2 dup (?)
TIME_SEPARATOR	db	13h dup (?)
XRF_FIRST	db	2 dup (?)
XRF_LAST	db	2 dup (?)
XRF_HANDLE	db	2 dup (?)
XRF_NAME_SEGMENT	db	2 dup (?)
XRF_RECORD_TYPE	db	1 dup (?)
XRF_RECORD_LENGTH	db	2 dup (?)
XRF_RECORD	db	401h dup (?)	; the record's data
HEAP_FIRST	db	2 dup (?)
HASH_SEGMENT	db	2 dup (?)
HASH_SIZE	db	2 dup (?)
HASH_FREE	db	2 dup (?)
HASH_MASK	db	2 dup (?)
RESERVE_SIZE	db	2 dup (?)
RESERVE_SEGMENT	db	2 dup (?)
FILE_TABLE	db	2 dup (?)
FILE_TABLE_SEGMENT	db	2 dup (?)
FILE_TABLE_SIZE	db	4 dup (?)
FILE_COUNT	db	2 dup (?)
SYMBOL_TABLE	db	2 dup (?)
SYMBOL_TABLE_SEGMENT	db	2 dup (?)
SYMBOL_TABLE_SIZE	db	4 dup (?)
SYMBOL_COUNT	db	2 dup (?)
REFERENCE_TABLE	db	2 dup (?)
REFERENCE_TABLE_SEGMENT	db	2 dup (?)
REFERENCE_TABLE_SIZE	db	4 dup (?)
REFERENCE_COUNT	db	2 dup (?)
SYMBOL_INDEX	db	2 dup (?)
SYMBOL_INDEX_SEGMENT	db	2 dup (?)
SYMBOL_INDEX_SIZE	db	4 dup (?)
SYMBOL_INDEX_COUNT	db	2 dup (?)
REFERENCE_INDEX	db	2 dup (?)
REFERENCE_INDEX_SEGMENT	db	2 dup (?)
REFERENCE_INDEX_SIZE	db	4 dup (?)
REFERENCE_INDEX_COUNT	db	2 dup (?)
MODULE_NAME	db	0FAh dup (?)	; a name as ASCIIZ (CREF also keeps two words at
				; MODULE_NAME+100h and +102h, past DATA's end)
DATA	ends

STK	segment para stack 'STACK'
	assume	cs:STK,ds:DATA
	db	40Ah dup (?)
STK	ends
	end	start
