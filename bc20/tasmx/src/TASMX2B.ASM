; TASMX2B.ASM: the rest of the program, SEG2 to SEG4: memory blocks, the listing and the
; cross-reference file, source files and error records, the object module and its records, and in
; SEG4 the command line, the messages and the program's start and end.
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286p
	locals
	include	DGROUP.INC
	include	CONST.INC
	include	ERRNUM.INC
; what this module gives the others
	public	HEAP_INIT, ALLOC_BLOCK, FREE_BLOCK, HANDLE_ADDRESS, ADDRESS_HANDLE, ALLOC_HANDLE
	public	FREE_HANDLE, SMALL_HANDLE_ADDRESS, SMALL_ADDRESS_HANDLE, LIST_TEXT, LIST_LOCATION
	public	UNLIST_LINE_ALWAYS, LIST_HEX_WITH_SUFFIX, LIST_RESERVED_BYTES, LIST_SEGMENT_PREFIX
	public	LIST_SIZE_PREFIX, LIST_REP_PREFIX, PUT_CODE_CHAR, LIST_CODE_TEXT, LIST_NUMBER
	public	LIST_DUP_COUNT, LIST_CLOSE_PAREN, FAR_XREF_NOTE_DEF, FAR_XREF_NOTE_USE, XREF_NOTE_NAME
	public	SYMTAB_VALUE_LINE, SYMTAB_FIELD_LINE, PUSH_SOURCE, QUEUE_TEXT_LINE, START_QUEUED_TEXT
	public	FAR_READ_CURRENT_LINE, FAR_READ_SOURCE_LINE, SOURCE_FILE_LINE, FAR_SET_SOURCE
	public	COMPARE_SOURCE_POSITIONS, ERROR_REPORT_FAR, NEW_OBJ_RECORD_FIELD, NEW_OBJ_STRUC_MEMBER
	public	NEW_OBJ_STRUC_TYPE, NEW_OBJ_UNION_TYPE, STREAM_NOTE_LINE, DEBUG_ENTRY_COMMENT
	public	DEBUG_ENTRY_STATIC_SYMBOL, DEBUG_ENTRY_STACK_SYMBOL, DEBUG_ENTRY_TYPE_NAME
	public	DEBUG_ENTRY_BEGIN_SCOPE, DEBUG_ENTRY_END_SCOPE, DEBUG_ENTRY_COMMENT_END
	public	STREAM_NOTE_QDEBUG_LINE, NEW_OBJ_DOSSEG, NEW_OBJ_INCLUDELIB, NEW_OBJ_DEPENDENCY
	public	NEW_OBJ_MODULE, NEW_OBJ_GROUP, NEW_OBJ_SEGMENT, NEW_OBJ_EXTERN, NEW_OBJ_COMM, NEW_OBJ_PUBLIC
	public	NEW_OBJ_PUBLIC_REF, NEW_OBJ_PUBLICDLL, NEW_OBJ_STATIC_SYMBOL, NEW_OBJ_STACK_SYMBOL
	public	NEW_OBJ_TYPE_NAME, NEW_OBJ_MODEND, SEGMENT_MOVE_TO, SEGMENT_ORG_ENTRY, NEW_DUP_ENTRY
	public	NEW_DATA_ENTRY, NEW_OBJ_ARRAY_TYPE, NEW_OBJ_NEAR_PTR_TYPE, NEW_OBJ_FAR_PTR_TYPE
	public	NEW_OBJ_NEAR32_PTR_TYPE, NEW_OBJ_FAR32_PTR_TYPE, NEW_TYPE_INDEXES, RESERVE_ENTRY
	public	STORE_DATA_BYTES, TRIM_PENDING_DATA, NOTE_DATA_FIXUP, GROUP_ADD_SEGMENT
	public	FAR_FREE_OBJ_CHILDREN, WRITE_OUT_LINE, HEADING_MACROS, HEADING_RECORDS, HEADING_SEGMENTS
	public	HEADING_STRUCTURES, LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE, STREAM_BEGIN_SCOPE, STREAM_COMMENT
	public	STREAM_COMMENT_END, STREAM_END_SCOPE, STREAM_LINE, STREAM_LINE_STEP, STREAM_STATIC_SYMBOL
	public	STREAM_STACK_SYMBOL, STREAM_TYPE_NAME, SYMTAB_ALIAS, SYMTAB_EXTERN, SYMTAB_NEAR
	public	SYMTAB_NUMBER, SYMTAB_EQUATE, SYMTAB_RECORD_LINE, SYMTAB_SEGMENT_LINE, SYMTAB_STRUCTURE_LINE
	public	SYMTAB_TEXT, ADD_INCLUDE_PATH, ALLOC_HASH_TABLE, BEGIN_SOURCE_FILE, CLOSE_ALL_SOURCES
	public	DOS_DELETE, DROP_PASS_ERRORS, END_MACRO_SOURCE, ERRORS_INIT, ERRORS_REWIND
	public	FAR_LIST_SOURCE_LINE, FAR_OBJ_FILE_DONE, FAR_SOURCE_DEPTH, FAR_XREF_NOTE_NOCREF
	public	FIND_INCLUDE, FLUSH_ALL_SEGMENTS, FLUSH_ALL_FIXUPS, FREE_HASH_TABLE, GET_DATE, GET_TIME
	public	HEAP_FREE_SPACE, INCLUDE_PATHS_INIT, LIST_CLOSE, LIST_DEPTH, LIST_INIT, LIST_LOCATION_RETF
	public	LIST_NEXT_SECTION, LIST_PAGE_BREAK, LIST_TABLES, OBJ_FREE_ALL, OBJ_FREE_POOL, OBJ_INIT
	public	OBJ_NEXT_PASS, RECLAIM_SOURCE_BLOCK, RECLAIM_SOURCE_POOL, RECLAIM_SYMBOL_POOLS
	public	REPORT_ERRORS_HERE, SET_BIN_WIDTH, SET_DEPTH_WIDTH, SET_LINUM_WIDTH, SET_PAGE_LENGTH
	public	SET_PAGE_WIDTH, SET_PCNT_WIDTH, SET_SUBTITLE, SET_TAB_SIZE, SET_TEXT_WIDTH
	public	SOURCE_CONTEXT_NAME, SOURCE_INIT, SYMBOLS_INIT, UNLIST_LINE, WRITE_OBJECT_MODULE
	public	WRITE_XREF_FILE, XREF_POOL_FORGET, XREF_POOL_FREE
; routines of the other modules
	extrn	FAR_HEAP_INIT:far, FAR_ASSEMBLE_INIT:far, FAR_ASSEMBLE:far, FAR_ADD_INCLUDE_PATH:far
	extrn	FAR_ASSEMBLE_LINE:far, FAR_ASSEMBLE_DONE:far, FAR_FREE_ALL_POOLS:far, FAR_SYMBOL_NAME:far
	extrn	FAR_SYMBOL_NAME_TEXT:far, FAR_SYMBOL_KIND:far, FAR_LABEL_LOCATION:far
	extrn	FAR_LABEL_DEFINED_HERE:far, FAR_SYMBOL_CURRENT_VALUE:far, FAR_LOAD_EQUATE_VALUE:far
	extrn	FAR_TEXT_MACRO_VALUE:far, FAR_ALIAS_TARGET:far, FAR_SEGMENT_FIELDS:far
	extrn	FAR_SEGMENT_LOCATION:far, FAR_FOR_EACH_STRUC_MEMBER:far, FAR_FOR_EACH_RECORD_FIELD:far
	extrn	FAR_FOR_EACH_SYMBOL:far, FAR_WRITE_OPERAND_TEXT:far, FAR_RESET_OPERANDS:far
	extrn	FAR_CHECK_OPEN_BLOCKS:far, FAR_NOTE_DEPENDENCY:far, FAR_SYMBOL_NAME_MESSAGE:far
	extrn	FAR_MUL_32_RESULT:far, FAR_MUL_32_RESULT_OBJ:far
	extrn	SYMTAB_VALUE_LINE_NEAR:near, SYMTAB_FIELD_LINE_NEAR:near, XREF_NOTE_NAME_NEAR:near
	extrn	RECLAIM_MEMORY:near, RETURN_CARRY_FAR:near
; the variables and tables of TASMX3.ASM this module uses
	extrn	ARG_DEFAULT_NAME:abs, ARG_DELIMITER:abs, ARG_POINTER:abs, ARG_SEPARATORS:abs
	extrn	ARG_TEXT_DEST:abs, ASSEMBLING_FILE_TEXT:abs, ASSEMBLY_ACTIVE:abs, ASSEMBLY_FAILED:abs
	extrn	ASSEMBLY_FATAL:abs, BANNER_FIELD:abs, BANNER_FIELD_BUFFER:abs, BANNER_FIELD_WIDTH:abs
	extrn	BANNER_TEXT:abs, BUFFERED_SOURCE_HEAD:abs, BUFFERED_SOURCE_TAIL:abs, BYTES_TEXT:abs
	extrn	BY_TEXT:abs, COLON_SPACE_TEXT:abs, COLON_TEXT:abs, COMDEF_DATA_TYPE:abs, COMDEF_LENGTH:abs
	extrn	COMMAND_LINE_TEXT:abs, COMMAND_TAIL_PTR:abs, COND_DEPTH:abs, COND_TRUE_LEVEL:abs
	extrn	CONSOLE_FLAGS:abs, COPYRIGHT_TEXT:abs, COUNTRY_INFO:abs, CRLF_TEXT:abs
	extrn	CURRENT_OPTION_SET:abs, DATA_OFFSET:abs, DATA_RECORD_SEGMENT:abs, DATA_RECORD_START:abs
	extrn	DATA_RUN_END:abs, DATA_RUN_START:abs, DATA_SEGMENT_INDEX:abs, DEBUG_STREAM_BLOCK:abs
	extrn	DEBUG_STREAM_DATA:abs, DEBUG_STREAM_HANDLERS:abs, DEFAULT_LIST_NAME:abs
	extrn	DELETE_OBJECT_FILE:abs, DEPTH_FIELD:abs, DEPTH_FIELD_GAP:abs, DEPTH_FIELD_WIDTH:abs
	extrn	EMPTY_TEXT:abs, ENVIRONMENT_SEGMENT:abs, EQU_CLOSE_TEXT:abs, EQU_EMPTY_TEXT:abs
	extrn	EQU_OPEN_TEXT:abs, ERRORS_TEXT:abs, ERRORS_TO_REPORT:abs, ERROR_LINE:abs
	extrn	ERROR_LIST_HEAD:abs, ERROR_LIST_TAIL:abs, ERROR_MERGE_POS:abs, ERROR_MESSAGES:abs
	extrn	ERROR_MESSAGES_TEXT:abs, ERROR_PREFIX:abs, ERROR_PRINT_ROUTINE:abs, ERROR_SUMMARY_WIDTH:abs
	extrn	EXIT_CODE:abs, EXPR_STACK_LIMIT:abs, EXTERNAL_INDEX_COUNT:abs, EXT_ASM:abs, EXT_LST:abs
	extrn	EXT_OBJ:abs, EXT_XRF:abs, FAR32_PTR_TYPE_CACHE:abs, FAR_PTR_TYPE_CACHE:abs
	extrn	FATAL_ERRORS_TEXT:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs, FATAL_MESSAGE_TABLE:abs
	extrn	FATAL_PREFIX:abs, FILES_ASSEMBLED:abs, FILES_ASSEMBLED_TEXT:abs, FILE_ERROR_COUNT:abs
	extrn	FILE_WARNING_COUNT:abs, FIND_DATA:abs, FIRST_OPTION_SET:abs, FIXUP_MARK_SUFFIXES:abs
	extrn	FOUND_NAME:abs, GROUP_INDEX_COUNT:abs, HASH_SLOTS_LEFT:abs, HASH_SLOT_MASK:abs
	extrn	HASH_TABLE_PARAS:abs, HASH_TABLE_SEG:abs, HASH_TABLE_SLOTS:abs, HEAP_FREE_CHAIN:abs
	extrn	HEAP_SEGMENTS:abs, HEAP_SEGMENT_COUNT:abs, H_BYTES_TEXT:abs, INCLUDE_FILE_PATH:abs
	extrn	INCLUDE_FIND_DATA:abs, INCLUDE_NAME_PART:abs, INCLUDE_PATH_HEAD:abs, INCLUDE_PATH_TAIL:abs
	extrn	KB_TEXT:abs, KIND_ITEM_WRITTEN:abs, KW_DOT_TYPE:abs, LAYOUT_ERROR_SUMMARY:abs
	extrn	LAYOUT_PAGE_HEADINGS:abs, LAYOUT_SOURCE_LINE:abs, LAYOUT_SYMBOL_TABLE:abs
	extrn	LAYOUT_SYMTAB_PLAIN:abs, LAYOUT_SYMTAB_XREF:abs, LEXER_FLAGS:abs, LIDATA_BLOCK_HEADER:abs
	extrn	LIDATA_LEAF_HEADER:abs, LIDATA_RECORD_OPEN:abs, LINES_RECORD_OPEN:abs, LINE_BUFFER:abs
	extrn	LINE_GROUP:abs, LINE_NUMBER:abs, LINE_OFFSET:abs, LINE_SEGMENT:abs, LINE_SOURCE:abs
	extrn	LINE_SOURCE_FILE:abs, LINE_STATUS_FLAGS:abs, LINNUM_GROUP_INDEX:abs, LINUM_FIELD:abs
	extrn	LISTING_FILE_COUNT:abs, LISTING_FLAGS:abs, LIST_AT_PAGE_TOP:abs, LIST_BANNER_PTR:abs
	extrn	LIST_BUFFER_BYTES:abs, LIST_BUFFER_PARAS:abs, LIST_CODE_FIELD:abs, LIST_ERROR_FIELD:abs
	extrn	LIST_FILE_HANDLE:abs, LIST_FILE_NAME:abs, LIST_LINE_CONTINUES:abs, LIST_LINE_NUMBER:abs
	extrn	LIST_LINE_START:abs, LIST_LINE_UNLISTED:abs, LIST_OFFSET_FIELD_WIDTH:abs, LIST_OUT_POS:abs
	extrn	LIST_PAGE_LENGTH:abs, LIST_PAGE_LINES:abs, LIST_PAGE_NUMBER:abs, LIST_PAGE_WIDTH:abs
	extrn	LIST_SECTION_NUMBER:abs, LIST_SOURCE_FIELD_WIDTH:abs, LIST_SOURCE_NAME_PTR:abs
	extrn	LIST_TAB_SIZE:abs, LIST_TEXT_FIELD:abs, LIST_VALUE:abs, LNAMES_INDEX_COUNT:abs
	extrn	MAX_PASSES:abs, MAX_RECORDED_ERRORS:abs, MAX_RECORDED_MESSAGES:abs, MESSAGES_TO_REPORT:abs
	extrn	MESSAGE_FRAGMENTS:abs, MODE_FLAGS:abs, MODULE_NAME:abs, MSG_ERROR_OCCURRED:abs
	extrn	MSG_FATAL_OUT_OF_MEMORY:abs, NAME_BUFFER:abs, NAME_END_CHARS:abs, NEAR32_PTR_TYPE_CACHE:abs
	extrn	NEAR_PTR_TYPE_CACHE:abs, NEXT_LISTED_ERROR:abs, NEXT_SOURCE:abs, NEXT_TYPE_INDEX:abs
	extrn	NONE_TEXT:abs, NOWARN_TEXT:abs, NUL_NAME:abs, NUL_TEXT:abs, NUMBER_BUFFER:abs
	extrn	OBJECT_FILE_NAME:abs, OBJ_BUFFER_SIZE:abs, OBJ_BUFFER_USED:abs, OBJ_DATA_BLOCK:abs
	extrn	OBJ_FILE_HANDLE:abs, OBJ_ITEM_HEAD:abs, OBJ_ITEM_TAIL:abs, OBJ_POOL_LEFT:abs
	extrn	OBJ_POOL_SEG:abs, OMF_RECORD_32BIT:abs, OPEN_FILES_LEFT:abs, OPEN_FILE_HEAD:abs
	extrn	OPEN_FILE_TAIL:abs, OPTION_BLOCK_END:abs, OPTION_BLOCK_LIMIT:abs, OPTION_FLAGS:abs
	extrn	OPTION_SWITCH_TEXT:abs, PAGE_TEXT:abs, PAGE_TITLE:abs, PASSES_LEFT:abs, PASSES_TEXT:abs
	extrn	PASS_FLAGS:abs, PCNT_FIELD:abs, PCNT_FIELD_GAP:abs, PCNT_FIELD_WIDTH:abs
	extrn	PEEKED_ARG_CHAR:abs, PENDING_RECORD_END:abs, PENDING_RECORD_KEY:abs, PENDING_RECORD_TYPE:abs
	extrn	PREDEFINED_TYPE_RECORDS:abs, PROGRAM_PATH_OFFSET:abs, PSP_SEGMENT:abs, QDEBUG_MODULE_SET:abs
	extrn	READING_CONFIG_FILE:abs, READ_SOURCE_SEGMENT:abs, RECORDED_ERROR_COUNT:abs
	extrn	RECORDED_MESSAGE_COUNT:abs, REMAINING_MEMORY_TEXT:abs, RESPONSE_BUFFER_END:abs
	extrn	RESPONSE_HANDLE:abs, RESPONSE_STACK:abs, RESPONSE_STACK_END:abs, RESPONSE_STACK_TOP:abs
	extrn	SEGDEF_CLASS_INDEX:abs, SEGDEF_NAME_INDEX:abs, SEGDEF_SIZE_LOW:abs, SEGMENT_ALIGN_NAMES:abs
	extrn	SEGMENT_COMBINE_TEXTS:abs, SEGMENT_INDEX_COUNT:abs, SIGNIFICANT_LENGTH:abs
	extrn	SIGNIFICANT_NAME_END:abs, SMALL_HEAP_FREE_CHAIN:abs, SMALL_HEAP_SEGMENTS:abs
	extrn	SMALL_HEAP_SEGMENT_COUNT:abs, SORTED_SEGMENT_HEAD:abs, SORTED_SEGMENT_TAIL:abs
	extrn	SORTED_SYMBOLS:abs, SORTED_SYMBOLS_TAIL:abs, SOURCE_FIELD:abs, SOURCE_FIELD_BUFFER:abs
	extrn	SOURCE_FIELD_WIDTH:abs, SOURCE_FILE_CALLBACK:abs, SOURCE_FILE_COUNT:abs
	extrn	SOURCE_FILE_INDEX_COUNT:abs, SOURCE_FILE_NAME:abs, SOURCE_LINE_NUMBER:abs
	extrn	SOURCE_LIST_HEAD:abs, SOURCE_LIST_TAIL:abs, SOURCE_NAME_PTR:abs, SOURCE_PARAS_LEFT:abs
	extrn	SOURCE_POOL_LEFT:abs, SOURCE_POOL_SEG:abs, SOURCE_READ_SIZE:abs, SOURCE_STATE:abs
	extrn	SPARE_FILE_HANDLES:abs, STACK_TOP:abs, STAR_NAME:abs, STAR_XRF_NAME:abs, SUBTITLE_FIELD:abs
	extrn	SUBTITLE_FIELD_WIDTH:abs, SWITCH_CHAR:abs, SYMBOL_DATA_POOL_LEFT:abs
	extrn	SYMBOL_DATA_POOL_NEXT:abs, SYMBOL_POOL_LEFT:abs, SYMBOL_POOL_NEXT:abs, SYMTAB_ENTRY:abs
	extrn	SYMTAB_GROUP:abs, SYMTAB_SECTIONS:abs, SYMTAB_SECTION_PTR:abs, SYMTAB_SEGMENT_ATTRS:abs
	extrn	SYMTAB_SYMBOL:abs, SYMTAB_SYMBOL_INFO:abs, SYMTAB_SYMBOL_KIND:abs, SYMTAB_SYMBOL_SEGMENT:abs
	extrn	SYMTAB_TYPE_NAMES:abs, SYMTAB_VALUE_WRITERS:abs, TABLE_HEADING_PENDING:abs, TEXT_BUFFER:abs
	extrn	TEXT_QUEUE_PTR:abs, TEXT_QUEUE_SEG:abs, THEADR_TEXT_PTR:abs, TITLE_FIELD:abs
	extrn	TITLE_FIELD_WIDTH:abs, TITLE_LENGTH:abs, TOKEN_TABLE:abs, TOTAL_ERRORS:abs
	extrn	TOTAL_FATAL_ERRORS:abs, TOTAL_WARNINGS:abs, TO_TEXT:abs, TRANSLATOR_TEXT:abs, TXT_16:abs
	extrn	TXT_32:abs, TXT_ABS:abs, TXT_ALIAS:abs, TXT_BIT_SIZE_ALIGN_COMBINE:abs, TXT_BLANK:abs
	extrn	TXT_CREF_DEFINED_AT:abs, TXT_DASHES:abs, TXT_ERROR_SUMMARY:abs, TXT_EXTERN:abs
	extrn	TXT_GROUP:abs, TXT_GROUPS_SEGMENTS:abs, TXT_MACRO_NAME:abs, TXT_NEAR:abs, TXT_NUMBER:abs
	extrn	TXT_RECORD_NAME:abs, TXT_STRUCTURE_NAME:abs, TXT_SYMBOL_NAME:abs, TXT_SYMBOL_TABLE:abs
	extrn	TXT_TEXT:abs, TXT_TYPE_OFFSET:abs, TXT_TYPE_VALUE:abs, TXT_VIRT:abs, TXT_WIDTH_SHIFT:abs
	extrn	USED_386:abs, WARNINGS_TEXT:abs, WARNING_MESSAGES_TEXT:abs, WARNING_PREFIX:abs
	extrn	WARN_CLASS_END:abs, WARN_CLASS_ICG:abs, WARN_CLASS_PRO:abs, WARN_CLASS_TEXT:abs
	extrn	WARN_TEXT:abs, XREF_FIELD:abs, XREF_FIELD_WIDTH:abs, XREF_FILE_NAME:abs, XREF_POOL_LEFT:abs
	extrn	XREF_POOL_NEXT:abs, XREF_RECORD_START:abs, XREF_SOURCE_NUMBER:abs, XREF_TREE_PARENT:abs
	extrn	XREF_TREE_ROOT:abs
SEG2	segment para public 'CODE'
	assume	cs:SEG2

; FAR_REPORT_ERRORS: a far entry reporting the recorded errors (to the screen).
FAR_REPORT_ERRORS:	mov	si, offset PRINT_MESSAGE_LINE_NEAR
	mov	word ptr ds:[FATAL_EXIT_SP], sp
	push	cs
	call	REPORT_ERRORS
	clc
	retf
PRINT_MESSAGE_LINE_NEAR	label	near	; a near stub calling PRINT_MESSAGE_LINE (FAR_REPORT_ERRORS's routine SI)
	call	far ptr PRINT_MESSAGE_LINE
	ret
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)
; HEAP_INIT: the heap started: HEAP_SEGMENTS and SMALL_HEAP_SEGMENTS cleared; a 0FFFh-paragraph
; block as HEAP_SEGMENTS entry 1 (one free block, handle 1000h) and a 64K block as small entry 0
; (one free block at offset 4, small handle 1).
HEAP_INIT:	push	ds
	pop	es
	xor	ax, ax
	mov	di, HEAP_SEGMENTS
	mov	cx, 10h
	rep stosw
	mov	di, SMALL_HEAP_SEGMENTS
	mov	cx, 4
	rep stosw
	mov	ax, 0FFFh
	push	cs
	call	DOS_ALLOC_SEGMENT
	mov	word ptr ds:[HEAP_SEGMENTS], 0
	mov	word ptr ds:[HEAP_SEGMENTS+2], ax
	mov	word ptr ds:[HEAP_SEGMENT_COUNT], 2
	mov	word ptr ds:[HEAP_FREE_CHAIN], 1000h
	mov	es, ax
	mov	word ptr es:[0], 0
	mov	word ptr es:[2], 0FFFh
	mov	ax, 1000h
	push	cs
	call	DOS_ALLOC_SEGMENT
	mov	word ptr ds:[SMALL_HEAP_SEGMENTS], ax
	mov	es, ax
	mov	ax, 1
	mov	word ptr ds:[SMALL_HEAP_SEGMENT_COUNT], ax
	mov	word ptr ds:[SMALL_HEAP_FREE_CHAIN], ax
	mov	word ptr es:[4], 0
	mov	word ptr es:[6], 3FFFh
	retf
; FREE_HEAP_SEGMENTS: give back the heap's blocks (HEAP_SEGMENTS 1 up) and the small block heap's,
; each through DOS_FREE_SEGMENT.
FREE_HEAP_SEGMENTS:	mov	si, HEAP_SEGMENTS+2
	mov	cx, word ptr ds:[HEAP_SEGMENT_COUNT]
	dec	cx
	call	@@1
	mov	si, SMALL_HEAP_SEGMENTS
	mov	cx, word ptr ds:[SMALL_HEAP_SEGMENT_COUNT]
	call	@@1
; FAR_NULL_RETF: FREE_HEAP_SEGMENTS's far return. Nothing refers to the name here: TASM's main calls
; a lone RETF of this name where TASMX's calls FREE_HEAP_SEGMENTS.
FAR_NULL_RETF	label	near
	retf
@@1:	lodsw
	push	cs
	call	DOS_FREE_SEGMENT
	cld
	loop	@@1
	ret
; HEAP_FREE_SPACE: AX = the heap's free paragraphs: 1000h for each HEAP_SEGMENTS entry not yet
; allocated, plus the sizes of the free blocks on [HEAP_FREE_CHAIN].
HEAP_FREE_SPACE:	mov	cx, 10h
	sub	cx, word ptr ds:[HEAP_SEGMENT_COUNT]
	shl	cx, 0Ch
	mov	ax, word ptr ds:[HEAP_FREE_CHAIN]
@@1:	and	ax, ax
	je	@@2
	push	cs
	call	HANDLE_ADDRESS
	add	cx, word ptr es:[bp+2]
	mov	ax, word ptr es:[bp]
	jmp	@@1
@@2:	mov	ax, cx
	retf
; DOS_ALLOC_SEGMENT: AX = a selector to AX paragraphs of new memory (INT 21h function 48h); when
; there is none, the fatal error 1 ("Out of memory") back at [FATAL_EXIT_SP].
DOS_ALLOC_SEGMENT:	push	bx
@@1:	push	ax
	mov	bx, ax
	mov	ax, FN_ALLOC*256
	int	21h
	cld
	jb	@@2
	pop	bx
	pop	bx
	retf
@@2:	push	cx
	push	dx
	push	es
	push	si
	push	di
	call	far ptr RETURN_CARRY_FAR
	pop	di
	pop	si
	pop	es
	pop	dx
	pop	cx
	pop	ax
	jae	@@1
	mov	byte ptr ds:[FATAL_ERROR_CODE], 1
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
; DOS_FREE_SEGMENT: give back the memory at the selector AX (INT 21h function 49h); ES = AX.
DOS_FREE_SEGMENT:	mov	es, ax
	mov	ax, FN_FREE*256
	int	21h
	retf
; DOS_RESIZE_SEGMENT: the memory at the selector AX resized to CX paragraphs (INT 21h function 4Ah);
; ES = AX, carry when it fails.
DOS_RESIZE_SEGMENT:	push	bx
	push	ax
	mov	es, ax
	mov	bx, cx
	mov	ah, FN_SETBLOCK
	int	21h
	pop	ax
	pop	bx
	retf
; DOS_LARGEST_BLOCK: AX = the largest memory DOS can allocate, in paragraphs (INT 21h function 48h
; for 0FFFFh paragraphs).
DOS_LARGEST_BLOCK:	mov	ax, FN_ALLOC*256
	mov	bx, 0FFFFh
	int	21h
	cld
	mov	ax, bx
	retf
; LARGEST_FREE_BLOCK: AX = the largest heap block ALLOC_BLOCK can give, in paragraphs: 1000h while a
; HEAP_SEGMENTS entry is unused, else the largest free block's size.
LARGEST_FREE_BLOCK:	cmp	word ptr ds:[HEAP_SEGMENT_COUNT], 10h
	jne	@@4
	xor	cx, cx
	mov	ax, word ptr ds:[HEAP_FREE_CHAIN]
@@1:	and	ax, ax
	je	@@3
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+2]
	cmp	cx, ax
	jae	@@2
	mov	cx, ax
@@2:	mov	ax, word ptr es:[bp+FBLK_NEXT]
	jmp	@@1
@@3:	mov	ax, cx
	retf
@@4:	mov	ax, 1000h
	retf
; ALLOC_BLOCK: a heap block, first fit on AX paragraphs (the least wanted): from the first block on
; [HEAP_FREE_CHAIN] of at least AX paragraphs it takes CX paragraphs (the size wanted) from its top,
; or only AX when that block is smaller than CX (the whole block when it is exactly AX or CX). It
; returns AX = the block's handle and CX = the paragraphs given. When none fits, a new
; 0FFFh-paragraph block is added (HEAP_SEGMENTS entries 1 to 15: 15 at most, HEAP_INIT's included)
; and the search repeated, then RECLAIM_MEMORY, then fatal error 1 (out of memory) back at
; [FATAL_EXIT_SP].
ALLOC_BLOCK:	push	bx
	push	dx
	push	si
	push	bp
	push	es
	push	ds
@@1:	mov	bx, HEAP_FREE_CHAIN
@@2:	mov	dx, word ptr [bx]
	and	dx, dx
	je	@@3
	mov	si, dx
	rol	si, 4
	mov	bp, si
	and	bp, -10h
	and	si, 0Fh
	shl	si, 1
	mov	si, word ptr ss:[si+HEAP_SEGMENTS]
	mov	es, si
	cmp	word ptr es:[bp+FBLK_PARAS], ax
	je	@@5
	jae	@@7
	mov	ds, si
	mov	bx, bp
	jmp	@@2
@@3:	mov	si, word ptr ss:[HEAP_SEGMENT_COUNT]
	cmp	si, 10h
	je	@@4
	mov	dx, ds
	pop	ds
	push	ax
	mov	ax, 0FFFh
	push	cs
	call	DOS_ALLOC_SEGMENT
	push	es
	mov	es, ax
	mov	word ptr es:[0], 0
	mov	word ptr es:[2], 0FFFh
	mov	es, dx
	mov	word ptr es:[bx], si
	ror	word ptr es:[bx], 4
	pop	es
	shl	si, 1
	mov	word ptr [si+HEAP_SEGMENTS], ax
	inc	word ptr ds:[HEAP_SEGMENT_COUNT]
	pop	ax
	push	ds
	jmp	@@1
@@4:	pop	ds
	push	ds
	call	far ptr RECLAIM_MEMORY
	jae	@@1
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	mov	byte ptr ds:[FATAL_ERROR_CODE], 1
	stc
	retf
@@5:	mov	cx, ax
@@6:	mov	ax, word ptr es:[bp]
	mov	word ptr [bx], ax
	mov	ax, dx
	jmp	short @@9
@@7:	cmp	word ptr es:[bp+2], cx
	je	@@6
	jae	@@8
	mov	cx, ax
@@8:	sub	word ptr es:[bp+2], cx
	mov	ax, dx
	add	ax, word ptr es:[bp+2]
@@9:	pop	ds
	pop	es
	pop	bp
	pop	si
	pop	dx
	pop	bx
	retf
; FREE_BLOCK: the heap block of handle AX, DX paragraphs, put back on [HEAP_FREE_CHAIN] in handle
; order, joined to the free blocks either side of it in the same selector's block.
FREE_BLOCK:	pusha
	push	es
	push	ds
	add	dx, ax
	mov	bx, HEAP_FREE_CHAIN
@@1:	mov	cx, word ptr [bx]
@@2:	mov	di, cx
	jcxz	@@5
	mov	si, cx
	rol	si, 4
	mov	bp, si
	and	bp, -10h
	and	si, 0Fh
	shl	si, 1
	mov	si, word ptr ss:[si+HEAP_SEGMENTS]
	mov	es, si
	cmp	dx, cx
	jb	@@5
	je	@@4
	add	cx, word ptr es:[bp+2]
	cmp	cx, ax
	je	@@3
	mov	cx, es
	mov	ds, cx
	mov	bx, bp
	jmp	@@1
@@3:	xor	ch, ah
	and	ch, 0F0h
	jne	@@5
	mov	ax, di
	mov	cx, word ptr es:[bp]
	mov	word ptr [bx], cx
	jmp	@@2
@@4:	xor	ch, dh
	and	ch, 0F0h
	jne	@@5
	add	dx, word ptr es:[bp+HFREE_SIZE]
	mov	cx, word ptr es:[bp]
	mov	word ptr [bx], cx
	jmp	@@2
@@5:	mov	word ptr [bx], ax
	sub	dx, ax
	mov	si, ax
	rol	si, 4
	mov	bp, si
	and	bp, -10h
	and	si, 0Fh
	shl	si, 1
	mov	si, word ptr ss:[si+HEAP_SEGMENTS]
	mov	es, si
	mov	word ptr es:[bp+HFREE_SIZE], dx
	mov	word ptr es:[bp], di
	pop	ds
	pop	es
	popa
	retf
; HANDLE_ADDRESS: ES:BP = the address of the handle AX: the handle rotated left 4, its low 4 bits
; pick the selector from HEAP_SEGMENTS, the rest is the offset (the handle's low 12 bits times 16).
HANDLE_ADDRESS:	push	bx
	mov	bx, ax
	rol	bx, 4
	mov	bp, bx
	and	bp, -10h
	and	bx, 0Fh
	shl	bx, 1
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]
	pop	bx
	retf
; ADDRESS_HANDLE: AX = the handle of the address ES:BP (BP a paragraph boundary): ES's place in
; HEAP_SEGMENTS in the top 4 bits, BP / 16 in the low 12.
ADDRESS_HANDLE:	push	bx
	push	cx
	xor	cx, cx
	mov	bx, HEAP_SEGMENTS
	mov	ax, es
@@1:	cmp	ax, word ptr ss:[bx]
	je	@@2
	add	bx, 2
	inc	cx
	jmp	@@1
@@2:	mov	ax, cx
	or	ax, bp
	ror	ax, 4
	pop	cx
	pop	bx
	retf
; ALLOC_HANDLE: AX = the small handle of a new small heap block of AX bytes (rounded to 4 byte
; units), ES:DI its address: the first free block big enough, cut from its top; a new 64K block
; allocated when none is (at most 4); else the fatal error 2.
ALLOC_HANDLE:	push	bx
	push	cx
	push	dx
	push	si
	push	ds
	add	ax, 3
	shr	ax, 2
@@1:	mov	bx, SMALL_HEAP_FREE_CHAIN
@@2:	mov	dx, word ptr [bx]
	and	dx, dx
	je	@@3
	mov	si, dx
	rol	si, 2
	mov	di, si
	and	di, -4
	and	si, 3
	shl	si, 1
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]
	mov	es, si
	cmp	word ptr es:[di+2], ax
	je	@@5
	jae	@@6
	mov	ds, si
	mov	bx, di
	jmp	@@2
@@3:	mov	si, word ptr ss:[SMALL_HEAP_SEGMENT_COUNT]
	cmp	si, 4
	je	@@4
	mov	dx, ds
	pop	ds
	push	ax
	mov	ax, 1000h
	push	cs
	call	DOS_ALLOC_SEGMENT
	push	es
	mov	es, ax
	mov	word ptr es:[0], 0
	mov	word ptr es:[2], 3FFFh
	mov	es, dx
	mov	word ptr es:[bx], si
	ror	word ptr es:[bx], 2
	pop	es
	shl	si, 1
	mov	word ptr [si+SMALL_HEAP_SEGMENTS], ax
	inc	word ptr ds:[SMALL_HEAP_SEGMENT_COUNT]
	pop	ax
	push	ds
	jmp	@@1
@@4:	push	ss
	pop	ds
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	mov	byte ptr ds:[FATAL_ERROR_CODE], 2
	stc
	retf
@@5:	mov	cx, ax
	mov	ax, word ptr es:[di]
	mov	word ptr [bx], ax
	mov	ax, dx
	jmp	short @@7
@@6:	sub	word ptr es:[di+2], ax
	mov	ax, dx
	add	ax, word ptr es:[di+2]
	mov	si, ax
	rol	si, 2
	mov	di, si
	and	di, -4
	and	si, 3
	shl	si, 1
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]
	mov	es, si
@@7:	pop	ds
	pop	si
	pop	dx
	pop	cx
	pop	bx
	retf
; FREE_HANDLE: the small heap block of small handle AX, DX bytes, put back on
; [SMALL_HEAP_FREE_CHAIN] in handle order, joined to the free blocks either side of it in the same
; 64K block.
FREE_HANDLE:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	bp
	push	es
	push	ds
	add	dx, 3
	shr	dx, 2
	add	dx, ax
	mov	bx, SMALL_HEAP_FREE_CHAIN
@@1:	mov	cx, word ptr [bx]
@@2:	mov	di, cx
	jcxz	@@5
	mov	si, cx
	rol	si, 2
	mov	bp, si
	and	bp, -4
	and	si, 3
	shl	si, 1
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]
	mov	es, si
	cmp	dx, cx
	jb	@@5
	je	@@4
	add	cx, word ptr es:[bp+2]
	cmp	cx, ax
	je	@@3
	mov	cx, es
	mov	ds, cx
	mov	bx, bp
	jmp	@@1
@@3:	xor	ch, ah
	and	ch, 0C0h
	jne	@@5
	mov	ax, di
	mov	cx, word ptr es:[bp+HTAB_BASE]
	mov	word ptr [bx], cx
	jmp	@@2
@@4:	xor	ch, dh
	and	ch, 0C0h
	jne	@@5
	add	dx, word ptr es:[bp+2]
	mov	cx, word ptr es:[bp]
	mov	word ptr [bx], cx
	jmp	@@2
@@5:	mov	word ptr [bx], ax
	sub	dx, ax
	mov	si, ax
	rol	si, 2
	mov	bp, si
	and	bp, -4
	and	si, 3
	shl	si, 1
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]
	mov	es, si
	mov	word ptr es:[bp+2], dx
	mov	word ptr es:[bp], di
	pop	ds
	pop	es
	pop	bp
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	retf
; SMALL_HANDLE_ADDRESS: ES:DI = the address of the small handle AX: the handle rotated left 2, its
; low 2 bits pick the selector from SMALL_HEAP_SEGMENTS, the rest is the offset (the low 14 bits
; times 4).
SMALL_HANDLE_ADDRESS:	push	bx
	mov	bx, ax
	rol	bx, 2
	mov	di, bx
	and	di, -4
	and	bx, 3
	shl	bx, 1
	mov	es, word ptr [bx+SMALL_HEAP_SEGMENTS]
	pop	bx
	retf
; SMALL_ADDRESS_HANDLE: AX = the small handle of the address ES:DI (DI a multiple of 4): ES's place
; in SMALL_HEAP_SEGMENTS in the top 2 bits, DI / 4 in the low 14.
SMALL_ADDRESS_HANDLE:	push	bx
	push	cx
	xor	cx, cx
	mov	bx, SMALL_HEAP_SEGMENTS
	mov	ax, es
@@1:	cmp	ax, word ptr [bx]
	je	@@2
	add	bx, 2
	inc	cx
	jmp	@@1
@@2:	mov	ax, cx
	or	ax, di
	ror	ax, 2
	pop	cx
	pop	bx
	retf
	retf
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)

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
	mov	ax, word ptr ds:[BANNER_FIELD_BUFFER]
	push	cs
	call	HANDLE_ADDRESS
	mov	di, bp
	add	di, 6
	mov	si, word ptr ds:[LIST_BANNER_PTR]
	call	COPY_STRING
	mov	al, ' '
	mov	cx, 8
	rep stosb
	call	LIST_GET_DATE
	mov	al, ' '
	stosb
	call	PUT_TIME
	sub	di, bp
	sub	di, 6
	mov	word ptr es:[bp+TBUF_LENGTH], di
	mov	ax, word ptr ds:[SOURCE_FIELD_BUFFER]
	push	cs
	call	HANDLE_ADDRESS
	mov	di, bp
	add	di, 6
	mov	si, word ptr ds:[LIST_SOURCE_NAME_PTR]
	call	COPY_STRING
	sub	di, bp
	sub	di, 6
	mov	word ptr es:[bp+TBUF_LENGTH], di
	retf

; LIST_BUFFER: the listing's output buffer: as much memory as there is, between 40h and 800h
; paragraphs.
LIST_BUFFER:	push	cs
	call	DOS_LARGEST_BLOCK
	cmp	ax, 800h
	jae	@@1
	cmp	ax, 40h
	jae	@@2
	mov	ax, 40h
	jmp	short @@2
@@1:	mov	ax, 800h
@@2:	mov	cx, ax
	push	cs
	call	DOS_ALLOC_SEGMENT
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
	push	cs
	call	HANDLE_ADDRESS
	push	word ptr es:[bp+TBUF_NEXT]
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
	push	cs
	call	HANDLE_ADDRESS
	xor	cx, cx
	mov	word ptr es:[bp+TBUF_NEXT], cx
	mov	word ptr es:[bp+TBUF_LENGTH], cx
	mov	cx, bp
	add	cx, 6
	mov	word ptr es:[bp+TBUF_START], cx
	ret

; LIST_CLOSE: free the listing's buffer and close its file.
LIST_CLOSE:	mov	ax, word ptr ds:[LIST_OUT_POS+2]
	and	ax, ax
	je	@@1
	mov	dx, word ptr ds:[LIST_BUFFER_PARAS]
	push	cs
	call	DOS_FREE_SEGMENT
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

; SET_PAGE_LENGTH, SET_PAGE_WIDTH: %PAGESIZE's rows ([LIST_PAGE_LENGTH]) and columns
; ([LIST_PAGE_WIDTH]).
SET_PAGE_WIDTH:	mov	byte ptr ds:[LIST_PAGE_WIDTH], cl
	call	LIST_LAYOUT
	retf
SET_PAGE_LENGTH:	mov	byte ptr ds:[LIST_PAGE_LENGTH], cl
	retf

; SET_SUBTITLE, SET_TITLE, SET_LIST_TEXT: the listing's subtitle (SUBTITLE_FIELD) or title
; (TITLE_FIELD): the CX characters at ES:DI (256 at most) into that text buffer.
SET_TITLE:	mov	bx, TITLE_FIELD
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
; TEXT_BUFFER_NEXT_BLOCK: after text was put in the field BX's current block ES:BP, make the block
; after it current ([BX+2]), allocating and linking a new block when there is none. The next text
; then goes on a line of its own. Far return, for LIST_TEXT and LIST_ERROR_TEXT.
TEXT_BUFFER_NEXT_BLOCK:	mov	ax, word ptr es:[bp+TBUF_NEXT]
	and	ax, ax
	jne	@@1
	push	es
	push	bp
	call	NEW_TEXT_BUFFER
	pop	bp
	pop	es
	mov	word ptr es:[bp+TBUF_NEXT], ax
@@1:	mov	word ptr [bx+LFLD_CURRENT], ax
	retf

; LIST_LOCATION: the location DX:AX as CX bytes of hex (2 or 4) into the location counter's field,
; unless that field already has text.
LIST_LOCATION:	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE+2], dx
	mov	bx, PCNT_FIELD
	call	BUFFER_POINTER
	cmp	word ptr es:[bp+TBUF_LENGTH], 0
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
	push	bp
	call	far ptr EXPAND_MESSAGE
	pop	bp
	pop	es
	call	BUFFER_SET_LENGTH
	jmp	TEXT_BUFFER_NEXT_BLOCK

; LIST_DEPTH: the nesting depth AX into its field (a blank for 0).
LIST_DEPTH:	mov	bx, DEPTH_FIELD
	push	ax
	call	BUFFER_POINTER
	pop	ax
	or	ax, ax
	je	@@2
	mov	cx, ax
	call	PUT_DECIMAL
@@1:	call	BUFFER_SET_LENGTH
	retf
@@2:	mov	al, ' '
	stosb
	jmp	@@1

; UNLIST_LINE, UNLIST_LINE_ALWAYS: keep the current line out of the listing ([LIST_LINE_UNLISTED]),
; unless /la asked for everything.
UNLIST_LINE:	test	word ptr ds:[OPTION_FLAGS], OPTF_EXPANDED_LISTING
	jne	UNLIST_LINE_ALWAYS_RETF
UNLIST_LINE_ALWAYS:	mov	byte ptr ds:[LIST_LINE_UNLISTED], 1
; UNLIST_LINE_ALWAYS_RETF: a far return: UNLIST_LINE leaves the line listed under /la.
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
; the code field, followed by ": " for a segment override (EMIT_OVERRIDE_BYTE), "| " for an
; operand- or address-size prefix 66h/67h (EMIT_SIZE_PREFIX_BYTE), or "> " for LOCK, REP or REPNE
; (EMIT_PREFIX_BYTE).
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
	push	ax
	call	BUFFER_POINTER
	pop	ax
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
	push	ax
	call	BUFFER_POINTER
	pop	ax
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
	mov	byte ptr es:[bp+XENT_FLAGS], 1
	call	XREF_ADD
@@1:	retf
FAR_XREF_NOTE_USE:	test	word ptr ds:[LISTING_FLAGS], LISTF_CREF
	je	@@1
	call	NEW_XREF_ENTRY
	call	XREF_ADD
@@1:	retf
FAR_XREF_NOTE_NOCREF:	mov	bx, ax
	call	NEW_XREF_ENTRY
	mov	byte ptr es:[bp+XENT_FLAGS], 2
	call	XREF_ADD
	retf

; SET_DEPTH_WIDTH: see the comment at SET_FIELD_WIDTH, below.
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

; SET_TAB_SIZE: %TABSIZE: the tab width CX ([LIST_TAB_SIZE]; 8 for 0 or above 15).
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
	push	es
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	pop	es
	mov	cx, word ptr ds:[bp+TBUF_LENGTH]
	jcxz	@@5
	mov	si, word ptr ds:[bp+TBUF_START]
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

; PUT_PAGE_NUMBER: "section-page" ([LIST_SECTION_NUMBER], [LIST_PAGE_NUMBER]; the section only when
; not 0).
PUT_PAGE_NUMBER:	mov	cx, word ptr ds:[LIST_SECTION_NUMBER]
	jcxz	@@1
	call	PUT_DECIMAL
	mov	al, '-'
	stosb
@@1:	mov	cx, word ptr ds:[LIST_PAGE_NUMBER]
	jmp	PUT_DECIMAL

; LIST_LINE_OUT: write a listing line made by the routine SI, with the page heading first when a
; page starts, and a form feed when the page is full ([LIST_PAGE_LINES] lines of
; [LIST_PAGE_LENGTH]).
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
	mov	ax, word ptr ds:[LIST_CODE_FIELD]
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, bp
	add	ax, 6
	mov	word ptr es:[bp+TBUF_START], ax
	mov	si, offset LIST_FIELDS_LINE
	call	LIST_LINE_OUT
	mov	ax, word ptr ds:[LIST_ERROR_FIELD]
	push	cs
	call	HANDLE_ADDRESS
	cmp	word ptr es:[bp+TBUF_LENGTH], 0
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
	push	es
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	pop	es
	and	dx, dx
	je	@@2
	mov	si, word ptr ds:[bp+TBUF_START]
	mov	cx, word ptr ds:[bp+TBUF_LENGTH]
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
	mov	si, word ptr ds:[bp+TBUF_START]
	sub	cx, si
	je	@@11
	sub	dx, cx
	mov	ax, cx
	rep movsb
	mov	cx, word ptr ds:[bp+TBUF_LENGTH]
	sub	cx, ax
@@7:	cmp	byte ptr [si], ' '
	jne	@@8
	inc	si
	loop	@@7
@@8:	sub	si, word ptr ds:[bp+TBUF_START]
	add	word ptr ds:[bp+TBUF_START], si
	sub	word ptr ds:[bp+TBUF_LENGTH], si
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
	push	es
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	pop	es
	and	dx, dx
	je	@@4
	mov	si, word ptr ds:[bp+TBUF_START]
	mov	cx, word ptr ds:[bp+TBUF_LENGTH]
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

; BUFFER_NEXT_BLOCK: after the text block DS:BP of the field BX was listed, make the field's next
; non-empty block current ([BX+2], 0 when there is none). When there is one, set
; LIST_LINE_CONTINUES so it is listed on a continuation line.
BUFFER_NEXT_BLOCK:	mov	ax, word ptr ds:[bp+TBUF_NEXT]
	and	ax, ax
	je	@@1
	push	es
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	pop	es
	cmp	word ptr ds:[bp+TBUF_LENGTH], 0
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

; FIELDS_WIDTH_ALL: see the comment at FIELDS_WIDTH, below.
FIELDS_WIDTH_ALL:	call	FIELDS_WIDTH_TEXT
	add	cx, word ptr ds:[XREF_FIELD_WIDTH]
	ret

; FIELDS_WIDTH_TEXT: see the comment at FIELDS_WIDTH, below.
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
BUFFER_POINTER:	mov	ax, word ptr [bx+LFLD_CURRENT]
	push	cs
	call	HANDLE_ADDRESS
	mov	di, word ptr es:[bp+TBUF_START]
	ret

; BUFFER_SET_LENGTH: the text buffer ES now ends at DI.
BUFFER_SET_LENGTH:	sub	di, word ptr es:[bp+TBUF_START]
	mov	word ptr es:[bp+TBUF_LENGTH], di
	ret
BUFFER_ADVANCE:	sub	di, word ptr es:[bp+TBUF_START]
	add	word ptr es:[bp+TBUF_LENGTH], di
	add	word ptr es:[bp+TBUF_START], di
	ret

; BUFFER_CLEAR: empty the chain of text buffers BX.
BUFFER_CLEAR:	mov	ax, word ptr [bx]
	mov	word ptr [bx+LFLD_CURRENT], ax
@@1:	push	cs
	call	HANDLE_ADDRESS
	mov	word ptr es:[bp+TBUF_LENGTH], 0
	mov	ax, bp
	add	ax, 6
	mov	word ptr es:[bp+TBUF_START], ax
	mov	ax, word ptr es:[bp+TBUF_NEXT]
	and	ax, ax
	jne	@@1
	ret

; LIST_WRITE_LINE: end the listing line built at [LIST_LINE_START] (trailing blanks off, tabs for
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

; PUT_HEX_NZ: see the comment at PUT_HEX, below.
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
; of up to 100h paragraphs; ES:BP = it), holding the source, the source line and the listing
; line. XREF_ADD makes it the symbol's node in the name-ordered tree (XREF_TREE_ROOT), or appends
; it to the chain of the symbol's existing node. A use of a symbol marked by %NOCREF (node flag 2)
; is freed instead.
NEW_XREF_ENTRY:	cmp	word ptr ds:[XREF_POOL_LEFT], 0
	jne	@@1
	mov	ax, 1
	mov	cx, 100h
	push	cs
	call	ALLOC_BLOCK
	mov	word ptr ds:[XREF_POOL_NEXT], ax
	mov	word ptr ds:[XREF_POOL_LEFT], cx
@@1:	mov	ax, word ptr ds:[XREF_POOL_NEXT]
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, 1
	add	word ptr ds:[XREF_POOL_NEXT], ax
	sub	word ptr ds:[XREF_POOL_LEFT], ax
	xor	ax, ax
	mov	di, bp
	add	di, ax
	stosw
	stosw
	stosw
	stosw
	mov	word ptr es:[bp+XENT_SYMBOL], bx
	mov	ax, word ptr ds:[LIST_LINE_NUMBER]
	mov	word ptr es:[bp+XENT_LIST_LINE], ax
	mov	ax, word ptr ds:[LINE_SOURCE]
	mov	word ptr es:[bp+XENT_SOURCE], ax
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	word ptr es:[bp+XENT_LINE], ax
	ret
XREF_ADD:	push	cs
	call	ADDRESS_HANDLE
	mov	bx, ax
	mov	cx, word ptr ds:[XREF_TREE_ROOT]
	jcxz	@@9
@@1:	mov	dx, word ptr es:[bp+XENT_SYMBOL]
	mov	si, word ptr es:[bp+XENT_FLAGS]
	push	es
	push	bp
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+XENT_SYMBOL]
	cmp	ax, dx
	je	@@5
	push	es
	push	bp
	push	bx
	call	COMPARE_SYMBOL_NAMES
	pop	bx
	pop	bp
	pop	es
	ja	@@3
	mov	cx, word ptr es:[bp+XENT_AFTER]
	jcxz	@@2
	pop	bp
	pop	es
	jmp	@@1
@@2:	pop	ax
	pop	ax
	mov	word ptr es:[bp+XENT_AFTER], bx
	ret
@@3:	mov	cx, word ptr es:[bp+XENT_BEFORE]
	jcxz	@@4
	pop	bp
	pop	es
	jmp	@@1
@@4:	pop	ax
	pop	ax
	mov	word ptr es:[bp+XENT_BEFORE], bx
	ret
@@5:	pop	ax
	pop	ax
	test	byte ptr es:[bp+XENT_FLAGS], 2
	jne	@@8
	and	si, 2
	or	word ptr es:[bp+XENT_FLAGS], si
@@6:	mov	cx, word ptr es:[bp+XENT_NEXT]
	jcxz	@@7
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	jmp	@@6
@@7:	mov	word ptr es:[bp+XENT_NEXT], bx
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
COMPARE_SYMBOL_NAMES:	push	cs
	call	HANDLE_ADDRESS
	call	far ptr FAR_SYMBOL_NAME
	push	es
	mov	si, di
	mov	bx, cx
	mov	ax, dx
	push	cs
	call	HANDLE_ADDRESS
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
; XREF_NOTE_NAME_NEAR in TASMX1 that calls it), so that every symbol is in the cross-reference tree
; before LIST_SYMBOLS takes them out in name order.
NOTE_ALL_SYMBOL_NAMES:	mov	si, offset XREF_NOTE_NAME_NEAR
	call	far ptr FAR_FOR_EACH_SYMBOL
	ret

; XREF_NOTE_NAME: put the symbol AX in the cross-reference tree, as a name-only entry (flag 4),
; when it has no node there yet (otherwise the entry is freed again). Not for .TYPE, undefined
; symbols, registers or names beginning with a digit. Called for every symbol before the symbol
; table is listed (NOTE_ALL_SYMBOL_NAMES), so the tree holds all of them in name order.
XREF_NOTE_NAME:	cmp	ax, word ptr ds:[KW_DOT_TYPE]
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
	mov	byte ptr es:[bp+XENT_FLAGS], 4
	call	@@3
@@2:	retf
@@3:	push	cs
	call	ADDRESS_HANDLE
	mov	bx, ax
	mov	cx, word ptr ds:[XREF_TREE_ROOT]
	jcxz	@@9
@@4:	mov	dx, word ptr es:[bp+XENT_SYMBOL]
	push	es
	push	bp
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+XENT_SYMBOL]
	cmp	ax, dx
	je	@@8
	push	es
	push	bp
	push	bx
	call	COMPARE_SYMBOL_NAMES
	pop	bx
	pop	bp
	pop	es
	ja	@@6
	mov	cx, word ptr es:[bp+XENT_AFTER]
	jcxz	@@5
	pop	bp
	pop	es
	jmp	@@4
@@5:	pop	ax
	pop	ax
	mov	word ptr es:[bp+XENT_AFTER], bx
	ret
@@6:	mov	cx, word ptr es:[bp+XENT_BEFORE]
	jcxz	@@7
	pop	bp
	pop	es
	jmp	@@4
@@7:	pop	ax
	pop	ax
	mov	word ptr es:[bp+XENT_BEFORE], bx
	ret
@@8:	pop	ax
	pop	ax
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
	mov	ax, word ptr ds:[SORTED_SYMBOLS_TAIL]
	push	cs
	call	HANDLE_ADDRESS
	mov	word ptr es:[bp+XENT_SORTED], cx
	mov	word ptr ds:[SORTED_SYMBOLS_TAIL], cx
	call	SYMTAB_SYMBOL_LINE
	jmp	@@1
@@2:	mov	word ptr ds:[SYMTAB_SECTION_PTR], SYMTAB_SECTIONS
@@3:	cmp	word ptr ds:[SYMTAB_SECTION_PTR], SEGMENT_ALIGN_NAMES
	je	@@6
	mov	cx, word ptr ds:[SORTED_SYMBOLS]
	mov	byte ptr ds:[TABLE_HEADING_PENDING], 1
@@4:	jcxz	@@10
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	push	bp
	mov	word ptr ds:[SYMTAB_ENTRY], cx
	mov	word ptr ds:[SORTED_SYMBOLS_TAIL], cx
	mov	ax, word ptr es:[bp+XENT_SYMBOL]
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
@@5:	pop	bp
	pop	es
	mov	cx, word ptr es:[bp+XENT_SORTED]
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
	push	cs
	call	HANDLE_ADDRESS
	mov	cx, word ptr es:[bp+XENT_BEFORE]
	jcxz	@@15
@@12:	mov	dx, es
	mov	di, bp
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	cx, word ptr es:[bp+XENT_BEFORE]
	jcxz	@@13
	jmp	@@12
@@13:	mov	bx, word ptr es:[bp+XENT_AFTER]
	push	cs
	call	ADDRESS_HANDLE
	mov	cx, ax
	mov	es, dx
	mov	word ptr es:[di+XENT_BEFORE], bx
	mov	bp, di
	push	cs
	call	ADDRESS_HANDLE
	mov	word ptr ds:[XREF_TREE_PARENT], ax
@@14:	mov	word ptr ds:[SYMTAB_ENTRY], cx
	ret
@@15:	mov	cx, word ptr ds:[XREF_TREE_ROOT]
	jcxz	@@14
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	cx, word ptr es:[bp+XENT_BEFORE]
	or	cx, cx
	jne	@@12
	mov	cx, ax
	mov	ax, word ptr es:[bp+XENT_AFTER]
	mov	word ptr ds:[XREF_TREE_ROOT], ax
	mov	word ptr ds:[XREF_TREE_PARENT], ax
	jmp	@@14

; LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE: go on at SYMTAB_FINISH_LINE: a jump island placed after
; LIST_SYMBOLS.
LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE:	jmp	SYMTAB_FINISH_LINE

; SYMTAB_STRUCTURE_LINE, SYMTAB_RECORD_LINE, SYMTAB_SEGMENT_LINE: the symbol table's lines for a
; structure, a record, and a segment or group (SYMTAB_SECTIONS, SYMTAB_SECTIONS: kind, heading,
; writer).
SYMTAB_SEGMENT_LINE:	mov	al, byte ptr ds:[SYMTAB_SYMBOL_KIND]
	and	al, 1Fh
	cmp	al, 6
	je	@@16
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	push	cs
	call	HANDLE_ADDRESS
	call	far ptr FAR_SEGMENT_FIELDS
	or	bx, bx
	jne	@@17
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	push	cs
	call	HANDLE_ADDRESS
	call	@@24
	jmp	SYMTAB_FINISH_LINE
@@16:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	mov	word ptr ds:[SYMTAB_GROUP], ax
	mov	bx, LIST_CODE_FIELD
	mov	si, TXT_GROUP
	call	PUT_HEADING
	call	SYMTAB_FINISH_LINE
	call	@@18
@@17:	ret
@@18:	mov	cx, word ptr ds:[SORTED_SYMBOLS]
@@19:	jcxz	@@23
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	word ptr ds:[SYMTAB_ENTRY], cx
	mov	ax, word ptr es:[bp+XENT_SYMBOL]
	mov	word ptr ds:[SYMTAB_SYMBOL], ax
	push	es
	push	bp
	call	far ptr FAR_SYMBOL_KIND
	pop	bp
	pop	es
	test	al, 20h
	jne	@@20
	and	al, 1Fh
	cmp	al, 5
	je	@@21
@@20:	mov	cx, word ptr es:[bp+XENT_SORTED]
	jmp	@@19
@@21:	push	es
	push	bp
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	push	cs
	call	HANDLE_ADDRESS
	call	far ptr FAR_SEGMENT_FIELDS
	cmp	bx, word ptr ds:[SYMTAB_GROUP]
	jne	@@22
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, 2
	push	es
	push	bp
	call	SYMTAB_NAME
	pop	bp
	pop	es
	call	@@24
	call	SYMTAB_XREF_FIELD
@@22:	pop	bp
	pop	es
	jmp	@@20
@@23:	ret
@@24:	call	far ptr FAR_SEGMENT_LOCATION
	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE+2], dx
	call	far ptr FAR_SEGMENT_FIELDS
	mov	word ptr ds:[SYMTAB_SEGMENT_ATTRS], cx
	push	di
	push	ax
	mov	bx, LIST_CODE_FIELD
	call	BUFFER_POINTER
	test	word ptr ds:[SYMTAB_SEGMENT_ATTRS], 2
	je	@@25
	mov	si, TXT_BLANK
	call	COPY_STRING
	call	SYMTAB_HEX_VALUE
	mov	si, TXT_VIRT
	call	COPY_STRING
	pop	cx
	pop	ax
	jcxz	@@28
	call	COPY_NAME_TO_LINE
	jmp	short @@28
@@25:	test	word ptr ds:[SYMTAB_SEGMENT_ATTRS], 1
	mov	si, TXT_16
	je	@@26
	mov	si, TXT_32
@@26:	call	COPY_STRING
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
	jcxz	@@27
	mov	si, word ptr ds:[SYMTAB_SEGMENT_ATTRS]
	and	si, 1Ch
	shr	si, 1
	add	si, SEGMENT_COMBINE_TEXTS
	mov	si, word ptr [si]
	call	COPY_STRING
	pop	cx
	jcxz	@@28
	call	COPY_NAME_TO_LINE
	jmp	short @@28
@@27:	pop	si
	mov	word ptr ds:[LIST_VALUE], ax
	mov	word ptr ds:[LIST_VALUE+2], cx
	call	SYMTAB_HEX_VALUE
@@28:	jmp	BUFFER_SET_LENGTH

; SYMTAB_STRUCTURE_LINE: see the comment at SYMTAB_SEGMENT_LINE, above.
SYMTAB_STRUCTURE_LINE:	call	SYMTAB_FINISH_LINE
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	push	cs
	call	HANDLE_ADDRESS
	mov	si, offset SYMTAB_VALUE_LINE_NEAR
	call	far ptr FAR_FOR_EACH_STRUC_MEMBER
	ret

; SYMTAB_VALUE_LINE: a structure member's line in the symbol table (for FAR_FOR_EACH_STRUC_MEMBER,
; through the stub SYMTAB_VALUE_LINE_NEAR). It writes the member ES's name indented one column, its
; type (BL), its offset DX:AX in hex and, for a Struct type, the name of the structure CX. Far.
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

; SYMTAB_RECORD_LINE: see the comment at SYMTAB_SEGMENT_LINE, above.
SYMTAB_RECORD_LINE:	call	SYMTAB_FINISH_LINE
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	push	cs
	call	HANDLE_ADDRESS
	mov	si, offset SYMTAB_FIELD_LINE_NEAR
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
	mov	si, LIST_VALUE+01h
	call	PUT_HEX
	call	BUFFER_ADVANCE
	call	SYMTAB_LINE_OUT
	retf

; SYMTAB_SYMBOL_LINE: the "Symbol Name" table's line for the sorted list entry CX (ES:BP = it), for
; LIST_SYMBOLS. It writes no line under %CREFUREF (LISTF_ONLY_UNREFERENCED) when the entry has a
; chained entry after it ([ES:BP+4]), nor under %CREFREF (200h) when it has none. For a label it
; writes its type, its segment, its location (or "---- Extern ") and a Struct type's name. For
; other kinds it writes the type and value columns through SYMTAB_VALUE_WRITERS, and writes no
; line for kinds without a writer (among them macros, structures, records, segments and groups,
; which have tables of their own, and structure members and record fields, listed under theirs).
; The line is then finished (SYMTAB_FINISH_LINE).
SYMTAB_SYMBOL_LINE:	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, word ptr ds:[LISTING_FLAGS]
	cmp	word ptr es:[bp+XENT_NEXT], 0
	je	@@1
	test	ax, LISTF_ONLY_UNREFERENCED
	je	@@2
	ret
@@1:	test	ax, 200h
	jne	@@3
@@2:	mov	ax, word ptr es:[bp+XENT_SYMBOL]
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
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	push	cs
	call	HANDLE_ADDRESS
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
SYMTAB_FINISH_LINE:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	push	cs
	call	HANDLE_ADDRESS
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
	sub	cx, bp
	sub	cx, -2
	cmp	cx, word ptr [bx+LFLD_SIZE]
	ja	@@3
	push	es
	push	bp
	push	cs
	call	HANDLE_ADDRESS
	mov	cx, word ptr es:[bp+XENT_LIST_LINE]
	mov	ax, word ptr es:[bp+XENT_NEXT]
	mov	word ptr ds:[SYMTAB_ENTRY], ax
	mov	al, byte ptr es:[bp+XENT_FLAGS]
	pop	bp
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

; SYMTAB_TYPE_NAME: the name of a symbol's type ([SYMTAB_SYMBOL_KIND]), from SYMTAB_TYPE_NAMES.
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

; SYMTAB_NAME: the symbol ES:BP's name in the symbol table's name column (LIST_TEXT_FIELD), after
; AX blanks of indent. When its stored name text (FAR_SYMBOL_NAME_TEXT) is at another address than
; its name (FAR_SYMBOL_NAME), that text follows in parentheses.
SYMTAB_NAME:	push	es
	push	bp
	push	ax
	mov	bx, LIST_TEXT_FIELD
	call	BUFFER_POINTER
	pop	cx
	mov	al, ' '
	rep stosb
	mov	ax, es
	pop	bp
	pop	es
	push	es
	push	bp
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
	pop	bp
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
@@2:	mov	ax, word ptr ds:[LIST_TEXT_FIELD+2]
	push	cs
	call	HANDLE_ADDRESS
	jmp	BUFFER_SET_LENGTH

; COPY_NAME_TO_LINE: the name of the symbol CX copied to ES:DI (a listing line).
COPY_NAME_TO_LINE:	push	bx
	push	es
	push	bp
	push	di
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	call	far ptr FAR_SYMBOL_NAME
	mov	si, di
	push	es
	pop	ds
	pop	di
	pop	bp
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
SYMTAB_NEAR:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	push	cs
	call	HANDLE_ADDRESS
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
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	push	cs
	call	HANDLE_ADDRESS
	call	far ptr FAR_ALIAS_TARGET
	push	cs
	call	HANDLE_ADDRESS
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
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	push	cs
	call	HANDLE_ADDRESS
	call	far ptr FAR_TEXT_MACRO_VALUE
	push	cs
	call	SMALL_HANDLE_ADDRESS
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
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	push	cs
	call	HANDLE_ADDRESS
	call	far ptr FAR_SYMBOL_CURRENT_VALUE
	je	@@3
	push	cs
	call	HANDLE_ADDRESS
	call	far ptr FAR_WRITE_OPERAND_TEXT
	call	far ptr FAR_RESET_OPERANDS
@@3:	ret
SYMTAB_EQUATE:	mov	si, TXT_NUMBER
	call	COPY_STRING
	call	BUFFER_ADVANCE
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]
	push	cs
	call	HANDLE_ADDRESS
	call	far ptr FAR_LOAD_EQUATE_VALUE
	push	cs
	call	HANDLE_ADDRESS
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
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, bp
	add	ax, 6
	mov	word ptr es:[bp+TBUF_START], ax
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
LIST_MESSAGE_LINE	label	near
	mov	byte ptr ds:[TABLE_HEADING_PENDING], 1
	mov	si, bx
	mov	bx, LIST_TEXT_FIELD
	call	BUFFER_POINTER
	push	es
	push	bp
	call	far ptr EXPAND_MESSAGE
	pop	bp
	pop	es
	call	BUFFER_SET_LENGTH
	mov	si, offset LIST_WRITE_FIELD_LINE
	call	LIST_LINE_OUT
	mov	bx, LIST_TEXT_FIELD
	jmp	BUFFER_CLEAR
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
XREF_SOURCE_RECORD	label	near
	mov	ax, word ptr ds:[XREF_SOURCE_NUMBER]
	push	cs
	call	SET_SOURCE_INDEX
	push	cs
	call	ADDRESS_HANDLE
	mov	dx, ax
	push	cs
	call	SOURCE_CONTEXT_NAME
	call	XREF_NAME_RECORD
	inc	word ptr ds:[XREF_SOURCE_NUMBER]
	retf
; XREF_WRITE_ENTRIES: every symbol's cross-reference entries written.
XREF_WRITE_ENTRIES	label	near
@@1:	mov	ax, word ptr ds:[SORTED_SYMBOLS]
@@2:	or	ax, ax
	je	@@3
	push	cs
	call	HANDLE_ADDRESS
	push	es
	push	bp
	call	@@4
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+XENT_SORTED]
	jmp	@@2
@@3:	ret
@@4:	mov	word ptr ds:[SYMTAB_ENTRY], ax
	test	byte ptr es:[bp+XENT_FLAGS], 4
	je	@@5
	ret
@@5:	push	word ptr es:[bp+XENT_SYMBOL]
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
	jne	@@9
	test	al, 20h
	jne	@@7
	and	al, 1Fh
	cmp	al, 9
	je	@@8
@@6:	xor	al, al
	jmp	short @@10
@@7:	test	al, 10h
	je	@@6
@@8:	mov	al, 40h
	jmp	short @@10
@@9:	mov	al, 80h
@@10:	mov	byte ptr ds:[LIST_LINE_UNLISTED], al
	stosb
	mov	bx, es
	mov	si, di
	pop	ax
	push	cs
	call	HANDLE_ADDRESS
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
@@11:	mov	cx, word ptr ds:[SYMTAB_ENTRY]
	jcxz	@@15
	push	ds
	push	es
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	pop	es
	xor	al, al
	test	byte ptr ss:[LIST_LINE_UNLISTED], 40h
	jne	@@12
	mov	al, byte ptr ds:[bp+XENT_FLAGS]
	and	al, 1
@@12:	stosb
	mov	ax, word ptr ds:[bp+XENT_LINE]
	mov	bx, word ptr ds:[bp+XENT_LIST_LINE]
	mov	dx, word ptr ds:[bp+XENT_SOURCE]
	pop	ds
	push	di
	push	cs
	call	SOURCE_FILE_LINE
	pop	di
	xchg	ax, cx
	mov	es, word ptr ds:[LIST_OUT_POS+2]
	cmp	ax, 7Fh
	ja	@@13
	stosb
	jmp	short @@14
@@13:	or	ah, 80h
	xchg	ah, al
	stosw
@@14:	mov	ax, cx
	inc	ax
	stosw
	mov	ax, bx
	inc	ax
	stosw
	push	es
	mov	ax, word ptr ds:[SYMTAB_ENTRY]
	push	cs
	call	HANDLE_ADDRESS
	mov	cx, word ptr es:[bp+XENT_NEXT]
	mov	word ptr ds:[SYMTAB_ENTRY], cx
	pop	es
	jcxz	@@15
	mov	ax, di
	sub	ax, word ptr ds:[XREF_RECORD_START]
	cmp	ax, 3FAh
	jb	@@11
	call	XREF_END_RECORD
	mov	ax, word ptr ds:[SYMTAB_ENTRY]
	push	cs
	call	HANDLE_ADDRESS
	jmp	@@5
@@15:	call	XREF_END_RECORD
	ret

; XREF_END_RECORD, XREF_FLUSH, XREF_FLUSH_LAST, XREF_BEGIN_RECORD: the cross-reference file's
; records: one is closed with its length and started (type AL) in the buffer at [LIST_OUT_POS+2];
; the buffer is written to the file when nearly full and at the end.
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

; FREE_HASH_TABLE: free the symbol hash table ([HASH_TABLE_SEG], [HASH_TABLE_PARAS] paragraphs).
FREE_HASH_TABLE:	mov	ax, word ptr ds:[HASH_TABLE_SEG]
	and	ax, ax
	je	@@1
	mov	dx, word ptr ds:[HASH_TABLE_PARAS]
	nosmart
	call	far ptr DOS_FREE_SEGMENT
	smart
@@1:	retf

; ALLOC_HASH_TABLE: the symbol hash table made for the size from /kh (AX, kept between 1000 and
; 32767): the slot count is the power of two above AX's top bit (HASH_TABLE_SLOTS,
; HASH_SLOTS_LEFT), its byte-offset mask goes to [HASH_SLOT_MASK], and the table (slots/8
; paragraphs, HASH_TABLE_PARAS) is allocated by DOS_ALLOC_SEGMENT at HASH_TABLE_SEG and cleared.
ALLOC_HASH_TABLE:	cmp	ax, 3E8h
	jae	@@1
	mov	ax, 3E8h
@@1:	cmp	ax, 7FFFh
	jb	@@2
	mov	ax, 7FFFh
@@2:	mov	cl, 0FFh
@@3:	inc	cl
	shl	ax, 1
	jae	@@3
	mov	ax, 0FFFFh
	shr	ax, cl
	mov	word ptr ds:[HASH_SLOT_MASK], ax
	shl	word ptr ds:[HASH_SLOT_MASK], 1
	inc	ax
	mov	word ptr ds:[HASH_TABLE_SLOTS], ax
	mov	word ptr ds:[HASH_SLOTS_LEFT], ax
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	mov	word ptr ds:[HASH_TABLE_PARAS], ax
	nosmart
	call	far ptr DOS_ALLOC_SEGMENT
	smart
	mov	word ptr ds:[HASH_TABLE_SEG], ax
	mov	cx, word ptr ds:[HASH_TABLE_SLOTS]
	mov	es, word ptr ds:[HASH_TABLE_SEG]
	xor	ax, ax
	mov	bx, ax
@@4:	mov	word ptr es:[bx], ax
	inc	bx
	inc	bx
	loop	@@4
	retf

; RECLAIM_SYMBOL_POOLS: RECLAIM_MEMORY's step: the unused rest of the symbol data pool given back,
; or else the symbol block pool's (carry when neither has any left).
RECLAIM_SYMBOL_POOLS:	mov	dx, word ptr ds:[SYMBOL_DATA_POOL_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[SYMBOL_DATA_POOL_LEFT], 0
	mov	ax, word ptr ds:[SYMBOL_DATA_POOL_NEXT]
	nosmart
	call	far ptr FREE_BLOCK
	smart
	clc
	retf
@@1:	mov	dx, word ptr ds:[SYMBOL_POOL_LEFT]
	and	dx, dx
	je	@@2
	mov	word ptr ds:[SYMBOL_POOL_LEFT], 0
	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]
	nosmart
	call	far ptr FREE_BLOCK
	smart
	clc
	retf
@@2:	stc
	retf

; DOS_INIT: carry for DOS before 2.0; else the file handles DOS can still open counted (NUL opened
; up to 16 times, then closed) into [SPARE_FILE_HANDLES], and the country information (date format
; first) read into COUNTRY_INFO; from DOS 2.11 up (DOS 3 and later too) its date and time
; separators are then replaced by "/" and ":".
DOS_INIT:	push	ds
	pop	es
	mov	ah, FN_VERSION
	int	21h
	xchg	al, ah
	cmp	ax, 200h
	jb	@@5
	mov	di, COUNTRY_INFO
	mov	si, di
	xor	cx, cx
@@1:	mov	dx, NUL_TEXT
	mov	ax, FN_OPEN*256+1
	int	21h
	cld
	jb	@@2
	stosw
	inc	cx
	cmp	cx, 10h
	jne	@@1
@@2:	mov	word ptr ds:[SPARE_FILE_HANDLES], cx
	mov	dx, si
	jcxz	@@4
@@3:	lodsw
	mov	bx, ax
	mov	ah, FN_CLOSE
	int	21h
	cld
	loop	@@3
@@4:	mov	di, dx
	mov	ax, FN_COUNTRY*256
	int	21h
	mov	ah, FN_VERSION
	int	21h
	xchg	al, ah
	cld
	cmp	ax, 20Bh
	cmc
	jae	@@5
	mov	byte ptr [di+CTRY_DATE_SEP], '/'
	mov	byte ptr [di+CTRY_TIME_SEP], ':'
	clc
@@5:	retf

; DOS_EXIT: end the program with the exit code AL.
DOS_EXIT:	mov	ah, FN_EXIT
	int	21h

; GET_SPARE_HANDLES: AX = [SPARE_FILE_HANDLES], the file handles DOS_INIT found DOS could still
; open: SOURCE_INIT's limit on open source files (less 2).
GET_SPARE_HANDLES:	mov	ax, word ptr ds:[SPARE_FILE_HANDLES]
	retf

; FILE_GET_TIME: the date and time of the file BX (DOS 5700h).
FILE_GET_TIME:	mov	ax, FN_FILE_TIME*256
	int	21h
	cld
	retf

; GET_TIME: DOS's time (CH:CL:DH), AL the time separator.
GET_TIME:	mov	ah, FN_GET_TIME
	int	21h
	cld
	mov	al, byte ptr ds:[COUNTRY_INFO+CTRY_TIME_SEP]
	retf

; GET_DATE: DOS's date as the country writes it: CH, CL, DH the three parts in the order of the
; country's date format (COUNTRY_INFO: 0 month, day, year; 1 day, month, year; 2 year, month,
; day), the year as two digits; AL the date separator.
GET_DATE:	mov	ah, FN_GET_DATE
	int	21h
	cld
	sub	cx, 76Ch
	cmp	cx, 64h
	jb	@@1
	sub	cx, 64h
@@1:	mov	ch, cl
	mov	cl, dh
	mov	dh, dl
	mov	ax, word ptr ds:[COUNTRY_INFO]
	cmp	ax, 2
	je	@@3
	cmp	ax, 1
	je	@@2
	mov	dl, ch
	mov	ch, cl
	mov	cl, dh
	mov	dh, dl
	jmp	short @@3
@@2:	xchg	ch, dh
@@3:	mov	al, byte ptr ds:[COUNTRY_INFO+CTRY_DATE_SEP]
	retf

; DOS_OPEN, DOS_CREATE, DOS_CLOSE, DOS_READ, DOS_WRITE, DOS_SEEK, DOS_DELETE: the DOS file calls
; (handle in BX; DOS_OPEN and DOS_CREATE return the new handle in BX, DOS_CREATE with a normal
; attribute; DOS_READ and DOS_WRITE take the buffer at AX:DX, CX bytes; DOS_WRITE sets carry for a
; short write too).
DOS_OPEN:	mov	ah, FN_OPEN
	int	21h
	cld
	jb	@@1
	mov	bx, ax
@@1:	retf
DOS_CREATE:	xor	cx, cx
	mov	ah, FN_CREATE
	int	21h
	cld
	jb	@@1
	mov	bx, ax
@@1:	retf
DOS_CLOSE:	mov	ah, FN_CLOSE
	int	21h
	cld
	retf
DOS_READ:	push	ds
	mov	ds, ax
	mov	ah, FN_READ
	int	21h
	cld
	pop	ds
	retf
DOS_WRITE:	push	ds
	mov	ds, ax
	mov	ah, FN_WRITE
	int	21h
	cld
	pop	ds
	jb	@@1
	cmp	ax, cx
@@1:	retf
DOS_SEEK:	mov	ah, FN_SEEK
	int	21h
	cld
	retf
DOS_DELETE:	mov	ah, FN_DELETE
	int	21h
	cld
	retf

; FIND_FIRST, FIND_NEXT: DOS's file search (the DTA at DI), the found name (DTA+1Eh, 14 bytes)
; copied down to the DTA's +17h (FIND_COMMON); carry when none.
FIND_FIRST:	push	di
	push	dx
	push	ds
	push	ss
	pop	ds
	mov	dx, di
	mov	ah, FN_SET_DTA
	int	21h
	pop	ds
	pop	dx
	mov	ah, FN_FIND_FIRST
	jmp	short FIND_COMMON
FIND_NEXT:	push	di
	mov	dx, di
	push	ss
	pop	ds
	mov	ah, FN_SET_DTA
	int	21h
	mov	ah, FN_FIND_NEXT
; FIND_COMMON: FIND_FIRST's and FIND_NEXT's end: INT 21h function AH (4Eh or 4Fh), then the found
; name (the DTA's +1Eh, 14 bytes) copied to the DTA's +17h; carry from DOS, DS = ES = SS.
FIND_COMMON:	int	21h
	cld
	pop	si
	mov	di, si
	push	ss
	pop	ds
	push	ds
	pop	es
	pushf
	add	di, 17h
	add	si, 1Eh
	mov	cx, 7
	rep movsw
	popf
	retf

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
; path to
; open: a name with a drive or directory (":", "\" or "/") is tried as given first, then its last
; part in each include directory (INCLUDE_PATH_HEAD, FIND_FIRST); a bare name is tried in the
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
; COND_TRUE_LEVEL are saved in it (+16h, +17h) for END_MACRO_SOURCE. In a later pass the earlier
; pass's record is used again, its old text freed.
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

; SET_SOURCE_INDEX: the source ES:BP's file number (+16h) := AX.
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
; macro expansion, nested through +0Ch, its line at +4) and a line (AX, CX); for different
; contexts they are compared at their common depth.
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
; truncating" (25h). At the end of a nested source (an included file, a macro) carry is set and its
; parent resumed at its place; at the end of the outermost one, "Unexpected end of file encountered"
; (E_UNEXPECTED_END_OF_FILE).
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

; SOURCE_DEPTH: AX = how deep the source context ES:BP is nested (its parents through +0Ch).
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
; paragraphs) (+2 its size, +4 the offset filled to).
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
; (+1Eh), or of open files (+22h).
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

; PARENT_SOURCE_PLACE: the source ES:BP's SRC_PARENT_PLACE (+6, +8) set to where its parent was
; reading: a text parent's offset and segment, or a file parent's file position at its read point
; (0 without a parent), for READ_LINE to return to; the parent's line is kept by
; INIT_SOURCE_RECORD.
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

; ERRORS_INIT: no errors recorded ([ERROR_LIST_HEAD] on).
ERRORS_INIT:	xor	ax, ax
	mov	word ptr ds:[ERROR_LIST_HEAD], ax
	mov	word ptr ds:[ERROR_LIST_TAIL], ax
	mov	word ptr ds:[ERROR_MERGE_POS], ax
	mov	word ptr ds:[NEXT_LISTED_ERROR], ax
	mov	word ptr ds:[RECORDED_ERROR_COUNT], ax
	mov	word ptr ds:[RECORDED_MESSAGE_COUNT], ax
	retf

; DROP_PASS_ERRORS: before another pass (after OBJ_NEXT_PASS), the errors recorded so far removed
; (unlinked, freed, RECORDED_ERROR_COUNT less 1 each), except fatal ones (4000h), those with no
; source (ERR_SOURCE 0) and codes 17h "Symbol already defined", 2Ah "Symbol already different
; kind", 3Bh "User generated error", 73h, 79h "Reserved word used as symbol" and 8Bh "Module is
; pass dependent"; then ERRORS_REWIND.
DROP_PASS_ERRORS:	mov	ax, word ptr ds:[ERROR_LIST_HEAD]
@@1:	and	ax, ax
	jne	@@2
	jmp	ERRORS_REWIND
@@2:	push	cs
	call	HANDLE_ADDRESS
	push	word ptr es:[bp+ERR_NEXT]
	mov	cx, word ptr es:[bp+ERR_CODE]
	test	cx, ERRF_FATAL
	jne	@@7
	and	cx, ERRF_NUMBER
	cmp	cx, E_MODULE_PASS_DEPENDENT
	je	@@7
	cmp	cx, E_SEGMENT_ASSUMED_32_BIT
	je	@@7
	cmp	cx, E_RESERVED_WORD_AS_SYMBOL
	je	@@7
	cmp	cx, E_SYMBOL_OTHER_KIND
	je	@@7
	cmp	cx, E_SYMBOL_ALREADY_DEFINED
	je	@@7
	cmp	cx, E_USER_GENERATED_ERROR
	je	@@7
	cmp	word ptr es:[bp+ERR_SOURCE], 0
	je	@@7
	push	ax
	push	bp
	push	es
	mov	dx, word ptr es:[bp+ERR_PREV]
	mov	cx, word ptr es:[bp+ERR_NEXT]
	jcxz	@@3
	push	ds
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+ERR_PREV], dx
	pop	ds
	jmp	short @@4
@@3:	mov	word ptr ds:[ERROR_LIST_TAIL], dx
@@4:	and	dx, dx
	je	@@5
	push	ds
	mov	ax, dx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+ERR_NEXT], cx
	pop	ds
	jmp	short @@6
@@5:	mov	word ptr ds:[ERROR_LIST_HEAD], cx
@@6:	pop	es
	pop	bp
	pop	ax
	mov	dx, 1
	push	cs
	call	FREE_BLOCK
	dec	word ptr ds:[RECORDED_ERROR_COUNT]
@@7:	pop	ax
	jmp	@@1

; ERROR_REPORT_FAR: record the error CX for the current line (DI, DX its operands): an error
; record in the list at ERROR_LIST_HEAD/ERROR_LIST_TAIL, or in a later pass merged in by place,
; replacing the same error recorded there before; a fatal error (4000h) is always recorded,
; otherwise it is dropped when the line has a forward reference pending (LINEF_FORWARD_REF)
; or, for an error (not a warning, 8000h), when the line already has one (LINEF_ERROR_REPORTED)
; and MULTERRS is off (MODEF_MULTERRS); a fatal error then ends the assembly (FATAL_ERROR_CODE
; 0Ah, back to FATAL_EXIT_SP with carry).
ERROR_REPORT_FAR:	test	cx, ERRF_FATAL
	jne	@@3
	test	cx, 8000h
	jne	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_MULTERRS
	jne	@@1
	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_ERROR_REPORTED
	je	@@1
	retf
@@1:	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	je	@@2
	retf
@@2:	test	cx, 8000h
	jne	@@3
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_ERROR_REPORTED
@@3:	push	es
	push	bp
	push	ax
	push	di
	push	si
	mov	ax, 1
	push	cx
	mov	cx, ax
	push	cs
	call	ALLOC_BLOCK
	pop	cx
	push	cs
	call	HANDLE_ADDRESS
	mov	si, bp
	mov	word ptr es:[si+ERR_CODE], cx
	mov	word ptr es:[si+ERR_ARG], di
	mov	word ptr es:[si+ERR_ARG2], dx
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	word ptr es:[si+ERR_LINE], ax
	mov	ax, word ptr ds:[LINE_SOURCE]
	mov	word ptr es:[si+ERR_SOURCE], ax
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_MOVED+PASSF_SECOND
	jne	@@6
	mov	bp, si
	mov	cx, word ptr ds:[ERROR_LIST_TAIL]
	push	cs
	call	ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr ds:[ERROR_LIST_TAIL], dx
	mov	word ptr es:[bp+ERR_PREV], cx
	mov	word ptr es:[bp+ERR_NEXT], 0
	jcxz	@@4
	push	ds
	push	bp
	push	es
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+ERR_NEXT], dx
	pop	es
	pop	bp
	pop	ds
	jmp	short @@5
@@4:	mov	word ptr ds:[ERROR_LIST_HEAD], dx
@@5:	call	COUNT_ERROR
	jmp	@@20
@@6:	mov	bx, es
	mov	bp, si
@@7:	mov	ax, word ptr ds:[ERROR_MERGE_POS]
@@8:	and	ax, ax
	jne	@@9
	jmp	@@15
@@9:	mov	es, bx
	mov	cx, word ptr es:[bp+ERR_LINE]
	mov	di, word ptr es:[bp+ERR_SOURCE]
	push	bp
	push	cs
	call	HANDLE_ADDRESS
	mov	si, bp
	pop	bp
	mov	ax, word ptr es:[si+ERR_LINE]
	mov	dx, word ptr es:[si+ERR_SOURCE]
	push	cs
	call	COMPARE_SOURCE_POSITIONS
	ja	@@15
	mov	ax, word ptr es:[si+ERR_NEXT]
	mov	word ptr ds:[ERROR_MERGE_POS], ax
	jne	@@8
	mov	ax, word ptr es:[si+ERR_CODE]
	mov	dx, word ptr es:[si+ERR_ARG]
	mov	cx, es
	mov	es, bx
	cmp	ax, word ptr es:[bp+ERR_CODE]
	jne	@@7
	test	ax, 1800h
	je	@@10
	cmp	dx, word ptr es:[bp+ERR_ARG]
	jne	@@7
@@10:	push	bp
	mov	es, cx
	mov	bp, si
	push	bp
	push	es
	mov	dx, word ptr es:[bp+ERR_PREV]
	mov	cx, word ptr es:[bp+ERR_NEXT]
	jcxz	@@11
	push	ds
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+ERR_PREV], dx
	pop	ds
	jmp	short @@12
@@11:	mov	word ptr ds:[ERROR_LIST_TAIL], dx
@@12:	and	dx, dx
	je	@@13
	push	ds
	mov	ax, dx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+ERR_NEXT], cx
	pop	ds
	jmp	short @@14
@@13:	mov	word ptr ds:[ERROR_LIST_HEAD], cx
@@14:	pop	es
	pop	bp
	push	cs
	call	ADDRESS_HANDLE
	pop	bp
	mov	dx, 1
	push	cs
	call	FREE_BLOCK
@@15:	mov	cx, word ptr ds:[ERROR_MERGE_POS]
	mov	es, bx
	mov	si, bp
	push	bp
	push	es
	push	cs
	call	ADDRESS_HANDLE
	mov	dx, ax
	jcxz	@@16
	push	ds
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	ax, word ptr ds:[bp+ERR_PREV]
	mov	word ptr ds:[bp+ERR_PREV], dx
	pop	ds
	jmp	short @@17
@@16:	mov	ax, word ptr ds:[ERROR_LIST_TAIL]
	mov	word ptr ds:[ERROR_LIST_TAIL], dx
@@17:	and	ax, ax
	je	@@18
	push	ds
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+ERR_NEXT], dx
	pop	ds
	jmp	short @@19
@@18:	mov	word ptr ds:[ERROR_LIST_HEAD], dx
@@19:	pop	es
	pop	bp
	mov	word ptr es:[bp+ERR_PREV], ax
	mov	word ptr es:[bp+ERR_NEXT], cx
	call	COUNT_ERROR
@@20:	mov	ax, word ptr ds:[ERROR_LIST_HEAD]
	mov	word ptr ds:[NEXT_LISTED_ERROR], ax
	test	word ptr es:[si+ERR_CODE], 4000h
	je	@@21
	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Ah
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	stc
	retf
@@21:	pop	si
	pop	di
	pop	ax
	pop	bp
	pop	es
	retf

; ERRORS_REWIND: start from the first recorded error again, both for merging the next pass's
; errors (ERROR_MERGE_POS) and for putting them in the listing (NEXT_LISTED_ERROR).
ERRORS_REWIND:	mov	ax, word ptr ds:[ERROR_LIST_HEAD]
	mov	word ptr ds:[ERROR_MERGE_POS], ax
	mov	word ptr ds:[NEXT_LISTED_ERROR], ax
	retf

; REPORT_ERRORS_HERE: put the recorded errors of the current line into the listing (FORMAT_ERROR,
; LIST_ERROR_TEXT), passing over those of earlier lines unlisted and stopping at the first of a
; later line; NEXT_LISTED_ERROR moved on.
REPORT_ERRORS_HERE:	mov	cx, word ptr ds:[NEXT_LISTED_ERROR]
@@1:	jcxz	@@3
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	si, bp
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	dx, word ptr ds:[LINE_SOURCE]
	mov	cx, word ptr es:[si+ERR_LINE]
	mov	di, word ptr es:[si+ERR_SOURCE]
	push	cs
	call	COMPARE_SOURCE_POSITIONS
	jb	@@3
	jne	@@2
	push	es
	push	si
	call	FORMAT_ERROR
	mov	si, ERROR_LINE
	push	cs
	call	LIST_ERROR_TEXT
	pop	si
	pop	es
@@2:	mov	cx, word ptr es:[si+ERR_NEXT]
	mov	word ptr ds:[NEXT_LISTED_ERROR], cx
	jmp	@@1
@@3:	retf

; REPORT_ERRORS: report the recorded errors, each through PRINT_ERROR and the routine SI
; ([ERROR_PRINT_ROUTINE]), at most MAX_RECORDED_MESSAGES messages and MAX_RECORDED_ERRORS errors
; (warnings not counted); past a limit, error E_TOO_MANY_ERRORS ("Too many errors or warnings") at
; that place, then only the fatal ones.
REPORT_ERRORS:	mov	word ptr ds:[ERROR_PRINT_ROUTINE], si
	mov	ax, word ptr ds:[MAX_RECORDED_MESSAGES]
	mov	word ptr ds:[MESSAGES_TO_REPORT], ax
	mov	ax, word ptr ds:[MAX_RECORDED_ERRORS]
	mov	word ptr ds:[ERRORS_TO_REPORT], ax
	mov	cx, word ptr ds:[ERROR_LIST_HEAD]
@@1:	jcxz	@@3
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	si, bp
	cmp	word ptr ds:[MESSAGES_TO_REPORT], 0
	je	@@4
	test	word ptr es:[si+ERR_CODE], 8000h
	jne	@@2
	cmp	word ptr ds:[ERRORS_TO_REPORT], 0
	je	@@4
	dec	word ptr ds:[ERRORS_TO_REPORT]
@@2:	dec	word ptr ds:[MESSAGES_TO_REPORT]
	push	es
	push	si
	call	PRINT_ERROR
	pop	si
	pop	es
	mov	cx, word ptr es:[si+ERR_NEXT]
	jmp	@@1
@@3:	retf
@@4:	push	es
	push	si
	mov	ax, 1
	mov	cx, ax
	push	cs
	call	ALLOC_BLOCK
	push	cs
	call	HANDLE_ADDRESS
	mov	si, bp
	mov	word ptr es:[si+ERR_CODE], 56h
	pop	bx
	pop	ds
	mov	ax, word ptr [bx+ERR_LINE]
	mov	word ptr es:[si+ERR_LINE], ax
	mov	ax, word ptr [bx+ERR_SOURCE]
	mov	word ptr es:[si+ERR_SOURCE], ax
	push	ds
	push	bx
	push	ss
	pop	ds
	push	es
	push	si
	call	PRINT_ERROR
	pop	si
	pop	es
	mov	bp, si
	push	cs
	call	ADDRESS_HANDLE
	mov	dx, 1
	push	cs
	call	FREE_BLOCK
	pop	si
	pop	es
@@5:	test	word ptr es:[si+ERR_CODE], 4000h
	je	@@6
	push	es
	push	si
	call	PRINT_ERROR
	pop	si
	pop	es
@@6:	mov	ax, word ptr es:[si+ERR_NEXT]
	and	ax, ax
	je	@@3
	push	cs
	call	HANDLE_ADDRESS
	mov	si, bp
	jmp	@@5

; ERROR_SOURCE_LINE: (/z) the source line an error belongs to, read again from its file.
ERROR_SOURCE_LINE:	push	es
	push	si
	mov	dx, word ptr es:[si+ERR_SOURCE]
	mov	ax, word ptr es:[si+ERR_LINE]
	push	cs
	call	SOURCE_FILE_LINE
	and	dx, dx
	je	@@3
	push	cs
	call	SOURCE_GOTO_LINE
	mov	di, ERROR_LINE
	mov	cx, 100h
	push	cs
	call	FAR_READ_SOURCE_LINE
	push	ds
	pop	es
	mov	si, ERROR_LINE
	mov	di, si
@@1:	lodsb
	cmp	al, CR
	je	@@4
	cmp	al, TAB
	je	@@2
	cmp	al, ' '
	jb	@@1
@@2:	stosb
	jmp	@@1
@@3:	push	ds
	pop	es
	mov	di, ERROR_LINE
@@4:	xor	al, al
	stosb
	pop	si
	pop	es
	ret

; FORMAT_ERROR: the error ES:SI's message line at ERROR_LINE: its kind's prefix (fatal 4000h,
; warning 8000h, else error), the file and line, the macro and its line when the error is inside a
; macro expansion, and the message (01h and a pointer to it), followed by the symbol's name (code
; 1000h), a source's name (2000h) or " by n bytes" (800h) from its operands; ended by 0, DI just
; past it.
FORMAT_ERROR:	mov	bp, si
	mov	bx, ERROR_LINE
	test	word ptr es:[bp+ERR_CODE], 4000h
	mov	si, FATAL_PREFIX
	jne	@@1
	test	word ptr es:[bp+ERR_CODE], 8000h
	mov	si, ERROR_PREFIX
	je	@@1
	mov	si, WARNING_PREFIX
@@1:	call	APPEND_STRING_BX
	push	es
	push	bp
	mov	ax, word ptr es:[bp+ERR_LINE]
	mov	dx, word ptr es:[bp+ERR_SOURCE]
	push	cs
	call	SOURCE_FILE_LINE
	push	ax
	push	cs
	call	SOURCE_CONTEXT_NAME
	pop	ax
	call	APPEND_SOURCE_PLACE
	pop	bp
	pop	es
	push	es
	push	bp
	mov	ax, word ptr es:[bp+ERR_LINE]
	mov	dx, word ptr es:[bp+ERR_SOURCE]
	push	ax
	push	cs
	call	SOURCE_CONTEXT_NAME
	pop	ax
	and	dl, dl
	je	@@2
	call	APPEND_SOURCE_PLACE
@@2:	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+ERR_CODE]
	and	ax, ERRF_NUMBER
	shl	ax, 1
	mov	si, ax
	mov	si, word ptr [si+ERROR_MESSAGES]
	mov	byte ptr [bx], 1
	inc	bx
	mov	word ptr [bx], si
	add	bx, 2
	test	word ptr es:[bp+ERR_CODE], 1000h
	je	@@3
	mov	si, COLON_SPACE_TEXT
	call	APPEND_STRING_BX
	push	es
	push	bp
	mov	ax, word ptr es:[bp+ERR_ARG]
	push	cs
	call	HANDLE_ADDRESS
	call	far ptr FAR_SYMBOL_NAME_MESSAGE
	call	APPEND_TRIMMED
	pop	bp
	pop	es
	jmp	short @@6
@@3:	test	word ptr es:[bp+ERR_CODE], 2000h
	je	@@4
	mov	si, COLON_SPACE_TEXT
	call	APPEND_STRING_BX
	push	es
	push	bp
	mov	dx, word ptr es:[bp+ERR_ARG]
	push	cs
	call	SOURCE_CONTEXT_NAME
	mov	si, di
	call	APPEND_ES_STRING
	pop	bp
	pop	es
	jmp	short @@6
@@4:	test	word ptr es:[bp+ERR_CODE], 800h
	je	@@6
	mov	si, BY_TEXT
	call	APPEND_STRING_BX
	mov	cx, word ptr es:[bp+ERR_ARG2]
	jcxz	@@5
	mov	ax, cx
	call	APPEND_HEX_WORD
@@5:	mov	ax, word ptr es:[bp+ERR_ARG]
	call	APPEND_HEX_WORD
	mov	si, H_BYTES_TEXT
	call	APPEND_STRING_BX
@@6:	mov	byte ptr [bx], 0
	inc	bx
	mov	di, bx
	ret

; APPEND_SOURCE_PLACE: append to the message line at [BX] the zero-ended name at ES:DI, then "(n)
; " where n is AX+1 (AX is a zero-based line), or ": " when ES is DGROUP (the "Command line" text
; from SOURCE_CONTEXT_NAME). BX is left past the text.
APPEND_SOURCE_PLACE:	mov	cx, ax
	mov	si, di
	call	APPEND_ES_STRING
	mov	ax, es
	mov	si, ds
	cmp	ax, si
	mov	al, ':'
	je	@@1
	mov	byte ptr [bx], '('
	inc	bx
	mov	ax, cx
	inc	ax
	call	APPEND_DECIMAL
	mov	al, ')'
@@1:	mov	byte ptr [bx], al
	inc	bx
	mov	byte ptr [bx], ' '
	inc	bx
	ret

; APPEND_HEX_WORD, APPEND_DECIMAL: AX in hex, or in decimal, at [BX] on.
APPEND_HEX_WORD:	xchg	al, ah
	call	@@1
	mov	al, ah
@@1:	mov	ch, al
	mov	cl, 4
	shr	al, cl
	call	@@2
	mov	al, ch
	and	al, 0Fh
@@2:	add	al, '0'
	cmp	al, '9'
	jbe	@@3
	add	al, 7
@@3:	mov	byte ptr [bx], al
	inc	bx
	ret
APPEND_DECIMAL:	mov	ch, '0'
	mov	si, 2710h
	call	@@1
	mov	si, 3E8h
	call	@@1
	mov	si, 64h
	call	@@1
	mov	si, 0Ah
	call	@@1
	mov	si, 1
	mov	ch, 0FFh
@@1:	mov	cl, '0'-1
@@2:	inc	cl
	sub	ax, si
	jae	@@2
	add	ax, si
	cmp	cl, ch
	je	@@3
	mov	ch, 0FFh
	mov	byte ptr [bx], cl
	inc	bx
@@3:	ret

; APPEND_ES_STRING, APPEND_STRING_BX: copy the zero-ended string at ES:SI (or DS:SI) to [BX] on,
; BX left at its end (for building a message line).
APPEND_ES_STRING:	mov	al, byte ptr es:[si]
	and	al, al
	je	APPEND_STRING_BX_RET
	mov	byte ptr [bx], al
	inc	bx
	inc	si
	jmp	APPEND_ES_STRING
APPEND_STRING_BX:	mov	al, byte ptr [si]
	and	al, al
	je	APPEND_STRING_BX_RET
	mov	byte ptr [bx], al
	inc	bx
	inc	si
	jmp	APPEND_STRING_BX

; APPEND_STRING_BX_RET: return: a jump island placed after APPEND_STRING_BX.
APPEND_STRING_BX_RET:	ret

; APPEND_TRIMMED: the CX characters at ES:DI to [BX] on, without leading blanks, controls as
; blanks.
APPEND_TRIMMED:	jcxz	@@4
@@1:	mov	al, byte ptr es:[di]
	cmp	al, '!'
	jae	@@3
	inc	di
	loop	@@1
	ret
@@2:	mov	al, byte ptr es:[di]
	cmp	al, ' '
	jae	@@3
	mov	al, ' '
@@3:	mov	byte ptr [bx], al
	inc	bx
	inc	di
	loop	@@2
@@4:	ret

; COUNT_ERROR: count the error record ES:SI. RECORDED_MESSAGE_COUNT goes up by one, and so does
; RECORDED_ERROR_COUNT unless ERR_CODE has 8000h (a warning). Each count is kept no higher than
; its most allowed (MAX_RECORDED_MESSAGES, MAX_RECORDED_ERRORS).
COUNT_ERROR:	inc	word ptr ds:[RECORDED_MESSAGE_COUNT]
	mov	ax, word ptr ds:[MAX_RECORDED_MESSAGES]
	cmp	ax, word ptr ds:[RECORDED_MESSAGE_COUNT]
	jae	@@1
	mov	word ptr ds:[RECORDED_MESSAGE_COUNT], ax
@@1:	test	word ptr es:[si+ERR_CODE], 8000h
	jne	@@2
	inc	word ptr ds:[RECORDED_ERROR_COUNT]
	mov	ax, word ptr ds:[MAX_RECORDED_ERRORS]
	cmp	ax, word ptr ds:[RECORDED_ERROR_COUNT]
	jae	@@2
	mov	word ptr ds:[RECORDED_ERROR_COUNT], ax
@@2:	ret

; PRINT_ERROR: one recorded error: its source line under /z, then the message line, through
; the routine at [ERROR_PRINT_ROUTINE].
PRINT_ERROR:	test	word ptr ds:[OPTION_FLAGS], OPTF_SHOW_LINES
	je	@@1
	call	ERROR_SOURCE_LINE
	mov	bx, ERROR_LINE
	mov	cx, 0FFFFh
	sub	di, bx
	push	es
	push	si
	call	word ptr ds:[ERROR_PRINT_ROUTINE]
	pop	si
	pop	es
@@1:	push	si
	call	FORMAT_ERROR
	pop	si
	push	di
	push	word ptr es:[si+ERR_CODE]
	mov	ax, word ptr es:[si+ERR_LINE]
	mov	dx, word ptr es:[si+ERR_SOURCE]
	push	cs
	call	SOURCE_FILE_LINE
	pop	cx
	pop	di
	mov	bx, ERROR_LINE
	sub	di, bx
	jmp	word ptr ds:[ERROR_PRINT_ROUTINE]

; OBJ_INIT: an empty object module.
OBJ_INIT:	xor	ax, ax
	mov	word ptr ds:[OBJ_POOL_LEFT], ax
	mov	word ptr ds:[OBJ_ITEM_HEAD], ax
	mov	word ptr ds:[OBJ_ITEM_TAIL], ax
	mov	word ptr ds:[OBJ_DATA_BLOCK], ax
	mov	word ptr ds:[DEBUG_STREAM_BLOCK], ax
	mov	word ptr ds:[LINE_SEGMENT], ax
	mov	word ptr ds:[NEXT_TYPE_INDEX], 1Fh
	retf

; NEW_OBJ_RECORD_FIELD, NEW_OBJ_STRUC_MEMBER, NEW_OBJ_STRUC_TYPE, NEW_OBJ_UNION_TYPE: object items
; for Turbo Debugger's type information: a record's field (kind 18h), a structure's member (17h), a
; structure or record type (19h), a union type (1Ah).
NEW_OBJ_RECORD_FIELD:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_RECORD_FIELD
	mov	byte ptr es:[bp+OFLD_WIDTH], bl
	pop	word ptr es:[bp+OBJ_INDEX]
	retf
NEW_OBJ_STRUC_MEMBER:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_STRUC_MEMBER
	mov	word ptr es:[bp+OMEM_OFFSET], si
	mov	word ptr es:[bp+OMEM_OFFSET_HIGH], di
	pop	word ptr es:[bp+OBJ_INDEX]
	retf
NEW_OBJ_STRUC_TYPE:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_STRUC_TYPE
	mov	word ptr es:[bp+OSTR_SIZE], si
	mov	word ptr es:[bp+OSTR_SIZE_HIGH], di
	pop	word ptr es:[bp+OBJ_INDEX]
	retf
NEW_OBJ_UNION_TYPE:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_UNION_TYPE
	mov	word ptr es:[bp+OSTR_SIZE], si
	mov	word ptr es:[bp+OSTR_SIZE_HIGH], di
	pop	word ptr es:[bp+OBJ_INDEX]
	retf

; STREAM_NOTE_LINE, STREAM_NOTE_QDEBUG_LINE: a line number noted: STREAM_NOTE_LINE in the line
; stream (DEBUG_STREAM_BLOCK, items of kind 4): a full entry (a 0 byte, file, segment, group,
; offset as two words, line) or, when the file, segment and group are the same and the line is
; 1-0Fh and the offset 0-0Fh past the last, one byte (line step << 4 | offset step), nothing when
; the line is unchanged; STREAM_NOTE_QDEBUG_LINE (below) in the debug entry stream.
STREAM_NOTE_LINE:	cmp	word ptr ds:[DEBUG_STREAM_BLOCK], 0
	je	@@5
@@1:	cmp	cx, word ptr ds:[LINE_SEGMENT]
	jne	@@8
	cmp	bp, word ptr ds:[LINE_GROUP]
	jne	@@8
	cmp	ax, word ptr ds:[LINE_SOURCE_FILE]
	jne	@@8
	sub	di, word ptr ds:[LINE_NUMBER]
	je	@@4
	cmp	di, 0Fh
	ja	@@7
	sub	bx, word ptr ds:[LINE_OFFSET]
	sbb	dx, word ptr ds:[LINE_OFFSET+2]
	jne	@@6
	cmp	bx, 0Fh
	ja	@@6
	add	word ptr ds:[LINE_NUMBER], di
	add	word ptr ds:[LINE_OFFSET], bx
	adc	word ptr ds:[LINE_OFFSET+2], dx
	mov	ax, di
	mov	cl, 4
	shl	al, cl
	or	al, bl
@@2:	push	ax
	mov	ax, word ptr ds:[DEBUG_STREAM_BLOCK]
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
	mov	di, word ptr es:[bp+SENT_USED]
	cmp	di, 3FFh
	ja	@@10
	add	di, bp
	stosb
@@3:	sub	di, bp
	mov	word ptr es:[bp+SENT_USED], di
@@4:	retf
@@5:	push	ax
	call	@@12
	pop	ax
	jmp	@@1
@@6:	add	bx, word ptr ds:[LINE_OFFSET]
	adc	dx, word ptr ds:[LINE_OFFSET+2]
@@7:	add	di, word ptr ds:[LINE_NUMBER]
@@8:	mov	word ptr ds:[LINE_SOURCE_FILE], ax
	mov	word ptr ds:[LINE_SEGMENT], cx
	mov	word ptr ds:[LINE_GROUP], bp
	mov	word ptr ds:[LINE_OFFSET], bx
	mov	word ptr ds:[LINE_OFFSET+2], dx
	mov	word ptr ds:[LINE_NUMBER], di
@@9:	push	di
	push	bp
	push	ax
	mov	ax, word ptr ds:[DEBUG_STREAM_BLOCK]
	push	cs
	call	HANDLE_ADDRESS
	mov	di, word ptr es:[bp+SENT_USED]
	cmp	di, 3F3h
	ja	@@11
	add	di, bp
	xor	al, al
	stosb
	pop	ax
	stosw
	mov	ax, cx
	stosw
	pop	ax
	stosw
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	pop	ax
	stosw
	jmp	@@3
@@10:	push	ax
	call	DEBUG_STREAM_CLOSE
	call	@@12
	pop	ax
	jmp	@@2
@@11:	push	cx
	push	dx
	call	DEBUG_STREAM_CLOSE
	pop	dx
	pop	cx
	call	@@12
	pop	ax
	pop	bp
	pop	di
	jmp	@@9
@@12:	push	cx
	push	dx
	mov	dx, 40h
	call	OBJ_ALLOC
	pop	dx
	pop	cx
	mov	word ptr ds:[DEBUG_STREAM_BLOCK], ax
	push	es
	push	bp
	push	cs
	call	HANDLE_ADDRESS
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_LINES
	mov	byte ptr es:[bp+SENT_PARAS], 40h
	mov	word ptr es:[bp+SENT_USED], 8
	pop	bp
	pop	es
	ret

; DEBUG_ENTRY_COMMENT, DEBUG_ENTRY_STATIC_SYMBOL, DEBUG_ENTRY_STACK_SYMBOL, DEBUG_ENTRY_TYPE_NAME,
; DEBUG_ENTRY_BEGIN_SCOPE, DEBUG_ENTRY_END_SCOPE, DEBUG_ENTRY_COMMENT_END: entries of the debug
; entry stream (object items of kind 5, written by WRITE_DEBUG_STREAMS through
; DEBUG_STREAM_HANDLERS), by kind (the entry's first byte): 0 a ?DEBUG C record's text (handle AX,
; length CL), 1 its end, 4 a scope begins, 5 a scope ends, 6-8 local symbols.
DEBUG_ENTRY_COMMENT:	push	ax
	push	cx
	mov	cx, 4
	call	OBJ_DATA_ROOM
	pop	cx
	pop	bx
	mov	al, 0
	stosb
	mov	ax, bx
	stosw
	mov	al, cl
	stosb
	retf
DEBUG_ENTRY_STATIC_SYMBOL:	push	di
	push	cx
	push	ax
	mov	cx, 0Fh
	call	OBJ_DATA_ROOM
	mov	al, 6
	stosb
	pop	ax
	stosw
	pop	ax
	stosw
	mov	ax, bp
	stosw
	mov	ax, dx
	stosw
	mov	ax, bx
	stosw
	mov	ax, si
	stosw
	pop	ax
	stosw
	retf
DEBUG_ENTRY_STACK_SYMBOL:	push	di
	push	cx
	push	ax
	mov	cx, 0Ah
	call	OBJ_DATA_ROOM
	mov	al, 7
	stosb
	pop	ax
	stosw
	pop	ax
	stosb
	mov	ax, bp
	stosw
	mov	ax, si
	stosw
	pop	ax
	stosw
	retf
DEBUG_ENTRY_TYPE_NAME:	push	cx
	push	ax
	mov	cx, 6
	call	OBJ_DATA_ROOM
	mov	al, 8
	stosb
	pop	ax
	stosw
	pop	ax
	stosb
	mov	ax, bp
	stosw
	retf

; DEBUG_ENTRY_BEGIN_SCOPE: an entry of kind 4, a scope begins (?DEBUG B, or a PROC with /zi:
; SET_LOCAL_SCOPE_PROC): the data list AX (CURRENT_DATA_LIST) and the location BX:DX; far.
DEBUG_ENTRY_BEGIN_SCOPE:	push	ax
	mov	cx, 7
	call	OBJ_DATA_ROOM
	pop	cx
	mov	al, 4
	stosb
	mov	ax, cx
	stosw
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	retf

; DEBUG_ENTRY_END_SCOPE: an entry of kind 5, a scope ends (?DEBUG E, or ENDP: CLOSE_PROCEDURE): the
; location BX:DX; far.
DEBUG_ENTRY_END_SCOPE:	mov	cx, 5
	call	OBJ_DATA_ROOM
	mov	al, 5
	stosb
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	retf

; DEBUG_ENTRY_COMMENT_END: a one-byte entry of kind 1 in the debug entry stream (OBJ_DATA_ROOM).
; It marks the end of a ?DEBUG C record (QDEBUG_DATA_ENTRY), where STREAM_COMMENT_END finishes the
; record; far.
DEBUG_ENTRY_COMMENT_END:	mov	cx, 1
	call	OBJ_DATA_ROOM
	mov	al, 1
	stosb
	retf

; STREAM_NOTE_QDEBUG_LINE: see the comment at STREAM_NOTE_LINE, above.
STREAM_NOTE_QDEBUG_LINE:	cmp	cx, word ptr ds:[LINE_SEGMENT]
	jne	@@2
	cmp	bp, word ptr ds:[LINE_GROUP]
	jne	@@2
	mov	ax, di
	sub	ax, word ptr ds:[LINE_NUMBER]
	cmp	ax, 100h
	jae	@@2
	sub	bx, word ptr ds:[LINE_OFFSET]
	sbb	dx, word ptr ds:[LINE_OFFSET+2]
	jne	@@1
	cmp	bx, 100h
	jae	@@1
	add	word ptr ds:[LINE_NUMBER], ax
	add	word ptr ds:[LINE_OFFSET], bx
	adc	word ptr ds:[LINE_OFFSET+2], dx
	mov	ah, bl
	mov	bx, ax
	mov	cx, 3
	call	OBJ_DATA_ROOM
	mov	al, 3
	stosb
	mov	al, bl
	stosb
	mov	al, bh
	stosb
	retf
@@1:	add	bx, word ptr ds:[LINE_OFFSET]
	adc	dx, word ptr ds:[LINE_OFFSET+2]
@@2:	mov	word ptr ds:[LINE_NUMBER], di
	mov	word ptr ds:[LINE_OFFSET], bx
	mov	word ptr ds:[LINE_OFFSET+2], dx
	mov	word ptr ds:[LINE_SEGMENT], cx
	mov	word ptr ds:[LINE_GROUP], bp
	mov	cx, 0Bh
	call	OBJ_DATA_ROOM
	mov	al, 2
	stosb
	mov	ax, bp
	stosw
	mov	ax, word ptr ds:[LINE_SEGMENT]
	stosw
	mov	ax, word ptr ds:[LINE_NUMBER]
	stosw
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	retf

; OBJ_DATA_ROOM: room for CX bytes in the open debug entry block (OBJ_DATA_BLOCK, an object item of
; kind 5; a new one past 400h): ES:DI where they go.
OBJ_DATA_ROOM:	push	bp
	mov	ax, word ptr ds:[OBJ_DATA_BLOCK]
	and	ax, ax
	je	@@2
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+SENT_USED]
	mov	di, bp
	add	di, ax
	add	ax, cx
	cmp	ax, 400h
	ja	@@1
	mov	word ptr es:[bp+SENT_USED], ax
	pop	bp
	ret
@@1:	push	cx
	push	dx
	call	OBJ_DATA_CLOSE
	pop	dx
	pop	cx
@@2:	push	cx
	push	dx
	mov	dx, 40h
	call	OBJ_ALLOC
	pop	dx
	pop	cx
	mov	word ptr ds:[OBJ_DATA_BLOCK], ax
	push	cs
	call	HANDLE_ADDRESS
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_DEBUG_STREAM
	mov	byte ptr es:[bp+SENT_PARAS], 40h
	mov	word ptr es:[bp+SENT_USED], 8
	pop	bp
	jmp	OBJ_DATA_ROOM

; OBJ_DATA_CLOSE, DEBUG_STREAM_CLOSE, OBJ_DATA_LINK: the open debug entry block ([OBJ_DATA_BLOCK],
; or the line stream block [DEBUG_STREAM_BLOCK]) closed and linked into the item list.
DEBUG_STREAM_CLOSE:	mov	cx, word ptr ds:[DEBUG_STREAM_BLOCK]
	jcxz	OBJ_DATA_CLOSE_RET
	mov	word ptr ds:[DEBUG_STREAM_BLOCK], 0
	jmp	short OBJ_DATA_LINK
OBJ_DATA_CLOSE:	mov	cx, word ptr ds:[OBJ_DATA_BLOCK]
	jcxz	OBJ_DATA_CLOSE_RET
	mov	word ptr ds:[OBJ_DATA_BLOCK], 0
; OBJ_DATA_LINK: link the block of handle CX at the end of the object item list ([OBJ_ITEM_TAIL],
; or [OBJ_ITEM_HEAD] when empty): its +0 the old tail, +2 zero.
OBJ_DATA_LINK:	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	cx, word ptr ds:[OBJ_ITEM_TAIL]
	push	cs
	call	ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr ds:[OBJ_ITEM_TAIL], dx
	mov	word ptr es:[bp+OBJ_PREV], cx
	mov	word ptr es:[bp+OBJ_NEXT], 0
	jcxz	@@1
	push	ds
	push	bp
	push	es
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+OBJ_NEXT], dx
	pop	es
	pop	bp
	pop	ds
	jmp	short OBJ_DATA_CLOSE_RET
@@1:	mov	word ptr ds:[OBJ_ITEM_HEAD], dx
; OBJ_DATA_CLOSE_RET: return: the end of OBJ_DATA_LINK. OBJ_DATA_CLOSE and DEBUG_STREAM_CLOSE also
; jump here when no block is open.
OBJ_DATA_CLOSE_RET:	ret

; NEW_OBJ_DOSSEG, NEW_OBJ_INCLUDELIB, NEW_OBJ_DEPENDENCY, NEW_OBJ_MODULE, NEW_OBJ_GROUP,
; NEW_OBJ_SEGMENT, NEW_OBJ_EXTERN: object items of kinds 10h, 11h, 8, 9, 0Ah, 0 and 0Ch. As for
; NEW_OBJ_ITEM, AX is the handle of the name and CL its length; ES:BP is the item, and AX its
; handle (ADDRESS_HANDLE) except for DOSSEG and INCLUDELIB. A dependency gets the file time BX and
; date DX. A group gets an empty segment list. A segment gets its attributes DL, frame BX and
; class name SI (length CH), with an empty data stream and size 0. An external gets its debug
; type index BP. Far.
NEW_OBJ_DOSSEG:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_DOSSEG
	retf
NEW_OBJ_INCLUDELIB:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_INCLUDELIB
	retf
NEW_OBJ_DEPENDENCY:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_DEPENDENCY
	mov	word ptr es:[bp+ODEP_TIME], bx
	mov	word ptr es:[bp+ODEP_DATE], dx
	push	cs
	call	ADDRESS_HANDLE
	retf
NEW_OBJ_MODULE:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_MODULE
	push	cs
	call	ADDRESS_HANDLE
	retf
NEW_OBJ_GROUP:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_GROUP
	mov	word ptr es:[bp+OGRP_SEGMENTS], 0
	push	cs
	call	ADDRESS_HANDLE
	retf
NEW_OBJ_SEGMENT:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_SEGMENT
	mov	byte ptr es:[bp+OSEG_ATTR], dl
	mov	word ptr es:[bp+OSEG_FRAME], bx
	mov	word ptr es:[bp+OSEG_CLASS], si
	mov	byte ptr es:[bp+OSEG_CLASS_LENGTH], ch
	xor	ax, ax
	mov	word ptr es:[bp+OSEG_GROUP_NEXT], ax
	mov	word ptr es:[bp+OSEG_FIRST], ax
	mov	word ptr es:[bp+OSEG_LAST], ax
	mov	word ptr es:[bp+OSEG_SIZE], ax
	mov	word ptr es:[bp+OSEG_SIZE_HIGH], ax
	mov	word ptr es:[bp+OSEG_FIXUPS], ax
	mov	word ptr es:[bp+OSEG_PENDING], ax
	mov	word ptr es:[bp+OSEG_SEARCH], ax
	push	cs
	call	ADDRESS_HANDLE
	retf
NEW_OBJ_EXTERN:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_EXTERN
	pop	word ptr es:[bp+OEXT_TYPE]
	push	cs
	call	ADDRESS_HANDLE
	retf

; NEW_OBJ_COMM, OBJ_WRITE_COMM: a communal variable's object item (kind 0Dh) and its record.
NEW_OBJ_COMM:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_COMM
	pop	word ptr es:[bp+OCOMM_TYPE]
	mov	word ptr es:[bp+OCOMM_COUNT], bx
	mov	word ptr es:[bp+OCOMM_COUNT_HIGH], dx
	mov	word ptr es:[bp+OCOMM_SIZE], si
	mov	word ptr es:[bp+OCOMM_SIZE_HIGH], di
	mov	byte ptr es:[bp+OCOMM_FAR], ch
	push	cs
	call	ADDRESS_HANDLE
	retf

; NEW_OBJ_PUBLIC, NEW_OBJ_PUBLICDLL, NEW_OBJ_PUBLIC_REF: an object item (kind 0Bh, 12h or 13h) for a
; public symbol, a PUBLICDLL one, or one only a fixup refers to: its name, segment, group and
; offset.
NEW_OBJ_PUBLIC:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_PUBLIC
; NEW_OBJ_PUBLIC_FIELDS: the public item ES:BP's fields filled: DX its segment (OPUB_GROUP), BX its
; group, SI:DI its offset, the stacked word the symbol's number (OPUB_NUMBER).
NEW_OBJ_PUBLIC_FIELDS:	mov	word ptr es:[bp+OPUB_GROUP], dx
	mov	word ptr es:[bp+OPUB_SEGMENT], bx
	mov	word ptr es:[bp+OPUB_OFFSET], si
	mov	word ptr es:[bp+OPUB_OFFSET_HIGH], di
	pop	word ptr es:[bp+OPUB_NUMBER]
	retf
NEW_OBJ_PUBLIC_REF:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_PUBLIC_REF
	jmp	NEW_OBJ_PUBLIC_FIELDS
NEW_OBJ_PUBLICDLL:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_PUBLICDLL
	jmp	NEW_OBJ_PUBLIC_FIELDS

; NEW_OBJ_STATIC_SYMBOL, NEW_OBJ_STACK_SYMBOL, NEW_OBJ_TYPE_NAME, OBJ_WRITE_STATIC_SYMBOL: object
; items for Turbo Debugger's local symbols (kinds 14h, 15h, 16h), and the writer of kind 14h's.
NEW_OBJ_STATIC_SYMBOL:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_STATIC_SYMBOL
	mov	word ptr es:[bp+OLOC_SEGMENT], bx
	mov	word ptr es:[bp+OLOC_GROUP], dx
	mov	word ptr es:[bp+OLOC_OFFSET], si
	mov	word ptr es:[bp+OLOC_OFFSET_HIGH], di
	pop	word ptr es:[bp+OBJ_INDEX]
	retf
NEW_OBJ_STACK_SYMBOL:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_STACK_SYMBOL
	mov	word ptr es:[bp+OLOC_OFFSET], si
	mov	word ptr es:[bp+OLOC_OFFSET_HIGH], di
	pop	word ptr es:[bp+OBJ_INDEX]
	retf
NEW_OBJ_TYPE_NAME:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_TYPE_NAME
	pop	word ptr es:[bp+OBJ_INDEX]
	retf

; NEW_OBJ_MODEND: the object item (kind 0Eh) for END and its start address. AL is the MODEND type,
; kept at +5: 0 for no start address, 0C1h with one (NOTE_START_ADDRESS). The start address BX:DX
; goes to +6 and +8, and its frame and target object items SI and DI (from SYMBOL_OBJ_ITEM) to +0Ah
; and +0Ch, over the name fields; far.
NEW_OBJ_MODEND:	mov	cx, ax
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_MODEND
	mov	word ptr es:[bp+OMOD_OFFSET], bx
	mov	word ptr es:[bp+OMOD_OFFSET_HIGH], dx
	mov	word ptr es:[bp+OMOD_FRAME], si
	mov	word ptr es:[bp+OMOD_TARGET], di
	mov	byte ptr es:[bp+OMOD_TYPE], cl
	retf

; FLUSH_ALL_SEGMENTS, FLUSH_ALL_FIXUPS: every segment's pending data entries (after the open data
; blocks are closed), or its pending fixups, moved into its stream.
FLUSH_ALL_SEGMENTS:	call	OBJ_DATA_CLOSE
	call	DEBUG_STREAM_CLOSE
	mov	al, OBJK_SEGMENT
	mov	bx, offset SEGMENT_FLUSH_PENDING
	call	FOR_EACH_OF_KIND_COPY
	retf
; FLUSH_ALL_FIXUPS: every segment's pending fixups moved into its stream
; (SEGMENT_FLUSH_FIXUPS through FOR_EACH_OF_KIND_COPY).
FLUSH_ALL_FIXUPS:	mov	al, OBJK_SEGMENT
	mov	bx, offset SEGMENT_FLUSH_FIXUPS
	call	FOR_EACH_OF_KIND_COPY
	retf

; SEGMENT_MOVE_TO, SEGMENT_ORG_ENTRY: the location in the data list AX (CURRENT_DATA_LIST) moves.
; SEGMENT_MOVE_TO (ORG; closing a segment or structure) raises the list's size (+10h, +12h) to
; DI:SI, the location being left, if that is larger. Outside the end-of-pass replay (PASSF_REPLAY),
; it first flushes the list's pending entries when the new location BX:DX differs from DI:SI.
; SEGMENT_ORG_ENTRY (ORG, from SET_LOCATION) flushes the pending entries and adds a stream entry of
; kind 0Fh for the new location BX:DX (+6, +8). In the replay, it finds the kind 0Fh entry already
; at BX:DX and makes it the pending entry (+1Ch) and search position (+1Ah). Far. The store of the
; location's low word is written with the equate SENT_USED (+6), whose name is about a data entry's
; bytes in use; in a kind 0Fh entry that word is the location's low word.
SEGMENT_MOVE_TO:	push	cs
	call	HANDLE_ADDRESS
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@2
	cmp	dx, di
	jne	@@1
	cmp	bx, si
	je	@@2
@@1:	push	di
	call	SEGMENT_FLUSH_PENDING
	pop	di
@@2:	mov	ax, word ptr es:[bp+DLIST_SIZE]
	sub	ax, si
	mov	ax, word ptr es:[bp+DLIST_SIZE_HIGH]
	sbb	ax, di
	jae	@@3
	mov	word ptr es:[bp+DLIST_SIZE], si
	mov	word ptr es:[bp+DLIST_SIZE_HIGH], di
@@3:	retf
SEGMENT_ORG_ENTRY:	push	cs
	call	HANDLE_ADDRESS
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@1
	call	SEGMENT_FLUSH_PENDING
	call	SEGMENT_NEW_ENTRY
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_ORG
	mov	word ptr es:[bp+ORG_LOC], bx
	mov	word ptr es:[bp+ORG_LOC_HIGH], dx
	retf
@@1:	push	es
	push	bp
	call	SEGMENT_FLUSH_FIXUPS
	mov	ax, word ptr es:[bp+DLIST_PENDING]
	or	ax, ax
	jne	@@2
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	jmp	short @@4
@@2:	push	cs
	call	HANDLE_ADDRESS
@@3:	mov	ax, word ptr es:[bp+OBJ_NEXT]
@@4:	or	ax, ax
	je	@@5
	push	cs
	call	HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_ORG
	jne	@@3
	cmp	dx, word ptr es:[bp+ORG_LOC_HIGH]
	jne	@@3
	cmp	bx, word ptr es:[bp+ORG_LOC]
	jne	@@3
	push	cs
	call	ADDRESS_HANDLE
	pop	bp
	pop	es
	mov	word ptr es:[bp+DLIST_PENDING], ax
	mov	word ptr es:[bp+DLIST_SEARCH], ax
@@5:	retf

; NEW_DUP_ENTRY: a DUP block's entry (kind 2) in the stream of the data list AX, added after the
; list's pending entries are flushed. It holds the location BX:DX (+6, +8), the count DI:SI (+14h,
; +16h), and an empty item list (+0Ch, which WRITE_DUP_BLOCK walks) with size 0 of its own. AX =
; the entry. In the end-of-pass replay (PASSF_REPLAY), the pending fixups are placed first,
; then the kind 2 entry already at BX:DX is found (the search starts at +1Ch, or at the first
; entry) and made the pending entry and search position (+1Ch, +1Ah). AX = that entry, or 0 when
; there is none. Far. The store of the location's low word is written with the equate SENT_USED
; (+6), whose name is about a data entry's bytes in use; in a kind 2 entry that word is the
; location's low word.
NEW_DUP_ENTRY:	push	cs
	call	HANDLE_ADDRESS
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@1
	push	di
	call	SEGMENT_FLUSH_PENDING
	pop	di
	call	SEGMENT_NEW_ENTRY
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_DUP
	mov	word ptr es:[bp+DUP_COUNT], si
	mov	word ptr es:[bp+DUP_COUNT_HIGH], di
	mov	word ptr es:[bp+DUP_LOC], bx
	mov	word ptr es:[bp+DUP_LOC_HIGH], dx
	xor	ax, ax
	mov	word ptr es:[bp+DLIST_FIRST], ax
	mov	word ptr es:[bp+DLIST_LAST], ax
	mov	word ptr es:[bp+DLIST_SIZE], ax
	mov	word ptr es:[bp+DLIST_SIZE_HIGH], ax
	mov	word ptr es:[bp+DLIST_PENDING], ax
	mov	word ptr es:[bp+DLIST_FIXUPS], ax
	mov	word ptr es:[bp+DLIST_SEARCH], ax
	push	cs
	call	ADDRESS_HANDLE
	retf
@@1:	push	es
	push	bp
	call	SEGMENT_FLUSH_FIXUPS
	mov	ax, word ptr es:[bp+DLIST_PENDING]
	or	ax, ax
	jne	@@4
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	jmp	short @@3
@@2:	mov	ax, word ptr es:[bp+OBJ_NEXT]
@@3:	or	ax, ax
	je	@@5
@@4:	push	cs
	call	HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_DUP
	jne	@@2
	cmp	dx, word ptr es:[bp+DUP_LOC_HIGH]
	jne	@@2
	cmp	bx, word ptr es:[bp+DUP_LOC]
	jne	@@2
	push	cs
	call	ADDRESS_HANDLE
	pop	bp
	pop	es
	mov	word ptr es:[bp+DLIST_PENDING], ax
	mov	word ptr es:[bp+DLIST_SEARCH], ax
	retf
@@5:	pop	bp
	pop	es
	retf

; NEW_DATA_ENTRY, RESERVE_ENTRY, NEW_FIXUP_ENTRY: segment stream entries: a data list (kind 1,
; location BX:DX, given the next debug type index, two reserved; with AX 0 a stand-alone item, as
; STRUC_TYPE_ITEM makes, else a new entry in the data list AX's stream), room reserved (7), a
; fixup (6).
NEW_DATA_ENTRY:	or	ax, ax
	je	@@1
	push	cs
	call	HANDLE_ADDRESS
	call	SEGMENT_NEW_ENTRY
	jmp	short @@2
@@1:	mov	dx, 2
	call	OBJ_ALLOC
	push	cs
	call	HANDLE_ADDRESS
@@2:	mov	byte ptr es:[bp+OBJ_KIND], OBJK_DATA_LIST
	mov	word ptr es:[bp+STRUC_LOC], bx
	mov	word ptr es:[bp+STRUC_LOC_HIGH], dx
	xor	ax, ax
	mov	word ptr es:[bp+DLIST_FIRST], ax
	mov	word ptr es:[bp+DLIST_LAST], ax
	mov	word ptr es:[bp+DLIST_SIZE], ax
	mov	word ptr es:[bp+DLIST_SIZE_HIGH], ax
	mov	word ptr es:[bp+DLIST_PENDING], ax
	mov	word ptr es:[bp+DLIST_FIXUPS], ax
	mov	word ptr es:[bp+STRUC_NEAR_PTR_TYPE], ax
	mov	word ptr es:[bp+STRUC_FAR_PTR_TYPE], ax
	mov	word ptr es:[bp+STRUC_NEAR32_PTR_TYPE], ax
	mov	word ptr es:[bp+STRUC_FAR32_PTR_TYPE], ax
	mov	ax, word ptr ds:[NEXT_TYPE_INDEX]
	add	word ptr ds:[NEXT_TYPE_INDEX], 2
	mov	word ptr es:[bp+STRUC_TYPE], ax
	push	cs
	call	ADDRESS_HANDLE
	retf

; NEW_OBJ_ARRAY_TYPE: an object item (kind 1Fh) for an array type (DUP): its count DX:AX and
; element type BX.
NEW_OBJ_ARRAY_TYPE:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_ARRAY_TYPE
	mov	word ptr es:[bp+OTYPE_COUNT], ax
	mov	word ptr es:[bp+OTYPE_COUNT_HIGH], dx
	and	dx, dx
	je	SET_TYPE_INDEX
	mov	word ptr es:[bp+OTYPE_BASE], bx
	mov	bx, word ptr ds:[NEXT_TYPE_INDEX]
	mov	word ptr es:[bp+OTYPE_INDEX], bx
	add	word ptr ds:[NEXT_TYPE_INDEX], 2
	retf

; NEW_OBJ_NEAR_PTR_TYPE, NEW_OBJ_FAR_PTR_TYPE, NEW_OBJ_NEAR32_PTR_TYPE, NEW_OBJ_FAR32_PTR_TYPE:
; object items (kinds 1Bh-1Eh) for a pointer type to the type BX (TD's types 15h, 16h, 18h, 19h),
; each given the next type index.
NEW_OBJ_NEAR_PTR_TYPE:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_NEAR_PTR_TYPE
; SET_TYPE_INDEX: a type item ES:BP finished: the type BX at +16h, the next type index
; (counted up by one) at +14h; also NEW_OBJ_ARRAY_TYPE's for a count under 10000h.
SET_TYPE_INDEX:	mov	word ptr es:[bp+OTYPE_BASE], bx
	mov	bx, word ptr ds:[NEXT_TYPE_INDEX]
	mov	word ptr es:[bp+OTYPE_INDEX], bx
	inc	word ptr ds:[NEXT_TYPE_INDEX]
	retf
NEW_OBJ_FAR_PTR_TYPE:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_FAR_PTR_TYPE
	jmp	SET_TYPE_INDEX
	retf
NEW_OBJ_NEAR32_PTR_TYPE:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_NEAR32_PTR_TYPE
	jmp	SET_TYPE_INDEX
NEW_OBJ_FAR32_PTR_TYPE:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_FAR32_PTR_TYPE
	jmp	SET_TYPE_INDEX

; NEW_TYPE_INDEXES: BX = two new type indexes (the second for its pointer).
NEW_TYPE_INDEXES:	mov	bx, word ptr ds:[NEXT_TYPE_INDEX]
	add	word ptr ds:[NEXT_TYPE_INDEX], 2
	retf

; RESERVE_ENTRY: unless PASSF_REPLAY (2) is set (the end-of-pass replay), an entry of kind 7
; (room reserved: BX, DX, CX) added to the segment AX's data stream at its +1Ch, pending data
; flushed around it; far.
RESERVE_ENTRY:	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@1
	push	cs
	call	HANDLE_ADDRESS
	push	es
	push	bp
	call	SEGMENT_FLUSH_PENDING
	push	dx
	mov	dx, 1
	push	cx
	call	OBJ_ALLOC
	pop	cx
	push	cs
	call	HANDLE_ADDRESS
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_ROOM
	mov	byte ptr es:[bp+SENT_PARAS], dl
	mov	di, bp
	add	di, 8
	mov	ax, bx
	stosw
	pop	ax
	stosw
	mov	ax, cx
	stosw
	sub	di, bp
	mov	word ptr es:[bp+SENT_USED], di
	push	cs
	call	ADDRESS_HANDLE
	pop	bp
	pop	es
	mov	word ptr es:[bp+DLIST_PENDING], ax
	call	SEGMENT_FLUSH_PENDING
@@1:	retf
; STORE_IN_PLACE: STORE_DATA_BYTES in the end-of-pass replay (PASSF_REPLAY): the CX bytes DS:SI
; written over the data entry (kind 3) already in the stream of the data list ES:BP that holds all
; of them at BX:DX (nothing written otherwise), the search starting at +1Ch (left at the entry
; reached) or the first entry (+0Ch), along each entry's +2.
STORE_IN_PLACE:	mov	ax, word ptr es:[bp+DLIST_PENDING]
	and	ax, ax
	jne	@@1
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	jmp	short @@6
@@1:	push	es
	push	bp
	push	cs
	call	HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_BYTES
	jne	@@5
	sub	bx, word ptr es:[bp+DENT_LOC]
	sbb	dx, word ptr es:[bp+DENT_LOC_HIGH]
	jb	@@2
	jne	@@4
	cmp	bx, word ptr es:[bp+DENT_COUNT]
	jae	@@4
	mov	di, bp
	add	di, bx
	add	di, 0Eh
	add	bx, cx
	cmp	word ptr es:[bp+DENT_COUNT], bx
	jb	@@2
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
@@2:	pop	bp
	pop	es
@@3:	retf
@@4:	add	bx, word ptr es:[bp+DENT_LOC]
	adc	dx, word ptr es:[bp+DENT_LOC_HIGH]
@@5:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	pop	bp
	pop	es
@@6:	and	ax, ax
	je	@@3
	mov	word ptr es:[bp+DLIST_PENDING], ax
	jmp	@@1
	even

; STORE_DATA_BYTES: CX emitted bytes (DS:SI) at BX:DX stored in the data list AX: for a segment,
; added to its pending data entry (+1Ch) up to 1F2h bytes, else in a new data entry (kind 3); for
; another list, a data entry of their own; in the end-of-pass replay, written in place
; (STORE_IN_PLACE); far.
STORE_DATA_BYTES:	push	cs
	call	HANDLE_ADDRESS
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	STORE_IN_PLACE
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_SEGMENT
	jne	@@1
	mov	ax, word ptr es:[bp+OSEG_PENDING]
	or	ax, ax
	je	@@3
	push	es
	push	bp
	push	cs
	call	HANDLE_ADDRESS
	sub	bx, word ptr es:[bp+DENT_LOC]
	mov	di, bp
	add	di, bx
	add	bx, cx
	cmp	bx, 1F2h
	ja	@@2
	add	di, 0Eh
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	sub	di, bp
	mov	word ptr es:[bp+DENT_COUNT], bx
	mov	word ptr es:[bp+SENT_USED], di
	pop	bp
	pop	es
	retf
@@1:	mov	di, dx
	mov	dx, cx
	add	dx, 1Dh
	shr	dx, 1
	shr	dx, 1
	shr	dx, 1
	shr	dx, 1
	call	@@4
	call	SEGMENT_FLUSH_PENDING
	retf
@@2:	add	bx, word ptr es:[bp+DENT_LOC]
	sub	bx, cx
	pop	bp
	pop	es
	call	SEGMENT_FLUSH_PENDING
@@3:	mov	di, dx
	mov	dx, 20h
	call	@@4
	retf
@@4:	push	es
	push	bp
	push	cx
	call	OBJ_ALLOC
	pop	cx
	push	cs
	call	HANDLE_ADDRESS
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_BYTES
	mov	byte ptr es:[bp+SENT_PARAS], dl
	push	di
	mov	di, bp
	add	di, 8
	mov	ax, bx
	stosw
	pop	ax
	stosw
	mov	ax, cx
	stosw
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	sub	di, bp
	mov	word ptr es:[bp+SENT_USED], di
	push	cs
	call	ADDRESS_HANDLE
	pop	bp
	pop	es
	mov	word ptr es:[bp+DLIST_PENDING], ax
	ret

; TRIM_PENDING_DATA: when the data list AX is a segment item (kind 0) with a pending data entry
; (+1Ch), cut that entry to end at the location BX: its byte count (+0Ch) becomes BX less its
; start (+8), and its used size (+6) follows. Otherwise it does nothing. Far. Its only caller is
; TRIM_DATA_AT_LOCATION, which PASS_RUN calls after each line with the location counter.
TRIM_PENDING_DATA:	push	cs
	call	HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_SEGMENT
	jne	@@1
	mov	ax, word ptr es:[bp+OSEG_PENDING]
	or	ax, ax
	je	@@1
	push	cs
	call	HANDLE_ADDRESS
	sub	bx, word ptr es:[bp+DENT_LOC]
	mov	di, bx
	add	di, 0Eh
	mov	word ptr es:[bp+DENT_COUNT], bx
	mov	word ptr es:[bp+SENT_USED], di
@@1:	retf
; FIXUP_NOT_FOUND: reached from FIXUP_FIND_BLOCK in the end-of-pass replay when the fixup at DX:BX
; lies before the fixup at DI of the fixup block ES:BP, so it is not in that block. DI is kept as
; the block's search position (+8), and the fixup is then added as a new one to the list's
; pending fixup block (FIXUP_ADD_SMALL).
FIXUP_NOT_FOUND:	mov	word ptr es:[bp+FIXB_SEARCH], di
	pop	di
; FIXUP_ADD_SMALL: NOTE_DATA_FIXUP's adding of the fixup to the stream ES:BP (popped): appended
; to the pending fixup entry +1Eh (FIXUP_APPEND) or a new one; a list whose +4 is not 0 gets
; its own.
FIXUP_ADD_SMALL:	pop	bp
	pop	es
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_SEGMENT
	jne	@@1
	mov	ax, word ptr es:[bp+OSEG_FIXUPS]
	and	ax, ax
	je	@@3
	push	es
	push	bp
	push	cs
	call	HANDLE_ADDRESS
	push	di
	mov	ax, word ptr es:[bp+SENT_USED]
	mov	di, bp
	add	di, ax
	add	ax, 9
	cmp	ax, 0D0h
	ja	@@2
	jmp	FIXUP_APPEND
@@1:	mov	ax, dx
	mov	dx, 2
	call	NEW_FIXUP_ENTRY
	call	SEGMENT_FLUSH_FIXUPS
	retf
@@2:	pop	di
	pop	bp
	pop	es
	call	SEGMENT_FLUSH_FIXUPS
@@3:	jmp	FIXUP_NEW_BLOCK
; FIXUP_FIND_BLOCK: NOTE_DATA_FIXUP's rewrite at a fixup entry ES:BP (kind 6): the 9-byte record
; at offset DX:BX, found from the cursor +8 on, rewritten with CL, DX:BX, SI and the stacked DI.
FIXUP_FIND_BLOCK:	push	di
	mov	di, word ptr es:[bp+SENT_USED]
	sub	di, 9
	mov	ax, word ptr es:[bp+di+FIX_LOC]
	sub	ax, bx
	mov	ax, word ptr es:[bp+di+FIX_LOC_HIGH]
	sbb	ax, dx
	jb	@@3
	mov	di, word ptr es:[bp+FIXB_SEARCH]
@@1:	cmp	bx, word ptr es:[bp+di+FIX_LOC]
	mov	ax, dx
	sbb	ax, word ptr es:[bp+di+FIX_LOC_HIGH]
	jb	FIXUP_NOT_FOUND
	jne	@@2
	cmp	bx, word ptr es:[bp+di+FIX_LOC]
	je	@@4
@@2:	add	di, 9
	jmp	@@1
@@3:	pop	di
	jmp	short FIXUP_ITEM_DONE
@@4:	mov	word ptr es:[bp+FIXB_SEARCH], di
	add	di, bp
	mov	al, cl
	stosb
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	mov	ax, si
	stosw
	pop	ax
	stosw
; FIXUP_FIND_DONE: pop the stream ES:BP, then a far return.
FIXUP_FIND_DONE:	pop	bp
	pop	es
; FIXUP_SEARCH_RETF: return (far): the end of FIXUP_FIND_DONE. FIXUP_LINK_NEXT also jumps here
; when FIXUP_IN_PLACE's search reaches the end of the stream.
FIXUP_SEARCH_RETF:	retf
; FIXUP_IN_PLACE: NOTE_DATA_FIXUP in the end-of-pass replay (PASSF_REPLAY): the fixup at BX:DX
; looked for among the stream ES:BP's data entries (kind 3) and fixup blocks (kind 6), the search
; starting at the last place (its cursor +1Ah) or the first entry (+0Ch): one already at BX:DX is
; rewritten, else it is added as a new fixup (FIXUP_ADD_SMALL).
FIXUP_IN_PLACE:	mov	ax, word ptr es:[bp+DLIST_SEARCH]
	and	ax, ax
	jne	FIXUP_NEXT_ITEM
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	jmp	short FIXUP_LINK_NEXT
; FIXUP_NEXT_ITEM: NOTE_DATA_FIXUP's rewrite at the entry AX: a fixup entry (kind 6) to
; FIXUP_FIND_BLOCK, a data entry (kind 3) to FIXUP_IN_DATA, any other passed by.
FIXUP_NEXT_ITEM:	push	es
	push	bp
	push	cs
	call	HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_FIXUPS
	je	FIXUP_FIND_BLOCK
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_BYTES
	je	FIXUP_IN_DATA
; FIXUP_ITEM_DONE: FIXUP_IN_PLACE's search going on to the entry's next (+2), the stream ES:BP
; popped.
FIXUP_ITEM_DONE:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	pop	bp
	pop	es
; FIXUP_LINK_NEXT: NOTE_DATA_FIXUP's rewrite: the next entry AX, if any, kept as the stream's
; cursor (+1Ah) and looked at (FIXUP_NEXT_ITEM); none: return.
FIXUP_LINK_NEXT:	and	ax, ax
	je	FIXUP_SEARCH_RETF
	mov	word ptr es:[bp+DLIST_SEARCH], ax
	jmp	FIXUP_NEXT_ITEM
; FIXUP_IN_DATA: NOTE_DATA_FIXUP's rewrite at a data entry (kind 3): offset DX:BX before it:
; done; within it: the fixup added (FIXUP_ADD_SMALL); past it: the pending fixups flushed, on
; to the next.
FIXUP_IN_DATA:	sub	bx, word ptr es:[bp+DENT_LOC]
	sbb	dx, word ptr es:[bp+DENT_LOC_HIGH]
	jb	FIXUP_FIND_DONE
	jne	@@1
	cmp	bx, word ptr es:[bp+DENT_COUNT]
	jae	@@1
	add	bx, word ptr es:[bp+DENT_LOC]
	adc	dx, word ptr es:[bp+DENT_LOC_HIGH]
	jmp	FIXUP_ADD_SMALL
@@1:	add	bx, word ptr es:[bp+DENT_LOC]
	adc	dx, word ptr es:[bp+DENT_LOC_HIGH]
	push	cs
	call	ADDRESS_HANDLE
	pop	bp
	pop	es
	push	ax
	call	SEGMENT_FLUSH_FIXUPS
	pop	ax
	push	es
	push	bp
	push	cs
	call	HANDLE_ADDRESS
	jmp	FIXUP_ITEM_DONE
; NOTE_DATA_FIXUP: note a fixup (9 bytes: CL its kind, DX:BX its location, SI and DI the object
; items it refers to) in the stream of the data list AX. For a segment item, the pending data
; entry is flushed first when more than 1F0h bytes of it are used. The fixup then goes at the end
; of the pending fixup block (+1Eh) while the block has room (at most 0D0h bytes). Otherwise the
; full block is flushed and a new one begun (FIXUP_FLUSH, FIXUP_NEW_BLOCK), and a new block is
; also begun when there is none. Another data list gets a fixup entry of its own
; (FIXUP_NEW_ENTRY). In the end-of-pass replay (PASSF_REPLAY), the fixup is looked for in
; place (FIXUP_IN_PLACE). Far.
NOTE_DATA_FIXUP:	push	cs
	call	HANDLE_ADDRESS
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	FIXUP_IN_PLACE
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_SEGMENT
	jne	FIXUP_NEW_ENTRY
	mov	ax, word ptr es:[bp+OSEG_PENDING]
	or	ax, ax
	je	@@1
	push	es
	push	bp
	push	cs
	call	HANDLE_ADDRESS
	cmp	word ptr es:[bp+SENT_USED], 1F0h
	pop	bp
	pop	es
	jbe	@@1
	push	di
	call	SEGMENT_FLUSH_PENDING
	pop	di
@@1:	mov	ax, word ptr es:[bp+OSEG_FIXUPS]
	or	ax, ax
	je	FIXUP_NEW_BLOCK
	push	es
	push	bp
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+SENT_USED]
	push	di
	mov	di, bp
	add	di, ax
	add	ax, 9
	cmp	ax, 0D0h
	ja	FIXUP_FLUSH
; FIXUP_APPEND: add a fixup as 9 bytes at DI, the end of the fixup block ES:BP, whose used size
; (+6) becomes AX. The bytes are CL, BX and DX (the location DX:BX), SI, and the caller's DI,
; which the caller pushed above the saved list ES:BP. ES:BP is popped back to the list; far return.
FIXUP_APPEND:	mov	word ptr es:[bp+SENT_USED], ax
	mov	al, cl
	stosb
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	mov	ax, si
	stosw
	pop	ax
	stosw
	pop	bp
	pop	es
	retf
; FIXUP_NEW_ENTRY: for a data list ES:BP that is not a segment item (from NOTE_DATA_FIXUP), the
; fixup gets a fixup entry of its own (NEW_FIXUP_ENTRY, 2 paragraphs), which is moved at once to
; the end of the list's stream (SEGMENT_FLUSH_LIST with DI 1Eh); far.
FIXUP_NEW_ENTRY:	mov	ax, dx
	mov	dx, 2
	call	NEW_FIXUP_ENTRY
	mov	di, 1Eh
	call	SEGMENT_FLUSH_LIST
	retf
; FIXUP_FLUSH: the pending fixup entry full: moved into the stream (SEGMENT_FLUSH_LIST of
; +1Eh), then FIXUP_NEW_BLOCK.
FIXUP_FLUSH:	pop	ax
	pop	bp
	pop	es
	push	ax
	mov	di, 1Eh
	call	SEGMENT_FLUSH_LIST
	pop	di
; FIXUP_NEW_BLOCK: the fixup put in a new fixup entry (NEW_FIXUP_ENTRY, 0Dh paragraphs), pending
; at +1Eh.
FIXUP_NEW_BLOCK:	mov	ax, dx
	mov	dx, 0Dh
	call	NEW_FIXUP_ENTRY
	retf

; NEW_FIXUP_ENTRY: see the comment at NEW_DATA_ENTRY, above.
NEW_FIXUP_ENTRY:	push	es
	push	bp
	push	ax
	push	cx
	call	OBJ_ALLOC
	pop	cx
	push	cs
	call	HANDLE_ADDRESS
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_FIXUPS
	mov	byte ptr es:[bp+SENT_PARAS], dl
	mov	dx, di
	mov	di, bp
	add	di, 8
	mov	ax, 0Ah
	stosw
	mov	al, cl
	stosb
	mov	ax, bx
	stosw
	pop	ax
	stosw
	mov	ax, si
	stosw
	mov	ax, dx
	stosw
	sub	di, bp
	mov	word ptr es:[bp+SENT_USED], di
	push	cs
	call	ADDRESS_HANDLE
	pop	bp
	pop	es
	mov	word ptr es:[bp+DLIST_FIXUPS], ax
	ret

; GROUP_ADD_SEGMENT: the segment item CX linked in at the head of the group item AX's list of
; segments (OGRP_SEGMENTS).
GROUP_ADD_SEGMENT:	push	cs
	call	HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+OGRP_SEGMENTS]
	mov	word ptr es:[bp+OGRP_SEGMENTS], cx
	push	ax
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
	mov	word ptr es:[bp+OSEG_GROUP_NEXT], ax
	retf

; FREE_OBJ_ITEM, FREE_OBJ_CHILDREN, OBJ_FREE_ALL: free an object item (with its data), an item's
; sub-items (+0Ch), or the whole list.
OBJ_FREE_ALL:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
@@1:	jcxz	@@2
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	push	word ptr es:[bp+OBJ_NEXT]
	call	FREE_OBJ_ITEM
	pop	cx
	jmp	@@1
@@2:	mov	ax, word ptr ds:[OBJ_POOL_SEG]
	mov	dx, word ptr ds:[OBJ_POOL_LEFT]
	and	dx, dx
	je	@@3
	mov	word ptr ds:[OBJ_POOL_LEFT], 0
	push	cs
	call	FREE_BLOCK
@@3:	retf

; FAR_FREE_OBJ_CHILDREN, FAR_OBJ_FILE_DONE: far entries.
FAR_FREE_OBJ_CHILDREN:	push	cs
	call	HANDLE_ADDRESS
	call	FREE_OBJ_CHILDREN
	retf

; OBJ_NEXT_PASS: before another pass, forget the open debug blocks (OBJ_DATA_BLOCK,
; DEBUG_STREAM_BLOCK and LINE_SEGMENT cleared). Keep only the object items for segments, groups,
; externals, communals, dependencies, and pointer and array types (kinds 0, 0Ah, 0Ch, 0Dh, 8,
; 1Bh-1Fh); the segments have their data streams freed (FREE_OBJ_CHILDREN) and their search
; position (OSEG_SEARCH) cleared. Every other item is unlinked and freed. Far.
OBJ_NEXT_PASS:	xor	ax, ax
	mov	word ptr ds:[OBJ_DATA_BLOCK], ax
	mov	word ptr ds:[DEBUG_STREAM_BLOCK], ax
	mov	word ptr ds:[LINE_SEGMENT], ax
	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
@@1:	jcxz	@@6
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	al, byte ptr es:[bp+OBJ_KIND]
	cmp	al, OBJK_SEGMENT
	je	@@8
	cmp	al, OBJK_GROUP
	je	@@7
	cmp	al, OBJK_EXTERN
	je	@@7
	cmp	al, OBJK_COMM
	je	@@7
	cmp	al, OBJK_DEPENDENCY
	je	@@7
	cmp	al, OBJK_NEAR_PTR_TYPE
	je	@@7
	cmp	al, OBJK_FAR_PTR_TYPE
	je	@@7
	cmp	al, OBJK_NEAR32_PTR_TYPE
	je	@@7
	cmp	al, OBJK_FAR32_PTR_TYPE
	je	@@7
	cmp	al, OBJK_ARRAY_TYPE
	je	@@7
	push	word ptr es:[bp+OBJ_NEXT]
	push	bp
	push	es
	mov	dx, word ptr es:[bp+OBJ_PREV]
	mov	cx, word ptr es:[bp+OBJ_NEXT]
	jcxz	@@2
	push	ds
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+OBJ_PREV], dx
	pop	ds
	jmp	short @@3
@@2:	mov	word ptr ds:[OBJ_ITEM_TAIL], dx
@@3:	and	dx, dx
	je	@@4
	push	ds
	mov	ax, dx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+OBJ_NEXT], cx
	pop	ds
	jmp	short @@5
@@4:	mov	word ptr ds:[OBJ_ITEM_HEAD], cx
@@5:	pop	es
	pop	bp
	call	FREE_OBJ_ITEM
	pop	cx
	jmp	@@1
@@6:	retf
@@7:	mov	cx, word ptr es:[bp+OBJ_NEXT]
	jmp	@@1
@@8:	call	FREE_OBJ_CHILDREN
	mov	word ptr es:[bp+OSEG_SEARCH], ax
	jmp	@@7

; OBJ_FREE_POOL: give the item pool's unused paragraphs ([OBJ_POOL_SEG], [OBJ_POOL_LEFT]) back to
; the heap. CF is clear when some were freed and set when there were none. Far.
OBJ_FREE_POOL:	mov	dx, word ptr ds:[OBJ_POOL_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[OBJ_POOL_LEFT], 0
	mov	ax, word ptr ds:[OBJ_POOL_SEG]
	push	cs
	call	FREE_BLOCK
	clc
	retf
@@1:	stc
	retf

; WRITE_OBJECT_MODULE: write the object file from the item list: each kind's records in OMF's
; order, through FOR_EACH_OF_KIND and the OBJ_WRITE_... routines.
WRITE_OBJECT_MODULE:	xor	ax, ax
	mov	word ptr ds:[SORTED_SEGMENT_HEAD], ax
	mov	word ptr ds:[SORTED_SEGMENT_TAIL], ax
	mov	word ptr ds:[THEADR_TEXT_PTR], si
	call	OBJ_FILE_INIT
	test	word ptr ds:[OPTION_FLAGS], OPTF_ALPHABETIC
	je	@@1
	call	ORDER_SEGMENTS
@@1:	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0
	mov	al, OBJK_MODULE
	mov	bx, offset OBJ_WRITE_MODULE
	call	FOR_EACH_OF_KIND
	cmp	byte ptr ds:[KIND_ITEM_WRITTEN], 0
	jne	@@2
	mov	si, word ptr ds:[THEADR_TEXT_PTR]
	call	WRITE_THEADR_TEXT
@@2:	cmp	byte ptr ds:[QDEBUG_MODULE_SET], 0
	jne	@@3
	mov	al, OBJK_DEPENDENCY
	mov	bx, offset OBJ_WRITE_DEPENDENCY
	call	FOR_EACH_OF_KIND
@@3:	xor	ax, ax
	xor	cl, cl
	call	WRITE_DEPENDENCY
	call	WRITE_EMPTY_LNAMES
	call	WRITE_DEBUG_VERSION
	mov	al, OBJK_DOSSEG
	mov	bx, offset WRITE_DOSSEG
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_INCLUDELIB
	mov	bx, offset OBJ_WRITE_INCLUDELIB
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_SEGMENT
	mov	bx, offset OBJ_WRITE_SEGMENT
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_GROUP
	mov	bx, offset OBJ_WRITE_GROUP
	call	FOR_EACH_OF_KIND
	call	END_EXTDEF
	mov	al, OBJK_EXTERN
	mov	bx, offset OBJ_WRITE_EXTERN
	call	FOR_EACH_OF_KIND
	call	FLUSH_PENDING_RECORD
	call	CLEAR_BEFORE_COMDEF
	mov	al, OBJK_SEGMENT
	mov	bx, offset OBJ_WRITE_VIRTUAL_SEGMENT
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_COMM
	mov	bx, offset OBJ_WRITE_COMM
	call	FOR_EACH_OF_KIND
	call	FLUSH_PENDING_RECORD
	mov	al, OBJK_PUBLIC
	mov	bx, offset OBJ_WRITE_PUBDEF
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_PUBLIC_REF
	mov	bx, offset OBJ_WRITE_LPUBDEF
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_PUBLICDLL
	mov	bx, offset OBJ_WRITE_PUBLICDLL
	call	FOR_EACH_OF_KIND
	cmp	byte ptr ds:[QDEBUG_MODULE_SET], 0
	jne	@@4
	call	WRITE_PASS_SEPARATOR
@@4:	call	OBJ_WRITE_DEBUG
	call	WRITE_DEBUG_STREAMS
	call	OBJ_WRITE_LINE_NUMBERS
	mov	al, OBJK_STACK_SYMBOL
	mov	bx, offset OBJ_WRITE_STACK_SYMBOL
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_TYPE_NAME
	mov	bx, offset OBJ_WRITE_TYPE_NAME
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_STATIC_SYMBOL
	mov	bx, offset OBJ_WRITE_STATIC_SYMBOL
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_SEGMENT
	mov	bx, offset OBJ_WRITE_SEGMENT_DATA
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_MODEND
	mov	bx, offset OBJ_WRITE_MODEND
	call	FOR_EACH_OF_KIND
	call	OBJ_FILE_CLOSE
	retf

; FAR_OBJ_FILE_DONE: see the comment at FAR_FREE_OBJ_CHILDREN, above.
FAR_OBJ_FILE_DONE:	call	OBJ_FILE_DONE
	retf

; SEGMENT_NEW_ENTRY: a new entry at the end of the segment ES:BP's data stream (+0Ch, +0Eh).
SEGMENT_NEW_ENTRY:	push	cx
	push	dx
	mov	dx, 2
	call	OBJ_ALLOC
	pop	dx
	push	si
	mov	cx, es
	mov	ds, cx
	mov	si, bp
	mov	cx, word ptr [si+DLIST_LAST]
	jcxz	@@1
	push	ax
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
	mov	word ptr es:[bp+OBJ_NEXT], ax
	jmp	short @@2
@@1:	mov	word ptr [si+DLIST_FIRST], ax
@@2:	mov	word ptr [si+DLIST_LAST], ax
	push	cs
	call	HANDLE_ADDRESS
	mov	word ptr es:[bp+OBJ_PREV], cx
	xor	cx, cx
	mov	word ptr es:[bp+OBJ_NEXT], cx
	mov	word ptr es:[bp+DLIST_PENDING], cx
	mov	word ptr es:[bp+DLIST_FIXUPS], cx
	mov	cx, ss
	mov	ds, cx
	pop	si
	pop	cx
	ret

; NEW_OBJ_ITEM: a new item (2 paragraphs from OBJ_ALLOC) at the end of the object module's list
; ([OBJ_ITEM_HEAD], OBJ_ITEM_TAIL). AX is the handle of its name (+6) and CL its length (+5); +1Ch
; and +1Eh are cleared. ES:BP = the item; the caller sets its kind (+4). The kinds, and the records
; OBJ_WRITE writes for them: 0 a segment (SEGDEF), 8 a dependency (COMENT E9h), 9 the module
; (THEADR), 0Ah a group (GRPDEF), 0Ch an external (EXTDEF), 10h DOSSEG (COMENT 9Eh), 11h
; INCLUDELIB (COMENT 9Fh).
NEW_OBJ_ITEM:	push	ax
	push	cx
	push	dx
	mov	dx, 2
	call	OBJ_ALLOC
	push	cs
	call	HANDLE_ADDRESS
	mov	cx, word ptr ds:[OBJ_ITEM_TAIL]
	push	cs
	call	ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr ds:[OBJ_ITEM_TAIL], dx
	mov	word ptr es:[bp+OBJ_PREV], cx
	mov	word ptr es:[bp+OBJ_NEXT], 0
	jcxz	@@1
	push	ds
	push	bp
	push	es
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+OBJ_NEXT], dx
	pop	es
	pop	bp
	pop	ds
	jmp	short @@2
@@1:	mov	word ptr ds:[OBJ_ITEM_HEAD], dx
@@2:	pop	dx
	xor	ax, ax
	mov	word ptr es:[bp+1Ch], ax
	mov	word ptr es:[bp+1Eh], ax
	pop	cx
	pop	ax
	mov	word ptr es:[bp+OBJ_NAME], ax
	mov	byte ptr es:[bp+OBJ_NAME_LENGTH], cl
	ret

; FREE_OBJ_CHILDREN: free the object item ES:BP's sub-items (the stream at +0Ch, each with
; FREE_OBJ_ITEM), and clear its stream ends (+0Ch, +0Eh), its size (+10h, +12h) and its pending
; entries (+1Ch, +1Eh). Returns AX = 0, which OBJ_NEXT_PASS stores as OSEG_SEARCH.
FREE_OBJ_CHILDREN:	mov	cx, word ptr es:[bp+DLIST_FIRST]
	push	es
	push	bp
@@1:	jcxz	@@2
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	push	word ptr es:[bp+OBJ_NEXT]
	call	FREE_OBJ_ITEM
	pop	cx
	jmp	@@1
@@2:	pop	bp
	pop	es
	xor	ax, ax
	mov	word ptr es:[bp+DLIST_FIRST], ax
	mov	word ptr es:[bp+DLIST_LAST], ax
	mov	word ptr es:[bp+DLIST_SIZE], ax
	mov	word ptr es:[bp+DLIST_SIZE_HIGH], ax
	mov	word ptr es:[bp+DLIST_FIXUPS], ax
	mov	word ptr es:[bp+DLIST_PENDING], ax
	ret

; FREE_OBJ_ITEM: see the comment at OBJ_FREE_ALL, above.
FREE_OBJ_ITEM:	mov	al, byte ptr es:[bp+OBJ_KIND]
	cmp	al, OBJK_BYTES
	jb	@@3
	cmp	al, OBJK_DEPENDENCY
	jb	@@2
@@1:	push	cs
	call	ADDRESS_HANDLE
	mov	dx, 2
	push	cs
	call	FREE_BLOCK
	ret
@@2:	push	cs
	call	ADDRESS_HANDLE
	mov	dl, byte ptr es:[bp+SENT_PARAS]
	xor	dh, dh
	push	cs
	call	FREE_BLOCK
	ret
@@3:	mov	cx, word ptr es:[bp+DLIST_FIRST]
@@4:	jcxz	@@1
	push	es
	push	bp
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	push	word ptr es:[bp+OBJ_NEXT]
	call	FREE_OBJ_ITEM
	pop	cx
	pop	bp
	pop	es
	jmp	@@4

; OBJ_ALLOC: DX paragraphs for an object item, from the item pool ([OBJ_POOL_SEG], [OBJ_POOL_LEFT]
; left).
OBJ_ALLOC:	cmp	word ptr ds:[OBJ_POOL_LEFT], dx
	jae	@@2
	push	dx
	mov	dx, word ptr ds:[OBJ_POOL_LEFT]
	and	dx, dx
	je	@@1
	mov	ax, word ptr ds:[OBJ_POOL_SEG]
	push	cs
	call	FREE_BLOCK
	mov	word ptr ds:[OBJ_POOL_LEFT], 0
@@1:	pop	dx
	mov	ax, dx
	mov	cx, 100h
	push	cs
	call	ALLOC_BLOCK
	mov	word ptr ds:[OBJ_POOL_LEFT], cx
	mov	word ptr ds:[OBJ_POOL_SEG], ax
@@2:	mov	ax, word ptr ds:[OBJ_POOL_SEG]
	add	word ptr ds:[OBJ_POOL_SEG], dx
	sub	word ptr ds:[OBJ_POOL_LEFT], dx
	ret

; SEGMENT_FLUSH_FIXUPS: put the data list ES:BP's pending fixup block (+1Eh) into its stream just
; before the entry at the end-of-pass replay's search position (+1Ah); the block becomes the list
; head (+0Ch) when that entry is first. The block is then shrunk to its contents (OBJ_SHRINK).
; Nothing is done when no block is pending.
SEGMENT_FLUSH_FIXUPS:	xor	ax, ax
	xchg	word ptr es:[bp+DLIST_FIXUPS], ax
	or	ax, ax
	je	@@3
	push	si
	push	cx
	mov	cx, es
	mov	ds, cx
	mov	si, bp
	push	cs
	call	HANDLE_ADDRESS
	mov	cx, word ptr [si+DLIST_SEARCH]
	mov	word ptr es:[bp+OBJ_NEXT], cx
	push	ax
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
	mov	cx, word ptr es:[bp+OBJ_PREV]
	mov	word ptr es:[bp+OBJ_PREV], ax
	jcxz	@@1
	push	ax
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
	mov	word ptr es:[bp+OBJ_NEXT], ax
	jmp	short @@2
@@1:	mov	word ptr [si+DLIST_FIRST], ax
@@2:	push	cs
	call	HANDLE_ADDRESS
	mov	word ptr es:[bp+OBJ_PREV], cx
	jmp	short OBJ_SHRINK
@@3:	ret

; SEGMENT_FLUSH_PENDING, SEGMENT_FLUSH_LIST: the segment ES:BP's pending entries (+1Eh, then +1Ch;
; or the list at DI) moved to the end of its data stream.
SEGMENT_FLUSH_PENDING:	mov	di, 1Eh
	call	SEGMENT_FLUSH_LIST
	mov	di, 1Ch
SEGMENT_FLUSH_LIST:	xor	ax, ax
	xchg	word ptr es:[bp+di], ax
	or	ax, ax
	je	OBJ_SHRINK_RET
	push	si
	push	cx
	mov	cx, es
	mov	ds, cx
	mov	si, bp
	mov	cx, word ptr [si+DLIST_LAST]
	jcxz	@@1
	push	ax
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
	mov	word ptr es:[bp+OBJ_NEXT], ax
	jmp	short @@2
@@1:	mov	word ptr [si+DLIST_FIRST], ax
@@2:	mov	word ptr [si+DLIST_LAST], ax
	push	cs
	call	HANDLE_ADDRESS
	mov	word ptr es:[bp+OBJ_PREV], cx
	mov	word ptr es:[bp+OBJ_NEXT], 0
; OBJ_SHRINK: the entry ES:BP now linked into the stream: its block cut to its used length
; (+6 in paragraphs, the new size kept in +5), the rest freed (FREE_BLOCK); ES:BP the segment again.
OBJ_SHRINK:	mov	ax, word ptr es:[bp+SENT_USED]
	add	ax, 0Fh
	mov	cl, 4
	shr	ax, cl
	push	dx
	mov	dx, ax
	xchg	byte ptr es:[bp+SENT_PARAS], dl
	push	ax
	push	cs
	call	ADDRESS_HANDLE
	mov	cx, ax
	mov	ax, ds
	mov	es, ax
	mov	bp, si
	mov	ax, ss
	mov	ds, ax
	pop	ax
	sub	dx, ax
	je	@@1
	add	ax, cx
	push	cs
	call	FREE_BLOCK
@@1:	pop	dx
	pop	cx
	pop	si
; OBJ_SHRINK_RET: return: the end of OBJ_SHRINK. SEGMENT_FLUSH_LIST also jumps here when there is
; no entry at ES:BP+DI (the word there is 0).
OBJ_SHRINK_RET:	ret

; FOR_EACH_OF_KIND_COPY: FOR_EACH_OF_KIND again (another copy in this module).
FOR_EACH_OF_KIND_COPY:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
@@1:	jcxz	@@3
	push	ax
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
	push	word ptr es:[bp+OBJ_NEXT]
	cmp	byte ptr es:[bp+OBJ_KIND], al
	jne	@@2
	push	ax
	push	bx
	call	bx
	pop	bx
	pop	ax
@@2:	pop	cx
	jmp	@@1
@@3:	ret
; OBJ_WRITE_DEPENDENCY: a dependency item's record (COMENT E9h): its name, file time and date,
; through WRITE_DEPENDENCY.
OBJ_WRITE_DEPENDENCY	label	near
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bx, word ptr es:[bp+ODEP_TIME]
	mov	dx, word ptr es:[bp+ODEP_DATE]
	mov	word ptr es:[bp+OBJ_INDEX], 0
	jmp	WRITE_DEPENDENCY
; OBJ_WRITE_INCLUDELIB: an INCLUDELIB item's record (COMENT 9Fh), through WRITE_INCLUDELIB.
OBJ_WRITE_INCLUDELIB	label	near
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	jmp	WRITE_INCLUDELIB

; OBJ_WRITE_LINE_NUMBERS, OBJ_WRITE_LINE_DELTAS: the line-number records. OBJ_WRITE_LINE_NUMBERS
; walks the line stream blocks (object items of kind 4, made by STREAM_NOTE_LINE) with
; OBJ_WRITE_LINE_DELTAS. When there were none and /zi (OPTF_SYMBOLS) is on, it writes
; instead the source file record (WRITE_SOURCE_FILE) of the first dependency item (kind 8),
; keeping its index at +8. OBJ_WRITE_LINE_DELTAS reads one block ES:BP. A nonzero byte is a step:
; its high nibble is added to the line and its low nibble to the offset. A 0 byte starts a full
; entry (source file item, segment, group, offset as two words, line); a change of file first
; writes that file's source file record (WRITE_SOURCE_FILE, its index kept at the item's +8). Each
; line is written by WRITE_LINE_ENTRY.
OBJ_WRITE_LINE_NUMBERS:	mov	word ptr ds:[LINE_SOURCE_FILE], 0
	call	CLEAR_PENDING_RECORD
	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0
	mov	bx, offset OBJ_WRITE_LINE_DELTAS
	mov	al, OBJK_LINES
	call	FOR_EACH_OF_KIND
	call	FLUSH_PENDING_RECORD
	cmp	byte ptr ds:[KIND_ITEM_WRITTEN], 0
	je	@@1
	ret
@@1:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	je	@@4
	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
@@2:	jcxz	@@4
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_DEPENDENCY
	je	@@3
	mov	cx, word ptr es:[bp+OBJ_NEXT]
	jmp	@@2
@@3:	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bx, word ptr es:[bp+ODEP_TIME]
	mov	dx, word ptr es:[bp+ODEP_DATE]
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	call	WRITE_SOURCE_FILE
	pop	bp
	pop	es
	mov	word ptr es:[bp+OBJ_INDEX], ax
@@4:	ret
OBJ_WRITE_LINE_DELTAS	label	near
	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0FFh
	mov	si, bp
	add	si, 8
	mov	cx, word ptr es:[bp+SENT_USED]
	add	cx, bp
	cmp	cx, si
	je	@@6
@@5:	push	cx
	mov	al, byte ptr es:[si]
	inc	si
	and	al, al
	je	@@7
	mov	bl, al
	and	ax, 0Fh
	add	word ptr ds:[LINE_OFFSET], ax
	adc	word ptr ds:[LINE_OFFSET+2], 0
	mov	cl, 4
	shr	bl, cl
	and	bx, 0Fh
	add	word ptr ds:[LINE_NUMBER], bx
	jmp	short @@9
@@6:	ret
@@7:	mov	ax, word ptr es:[si]
	cmp	ax, word ptr ds:[LINE_SOURCE_FILE]
	je	@@8
	mov	word ptr ds:[LINE_SOURCE_FILE], ax
	push	es
	push	bp
	push	si
	call	FLUSH_PENDING_RECORD
	mov	ax, word ptr ds:[LINE_SOURCE_FILE]
	push	cs
	call	HANDLE_ADDRESS
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bx, word ptr es:[bp+ODEP_TIME]
	mov	dx, word ptr es:[bp+ODEP_DATE]
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	call	WRITE_SOURCE_FILE
	pop	bp
	pop	es
	mov	word ptr es:[bp+OBJ_INDEX], ax
	call	CLEAR_PENDING_RECORD
	pop	si
	pop	bp
	pop	es
@@8:	mov	ax, word ptr es:[si+LNE_SEGMENT]
	mov	word ptr ds:[LINE_SEGMENT], ax
	mov	ax, word ptr es:[si+LNE_GROUP]
	mov	word ptr ds:[LINE_GROUP], ax
	mov	ax, word ptr es:[si+LNE_OFFSET]
	mov	word ptr ds:[LINE_OFFSET], ax
	mov	ax, word ptr es:[si+LNE_OFFSET_HIGH]
	mov	word ptr ds:[LINE_OFFSET+2], ax
	mov	ax, word ptr es:[si+LNE_LINE]
	mov	word ptr ds:[LINE_NUMBER], ax
	add	si, 0Ch
@@9:	call	WRITE_LINE_ENTRY
	pop	cx
	cmp	si, cx
	je	@@10
	jmp	@@5
@@10:	ret

; WRITE_DEBUG_STREAMS: the debug entry stream (object items of kind 5): ?DEBUG C records and ?DEBUG
; L lines, scopes (PROC/ENDP and ?DEBUG B/E), and local symbol records for labels, frame items and
; structure names; each entry written by its handler in the table DEBUG_STREAM_HANDLERS.
WRITE_DEBUG_STREAMS:	call	CLEAR_PENDING_RECORD
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0
	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
@@1:	jcxz	@@3
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_DEBUG_STREAM
	je	@@4
@@2:	mov	cx, word ptr es:[bp+OBJ_NEXT]
	jmp	@@1
@@3:	jmp	END_LINE_RECORD
@@4:	mov	si, bp
	add	si, 8
@@5:	mov	cx, word ptr es:[bp+SENT_USED]
	add	cx, bp
	cmp	si, cx
	je	@@2
	mov	bl, byte ptr es:[si]
	xor	bh, bh
	shl	bx, 1
	call	word ptr [bx+DEBUG_STREAM_HANDLERS]	; (*1)
	jmp	@@5

; STREAM_COMMENT, STREAM_COMMENT_END: entries 0 and 1: a ?DEBUG C record's bytes (given in hex
; text) added to the pending record; the record ended.
STREAM_COMMENT:	call	END_LINES
	mov	ax, word ptr es:[si+DQC_TEXT]
	mov	cl, byte ptr es:[si+DQC_LENGTH]
	add	si, 4
	push	si
	push	es
	push	bp
	call	WRITE_HEX_BYTES
	pop	bp
	pop	es
	pop	si
	ret
STREAM_COMMENT_END:	push	si
	push	es
	push	bp
	call	FLUSH_PENDING_RECORD
	pop	bp
	pop	es
	pop	si
	add	si, 1
	jmp	CLEAR_PENDING_RECORD

; STREAM_BEGIN_SCOPE, STREAM_END_SCOPE: entries 4 and 5 (made by DEBUG_ENTRY_BEGIN_SCOPE and
; DEBUG_ENTRY_END_SCOPE). STREAM_BEGIN_SCOPE first looks ahead, across later kind 5 blocks. When
; nothing but nested begin and end pairs comes before its matching end, the scope is empty and is
; skipped whole, with ES:SI left past its end entry and nothing written. Otherwise it writes the
; scope-begin record (WRITE_BEGIN_SCOPE: AX the index (+8) of the entry's data list, BX:DX the
; offset). STREAM_END_SCOPE writes the scope-end record (WRITE_END_SCOPE_AT, offset BX:DX). Each,
; when it writes its record, first ends the pending record (END_LINE_RECORD) and afterwards leaves
; no line record open (LINES_RECORD_OPEN 0).
STREAM_BEGIN_SCOPE:	push	es
	push	bp
	push	si
	xor	cx, cx
@@6:	mov	al, byte ptr es:[si]
	cmp	al, 4
	je	@@8
	cmp	al, 5
	je	@@9
@@7:	pop	si
	pop	bp
	pop	es
	call	END_LINE_RECORD
	mov	ax, word ptr es:[si+DSCOPE_LIST]
	mov	bx, word ptr es:[si+DSCOPE_OFFSET]
	mov	dx, word ptr es:[si+DSCOPE_OFFSET_HIGH]
	add	si, 7
	push	es
	push	bp
	push	si
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+OBJ_INDEX]
	call	WRITE_BEGIN_SCOPE
	pop	si
	pop	bp
	pop	es
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0
	jmp	CLEAR_PENDING_RECORD
@@8:	add	si, 7
	inc	cx
	jmp	short @@10
@@9:	add	si, 5
	dec	cx
	jne	@@10
	pop	ax
	pop	ax
	pop	ax
	ret
@@10:	mov	ax, word ptr es:[bp+SENT_USED]
	add	ax, bp
	cmp	si, ax
	jne	@@6
@@11:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	and	ax, ax
	je	@@7
	push	cs
	call	HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_DEBUG_STREAM
	jne	@@11
	mov	si, bp
	add	si, 8
	jmp	@@6
STREAM_END_SCOPE:	call	END_LINE_RECORD
	mov	bx, word ptr es:[si+DSEND_OFFSET]
	mov	dx, word ptr es:[si+DSEND_OFFSET_HIGH]
	add	si, 5
	push	es
	push	bp
	push	si
	call	WRITE_END_SCOPE_AT
	pop	si
	pop	bp
	pop	es
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0
	jmp	CLEAR_PENDING_RECORD

; STREAM_STATIC_SYMBOL, STREAM_STACK_SYMBOL, STREAM_TYPE_NAME: entries 6, 7 and 8: local symbols
; records.
STREAM_STATIC_SYMBOL:	call	END_LINE_RECORD
	xor	di, di
	mov	cx, word ptr es:[si+DLOC_GROUP]
	cmp	cx, word ptr es:[si+DLOC_SEGMENT]
	je	@@12
	push	es
	push	bp
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
	pop	bp
	pop	es
@@12:	push	es
	push	bp
	push	si
	mov	bx, word ptr es:[si+DLOC_OFFSET]
	mov	dx, word ptr es:[si+DLOC_OFFSET_HIGH]
	mov	bp, word ptr es:[si+DLOC_TYPE]
	mov	ax, word ptr es:[si+DLOC_NAME]
	mov	cl, byte ptr es:[si+DLOC_NAME_LENGTH]
	mov	ch, byte ptr es:[si+DLOC_NAME_LENGTH+1]
	push	ax
	push	bp
	mov	ax, word ptr es:[si+DLOC_SEGMENT]
	push	cs
	call	HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	pop	bp
	pop	ax
	call	WRITE_STATIC_SYMBOL
	pop	si
	pop	bp
	pop	es
	add	si, 0Fh
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0
	jmp	CLEAR_PENDING_RECORD
STREAM_STACK_SYMBOL:	call	END_LINE_RECORD
	push	es
	push	bp
	mov	bx, word ptr es:[si+DSYM_OFFSET]
	mov	dx, word ptr es:[si+DSYM_OFFSET_HIGH]
	mov	bp, word ptr es:[si+DSYM_TYPE]
	mov	ax, word ptr es:[si+DSYM_NAME]
	mov	cl, byte ptr es:[si+DSYM_NAME_LENGTH]
	add	si, 0Ah
	push	si
	call	WRITE_STACK_SYMBOL
	pop	si
	pop	bp
	pop	es
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0
	jmp	CLEAR_PENDING_RECORD
STREAM_TYPE_NAME:	call	END_LINE_RECORD
	push	es
	push	bp
	mov	bp, word ptr es:[si+DSYM_TYPE]
	mov	ax, word ptr es:[si+DSYM_NAME]
	mov	cl, byte ptr es:[si+DSYM_NAME_LENGTH]
	add	si, 6
	push	si
	call	WRITE_TYPE_NAME
	pop	si
	pop	bp
	pop	es
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0
	jmp	CLEAR_PENDING_RECORD

; STREAM_LINE, STREAM_LINE_STEP: entries 2 and 3: a line number and its offset (with the group and
; segment), or a step to the next (line and offset increments, a byte each), written as a line
; entry.
STREAM_LINE:	call	START_LINES
	mov	ax, word ptr es:[si+DLINE_GROUP]
	mov	word ptr ds:[LINE_GROUP], ax
	mov	ax, word ptr es:[si+DLINE_SEGMENT]
	mov	word ptr ds:[LINE_SEGMENT], ax
	mov	ax, word ptr es:[si+DLINE_LINE]
	mov	word ptr ds:[LINE_NUMBER], ax
	mov	ax, word ptr es:[si+DLINE_OFFSET]
	mov	word ptr ds:[LINE_OFFSET], ax
	mov	ax, word ptr es:[si+DLINE_OFFSET_HIGH]
	mov	word ptr ds:[LINE_OFFSET+2], ax
	add	si, 0Bh
	jmp	short WRITE_LINE_ENTRY
STREAM_LINE_STEP:	call	START_LINES
	mov	al, byte ptr es:[si+DSTEP_LINE]
	xor	ah, ah
	add	word ptr ds:[LINE_NUMBER], ax
	mov	al, byte ptr es:[si+DSTEP_OFFSET]
	add	word ptr ds:[LINE_OFFSET], ax
	adc	word ptr ds:[LINE_OFFSET+2], 0
	add	si, 3
	jmp	short WRITE_LINE_ENTRY

; END_LINE_RECORD, END_LINES, START_LINES: the pending record flushed before another kind of
; record; or ended if it holds line numbers ([LINES_RECORD_OPEN]); or a line-number record begun.
END_LINE_RECORD:	push	si
	push	es
	push	bp
	cmp	byte ptr ds:[LINES_RECORD_OPEN], 0
	je	@@1
	call	FLUSH_PENDING_RECORD
	jmp	short @@2
@@1:	call	FLUSH_PENDING_RECORD
@@2:	pop	bp
	pop	es
	pop	si
	ret
END_LINES:	cmp	byte ptr ds:[LINES_RECORD_OPEN], 0
	je	@@1
	push	si
	push	es
	push	bp
	call	FLUSH_PENDING_RECORD
	pop	bp
	pop	es
	pop	si
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0
	jmp	CLEAR_PENDING_RECORD
@@1:	ret
START_LINES:	cmp	byte ptr ds:[LINES_RECORD_OPEN], 0
	jne	@@1
	push	si
	push	es
	push	bp
	call	FLUSH_PENDING_RECORD
	pop	bp
	pop	es
	pop	si
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0FFh
	jmp	CLEAR_PENDING_RECORD
@@1:	ret

; WRITE_LINE_ENTRY: the current line ([LINE_OFFSET] offset, [LINE_NUMBER] line) in the line-number
; record of segment [LINE_SEGMENT] (group [LINE_GROUP]).
WRITE_LINE_ENTRY:	push	es
	push	bp
	push	si
	mov	bx, word ptr ds:[LINE_OFFSET]
	mov	dx, word ptr ds:[LINE_OFFSET+2]
	mov	ax, word ptr ds:[LINE_NUMBER]
	mov	si, word ptr ds:[LINE_SEGMENT]
	mov	di, word ptr ds:[LINE_GROUP]
	cmp	si, di
	push	ax
	je	@@1
	mov	ax, di
	push	cs
	call	HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
	jmp	short @@2
@@1:	xor	di, di
@@2:	mov	ax, si
	push	cs
	call	HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	pop	ax
	call	WRITE_LINNUM_ENTRY
	pop	si
	pop	bp
	pop	es
	ret

; OBJ_WRITE_DEBUG: with debug information (/zi), first the compile-parameters record
; (WRITE_PREDEFINED_TYPES). Then, in list order, the type records of the type items: array types
; (1Fh, WRITE_ARRAY_TYPE), pointer types (1Bh-1Eh: WRITE_NEAR_PTR_TYPE, _5, _6, _7), structure or
; record types (19h, WRITE_STRUCTURE_TYPE) and union types (1Ah, WRITE_UNION_TYPE). A structure,
; record or union type is written after its member records: the record fields (18h,
; WRITE_RECORD_FIELD) and structure members (17h, WRITE_STRUC_MEMBER) that come before it in the
; list since the previous one, ended by END_STRUC_MEMBERS. LINE_NUMBER is borrowed as the cursor of
; that member walk.
OBJ_WRITE_DEBUG:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	je	@@1
	call	WRITE_PREDEFINED_TYPES
@@1:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
	mov	word ptr ds:[LINE_NUMBER], cx
@@2:	jcxz	@@4
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	al, byte ptr es:[bp+OBJ_KIND]
	push	es
	push	bp
	cmp	al, OBJK_ARRAY_TYPE
	je	@@5
	cmp	al, OBJK_NEAR_PTR_TYPE
	je	@@6
	cmp	al, OBJK_FAR_PTR_TYPE
	je	@@7
	cmp	al, OBJK_NEAR32_PTR_TYPE
	je	@@8
	cmp	al, OBJK_FAR32_PTR_TYPE
	je	@@9
	cmp	al, OBJK_STRUC_TYPE
	je	@@11
	cmp	al, OBJK_UNION_TYPE
	je	@@12
@@3:	pop	bp
	pop	es
	mov	cx, word ptr es:[bp+OBJ_NEXT]
	jmp	@@2
@@4:	ret
@@5:	mov	bx, word ptr es:[bp+OTYPE_BASE]
	mov	ax, word ptr es:[bp+OTYPE_COUNT]
	mov	dx, word ptr es:[bp+OTYPE_COUNT_HIGH]
	mov	bp, word ptr es:[bp+OTYPE_INDEX]
	call	WRITE_ARRAY_TYPE
	jmp	@@3
@@6:	mov	si, offset WRITE_NEAR_PTR_TYPE
	jmp	short @@10
@@7:	mov	si, offset WRITE_FAR_PTR_TYPE
	jmp	short @@10
@@8:	mov	si, offset WRITE_NEAR32_PTR_TYPE
	jmp	short @@10
@@9:	mov	si, offset WRITE_FAR32_PTR_TYPE
@@10:	mov	bx, word ptr es:[bp+OTYPE_BASE]
	mov	bp, word ptr es:[bp+OTYPE_INDEX]
	call	si
	jmp	@@3
@@11:	mov	si, offset WRITE_STRUCTURE_TYPE
	jmp	short @@13
@@12:	mov	si, offset WRITE_UNION_TYPE
@@13:	push	si
	call	CLEAR_PENDING_RECORD
	push	cs
	call	ADDRESS_HANDLE
@@14:	mov	cx, word ptr ds:[LINE_NUMBER]
	push	ax
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
	mov	dx, word ptr es:[bp+OBJ_NEXT]
	mov	word ptr ds:[LINE_NUMBER], dx
	cmp	ax, cx
	je	@@16
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_RECORD_FIELD
	jne	@@15
	push	ax
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bl, byte ptr es:[bp+OFLD_WIDTH]
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	call	WRITE_RECORD_FIELD
	pop	ax
	jmp	@@14
@@15:	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_STRUC_MEMBER
	jne	@@14
	push	ax
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bx, word ptr es:[bp+OMEM_OFFSET]
	mov	dx, word ptr es:[bp+OMEM_OFFSET_HIGH]
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	call	WRITE_STRUC_MEMBER
	pop	ax
	jmp	@@14
@@16:	push	ax
	call	END_STRUC_MEMBERS
	pop	ax
	push	cs
	call	HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bx, word ptr es:[bp+OSTR_SIZE]
	mov	dx, word ptr es:[bp+OSTR_SIZE_HIGH]
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	pop	si
	call	si
	jmp	@@3
; OBJ_WRITE_STATIC_SYMBOL: an item of kind 14h written as Turbo Debugger's local symbol record
; (WRITE_STATIC_SYMBOL), with the indexes of the items at +0Ah and +10h (segment and group,
; inferred).
OBJ_WRITE_STATIC_SYMBOL	label	near
	xor	di, di
	mov	cx, word ptr es:[bp+OLOC_GROUP]
	cmp	cx, word ptr es:[bp+OLOC_SEGMENT]
	je	@@17
	push	es
	push	bp
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
	pop	bp
	pop	es
@@17:	mov	bx, word ptr es:[bp+OLOC_OFFSET]
	mov	dx, word ptr es:[bp+OLOC_OFFSET_HIGH]
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OLOC_SEGMENT]
	push	cs
	call	HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	xor	ch, ch
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	jmp	WRITE_STATIC_SYMBOL
; OBJ_WRITE_STACK_SYMBOL, OBJ_WRITE_TYPE_NAME: object items of kinds 15h and 16h: Turbo Debugger's
; local symbol records.
OBJ_WRITE_STACK_SYMBOL	label	near
	mov	bx, word ptr es:[bp+OLOC_OFFSET]
	mov	dx, word ptr es:[bp+OLOC_OFFSET_HIGH]
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	jmp	WRITE_STACK_SYMBOL
OBJ_WRITE_TYPE_NAME	label	near
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	jmp	WRITE_TYPE_NAME

; ORDER_SEGMENTS: with /a (alphabetic segment order), the segment items sorted by name.
ORDER_SEGMENTS:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
	jcxz	@@6
@@1:	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_SEGMENT
	je	@@4
@@2:	mov	cx, word ptr es:[bp+OBJ_NEXT]
@@3:	jcxz	@@5
	jmp	@@1
@@4:	test	byte ptr es:[bp+OSEG_ATTR], 2
	jne	@@2
	call	@@19
	push	cs
	call	ADDRESS_HANDLE
	mov	dx, ax
	push	cx
	call	@@7
	pop	cx
	jmp	@@3
@@5:	mov	ax, word ptr ds:[SORTED_SEGMENT_HEAD]
	and	ax, ax
	je	@@6
	xchg	word ptr ds:[OBJ_ITEM_HEAD], ax
	push	ax
	mov	ax, word ptr ds:[SORTED_SEGMENT_TAIL]
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
	mov	word ptr es:[bp+OBJ_NEXT], ax
	and	ax, ax
	je	@@6
	push	ax
	push	cs
	call	ADDRESS_HANDLE
	mov	cx, ax
	pop	ax
	push	cs
	call	HANDLE_ADDRESS
	mov	word ptr es:[bp+OBJ_PREV], cx
@@6:	ret
@@7:	mov	cx, word ptr ds:[SORTED_SEGMENT_HEAD]
@@8:	jcxz	@@9
	push	cx
	push	dx
	mov	ax, cx
	call	@@14
	pop	dx
	pop	cx
	jae	@@9
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	cx, word ptr es:[bp+OBJ_NEXT]
	jmp	@@8
@@9:	mov	ax, dx
	push	cs
	call	HANDLE_ADDRESS
	push	bp
	push	es
	push	cs
	call	ADDRESS_HANDLE
	mov	dx, ax
	jcxz	@@10
	push	ds
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	ax, word ptr ds:[bp+OBJ_PREV]
	mov	word ptr ds:[bp+OBJ_PREV], dx
	pop	ds
	jmp	short @@11
@@10:	mov	ax, word ptr ds:[SORTED_SEGMENT_TAIL]
	mov	word ptr ds:[SORTED_SEGMENT_TAIL], dx
@@11:	and	ax, ax
	je	@@12
	push	ds
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+OBJ_NEXT], dx
	pop	ds
	jmp	short @@13
@@12:	mov	word ptr ds:[SORTED_SEGMENT_HEAD], dx
@@13:	pop	es
	pop	bp
	mov	word ptr es:[bp+OBJ_PREV], ax
	mov	word ptr es:[bp+OBJ_NEXT], cx
	ret
@@14:	push	cs
	call	HANDLE_ADDRESS
	call	@@18
	push	es
	mov	si, di
	mov	bx, cx
	mov	ax, dx
	push	cs
	call	HANDLE_ADDRESS
	call	@@18
	pop	ds
	cmp	cx, bx
	mov	bh, cl
	jb	@@15
	mov	cl, bl
@@15:	repe cmpsb
	je	@@17
@@16:	mov	ax, ss
	mov	ds, ax
	ret
@@17:	cmp	bl, bh
	jmp	@@16
@@18:	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	ch, 0
	push	cs
	call	SMALL_HANDLE_ADDRESS
	ret
@@19:	push	bp
	push	es
	mov	dx, word ptr es:[bp+OBJ_PREV]
	mov	cx, word ptr es:[bp+OBJ_NEXT]
	jcxz	@@20
	push	ds
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+OBJ_PREV], dx
	pop	ds
	jmp	short @@21
@@20:	mov	word ptr ds:[OBJ_ITEM_TAIL], dx
@@21:	and	dx, dx
	je	@@22
	push	ds
	mov	ax, dx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+OBJ_NEXT], cx
	pop	ds
	jmp	short @@23
@@22:	mov	word ptr ds:[OBJ_ITEM_HEAD], cx
@@23:	pop	es
	pop	bp
	ret
; OBJ_WRITE_MODULE, OBJ_WRITE_DEPENDENCY, OBJ_WRITE_INCLUDELIB, OBJ_WRITE_GROUP, OBJ_WRITE_EXTERN,
; OBJ_WRITE_SEGMENT, OBJ_WRITE_VIRTUAL_SEGMENT: write an object item's records, called by
; WRITE_OBJECT_MODULE through FOR_EACH_OF_KIND. OBJ_WRITE_MODULE writes the module's THEADR
; (WRITE_THEADR) and sets KIND_ITEM_WRITTEN. OBJ_WRITE_SEGMENT writes, for a segment without
; OSEG_ATTR bit 1, its LNAMES and SEGDEF (WRITE_LNAMES_SEGDEF: name, frame, class, attributes,
; size), keeping its index at +8. OBJ_WRITE_GROUP writes a group's GRPDEF with its segments'
; indexes, keeping its index at +8. OBJ_WRITE_VIRTUAL_SEGMENT writes a segment with OSEG_ATTR bit 1
; (placed in the segment OSEG_FRAME) as a COMDEF entry (WRITE_COMDEF with CH 2: the outer
; segment's index as the type, its size as the length), keeping its index ORed with 4000h at +8.
OBJ_WRITE_MODULE	label	near
	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0FFh
	mov	dx, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	jmp	WRITE_THEADR
OBJ_WRITE_SEGMENT	label	near
	mov	dl, byte ptr es:[bp+OSEG_ATTR]
	test	dl, 2
	jne	@@24
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bx, word ptr es:[bp+OSEG_FRAME]
	mov	si, word ptr es:[bp+OSEG_CLASS]
	mov	dh, byte ptr es:[bp+OSEG_CLASS_LENGTH]
	mov	di, word ptr es:[bp+OSEG_SIZE]
	mov	bp, word ptr es:[bp+OSEG_SIZE_HIGH]
	call	WRITE_LNAMES_SEGDEF
	pop	bp
	pop	es
	mov	word ptr es:[bp+OBJ_INDEX], ax
@@24:	ret
OBJ_WRITE_GROUP	label	near
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	call	WRITE_GRPDEF
	pop	bp
	pop	es
	mov	word ptr es:[bp+OBJ_INDEX], ax
	mov	cx, word ptr es:[bp+OGRP_SEGMENTS]
@@25:	jcxz	@@26
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_INDEX]
	call	WRITE_GROUP_MEMBER
	pop	bp
	pop	es
	mov	cx, word ptr es:[bp+OSEG_GROUP_NEXT]
	jmp	@@25
@@26:	jmp	END_GROUP_RECORD
; OBJ_WRITE_COMM: write a communal variable's COMDEF entry (WRITE_COMDEF): its name; CH 1 for FAR
; when OCOMM_FAR (+14h) is set, else 0 for NEAR; the element count DX:BX (+0Ch, +0Eh); and the
; element size DI:SI (+10h, +12h). The external index it gets is kept at +8.
OBJ_WRITE_COMM	label	near
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	ch, byte ptr es:[bp+OCOMM_FAR]
	and	ch, ch
	je	@@27
	mov	ch, 1
@@27:	mov	bx, word ptr es:[bp+OCOMM_COUNT]
	mov	dx, word ptr es:[bp+OCOMM_COUNT_HIGH]
	mov	si, word ptr es:[bp+OCOMM_SIZE]
	mov	di, word ptr es:[bp+OCOMM_SIZE_HIGH]
	call	WRITE_COMDEF
	pop	bp
	pop	es
	mov	word ptr es:[bp+OBJ_INDEX], ax
	ret
OBJ_WRITE_VIRTUAL_SEGMENT	label	near
	test	byte ptr es:[bp+OSEG_ATTR], 2
	je	@@28
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	ch, 2
	mov	si, word ptr es:[bp+OSEG_SIZE]
	mov	di, word ptr es:[bp+OSEG_SIZE_HIGH]
	mov	ax, word ptr es:[bp+OSEG_FRAME]
	push	cs
	call	HANDLE_ADDRESS
	mov	bx, word ptr es:[bp+OBJ_INDEX]
	call	WRITE_COMDEF
	pop	bp
	pop	es
	or	ax, 4000h
	mov	word ptr es:[bp+OBJ_INDEX], ax
@@28:	ret
; OBJ_WRITE_EXTERN: an external's EXTDEF (index kept at +8); with /zi (OPTF_SYMBOLS) also its
; type record (WRITE_EXTERNAL_TYPE).
OBJ_WRITE_EXTERN	label	near
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	call	WRITE_EXTDEF
	pop	bp
	pop	es
	mov	word ptr es:[bp+OBJ_INDEX], ax
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@29
	ret
@@29:	push	es
	push	bp
	call	FLUSH_PENDING_RECORD
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OEXT_TYPE]
	call	WRITE_EXTERNAL_TYPE
	jmp	END_EXTDEF
; OBJ_WRITE_PUBLICDLL, OBJ_WRITE_LPUBDEF: object items of kind 12h (a PUBLICDLL: PUBDEF and EXPDEF)
; and 13h (a symbol a fixup refers to that is not public: an LPUBDEF, B6h, a local public); kind
; 0Bh, a public, is written by OBJ_WRITE_PUBDEF just after.
OBJ_WRITE_PUBLICDLL	label	near
	push	es
	push	bp
	call	@@30
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	jmp	WRITE_EXPDEF
OBJ_WRITE_PUBDEF	label	near	; a public's PUBDEF (object items of kind 0Bh, FOR_EACH_OF_KIND's routine BX)
@@30:	xor	si, si
	xor	di, di
	mov	cx, word ptr es:[bp+OPUB_SEGMENT]
	jcxz	@@32
	mov	dx, word ptr es:[bp+OPUB_GROUP]
	push	es
	push	bp
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	cmp	dx, cx
	je	@@31
	mov	ax, dx
	push	cs
	call	HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
@@31:	pop	bp
	pop	es
@@32:	mov	bx, word ptr es:[bp+OPUB_OFFSET]
	mov	dx, word ptr es:[bp+OPUB_OFFSET_HIGH]
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	push	es
	push	bp
	call	WRITE_PUBDEF
	pop	bp
	pop	es
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@33
	ret
@@33:	mov	ax, word ptr es:[bp+OPUB_NUMBER]
	jmp	WRITE_PUBLIC_TYPE
OBJ_WRITE_LPUBDEF	label	near
	xor	si, si
	xor	di, di
	mov	cx, word ptr es:[bp+OPUB_SEGMENT]
	jcxz	@@35
	mov	dx, word ptr es:[bp+OPUB_GROUP]
	push	es
	push	bp
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	cmp	dx, cx
	je	@@34
	mov	ax, dx
	push	cs
	call	HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
@@34:	pop	bp
	pop	es
@@35:	mov	bx, word ptr es:[bp+OPUB_OFFSET]
	mov	dx, word ptr es:[bp+OPUB_OFFSET_HIGH]
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	jmp	WRITE_LPUBDEF
; OBJ_WRITE_MODEND: the object item of kind 0Eh (END and its start address) as the MODEND record.
OBJ_WRITE_MODEND	label	near
	cmp	byte ptr es:[bp+OMOD_TYPE], 0
	je	@@36
	mov	bx, DEBUG_STREAM_DATA
	mov	ax, word ptr es:[bp+OMOD_FRAME]
	mov	dx, word ptr es:[bp+OMOD_TARGET]
	push	es
	push	bp
	push	cs
	call	HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	mov	al, byte ptr es:[bp+OBJ_KIND]
	xlat
	mov	cl, al
	mov	ax, dx
	push	cs
	call	HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
	mov	al, byte ptr es:[bp+OBJ_KIND]
	xlat
	mov	ch, al
	pop	bp
	pop	es
	mov	bx, word ptr es:[bp+OMOD_OFFSET]
	mov	dx, word ptr es:[bp+OMOD_OFFSET_HIGH]
@@36:	mov	al, byte ptr es:[bp+OMOD_TYPE]
	jmp	WRITE_MODEND
; OBJ_WRITE_SEGMENT_DATA: write a segment's data stream as data records. Each run of data entries
; (kind 3, with the fixup blocks among them, up to 400h bytes) becomes one LEDATA record followed
; by the run's fixups. Each DUP entry (kind 2) becomes an LIDATA record (WRITE_DUP_BLOCK) followed
; by its fixups (DUP_BLOCK_FIXUPS). A DUP entry with an empty item list (+0Ch 0) ends the whole
; walk, so nothing after it is written. Other entries (room reserved, ORG marks) are passed over.
OBJ_WRITE_SEGMENT_DATA	label	near
	mov	ax, word ptr es:[bp+OBJ_INDEX]
	mov	word ptr ds:[DATA_SEGMENT_INDEX], ax
	mov	ax, word ptr es:[bp+OSEG_FIRST]
	and	ax, ax
	je	@@39
@@37:	push	cs
	call	HANDLE_ADDRESS
	mov	al, byte ptr es:[bp+OBJ_KIND]
	cmp	al, OBJK_FIXUPS
	je	@@40
	cmp	al, OBJK_BYTES
	je	@@40
	cmp	al, OBJK_DUP
	jne	@@38
	jmp	@@50
@@38:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	and	ax, ax
	jne	@@37
@@39:	ret
@@40:	push	cs
	call	ADDRESS_HANDLE
	mov	word ptr ds:[DATA_RUN_START], ax
@@41:	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_BYTES
	je	@@42
	mov	ax, word ptr es:[bp+OBJ_NEXT]
	push	cs
	call	HANDLE_ADDRESS
	jmp	@@41
@@42:	mov	bx, word ptr es:[bp+DENT_LOC]
	mov	ax, word ptr es:[bp+DENT_LOC_HIGH]
	mov	word ptr ds:[DATA_OFFSET], bx
	mov	word ptr ds:[DATA_OFFSET+2], ax
	mov	dx, word ptr ds:[DATA_SEGMENT_INDEX]
	push	es
	push	bp
	call	WRITE_LEDATA_BEGIN
	pop	bp
	pop	ds
	xor	dx, dx
@@43:	mov	si, bp
	add	si, 0Eh
	mov	cx, word ptr ds:[bp+DENT_COUNT]
	mov	di, dx
	add	dx, cx
	call	LEDATA_PUT_BYTES
	push	es
	push	ds
	pop	es
	push	cs
	call	ADDRESS_HANDLE
	mov	word ptr ss:[DATA_RUN_END], ax
	pop	es
@@44:	mov	ax, word ptr ds:[bp+OBJ_NEXT]
	and	ax, ax
	je	@@45
	push	es
	push	cs
	call	HANDLE_ADDRESS
	push	es
	pop	ds
	pop	es
	mov	al, byte ptr ds:[bp+OBJ_KIND]
	cmp	al, OBJK_FIXUPS
	je	@@44
	cmp	al, OBJK_BYTES
	jne	@@45
	mov	ax, word ptr ds:[bp+DENT_COUNT]
	add	ax, dx
	cmp	ax, 400h
	jb	@@43
@@45:	mov	di, dx
	mov	ax, ss
	mov	ds, ax
	call	WRITE_LEDATA_END
	call	CLEAR_PENDING_RECORD
	mov	ax, word ptr ds:[DATA_RUN_START]
@@46:	cmp	ax, word ptr ds:[DATA_RUN_END]
	je	@@49
	push	cs
	call	HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_FIXUPS
	je	@@47
	mov	ax, word ptr es:[bp+OBJ_NEXT]
	jmp	@@46
@@47:	mov	di, 0Ah
@@48:	add	di, bp
	mov	ax, word ptr es:[di+FIX_LOC]
	sub	ax, word ptr ds:[DATA_OFFSET]
	push	es
	push	bp
	push	di
	call	OBJ_WRITE_FIXUP
	pop	di
	pop	bp
	pop	es
	sub	di, bp
	add	di, 9
	cmp	di, word ptr es:[bp+SENT_USED]
	jb	@@48
	mov	ax, word ptr es:[bp+OBJ_NEXT]
	jmp	@@46
@@49:	call	FLUSH_PENDING_RECORD
	mov	ax, word ptr ds:[DATA_RUN_END]
	push	cs
	call	HANDLE_ADDRESS
	jmp	@@38
@@50:	push	cs
	call	ADDRESS_HANDLE
	mov	word ptr ds:[DATA_RUN_END], ax
	cmp	word ptr es:[bp+DLIST_FIRST], 0
	je	@@52
	call	@@53
	mov	dx, word ptr ds:[DATA_SEGMENT_INDEX]
	mov	bx, word ptr es:[bp+DUP_LOC]
	mov	ax, word ptr es:[bp+DUP_LOC_HIGH]
	mov	word ptr ds:[DATA_OFFSET], bx
	mov	word ptr ds:[DATA_OFFSET+2], ax
	call	WRITE_LIDATA_BEGIN
	mov	byte ptr ds:[LIDATA_RECORD_OPEN], 0
	call	WRITE_DUP_BLOCK
	cmp	byte ptr ds:[LIDATA_RECORD_OPEN], 0
	je	@@51
	call	END_LIDATA_RECORD
@@51:	mov	ax, word ptr es:[bp+DLIST_SIZE]
	add	word ptr ds:[DATA_OFFSET], ax
	mov	ax, word ptr es:[bp+DLIST_SIZE_HIGH]
	adc	word ptr ds:[DATA_OFFSET+2], ax
	call	CLEAR_PENDING_RECORD
	call	LIDATA_HEADER_SIZES
	mov	word ptr ds:[LIDATA_BLOCK_HEADER], ax
	mov	word ptr ds:[LIDATA_LEAF_HEADER], bx
	xor	dx, dx
	call	DUP_BLOCK_FIXUPS
	call	FLUSH_PENDING_RECORD
	mov	ax, word ptr ds:[DATA_RUN_END]
	push	cs
	call	HANDLE_ADDRESS
	jmp	@@38
@@52:	ret
@@53:	xor	cl, cl
	cmp	word ptr es:[bp+DUP_LOC_HIGH], 0
	jne	@@59
	cmp	word ptr es:[bp+DUP_COUNT_HIGH], 0
	jne	@@59
@@54:	push	es
	push	bp
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	push	cs
	call	HANDLE_ADDRESS
@@55:	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_DUP
	jne	@@57
	cmp	word ptr es:[bp+DUP_COUNT_HIGH], 0
	je	@@56
	mov	cl, 1
@@56:	call	@@54
@@57:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	or	ax, ax
	je	@@58
	push	cs
	call	HANDLE_ADDRESS
	jmp	@@55
@@58:	pop	bp
	pop	es
	ret
@@59:	mov	cl, 1
	ret
; WRITE_DUP_BLOCK, DUP_BLOCK_NEXT, DUP_BLOCK_ITEM, DUP_BLOCK_DONE, COUNT_DUP_ITEMS: a DUP block of a
; segment's data as a repeat block: its items (data, zeros, nested blocks) counted and written.
WRITE_DUP_BLOCK	label	near
@@60:	call	COUNT_DUP_ITEMS
	jcxz	@@61
	mov	byte ptr ds:[LIDATA_RECORD_OPEN], 1
@@61:	add	cx, bx
	mov	ax, word ptr es:[bp+DUP_COUNT]
	mov	dx, word ptr es:[bp+DUP_COUNT_HIGH]
	call	WRITE_LIDATA_REPEAT
	push	es
	push	bp
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	push	cs
	call	HANDLE_ADDRESS
	jmp	short DUP_BLOCK_ITEM
DUP_BLOCK_NEXT	label	near
@@62:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	or	ax, ax
	je	DUP_BLOCK_DONE
	push	cs
	call	HANDLE_ADDRESS
DUP_BLOCK_ITEM	label	near
@@63:	mov	al, byte ptr es:[bp+OBJ_KIND]
	cmp	al, OBJK_BYTES
	je	@@64
	cmp	al, OBJK_ROOM
	je	@@65
	cmp	al, OBJK_DUP
	je	@@66
	jmp	DUP_BLOCK_NEXT
@@64:	mov	cx, word ptr es:[bp+DENT_COUNT]
	mov	si, bp
	add	si, 0Eh
	call	WRITE_LIDATA_BYTES
	jmp	DUP_BLOCK_NEXT
@@65:	mov	cx, word ptr es:[bp+DENT_COUNT]
	call	WRITE_LIDATA_ZEROS
	jmp	DUP_BLOCK_NEXT
@@66:	call	WRITE_DUP_BLOCK
	jmp	DUP_BLOCK_NEXT
DUP_BLOCK_DONE	label	near
@@67:	pop	bp
	pop	es
	ret
COUNT_DUP_ITEMS	label	near
@@68:	push	es
	push	bp
	xor	bx, bx
	xor	cx, cx
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	or	ax, ax
	je	@@72
@@69:	push	cs
	call	HANDLE_ADDRESS
	mov	al, byte ptr es:[bp+OBJ_KIND]
	cmp	al, OBJK_BYTES
	je	@@70
	cmp	al, OBJK_DUP
	je	@@70
	cmp	al, OBJK_ROOM
	jne	@@71
	inc	bx
	jmp	short @@71
@@70:	inc	cx
@@71:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	or	ax, ax
	jne	@@69
@@72:	pop	bp
	pop	es
	ret
; DUP_BLOCK_FIXUPS: the fixups inside a DUP block written (their places relative to the block).
DUP_BLOCK_FIXUPS	label	near
@@73:	add	dx, word ptr ds:[LIDATA_BLOCK_HEADER]
	xor	cx, cx
	xor	bx, bx
	push	es
	push	bp
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	push	cs
	call	HANDLE_ADDRESS
	jmp	short @@75
@@74:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	or	ax, ax
	je	@@79
	push	cs
	call	HANDLE_ADDRESS
@@75:	mov	al, byte ptr es:[bp+OBJ_KIND]
	cmp	al, OBJK_BYTES
	je	@@76
	cmp	al, OBJK_ROOM
	je	@@76
	cmp	al, OBJK_FIXUPS
	je	@@78
	cmp	al, OBJK_DUP
	je	@@77
	jmp	@@74
@@76:	add	dx, word ptr ds:[LIDATA_LEAF_HEADER]
	mov	ax, word ptr es:[bp+DENT_COUNT]
	add	dx, ax
	add	bx, ax
	adc	cx, 0
	jmp	@@74
@@77:	call	DUP_BLOCK_FIXUPS
	push	dx
	mov	si, word ptr es:[bp+DLIST_SIZE]
	mov	di, word ptr es:[bp+DLIST_SIZE_HIGH]
	mov	bx, word ptr es:[bp+DUP_COUNT]
	mov	cx, word ptr es:[bp+DUP_COUNT_HIGH]
	call	far ptr FAR_MUL_32_RESULT
	add	bx, word ptr es:[bp+DUP_LOC]
	adc	cx, word ptr es:[bp+DUP_LOC_HIGH]
	pop	dx
	jmp	@@74
@@78:	push	bx
	push	cx
	push	dx
	mov	di, bp
	add	di, 0Ah
	mov	ax, word ptr es:[di+FIX_LOC]
	sub	ax, bx
	add	ax, dx
	add	ax, word ptr ds:[LIDATA_LEAF_HEADER]
	push	es
	push	bp
	call	OBJ_WRITE_FIXUP
	pop	bp
	pop	es
	pop	dx
	pop	cx
	pop	bx
	jmp	@@74
@@79:	pop	bp
	pop	es
	ret
; OBJ_WRITE_FIXUP: write one fixup of a fixup block (ES:DI, 9 bytes) as a FIXUPP subrecord
; (WRITE_FIXUP) at the place AX in the data record. Its kind (+0) goes in DL, the object indexes
; (+8) of its two items (+5, +7) in SI and DI, and their methods, looked up by the items' kinds in
; DEBUG_STREAM_DATA, in CL and CH.
OBJ_WRITE_FIXUP	label	near
@@80:	push	ax
	mov	ax, word ptr es:[di+FIX_FRAME]
	mov	dx, word ptr es:[di+FIX_TARGET]
	mov	ch, byte ptr es:[di]
	mov	bx, DEBUG_STREAM_DATA
	push	cs
	call	HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	mov	al, byte ptr es:[bp+OBJ_KIND]
	xlat
	mov	cl, al
	mov	ax, dx
	push	cs
	call	HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
	mov	al, byte ptr es:[bp+OBJ_KIND]
	xlat
	mov	dl, ch
	mov	ch, al
	pop	bx
	jmp	WRITE_FIXUP

; FOR_EACH_OF_KIND: call BX for each entry of the list at [OBJ_ITEM_HEAD] whose kind (+4) is AL.
FOR_EACH_OF_KIND:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
@@1:	jcxz	@@3
	push	ax
	mov	ax, cx
	push	cs
	call	HANDLE_ADDRESS
	pop	ax
	push	word ptr es:[bp+OBJ_NEXT]
	cmp	byte ptr es:[bp+OBJ_KIND], al
	jne	@@2
	push	ax
	push	bx
	call	bx
	pop	bx
	pop	ax
@@2:	pop	cx
	jmp	@@1
@@3:	ret
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)

; OBJ_FILE_INIT: the record buffer's state cleared, BX kept as the translator text, the buffer taken
; from DOS (DOS_LARGEST_BLOCK, DOS_ALLOC_SEGMENT: 400h paragraphs, or what DOS has but at least 41h;
; the RETURN_CARRY_FAR retry never runs), and the object file DX created (DOS_CREATE;
; FATAL_OBJ_WRITE if it cannot be).
OBJ_FILE_INIT:	xor	ax, ax
	mov	cx, 1Fh
	push	ss
	pop	es
	mov	di, PENDING_RECORD_END
	rep stosb
	mov	word ptr ds:[TRANSLATOR_TEXT], bx
	push	dx
@@1:	push	cs
	call	DOS_LARGEST_BLOCK
	cmp	ax, 400h
	jae	@@2
	call	far ptr RETURN_CARRY_FAR
	jae	@@1
	cmp	ax, 41h
	jae	@@3
	mov	ax, 41h
	jmp	short @@3
@@2:	mov	ax, 400h
@@3:	pop	dx
	mov	cx, ax
	push	cs
	call	DOS_ALLOC_SEGMENT
	mov	word ptr ds:[PENDING_RECORD_END+2], ax
	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	mov	word ptr ds:[OBJ_BUFFER_SIZE], cx
	push	cs
	call	DOS_CREATE
	jae	@@4
	jmp	FATAL_OBJ_WRITE
@@4:	mov	word ptr ds:[OBJ_FILE_HANDLE], bx
	ret

; OBJ_FILE_DONE, OBJ_FILE_CLOSE: the record buffer freed and the object file closed; or the
; buffer flushed first.
OBJ_FILE_DONE:	mov	ax, word ptr ds:[PENDING_RECORD_END+2]
	mov	dx, word ptr ds:[OBJ_BUFFER_SIZE]
	mov	cl, 4
	shr	dx, cl
	push	cs
	call	DOS_FREE_SEGMENT
	mov	bx, word ptr ds:[OBJ_FILE_HANDLE]
	and	bx, bx
	je	@@1
	push	cs
	call	DOS_CLOSE
	mov	word ptr ds:[OBJ_FILE_HANDLE], 0
@@1:	ret
OBJ_FILE_CLOSE:	mov	di, word ptr ds:[OBJ_BUFFER_USED]
	and	di, di
	je	@@1
	mov	es, word ptr ds:[PENDING_RECORD_END+2]
	call	FLUSH_OBJ_BUFFER
@@1:	call	OBJ_FILE_DONE
	jb	@@2
	ret
@@2:	jmp	FATAL_OBJ_WRITE

; WRITE_THEADR: the THEADR record of the module's name (handle DX, CL characters), then, through
; END_THEADR, the translator COMENT unless /q.
WRITE_THEADR:	mov	al, OMF_THEADR
	call	OMF_BEGIN_RECORD
	mov	ax, dx
	call	OMF_PUT_NAME

; END_THEADR: the THEADR record ended; unless /q, a COMENT with the text at [TRANSLATOR_TEXT] (the
; "Turbo Assembler" translator record) follows.
END_THEADR:	call	OMF_END_RECORD
	test	word ptr ds:[OPTION_FLAGS], OPTF_NO_DEBUG_COMENTS
	jne	@@1
	mov	si, word ptr ds:[TRANSLATOR_TEXT]
	mov	al, byte ptr [si]
	or	al, al
	je	@@1
	jmp	WRITE_TRANSLATOR
@@1:	ret

; WRITE_EMPTY_LNAMES: an LNAMES record of one empty name (name index 1).
WRITE_EMPTY_LNAMES:	mov	al, OMF_LNAMES
	call	OMF_BEGIN_RECORD
	xor	al, al
	stosb
	inc	word ptr ds:[LNAMES_INDEX_COUNT]
	jmp	OMF_END_RECORD

; WRITE_THEADR_TEXT: a THEADR record of the zero-ended name at SI, then, through END_THEADR, the
; translator COMENT unless /q. Used by WRITE_OBJECT_MODULE when there is no module item
; (THEADR_TEXT_PTR).
WRITE_THEADR_TEXT:	mov	al, OMF_THEADR
	call	OMF_BEGIN_RECORD
	mov	bx, di
	inc	di
@@1:	lodsb
	or	al, al
	je	@@2
	stosb
	jmp	@@1
@@2:	mov	ax, di
	sub	ax, bx
	dec	ax
	mov	byte ptr es:[bx], al
	jmp	END_THEADR

; WRITE_DEBUG_VERSION, WRITE_PASS_SEPARATOR: COMENT records of class A1h (the debug information's
; style and version) and A2h (the link pass separator).
WRITE_DEBUG_VERSION:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0A1h
	stosb
	jmp	OMF_END_RECORD
WRITE_PASS_SEPARATOR:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0A2h
	stosb
	mov	al, 1
	stosb
	jmp	OMF_END_RECORD

; WRITE_DOSSEG: see the comment at WRITE_INCLUDELIB, below.
WRITE_DOSSEG:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 0C0h
	stosb
	mov	al, 9Eh
	stosb
	jmp	OMF_END_RECORD

; WRITE_INCLUDELIB: a COMENT record of class 9Fh (a library to search): the library's name (handle
; AX, CL characters) copied without a count byte.
WRITE_INCLUDELIB:	mov	dx, ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 0C0h
	stosb
	mov	al, 9Fh
	stosb
	mov	ax, dx
	xor	ch, ch
	push	es
	push	di
	push	cs
	call	SMALL_HANDLE_ADDRESS
	mov	si, di
	mov	ax, es
	mov	ds, ax
	pop	di
	pop	es
	rep movsb
	mov	ax, ss
	mov	ds, ax
	jmp	OMF_END_RECORD

; WRITE_DEPENDENCY: a COMENT of class E9h for MAKE's dependency checks: a source file's time BX,
; date DX and name (handle AX, CL characters); with CL 0 an empty E9h, which ends the list.
; Nothing is written with /q.
WRITE_DEPENDENCY:	test	word ptr ds:[OPTION_FLAGS], OPTF_NO_DEBUG_COMENTS
	jne	@@2
	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E9h
	stosb
	pop	ax
	and	cl, cl
	je	@@1
	push	ax
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	pop	ax
	call	OMF_PUT_NAME
@@1:	jmp	OMF_END_RECORD
@@2:	ret

; WRITE_SOURCE_FILE, WRITE_EXTERNAL_TYPE, WRITE_PUBLIC_TYPE, END_STRUC_MEMBERS,
; WRITE_BEGIN_SCOPE, WRITE_PREDEFINED_TYPES: Turbo Debugger's COMENT records: class E8h (a source
; file), E0h (an external's type), E1h (a public's type), E2h (a structure member), E5h (a scope
; begins), EAh (the compile parameters).
WRITE_SOURCE_FILE:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E8h
	stosb
	mov	ax, bp
	call	OMF_PUT_INDEX
	pop	ax
	and	bp, bp
	jne	@@1
	call	OMF_PUT_NAME
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	call	OMF_END_RECORD
	inc	word ptr ds:[SOURCE_FILE_INDEX_COUNT]
	mov	ax, word ptr ds:[SOURCE_FILE_INDEX_COUNT]
	ret
@@1:	call	OMF_END_RECORD
	mov	ax, bp
	ret
WRITE_EXTERNAL_TYPE:	mov	dx, ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E0h
	stosb
	mov	ax, dx
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	jmp	OMF_END_RECORD
WRITE_PUBLIC_TYPE:	mov	dx, ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E1h
	stosb
	mov	ax, dx
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	xor	al, al
	test	dh, 40h
	je	@@1
	mov	al, 28h
@@1:	stosb
	jmp	OMF_END_RECORD

; CLEAR_PENDING_RECORD: forget the object record being built ([PENDING_RECORD_TYPE] = 0).
CLEAR_PENDING_RECORD:	mov	byte ptr ds:[PENDING_RECORD_TYPE], 0
	ret

; WRITE_LINNUM_ENTRY: one line-number entry (line AX+1, offset BX:DX) for segment index SI and
; group index DI (0 for none), added to the pending LINNUM record when it is for the same segment
; and group, else in a new one.
WRITE_LINNUM_ENTRY:	inc	ax
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	BEGIN_LINNUM_RECORD
	cmp	si, word ptr ds:[PENDING_RECORD_KEY]
	jne	NEXT_LINNUM_RECORD
	cmp	di, word ptr ds:[LINNUM_GROUP_INDEX]
	jne	NEXT_LINNUM_RECORD

; LINNUM_APPEND_ENTRY: add the line entry AX, BX (BX:DX with DX not 0) to the pending LINNUM
; record: 4 bytes in a 94h record, or 6 bytes in a 95h record when DX is not 0; a record of the
; other kind, or one with no room left, is flushed and a new one begun (NEXT_LINNUM_RECORD,
; WRITE_LINNUM). On the 32-bit full-record path DI was already overwritten by the LES, so the new
; record gets a wrong group index (an original bug).
LINNUM_APPEND_ENTRY:	mov	cx, word ptr ds:[OBJ_BUFFER_USED]
	and	dx, dx
	je	@@1
	test	byte ptr ds:[PENDING_RECORD_TYPE], 1
	je	NEXT_LINNUM_RECORD
	les	di, dword ptr ds:[PENDING_RECORD_END]
	add	cx, 3FAh
	cmp	di, cx
	ja	NEXT_LINNUM_RECORD
	stosw
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	mov	word ptr ds:[PENDING_RECORD_END], di
	ret
@@1:	test	byte ptr ds:[PENDING_RECORD_TYPE], 1
	jne	NEXT_LINNUM_RECORD
	les	di, dword ptr ds:[PENDING_RECORD_END]
	add	cx, 3FCh
	cmp	di, cx
	ja	WRITE_LINNUM
	stosw
	mov	ax, bx
	stosw
	mov	word ptr ds:[PENDING_RECORD_END], di
	ret

; WRITE_LINNUM: the pending LINNUM record is full: DI reloaded with its group index
; (LINNUM_GROUP_INDEX), the record flushed and a new one begun for the same segment and group
; (NEXT_LINNUM_RECORD, BEGIN_LINNUM_RECORD).
WRITE_LINNUM:	mov	di, word ptr ds:[LINNUM_GROUP_INDEX]
; NEXT_LINNUM_RECORD: a line-number entry that does not fit the pending record (another segment SI
; or group DI, another offset size, or full): the pending record finished first
; (FLUSH_PENDING_RECORD).
NEXT_LINNUM_RECORD:	push	ax
	push	di
	call	FLUSH_PENDING_RECORD
	pop	di
	pop	ax
; BEGIN_LINNUM_RECORD: a new LINNUM record begun (94h, or 95h for an offset DX above 0FFFFh) for the
; group DI and segment SI, kept pending; then the entry AX, DX:BX into it.
BEGIN_LINNUM_RECORD:	mov	word ptr ds:[PENDING_RECORD_KEY], si
	mov	word ptr ds:[LINNUM_GROUP_INDEX], di
	push	ax
	mov	al, 94h
	and	dx, dx
	je	@@1
	or	al, 1
@@1:	mov	byte ptr ds:[PENDING_RECORD_TYPE], al
	call	OMF_BEGIN_RECORD
	mov	ax, word ptr ds:[LINNUM_GROUP_INDEX]
	call	OMF_PUT_INDEX
	mov	ax, si
	call	OMF_PUT_INDEX
	mov	word ptr ds:[PENDING_RECORD_END], di
	pop	ax
	jmp	LINNUM_APPEND_ENTRY

; FLUSH_PENDING_RECORD: the object record being built, if any (PENDING_RECORD_TYPE not 0), ended
; at PENDING_RECORD_END (OMF_END_RECORD). PENDING_RECORD_TYPE is left set; callers clear it
; (CLEAR_PENDING_RECORD) or begin a new record.
FLUSH_PENDING_RECORD:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	@@1
	les	di, dword ptr ds:[PENDING_RECORD_END]
	jmp	OMF_END_RECORD
@@1:	ret

; WRITE_HEX_BYTES, HEX_DIGIT: the hex text (handle AX, CL digits) added as CL/2 bytes to the
; pending record, which is begun as a COMENT (88h, attribute 40h, the class byte coming from the
; text) when none is pending; the record is left open. With CL below 2, HEX_BYTES_SETUP returns
; with CX 0 and nothing set up, and the LOOP then runs 65536 times (an original bug, harmless if
; ?DEBUG C text always has digits). HEX_DIGIT: AL = the value of the hex digit at DS:SI (upper or
; lower case), SI advanced.
WRITE_HEX_BYTES:	call	HEX_BYTES_SETUP
@@1:	call	HEX_DIGIT
	shl	al, 1
	shl	al, 1
	shl	al, 1
	shl	al, 1
	mov	ah, al
	call	HEX_DIGIT
	or	al, ah
	stosb
	loop	@@1
	mov	ax, ss
	mov	ds, ax
	mov	word ptr ds:[PENDING_RECORD_END], di
	ret
HEX_DIGIT:	lodsb
	cmp	al, '9'
	ja	@@1
	sub	al, '0'
	ret
@@1:	cmp	al, 'a'
	jb	@@2
	sub	al, 'a'-'A'
@@2:	sub	al, 'A'-10
	ret

; HEX_BYTES_SETUP: WRITE_HEX_BYTES's setup: CX = CL/2 (returns at once when 0), the pending record
; (a COMENT 88h with attribute 40h begun when none is pending) at ES:DI, and DS:SI = the hex text
; of the handle AX.
HEX_BYTES_SETUP:	xor	ch, ch
	shr	cx, 1
	jcxz	@@2
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	@@3
	les	di, dword ptr ds:[PENDING_RECORD_END]
@@1:	push	es
	push	di
	push	cs
	call	SMALL_HANDLE_ADDRESS
	mov	si, di
	mov	ax, es
	mov	ds, ax
	pop	di
	pop	es
@@2:	ret
@@3:	push	ax
	push	cx
	mov	al, OMF_COMENT
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	pop	cx
	pop	ax
	jmp	@@1

; WRITE_BEGIN_SCOPE: see the comment at WRITE_SOURCE_FILE, above.
WRITE_BEGIN_SCOPE:	mov	cx, ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E5h
	and	dx, dx
	je	@@1
	or	al, 10h
@@1:	stosb
	mov	ax, cx
	call	OMF_PUT_INDEX

; SCOPE_PUT_OFFSET: the shared tail of the scope records (E5h from WRITE_BEGIN_SCOPE, E7h from
; WRITE_END_SCOPE_AT): the offset BX, and DX when it is not 0, stored, and the record ended.
SCOPE_PUT_OFFSET:	mov	ax, bx
	stosw
	mov	ax, dx
; END_SCOPE_OFFSET_HIGH: the offset's high word AX stored when not 0, then the record ended
; (OMF_END_RECORD).
END_SCOPE_OFFSET_HIGH:	and	ax, ax
	je	@@1
	stosw
@@1:	jmp	OMF_END_RECORD
; WRITE_END_SCOPE_AT: Turbo Debugger's COMENT of class E7h (F7h for a 32-bit offset), a scope ends
; at the offset DX:BX.
WRITE_END_SCOPE_AT:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E7h
	and	dx, dx
	je	@@1
	or	al, 10h
@@1:	stosb
	jmp	SCOPE_PUT_OFFSET

; WRITE_STATIC_SYMBOL: Turbo Debugger's COMENT of class E6h (F6h when DX is not 0), a symbol with an
; address: the name (handle AX, CL characters), the type BP (low 12 bits), a byte 28h when BP has
; 1000h set (else 0), the group index DI (0 for none), the segment index SI and the offset BX (and
; DX when not 0).
WRITE_STATIC_SYMBOL:	push	di
	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E6h
	and	dx, dx
	je	@@1
	or	al, 10h
@@1:	stosb
	pop	ax
	call	OMF_PUT_NAME
	mov	ax, bp
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	xor	al, al
	test	bp, 1000h
	je	@@2
	mov	al, 28h
@@2:	stosb
	pop	ax
	call	OMF_PUT_INDEX
	mov	ax, si
	call	OMF_PUT_INDEX
	mov	ax, bx
	stosw
	mov	ax, dx
	and	ax, ax
	je	@@3
	stosw
@@3:	jmp	OMF_END_RECORD
; WRITE_STACK_SYMBOL: Turbo Debugger's COMENT of class E6h, a local symbol: the name AX, the type BP
; (low 12 bits), class 2 and the word BX (a stack offset, inferred).
WRITE_STACK_SYMBOL:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E6h
	stosb
	pop	ax
	call	OMF_PUT_NAME
	mov	ax, bp
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	mov	al, 2
	stosb
	mov	ax, bx
	stosw
	jmp	OMF_END_RECORD
; WRITE_TYPE_NAME: Turbo Debugger's COMENT of class E6h, a structure's or record's name
; (NOTE_STRUC_DEBUG_NAME: through entry 8 of the debug entry stream, or an object item of kind 16h):
; the name AX, the type BP (low 12 bits) and class 7, no value.
WRITE_TYPE_NAME:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E6h
	stosb
	pop	ax
	call	OMF_PUT_NAME
	mov	ax, bp
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	mov	al, 7
	stosb
	jmp	OMF_END_RECORD

; WRITE_PREDEFINED_TYPES: see the comment at WRITE_SOURCE_FILE, above.
WRITE_PREDEFINED_TYPES:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0EAh
	stosb
	mov	ax, 4
	stosw
	call	OMF_END_RECORD
	xor	bx, bx
@@1:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E3h
	stosb
	mov	ax, bx
	add	ax, 18h
	call	OMF_PUT_INDEX
	push	bx
	shl	bx, 1
	shl	bx, 1
	mov	si, word ptr [bx+PREDEFINED_TYPE_RECORDS]
	mov	cx, word ptr [bx+PREDEFINED_TYPE_RECORDS+2]
	rep movsb
	call	OMF_END_RECORD
	pop	bx
	inc	bx
	cmp	bx, 7
	jne	@@1
	ret

; WRITE_STRUCTURE_TYPE: Turbo Debugger's COMENT E3h type: the index BP, the name (handle AX, CL
; characters), the word BX, code 20h (a structure or record, item kind 19h) and the word DX.
; Called through SI by OBJ_WRITE_DEBUG, which loads this routine's offset,
; after the type's member records (WRITE_RECORD_FIELD, WRITE_STRUC_MEMBER, END_STRUC_MEMBERS);
; the routines after it write the other kinds.
WRITE_STRUCTURE_TYPE:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E3h
	stosb
	mov	ax, bp
	call	OMF_PUT_INDEX
	pop	ax
	call	OMF_PUT_NAME
	mov	ax, bx
	stosw
	mov	al, 20h
	stosb
	mov	ax, dx
	stosw
	jmp	OMF_END_RECORD
; WRITE_UNION_TYPE: a COMENT E3h type for a union (item kind 1Ah; WRITE_STRUCTURE_TYPE's code 20h is
; a structure's): the index BP, the name AX, the word BX, code 21h and the word DX.
WRITE_UNION_TYPE:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E3h
	stosb
	mov	ax, bp
	call	OMF_PUT_INDEX
	pop	ax
	call	OMF_PUT_NAME
	mov	ax, bx
	stosw
	mov	al, 21h	; (*1)
	stosb
	mov	ax, dx
	stosw
	jmp	OMF_END_RECORD
; WRITE_NEAR_PTR_TYPE: a COMENT E3h type for a near pointer (item kind 1Bh): index BP, no name, size
; 2, code 15h, to the type BX.
WRITE_NEAR_PTR_TYPE:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E3h
	stosb
	mov	ax, bp
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	mov	ax, 2
	stosw
	mov	al, 15h
	stosb
	mov	ax, bx
; END_PTR_TYPE_RECORD: the type index AX (low 12 bits) and a zero byte stored, and the type record
; ended.
END_PTR_TYPE_RECORD:	and	ah, 0Fh
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	jmp	OMF_END_RECORD
; WRITE_FAR_PTR_TYPE: a COMENT E3h type for a far pointer (item kind 1Ch): index BP, no name, size
; 4, code 16h, to the type BX.
WRITE_FAR_PTR_TYPE:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E3h
	stosb
	mov	ax, bp
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	mov	ax, 4
	stosw
	mov	al, 16h
	stosb
	mov	ax, bx
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	jmp	OMF_END_RECORD
; WRITE_NEAR32_PTR_TYPE: a COMENT E3h type for a 32-bit near pointer (NEW_OBJ_NEAR32_PTR_TYPE's item
; kind 1Dh): index BP, no name, size 4, code 18h, to the type BX.
WRITE_NEAR32_PTR_TYPE:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E3h
	stosb
	mov	ax, bp
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	mov	ax, 4
	stosw
	mov	al, 18h
	stosb
	mov	ax, bx
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	jmp	OMF_END_RECORD
; WRITE_FAR32_PTR_TYPE: a COMENT E3h type for a 32-bit far pointer (item kind 1Eh): index BP, no
; name, size 6, code 19h, to the type BX.
WRITE_FAR32_PTR_TYPE:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E3h
	stosb
	mov	ax, bp
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	mov	ax, 6
	stosw
	mov	al, 19h
	stosb
	mov	ax, bx
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	jmp	OMF_END_RECORD
; WRITE_ARRAY_TYPE: a COMENT E3h type for an array (item kind 1Fh): index BP, no name, the count AX,
; then code 1Ah and the type BX, or for a count above 0FFFFh code 1Bh, the high word DX and BX.
WRITE_ARRAY_TYPE:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E3h
	stosb
	mov	ax, bp
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	pop	ax
	stosw
	and	dx, dx
	jne	@@1
	mov	al, 1Ah
	stosb
	mov	ax, bx
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	jmp	OMF_END_RECORD
@@1:	mov	al, 1Bh
	stosb
	mov	ax, dx
	stosw
	mov	ax, bx
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	jmp	OMF_END_RECORD

; WRITE_RECORD_FIELD, WRITE_STRUC_MEMBER: a record's field, or a structure's member, in the
; structure-member records being built (COMENT E2h).
WRITE_RECORD_FIELD:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	@@3
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]
	mov	si, word ptr ds:[OBJ_BUFFER_USED]
	xor	ch, ch
	sub	si, cx
	add	si, 3FCh
	cmp	di, si
	ja	@@2
	push	ax
	mov	al, bl
	mov	word ptr ds:[PENDING_RECORD_KEY], di
	stosb
	pop	ax
	call	OMF_PUT_NAME
	mov	ax, bp
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	mov	word ptr ds:[PENDING_RECORD_END], di
	ret
@@2:	les	di, dword ptr ds:[PENDING_RECORD_END]
	push	ax
	push	cx
	call	OMF_END_RECORD
	pop	cx
	pop	ax
@@3:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E2h
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al
	stosb
	pop	ax
	mov	word ptr ds:[PENDING_RECORD_END], di
	jmp	@@1
WRITE_STRUC_MEMBER:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	@@3
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]
	mov	si, word ptr ds:[OBJ_BUFFER_USED]
	xor	ch, ch
	sub	si, cx
	add	si, 3F6h
	cmp	di, si
	ja	@@2
	push	ax
	mov	al, 40h
	stosb
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	mov	word ptr ds:[PENDING_RECORD_KEY], di
	xor	al, al
	stosb
	pop	ax
	call	OMF_PUT_NAME
	mov	ax, bp
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	mov	word ptr ds:[PENDING_RECORD_END], di
	ret
@@2:	les	di, dword ptr ds:[PENDING_RECORD_END]
	push	ax
	push	cx
	call	OMF_END_RECORD
	pop	cx
	pop	ax
@@3:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E2h
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al
	stosb
	pop	ax
	mov	word ptr ds:[PENDING_RECORD_END], di
	jmp	@@1

; END_STRUC_MEMBERS: the pending structure-member record (COMENT E2h) ended, its last member
; marked (80h on the flag byte at PENDING_RECORD_KEY); an empty one is begun first when none is
; pending.
END_STRUC_MEMBERS:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	@@2
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]
	mov	si, word ptr ds:[PENDING_RECORD_KEY]
	or	byte ptr es:[si], 80h
	jmp	OMF_END_RECORD
@@2:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E2h
	stosb
	mov	word ptr ds:[PENDING_RECORD_KEY], di
	mov	al, 40h
	stosb
	xor	ax, ax
	stosw
	stosw
	mov	word ptr ds:[PENDING_RECORD_END], di
	jmp	@@1

; WRITE_GRPDEF, WRITE_GROUP_MEMBER: a group's name (LNAMES) and its GRPDEF record, and each
; segment in it.
WRITE_GRPDEF:	push	ax
	mov	al, OMF_LNAMES
	call	OMF_BEGIN_RECORD
	pop	ax
	call	OMF_PUT_NAME
	inc	word ptr ds:[LNAMES_INDEX_COUNT]
	call	OMF_END_RECORD
	mov	al, OMF_GRPDEF
	call	OMF_BEGIN_RECORD
	mov	ax, word ptr ds:[LNAMES_INDEX_COUNT]
	call	OMF_PUT_INDEX
	mov	word ptr ds:[PENDING_RECORD_END], di
	inc	word ptr ds:[GROUP_INDEX_COUNT]
	mov	ax, word ptr ds:[GROUP_INDEX_COUNT]
	ret
WRITE_GROUP_MEMBER:	les	di, dword ptr ds:[PENDING_RECORD_END]
	mov	cx, ax
	mov	al, 0FFh
	stosb
	mov	ax, cx
	call	OMF_PUT_INDEX
	mov	word ptr ds:[PENDING_RECORD_END], di
	ret

; END_GROUP_RECORD: the GRPDEF record ended.
END_GROUP_RECORD:	les	di, dword ptr ds:[PENDING_RECORD_END]
	jmp	OMF_END_RECORD

; WRITE_LNAMES_SEGDEF: a segment's LNAMES record (its name, handle AX, CL characters, and its
; class, handle SI, DH characters; DH 0 gives class name index 1, the empty name), then its SEGDEF
; record; returns AX = the segment's index (SEGMENT_INDEX_COUNT). DL is the ACBP byte and DI:BP
; the size (DI low): 99h with a 32-bit length when BP is not 0, except a size of exactly 10000h,
; which sets the B bit in a 98h record. An absolute segment (alignment 0) gets the frame BX and
; offset 0 and never an access byte. For other segments with /op (OPTF_PHAR_LAP), ACBP bit 0
; is cleared, and BL is added as an access byte when it has 4 set (the 4 is cleared for a USE16
; segment). The overlay name index is 1. Called by OBJ_WRITE_SEGMENT.
WRITE_LNAMES_SEGDEF:	mov	word ptr ds:[SEGDEF_SIZE_LOW], di
	push	ax
	mov	al, OMF_LNAMES
	call	OMF_BEGIN_RECORD
	pop	ax
	call	OMF_PUT_NAME
	inc	word ptr ds:[LNAMES_INDEX_COUNT]
	mov	ax, word ptr ds:[LNAMES_INDEX_COUNT]
	mov	word ptr ds:[SEGDEF_NAME_INDEX], ax
	mov	ax, si
	or	dh, dh
	jne	@@1
	mov	ax, 1
	jmp	short @@2
@@1:	mov	cl, dh
	xor	ch, ch
	call	OMF_PUT_NAME
	inc	word ptr ds:[LNAMES_INDEX_COUNT]
	mov	ax, word ptr ds:[LNAMES_INDEX_COUNT]
@@2:	mov	word ptr ds:[SEGDEF_CLASS_INDEX], ax
	call	OMF_END_RECORD
	xor	dh, dh
	mov	si, word ptr ds:[SEGDEF_SIZE_LOW]
	or	si, si
	jne	@@3
	cmp	bp, 1
	jne	@@3
	or	dl, 2
	jmp	short @@4
@@3:	or	bp, bp
	je	@@4
	mov	dh, 1
@@4:	mov	al, 98h
	or	al, dh
	call	OMF_BEGIN_RECORD
	mov	al, dl
	test	al, 0E0h
	jne	@@5
	stosb
	mov	ax, bx
	stosw
	xor	al, al
	stosb
	xor	bl, bl
	jmp	short @@7
@@5:	test	word ptr ds:[OPTION_FLAGS], OPTF_PHAR_LAP
	je	@@6
	and	al, 0FEh
@@6:	stosb
@@7:	mov	ax, si
	stosw
	or	dh, dh
	je	@@8
	mov	ax, bp
	stosw
@@8:	mov	ax, word ptr ds:[SEGDEF_NAME_INDEX]
	call	OMF_PUT_INDEX
	mov	ax, word ptr ds:[SEGDEF_CLASS_INDEX]
	call	OMF_PUT_INDEX
	mov	ax, 1
	call	OMF_PUT_INDEX
	test	word ptr ds:[OPTION_FLAGS], OPTF_PHAR_LAP
	je	@@10
	test	bl, 4
	je	@@10
	mov	al, bl
	test	dl, 1
	jne	@@9
	and	al, 0FBh
@@9:	stosb
@@10:	call	OMF_END_RECORD
	inc	word ptr ds:[SEGMENT_INDEX_COUNT]
	mov	ax, word ptr ds:[SEGMENT_INDEX_COUNT]
	ret

; END_EXTDEF, CLEAR_BEFORE_COMDEF: no record pending (PENDING_RECORD_TYPE cleared; nothing is
; written). END_EXTDEF lets the next WRITE_EXTDEF begin a new EXTDEF record. CLEAR_BEFORE_COMDEF,
; sitting before WRITE_COMDEF, is called once while the object file is written, after the
; externals' EXTDEF record is flushed and before the COMDEF records (OBJ_WRITE_VIRTUAL_SEGMENT,
; OBJ_WRITE_COMM), so that WRITE_COMDEF begins a new record.
END_EXTDEF:	mov	byte ptr ds:[PENDING_RECORD_TYPE], 0
	ret

; WRITE_EXTDEF: an external (its name, handle AX, CL characters, and type index 0) added to the
; pending EXTDEF record (8Ch), a new one begun when none is pending or it is full; the record is
; left open. Returns AX = the external's index (EXTERNAL_INDEX_COUNT).
WRITE_EXTDEF:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	@@3
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]
	xor	ch, ch
	mov	si, word ptr ds:[OBJ_BUFFER_USED]
	sub	si, cx
	add	si, 3FEh
	cmp	di, si
	ja	@@2
	call	OMF_PUT_NAME
	xor	al, al
	stosb
	mov	word ptr ds:[PENDING_RECORD_END], di
	inc	word ptr ds:[EXTERNAL_INDEX_COUNT]
	mov	ax, word ptr ds:[EXTERNAL_INDEX_COUNT]
	ret
@@2:	push	ax
	push	cx
	call	OMF_END_RECORD
	pop	cx
	pop	ax
@@3:	push	ax
	mov	al, OMF_EXTDEF
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al
	call	OMF_BEGIN_RECORD
	pop	ax
	mov	word ptr ds:[PENDING_RECORD_END], di
	jmp	@@1
CLEAR_BEFORE_COMDEF:	mov	byte ptr ds:[PENDING_RECORD_TYPE], 0
	ret

; WRITE_COMDEF: a communal's entry added to the pending COMDEF record (B0h; a new one begun when
; none is pending or it is full): the name (handle AX, CL characters), type index 0, a data type
; by CH and the lengths; returns AX = its index (EXTERNAL_INDEX_COUNT, shared with EXTDEF). SI is
; the size's low word and DI its high word, and DX:BX the count (DX high). CH 0 (near, 62h): one
; length, the size times the count (FAR_MUL_32_RESULT_OBJ); CH 1 (far, 61h): the count, then the
; element size; any other CH (2 from OBJ_WRITE_VIRTUAL_SEGMENT): the data type BL and the size as
; the length. A length is one byte up to 80h, else 81h and a word, or 88h and a doubleword. Called
; by OBJ_WRITE_COMM and OBJ_WRITE_VIRTUAL_SEGMENT.
WRITE_COMDEF:	mov	byte ptr ds:[COMDEF_DATA_TYPE], ch
	mov	word ptr ds:[COMDEF_LENGTH], si
	mov	word ptr ds:[COMDEF_LENGTH+2], di
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	@@5
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]
	xor	ch, ch
	mov	si, word ptr ds:[OBJ_BUFFER_USED]
	sub	si, cx
	add	si, 3F3h
	cmp	di, si
	ja	@@4
	call	OMF_PUT_NAME
	xor	al, al
	stosb
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 0
	mov	al, 62h
	je	@@2
	dec	al
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 1
	je	@@2
	mov	al, bl
@@2:	stosb
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 0
	je	@@6
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 1
	je	@@3
	mov	ax, word ptr ds:[COMDEF_LENGTH]
	mov	dx, word ptr ds:[COMDEF_LENGTH+2]
	jmp	short @@7
@@3:	mov	ax, bx
	call	@@9
	mov	ax, word ptr ds:[COMDEF_LENGTH]
	mov	dx, word ptr ds:[COMDEF_LENGTH+2]
	call	@@9
	jmp	short @@8
@@4:	push	ax
	push	cx
	call	OMF_END_RECORD
	pop	cx
	pop	ax
@@5:	push	ax
	mov	al, OMF_COMDEF
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al
	call	OMF_BEGIN_RECORD
	pop	ax
	mov	word ptr ds:[PENDING_RECORD_END], di
	jmp	@@1
@@6:	push	di
	mov	si, word ptr ds:[COMDEF_LENGTH]
	mov	di, word ptr ds:[COMDEF_LENGTH+2]
	mov	cx, dx
	call	far ptr FAR_MUL_32_RESULT_OBJ
	pop	di
	mov	dx, cx
	mov	ax, bx
@@7:	call	@@9
@@8:	mov	word ptr ds:[PENDING_RECORD_END], di
	inc	word ptr ds:[EXTERNAL_INDEX_COUNT]
	mov	ax, word ptr ds:[EXTERNAL_INDEX_COUNT]
	ret
@@9:	and	dx, dx
	jne	@@11
	cmp	ax, 80h
	ja	@@10
	stosb
	ret
@@10:	mov	dx, ax
	mov	al, 81h
	stosb
	mov	ax, dx
	stosw
	ret
@@11:	push	ax
	mov	al, 88h
	stosb
	pop	ax
	stosw
	mov	ax, dx
	stosw
	ret

; WRITE_EXPDEF: a COMENT of class A0h, subtype 2 (EXPDEF): an export, for PUBLICDLL.
WRITE_EXPDEF:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0A0h
	stosb
	mov	ax, 2
	stosw
	pop	ax
	call	OMF_PUT_NAME
	xor	al, al
	stosb
	jmp	OMF_END_RECORD

; WRITE_PUBDEF: a public's PUBDEF record (90h, 91h when DX is not 0), one public per record: the
; group index DI, the segment index SI (with a frame word 0 when SI is 0), the name (handle AX, CL
; characters), the offset BX (and DX when not 0) and type index 0.
WRITE_PUBDEF:	push	ax
	push	di
	mov	al, 90h

; WRITE_PUBDEF_RECORD: a PUBDEF-shaped record of type AL (+1 for 32-bit offsets).
WRITE_PUBDEF_RECORD:	or	dx, dx
	je	@@1
	or	al, 1
@@1:	call	OMF_BEGIN_RECORD
	pop	ax
	call	OMF_PUT_INDEX
	mov	ax, si
	call	OMF_PUT_INDEX
	or	ax, ax
	jne	@@2
	stosw
@@2:	pop	ax
	call	OMF_PUT_NAME
	mov	ax, bx
	stosw
	or	dx, dx
	je	@@3
	mov	ax, dx
	stosw
@@3:	xor	al, al
	stosb
	jmp	OMF_END_RECORD

; WRITE_LPUBDEF: WRITE_PUBDEF's body as record B6h.
WRITE_LPUBDEF:	push	ax
	push	di
	mov	al, OMF_LPUBDEF
	jmp	WRITE_PUBDEF_RECORD

; WRITE_LIDATA_BEGIN: an LIDATA record begun (A2h, or A3h when CL is 1, kept in OMF_RECORD_32BIT
; for its repeat counts): segment index DX, offset BX, AX the high word (written only in an A3h
; record).
WRITE_LIDATA_BEGIN:	mov	byte ptr ds:[OMF_RECORD_32BIT], cl
	mov	si, ax
	push	es
	mov	word ptr ds:[DATA_RECORD_SEGMENT], dx
	mov	al, 0A2h
	or	al, cl
	call	OMF_BEGIN_RECORD
	mov	ax, dx

; LIDATA_HEADER: an LIDATA record's segment index and offset (32-bit with CL).
LIDATA_HEADER:	call	OMF_PUT_INDEX
	mov	ax, bx
	stosw
	and	cl, cl
	je	@@1
	mov	ax, si
	stosw
@@1:	mov	word ptr ds:[DATA_RECORD_START], di
	mov	word ptr ds:[PENDING_RECORD_END], di
	pop	es
	ret

; WRITE_LIDATA_REPEAT: see the comment at WRITE_LIDATA_BYTES, below.
WRITE_LIDATA_REPEAT:	mov	bx, es
	les	di, dword ptr ds:[PENDING_RECORD_END]
	stosw
	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0
	je	@@1
	mov	ax, dx
	stosw
@@1:	mov	ax, cx
	stosw
	mov	word ptr ds:[PENDING_RECORD_END], di
	mov	es, bx
	ret

; WRITE_LIDATA_BYTES, WRITE_LIDATA_ZEROS, END_LIDATA_RECORD: an LIDATA record's parts: a block
; repeated once (count 1, no nested blocks) of CL data bytes copied from ES:SI, or of CL zeros;
; and the record's end.
WRITE_LIDATA_BYTES:	mov	dx, ds
	mov	bx, es
	les	di, dword ptr ds:[PENDING_RECORD_END]
	mov	ds, bx
	mov	ax, 1
	stosw
	xor	ax, ax
	cmp	byte ptr ss:[OMF_RECORD_32BIT], 0
	je	@@1
	stosw
@@1:	stosw
	mov	al, cl
	stosb
	rep movsb
	mov	ds, dx
	mov	word ptr ds:[PENDING_RECORD_END], di
	mov	es, bx
	ret
WRITE_LIDATA_ZEROS:	mov	bx, es
	les	di, dword ptr ds:[PENDING_RECORD_END]
	mov	ax, 1
	stosw
	xor	ax, ax
	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0
	je	@@1
	stosw
@@1:	stosw
	mov	al, cl
	stosb
	xor	al, al
	rep stosb
	mov	word ptr ds:[PENDING_RECORD_END], di
	mov	es, bx
	ret
END_LIDATA_RECORD:	push	es
	les	di, dword ptr ds:[PENDING_RECORD_END]
	call	OMF_END_RECORD
	pop	es
	ret

; WRITE_LEDATA_BEGIN, LEDATA_PUT_BYTES, WRITE_LEDATA_END: an LEDATA record (A0h, A1h for a 32-bit
; offset): the segment index and offset, the CX data bytes, its end.
WRITE_LEDATA_BEGIN:	mov	word ptr ds:[DATA_RECORD_SEGMENT], dx
	mov	si, ax
	xor	cl, cl
	and	si, si
	je	@@1
	or	cl, 1
@@1:	mov	al, 0A0h
	or	al, cl
	call	OMF_BEGIN_RECORD
	mov	ax, word ptr ds:[DATA_RECORD_SEGMENT]
	call	OMF_PUT_INDEX
	mov	ax, bx
	stosw
	and	cl, cl
	je	@@2
	mov	ax, si
	stosw
@@2:	mov	word ptr ds:[DATA_RECORD_START], di
	ret
LEDATA_PUT_BYTES:	add	di, word ptr ss:[DATA_RECORD_START]
	rep movsb
	ret
WRITE_LEDATA_END:	add	di, word ptr ds:[DATA_RECORD_START]
	jmp	OMF_END_RECORD

; LIDATA_HEADER_SIZES: BX, AX = a repeat block's header sizes (5 and 4, or 7 and 6 with 32-bit
; counts).
LIDATA_HEADER_SIZES:	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0
	jne	@@1
	mov	bx, 5
	mov	ax, 4
	ret
@@1:	mov	bx, 7
	mov	ax, 6
	ret

; WRITE_FIXUP: one fixup subrecord added to the pending FIXUPP record (9Ch, 9Dh when DL bit 0 is
; set; a new record is begun when none is pending or the pending one is of the other kind). BX is
; the data record offset, and DL's other bits are ORed with BH and 80h into the LOCAT high byte;
; CL and CH are the frame and target methods, SI and DI the frame and target indexes. When CL = CH
; and SI = DI the frame is method 5 (FIXDAT 54h or CH, no frame index); otherwise FIXDAT is CL shl
; 4 or CH or 4, followed by SI; then the target index DI, with no displacement. When the record is
; then past OBJ_BUFFER_USED + 3F6h it is ended and PENDING_RECORD_TYPE cleared.
WRITE_FIXUP:	push	di
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	@@11
	mov	al, dl
	xor	al, byte ptr ds:[PENDING_RECORD_TYPE]
	and	al, 1
	jne	@@10
	les	di, dword ptr ds:[PENDING_RECORD_END]
@@1:	and	dl, 0FEh
	or	bh, 80h
	or	bh, dl
	mov	ax, bx
	xchg	al, ah
	stosw
	pop	bx
	cmp	cl, ch
	jne	@@2
	cmp	si, bx
	je	@@5
@@2:	mov	al, cl
	mov	cl, 4
	shl	al, cl
	or	al, ch
	or	al, 4
	stosb
	mov	ax, si
	cmp	ax, 7Fh
	ja	@@3
	stosb
	jmp	short @@4
@@3:	or	ah, 80h
	xchg	ah, al
	stosw
@@4:	jmp	short @@6
@@5:	mov	al, ch
	or	al, 54h
	stosb
@@6:	mov	ax, bx
	cmp	ax, 7Fh
	ja	@@7
	stosb
	jmp	short @@8
@@7:	or	ah, 80h
	xchg	ah, al
	stosw
@@8:	mov	word ptr ds:[PENDING_RECORD_END], di
	mov	ax, word ptr ds:[OBJ_BUFFER_USED]
	add	ax, 3F6h
	cmp	di, ax
	ja	@@9
	ret
@@9:	call	FLUSH_PENDING_RECORD
	jmp	CLEAR_PENDING_RECORD
@@10:	push	cx
	push	si
	push	bx
	push	dx
	call	FLUSH_PENDING_RECORD
	pop	dx
	pop	bx
	pop	si
	pop	cx
@@11:	mov	al, 9Ch
	mov	ah, dl
	and	ah, 1
	or	al, ah
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al
	call	OMF_BEGIN_RECORD
	jmp	@@1

; WRITE_TRANSLATOR: a COMENT record (class 0) of the zero-ended text at SI.
WRITE_TRANSLATOR:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	xor	ax, ax
	stosw
@@1:	lodsb
	or	al, al
	je	@@2
	stosb
	jmp	@@1
@@2:	jmp	short OMF_END_RECORD

; WRITE_MODEND: the MODEND record (8Ah, 8Bh with a 32-bit offset): AL the module type (0, or
; a main module with its start address: frame and target methods CL, CH, indexes SI, DI, offset
; DX:BX).
WRITE_MODEND:	push	di
	push	ax
	mov	byte ptr ds:[OMF_RECORD_32BIT], 0
	or	al, al
	je	@@1
	or	dx, dx
	je	@@1
	mov	byte ptr ds:[OMF_RECORD_32BIT], 1
@@1:	mov	al, 8Ah
	or	al, byte ptr ds:[OMF_RECORD_32BIT]
	call	OMF_BEGIN_RECORD
	pop	ax
	or	al, al
	stosb
	je	@@2
	mov	al, cl
	mov	cl, 4
	shl	al, cl
	or	al, ch
	stosb
	mov	ax, si
	call	OMF_PUT_INDEX
	pop	ax
	call	OMF_PUT_INDEX
	mov	ax, bx
	stosw
	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0
	je	@@3
	mov	ax, dx
	stosw
	jmp	short @@3
@@2:	pop	ax
@@3:	jmp	short OMF_END_RECORD

; FATAL_OBJ_WRITE: the object file could not be written (fatal 6).
FATAL_OBJ_WRITE:	mov	byte ptr ds:[FATAL_ERROR_CODE], 6
	stc
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf

; OMF_END_RECORD: finish the record in the buffer ES that starts at OBJ_BUFFER_USED and ends at
; DI: its length, then its checksum; then OBJ_BUFFER_USED = the new end, or, when that is past
; OBJ_BUFFER_SIZE - 404h, the buffer is written to the object file (FLUSH_OBJ_BUFFER).
; PENDING_RECORD_TYPE is not changed.
OMF_END_RECORD:	push	bx
	push	si
	mov	bx, word ptr ds:[OBJ_BUFFER_USED]
	mov	ax, di
	sub	ax, 2
	sub	ax, bx
	mov	word ptr es:[bx+OMFR_LENGTH], ax
	mov	cx, di
	mov	si, word ptr ds:[OBJ_BUFFER_USED]
	sub	cx, si
	mov	bx, ds
	mov	ax, es
	mov	ds, ax
	xor	ax, ax
@@1:	lodsb
	add	ah, al
	loop	@@1
	mov	ds, bx
	mov	al, ah
	neg	al
	stosb
	pop	si
	pop	bx
	mov	ax, word ptr ds:[OBJ_BUFFER_SIZE]
	sub	ax, 404h
	cmp	di, ax
	ja	FLUSH_OBJ_BUFFER
	mov	word ptr ds:[OBJ_BUFFER_USED], di
	ret

; FLUSH_OBJ_BUFFER: the record buffer (DI bytes at ES) written to the object file.
FLUSH_OBJ_BUFFER:	push	bx
	push	si
	push	dx
	mov	cx, di
	mov	ax, es
	xor	dx, dx
	mov	bx, word ptr ds:[OBJ_FILE_HANDLE]
	push	cs
	call	DOS_WRITE
	pop	dx
	pop	si
	pop	bx
	jae	@@1
	jmp	FATAL_OBJ_WRITE
@@1:	mov	word ptr ds:[OBJ_BUFFER_USED], 0
	ret

; OMF_PUT_INDEX: an OMF index AX at ES:DI: one byte below 80h, else two with 80h set.
OMF_PUT_INDEX:	cmp	ax, 7Fh
	ja	@@1
	stosb
	ret
@@1:	or	ah, 80h
	xchg	ah, al
	stosw
	ret

; OMF_PUT_NAME: a name (its handle AX, CL characters, 63 at most) as a counted name into the
; record at ES:DI.
OMF_PUT_NAME:	push	si
	push	ds
	push	es
	xchg	si, di
	cmp	cl, 3Fh
	jb	@@1
	mov	cl, 3Fh
@@1:	push	cs
	call	SMALL_HANDLE_ADDRESS
	push	es
	pop	ds
	pop	es
	xchg	di, si
	xor	ch, ch
	mov	al, cl
	stosb
	rep movsb
	pop	ds
	pop	si
	ret

; OMF_BEGIN_RECORD: start an object record of type AL in the record buffer
; (PENDING_RECORD_END+2:[OBJ_BUFFER_USED]), leaving room for its length.
OMF_BEGIN_RECORD:	mov	es, word ptr ds:[PENDING_RECORD_END+2]
	mov	di, word ptr ds:[OBJ_BUFFER_USED]
	stosb
	add	di, 2
	ret
SEG2	ends

SEG3	segment para public 'CODE'
	assume	cs:SEG3

; EXPAND_MESSAGE: copy a message to ES:DI, putting in its shared parts (01h and a string's
; address, 02h and a fragment's number).
EXPAND_MESSAGE:	lodsb
	cmp	al, 2
	jbe	@@1
	stosb
	jmp	EXPAND_MESSAGE
@@1:	cmp	al, 1
	je	@@2
	cmp	al, 2
	je	@@3
	retf
@@2:	lodsw
	push	si
	push	ds
	mov	si, ax
	push	ss
	pop	ds
	push	cs
	call	EXPAND_MESSAGE
	pop	ds
	pop	si
	jmp	EXPAND_MESSAGE
@@3:	lodsb
	xor	ah, ah
	push	si
	push	ds
	push	ss
	pop	ds
	xor	si, si
	cmp	al, 0Fh
	jae	@@4
	mov	si, ax
	shl	si, 1
	mov	si, word ptr [si+MESSAGE_FRAGMENTS]
	push	cs
	call	EXPAND_MESSAGE
@@4:	pop	ds
	pop	si
	jmp	EXPAND_MESSAGE
SEG3	ends

SEG4	segment para public 'CODE'
	assume	cs:SEG4

; PRINT_TOTALS: reached by a jump from start once the command line is parsed: every file assembled
; (ASSEMBLE_FILE_SETS); then, when more than one file was assembled and the banner was printed
; (CONF_BANNER_SHOWN), the totals: "Files assembled", "Fatal errors", "Errors", "Warnings"; then
; the exit (EXIT_PROGRAM).
PRINT_TOTALS:	call	ASSEMBLE_FILE_SETS
	cmp	word ptr ds:[FILES_ASSEMBLED], 1
	jbe	EXIT_PROGRAM
	test	word ptr ds:[CONSOLE_FLAGS], CONF_BANNER_SHOWN
	je	EXIT_PROGRAM
	push	ds
	pop	es
	mov	di, TOKEN_TABLE
	mov	dx, FILES_ASSEMBLED_TEXT
	mov	cx, word ptr ds:[FILES_ASSEMBLED]
	call	@@1
	mov	dx, FATAL_ERRORS_TEXT
	mov	cx, word ptr ds:[TOTAL_FATAL_ERRORS]
	call	@@1
	mov	dx, ERRORS_TEXT
	mov	cx, word ptr ds:[TOTAL_ERRORS]
	call	@@1
	mov	dx, WARNINGS_TEXT
	mov	cx, word ptr ds:[TOTAL_WARNINGS]
	call	@@1
	mov	dx, CRLF_TEXT
	call	PRINT
	jmp	short EXIT_PROGRAM
@@1:	push	cx
	call	PRINT
	mov	di, TOKEN_TABLE
	pop	cx
	call	PUT_DECIMAL_TEXT
	mov	dx, TOKEN_TABLE
	call	PRINT
	ret
; FATAL_OUT_OF_MEMORY: "**Fatal** Out of memory" (for the command line's option blocks), then exit
; code 2.
FATAL_OUT_OF_MEMORY:	mov	dx, MSG_FATAL_OUT_OF_MEMORY
; PRINT_AND_FAIL: print the message DX, then exit code 2.
PRINT_AND_FAIL:	call	PRINT
; EXIT_FAILURE: exit code 2 ([EXIT_CODE]), then the exit.
EXIT_FAILURE:	mov	byte ptr ds:[EXIT_CODE], 2
; EXIT_PROGRAM: the exit to DOS with the code [EXIT_CODE] (DOS_EXIT).
EXIT_PROGRAM:	mov	al, byte ptr ds:[EXIT_CODE]
	jmp	far ptr DOS_EXIT

; ASSEMBLE_FILE_SETS: assemble each file of the command line's option sets in turn (from
; [FIRST_OPTION_SET]; a set starts with the word 1, its file entries of four zero-ended names each
; start at [set+0Eh] and end with a byte FFh). For each file: the file's error and warning counts
; cleared, the heap set up afresh (FAR_HEAP_INIT), the source, object, listing and xref names
; copied out, the module name (the source's base name, 8 characters, no extension) made at
; MODULE_NAME, the set's flags, passes and symbol length taken, FAR_ASSEMBLE_INIT, the banner unless
; /t, the set's option texts applied (kind 1, the /d, /j, /p and /w lines, through
; FAR_ASSEMBLE_LINE; others, /i paths, through FAR_ADD_INCLUDE_PATH), FAR_ASSEMBLE, the errors and
; the file's summary printed, the totals added to, FAR_ASSEMBLE_DONE, the heap's blocks given back
; (FREE_HEAP_SEGMENTS), and the object file deleted after an error (DELETE_OBJECT_FILE). A fatal
; error before the assembly (heap, ASSEMBLE_INIT or an option text) returns carry set and ends the
; loop.
ASSEMBLE_FILE_SETS:	les	di, dword ptr ds:[FIRST_OPTION_SET]
@@1:	cmp	word ptr es:[di], 1
	jne	@@3
	mov	si, word ptr es:[di+OPTSET_FILES]
@@2:	call	@@4
	jb	@@3
	cmp	byte ptr es:[si], 0FFh
	jne	@@2
	inc	si
	mov	di, si
	jmp	@@1
@@3:	ret
@@4:	cmp	byte ptr es:[si], 0FFh
	jne	@@5
	ret
@@5:	push	di
	push	es
	push	di
	push	es
	push	si
	mov	word ptr ds:[FILE_ERROR_COUNT], 0
	mov	word ptr ds:[FILE_WARNING_COUNT], 0
	mov	word ptr ds:[SOURCE_NAME_PTR], SOURCE_FILE_NAME
	mov	byte ptr ds:[DELETE_OBJECT_FILE], 0
	and	word ptr ds:[CONSOLE_FLAGS], -3
	call	far ptr FAR_HEAP_INIT
	jae	@@6
	pop	si
	pop	es
	pop	di
	push	si
	call	FATAL_EXIT_MESSAGE
	mov	al, 2
	call	NOTE_EXIT_CODE
	stc
	jmp	@@22
@@6:	pop	si
	pop	ds
	push	ss
	pop	es
	mov	di, SOURCE_FILE_NAME
	call	COPY_STRING_Z
	mov	di, OBJECT_FILE_NAME
	call	COPY_STRING_Z
	mov	di, LIST_FILE_NAME
	call	COPY_STRING_Z
	mov	di, XREF_FILE_NAME
	call	COPY_STRING_Z
	push	ds
	push	si
	push	ss
	pop	ds
	mov	si, SOURCE_FILE_NAME
	call	FILE_NAME_PART
	mov	cx, 4
	mov	di, MODULE_NAME
	rep movsw
	xor	al, al
	stosb
	mov	si, MODULE_NAME
	call	FIND_EXTENSION
	mov	byte ptr [si], 0
	pop	si
	pop	es
	pop	di
	push	si
	mov	bx, word ptr es:[di+OPTSET_HASH]
	mov	ax, word ptr es:[di+OPTSET_FLAGS]
	mov	word ptr ds:[OPTION_FLAGS], ax
	mov	ax, word ptr es:[di+OPTSET_PASSES]
	mov	word ptr ds:[PASSES_LEFT], ax
	mov	word ptr ds:[MAX_PASSES], ax
	mov	ax, word ptr es:[di+OPTSET_SIGLEN]
	mov	word ptr ds:[SIGNIFICANT_LENGTH], ax
	mov	word ptr ds:[MAX_RECORDED_ERRORS], 64h
	mov	word ptr ds:[MAX_RECORDED_MESSAGES], 0FFFFh
	push	ss
	pop	es
	mov	di, BANNER_TEXT
	xor	dh, dh
	dec	word ptr ds:[SOURCE_FILE_COUNT]
	jne	@@7
	or	dh, 2
@@7:	cmp	word ptr ds:[LISTING_FILE_COUNT], 0
	jne	@@8
	or	dh, 1
@@8:	cmp	byte ptr ds:[LIST_FILE_NAME], 0
	je	@@9
	dec	word ptr ds:[LISTING_FILE_COUNT]
@@9:	push	es
	mov	ax, 5920h
	mov	word ptr ds:[EXPR_STACK_LIMIT], ax
	mov	ax, 205h
	call	far ptr FAR_ASSEMBLE_INIT
	pop	es
	mov	byte ptr ds:[ASSEMBLY_ACTIVE], 1
	jae	@@10
	call	FATAL_EXIT_MESSAGE
	mov	al, 2
	call	NOTE_EXIT_CODE
	stc
	jmp	@@20
@@10:	test	word ptr ds:[OPTION_FLAGS], OPTF_QUIET
	jne	@@11
	call	PRINT_BANNER
@@11:	pop	si
	pop	es
	pop	di
	push	di
	push	es
	push	si
	lea	si, [di+OPTSET_TEXT]
	push	es
	pop	ds
@@12:	cmp	si, word ptr es:[di+OPTSET_FILES]
	jae	@@15
	lodsb
	push	ds
	push	es
	push	di
	push	ax
	push	ss
	pop	es
	mov	di, LINE_BUFFER
	mov	dx, di
	call	COPY_STRING_Z
	push	ss
	pop	ds
	pop	ax
	push	si
	cmp	al, 1
	je	@@13
	mov	byte ptr ds:[OPTION_SWITCH_TEXT+1], 'I'
	call	far ptr FAR_ADD_INCLUDE_PATH
	jmp	short @@14
@@13:	mov	byte ptr ds:[OPTION_SWITCH_TEXT+1], 'D'
	mov	di, dx
	call	far ptr FAR_ASSEMBLE_LINE
@@14:	pop	si
	pop	di
	pop	es
	pop	ds
	jae	@@12
	mov	ax, ss
	mov	ds, ax
	mov	es, ax
	call	@@23
	mov	dx, MSG_ERROR_OCCURRED	; (*2)
	call	PRINT
	mov	al, byte ptr ds:[SWITCH_CHAR]
	mov	byte ptr ds:[OPTION_SWITCH_TEXT], al
	mov	byte ptr ds:[OPTION_SWITCH_TEXT+2], 0
	mov	dx, OPTION_SWITCH_TEXT
	call	PRINT
	mov	dx, LIST_FILE_NAME
	call	PRINT
	mov	dx, COLON_TEXT
	call	PRINT
	call	FATAL_EXIT_MESSAGE
	mov	dx, CRLF_TEXT
	call	PRINT
	stc
	jmp	short @@20
@@15:	mov	ax, ss
	mov	ds, ax
	mov	es, ax
	mov	byte ptr ds:[ASSEMBLY_FATAL], 0
	mov	bx, SOURCE_FILE_NAME
	mov	dx, OBJECT_FILE_NAME
	mov	si, LIST_FILE_NAME
	mov	di, XREF_FILE_NAME
	cmp	byte ptr [si], 0
	jne	@@16
	mov	byte ptr [di], 0
@@16:	mov	cx, MODULE_NAME
	call	far ptr FAR_ASSEMBLE
	jae	@@17
	mov	byte ptr ds:[ASSEMBLY_FATAL], 1
	mov	byte ptr ds:[ASSEMBLY_FAILED], 1	; (*1)
@@17:	call	@@23
	cmp	byte ptr ds:[ASSEMBLY_FATAL], 1
	jne	@@18
	call	PRINT_BANNER
	call	FATAL_EXIT_MESSAGE
	inc	word ptr ds:[TOTAL_FATAL_ERRORS]
@@18:	test	word ptr ds:[CONSOLE_FLAGS], CONF_FILE_LINE_SHOWN
	je	@@19
	mov	dx, CRLF_TEXT
	call	PRINT
@@19:	inc	word ptr ds:[FILES_ASSEMBLED]
	mov	ax, word ptr ds:[FILE_ERROR_COUNT]
	add	word ptr ds:[TOTAL_ERRORS], ax
	mov	ax, word ptr ds:[FILE_WARNING_COUNT]
	add	word ptr ds:[TOTAL_WARNINGS], ax
	clc
@@20:	pushf
	call	far ptr FAR_ASSEMBLE_DONE
	mov	byte ptr ds:[ASSEMBLY_ACTIVE], 0
	call	far ptr FREE_HEAP_SEGMENTS
	cmp	byte ptr ds:[DELETE_OBJECT_FILE], 1
	jne	@@21
	mov	dx, OBJECT_FILE_NAME
	call	far ptr DOS_DELETE
@@21:	popf
@@22:	pop	si
	pop	es
	pop	di
	mov	word ptr ds:[SOURCE_NAME_PTR], 0
	ret
@@23:	call	far ptr FAR_REPORT_ERRORS
	test	word ptr ds:[CONSOLE_FLAGS], CONF_FILE_LINE_SHOWN
	je	@@26
	mov	dx, ERROR_MESSAGES_TEXT
	call	PRINT
	mov	cx, word ptr ds:[FILE_ERROR_COUNT]
	call	@@27
	mov	dx, WARNING_MESSAGES_TEXT
	call	PRINT
	mov	cx, word ptr ds:[FILE_WARNING_COUNT]
	call	@@27
	mov	dx, PASSES_TEXT
	call	PRINT
	mov	cx, word ptr ds:[MAX_PASSES]
	sub	cx, word ptr ds:[PASSES_LEFT]
	call	@@27
	mov	dx, REMAINING_MEMORY_TEXT
	call	PRINT
	call	far ptr FAR_FREE_ALL_POOLS
	cmp	ax, 0FFFh
	ja	@@24
	mov	cl, 4
	shl	ax, cl
	mov	dx, BYTES_TEXT
	jmp	short @@25
@@24:	mov	cl, 6
	shr	ax, cl
	mov	dx, KB_TEXT
@@25:	push	dx
	mov	cx, ax
	mov	di, ds
	mov	es, di
	mov	di, LIST_FILE_NAME
	mov	dx, di
	call	PUT_DECIMAL_TEXT
	call	PRINT
	pop	dx
	call	PRINT
@@26:	ret
@@27:	jcxz	@@28
	mov	dx, ds
	mov	es, dx
	mov	di, LIST_FILE_NAME
	mov	dx, di
	call	PUT_DECIMAL_TEXT
	call	PRINT
	ret
@@28:	mov	dx, NONE_TEXT
	call	PRINT
	ret

; PRINT_MESSAGE_LINE: the banner and file line (PRINT_BANNER, each once), the message BX expanded
; (EXPAND_MESSAGE, into TOKEN_TABLE), a new line; far. CX says what it counts: -1 nothing; bit 15
; set a warning (FILE_WARNING_COUNT); otherwise an error: exit code at least 1, FILE_ERROR_COUNT
; one more, and DELETE_OBJECT_FILE set unless CX AND 7FFh is 24h. REPORT_ERRORS reaches it through
; a near stub whose offset FAR_REPORT_ERRORS passes.
PRINT_MESSAGE_LINE:	push	es
	push	ds
	pop	es
	push	cx
	push	bx
	call	PRINT_BANNER
	pop	si
	mov	di, TOKEN_TABLE
	push	di
	call	far ptr EXPAND_MESSAGE
	xor	al, al
	stosb
	pop	dx
	call	PRINT
	mov	dx, CRLF_TEXT
	call	PRINT
	pop	cx
	cmp	cx, -1
	je	@@1
	test	cx, 8000h
	je	@@2
	inc	word ptr ds:[FILE_WARNING_COUNT]
@@1:	clc
	pop	es
	retf
@@2:	mov	al, 1
	call	NOTE_EXIT_CODE
	inc	word ptr ds:[FILE_ERROR_COUNT]
	and	cx, ERRF_NUMBER
	cmp	cx, 24h
	je	@@1
	mov	byte ptr ds:[DELETE_OBJECT_FILE], 1
	jmp	@@1

; TO_UPPER: AL in upper case.
TO_UPPER:	cmp	al, 'a'
	jb	@@1
	cmp	al, 'z'
	ja	@@1
	sub	al, 'a'-'A'
@@1:	ret

; STRING_LENGTH: CX = the length of the zero-ended string at ES:DI.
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

; COPY_STRING_Z: copy the zero-ended string at SI to DI, with its zero.
COPY_STRING_Z:	lodsb
	stosb
	or	al, al
	jne	COPY_STRING_Z
	ret

; FIND_CHAR: SI moved to the first character AL in the zero-ended string at SI (to its ending zero
; when AL is 0); when AL is not in it, SI is left where it was. AX kept. The flags give no useful
; result (zero flag clear after a find, from the DEC SI; set when not found); no caller tests
; them.
FIND_CHAR:	push	ax
	push	si
	mov	ah, al
@@1:	lodsb
	cmp	al, ah
	je	@@2
	or	al, al
	jne	@@1
	pop	si
	pop	ax
	ret
@@2:	dec	si
	pop	ax
	pop	ax
	ret

; MATCH_PREFIX: zero flag when the text at SI, up to and including its first zero or character AL,
; is the same as the text at ES:DI (ES:DI must have that ending character at the same place: with
; AL = ".", "FOO.ASM" matches "FOO.OBJ", while "FOO" matches neither "FOOBAR" nor "FOO.OBJ"). AH =
; the AL passed; SI and DI changed. PRINT_BANNER uses it to leave out the object name when that
; name is the source name (directories included) up to and including its first ".".
MATCH_PREFIX:	mov	ah, al
@@1:	lodsb
	or	al, al
	je	@@2
	cmp	al, ah
	je	@@2
	cmp	al, byte ptr es:[di]
	jne	@@2
	inc	di
	jmp	@@1
@@2:	cmp	al, byte ptr es:[di]
	ret

; PUT_DECIMAL_TEXT: CX (unsigned) in decimal at ES:DI, without leading zeros (at least one digit),
; zero-ended; AX and DI kept, CX changed.
PUT_DECIMAL_TEXT:	push	ax
	push	si
	push	di
	mov	ah, '0'
	mov	si, 2710h
	call	@@1
	mov	si, 3E8h
	call	@@1
	mov	si, 64h
	call	@@1
	mov	si, 0Ah
	call	@@1
	mov	si, 1
	mov	ah, 0FFh
	call	@@1
	xor	al, al
	stosb
	pop	di
	pop	si
	pop	ax
	ret
@@1:	mov	al, '0'-1
@@2:	inc	al
	sub	cx, si
	jae	@@2
	add	cx, si
	cmp	al, ah
	je	@@3
	mov	ah, 0FFh
	stosb
@@3:	ret

; IS_PATH_SEPARATOR: zero flag when AL is "\" or ":".
IS_PATH_SEPARATOR:	cmp	al, '\'
	je	@@1
	cmp	al, ':'
@@1:	ret

; FILE_NAME_PART, FIND_EXTENSION: SI at the name after a path's directories; then at its ".".
FILE_NAME_PART:	push	cx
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
	dec	si
@@2:	inc	si
	inc	si
	cld
	pop	es
	pop	di
	pop	cx
	ret
FIND_EXTENSION:	lodsb
	or	al, al
	je	@@1
	cmp	al, '.'
	jne	FIND_EXTENSION
@@1:	dec	si
	ret

; PRINT, PRINT_CS, PRINT_STRING: write the zero-ended string at DX (in DS, or in CS) to the
; standard output.
PRINT:	push	es
	push	ds
	pop	es
	call	PRINT_STRING
	pop	es
	ret
PRINT_CS:	push	es
	push	cs
	pop	es
	call	PRINT_STRING
	pop	es
	ret
PRINT_STRING:	push	di
	mov	di, dx
	call	STRING_LENGTH
	mov	bx, 1
	mov	ax, es
	call	far ptr DOS_WRITE
	pop	di
	ret

; NOTE_EXIT_CODE: raise the exit code (EXIT_CODE) to AL.
NOTE_EXIT_CODE:	cmp	al, byte ptr ds:[EXIT_CODE]
	jbe	@@1
	mov	byte ptr ds:[EXIT_CODE], al
@@1:	ret

; FATAL_EXIT_MESSAGE: the fatal error [FATAL_ERROR_CODE]'s message (FATAL_MESSAGE_TABLE); exit code
; 2.
FATAL_EXIT_MESSAGE:	push	ss
	pop	es
	mov	al, byte ptr ss:[FATAL_ERROR_CODE]
	cmp	al, 0Eh
	jb	@@1
	xor	al, al
@@1:	mov	bl, al
	xor	bh, bh
	shl	bx, 1
	mov	dx, word ptr [bx+FATAL_MESSAGE_TABLE]
	call	PRINT
	mov	al, 2
	call	NOTE_EXIT_CODE
	stc
	ret

; PRINT_BANNER: the banner (once), then "Assembling file:" with the source and object names.
PRINT_BANNER:	push	ds
	pop	es
	test	word ptr ds:[CONSOLE_FLAGS], CONF_BANNER_SHOWN
	jne	@@1
	or	word ptr ds:[CONSOLE_FLAGS], CONF_BANNER_SHOWN
	mov	dx, BANNER_TEXT
	call	PRINT
	mov	dx, COPYRIGHT_TEXT
	call	PRINT
@@1:	cmp	word ptr ds:[SOURCE_NAME_PTR], 0
	je	@@3
	test	word ptr ds:[CONSOLE_FLAGS], CONF_FILE_LINE_SHOWN
	jne	@@3
	or	word ptr ds:[CONSOLE_FLAGS], CONF_FILE_LINE_SHOWN
	mov	dx, CRLF_TEXT
	call	PRINT
	mov	dx, ASSEMBLING_FILE_TEXT
	call	PRINT
	mov	dx, word ptr ds:[SOURCE_NAME_PTR]
	call	PRINT
	mov	si, word ptr ds:[SOURCE_NAME_PTR]
	mov	di, OBJECT_FILE_NAME
	mov	al, '.'
	call	MATCH_PREFIX
	je	@@2
	cmp	byte ptr ds:[OBJECT_FILE_NAME], 0
	je	@@2
	mov	dx, TO_TEXT
	call	PRINT
	mov	dx, OBJECT_FILE_NAME
	call	PRINT
@@2:	mov	dx, CRLF_TEXT
	call	PRINT
@@3:	ret

; WRITE_OUT_LINE: DI-1 characters at BX written to the standard output, then a new line (%OUT).
WRITE_OUT_LINE:	mov	dx, bx
	mov	bx, 1
	mov	ax, ds
	mov	cx, di
	dec	cx
	call	far ptr DOS_WRITE
	mov	dx, CRLF_TEXT
	call	PRINT
	retf

; The fatal messages of the command line and the help screen, printed from CS (PRINT_CS).
MSG_INVALID_COMMAND_LINE	db	'**Fatal** Invalid command line', 0Dh, 0Ah, 0
MSG_BAD_SWITCH	db	'**Fatal** Bad switch: ', 0
MSG_SWITCH_CRLF	db	0Dh, 0Ah, 0
MSG_MISSING_SWITCH	db	'**Fatal** Missing switch character', 0Dh, 0Ah, 0
MSG_INVALID_NUMBER	db	'**Fatal** Invalid number after ', 0
MSG_INVALID_ARGUMENT	db	'**Fatal** Invalid argument after ', 0
MSG_CANT_FIND_FILE	db	"**Fatal** Can't find @file ", 0
MSG_HELP	db	'Syntax:  TASM [options] source [,object] [,listing] [,xref]', 0Dh, 0Ah
	db	'/a,/s         Alphabetic or Source-code segment ordering', 0Dh, 0Ah
	db	'/c            Generate cross-reference in listing', 0Dh, 0Ah
	db	'/dSYM[=VAL]   Define symbol SYM = 0, or = value VAL', 0Dh, 0Ah
	db	'/e,/r         Emulated or Real floating-point instructions', 0Dh, 0Ah
	db	'/h,/?         Display this help screen', 0Dh, 0Ah
	db	'/iPATH        Search PATH for include files', 0Dh, 0Ah
	db	'/jCMD         Jam in an assembler directive CMD (eg. /jIDEAL)', 0Dh, 0Ah
	db	'/kh#          Hash table capacity # symbols', 0Dh, 0Ah
	db	'/l,/la        Generate listing: l=normal listing, la=expanded listing', 0Dh, 0Ah
	db	'/ml,/mx,/mu   Case sensitivity on symbols: ml=all, mx=globals, mu=none', 0Dh, 0Ah
	db	'/mv#          Set maximum valid length for symbols', 0Dh, 0Ah
	db	'/m#           Allow # multiple passes to resolve forward references', 0Dh, 0Ah
	db	'/n            Suppress symbol tables in listing', 0Dh, 0Ah
	db	'/o,/op        Generate overlay object code, Phar Lap-style 32-bit fixups', 0Dh, 0Ah
	db	'/p            Check for code segment overrides in protected mode', 0Dh, 0Ah
	db	'/q            Suppress OBJ records not needed for linking', 0Dh, 0Ah
	db	'/t            Suppress messages if successful assembly', 0Dh, 0Ah
	db	'/w0,/w1,/w2   Set warning level: w0=none, w1=w2=warnings on', 0Dh, 0Ah
	db	'/w-xxx,/w+xxx Disable (-) or enable (+) warning xxx', 0Dh, 0Ah
	db	'/x            Include false conditionals in listing', 0Dh, 0Ah
	db	'/z            Display source line with error message', 0Dh, 0Ah
	db	'/zi,/zd       Debug info: zi=full, zd=line numbers only', 0

; start: the program's entry: DS = SS = SEG5, the command tail zero-ended, the program's path found
; after the environment (DOS 3 up); the command line parsed, then the files assembled
; (PRINT_TOTALS); no file: the banner and help.
start:	cld
	mov	ax, SEG5
	mov	ds, ax
	cli
	mov	ss, ax
	mov	sp, STACK_TOP
	sti
	mov	bx, 81h
	mov	word ptr ds:[COMMAND_TAIL_PTR], bx
	mov	word ptr ds:[PSP_SEGMENT], es
	add	bl, byte ptr es:[PSP_TAIL_LENGTH]
	mov	byte ptr es:[bx], 0
	mov	word ptr ds:[ENVIRONMENT_SEGMENT], 0
	mov	ah, FN_VERSION
	int	21h
	cmp	al, 3
	jb	@@2
	mov	ax, word ptr es:[PSP_ENV]
	mov	word ptr ds:[ENVIRONMENT_SEGMENT], ax
	push	ds
	mov	ds, ax
	xor	si, si
@@1:	xor	al, al
	call	FIND_CHAR
	inc	si
	cmp	byte ptr [si], 0
	jne	@@1
	inc	si
	inc	si
	inc	si
	pop	ds
	mov	word ptr ds:[PROGRAM_PATH_OFFSET], si
@@2:	push	ss
	pop	es
	push	es
	call	far ptr DOS_INIT
	pop	es
	call	RESPONSE_INIT
	call	OPTION_SETS_INIT
	jmp	short @@3
@@3:	call	PARSE_COMMAND_LINE
	jb	@@5
	cmp	word ptr ds:[SOURCE_FILE_COUNT], 0
	je	@@4
	mov	cl, 4
	mov	ax, word ptr ds:[OPTION_BLOCK_END]
	sub	ax, word ptr ds:[FIRST_OPTION_SET]
	add	ax, 12h
	shr	ax, cl
	mov	cx, ax
	mov	ax, word ptr ds:[FIRST_OPTION_SET+2]
	push	es
	call	far ptr DOS_RESIZE_SEGMENT
	pop	es
	jmp	PRINT_TOTALS
@@4:	call	PRINT_BANNER
	mov	dx, offset MSG_HELP
	call	PRINT_CS
	jmp	EXIT_PROGRAM
@@5:	call	PRINT_BANNER
	mov	dx, offset MSG_INVALID_COMMAND_LINE
	call	PRINT_CS
	jmp	EXIT_FAILURE

; TO_LOWER: AL in lower case.
TO_LOWER:	cmp	al, 'A'
	jb	@@1
	cmp	al, 'Z'
	ja	@@1
	add	al, 'a'-'A'
@@1:	ret

; COPY_STRING_KEEP: copy the zero-ended string at SI to DI, with its zero; unlike COPY_STRING_Z, SI
; and DI are kept.
COPY_STRING_KEEP:	push	si
	push	di
@@1:	lodsb
	stosb
	or	al, al
	jne	@@1
	pop	di
	pop	si
	ret

; APPEND_OPTION_TEXT: the zero-ended text at SI appended to the end of the zero-ended text at DI
; (COPY_STRING_KEEP); AX, SI and DI kept.
APPEND_OPTION_TEXT:	push	ax
	push	si
	push	di
	xchg	si, di
	xor	al, al
	call	FIND_CHAR
	xchg	si, di
	call	COPY_STRING_KEEP
	pop	di
	pop	si
	pop	ax
	ret

; IS_SWITCH_CHAR: zero flag when AL is "-" or "/" (the one used is noted at [SWITCH_CHAR]).
IS_SWITCH_CHAR:	cmp	al, '-'
	je	@@1
	cmp	al, '/'
	je	@@1
	ret
@@1:	mov	byte ptr ds:[SWITCH_CHAR], al
	ret

; HAS_WILDCARD: zero flag when the name at SI has a "?" or "*".
HAS_WILDCARD:	push	si
@@1:	lodsb
	or	al, al
	je	@@3
	cmp	al, '?'
	je	@@2
	cmp	al, '*'
	jne	@@1
@@2:	pop	si
	ret
@@3:	inc	al
	pop	si
	ret

; IS_DIRECTORY_NAME, MAKE_FILE_NAME, DEFAULT_EXTENSION, START_FILE_SET, END_OPTION_SET,
; ADD_SOURCE_NAME, ADD_FILE_NAMES: parts of PARSE_COMMAND_LINE; all but the first have their
; own comments below. IS_DIRECTORY_NAME: zero flag when the file name at SI names a directory: it
; ends in "\" or ":", or DOS_OPEN of it (with AL, here the name's last character, as the open
; mode) fails with error 5 (access denied); a file that opens is closed again (zero flag clear).
; An empty name gives AL = 1, zero flag clear, carry set. PARSE_COMMAND_LINE uses it to turn a
; directory given for the object, listing or xref file into "dir\*".
IS_DIRECTORY_NAME:	cmp	byte ptr [si], 0
	je	@@4
	push	dx
	push	si
@@1:	lodsb
	or	al, al
	jne	@@1
	dec	si
	dec	si
	lodsb
	pop	si
	call	IS_PATH_SEPARATOR
	je	@@3
	mov	dx, si
	call	far ptr DOS_OPEN
	jb	@@2
	call	far ptr DOS_CLOSE
	xor	ax, ax
@@2:	cmp	ax, 5
@@3:	pop	dx
	ret
@@4:	xor	al, al
	inc	al
	stc
	ret

; FILL_WILDCARDS: the name pattern at SI written to DI with its wildcards filled from the name at
; BX: a drive ("x:") copied first; "?" takes BX's next character; "*" takes BX's characters up to
; its "." or its end; any other character is copied and BX steps one character on; the result
; zero-ended. MAKE_FILE_NAME uses it to make "*.OBJ" and the like into a name from the source's.
FILL_WILDCARDS:	cmp	byte ptr [si], 0
	je	@@1
	cmp	byte ptr [si+1], ':'
	jne	@@1
	movsb
	movsb
@@1:	lodsb
	or	al, al
	je	@@6
	cmp	al, '?'
	je	@@2
	cmp	al, '*'
	je	@@3
	stosb
	cmp	byte ptr [bx], 0
	je	@@1
	inc	bx
	jmp	@@1
@@2:	mov	al, byte ptr [bx]
	inc	bx
	stosb
	jmp	@@1
@@3:	xchg	si, bx
@@4:	lodsb
	or	al, al
	je	@@5
	cmp	al, '.'
	je	@@5
	stosb
	jmp	@@4
@@5:	xchg	si, bx
	dec	bx
	jmp	@@1
@@6:	xor	al, al
	stosb
	ret
; MAKE_FILE_NAME: the file name pattern SI (the object, listing or xref field of the command line)
; copied to DI; then the name part of the copy, after its directories (FILE_NAME_PART), rewritten
; from the pattern's name part with its wildcards filled from the name part of the source name BX
; (FILL_WILDCARDS): "dir\*" with the source "x\FOO.ASM" gives "dir\FOO".
MAKE_FILE_NAME:	push	si
	push	di
@@1:	lodsb
	stosb
	or	al, al
	jne	@@1
	pop	di
	pop	si
	call	FILE_NAME_PART
	push	si
	mov	si, di
	call	FILE_NAME_PART
	mov	di, si
	mov	si, bx
	call	FILE_NAME_PART
	mov	bx, si
	pop	si
	call	FILL_WILDCARDS
	ret

; DEFAULT_EXTENSION: the extension SI added to the file name DI when it is not empty and has none.
DEFAULT_EXTENSION:	cmp	byte ptr [di], 0
	je	@@3
	push	si
	push	di
	xchg	si, di
	call	FILE_NAME_PART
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
@@3:	ret

; DEFAULT_OPTIONS: TASM.CFG read, the default file names and options set.
DEFAULT_OPTIONS:	call	READ_CONFIG
	mov	si, STAR_NAME
	mov	di, NAME_BUFFER
	call	COPY_STRING_KEEP
	mov	si, EMPTY_TEXT
	mov	di, TEXT_BUFFER
	call	COPY_STRING_KEEP
	mov	si, EMPTY_TEXT
	mov	di, NUMBER_BUFFER
	call	COPY_STRING_KEEP
	ret

; IS_ARG_SEPARATOR, IS_NAME_END: AL ends an argument (blank, ",", ";", "=", "+", or a switch
; character), or a name in one.
IS_ARG_SEPARATOR:	cmp	al, ' '
	ja	@@1
	cmp	al, al
	ret
@@1:	push	cx
	push	di
	mov	di, ARG_SEPARATORS
	mov	cx, 5
	repne scasb
	je	@@2
	call	IS_SWITCH_CHAR
@@2:	pop	di
	pop	cx
	ret
IS_NAME_END:	cmp	al, ' '
	jbe	@@1
	push	cx
	push	di
	mov	di, NAME_END_CHARS
	mov	cx, 0Ah
	repne scasb
	pop	di
	pop	cx
	ret
@@1:	cmp	al, al
	ret

; COPY_ARG_TEXT: the argument's text, up to a byte 20h or below or a character of NAME_END_CHARS
; (IS_NAME_END), copied to the buffer [ARG_TEXT_DEST] points at (ES:DI); when any was copied it is
; zero-ended and AL = 0 (zero flag set); when none, nothing is written and AL = 1 (zero flag
; clear).
COPY_ARG_TEXT:	mov	di, word ptr ds:[ARG_TEXT_DEST]
@@1:	call	PEEK_ARG_CHAR
	call	IS_NAME_END
	je	@@2
	call	NEXT_ARG_CHAR
	stosb
	jmp	@@1
@@2:	cmp	di, word ptr ds:[ARG_TEXT_DEST]
	je	@@3
	mov	byte ptr es:[di], 0
	xor	al, al
	ret
@@3:	xor	al, al
	inc	al
	ret
; READ_ARG_TEXT: copy the argument text to [ARG_TEXT_DEST] (ES:DI) up to a "," or any byte 20h or
; below; when any was copied it is zero-ended and AL = 0 (zero flag set); when none, nothing is
; written and AL = 1.
READ_ARG_TEXT:	mov	di, word ptr ds:[ARG_TEXT_DEST]
@@1:	call	PEEK_ARG_CHAR
	cmp	al, ' '
	jbe	@@2
	cmp	al, ','
	je	@@2
	call	NEXT_ARG_CHAR
	stosb
	jmp	@@1
@@2:	cmp	di, word ptr ds:[ARG_TEXT_DEST]
	je	@@3
	mov	byte ptr es:[di], 0
	xor	al, al
	ret
@@3:	xor	al, al
	inc	al
	ret

; SKIP_TO_ARG, SKIP_TO_NEXT_ARG: past the blanks to the next argument, carrying out the options met
; on the way (DO_OPTION after a switch character); AX = 0 at the end of the arguments. SKIP_TO_ARG
; then copies a name (COPY_ARG_TEXT, to [ARG_TEXT_DEST]): AX = 1; when the next character ends a
; name instead, it is taken into ARG_DELIMITER and AX = 3. SKIP_TO_NEXT_ARG only looks: AX = 3 with
; the character in ARG_DELIMITER (not taken) when it ends a name, else AX = 1 (a name follows).
SKIP_TO_ARG:	call	PEEK_ARG_CHAR
	or	al, al
	je	@@2
	cmp	al, ' '
	ja	@@1
	call	NEXT_ARG_CHAR
	jmp	SKIP_TO_ARG
@@1:	call	IS_SWITCH_CHAR
	je	@@3
	call	COPY_ARG_TEXT
	je	@@4
	call	NEXT_ARG_CHAR
	mov	byte ptr ds:[ARG_DELIMITER], al
	mov	ax, 3
	ret
@@2:	mov	ax, 0
	ret
@@3:	call	NEXT_ARG_CHAR
	push	word ptr ds:[ARG_TEXT_DEST]
	call	DO_OPTION
	pop	word ptr ds:[ARG_TEXT_DEST]
	jmp	SKIP_TO_ARG
@@4:	mov	ax, 1
	ret
SKIP_TO_NEXT_ARG:	call	PEEK_ARG_CHAR
	or	al, al
	je	@@3
	cmp	al, ' '
	ja	@@1
	call	NEXT_ARG_CHAR
	jmp	SKIP_TO_NEXT_ARG
@@1:	call	IS_SWITCH_CHAR
	je	@@2
	call	IS_NAME_END
	jne	@@4
	call	PEEK_ARG_CHAR
	mov	byte ptr ds:[ARG_DELIMITER], al
	mov	ax, 3
	ret
@@2:	call	NEXT_ARG_CHAR
	push	word ptr ds:[ARG_TEXT_DEST]
	call	DO_OPTION
	pop	word ptr ds:[ARG_TEXT_DEST]
	jmp	SKIP_TO_NEXT_ARG
@@3:	mov	ax, 0
	ret
@@4:	mov	ax, 1
	ret

; PARSE_ARG_NUMBER: AX = the number that comes next in the arguments (after /b, /kh, /ks, /m, /mv,
; /w): decimal, or hexadecimal when it ends in "h" (digits a-f need the "h"), at most 32 digits,
; followed by an argument separator (IS_ARG_SEPARATOR); carry set and AX = 0 when there is no such
; number.
PARSE_ARG_NUMBER:	push	bp
	sub	sp, 20h
	mov	bp, sp
	push	si
	call	PEEK_ARG_CHAR
	cmp	al, '0'
	jb	@@8
	cmp	al, '9'
	ja	@@8
	mov	bl, 0Ah
	xor	si, si
@@1:	push	si
	call	PEEK_ARG_CHAR
	call	TO_LOWER
	call	IS_ARG_SEPARATOR
	pop	si
	je	@@3
	cmp	si, 20h
	jae	@@8
	cmp	al, '0'
	jb	@@3
	cmp	al, '9'
	jbe	@@2
	cmp	al, 'a'
	jb	@@3
	cmp	al, 'f'
	ja	@@3
	mov	bl, 10h
	sub	al, 'a'-'0'-10
@@2:	sub	al, '0'
	mov	byte ptr [bp+si], al
	push	si
	call	NEXT_ARG_CHAR
	pop	si
	inc	si
	jmp	@@1
@@3:	mov	byte ptr [bp+si], 0FFh
	call	PEEK_ARG_CHAR
	call	TO_LOWER
	cmp	al, 'h'
	jne	@@4
	call	NEXT_ARG_CHAR
	mov	bl, 10h
	jmp	short @@5
@@4:	cmp	bl, 10h
	je	@@8
@@5:	call	PEEK_ARG_CHAR
	call	IS_ARG_SEPARATOR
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
	jmp	@@6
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

; OPTION_SETS_INIT, RESPONSE_INIT: the option sets' memory and pointers, and the @file reader's
; state, set up.
OPTION_SETS_INIT:	mov	ax, 1000h
	call	far ptr DOS_ALLOC_SEGMENT
	mov	word ptr ds:[CURRENT_OPTION_SET+2], ax
	mov	word ptr ds:[FIRST_OPTION_SET+2], ax
	xor	ax, ax
	mov	word ptr ds:[CURRENT_OPTION_SET], ax
	mov	word ptr ds:[FIRST_OPTION_SET], ax
	mov	word ptr ds:[OPTION_BLOCK_LIMIT], 0FFFFh
	ret

; START_FILE_SET: see the comment at IS_DIRECTORY_NAME, above.
START_FILE_SET:	push	es
	les	di, dword ptr ds:[CURRENT_OPTION_SET]
	lea	ax, [di+OPTSET_TEXT]
	cmp	ax, word ptr ds:[OPTION_BLOCK_LIMIT]
	jae	@@1
	mov	word ptr es:[di], 1
	mov	word ptr es:[di+OPTSET_FLAGS], OPTF_REAL_8087
	mov	word ptr es:[di+OPTSET_PASSES], 1
	mov	word ptr es:[di+OPTSET_SIGLEN], 0FFh
	mov	word ptr es:[di+OPTSET_HEAP], 0
	mov	word ptr es:[di+OPTSET_HASH], 1FFFh
	mov	word ptr es:[di+OPTSET_TEXT_END], ax
	mov	word ptr es:[di+OPTSET_FILES], ax
	mov	word ptr ds:[OPTION_BLOCK_END], ax
	pop	es
	ret
@@1:	jmp	FATAL_OUT_OF_MEMORY

; END_OPTION_SET: the current option set ended with a byte FFh, and [CURRENT_OPTION_SET] moved
; past it to a zero word, which ends the list of sets unless START_FILE_SET begins another set
; there (out of memory when the block is full).
END_OPTION_SET:	push	es
	mov	es, word ptr ds:[CURRENT_OPTION_SET+2]
	mov	ax, word ptr ds:[OPTION_BLOCK_END]
	mov	di, ax
	add	ax, 3
	jb	@@1
	cmp	ax, word ptr ds:[OPTION_BLOCK_LIMIT]
	jae	@@1
	mov	al, 0FFh
	stosb
	mov	word ptr ds:[CURRENT_OPTION_SET], di
	mov	ax, 0
	stosw
	pop	es
	ret
@@1:	jmp	FATAL_OUT_OF_MEMORY

; ADD_SOURCE_NAME: the source file name (SOURCE_FILE_NAME), if any, added to the option sets'
; block, and [SOURCE_FILE_COUNT] one more (out of memory when the block is full).
ADD_SOURCE_NAME:	cmp	byte ptr ds:[SOURCE_FILE_NAME], 0
	je	@@1
	mov	di, SOURCE_FILE_NAME
	mov	si, di
	call	STRING_LENGTH
	inc	cx
	push	es
	mov	es, word ptr ds:[CURRENT_OPTION_SET+2]
	mov	di, word ptr ds:[OPTION_BLOCK_END]
	add	cx, di
	jb	@@2
	cmp	cx, word ptr ds:[OPTION_BLOCK_LIMIT]
	jae	@@2
	call	COPY_STRING_Z
	pop	es
	mov	word ptr ds:[OPTION_BLOCK_END], di
	inc	word ptr ds:[SOURCE_FILE_COUNT]
@@1:	ret
@@2:	jmp	FATAL_OUT_OF_MEMORY

; ADD_FILE_NAMES: see the comment at IS_DIRECTORY_NAME, above.
ADD_FILE_NAMES:	mov	si, di
	mov	di, OBJECT_FILE_NAME
	call	STRING_LENGTH
	mov	dx, cx
	mov	di, LIST_FILE_NAME
	call	STRING_LENGTH
	add	dx, cx
	mov	di, XREF_FILE_NAME
	call	STRING_LENGTH
	add	cx, dx
	add	cx, 3
	mov	es, word ptr ds:[CURRENT_OPTION_SET+2]
	push	si
	call	OPTION_ROOM
	pop	di
	mov	si, OBJECT_FILE_NAME
	call	COPY_STRING_Z
	mov	si, LIST_FILE_NAME
	call	COPY_STRING_Z
	mov	si, XREF_FILE_NAME
	call	COPY_STRING_Z
	cmp	byte ptr ds:[LIST_FILE_NAME], 0
	je	@@1
	inc	word ptr ds:[LISTING_FILE_COUNT]
@@1:	ret

; ADD_OPTION_TEXT: the byte AL and the zero-ended string SI inserted in the current option set at
; [set+0Ch] (OPTION_ROOM): after the texts ADD_OPTION_TEXT added earlier, but ahead of any /i
; paths from TASM.CFG, which ADD_OPTION_STRING keeps between [set+0Ch] and [set+0Eh]; [set+0Ch]
; moved past it, and [set+0Eh], where the set's file names start, moved up as much. AL is the
; text's kind: 1 for a line assembled before the source (/d, /j, /p, /w), 0 for an include path
; (/i).
ADD_OPTION_TEXT:	push	es
	push	si
	push	ax
	mov	di, si
	call	STRING_LENGTH
	inc	cx
	inc	cx
	les	di, dword ptr ds:[CURRENT_OPTION_SET]
	mov	si, word ptr es:[di+OPTSET_TEXT_END]
	push	si
	push	cx
	call	OPTION_ROOM
	pop	cx
	pop	di
	pop	ax
	pop	si
	cld
	stosb
	call	COPY_STRING_Z
	mov	si, word ptr ds:[CURRENT_OPTION_SET]
	mov	word ptr es:[si+OPTSET_TEXT_END], di
	add	word ptr es:[si+OPTSET_FILES], cx
	pop	es
	ret
; ADD_OPTION_STRING: the byte AL and the zero-ended string SI inserted in the current option set at
; [set+0Eh], after its option text (ADD_OPTION_TEXT inserts at [set+0Ch]); used for OPT_I_PATH's /i
; paths read from the configuration file (READING_CONFIG_FILE set).
ADD_OPTION_STRING:	push	es
	push	si
	push	ax
	mov	di, si
	call	STRING_LENGTH
	inc	cx
	inc	cx
	les	di, dword ptr ds:[CURRENT_OPTION_SET]
	mov	si, word ptr es:[di+OPTSET_FILES]
	push	si
	call	OPTION_ROOM
	pop	di
	pop	ax
	pop	si
	stosb
	call	COPY_STRING_Z
	mov	si, word ptr ds:[CURRENT_OPTION_SET]
	mov	word ptr es:[si+OPTSET_FILES], di
	pop	es
	ret

; OPTION_ROOM: a gap of CX bytes opened at ES:SI in the option sets' block: the bytes from SI to
; [OPTION_BLOCK_END] moved up by CX and [OPTION_BLOCK_END] advanced by CX ("**Fatal** Out of
; memory" when the new end would reach [OPTION_BLOCK_LIMIT] or wrap); the callers then write into
; the gap at their own SI.
OPTION_ROOM:	mov	di, word ptr ds:[OPTION_BLOCK_END]
	add	word ptr ds:[OPTION_BLOCK_END], cx
	mov	ax, di
	sub	ax, si
	mov	si, di
	add	di, cx
	jb	@@2
	cmp	di, word ptr ds:[OPTION_BLOCK_LIMIT]
	jae	@@2
	and	ax, ax
	je	@@1
	dec	si
	dec	di
	push	ds
	mov	cx, ax
	mov	ax, es
	mov	ds, ax
	std
	rep movsb
	cld
	pop	ds
@@1:	ret
@@2:	jmp	FATAL_OUT_OF_MEMORY

; PARSE_COMMAND_LINE: the arguments: options, and the files (source, object, listing, xref),
; with TASM.CFG first and @files on the way.
PARSE_COMMAND_LINE:	mov	byte ptr ds:[LINE_BUFFER], 0
	call	START_FILE_SET
	call	DEFAULT_OPTIONS
@@1:	call	SKIP_TO_NEXT_ARG
	cmp	ax, 0
	je	@@3
	call	@@4
	jb	@@2
	call	SKIP_TO_NEXT_ARG
	cmp	ax, 0
	je	@@3
	cmp	ax, 3
	jne	@@2
	cmp	byte ptr ds:[ARG_DELIMITER], ';'
	jne	@@2
	call	SKIP_TO_ARG
	call	END_OPTION_SET
	call	START_FILE_SET
	call	DEFAULT_OPTIONS
	jmp	@@1
@@2:	stc
	ret
@@3:	call	END_OPTION_SET
	clc
	ret
@@4:	call	@@9
	jb	@@8
	call	SKIP_TO_NEXT_ARG
	cmp	ax, 3
	jne	@@5
	cmp	byte ptr ds:[ARG_DELIMITER], '+'
	jne	@@5
	call	SKIP_TO_ARG
	jmp	@@4
@@5:	call	@@11
	call	@@14
	call	@@18
	les	di, dword ptr ds:[CURRENT_OPTION_SET]
	mov	di, word ptr ds:[OPTION_BLOCK_END]
	lds	si, dword ptr ds:[CURRENT_OPTION_SET]
	mov	si, word ptr [si+OPTSET_FILES]
@@6:	push	ss
	pop	es
	mov	di, SOURCE_FILE_NAME
	call	COPY_STRING_Z
	push	si
	push	ss
	pop	ds
	call	@@32
	pop	di
	call	ADD_FILE_NAMES
	cmp	di, word ptr ds:[OPTION_BLOCK_END]
	jae	@@7
	mov	ds, word ptr ds:[CURRENT_OPTION_SET+2]
	mov	si, di
	jmp	@@6
@@7:	mov	ax, ss
	mov	ds, ax
	mov	es, ax
	clc
@@8:	ret
@@9:	call	SKIP_TO_NEXT_ARG
	cmp	ax, 1
	jne	@@10
	mov	word ptr ds:[ARG_TEXT_DEST], LINE_BUFFER
	call	SKIP_TO_ARG
	mov	si, EXT_ASM
	mov	di, LINE_BUFFER
	call	DEFAULT_EXTENSION
	call	@@25
	clc
	ret
@@10:	stc
	ret
@@11:	mov	word ptr ds:[ARG_TEXT_DEST], NAME_BUFFER
	call	SKIP_TO_NEXT_ARG
	cmp	ax, 3
	jne	@@12
	cmp	byte ptr ds:[ARG_DELIMITER], ','
	jne	@@12
	call	SKIP_TO_ARG
@@12:	call	@@23
	cmp	byte ptr ds:[NAME_BUFFER], 0
	jne	@@13
	mov	si, STAR_NAME
	mov	di, NAME_BUFFER
	call	COPY_STRING_KEEP
	clc
	ret
@@13:	clc
	ret
@@14:	mov	word ptr ds:[ARG_DEFAULT_NAME], 0
	mov	word ptr ds:[ARG_TEXT_DEST], TEXT_BUFFER
	call	SKIP_TO_NEXT_ARG
	cmp	ax, 3
	jne	@@15
	cmp	byte ptr ds:[ARG_DELIMITER], ','
	jne	@@15
	call	SKIP_TO_ARG
	mov	word ptr ds:[ARG_DEFAULT_NAME], DEFAULT_LIST_NAME
@@15:	call	SKIP_TO_NEXT_ARG
	cmp	ax, 1
	jne	@@16
	call	@@23
	clc
	ret
@@16:	mov	si, word ptr ds:[ARG_DEFAULT_NAME]
	or	si, si
	je	@@17
	mov	di, TEXT_BUFFER
	call	COPY_STRING_KEEP
@@17:	clc
	ret
@@18:	mov	word ptr ds:[ARG_DEFAULT_NAME], 0
	mov	word ptr ds:[ARG_TEXT_DEST], NUMBER_BUFFER
	call	SKIP_TO_NEXT_ARG
	cmp	ax, 3
	jne	@@19
	cmp	byte ptr ds:[ARG_DELIMITER], ','
	jne	@@19
	call	SKIP_TO_ARG
	call	@@21
	mov	word ptr ds:[ARG_DEFAULT_NAME], STAR_XRF_NAME
@@19:	call	SKIP_TO_NEXT_ARG
	cmp	ax, 1
	je	@@20
	mov	si, word ptr ds:[ARG_DEFAULT_NAME]
	or	si, si
	je	@@22
	mov	di, NUMBER_BUFFER
	call	COPY_STRING_KEEP
	jmp	short @@21
@@20:	call	@@23
@@21:	push	es
	les	di, dword ptr ds:[CURRENT_OPTION_SET]
	or	word ptr es:[di+OPTSET_FLAGS], OPTF_CREF_IN_LISTING
	pop	es
@@22:	clc
	ret
@@23:	call	SKIP_TO_NEXT_ARG
	cmp	ax, 1
	jne	@@24
	call	SKIP_TO_ARG
	clc
	ret
@@24:	mov	di, word ptr ds:[ARG_TEXT_DEST]
	mov	byte ptr [di], 0
	clc
	ret
@@25:	mov	si, LINE_BUFFER
	call	HAS_WILDCARD
	jne	@@26
	call	@@28
	mov	byte ptr ds:[LINE_BUFFER], 0
	ret
@@26:	cmp	byte ptr [si], 0
	je	@@27
	mov	si, LINE_BUFFER
	mov	di, SOURCE_FILE_NAME
	call	COPY_STRING_KEEP
	call	@@31
@@27:	mov	byte ptr ds:[LINE_BUFFER], 0
	ret
@@28:	mov	si, LINE_BUFFER
	mov	di, SOURCE_FILE_NAME
	call	COPY_STRING_KEEP
	mov	dx, LINE_BUFFER
	mov	di, FIND_DATA
	xor	cx, cx
	call	far ptr FIND_FIRST
	jb	@@30
@@29:	push	si
	mov	si, SOURCE_FILE_NAME
	call	FILE_NAME_PART
	mov	di, si
	mov	si, FOUND_NAME
	call	COPY_STRING_KEEP
	call	@@31
	pop	si
	jb	@@30
	mov	di, FIND_DATA
	call	far ptr FIND_NEXT
	jae	@@29
@@30:	clc
	ret
@@31:	mov	byte ptr ds:[OBJECT_FILE_NAME], 0
	mov	byte ptr ds:[LIST_FILE_NAME], 0
	mov	byte ptr ds:[XREF_FILE_NAME], 0
	call	ADD_SOURCE_NAME
	ret
@@32:	mov	si, NAME_BUFFER
	call	@@35
	mov	si, NAME_BUFFER
	mov	di, OBJECT_FILE_NAME
	mov	bx, SOURCE_FILE_NAME
	call	MAKE_FILE_NAME
	mov	si, EXT_OBJ
	mov	di, OBJECT_FILE_NAME
	call	DEFAULT_EXTENSION
	mov	si, OBJECT_FILE_NAME
	call	@@38
	jne	@@33
	mov	byte ptr ds:[OBJECT_FILE_NAME], 0
@@33:	mov	si, TEXT_BUFFER
	call	@@35
	mov	si, TEXT_BUFFER
	mov	di, LIST_FILE_NAME
	mov	bx, SOURCE_FILE_NAME
	call	MAKE_FILE_NAME
	mov	si, EXT_LST
	mov	di, LIST_FILE_NAME
	call	DEFAULT_EXTENSION
	mov	si, LIST_FILE_NAME
	call	@@38
	mov	si, NUMBER_BUFFER
	call	@@35
	mov	si, NUMBER_BUFFER
	mov	di, XREF_FILE_NAME
	mov	bx, SOURCE_FILE_NAME
	call	MAKE_FILE_NAME
	mov	si, EXT_XRF
	mov	di, XREF_FILE_NAME
	call	DEFAULT_EXTENSION
	mov	si, XREF_FILE_NAME
	call	@@38
	jne	@@34
	mov	byte ptr ds:[XREF_FILE_NAME], 0
@@34:	ret
@@35:	push	si
	call	IS_DIRECTORY_NAME
	pop	si
	jne	@@37
	xor	al, al
	call	FIND_CHAR
	dec	si
	lodsb
	call	IS_PATH_SEPARATOR
	je	@@36
	mov	byte ptr [si], '\'
	inc	si
@@36:	mov	byte ptr [si], '*'
	inc	si
	mov	byte ptr [si], 0
@@37:	ret
@@38:	push	si
	mov	di, NUL_NAME
@@39:	lodsb
	cmp	byte ptr [di], 0
	je	@@40
	call	TO_UPPER
	cmp	al, byte ptr [di]
	jne	@@41
	inc	di
	jmp	@@39
@@40:	and	al, al
	je	@@41
	cmp	al, '.'
@@41:	pop	si
	ret

; RESPONSE_INIT: see the comment at OPTION_SETS_INIT, above.
RESPONSE_INIT:	mov	ax, word ptr ds:[COMMAND_TAIL_PTR]
	mov	word ptr ds:[ARG_POINTER], ax
	mov	ax, word ptr ds:[PSP_SEGMENT]
	mov	word ptr ds:[ARG_POINTER+2], ax
	xor	ax, ax
	mov	word ptr ds:[RESPONSE_HANDLE], ax
	mov	byte ptr ds:[PEEKED_ARG_CHAR], al
	mov	word ptr ds:[RESPONSE_STACK_TOP], RESPONSE_STACK
	ret
CONFIG_FILE_NAME	db	'TASM.CFG', 0

; READ_CONFIG: read TASM.CFG, from the current directory or TASM's own.
READ_CONFIG:	push	ds
	push	es
	push	di
	push	cs
	push	ds
	pop	es
	pop	ds
	mov	di, SOURCE_FILE_NAME
	mov	si, offset CONFIG_FILE_NAME
	call	COPY_STRING_Z
	pop	di
	pop	es
	pop	ds
	mov	byte ptr ds:[READING_CONFIG_FILE], 1
	call	OPEN_RESPONSE_FILE
	je	@@2
	mov	ax, word ptr ds:[ENVIRONMENT_SEGMENT]
	and	ax, ax
	je	@@1
	push	ds
	push	es
	push	di
	mov	si, word ptr ds:[PROGRAM_PATH_OFFSET]
	mov	ds, ax
	push	ss
	pop	es
	mov	di, SOURCE_FILE_NAME
	call	COPY_STRING_Z
	push	es
	pop	ds
	mov	si, SOURCE_FILE_NAME
	call	FILE_NAME_PART
	mov	di, si
	push	cs
	pop	ds
	mov	si, offset CONFIG_FILE_NAME
	call	COPY_STRING_Z
	pop	di
	pop	es
	pop	ds
	call	OPEN_RESPONSE_FILE
	je	@@2
@@1:	mov	byte ptr ds:[READING_CONFIG_FILE], 0
@@2:	ret

; OPEN_RESPONSE_FILE: open the file named at SOURCE_FILE_NAME (an @file, or TASM.CFG) as the
; source of the arguments: the current reader (its handle, and its file position or ARG_POINTER)
; pushed on the stack at RESPONSE_STACK_TOP (16 levels), the first 200h bytes read
; (READ_RESPONSE_BLOCK); zero flag set when opened. When it cannot be opened: while
; READING_CONFIG_FILE is set, return with the zero flag clear; otherwise, as when the stack is
; full, "**Fatal** Can't find @file" and the exit (ERROR_RESPONSE_FILE).
OPEN_RESPONSE_FILE:	cmp	word ptr ds:[RESPONSE_STACK_TOP], RESPONSE_STACK_END
	je	ERROR_RESPONSE_FILE
	mov	dx, SOURCE_FILE_NAME
	xor	al, al
	call	far ptr DOS_OPEN
	jb	@@4
	mov	si, word ptr ds:[RESPONSE_STACK_TOP]
	add	word ptr ds:[RESPONSE_STACK_TOP], 6
	mov	ax, word ptr ds:[RESPONSE_HANDLE]
	mov	word ptr [si], ax
	and	ax, ax
	je	@@1
	push	bx
	mov	bx, ax
	mov	al, 1
	xor	cx, cx
	xor	dx, dx
	call	far ptr DOS_SEEK
	mov	bx, word ptr ds:[RESPONSE_BUFFER_END]
	sub	bx, word ptr ds:[ARG_POINTER]
	sub	ax, bx
	sbb	dx, 0
	mov	word ptr [si+RSTK_POS], ax
	mov	word ptr [si+RSTK_POS_HIGH], dx
	pop	bx
	jmp	short @@2
@@1:	mov	ax, word ptr ds:[ARG_POINTER]
	mov	word ptr [si+RSTK_POS], ax
	mov	ax, word ptr ds:[ARG_POINTER+2]
	mov	word ptr [si+RSTK_POS_HIGH], ax
@@2:	mov	word ptr ds:[RESPONSE_HANDLE], bx
	mov	word ptr ds:[ARG_POINTER+2], ds
	call	READ_RESPONSE_BLOCK
	xor	al, al
@@3:	ret
@@4:	cmp	byte ptr ds:[READING_CONFIG_FILE], 0
	jne	@@3

; ERROR_RESPONSE_FILE: "Can't find @file" with the file's name, then the exit.
ERROR_RESPONSE_FILE:	push	ds
	pop	es
	mov	dx, offset MSG_CANT_FIND_FILE
	call	PRINT_CS
	mov	dx, SOURCE_FILE_NAME
	call	PRINT
	mov	dx, CRLF_TEXT
	jmp	PRINT_AND_FAIL

; READ_RESPONSE_BLOCK, END_RESPONSE_FILE: the next 200h bytes of the current @file read to
; TOKEN_TABLE (ARG_POINTER set there, RESPONSE_BUFFER_END after them, a zero after a short read; a
; read error is "Can't find @file"). END_RESPONSE_FILE: at an @file's end, the file closed
; (READING_CONFIG_FILE cleared) and the reader it interrupted popped from RESPONSE_STACK_TOP: an
; enclosing @file (seeked back and read again) or the command line (ARG_POINTER). Zero flag set
; when no @file was open (the end of the arguments), clear after going back to the command line;
; after going back to an @file the flags are READ_RESPONSE_BLOCK's: clear after a short read, but
; set after a full 200h-byte read, so NEXT_ARG_CHAR then returns 0 as if the arguments had ended
; (a bug in TASM: when 200h or more bytes of the enclosing @file follow a nested @file, the parser
; stops there if it was between arguments, and the rest of the enclosing file is never read).
READ_RESPONSE_BLOCK:	mov	dx, TOKEN_TABLE
	mov	word ptr ds:[ARG_POINTER], dx
	mov	bx, word ptr ds:[RESPONSE_HANDLE]
	mov	cx, 200h
	mov	ax, ds
	call	far ptr DOS_READ
	jb	@@2
	add	dx, ax
	mov	word ptr ds:[RESPONSE_BUFFER_END], dx
	cmp	ax, cx
	je	@@1
	mov	bx, dx
	mov	byte ptr [bx], 0
@@1:	ret
@@2:	call	far ptr DOS_CLOSE
	jmp	ERROR_RESPONSE_FILE
END_RESPONSE_FILE:	mov	bx, word ptr ds:[RESPONSE_HANDLE]
	and	bx, bx
	je	@@2
	call	far ptr DOS_CLOSE
	mov	byte ptr ds:[READING_CONFIG_FILE], 0
	mov	si, word ptr ds:[RESPONSE_STACK_TOP]
	sub	si, 6
	mov	word ptr ds:[RESPONSE_STACK_TOP], si
	mov	ax, word ptr [si]
	mov	word ptr ds:[RESPONSE_HANDLE], ax
	mov	dx, word ptr [si+RSTK_POS]
	mov	cx, word ptr [si+RSTK_POS_HIGH]
	and	ax, ax
	je	@@1
	mov	bx, ax
	xor	al, al
	call	far ptr DOS_SEEK
	jmp	READ_RESPONSE_BLOCK
@@1:	mov	word ptr ds:[ARG_POINTER], dx
	mov	word ptr ds:[ARG_POINTER+2], cx
	and	cx, cx
@@2:	ret

; RESPONSE_READ_NAME: the name of an @file, the text after the "@" up to an argument separator
; (IS_ARG_SEPARATOR), read straight from the current arguments (ARG_POINTER: the command tail, or
; an @file's buffer, refilled at its end, TOKEN_TABLE+200h) to SOURCE_FILE_NAME and zero-ended;
; ARG_POINTER left at the separator. Called by NEXT_ARG_CHAR on an "@", before OPEN_RESPONSE_FILE.
RESPONSE_READ_NAME:	push	di
	push	es
	push	ds
	pop	es
	mov	di, SOURCE_FILE_NAME
@@1:	push	ds
	lds	si, dword ptr ds:[ARG_POINTER]
@@2:	cmp	si, TOKEN_TABLE+0200h
	je	@@3
	mov	al, byte ptr [si]
	call	IS_ARG_SEPARATOR
	je	@@4
	movsb
	jmp	@@2
@@3:	pop	ds
	call	READ_RESPONSE_BLOCK
	jmp	@@1
@@4:	xor	al, al
	stosb
	pop	ds
	mov	word ptr ds:[ARG_POINTER], si
	pop	es
	pop	di
	ret

; NEXT_ARG_CHAR: the next character of the arguments (the command line, or an @file or the
; configuration file being read).
NEXT_ARG_CHAR:	mov	al, byte ptr ds:[PEEKED_ARG_CHAR]
	and	al, al
	jne	@@2
@@1:	push	ds
	lds	si, dword ptr ds:[ARG_POINTER]
	cmp	si, TOKEN_TABLE+0200h
	je	@@5
	lodsb
	pop	ds
	or	al, al
	je	@@3
	mov	word ptr ds:[ARG_POINTER], si
	cmp	al, '@'
	je	@@4
	ret
@@2:	mov	byte ptr ds:[PEEKED_ARG_CHAR], 0
	ret
@@3:	push	bx
	push	cx
	push	dx
	call	END_RESPONSE_FILE
	pop	dx
	pop	cx
	pop	bx
	jne	NEXT_ARG_CHAR
	xor	al, al
	ret
@@4:	push	bx
	push	cx
	push	dx
	call	RESPONSE_READ_NAME
	call	OPEN_RESPONSE_FILE
	pop	dx
	pop	cx
	pop	bx
	jmp	NEXT_ARG_CHAR
@@5:	pop	ds
	push	bx
	push	cx
	push	dx
	call	READ_RESPONSE_BLOCK
	pop	dx
	pop	cx
	pop	bx
	jmp	@@1

; PEEK_ARG_CHAR: the next character of the arguments, without taking it ([PEEKED_ARG_CHAR] holds
; it).
PEEK_ARG_CHAR:	mov	al, byte ptr ds:[PEEKED_ARG_CHAR]
	and	al, al
	je	@@1
	ret
@@1:	call	NEXT_ARG_CHAR
	mov	byte ptr ds:[PEEKED_ARG_CHAR], al
	ret

; FIND_OPTION: jump to the handler of the option letter AL in the table at CS:SI (OPTIONS):
; the table's first word is the handler of a letter it does not have.
FIND_OPTION:	mov	bx, word ptr cs:[si]
	mov	cl, byte ptr cs:[si+OPTTAB_COUNT]
	xor	ch, ch
@@1:	add	si, 3
	cmp	al, byte ptr cs:[si]
	je	@@2
	loop	@@1
	jmp	bx
@@2:	mov	bx, word ptr cs:[si+OPTENT_HANDLER]
	clc
	jmp	bx
; ARG_ERROR: a command-line error: the message DX (in CS), the text SI (in DGROUP, the switch at
; OPTION_SWITCH_TEXT), a new line; carry set.
ARG_ERROR:	push	si
	call	PRINT_CS
	pop	dx
	call	PRINT
	mov	dx, CRLF_TEXT
	call	PRINT
	stc
	ret

; DO_OPTION: one option after the switch character: its letter, lower case, to FIND_OPTION.
DO_OPTION:	mov	al, byte ptr ds:[SWITCH_CHAR]
	mov	byte ptr ds:[OPTION_SWITCH_TEXT], al
	push	es
	call	NEXT_ARG_CHAR
	call	TO_LOWER
	mov	byte ptr ds:[OPTION_SWITCH_TEXT+1], al
	mov	si, offset OPTIONS
	call	FIND_OPTION
	pop	es
	jb	@@1
	ret
@@1:	mov	byte ptr ds:[EXIT_CODE], 1
	jmp	EXIT_PROGRAM

; OPTIONS: the command-line options: the handler for an unknown one, the count, then each
; option's letter and handler.
OPTIONS	dw	OPT_BAD_SWITCH
	db	24
	db	0
	dw	OPT_NO_LETTER
	db	'a'
	dw	OPT_A
	db	'b'
	dw	OPT_B
	db	'c'
	dw	OPT_C
	db	'd'
	dw	OPT_D
	db	'e'
	dw	OPT_E
	db	'h'
	dw	OPT_HELP
	db	'i'
	dw	OPT_I
	db	'j'
	dw	OPT_J
	db	'k'
	dw	OPT_K
	db	'l'
	dw	OPT_L
	db	'm'
	dw	OPT_M
	db	'n'
	dw	OPT_N
	db	'o'
	dw	OPT_O
	db	'p'
	dw	OPT_P
	db	'q'
	dw	OPT_Q
	db	'r'
	dw	OPT_R
	db	's'
	dw	OPT_S
	db	't'
	dw	OPT_T
	db	'v'
	dw	OPT_V
	db	'w'
	dw	OPT_W
	db	'x'
	dw	OPT_X
	db	'z'
	dw	OPT_Z
	db	'?'
	dw	OPT_HELP

; OPT_BAD_SWITCH: an unknown option letter: "**Fatal** Bad switch: ".
OPT_BAD_SWITCH:	mov	byte ptr ds:[OPTION_SWITCH_TEXT+2], 0
	mov	dx, offset MSG_BAD_SWITCH
	mov	si, OPTION_SWITCH_TEXT
	jmp	ARG_ERROR

; OPT_NO_LETTER: a switch character with nothing after it: "**Fatal** Missing switch character".
OPT_NO_LETTER:	mov	dx, offset MSG_MISSING_SWITCH
	call	PRINT_CS
	stc
	ret

; OPT_A: the option /a: alphabetic segment order.
OPT_A:	mov	ax, OPTF_ALPHABETIC
	jmp	SET_OPTION_FLAGS

; OPT_B: the option /b, not on the help screen: a number must follow (PARSE_ARG_NUMBER, else
; "Invalid number after") and is ignored.
OPT_B:	mov	word ptr ds:[ARG_TEXT_DEST], LIST_FILE_NAME
	call	PARSE_ARG_NUMBER
	jb	@@1
	ret
@@1:	jmp	ERROR_INVALID_NUMBER_ARG

; OPT_C: the option /c: cross-reference in the listing.
OPT_C:	mov	ax, OPTF_CREF_IN_LISTING
	jmp	SET_OPTION_FLAGS

; OPT_D: the option /d: define a symbol.
OPT_D:	mov	al, 1
	jmp	OPT_DJ_TEXT

; OPT_E: the option /e: emulated floating point.
OPT_E:	mov	ax, OPTF_REAL_8087+OPTF_EMULATE_8087
	jmp	SET_OPTION_FLAGS

; OPT_HELP: the option /h, /?: help.
OPT_HELP:	call	PRINT_BANNER
	mov	dx, offset MSG_HELP
	call	PRINT_CS
	stc
	ret

; OPT_I: the option /i: include path.
OPT_I:	jmp	OPT_I_PATH

; OPT_J: the option /j: jam in a directive.
OPT_J:	mov	al, 0
	jmp	OPT_DJ_TEXT

; OPT_K: the option /k: /kh# puts the hash table capacity # in the set's word at +0Ah (default
; 1FFFh; passed in BX to FAR_ASSEMBLE_INIT); /ks# puts # times 40h in the set's word at +8, which
; nothing reads (ASSEMBLE_FILE_SETS calls FAR_HEAP_INIT without it); another letter is "Bad
; switch", a bad number "Invalid number after".
OPT_K:	call	NEXT_ARG_CHAR
	xor	ah, ah
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax
	mov	word ptr ds:[ARG_TEXT_DEST], LIST_FILE_NAME
	mov	bx, ax
	mov	al, byte ptr ds:[OPTION_SWITCH_TEXT+2]
	call	TO_LOWER
	cmp	al, 'h'
	je	@@1
	cmp	al, 's'
	je	@@2
	jmp	ERROR_BAD_SWITCH_ARG
@@1:	call	PARSE_ARG_NUMBER
	jb	@@3
	les	di, dword ptr ds:[CURRENT_OPTION_SET]
	mov	word ptr es:[di+OPTSET_HASH], ax
	clc
	ret
@@2:	call	PARSE_ARG_NUMBER
	jb	@@3
	mov	bx, 40h
	mul	bx
	les	di, dword ptr ds:[CURRENT_OPTION_SET]
	mov	word ptr es:[di+OPTSET_HEAP], ax
	clc
	ret
@@3:	jmp	ERROR_INVALID_NUMBER_ARG

; OPT_L: the option /l: listing (/la expanded).
OPT_L:	call	PEEK_ARG_CHAR
	call	TO_LOWER
	cmp	al, 'a'
	jne	@@1
	call	NEXT_ARG_CHAR
	mov	ax, OPTF_EXPANDED_LISTING
	call	SET_OPTION_FLAGS
	mov	ax, ds
	mov	es, ax
@@1:	mov	si, DEFAULT_LIST_NAME
	mov	di, TEXT_BUFFER
	call	COPY_STRING_KEEP
	clc
	ret

; OPT_M: the option /m: case sensitivity, symbol length and passes (/ml /mx /mu /mv# /m#).
OPT_M:	call	PEEK_ARG_CHAR
	call	TO_LOWER
	cmp	al, 'l'
	je	@@3
	cmp	al, 'u'
	je	@@4
	cmp	al, 'x'
	je	@@5
	cmp	al, 'v'
	je	@@6
	call	PARSE_ARG_NUMBER
	jae	@@1
	mov	ax, 5
@@1:	and	ax, ax
	jne	@@2
	inc	ax
@@2:	les	di, dword ptr ds:[CURRENT_OPTION_SET]
	mov	word ptr es:[di+OPTSET_PASSES], ax
	clc
	ret
@@3:	call	NEXT_ARG_CHAR
	xor	ah, ah
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax
	mov	ax, OPTF_CASE_ALL
	jmp	SET_OPTION_FLAGS
@@4:	call	NEXT_ARG_CHAR
	xor	ah, ah
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax
	mov	bx, not (OPTF_CASE_GLOBALS+OPTF_CASE_ALL)
	xor	ax, ax
	jmp	MERGE_OPTION_FLAGS
@@5:	call	NEXT_ARG_CHAR
	xor	ah, ah
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax
	mov	ax, OPTF_CASE_GLOBALS
	jmp	SET_OPTION_FLAGS
@@6:	call	NEXT_ARG_CHAR
	call	PARSE_ARG_NUMBER
	jae	@@7
	mov	ax, 20h
@@7:	les	di, dword ptr ds:[CURRENT_OPTION_SET]
	mov	word ptr es:[di+OPTSET_SIGLEN], ax
	clc
	ret

; OPT_N: the option /n: no symbol tables in the listing.
OPT_N:	mov	ax, OPTF_NO_SYMBOL_TABLE
	jmp	SET_OPTION_FLAGS

; OPT_O: the option /o: overlay object code (/op Phar Lap fixups).
OPT_O:	call	PEEK_ARG_CHAR
	call	TO_LOWER
	cmp	al, 'p'
	je	@@1
	mov	ax, OPTF_OVERLAY_CODE
	jmp	short SET_OPTION_FLAGS
@@1:	call	NEXT_ARG_CHAR
	mov	ax, OPTF_PHAR_LAP
	jmp	short SET_OPTION_FLAGS

; OPT_P: the option /p: the protected-mode CS override check.
OPT_P:	mov	bx, WARN_TEXT
	mov	si, WARN_CLASS_PRO
	mov	cx, 3
	jmp	OPT_TEXT_COPY

; OPT_Q: the option /q: only the records needed for linking.
OPT_Q:	mov	ax, OPTF_NO_DEBUG_COMENTS
	jmp	short SET_OPTION_FLAGS

; OPT_R: the option /r: real floating point.
OPT_R:	mov	bx, not OPTF_EMULATE_8087
	mov	ax, OPTF_REAL_8087
	jmp	short MERGE_OPTION_FLAGS

; OPT_S: the option /s: source segment order.
OPT_S:	mov	bx, not OPTF_ALPHABETIC
	xor	ax, ax
	jmp	short MERGE_OPTION_FLAGS

; OPT_T: the option /t: terse: no messages on success.
OPT_T:	mov	ax, OPTF_QUIET
	jmp	short SET_OPTION_FLAGS

; OPT_V: the option /v, not on the help screen: accepted and ignored (carry clear).
OPT_V:	clc
	ret

; OPT_W: the option /w: warning level and warnings (/w0 /w1 /w2 /w-xxx /w+xxx).
OPT_W:	jmp	OPT_W_LEVEL

; OPT_X: the option /x: false conditionals in the listing.
OPT_X:	mov	ax, OPTF_LIST_FALSE_CONDS
	jmp	short SET_OPTION_FLAGS

; OPT_Z: the option /z: the source line with error messages.
OPT_Z:	call	PEEK_ARG_CHAR
	call	IS_ARG_SEPARATOR
	jne	OPT_Z_LETTER
	mov	ax, OPTF_SHOW_LINES
	jmp	short SET_OPTION_FLAGS

; OPT_Z_LETTER: the letter after /z (kept at OPTION_SWITCH_TEXT+2 for messages): /zd sets the
; flags 8 (line numbers), /zi 4008h (full debug information), /zz 4000h (not on the help screen);
; any other letter is "Bad switch" (ERROR_BAD_SWITCH_ARG). Reached only from OPT_Z.
OPT_Z_LETTER:	call	NEXT_ARG_CHAR
	xor	ah, ah
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax
	call	TO_LOWER
	cmp	al, 'd'
	je	@@1
	cmp	al, 'i'
	je	@@2
	cmp	al, 'z'
	je	@@3
	jmp	short ERROR_BAD_SWITCH_ARG
@@1:	mov	ax, OPTF_LINE_NUMBERS
	jmp	short SET_OPTION_FLAGS
@@2:	mov	ax, OPTF_LINE_NUMBERS+OPTF_SYMBOLS
	jmp	short SET_OPTION_FLAGS
@@3:	mov	ax, OPTF_SYMBOLS
	jmp	short SET_OPTION_FLAGS
; ERROR_INVALID_NUMBER_ARG: "**Fatal** Invalid number after " the option (/b, /kh, /ks), through
; ARG_ERROR.
ERROR_INVALID_NUMBER_ARG:	mov	dx, offset MSG_INVALID_NUMBER
	mov	si, OPTION_SWITCH_TEXT
	jmp	ARG_ERROR
; ERROR_BAD_SWITCH_ARG: "**Fatal** Bad switch: " the option with its second letter (/k, /z), through
; ARG_ERROR.
ERROR_BAD_SWITCH_ARG:	mov	dx, offset MSG_BAD_SWITCH
	mov	si, OPTION_SWITCH_TEXT
	jmp	ARG_ERROR

; SET_OPTION_FLAGS, MERGE_OPTION_FLAGS: the current option set's flags ([CURRENT_OPTION_SET]+2)
; given the bits AX (or kept under the mask BX, then given AX).
SET_OPTION_FLAGS:	mov	bx, 0FFFFh
MERGE_OPTION_FLAGS:	les	di, dword ptr ds:[CURRENT_OPTION_SET]
	and	word ptr es:[di+OPTSET_FLAGS], bx
	or	word ptr es:[di+OPTSET_FLAGS], ax
	clc
	ret

; OPT_I_PATH, OPT_DJ_TEXT: /i's path, and /d's or /j's text, added as option text.
OPT_I_PATH:	mov	word ptr ds:[ARG_TEXT_DEST], LIST_FILE_NAME
	push	word ptr ds:[READING_CONFIG_FILE]
	call	COPY_ARG_TEXT
	xor	al, al
	mov	si, LIST_FILE_NAME
	call	FIND_CHAR
	cmp	si, LIST_FILE_NAME
	je	@@1
	mov	al, byte ptr [si-1]
	call	IS_PATH_SEPARATOR
	je	@@2
@@1:	mov	word ptr [si], '\'
@@2:	mov	si, LIST_FILE_NAME
	pop	ax
	cmp	al, 0
	jne	@@3
	xor	al, al
	jmp	ADD_OPTION_TEXT
@@3:	xor	al, al
	jmp	ADD_OPTION_STRING
OPT_DJ_TEXT:	push	ax
	mov	byte ptr ds:[LIST_FILE_NAME], 0
	mov	word ptr ds:[ARG_TEXT_DEST], LIST_FILE_NAME
	call	COPY_ARG_TEXT
	pop	ax
	or	al, al
	je	@@2
	cmp	byte ptr ds:[LIST_FILE_NAME], 0
	je	OPT_D_EMPTY_RET
	call	PEEK_ARG_CHAR
	cmp	al, '='
	jne	@@1
	call	NEXT_ARG_CHAR
	mov	si, EQU_OPEN_TEXT
	mov	di, LIST_FILE_NAME
	call	APPEND_OPTION_TEXT
	xor	al, al
	mov	si, di
	call	FIND_CHAR
	mov	word ptr ds:[ARG_TEXT_DEST], si
	call	READ_ARG_TEXT
	mov	si, EQU_CLOSE_TEXT
	mov	di, LIST_FILE_NAME
	call	APPEND_OPTION_TEXT
	jmp	short @@2
@@1:	mov	si, EQU_EMPTY_TEXT
	mov	di, LIST_FILE_NAME
	call	APPEND_OPTION_TEXT
@@2:	mov	si, LIST_FILE_NAME
	xor	al, al
	call	FIND_CHAR
	mov	word ptr [si], CR
	mov	si, LIST_FILE_NAME
	mov	al, 1
	jmp	ADD_OPTION_TEXT
; OPT_D_EMPTY_RET: return: where OPT_DJ_TEXT ends when /d has no symbol name, adding
; nothing; it follows OPT_DJ_TEXT.
OPT_D_EMPTY_RET	label	near
@@3:	ret

; OPT_W_LEVEL: /w's level or /w-xxx, /w+xxx warning name.
OPT_W_LEVEL:	call	PEEK_ARG_CHAR
	mov	si, NOWARN_TEXT
	cmp	al, '-'
	je	@@3
	cmp	al, '+'
	je	@@2
	call	IS_ARG_SEPARATOR
	je	@@1
	call	PARSE_ARG_NUMBER
	jb	@@7
	and	ax, ax
	je	@@4
@@1:	add	si, 2
	mov	bx, si
	mov	si, WARN_CLASS_ICG
	mov	cx, 3
	jmp	short OPT_TEXT_COPY
@@2:	add	si, 2
@@3:	push	si
	call	NEXT_ARG_CHAR
	pop	si
@@4:	mov	di, WARN_CLASS_TEXT
@@5:	push	si
	call	PEEK_ARG_CHAR
	call	IS_ARG_SEPARATOR
	je	@@6
	call	NEXT_ARG_CHAR
	pop	si
	cmp	di, WARN_CLASS_END	; a relocatable immediate keeps the word form (WARN_CLASS_END: the end of the /w text area)
	je	@@7
	stosb
	jmp	@@5
@@6:	pop	si
	jmp	short OPT_TEXT_END
@@7:	mov	dx, offset MSG_INVALID_ARGUMENT
	mov	si, OPTION_SWITCH_TEXT
	jmp	ARG_ERROR

; OPT_TEXT_COPY, OPT_TEXT_END: an option's text copied after its prefix, and ended (CR) as option
; text.
OPT_TEXT_COPY:	mov	di, WARN_CLASS_TEXT
	rep movsb
	mov	si, bx
; OPT_TEXT_END: the option text at SI ended at DI (CR and a zero) and added as option text of
; kind 1 (ADD_OPTION_TEXT); carry clear.
OPT_TEXT_END:	mov	ax, CR
	stosw
	mov	al, 1
	call	ADD_OPTION_TEXT
	clc
	ret
SEG4	ends

SEG5	segment para public 'DATA'	; the data segment: TASMX3.ASM
SEG5	ends
	end	start
