; SOURCE.ASM: the lines of the source. PUSH_SOURCE begins a file or an include file, QUEUE_TEXT_LINE
; and START_QUEUED_TEXT the text of a macro; READ_LINE gives the next line of whichever is being
; read. Files share their buffers, and the one used longest ago is closed when too many are open and
; opened again at its place later (CLOSE_LRU_FILE, SOURCE_REOPEN). FIND_INCLUDE looks through the
; directories of /i.
	.286
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
CODE0	segment byte public 'CODE'
CODE0	ends
DATA	segment byte public 'DATA'
DATA	ends
BSS	segment byte public 'BSS'
BSS	ends
DGROUP	group	DATA,BSS
; what this module gives the others
	public	INCLUDE_PATHS_INIT, ADD_INCLUDE_PATH, FIND_INCLUDE, SOURCE_INIT, BEGIN_SOURCE_FILE
	public	PUSH_SOURCE, QUEUE_TEXT_LINE, START_QUEUED_TEXT, END_MACRO_SOURCE, RECLAIM_SOURCE_BLOCK
	public	RECLAIM_SOURCE_POOL, CLOSE_ALL_SOURCES, FAR_READ_CURRENT_LINE, FAR_READ_SOURCE_LINE
	public	FAR_SOURCE_DEPTH, SET_SOURCE_INDEX, SOURCE_FILE_LINE, SOURCE_CONTEXT_NAME, SOURCE_GOTO_LINE
	public	FAR_SET_SOURCE, FOR_EACH_SOURCE_FILE, COMPARE_SOURCE_POSITIONS
; routines of the other modules
	extrn	DOS_CLOSE:near, DOS_OPEN:near, DOS_READ:near, DOS_SEEK:near, ERROR_REPORT_FAR:near
	extrn	FILE_GET_TIME:near, FIND_FIRST:near, GET_SPARE_HANDLES:near, HEAP_FREE_PARAS:near
	extrn	LARGEST_FREE_BLOCK:near
	extrn	ALLOC_BLOCK:far, ALLOC_HANDLE:far, FAR_CHECK_OPEN_BLOCKS:far, FAR_NOTE_DEPENDENCY:far
	extrn	FREE_BLOCK:far, HANDLE_ADDRESS:far
; the variables and tables of DATA.ASM this module uses
	extrn	BUFFERED_SOURCE_HEAD:abs, BUFFERED_SOURCE_TAIL:abs, COMMAND_LINE_TEXT:abs, COND_DEPTH:abs
	extrn	COND_TRUE_LEVEL:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs, INCLUDE_FILE_PATH:abs
	extrn	INCLUDE_FIND_DATA:abs, INCLUDE_NAME_PART:abs, INCLUDE_PATH_HEAD:abs, INCLUDE_PATH_TAIL:abs
	extrn	LINE_SOURCE:abs, MODE_FLAGS:abs, NEXT_SOURCE:abs, OPEN_FILES_LEFT:abs, OPEN_FILE_HEAD:abs
	extrn	OPEN_FILE_TAIL:abs, PASS_FLAGS:abs, READ_SOURCE_SEGMENT:abs, SOURCE_FILE_CALLBACK:abs
	extrn	SOURCE_LINE_NUMBER:abs, SOURCE_LIST_HEAD:abs, SOURCE_LIST_TAIL:abs, SOURCE_PARAS_LEFT:abs
	extrn	SOURCE_POOL_LEFT:abs, SOURCE_POOL_SEG:abs, SOURCE_READ_SIZE:abs, SOURCE_STATE:abs
	extrn	TEXT_QUEUE_PTR:abs, TEXT_QUEUE_SEG:abs
C0F9B	segment byte public 'CODE'
	assume	cs:C0F9B
; INCLUDE_PATHS_INIT: no include paths yet (INCLUDE_PATH_HEAD, INCLUDE_PATH_TAIL).
INCLUDE_PATHS_INIT:	xor	ax, ax
	mov	word ptr ds:[INCLUDE_PATH_HEAD], ax
	mov	word ptr ds:[INCLUDE_PATH_TAIL], ax
	retf
; ADD_INCLUDE_PATH: /i: add the directory at BX to the include path list.
ADD_INCLUDE_PATH:	mov	ax, 1
	mov	cx, ax
	nosmart
	call	far ptr ALLOC_BLOCK
	smart
	mov	es, ax
	mov	si, bx
	xor	cx, cx
@@1:	inc	cx
	inc	bx
	cmp	byte ptr [bx-1], 0
	jne	@@1
	mov	word ptr es:[INCP_LENGTH], cx
	mov	ax, cx
	mov	dx, es
	nosmart
	call	far ptr ALLOC_HANDLE
	smart
	rep movsb
	mov	es, dx
	mov	word ptr es:[INCP_NAME], ax
	mov	cx, word ptr ds:[INCLUDE_PATH_TAIL]
	mov	word ptr es:[INCP_PREV], cx
	mov	word ptr es:[INCP_NEXT], 0
	mov	dx, es
	mov	word ptr ds:[INCLUDE_PATH_TAIL], dx
	jcxz	@@2
	push	ds
	mov	ds, cx
	mov	word ptr ds:[INCP_NEXT], dx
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
@@2:	call	@@11
	jmp	short @@5
@@3:	call	@@11
@@4:	push	cx
	mov	dx, INCLUDE_FILE_PATH
	mov	di, INCLUDE_FIND_DATA
	xor	cx, cx
	nosmart
	nosmart
	call	far ptr FIND_FIRST
	smart
	smart
	pop	cx
	jae	@@9
@@5:	jcxz	@@10
	mov	es, cx
	mov	ax, word ptr es:[INCP_NAME]
	push	es
	nosmart
	call	far ptr HANDLE_ADDRESS
	smart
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
	pop	es
	mov	cx, word ptr es:[INCP_NEXT]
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
@@11:	mov	di, INCLUDE_NAME_PART
@@12:	mov	al, byte ptr [bx]
	mov	byte ptr [di], al
	inc	bx
	inc	di
	and	al, al
	jne	@@12
	ret
; SOURCE_INIT: the source reader set up for an assembly (from ASSEMBLE_INIT, before the first
; pass): no source current, no source records, buffered or open files; OPEN_FILES_LEFT the spare
; DOS handles less 2; SOURCE_PARAS_LEFT a quarter of HEAP_USED (at most 1200h paragraphs);
; SOURCE_READ_SIZE the bytes read into a buffer at a time (from that, at most 0FF1h paragraphs,
; less the 6-byte header).
SOURCE_INIT:	xor	ax, ax
	mov	word ptr ds:[SOURCE_STATE], ax
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax
	mov	word ptr ds:[SOURCE_LIST_HEAD], ax
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax
	mov	word ptr ds:[SOURCE_POOL_LEFT], ax
	xor	ax, ax
	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], ax
	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], ax
	xor	ax, ax
	mov	word ptr ds:[OPEN_FILE_HEAD], ax
	mov	word ptr ds:[OPEN_FILE_TAIL], ax
	push	cs
	call	GET_SPARE_HANDLES
	sub	ax, 2
	mov	word ptr ds:[OPEN_FILES_LEFT], ax
	push	cs
	call	HEAP_FREE_PARAS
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
	retf
; BEGIN_SOURCE_FILE: begin reading the source file named at BX, the main file or an INCLUDE
; (DIR_INCLUDE), at once: it becomes the current source (READ_SOURCE_SEGMENT), the source being
; read so far its parent, whose place is kept to return to (PARENT_SOURCE_PLACE); positioned at
; line 0. In a later pass the record the earlier pass made at this place (FIND_EARLIER_SOURCE:
; same parent and parent line) is used again; else a new record (kind 0) is made and the file's
; time given to FAR_NOTE_DEPENDENCY (fatal code 5 when the time cannot be read), whose result is
; kept at SRC_FILE_INDEX (XREF_SOURCE_RECORD later puts the file's number there). AX = its record.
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
	push	cs
	call	near ptr ALLOC_HANDLE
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
	mov	bx, word ptr es:[SRC_HANDLE]
	push	cs
	call	FILE_GET_TIME
	jb	@@3
	mov	bx, cx
	mov	ax, word ptr es:[SRC_NAME]
	mov	cl, byte ptr es:[SRC_NAME_LENGTH]
	dec	cl
	push	es
	call	far ptr FAR_NOTE_DEPENDENCY
	pop	es
	mov	word ptr es:[SRC_FILE_INDEX], ax
@@2:	call	PARENT_SOURCE_PLACE
	mov	ax, es
	retf
@@3:	mov	byte ptr ds:[FATAL_ERROR_CODE], 5
	stc
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
; PUSH_SOURCE: a text source (kind 1: a macro expansion or generated lines) named at ES:DI (CX
; bytes), made the next source (NEXT_SOURCE) to receive the lines QUEUE_TEXT_LINE queues and to
; become current at START_QUEUED_TEXT, the current one kept to return to; COND_DEPTH and
; COND_TRUE_LEVEL are saved in it (SRC_FILE_INDEX, SRC_FILE_INDEX_HIGH) for END_MACRO_SOURCE. In a
; later pass the earlier pass's record is used again, its old text freed.
PUSH_SOURCE:	mov	bx, es
	mov	si, cx
	call	FIND_EARLIER_SOURCE
	jb	@@1
	mov	word ptr ds:[NEXT_SOURCE], cx
	mov	word ptr ds:[SOURCE_LIST_TAIL], cx
	call	FREE_SOURCE_BLOCKS
	mov	byte ptr es:[SRC_KIND], SRCF_TEXT_IN_MEMORY
	mov	word ptr es:[SRC_LINE], 0
	jmp	short @@2
@@1:	mov	ax, si
	mov	cx, ax
	mov	si, di
	inc	ax
	mov	dx, ax
	push	cs
	call	near ptr ALLOC_HANDLE
	push	ds
	mov	ds, bx
	rep movsb
	pop	ds
	mov	byte ptr es:[di], 0
	mov	di, ax
	mov	bp, 2
	call	ALLOC_SOURCE_RECORD
	mov	bl, 1
	call	INIT_SOURCE_RECORD
	mov	word ptr ds:[NEXT_SOURCE], dx
@@2:	call	TEXT_QUEUE_RESET
	call	PARENT_SOURCE_PLACE
	mov	al, byte ptr ds:[COND_DEPTH]
	mov	byte ptr es:[SRC_FILE_INDEX], al
	mov	al, byte ptr ds:[COND_TRUE_LEVEL]
	mov	byte ptr es:[SRC_FILE_INDEX_HIGH], al
	retf
; QUEUE_TEXT_LINE: append the line at BX (ended by a carriage return, kept, with a line feed added
; after it) to the text of the source PUSH_SOURCE made (NEXT_SOURCE), in its chain of text blocks
; (a new block from TEXT_QUEUE_BLOCK, about 800h bytes or less, when the current one is full); the
; lines are assembled after START_QUEUED_TEXT.
QUEUE_TEXT_LINE:	mov	cx, 0FFFFh
	mov	di, bx
	mov	al, CR
	push	ds
	pop	es
	repne scasb
	neg	cx
	mov	si, bx
@@1:	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]
	and	ax, ax
	je	@@2
	mov	es, ax
	mov	di, word ptr es:[TBLK_END]
	mov	ax, word ptr es:[TBLK_SIZE]
	sub	ax, di
	cmp	ax, cx
	jae	@@3
	sub	cx, ax
	add	word ptr es:[TBLK_END], ax
	push	cx
	mov	cx, ax
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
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
@@3:	add	word ptr es:[TBLK_END], cx
	dec	cx
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	mov	al, LF
	stosb
	retf
; START_QUEUED_TEXT: begin assembling the queued lines.
START_QUEUED_TEXT:	mov	ax, word ptr ds:[NEXT_SOURCE]
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax
	mov	es, ax
	push	es
	call	TEXT_QUEUE_TRIM
	pop	es
	call	SOURCE_RESET_BUFFER
	retf
; END_MACRO_SOURCE: EXITM: the current text source (a macro expansion) ended: the conditional
; state saved by PUSH_SOURCE restored (COND_DEPTH, COND_TRUE_LEVEL), its blocks freed and its
; parent made current; in a file, error E_ONLY_IN_MACRO "Can't use this outside macro".
END_MACRO_SOURCE:	mov	es, word ptr ds:[READ_SOURCE_SEGMENT]
	test	byte ptr es:[SRC_KIND], SRCF_TEXT_IN_MEMORY
	je	@@1
	mov	al, byte ptr es:[SRC_FILE_INDEX]
	mov	byte ptr ds:[COND_DEPTH], al
	mov	al, byte ptr es:[SRC_FILE_INDEX_HIGH]
	mov	byte ptr ds:[COND_TRUE_LEVEL], al
	call	FREE_SOURCE_BLOCKS
	mov	cx, word ptr es:[SRC_PARENT]
	mov	word ptr ds:[READ_SOURCE_SEGMENT], cx
	retf
@@1:	mov	cx, E_ONLY_IN_MACRO
	jmp	ERROR_REPORT_FAR
; RECLAIM_SOURCE_BLOCK: RECLAIM_MEMORY's step: the oldest buffered source's buffer given back (not
; the one being read unless its block is over 20h); carry when there is none.
RECLAIM_SOURCE_BLOCK:	mov	cx, word ptr ds:[BUFFERED_SOURCE_HEAD]
	jcxz	@@3
	mov	es, cx
	cmp	cx, word ptr ds:[READ_SOURCE_SEGMENT]
	je	@@2
@@1:	call	RELEASE_SOURCE_BUFFER
	clc
	retf
@@2:	push	es
	mov	es, word ptr es:[SRC_BLOCKS]
	cmp	word ptr es:[TBLK_SIZE], 20h
	pop	es
	ja	@@1
@@3:	stc
	retf
; RECLAIM_SOURCE_POOL: RECLAIM_MEMORY's step: the unused rest of the source record pool
; (SOURCE_POOL_SEG, SOURCE_POOL_LEFT paragraphs) freed; carry when none is left.
RECLAIM_SOURCE_POOL:	mov	dx, word ptr ds:[SOURCE_POOL_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[SOURCE_POOL_LEFT], 0
	mov	ax, word ptr ds:[SOURCE_POOL_SEG]
	push	cs
	call	near ptr FREE_BLOCK
	clc
	retf
@@1:	stc
	retf
; CLOSE_ALL_SOURCES: every open source file closed (CLOSE_LRU_FILE until none is left), then every
; source record's text blocks freed (FREE_SOURCE_BLOCKS over SOURCE_LIST_HEAD).
CLOSE_ALL_SOURCES:	cmp	word ptr ds:[OPEN_FILE_HEAD], 0
	je	@@1
	call	CLOSE_LRU_FILE
	jmp	CLOSE_ALL_SOURCES
@@1:	mov	cx, word ptr ds:[SOURCE_LIST_HEAD]
@@2:	jcxz	@@3
	mov	es, cx
	call	FREE_SOURCE_BLOCKS
	mov	cx, word ptr es:[SRC_NEXT]
	jmp	@@2
@@3:	retf
; FAR_READ_CURRENT_LINE: the current source's next line read (READ_LINE, again while it asks).
FAR_READ_CURRENT_LINE:	mov	es, word ptr ds:[READ_SOURCE_SEGMENT]
	mov	ax, word ptr es:[SRC_LINE]
	call	READ_LINE
	jb	FAR_READ_CURRENT_LINE
	retf
; FAR_READ_SOURCE_LINE: the current source's place noted (LINE_SOURCE, SOURCE_LINE_NUMBER) and its
; next line read.
FAR_READ_SOURCE_LINE:	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]
	mov	es, ax
	mov	word ptr ds:[LINE_SOURCE], ax
	mov	ax, word ptr es:[SRC_LINE]
	mov	word ptr ds:[SOURCE_LINE_NUMBER], ax
	call	READ_LINE
	jb	FAR_READ_SOURCE_LINE
	retf
; FAR_SOURCE_DEPTH: a far entry for SOURCE_DEPTH on the current source.
FAR_SOURCE_DEPTH:	mov	es, word ptr ds:[READ_SOURCE_SEGMENT]
	call	SOURCE_DEPTH
	retf
; SET_SOURCE_INDEX: the source ES's file number (SRC_FILE_INDEX) := AX; far.
SET_SOURCE_INDEX:	mov	word ptr es:[SRC_FILE_INDEX], ax
	retf
; SOURCE_FILE_LINE: the file place of the line AX of the source context DX (through the macro
; expansions it is inside, each giving its parent's line where it began): DX = ES = the file's
; source record and AX its line there, CX = its file number (SRC_FILE_INDEX); DX and CX 0 for none
; (the command line).
SOURCE_FILE_LINE:	mov	es, dx
	mov	cx, dx
	jcxz	@@1
	test	byte ptr es:[SRC_KIND], SRCF_TEXT_IN_MEMORY
	jne	@@2
	mov	cx, word ptr es:[SRC_FILE_INDEX]
@@1:	retf
@@2:	mov	ax, word ptr es:[SRC_START_LINE]
	dec	ax
	mov	dx, word ptr es:[SRC_PARENT]
	jmp	SOURCE_FILE_LINE
; SOURCE_CONTEXT_NAME: the name of the source context DX (a file's or macro's): ES:DI its text, CX
; its length (with its 0), DL 1 for a text source (a macro) and 0 for a file; "Command line" (DL
; 0) for none.
SOURCE_CONTEXT_NAME:	mov	cx, dx
	jcxz	@@1
	mov	es, cx
	mov	ax, word ptr es:[SRC_NAME]
	mov	cl, byte ptr es:[SRC_NAME_LENGTH]
	xor	ch, ch
	mov	dl, byte ptr es:[SRC_KIND]
	and	dl, SRCF_TEXT_IN_MEMORY
	jmp	near ptr HANDLE_ADDRESS
@@1:	push	ss
	pop	es
	mov	di, COMMAND_LINE_TEXT
	xor	dl, dl
	retf
; SOURCE_GOTO_LINE: the source DX positioned at its line AX (SOURCE_SEEK_LINE, then FIND_LINE_END
; over the lines left), so that the next read gives that line again (for /z); DI:SI its file
; position.
SOURCE_GOTO_LINE:	mov	es, dx
	cmp	ax, word ptr es:[SRC_LINE]
	jb	@@4
	sub	ax, word ptr es:[SRC_LINE]
	push	ax
	mov	ax, word ptr es:[SRC_LINE]
	mov	dx, word ptr es:[SRC_FILE_POS]
	mov	cx, word ptr es:[SRC_FILE_POS+2]
	add	dx, word ptr es:[SRC_BUFFER_POS]
	adc	cx, 0
@@1:	call	SOURCE_SEEK_LINE
	pop	cx
	mov	ax, es
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax
	mov	si, word ptr es:[SRC_BUFFER_POS]
	mov	ds, word ptr es:[SRC_BUFFER]
	add	si, 6
	mov	dx, cx
	jcxz	@@3
	push	dx
@@2:	push	cx
	call	FIND_LINE_END
	pop	cx
	loop	@@2
	pop	dx
@@3:	sub	si, 6
	push	ss
	pop	ds
	mov	es, word ptr ds:[READ_SOURCE_SEGMENT]
	add	word ptr es:[SRC_LINE], dx
	mov	word ptr es:[SRC_BUFFER_POS], si
	xor	di, di
	add	si, word ptr es:[SRC_FILE_POS]
	adc	di, word ptr es:[SRC_FILE_POS+2]
	retf
@@4:	push	ax
	xor	ax, ax
	mov	cx, ax
	mov	dx, ax
	jmp	@@1
; FAR_SET_SOURCE: the source DX made current (READ_SOURCE_SEGMENT, SOURCE_LIST_TAIL) at line AX
; and place DI:CX (a file position, or a text source's segment and offset; SOURCE_SEEK_LINE).
FAR_SET_SOURCE:	mov	es, dx
	mov	dx, cx
	mov	cx, di
	call	SOURCE_SEEK_LINE
	mov	ax, es
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax
	retf
; FOR_EACH_SOURCE_FILE: the far routine at AX:SI called for every source file.
FOR_EACH_SOURCE_FILE:	mov	word ptr ds:[SOURCE_FILE_CALLBACK], si
	mov	word ptr ds:[SOURCE_FILE_CALLBACK+2], ax
	mov	cx, word ptr ds:[SOURCE_LIST_HEAD]
@@1:	jcxz	@@3
	mov	es, cx
	test	byte ptr es:[SRC_KIND], SRCF_TEXT_IN_MEMORY
	jne	@@2
	push	es
	call	dword ptr ds:[SOURCE_FILE_CALLBACK]
	pop	es
@@2:	mov	cx, word ptr es:[SRC_NEXT]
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
	push	si
	push	dx
	push	bx
	push	ax
	mov	si, dx
	mov	dx, ax
	mov	es, si
	call	SOURCE_DEPTH
	push	ax
	mov	es, di
	call	SOURCE_DEPTH
	pop	bx
	push	ax
	push	bx
@@3:	cmp	ax, bx
	je	@@5
	ja	@@4
	mov	es, si
	mov	si, word ptr es:[SRC_PARENT]
	mov	dx, word ptr es:[SRC_PARENT_LINE]
	dec	dx
	dec	bx
	jmp	@@3
@@4:	mov	es, di
	mov	di, word ptr es:[SRC_PARENT]
	mov	cx, word ptr es:[SRC_PARENT_LINE]
	dec	cx
	dec	ax
	jmp	@@3
@@5:	cmp	si, di
	je	@@6
	mov	es, si
	mov	si, word ptr es:[SRC_PARENT]
	mov	dx, word ptr es:[SRC_PARENT_LINE]
	dec	dx
	mov	es, di
	mov	di, word ptr es:[SRC_PARENT]
	mov	cx, word ptr es:[SRC_PARENT_LINE]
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
	pop	es
	retf
; READ_LINE: the next line of the source context ES into DI (CX at most), its line feed made a
; carriage return, reading the next block of the file when needed. In MASM51 mode (MODEF_NOMASM51
; clear) a line ending in "\" is joined to the next; a longer line gives "Line too long -
; truncating" (E_LINE_TOO_LONG). At the end of a nested source (an included file, a macro) carry is
; set and its parent resumed at its place; at the end of the outermost one, "Unexpected end of file
; encountered" (E_UNEXPECTED_END_OF_FILE).
READ_LINE:	mov	ax, word ptr es:[SRC_BUFFER]
	and	ax, ax
	je	@@5
	mov	si, word ptr es:[SRC_BUFFER_POS]
	mov	ds, ax
	push	ss
	pop	es
	mov	dx, di
	add	si, 6
@@1:	mov	bx, word ptr ds:[TBLK_END]
	sub	bx, si
	cmp	bx, cx
	jb	@@8
	mov	ah, LF
@@2:	lodsb
	stosb
	cmp	al, ah
	loopne	@@2
	jne	@@11
@@3:	mov	byte ptr es:[di-1], CR
	cmp	word ptr es:[di-3], 0D5Ch
	je	@@7
	cmp	byte ptr es:[di-2], '\'
	je	@@6
@@4:	sub	si, 6
	mov	ax, ds
	push	ss
	pop	ds
	mov	es, word ptr ds:[READ_SOURCE_SEGMENT]
	mov	word ptr es:[SRC_BUFFER], ax
	mov	word ptr es:[SRC_BUFFER_POS], si
	inc	word ptr es:[SRC_LINE]
	clc
	ret
@@5:	push	cx
	push	di
	call	SOURCE_NEXT_BLOCK
	pop	di
	pop	cx
	jae	READ_LINE
	jmp	short @@14
@@6:	inc	di
	dec	cx
@@7:	test	word ptr ss:[MODE_FLAGS], MODEF_NOMASM51
	jne	@@4
	sub	di, 3
	cmp	di, dx
	jb	@@4
	jmp	short @@12
@@8:	and	bx, bx
	je	@@10
	xchg	cx, bx
	mov	ah, LF
@@9:	lodsb
	stosb
	dec	bx
	cmp	al, ah
	loopne	@@9
	mov	cx, bx
	je	@@3
@@10:	push	cx
	push	dx
	call	NEXT_TEXT_BLOCK
	pop	dx
	pop	cx
	jb	@@13
	jcxz	@@11
	jmp	@@1
@@11:	push	cx
	push	dx
	call	@@19
	pop	dx
	pop	cx
	jb	@@13
	jmp	@@3
@@12:	call	@@4
	add	cx, 3
	mov	ax, word ptr es:[SRC_LINE]
	jmp	READ_LINE
@@13:	push	ss
	pop	ds
@@14:	push	cx
	push	di
	mov	es, word ptr ds:[READ_SOURCE_SEGMENT]
	test	byte ptr es:[SRC_KIND], SRCF_TEXT_IN_MEMORY
	je	@@15
	call	FREE_SOURCE_BLOCKS
	jmp	short @@17
@@15:	call	UNLINK_SOURCE_BLOCK
	mov	cx, word ptr ds:[BUFFERED_SOURCE_HEAD]
	mov	dx, es
	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], dx
	mov	word ptr es:[SRC_BUFFERED_PREV], cx
	mov	word ptr es:[SRC_BUFFERED_NEXT], 0
	jcxz	@@16
	push	ds
	mov	ds, cx
	mov	word ptr ds:[SRC_BUFFERED_NEXT], dx
	pop	ds
	jmp	short @@17
@@16:	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx
@@17:	mov	bx, word ptr es:[SRC_PARENT]
	or	bx, bx
	je	@@18
	mov	ax, word ptr es:[SRC_PARENT_LINE]
	mov	dx, word ptr es:[SRC_PARENT_PLACE]
	mov	cx, word ptr es:[SRC_PARENT_PLACE+2]
	mov	word ptr ds:[READ_SOURCE_SEGMENT], bx
	mov	es, bx
	call	SOURCE_SEEK_LINE
	pop	di
	pop	cx
	stc
	ret
@@18:	call	far ptr FAR_CHECK_OPEN_BLOCKS
	mov	cx, E_UNEXPECTED_END_OF_FILE+ERRF_FATAL
	jmp	ERROR_REPORT_FAR
@@19:	mov	al, LF
	dec	di
	stosb
	mov	cx, E_LINE_TOO_LONG
	push	ds
	push	si
	push	es
	push	di
	push	ss
	pop	ds
	push	cs
	call	ERROR_REPORT_FAR
	pop	di
	pop	es
	pop	si
	pop	ds
; FIND_LINE_END, NEXT_TEXT_BLOCK: the end of the line at DS:SI in a text block (its line feed);
; or the next block of a chained text.
FIND_LINE_END:	mov	cx, word ptr ds:[TBLK_END]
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
NEXT_TEXT_BLOCK:	mov	cx, word ptr ds:[TBLK_NEXT]
	jcxz	@@1
	mov	ds, cx
	mov	si, 6
	clc
	ret
@@1:	sub	si, 6
	push	ss
	pop	ds
	push	es
	push	di
	mov	es, word ptr ss:[READ_SOURCE_SEGMENT]
	mov	word ptr es:[SRC_BUFFER_POS], si
	call	SOURCE_NEXT_BLOCK
	jb	@@2
	mov	ds, word ptr es:[SRC_BLOCKS]
	mov	si, 6
	clc
@@2:	pop	di
	pop	es
	ret
; SOURCE_DEPTH: AX = how deep the source context ES is nested (its parents through SRC_PARENT).
SOURCE_DEPTH:	xor	ax, ax
@@1:	mov	bx, word ptr es:[SRC_PARENT]
	and	bx, bx
	je	@@2
	mov	es, bx
	inc	ax
	jmp	@@1
@@2:	ret
; TEXT_QUEUE_RESET, TEXT_QUEUE_CLOSE, TEXT_QUEUE_TRIM, TEXT_QUEUE_BLOCK: building the chain of
; text blocks of the source ES (generated lines for QUEUE_TEXT_LINE, or a block read from a file
; by SOURCE_REOPEN), the block being filled at TEXT_QUEUE_SEG: RESET aims the chain at the source
; ES's SRC_BLOCKS (nothing freed); CLOSE links the current block into the chain; TRIM frees the
; current block's unused end, links it and ends the chain; BLOCK allocates a new block for AX bytes
; after its 6-byte header, less when the largest free block is smaller (at least 2 paragraphs)
; (TBLK_SIZE its size, TBLK_END the offset filled to).
TEXT_QUEUE_RESET:	mov	word ptr ds:[TEXT_QUEUE_SEG], 0
	mov	word ptr ds:[TEXT_QUEUE_PTR], SRC_BLOCKS
	mov	word ptr ds:[TEXT_QUEUE_PTR+2], es
	ret
TEXT_QUEUE_CLOSE:	les	di, dword ptr ds:[TEXT_QUEUE_PTR]
	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]
	stosw
	mov	word ptr ds:[TEXT_QUEUE_PTR+2], ax
	mov	word ptr ds:[TEXT_QUEUE_PTR], 0
	mov	word ptr ds:[TEXT_QUEUE_SEG], 0
	ret
TEXT_QUEUE_TRIM:	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]
	and	ax, ax
	je	@@2
	mov	es, ax
	mov	ax, word ptr es:[TBLK_END]
	add	ax, 0Fh
	mov	cl, 4
	shr	ax, cl
	mov	dx, word ptr es:[TBLK_SIZE]
	shr	dx, cl
	sub	dx, ax
	je	@@1
	add	ax, word ptr ds:[TEXT_QUEUE_SEG]
	push	cs
	call	near ptr FREE_BLOCK
	shl	dx, cl
	sub	word ptr es:[TBLK_SIZE], dx
@@1:	call	TEXT_QUEUE_CLOSE
@@2:	les	di, dword ptr ds:[TEXT_QUEUE_PTR]
	xor	ax, ax
	stosw
	ret
TEXT_QUEUE_BLOCK:	add	ax, 15h
	mov	cl, 4
	shr	ax, cl
	push	ax
	push	cs
	call	LARGEST_FREE_BLOCK
	pop	cx
	cmp	ax, cx
	jb	@@1
	mov	ax, cx
@@1:	cmp	ax, 2
	jae	@@2
	mov	ax, 2
@@2:	mov	cx, ax
	push	cs
	call	near ptr ALLOC_BLOCK
	mov	word ptr ds:[TEXT_QUEUE_SEG], ax
	mov	es, ax
	mov	ax, cx
	mov	cl, 4
	shl	ax, cl
	mov	word ptr es:[TBLK_SIZE], ax
	mov	word ptr es:[TBLK_END], 6
	ret
; FREE_SOURCE_BLOCKS, SOURCE_RESET_BUFFER: the source ES's chain of text blocks freed (SRC_BLOCKS
; and SRC_BUFFER cleared); or its reading set back to the start of its first text block
; (SRC_BUFFER := SRC_BLOCKS, offset 0).
FREE_SOURCE_BLOCKS:	xor	ax, ax
	mov	word ptr es:[SRC_BUFFER], ax
	xchg	word ptr es:[SRC_BLOCKS], ax
	push	es
@@1:	and	ax, ax
	je	@@2
	mov	es, ax
	push	word ptr es:[TBLK_NEXT]
	mov	dx, word ptr es:[TBLK_SIZE]
	mov	cl, 4
	shr	dx, cl
	push	cs
	call	near ptr FREE_BLOCK
	pop	ax
	jmp	@@1
@@2:	pop	es
	ret
SOURCE_RESET_BUFFER:	mov	ax, word ptr es:[SRC_BLOCKS]
	mov	word ptr es:[SRC_BUFFER], ax
	mov	word ptr es:[SRC_BUFFER_POS], 0
	ret
; OPEN_SOURCE_FILE: (re)open the source context ES's file, closing another when too many are
; open: "Can't locate file".
OPEN_SOURCE_FILE:	test	byte ptr es:[SRC_KIND], SRCF_OPEN
	jne	@@2
	cmp	word ptr ds:[OPEN_FILES_LEFT], 0
	jne	@@1
	push	es
	call	CLOSE_LRU_FILE
	pop	es
@@1:	push	es
	mov	ax, word ptr es:[SRC_NAME]
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	ds
	push	es
	pop	ds
	mov	dx, di
	mov	al, 0
	push	cs
	call	DOS_OPEN
	pop	ds
	pop	es
	jb	@@6
	mov	word ptr es:[SRC_HANDLE], bx
	or	byte ptr es:[SRC_KIND], SRCF_OPEN
	dec	word ptr ds:[OPEN_FILES_LEFT]
	jmp	short @@3
@@2:	call	UNLINK_OPEN_FILE
@@3:	mov	cx, word ptr ds:[OPEN_FILE_TAIL]
	mov	dx, es
	mov	word ptr ds:[OPEN_FILE_TAIL], dx
	mov	word ptr es:[SRC_OPEN_NEXT], cx
	mov	word ptr es:[SRC_OPEN_PREV], 0
	jcxz	@@4
	push	ds
	mov	ds, cx
	mov	word ptr ds:[SRC_OPEN_PREV], dx
	pop	ds
	jmp	short @@5
@@4:	mov	word ptr ds:[OPEN_FILE_HEAD], dx
@@5:	ret
@@6:	mov	di, es
	mov	cx, E_CANT_LOCATE_FILE+ERRF_FATAL+ERRF_SOURCE
	jmp	ERROR_REPORT_FAR
; RELEASE_SOURCE_BUFFER: the source ES's buffer given up: its file position moved to the read
; point (SRC_FILE_POS += SRC_BUFFER_POS) so that it can be read again from there, the end-of-file
; bit (40h) cleared, its blocks freed and their paragraphs returned to SOURCE_PARAS_LEFT, and the
; source taken out of the list of buffered sources (into UNLINK_SOURCE_BLOCK).
RELEASE_SOURCE_BUFFER:	mov	ax, word ptr es:[SRC_BUFFER_POS]
	add	word ptr es:[SRC_FILE_POS], ax
	adc	word ptr es:[SRC_FILE_POS+2], 0
	mov	word ptr es:[SRC_BUFFER_POS], 0
	and	byte ptr es:[SRC_KIND], not SRCF_END_READ
	push	es
	mov	es, word ptr es:[SRC_BLOCKS]
	mov	dx, word ptr es:[TBLK_SIZE]
	pop	es
	mov	cl, 4
	shr	dx, cl
	add	word ptr ds:[SOURCE_PARAS_LEFT], dx
	call	FREE_SOURCE_BLOCKS
; UNLINK_SOURCE_BLOCK, UNLINK_OPEN_FILE: the source ES taken out of the list of buffered sources
; (SRC_BUFFERED_NEXT), or of open files (SRC_OPEN_NEXT).
UNLINK_SOURCE_BLOCK:	mov	dx, word ptr es:[SRC_BUFFERED_NEXT]
	mov	cx, word ptr es:[SRC_BUFFERED_PREV]
	jcxz	@@1
	push	ds
	mov	ds, cx
	mov	word ptr ds:[SRC_BUFFERED_NEXT], dx
	pop	ds
	jmp	short @@2
@@1:	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx
@@2:	and	dx, dx
	je	@@3
	push	ds
	mov	ds, dx
	mov	word ptr ds:[SRC_BUFFERED_PREV], cx
	pop	ds
	jmp	short @@4
@@3:	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], cx
@@4:	ret
; CLOSE_LRU_FILE: close the least recently used source file (it is reopened when needed).
CLOSE_LRU_FILE:	mov	es, word ptr ds:[OPEN_FILE_HEAD]
	inc	word ptr ds:[OPEN_FILES_LEFT]
	and	byte ptr es:[SRC_KIND], not SRCF_OPEN
	mov	bx, word ptr es:[SRC_HANDLE]
	push	cs
	call	DOS_CLOSE
UNLINK_OPEN_FILE:	mov	dx, word ptr es:[SRC_OPEN_NEXT]
	mov	cx, word ptr es:[SRC_OPEN_PREV]
	jcxz	@@1
	push	ds
	mov	ds, cx
	mov	word ptr ds:[SRC_OPEN_NEXT], dx
	pop	ds
	jmp	short @@2
@@1:	mov	word ptr ds:[OPEN_FILE_TAIL], dx
@@2:	and	dx, dx
	je	@@3
	push	ds
	mov	ds, dx
	mov	word ptr ds:[SRC_OPEN_PREV], cx
	pop	ds
	jmp	short @@4
@@3:	mov	word ptr ds:[OPEN_FILE_HEAD], cx
@@4:	ret
; INIT_SOURCE_RECORD: a new source record at AX: its name handle DI, name length DL (with its 0)
; and kind BL; its parent the current source (READ_SOURCE_SEGMENT, with that one's line and
; SOURCE_LINE_NUMBER+1 noted); linked into the source list after SOURCE_LIST_TAIL and made the
; tail. DX = ES = the record.
INIT_SOURCE_RECORD:	mov	ds, ax
	mov	byte ptr ds:[SRC_NAME_LENGTH], dl
	mov	word ptr ds:[SRC_NAME], di
	mov	byte ptr ds:[SRC_KIND], bl
	mov	dx, ax
	xor	ax, ax
	mov	word ptr ds:[SRC_LINE], ax
	mov	word ptr ds:[SRC_BLOCKS], ax
	mov	word ptr ds:[SRC_PARENT_LINE], ax
	mov	cx, word ptr ss:[READ_SOURCE_SEGMENT]
	mov	word ptr ds:[SRC_PARENT], cx
	jcxz	@@1
	mov	es, cx
	mov	ax, word ptr es:[SRC_LINE]
	mov	word ptr ds:[SRC_PARENT_LINE], ax
	mov	ax, word ptr ss:[SOURCE_LINE_NUMBER]
	inc	ax
	mov	word ptr ds:[SRC_START_LINE], ax
@@1:	mov	ax, ds
	mov	es, ax
	push	ss
	pop	ds
	mov	cx, word ptr ds:[SOURCE_LIST_TAIL]
	jcxz	@@2
	push	ds
	mov	ds, cx
	mov	cx, word ptr ds:[SRC_NEXT]
	mov	word ptr ds:[SRC_NEXT], dx
	pop	ds
	jmp	short @@3
@@2:	mov	cx, word ptr ds:[SOURCE_LIST_HEAD]
	mov	word ptr ds:[SOURCE_LIST_HEAD], dx
@@3:	mov	word ptr es:[SRC_NEXT], cx
	mov	word ptr ds:[SOURCE_LIST_TAIL], dx
	ret
; PARENT_SOURCE_PLACE: the source ES's SRC_PARENT_PLACE set to where its parent was reading: a text
; parent's offset and segment, or a file parent's file position at its read point (0 without a
; parent), for READ_LINE to return to; the parent's line is kept by INIT_SOURCE_RECORD.
PARENT_SOURCE_PLACE:	mov	cx, word ptr es:[SRC_PARENT]
	xor	ax, ax
	jcxz	@@3
	push	es
	mov	es, cx
	mov	ax, word ptr es:[SRC_BUFFER_POS]
	test	byte ptr es:[SRC_KIND], SRCF_TEXT_IN_MEMORY
	je	@@1
	mov	cx, word ptr es:[SRC_BUFFER]
	jmp	short @@2
@@1:	xor	cx, cx
	add	ax, word ptr es:[SRC_FILE_POS]
	adc	cx, word ptr es:[SRC_FILE_POS+2]
@@2:	pop	es
@@3:	mov	word ptr es:[SRC_PARENT_PLACE], ax
	mov	word ptr es:[SRC_PARENT_PLACE+2], cx
	ret
; SOURCE_SEEK_LINE, SOURCE_NEXT_BLOCK, SOURCE_REOPEN_AT, SOURCE_REOPEN: the source ES positioned
; at line AX and place CX:DX (a file position; for a text source its segment and offset): within
; the buffer when it holds that place, else the file (re)opened ("Can't locate file" when it
; cannot be: OPEN_SOURCE_FILE), sought and a block of up to SOURCE_READ_SIZE read (fatal code 5
; when the seek or read fails; at the end of the file a line feed added and SRCF_END_READ set), the
; block's paragraphs taken from SOURCE_PARAS_LEFT (the buffers first in BUFFERED_SOURCE_HEAD's
; list released while short) and the source made the newest buffered one. SOURCE_NEXT_BLOCK reads
; the next block from the read point; carry for a text source or after the end of the file.
; SOURCE_REOPEN_AT first gives up the old buffer.
SOURCE_SEEK_LINE:	mov	word ptr es:[SRC_LINE], ax
	test	byte ptr es:[SRC_KIND], SRCF_TEXT_IN_MEMORY
	jne	@@1
	cmp	word ptr es:[SRC_BLOCKS], 0
	je	SOURCE_REOPEN
	mov	si, dx
	mov	di, cx
	sub	si, word ptr es:[SRC_FILE_POS]
	sbb	di, word ptr es:[SRC_FILE_POS+2]
	jb	SOURCE_REOPEN_AT
	and	di, di
	jne	SOURCE_REOPEN_AT
	push	es
	mov	es, word ptr es:[SRC_BLOCKS]
	mov	ax, word ptr es:[TBLK_END]
	sub	ax, 6
	cmp	si, ax
	pop	es
	jae	SOURCE_REOPEN_AT
	mov	word ptr es:[SRC_BUFFER_POS], si
	ret
@@1:	mov	word ptr es:[SRC_BUFFER], cx
	mov	word ptr es:[SRC_BUFFER_POS], dx
	ret
SOURCE_NEXT_BLOCK:	test	byte ptr es:[SRC_KIND], SRCF_TEXT_IN_MEMORY+SRCF_END_READ
	jne	@@1
	mov	dx, word ptr es:[SRC_FILE_POS]
	mov	cx, word ptr es:[SRC_FILE_POS+2]
	add	dx, word ptr es:[SRC_BUFFER_POS]
	adc	cx, 0
	call	@@2
	clc
	ret
@@1:	stc
	ret
@@2:	cmp	word ptr es:[SRC_BLOCKS], 0
	je	SOURCE_REOPEN
SOURCE_REOPEN_AT:	push	cx
	push	dx
	call	RELEASE_SOURCE_BUFFER
	pop	dx
	pop	cx
SOURCE_REOPEN:	mov	word ptr es:[SRC_FILE_POS], dx
	mov	word ptr es:[SRC_FILE_POS+2], cx
	call	TEXT_QUEUE_RESET
	call	OPEN_SOURCE_FILE
	xor	al, al
	mov	bx, word ptr es:[SRC_HANDLE]
	mov	dx, word ptr es:[SRC_FILE_POS]
	mov	cx, word ptr es:[SRC_FILE_POS+2]
	push	cs
	call	DOS_SEEK
	jb	@@2
	mov	bx, word ptr es:[SRC_HANDLE]
	mov	si, word ptr es:[SRC_FILE_POS]
	push	es
	mov	ax, word ptr ds:[SOURCE_READ_SIZE]
	push	bx
	push	si
	call	TEXT_QUEUE_BLOCK
	pop	si
	pop	bx
	mov	es, word ptr ds:[TEXT_QUEUE_SEG]
	mov	cx, word ptr es:[TBLK_SIZE]
	sub	cx, 6
	mov	ax, es
	mov	dx, 6
	cmp	cx, 1000h
	jb	@@1
	add	cx, si
	and	cx, 0F000h
	sub	cx, si
@@1:	push	cs
	call	DOS_READ
	jae	@@3
@@2:	mov	byte ptr ds:[FATAL_ERROR_CODE], 5
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
@@3:	mov	si, ax
	add	si, 6
	mov	word ptr es:[TBLK_END], si
	or	ax, ax
	je	@@4
	cmp	ax, cx
	je	@@7
@@4:	mov	byte ptr es:[si], LF
	inc	word ptr es:[TBLK_END]
	pop	es
	or	byte ptr es:[SRC_KIND], SRCF_END_READ
	call	UNLINK_OPEN_FILE
	mov	cx, word ptr ds:[OPEN_FILE_HEAD]
	mov	dx, es
	mov	word ptr ds:[OPEN_FILE_HEAD], dx
	mov	word ptr es:[SRC_OPEN_PREV], cx
	mov	word ptr es:[SRC_OPEN_NEXT], 0
	jcxz	@@5
	push	ds
	mov	ds, cx
	mov	word ptr ds:[SRC_OPEN_NEXT], dx
	pop	ds
	jmp	short @@6
@@5:	mov	word ptr ds:[OPEN_FILE_TAIL], dx
@@6:	jmp	short @@8
@@7:	pop	es
	and	byte ptr es:[SRC_KIND], not SRCF_END_READ
@@8:	push	es
	call	TEXT_QUEUE_TRIM
	pop	es
	call	SOURCE_RESET_BUFFER
	push	es
	mov	es, word ptr es:[SRC_BLOCKS]
	mov	ax, word ptr es:[TBLK_SIZE]
	mov	cl, 4
	shr	ax, cl
@@9:	cmp	word ptr ds:[SOURCE_PARAS_LEFT], ax
	jb	@@12
	sub	word ptr ds:[SOURCE_PARAS_LEFT], ax
	pop	es
	mov	cx, word ptr ds:[BUFFERED_SOURCE_TAIL]
	mov	dx, es
	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx
	mov	word ptr es:[SRC_BUFFERED_NEXT], cx
	mov	word ptr es:[SRC_BUFFERED_PREV], 0
	jcxz	@@10
	push	ds
	mov	ds, cx
	mov	word ptr ds:[SRC_BUFFERED_PREV], dx
	pop	ds
	jmp	short @@11
@@10:	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], dx
@@11:	ret
@@12:	push	ax
	mov	es, word ptr ds:[BUFFERED_SOURCE_HEAD]
	call	RELEASE_SOURCE_BUFFER
	pop	ax
	jmp	@@9
; ALLOC_SOURCE_RECORD: AX = a block of BP paragraphs for a source record (3 for a file, 2 for a
; text source), carved from the source record pool (SOURCE_POOL_SEG; when it has too few left, its
; rest freed and a new pool of up to 200h paragraphs allocated).
ALLOC_SOURCE_RECORD:	cmp	word ptr ds:[SOURCE_POOL_LEFT], bp
	jae	@@2
	push	dx
	mov	dx, word ptr ds:[SOURCE_POOL_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[SOURCE_POOL_LEFT], 0
	mov	ax, word ptr ds:[SOURCE_POOL_SEG]
	push	cs
	call	near ptr FREE_BLOCK
@@1:	pop	dx
	mov	ax, bp
	mov	cx, 200h
	push	cs
	call	near ptr ALLOC_BLOCK
	mov	word ptr ds:[SOURCE_POOL_LEFT], cx
	mov	word ptr ds:[SOURCE_POOL_SEG], ax
@@2:	mov	ax, word ptr ds:[SOURCE_POOL_SEG]
	add	word ptr ds:[SOURCE_POOL_SEG], bp
	sub	word ptr ds:[SOURCE_POOL_LEFT], bp
	ret
; FIND_EARLIER_SOURCE: in a later pass, the source record the earlier pass made at this place: ES
; = CX = the record after SOURCE_LIST_TAIL whose parent is the current source and whose parent
; line is its current line; carry in the first pass, with no current source, or when there is none.
FIND_EARLIER_SOURCE:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_MOVED+PASSF_SECOND
	je	@@2
	mov	cx, word ptr ds:[READ_SOURCE_SEGMENT]
	jcxz	@@2
	mov	es, cx
	mov	dx, cx
	mov	ax, word ptr es:[SRC_LINE]
	mov	es, word ptr ds:[SOURCE_LIST_TAIL]
@@1:	mov	cx, word ptr es:[SRC_NEXT]
	jcxz	@@2
	mov	es, cx
	cmp	ax, word ptr es:[SRC_PARENT_LINE]
	jne	@@1
	cmp	dx, word ptr es:[SRC_PARENT]
	jne	@@1
	ret
@@2:	stc
	ret
C0F9B	ends

	end
