; SUPPORT.ASM: what the other modules share: the pages of the output image, the cache of object modules, the list of files,
; the hash table of names, sorting, small routines for the map, and searching files.
	include	LINKER.INC

IPC_REQUEST	equ	0Ch	; argument: the heap's operation: 1 discard (write the page out), 2 reload (read it back)
IPC_HANDLE	equ	8	; argument: offset of the registered handle word; minus IMAGE_PAGE_SEGS gives the image page index
PF_PATH_BUFFER	equ	-80h	; 80h-byte buffer: the file found along the LIB search paths (SCAN_PATHS), copied to INPUT_FILE_NAME
HC_REQUEST	equ	0Ch	; argument: the heap's operation; 1 = block discarded
HC_HANDLE	equ	8	; argument: offset of the handle word, the FL_CACHE_HANDLE field of a file table entry (FILE_ENTRY); minus the field's offset gives the entry, whose FL_CACHED is cleared
HN_CHAIN_LINK	equ	-2	; of the name entry at BP: the next entry in the same hash bucket, FFFFh at the end
P2A_SOURCE	equ	4	; argument: far pointer to the counted string
P2A_DEST	equ	8	; argument: far pointer to the ASCIZ buffer
TRM_DELETE_NAME	equ	4	; @@2 argument: far pointer to the file name to delete (int 21h 41h); pushed
TRM_EXIT_CODE	equ	4	; @@3 argument: exit code for int 21h 4Ch; pushed
FES_ENVIRONMENT	equ	4	; argument: far pointer to the environment strings
FES_NAME	equ	8	; argument: far pointer to the name looked for, e.g. 'PATH='
FES_NAME_LENGTH	equ	0Ch	; argument: its length
TP_END_OF_LIST	equ	-2	; byte: 1 when the path list's terminating 0 was reached; written only, never tested
TP_BUFFER_SIZE	equ	4	; argument: size of the buffer (80h)
TP_BUFFER	equ	6	; argument: far pointer to the buffer the full path is built in, pushed for LOCATE_FILE, returned in DX:AX
TP_BUFFER_SEG	equ	8	; argument: segment half of TP_BUFFER, pushed for LOCATE_FILE and returned in DX
TP_FILE_NAME	equ	0Ah	; argument: far pointer to the file name appended to each directory
TP_PATH_LIST	equ	0Eh	; argument: far pointer to the ';'-separated directory list; its offset is advanced past each directory tried
EF_EXIT_CODE	equ	4	; argument of END_FAILED and TERMINATE: exit code
MTK_NAME_LENGTH	equ	-4	; length of the type's name, for KEY_IF_NAMED
SF_OLD_DTA_SEG	equ	-2	; segment of the DTA before the call (int 21h 2Fh), restored
SF_OLD_DTA_OFF	equ	-4	; offset of the old DTA
SF_DTA	equ	-2Fh	; 2Bh-byte DTA for find-first, on the stack
SF_FILE_NAME	equ	4	; argument: far pointer to the ASCIZ file name

CODE_BEGIN
; END_FAILED: the error exit: end the console output (a last line, WRITE_OUT_OUTPUT), close the map and
; output files (CLOSE_OUTPUT), delete the output file if one is named, and end TLINK with errorlevel 2
; (TERMINATE). Used after the usage screen (so /? also exits with 2), fatal messages (severity 4),
; link errors (LINK_ERROR_FLAGS) and a bad option kind in FILE_LIST_OPTION.
END_FAILED:	push	bp
	mov	bp, sp
	mov	di, word ptr ds:[OUTPUT_POINTER]
	call	END_LINE
	call	WRITE_OUT_OUTPUT
ifdef	IDE
	mov	ax, 0FFFFh		; the output is not good
	jmp	near ptr FINISH_LINK
else
	call	CLOSE_OUTPUT
	push	word ptr [bp+EF_EXIT_CODE]
	call	TERMINATE
	add	sp, 2
endif
	mov	sp, bp
	pop	bp
	ret
; READ_MORE_INPUT: move the CX bytes left at SI so that their whole kilobytes start at INPUT_BUFFER (the
; rest just before it), then read the file after them up to INPUT_BUFFER_SIZE bytes past INPUT_BUFFER (in a library
; not past its dictionary, LIBRARY_DICT_POS). Returns SI = the moved bytes, INPUT_BUFFER_END set;
; nothing read is "Bad object file" (CORRUPT_OBJECT), fatal.
READ_MORE_INPUT:	push	ax
	push	bx
	push	dx
	push	di
	push	es
	mov	bx, cx
	and	cx, 3FFh
	xor	bx, cx
	mov	di, INPUT_BUFFER
	sub	di, cx
	push	di
	or	cx, bx
	je	@@1
	push	ds
	pop	es
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
@@1:	mov	ax, word ptr ds:[FILE_READ_POS]
	mov	dx, word ptr ds:[FILE_READ_POS+2]
	sub	ax, bx
	sbb	dl, dh
	mov	word ptr ds:[BUFFER_FILE_POS], ax
	mov	word ptr ds:[BUFFER_FILE_POS+2], dx
	mov	cx, INPUT_BUFFER_SIZE
	sub	cx, bx
	cmp	byte ptr ds:[INPUT_IS_LIBRARY], 0
	je	@@2
	mov	ax, word ptr ds:[LIBRARY_DICT_POS]
	mov	dx, word ptr ds:[LIBRARY_DICT_POS+2]
	sub	ax, word ptr ds:[FILE_READ_POS]
	sbb	dx, word ptr ds:[FILE_READ_POS+2]
	jne	@@2
	cmp	ax, cx
	ja	@@2
	xchg	ax, cx
@@2:	mov	ah, 3Fh
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]
	mov	dx, di
	call	DOS_CALL
	or	ax, ax
	je	@@3
	add	word ptr ds:[FILE_READ_POS], ax
	adc	word ptr ds:[FILE_READ_POS+2], 0
	add	ax, di
	mov	word ptr ds:[INPUT_BUFFER_END], ax
	pop	si
	pop	es
	pop	di
	pop	dx
	pop	bx
	pop	ax
	ret
@@3:	call	CORRUPT_OBJECT
CORRUPT_OBJECT:	xor	ax, ax
	push	ax
	mov	ax, M_BAD_OBJECT_FILE
	push	ax
	mov	word ptr ds:[MESSAGE_IN_MODULE], 3
	cmp	word ptr ds:[MODULE_LIBRARY_PAGE], -1
	je	@@1
	mov	word ptr ds:[MESSAGE_IN_MODULE], 2
@@1:	call	FATAL
; SWAP_IMAGE_PAGE: read or write (AH = 3Fh/40h) the image page BX (index * 2 into IMAGE_PAGE_SEGS) at
; its own place in the output file (OUTPUT_FILE_HANDLE, offset BX * IMAGE_PAGE_SIZE/2); the last page only
; IMAGE_LAST_PAGE_BYTES. The output file is built in these pages, which the heap may discard.
; A page is 32 KB (IMAGE_PAGE_SIZE); it was 8 KB in TLINK 4.0.
SWAP_IMAGE_PAGE:	xchg	bx, si
	push	bx
	push	cx
	push	dx
	push	ds
	push	ax
	mov	dx, si
	mov	cl, IMAGE_PAGE_SHIFT-9
	shl	dx, cl
	xchg	dl, dh
	sub	cx, cx
	xchg	dl, cl
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]
	mov	ax, 4200h
ifdef	IDE
	call	SEEK_FILE
else
	call	DOS_CALL
endif
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]
	mov	cx, IMAGE_PAGE_SIZE
	cmp	si, word ptr ds:[IMAGE_LAST_PAGE]
	jne	@@1
	mov	cx, word ptr ds:[IMAGE_LAST_PAGE_BYTES]
@@1:	pop	ax
	xor	dx, dx
ifndef	IDE
	mov	ds, word ptr [si+IMAGE_PAGE_SEGS]
endif
	call	DOS_CALL_FULL
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	xchg	bx, si
	ret
ifdef	IDE
; DOS_CALL_FULL: read or write (AH = 40h) a page of the output file through the IDE.
DOS_CALL_FULL:	push	cx
	push	bx
	push	ds
	lea	bx, [si+IMAGE_PAGE_SEGS]
	push	bx
	push	dx
	push	cx
	cmp	ah, 40h
	je	@@1
	OUTCALL	IDE_READ
	add	sp, 2
	jmp	short @@2
@@1:	OUTCALL	IDE_WRITE
	pop	cx
	cmp	ax, cx
	jne	@@3
@@2:	ret
@@3:	xor	cx, cx
	push	cx
	mov	ax, M_WRITE_FAILED
	push	ax
	call	FATAL
endif
; FLUSH_OUTPUT_PAGES: (the end of PERFORM_LINK) write every page of the output image up to IMAGE_LAST_PAGE
; to the output file and free them: a page never made is written as zeros (in page 0's buffer),
; a discarded page is already in the file, a page in memory is written; page 0 is locked first
; and freed last. "Out of memory" if a page cannot be locked. Nothing when IMAGE_LAST_PAGE is
; still FFFFh.
FLUSH_OUTPUT_PAGES:	cmp	word ptr ds:[IMAGE_LAST_PAGE], -1
	jne	@@1
	ret
@@1:	push	ds
	mov	ax, IMAGE_PAGE_SEGS
	push	ax
	OUTCALL	LOADBLOCK
	and	ax, ax
	je	@@2
	jmp	@@7
@@2:	xor	bx, bx
@@3:	cmp	word ptr [bx+IMAGE_PAGE_SEGS], -1
	jne	@@4
	push	bx
	push	ds
	mov	ax, IMAGE_PAGE_SEGS
	push	ax
	OUTCALL	LOADBLOCK
	and	ax, ax
	pop	bx
	jne	@@7
	mov	es, word ptr ds:[IMAGE_PAGE_SEGS]
	sub	di, di
	sub	ax, ax
	mov	cx, IMAGE_PAGE_SIZE/2
	cld
	rep	stosw
	mov	word ptr [bx+IMAGE_PAGE_SEGS], es
	mov	ah, 40h
	call	SWAP_IMAGE_PAGE
	jmp	@@6
@@4:	push	bx
	push	ds
	add	bx, IMAGE_PAGE_SEGS
	push	bx
	OUTCALL	ISPURGEDBLOCK
	pop	bx
	and	ax, ax
	jne	@@6
	push	bx
	push	ds
	add	bx, IMAGE_PAGE_SEGS
	push	bx
	OUTCALL	LOADBLOCK
	pop	bx
	and	ax, ax
ifdef	IDE
	je	@@8
	jmp	near ptr @@7
@@8:	push	bx
	push	ds
	add	bx, IMAGE_PAGE_SEGS
	push	bx
	OUTCALL	YOMSTUNBLOCK
	pop	bx
else
	jne	@@7
endif
	mov	ah, 40h
	call	SWAP_IMAGE_PAGE
	and	bx, bx
	jne	@@5
ifdef	IDE
	push	bx
	push	ds
	add	bx, IMAGE_PAGE_SEGS
	push	bx
	OUTCALL	YOMUNSTUNBLOCK
	pop	bx
endif
	jmp	@@6
@@5:	push	bx
	push	ds
	add	bx, IMAGE_PAGE_SEGS
	push	bx
	OUTCALL	DISPOSEBLOCK
	pop	bx
@@6:	add	bx, 2
	cmp	bx, word ptr ds:[IMAGE_LAST_PAGE]
	jbe	@@3
	push	ds
	mov	ax, IMAGE_PAGE_SEGS
	push	ax
	OUTCALL	DISPOSEBLOCK
	ret
@@7:	call	FAIL_OUT_OF_MEMORY
; HEAP_PAGE_CALLBACK, IMAGE_PAGE_CALLBACK_PTR: the heap's call back for an image page: request
; 1 writes it to its place in the output file before it is discarded, request 2 reads it back.
HEAP_PAGE_CALLBACK:	push	bp
	mov	bp, sp
	push	ds
	push	si
	push	di
ifdef	IDE
	push	word ptr ss:IDE_BP
	mov	word ptr ss:IDE_BP, bp
endif
	mov	ds, word ptr TABLES_SEGMENT
	mov	ax, word ptr [bp+IPC_REQUEST]
	dec	ax
	je	@@1
	dec	ax
	jne	@@3
	mov	ah, 3Fh
	jmp	@@2
@@1:	mov	ah, 40h
@@2:	mov	bx, word ptr [bp+IPC_HANDLE]
	sub	bx, IMAGE_PAGE_SEGS
	call	SWAP_IMAGE_PAGE
@@3:	xor	ax, ax
ifdef	IDE
	pop	word ptr ss:IDE_BP
endif
	pop	di
	pop	si
	pop	ds
	pop	bp
	retf	8
; IMAGE_PAGE_CALLBACK_PTR: far pointer to HEAP_PAGE_CALLBACK, given to the heap by SET_PAGE_INFO.
IMAGE_PAGE_CALLBACK_PTR	dd	HEAP_PAGE_CALLBACK
; SET_PAGE_INFO: register the image page BX with the heap (its call back and its mode bits).
SET_PAGE_INFO:	push	bx
	push	ds
	add	bx, IMAGE_PAGE_SEGS
	push	bx
	push	word ptr cs:IMAGE_PAGE_CALLBACK_PTR+2
	push	word ptr cs:IMAGE_PAGE_CALLBACK_PTR
	OUTCALL	SETPURGEPROC
	pop	bx
	push	bx
	push	ds
	add	bx, IMAGE_PAGE_SEGS
	push	bx
	OUTCALL	PURGESWAPBLOCK
	pop	bx
	ret
; ADDRESS_TO_IMAGE_BYTE: a segment (DX) and offset (CX) made linear, then as LOCATE_IMAGE_BYTE
; (ES:DI = that byte of the output image), keeping AX, CX and DX.
ADDRESS_TO_IMAGE_BYTE:	push	ax
	push	cx
	push	dx
	xchg	ax, cx
	mov	cl, 4
	rol	dx, cl
	mov	cx, 0FFF0h
	and	cx, dx
	xor	dx, cx
	add	ax, cx
	adc	dl, dh
	jmp	LOCATE_IMAGE_BYTE
ifndef	IDE
; COM_DATA_BELOW_ENTRY: "Cannot generate COM file : data below initial CS:IP defined", fatal:
; image data below the start offset (COM_ENTRY_OFFSET).
COM_DATA_BELOW_ENTRY:	xor	ax, ax
	push	ax
	mov	ax, M_COM_DATA_BELOW_IP
	push	ax
	call	FATAL
endif
; LOCATE_IMAGE_BYTE_KEEP: LOCATE_IMAGE_BYTE, keeping AX, CX and DX (it pops them before returning).
LOCATE_IMAGE_BYTE_KEEP:	push	ax
	push	cx
	push	dx
; LOCATE_IMAGE_BYTE: ES:DI = the byte of the output image at the linear address DX:AX less
; COM_ENTRY_OFFSET (nonzero only for a COM file; below it is COM_DATA_BELOW_ENTRY), through its
; page: a discarded page is reloaded, a new one allocated and zeroed (IMAGE_LAST_PAGE raised),
; "Out of memory" if that fails. BX = the page's index * 2, also kept in CURRENT_IMAGE_PAGE. Pops
; DX, CX, AX: enter through LOCATE_IMAGE_BYTE_KEEP or ADDRESS_TO_IMAGE_BYTE.
LOCATE_IMAGE_BYTE:
ifndef	IDE
	sub	ax, word ptr ds:[COM_ENTRY_OFFSET]
	sbb	dx, 0
	jb	COM_DATA_BELOW_ENTRY
endif
	mov	bx, -IMAGE_PAGE_SIZE
	and	bx, ax
	xor	ax, bx
	xchg	ax, di
	or	bx, dx
ifdef	IDE
	mov	cl, 5
else
	mov	cl, 2
endif
	rol	bx, cl
	mov	ax, word ptr [bx+IMAGE_PAGE_SEGS]
	cmp	ah, 0FFh
	je	@@5
	push	bx
	lar	bx, ax
	and	bx, 8000h
	pop	bx
	je	@@2
	mov	es, ax
@@1:	mov	word ptr ds:[CURRENT_IMAGE_PAGE], bx
	pop	dx
	pop	cx
	pop	ax
	ret
@@2:	push	di
	push	bx
	push	ds
	add	bx, IMAGE_PAGE_SEGS
	push	bx
	OUTCALL	LOADBLOCK
	pop	bx
	pop	di
	and	ax, ax
	jne	@@4
@@3:	call	SET_PAGE_INFO
	mov	es, word ptr [bx+IMAGE_PAGE_SEGS]
	jmp	@@1
@@4:	call	FAIL_OUT_OF_MEMORY
@@5:	cmp	bx, word ptr ds:[IMAGE_LAST_PAGE]
	jle	@@6
	mov	word ptr ds:[IMAGE_LAST_PAGE], bx
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], 0
@@6:	push	di
	push	bx
	push	ds
	add	bx, IMAGE_PAGE_SEGS
	push	bx
	mov	ax, IMAGE_PAGE_SIZE
	push	ax
	OUTCALL	NEWBLOCK
	and	ax, ax
	jne	@@4
	pop	bx
	mov	es, word ptr [bx+IMAGE_PAGE_SEGS]
	mov	cx, IMAGE_PAGE_SIZE/2
	xor	di, di
	mov	ax, di
	cld
	rep	stosw
	pop	di
	jmp	@@3
ifdef	IDE
; LOCK_BUFFER: keep the heap block whose selector is at ES:DI in its place; first fetch it when it is swapped out. The segments
; of the tables and of the code are no heap blocks.
LOCK_BUFFER:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	mov	ax, word ptr es:[di]
	cmp	ax, word ptr ds:[TABLES_SEGMENT_WORD]
	je	@@1
	cmp	ax, word ptr ds:[CODE_SEGMENT_WORD]
	je	@@1
	push	es
	push	di
	push	bx
	lar	bx, ax
	and	bx, 8000h		; present?
	pop	bx
	jne	@@2
	push	es
	push	di
	OUTCALL	LOADBLOCK
@@2:	OUTCALL	YOMSTUNBLOCK
@@1:	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; UNLOCK_BUFFER: the block at ES:DI may move and be swapped out again.
UNLOCK_BUFFER:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	mov	ax, word ptr es:[di]
	cmp	ax, word ptr ds:[TABLES_SEGMENT_WORD]
	je	@@1
	cmp	ax, word ptr ds:[CODE_SEGMENT_WORD]
	je	@@1
	push	es
	push	di
	OUTCALL	YOMUNSTUNBLOCK
@@1:	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
endif
; SET_IMAGE, IMAGE_PUT_BUFFER: copy AX bytes to the output image at the address DX:CX, from SI
; in the segment held in the word at DI:BX (SET_IMAGE) or in DS (IMAGE_PUT_BUFFER, through
; DS_SEGMENT_SLOT), through the image's pages.
SET_IMAGE:	mov	word ptr ds:[IMAGE_SOURCE_PTR+2], di
	mov	word ptr ds:[IMAGE_SOURCE_PTR], bx
	jmp	IMAGE_PUT_COMMON
; IMAGE_PUT_BUFFER: as SET_IMAGE, from DS:SI.
IMAGE_PUT_BUFFER:	mov	word ptr ds:[IMAGE_SOURCE_PTR+2], ds
	mov	word ptr ds:[IMAGE_SOURCE_PTR], DS_SEGMENT_SLOT
; IMAGE_PUT_COMMON: copy the bytes into the paged output image, page by page.
IMAGE_PUT_COMMON:	push	ax
	push	bx
	push	cx
ifdef	IDE
	les	di, ds:[IMAGE_SOURCE_PTR]
	call	LOCK_BUFFER
endif
@@1:	call	ADDRESS_TO_IMAGE_BYTE
ifdef	IDE
	mov	word ptr ds:[CODE_SEGMENT_WORD], cs
endif
	push	ds
	lds	bx, dword ptr ds:[IMAGE_SOURCE_PTR]
	mov	ds, word ptr [bx]
	mov	bx, cx
	mov	cx, IMAGE_PAGE_SIZE
	sub	cx, di
	cmp	cx, ax
	jb	@@4
	mov	cx, ax
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	pop	ds
	mov	cx, word ptr ds:[CURRENT_IMAGE_PAGE]
	cmp	cx, word ptr ds:[IMAGE_LAST_PAGE]
	je	@@5
@@2:	cmp	cx, word ptr ds:[IMAGE_HIGH_PAGE]
	jge	@@6
@@3:
ifdef	IDE
	les	di, ds:[IMAGE_SOURCE_PTR]
	call	UNLOCK_BUFFER
endif
	pop	cx
	pop	bx
	pop	ax
	ret
@@4:	add	bx, cx
	sub	ax, cx
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	pop	ds
	mov	cx, bx
	jmp	@@1
@@5:	cmp	di, word ptr ds:[IMAGE_LAST_PAGE_BYTES]
	jb	@@2
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], di
	jmp	@@2
@@6:	jg	@@7
	cmp	di, word ptr ds:[IMAGE_HIGH_OFFSET]
	jb	@@3
	mov	word ptr ds:[IMAGE_HIGH_OFFSET], di
	jmp	@@3
@@7:	mov	word ptr ds:[IMAGE_HIGH_PAGE], cx
	mov	word ptr ds:[IMAGE_HIGH_OFFSET], di
	jmp	@@3
; IMAGE_WRITE_FAR: CX bytes into the output image (pages of IMAGE_PAGE_SIZE) at the linear address DX:AX
; (DH 0; made a file offset by LOCATE_IMAGE_BYTE), from offset SI of the segment held in the word at
; DS:BX (a table segment variable). AX, BX, CX and DX are kept; SI is advanced.
IMAGE_WRITE_FAR:	push	ax
	push	bx
	push	cx
	push	dx
	mov	word ptr ds:[IMAGE_SOURCE_PTR+2], ds
	mov	word ptr ds:[IMAGE_SOURCE_PTR], bx
ifdef	IDE
	les	di, ds:[IMAGE_SOURCE_PTR]
	call	LOCK_BUFFER
endif
@@1:	call	LOCATE_IMAGE_BYTE_KEEP
ifdef	IDE
	mov	word ptr ds:[CODE_SEGMENT_WORD], cs
endif
	push	ds
	lds	bx, dword ptr ds:[IMAGE_SOURCE_PTR]
	mov	ds, word ptr [bx]
	mov	bx, IMAGE_PAGE_SIZE
	sub	bx, di
	cmp	cx, bx
	ja	@@3
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	pop	ds
	mov	cx, word ptr ds:[CURRENT_IMAGE_PAGE]
	cmp	cx, word ptr ds:[IMAGE_LAST_PAGE]
	je	@@4
@@2:
ifdef	IDE
	les	di, ds:[IMAGE_SOURCE_PTR]
	call	UNLOCK_BUFFER
endif
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@3:	push	cx
	mov	cx, bx
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	pop	cx
	pop	ds
	add	ax, bx
	adc	dl, dh
	sub	cx, bx
	jmp	@@1
@@4:	cmp	di, word ptr ds:[IMAGE_LAST_PAGE_BYTES]
	jb	@@2
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], di
	jmp	@@2
; STORE_IMAGE: CX bytes from DS:SI into the output image (pages of IMAGE_PAGE_SIZE).
STORE_IMAGE:	push	bx
	push	cx
@@1:	call	LOCATE_IMAGE_BYTE_KEEP
	mov	bx, IMAGE_PAGE_SIZE
	sub	bx, di
	cmp	cx, bx
	ja	@@3
	add	ax, cx
	adc	dl, dh
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	mov	cx, word ptr ds:[CURRENT_IMAGE_PAGE]
	cmp	cx, word ptr ds:[IMAGE_LAST_PAGE]
	je	@@4
@@2:	pop	cx
	pop	bx
	push	cs
	pop	es
	ret
@@3:	push	cx
	mov	cx, bx
	add	ax, cx
	adc	dl, dh
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	pop	cx
	sub	cx, bx
	jmp	@@1
@@4:	cmp	di, word ptr ds:[IMAGE_LAST_PAGE_BYTES]
	jb	@@2
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], di
	jmp	@@2
; HASH_BUFFERED_NAME: hash the counted name in HASH_NAME_BUFFER (ES = the tables); AX = its entry, or FFFFh when empty.
HASH_BUFFERED_NAME:	push	di
	push	si
	push	bx
	push	cx
	push	dx
	mov	word ptr es:[HASH_NAME_SEGMENT], es
	mov	si, HASH_NAME_BUFFER
	mov	ax, 0FFFFh
	cmp	byte ptr es:[si], 0
	je	@@1
	mov	ds, word ptr TABLES_SEGMENT
	mov	ah, 80h
	call	LOOKUP_COUNTED_NAME
	mov	ax, bx
	mov	es, word ptr TABLES_SEGMENT
	lds	bx, dword ptr es:[DATA_SEGMENT_PTR]
	mov	ds, word ptr [bx]
@@1:	pop	dx
	pop	cx
	pop	bx
	pop	si
	pop	di
	ret
; COPY_NAME_TO_BUFFER: copy the zero-ended name at SI to HASH_NAME_BUFFER as a counted name (64 bytes at
; most).
COPY_NAME_TO_BUFFER:	push	di
	push	bx
	mov	di, HASH_NAME_BUFFER+1
	mov	cx, 40h
@@1:	lodsb
	or	al, al
	je	@@3
	jcxz	@@2
	dec	cx
	stosb
@@2:	jmp	@@1
@@3:	sub	cx, 40h
	neg	cx
	mov	byte ptr es:[HASH_NAME_BUFFER], cl
	pop	bx
	pop	di
	ret
; STOP_OVERLAYS: turn the overlay option off: OVERLAY_OPTION_ON = 0 and the table of noted
; overlay class names emptied (NAME_WORD_TABLE_END = 0). PERFORM_LINK calls it before each PROCESS_FILE_LIST;
; the /o- marker in a file list calls it too (FILE_LIST_OPTION kind 2).
STOP_OVERLAYS:	push	ds
	mov	ds, word ptr TABLES_SEGMENT
	mov	word ptr ds:[OVERLAY_OPTION_ON], 0
	mov	word ptr ds:[NAME_WORD_TABLE_END], 0
	pop	ds
	ret
; ADD_UNIQUE_WORD: append AX to the word table NAME_WORD_TABLE_SEG (ALLOC_FROM_POOL, which
; moves NAME_WORD_TABLE_END; FAIL_TABLE_LIMIT when full) unless it is found there. The search runs
; for CX words, CX being whatever the caller left (the name length from NOTE_NAME), not up to
; NAME_WORD_TABLE_END, so it may miss a duplicate or read past the end.
ADD_UNIQUE_WORD:	push	ds
	mov	ds, word ptr TABLES_SEGMENT
	xor	di, di
	LOADTAB	es, <NAME_WORD_TABLE_SEG>
	cmp	di, word ptr ds:[NAME_WORD_TABLE_END]
	jae	@@2
@@1:	scasw
	je	@@4
	loop	@@1
@@2:	mov	di, 2
	push	di
	mov	di, NAME_WORD_TABLE_END-2
	call	ALLOC_FROM_POOL
	jae	@@3
	call	FAIL_TABLE_LIMIT
@@3:	mov	word ptr es:[di], ax
@@4:	pop	ds
	ret
; NOTE_NAME: the zero-ended name at SI+2: copied, hashed and kept in the word table NAME_WORD_TABLE_SEG
; (FFFEh for an empty name).
NOTE_NAME:	push	si
	inc	si
	inc	si
	mov	ax, 0FFFEh
	cmp	byte ptr [si], 0
	je	@@1
	call	COPY_NAME_TO_BUFFER
	call	HASH_BUFFERED_NAME
@@1:	call	ADD_UNIQUE_WORD
	pop	si
	ret
; FILE_LIST_OPTION: if the file list entry at SI is an option marker (FFh, a kind byte, then
; text), act on it and return carry set with SI = the next entry; else return carry clear.
; Kind 1 (/o): for NE output only warn once "Overlays ignored"; else set OVERLAY_OPTION_ON and
; OVERLAYS_PRESENT and note the class name that follows (NOTE_NAME). Kind 2 (/o-): STOP_OVERLAYS.
; Kind 3 (/v+): KEEP_DEBUG_RECORDS = 1 (not for COM output). Kind 4 (/v-): KEEP_DEBUG_RECORDS = 0.
; Any other kind: END_FAILED. Only caller PROCESS_FILE_LIST.
FILE_LIST_OPTION:	push	bx
	push	ds
	push	es
	mov	es, word ptr TABLES_SEGMENT
	lds	bx, dword ptr es:[DATA_SEGMENT_PTR]
	mov	ds, word ptr [bx]
	cmp	byte ptr [si], 0FFh
	je	@@1
	jmp	@@11
@@1:	mov	al, byte ptr [si+1]
	cmp	al, 1
	je	@@2
	cmp	al, 2
	je	@@6
	cmp	al, 3
	je	@@7
	cmp	al, 4
	je	@@8
	PUSH_CONSTANT	<3>
	call	END_FAILED
@@2:	cmp	byte ptr es:[NEW_EXE_OUTPUT], 1
	jne	@@4
	cmp	byte ptr es:[OVERLAYS_IGNORED_WARNED], 1
	je	@@3
	mov	byte ptr es:[OVERLAYS_IGNORED_WARNED], 1
	push	si
	xor	ax, ax
	push	ax
	mov	ax, M_OVERLAYS_IGNORED
	push	ax
	call	WARNING
	mov	es, word ptr TABLES_SEGMENT
	lds	bx, dword ptr es:[DATA_SEGMENT_PTR]
	mov	ds, word ptr [bx]
	pop	si
@@3:	jmp	@@10
@@4:	xor	ah, ah
	mov	word ptr es:[OVERLAY_OPTION_ON], ax
	mov	byte ptr es:[OVERLAYS_PRESENT], 1
	cmp	word ptr es:[NAME_WORD_TABLE_SEG], -1
	jne	@@5
	push	es
	pop	ds
	push	si
	mov	di, NAME_WORD_TABLE_END-2
	call	SET_UP_POOL
	pop	si
	mov	es, word ptr TABLES_SEGMENT
	lds	bx, dword ptr es:[DATA_SEGMENT_PTR]
	mov	ds, word ptr [bx]
@@5:	call	NOTE_NAME
	jmp	@@10
@@6:	call	STOP_OVERLAYS
	jmp	@@10
@@7:
ifndef	IDE
	mov	al, 0
	cmp	byte ptr es:[OUTPUT_FILE_KIND], 1
	je	@@10
endif
	mov	al, 1
	jmp	@@9
@@8:	xor	ax, ax
@@9:	mov	byte ptr es:[KEEP_DEBUG_RECORDS], al
@@10:	dec	si
	dec	si
	mov	si, word ptr [si]
	stc
	jmp	@@12
@@11:	clc
@@12:	pop	es
	pop	ds
	pop	bx
	ret
; FIND_DEBUG_ENTRY: walk the list at SI for an entry marked FFh, kind 3; finding one sets
; DEBUG_INFO_WANTED.
FIND_DEBUG_ENTRY:	push	bx
	push	es
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]
	mov	es, word ptr es:[bx]
@@1:	and	si, si
	je	@@3
	cmp	byte ptr es:[si+2], 0FFh
	jne	@@2
	mov	al, byte ptr es:[si+3]
	cmp	al, 3
	jne	@@2
	mov	byte ptr ds:[DEBUG_INFO_WANTED], 1
@@2:	mov	si, word ptr es:[si]
	jmp	@@1
@@3:	pop	es
	pop	bx
	ret
; TEST_DEBUG_ENTRIES: FIND_DEBUG_ENTRY in OBJ_FILE_LIST and LIBRARY_LIST.
TEST_DEBUG_ENTRIES:	push	si
	mov	si, word ptr ds:[OBJ_FILE_LIST]
	call	FIND_DEBUG_ENTRY
	jb	@@1
	mov	si, word ptr ds:[LIBRARY_LIST]
	call	FIND_DEBUG_ENTRY
	jae	@@2
@@1:	mov	byte ptr ds:[DEBUG_INFO_WANTED], 1
@@2:	pop	si
	ret
; PROCESS_FILE_LIST: run the current pass ([PASS_RECORD_TABLE]: PASS1_RECORDS or PASS2_RECORDS) over the
; files of the list at SI: each object module, and each needed module of a library.  PERFORM_LINK
; calls it for the object files, then for the libraries, in each pass.
PROCESS_FILE_LIST:	push	bp
	mov	bp, sp
	sub	sp, 80h
@@1:	and	si, si
	jne	@@2
	jmp	@@23
@@2:	add	si, 2
	call	FILE_LIST_OPTION
	jb	@@1
	push	si
	push	ds
	mov	bx, INPUT_FILE_NAME
	push	bx
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]
	push	word ptr es:[bx]
	push	si
	OUTCALL	STRING_COPY
	cmp	word ptr ds:[LIB_SEARCH_PATHS], 0
	je	@@4
	cmp	byte ptr ds:[LINK_PHASE], 1
	je	@@3
	cmp	byte ptr ds:[LINK_PHASE], 4
	je	@@3
	mov	ax, word ptr ds:[INPUT_FILE_NAME]
	cmp	ax, 3043h
	je	@@3
	cmp	ax, 3063h
	jne	@@4
@@3:	push	ds
	pop	es
	mov	di, INPUT_FILE_NAME
	push	es
	push	di
	OUTCALL	STRING_LENGTH
	mov	cx, ax
	mov	al, 5Ch
	repne	scasb
	je	@@4
	push	ds
	mov	ax, INPUT_FILE_NAME
	push	ax
	call	LOCATE_FILE
	jae	@@4
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]
	push	word ptr es:[bx]
	mov	ax, word ptr ds:[LIB_SEARCH_PATHS]
	push	ax
	mov	di, INPUT_FILE_NAME
	push	ds
	push	di
	lea	ax, [bp+PF_PATH_BUFFER]
	push	ss
	push	ax
	mov	ax, 80h
	push	ax
	call	SCAN_PATHS
	jb	@@4
	mov	di, INPUT_FILE_NAME
	push	ds
	pop	es
	push	ss
	pop	ds
	lea	si, [bp+PF_PATH_BUFFER]
	mov	cx, 80h
	rep	movsb
	mov	ds, word ptr TABLES_SEGMENT
@@4:
ifdef	IDE
	call	UPDATE_STATUS
endif
	xor	dx, dx
	mov	word ptr ds:[BUFFER_FILE_POS], dx
	mov	word ptr ds:[BUFFER_FILE_POS+2], dx
	mov	word ptr ds:[FILE_READ_POS], dx
	mov	word ptr ds:[FILE_READ_POS+2], dx
	mov	byte ptr ds:[INPUT_IS_LIBRARY], dl
	cmp	byte ptr ds:[PASS_TWO_FLAG], 1
ifdef	IDE
	je	@@13
else
	jne	@@5
	jmp	@@13
endif
@@5:	push	ds
ifndef	IDE
	cmp	byte ptr ds:[LINK_PHASE], 1
	jne	@@6
endif
	mov	dx, INPUT_FILE_NAME
	push	ds
ifdef	IDE
	pop	es
	mov	bx, TABLES_SEGMENT_WORD
	xor	ax, ax
else
	push	dx
	call	FILE_SIZE
	mov	word ptr ds:[LIBRARY_FILE_SIZE], ax
	mov	word ptr ds:[LIBRARY_FILE_SIZE+2], dx
@@6:	mov	ax, 3D00h
	mov	dx, INPUT_FILE_NAME
endif
	call	OPEN_INPUT
	pop	ds
	cmp	word ptr ds:[FILE_CACHING_ENABLED], 0
	je	@@7
	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]
	mov	word ptr [si], ax
	mov	word ptr [si+FL_PAGE_SIZE], 0
@@7:	mov	word ptr ds:[INPUT_FILE_HANDLE], ax
	xchg	ax, bx
	mov	ah, 3Fh
	mov	dx, INPUT_BUFFER
	mov	cx, INPUT_BUFFER_SIZE
ifndef	IDE
	cmp	byte ptr ds:[NO_EXT_DICTIONARY], 0
	jne	@@8
	cmp	byte ptr ds:[LINK_PHASE], 1
	jne	@@8
	mov	cx, 200h
endif
@@8:	call	DOS_CALL
	or	ax, ax
	je	@@12
	add	word ptr ds:[FILE_READ_POS], ax
	adc	word ptr ds:[FILE_READ_POS+2], 0
	add	dx, ax
	mov	word ptr ds:[INPUT_BUFFER_END], dx
ifndef	IDE
	cmp	byte ptr ds:[LINK_PHASE], 1
	jne	@@9
endif
	jmp	@@19
ifndef	IDE
@@9:	cmp	ax, INPUT_BUFFER_SIZE
	jb	@@10
	jmp	@@19
@@10:	cmp	byte ptr ds:[MODULE_CACHE_ENABLED], 0
	jne	@@11
	jmp	@@19
@@11:	call	CACHE_INPUT_FILE
	jmp	@@19
endif
@@12:	call	CORRUPT_OBJECT
@@13:	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]
ifndef	IDE
	mov	al, byte ptr [si+FL_FLAGS]
	mov	byte ptr ds:[FILE_NO_DEBUG], al
endif
	mov	ax, word ptr [si+FL_PAGE_SIZE]
	mov	word ptr ds:[LIBRARY_PAGE_SIZE], ax
	or	al, ah
	mov	byte ptr ds:[INPUT_IS_LIBRARY], al
	mov	ax, word ptr [si+FL_DICT_POS]
	mov	word ptr ds:[LIBRARY_DICT_POS], ax
	mov	ax, word ptr [si+FL_DICT_POS+2]
	mov	word ptr ds:[LIBRARY_DICT_POS+2], ax
ifndef	IDE
	cmp	byte ptr [si+FL_CACHED], 1
	jne	@@15
	push	bx
	lar	bx, word ptr [si+FL_CACHE_HANDLE]
	and	bx, 8000h
	pop	bx
	jne	@@14
	push	si
	lea	bx, [si+FL_CACHE_HANDLE]
	push	ds
	push	bx
	call	far ptr LOADBLOCK
	pop	si
	and	ax, ax
	je	@@14
	mov	byte ptr [si+FL_CACHED], 0
	jmp	@@15
@@14:	mov	bx, ds
	mov	di, INPUT_BUFFER
	sub	ax, ax
	mov	cx, word ptr [si+FL_CACHE_SIZE]
	mov	ds, word ptr [si+FL_CACHE_HANDLE]
	mov	es, bx
	xchg	ax, si
	cld
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	xchg	ax, si
	mov	ds, bx
	mov	word ptr ds:[INPUT_BUFFER_END], di
	mov	byte ptr [si+FL_CACHED], 0
	push	ds
	lea	ax, [si+FL_CACHE_HANDLE]
	push	ax
	call	far ptr DISPOSEBLOCK
	jmp	@@19
endif
@@15:	mov	ax, word ptr [si]
	and	ax, ax
	je	@@16
	mov	word ptr ds:[INPUT_FILE_HANDLE], ax
	mov	bx, ax
	xor	cx, cx
	mov	dx, cx
	mov	ax, 4200h
ifdef	IDE
	call	SEEK_FILE
else
	call	DOS_CALL
endif
	jmp	@@17
@@16:	push	ds
	mov	dx, INPUT_FILE_NAME
ifdef	IDE
	push	ds
	pop	es
	mov	bx, TABLES_SEGMENT_WORD
	xor	ax, ax
else
	mov	ax, 3D00h
endif
	call	OPEN_INPUT
	pop	ds
	mov	word ptr ds:[INPUT_FILE_HANDLE], ax
@@17:	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]
	mov	ah, 3Fh
	mov	dx, INPUT_BUFFER
	mov	cx, INPUT_BUFFER_SIZE
	call	DOS_CALL
	or	ax, ax
ifdef	IDE
	je	@@12
else
	jne	@@18
	jmp	@@12
endif
@@18:	add	word ptr ds:[FILE_READ_POS], ax
	adc	word ptr ds:[FILE_READ_POS+2], 0
	add	dx, ax
	mov	word ptr ds:[INPUT_BUFFER_END], dx
@@19:	push	bp
	call	READ_MODULE
	pop	bp
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]
	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]
	cmp	byte ptr ds:[PASS_TWO_FLAG], 1
	je	@@20
	cmp	word ptr ds:[FILE_CACHING_ENABLED], 0
ifdef	IDE
	je	@@20
	jmp	@@22
@@20:	mov	word ptr [si], 0
	push	bx
	OUTCALL	IDE_CLOSE
else
	je	@@21
	cmp	byte ptr [si+FL_CACHED], 0
	je	@@22
	jmp	@@21
@@20:	cmp	byte ptr [si+FL_CACHED], 0
	je	@@21
	push	bx
	push	ds
	add	si, 0Ch
	push	si
	call	far ptr DISPOSEBLOCK
	pop	bx
	jmp	@@22
@@21:	mov	word ptr [si], 0
	call	CLOSE_FILE
endif
@@22:	mov	word ptr ds:[INPUT_FILE_HANDLE], 0FFFFh
	add	word ptr ds:[CURRENT_LIBRARY_ENTRY], FILE_ENTRY_SIZE
	les	si, dword ptr ds:[DATA_SEGMENT_PTR]
	mov	es, word ptr es:[si]
	pop	si
	mov	si, word ptr es:[si-2]
	jmp	@@1
@@23:	mov	sp, bp
	pop	bp
	ret
ifdef	IDE
; TOUCH_HEAP_BLOCK: fetch the heap block whose selector is at DS:SI, unless it is present.
TOUCH_HEAP_BLOCK:	push	bx
	lar	bx, word ptr [si]
	and	bx, 8000h		; present?
	pop	bx
	je	@@1
	ret
@@1:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	nop
	push	ds
	push	bp
	mov	ds, TABLES_SEGMENT
	push	ds
	push	si
	OUTCALL	LOADBLOCK
	or	ax, ax
	je	@@2
	nop
@@2:	pop	bp
	pop	ds
	nop
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
else
; HEAP_CALLBACK_PTR, HEAP_CALLBACK: the far routine the heap calls back (retf 8): for request 1,
; it clears MODULE_CACHE_ENABLED and the file's FL_CACHED; it returns 1.
	org	$	; (match: TASM begins an object record here; the order of the relocations shows it)
HEAP_CALLBACK_PTR	dd	HEAP_CALLBACK
; CACHE_INPUT_FILE: keep the file just read in a purgeable heap block, when that leaves enough memory.
CACHE_INPUT_FILE:	push	si
	push	di
	push	ax
	call	far ptr HEAPAVAIL
	pop	bx
	shr	dx, 1
	rcr	ax, 1
	shr	dx, 1
	rcr	ax, 1
	sub	ax, bx
	sbb	dl, dh
	jl	@@1
	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]
	mov	word ptr [si+FL_CACHE_SIZE], bx
	push	ds
	add	si, 0Ch
	push	si
	push	bx
	call	far ptr NEWBLOCK
	and	ax, ax
	jne	@@1
	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]
	mov	byte ptr [si+FL_CACHED], 1
	mov	es, word ptr [si+FL_CACHE_HANDLE]
	sub	di, di
	mov	cx, word ptr [si+FL_CACHE_SIZE]
	mov	ax, INPUT_BUFFER
	cld
	xchg	ax, si
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	xchg	ax, si
	push	ds
	lea	ax, [si+FL_CACHE_HANDLE]
	push	ax
	push	word ptr cs:HEAP_CALLBACK_PTR+2
	push	word ptr cs:HEAP_CALLBACK_PTR
	call	far ptr SETPURGEPROC
	push	ds
	mov	si, word ptr ds:[CURRENT_LIBRARY_ENTRY]
	lea	ax, [si+FL_CACHE_HANDLE]
	push	ax
	call	far ptr PURGESWAPBLOCK
	pop	di
	pop	si
	ret
@@1:	mov	byte ptr ds:[MODULE_CACHE_ENABLED], 0
	pop	di
	pop	si
	ret
; HEAP_CALLBACK: (far, called by the heap with four word arguments) a cached module's block is being discarded (reason 1): stop caching modules and clear the module's cached flag.
HEAP_CALLBACK:	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:DATA_SEGMENT
	cmp	word ptr [bp+HC_REQUEST], 1
	jne	@@1
	mov	byte ptr ds:[MODULE_CACHE_ENABLED], 0
	mov	bx, word ptr [bp+HC_HANDLE]
	sub	bx, 0Ch
	mov	byte ptr [bx+FL_CACHED], 0
@@1:	mov	ax, 1
	pop	ds
	pop	bp
	retf	8
endif
; GO_TO_NEXT_LINKED_MODULE: (pass 2, in a library; entered by jmp) find the next module entry of
; this library that is linked (MD_LINK_ORDER 2 or more) and go on reading at it (jmp NEXT_RECORD):
; from the record buffer if its page (MD_LIBRARY_PAGE) is there, else seek to it and refill.
; When there is none (the next entry's page is not higher, or the module pools end) it sets
; CURRENT_MODULE and returns, which ends this library.
GO_TO_NEXT_LINKED_MODULE:	mov	dx, word ptr es:[di+MD_LIBRARY_PAGE]
	push	si
	mov	si, MODULE_POOLS
	push	si
	mov	si, word ptr [si+PL_FREE]
@@1:	mov	bl, byte ptr es:[di+MD_DEBUG_KIND]
	mov	bh, 0
	add	di, word ptr cs:MODULE_ENTRY_SIZES[bx]
	cmp	di, si
	jae	@@4
@@2:	push	ax
	mov	ax, word ptr ds:[LIBRARY_NAME]
	cmp	word ptr es:[di], ax
	pop	ax
	je	@@5
	cmp	dx, word ptr es:[di+MD_LIBRARY_PAGE]
	ja	@@5
	cmp	word ptr es:[di+MD_LINK_ORDER], 2
	jb	@@1
	add	sp, 2
	pop	si
	mov	word ptr ds:[CURRENT_MODULE], di
	mov	ax, word ptr es:[di+MD_LIBRARY_PAGE]
	mul	word ptr ds:[LIBRARY_PAGE_SIZE]
	cmp	dx, word ptr ds:[FILE_READ_POS+2]
	ja	@@7
	jb	@@3
	cmp	ax, word ptr ds:[FILE_READ_POS]
	jae	@@7
@@3:	mov	si, INPUT_BUFFER
	sub	ax, word ptr ds:[BUFFER_FILE_POS]
	add	si, ax
	jmp	NEXT_RECORD
@@4:	pop	si
	cmp	si, MODULE_POOLS+2*POOL_STEP
	ja	@@6
	and	di, 3
	inc	di
	add	si, 8
	push	si
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+MODULE_POOL_SEGMENTS>
	pop	di
	mov	si, word ptr [si+2]
	jmp	@@2
@@5:	add	sp, 2
@@6:	mov	word ptr ds:[CURRENT_MODULE], di
	pop	si
	ret
@@7:	mov	cx, ax
	and	ax, 0FC00h
	xor	cx, ax
	push	cx
	mov	cx, dx
	xchg	ax, dx
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]
	mov	ax, 4200h
ifdef	IDE
	call	SEEK_FILE
else
	call	DOS_CALL
endif
	mov	word ptr ds:[BUFFER_FILE_POS], ax
	mov	word ptr ds:[BUFFER_FILE_POS+2], dx
	mov	word ptr ds:[FILE_READ_POS], ax
	mov	word ptr ds:[FILE_READ_POS+2], dx
	mov	cx, INPUT_BUFFER_SIZE
	cmp	byte ptr ds:[INPUT_IS_LIBRARY], 0
	je	@@8
	sub	ax, word ptr ds:[LIBRARY_DICT_POS]
	sbb	dx, word ptr ds:[LIBRARY_DICT_POS+2]
	not	dx
	neg	ax
	sbb	dx, -1
	jne	@@8
	cmp	ax, cx
	ja	@@8
	xchg	ax, cx
@@8:	mov	ah, 3Fh
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]
	mov	dx, INPUT_BUFFER
	call	DOS_CALL
	add	word ptr ds:[FILE_READ_POS], ax
	adc	word ptr ds:[FILE_READ_POS+2], 0
	add	ax, INPUT_BUFFER
	mov	word ptr ds:[INPUT_BUFFER_END], ax
	pop	si
	add	si, INPUT_BUFFER
	jmp	NEXT_RECORD
; WRITE_NAME_OF_MODULE: the current module's name ([MODULE_NAME]).
WRITE_NAME_OF_MODULE:	mov	si, word ptr ds:[MODULE_NAME]
	call	WRITE_ENTRYS_NAME
	ret
; WRITE_MODULE_OFFSET: write MODULE_RECORD_POS as eight hex digits.
WRITE_MODULE_OFFSET:	mov	ax, word ptr ds:[MODULE_RECORD_POS+2]
	call	WRITE_HEXWORD
	mov	ax, word ptr ds:[MODULE_RECORD_POS]
	call	WRITE_HEXWORD
	ret
; PUT_OTHER_MODULE_NAME: WRITE_ENTRYS_NAME of the name (MD_NAME) of module entry SI (nothing calls
; this).
PUT_OTHER_MODULE_NAME:	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	mov	si, word ptr es:[si]
	call	WRITE_ENTRYS_NAME
	ret
; CLOSE_LINE: end a message line and stop copying to the console.
CLOSE_LINE:	call	END_LINE
	call	END_CONSOLE
	ret
; GET_NAME_DS: LOOKUP_COUNTED_NAME of a name in DS.
GET_NAME_DS:	mov	word ptr ds:[HASH_NAME_SEGMENT], ds
; LOOKUP_COUNTED_NAME: copy the counted name at [HASH_NAME_SEGMENT]:SI to HASH_NAME_BUFFER (upper-cased unless
; [CASE_SENSITIVE]; AH's bits ORed into the length byte, and compared with it) and look it up
; in the hash table DEF_HASH_TABLE. A missing name gets a new name entry (NM_SYMBOL FFFFh) at the end
; of its bucket chain, unless HASH_LOOKUP_MODE is 2, when carry is returned. ES:BX = the name
; entry, carry clear; SI is left after the source name.
LOOKUP_COUNTED_NAME:	push	bp
	push	dx
	push	di
	mov	dl, byte ptr ds:[CASE_SENSITIVE]
	push	ds
	pop	es
	mov	di, HASH_NAME_BUFFER
	mov	ds, word ptr ds:[HASH_NAME_SEGMENT]
	cld
	lodsb
	and	al, 3Fh
	mov	bx, ax
	or	ah, al
	mov	byte ptr es:[di], ah
	inc	di
	mov	ah, 0
	mov	cx, ax
	jcxz	@@5
	push	cx
	or	dl, dl
	jne	@@3
@@1:	lodsb
	cmp	al, 61h
	jb	@@2
	cmp	al, 7Ah
	ja	@@2
	sub	al, 20h
@@2:	stosb
	xor	bl, al
	rol	bx, 1
	loop	@@1
	jmp	@@4
@@3:	lodsb
	stosb
	xor	bl, al
	rol	bx, 1
	dec	cx
	je	@@4
	lodsb
	stosb
	xor	bl, al
	rol	bx, 1
	loop	@@3
@@4:	pop	ax
@@5:	push	si
	inc	ax
	push	es
	pop	ds
	xor	bl, bh
	mov	si, HASH_NAME_BUFFER
	and	bx, NAME_HASH_BYTES-2
	mov	word ptr ds:[HASH_BUCKET], bx
	add	bx, DEF_HASH_TABLE
	mov	dx, ds
	mov	di, word ptr [bx]
	cmp	di, -1
	je	@@10
	mov	dx, si
@@6:	mov	bp, di
	mov	cx, ax
	push	di
	and	di, 7
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>
	pop	di
	inc	di
	inc	di
	repe	cmpsb
	jne	@@9
@@7:	mov	bx, bp
	pop	si
	pop	di
	pop	dx
	pop	bp
	clc
	ret
@@8:	pop	si
	pop	di
	pop	dx
	pop	bp
	stc
	ret
@@9:	mov	si, dx
	lea	bx, [bp+HN_CHAIN_LINK]
	mov	di, word ptr es:[bx]
	cmp	di, -1
	jne	@@6
	xor	dx, dx
@@10:	cmp	byte ptr ds:[HASH_LOOKUP_MODE], 2
	je	@@8
	mov	cx, ax
	add	ax, 0Bh
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0
	je	@@11
	add	ax, 4
@@11:	and	al, 0F8h
	push	bx
	mov	bx, word ptr ds:[NAME_POOL_CURRENT]
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]
	add	di, ax
	cmp	di, word ptr [bx]
	ja	@@15
	xchg	word ptr [bx+PL_FREE], di
	pop	bx
@@12:	sub	di, 2
	xor	ax, ax
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0
	je	@@13
	sub	di, 4
	stosw
	stosw
@@13:	dec	ax
	stosw
	push	di
	stosw
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	pop	di
	push	ds
	and	dx, dx
	jne	@@14
	inc	bx
	inc	bx
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	ds, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	dec	bx
	dec	bx
@@14:	mov	word ptr [bx], di
	mov	bp, di
	pop	ds
ifdef	IDE
	push	bp
	and	bp, 7
	shl	bp, 1
	shl	bp, 1
	shl	bp, 1
	LOADSEG	es, <bp+NAME_POOL_SEGMENTS>
	pop	bp
endif
	jmp	@@7
@@15:	call	NAME_POOL_ALLOC_CHAIN
	pop	bx
	jae	@@12
; GOTO_TABLES_FULL: FAIL_TABLE_LIMIT, for a jump from further away.
GOTO_TABLES_FULL:	call	FAIL_TABLE_LIMIT
; LOOK_UP_SYMBOL: BX = the symbol of a name (LOOKUP_COUNTED_NAME, which adds the name if new). Carry set when the
; name has no symbol, or the symbol is not SYF_REFERENCED and its segment was dropped (SD_ACBP
; FFh). ES is the symbol pool only when the symbol is SYF_REFERENCED, else SEGDEF_TABLE_SEG.
LOOK_UP_SYMBOL:	call	LOOKUP_COUNTED_NAME
	cmp	word ptr es:[bx], -1
	jne	@@2
@@1:	stc
	ret
@@2:	mov	bx, word ptr es:[bx]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>
	pop	bx
	test	byte ptr es:[bx+SY_FLAGS], SYF_REFERENCED
	jne	@@3
	push	bx
	mov	bx, word ptr es:[bx]
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	cmp	byte ptr es:[bx+SD_ACBP], 0FFh
	pop	bx
	je	@@1
@@3:	clc
	ret
; SORT: heap sort of the word entries at ES:0, CX bytes long (2 bytes an entry); BP is the
; compare routine, called with SI and DI, carry when SI goes before DI. Used for the
; debug lists, segment and export lists and the map's publics.
SORT:	cmp	cx, 2
	ja	@@1
	ret
@@1:	mov	dx, cx
	shr	dx, 1
	and	dx, -2
@@2:	mov	ax, dx
	mov	bx, ax
@@3:	shl	bx, 1
	cmp	bx, cx
	ja	@@5
	mov	si, word ptr es:[bx-2]
	je	@@4
	mov	di, word ptr es:[bx]
	call	bp
	jae	@@4
	add	bx, 2
	mov	si, di
@@4:	mov	di, si
	mov	si, ax
	mov	si, word ptr es:[si-2]
	call	bp
	jae	@@5
	mov	word ptr es:[bx-2], si
	mov	si, ax
	mov	word ptr es:[si-2], di
	mov	ax, bx
	jmp	@@3
@@5:	sub	dx, 2
	jne	@@2
	mov	dx, cx
	sub	dx, 2
@@6:	sub	bx, bx
	mov	ax, word ptr es:[bx]
	mov	di, dx
	push	word ptr es:[di]
	mov	word ptr es:[di], ax
	sub	dx, 2
@@7:	mov	ax, bx
	inc	bx
	shl	bx, 1
	cmp	bx, dx
	ja	@@9
	mov	si, word ptr es:[bx]
	je	@@8
	mov	di, word ptr es:[bx+2]
	call	bp
	jae	@@8
	mov	si, di
	add	bx, 2
@@8:	mov	di, ax
	mov	word ptr es:[di], si
	jmp	@@7
@@9:	pop	di
@@10:	or	ax, ax
	je	@@11
	mov	bx, ax
	shr	bx, 1
	dec	bx
	and	bx, -2
	mov	si, word ptr es:[bx]
	call	bp
	jae	@@11
	xchg	ax, bx
	mov	word ptr es:[bx], si
	jmp	@@10
@@11:	mov	bx, ax
	mov	word ptr es:[bx], di
	or	dx, dx
	jne	@@6
	ret
ifdef	IDE
; UPDATE_STATUS: show the lines, the file and the module in the window of the IDE; stop when the user pressed Ctrl-Break.
UPDATE_STATUS:	push	ax
	push	bx
	push	cx
	push	dx
	push	es
	push	ds
	push	bp
	mov	al, byte ptr ds:[PASS_TWO_FLAG]
	lds	bx, ds:[DATA_SEGMENT_PTR]
	mov	ds, word ptr [bx]
	push	ds
	push	si
	inc	al
	cbw
	push	ax
	push	ss
	pop	ds
	OUTCALL	SHOWLINKMODULE
	pop	bp
	pop	ds
	pop	es
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
endif
; PRINT_DECIMAL_PADDED: AX in decimal, right-aligned in CX+1 columns (CX spaces less one per extra
; digit, at least one space; CX must be at least the digit count; recursive, a digit per call).
PRINT_DECIMAL_PADDED:	cmp	ax, 0Ah
	jb	@@1
	push	dx
	push	bx
	mov	bx, 0Ah
	sub	dx, dx
	div	bx
	pop	bx
	dec	cx
	call	PRINT_DECIMAL_PADDED
	mov	ax, dx
	pop	dx
	jmp	@@3
@@1:	push	ax
	mov	al, 20h
@@2:	mov	al, 20h
	call	EMIT_CHAR
	loop	@@2
	pop	ax
@@3:	add	al, 30h
	call	EMIT_CHAR
	ret
; PRINT_LINEAR_ADDRESS: frame BX plus the 20-bit offset DL:AX as one five-digit hex address,
; then "H ".
PRINT_LINEAR_ADDRESS:	mov	dh, 0Fh
	and	dl, dh
	and	dh, al
	xor	al, dh
	or	al, dl
	mov	cl, 4
	ror	ax, cl
	add	ax, bx
	call	WRITE_HEXWORD
	mov	al, dh
	call	PUT_HEX_DIGIT
	call	PUT_INLINE
	db	2, 'H '
	ret
; PUT_NAME_PADDED: a name (WRITE_ENTRYS_NAME), then spaces up to CX columns, and always one more.
PUT_NAME_PADDED:	push	cx
	call	WRITE_ENTRYS_NAME
	mov	al, 20h
	sub	cx, word ptr ds:[LAST_NAME_LENGTH]
	jbe	@@2
@@1:	call	EMIT_CHAR
	loop	@@1
@@2:	call	EMIT_CHAR
	pop	cx
	ret
; DELETE_OUTPUT: (Ctrl-Break, from CTRL_BREAK_HANDLER in 4.0, while the output is being written) delete
; the output file named in OUTPUT_NAME_LIST, when its name is known
; (OUTPUT_NAME_KNOWN) and DATA_SEGMENT_PTR is set (not FFFFh).
DELETE_OUTPUT:	push	ds
ifndef	IDE
	mov	ds, word ptr cs:DATA_SEGMENT
	cmp	byte ptr ds:[OUTPUT_NAME_KNOWN], 0
	pop	ds
	je	@@2
	push	ds
endif
	mov	dx, word ptr ds:[DATA_SEGMENT_PTR]
	cmp	dx, -1
	je	@@1
	mov	dx, word ptr ds:[OUTPUT_NAME_LIST]
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]
	mov	ds, word ptr [bx]
	add	dx, 2
	mov	ah, 41h
	int	21h
@@1:	pop	ds
@@2:	ret
ifndef	IDE
; IS_COM_OUTPUT: zero flag set when the output file's extension is .com.
IS_COM_OUTPUT:	mov	di, word ptr ds:[OUTPUT_NAME_LIST]
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]
	mov	es, word ptr es:[bx]
	add	di, 2
	xor	al, al
	mov	cx, 64h
	repne	scasb
	cmp	word ptr es:[di-4], 6F63h
	jne	@@1
	cmp	byte ptr es:[di-2], 6Dh
@@1:	ret
endif
; FIND_EXTERNAL_LINK_ENTRY: for the external of index BX (from 4001h), the entry of [CURRENT_MODULE_NUMBER] in its
; symbol's list of COMMUNAL_RECs (SY_COMMUNAL_LIST); carry when there is none.
FIND_EXTERNAL_LINK_ENTRY:	push	ax
	sub	bx, 4001h
	shl	bx, 1
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]
	LOADTAB	es, <EXTERN_TABLE_SEG>
	mov	bx, word ptr es:[bx]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>
	pop	bx
	push	bx
	mov	bx, word ptr es:[bx+SY_COMMUNAL_LIST]
	LOADTAB	es, <COMMUNAL_LIST_SEG>
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]
	jmp	@@2
@@1:	cmp	ax, word ptr es:[bx+CM_MODULE]
	je	@@3
	mov	bx, word ptr es:[bx]
@@2:	cmp	bx, -1
	jne	@@1
	stc
	pop	bx
	jmp	@@4
@@3:	clc
	add	sp, 2
@@4:	pop	ax
	ret
; GET_FRAME: AX = the frame value of frame entry SI (GROUP_TABLE_SEG): its number
; (GE_NUMBER) for NE output; else its paragraph, or for an overlay frame (kind 3/4) the
; paragraph of the frame of its first segment's stub segment.
GET_FRAME:	push	si
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	ax, word ptr es:[si+GE_NUMBER]
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	jne	@@2
	cmp	byte ptr es:[si+GE_KIND], 3
	jl	@@1
	mov	si, word ptr es:[si+GE_FIRST_SEGMENT]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	si, word ptr es:[si+SG_STUB_SEGMENT]
	mov	si, word ptr es:[si+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
@@1:	mov	ax, word ptr es:[si+GE_PARAGRAPH]
@@2:	pop	si
	ret
; SYMBOL_IS_USED: carry when the symbol DI is defined in a linked module, or (Windows) is an
; import that was used.
SYMBOL_IS_USED:	push	di
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@1
	test	byte ptr es:[di+SY_FLAGS], SYF_IMPORTED
	jne	@@5
@@1:	mov	di, word ptr es:[di+SY_MODULE]
	cmp	di, -1
	je	@@3
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+MODULE_POOL_SEGMENTS>
	pop	di
	cmp	word ptr es:[di+MD_LINK_ORDER], 2
	jb	@@3
@@2:	stc
	jmp	@@4
@@3:	clc
@@4:	pop	di
	lahf
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	sahf
	ret
@@5:	mov	di, word ptr es:[di+SY_IMPORT]
	LOADTAB	es, <IMPORT_TABLE_SEG>
	cmp	word ptr es:[di+IMP_REFERENCED], 0
	jne	@@2
	jmp	@@3
; CLOSE_CACHED_FILES: (OPEN_INPUT, too many open files) stop keeping input files open
; (FILE_CACHING_ENABLED = 0) and close the first one in the file table that is open; carry when
; there is none.
CLOSE_CACHED_FILES:	mov	word ptr ds:[FILE_CACHING_ENABLED], 0
	mov	cx, word ptr ds:[FILE_COUNT]
	jcxz	@@2
	mov	si, word ptr ds:[FILE_TABLE]
@@1:	mov	bx, word ptr [si]
	and	bx, bx
	jne	@@3
	add	si, FILE_ENTRY_SIZE
	loop	@@1
@@2:	stc
	ret
@@3:	mov	word ptr [si], 0
	push	dx
ifdef	IDE
	push	bx
	OUTCALL	IDE_CLOSE
else
	call	CLOSE_FILE
endif
	pop	dx
	clc
	ret
; MAKE_FILE_TABLE: count the object and library files (OBJ_FILE_LIST, LIBRARY_LIST; FILE_COUNT;
; FILE_LIST_TAIL = the last entry of the library list, LIBRARY_LIST itself when empty) and allocate a zeroed
; table (FILE_TABLE) of 0Eh-byte entries for them plus 20h spare ones; then the 200h-byte buffer
; of default library names (20h slots).
MAKE_FILE_TABLE:	xor	dx, dx
	xor	ax, ax
	mov	cx, FILE_ENTRY_SIZE
	mov	si, OBJ_FILE_LIST
	call	MEASURE_FILE_LIST
	mov	si, LIBRARY_LIST
	call	MEASURE_FILE_LIST
	mov	word ptr ds:[FILE_LIST_TAIL], si
	mov	word ptr ds:[FILE_COUNT], dx
	add	ax, 20h*FILE_ENTRY_SIZE
	push	ax
	call	ALLOC_NEAR_BYTES
	pop	cx
	mov	word ptr ds:[FILE_TABLE], di
	xor	ax, ax
	shr	cx, 1
	rep	stosw
	mov	ax, 200h
	call	ALLOC_NEAR_BYTES
	mov	word ptr ds:[DEFAULT_LIB_NAMES_FREE], di
	add	di, 200h
	mov	word ptr ds:[DEFAULT_LIB_NAMES_END], di
	mov	word ptr ds:[DEFAULT_LIB_SLOTS_LEFT], 20h
	ret
; MEASURE_FILE_LIST: walk the list at SI: DX counts its files, AX grows by CX for each; SI is left at the last one.
MEASURE_FILE_LIST:	push	ds
	mov	es, word ptr TABLES_SEGMENT
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]
	mov	ds, word ptr [bx]
@@1:	mov	bx, word ptr es:[si]
	push	ds
	pop	es
	and	bx, bx
	je	@@2
	add	ax, cx
	inc	dx
	mov	si, bx
	jmp	@@1
@@2:	pop	ds
	ret
; ALLOC_NEAR_BYTES: AX more bytes at the top of TLINK's tables ([TABLE_ALLOC_PTR]), up to their limit
; ([TABLE_ALLOC_LIMIT]).
ALLOC_NEAR_BYTES:	mov	di, word ptr ds:[TABLE_ALLOC_PTR]
	add	ax, di
	mov	word ptr ds:[TABLE_ALLOC_PTR], ax
	cmp	ax, word ptr ds:[TABLE_ALLOC_LIMIT]
ifdef	IDE
	jb	@@2
@@3:	add	word ptr ds:[TABLE_ALLOC_LIMIT], 400h
	jb	@@1
	cmp	ax, word ptr ds:[TABLE_ALLOC_LIMIT]
	jae	@@3
	push	di
	push	ss
	mov	ax, offset LINKER_TABLES_SEGMENT
	push	ax
	push	ss
	push	ax
	push	word ptr ds:[TABLE_ALLOC_LIMIT]
	push	ss
	push	ax
	OUTCALL	UNFIXHEAPNODE
	OUTCALL	SETBLOCKSIZE
	OUTCALL	LOCKBLOCK
	mov	ds, TABLES_SEGMENT
	pop	di
	and	ax, ax
	jne	@@1
@@2:
else
	jae	@@1
endif
	push	ds
	pop	es
	ret
@@1:	call	FAIL_OUT_OF_MEMORY
; FIND_OPTION_CHAR: DOS's switch character (int 21h AX=3700h) in AL.
FIND_OPTION_CHAR:	push	dx
	mov	ax, 3700h
	int	21h
	mov	al, dl
	pop	dx
	ret
; CLASS_KIND, SEGMENT_CLASS_KIND: what a segment is, from its class (SI) and ACBP (AL); AL = FFh the
; stack (class STACK with stack combine), 2 STUBSEG, 4 @OVYDATA or 3 the overlay class (only
; when OVERLAYS_PRESENT), FDh __GHOST__, 1 a class ending in CODE, else 0 (also no class).
; SEGMENT_CLASS_KIND takes them from the SEGDEF entry at ES:SI.
CLASS_KIND:	push	bx
	push	ds
	mov	ah, 0
	cmp	si, word ptr ds:[STACK_NAME]
	jne	@@1
	inc	ah
@@1:	and	al, 1Ch
	cmp	al, 14h
	jne	@@2
	inc	ah
@@2:	mov	al, 0FFh
	dec	ah
	jg	@@5
	mov	al, 2
	cmp	si, word ptr ds:[STUBSEG_NAME]
	je	@@5
	mov	al, 0
	cmp	si, -1
	je	@@5
	cmp	byte ptr ds:[OVERLAYS_PRESENT], 0
	je	@@3
	mov	al, 4
	cmp	si, word ptr ds:[OVYDATA_NAME]
	je	@@5
	mov	al, 3
	cmp	si, word ptr ds:[OVERLAY_CLASS_NAME]
	je	@@5
@@3:	mov	al, 0FDh
	cmp	si, word ptr ds:[GHOST_NAME]
	je	@@5
	mov	al, 1
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	ds, <si+NAME_POOL_SEGMENTS>
	pop	si
	mov	bl, byte ptr [si+NM_LENGTH]
	and	bx, 3Fh
	cmp	bl, 4
	jb	@@4
	cmp	word ptr [bx+si+1], 4544h
	jne	@@4
	cmp	word ptr [bx+si-1], 4F43h
	je	@@5
@@4:	mov	al, 0
@@5:	cbw
	pop	ds
	pop	bx
	ret
; SEGMENT_CLASS_KIND: AL = the attributes of segment entry SI, AX = the kind of its class (CLASS_KIND).
SEGMENT_CLASS_KIND:	push	si
	mov	al, byte ptr es:[si+SD_ACBP]
	mov	si, word ptr es:[si+SD_CLASS]
	call	CLASS_KIND
	pop	si
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	ret
; PASCAL_TO_ASCIZ: copy a counted string ([bp+P2A_SOURCE]) to [bp+P2A_DEST] as an ASCIZ string.
PASCAL_TO_ASCIZ:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	si
	push	di
	push	ax
	push	cx
	les	di, dword ptr [bp+P2A_DEST]
	lds	si, dword ptr [bp+P2A_SOURCE]
	lodsb
	mov	cl, al
	and	cx, 3Fh
	rep	movsb
	xor	ax, ax
	stosb
	pop	cx
	pop	ax
	pop	di
	pop	si
	pop	es
	pop	ds
	mov	sp, bp
	pop	bp
	ret	8
ifndef	IDE
; CLOSE_OUTPUT: close the map file and the output file.
CLOSE_OUTPUT:	push	bx
	mov	bx, word ptr ds:[MAP_FILE_HANDLE]
	call	CLOSE_FILE
	mov	bx, word ptr ds:[OUTPUT_FILE_HANDLE]
	call	CLOSE_FILE
	pop	bx
	ret
; TERMINATE: (from END_FAILED, the error exit) delete the output file if an output name was given,
; give back EMS and extended memory (SHUTDOWN) and end TLINK with exit code 2.
TERMINATE:	push	bp
	mov	bp, sp
	push	ds
	mov	dx, word ptr ds:[OUTPUT_NAME_LIST]
	cmp	dx, 0
	je	@@1
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]
	mov	ds, word ptr [bx]
	add	dx, 2
	push	ds
	push	dx
	call	DELETE_FILE
@@1:	mov	ax, word ptr [bp+EF_EXIT_CODE]
	push	ax
	call	EXIT_TO_DOS
	pop	ds
	mov	sp, bp
	pop	bp
	ret
; DELETE_FILE: delete the file [bp+TRM_DELETE_NAME].
DELETE_FILE:	push	bp
	mov	bp, sp
	push	ds
	push	dx
	lds	dx, dword ptr [bp+TRM_DELETE_NAME]
	mov	ah, 41h
	int	21h
	pop	dx
	pop	ds
	pop	bp
	ret	4
; EXIT_TO_DOS: shut the heap down, give the interrupts back and end with code [bp+TRM_EXIT_CODE].
EXIT_TO_DOS:	push	bp
	mov	bp, sp
	call	SHUTDOWN
	PUSH_CONSTANT	<0>
	PUSH_CONSTANT	<0>
	call	far ptr RESTORE_CTRL_BREAK
	add	sp, 4
	call	UNHOOK_GP_FAULT
	mov	ax, word ptr [bp+TRM_EXIT_CODE]
	mov	ah, 4Ch
	int	21h
	pop	bp
	ret	2
endif
; LINKER_FAULT: "Internal linker error" with a number.
LINKER_FAULT:	push	ax
	mov	ax, 2
	push	ax
	mov	ax, M_INTERNAL_ERROR
	push	ax
	call	FATAL
; SET_OUTPUT_EXT: if the output name got the default extension (OUTPUT_EXT_DEFAULTED), put
; the letters AX, BL in place of its last three: com for /t and /T?c, dll for /T?d and the .DEF
; LIBRARY statement.
SET_OUTPUT_EXT:	cmp	byte ptr ds:[OUTPUT_EXT_DEFAULTED], 1
	jne	@@1
	push	di
	push	ax
	push	bx
	les	bx, dword ptr ds:[DATA_SEGMENT_PTR]
	mov	es, word ptr es:[bx]
	mov	di, word ptr ds:[OUTPUT_NAME_LIST]
	add	di, 2
	xor	al, al
	mov	cx, 64h
	repne	scasb
	pop	bx
	pop	ax
	mov	word ptr es:[di-4], ax
	mov	byte ptr es:[di-2], bl
	pop	di
@@1:	ret
; LOOK_UP_ENV_STRING: find [bp+FES_NAME] (length [bp+FES_NAME_LENGTH]) among the strings at [bp+FES_ENVIRONMENT].
LOOK_UP_ENV_STRING:	push	bp
	mov	bp, sp
	push	ds
	les	di, dword ptr [bp+FES_ENVIRONMENT]
@@1:	cmp	byte ptr es:[di], 0
	je	@@2
	lds	si, dword ptr [bp+FES_NAME]
	mov	cx, word ptr [bp+FES_NAME_LENGTH]
	repe	cmpsb
	je	@@3
	xor	ax, ax
	mov	cx, 0FFFFh
	repne	scasb
	je	@@1
@@2:	xor	ax, ax
	mov	dx, ax
	jmp	@@4
@@3:	mov	dx, es
	mov	ax, di
@@4:	pop	ds
	mov	sp, bp
	pop	bp
	ret	0Ah
ifndef	IDE
; FIND_PROGRAM_PATH: (DOS 3 and later) the path TLINK was run from, after the environment's
; strings, so that TLINK.CFG can be looked for in its directory.
FIND_PROGRAM_PATH:	push	es
	push	cx
	push	di
	mov	di, _DATA
	mov	es, di
	mov	di, word ptr es:[DGROUP_ENV_SEGMENT]
	mov	es, di
	xor	di, di
@@1:	xor	ax, ax
	mov	cx, 0FFFFh
	repne	scasb
	je	@@2
	stc
	jmp	@@3
@@2:	cmp	byte ptr es:[di], 0
	jne	@@1
	add	di, 3
	mov	dx, es
	mov	ax, di
	clc
@@3:	pop	di
	pop	cx
	pop	es
	ret
endif
; SCAN_PATHS: try each directory of a ';'-separated list in turn for a file.
; bug (read, not run): TP_END_OF_LIST is never tested, so when no directory has the file the search goes on with the
; strings behind the list: for PATH= the next variables of the environment, up to an empty string.
SCAN_PATHS:	push	bp
	mov	bp, sp
	sub	sp, 4
	push	ds
	push	si
	lds	si, dword ptr [bp+TP_PATH_LIST]
	mov	byte ptr [bp+TP_END_OF_LIST], 0
@@1:	mov	cx, word ptr [bp+TP_BUFFER_SIZE]
	dec	cx
	les	di, dword ptr [bp+TP_BUFFER]
	lodsb
	or	al, al
	jne	@@3
	jmp	@@7
@@2:	lodsb
	or	al, al
	jne	@@3
	mov	byte ptr [bp+TP_END_OF_LIST], 1
	jmp	@@4
@@3:	cmp	al, 3Bh
	je	@@4
	stosb
	loop	@@2
	jmp	@@7
@@4:	mov	word ptr [bp+TP_PATH_LIST], si
	mov	al, 5Ch
	stosb
	lds	si, dword ptr [bp+TP_FILE_NAME]
@@5:	lodsb
	or	al, al
	je	@@6
	stosb
	loop	@@5
	jmp	@@7
@@6:	xor	al, al
	stosb
	push	word ptr [bp+TP_BUFFER_SEG]
	push	word ptr [bp+TP_BUFFER]
	call	LOCATE_FILE
	jae	@@8
	lds	si, dword ptr [bp+TP_PATH_LIST]
	jmp	@@1
@@7:	stc
@@8:	mov	dx, word ptr [bp+TP_BUFFER_SEG]
	mov	ax, word ptr [bp+TP_BUFFER]
	pop	si
	pop	ds
	mov	sp, bp
	pop	bp
	ret	0Eh
; LOCATE_FILE: find a file (int 21h find first, with a DTA of its own on the stack).
LOCATE_FILE:	push	bp
	mov	bp, sp
	sub	sp, 2Fh
	push	ds
	mov	ah, 2Fh
	int	21h
	mov	word ptr [bp+SF_OLD_DTA_SEG], es
	mov	word ptr [bp+SF_OLD_DTA_OFF], bx
	mov	ah, 1Ah
	push	ss
	pop	ds
	lea	dx, [bp+SF_DTA]
	int	21h
	mov	ah, 4Eh
	xor	cx, cx
	lds	dx, dword ptr [bp+SF_FILE_NAME]
	int	21h
	pushf
	mov	ds, word ptr [bp+SF_OLD_DTA_SEG]
	mov	dx, word ptr [bp+SF_OLD_DTA_OFF]
	mov	ah, 1Ah
	int	21h
	popf
	pop	ds
	mov	sp, bp
	pop	bp
	ret	4
; CHECK_ALIGN: the /A segment alignment factor: NE_ALIGNMENT_SHIFT and SEGMENT_ALIGN_MASK from it.
; bug (read, not run): for /A=1 the last loop starts with CX 0 and the mask comes out as FFFFh, a 64K alignment.
CHECK_ALIGN:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	jne	@@2
	mov	word ptr ds:[NE_ALIGNMENT_SHIFT], 4
	mov	word ptr ds:[SEGMENT_ALIGN_MASK], 0Fh
	jmp	@@5
@@1:	xor	ax, ax
	push	ax
	mov	ax, M_BAD_ALIGN_SIZE
	push	ax
	call	ERROR
	jmp	@@5
@@2:	mov	cx, word ptr ds:[NE_SEGMENT_ALIGNMENT]
	jcxz	@@1
	xor	bx, bx
@@3:	inc	bx
	shr	cx, 1
	jne	@@3
	dec	bx
	mov	word ptr ds:[NE_ALIGNMENT_SHIFT], bx
	mov	cx, bx
	mov	ax, 1
@@4:	shl	ax, 1
	loop	@@4
	dec	ax
	mov	word ptr ds:[SEGMENT_ALIGN_MASK], ax
@@5:	ret
; STORE_IMAGE_SIZE: DX:AX bytes as 512-byte pages and the bytes in the last page.
STORE_IMAGE_SIZE:	push	ax
	push	bx
	push	dx
	mov	bx, 200h
	div	bx
	mov	word ptr ds:[EXE_LAST_PAGE_BYTES], dx
	neg	dx
	adc	ax, 0
	mov	word ptr ds:[EXE_PAGE_COUNT], ax
	pop	dx
	pop	bx
	pop	ax
	ret
ifndef	IDE
DOS_CALL:	push	bx
	int	21h
	pop	bx
	cld
	jb	@@1
	ret
@@1:	push	ax
	mov	cx, 2
	push	cx
	mov	ax, 9
	push	ax
	call	FATAL
CLOSE_FILE:	or	bx, bx
	je	@@1
	cmp	bx, -1
	je	@@1
	mov	ah, 3Eh
	call	DOS_CALL
@@1:	ret
DOS_CALL_FULL:	cmp	ah, 40h
	jne	DOS_CALL
	call	DOS_CALL
	cmp	ax, cx
	je	@@1
	xor	cx, cx
	push	cx
	mov	ax, M_WRITE_FAILED
	push	ax
	call	FATAL
@@1:	ret
OPEN_INPUT:	push	ax
	push	cx
	push	dx
	int	21h
	pop	dx
	pop	cx
	pop	bx
	cld
	jb	@@1
	ret
@@1:	cmp	ax, 4
	jne	@@2
	push	bx
	push	cx
	push	ds
	mov	ds, word ptr cs:DATA_SEGMENT
	call	CLOSE_CACHED_FILES
	pop	ds
	pop	cx
	pop	ax
	jae	OPEN_INPUT
@@2:	push	ds
	push	dx
	mov	ax, 4
	push	ax
	mov	ax, 6
	push	ax
	call	FATAL
FILE_SIZE:	push	bp
	mov	bp, sp
	sub	sp, 2Fh
	push	ds
	push	bx
	push	cx
	mov	ah, 2Fh
	int	21h
	mov	word ptr [bp+SF_OLD_DTA_SEG], es
	mov	word ptr [bp+SF_OLD_DTA_OFF], bx
	mov	ah, 1Ah
	push	ss
	pop	ds
	lea	dx, [bp+SF_DTA]
	int	21h
	mov	ah, 4Eh
	xor	cx, cx
	lds	dx, dword ptr [bp+SF_FILE_NAME]
	int	21h
	jb	@@2
	mov	ax, word ptr [bp+SF_DTA+1Ah]
	mov	dx, word ptr [bp+SF_DTA+1Ch]
@@1:	mov	ds, word ptr [bp+SF_OLD_DTA_SEG]
	mov	dx, word ptr [bp+SF_OLD_DTA_OFF]
	mov	ah, 1Ah
	int	21h
	pop	cx
	pop	bx
	pop	ds
	mov	sp, bp
	pop	bp
	ret	4
@@2:	xor	ax, ax
	cwd
	jmp	@@1
endif
; how the key goes on for each kind of type: (kind, handler) for 26 kinds, then the handler for any other
TYPE_KEY_HANDLERS	db	24h
	dw	KEY_BYTE
	db	4
	dw	KEY_TYPE_AND_WORDS
	db	5
	dw	KEY_TYPE_AND_WORDS
	db	6
	dw	KEY_TYPE_AND_WORDS
	db	8
	dw	KEY_TYPE_AND_WORDS
	db	9
	dw	KEY_TYPE_AND_WORDS
	db	0Ah
	dw	KEY_TYPE_AND_WORDS
	db	0Ch
	dw	KEY_TYPE_AND_WORDS
	db	15h
	dw	KEY_TYPE_AND_BYTE
	db	16h
	dw	KEY_TYPE_AND_BYTE
	db	17h
	dw	KEY_TYPE_AND_BYTE
	db	18h
	dw	KEY_TYPE_AND_BYTE
	db	19h
	dw	KEY_TYPE_AND_BYTE
	db	34h
	dw	KEY_TYPE_AND_BYTE
	db	35h
	dw	KEY_TYPE_AND_BYTE
	db	1Ah
	dw	KEY_TYPE
	db	1Bh
	dw	KEY_WORD_AND_TYPE
	db	23h
	dw	KEY_TYPE_AND_WORD
	db	2Dh
	dw	KEY_TYPE_2D
	db	30h
	dw	KEY_TYPE_AND_NAME
	db	1Eh
	dw	KEY_IF_NAMED
	db	20h
	dw	KEY_IF_NAMED
	db	21h
	dw	KEY_IF_NAMED
	db	2Eh
	dw	KEY_IF_NAMED
	db	33h
	dw	KEY_IF_NAMED
	db	38h
	dw	KEY_IF_NAMED
	dw	KEY_NONE
; MAKE_TYPE_KEY: (/Vt) build the key of the COMENT E3h record at SI in TYPE_KEY_BUFFER: name, size, kind, and what
; follows for that kind, each type index replaced by its shared type. HASH_BUCKET becomes the sum of the parts, or
; FFFFh for a type that cannot be shared. The handlers KEY_xx are the ends of this routine.
MAKE_TYPE_KEY:	push	bp
	mov	bp, sp
	sub	sp, 4
	push	di
	push	ax
	push	bx
	push	cx
	push	dx
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	mov	word ptr ds:[TYPE_KEY_INDEX], bx
	push	ds
	pop	es
	mov	di, TYPE_KEY_BUFFER
	inc	di
	cld
	xor	ax, ax
	mov	al, byte ptr [si]
	mov	word ptr [bp+MTK_NAME_LENGTH], ax
	call	KEY_ADD_NAME
	xor	dl, dh
	lodsw
	stosw
	add	dx, ax
	lodsb
	cbw
	mov	word ptr ds:[TYPE_KEY_KIND], ax
	stosb
	xor	ah, ah
	add	dx, ax
	push	di
	mov	di, offset TYPE_KEY_HANDLERS
	push	cs
	pop	es
	mov	cx, 1Ah
@@2:	scasb
	je	@@3
	scasw
	loop	@@2
@@3:	mov	ax, word ptr es:[di]
	pop	di
	push	ax
	push	ds
	pop	es
	ret
; KEY_ADD_NAME: add a counted name to the key, as its name entry (0 when empty).
KEY_ADD_NAME:	xor	ax, ax
	lodsb
	and	ax, ax
	je	@@1
	dec	si
	push	dx
	push	word ptr ds:[CASE_SENSITIVE]
	mov	byte ptr ds:[CASE_SENSITIVE], 1
	xor	ax, ax
	call	GET_NAME_DS
	pop	ax
	mov	byte ptr ds:[CASE_SENSITIVE], al
	pop	dx
	mov	ax, bx
	push	ds
	pop	es
@@1:	add	dx, ax
	stosw
	ret
; KEY_ADD_TYPE: add a type index to the key, as the shared type; CF set when that is not known yet.
KEY_ADD_TYPE:	call	READ_KNOWN_TYPE_INDEX
	push	ds
	pop	es
	cmp	bx, -1
	je	@@1
	mov	ax, bx
	stosw
	add	dx, ax
	clc
	jmp	@@2
@@1:	stc
@@2:	ret
; KEY_ADD_WORD: add a word to the key.
KEY_ADD_WORD:	lodsw
	stosw
	add	dx, ax
	ret
; KEY_ADD_BYTE: add a byte to the key.
KEY_ADD_BYTE:	lodsb
	stosb
	xor	ah, ah
	add	dx, ax
	ret
; KEY_BYTE: kind 24h: one byte.
KEY_BYTE:	call	KEY_ADD_BYTE
	jmp	KEY_DONE
; KEY_TYPE_AND_WORDS: kinds 4, 5, 6, 8, 9, 0Ah and 0Ch: a type and four words.
KEY_TYPE_AND_WORDS:	call	KEY_ADD_TYPE
	jb	KEY_NONE
	mov	ax, bx
	stosw
	add	dx, ax
	lodsw
	add	dx, ax
	stosw
	lodsw
	add	dx, ax
	stosw
	lodsw
	add	dx, ax
	stosw
	lodsw
	add	dx, ax
	stosw
	jmp	KEY_DONE
; KEY_TYPE_AND_BYTE: kinds 15h-19h, 34h and 35h: a type and a byte.
KEY_TYPE_AND_BYTE:	call	KEY_ADD_TYPE
	jb	KEY_NONE
	call	KEY_ADD_BYTE
	jmp	KEY_DONE
; KEY_TYPE: kind 1Ah: a type.
KEY_TYPE:	call	KEY_ADD_TYPE
	jb	KEY_NONE
	jmp	KEY_DONE
; KEY_WORD_AND_TYPE: kind 1Bh: a word and a type.
KEY_WORD_AND_TYPE:	call	KEY_ADD_WORD
	jmp	KEY_TYPE
; KEY_TYPE_AND_WORD: kind 23h: a type and a word.
KEY_TYPE_AND_WORD:	call	KEY_ADD_TYPE
	jb	KEY_NONE
	call	KEY_ADD_WORD
	jmp	KEY_DONE
; KEY_TYPE_2D: kind 2Dh, as E3_TYPE_2D reads it.
KEY_TYPE_2D:	call	KEY_ADD_TYPE
	jb	KEY_NONE
	call	KEY_ADD_WORD
	mov	cl, ah
	test	cl, 1
	je	KEY_DONE
	call	KEY_ADD_TYPE
	jb	KEY_NONE
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	mov	ax, bx
	stosw
	add	dx, ax
	test	cl, 8
	jne	KEY_DONE
	call	KEY_ADD_NAME
	jmp	KEY_DONE
; KEY_TYPE_AND_NAME: kind 30h: a type and a name.
KEY_TYPE_AND_NAME:	call	KEY_ADD_TYPE
	jb	KEY_NONE
	call	KEY_ADD_NAME
	jmp	KEY_DONE
; KEY_IF_NAMED: a type with members can be shared when it has a name.
KEY_IF_NAMED:	cmp	word ptr [bp+MTK_NAME_LENGTH], 0
	jne	KEY_DONE
; KEY_NONE: no key: the type is not shared.
KEY_NONE:	mov	word ptr ds:[HASH_BUCKET], -1
	mov	di, TYPE_KEY_BUFFER
	xor	al, al
	stosb
	jmp	KEY_RETURN
; KEY_DONE: the key is complete: store its length and bucket.
KEY_DONE:ifdef	IDE
	and	dx, 3Eh
else
	and	dx, 7Eh
endif
	mov	word ptr ds:[HASH_BUCKET], dx
	mov	ax, TYPE_KEY_BUFFER
	xchg	di, ax
	sub	ax, di
	dec	ax
	stosb
; KEY_RETURN: the end of MAKE_TYPE_KEY.
KEY_RETURN:	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	di
	mov	sp, bp
	pop	bp
	ret
; FIND_TYPE: look for the type with the key in TYPE_KEY_BUFFER: CF clear and DI the type, or CF set and BX (in pool DX
; = 0, or in the hash table) the end of the chain.
FIND_TYPE:	push	si
	push	ax
	push	cx
	push	bp
	mov	si, TYPE_KEY_BUFFER
	mov	bx, word ptr ds:[HASH_BUCKET]
	add	bx, TYPE_HASH_TABLE
	mov	dx, ds
	mov	di, word ptr [bx]
	cmp	di, -1
	je	@@3
	xor	ax, ax
	lodsb
	mov	dx, si
@@1:	mov	bp, di
	mov	cx, ax
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+TYPE_POOL_SEGS>
	pop	di
	add	di, 6
	inc	di
	repe	cmpsb
	je	@@2
	mov	si, dx
	lea	bx, [bp]
	mov	di, word ptr es:[bx]
	cmp	di, -1
	jne	@@1
	xor	dx, dx
	jmp	@@3
@@2:	mov	di, bp
	pop	bp
	pop	cx
	pop	ax
	pop	si
	clc
	ret
@@3:	pop	bp
	pop	cx
	pop	ax
	pop	si
	stc
	ret
; ADD_UNSHARED_TYPE: a new type entry that is in no bucket.
ADD_UNSHARED_TYPE:	push	si
	push	ax
	push	bx
	push	cx
	push	dx
	push	bp
	mov	si, TYPE_KEY_BUFFER
	xor	ax, ax
	lodsb
	mov	cx, ax
	add	ax, 0Ah
	and	al, 0FCh
	push	bx
	mov	bx, word ptr ds:[TYPE_POOL_CURRENT]
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]
	add	di, ax
	jae	@@1
	jmp	@@3
@@1:	cmp	di, word ptr [bx]
	ja	@@3
	xchg	word ptr [bx+PL_FREE], di
	pop	bx
@@2:	push	di
	mov	ax, -1
	stosw
	stosw
	mov	ax, word ptr ds:[TYPE_KEY_KIND]
	stosb
	xor	ax, ax
	stosb
	mov	byte ptr es:[di], cl
	inc	di
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	pop	di
	pop	bp
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	si
	ret
@@3:	call	POOL_ALLOC_CHAIN
	pop	bx
	jae	@@2
	call	SHARED_DEBUG_OVERFLOW
; ADD_TYPE: a new type entry at the end of the chain that FIND_TYPE left in BX and DX.
ADD_TYPE:	push	si
	push	ax
	push	bx
	push	cx
	push	dx
	push	bp
	mov	si, TYPE_KEY_BUFFER
	xor	ax, ax
	lodsb
	mov	cx, ax
	add	ax, 0Ah
	and	al, 0FCh
	push	bx
	mov	bx, word ptr ds:[TYPE_POOL_CURRENT]
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]
	add	di, ax
	jae	@@1
	jmp	@@4
@@1:	cmp	di, word ptr [bx]
	ja	@@4
	xchg	word ptr [bx+PL_FREE], di
	pop	bx
@@2:	push	di
	mov	ax, -1
	stosw
	stosw
	mov	ax, word ptr ds:[TYPE_KEY_KIND]
	stosb
	xor	ax, ax
	stosb
	mov	byte ptr es:[di], cl
	inc	di
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	pop	di
	push	ds
	and	dx, dx
	jne	@@3
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	ds, <bx+TYPE_POOL_SEGS>
	pop	bx
@@3:	mov	word ptr [bx], di
	pop	ds
ifdef	IDE
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+TYPE_POOL_SEGS>
	pop	di
endif
	pop	bp
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	si
	ret
@@4:	call	POOL_ALLOC_CHAIN
	pop	bx
	jae	@@2
	call	SHARED_DEBUG_OVERFLOW
; READ_TYPE_INDEX: read a type index at SI, one or two bytes. Below 18h it is itself (a predefined type); else BX is
; in pass 1 the shared type, FFFFh when not known yet, and in pass 2 its number.
READ_TYPE_INDEX:	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	cmp	bx, 18h
	jb	@@5
	cmp	byte ptr ds:[LINK_PHASE], 2
	jb	@@3
	sub	bx, 18h
	push	si
	mov	si, TYPE_DATA_POOL+PL_SEG
	cmp	bx, WORD_TABLE_HALF
	jb	@@2
	sub	bx, WORD_TABLE_HALF
	mov	si, TYPE_REF_POOLS+PL_SEG
@@2:	LOADAT	es
	shl	bx, 1
	pop	si
	mov	bx, word ptr es:[bx]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+TYPE_POOL_SEGS>
	pop	bx
	mov	bx, word ptr es:[bx+TY_NUMBER]
	ret
@@3:	cmp	word ptr ds:[LAST_TYPE_REF], -1
	je	@@6
	sub	bx, 18h
	add	bx, word ptr ds:[MODULE_TYPE_REF_START]
	cmp	bx, word ptr ds:[LAST_TYPE_REF]
	ja	@@6
	push	si
	mov	si, TYPE_REF_POOLS+PL_SEG
	cmp	bx, WORD_TABLE_HALF
	jb	@@4
	sub	bx, WORD_TABLE_HALF
	mov	si, TYPE_REF_POOLS+1*POOL_STEP+PL_SEG
@@4:	LOADAT	es
	shl	bx, 1
	pop	si
	mov	bx, word ptr es:[bx]
@@5:	ret
@@6:	mov	bx, -1
	ret
; READ_KNOWN_TYPE_INDEX: the same for a key; FFFFh in pass 2 too, for a type that is not written yet.
READ_KNOWN_TYPE_INDEX:	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	cmp	bx, 18h
	jb	@@4
	cmp	word ptr ds:[LAST_TYPE_REF], -1
	je	@@5
	sub	bx, 18h
	add	bx, word ptr ds:[MODULE_TYPE_REF_START]
	cmp	bx, word ptr ds:[LAST_TYPE_REF]
	ja	@@5
	push	si
	mov	si, TYPE_REF_POOLS+PL_SEG
	cmp	bx, WORD_TABLE_HALF
	jb	@@2
	sub	bx, WORD_TABLE_HALF
	mov	si, TYPE_REF_POOLS+1*POOL_STEP+PL_SEG
@@2:	LOADAT	es
	shl	bx, 1
	pop	si
	mov	bx, word ptr es:[bx]
	cmp	byte ptr ds:[LINK_PHASE], 2
	jb	@@4
	cmp	bx, -1
	jne	@@3
	nop
@@3:	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+TYPE_POOL_SEGS>
	pop	bx
	cmp	byte ptr es:[bx+TY_WRITTEN], 0
	je	@@5
	mov	bx, word ptr es:[bx+TY_NUMBER]
@@4:	ret
@@5:	mov	bx, -1
	ret
; READ_MEMBER_LIST: (/Vt; DX 1 for an enum) add the members of the record to the type data pool, 5 bytes each: info,
; name entry, type or value. CF clear when the list is complete: AX its length, CX its bytes.
READ_MEMBER_LIST:	push	bx
	push	dx
	push	di
	mov	word ptr ds:[MEMBER_LIST_IS_ENUM], dx
	xor	dx, dx
	mov	byte ptr ds:[MEMBER_LIST_ENDED], 0
@@1:	inc	word ptr ds:[MEMBER_LIST_LENGTH]
	lodsb
	test	al, 80h
	je	@@2
	inc	byte ptr ds:[MEMBER_LIST_ENDED]
@@2:	cmp	al, 40h
	je	@@7
	cmp	al, 0C0h
	je	@@7
	push	ax
	lodsb
	cbw
	mov	bx, ax
	and	ax, ax
	je	@@3
	call	ENTER_MEMBER_NAME
@@3:	mov	cx, 5
	add	dx, cx
	mov	di, cx
	push	di
	mov	di, TYPE_DATA_POOL
	call	ALLOC_FROM_POOL
	jae	@@4
	call	FAIL_TABLE_LIMIT
@@4:	pop	ax
	stosb
	mov	ax, bx
	stosw
	cmp	word ptr ds:[MEMBER_LIST_IS_ENUM], 0
	je	@@5
	lodsw
	mov	bx, ax
	jmp	@@6
@@5:	push	di
	call	READ_TYPE_INDEX
	pop	di
	LOADTAB	es, <TYPE_DATA_SEG>
@@6:	mov	ax, bx
	stosw
	jmp	@@9
@@7:	add	dx, 5
	mov	cx, 5
	mov	di, cx
	push	di
	mov	di, TYPE_DATA_POOL
	call	ALLOC_FROM_POOL
	jae	@@8
	call	FAIL_TABLE_LIMIT
@@8:	stosb
	movsw
	movsw
@@9:	cmp	si, word ptr ds:[RECORD_END]
	jb	@@1
	cmp	byte ptr ds:[MEMBER_LIST_ENDED], 0
	je	@@10
	mov	byte ptr ds:[MEMBER_LIST_ENDED], 0
	mov	cx, word ptr ds:[MEMBER_LIST_BYTES]
	add	cx, dx
	mov	word ptr ds:[MEMBER_LIST_BYTES], 0
	mov	ax, word ptr ds:[MEMBER_LIST_LENGTH]
	mov	word ptr ds:[MEMBER_LIST_LENGTH], 0
	mov	word ptr ds:[TYPE_DATA_END], 0
	clc
	pop	di
	pop	dx
	pop	bx
	ret
@@10:	add	word ptr ds:[MEMBER_LIST_BYTES], dx
	stc
	pop	di
	pop	dx
	pop	bx
	ret
; ENTER_MEMBER_NAME: look the member's name up, with its case; BX the name entry.
ENTER_MEMBER_NAME:	inc	ax
	mov	cx, ax
	dec	si
	mov	di, TYPE_KEY_BUFFER
	push	ds
	pop	es
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	push	si
	push	dx
	mov	si, TYPE_KEY_BUFFER
	push	word ptr ds:[CASE_SENSITIVE]
	mov	byte ptr ds:[CASE_SENSITIVE], 1
	xor	ax, ax
	call	GET_NAME_DS
	pop	ax
	mov	byte ptr ds:[CASE_SENSITIVE], al
	pop	dx
	pop	si
	ret
; SKIP_MEMBER_LIST: as READ_MEMBER_LIST, without keeping anything.
SKIP_MEMBER_LIST:	push	bx
	push	dx
	push	di
	mov	word ptr ds:[MEMBER_LIST_IS_ENUM], dx
	push	si
	mov	byte ptr ds:[MEMBER_LIST_ENDED], 0
@@1:	inc	word ptr ds:[MEMBER_LIST_LENGTH]
	lodsb
	test	al, 80h
	je	@@2
	inc	byte ptr ds:[MEMBER_LIST_ENDED]
@@2:	cmp	al, 40h
	je	@@5
	cmp	al, 0C0h
	je	@@5
	lodsb
	cbw
	add	si, ax
	cmp	word ptr ds:[MEMBER_LIST_IS_ENUM], 0
	je	@@3
	lodsw
	jmp	@@4
@@3:	cmp	byte ptr [si], 80h
	sbb	si, 0FFFEh
@@4:	jmp	@@6
@@5:	add	si, 4
@@6:	cmp	si, word ptr ds:[RECORD_END]
	jb	@@1
	pop	ax
	mov	bx, si
	sub	bx, ax
	add	dx, bx
	cmp	byte ptr ds:[MEMBER_LIST_ENDED], 0
	je	@@7
	mov	byte ptr ds:[MEMBER_LIST_ENDED], 0
	mov	ax, word ptr ds:[MEMBER_LIST_LENGTH]
	mov	word ptr ds:[MEMBER_LIST_LENGTH], 0
	mov	word ptr ds:[TYPE_DATA_END], 0
	clc
	pop	di
	pop	dx
	pop	bx
	ret
@@7:	stc
	pop	di
	pop	dx
	pop	bx
	ret
; HASH_MEMBER_LIST: HASH_BUCKET of the CX bytes in the type data pool.
HASH_MEMBER_LIST:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	ds
	xor	si, si
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	ds, <si+TYPE_DATA_SEG>
	pop	si
	mov	bx, cx
@@1:	lodsb
	xor	bl, al
	rol	bx, 1
	dec	cx
	je	@@2
	lodsb
	xor	bl, al
	rol	bx, 1
	loop	@@1
@@2:	xor	bl, bh
ifdef	IDE
	and	bx, 3Eh
else
	and	bx, 7Eh
endif
	pop	ds
	mov	word ptr ds:[HASH_BUCKET], bx
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; FIND_MEMBER_LIST: look for a list equal to the one in the type data pool: CF clear and DI the list, or CF set and
; the end of the chain as in FIND_TYPE.
FIND_MEMBER_LIST:	push	si
	push	ax
	push	cx
	push	bp
	mov	bx, word ptr ds:[HASH_BUCKET]
	add	bx, LIST_HASH_TABLE
	mov	dx, ds
	mov	si, word ptr [bx]
	cmp	si, -1
	je	@@4
ifdef	IDE
	push	ax
	HOLDTAB	LOCK_BUFFER, TYPE_DATA_SEG
	pop	ax
endif
	xor	di, di
	LOADTAB	es, <TYPE_DATA_SEG>
	mov	dx, cx
	push	ds
@@1:	mov	bp, si
	mov	cx, dx
	pop	ds
	push	ds
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	ds, <si+MEMBER_LIST_POOL_SEGS>
	pop	si
	cmp	ax, word ptr [si+ML_LENGTH]
	jne	@@2
	add	si, 7
	repe	cmpsb
	je	@@3
@@2:	xor	di, di
	lea	bx, [bp]
	mov	si, word ptr [bx]
	cmp	si, -1
	jne	@@1
	pop	ds
ifdef	IDE
	HOLDTAB	UNLOCK_BUFFER, TYPE_DATA_SEG
endif
	xor	dx, dx
	jmp	@@4
@@3:	push	ds
	pop	es
	pop	ds
	mov	di, bp
	pop	bp
	pop	cx
	pop	ax
	pop	si
	clc
	ret
@@4:	pop	bp
	pop	cx
	pop	ax
	pop	si
	stc
	ret
; ADD_MEMBER_LIST: a new entry with that list, at the end of the chain.
ADD_MEMBER_LIST:	push	si
	push	ax
	push	bx
	push	cx
	push	dx
	push	bp
	push	ax
ifdef	IDE
	HOLDTAB	LOCK_BUFFER, TYPE_DATA_SEG
endif
	mov	ax, cx
	add	ax, 0Ah
	and	al, 0FCh
	push	bx
	mov	bx, word ptr ds:[MEMBER_LIST_POOL_CURRENT]
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]
	add	di, ax
	jae	@@1
	jmp	@@4
@@1:	cmp	di, word ptr [bx]
	ja	@@4
	xchg	word ptr [bx+PL_FREE], di
	pop	bx
@@2:	pop	ax
	push	di
	push	ds
	push	ax
	xor	si, si
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	ds, <si+TYPE_DATA_SEG>
	pop	si
	mov	ax, -1
	stosw
	stosw
	pop	ax
	stosw
	xor	ax, ax
	stosb
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
ifdef	IDE
	HOLDTAB	UNLOCK_BUFFER, TYPE_DATA_SEG
endif
	pop	ds
	pop	di
	push	ds
	and	dx, dx
	jne	@@3
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	ds, <bx+MEMBER_LIST_POOL_SEGS>
	pop	bx
@@3:	mov	word ptr [bx], di
	pop	ds
ifdef	IDE
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+MEMBER_LIST_POOL_SEGS>
	pop	di
endif
	pop	bp
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	si
	ret
@@4:	call	POOL_ALLOC_CHAIN
	pop	bx
	jae	@@2
	call	SHARED_DEBUG_OVERFLOW
; READ_LIST_INDEX: read the index of a member list at SI: BX the number of the shared list's first member, 0 for none.
READ_LIST_INDEX:	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	or	bx, bx
	je	@@3
	dec	bx
	add	bx, word ptr ds:[MODULE_MEMBER_START]
	push	si
	mov	si, LIST_REF_POOLS+PL_SEG
	cmp	bx, WORD_TABLE_HALF
	jb	@@2
	sub	bx, WORD_TABLE_HALF
	mov	si, LIST_REF_POOLS+1*POOL_STEP+PL_SEG
@@2:	LOADAT	es
	shl	bx, 1
	pop	si
	mov	bx, word ptr es:[bx]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+MEMBER_LIST_POOL_SEGS>
	pop	bx
	mov	bx, word ptr es:[bx+ML_NUMBER]
@@3:	ret
; PACK_TYPE_REFS: close up the module's type references, leaving out the indexes that it did not use.
PACK_TYPE_REFS:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	mov	cx, word ptr ds:[LAST_TYPE_REF]
	sub	cx, word ptr ds:[MODULE_TYPE_REF_START]
	inc	cx
	cmp	cx, 2
	jle	@@6
	mov	di, word ptr ds:[MODULE_TYPE_REF_START]
	mov	si, di
@@1:	push	di
	push	si
	mov	si, TYPE_REF_POOLS+PL_SEG
	cmp	di, WORD_TABLE_HALF
	jb	@@2
	sub	di, WORD_TABLE_HALF
	mov	si, TYPE_REF_POOLS+1*POOL_STEP+PL_SEG
@@2:	LOADAT	es
	shl	di, 1
	pop	si
	cmp	word ptr es:[di], -1
	jne	@@3
	pop	di
	inc	di
	loop	@@1
	jmp	@@5
@@3:	mov	ax, word ptr es:[di]
	mov	word ptr es:[di], -1
	mov	di, si
	push	si
	mov	si, TYPE_REF_POOLS+PL_SEG
	cmp	di, WORD_TABLE_HALF
	jb	@@4
	sub	di, WORD_TABLE_HALF
	mov	si, TYPE_REF_POOLS+1*POOL_STEP+PL_SEG
@@4:	LOADAT	es
	shl	di, 1
	pop	si
	mov	word ptr es:[di], ax
	inc	si
	pop	di
	inc	di
	loop	@@1
@@5:	mov	cx, si
	mov	ax, word ptr ds:[LAST_TYPE_REF]
	dec	si
	mov	word ptr ds:[LAST_TYPE_REF], si
	mov	si, TYPE_REF_POOLS
	call	SET_WORD_TABLE_END
@@6:	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; BUILD_MODULE_TYPES: (pass 2, /Vt) make the table in the type data pool that gives the shared type of each type index
; of the module; a type that takes two indexes leaves the second one FFFFh.
BUILD_MODULE_TYPES:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	mov	ax, word ptr ds:[MODULE_TYPE_REF_COUNT]
	cmp	ax, 0
	je	@@5
	mov	word ptr ds:[TYPE_DATA_END], 0
	mov	cx, ax
	shl	ax, 1
	shl	ax, 1
	mov	di, ax
	push	di
	mov	di, TYPE_DATA_POOL
	call	ALLOC_FROM_POOL
	jae	@@1
	call	FAIL_TABLE_LIMIT
@@1:	xor	si, si
	mov	di, word ptr ds:[MODULE_TYPE_REF_START]
@@2:	push	di
	push	si
	mov	si, TYPE_REF_POOLS+PL_SEG
	cmp	di, WORD_TABLE_HALF
	jb	@@3
	sub	di, WORD_TABLE_HALF
	mov	si, TYPE_REF_POOLS+1*POOL_STEP+PL_SEG
@@3:	LOADAT	es
	shl	di, 1
	pop	si
	mov	bx, word ptr es:[di]
	mov	di, si
	push	si
	mov	si, TYPE_DATA_POOL+PL_SEG
	cmp	di, WORD_TABLE_HALF
	jb	@@4
	sub	di, WORD_TABLE_HALF
	mov	si, TYPE_REF_POOLS+PL_SEG
@@4:	LOADAT	es
	shl	di, 1
	pop	si
	mov	word ptr es:[di], bx
	mov	word ptr es:[di+2], -1
	mov	di, bx
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+TYPE_POOL_SEGS>
	pop	di
	xor	ax, ax
	mov	al, byte ptr es:[di+TY_KIND]
	mov	bx, offset TYPE_COUNT_BYTES
	xlat	cs:[bx]
	cbw
	add	si, ax
	pop	di
	inc	di
	loop	@@2
@@5:	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
CODE_END
	end
