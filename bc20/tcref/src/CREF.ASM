; CREF.ASM: reading TASM's .XRF files into the symbol and module tables and driving the
; reports (cref).
;
; Memory is a heap of paragraphs: free blocks are kept in a list sorted by
; address, starting at HEAP_FIRST, each with a HEAP_BLOCK header. The list walks
; keep DS:BX at the link to update: DATA:HEAP_FIRST first, then block:HB_NEXT.
; Names live in a hash table of segments: each name is a counted string at the
; start of its own paragraphs, so a segment identifies it. The XRF records go
; into growable tables (a TABLE header in DATA, the entries in one heap block):
; FILE_TABLE (a name segment per source file), SYMBOL_TABLE (SYMBOL_ENTRY) and
; REFERENCE_TABLE (XREF); SYMBOL_INDEX and REFERENCE_INDEX hold the entries'
; offsets, which are heap-sorted for the report.

HEAP_BLOCK	struc			; a free block's header
HB_NEXT		dw	?		; the segment of the next free block, or 0
HB_SIZE		dw	?		; this block's size in paragraphs
HEAP_BLOCK	ends

TABLE		struc			; a growable table, in DATA
TBL_NEXT	dw	?		; the offset of the next new entry
TBL_SEGMENT	dw	?		; the entries' segment
TBL_BYTES	dw	?		; the room, in bytes
TBL_PARAS	dw	?		; and in paragraphs
TBL_COUNT	dw	?		; the number of entries
TABLE		ends

SYMBOL_ENTRY	struc			; SYMBOL_TABLE
SYM_NAME	dw	?		; the name's segment
SYM_FLAGS	db	?		; the record's flag byte (nonzero: public, inferred
				; from the global report taking only those)
SYM_FIRST_REF	dw	?		; its first reference (an index in REFERENCE_TABLE)
SYM_REF_COUNT	dw	?		; the number of references
SYMBOL_ENTRY	ends

XREF		struc			; REFERENCE_TABLE
XREF_FILE	dw	?		; the source file (an index in FILE_TABLE)
XREF_LINE	dw	?		; the line number
XREF_FLAGS	db	?		; nonzero: the symbol is defined here
XREF		ends

NAME_LENGTH	equ	0		; a name's first byte: its length
HASH_STEP	equ	6		; a collision tries three slots further on
NAME_RESERVE	equ	800h		; names are carved from blocks of 800h paragraphs
; Two words past the end of DATA, at MODULE_NAME+100h and +102h: in the bottom
; of the stack area (SS = DATA, SP starts at 102Ah), far below where the stack
; ever reaches. The source probably declared them after a 256-byte MODULE_NAME.
FILE_BASE	equ	0C26h		; the first FILE_TABLE index of the XRF file
MODULE_SEGMENT	equ	0C28h		; the segment of the module's name, or 0


	public	HEAP_INIT, HEAP_FREE_SPACE, HEAP_ALLOC, HEAP_ALLOC_UPTO, CREF_INIT, CREF_FINISH, QUEUE_XRF_FILE, cref
	public	XRF_SKIP_RECORD, XRF_FILE_RECORD, XRF_PUBLIC_SYMBOL, XRF_MODULE_RECORD, XRF_ANY_SYMBOL
	extrn	NO_REF_FILE:far
	extrn	BEGIN_REPORT:far
	extrn	CLOSE_REF_FILE:far
	extrn	END_REPORT:far
	extrn	GLOBAL_REPORT_HEADING:far
	extrn	NEW_PAGE:far
	extrn	MODULE_REPORT_HEADING:far
	extrn	NEW_PAGE_2:far
	extrn	PUT_SYMBOL_NAME:far
	extrn	PUT_DEFINITION:far
	extrn	PUT_REFERENCES:far
	extrn	END_SYMBOL:far
	extrn	XRF_LIST_INIT:near
	extrn	CLOSE_XRF_FILE:near
	extrn	RECLAIM_NONE:near
	extrn	FOR_EACH_XRF_FILE:near
	extrn	ADD_XRF_FILE:near
	extrn	OPEN_XRF_FILE:near
	extrn	READ_XRF_RECORD:near
	locals
DATA	segment word public 'DATA'
	extrn	SAVED_SP:byte
	extrn	REPORT_OPTIONS:byte
	extrn	ERROR_CODE:byte
	extrn	HEAP_FIRST:byte
	extrn	HASH_SEGMENT:byte
	extrn	HASH_SIZE:byte
	extrn	HASH_FREE:byte
	extrn	HASH_MASK:byte
	extrn	RESERVE_SIZE:byte
	extrn	RESERVE_SEGMENT:byte
	extrn	FILE_TABLE:byte
	extrn	FILE_TABLE_SEGMENT:byte
	extrn	FILE_TABLE_SIZE:byte
	extrn	FILE_COUNT:byte
	extrn	SYMBOL_TABLE:byte
	extrn	SYMBOL_TABLE_SEGMENT:byte
	extrn	SYMBOL_TABLE_SIZE:byte
	extrn	SYMBOL_COUNT:byte
	extrn	REFERENCE_TABLE:byte
	extrn	REFERENCE_TABLE_SEGMENT:byte
	extrn	REFERENCE_TABLE_SIZE:byte
	extrn	REFERENCE_COUNT:byte
	extrn	SYMBOL_INDEX:byte
	extrn	SYMBOL_INDEX_SEGMENT:byte
	extrn	SYMBOL_INDEX_SIZE:byte
	extrn	SYMBOL_INDEX_COUNT:byte
	extrn	REFERENCE_INDEX:byte
	extrn	REFERENCE_INDEX_SEGMENT:byte
	extrn	REFERENCE_INDEX_SIZE:byte
	extrn	REFERENCE_INDEX_COUNT:byte
	extrn	MODULE_NAME:byte
	extrn	XRF_GLOBAL_HANDLERS:word
	extrn	XRF_MODULE_HANDLERS:word
DATA	ends

CODE	segment word public 'CODE'
	assume	cs:CODE,ds:DATA
; Makes the AX:0 block of CX paragraphs the whole heap.
HEAP_INIT:	mov	word ptr HEAP_FIRST, ax
	mov	es, ax
	mov	word ptr es:[HB_NEXT], 0
	mov	word ptr es:[HB_SIZE], cx
	retf
; Returns in AX the free paragraphs in all.
HEAP_FREE_SPACE:	xor	ax, ax
	mov	cx, word ptr HEAP_FIRST
@@1:	jcxz	@@2
	mov	es, cx
	add	ax, word ptr es:[HB_SIZE]
	mov	cx, word ptr es:[HB_NEXT]
	jmp	short @@1
@@2:	retf
; Allocates AX paragraphs (the first free block big enough, split), returning
; the segment in AX; reclaims memory, or gives the fatal "Out of memory".
HEAP_ALLOC:	push	bx
	push	dx
	push	es
	push	ds
@@3:	mov	bx, offset HEAP_FIRST
@@1:	mov	dx, word ptr [bx]
	and	dx, dx
	je	@@2
	mov	es, dx
	cmp	word ptr es:[HB_SIZE], ax
	je	@@4
	jae	@@5
	mov	ds, dx
	mov	bx, HB_NEXT
	jmp	short @@1
@@2:	pop	ds
	push	ds
	call	RECLAIM_MEMORY
	jae	@@3
	mov	byte ptr ERROR_CODE, 1
	mov	sp, word ptr SAVED_SP
	retf
@@4:	mov	ax, word ptr es:[HB_NEXT]
	mov	word ptr [bx], ax
	mov	ax, es
	jmp	short @@6
@@5:	add	dx, ax
	mov	word ptr [bx], dx
	mov	ds, dx
	mov	bx, word ptr es:[HB_NEXT]
	mov	word ptr ds:[HB_NEXT], bx
	mov	bx, word ptr es:[HB_SIZE]
	sub	bx, ax
	mov	word ptr ds:[HB_SIZE], bx
	mov	ax, es
@@6:	pop	ds
	pop	es
	pop	dx
	pop	bx
	retf
; Frees the DX paragraphs at AX, merging them with the free blocks around.
HEAP_FREE:	push	ax
	push	bx
	push	cx
	push	dx
	push	es
	add	dx, ax
	mov	bx, offset HEAP_FIRST
@@4:	mov	cx, word ptr [bx]
@@3:	mov	es, cx
	jcxz	@@5
	cmp	dx, cx
	jb	@@5
	je	@@2
	add	cx, word ptr es:[HB_SIZE]
	cmp	cx, ax
	je	@@1
	mov	cx, es
	mov	ds, cx
	mov	bx, HB_NEXT
	jmp	short @@4
@@1:	mov	ax, es
	mov	cx, word ptr es:[HB_NEXT]
	mov	word ptr [bx], cx
	jmp	short @@3
@@2:	add	dx, word ptr es:[HB_SIZE]
	mov	cx, word ptr es:[HB_NEXT]
	mov	word ptr [bx], cx
	jmp	short @@3
@@5:	mov	word ptr [bx], ax
	sub	dx, ax
	mov	ds, ax
	mov	word ptr ds:[HB_SIZE], dx
	mov	word ptr ds:[HB_NEXT], es
	push	ss
	pop	ds
	pop	es
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	retf
; Frees all but the first CX paragraphs of the DX at AX (never called).
HEAP_FREE_TAIL:	add	ax, cx
	sub	dx, cx
	jmp	short HEAP_FREE
; Part of HEAP_RESIZE: nothing fits; reclaim memory and look again, or fail.
HEAP_FULL:	push	bx
	push	dx
	call	RECLAIM_MEMORY
	pop	dx
	pop	bx
	jae	HEAP_RESIZE_SCAN
	mov	byte ptr ERROR_CODE, 1
	mov	sp, word ptr SAVED_SP
	retf
; Resizes the block at BX of DX paragraphs to at least AX, up to CX: in place
; when a free block next to it makes room, else by moving it; AX = the
; segment, CX = the size. Freeing a block overwrites its first four bytes with
; a HEAP_BLOCK header, so they are saved around it.
HEAP_RESIZE:	push	es
	push	cx
HEAP_RESIZE_SCAN:	mov	cx, word ptr HEAP_FIRST	; walk the free list from the start
HEAP_RESIZE_NEXT:	jcxz	HEAP_FULL	; CX = the next free block
	mov	es, cx
	cmp	cx, bx
	jae	HEAP_RESIZE_BEFORE
	cmp	word ptr es:[HB_SIZE], ax
	jae	HEAP_RESIZE_MOVE
	add	cx, word ptr es:[HB_SIZE]
	cmp	cx, bx
	je	HEAP_RESIZE_JOIN
HEAP_RESIZE_SKIP:	mov	cx, word ptr es:[HB_NEXT]	; on to the next free block
	jmp	short HEAP_RESIZE_NEXT
HEAP_RESIZE_BEFORE:	sub	cx, dx	; a free block at or past the block
	cmp	cx, bx
	je	@@1
	cmp	word ptr es:[HB_SIZE], ax
	jae	HEAP_RESIZE_MOVE
	jmp	short HEAP_RESIZE_SKIP
@@1:	mov	cx, dx
	add	cx, word ptr es:[HB_SIZE]
	cmp	cx, ax
	jb	HEAP_RESIZE_SKIP
	pop	cx
	mov	es, bx
	push	word ptr es:[HB_NEXT]
	push	word ptr es:[HB_SIZE]
	push	ax
	mov	ax, bx
	push	cs
	call	HEAP_FREE
	pop	ax
	push	cs
	call	HEAP_ALLOC_UPTO
	mov	es, ax
	pop	word ptr es:[HB_SIZE]
	pop	word ptr es:[HB_NEXT]
	pop	es
	retf
HEAP_RESIZE_JOIN:	push	ax	; a free block just before the block
	mov	ax, word ptr es:[HB_SIZE]
	add	ax, dx
	push	es
	mov	cx, word ptr es:[HB_NEXT]
	mov	es, cx
	sub	cx, dx
	cmp	cx, bx
	jne	@@1
	add	ax, word ptr es:[HB_SIZE]
@@1:	pop	es
	mov	cx, ax
	pop	ax
	cmp	cx, ax
	jb	HEAP_RESIZE_SKIP
HEAP_RESIZE_MOVE:	pop	cx	; move the block into the free space at ES
	push	si
	push	di
	mov	di, es
	mov	es, bx
	push	word ptr es:[HB_NEXT]
	push	word ptr es:[HB_SIZE]
	push	ax
	mov	ax, bx
	push	cs
	call	HEAP_FREE
	pop	ax
	push	cx
	push	ds
	mov	es, di
	mov	ds, bx
	mov	cx, dx
	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	sub	cx, 2
	mov	si, size HEAP_BLOCK
	mov	di, si
	cld
	rep movsw
	pop	ds
	pop	cx
	push	cs
	call	HEAP_ALLOC_UPTO
	mov	es, ax
	pop	word ptr es:[HB_SIZE]
	pop	word ptr es:[HB_NEXT]
	pop	di
	pop	si
	pop	es
	retf
; Returns in AX the size of the biggest free block (never called).
HEAP_LARGEST_FREE:	xor	ax, ax
	mov	cx, word ptr HEAP_FIRST
@@2:	jcxz	@@3
	mov	es, cx
	cmp	ax, word ptr es:[HB_SIZE]
	jae	@@1
	mov	ax, word ptr es:[HB_SIZE]
@@1:	mov	cx, word ptr es:[HB_NEXT]
	jmp	short @@2
@@3:	retf
	nop
; Allocates at least AX paragraphs and up to CX, from the first free block that
; has AX: AX = the segment, CX = the size.
HEAP_ALLOC_UPTO:	push	bx
	push	dx
	push	es
	push	ds
@@3:	mov	bx, offset HEAP_FIRST
@@1:	mov	dx, word ptr [bx]
	and	dx, dx
	je	@@2
	mov	es, dx
	cmp	word ptr es:[HB_SIZE], ax
	je	@@4
	jae	HEAP_ALLOC_SPLIT
	mov	ds, dx
	mov	bx, HB_NEXT
	jmp	short @@1
@@2:	pop	ds
	push	ds
	call	RECLAIM_MEMORY
	jae	@@3
	mov	byte ptr ERROR_CODE, 1
	mov	sp, word ptr SAVED_SP
	retf
@@4:	mov	cx, ax
HEAP_ALLOC_WHOLE:	mov	ax, word ptr es:[HB_NEXT]	; take the whole free block
	mov	word ptr [bx], ax
	mov	ax, es
	jmp	short HEAP_ALLOC_DONE
HEAP_ALLOC_SPLIT:	cmp	word ptr es:[HB_SIZE], cx	; take the front of a bigger block
	je	HEAP_ALLOC_WHOLE
	jae	@@1
	mov	cx, ax
@@1:	add	dx, cx
	mov	word ptr [bx], dx
	mov	ds, dx
	mov	bx, word ptr es:[HB_NEXT]
	mov	word ptr ds:[HB_NEXT], bx
	mov	bx, word ptr es:[HB_SIZE]
	sub	bx, cx
	mov	word ptr ds:[HB_SIZE], bx
	mov	ax, es
HEAP_ALLOC_DONE:	pop	ds	; AX = the segment
	pop	es
	pop	dx
	pop	bx
	retf
; Allocates and clears the hash table: BX slots rounded up to a power of two.
HASH_TABLE_INIT:	mov	word ptr RESERVE_SIZE, 0
	mov	ax, bx
	mov	cl, 0FFh
@@1:	inc	cl
	shl	ax, 1
	jae	@@1
	mov	ax, 0FFFFh
	shr	ax, cl
	mov	word ptr HASH_MASK, ax
	shl	word ptr HASH_MASK, 1
	inc	ax
	mov	word ptr HASH_SIZE, ax
	mov	word ptr HASH_FREE, ax
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	nosmart
	call	far ptr HEAP_ALLOC
	smart
	mov	word ptr HASH_SEGMENT, ax
	mov	cx, word ptr HASH_SIZE
	mov	es, ax
	xor	bx, bx
	xor	ax, ax
@@2:	mov	word ptr es:[bx], ax
	add	bx, 2
	loop	@@2
	ret
; Gives back what is left of the name reserve; CF if there was none.
FREE_RESERVE:	mov	dx, word ptr RESERVE_SIZE
	and	dx, dx
	je	@@1
	mov	ax, word ptr RESERVE_SEGMENT
	nosmart
	call	far ptr HEAP_FREE
	smart
	mov	word ptr RESERVE_SIZE, 0
	clc
	ret
@@1:	stc
	ret
; Looks up the counted name at SI (upper-cased in place unless /c), adding it
; when it is new; ES = the name's segment. A full table is the fatal "Maximum
; hash space exceeded".
HASH_NAME:	mov	bx, si
	lodsb
	mov	ch, al
	xor	bp, bp
	and	al, al
	je	@@4
	mov	cl, 5
	test	byte ptr REPORT_OPTIONS, 1
	jne	@@3
	mov	ax, ss
	mov	es, ax
	mov	di, si
@@2:	lodsb
	cmp	al, 'a'
	jb	@@1
	cmp	al, 'z'+1
	jae	@@1
	sub	al, 'a'-'A'
@@1:	stosb
	cbw
	rol	bp, cl
	xor	bp, ax
	dec	ch
	jne	@@2
	jmp	short @@4
@@3:	lodsb
	cbw
	rol	bp, cl
	xor	bp, ax
	dec	ch
	jne	@@3
@@4:	mov	si, bx
	shl	bp, 1
@@9:	mov	es, word ptr HASH_SEGMENT
	and	bp, word ptr HASH_MASK
	mov	cx, word ptr es:[bp]
	jcxz	@@10
	push	bp
	mov	es, cx
	mov	cl, byte ptr [si]
	cmp	cl, byte ptr es:[NAME_LENGTH]
	jne	@@8
	mov	ax, si
	inc	si
	xor	ch, ch
	mov	di, 1
	shr	cx, 1
	jb	@@5
	repe cmpsw
	jne	@@7
	jmp	short @@6
@@5:	repe cmpsw
	jne	@@7
	cmpsb
	jne	@@7
@@6:	pop	bp
	mov	es, word ptr HASH_SEGMENT
	mov	es, word ptr es:[bp]
	ret
@@7:	mov	si, ax
@@8:	pop	bp
	add	bp, HASH_STEP
	jmp	short @@9
@@10:	mov	al, byte ptr [si]
	xor	ah, ah
	add	ax, 10h
	mov	cl, 4
	shr	ax, cl
	mov	dx, ax
	cmp	word ptr RESERVE_SIZE, ax
	jae	@@11
	mov	cx, NAME_RESERVE
	nosmart
	call	far ptr HEAP_ALLOC_UPTO
	smart
	mov	word ptr RESERVE_SEGMENT, ax
	mov	word ptr RESERVE_SIZE, cx
@@11:	mov	ax, word ptr RESERVE_SEGMENT
	add	word ptr RESERVE_SEGMENT, dx
	sub	word ptr RESERVE_SIZE, dx
	mov	word ptr es:[bp], ax
	mov	es, ax
	mov	di, 0
	mov	cl, byte ptr [si]
	xor	ch, ch
	inc	cx
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	dec	word ptr HASH_FREE
	je	@@12
	ret
@@12:	mov	byte ptr ERROR_CODE, 4
	mov	sp, word ptr SAVED_SP
	stc
	retf
; Points SI at a name: offset 0 of its segment.
INPUT_START:	mov	si, 0
	ret
; Starts: no REF file, no XRF files, the hash table of BX slots.
CREF_INIT:	push	bx
	nosmart
	call	far ptr NO_REF_FILE
	smart
	call	XRF_LIST_INIT
	pop	bx
	jmp	HASH_TABLE_INIT
; Closes the REF and XRF files.
CREF_FINISH:	nosmart
	call	far ptr CLOSE_REF_FILE
	smart
	jmp	CLOSE_XRF_FILE
; Finds memory when the heap is out of it: the name reserve, then RECLAIM_NONE.
RECLAIM_MEMORY:	push	ax
	push	cx
	push	si
	push	di
	push	bp
	call	FREE_RESERVE
	jae	@@1
	call	RECLAIM_NONE
@@1:	pop	bp
	pop	di
	pop	si
	pop	cx
	pop	ax
	ret
; Queues the XRF file named at DX.
QUEUE_XRF_FILE:	jmp	ADD_XRF_FILE
; Writes the REF file: sets up the tables, the global report, then with /r a
; report per XRF file.
cref:	nosmart
	call	far ptr BEGIN_REPORT
	smart
	mov	bx, offset FILE_TABLE
	mov	ax, 100h
	call	TABLE_INIT
	mov	bx, offset SYMBOL_TABLE
	mov	ax, 100h
	call	TABLE_INIT
	mov	bx, offset REFERENCE_TABLE
	mov	ax, 200h
	call	TABLE_INIT
	mov	bx, offset SYMBOL_INDEX
	mov	ax, 80h
	call	TABLE_INIT
	mov	bx, offset REFERENCE_INDEX
	mov	ax, 40h
	call	TABLE_INIT
	call	GLOBAL_REPORT
	test	byte ptr REPORT_OPTIONS, 2
	je	@@1
	call	MODULE_REPORTS
@@1:	nosmart
	call	far ptr END_REPORT
	smart
	ret
; The global report: every XRF file's public symbols, sorted.
GLOBAL_REPORT:	mov	si, offset READ_GLOBAL_XRF
	call	FOR_EACH_XRF_FILE
	nosmart
	call	far ptr GLOBAL_REPORT_HEADING
	smart
	call	REPORT_SYMBOLS
	nosmart
	call	far ptr NEW_PAGE
	smart
	ret
; Compares the symbols at SI and DI for HEAP_SORT: by name (CF: SI first), and
; one name's symbols by their order in the table.
COMPARE_SYMBOLS:	push	ax
	push	es
	mov	es, word ptr SYMBOL_TABLE_SEGMENT
	mov	ax, word ptr es:[si].SYM_NAME
	cmp	ax, word ptr es:[di].SYM_NAME
	je	@@5
	push	si
	push	di
	push	cx
	push	ds
	mov	es, word ptr es:[di].SYM_NAME
	call	INPUT_START
	mov	ds, ax
	push	si
	call	INPUT_START
	pop	di
	mov	ah, byte ptr es:[di]
	mov	cl, ah
	inc	di
	lodsb
	xor	ch, ch
	cmp	cl, al
	jb	@@3
	mov	cl, al
@@3:	repe cmpsb
	pop	ds
	pop	cx
	pop	di
	pop	si
	pop	es
	je	@@4
	pop	ax
	ret
@@4:	cmp	al, ah
	pop	ax
	ret
@@5:	cmp	si, di
	pop	es
	pop	ax
	ret
; Reads the XRF file of the node at ES into the global tables, its file
; numbers following the files read before; stops at a bad record type.
READ_GLOBAL_XRF:	call	OPEN_XRF_FILE
	jb	XRF_SKIP_RECORD
	mov	bx, word ptr FILE_COUNT
	mov	word ptr ds:[FILE_BASE], bx
@@6:	call	READ_XRF_RECORD
	jb	XRF_SKIP_RECORD
	cmp	al, 4
	jae	XRF_SKIP_RECORD
	xor	ah, ah
	shl	ax, 1
	mov	bx, ax
	call	word ptr XRF_GLOBAL_HANDLERS[bx]
	jmp	short @@6
; A record that is not wanted.
XRF_SKIP_RECORD:	ret
; A source file name record: adds the name to FILE_TABLE.
XRF_FILE_RECORD:	call	HASH_NAME
	mov	ax, es
@@8:	les	di, dword ptr FILE_TABLE
	mov	bx, di
	add	bx, 2
	jb	@@9
	cmp	bx, -10h
	jae	@@9
	cmp	word ptr FILE_TABLE_SIZE, bx
	jae	@@10
	mov	bx, offset FILE_TABLE
	push	ax
	push	cx
	mov	cx, 40h
	mov	ax, 2
	call	TABLE_GROW
	pop	cx
	pop	ax
	jmp	short @@8
@@9:	mov	byte ptr ERROR_CODE, 5
	stc
	mov	sp, word ptr SAVED_SP
	retf
@@10:	mov	word ptr FILE_TABLE, bx
	mov	bx, word ptr FILE_COUNT
	inc	word ptr FILE_COUNT
	mov	word ptr es:[di], ax
	ret
; A symbol record, for a module's report: every symbol.
XRF_ANY_SYMBOL:	add	cx, si
	lodsb
	jmp	short ADD_SYMBOL
; A symbol record, for the global report: only the public ones (flag byte set).
XRF_PUBLIC_SYMBOL:	add	cx, si
	lodsb
	and	al, al
	jne	ADD_SYMBOL
	ret
; Adds the symbol record at SI (name, then AL = its flag byte; CX = the record's
; end) to SYMBOL_TABLE, and its references (flag byte, file number in one byte or
; two with the top bit set, line, a word not used) to REFERENCE_TABLE.
ADD_SYMBOL:	push	cx
	push	ax
	call	HASH_NAME
	pop	dx
	pop	cx
	mov	ax, es
@@12:	les	di, dword ptr SYMBOL_TABLE
	mov	bx, di
	add	bx, size SYMBOL_ENTRY
	jb	@@13
	cmp	bx, -10h
	jae	@@13
	cmp	word ptr SYMBOL_TABLE_SIZE, bx
	jae	@@14
	mov	bx, offset SYMBOL_TABLE
	push	ax
	push	cx
	mov	cx, 200h
	mov	ax, size SYMBOL_ENTRY
	call	TABLE_GROW
	pop	cx
	pop	ax
	jmp	short @@12
@@13:	mov	byte ptr ERROR_CODE, 5
	stc
	mov	sp, word ptr SAVED_SP
	retf
@@14:	mov	word ptr SYMBOL_TABLE, bx
	mov	bx, word ptr SYMBOL_COUNT
	inc	word ptr SYMBOL_COUNT
	mov	byte ptr es:[di].SYM_FLAGS, dl
	mov	word ptr es:[di].SYM_NAME, ax
	mov	bx, word ptr REFERENCE_COUNT
	mov	word ptr es:[di].SYM_FIRST_REF, bx
	push	di
	push	es
@@19:	cmp	si, cx
	jae	@@20
@@15:	les	di, dword ptr REFERENCE_TABLE
	mov	bx, di
	add	bx, size XREF
	jb	@@16
	cmp	bx, -10h
	jae	@@16
	cmp	word ptr REFERENCE_TABLE_SIZE, bx
	jae	@@17
	mov	bx, offset REFERENCE_TABLE
	push	ax
	push	cx
	mov	cx, 200h
	mov	ax, size XREF
	call	TABLE_GROW
	pop	cx
	pop	ax
	jmp	short @@15
@@16:	mov	byte ptr ERROR_CODE, 5
	stc
	mov	sp, word ptr SAVED_SP
	retf
@@17:	mov	word ptr REFERENCE_TABLE, bx
	mov	bx, word ptr REFERENCE_COUNT
	inc	word ptr REFERENCE_COUNT
	lodsb
	mov	byte ptr es:[di].XREF_FLAGS, al
	lodsb
	xor	ah, ah
	and	al, al
	jns	@@18
	and	al, 7Fh
	mov	ah, al
	lodsb
@@18:	add	ax, word ptr ds:[FILE_BASE]
	dec	ax
	mov	word ptr es:[di].XREF_FILE, ax
	lodsw
	mov	word ptr es:[di].XREF_LINE, ax
	lodsw
	jmp	short @@19
@@20:	pop	es
	pop	di
	mov	bx, word ptr REFERENCE_COUNT
	sub	bx, word ptr es:[di].SYM_FIRST_REF
	mov	word ptr es:[di].SYM_REF_COUNT, bx
	ret
; A module name record: notes the name for the module's report.
XRF_MODULE_RECORD:	call	HASH_NAME
	mov	word ptr ds:[MODULE_SEGMENT], es
	ret
; The module reports, one per XRF file. They set the /c bit: names are kept
; and compared with their case from here on.
MODULE_REPORTS:	or	byte ptr REPORT_OPTIONS, 1
	mov	word ptr ds:[FILE_BASE], 0
	mov	si, offset READ_MODULE_XRF
	jmp	FOR_EACH_XRF_FILE
; One module's report: empties the tables, reads the XRF file of the node at ES
; (all its symbols) and reports them under the module's name.
READ_MODULE_XRF:	call	OPEN_XRF_FILE
	jb	@@25
	xor	ax, ax
	mov	word ptr FILE_TABLE, ax
	mov	word ptr FILE_COUNT, ax
	xor	ax, ax
	mov	word ptr SYMBOL_TABLE, ax
	mov	word ptr SYMBOL_COUNT, ax
	xor	ax, ax
	mov	word ptr REFERENCE_TABLE, ax
	mov	word ptr REFERENCE_COUNT, ax
	xor	ax, ax
	mov	word ptr SYMBOL_INDEX, ax
	mov	word ptr SYMBOL_INDEX_COUNT, ax
	xor	ax, ax
	mov	word ptr REFERENCE_INDEX, ax
	mov	word ptr REFERENCE_INDEX_COUNT, ax
	mov	word ptr ds:[MODULE_SEGMENT], 0
@@22:	call	READ_XRF_RECORD
	jb	@@23
	cmp	al, 4
	jae	@@22
	xor	ah, ah
	shl	ax, 1
	mov	bx, ax
	call	word ptr XRF_MODULE_HANDLERS[bx]
	jmp	short @@22
@@23:	mov	dx, offset MODULE_NAME
	mov	byte ptr MODULE_NAME, 0
	mov	ax, word ptr ds:[MODULE_SEGMENT]
	and	ax, ax
	je	@@24
	call	COPY_NAME
@@24:	nosmart
	call	far ptr MODULE_REPORT_HEADING
	smart
	call	REPORT_SYMBOLS
	nosmart
	call	far ptr NEW_PAGE_2
	smart
@@25:	ret
; Reports the symbols: indexes and sorts SYMBOL_TABLE, then for each name gathers
; the references of all its symbols, and prints it with PRINT_SYMBOL.
REPORT_SYMBOLS:	xor	ax, ax
	mov	word ptr SYMBOL_INDEX, ax
	mov	word ptr SYMBOL_INDEX_COUNT, ax
	mov	bx, word ptr SYMBOL_COUNT
	mov	cx, bx
	mov	es, word ptr SYMBOL_TABLE_SEGMENT
	xor	di, di
	mov	ax, di
	and	cx, cx
	jne	@@29
	ret
@@29:	les	di, dword ptr SYMBOL_INDEX
	mov	bx, di
	add	bx, 2
	jb	@@27
	cmp	bx, -10h
	jae	@@27
	cmp	word ptr SYMBOL_INDEX_SIZE, bx
	jae	@@28
	mov	bx, offset SYMBOL_INDEX
	push	ax
	push	cx
	mov	cx, 40h
	mov	ax, 2
	call	TABLE_GROW
	pop	cx
	pop	ax
	jmp	short @@29
@@27:	mov	byte ptr ERROR_CODE, 5
	stc
	mov	sp, word ptr SAVED_SP
	retf
@@28:	mov	word ptr SYMBOL_INDEX, bx
	mov	bx, word ptr SYMBOL_INDEX_COUNT
	inc	word ptr SYMBOL_INDEX_COUNT
	mov	word ptr es:[di], ax
	add	ax, size SYMBOL_ENTRY
	loop	@@29
	mov	es, word ptr SYMBOL_INDEX_SEGMENT
	mov	di, word ptr SYMBOL_INDEX
	mov	bp, offset COMPARE_SYMBOLS
	call	HEAP_SORT
	mov	bx, word ptr SYMBOL_INDEX_COUNT
	mov	cx, bx
	mov	es, word ptr SYMBOL_INDEX_SEGMENT
	xor	di, di
@@36:	push	cx
	push	di
	mov	di, word ptr es:[di]
	mov	si, di
	mov	es, word ptr SYMBOL_TABLE_SEGMENT
	xor	ax, ax
	mov	word ptr REFERENCE_INDEX, ax
	mov	word ptr REFERENCE_INDEX_COUNT, ax
@@34:	mov	cx, word ptr es:[di].SYM_REF_COUNT
	mov	bx, word ptr es:[di].SYM_FIRST_REF
	mov	es, word ptr REFERENCE_TABLE_SEGMENT
	xor	di, di
	add	di, bx
	shl	bx, 1
	shl	bx, 1
	add	di, bx
	jcxz	@@33
	mov	ax, di
@@32:	les	di, dword ptr REFERENCE_INDEX
	mov	bx, di
	add	bx, 2
	jb	@@30
	cmp	bx, -10h
	jae	@@30
	cmp	word ptr REFERENCE_INDEX_SIZE, bx
	jae	@@31
	mov	bx, offset REFERENCE_INDEX
	push	ax
	push	cx
	mov	cx, 40h
	mov	ax, 2
	call	TABLE_GROW
	pop	cx
	pop	ax
	jmp	short @@32
@@30:	mov	byte ptr ERROR_CODE, 5
	stc
	mov	sp, word ptr SAVED_SP
	retf
@@31:	mov	word ptr REFERENCE_INDEX, bx
	mov	bx, word ptr REFERENCE_INDEX_COUNT
	inc	word ptr REFERENCE_INDEX_COUNT
	mov	word ptr es:[di], ax
	add	ax, size XREF
	loop	@@32
@@33:	pop	di
	pop	cx
	add	di, 2
	dec	cx
	push	cx
	push	di
	je	@@35
	mov	es, word ptr SYMBOL_INDEX_SEGMENT
	mov	di, word ptr es:[di]
	mov	es, word ptr SYMBOL_TABLE_SEGMENT
	mov	dx, word ptr es:[si].SYM_NAME
	cmp	dx, word ptr es:[di].SYM_NAME
	je	@@34
@@35:	mov	es, word ptr SYMBOL_TABLE_SEGMENT
	mov	di, si
	call	PRINT_SYMBOL
	pop	di
	pop	cx
	mov	es, word ptr SYMBOL_INDEX_SEGMENT
	and	cx, cx
	je	@@37
	jmp	@@36
@@37:	ret
; Prints the symbol at DI: its name, then its gathered references sorted by
; file and line, each file's name once (with "#" if the symbol is defined in it).
PRINT_SYMBOL:	mov	ax, word ptr es:[di].SYM_NAME
	call	COPY_NAME
	nosmart
	call	far ptr PUT_SYMBOL_NAME
	smart
	mov	es, word ptr REFERENCE_INDEX_SEGMENT
	mov	di, word ptr REFERENCE_INDEX
	mov	bp, offset COMPARE_REFERENCES
	call	HEAP_SORT
	mov	bx, word ptr REFERENCE_INDEX_COUNT
	mov	cx, bx
	mov	es, word ptr REFERENCE_INDEX_SEGMENT
	xor	di, di
@@43:	mov	si, di
	xor	dl, dl
@@39:	push	di
	mov	di, word ptr es:[di]
	mov	es, word ptr REFERENCE_TABLE_SEGMENT
	or	dl, byte ptr es:[di].XREF_FLAGS
	pop	di
	mov	es, word ptr REFERENCE_INDEX_SEGMENT
	add	di, 2
	dec	cx
	je	@@40
	push	di
	push	si
	mov	di, word ptr es:[di]
	mov	si, word ptr es:[si]
	mov	es, word ptr REFERENCE_TABLE_SEGMENT
	mov	ax, word ptr es:[si].XREF_FILE
	cmp	ax, word ptr es:[di].XREF_FILE
	mov	es, word ptr REFERENCE_INDEX_SEGMENT
	pop	si
	pop	di
	je	@@39
@@40:	push	cx
	push	si
	push	di
	mov	di, word ptr es:[si]
	mov	es, word ptr REFERENCE_TABLE_SEGMENT
	mov	bx, word ptr es:[di].XREF_FILE
	mov	es, word ptr FILE_TABLE_SEGMENT
	xor	di, di
	shl	bx, 1
	add	di, bx
	mov	ax, word ptr es:[di]
	push	dx
	call	COPY_NAME
	pop	ax
	nosmart
	call	far ptr PUT_DEFINITION
	smart
	pop	di
	pop	si
	mov	es, word ptr REFERENCE_INDEX_SEGMENT
@@41:	cmp	si, di
	je	@@42
	push	si
	push	di
	mov	di, word ptr es:[si]
	mov	es, word ptr REFERENCE_TABLE_SEGMENT
	mov	dx, word ptr es:[di].XREF_LINE
	mov	al, byte ptr es:[di].XREF_FLAGS
	nosmart
	call	far ptr PUT_REFERENCES
	smart
	pop	di
	pop	si
	add	si, 2
	mov	es, word ptr REFERENCE_INDEX_SEGMENT
	jmp	short @@41
@@42:	pop	cx
	jcxz	@@44
	jmp	@@43
@@44:	nosmart
	call	far ptr END_SYMBOL
	smart
	ret
; Compares the references at SI and DI for HEAP_SORT: by file, then line.
COMPARE_REFERENCES:	push	ax
	push	es
	mov	es, word ptr REFERENCE_TABLE_SEGMENT
	mov	ax, word ptr es:[si].XREF_FILE
	cmp	ax, word ptr es:[di].XREF_FILE
	jne	@@45
	mov	ax, word ptr es:[si].XREF_LINE
	cmp	ax, word ptr es:[di].XREF_LINE
@@45:	pop	es
	pop	ax
	ret
; Copies the name of segment AX to MODULE_NAME as ASCIIZ; DX = MODULE_NAME.
COPY_NAME:	mov	ds, ax
	call	INPUT_START
	mov	ax, ss
	mov	es, ax
	mov	di, offset MODULE_NAME
	lodsb
	mov	cl, al
	xor	ch, ch
	rep movsb
	xor	al, al
	stosb
	mov	ax, ss
	mov	ds, ax
	mov	dx, offset MODULE_NAME
	ret
; Heap-sorts the DI bytes of words at ES:0 with the comparison BP (CF: SI comes
; before DI): builds the heap, then SORT_TABLE takes it apart.
HEAP_SORT:	mov	cx, di
	cmp	cx, 2
	jbe	SORT_RETURN
	mov	dx, cx
	shr	dx, 1
	and	dx, -2
@@51:	mov	ax, dx
	mov	bx, ax
@@49:	shl	bx, 1
	cmp	bx, cx			; BX: the child, as a 1-based byte index
	ja	@@50
	mov	si, word ptr es:[bx-2]
	je	@@48
	mov	di, word ptr es:[bx]
	call	bp
	jae	@@48
	add	bx, 2
	mov	si, di
@@48:	mov	di, si
	mov	si, ax
	mov	si, word ptr es:[si-2]
	call	bp
	jae	@@50
	mov	word ptr es:[bx-2], si
	mov	si, ax
	mov	word ptr es:[si-2], di
	mov	ax, bx
	jmp	short @@49
@@50:	sub	dx, 2
	jne	@@51
	mov	dx, cx
	sub	dx, 2
; The second phase of HEAP_SORT: move the top to the end, sift down, repeat.
SORT_TABLE:	xor	bx, bx
	mov	ax, word ptr es:[bx]
	mov	di, dx
	push	word ptr es:[di]
	mov	word ptr es:[di], ax
	sub	dx, 2
@@2:	mov	ax, bx
	inc	bx
	shl	bx, 1
	cmp	bx, dx
	ja	SORT_SIFT
	mov	si, word ptr es:[bx]
	je	@@1
	mov	di, word ptr es:[bx+2]
	call	bp
	jae	@@1
	mov	si, di
	add	bx, 2
@@1:	mov	di, ax
	mov	word ptr es:[di], si
	jmp	short @@2
SORT_RETURN:	ret	; fewer than two entries: nothing to sort
; Part of SORT_TABLE: sifts the saved last element up into its place.
SORT_SIFT:	pop	di
@@1:	and	ax, ax
	je	@@2
	mov	bx, ax
	shr	bx, 1
	dec	bx
	and	bx, -2
	mov	si, word ptr es:[bx]
	call	bp
	jae	@@2
	xchg	ax, bx
	mov	word ptr es:[bx], si
	jmp	short @@1
@@2:	mov	bx, ax
	mov	word ptr es:[bx], di
	and	dx, dx
	jne	SORT_TABLE
	ret
; Empties the TABLE at BX and allocates AX paragraphs for it.
TABLE_INIT:	push	dx
	mov	dx, ax
	xor	ax, ax
	mov	word ptr [bx].TBL_NEXT, ax
	mov	word ptr [bx].TBL_COUNT, ax
	mov	ax, dx
	shl	dx, 1
	shl	dx, 1
	shl	dx, 1
	shl	dx, 1
	mov	word ptr [bx].TBL_BYTES, dx
	mov	word ptr [bx].TBL_PARAS, ax
	mov	cx, ax
	nosmart
	call	far ptr HEAP_ALLOC
	smart
	mov	word ptr [bx].TBL_SEGMENT, ax
	pop	dx
	ret
; Grows the TABLE at BX to room for one more entry of AX bytes, asking CX more
; paragraphs (the table is at most 0FFFh paragraphs).
TABLE_GROW:	push	dx
	add	ax, word ptr [bx].TBL_NEXT
	add	ax, 15
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	mov	dx, word ptr [bx].TBL_PARAS
	add	cx, dx
	cmp	cx, 1000h
	jb	@@1
	mov	cx, 0FFFh
@@1:	push	bx
	mov	bx, word ptr [bx].TBL_SEGMENT
	nosmart
	call	far ptr HEAP_RESIZE
	smart
	pop	bx
	mov	word ptr [bx].TBL_SEGMENT, ax
	mov	word ptr [bx].TBL_PARAS, cx
	mov	ax, cx
	mov	cl, 4
	shl	ax, cl
	mov	word ptr [bx].TBL_BYTES, ax
	pop	dx
	ret
; Shrinks the TABLE at BX to what it uses, freeing the rest (never called).
TABLE_TRIM:	mov	ax, word ptr [bx].TBL_NEXT
	add	ax, 15
	mov	cl, 4
	shr	ax, cl
	mov	dx, word ptr [bx].TBL_PARAS
	sub	dx, ax
	je	TABLE_GROW_RETURN
	mov	word ptr [bx].TBL_PARAS, ax
	mov	word ptr [bx].TBL_BYTES, ax
	mov	cl, 4
	shl	word ptr [bx].TBL_BYTES, cl
	add	ax, word ptr [bx].TBL_SEGMENT
	nosmart
	jmp	far ptr HEAP_FREE
	smart
TABLE_GROW_RETURN:	ret	; nothing to free
CODE	ends
	end
