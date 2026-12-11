	.286
	locals
	include	DGROUP.INC
; The DGROUP names this module uses (link-time addresses from M7; see DGROUP.INC).
	extrn	BANNER_FIELD:abs, BANNER_FIELD_BUFFER:abs, BANNER_FIELD_WIDTH:abs, DEPTH_FIELD:abs, DEPTH_FIELD_GAP:abs, DEPTH_FIELD_WIDTH:abs
	extrn	ERROR_SUMMARY_WIDTH:abs, FAR32_PTR_TYPE_CACHE:abs, FAR_PTR_TYPE_CACHE:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs, FIRST_HANDLE_TABLE:abs
	extrn	FIXUP_MARK_SUFFIXES:abs, FREE_LIST:abs, HANDLE_FREE_LIST:abs, HASH_TABLE_SEG:abs, KW_DOT_TYPE:abs, LAST_HANDLE_TABLE:abs
	extrn	LAYOUT_ERROR_SUMMARY:abs, LAYOUT_PAGE_HEADINGS:abs, LAYOUT_SOURCE_LINE:abs, LAYOUT_SYMBOL_TABLE:abs, LAYOUT_SYMTAB_PLAIN:abs, LAYOUT_SYMTAB_XREF:abs
	extrn	LEXER_FLAGS:abs, LINE_SOURCE:abs, LINUM_FIELD:abs, LISTING_FLAGS:abs, LIST_AT_PAGE_TOP:abs, LIST_BANNER_PTR:abs
	extrn	LIST_BUFFER_BYTES:abs, LIST_BUFFER_PARAS:abs, LIST_CODE_FIELD:abs, LIST_ERROR_FIELD:abs, LIST_FILE_HANDLE:abs, LIST_LINE_CONTINUES:abs
	extrn	LIST_LINE_NUMBER:abs, LIST_LINE_START:abs, LIST_LINE_UNLISTED:abs, LIST_OFFSET_FIELD_WIDTH:abs, LIST_OUT_POS:abs, LIST_PAGE_LENGTH:abs
	extrn	LIST_PAGE_LINES:abs, LIST_PAGE_NUMBER:abs, LIST_PAGE_WIDTH:abs, LIST_SECTION_NUMBER:abs, LIST_SOURCE_FIELD_WIDTH:abs, LIST_SOURCE_NAME_PTR:abs
	extrn	LIST_TAB_SIZE:abs, LIST_TEXT_FIELD:abs, LIST_VALUE:abs, NAME_BUFFER:abs, NEAR32_PTR_TYPE_CACHE:abs, NEAR_PTR_TYPE_CACHE:abs
	extrn	OPTION_FLAGS:abs, PAGE_TEXT:abs, PCNT_FIELD:abs, PCNT_FIELD_GAP:abs, PCNT_FIELD_WIDTH:abs, SEGMENT_ALIGN_NAMES:abs
	extrn	SIGNIFICANT_LENGTH:abs, SIGNIFICANT_NAME_END:abs, SIMPLIFIED_SEG_DEPTH:abs, SORTED_SYMBOLS:abs, SORTED_SYMBOLS_TAIL:abs, SOURCE_FIELD:abs
	extrn	SOURCE_FIELD_BUFFER:abs, SOURCE_FIELD_WIDTH:abs, SOURCE_LINE_NUMBER:abs, SUBTITLE_FIELD:abs, SUBTITLE_FIELD_WIDTH:abs, SYMBOL_DATA_POOL_LEFT:abs
	extrn	SYMBOL_POOL_LEFT:abs, SYMTAB_ENTRY:abs, SYMTAB_GROUP:abs, SYMTAB_SECTIONS:abs, SYMTAB_SECTIONS_END:abs, SYMTAB_SECTION_PTR:abs
	extrn	SYMTAB_SEGMENT_ATTRS:abs, SYMTAB_SYMBOL:abs, SYMTAB_SYMBOL_INFO:abs, SYMTAB_SYMBOL_KIND:abs, SYMTAB_SYMBOL_SEGMENT:abs, SYMTAB_TYPE_NAMES:abs
	extrn	SYMTAB_VALUE_WRITERS:abs, TABLE_HEADING_PENDING:abs, TITLE_FIELD:abs, TITLE_FIELD_WIDTH:abs, TITLE_LENGTH:abs, TXT_COMMON:abs
	extrn	TXT_NEAR:abs, TXT_PAGE:abs, TXT_STRUCT:abs, USED_386:abs, XREF_FIELD:abs, XREF_FIELD_WIDTH:abs
	extrn	XREF_POOL_LEFT:abs, XREF_POOL_NEXT:abs, XREF_RECORD_START:abs, XREF_SOURCE_NUMBER:abs, XREF_TREE_PARENT:abs, XREF_TREE_ROOT:abs
	extrn	SYMTAB_FIELD_LINE_STUB:near
	extrn	SYMTAB_VALUE_LINE_STUB:near
	extrn	XREF_NOTE_NAME_STUB:near
CODE0	segment byte public 'CODE'
CODE0	ends
DATA	segment byte public 'DATA'
DATA	ends
BSS	segment byte public 'BSS'
BSS	ends
DGROUP	group	DATA,BSS
	public	ALLOC_EXACT
	public	FREE_BLOCK
	public	LARGEST_FREE_BLOCK
	public	ALLOC_BLOCK
	public	ALLOC_HANDLE
	public	FREE_HANDLE
	public	HANDLE_ADDRESS
	public	ADDRESS_HANDLE
	public	XREF_POOL_FORGET
	public	XREF_POOL_FREE
	public	LIST_INIT
	public	LIST_CLOSE
	public	LIST_TABLES
	public	WRITE_XREF_FILE
	public	SET_PAGE_WIDTH
	public	SET_PAGE_LENGTH
	public	SET_SUBTITLE
	public	LIST_NEXT_SECTION
	public	LIST_PAGE_BREAK
	public	LIST_TEXT
	public	LIST_LOCATION
	public	LIST_LOCATION_RETF
	public	LIST_ERROR_TEXT
	public	LIST_DEPTH
	public	UNLIST_LINE
	public	UNLIST_LINE_ALWAYS
	public	LIST_HEX_WITH_SUFFIX
	public	LIST_RESERVED_BYTES
	public	LIST_SEGMENT_PREFIX
	public	LIST_SIZE_PREFIX
	public	LIST_REP_PREFIX
	public	PUT_CHAR_3910
	public	LIST_CODE_TEXT
	public	LIST_NUMBER
	public	LIST_DUP_COUNT
	public	LIST_CLOSE_PAREN
	public	FAR_LIST_SOURCE_LINE
	public	FAR_XREF_NOTE_DEF
	public	FAR_XREF_NOTE_USE
	public	FAR_XREF_NOTE_KIND_2
	public	SET_DEPTH_WIDTH
	public	SET_LINUM_WIDTH
	public	SET_PCNT_WIDTH
	public	SET_BIN_WIDTH
	public	SET_TEXT_WIDTH
	public	SET_TAB_SIZE
	public	XREF_NOTE_NAME
	public	SYMTAB_VALUE_LINE
	public	SYMTAB_FIELD_LINE
	public	SYMBOLS_INIT
	public	HEADING_MACROS
	public	HEADING_RECORDS
	public	HEADING_SEGMENTS
	public	HEADING_STRUCTURES
	public	LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE
	public	SYMTAB_ALIAS
	public	SYMTAB_EXTERN
	public	SYMTAB_NEAR
	public	SYMTAB_NUMBER
	public	SYMTAB_NUMBER_2
	public	SYMTAB_RECORD_LINE
	public	SYMTAB_SEGMENT_LINE
	public	SYMTAB_STRUCTURE_LINE
	public	SYMTAB_TEXT
	extrn	FAR_SYMBOL_NAME:far
	extrn	FAR_SYMBOL_NAME_TEXT:far
	extrn	FAR_SYMBOL_KIND:far
	extrn	FAR_LABEL_LOCATION:far
	extrn	FAR_LABEL_DEFINED_HERE:far
	extrn	FAR_SYMBOL_CURRENT_VALUE:far
	extrn	FAR_LOAD_EQUATE_VALUE:far
	extrn	FAR_TEXT_MACRO_VALUE:far
	extrn	FAR_ALIAS_TARGET:far
	extrn	FAR_SEGMENT_FIELDS:far
	extrn	FAR_SEGMENT_LOCATION:far
	extrn	FAR_FOR_EACH_STRUC_MEMBER:far
	extrn	FAR_FOR_EACH_RECORD_FIELD:far
	extrn	FAR_FOR_EACH_SYMBOL:far
	extrn	FAR_WRITE_OPERAND_TEXT:far
	extrn	FAR_RESET_OPERANDS:far
	extrn	RECLAIM_MEMORY:far
	extrn	GET_TIME:near
	extrn	GET_DATE:near
	extrn	DOS_CREATE:near
	extrn	DOS_CLOSE:near
	extrn	DOS_WRITE:near
	extrn	SET_SOURCE_INDEX:near
	extrn	SOURCE_FILE_LINE:near
	extrn	SOURCE_CONTEXT_NAME:near
	extrn	FOR_EACH_SOURCE_FILE:near
	extrn	REPORT_ERRORS:near
	extrn	EXPAND_MESSAGE:far

C0F9B	segment byte public 'CODE'
	assume	cs:C0F9B
; ALLOC_EXACT: AX = the segment of a block of exactly AX paragraphs from the free list
; (FREE_LIST), split off the front of a larger one when needed. When none fits, it tries
; RECLAIM_MEMORY and then TRIM_HANDLE_TABLE and retries. If both fail it is fatal error 1 (out of
; memory) through FATAL_EXIT_SP; it never returns with carry. Other registers are kept.
ALLOC_EXACT:	push	bx	;@0FA44
	push	cx	;@0FA45
	push	dx	;@0FA46
	push	es	;@0FA47
	push	ds	;@0FA48
@@1:	mov	bx, FREE_LIST	;@0FA49
@@2:	mov	cx, word ptr [bx]	;@0FA4C
	jcxz	@@3	;@0FA4E
	mov	es, cx	;@0FA50
	cmp	word ptr es:[FBLK_PARAS], ax	;@0FA52
	je	@@5	;@0FA57
	jae	@@4	;@0FA59
	mov	ds, cx	;@0FA5B
	mov	bx, FBLK_NEXT	;@0FA5D
	jmp	@@2	;@0FA60
@@3:	pop	ds	;@0FA62
	push	ds	;@0FA63
	call	far ptr RECLAIM_MEMORY	;@0FA64
	jae	@@1	;@0FA69
	push	ax	;@0FA6B
	call	TRIM_HANDLE_TABLE	;@0FA6C
	pop	ax	;@0FA6F
	jae	@@1	;@0FA70
	mov	byte ptr ds:[FATAL_ERROR_CODE], 1	;@0FA72
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@0FA77
	retf	;@0FA7B
@@4:	add	cx, ax	;@0FA7C
	mov	word ptr [bx], cx	;@0FA7E
	mov	ds, cx	;@0FA80
	mov	bx, word ptr es:[FBLK_NEXT]	;@0FA82
	mov	word ptr ds:[FBLK_NEXT], bx	;@0FA87
	mov	bx, word ptr es:[FBLK_PARAS]	;@0FA8B
	sub	bx, ax	;@0FA90
	mov	word ptr ds:[FBLK_PARAS], bx	;@0FA92
	jmp	short @@6	;@0FA96
@@5:	mov	ax, word ptr es:[FBLK_NEXT]	;@0FA98
	mov	word ptr [bx], ax	;@0FA9C
@@6:	mov	ax, es	;@0FA9E
	pop	ds	;@0FAA0
	pop	es	;@0FAA1
	pop	dx	;@0FAA2
	pop	cx	;@0FAA3
	pop	bx	;@0FAA4
	retf	;@0FAA5
; FREE_BLOCK: give the DX paragraphs at segment AX back to the free list at 38E0h, joined with
; their neighbours.
FREE_BLOCK:	push	ax	;@0FAA6
	push	bx	;@0FAA7
	push	cx	;@0FAA8
	push	dx	;@0FAA9
	push	ds	;@0FAAA
	push	es	;@0FAAB
	add	dx, ax	;@0FAAC
	mov	bx, FREE_LIST	;@0FAAE
@@1:	mov	cx, word ptr [bx]	;@0FAB1
@@2:	mov	es, cx	;@0FAB3
	jcxz	@@5	;@0FAB5
	cmp	dx, cx	;@0FAB7
	jb	@@5	;@0FAB9
	je	@@4	;@0FABB
	add	cx, word ptr es:[FBLK_PARAS]	;@0FABD
	cmp	cx, ax	;@0FAC2
	je	@@3	;@0FAC4
	push	es	;@0FAC6
	pop	ds	;@0FAC7
	mov	bx, FBLK_NEXT	;@0FAC8
	jmp	@@1	;@0FACB
@@3:	mov	ax, es	;@0FACD
	mov	cx, word ptr es:[FBLK_NEXT]	;@0FACF
	mov	word ptr [bx], cx	;@0FAD4
	jmp	@@2	;@0FAD6
@@4:	add	dx, word ptr es:[FBLK_PARAS]	;@0FAD8
	mov	cx, word ptr es:[FBLK_NEXT]	;@0FADD
	mov	word ptr [bx], cx	;@0FAE2
	jmp	@@2	;@0FAE4
@@5:	mov	word ptr [bx], ax	;@0FAE6
	sub	dx, ax	;@0FAE8
	mov	ds, ax	;@0FAEA
	mov	word ptr ds:[FBLK_PARAS], dx	;@0FAEC
	mov	word ptr ds:[FBLK_NEXT], es	;@0FAF0
	pop	es	;@0FAF4
	pop	ds	;@0FAF5
	pop	dx	;@0FAF6
	pop	cx	;@0FAF7
	pop	bx	;@0FAF8
	pop	ax	;@0FAF9
	retf	;@0FAFA
; LARGEST_FREE_BLOCK: AX = the size of the largest free block.
LARGEST_FREE_BLOCK:	xor	ax, ax	;@0FAFB
	mov	cx, word ptr ds:[FREE_LIST]	;@0FAFD
@@1:	jcxz	@@3	;@0FB01
	mov	es, cx	;@0FB03
	cmp	ax, word ptr es:[FBLK_PARAS]	;@0FB05
	jae	@@2	;@0FB0A
	mov	ax, word ptr es:[FBLK_PARAS]	;@0FB0C
@@2:	mov	cx, word ptr es:[FBLK_NEXT]	;@0FB10
	jmp	@@1	;@0FB15
@@3:	retf	;@0FB17
; ALLOC_BLOCK: a block from the free list (FREE_LIST), first fit on AX paragraphs (the least
; wanted). From the first free block of at least AX paragraphs it takes CX paragraphs (the size
; wanted), or only AX when that block is smaller than CX. It returns AX = the segment and CX = the
; paragraphs given. When none fits, it tries RECLAIM_MEMORY and then TRIM_HANDLE_TABLE, then fatal
; error 1 (out of memory) through FATAL_EXIT_SP.
ALLOC_BLOCK:	push	bx	;@0FB18
	push	dx	;@0FB19
	push	si	;@0FB1A
	push	es	;@0FB1B
	push	ds	;@0FB1C
	mov	si, cx	;@0FB1D
@@1:	mov	bx, FREE_LIST	;@0FB1F
@@2:	mov	cx, word ptr [bx]	;@0FB22
	jcxz	@@3	;@0FB24
	mov	es, cx	;@0FB26
	cmp	word ptr es:[FBLK_PARAS], ax	;@0FB28
	je	@@6	;@0FB2D
	jae	@@4	;@0FB2F
	mov	ds, cx	;@0FB31
	mov	bx, FBLK_NEXT	;@0FB33
	jmp	@@2	;@0FB36
@@3:	pop	ds	;@0FB38
	push	ds	;@0FB39
	call	far ptr RECLAIM_MEMORY	;@0FB3A
	jae	@@1	;@0FB3F
	push	ax	;@0FB41
	push	si	;@0FB42
	call	TRIM_HANDLE_TABLE	;@0FB43
	pop	si	;@0FB46
	pop	ax	;@0FB47
	jae	@@1	;@0FB48
	mov	byte ptr ds:[FATAL_ERROR_CODE], 1	;@0FB4A
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@0FB4F
	retf	;@0FB53
@@4:	cmp	word ptr es:[FBLK_PARAS], si	;@0FB54
	je	@@7	;@0FB59
	jae	@@5	;@0FB5B
	mov	si, ax	;@0FB5D
@@5:	add	cx, si	;@0FB5F
	mov	word ptr [bx], cx	;@0FB61
	mov	ds, cx	;@0FB63
	mov	bx, word ptr es:[FBLK_NEXT]	;@0FB65
	mov	word ptr ds:[FBLK_NEXT], bx	;@0FB6A
	mov	bx, word ptr es:[FBLK_PARAS]	;@0FB6E
	sub	bx, si	;@0FB73
	mov	word ptr ds:[FBLK_PARAS], bx	;@0FB75
	jmp	short @@8	;@0FB79
@@6:	mov	si, ax	;@0FB7B
@@7:	mov	ax, word ptr es:[FBLK_NEXT]	;@0FB7D
	mov	word ptr [bx], ax	;@0FB81
@@8:	mov	ax, es	;@0FB83
	mov	cx, si	;@0FB85
	pop	ds	;@0FB87
	pop	es	;@0FB88
	pop	si	;@0FB89
	pop	dx	;@0FB8A
	pop	bx	;@0FB8B
	retf	;@0FB8C
; ALLOC_HANDLE, FREE_HANDLE: a small block of AX bytes (rounded up to doublewords) from the handle
; tables' free list (HANDLE_FREE_LIST), or else from the end of the last handle table (a new table
; is made by ALLOC_HANDLE_SPACE when it is full). Returns AX = its handle and ES:DI = its address.
; Fatal error 2 (out of string space) when the handle numbers run out. FREE_HANDLE gives one back.
ALLOC_HANDLE:	add	ax, 3	;@0FB8D
	shr	ax, 1	;@0FB90
	shr	ax, 1	;@0FB92
	push	bx	;@0FB94
	push	cx	;@0FB95
	push	dx	;@0FB96
	push	ds	;@0FB97
	mov	bx, HANDLE_FREE_LIST	;@0FB98
@@1:	mov	cx, word ptr [bx]	;@0FB9B
	jcxz	@@4	;@0FB9D
	mov	di, cx	;@0FB9F
	mov	es, word ptr ss:[FIRST_HANDLE_TABLE]	;@0FBA1
@@2:	sub	di, word ptr es:[HTAB_USED]	;@0FBA6
	jb	@@3	;@0FBAB
	mov	es, word ptr es:[HTAB_NEXT]	;@0FBAD
	jmp	@@2	;@0FBB2
@@3:	add	di, word ptr es:[HTAB_USED]	;@0FBB4
	shl	di, 1	;@0FBB9
	shl	di, 1	;@0FBBB
	cmp	word ptr es:[di+HFREE_SIZE], ax	;@0FBBD
	je	@@8	;@0FBC1
	jae	@@9	;@0FBC3
	push	es	;@0FBC5
	pop	ds	;@0FBC6
	mov	bx, di	;@0FBC7
	add	bx, HFREE_NEXT	;@0FBC9
	jmp	@@1	;@0FBCC
@@4:	pop	ds	;@0FBCE
	push	ds	;@0FBCF
@@5:	mov	cx, word ptr ds:[LAST_HANDLE_TABLE]	;@0FBD0
	jcxz	@@6	;@0FBD4
	mov	es, cx	;@0FBD6
	mov	cx, word ptr es:[HTAB_PARAS]	;@0FBD8
	shl	cx, 1	;@0FBDD
	shl	cx, 1	;@0FBDF
	sub	cx, word ptr es:[HTAB_USED]	;@0FBE1
	cmp	cx, ax	;@0FBE6
	jae	@@7	;@0FBE8
	push	ax	;@0FBEA
	call	TRIM_HANDLE_TABLE	;@0FBEB
	pop	ax	;@0FBEE
@@6:	push	ax	;@0FBEF
	call	ALLOC_HANDLE_SPACE	;@0FBF0
	pop	ax	;@0FBF3
	jmp	@@5	;@0FBF4
@@7:	add	ax, word ptr es:[HTAB_USED]	;@0FBF6
	mov	cx, ax	;@0FBFB
	xchg	word ptr es:[HTAB_USED], ax	;@0FBFD
	add	ax, word ptr es:[HTAB_BASE]	;@0FC02
	add	cx, word ptr es:[HTAB_BASE]	;@0FC07
	jae	@@10	;@0FC0C
	mov	byte ptr ds:[FATAL_ERROR_CODE], 2	;@0FC0E
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@0FC13
	stc	;@0FC17
	retf	;@0FC18
@@8:	mov	ax, word ptr es:[di]	;@0FC19
	mov	word ptr [bx], ax	;@0FC1C
	mov	ax, cx	;@0FC1E
	jmp	short @@13	;@0FC20
@@9:	sub	word ptr es:[di+HFREE_SIZE], ax	;@0FC22
	mov	ax, word ptr es:[di+HFREE_SIZE]	;@0FC26
	add	ax, cx	;@0FC2A
@@10:	mov	di, ax	;@0FC2C
	mov	es, word ptr ss:[FIRST_HANDLE_TABLE]	;@0FC2E
@@11:	sub	di, word ptr es:[HTAB_USED]	;@0FC33
	jb	@@12	;@0FC38
	mov	es, word ptr es:[HTAB_NEXT]	;@0FC3A
	jmp	@@11	;@0FC3F
@@12:	add	di, word ptr es:[HTAB_USED]	;@0FC41
	shl	di, 1	;@0FC46
	shl	di, 1	;@0FC48
@@13:	pop	ds	;@0FC4A
	pop	dx	;@0FC4B
	pop	cx	;@0FC4C
	pop	bx	;@0FC4D
	retf	;@0FC4E
; FREE_HANDLE: give back the small block AX of DX bytes (in doublewords) to the handle tables' free
; list
; (HANDLE_FREE_LIST), joined with free neighbours; far.
FREE_HANDLE:	add	dx, 3	;@0FC4F
	shr	dx, 1	;@0FC52
	shr	dx, 1	;@0FC54
	push	bx	;@0FC56
	push	cx	;@0FC57
	push	si	;@0FC58
	push	di	;@0FC59
	push	es	;@0FC5A
	push	ds	;@0FC5B
	add	dx, ax	;@0FC5C
	mov	bx, HANDLE_FREE_LIST	;@0FC5E
@@1:	mov	cx, word ptr [bx]	;@0FC61
@@2:	jcxz	@@7	;@0FC63
	mov	di, cx	;@0FC65
	mov	es, word ptr ss:[FIRST_HANDLE_TABLE]	;@0FC67
@@3:	sub	di, word ptr es:[HTAB_USED]	;@0FC6C
	jb	@@4	;@0FC71
	mov	es, word ptr es:[HTAB_NEXT]	;@0FC73
	jmp	@@3	;@0FC78
@@4:	add	di, word ptr es:[HTAB_USED]	;@0FC7A
	shl	di, 1	;@0FC7F
	shl	di, 1	;@0FC81
	cmp	dx, cx	;@0FC83
	jb	@@7	;@0FC85
	jne	@@5	;@0FC87
	add	dx, word ptr es:[di+HFREE_SIZE]	;@0FC89
	mov	cx, word ptr es:[di]	;@0FC8D
	mov	word ptr [bx], cx	;@0FC90
	jmp	@@2	;@0FC92
@@5:	mov	si, cx	;@0FC94
	add	si, word ptr es:[di+HFREE_SIZE]	;@0FC96
	cmp	si, ax	;@0FC9A
	jne	@@6	;@0FC9C
	mov	ax, cx	;@0FC9E
	mov	cx, word ptr es:[di]	;@0FCA0
	mov	word ptr [bx], cx	;@0FCA3
	jmp	@@2	;@0FCA5
@@6:	push	es	;@0FCA7
	pop	ds	;@0FCA8
	mov	bx, di	;@0FCA9
	add	bx, HFREE_NEXT	;@0FCAB
	jmp	@@1	;@0FCAE
@@7:	mov	word ptr [bx], ax	;@0FCB0
	sub	dx, ax	;@0FCB2
	mov	di, ax	;@0FCB4
	mov	es, word ptr ss:[FIRST_HANDLE_TABLE]	;@0FCB6
@@8:	sub	di, word ptr es:[HTAB_USED]	;@0FCBB
	jb	@@9	;@0FCC0
	mov	es, word ptr es:[HTAB_NEXT]	;@0FCC2
	jmp	@@8	;@0FCC7
@@9:	add	di, word ptr es:[HTAB_USED]	;@0FCC9
	shl	di, 1	;@0FCCE
	shl	di, 1	;@0FCD0
	mov	word ptr es:[di+HFREE_SIZE], dx	;@0FCD2
	mov	word ptr es:[di], cx	;@0FCD6
	pop	ds	;@0FCD9
	pop	es	;@0FCDA
	pop	di	;@0FCDB
	pop	si	;@0FCDC
	pop	cx	;@0FCDD
	pop	bx	;@0FCDE
	retf	;@0FCDF
; HANDLE_ADDRESS, ADDRESS_HANDLE: a small block's handle AX as an address ES:DI, through the
; chain of handle tables at [38E4h]; and back.
HANDLE_ADDRESS:	mov	di, ax	;@0FCE0
	mov	es, word ptr ds:[FIRST_HANDLE_TABLE]	;@0FCE2
@@1:	sub	di, word ptr es:[HTAB_USED]	;@0FCE6
	jb	@@2	;@0FCEB
	mov	es, word ptr es:[HTAB_NEXT]	;@0FCED
	jmp	@@1	;@0FCF2
@@2:	add	di, word ptr es:[HTAB_USED]	;@0FCF4
	shl	di, 1	;@0FCF9
	shl	di, 1	;@0FCFB
	retf	;@0FCFD
ADDRESS_HANDLE:	mov	ax, di	;@0FCFE
	shr	ax, 1	;@0FD00
	shr	ax, 1	;@0FD02
	add	ax, word ptr es:[HTAB_BASE]	;@0FD04
	retf	;@0FD09
; ALLOC_HANDLE_SPACE: room for a new handle table, reclaiming memory (RECLAIM_MEMORY) until it fits.
ALLOC_HANDLE_SPACE:	add	ax, 5	;@0FD0A
	shr	ax, 1	;@0FD0D
	shr	ax, 1	;@0FD0F
	mov	dx, ax	;@0FD11
@@1:	push	cs	;@0FD13
	call	LARGEST_FREE_BLOCK	;@0FD14
	cmp	ax, dx	;@0FD17
	jae	@@2	;@0FD19
	push	dx	;@0FD1B
	call	far ptr RECLAIM_MEMORY	;@0FD1C
	pop	dx	;@0FD21
	jae	@@1	;@0FD22
@@2:	cmp	ax, 1000h	;@0FD24
	jb	@@3	;@0FD27
	mov	ax, 1000h	;@0FD29
@@3:	mov	dx, ax	;@0FD2C
	push	cs	;@0FD2E
	call	ALLOC_EXACT	;@0FD2F
	mov	cx, word ptr ds:[LAST_HANDLE_TABLE]	;@0FD32
	jcxz	@@4	;@0FD36
	mov	es, cx	;@0FD38
	mov	word ptr es:[HTAB_NEXT], ax	;@0FD3A
	mov	cx, word ptr es:[HTAB_BASE]	;@0FD3E
	add	cx, word ptr es:[HTAB_USED]	;@0FD43
	jmp	short @@5	;@0FD48
@@4:	mov	word ptr ds:[FIRST_HANDLE_TABLE], ax	;@0FD4A
	xor	cx, cx	;@0FD4D
@@5:	mov	word ptr ds:[LAST_HANDLE_TABLE], ax	;@0FD4F
	mov	es, ax	;@0FD52
	mov	word ptr es:[HTAB_NEXT], 0	;@0FD54
	mov	word ptr es:[HTAB_BASE], cx	;@0FD5B
	mov	word ptr es:[HTAB_PARAS], dx	;@0FD60
	mov	word ptr es:[HTAB_USED], 2	;@0FD65
	ret	;@0FD6C
; TRIM_HANDLE_TABLE: give back the unused end of the last handle table (LAST_HANDLE_TABLE) to the
; free list. Carry clear when something was freed. Carry set when there is no table or it has no
; unused paragraphs.
TRIM_HANDLE_TABLE:	mov	cx, word ptr ds:[LAST_HANDLE_TABLE]	;@0FD6D
	jcxz	@@1	;@0FD71
	mov	es, cx	;@0FD73
	mov	ax, word ptr es:[HTAB_USED]	;@0FD75
	add	ax, 3	;@0FD79
	shr	ax, 1	;@0FD7C
	shr	ax, 1	;@0FD7E
	cmp	ax, word ptr es:[HTAB_PARAS]	;@0FD80
	je	@@1	;@0FD85
	mov	dx, word ptr es:[HTAB_PARAS]	;@0FD87
	mov	word ptr es:[HTAB_PARAS], ax	;@0FD8C
	sub	dx, ax	;@0FD90
	mov	bx, es	;@0FD92
	add	ax, bx	;@0FD94
	push	cs	;@0FD96
	call	FREE_BLOCK	;@0FD97
	clc	;@0FD9A
	ret	;@0FD9B
@@1:	stc	;@0FD9C
	ret	;@0FD9D
; XREF_POOL_FORGET, XREF_POOL_FREE: the cross-reference entry pool forgotten (before a pass), or its
; unused part freed.
XREF_POOL_FORGET:	mov	word ptr ds:[XREF_POOL_LEFT], 0	;@0FD9E
	retf	;@0FDA4
XREF_POOL_FREE:	mov	dx, word ptr ds:[XREF_POOL_LEFT]	;@0FDA5
	and	dx, dx	;@0FDA9
	je	@@1	;@0FDAB
	mov	word ptr ds:[XREF_POOL_LEFT], 0	;@0FDAD
	mov	ax, word ptr ds:[XREF_POOL_NEXT]	;@0FDB3
	push	cs	;@0FDB6
	call	FREE_BLOCK	;@0FDB7
	clc	;@0FDBA
	retf	;@0FDBB
@@1:	stc	;@0FDBC
	retf	;@0FDBD
; LIST_INIT: start the listing: its state cleared, the page 62 lines by 132 columns, tabs of 8. It
; allocates the output buffer (LIST_BUFFER), creates the listing file DX (fatal 7 when it cannot),
; and sets the offset and source column widths (wider offsets after P386). It sets up the page
; heading and source line fields, putting the banner BX with the date and time on the first
; heading line and the source file name DI on the second.
LIST_INIT:	mov	word ptr ds:[LIST_SOURCE_NAME_PTR], di	;@0FDBE
	mov	word ptr ds:[LIST_BANNER_PTR], bx	;@0FDC2
	xor	ax, ax	;@0FDC6
	mov	cx, 3Bh	;@0FDC8
	push	ds	;@0FDCB
	pop	es	;@0FDCC
	mov	di, LIST_OUT_POS	;@0FDCD
	rep stosb	;@0FDD0
	mov	word ptr ds:[LIST_PAGE_LENGTH], 3Eh	;@0FDD2
	mov	word ptr ds:[LIST_PAGE_WIDTH], 84h	;@0FDD8
	mov	byte ptr ds:[LIST_AT_PAGE_TOP], 1	;@0FDDE
	mov	word ptr ds:[LIST_TAB_SIZE], 8	;@0FDE3
	call	LIST_BUFFER	;@0FDE9
	push	cs	;@0FDEC
	call	DOS_CREATE	;@0FDED
	jae	@@1	;@0FDF0
	jmp	FATAL_LIST_WRITE	;@0FDF2
@@1:	mov	word ptr ds:[LIST_FILE_HANDLE], bx	;@0FDF5
	mov	word ptr ds:[LIST_OUT_POS], 0	;@0FDF9
	mov	byte ptr ds:[LIST_OFFSET_FIELD_WIDTH], 4	;@0FDFF
	mov	byte ptr ds:[LIST_SOURCE_FIELD_WIDTH], 60h	;@0FE04
	cmp	byte ptr ds:[USED_386], 0	;@0FE09
	je	@@2	;@0FE0E
	add	byte ptr ds:[LIST_OFFSET_FIELD_WIDTH], 4	;@0FE10
	sub	byte ptr ds:[LIST_SOURCE_FIELD_WIDTH], 4	;@0FE15
@@2:	mov	si, LAYOUT_PAGE_HEADINGS	;@0FE1A
	call	SET_BUFFER_WIDTHS	;@0FE1D
	mov	si, LAYOUT_SOURCE_LINE	;@0FE20
	call	SET_BUFFER_WIDTHS	;@0FE23
	mov	es, word ptr ds:[BANNER_FIELD_BUFFER]	;@0FE26
	mov	di, 6	;@0FE2A
	mov	si, word ptr ds:[LIST_BANNER_PTR]	;@0FE2D
	call	COPY_STRING	;@0FE31
	mov	al, 20h	;@0FE34
	mov	cx, 8	;@0FE36
	rep stosb	;@0FE39
	call	LIST_GET_DATE	;@0FE3B
	mov	al, 20h	;@0FE3E
	stosb	;@0FE40
	call	PUT_TIME	;@0FE41
	sub	di, 6	;@0FE44
	mov	word ptr es:[TBUF_LENGTH], di	;@0FE47
	mov	es, word ptr ds:[SOURCE_FIELD_BUFFER]	;@0FE4C
	mov	di, 6	;@0FE50
	mov	si, word ptr ds:[LIST_SOURCE_NAME_PTR]	;@0FE53
	call	COPY_STRING	;@0FE57
	sub	di, 6	;@0FE5A
	mov	word ptr es:[TBUF_LENGTH], di	;@0FE5D
	retf	;@0FE62
; LIST_BUFFER: the listing's output buffer: as much memory as there is, between 40h and 800h
; paragraphs.
LIST_BUFFER:	push	cs	;@0FE63
	call	LARGEST_FREE_BLOCK	;@0FE64
	cmp	ax, 800h	;@0FE67
	jae	@@1	;@0FE6A
	cmp	ax, 40h	;@0FE6C
	jae	@@2	;@0FE6F
	mov	ax, 40h	;@0FE71
	jmp	short @@2	;@0FE74
@@1:	mov	ax, 800h	;@0FE76
@@2:	mov	cx, ax	;@0FE79
	push	cs	;@0FE7B
	call	ALLOC_EXACT	;@0FE7C
	mov	word ptr ds:[LIST_OUT_POS+2], ax	;@0FE7F
	mov	es, ax	;@0FE82
	xor	ax, ax	;@0FE84
	xor	di, di	;@0FE86
	mov	word ptr ds:[LIST_BUFFER_PARAS], cx	;@0FE88
	shl	cx, 1	;@0FE8C
	shl	cx, 1	;@0FE8E
	shl	cx, 1	;@0FE90
	push	cx	;@0FE92
	shl	cx, 1	;@0FE93
	mov	word ptr ds:[LIST_BUFFER_BYTES], cx	;@0FE95
	pop	cx	;@0FE99
	rep stosw	;@0FE9A
	ret	;@0FE9C
; SET_BUFFER_WIDTHS, FREE_TEXT_BUFFERS: the listing's fields from the layout table at SI (ended by
; 0FFFFh). SET_BUFFER_WIDTHS sets each field's gap, width and buffer size and gives it a new first
; text buffer block. FREE_TEXT_BUFFERS frees every block of each field's chain (FREE_BLOCK).
; (formerly CLEAR_BUFFERS).
SET_BUFFER_WIDTHS:	mov	bx, word ptr [si]	;@0FE9D
	cmp	bx, -1	;@0FE9F
	je	@@1	;@0FEA2
	xor	ah, ah	;@0FEA4
	mov	al, byte ptr [si+LAY_WIDTH]	;@0FEA6
	mov	word ptr [bx+LFLD_WIDTH], ax	;@0FEA9
	mov	al, byte ptr [si+LAY_GAP]	;@0FEAC
	mov	word ptr [bx+LFLD_GAP], ax	;@0FEAF
	mov	ax, word ptr [si+LAY_SIZE]	;@0FEB2
	mov	word ptr [bx+LFLD_SIZE], ax	;@0FEB5
	push	si	;@0FEB8
	call	NEW_TEXT_BUFFER	;@0FEB9
	pop	si	;@0FEBC
	mov	word ptr [bx], ax	;@0FEBD
	mov	word ptr [bx+LFLD_CURRENT], ax	;@0FEBF
	add	si, 6	;@0FEC2
	jmp	SET_BUFFER_WIDTHS	;@0FEC5
@@1:	ret	;@0FEC7
FREE_TEXT_BUFFERS:	mov	bx, word ptr [si]	;@0FEC8
	cmp	bx, -1	;@0FECA
	je	@@3	;@0FECD
	mov	cx, word ptr [bx]	;@0FECF
@@1:	jcxz	@@2	;@0FED1
	mov	ax, cx	;@0FED3
	mov	es, ax	;@0FED5
	push	word ptr es:[TBUF_NEXT]	;@0FED7
	mov	dx, word ptr [bx+LFLD_SIZE]	;@0FEDC
	add	dx, 15h	;@0FEDF
	mov	cl, 4	;@0FEE2
	shr	dx, cl	;@0FEE4
	push	cs	;@0FEE6
	call	FREE_BLOCK	;@0FEE7
	pop	cx	;@0FEEA
	jmp	@@1	;@0FEEB
@@2:	add	si, 6	;@0FEED
	jmp	FREE_TEXT_BUFFERS	;@0FEF0
@@3:	ret	;@0FEF2
; NEW_TEXT_BUFFER: a listing text buffer block for the buffer BX's width.
NEW_TEXT_BUFFER:	mov	ax, word ptr [bx+LFLD_SIZE]	;@0FEF3
	add	ax, 15h	;@0FEF6
	mov	cl, 4	;@0FEF9
	shr	ax, cl	;@0FEFB
	mov	cx, ax	;@0FEFD
	push	cs	;@0FEFF
	call	ALLOC_BLOCK	;@0FF00
	mov	es, ax	;@0FF03
	xor	cx, cx	;@0FF05
	mov	word ptr es:[TBUF_NEXT], cx	;@0FF07
	mov	word ptr es:[TBUF_LENGTH], cx	;@0FF0C
	mov	cx, 6	;@0FF11
	mov	word ptr es:[TBUF_START], cx	;@0FF14
	ret	;@0FF19
; LIST_CLOSE: free the listing's buffer and close its file.
LIST_CLOSE:	mov	ax, word ptr ds:[LIST_OUT_POS+2]	;@0FF1A
	and	ax, ax	;@0FF1D
	je	@@1	;@0FF1F
	mov	dx, word ptr ds:[LIST_BUFFER_PARAS]	;@0FF21
	push	cs	;@0FF25
	call	FREE_BLOCK	;@0FF26
	mov	word ptr ds:[LIST_OUT_POS+2], 0	;@0FF29
@@1:	mov	bx, word ptr ds:[LIST_FILE_HANDLE]	;@0FF2F
	and	bx, bx	;@0FF33
	jne	@@2	;@0FF35
	retf	;@0FF37
@@2:	push	cs	;@0FF38
	call	DOS_CLOSE	;@0FF39
	mov	word ptr ds:[LIST_FILE_HANDLE], 0	;@0FF3C
	retf	;@0FF42
; LIST_TABLES: the tables at the end of the listing. With %SYMS (LISTING_FLAGS 80h) it writes the
; symbol table (LIST_SYMBOLS) under the page heading "Symbol Table", with %TRUNC off and, without
; cross-referencing, %CREFREF/%CREFUREF off. Then it writes the error summary
; (LIST_RECORDED_ERRORS) under "Error Summary". Then it frees the fields' buffers and closes the
; listing (LIST_CLOSE; fatal 7 on failure).
LIST_TABLES:	call	LIST_TOP_OF_PAGE	;@0FF43
	mov	si, LAYOUT_SOURCE_LINE	;@0FF46
	call	FREE_TEXT_BUFFERS	;@0FF49
	mov	bx, SUBTITLE_FIELD	;@0FF4C
	call	BUFFER_CLEAR	;@0FF4F
	test	word ptr ds:[LISTING_FLAGS], 80h	;@0FF52
	je	@@2	;@0FF58
	mov	si, LAYOUT_SYMBOL_TABLE	;@0FF5A
	call	SET_BUFFER_WIDTHS	;@0FF5D
	call	LIST_TABLE_FIELDS	;@0FF60
	mov	si, TXT_COMMON+0ABh	;@0FF63
	call	@@4	;@0FF66
	test	word ptr ds:[LISTING_FLAGS], 400h	;@0FF69
	jne	@@1	;@0FF6F
	and	word ptr ds:[LISTING_FLAGS], 0FCFFh	;@0FF71
@@1:	and	word ptr ds:[LISTING_FLAGS], -41h	;@0FF77
	call	LIST_SYMBOLS	;@0FF7C
	call	LIST_TOP_OF_PAGE	;@0FF7F
	mov	si, LAYOUT_SYMBOL_TABLE	;@0FF82
	call	FREE_TEXT_BUFFERS	;@0FF85
@@2:	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]	;@0FF88
	mov	byte ptr ds:[ERROR_SUMMARY_WIDTH], al	;@0FF8B
	mov	si, LAYOUT_ERROR_SUMMARY	;@0FF8E
	call	SET_BUFFER_WIDTHS	;@0FF91
	mov	si, TXT_COMMON+0B8h	;@0FF94
	call	@@4	;@0FF97
	call	LIST_RECORDED_ERRORS	;@0FF9A
	cmp	byte ptr ds:[TABLE_HEADING_PENDING], 0	;@0FF9D
	je	@@3	;@0FFA2
	call	LIST_TOP_OF_PAGE	;@0FFA4
@@3:	mov	si, LAYOUT_ERROR_SUMMARY	;@0FFA7
	call	FREE_TEXT_BUFFERS	;@0FFAA
	mov	si, LAYOUT_PAGE_HEADINGS	;@0FFAD
	call	FREE_TEXT_BUFFERS	;@0FFB0
	push	cs	;@0FFB3
	call	LIST_CLOSE	;@0FFB4
	jb	FATAL_LIST_WRITE	;@0FFB7
	retf	;@0FFB9
@@4:	mov	bx, SOURCE_FIELD	;@0FFBA
	call	BUFFER_POINTER	;@0FFBD
	call	COPY_STRING	;@0FFC0
	jmp	BUFFER_SET_LENGTH	;@0FFC3
; FATAL_LIST_WRITE, FATAL_XREF_FILE_WRITE: fatal error 7 (error writing listing file: the listing
; could not be created, written or closed) and fatal error 0Dh (error writing cross reference
; file: the .XRF file could not be created, written or closed), through FATAL_EXIT_SP. (formerly
; FATAL_LIST_CREATE).
FATAL_LIST_WRITE:	mov	byte ptr ds:[FATAL_ERROR_CODE], 7	;@0FFC6
	stc	;@0FFCB
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@0FFCC
	retf	;@0FFD0
; WRITE_XREF_FILE: create the cross-reference file DX, write all of it (XREF_WRITE_RECORDS, with the
; module name SI) through the listing's output buffer, and close it. Fatal 0Dh when it cannot be
; created, written or closed. (formerly OPEN_LISTING).
WRITE_XREF_FILE:	push	si	;@0FFD1
	push	dx	;@0FFD2
	call	LIST_BUFFER	;@0FFD3
	pop	dx	;@0FFD6
	push	cs	;@0FFD7
	call	DOS_CREATE	;@0FFD8
	pop	si	;@0FFDB
	jb	FATAL_XREF_FILE_WRITE	;@0FFDC
	mov	word ptr ds:[LIST_FILE_HANDLE], bx	;@0FFDE
	xor	ax, ax	;@0FFE2
	mov	word ptr ds:[LIST_OUT_POS], ax	;@0FFE4
	mov	word ptr ds:[XREF_RECORD_START], ax	;@0FFE7
	call	XREF_WRITE_RECORDS	;@0FFEA
	push	cs	;@0FFED
	call	LIST_CLOSE	;@0FFEE
	jb	FATAL_XREF_FILE_WRITE	;@0FFF1
	retf	;@0FFF3
FATAL_XREF_FILE_WRITE:	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Dh	;@0FFF4
	stc	;@0FFF9
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@0FFFA
	retf	;@0FFFE
; SET_PAGE_WIDTH: %PAGESIZE's columns: [LIST_PAGE_WIDTH] = CL, and the listing's fields laid out
; again
; (LIST_LAYOUT); far.
SET_PAGE_WIDTH:	mov	byte ptr ds:[LIST_PAGE_WIDTH], cl	;@0FFFF
	call	LIST_LAYOUT	;@10003
	retf	;@10006
; SET_PAGE_LENGTH, SET_PAGE_WIDTH: %PAGESIZE's rows ([397Ah]) and columns ([397Ch]).
SET_PAGE_LENGTH:	mov	byte ptr ds:[LIST_PAGE_LENGTH], cl	;@10007
	retf	;@1000B
; SET_TITLE: TITLE: the CX characters at ES:DI become the listing's title (text buffer 3938h).
SET_TITLE:	mov	bx, TITLE_FIELD	;@1000C
; SET_LIST_TEXT: the CX characters at ES:DI (256 at most) copied into the listing text buffer BX;
; far.
SET_LIST_TEXT:	cmp	cx, 100h	;@1000F
	jb	@@1	;@10013
	mov	cx, 100h	;@10015
@@1:	mov	si, di	;@10018
	push	es	;@1001A
	call	BUFFER_POINTER	;@1001B
	pop	ds	;@1001E
	rep movsb	;@1001F
	push	ss	;@10021
	pop	ds	;@10022
	call	BUFFER_SET_LENGTH	;@10023
	retf	;@10026
; SET_SUBTITLE, SET_TITLE, SET_LIST_TEXT: the listing's subtitle (3942h) or title (3938h): the
; CX characters at ES:DI (256 at most) into that text buffer.
SET_SUBTITLE:	mov	bx, SUBTITLE_FIELD	;@10027
	jmp	SET_LIST_TEXT	;@1002A
; LIST_NEXT_SECTION: PAGE +: the next section (LIST_SECTION_NUMBER), from page 0. It falls into
; LIST_PAGE_BREAK, so it also starts a new page.
LIST_NEXT_SECTION:	inc	word ptr ds:[LIST_SECTION_NUMBER]	;@1002C
	mov	word ptr ds:[LIST_PAGE_NUMBER], 0	;@10030
; LIST_PAGE_BREAK, LIST_FORM_FEED, LIST_TOP_OF_PAGE: a form feed into the listing's output buffer,
; which marks the listing as at the top of a page (LIST_AT_PAGE_TOP) so that the next line gets
; the page heading. LIST_PAGE_BREAK (far) and LIST_TOP_OF_PAGE skip it when the listing is at the
; top of a page already, and LIST_FORM_FEED always writes it. LIST_TOP_OF_PAGE then writes the
; output buffer to the file (LIST_FLUSH).
LIST_PAGE_BREAK:	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 1	;@10036
	je	@@1	;@1003B
	call	LIST_FORM_FEED	;@1003D
@@1:	retf	;@10040
LIST_FORM_FEED:	mov	cx, 2	;@10041
	call	LIST_ROOM_FLUSH	;@10044
	mov	al, 0Ch	;@10047
	stosb	;@10049
	call	LIST_SET_OUT_POS	;@1004A
	mov	byte ptr ds:[LIST_AT_PAGE_TOP], 1	;@1004D
	ret	;@10052
LIST_TOP_OF_PAGE:	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 0	;@10053
	jne	@@1	;@10058
	call	LIST_FORM_FEED	;@1005A
@@1:	jmp	LIST_FLUSH	;@1005D
; LIST_TEXT: the source text BX into the text field.
LIST_TEXT:	mov	si, bx	;@10060
	mov	bx, LIST_TEXT_FIELD	;@10062
	mov	cx, word ptr [bx+LFLD_SIZE]	;@10065
	call	BUFFER_POINTER	;@10068
	call	EXPAND_TABS	;@1006B
	call	BUFFER_SET_LENGTH	;@1006E
; TEXT_BUFFER_NEXT_BLOCK: after text was put in the field BX's current block ES, make the block
; after it current ([BX+2]), allocating and linking a new block when there is none. The next text
; then goes on a line of its own. Far return, for LIST_TEXT and LIST_ERROR_TEXT. (formerly
; ENSURE_TEXT_BUFFER).
TEXT_BUFFER_NEXT_BLOCK:	mov	ax, word ptr es:[TBUF_NEXT]	;@10071
	and	ax, ax	;@10075
	jne	@@1	;@10077
	push	es	;@10079
	call	NEW_TEXT_BUFFER	;@1007A
	pop	es	;@1007D
	mov	word ptr es:[TBUF_NEXT], ax	;@1007E
@@1:	mov	word ptr [bx+LFLD_CURRENT], ax	;@10082
	retf	;@10085
; LIST_LOCATION: the location DX:AX as CX bytes of hex (2 or 4) into the location counter's field,
; unless that field already has text.
LIST_LOCATION:	mov	word ptr ds:[LIST_VALUE], ax	;@10086
	mov	word ptr ds:[LIST_VALUE+2], dx	;@10089
	mov	bx, PCNT_FIELD	;@1008D
	call	BUFFER_POINTER	;@10090
	cmp	word ptr es:[TBUF_LENGTH], 0	;@10093
	jne	@@1	;@10099
	mov	si, LIST_VALUE	;@1009B
	call	PUT_HEX	;@1009E
	call	BUFFER_SET_LENGTH	;@100A1
@@1:	retf	;@100A4
; LIST_LOCATION_RETF: return (far): a jump island placed after LIST_LOCATION.
LIST_LOCATION_RETF:	retf	;@100A5
; LIST_ERROR_TEXT: an error message expanded into the listing's error buffer (3956h).
LIST_ERROR_TEXT:	mov	bx, LIST_ERROR_FIELD	;@100A6
	call	BUFFER_POINTER	;@100A9
	push	es	;@100AC
	call	far ptr EXPAND_MESSAGE	;@100AD
	pop	es	;@100B2
	call	BUFFER_SET_LENGTH	;@100B3
	jmp	TEXT_BUFFER_NEXT_BLOCK	;@100B6
; LIST_DEPTH: the nesting depth AX into its field (a blank for 0).
LIST_DEPTH:	mov	bx, DEPTH_FIELD	;@100B8
	call	BUFFER_POINTER	;@100BB
	or	ax, ax	;@100BE
	je	@@2	;@100C0
	mov	cx, ax	;@100C2
	call	PUT_DECIMAL	;@100C4
@@1:	call	BUFFER_SET_LENGTH	;@100C7
	retf	;@100CA
@@2:	mov	al, 20h	;@100CB
	stosb	;@100CD
	jmp	@@1	;@100CE
; UNLIST_LINE, UNLIST_LINE_ALWAYS: keep the current line out of the listing ([3998h]), unless
; /la asked for everything.
UNLIST_LINE:	test	word ptr ds:[OPTION_FLAGS], 8000h	;@100D0
	jne	UNLIST_LINE_ALWAYS_RETF	;@100D6
UNLIST_LINE_ALWAYS:	mov	byte ptr ds:[LIST_LINE_UNLISTED], 1	;@100D8
; UNLIST_LINE_ALWAYS_RETF: return (far): a jump island placed after UNLIST_LINE_ALWAYS.
UNLIST_LINE_ALWAYS_RETF:	retf	;@100DD
; LIST_HEX_WITH_SUFFIX: the CX bytes at SI as hex in the code field, then the DL-th fixup mark
; (FIXUP_MARK_SUFFIXES: "r", "s", "e", ...) and a blank.
LIST_HEX_WITH_SUFFIX:	mov	bx, LIST_CODE_FIELD	;@100DE
	call	BUFFER_POINTER	;@100E1
	call	PUT_HEX	;@100E4
	call	@@1	;@100E7
	call	BUFFER_ADVANCE	;@100EA
	retf	;@100ED
@@1:	mov	si, FIXUP_MARK_SUFFIXES	;@100EE
@@2:	cmp	dl, 0	;@100F1
	je	@@3	;@100F4
	mov	al, byte ptr [si]	;@100F6
	mov	ah, 0	;@100F8
	inc	ax	;@100FA
	add	si, ax	;@100FB
	dec	dl	;@100FD
	jmp	@@2	;@100FF
@@3:	lodsb	;@10101
	mov	cl, al	;@10102
	mov	ch, 0	;@10104
	rep movsb	;@10106
	mov	al, 20h	;@10108
	stosb	;@1010A
	ret	;@1010B
; LIST_RESERVED_BYTES: CX "??" pairs and a blank in the code field: bytes reserved with no value
; ("?"), for RESERVE_BYTES.
LIST_RESERVED_BYTES:	mov	bx, LIST_CODE_FIELD	;@1010C
	call	BUFFER_POINTER	;@1010F
	mov	ax, 3F3Fh	;@10112
	rep stosw	;@10115
	mov	al, 20h	;@10117
	stosb	;@10119
	call	BUFFER_ADVANCE	;@1011A
	retf	;@1011D
; LIST_SEGMENT_PREFIX, LIST_SIZE_PREFIX, LIST_REP_PREFIX: the prefix byte AL as two hex digits in
; the code field, followed by ": " for a segment override (EMIT_BYTE_2), "| " for an operand- or
; address-size prefix 66h/67h (EMIT_BYTE_4), or "> " for LOCK, REP or REPNE (EMIT_BYTE_3).
; (formerly LIST_SEGMENT_PART, LIST_SIZE_PREFIX, LIST_REP_PREFIX).
LIST_SEGMENT_PREFIX:	mov	word ptr ds:[LIST_VALUE], ax	;@1011E
	mov	bx, LIST_CODE_FIELD	;@10121
	call	BUFFER_POINTER	;@10124
	mov	si, LIST_VALUE	;@10127
	mov	cx, 1	;@1012A
	call	PUT_HEX	;@1012D
	mov	ax, 203Ah	;@10130
	stosw	;@10133
	call	BUFFER_ADVANCE	;@10134
	retf	;@10137
LIST_SIZE_PREFIX:	mov	word ptr ds:[LIST_VALUE], ax	;@10138
	mov	bx, LIST_CODE_FIELD	;@1013B
	call	BUFFER_POINTER	;@1013E
	mov	si, LIST_VALUE	;@10141
	mov	cx, 1	;@10144
	call	PUT_HEX	;@10147
	mov	ax, 207Ch	;@1014A
	stosw	;@1014D
	call	BUFFER_ADVANCE	;@1014E
	retf	;@10151
LIST_REP_PREFIX:	mov	word ptr ds:[LIST_VALUE], ax	;@10152
	mov	bx, LIST_CODE_FIELD	;@10155
	call	BUFFER_POINTER	;@10158
	mov	si, LIST_VALUE	;@1015B
	mov	cx, 1	;@1015E
	call	PUT_HEX	;@10161
	mov	ax, 203Eh	;@10164
	stosw	;@10167
	call	BUFFER_ADVANCE	;@10168
	retf	;@1016B
; PUT_CHAR_3910: AL to the text buffer at 3910h.
PUT_CHAR_3910:	mov	bx, LIST_CODE_FIELD	;@1016C
	call	BUFFER_POINTER	;@1016F
	stosb	;@10172
	call	BUFFER_ADVANCE	;@10173
	retf	;@10176
; LIST_CODE_TEXT: the CX characters at ES:DI into the code field.
LIST_CODE_TEXT:	push	ds	;@10177
	mov	si, di	;@10178
	push	es	;@1017A
	push	cx	;@1017B
	mov	bx, LIST_CODE_FIELD	;@1017C
	call	BUFFER_POINTER	;@1017F
	pop	cx	;@10182
	pop	ds	;@10183
	rep movsb	;@10184
	pop	ds	;@10186
	call	BUFFER_ADVANCE	;@10187
	retf	;@1018A
; LIST_NUMBER: the number DX:AX (negative when CL is FFh) into the code field.
LIST_NUMBER:	mov	bx, LIST_CODE_FIELD	;@1018B
	call	BUFFER_POINTER	;@1018E
	cmp	cl, 0FFh	;@10191
	jne	@@1	;@10194
	not	ax	;@10196
	not	dx	;@10198
	add	ax, 1	;@1019A
	adc	dx, 0	;@1019D
	push	ax	;@101A0
	mov	al, 2Dh	;@101A1
	stosb	;@101A3
	pop	ax	;@101A4
@@1:	mov	word ptr ds:[LIST_VALUE], ax	;@101A5
	mov	cx, 2	;@101A8
	or	dx, dx	;@101AB
	je	@@2	;@101AD
	mov	word ptr ds:[LIST_VALUE+2], dx	;@101AF
	add	cx, cx	;@101B3
@@2:	mov	si, LIST_VALUE	;@101B5
	call	PUT_HEX	;@101B8
	call	BUFFER_ADVANCE	;@101BB
	retf	;@101BE
; LIST_DUP_COUNT: a DUP's repeat count DX:AX in hex (leading zero bytes left out) and "*(" in the
; listing's code field, for NOTE_DUP_START. LIST_CLOSE_PAREN writes the ")" at the DUP's end.
; (formerly LIST_DEPENDENCY_TIME).
LIST_DUP_COUNT:	mov	word ptr ds:[LIST_VALUE], ax	;@101BF
	mov	word ptr ds:[LIST_VALUE+2], dx	;@101C2
	mov	bx, LIST_CODE_FIELD	;@101C6
	call	BUFFER_POINTER	;@101C9
	mov	si, LIST_VALUE	;@101CC
	mov	cx, 4	;@101CF
	call	PUT_HEX_NZ	;@101D2
	mov	ax, 282Ah	;@101D5
	stosw	;@101D8
	call	BUFFER_ADVANCE	;@101D9
	retf	;@101DC
; LIST_CLOSE_PAREN: end the code field's group with ")".
LIST_CLOSE_PAREN:	mov	bx, LIST_CODE_FIELD	;@101DD
	call	BUFFER_POINTER	;@101E0
	dec	di	;@101E3
	mov	ax, 2029h	;@101E4
	stosw	;@101E7
	call	BUFFER_ADVANCE	;@101E8
	retf	;@101EB
; FAR_LIST_SOURCE_LINE: a far entry (call and RETF) to LIST_SOURCE_LINE.
FAR_LIST_SOURCE_LINE:	call	LIST_SOURCE_LINE	;@101EC
	retf	;@101EF
; FAR_XREF_NOTE_DEF, FAR_XREF_NOTE_USE, FAR_XREF_NOTE_KIND_2: a cross-reference entry
; (NEW_XREF_ENTRY, XREF_ADD) for a symbol. FAR_XREF_NOTE_DEF records the definition (kind 1) of
; the symbol AX, and FAR_XREF_NOTE_USE a use of the symbol BX; both only with cross-referencing on
; (LISTING_FLAGS 400h). FAR_XREF_NOTE_KIND_2 always records a %NOCREF name AX (kind 2), after
; which the symbol's uses are no longer recorded.
FAR_XREF_NOTE_DEF:	test	word ptr ds:[LISTING_FLAGS], 400h	;@101F0
	je	@@1	;@101F6
	mov	bx, ax	;@101F8
	call	NEW_XREF_ENTRY	;@101FA
	mov	byte ptr es:[XENT_FLAGS], 1	;@101FD
	call	XREF_ADD	;@10203
@@1:	retf	;@10206
FAR_XREF_NOTE_USE:	test	word ptr ds:[LISTING_FLAGS], 400h	;@10207
	je	@@1	;@1020D
	call	NEW_XREF_ENTRY	;@1020F
	call	XREF_ADD	;@10212
@@1:	retf	;@10215
FAR_XREF_NOTE_KIND_2:	mov	bx, ax	;@10216
	call	NEW_XREF_ENTRY	;@10218
	mov	byte ptr es:[XENT_FLAGS], 2	;@1021B
	call	XREF_ADD	;@10221
	retf	;@10224
; SET_DEPTH_WIDTH: %DEPTH: the nesting depth field's width (38F2h) set to CL, through
; SET_FIELD_WIDTH.
SET_DEPTH_WIDTH:	mov	bx, DEPTH_FIELD	;@10225
; SET_FIELD_WIDTH, SET_DEPTH_WIDTH, SET_LINUM_WIDTH, SET_PCNT_WIDTH: the width CL of a listing
; line's field: the nesting depth (38F2h, %DEPTH), the line number (38FCh, %LINUM), the
; location counter (3906h, %PCNT). The code bytes are at 3910h (%BIN), the source text at 391Ah
; (%TEXT).
SET_FIELD_WIDTH:	xor	ch, ch	;@10228
	mov	word ptr [bx+LFLD_WIDTH], cx	;@1022A
	retf	;@1022D
SET_LINUM_WIDTH:	mov	bx, LINUM_FIELD	;@1022E
	jmp	SET_FIELD_WIDTH	;@10231
SET_PCNT_WIDTH:	mov	bx, PCNT_FIELD	;@10233
	jmp	SET_FIELD_WIDTH	;@10236
; SET_BIN_WIDTH, SET_TEXT_WIDTH: %BIN's and %TEXT's field widths.
SET_BIN_WIDTH:	mov	bx, LIST_CODE_FIELD	;@10238
	jmp	SET_FIELD_WIDTH	;@1023B
SET_TEXT_WIDTH:	mov	bx, LIST_TEXT_FIELD	;@1023D
	jmp	SET_FIELD_WIDTH	;@10240
; SET_TAB_SIZE: %TABSIZE: the tab width CX ([399Bh]; 8 for 0 or above 15).
SET_TAB_SIZE:	jcxz	@@1	;@10242
	cmp	cx, 10h	;@10244
	jb	@@2	;@10247
@@1:	mov	cx, 8	;@10249
@@2:	mov	word ptr ds:[LIST_TAB_SIZE], cx	;@1024C
	retf	;@10250
; LIST_NEW_PAGE: when the listing is at the top of a page (LIST_AT_PAGE_TOP, set by a form feed),
; the page heading. It writes the banner line with date, time and "Page" with the page number
; (advanced here), the source name line, the TITLE line (copied again from the TITLE text), the
; SUBTTL line and a blank line, counted as 5 lines of the page. Does nothing elsewhere.
LIST_NEW_PAGE:	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 0	;@10251
	je	@@1	;@10256
	push	si	;@10258
	mov	byte ptr ds:[LIST_AT_PAGE_TOP], 0	;@10259
	mov	word ptr ds:[LIST_PAGE_LINES], 0	;@1025E
	inc	word ptr ds:[LIST_PAGE_NUMBER]	;@10264
	mov	cx, word ptr ds:[BANNER_FIELD_WIDTH]	;@10268
	add	cx, 14h	;@1026C
	call	LIST_ROOM	;@1026F
	mov	bx, BANNER_FIELD	;@10272
	call	@@2	;@10275
	mov	si, PAGE_TEXT	;@10278
	call	COPY_STRING	;@1027B
	call	PUT_PAGE_NUMBER	;@1027E
	call	LIST_WRITE_LINE	;@10281
	mov	cx, word ptr ds:[SOURCE_FIELD_WIDTH]	;@10284
	call	LIST_ROOM	;@10288
	mov	bx, SOURCE_FIELD	;@1028B
	call	@@3	;@1028E
	call	LIST_WRITE_LINE	;@10291
	push	ss	;@10294
	pop	es	;@10295
	mov	di, SIMPLIFIED_SEG_DEPTH+1	;@10296
	mov	cx, word ptr ds:[TITLE_LENGTH]	;@10299
	push	cs	;@1029D
	call	SET_TITLE	;@1029E
	mov	cx, word ptr ds:[TITLE_FIELD_WIDTH]	;@102A1
	call	LIST_ROOM	;@102A5
	mov	bx, TITLE_FIELD	;@102A8
	call	@@3	;@102AB
	call	LIST_WRITE_LINE	;@102AE
	mov	cx, word ptr ds:[SUBTITLE_FIELD_WIDTH]	;@102B1
	call	LIST_ROOM	;@102B5
	mov	bx, SUBTITLE_FIELD	;@102B8
	call	@@3	;@102BB
	call	LIST_WRITE_LINE	;@102BE
	xor	cx, cx	;@102C1
	call	LIST_ROOM	;@102C3
	call	LIST_WRITE_LINE	;@102C6
	add	word ptr ds:[LIST_PAGE_LINES], 5	;@102C9
	pop	si	;@102CE
@@1:	ret	;@102CF
@@2:	call	@@3	;@102D0
	mov	cx, dx	;@102D3
	mov	al, 20h	;@102D5
	rep stosb	;@102D7
	ret	;@102D9
@@3:	push	ds	;@102DA
	mov	dx, word ptr [bx+LFLD_WIDTH]	;@102DB
	mov	ax, word ptr [bx]	;@102DE
	mov	ds, ax	;@102E0
	mov	cx, word ptr ds:[TBUF_LENGTH]	;@102E2
	jcxz	@@5	;@102E6
	mov	si, word ptr ds:[TBUF_START]	;@102E8
	cmp	cx, dx	;@102EC
	jb	@@4	;@102EE
	mov	cx, word ptr ss:[bx+LFLD_WIDTH]	;@102F0
@@4:	sub	dx, cx	;@102F4
	rep movsb	;@102F6
@@5:	pop	ds	;@102F8
	ret	;@102F9
; COPY_STRING: copy the zero-ended string at SI to DI, without the zero.
COPY_STRING:	lodsb	;@102FA
	or	al, al	;@102FB
	je	@@1	;@102FD
	stosb	;@102FF
	jmp	COPY_STRING	;@10300
@@1:	ret	;@10302
; EXPAND_TABS: copy a source line (SI) to DI up to its CR, at most CX columns, with its tabs
; expanded to the tab size (LIST_TAB_SIZE) and its line feeds and end-of-file marks dropped.
EXPAND_TABS:	push	bx	;@10303
	mov	dx, di	;@10304
	mov	bx, cx	;@10306
@@1:	lodsb	;@10308
	cmp	al, 9	;@10309
	je	@@2	;@1030B
	cmp	al, 0Ah	;@1030D
	je	@@1	;@1030F
	cmp	al, 1Ah	;@10311
	je	@@1	;@10313
	cmp	al, 0Dh	;@10315
	je	@@4	;@10317
	mov	cx, di	;@10319
	sub	cx, dx	;@1031B
	cmp	cx, bx	;@1031D
	jae	@@4	;@1031F
	stosb	;@10321
	jmp	@@1	;@10322
@@2:	mov	cx, di	;@10324
	sub	cx, dx	;@10326
	mov	ax, word ptr ds:[LIST_TAB_SIZE]	;@10328
@@3:	sub	cx, ax	;@1032B
	jae	@@3	;@1032D
	add	cx, ax	;@1032F
	neg	cx	;@10331
	add	cx, ax	;@10333
	mov	ax, di	;@10335
	sub	ax, dx	;@10337
	add	ax, cx	;@10339
	cmp	ax, bx	;@1033B
	ja	@@4	;@1033D
	mov	al, 20h	;@1033F
	rep stosb	;@10341
	jmp	@@1	;@10343
@@4:	pop	bx	;@10345
	ret	;@10346
; LIST_GET_DATE: the date for the listing's page heading.
LIST_GET_DATE:	push	es	;@10347
	push	di	;@10348
	push	cs	;@10349
	call	GET_DATE	;@1034A
	pop	di	;@1034D
	pop	es	;@1034E
; PUT_THREE_NUMBERS, PUT_TIME: three two-digit numbers (CH, CL, DH) with separators AL between;
; PUT_TIME puts DOS's time so.
PUT_THREE_NUMBERS:	push	cx	;@1034F
	mov	cl, ch	;@10350
	call	PUT_DECIMAL_99	;@10352
	stosb	;@10355
	pop	cx	;@10356
	call	PUT_DECIMAL_99	;@10357
	stosb	;@1035A
	mov	cl, dh	;@1035B
	jmp	PUT_DECIMAL_99	;@1035D
PUT_TIME:	push	es	;@10360
	push	di	;@10361
	push	cs	;@10362
	call	GET_TIME	;@10363
	pop	di	;@10366
	pop	es	;@10367
	jmp	PUT_THREE_NUMBERS	;@10368
; PUT_PAGE_NUMBER: "section-page" ([3970h], [396Eh]; the section only when not 0).
PUT_PAGE_NUMBER:	mov	cx, word ptr ds:[LIST_SECTION_NUMBER]	;@1036A
	jcxz	@@1	;@1036E
	call	PUT_DECIMAL	;@10370
	mov	al, 2Dh	;@10373
	stosb	;@10375
@@1:	mov	cx, word ptr ds:[LIST_PAGE_NUMBER]	;@10376
	jmp	PUT_DECIMAL	;@1037A
; LIST_LINE_OUT: write a listing line made by the routine SI, with the page heading first when a
; page starts, and a form feed when the page is full ([3972h] lines of [397Ah]).
LIST_LINE_OUT:	cmp	byte ptr ds:[LIST_LINE_UNLISTED], 0	;@1037D
	jne	@@2	;@10382
	call	LIST_NEW_PAGE	;@10384
	push	si	;@10387
	call	si	;@10388
	pop	si	;@1038A
	inc	word ptr ds:[LIST_PAGE_LINES]	;@1038B
	mov	ax, word ptr ds:[LIST_PAGE_LINES]	;@1038F
	cmp	ax, word ptr ds:[LIST_PAGE_LENGTH]	;@10392
	jb	@@1	;@10396
	push	si	;@10398
	call	LIST_FORM_FEED	;@10399
	pop	si	;@1039C
@@1:	test	word ptr ds:[LISTING_FLAGS], 40h	;@1039D
	jne	@@2	;@103A3
	cmp	byte ptr ds:[LIST_LINE_CONTINUES], 0	;@103A5
	je	@@2	;@103AA
	mov	byte ptr ds:[LIST_LINE_CONTINUES], 0	;@103AC
	jmp	LIST_LINE_OUT	;@103B1
@@2:	ret	;@103B3
; LIST_SOURCE_LINE: write the current line's listing line (LIST_FIELDS_LINE through LIST_LINE_OUT,
; with continuation lines, unless %TRUNC, for fields that do not fit), then its error messages,
; each on its own line (LIST_ERROR_LINE; under %TRUNC only the first). Then clear the fields and
; LIST_LINE_UNLISTED for the next line.
LIST_SOURCE_LINE:	mov	ax, word ptr ds:[LIST_TEXT_FIELD]	;@103B4
	mov	word ptr ds:[LIST_TEXT_FIELD+2], ax	;@103B7
	mov	ax, word ptr ds:[LIST_ERROR_FIELD]	;@103BA
	mov	word ptr ds:[LIST_ERROR_FIELD+2], ax	;@103BD
	mov	es, word ptr ds:[LIST_CODE_FIELD]	;@103C0
	mov	ax, 6	;@103C4
	mov	word ptr es:[TBUF_START], ax	;@103C7
	mov	si, offset LIST_FIELDS_LINE	;@103CB
	call	LIST_LINE_OUT	;@103CE
	mov	es, word ptr ds:[LIST_ERROR_FIELD]	;@103D1
	cmp	word ptr es:[TBUF_LENGTH], 0	;@103D5
	je	@@1	;@103DB
	mov	si, offset LIST_ERROR_LINE	;@103DD
	call	LIST_LINE_OUT	;@103E0
	mov	bx, LIST_ERROR_FIELD	;@103E3
	call	BUFFER_CLEAR	;@103E6
@@1:	mov	byte ptr ds:[LIST_LINE_UNLISTED], 0	;@103E9
	mov	bx, DEPTH_FIELD	;@103EE
	call	BUFFER_CLEAR	;@103F1
	mov	bx, LINUM_FIELD	;@103F4
	call	BUFFER_CLEAR	;@103F7
	mov	bx, PCNT_FIELD	;@103FA
	call	BUFFER_CLEAR	;@103FD
	mov	bx, LIST_CODE_FIELD	;@10400
	call	BUFFER_CLEAR	;@10403
	mov	bx, LIST_TEXT_FIELD	;@10406
	call	BUFFER_CLEAR	;@10409
	ret	;@1040C
; LIST_ERROR_LINE, LIST_FIELDS_LINE: the line routines LIST_SOURCE_LINE gives LIST_LINE_OUT.
; LIST_ERROR_LINE writes a line of the error message field, made as wide as the page.
; LIST_FIELDS_LINE writes a source line's listing line: the next listing line number
; (LIST_LINE_NUMBER), then the depth, line number and location fields right-aligned, the code
; bytes and the source text. (formerly LIST_HEADING_LINE).
LIST_ERROR_LINE:	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]	;@1040D
	mov	word ptr ds:[LIST_ERROR_FIELD+6], ax	;@10410
	mov	cx, ax	;@10413
	add	cx, 3	;@10415
	call	LIST_ROOM	;@10418
	mov	bx, LIST_ERROR_FIELD	;@1041B
	call	PUT_FIELD	;@1041E
	jmp	LIST_WRITE_LINE	;@10421
LIST_FIELDS_LINE:	mov	ax, word ptr ds:[LINUM_FIELD]	;@10424
	mov	word ptr ds:[LINUM_FIELD+2], ax	;@10427
	mov	bx, LINUM_FIELD	;@1042A
	call	BUFFER_POINTER	;@1042D
	inc	word ptr ds:[LIST_LINE_NUMBER]	;@10430
	mov	cx, word ptr ds:[LIST_LINE_NUMBER]	;@10434
	call	PUT_DECIMAL	;@10438
	call	BUFFER_SET_LENGTH	;@1043B
	call	FIELDS_WIDTH_TEXT	;@1043E
	call	LIST_ROOM	;@10441
	mov	bx, DEPTH_FIELD	;@10444
	call	PUT_FIELD_RIGHT	;@10447
	mov	bx, LINUM_FIELD	;@1044A
	call	PUT_FIELD_RIGHT	;@1044D
	mov	bx, PCNT_FIELD	;@10450
	call	PUT_FIELD_RIGHT	;@10453
	mov	bx, LIST_CODE_FIELD	;@10456
	call	PUT_FIELD_PADDED	;@10459
	mov	bx, LIST_TEXT_FIELD	;@1045C
	call	PUT_FIELD	;@1045F
	call	TRIM_BLANKS	;@10462
	jmp	LIST_WRITE_LINE	;@10465
; PUT_FIELD_PADDED, PUT_FIELD: the field BX's current text block into the listing line at ES:DI,
; at most the field's width, leaving DX = the columns left. A longer text is broken before a
; blank, "(", "[" or "+" or after a ",", and the line gets "+" in the field's last column; with no
; such place it is cut at the width, without the "+". Either way the rest is kept for a
; continuation line (LIST_LINE_CONTINUES). Text that fits moves the field on to its next non-empty
; block (BUFFER_NEXT_BLOCK). PUT_FIELD_PADDED then pads with blanks to the field's width plus its
; gap, unless the width is 0.
PUT_FIELD_PADDED:	call	PUT_FIELD	;@10468
	cmp	word ptr [bx+LFLD_WIDTH], 0	;@1046B
	je	@@1	;@1046F
	mov	cx, dx	;@10471
	add	cx, word ptr [bx+LFLD_GAP]	;@10473
	mov	al, 20h	;@10476
	rep stosb	;@10478
@@1:	ret	;@1047A
PUT_FIELD:	mov	ax, word ptr [bx+LFLD_CURRENT]	;@1047B
	mov	dx, word ptr [bx+LFLD_WIDTH]	;@1047E
	and	ax, ax	;@10481
	je	@@2	;@10483
	mov	ds, ax	;@10485
	and	dx, dx	;@10487
	je	@@2	;@10489
	mov	si, word ptr ds:[TBUF_START]	;@1048B
	mov	cx, word ptr ds:[TBUF_LENGTH]	;@1048F
	cmp	cx, dx	;@10493
	ja	@@3	;@10495
	sub	dx, cx	;@10497
	rep movsb	;@10499
@@1:	call	BUFFER_NEXT_BLOCK	;@1049B
@@2:	push	ss	;@1049E
	pop	ds	;@1049F
	ret	;@104A0
@@3:	mov	cx, dx	;@104A1
	add	si, dx	;@104A3
	dec	si	;@104A5
	mov	al, byte ptr [si]	;@104A6
	jmp	short @@5	;@104A8
@@4:	dec	si	;@104AA
	mov	al, byte ptr [si]	;@104AB
	cmp	al, 2Ch	;@104AD
	je	@@10	;@104AF
@@5:	cmp	al, 20h	;@104B1
	je	@@6	;@104B3
	cmp	al, 28h	;@104B5
	je	@@6	;@104B7
	cmp	al, 5Bh	;@104B9
	je	@@6	;@104BB
	cmp	al, 2Bh	;@104BD
	loopne	@@4	;@104BF
	jcxz	@@11	;@104C1
@@6:	mov	cx, si	;@104C3
	mov	si, word ptr ds:[TBUF_START]	;@104C5
	sub	cx, si	;@104C9
	je	@@11	;@104CB
	sub	dx, cx	;@104CD
	mov	ax, cx	;@104CF
	rep movsb	;@104D1
	mov	cx, word ptr ds:[TBUF_LENGTH]	;@104D3
	sub	cx, ax	;@104D7
@@7:	cmp	byte ptr [si], 20h	;@104D9
	jne	@@8	;@104DC
	inc	si	;@104DE
	loop	@@7	;@104DF
@@8:	sub	si, word ptr ds:[TBUF_START]	;@104E1
	add	word ptr ds:[TBUF_START], si	;@104E5
	sub	word ptr ds:[TBUF_LENGTH], si	;@104E9
	je	@@1	;@104ED
	mov	cx, dx	;@104EF
	jcxz	@@9	;@104F1
	dec	cx	;@104F3
	mov	al, 20h	;@104F4
	rep stosb	;@104F6
	mov	al, 2Bh	;@104F8
	stosb	;@104FA
	xor	dx, dx	;@104FB
@@9:	push	ss	;@104FD
	pop	ds	;@104FE
	mov	byte ptr ds:[LIST_LINE_CONTINUES], 1	;@104FF
	ret	;@10504
@@10:	inc	si	;@10505
	jmp	@@6	;@10506
@@11:	mov	cx, dx	;@10508
	rep movsb	;@1050A
	xor	dx, dx	;@1050C
	jmp	@@8	;@1050E
; PUT_FIELD_RIGHT: the text buffer of the field BX into the listing line (ES:DI), right-aligned
; (blanks first); a text longer than the field keeps its end, its first character shown replaced
; by "*"; then the field's gap ([BX+4]) of blanks. A field with no buffer gives only blanks (width
; and gap); a field of width 0 gives nothing, not even its gap. For the depth, line number and
; location fields.
PUT_FIELD_RIGHT:	call	@@2	;@10510
	cmp	word ptr [bx+LFLD_WIDTH], 0	;@10513
	je	@@1	;@10517
	mov	cx, dx	;@10519
	add	cx, word ptr [bx+LFLD_GAP]	;@1051B
	mov	al, 20h	;@1051E
	rep stosb	;@10520
@@1:	ret	;@10522
@@2:	mov	ax, word ptr [bx+LFLD_CURRENT]	;@10523
	mov	dx, word ptr [bx+LFLD_WIDTH]	;@10526
	and	ax, ax	;@10529
	je	@@4	;@1052B
	mov	ds, ax	;@1052D
	and	dx, dx	;@1052F
	je	@@4	;@10531
	mov	si, word ptr ds:[TBUF_START]	;@10533
	mov	cx, word ptr ds:[TBUF_LENGTH]	;@10537
	cmp	cx, dx	;@1053B
	ja	@@5	;@1053D
	sub	dx, cx	;@1053F
	xchg	dx, cx	;@10541
	mov	al, 20h	;@10543
	rep stosb	;@10545
	mov	cx, dx	;@10547
	rep movsb	;@10549
@@3:	xor	dx, dx	;@1054B
	call	BUFFER_NEXT_BLOCK	;@1054D
@@4:	push	ss	;@10550
	pop	ds	;@10551
	ret	;@10552
@@5:	sub	cx, dx	;@10553
	add	si, cx	;@10555
	mov	byte ptr [si], 2Ah	;@10557
	mov	cx, dx	;@1055A
	rep movsb	;@1055C
	jmp	@@3	;@1055E
; BUFFER_NEXT_BLOCK: after the text block DS of the field BX was listed, make the field's next
; non-empty block current ([BX+2], 0 when there is none). When there is one, set
; LIST_LINE_CONTINUES so it is listed on a continuation line. (formerly BUFFER_LAST_BLOCK).
BUFFER_NEXT_BLOCK:	mov	ax, word ptr ds:[TBUF_NEXT]	;@10560
	and	ax, ax	;@10563
	je	@@1	;@10565
	mov	ds, ax	;@10567
	cmp	word ptr ds:[TBUF_LENGTH], 0	;@10569
	je	BUFFER_NEXT_BLOCK	;@1056E
	mov	byte ptr ss:[LIST_LINE_CONTINUES], 1	;@10570
@@1:	mov	word ptr ss:[bx+LFLD_CURRENT], ax	;@10576
	ret	;@1057A
; TRIM_BLANKS: back DI over the trailing blanks of the text before it.
TRIM_BLANKS:	mov	cx, di	;@1057B
	jcxz	@@1	;@1057D
	dec	di	;@1057F
	std	;@10580
	mov	al, 20h	;@10581
	repe scasb	;@10583
	cld	;@10585
	inc	di	;@10586
	inc	di	;@10587
@@1:	ret	;@10588
; FIELDS_WIDTH_ALL: CX = the width of all of a listing line's fields, the cross-reference column
; included.
FIELDS_WIDTH_ALL:	call	FIELDS_WIDTH_TEXT	;@10589
	add	cx, word ptr ds:[XREF_FIELD_WIDTH]	;@1058C
	ret	;@10590
; FIELDS_WIDTH_TEXT: CX = the width of a listing line's fields with the text field, and 3 more.
FIELDS_WIDTH_TEXT:	call	FIELDS_WIDTH	;@10591
	add	cx, word ptr ds:[LIST_TEXT_FIELD+6]	;@10594
	add	cx, 3	;@10598
	ret	;@1059B
; FIELDS_WIDTH, FIELDS_WIDTH_TEXT, FIELDS_WIDTH_ALL: CX = the width of a listing line's fields:
; FIELDS_WIDTH the depth, line number, location and code fields with all the gaps (the text
; field's included) but not the text field's width; FIELDS_WIDTH_TEXT that plus the text field and
; 3; FIELDS_WIDTH_ALL that plus the cross-reference column.
FIELDS_WIDTH:	mov	cx, word ptr ds:[DEPTH_FIELD_WIDTH]	;@1059C
	add	cx, word ptr ds:[LINUM_FIELD+6]	;@105A0
	add	cx, word ptr ds:[PCNT_FIELD_WIDTH]	;@105A4
	add	cx, word ptr ds:[LIST_CODE_FIELD+6]	;@105A8
	add	cx, word ptr ds:[DEPTH_FIELD_GAP]	;@105AC
	add	cx, word ptr ds:[LINUM_FIELD+4]	;@105B0
	add	cx, word ptr ds:[PCNT_FIELD_GAP]	;@105B4
	add	cx, word ptr ds:[LIST_CODE_FIELD+4]	;@105B8
	add	cx, word ptr ds:[LIST_TEXT_FIELD+4]	;@105BC
	ret	;@105C0
; LIST_LAYOUT: the title and subtitle fields get the page width (79 below 60 columns), the text
; field what the other fields and the gaps (FIELDS_WIDTH, the text field's gap included) leave of
; it, 23 at least (an unsigned compare: a negative remainder wraps and is kept).
LIST_LAYOUT:	call	FIELDS_WIDTH	;@105C1
	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]	;@105C4
	cmp	ax, 3Ch	;@105C7
	jae	@@1	;@105CA
	mov	ax, 4Fh	;@105CC
@@1:	mov	word ptr ds:[TITLE_FIELD_WIDTH], ax	;@105CF
	mov	word ptr ds:[SUBTITLE_FIELD_WIDTH], ax	;@105D2
	sub	ax, cx	;@105D5
	cmp	ax, 17h	;@105D7
	ja	@@2	;@105DA
	mov	ax, 17h	;@105DC
@@2:	mov	word ptr ds:[LIST_TEXT_FIELD+6], ax	;@105DF
	ret	;@105E2
; LIST_TABLE_FIELDS: the symbol table's column layout (3C8h with cross-references, else 3DAh).
LIST_TABLE_FIELDS:	test	word ptr ds:[LISTING_FLAGS], 800h	;@105E3
	je	@@1	;@105E9
	mov	si, LAYOUT_SYMTAB_XREF	;@105EB
	jmp	short @@2	;@105EE
@@1:	mov	si, LAYOUT_SYMTAB_PLAIN	;@105F0
@@2:	xor	di, di	;@105F3
@@3:	cmp	word ptr [si+SCOL_SHARE], -1	;@105F5
	je	@@6	;@105F9
	mov	bx, 64h	;@105FB
	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]	;@105FE
	mul	bx	;@10601
	div	word ptr [si+SCOL_SHARE]	;@10603
	xor	bx, bx	;@10606
	mov	bl, byte ptr [si+SCOL_MAX]	;@10608
	cmp	ax, bx	;@1060B
	ja	@@4	;@1060D
	mov	bl, byte ptr [si+SCOL_MIN]	;@1060F
	cmp	ax, bx	;@10612
	ja	@@5	;@10614
@@4:	mov	ax, bx	;@10616
@@5:	mov	bx, word ptr [si]	;@10618
	mov	word ptr [bx+LFLD_WIDTH], ax	;@1061A
	add	di, ax	;@1061D
	add	si, 6	;@1061F
	jmp	@@3	;@10622
@@6:	mov	cl, byte ptr [si+SCOL_MAX]	;@10624
	xor	ch, ch	;@10627
	add	di, cx	;@10629
	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]	;@1062B
	sub	ax, di	;@1062E
	jb	@@7	;@10630
	mov	cl, byte ptr [si+SCOL_MIN]	;@10632
	cmp	ax, cx	;@10635
	ja	@@8	;@10637
@@7:	mov	ax, cx	;@10639
@@8:	mov	bx, word ptr [si]	;@1063B
	mov	word ptr [bx+LFLD_WIDTH], ax	;@1063D
	ret	;@10640
; BUFFER_POINTER, BUFFER_ADVANCE: ES:DI = the write position of the text buffer BX; after
; writing, move it on to DI.
BUFFER_POINTER:	mov	es, word ptr [bx+LFLD_CURRENT]	;@10641
	mov	di, word ptr es:[TBUF_START]	;@10644
	ret	;@10649
; BUFFER_SET_LENGTH: the text buffer ES now ends at DI.
BUFFER_SET_LENGTH:	sub	di, word ptr es:[TBUF_START]	;@1064A
	mov	word ptr es:[TBUF_LENGTH], di	;@1064F
	ret	;@10654
BUFFER_ADVANCE:	sub	di, word ptr es:[TBUF_START]	;@10655
	add	word ptr es:[TBUF_LENGTH], di	;@1065A
	add	word ptr es:[TBUF_START], di	;@1065F
	ret	;@10664
; BUFFER_CLEAR: empty the chain of text buffers BX.
BUFFER_CLEAR:	mov	ax, word ptr [bx]	;@10665
	mov	word ptr [bx+LFLD_CURRENT], ax	;@10667
@@1:	mov	es, ax	;@1066A
	mov	word ptr es:[TBUF_LENGTH], 0	;@1066C
	mov	ax, 6	;@10673
	mov	word ptr es:[TBUF_START], ax	;@10676
	mov	ax, word ptr es:[TBUF_NEXT]	;@1067A
	and	ax, ax	;@1067E
	jne	@@1	;@10680
	ret	;@10682
; LIST_WRITE_LINE: end the listing line built at [3966h] (trailing blanks off, tabs for blanks
; when they line up) and keep it in the output buffer.
LIST_WRITE_LINE:	push	si	;@10683
	mov	si, word ptr ds:[LIST_LINE_START]	;@10684
	push	es	;@10688
	pop	ds	;@10689
	mov	cx, di	;@1068A
	mov	di, si	;@1068C
	sub	cx, si	;@1068E
	xor	dx, dx	;@10690
	xor	bx, bx	;@10692
	jcxz	@@4	;@10694
@@1:	test	bl, 7	;@10696
	jne	@@2	;@10699
	and	dx, dx	;@1069B
	je	@@2	;@1069D
	mov	al, 9	;@1069F
	stosb	;@106A1
	xor	dx, dx	;@106A2
@@2:	inc	bx	;@106A4
	lodsb	;@106A5
	cmp	al, 20h	;@106A6
	je	@@3	;@106A8
	push	cx	;@106AA
	push	ax	;@106AB
	mov	cx, dx	;@106AC
	mov	al, 20h	;@106AE
	rep stosb	;@106B0
	pop	ax	;@106B2
	pop	cx	;@106B3
	xor	dx, dx	;@106B4
	stosb	;@106B6
	loop	@@1	;@106B7
	jmp	short @@4	;@106B9
@@3:	inc	dx	;@106BB
	loop	@@1	;@106BC
@@4:	pop	si	;@106BE
	push	ss	;@106BF
	pop	ds	;@106C0
	mov	ax, 0A0Dh	;@106C1
	stosw	;@106C4
; LIST_SET_OUT_POS: LIST_OUT_POS := DI, the new end of the text in the listing's output buffer
; (the end of LIST_WRITE_LINE; also after LIST_FORM_FEED's form feed). (formerly SET_TITLE_END).
LIST_SET_OUT_POS:	mov	word ptr ds:[LIST_OUT_POS], di	;@106C5
	ret	;@106C9
; LIST_ROOM, LIST_ROOM_FLUSH, LIST_FLUSH: ES:DI = where the next CX bytes go in the listing's
; output buffer (LIST_OUT_POS). When they do not fit, the buffered text is written to the file
; first, in whole 4 KB pieces when there is that much. LIST_ROOM counts 2 more for the CR LF and
; marks DI as the start of a new line (LIST_LINE_START). LIST_FLUSH writes the whole buffer. Fatal
; 7 on a write error.
LIST_ROOM:	add	cx, 2	;@106CA
	call	LIST_ROOM_FLUSH	;@106CD
	mov	word ptr ds:[LIST_LINE_START], di	;@106D0
	ret	;@106D4
LIST_ROOM_FLUSH:	les	di, dword ptr ds:[LIST_OUT_POS]	;@106D5
	add	cx, di	;@106D9
	cmp	cx, word ptr ds:[LIST_BUFFER_BYTES]	;@106DB
	ja	@@1	;@106DF
	ret	;@106E1
@@1:	mov	ax, word ptr ds:[LIST_OUT_POS]	;@106E2
	and	ax, 0F000h	;@106E5
	je	LIST_FLUSH	;@106E8
	mov	cx, ax	;@106EA
	mov	ax, word ptr ds:[LIST_OUT_POS+2]	;@106EC
	xor	dx, dx	;@106EF
	mov	bx, word ptr ds:[LIST_FILE_HANDLE]	;@106F1
	push	cx	;@106F5
	push	cs	;@106F6
	call	DOS_WRITE	;@106F7
	pop	si	;@106FA
	jb	@@2	;@106FB
	xor	di, di	;@106FD
	mov	cx, word ptr ds:[LIST_OUT_POS]	;@106FF
	sub	cx, si	;@10703
	mov	ds, word ptr ds:[LIST_OUT_POS+2]	;@10705
	push	ds	;@10709
	pop	es	;@1070A
	shr	cx, 1	;@1070B
	rep movsw	;@1070D
	rcl	cx, 1	;@1070F
	rep movsb	;@10711
	push	ss	;@10713
	pop	ds	;@10714
	mov	word ptr ds:[LIST_OUT_POS], di	;@10715
	ret	;@10719
@@2:	jmp	FATAL_LIST_WRITE	;@1071A
LIST_FLUSH:	mov	cx, word ptr ds:[LIST_OUT_POS]	;@1071D
	mov	ax, word ptr ds:[LIST_OUT_POS+2]	;@10721
	xor	dx, dx	;@10724
	mov	bx, word ptr ds:[LIST_FILE_HANDLE]	;@10726
	push	cs	;@1072A
	call	DOS_WRITE	;@1072B
	jb	@@1	;@1072E
	mov	es, word ptr ds:[LIST_OUT_POS+2]	;@10730
	xor	di, di	;@10734
	mov	word ptr ds:[LIST_OUT_POS], di	;@10736
	ret	;@1073A
@@1:	jmp	FATAL_LIST_WRITE	;@1073B
; PUT_DECIMAL, PUT_DIGIT, PUT_DECIMAL_99: CX in decimal at ES:DI, without leading zeros (or the
; two digits of a number to 99).
PUT_DECIMAL:	push	ax	;@1073E
	push	si	;@1073F
	mov	ah, 30h	;@10740
	mov	si, 2710h	;@10742
	call	PUT_DIGIT	;@10745
	mov	si, 3E8h	;@10748
	call	PUT_DIGIT	;@1074B
	mov	si, 64h	;@1074E
	call	PUT_DIGIT	;@10751
	mov	si, 0Ah	;@10754
	call	PUT_DIGIT	;@10757
	mov	si, 1	;@1075A
	mov	ah, 0FFh	;@1075D
	call	PUT_DIGIT	;@1075F
	pop	si	;@10762
	pop	ax	;@10763
	ret	;@10764
PUT_DIGIT:	mov	al, 2Fh	;@10765
@@1:	inc	al	;@10767
	sub	cx, si	;@10769
	jae	@@1	;@1076B
	add	cx, si	;@1076D
	cmp	al, ah	;@1076F
	je	@@2	;@10771
	mov	ah, 0FFh	;@10773
	stosb	;@10775
@@2:	ret	;@10776
PUT_DECIMAL_99:	push	ax	;@10777
	push	si	;@10778
	mov	ah, 30h	;@10779
	cmp	cl, 63h	;@1077B
	ja	@@1	;@1077E
	mov	ch, 0	;@10780
	mov	ah, 0FFh	;@10782
	mov	si, 0Ah	;@10784
	call	PUT_DIGIT	;@10787
	mov	si, 1	;@1078A
	call	PUT_DIGIT	;@1078D
@@1:	pop	si	;@10790
	pop	ax	;@10791
	ret	;@10792
; PUT_HEX_NZ: the CX bytes at SI in hex, most significant first, the leading zero bytes left out.
PUT_HEX_NZ:	add	si, cx	;@10793
	dec	si	;@10795
	std	;@10796
@@1:	lodsb	;@10797
	or	al, al	;@10798
	loope	@@1	;@1079A
	inc	cx	;@1079C
	inc	si	;@1079D
	jmp	short PUT_HEX_BYTE	;@1079E
; PUT_HEX, PUT_HEX_NZ: the CX bytes at SI in hex, most significant first (PUT_HEX_NZ: without
; leading zero bytes).
PUT_HEX:	add	si, cx	;@107A0
	dec	si	;@107A2
; PUT_HEX_BACKWARD, PUT_HEX_BYTE: CX bytes as hex digits at ES:DI, from the byte at SI downward
; (the bytes of a number, most significant first). PUT_HEX_BACKWARD sets the direction flag, and
; PUT_HEX_BYTE is entered with it set already (PUT_HEX_NZ). The direction flag is clear on return.
PUT_HEX_BACKWARD:	std	;@107A3
PUT_HEX_BYTE:	lodsb	;@107A4
	cld	;@107A5
	push	ax	;@107A6
	shr	al, 1	;@107A7
	shr	al, 1	;@107A9
	shr	al, 1	;@107AB
	shr	al, 1	;@107AD
	call	@@1	;@107AF
	pop	ax	;@107B2
	call	@@1	;@107B3
	loop	PUT_HEX_BACKWARD	;@107B6
	ret	;@107B8
@@1:	and	al, 0Fh	;@107B9
	cmp	al, 0Ah	;@107BB
	jae	@@2	;@107BD
	add	al, 30h	;@107BF
	stosb	;@107C1
	ret	;@107C2
@@2:	add	al, 37h	;@107C3
	stosb	;@107C5
	ret	;@107C6
; NEW_XREF_ENTRY, XREF_ADD: a cross-reference entry for the symbol BX (one paragraph from a pool
; of up to 100h paragraphs; ES = it), holding the source, the source line and the listing line.
; XREF_ADD makes it the symbol's node in the name-ordered tree (XREF_TREE_ROOT), or appends it to
; the chain of the symbol's existing node. A use of a symbol marked by %NOCREF (node flag 2) is
; freed instead.
NEW_XREF_ENTRY:	cmp	word ptr ds:[XREF_POOL_LEFT], 0	;@107C7
	jne	@@1	;@107CC
	mov	ax, 1	;@107CE
	mov	cx, 100h	;@107D1
	push	cs	;@107D4
	call	ALLOC_BLOCK	;@107D5
	mov	word ptr ds:[XREF_POOL_NEXT], ax	;@107D8
	mov	word ptr ds:[XREF_POOL_LEFT], cx	;@107DB
@@1:	mov	es, word ptr ds:[XREF_POOL_NEXT]	;@107DF
	mov	ax, 1	;@107E3
	add	word ptr ds:[XREF_POOL_NEXT], ax	;@107E6
	sub	word ptr ds:[XREF_POOL_LEFT], ax	;@107EA
	xor	ax, ax	;@107EE
	mov	di, ax	;@107F0
	stosw	;@107F2
	stosw	;@107F3
	stosw	;@107F4
	stosw	;@107F5
	mov	word ptr es:[XENT_SYMBOL], bx	;@107F6
	mov	ax, word ptr ds:[LIST_LINE_NUMBER]	;@107FB
	mov	word ptr es:[XENT_LIST_LINE], ax	;@107FE
	mov	ax, word ptr ds:[LINE_SOURCE]	;@10802
	mov	word ptr es:[XENT_SOURCE], ax	;@10805
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@10809
	mov	word ptr es:[XENT_LINE], ax	;@1080C
	ret	;@10810
XREF_ADD:	mov	bx, es	;@10811
	mov	cx, word ptr ds:[XREF_TREE_ROOT]	;@10813
	jcxz	@@9	;@10817
@@1:	mov	dx, word ptr es:[XENT_SYMBOL]	;@10819
	mov	si, word ptr es:[XENT_FLAGS]	;@1081E
	push	es	;@10823
	mov	es, cx	;@10824
	mov	ax, word ptr es:[XENT_SYMBOL]	;@10826
	cmp	ax, dx	;@1082A
	je	@@5	;@1082C
	push	es	;@1082E
	push	bx	;@1082F
	call	COMPARE_SYMBOL_NAMES	;@10830
	pop	bx	;@10833
	pop	es	;@10834
	ja	@@3	;@10835
	mov	cx, word ptr es:[XENT_AFTER]	;@10837
	jcxz	@@2	;@1083C
	pop	es	;@1083E
	jmp	@@1	;@1083F
@@2:	pop	ax	;@10841
	mov	word ptr es:[XENT_AFTER], bx	;@10842
	ret	;@10847
@@3:	mov	cx, word ptr es:[XENT_BEFORE]	;@10848
	jcxz	@@4	;@1084D
	pop	es	;@1084F
	jmp	@@1	;@10850
@@4:	pop	ax	;@10852
	mov	word ptr es:[XENT_BEFORE], bx	;@10853
	ret	;@10858
@@5:	pop	ax	;@10859
	test	byte ptr es:[XENT_FLAGS], 2	;@1085A
	jne	@@8	;@10860
	and	si, 2	;@10862
	or	word ptr es:[XENT_FLAGS], si	;@10865
@@6:	mov	cx, word ptr es:[XENT_NEXT]	;@1086A
	jcxz	@@7	;@1086F
	mov	es, cx	;@10871
	jmp	@@6	;@10873
@@7:	mov	word ptr es:[XENT_NEXT], bx	;@10875
	ret	;@1087A
@@8:	test	si, 1	;@1087B
	jne	@@6	;@1087F
	mov	ax, bx	;@10881
	mov	dx, 1	;@10883
	push	cs	;@10886
	call	FREE_BLOCK	;@10887
	ret	;@1088A
@@9:	mov	word ptr ds:[XREF_TREE_ROOT], bx	;@1088B
	ret	;@1088F
; COMPARE_SYMBOL_NAMES: the names of the symbols AX and DX compared (for sorting).
COMPARE_SYMBOL_NAMES:	mov	es, ax	;@10890
	call	far ptr FAR_SYMBOL_NAME	;@10892
	push	es	;@10897
	mov	si, di	;@10898
	mov	bx, cx	;@1089A
	mov	es, dx	;@1089C
	call	far ptr FAR_SYMBOL_NAME	;@1089E
	pop	ds	;@108A3
	cmp	cx, bx	;@108A4
	mov	bh, cl	;@108A6
	jb	@@1	;@108A8
	mov	cl, bl	;@108AA
@@1:	repe cmpsb	;@108AC
	je	@@2	;@108AE
	push	ss	;@108B0
	pop	ds	;@108B1
	ret	;@108B2
@@2:	cmp	bl, bh	;@108B3
	push	ss	;@108B5
	pop	ds	;@108B6
	ret	;@108B7
; NOTE_ALL_SYMBOL_NAMES: XREF_NOTE_NAME for every symbol (FOR_EACH_SYMBOL, with SI the near stub
; XREF_NOTE_NAME_STUB in CODE0 that calls it), so that every symbol is in the cross-reference tree
; before LIST_SYMBOLS takes them out in name order. (formerly FATAL_XREF_WRITE).
NOTE_ALL_SYMBOL_NAMES:	mov	si, offset XREF_NOTE_NAME_STUB	; the near stub calling XREF_NOTE_NAME	;@108B8
	call	far ptr FAR_FOR_EACH_SYMBOL	;@108BB
	ret	;@108C0
; XREF_NOTE_NAME: put the symbol AX in the cross-reference tree, as a name-only entry (flag 4),
; when it has no node there yet (otherwise the entry is freed again). Not for .TYPE, undefined
; symbols, registers or names beginning with a digit. Called for every symbol before the symbol
; table is listed (NOTE_ALL_SYMBOL_NAMES), so the tree holds all of them in name order.
XREF_NOTE_NAME:	cmp	ax, word ptr ds:[KW_DOT_TYPE]	; ".TYPE"	;@108C1
	je	@@2	;@108C5
	mov	bx, ax	;@108C7
	call	far ptr FAR_SYMBOL_KIND	;@108C9
	and	al, 3Fh	;@108CE
	je	@@2	;@108D0
	test	al, 20h	;@108D2
	jne	@@1	;@108D4
	cmp	al, 0Bh	;@108D6
	je	@@2	;@108D8
	cmp	al, 7	;@108DA
	je	@@2	;@108DC
@@1:	call	NEW_XREF_ENTRY	;@108DE
	mov	byte ptr es:[XENT_FLAGS], 4	;@108E1
	call	@@3	;@108E7
@@2:	retf	;@108EA
@@3:	mov	bx, es	;@108EB
	mov	cx, word ptr ds:[XREF_TREE_ROOT]	;@108ED
	jcxz	@@9	;@108F1
@@4:	mov	dx, word ptr es:[XENT_SYMBOL]	;@108F3
	push	es	;@108F8
	mov	es, cx	;@108F9
	mov	ax, word ptr es:[XENT_SYMBOL]	;@108FB
	cmp	ax, dx	;@108FF
	je	@@8	;@10901
	push	es	;@10903
	push	bx	;@10904
	call	COMPARE_SYMBOL_NAMES	;@10905
	pop	bx	;@10908
	pop	es	;@10909
	ja	@@6	;@1090A
	mov	cx, word ptr es:[XENT_AFTER]	;@1090C
	jcxz	@@5	;@10911
	pop	es	;@10913
	jmp	@@4	;@10914
@@5:	pop	ax	;@10916
	mov	word ptr es:[XENT_AFTER], bx	;@10917
	ret	;@1091C
@@6:	mov	cx, word ptr es:[XENT_BEFORE]	;@1091D
	jcxz	@@7	;@10922
	pop	es	;@10924
	jmp	@@4	;@10925
@@7:	pop	ax	;@10927
	mov	word ptr es:[XENT_BEFORE], bx	;@10928
	ret	;@1092D
@@8:	pop	ax	;@1092E
	mov	ax, bx	;@1092F
	mov	dx, 1	;@10931
	push	cs	;@10934
	call	FREE_BLOCK	;@10935
	ret	;@10938
@@9:	mov	word ptr ds:[XREF_TREE_ROOT], bx	;@10939
	ret	;@1093D
; LIST_SYMBOLS: the symbol table. The symbols (all but .TYPE, undefined symbols, registers and
; names beginning with a digit) are put in the cross-reference tree (NOTE_ALL_SYMBOL_NAMES) and
; taken out in name order into the sorted list (SORTED_SYMBOLS). Each gets its line in the "Symbol
; Name" table (SYMTAB_SYMBOL_LINE, which leaves out symbols by %CREFREF and %CREFUREF, and kinds
; with their own tables). Then, through SYMTAB_SECTIONS, come the "Macro Name", "Structure Name",
; "Record Name" and "Groups & Segments" tables, each with its heading only when it has a symbol.
LIST_SYMBOLS:	call	NOTE_ALL_SYMBOL_NAMES	;@1093E
	call	HEADING_SYMBOLS	;@10941
	call	SYMTAB_START	;@10944
	call	@@11	;@10947
	jcxz	@@2	;@1094A
	mov	word ptr ds:[SORTED_SYMBOLS], cx	;@1094C
	mov	word ptr ds:[SORTED_SYMBOLS_TAIL], cx	;@10950
	call	SYMTAB_SYMBOL_LINE	;@10954
@@1:	call	@@11	;@10957
	jcxz	@@2	;@1095A
	mov	es, word ptr ds:[SORTED_SYMBOLS_TAIL]	;@1095C
	mov	word ptr es:[XENT_SORTED], cx	;@10960
	mov	word ptr ds:[SORTED_SYMBOLS_TAIL], cx	;@10965
	call	SYMTAB_SYMBOL_LINE	;@10969
	jmp	@@1	;@1096C
@@2:	mov	word ptr ds:[SYMTAB_SECTION_PTR], SYMTAB_SECTIONS	;@1096E
@@3:	cmp	word ptr ds:[SYMTAB_SECTION_PTR], SYMTAB_SECTIONS_END	;@10974
	je	@@6	;@1097A
	mov	cx, word ptr ds:[SORTED_SYMBOLS]	;@1097C
	mov	byte ptr ds:[TABLE_HEADING_PENDING], 1	;@10980
@@4:	jcxz	@@10	;@10985
	mov	es, cx	;@10987
	push	es	;@10989
	mov	word ptr ds:[SYMTAB_ENTRY], cx	;@1098A
	mov	word ptr ds:[SORTED_SYMBOLS_TAIL], cx	;@1098E
	mov	ax, word ptr es:[XENT_SYMBOL]	;@10992
	mov	word ptr ds:[SYMTAB_SYMBOL], ax	;@10996
	call	far ptr FAR_SYMBOL_KIND	;@10999
	mov	word ptr ds:[SYMTAB_SYMBOL_INFO], di	;@1099E
	mov	byte ptr ds:[SYMTAB_SYMBOL_KIND], al	;@109A2
	test	al, 20h	;@109A5
	jne	@@5	;@109A7
	mov	bx, word ptr ds:[SYMTAB_SECTION_PTR]	;@109A9
	mov	ah, byte ptr [bx]	;@109AD
	and	al, 1Fh	;@109AF
	cmp	al, ah	;@109B1
	je	@@8	;@109B3
	cmp	ah, 6	;@109B5
	je	@@7	;@109B8
@@5:	pop	es	;@109BA
	mov	cx, word ptr es:[XENT_SORTED]	;@109BB
	jmp	@@4	;@109C0
@@6:	ret	;@109C2
@@7:	cmp	al, 5	;@109C3
	jne	@@5	;@109C5
@@8:	cmp	byte ptr ds:[TABLE_HEADING_PENDING], 0	;@109C7
	je	@@9	;@109CC
	mov	byte ptr ds:[TABLE_HEADING_PENDING], 0	;@109CE
	mov	bx, word ptr ds:[SYMTAB_SECTION_PTR]	;@109D3
	call	word ptr [bx+SSEC_HEADING]	;@109D7
	call	SYMTAB_START	;@109DA
@@9:	mov	bx, word ptr ds:[SYMTAB_SECTION_PTR]	;@109DD
	call	word ptr [bx+SSEC_LINE]	;@109E1
	jmp	@@5	;@109E4
@@10:	add	word ptr ds:[SYMTAB_SECTION_PTR], 6	;@109E6
	jmp	@@3	;@109EB
@@11:	mov	ax, word ptr ds:[XREF_TREE_PARENT]	;@109ED
	or	ax, ax	;@109F0
	je	@@15	;@109F2
	mov	es, ax	;@109F4
	mov	cx, word ptr es:[XENT_BEFORE]	;@109F6
	jcxz	@@15	;@109FB
@@12:	mov	dx, es	;@109FD
	mov	es, cx	;@109FF
	mov	cx, word ptr es:[XENT_BEFORE]	;@10A01
	jcxz	@@13	;@10A06
	jmp	@@12	;@10A08
@@13:	mov	bx, word ptr es:[XENT_AFTER]	;@10A0A
	mov	cx, es	;@10A0F
	mov	es, dx	;@10A11
	mov	word ptr es:[XENT_BEFORE], bx	;@10A13
	mov	word ptr ds:[XREF_TREE_PARENT], es	;@10A18
@@14:	mov	word ptr ds:[SYMTAB_ENTRY], cx	;@10A1C
	ret	;@10A20
@@15:	mov	cx, word ptr ds:[XREF_TREE_ROOT]	;@10A21
	jcxz	@@14	;@10A25
	mov	ax, cx	;@10A27
	mov	es, ax	;@10A29
	mov	cx, word ptr es:[XENT_BEFORE]	;@10A2B
	or	cx, cx	;@10A30
	jne	@@12	;@10A32
	mov	cx, ax	;@10A34
	mov	ax, word ptr es:[XENT_AFTER]	;@10A36
	mov	word ptr ds:[XREF_TREE_ROOT], ax	;@10A3A
	mov	word ptr ds:[XREF_TREE_PARENT], ax	;@10A3D
	jmp	@@14	;@10A40
; LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE: go on at SYMTAB_FINISH_LINE: a jump island placed after LIST_SYMBOLS.
LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE:	jmp	SYMTAB_FINISH_LINE	;@10A42
; SYMTAB_SEGMENT_LINE: the symbol table's line for a segment (kind 5) not in a group; for a group
; (kind 6),
; its heading line and then a line for each segment in it (SYMTAB_GROUP).
SYMTAB_SEGMENT_LINE:	mov	al, byte ptr ds:[SYMTAB_SYMBOL_KIND]	;@10A45
	and	al, 1Fh	;@10A48
	cmp	al, 6	;@10A4A
	je	@@1	;@10A4C
	mov	es, word ptr ds:[SYMTAB_SYMBOL]	;@10A4E
	call	far ptr FAR_SEGMENT_FIELDS	;@10A52
	or	bx, bx	;@10A57
	jne	@@2	;@10A59
	mov	es, word ptr ds:[SYMTAB_SYMBOL]	;@10A5B
	call	@@9	;@10A5F
	jmp	SYMTAB_FINISH_LINE	;@10A62
@@1:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@10A65
	mov	word ptr ds:[SYMTAB_GROUP], ax	;@10A68
	mov	bx, LIST_CODE_FIELD	;@10A6B
	mov	si, TXT_COMMON+9	;@10A6E
	call	PUT_HEADING	;@10A71
	call	SYMTAB_FINISH_LINE	;@10A74
	call	@@3	;@10A77
@@2:	ret	;@10A7A
@@3:	mov	cx, word ptr ds:[SORTED_SYMBOLS]	;@10A7B
@@4:	jcxz	@@8	;@10A7F
	mov	es, cx	;@10A81
	mov	word ptr ds:[SYMTAB_ENTRY], cx	;@10A83
	mov	ax, word ptr es:[XENT_SYMBOL]	;@10A87
	mov	word ptr ds:[SYMTAB_SYMBOL], ax	;@10A8B
	push	es	;@10A8E
	call	far ptr FAR_SYMBOL_KIND	;@10A8F
	pop	es	;@10A94
	test	al, 20h	;@10A95
	jne	@@5	;@10A97
	and	al, 1Fh	;@10A99
	cmp	al, 5	;@10A9B
	je	@@6	;@10A9D
@@5:	mov	cx, word ptr es:[XENT_SORTED]	;@10A9F
	jmp	@@4	;@10AA4
@@6:	push	es	;@10AA6
	mov	es, word ptr ds:[SYMTAB_SYMBOL]	;@10AA7
	call	far ptr FAR_SEGMENT_FIELDS	;@10AAB
	cmp	bx, word ptr ds:[SYMTAB_GROUP]	;@10AB0
	jne	@@7	;@10AB4
	mov	es, word ptr ds:[SYMTAB_SYMBOL]	;@10AB6
	mov	ax, 2	;@10ABA
	push	es	;@10ABD
	call	SYMTAB_NAME	;@10ABE
	pop	es	;@10AC1
	call	@@9	;@10AC2
	call	SYMTAB_XREF_FIELD	;@10AC5
@@7:	pop	es	;@10AC8
	jmp	@@5	;@10AC9
@@8:	ret	;@10ACB
@@9:	call	far ptr FAR_SEGMENT_LOCATION	;@10ACC
	mov	word ptr ds:[LIST_VALUE], ax	;@10AD1
	mov	word ptr ds:[LIST_VALUE+2], dx	;@10AD4
	call	far ptr FAR_SEGMENT_FIELDS	;@10AD8
	mov	word ptr ds:[SYMTAB_SEGMENT_ATTRS], cx	;@10ADD
	push	di	;@10AE1
	push	ax	;@10AE2
	mov	bx, LIST_CODE_FIELD	;@10AE3
	call	BUFFER_POINTER	;@10AE6
	test	word ptr ds:[SYMTAB_SEGMENT_ATTRS], 2	;@10AE9
	je	@@10	;@10AEF
	mov	si, PAGE_TEXT+21h	;@10AF1
	call	COPY_STRING	;@10AF4
	call	SYMTAB_HEX_VALUE	;@10AF7
	mov	si, TXT_PAGE+8	;@10AFA
	call	COPY_STRING	;@10AFD
	pop	cx	;@10B00
	pop	ax	;@10B01
	jcxz	@@13	;@10B02
	call	COPY_NAME_TO_LINE	;@10B04
	jmp	short @@13	;@10B07
@@10:	test	word ptr ds:[SYMTAB_SEGMENT_ATTRS], 1	;@10B09
	mov	si, PAGE_TEXT+17h	;@10B0F
	je	@@11	;@10B12
	mov	si, PAGE_TEXT+1Ch	;@10B14
@@11:	call	COPY_STRING	;@10B17
	call	SYMTAB_HEX_VALUE	;@10B1A
	mov	cl, 4	;@10B1D
	mov	si, word ptr ds:[SYMTAB_SEGMENT_ATTRS]	;@10B1F
	and	si, 0E0h	;@10B23
	push	si	;@10B27
	shr	si, cl	;@10B28
	add	si, SEGMENT_ALIGN_NAMES	;@10B2A
	mov	si, word ptr [si]	;@10B2E
	call	COPY_STRING	;@10B30
	pop	cx	;@10B33
	pop	ax	;@10B34
	jcxz	@@12	;@10B35
	mov	si, word ptr ds:[SYMTAB_SEGMENT_ATTRS]	;@10B37
	and	si, 1Ch	;@10B3B
	shr	si, 1	;@10B3E
	add	si, SEGMENT_ALIGN_NAMES+0Ch	;@10B40
	mov	si, word ptr [si]	;@10B44
	call	COPY_STRING	;@10B46
	pop	cx	;@10B49
	jcxz	@@13	;@10B4A
	call	COPY_NAME_TO_LINE	;@10B4C
	jmp	short @@13	;@10B4F
@@12:	pop	si	;@10B51
	mov	word ptr ds:[LIST_VALUE], ax	;@10B52
	mov	word ptr ds:[LIST_VALUE+2], cx	;@10B55
	call	SYMTAB_HEX_VALUE	;@10B59
@@13:	jmp	BUFFER_SET_LENGTH	;@10B5C
; SYMTAB_STRUCTURE_LINE, SYMTAB_RECORD_LINE, SYMTAB_SEGMENT_LINE: the symbol table's lines for a
; structure, a record, and a segment or group (the table at 3E6h, SYMTAB_SECTIONS: kind, heading, writer).
SYMTAB_STRUCTURE_LINE:	call	SYMTAB_FINISH_LINE	;@10B5F
	mov	es, word ptr ds:[SYMTAB_SYMBOL]	;@10B62
	mov	si, offset SYMTAB_VALUE_LINE_STUB	;@10B66
	call	far ptr FAR_FOR_EACH_STRUC_MEMBER	;@10B69
	ret	;@10B6E
; SYMTAB_VALUE_LINE: a structure member's line in the symbol table (for FAR_FOR_EACH_STRUC_MEMBER,
; through the stub at CODE0:82h). It writes the member ES's name indented one column, its type
; (BL), its offset DX:AX in hex and, for a Struct type, the name of the structure CX. Far.
SYMTAB_VALUE_LINE:	mov	word ptr ds:[LIST_VALUE], ax	;@10B6F
	mov	word ptr ds:[LIST_VALUE+2], dx	;@10B72
	mov	byte ptr ds:[SYMTAB_SYMBOL_KIND], bl	;@10B76
	mov	word ptr ds:[SYMTAB_SYMBOL_INFO], cx	;@10B7A
	mov	ax, 1	;@10B7E
	call	SYMTAB_NAME	;@10B81
	mov	bx, LIST_CODE_FIELD	;@10B84
	call	BUFFER_POINTER	;@10B87
	call	SYMTAB_TYPE_NAME	;@10B8A
	call	SYMTAB_HEX_VALUE	;@10B8D
	call	SYMTAB_STRUC_NAME	;@10B90
	call	BUFFER_ADVANCE	;@10B93
	call	SYMTAB_LINE_OUT	;@10B96
	retf	;@10B99
SYMTAB_RECORD_LINE:	call	SYMTAB_FINISH_LINE	;@10B9A
	mov	es, word ptr ds:[SYMTAB_SYMBOL]	;@10B9D
	mov	si, offset SYMTAB_FIELD_LINE_STUB	;@10BA1
	call	far ptr FAR_FOR_EACH_RECORD_FIELD	;@10BA4
	ret	;@10BA9
; SYMTAB_FIELD_LINE: a record field's line in the symbol table: its width and shift as hex.
SYMTAB_FIELD_LINE:	mov	word ptr ds:[LIST_VALUE], cx	;@10BAA
	mov	ax, 1	;@10BAE
	call	SYMTAB_NAME	;@10BB1
	mov	bx, LIST_CODE_FIELD	;@10BB4
	call	BUFFER_POINTER	;@10BB7
	mov	si, LIST_VALUE	;@10BBA
	mov	cx, 1	;@10BBD
	call	PUT_HEX	;@10BC0
	mov	al, 20h	;@10BC3
	mov	cx, 4	;@10BC5
	rep stosb	;@10BC8
	mov	cx, 1	;@10BCA
	mov	si, LIST_VALUE+1	;@10BCD
	call	PUT_HEX	;@10BD0
	call	BUFFER_ADVANCE	;@10BD3
	call	SYMTAB_LINE_OUT	;@10BD6
	retf	;@10BD9
; SYMTAB_SYMBOL_LINE: the "Symbol Name" table's line for the sorted list entry CX (ES = it), for
; LIST_SYMBOLS. It writes no line under %CREFUREF (LISTING_FLAGS 100h) when the entry has a
; chained entry after it ([ES:4]), nor under %CREFREF (200h) when it has none. For a label it
; writes its type, its segment, its location (or "---- Extern ") and a Struct type's name. For
; other kinds it writes the type and value columns through SYMTAB_VALUE_WRITERS, and writes no
; line for kinds without a writer (among them macros, structures, records, segments and groups,
; which have tables of their own, and structure members and record fields, listed under theirs).
; The line is then finished (SYMTAB_FINISH_LINE). (formerly XREF_WANTED).
SYMTAB_SYMBOL_LINE:	mov	es, cx	;@10BDA
	mov	ax, word ptr ds:[LISTING_FLAGS]	;@10BDC
	cmp	word ptr es:[XENT_NEXT], 0	;@10BDF
	je	@@1	;@10BE5
	test	ax, 100h	;@10BE7
	je	@@2	;@10BEA
	ret	;@10BEC
@@1:	test	ax, 200h	;@10BED
	jne	@@3	;@10BF0
@@2:	mov	ax, word ptr es:[XENT_SYMBOL]	;@10BF2
	mov	word ptr ds:[SYMTAB_SYMBOL], ax	;@10BF6
	call	far ptr FAR_SYMBOL_KIND	;@10BF9
	mov	byte ptr ds:[SYMTAB_SYMBOL_KIND], al	;@10BFE
	test	al, 20h	;@10C01
	jne	@@4	;@10C03
	and	al, 1Fh	;@10C05
	mov	ah, 0	;@10C07
	mov	si, SYMTAB_VALUE_WRITERS	;@10C09
	add	si, ax	;@10C0C
	add	si, ax	;@10C0E
	mov	bx, LIST_CODE_FIELD	;@10C10
	call	BUFFER_POINTER	;@10C13
	cmp	word ptr [si], 0	;@10C16
	je	@@3	;@10C19
	call	word ptr [si]	;@10C1B
	jmp	short SYMTAB_FINISH_LINE	;@10C1D
@@3:	ret	;@10C1F
@@4:	mov	word ptr ds:[SYMTAB_SYMBOL_INFO], di	;@10C20
	mov	es, word ptr ds:[SYMTAB_SYMBOL]	;@10C24
	call	far ptr FAR_LABEL_LOCATION	;@10C28
	mov	word ptr ds:[LIST_VALUE], ax	;@10C2D
	mov	word ptr ds:[LIST_VALUE+2], dx	;@10C30
	mov	word ptr ds:[SYMTAB_SYMBOL_SEGMENT], di	;@10C34
	mov	bx, LIST_CODE_FIELD	;@10C38
	call	BUFFER_POINTER	;@10C3B
	call	SYMTAB_TYPE_NAME	;@10C3E
	call	SYMTAB_SEGMENT	;@10C41
	test	byte ptr ds:[SYMTAB_SYMBOL_KIND], 10h	;@10C44
	je	@@5	;@10C49
	mov	si, TXT_COMMON+0CBh	;@10C4B
	call	COPY_STRING	;@10C4E
	jmp	short @@6	;@10C51
@@5:	call	SYMTAB_HEX_VALUE	;@10C53
@@6:	call	SYMTAB_STRUC_NAME	;@10C56
	call	BUFFER_ADVANCE	;@10C59
; SYMTAB_FINISH_LINE: finish a symbol-table line. It puts the name of the symbol SYMTAB_SYMBOL in
; the name column (SYMTAB_NAME_NO_INDENT) and, when the table has a cross-reference column
; (LISTING_FLAGS 800h), its cross-references there (SYMTAB_XREF_FIELD), then writes the line
; (SYMTAB_LINE_OUT).
SYMTAB_FINISH_LINE:	mov	es, word ptr ds:[SYMTAB_SYMBOL]	;@10C5C
	call	SYMTAB_NAME_NO_INDENT	;@10C60
; SYMTAB_XREF_FIELD: the line numbers of a symbol's cross-references, in the table's last column.
SYMTAB_XREF_FIELD:	test	word ptr ds:[LISTING_FLAGS], 800h	;@10C63
	je	@@4	;@10C69
	mov	bx, XREF_FIELD	;@10C6B
	call	BUFFER_POINTER	;@10C6E
@@1:	mov	ax, word ptr ds:[SYMTAB_ENTRY]	;@10C71
	or	ax, ax	;@10C74
	je	@@3	;@10C76
	mov	cx, di	;@10C78
	sub	cx, -2	;@10C7A
	cmp	cx, word ptr [bx+LFLD_SIZE]	;@10C7D
	ja	@@3	;@10C80
	push	es	;@10C82
	mov	es, ax	;@10C83
	mov	cx, word ptr es:[XENT_LIST_LINE]	;@10C85
	mov	ax, word ptr es:[XENT_NEXT]	;@10C8A
	mov	word ptr ds:[SYMTAB_ENTRY], ax	;@10C8E
	mov	al, byte ptr es:[XENT_FLAGS]	;@10C91
	pop	es	;@10C95
	test	al, 4	;@10C96
	jne	@@3	;@10C98
	test	al, 1	;@10C9A
	je	@@2	;@10C9C
	mov	al, 23h	;@10C9E
	stosb	;@10CA0
@@2:	inc	cx	;@10CA1
	call	PUT_DECIMAL	;@10CA2
	mov	ax, 2020h	;@10CA5
	stosw	;@10CA8
	jmp	@@1	;@10CA9
@@3:	call	BUFFER_SET_LENGTH	;@10CAB
@@4:	jmp	SYMTAB_LINE_OUT	;@10CAE
; SYMTAB_HEX_VALUE: the value at 3976h in hex (four or eight digits) and a blank.
SYMTAB_HEX_VALUE:	mov	si, LIST_VALUE	;@10CB1
	mov	cx, 2	;@10CB4
	cmp	word ptr ds:[LIST_VALUE+2], 0	;@10CB7
	je	@@1	;@10CBC
	add	cx, cx	;@10CBE
@@1:	call	PUT_HEX	;@10CC0
	mov	al, 20h	;@10CC3
	stosb	;@10CC5
	ret	;@10CC6
; SYMTAB_TYPE_NAME: the name of a symbol's type ([3996h]), from the table at 43Ah.
SYMTAB_TYPE_NAME:	mov	al, byte ptr ds:[SYMTAB_SYMBOL_KIND]	;@10CC7
	and	ax, 0Fh	;@10CCA
	mov	si, SYMTAB_TYPE_NAMES	;@10CCD
	add	si, ax	;@10CD0
	add	si, ax	;@10CD2
	mov	si, word ptr [si]	;@10CD4
	jmp	COPY_STRING	;@10CD6
; SYMTAB_STRUC_NAME: after a label's or structure member's type, when that type is Struct (type
; code 0Ah), the name of its structure (SYMTAB_SYMBOL_INFO); nothing for other types. (formerly
; SYMTAB_FIELD_RECORD).
SYMTAB_STRUC_NAME:	mov	al, byte ptr ds:[SYMTAB_SYMBOL_KIND]	;@10CD9
	and	al, 0Fh	;@10CDC
	cmp	al, 0Ah	;@10CDE
	je	@@1	;@10CE0
	ret	;@10CE2
@@1:	mov	cx, word ptr ds:[SYMTAB_SYMBOL_INFO]	;@10CE3
	jmp	short COPY_NAME_TO_LINE	;@10CE7
; SYMTAB_NAME_NO_INDENT: SYMTAB_NAME with no indent (AX = 0): the symbol ES's name at the start of
; the name column. (formerly SYMTAB_BLANK_NAME).
SYMTAB_NAME_NO_INDENT:	xor	ax, ax	;@10CE9
; SYMTAB_NAME: the symbol ES's name in the symbol table's name column (LIST_TEXT_FIELD), after AX
; blanks of indent. When its stored name text (FAR_SYMBOL_NAME_TEXT) is at another address than
; its name (FAR_SYMBOL_NAME), that text follows in parentheses.
SYMTAB_NAME:	push	es	;@10CEB
	push	ax	;@10CEC
	mov	bx, LIST_TEXT_FIELD	;@10CED
	call	BUFFER_POINTER	;@10CF0
	pop	cx	;@10CF3
	mov	al, 20h	;@10CF4
	rep stosb	;@10CF6
	mov	ax, es	;@10CF8
	pop	es	;@10CFA
	push	es	;@10CFB
	push	ax	;@10CFC
	push	di	;@10CFD
	call	far ptr FAR_SYMBOL_NAME	;@10CFE
	mov	si, di	;@10D03
	push	es	;@10D05
	pop	ds	;@10D06
	pop	di	;@10D07
	pop	es	;@10D08
	mov	bx, si	;@10D09
	mov	dx, ds	;@10D0B
	rep movsb	;@10D0D
	push	ss	;@10D0F
	pop	ds	;@10D10
	pop	ax	;@10D11
	push	di	;@10D12
	push	es	;@10D13
	mov	es, ax	;@10D14
	push	bx	;@10D16
	push	dx	;@10D17
	call	far ptr FAR_SYMBOL_NAME_TEXT	;@10D18
	pop	dx	;@10D1D
	pop	bx	;@10D1E
	mov	ax, es	;@10D1F
	cmp	ax, dx	;@10D21
	jne	@@1	;@10D23
	cmp	di, bx	;@10D25
	jne	@@1	;@10D27
	pop	es	;@10D29
	pop	di	;@10D2A
	jmp	short @@2	;@10D2B
@@1:	mov	si, di	;@10D2D
	mov	ds, ax	;@10D2F
	pop	es	;@10D31
	pop	di	;@10D32
	mov	ax, 2820h	;@10D33
	stosw	;@10D36
	rep movsb	;@10D37
	mov	al, 29h	;@10D39
	stosb	;@10D3B
	push	ss	;@10D3C
	pop	ds	;@10D3D
@@2:	mov	es, word ptr ds:[LIST_TEXT_FIELD+2]	;@10D3E
	jmp	BUFFER_SET_LENGTH	;@10D42
; COPY_NAME_TO_LINE: the name of the symbol CX copied to ES:DI (a listing line).
COPY_NAME_TO_LINE:	push	bx	;@10D45
	push	es	;@10D46
	push	di	;@10D47
	mov	es, cx	;@10D48
	call	far ptr FAR_SYMBOL_NAME	;@10D4A
	mov	si, di	;@10D4F
	push	es	;@10D51
	pop	ds	;@10D52
	pop	di	;@10D53
	pop	es	;@10D54
	rep movsb	;@10D55
	push	ss	;@10D57
	pop	ds	;@10D58
	pop	bx	;@10D59
	ret	;@10D5A
; SYMTAB_SEGMENT: a symbol's segment and ":", or "----:" when it has none.
SYMTAB_SEGMENT:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@10D5B
	mov	cx, word ptr ds:[SYMTAB_SYMBOL_SEGMENT]	;@10D5E
	jcxz	@@2	;@10D62
	cmp	ax, cx	;@10D64
	je	@@2	;@10D66
	call	COPY_NAME_TO_LINE	;@10D68
@@1:	mov	al, 3Ah	;@10D6B
	stosb	;@10D6D
	ret	;@10D6E
@@2:	mov	si, TXT_COMMON+0C6h	;@10D6F
	call	COPY_STRING	;@10D72
	jmp	@@1	;@10D75
; SYMTAB_NEAR, SYMTAB_ALIAS, SYMTAB_TEXT, SYMTAB_EXTERN, SYMTAB_NUMBER, SYMTAB_NUMBER_2: the
; type and value columns of a symbol-table line, by the symbol's kind: "Near" and its address,
; "Alias" and its target, "Text" and the text macro's text, "Abs ---- Extern", "Number" and
; its value.
SYMTAB_NEAR:	mov	es, word ptr ds:[SYMTAB_SYMBOL]	;@10D77
	call	far ptr FAR_LABEL_DEFINED_HERE	;@10D7B
	mov	word ptr ds:[LIST_VALUE], ax	;@10D80
	mov	word ptr ds:[LIST_VALUE+2], dx	;@10D83
	mov	word ptr ds:[SYMTAB_SYMBOL_SEGMENT], di	;@10D87
	mov	bx, LIST_CODE_FIELD	;@10D8B
	call	BUFFER_POINTER	;@10D8E
	mov	si, TXT_NEAR	;@10D91
	call	COPY_STRING	;@10D94
	call	SYMTAB_SEGMENT	;@10D97
	call	SYMTAB_HEX_VALUE	;@10D9A
	jmp	BUFFER_ADVANCE	;@10D9D
SYMTAB_ALIAS:	mov	si, TXT_COMMON+0E0h	;@10DA0
	call	COPY_STRING	;@10DA3
	call	BUFFER_ADVANCE	;@10DA6
	mov	es, word ptr ds:[SYMTAB_SYMBOL]	;@10DA9
	call	far ptr FAR_ALIAS_TARGET	;@10DAD
	mov	es, ax	;@10DB2
	call	far ptr FAR_SYMBOL_NAME	;@10DB4
	mov	si, di	;@10DB9
	mov	dx, es	;@10DBB
	mov	bx, LIST_CODE_FIELD	;@10DBD
	call	BUFFER_POINTER	;@10DC0
	push	ds	;@10DC3
	mov	ds, dx	;@10DC4
	rep movsb	;@10DC6
	pop	ds	;@10DC8
	jmp	BUFFER_ADVANCE	;@10DC9
SYMTAB_TEXT:	mov	si, TXT_COMMON+0D8h	;@10DCC
	call	COPY_STRING	;@10DCF
	call	BUFFER_ADVANCE	;@10DD2
	mov	es, word ptr ds:[SYMTAB_SYMBOL]	;@10DD5
	call	far ptr FAR_TEXT_MACRO_VALUE	;@10DD9
	push	cs	;@10DDE
	call	HANDLE_ADDRESS	;@10DDF
	mov	si, di	;@10DE2
	mov	dx, es	;@10DE4
	mov	bx, LIST_CODE_FIELD	;@10DE6
	call	BUFFER_POINTER	;@10DE9
	push	ds	;@10DEC
	mov	ds, dx	;@10DED
	rep movsb	;@10DEF
	pop	ds	;@10DF1
	mov	al, 20h	;@10DF2
	stosb	;@10DF4
	call	BUFFER_ADVANCE	;@10DF5
	ret	;@10DF8
SYMTAB_EXTERN:	mov	si, TXT_COMMON+0E8h	;@10DF9
	call	COPY_STRING	;@10DFC
	mov	si, TXT_COMMON+0CBh	;@10DFF
	call	COPY_STRING	;@10E02
	call	BUFFER_ADVANCE	;@10E05
	ret	;@10E08
SYMTAB_NUMBER:	mov	si, TXT_STRUCT+8	;@10E09
	call	COPY_STRING	;@10E0C
	call	BUFFER_ADVANCE	;@10E0F
	mov	es, word ptr ds:[SYMTAB_SYMBOL]	;@10E12
	call	far ptr FAR_SYMBOL_CURRENT_VALUE	;@10E16
	je	@@1	;@10E1B
	mov	es, ax	;@10E1D
	call	far ptr FAR_WRITE_OPERAND_TEXT	;@10E1F
	call	far ptr FAR_RESET_OPERANDS	;@10E24
@@1:	ret	;@10E29
; SYMTAB_NUMBER_2: "Number" and the equate's value (FAR_LOAD_EQUATE_VALUE) as the symbol-table
; line's
; type and value columns.
SYMTAB_NUMBER_2:	mov	si, TXT_STRUCT+8	;@10E2A
	call	COPY_STRING	;@10E2D
	call	BUFFER_ADVANCE	;@10E30
	mov	es, word ptr ds:[SYMTAB_SYMBOL]	;@10E33
	call	far ptr FAR_LOAD_EQUATE_VALUE	;@10E37
	mov	es, ax	;@10E3C
	call	far ptr FAR_WRITE_OPERAND_TEXT	;@10E3E
	call	far ptr FAR_RESET_OPERANDS	;@10E43
	ret	;@10E48
; PUT_HEADING: the heading text SI into the listing text buffer BX.
PUT_HEADING:	call	BUFFER_POINTER	;@10E49
	call	COPY_STRING	;@10E4C
	jmp	BUFFER_SET_LENGTH	;@10E4F
; HEADING_SYMBOLS, HEADING_CREF, HEADING_MACROS, HEADING_STRUCTURES, HEADING_RECORDS,
; HEADING_SEGMENTS: the column headings of each table of the listing's symbol table ("Symbol
; Name", "Macro Name", "Structure Name", "Record Name", "Groups & Segments"), each with the
; cross-reference column ("Cref (defined at #)").
HEADING_SYMBOLS:	mov	bx, LIST_TEXT_FIELD	;@10E52
	mov	si, TXT_COMMON+0Fh	;@10E55
	call	PUT_HEADING	;@10E58
	mov	bx, LIST_CODE_FIELD	;@10E5B
	mov	si, TXT_COMMON+53h	;@10E5E
	call	PUT_HEADING	;@10E61
HEADING_CREF:	mov	bx, XREF_FIELD	;@10E64
	mov	si, TXT_COMMON+97h	;@10E67
	call	PUT_HEADING	;@10E6A
	ret	;@10E6D
HEADING_MACROS:	mov	bx, LIST_TEXT_FIELD	;@10E6E
	mov	si, TXT_COMMON+1Bh	;@10E71
	call	PUT_HEADING	;@10E74
	jmp	HEADING_CREF	;@10E77
HEADING_STRUCTURES:	mov	bx, LIST_TEXT_FIELD	;@10E79
	mov	si, TXT_COMMON+38h	;@10E7C
	call	PUT_HEADING	;@10E7F
	mov	bx, LIST_CODE_FIELD	;@10E82
	mov	si, TXT_COMMON+60h	;@10E85
	call	PUT_HEADING	;@10E88
	jmp	HEADING_CREF	;@10E8B
HEADING_RECORDS:	mov	bx, LIST_TEXT_FIELD	;@10E8D
	mov	si, TXT_COMMON+47h	;@10E90
	call	PUT_HEADING	;@10E93
	mov	bx, LIST_CODE_FIELD	;@10E96
	mov	si, TXT_COMMON+6Dh	;@10E99
	call	PUT_HEADING	;@10E9C
	jmp	HEADING_CREF	;@10E9F
HEADING_SEGMENTS:	mov	bx, LIST_TEXT_FIELD	;@10EA1
	mov	si, TXT_COMMON+26h	;@10EA4
	call	PUT_HEADING	;@10EA7
	mov	bx, LIST_CODE_FIELD	;@10EAA
	mov	si, TXT_COMMON+79h	;@10EAD
	call	PUT_HEADING	;@10EB0
	jmp	HEADING_CREF	;@10EB3
; SYMTAB_LINE_OUT: write the symbol-table line built in the text and code buffers.
SYMTAB_LINE_OUT:	mov	ax, word ptr ds:[LIST_CODE_FIELD]	;@10EB5
	mov	word ptr ds:[LIST_CODE_FIELD+2], ax	;@10EB8
	mov	es, ax	;@10EBB
	mov	ax, 6	;@10EBD
	mov	word ptr es:[TBUF_START], ax	;@10EC0
	mov	si, offset SYMTAB_WRITE_LINE	;@10EC4
	call	LIST_LINE_OUT	;@10EC7
	mov	bx, LIST_TEXT_FIELD	;@10ECA
	call	BUFFER_CLEAR	;@10ECD
	mov	bx, LIST_CODE_FIELD	;@10ED0
	call	BUFFER_CLEAR	;@10ED3
	mov	bx, XREF_FIELD	;@10ED6
	call	BUFFER_CLEAR	;@10ED9
	ret	;@10EDC
; SYMTAB_WRITE_LINE, LIST_WRITE_FIELD_LINE: a symbol table line of three fields, or of one, written.
SYMTAB_WRITE_LINE:	call	FIELDS_WIDTH_ALL	;@10EDD
	call	LIST_ROOM	;@10EE0
	mov	bx, LIST_TEXT_FIELD	;@10EE3
	call	PUT_FIELD_PADDED	;@10EE6
	mov	bx, LIST_CODE_FIELD	;@10EE9
	call	PUT_FIELD_PADDED	;@10EEC
	mov	bx, XREF_FIELD	;@10EEF
	call	PUT_FIELD	;@10EF2
	call	TRIM_BLANKS	;@10EF5
	jmp	LIST_WRITE_LINE	;@10EF8
; SYMTAB_START: start a table of the symbol table. It starts a new page unless six more lines fit,
; writing the page heading when a page starts. Then it writes a blank line, the table's column
; headings (the name, type and, with cross-references, cross-reference fields set by the HEADING_
; routines) and a blank line, and clears those fields.
SYMTAB_START:	mov	es, word ptr ds:[LIST_OUT_POS+2]	;@10EFB
	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 1	;@10EFF
	je	@@1	;@10F04
	mov	ax, word ptr ds:[LIST_PAGE_LINES]	;@10F06
	add	ax, 6	;@10F09
	cmp	ax, word ptr ds:[LIST_PAGE_LENGTH]	;@10F0C
	jbe	@@1	;@10F10
	call	LIST_FORM_FEED	;@10F12
@@1:	call	LIST_NEW_PAGE	;@10F15
	xor	cx, cx	;@10F18
	call	LIST_ROOM	;@10F1A
	call	LIST_WRITE_LINE	;@10F1D
	call	FIELDS_WIDTH_TEXT	;@10F20
	call	LIST_ROOM	;@10F23
	mov	bx, LIST_TEXT_FIELD	;@10F26
	call	PUT_FIELD_PADDED	;@10F29
	mov	bx, LIST_CODE_FIELD	;@10F2C
	call	PUT_FIELD_PADDED	;@10F2F
	test	word ptr ds:[LISTING_FLAGS], 800h	;@10F32
	je	@@2	;@10F38
	mov	bx, XREF_FIELD	;@10F3A
	call	PUT_FIELD_PADDED	;@10F3D
@@2:	call	TRIM_BLANKS	;@10F40
	call	LIST_WRITE_LINE	;@10F43
	xor	cx, cx	;@10F46
	call	LIST_ROOM	;@10F48
	call	LIST_WRITE_LINE	;@10F4B
	add	word ptr ds:[LIST_PAGE_LINES], 3	;@10F4E
	mov	bx, XREF_FIELD	;@10F53
	call	BUFFER_CLEAR	;@10F56
	mov	bx, LIST_CODE_FIELD	;@10F59
	call	BUFFER_CLEAR	;@10F5C
	mov	bx, LIST_TEXT_FIELD	;@10F5F
	call	BUFFER_CLEAR	;@10F62
	ret	;@10F65
; LIST_RECORDED_ERRORS: the recorded errors written to the listing (REPORT_ERRORS, each line
; through LIST_MESSAGE_LINE: its message, and under /z its source line first; past the most errors
; allowed, message 56h and then only the records marked 4000h).
LIST_RECORDED_ERRORS:	mov	byte ptr ds:[TABLE_HEADING_PENDING], 0	;@10F66
	mov	si, offset LIST_MESSAGE_LINE	;@10F6B
	push	cs	;@10F6E
	call	REPORT_ERRORS	;@10F6F
	ret	;@10F72
; LIST_MESSAGE_LINE: the message BX expanded on a line of its own in the listing.
LIST_MESSAGE_LINE:	mov	byte ptr ds:[TABLE_HEADING_PENDING], 1	;@10F73
	mov	si, bx	;@10F78
	mov	bx, LIST_TEXT_FIELD	;@10F7A
	call	BUFFER_POINTER	;@10F7D
	push	es	;@10F80
	call	far ptr EXPAND_MESSAGE	;@10F81
	pop	es	;@10F86
	call	BUFFER_SET_LENGTH	;@10F87
	mov	si, offset LIST_WRITE_FIELD_LINE	;@10F8A
	call	LIST_LINE_OUT	;@10F8D
	mov	bx, LIST_TEXT_FIELD	;@10F90
	jmp	BUFFER_CLEAR	;@10F93
; LIST_WRITE_FIELD_LINE: a listing line of the one text field written: room for a page width
; (LIST_ROOM), the
; field put in, the line ended (LIST_WRITE_LINE).
LIST_WRITE_FIELD_LINE:	mov	cx, word ptr ds:[LIST_PAGE_WIDTH]	;@10F96
	call	LIST_ROOM	;@10F9A
	mov	bx, LIST_TEXT_FIELD	;@10F9D
	call	PUT_FIELD	;@10FA0
	jmp	LIST_WRITE_LINE	;@10FA3
; XREF_WRITE_RECORDS: all the cross-reference file's records. It writes a type 0 record with the
; module name SI, a type 2 record for each source file (XREF_SOURCE_RECORD), a type 3 record for
; each symbol in the sorted list that has cross-reference entries (XREF_WRITE_ENTRIES, which skips
; name-only nodes) and a type 1 end record, then writes out the buffer (XREF_FLUSH_LAST).
; (formerly XREF_FILE_RECORD).
XREF_WRITE_RECORDS:	mov	ax, ds	;@10FA6
	mov	es, ax	;@10FA8
	mov	di, si	;@10FAA
	mov	cx, 0FFFFh	;@10FAC
	xor	al, al	;@10FAF
	repne scasb	;@10FB1
	neg	cx	;@10FB3
	sub	cx, 2	;@10FB5
	mov	al, 0	;@10FB8
	call	XREF_BEGIN_RECORD	;@10FBA
	mov	al, cl	;@10FBD
	stosb	;@10FBF
	rep movsb	;@10FC0
	call	XREF_END_RECORD	;@10FC2
	mov	word ptr ds:[XREF_SOURCE_NUMBER], 1	;@10FC5
	mov	si, offset XREF_SOURCE_RECORD	;@10FCB
	mov	ax, cs	;@10FCE
	push	cs	;@10FD0
	call	FOR_EACH_SOURCE_FILE	;@10FD1
	call	XREF_WRITE_ENTRIES	;@10FD4
	mov	al, 1	;@10FD7
	call	XREF_BEGIN_RECORD	;@10FD9
	call	XREF_END_RECORD	;@10FDC
	call	XREF_FLUSH_LAST	;@10FDF
	ret	;@10FE2
; XREF_SOURCE_RECORD: a source file's record in the cross-reference file (its number noted).
XREF_SOURCE_RECORD:	mov	ax, word ptr ds:[XREF_SOURCE_NUMBER]	;@10FE3
	push	cs	;@10FE6
	call	SET_SOURCE_INDEX	;@10FE7
	mov	dx, es	;@10FEA
	push	cs	;@10FEC
	call	SOURCE_CONTEXT_NAME	;@10FED
	call	XREF_NAME_RECORD	;@10FF0
	inc	word ptr ds:[XREF_SOURCE_NUMBER]	;@10FF3
	retf	;@10FF7
; XREF_WRITE_ENTRIES: every symbol's cross-reference entries written.
XREF_WRITE_ENTRIES:	mov	ax, word ptr ds:[SORTED_SYMBOLS]	;@10FF8
@@1:	or	ax, ax	;@10FFB
	je	@@2	;@10FFD
	mov	es, ax	;@10FFF
	push	es	;@11001
	call	@@3	;@11002
	pop	es	;@11005
	mov	ax, word ptr es:[XENT_SORTED]	;@11006
	jmp	@@1	;@1100A
@@2:	ret	;@1100C
@@3:	mov	word ptr ds:[SYMTAB_ENTRY], ax	;@1100D
	test	byte ptr es:[XENT_FLAGS], 4	;@11010
	je	@@4	;@11016
	ret	;@11018
@@4:	push	word ptr es:[XENT_SYMBOL]	;@11019
	mov	al, 3	;@1101E
	call	XREF_BEGIN_RECORD	;@11020
	pop	ax	;@11023
	push	ax	;@11024
	push	es	;@11025
	push	di	;@11026
	call	far ptr FAR_SYMBOL_KIND	;@11027
	pop	di	;@1102C
	pop	es	;@1102D
	test	al, 80h	;@1102E
	jne	@@8	;@11030
	test	al, 20h	;@11032
	jne	@@6	;@11034
	and	al, 1Fh	;@11036
	cmp	al, 9	;@11038
	je	@@7	;@1103A
@@5:	xor	al, al	;@1103C
	jmp	short @@9	;@1103E
@@6:	test	al, 10h	;@11040
	je	@@5	;@11042
@@7:	mov	al, 40h	;@11044
	jmp	short @@9	;@11046
@@8:	mov	al, 80h	;@11048
@@9:	mov	byte ptr ds:[LIST_LINE_UNLISTED], al	;@1104A
	stosb	;@1104D
	mov	bx, es	;@1104E
	mov	si, di	;@11050
	pop	ax	;@11052
	mov	es, ax	;@11053
	call	far ptr FAR_SYMBOL_NAME_TEXT	;@11055
	xchg	si, di	;@1105A
	push	ds	;@1105C
	push	es	;@1105D
	pop	ds	;@1105E
	mov	es, bx	;@1105F
	mov	al, cl	;@11061
	stosb	;@11063
	rep movsb	;@11064
	pop	ds	;@11066
@@10:	mov	cx, word ptr ds:[SYMTAB_ENTRY]	;@11067
	jcxz	@@14	;@1106B
	push	ds	;@1106D
	mov	ds, cx	;@1106E
	xor	al, al	;@11070
	test	byte ptr ss:[LIST_LINE_UNLISTED], 40h	;@11072
	jne	@@11	;@11078
	mov	al, byte ptr ds:[XENT_FLAGS]	;@1107A
	and	al, 1	;@1107D
@@11:	stosb	;@1107F
	mov	ax, word ptr ds:[XENT_LINE]	;@11080
	mov	bx, word ptr ds:[XENT_LIST_LINE]	;@11083
	mov	dx, word ptr ds:[XENT_SOURCE]	;@11087
	pop	ds	;@1108B
	push	di	;@1108C
	push	cs	;@1108D
	call	SOURCE_FILE_LINE	;@1108E
	pop	di	;@11091
	xchg	ax, cx	;@11092
	mov	es, word ptr ds:[LIST_OUT_POS+2]	;@11093
	cmp	ax, 7Fh	;@11097
	ja	@@12	;@1109A
	stosb	;@1109C
	jmp	short @@13	;@1109D
@@12:	or	ah, 80h	;@1109F
	xchg	ah, al	;@110A2
	stosw	;@110A4
@@13:	mov	ax, cx	;@110A5
	inc	ax	;@110A7
	stosw	;@110A8
	mov	ax, bx	;@110A9
	inc	ax	;@110AB
	stosw	;@110AC
	push	es	;@110AD
	mov	es, word ptr ds:[SYMTAB_ENTRY]	;@110AE
	mov	cx, word ptr es:[XENT_NEXT]	;@110B2
	mov	word ptr ds:[SYMTAB_ENTRY], cx	;@110B7
	pop	es	;@110BB
	jcxz	@@14	;@110BC
	mov	ax, di	;@110BE
	sub	ax, word ptr ds:[XREF_RECORD_START]	;@110C0
	cmp	ax, 3FAh	;@110C4
	jb	@@10	;@110C7
	call	XREF_END_RECORD	;@110C9
	mov	es, word ptr ds:[SYMTAB_ENTRY]	;@110CC
	jmp	@@4	;@110D0
@@14:	call	XREF_END_RECORD	;@110D3
	ret	;@110D6
; XREF_END_RECORD, XREF_FLUSH, XREF_FLUSH_LAST, XREF_BEGIN_RECORD: the cross-reference file's
; records: one is closed with its length and started (type AL) in the buffer at [3962h]; the
; buffer is written to the file when nearly full and at the end.
XREF_END_RECORD:	push	bx	;@110D7
	mov	bx, word ptr ds:[XREF_RECORD_START]	;@110D8
	mov	ax, di	;@110DC
	sub	ax, 3	;@110DE
	sub	ax, bx	;@110E1
	mov	word ptr es:[bx+XREC_LENGTH], ax	;@110E3
	pop	bx	;@110E7
	mov	ax, word ptr ds:[LIST_BUFFER_BYTES]	;@110E8
	sub	ax, 404h	;@110EB
	cmp	di, ax	;@110EE
	ja	XREF_FLUSH	;@110F0
	mov	word ptr ds:[XREF_RECORD_START], di	;@110F2
	ret	;@110F6
XREF_FLUSH:	push	bx	;@110F7
	push	si	;@110F8
	push	dx	;@110F9
	xor	dx, dx	;@110FA
	mov	cx, di	;@110FC
	sub	cx, dx	;@110FE
	mov	ax, es	;@11100
	mov	bx, word ptr ds:[LIST_FILE_HANDLE]	;@11102
	push	cs	;@11106
	call	DOS_WRITE	;@11107
	pop	dx	;@1110A
	pop	si	;@1110B
	pop	bx	;@1110C
	jae	@@1	;@1110D
	jmp	FATAL_XREF_FILE_WRITE	;@1110F
@@1:	mov	word ptr ds:[XREF_RECORD_START], 0	;@11112
	ret	;@11118
XREF_FLUSH_LAST:	mov	di, word ptr ds:[XREF_RECORD_START]	;@11119
	mov	ax, di	;@1111D
	and	ax, ax	;@1111F
	je	@@1	;@11121
	mov	es, word ptr ds:[LIST_OUT_POS+2]	;@11123
	call	XREF_FLUSH	;@11127
@@1:	ret	;@1112A
; XREF_NAME_RECORD: a cross-reference record of type 2 with the zero-ended name at DI.
XREF_NAME_RECORD:	mov	si, di	;@1112B
	mov	cx, 0FFFFh	;@1112D
	xor	al, al	;@11130
	repne scasb	;@11132
	neg	cx	;@11134
	sub	cx, 2	;@11136
	mov	al, 2	;@11139
	push	ds	;@1113B
	push	es	;@1113C
	call	XREF_BEGIN_RECORD	;@1113D
	pop	ds	;@11140
	mov	al, cl	;@11141
	stosb	;@11143
	rep movsb	;@11144
	pop	ds	;@11146
	jmp	XREF_END_RECORD	;@11147
XREF_BEGIN_RECORD:	mov	es, word ptr ds:[LIST_OUT_POS+2]	;@11149
	mov	di, word ptr ds:[XREF_RECORD_START]	;@1114D
	stosb	;@11151
	add	di, 2	;@11152
	ret	;@11155
; SYMBOLS_INIT: clear the symbol tables' state before a source file is assembled (ASSEMBLE_INIT):
; the symbol and symbol data pools, the hash table, LEXER_FLAGS and the pointer type caches. It
; also keeps the significant name length (/mv) within 15..255 and sets SIGNIFICANT_NAME_END from
; it.
SYMBOLS_INIT:	xor	ax, ax	;@11156
	mov	word ptr ds:[SYMBOL_POOL_LEFT], ax	;@11158
	mov	word ptr ds:[SYMBOL_DATA_POOL_LEFT], ax	;@1115B
	mov	word ptr ds:[HASH_TABLE_SEG], ax	;@1115E
	mov	byte ptr ds:[LEXER_FLAGS], al	;@11161
	mov	bx, ax	;@11164
	mov	cx, 0Ah	;@11166
@@1:	mov	word ptr [bx+NEAR_PTR_TYPE_CACHE], ax	;@11169
	mov	word ptr [bx+FAR_PTR_TYPE_CACHE], ax	;@1116D
	mov	word ptr [bx+NEAR32_PTR_TYPE_CACHE], ax	;@11171
	mov	word ptr [bx+FAR32_PTR_TYPE_CACHE], ax	;@11175
	inc	bx	;@11179
	inc	bx	;@1117A
	loop	@@1	;@1117B
	mov	ax, word ptr ds:[SIGNIFICANT_LENGTH]	;@1117D
	cmp	ax, 0Fh	;@11180
	jae	@@2	;@11183
	mov	ax, 0Fh	;@11185
@@2:	cmp	ax, 100h	;@11188
	jb	@@3	;@1118B
	mov	ax, 0FFh	;@1118D
@@3:	mov	word ptr ds:[SIGNIFICANT_LENGTH], ax	;@11190
	add	ax, NAME_BUFFER	;@11193
	mov	word ptr ds:[SIGNIFICANT_NAME_END], ax	;@11196
	retf	;@11199
C0F9B	ends
	end
