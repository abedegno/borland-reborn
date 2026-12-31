; SOURCE.ASM: the lines of the source. BEGIN_SOURCE_FILE begins a file or an include file,
; QUEUE_TEXT_LINE and START_QUEUED_TEXT the text of a macro or a repeat block; READ_LINE gives the
; next line of whichever is being read. Files share their buffers, and the one used longest ago is
; closed when too many are open and opened again at its place later (CLOSE_LRU_FILE,
; SOURCE_REOPEN). FIND_INCLUDE looks through the directories of /i.
	.286p
	locals
	jumps
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	ADD_INCLUDE_PATH, ADD_TEXT_PARAM, ALLOC_PARAM, ALLOC_SOURCE_RECORD, BEGIN_QUEUED_TEXT
	public	BEGIN_SOURCE_FILE, CLOSE_ALL_SOURCES, CLOSE_LRU_FILE, COMPARE_SOURCE_POSITIONS
	public	COPY_NAME_PART, END_MACRO_SOURCE, END_TEXT_SOURCE, ERROR_END_OF_SOURCE
	public	ERROR_SUBST_TOO_LONG, FAR_READ_CURRENT_LINE, FAR_READ_SOURCE_LINE, FAR_SET_SOURCE
	public	FAR_SOURCE_DEPTH, FIND_EARLIER_SOURCE, FIND_INCLUDE, FIND_LINE_END, FIND_PARAM
	public	FIND_SUBST_PARAM, FIND_SUBST_TEXT_MACRO, FOR_EACH_SOURCE_FILE, FREE_PARAM_LIST
	public	FREE_PARAM_POOL, FREE_PARAM_TEXT, FREE_SOURCE_BLOCKS, GOTO_MACRO_TAG
	public	INIT_SOURCE_RECORD, JOIN_BACKSLASH_LINE, NEW_LOCAL_NAMES, NEXT_TEXT_BLOCK
	public	NEXT_TEXT_REPETITION, OPEN_SOURCE_FILE, PARAM_LIST_START, PARAM_POOL_INIT
	public	QUEUE_REPEAT_ITEM, QUEUE_TEXT_LINE, QUEUE_TEXT_PARAM, READ_FILE_END, READ_FILE_LINE
	public	READ_LINE, READ_LINE_AGAIN, READ_RAW_LINE, READ_TEXT_LINE, RECLAIM_SOURCE_BLOCK
	public	RECLAIM_SOURCE_POOL, RELEASE_SOURCE_BUFFER, RESUME_SOURCE_FILE, SET_FIRST_PARAM_TEXT
	public	SET_SOURCE_INDEX, SET_TEXT_COUNT, SET_TEXT_ITEMS, SET_TEXT_ONCE, SET_TEXT_WHILE
	public	SOURCE_CONTEXT_NAME, SOURCE_DEPTH, SOURCE_FILE_LINE, SOURCE_GOTO_LINE, SOURCE_INIT
	public	SOURCE_NEXT_BLOCK, SOURCE_READ_AT, SOURCE_READ_BLOCK, SOURCE_REOPEN, SOURCE_REOPEN_AT
	public	SOURCE_RESET_BUFFER, SOURCE_SEEK_LINE, START_IRP_TEXT, START_MACRO_TEXT
	public	START_PERCENT_TEXT, START_QUEUED_TEXT, START_REPT_TEXT, START_WHILE_TEXT
	public	SUBSTITUTE_LINE, SUBSTITUTE_PARAMS, SUBSTITUTE_TEXT_MACROS, SUBST_AFTER_AMPERSAND
	public	SUBST_CHAR, SUBST_CHAR_JUMP, SUBST_COMMENT, SUBST_COPY_NAME, SUBST_END_LINE
	public	SUBST_LAST_CHAR, SUBST_LINE_END, SUBST_NEXT_CHAR, SUBST_PUT_TEXT, SUBST_QUOTED
	public	SUBST_TOO_LONG_JUMP, TEXT_END_COUNT, TEXT_END_NEXT, TEXT_FREE_DONE, TEXT_FREE_ITEMS
	public	TEXT_FREE_WHILE, TEXT_QUEUE_BLOCK, TEXT_QUEUE_BODY, TEXT_QUEUE_CLOSE, TEXT_QUEUE_RESET
	public	TEXT_QUEUE_TRIM, TEXT_REPEAT_AGAIN, TEXT_REPEAT_COUNT, TEXT_REPEAT_FINISHED
	public	TEXT_REPEAT_ITEMS, TEXT_REPEAT_WHILE, TEXT_START_COUNT, TEXT_START_ITEMS
	public	TEXT_START_WHILE, UNLINK_OPEN_FILE, UNLINK_SOURCE_BLOCK
	extrn	ERROR_REPORT_FAR:near
SEG1	segment byte public 'CODE'
	extrn	FAR_CHECK_OPEN_BLOCKS:far, FAR_NOTE_DEPENDENCY:far, FAR_PUT_HEX_WORD:far
	extrn	FAR_SYMBOL_NAME_SOURCE:far, FAR_TEXT_VALUE:far
SEG1	ends
SEG2	segment byte public 'CODE'
	extrn	ADDRESS_HANDLE:far, ALLOC_BLOCK:far, ALLOC_HANDLE:far, DOS_CLOSE:far, DOS_OPEN:far
	extrn	DOS_READ:far, DOS_SEEK:far, FILE_GET_TIME:far, FIND_FIRST:far, FREE_BLOCK:far
	extrn	FREE_HANDLE:far, HANDLE_ADDRESS:far, HEAP_FREE_PARAS:far, LARGEST_FREE_BLOCK:far
	extrn	SMALL_HANDLE_ADDRESS:far, TEXT_MACRO_BY_NAME:far
SEG2	ends
SEG3	segment byte public 'CODE'
	extrn	CHECK_BREAK:far
SEG3	ends
	extrn	BREAK_CHECK_COUNTER:abs, BUFFERED_SOURCE_HEAD:abs, BUFFERED_SOURCE_TAIL:abs
	extrn	CHAR_CLASSES:abs, COMMAND_LINE_TEXT:abs, COND_DEPTH:abs, COND_TRUE_LEVEL:abs
	extrn	FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs, HEAP_SEGMENTS:abs, INCLUDE_FILE_PATH:abs
	extrn	INCLUDE_FIND_DATA:abs, INCLUDE_NAME_PART:abs, INCLUDE_PATH_HEAD:abs
	extrn	INCLUDE_PATH_TAIL:abs, LINE_SOURCE:abs, LOCAL_NAME_COUNTER:abs, LOCAL_PREFIX:abs
	extrn	MODE_FLAGS:abs, NEW_TEXT_BLOCKS:abs, NEW_TEXT_CONDITION:abs
	extrn	NEW_TEXT_CONDITION_LENGTH:abs, NEW_TEXT_COUNT:abs, NEW_TEXT_COUNT_HIGH:abs
	extrn	NEW_TEXT_ITEMS:abs, NEW_TEXT_ITEM_LINK:abs, NEW_TEXT_ITEM_LINK_SEG:abs
	extrn	NEW_TEXT_KIND:abs, NEW_TEXT_NAME:abs, NEW_TEXT_NAME_LENGTH:abs, NEW_TEXT_NAME_SEG:abs
	extrn	NEW_TEXT_PARAMS:abs, OPEN_FILES_LEFT:abs, OPEN_FILE_HEAD:abs, OPEN_FILE_TAIL:abs
	extrn	OPTION_FLAGS:abs, PARAM_LINK:abs, PARAM_LINK_SEG:abs, PARAM_POOL_LEFT:abs
	extrn	PARAM_POOL_SEG:abs, PASS_FLAGS:abs, QUEUE_LINE_SEG:abs, RAW_LINE_BUFFER:abs
	extrn	READ_SOURCE_SEGMENT:abs, SOURCE_FILE_CALLBACK:abs, SOURCE_LINE_NUMBER:abs
	extrn	SOURCE_LIST_HEAD:abs, SOURCE_LIST_TAIL:abs, SOURCE_PARAS_LEFT:abs
	extrn	SOURCE_POOL_LEFT:abs, SOURCE_POOL_SEG:abs, SOURCE_READ_SIZE:abs, SOURCE_STATE:abs
	extrn	SPARE_FILE_HANDLES:abs, SUBST_FIND_ROUTINE:abs, SUBST_LINE_START:abs
	extrn	SUBST_OVERFLOW:abs, SUBST_PARAMS:abs, SUBST_TEXT:abs, SUBST_TEXT_LENGTH:abs
	extrn	SUBST_TEXT_SEG:abs, TEXT_END_ROUTINES:abs, TEXT_FREE_ROUTINES:abs, TEXT_QUEUE_PTR:abs
	extrn	TEXT_QUEUE_PTR_SEG:abs, TEXT_QUEUE_SEG:abs, TEXT_REPEAT_ROUTINES:abs
	extrn	TEXT_START_ROUTINES:abs
SEG2	segment byte public 'CODE'
	assume	cs:SEG2
; ADD_INCLUDE_PATH: /i: add the directory at BX to the include path list.
ADD_INCLUDE_PATH:	mov	ax, 1
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	call	far ptr HANDLE_ADDRESS
	mov	si, bx
	xor	cx, cx
@@1:	inc	cx
	inc	bx
	cmp	byte ptr [bx-1], 0
	jne	@@1
	mov	word ptr es:[bp+INCP_LENGTH], cx
	mov	ax, cx
	mov	dx, es
	call	far ptr ALLOC_HANDLE
	rep movsb
	mov	es, dx
	mov	word ptr es:[bp+INCP_NAME], ax
	mov	cx, word ptr ds:[INCLUDE_PATH_TAIL]
	mov	word ptr es:[bp+INCP_PREV], cx
	mov	word ptr es:[bp+INCP_NEXT], 0
	call	far ptr ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr ds:[INCLUDE_PATH_TAIL], dx
	jcxz	@@2
	push	ds
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+INCP_NEXT], dx
	pop	ds
	retf
@@2:	mov	word ptr ds:[INCLUDE_PATH_HEAD], dx
	retf
; FIND_INCLUDE: find the include file named at BX (CX long) and return BX = INCLUDE_FILE_PATH, the
; path to open: a name with a drive or directory (":", "\" or "/") is tried as given first, then its
; last part in each include directory (INCLUDE_PATH_HEAD, FIND_FIRST); a bare name is tried in the
; include directories only; when none is found INCLUDE_FILE_PATH holds the name as given. Nothing is
; opened here.
FIND_INCLUDE:	push	bx
	push	cx
	push	ss
	pop	es
	mov	di, INCLUDE_FILE_PATH
	mov	si, bx
	rep movsb
	mov	byte ptr [di], 0
	mov	bx, di
	mov	cx, word ptr ds:[INCLUDE_PATH_HEAD]
@@1:	cmp	bx, INCLUDE_FILE_PATH
	je	@@2
	mov	al, byte ptr [bx-1]
	cmp	al, ':'
	je	@@3
	cmp	al, '\'
	je	@@3
	cmp	al, '/'
	je	@@3
	dec	bx
	jmp	@@1
@@2:	call	COPY_NAME_PART
	jmp	short @@5
@@3:	call	COPY_NAME_PART
@@4:	push	cx
	mov	dx, INCLUDE_FILE_PATH
	mov	di, INCLUDE_FIND_DATA
	xor	cx, cx
	call	far ptr FIND_FIRST
	pop	cx
	jae	@@9
@@5:	jcxz	@@10
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+INCP_NAME]
	push	es
	push	bp
	call	far ptr SMALL_HANDLE_ADDRESS
	mov	bx, INCLUDE_FILE_PATH
@@6:	mov	al, byte ptr es:[di]
	and	al, al
	je	@@7
	mov	byte ptr [bx], al
	inc	bx
	inc	di
	jmp	@@6
@@7:	mov	di, INCLUDE_NAME_PART
@@8:	mov	al, byte ptr [di]
	mov	byte ptr [bx], al
	inc	bx
	inc	di
	and	al, al
	jne	@@8
	pop	bp
	pop	es
	mov	cx, word ptr es:[bp+INCP_NEXT]
	jmp	@@4
@@9:	pop	ax
	pop	ax
	mov	bx, INCLUDE_FILE_PATH
	retf
@@10:	pop	cx
	pop	si
	push	ss
	pop	es
	mov	di, INCLUDE_FILE_PATH
	mov	bx, di
	rep movsb
	xor	al, al
	stosb
	retf
; COPY_NAME_PART: the name at BX, up to and with its 0, copied to INCLUDE_NAME_PART.
COPY_NAME_PART:	mov	di, INCLUDE_NAME_PART
@@1:	mov	al, byte ptr [bx]
	mov	byte ptr [di], al
	inc	bx
	inc	di
	and	al, al
	jne	@@1
	ret
; SOURCE_INIT: the source reader set up for an assembly (from ASSEMBLE_INIT, before the first pass):
; no source current, no source records, buffered or open files; OPEN_FILES_LEFT the spare DOS
; handles less 2; SOURCE_PARAS_LEFT a quarter of the free memory (HEAP_FREE_PARAS; at most 1200h
; paragraphs); SOURCE_READ_SIZE the bytes read into a buffer at a time (from that, at most 0FF1h
; paragraphs, less the 6-byte header).
SOURCE_INIT:	xor	ax, ax
	mov	word ptr ds:[SOURCE_STATE], ax
	mov	word ptr ds:[SOURCE_LIST_HEAD], ax
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax
	mov	byte ptr ds:[BREAK_CHECK_COUNTER], al
	mov	word ptr ds:[SOURCE_POOL_LEFT], ax
	xor	ax, ax
	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], ax
	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], ax
	xor	ax, ax
	mov	word ptr ds:[OPEN_FILE_HEAD], ax
	mov	word ptr ds:[OPEN_FILE_TAIL], ax
	mov	ax, word ptr ds:[SPARE_FILE_HANDLES]
	sub	ax, 2
	mov	word ptr ds:[OPEN_FILES_LEFT], ax
	call	far ptr HEAP_FREE_PARAS
	shr	ax, 1
	shr	ax, 1
	cmp	ax, 1200h
	jb	@@1
	mov	ax, 1200h
@@1:	mov	word ptr ds:[SOURCE_PARAS_LEFT], ax
	cmp	ax, 0FF1h
	jb	@@2
	mov	ax, 0FF1h
@@2:	mov	cl, 4
	shl	ax, cl
	sub	ax, 6
	mov	word ptr ds:[SOURCE_READ_SIZE], ax
	call	PARAM_POOL_INIT
	retf
; BEGIN_SOURCE_FILE: begin reading the source file named at BX, the main file or an INCLUDE
; (DIR_INCLUDE), at once: it becomes the current source (READ_SOURCE_SEGMENT), the source being read
; so far its parent, whose place is kept to return to; positioned at line 0. In a later pass the
; record the earlier pass made at this place (FIND_EARLIER_SOURCE: same parent and parent line) is
; used again; else a new record (kind 0) is made and the file's time given to FAR_NOTE_DEPENDENCY
; (fatal code 5 when the time cannot be read), whose result is kept at SRC_FILE_INDEX
; (XREF_SOURCE_RECORD later puts the file's number there). AX = its record.
BEGIN_SOURCE_FILE:	call	FIND_EARLIER_SOURCE
	jb	@@1
	mov	word ptr ds:[READ_SOURCE_SEGMENT], cx
	mov	word ptr ds:[SOURCE_LIST_TAIL], cx
	xor	ax, ax
	mov	cx, ax
	mov	dx, ax
	call	SOURCE_SEEK_LINE
	jmp	short @@2
@@1:	mov	di, bx
	push	ds
	pop	es
	xor	ax, ax
	mov	cx, 100h
	repne scasb
	neg	cx
	add	cx, 100h
	mov	ax, cx
	call	far ptr ALLOC_HANDLE
	mov	dx, cx
	mov	si, bx
	rep movsb
	mov	di, ax
	mov	bp, 3
	call	ALLOC_SOURCE_RECORD
	xor	bl, bl
	call	INIT_SOURCE_RECORD
	mov	word ptr ds:[READ_SOURCE_SEGMENT], dx
	xor	ax, ax
	mov	cx, ax
	mov	dx, ax
	call	SOURCE_SEEK_LINE
	mov	bx, word ptr es:[bp+SRC_HANDLE]
	call	far ptr FILE_GET_TIME
	jb	@@3
	mov	bx, cx
	mov	ax, word ptr es:[bp+SRC_NAME]
	mov	cl, byte ptr es:[bp+SRC_NAME_LENGTH]
	dec	cl
	push	es
	push	bp
	call	far ptr FAR_NOTE_DEPENDENCY
	pop	bp
	pop	es
	mov	word ptr es:[bp+SRC_FILE_INDEX], ax
@@2:	call	far ptr ADDRESS_HANDLE
	retf
@@3:	mov	byte ptr ds:[FATAL_ERROR_CODE], 5
	stc
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
; BEGIN_QUEUED_TEXT: a new text source (a macro expansion or a repeat block) begun, its name ES:DI
; (CX characters): no lines, parameters or repeat items yet, to be done once. BEGIN_QUEUED_TEXT,
; then QUEUE_TEXT_LINE, QUEUE_TEXT_PARAM and QUEUE_REPEAT_ITEM, then a START_..._TEXT routine; far.
BEGIN_QUEUED_TEXT:	mov	word ptr ds:[NEW_TEXT_NAME], di
	mov	word ptr ds:[NEW_TEXT_NAME_SEG], es
	mov	word ptr ds:[NEW_TEXT_NAME_LENGTH], cx
	mov	di, NEW_TEXT_PARAMS
	push	ss
	pop	es
	call	PARAM_LIST_START
	mov	word ptr ds:[NEW_TEXT_COUNT], 1
	mov	word ptr ds:[NEW_TEXT_COUNT_HIGH], 0
	mov	word ptr ds:[NEW_TEXT_BLOCKS], 0
	call	TEXT_QUEUE_BODY
	mov	word ptr ds:[NEW_TEXT_ITEMS], 0
	mov	word ptr ds:[NEW_TEXT_ITEM_LINK], NEW_TEXT_ITEMS
	mov	word ptr ds:[NEW_TEXT_ITEM_LINK_SEG], ss
	retf
; QUEUE_REPEAT_ITEM: the CX characters at DS:BX added to the new text source as its next repeat item
; (an IRP argument or an IRPC character): a RITEM_ block with a copy of them; far.
QUEUE_REPEAT_ITEM:	mov	si, bx
	jcxz	@@1
	mov	ax, cx
	call	far ptr ALLOC_HANDLE
	push	cx
	rep movsb
	pop	cx
@@1:	push	ax
	push	cx
	mov	bp, 1
	call	ALLOC_SOURCE_RECORD
	les	di, dword ptr ds:[NEW_TEXT_ITEM_LINK]
	mov	word ptr es:[di], ax
	call	far ptr HANDLE_ADDRESS
	mov	word ptr ds:[NEW_TEXT_ITEM_LINK_SEG], es
	mov	word ptr ds:[NEW_TEXT_ITEM_LINK], bp
	add	word ptr ds:[NEW_TEXT_ITEM_LINK], RITEM_NEXT
	mov	word ptr es:[bp+RITEM_NEXT], 0
	pop	word ptr es:[bp+RITEM_LENGTH]
	pop	word ptr es:[bp+RITEM_TEXT]
	retf
; QUEUE_TEXT_LINE: the line of CX characters at ES:DI added to the new text source's lines
; (NEW_TEXT_BLOCKS), its last character made a line feed; the text block is closed and a new one of
; 800h bytes begun when it is full; far.
QUEUE_TEXT_LINE:	mov	si, di
	mov	word ptr ds:[QUEUE_LINE_SEG], es
@@1:	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]
	and	ax, ax
	je	@@2
	call	far ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+TBLK_END]
	mov	ax, word ptr es:[bp+TBLK_SIZE]
	sub	ax, di
	add	di, bp
	cmp	ax, cx
	jae	@@3
	sub	cx, ax
	add	word ptr es:[bp+TBLK_END], ax
	push	cx
	mov	cx, ax
	shr	cx, 1
	mov	ds, word ptr ds:[QUEUE_LINE_SEG]
	rep movsw
	rcl	cx, 1
	rep movsb
	push	ss
	pop	ds
	pop	cx
	push	cx
	push	si
	call	TEXT_QUEUE_CLOSE
	pop	si
	pop	cx
@@2:	push	cx
	push	si
	mov	ax, 800h
	call	TEXT_QUEUE_BLOCK
	pop	si
	pop	cx
	jmp	@@1
@@3:	add	word ptr es:[bp+TBLK_END], cx
	dec	cx
	shr	cx, 1
	mov	ds, word ptr ds:[QUEUE_LINE_SEG]
	rep movsw
	rcl	cx, 1
	rep movsb
	push	ss
	pop	ds
	mov	al, LF
	stosb
	retf
; QUEUE_TEXT_PARAM: a parameter added to the new text source (ADD_TEXT_PARAM); far.
QUEUE_TEXT_PARAM:	call	ADD_TEXT_PARAM
	retf
; START_MACRO_TEXT, START_REPT_TEXT, START_IRP_TEXT, START_WHILE_TEXT, START_PERCENT_TEXT: the new
; text source made the current source: a macro expansion, done once; REPT, done DX:AX times; IRP or
; IRPC, once for each repeat item; WHILE, while the expression text (CX characters at DS:SI) is not
; 0; the line of the % directive, done once with the text macros in it replaced. Far; carry when
; there is nothing to read.
START_MACRO_TEXT:	call	SET_TEXT_ONCE
	call	START_QUEUED_TEXT
	retf
START_REPT_TEXT:	call	SET_TEXT_COUNT
	call	START_QUEUED_TEXT
	retf
START_IRP_TEXT:	call	SET_TEXT_ITEMS
	call	START_QUEUED_TEXT
	retf
START_WHILE_TEXT:	call	SET_TEXT_WHILE
	call	START_QUEUED_TEXT
	retf
START_PERCENT_TEXT:	call	SET_TEXT_ONCE
	or	byte ptr ds:[NEW_TEXT_KIND], SRCF_TEXT_MACROS
	call	START_QUEUED_TEXT
	retf
; SET_TEXT_WHILE, SET_TEXT_ITEMS, SET_TEXT_ONCE, SET_TEXT_COUNT: NEW_TEXT_KIND and what the kind
; needs: a copy of the WHILE expression (CX characters at DS:SI); nothing for items; the count 1;
; the count DX:AX.
SET_TEXT_WHILE:	jcxz	@@1
	mov	ax, cx
	call	far ptr ALLOC_HANDLE
	push	cx
	rep movsb
	pop	cx
@@1:	mov	word ptr ds:[NEW_TEXT_CONDITION], ax
	mov	word ptr ds:[NEW_TEXT_CONDITION_LENGTH], cx
	mov	byte ptr ds:[NEW_TEXT_KIND], SRCR_WHILE
	ret
SET_TEXT_ITEMS:	mov	byte ptr ds:[NEW_TEXT_KIND], SRCR_ITEMS
	ret
SET_TEXT_ONCE:	mov	ax, 1
	xor	dx, dx
SET_TEXT_COUNT:	mov	byte ptr ds:[NEW_TEXT_KIND], SRCR_COUNT
	mov	word ptr ds:[NEW_TEXT_COUNT], ax
	mov	word ptr ds:[NEW_TEXT_COUNT_HIGH], dx
	ret
; START_QUEUED_TEXT: begin assembling the queued lines: the new text source gets a source record
; (the one the earlier pass made here, FIND_EARLIER_SOURCE, else a new one), with the conditional
; state, the parameters, the lines and what repeats it (TEXT_START_ROUTINES), and its first
; repetition begins.
START_QUEUED_TEXT:	call	TEXT_QUEUE_TRIM
	call	FIND_EARLIER_SOURCE
	jb	@@1
	mov	word ptr ds:[SOURCE_STATE], cx
	mov	word ptr ds:[SOURCE_LIST_TAIL], cx
	mov	word ptr es:[bp+SRC_LINE], 0
	jmp	short @@2
@@1:	mov	ax, word ptr ds:[NEW_TEXT_NAME_LENGTH]
	mov	cx, ax
	inc	ax
	mov	dx, ax
	call	far ptr ALLOC_HANDLE
	push	ds
	lds	si, dword ptr ds:[NEW_TEXT_NAME]
	rep movsb
	pop	ds
	mov	byte ptr es:[di], 0
	mov	di, ax
	mov	bp, 2
	call	ALLOC_SOURCE_RECORD
	mov	bl, SRCF_TEXT_IN_MEMORY
	call	INIT_SOURCE_RECORD
	mov	word ptr ds:[SOURCE_STATE], dx
@@2:	mov	al, byte ptr ds:[COND_DEPTH]
	mov	byte ptr es:[bp+SRC_COND_DEPTH], al
	mov	al, byte ptr ds:[COND_TRUE_LEVEL]
	mov	byte ptr es:[bp+SRC_COND_TRUE_LEVEL], al
	mov	ax, word ptr ds:[NEW_TEXT_PARAMS]
	mov	word ptr es:[bp+SRC_PARAMS], ax
	mov	ax, word ptr ds:[NEW_TEXT_BLOCKS]
	mov	word ptr es:[bp+SRC_BLOCKS], ax
	mov	bl, byte ptr ds:[NEW_TEXT_KIND]
	or	byte ptr es:[bp+SRC_KIND], bl
	and	bl, SRCF_REPEAT_KIND
	xor	bh, bh
	shl	bx, 1
	jmp	word ptr [bx+TEXT_START_ROUTINES]
; TEXT_START_COUNT, TEXT_START_ITEMS, TEXT_START_WHILE: START_QUEUED_TEXT's routines for each repeat
; kind (TEXT_START_ROUTINES): the count, the item list or the expression text put into the record
; ES:BP at SRC_REPEAT.
TEXT_START_COUNT:	mov	ax, word ptr ds:[NEW_TEXT_COUNT]
	mov	word ptr es:[bp+SRC_REPEAT], ax
	mov	ax, word ptr ds:[NEW_TEXT_COUNT_HIGH]
	mov	word ptr es:[bp+SRC_REPEAT_HIGH], ax
	jmp	short NEXT_TEXT_REPETITION
TEXT_START_WHILE:	mov	ax, word ptr ds:[NEW_TEXT_CONDITION]
	mov	word ptr es:[bp+SRC_REPEAT], ax
	mov	ax, word ptr ds:[NEW_TEXT_CONDITION_LENGTH]
	mov	word ptr es:[bp+SRC_REPEAT_HIGH], ax
	jmp	short NEXT_TEXT_REPETITION
TEXT_START_ITEMS:	mov	ax, word ptr ds:[NEW_TEXT_ITEMS]
	mov	word ptr es:[bp+SRC_REPEAT], ax
; NEXT_TEXT_REPETITION: the next repetition of the text source ES:BP, by its kind
; (TEXT_REPEAT_ROUTINES): carry clear when it is to be read from its first line again, set when
; there is no more (the source ended, its parent current).
NEXT_TEXT_REPETITION:	mov	bl, byte ptr es:[bp+SRC_KIND]
	and	bl, SRCF_REPEAT_KIND
	xor	bh, bh
	shl	bx, 1
	jmp	word ptr [bx+TEXT_REPEAT_ROUTINES]
; TEXT_REPEAT_ITEMS, TEXT_REPEAT_WHILE, TEXT_REPEAT_COUNT: whether the text source is read again:
; the first item left is taken off the list, its text made the first parameter's; the WHILE
; expression is not 0; the count is not 0. TEXT_REPEAT_AGAIN gives its LOCAL names new texts and
; goes back to its first line; TEXT_REPEAT_FINISHED ends it.
TEXT_REPEAT_ITEMS:	mov	ax, word ptr es:[bp+SRC_REPEAT]
	and	ax, ax
	je	TEXT_REPEAT_FINISHED
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+RITEM_TEXT]
	mov	cx, word ptr es:[bp+RITEM_LENGTH]
	pop	bp
	pop	es
	push	es
	push	bp
	mov	dx, word ptr es:[bp+SRC_PARAMS]
	call	SET_FIRST_PARAM_TEXT
	pop	bp
	pop	es
	push	es
	push	bp
	mov	ax, word ptr es:[bp+SRC_REPEAT]
	call	far ptr HANDLE_ADDRESS
	mov	dx, word ptr es:[bp+RITEM_NEXT]
	pop	bp
	pop	es
	mov	word ptr es:[bp+SRC_REPEAT], dx
	mov	dx, 1
	call	far ptr FREE_BLOCK
	jmp	short TEXT_REPEAT_AGAIN
TEXT_REPEAT_WHILE:	push	es
	push	bp
	mov	ax, word ptr es:[bp+SRC_REPEAT]
	mov	cx, word ptr es:[bp+SRC_REPEAT_HIGH]
	and	cx, cx
	je	@@1
	call	far ptr SMALL_HANDLE_ADDRESS
	call	far ptr FAR_TEXT_VALUE
	or	ax, dx
@@1:	pop	bp
	pop	es
	je	TEXT_REPEAT_FINISHED
	jmp	short TEXT_REPEAT_AGAIN
TEXT_REPEAT_COUNT:	mov	ax, word ptr es:[bp+SRC_REPEAT]
	or	ax, word ptr es:[bp+SRC_REPEAT_HIGH]
	je	TEXT_REPEAT_FINISHED
TEXT_REPEAT_AGAIN:	mov	dx, word ptr es:[bp+SRC_PARAMS]
	push	es
	push	bp
	call	NEW_LOCAL_NAMES
	pop	bp
	pop	es
	call	SOURCE_RESET_BUFFER
	clc
	ret
TEXT_REPEAT_FINISHED:	call	END_TEXT_SOURCE
	stc
	ret
; GOTO_MACRO_TAG: GOTO in a macro: the line ":name" for the name ES:DI (CX characters) looked for
; from the current text source's first line, the next line read being the one after it; the
; conditional state becomes what it was when the source began. The case of letters counts only with
; /ml. Error E_MACRO_TAG_NOT_FOUND when no line has the name, E_ONLY_IN_MACRO in a file; far.
GOTO_MACRO_TAG:	mov	word ptr ds:[NEW_TEXT_NAME], di
	mov	word ptr ds:[NEW_TEXT_NAME_SEG], es
	mov	word ptr ds:[NEW_TEXT_NAME_LENGTH], cx
	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]
	call	far ptr HANDLE_ADDRESS
	test	byte ptr es:[bp+SRC_KIND], SRCF_TEXT_IN_MEMORY
	je	@@9
	call	SOURCE_RESET_BUFFER
	mov	di, RAW_LINE_BUFFER
	mov	cx, 400h
@@2:	push	di
	push	cx
	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]
	call	far ptr HANDLE_ADDRESS
	call	READ_RAW_LINE
	pop	cx
	pop	di
	jb	@@8
	mov	si, di
	mov	bx, CHAR_CLASSES
@@3:	lodsb
	xlatb
	test	al, 2
	jne	@@3
	dec	si
	lodsb
	cmp	al, ':'
	jne	@@2
@@4:	lodsb
	xlatb
	test	al, 2
	jne	@@4
	test	al, 80h
	je	@@2
	dec	si
	push	di
	push	cx
	les	di, dword ptr ds:[NEW_TEXT_NAME]
	mov	cx, word ptr ds:[NEW_TEXT_NAME_LENGTH]
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@6
@@5:	lodsb
	mov	ah, al
	xlatb
	and	al, 20h
	sub	ah, al
	mov	al, byte ptr es:[di]
	inc	di
	cmp	ah, al
	loope	@@5
	jmp	short @@7
@@6:	repe cmpsb
@@7:	pop	cx
	pop	di
	jne	@@2
	lodsb
	xlatb
	test	al, 1
	je	@@2
	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]
	call	far ptr HANDLE_ADDRESS
	mov	al, byte ptr es:[bp+SRC_COND_DEPTH]
	mov	byte ptr ds:[COND_DEPTH], al
	mov	al, byte ptr es:[bp+SRC_COND_TRUE_LEVEL]
	mov	byte ptr ds:[COND_TRUE_LEVEL], al
	retf
@@8:	mov	cx, E_MACRO_TAG_NOT_FOUND
	jmp	ERROR_REPORT_FAR
@@9:	mov	cx, E_ONLY_IN_MACRO
	jmp	ERROR_REPORT_FAR
; END_MACRO_SOURCE: EXITM: the current text source (a macro expansion) ended: the conditional state
; saved by START_QUEUED_TEXT restored (COND_DEPTH, COND_TRUE_LEVEL), its blocks freed and its parent
; made current; in a file, error E_ONLY_IN_MACRO "Can't use this outside macro".
END_MACRO_SOURCE:	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]
	call	far ptr HANDLE_ADDRESS
	test	byte ptr es:[bp+SRC_KIND], SRCF_TEXT_IN_MEMORY
	je	@@1
	mov	al, byte ptr es:[bp+SRC_COND_DEPTH]
	mov	byte ptr ds:[COND_DEPTH], al
	mov	al, byte ptr es:[bp+SRC_COND_TRUE_LEVEL]
	mov	byte ptr ds:[COND_TRUE_LEVEL], al
	call	END_TEXT_SOURCE
	retf
@@1:	mov	cx, E_ONLY_IN_MACRO
	jmp	ERROR_REPORT_FAR
; RECLAIM_SOURCE_BLOCK: RECLAIM_MEMORY's step: the oldest buffered source's buffer given back (not
; the one being read unless its block is over 20h); carry when there is none.
RECLAIM_SOURCE_BLOCK:	mov	cx, word ptr ds:[BUFFERED_SOURCE_HEAD]
	jcxz	@@3
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	cmp	cx, word ptr ds:[READ_SOURCE_SEGMENT]
	je	@@2
@@1:	call	RELEASE_SOURCE_BUFFER
	clc
	retf
@@2:	push	es
	push	bp
	mov	ax, word ptr es:[bp+SRC_BLOCKS]
	call	far ptr HANDLE_ADDRESS
	cmp	word ptr es:[bp+TBLK_SIZE], 20h
	pop	bp
	pop	es
	ja	@@1
@@3:	stc
	retf
; RECLAIM_SOURCE_POOL: RECLAIM_MEMORY's step: the unused rest of the source record pool
; (SOURCE_POOL_SEG, SOURCE_POOL_LEFT paragraphs) freed, else that of the parameter pool
; (FREE_PARAM_POOL); carry when none is left.
RECLAIM_SOURCE_POOL:	mov	dx, word ptr ds:[SOURCE_POOL_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[SOURCE_POOL_LEFT], 0
	mov	ax, word ptr ds:[SOURCE_POOL_SEG]
	call	far ptr FREE_BLOCK
	clc
	retf
@@1:	call	FREE_PARAM_POOL
	retf
; CLOSE_ALL_SOURCES: every open source file closed (CLOSE_LRU_FILE until none is left), then every
; source record's text blocks freed (FREE_SOURCE_BLOCKS over SOURCE_LIST_HEAD).
CLOSE_ALL_SOURCES:	cmp	word ptr ds:[OPEN_FILE_HEAD], 0
	je	@@1
	call	CLOSE_LRU_FILE
	jmp	CLOSE_ALL_SOURCES
@@1:	mov	cx, word ptr ds:[SOURCE_LIST_HEAD]
@@2:	jcxz	@@3
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	call	FREE_SOURCE_BLOCKS
	mov	cx, word ptr es:[bp+SRC_NEXT]
	jmp	@@2
@@3:	retf
; FAR_READ_CURRENT_LINE: the current source's next line read (READ_LINE, again while it asks).
FAR_READ_CURRENT_LINE:	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+SRC_LINE]
	call	READ_LINE
	jb	FAR_READ_CURRENT_LINE
	retf
; FAR_READ_SOURCE_LINE: the current source's place noted (LINE_SOURCE, SOURCE_LINE_NUMBER) and its
; next line read.
FAR_READ_SOURCE_LINE:	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]
	push	bx
	mov	bx, ax
	rol	bx, 4
	mov	bp, bx
	and	bp, -10h
	and	bx, 0Fh
	shl	bx, 1
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]
	pop	bx
	mov	word ptr ds:[LINE_SOURCE], ax
	mov	ax, word ptr es:[bp+SRC_LINE]
	mov	word ptr ds:[SOURCE_LINE_NUMBER], ax
	call	READ_LINE
	jb	FAR_READ_SOURCE_LINE
	retf
; FAR_SOURCE_DEPTH: a far entry for SOURCE_DEPTH on the current source.
FAR_SOURCE_DEPTH:	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]
	call	far ptr HANDLE_ADDRESS
	call	SOURCE_DEPTH
	retf
; SET_SOURCE_INDEX: the source ES:BP's file number (SRC_FILE_INDEX) := AX; far.
SET_SOURCE_INDEX:	mov	word ptr es:[bp+SRC_FILE_INDEX], ax
	retf
; SOURCE_FILE_LINE: the file place of the line AX of the source context DX (through the macro
; expansions it is inside, each giving its parent's line where it began): DX = ES = the file's
; source record and AX its line there, CX = its file number (SRC_FILE_INDEX); DX and CX 0 for none
; (the command line).
SOURCE_FILE_LINE:	push	ax
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	mov	cx, dx
	jcxz	@@1
	test	byte ptr es:[bp+SRC_KIND], SRCF_TEXT_IN_MEMORY
	jne	@@2
	mov	cx, word ptr es:[bp+SRC_FILE_INDEX]
@@1:	retf
@@2:	mov	ax, word ptr es:[bp+SRC_START_LINE]
	dec	ax
	mov	dx, word ptr es:[bp+SRC_PARENT]
	jmp	SOURCE_FILE_LINE
; SOURCE_CONTEXT_NAME: the name of the source context DX (a file's or macro's): ES:DI its text, CX
; its length (with its 0), DL 1 for a text source (a macro) and 0 for a file; "Command line" (DL 0)
; for none.
SOURCE_CONTEXT_NAME:	mov	cx, dx
	jcxz	@@1
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+SRC_NAME]
	mov	cl, byte ptr es:[bp+SRC_NAME_LENGTH]
	xor	ch, ch
	mov	dl, byte ptr es:[bp+SRC_KIND]
	and	dl, SRCF_TEXT_IN_MEMORY
	jmp	SMALL_HANDLE_ADDRESS
@@1:	push	ss
	pop	es
	mov	di, COMMAND_LINE_TEXT
	xor	dl, dl
	retf
; SOURCE_GOTO_LINE: the source DX positioned at its line AX (SOURCE_SEEK_LINE, then FIND_LINE_END
; over the lines left), so that the next read gives that line again (for /z); DI:SI its file
; position.
SOURCE_GOTO_LINE:	push	ax
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	cmp	ax, word ptr es:[bp+SRC_LINE]
	jb	@@4
	sub	ax, word ptr es:[bp+SRC_LINE]
	push	ax
	call	RESUME_SOURCE_FILE
@@1:	pop	cx
	call	far ptr ADDRESS_HANDLE
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax
	mov	si, word ptr es:[bp+SRC_BUFFER_POS]
	mov	ax, word ptr es:[bp+SRC_BUFFER]
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	add	si, bp
	add	si, 6
	mov	dx, cx
	jcxz	@@3
	push	dx
@@2:	push	cx
	call	FIND_LINE_END
	pop	cx
	loop	@@2
	pop	dx
@@3:	sub	si, bp
	sub	si, 6
	push	ss
	pop	ds
	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]
	call	far ptr HANDLE_ADDRESS
	add	word ptr es:[bp+SRC_LINE], dx
	mov	word ptr es:[bp+SRC_BUFFER_POS], si
	xor	di, di
	add	si, word ptr es:[bp+SRC_FILE_POS]
	adc	di, word ptr es:[bp+SRC_FILE_POS+2]
	retf
@@4:	push	ax
	xor	ax, ax
	mov	cx, ax
	mov	dx, ax
	call	SOURCE_SEEK_LINE
	jmp	@@1
; FAR_SET_SOURCE: the source DX made current (READ_SOURCE_SEGMENT, SOURCE_LIST_TAIL) at line AX and
; place DI:CX (a file position, or a text source's segment and offset; SOURCE_SEEK_LINE).
FAR_SET_SOURCE:	push	ax
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	mov	dx, cx
	mov	cx, di
	call	SOURCE_SEEK_LINE
	call	far ptr ADDRESS_HANDLE
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax
	retf
; FOR_EACH_SOURCE_FILE: the far routine at AX:SI called for every source file.
FOR_EACH_SOURCE_FILE:	mov	word ptr ds:[SOURCE_FILE_CALLBACK], si
	mov	word ptr ds:[SOURCE_FILE_CALLBACK+2], ax
	mov	cx, word ptr ds:[SOURCE_LIST_HEAD]
@@1:	jcxz	@@3
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	test	byte ptr es:[bp+SRC_KIND], SRCF_TEXT_IN_MEMORY
	jne	@@2
	push	es
	push	bp
	call	dword ptr ds:[SOURCE_FILE_CALLBACK]
	pop	bp
	pop	es
@@2:	mov	cx, word ptr es:[bp+SRC_NEXT]
	jmp	@@1
@@3:	retf
; COMPARE_SOURCE_POSITIONS: compare two places in the source, each a context (DX, DI: a file or
; macro expansion, nested through SRC_PARENT, its line SRC_PARENT_LINE) and a line (AX, CX); for
; different contexts they are compared at their common depth.
COMPARE_SOURCE_POSITIONS:	cmp	dx, di
	jne	@@2
	cmp	ax, cx
	retf
@@1:	cmp	dx, di
	retf
@@2:	or	dx, dx
	je	@@1
	or	di, di
	je	@@1
	push	es
	push	bp
	push	si
	push	dx
	push	bx
	push	ax
	mov	si, dx
	mov	dx, ax
	mov	ax, si
	call	far ptr HANDLE_ADDRESS
	call	SOURCE_DEPTH
	push	ax
	mov	ax, di
	call	far ptr HANDLE_ADDRESS
	call	SOURCE_DEPTH
	pop	bx
	push	ax
	push	bx
@@3:	cmp	ax, bx
	je	@@5
	ja	@@4
	push	ax
	mov	ax, si
	call	far ptr HANDLE_ADDRESS
	pop	ax
	mov	si, word ptr es:[bp+SRC_PARENT]
	mov	dx, word ptr es:[bp+SRC_PARENT_LINE]
	dec	dx
	dec	bx
	jmp	@@3
@@4:	push	ax
	mov	ax, di
	call	far ptr HANDLE_ADDRESS
	pop	ax
	mov	di, word ptr es:[bp+SRC_PARENT]
	mov	cx, word ptr es:[bp+SRC_PARENT_LINE]
	dec	cx
	dec	ax
	jmp	@@3
@@5:	cmp	si, di
	je	@@6
	mov	ax, si
	call	far ptr HANDLE_ADDRESS
	mov	si, word ptr es:[bp+SRC_PARENT]
	mov	dx, word ptr es:[bp+SRC_PARENT_LINE]
	dec	dx
	mov	ax, di
	call	far ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+SRC_PARENT]
	mov	cx, word ptr es:[bp+SRC_PARENT_LINE]
	dec	cx
	jmp	@@5
@@6:	pop	bx
	pop	ax
	cmp	dx, cx
	jne	@@7
	cmp	bx, ax
@@7:	pop	ax
	pop	bx
	pop	dx
	pop	si
	pop	bp
	pop	es
	retf
; READ_LINE: the next line of the source ES:BP into DI (CX at most), ending in a carriage return.
; Every 256 lines the break key is checked (CHECK_BREAK). In a text source the ":name" lines
; (GOTO's) are left out and the parameters replaced (SUBSTITUTE_PARAMS), or for a % line the text
; macros; at its end the next repetition begins (TEXT_END_ROUTINES). In MASM51 mode (MODEF_NOMASM51
; clear) a line ending in "\" is joined to the next. At the end of a nested source (an included
; file, a macro) carry is set and its parent resumed at its place; at the end of the outermost one,
; "Unexpected end of file encountered" (E_UNEXPECTED_END_OF_FILE).
READ_LINE:	inc	byte ptr ds:[BREAK_CHECK_COUNTER]
	jne	@@1
	push	es
	push	bp
	push	cx
	push	di
	call	far ptr CHECK_BREAK
	pop	di
	pop	cx
	pop	bp
	pop	es
@@1:	test	byte ptr es:[bp+SRC_KIND], SRCF_TEXT_IN_MEMORY
	je	READ_FILE_LINE
	push	cx
	push	di
READ_TEXT_LINE:	mov	di, RAW_LINE_BUFFER
	mov	cx, 400h
	push	di
	call	READ_RAW_LINE
	pop	si
	jb	@@5
	push	si
	mov	bx, CHAR_CLASSES
@@1:	lodsb
	xlatb
	test	al, 2
	jne	@@1
	dec	si
	lodsb
	cmp	al, ':'
	jne	@@3
@@2:	lodsb
	xlatb
	test	al, 2
	jne	@@2
	test	al, 80h
	je	@@3
	pop	si
	jmp	READ_TEXT_LINE
@@3:	pop	si
	pop	di
	pop	cx
	push	di
	test	byte ptr es:[bp+SRC_KIND], SRCF_TEXT_MACROS
	jne	@@4
	mov	dx, word ptr es:[bp+SRC_PARAMS]
	call	SUBSTITUTE_PARAMS
	pop	dx
	jmp	short JOIN_BACKSLASH_LINE
@@4:	call	SUBSTITUTE_TEXT_MACROS
	pop	dx
	jmp	short JOIN_BACKSLASH_LINE
@@5:	mov	bl, byte ptr es:[bp+SRC_KIND]
	and	bl, SRCF_REPEAT_KIND
	xor	bh, bh
	shl	bx, 1
	jmp	word ptr [bx+TEXT_END_ROUTINES]
; TEXT_END_COUNT, TEXT_END_NEXT: READ_LINE's routines for the end of a text source, by repeat kind
; (TEXT_END_ROUTINES): the count less 1 for a counted one, then the next repetition; without one,
; carry set as at the end of any nested source.
TEXT_END_COUNT:	sub	word ptr es:[bp+SRC_REPEAT], 1
	sbb	word ptr es:[bp+SRC_REPEAT_HIGH], 0
TEXT_END_NEXT:	call	NEXT_TEXT_REPETITION
	jb	READ_LINE_AGAIN
	jmp	READ_TEXT_LINE
READ_FILE_LINE:	push	di
	call	READ_RAW_LINE
	pop	dx
	jb	READ_FILE_END
JOIN_BACKSLASH_LINE:	cmp	word ptr [di-3], CR*100h+'\'
	je	@@3
	cmp	byte ptr [di-2], '\'
	je	@@2
@@1:	clc
	ret
@@2:	inc	di
	dec	cx
@@3:	testflag	word ptr ds:[MODE_FLAGS], MODEF_NOMASM51
	jne	@@1
	sub	di, 3
	cmp	di, dx
	jb	@@1
	add	cx, 3
	jmp	READ_LINE
READ_FILE_END:	push	cx
	push	di
	call	UNLINK_SOURCE_BLOCK
	mov	cx, word ptr ds:[BUFFERED_SOURCE_HEAD]
	call	far ptr ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], dx
	mov	word ptr es:[bp+SRC_BUFFERED_PREV], cx
	mov	word ptr es:[bp+SRC_BUFFERED_NEXT], 0
	jcxz	@@1
	push	ds
	push	bp
	push	es
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+SRC_BUFFERED_NEXT], dx
	pop	es
	pop	bp
	pop	ds
	jmp	short @@2
@@1:	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx
@@2:	mov	ax, word ptr es:[bp+SRC_PARENT]
	or	ax, ax
	je	ERROR_END_OF_SOURCE
	mov	word ptr ds:[SOURCE_STATE], ax
	call	far ptr HANDLE_ADDRESS
	call	RESUME_SOURCE_FILE
READ_LINE_AGAIN:	pop	di
	pop	cx
	stc
	ret
ERROR_END_OF_SOURCE:	call	far ptr FAR_CHECK_OPEN_BLOCKS
	mov	cx, E_UNEXPECTED_END_OF_FILE+ERRF_FATAL
	jmp	ERROR_REPORT_FAR
; END_TEXT_SOURCE: the text source ES:BP ended: its lines, its parameters and what is left of its
; repeat items or WHILE expression freed (TEXT_FREE_ROUTINES), and its parent made the current
; source.
END_TEXT_SOURCE:	call	FREE_SOURCE_BLOCKS
	push	es
	push	bp
	mov	di, bp
	add	di, SRC_PARAMS
	call	FREE_PARAM_LIST
	pop	bp
	pop	es
	mov	bl, byte ptr es:[bp+SRC_KIND]
	and	bl, SRCF_REPEAT_KIND
	xor	bh, bh
	shl	bx, 1
	jmp	word ptr [bx+TEXT_FREE_ROUTINES]
; TEXT_FREE_WHILE, TEXT_FREE_ITEMS, TEXT_FREE_DONE: END_TEXT_SOURCE's routines by repeat kind
; (TEXT_FREE_ROUTINES): the expression text freed; the items left freed; nothing to free: the
; parent, ES:BP's SRC_PARENT, made current and its buffer read again when it was given up
; (RESUME_SOURCE_FILE).
TEXT_FREE_WHILE:	mov	dx, word ptr es:[bp+SRC_REPEAT_HIGH]
	and	dx, dx
	je	TEXT_FREE_DONE
	mov	ax, word ptr es:[bp+SRC_REPEAT]
	push	es
	push	bp
	call	far ptr FREE_HANDLE
	pop	bp
	pop	es
	jmp	short TEXT_FREE_DONE
TEXT_FREE_ITEMS:	mov	ax, word ptr es:[bp+SRC_REPEAT]
	push	es
	push	bp
@@1:	and	ax, ax
	je	@@3
	call	far ptr HANDLE_ADDRESS
	push	word ptr es:[bp+RITEM_NEXT]
	mov	dx, word ptr es:[bp+RITEM_LENGTH]
	and	dx, dx
	je	@@2
	push	ax
	mov	ax, word ptr es:[bp+RITEM_TEXT]
	call	far ptr FREE_HANDLE
	pop	ax
@@2:	mov	dx, 1
	call	far ptr FREE_BLOCK
	pop	ax
	jmp	@@1
@@3:	pop	bp
	pop	es
TEXT_FREE_DONE:	mov	ax, word ptr es:[bp+SRC_PARENT]
	mov	word ptr ds:[SOURCE_STATE], ax
	call	far ptr HANDLE_ADDRESS
	jmp	RESUME_SOURCE_FILE
; READ_RAW_LINE: the next line of the source ES:BP into DI (CX at most), as it stands, its line feed
; made a carriage return, reading the next block of a file when needed. DI is past its end and CX
; what is left of the room. A line that does not fit is a fatal error (E_LINE_TOO_LONG). Carry at
; the end of the source.
READ_RAW_LINE:	mov	ax, word ptr es:[bp+SRC_BUFFER]
	and	ax, ax
	je	@@4
	mov	si, word ptr es:[bp+SRC_BUFFER_POS]
	push	bx
	mov	bx, ax
	rol	bx, 4
	mov	bp, bx
	and	bp, -10h
	and	bx, 0Fh
	shl	bx, 1
	mov	ds, word ptr ss:[bx+HEAP_SEGMENTS]
	pop	bx
	push	ss
	pop	es
	add	si, bp
	add	si, 6
@@1:	mov	bx, word ptr ds:[bp+TBLK_END]
	add	bx, bp
	sub	bx, si
	cmp	bx, cx
	jb	@@5
	mov	ah, LF
@@2:	lodsb
	stosb
	cmp	al, ah
	loopne	@@2
	jne	@@8
@@3:	mov	byte ptr es:[di-1], CR
	sub	si, bp
	sub	si, 6
	push	ds
	pop	es
	call	far ptr ADDRESS_HANDLE
	push	ss
	pop	ds
	push	bx
	mov	bx, word ptr ds:[READ_SOURCE_SEGMENT]
	rol	bx, 4
	mov	bp, bx
	and	bp, -10h
	and	bx, 0Fh
	shl	bx, 1
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]
	pop	bx
	mov	word ptr es:[bp+SRC_BUFFER], ax
	mov	word ptr es:[bp+SRC_BUFFER_POS], si
	inc	word ptr es:[bp+SRC_LINE]
	clc
	ret
@@4:	push	cx
	push	di
	call	SOURCE_NEXT_BLOCK
	pop	di
	pop	cx
	jae	READ_RAW_LINE
	ret
@@5:	and	bx, bx
	je	@@7
	xchg	cx, bx
	mov	ah, LF
@@6:	lodsb
	stosb
	dec	bx
	cmp	al, ah
	loopne	@@6
	mov	cx, bx
	je	@@3
@@7:	push	cx
	call	NEXT_TEXT_BLOCK
	pop	cx
	jb	@@9
	jcxz	@@8
	jmp	@@1
@@8:	push	ss
	pop	ds
	mov	cx, E_LINE_TOO_LONG+ERRF_FATAL
	jmp	ERROR_REPORT_FAR
@@9:	push	ss
	pop	ds
	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]
	call	far ptr HANDLE_ADDRESS
	stc
	ret
; FIND_LINE_END, NEXT_TEXT_BLOCK: the end of the line at DS:SI in a text block (its line feed); or
; the next block of a chained text.
FIND_LINE_END:	mov	cx, word ptr ds:[bp+TBLK_END]
	add	cx, bp
	sub	cx, si
	je	@@2
	mov	ah, LF
@@1:	lodsb
	cmp	al, ah
	loopne	@@1
	je	@@3
@@2:	call	NEXT_TEXT_BLOCK
	jae	FIND_LINE_END
@@3:	ret
NEXT_TEXT_BLOCK:	mov	cx, word ptr ds:[bp+TBLK_NEXT]
	jcxz	@@1
	push	es
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	pop	es
	mov	si, bp
	add	si, 6
	clc
	ret
@@1:	sub	si, bp
	sub	si, 6
	push	ss
	pop	ds
	push	es
	push	di
	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]
	call	far ptr HANDLE_ADDRESS
	mov	word ptr es:[bp+SRC_BUFFER_POS], si
	call	SOURCE_NEXT_BLOCK
	jb	@@2
	mov	ax, word ptr es:[bp+SRC_BLOCKS]
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	si, bp
	add	si, 6
	clc
@@2:	pop	di
	pop	es
	ret
; SOURCE_DEPTH: AX = how deep the source context ES:BP is nested (its parents through SRC_PARENT).
SOURCE_DEPTH:	xor	ax, ax
@@1:	mov	bx, word ptr es:[bp+SRC_PARENT]
	and	bx, bx
	je	@@2
	push	ax
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	inc	ax
	jmp	@@1
@@2:	ret
; TEXT_QUEUE_RESET, TEXT_QUEUE_BODY, TEXT_QUEUE_CLOSE, TEXT_QUEUE_TRIM, TEXT_QUEUE_BLOCK: building
; the chain of text blocks of a source (generated lines for QUEUE_TEXT_LINE, or a block read from a
; file by SOURCE_REOPEN), the block being filled at TEXT_QUEUE_SEG: RESET aims the chain at the
; source ES:BP's SRC_BLOCKS (nothing freed), BODY at NEW_TEXT_BLOCKS, the lines of the text source
; being made; CLOSE links the current block into the chain; TRIM frees the current block's unused
; end, links it and ends the chain; BLOCK allocates a new block for AX bytes after its 6-byte
; header, less when the largest free block is smaller (at least 2 paragraphs) (TBLK_SIZE its size,
; TBLK_END the offset filled to).
TEXT_QUEUE_RESET:	mov	word ptr ds:[TEXT_QUEUE_SEG], 0
	mov	word ptr ds:[TEXT_QUEUE_PTR], bp
	add	word ptr ds:[TEXT_QUEUE_PTR], 0Ch
	mov	word ptr ds:[TEXT_QUEUE_PTR+2], es
	ret
TEXT_QUEUE_BODY:	mov	word ptr ds:[TEXT_QUEUE_SEG], 0
	mov	word ptr ds:[TEXT_QUEUE_PTR], NEW_TEXT_BLOCKS
	mov	word ptr ds:[TEXT_QUEUE_PTR_SEG], ss
	ret
TEXT_QUEUE_CLOSE:	les	di, dword ptr ds:[TEXT_QUEUE_PTR]
	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]
	stosw
	call	far ptr HANDLE_ADDRESS
	mov	word ptr ds:[TEXT_QUEUE_PTR+2], es
	mov	word ptr ds:[TEXT_QUEUE_PTR], bp
	add	word ptr ds:[TEXT_QUEUE_PTR], 0
	mov	word ptr ds:[TEXT_QUEUE_SEG], 0
	ret
TEXT_QUEUE_TRIM:	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]
	and	ax, ax
	je	@@2
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+TBLK_END]
	add	ax, 0Fh
	mov	cl, 4
	shr	ax, cl
	mov	dx, word ptr es:[bp+TBLK_SIZE]
	shr	dx, cl
	sub	dx, ax
	je	@@1
	add	ax, word ptr ds:[TEXT_QUEUE_SEG]
	call	far ptr FREE_BLOCK
	shl	dx, cl
	sub	word ptr es:[bp+TBLK_SIZE], dx
@@1:	call	TEXT_QUEUE_CLOSE
@@2:	les	di, dword ptr ds:[TEXT_QUEUE_PTR]
	xor	ax, ax
	stosw
	ret
TEXT_QUEUE_BLOCK:	add	ax, 15h
	mov	cl, 4
	shr	ax, cl
	push	ax
	call	far ptr LARGEST_FREE_BLOCK
	pop	cx
	cmp	ax, cx
	jb	@@1
	mov	ax, cx
@@1:	cmp	ax, 2
	jae	@@2
	mov	ax, 2
@@2:	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	mov	word ptr ds:[TEXT_QUEUE_SEG], ax
	call	far ptr HANDLE_ADDRESS
	mov	ax, cx
	mov	cl, 4
	shl	ax, cl
	mov	word ptr es:[bp+TBLK_SIZE], ax
	mov	word ptr es:[bp+TBLK_END], 6
	ret
; FREE_SOURCE_BLOCKS, SOURCE_RESET_BUFFER: the source ES:BP's chain of text blocks freed (SRC_BLOCKS
; and SRC_BUFFER cleared); or its reading set back to the start of its first text block (SRC_BUFFER
; := SRC_BLOCKS, offset 0).
FREE_SOURCE_BLOCKS:	xor	ax, ax
	mov	word ptr es:[bp+SRC_BUFFER], ax
	xchg	word ptr es:[bp+SRC_BLOCKS], ax
	push	es
	push	bp
@@1:	and	ax, ax
	je	@@2
	call	far ptr HANDLE_ADDRESS
	push	word ptr es:[bp+TBLK_NEXT]
	mov	dx, word ptr es:[bp+TBLK_SIZE]
	mov	cl, 4
	shr	dx, cl
	call	far ptr FREE_BLOCK
	pop	ax
	jmp	@@1
@@2:	pop	bp
	pop	es
	ret
SOURCE_RESET_BUFFER:	mov	ax, word ptr es:[bp+SRC_BLOCKS]
	mov	word ptr es:[bp+SRC_BUFFER], ax
	mov	word ptr es:[bp+SRC_BUFFER_POS], 0
	ret
; OPEN_SOURCE_FILE: (re)open the source context ES:BP's file, closing another when too many are
; open: "Can't locate file".
OPEN_SOURCE_FILE:	test	byte ptr es:[bp+SRC_KIND], SRCF_OPEN
	jne	@@2
	cmp	word ptr ds:[OPEN_FILES_LEFT], 0
	jne	@@1
	push	es
	push	bp
	call	CLOSE_LRU_FILE
	pop	bp
	pop	es
@@1:	push	es
	push	bp
	mov	ax, word ptr es:[bp+SRC_NAME]
	call	far ptr SMALL_HANDLE_ADDRESS
	push	ds
	push	es
	pop	ds
	mov	dx, di
	mov	al, 0
	call	far ptr DOS_OPEN
	pop	ds
	pop	bp
	pop	es
	jb	@@6
	mov	word ptr es:[bp+SRC_HANDLE], bx
	or	byte ptr es:[bp+SRC_KIND], SRCF_OPEN
	dec	word ptr ds:[OPEN_FILES_LEFT]
	jmp	short @@3
@@2:	call	UNLINK_OPEN_FILE
@@3:	mov	cx, word ptr ds:[OPEN_FILE_TAIL]
	call	far ptr ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr ds:[OPEN_FILE_TAIL], dx
	mov	word ptr es:[bp+SRC_OPEN_NEXT], cx
	mov	word ptr es:[bp+SRC_OPEN_PREV], 0
	jcxz	@@4
	push	ds
	push	bp
	push	es
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+SRC_OPEN_PREV], dx
	pop	es
	pop	bp
	pop	ds
	jmp	short @@5
@@4:	mov	word ptr ds:[OPEN_FILE_HEAD], dx
@@5:	ret
@@6:	call	far ptr ADDRESS_HANDLE
	mov	di, ax
	mov	cx, E_CANT_LOCATE_FILE+ERRF_FATAL+ERRF_SOURCE
	jmp	ERROR_REPORT_FAR
; RELEASE_SOURCE_BUFFER: the source ES:BP's buffer given up: its file position moved to the read
; point (SRC_FILE_POS += SRC_BUFFER_POS) so that it can be read again from there, the end-of-file
; bit (40h) cleared, its blocks freed and their paragraphs returned to SOURCE_PARAS_LEFT, and the
; source taken out of the list of buffered sources (into UNLINK_SOURCE_BLOCK).
RELEASE_SOURCE_BUFFER:	mov	ax, word ptr es:[bp+SRC_BUFFER_POS]
	add	word ptr es:[bp+SRC_FILE_POS], ax
	adc	word ptr es:[bp+SRC_FILE_POS+2], 0
	mov	word ptr es:[bp+SRC_BUFFER_POS], 0
	and	byte ptr es:[bp+SRC_KIND], not SRCF_END_READ
	push	es
	push	bp
	mov	ax, word ptr es:[bp+SRC_BLOCKS]
	call	far ptr HANDLE_ADDRESS
	mov	dx, word ptr es:[bp+TBLK_SIZE]
	pop	bp
	pop	es
	mov	cl, 4
	shr	dx, cl
	add	word ptr ds:[SOURCE_PARAS_LEFT], dx
	call	FREE_SOURCE_BLOCKS
; UNLINK_SOURCE_BLOCK, UNLINK_OPEN_FILE: the source ES:BP taken out of the list of buffered sources
; (SRC_BUFFERED_NEXT), or of open files (SRC_OPEN_NEXT).
UNLINK_SOURCE_BLOCK:	push	bp
	push	es
	mov	dx, word ptr es:[bp+SRC_BUFFERED_NEXT]
	mov	cx, word ptr es:[bp+SRC_BUFFERED_PREV]
	jcxz	@@1
	push	ds
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+SRC_BUFFERED_NEXT], dx
	pop	ds
	jmp	short @@2
@@1:	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx
@@2:	and	dx, dx
	je	@@3
	push	ds
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+SRC_BUFFERED_PREV], cx
	pop	ds
	jmp	short @@4
@@3:	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], cx
@@4:	pop	es
	pop	bp
	ret
; CLOSE_LRU_FILE: close the least recently used source file (it is reopened when needed).
CLOSE_LRU_FILE:	mov	ax, word ptr ds:[OPEN_FILE_HEAD]
	call	far ptr HANDLE_ADDRESS
	inc	word ptr ds:[OPEN_FILES_LEFT]
	and	byte ptr es:[bp+SRC_KIND], not SRCF_OPEN
	mov	bx, word ptr es:[bp+SRC_HANDLE]
	call	far ptr DOS_CLOSE
UNLINK_OPEN_FILE:	push	bp
	push	es
	mov	dx, word ptr es:[bp+SRC_OPEN_NEXT]
	mov	cx, word ptr es:[bp+SRC_OPEN_PREV]
	jcxz	@@1
	push	ds
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+SRC_OPEN_NEXT], dx
	pop	ds
	jmp	short @@2
@@1:	mov	word ptr ds:[OPEN_FILE_TAIL], dx
@@2:	and	dx, dx
	je	@@3
	push	ds
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+SRC_OPEN_PREV], cx
	pop	ds
	jmp	short @@4
@@3:	mov	word ptr ds:[OPEN_FILE_HEAD], cx
@@4:	pop	es
	pop	bp
	ret
; INIT_SOURCE_RECORD: a new source record at AX: its name handle DI, name length DL (with its 0) and
; kind BL; its parent the current source (READ_SOURCE_SEGMENT, with that one's line and
; SOURCE_LINE_NUMBER+1 noted); linked into the source list after SOURCE_LIST_TAIL and made the tail.
; DX = ES = the record.
INIT_SOURCE_RECORD:	push	di
	call	far ptr HANDLE_ADDRESS
	mov	di, bp
	push	es
	pop	ds
	mov	byte ptr [di+SRC_NAME_LENGTH], dl
	pop	word ptr [di+SRC_NAME]
	mov	byte ptr [di+SRC_KIND], bl
	mov	dx, ax
	xor	ax, ax
	mov	word ptr [di+SRC_LINE], ax
	mov	word ptr [di+SRC_BLOCKS], ax
	mov	word ptr [di+SRC_PARENT_LINE], ax
	mov	cx, word ptr ss:[READ_SOURCE_SEGMENT]
	mov	word ptr [di+SRC_PARENT], cx
	jcxz	@@1
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+SRC_LINE]
	mov	word ptr [di+SRC_PARENT_LINE], ax
	mov	ax, word ptr ss:[SOURCE_LINE_NUMBER]
	inc	ax
	mov	word ptr [di+SRC_START_LINE], ax
@@1:	mov	ax, ds
	mov	es, ax
	mov	bp, di
	push	ss
	pop	ds
	mov	cx, word ptr ds:[SOURCE_LIST_TAIL]
	jcxz	@@2
	push	ds
	push	bp
	push	es
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	di, bp
	push	es
	pop	ds
	pop	es
	pop	bp
	mov	cx, word ptr [di+SRC_NEXT]
	mov	word ptr [di+SRC_NEXT], dx
	pop	ds
	jmp	short @@3
@@2:	mov	cx, word ptr ds:[SOURCE_LIST_HEAD]
	mov	word ptr ds:[SOURCE_LIST_HEAD], dx
@@3:	mov	word ptr es:[bp+SRC_NEXT], cx
	mov	word ptr ds:[SOURCE_LIST_TAIL], dx
	ret
; SOURCE_SEEK_LINE, SOURCE_NEXT_BLOCK, SOURCE_REOPEN_AT, SOURCE_REOPEN: the source ES:BP positioned
; at line AX and place CX:DX (a file position; for a text source its segment and offset): within the
; buffer when it holds that place, else the file (re)opened ("Can't locate file" when it cannot be:
; OPEN_SOURCE_FILE), sought and a block of up to SOURCE_READ_SIZE read (fatal code 5 when the seek
; or read fails; at the end of the file a line feed added and SRCF_END_READ set), the block's
; paragraphs taken from SOURCE_PARAS_LEFT (the buffers first in BUFFERED_SOURCE_HEAD's list released
; while short) and the source made the newest buffered one. SOURCE_NEXT_BLOCK reads the next block
; from the read point; carry for a text source or after the end of the file. SOURCE_REOPEN_AT first
; gives up the old buffer.
SOURCE_SEEK_LINE:	mov	word ptr es:[bp+SRC_LINE], ax
	cmp	word ptr es:[bp+SRC_BLOCKS], 0
	je	SOURCE_REOPEN
	mov	si, dx
	mov	di, cx
	sub	si, word ptr es:[bp+SRC_FILE_POS]
	sbb	di, word ptr es:[bp+SRC_FILE_POS+2]
	jb	SOURCE_REOPEN_AT
	and	di, di
	jne	SOURCE_REOPEN_AT
	push	es
	push	bp
	mov	ax, word ptr es:[bp+SRC_BLOCKS]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+TBLK_END]
	sub	ax, 6
	cmp	si, ax
	pop	bp
	pop	es
	jae	SOURCE_REOPEN_AT
	mov	word ptr es:[bp+SRC_BUFFER_POS], si
	ret
; RESUME_SOURCE_FILE: the source ES:BP to be read again after another one: a file whose buffer was
; given up (SRC_BLOCKS 0) and not at its end is read again at its place; else nothing.
RESUME_SOURCE_FILE:	test	byte ptr es:[bp+SRC_KIND], SRCF_TEXT_IN_MEMORY+SRCF_END_READ
	jne	@@1
	cmp	word ptr es:[bp+SRC_BLOCKS], 0
	je	SOURCE_READ_BLOCK
@@1:	ret
; SOURCE_NEXT_BLOCK: the next block of the file ES:BP read, at the place reached in it
; (SOURCE_READ_AT); carry when there is no more: a text source, or a file whose end is in the
; buffer.
SOURCE_NEXT_BLOCK:	test	byte ptr es:[bp+SRC_KIND], SRCF_TEXT_IN_MEMORY+SRCF_END_READ
	jne	@@1
	mov	dx, word ptr es:[bp+SRC_FILE_POS]
	mov	cx, word ptr es:[bp+SRC_FILE_POS+2]
	add	dx, word ptr es:[bp+SRC_BUFFER_POS]
	adc	cx, 0
	call	SOURCE_READ_AT
	clc
	ret
@@1:	stc
	ret
; SOURCE_READ_AT: the file ES:BP read at CX:DX: SOURCE_REOPEN, after giving up the buffer it has.
SOURCE_READ_AT:	cmp	word ptr es:[bp+SRC_BLOCKS], 0
	je	SOURCE_REOPEN
SOURCE_REOPEN_AT:	push	cx
	push	dx
	call	RELEASE_SOURCE_BUFFER
	pop	dx
	pop	cx
SOURCE_REOPEN:	mov	word ptr es:[bp+SRC_FILE_POS], dx
	mov	word ptr es:[bp+SRC_FILE_POS+2], cx
SOURCE_READ_BLOCK:	call	TEXT_QUEUE_RESET
	call	OPEN_SOURCE_FILE
	xor	al, al
	mov	bx, word ptr es:[bp+SRC_HANDLE]
	mov	dx, word ptr es:[bp+SRC_FILE_POS]
	mov	cx, word ptr es:[bp+SRC_FILE_POS+2]
	call	far ptr DOS_SEEK
	jb	@@2
	mov	bx, word ptr es:[bp+SRC_HANDLE]
	mov	si, word ptr es:[bp+SRC_FILE_POS]
	push	es
	push	bp
	mov	ax, word ptr ds:[SOURCE_READ_SIZE]
	push	bx
	push	si
	call	TEXT_QUEUE_BLOCK
	pop	si
	pop	bx
	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]
	call	far ptr HANDLE_ADDRESS
	mov	cx, word ptr es:[bp+TBLK_SIZE]
	sub	cx, 6
	mov	ax, es
	mov	dx, bp
	add	dx, 6
	cmp	cx, 1000h
	jb	@@1
	add	cx, si
	and	cx, 0F000h
	sub	cx, si
@@1:	call	far ptr DOS_READ
	jae	@@3
@@2:	mov	byte ptr ds:[FATAL_ERROR_CODE], 5
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
@@3:	mov	si, ax
	add	si, 6
	mov	word ptr es:[bp+TBLK_END], si
	or	ax, ax
	je	@@4
	cmp	ax, cx
	je	@@7
@@4:	mov	byte ptr es:[bp+si], LF
	inc	word ptr es:[bp+TBLK_END]
	pop	bp
	pop	es
	or	byte ptr es:[bp+SRC_KIND], SRCF_END_READ
	call	UNLINK_OPEN_FILE
	mov	cx, word ptr ds:[OPEN_FILE_HEAD]
	call	far ptr ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr ds:[OPEN_FILE_HEAD], dx
	mov	word ptr es:[bp+SRC_OPEN_PREV], cx
	mov	word ptr es:[bp+SRC_OPEN_NEXT], 0
	jcxz	@@5
	push	ds
	push	bp
	push	es
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+SRC_OPEN_NEXT], dx
	pop	es
	pop	bp
	pop	ds
	jmp	short @@6
@@5:	mov	word ptr ds:[OPEN_FILE_TAIL], dx
@@6:	jmp	short @@8
@@7:	pop	bp
	pop	es
	and	byte ptr es:[bp+SRC_KIND], not SRCF_END_READ
@@8:	push	es
	push	bp
	call	TEXT_QUEUE_TRIM
	pop	bp
	pop	es
	call	SOURCE_RESET_BUFFER
	push	es
	push	bp
	mov	ax, word ptr es:[bp+SRC_BLOCKS]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+TBLK_SIZE]
	mov	cl, 4
	shr	ax, cl
@@9:	cmp	word ptr ds:[SOURCE_PARAS_LEFT], ax
	jb	@@12
	sub	word ptr ds:[SOURCE_PARAS_LEFT], ax
	pop	bp
	pop	es
	mov	cx, word ptr ds:[BUFFERED_SOURCE_TAIL]
	call	far ptr ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx
	mov	word ptr es:[bp+SRC_BUFFERED_NEXT], cx
	mov	word ptr es:[bp+SRC_BUFFERED_PREV], 0
	jcxz	@@10
	push	ds
	push	bp
	push	es
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+SRC_BUFFERED_PREV], dx
	pop	es
	pop	bp
	pop	ds
	jmp	short @@11
@@10:	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], dx
@@11:	ret
@@12:	push	ax
	mov	ax, word ptr ds:[BUFFERED_SOURCE_HEAD]
	call	far ptr HANDLE_ADDRESS
	call	RELEASE_SOURCE_BUFFER
	pop	ax
	jmp	@@9
; ALLOC_SOURCE_RECORD: AX = a block of BP paragraphs for a source record (3 for a file, 2 for a text
; source), carved from the source record pool (SOURCE_POOL_SEG; when it has too few left, its rest
; freed and a new pool of up to 200h paragraphs allocated).
ALLOC_SOURCE_RECORD:	cmp	word ptr ds:[SOURCE_POOL_LEFT], bp
	jae	@@2
	push	dx
	mov	dx, word ptr ds:[SOURCE_POOL_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[SOURCE_POOL_LEFT], 0
	mov	ax, word ptr ds:[SOURCE_POOL_SEG]
	call	far ptr FREE_BLOCK
@@1:	pop	dx
	mov	ax, bp
	mov	cx, 200h
	call	far ptr ALLOC_BLOCK
	mov	word ptr ds:[SOURCE_POOL_LEFT], cx
	mov	word ptr ds:[SOURCE_POOL_SEG], ax
@@2:	mov	ax, word ptr ds:[SOURCE_POOL_SEG]
	add	word ptr ds:[SOURCE_POOL_SEG], bp
	sub	word ptr ds:[SOURCE_POOL_LEFT], bp
	ret
; FIND_EARLIER_SOURCE: in a later pass, the source record the earlier pass made at this place: ES =
; CX = the record after SOURCE_LIST_TAIL whose parent is the current source and whose parent line is
; its current line; carry in the first pass, with no current source, or when there is none.
FIND_EARLIER_SOURCE:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_MOVED+PASSF_SECOND
	je	@@2
	mov	cx, word ptr ds:[READ_SOURCE_SEGMENT]
	jcxz	@@2
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	dx, cx
	mov	ax, word ptr es:[bp+SRC_LINE]
	push	ax
	mov	ax, word ptr ds:[SOURCE_LIST_TAIL]
	call	far ptr HANDLE_ADDRESS
	pop	ax
@@1:	mov	cx, word ptr es:[bp+SRC_NEXT]
	jcxz	@@2
	push	ax
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	cmp	ax, word ptr es:[bp+SRC_PARENT_LINE]
	jne	@@1
	cmp	dx, word ptr es:[bp+SRC_PARENT]
	jne	@@1
	ret
@@2:	stc
	ret
; SUBSTITUTE_PARAMS, SUBSTITUTE_TEXT_MACROS: the line DS:SI (ending in a carriage return) copied to
; SS:DI (CX at most) with the names in it replaced: those of the parameter list DX
; (FIND_SUBST_PARAM), or text macros (FIND_SUBST_TEXT_MACRO). A single "&" joining a name to other
; text is dropped; between quotes and after ";" in Ideal mode only a name after "&" is replaced;
; what follows ";;" is dropped. DI past the end, CX what is left of the room; a line that does not
; fit is a fatal error (E_LINE_TOO_LONG).
SUBSTITUTE_PARAMS:	mov	word ptr ds:[SUBST_PARAMS], dx
	mov	ax, offset FIND_SUBST_PARAM
	jmp	short SUBSTITUTE_LINE
; FIND_SUBST_PARAM, FIND_SUBST_TEXT_MACRO: SUBSTITUTE_LINE's ways (SUBST_FIND_ROUTINE) to find the
; text for the name DS:SI (CX characters): ES:DI and CX, carry when the name is not one to replace.
FIND_SUBST_PARAM:	mov	dx, word ptr ds:[SUBST_PARAMS]
	jmp	FIND_PARAM
SUBSTITUTE_TEXT_MACROS:	mov	ax, offset FIND_SUBST_TEXT_MACRO
	jmp	short SUBSTITUTE_LINE
FIND_SUBST_TEXT_MACRO:	call	far ptr TEXT_MACRO_BY_NAME
	ret
; SUBSTITUTE_LINE: the common part of SUBSTITUTE_PARAMS and SUBSTITUTE_TEXT_MACROS (AX the routine
; for SUBST_FIND_ROUTINE), character by character through the class bits in CHAR_CLASSES.
SUBSTITUTE_LINE:	push	es
	push	bp
	push	ss
	pop	es
	mov	word ptr ds:[SUBST_LINE_START], di
	mov	word ptr ds:[SUBST_FIND_ROUTINE], ax
	mov	byte ptr ds:[SUBST_OVERFLOW], 0
	mov	bx, CHAR_CLASSES
SUBST_NEXT_CHAR:	lodsb
SUBST_CHAR:	jcxz	ERROR_SUBST_TOO_LONG
	dec	cx
	stosb
	xlatb
	test	al, 2
	jne	SUBST_NEXT_CHAR
	dec	di
	inc	cx
	test	al, 80h
	jne	@@6
	test	al, 40h
	jne	SUBST_QUOTED
	test	al, 10h
	jne	@@3
	test	al, 4
	jne	@@5
	test	al, 1
	jne	SUBST_LINE_END
@@1:	inc	di
	dec	cx
	jmp	SUBST_NEXT_CHAR
@@2:	lodsb
	cmp	al, '&'
	jne	SUBST_CHAR
	jcxz	ERROR_SUBST_TOO_LONG
	dec	cx
	stosb
	jmp	@@2
@@3:	dec	si
@@4:	lodsb
	cmp	al, '&'
	je	SUBST_CHAR
	jcxz	ERROR_SUBST_TOO_LONG
	dec	cx
	stosb
	xlatb
	test	al, 90h
	jne	@@4
	dec	si
	dec	di
	inc	cx
	jmp	SUBST_NEXT_CHAR
@@5:	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
@@6:	cmp	byte ptr [si-1], '&'
	je	@@2
	dec	si
	push	di
	call	SUBST_COPY_NAME
	pop	ax
	jb	SUBST_NEXT_CHAR
	mov	di, ax
	call	SUBST_PUT_TEXT
	jmp	SUBST_NEXT_CHAR
SUBST_END_LINE:	mov	al, CR
SUBST_LAST_CHAR:	jcxz	ERROR_SUBST_TOO_LONG
	dec	cx
	stosb
	cmp	byte ptr ds:[SUBST_OVERFLOW], 0
	jne	ERROR_SUBST_TOO_LONG
	pop	bp
	pop	es
	ret
ERROR_SUBST_TOO_LONG:	mov	cx, E_LINE_TOO_LONG+ERRF_FATAL
	jmp	ERROR_REPORT_FAR
SUBST_QUOTED:	dec	si
	lodsb
	jcxz	ERROR_SUBST_TOO_LONG
	dec	cx
	stosb
	mov	ah, al
@@1:	lodsb
	cmp	al, CR
	je	SUBST_LAST_CHAR
	jcxz	ERROR_SUBST_TOO_LONG
	dec	cx
	stosb
	cmp	al, '&'
	je	@@2
	cmp	al, ah
	jne	@@1
	lodsb
	cmp	al, ah
	jne	SUBST_CHAR_JUMP
	jcxz	ERROR_SUBST_TOO_LONG
	dec	cx
	stosb
	jmp	@@1
@@2:	push	ax
	call	SUBST_AFTER_AMPERSAND
	pop	ax
	jmp	@@1
SUBST_LINE_END:	dec	si
	lodsb
	cmp	al, CR
	je	SUBST_LAST_CHAR
	jcxz	ERROR_SUBST_TOO_LONG
	dec	cx
	stosb
	lodsb
	cmp	al, ';'
	je	SUBST_END_LINE
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	SUBST_COMMENT
SUBST_CHAR_JUMP:	jmp	SUBST_CHAR
SUBST_COMMENT:	cmp	al, CR
	je	SUBST_LAST_CHAR
	jcxz	ERROR_SUBST_TOO_LONG
	dec	cx
	stosb
	cmp	al, '&'
	jne	@@1
	call	SUBST_AFTER_AMPERSAND
@@1:	lodsb
	jmp	SUBST_COMMENT
; SUBST_AFTER_AMPERSAND: after an "&" between quotes or in a comment: when a name that is to be
; replaced follows at DS:SI, its text put in place of the "&" and the name, and an "&" right after
; it left out; else nothing.
SUBST_AFTER_AMPERSAND:	mov	al, byte ptr [si]
	xlatb
	test	al, 80h
	je	@@2
	push	di
	call	SUBST_COPY_NAME
	pop	dx
	jb	@@2
	mov	di, dx
	cmp	di, word ptr ds:[SUBST_LINE_START]
	je	@@1
	cmp	byte ptr es:[di-1], '&'
	jne	@@1
	dec	di
	inc	cx
@@1:	call	SUBST_PUT_TEXT
	cmp	byte ptr [si], '&'
	jne	@@2
	inc	si
@@2:	ret
SUBST_TOO_LONG_JUMP:	jmp	ERROR_SUBST_TOO_LONG
; SUBST_COPY_NAME: the name at DS:SI copied to ES:DI and looked for (SUBST_FIND_ROUTINE), its text
; noted in SUBST_TEXT and SUBST_TEXT_LENGTH; SI and DI past the name; carry when it is not to be
; replaced.
SUBST_COPY_NAME:	mov	bp, di
	jcxz	SUBST_TOO_LONG_JUMP
	dec	cx
	movsb
@@1:	lodsb
	cmp	al, '&'
	je	@@2
	jcxz	SUBST_TOO_LONG_JUMP
	dec	cx
	stosb
	xlatb
	test	al, 90h
	jne	@@1
	dec	di
	inc	cx
@@2:	dec	si
	push	ds
	push	si
	push	es
	push	di
	push	cx
	mov	cx, di
	mov	si, bp
	sub	cx, si
	call	word ptr ds:[SUBST_FIND_ROUTINE]
	mov	word ptr ds:[SUBST_TEXT], di
	mov	word ptr ds:[SUBST_TEXT_SEG], es
	mov	word ptr ds:[SUBST_TEXT_LENGTH], cx
	mov	bx, CHAR_CLASSES
	pop	cx
	pop	di
	pop	es
	pop	si
	pop	ds
	ret
; SUBST_PUT_TEXT: the text found (SUBST_TEXT, SUBST_TEXT_LENGTH) put at ES:DI.
SUBST_PUT_TEXT:	sub	cx, word ptr ds:[SUBST_TEXT_LENGTH]
	jb	SUBST_TOO_LONG_JUMP
	push	ds
	push	si
	push	cx
	mov	cx, word ptr ds:[SUBST_TEXT_LENGTH]
	lds	si, dword ptr ds:[SUBST_TEXT]
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	cx
	pop	si
	pop	ds
	ret
; PARAM_POOL_INIT: no paragraphs in the pool of parameter blocks.
PARAM_POOL_INIT:	mov	word ptr ds:[PARAM_POOL_LEFT], 0
	ret
; PARAM_LIST_START: an empty parameter list whose head is the word at ES:DI; ADD_TEXT_PARAM links
; the next blocks to it (PARAM_LINK).
PARAM_LIST_START:	mov	word ptr ds:[PARAM_LINK], di
	mov	word ptr ds:[PARAM_LINK_SEG], es
	mov	word ptr es:[di], 0
	ret
; FREE_PARAM_POOL: give back the unused paragraphs of the pool of parameter blocks (PARAM_POOL_SEG,
; PARAM_POOL_LEFT), so that the next ALLOC_PARAM starts a new one; carry clear when something was
; freed, set when nothing was left.
FREE_PARAM_POOL:	mov	dx, word ptr ds:[PARAM_POOL_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[PARAM_POOL_LEFT], 0
	mov	ax, word ptr ds:[PARAM_POOL_SEG]
	call	far ptr FREE_BLOCK
	clc
	ret
@@1:	stc
	ret
; FREE_PARAM_LIST: the parameters in the list whose head is the word at ES:DI freed with their
; texts; the list is then empty.
FREE_PARAM_LIST:	push	es
	push	di
	mov	ax, word ptr es:[di]
@@1:	and	ax, ax
	je	@@2
	call	far ptr HANDLE_ADDRESS
	push	ax
	call	FREE_PARAM_TEXT
	pop	ax
	push	word ptr es:[bp+PARM_NEXT]
	mov	dx, 1
	call	far ptr FREE_BLOCK
	pop	ax
	jmp	@@1
@@2:	pop	di
	pop	es
	mov	word ptr es:[di], ax
	ret
; ADD_TEXT_PARAM: a parameter added to the end of the list being built: the name of the symbol AX, a
; copy of the text of CX characters at DS:BX, and the flags DL (PARMF_LOCAL).
ADD_TEXT_PARAM:	jcxz	@@1
	push	ax
	mov	ax, cx
	call	far ptr ALLOC_HANDLE
	push	si
	push	cx
	mov	si, bx
	rep movsb
	pop	cx
	pop	si
	mov	bx, ax
	pop	ax
@@1:	push	bx
	push	cx
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_SYMBOL_NAME_SOURCE
	push	es
	push	di
	push	cx
	call	ALLOC_PARAM
	call	far ptr HANDLE_ADDRESS
	pop	word ptr es:[bp+PARM_NAME_LENGTH]
	pop	word ptr es:[bp+PARM_NAME]
	pop	word ptr es:[bp+PARM_NAME+2]
	pop	word ptr es:[bp+PARM_TEXT_LENGTH]
	pop	word ptr es:[bp+PARM_TEXT]
	mov	byte ptr es:[bp+PARM_FLAGS], dl
	mov	word ptr es:[bp+PARM_NEXT], 0
	mov	bx, es
	push	es
	les	di, dword ptr ds:[PARAM_LINK]
	mov	word ptr es:[di], ax
	mov	word ptr ds:[PARAM_LINK_SEG], bx
	mov	word ptr ds:[PARAM_LINK], bp
	add	word ptr ds:[PARAM_LINK], 0
	pop	es
	ret
; SET_FIRST_PARAM_TEXT: the text (handle AX, CX characters) of the parameter DX in place of the one
; it has: an IRP or IRPC's only parameter.
SET_FIRST_PARAM_TEXT:	push	ax
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	FREE_PARAM_TEXT
	pop	word ptr es:[bp+PARM_TEXT]
	mov	word ptr es:[bp+PARM_TEXT_LENGTH], cx
	ret
; NEW_LOCAL_NAMES: a new name for each LOCAL name in the parameter list DX: 6 characters, "??" (or
; the LOCALS prefix, when that is on and the name begins with it) and LOCAL_NAME_COUNTER in hex,
; which goes up by one.
NEW_LOCAL_NAMES:	mov	ax, dx
@@1:	and	ax, ax
	je	@@4
	call	far ptr HANDLE_ADDRESS
	test	byte ptr es:[bp+PARM_FLAGS], PARMF_LOCAL
	je	@@3
	call	FREE_PARAM_TEXT
	mov	ax, '??'
	push	es
	push	bp
	testflag	word ptr ds:[MODE_FLAGS], MODEF_LOCALS
	je	@@2
	cmp	word ptr es:[bp+PARM_NAME_LENGTH], 1
	jbe	@@2
	les	di, dword ptr es:[bp+PARM_NAME]
	mov	cx, word ptr ds:[LOCAL_PREFIX]
	cmp	cx, word ptr es:[di]
	jne	@@2
	mov	ax, cx
@@2:	push	ax
	mov	ax, 6
	call	far ptr ALLOC_HANDLE
	mov	bx, ax
	pop	ax
	stosw
	mov	ax, word ptr ds:[LOCAL_NAME_COUNTER]
	call	far ptr FAR_PUT_HEX_WORD
	inc	word ptr ds:[LOCAL_NAME_COUNTER]
	pop	bp
	pop	es
	mov	word ptr es:[bp+PARM_TEXT], bx
	mov	word ptr es:[bp+PARM_TEXT_LENGTH], 6
@@3:	mov	ax, word ptr es:[bp+PARM_NEXT]
	jmp	@@1
@@4:	ret
; FIND_PARAM: the parameter in the list DX with the name DS:SI (CX characters): its text at ES:DI,
; CX characters; carry when there is none. The case of letters counts only with /ml.
FIND_PARAM:	xchg	cx, dx
@@1:	jcxz	@@8
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	cmp	dl, byte ptr es:[bp+PARM_NAME_LENGTH]
	je	@@3
@@2:	mov	cx, word ptr es:[bp+PARM_NEXT]
	jmp	@@1
@@3:	push	cx
	push	si
	push	es
	push	bp
	mov	cx, dx
	les	di, dword ptr es:[bp+PARM_NAME]
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	je	@@4
	repe cmpsb
	jmp	short @@6
@@4:	mov	bx, CHAR_CLASSES
@@5:	lodsb
	mov	ah, al
	xlat
	and	al, 20h
	sub	ah, al
	mov	al, byte ptr es:[di]
	inc	di
	cmp	ah, al
	loope	@@5
@@6:	pop	bp
	pop	es
	pop	si
	pop	cx
	jne	@@2
	mov	cx, word ptr es:[bp+PARM_TEXT_LENGTH]
	jcxz	@@7
	mov	ax, word ptr es:[bp+PARM_TEXT]
	call	far ptr SMALL_HANDLE_ADDRESS
@@7:	clc
	ret
@@8:	stc
	ret
; ALLOC_PARAM: AX = a new parameter block, a paragraph from the pool, which is made anew with up to
; 200h paragraphs when it is empty.
ALLOC_PARAM:	cmp	word ptr ds:[PARAM_POOL_LEFT], 1
	jae	@@1
	mov	ax, 1
	mov	cx, 200h
	call	far ptr ALLOC_BLOCK
	mov	word ptr ds:[PARAM_POOL_LEFT], cx
	mov	word ptr ds:[PARAM_POOL_SEG], ax
@@1:	mov	ax, word ptr ds:[PARAM_POOL_SEG]
	add	word ptr ds:[PARAM_POOL_SEG], 1
	sub	word ptr ds:[PARAM_POOL_LEFT], 1
	ret
; FREE_PARAM_TEXT: the text of the parameter ES:BP freed; it then has none.
FREE_PARAM_TEXT:	mov	dx, word ptr es:[bp+PARM_TEXT_LENGTH]
	and	dx, dx
	je	@@1
	mov	ax, word ptr es:[bp+PARM_TEXT]
	mov	word ptr es:[bp+PARM_TEXT_LENGTH], 0
	call	far ptr FREE_HANDLE
@@1:	ret
SEG2	ends
	end
