; IDEHOST.ASM: the linker's side towards the IDE, in place of the command line, the files of DOS and the messages on the screen.
; Only in the IDE.
;
; The IDE calls STARTLINKER (CALLLINK.C). Its functions run with DS and SS = DGROUP: OUTCALL.
	include	LINKER.INC

CODE_BEGIN
; FAIL_OUT_OF_MEMORY: the heap's hook. _REPORT_FATAL shows "Out of memory" and does not come back: it jumps to COMPILE_JMPBUF.
; match: DS is the program's DGROUP here, so the restored DS comes from ds:, not ss: as after OUTCALL.
FAIL_OUT_OF_MEMORY:	xor	ax, ax
	mov	word ptr ss:LINKMODULE, ax
	mov	word ptr ss:LINKMODULE+2, ax
	xor	si, si
	push	si
	mov	ax, M_OUT_OF_MEMORY
	push	ax
	mov	ss:COMPILER_USE, 0
	push	ss
	pop	ds
	xchg	bp, word ptr ss:IDE_BP
	call	far ptr	_REPORT_FATAL
	xchg	bp, word ptr ss:IDE_BP
	mov	ds, word ptr ds:LINKER_TABLES_SEGMENT
	ret
; INT_21: DOS, with BX kept. (Nothing calls it.)
INT_21:	push	bx
	int	21h
	pop	bx
	ret
; MAKE_FILE: create the file at (word at ES:BX):DX; AX = its handle. With too many files open, the file cache gives one back
; (CLOSE_CACHED_FILES) and it tries again; else "Unable to open file".
MAKE_FILE:	push	cx
@@1:	push	bp
	push	es
	push	ax
	push	bx
	push	dx
	les	bx, ds:[DATA_SEGMENT_PTR]
	push	es
	push	bx
	push	dx
	mov	ax, 3
	push	ax
	OUTCALL	IDE_CREAT
	pop	dx
	pop	bx
	pop	cx
	pop	es
	pop	bp
	cmp	ax, 0FFFFh
	je	@@2
	pop	cx
	ret
@@2:	cmp	word ptr ss:RTL_ERRNO, 4
	jne	@@3
	push	bx
	push	cx
	push	dx
	push	es
	push	ds
	mov	ds, TABLES_SEGMENT
	call	CLOSE_CACHED_FILES
	pop	ds
	pop	es
	pop	dx
	pop	ax
	pop	bx
	jae	@@1
@@3:	pop	cx
	les	bx, ds:[DATA_SEGMENT_PTR]
	mov	ds, word ptr es:[bx]
	mov	si, dx
	mov	es, TABLES_SEGMENT
	mov	di, MESSAGE_NAME_1
@@4:	lodsb
	or	al, al
	je	@@5
	stosb
	jmp	@@4
@@5:	xor	al, al
	stosb
	push	es
	mov	ax, MESSAGE_NAME_1
	push	ax
	mov	cx, 4
	push	cx
	mov	ax, M_CANT_OPEN_FILE
	push	ax
	call	FATAL
; OPEN_INPUT: the same for a file that exists; AL = the mode.
OPEN_INPUT:	push	cx
@@1:	push	bp
	push	es
	push	ax
	push	bx
	push	dx
	push	es
	push	bx
	push	dx
	mov	ah, 0
	push	ax
	OUTCALL	IDE_OPEN
	pop	dx
	pop	bx
	pop	cx
	pop	es
	pop	bp
	cmp	ax, 0FFFFh
	je	@@2
	pop	cx
	ret
@@2:	cmp	word ptr ss:RTL_ERRNO, 4
	jne	@@3
	push	bx
	push	cx
	push	dx
	push	es
	push	ds
	mov	ds, TABLES_SEGMENT
	call	CLOSE_CACHED_FILES
	pop	ds
	pop	es
	pop	dx
	pop	ax
	pop	bx
	jae	@@1
@@3:	pop	cx
	mov	ds, word ptr es:[bx]
	mov	si, dx
	mov	es, TABLES_SEGMENT
	mov	di, MESSAGE_NAME_1
@@4:	lodsb
	or	al, al
	je	@@5
	stosb
	jmp	@@4
@@5:	xor	al, al
	stosb
	push	es
	mov	ax, MESSAGE_NAME_1
	push	ax
	mov	cx, 4
	push	cx
	mov	ax, M_CANT_OPEN_FILE
	push	ax
	call	FATAL
; SEEK_FILE: move the pointer of file BX to CX:DX, from the start (AL = 0), here (1) or the end (2). DX:AX = the new place.
SEEK_FILE:	push	bx
	push	cx
	push	dx
	xor	ah, ah
	push	ax
	OUTCALL	RTL_LSEEK
	ret
; DOS_CALL: read CX bytes of file BX to DX in the tables. The IDE gets a far pointer to the segment, not the segment itself,
; because the tables could move.
DOS_CALL:	push	bx
	push	ss
	mov	ax, offset LINKER_TABLES_SEGMENT
	push	ax
	push	dx
	push	cx
	OUTCALL	IDE_READ
	ret
; FILE_WRITE: write CX bytes at DX in the tables to file BX; "Write failed, disk full?", when not all were written.
FILE_WRITE:	push	cx
	push	bx
	push	ss
	mov	ax, offset LINKER_TABLES_SEGMENT
	push	ax
	push	dx
	push	cx
	OUTCALL	IDE_WRITE
	pop	cx
	cmp	ax, cx
	jne	@@1
	ret
@@1:	xor	cx, cx
	push	cx
	mov	ax, M_WRITE_FAILED
	push	ax
	call	FATAL
; CLEAR_TABLES: fill the 0A000h bytes of the tables with 0FFh. (TLINK.EXE does it in its own CLEAR_TABLES.)
CLEAR_TABLES:	xor	ax, ax
	mov	di, ax
	dec	ax
	mov	cx, 5000h
	mov	es, TABLES_SEGMENT
	rep	stosw
	ret
; LEAVE_LINKER: back to the caller of LINK_FILES from any depth, AX = the result.
LEAVE_LINKER:	mov	ds, TABLES_SEGMENT
	mov	sp, word ptr ds:[LINK_FILES_SP]
	pop	ds
	pop	bp
	ret
; CLOSE_ALL_FILES: the files of the cache but for the input file, and the four others.
CLOSE_ALL_FILES:	mov	cx, word ptr ds:[FILE_COUNT]
	jcxz	@@3
	push	ds
	pop	es
	mov	si, word ptr ds:[FILE_TABLE]
@@1:	mov	bx, word ptr [si]
	and	bx, bx
	je	@@2
	cmp	bx, word ptr es:[INPUT_FILE_HANDLE]
	je	@@2
	push	si
	push	ds
	push	cx
	push	bx
	OUTCALL	IDE_CLOSE
	pop	cx
	pop	ds
	pop	si
@@2:	add	si, FILE_ENTRY_SIZE
	loop	@@1
	push	es
	pop	ds
@@3:	mov	bx, word ptr ds:[RESPONSE_FILE_HANDLE]
	cmp	bx, 0FFFFh
	je	@@4
	push	bx
	OUTCALL	IDE_CLOSE
	mov	word ptr ds:[RESPONSE_FILE_HANDLE], 0FFFFh
@@4:	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]
	cmp	bx, 0FFFFh
	je	@@5
	push	bx
	OUTCALL	IDE_CLOSE
	mov	word ptr ds:[OUTPUT_FILE_HANDLE], 0FFFFh
@@5:	mov	bx, word ptr ds:[MAP_FILE_HANDLE]
	cmp	bx, 0FFFFh
	je	@@6
	push	bx
	OUTCALL	IDE_CLOSE
	mov	word ptr ds:[MAP_FILE_HANDLE], 0FFFFh
@@6:	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]
	cmp	bx, 0FFFFh
	je	@@7
	push	bx
	OUTCALL	IDE_CLOSE
	mov	word ptr ds:[INPUT_FILE_HANDLE], 0FFFFh
@@7:	ret
; FINISH_LINK: close the files; AX = FFFFh or EXIT_CODE 1: the output is not good, delete it. Then LEAVE_LINKER.
FINISH_LINK:	push	ax
	call	CLOSE_ALL_FILES
	pop	ax
	cmp	ax, 0FFFFh
	je	@@1
	cmp	byte ptr ds:[EXIT_CODE], 1
	jne	@@2
@@1:	call	DELETE_OUTPUT
@@2:	call	LEAVE_LINKER
	ret
; GET_OPTIONS: copy the parameters that the IDE has set (LINK_PARAMETERS in DGROUP) to the options, and make the four switches
; of the map from LP_MAP_KIND. AX = 0, or M_BAD_PARAM_VERSION when the version is not 3 ("Bad version number in parameter block").
GET_OPTIONS:	push	ds
	pop	es
	mov	ax, ss
	mov	ds, ax
	mov	si, offset LINK_PARAMETERS
	mov	di, LP_VERSION
	mov	cx, 2Bh
	rep	movsb
	push	es
	pop	ds
	cmp	word ptr ds:[LP_VERSION], 3
	jne	@@3
	mov	al, byte ptr ds:[LP_MAP_KIND]
	xor	bx, bx
	mov	cx, bx
	and	al, al
	je	@@1
	mov	ch, byte ptr ds:[MAP_LINE_NUMBERS]
	inc	bl
	dec	al
	je	@@1
	inc	bh
	dec	al
	je	@@1
	inc	cl
@@1:	mov	byte ptr ds:[MAP_FILE_WANTED], bl
	mov	byte ptr ds:[MAP_PUBLICS_WANTED], bh
	mov	byte ptr ds:[MAP_DETAILED_SEGMENTS], cl
	mov	byte ptr ds:[MAP_LINE_NUMBERS], ch
	xor	ax, ax
@@2:	ret
@@3:	mov	ax, M_BAD_PARAM_VERSION
	jmp	@@2
; BREAKLINK: (far) while the linker runs: message M_USER_BREAK, "User Break", and out of the linker.
BREAKLINK:	cmp	ds:COMPILER_USE, 2
	jne	@@1
	mov	word ptr ds:LINKMODULE, 0
	mov	word ptr ds:LINKMODULE+2, 0
	mov	word ptr ds:MESSAGE_FILE, 0
	mov	ax, M_USER_BREAK
	push	ax
	push	ss
	pop	ds
	xchg	bp, word ptr ss:IDE_BP
	call	far ptr	_REPORT_ERROR
	xchg	bp, word ptr ss:IDE_BP
	mov	ds, word ptr ds:LINKER_TABLES_SEGMENT
	add	sp, 2
	push	ss
	mov	bx, offset COMPILE_JMPBUF
	push	bx
	mov	ax, M_USER_BREAK
	push	ax
	OUTCALL	LONG_JUMP
@@1:	retf
; NOMEMORYINLINKER: (far) likewise "Out of memory"; gives back the memory first.
NOMEMORYINLINKER:	cmp	ds:COMPILER_USE, 2
	jne	@@1
	mov	ax, word ptr ss:TABLES_OWNER_TAG
	push	ax
	push	ss
	pop	ds
	xchg	bp, word ptr ss:IDE_BP
	call	far ptr	YOMFORGETJOB
	xchg	bp, word ptr ss:IDE_BP
	mov	ds, word ptr ds:LINKER_TABLES_SEGMENT
	mov	word ptr ss:LINKMODULE, 0
	mov	word ptr ss:LINKMODULE+2, 0
	mov	word ptr ss:MESSAGE_FILE, 0
	mov	ax, M_OUT_OF_MEMORY
	push	ax
	OUTCALL	_REPORT_ERROR
	add	sp, 2
	push	ss
	mov	bx, offset COMPILE_JMPBUF
	push	bx
	mov	ax, M_OUT_OF_MEMORY
	push	ax
	OUTCALL	LONG_JUMP
@@1:	retf
; STARTLINKER: (far) the linker for the IDE. AX = 0, or the message that stopped it. COMPILER_USE is 2 meanwhile. The memory
; that it takes has owner tags of its own, so that it can be given back whatever happens; _REPORT_FATAL and the two routines
; above come back through COMPILE_JMPBUF.
STARTLINKER:	push	bp
	mov	bp, sp
	mov	word ptr ss:IDE_BP, sp
	push	si
	push	di
	mov	word ptr ss:LINKMODULE, 0
	mov	word ptr ss:LINKMODULE+2, 0
	mov	ss:LINKLIMITNUMBER, M_TOO_MANY_MESSAGES
	mov	ss:COMPILER_USE, 2
	call	far ptr	BEGINLINKERMESSAGES
	call	far ptr	RESET_WARNINGS_TO_DEFAULT
	mov	ss:OUTPUT_STARTED, 0
	mov	bx, DGROUP
	push	bx
	mov	bx, offset COMPILE_JMPBUF
	push	bx
	call	far ptr	SET_JUMP
	or	ax, ax
	je	@@2
	mov	ds, TABLES_SEGMENT
	cmp	ss:OUTPUT_STARTED, 0
	je	@@1
	push	ax
	call	CLOSE_ALL_FILES
	call	DELETE_OUTPUT
	pop	ax
@@1:	jmp	@@3
@@2:	call	far ptr	GETCURJOB
	mov	word ptr ss:IDE_OWNER_TAG, ax
	call	far ptr	YOMNEWJOB
	mov	word ptr ss:LINKER_OWNER_TAG, ax
	push	ax
	call	far ptr	SETCURJOB
	push	ss
	mov	bx, offset LINKER_TABLES_SEGMENT
	push	bx
	mov	bx, 0A000h
	push	bx
	call	far ptr	ALLOCLOCKEDLOW
	call	far ptr	YOMNEWJOB
	mov	word ptr ss:TABLES_OWNER_TAG, ax
	push	ax
	call	far ptr	SETCURJOB
	mov	ds, TABLES_SEGMENT
	call	CLEAR_TABLES
	call	LINK_FILES
@@3:	cmp	ax, 0
	jne	@@4
	mov	al, byte ptr ds:[EXIT_CODE]
@@4:	push	ax
	push	ss
	pop	ds
	mov	bp, word ptr ds:IDE_BP
	mov	ax, word ptr ds:TABLES_OWNER_TAG
	push	ax
	call	far ptr	YOMFORGETJOB
	mov	ax, word ptr ds:LINKER_OWNER_TAG
	push	ax
	call	far ptr	YOMFORGETJOB
	mov	ds:COMPILER_USE, 0
	mov	word ptr ds:LINKMODULE, 0
	mov	word ptr ds:LINKMODULE+2, 0
	push	word ptr ds:IDE_OWNER_TAG
	call	far ptr	SETCURJOB
	pop	ax
	pop	di
	pop	si
	pop	bp
	retf
; LINK_FILES: the tables are the first 0A000h bytes of the block that STARTLINKER took. What it puts in AX, BX and DX is not used (read).
LINK_FILES:	push	bp
	mov	bp, sp
	push	ds
	cld
	mov	word ptr ds:[LINK_FILES_SP], sp
	mov	bx, 0A00h
	mov	ds, TABLES_SEGMENT
	add	bx, TABLES_SEGMENT
	mov	ax, 800h
	mov	dx, 0A00h
	mov	word ptr ds:[TABLE_ALLOC_PTR], 9800h
	mov	word ptr ds:[TABLE_ALLOC_LIMIT], 0A000h
	call	RUN
	call	FINISH_LINK
	ret
CODE_END
	end
