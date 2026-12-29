; SOURCE.ASM: the lines of the source. PUSH_SOURCE begins a file or an include file, QUEUE_TEXT_LINE
; and START_QUEUED_TEXT the text of a macro; READ_LINE gives the next line of whichever is being
; read. Files share their buffers, and the one used longest ago is closed when too many are open and
; opened again at its place later (CLOSE_LRU_FILE, SOURCE_REOPEN). FIND_INCLUDE looks through the
; directories of /i.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
; what this module gives the others
	public	INCLUDE_PATHS_INIT, ADD_INCLUDE_PATH, FIND_INCLUDE, SOURCE_INIT, BEGIN_SOURCE_FILE
	public	PUSH_SOURCE, QUEUE_TEXT_LINE, START_QUEUED_TEXT, END_MACRO_SOURCE, RECLAIM_SOURCE_BLOCK
	public	RECLAIM_SOURCE_POOL, CLOSE_ALL_SOURCES, FAR_READ_CURRENT_LINE, FAR_READ_SOURCE_LINE
	public	FAR_SOURCE_DEPTH, SET_SOURCE_INDEX, SOURCE_FILE_LINE, SOURCE_CONTEXT_NAME, SOURCE_GOTO_LINE
	public	FAR_SET_SOURCE, FOR_EACH_SOURCE_FILE, COMPARE_SOURCE_POSITIONS
; routines of the other modules
	extrn	ADDRESS_HANDLE:near, ALLOC_BLOCK:near, ALLOC_HANDLE:near, DOS_CLOSE:near, DOS_OPEN:near
	extrn	DOS_READ:near, DOS_SEEK:near, ERROR_REPORT_FAR:near, FILE_GET_TIME:near, FIND_FIRST:near
	extrn	FREE_BLOCK:near, GET_SPARE_HANDLES:near, HANDLE_ADDRESS:near, HEAP_FREE_SPACE:near
	extrn	LARGEST_FREE_BLOCK:near, SMALL_HANDLE_ADDRESS:near
	extrn	FAR_CHECK_OPEN_BLOCKS:far, FAR_NOTE_DEPENDENCY:far
; the variables and tables of DATA.ASM this module uses
	extrn	BUFFERED_SOURCE_HEAD:abs, BUFFERED_SOURCE_TAIL:abs, COMMAND_LINE_TEXT:abs, COND_DEPTH:abs
	extrn	COND_TRUE_LEVEL:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs, HEAP_SEGMENTS:abs
	extrn	INCLUDE_FILE_PATH:abs, INCLUDE_FIND_DATA:abs, INCLUDE_NAME_PART:abs, INCLUDE_PATH_HEAD:abs
	extrn	INCLUDE_PATH_TAIL:abs, LINE_SOURCE:abs, MODE_FLAGS:abs, NEXT_SOURCE:abs, OPEN_FILES_LEFT:abs
	extrn	OPEN_FILE_HEAD:abs, OPEN_FILE_TAIL:abs, PASS_FLAGS:abs, READ_SOURCE_SEGMENT:abs
	extrn	SOURCE_FILE_CALLBACK:abs, SOURCE_LINE_NUMBER:abs, SOURCE_LIST_HEAD:abs, SOURCE_LIST_TAIL:abs
	extrn	SOURCE_PARAS_LEFT:abs, SOURCE_POOL_LEFT:abs, SOURCE_POOL_SEG:abs, SOURCE_READ_SIZE:abs
	extrn	SOURCE_STATE:abs, TEXT_QUEUE_PTR:abs, TEXT_QUEUE_SEG:abs
SEG2	segment byte public 'CODE'
	assume	cs:SEG2
; INCLUDE_PATHS_INIT: no include paths yet ([INCLUDE_PATH_HEAD], [INCLUDE_PATH_TAIL]).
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
	nosmart
	call	far ptr HANDLE_ADDRESS
	smart
	mov	si, bx
	xor	cx, cx
@@1:	inc	cx
	inc	bx
	cmp	byte ptr [bx-1], 0
	jne	@@1
	mov	word ptr es:[bp+INCP_LENGTH], cx
	mov	ax, cx
	mov	dx, es
	nosmart
	call	far ptr ALLOC_HANDLE
	smart
	rep movsb
	mov	es, dx
	mov	word ptr es:[bp+INCP_NAME], ax
	mov	cx, word ptr ds:[INCLUDE_PATH_TAIL]
	mov	word ptr es:[bp+INCP_PREV], cx
	mov	word ptr es:[bp+INCP_NEXT], 0
	nosmart
	call	far ptr ADDRESS_HANDLE
	smart
	mov	dx, ax
	mov	word ptr ds:[INCLUDE_PATH_TAIL], dx
	jcxz	@@2
	push	ds
	mov	ax, cx
	nosmart
	call	far ptr HANDLE_ADDRESS
	smart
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
	mov	ax, cx
	nosmart
	call	far ptr HANDLE_ADDRESS
	smart
	mov	ax, word ptr es:[bp+INCP_NAME]
	push	es
	push	bp
	nosmart
	call	far ptr SMALL_HANDLE_ADDRESS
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
; DOS handles less 2; SOURCE_PARAS_LEFT a quarter of HEAP_FREE_SPACE (at most 1200h paragraphs);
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
	call	HEAP_FREE_SPACE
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
; kept at SRC_FILE_INDEX (XREF_SOURCE_RECORD later puts the file's number there). AX = its record
; (ADDRESS_HANDLE of ES:BP).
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
	call	ALLOC_HANDLE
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
	push	cs
	call	FILE_GET_TIME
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
@@2:	call	PARENT_SOURCE_PLACE
	push	cs
	call	ADDRESS_HANDLE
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
	mov	byte ptr es:[bp+SRC_KIND], SRCF_TEXT_IN_MEMORY
	mov	word ptr es:[bp+SRC_LINE], 0
	jmp	short @@2
@@1:	mov	ax, si
	mov	cx, ax
	mov	si, di
	inc	ax
	mov	dx, ax
	push	cs
	call	ALLOC_HANDLE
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
	mov	byte ptr es:[bp+SRC_FILE_INDEX], al
	mov	al, byte ptr ds:[COND_TRUE_LEVEL]
	mov	byte ptr es:[bp+SRC_FILE_INDEX_HIGH], al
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
	push	cs
	call	HANDLE_ADDRESS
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
@@3:	add	word ptr es:[bp+TBLK_END], cx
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
	push	cs
	call	HANDLE_ADDRESS
	push	es
	push	bp
	call	TEXT_QUEUE_TRIM
	pop	bp
	pop	es
	call	SOURCE_RESET_BUFFER
	retf

; END_MACRO_SOURCE: EXITM: the current text source (a macro expansion) ended: the conditional
; state saved by PUSH_SOURCE restored (COND_DEPTH, COND_TRUE_LEVEL), its blocks freed and its
; parent made current; in a file, error E_ONLY_IN_MACRO "Can't use this outside macro".
END_MACRO_SOURCE:	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]
	push	cs
	call	HANDLE_ADDRESS
	test	byte ptr es:[bp+SRC_KIND], SRCF_TEXT_IN_MEMORY
	je	@@1
	mov	al, byte ptr es:[bp+SRC_FILE_INDEX]
	mov	byte ptr ds:[COND_DEPTH], al
	mov	al, byte ptr es:[bp+SRC_FILE_INDEX_HIGH]
	mov	byte ptr ds:[COND_TRUE_LEVEL], al
	call	FREE_SOURCE_BLOCKS
	mov	cx, word ptr es:[bp+SRC_PARENT]
	mov	word ptr ds:[READ_SOURCE_SEGMENT], cx
	retf
@@1:	mov	cx, E_ONLY_IN_MACRO
	jmp	ERROR_REPORT_FAR

; RECLAIM_SOURCE_BLOCK: RECLAIM_MEMORY's step: the oldest buffered source's buffer given back (not
; the one being read unless its block is over 20h); carry when there is none.
RECLAIM_SOURCE_BLOCK:	mov	cx, word ptr ds:[BUFFERED_SOURCE_HEAD]
	jcxz	@@3
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	cmp	cx, word ptr ds:[READ_SOURCE_SEGMENT]
	je	@@2
@@1:	call	RELEASE_SOURCE_BUFFER
	clc
	retf
@@2:	push	es
	push	bp
	mov	ax, word ptr es:[bp+SRC_BLOCKS]
	push	cs
	call	HANDLE_ADDRESS
	cmp	word ptr es:[bp+TBLK_SIZE], 20h
	pop	bp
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
	call	FREE_BLOCK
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
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	call	FREE_SOURCE_BLOCKS
	mov	cx, word ptr es:[bp+SRC_NEXT]
	jmp	@@2
@@3:	retf

; FAR_READ_CURRENT_LINE: the current source's next line read (READ_LINE, again while it asks).
FAR_READ_CURRENT_LINE:	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+SRC_LINE]
	call	READ_LINE
	jb	FAR_READ_CURRENT_LINE
	retf

; FAR_READ_SOURCE_LINE: the current source's place noted ([LINE_SOURCE], [SOURCE_LINE_NUMBER]) and
; its next line read.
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
	push	cs
	call	HANDLE_ADDRESS
	call	SOURCE_DEPTH
	retf

; SET_SOURCE_INDEX: the source ES:BP's file number (SRC_FILE_INDEX) := AX.
SET_SOURCE_INDEX:	mov	word ptr es:[bp+SRC_FILE_INDEX], ax
	retf

; SOURCE_FILE_LINE: the file place of the line AX of the source context DX (through the macro
; expansions it is inside, each giving its parent's line where it began): DX = the file's source
; record (ES:BP its address) and AX its line there, CX = its file number (SRC_FILE_INDEX); DX and
; CX 0 for none (the command line).
SOURCE_FILE_LINE:	push	ax
	mov	ax, dx
	push	cs
	call	HANDLE_ADDRESS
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
; its length (with its 0), DL 1 for a text source (a macro) and 0 for a file; "Command line" (DL
; 0) for none.
SOURCE_CONTEXT_NAME:	mov	cx, dx
	jcxz	@@1
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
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
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
	cmp	ax, word ptr es:[bp+SRC_LINE]
	jb	@@4
	sub	ax, word ptr es:[bp+SRC_LINE]
	push	ax
	mov	ax, word ptr es:[bp+SRC_LINE]
	mov	dx, word ptr es:[bp+SRC_FILE_POS]
	mov	cx, word ptr es:[bp+SRC_FILE_POS+2h]
	add	dx, word ptr es:[bp+SRC_BUFFER_POS]
	adc	cx, 0
@@1:	call	SOURCE_SEEK_LINE
	pop	cx
	push	cs
	call	ADDRESS_HANDLE
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax
	mov	si, word ptr es:[bp+SRC_BUFFER_POS]
	mov	ax, word ptr es:[bp+SRC_BUFFER]
	push	cs
	call	HANDLE_ADDRESS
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
	push	cs
	call	HANDLE_ADDRESS
	add	word ptr es:[bp+SRC_LINE], dx
	mov	word ptr es:[bp+SRC_BUFFER_POS], si
	xor	di, di
	add	si, word ptr es:[bp+SRC_FILE_POS]
	adc	di, word ptr es:[bp+SRC_FILE_POS+2h]
	retf
@@4:	push	ax
	xor	ax, ax
	mov	cx, ax
	mov	dx, ax
	jmp	@@1

; FAR_SET_SOURCE: the source DX made current (READ_SOURCE_SEGMENT, SOURCE_LIST_TAIL) at line AX
; and place DI:CX (a file position, or a text source's segment and offset; SOURCE_SEEK_LINE).
FAR_SET_SOURCE:	push	ax
	mov	ax, dx
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
	mov	dx, cx
	mov	cx, di
	call	SOURCE_SEEK_LINE
	push	cs
	call	ADDRESS_HANDLE
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax
	retf

; FOR_EACH_SOURCE_FILE: the far routine at AX:SI called for every source file.
FOR_EACH_SOURCE_FILE:	mov	word ptr ds:[SOURCE_FILE_CALLBACK], si
	mov	word ptr ds:[SOURCE_FILE_CALLBACK+2], ax
	mov	cx, word ptr ds:[SOURCE_LIST_HEAD]
@@1:	jcxz	@@3
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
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
	push	cs
	call	HANDLE_ADDRESS
	call	SOURCE_DEPTH
	push	ax
	mov	ax, di
	push	cs
	call	HANDLE_ADDRESS
	call	SOURCE_DEPTH
	pop	bx
	push	ax
	push	bx
@@3:	cmp	ax, bx
	je	@@5
	ja	@@4
	push	ax
	mov	ax, si
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
	mov	si, word ptr es:[bp+SRC_PARENT]
	mov	dx, word ptr es:[bp+SRC_PARENT_LINE]
	dec	dx
	dec	bx
	jmp	@@3
@@4:	push	ax
	mov	ax, di
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
	mov	di, word ptr es:[bp+SRC_PARENT]
	mov	cx, word ptr es:[bp+SRC_PARENT_LINE]
	dec	cx
	dec	ax
	jmp	@@3
@@5:	cmp	si, di
	je	@@6
	mov	ax, si
	push	cs
	call	HANDLE_ADDRESS
	mov	si, word ptr es:[bp+SRC_PARENT]
	mov	dx, word ptr es:[bp+SRC_PARENT_LINE]
	dec	dx
	mov	ax, di
	push	cs
	call	HANDLE_ADDRESS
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

; READ_LINE: the next line of the source context ES:BP into DI (CX at most), its line feed made a
; carriage return, reading the next block of the file when needed. In MASM51 mode (MODEF_NOMASM51
; clear) a line ending in "\" is joined to the next; a longer line gives "Line too long -
; truncating" (E_LINE_TOO_LONG). At the end of a nested source (an included file, a macro) carry is
; set and its parent resumed at its place; at the end of the outermost one, "Unexpected end of file
; encountered" (E_UNEXPECTED_END_OF_FILE).
READ_LINE:	mov	ax, word ptr es:[bp+SRC_BUFFER]
	and	ax, ax
	jne	@@1
	jmp	@@6
@@1:	mov	si, word ptr es:[bp+SRC_BUFFER_POS]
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
	mov	dx, di
	add	si, bp
	add	si, 6
@@2:	mov	bx, word ptr ds:[bp+TBLK_END]
	add	bx, bp
	sub	bx, si
	cmp	bx, cx
	jb	@@10
	mov	ah, LF
@@3:	lodsb
	stosb
	cmp	al, ah
	loopne	@@3
	je	@@4
	jmp	@@13
@@4:	mov	byte ptr es:[di-1], CR
	cmp	word ptr es:[di-3], 0D5Ch
	je	@@9
	cmp	byte ptr es:[di-2], '\'
	je	@@8
@@5:	sub	si, bp
	sub	si, 6
	push	ds
	pop	es
	push	cs
	call	ADDRESS_HANDLE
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
@@6:	push	cx
	push	di
	call	SOURCE_NEXT_BLOCK
	pop	di
	pop	cx
	jb	@@7
	jmp	READ_LINE
@@7:	jmp	short @@16
@@8:	inc	di
	dec	cx
@@9:	test	word ptr ss:[MODE_FLAGS], MODEF_NOMASM51
	jne	@@5
	sub	di, 3
	cmp	di, dx
	jb	@@5
	jmp	short @@14
@@10:	and	bx, bx
	je	@@12
	xchg	cx, bx
	mov	ah, LF
@@11:	lodsb
	stosb
	dec	bx
	cmp	al, ah
	loopne	@@11
	mov	cx, bx
	je	@@4
@@12:	push	cx
	push	dx
	call	NEXT_TEXT_BLOCK
	pop	dx
	pop	cx
	jb	@@15
	jcxz	@@13
	jmp	@@2
@@13:	push	cx
	push	dx
	call	@@21
	pop	dx
	pop	cx
	jb	@@15
	jmp	@@4
@@14:	call	@@5
	add	cx, 3
	mov	ax, word ptr es:[bp+SRC_LINE]
	jmp	READ_LINE
@@15:	push	ss
	pop	ds
@@16:	push	cx
	push	di
	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]
	push	cs
	call	HANDLE_ADDRESS
	test	byte ptr es:[bp+SRC_KIND], SRCF_TEXT_IN_MEMORY
	je	@@17
	call	FREE_SOURCE_BLOCKS
	jmp	short @@19
@@17:	call	UNLINK_SOURCE_BLOCK
	mov	cx, word ptr ds:[BUFFERED_SOURCE_HEAD]
	push	cs
	call	ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], dx
	mov	word ptr es:[bp+SRC_BUFFERED_PREV], cx
	mov	word ptr es:[bp+SRC_BUFFERED_NEXT], 0
	jcxz	@@18
	push	ds
	push	bp
	push	es
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+SRC_BUFFERED_NEXT], dx
	pop	es
	pop	bp
	pop	ds
	jmp	short @@19
@@18:	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx
@@19:	mov	bx, word ptr es:[bp+SRC_PARENT]
	or	bx, bx
	je	@@20
	mov	ax, word ptr es:[bp+SRC_PARENT_LINE]
	mov	dx, word ptr es:[bp+SRC_PARENT_PLACE]
	mov	cx, word ptr es:[bp+SRC_PARENT_PLACE+2h]
	mov	word ptr ds:[READ_SOURCE_SEGMENT], bx
	push	ax
	mov	ax, bx
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
	call	SOURCE_SEEK_LINE
	pop	di
	pop	cx
	stc
	ret
@@20:	call	far ptr FAR_CHECK_OPEN_BLOCKS
	mov	cx, E_UNEXPECTED_END_OF_FILE+ERRF_FATAL
	jmp	ERROR_REPORT_FAR
@@21:	mov	al, LF
	dec	di
	stosb
	mov	cx, E_LINE_TOO_LONG
	push	ds
	push	bp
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
	pop	bp
	pop	ds

; FIND_LINE_END, NEXT_TEXT_BLOCK: the end of the line at DS:SI in a text block (its line feed);
; or the next block of a chained text.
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
	push	cs
	call	HANDLE_ADDRESS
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
	mov	ax, word ptr ss:[READ_SOURCE_SEGMENT]
	push	cs
	call	HANDLE_ADDRESS
	mov	word ptr es:[bp+SRC_BUFFER_POS], si
	call	SOURCE_NEXT_BLOCK
	jb	@@2
	mov	ax, word ptr es:[bp+SRC_BLOCKS]
	push	cs
	call	HANDLE_ADDRESS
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
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
	inc	ax
	jmp	@@1
@@2:	ret

; TEXT_QUEUE_RESET, TEXT_QUEUE_CLOSE, TEXT_QUEUE_TRIM, TEXT_QUEUE_BLOCK: building the chain of
; text blocks of the source ES:BP (generated lines for QUEUE_TEXT_LINE, or a block read from a
; file by SOURCE_REOPEN), the block being filled at [TEXT_QUEUE_SEG]: RESET aims the chain at the
; source ES:BP's SRC_BLOCKS (nothing freed); CLOSE links the current block into the chain; TRIM
; frees the current block's unused end, links it and ends the chain; BLOCK allocates a new block
; for AX bytes after its 6-byte header, less when the largest free block is smaller (at least 2
; paragraphs) (TBLK_SIZE its size, TBLK_END the offset filled to).
TEXT_QUEUE_RESET:	mov	word ptr ds:[TEXT_QUEUE_SEG], 0
	mov	word ptr ds:[TEXT_QUEUE_PTR], bp
	add	word ptr ds:[TEXT_QUEUE_PTR], 10h
	mov	word ptr ds:[TEXT_QUEUE_PTR+2], es
	ret
TEXT_QUEUE_CLOSE:	les	di, dword ptr ds:[TEXT_QUEUE_PTR]
	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]
	stosw
	push	cs
	call	HANDLE_ADDRESS
	mov	word ptr ds:[TEXT_QUEUE_PTR+2], es
	mov	word ptr ds:[TEXT_QUEUE_PTR], bp
	add	word ptr ds:[TEXT_QUEUE_PTR], 0
	mov	word ptr ds:[TEXT_QUEUE_SEG], 0
	ret
TEXT_QUEUE_TRIM:	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]
	and	ax, ax
	je	@@2
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+TBLK_END]
	add	ax, 0Fh
	mov	cl, 4
	shr	ax, cl
	mov	dx, word ptr es:[bp+TBLK_SIZE]
	shr	dx, cl
	sub	dx, ax
	je	@@1
	add	ax, word ptr ds:[TEXT_QUEUE_SEG]
	push	cs
	call	FREE_BLOCK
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
	call	ALLOC_BLOCK
	mov	word ptr ds:[TEXT_QUEUE_SEG], ax
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, cx
	mov	cl, 4
	shl	ax, cl
	mov	word ptr es:[bp+TBLK_SIZE], ax
	mov	word ptr es:[bp+TBLK_END], 6
	ret

; FREE_SOURCE_BLOCKS, SOURCE_RESET_BUFFER: the source ES:BP's chain of text blocks freed
; (SRC_BLOCKS and SRC_BUFFER cleared); or its reading set back to the start of its first text
; block (SRC_BUFFER := SRC_BLOCKS, offset 0).
FREE_SOURCE_BLOCKS:	xor	ax, ax
	mov	word ptr es:[bp+SRC_BUFFER], ax
	xchg	word ptr es:[bp+SRC_BLOCKS], ax
	push	es
	push	bp
@@1:	and	ax, ax
	je	@@2
	push	cs
	call	HANDLE_ADDRESS
	push	word ptr es:[bp+TBLK_NEXT]
	mov	dx, word ptr es:[bp+TBLK_SIZE]
	mov	cl, 4
	shr	dx, cl
	push	cs
	call	FREE_BLOCK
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
	push	cs
	call	SMALL_HANDLE_ADDRESS
	push	ds
	push	es
	pop	ds
	mov	dx, di
	mov	al, 0
	push	cs
	call	DOS_OPEN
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
	push	cs
	call	ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr ds:[OPEN_FILE_TAIL], dx
	mov	word ptr es:[bp+SRC_OPEN_NEXT], cx
	mov	word ptr es:[bp+SRC_OPEN_PREV], 0
	jcxz	@@4
	push	ds
	push	bp
	push	es
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+SRC_OPEN_PREV], dx
	pop	es
	pop	bp
	pop	ds
	jmp	short @@5
@@4:	mov	word ptr ds:[OPEN_FILE_HEAD], dx
@@5:	ret
@@6:	push	cs
	call	ADDRESS_HANDLE
	mov	di, ax
	mov	cx, E_CANT_LOCATE_FILE+ERRF_FATAL+ERRF_SOURCE
	jmp	ERROR_REPORT_FAR

; RELEASE_SOURCE_BUFFER: the source ES:BP's buffer given up: its file position moved to the read
; point (SRC_FILE_POS += SRC_BUFFER_POS) so that it can be read again from there, the end-of-file
; bit (40h) cleared, its blocks freed and their paragraphs returned to SOURCE_PARAS_LEFT, and the
; source taken out of the list of buffered sources (into UNLINK_SOURCE_BLOCK).
RELEASE_SOURCE_BUFFER:	mov	ax, word ptr es:[bp+SRC_BUFFER_POS]
	add	word ptr es:[bp+SRC_FILE_POS], ax
	adc	word ptr es:[bp+SRC_FILE_POS+2h], 0
	mov	word ptr es:[bp+SRC_BUFFER_POS], 0
	and	byte ptr es:[bp+SRC_KIND], not SRCF_END_READ
	push	es
	push	bp
	mov	ax, word ptr es:[bp+SRC_BLOCKS]
	push	cs
	call	HANDLE_ADDRESS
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
	push	cs
	call	HANDLE_ADDRESS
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
	push	cs
	call	HANDLE_ADDRESS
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
	push	cs
	call	HANDLE_ADDRESS
	inc	word ptr ds:[OPEN_FILES_LEFT]
	and	byte ptr es:[bp+SRC_KIND], not SRCF_OPEN
	mov	bx, word ptr es:[bp+SRC_HANDLE]
	push	cs
	call	DOS_CLOSE
UNLINK_OPEN_FILE:	push	bp
	push	es
	mov	dx, word ptr es:[bp+SRC_OPEN_NEXT]
	mov	cx, word ptr es:[bp+SRC_OPEN_PREV]
	jcxz	@@1
	push	ds
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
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
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+SRC_OPEN_PREV], cx
	pop	ds
	jmp	short @@4
@@3:	mov	word ptr ds:[OPEN_FILE_HEAD], cx
@@4:	pop	es
	pop	bp
	ret

; INIT_SOURCE_RECORD: a new source record at AX: its name handle DI, name length DL (with its 0)
; and kind BL; its parent the current source (READ_SOURCE_SEGMENT, with that one's line and
; SOURCE_LINE_NUMBER+1 noted); linked into the source list after SOURCE_LIST_TAIL and made the
; tail. DX = the record, ES:BP its address.
INIT_SOURCE_RECORD:	push	di
	push	cs
	call	HANDLE_ADDRESS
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
	push	cs
	call	HANDLE_ADDRESS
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
	push	cs
	call	HANDLE_ADDRESS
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

; PARENT_SOURCE_PLACE: the source ES:BP's SRC_PARENT_PLACE set to where its parent was reading: a
; text parent's offset and segment, or a file parent's file position at its read point (0 without a
; parent), for READ_LINE to return to; the parent's line is kept by INIT_SOURCE_RECORD.
PARENT_SOURCE_PLACE:	mov	cx, word ptr es:[bp+SRC_PARENT]
	xor	ax, ax
	jcxz	@@3
	push	es
	push	bp
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+SRC_BUFFER_POS]
	test	byte ptr es:[bp+SRC_KIND], SRCF_TEXT_IN_MEMORY
	je	@@1
	mov	cx, word ptr es:[bp+SRC_BUFFER]
	jmp	short @@2
@@1:	xor	cx, cx
	add	ax, word ptr es:[bp+SRC_FILE_POS]
	adc	cx, word ptr es:[bp+SRC_FILE_POS+2]
@@2:	pop	bp
	pop	es
@@3:	mov	word ptr es:[bp+SRC_PARENT_PLACE], ax
	mov	word ptr es:[bp+SRC_PARENT_PLACE+2], cx
	ret

; SOURCE_SEEK_LINE, SOURCE_NEXT_BLOCK, SOURCE_REOPEN_AT, SOURCE_REOPEN: the source ES:BP
; positioned at line AX and place CX:DX (a file position; for a text source its segment and
; offset): within the buffer when it holds that place, else the file (re)opened ("Can't locate
; file" when it cannot be: OPEN_SOURCE_FILE), sought and a block of up to SOURCE_READ_SIZE read
; (fatal code 5 when the seek or read fails; at the end of the file a line feed added and
; SRCF_END_READ set), the block's paragraphs taken from SOURCE_PARAS_LEFT (the buffers first in
; BUFFERED_SOURCE_HEAD's list released while short) and the source made the newest buffered one.
; SOURCE_NEXT_BLOCK reads the next block from the read point; carry for a text source or after the
; end of the file. SOURCE_REOPEN_AT first gives up the old buffer.
SOURCE_SEEK_LINE:	mov	word ptr es:[bp+SRC_LINE], ax
	test	byte ptr es:[bp+SRC_KIND], SRCF_TEXT_IN_MEMORY
	jne	@@1
	cmp	word ptr es:[bp+SRC_BLOCKS], 0
	je	SOURCE_REOPEN
	mov	si, dx
	mov	di, cx
	sub	si, word ptr es:[bp+SRC_FILE_POS]
	sbb	di, word ptr es:[bp+SRC_FILE_POS+2h]
	jb	SOURCE_REOPEN_AT
	and	di, di
	jne	SOURCE_REOPEN_AT
	push	es
	push	bp
	mov	ax, word ptr es:[bp+SRC_BLOCKS]
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+TBLK_END]
	sub	ax, 6
	cmp	si, ax
	pop	bp
	pop	es
	jae	SOURCE_REOPEN_AT
	mov	word ptr es:[bp+SRC_BUFFER_POS], si
	ret
@@1:	mov	word ptr es:[bp+SRC_BUFFER], cx
	mov	word ptr es:[bp+SRC_BUFFER_POS], dx
	ret
SOURCE_NEXT_BLOCK:	test	byte ptr es:[bp+SRC_KIND], SRCF_TEXT_IN_MEMORY+SRCF_END_READ
	jne	@@1
	mov	dx, word ptr es:[bp+SRC_FILE_POS]
	mov	cx, word ptr es:[bp+SRC_FILE_POS+2h]
	add	dx, word ptr es:[bp+SRC_BUFFER_POS]
	adc	cx, 0
	call	@@2
	clc
	ret
@@1:	stc
	ret
@@2:	cmp	word ptr es:[bp+SRC_BLOCKS], 0
	je	SOURCE_REOPEN
; SOURCE_REOPEN_AT: the source ES:BP's buffer given up first (RELEASE_SOURCE_BUFFER: its blocks
; freed), then SOURCE_REOPEN for the file position CX:DX.
SOURCE_REOPEN_AT:	push	cx
	push	dx
	call	RELEASE_SOURCE_BUFFER
	pop	dx
	pop	cx
; SOURCE_REOPEN: the source ES:BP's buffer refilled from the file position CX:DX (kept at
; +1Ah): the file reopened, sought (DOS_SEEK) and read into a new text queue block; a seek or read
; error is the fatal error 5.
SOURCE_REOPEN:	mov	word ptr es:[bp+SRC_FILE_POS], dx
	mov	word ptr es:[bp+SRC_FILE_POS+2h], cx
	call	TEXT_QUEUE_RESET
	call	OPEN_SOURCE_FILE
	xor	al, al
	mov	bx, word ptr es:[bp+SRC_HANDLE]
	mov	dx, word ptr es:[bp+SRC_FILE_POS]
	mov	cx, word ptr es:[bp+SRC_FILE_POS+2h]
	push	cs
	call	DOS_SEEK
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
	push	cs
	call	HANDLE_ADDRESS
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
@@1:	push	cs
	call	DOS_READ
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
	push	cs
	call	ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr ds:[OPEN_FILE_HEAD], dx
	mov	word ptr es:[bp+SRC_OPEN_PREV], cx
	mov	word ptr es:[bp+SRC_OPEN_NEXT], 0
	jcxz	@@5
	push	ds
	push	bp
	push	es
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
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
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+TBLK_SIZE]
	mov	cl, 4
	shr	ax, cl
@@9:	cmp	word ptr ds:[SOURCE_PARAS_LEFT], ax
	jb	@@12
	sub	word ptr ds:[SOURCE_PARAS_LEFT], ax
	pop	bp
	pop	es
	mov	cx, word ptr ds:[BUFFERED_SOURCE_TAIL]
	push	cs
	call	ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx
	mov	word ptr es:[bp+SRC_BUFFERED_NEXT], cx
	mov	word ptr es:[bp+SRC_BUFFERED_PREV], 0
	jcxz	@@10
	push	ds
	push	bp
	push	es
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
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
	push	cs
	call	HANDLE_ADDRESS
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
	call	FREE_BLOCK
@@1:	pop	dx
	mov	ax, bp
	mov	cx, 200h
	push	cs
	call	ALLOC_BLOCK
	mov	word ptr ds:[SOURCE_POOL_LEFT], cx
	mov	word ptr ds:[SOURCE_POOL_SEG], ax
@@2:	mov	ax, word ptr ds:[SOURCE_POOL_SEG]
	add	word ptr ds:[SOURCE_POOL_SEG], bp
	sub	word ptr ds:[SOURCE_POOL_LEFT], bp
	ret

; FIND_EARLIER_SOURCE: in a later pass, the source record the earlier pass made at this place: CX
; = the record (ES:BP its address) after SOURCE_LIST_TAIL whose parent is the current source and
; whose parent line is its current line; carry in the first pass, with no current source, or when
; there is none.
FIND_EARLIER_SOURCE:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_MOVED+PASSF_SECOND
	je	@@2
	mov	cx, word ptr ds:[READ_SOURCE_SEGMENT]
	jcxz	@@2
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	dx, cx
	mov	ax, word ptr es:[bp+SRC_LINE]
	push	ax
	mov	ax, word ptr ds:[SOURCE_LIST_TAIL]
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
@@1:	mov	cx, word ptr es:[bp+SRC_NEXT]
	jcxz	@@2
	push	ax
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
	cmp	ax, word ptr es:[bp+SRC_PARENT_LINE]
	jne	@@1
	cmp	dx, word ptr es:[bp+SRC_PARENT]
	jne	@@1
	ret
@@2:	stc
	ret
SEG2	ends

	end
