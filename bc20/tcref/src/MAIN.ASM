; MAIN.ASM: Turbo CREF 2.0 of Borland C++ 2.0 (TCREF.EXE): the start, the command line
; (xrffiles, reffile [options], @response files) and the messages. TCREF.EXE keeps no
; symbols: the names are descriptive, and names like L01624 or ARG_POINTER are addresses
; (linear in the image, or offsets in DATA).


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
	public	s_Copyright_c_1988, s_Cref_defined_at, s_Global_Symbol_Name, s_Module, s_Symbol_Name
	public	OPTIONS, SAVED_SP, REPORT_OPTIONS, PAGE_LENGTH, PAGE_WIDTH, ERROR_CODE
	public	REF_BUFFER_POINTER, REF_BUFFER_SEGMENT, REF_BUFFER_END, REF_BUFFER_SIZE, REF_HANDLE, PAGE_NUMBER
	public	PAGE_SECTION, LINE_NUMBER, REF_WRITTEN, REF_WRITE_OFFSET, LINES_PER_PAGE, COLUMNS
	public	PAGE_PENDING, LINE_WRAPPED, DEFINED_MARK, REPORT_TITLE, TAB_WIDTH, DOS_VERSION
	public	COUNTRY_INFO, DATE_SEPARATOR, TIME_SEPARATOR, XRF_FIRST, XRF_LAST, XRF_HANDLE
	public	XRF_NAME_SEGMENT, XRF_RECORD_TYPE, XRF_RECORD_LENGTH, HEAP_FIRST, HASH_SEGMENT, HASH_SIZE
	public	HASH_FREE, HASH_MASK, RESERVE_SIZE, RESERVE_SEGMENT, FILE_TABLE, FILE_TABLE_SEGMENT
	public	FILE_TABLE_SIZE, FILE_COUNT, SYMBOL_TABLE, SYMBOL_TABLE_SEGMENT, SYMBOL_TABLE_SIZE, SYMBOL_COUNT
	public	REFERENCE_TABLE, REFERENCE_TABLE_SEGMENT, REFERENCE_TABLE_SIZE, REFERENCE_COUNT, SYMBOL_INDEX, SYMBOL_INDEX_SEGMENT
	public	SYMBOL_INDEX_SIZE, SYMBOL_INDEX_COUNT, REFERENCE_INDEX, REFERENCE_INDEX_SEGMENT, REFERENCE_INDEX_SIZE, REFERENCE_INDEX_COUNT
	public	MODULE_NAME

MAIN	segment byte public 'CODE'
	assume	cs:MAIN,ds:DATA
start:	cld
	mov	ax, DATA
	mov	ds, ax
	cli
	mov	ss, ax
	mov	sp, 102Ah
	sti
	mov	bx, 81h
	mov	word ptr COMMAND_TAIL, bx
	mov	word ptr PSP_SEGMENT, es
	mov	ax, word ptr es:[2]
	mov	word ptr FREE_SEGMENT, ax
	add	bl, byte ptr es:[80h]
	mov	byte ptr es:[bx], 0
	push	ss
	pop	es
	mov	dx, offset s_Turbo_CREF_Version
	call	putstr
	mov	dx, offset s_Copyright_c_1988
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
	mov	dx, offset s_Syntax_TCREF_xrffile
	call	putstr
	mov	byte ptr ERROR_LEVEL, 0
CLEANUP_AND_EXIT:	mov	al, byte ptr ERROR_LEVEL
	cmp	al, 2
	jb	@@1
	mov	dx, 43Dh
	call	far ptr dosdelete
	mov	al, byte ptr ERROR_LEVEL
@@1:	cmp	al, 1
	jb	@@2
	mov	dx, 3EDh
	call	far ptr dosdelete
	mov	al, byte ptr ERROR_LEVEL
@@2:	jmp	far ptr dosexit
SHOW_ERROR_CONTEXT:	push	ds
	push	es
	mov	dx, 0
	mov	es, word ptr ARG_SEGMENT
	lds	ax, dword ptr ARG_POINTER
	mov	bx, ax
	cmp	ax, 41h
	jb	@@1
	mov	dx, ax
	sub	dx, 37h
	mov	bx, 37h
	mov	si, dx
	mov	word ptr [si], 2E2Eh
	mov	byte ptr [si+2], 2Eh
@@1:	mov	si, dx
	mov	cx, 4Bh
@@3:	mov	al, byte ptr [si]
	or	al, al
	je	@@4
	cmp	al, 20h
	jae	@@2
	mov	byte ptr [si], 20h
@@2:	inc	si
	loop	@@3
	mov	word ptr [si], 2E2Eh
	mov	word ptr [si+2], 2Eh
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
	mov	di, 39Dh
	mov	ax, 0A0Dh
	stosw
	mov	al, 20h
	rep stosb
	mov	al, 5Eh
	stosb
	mov	ax, 0A0Dh
	stosw
	xor	al, al
	stosb
	mov	dx, 39Dh
	call	putstr
	mov	dx, offset s_Fatal_Invalid_comman
	call	putstr
	mov	byte ptr ERROR_LEVEL, 2
	jmp	CLEANUP_AND_EXIT
HOOK_CTRL_C:	push	ds
	push	cs
	pop	ds
	mov	dx, 116h
	mov	ax, 2523h
	int	21h
	pop	ds
	mov	byte ptr BREAK_ALLOWED, 0
	ret
	push	ss
	pop	ds
	cmp	byte ptr BREAK_ALLOWED, 0
	je	@@1
	call	far ptr FAR_CREF_FINISH
@@1:	mov	byte ptr ERROR_LEVEL, 3
	jmp	CLEANUP_AND_EXIT
	ret
TO_UPPER:	cmp	al, 61h
	jb	@@1
	cmp	al, 7Ah
	ja	@@1
	sub	al, 20h
@@1:	ret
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
STRING_COPY:	push	si
	push	di
@@1:	lodsb
	stosb
	or	al, al
	jne	@@1
	pop	di
	pop	si
	ret
IS_SWITCH_CHAR:	cmp	byte ptr SWITCH_CHAR, 2Fh
	jne	@@1
	cmp	al, 2Dh
	je	@@2
@@1:	cmp	al, byte ptr SWITCH_CHAR
@@2:	ret
IS_PATH_SEPARATOR:	cmp	al, byte ptr SWITCH_CHAR
	je	@@1
	cmp	al, 2Fh
	je	@@2
@@1:	cmp	al, 5Ch
@@2:	ret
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
FIND_EXTENSION:	lodsb
	or	al, al
	je	@@1
	cmp	al, 2Eh
	jne	FIND_EXTENSION
@@1:	dec	si
	ret
@@6:	lodsb
	or	al, al
	je	@@7
	cmp	al, 3Fh
	je	@@5
	cmp	al, 2Ah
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
IS_DELIMITER:	cmp	al, 20h
	ja	@@1
	cmp	al, al
	ret
@@1:	push	cx
	push	di
	mov	di, offset s_02F1
	mov	cx, 7
	repne scasb
	je	@@2
	call	IS_SWITCH_CHAR
@@2:	pop	di
	pop	cx
	ret
IS_NAME_END:	cmp	al, 20h
	jbe	@@1
	push	cx
	push	di
	mov	di, 2F8h
	mov	cx, 11
	repne scasb
	pop	di
	pop	cx
	ret
@@1:	cmp	al, al
	ret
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
NEXT_ITEM:	call	PEEK_CHAR
	or	al, al
	je	@@2
	cmp	al, 20h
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
SKIP_OPTIONS:	call	NEXT_ITEM
	cmp	ax, 2
	jne	@@1
	call	READ_SIZE_OPTION
	jmp	short SKIP_OPTIONS
@@1:	ret
READ_NUMBER:	push	bp
	sub	sp, 20h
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
	cmp	si, 20h
	jae	@@8
	cmp	al, 30h
	jb	@@3
	cmp	al, 39h
	jbe	@@1
	cmp	al, 41h
	jb	@@3
	cmp	al, 46h
	ja	@@3
	mov	bl, 10h
	sub	al, 7
@@1:	sub	al, 30h
	mov	byte ptr [bp+si], al
	push	si
	call	NEXT_CHAR
	pop	si
	inc	si
	jmp	short @@2
@@3:	mov	byte ptr [bp+si], 0FFh
	call	PEEK_CHAR
	call	TO_UPPER
	cmp	al, 48h
	jne	@@4
	call	NEXT_CHAR
	mov	bl, 10h
	jmp	short @@5
@@4:	cmp	bl, 10h
	je	@@8
@@5:	call	PEEK_CHAR
	call	IS_DELIMITER
	jne	@@8
	xor	si, si
	xor	bh, bh
	xor	ax, ax
@@6:	cmp	byte ptr [bp+si], 0FFh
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
	add	sp, 20h
	push	bp
	popf
	pop	bp
	ret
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
	mov	di, 3EDh
	call	STRING_COPY
	mov	si, 3EDh
	call	FIND_EXTENSION
	mov	byte ptr [si], 0
	mov	byte ptr ADD_EXTENSION, 0
@@1:	xor	ax, ax
@@2:	ret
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
READ_REF_NAME:	call	NEXT_ARGUMENT
	cmp	ax, 3
	jne	@@1
	cmp	byte ptr SEPARATOR, 2Ch
	jne	@@2
	call	SKIP_OPTIONS
	call	NEXT_ARGUMENT
@@1:	cmp	ax, 1
	jne	@@2
	call	NEXT_FILE_NAME
@@2:	xor	ax, ax
	ret
option:	mov	al, byte ptr SWITCH_CHAR
	mov	byte ptr OPTION_TEXT, al
	call	NEXT_CHAR
	mov	byte ptr OPTION_TEXT_2, al
	call	TO_UPPER
	cmp	al, 0
	je	@@1
	cmp	al, 43h
	je	@@3
	cmp	al, 52h
	je	@@4
	cmp	al, 50h
	je	@@5
	cmp	al, 57h
	je	@@6
	cmp	al, 58h
	je	@@2
	cmp	al, 4Dh
	je	@@2
	cmp	al, 53h
	je	@@2
	cmp	al, 49h
	je	@@2
	cmp	al, 4Ch
	je	@@2
	cmp	al, 4Eh
	je	@@2
	cmp	al, 44h
	je	@@2
	cmp	al, 56h
	je	@@2
	mov	byte ptr OPTION_CHAR, al
	mov	dx, offset s_Fatal_Bad_switch
	call	putstr
	stc
	ret
@@1:	mov	dx, offset s_Fatal_Missing_switch
	call	putstr
	stc
	ret
@@2:	clc
	ret
@@3:	or	byte ptr OPTIONS, 1
	ret
@@4:	or	byte ptr OPTIONS, 2
	ret
@@5:	mov	word ptr NAME_BUFFER, 39Dh
	call	READ_NUMBER
	jb	@@7
	mov	word ptr PAGE_LENGTH, ax
	ret
@@6:	mov	word ptr NAME_BUFFER, 39Dh
	call	READ_NUMBER
	jb	@@7
	mov	word ptr PAGE_WIDTH, ax
	ret
@@7:	mov	dx, offset s_Fatal_Invalid_number
	call	putstr
	mov	byte ptr OPTION_TEXT_END, 0
	mov	dx, 398h
	call	putstr
	mov	dx, 75h
	call	putstr
	stc
	ret
READ_SIZE_OPTION:	call	NEXT_CHAR
	call	TO_UPPER
	cmp	al, 50h
	je	@@1
	cmp	al, 57h
	je	@@1
	clc
	ret
@@1:	push	word ptr NAME_BUFFER
	mov	word ptr NAME_BUFFER, 39Dh
	call	READ_NUMBER
	pop	word ptr NAME_BUFFER
	clc
	ret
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
cmdline:	mov	byte ptr IN_RESPONSE_FILE, 1
	xor	ax, ax
	mov	word ptr XRF_FILE_COUNT, ax
	mov	byte ptr XRF_NAME, al
	mov	byte ptr REF_NAME, al
	mov	byte ptr REF_NAME_2, al
	mov	word ptr NAME_BUFFER, 39Dh
	call	SCAN_OPTIONS
	jb	@@1
	push	es
	mov	bx, word ptr HEAP_PARAGRAPHS
	call	far ptr FAR_CREF_INIT
	pop	es
	jae	PARSE_FILE_NAMES
	jmp	CMDLINE_FATAL
@@1:	clc
	ret
PARSE_NAMES_FAILED:	jmp	CMDLINE_RETURN
PARSE_FILE_NAMES:	mov	byte ptr BREAK_ALLOWED, 1
	mov	word ptr NAME_BUFFER, 39Dh
	mov	word ptr DEFAULT_EXTENSION, 1Eh
	call	READ_XRF_NAMES
	jb	PARSE_NAMES_FAILED
	jne	PARSE_NAMES_FAILED
	mov	word ptr NAME_BUFFER, 3EDh
	mov	word ptr DEFAULT_EXTENSION, 23h
	call	READ_REF_NAME
	mov	si, 3EDh
	mov	di, 43Dh
	call	STRING_COPY
	mov	si, 43Dh
	call	FILE_NAME_START
	call	FIND_EXTENSION
	mov	byte ptr [si], 0
	mov	word ptr NAME_BUFFER, 43Dh
	mov	word ptr DEFAULT_EXTENSION, 23h
	call	READ_REF_NAME
	mov	word ptr NAME_BUFFER, 39Dh
	mov	word ptr DEFAULT_EXTENSION, 1Eh
	call	NEXT_ARGUMENT
	cmp	ax, 3
	jne	@@1
	cmp	byte ptr SEPARATOR, 2Ch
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
	cmp	byte ptr SEPARATOR, 3Bh
	jne	@@3
	call	SKIP_OPTIONS
	call	NEXT_ARGUMENT
@@3:	cmp	ax, 0
	jne	CMDLINE_FAILED
	mov	si, offset s_REF
	mov	di, 3EDh
	call	ADD_DEFAULT_EXTENSION
	cmp	word ptr XRF_FILE_COUNT, 0
	je	CMDLINE_RETURN
	mov	dx, 3EDh
	mov	bx, offset s_Turbo_CREF_Version
	push	es
	call	far ptr FAR_CREF
	pop	es
	jb	CMDLINE_FATAL
	clc
	ret
CMDLINE_FATAL:	call	fatal
	jmp	CLEANUP_AND_EXIT
CMDLINE_FAILED:	call	SKIP_OPTIONS
	stc
CMDLINE_RETURN:	ret
	inc	al
	mov	bl, al
	xor	bh, bh
	mov	al, byte ptr [bx+306h]
	call	SET_ERROR_LEVEL
	mov	dx, si
	mov	bx, 1
	mov	ax, ds
	call	far ptr doswrite
	mov	ax, ss
	mov	es, ax
	mov	dx, 303h
	call	putstr
	clc
	ret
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
	cmp	al, 40h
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
respfile:	push	si
	push	ds
	mov	ax, ss
	mov	ds, ax
	mov	dx, 39Dh
	mov	al, 0
	call	far ptr dosopen
	jb	@@6
@@3:	mov	cx, 200h
	mov	dx, 48Dh
	mov	ax, ds
	call	far ptr dosread
	jb	@@5
	mov	bx, ax
	mov	byte ptr [bx+48Dh], 0
	mov	si, 48Dh
@@2:	lodsb
	and	al, al
	je	@@4
	cmp	al, 40h
	je	@@1
	stosb
	cmp	si, 68Dh
	je	@@3
	jmp	short @@2
@@1:	mov	dx, cx
	neg	dx
	mov	cx, 0FFFFh
	mov	al, 1
	call	far ptr dosseek
	mov	cx, 200h
	mov	dx, 48Dh
	mov	ax, ds
	call	far ptr dosread
	mov	bx, ax
	mov	byte ptr [bx+48Dh], 0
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
	mov	dx, offset s_Fatal_Can_t
	call	putstr
	mov	dx, 39Dh
	call	putstr
	mov	dx, 115h
	call	putstr
	mov	byte ptr ERROR_LEVEL, 2
	jmp	CLEANUP_AND_EXIT
COPY_RESPONSE_WORD:	push	di
	push	es
	mov	ax, ss
	mov	es, ax
	mov	di, 39Dh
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
NEXT_CHAR:	push	ds
	lds	si, dword ptr ARG_POINTER
	lodsb
	pop	ds
	mov	ah, al
	cmp	byte ptr IN_RESPONSE_FILE, 1
	jne	NEXT_CHAR_STORE
	cmp	al, 2Bh
	je	NEXT_CHAR_PLUS
	cmp	al, 13
	je	NEXT_CHAR_EOL
NEXT_CHAR_STORE:	mov	byte ptr LAST_CHAR, ah
	or	al, al
	je	@@1
	inc	word ptr ARG_POINTER
@@1:	ret
NEXT_CHAR_PLUS:	mov	al, 20h
	jmp	short NEXT_CHAR_STORE
NEXT_CHAR_EOL:	mov	al, 20h
	cmp	byte ptr LAST_CHAR, 2Bh
	je	NEXT_CHAR_STORE
	cmp	byte ptr LAST_CHAR, 2Ch
	je	NEXT_CHAR_STORE
	cmp	byte ptr LAST_CHAR, 20h
	je	NEXT_CHAR_STORE
	mov	al, 2Ch
	jmp	short NEXT_CHAR_STORE
PEEK_CHAR:	push	word ptr LAST_CHAR
	push	word ptr ARG_POINTER
	call	NEXT_CHAR
	pop	word ptr ARG_POINTER
	pop	word ptr LAST_CHAR
	ret
GET_POSITION:	mov	ax, word ptr ARG_POINTER
	ret
SET_POSITION:	mov	word ptr ARG_POINTER, ax
	ret
SET_ERROR_LEVEL:	cmp	al, byte ptr ERROR_LEVEL
	jbe	@@1
	mov	byte ptr ERROR_LEVEL, al
@@1:	ret
fatal:	mov	bl, byte ptr ERROR_CODE
	xor	bh, bh
	shl	bx, 1
	mov	dx, word ptr [bx+258h]
	or	dx, dx
	je	@@1
	push	dx
	mov	dx, offset s_Fatal
	call	putstr
	pop	dx
	call	putstr
@@1:	mov	al, 2
	call	SET_ERROR_LEVEL
	stc
	ret
init:	mov	ax, 102Ah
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
	mov	word ptr PAGE_LENGTH, 3Eh
	mov	word ptr PAGE_WIDTH, 84h
	mov	word ptr OPTIONS, 0
	mov	ax, 3700h
	int	21h
	mov	byte ptr SWITCH_CHAR, dl
	ret
baddos:	push	word ptr PSP_SEGMENT
	xor	ax, ax
	push	ax
	push	ss
	pop	ds
	mov	dx, offset s_Fatal_Incorrect_DOS
	mov	ah, 9
	int	21h
	retf
MAIN	ends

DATA	segment word public 'DATA'
	assume	cs:DATA,ds:DATA
	db	24h, 2Ah, 24h, 2Ah, 24h, 2Ah, 1, 3, 0, 2
s_TURBOCREF	db	'TURBOCREF', 0
OPTIONS	db	0, 0
ERROR_LEVEL	db	0
SWITCH_CHAR	db	2Fh
HEAP_PARAGRAPHS	db	0FFh, 1Fh
SEPARATOR	db	0
ADD_EXTENSION	db	1
s_XRF	db	'.XRF', 0
s_REF	db	'.REF', 0
s_Turbo_CREF_Version	db	'Turbo CREF  Version 2.0', 0
s_Copyright_c_1988	db	'  Copyright (c) 1988, 1991 Borland International', 13, 10, 13, 10, 0, 13, 10, 0
s_Fatal_Invalid_comman	db	'**Fatal** Invalid command line', 13, 10, 0
s_Fatal_Missing_switch	db	'**Fatal** Missing switch character', 13, 10, 0
s_Fatal_Bad_switch	db	'**Fatal** Bad switch: /'
OPTION_CHAR	db	0, 13, 10, 0
s_Fatal_Invalid_number	db	'**Fatal** Invalid number after ', 0
s_Fatal_Can_t	db	'**Fatal** Can', 27h, 't find @file ', 0, 13, 10, 0
s_Fatal_Incorrect_DOS	db	'**Fatal** Incorrect DOS version', 13, 10, '$'
s_Syntax_TCREF_xrffile	db	'Syntax:  TCREF xrffiles, reffile [options]', 13, 10, 13, 10, '@xxxx indicates use response file xxxx', 13, 10, 'Options:', 13, 10, '         /c  = lower case significant in symbols', 13, 10, '         /r  = full module level report', 13, 10, '         /p# = page length (# in lines)', 13, 10, '         /w# = page width  (# in characters)', 13, 10, 0
s_Fatal	db	'**Fatal** ', 0, 'd', 2, 7Fh, 2, 8Fh, 2, 0A6h, 2, 0BCh, 2, 0DAh, 2
s_Internal_undefined_e	db	'Internal undefined error', 13, 10, 0
s_Out_of_memory	db	'Out of memory', 13, 10, 0
s_Can_t_write	db	'Can', 27h, 't write REF file', 13, 10, 0
s_Invalid_file_format	db	'Invalid file format', 13, 10, 0
s_Maximum_hash_space	db	'Maximum hash space exceeded', 13, 10, 0
s_Array_overflowed_64K	db	'Array overflowed 64K', 13, 10, 0
s_02F1	db	' ,;=+[]/+;[]"|<>=,', 13, 10, 0, 0, 0, 1, 2, 0, 0, 15h, 2, 8, 1, '<', 2, 10h, 2, '`', 0, 18h, 3, 0, 1, 0FFh, 0FFh, 0, 0, 0FAh, 0, '(', 14h, 18h, 3, 0FFh, 0FFh, 3
s_Page	db	'(Page ', 0
s_Global_Symbol_Name	db	'Global Symbol Name', 0
s_Module	db	'Module "', 0
s_Symbol_Name	db	'" Symbol Name', 0
s_Cref_defined_at	db	'Cref (defined at #)', 0, 'NUL', 0, 8Dh, 11, 8Dh, 11, 8Eh, 11, 0DBh, 11, 0AFh, 12, 8Dh, 11, 8Eh, 11, 0D6h, 11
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
OPTION_TEXT	db	1 dup (?)
OPTION_TEXT_2	db	1 dup (?)
OPTION_TEXT_END	db	3 dup (?)
XRF_NAME	db	50h dup (?)
REF_NAME	db	50h dup (?)
REF_NAME_2	db	251h dup (?)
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
REF_WRITTEN	db	2 dup (?)
REF_WRITE_OFFSET	db	2 dup (?)
LINES_PER_PAGE	db	2 dup (?)
COLUMNS	db	2 dup (?)
PAGE_PENDING	db	1 dup (?)
LINE_WRAPPED	db	1 dup (?)
DEFINED_MARK	db	2 dup (?)
REPORT_TITLE	db	2 dup (?)
TAB_WIDTH	db	2 dup (?)
DOS_VERSION	db	2 dup (?)
COUNTRY_INFO	db	11 dup (?)
DATE_SEPARATOR	db	2 dup (?)
TIME_SEPARATOR	db	13h dup (?)
XRF_FIRST	db	2 dup (?)
XRF_LAST	db	2 dup (?)
XRF_HANDLE	db	2 dup (?)
XRF_NAME_SEGMENT	db	2 dup (?)
XRF_RECORD_TYPE	db	1 dup (?)
XRF_RECORD_LENGTH	db	403h dup (?)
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
MODULE_NAME	db	0FAh dup (?)
DATA	ends

STK	segment para stack 'STACK'
	assume	cs:STK,ds:DATA
	db	40Ah dup (?)
STK	ends
	end	start
