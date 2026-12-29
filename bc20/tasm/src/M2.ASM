; M2.ASM: memory blocks, the listing file and the cross-reference file.
; ALLOC_BLOCK and the routines beside it hand out blocks of DOS memory, by segment or by handle
; (HANDLE_ADDRESS). The LIST_ routines write the listing: pages, headings, the columns of a line as
; the layout records of M7 describe them (LIST_FIELDS_LINE), and at its end the symbol tables (the
; SYMTAB_ routines) and the errors. The XREF_ routines keep which line refers to which symbol and
; write that to the .XRF file for TCREF.
	.286
	locals
	include	DGROUP.INC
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
	public	ALLOC_EXACT, FREE_BLOCK, LARGEST_FREE_BLOCK, ALLOC_BLOCK, ALLOC_HANDLE, FREE_HANDLE
	public	HANDLE_ADDRESS, ADDRESS_HANDLE, XREF_POOL_FORGET, XREF_POOL_FREE, LIST_INIT, LIST_CLOSE
	public	LIST_TABLES, WRITE_XREF_FILE, SET_PAGE_WIDTH, SET_PAGE_LENGTH, SET_SUBTITLE
	public	LIST_NEXT_SECTION, LIST_PAGE_BREAK, LIST_TEXT, LIST_LOCATION, LIST_LOCATION_RETF
	public	LIST_ERROR_TEXT, LIST_DEPTH, UNLIST_LINE, UNLIST_LINE_ALWAYS, LIST_HEX_WITH_SUFFIX
	public	LIST_RESERVED_BYTES, LIST_SEGMENT_PREFIX, LIST_SIZE_PREFIX, LIST_REP_PREFIX, PUT_CODE_CHAR
	public	LIST_CODE_TEXT, LIST_NUMBER, LIST_DUP_COUNT, LIST_CLOSE_PAREN, FAR_LIST_SOURCE_LINE
	public	FAR_XREF_NOTE_DEF, FAR_XREF_NOTE_USE, FAR_XREF_NOTE_NOCREF, SET_DEPTH_WIDTH, SET_LINUM_WIDTH
	public	SET_PCNT_WIDTH, SET_BIN_WIDTH, SET_TEXT_WIDTH, SET_TAB_SIZE, XREF_NOTE_NAME
	public	SYMTAB_VALUE_LINE, SYMTAB_FIELD_LINE, SYMBOLS_INIT, HEADING_MACROS, HEADING_RECORDS
	public	HEADING_SEGMENTS, HEADING_STRUCTURES, LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE, SYMTAB_ALIAS
	public	SYMTAB_EXTERN, SYMTAB_NEAR, SYMTAB_NUMBER, SYMTAB_EQUATE, SYMTAB_RECORD_LINE
	public	SYMTAB_SEGMENT_LINE, SYMTAB_STRUCTURE_LINE, SYMTAB_TEXT
; routines of the other modules
	extrn	SYMTAB_FIELD_LINE_STUB:near, SYMTAB_VALUE_LINE_STUB:near, XREF_NOTE_NAME_STUB:near
	extrn	GET_TIME:near, GET_DATE:near, DOS_CREATE:near, DOS_CLOSE:near, DOS_WRITE:near
	extrn	SET_SOURCE_INDEX:near, SOURCE_FILE_LINE:near, SOURCE_CONTEXT_NAME:near
	extrn	FOR_EACH_SOURCE_FILE:near, REPORT_ERRORS:near
	extrn	FAR_SYMBOL_NAME:far, FAR_SYMBOL_NAME_TEXT:far, FAR_SYMBOL_KIND:far, FAR_LABEL_LOCATION:far
	extrn	FAR_LABEL_DEFINED_HERE:far, FAR_SYMBOL_CURRENT_VALUE:far, FAR_LOAD_EQUATE_VALUE:far
	extrn	FAR_TEXT_MACRO_VALUE:far, FAR_ALIAS_TARGET:far, FAR_SEGMENT_FIELDS:far
	extrn	FAR_SEGMENT_LOCATION:far, FAR_FOR_EACH_STRUC_MEMBER:far, FAR_FOR_EACH_RECORD_FIELD:far
	extrn	FAR_FOR_EACH_SYMBOL:far, FAR_WRITE_OPERAND_TEXT:far, FAR_RESET_OPERANDS:far
	extrn	RECLAIM_MEMORY:far, EXPAND_MESSAGE:far
; the variables and tables of M7.ASM this module uses
	extrn	BANNER_FIELD:abs, BANNER_FIELD_BUFFER:abs, BANNER_FIELD_WIDTH:abs, DEPTH_FIELD:abs
	extrn	DEPTH_FIELD_GAP:abs, DEPTH_FIELD_WIDTH:abs, ERROR_SUMMARY_WIDTH:abs
	extrn	FAR32_PTR_TYPE_CACHE:abs, FAR_PTR_TYPE_CACHE:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs
	extrn	FIRST_HANDLE_TABLE:abs, FIXUP_MARK_SUFFIXES:abs, FREE_LIST:abs, HANDLE_FREE_LIST:abs
	extrn	HASH_TABLE_SEG:abs, KW_DOT_TYPE:abs, LAST_HANDLE_TABLE:abs, LAYOUT_ERROR_SUMMARY:abs
	extrn	LAYOUT_PAGE_HEADINGS:abs, LAYOUT_SOURCE_LINE:abs, LAYOUT_SYMBOL_TABLE:abs
	extrn	LAYOUT_SYMTAB_PLAIN:abs, LAYOUT_SYMTAB_XREF:abs, LEXER_FLAGS:abs, LINE_SOURCE:abs
	extrn	LINUM_FIELD:abs, LISTING_FLAGS:abs, LIST_AT_PAGE_TOP:abs, LIST_BANNER_PTR:abs
	extrn	LIST_BUFFER_BYTES:abs, LIST_BUFFER_PARAS:abs, LIST_CODE_FIELD:abs, LIST_ERROR_FIELD:abs
	extrn	LIST_FILE_HANDLE:abs, LIST_LINE_CONTINUES:abs, LIST_LINE_NUMBER:abs, LIST_LINE_START:abs
	extrn	LIST_LINE_UNLISTED:abs, LIST_OFFSET_FIELD_WIDTH:abs, LIST_OUT_POS:abs, LIST_PAGE_LENGTH:abs
	extrn	LIST_PAGE_LINES:abs, LIST_PAGE_NUMBER:abs, LIST_PAGE_WIDTH:abs, LIST_SECTION_NUMBER:abs
	extrn	LIST_SOURCE_FIELD_WIDTH:abs, LIST_SOURCE_NAME_PTR:abs, LIST_TAB_SIZE:abs
	extrn	LIST_TEXT_FIELD:abs, LIST_VALUE:abs, NAME_BUFFER:abs, NEAR32_PTR_TYPE_CACHE:abs
	extrn	NEAR_PTR_TYPE_CACHE:abs, OPTION_FLAGS:abs, PAGE_TEXT:abs, PAGE_TITLE:abs, PCNT_FIELD:abs
	extrn	PCNT_FIELD_GAP:abs, PCNT_FIELD_WIDTH:abs, SEGMENT_ALIGN_NAMES:abs, SEGMENT_COMBINE_TEXTS:abs
	extrn	SIGNIFICANT_LENGTH:abs, SIGNIFICANT_NAME_END:abs, SORTED_SYMBOLS:abs
	extrn	SORTED_SYMBOLS_TAIL:abs, SOURCE_FIELD:abs, SOURCE_FIELD_BUFFER:abs, SOURCE_FIELD_WIDTH:abs
	extrn	SOURCE_LINE_NUMBER:abs, SUBTITLE_FIELD:abs, SUBTITLE_FIELD_WIDTH:abs
	extrn	SYMBOL_DATA_POOL_LEFT:abs, SYMBOL_POOL_LEFT:abs, SYMTAB_ENTRY:abs, SYMTAB_GROUP:abs
	extrn	SYMTAB_SECTIONS:abs, SYMTAB_SECTIONS_END:abs, SYMTAB_SECTION_PTR:abs
	extrn	SYMTAB_SEGMENT_ATTRS:abs, SYMTAB_SYMBOL:abs, SYMTAB_SYMBOL_INFO:abs, SYMTAB_SYMBOL_KIND:abs
	extrn	SYMTAB_SYMBOL_SEGMENT:abs, SYMTAB_TYPE_NAMES:abs, SYMTAB_VALUE_WRITERS:abs
	extrn	TABLE_HEADING_PENDING:abs, TITLE_FIELD:abs, TITLE_FIELD_WIDTH:abs, TITLE_LENGTH:abs
	extrn	TXT_16:abs, TXT_32:abs, TXT_ABS:abs, TXT_ALIAS:abs, TXT_BIT_SIZE_ALIGN_COMBINE:abs
	extrn	TXT_BLANK:abs, TXT_CREF_DEFINED_AT:abs, TXT_DASHES:abs, TXT_ERROR_SUMMARY:abs
	extrn	TXT_EXTERN:abs, TXT_GROUP:abs, TXT_GROUPS_SEGMENTS:abs, TXT_MACRO_NAME:abs, TXT_NEAR:abs
	extrn	TXT_NUMBER:abs, TXT_RECORD_NAME:abs, TXT_STRUCTURE_NAME:abs, TXT_SYMBOL_NAME:abs
	extrn	TXT_SYMBOL_TABLE:abs, TXT_TEXT:abs, TXT_TYPE_OFFSET:abs, TXT_TYPE_VALUE:abs, TXT_VIRT:abs
	extrn	TXT_WIDTH_SHIFT:abs, USED_386:abs, XREF_FIELD:abs, XREF_FIELD_WIDTH:abs, XREF_POOL_LEFT:abs
	extrn	XREF_POOL_NEXT:abs, XREF_RECORD_START:abs, XREF_SOURCE_NUMBER:abs, XREF_TREE_PARENT:abs
	extrn	XREF_TREE_ROOT:abs
C0F9B	segment byte public 'CODE'
	assume	cs:C0F9B
; ALLOC_EXACT: AX = the segment of a block of exactly AX paragraphs from the free list
; (FREE_LIST), split off the front of a larger one when needed. When none fits, it tries
; RECLAIM_MEMORY and then TRIM_HANDLE_TABLE and retries. If both fail it is fatal error 1 (out of
; memory) through FATAL_EXIT_SP; it never returns with carry. Other registers are kept.
ALLOC_EXACT:	push	bx
	push	cx
	push	dx
	push	es
	push	ds
@@1:	mov	bx, FREE_LIST
@@2:	mov	cx, word ptr [bx]
	jcxz	@@3
	mov	es, cx
	cmp	word ptr es:[FBLK_PARAS], ax
	je	@@5
	jae	@@4
	mov	ds, cx
	mov	bx, FBLK_NEXT
	jmp	@@2
@@3:	pop	ds
	push	ds
	call	far ptr RECLAIM_MEMORY
	jae	@@1
	push	ax
	call	TRIM_HANDLE_TABLE
	pop	ax
	jae	@@1
	mov	byte ptr ds:[FATAL_ERROR_CODE], 1
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
@@4:	add	cx, ax
	mov	word ptr [bx], cx
	mov	ds, cx
	mov	bx, word ptr es:[FBLK_NEXT]
	mov	word ptr ds:[FBLK_NEXT], bx
	mov	bx, word ptr es:[FBLK_PARAS]
	sub	bx, ax
	mov	word ptr ds:[FBLK_PARAS], bx
	jmp	short @@6
@@5:	mov	ax, word ptr es:[FBLK_NEXT]
	mov	word ptr [bx], ax
@@6:	mov	ax, es
	pop	ds
	pop	es
	pop	dx
	pop	cx
	pop	bx
	retf
; FREE_BLOCK: give the DX paragraphs at segment AX back to the free list at FREE_LIST, joined with
; their neighbours.
FREE_BLOCK:	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	push	es
	add	dx, ax
	mov	bx, FREE_LIST
@@1:	mov	cx, word ptr [bx]
@@2:	mov	es, cx
	jcxz	@@5
	cmp	dx, cx
	jb	@@5
	je	@@4
	add	cx, word ptr es:[FBLK_PARAS]
	cmp	cx, ax
	je	@@3
	push	es
	pop	ds
	mov	bx, FBLK_NEXT
	jmp	@@1
@@3:	mov	ax, es
	mov	cx, word ptr es:[FBLK_NEXT]
	mov	word ptr [bx], cx
	jmp	@@2
@@4:	add	dx, word ptr es:[FBLK_PARAS]
	mov	cx, word ptr es:[FBLK_NEXT]
	mov	word ptr [bx], cx
	jmp	@@2
@@5:	mov	word ptr [bx], ax
	sub	dx, ax
	mov	ds, ax
	mov	word ptr ds:[FBLK_PARAS], dx
	mov	word ptr ds:[FBLK_NEXT], es
	pop	es
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	retf
; LARGEST_FREE_BLOCK: AX = the size of the largest free block.
LARGEST_FREE_BLOCK:	xor	ax, ax
	mov	cx, word ptr ds:[FREE_LIST]
@@1:	jcxz	@@3
	mov	es, cx
	cmp	ax, word ptr es:[FBLK_PARAS]
	jae	@@2
	mov	ax, word ptr es:[FBLK_PARAS]
@@2:	mov	cx, word ptr es:[FBLK_NEXT]
	jmp	@@1
@@3:	retf
; ALLOC_BLOCK: a block from the free list (FREE_LIST), first fit on AX paragraphs (the least
; wanted). From the first free block of at least AX paragraphs it takes CX paragraphs (the size
; wanted), or only AX when that block is smaller than CX. It returns AX = the segment and CX = the
; paragraphs given. When none fits, it tries RECLAIM_MEMORY and then TRIM_HANDLE_TABLE, then fatal
; error 1 (out of memory) through FATAL_EXIT_SP.
ALLOC_BLOCK:	push	bx
	push	dx
	push	si
	push	es
	push	ds
	mov	si, cx
@@1:	mov	bx, FREE_LIST
@@2:	mov	cx, word ptr [bx]
	jcxz	@@3
	mov	es, cx
	cmp	word ptr es:[FBLK_PARAS], ax
	je	@@6
	jae	@@4
	mov	ds, cx
	mov	bx, FBLK_NEXT
	jmp	@@2
@@3:	pop	ds
	push	ds
	call	far ptr RECLAIM_MEMORY
	jae	@@1
	push	ax
	push	si
	call	TRIM_HANDLE_TABLE
	pop	si
	pop	ax
	jae	@@1
	mov	byte ptr ds:[FATAL_ERROR_CODE], 1
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
@@4:	cmp	word ptr es:[FBLK_PARAS], si
	je	@@7
	jae	@@5
	mov	si, ax
@@5:	add	cx, si
	mov	word ptr [bx], cx
	mov	ds, cx
	mov	bx, word ptr es:[FBLK_NEXT]
	mov	word ptr ds:[FBLK_NEXT], bx
	mov	bx, word ptr es:[FBLK_PARAS]
	sub	bx, si
	mov	word ptr ds:[FBLK_PARAS], bx
	jmp	short @@8
@@6:	mov	si, ax
@@7:	mov	ax, word ptr es:[FBLK_NEXT]
	mov	word ptr [bx], ax
@@8:	mov	ax, es
	mov	cx, si
	pop	ds
	pop	es
	pop	si
	pop	dx
	pop	bx
	retf
; ALLOC_HANDLE, FREE_HANDLE: a small block of AX bytes (rounded up to doublewords) from the handle
; tables' free list (HANDLE_FREE_LIST), or else from the end of the last handle table (a new table
; is made by ALLOC_HANDLE_SPACE when it is full). Returns AX = its handle and ES:DI = its address.
; Fatal error 2 (out of string space) when the handle numbers run out. FREE_HANDLE gives one back.
ALLOC_HANDLE:	add	ax, 3
	shr	ax, 1
	shr	ax, 1
	push	bx
	push	cx
	push	dx
	push	ds
	mov	bx, HANDLE_FREE_LIST
@@1:	mov	cx, word ptr [bx]
	jcxz	@@4
	mov	di, cx
	mov	es, word ptr ss:[FIRST_HANDLE_TABLE]
@@2:	sub	di, word ptr es:[HTAB_USED]
	jb	@@3
	mov	es, word ptr es:[HTAB_NEXT]
	jmp	@@2
@@3:	add	di, word ptr es:[HTAB_USED]
	shl	di, 1
	shl	di, 1
	cmp	word ptr es:[di+HFREE_SIZE], ax
	je	@@8
	jae	@@9
	push	es
	pop	ds
	mov	bx, di
	add	bx, HFREE_NEXT
	jmp	@@1
@@4:	pop	ds
	push	ds
@@5:	mov	cx, word ptr ds:[LAST_HANDLE_TABLE]
	jcxz	@@6
	mov	es, cx
	mov	cx, word ptr es:[HTAB_PARAS]
	shl	cx, 1
	shl	cx, 1
	sub	cx, word ptr es:[HTAB_USED]
	cmp	cx, ax
	jae	@@7
	push	ax
	call	TRIM_HANDLE_TABLE
	pop	ax
@@6:	push	ax
	call	ALLOC_HANDLE_SPACE
	pop	ax
	jmp	@@5
@@7:	add	ax, word ptr es:[HTAB_USED]
	mov	cx, ax
	xchg	word ptr es:[HTAB_USED], ax
	add	ax, word ptr es:[HTAB_BASE]
	add	cx, word ptr es:[HTAB_BASE]
	jae	@@10
	mov	byte ptr ds:[FATAL_ERROR_CODE], 2
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	stc
	retf
@@8:	mov	ax, word ptr es:[di]
	mov	word ptr [bx], ax
	mov	ax, cx
	jmp	short @@13
@@9:	sub	word ptr es:[di+HFREE_SIZE], ax
	mov	ax, word ptr es:[di+HFREE_SIZE]
	add	ax, cx
@@10:	mov	di, ax
	mov	es, word ptr ss:[FIRST_HANDLE_TABLE]
@@11:	sub	di, word ptr es:[HTAB_USED]
	jb	@@12
	mov	es, word ptr es:[HTAB_NEXT]
	jmp	@@11
@@12:	add	di, word ptr es:[HTAB_USED]
	shl	di, 1
	shl	di, 1
@@13:	pop	ds
	pop	dx
	pop	cx
	pop	bx
	retf
; FREE_HANDLE: give back the small block AX of DX bytes (in doublewords) to the handle tables' free
; list
; (HANDLE_FREE_LIST), joined with free neighbours; far.
FREE_HANDLE:	add	dx, 3
	shr	dx, 1
	shr	dx, 1
	push	bx
	push	cx
	push	si
	push	di
	push	es
	push	ds
	add	dx, ax
	mov	bx, HANDLE_FREE_LIST
@@1:	mov	cx, word ptr [bx]
@@2:	jcxz	@@7
	mov	di, cx
	mov	es, word ptr ss:[FIRST_HANDLE_TABLE]
@@3:	sub	di, word ptr es:[HTAB_USED]
	jb	@@4
	mov	es, word ptr es:[HTAB_NEXT]
	jmp	@@3
@@4:	add	di, word ptr es:[HTAB_USED]
	shl	di, 1
	shl	di, 1
	cmp	dx, cx
	jb	@@7
	jne	@@5
	add	dx, word ptr es:[di+HFREE_SIZE]
	mov	cx, word ptr es:[di]
	mov	word ptr [bx], cx
	jmp	@@2
@@5:	mov	si, cx
	add	si, word ptr es:[di+HFREE_SIZE]
	cmp	si, ax
	jne	@@6
	mov	ax, cx
	mov	cx, word ptr es:[di]
	mov	word ptr [bx], cx
	jmp	@@2
@@6:	push	es
	pop	ds
	mov	bx, di
	add	bx, HFREE_NEXT
	jmp	@@1
@@7:	mov	word ptr [bx], ax
	sub	dx, ax
	mov	di, ax
	mov	es, word ptr ss:[FIRST_HANDLE_TABLE]
@@8:	sub	di, word ptr es:[HTAB_USED]
	jb	@@9
	mov	es, word ptr es:[HTAB_NEXT]
	jmp	@@8
@@9:	add	di, word ptr es:[HTAB_USED]
	shl	di, 1
	shl	di, 1
	mov	word ptr es:[di+HFREE_SIZE], dx
	mov	word ptr es:[di], cx
	pop	ds
	pop	es
	pop	di
	pop	si
	pop	cx
	pop	bx
	retf
; HANDLE_ADDRESS, ADDRESS_HANDLE: a small block's handle AX as an address ES:DI, through the
; chain of handle tables at FIRST_HANDLE_TABLE; and back.
HANDLE_ADDRESS:	mov	di, ax
	mov	es, word ptr ds:[FIRST_HANDLE_TABLE]
@@1:	sub	di, word ptr es:[HTAB_USED]
	jb	@@2
	mov	es, word ptr es:[HTAB_NEXT]
	jmp	@@1
@@2:	add	di, word ptr es:[HTAB_USED]
	shl	di, 1
	shl	di, 1
	retf
ADDRESS_HANDLE:	mov	ax, di
	shr	ax, 1
	shr	ax, 1
	add	ax, word ptr es:[HTAB_BASE]
	retf
; ALLOC_HANDLE_SPACE: room for a new handle table, reclaiming memory (RECLAIM_MEMORY) until it fits.
ALLOC_HANDLE_SPACE:	add	ax, 5
	shr	ax, 1
	shr	ax, 1
	mov	dx, ax
@@1:	push	cs
	call	LARGEST_FREE_BLOCK
	cmp	ax, dx
	jae	@@2
	push	dx
	call	far ptr RECLAIM_MEMORY
	pop	dx
	jae	@@1
@@2:	cmp	ax, 1000h
	jb	@@3
	mov	ax, 1000h
@@3:	mov	dx, ax
	push	cs
	call	ALLOC_EXACT
	mov	cx, word ptr ds:[LAST_HANDLE_TABLE]
	jcxz	@@4
	mov	es, cx
	mov	word ptr es:[HTAB_NEXT], ax
	mov	cx, word ptr es:[HTAB_BASE]
	add	cx, word ptr es:[HTAB_USED]
	jmp	short @@5
@@4:	mov	word ptr ds:[FIRST_HANDLE_TABLE], ax
	xor	cx, cx
@@5:	mov	word ptr ds:[LAST_HANDLE_TABLE], ax
	mov	es, ax
	mov	word ptr es:[HTAB_NEXT], 0
	mov	word ptr es:[HTAB_BASE], cx
	mov	word ptr es:[HTAB_PARAS], dx
	mov	word ptr es:[HTAB_USED], 2
	ret
; TRIM_HANDLE_TABLE: give back the unused end of the last handle table (LAST_HANDLE_TABLE) to the
; free list. Carry clear when something was freed. Carry set when there is no table or it has no
; unused paragraphs.
TRIM_HANDLE_TABLE:	mov	cx, word ptr ds:[LAST_HANDLE_TABLE]
	jcxz	@@1
	mov	es, cx
	mov	ax, word ptr es:[HTAB_USED]
	add	ax, 3
	shr	ax, 1
	shr	ax, 1
	cmp	ax, word ptr es:[HTAB_PARAS]
	je	@@1
	mov	dx, word ptr es:[HTAB_PARAS]
	mov	word ptr es:[HTAB_PARAS], ax
	sub	dx, ax
	mov	bx, es
	add	ax, bx
	push	cs
	call	FREE_BLOCK
	clc
	ret
@@1:	stc
	ret
; XREF_POOL_FORGET, XREF_POOL_FREE: the cross-reference entry pool forgotten (before a pass), or its
; unused part freed.
XREF_POOL_FORGET:	mov	word ptr ds:[XREF_POOL_LEFT], 0
	retf
XREF_POOL_FREE:	mov	dx, word ptr ds:[XREF_POOL_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[XREF_POOL_LEFT], 0
	mov	ax, word ptr ds:[XREF_POOL_NEXT]
	push	cs
	call	FREE_BLOCK
	clc
	retf
@@1:	stc
	retf
; LIST_INIT: start the listing: its state cleared, the page 62 lines by 132 columns, tabs of 8. It
; allocates the output buffer (LIST_BUFFER), creates the listing file DX (fatal 7 when it cannot),
; and sets the offset and source column widths (wider offsets after P386). It sets up the page
; heading and source line fields, putting the banner BX with the date and time on the first
; heading line and the source file name DI on the second.
LIST_INIT:	mov	word ptr ds:[LIST_SOURCE_NAME_PTR], di
	mov	word ptr ds:[LIST_BANNER_PTR], bx
	xor	ax, ax
	mov	cx, 3Bh
	push	ds
	pop	es
	mov	di, LIST_OUT_POS
	rep stosb
	mov	word ptr ds:[LIST_PAGE_LENGTH], 3Eh
	mov	word ptr ds:[LIST_PAGE_WIDTH], 84h
	mov	byte ptr ds:[LIST_AT_PAGE_TOP], 1
	mov	word ptr ds:[LIST_TAB_SIZE], 8
	call	LIST_BUFFER
	push	cs
	call	DOS_CREATE
	jae	@@1
	jmp	FATAL_LIST_WRITE
@@1:	mov	word ptr ds:[LIST_FILE_HANDLE], bx
	mov	word ptr ds:[LIST_OUT_POS], 0
	mov	byte ptr ds:[LIST_OFFSET_FIELD_WIDTH], 4
	mov	byte ptr ds:[LIST_SOURCE_FIELD_WIDTH], 60h
	cmp	byte ptr ds:[USED_386], 0
	je	@@2
	add	byte ptr ds:[LIST_OFFSET_FIELD_WIDTH], 4
	sub	byte ptr ds:[LIST_SOURCE_FIELD_WIDTH], 4
@@2:	mov	si, LAYOUT_PAGE_HEADINGS
	call	SET_BUFFER_WIDTHS
	mov	si, LAYOUT_SOURCE_LINE
	call	SET_BUFFER_WIDTHS
	mov	es, word ptr ds:[BANNER_FIELD_BUFFER]
	mov	di, 6
	mov	si, word ptr ds:[LIST_BANNER_PTR]
	call	COPY_STRING
	mov	al, ' '
	mov	cx, 8
	rep stosb
	call	LIST_GET_DATE
	mov	al, ' '
	stosb
	call	PUT_TIME
	sub	di, 6
	mov	word ptr es:[TBUF_LENGTH], di
	mov	es, word ptr ds:[SOURCE_FIELD_BUFFER]
	mov	di, 6
	mov	si, word ptr ds:[LIST_SOURCE_NAME_PTR]
	call	COPY_STRING
	sub	di, 6
	mov	word ptr es:[TBUF_LENGTH], di
	retf
; LIST_BUFFER: the listing's output buffer: as much memory as there is, between 40h and 800h
; paragraphs.
LIST_BUFFER:	push	cs
	call	LARGEST_FREE_BLOCK
	cmp	ax, 800h
	jae	@@1
	cmp	ax, 40h
	jae	@@2
	mov	ax, 40h
	jmp	short @@2
@@1:	mov	ax, 800h
@@2:	mov	cx, ax
	push	cs
	call	ALLOC_EXACT
	mov	word ptr ds:[LIST_OUT_POS+2], ax
	mov	es, ax
	xor	ax, ax
	xor	di, di
	mov	word ptr ds:[LIST_BUFFER_PARAS], cx
	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	push	cx
	shl	cx, 1
	mov	word ptr ds:[LIST_BUFFER_BYTES], cx
	pop	cx
	rep stosw
	ret
; SET_BUFFER_WIDTHS, FREE_TEXT_BUFFERS: the listing's fields from the layout table at SI (ended by
; 0FFFFh). SET_BUFFER_WIDTHS sets each field's gap, width and buffer size and gives it a new first
; text buffer block. FREE_TEXT_BUFFERS frees every block of each field's chain (FREE_BLOCK).
SET_BUFFER_WIDTHS:	mov	bx, word ptr [si]
	cmp	bx, -1
	je	@@1
	xor	ah, ah
	mov	al, byte ptr [si+LAY_WIDTH]
	mov	word ptr [bx+LFLD_WIDTH], ax
	mov	al, byte ptr [si+LAY_GAP]
	mov	word ptr [bx+LFLD_GAP], ax
	mov	ax, word ptr [si+LAY_SIZE]
	mov	word ptr [bx+LFLD_SIZE], ax
	push	si
	call	NEW_TEXT_BUFFER
	pop	si
	mov	word ptr [bx], ax
	mov	word ptr [bx+LFLD_CURRENT], ax
	add	si, 6
	jmp	SET_BUFFER_WIDTHS
@@1:	ret
FREE_TEXT_BUFFERS:	mov	bx, word ptr [si]
	cmp	bx, -1
	je	@@3
	mov	cx, word ptr [bx]
@@1:	jcxz	@@2
	mov	ax, cx
	mov	es, ax
	push	word ptr es:[TBUF_NEXT]
	mov	dx, word ptr [bx+LFLD_SIZE]
	add	dx, 15h
	mov	cl, 4
	shr	dx, cl
	push	cs
	call	FREE_BLOCK
	pop	cx
	jmp	@@1
@@2:	add	si, 6
	jmp	FREE_TEXT_BUFFERS
@@3:	ret
; NEW_TEXT_BUFFER: a listing text buffer block for the buffer BX's width.
NEW_TEXT_BUFFER:	mov	ax, word ptr [bx+LFLD_SIZE]
	add	ax, 15h
	mov	cl, 4
	shr	ax, cl
	mov	cx, ax
	push	cs
	call	ALLOC_BLOCK
	mov	es, ax
	xor	cx, cx
	mov	word ptr es:[TBUF_NEXT], cx
	mov	word ptr es:[TBUF_LENGTH], cx
	mov	cx, 6
	mov	word ptr es:[TBUF_START], cx
	ret
; LIST_CLOSE: free the listing's buffer and close its file.
LIST_CLOSE:	mov	ax, word ptr ds:[LIST_OUT_POS+2]
	and	ax, ax
	je	@@1
	mov	dx, word ptr ds:[LIST_BUFFER_PARAS]
	push	cs
	call	FREE_BLOCK
	mov	word ptr ds:[LIST_OUT_POS+2], 0
@@1:	mov	bx, word ptr ds:[LIST_FILE_HANDLE]
	and	bx, bx
	jne	@@2
	retf
@@2:	push	cs
	call	DOS_CLOSE
	mov	word ptr ds:[LIST_FILE_HANDLE], 0
	retf
; LIST_TABLES: the tables at the end of the listing. With %SYMS (LISTF_SYMBOLS) it writes the
; symbol table (LIST_SYMBOLS) under the page heading "Symbol Table", with %TRUNC off and, without
; cross-referencing, %CREFREF/%CREFUREF off. Then it writes the error summary
; (LIST_RECORDED_ERRORS) under "Error Summary". Then it frees the fields' buffers and closes the
; listing (LIST_CLOSE; fatal 7 on failure).
LIST_TABLES:	call	LIST_TOP_OF_PAGE
	mov	si, LAYOUT_SOURCE_LINE
	call	FREE_TEXT_BUFFERS
	mov	bx, SUBTITLE_FIELD
	call	BUFFER_CLEAR
	test	word ptr ds:[LISTING_FLAGS], LISTF_SYMBOLS
	je	@@2
	mov	si, LAYOUT_SYMBOL_TABLE
	call	SET_BUFFER_WIDTHS
	call	LIST_TABLE_FIELDS
	mov	si, TXT_SYMBOL_TABLE
	call	@@4
	test	word ptr ds:[LISTING_FLAGS], LISTF_CREF
	jne	@@1
	and	word ptr ds:[LISTING_FLAGS], not (LISTF_ONLY_UNREFERENCED+LISTF_ONLY_REFERENCED)
@@1:	and	word ptr ds:[LISTING_FLAGS], not LISTF_TRUNCATE
	call	LIST_SYMBOLS
	call	LIST_TOP_OF_PAGE
	mov	si, LAYOUT_SYMBOL_TABLE
	call	FREE_TEXT_BUFFERS
@@2:	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]
	mov	byte ptr ds:[ERROR_SUMMARY_WIDTH], al
	mov	si, LAYOUT_ERROR_SUMMARY
	call	SET_BUFFER_WIDTHS
	mov	si, TXT_ERROR_SUMMARY
	call	@@4
	call	LIST_RECORDED_ERRORS
	cmp	byte ptr ds:[TABLE_HEADING_PENDING], 0
	je	@@3
	call	LIST_TOP_OF_PAGE
@@3:	mov	si, LAYOUT_ERROR_SUMMARY
	call	FREE_TEXT_BUFFERS
	mov	si, LAYOUT_PAGE_HEADINGS
	call	FREE_TEXT_BUFFERS
	push	cs
	call	LIST_CLOSE
	jb	FATAL_LIST_WRITE
	retf
@@4:	mov	bx, SOURCE_FIELD
	call	BUFFER_POINTER
	call	COPY_STRING
	jmp	BUFFER_SET_LENGTH
; FATAL_LIST_WRITE, FATAL_XREF_FILE_WRITE: fatal error 7 (error writing listing file: the listing
; could not be created, written or closed) and fatal error 0Dh (error writing cross reference
; file: the .XRF file could not be created, written or closed), through FATAL_EXIT_SP.
FATAL_LIST_WRITE:	mov	byte ptr ds:[FATAL_ERROR_CODE], 7
	stc
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
; WRITE_XREF_FILE: create the cross-reference file DX, write all of it (XREF_WRITE_RECORDS, with the
; module name SI) through the listing's output buffer, and close it. Fatal 0Dh when it cannot be
; created, written or closed.
WRITE_XREF_FILE:	push	si
	push	dx
	call	LIST_BUFFER
	pop	dx
	push	cs
	call	DOS_CREATE
	pop	si
	jb	FATAL_XREF_FILE_WRITE
	mov	word ptr ds:[LIST_FILE_HANDLE], bx
	xor	ax, ax
	mov	word ptr ds:[LIST_OUT_POS], ax
	mov	word ptr ds:[XREF_RECORD_START], ax
	call	XREF_WRITE_RECORDS
	push	cs
	call	LIST_CLOSE
	jb	FATAL_XREF_FILE_WRITE
	retf
FATAL_XREF_FILE_WRITE:	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Dh
	stc
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
; SET_PAGE_WIDTH: %PAGESIZE's columns: [LIST_PAGE_WIDTH] = CL, and the listing's fields laid out
; again
; (LIST_LAYOUT); far.
SET_PAGE_WIDTH:	mov	byte ptr ds:[LIST_PAGE_WIDTH], cl
	call	LIST_LAYOUT
	retf
; SET_PAGE_LENGTH, SET_PAGE_WIDTH: %PAGESIZE's rows (LIST_PAGE_LENGTH) and columns
; (LIST_PAGE_WIDTH).
SET_PAGE_LENGTH:	mov	byte ptr ds:[LIST_PAGE_LENGTH], cl
	retf
; SET_TITLE: TITLE: the CX characters at ES:DI become the listing's title (text buffer TITLE_FIELD).
SET_TITLE:	mov	bx, TITLE_FIELD
; SET_LIST_TEXT: the CX characters at ES:DI (256 at most) copied into the listing text buffer BX;
; far.
SET_LIST_TEXT:	cmp	cx, 100h
	jb	@@1
	mov	cx, 100h
@@1:	mov	si, di
	push	es
	call	BUFFER_POINTER
	pop	ds
	rep movsb
	push	ss
	pop	ds
	call	BUFFER_SET_LENGTH
	retf
; SET_SUBTITLE, SET_TITLE, SET_LIST_TEXT: the listing's subtitle (SUBTITLE_FIELD) or title
; (TITLE_FIELD): the CX characters at ES:DI (256 at most) into that text buffer.
SET_SUBTITLE:	mov	bx, SUBTITLE_FIELD
	jmp	SET_LIST_TEXT
; LIST_NEXT_SECTION: PAGE +: the next section (LIST_SECTION_NUMBER), from page 0. It falls into
; LIST_PAGE_BREAK, so it also starts a new page.
LIST_NEXT_SECTION:	inc	word ptr ds:[LIST_SECTION_NUMBER]
	mov	word ptr ds:[LIST_PAGE_NUMBER], 0
; LIST_PAGE_BREAK, LIST_FORM_FEED, LIST_TOP_OF_PAGE: a form feed into the listing's output buffer,
; which marks the listing as at the top of a page (LIST_AT_PAGE_TOP) so that the next line gets
; the page heading. LIST_PAGE_BREAK (far) and LIST_TOP_OF_PAGE skip it when the listing is at the
; top of a page already, and LIST_FORM_FEED always writes it. LIST_TOP_OF_PAGE then writes the
; output buffer to the file (LIST_FLUSH).
LIST_PAGE_BREAK:	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 1
	je	@@1
	call	LIST_FORM_FEED
@@1:	retf
LIST_FORM_FEED:	mov	cx, 2
	call	LIST_ROOM_FLUSH
	mov	al, 0Ch
	stosb
	call	LIST_SET_OUT_POS
	mov	byte ptr ds:[LIST_AT_PAGE_TOP], 1
	ret
LIST_TOP_OF_PAGE:	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 0
	jne	@@1
	call	LIST_FORM_FEED
@@1:	jmp	LIST_FLUSH
; LIST_TEXT: the source text BX into the text field.
LIST_TEXT:	mov	si, bx
	mov	bx, LIST_TEXT_FIELD
	mov	cx, word ptr [bx+LFLD_SIZE]
	call	BUFFER_POINTER
	call	EXPAND_TABS
	call	BUFFER_SET_LENGTH
; TEXT_BUFFER_NEXT_BLOCK: after text was put in the field BX's current block ES, make the block
; after it current ([BX+2]), allocating and linking a new block when there is none. The next text
; then goes on a line of its own. Far return, for LIST_TEXT and LIST_ERROR_TEXT.
TEXT_BUFFER_NEXT_BLOCK:	mov	ax, word ptr es:[TBUF_NEXT]
	and	ax, ax
	jne	@@1
	push	es
	call	NEW_TEXT_BUFFER
	pop	es
	mov	word ptr es:[TBUF_NEXT], ax
@@1:	mov	word ptr [bx+LFLD_CURRENT], ax
	retf
; LIST_LOCATION: the location DX:AX as CX bytes of hex (2 or 4) into the location counter's field,
; unless that field already has text.
LIST_LOCATION:	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE+2], dx
	mov	bx, PCNT_FIELD
	call	BUFFER_POINTER
	cmp	word ptr es:[TBUF_LENGTH], 0
	jne	@@1
	mov	si, LIST_VALUE
	call	PUT_HEX
	call	BUFFER_SET_LENGTH
@@1:	retf
; LIST_LOCATION_RETF: return (far): a jump island placed after LIST_LOCATION.
LIST_LOCATION_RETF:	retf
; LIST_ERROR_TEXT: an error message expanded into the listing's error buffer (LIST_ERROR_FIELD).
LIST_ERROR_TEXT:	mov	bx, LIST_ERROR_FIELD
	call	BUFFER_POINTER
	push	es
	call	far ptr EXPAND_MESSAGE
	pop	es
	call	BUFFER_SET_LENGTH
	jmp	TEXT_BUFFER_NEXT_BLOCK
; LIST_DEPTH: the nesting depth AX into its field (a blank for 0).
LIST_DEPTH:	mov	bx, DEPTH_FIELD
	call	BUFFER_POINTER
	or	ax, ax
	je	@@2
	mov	cx, ax
	call	PUT_DECIMAL
@@1:	call	BUFFER_SET_LENGTH
	retf
@@2:	mov	al, ' '
	stosb
	jmp	@@1
; UNLIST_LINE, UNLIST_LINE_ALWAYS: keep the current line out of the listing (LIST_LINE_UNLISTED),
; unless /la asked for everything.
UNLIST_LINE:	test	word ptr ds:[OPTION_FLAGS], OPTF_EXPANDED_LISTING
	jne	UNLIST_LINE_ALWAYS_RETF
UNLIST_LINE_ALWAYS:	mov	byte ptr ds:[LIST_LINE_UNLISTED], 1
; UNLIST_LINE_ALWAYS_RETF: return (far): a jump island placed after UNLIST_LINE_ALWAYS.
UNLIST_LINE_ALWAYS_RETF:	retf
; LIST_HEX_WITH_SUFFIX: the CX bytes at SI as hex in the code field, then the DL-th fixup mark
; (FIXUP_MARK_SUFFIXES: "r", "s", "e", ...) and a blank.
LIST_HEX_WITH_SUFFIX:	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	call	PUT_HEX
	call	@@1
	call	BUFFER_ADVANCE
	retf
@@1:	mov	si, FIXUP_MARK_SUFFIXES
@@2:	cmp	dl, 0
	je	@@3
	mov	al, byte ptr [si]
	mov	ah, 0
	inc	ax
	add	si, ax
	dec	dl
	jmp	@@2
@@3:	lodsb
	mov	cl, al
	mov	ch, 0
	rep movsb
	mov	al, ' '
	stosb
	ret
; LIST_RESERVED_BYTES: CX "??" pairs and a blank in the code field: bytes reserved with no value
; ("?"), for RESERVE_BYTES.
LIST_RESERVED_BYTES:	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	mov	ax, '??'
	rep stosw
	mov	al, ' '
	stosb
	call	BUFFER_ADVANCE
	retf
; LIST_SEGMENT_PREFIX, LIST_SIZE_PREFIX, LIST_REP_PREFIX: the prefix byte AL as two hex digits in
; the code field, followed by ": " for a segment override (EMIT_BYTE_2), "| " for an operand- or
; address-size prefix 66h/67h (EMIT_BYTE_4), or "> " for LOCK, REP or REPNE (EMIT_BYTE_3).
LIST_SEGMENT_PREFIX:	mov	word ptr ds:[LIST_VALUE], ax
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	mov	si, LIST_VALUE
	mov	cx, 1
	call	PUT_HEX
	mov	ax, ' '*256+':'
	stosw
	call	BUFFER_ADVANCE
	retf
LIST_SIZE_PREFIX:	mov	word ptr ds:[LIST_VALUE], ax
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	mov	si, LIST_VALUE
	mov	cx, 1
	call	PUT_HEX
	mov	ax, ' '*256+'|'
	stosw
	call	BUFFER_ADVANCE
	retf
LIST_REP_PREFIX:	mov	word ptr ds:[LIST_VALUE], ax
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	mov	si, LIST_VALUE
	mov	cx, 1
	call	PUT_HEX
	mov	ax, ' '*256+'>'
	stosw
	call	BUFFER_ADVANCE
	retf
; PUT_CODE_CHAR: AL to the text buffer at LIST_CODE_FIELD.
PUT_CODE_CHAR:	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	stosb
	call	BUFFER_ADVANCE
	retf
; LIST_CODE_TEXT: the CX characters at ES:DI into the code field.
LIST_CODE_TEXT:	push	ds
	mov	si, di
	push	es
	push	cx
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	pop	cx
	pop	ds
	rep movsb
	pop	ds
	call	BUFFER_ADVANCE
	retf
; LIST_NUMBER: the number DX:AX (negative when CL is FFh) into the code field.
LIST_NUMBER:	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	cmp	cl, 0FFh
	jne	@@1
	not	ax
	not	dx
	add	ax, 1
	adc	dx, 0
	push	ax
	mov	al, '-'
	stosb
	pop	ax
@@1:	mov	word ptr ds:[LIST_VALUE], ax
	mov	cx, 2
	or	dx, dx
	je	@@2
	mov	word ptr ds:[LIST_VALUE+2], dx
	add	cx, cx
@@2:	mov	si, LIST_VALUE
	call	PUT_HEX
	call	BUFFER_ADVANCE
	retf
; LIST_DUP_COUNT: a DUP's repeat count DX:AX in hex (leading zero bytes left out) and "*(" in the
; listing's code field, for NOTE_DUP_START. LIST_CLOSE_PAREN writes the ")" at the DUP's end.
LIST_DUP_COUNT:	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE+2], dx
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	mov	si, LIST_VALUE
	mov	cx, 4
	call	PUT_HEX_NZ
	mov	ax, '('*256+'*'
	stosw
	call	BUFFER_ADVANCE
	retf
; LIST_CLOSE_PAREN: end the code field's group with ")".
LIST_CLOSE_PAREN:	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	dec	di
	mov	ax, ' '*256+')'
	stosw
	call	BUFFER_ADVANCE
	retf
; FAR_LIST_SOURCE_LINE: a far entry (call and RETF) to LIST_SOURCE_LINE.
FAR_LIST_SOURCE_LINE:	call	LIST_SOURCE_LINE
	retf
; FAR_XREF_NOTE_DEF, FAR_XREF_NOTE_USE, FAR_XREF_NOTE_NOCREF: a cross-reference entry
; (NEW_XREF_ENTRY, XREF_ADD) for a symbol. FAR_XREF_NOTE_DEF records the definition (kind 1) of
; the symbol AX, and FAR_XREF_NOTE_USE a use of the symbol BX; both only with cross-referencing on
; (LISTF_CREF). FAR_XREF_NOTE_NOCREF always records a %NOCREF name AX (kind 2), after
; which the symbol's uses are no longer recorded.
FAR_XREF_NOTE_DEF:	test	word ptr ds:[LISTING_FLAGS], LISTF_CREF
	je	@@1
	mov	bx, ax
	call	NEW_XREF_ENTRY
	mov	byte ptr es:[XENT_FLAGS], 1
	call	XREF_ADD
@@1:	retf
FAR_XREF_NOTE_USE:	test	word ptr ds:[LISTING_FLAGS], LISTF_CREF
	je	@@1
	call	NEW_XREF_ENTRY
	call	XREF_ADD
@@1:	retf
FAR_XREF_NOTE_NOCREF:	mov	bx, ax
	call	NEW_XREF_ENTRY
	mov	byte ptr es:[XENT_FLAGS], 2
	call	XREF_ADD
	retf
; SET_DEPTH_WIDTH: %DEPTH: the nesting depth field's width (DEPTH_FIELD) set to CL, through
; SET_FIELD_WIDTH.
SET_DEPTH_WIDTH:	mov	bx, DEPTH_FIELD
; SET_FIELD_WIDTH, SET_DEPTH_WIDTH, SET_LINUM_WIDTH, SET_PCNT_WIDTH: the width CL of a listing
; line's field: the nesting depth (DEPTH_FIELD, %DEPTH), the line number (LINUM_FIELD, %LINUM), the
; location counter (PCNT_FIELD, %PCNT). The code bytes are at LIST_CODE_FIELD (%BIN), the source
; text at LIST_TEXT_FIELD (%TEXT).
SET_FIELD_WIDTH:	xor	ch, ch
	mov	word ptr [bx+LFLD_WIDTH], cx
	retf
SET_LINUM_WIDTH:	mov	bx, LINUM_FIELD
	jmp	SET_FIELD_WIDTH
SET_PCNT_WIDTH:	mov	bx, PCNT_FIELD
	jmp	SET_FIELD_WIDTH
; SET_BIN_WIDTH, SET_TEXT_WIDTH: %BIN's and %TEXT's field widths.
SET_BIN_WIDTH:	mov	bx, LIST_CODE_FIELD
	jmp	SET_FIELD_WIDTH
SET_TEXT_WIDTH:	mov	bx, LIST_TEXT_FIELD
	jmp	SET_FIELD_WIDTH
; SET_TAB_SIZE: %TABSIZE: the tab width CX (LIST_TAB_SIZE; 8 for 0 or above 15).
SET_TAB_SIZE:	jcxz	@@1
	cmp	cx, 10h
	jb	@@2
@@1:	mov	cx, 8
@@2:	mov	word ptr ds:[LIST_TAB_SIZE], cx
	retf
; LIST_NEW_PAGE: when the listing is at the top of a page (LIST_AT_PAGE_TOP, set by a form feed),
; the page heading. It writes the banner line with date, time and "Page" with the page number
; (advanced here), the source name line, the TITLE line (copied again from the TITLE text), the
; SUBTTL line and a blank line, counted as 5 lines of the page. Does nothing elsewhere.
LIST_NEW_PAGE:	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 0
	je	@@1
	push	si
	mov	byte ptr ds:[LIST_AT_PAGE_TOP], 0
	mov	word ptr ds:[LIST_PAGE_LINES], 0
	inc	word ptr ds:[LIST_PAGE_NUMBER]
	mov	cx, word ptr ds:[BANNER_FIELD_WIDTH]
	add	cx, 14h
	call	LIST_ROOM
	mov	bx, BANNER_FIELD
	call	@@2
	mov	si, PAGE_TEXT
	call	COPY_STRING
	call	PUT_PAGE_NUMBER
	call	LIST_WRITE_LINE
	mov	cx, word ptr ds:[SOURCE_FIELD_WIDTH]
	call	LIST_ROOM
	mov	bx, SOURCE_FIELD
	call	@@3
	call	LIST_WRITE_LINE
	push	ss
	pop	es
	mov	di, PAGE_TITLE
	mov	cx, word ptr ds:[TITLE_LENGTH]
	push	cs
	call	SET_TITLE
	mov	cx, word ptr ds:[TITLE_FIELD_WIDTH]
	call	LIST_ROOM
	mov	bx, TITLE_FIELD
	call	@@3
	call	LIST_WRITE_LINE
	mov	cx, word ptr ds:[SUBTITLE_FIELD_WIDTH]
	call	LIST_ROOM
	mov	bx, SUBTITLE_FIELD
	call	@@3
	call	LIST_WRITE_LINE
	xor	cx, cx
	call	LIST_ROOM
	call	LIST_WRITE_LINE
	add	word ptr ds:[LIST_PAGE_LINES], 5
	pop	si
@@1:	ret
@@2:	call	@@3
	mov	cx, dx
	mov	al, ' '
	rep stosb
	ret
@@3:	push	ds
	mov	dx, word ptr [bx+LFLD_WIDTH]
	mov	ax, word ptr [bx]
	mov	ds, ax
	mov	cx, word ptr ds:[TBUF_LENGTH]
	jcxz	@@5
	mov	si, word ptr ds:[TBUF_START]
	cmp	cx, dx
	jb	@@4
	mov	cx, word ptr ss:[bx+LFLD_WIDTH]
@@4:	sub	dx, cx
	rep movsb
@@5:	pop	ds
	ret
; COPY_STRING: copy the zero-ended string at SI to DI, without the zero.
COPY_STRING:	lodsb
	or	al, al
	je	@@1
	stosb
	jmp	COPY_STRING
@@1:	ret
; EXPAND_TABS: copy a source line (SI) to DI up to its CR, at most CX columns, with its tabs
; expanded to the tab size (LIST_TAB_SIZE) and its line feeds and end-of-file marks dropped.
EXPAND_TABS:	push	bx
	mov	dx, di
	mov	bx, cx
@@1:	lodsb
	cmp	al, TAB
	je	@@2
	cmp	al, LF
	je	@@1
	cmp	al, EOF_CHAR
	je	@@1
	cmp	al, CR
	je	@@4
	mov	cx, di
	sub	cx, dx
	cmp	cx, bx
	jae	@@4
	stosb
	jmp	@@1
@@2:	mov	cx, di
	sub	cx, dx
	mov	ax, word ptr ds:[LIST_TAB_SIZE]
@@3:	sub	cx, ax
	jae	@@3
	add	cx, ax
	neg	cx
	add	cx, ax
	mov	ax, di
	sub	ax, dx
	add	ax, cx
	cmp	ax, bx
	ja	@@4
	mov	al, ' '
	rep stosb
	jmp	@@1
@@4:	pop	bx
	ret
; LIST_GET_DATE: the date for the listing's page heading.
LIST_GET_DATE:	push	es
	push	di
	push	cs
	call	GET_DATE
	pop	di
	pop	es
; PUT_THREE_NUMBERS, PUT_TIME: three two-digit numbers (CH, CL, DH) with separators AL between;
; PUT_TIME puts DOS's time so.
PUT_THREE_NUMBERS:	push	cx
	mov	cl, ch
	call	PUT_TWO_DIGITS
	stosb
	pop	cx
	call	PUT_TWO_DIGITS
	stosb
	mov	cl, dh
	jmp	PUT_TWO_DIGITS
PUT_TIME:	push	es
	push	di
	push	cs
	call	GET_TIME
	pop	di
	pop	es
	jmp	PUT_THREE_NUMBERS
; PUT_PAGE_NUMBER: "section-page" (LIST_SECTION_NUMBER, LIST_PAGE_NUMBER; the section only when not
; 0).
PUT_PAGE_NUMBER:	mov	cx, word ptr ds:[LIST_SECTION_NUMBER]
	jcxz	@@1
	call	PUT_DECIMAL
	mov	al, '-'
	stosb
@@1:	mov	cx, word ptr ds:[LIST_PAGE_NUMBER]
	jmp	PUT_DECIMAL
; LIST_LINE_OUT: write a listing line made by the routine SI, with the page heading first when a
; page starts, and a form feed when the page is full (LIST_PAGE_LINES lines of LIST_PAGE_LENGTH).
LIST_LINE_OUT:	cmp	byte ptr ds:[LIST_LINE_UNLISTED], 0
	jne	@@2
	call	LIST_NEW_PAGE
	push	si
	call	si
	pop	si
	inc	word ptr ds:[LIST_PAGE_LINES]
	mov	ax, word ptr ds:[LIST_PAGE_LINES]
	cmp	ax, word ptr ds:[LIST_PAGE_LENGTH]
	jb	@@1
	push	si
	call	LIST_FORM_FEED
	pop	si
@@1:	test	word ptr ds:[LISTING_FLAGS], LISTF_TRUNCATE
	jne	@@2
	cmp	byte ptr ds:[LIST_LINE_CONTINUES], 0
	je	@@2
	mov	byte ptr ds:[LIST_LINE_CONTINUES], 0
	jmp	LIST_LINE_OUT
@@2:	ret
; LIST_SOURCE_LINE: write the current line's listing line (LIST_FIELDS_LINE through LIST_LINE_OUT,
; with continuation lines, unless %TRUNC, for fields that do not fit), then its error messages,
; each on its own line (LIST_ERROR_LINE; under %TRUNC only the first). Then clear the fields and
; LIST_LINE_UNLISTED for the next line.
LIST_SOURCE_LINE:	mov	ax, word ptr ds:[LIST_TEXT_FIELD]
	mov	word ptr ds:[LIST_TEXT_FIELD+2], ax
	mov	ax, word ptr ds:[LIST_ERROR_FIELD]
	mov	word ptr ds:[LIST_ERROR_FIELD+2], ax
	mov	es, word ptr ds:[LIST_CODE_FIELD]
	mov	ax, 6
	mov	word ptr es:[TBUF_START], ax
	mov	si, offset LIST_FIELDS_LINE
	call	LIST_LINE_OUT
	mov	es, word ptr ds:[LIST_ERROR_FIELD]
	cmp	word ptr es:[TBUF_LENGTH], 0
	je	@@1
	mov	si, offset LIST_ERROR_LINE
	call	LIST_LINE_OUT
	mov	bx, LIST_ERROR_FIELD
	call	BUFFER_CLEAR
@@1:	mov	byte ptr ds:[LIST_LINE_UNLISTED], 0
	mov	bx, DEPTH_FIELD
	call	BUFFER_CLEAR
	mov	bx, LINUM_FIELD
	call	BUFFER_CLEAR
	mov	bx, PCNT_FIELD
	call	BUFFER_CLEAR
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_CLEAR
	mov	bx, LIST_TEXT_FIELD
	call	BUFFER_CLEAR
	ret
; LIST_ERROR_LINE, LIST_FIELDS_LINE: the line routines LIST_SOURCE_LINE gives LIST_LINE_OUT.
; LIST_ERROR_LINE writes a line of the error message field, made as wide as the page.
; LIST_FIELDS_LINE writes a source line's listing line: the next listing line number
; (LIST_LINE_NUMBER), then the depth, line number and location fields right-aligned, the code
; bytes and the source text.
LIST_ERROR_LINE:	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]
	mov	word ptr ds:[LIST_ERROR_FIELD+LFLD_WIDTH], ax
	mov	cx, ax
	add	cx, 3
	call	LIST_ROOM
	mov	bx, LIST_ERROR_FIELD
	call	PUT_FIELD
	jmp	LIST_WRITE_LINE
LIST_FIELDS_LINE:	mov	ax, word ptr ds:[LINUM_FIELD]
	mov	word ptr ds:[LINUM_FIELD+2], ax
	mov	bx, LINUM_FIELD
	call	BUFFER_POINTER
	inc	word ptr ds:[LIST_LINE_NUMBER]
	mov	cx, word ptr ds:[LIST_LINE_NUMBER]
	call	PUT_DECIMAL
	call	BUFFER_SET_LENGTH
	call	FIELDS_WIDTH_TEXT
	call	LIST_ROOM
	mov	bx, DEPTH_FIELD
	call	PUT_FIELD_RIGHT
	mov	bx, LINUM_FIELD
	call	PUT_FIELD_RIGHT
	mov	bx, PCNT_FIELD
	call	PUT_FIELD_RIGHT
	mov	bx, LIST_CODE_FIELD
	call	PUT_FIELD_PADDED
	mov	bx, LIST_TEXT_FIELD
	call	PUT_FIELD
	call	TRIM_BLANKS
	jmp	LIST_WRITE_LINE
; PUT_FIELD_PADDED, PUT_FIELD: the field BX's current text block into the listing line at ES:DI,
; at most the field's width, leaving DX = the columns left. A longer text is broken before a
; blank, "(", "[" or "+" or after a ",", and the line gets "+" in the field's last column; with no
; such place it is cut at the width, without the "+". Either way the rest is kept for a
; continuation line (LIST_LINE_CONTINUES). Text that fits moves the field on to its next non-empty
; block (BUFFER_NEXT_BLOCK). PUT_FIELD_PADDED then pads with blanks to the field's width plus its
; gap, unless the width is 0.
PUT_FIELD_PADDED:	call	PUT_FIELD
	cmp	word ptr [bx+LFLD_WIDTH], 0
	je	@@1
	mov	cx, dx
	add	cx, word ptr [bx+LFLD_GAP]
	mov	al, ' '
	rep stosb
@@1:	ret
PUT_FIELD:	mov	ax, word ptr [bx+LFLD_CURRENT]
	mov	dx, word ptr [bx+LFLD_WIDTH]
	and	ax, ax
	je	@@2
	mov	ds, ax
	and	dx, dx
	je	@@2
	mov	si, word ptr ds:[TBUF_START]
	mov	cx, word ptr ds:[TBUF_LENGTH]
	cmp	cx, dx
	ja	@@3
	sub	dx, cx
	rep movsb
@@1:	call	BUFFER_NEXT_BLOCK
@@2:	push	ss
	pop	ds
	ret
@@3:	mov	cx, dx
	add	si, dx
	dec	si
	mov	al, byte ptr [si]
	jmp	short @@5
@@4:	dec	si
	mov	al, byte ptr [si]
	cmp	al, ','
	je	@@10
@@5:	cmp	al, ' '
	je	@@6
	cmp	al, '('
	je	@@6
	cmp	al, '['
	je	@@6
	cmp	al, '+'
	loopne	@@4
	jcxz	@@11
@@6:	mov	cx, si
	mov	si, word ptr ds:[TBUF_START]
	sub	cx, si
	je	@@11
	sub	dx, cx
	mov	ax, cx
	rep movsb
	mov	cx, word ptr ds:[TBUF_LENGTH]
	sub	cx, ax
@@7:	cmp	byte ptr [si], ' '
	jne	@@8
	inc	si
	loop	@@7
@@8:	sub	si, word ptr ds:[TBUF_START]
	add	word ptr ds:[TBUF_START], si
	sub	word ptr ds:[TBUF_LENGTH], si
	je	@@1
	mov	cx, dx
	jcxz	@@9
	dec	cx
	mov	al, ' '
	rep stosb
	mov	al, '+'
	stosb
	xor	dx, dx
@@9:	push	ss
	pop	ds
	mov	byte ptr ds:[LIST_LINE_CONTINUES], 1
	ret
@@10:	inc	si
	jmp	@@6
@@11:	mov	cx, dx
	rep movsb
	xor	dx, dx
	jmp	@@8
; PUT_FIELD_RIGHT: the text buffer of the field BX into the listing line (ES:DI), right-aligned
; (blanks first); a text longer than the field keeps its end, its first character shown replaced
; by "*"; then the field's gap ([BX+4]) of blanks. A field with no buffer gives only blanks (width
; and gap); a field of width 0 gives nothing, not even its gap. For the depth, line number and
; location fields.
PUT_FIELD_RIGHT:	call	@@2
	cmp	word ptr [bx+LFLD_WIDTH], 0
	je	@@1
	mov	cx, dx
	add	cx, word ptr [bx+LFLD_GAP]
	mov	al, ' '
	rep stosb
@@1:	ret
@@2:	mov	ax, word ptr [bx+LFLD_CURRENT]
	mov	dx, word ptr [bx+LFLD_WIDTH]
	and	ax, ax
	je	@@4
	mov	ds, ax
	and	dx, dx
	je	@@4
	mov	si, word ptr ds:[TBUF_START]
	mov	cx, word ptr ds:[TBUF_LENGTH]
	cmp	cx, dx
	ja	@@5
	sub	dx, cx
	xchg	dx, cx
	mov	al, ' '
	rep stosb
	mov	cx, dx
	rep movsb
@@3:	xor	dx, dx
	call	BUFFER_NEXT_BLOCK
@@4:	push	ss
	pop	ds
	ret
@@5:	sub	cx, dx
	add	si, cx
	mov	byte ptr [si], '*'
	mov	cx, dx
	rep movsb
	jmp	@@3
; BUFFER_NEXT_BLOCK: after the text block DS of the field BX was listed, make the field's next
; non-empty block current ([BX+2], 0 when there is none). When there is one, set
; LIST_LINE_CONTINUES so it is listed on a continuation line.
BUFFER_NEXT_BLOCK:	mov	ax, word ptr ds:[TBUF_NEXT]
	and	ax, ax
	je	@@1
	mov	ds, ax
	cmp	word ptr ds:[TBUF_LENGTH], 0
	je	BUFFER_NEXT_BLOCK
	mov	byte ptr ss:[LIST_LINE_CONTINUES], 1
@@1:	mov	word ptr ss:[bx+LFLD_CURRENT], ax
	ret
; TRIM_BLANKS: back DI over the trailing blanks of the text before it.
TRIM_BLANKS:	mov	cx, di
	jcxz	@@1
	dec	di
	std
	mov	al, ' '
	repe scasb
	cld
	inc	di
	inc	di
@@1:	ret
; FIELDS_WIDTH_ALL: CX = the width of all of a listing line's fields, the cross-reference column
; included.
FIELDS_WIDTH_ALL:	call	FIELDS_WIDTH_TEXT
	add	cx, word ptr ds:[XREF_FIELD_WIDTH]
	ret
; FIELDS_WIDTH_TEXT: CX = the width of a listing line's fields with the text field, and 3 more.
FIELDS_WIDTH_TEXT:	call	FIELDS_WIDTH
	add	cx, word ptr ds:[LIST_TEXT_FIELD+LFLD_WIDTH]
	add	cx, 3
	ret
; FIELDS_WIDTH, FIELDS_WIDTH_TEXT, FIELDS_WIDTH_ALL: CX = the width of a listing line's fields:
; FIELDS_WIDTH the depth, line number, location and code fields with all the gaps (the text
; field's included) but not the text field's width; FIELDS_WIDTH_TEXT that plus the text field and
; 3; FIELDS_WIDTH_ALL that plus the cross-reference column.
FIELDS_WIDTH:	mov	cx, word ptr ds:[DEPTH_FIELD_WIDTH]
	add	cx, word ptr ds:[LINUM_FIELD+LFLD_WIDTH]
	add	cx, word ptr ds:[PCNT_FIELD_WIDTH]
	add	cx, word ptr ds:[LIST_CODE_FIELD+LFLD_WIDTH]
	add	cx, word ptr ds:[DEPTH_FIELD_GAP]
	add	cx, word ptr ds:[LINUM_FIELD+4]
	add	cx, word ptr ds:[PCNT_FIELD_GAP]
	add	cx, word ptr ds:[LIST_CODE_FIELD+4]
	add	cx, word ptr ds:[LIST_TEXT_FIELD+4]
	ret
; LIST_LAYOUT: the title and subtitle fields get the page width (79 below 60 columns), the text
; field what the other fields and the gaps (FIELDS_WIDTH, the text field's gap included) leave of
; it, 23 at least (an unsigned compare: a negative remainder wraps and is kept).
LIST_LAYOUT:	call	FIELDS_WIDTH
	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]
	cmp	ax, 3Ch
	jae	@@1
	mov	ax, 4Fh
@@1:	mov	word ptr ds:[TITLE_FIELD_WIDTH], ax
	mov	word ptr ds:[SUBTITLE_FIELD_WIDTH], ax
	sub	ax, cx
	cmp	ax, 17h
	ja	@@2
	mov	ax, 17h
@@2:	mov	word ptr ds:[LIST_TEXT_FIELD+LFLD_WIDTH], ax
	ret
; LIST_TABLE_FIELDS: the symbol table's column layout (LAYOUT_SYMTAB_XREF with cross-references,
; else LAYOUT_SYMTAB_PLAIN).
LIST_TABLE_FIELDS:	test	word ptr ds:[LISTING_FLAGS], LISTF_CREF_COLUMN
	je	@@1
	mov	si, LAYOUT_SYMTAB_XREF
	jmp	short @@2
@@1:	mov	si, LAYOUT_SYMTAB_PLAIN
@@2:	xor	di, di
@@3:	cmp	word ptr [si+SCOL_SHARE], -1
	je	@@6
	mov	bx, 64h
	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]
	mul	bx
	div	word ptr [si+SCOL_SHARE]
	xor	bx, bx
	mov	bl, byte ptr [si+SCOL_MAX]
	cmp	ax, bx
	ja	@@4
	mov	bl, byte ptr [si+SCOL_MIN]
	cmp	ax, bx
	ja	@@5
@@4:	mov	ax, bx
@@5:	mov	bx, word ptr [si]
	mov	word ptr [bx+LFLD_WIDTH], ax
	add	di, ax
	add	si, 6
	jmp	@@3
@@6:	mov	cl, byte ptr [si+SCOL_MAX]
	xor	ch, ch
	add	di, cx
	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]
	sub	ax, di
	jb	@@7
	mov	cl, byte ptr [si+SCOL_MIN]
	cmp	ax, cx
	ja	@@8
@@7:	mov	ax, cx
@@8:	mov	bx, word ptr [si]
	mov	word ptr [bx+LFLD_WIDTH], ax
	ret
; BUFFER_POINTER, BUFFER_ADVANCE: ES:DI = the write position of the text buffer BX; after
; writing, move it on to DI.
BUFFER_POINTER:	mov	es, word ptr [bx+LFLD_CURRENT]
	mov	di, word ptr es:[TBUF_START]
	ret
; BUFFER_SET_LENGTH: the text buffer ES now ends at DI.
BUFFER_SET_LENGTH:	sub	di, word ptr es:[TBUF_START]
	mov	word ptr es:[TBUF_LENGTH], di
	ret
BUFFER_ADVANCE:	sub	di, word ptr es:[TBUF_START]
	add	word ptr es:[TBUF_LENGTH], di
	add	word ptr es:[TBUF_START], di
	ret
; BUFFER_CLEAR: empty the chain of text buffers BX.
BUFFER_CLEAR:	mov	ax, word ptr [bx]
	mov	word ptr [bx+LFLD_CURRENT], ax
@@1:	mov	es, ax
	mov	word ptr es:[TBUF_LENGTH], 0
	mov	ax, 6
	mov	word ptr es:[TBUF_START], ax
	mov	ax, word ptr es:[TBUF_NEXT]
	and	ax, ax
	jne	@@1
	ret
; LIST_WRITE_LINE: end the listing line built at LIST_LINE_START (trailing blanks off, tabs for
; blanks when they line up) and keep it in the output buffer.
LIST_WRITE_LINE:	push	si
	mov	si, word ptr ds:[LIST_LINE_START]
	push	es
	pop	ds
	mov	cx, di
	mov	di, si
	sub	cx, si
	xor	dx, dx
	xor	bx, bx
	jcxz	@@4
@@1:	test	bl, 7
	jne	@@2
	and	dx, dx
	je	@@2
	mov	al, TAB
	stosb
	xor	dx, dx
@@2:	inc	bx
	lodsb
	cmp	al, ' '
	je	@@3
	push	cx
	push	ax
	mov	cx, dx
	mov	al, ' '
	rep stosb
	pop	ax
	pop	cx
	xor	dx, dx
	stosb
	loop	@@1
	jmp	short @@4
@@3:	inc	dx
	loop	@@1
@@4:	pop	si
	push	ss
	pop	ds
	mov	ax, 0A0Dh
	stosw
; LIST_SET_OUT_POS: LIST_OUT_POS := DI, the new end of the text in the listing's output buffer
; (the end of LIST_WRITE_LINE; also after LIST_FORM_FEED's form feed).
LIST_SET_OUT_POS:	mov	word ptr ds:[LIST_OUT_POS], di
	ret
; LIST_ROOM, LIST_ROOM_FLUSH, LIST_FLUSH: ES:DI = where the next CX bytes go in the listing's
; output buffer (LIST_OUT_POS). When they do not fit, the buffered text is written to the file
; first, in whole 4 KB pieces when there is that much. LIST_ROOM counts 2 more for the CR LF and
; marks DI as the start of a new line (LIST_LINE_START). LIST_FLUSH writes the whole buffer. Fatal
; 7 on a write error.
LIST_ROOM:	add	cx, 2
	call	LIST_ROOM_FLUSH
	mov	word ptr ds:[LIST_LINE_START], di
	ret
LIST_ROOM_FLUSH:	les	di, dword ptr ds:[LIST_OUT_POS]
	add	cx, di
	cmp	cx, word ptr ds:[LIST_BUFFER_BYTES]
	ja	@@1
	ret
@@1:	mov	ax, word ptr ds:[LIST_OUT_POS]
	and	ax, 0F000h
	je	LIST_FLUSH
	mov	cx, ax
	mov	ax, word ptr ds:[LIST_OUT_POS+2]
	xor	dx, dx
	mov	bx, word ptr ds:[LIST_FILE_HANDLE]
	push	cx
	push	cs
	call	DOS_WRITE
	pop	si
	jb	@@2
	xor	di, di
	mov	cx, word ptr ds:[LIST_OUT_POS]
	sub	cx, si
	mov	ds, word ptr ds:[LIST_OUT_POS+2]
	push	ds
	pop	es
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	push	ss
	pop	ds
	mov	word ptr ds:[LIST_OUT_POS], di
	ret
@@2:	jmp	FATAL_LIST_WRITE
LIST_FLUSH:	mov	cx, word ptr ds:[LIST_OUT_POS]
	mov	ax, word ptr ds:[LIST_OUT_POS+2]
	xor	dx, dx
	mov	bx, word ptr ds:[LIST_FILE_HANDLE]
	push	cs
	call	DOS_WRITE
	jb	@@1
	mov	es, word ptr ds:[LIST_OUT_POS+2]
	xor	di, di
	mov	word ptr ds:[LIST_OUT_POS], di
	ret
@@1:	jmp	FATAL_LIST_WRITE
; PUT_DECIMAL, PUT_DIGIT, PUT_TWO_DIGITS: CX in decimal at ES:DI, without leading zeros (or the
; two digits of a number to 99).
PUT_DECIMAL:	push	ax
	push	si
	mov	ah, '0'
	mov	si, 2710h
	call	PUT_DIGIT
	mov	si, 3E8h
	call	PUT_DIGIT
	mov	si, 64h
	call	PUT_DIGIT
	mov	si, 0Ah
	call	PUT_DIGIT
	mov	si, 1
	mov	ah, 0FFh
	call	PUT_DIGIT
	pop	si
	pop	ax
	ret
PUT_DIGIT:	mov	al, '0'-1
@@1:	inc	al
	sub	cx, si
	jae	@@1
	add	cx, si
	cmp	al, ah
	je	@@2
	mov	ah, 0FFh
	stosb
@@2:	ret
PUT_TWO_DIGITS:	push	ax
	push	si
	mov	ah, '0'
	cmp	cl, 63h
	ja	@@1
	mov	ch, 0
	mov	ah, 0FFh
	mov	si, 0Ah
	call	PUT_DIGIT
	mov	si, 1
	call	PUT_DIGIT
@@1:	pop	si
	pop	ax
	ret
; PUT_HEX_NZ: the CX bytes at SI in hex, most significant first, the leading zero bytes left out.
PUT_HEX_NZ:	add	si, cx
	dec	si
	std
@@1:	lodsb
	or	al, al
	loope	@@1
	inc	cx
	inc	si
	jmp	short PUT_HEX_BYTE
; PUT_HEX, PUT_HEX_NZ: the CX bytes at SI in hex, most significant first (PUT_HEX_NZ: without
; leading zero bytes).
PUT_HEX:	add	si, cx
	dec	si
; PUT_HEX_BACKWARD, PUT_HEX_BYTE: CX bytes as hex digits at ES:DI, from the byte at SI downward
; (the bytes of a number, most significant first). PUT_HEX_BACKWARD sets the direction flag, and
; PUT_HEX_BYTE is entered with it set already (PUT_HEX_NZ). The direction flag is clear on return.
PUT_HEX_BACKWARD:	std
PUT_HEX_BYTE:	lodsb
	cld
	push	ax
	shr	al, 1
	shr	al, 1
	shr	al, 1
	shr	al, 1
	call	@@1
	pop	ax
	call	@@1
	loop	PUT_HEX_BACKWARD
	ret
@@1:	and	al, 0Fh
	cmp	al, 0Ah
	jae	@@2
	add	al, '0'
	stosb
	ret
@@2:	add	al, 'A'-10
	stosb
	ret
; NEW_XREF_ENTRY, XREF_ADD: a cross-reference entry for the symbol BX (one paragraph from a pool
; of up to 100h paragraphs; ES = it), holding the source, the source line and the listing line.
; XREF_ADD makes it the symbol's node in the name-ordered tree (XREF_TREE_ROOT), or appends it to
; the chain of the symbol's existing node. A use of a symbol marked by %NOCREF (node flag 2) is
; freed instead.
NEW_XREF_ENTRY:	cmp	word ptr ds:[XREF_POOL_LEFT], 0
	jne	@@1
	mov	ax, 1
	mov	cx, 100h
	push	cs
	call	ALLOC_BLOCK
	mov	word ptr ds:[XREF_POOL_NEXT], ax
	mov	word ptr ds:[XREF_POOL_LEFT], cx
@@1:	mov	es, word ptr ds:[XREF_POOL_NEXT]
	mov	ax, 1
	add	word ptr ds:[XREF_POOL_NEXT], ax
	sub	word ptr ds:[XREF_POOL_LEFT], ax
	xor	ax, ax
	mov	di, ax
	stosw
	stosw
	stosw
	stosw
	mov	word ptr es:[XENT_SYMBOL], bx
	mov	ax, word ptr ds:[LIST_LINE_NUMBER]
	mov	word ptr es:[XENT_LIST_LINE], ax
	mov	ax, word ptr ds:[LINE_SOURCE]
	mov	word ptr es:[XENT_SOURCE], ax
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	word ptr es:[XENT_LINE], ax
	ret
XREF_ADD:	mov	bx, es
	mov	cx, word ptr ds:[XREF_TREE_ROOT]
	jcxz	@@9
@@1:	mov	dx, word ptr es:[XENT_SYMBOL]
	mov	si, word ptr es:[XENT_FLAGS]
	push	es
	mov	es, cx
	mov	ax, word ptr es:[XENT_SYMBOL]
	cmp	ax, dx
	je	@@5
	push	es
	push	bx
	call	COMPARE_SYMBOL_NAMES
	pop	bx
	pop	es
	ja	@@3
	mov	cx, word ptr es:[XENT_AFTER]
	jcxz	@@2
	pop	es
	jmp	@@1
@@2:	pop	ax
	mov	word ptr es:[XENT_AFTER], bx
	ret
@@3:	mov	cx, word ptr es:[XENT_BEFORE]
	jcxz	@@4
	pop	es
	jmp	@@1
@@4:	pop	ax
	mov	word ptr es:[XENT_BEFORE], bx
	ret
@@5:	pop	ax
	test	byte ptr es:[XENT_FLAGS], 2
	jne	@@8
	and	si, 2
	or	word ptr es:[XENT_FLAGS], si
@@6:	mov	cx, word ptr es:[XENT_NEXT]
	jcxz	@@7
	mov	es, cx
	jmp	@@6
@@7:	mov	word ptr es:[XENT_NEXT], bx
	ret
@@8:	test	si, 1
	jne	@@6
	mov	ax, bx
	mov	dx, 1
	push	cs
	call	FREE_BLOCK
	ret
@@9:	mov	word ptr ds:[XREF_TREE_ROOT], bx
	ret
; COMPARE_SYMBOL_NAMES: the names of the symbols AX and DX compared (for sorting).
COMPARE_SYMBOL_NAMES:	mov	es, ax
	call	far ptr FAR_SYMBOL_NAME
	push	es
	mov	si, di
	mov	bx, cx
	mov	es, dx
	call	far ptr FAR_SYMBOL_NAME
	pop	ds
	cmp	cx, bx
	mov	bh, cl
	jb	@@1
	mov	cl, bl
@@1:	repe cmpsb
	je	@@2
	push	ss
	pop	ds
	ret
@@2:	cmp	bl, bh
	push	ss
	pop	ds
	ret
; NOTE_ALL_SYMBOL_NAMES: XREF_NOTE_NAME for every symbol (FOR_EACH_SYMBOL, with SI the near stub
; XREF_NOTE_NAME_STUB in CODE0 that calls it), so that every symbol is in the cross-reference tree
; before LIST_SYMBOLS takes them out in name order.
NOTE_ALL_SYMBOL_NAMES:	mov	si, offset XREF_NOTE_NAME_STUB	; the near stub calling XREF_NOTE_NAME
	call	far ptr FAR_FOR_EACH_SYMBOL
	ret
; XREF_NOTE_NAME: put the symbol AX in the cross-reference tree, as a name-only entry (flag 4),
; when it has no node there yet (otherwise the entry is freed again). Not for .TYPE, undefined
; symbols, registers or names beginning with a digit. Called for every symbol before the symbol
; table is listed (NOTE_ALL_SYMBOL_NAMES), so the tree holds all of them in name order.
XREF_NOTE_NAME:	cmp	ax, word ptr ds:[KW_DOT_TYPE]	; ".TYPE"
	je	@@2
	mov	bx, ax
	call	far ptr FAR_SYMBOL_KIND
	and	al, 3Fh
	je	@@2
	test	al, 20h
	jne	@@1
	cmp	al, 0Bh
	je	@@2
	cmp	al, 7
	je	@@2
@@1:	call	NEW_XREF_ENTRY
	mov	byte ptr es:[XENT_FLAGS], 4
	call	@@3
@@2:	retf
@@3:	mov	bx, es
	mov	cx, word ptr ds:[XREF_TREE_ROOT]
	jcxz	@@9
@@4:	mov	dx, word ptr es:[XENT_SYMBOL]
	push	es
	mov	es, cx
	mov	ax, word ptr es:[XENT_SYMBOL]
	cmp	ax, dx
	je	@@8
	push	es
	push	bx
	call	COMPARE_SYMBOL_NAMES
	pop	bx
	pop	es
	ja	@@6
	mov	cx, word ptr es:[XENT_AFTER]
	jcxz	@@5
	pop	es
	jmp	@@4
@@5:	pop	ax
	mov	word ptr es:[XENT_AFTER], bx
	ret
@@6:	mov	cx, word ptr es:[XENT_BEFORE]
	jcxz	@@7
	pop	es
	jmp	@@4
@@7:	pop	ax
	mov	word ptr es:[XENT_BEFORE], bx
	ret
@@8:	pop	ax
	mov	ax, bx
	mov	dx, 1
	push	cs
	call	FREE_BLOCK
	ret
@@9:	mov	word ptr ds:[XREF_TREE_ROOT], bx
	ret
; LIST_SYMBOLS: the symbol table. The symbols (all but .TYPE, undefined symbols, registers and
; names beginning with a digit) are put in the cross-reference tree (NOTE_ALL_SYMBOL_NAMES) and
; taken out in name order into the sorted list (SORTED_SYMBOLS). Each gets its line in the "Symbol
; Name" table (SYMTAB_SYMBOL_LINE, which leaves out symbols by %CREFREF and %CREFUREF, and kinds
; with their own tables). Then, through SYMTAB_SECTIONS, come the "Macro Name", "Structure Name",
; "Record Name" and "Groups & Segments" tables, each with its heading only when it has a symbol.
LIST_SYMBOLS:	call	NOTE_ALL_SYMBOL_NAMES
	call	HEADING_SYMBOLS
	call	SYMTAB_START
	call	@@11
	jcxz	@@2
	mov	word ptr ds:[SORTED_SYMBOLS], cx
	mov	word ptr ds:[SORTED_SYMBOLS_TAIL], cx
	call	SYMTAB_SYMBOL_LINE
@@1:	call	@@11
	jcxz	@@2
	mov	es, word ptr ds:[SORTED_SYMBOLS_TAIL]
	mov	word ptr es:[XENT_SORTED], cx
	mov	word ptr ds:[SORTED_SYMBOLS_TAIL], cx
	call	SYMTAB_SYMBOL_LINE
	jmp	@@1
@@2:	mov	word ptr ds:[SYMTAB_SECTION_PTR], SYMTAB_SECTIONS
@@3:	cmp	word ptr ds:[SYMTAB_SECTION_PTR], SYMTAB_SECTIONS_END
	je	@@6
	mov	cx, word ptr ds:[SORTED_SYMBOLS]
	mov	byte ptr ds:[TABLE_HEADING_PENDING], 1
@@4:	jcxz	@@10
	mov	es, cx
	push	es
	mov	word ptr ds:[SYMTAB_ENTRY], cx
	mov	word ptr ds:[SORTED_SYMBOLS_TAIL], cx
	mov	ax, word ptr es:[XENT_SYMBOL]
	mov	word ptr ds:[SYMTAB_SYMBOL], ax
	call	far ptr FAR_SYMBOL_KIND
	mov	word ptr ds:[SYMTAB_SYMBOL_INFO], di
	mov	byte ptr ds:[SYMTAB_SYMBOL_KIND], al
	test	al, 20h
	jne	@@5
	mov	bx, word ptr ds:[SYMTAB_SECTION_PTR]
	mov	ah, byte ptr [bx]
	and	al, 1Fh
	cmp	al, ah
	je	@@8
	cmp	ah, 6
	je	@@7
@@5:	pop	es
	mov	cx, word ptr es:[XENT_SORTED]
	jmp	@@4
@@6:	ret
@@7:	cmp	al, 5
	jne	@@5
@@8:	cmp	byte ptr ds:[TABLE_HEADING_PENDING], 0
	je	@@9
	mov	byte ptr ds:[TABLE_HEADING_PENDING], 0
	mov	bx, word ptr ds:[SYMTAB_SECTION_PTR]
	call	word ptr [bx+SSEC_HEADING]
	call	SYMTAB_START
@@9:	mov	bx, word ptr ds:[SYMTAB_SECTION_PTR]
	call	word ptr [bx+SSEC_LINE]
	jmp	@@5
@@10:	add	word ptr ds:[SYMTAB_SECTION_PTR], 6
	jmp	@@3
@@11:	mov	ax, word ptr ds:[XREF_TREE_PARENT]
	or	ax, ax
	je	@@15
	mov	es, ax
	mov	cx, word ptr es:[XENT_BEFORE]
	jcxz	@@15
@@12:	mov	dx, es
	mov	es, cx
	mov	cx, word ptr es:[XENT_BEFORE]
	jcxz	@@13
	jmp	@@12
@@13:	mov	bx, word ptr es:[XENT_AFTER]
	mov	cx, es
	mov	es, dx
	mov	word ptr es:[XENT_BEFORE], bx
	mov	word ptr ds:[XREF_TREE_PARENT], es
@@14:	mov	word ptr ds:[SYMTAB_ENTRY], cx
	ret
@@15:	mov	cx, word ptr ds:[XREF_TREE_ROOT]
	jcxz	@@14
	mov	ax, cx
	mov	es, ax
	mov	cx, word ptr es:[XENT_BEFORE]
	or	cx, cx
	jne	@@12
	mov	cx, ax
	mov	ax, word ptr es:[XENT_AFTER]
	mov	word ptr ds:[XREF_TREE_ROOT], ax
	mov	word ptr ds:[XREF_TREE_PARENT], ax
	jmp	@@14
; LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE: go on at SYMTAB_FINISH_LINE: a jump island placed after
; LIST_SYMBOLS.
LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE:	jmp	SYMTAB_FINISH_LINE
; SYMTAB_SEGMENT_LINE: the symbol table's line for a segment (kind 5) not in a group; for a group
; (kind 6),
; its heading line and then a line for each segment in it (SYMTAB_GROUP).
SYMTAB_SEGMENT_LINE:	mov	al, byte ptr ds:[SYMTAB_SYMBOL_KIND]
	and	al, 1Fh
	cmp	al, 6
	je	@@1
	mov	es, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr FAR_SEGMENT_FIELDS
	or	bx, bx
	jne	@@2
	mov	es, word ptr ds:[SYMTAB_SYMBOL]
	call	@@9
	jmp	SYMTAB_FINISH_LINE
@@1:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	mov	word ptr ds:[SYMTAB_GROUP], ax
	mov	bx, LIST_CODE_FIELD
	mov	si, TXT_GROUP
	call	PUT_HEADING
	call	SYMTAB_FINISH_LINE
	call	@@3
@@2:	ret
@@3:	mov	cx, word ptr ds:[SORTED_SYMBOLS]
@@4:	jcxz	@@8
	mov	es, cx
	mov	word ptr ds:[SYMTAB_ENTRY], cx
	mov	ax, word ptr es:[XENT_SYMBOL]
	mov	word ptr ds:[SYMTAB_SYMBOL], ax
	push	es
	call	far ptr FAR_SYMBOL_KIND
	pop	es
	test	al, 20h
	jne	@@5
	and	al, 1Fh
	cmp	al, 5
	je	@@6
@@5:	mov	cx, word ptr es:[XENT_SORTED]
	jmp	@@4
@@6:	push	es
	mov	es, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr FAR_SEGMENT_FIELDS
	cmp	bx, word ptr ds:[SYMTAB_GROUP]
	jne	@@7
	mov	es, word ptr ds:[SYMTAB_SYMBOL]
	mov	ax, 2
	push	es
	call	SYMTAB_NAME
	pop	es
	call	@@9
	call	SYMTAB_XREF_FIELD
@@7:	pop	es
	jmp	@@5
@@8:	ret
@@9:	call	far ptr FAR_SEGMENT_LOCATION
	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE+2], dx
	call	far ptr FAR_SEGMENT_FIELDS
	mov	word ptr ds:[SYMTAB_SEGMENT_ATTRS], cx
	push	di
	push	ax
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	test	word ptr ds:[SYMTAB_SEGMENT_ATTRS], 2
	je	@@10
	mov	si, TXT_BLANK
	call	COPY_STRING
	call	SYMTAB_HEX_VALUE
	mov	si, TXT_VIRT
	call	COPY_STRING
	pop	cx
	pop	ax
	jcxz	@@13
	call	COPY_NAME_TO_LINE
	jmp	short @@13
@@10:	test	word ptr ds:[SYMTAB_SEGMENT_ATTRS], 1
	mov	si, TXT_16
	je	@@11
	mov	si, TXT_32
@@11:	call	COPY_STRING
	call	SYMTAB_HEX_VALUE
	mov	cl, 4
	mov	si, word ptr ds:[SYMTAB_SEGMENT_ATTRS]
	and	si, 0E0h
	push	si
	shr	si, cl
	add	si, SEGMENT_ALIGN_NAMES
	mov	si, word ptr [si]
	call	COPY_STRING
	pop	cx
	pop	ax
	jcxz	@@12
	mov	si, word ptr ds:[SYMTAB_SEGMENT_ATTRS]
	and	si, 1Ch
	shr	si, 1
	add	si, SEGMENT_COMBINE_TEXTS
	mov	si, word ptr [si]
	call	COPY_STRING
	pop	cx
	jcxz	@@13
	call	COPY_NAME_TO_LINE
	jmp	short @@13
@@12:	pop	si
	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE+2], cx
	call	SYMTAB_HEX_VALUE
@@13:	jmp	BUFFER_SET_LENGTH
; SYMTAB_STRUCTURE_LINE, SYMTAB_RECORD_LINE, SYMTAB_SEGMENT_LINE: the symbol table's lines for a
; structure, a record, and a segment or group (SYMTAB_SECTIONS, SYMTAB_SECTIONS: kind, heading,
; writer).
SYMTAB_STRUCTURE_LINE:	call	SYMTAB_FINISH_LINE
	mov	es, word ptr ds:[SYMTAB_SYMBOL]
	mov	si, offset SYMTAB_VALUE_LINE_STUB
	call	far ptr FAR_FOR_EACH_STRUC_MEMBER
	ret
; SYMTAB_VALUE_LINE: a structure member's line in the symbol table (for FAR_FOR_EACH_STRUC_MEMBER,
; through the stub at CODE0:82h). It writes the member ES's name indented one column, its type
; (BL), its offset DX:AX in hex and, for a Struct type, the name of the structure CX. Far.
SYMTAB_VALUE_LINE:	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE+2], dx
	mov	byte ptr ds:[SYMTAB_SYMBOL_KIND], bl
	mov	word ptr ds:[SYMTAB_SYMBOL_INFO], cx
	mov	ax, 1
	call	SYMTAB_NAME
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	call	SYMTAB_TYPE_NAME
	call	SYMTAB_HEX_VALUE
	call	SYMTAB_STRUC_NAME
	call	BUFFER_ADVANCE
	call	SYMTAB_LINE_OUT
	retf
SYMTAB_RECORD_LINE:	call	SYMTAB_FINISH_LINE
	mov	es, word ptr ds:[SYMTAB_SYMBOL]
	mov	si, offset SYMTAB_FIELD_LINE_STUB
	call	far ptr FAR_FOR_EACH_RECORD_FIELD
	ret
; SYMTAB_FIELD_LINE: a record field's line in the symbol table: its width and shift as hex.
SYMTAB_FIELD_LINE:	mov	word ptr ds:[LIST_VALUE], cx
	mov	ax, 1
	call	SYMTAB_NAME
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	mov	si, LIST_VALUE
	mov	cx, 1
	call	PUT_HEX
	mov	al, ' '
	mov	cx, 4
	rep stosb
	mov	cx, 1
	mov	si, LIST_VALUE+1
	call	PUT_HEX
	call	BUFFER_ADVANCE
	call	SYMTAB_LINE_OUT
	retf
; SYMTAB_SYMBOL_LINE: the "Symbol Name" table's line for the sorted list entry CX (ES = it), for
; LIST_SYMBOLS. It writes no line under %CREFUREF (LISTF_ONLY_UNREFERENCED) when the entry has a
; chained entry after it ([ES:4]), nor under %CREFREF (200h) when it has none. For a label it
; writes its type, its segment, its location (or "---- Extern ") and a Struct type's name. For
; other kinds it writes the type and value columns through SYMTAB_VALUE_WRITERS, and writes no
; line for kinds without a writer (among them macros, structures, records, segments and groups,
; which have tables of their own, and structure members and record fields, listed under theirs).
; The line is then finished (SYMTAB_FINISH_LINE).
SYMTAB_SYMBOL_LINE:	mov	es, cx
	mov	ax, word ptr ds:[LISTING_FLAGS]
	cmp	word ptr es:[XENT_NEXT], 0
	je	@@1
	test	ax, LISTF_ONLY_UNREFERENCED
	je	@@2
	ret
@@1:	test	ax, 200h
	jne	@@3
@@2:	mov	ax, word ptr es:[XENT_SYMBOL]
	mov	word ptr ds:[SYMTAB_SYMBOL], ax
	call	far ptr FAR_SYMBOL_KIND
	mov	byte ptr ds:[SYMTAB_SYMBOL_KIND], al
	test	al, 20h
	jne	@@4
	and	al, 1Fh
	mov	ah, 0
	mov	si, SYMTAB_VALUE_WRITERS
	add	si, ax
	add	si, ax
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	cmp	word ptr [si], 0
	je	@@3
	call	word ptr [si]
	jmp	short SYMTAB_FINISH_LINE
@@3:	ret
@@4:	mov	word ptr ds:[SYMTAB_SYMBOL_INFO], di
	mov	es, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr FAR_LABEL_LOCATION
	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE+2], dx
	mov	word ptr ds:[SYMTAB_SYMBOL_SEGMENT], di
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	call	SYMTAB_TYPE_NAME
	call	SYMTAB_SEGMENT
	test	byte ptr ds:[SYMTAB_SYMBOL_KIND], 10h
	je	@@5
	mov	si, TXT_EXTERN
	call	COPY_STRING
	jmp	short @@6
@@5:	call	SYMTAB_HEX_VALUE
@@6:	call	SYMTAB_STRUC_NAME
	call	BUFFER_ADVANCE
; SYMTAB_FINISH_LINE: finish a symbol-table line. It puts the name of the symbol SYMTAB_SYMBOL in
; the name column (SYMTAB_NAME_NO_INDENT) and, when the table has a cross-reference column
; (LISTF_CREF_COLUMN), its cross-references there (SYMTAB_XREF_FIELD), then writes the line
; (SYMTAB_LINE_OUT).
SYMTAB_FINISH_LINE:	mov	es, word ptr ds:[SYMTAB_SYMBOL]
	call	SYMTAB_NAME_NO_INDENT
; SYMTAB_XREF_FIELD: the line numbers of a symbol's cross-references, in the table's last column.
SYMTAB_XREF_FIELD:	test	word ptr ds:[LISTING_FLAGS], LISTF_CREF_COLUMN
	je	@@4
	mov	bx, XREF_FIELD
	call	BUFFER_POINTER
@@1:	mov	ax, word ptr ds:[SYMTAB_ENTRY]
	or	ax, ax
	je	@@3
	mov	cx, di
	sub	cx, -2
	cmp	cx, word ptr [bx+LFLD_SIZE]
	ja	@@3
	push	es
	mov	es, ax
	mov	cx, word ptr es:[XENT_LIST_LINE]
	mov	ax, word ptr es:[XENT_NEXT]
	mov	word ptr ds:[SYMTAB_ENTRY], ax
	mov	al, byte ptr es:[XENT_FLAGS]
	pop	es
	test	al, 4
	jne	@@3
	test	al, 1
	je	@@2
	mov	al, '#'
	stosb
@@2:	inc	cx
	call	PUT_DECIMAL
	mov	ax, '  '
	stosw
	jmp	@@1
@@3:	call	BUFFER_SET_LENGTH
@@4:	jmp	SYMTAB_LINE_OUT
; SYMTAB_HEX_VALUE: the value at LIST_VALUE in hex (four or eight digits) and a blank.
SYMTAB_HEX_VALUE:	mov	si, LIST_VALUE
	mov	cx, 2
	cmp	word ptr ds:[LIST_VALUE+2], 0
	je	@@1
	add	cx, cx
@@1:	call	PUT_HEX
	mov	al, ' '
	stosb
	ret
; SYMTAB_TYPE_NAME: the name of a symbol's type (SYMTAB_SYMBOL_KIND), from SYMTAB_TYPE_NAMES.
SYMTAB_TYPE_NAME:	mov	al, byte ptr ds:[SYMTAB_SYMBOL_KIND]
	and	ax, 0Fh
	mov	si, SYMTAB_TYPE_NAMES
	add	si, ax
	add	si, ax
	mov	si, word ptr [si]
	jmp	COPY_STRING
; SYMTAB_STRUC_NAME: after a label's or structure member's type, when that type is Struct (type
; code 0Ah), the name of its structure (SYMTAB_SYMBOL_INFO); nothing for other types.
SYMTAB_STRUC_NAME:	mov	al, byte ptr ds:[SYMTAB_SYMBOL_KIND]
	and	al, 0Fh
	cmp	al, 0Ah
	je	@@1
	ret
@@1:	mov	cx, word ptr ds:[SYMTAB_SYMBOL_INFO]
	jmp	short COPY_NAME_TO_LINE
; SYMTAB_NAME_NO_INDENT: SYMTAB_NAME with no indent (AX = 0): the symbol ES's name at the start of
; the name column.
SYMTAB_NAME_NO_INDENT:	xor	ax, ax
; SYMTAB_NAME: the symbol ES's name in the symbol table's name column (LIST_TEXT_FIELD), after AX
; blanks of indent. When its stored name text (FAR_SYMBOL_NAME_TEXT) is at another address than
; its name (FAR_SYMBOL_NAME), that text follows in parentheses.
SYMTAB_NAME:	push	es
	push	ax
	mov	bx, LIST_TEXT_FIELD
	call	BUFFER_POINTER
	pop	cx
	mov	al, ' '
	rep stosb
	mov	ax, es
	pop	es
	push	es
	push	ax
	push	di
	call	far ptr FAR_SYMBOL_NAME
	mov	si, di
	push	es
	pop	ds
	pop	di
	pop	es
	mov	bx, si
	mov	dx, ds
	rep movsb
	push	ss
	pop	ds
	pop	ax
	push	di
	push	es
	mov	es, ax
	push	bx
	push	dx
	call	far ptr FAR_SYMBOL_NAME_TEXT
	pop	dx
	pop	bx
	mov	ax, es
	cmp	ax, dx
	jne	@@1
	cmp	di, bx
	jne	@@1
	pop	es
	pop	di
	jmp	short @@2
@@1:	mov	si, di
	mov	ds, ax
	pop	es
	pop	di
	mov	ax, '('*256+' '
	stosw
	rep movsb
	mov	al, ')'
	stosb
	push	ss
	pop	ds
@@2:	mov	es, word ptr ds:[LIST_TEXT_FIELD+2]
	jmp	BUFFER_SET_LENGTH
; COPY_NAME_TO_LINE: the name of the symbol CX copied to ES:DI (a listing line).
COPY_NAME_TO_LINE:	push	bx
	push	es
	push	di
	mov	es, cx
	call	far ptr FAR_SYMBOL_NAME
	mov	si, di
	push	es
	pop	ds
	pop	di
	pop	es
	rep movsb
	push	ss
	pop	ds
	pop	bx
	ret
; SYMTAB_SEGMENT: a symbol's segment and ":", or "----:" when it has none.
SYMTAB_SEGMENT:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	mov	cx, word ptr ds:[SYMTAB_SYMBOL_SEGMENT]
	jcxz	@@2
	cmp	ax, cx
	je	@@2
	call	COPY_NAME_TO_LINE
@@1:	mov	al, ':'
	stosb
	ret
@@2:	mov	si, TXT_DASHES
	call	COPY_STRING
	jmp	@@1
; SYMTAB_NEAR, SYMTAB_ALIAS, SYMTAB_TEXT, SYMTAB_EXTERN, SYMTAB_NUMBER, SYMTAB_EQUATE: the
; type and value columns of a symbol-table line, by the symbol's kind: "Near" and its address,
; "Alias" and its target, "Text" and the text macro's text, "Abs ---- Extern", "Number" and
; its value.
SYMTAB_NEAR:	mov	es, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr FAR_LABEL_DEFINED_HERE
	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE+2], dx
	mov	word ptr ds:[SYMTAB_SYMBOL_SEGMENT], di
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	mov	si, TXT_NEAR
	call	COPY_STRING
	call	SYMTAB_SEGMENT
	call	SYMTAB_HEX_VALUE
	jmp	BUFFER_ADVANCE
SYMTAB_ALIAS:	mov	si, TXT_ALIAS
	call	COPY_STRING
	call	BUFFER_ADVANCE
	mov	es, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr FAR_ALIAS_TARGET
	mov	es, ax
	call	far ptr FAR_SYMBOL_NAME
	mov	si, di
	mov	dx, es
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	push	ds
	mov	ds, dx
	rep movsb
	pop	ds
	jmp	BUFFER_ADVANCE
SYMTAB_TEXT:	mov	si, TXT_TEXT
	call	COPY_STRING
	call	BUFFER_ADVANCE
	mov	es, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr FAR_TEXT_MACRO_VALUE
	push	cs
	call	HANDLE_ADDRESS
	mov	si, di
	mov	dx, es
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	push	ds
	mov	ds, dx
	rep movsb
	pop	ds
	mov	al, ' '
	stosb
	call	BUFFER_ADVANCE
	ret
SYMTAB_EXTERN:	mov	si, TXT_ABS
	call	COPY_STRING
	mov	si, TXT_EXTERN
	call	COPY_STRING
	call	BUFFER_ADVANCE
	ret
SYMTAB_NUMBER:	mov	si, TXT_NUMBER
	call	COPY_STRING
	call	BUFFER_ADVANCE
	mov	es, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr FAR_SYMBOL_CURRENT_VALUE
	je	@@1
	mov	es, ax
	call	far ptr FAR_WRITE_OPERAND_TEXT
	call	far ptr FAR_RESET_OPERANDS
@@1:	ret
; SYMTAB_EQUATE: "Number" and the equate's value (FAR_LOAD_EQUATE_VALUE) as the symbol-table
; line's
; type and value columns.
SYMTAB_EQUATE:	mov	si, TXT_NUMBER
	call	COPY_STRING
	call	BUFFER_ADVANCE
	mov	es, word ptr ds:[SYMTAB_SYMBOL]
	call	far ptr FAR_LOAD_EQUATE_VALUE
	mov	es, ax
	call	far ptr FAR_WRITE_OPERAND_TEXT
	call	far ptr FAR_RESET_OPERANDS
	ret
; PUT_HEADING: the heading text SI into the listing text buffer BX.
PUT_HEADING:	call	BUFFER_POINTER
	call	COPY_STRING
	jmp	BUFFER_SET_LENGTH
; HEADING_SYMBOLS, HEADING_CREF, HEADING_MACROS, HEADING_STRUCTURES, HEADING_RECORDS,
; HEADING_SEGMENTS: the column headings of each table of the listing's symbol table ("Symbol
; Name", "Macro Name", "Structure Name", "Record Name", "Groups & Segments"), each with the
; cross-reference column ("Cref (defined at #)").
HEADING_SYMBOLS:	mov	bx, LIST_TEXT_FIELD
	mov	si, TXT_SYMBOL_NAME
	call	PUT_HEADING
	mov	bx, LIST_CODE_FIELD
	mov	si, TXT_TYPE_VALUE
	call	PUT_HEADING
HEADING_CREF:	mov	bx, XREF_FIELD
	mov	si, TXT_CREF_DEFINED_AT
	call	PUT_HEADING
	ret
HEADING_MACROS:	mov	bx, LIST_TEXT_FIELD
	mov	si, TXT_MACRO_NAME
	call	PUT_HEADING
	jmp	HEADING_CREF
HEADING_STRUCTURES:	mov	bx, LIST_TEXT_FIELD
	mov	si, TXT_STRUCTURE_NAME
	call	PUT_HEADING
	mov	bx, LIST_CODE_FIELD
	mov	si, TXT_TYPE_OFFSET
	call	PUT_HEADING
	jmp	HEADING_CREF
HEADING_RECORDS:	mov	bx, LIST_TEXT_FIELD
	mov	si, TXT_RECORD_NAME
	call	PUT_HEADING
	mov	bx, LIST_CODE_FIELD
	mov	si, TXT_WIDTH_SHIFT
	call	PUT_HEADING
	jmp	HEADING_CREF
HEADING_SEGMENTS:	mov	bx, LIST_TEXT_FIELD
	mov	si, TXT_GROUPS_SEGMENTS
	call	PUT_HEADING
	mov	bx, LIST_CODE_FIELD
	mov	si, TXT_BIT_SIZE_ALIGN_COMBINE
	call	PUT_HEADING
	jmp	HEADING_CREF
; SYMTAB_LINE_OUT: write the symbol-table line built in the text and code buffers.
SYMTAB_LINE_OUT:	mov	ax, word ptr ds:[LIST_CODE_FIELD]
	mov	word ptr ds:[LIST_CODE_FIELD+2], ax
	mov	es, ax
	mov	ax, 6
	mov	word ptr es:[TBUF_START], ax
	mov	si, offset SYMTAB_WRITE_LINE
	call	LIST_LINE_OUT
	mov	bx, LIST_TEXT_FIELD
	call	BUFFER_CLEAR
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_CLEAR
	mov	bx, XREF_FIELD
	call	BUFFER_CLEAR
	ret
; SYMTAB_WRITE_LINE, LIST_WRITE_FIELD_LINE: a symbol table line of three fields, or of one, written.
SYMTAB_WRITE_LINE:	call	FIELDS_WIDTH_ALL
	call	LIST_ROOM
	mov	bx, LIST_TEXT_FIELD
	call	PUT_FIELD_PADDED
	mov	bx, LIST_CODE_FIELD
	call	PUT_FIELD_PADDED
	mov	bx, XREF_FIELD
	call	PUT_FIELD
	call	TRIM_BLANKS
	jmp	LIST_WRITE_LINE
; SYMTAB_START: start a table of the symbol table. It starts a new page unless six more lines fit,
; writing the page heading when a page starts. Then it writes a blank line, the table's column
; headings (the name, type and, with cross-references, cross-reference fields set by the HEADING_
; routines) and a blank line, and clears those fields.
SYMTAB_START:	mov	es, word ptr ds:[LIST_OUT_POS+2]
	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 1
	je	@@1
	mov	ax, word ptr ds:[LIST_PAGE_LINES]
	add	ax, 6
	cmp	ax, word ptr ds:[LIST_PAGE_LENGTH]
	jbe	@@1
	call	LIST_FORM_FEED
@@1:	call	LIST_NEW_PAGE
	xor	cx, cx
	call	LIST_ROOM
	call	LIST_WRITE_LINE
	call	FIELDS_WIDTH_TEXT
	call	LIST_ROOM
	mov	bx, LIST_TEXT_FIELD
	call	PUT_FIELD_PADDED
	mov	bx, LIST_CODE_FIELD
	call	PUT_FIELD_PADDED
	test	word ptr ds:[LISTING_FLAGS], LISTF_CREF_COLUMN
	je	@@2
	mov	bx, XREF_FIELD
	call	PUT_FIELD_PADDED
@@2:	call	TRIM_BLANKS
	call	LIST_WRITE_LINE
	xor	cx, cx
	call	LIST_ROOM
	call	LIST_WRITE_LINE
	add	word ptr ds:[LIST_PAGE_LINES], 3
	mov	bx, XREF_FIELD
	call	BUFFER_CLEAR
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_CLEAR
	mov	bx, LIST_TEXT_FIELD
	call	BUFFER_CLEAR
	ret
; LIST_RECORDED_ERRORS: the recorded errors written to the listing (REPORT_ERRORS, each line
; through LIST_MESSAGE_LINE: its message, and under /z its source line first; past the most errors
; allowed, message 56h and then only the records marked 4000h).
LIST_RECORDED_ERRORS:	mov	byte ptr ds:[TABLE_HEADING_PENDING], 0
	mov	si, offset LIST_MESSAGE_LINE
	push	cs
	call	REPORT_ERRORS
	ret
; LIST_MESSAGE_LINE: the message BX expanded on a line of its own in the listing.
LIST_MESSAGE_LINE:	mov	byte ptr ds:[TABLE_HEADING_PENDING], 1
	mov	si, bx
	mov	bx, LIST_TEXT_FIELD
	call	BUFFER_POINTER
	push	es
	call	far ptr EXPAND_MESSAGE
	pop	es
	call	BUFFER_SET_LENGTH
	mov	si, offset LIST_WRITE_FIELD_LINE
	call	LIST_LINE_OUT
	mov	bx, LIST_TEXT_FIELD
	jmp	BUFFER_CLEAR
; LIST_WRITE_FIELD_LINE: a listing line of the one text field written: room for a page width
; (LIST_ROOM), the
; field put in, the line ended (LIST_WRITE_LINE).
LIST_WRITE_FIELD_LINE:	mov	cx, word ptr ds:[LIST_PAGE_WIDTH]
	call	LIST_ROOM
	mov	bx, LIST_TEXT_FIELD
	call	PUT_FIELD
	jmp	LIST_WRITE_LINE
; XREF_WRITE_RECORDS: all the cross-reference file's records. It writes a type 0 record with the
; module name SI, a type 2 record for each source file (XREF_SOURCE_RECORD), a type 3 record for
; each symbol in the sorted list that has cross-reference entries (XREF_WRITE_ENTRIES, which skips
; name-only nodes) and a type 1 end record, then writes out the buffer (XREF_FLUSH_LAST).
XREF_WRITE_RECORDS:	mov	ax, ds
	mov	es, ax
	mov	di, si
	mov	cx, 0FFFFh
	xor	al, al
	repne scasb
	neg	cx
	sub	cx, 2
	mov	al, 0
	call	XREF_BEGIN_RECORD
	mov	al, cl
	stosb
	rep movsb
	call	XREF_END_RECORD
	mov	word ptr ds:[XREF_SOURCE_NUMBER], 1
	mov	si, offset XREF_SOURCE_RECORD
	mov	ax, cs
	push	cs
	call	FOR_EACH_SOURCE_FILE
	call	XREF_WRITE_ENTRIES
	mov	al, 1
	call	XREF_BEGIN_RECORD
	call	XREF_END_RECORD
	call	XREF_FLUSH_LAST
	ret
; XREF_SOURCE_RECORD: a source file's record in the cross-reference file (its number noted).
XREF_SOURCE_RECORD:	mov	ax, word ptr ds:[XREF_SOURCE_NUMBER]
	push	cs
	call	SET_SOURCE_INDEX
	mov	dx, es
	push	cs
	call	SOURCE_CONTEXT_NAME
	call	XREF_NAME_RECORD
	inc	word ptr ds:[XREF_SOURCE_NUMBER]
	retf
; XREF_WRITE_ENTRIES: every symbol's cross-reference entries written.
XREF_WRITE_ENTRIES:	mov	ax, word ptr ds:[SORTED_SYMBOLS]
@@1:	or	ax, ax
	je	@@2
	mov	es, ax
	push	es
	call	@@3
	pop	es
	mov	ax, word ptr es:[XENT_SORTED]
	jmp	@@1
@@2:	ret
@@3:	mov	word ptr ds:[SYMTAB_ENTRY], ax
	test	byte ptr es:[XENT_FLAGS], 4
	je	@@4
	ret
@@4:	push	word ptr es:[XENT_SYMBOL]
	mov	al, 3
	call	XREF_BEGIN_RECORD
	pop	ax
	push	ax
	push	es
	push	di
	call	far ptr FAR_SYMBOL_KIND
	pop	di
	pop	es
	test	al, 80h
	jne	@@8
	test	al, 20h
	jne	@@6
	and	al, 1Fh
	cmp	al, 9
	je	@@7
@@5:	xor	al, al
	jmp	short @@9
@@6:	test	al, 10h
	je	@@5
@@7:	mov	al, 40h
	jmp	short @@9
@@8:	mov	al, 80h
@@9:	mov	byte ptr ds:[LIST_LINE_UNLISTED], al
	stosb
	mov	bx, es
	mov	si, di
	pop	ax
	mov	es, ax
	call	far ptr FAR_SYMBOL_NAME_TEXT
	xchg	si, di
	push	ds
	push	es
	pop	ds
	mov	es, bx
	mov	al, cl
	stosb
	rep movsb
	pop	ds
@@10:	mov	cx, word ptr ds:[SYMTAB_ENTRY]
	jcxz	@@14
	push	ds
	mov	ds, cx
	xor	al, al
	test	byte ptr ss:[LIST_LINE_UNLISTED], 40h
	jne	@@11
	mov	al, byte ptr ds:[XENT_FLAGS]
	and	al, 1
@@11:	stosb
	mov	ax, word ptr ds:[XENT_LINE]
	mov	bx, word ptr ds:[XENT_LIST_LINE]
	mov	dx, word ptr ds:[XENT_SOURCE]
	pop	ds
	push	di
	push	cs
	call	SOURCE_FILE_LINE
	pop	di
	xchg	ax, cx
	mov	es, word ptr ds:[LIST_OUT_POS+2]
	cmp	ax, 7Fh
	ja	@@12
	stosb
	jmp	short @@13
@@12:	or	ah, 80h
	xchg	ah, al
	stosw
@@13:	mov	ax, cx
	inc	ax
	stosw
	mov	ax, bx
	inc	ax
	stosw
	push	es
	mov	es, word ptr ds:[SYMTAB_ENTRY]
	mov	cx, word ptr es:[XENT_NEXT]
	mov	word ptr ds:[SYMTAB_ENTRY], cx
	pop	es
	jcxz	@@14
	mov	ax, di
	sub	ax, word ptr ds:[XREF_RECORD_START]
	cmp	ax, 3FAh
	jb	@@10
	call	XREF_END_RECORD
	mov	es, word ptr ds:[SYMTAB_ENTRY]
	jmp	@@4
@@14:	call	XREF_END_RECORD
	ret
; XREF_END_RECORD, XREF_FLUSH, XREF_FLUSH_LAST, XREF_BEGIN_RECORD: the cross-reference file's
; records: one is closed with its length and started (type AL) in the buffer at LIST_OUT_POS+2; the
; buffer is written to the file when nearly full and at the end.
XREF_END_RECORD:	push	bx
	mov	bx, word ptr ds:[XREF_RECORD_START]
	mov	ax, di
	sub	ax, 3
	sub	ax, bx
	mov	word ptr es:[bx+XREC_LENGTH], ax
	pop	bx
	mov	ax, word ptr ds:[LIST_BUFFER_BYTES]
	sub	ax, 404h
	cmp	di, ax
	ja	XREF_FLUSH
	mov	word ptr ds:[XREF_RECORD_START], di
	ret
XREF_FLUSH:	push	bx
	push	si
	push	dx
	xor	dx, dx
	mov	cx, di
	sub	cx, dx
	mov	ax, es
	mov	bx, word ptr ds:[LIST_FILE_HANDLE]
	push	cs
	call	DOS_WRITE
	pop	dx
	pop	si
	pop	bx
	jae	@@1
	jmp	FATAL_XREF_FILE_WRITE
@@1:	mov	word ptr ds:[XREF_RECORD_START], 0
	ret
XREF_FLUSH_LAST:	mov	di, word ptr ds:[XREF_RECORD_START]
	mov	ax, di
	and	ax, ax
	je	@@1
	mov	es, word ptr ds:[LIST_OUT_POS+2]
	call	XREF_FLUSH
@@1:	ret
; XREF_NAME_RECORD: a cross-reference record of type 2 with the zero-ended name at DI.
XREF_NAME_RECORD:	mov	si, di
	mov	cx, 0FFFFh
	xor	al, al
	repne scasb
	neg	cx
	sub	cx, 2
	mov	al, 2
	push	ds
	push	es
	call	XREF_BEGIN_RECORD
	pop	ds
	mov	al, cl
	stosb
	rep movsb
	pop	ds
	jmp	XREF_END_RECORD
XREF_BEGIN_RECORD:	mov	es, word ptr ds:[LIST_OUT_POS+2]
	mov	di, word ptr ds:[XREF_RECORD_START]
	stosb
	add	di, 2
	ret
; SYMBOLS_INIT: clear the symbol tables' state before a source file is assembled (ASSEMBLE_INIT):
; the symbol and symbol data pools, the hash table, LEXER_FLAGS and the pointer type caches. It
; also keeps the significant name length (/mv) within 15..255 and sets SIGNIFICANT_NAME_END from
; it.
SYMBOLS_INIT:	xor	ax, ax
	mov	word ptr ds:[SYMBOL_POOL_LEFT], ax
	mov	word ptr ds:[SYMBOL_DATA_POOL_LEFT], ax
	mov	word ptr ds:[HASH_TABLE_SEG], ax
	mov	byte ptr ds:[LEXER_FLAGS], al
	mov	bx, ax
	mov	cx, 0Ah
@@1:	mov	word ptr [bx+NEAR_PTR_TYPE_CACHE], ax
	mov	word ptr [bx+FAR_PTR_TYPE_CACHE], ax
	mov	word ptr [bx+NEAR32_PTR_TYPE_CACHE], ax
	mov	word ptr [bx+FAR32_PTR_TYPE_CACHE], ax
	inc	bx
	inc	bx
	loop	@@1
	mov	ax, word ptr ds:[SIGNIFICANT_LENGTH]
	cmp	ax, 0Fh
	jae	@@2
	mov	ax, 0Fh
@@2:	cmp	ax, 100h
	jb	@@3
	mov	ax, 0FFh
@@3:	mov	word ptr ds:[SIGNIFICANT_LENGTH], ax
	add	ax, NAME_BUFFER
	mov	word ptr ds:[SIGNIFICANT_NAME_END], ax
	retf
C0F9B	ends
	end
