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
	public	ADD_INCLUDE_PATH, ALLOC_SOURCE_RECORD, CLOSE_ALL_SOURCES, CLOSE_LRU_FILE
	public	COMPARE_SOURCE_POSITIONS, END_MACRO_SOURCE, FAR_READ_CURRENT_LINE
	public	FAR_READ_SOURCE_LINE, FAR_SET_SOURCE, FAR_SOURCE_DEPTH, FIND_EARLIER_SOURCE
	public	FIND_INCLUDE, FIND_LINE_END, FOR_EACH_SOURCE_FILE, FREE_KEPT_OPERANDS
	public	FREE_SOURCE_BLOCKS, INIT_SOURCE_RECORD, L_C0F9B_20AB, L_C0F9B_20BA, L_C0F9B_237D
	public	L_C0F9B_23E7, L_C0F9B_23EE, L_C0F9B_2413, L_C0F9B_244E, L_C0F9B_2452, L_C0F9B_287A
	public	L_C0F9B_2A08, L_C0F9B_2A1A, L_C0F9B_2A1B, L_C0F9B_2A79, L_C0F9B_2A7B, L_C0F9B_2A88
	public	L_C0F9B_2A8E, L_C0F9B_2AB9, L_C0F9B_2ACF, L_C0F9B_2AD2, L_C0F9B_2B0D, L_C0F9B_2C8E
	public	NEXT_TEXT_BLOCK, OPEN_SOURCE_FILE, READ_LINE, RECLAIM_SOURCE_BLOCK
	public	RECLAIM_SOURCE_POOL, RELEASE_SOURCE_BUFFER, R_C0F9B_2011, R_C0F9B_2021, R_C0F9B_2031
	public	R_C0F9B_2048, R_C0F9B_2082, R_C0F9B_20A0, R_C0F9B_23D4, R_C0F9B_23E0, R_C0F9B_2478
	public	R_C0F9B_248D, R_C0F9B_24BB, R_C0F9B_29F7, R_C0F9B_2A03, SET_PCNT_WIDTH
	public	SET_SOURCE_INDEX, SOURCE_CONTEXT_NAME, SOURCE_DEPTH, SOURCE_FILE_LINE
	public	SOURCE_GOTO_LINE, SOURCE_INIT, SOURCE_NEXT_BLOCK, SOURCE_REOPEN, SOURCE_REOPEN_AT
	public	SOURCE_RESET_BUFFER, SOURCE_SEEK_LINE, TEXT_QUEUE_BLOCK, TEXT_QUEUE_CLOSE
	public	TEXT_QUEUE_RESET, TEXT_QUEUE_TRIM, UNLINK_OPEN_FILE, UNLINK_SOURCE_BLOCK
	public	sub_C0F9B_1D8A, sub_C0F9B_1E6B, sub_C0F9B_1EA5, sub_C0F9B_1EE0, sub_C0F9B_1F42
	public	sub_C0F9B_1F46, sub_C0F9B_1F4D, sub_C0F9B_1F54, sub_C0F9B_1F5B, sub_C0F9B_1F62
	public	sub_C0F9B_1F6E, sub_C0F9B_1F87, sub_C0F9B_1F8D, sub_C0F9B_1F92, sub_C0F9B_1F9F
	public	sub_C0F9B_2038, sub_C0F9B_20BF, sub_C0F9B_245D, sub_C0F9B_24C7, sub_C0F9B_25AE
	public	sub_C0F9B_282F, sub_C0F9B_2861, sub_C0F9B_29EE, sub_C0F9B_29FE, sub_C0F9B_2AE4
	public	sub_C0F9B_2B10, sub_C0F9B_2B4B, sub_C0F9B_2B68, sub_C0F9B_2B6F, sub_C0F9B_2B96
	public	sub_C0F9B_2BBB, sub_C0F9B_2C1B, sub_C0F9B_2C2C, sub_C0F9B_2CE2, sub_C0F9B_2D08
	extrn	ERROR_REPORT_FAR:near
CODE0	segment byte public 'CODE'
	extrn	FAR_CHECK_OPEN_BLOCKS:far, FAR_FOR_EACH_SYMBOL:far, FAR_NOTE_DEPENDENCY:far
	extrn	FAR_WRITE_OPERAND_TEXT:far, sub_CODE0_3303:far
CODE0	ends
C0F9B	segment byte public 'CODE'
	extrn	ALLOC_BLOCK:far, ALLOC_HANDLE:far, DOS_CLOSE:far, DOS_OPEN:far, DOS_READ:far
	extrn	DOS_SEEK:far, FILE_GET_TIME:far, FIND_FIRST:far, FREE_BLOCK:far, FREE_HANDLE:far
	extrn	HANDLE_ADDRESS:far, HEAP_FREE_PARAS:far, LARGEST_FREE_BLOCK:far, sub_C0F9B_1949:far
C0F9B	ends
C1459	segment byte public 'CODE'
	extrn	sub_C1459_0085:far
C1459	ends
	extrn	BUFFERED_SOURCE_HEAD:abs, BUFFERED_SOURCE_TAIL:abs, CHAR_CLASSES:abs
	extrn	COMMAND_LINE_TEXT:abs, COND_DEPTH:abs, COND_TRUE_LEVEL:abs, FATAL_ERROR_CODE:abs
	extrn	FATAL_EXIT_SP:abs, INCLUDE_FILE_PATH:abs, INCLUDE_FIND_DATA:abs, INCLUDE_NAME_PART:abs
	extrn	INCLUDE_PATH_HEAD:abs, INCLUDE_PATH_TAIL:abs, LINE_SOURCE:abs, LOCAL_PREFIX:abs
	extrn	MODE_FLAGS:abs, OPEN_FILES_LEFT:abs, OPEN_FILE_HEAD:abs, OPEN_FILE_TAIL:abs
	extrn	OPTION_FLAGS:abs, PASS_FLAGS:abs, READ_SOURCE_SEGMENT:abs, SOURCE_FILE_CALLBACK:abs
	extrn	SOURCE_LINE_NUMBER:abs, SOURCE_LIST_HEAD:abs, SOURCE_LIST_TAIL:abs
	extrn	SOURCE_PARAS_LEFT:abs, SOURCE_POOL_LEFT:abs, SOURCE_POOL_SEG:abs, SOURCE_READ_SIZE:abs
	extrn	SOURCE_STATE:abs, SPARE_FILE_HANDLES:abs, TEXT_QUEUE_PTR:abs, TEXT_QUEUE_SEG:abs
	extrn	V_0A14:abs, V_0A1A:abs, V_0A20:abs, V_0A26:abs, V_57E6:abs, V_57E8:abs, V_57EA:abs
	extrn	V_57EC:abs, V_57EE:abs, V_57F0:abs, V_57F2:abs, V_57F4:abs, V_57F6:abs, V_57F8:abs
	extrn	V_57FA:abs, V_57FC:abs, V_57FE:abs, V_5804:abs, V_580E:abs, V_580F:abs, V_5C10:abs
	extrn	V_5C12:abs, V_5C14:abs, V_5C16:abs, V_5C18:abs, V_5C1A:abs, V_5C1C:abs, V_5C1E:abs
	extrn	V_5C20:abs, V_5C22:abs, V_5C24:abs, V_5C26:abs, V_6DEC:abs
CODE0	segment byte public 'CODE'
	assume	cs:CODE0
CODE0	ends
C0F9B	segment byte public 'CODE'
	assume	cs:C0F9B
; ADD_INCLUDE_PATH: /i: add the directory at BX to the include path list.
ADD_INCLUDE_PATH:	mov	ax, 1
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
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
	call	far ptr ALLOC_HANDLE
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
@@2:	call	sub_C0F9B_1D8A
	jmp	short @@5
@@3:	call	sub_C0F9B_1D8A
@@4:	push	cx
	mov	dx, INCLUDE_FILE_PATH
	mov	di, INCLUDE_FIND_DATA
	xor	cx, cx
	call	far ptr FIND_FIRST
	pop	cx
	jae	@@9
@@5:	jcxz	@@10
	mov	es, cx
	mov	ax, word ptr es:[INCP_NAME]
	push	es
	call	far ptr HANDLE_ADDRESS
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
sub_C0F9B_1D8A:	mov	di, INCLUDE_NAME_PART
@@1:	mov	al, byte ptr [bx]
	mov	byte ptr [di], al
	inc	bx
	inc	di
	and	al, al
	jne	@@1
	ret
; SOURCE_INIT: the source reader set up for an assembly (from ASSEMBLE_INIT, before the first
; pass): no source current, no source records, buffered or open files; OPEN_FILES_LEFT the spare
; DOS handles less 2; SOURCE_PARAS_LEFT a quarter of HEAP_USED (at most 1200h paragraphs);
; SOURCE_READ_SIZE the bytes read into a buffer at a time (from that, at most 0FF1h paragraphs,
; less the 6-byte header).
SOURCE_INIT:	xor	ax, ax
	mov	word ptr ds:[SOURCE_STATE], ax
	mov	word ptr ds:[SOURCE_LIST_HEAD], ax
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax
	mov	byte ptr ds:[V_580E], al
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
	call	sub_C0F9B_2B68
	retf
; BEGIN_SOURCE_FILE: begin reading the source file named at BX, the main file or an INCLUDE
; (DIR_INCLUDE), at once: it becomes the current source (READ_SOURCE_SEGMENT), the source being
; read so far its parent, whose place is kept to return to (PARENT_SOURCE_PLACE); positioned at
; line 0. In a later pass the record the earlier pass made at this place (FIND_EARLIER_SOURCE:
; same parent and parent line) is used again; else a new record (kind 0) is made and the file's
; time given to FAR_NOTE_DEPENDENCY (fatal code 5 when the time cannot be read), whose result is
; kept at SRC_FILE_INDEX (XREF_SOURCE_RECORD later puts the file's number there). AX = its record.
SET_PCNT_WIDTH:	call	FIND_EARLIER_SOURCE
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
	mov	bx, word ptr es:[SRC_HANDLE]
	call	far ptr FILE_GET_TIME
	jb	@@3
	mov	bx, cx
	mov	ax, word ptr es:[SRC_NAME]
	mov	cl, byte ptr es:[SRC_NAME_LENGTH]
	dec	cl
	push	es
	call	far ptr FAR_NOTE_DEPENDENCY
	pop	es
	mov	word ptr es:[SRC_FILE_INDEX], ax
@@2:	mov	ax, es
	retf
@@3:	mov	byte ptr ds:[FATAL_ERROR_CODE], 5
	stc
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
sub_C0F9B_1E6B:	mov	word ptr ds:[V_57EE], di
	mov	word ptr ds:[V_57F0], es
	mov	word ptr ds:[V_57F2], cx
	mov	di, V_57EA
	push	ss
	pop	es
	call	sub_C0F9B_2B6F
	mov	word ptr ds:[V_57E6], 1
	mov	word ptr ds:[V_57E8], 0
	mov	word ptr ds:[V_57EC], 0
	call	sub_C0F9B_25AE
	mov	word ptr ds:[V_57F4], 0
	mov	word ptr ds:[V_57F6], V_57F4
	mov	word ptr ds:[V_57F8], ss
	retf
sub_C0F9B_1EA5:	mov	si, bx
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
	les	di, dword ptr ds:[V_57F6]
	mov	word ptr es:[di], ax
	mov	es, ax
	mov	word ptr ds:[V_57F8], es
	mov	word ptr ds:[V_57F6], 0
	mov	word ptr es:[0], 0
	pop	word ptr es:[4]
	pop	word ptr es:[2]
	retf
sub_C0F9B_1EE0:	mov	si, di
	mov	word ptr ds:[V_5C10], es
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
	mov	ds, word ptr ds:[V_5C10]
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
@@3:	add	word ptr es:[TBLK_END], cx
	dec	cx
	shr	cx, 1
	mov	ds, word ptr ds:[V_5C10]
	rep movsw
	rcl	cx, 1
	rep movsb
	push	ss
	pop	ds
	mov	al, LF
	stosb
	retf
sub_C0F9B_1F42:	call	sub_C0F9B_2BBB
	retf
sub_C0F9B_1F46:	call	sub_C0F9B_1F8D
	call	sub_C0F9B_1F9F
	retf
sub_C0F9B_1F4D:	call	sub_C0F9B_1F92
	call	sub_C0F9B_1F9F
	retf
sub_C0F9B_1F54:	call	sub_C0F9B_1F87
	call	sub_C0F9B_1F9F
	retf
sub_C0F9B_1F5B:	call	sub_C0F9B_1F6E
	call	sub_C0F9B_1F9F
	retf
sub_C0F9B_1F62:	call	sub_C0F9B_1F8D
	or	byte ptr ds:[V_57FE], 40h
	call	sub_C0F9B_1F9F
	retf
sub_C0F9B_1F6E:	jcxz	@@1
	mov	ax, cx
	call	far ptr ALLOC_HANDLE
	push	cx
	rep movsb
	pop	cx
@@1:	mov	word ptr ds:[V_57FA], ax
	mov	word ptr ds:[V_57FC], cx
	mov	byte ptr ds:[V_57FE], 2
	ret
sub_C0F9B_1F87:	mov	byte ptr ds:[V_57FE], 1
	ret
sub_C0F9B_1F8D:	mov	ax, 1
	xor	dx, dx
sub_C0F9B_1F92:	mov	byte ptr ds:[V_57FE], 0
	mov	word ptr ds:[V_57E6], ax
	mov	word ptr ds:[V_57E8], dx
	ret
sub_C0F9B_1F9F:	call	TEXT_QUEUE_TRIM
	call	FIND_EARLIER_SOURCE
	jb	@@1
	mov	word ptr ds:[SOURCE_STATE], cx
	mov	word ptr ds:[SOURCE_LIST_TAIL], cx
	mov	word ptr es:[SRC_LINE], 0
	jmp	short @@2
; START_QUEUED_TEXT: begin assembling the queued lines.
@@1:	mov	ax, word ptr ds:[V_57F2]
	mov	cx, ax
	inc	ax
	mov	dx, ax
	call	far ptr ALLOC_HANDLE
	push	ds
	lds	si, dword ptr ds:[V_57EE]
	rep movsb
	pop	ds
	mov	byte ptr es:[di], 0
	mov	di, ax
	mov	bp, 2
	call	ALLOC_SOURCE_RECORD
	mov	bl, 80h
	call	INIT_SOURCE_RECORD
	mov	word ptr ds:[SOURCE_STATE], dx
@@2:	mov	al, byte ptr ds:[COND_DEPTH]
	mov	byte ptr es:[14h], al
	mov	al, byte ptr ds:[COND_TRUE_LEVEL]
	mov	byte ptr es:[15h], al
	mov	ax, word ptr ds:[V_57EA]
	mov	word ptr es:[16h], ax
	mov	ax, word ptr ds:[V_57EC]
	mov	word ptr es:[0Ch], ax
	mov	bl, byte ptr ds:[V_57FE]
	or	byte ptr es:[3], bl
	and	bl, 3Fh
	xor	bh, bh
	shl	bx, 1
	jmp	word ptr [bx+V_0A14]
R_C0F9B_2011:	mov	ax, word ptr ds:[V_57E6]
	mov	word ptr es:[18h], ax
	mov	ax, word ptr ds:[V_57E8]
	mov	word ptr es:[1Ah], ax
	jmp	short sub_C0F9B_2038
R_C0F9B_2021:	mov	ax, word ptr ds:[V_57FA]
	mov	word ptr es:[18h], ax
	mov	ax, word ptr ds:[V_57FC]
	mov	word ptr es:[1Ah], ax
	jmp	short sub_C0F9B_2038
R_C0F9B_2031:	mov	ax, word ptr ds:[V_57F4]
	mov	word ptr es:[18h], ax
sub_C0F9B_2038:	mov	bl, byte ptr es:[3]
	and	bl, 3Fh
	xor	bh, bh
	shl	bx, 1
	jmp	word ptr [bx+V_0A1A]
R_C0F9B_2048:	mov	ax, word ptr es:[18h]
	and	ax, ax
	je	L_C0F9B_20BA
	push	es
	mov	es, ax
	mov	ax, word ptr es:[2]
	mov	cx, word ptr es:[4]
	pop	es
	push	es
	mov	dx, word ptr es:[16h]
	call	sub_C0F9B_2C1B
	pop	es
	push	es
	mov	ax, word ptr es:[18h]
	mov	es, ax
	mov	dx, word ptr es:[0]
	pop	es
	mov	word ptr es:[18h], dx
	mov	dx, 1
	call	far ptr FREE_BLOCK
	jmp	short L_C0F9B_20AB
R_C0F9B_2082:	push	es
	mov	ax, word ptr es:[18h]
	mov	cx, word ptr es:[1Ah]
	and	cx, cx
	je	@@1
	call	far ptr HANDLE_ADDRESS
	call	far ptr sub_CODE0_3303
	or	ax, dx
@@1:	pop	es
	je	L_C0F9B_20BA
	jmp	short L_C0F9B_20AB
R_C0F9B_20A0:	mov	ax, word ptr es:[18h]
	or	ax, word ptr es:[1Ah]
	je	L_C0F9B_20BA
L_C0F9B_20AB:	mov	dx, word ptr es:[16h]
	push	es
	call	sub_C0F9B_2C2C
	pop	es
	call	SOURCE_RESET_BUFFER
	clc
	ret
L_C0F9B_20BA:	call	sub_C0F9B_245D
	stc
	ret
sub_C0F9B_20BF:	mov	word ptr ds:[V_57EE], di
	mov	word ptr ds:[V_57F0], es
	mov	word ptr ds:[V_57F2], cx
	mov	es, word ptr ds:[SOURCE_STATE]
	test	byte ptr es:[3], 80h
	je	@@8
	call	SOURCE_RESET_BUFFER
	mov	di, V_580F
	mov	cx, 400h
@@1:	push	di
	push	cx
	mov	es, word ptr ds:[SOURCE_STATE]
	call	sub_C0F9B_24C7
	pop	cx
	pop	di
	jb	@@7
	mov	si, di
	mov	bx, CHAR_CLASSES
@@2:	lodsb
	xlatb
	test	al, 2
	jne	@@2
	dec	si
	lodsb
	cmp	al, 3Ah
	jne	@@1
@@3:	lodsb
	xlatb
	test	al, 2
	jne	@@3
	test	al, 80h
	je	@@1
	dec	si
	push	di
	push	cx
	les	di, dword ptr ds:[V_57EE]
	mov	cx, word ptr ds:[V_57F2]
	testflag	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@5
@@4:	lodsb
	mov	ah, al
	xlatb
	and	al, 20h
	sub	ah, al
	mov	al, byte ptr es:[di]
	inc	di
	cmp	ah, al
	loope	@@4
	jmp	short @@6
@@5:	repe cmpsb
@@6:	pop	cx
	pop	di
	jne	@@1
	lodsb
	xlatb
	test	al, 1
	je	@@1
	mov	es, word ptr ds:[SOURCE_STATE]
	mov	al, byte ptr es:[14h]
	mov	byte ptr ds:[COND_DEPTH], al
	mov	al, byte ptr es:[15h]
	mov	byte ptr ds:[COND_TRUE_LEVEL], al
	retf
@@7:	mov	cx, E_MACRO_TAG_NOT_FOUND
	jmp	ERROR_REPORT_FAR
@@8:	mov	cx, E_ONLY_IN_MACRO
	jmp	ERROR_REPORT_FAR
; END_MACRO_SOURCE: EXITM: the current text source (a macro expansion) ended: the conditional
; state saved by PUSH_SOURCE restored (COND_DEPTH, COND_TRUE_LEVEL), its blocks freed and its
; parent made current; in a file, error E_ONLY_IN_MACRO "Can't use this outside macro".
END_MACRO_SOURCE:	mov	es, word ptr ds:[READ_SOURCE_SEGMENT]
	test	byte ptr es:[SRC_KIND], SRCF_TEXT_IN_MEMORY
	je	@@1
	mov	al, byte ptr es:[14h]
	mov	byte ptr ds:[COND_DEPTH], al
	mov	al, byte ptr es:[SRC_FILE_INDEX_HIGH]
	mov	byte ptr ds:[COND_TRUE_LEVEL], al
	call	sub_C0F9B_245D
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
	call	far ptr FREE_BLOCK
	clc
	retf
@@1:	call	FREE_KEPT_OPERANDS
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
	jmp	HANDLE_ADDRESS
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
	call	sub_C0F9B_282F
@@1:	pop	cx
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
	call	SOURCE_SEEK_LINE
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
READ_LINE:	inc	byte ptr ds:[V_580E]
	jne	@@1
	push	es
	push	cx
	push	di
	call	far ptr sub_C1459_0085
	pop	di
	pop	cx
	pop	es
@@1:	test	byte ptr es:[3], 80h
	je	L_C0F9B_23E7
	push	cx
	push	di
L_C0F9B_237D:	mov	di, V_580F
	mov	cx, 400h
	push	di
	call	sub_C0F9B_24C7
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
	cmp	al, 3Ah
	jne	@@3
@@2:	lodsb
	xlatb
	test	al, 2
	jne	@@2
	test	al, 80h
	je	@@3
	pop	si
	jmp	L_C0F9B_237D
@@3:	pop	si
	pop	di
	pop	cx
	push	di
	test	byte ptr es:[3], 40h
	jne	@@4
	mov	dx, word ptr es:[16h]
	call	sub_C0F9B_29EE
	pop	dx
	jmp	short L_C0F9B_23EE
@@4:	call	sub_C0F9B_29FE
	pop	dx
	jmp	short L_C0F9B_23EE
@@5:	mov	bl, byte ptr es:[3]
	and	bl, 3Fh
	xor	bh, bh
	shl	bx, 1
	jmp	word ptr [bx+V_0A20]
R_C0F9B_23D4:	sub	word ptr es:[18h], 1
	sbb	word ptr es:[1Ah], 0
R_C0F9B_23E0:	call	sub_C0F9B_2038
	jb	L_C0F9B_244E
	jmp	L_C0F9B_237D
L_C0F9B_23E7:	push	di
	call	sub_C0F9B_24C7
	pop	dx
	jb	L_C0F9B_2413
L_C0F9B_23EE:	cmp	word ptr [di-3], 0D5Ch
	je	@@3
	cmp	byte ptr [di-2], 5Ch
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
L_C0F9B_2413:	push	cx
	push	di
	call	UNLINK_SOURCE_BLOCK
	mov	cx, word ptr ds:[BUFFERED_SOURCE_HEAD]
	mov	dx, es
	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], dx
	mov	word ptr es:[SRC_BUFFERED_PREV], cx
	mov	word ptr es:[SRC_BUFFERED_NEXT], 0
	jcxz	@@1
	push	ds
	mov	ds, cx
	mov	word ptr ds:[SRC_BUFFERED_NEXT], dx
	pop	ds
	jmp	short @@2
@@1:	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx
@@2:	mov	ax, word ptr es:[8]
	or	ax, ax
	je	L_C0F9B_2452
	mov	word ptr ds:[SOURCE_STATE], ax
	mov	es, ax
	call	sub_C0F9B_282F
L_C0F9B_244E:	pop	di
	pop	cx
	stc
	ret
L_C0F9B_2452:	call	far ptr FAR_CHECK_OPEN_BLOCKS
	mov	cx, E_UNEXPECTED_END_OF_FILE+ERRF_FATAL
	jmp	ERROR_REPORT_FAR
sub_C0F9B_245D:	call	FREE_SOURCE_BLOCKS
	push	es
	mov	di, 16h
	call	sub_C0F9B_2B96
	pop	es
	mov	bl, byte ptr es:[3]
	and	bl, 3Fh
	xor	bh, bh
	shl	bx, 1
	jmp	word ptr [bx+V_0A26]
R_C0F9B_2478:	mov	dx, word ptr es:[1Ah]
	and	dx, dx
	je	R_C0F9B_24BB
	mov	ax, word ptr es:[18h]
	push	es
	call	far ptr FREE_HANDLE
	pop	es
	jmp	short R_C0F9B_24BB
R_C0F9B_248D:	mov	ax, word ptr es:[18h]
	push	es
@@1:	and	ax, ax
	je	@@3
	mov	es, ax
	push	word ptr es:[0]
	mov	dx, word ptr es:[4]
	and	dx, dx
	je	@@2
	push	ax
	mov	ax, word ptr es:[2]
	call	far ptr FREE_HANDLE
	pop	ax
@@2:	mov	dx, 1
	call	far ptr FREE_BLOCK
	pop	ax
	jmp	@@1
@@3:	pop	es
R_C0F9B_24BB:	mov	ax, word ptr es:[8]
	mov	word ptr ds:[SOURCE_STATE], ax
	mov	es, ax
	jmp	sub_C0F9B_282F
; READ_LINE: the next line of the source context ES into DI (CX at most), its line feed made a
; carriage return, reading the next block of the file when needed. In MASM51 mode (MODEF_NOMASM51
; clear) a line ending in "\" is joined to the next; a longer line gives "Line too long -
; truncating" (E_LINE_TOO_LONG). At the end of a nested source (an included file, a macro) carry is
; set and its parent resumed at its place; at the end of the outermost one, "Unexpected end of file
; encountered" (E_UNEXPECTED_END_OF_FILE).
sub_C0F9B_24C7:	mov	ax, word ptr es:[SRC_BUFFER]
	and	ax, ax
	je	@@4
	mov	si, word ptr es:[SRC_BUFFER_POS]
	mov	ds, ax
	push	ss
	pop	es
	add	si, 6
@@1:	mov	bx, word ptr ds:[TBLK_END]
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
	sub	si, 6
	mov	ax, ds
	push	ss
	pop	ds
	mov	es, word ptr ds:[READ_SOURCE_SEGMENT]
	mov	word ptr es:[SRC_BUFFER], ax
	mov	word ptr es:[SRC_BUFFER_POS], si
	inc	word ptr es:[SRC_LINE]
	clc
	ret
@@4:	push	cx
	push	di
	call	SOURCE_NEXT_BLOCK
	pop	di
	pop	cx
	jae	sub_C0F9B_24C7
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
	mov	es, word ptr ds:[SOURCE_STATE]
	stc
	ret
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
	mov	es, word ptr ds:[SOURCE_STATE]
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
sub_C0F9B_25AE:	mov	word ptr ds:[TEXT_QUEUE_SEG], 0
	mov	word ptr ds:[TEXT_QUEUE_PTR], V_57EC
	mov	word ptr ds:[V_5804], ss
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
	call	far ptr FREE_BLOCK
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
	call	far ptr FREE_BLOCK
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
	call	far ptr HANDLE_ADDRESS
	push	ds
	push	es
	pop	ds
	mov	dx, di
	mov	al, 0
	call	far ptr DOS_OPEN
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
	call	far ptr DOS_CLOSE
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
SOURCE_SEEK_LINE:	mov	word ptr es:[0Ah], ax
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
sub_C0F9B_282F:	test	byte ptr es:[3], 0C0h
	jne	@@1
	cmp	word ptr es:[0Ch], 0
	je	L_C0F9B_287A
@@1:	ret
SOURCE_NEXT_BLOCK:	test	byte ptr es:[SRC_KIND], SRCF_TEXT_IN_MEMORY+SRCF_END_READ
	jne	@@1
	mov	dx, word ptr es:[SRC_FILE_POS]
	mov	cx, word ptr es:[SRC_FILE_POS+2]
	add	dx, word ptr es:[SRC_BUFFER_POS]
	adc	cx, 0
	call	sub_C0F9B_2861
	clc
	ret
@@1:	stc
	ret
sub_C0F9B_2861:	cmp	word ptr es:[SRC_BLOCKS], 0
	je	SOURCE_REOPEN
SOURCE_REOPEN_AT:	push	cx
	push	dx
	call	RELEASE_SOURCE_BUFFER
	pop	dx
	pop	cx
SOURCE_REOPEN:	mov	word ptr es:[SRC_FILE_POS], dx
	mov	word ptr es:[SRC_FILE_POS+2], cx
L_C0F9B_287A:	call	TEXT_QUEUE_RESET
	call	OPEN_SOURCE_FILE
	xor	al, al
	mov	bx, word ptr es:[SRC_HANDLE]
	mov	dx, word ptr es:[SRC_FILE_POS]
	mov	cx, word ptr es:[SRC_FILE_POS+2]
	call	far ptr DOS_SEEK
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
@@1:	call	far ptr DOS_READ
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
sub_C0F9B_29EE:	mov	word ptr ds:[V_5C12], dx
	mov	ax, offset R_C0F9B_29F7
	jmp	short L_C0F9B_2A08
R_C0F9B_29F7:	mov	dx, word ptr ds:[V_5C12]
	jmp	L_C0F9B_2C8E
sub_C0F9B_29FE:	mov	ax, offset R_C0F9B_2A03
	jmp	short L_C0F9B_2A08
R_C0F9B_2A03:	call	far ptr sub_C0F9B_1949
	ret
L_C0F9B_2A08:	push	es
	push	ss
	pop	es
	mov	word ptr ds:[V_5C14], di
	mov	word ptr ds:[V_5C16], ax
	mov	byte ptr ds:[V_5C1E], 0
	mov	bx, CHAR_CLASSES
L_C0F9B_2A1A:	lodsb
L_C0F9B_2A1B:	jcxz	L_C0F9B_2A88
	dec	cx
	stosb
	xlatb
	test	al, 2
	jne	L_C0F9B_2A1A
	dec	di
	inc	cx
	test	al, 80h
	jne	@@6
	test	al, 40h
	jne	L_C0F9B_2A8E
	test	al, 10h
	jne	@@3
	test	al, 4
	jne	@@5
	test	al, 1
	jne	L_C0F9B_2AB9
@@1:	inc	di
	dec	cx
	jmp	L_C0F9B_2A1A
@@2:	lodsb
	cmp	al, '&'
	jne	L_C0F9B_2A1B
	jcxz	L_C0F9B_2A88
	dec	cx
	stosb
	jmp	@@2
@@3:	dec	si
@@4:	lodsb
	cmp	al, '&'
	je	L_C0F9B_2A1B
	jcxz	L_C0F9B_2A88
	dec	cx
	stosb
	xlatb
	test	al, 90h
	jne	@@4
	dec	si
	dec	di
	inc	cx
	jmp	L_C0F9B_2A1A
@@5:	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
@@6:	cmp	byte ptr [si-1], '&'
	je	@@2
	dec	si
	push	di
	call	sub_C0F9B_2B10
	pop	ax
	jb	L_C0F9B_2A1A
	mov	di, ax
	call	sub_C0F9B_2B4B
	jmp	L_C0F9B_2A1A
L_C0F9B_2A79:	mov	al, CR
L_C0F9B_2A7B:	jcxz	L_C0F9B_2A88
	dec	cx
	stosb
	cmp	byte ptr ds:[V_5C1E], 0
	jne	L_C0F9B_2A88
	pop	es
	ret
L_C0F9B_2A88:	mov	cx, E_LINE_TOO_LONG+ERRF_FATAL
	jmp	ERROR_REPORT_FAR
L_C0F9B_2A8E:	dec	si
	lodsb
	jcxz	L_C0F9B_2A88
	dec	cx
	stosb
	mov	ah, al
@@1:	lodsb
	cmp	al, CR
	je	L_C0F9B_2A7B
	jcxz	L_C0F9B_2A88
	dec	cx
	stosb
	cmp	al, '&'
	je	@@2
	cmp	al, ah
	jne	@@1
	lodsb
	cmp	al, ah
	jne	L_C0F9B_2ACF
	jcxz	L_C0F9B_2A88
	dec	cx
	stosb
	jmp	@@1
@@2:	push	ax
	call	sub_C0F9B_2AE4
	pop	ax
	jmp	@@1
L_C0F9B_2AB9:	dec	si
	lodsb
	cmp	al, CR
	je	L_C0F9B_2A7B
	jcxz	L_C0F9B_2A88
	dec	cx
	stosb
	lodsb
	cmp	al, 3Bh
	je	L_C0F9B_2A79
	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	L_C0F9B_2AD2
L_C0F9B_2ACF:	jmp	L_C0F9B_2A1B
L_C0F9B_2AD2:	cmp	al, 0Dh
	je	L_C0F9B_2A7B
	jcxz	L_C0F9B_2A88
	dec	cx
	stosb
	cmp	al, 26h
	jne	@@1
	call	sub_C0F9B_2AE4
@@1:	lodsb
	jmp	L_C0F9B_2AD2
sub_C0F9B_2AE4:	mov	al, byte ptr [si]
	xlatb
	test	al, 80h
	je	@@2
	push	di
	call	sub_C0F9B_2B10
	pop	dx
	jb	@@2
	mov	di, dx
	cmp	di, word ptr ds:[V_5C14]
	je	@@1
	cmp	byte ptr es:[di-1], 26h
	jne	@@1
	dec	di
	inc	cx
@@1:	call	sub_C0F9B_2B4B
	cmp	byte ptr [si], 26h
	jne	@@2
	inc	si
@@2:	ret
L_C0F9B_2B0D:	jmp	L_C0F9B_2A88
sub_C0F9B_2B10:	mov	bp, di
	jcxz	L_C0F9B_2B0D
	dec	cx
	movsb
@@1:	lodsb
	cmp	al, 26h
	je	@@2
	jcxz	L_C0F9B_2B0D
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
	call	word ptr ds:[V_5C16]
	mov	word ptr ds:[V_5C18], di
	mov	word ptr ds:[V_5C1A], es
	mov	word ptr ds:[V_5C1C], cx
	mov	bx, CHAR_CLASSES
	pop	cx
	pop	di
	pop	es
	pop	si
	pop	ds
	ret
sub_C0F9B_2B4B:	sub	cx, word ptr ds:[V_5C1C]
	jb	L_C0F9B_2B0D
	push	ds
	push	si
	push	cx
	mov	cx, word ptr ds:[V_5C1C]
	lds	si, dword ptr ds:[V_5C18]
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	cx
	pop	si
	pop	ds
	ret
sub_C0F9B_2B68:	mov	word ptr ds:[V_5C22], 0
	ret
sub_C0F9B_2B6F:	mov	word ptr ds:[V_5C24], di
	mov	word ptr ds:[V_5C26], es
	mov	word ptr es:[di], 0
	ret
; FREE_KEPT_OPERANDS: give back the unused paragraphs of the kept-operand pool (KEPT_OPERAND_NEXT,
; KEPT_OPERAND_LEFT: the operands STORE_VALUE keeps in symbol values), so the next STORE_VALUE
; starts a new block; carry clear when something was freed, set when nothing was left.
FREE_KEPT_OPERANDS:	mov	dx, word ptr ds:[V_5C22]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[V_5C22], 0
	mov	ax, word ptr ds:[V_5C20]
	call	far ptr FREE_BLOCK
	clc
	ret
@@1:	stc
	ret
sub_C0F9B_2B96:	push	es
	push	di
	mov	ax, word ptr es:[di]
@@1:	and	ax, ax
	je	@@2
	mov	es, ax
	push	ax
	call	sub_C0F9B_2D08
	pop	ax
	push	word ptr es:[0]
	mov	dx, 1
	call	far ptr FREE_BLOCK
	pop	ax
	jmp	@@1
@@2:	pop	di
	pop	es
	mov	word ptr es:[di], ax
	ret
sub_C0F9B_2BBB:	jcxz	@@1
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
	mov	es, ax
	call	far ptr FAR_FOR_EACH_SYMBOL
	push	es
	push	di
	push	cx
	call	sub_C0F9B_2CE2
	mov	es, ax
	pop	word ptr es:[6]
	pop	word ptr es:[2]
	pop	word ptr es:[4]
	pop	word ptr es:[0Ah]
	pop	word ptr es:[8]
	mov	byte ptr es:[0Ch], dl
	mov	word ptr es:[0], 0
	mov	bx, es
	push	es
	les	di, dword ptr ds:[V_5C24]
	mov	word ptr es:[di], ax
	mov	word ptr ds:[V_5C26], bx
	mov	word ptr ds:[V_5C24], 0
	pop	es
	ret
sub_C0F9B_2C1B:	push	ax
	mov	es, dx
	call	sub_C0F9B_2D08
	pop	word ptr es:[8]
	mov	word ptr es:[0Ah], cx
	ret
sub_C0F9B_2C2C:	mov	ax, dx
@@1:	and	ax, ax
	je	@@4
	mov	es, ax
	test	byte ptr es:[0Ch], 8
	je	@@3
	call	sub_C0F9B_2D08
	mov	ax, 3F3Fh
	push	es
	testflag	word ptr ds:[MODE_FLAGS], MODEF_LOCALS
	je	@@2
	cmp	word ptr es:[6], 1
	jbe	@@2
	les	di, dword ptr es:[2]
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
	mov	ax, word ptr ds:[V_6DEC]
	call	far ptr FAR_WRITE_OPERAND_TEXT
	inc	word ptr ds:[V_6DEC]
	pop	es
	mov	word ptr es:[8], bx
	mov	word ptr es:[0Ah], 6
@@3:	mov	ax, word ptr es:[0]
	jmp	@@1
@@4:	ret
L_C0F9B_2C8E:	xchg	cx, dx
@@1:	jcxz	@@8
	mov	es, cx
	cmp	dl, byte ptr es:[6]
	je	@@3
@@2:	mov	cx, word ptr es:[0]
	jmp	@@1
@@3:	push	cx
	push	si
	push	es
	mov	cx, dx
	les	di, dword ptr es:[2]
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
@@6:	pop	es
	pop	si
	pop	cx
	jne	@@2
	mov	cx, word ptr es:[0Ah]
	jcxz	@@7
	mov	ax, word ptr es:[8]
	call	far ptr HANDLE_ADDRESS
@@7:	clc
	ret
@@8:	stc
	ret
sub_C0F9B_2CE2:	cmp	word ptr ds:[V_5C22], 1
	jae	@@1
	mov	ax, 1
	mov	cx, 200h
	call	far ptr ALLOC_BLOCK
	mov	word ptr ds:[V_5C22], cx
	mov	word ptr ds:[V_5C20], ax
@@1:	mov	ax, word ptr ds:[V_5C20]
	add	word ptr ds:[V_5C20], 1
	sub	word ptr ds:[V_5C22], 1
	ret
sub_C0F9B_2D08:	mov	dx, word ptr es:[0Ah]
	and	dx, dx
	je	@@1
	mov	ax, word ptr es:[8]
	mov	word ptr es:[0Ah], 0
	call	far ptr FREE_HANDLE
@@1:	ret
C0F9B	ends
	end
