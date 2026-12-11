; TASMX2B.ASM: SEG2, SEG3 and SEG4 (with SEG4's messages, help screen and option table) and the
; entry point. Cut from TASMX2.ASM at SEG2 for DOS TASM's memory.
	.286p
	locals
	include	DGROUP.INC
; DGROUP: the variables and tables of TASMX3.ASM this module uses (offsets fixed at link time)
	extrn	ARG_DEFAULT_NAME:abs, ARG_DELIMITER:abs, ARG_POINTER:abs, ARG_SEPARATORS:abs
	extrn	ARG_TEXT_DEST:abs, ASSEMBLING_FILE_TEXT:abs, ASSEMBLY_ACTIVE:abs, ASSEMBLY_FAILED:abs
	extrn	ASSEMBLY_FATAL:abs, BANNER_FIELD:abs, BANNER_FIELD_BUFFER:abs, BANNER_FIELD_WIDTH:abs
	extrn	BANNER_TEXT:abs, BUFFERED_SOURCE_HEAD:abs, BUFFERED_SOURCE_TAIL:abs, BYTES_TEXT:abs
	extrn	BY_TEXT:abs, COLON_SPACE_TEXT:abs, COLON_TEXT:abs, COMDEF_DATA_TYPE:abs, COMDEF_LENGTH:abs
	extrn	COMMAND_LINE_TEXT:abs, COMMAND_TAIL_PTR:abs, COMPILE_PARAM_TEXTS:abs, COND_DEPTH:abs
	extrn	COND_TRUE_LEVEL:abs, CONSOLE_FLAGS:abs, COPYRIGHT_TEXT:abs, COUNTRY_INFO:abs, CRLF_TEXT:abs
	extrn	CURRENT_OPTION_SET:abs, DATA_OFFSET:abs, DATA_RECORD_SEGMENT:abs, DATA_RECORD_START:abs
	extrn	DATA_RUN_END:abs, DATA_RUN_START:abs, DATA_SEGMENT_INDEX:abs, DEBUG_STREAM_BLOCK:abs
	extrn	DEBUG_STREAM_DATA:abs, DEBUG_STREAM_HANDLERS:abs, DEFAULT_LIST_NAME:abs
	extrn	DELETE_OBJECT_FILE:abs, DEPTH_FIELD:abs, DEPTH_FIELD_GAP:abs, DEPTH_FIELD_WIDTH:abs
	extrn	EMPTY_TEXT:abs, ENVIRONMENT_SEGMENT:abs, EQU_CLOSE_TEXT:abs, EQU_EMPTY_TEXT:abs
	extrn	EQU_OPEN_TEXT:abs, ERRORS_TEXT:abs, ERRORS_TO_REPORT:abs, ERROR_LIST_HEAD:abs
	extrn	ERROR_LIST_TAIL:abs, ERROR_MERGE_POS:abs, ERROR_MESSAGES:abs, ERROR_MESSAGES_TEXT:abs
	extrn	ERROR_PREFIX:abs, ERROR_PRINT_ROUTINE:abs, ERROR_SUMMARY_WIDTH:abs, EXIT_CODE:abs
	extrn	EXPR_STACK_LIMIT:abs, EXTERNAL_INDEX_COUNT:abs, EXT_ASM:abs, EXT_LST:abs, EXT_OBJ:abs
	extrn	EXT_XRF:abs, FAR32_PTR_TYPE_CACHE:abs, FAR_PTR_TYPE_CACHE:abs, FATAL_ERRORS_TEXT:abs
	extrn	FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs, FATAL_MESSAGE_TABLE:abs, FATAL_PREFIX:abs
	extrn	FILES_ASSEMBLED:abs, FILES_ASSEMBLED_TEXT:abs, FILE_ERROR_COUNT:abs, FILE_WARNING_COUNT:abs
	extrn	FIRST_OPTION_SET:abs, FIXUP_MARK_SUFFIXES:abs, GROUP_INDEX_COUNT:abs, HASH_SLOTS_LEFT:abs
	extrn	HASH_SLOT_MASK:abs, HASH_TABLE_PARAS:abs, HASH_TABLE_SEG:abs, HASH_TABLE_SLOTS:abs
	extrn	HEAP_FREE_CHAIN:abs, HEAP_SEGMENTS:abs, HEAP_SEGMENT_COUNT:abs, H_BYTES_TEXT:abs
	extrn	INCLUDE_PATH_HEAD:abs, INCLUDE_PATH_TAIL:abs, KB_TEXT:abs, KIND_ITEM_WRITTEN:abs
	extrn	KW_DOT_TYPE:abs, LAYOUT_ERROR_SUMMARY:abs, LAYOUT_PAGE_HEADINGS:abs, LAYOUT_SOURCE_LINE:abs
	extrn	LAYOUT_SYMBOL_TABLE:abs, LAYOUT_SYMTAB_PLAIN:abs, LAYOUT_SYMTAB_XREF:abs, LEXER_FLAGS:abs
	extrn	LIDATA_BLOCK_HEADER:abs, LIDATA_LEAF_HEADER:abs, LIDATA_RECORD_OPEN:abs
	extrn	LINES_RECORD_OPEN:abs, LINE_BUFFER:abs, LINE_GROUP:abs, LINE_NUMBER:abs, LINE_OFFSET:abs
	extrn	LINE_SEGMENT:abs, LINE_SOURCE:abs, LINE_SOURCE_FILE:abs, LINE_STATUS_FLAGS:abs
	extrn	LINNUM_GROUP_INDEX:abs, LINUM_FIELD:abs, LISTING_FILE_COUNT:abs, LISTING_FLAGS:abs
	extrn	LIST_AT_PAGE_TOP:abs, LIST_BANNER_PTR:abs, LIST_BUFFER_BYTES:abs, LIST_BUFFER_PARAS:abs
	extrn	LIST_CODE_FIELD:abs, LIST_ERROR_FIELD:abs, LIST_FILE_HANDLE:abs, LIST_FILE_NAME:abs
	extrn	LIST_LINE_CONTINUES:abs, LIST_LINE_NUMBER:abs, LIST_LINE_START:abs, LIST_LINE_UNLISTED:abs
	extrn	LIST_OFFSET_FIELD_WIDTH:abs, LIST_OUT_POS:abs, LIST_PAGE_LENGTH:abs, LIST_PAGE_LINES:abs
	extrn	LIST_PAGE_NUMBER:abs, LIST_PAGE_WIDTH:abs, LIST_SECTION_NUMBER:abs
	extrn	LIST_SOURCE_FIELD_WIDTH:abs, LIST_SOURCE_NAME_PTR:abs, LIST_TAB_SIZE:abs
	extrn	LIST_TEXT_FIELD:abs, LIST_VALUE:abs, LNAMES_INDEX_COUNT:abs, MAX_PASSES:abs
	extrn	MAX_RECORDED_ERRORS:abs, MAX_RECORDED_MESSAGES:abs, MESSAGES_TO_REPORT:abs
	extrn	MESSAGE_FRAGMENTS:abs, MODE_FLAGS:abs, MSG_ERROR_OCCURRED:abs, MSG_FATAL_OUT_OF_MEMORY:abs
	extrn	NAME_BUFFER:abs, NAME_END_CHARS:abs, NEAR32_PTR_TYPE_CACHE:abs, NEAR_PTR_TYPE_CACHE:abs
	extrn	NEXT_LISTED_ERROR:abs, NEXT_SOURCE:abs, NEXT_TYPE_INDEX:abs, NONE_TEXT:abs, NOWARN_TEXT:abs
	extrn	NUL_NAME:abs, NUL_TEXT:abs, NUMBER_BUFFER:abs, OBJECT_FILE_NAME:abs, OBJ_BUFFER_SIZE:abs
	extrn	OBJ_BUFFER_USED:abs, OBJ_DATA_BLOCK:abs, OBJ_FILE_HANDLE:abs, OBJ_ITEM_HEAD:abs
	extrn	OBJ_ITEM_TAIL:abs, OBJ_POOL_LEFT:abs, OBJ_POOL_SEG:abs, OMF_RECORD_32BIT:abs
	extrn	OPEN_FILES_LEFT:abs, OPEN_FILE_HEAD:abs, OPEN_FILE_TAIL:abs, OPTION_BLOCK_END:abs
	extrn	OPTION_BLOCK_LIMIT:abs, OPTION_FLAGS:abs, OPTION_SWITCH_TEXT:abs, PAGE_TEXT:abs
	extrn	PASSES_LEFT:abs, PASSES_TEXT:abs, PASS_FLAGS:abs, PCNT_FIELD:abs, PCNT_FIELD_GAP:abs
	extrn	PCNT_FIELD_WIDTH:abs, PEEKED_ARG_CHAR:abs, PENDING_RECORD_END:abs, PENDING_RECORD_KEY:abs
	extrn	PENDING_RECORD_TYPE:abs, PROGRAM_PATH_OFFSET:abs, PSP_SEGMENT:abs, QDEBUG_MODULE_SET:abs
	extrn	READING_CONFIG_FILE:abs, READ_SOURCE_SEGMENT:abs, RECORDED_ERROR_COUNT:abs
	extrn	RECORDED_MESSAGE_COUNT:abs, REMAINING_MEMORY_TEXT:abs, RESPONSE_BUFFER_END:abs
	extrn	RESPONSE_HANDLE:abs, RESPONSE_STACK_TOP:abs, SEGDEF_CLASS_INDEX:abs, SEGDEF_NAME_INDEX:abs
	extrn	SEGDEF_SIZE_LOW:abs, SEGMENT_ALIGN_NAMES:abs, SEGMENT_COMBINE_TEXTS:abs
	extrn	SEGMENT_INDEX_COUNT:abs, SIGNIFICANT_LENGTH:abs, SIGNIFICANT_NAME_END:abs
	extrn	SIMPLIFIED_SEG_DEPTH:abs, SMALL_HEAP_FREE_CHAIN:abs, SMALL_HEAP_SEGMENTS:abs
	extrn	SMALL_HEAP_SEGMENT_COUNT:abs, SORTED_SEGMENT_HEAD:abs, SORTED_SEGMENT_TAIL:abs
	extrn	SORTED_SYMBOLS:abs, SORTED_SYMBOLS_TAIL:abs, SOURCE_FIELD:abs, SOURCE_FIELD_BUFFER:abs
	extrn	SOURCE_FIELD_WIDTH:abs, SOURCE_FILE_CALLBACK:abs, SOURCE_FILE_COUNT:abs
	extrn	SOURCE_FILE_INDEX_COUNT:abs, SOURCE_FILE_NAME:abs, SOURCE_LINE_NUMBER:abs
	extrn	SOURCE_LIST_HEAD:abs, SOURCE_LIST_TAIL:abs, SOURCE_NAME_PTR:abs, SOURCE_PARAS_LEFT:abs
	extrn	SOURCE_POOL_LEFT:abs, SOURCE_POOL_SEG:abs, SOURCE_READ_SIZE:abs, SOURCE_STATE:abs
	extrn	SPARE_FILE_HANDLES:abs, STACK_TOP:abs, STAR_NAME:abs, SUBTITLE_FIELD:abs
	extrn	SUBTITLE_FIELD_WIDTH:abs, SWITCH_CHAR:abs, SYMBOL_DATA_POOL_LEFT:abs
	extrn	SYMBOL_DATA_POOL_NEXT:abs, SYMBOL_POOL_LEFT:abs, SYMBOL_POOL_NEXT:abs, SYMTAB_ENTRY:abs
	extrn	SYMTAB_GROUP:abs, SYMTAB_SECTIONS:abs, SYMTAB_SECTION_PTR:abs, SYMTAB_SEGMENT_ATTRS:abs
	extrn	SYMTAB_SYMBOL:abs, SYMTAB_SYMBOL_INFO:abs, SYMTAB_SYMBOL_KIND:abs, SYMTAB_SYMBOL_SEGMENT:abs
	extrn	SYMTAB_TYPE_NAMES:abs, SYMTAB_VALUE_WRITERS:abs, TABLE_HEADING_PENDING:abs
	extrn	TEXT_QUEUE_PTR:abs, TEXT_QUEUE_SEG:abs, THEADR_TEXT_PTR:abs, TITLE_FIELD:abs
	extrn	TITLE_FIELD_WIDTH:abs, TITLE_LENGTH:abs, TOKEN_TABLE:abs, TOTAL_ERRORS:abs
	extrn	TOTAL_FATAL_ERRORS:abs, TOTAL_WARNINGS:abs, TO_TEXT:abs, TRANSLATOR_TEXT:abs, TXT_16:abs
	extrn	TXT_32:abs, TXT_ABS:abs, TXT_ALIAS:abs, TXT_BIT_SIZE_ALIGN_COMBINE:abs, TXT_BLANK:abs
	extrn	TXT_CREF_DEFINED_AT:abs, TXT_DASHES:abs, TXT_ERROR_SUMMARY:abs, TXT_EXTERN:abs
	extrn	TXT_GROUP:abs, TXT_GROUPS_SEGMENTS:abs, TXT_MACRO_NAME:abs, TXT_NEAR:abs, TXT_NUMBER:abs
	extrn	TXT_RECORD_NAME:abs, TXT_STRUCTURE_NAME:abs, TXT_SYMBOL_NAME:abs, TXT_SYMBOL_TABLE:abs
	extrn	TXT_TEXT:abs, TXT_TYPE_OFFSET:abs, TXT_TYPE_VALUE:abs, TXT_VIRT:abs, TXT_WIDTH_SHIFT:abs
	extrn	USED_386:abs, WARNINGS_TEXT:abs, WARNING_MESSAGES_TEXT:abs, WARNING_PREFIX:abs
	extrn	WARN_CLASS_ICG:abs, WARN_CLASS_PRO:abs, XREF_FIELD:abs, XREF_FIELD_WIDTH:abs
	extrn	XREF_FILE_NAME:abs, XREF_POOL_LEFT:abs, XREF_POOL_NEXT:abs, XREF_RECORD_START:abs
	extrn	XREF_SOURCE_NUMBER:abs, XREF_TREE_PARENT:abs, XREF_TREE_ROOT:abs

	public	HEAP_INIT
	public	ALLOC_BLOCK
	public	FREE_BLOCK
	public	HANDLE_ADDRESS
	public	ADDRESS_HANDLE
	public	ALLOC_HANDLE
	public	FREE_HANDLE
	public	SMALL_HANDLE_ADDRESS
	public	SMALL_ADDRESS_HANDLE
	public	LIST_TEXT
	public	LIST_LOCATION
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
	public	FAR_XREF_NOTE_DEF
	public	FAR_XREF_NOTE_USE
	public	XREF_NOTE_NAME
	public	SYMTAB_VALUE_LINE
	public	SYMTAB_FIELD_LINE
	public	PUSH_SOURCE
	public	QUEUE_TEXT_LINE
	public	START_QUEUED_TEXT
	public	FAR_READ_CURRENT_LINE
	public	FAR_READ_SOURCE_LINE
	public	SOURCE_FILE_LINE
	public	FAR_SET_SOURCE
	public	COMPARE_SOURCE_POSITIONS
	public	ERROR_REPORT_FAR
	public	NEW_OBJ_RECORD_FIELD
	public	NEW_OBJ_STRUC_MEMBER
	public	NEW_OBJ_STRUC_TYPE
	public	NEW_OBJ_UNION_TYPE
	public	STREAM_NOTE_LINE
	public	DEBUG_ENTRY_COMMENT
	public	DEBUG_ENTRY_LOCALS
	public	DEBUG_ENTRY_LOCALS_2
	public	DEBUG_ENTRY_LOCALS_3
	public	DEBUG_ENTRY_BEGIN_SCOPE
	public	DEBUG_ENTRY_END_SCOPE
	public	DEBUG_ENTRY_COMMENT_END
	public	STREAM_NOTE_QDEBUG_LINE
	public	NEW_OBJ_DOSSEG
	public	NEW_OBJ_INCLUDELIB
	public	NEW_OBJ_DEPENDENCY
	public	NEW_OBJ_MODULE
	public	NEW_OBJ_GROUP
	public	NEW_OBJ_SEGMENT
	public	NEW_OBJ_EXTERN
	public	NEW_OBJ_COMM
	public	NEW_OBJ_PUBLIC
	public	NEW_OBJ_PUBLIC_REF
	public	NEW_OBJ_PUBLICDLL
	public	NEW_OBJ_LOCALS
	public	NEW_OBJ_LOCALS_2
	public	NEW_OBJ_LOCALS_3
	public	NEW_OBJ_MODEND
	public	SEGMENT_MOVE_TO
	public	SEGMENT_ORG_ENTRY
	public	NEW_DUP_ENTRY
	public	NEW_DATA_ENTRY
	public	NEW_OBJ_ARRAY_TYPE
	public	NEW_OBJ_NEAR_PTR_TYPE
	public	NEW_OBJ_FAR_PTR_TYPE
	public	NEW_OBJ_NEAR32_PTR_TYPE
	public	NEW_OBJ_FAR32_PTR_TYPE
	public	NEW_TYPE_INDEXES
	public	RESERVE_ENTRY
	public	STORE_DATA_BYTES
	public	TRIM_PENDING_DATA
	public	NOTE_DATA_FIXUP
	public	GROUP_ADD_SEGMENT
	public	FAR_FREE_OBJ_CHILDREN
	public	WRITE_OUT_LINE
	public	HEADING_MACROS
	public	HEADING_RECORDS
	public	HEADING_SEGMENTS
	public	HEADING_STRUCTURES
	public	LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE
	public	STREAM_BEGIN_SCOPE
	public	STREAM_COMMENT
	public	STREAM_COMMENT_END
	public	STREAM_END_SCOPE
	public	STREAM_LINE
	public	STREAM_LINE_STEP
	public	STREAM_LOCALS
	public	STREAM_LOCALS_2
	public	STREAM_LOCALS_3
	public	SYMTAB_ALIAS
	public	SYMTAB_EXTERN
	public	SYMTAB_NEAR
	public	SYMTAB_NUMBER
	public	SYMTAB_NUMBER_2
	public	SYMTAB_RECORD_LINE
	public	SYMTAB_SEGMENT_LINE
	public	SYMTAB_STRUCTURE_LINE
	public	SYMTAB_TEXT
	public	ADD_INCLUDE_PATH
	public	ALLOC_HASH_TABLE
	public	BEGIN_SOURCE_FILE
	public	CLOSE_ALL_SOURCES
	public	DOS_DELETE
	public	DROP_PASS_ERRORS
	public	END_MACRO_SOURCE
	public	ERRORS_INIT
	public	ERRORS_REWIND
	public	FAR_LIST_SOURCE_LINE
	public	FAR_OBJ_FILE_DONE
	public	FAR_SOURCE_DEPTH
	public	FAR_XREF_NOTE_KIND_2
	public	FIND_INCLUDE
	public	FLUSH_ALL_SEGMENTS
	public	FLUSH_ALL_SEGMENTS_2
	public	FREE_HASH_TABLE
	public	GET_DATE
	public	GET_TIME
	public	HEAP_FREE_SPACE
	public	INCLUDE_PATHS_INIT
	public	LIST_CLOSE
	public	LIST_DEPTH
	public	LIST_INIT
	public	LIST_LOCATION_RETF
	public	LIST_NEXT_SECTION
	public	LIST_PAGE_BREAK
	public	LIST_TABLES
	public	OBJ_FREE_ALL
	public	OBJ_FREE_POOL
	public	OBJ_INIT
	public	OBJ_NEXT_PASS
	public	RECLAIM_SOURCE_BLOCK
	public	RECLAIM_SOURCE_POOL
	public	RECLAIM_SYMBOL_POOLS
	public	REPORT_ERRORS_HERE
	public	SET_BIN_WIDTH
	public	SET_DEPTH_WIDTH
	public	SET_LINUM_WIDTH
	public	SET_PAGE_LENGTH
	public	SET_PAGE_WIDTH
	public	SET_PCNT_WIDTH
	public	SET_SUBTITLE
	public	SET_TAB_SIZE
	public	SET_TEXT_WIDTH
	public	SOURCE_CONTEXT_NAME
	public	SOURCE_INIT
	public	SYMBOLS_INIT
	public	UNLIST_LINE
	public	WRITE_OBJECT_MODULE
	public	WRITE_XREF_FILE
	public	XREF_POOL_FORGET
	public	XREF_POOL_FREE
	extrn	FAR_HEAP_INIT:far
	extrn	FAR_ASSEMBLE_INIT:far
	extrn	FAR_ASSEMBLE:far
	extrn	FAR_ADD_INCLUDE_PATH:far
	extrn	FAR_ASSEMBLE_LINE:far
	extrn	FAR_ASSEMBLE_DONE:far
	extrn	FAR_FREE_ALL_POOLS:far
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
	extrn	FAR_CHECK_OPEN_BLOCKS:far
	extrn	FAR_NOTE_DEPENDENCY:far
	extrn	FAR_SYMBOL_NAME_2:far
	extrn	FAR_MUL_32_RESULT:far
	extrn	FAR_MUL_32_RESULT_2:far
	extrn	SYMTAB_VALUE_LINE_NEAR:near
	extrn	SYMTAB_FIELD_LINE_NEAR:near
	extrn	XREF_NOTE_NAME_NEAR:near
	extrn	RECLAIM_MEMORY:near
	extrn	RETURN_CARRY_FAR:near
SEG2	segment para public 'CODE'
	assume	cs:SEG2

; FAR_REPORT_ERRORS: a far entry reporting the recorded errors (to the screen).
FAR_REPORT_ERRORS:	mov	si, offset PRINT_MESSAGE_LINE_NEAR	;@0FF80
	mov	word ptr ds:[FATAL_EXIT_SP], sp	;@0FF83
	push	cs	;@0FF87
	call	REPORT_ERRORS	;@0FF88
	clc	;@0FF8B
	retf	;@0FF8C
PRINT_MESSAGE_LINE_NEAR	label	near	; a near stub calling PRINT_MESSAGE_LINE (FAR_REPORT_ERRORS's routine SI)
	call	far ptr PRINT_MESSAGE_LINE	;@0FF8D
	ret	;@0FF92
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)	;@0FF93
; HEAP_INIT: the heap started: HEAP_SEGMENTS and SMALL_HEAP_SEGMENTS cleared; a 0FFFh-paragraph
; block as HEAP_SEGMENTS entry 1 (one free block, handle 1000h) and a 64K block as small entry 0
; (one free block at offset 4, small handle 1).
HEAP_INIT:	push	ds	;@0FF94
	pop	es	;@0FF95
	xor	ax, ax	;@0FF96
	mov	di, HEAP_SEGMENTS	;@0FF98
	mov	cx, 10h	;@0FF9B
	rep stosw	;@0FF9E
	mov	di, SMALL_HEAP_SEGMENTS	;@0FFA0
	mov	cx, 4	;@0FFA3
	rep stosw	;@0FFA6
	mov	ax, 0FFFh	;@0FFA8
	push	cs	;@0FFAB
	call	DOS_ALLOC_SEGMENT	;@0FFAC
	mov	word ptr ds:[HEAP_SEGMENTS], 0	;@0FFAF
	mov	word ptr ds:[HEAP_SEGMENTS+2], ax	;@0FFB5
	mov	word ptr ds:[HEAP_SEGMENT_COUNT], 2	;@0FFB8
	mov	word ptr ds:[HEAP_FREE_CHAIN], 1000h	;@0FFBE
	mov	es, ax	;@0FFC4
	mov	word ptr es:[0], 0	;@0FFC6
	mov	word ptr es:[2], 0FFFh	;@0FFCD
	mov	ax, 1000h	;@0FFD4
	push	cs	;@0FFD7
	call	DOS_ALLOC_SEGMENT	;@0FFD8
	mov	word ptr ds:[SMALL_HEAP_SEGMENTS], ax	;@0FFDB
	mov	es, ax	;@0FFDE
	mov	ax, 1	;@0FFE0
	mov	word ptr ds:[SMALL_HEAP_SEGMENT_COUNT], ax	;@0FFE3
	mov	word ptr ds:[SMALL_HEAP_FREE_CHAIN], ax	;@0FFE6
	mov	word ptr es:[4], 0	;@0FFE9
	mov	word ptr es:[6], 3FFFh	;@0FFF0
	retf	;@0FFF7
; FREE_HEAP_SEGMENTS: give back the heap's blocks (HEAP_SEGMENTS 1 up) and the small block heap's,
; each through DOS_FREE_SEGMENT.
FREE_HEAP_SEGMENTS:	mov	si, HEAP_SEGMENTS+2	;@0FFF8
	mov	cx, word ptr ds:[HEAP_SEGMENT_COUNT]	;@0FFFB
	dec	cx	;@0FFFF
	call	@@1	;@10000
	mov	si, SMALL_HEAP_SEGMENTS	;@10003
	mov	cx, word ptr ds:[SMALL_HEAP_SEGMENT_COUNT]	;@10006
	call	@@1	;@1000A
; FAR_NULL_RETF: FREE_HEAP_SEGMENTS's far return. Nothing refers to the name here: TASM's main calls
; a lone RETF of this name where TASMX's calls FREE_HEAP_SEGMENTS (formerly
; FAR_RESET_OPERANDS_RETF).
FAR_NULL_RETF	label	near
	retf	;@1000D
@@1:	lodsw	;@1000E
	push	cs	;@1000F
	call	DOS_FREE_SEGMENT	;@10010
	cld	;@10013
	loop	@@1	;@10014
	ret	;@10016
; HEAP_FREE_SPACE: AX = the heap's free paragraphs: 1000h for each HEAP_SEGMENTS entry not yet
; allocated, plus the sizes of the free blocks on [HEAP_FREE_CHAIN].
HEAP_FREE_SPACE:	mov	cx, 10h	;@10017
	sub	cx, word ptr ds:[HEAP_SEGMENT_COUNT]	;@1001A
	shl	cx, 0Ch	;@1001E
	mov	ax, word ptr ds:[HEAP_FREE_CHAIN]	;@10021
@@1:	and	ax, ax	;@10024
	je	@@2	;@10026
	push	cs	;@10028
	call	HANDLE_ADDRESS	;@10029
	add	cx, word ptr es:[bp+2]	;@1002C
	mov	ax, word ptr es:[bp]	;@10030
	jmp	@@1	;@10034
@@2:	mov	ax, cx	;@10036
	retf	;@10038
; DOS_ALLOC_SEGMENT: AX = a selector to AX paragraphs of new memory (INT 21h function 48h); when
; there is none, the fatal error 1 ("Out of memory") back at [FATAL_EXIT_SP].
DOS_ALLOC_SEGMENT:	push	bx	;@10039
@@1:	push	ax	;@1003A
	mov	bx, ax	;@1003B
	mov	ax, 4800h	;@1003D
	int	21h	;@10040
	cld	;@10042
	jb	@@2	;@10043
	pop	bx	;@10045
	pop	bx	;@10046
	retf	;@10047
@@2:	push	cx	;@10048
	push	dx	;@10049
	push	es	;@1004A
	push	si	;@1004B
	push	di	;@1004C
	call	far ptr RETURN_CARRY_FAR	;@1004D
	pop	di	;@10052
	pop	si	;@10053
	pop	es	;@10054
	pop	dx	;@10055
	pop	cx	;@10056
	pop	ax	;@10057
	jae	@@1	;@10058
	mov	byte ptr ds:[FATAL_ERROR_CODE], 1	;@1005A
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@1005F
	retf	;@10063
; DOS_FREE_SEGMENT: give back the memory at the selector AX (INT 21h function 49h); ES = AX.
DOS_FREE_SEGMENT:	mov	es, ax	;@10064
	mov	ax, 4900h	;@10066
	int	21h	;@10069
	retf	;@1006B
; DOS_RESIZE_SEGMENT: the memory at the selector AX resized to CX paragraphs (INT 21h function 4Ah);
; ES = AX, carry when it fails.
DOS_RESIZE_SEGMENT:	push	bx	;@1006C
	push	ax	;@1006D
	mov	es, ax	;@1006E
	mov	bx, cx	;@10070
	mov	ah, 4Ah	;@10072
	int	21h	;@10074
	pop	ax	;@10076
	pop	bx	;@10077
	retf	;@10078
; DOS_LARGEST_BLOCK: AX = the largest memory DOS can allocate, in paragraphs (INT 21h function 48h
; for 0FFFFh paragraphs).
DOS_LARGEST_BLOCK:	mov	ax, 4800h	;@10079
	mov	bx, 0FFFFh	;@1007C
	int	21h	;@1007F
	cld	;@10081
	mov	ax, bx	;@10082
	retf	;@10084
; LARGEST_FREE_BLOCK: AX = the largest heap block ALLOC_BLOCK can give, in paragraphs: 1000h while a
; HEAP_SEGMENTS entry is unused, else the largest free block's size.
LARGEST_FREE_BLOCK:	cmp	word ptr ds:[HEAP_SEGMENT_COUNT], 10h	;@10085
	jne	@@4	;@1008A
	xor	cx, cx	;@1008C
	mov	ax, word ptr ds:[HEAP_FREE_CHAIN]	;@1008E
@@1:	and	ax, ax	;@10091
	je	@@3	;@10093
	push	cs	;@10095
	call	HANDLE_ADDRESS	;@10096
	mov	ax, word ptr es:[bp+2]	;@10099
	cmp	cx, ax	;@1009D
	jae	@@2	;@1009F
	mov	cx, ax	;@100A1
@@2:	mov	ax, word ptr es:[bp+FBLK_NEXT]	;@100A3
	jmp	@@1	;@100A7
@@3:	mov	ax, cx	;@100A9
	retf	;@100AB
@@4:	mov	ax, 1000h	;@100AC
	retf	;@100AF
; ALLOC_BLOCK: a heap block, first fit on AX paragraphs (the least wanted): from the first block on
; [HEAP_FREE_CHAIN] of at least AX paragraphs it takes CX paragraphs (the size wanted) from its top,
; or only AX when that block is smaller than CX (the whole block when it is exactly AX or CX). It
; returns AX = the block's handle and CX = the paragraphs given. When none fits, a new
; 0FFFh-paragraph block is added (HEAP_SEGMENTS entries 1 to 15: 15 at most, HEAP_INIT's included)
; and the search repeated, then RECLAIM_MEMORY, then fatal error 1 (out of memory) back at
; [FATAL_EXIT_SP].
ALLOC_BLOCK:	push	bx	;@100B0
	push	dx	;@100B1
	push	si	;@100B2
	push	bp	;@100B3
	push	es	;@100B4
	push	ds	;@100B5
@@1:	mov	bx, HEAP_FREE_CHAIN	;@100B6
@@2:	mov	dx, word ptr [bx]	;@100B9
	and	dx, dx	;@100BB
	je	@@3	;@100BD
	mov	si, dx	;@100BF
	rol	si, 4	;@100C1
	mov	bp, si	;@100C4
	and	bp, -10h	;@100C6
	and	si, 0Fh	;@100C9
	shl	si, 1	;@100CC
	mov	si, word ptr ss:[si+HEAP_SEGMENTS]	;@100CE
	mov	es, si	;@100D3
	cmp	word ptr es:[bp+FBLK_PARAS], ax	;@100D5
	je	@@5	;@100D9
	jae	@@7	;@100DB
	mov	ds, si	;@100DD
	mov	bx, bp	;@100DF
	jmp	@@2	;@100E1
@@3:	mov	si, word ptr ss:[HEAP_SEGMENT_COUNT]	;@100E3
	cmp	si, 10h	;@100E8
	je	@@4	;@100EB
	mov	dx, ds	;@100ED
	pop	ds	;@100EF
	push	ax	;@100F0
	mov	ax, 0FFFh	;@100F1
	push	cs	;@100F4
	call	DOS_ALLOC_SEGMENT	;@100F5
	push	es	;@100F8
	mov	es, ax	;@100F9
	mov	word ptr es:[0], 0	;@100FB
	mov	word ptr es:[2], 0FFFh	;@10102
	mov	es, dx	;@10109
	mov	word ptr es:[bx], si	;@1010B
	ror	word ptr es:[bx], 4	;@1010E
	pop	es	;@10112
	shl	si, 1	;@10113
	mov	word ptr [si+HEAP_SEGMENTS], ax	;@10115
	inc	word ptr ds:[HEAP_SEGMENT_COUNT]	;@10119
	pop	ax	;@1011D
	push	ds	;@1011E
	jmp	@@1	;@1011F
@@4:	pop	ds	;@10121
	push	ds	;@10122
	call	far ptr RECLAIM_MEMORY	;@10123
	jae	@@1	;@10128
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@1012A
	mov	byte ptr ds:[FATAL_ERROR_CODE], 1	;@1012E
	stc	;@10133
	retf	;@10134
@@5:	mov	cx, ax	;@10135
@@6:	mov	ax, word ptr es:[bp]	;@10137
	mov	word ptr [bx], ax	;@1013B
	mov	ax, dx	;@1013D
	jmp	short @@9	;@1013F
@@7:	cmp	word ptr es:[bp+2], cx	;@10141
	je	@@6	;@10145
	jae	@@8	;@10147
	mov	cx, ax	;@10149
@@8:	sub	word ptr es:[bp+2], cx	;@1014B
	mov	ax, dx	;@1014F
	add	ax, word ptr es:[bp+2]	;@10151
@@9:	pop	ds	;@10155
	pop	es	;@10156
	pop	bp	;@10157
	pop	si	;@10158
	pop	dx	;@10159
	pop	bx	;@1015A
	retf	;@1015B
; FREE_BLOCK: the heap block of handle AX, DX paragraphs, put back on [HEAP_FREE_CHAIN] in handle
; order, joined to the free blocks either side of it in the same selector's block.
FREE_BLOCK:	pusha	;@1015C
	push	es	;@1015D
	push	ds	;@1015E
	add	dx, ax	;@1015F
	mov	bx, HEAP_FREE_CHAIN	;@10161
@@1:	mov	cx, word ptr [bx]	;@10164
@@2:	mov	di, cx	;@10166
	jcxz	@@5	;@10168
	mov	si, cx	;@1016A
	rol	si, 4	;@1016C
	mov	bp, si	;@1016F
	and	bp, -10h	;@10171
	and	si, 0Fh	;@10174
	shl	si, 1	;@10177
	mov	si, word ptr ss:[si+HEAP_SEGMENTS]	;@10179
	mov	es, si	;@1017E
	cmp	dx, cx	;@10180
	jb	@@5	;@10182
	je	@@4	;@10184
	add	cx, word ptr es:[bp+2]	;@10186
	cmp	cx, ax	;@1018A
	je	@@3	;@1018C
	mov	cx, es	;@1018E
	mov	ds, cx	;@10190
	mov	bx, bp	;@10192
	jmp	@@1	;@10194
@@3:	xor	ch, ah	;@10196
	and	ch, 0F0h	;@10198
	jne	@@5	;@1019B
	mov	ax, di	;@1019D
	mov	cx, word ptr es:[bp]	;@1019F
	mov	word ptr [bx], cx	;@101A3
	jmp	@@2	;@101A5
@@4:	xor	ch, dh	;@101A7
	and	ch, 0F0h	;@101A9
	jne	@@5	;@101AC
	add	dx, word ptr es:[bp+HFREE_SIZE]	;@101AE
	mov	cx, word ptr es:[bp]	;@101B2
	mov	word ptr [bx], cx	;@101B6
	jmp	@@2	;@101B8
@@5:	mov	word ptr [bx], ax	;@101BA
	sub	dx, ax	;@101BC
	mov	si, ax	;@101BE
	rol	si, 4	;@101C0
	mov	bp, si	;@101C3
	and	bp, -10h	;@101C5
	and	si, 0Fh	;@101C8
	shl	si, 1	;@101CB
	mov	si, word ptr ss:[si+HEAP_SEGMENTS]	;@101CD
	mov	es, si	;@101D2
	mov	word ptr es:[bp+HFREE_SIZE], dx	;@101D4
	mov	word ptr es:[bp], di	;@101D8
	pop	ds	;@101DC
	pop	es	;@101DD
	popa	;@101DE
	retf	;@101DF
; HANDLE_ADDRESS: ES:BP = the address of the handle AX: the handle rotated left 4, its low 4 bits
; pick the selector from HEAP_SEGMENTS, the rest is the offset (the handle's low 12 bits times 16).
HANDLE_ADDRESS:	push	bx	;@101E0
	mov	bx, ax	;@101E1
	rol	bx, 4	;@101E3
	mov	bp, bx	;@101E6
	and	bp, -10h	;@101E8
	and	bx, 0Fh	;@101EB
	shl	bx, 1	;@101EE
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]	;@101F0
	pop	bx	;@101F5
	retf	;@101F6
; ADDRESS_HANDLE: AX = the handle of the address ES:BP (BP a paragraph boundary): ES's place in
; HEAP_SEGMENTS in the top 4 bits, BP / 16 in the low 12.
ADDRESS_HANDLE:	push	bx	;@101F7
	push	cx	;@101F8
	xor	cx, cx	;@101F9
	mov	bx, HEAP_SEGMENTS	;@101FB
	mov	ax, es	;@101FE
@@1:	cmp	ax, word ptr ss:[bx]	;@10200
	je	@@2	;@10203
	add	bx, 2	;@10205
	inc	cx	;@10208
	jmp	@@1	;@10209
@@2:	mov	ax, cx	;@1020B
	or	ax, bp	;@1020D
	ror	ax, 4	;@1020F
	pop	cx	;@10212
	pop	bx	;@10213
	retf	;@10214
; ALLOC_HANDLE: AX = the small handle of a new small heap block of AX bytes (rounded to 4 byte
; units), ES:DI its address: the first free block big enough, cut from its top; a new 64K block
; allocated when none is (at most 4); else the fatal error 2.
ALLOC_HANDLE:	push	bx	;@10215
	push	cx	;@10216
	push	dx	;@10217
	push	si	;@10218
	push	ds	;@10219
	add	ax, 3	;@1021A
	shr	ax, 2	;@1021D
@@1:	mov	bx, SMALL_HEAP_FREE_CHAIN	;@10220
@@2:	mov	dx, word ptr [bx]	;@10223
	and	dx, dx	;@10225
	je	@@3	;@10227
	mov	si, dx	;@10229
	rol	si, 2	;@1022B
	mov	di, si	;@1022E
	and	di, -4	;@10230
	and	si, 3	;@10233
	shl	si, 1	;@10236
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]	;@10238
	mov	es, si	;@1023D
	cmp	word ptr es:[di+2], ax	;@1023F
	je	@@5	;@10243
	jae	@@6	;@10245
	mov	ds, si	;@10247
	mov	bx, di	;@10249
	jmp	@@2	;@1024B
@@3:	mov	si, word ptr ss:[SMALL_HEAP_SEGMENT_COUNT]	;@1024D
	cmp	si, 4	;@10252
	je	@@4	;@10255
	mov	dx, ds	;@10257
	pop	ds	;@10259
	push	ax	;@1025A
	mov	ax, 1000h	;@1025B
	push	cs	;@1025E
	call	DOS_ALLOC_SEGMENT	;@1025F
	push	es	;@10262
	mov	es, ax	;@10263
	mov	word ptr es:[0], 0	;@10265
	mov	word ptr es:[2], 3FFFh	;@1026C
	mov	es, dx	;@10273
	mov	word ptr es:[bx], si	;@10275
	ror	word ptr es:[bx], 2	;@10278
	pop	es	;@1027C
	shl	si, 1	;@1027D
	mov	word ptr [si+SMALL_HEAP_SEGMENTS], ax	;@1027F
	inc	word ptr ds:[SMALL_HEAP_SEGMENT_COUNT]	;@10283
	pop	ax	;@10287
	push	ds	;@10288
	jmp	@@1	;@10289
@@4:	push	ss	;@1028B
	pop	ds	;@1028C
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@1028D
	mov	byte ptr ds:[FATAL_ERROR_CODE], 2	;@10291
	stc	;@10296
	retf	;@10297
@@5:	mov	cx, ax	;@10298
	mov	ax, word ptr es:[di]	;@1029A
	mov	word ptr [bx], ax	;@1029D
	mov	ax, dx	;@1029F
	jmp	short @@7	;@102A1
@@6:	sub	word ptr es:[di+2], ax	;@102A3
	mov	ax, dx	;@102A7
	add	ax, word ptr es:[di+2]	;@102A9
	mov	si, ax	;@102AD
	rol	si, 2	;@102AF
	mov	di, si	;@102B2
	and	di, -4	;@102B4
	and	si, 3	;@102B7
	shl	si, 1	;@102BA
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]	;@102BC
	mov	es, si	;@102C1
@@7:	pop	ds	;@102C3
	pop	si	;@102C4
	pop	dx	;@102C5
	pop	cx	;@102C6
	pop	bx	;@102C7
	retf	;@102C8
; FREE_HANDLE: the small heap block of small handle AX, DX bytes, put back on
; [SMALL_HEAP_FREE_CHAIN] in handle order, joined to the free blocks either side of it in the same
; 64K block.
FREE_HANDLE:	push	ax	;@102C9
	push	bx	;@102CA
	push	cx	;@102CB
	push	dx	;@102CC
	push	si	;@102CD
	push	di	;@102CE
	push	bp	;@102CF
	push	es	;@102D0
	push	ds	;@102D1
	add	dx, 3	;@102D2
	shr	dx, 2	;@102D5
	add	dx, ax	;@102D8
	mov	bx, SMALL_HEAP_FREE_CHAIN	;@102DA
@@1:	mov	cx, word ptr [bx]	;@102DD
@@2:	mov	di, cx	;@102DF
	jcxz	@@5	;@102E1
	mov	si, cx	;@102E3
	rol	si, 2	;@102E5
	mov	bp, si	;@102E8
	and	bp, -4	;@102EA
	and	si, 3	;@102ED
	shl	si, 1	;@102F0
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]	;@102F2
	mov	es, si	;@102F7
	cmp	dx, cx	;@102F9
	jb	@@5	;@102FB
	je	@@4	;@102FD
	add	cx, word ptr es:[bp+2]	;@102FF
	cmp	cx, ax	;@10303
	je	@@3	;@10305
	mov	cx, es	;@10307
	mov	ds, cx	;@10309
	mov	bx, bp	;@1030B
	jmp	@@1	;@1030D
@@3:	xor	ch, ah	;@1030F
	and	ch, 0C0h	;@10311
	jne	@@5	;@10314
	mov	ax, di	;@10316
	mov	cx, word ptr es:[bp+HTAB_BASE]	;@10318
	mov	word ptr [bx], cx	;@1031C
	jmp	@@2	;@1031E
@@4:	xor	ch, dh	;@10320
	and	ch, 0C0h	;@10322
	jne	@@5	;@10325
	add	dx, word ptr es:[bp+2]	;@10327
	mov	cx, word ptr es:[bp]	;@1032B
	mov	word ptr [bx], cx	;@1032F
	jmp	@@2	;@10331
@@5:	mov	word ptr [bx], ax	;@10333
	sub	dx, ax	;@10335
	mov	si, ax	;@10337
	rol	si, 2	;@10339
	mov	bp, si	;@1033C
	and	bp, -4	;@1033E
	and	si, 3	;@10341
	shl	si, 1	;@10344
	mov	si, word ptr ss:[si+SMALL_HEAP_SEGMENTS]	;@10346
	mov	es, si	;@1034B
	mov	word ptr es:[bp+2], dx	;@1034D
	mov	word ptr es:[bp], di	;@10351
	pop	ds	;@10355
	pop	es	;@10356
	pop	bp	;@10357
	pop	di	;@10358
	pop	si	;@10359
	pop	dx	;@1035A
	pop	cx	;@1035B
	pop	bx	;@1035C
	pop	ax	;@1035D
	retf	;@1035E
; SMALL_HANDLE_ADDRESS: ES:DI = the address of the small handle AX: the handle rotated left 2, its
; low 2 bits pick the selector from SMALL_HEAP_SEGMENTS, the rest is the offset (the low 14 bits
; times 4).
SMALL_HANDLE_ADDRESS:	push	bx	;@1035F
	mov	bx, ax	;@10360
	rol	bx, 2	;@10362
	mov	di, bx	;@10365
	and	di, -4	;@10367
	and	bx, 3	;@1036A
	shl	bx, 1	;@1036D
	mov	es, word ptr [bx+SMALL_HEAP_SEGMENTS]	;@1036F
	pop	bx	;@10373
	retf	;@10374
; SMALL_ADDRESS_HANDLE: AX = the small handle of the address ES:DI (DI a multiple of 4): ES's place
; in SMALL_HEAP_SEGMENTS in the top 2 bits, DI / 4 in the low 14.
SMALL_ADDRESS_HANDLE:	push	bx	;@10375
	push	cx	;@10376
	xor	cx, cx	;@10377
	mov	bx, SMALL_HEAP_SEGMENTS	;@10379
	mov	ax, es	;@1037C
@@1:	cmp	ax, word ptr [bx]	;@1037E
	je	@@2	;@10380
	add	bx, 2	;@10382
	inc	cx	;@10385
	jmp	@@1	;@10386
@@2:	mov	ax, cx	;@10388
	or	ax, di	;@1038A
	ror	ax, 2	;@1038C
	pop	cx	;@1038F
	pop	bx	;@10390
	retf	;@10391
	retf	;@10392
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)	;@10393

; XREF_POOL_FORGET, XREF_POOL_FREE: the cross-reference entry pool forgotten (before a pass), or its
; unused part freed.
XREF_POOL_FORGET:	mov	word ptr ds:[XREF_POOL_LEFT], 0	;@10394
	retf	;@1039A
XREF_POOL_FREE:	mov	dx, word ptr ds:[XREF_POOL_LEFT]	;@1039B
	and	dx, dx	;@1039F
	je	@@1	;@103A1
	mov	word ptr ds:[XREF_POOL_LEFT], 0	;@103A3
	mov	ax, word ptr ds:[XREF_POOL_NEXT]	;@103A9
	push	cs	;@103AC
	call	FREE_BLOCK	;@103AD
	clc	;@103B0
	retf	;@103B1
@@1:	stc	;@103B2
	retf	;@103B3

; LIST_INIT: start the listing: its state cleared, the page 62 lines by 132 columns, tabs of 8. It
; allocates the output buffer (LIST_BUFFER), creates the listing file DX (fatal 7 when it cannot),
; and sets the offset and source column widths (wider offsets after P386). It sets up the page
; heading and source line fields, putting the banner BX with the date and time on the first
; heading line and the source file name DI on the second.
LIST_INIT:	mov	word ptr ds:[LIST_SOURCE_NAME_PTR], di	;@103B4
	mov	word ptr ds:[LIST_BANNER_PTR], bx	;@103B8
	xor	ax, ax	;@103BC
	mov	cx, 3Bh	;@103BE
	push	ds	;@103C1
	pop	es	;@103C2
	mov	di, LIST_OUT_POS	;@103C3
	rep stosb	;@103C6
	mov	word ptr ds:[LIST_PAGE_LENGTH], 3Eh	;@103C8
	mov	word ptr ds:[LIST_PAGE_WIDTH], 84h	;@103CE
	mov	byte ptr ds:[LIST_AT_PAGE_TOP], 1	;@103D4
	mov	word ptr ds:[LIST_TAB_SIZE], 8	;@103D9
	call	LIST_BUFFER	;@103DF
	push	cs	;@103E2
	call	DOS_CREATE	;@103E3
	jae	@@1	;@103E6
	jmp	FATAL_LIST_WRITE	;@103E8
@@1:	mov	word ptr ds:[LIST_FILE_HANDLE], bx	;@103EB
	mov	word ptr ds:[LIST_OUT_POS], 0	;@103EF
	mov	byte ptr ds:[LIST_OFFSET_FIELD_WIDTH], 4	;@103F5
	mov	byte ptr ds:[LIST_SOURCE_FIELD_WIDTH], 60h	;@103FA
	cmp	byte ptr ds:[USED_386], 0	;@103FF
	je	@@2	;@10404
	add	byte ptr ds:[LIST_OFFSET_FIELD_WIDTH], 4	;@10406
	sub	byte ptr ds:[LIST_SOURCE_FIELD_WIDTH], 4	;@1040B
@@2:	mov	si, LAYOUT_PAGE_HEADINGS	;@10410
	call	SET_BUFFER_WIDTHS	;@10413
	mov	si, LAYOUT_SOURCE_LINE	;@10416
	call	SET_BUFFER_WIDTHS	;@10419
	mov	ax, word ptr ds:[BANNER_FIELD_BUFFER]	;@1041C
	push	cs	;@1041F
	call	HANDLE_ADDRESS	;@10420
	mov	di, bp	;@10423
	add	di, 6	;@10425
	mov	si, word ptr ds:[LIST_BANNER_PTR]	;@10428
	call	COPY_STRING	;@1042C
	mov	al, 20h	;@1042F
	mov	cx, 8	;@10431
	rep stosb	;@10434
	call	LIST_GET_DATE	;@10436
	mov	al, 20h	;@10439
	stosb	;@1043B
	call	PUT_TIME	;@1043C
	sub	di, bp	;@1043F
	sub	di, 6	;@10441
	mov	word ptr es:[bp+TBUF_LENGTH], di	;@10444
	mov	ax, word ptr ds:[SOURCE_FIELD_BUFFER]	;@10448
	push	cs	;@1044B
	call	HANDLE_ADDRESS	;@1044C
	mov	di, bp	;@1044F
	add	di, 6	;@10451
	mov	si, word ptr ds:[LIST_SOURCE_NAME_PTR]	;@10454
	call	COPY_STRING	;@10458
	sub	di, bp	;@1045B
	sub	di, 6	;@1045D
	mov	word ptr es:[bp+TBUF_LENGTH], di	;@10460
	retf	;@10464

; LIST_BUFFER: the listing's output buffer: as much memory as there is, between 40h and 800h
; paragraphs.
LIST_BUFFER:	push	cs	;@10465
	call	DOS_LARGEST_BLOCK	;@10466
	cmp	ax, 800h	;@10469
	jae	@@1	;@1046C
	cmp	ax, 40h	;@1046E
	jae	@@2	;@10471
	mov	ax, 40h	;@10473
	jmp	short @@2	;@10476
@@1:	mov	ax, 800h	;@10478
@@2:	mov	cx, ax	;@1047B
	push	cs	;@1047D
	call	DOS_ALLOC_SEGMENT	;@1047E
	mov	word ptr ds:[LIST_OUT_POS+2], ax	;@10481
	mov	es, ax	;@10484
	xor	ax, ax	;@10486
	xor	di, di	;@10488
	mov	word ptr ds:[LIST_BUFFER_PARAS], cx	;@1048A
	shl	cx, 1	;@1048E
	shl	cx, 1	;@10490
	shl	cx, 1	;@10492
	push	cx	;@10494
	shl	cx, 1	;@10495
	mov	word ptr ds:[LIST_BUFFER_BYTES], cx	;@10497
	pop	cx	;@1049B
	rep stosw	;@1049C
	ret	;@1049E

; SET_BUFFER_WIDTHS, FREE_TEXT_BUFFERS: the listing's fields from the layout table at SI (ended by
; 0FFFFh). SET_BUFFER_WIDTHS sets each field's gap, width and buffer size and gives it a new first
; text buffer block. FREE_TEXT_BUFFERS frees every block of each field's chain (FREE_BLOCK).
; (formerly CLEAR_BUFFERS).
SET_BUFFER_WIDTHS:	mov	bx, word ptr [si]	;@1049F
	cmp	bx, -1	;@104A1
	je	@@1	;@104A4
	xor	ah, ah	;@104A6
	mov	al, byte ptr [si+LAY_WIDTH]	;@104A8
	mov	word ptr [bx+LFLD_WIDTH], ax	;@104AB
	mov	al, byte ptr [si+LAY_GAP]	;@104AE
	mov	word ptr [bx+LFLD_GAP], ax	;@104B1
	mov	ax, word ptr [si+LAY_SIZE]	;@104B4
	mov	word ptr [bx+LFLD_SIZE], ax	;@104B7
	push	si	;@104BA
	call	NEW_TEXT_BUFFER	;@104BB
	pop	si	;@104BE
	mov	word ptr [bx], ax	;@104BF
	mov	word ptr [bx+LFLD_CURRENT], ax	;@104C1
	add	si, 6	;@104C4
	jmp	SET_BUFFER_WIDTHS	;@104C7
@@1:	ret	;@104C9
FREE_TEXT_BUFFERS:	mov	bx, word ptr [si]	;@104CA
	cmp	bx, -1	;@104CC
	je	@@3	;@104CF
	mov	cx, word ptr [bx]	;@104D1
@@1:	jcxz	@@2	;@104D3
	mov	ax, cx	;@104D5
	push	cs	;@104D7
	call	HANDLE_ADDRESS	;@104D8
	push	word ptr es:[bp+TBUF_NEXT]	;@104DB
	mov	dx, word ptr [bx+LFLD_SIZE]	;@104DF
	add	dx, 15h	;@104E2
	mov	cl, 4	;@104E5
	shr	dx, cl	;@104E7
	push	cs	;@104E9
	call	FREE_BLOCK	;@104EA
	pop	cx	;@104ED
	jmp	@@1	;@104EE
@@2:	add	si, 6	;@104F0
	jmp	FREE_TEXT_BUFFERS	;@104F3
@@3:	ret	;@104F5

; NEW_TEXT_BUFFER: a listing text buffer block for the buffer BX's width.
NEW_TEXT_BUFFER:	mov	ax, word ptr [bx+LFLD_SIZE]	;@104F6
	add	ax, 15h	;@104F9
	mov	cl, 4	;@104FC
	shr	ax, cl	;@104FE
	mov	cx, ax	;@10500
	push	cs	;@10502
	call	ALLOC_BLOCK	;@10503
	push	cs	;@10506
	call	HANDLE_ADDRESS	;@10507
	xor	cx, cx	;@1050A
	mov	word ptr es:[bp+TBUF_NEXT], cx	;@1050C
	mov	word ptr es:[bp+TBUF_LENGTH], cx	;@10510
	mov	cx, bp	;@10514
	add	cx, 6	;@10516
	mov	word ptr es:[bp+TBUF_START], cx	;@10519
	ret	;@1051D

; LIST_CLOSE: free the listing's buffer and close its file.
LIST_CLOSE:	mov	ax, word ptr ds:[LIST_OUT_POS+2]	;@1051E
	and	ax, ax	;@10521
	je	@@1	;@10523
	mov	dx, word ptr ds:[LIST_BUFFER_PARAS]	;@10525
	push	cs	;@10529
	call	DOS_FREE_SEGMENT	;@1052A
	mov	word ptr ds:[LIST_OUT_POS+2], 0	;@1052D
@@1:	mov	bx, word ptr ds:[LIST_FILE_HANDLE]	;@10533
	and	bx, bx	;@10537
	jne	@@2	;@10539
	retf	;@1053B
@@2:	push	cs	;@1053C
	call	DOS_CLOSE	;@1053D
	mov	word ptr ds:[LIST_FILE_HANDLE], 0	;@10540
	retf	;@10546

; LIST_TABLES: the tables at the end of the listing. With %SYMS (LISTING_FLAGS 80h) it writes the
; symbol table (LIST_SYMBOLS) under the page heading "Symbol Table", with %TRUNC off and, without
; cross-referencing, %CREFREF/%CREFUREF off. Then it writes the error summary
; (LIST_RECORDED_ERRORS) under "Error Summary". Then it frees the fields' buffers and closes the
; listing (LIST_CLOSE; fatal 7 on failure).
LIST_TABLES:	call	LIST_TOP_OF_PAGE	;@10547
	mov	si, LAYOUT_SOURCE_LINE	;@1054A
	call	FREE_TEXT_BUFFERS	;@1054D
	mov	bx, SUBTITLE_FIELD	;@10550
	call	BUFFER_CLEAR	;@10553
	test	word ptr ds:[LISTING_FLAGS], 80h	;@10556
	je	@@2	;@1055C
	mov	si, LAYOUT_SYMBOL_TABLE	;@1055E
	call	SET_BUFFER_WIDTHS	;@10561
	call	LIST_TABLE_FIELDS	;@10564
	mov	si, TXT_SYMBOL_TABLE	;@10567
	call	@@4	;@1056A
	test	word ptr ds:[LISTING_FLAGS], 400h	;@1056D
	jne	@@1	;@10573
	and	word ptr ds:[LISTING_FLAGS], 0FCFFh	;@10575
@@1:	and	word ptr ds:[LISTING_FLAGS], -41h	;@1057B
	call	LIST_SYMBOLS	;@10580
	call	LIST_TOP_OF_PAGE	;@10583
	mov	si, LAYOUT_SYMBOL_TABLE	;@10586
	call	FREE_TEXT_BUFFERS	;@10589
@@2:	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]	;@1058C
	mov	byte ptr ds:[ERROR_SUMMARY_WIDTH], al	;@1058F
	mov	si, LAYOUT_ERROR_SUMMARY	;@10592
	call	SET_BUFFER_WIDTHS	;@10595
	mov	si, TXT_ERROR_SUMMARY	;@10598
	call	@@4	;@1059B
	call	LIST_RECORDED_ERRORS	;@1059E
	cmp	byte ptr ds:[TABLE_HEADING_PENDING], 0	;@105A1
	je	@@3	;@105A6
	call	LIST_TOP_OF_PAGE	;@105A8
@@3:	mov	si, LAYOUT_ERROR_SUMMARY	;@105AB
	call	FREE_TEXT_BUFFERS	;@105AE
	mov	si, LAYOUT_PAGE_HEADINGS	;@105B1
	call	FREE_TEXT_BUFFERS	;@105B4
	push	cs	;@105B7
	call	LIST_CLOSE	;@105B8
	jb	FATAL_LIST_WRITE	;@105BB
	retf	;@105BD
@@4:	mov	bx, SOURCE_FIELD	;@105BE
	call	BUFFER_POINTER	;@105C1
	call	COPY_STRING	;@105C4
	jmp	BUFFER_SET_LENGTH	;@105C7

; FATAL_LIST_WRITE, FATAL_XREF_FILE_WRITE: fatal error 7 (error writing listing file: the listing
; could not be created, written or closed) and fatal error 0Dh (error writing cross reference
; file: the .XRF file could not be created, written or closed), through FATAL_EXIT_SP. (formerly
; FATAL_LIST_CREATE).
FATAL_LIST_WRITE:	mov	byte ptr ds:[FATAL_ERROR_CODE], 7	;@105CA
	stc	;@105CF
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@105D0
	retf	;@105D4

; WRITE_XREF_FILE: create the cross-reference file DX, write all of it (XREF_WRITE_RECORDS, with the
; module name SI) through the listing's output buffer, and close it. Fatal 0Dh when it cannot be
; created, written or closed. (formerly OPEN_LISTING).
WRITE_XREF_FILE:	push	si	;@105D5
	push	dx	;@105D6
	call	LIST_BUFFER	;@105D7
	pop	dx	;@105DA
	push	cs	;@105DB
	call	DOS_CREATE	;@105DC
	pop	si	;@105DF
	jb	FATAL_XREF_FILE_WRITE	;@105E0
	mov	word ptr ds:[LIST_FILE_HANDLE], bx	;@105E2
	xor	ax, ax	;@105E6
	mov	word ptr ds:[LIST_OUT_POS], ax	;@105E8
	mov	word ptr ds:[XREF_RECORD_START], ax	;@105EB
	call	XREF_WRITE_RECORDS	;@105EE
	push	cs	;@105F1
	call	LIST_CLOSE	;@105F2
	jb	FATAL_XREF_FILE_WRITE	;@105F5
	retf	;@105F7
FATAL_XREF_FILE_WRITE:	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Dh	;@105F8
	stc	;@105FD
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@105FE
	retf	;@10602

; SET_PAGE_LENGTH, SET_PAGE_WIDTH: %PAGESIZE's rows ([LIST_PAGE_LENGTH]) and columns ([LIST_PAGE_WIDTH]).
SET_PAGE_WIDTH:	mov	byte ptr ds:[LIST_PAGE_WIDTH], cl	;@10603
	call	LIST_LAYOUT	;@10607
	retf	;@1060A
SET_PAGE_LENGTH:	mov	byte ptr ds:[LIST_PAGE_LENGTH], cl	;@1060B
	retf	;@1060F

; SET_SUBTITLE, SET_TITLE, SET_LIST_TEXT: the listing's subtitle (SUBTITLE_FIELD) or title (TITLE_FIELD): the
; CX characters at ES:DI (256 at most) into that text buffer.
SET_TITLE:	mov	bx, TITLE_FIELD	;@10610
SET_LIST_TEXT:	cmp	cx, 100h	;@10613
	jb	@@1	;@10617
	mov	cx, 100h	;@10619
@@1:	mov	si, di	;@1061C
	push	es	;@1061E
	call	BUFFER_POINTER	;@1061F
	pop	ds	;@10622
	rep movsb	;@10623
	push	ss	;@10625
	pop	ds	;@10626
	call	BUFFER_SET_LENGTH	;@10627
	retf	;@1062A
SET_SUBTITLE:	mov	bx, SUBTITLE_FIELD	;@1062B
	jmp	SET_LIST_TEXT	;@1062E

; LIST_NEXT_SECTION: PAGE +: the next section (LIST_SECTION_NUMBER), from page 0. It falls into
; LIST_PAGE_BREAK, so it also starts a new page.
LIST_NEXT_SECTION:	inc	word ptr ds:[LIST_SECTION_NUMBER]	;@10630
	mov	word ptr ds:[LIST_PAGE_NUMBER], 0	;@10634

; LIST_PAGE_BREAK, LIST_FORM_FEED, LIST_TOP_OF_PAGE: a form feed into the listing's output buffer,
; which marks the listing as at the top of a page (LIST_AT_PAGE_TOP) so that the next line gets
; the page heading. LIST_PAGE_BREAK (far) and LIST_TOP_OF_PAGE skip it when the listing is at the
; top of a page already, and LIST_FORM_FEED always writes it. LIST_TOP_OF_PAGE then writes the
; output buffer to the file (LIST_FLUSH).
LIST_PAGE_BREAK:	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 1	;@1063A
	je	@@1	;@1063F
	call	LIST_FORM_FEED	;@10641
@@1:	retf	;@10644
LIST_FORM_FEED:	mov	cx, 2	;@10645
	call	LIST_ROOM_FLUSH	;@10648
	mov	al, 0Ch	;@1064B
	stosb	;@1064D
	call	LIST_SET_OUT_POS	;@1064E
	mov	byte ptr ds:[LIST_AT_PAGE_TOP], 1	;@10651
	ret	;@10656
LIST_TOP_OF_PAGE:	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 0	;@10657
	jne	@@1	;@1065C
	call	LIST_FORM_FEED	;@1065E
@@1:	jmp	LIST_FLUSH	;@10661

; LIST_TEXT: the source text BX into the text field.
LIST_TEXT:	mov	si, bx	;@10664
	mov	bx, LIST_TEXT_FIELD	;@10666
	mov	cx, word ptr [bx+LFLD_SIZE]	;@10669
	call	BUFFER_POINTER	;@1066C
	call	EXPAND_TABS	;@1066F
	call	BUFFER_SET_LENGTH	;@10672
; TEXT_BUFFER_NEXT_BLOCK: after text was put in the field BX's current block ES:BP, make the block
; after it current ([BX+2]), allocating and linking a new block when there is none. The next text
; then goes on a line of its own. Far return, for LIST_TEXT and LIST_ERROR_TEXT. (formerly
; ENSURE_TEXT_BUFFER).
TEXT_BUFFER_NEXT_BLOCK:	mov	ax, word ptr es:[bp+TBUF_NEXT]	;@10675
	and	ax, ax	;@10679
	jne	@@1	;@1067B
	push	es	;@1067D
	push	bp	;@1067E
	call	NEW_TEXT_BUFFER	;@1067F
	pop	bp	;@10682
	pop	es	;@10683
	mov	word ptr es:[bp+TBUF_NEXT], ax	;@10684
@@1:	mov	word ptr [bx+LFLD_CURRENT], ax	;@10688
	retf	;@1068B

; LIST_LOCATION: the location DX:AX as CX bytes of hex (2 or 4) into the location counter's field,
; unless that field already has text.
LIST_LOCATION:	mov	word ptr ds:[LIST_VALUE], ax	;@1068C
	mov	word ptr ds:[LIST_VALUE+2], dx	;@1068F
	mov	bx, PCNT_FIELD	;@10693
	call	BUFFER_POINTER	;@10696
	cmp	word ptr es:[bp+TBUF_LENGTH], 0	;@10699
	jne	@@1	;@1069E
	mov	si, LIST_VALUE	;@106A0
	call	PUT_HEX	;@106A3
	call	BUFFER_SET_LENGTH	;@106A6
@@1:	retf	;@106A9

; LIST_LOCATION_RETF: return (far): a jump island placed after LIST_LOCATION.
LIST_LOCATION_RETF:	retf	;@106AA

; LIST_ERROR_TEXT: an error message expanded into the listing's error buffer (LIST_ERROR_FIELD).
LIST_ERROR_TEXT:	mov	bx, LIST_ERROR_FIELD	;@106AB
	call	BUFFER_POINTER	;@106AE
	push	es	;@106B1
	push	bp	;@106B2
	call	far ptr EXPAND_MESSAGE	;@106B3
	pop	bp	;@106B8
	pop	es	;@106B9
	call	BUFFER_SET_LENGTH	;@106BA
	jmp	TEXT_BUFFER_NEXT_BLOCK	;@106BD

; LIST_DEPTH: the nesting depth AX into its field (a blank for 0).
LIST_DEPTH:	mov	bx, DEPTH_FIELD	;@106BF
	push	ax	;@106C2
	call	BUFFER_POINTER	;@106C3
	pop	ax	;@106C6
	or	ax, ax	;@106C7
	je	@@2	;@106C9
	mov	cx, ax	;@106CB
	call	PUT_DECIMAL	;@106CD
@@1:	call	BUFFER_SET_LENGTH	;@106D0
	retf	;@106D3
@@2:	mov	al, 20h	;@106D4
	stosb	;@106D6
	jmp	@@1	;@106D7

; UNLIST_LINE, UNLIST_LINE_ALWAYS: keep the current line out of the listing ([LIST_LINE_UNLISTED]), unless
; /la asked for everything.
UNLIST_LINE:	test	word ptr ds:[OPTION_FLAGS], 8000h	;@106D9
	jne	UNLIST_LINE_ALWAYS_RETF	;@106DF
UNLIST_LINE_ALWAYS:	mov	byte ptr ds:[LIST_LINE_UNLISTED], 1	;@106E1
; UNLIST_LINE_ALWAYS_RETF: a far return: UNLIST_LINE leaves the line listed under /la.
UNLIST_LINE_ALWAYS_RETF:	retf	;@106E6

; LIST_HEX_WITH_SUFFIX: the CX bytes at SI as hex in the code field, then the DL-th fixup mark
; (FIXUP_MARK_SUFFIXES: "r", "s", "e", ...) and a blank.
LIST_HEX_WITH_SUFFIX:	mov	bx, LIST_CODE_FIELD	;@106E7
	call	BUFFER_POINTER	;@106EA
	call	PUT_HEX	;@106ED
	call	@@1	;@106F0
	call	BUFFER_ADVANCE	;@106F3
	retf	;@106F6
@@1:	mov	si, FIXUP_MARK_SUFFIXES	;@106F7
@@2:	cmp	dl, 0	;@106FA
	je	@@3	;@106FD
	mov	al, byte ptr [si]	;@106FF
	mov	ah, 0	;@10701
	inc	ax	;@10703
	add	si, ax	;@10704
	dec	dl	;@10706
	jmp	@@2	;@10708
@@3:	lodsb	;@1070A
	mov	cl, al	;@1070B
	mov	ch, 0	;@1070D
	rep movsb	;@1070F
	mov	al, 20h	;@10711
	stosb	;@10713
	ret	;@10714

; LIST_RESERVED_BYTES: CX "??" pairs and a blank in the code field: bytes reserved with no value
; ("?"), for RESERVE_BYTES.
LIST_RESERVED_BYTES:	mov	bx, LIST_CODE_FIELD	;@10715
	call	BUFFER_POINTER	;@10718
	mov	ax, 3F3Fh	;@1071B
	rep stosw	;@1071E
	mov	al, 20h	;@10720
	stosb	;@10722
	call	BUFFER_ADVANCE	;@10723
	retf	;@10726

; LIST_SEGMENT_PREFIX, LIST_SIZE_PREFIX, LIST_REP_PREFIX: the prefix byte AL as two hex digits in
; the code field, followed by ": " for a segment override (EMIT_OVERRIDE_BYTE), "| " for an
; operand- or address-size prefix 66h/67h (EMIT_SIZE_PREFIX_BYTE), or "> " for LOCK, REP or REPNE
; (EMIT_PREFIX_BYTE). (formerly LIST_SEGMENT_PART, LIST_SIZE_PREFIX, LIST_REP_PREFIX).
LIST_SEGMENT_PREFIX:	mov	word ptr ds:[LIST_VALUE], ax	;@10727
	mov	bx, LIST_CODE_FIELD	;@1072A
	call	BUFFER_POINTER	;@1072D
	mov	si, LIST_VALUE	;@10730
	mov	cx, 1	;@10733
	call	PUT_HEX	;@10736
	mov	ax, 203Ah	;@10739
	stosw	;@1073C
	call	BUFFER_ADVANCE	;@1073D
	retf	;@10740
LIST_SIZE_PREFIX:	mov	word ptr ds:[LIST_VALUE], ax	;@10741
	mov	bx, LIST_CODE_FIELD	;@10744
	call	BUFFER_POINTER	;@10747
	mov	si, LIST_VALUE	;@1074A
	mov	cx, 1	;@1074D
	call	PUT_HEX	;@10750
	mov	ax, 207Ch	;@10753
	stosw	;@10756
	call	BUFFER_ADVANCE	;@10757
	retf	;@1075A
LIST_REP_PREFIX:	mov	word ptr ds:[LIST_VALUE], ax	;@1075B
	mov	bx, LIST_CODE_FIELD	;@1075E
	call	BUFFER_POINTER	;@10761
	mov	si, LIST_VALUE	;@10764
	mov	cx, 1	;@10767
	call	PUT_HEX	;@1076A
	mov	ax, 203Eh	;@1076D
	stosw	;@10770
	call	BUFFER_ADVANCE	;@10771
	retf	;@10774

; PUT_CHAR_3910: AL to the text buffer at LIST_CODE_FIELD.
PUT_CHAR_3910:	mov	bx, LIST_CODE_FIELD	;@10775
	push	ax	;@10778
	call	BUFFER_POINTER	;@10779
	pop	ax	;@1077C
	stosb	;@1077D
	call	BUFFER_ADVANCE	;@1077E
	retf	;@10781

; LIST_CODE_TEXT: the CX characters at ES:DI into the code field.
LIST_CODE_TEXT:	push	ds	;@10782
	mov	si, di	;@10783
	push	es	;@10785
	push	cx	;@10786
	mov	bx, LIST_CODE_FIELD	;@10787
	call	BUFFER_POINTER	;@1078A
	pop	cx	;@1078D
	pop	ds	;@1078E
	rep movsb	;@1078F
	pop	ds	;@10791
	call	BUFFER_ADVANCE	;@10792
	retf	;@10795

; LIST_NUMBER: the number DX:AX (negative when CL is FFh) into the code field.
LIST_NUMBER:	mov	bx, LIST_CODE_FIELD	;@10796
	push	ax	;@10799
	call	BUFFER_POINTER	;@1079A
	pop	ax	;@1079D
	cmp	cl, 0FFh	;@1079E
	jne	@@1	;@107A1
	not	ax	;@107A3
	not	dx	;@107A5
	add	ax, 1	;@107A7
	adc	dx, 0	;@107AA
	push	ax	;@107AD
	mov	al, 2Dh	;@107AE
	stosb	;@107B0
	pop	ax	;@107B1
@@1:	mov	word ptr ds:[LIST_VALUE], ax	;@107B2
	mov	cx, 2	;@107B5
	or	dx, dx	;@107B8
	je	@@2	;@107BA
	mov	word ptr ds:[LIST_VALUE+2], dx	;@107BC
	add	cx, cx	;@107C0
@@2:	mov	si, LIST_VALUE	;@107C2
	call	PUT_HEX	;@107C5
	call	BUFFER_ADVANCE	;@107C8
	retf	;@107CB

; LIST_DUP_COUNT: a DUP's repeat count DX:AX in hex (leading zero bytes left out) and "*(" in the
; listing's code field, for NOTE_DUP_START. LIST_CLOSE_PAREN writes the ")" at the DUP's end.
; (formerly LIST_DEPENDENCY_TIME).
LIST_DUP_COUNT:	mov	word ptr ds:[LIST_VALUE], ax	;@107CC
	mov	word ptr ds:[LIST_VALUE+2], dx	;@107CF
	mov	bx, LIST_CODE_FIELD	;@107D3
	call	BUFFER_POINTER	;@107D6
	mov	si, LIST_VALUE	;@107D9
	mov	cx, 4	;@107DC
	call	PUT_HEX_NZ	;@107DF
	mov	ax, 282Ah	;@107E2
	stosw	;@107E5
	call	BUFFER_ADVANCE	;@107E6
	retf	;@107E9

; LIST_CLOSE_PAREN: end the code field's group with ")".
LIST_CLOSE_PAREN:	mov	bx, LIST_CODE_FIELD	;@107EA
	call	BUFFER_POINTER	;@107ED
	dec	di	;@107F0
	mov	ax, 2029h	;@107F1
	stosw	;@107F4
	call	BUFFER_ADVANCE	;@107F5
	retf	;@107F8

; FAR_LIST_SOURCE_LINE: a far entry (call and RETF) to LIST_SOURCE_LINE.
FAR_LIST_SOURCE_LINE:	call	LIST_SOURCE_LINE	;@107F9
	retf	;@107FC

; FAR_XREF_NOTE_DEF, FAR_XREF_NOTE_USE, FAR_XREF_NOTE_KIND_2: a cross-reference entry
; (NEW_XREF_ENTRY, XREF_ADD) for a symbol. FAR_XREF_NOTE_DEF records the definition (kind 1) of
; the symbol AX, and FAR_XREF_NOTE_USE a use of the symbol BX; both only with cross-referencing on
; (LISTING_FLAGS 400h). FAR_XREF_NOTE_KIND_2 always records a %NOCREF name AX (kind 2), after
; which the symbol's uses are no longer recorded.
FAR_XREF_NOTE_DEF:	test	word ptr ds:[LISTING_FLAGS], 400h	;@107FD
	je	@@1	;@10803
	mov	bx, ax	;@10805
	call	NEW_XREF_ENTRY	;@10807
	mov	byte ptr es:[bp+XENT_FLAGS], 1	;@1080A
	call	XREF_ADD	;@1080F
@@1:	retf	;@10812
FAR_XREF_NOTE_USE:	test	word ptr ds:[LISTING_FLAGS], 400h	;@10813
	je	@@1	;@10819
	call	NEW_XREF_ENTRY	;@1081B
	call	XREF_ADD	;@1081E
@@1:	retf	;@10821
FAR_XREF_NOTE_KIND_2:	mov	bx, ax	;@10822
	call	NEW_XREF_ENTRY	;@10824
	mov	byte ptr es:[bp+XENT_FLAGS], 2	;@10827
	call	XREF_ADD	;@1082C
	retf	;@1082F

; SET_DEPTH_WIDTH: see the comment at SET_FIELD_WIDTH, below.
SET_DEPTH_WIDTH:	mov	bx, DEPTH_FIELD	;@10830

; SET_FIELD_WIDTH, SET_DEPTH_WIDTH, SET_LINUM_WIDTH, SET_PCNT_WIDTH: the width CL of a listing
; line's field: the nesting depth (DEPTH_FIELD, %DEPTH), the line number (LINUM_FIELD, %LINUM), the
; location counter (PCNT_FIELD, %PCNT). The code bytes are at LIST_CODE_FIELD (%BIN), the source text
; at LIST_TEXT_FIELD (%TEXT).
SET_FIELD_WIDTH:	xor	ch, ch	;@10833
	mov	word ptr [bx+LFLD_WIDTH], cx	;@10835
	retf	;@10838
SET_LINUM_WIDTH:	mov	bx, LINUM_FIELD	;@10839
	jmp	SET_FIELD_WIDTH	;@1083C
SET_PCNT_WIDTH:	mov	bx, PCNT_FIELD	;@1083E
	jmp	SET_FIELD_WIDTH	;@10841

; SET_BIN_WIDTH, SET_TEXT_WIDTH: %BIN's and %TEXT's field widths.
SET_BIN_WIDTH:	mov	bx, LIST_CODE_FIELD	;@10843
	jmp	SET_FIELD_WIDTH	;@10846
SET_TEXT_WIDTH:	mov	bx, LIST_TEXT_FIELD	;@10848
	jmp	SET_FIELD_WIDTH	;@1084B

; SET_TAB_SIZE: %TABSIZE: the tab width CX ([LIST_TAB_SIZE]; 8 for 0 or above 15).
SET_TAB_SIZE:	jcxz	@@1	;@1084D
	cmp	cx, 10h	;@1084F
	jb	@@2	;@10852
@@1:	mov	cx, 8	;@10854
@@2:	mov	word ptr ds:[LIST_TAB_SIZE], cx	;@10857
	retf	;@1085B

; LIST_NEW_PAGE: when the listing is at the top of a page (LIST_AT_PAGE_TOP, set by a form feed),
; the page heading. It writes the banner line with date, time and "Page" with the page number
; (advanced here), the source name line, the TITLE line (copied again from the TITLE text), the
; SUBTTL line and a blank line, counted as 5 lines of the page. Does nothing elsewhere.
LIST_NEW_PAGE:	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 0	;@1085C
	je	@@1	;@10861
	push	si	;@10863
	mov	byte ptr ds:[LIST_AT_PAGE_TOP], 0	;@10864
	mov	word ptr ds:[LIST_PAGE_LINES], 0	;@10869
	inc	word ptr ds:[LIST_PAGE_NUMBER]	;@1086F
	mov	cx, word ptr ds:[BANNER_FIELD_WIDTH]	;@10873
	add	cx, 14h	;@10877
	call	LIST_ROOM	;@1087A
	mov	bx, BANNER_FIELD	;@1087D
	call	@@2	;@10880
	mov	si, PAGE_TEXT	;@10883
	call	COPY_STRING	;@10886
	call	PUT_PAGE_NUMBER	;@10889
	call	LIST_WRITE_LINE	;@1088C
	mov	cx, word ptr ds:[SOURCE_FIELD_WIDTH]	;@1088F
	call	LIST_ROOM	;@10893
	mov	bx, SOURCE_FIELD	;@10896
	call	@@3	;@10899
	call	LIST_WRITE_LINE	;@1089C
	push	ss	;@1089F
	pop	es	;@108A0
	mov	di, SIMPLIFIED_SEG_DEPTH+01h	;@108A1
	mov	cx, word ptr ds:[TITLE_LENGTH]	;@108A4
	push	cs	;@108A8
	call	SET_TITLE	;@108A9
	mov	cx, word ptr ds:[TITLE_FIELD_WIDTH]	;@108AC
	call	LIST_ROOM	;@108B0
	mov	bx, TITLE_FIELD	;@108B3
	call	@@3	;@108B6
	call	LIST_WRITE_LINE	;@108B9
	mov	cx, word ptr ds:[SUBTITLE_FIELD_WIDTH]	;@108BC
	call	LIST_ROOM	;@108C0
	mov	bx, SUBTITLE_FIELD	;@108C3
	call	@@3	;@108C6
	call	LIST_WRITE_LINE	;@108C9
	xor	cx, cx	;@108CC
	call	LIST_ROOM	;@108CE
	call	LIST_WRITE_LINE	;@108D1
	add	word ptr ds:[LIST_PAGE_LINES], 5	;@108D4
	pop	si	;@108D9
@@1:	ret	;@108DA
@@2:	call	@@3	;@108DB
	mov	cx, dx	;@108DE
	mov	al, 20h	;@108E0
	rep stosb	;@108E2
	ret	;@108E4
@@3:	push	ds	;@108E5
	mov	dx, word ptr [bx+LFLD_WIDTH]	;@108E6
	mov	ax, word ptr [bx]	;@108E9
	push	es	;@108EB
	push	cs	;@108EC
	call	HANDLE_ADDRESS	;@108ED
	push	es	;@108F0
	pop	ds	;@108F1
	pop	es	;@108F2
	mov	cx, word ptr ds:[bp+TBUF_LENGTH]	;@108F3
	jcxz	@@5	;@108F7
	mov	si, word ptr ds:[bp+TBUF_START]	;@108F9
	cmp	cx, dx	;@108FD
	jb	@@4	;@108FF
	mov	cx, word ptr ss:[bx+LFLD_WIDTH]	;@10901
@@4:	sub	dx, cx	;@10905
	rep movsb	;@10907
@@5:	pop	ds	;@10909
	ret	;@1090A

; COPY_STRING: copy the zero-ended string at SI to DI, without the zero.
COPY_STRING:	lodsb	;@1090B
	or	al, al	;@1090C
	je	@@1	;@1090E
	stosb	;@10910
	jmp	COPY_STRING	;@10911
@@1:	ret	;@10913

; EXPAND_TABS: copy a source line (SI) to DI up to its CR, at most CX columns, with its tabs
; expanded to the tab size (LIST_TAB_SIZE) and its line feeds and end-of-file marks dropped.
EXPAND_TABS:	push	bx	;@10914
	mov	dx, di	;@10915
	mov	bx, cx	;@10917
@@1:	lodsb	;@10919
	cmp	al, 9	;@1091A
	je	@@2	;@1091C
	cmp	al, 0Ah	;@1091E
	je	@@1	;@10920
	cmp	al, 1Ah	;@10922
	je	@@1	;@10924
	cmp	al, 0Dh	;@10926
	je	@@4	;@10928
	mov	cx, di	;@1092A
	sub	cx, dx	;@1092C
	cmp	cx, bx	;@1092E
	jae	@@4	;@10930
	stosb	;@10932
	jmp	@@1	;@10933
@@2:	mov	cx, di	;@10935
	sub	cx, dx	;@10937
	mov	ax, word ptr ds:[LIST_TAB_SIZE]	;@10939
@@3:	sub	cx, ax	;@1093C
	jae	@@3	;@1093E
	add	cx, ax	;@10940
	neg	cx	;@10942
	add	cx, ax	;@10944
	mov	ax, di	;@10946
	sub	ax, dx	;@10948
	add	ax, cx	;@1094A
	cmp	ax, bx	;@1094C
	ja	@@4	;@1094E
	mov	al, 20h	;@10950
	rep stosb	;@10952
	jmp	@@1	;@10954
@@4:	pop	bx	;@10956
	ret	;@10957

; LIST_GET_DATE: the date for the listing's page heading.
LIST_GET_DATE:	push	es	;@10958
	push	di	;@10959
	push	cs	;@1095A
	call	GET_DATE	;@1095B
	pop	di	;@1095E
	pop	es	;@1095F

; PUT_THREE_NUMBERS, PUT_TIME: three two-digit numbers (CH, CL, DH) with separators AL between;
; PUT_TIME puts DOS's time so.
PUT_THREE_NUMBERS:	push	cx	;@10960
	mov	cl, ch	;@10961
	call	PUT_DECIMAL_99	;@10963
	stosb	;@10966
	pop	cx	;@10967
	call	PUT_DECIMAL_99	;@10968
	stosb	;@1096B
	mov	cl, dh	;@1096C
	jmp	PUT_DECIMAL_99	;@1096E
PUT_TIME:	push	es	;@10971
	push	di	;@10972
	push	cs	;@10973
	call	GET_TIME	;@10974
	pop	di	;@10977
	pop	es	;@10978
	jmp	PUT_THREE_NUMBERS	;@10979

; PUT_PAGE_NUMBER: "section-page" ([LIST_SECTION_NUMBER], [LIST_PAGE_NUMBER]; the section only when not 0).
PUT_PAGE_NUMBER:	mov	cx, word ptr ds:[LIST_SECTION_NUMBER]	;@1097B
	jcxz	@@1	;@1097F
	call	PUT_DECIMAL	;@10981
	mov	al, 2Dh	;@10984
	stosb	;@10986
@@1:	mov	cx, word ptr ds:[LIST_PAGE_NUMBER]	;@10987
	jmp	PUT_DECIMAL	;@1098B

; LIST_LINE_OUT: write a listing line made by the routine SI, with the page heading first when a
; page starts, and a form feed when the page is full ([LIST_PAGE_LINES] lines of [LIST_PAGE_LENGTH]).
LIST_LINE_OUT:	cmp	byte ptr ds:[LIST_LINE_UNLISTED], 0	;@1098E
	jne	@@2	;@10993
	call	LIST_NEW_PAGE	;@10995
	push	si	;@10998
	call	si	;@10999
	pop	si	;@1099B
	inc	word ptr ds:[LIST_PAGE_LINES]	;@1099C
	mov	ax, word ptr ds:[LIST_PAGE_LINES]	;@109A0
	cmp	ax, word ptr ds:[LIST_PAGE_LENGTH]	;@109A3
	jb	@@1	;@109A7
	push	si	;@109A9
	call	LIST_FORM_FEED	;@109AA
	pop	si	;@109AD
@@1:	test	word ptr ds:[LISTING_FLAGS], 40h	;@109AE
	jne	@@2	;@109B4
	cmp	byte ptr ds:[LIST_LINE_CONTINUES], 0	;@109B6
	je	@@2	;@109BB
	mov	byte ptr ds:[LIST_LINE_CONTINUES], 0	;@109BD
	jmp	LIST_LINE_OUT	;@109C2
@@2:	ret	;@109C4

; LIST_SOURCE_LINE: write the current line's listing line (LIST_FIELDS_LINE through LIST_LINE_OUT,
; with continuation lines, unless %TRUNC, for fields that do not fit), then its error messages,
; each on its own line (LIST_ERROR_LINE; under %TRUNC only the first). Then clear the fields and
; LIST_LINE_UNLISTED for the next line.
LIST_SOURCE_LINE:	mov	ax, word ptr ds:[LIST_TEXT_FIELD]	;@109C5
	mov	word ptr ds:[LIST_TEXT_FIELD+2], ax	;@109C8
	mov	ax, word ptr ds:[LIST_ERROR_FIELD]	;@109CB
	mov	word ptr ds:[LIST_ERROR_FIELD+2], ax	;@109CE
	mov	ax, word ptr ds:[LIST_CODE_FIELD]	;@109D1
	push	cs	;@109D4
	call	HANDLE_ADDRESS	;@109D5
	mov	ax, bp	;@109D8
	add	ax, 6	;@109DA
	mov	word ptr es:[bp+TBUF_START], ax	;@109DD
	mov	si, offset LIST_FIELDS_LINE	;@109E1
	call	LIST_LINE_OUT	;@109E4
	mov	ax, word ptr ds:[LIST_ERROR_FIELD]	;@109E7
	push	cs	;@109EA
	call	HANDLE_ADDRESS	;@109EB
	cmp	word ptr es:[bp+TBUF_LENGTH], 0	;@109EE
	je	@@1	;@109F3
	mov	si, offset LIST_ERROR_LINE	;@109F5
	call	LIST_LINE_OUT	;@109F8
	mov	bx, LIST_ERROR_FIELD	;@109FB
	call	BUFFER_CLEAR	;@109FE
@@1:	mov	byte ptr ds:[LIST_LINE_UNLISTED], 0	;@10A01
	mov	bx, DEPTH_FIELD	;@10A06
	call	BUFFER_CLEAR	;@10A09
	mov	bx, LINUM_FIELD	;@10A0C
	call	BUFFER_CLEAR	;@10A0F
	mov	bx, PCNT_FIELD	;@10A12
	call	BUFFER_CLEAR	;@10A15
	mov	bx, LIST_CODE_FIELD	;@10A18
	call	BUFFER_CLEAR	;@10A1B
	mov	bx, LIST_TEXT_FIELD	;@10A1E
	call	BUFFER_CLEAR	;@10A21
	ret	;@10A24

; LIST_ERROR_LINE, LIST_FIELDS_LINE: the line routines LIST_SOURCE_LINE gives LIST_LINE_OUT.
; LIST_ERROR_LINE writes a line of the error message field, made as wide as the page.
; LIST_FIELDS_LINE writes a source line's listing line: the next listing line number
; (LIST_LINE_NUMBER), then the depth, line number and location fields right-aligned, the code
; bytes and the source text. (formerly LIST_HEADING_LINE).
LIST_ERROR_LINE:	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]	;@10A25
	mov	word ptr ds:[LIST_ERROR_FIELD+6], ax	;@10A28
	mov	cx, ax	;@10A2B
	add	cx, 3	;@10A2D
	call	LIST_ROOM	;@10A30
	mov	bx, LIST_ERROR_FIELD	;@10A33
	call	PUT_FIELD	;@10A36
	jmp	LIST_WRITE_LINE	;@10A39
LIST_FIELDS_LINE:	mov	ax, word ptr ds:[LINUM_FIELD]	;@10A3C
	mov	word ptr ds:[LINUM_FIELD+2], ax	;@10A3F
	mov	bx, LINUM_FIELD	;@10A42
	call	BUFFER_POINTER	;@10A45
	inc	word ptr ds:[LIST_LINE_NUMBER]	;@10A48
	mov	cx, word ptr ds:[LIST_LINE_NUMBER]	;@10A4C
	call	PUT_DECIMAL	;@10A50
	call	BUFFER_SET_LENGTH	;@10A53
	call	FIELDS_WIDTH_TEXT	;@10A56
	call	LIST_ROOM	;@10A59
	mov	bx, DEPTH_FIELD	;@10A5C
	call	PUT_FIELD_RIGHT	;@10A5F
	mov	bx, LINUM_FIELD	;@10A62
	call	PUT_FIELD_RIGHT	;@10A65
	mov	bx, PCNT_FIELD	;@10A68
	call	PUT_FIELD_RIGHT	;@10A6B
	mov	bx, LIST_CODE_FIELD	;@10A6E
	call	PUT_FIELD_PADDED	;@10A71
	mov	bx, LIST_TEXT_FIELD	;@10A74
	call	PUT_FIELD	;@10A77
	call	TRIM_BLANKS	;@10A7A
	jmp	LIST_WRITE_LINE	;@10A7D

; PUT_FIELD_PADDED, PUT_FIELD: the field BX's current text block into the listing line at ES:DI,
; at most the field's width, leaving DX = the columns left. A longer text is broken before a
; blank, "(", "[" or "+" or after a ",", and the line gets "+" in the field's last column; with no
; such place it is cut at the width, without the "+". Either way the rest is kept for a
; continuation line (LIST_LINE_CONTINUES). Text that fits moves the field on to its next non-empty
; block (BUFFER_NEXT_BLOCK). PUT_FIELD_PADDED then pads with blanks to the field's width plus its
; gap, unless the width is 0.
PUT_FIELD_PADDED:	call	PUT_FIELD	;@10A80
	cmp	word ptr [bx+LFLD_WIDTH], 0	;@10A83
	je	@@1	;@10A87
	mov	cx, dx	;@10A89
	add	cx, word ptr [bx+LFLD_GAP]	;@10A8B
	mov	al, 20h	;@10A8E
	rep stosb	;@10A90
@@1:	ret	;@10A92
PUT_FIELD:	mov	ax, word ptr [bx+LFLD_CURRENT]	;@10A93
	mov	dx, word ptr [bx+LFLD_WIDTH]	;@10A96
	and	ax, ax	;@10A99
	je	@@2	;@10A9B
	push	es	;@10A9D
	push	cs	;@10A9E
	call	HANDLE_ADDRESS	;@10A9F
	push	es	;@10AA2
	pop	ds	;@10AA3
	pop	es	;@10AA4
	and	dx, dx	;@10AA5
	je	@@2	;@10AA7
	mov	si, word ptr ds:[bp+TBUF_START]	;@10AA9
	mov	cx, word ptr ds:[bp+TBUF_LENGTH]	;@10AAD
	cmp	cx, dx	;@10AB1
	ja	@@3	;@10AB3
	sub	dx, cx	;@10AB5
	rep movsb	;@10AB7
@@1:	call	BUFFER_NEXT_BLOCK	;@10AB9
@@2:	push	ss	;@10ABC
	pop	ds	;@10ABD
	ret	;@10ABE
@@3:	mov	cx, dx	;@10ABF
	add	si, dx	;@10AC1
	dec	si	;@10AC3
	mov	al, byte ptr [si]	;@10AC4
	jmp	short @@5	;@10AC6
@@4:	dec	si	;@10AC8
	mov	al, byte ptr [si]	;@10AC9
	cmp	al, 2Ch	;@10ACB
	je	@@10	;@10ACD
@@5:	cmp	al, 20h	;@10ACF
	je	@@6	;@10AD1
	cmp	al, 28h	;@10AD3
	je	@@6	;@10AD5
	cmp	al, 5Bh	;@10AD7
	je	@@6	;@10AD9
	cmp	al, 2Bh	;@10ADB
	loopne	@@4	;@10ADD
	jcxz	@@11	;@10ADF
@@6:	mov	cx, si	;@10AE1
	mov	si, word ptr ds:[bp+TBUF_START]	;@10AE3
	sub	cx, si	;@10AE7
	je	@@11	;@10AE9
	sub	dx, cx	;@10AEB
	mov	ax, cx	;@10AED
	rep movsb	;@10AEF
	mov	cx, word ptr ds:[bp+TBUF_LENGTH]	;@10AF1
	sub	cx, ax	;@10AF5
@@7:	cmp	byte ptr [si], 20h	;@10AF7
	jne	@@8	;@10AFA
	inc	si	;@10AFC
	loop	@@7	;@10AFD
@@8:	sub	si, word ptr ds:[bp+TBUF_START]	;@10AFF
	add	word ptr ds:[bp+TBUF_START], si	;@10B03
	sub	word ptr ds:[bp+TBUF_LENGTH], si	;@10B07
	je	@@1	;@10B0B
	mov	cx, dx	;@10B0D
	jcxz	@@9	;@10B0F
	dec	cx	;@10B11
	mov	al, 20h	;@10B12
	rep stosb	;@10B14
	mov	al, 2Bh	;@10B16
	stosb	;@10B18
	xor	dx, dx	;@10B19
@@9:	push	ss	;@10B1B
	pop	ds	;@10B1C
	mov	byte ptr ds:[LIST_LINE_CONTINUES], 1	;@10B1D
	ret	;@10B22
@@10:	inc	si	;@10B23
	jmp	@@6	;@10B24
@@11:	mov	cx, dx	;@10B26
	rep movsb	;@10B28
	xor	dx, dx	;@10B2A
	jmp	@@8	;@10B2C

; PUT_FIELD_RIGHT: the text buffer of the field BX into the listing line (ES:DI), right-aligned
; (blanks first); a text longer than the field keeps its end, its first character shown replaced
; by "*"; then the field's gap ([BX+4]) of blanks. A field with no buffer gives only blanks (width
; and gap); a field of width 0 gives nothing, not even its gap. For the depth, line number and
; location fields.
PUT_FIELD_RIGHT:	call	@@2	;@10B2E
	cmp	word ptr [bx+LFLD_WIDTH], 0	;@10B31
	je	@@1	;@10B35
	mov	cx, dx	;@10B37
	add	cx, word ptr [bx+LFLD_GAP]	;@10B39
	mov	al, 20h	;@10B3C
	rep stosb	;@10B3E
@@1:	ret	;@10B40
@@2:	mov	ax, word ptr [bx+LFLD_CURRENT]	;@10B41
	mov	dx, word ptr [bx+LFLD_WIDTH]	;@10B44
	and	ax, ax	;@10B47
	je	@@4	;@10B49
	push	es	;@10B4B
	push	cs	;@10B4C
	call	HANDLE_ADDRESS	;@10B4D
	push	es	;@10B50
	pop	ds	;@10B51
	pop	es	;@10B52
	and	dx, dx	;@10B53
	je	@@4	;@10B55
	mov	si, word ptr ds:[bp+TBUF_START]	;@10B57
	mov	cx, word ptr ds:[bp+TBUF_LENGTH]	;@10B5B
	cmp	cx, dx	;@10B5F
	ja	@@5	;@10B61
	sub	dx, cx	;@10B63
	xchg	dx, cx	;@10B65
	mov	al, 20h	;@10B67
	rep stosb	;@10B69
	mov	cx, dx	;@10B6B
	rep movsb	;@10B6D
@@3:	xor	dx, dx	;@10B6F
	call	BUFFER_NEXT_BLOCK	;@10B71
@@4:	push	ss	;@10B74
	pop	ds	;@10B75
	ret	;@10B76
@@5:	sub	cx, dx	;@10B77
	add	si, cx	;@10B79
	mov	byte ptr [si], 2Ah	;@10B7B
	mov	cx, dx	;@10B7E
	rep movsb	;@10B80
	jmp	@@3	;@10B82

; BUFFER_NEXT_BLOCK: after the text block DS:BP of the field BX was listed, make the field's next
; non-empty block current ([BX+2], 0 when there is none). When there is one, set
; LIST_LINE_CONTINUES so it is listed on a continuation line. (formerly BUFFER_LAST_BLOCK).
BUFFER_NEXT_BLOCK:	mov	ax, word ptr ds:[bp+TBUF_NEXT]	;@10B84
	and	ax, ax	;@10B88
	je	@@1	;@10B8A
	push	es	;@10B8C
	push	cs	;@10B8D
	call	HANDLE_ADDRESS	;@10B8E
	push	es	;@10B91
	pop	ds	;@10B92
	pop	es	;@10B93
	cmp	word ptr ds:[bp+TBUF_LENGTH], 0	;@10B94
	je	BUFFER_NEXT_BLOCK	;@10B99
	mov	byte ptr ss:[LIST_LINE_CONTINUES], 1	;@10B9B
@@1:	mov	word ptr ss:[bx+LFLD_CURRENT], ax	;@10BA1
	ret	;@10BA5

; TRIM_BLANKS: back DI over the trailing blanks of the text before it.
TRIM_BLANKS:	mov	cx, di	;@10BA6
	jcxz	@@1	;@10BA8
	dec	di	;@10BAA
	std	;@10BAB
	mov	al, 20h	;@10BAC
	repe scasb	;@10BAE
	cld	;@10BB0
	inc	di	;@10BB1
	inc	di	;@10BB2
@@1:	ret	;@10BB3

; FIELDS_WIDTH_ALL: see the comment at FIELDS_WIDTH, below.
FIELDS_WIDTH_ALL:	call	FIELDS_WIDTH_TEXT	;@10BB4
	add	cx, word ptr ds:[XREF_FIELD_WIDTH]	;@10BB7
	ret	;@10BBB

; FIELDS_WIDTH_TEXT: see the comment at FIELDS_WIDTH, below.
FIELDS_WIDTH_TEXT:	call	FIELDS_WIDTH	;@10BBC
	add	cx, word ptr ds:[LIST_TEXT_FIELD+6]	;@10BBF
	add	cx, 3	;@10BC3
	ret	;@10BC6

; FIELDS_WIDTH, FIELDS_WIDTH_TEXT, FIELDS_WIDTH_ALL: CX = the width of a listing line's fields:
; FIELDS_WIDTH the depth, line number, location and code fields with all the gaps (the text
; field's included) but not the text field's width; FIELDS_WIDTH_TEXT that plus the text field and
; 3; FIELDS_WIDTH_ALL that plus the cross-reference column.
FIELDS_WIDTH:	mov	cx, word ptr ds:[DEPTH_FIELD_WIDTH]	;@10BC7
	add	cx, word ptr ds:[LINUM_FIELD+6]	;@10BCB
	add	cx, word ptr ds:[PCNT_FIELD_WIDTH]	;@10BCF
	add	cx, word ptr ds:[LIST_CODE_FIELD+6]	;@10BD3
	add	cx, word ptr ds:[DEPTH_FIELD_GAP]	;@10BD7
	add	cx, word ptr ds:[LINUM_FIELD+4]	;@10BDB
	add	cx, word ptr ds:[PCNT_FIELD_GAP]	;@10BDF
	add	cx, word ptr ds:[LIST_CODE_FIELD+4]	;@10BE3
	add	cx, word ptr ds:[LIST_TEXT_FIELD+4]	;@10BE7
	ret	;@10BEB

; LIST_LAYOUT: the title and subtitle fields get the page width (79 below 60 columns), the text
; field what the other fields and the gaps (FIELDS_WIDTH, the text field's gap included) leave of
; it, 23 at least (an unsigned compare: a negative remainder wraps and is kept).
LIST_LAYOUT:	call	FIELDS_WIDTH	;@10BEC
	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]	;@10BEF
	cmp	ax, 3Ch	;@10BF2
	jae	@@1	;@10BF5
	mov	ax, 4Fh	;@10BF7
@@1:	mov	word ptr ds:[TITLE_FIELD_WIDTH], ax	;@10BFA
	mov	word ptr ds:[SUBTITLE_FIELD_WIDTH], ax	;@10BFD
	sub	ax, cx	;@10C00
	cmp	ax, 17h	;@10C02
	ja	@@2	;@10C05
	mov	ax, 17h	;@10C07
@@2:	mov	word ptr ds:[LIST_TEXT_FIELD+6], ax	;@10C0A
	ret	;@10C0D

; LIST_TABLE_FIELDS: the symbol table's column layout (3C6h with cross-references, else 3D8h).
LIST_TABLE_FIELDS:	test	word ptr ds:[LISTING_FLAGS], 800h	;@10C0E
	je	@@1	;@10C14
	mov	si, LAYOUT_SYMTAB_XREF	;@10C16
	jmp	short @@2	;@10C19
@@1:	mov	si, LAYOUT_SYMTAB_PLAIN	;@10C1B
@@2:	xor	di, di	;@10C1E
@@3:	cmp	word ptr [si+SCOL_SHARE], -1	;@10C20
	je	@@6	;@10C24
	mov	bx, 64h	;@10C26
	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]	;@10C29
	mul	bx	;@10C2C
	div	word ptr [si+SCOL_SHARE]	;@10C2E
	xor	bx, bx	;@10C31
	mov	bl, byte ptr [si+SCOL_MAX]	;@10C33
	cmp	ax, bx	;@10C36
	ja	@@4	;@10C38
	mov	bl, byte ptr [si+SCOL_MIN]	;@10C3A
	cmp	ax, bx	;@10C3D
	ja	@@5	;@10C3F
@@4:	mov	ax, bx	;@10C41
@@5:	mov	bx, word ptr [si]	;@10C43
	mov	word ptr [bx+LFLD_WIDTH], ax	;@10C45
	add	di, ax	;@10C48
	add	si, 6	;@10C4A
	jmp	@@3	;@10C4D
@@6:	mov	cl, byte ptr [si+SCOL_MAX]	;@10C4F
	xor	ch, ch	;@10C52
	add	di, cx	;@10C54
	mov	ax, word ptr ds:[LIST_PAGE_WIDTH]	;@10C56
	sub	ax, di	;@10C59
	jb	@@7	;@10C5B
	mov	cl, byte ptr [si+SCOL_MIN]	;@10C5D
	cmp	ax, cx	;@10C60
	ja	@@8	;@10C62
@@7:	mov	ax, cx	;@10C64
@@8:	mov	bx, word ptr [si]	;@10C66
	mov	word ptr [bx+LFLD_WIDTH], ax	;@10C68
	ret	;@10C6B

; BUFFER_POINTER, BUFFER_ADVANCE: ES:DI = the write position of the text buffer BX; after
; writing, move it on to DI.
BUFFER_POINTER:	mov	ax, word ptr [bx+LFLD_CURRENT]	;@10C6C
	push	cs	;@10C6F
	call	HANDLE_ADDRESS	;@10C70
	mov	di, word ptr es:[bp+TBUF_START]	;@10C73
	ret	;@10C77

; BUFFER_SET_LENGTH: the text buffer ES now ends at DI.
BUFFER_SET_LENGTH:	sub	di, word ptr es:[bp+TBUF_START]	;@10C78
	mov	word ptr es:[bp+TBUF_LENGTH], di	;@10C7C
	ret	;@10C80
BUFFER_ADVANCE:	sub	di, word ptr es:[bp+TBUF_START]	;@10C81
	add	word ptr es:[bp+TBUF_LENGTH], di	;@10C85
	add	word ptr es:[bp+TBUF_START], di	;@10C89
	ret	;@10C8D

; BUFFER_CLEAR: empty the chain of text buffers BX.
BUFFER_CLEAR:	mov	ax, word ptr [bx]	;@10C8E
	mov	word ptr [bx+LFLD_CURRENT], ax	;@10C90
@@1:	push	cs	;@10C93
	call	HANDLE_ADDRESS	;@10C94
	mov	word ptr es:[bp+TBUF_LENGTH], 0	;@10C97
	mov	ax, bp	;@10C9D
	add	ax, 6	;@10C9F
	mov	word ptr es:[bp+TBUF_START], ax	;@10CA2
	mov	ax, word ptr es:[bp+TBUF_NEXT]	;@10CA6
	and	ax, ax	;@10CAA
	jne	@@1	;@10CAC
	ret	;@10CAE

; LIST_WRITE_LINE: end the listing line built at [LIST_LINE_START] (trailing blanks off, tabs for blanks
; when they line up) and keep it in the output buffer.
LIST_WRITE_LINE:	push	si	;@10CAF
	mov	si, word ptr ds:[LIST_LINE_START]	;@10CB0
	push	es	;@10CB4
	pop	ds	;@10CB5
	mov	cx, di	;@10CB6
	mov	di, si	;@10CB8
	sub	cx, si	;@10CBA
	xor	dx, dx	;@10CBC
	xor	bx, bx	;@10CBE
	jcxz	@@4	;@10CC0
@@1:	test	bl, 7	;@10CC2
	jne	@@2	;@10CC5
	and	dx, dx	;@10CC7
	je	@@2	;@10CC9
	mov	al, 9	;@10CCB
	stosb	;@10CCD
	xor	dx, dx	;@10CCE
@@2:	inc	bx	;@10CD0
	lodsb	;@10CD1
	cmp	al, 20h	;@10CD2
	je	@@3	;@10CD4
	push	cx	;@10CD6
	push	ax	;@10CD7
	mov	cx, dx	;@10CD8
	mov	al, 20h	;@10CDA
	rep stosb	;@10CDC
	pop	ax	;@10CDE
	pop	cx	;@10CDF
	xor	dx, dx	;@10CE0
	stosb	;@10CE2
	loop	@@1	;@10CE3
	jmp	short @@4	;@10CE5
@@3:	inc	dx	;@10CE7
	loop	@@1	;@10CE8
@@4:	pop	si	;@10CEA
	push	ss	;@10CEB
	pop	ds	;@10CEC
	mov	ax, 0A0Dh	;@10CED
	stosw	;@10CF0

; LIST_SET_OUT_POS: LIST_OUT_POS := DI, the new end of the text in the listing's output buffer
; (the end of LIST_WRITE_LINE; also after LIST_FORM_FEED's form feed). (formerly SET_TITLE_END).
LIST_SET_OUT_POS:	mov	word ptr ds:[LIST_OUT_POS], di	;@10CF1
	ret	;@10CF5

; LIST_ROOM, LIST_ROOM_FLUSH, LIST_FLUSH: ES:DI = where the next CX bytes go in the listing's
; output buffer (LIST_OUT_POS). When they do not fit, the buffered text is written to the file
; first, in whole 4 KB pieces when there is that much. LIST_ROOM counts 2 more for the CR LF and
; marks DI as the start of a new line (LIST_LINE_START). LIST_FLUSH writes the whole buffer. Fatal
; 7 on a write error.
LIST_ROOM:	add	cx, 2	;@10CF6
	call	LIST_ROOM_FLUSH	;@10CF9
	mov	word ptr ds:[LIST_LINE_START], di	;@10CFC
	ret	;@10D00
LIST_ROOM_FLUSH:	les	di, dword ptr ds:[LIST_OUT_POS]	;@10D01
	add	cx, di	;@10D05
	cmp	cx, word ptr ds:[LIST_BUFFER_BYTES]	;@10D07
	ja	@@1	;@10D0B
	ret	;@10D0D
@@1:	mov	ax, word ptr ds:[LIST_OUT_POS]	;@10D0E
	and	ax, 0F000h	;@10D11
	je	LIST_FLUSH	;@10D14
	mov	cx, ax	;@10D16
	mov	ax, word ptr ds:[LIST_OUT_POS+2]	;@10D18
	xor	dx, dx	;@10D1B
	mov	bx, word ptr ds:[LIST_FILE_HANDLE]	;@10D1D
	push	cx	;@10D21
	push	cs	;@10D22
	call	DOS_WRITE	;@10D23
	pop	si	;@10D26
	jb	@@2	;@10D27
	xor	di, di	;@10D29
	mov	cx, word ptr ds:[LIST_OUT_POS]	;@10D2B
	sub	cx, si	;@10D2F
	mov	ds, word ptr ds:[LIST_OUT_POS+2]	;@10D31
	push	ds	;@10D35
	pop	es	;@10D36
	shr	cx, 1	;@10D37
	rep movsw	;@10D39
	rcl	cx, 1	;@10D3B
	rep movsb	;@10D3D
	push	ss	;@10D3F
	pop	ds	;@10D40
	mov	word ptr ds:[LIST_OUT_POS], di	;@10D41
	ret	;@10D45
@@2:	jmp	FATAL_LIST_WRITE	;@10D46
LIST_FLUSH:	mov	cx, word ptr ds:[LIST_OUT_POS]	;@10D49
	mov	ax, word ptr ds:[LIST_OUT_POS+2]	;@10D4D
	xor	dx, dx	;@10D50
	mov	bx, word ptr ds:[LIST_FILE_HANDLE]	;@10D52
	push	cs	;@10D56
	call	DOS_WRITE	;@10D57
	jb	@@1	;@10D5A
	mov	es, word ptr ds:[LIST_OUT_POS+2]	;@10D5C
	xor	di, di	;@10D60
	mov	word ptr ds:[LIST_OUT_POS], di	;@10D62
	ret	;@10D66
@@1:	jmp	FATAL_LIST_WRITE	;@10D67

; PUT_DECIMAL, PUT_DIGIT, PUT_DECIMAL_99: CX in decimal at ES:DI, without leading zeros (or the
; two digits of a number to 99).
PUT_DECIMAL:	push	ax	;@10D6A
	push	si	;@10D6B
	mov	ah, 30h	;@10D6C
	mov	si, 2710h	;@10D6E
	call	PUT_DIGIT	;@10D71
	mov	si, 3E8h	;@10D74
	call	PUT_DIGIT	;@10D77
	mov	si, 64h	;@10D7A
	call	PUT_DIGIT	;@10D7D
	mov	si, 0Ah	;@10D80
	call	PUT_DIGIT	;@10D83
	mov	si, 1	;@10D86
	mov	ah, 0FFh	;@10D89
	call	PUT_DIGIT	;@10D8B
	pop	si	;@10D8E
	pop	ax	;@10D8F
	ret	;@10D90
PUT_DIGIT:	mov	al, 2Fh	;@10D91
@@1:	inc	al	;@10D93
	sub	cx, si	;@10D95
	jae	@@1	;@10D97
	add	cx, si	;@10D99
	cmp	al, ah	;@10D9B
	je	@@2	;@10D9D
	mov	ah, 0FFh	;@10D9F
	stosb	;@10DA1
@@2:	ret	;@10DA2
PUT_DECIMAL_99:	push	ax	;@10DA3
	push	si	;@10DA4
	mov	ah, 30h	;@10DA5
	cmp	cl, 63h	;@10DA7
	ja	@@1	;@10DAA
	mov	ch, 0	;@10DAC
	mov	ah, 0FFh	;@10DAE
	mov	si, 0Ah	;@10DB0
	call	PUT_DIGIT	;@10DB3
	mov	si, 1	;@10DB6
	call	PUT_DIGIT	;@10DB9
@@1:	pop	si	;@10DBC
	pop	ax	;@10DBD
	ret	;@10DBE

; PUT_HEX_NZ: see the comment at PUT_HEX, below.
PUT_HEX_NZ:	add	si, cx	;@10DBF
	dec	si	;@10DC1
	std	;@10DC2
@@1:	lodsb	;@10DC3
	or	al, al	;@10DC4
	loope	@@1	;@10DC6
	inc	cx	;@10DC8
	inc	si	;@10DC9
	jmp	short PUT_HEX_BYTE	;@10DCA

; PUT_HEX, PUT_HEX_NZ: the CX bytes at SI in hex, most significant first (PUT_HEX_NZ: without
; leading zero bytes).
PUT_HEX:	add	si, cx	;@10DCC
	dec	si	;@10DCE

; PUT_HEX_BACKWARD, PUT_HEX_BYTE: CX bytes as hex digits at ES:DI, from the byte at SI downward
; (the bytes of a number, most significant first). PUT_HEX_BACKWARD sets the direction flag, and
; PUT_HEX_BYTE is entered with it set already (PUT_HEX_NZ). The direction flag is clear on return.
PUT_HEX_BACKWARD:	std	;@10DCF
PUT_HEX_BYTE:	lodsb	;@10DD0
	cld	;@10DD1
	push	ax	;@10DD2
	shr	al, 1	;@10DD3
	shr	al, 1	;@10DD5
	shr	al, 1	;@10DD7
	shr	al, 1	;@10DD9
	call	@@1	;@10DDB
	pop	ax	;@10DDE
	call	@@1	;@10DDF
	loop	PUT_HEX_BACKWARD	;@10DE2
	ret	;@10DE4
@@1:	and	al, 0Fh	;@10DE5
	cmp	al, 0Ah	;@10DE7
	jae	@@2	;@10DE9
	add	al, 30h	;@10DEB
	stosb	;@10DED
	ret	;@10DEE
@@2:	add	al, 37h	;@10DEF
	stosb	;@10DF1
	ret	;@10DF2

; NEW_XREF_ENTRY, XREF_ADD: a cross-reference entry for the symbol BX (one paragraph from a pool
; of up to 100h paragraphs; ES:BP = it), holding the source, the source line and the listing
; line. XREF_ADD makes it the symbol's node in the name-ordered tree (XREF_TREE_ROOT), or appends
; it to the chain of the symbol's existing node. A use of a symbol marked by %NOCREF (node flag 2)
; is freed instead.
NEW_XREF_ENTRY:	cmp	word ptr ds:[XREF_POOL_LEFT], 0	;@10DF3
	jne	@@1	;@10DF8
	mov	ax, 1	;@10DFA
	mov	cx, 100h	;@10DFD
	push	cs	;@10E00
	call	ALLOC_BLOCK	;@10E01
	mov	word ptr ds:[XREF_POOL_NEXT], ax	;@10E04
	mov	word ptr ds:[XREF_POOL_LEFT], cx	;@10E07
@@1:	mov	ax, word ptr ds:[XREF_POOL_NEXT]	;@10E0B
	push	cs	;@10E0E
	call	HANDLE_ADDRESS	;@10E0F
	mov	ax, 1	;@10E12
	add	word ptr ds:[XREF_POOL_NEXT], ax	;@10E15
	sub	word ptr ds:[XREF_POOL_LEFT], ax	;@10E19
	xor	ax, ax	;@10E1D
	mov	di, bp	;@10E1F
	add	di, ax	;@10E21
	stosw	;@10E23
	stosw	;@10E24
	stosw	;@10E25
	stosw	;@10E26
	mov	word ptr es:[bp+XENT_SYMBOL], bx	;@10E27
	mov	ax, word ptr ds:[LIST_LINE_NUMBER]	;@10E2B
	mov	word ptr es:[bp+XENT_LIST_LINE], ax	;@10E2E
	mov	ax, word ptr ds:[LINE_SOURCE]	;@10E32
	mov	word ptr es:[bp+XENT_SOURCE], ax	;@10E35
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@10E39
	mov	word ptr es:[bp+XENT_LINE], ax	;@10E3C
	ret	;@10E40
XREF_ADD:	push	cs	;@10E41
	call	ADDRESS_HANDLE	;@10E42
	mov	bx, ax	;@10E45
	mov	cx, word ptr ds:[XREF_TREE_ROOT]	;@10E47
	jcxz	@@9	;@10E4B
@@1:	mov	dx, word ptr es:[bp+XENT_SYMBOL]	;@10E4D
	mov	si, word ptr es:[bp+XENT_FLAGS]	;@10E51
	push	es	;@10E55
	push	bp	;@10E56
	mov	ax, cx	;@10E57
	push	cs	;@10E59
	call	HANDLE_ADDRESS	;@10E5A
	mov	ax, word ptr es:[bp+XENT_SYMBOL]	;@10E5D
	cmp	ax, dx	;@10E61
	je	@@5	;@10E63
	push	es	;@10E65
	push	bp	;@10E66
	push	bx	;@10E67
	call	COMPARE_SYMBOL_NAMES	;@10E68
	pop	bx	;@10E6B
	pop	bp	;@10E6C
	pop	es	;@10E6D
	ja	@@3	;@10E6E
	mov	cx, word ptr es:[bp+XENT_AFTER]	;@10E70
	jcxz	@@2	;@10E74
	pop	bp	;@10E76
	pop	es	;@10E77
	jmp	@@1	;@10E78
@@2:	pop	ax	;@10E7A
	pop	ax	;@10E7B
	mov	word ptr es:[bp+XENT_AFTER], bx	;@10E7C
	ret	;@10E80
@@3:	mov	cx, word ptr es:[bp+XENT_BEFORE]	;@10E81
	jcxz	@@4	;@10E85
	pop	bp	;@10E87
	pop	es	;@10E88
	jmp	@@1	;@10E89
@@4:	pop	ax	;@10E8B
	pop	ax	;@10E8C
	mov	word ptr es:[bp+XENT_BEFORE], bx	;@10E8D
	ret	;@10E91
@@5:	pop	ax	;@10E92
	pop	ax	;@10E93
	test	byte ptr es:[bp+XENT_FLAGS], 2	;@10E94
	jne	@@8	;@10E99
	and	si, 2	;@10E9B
	or	word ptr es:[bp+XENT_FLAGS], si	;@10E9E
@@6:	mov	cx, word ptr es:[bp+XENT_NEXT]	;@10EA2
	jcxz	@@7	;@10EA6
	mov	ax, cx	;@10EA8
	push	cs	;@10EAA
	call	HANDLE_ADDRESS	;@10EAB
	jmp	@@6	;@10EAE
@@7:	mov	word ptr es:[bp+XENT_NEXT], bx	;@10EB0
	ret	;@10EB4
@@8:	test	si, 1	;@10EB5
	jne	@@6	;@10EB9
	mov	ax, bx	;@10EBB
	mov	dx, 1	;@10EBD
	push	cs	;@10EC0
	call	FREE_BLOCK	;@10EC1
	ret	;@10EC4
@@9:	mov	word ptr ds:[XREF_TREE_ROOT], bx	;@10EC5
	ret	;@10EC9

; COMPARE_SYMBOL_NAMES: the names of the symbols AX and DX compared (for sorting).
COMPARE_SYMBOL_NAMES:	push	cs	;@10ECA
	call	HANDLE_ADDRESS	;@10ECB
	call	far ptr FAR_SYMBOL_NAME	;@10ECE
	push	es	;@10ED3
	mov	si, di	;@10ED4
	mov	bx, cx	;@10ED6
	mov	ax, dx	;@10ED8
	push	cs	;@10EDA
	call	HANDLE_ADDRESS	;@10EDB
	call	far ptr FAR_SYMBOL_NAME	;@10EDE
	pop	ds	;@10EE3
	cmp	cx, bx	;@10EE4
	mov	bh, cl	;@10EE6
	jb	@@1	;@10EE8
	mov	cl, bl	;@10EEA
@@1:	repe cmpsb	;@10EEC
	je	@@2	;@10EEE
	push	ss	;@10EF0
	pop	ds	;@10EF1
	ret	;@10EF2
@@2:	cmp	bl, bh	;@10EF3
	push	ss	;@10EF5
	pop	ds	;@10EF6
	ret	;@10EF7

; NOTE_ALL_SYMBOL_NAMES: XREF_NOTE_NAME for every symbol (FOR_EACH_SYMBOL, with SI the near stub
; XREF_NOTE_NAME_NEAR in TASMX1 that calls it), so that every symbol is in the cross-reference tree
; before LIST_SYMBOLS takes them out in name order. (formerly FATAL_XREF_WRITE).
NOTE_ALL_SYMBOL_NAMES:	mov	si, offset XREF_NOTE_NAME_NEAR	;@10EF8
	call	far ptr FAR_FOR_EACH_SYMBOL	;@10EFB
	ret	;@10F00

; XREF_NOTE_NAME: put the symbol AX in the cross-reference tree, as a name-only entry (flag 4),
; when it has no node there yet (otherwise the entry is freed again). Not for .TYPE, undefined
; symbols, registers or names beginning with a digit. Called for every symbol before the symbol
; table is listed (NOTE_ALL_SYMBOL_NAMES), so the tree holds all of them in name order.
XREF_NOTE_NAME:	cmp	ax, word ptr ds:[KW_DOT_TYPE]	;@10F01
	je	@@2	;@10F05
	mov	bx, ax	;@10F07
	call	far ptr FAR_SYMBOL_KIND	;@10F09
	and	al, 3Fh	;@10F0E
	je	@@2	;@10F10
	test	al, 20h	;@10F12
	jne	@@1	;@10F14
	cmp	al, 0Bh	;@10F16
	je	@@2	;@10F18
	cmp	al, 7	;@10F1A
	je	@@2	;@10F1C
@@1:	call	NEW_XREF_ENTRY	;@10F1E
	mov	byte ptr es:[bp+XENT_FLAGS], 4	;@10F21
	call	@@3	;@10F26
@@2:	retf	;@10F29
@@3:	push	cs	;@10F2A
	call	ADDRESS_HANDLE	;@10F2B
	mov	bx, ax	;@10F2E
	mov	cx, word ptr ds:[XREF_TREE_ROOT]	;@10F30
	jcxz	@@9	;@10F34
@@4:	mov	dx, word ptr es:[bp+XENT_SYMBOL]	;@10F36
	push	es	;@10F3A
	push	bp	;@10F3B
	mov	ax, cx	;@10F3C
	push	cs	;@10F3E
	call	HANDLE_ADDRESS	;@10F3F
	mov	ax, word ptr es:[bp+XENT_SYMBOL]	;@10F42
	cmp	ax, dx	;@10F46
	je	@@8	;@10F48
	push	es	;@10F4A
	push	bp	;@10F4B
	push	bx	;@10F4C
	call	COMPARE_SYMBOL_NAMES	;@10F4D
	pop	bx	;@10F50
	pop	bp	;@10F51
	pop	es	;@10F52
	ja	@@6	;@10F53
	mov	cx, word ptr es:[bp+XENT_AFTER]	;@10F55
	jcxz	@@5	;@10F59
	pop	bp	;@10F5B
	pop	es	;@10F5C
	jmp	@@4	;@10F5D
@@5:	pop	ax	;@10F5F
	pop	ax	;@10F60
	mov	word ptr es:[bp+XENT_AFTER], bx	;@10F61
	ret	;@10F65
@@6:	mov	cx, word ptr es:[bp+XENT_BEFORE]	;@10F66
	jcxz	@@7	;@10F6A
	pop	bp	;@10F6C
	pop	es	;@10F6D
	jmp	@@4	;@10F6E
@@7:	pop	ax	;@10F70
	pop	ax	;@10F71
	mov	word ptr es:[bp+XENT_BEFORE], bx	;@10F72
	ret	;@10F76
@@8:	pop	ax	;@10F77
	pop	ax	;@10F78
	mov	ax, bx	;@10F79
	mov	dx, 1	;@10F7B
	push	cs	;@10F7E
	call	FREE_BLOCK	;@10F7F
	ret	;@10F82
@@9:	mov	word ptr ds:[XREF_TREE_ROOT], bx	;@10F83
	ret	;@10F87

; LIST_SYMBOLS: the symbol table. The symbols (all but .TYPE, undefined symbols, registers and
; names beginning with a digit) are put in the cross-reference tree (NOTE_ALL_SYMBOL_NAMES) and
; taken out in name order into the sorted list (SORTED_SYMBOLS). Each gets its line in the "Symbol
; Name" table (SYMTAB_SYMBOL_LINE, which leaves out symbols by %CREFREF and %CREFUREF, and kinds
; with their own tables). Then, through SYMTAB_SECTIONS, come the "Macro Name", "Structure Name",
; "Record Name" and "Groups & Segments" tables, each with its heading only when it has a symbol.
LIST_SYMBOLS:	call	NOTE_ALL_SYMBOL_NAMES	;@10F88
	call	HEADING_SYMBOLS	;@10F8B
	call	SYMTAB_START	;@10F8E
	call	@@11	;@10F91
	jcxz	@@2	;@10F94
	mov	word ptr ds:[SORTED_SYMBOLS], cx	;@10F96
	mov	word ptr ds:[SORTED_SYMBOLS_TAIL], cx	;@10F9A
	call	SYMTAB_SYMBOL_LINE	;@10F9E
@@1:	call	@@11	;@10FA1
	jcxz	@@2	;@10FA4
	mov	ax, word ptr ds:[SORTED_SYMBOLS_TAIL]	;@10FA6
	push	cs	;@10FA9
	call	HANDLE_ADDRESS	;@10FAA
	mov	word ptr es:[bp+XENT_SORTED], cx	;@10FAD
	mov	word ptr ds:[SORTED_SYMBOLS_TAIL], cx	;@10FB1
	call	SYMTAB_SYMBOL_LINE	;@10FB5
	jmp	@@1	;@10FB8
@@2:	mov	word ptr ds:[SYMTAB_SECTION_PTR], SYMTAB_SECTIONS	;@10FBA
@@3:	cmp	word ptr ds:[SYMTAB_SECTION_PTR], SEGMENT_ALIGN_NAMES	;@10FC0
	je	@@6	;@10FC6
	mov	cx, word ptr ds:[SORTED_SYMBOLS]	;@10FC8
	mov	byte ptr ds:[TABLE_HEADING_PENDING], 1	;@10FCC
@@4:	jcxz	@@10	;@10FD1
	mov	ax, cx	;@10FD3
	push	cs	;@10FD5
	call	HANDLE_ADDRESS	;@10FD6
	push	es	;@10FD9
	push	bp	;@10FDA
	mov	word ptr ds:[SYMTAB_ENTRY], cx	;@10FDB
	mov	word ptr ds:[SORTED_SYMBOLS_TAIL], cx	;@10FDF
	mov	ax, word ptr es:[bp+XENT_SYMBOL]	;@10FE3
	mov	word ptr ds:[SYMTAB_SYMBOL], ax	;@10FE7
	call	far ptr FAR_SYMBOL_KIND	;@10FEA
	mov	word ptr ds:[SYMTAB_SYMBOL_INFO], di	;@10FEF
	mov	byte ptr ds:[SYMTAB_SYMBOL_KIND], al	;@10FF3
	test	al, 20h	;@10FF6
	jne	@@5	;@10FF8
	mov	bx, word ptr ds:[SYMTAB_SECTION_PTR]	;@10FFA
	mov	ah, byte ptr [bx]	;@10FFE
	and	al, 1Fh	;@11000
	cmp	al, ah	;@11002
	je	@@8	;@11004
	cmp	ah, 6	;@11006
	je	@@7	;@11009
@@5:	pop	bp	;@1100B
	pop	es	;@1100C
	mov	cx, word ptr es:[bp+XENT_SORTED]	;@1100D
	jmp	@@4	;@11011
@@6:	ret	;@11013
@@7:	cmp	al, 5	;@11014
	jne	@@5	;@11016
@@8:	cmp	byte ptr ds:[TABLE_HEADING_PENDING], 0	;@11018
	je	@@9	;@1101D
	mov	byte ptr ds:[TABLE_HEADING_PENDING], 0	;@1101F
	mov	bx, word ptr ds:[SYMTAB_SECTION_PTR]	;@11024
	call	word ptr [bx+SSEC_HEADING]	;@11028
	call	SYMTAB_START	;@1102B
@@9:	mov	bx, word ptr ds:[SYMTAB_SECTION_PTR]	;@1102E
	call	word ptr [bx+SSEC_LINE]	;@11032
	jmp	@@5	;@11035
@@10:	add	word ptr ds:[SYMTAB_SECTION_PTR], 6	;@11037
	jmp	@@3	;@1103C
@@11:	mov	ax, word ptr ds:[XREF_TREE_PARENT]	;@1103E
	or	ax, ax	;@11041
	je	@@15	;@11043
	push	cs	;@11045
	call	HANDLE_ADDRESS	;@11046
	mov	cx, word ptr es:[bp+XENT_BEFORE]	;@11049
	jcxz	@@15	;@1104D
@@12:	mov	dx, es	;@1104F
	mov	di, bp	;@11051
	mov	ax, cx	;@11053
	push	cs	;@11055
	call	HANDLE_ADDRESS	;@11056
	mov	cx, word ptr es:[bp+XENT_BEFORE]	;@11059
	jcxz	@@13	;@1105D
	jmp	@@12	;@1105F
@@13:	mov	bx, word ptr es:[bp+XENT_AFTER]	;@11061
	push	cs	;@11065
	call	ADDRESS_HANDLE	;@11066
	mov	cx, ax	;@11069
	mov	es, dx	;@1106B
	mov	word ptr es:[di+XENT_BEFORE], bx	;@1106D
	mov	bp, di	;@11071
	push	cs	;@11073
	call	ADDRESS_HANDLE	;@11074
	mov	word ptr ds:[XREF_TREE_PARENT], ax	;@11077
@@14:	mov	word ptr ds:[SYMTAB_ENTRY], cx	;@1107A
	ret	;@1107E
@@15:	mov	cx, word ptr ds:[XREF_TREE_ROOT]	;@1107F
	jcxz	@@14	;@11083
	mov	ax, cx	;@11085
	push	cs	;@11087
	call	HANDLE_ADDRESS	;@11088
	mov	cx, word ptr es:[bp+XENT_BEFORE]	;@1108B
	or	cx, cx	;@1108F
	jne	@@12	;@11091
	mov	cx, ax	;@11093
	mov	ax, word ptr es:[bp+XENT_AFTER]	;@11095
	mov	word ptr ds:[XREF_TREE_ROOT], ax	;@11099
	mov	word ptr ds:[XREF_TREE_PARENT], ax	;@1109C
	jmp	@@14	;@1109F

; LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE: go on at SYMTAB_FINISH_LINE: a jump island placed after LIST_SYMBOLS.
LIST_SYMBOLS_TO_SYMTAB_FINISH_LINE:	jmp	SYMTAB_FINISH_LINE	;@110A1

; SYMTAB_STRUCTURE_LINE, SYMTAB_RECORD_LINE, SYMTAB_SEGMENT_LINE: the symbol table's lines for a
; structure, a record, and a segment or group (the table at 3E4h, SYMTAB_SECTIONS: kind, heading,
; writer).
SYMTAB_SEGMENT_LINE:	mov	al, byte ptr ds:[SYMTAB_SYMBOL_KIND]	;@110A4
	and	al, 1Fh	;@110A7
	cmp	al, 6	;@110A9
	je	@@16	;@110AB
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@110AD
	push	cs	;@110B0
	call	HANDLE_ADDRESS	;@110B1
	call	far ptr FAR_SEGMENT_FIELDS	;@110B4
	or	bx, bx	;@110B9
	jne	@@17	;@110BB
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@110BD
	push	cs	;@110C0
	call	HANDLE_ADDRESS	;@110C1
	call	@@24	;@110C4
	jmp	SYMTAB_FINISH_LINE	;@110C7
@@16:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@110CA
	mov	word ptr ds:[SYMTAB_GROUP], ax	;@110CD
	mov	bx, LIST_CODE_FIELD	;@110D0
	mov	si, TXT_GROUP	;@110D3
	call	PUT_HEADING	;@110D6
	call	SYMTAB_FINISH_LINE	;@110D9
	call	@@18	;@110DC
@@17:	ret	;@110DF
@@18:	mov	cx, word ptr ds:[SORTED_SYMBOLS]	;@110E0
@@19:	jcxz	@@23	;@110E4
	mov	ax, cx	;@110E6
	push	cs	;@110E8
	call	HANDLE_ADDRESS	;@110E9
	mov	word ptr ds:[SYMTAB_ENTRY], cx	;@110EC
	mov	ax, word ptr es:[bp+XENT_SYMBOL]	;@110F0
	mov	word ptr ds:[SYMTAB_SYMBOL], ax	;@110F4
	push	es	;@110F7
	push	bp	;@110F8
	call	far ptr FAR_SYMBOL_KIND	;@110F9
	pop	bp	;@110FE
	pop	es	;@110FF
	test	al, 20h	;@11100
	jne	@@20	;@11102
	and	al, 1Fh	;@11104
	cmp	al, 5	;@11106
	je	@@21	;@11108
@@20:	mov	cx, word ptr es:[bp+XENT_SORTED]	;@1110A
	jmp	@@19	;@1110E
@@21:	push	es	;@11110
	push	bp	;@11111
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@11112
	push	cs	;@11115
	call	HANDLE_ADDRESS	;@11116
	call	far ptr FAR_SEGMENT_FIELDS	;@11119
	cmp	bx, word ptr ds:[SYMTAB_GROUP]	;@1111E
	jne	@@22	;@11122
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@11124
	push	cs	;@11127
	call	HANDLE_ADDRESS	;@11128
	mov	ax, 2	;@1112B
	push	es	;@1112E
	push	bp	;@1112F
	call	SYMTAB_NAME	;@11130
	pop	bp	;@11133
	pop	es	;@11134
	call	@@24	;@11135
	call	SYMTAB_XREF_FIELD	;@11138
@@22:	pop	bp	;@1113B
	pop	es	;@1113C
	jmp	@@20	;@1113D
@@23:	ret	;@1113F
@@24:	call	far ptr FAR_SEGMENT_LOCATION	;@11140
	mov	word ptr ds:[LIST_VALUE], ax	;@11145
	mov	word ptr ds:[LIST_VALUE+2], dx	;@11148
	call	far ptr FAR_SEGMENT_FIELDS	;@1114C
	mov	word ptr ds:[SYMTAB_SEGMENT_ATTRS], cx	;@11151
	push	di	;@11155
	push	ax	;@11156
	mov	bx, LIST_CODE_FIELD	;@11157
	call	BUFFER_POINTER	;@1115A
	test	word ptr ds:[SYMTAB_SEGMENT_ATTRS], 2	;@1115D
	je	@@25	;@11163
	mov	si, TXT_BLANK	;@11165
	call	COPY_STRING	;@11168
	call	SYMTAB_HEX_VALUE	;@1116B
	mov	si, TXT_VIRT	;@1116E
	call	COPY_STRING	;@11171
	pop	cx	;@11174
	pop	ax	;@11175
	jcxz	@@28	;@11176
	call	COPY_NAME_TO_LINE	;@11178
	jmp	short @@28	;@1117B
@@25:	test	word ptr ds:[SYMTAB_SEGMENT_ATTRS], 1	;@1117D
	mov	si, TXT_16	;@11183
	je	@@26	;@11186
	mov	si, TXT_32	;@11188
@@26:	call	COPY_STRING	;@1118B
	call	SYMTAB_HEX_VALUE	;@1118E
	mov	cl, 4	;@11191
	mov	si, word ptr ds:[SYMTAB_SEGMENT_ATTRS]	;@11193
	and	si, 0E0h	;@11197
	push	si	;@1119B
	shr	si, cl	;@1119C
	add	si, SEGMENT_ALIGN_NAMES	;@1119E
	mov	si, word ptr [si]	;@111A2
	call	COPY_STRING	;@111A4
	pop	cx	;@111A7
	pop	ax	;@111A8
	jcxz	@@27	;@111A9
	mov	si, word ptr ds:[SYMTAB_SEGMENT_ATTRS]	;@111AB
	and	si, 1Ch	;@111AF
	shr	si, 1	;@111B2
	add	si, SEGMENT_COMBINE_TEXTS	;@111B4
	mov	si, word ptr [si]	;@111B8
	call	COPY_STRING	;@111BA
	pop	cx	;@111BD
	jcxz	@@28	;@111BE
	call	COPY_NAME_TO_LINE	;@111C0
	jmp	short @@28	;@111C3
@@27:	pop	si	;@111C5
	mov	word ptr ds:[LIST_VALUE], ax	;@111C6
	mov	word ptr ds:[LIST_VALUE+2], cx	;@111C9
	call	SYMTAB_HEX_VALUE	;@111CD
@@28:	jmp	BUFFER_SET_LENGTH	;@111D0

; SYMTAB_STRUCTURE_LINE: see the comment at SYMTAB_SEGMENT_LINE, above.
SYMTAB_STRUCTURE_LINE:	call	SYMTAB_FINISH_LINE	;@111D3
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@111D6
	push	cs	;@111D9
	call	HANDLE_ADDRESS	;@111DA
	mov	si, offset SYMTAB_VALUE_LINE_NEAR	;@111DD
	call	far ptr FAR_FOR_EACH_STRUC_MEMBER	;@111E0
	ret	;@111E5

; SYMTAB_VALUE_LINE: a structure member's line in the symbol table (for FAR_FOR_EACH_STRUC_MEMBER,
; through the stub SYMTAB_VALUE_LINE_NEAR). It writes the member ES's name indented one column, its type
; (BL), its offset DX:AX in hex and, for a Struct type, the name of the structure CX. Far.
SYMTAB_VALUE_LINE:	mov	word ptr ds:[LIST_VALUE], ax	;@111E6
	mov	word ptr ds:[LIST_VALUE+2], dx	;@111E9
	mov	byte ptr ds:[SYMTAB_SYMBOL_KIND], bl	;@111ED
	mov	word ptr ds:[SYMTAB_SYMBOL_INFO], cx	;@111F1
	mov	ax, 1	;@111F5
	call	SYMTAB_NAME	;@111F8
	mov	bx, LIST_CODE_FIELD	;@111FB
	call	BUFFER_POINTER	;@111FE
	call	SYMTAB_TYPE_NAME	;@11201
	call	SYMTAB_HEX_VALUE	;@11204
	call	SYMTAB_STRUC_NAME	;@11207
	call	BUFFER_ADVANCE	;@1120A
	call	SYMTAB_LINE_OUT	;@1120D
	retf	;@11210

; SYMTAB_RECORD_LINE: see the comment at SYMTAB_SEGMENT_LINE, above.
SYMTAB_RECORD_LINE:	call	SYMTAB_FINISH_LINE	;@11211
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@11214
	push	cs	;@11217
	call	HANDLE_ADDRESS	;@11218
	mov	si, offset SYMTAB_FIELD_LINE_NEAR	;@1121B
	call	far ptr FAR_FOR_EACH_RECORD_FIELD	;@1121E
	ret	;@11223

; SYMTAB_FIELD_LINE: a record field's line in the symbol table: its width and shift as hex.
SYMTAB_FIELD_LINE:	mov	word ptr ds:[LIST_VALUE], cx	;@11224
	mov	ax, 1	;@11228
	call	SYMTAB_NAME	;@1122B
	mov	bx, LIST_CODE_FIELD	;@1122E
	call	BUFFER_POINTER	;@11231
	mov	si, LIST_VALUE	;@11234
	mov	cx, 1	;@11237
	call	PUT_HEX	;@1123A
	mov	al, 20h	;@1123D
	mov	cx, 4	;@1123F
	rep stosb	;@11242
	mov	cx, 1	;@11244
	mov	si, LIST_VALUE+01h	;@11247
	call	PUT_HEX	;@1124A
	call	BUFFER_ADVANCE	;@1124D
	call	SYMTAB_LINE_OUT	;@11250
	retf	;@11253

; SYMTAB_SYMBOL_LINE: the "Symbol Name" table's line for the sorted list entry CX (ES:BP = it), for
; LIST_SYMBOLS. It writes no line under %CREFUREF (LISTING_FLAGS 100h) when the entry has a
; chained entry after it ([ES:BP+4]), nor under %CREFREF (200h) when it has none. For a label it
; writes its type, its segment, its location (or "---- Extern ") and a Struct type's name. For
; other kinds it writes the type and value columns through SYMTAB_VALUE_WRITERS, and writes no
; line for kinds without a writer (among them macros, structures, records, segments and groups,
; which have tables of their own, and structure members and record fields, listed under theirs).
; The line is then finished (SYMTAB_FINISH_LINE). (formerly XREF_WANTED).
SYMTAB_SYMBOL_LINE:	mov	ax, cx	;@11254
	push	cs	;@11256
	call	HANDLE_ADDRESS	;@11257
	mov	ax, word ptr ds:[LISTING_FLAGS]	;@1125A
	cmp	word ptr es:[bp+XENT_NEXT], 0	;@1125D
	je	@@1	;@11262
	test	ax, 100h	;@11264
	je	@@2	;@11267
	ret	;@11269
@@1:	test	ax, 200h	;@1126A
	jne	@@3	;@1126D
@@2:	mov	ax, word ptr es:[bp+XENT_SYMBOL]	;@1126F
	mov	word ptr ds:[SYMTAB_SYMBOL], ax	;@11273
	call	far ptr FAR_SYMBOL_KIND	;@11276
	mov	byte ptr ds:[SYMTAB_SYMBOL_KIND], al	;@1127B
	test	al, 20h	;@1127E
	jne	@@4	;@11280
	and	al, 1Fh	;@11282
	mov	ah, 0	;@11284
	mov	si, SYMTAB_VALUE_WRITERS	;@11286
	add	si, ax	;@11289
	add	si, ax	;@1128B
	mov	bx, LIST_CODE_FIELD	;@1128D
	call	BUFFER_POINTER	;@11290
	cmp	word ptr [si], 0	;@11293
	je	@@3	;@11296
	call	word ptr [si]	;@11298
	jmp	short SYMTAB_FINISH_LINE	;@1129A
@@3:	ret	;@1129C
@@4:	mov	word ptr ds:[SYMTAB_SYMBOL_INFO], di	;@1129D
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@112A1
	push	cs	;@112A4
	call	HANDLE_ADDRESS	;@112A5
	call	far ptr FAR_LABEL_LOCATION	;@112A8
	mov	word ptr ds:[LIST_VALUE], ax	;@112AD
	mov	word ptr ds:[LIST_VALUE+2], dx	;@112B0
	mov	word ptr ds:[SYMTAB_SYMBOL_SEGMENT], di	;@112B4
	mov	bx, LIST_CODE_FIELD	;@112B8
	call	BUFFER_POINTER	;@112BB
	call	SYMTAB_TYPE_NAME	;@112BE
	call	SYMTAB_SEGMENT	;@112C1
	test	byte ptr ds:[SYMTAB_SYMBOL_KIND], 10h	;@112C4
	je	@@5	;@112C9
	mov	si, TXT_EXTERN	;@112CB
	call	COPY_STRING	;@112CE
	jmp	short @@6	;@112D1
@@5:	call	SYMTAB_HEX_VALUE	;@112D3
@@6:	call	SYMTAB_STRUC_NAME	;@112D6
	call	BUFFER_ADVANCE	;@112D9

; SYMTAB_FINISH_LINE: finish a symbol-table line. It puts the name of the symbol SYMTAB_SYMBOL in
; the name column (SYMTAB_NAME_NO_INDENT) and, when the table has a cross-reference column
; (LISTING_FLAGS 800h), its cross-references there (SYMTAB_XREF_FIELD), then writes the line
; (SYMTAB_LINE_OUT).
SYMTAB_FINISH_LINE:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@112DC
	push	cs	;@112DF
	call	HANDLE_ADDRESS	;@112E0
	call	SYMTAB_NAME_NO_INDENT	;@112E3

; SYMTAB_XREF_FIELD: the line numbers of a symbol's cross-references, in the table's last column.
SYMTAB_XREF_FIELD:	test	word ptr ds:[LISTING_FLAGS], 800h	;@112E6
	je	@@4	;@112EC
	mov	bx, XREF_FIELD	;@112EE
	call	BUFFER_POINTER	;@112F1
@@1:	mov	ax, word ptr ds:[SYMTAB_ENTRY]	;@112F4
	or	ax, ax	;@112F7
	je	@@3	;@112F9
	mov	cx, di	;@112FB
	sub	cx, bp	;@112FD
	sub	cx, -2	;@112FF
	cmp	cx, word ptr [bx+LFLD_SIZE]	;@11302
	ja	@@3	;@11305
	push	es	;@11307
	push	bp	;@11308
	push	cs	;@11309
	call	HANDLE_ADDRESS	;@1130A
	mov	cx, word ptr es:[bp+XENT_LIST_LINE]	;@1130D
	mov	ax, word ptr es:[bp+XENT_NEXT]	;@11311
	mov	word ptr ds:[SYMTAB_ENTRY], ax	;@11315
	mov	al, byte ptr es:[bp+XENT_FLAGS]	;@11318
	pop	bp	;@1131C
	pop	es	;@1131D
	test	al, 4	;@1131E
	jne	@@3	;@11320
	test	al, 1	;@11322
	je	@@2	;@11324
	mov	al, 23h	;@11326
	stosb	;@11328
@@2:	inc	cx	;@11329
	call	PUT_DECIMAL	;@1132A
	mov	ax, 2020h	;@1132D
	stosw	;@11330
	jmp	@@1	;@11331
@@3:	call	BUFFER_SET_LENGTH	;@11333
@@4:	jmp	SYMTAB_LINE_OUT	;@11336

; SYMTAB_HEX_VALUE: the value at LIST_VALUE in hex (four or eight digits) and a blank.
SYMTAB_HEX_VALUE:	mov	si, LIST_VALUE	;@11339
	mov	cx, 2	;@1133C
	cmp	word ptr ds:[LIST_VALUE+2], 0	;@1133F
	je	@@1	;@11344
	add	cx, cx	;@11346
@@1:	call	PUT_HEX	;@11348
	mov	al, 20h	;@1134B
	stosb	;@1134D
	ret	;@1134E

; SYMTAB_TYPE_NAME: the name of a symbol's type ([SYMTAB_SYMBOL_KIND]), from the table at 438h.
SYMTAB_TYPE_NAME:	mov	al, byte ptr ds:[SYMTAB_SYMBOL_KIND]	;@1134F
	and	ax, 0Fh	;@11352
	mov	si, SYMTAB_TYPE_NAMES	;@11355
	add	si, ax	;@11358
	add	si, ax	;@1135A
	mov	si, word ptr [si]	;@1135C
	jmp	COPY_STRING	;@1135E

; SYMTAB_STRUC_NAME: after a label's or structure member's type, when that type is Struct (type
; code 0Ah), the name of its structure (SYMTAB_SYMBOL_INFO); nothing for other types. (formerly
; SYMTAB_FIELD_RECORD).
SYMTAB_STRUC_NAME:	mov	al, byte ptr ds:[SYMTAB_SYMBOL_KIND]	;@11361
	and	al, 0Fh	;@11364
	cmp	al, 0Ah	;@11366
	je	@@1	;@11368
	ret	;@1136A
@@1:	mov	cx, word ptr ds:[SYMTAB_SYMBOL_INFO]	;@1136B
	jmp	short COPY_NAME_TO_LINE	;@1136F

; SYMTAB_NAME_NO_INDENT: SYMTAB_NAME with no indent (AX = 0): the symbol ES's name at the start of
; the name column. (formerly SYMTAB_BLANK_NAME).
SYMTAB_NAME_NO_INDENT:	xor	ax, ax	;@11371

; SYMTAB_NAME: the symbol ES:BP's name in the symbol table's name column (LIST_TEXT_FIELD), after
; AX blanks of indent. When its stored name text (FAR_SYMBOL_NAME_TEXT) is at another address than
; its name (FAR_SYMBOL_NAME), that text follows in parentheses.
SYMTAB_NAME:	push	es	;@11373
	push	bp	;@11374
	push	ax	;@11375
	mov	bx, LIST_TEXT_FIELD	;@11376
	call	BUFFER_POINTER	;@11379
	pop	cx	;@1137C
	mov	al, 20h	;@1137D
	rep stosb	;@1137F
	mov	ax, es	;@11381
	pop	bp	;@11383
	pop	es	;@11384
	push	es	;@11385
	push	bp	;@11386
	push	ax	;@11387
	push	di	;@11388
	call	far ptr FAR_SYMBOL_NAME	;@11389
	mov	si, di	;@1138E
	push	es	;@11390
	pop	ds	;@11391
	pop	di	;@11392
	pop	es	;@11393
	mov	bx, si	;@11394
	mov	dx, ds	;@11396
	rep movsb	;@11398
	push	ss	;@1139A
	pop	ds	;@1139B
	pop	bp	;@1139C
	pop	ax	;@1139D
	push	di	;@1139E
	push	es	;@1139F
	mov	es, ax	;@113A0
	push	bx	;@113A2
	push	dx	;@113A3
	call	far ptr FAR_SYMBOL_NAME_TEXT	;@113A4
	pop	dx	;@113A9
	pop	bx	;@113AA
	mov	ax, es	;@113AB
	cmp	ax, dx	;@113AD
	jne	@@1	;@113AF
	cmp	di, bx	;@113B1
	jne	@@1	;@113B3
	pop	es	;@113B5
	pop	di	;@113B6
	jmp	short @@2	;@113B7
@@1:	mov	si, di	;@113B9
	mov	ds, ax	;@113BB
	pop	es	;@113BD
	pop	di	;@113BE
	mov	ax, 2820h	;@113BF
	stosw	;@113C2
	rep movsb	;@113C3
	mov	al, 29h	;@113C5
	stosb	;@113C7
	push	ss	;@113C8
	pop	ds	;@113C9
@@2:	mov	ax, word ptr ds:[LIST_TEXT_FIELD+2]	;@113CA
	push	cs	;@113CD
	call	HANDLE_ADDRESS	;@113CE
	jmp	BUFFER_SET_LENGTH	;@113D1

; COPY_NAME_TO_LINE: the name of the symbol CX copied to ES:DI (a listing line).
COPY_NAME_TO_LINE:	push	bx	;@113D4
	push	es	;@113D5
	push	bp	;@113D6
	push	di	;@113D7
	mov	ax, cx	;@113D8
	push	cs	;@113DA
	call	HANDLE_ADDRESS	;@113DB
	call	far ptr FAR_SYMBOL_NAME	;@113DE
	mov	si, di	;@113E3
	push	es	;@113E5
	pop	ds	;@113E6
	pop	di	;@113E7
	pop	bp	;@113E8
	pop	es	;@113E9
	rep movsb	;@113EA
	push	ss	;@113EC
	pop	ds	;@113ED
	pop	bx	;@113EE
	ret	;@113EF

; SYMTAB_SEGMENT: a symbol's segment and ":", or "----:" when it has none.
SYMTAB_SEGMENT:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@113F0
	mov	cx, word ptr ds:[SYMTAB_SYMBOL_SEGMENT]	;@113F3
	jcxz	@@2	;@113F7
	cmp	ax, cx	;@113F9
	je	@@2	;@113FB
	call	COPY_NAME_TO_LINE	;@113FD
@@1:	mov	al, 3Ah	;@11400
	stosb	;@11402
	ret	;@11403
@@2:	mov	si, TXT_DASHES	;@11404
	call	COPY_STRING	;@11407
	jmp	@@1	;@1140A

; SYMTAB_NEAR, SYMTAB_ALIAS, SYMTAB_TEXT, SYMTAB_EXTERN, SYMTAB_NUMBER, SYMTAB_NUMBER_2: the
; type and value columns of a symbol-table line, by the symbol's kind: "Near" and its address,
; "Alias" and its target, "Text" and the text macro's text, "Abs ---- Extern", "Number" and
; its value.
SYMTAB_NEAR:	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@1140C
	push	cs	;@1140F
	call	HANDLE_ADDRESS	;@11410
	call	far ptr FAR_LABEL_DEFINED_HERE	;@11413
	mov	word ptr ds:[LIST_VALUE], ax	;@11418
	mov	word ptr ds:[LIST_VALUE+2], dx	;@1141B
	mov	word ptr ds:[SYMTAB_SYMBOL_SEGMENT], di	;@1141F
	mov	bx, LIST_CODE_FIELD	;@11423
	call	BUFFER_POINTER	;@11426
	mov	si, TXT_NEAR	;@11429
	call	COPY_STRING	;@1142C
	call	SYMTAB_SEGMENT	;@1142F
	call	SYMTAB_HEX_VALUE	;@11432
	jmp	BUFFER_ADVANCE	;@11435
SYMTAB_ALIAS:	mov	si, TXT_ALIAS	;@11438
	call	COPY_STRING	;@1143B
	call	BUFFER_ADVANCE	;@1143E
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@11441
	push	cs	;@11444
	call	HANDLE_ADDRESS	;@11445
	call	far ptr FAR_ALIAS_TARGET	;@11448
	push	cs	;@1144D
	call	HANDLE_ADDRESS	;@1144E
	call	far ptr FAR_SYMBOL_NAME	;@11451
	mov	si, di	;@11456
	mov	dx, es	;@11458
	mov	bx, LIST_CODE_FIELD	;@1145A
	call	BUFFER_POINTER	;@1145D
	push	ds	;@11460
	mov	ds, dx	;@11461
	rep movsb	;@11463
	pop	ds	;@11465
	jmp	BUFFER_ADVANCE	;@11466
SYMTAB_TEXT:	mov	si, TXT_TEXT	;@11469
	call	COPY_STRING	;@1146C
	call	BUFFER_ADVANCE	;@1146F
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@11472
	push	cs	;@11475
	call	HANDLE_ADDRESS	;@11476
	call	far ptr FAR_TEXT_MACRO_VALUE	;@11479
	push	cs	;@1147E
	call	SMALL_HANDLE_ADDRESS	;@1147F
	mov	si, di	;@11482
	mov	dx, es	;@11484
	mov	bx, LIST_CODE_FIELD	;@11486
	call	BUFFER_POINTER	;@11489
	push	ds	;@1148C
	mov	ds, dx	;@1148D
	rep movsb	;@1148F
	pop	ds	;@11491
	mov	al, 20h	;@11492
	stosb	;@11494
	call	BUFFER_ADVANCE	;@11495
	ret	;@11498
SYMTAB_EXTERN:	mov	si, TXT_ABS	;@11499
	call	COPY_STRING	;@1149C
	mov	si, TXT_EXTERN	;@1149F
	call	COPY_STRING	;@114A2
	call	BUFFER_ADVANCE	;@114A5
	ret	;@114A8
SYMTAB_NUMBER:	mov	si, TXT_NUMBER	;@114A9
	call	COPY_STRING	;@114AC
	call	BUFFER_ADVANCE	;@114AF
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@114B2
	push	cs	;@114B5
	call	HANDLE_ADDRESS	;@114B6
	call	far ptr FAR_SYMBOL_CURRENT_VALUE	;@114B9
	je	@@3	;@114BE
	push	cs	;@114C0
	call	HANDLE_ADDRESS	;@114C1
	call	far ptr FAR_WRITE_OPERAND_TEXT	;@114C4
	call	far ptr FAR_RESET_OPERANDS	;@114C9
@@3:	ret	;@114CE
SYMTAB_NUMBER_2:	mov	si, TXT_NUMBER	;@114CF
	call	COPY_STRING	;@114D2
	call	BUFFER_ADVANCE	;@114D5
	mov	ax, word ptr ds:[SYMTAB_SYMBOL]	;@114D8
	push	cs	;@114DB
	call	HANDLE_ADDRESS	;@114DC
	call	far ptr FAR_LOAD_EQUATE_VALUE	;@114DF
	push	cs	;@114E4
	call	HANDLE_ADDRESS	;@114E5
	call	far ptr FAR_WRITE_OPERAND_TEXT	;@114E8
	call	far ptr FAR_RESET_OPERANDS	;@114ED
	ret	;@114F2

; PUT_HEADING: the heading text SI into the listing text buffer BX.
PUT_HEADING:	call	BUFFER_POINTER	;@114F3
	call	COPY_STRING	;@114F6
	jmp	BUFFER_SET_LENGTH	;@114F9

; HEADING_SYMBOLS, HEADING_CREF, HEADING_MACROS, HEADING_STRUCTURES, HEADING_RECORDS,
; HEADING_SEGMENTS: the column headings of each table of the listing's symbol table ("Symbol
; Name", "Macro Name", "Structure Name", "Record Name", "Groups & Segments"), each with the
; cross-reference column ("Cref (defined at #)").
HEADING_SYMBOLS:	mov	bx, LIST_TEXT_FIELD	;@114FC
	mov	si, TXT_SYMBOL_NAME	;@114FF
	call	PUT_HEADING	;@11502
	mov	bx, LIST_CODE_FIELD	;@11505
	mov	si, TXT_TYPE_VALUE	;@11508
	call	PUT_HEADING	;@1150B
HEADING_CREF:	mov	bx, XREF_FIELD	;@1150E
	mov	si, TXT_CREF_DEFINED_AT	;@11511
	call	PUT_HEADING	;@11514
	ret	;@11517
HEADING_MACROS:	mov	bx, LIST_TEXT_FIELD	;@11518
	mov	si, TXT_MACRO_NAME	;@1151B
	call	PUT_HEADING	;@1151E
	jmp	HEADING_CREF	;@11521
HEADING_STRUCTURES:	mov	bx, LIST_TEXT_FIELD	;@11523
	mov	si, TXT_STRUCTURE_NAME	;@11526
	call	PUT_HEADING	;@11529
	mov	bx, LIST_CODE_FIELD	;@1152C
	mov	si, TXT_TYPE_OFFSET	;@1152F
	call	PUT_HEADING	;@11532
	jmp	HEADING_CREF	;@11535
HEADING_RECORDS:	mov	bx, LIST_TEXT_FIELD	;@11537
	mov	si, TXT_RECORD_NAME	;@1153A
	call	PUT_HEADING	;@1153D
	mov	bx, LIST_CODE_FIELD	;@11540
	mov	si, TXT_WIDTH_SHIFT	;@11543
	call	PUT_HEADING	;@11546
	jmp	HEADING_CREF	;@11549
HEADING_SEGMENTS:	mov	bx, LIST_TEXT_FIELD	;@1154B
	mov	si, TXT_GROUPS_SEGMENTS	;@1154E
	call	PUT_HEADING	;@11551
	mov	bx, LIST_CODE_FIELD	;@11554
	mov	si, TXT_BIT_SIZE_ALIGN_COMBINE	;@11557
	call	PUT_HEADING	;@1155A
	jmp	HEADING_CREF	;@1155D

; SYMTAB_LINE_OUT: write the symbol-table line built in the text and code buffers.
SYMTAB_LINE_OUT:	mov	ax, word ptr ds:[LIST_CODE_FIELD]	;@1155F
	mov	word ptr ds:[LIST_CODE_FIELD+2], ax	;@11562
	push	cs	;@11565
	call	HANDLE_ADDRESS	;@11566
	mov	ax, bp	;@11569
	add	ax, 6	;@1156B
	mov	word ptr es:[bp+TBUF_START], ax	;@1156E
	mov	si, offset SYMTAB_WRITE_LINE	;@11572
	call	LIST_LINE_OUT	;@11575
	mov	bx, LIST_TEXT_FIELD	;@11578
	call	BUFFER_CLEAR	;@1157B
	mov	bx, LIST_CODE_FIELD	;@1157E
	call	BUFFER_CLEAR	;@11581
	mov	bx, XREF_FIELD	;@11584
	call	BUFFER_CLEAR	;@11587
	ret	;@1158A

; SYMTAB_WRITE_LINE, LIST_WRITE_FIELD_LINE: a symbol table line of three fields, or of one, written.
SYMTAB_WRITE_LINE:	call	FIELDS_WIDTH_ALL	;@1158B
	call	LIST_ROOM	;@1158E
	mov	bx, LIST_TEXT_FIELD	;@11591
	call	PUT_FIELD_PADDED	;@11594
	mov	bx, LIST_CODE_FIELD	;@11597
	call	PUT_FIELD_PADDED	;@1159A
	mov	bx, XREF_FIELD	;@1159D
	call	PUT_FIELD	;@115A0
	call	TRIM_BLANKS	;@115A3
	jmp	LIST_WRITE_LINE	;@115A6

; SYMTAB_START: start a table of the symbol table. It starts a new page unless six more lines fit,
; writing the page heading when a page starts. Then it writes a blank line, the table's column
; headings (the name, type and, with cross-references, cross-reference fields set by the HEADING_
; routines) and a blank line, and clears those fields.
SYMTAB_START:	mov	es, word ptr ds:[LIST_OUT_POS+2]	;@115A9
	cmp	byte ptr ds:[LIST_AT_PAGE_TOP], 1	;@115AD
	je	@@1	;@115B2
	mov	ax, word ptr ds:[LIST_PAGE_LINES]	;@115B4
	add	ax, 6	;@115B7
	cmp	ax, word ptr ds:[LIST_PAGE_LENGTH]	;@115BA
	jbe	@@1	;@115BE
	call	LIST_FORM_FEED	;@115C0
@@1:	call	LIST_NEW_PAGE	;@115C3
	xor	cx, cx	;@115C6
	call	LIST_ROOM	;@115C8
	call	LIST_WRITE_LINE	;@115CB
	call	FIELDS_WIDTH_TEXT	;@115CE
	call	LIST_ROOM	;@115D1
	mov	bx, LIST_TEXT_FIELD	;@115D4
	call	PUT_FIELD_PADDED	;@115D7
	mov	bx, LIST_CODE_FIELD	;@115DA
	call	PUT_FIELD_PADDED	;@115DD
	test	word ptr ds:[LISTING_FLAGS], 800h	;@115E0
	je	@@2	;@115E6
	mov	bx, XREF_FIELD	;@115E8
	call	PUT_FIELD_PADDED	;@115EB
@@2:	call	TRIM_BLANKS	;@115EE
	call	LIST_WRITE_LINE	;@115F1
	xor	cx, cx	;@115F4
	call	LIST_ROOM	;@115F6
	call	LIST_WRITE_LINE	;@115F9
	add	word ptr ds:[LIST_PAGE_LINES], 3	;@115FC
	mov	bx, XREF_FIELD	;@11601
	call	BUFFER_CLEAR	;@11604
	mov	bx, LIST_CODE_FIELD	;@11607
	call	BUFFER_CLEAR	;@1160A
	mov	bx, LIST_TEXT_FIELD	;@1160D
	call	BUFFER_CLEAR	;@11610
	ret	;@11613

; LIST_RECORDED_ERRORS: the recorded errors written to the listing (REPORT_ERRORS, each line
; through LIST_MESSAGE_LINE: its message, and under /z its source line first; past the most errors
; allowed, message 56h and then only the records marked 4000h).
LIST_RECORDED_ERRORS:	mov	byte ptr ds:[TABLE_HEADING_PENDING], 0	;@11614
	mov	si, offset LIST_MESSAGE_LINE	;@11619
	push	cs	;@1161C
	call	REPORT_ERRORS	;@1161D
	ret	;@11620
; LIST_MESSAGE_LINE: the message BX expanded on a line of its own in the listing.
LIST_MESSAGE_LINE	label	near
	mov	byte ptr ds:[TABLE_HEADING_PENDING], 1	;@11621
	mov	si, bx	;@11626
	mov	bx, LIST_TEXT_FIELD	;@11628
	call	BUFFER_POINTER	;@1162B
	push	es	;@1162E
	push	bp	;@1162F
	call	far ptr EXPAND_MESSAGE	;@11630
	pop	bp	;@11635
	pop	es	;@11636
	call	BUFFER_SET_LENGTH	;@11637
	mov	si, offset LIST_WRITE_FIELD_LINE	;@1163A
	call	LIST_LINE_OUT	;@1163D
	mov	bx, LIST_TEXT_FIELD	;@11640
	jmp	BUFFER_CLEAR	;@11643
LIST_WRITE_FIELD_LINE:	mov	cx, word ptr ds:[LIST_PAGE_WIDTH]	;@11646
	call	LIST_ROOM	;@1164A
	mov	bx, LIST_TEXT_FIELD	;@1164D
	call	PUT_FIELD	;@11650
	jmp	LIST_WRITE_LINE	;@11653

; XREF_WRITE_RECORDS: all the cross-reference file's records. It writes a type 0 record with the
; module name SI, a type 2 record for each source file (XREF_SOURCE_RECORD), a type 3 record for
; each symbol in the sorted list that has cross-reference entries (XREF_WRITE_ENTRIES, which skips
; name-only nodes) and a type 1 end record, then writes out the buffer (XREF_FLUSH_LAST).
; (formerly XREF_FILE_RECORD).
XREF_WRITE_RECORDS:	mov	ax, ds	;@11656
	mov	es, ax	;@11658
	mov	di, si	;@1165A
	mov	cx, 0FFFFh	;@1165C
	xor	al, al	;@1165F
	repne scasb	;@11661
	neg	cx	;@11663
	sub	cx, 2	;@11665
	mov	al, 0	;@11668
	call	XREF_BEGIN_RECORD	;@1166A
	mov	al, cl	;@1166D
	stosb	;@1166F
	rep movsb	;@11670
	call	XREF_END_RECORD	;@11672
	mov	word ptr ds:[XREF_SOURCE_NUMBER], 1	;@11675
	mov	si, offset XREF_SOURCE_RECORD	;@1167B
	mov	ax, cs	;@1167E
	push	cs	;@11680
	call	FOR_EACH_SOURCE_FILE	;@11681
	call	XREF_WRITE_ENTRIES	;@11684
	mov	al, 1	;@11687
	call	XREF_BEGIN_RECORD	;@11689
	call	XREF_END_RECORD	;@1168C
	call	XREF_FLUSH_LAST	;@1168F
	ret	;@11692
; XREF_SOURCE_RECORD: a source file's record in the cross-reference file (its number noted).
XREF_SOURCE_RECORD	label	near
	mov	ax, word ptr ds:[XREF_SOURCE_NUMBER]	;@11693
	push	cs	;@11696
	call	SET_SOURCE_INDEX	;@11697
	push	cs	;@1169A
	call	ADDRESS_HANDLE	;@1169B
	mov	dx, ax	;@1169E
	push	cs	;@116A0
	call	SOURCE_CONTEXT_NAME	;@116A1
	call	XREF_NAME_RECORD	;@116A4
	inc	word ptr ds:[XREF_SOURCE_NUMBER]	;@116A7
	retf	;@116AB
; XREF_WRITE_ENTRIES: every symbol's cross-reference entries written.
XREF_WRITE_ENTRIES	label	near
@@1:	mov	ax, word ptr ds:[SORTED_SYMBOLS]	;@116AC
@@2:	or	ax, ax	;@116AF
	je	@@3	;@116B1
	push	cs	;@116B3
	call	HANDLE_ADDRESS	;@116B4
	push	es	;@116B7
	push	bp	;@116B8
	call	@@4	;@116B9
	pop	bp	;@116BC
	pop	es	;@116BD
	mov	ax, word ptr es:[bp+XENT_SORTED]	;@116BE
	jmp	@@2	;@116C2
@@3:	ret	;@116C4
@@4:	mov	word ptr ds:[SYMTAB_ENTRY], ax	;@116C5
	test	byte ptr es:[bp+XENT_FLAGS], 4	;@116C8
	je	@@5	;@116CD
	ret	;@116CF
@@5:	push	word ptr es:[bp+XENT_SYMBOL]	;@116D0
	mov	al, 3	;@116D4
	call	XREF_BEGIN_RECORD	;@116D6
	pop	ax	;@116D9
	push	ax	;@116DA
	push	es	;@116DB
	push	di	;@116DC
	call	far ptr FAR_SYMBOL_KIND	;@116DD
	pop	di	;@116E2
	pop	es	;@116E3
	test	al, 80h	;@116E4
	jne	@@9	;@116E6
	test	al, 20h	;@116E8
	jne	@@7	;@116EA
	and	al, 1Fh	;@116EC
	cmp	al, 9	;@116EE
	je	@@8	;@116F0
@@6:	xor	al, al	;@116F2
	jmp	short @@10	;@116F4
@@7:	test	al, 10h	;@116F6
	je	@@6	;@116F8
@@8:	mov	al, 40h	;@116FA
	jmp	short @@10	;@116FC
@@9:	mov	al, 80h	;@116FE
@@10:	mov	byte ptr ds:[LIST_LINE_UNLISTED], al	;@11700
	stosb	;@11703
	mov	bx, es	;@11704
	mov	si, di	;@11706
	pop	ax	;@11708
	push	cs	;@11709
	call	HANDLE_ADDRESS	;@1170A
	call	far ptr FAR_SYMBOL_NAME_TEXT	;@1170D
	xchg	si, di	;@11712
	push	ds	;@11714
	push	es	;@11715
	pop	ds	;@11716
	mov	es, bx	;@11717
	mov	al, cl	;@11719
	stosb	;@1171B
	rep movsb	;@1171C
	pop	ds	;@1171E
@@11:	mov	cx, word ptr ds:[SYMTAB_ENTRY]	;@1171F
	jcxz	@@15	;@11723
	push	ds	;@11725
	push	es	;@11726
	mov	ax, cx	;@11727
	push	cs	;@11729
	call	HANDLE_ADDRESS	;@1172A
	push	es	;@1172D
	pop	ds	;@1172E
	pop	es	;@1172F
	xor	al, al	;@11730
	test	byte ptr ss:[LIST_LINE_UNLISTED], 40h	;@11732
	jne	@@12	;@11738
	mov	al, byte ptr ds:[bp+XENT_FLAGS]	;@1173A
	and	al, 1	;@1173E
@@12:	stosb	;@11740
	mov	ax, word ptr ds:[bp+XENT_LINE]	;@11741
	mov	bx, word ptr ds:[bp+XENT_LIST_LINE]	;@11745
	mov	dx, word ptr ds:[bp+XENT_SOURCE]	;@11749
	pop	ds	;@1174D
	push	di	;@1174E
	push	cs	;@1174F
	call	SOURCE_FILE_LINE	;@11750
	pop	di	;@11753
	xchg	ax, cx	;@11754
	mov	es, word ptr ds:[LIST_OUT_POS+2]	;@11755
	cmp	ax, 7Fh	;@11759
	ja	@@13	;@1175C
	stosb	;@1175E
	jmp	short @@14	;@1175F
@@13:	or	ah, 80h	;@11761
	xchg	ah, al	;@11764
	stosw	;@11766
@@14:	mov	ax, cx	;@11767
	inc	ax	;@11769
	stosw	;@1176A
	mov	ax, bx	;@1176B
	inc	ax	;@1176D
	stosw	;@1176E
	push	es	;@1176F
	mov	ax, word ptr ds:[SYMTAB_ENTRY]	;@11770
	push	cs	;@11773
	call	HANDLE_ADDRESS	;@11774
	mov	cx, word ptr es:[bp+XENT_NEXT]	;@11777
	mov	word ptr ds:[SYMTAB_ENTRY], cx	;@1177B
	pop	es	;@1177F
	jcxz	@@15	;@11780
	mov	ax, di	;@11782
	sub	ax, word ptr ds:[XREF_RECORD_START]	;@11784
	cmp	ax, 3FAh	;@11788
	jb	@@11	;@1178B
	call	XREF_END_RECORD	;@1178D
	mov	ax, word ptr ds:[SYMTAB_ENTRY]	;@11790
	push	cs	;@11793
	call	HANDLE_ADDRESS	;@11794
	jmp	@@5	;@11797
@@15:	call	XREF_END_RECORD	;@1179A
	ret	;@1179D

; XREF_END_RECORD, XREF_FLUSH, XREF_FLUSH_LAST, XREF_BEGIN_RECORD: the cross-reference file's
; records: one is closed with its length and started (type AL) in the buffer at [LIST_OUT_POS+2]; the
; buffer is written to the file when nearly full and at the end.
XREF_END_RECORD:	push	bx	;@1179E
	mov	bx, word ptr ds:[XREF_RECORD_START]	;@1179F
	mov	ax, di	;@117A3
	sub	ax, 3	;@117A5
	sub	ax, bx	;@117A8
	mov	word ptr es:[bx+XREC_LENGTH], ax	;@117AA
	pop	bx	;@117AE
	mov	ax, word ptr ds:[LIST_BUFFER_BYTES]	;@117AF
	sub	ax, 404h	;@117B2
	cmp	di, ax	;@117B5
	ja	XREF_FLUSH	;@117B7
	mov	word ptr ds:[XREF_RECORD_START], di	;@117B9
	ret	;@117BD
XREF_FLUSH:	push	bx	;@117BE
	push	si	;@117BF
	push	dx	;@117C0
	xor	dx, dx	;@117C1
	mov	cx, di	;@117C3
	sub	cx, dx	;@117C5
	mov	ax, es	;@117C7
	mov	bx, word ptr ds:[LIST_FILE_HANDLE]	;@117C9
	push	cs	;@117CD
	call	DOS_WRITE	;@117CE
	pop	dx	;@117D1
	pop	si	;@117D2
	pop	bx	;@117D3
	jae	@@1	;@117D4
	jmp	FATAL_XREF_FILE_WRITE	;@117D6
@@1:	mov	word ptr ds:[XREF_RECORD_START], 0	;@117D9
	ret	;@117DF
XREF_FLUSH_LAST:	mov	di, word ptr ds:[XREF_RECORD_START]	;@117E0
	mov	ax, di	;@117E4
	and	ax, ax	;@117E6
	je	@@1	;@117E8
	mov	es, word ptr ds:[LIST_OUT_POS+2]	;@117EA
	call	XREF_FLUSH	;@117EE
@@1:	ret	;@117F1

; XREF_NAME_RECORD: a cross-reference record of type 2 with the zero-ended name at DI.
XREF_NAME_RECORD:	mov	si, di	;@117F2
	mov	cx, 0FFFFh	;@117F4
	xor	al, al	;@117F7
	repne scasb	;@117F9
	neg	cx	;@117FB
	sub	cx, 2	;@117FD
	mov	al, 2	;@11800
	push	ds	;@11802
	push	es	;@11803
	call	XREF_BEGIN_RECORD	;@11804
	pop	ds	;@11807
	mov	al, cl	;@11808
	stosb	;@1180A
	rep movsb	;@1180B
	pop	ds	;@1180D
	jmp	XREF_END_RECORD	;@1180E
XREF_BEGIN_RECORD:	mov	es, word ptr ds:[LIST_OUT_POS+2]	;@11810
	mov	di, word ptr ds:[XREF_RECORD_START]	;@11814
	stosb	;@11818
	add	di, 2	;@11819
	ret	;@1181C

; SYMBOLS_INIT: clear the symbol tables' state before a source file is assembled (ASSEMBLE_INIT):
; the symbol and symbol data pools, the hash table, LEXER_FLAGS and the pointer type caches. It
; also keeps the significant name length (/mv) within 15..255 and sets SIGNIFICANT_NAME_END from
; it.
SYMBOLS_INIT:	xor	ax, ax	;@1181D
	mov	word ptr ds:[SYMBOL_POOL_LEFT], ax	;@1181F
	mov	word ptr ds:[SYMBOL_DATA_POOL_LEFT], ax	;@11822
	mov	word ptr ds:[HASH_TABLE_SEG], ax	;@11825
	mov	byte ptr ds:[LEXER_FLAGS], al	;@11828
	mov	bx, ax	;@1182B
	mov	cx, 0Ah	;@1182D
@@1:	mov	word ptr [bx+NEAR_PTR_TYPE_CACHE], ax	;@11830
	mov	word ptr [bx+FAR_PTR_TYPE_CACHE], ax	;@11834
	mov	word ptr [bx+NEAR32_PTR_TYPE_CACHE], ax	;@11838
	mov	word ptr [bx+FAR32_PTR_TYPE_CACHE], ax	;@1183C
	inc	bx	;@11840
	inc	bx	;@11841
	loop	@@1	;@11842
	mov	ax, word ptr ds:[SIGNIFICANT_LENGTH]	;@11844
	cmp	ax, 0Fh	;@11847
	jae	@@2	;@1184A
	mov	ax, 0Fh	;@1184C
@@2:	cmp	ax, 100h	;@1184F
	jb	@@3	;@11852
	mov	ax, 0FFh	;@11854
@@3:	mov	word ptr ds:[SIGNIFICANT_LENGTH], ax	;@11857
	add	ax, NAME_BUFFER	;@1185A
	mov	word ptr ds:[SIGNIFICANT_NAME_END], ax	;@1185D
	retf	;@11860

; FREE_HASH_TABLE: free the symbol hash table ([HASH_TABLE_SEG], [HASH_TABLE_PARAS] paragraphs).
FREE_HASH_TABLE:	mov	ax, word ptr ds:[HASH_TABLE_SEG]	;@11861
	and	ax, ax	;@11864
	je	@@1	;@11866
	mov	dx, word ptr ds:[HASH_TABLE_PARAS]	;@11868
	nosmart
	call	far ptr DOS_FREE_SEGMENT	;@1186C
	smart
@@1:	retf	;@11871

; ALLOC_HASH_TABLE: the symbol hash table made for the size from /kh (AX, kept between 1000 and
; 32767): the slot count is the power of two above AX's top bit (HASH_TABLE_SLOTS,
; HASH_SLOTS_LEFT), its byte-offset mask goes to [HASH_SLOT_MASK], and the table (slots/8
; paragraphs, HASH_TABLE_PARAS) is allocated by DOS_ALLOC_SEGMENT at HASH_TABLE_SEG and cleared
; (formerly SET_HASH_SIZE).
ALLOC_HASH_TABLE:	cmp	ax, 3E8h	;@11872
	jae	@@1	;@11875
	mov	ax, 3E8h	;@11877
@@1:	cmp	ax, 7FFFh	;@1187A
	jb	@@2	;@1187D
	mov	ax, 7FFFh	;@1187F
@@2:	mov	cl, 0FFh	;@11882
@@3:	inc	cl	;@11884
	shl	ax, 1	;@11886
	jae	@@3	;@11888
	mov	ax, 0FFFFh	;@1188A
	shr	ax, cl	;@1188D
	mov	word ptr ds:[HASH_SLOT_MASK], ax	;@1188F
	shl	word ptr ds:[HASH_SLOT_MASK], 1	;@11892
	inc	ax	;@11896
	mov	word ptr ds:[HASH_TABLE_SLOTS], ax	;@11897
	mov	word ptr ds:[HASH_SLOTS_LEFT], ax	;@1189A
	shr	ax, 1	;@1189D
	shr	ax, 1	;@1189F
	shr	ax, 1	;@118A1
	mov	word ptr ds:[HASH_TABLE_PARAS], ax	;@118A3
	nosmart
	call	far ptr DOS_ALLOC_SEGMENT	;@118A6
	smart
	mov	word ptr ds:[HASH_TABLE_SEG], ax	;@118AB
	mov	cx, word ptr ds:[HASH_TABLE_SLOTS]	;@118AE
	mov	es, word ptr ds:[HASH_TABLE_SEG]	;@118B2
	xor	ax, ax	;@118B6
	mov	bx, ax	;@118B8
@@4:	mov	word ptr es:[bx], ax	;@118BA
	inc	bx	;@118BD
	inc	bx	;@118BE
	loop	@@4	;@118BF
	retf	;@118C1

; RECLAIM_SYMBOL_POOLS: RECLAIM_MEMORY's step: the unused rest of the symbol data pool given back,
; or else the symbol block pool's (carry when neither has any left).
RECLAIM_SYMBOL_POOLS:	mov	dx, word ptr ds:[SYMBOL_DATA_POOL_LEFT]	;@118C2
	and	dx, dx	;@118C6
	je	@@1	;@118C8
	mov	word ptr ds:[SYMBOL_DATA_POOL_LEFT], 0	;@118CA
	mov	ax, word ptr ds:[SYMBOL_DATA_POOL_NEXT]	;@118D0
	nosmart
	call	far ptr FREE_BLOCK	;@118D3
	smart
	clc	;@118D8
	retf	;@118D9
@@1:	mov	dx, word ptr ds:[SYMBOL_POOL_LEFT]	;@118DA
	and	dx, dx	;@118DE
	je	@@2	;@118E0
	mov	word ptr ds:[SYMBOL_POOL_LEFT], 0	;@118E2
	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]	;@118E8
	nosmart
	call	far ptr FREE_BLOCK	;@118EB
	smart
	clc	;@118F0
	retf	;@118F1
@@2:	stc	;@118F2
	retf	;@118F3

; DOS_INIT: carry for DOS before 2.0; else the file handles DOS can still open counted (NUL opened
; up to 16 times, then closed) into [SPARE_FILE_HANDLES], and the country information (date format
; first) read into COUNTRY_INFO; from DOS 2.11 up (DOS 3 and later too) its date and time
; separators are then replaced by "/" and ":".
DOS_INIT:	push	ds	;@118F4
	pop	es	;@118F5
	mov	ah, 30h	;@118F6
	int	21h	;@118F8
	xchg	al, ah	;@118FA
	cmp	ax, 200h	;@118FC
	jb	@@5	;@118FF
	mov	di, COUNTRY_INFO	;@11901
	mov	si, di	;@11904
	xor	cx, cx	;@11906
@@1:	mov	dx, NUL_TEXT	;@11908
	mov	ax, 3D01h	;@1190B
	int	21h	;@1190E
	cld	;@11910
	jb	@@2	;@11911
	stosw	;@11913
	inc	cx	;@11914
	cmp	cx, 10h	;@11915
	jne	@@1	;@11918
@@2:	mov	word ptr ds:[SPARE_FILE_HANDLES], cx	;@1191A
	mov	dx, si	;@1191E
	jcxz	@@4	;@11920
@@3:	lodsw	;@11922
	mov	bx, ax	;@11923
	mov	ah, 3Eh	;@11925
	int	21h	;@11927
	cld	;@11929
	loop	@@3	;@1192A
@@4:	mov	di, dx	;@1192C
	mov	ax, 3800h	;@1192E
	int	21h	;@11931
	mov	ah, 30h	;@11933
	int	21h	;@11935
	xchg	al, ah	;@11937
	cld	;@11939
	cmp	ax, 20Bh	;@1193A
	cmc	;@1193D
	jae	@@5	;@1193E
	mov	byte ptr [di+CTRY_DATE_SEP], 2Fh	;@11940
	mov	byte ptr [di+CTRY_TIME_SEP], 3Ah	;@11944
	clc	;@11948
@@5:	retf	;@11949

; DOS_EXIT: end the program with the exit code AL.
DOS_EXIT:	mov	ah, 4Ch	;@1194A
	int	21h	;@1194C

; GET_SPARE_HANDLES: AX = [SPARE_FILE_HANDLES], the file handles DOS_INIT found DOS could still
; open: SOURCE_INIT's limit on open source files (less 2).
GET_SPARE_HANDLES:	mov	ax, word ptr ds:[SPARE_FILE_HANDLES]	;@1194E
	retf	;@11951

; FILE_GET_TIME: the date and time of the file BX (DOS 5700h).
FILE_GET_TIME:	mov	ax, 5700h	;@11952
	int	21h	;@11955
	cld	;@11957
	retf	;@11958

; GET_TIME: DOS's time (CH:CL:DH), AL the time separator.
GET_TIME:	mov	ah, 2Ch	;@11959
	int	21h	;@1195B
	cld	;@1195D
	mov	al, byte ptr ds:[COUNTRY_INFO+13]	;@1195E
	retf	;@11961

; GET_DATE: DOS's date as the country writes it: CH, CL, DH the three parts in the order of the
; country's date format (COUNTRY_INFO: 0 month, day, year; 1 day, month, year; 2 year, month,
; day), the year as two digits; AL the date separator.
GET_DATE:	mov	ah, 2Ah	;@11962
	int	21h	;@11964
	cld	;@11966
	sub	cx, 76Ch	;@11967
	cmp	cx, 64h	;@1196B
	jb	@@1	;@1196E
	sub	cx, 64h	;@11970
@@1:	mov	ch, cl	;@11973
	mov	cl, dh	;@11975
	mov	dh, dl	;@11977
	mov	ax, word ptr ds:[COUNTRY_INFO]	;@11979
	cmp	ax, 2	;@1197C
	je	@@3	;@1197F
	cmp	ax, 1	;@11981
	je	@@2	;@11984
	mov	dl, ch	;@11986
	mov	ch, cl	;@11988
	mov	cl, dh	;@1198A
	mov	dh, dl	;@1198C
	jmp	short @@3	;@1198E
@@2:	xchg	ch, dh	;@11990
@@3:	mov	al, byte ptr ds:[COUNTRY_INFO+11]	;@11992
	retf	;@11995

; DOS_OPEN, DOS_CREATE, DOS_CLOSE, DOS_READ, DOS_WRITE, DOS_SEEK, DOS_DELETE: the DOS file calls
; (handle in BX; DOS_OPEN and DOS_CREATE return the new handle in BX, DOS_CREATE with a normal
; attribute; DOS_READ and DOS_WRITE take the buffer at AX:DX, CX bytes; DOS_WRITE sets carry for a
; short write too).
DOS_OPEN:	mov	ah, 3Dh	;@11996
	int	21h	;@11998
	cld	;@1199A
	jb	@@1	;@1199B
	mov	bx, ax	;@1199D
@@1:	retf	;@1199F
DOS_CREATE:	xor	cx, cx	;@119A0
	mov	ah, 3Ch	;@119A2
	int	21h	;@119A4
	cld	;@119A6
	jb	@@1	;@119A7
	mov	bx, ax	;@119A9
@@1:	retf	;@119AB
DOS_CLOSE:	mov	ah, 3Eh	;@119AC
	int	21h	;@119AE
	cld	;@119B0
	retf	;@119B1
DOS_READ:	push	ds	;@119B2
	mov	ds, ax	;@119B3
	mov	ah, 3Fh	;@119B5
	int	21h	;@119B7
	cld	;@119B9
	pop	ds	;@119BA
	retf	;@119BB
DOS_WRITE:	push	ds	;@119BC
	mov	ds, ax	;@119BD
	mov	ah, 40h	;@119BF
	int	21h	;@119C1
	cld	;@119C3
	pop	ds	;@119C4
	jb	@@1	;@119C5
	cmp	ax, cx	;@119C7
@@1:	retf	;@119C9
DOS_SEEK:	mov	ah, 42h	;@119CA
	int	21h	;@119CC
	cld	;@119CE
	retf	;@119CF
DOS_DELETE:	mov	ah, 41h	;@119D0
	int	21h	;@119D2
	cld	;@119D4
	retf	;@119D5

; FIND_FIRST, FIND_NEXT: DOS's file search (the DTA at DI), the found name (DTA+1Eh, 14 bytes)
; copied down to the DTA's +17h (FIND_COMMON); carry when none.
FIND_FIRST:	push	di	;@119D6
	push	dx	;@119D7
	push	ds	;@119D8
	push	ss	;@119D9
	pop	ds	;@119DA
	mov	dx, di	;@119DB
	mov	ah, 1Ah	;@119DD
	int	21h	;@119DF
	pop	ds	;@119E1
	pop	dx	;@119E2
	mov	ah, 4Eh	;@119E3
	jmp	short FIND_COMMON	;@119E5
FIND_NEXT:	push	di	;@119E7
	mov	dx, di	;@119E8
	push	ss	;@119EA
	pop	ds	;@119EB
	mov	ah, 1Ah	;@119EC
	int	21h	;@119EE
	mov	ah, 4Fh	;@119F0
; FIND_COMMON: FIND_FIRST's and FIND_NEXT's end: INT 21h function AH (4Eh or 4Fh), then the found
; name (the DTA's +1Eh, 14 bytes) copied to the DTA's +17h; carry from DOS, DS = ES = SS.
FIND_COMMON:	int	21h	;@119F2
	cld	;@119F4
	pop	si	;@119F5
	mov	di, si	;@119F6
	push	ss	;@119F8
	pop	ds	;@119F9
	push	ds	;@119FA
	pop	es	;@119FB
	pushf	;@119FC
	add	di, 17h	;@119FD
	add	si, 1Eh	;@11A00
	mov	cx, 7	;@11A03
	rep movsw	;@11A06
	popf	;@11A08
	retf	;@11A09

; INCLUDE_PATHS_INIT: no include paths yet ([INCLUDE_PATH_HEAD], [INCLUDE_PATH_TAIL]).
INCLUDE_PATHS_INIT:	xor	ax, ax	;@11A0A
	mov	word ptr ds:[INCLUDE_PATH_HEAD], ax	;@11A0C
	mov	word ptr ds:[INCLUDE_PATH_TAIL], ax	;@11A0F
	retf	;@11A12

; ADD_INCLUDE_PATH: /i: add the directory at BX to the include path list.
ADD_INCLUDE_PATH:	mov	ax, 1	;@11A13
	mov	cx, ax	;@11A16
	nosmart
	call	far ptr ALLOC_BLOCK	;@11A18
	smart
	nosmart
	call	far ptr HANDLE_ADDRESS	;@11A1D
	smart
	mov	si, bx	;@11A22
	xor	cx, cx	;@11A24
@@1:	inc	cx	;@11A26
	inc	bx	;@11A27
	cmp	byte ptr [bx-1], 0	;@11A28
	jne	@@1	;@11A2C
	mov	word ptr es:[bp+INCP_LENGTH], cx	;@11A2E
	mov	ax, cx	;@11A32
	mov	dx, es	;@11A34
	nosmart
	call	far ptr ALLOC_HANDLE	;@11A36
	smart
	rep movsb	;@11A3B
	mov	es, dx	;@11A3D
	mov	word ptr es:[bp+INCP_NAME], ax	;@11A3F
	mov	cx, word ptr ds:[INCLUDE_PATH_TAIL]	;@11A43
	mov	word ptr es:[bp+INCP_PREV], cx	;@11A47
	mov	word ptr es:[bp+INCP_NEXT], 0	;@11A4B
	nosmart
	call	far ptr ADDRESS_HANDLE	;@11A51
	smart
	mov	dx, ax	;@11A56
	mov	word ptr ds:[INCLUDE_PATH_TAIL], dx	;@11A58
	jcxz	@@2	;@11A5C
	push	ds	;@11A5E
	mov	ax, cx	;@11A5F
	nosmart
	call	far ptr HANDLE_ADDRESS	;@11A61
	smart
	push	es	;@11A66
	pop	ds	;@11A67
	mov	word ptr ds:[bp+INCP_NEXT], dx	;@11A68
	pop	ds	;@11A6C
	retf	;@11A6D
@@2:	mov	word ptr ds:[INCLUDE_PATH_HEAD], dx	;@11A6E
	retf	;@11A72

; FIND_INCLUDE: find the include file named at BX (CX long) and return BX = 4E5Ah, the path to
; open: a name with a drive or directory (":", "\" or "/") is tried as given first, then its last
; part in each include directory (INCLUDE_PATH_HEAD, FIND_FIRST); a bare name is tried in the
; include directories only; when none is found 4E5Ah holds the name as given. Nothing is opened
; here.
FIND_INCLUDE:	push	bx	;@11A73
	push	cx	;@11A74
	push	ss	;@11A75
	pop	es	;@11A76
	mov	di, INCLUDE_PATH_TAIL+02h	;@11A77
	mov	si, bx	;@11A7A
	rep movsb	;@11A7C
	mov	byte ptr [di], 0	;@11A7E
	mov	bx, di	;@11A81
	mov	cx, word ptr ds:[INCLUDE_PATH_HEAD]	;@11A83
@@1:	cmp	bx, INCLUDE_PATH_TAIL+02h	;@11A87
	je	@@2	;@11A8B
	mov	al, byte ptr [bx-1]	;@11A8D
	cmp	al, 3Ah	;@11A90
	je	@@3	;@11A92
	cmp	al, 5Ch	;@11A94
	je	@@3	;@11A96
	cmp	al, 2Fh	;@11A98
	je	@@3	;@11A9A
	dec	bx	;@11A9C
	jmp	@@1	;@11A9D
@@2:	call	@@11	;@11A9F
	jmp	short @@5	;@11AA2
@@3:	call	@@11	;@11AA4
@@4:	push	cx	;@11AA7
	mov	dx, INCLUDE_PATH_TAIL+02h	;@11AA8
	mov	di, INCLUDE_PATH_TAIL+04Fh	;@11AAB
	xor	cx, cx	;@11AAE
	nosmart
	nosmart
	call	far ptr FIND_FIRST	;@11AB0
	smart
	smart
	pop	cx	;@11AB5
	jae	@@9	;@11AB6
@@5:	jcxz	@@10	;@11AB8
	mov	ax, cx	;@11ABA
	nosmart
	call	far ptr HANDLE_ADDRESS	;@11ABC
	smart
	mov	ax, word ptr es:[bp+INCP_NAME]	;@11AC1
	push	es	;@11AC5
	push	bp	;@11AC6
	nosmart
	call	far ptr SMALL_HANDLE_ADDRESS	;@11AC7
	smart
	mov	bx, INCLUDE_PATH_TAIL+02h	;@11ACC
@@6:	mov	al, byte ptr es:[di]	;@11ACF
	and	al, al	;@11AD2
	je	@@7	;@11AD4
	mov	byte ptr [bx], al	;@11AD6
	inc	bx	;@11AD8
	inc	di	;@11AD9
	jmp	@@6	;@11ADA
@@7:	mov	di, INCLUDE_PATH_TAIL+042h	;@11ADC
@@8:	mov	al, byte ptr [di]	;@11ADF
	mov	byte ptr [bx], al	;@11AE1
	inc	bx	;@11AE3
	inc	di	;@11AE4
	and	al, al	;@11AE5
	jne	@@8	;@11AE7
	pop	bp	;@11AE9
	pop	es	;@11AEA
	mov	cx, word ptr es:[bp+INCP_NEXT]	;@11AEB
	jmp	@@4	;@11AEF
@@9:	pop	ax	;@11AF1
	pop	ax	;@11AF2
	mov	bx, INCLUDE_PATH_TAIL+02h	;@11AF3
	retf	;@11AF6
@@10:	pop	cx	;@11AF7
	pop	si	;@11AF8
	push	ss	;@11AF9
	pop	es	;@11AFA
	mov	di, INCLUDE_PATH_TAIL+02h	;@11AFB
	mov	bx, di	;@11AFE
	rep movsb	;@11B00
	xor	al, al	;@11B02
	stosb	;@11B04
	retf	;@11B05
@@11:	mov	di, INCLUDE_PATH_TAIL+042h	;@11B06
@@12:	mov	al, byte ptr [bx]	;@11B09
	mov	byte ptr [di], al	;@11B0B
	inc	bx	;@11B0D
	inc	di	;@11B0E
	and	al, al	;@11B0F
	jne	@@12	;@11B11
	ret	;@11B13

; SOURCE_INIT: the source reader set up for an assembly (from ASSEMBLE_INIT, before the first
; pass): no source current, no source records, buffered or open files; OPEN_FILES_LEFT the spare
; DOS handles less 2; SOURCE_PARAS_LEFT a quarter of HEAP_FREE_SPACE (at most 1200h paragraphs);
; SOURCE_READ_SIZE the bytes read into a buffer at a time (from that, at most 0FF1h paragraphs,
; less the 6-byte header).
SOURCE_INIT:	xor	ax, ax	;@11B14
	mov	word ptr ds:[SOURCE_STATE], ax	;@11B16
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax	;@11B19
	mov	word ptr ds:[SOURCE_LIST_HEAD], ax	;@11B1C
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax	;@11B1F
	mov	word ptr ds:[SOURCE_POOL_LEFT], ax	;@11B22
	xor	ax, ax	;@11B25
	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], ax	;@11B27
	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], ax	;@11B2A
	xor	ax, ax	;@11B2D
	mov	word ptr ds:[OPEN_FILE_HEAD], ax	;@11B2F
	mov	word ptr ds:[OPEN_FILE_TAIL], ax	;@11B32
	push	cs	;@11B35
	call	GET_SPARE_HANDLES	;@11B36
	sub	ax, 2	;@11B39
	mov	word ptr ds:[OPEN_FILES_LEFT], ax	;@11B3C
	push	cs	;@11B3F
	call	HEAP_FREE_SPACE	;@11B40
	shr	ax, 1	;@11B43
	shr	ax, 1	;@11B45
	cmp	ax, 1200h	;@11B47
	jb	@@1	;@11B4A
	mov	ax, 1200h	;@11B4C
@@1:	mov	word ptr ds:[SOURCE_PARAS_LEFT], ax	;@11B4F
	cmp	ax, 0FF1h	;@11B52
	jb	@@2	;@11B55
	mov	ax, 0FF1h	;@11B57
@@2:	mov	cl, 4	;@11B5A
	shl	ax, cl	;@11B5C
	sub	ax, 6	;@11B5E
	mov	word ptr ds:[SOURCE_READ_SIZE], ax	;@11B61
	retf	;@11B64

; BEGIN_SOURCE_FILE: begin reading the source file named at BX, the main file or an INCLUDE
; (DIR_INCLUDE), at once: it becomes the current source (READ_SOURCE_SEGMENT), the source being
; read so far its parent, whose place is kept to return to (PARENT_SOURCE_PLACE); positioned at
; line 0. In a later pass the record the earlier pass made at this place (FIND_EARLIER_SOURCE:
; same parent and parent line) is used again; else a new record (kind 0) is made and the file's
; time given to FAR_NOTE_DEPENDENCY (fatal code 5 when the time cannot be read), whose result is
; kept at SRC_FILE_INDEX (XREF_SOURCE_RECORD later puts the file's number there). AX = its record
; (ADDRESS_HANDLE of ES:BP) (formerly OPEN_MAIN_SOURCE).
BEGIN_SOURCE_FILE:	call	FIND_EARLIER_SOURCE	;@11B65
	jb	@@1	;@11B68
	mov	word ptr ds:[READ_SOURCE_SEGMENT], cx	;@11B6A
	mov	word ptr ds:[SOURCE_LIST_TAIL], cx	;@11B6E
	xor	ax, ax	;@11B72
	mov	cx, ax	;@11B74
	mov	dx, ax	;@11B76
	call	SOURCE_SEEK_LINE	;@11B78
	jmp	short @@2	;@11B7B
@@1:	mov	di, bx	;@11B7D
	push	ds	;@11B7F
	pop	es	;@11B80
	xor	ax, ax	;@11B81
	mov	cx, 100h	;@11B83
	repne scasb	;@11B86
	neg	cx	;@11B88
	add	cx, 100h	;@11B8A
	mov	ax, cx	;@11B8E
	push	cs	;@11B90
	call	ALLOC_HANDLE	;@11B91
	mov	dx, cx	;@11B94
	mov	si, bx	;@11B96
	rep movsb	;@11B98
	mov	di, ax	;@11B9A
	mov	bp, 3	;@11B9C
	call	ALLOC_SOURCE_RECORD	;@11B9F
	xor	bl, bl	;@11BA2
	call	INIT_SOURCE_RECORD	;@11BA4
	mov	word ptr ds:[READ_SOURCE_SEGMENT], dx	;@11BA7
	xor	ax, ax	;@11BAB
	mov	cx, ax	;@11BAD
	mov	dx, ax	;@11BAF
	call	SOURCE_SEEK_LINE	;@11BB1
	mov	bx, word ptr es:[bp+SRC_HANDLE]	;@11BB4
	push	cs	;@11BB8
	call	FILE_GET_TIME	;@11BB9
	jb	@@3	;@11BBC
	mov	bx, cx	;@11BBE
	mov	ax, word ptr es:[bp+SRC_NAME]	;@11BC0
	mov	cl, byte ptr es:[bp+SRC_NAME_LENGTH]	;@11BC4
	dec	cl	;@11BC8
	push	es	;@11BCA
	push	bp	;@11BCB
	call	far ptr FAR_NOTE_DEPENDENCY	;@11BCC
	pop	bp	;@11BD1
	pop	es	;@11BD2
	mov	word ptr es:[bp+SRC_FILE_INDEX], ax	;@11BD3
@@2:	call	PARENT_SOURCE_PLACE	;@11BD7
	push	cs	;@11BDA
	call	ADDRESS_HANDLE	;@11BDB
	retf	;@11BDE
@@3:	mov	byte ptr ds:[FATAL_ERROR_CODE], 5	;@11BDF
	stc	;@11BE4
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@11BE5
	retf	;@11BE9

; PUSH_SOURCE: a text source (kind 1: a macro expansion or generated lines) named at ES:DI (CX
; bytes), made the next source (NEXT_SOURCE) to receive the lines QUEUE_TEXT_LINE queues and to
; become current at START_QUEUED_TEXT, the current one kept to return to; COND_DEPTH and
; COND_TRUE_LEVEL are saved in it (+16h, +17h) for END_MACRO_SOURCE. In a later pass the earlier
; pass's record is used again, its old text freed.
PUSH_SOURCE:	mov	bx, es	;@11BEA
	mov	si, cx	;@11BEC
	call	FIND_EARLIER_SOURCE	;@11BEE
	jb	@@1	;@11BF1
	mov	word ptr ds:[NEXT_SOURCE], cx	;@11BF3
	mov	word ptr ds:[SOURCE_LIST_TAIL], cx	;@11BF7
	call	FREE_SOURCE_BLOCKS	;@11BFB
	mov	byte ptr es:[bp+SRC_KIND], 1	;@11BFE
	mov	word ptr es:[bp+SRC_LINE], 0	;@11C03
	jmp	short @@2	;@11C09
@@1:	mov	ax, si	;@11C0B
	mov	cx, ax	;@11C0D
	mov	si, di	;@11C0F
	inc	ax	;@11C11
	mov	dx, ax	;@11C12
	push	cs	;@11C14
	call	ALLOC_HANDLE	;@11C15
	push	ds	;@11C18
	mov	ds, bx	;@11C19
	rep movsb	;@11C1B
	pop	ds	;@11C1D
	mov	byte ptr es:[di], 0	;@11C1E
	mov	di, ax	;@11C22
	mov	bp, 2	;@11C24
	call	ALLOC_SOURCE_RECORD	;@11C27
	mov	bl, 1	;@11C2A
	call	INIT_SOURCE_RECORD	;@11C2C
	mov	word ptr ds:[NEXT_SOURCE], dx	;@11C2F
@@2:	call	TEXT_QUEUE_RESET	;@11C33
	call	PARENT_SOURCE_PLACE	;@11C36
	mov	al, byte ptr ds:[COND_DEPTH]	;@11C39
	mov	byte ptr es:[bp+SRC_FILE_INDEX], al	;@11C3C
	mov	al, byte ptr ds:[COND_TRUE_LEVEL]	;@11C40
	mov	byte ptr es:[bp+SRC_FILE_INDEX_HIGH], al	;@11C43
	retf	;@11C47

; QUEUE_TEXT_LINE: append the line at BX (ended by a carriage return, kept, with a line feed added
; after it) to the text of the source PUSH_SOURCE made (NEXT_SOURCE), in its chain of text blocks
; (a new block from TEXT_QUEUE_BLOCK, about 800h bytes or less, when the current one is full); the
; lines are assembled after START_QUEUED_TEXT.
QUEUE_TEXT_LINE:	mov	cx, 0FFFFh	;@11C48
	mov	di, bx	;@11C4B
	mov	al, 0Dh	;@11C4D
	push	ds	;@11C4F
	pop	es	;@11C50
	repne scasb	;@11C51
	neg	cx	;@11C53
	mov	si, bx	;@11C55
@@1:	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]	;@11C57
	and	ax, ax	;@11C5A
	je	@@2	;@11C5C
	push	cs	;@11C5E
	call	HANDLE_ADDRESS	;@11C5F
	mov	di, word ptr es:[bp+TBLK_END]	;@11C62
	mov	ax, word ptr es:[bp+TBLK_SIZE]	;@11C66
	sub	ax, di	;@11C6A
	add	di, bp	;@11C6C
	cmp	ax, cx	;@11C6E
	jae	@@3	;@11C70
	sub	cx, ax	;@11C72
	add	word ptr es:[bp+TBLK_END], ax	;@11C74
	push	cx	;@11C78
	mov	cx, ax	;@11C79
	shr	cx, 1	;@11C7B
	rep movsw	;@11C7D
	rcl	cx, 1	;@11C7F
	rep movsb	;@11C81
	pop	cx	;@11C83
	push	cx	;@11C84
	push	si	;@11C85
	call	TEXT_QUEUE_CLOSE	;@11C86
	pop	si	;@11C89
	pop	cx	;@11C8A
@@2:	push	cx	;@11C8B
	push	si	;@11C8C
	mov	ax, 800h	;@11C8D
	call	TEXT_QUEUE_BLOCK	;@11C90
	pop	si	;@11C93
	pop	cx	;@11C94
	jmp	@@1	;@11C95
@@3:	add	word ptr es:[bp+TBLK_END], cx	;@11C97
	dec	cx	;@11C9B
	shr	cx, 1	;@11C9C
	rep movsw	;@11C9E
	rcl	cx, 1	;@11CA0
	rep movsb	;@11CA2
	mov	al, 0Ah	;@11CA4
	stosb	;@11CA6
	retf	;@11CA7

; START_QUEUED_TEXT: begin assembling the queued lines.
START_QUEUED_TEXT:	mov	ax, word ptr ds:[NEXT_SOURCE]	;@11CA8
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax	;@11CAB
	push	cs	;@11CAE
	call	HANDLE_ADDRESS	;@11CAF
	push	es	;@11CB2
	push	bp	;@11CB3
	call	TEXT_QUEUE_TRIM	;@11CB4
	pop	bp	;@11CB7
	pop	es	;@11CB8
	call	SOURCE_RESET_BUFFER	;@11CB9
	retf	;@11CBC

; END_MACRO_SOURCE: EXITM: the current text source (a macro expansion) ended: the conditional
; state saved by PUSH_SOURCE restored (COND_DEPTH, COND_TRUE_LEVEL), its blocks freed and its
; parent made current; in a file, error 28h "Can't use this outside macro".
END_MACRO_SOURCE:	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]	;@11CBD
	push	cs	;@11CC0
	call	HANDLE_ADDRESS	;@11CC1
	test	byte ptr es:[bp+SRC_KIND], 1	;@11CC4
	je	@@1	;@11CC9
	mov	al, byte ptr es:[bp+SRC_FILE_INDEX]	;@11CCB
	mov	byte ptr ds:[COND_DEPTH], al	;@11CCF
	mov	al, byte ptr es:[bp+SRC_FILE_INDEX_HIGH]	;@11CD2
	mov	byte ptr ds:[COND_TRUE_LEVEL], al	;@11CD6
	call	FREE_SOURCE_BLOCKS	;@11CD9
	mov	cx, word ptr es:[bp+SRC_PARENT]	;@11CDC
	mov	word ptr ds:[READ_SOURCE_SEGMENT], cx	;@11CE0
	retf	;@11CE4
@@1:	mov	cx, 28h	;@11CE5
	jmp	ERROR_REPORT_FAR	;@11CE8

; RECLAIM_SOURCE_BLOCK: RECLAIM_MEMORY's step: the oldest buffered source's buffer given back (not
; the one being read unless its block is over 20h); carry when there is none.
RECLAIM_SOURCE_BLOCK:	mov	cx, word ptr ds:[BUFFERED_SOURCE_HEAD]	;@11CEB
	jcxz	@@3	;@11CEF
	mov	ax, cx	;@11CF1
	push	cs	;@11CF3
	call	HANDLE_ADDRESS	;@11CF4
	cmp	cx, word ptr ds:[READ_SOURCE_SEGMENT]	;@11CF7
	je	@@2	;@11CFB
@@1:	call	RELEASE_SOURCE_BUFFER	;@11CFD
	clc	;@11D00
	retf	;@11D01
@@2:	push	es	;@11D02
	push	bp	;@11D03
	mov	ax, word ptr es:[bp+SRC_BLOCKS]	;@11D04
	push	cs	;@11D08
	call	HANDLE_ADDRESS	;@11D09
	cmp	word ptr es:[bp+TBLK_SIZE], 20h	;@11D0C
	pop	bp	;@11D11
	pop	es	;@11D12
	ja	@@1	;@11D13
@@3:	stc	;@11D15
	retf	;@11D16

; RECLAIM_SOURCE_POOL: RECLAIM_MEMORY's step: the unused rest of the source record pool
; (SOURCE_POOL_SEG, SOURCE_POOL_LEFT paragraphs) freed; carry when none is left (formerly
; RECLAIM_SOURCE_BUFFER).
RECLAIM_SOURCE_POOL:	mov	dx, word ptr ds:[SOURCE_POOL_LEFT]	;@11D17
	and	dx, dx	;@11D1B
	je	@@1	;@11D1D
	mov	word ptr ds:[SOURCE_POOL_LEFT], 0	;@11D1F
	mov	ax, word ptr ds:[SOURCE_POOL_SEG]	;@11D25
	push	cs	;@11D28
	call	FREE_BLOCK	;@11D29
	clc	;@11D2C
	retf	;@11D2D
@@1:	stc	;@11D2E
	retf	;@11D2F

; CLOSE_ALL_SOURCES: every open source file closed (CLOSE_LRU_FILE until none is left), then every
; source record's text blocks freed (FREE_SOURCE_BLOCKS over SOURCE_LIST_HEAD).
CLOSE_ALL_SOURCES:	cmp	word ptr ds:[OPEN_FILE_HEAD], 0	;@11D30
	je	@@1	;@11D35
	call	CLOSE_LRU_FILE	;@11D37
	jmp	CLOSE_ALL_SOURCES	;@11D3A
@@1:	mov	cx, word ptr ds:[SOURCE_LIST_HEAD]	;@11D3C
@@2:	jcxz	@@3	;@11D40
	mov	ax, cx	;@11D42
	push	cs	;@11D44
	call	HANDLE_ADDRESS	;@11D45
	call	FREE_SOURCE_BLOCKS	;@11D48
	mov	cx, word ptr es:[bp+SRC_NEXT]	;@11D4B
	jmp	@@2	;@11D4F
@@3:	retf	;@11D51

; FAR_READ_CURRENT_LINE: the current source's next line read (READ_LINE, again while it asks).
FAR_READ_CURRENT_LINE:	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]	;@11D52
	push	cs	;@11D55
	call	HANDLE_ADDRESS	;@11D56
	mov	ax, word ptr es:[bp+SRC_LINE]	;@11D59
	call	READ_LINE	;@11D5D
	jb	FAR_READ_CURRENT_LINE	;@11D60
	retf	;@11D62

; FAR_READ_SOURCE_LINE: the current source's place noted ([LINE_SOURCE], [SOURCE_LINE_NUMBER]) and its next line read.
FAR_READ_SOURCE_LINE:	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]	;@11D63
	push	bx	;@11D66
	mov	bx, ax	;@11D67
	rol	bx, 4	;@11D69
	mov	bp, bx	;@11D6C
	and	bp, -10h	;@11D6E
	and	bx, 0Fh	;@11D71
	shl	bx, 1	;@11D74
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]	;@11D76
	pop	bx	;@11D7B
	mov	word ptr ds:[LINE_SOURCE], ax	;@11D7C
	mov	ax, word ptr es:[bp+SRC_LINE]	;@11D7F
	mov	word ptr ds:[SOURCE_LINE_NUMBER], ax	;@11D83
	call	READ_LINE	;@11D86
	jb	FAR_READ_SOURCE_LINE	;@11D89
	retf	;@11D8B

; FAR_SOURCE_DEPTH: a far entry for SOURCE_DEPTH on the current source.
FAR_SOURCE_DEPTH:	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]	;@11D8C
	push	cs	;@11D8F
	call	HANDLE_ADDRESS	;@11D90
	call	SOURCE_DEPTH	;@11D93
	retf	;@11D96

; SET_SOURCE_INDEX: the source ES:BP's file number (+16h) := AX.
SET_SOURCE_INDEX:	mov	word ptr es:[bp+SRC_FILE_INDEX], ax	;@11D97
	retf	;@11D9B

; SOURCE_FILE_LINE: the file place of the line AX of the source context DX (through the macro
; expansions it is inside, each giving its parent's line where it began): DX = the file's source
; record (ES:BP its address) and AX its line there, CX = its file number (SRC_FILE_INDEX); DX and
; CX 0 for none (the command line).
SOURCE_FILE_LINE:	push	ax	;@11D9C
	mov	ax, dx	;@11D9D
	push	cs	;@11D9F
	call	HANDLE_ADDRESS	;@11DA0
	pop	ax	;@11DA3
	mov	cx, dx	;@11DA4
	jcxz	@@1	;@11DA6
	test	byte ptr es:[bp+SRC_KIND], 1	;@11DA8
	jne	@@2	;@11DAD
	mov	cx, word ptr es:[bp+SRC_FILE_INDEX]	;@11DAF
@@1:	retf	;@11DB3
@@2:	mov	ax, word ptr es:[bp+SRC_START_LINE]	;@11DB4
	dec	ax	;@11DB8
	mov	dx, word ptr es:[bp+SRC_PARENT]	;@11DB9
	jmp	SOURCE_FILE_LINE	;@11DBD

; SOURCE_CONTEXT_NAME: the name of the source context DX (a file's or macro's): ES:DI its text, CX
; its length (with its 0), DL 1 for a text source (a macro) and 0 for a file; "Command line" (DL
; 0) for none.
SOURCE_CONTEXT_NAME:	mov	cx, dx	;@11DBF
	jcxz	@@1	;@11DC1
	mov	ax, cx	;@11DC3
	push	cs	;@11DC5
	call	HANDLE_ADDRESS	;@11DC6
	mov	ax, word ptr es:[bp+SRC_NAME]	;@11DC9
	mov	cl, byte ptr es:[bp+SRC_NAME_LENGTH]	;@11DCD
	xor	ch, ch	;@11DD1
	mov	dl, byte ptr es:[bp+SRC_KIND]	;@11DD3
	and	dl, 1	;@11DD7
	jmp	SMALL_HANDLE_ADDRESS	;@11DDA
@@1:	push	ss	;@11DDD
	pop	es	;@11DDE
	mov	di, COMMAND_LINE_TEXT	;@11DDF
	xor	dl, dl	;@11DE2
	retf	;@11DE4

; SOURCE_GOTO_LINE: the source DX positioned at its line AX (SOURCE_SEEK_LINE, then FIND_LINE_END
; over the lines left), so that the next read gives that line again (for /z); DI:SI its file
; position.
SOURCE_GOTO_LINE:	push	ax	;@11DE5
	mov	ax, dx	;@11DE6
	push	cs	;@11DE8
	call	HANDLE_ADDRESS	;@11DE9
	pop	ax	;@11DEC
	cmp	ax, word ptr es:[bp+SRC_LINE]	;@11DED
	jb	@@4	;@11DF1
	sub	ax, word ptr es:[bp+SRC_LINE]	;@11DF3
	push	ax	;@11DF7
	mov	ax, word ptr es:[bp+SRC_LINE]	;@11DF8
	mov	dx, word ptr es:[bp+SRC_FILE_POS]	;@11DFC
	mov	cx, word ptr es:[bp+SRC_FILE_POS+2h]	;@11E00
	add	dx, word ptr es:[bp+SRC_BUFFER_POS]	;@11E04
	adc	cx, 0	;@11E08
@@1:	call	SOURCE_SEEK_LINE	;@11E0B
	pop	cx	;@11E0E
	push	cs	;@11E0F
	call	ADDRESS_HANDLE	;@11E10
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax	;@11E13
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax	;@11E16
	mov	si, word ptr es:[bp+SRC_BUFFER_POS]	;@11E19
	mov	ax, word ptr es:[bp+SRC_BUFFER]	;@11E1D
	push	cs	;@11E21
	call	HANDLE_ADDRESS	;@11E22
	push	es	;@11E25
	pop	ds	;@11E26
	add	si, bp	;@11E27
	add	si, 6	;@11E29
	mov	dx, cx	;@11E2C
	jcxz	@@3	;@11E2E
	push	dx	;@11E30
@@2:	push	cx	;@11E31
	call	FIND_LINE_END	;@11E32
	pop	cx	;@11E35
	loop	@@2	;@11E36
	pop	dx	;@11E38
@@3:	sub	si, bp	;@11E39
	sub	si, 6	;@11E3B
	push	ss	;@11E3E
	pop	ds	;@11E3F
	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]	;@11E40
	push	cs	;@11E43
	call	HANDLE_ADDRESS	;@11E44
	add	word ptr es:[bp+SRC_LINE], dx	;@11E47
	mov	word ptr es:[bp+SRC_BUFFER_POS], si	;@11E4B
	xor	di, di	;@11E4F
	add	si, word ptr es:[bp+SRC_FILE_POS]	;@11E51
	adc	di, word ptr es:[bp+SRC_FILE_POS+2h]	;@11E55
	retf	;@11E59
@@4:	push	ax	;@11E5A
	xor	ax, ax	;@11E5B
	mov	cx, ax	;@11E5D
	mov	dx, ax	;@11E5F
	jmp	@@1	;@11E61

; FAR_SET_SOURCE: the source DX made current (READ_SOURCE_SEGMENT, SOURCE_LIST_TAIL) at line AX
; and place DI:CX (a file position, or a text source's segment and offset; SOURCE_SEEK_LINE).
FAR_SET_SOURCE:	push	ax	;@11E63
	mov	ax, dx	;@11E64
	push	cs	;@11E66
	call	HANDLE_ADDRESS	;@11E67
	pop	ax	;@11E6A
	mov	dx, cx	;@11E6B
	mov	cx, di	;@11E6D
	call	SOURCE_SEEK_LINE	;@11E6F
	push	cs	;@11E72
	call	ADDRESS_HANDLE	;@11E73
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax	;@11E76
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax	;@11E79
	retf	;@11E7C

; FOR_EACH_SOURCE_FILE: the far routine at AX:SI called for every source file.
FOR_EACH_SOURCE_FILE:	mov	word ptr ds:[SOURCE_FILE_CALLBACK], si	;@11E7D
	mov	word ptr ds:[SOURCE_FILE_CALLBACK+2], ax	;@11E81
	mov	cx, word ptr ds:[SOURCE_LIST_HEAD]	;@11E84
@@1:	jcxz	@@3	;@11E88
	mov	ax, cx	;@11E8A
	push	cs	;@11E8C
	call	HANDLE_ADDRESS	;@11E8D
	test	byte ptr es:[bp+SRC_KIND], 1	;@11E90
	jne	@@2	;@11E95
	push	es	;@11E97
	push	bp	;@11E98
	call	dword ptr ds:[SOURCE_FILE_CALLBACK]	;@11E99
	pop	bp	;@11E9D
	pop	es	;@11E9E
@@2:	mov	cx, word ptr es:[bp+SRC_NEXT]	;@11E9F
	jmp	@@1	;@11EA3
@@3:	retf	;@11EA5

; COMPARE_SOURCE_POSITIONS: compare two places in the source, each a context (DX, DI: a file or
; macro expansion, nested through +0Ch, its line at +4) and a line (AX, CX); for different
; contexts they are compared at their common depth.
COMPARE_SOURCE_POSITIONS:	cmp	dx, di	;@11EA6
	jne	@@2	;@11EA8
	cmp	ax, cx	;@11EAA
	retf	;@11EAC
@@1:	cmp	dx, di	;@11EAD
	retf	;@11EAF
@@2:	or	dx, dx	;@11EB0
	je	@@1	;@11EB2
	or	di, di	;@11EB4
	je	@@1	;@11EB6
	push	es	;@11EB8
	push	bp	;@11EB9
	push	si	;@11EBA
	push	dx	;@11EBB
	push	bx	;@11EBC
	push	ax	;@11EBD
	mov	si, dx	;@11EBE
	mov	dx, ax	;@11EC0
	mov	ax, si	;@11EC2
	push	cs	;@11EC4
	call	HANDLE_ADDRESS	;@11EC5
	call	SOURCE_DEPTH	;@11EC8
	push	ax	;@11ECB
	mov	ax, di	;@11ECC
	push	cs	;@11ECE
	call	HANDLE_ADDRESS	;@11ECF
	call	SOURCE_DEPTH	;@11ED2
	pop	bx	;@11ED5
	push	ax	;@11ED6
	push	bx	;@11ED7
@@3:	cmp	ax, bx	;@11ED8
	je	@@5	;@11EDA
	ja	@@4	;@11EDC
	push	ax	;@11EDE
	mov	ax, si	;@11EDF
	push	cs	;@11EE1
	call	HANDLE_ADDRESS	;@11EE2
	pop	ax	;@11EE5
	mov	si, word ptr es:[bp+SRC_PARENT]	;@11EE6
	mov	dx, word ptr es:[bp+SRC_PARENT_LINE]	;@11EEA
	dec	dx	;@11EEE
	dec	bx	;@11EEF
	jmp	@@3	;@11EF0
@@4:	push	ax	;@11EF2
	mov	ax, di	;@11EF3
	push	cs	;@11EF5
	call	HANDLE_ADDRESS	;@11EF6
	pop	ax	;@11EF9
	mov	di, word ptr es:[bp+SRC_PARENT]	;@11EFA
	mov	cx, word ptr es:[bp+SRC_PARENT_LINE]	;@11EFE
	dec	cx	;@11F02
	dec	ax	;@11F03
	jmp	@@3	;@11F04
@@5:	cmp	si, di	;@11F06
	je	@@6	;@11F08
	mov	ax, si	;@11F0A
	push	cs	;@11F0C
	call	HANDLE_ADDRESS	;@11F0D
	mov	si, word ptr es:[bp+SRC_PARENT]	;@11F10
	mov	dx, word ptr es:[bp+SRC_PARENT_LINE]	;@11F14
	dec	dx	;@11F18
	mov	ax, di	;@11F19
	push	cs	;@11F1B
	call	HANDLE_ADDRESS	;@11F1C
	mov	di, word ptr es:[bp+SRC_PARENT]	;@11F1F
	mov	cx, word ptr es:[bp+SRC_PARENT_LINE]	;@11F23
	dec	cx	;@11F27
	jmp	@@5	;@11F28
@@6:	pop	bx	;@11F2A
	pop	ax	;@11F2B
	cmp	dx, cx	;@11F2C
	jne	@@7	;@11F2E
	cmp	bx, ax	;@11F30
@@7:	pop	ax	;@11F32
	pop	bx	;@11F33
	pop	dx	;@11F34
	pop	si	;@11F35
	pop	bp	;@11F36
	pop	es	;@11F37
	retf	;@11F38

; READ_LINE: the next line of the source context ES:BP into DI (CX at most), its line feed made a
; carriage return, reading the next block of the file when needed. In MASM51 mode (MODE_FLAGS 4000h
; clear) a line ending in "\" is joined to the next; a longer line gives "Line too long -
; truncating" (25h). At the end of a nested source (an included file, a macro) carry is set and its
; parent resumed at its place; at the end of the outermost one, "Unexpected end of file encountered"
; (4026h).
READ_LINE:	mov	ax, word ptr es:[bp+SRC_BUFFER]	;@11F39
	and	ax, ax	;@11F3D
	jne	@@1	;@11F3F
	jmp	@@6	;@11F41
@@1:	mov	si, word ptr es:[bp+SRC_BUFFER_POS]	;@11F44
	push	bx	;@11F48
	mov	bx, ax	;@11F49
	rol	bx, 4	;@11F4B
	mov	bp, bx	;@11F4E
	and	bp, -10h	;@11F50
	and	bx, 0Fh	;@11F53
	shl	bx, 1	;@11F56
	mov	ds, word ptr ss:[bx+HEAP_SEGMENTS]	;@11F58
	pop	bx	;@11F5D
	push	ss	;@11F5E
	pop	es	;@11F5F
	mov	dx, di	;@11F60
	add	si, bp	;@11F62
	add	si, 6	;@11F64
@@2:	mov	bx, word ptr ds:[bp+TBLK_END]	;@11F67
	add	bx, bp	;@11F6B
	sub	bx, si	;@11F6D
	cmp	bx, cx	;@11F6F
	jb	@@10	;@11F71
	mov	ah, 0Ah	;@11F73
@@3:	lodsb	;@11F75
	stosb	;@11F76
	cmp	al, ah	;@11F77
	loopne	@@3	;@11F79
	je	@@4	;@11F7B
	jmp	@@13	;@11F7D
@@4:	mov	byte ptr es:[di-1], 0Dh	;@11F80
	cmp	word ptr es:[di-3], 0D5Ch	;@11F85
	je	@@9	;@11F8B
	cmp	byte ptr es:[di-2], 5Ch	;@11F8D
	je	@@8	;@11F92
@@5:	sub	si, bp	;@11F94
	sub	si, 6	;@11F96
	push	ds	;@11F99
	pop	es	;@11F9A
	push	cs	;@11F9B
	call	ADDRESS_HANDLE	;@11F9C
	push	ss	;@11F9F
	pop	ds	;@11FA0
	push	bx	;@11FA1
	mov	bx, word ptr ds:[READ_SOURCE_SEGMENT]	;@11FA2
	rol	bx, 4	;@11FA6
	mov	bp, bx	;@11FA9
	and	bp, -10h	;@11FAB
	and	bx, 0Fh	;@11FAE
	shl	bx, 1	;@11FB1
	mov	es, word ptr ss:[bx+HEAP_SEGMENTS]	;@11FB3
	pop	bx	;@11FB8
	mov	word ptr es:[bp+SRC_BUFFER], ax	;@11FB9
	mov	word ptr es:[bp+SRC_BUFFER_POS], si	;@11FBD
	inc	word ptr es:[bp+SRC_LINE]	;@11FC1
	clc	;@11FC5
	ret	;@11FC6
@@6:	push	cx	;@11FC7
	push	di	;@11FC8
	call	SOURCE_NEXT_BLOCK	;@11FC9
	pop	di	;@11FCC
	pop	cx	;@11FCD
	jb	@@7	;@11FCE
	jmp	READ_LINE	;@11FD0
@@7:	jmp	short @@16	;@11FD3
@@8:	inc	di	;@11FD5
	dec	cx	;@11FD6
@@9:	test	word ptr ss:[MODE_FLAGS], 4000h	;@11FD7
	jne	@@5	;@11FDE
	sub	di, 3	;@11FE0
	cmp	di, dx	;@11FE3
	jb	@@5	;@11FE5
	jmp	short @@14	;@11FE7
@@10:	and	bx, bx	;@11FE9
	je	@@12	;@11FEB
	xchg	cx, bx	;@11FED
	mov	ah, 0Ah	;@11FEF
@@11:	lodsb	;@11FF1
	stosb	;@11FF2
	dec	bx	;@11FF3
	cmp	al, ah	;@11FF4
	loopne	@@11	;@11FF6
	mov	cx, bx	;@11FF8
	je	@@4	;@11FFA
@@12:	push	cx	;@11FFC
	push	dx	;@11FFD
	call	NEXT_TEXT_BLOCK	;@11FFE
	pop	dx	;@12001
	pop	cx	;@12002
	jb	@@15	;@12003
	jcxz	@@13	;@12005
	jmp	@@2	;@12007
@@13:	push	cx	;@1200A
	push	dx	;@1200B
	call	@@21	;@1200C
	pop	dx	;@1200F
	pop	cx	;@12010
	jb	@@15	;@12011
	jmp	@@4	;@12013
@@14:	call	@@5	;@12016
	add	cx, 3	;@12019
	mov	ax, word ptr es:[bp+SRC_LINE]	;@1201C
	jmp	READ_LINE	;@12020
@@15:	push	ss	;@12023
	pop	ds	;@12024
@@16:	push	cx	;@12025
	push	di	;@12026
	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]	;@12027
	push	cs	;@1202A
	call	HANDLE_ADDRESS	;@1202B
	test	byte ptr es:[bp+SRC_KIND], 1	;@1202E
	je	@@17	;@12033
	call	FREE_SOURCE_BLOCKS	;@12035
	jmp	short @@19	;@12038
@@17:	call	UNLINK_SOURCE_BLOCK	;@1203A
	mov	cx, word ptr ds:[BUFFERED_SOURCE_HEAD]	;@1203D
	push	cs	;@12041
	call	ADDRESS_HANDLE	;@12042
	mov	dx, ax	;@12045
	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], dx	;@12047
	mov	word ptr es:[bp+SRC_BUFFERED_PREV], cx	;@1204B
	mov	word ptr es:[bp+SRC_BUFFERED_NEXT], 0	;@1204F
	jcxz	@@18	;@12055
	push	ds	;@12057
	push	bp	;@12058
	push	es	;@12059
	mov	ax, cx	;@1205A
	push	cs	;@1205C
	call	HANDLE_ADDRESS	;@1205D
	push	es	;@12060
	pop	ds	;@12061
	mov	word ptr ds:[bp+SRC_BUFFERED_NEXT], dx	;@12062
	pop	es	;@12066
	pop	bp	;@12067
	pop	ds	;@12068
	jmp	short @@19	;@12069
@@18:	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx	;@1206B
@@19:	mov	bx, word ptr es:[bp+SRC_PARENT]	;@1206F
	or	bx, bx	;@12073
	je	@@20	;@12075
	mov	ax, word ptr es:[bp+SRC_PARENT_LINE]	;@12077
	mov	dx, word ptr es:[bp+SRC_PARENT_PLACE]	;@1207B
	mov	cx, word ptr es:[bp+SRC_PARENT_PLACE+2h]	;@1207F
	mov	word ptr ds:[READ_SOURCE_SEGMENT], bx	;@12083
	push	ax	;@12087
	mov	ax, bx	;@12088
	push	cs	;@1208A
	call	HANDLE_ADDRESS	;@1208B
	pop	ax	;@1208E
	call	SOURCE_SEEK_LINE	;@1208F
	pop	di	;@12092
	pop	cx	;@12093
	stc	;@12094
	ret	;@12095
@@20:	call	far ptr FAR_CHECK_OPEN_BLOCKS	;@12096
	mov	cx, 4026h	;@1209B
	jmp	ERROR_REPORT_FAR	;@1209E
@@21:	mov	al, 0Ah	;@120A1
	dec	di	;@120A3
	stosb	;@120A4
	mov	cx, 25h	;@120A5
	push	ds	;@120A8
	push	bp	;@120A9
	push	si	;@120AA
	push	es	;@120AB
	push	di	;@120AC
	push	ss	;@120AD
	pop	ds	;@120AE
	push	cs	;@120AF
	call	ERROR_REPORT_FAR	;@120B0
	pop	di	;@120B3
	pop	es	;@120B4
	pop	si	;@120B5
	pop	bp	;@120B6
	pop	ds	;@120B7

; FIND_LINE_END, NEXT_TEXT_BLOCK: the end of the line at DS:SI in a text block (its line feed);
; or the next block of a chained text.
FIND_LINE_END:	mov	cx, word ptr ds:[bp+TBLK_END]	;@120B8
	add	cx, bp	;@120BC
	sub	cx, si	;@120BE
	je	@@2	;@120C0
	mov	ah, 0Ah	;@120C2
@@1:	lodsb	;@120C4
	cmp	al, ah	;@120C5
	loopne	@@1	;@120C7
	je	@@3	;@120C9
@@2:	call	NEXT_TEXT_BLOCK	;@120CB
	jae	FIND_LINE_END	;@120CE
@@3:	ret	;@120D0
NEXT_TEXT_BLOCK:	mov	cx, word ptr ds:[bp+TBLK_NEXT]	;@120D1
	jcxz	@@1	;@120D5
	push	es	;@120D7
	mov	ax, cx	;@120D8
	push	cs	;@120DA
	call	HANDLE_ADDRESS	;@120DB
	push	es	;@120DE
	pop	ds	;@120DF
	pop	es	;@120E0
	mov	si, bp	;@120E1
	add	si, 6	;@120E3
	clc	;@120E6
	ret	;@120E7
@@1:	sub	si, bp	;@120E8
	sub	si, 6	;@120EA
	push	ss	;@120ED
	pop	ds	;@120EE
	push	es	;@120EF
	push	di	;@120F0
	mov	ax, word ptr ss:[READ_SOURCE_SEGMENT]	;@120F1
	push	cs	;@120F5
	call	HANDLE_ADDRESS	;@120F6
	mov	word ptr es:[bp+SRC_BUFFER_POS], si	;@120F9
	call	SOURCE_NEXT_BLOCK	;@120FD
	jb	@@2	;@12100
	mov	ax, word ptr es:[bp+SRC_BLOCKS]	;@12102
	push	cs	;@12106
	call	HANDLE_ADDRESS	;@12107
	push	es	;@1210A
	pop	ds	;@1210B
	mov	si, bp	;@1210C
	add	si, 6	;@1210E
	clc	;@12111
@@2:	pop	di	;@12112
	pop	es	;@12113
	ret	;@12114

; SOURCE_DEPTH: AX = how deep the source context ES:BP is nested (its parents through +0Ch).
SOURCE_DEPTH:	xor	ax, ax	;@12115
@@1:	mov	bx, word ptr es:[bp+SRC_PARENT]	;@12117
	and	bx, bx	;@1211B
	je	@@2	;@1211D
	push	ax	;@1211F
	mov	ax, bx	;@12120
	push	cs	;@12122
	call	HANDLE_ADDRESS	;@12123
	pop	ax	;@12126
	inc	ax	;@12127
	jmp	@@1	;@12128
@@2:	ret	;@1212A

; TEXT_QUEUE_RESET, TEXT_QUEUE_CLOSE, TEXT_QUEUE_TRIM, TEXT_QUEUE_BLOCK: building the chain of
; text blocks of the source ES:BP (generated lines for QUEUE_TEXT_LINE, or a block read from a
; file by SOURCE_REOPEN), the block being filled at [TEXT_QUEUE_SEG]: RESET aims the chain at the
; source ES:BP's SRC_BLOCKS (nothing freed); CLOSE links the current block into the chain; TRIM
; frees the current block's unused end, links it and ends the chain; BLOCK allocates a new block
; for AX bytes after its 6-byte header, less when the largest free block is smaller (at least 2
; paragraphs) (+2 its size, +4 the offset filled to).
TEXT_QUEUE_RESET:	mov	word ptr ds:[TEXT_QUEUE_SEG], 0	;@1212B
	mov	word ptr ds:[TEXT_QUEUE_PTR], bp	;@12131
	add	word ptr ds:[TEXT_QUEUE_PTR], 10h	;@12135
	mov	word ptr ds:[TEXT_QUEUE_PTR+2], es	;@1213A
	ret	;@1213E
TEXT_QUEUE_CLOSE:	les	di, dword ptr ds:[TEXT_QUEUE_PTR]	;@1213F
	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]	;@12143
	stosw	;@12146
	push	cs	;@12147
	call	HANDLE_ADDRESS	;@12148
	mov	word ptr ds:[TEXT_QUEUE_PTR+2], es	;@1214B
	mov	word ptr ds:[TEXT_QUEUE_PTR], bp	;@1214F
	add	word ptr ds:[TEXT_QUEUE_PTR], 0	;@12153
	mov	word ptr ds:[TEXT_QUEUE_SEG], 0	;@12158
	ret	;@1215E
TEXT_QUEUE_TRIM:	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]	;@1215F
	and	ax, ax	;@12162
	je	@@2	;@12164
	push	cs	;@12166
	call	HANDLE_ADDRESS	;@12167
	mov	ax, word ptr es:[bp+TBLK_END]	;@1216A
	add	ax, 0Fh	;@1216E
	mov	cl, 4	;@12171
	shr	ax, cl	;@12173
	mov	dx, word ptr es:[bp+TBLK_SIZE]	;@12175
	shr	dx, cl	;@12179
	sub	dx, ax	;@1217B
	je	@@1	;@1217D
	add	ax, word ptr ds:[TEXT_QUEUE_SEG]	;@1217F
	push	cs	;@12183
	call	FREE_BLOCK	;@12184
	shl	dx, cl	;@12187
	sub	word ptr es:[bp+TBLK_SIZE], dx	;@12189
@@1:	call	TEXT_QUEUE_CLOSE	;@1218D
@@2:	les	di, dword ptr ds:[TEXT_QUEUE_PTR]	;@12190
	xor	ax, ax	;@12194
	stosw	;@12196
	ret	;@12197
TEXT_QUEUE_BLOCK:	add	ax, 15h	;@12198
	mov	cl, 4	;@1219B
	shr	ax, cl	;@1219D
	push	ax	;@1219F
	push	cs	;@121A0
	call	LARGEST_FREE_BLOCK	;@121A1
	pop	cx	;@121A4
	cmp	ax, cx	;@121A5
	jb	@@1	;@121A7
	mov	ax, cx	;@121A9
@@1:	cmp	ax, 2	;@121AB
	jae	@@2	;@121AE
	mov	ax, 2	;@121B0
@@2:	mov	cx, ax	;@121B3
	push	cs	;@121B5
	call	ALLOC_BLOCK	;@121B6
	mov	word ptr ds:[TEXT_QUEUE_SEG], ax	;@121B9
	push	cs	;@121BC
	call	HANDLE_ADDRESS	;@121BD
	mov	ax, cx	;@121C0
	mov	cl, 4	;@121C2
	shl	ax, cl	;@121C4
	mov	word ptr es:[bp+TBLK_SIZE], ax	;@121C6
	mov	word ptr es:[bp+TBLK_END], 6	;@121CA
	ret	;@121D0

; FREE_SOURCE_BLOCKS, SOURCE_RESET_BUFFER: the source ES:BP's chain of text blocks freed
; (SRC_BLOCKS and SRC_BUFFER cleared); or its reading set back to the start of its first text
; block (SRC_BUFFER := SRC_BLOCKS, offset 0).
FREE_SOURCE_BLOCKS:	xor	ax, ax	;@121D1
	mov	word ptr es:[bp+SRC_BUFFER], ax	;@121D3
	xchg	word ptr es:[bp+SRC_BLOCKS], ax	;@121D7
	push	es	;@121DB
	push	bp	;@121DC
@@1:	and	ax, ax	;@121DD
	je	@@2	;@121DF
	push	cs	;@121E1
	call	HANDLE_ADDRESS	;@121E2
	push	word ptr es:[bp+TBLK_NEXT]	;@121E5
	mov	dx, word ptr es:[bp+TBLK_SIZE]	;@121E9
	mov	cl, 4	;@121ED
	shr	dx, cl	;@121EF
	push	cs	;@121F1
	call	FREE_BLOCK	;@121F2
	pop	ax	;@121F5
	jmp	@@1	;@121F6
@@2:	pop	bp	;@121F8
	pop	es	;@121F9
	ret	;@121FA
SOURCE_RESET_BUFFER:	mov	ax, word ptr es:[bp+SRC_BLOCKS]	;@121FB
	mov	word ptr es:[bp+SRC_BUFFER], ax	;@121FF
	mov	word ptr es:[bp+SRC_BUFFER_POS], 0	;@12203
	ret	;@12209

; OPEN_SOURCE_FILE: (re)open the source context ES:BP's file, closing another when too many are
; open: "Can't locate file".
OPEN_SOURCE_FILE:	test	byte ptr es:[bp+SRC_KIND], 80h	;@1220A
	jne	@@2	;@1220F
	cmp	word ptr ds:[OPEN_FILES_LEFT], 0	;@12211
	jne	@@1	;@12216
	push	es	;@12218
	push	bp	;@12219
	call	CLOSE_LRU_FILE	;@1221A
	pop	bp	;@1221D
	pop	es	;@1221E
@@1:	push	es	;@1221F
	push	bp	;@12220
	mov	ax, word ptr es:[bp+SRC_NAME]	;@12221
	push	cs	;@12225
	call	SMALL_HANDLE_ADDRESS	;@12226
	push	ds	;@12229
	push	es	;@1222A
	pop	ds	;@1222B
	mov	dx, di	;@1222C
	mov	al, 0	;@1222E
	push	cs	;@12230
	call	DOS_OPEN	;@12231
	pop	ds	;@12234
	pop	bp	;@12235
	pop	es	;@12236
	jb	@@6	;@12237
	mov	word ptr es:[bp+SRC_HANDLE], bx	;@12239
	or	byte ptr es:[bp+SRC_KIND], 80h	;@1223D
	dec	word ptr ds:[OPEN_FILES_LEFT]	;@12242
	jmp	short @@3	;@12246
@@2:	call	UNLINK_OPEN_FILE	;@12248
@@3:	mov	cx, word ptr ds:[OPEN_FILE_TAIL]	;@1224B
	push	cs	;@1224F
	call	ADDRESS_HANDLE	;@12250
	mov	dx, ax	;@12253
	mov	word ptr ds:[OPEN_FILE_TAIL], dx	;@12255
	mov	word ptr es:[bp+SRC_OPEN_NEXT], cx	;@12259
	mov	word ptr es:[bp+SRC_OPEN_PREV], 0	;@1225D
	jcxz	@@4	;@12263
	push	ds	;@12265
	push	bp	;@12266
	push	es	;@12267
	mov	ax, cx	;@12268
	push	cs	;@1226A
	call	HANDLE_ADDRESS	;@1226B
	push	es	;@1226E
	pop	ds	;@1226F
	mov	word ptr ds:[bp+SRC_OPEN_PREV], dx	;@12270
	pop	es	;@12274
	pop	bp	;@12275
	pop	ds	;@12276
	jmp	short @@5	;@12277
@@4:	mov	word ptr ds:[OPEN_FILE_HEAD], dx	;@12279
@@5:	ret	;@1227D
@@6:	push	cs	;@1227E
	call	ADDRESS_HANDLE	;@1227F
	mov	di, ax	;@12282
	mov	cx, 6024h	;@12284
	jmp	ERROR_REPORT_FAR	;@12287

; RELEASE_SOURCE_BUFFER: the source ES:BP's buffer given up: its file position moved to the read
; point (SRC_FILE_POS += SRC_BUFFER_POS) so that it can be read again from there, the end-of-file
; bit (40h) cleared, its blocks freed and their paragraphs returned to SOURCE_PARAS_LEFT, and the
; source taken out of the list of buffered sources (into UNLINK_SOURCE_BLOCK) (formerly
; SOURCE_ADVANCE_POSITION).
RELEASE_SOURCE_BUFFER:	mov	ax, word ptr es:[bp+SRC_BUFFER_POS]	;@1228A
	add	word ptr es:[bp+SRC_FILE_POS], ax	;@1228E
	adc	word ptr es:[bp+SRC_FILE_POS+2h], 0	;@12292
	mov	word ptr es:[bp+SRC_BUFFER_POS], 0	;@12297
	and	byte ptr es:[bp+SRC_KIND], 0BFh	;@1229D
	push	es	;@122A2
	push	bp	;@122A3
	mov	ax, word ptr es:[bp+SRC_BLOCKS]	;@122A4
	push	cs	;@122A8
	call	HANDLE_ADDRESS	;@122A9
	mov	dx, word ptr es:[bp+TBLK_SIZE]	;@122AC
	pop	bp	;@122B0
	pop	es	;@122B1
	mov	cl, 4	;@122B2
	shr	dx, cl	;@122B4
	add	word ptr ds:[SOURCE_PARAS_LEFT], dx	;@122B6
	call	FREE_SOURCE_BLOCKS	;@122BA

; UNLINK_SOURCE_BLOCK, UNLINK_OPEN_FILE: the source ES:BP taken out of the list of buffered sources
; (+1Eh), or of open files (+22h).
UNLINK_SOURCE_BLOCK:	push	bp	;@122BD
	push	es	;@122BE
	mov	dx, word ptr es:[bp+SRC_BUFFERED_NEXT]	;@122BF
	mov	cx, word ptr es:[bp+SRC_BUFFERED_PREV]	;@122C3
	jcxz	@@1	;@122C7
	push	ds	;@122C9
	mov	ax, cx	;@122CA
	push	cs	;@122CC
	call	HANDLE_ADDRESS	;@122CD
	push	es	;@122D0
	pop	ds	;@122D1
	mov	word ptr ds:[bp+SRC_BUFFERED_NEXT], dx	;@122D2
	pop	ds	;@122D6
	jmp	short @@2	;@122D7
@@1:	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx	;@122D9
@@2:	and	dx, dx	;@122DD
	je	@@3	;@122DF
	push	ds	;@122E1
	mov	ax, dx	;@122E2
	push	cs	;@122E4
	call	HANDLE_ADDRESS	;@122E5
	push	es	;@122E8
	pop	ds	;@122E9
	mov	word ptr ds:[bp+SRC_BUFFERED_PREV], cx	;@122EA
	pop	ds	;@122EE
	jmp	short @@4	;@122EF
@@3:	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], cx	;@122F1
@@4:	pop	es	;@122F5
	pop	bp	;@122F6
	ret	;@122F7

; CLOSE_LRU_FILE: close the least recently used source file (it is reopened when needed).
CLOSE_LRU_FILE:	mov	ax, word ptr ds:[OPEN_FILE_HEAD]	;@122F8
	push	cs	;@122FB
	call	HANDLE_ADDRESS	;@122FC
	inc	word ptr ds:[OPEN_FILES_LEFT]	;@122FF
	and	byte ptr es:[bp+SRC_KIND], 7Fh	;@12303
	mov	bx, word ptr es:[bp+SRC_HANDLE]	;@12308
	push	cs	;@1230C
	call	DOS_CLOSE	;@1230D
UNLINK_OPEN_FILE:	push	bp	;@12310
	push	es	;@12311
	mov	dx, word ptr es:[bp+SRC_OPEN_NEXT]	;@12312
	mov	cx, word ptr es:[bp+SRC_OPEN_PREV]	;@12316
	jcxz	@@1	;@1231A
	push	ds	;@1231C
	mov	ax, cx	;@1231D
	push	cs	;@1231F
	call	HANDLE_ADDRESS	;@12320
	push	es	;@12323
	pop	ds	;@12324
	mov	word ptr ds:[bp+SRC_OPEN_NEXT], dx	;@12325
	pop	ds	;@12329
	jmp	short @@2	;@1232A
@@1:	mov	word ptr ds:[OPEN_FILE_TAIL], dx	;@1232C
@@2:	and	dx, dx	;@12330
	je	@@3	;@12332
	push	ds	;@12334
	mov	ax, dx	;@12335
	push	cs	;@12337
	call	HANDLE_ADDRESS	;@12338
	push	es	;@1233B
	pop	ds	;@1233C
	mov	word ptr ds:[bp+SRC_OPEN_PREV], cx	;@1233D
	pop	ds	;@12341
	jmp	short @@4	;@12342
@@3:	mov	word ptr ds:[OPEN_FILE_HEAD], cx	;@12344
@@4:	pop	es	;@12348
	pop	bp	;@12349
	ret	;@1234A

; INIT_SOURCE_RECORD: a new source record at AX: its name handle DI, name length DL (with its 0)
; and kind BL; its parent the current source (READ_SOURCE_SEGMENT, with that one's line and
; SOURCE_LINE_NUMBER+1 noted); linked into the source list after SOURCE_LIST_TAIL and made the
; tail. DX = the record, ES:BP its address.
INIT_SOURCE_RECORD:	push	di	;@1234B
	push	cs	;@1234C
	call	HANDLE_ADDRESS	;@1234D
	mov	di, bp	;@12350
	push	es	;@12352
	pop	ds	;@12353
	mov	byte ptr [di+SRC_NAME_LENGTH], dl	;@12354
	pop	word ptr [di+SRC_NAME]	;@12357
	mov	byte ptr [di+SRC_KIND], bl	;@12359
	mov	dx, ax	;@1235C
	xor	ax, ax	;@1235E
	mov	word ptr [di+SRC_LINE], ax	;@12360
	mov	word ptr [di+SRC_BLOCKS], ax	;@12363
	mov	word ptr [di+SRC_PARENT_LINE], ax	;@12366
	mov	cx, word ptr ss:[READ_SOURCE_SEGMENT]	;@12369
	mov	word ptr [di+SRC_PARENT], cx	;@1236E
	jcxz	@@1	;@12371
	mov	ax, cx	;@12373
	push	cs	;@12375
	call	HANDLE_ADDRESS	;@12376
	mov	ax, word ptr es:[bp+SRC_LINE]	;@12379
	mov	word ptr [di+SRC_PARENT_LINE], ax	;@1237D
	mov	ax, word ptr ss:[SOURCE_LINE_NUMBER]	;@12380
	inc	ax	;@12384
	mov	word ptr [di+SRC_START_LINE], ax	;@12385
@@1:	mov	ax, ds	;@12388
	mov	es, ax	;@1238A
	mov	bp, di	;@1238C
	push	ss	;@1238E
	pop	ds	;@1238F
	mov	cx, word ptr ds:[SOURCE_LIST_TAIL]	;@12390
	jcxz	@@2	;@12394
	push	ds	;@12396
	push	bp	;@12397
	push	es	;@12398
	mov	ax, cx	;@12399
	push	cs	;@1239B
	call	HANDLE_ADDRESS	;@1239C
	mov	di, bp	;@1239F
	push	es	;@123A1
	pop	ds	;@123A2
	pop	es	;@123A3
	pop	bp	;@123A4
	mov	cx, word ptr [di+SRC_NEXT]	;@123A5
	mov	word ptr [di+SRC_NEXT], dx	;@123A8
	pop	ds	;@123AB
	jmp	short @@3	;@123AC
@@2:	mov	cx, word ptr ds:[SOURCE_LIST_HEAD]	;@123AE
	mov	word ptr ds:[SOURCE_LIST_HEAD], dx	;@123B2
@@3:	mov	word ptr es:[bp+SRC_NEXT], cx	;@123B6
	mov	word ptr ds:[SOURCE_LIST_TAIL], dx	;@123BA
	ret	;@123BE

; PARENT_SOURCE_PLACE: the source ES:BP's SRC_PARENT_PLACE (+6, +8) set to where its parent was
; reading: a text parent's offset and segment, or a file parent's file position at its read point
; (0 without a parent), for READ_LINE to return to; the parent's line is kept by
; INIT_SOURCE_RECORD.
PARENT_SOURCE_PLACE:	mov	cx, word ptr es:[bp+SRC_PARENT]	;@123BF
	xor	ax, ax	;@123C3
	jcxz	@@3	;@123C5
	push	es	;@123C7
	push	bp	;@123C8
	mov	ax, cx	;@123C9
	push	cs	;@123CB
	call	HANDLE_ADDRESS	;@123CC
	mov	ax, word ptr es:[bp+SRC_BUFFER_POS]	;@123CF
	test	byte ptr es:[bp+SRC_KIND], 1	;@123D3
	je	@@1	;@123D8
	mov	cx, word ptr es:[bp+SRC_BUFFER]	;@123DA
	jmp	short @@2	;@123DE
@@1:	xor	cx, cx	;@123E0
	add	ax, word ptr es:[bp+SRC_FILE_POS]	;@123E2
	adc	cx, word ptr es:[bp+SRC_FILE_POS+2]	;@123E6
@@2:	pop	bp	;@123EA
	pop	es	;@123EB
@@3:	mov	word ptr es:[bp+SRC_PARENT_PLACE], ax	;@123EC
	mov	word ptr es:[bp+SRC_PARENT_PLACE+2], cx	;@123F0
	ret	;@123F4

; SOURCE_SEEK_LINE, SOURCE_NEXT_BLOCK, SOURCE_REOPEN_AT, SOURCE_REOPEN: the source ES:BP
; positioned at line AX and place CX:DX (a file position; for a text source its segment and
; offset): within the buffer when it holds that place, else the file (re)opened ("Can't locate
; file" when it cannot be: OPEN_SOURCE_FILE), sought and a block of up to SOURCE_READ_SIZE read
; (fatal code 5 when the seek or read fails; at the end of the file a line feed added and SRC_KIND
; 40h set), the block's paragraphs taken from SOURCE_PARAS_LEFT (the buffers first in
; BUFFERED_SOURCE_HEAD's list released while short) and the source made the newest buffered one.
; SOURCE_NEXT_BLOCK reads the next block from the read point; carry for a text source or after the
; end of the file. SOURCE_REOPEN_AT first gives up the old buffer.
SOURCE_SEEK_LINE:	mov	word ptr es:[bp+SRC_LINE], ax	;@123F5
	test	byte ptr es:[bp+SRC_KIND], 1	;@123F9
	jne	@@1	;@123FE
	cmp	word ptr es:[bp+SRC_BLOCKS], 0	;@12400
	je	SOURCE_REOPEN	;@12405
	mov	si, dx	;@12407
	mov	di, cx	;@12409
	sub	si, word ptr es:[bp+SRC_FILE_POS]	;@1240B
	sbb	di, word ptr es:[bp+SRC_FILE_POS+2h]	;@1240F
	jb	SOURCE_REOPEN_AT	;@12413
	and	di, di	;@12415
	jne	SOURCE_REOPEN_AT	;@12417
	push	es	;@12419
	push	bp	;@1241A
	mov	ax, word ptr es:[bp+SRC_BLOCKS]	;@1241B
	push	cs	;@1241F
	call	HANDLE_ADDRESS	;@12420
	mov	ax, word ptr es:[bp+TBLK_END]	;@12423
	sub	ax, 6	;@12427
	cmp	si, ax	;@1242A
	pop	bp	;@1242C
	pop	es	;@1242D
	jae	SOURCE_REOPEN_AT	;@1242E
	mov	word ptr es:[bp+SRC_BUFFER_POS], si	;@12430
	ret	;@12434
@@1:	mov	word ptr es:[bp+SRC_BUFFER], cx	;@12435
	mov	word ptr es:[bp+SRC_BUFFER_POS], dx	;@12439
	ret	;@1243D
SOURCE_NEXT_BLOCK:	test	byte ptr es:[bp+SRC_KIND], 41h	;@1243E
	jne	@@1	;@12443
	mov	dx, word ptr es:[bp+SRC_FILE_POS]	;@12445
	mov	cx, word ptr es:[bp+SRC_FILE_POS+2h]	;@12449
	add	dx, word ptr es:[bp+SRC_BUFFER_POS]	;@1244D
	adc	cx, 0	;@12451
	call	@@2	;@12454
	clc	;@12457
	ret	;@12458
@@1:	stc	;@12459
	ret	;@1245A
@@2:	cmp	word ptr es:[bp+SRC_BLOCKS], 0	;@1245B
	je	SOURCE_REOPEN	;@12460
; SOURCE_REOPEN_AT: the source ES:BP's buffer given up first (RELEASE_SOURCE_BUFFER: its blocks
; freed), then SOURCE_REOPEN for the file position CX:DX.
SOURCE_REOPEN_AT:	push	cx	;@12462
	push	dx	;@12463
	call	RELEASE_SOURCE_BUFFER	;@12464
	pop	dx	;@12467
	pop	cx	;@12468
; SOURCE_REOPEN: the source ES:BP's buffer refilled from the file position CX:DX (kept at
; +1Ah): the file reopened, sought (DOS_SEEK) and read into a new text queue block; a seek or read
; error is the fatal error 5.
SOURCE_REOPEN:	mov	word ptr es:[bp+SRC_FILE_POS], dx	;@12469
	mov	word ptr es:[bp+SRC_FILE_POS+2h], cx	;@1246D
	call	TEXT_QUEUE_RESET	;@12471
	call	OPEN_SOURCE_FILE	;@12474
	xor	al, al	;@12477
	mov	bx, word ptr es:[bp+SRC_HANDLE]	;@12479
	mov	dx, word ptr es:[bp+SRC_FILE_POS]	;@1247D
	mov	cx, word ptr es:[bp+SRC_FILE_POS+2h]	;@12481
	push	cs	;@12485
	call	DOS_SEEK	;@12486
	jb	@@2	;@12489
	mov	bx, word ptr es:[bp+SRC_HANDLE]	;@1248B
	mov	si, word ptr es:[bp+SRC_FILE_POS]	;@1248F
	push	es	;@12493
	push	bp	;@12494
	mov	ax, word ptr ds:[SOURCE_READ_SIZE]	;@12495
	push	bx	;@12498
	push	si	;@12499
	call	TEXT_QUEUE_BLOCK	;@1249A
	pop	si	;@1249D
	pop	bx	;@1249E
	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]	;@1249F
	push	cs	;@124A2
	call	HANDLE_ADDRESS	;@124A3
	mov	cx, word ptr es:[bp+TBLK_SIZE]	;@124A6
	sub	cx, 6	;@124AA
	mov	ax, es	;@124AD
	mov	dx, bp	;@124AF
	add	dx, 6	;@124B1
	cmp	cx, 1000h	;@124B4
	jb	@@1	;@124B8
	add	cx, si	;@124BA
	and	cx, 0F000h	;@124BC
	sub	cx, si	;@124C0
@@1:	push	cs	;@124C2
	call	DOS_READ	;@124C3
	jae	@@3	;@124C6
@@2:	mov	byte ptr ds:[FATAL_ERROR_CODE], 5	;@124C8
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@124CD
	retf	;@124D1
@@3:	mov	si, ax	;@124D2
	add	si, 6	;@124D4
	mov	word ptr es:[bp+TBLK_END], si	;@124D7
	or	ax, ax	;@124DB
	je	@@4	;@124DD
	cmp	ax, cx	;@124DF
	je	@@7	;@124E1
@@4:	mov	byte ptr es:[bp+si], 0Ah	;@124E3
	inc	word ptr es:[bp+TBLK_END]	;@124E7
	pop	bp	;@124EB
	pop	es	;@124EC
	or	byte ptr es:[bp+SRC_KIND], 40h	;@124ED
	call	UNLINK_OPEN_FILE	;@124F2
	mov	cx, word ptr ds:[OPEN_FILE_HEAD]	;@124F5
	push	cs	;@124F9
	call	ADDRESS_HANDLE	;@124FA
	mov	dx, ax	;@124FD
	mov	word ptr ds:[OPEN_FILE_HEAD], dx	;@124FF
	mov	word ptr es:[bp+SRC_OPEN_PREV], cx	;@12503
	mov	word ptr es:[bp+SRC_OPEN_NEXT], 0	;@12507
	jcxz	@@5	;@1250D
	push	ds	;@1250F
	push	bp	;@12510
	push	es	;@12511
	mov	ax, cx	;@12512
	push	cs	;@12514
	call	HANDLE_ADDRESS	;@12515
	push	es	;@12518
	pop	ds	;@12519
	mov	word ptr ds:[bp+SRC_OPEN_NEXT], dx	;@1251A
	pop	es	;@1251E
	pop	bp	;@1251F
	pop	ds	;@12520
	jmp	short @@6	;@12521
@@5:	mov	word ptr ds:[OPEN_FILE_TAIL], dx	;@12523
@@6:	jmp	short @@8	;@12527
@@7:	pop	bp	;@12529
	pop	es	;@1252A
	and	byte ptr es:[bp+SRC_KIND], 0BFh	;@1252B
@@8:	push	es	;@12530
	push	bp	;@12531
	call	TEXT_QUEUE_TRIM	;@12532
	pop	bp	;@12535
	pop	es	;@12536
	call	SOURCE_RESET_BUFFER	;@12537
	push	es	;@1253A
	push	bp	;@1253B
	mov	ax, word ptr es:[bp+SRC_BLOCKS]	;@1253C
	push	cs	;@12540
	call	HANDLE_ADDRESS	;@12541
	mov	ax, word ptr es:[bp+TBLK_SIZE]	;@12544
	mov	cl, 4	;@12548
	shr	ax, cl	;@1254A
@@9:	cmp	word ptr ds:[SOURCE_PARAS_LEFT], ax	;@1254C
	jb	@@12	;@12550
	sub	word ptr ds:[SOURCE_PARAS_LEFT], ax	;@12552
	pop	bp	;@12556
	pop	es	;@12557
	mov	cx, word ptr ds:[BUFFERED_SOURCE_TAIL]	;@12558
	push	cs	;@1255C
	call	ADDRESS_HANDLE	;@1255D
	mov	dx, ax	;@12560
	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx	;@12562
	mov	word ptr es:[bp+SRC_BUFFERED_NEXT], cx	;@12566
	mov	word ptr es:[bp+SRC_BUFFERED_PREV], 0	;@1256A
	jcxz	@@10	;@12570
	push	ds	;@12572
	push	bp	;@12573
	push	es	;@12574
	mov	ax, cx	;@12575
	push	cs	;@12577
	call	HANDLE_ADDRESS	;@12578
	push	es	;@1257B
	pop	ds	;@1257C
	mov	word ptr ds:[bp+SRC_BUFFERED_PREV], dx	;@1257D
	pop	es	;@12581
	pop	bp	;@12582
	pop	ds	;@12583
	jmp	short @@11	;@12584
@@10:	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], dx	;@12586
@@11:	ret	;@1258A
@@12:	push	ax	;@1258B
	mov	ax, word ptr ds:[BUFFERED_SOURCE_HEAD]	;@1258C
	push	cs	;@1258F
	call	HANDLE_ADDRESS	;@12590
	call	RELEASE_SOURCE_BUFFER	;@12593
	pop	ax	;@12596
	jmp	@@9	;@12597

; ALLOC_SOURCE_RECORD: AX = a block of BP paragraphs for a source record (3 for a file, 2 for a
; text source), carved from the source record pool (SOURCE_POOL_SEG; when it has too few left, its
; rest freed and a new pool of up to 200h paragraphs allocated) (formerly SOURCE_BUFFER_ALLOC).
ALLOC_SOURCE_RECORD:	cmp	word ptr ds:[SOURCE_POOL_LEFT], bp	;@12599
	jae	@@2	;@1259D
	push	dx	;@1259F
	mov	dx, word ptr ds:[SOURCE_POOL_LEFT]	;@125A0
	and	dx, dx	;@125A4
	je	@@1	;@125A6
	mov	word ptr ds:[SOURCE_POOL_LEFT], 0	;@125A8
	mov	ax, word ptr ds:[SOURCE_POOL_SEG]	;@125AE
	push	cs	;@125B1
	call	FREE_BLOCK	;@125B2
@@1:	pop	dx	;@125B5
	mov	ax, bp	;@125B6
	mov	cx, 200h	;@125B8
	push	cs	;@125BB
	call	ALLOC_BLOCK	;@125BC
	mov	word ptr ds:[SOURCE_POOL_LEFT], cx	;@125BF
	mov	word ptr ds:[SOURCE_POOL_SEG], ax	;@125C3
@@2:	mov	ax, word ptr ds:[SOURCE_POOL_SEG]	;@125C6
	add	word ptr ds:[SOURCE_POOL_SEG], bp	;@125C9
	sub	word ptr ds:[SOURCE_POOL_LEFT], bp	;@125CD
	ret	;@125D1

; FIND_EARLIER_SOURCE: in a later pass, the source record the earlier pass made at this place: CX
; = the record (ES:BP its address) after SOURCE_LIST_TAIL whose parent is the current source and
; whose parent line is its current line; carry in the first pass, with no current source, or when
; there is none (formerly NOTE_INCLUDE_PLACE).
FIND_EARLIER_SOURCE:	test	byte ptr ds:[PASS_FLAGS], 0Fh	;@125D2
	je	@@2	;@125D7
	mov	cx, word ptr ds:[READ_SOURCE_SEGMENT]	;@125D9
	jcxz	@@2	;@125DD
	mov	ax, cx	;@125DF
	push	cs	;@125E1
	call	HANDLE_ADDRESS	;@125E2
	mov	dx, cx	;@125E5
	mov	ax, word ptr es:[bp+SRC_LINE]	;@125E7
	push	ax	;@125EB
	mov	ax, word ptr ds:[SOURCE_LIST_TAIL]	;@125EC
	push	cs	;@125EF
	call	HANDLE_ADDRESS	;@125F0
	pop	ax	;@125F3
@@1:	mov	cx, word ptr es:[bp+SRC_NEXT]	;@125F4
	jcxz	@@2	;@125F8
	push	ax	;@125FA
	mov	ax, cx	;@125FB
	push	cs	;@125FD
	call	HANDLE_ADDRESS	;@125FE
	pop	ax	;@12601
	cmp	ax, word ptr es:[bp+SRC_PARENT_LINE]	;@12602
	jne	@@1	;@12606
	cmp	dx, word ptr es:[bp+SRC_PARENT]	;@12608
	jne	@@1	;@1260C
	ret	;@1260E
@@2:	stc	;@1260F
	ret	;@12610

; ERRORS_INIT: no errors recorded ([ERROR_LIST_HEAD] on).
ERRORS_INIT:	xor	ax, ax	;@12611
	mov	word ptr ds:[ERROR_LIST_HEAD], ax	;@12613
	mov	word ptr ds:[ERROR_LIST_TAIL], ax	;@12616
	mov	word ptr ds:[ERROR_MERGE_POS], ax	;@12619
	mov	word ptr ds:[NEXT_LISTED_ERROR], ax	;@1261C
	mov	word ptr ds:[RECORDED_ERROR_COUNT], ax	;@1261F
	mov	word ptr ds:[RECORDED_MESSAGE_COUNT], ax	;@12622
	retf	;@12625

; DROP_PASS_ERRORS: before another pass (after OBJ_NEXT_PASS), the errors recorded so far removed
; (unlinked, freed, RECORDED_ERROR_COUNT less 1 each), except fatal ones (4000h), those with no
; source (ERR_SOURCE 0) and codes 17h "Symbol already defined", 2Ah "Symbol already different
; kind", 3Bh "User generated error", 73h, 79h "Reserved word used as symbol" and 8Bh "Module is
; pass dependent"; then ERRORS_REWIND (formerly REPORT_PASS_ERRORS).
DROP_PASS_ERRORS:	mov	ax, word ptr ds:[ERROR_LIST_HEAD]	;@12626
@@1:	and	ax, ax	;@12629
	jne	@@2	;@1262B
	jmp	ERRORS_REWIND	;@1262D
@@2:	push	cs	;@12630
	call	HANDLE_ADDRESS	;@12631
	push	word ptr es:[bp+ERR_NEXT]	;@12634
	mov	cx, word ptr es:[bp+ERR_CODE]	;@12638
	test	cx, 4000h	;@1263C
	jne	@@7	;@12640
	and	cx, 7FFh	;@12642
	cmp	cx, 8Bh	;@12646
	je	@@7	;@1264A
	cmp	cx, 73h	;@1264C
	je	@@7	;@1264F
	cmp	cx, 79h	;@12651
	je	@@7	;@12654
	cmp	cx, 2Ah	;@12656
	je	@@7	;@12659
	cmp	cx, 17h	;@1265B
	je	@@7	;@1265E
	cmp	cx, 3Bh	;@12660
	je	@@7	;@12663
	cmp	word ptr es:[bp+ERR_SOURCE], 0	;@12665
	je	@@7	;@1266A
	push	ax	;@1266C
	push	bp	;@1266D
	push	es	;@1266E
	mov	dx, word ptr es:[bp+ERR_PREV]	;@1266F
	mov	cx, word ptr es:[bp+ERR_NEXT]	;@12673
	jcxz	@@3	;@12677
	push	ds	;@12679
	mov	ax, cx	;@1267A
	push	cs	;@1267C
	call	HANDLE_ADDRESS	;@1267D
	push	es	;@12680
	pop	ds	;@12681
	mov	word ptr ds:[bp+ERR_PREV], dx	;@12682
	pop	ds	;@12686
	jmp	short @@4	;@12687
@@3:	mov	word ptr ds:[ERROR_LIST_TAIL], dx	;@12689
@@4:	and	dx, dx	;@1268D
	je	@@5	;@1268F
	push	ds	;@12691
	mov	ax, dx	;@12692
	push	cs	;@12694
	call	HANDLE_ADDRESS	;@12695
	push	es	;@12698
	pop	ds	;@12699
	mov	word ptr ds:[bp+ERR_NEXT], cx	;@1269A
	pop	ds	;@1269E
	jmp	short @@6	;@1269F
@@5:	mov	word ptr ds:[ERROR_LIST_HEAD], cx	;@126A1
@@6:	pop	es	;@126A5
	pop	bp	;@126A6
	pop	ax	;@126A7
	mov	dx, 1	;@126A8
	push	cs	;@126AB
	call	FREE_BLOCK	;@126AC
	dec	word ptr ds:[RECORDED_ERROR_COUNT]	;@126AF
@@7:	pop	ax	;@126B3
	jmp	@@1	;@126B4

; ERROR_REPORT_FAR: record the error CX for the current line (DI, DX its operands): an error
; record in the list at ERROR_LIST_HEAD/ERROR_LIST_TAIL, or in a later pass merged in by place,
; replacing the same error recorded there before; a fatal error (4000h) is always recorded,
; otherwise it is dropped when the line has a forward reference pending (LINE_STATUS_FLAGS bit 0)
; or, for an error (not a warning, 8000h), when the line already has one (LINE_STATUS_FLAGS 4)
; and MULTERRS is off (MODE_FLAGS 200h); a fatal error then ends the assembly (FATAL_ERROR_CODE
; 0Ah, back to FATAL_EXIT_SP with carry).
ERROR_REPORT_FAR:	test	cx, 4000h	;@126B7
	jne	@@3	;@126BB
	test	cx, 8000h	;@126BD
	jne	@@1	;@126C1
	test	word ptr ds:[MODE_FLAGS], 200h	;@126C3
	jne	@@1	;@126C9
	test	byte ptr ds:[LINE_STATUS_FLAGS], 4	;@126CB
	je	@@1	;@126D0
	retf	;@126D2
@@1:	test	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@126D3
	je	@@2	;@126D8
	retf	;@126DA
@@2:	test	cx, 8000h	;@126DB
	jne	@@3	;@126DF
	or	byte ptr ds:[LINE_STATUS_FLAGS], 4	;@126E1
@@3:	push	es	;@126E6
	push	bp	;@126E7
	push	ax	;@126E8
	push	di	;@126E9
	push	si	;@126EA
	mov	ax, 1	;@126EB
	push	cx	;@126EE
	mov	cx, ax	;@126EF
	push	cs	;@126F1
	call	ALLOC_BLOCK	;@126F2
	pop	cx	;@126F5
	push	cs	;@126F6
	call	HANDLE_ADDRESS	;@126F7
	mov	si, bp	;@126FA
	mov	word ptr es:[si+ERR_CODE], cx	;@126FC
	mov	word ptr es:[si+ERR_ARG], di	;@12700
	mov	word ptr es:[si+ERR_ARG2], dx	;@12704
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@12708
	mov	word ptr es:[si+ERR_LINE], ax	;@1270B
	mov	ax, word ptr ds:[LINE_SOURCE]	;@1270F
	mov	word ptr es:[si+ERR_SOURCE], ax	;@12712
	test	byte ptr ds:[PASS_FLAGS], 0Fh	;@12716
	jne	@@6	;@1271B
	mov	bp, si	;@1271D
	mov	cx, word ptr ds:[ERROR_LIST_TAIL]	;@1271F
	push	cs	;@12723
	call	ADDRESS_HANDLE	;@12724
	mov	dx, ax	;@12727
	mov	word ptr ds:[ERROR_LIST_TAIL], dx	;@12729
	mov	word ptr es:[bp+ERR_PREV], cx	;@1272D
	mov	word ptr es:[bp+ERR_NEXT], 0	;@12731
	jcxz	@@4	;@12737
	push	ds	;@12739
	push	bp	;@1273A
	push	es	;@1273B
	mov	ax, cx	;@1273C
	push	cs	;@1273E
	call	HANDLE_ADDRESS	;@1273F
	push	es	;@12742
	pop	ds	;@12743
	mov	word ptr ds:[bp+ERR_NEXT], dx	;@12744
	pop	es	;@12748
	pop	bp	;@12749
	pop	ds	;@1274A
	jmp	short @@5	;@1274B
@@4:	mov	word ptr ds:[ERROR_LIST_HEAD], dx	;@1274D
@@5:	call	COUNT_ERROR	;@12751
	jmp	@@20	;@12754
@@6:	mov	bx, es	;@12757
	mov	bp, si	;@12759
@@7:	mov	ax, word ptr ds:[ERROR_MERGE_POS]	;@1275B
@@8:	and	ax, ax	;@1275E
	jne	@@9	;@12760
	jmp	@@15	;@12762
@@9:	mov	es, bx	;@12765
	mov	cx, word ptr es:[bp+ERR_LINE]	;@12767
	mov	di, word ptr es:[bp+ERR_SOURCE]	;@1276B
	push	bp	;@1276F
	push	cs	;@12770
	call	HANDLE_ADDRESS	;@12771
	mov	si, bp	;@12774
	pop	bp	;@12776
	mov	ax, word ptr es:[si+ERR_LINE]	;@12777
	mov	dx, word ptr es:[si+ERR_SOURCE]	;@1277B
	push	cs	;@1277F
	call	COMPARE_SOURCE_POSITIONS	;@12780
	ja	@@15	;@12783
	mov	ax, word ptr es:[si+ERR_NEXT]	;@12785
	mov	word ptr ds:[ERROR_MERGE_POS], ax	;@12788
	jne	@@8	;@1278B
	mov	ax, word ptr es:[si+ERR_CODE]	;@1278D
	mov	dx, word ptr es:[si+ERR_ARG]	;@12791
	mov	cx, es	;@12795
	mov	es, bx	;@12797
	cmp	ax, word ptr es:[bp+ERR_CODE]	;@12799
	jne	@@7	;@1279D
	test	ax, 1800h	;@1279F
	je	@@10	;@127A2
	cmp	dx, word ptr es:[bp+ERR_ARG]	;@127A4
	jne	@@7	;@127A8
@@10:	push	bp	;@127AA
	mov	es, cx	;@127AB
	mov	bp, si	;@127AD
	push	bp	;@127AF
	push	es	;@127B0
	mov	dx, word ptr es:[bp+ERR_PREV]	;@127B1
	mov	cx, word ptr es:[bp+ERR_NEXT]	;@127B5
	jcxz	@@11	;@127B9
	push	ds	;@127BB
	mov	ax, cx	;@127BC
	push	cs	;@127BE
	call	HANDLE_ADDRESS	;@127BF
	push	es	;@127C2
	pop	ds	;@127C3
	mov	word ptr ds:[bp+ERR_PREV], dx	;@127C4
	pop	ds	;@127C8
	jmp	short @@12	;@127C9
@@11:	mov	word ptr ds:[ERROR_LIST_TAIL], dx	;@127CB
@@12:	and	dx, dx	;@127CF
	je	@@13	;@127D1
	push	ds	;@127D3
	mov	ax, dx	;@127D4
	push	cs	;@127D6
	call	HANDLE_ADDRESS	;@127D7
	push	es	;@127DA
	pop	ds	;@127DB
	mov	word ptr ds:[bp+ERR_NEXT], cx	;@127DC
	pop	ds	;@127E0
	jmp	short @@14	;@127E1
@@13:	mov	word ptr ds:[ERROR_LIST_HEAD], cx	;@127E3
@@14:	pop	es	;@127E7
	pop	bp	;@127E8
	push	cs	;@127E9
	call	ADDRESS_HANDLE	;@127EA
	pop	bp	;@127ED
	mov	dx, 1	;@127EE
	push	cs	;@127F1
	call	FREE_BLOCK	;@127F2
@@15:	mov	cx, word ptr ds:[ERROR_MERGE_POS]	;@127F5
	mov	es, bx	;@127F9
	mov	si, bp	;@127FB
	push	bp	;@127FD
	push	es	;@127FE
	push	cs	;@127FF
	call	ADDRESS_HANDLE	;@12800
	mov	dx, ax	;@12803
	jcxz	@@16	;@12805
	push	ds	;@12807
	mov	ax, cx	;@12808
	push	cs	;@1280A
	call	HANDLE_ADDRESS	;@1280B
	push	es	;@1280E
	pop	ds	;@1280F
	mov	ax, word ptr ds:[bp+ERR_PREV]	;@12810
	mov	word ptr ds:[bp+ERR_PREV], dx	;@12814
	pop	ds	;@12818
	jmp	short @@17	;@12819
@@16:	mov	ax, word ptr ds:[ERROR_LIST_TAIL]	;@1281B
	mov	word ptr ds:[ERROR_LIST_TAIL], dx	;@1281E
@@17:	and	ax, ax	;@12822
	je	@@18	;@12824
	push	ds	;@12826
	push	cs	;@12827
	call	HANDLE_ADDRESS	;@12828
	push	es	;@1282B
	pop	ds	;@1282C
	mov	word ptr ds:[bp+ERR_NEXT], dx	;@1282D
	pop	ds	;@12831
	jmp	short @@19	;@12832
@@18:	mov	word ptr ds:[ERROR_LIST_HEAD], dx	;@12834
@@19:	pop	es	;@12838
	pop	bp	;@12839
	mov	word ptr es:[bp+ERR_PREV], ax	;@1283A
	mov	word ptr es:[bp+ERR_NEXT], cx	;@1283E
	call	COUNT_ERROR	;@12842
@@20:	mov	ax, word ptr ds:[ERROR_LIST_HEAD]	;@12845
	mov	word ptr ds:[NEXT_LISTED_ERROR], ax	;@12848
	test	word ptr es:[si+ERR_CODE], 4000h	;@1284B
	je	@@21	;@12851
	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Ah	;@12853
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@12858
	stc	;@1285C
	retf	;@1285D
@@21:	pop	si	;@1285E
	pop	di	;@1285F
	pop	ax	;@12860
	pop	bp	;@12861
	pop	es	;@12862
	retf	;@12863

; ERRORS_REWIND: start from the first recorded error again, both for merging the next pass's
; errors (ERROR_MERGE_POS) and for putting them in the listing (NEXT_LISTED_ERROR).
ERRORS_REWIND:	mov	ax, word ptr ds:[ERROR_LIST_HEAD]	;@12864
	mov	word ptr ds:[ERROR_MERGE_POS], ax	;@12867
	mov	word ptr ds:[NEXT_LISTED_ERROR], ax	;@1286A
	retf	;@1286D

; REPORT_ERRORS_HERE: put the recorded errors of the current line into the listing (FORMAT_ERROR,
; LIST_ERROR_TEXT), passing over those of earlier lines unlisted and stopping at the first of a
; later line; NEXT_LISTED_ERROR moved on.
REPORT_ERRORS_HERE:	mov	cx, word ptr ds:[NEXT_LISTED_ERROR]	;@1286E
@@1:	jcxz	@@3	;@12872
	mov	ax, cx	;@12874
	push	cs	;@12876
	call	HANDLE_ADDRESS	;@12877
	mov	si, bp	;@1287A
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@1287C
	mov	dx, word ptr ds:[LINE_SOURCE]	;@1287F
	mov	cx, word ptr es:[si+ERR_LINE]	;@12883
	mov	di, word ptr es:[si+ERR_SOURCE]	;@12887
	push	cs	;@1288B
	call	COMPARE_SOURCE_POSITIONS	;@1288C
	jb	@@3	;@1288F
	jne	@@2	;@12891
	push	es	;@12893
	push	si	;@12894
	call	FORMAT_ERROR	;@12895
	mov	si, ERRORS_TO_REPORT+02h	;@12898
	push	cs	;@1289B
	call	LIST_ERROR_TEXT	;@1289C
	pop	si	;@1289F
	pop	es	;@128A0
@@2:	mov	cx, word ptr es:[si+ERR_NEXT]	;@128A1
	mov	word ptr ds:[NEXT_LISTED_ERROR], cx	;@128A4
	jmp	@@1	;@128A8
@@3:	retf	;@128AA

; REPORT_ERRORS: report the recorded errors, each through PRINT_ERROR and the routine SI
; ([ERROR_PRINT_ROUTINE]), at most MAX_RECORDED_MESSAGES messages and MAX_RECORDED_ERRORS errors
; (warnings not counted); past a limit, error 56h ("Too many errors or warnings") at that place,
; then only the fatal ones.
REPORT_ERRORS:	mov	word ptr ds:[ERROR_PRINT_ROUTINE], si	;@128AB
	mov	ax, word ptr ds:[MAX_RECORDED_MESSAGES]	;@128AF
	mov	word ptr ds:[MESSAGES_TO_REPORT], ax	;@128B2
	mov	ax, word ptr ds:[MAX_RECORDED_ERRORS]	;@128B5
	mov	word ptr ds:[ERRORS_TO_REPORT], ax	;@128B8
	mov	cx, word ptr ds:[ERROR_LIST_HEAD]	;@128BB
@@1:	jcxz	@@3	;@128BF
	mov	ax, cx	;@128C1
	push	cs	;@128C3
	call	HANDLE_ADDRESS	;@128C4
	mov	si, bp	;@128C7
	cmp	word ptr ds:[MESSAGES_TO_REPORT], 0	;@128C9
	je	@@4	;@128CE
	test	word ptr es:[si+ERR_CODE], 8000h	;@128D0
	jne	@@2	;@128D6
	cmp	word ptr ds:[ERRORS_TO_REPORT], 0	;@128D8
	je	@@4	;@128DD
	dec	word ptr ds:[ERRORS_TO_REPORT]	;@128DF
@@2:	dec	word ptr ds:[MESSAGES_TO_REPORT]	;@128E3
	push	es	;@128E7
	push	si	;@128E8
	call	PRINT_ERROR	;@128E9
	pop	si	;@128EC
	pop	es	;@128ED
	mov	cx, word ptr es:[si+ERR_NEXT]	;@128EE
	jmp	@@1	;@128F1
@@3:	retf	;@128F3
@@4:	push	es	;@128F4
	push	si	;@128F5
	mov	ax, 1	;@128F6
	mov	cx, ax	;@128F9
	push	cs	;@128FB
	call	ALLOC_BLOCK	;@128FC
	push	cs	;@128FF
	call	HANDLE_ADDRESS	;@12900
	mov	si, bp	;@12903
	mov	word ptr es:[si+ERR_CODE], 56h	;@12905
	pop	bx	;@1290B
	pop	ds	;@1290C
	mov	ax, word ptr [bx+ERR_LINE]	;@1290D
	mov	word ptr es:[si+ERR_LINE], ax	;@12910
	mov	ax, word ptr [bx+ERR_SOURCE]	;@12914
	mov	word ptr es:[si+ERR_SOURCE], ax	;@12917
	push	ds	;@1291B
	push	bx	;@1291C
	push	ss	;@1291D
	pop	ds	;@1291E
	push	es	;@1291F
	push	si	;@12920
	call	PRINT_ERROR	;@12921
	pop	si	;@12924
	pop	es	;@12925
	mov	bp, si	;@12926
	push	cs	;@12928
	call	ADDRESS_HANDLE	;@12929
	mov	dx, 1	;@1292C
	push	cs	;@1292F
	call	FREE_BLOCK	;@12930
	pop	si	;@12933
	pop	es	;@12934
@@5:	test	word ptr es:[si+ERR_CODE], 4000h	;@12935
	je	@@6	;@1293B
	push	es	;@1293D
	push	si	;@1293E
	call	PRINT_ERROR	;@1293F
	pop	si	;@12942
	pop	es	;@12943
@@6:	mov	ax, word ptr es:[si+ERR_NEXT]	;@12944
	and	ax, ax	;@12947
	je	@@3	;@12949
	push	cs	;@1294B
	call	HANDLE_ADDRESS	;@1294C
	mov	si, bp	;@1294F
	jmp	@@5	;@12951

; ERROR_SOURCE_LINE: (/z) the source line an error belongs to, read again from its file.
ERROR_SOURCE_LINE:	push	es	;@12953
	push	si	;@12954
	mov	dx, word ptr es:[si+ERR_SOURCE]	;@12955
	mov	ax, word ptr es:[si+ERR_LINE]	;@12959
	push	cs	;@1295D
	call	SOURCE_FILE_LINE	;@1295E
	and	dx, dx	;@12961
	je	@@3	;@12963
	push	cs	;@12965
	call	SOURCE_GOTO_LINE	;@12966
	mov	di, ERRORS_TO_REPORT+02h	;@12969
	mov	cx, 100h	;@1296C
	push	cs	;@1296F
	call	FAR_READ_SOURCE_LINE	;@12970
	push	ds	;@12973
	pop	es	;@12974
	mov	si, ERRORS_TO_REPORT+02h	;@12975
	mov	di, si	;@12978
@@1:	lodsb	;@1297A
	cmp	al, 0Dh	;@1297B
	je	@@4	;@1297D
	cmp	al, 9	;@1297F
	je	@@2	;@12981
	cmp	al, 20h	;@12983
	jb	@@1	;@12985
@@2:	stosb	;@12987
	jmp	@@1	;@12988
@@3:	push	ds	;@1298A
	pop	es	;@1298B
	mov	di, ERRORS_TO_REPORT+02h	;@1298C
@@4:	xor	al, al	;@1298F
	stosb	;@12991
	pop	si	;@12992
	pop	es	;@12993
	ret	;@12994

; FORMAT_ERROR: the error ES:SI's message line at 4F04h: its kind's prefix (fatal 4000h, warning
; 8000h, else error), the file and line, the macro and its line when the error is inside a macro
; expansion, and the message (01h and a pointer to it), followed by the symbol's name (code
; 1000h), a source's name (2000h) or " by n bytes" (800h) from its operands; ended by 0, DI just
; past it.
FORMAT_ERROR:	mov	bp, si	;@12995
	mov	bx, ERRORS_TO_REPORT+02h	;@12997
	test	word ptr es:[bp+ERR_CODE], 4000h	;@1299A
	mov	si, FATAL_PREFIX	;@129A0
	jne	@@1	;@129A3
	test	word ptr es:[bp+ERR_CODE], 8000h	;@129A5
	mov	si, ERROR_PREFIX	;@129AB
	je	@@1	;@129AE
	mov	si, WARNING_PREFIX	;@129B0
@@1:	call	APPEND_STRING_BX	;@129B3
	push	es	;@129B6
	push	bp	;@129B7
	mov	ax, word ptr es:[bp+ERR_LINE]	;@129B8
	mov	dx, word ptr es:[bp+ERR_SOURCE]	;@129BC
	push	cs	;@129C0
	call	SOURCE_FILE_LINE	;@129C1
	push	ax	;@129C4
	push	cs	;@129C5
	call	SOURCE_CONTEXT_NAME	;@129C6
	pop	ax	;@129C9
	call	APPEND_SOURCE_PLACE	;@129CA
	pop	bp	;@129CD
	pop	es	;@129CE
	push	es	;@129CF
	push	bp	;@129D0
	mov	ax, word ptr es:[bp+ERR_LINE]	;@129D1
	mov	dx, word ptr es:[bp+ERR_SOURCE]	;@129D5
	push	ax	;@129D9
	push	cs	;@129DA
	call	SOURCE_CONTEXT_NAME	;@129DB
	pop	ax	;@129DE
	and	dl, dl	;@129DF
	je	@@2	;@129E1
	call	APPEND_SOURCE_PLACE	;@129E3
@@2:	pop	bp	;@129E6
	pop	es	;@129E7
	mov	ax, word ptr es:[bp+ERR_CODE]	;@129E8
	and	ax, 7FFh	;@129EC
	shl	ax, 1	;@129EF
	mov	si, ax	;@129F1
	mov	si, word ptr [si+ERROR_MESSAGES]	;@129F3
	mov	byte ptr [bx], 1	;@129F7
	inc	bx	;@129FA
	mov	word ptr [bx], si	;@129FB
	add	bx, 2	;@129FD
	test	word ptr es:[bp+ERR_CODE], 1000h	;@12A00
	je	@@3	;@12A06
	mov	si, COLON_SPACE_TEXT	;@12A08
	call	APPEND_STRING_BX	;@12A0B
	push	es	;@12A0E
	push	bp	;@12A0F
	mov	ax, word ptr es:[bp+ERR_ARG]	;@12A10
	push	cs	;@12A14
	call	HANDLE_ADDRESS	;@12A15
	call	far ptr FAR_SYMBOL_NAME_2	;@12A18
	call	APPEND_TRIMMED	;@12A1D
	pop	bp	;@12A20
	pop	es	;@12A21
	jmp	short @@6	;@12A22
@@3:	test	word ptr es:[bp+ERR_CODE], 2000h	;@12A24
	je	@@4	;@12A2A
	mov	si, COLON_SPACE_TEXT	;@12A2C
	call	APPEND_STRING_BX	;@12A2F
	push	es	;@12A32
	push	bp	;@12A33
	mov	dx, word ptr es:[bp+ERR_ARG]	;@12A34
	push	cs	;@12A38
	call	SOURCE_CONTEXT_NAME	;@12A39
	mov	si, di	;@12A3C
	call	APPEND_ES_STRING	;@12A3E
	pop	bp	;@12A41
	pop	es	;@12A42
	jmp	short @@6	;@12A43
@@4:	test	word ptr es:[bp+ERR_CODE], 800h	;@12A45
	je	@@6	;@12A4B
	mov	si, BY_TEXT	;@12A4D
	call	APPEND_STRING_BX	;@12A50
	mov	cx, word ptr es:[bp+ERR_ARG2]	;@12A53
	jcxz	@@5	;@12A57
	mov	ax, cx	;@12A59
	call	APPEND_HEX_WORD	;@12A5B
@@5:	mov	ax, word ptr es:[bp+ERR_ARG]	;@12A5E
	call	APPEND_HEX_WORD	;@12A62
	mov	si, H_BYTES_TEXT	;@12A65
	call	APPEND_STRING_BX	;@12A68
@@6:	mov	byte ptr [bx], 0	;@12A6B
	inc	bx	;@12A6E
	mov	di, bx	;@12A6F
	ret	;@12A71

; APPEND_SOURCE_PLACE: append to the message line at [BX] the zero-ended name at ES:DI, then "(n)
; " where n is AX+1 (AX is a zero-based line), or ": " when ES is DGROUP (the "Command line" text
; from SOURCE_CONTEXT_NAME). BX is left past the text.
APPEND_SOURCE_PLACE:	mov	cx, ax	;@12A72
	mov	si, di	;@12A74
	call	APPEND_ES_STRING	;@12A76
	mov	ax, es	;@12A79
	mov	si, ds	;@12A7B
	cmp	ax, si	;@12A7D
	mov	al, 3Ah	;@12A7F
	je	@@1	;@12A81
	mov	byte ptr [bx], 28h	;@12A83
	inc	bx	;@12A86
	mov	ax, cx	;@12A87
	inc	ax	;@12A89
	call	APPEND_DECIMAL	;@12A8A
	mov	al, 29h	;@12A8D
@@1:	mov	byte ptr [bx], al	;@12A8F
	inc	bx	;@12A91
	mov	byte ptr [bx], 20h	;@12A92
	inc	bx	;@12A95
	ret	;@12A96

; APPEND_HEX_WORD, APPEND_DECIMAL: AX in hex, or in decimal, at [BX] on.
APPEND_HEX_WORD:	xchg	al, ah	;@12A97
	call	@@1	;@12A99
	mov	al, ah	;@12A9C
@@1:	mov	ch, al	;@12A9E
	mov	cl, 4	;@12AA0
	shr	al, cl	;@12AA2
	call	@@2	;@12AA4
	mov	al, ch	;@12AA7
	and	al, 0Fh	;@12AA9
@@2:	add	al, 30h	;@12AAB
	cmp	al, 39h	;@12AAD
	jbe	@@3	;@12AAF
	add	al, 7	;@12AB1
@@3:	mov	byte ptr [bx], al	;@12AB3
	inc	bx	;@12AB5
	ret	;@12AB6
APPEND_DECIMAL:	mov	ch, 30h	;@12AB7
	mov	si, 2710h	;@12AB9
	call	@@1	;@12ABC
	mov	si, 3E8h	;@12ABF
	call	@@1	;@12AC2
	mov	si, 64h	;@12AC5
	call	@@1	;@12AC8
	mov	si, 0Ah	;@12ACB
	call	@@1	;@12ACE
	mov	si, 1	;@12AD1
	mov	ch, 0FFh	;@12AD4
@@1:	mov	cl, 2Fh	;@12AD6
@@2:	inc	cl	;@12AD8
	sub	ax, si	;@12ADA
	jae	@@2	;@12ADC
	add	ax, si	;@12ADE
	cmp	cl, ch	;@12AE0
	je	@@3	;@12AE2
	mov	ch, 0FFh	;@12AE4
	mov	byte ptr [bx], cl	;@12AE6
	inc	bx	;@12AE8
@@3:	ret	;@12AE9

; APPEND_ES_STRING, APPEND_STRING_BX: copy the zero-ended string at ES:SI (or DS:SI) to [BX] on,
; BX left at its end (for building a message line).
APPEND_ES_STRING:	mov	al, byte ptr es:[si]	;@12AEA
	and	al, al	;@12AED
	je	APPEND_STRING_BX_RET	;@12AEF
	mov	byte ptr [bx], al	;@12AF1
	inc	bx	;@12AF3
	inc	si	;@12AF4
	jmp	APPEND_ES_STRING	;@12AF5
APPEND_STRING_BX:	mov	al, byte ptr [si]	;@12AF7
	and	al, al	;@12AF9
	je	APPEND_STRING_BX_RET	;@12AFB
	mov	byte ptr [bx], al	;@12AFD
	inc	bx	;@12AFF
	inc	si	;@12B00
	jmp	APPEND_STRING_BX	;@12B01

; APPEND_STRING_BX_RET: return: a jump island placed after APPEND_STRING_BX.
APPEND_STRING_BX_RET:	ret	;@12B03

; APPEND_TRIMMED: the CX characters at ES:DI to [BX] on, without leading blanks, controls as
; blanks.
APPEND_TRIMMED:	jcxz	@@4	;@12B04
@@1:	mov	al, byte ptr es:[di]	;@12B06
	cmp	al, 21h	;@12B09
	jae	@@3	;@12B0B
	inc	di	;@12B0D
	loop	@@1	;@12B0E
	ret	;@12B10
@@2:	mov	al, byte ptr es:[di]	;@12B11
	cmp	al, 20h	;@12B14
	jae	@@3	;@12B16
	mov	al, 20h	;@12B18
@@3:	mov	byte ptr [bx], al	;@12B1A
	inc	bx	;@12B1C
	inc	di	;@12B1D
	loop	@@2	;@12B1E
@@4:	ret	;@12B20

; COUNT_ERROR: count the error record ES:SI. RECORDED_MESSAGE_COUNT goes up by one, and so does
; RECORDED_ERROR_COUNT unless ERR_CODE has 8000h (a warning). Each count is kept no higher than
; its most allowed (MAX_RECORDED_MESSAGES, MAX_RECORDED_ERRORS).
COUNT_ERROR:	inc	word ptr ds:[RECORDED_MESSAGE_COUNT]	;@12B21
	mov	ax, word ptr ds:[MAX_RECORDED_MESSAGES]	;@12B25
	cmp	ax, word ptr ds:[RECORDED_MESSAGE_COUNT]	;@12B28
	jae	@@1	;@12B2C
	mov	word ptr ds:[RECORDED_MESSAGE_COUNT], ax	;@12B2E
@@1:	test	word ptr es:[si+ERR_CODE], 8000h	;@12B31
	jne	@@2	;@12B37
	inc	word ptr ds:[RECORDED_ERROR_COUNT]	;@12B39
	mov	ax, word ptr ds:[MAX_RECORDED_ERRORS]	;@12B3D
	cmp	ax, word ptr ds:[RECORDED_ERROR_COUNT]	;@12B40
	jae	@@2	;@12B44
	mov	word ptr ds:[RECORDED_ERROR_COUNT], ax	;@12B46
@@2:	ret	;@12B49

; PRINT_ERROR: one recorded error: its source line under /z, then the message line, through
; the routine at [ERROR_PRINT_ROUTINE].
PRINT_ERROR:	test	word ptr ds:[OPTION_FLAGS], 2000h	;@12B4A
	je	@@1	;@12B50
	call	ERROR_SOURCE_LINE	;@12B52
	mov	bx, ERRORS_TO_REPORT+02h	;@12B55
	mov	cx, 0FFFFh	;@12B58
	sub	di, bx	;@12B5B
	push	es	;@12B5D
	push	si	;@12B5E
	call	word ptr ds:[ERROR_PRINT_ROUTINE]	;@12B5F
	pop	si	;@12B63
	pop	es	;@12B64
@@1:	push	si	;@12B65
	call	FORMAT_ERROR	;@12B66
	pop	si	;@12B69
	push	di	;@12B6A
	push	word ptr es:[si+ERR_CODE]	;@12B6B
	mov	ax, word ptr es:[si+ERR_LINE]	;@12B6F
	mov	dx, word ptr es:[si+ERR_SOURCE]	;@12B73
	push	cs	;@12B77
	call	SOURCE_FILE_LINE	;@12B78
	pop	cx	;@12B7B
	pop	di	;@12B7C
	mov	bx, ERRORS_TO_REPORT+02h	;@12B7D
	sub	di, bx	;@12B80
	jmp	word ptr ds:[ERROR_PRINT_ROUTINE]	;@12B82

; OBJ_INIT: an empty object module.
OBJ_INIT:	xor	ax, ax	;@12B86
	mov	word ptr ds:[OBJ_POOL_LEFT], ax	;@12B88
	mov	word ptr ds:[OBJ_ITEM_HEAD], ax	;@12B8B
	mov	word ptr ds:[OBJ_ITEM_TAIL], ax	;@12B8E
	mov	word ptr ds:[OBJ_DATA_BLOCK], ax	;@12B91
	mov	word ptr ds:[DEBUG_STREAM_BLOCK], ax	;@12B94
	mov	word ptr ds:[LINE_SEGMENT], ax	;@12B97
	mov	word ptr ds:[NEXT_TYPE_INDEX], 1Fh	;@12B9A
	retf	;@12BA0

; NEW_OBJ_RECORD_FIELD, NEW_OBJ_STRUC_MEMBER, NEW_OBJ_STRUC_TYPE, NEW_OBJ_UNION_TYPE: object items
; for Turbo Debugger's type information: a record's field (kind 18h), a structure's member (17h), a
; structure or record type (19h), a union type (1Ah).
NEW_OBJ_RECORD_FIELD:	push	bp	;@12BA1
	call	NEW_OBJ_ITEM	;@12BA2
	mov	byte ptr es:[bp+OBJ_KIND], 18h	;@12BA5
	mov	byte ptr es:[bp+OFLD_WIDTH], bl	;@12BAA
	pop	word ptr es:[bp+OBJ_INDEX]	;@12BAE
	retf	;@12BB2
NEW_OBJ_STRUC_MEMBER:	push	bp	;@12BB3
	call	NEW_OBJ_ITEM	;@12BB4
	mov	byte ptr es:[bp+OBJ_KIND], 17h	;@12BB7
	mov	word ptr es:[bp+OMEM_OFFSET], si	;@12BBC
	mov	word ptr es:[bp+OMEM_OFFSET_HIGH], di	;@12BC0
	pop	word ptr es:[bp+OBJ_INDEX]	;@12BC4
	retf	;@12BC8
NEW_OBJ_STRUC_TYPE:	push	bp	;@12BC9
	call	NEW_OBJ_ITEM	;@12BCA
	mov	byte ptr es:[bp+OBJ_KIND], 19h	;@12BCD
	mov	word ptr es:[bp+OSTR_SIZE], si	;@12BD2
	mov	word ptr es:[bp+OSTR_SIZE_HIGH], di	;@12BD6
	pop	word ptr es:[bp+OBJ_INDEX]	;@12BDA
	retf	;@12BDE
NEW_OBJ_UNION_TYPE:	push	bp	;@12BDF
	call	NEW_OBJ_ITEM	;@12BE0
	mov	byte ptr es:[bp+OBJ_KIND], 1Ah	;@12BE3
	mov	word ptr es:[bp+OSTR_SIZE], si	;@12BE8
	mov	word ptr es:[bp+OSTR_SIZE_HIGH], di	;@12BEC
	pop	word ptr es:[bp+OBJ_INDEX]	;@12BF0
	retf	;@12BF4

; STREAM_NOTE_LINE, STREAM_NOTE_QDEBUG_LINE: a line number noted: STREAM_NOTE_LINE in the line
; stream (DEBUG_STREAM_BLOCK, items of kind 4): a full entry (a 0 byte, file, segment, group,
; offset as two words, line) or, when the file, segment and group are the same and the line is
; 1-0Fh and the offset 0-0Fh past the last, one byte (line step << 4 | offset step), nothing when
; the line is unchanged; STREAM_NOTE_QDEBUG_LINE (below) in the debug entry stream.
STREAM_NOTE_LINE:	cmp	word ptr ds:[DEBUG_STREAM_BLOCK], 0	;@12BF5
	je	@@5	;@12BFA
@@1:	cmp	cx, word ptr ds:[LINE_SEGMENT]	;@12BFC
	jne	@@8	;@12C00
	cmp	bp, word ptr ds:[LINE_GROUP]	;@12C02
	jne	@@8	;@12C06
	cmp	ax, word ptr ds:[LINE_SOURCE_FILE]	;@12C08
	jne	@@8	;@12C0C
	sub	di, word ptr ds:[LINE_NUMBER]	;@12C0E
	je	@@4	;@12C12
	cmp	di, 0Fh	;@12C14
	ja	@@7	;@12C17
	sub	bx, word ptr ds:[LINE_OFFSET]	;@12C19
	sbb	dx, word ptr ds:[LINE_OFFSET+2]	;@12C1D
	jne	@@6	;@12C21
	cmp	bx, 0Fh	;@12C23
	ja	@@6	;@12C26
	add	word ptr ds:[LINE_NUMBER], di	;@12C28
	add	word ptr ds:[LINE_OFFSET], bx	;@12C2C
	adc	word ptr ds:[LINE_OFFSET+2], dx	;@12C30
	mov	ax, di	;@12C34
	mov	cl, 4	;@12C36
	shl	al, cl	;@12C38
	or	al, bl	;@12C3A
@@2:	push	ax	;@12C3C
	mov	ax, word ptr ds:[DEBUG_STREAM_BLOCK]	;@12C3D
	push	cs	;@12C40
	call	HANDLE_ADDRESS	;@12C41
	pop	ax	;@12C44
	mov	di, word ptr es:[bp+SENT_USED]	;@12C45
	cmp	di, 3FFh	;@12C49
	ja	@@10	;@12C4D
	add	di, bp	;@12C4F
	stosb	;@12C51
@@3:	sub	di, bp	;@12C52
	mov	word ptr es:[bp+SENT_USED], di	;@12C54
@@4:	retf	;@12C58
@@5:	push	ax	;@12C59
	call	@@12	;@12C5A
	pop	ax	;@12C5D
	jmp	@@1	;@12C5E
@@6:	add	bx, word ptr ds:[LINE_OFFSET]	;@12C60
	adc	dx, word ptr ds:[LINE_OFFSET+2]	;@12C64
@@7:	add	di, word ptr ds:[LINE_NUMBER]	;@12C68
@@8:	mov	word ptr ds:[LINE_SOURCE_FILE], ax	;@12C6C
	mov	word ptr ds:[LINE_SEGMENT], cx	;@12C6F
	mov	word ptr ds:[LINE_GROUP], bp	;@12C73
	mov	word ptr ds:[LINE_OFFSET], bx	;@12C77
	mov	word ptr ds:[LINE_OFFSET+2], dx	;@12C7B
	mov	word ptr ds:[LINE_NUMBER], di	;@12C7F
@@9:	push	di	;@12C83
	push	bp	;@12C84
	push	ax	;@12C85
	mov	ax, word ptr ds:[DEBUG_STREAM_BLOCK]	;@12C86
	push	cs	;@12C89
	call	HANDLE_ADDRESS	;@12C8A
	mov	di, word ptr es:[bp+SENT_USED]	;@12C8D
	cmp	di, 3F3h	;@12C91
	ja	@@11	;@12C95
	add	di, bp	;@12C97
	xor	al, al	;@12C99
	stosb	;@12C9B
	pop	ax	;@12C9C
	stosw	;@12C9D
	mov	ax, cx	;@12C9E
	stosw	;@12CA0
	pop	ax	;@12CA1
	stosw	;@12CA2
	mov	ax, bx	;@12CA3
	stosw	;@12CA5
	mov	ax, dx	;@12CA6
	stosw	;@12CA8
	pop	ax	;@12CA9
	stosw	;@12CAA
	jmp	@@3	;@12CAB
@@10:	push	ax	;@12CAD
	call	OBJ_DATA_CLOSE_2	;@12CAE
	call	@@12	;@12CB1
	pop	ax	;@12CB4
	jmp	@@2	;@12CB5
@@11:	push	cx	;@12CB7
	push	dx	;@12CB8
	call	OBJ_DATA_CLOSE_2	;@12CB9
	pop	dx	;@12CBC
	pop	cx	;@12CBD
	call	@@12	;@12CBE
	pop	ax	;@12CC1
	pop	bp	;@12CC2
	pop	di	;@12CC3
	jmp	@@9	;@12CC4
@@12:	push	cx	;@12CC6
	push	dx	;@12CC7
	mov	dx, 40h	;@12CC8
	call	OBJ_ALLOC	;@12CCB
	pop	dx	;@12CCE
	pop	cx	;@12CCF
	mov	word ptr ds:[DEBUG_STREAM_BLOCK], ax	;@12CD0
	push	es	;@12CD3
	push	bp	;@12CD4
	push	cs	;@12CD5
	call	HANDLE_ADDRESS	;@12CD6
	mov	byte ptr es:[bp+OBJ_KIND], 4	;@12CD9
	mov	byte ptr es:[bp+SENT_PARAS], 40h	;@12CDE
	mov	word ptr es:[bp+SENT_USED], 8	;@12CE3
	pop	bp	;@12CE9
	pop	es	;@12CEA
	ret	;@12CEB

; DEBUG_ENTRY_COMMENT, DEBUG_ENTRY_LOCALS, DEBUG_ENTRY_LOCALS_2, DEBUG_ENTRY_LOCALS_3,
; DEBUG_ENTRY_BEGIN_SCOPE, DEBUG_ENTRY_END_SCOPE, DEBUG_ENTRY_COMMENT_END: entries of the debug
; entry stream (object items of kind 5, written by WRITE_DEBUG_STREAMS through
; DEBUG_STREAM_HANDLERS), by kind (the entry's first byte): 0 a ?DEBUG C record's text (handle AX,
; length CL), 1 its end, 4 a scope begins, 5 a scope ends, 6-8 local symbols.
DEBUG_ENTRY_COMMENT:	push	ax	;@12CEC
	push	cx	;@12CED
	mov	cx, 4	;@12CEE
	call	OBJ_DATA_ROOM	;@12CF1
	pop	cx	;@12CF4
	pop	bx	;@12CF5
	mov	al, 0	;@12CF6
	stosb	;@12CF8
	mov	ax, bx	;@12CF9
	stosw	;@12CFB
	mov	al, cl	;@12CFC
	stosb	;@12CFE
	retf	;@12CFF
DEBUG_ENTRY_LOCALS:	push	di	;@12D00
	push	cx	;@12D01
	push	ax	;@12D02
	mov	cx, 0Fh	;@12D03
	call	OBJ_DATA_ROOM	;@12D06
	mov	al, 6	;@12D09
	stosb	;@12D0B
	pop	ax	;@12D0C
	stosw	;@12D0D
	pop	ax	;@12D0E
	stosw	;@12D0F
	mov	ax, bp	;@12D10
	stosw	;@12D12
	mov	ax, dx	;@12D13
	stosw	;@12D15
	mov	ax, bx	;@12D16
	stosw	;@12D18
	mov	ax, si	;@12D19
	stosw	;@12D1B
	pop	ax	;@12D1C
	stosw	;@12D1D
	retf	;@12D1E
DEBUG_ENTRY_LOCALS_2:	push	di	;@12D1F
	push	cx	;@12D20
	push	ax	;@12D21
	mov	cx, 0Ah	;@12D22
	call	OBJ_DATA_ROOM	;@12D25
	mov	al, 7	;@12D28
	stosb	;@12D2A
	pop	ax	;@12D2B
	stosw	;@12D2C
	pop	ax	;@12D2D
	stosb	;@12D2E
	mov	ax, bp	;@12D2F
	stosw	;@12D31
	mov	ax, si	;@12D32
	stosw	;@12D34
	pop	ax	;@12D35
	stosw	;@12D36
	retf	;@12D37
DEBUG_ENTRY_LOCALS_3:	push	cx	;@12D38
	push	ax	;@12D39
	mov	cx, 6	;@12D3A
	call	OBJ_DATA_ROOM	;@12D3D
	mov	al, 8	;@12D40
	stosb	;@12D42
	pop	ax	;@12D43
	stosw	;@12D44
	pop	ax	;@12D45
	stosb	;@12D46
	mov	ax, bp	;@12D47
	stosw	;@12D49
	retf	;@12D4A

; DEBUG_ENTRY_BEGIN_SCOPE: an entry of kind 4, a scope begins (?DEBUG B, or a PROC with /zi:
; SET_LOCAL_SCOPE_PROC): the data list AX (CURRENT_DATA_LIST) and the location BX:DX; far.
DEBUG_ENTRY_BEGIN_SCOPE:	push	ax	;@12D4B
	mov	cx, 7	;@12D4C
	call	OBJ_DATA_ROOM	;@12D4F
	pop	cx	;@12D52
	mov	al, 4	;@12D53
	stosb	;@12D55
	mov	ax, cx	;@12D56
	stosw	;@12D58
	mov	ax, bx	;@12D59
	stosw	;@12D5B
	mov	ax, dx	;@12D5C
	stosw	;@12D5E
	retf	;@12D5F

; DEBUG_ENTRY_END_SCOPE: an entry of kind 5, a scope ends (?DEBUG E, or ENDP: CLOSE_PROCEDURE): the
; location BX:DX; far.
DEBUG_ENTRY_END_SCOPE:	mov	cx, 5	;@12D60
	call	OBJ_DATA_ROOM	;@12D63
	mov	al, 5	;@12D66
	stosb	;@12D68
	mov	ax, bx	;@12D69
	stosw	;@12D6B
	mov	ax, dx	;@12D6C
	stosw	;@12D6E
	retf	;@12D6F

; DEBUG_ENTRY_COMMENT_END: a one-byte entry of kind 1 in the debug entry stream (OBJ_DATA_ROOM).
; It marks the end of a ?DEBUG C record (QDEBUG_DATA_ENTRY), where STREAM_COMMENT_END finishes the
; record; far.
DEBUG_ENTRY_COMMENT_END:	mov	cx, 1	;@12D70
	call	OBJ_DATA_ROOM	;@12D73
	mov	al, 1	;@12D76
	stosb	;@12D78
	retf	;@12D79

; STREAM_NOTE_QDEBUG_LINE: see the comment at STREAM_NOTE_LINE, above.
STREAM_NOTE_QDEBUG_LINE:	cmp	cx, word ptr ds:[LINE_SEGMENT]	;@12D7A
	jne	@@2	;@12D7E
	cmp	bp, word ptr ds:[LINE_GROUP]	;@12D80
	jne	@@2	;@12D84
	mov	ax, di	;@12D86
	sub	ax, word ptr ds:[LINE_NUMBER]	;@12D88
	cmp	ax, 100h	;@12D8C
	jae	@@2	;@12D8F
	sub	bx, word ptr ds:[LINE_OFFSET]	;@12D91
	sbb	dx, word ptr ds:[LINE_OFFSET+2]	;@12D95
	jne	@@1	;@12D99
	cmp	bx, 100h	;@12D9B
	jae	@@1	;@12D9F
	add	word ptr ds:[LINE_NUMBER], ax	;@12DA1
	add	word ptr ds:[LINE_OFFSET], bx	;@12DA5
	adc	word ptr ds:[LINE_OFFSET+2], dx	;@12DA9
	mov	ah, bl	;@12DAD
	mov	bx, ax	;@12DAF
	mov	cx, 3	;@12DB1
	call	OBJ_DATA_ROOM	;@12DB4
	mov	al, 3	;@12DB7
	stosb	;@12DB9
	mov	al, bl	;@12DBA
	stosb	;@12DBC
	mov	al, bh	;@12DBD
	stosb	;@12DBF
	retf	;@12DC0
@@1:	add	bx, word ptr ds:[LINE_OFFSET]	;@12DC1
	adc	dx, word ptr ds:[LINE_OFFSET+2]	;@12DC5
@@2:	mov	word ptr ds:[LINE_NUMBER], di	;@12DC9
	mov	word ptr ds:[LINE_OFFSET], bx	;@12DCD
	mov	word ptr ds:[LINE_OFFSET+2], dx	;@12DD1
	mov	word ptr ds:[LINE_SEGMENT], cx	;@12DD5
	mov	word ptr ds:[LINE_GROUP], bp	;@12DD9
	mov	cx, 0Bh	;@12DDD
	call	OBJ_DATA_ROOM	;@12DE0
	mov	al, 2	;@12DE3
	stosb	;@12DE5
	mov	ax, bp	;@12DE6
	stosw	;@12DE8
	mov	ax, word ptr ds:[LINE_SEGMENT]	;@12DE9
	stosw	;@12DEC
	mov	ax, word ptr ds:[LINE_NUMBER]	;@12DED
	stosw	;@12DF0
	mov	ax, bx	;@12DF1
	stosw	;@12DF3
	mov	ax, dx	;@12DF4
	stosw	;@12DF6
	retf	;@12DF7

; OBJ_DATA_ROOM: room for CX bytes in the open debug entry block (OBJ_DATA_BLOCK, an object item of
; kind 5; a new one past 400h): ES:DI where they go.
OBJ_DATA_ROOM:	push	bp	;@12DF8
	mov	ax, word ptr ds:[OBJ_DATA_BLOCK]	;@12DF9
	and	ax, ax	;@12DFC
	je	@@2	;@12DFE
	push	cs	;@12E00
	call	HANDLE_ADDRESS	;@12E01
	mov	ax, word ptr es:[bp+SENT_USED]	;@12E04
	mov	di, bp	;@12E08
	add	di, ax	;@12E0A
	add	ax, cx	;@12E0C
	cmp	ax, 400h	;@12E0E
	ja	@@1	;@12E11
	mov	word ptr es:[bp+SENT_USED], ax	;@12E13
	pop	bp	;@12E17
	ret	;@12E18
@@1:	push	cx	;@12E19
	push	dx	;@12E1A
	call	OBJ_DATA_CLOSE	;@12E1B
	pop	dx	;@12E1E
	pop	cx	;@12E1F
@@2:	push	cx	;@12E20
	push	dx	;@12E21
	mov	dx, 40h	;@12E22
	call	OBJ_ALLOC	;@12E25
	pop	dx	;@12E28
	pop	cx	;@12E29
	mov	word ptr ds:[OBJ_DATA_BLOCK], ax	;@12E2A
	push	cs	;@12E2D
	call	HANDLE_ADDRESS	;@12E2E
	mov	byte ptr es:[bp+OBJ_KIND], 5	;@12E31
	mov	byte ptr es:[bp+SENT_PARAS], 40h	;@12E36
	mov	word ptr es:[bp+SENT_USED], 8	;@12E3B
	pop	bp	;@12E41
	jmp	OBJ_DATA_ROOM	;@12E42

; OBJ_DATA_CLOSE, OBJ_DATA_CLOSE_2, OBJ_DATA_LINK: the open debug entry block ([OBJ_DATA_BLOCK], or
; the line stream block [DEBUG_STREAM_BLOCK]) closed and linked into the item list.
OBJ_DATA_CLOSE_2:	mov	cx, word ptr ds:[DEBUG_STREAM_BLOCK]	;@12E44
	jcxz	OBJ_DATA_CLOSE_RET	;@12E48
	mov	word ptr ds:[DEBUG_STREAM_BLOCK], 0	;@12E4A
	jmp	short OBJ_DATA_LINK	;@12E50
OBJ_DATA_CLOSE:	mov	cx, word ptr ds:[OBJ_DATA_BLOCK]	;@12E52
	jcxz	OBJ_DATA_CLOSE_RET	;@12E56
	mov	word ptr ds:[OBJ_DATA_BLOCK], 0	;@12E58
; OBJ_DATA_LINK: link the block of handle CX at the end of the object item list ([OBJ_ITEM_TAIL],
; or [OBJ_ITEM_HEAD] when empty): its +0 the old tail, +2 zero.
OBJ_DATA_LINK:	mov	ax, cx	;@12E5E
	push	cs	;@12E60
	call	HANDLE_ADDRESS	;@12E61
	mov	cx, word ptr ds:[OBJ_ITEM_TAIL]	;@12E64
	push	cs	;@12E68
	call	ADDRESS_HANDLE	;@12E69
	mov	dx, ax	;@12E6C
	mov	word ptr ds:[OBJ_ITEM_TAIL], dx	;@12E6E
	mov	word ptr es:[bp+OBJ_PREV], cx	;@12E72
	mov	word ptr es:[bp+OBJ_NEXT], 0	;@12E76
	jcxz	@@1	;@12E7C
	push	ds	;@12E7E
	push	bp	;@12E7F
	push	es	;@12E80
	mov	ax, cx	;@12E81
	push	cs	;@12E83
	call	HANDLE_ADDRESS	;@12E84
	push	es	;@12E87
	pop	ds	;@12E88
	mov	word ptr ds:[bp+OBJ_NEXT], dx	;@12E89
	pop	es	;@12E8D
	pop	bp	;@12E8E
	pop	ds	;@12E8F
	jmp	short OBJ_DATA_CLOSE_RET	;@12E90
@@1:	mov	word ptr ds:[OBJ_ITEM_HEAD], dx	;@12E92
; OBJ_DATA_CLOSE_RET: return: the end of OBJ_DATA_LINK. OBJ_DATA_CLOSE and OBJ_DATA_CLOSE_2 also
; jump here when no block is open (formerly OBJ_DATA_ROOM_RET).
OBJ_DATA_CLOSE_RET:	ret	;@12E96

; NEW_OBJ_DOSSEG, NEW_OBJ_INCLUDELIB, NEW_OBJ_DEPENDENCY, NEW_OBJ_MODULE, NEW_OBJ_GROUP,
; NEW_OBJ_SEGMENT, NEW_OBJ_EXTERN: object items of kinds 10h, 11h, 8, 9, 0Ah, 0 and 0Ch. As for
; NEW_OBJ_ITEM, AX is the handle of the name and CL its length; ES:BP is the item, and AX its
; handle (ADDRESS_HANDLE) except for DOSSEG and INCLUDELIB. A dependency gets the file time BX and
; date DX. A group gets an empty segment list. A segment gets its attributes DL, frame BX and
; class name SI (length CH), with an empty data stream and size 0. An external gets its debug
; type index BP. Far.
NEW_OBJ_DOSSEG:	call	NEW_OBJ_ITEM	;@12E97
	mov	byte ptr es:[bp+OBJ_KIND], 10h	;@12E9A
	retf	;@12E9F
NEW_OBJ_INCLUDELIB:	call	NEW_OBJ_ITEM	;@12EA0
	mov	byte ptr es:[bp+OBJ_KIND], 11h	;@12EA3
	retf	;@12EA8
NEW_OBJ_DEPENDENCY:	call	NEW_OBJ_ITEM	;@12EA9
	mov	byte ptr es:[bp+OBJ_KIND], 8	;@12EAC
	mov	word ptr es:[bp+ODEP_TIME], bx	;@12EB1
	mov	word ptr es:[bp+ODEP_DATE], dx	;@12EB5
	push	cs	;@12EB9
	call	ADDRESS_HANDLE	;@12EBA
	retf	;@12EBD
NEW_OBJ_MODULE:	call	NEW_OBJ_ITEM	;@12EBE
	mov	byte ptr es:[bp+OBJ_KIND], 9	;@12EC1
	push	cs	;@12EC6
	call	ADDRESS_HANDLE	;@12EC7
	retf	;@12ECA
NEW_OBJ_GROUP:	call	NEW_OBJ_ITEM	;@12ECB
	mov	byte ptr es:[bp+OBJ_KIND], 0Ah	;@12ECE
	mov	word ptr es:[bp+OGRP_SEGMENTS], 0	;@12ED3
	push	cs	;@12ED9
	call	ADDRESS_HANDLE	;@12EDA
	retf	;@12EDD
NEW_OBJ_SEGMENT:	call	NEW_OBJ_ITEM	;@12EDE
	mov	byte ptr es:[bp+OBJ_KIND], 0	;@12EE1
	mov	byte ptr es:[bp+OSEG_ATTR], dl	;@12EE6
	mov	word ptr es:[bp+OSEG_FRAME], bx	;@12EEA
	mov	word ptr es:[bp+OSEG_CLASS], si	;@12EEE
	mov	byte ptr es:[bp+OSEG_CLASS_LENGTH], ch	;@12EF2
	xor	ax, ax	;@12EF6
	mov	word ptr es:[bp+OSEG_GROUP_NEXT], ax	;@12EF8
	mov	word ptr es:[bp+OSEG_FIRST], ax	;@12EFC
	mov	word ptr es:[bp+OSEG_LAST], ax	;@12F00
	mov	word ptr es:[bp+OSEG_SIZE], ax	;@12F04
	mov	word ptr es:[bp+OSEG_SIZE_HIGH], ax	;@12F08
	mov	word ptr es:[bp+OSEG_FIXUPS], ax	;@12F0C
	mov	word ptr es:[bp+OSEG_PENDING], ax	;@12F10
	mov	word ptr es:[bp+OSEG_SEARCH], ax	;@12F14
	push	cs	;@12F18
	call	ADDRESS_HANDLE	;@12F19
	retf	;@12F1C
NEW_OBJ_EXTERN:	push	bp	;@12F1D
	call	NEW_OBJ_ITEM	;@12F1E
	mov	byte ptr es:[bp+OBJ_KIND], 0Ch	;@12F21
	pop	word ptr es:[bp+OEXT_TYPE]	;@12F26
	push	cs	;@12F2A
	call	ADDRESS_HANDLE	;@12F2B
	retf	;@12F2E

; NEW_OBJ_COMM, OBJ_WRITE_COMM: a communal variable's object item (kind 0Dh) and its record.
NEW_OBJ_COMM:	push	bp	;@12F2F
	call	NEW_OBJ_ITEM	;@12F30
	mov	byte ptr es:[bp+OBJ_KIND], 0Dh	;@12F33
	pop	word ptr es:[bp+OCOMM_TYPE]	;@12F38
	mov	word ptr es:[bp+OCOMM_COUNT], bx	;@12F3C
	mov	word ptr es:[bp+OCOMM_COUNT_HIGH], dx	;@12F40
	mov	word ptr es:[bp+OCOMM_SIZE], si	;@12F44
	mov	word ptr es:[bp+OCOMM_SIZE_HIGH], di	;@12F48
	mov	byte ptr es:[bp+OCOMM_FAR], ch	;@12F4C
	push	cs	;@12F50
	call	ADDRESS_HANDLE	;@12F51
	retf	;@12F54

; NEW_OBJ_PUBLIC, NEW_OBJ_PUBLICDLL, NEW_OBJ_PUBLIC_REF: an object item (kind 0Bh, 12h or 13h) for a
; public symbol, a PUBLICDLL one, or one only a fixup refers to: its name, segment, group and
; offset.
NEW_OBJ_PUBLIC:	push	bp	;@12F55
	call	NEW_OBJ_ITEM	;@12F56
	mov	byte ptr es:[bp+OBJ_KIND], 0Bh	;@12F59
; NEW_OBJ_PUBLIC_FIELDS: the public item ES:BP's fields filled: DX its segment (OPUB_GROUP), BX its
; group, SI:DI its offset, the stacked word the symbol's number (OPUB_NUMBER).
NEW_OBJ_PUBLIC_FIELDS:	mov	word ptr es:[bp+OPUB_GROUP], dx	;@12F5E
	mov	word ptr es:[bp+OPUB_SEGMENT], bx	;@12F62
	mov	word ptr es:[bp+OPUB_OFFSET], si	;@12F66
	mov	word ptr es:[bp+OPUB_OFFSET_HIGH], di	;@12F6A
	pop	word ptr es:[bp+OPUB_NUMBER]	;@12F6E
	retf	;@12F72
NEW_OBJ_PUBLIC_REF:	push	bp	;@12F73
	call	NEW_OBJ_ITEM	;@12F74
	mov	byte ptr es:[bp+OBJ_KIND], 13h	;@12F77
	jmp	NEW_OBJ_PUBLIC_FIELDS	;@12F7C
NEW_OBJ_PUBLICDLL:	push	bp	;@12F7E
	call	NEW_OBJ_ITEM	;@12F7F
	mov	byte ptr es:[bp+OBJ_KIND], 12h	;@12F82
	jmp	NEW_OBJ_PUBLIC_FIELDS	;@12F87

; NEW_OBJ_LOCALS, NEW_OBJ_LOCALS_2, NEW_OBJ_LOCALS_3, OBJ_WRITE_LOCALS_SEG: object items for Turbo
; Debugger's local symbols (kinds 14h, 15h, 16h), and the writer of kind 14h's.
NEW_OBJ_LOCALS:	push	bp	;@12F89
	call	NEW_OBJ_ITEM	;@12F8A
	mov	byte ptr es:[bp+OBJ_KIND], 14h	;@12F8D
	mov	word ptr es:[bp+OLOC_SEGMENT], bx	;@12F92
	mov	word ptr es:[bp+OLOC_GROUP], dx	;@12F96
	mov	word ptr es:[bp+OLOC_OFFSET], si	;@12F9A
	mov	word ptr es:[bp+OLOC_OFFSET_HIGH], di	;@12F9E
	pop	word ptr es:[bp+OBJ_INDEX]	;@12FA2
	retf	;@12FA6
NEW_OBJ_LOCALS_2:	push	bp	;@12FA7
	call	NEW_OBJ_ITEM	;@12FA8
	mov	byte ptr es:[bp+OBJ_KIND], 15h	;@12FAB
	mov	word ptr es:[bp+OLOC_OFFSET], si	;@12FB0
	mov	word ptr es:[bp+OLOC_OFFSET_HIGH], di	;@12FB4
	pop	word ptr es:[bp+OBJ_INDEX]	;@12FB8
	retf	;@12FBC
NEW_OBJ_LOCALS_3:	push	bp	;@12FBD
	call	NEW_OBJ_ITEM	;@12FBE
	mov	byte ptr es:[bp+OBJ_KIND], 16h	;@12FC1
	pop	word ptr es:[bp+OBJ_INDEX]	;@12FC6
	retf	;@12FCA

; NEW_OBJ_MODEND: the object item (kind 0Eh) for END and its start address. AL is the MODEND type,
; kept at +5: 0 for no start address, 0C1h with one (NOTE_START_ADDRESS). The start address BX:DX
; goes to +6 and +8, and its frame and target object items SI and DI (from SYMBOL_OBJ_ITEM) to +0Ah
; and +0Ch, over the name fields; far.
NEW_OBJ_MODEND:	mov	cx, ax	;@12FCB
	call	NEW_OBJ_ITEM	;@12FCD
	mov	byte ptr es:[bp+OBJ_KIND], 0Eh	;@12FD0
	mov	word ptr es:[bp+OMOD_OFFSET], bx	;@12FD5
	mov	word ptr es:[bp+OMOD_OFFSET_HIGH], dx	;@12FD9
	mov	word ptr es:[bp+OMOD_FRAME], si	;@12FDD
	mov	word ptr es:[bp+OMOD_TARGET], di	;@12FE1
	mov	byte ptr es:[bp+OMOD_TYPE], cl	;@12FE5
	retf	;@12FE9

; FLUSH_ALL_SEGMENTS, FLUSH_ALL_SEGMENTS_2: every segment's pending data entries (after the open data
; blocks are closed), or its pending fixups, moved into its stream.
FLUSH_ALL_SEGMENTS:	call	OBJ_DATA_CLOSE	;@12FEA
	call	OBJ_DATA_CLOSE_2	;@12FED
	mov	al, 0	;@12FF0
	mov	bx, offset SEGMENT_FLUSH_PENDING	;@12FF2
	call	FOR_EACH_OF_KIND_2	;@12FF5
	retf	;@12FF8
; FLUSH_ALL_SEGMENTS_2: every segment's pending fixups moved into its stream
; (SEGMENT_FLUSH_FIXUPS through FOR_EACH_OF_KIND_2).
FLUSH_ALL_SEGMENTS_2:	mov	al, 0	;@12FF9
	mov	bx, offset SEGMENT_FLUSH_FIXUPS	;@12FFB
	call	FOR_EACH_OF_KIND_2	;@12FFE
	retf	;@13001

; SEGMENT_MOVE_TO, SEGMENT_ORG_ENTRY: the location in the data list AX (CURRENT_DATA_LIST) moves.
; SEGMENT_MOVE_TO (ORG; closing a segment or structure) raises the list's size (+10h, +12h) to
; DI:SI, the location being left, if that is larger. Outside the end-of-pass replay (PASS_FLAGS
; bit 1), it first flushes the list's pending entries when the new location BX:DX differs from
; DI:SI. SEGMENT_ORG_ENTRY (ORG, from SET_LOCATION) flushes the pending entries and adds a stream
; entry of kind 0Fh for the new location BX:DX (+6, +8). In the replay, it finds the kind 0Fh
; entry already at BX:DX and makes it the pending entry (+1Ch) and search position (+1Ah). Far.
; The store of the location's low word is written with the equate SENT_USED (+6), whose name is
; about a data entry's bytes in use; in a kind 0Fh entry that word is the location's low word.
SEGMENT_MOVE_TO:	push	cs	;@13002
	call	HANDLE_ADDRESS	;@13003
	test	byte ptr ds:[PASS_FLAGS], 2	;@13006
	jne	@@2	;@1300B
	cmp	dx, di	;@1300D
	jne	@@1	;@1300F
	cmp	bx, si	;@13011
	je	@@2	;@13013
@@1:	push	di	;@13015
	call	SEGMENT_FLUSH_PENDING	;@13016
	pop	di	;@13019
@@2:	mov	ax, word ptr es:[bp+DLIST_SIZE]	;@1301A
	sub	ax, si	;@1301E
	mov	ax, word ptr es:[bp+DLIST_SIZE_HIGH]	;@13020
	sbb	ax, di	;@13024
	jae	@@3	;@13026
	mov	word ptr es:[bp+DLIST_SIZE], si	;@13028
	mov	word ptr es:[bp+DLIST_SIZE_HIGH], di	;@1302C
@@3:	retf	;@13030
SEGMENT_ORG_ENTRY:	push	cs	;@13031
	call	HANDLE_ADDRESS	;@13032
	test	byte ptr ds:[PASS_FLAGS], 2	;@13035
	jne	@@1	;@1303A
	call	SEGMENT_FLUSH_PENDING	;@1303C
	call	SEGMENT_NEW_ENTRY	;@1303F
	mov	byte ptr es:[bp+OBJ_KIND], 0Fh	;@13042
	mov	word ptr es:[bp+ORG_LOC], bx	;@13047
	mov	word ptr es:[bp+ORG_LOC_HIGH], dx	;@1304B
	retf	;@1304F
@@1:	push	es	;@13050
	push	bp	;@13051
	call	SEGMENT_FLUSH_FIXUPS	;@13052
	mov	ax, word ptr es:[bp+DLIST_PENDING]	;@13055
	or	ax, ax	;@13059
	jne	@@2	;@1305B
	mov	ax, word ptr es:[bp+DLIST_FIRST]	;@1305D
	jmp	short @@4	;@13061
@@2:	push	cs	;@13063
	call	HANDLE_ADDRESS	;@13064
@@3:	mov	ax, word ptr es:[bp+OBJ_NEXT]	;@13067
@@4:	or	ax, ax	;@1306B
	je	@@5	;@1306D
	push	cs	;@1306F
	call	HANDLE_ADDRESS	;@13070
	cmp	byte ptr es:[bp+OBJ_KIND], 0Fh	;@13073
	jne	@@3	;@13078
	cmp	dx, word ptr es:[bp+ORG_LOC_HIGH]	;@1307A
	jne	@@3	;@1307E
	cmp	bx, word ptr es:[bp+ORG_LOC]	;@13080
	jne	@@3	;@13084
	push	cs	;@13086
	call	ADDRESS_HANDLE	;@13087
	pop	bp	;@1308A
	pop	es	;@1308B
	mov	word ptr es:[bp+DLIST_PENDING], ax	;@1308C
	mov	word ptr es:[bp+DLIST_SEARCH], ax	;@13090
@@5:	retf	;@13094

; NEW_DUP_ENTRY: a DUP block's entry (kind 2) in the stream of the data list AX, added after the
; list's pending entries are flushed. It holds the location BX:DX (+6, +8), the count DI:SI (+14h,
; +16h), and an empty item list (+0Ch, which WRITE_DUP_BLOCK walks) with size 0 of its own. AX =
; the entry. In the end-of-pass replay (PASS_FLAGS bit 1), the pending fixups are placed first,
; then the kind 2 entry already at BX:DX is found (the search starts at +1Ch, or at the first
; entry) and made the pending entry and search position (+1Ch, +1Ah). AX = that entry, or 0 when
; there is none. Far. The store of the location's low word is written with the equate SENT_USED
; (+6), whose name is about a data entry's bytes in use; in a kind 2 entry that word is the
; location's low word.
NEW_DUP_ENTRY:	push	cs	;@13095
	call	HANDLE_ADDRESS	;@13096
	test	byte ptr ds:[PASS_FLAGS], 2	;@13099
	jne	@@1	;@1309E
	push	di	;@130A0
	call	SEGMENT_FLUSH_PENDING	;@130A1
	pop	di	;@130A4
	call	SEGMENT_NEW_ENTRY	;@130A5
	mov	byte ptr es:[bp+OBJ_KIND], 2	;@130A8
	mov	word ptr es:[bp+DUP_COUNT], si	;@130AD
	mov	word ptr es:[bp+DUP_COUNT_HIGH], di	;@130B1
	mov	word ptr es:[bp+DUP_LOC], bx	;@130B5
	mov	word ptr es:[bp+DUP_LOC_HIGH], dx	;@130B9
	xor	ax, ax	;@130BD
	mov	word ptr es:[bp+DLIST_FIRST], ax	;@130BF
	mov	word ptr es:[bp+DLIST_LAST], ax	;@130C3
	mov	word ptr es:[bp+DLIST_SIZE], ax	;@130C7
	mov	word ptr es:[bp+DLIST_SIZE_HIGH], ax	;@130CB
	mov	word ptr es:[bp+DLIST_PENDING], ax	;@130CF
	mov	word ptr es:[bp+DLIST_FIXUPS], ax	;@130D3
	mov	word ptr es:[bp+DLIST_SEARCH], ax	;@130D7
	push	cs	;@130DB
	call	ADDRESS_HANDLE	;@130DC
	retf	;@130DF
@@1:	push	es	;@130E0
	push	bp	;@130E1
	call	SEGMENT_FLUSH_FIXUPS	;@130E2
	mov	ax, word ptr es:[bp+DLIST_PENDING]	;@130E5
	or	ax, ax	;@130E9
	jne	@@4	;@130EB
	mov	ax, word ptr es:[bp+DLIST_FIRST]	;@130ED
	jmp	short @@3	;@130F1
@@2:	mov	ax, word ptr es:[bp+OBJ_NEXT]	;@130F3
@@3:	or	ax, ax	;@130F7
	je	@@5	;@130F9
@@4:	push	cs	;@130FB
	call	HANDLE_ADDRESS	;@130FC
	cmp	byte ptr es:[bp+OBJ_KIND], 2	;@130FF
	jne	@@2	;@13104
	cmp	dx, word ptr es:[bp+DUP_LOC_HIGH]	;@13106
	jne	@@2	;@1310A
	cmp	bx, word ptr es:[bp+DUP_LOC]	;@1310C
	jne	@@2	;@13110
	push	cs	;@13112
	call	ADDRESS_HANDLE	;@13113
	pop	bp	;@13116
	pop	es	;@13117
	mov	word ptr es:[bp+DLIST_PENDING], ax	;@13118
	mov	word ptr es:[bp+DLIST_SEARCH], ax	;@1311C
	retf	;@13120
@@5:	pop	bp	;@13121
	pop	es	;@13122
	retf	;@13123

; NEW_DATA_ENTRY, RESERVE_ENTRY, NEW_FIXUP_ENTRY: segment stream entries: a data list (kind 1,
; location BX:DX, given the next debug type index, two reserved; with AX 0 a stand-alone item, as
; STRUC_TYPE_ITEM makes, else a new entry in the data list AX's stream), room reserved (7), a
; fixup (6).
NEW_DATA_ENTRY:	or	ax, ax	;@13124
	je	@@1	;@13126
	push	cs	;@13128
	call	HANDLE_ADDRESS	;@13129
	call	SEGMENT_NEW_ENTRY	;@1312C
	jmp	short @@2	;@1312F
@@1:	mov	dx, 2	;@13131
	call	OBJ_ALLOC	;@13134
	push	cs	;@13137
	call	HANDLE_ADDRESS	;@13138
@@2:	mov	byte ptr es:[bp+OBJ_KIND], 1	;@1313B
	mov	word ptr es:[bp+STRUC_LOC], bx	;@13140
	mov	word ptr es:[bp+STRUC_LOC_HIGH], dx	;@13144
	xor	ax, ax	;@13148
	mov	word ptr es:[bp+DLIST_FIRST], ax	;@1314A
	mov	word ptr es:[bp+DLIST_LAST], ax	;@1314E
	mov	word ptr es:[bp+DLIST_SIZE], ax	;@13152
	mov	word ptr es:[bp+DLIST_SIZE_HIGH], ax	;@13156
	mov	word ptr es:[bp+DLIST_PENDING], ax	;@1315A
	mov	word ptr es:[bp+DLIST_FIXUPS], ax	;@1315E
	mov	word ptr es:[bp+STRUC_NEAR_PTR_TYPE], ax	;@13162
	mov	word ptr es:[bp+STRUC_FAR_PTR_TYPE], ax	;@13166
	mov	word ptr es:[bp+STRUC_NEAR32_PTR_TYPE], ax	;@1316A
	mov	word ptr es:[bp+STRUC_FAR32_PTR_TYPE], ax	;@1316E
	mov	ax, word ptr ds:[NEXT_TYPE_INDEX]	;@13172
	add	word ptr ds:[NEXT_TYPE_INDEX], 2	;@13175
	mov	word ptr es:[bp+STRUC_TYPE], ax	;@1317A
	push	cs	;@1317E
	call	ADDRESS_HANDLE	;@1317F
	retf	;@13182

; NEW_OBJ_ARRAY_TYPE: an object item (kind 1Fh) for an array type (DUP): its count DX:AX and
; element type BX.
NEW_OBJ_ARRAY_TYPE:	call	NEW_OBJ_ITEM	;@13183
	mov	byte ptr es:[bp+OBJ_KIND], 1Fh	;@13186
	mov	word ptr es:[bp+OTYPE_COUNT], ax	;@1318B
	mov	word ptr es:[bp+OTYPE_COUNT_HIGH], dx	;@1318F
	and	dx, dx	;@13193
	je	SET_TYPE_INDEX	;@13195
	mov	word ptr es:[bp+OTYPE_BASE], bx	;@13197
	mov	bx, word ptr ds:[NEXT_TYPE_INDEX]	;@1319B
	mov	word ptr es:[bp+OTYPE_INDEX], bx	;@1319F
	add	word ptr ds:[NEXT_TYPE_INDEX], 2	;@131A3
	retf	;@131A8

; NEW_OBJ_NEAR_PTR_TYPE, NEW_OBJ_FAR_PTR_TYPE, NEW_OBJ_NEAR32_PTR_TYPE, NEW_OBJ_FAR32_PTR_TYPE:
; object items (kinds 1Bh-1Eh) for a pointer type to the type BX (TD's types 15h, 16h, 18h, 19h),
; each given the next type index.
NEW_OBJ_NEAR_PTR_TYPE:	call	NEW_OBJ_ITEM	;@131A9
	mov	byte ptr es:[bp+OBJ_KIND], 1Bh	;@131AC
; SET_TYPE_INDEX: a type item ES:BP finished: the type BX at +16h, the next type index
; (counted up by one) at +14h; also NEW_OBJ_ARRAY_TYPE's for a count under 10000h.
SET_TYPE_INDEX:	mov	word ptr es:[bp+OTYPE_BASE], bx	;@131B1
	mov	bx, word ptr ds:[NEXT_TYPE_INDEX]	;@131B5
	mov	word ptr es:[bp+OTYPE_INDEX], bx	;@131B9
	inc	word ptr ds:[NEXT_TYPE_INDEX]	;@131BD
	retf	;@131C1
NEW_OBJ_FAR_PTR_TYPE:	call	NEW_OBJ_ITEM	;@131C2
	mov	byte ptr es:[bp+OBJ_KIND], 1Ch	;@131C5
	jmp	SET_TYPE_INDEX	;@131CA
	retf	;@131CC
NEW_OBJ_NEAR32_PTR_TYPE:	call	NEW_OBJ_ITEM	;@131CD
	mov	byte ptr es:[bp+OBJ_KIND], 1Dh	;@131D0
	jmp	SET_TYPE_INDEX	;@131D5
NEW_OBJ_FAR32_PTR_TYPE:	call	NEW_OBJ_ITEM	;@131D7
	mov	byte ptr es:[bp+OBJ_KIND], 1Eh	;@131DA
	jmp	SET_TYPE_INDEX	;@131DF

; NEW_TYPE_INDEXES: BX = two new type indexes (the second for its pointer).
NEW_TYPE_INDEXES:	mov	bx, word ptr ds:[NEXT_TYPE_INDEX]	;@131E1
	add	word ptr ds:[NEXT_TYPE_INDEX], 2	;@131E5
	retf	;@131EA

; RESERVE_ENTRY: unless PASS_FLAGS bit 1 (2) is set (the end-of-pass replay), an entry of kind 7
; (room reserved: BX, DX, CX) added to the segment AX's data stream at its +1Ch, pending data
; flushed around it; far.
RESERVE_ENTRY:	test	byte ptr ds:[PASS_FLAGS], 2	;@131EB
	jne	@@1	;@131F0
	push	cs	;@131F2
	call	HANDLE_ADDRESS	;@131F3
	push	es	;@131F6
	push	bp	;@131F7
	call	SEGMENT_FLUSH_PENDING	;@131F8
	push	dx	;@131FB
	mov	dx, 1	;@131FC
	push	cx	;@131FF
	call	OBJ_ALLOC	;@13200
	pop	cx	;@13203
	push	cs	;@13204
	call	HANDLE_ADDRESS	;@13205
	mov	byte ptr es:[bp+OBJ_KIND], 7	;@13208
	mov	byte ptr es:[bp+SENT_PARAS], dl	;@1320D
	mov	di, bp	;@13211
	add	di, 8	;@13213
	mov	ax, bx	;@13216
	stosw	;@13218
	pop	ax	;@13219
	stosw	;@1321A
	mov	ax, cx	;@1321B
	stosw	;@1321D
	sub	di, bp	;@1321E
	mov	word ptr es:[bp+SENT_USED], di	;@13220
	push	cs	;@13224
	call	ADDRESS_HANDLE	;@13225
	pop	bp	;@13228
	pop	es	;@13229
	mov	word ptr es:[bp+DLIST_PENDING], ax	;@1322A
	call	SEGMENT_FLUSH_PENDING	;@1322E
@@1:	retf	;@13231
; STORE_IN_PLACE: STORE_DATA_BYTES in the end-of-pass replay (PASS_FLAGS bit 1): the CX bytes DS:SI
; written over the data entry (kind 3) already in the stream of the data list ES:BP that holds all
; of them at BX:DX (nothing written otherwise), the search starting at +1Ch (left at the entry
; reached) or the first entry (+0Ch), along each entry's +2.
STORE_IN_PLACE:	mov	ax, word ptr es:[bp+DLIST_PENDING]	;@13232
	and	ax, ax	;@13236
	jne	@@1	;@13238
	mov	ax, word ptr es:[bp+DLIST_FIRST]	;@1323A
	jmp	short @@6	;@1323E
@@1:	push	es	;@13240
	push	bp	;@13241
	push	cs	;@13242
	call	HANDLE_ADDRESS	;@13243
	cmp	byte ptr es:[bp+OBJ_KIND], 3	;@13246
	jne	@@5	;@1324B
	sub	bx, word ptr es:[bp+DENT_LOC]	;@1324D
	sbb	dx, word ptr es:[bp+DENT_LOC_HIGH]	;@13251
	jb	@@2	;@13255
	jne	@@4	;@13257
	cmp	bx, word ptr es:[bp+DENT_COUNT]	;@13259
	jae	@@4	;@1325D
	mov	di, bp	;@1325F
	add	di, bx	;@13261
	add	di, 0Eh	;@13263
	add	bx, cx	;@13266
	cmp	word ptr es:[bp+DENT_COUNT], bx	;@13268
	jb	@@2	;@1326C
	shr	cx, 1	;@1326E
	rep movsw	;@13270
	rcl	cx, 1	;@13272
	rep movsb	;@13274
@@2:	pop	bp	;@13276
	pop	es	;@13277
@@3:	retf	;@13278
@@4:	add	bx, word ptr es:[bp+DENT_LOC]	;@13279
	adc	dx, word ptr es:[bp+DENT_LOC_HIGH]	;@1327D
@@5:	mov	ax, word ptr es:[bp+OBJ_NEXT]	;@13281
	pop	bp	;@13285
	pop	es	;@13286
@@6:	and	ax, ax	;@13287
	je	@@3	;@13289
	mov	word ptr es:[bp+DLIST_PENDING], ax	;@1328B
	jmp	@@1	;@1328F
	even	;@13291

; STORE_DATA_BYTES: CX emitted bytes (DS:SI) at BX:DX stored in the data list AX: for a segment,
; added to its pending data entry (+1Ch) up to 1F2h bytes, else in a new data entry (kind 3); for
; another list, a data entry of their own; in the end-of-pass replay, written in place
; (STORE_IN_PLACE); far.
STORE_DATA_BYTES:	push	cs	;@13292
	call	HANDLE_ADDRESS	;@13293
	test	byte ptr ds:[PASS_FLAGS], 2	;@13296
	jne	STORE_IN_PLACE	;@1329B
	cmp	byte ptr es:[bp+OBJ_KIND], 0	;@1329D
	jne	@@1	;@132A2
	mov	ax, word ptr es:[bp+OSEG_PENDING]	;@132A4
	or	ax, ax	;@132A8
	je	@@3	;@132AA
	push	es	;@132AC
	push	bp	;@132AD
	push	cs	;@132AE
	call	HANDLE_ADDRESS	;@132AF
	sub	bx, word ptr es:[bp+DENT_LOC]	;@132B2
	mov	di, bp	;@132B6
	add	di, bx	;@132B8
	add	bx, cx	;@132BA
	cmp	bx, 1F2h	;@132BC
	ja	@@2	;@132C0
	add	di, 0Eh	;@132C2
	shr	cx, 1	;@132C5
	rep movsw	;@132C7
	rcl	cx, 1	;@132C9
	rep movsb	;@132CB
	sub	di, bp	;@132CD
	mov	word ptr es:[bp+DENT_COUNT], bx	;@132CF
	mov	word ptr es:[bp+SENT_USED], di	;@132D3
	pop	bp	;@132D7
	pop	es	;@132D8
	retf	;@132D9
@@1:	mov	di, dx	;@132DA
	mov	dx, cx	;@132DC
	add	dx, 1Dh	;@132DE
	shr	dx, 1	;@132E1
	shr	dx, 1	;@132E3
	shr	dx, 1	;@132E5
	shr	dx, 1	;@132E7
	call	@@4	;@132E9
	call	SEGMENT_FLUSH_PENDING	;@132EC
	retf	;@132EF
@@2:	add	bx, word ptr es:[bp+DENT_LOC]	;@132F0
	sub	bx, cx	;@132F4
	pop	bp	;@132F6
	pop	es	;@132F7
	call	SEGMENT_FLUSH_PENDING	;@132F8
@@3:	mov	di, dx	;@132FB
	mov	dx, 20h	;@132FD
	call	@@4	;@13300
	retf	;@13303
@@4:	push	es	;@13304
	push	bp	;@13305
	push	cx	;@13306
	call	OBJ_ALLOC	;@13307
	pop	cx	;@1330A
	push	cs	;@1330B
	call	HANDLE_ADDRESS	;@1330C
	mov	byte ptr es:[bp+OBJ_KIND], 3	;@1330F
	mov	byte ptr es:[bp+SENT_PARAS], dl	;@13314
	push	di	;@13318
	mov	di, bp	;@13319
	add	di, 8	;@1331B
	mov	ax, bx	;@1331E
	stosw	;@13320
	pop	ax	;@13321
	stosw	;@13322
	mov	ax, cx	;@13323
	stosw	;@13325
	shr	cx, 1	;@13326
	rep movsw	;@13328
	rcl	cx, 1	;@1332A
	rep movsb	;@1332C
	sub	di, bp	;@1332E
	mov	word ptr es:[bp+SENT_USED], di	;@13330
	push	cs	;@13334
	call	ADDRESS_HANDLE	;@13335
	pop	bp	;@13338
	pop	es	;@13339
	mov	word ptr es:[bp+DLIST_PENDING], ax	;@1333A
	ret	;@1333E

; TRIM_PENDING_DATA: when the data list AX is a segment item (kind 0) with a pending data entry
; (+1Ch), cut that entry to end at the location BX: its byte count (+0Ch) becomes BX less its
; start (+8), and its used size (+6) follows. Otherwise it does nothing. Far. Its only caller is
; TRIM_DATA_AT_LOCATION, which PASS_RUN calls after each line with the location counter (formerly
; SET_STRUC_DATA_END).
TRIM_PENDING_DATA:	push	cs	;@1333F
	call	HANDLE_ADDRESS	;@13340
	cmp	byte ptr es:[bp+OBJ_KIND], 0	;@13343
	jne	@@1	;@13348
	mov	ax, word ptr es:[bp+OSEG_PENDING]	;@1334A
	or	ax, ax	;@1334E
	je	@@1	;@13350
	push	cs	;@13352
	call	HANDLE_ADDRESS	;@13353
	sub	bx, word ptr es:[bp+DENT_LOC]	;@13356
	mov	di, bx	;@1335A
	add	di, 0Eh	;@1335C
	mov	word ptr es:[bp+DENT_COUNT], bx	;@1335F
	mov	word ptr es:[bp+SENT_USED], di	;@13363
@@1:	retf	;@13367
; FIXUP_NOT_FOUND: reached from FIXUP_FIND_BLOCK in the end-of-pass replay when the fixup at DX:BX
; lies before the fixup at DI of the fixup block ES:BP, so it is not in that block. DI is kept as
; the block's search position (+8), and the fixup is then added as a new one to the list's
; pending fixup block (FIXUP_ADD_SMALL) (formerly STORE_DATA_PLACE).
FIXUP_NOT_FOUND:	mov	word ptr es:[bp+FIXB_SEARCH], di	;@13368
	pop	di	;@1336C
; FIXUP_ADD_SMALL: NOTE_DATA_FIXUP's adding of the fixup to the stream ES:BP (popped): appended
; to the pending fixup entry +1Eh (FIXUP_APPEND) or a new one; a list whose +4 is not 0 gets
; its own.
FIXUP_ADD_SMALL:	pop	bp	;@1336D
	pop	es	;@1336E
	cmp	byte ptr es:[bp+OBJ_KIND], 0	;@1336F
	jne	@@1	;@13374
	mov	ax, word ptr es:[bp+OSEG_FIXUPS]	;@13376
	and	ax, ax	;@1337A
	je	@@3	;@1337C
	push	es	;@1337E
	push	bp	;@1337F
	push	cs	;@13380
	call	HANDLE_ADDRESS	;@13381
	push	di	;@13384
	mov	ax, word ptr es:[bp+SENT_USED]	;@13385
	mov	di, bp	;@13389
	add	di, ax	;@1338B
	add	ax, 9	;@1338D
	cmp	ax, 0D0h	;@13390
	ja	@@2	;@13393
	jmp	FIXUP_APPEND	;@13395
@@1:	mov	ax, dx	;@13398
	mov	dx, 2	;@1339A
	call	NEW_FIXUP_ENTRY	;@1339D
	call	SEGMENT_FLUSH_FIXUPS	;@133A0
	retf	;@133A3
@@2:	pop	di	;@133A4
	pop	bp	;@133A5
	pop	es	;@133A6
	call	SEGMENT_FLUSH_FIXUPS	;@133A7
@@3:	jmp	FIXUP_NEW_ENTRY_2	;@133AA
; FIXUP_FIND_BLOCK: NOTE_DATA_FIXUP's rewrite at a fixup entry ES:BP (kind 6): the 9-byte record
; at offset DX:BX, found from the cursor +8 on, rewritten with CL, DX:BX, SI and the stacked DI.
FIXUP_FIND_BLOCK:	push	di	;@133AD
	mov	di, word ptr es:[bp+SENT_USED]	;@133AE
	sub	di, 9	;@133B2
	mov	ax, word ptr es:[bp+di+FIX_LOC]	;@133B5
	sub	ax, bx	;@133B9
	mov	ax, word ptr es:[bp+di+FIX_LOC_HIGH]	;@133BB
	sbb	ax, dx	;@133BF
	jb	@@3	;@133C1
	mov	di, word ptr es:[bp+FIXB_SEARCH]	;@133C3
@@1:	cmp	bx, word ptr es:[bp+di+FIX_LOC]	;@133C7
	mov	ax, dx	;@133CB
	sbb	ax, word ptr es:[bp+di+FIX_LOC_HIGH]	;@133CD
	jb	FIXUP_NOT_FOUND	;@133D1
	jne	@@2	;@133D3
	cmp	bx, word ptr es:[bp+di+FIX_LOC]	;@133D5
	je	@@4	;@133D9
@@2:	add	di, 9	;@133DB
	jmp	@@1	;@133DE
@@3:	pop	di	;@133E0
	jmp	short FIXUP_ITEM_DONE	;@133E1
@@4:	mov	word ptr es:[bp+FIXB_SEARCH], di	;@133E3
	add	di, bp	;@133E7
	mov	al, cl	;@133E9
	stosb	;@133EB
	mov	ax, bx	;@133EC
	stosw	;@133EE
	mov	ax, dx	;@133EF
	stosw	;@133F1
	mov	ax, si	;@133F2
	stosw	;@133F4
	pop	ax	;@133F5
	stosw	;@133F6
; FIXUP_FIND_DONE: pop the stream ES:BP, then a far return.
FIXUP_FIND_DONE:	pop	bp	;@133F7
	pop	es	;@133F8
; FIXUP_SEARCH_RETF: return (far): the end of FIXUP_FIND_DONE. FIXUP_LINK_NEXT also jumps here
; when FIXUP_IN_PLACE's search reaches the end of the stream (formerly NEW_OBJ_EXTERN_RETF).
FIXUP_SEARCH_RETF:	retf	;@133F9
; FIXUP_IN_PLACE: NOTE_DATA_FIXUP in the end-of-pass replay (PASS_FLAGS bit 1): the fixup at BX:DX
; looked for among the stream ES:BP's data entries (kind 3) and fixup blocks (kind 6), the search
; starting at the last place (its cursor +1Ah) or the first entry (+0Ch): one already at BX:DX is
; rewritten, else it is added as a new fixup (FIXUP_ADD_SMALL).
FIXUP_IN_PLACE:	mov	ax, word ptr es:[bp+DLIST_SEARCH]	;@133FA
	and	ax, ax	;@133FE
	jne	FIXUP_NEXT_ITEM	;@13400
	mov	ax, word ptr es:[bp+DLIST_FIRST]	;@13402
	jmp	short FIXUP_LINK_NEXT	;@13406
; FIXUP_NEXT_ITEM: NOTE_DATA_FIXUP's rewrite at the entry AX: a fixup entry (kind 6) to
; FIXUP_FIND_BLOCK, a data entry (kind 3) to FIXUP_IN_DATA, any other passed by.
FIXUP_NEXT_ITEM:	push	es	;@13408
	push	bp	;@13409
	push	cs	;@1340A
	call	HANDLE_ADDRESS	;@1340B
	cmp	byte ptr es:[bp+OBJ_KIND], 6	;@1340E
	je	FIXUP_FIND_BLOCK	;@13413
	cmp	byte ptr es:[bp+OBJ_KIND], 3	;@13415
	je	FIXUP_IN_DATA	;@1341A
; FIXUP_ITEM_DONE: FIXUP_IN_PLACE's search going on to the entry's next (+2), the stream ES:BP
; popped.
FIXUP_ITEM_DONE:	mov	ax, word ptr es:[bp+OBJ_NEXT]	;@1341C
	pop	bp	;@13420
	pop	es	;@13421
; FIXUP_LINK_NEXT: NOTE_DATA_FIXUP's rewrite: the next entry AX, if any, kept as the stream's
; cursor (+1Ah) and looked at (FIXUP_NEXT_ITEM); none: return.
FIXUP_LINK_NEXT:	and	ax, ax	;@13422
	je	FIXUP_SEARCH_RETF	;@13424
	mov	word ptr es:[bp+DLIST_SEARCH], ax	;@13426
	jmp	FIXUP_NEXT_ITEM	;@1342A
; FIXUP_IN_DATA: NOTE_DATA_FIXUP's rewrite at a data entry (kind 3): offset DX:BX before it:
; done; within it: the fixup added (FIXUP_ADD_SMALL); past it: the pending fixups flushed, on
; to the next.
FIXUP_IN_DATA:	sub	bx, word ptr es:[bp+DENT_LOC]	;@1342C
	sbb	dx, word ptr es:[bp+DENT_LOC_HIGH]	;@13430
	jb	FIXUP_FIND_DONE	;@13434
	jne	@@1	;@13436
	cmp	bx, word ptr es:[bp+DENT_COUNT]	;@13438
	jae	@@1	;@1343C
	add	bx, word ptr es:[bp+DENT_LOC]	;@1343E
	adc	dx, word ptr es:[bp+DENT_LOC_HIGH]	;@13442
	jmp	FIXUP_ADD_SMALL	;@13446
@@1:	add	bx, word ptr es:[bp+DENT_LOC]	;@13449
	adc	dx, word ptr es:[bp+DENT_LOC_HIGH]	;@1344D
	push	cs	;@13451
	call	ADDRESS_HANDLE	;@13452
	pop	bp	;@13455
	pop	es	;@13456
	push	ax	;@13457
	call	SEGMENT_FLUSH_FIXUPS	;@13458
	pop	ax	;@1345B
	push	es	;@1345C
	push	bp	;@1345D
	push	cs	;@1345E
	call	HANDLE_ADDRESS	;@1345F
	jmp	FIXUP_ITEM_DONE	;@13462
; NOTE_DATA_FIXUP: note a fixup (9 bytes: CL its kind, DX:BX its location, SI and DI the object
; items it refers to) in the stream of the data list AX. For a segment item, the pending data
; entry is flushed first when more than 1F0h bytes of it are used. The fixup then goes at the end
; of the pending fixup block (+1Eh) while the block has room (at most 0D0h bytes). Otherwise the
; full block is flushed and a new one begun (FIXUP_FLUSH, FIXUP_NEW_ENTRY_2), and a new block is
; also begun when there is none. Another data list gets a fixup entry of its own
; (FIXUP_NEW_ENTRY). In the end-of-pass replay (PASS_FLAGS bit 1), the fixup is looked for in
; place (FIXUP_IN_PLACE). Far.
NOTE_DATA_FIXUP:	push	cs	;@13464
	call	HANDLE_ADDRESS	;@13465
	test	byte ptr ds:[PASS_FLAGS], 2	;@13468
	jne	FIXUP_IN_PLACE	;@1346D
	cmp	byte ptr es:[bp+OBJ_KIND], 0	;@1346F
	jne	FIXUP_NEW_ENTRY	;@13474
	mov	ax, word ptr es:[bp+OSEG_PENDING]	;@13476
	or	ax, ax	;@1347A
	je	@@1	;@1347C
	push	es	;@1347E
	push	bp	;@1347F
	push	cs	;@13480
	call	HANDLE_ADDRESS	;@13481
	cmp	word ptr es:[bp+SENT_USED], 1F0h	;@13484
	pop	bp	;@1348A
	pop	es	;@1348B
	jbe	@@1	;@1348C
	push	di	;@1348E
	call	SEGMENT_FLUSH_PENDING	;@1348F
	pop	di	;@13492
@@1:	mov	ax, word ptr es:[bp+OSEG_FIXUPS]	;@13493
	or	ax, ax	;@13497
	je	FIXUP_NEW_ENTRY_2	;@13499
	push	es	;@1349B
	push	bp	;@1349C
	push	cs	;@1349D
	call	HANDLE_ADDRESS	;@1349E
	mov	ax, word ptr es:[bp+SENT_USED]	;@134A1
	push	di	;@134A5
	mov	di, bp	;@134A6
	add	di, ax	;@134A8
	add	ax, 9	;@134AA
	cmp	ax, 0D0h	;@134AD
	ja	FIXUP_FLUSH	;@134B0
; FIXUP_APPEND: add a fixup as 9 bytes at DI, the end of the fixup block ES:BP, whose used size
; (+6) becomes AX. The bytes are CL, BX and DX (the location DX:BX), SI, and the caller's DI,
; which the caller pushed above the saved list ES:BP. ES:BP is popped back to the list; far return
; (formerly STORE_DATA_RECORD).
FIXUP_APPEND:	mov	word ptr es:[bp+SENT_USED], ax	;@134B2
	mov	al, cl	;@134B6
	stosb	;@134B8
	mov	ax, bx	;@134B9
	stosw	;@134BB
	mov	ax, dx	;@134BC
	stosw	;@134BE
	mov	ax, si	;@134BF
	stosw	;@134C1
	pop	ax	;@134C2
	stosw	;@134C3
	pop	bp	;@134C4
	pop	es	;@134C5
	retf	;@134C6
; FIXUP_NEW_ENTRY: for a data list ES:BP that is not a segment item (from NOTE_DATA_FIXUP), the
; fixup gets a fixup entry of its own (NEW_FIXUP_ENTRY, 2 paragraphs), which is moved at once to
; the end of the list's stream (SEGMENT_FLUSH_LIST with DI 1Eh); far.
FIXUP_NEW_ENTRY:	mov	ax, dx	;@134C7
	mov	dx, 2	;@134C9
	call	NEW_FIXUP_ENTRY	;@134CC
	mov	di, 1Eh	;@134CF
	call	SEGMENT_FLUSH_LIST	;@134D2
	retf	;@134D5
; FIXUP_FLUSH: the pending fixup entry full: moved into the stream (SEGMENT_FLUSH_LIST of
; +1Eh), then FIXUP_NEW_ENTRY_2.
FIXUP_FLUSH:	pop	ax	;@134D6
	pop	bp	;@134D7
	pop	es	;@134D8
	push	ax	;@134D9
	mov	di, 1Eh	;@134DA
	call	SEGMENT_FLUSH_LIST	;@134DD
	pop	di	;@134E0
; FIXUP_NEW_ENTRY_2: the fixup put in a new fixup entry (NEW_FIXUP_ENTRY, 0Dh paragraphs), pending
; at +1Eh.
FIXUP_NEW_ENTRY_2:	mov	ax, dx	;@134E1
	mov	dx, 0Dh	;@134E3
	call	NEW_FIXUP_ENTRY	;@134E6
	retf	;@134E9

; NEW_FIXUP_ENTRY: see the comment at NEW_DATA_ENTRY, above.
NEW_FIXUP_ENTRY:	push	es	;@134EA
	push	bp	;@134EB
	push	ax	;@134EC
	push	cx	;@134ED
	call	OBJ_ALLOC	;@134EE
	pop	cx	;@134F1
	push	cs	;@134F2
	call	HANDLE_ADDRESS	;@134F3
	mov	byte ptr es:[bp+OBJ_KIND], 6	;@134F6
	mov	byte ptr es:[bp+SENT_PARAS], dl	;@134FB
	mov	dx, di	;@134FF
	mov	di, bp	;@13501
	add	di, 8	;@13503
	mov	ax, 0Ah	;@13506
	stosw	;@13509
	mov	al, cl	;@1350A
	stosb	;@1350C
	mov	ax, bx	;@1350D
	stosw	;@1350F
	pop	ax	;@13510
	stosw	;@13511
	mov	ax, si	;@13512
	stosw	;@13514
	mov	ax, dx	;@13515
	stosw	;@13517
	sub	di, bp	;@13518
	mov	word ptr es:[bp+SENT_USED], di	;@1351A
	push	cs	;@1351E
	call	ADDRESS_HANDLE	;@1351F
	pop	bp	;@13522
	pop	es	;@13523
	mov	word ptr es:[bp+DLIST_FIXUPS], ax	;@13524
	ret	;@13528

; GROUP_ADD_SEGMENT: the segment item CX linked in at the head of the group item AX's list of
; segments (OGRP_SEGMENTS).
GROUP_ADD_SEGMENT:	push	cs	;@13529
	call	HANDLE_ADDRESS	;@1352A
	mov	ax, word ptr es:[bp+OGRP_SEGMENTS]	;@1352D
	mov	word ptr es:[bp+OGRP_SEGMENTS], cx	;@13531
	push	ax	;@13535
	mov	ax, cx	;@13536
	push	cs	;@13538
	call	HANDLE_ADDRESS	;@13539
	pop	ax	;@1353C
	mov	word ptr es:[bp+OSEG_GROUP_NEXT], ax	;@1353D
	retf	;@13541

; FREE_OBJ_ITEM, FREE_OBJ_CHILDREN, OBJ_FREE_ALL: free an object item (with its data), an item's
; sub-items (+0Ch), or the whole list.
OBJ_FREE_ALL:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@13542
@@1:	jcxz	@@2	;@13546
	mov	ax, cx	;@13548
	push	cs	;@1354A
	call	HANDLE_ADDRESS	;@1354B
	push	word ptr es:[bp+OBJ_NEXT]	;@1354E
	call	FREE_OBJ_ITEM	;@13552
	pop	cx	;@13555
	jmp	@@1	;@13556
@@2:	mov	ax, word ptr ds:[OBJ_POOL_SEG]	;@13558
	mov	dx, word ptr ds:[OBJ_POOL_LEFT]	;@1355B
	and	dx, dx	;@1355F
	je	@@3	;@13561
	mov	word ptr ds:[OBJ_POOL_LEFT], 0	;@13563
	push	cs	;@13569
	call	FREE_BLOCK	;@1356A
@@3:	retf	;@1356D

; FAR_FREE_OBJ_CHILDREN, FAR_OBJ_FILE_DONE: far entries.
FAR_FREE_OBJ_CHILDREN:	push	cs	;@1356E
	call	HANDLE_ADDRESS	;@1356F
	call	FREE_OBJ_CHILDREN	;@13572
	retf	;@13575

; OBJ_NEXT_PASS: before another pass, forget the open debug blocks (OBJ_DATA_BLOCK,
; DEBUG_STREAM_BLOCK and LINE_SEGMENT cleared). Keep only the object items for segments, groups,
; externals, communals, dependencies, and pointer and array types (kinds 0, 0Ah, 0Ch, 0Dh, 8,
; 1Bh-1Fh); the segments have their data streams freed (FREE_OBJ_CHILDREN) and their search
; position (OSEG_SEARCH) cleared. Every other item is unlinked and freed. Far.
OBJ_NEXT_PASS:	xor	ax, ax	;@13576
	mov	word ptr ds:[OBJ_DATA_BLOCK], ax	;@13578
	mov	word ptr ds:[DEBUG_STREAM_BLOCK], ax	;@1357B
	mov	word ptr ds:[LINE_SEGMENT], ax	;@1357E
	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@13581
@@1:	jcxz	@@6	;@13585
	mov	ax, cx	;@13587
	push	cs	;@13589
	call	HANDLE_ADDRESS	;@1358A
	mov	al, byte ptr es:[bp+OBJ_KIND]	;@1358D
	cmp	al, 0	;@13591
	je	@@8	;@13593
	cmp	al, 0Ah	;@13595
	je	@@7	;@13597
	cmp	al, 0Ch	;@13599
	je	@@7	;@1359B
	cmp	al, 0Dh	;@1359D
	je	@@7	;@1359F
	cmp	al, 8	;@135A1
	je	@@7	;@135A3
	cmp	al, 1Bh	;@135A5
	je	@@7	;@135A7
	cmp	al, 1Ch	;@135A9
	je	@@7	;@135AB
	cmp	al, 1Dh	;@135AD
	je	@@7	;@135AF
	cmp	al, 1Eh	;@135B1
	je	@@7	;@135B3
	cmp	al, 1Fh	;@135B5
	je	@@7	;@135B7
	push	word ptr es:[bp+OBJ_NEXT]	;@135B9
	push	bp	;@135BD
	push	es	;@135BE
	mov	dx, word ptr es:[bp+OBJ_PREV]	;@135BF
	mov	cx, word ptr es:[bp+OBJ_NEXT]	;@135C3
	jcxz	@@2	;@135C7
	push	ds	;@135C9
	mov	ax, cx	;@135CA
	push	cs	;@135CC
	call	HANDLE_ADDRESS	;@135CD
	push	es	;@135D0
	pop	ds	;@135D1
	mov	word ptr ds:[bp+OBJ_PREV], dx	;@135D2
	pop	ds	;@135D6
	jmp	short @@3	;@135D7
@@2:	mov	word ptr ds:[OBJ_ITEM_TAIL], dx	;@135D9
@@3:	and	dx, dx	;@135DD
	je	@@4	;@135DF
	push	ds	;@135E1
	mov	ax, dx	;@135E2
	push	cs	;@135E4
	call	HANDLE_ADDRESS	;@135E5
	push	es	;@135E8
	pop	ds	;@135E9
	mov	word ptr ds:[bp+OBJ_NEXT], cx	;@135EA
	pop	ds	;@135EE
	jmp	short @@5	;@135EF
@@4:	mov	word ptr ds:[OBJ_ITEM_HEAD], cx	;@135F1
@@5:	pop	es	;@135F5
	pop	bp	;@135F6
	call	FREE_OBJ_ITEM	;@135F7
	pop	cx	;@135FA
	jmp	@@1	;@135FB
@@6:	retf	;@135FD
@@7:	mov	cx, word ptr es:[bp+OBJ_NEXT]	;@135FE
	jmp	@@1	;@13602
@@8:	call	FREE_OBJ_CHILDREN	;@13604
	mov	word ptr es:[bp+OSEG_SEARCH], ax	;@13607
	jmp	@@7	;@1360B

; OBJ_FREE_POOL: give the item pool's unused paragraphs ([OBJ_POOL_SEG], [OBJ_POOL_LEFT]) back to
; the heap. CF is clear when some were freed and set when there were none. Far.
OBJ_FREE_POOL:	mov	dx, word ptr ds:[OBJ_POOL_LEFT]	;@1360D
	and	dx, dx	;@13611
	je	@@1	;@13613
	mov	word ptr ds:[OBJ_POOL_LEFT], 0	;@13615
	mov	ax, word ptr ds:[OBJ_POOL_SEG]	;@1361B
	push	cs	;@1361E
	call	FREE_BLOCK	;@1361F
	clc	;@13622
	retf	;@13623
@@1:	stc	;@13624
	retf	;@13625

; WRITE_OBJECT_MODULE: write the object file from the item list: each kind's records in OMF's
; order, through FOR_EACH_OF_KIND and the OBJ_WRITE_... routines.
WRITE_OBJECT_MODULE:	xor	ax, ax	;@13626
	mov	word ptr ds:[SORTED_SEGMENT_HEAD], ax	;@13628
	mov	word ptr ds:[SORTED_SEGMENT_TAIL], ax	;@1362B
	mov	word ptr ds:[THEADR_TEXT_PTR], si	;@1362E
	call	OBJ_FILE_INIT	;@13632
	test	word ptr ds:[OPTION_FLAGS], 10h	;@13635
	je	@@1	;@1363B
	call	ORDER_SEGMENTS	;@1363D
@@1:	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0	;@13640
	mov	al, 9	;@13645
	mov	bx, offset OBJ_WRITE_MODULE	;@13647
	call	FOR_EACH_OF_KIND	;@1364A
	cmp	byte ptr ds:[KIND_ITEM_WRITTEN], 0	;@1364D
	jne	@@2	;@13652
	mov	si, word ptr ds:[THEADR_TEXT_PTR]	;@13654
	call	WRITE_THEADR_TEXT	;@13658
@@2:	cmp	byte ptr ds:[QDEBUG_MODULE_SET], 0	;@1365B
	jne	@@3	;@13660
	mov	al, 8	;@13662
	mov	bx, offset OBJ_WRITE_DEPENDENCY	;@13664
	call	FOR_EACH_OF_KIND	;@13667
@@3:	xor	ax, ax	;@1366A
	xor	cl, cl	;@1366C
	call	WRITE_DEPENDENCY	;@1366E
	call	WRITE_EMPTY_LNAMES	;@13671
	call	WRITE_DEBUG_VERSION	;@13674
	mov	al, 10h	;@13677
	mov	bx, offset WRITE_DOSSEG	;@13679
	call	FOR_EACH_OF_KIND	;@1367C
	mov	al, 11h	;@1367F
	mov	bx, offset OBJ_WRITE_INCLUDELIB	;@13681
	call	FOR_EACH_OF_KIND	;@13684
	mov	al, 0	;@13687
	mov	bx, offset OBJ_WRITE_SEGMENT	;@13689
	call	FOR_EACH_OF_KIND	;@1368C
	mov	al, 0Ah	;@1368F
	mov	bx, offset OBJ_WRITE_GROUP	;@13691
	call	FOR_EACH_OF_KIND	;@13694
	call	END_EXTDEF	;@13697
	mov	al, 0Ch	;@1369A
	mov	bx, offset OBJ_WRITE_EXTERN	;@1369C
	call	FOR_EACH_OF_KIND	;@1369F
	call	FLUSH_PENDING_RECORD	;@136A2
	call	CLEAR_BEFORE_COMDEF	;@136A5
	mov	al, 0	;@136A8
	mov	bx, offset OBJ_WRITE_SEGMENT_2	;@136AA
	call	FOR_EACH_OF_KIND	;@136AD
	mov	al, 0Dh	;@136B0
	mov	bx, offset OBJ_WRITE_COMM	;@136B2
	call	FOR_EACH_OF_KIND	;@136B5
	call	FLUSH_PENDING_RECORD	;@136B8
	mov	al, 0Bh	;@136BB
	mov	bx, offset OBJ_WRITE_PUBDEF	;@136BD
	call	FOR_EACH_OF_KIND	;@136C0
	mov	al, 13h	;@136C3
	mov	bx, offset OBJ_WRITE_LPUBDEF	;@136C5
	call	FOR_EACH_OF_KIND	;@136C8
	mov	al, 12h	;@136CB
	mov	bx, offset OBJ_WRITE_PUBLICDLL	;@136CD
	call	FOR_EACH_OF_KIND	;@136D0
	cmp	byte ptr ds:[QDEBUG_MODULE_SET], 0	;@136D3
	jne	@@4	;@136D8
	call	WRITE_PASS_SEPARATOR	;@136DA
@@4:	call	OBJ_WRITE_DEBUG	;@136DD
	call	WRITE_DEBUG_STREAMS	;@136E0
	call	OBJ_WRITE_LINE_NUMBERS	;@136E3
	mov	al, 15h	;@136E6
	mov	bx, offset OBJ_WRITE_LOCALS	;@136E8
	call	FOR_EACH_OF_KIND	;@136EB
	mov	al, 16h	;@136EE
	mov	bx, offset OBJ_WRITE_LOCALS_2	;@136F0
	call	FOR_EACH_OF_KIND	;@136F3
	mov	al, 14h	;@136F6
	mov	bx, offset OBJ_WRITE_LOCALS_SEG	;@136F8
	call	FOR_EACH_OF_KIND	;@136FB
	mov	al, 0	;@136FE
	mov	bx, offset OBJ_WRITE_SEGMENT_DATA	;@13700
	call	FOR_EACH_OF_KIND	;@13703
	mov	al, 0Eh	;@13706
	mov	bx, offset OBJ_WRITE_MODEND	;@13708
	call	FOR_EACH_OF_KIND	;@1370B
	call	OBJ_FILE_CLOSE	;@1370E
	retf	;@13711

; FAR_OBJ_FILE_DONE: see the comment at FAR_FREE_OBJ_CHILDREN, above.
FAR_OBJ_FILE_DONE:	call	OBJ_FILE_DONE	;@13712
	retf	;@13715

; SEGMENT_NEW_ENTRY: a new entry at the end of the segment ES:BP's data stream (+0Ch, +0Eh).
SEGMENT_NEW_ENTRY:	push	cx	;@13716
	push	dx	;@13717
	mov	dx, 2	;@13718
	call	OBJ_ALLOC	;@1371B
	pop	dx	;@1371E
	push	si	;@1371F
	mov	cx, es	;@13720
	mov	ds, cx	;@13722
	mov	si, bp	;@13724
	mov	cx, word ptr [si+DLIST_LAST]	;@13726
	jcxz	@@1	;@13729
	push	ax	;@1372B
	mov	ax, cx	;@1372C
	push	cs	;@1372E
	call	HANDLE_ADDRESS	;@1372F
	pop	ax	;@13732
	mov	word ptr es:[bp+OBJ_NEXT], ax	;@13733
	jmp	short @@2	;@13737
@@1:	mov	word ptr [si+DLIST_FIRST], ax	;@13739
@@2:	mov	word ptr [si+DLIST_LAST], ax	;@1373C
	push	cs	;@1373F
	call	HANDLE_ADDRESS	;@13740
	mov	word ptr es:[bp+OBJ_PREV], cx	;@13743
	xor	cx, cx	;@13747
	mov	word ptr es:[bp+OBJ_NEXT], cx	;@13749
	mov	word ptr es:[bp+DLIST_PENDING], cx	;@1374D
	mov	word ptr es:[bp+DLIST_FIXUPS], cx	;@13751
	mov	cx, ss	;@13755
	mov	ds, cx	;@13757
	pop	si	;@13759
	pop	cx	;@1375A
	ret	;@1375B

; NEW_OBJ_ITEM: a new item (2 paragraphs from OBJ_ALLOC) at the end of the object module's list
; ([OBJ_ITEM_HEAD], OBJ_ITEM_TAIL). AX is the handle of its name (+6) and CL its length (+5); +1Ch
; and +1Eh are cleared. ES:BP = the item; the caller sets its kind (+4). The kinds, and the records
; OBJ_WRITE writes for them: 0 a segment (SEGDEF), 8 a dependency (COMENT E9h), 9 the module
; (THEADR), 0Ah a group (GRPDEF), 0Ch an external (EXTDEF), 10h DOSSEG (COMENT 9Eh), 11h
; INCLUDELIB (COMENT 9Fh).
NEW_OBJ_ITEM:	push	ax	;@1375C
	push	cx	;@1375D
	push	dx	;@1375E
	mov	dx, 2	;@1375F
	call	OBJ_ALLOC	;@13762
	push	cs	;@13765
	call	HANDLE_ADDRESS	;@13766
	mov	cx, word ptr ds:[OBJ_ITEM_TAIL]	;@13769
	push	cs	;@1376D
	call	ADDRESS_HANDLE	;@1376E
	mov	dx, ax	;@13771
	mov	word ptr ds:[OBJ_ITEM_TAIL], dx	;@13773
	mov	word ptr es:[bp+OBJ_PREV], cx	;@13777
	mov	word ptr es:[bp+OBJ_NEXT], 0	;@1377B
	jcxz	@@1	;@13781
	push	ds	;@13783
	push	bp	;@13784
	push	es	;@13785
	mov	ax, cx	;@13786
	push	cs	;@13788
	call	HANDLE_ADDRESS	;@13789
	push	es	;@1378C
	pop	ds	;@1378D
	mov	word ptr ds:[bp+OBJ_NEXT], dx	;@1378E
	pop	es	;@13792
	pop	bp	;@13793
	pop	ds	;@13794
	jmp	short @@2	;@13795
@@1:	mov	word ptr ds:[OBJ_ITEM_HEAD], dx	;@13797
@@2:	pop	dx	;@1379B
	xor	ax, ax	;@1379C
	mov	word ptr es:[bp+1Ch], ax	;@1379E
	mov	word ptr es:[bp+1Eh], ax	;@137A2
	pop	cx	;@137A6
	pop	ax	;@137A7
	mov	word ptr es:[bp+OBJ_NAME], ax	;@137A8
	mov	byte ptr es:[bp+OBJ_NAME_LENGTH], cl	;@137AC
	ret	;@137B0

; FREE_OBJ_CHILDREN: free the object item ES:BP's sub-items (the stream at +0Ch, each with
; FREE_OBJ_ITEM), and clear its stream ends (+0Ch, +0Eh), its size (+10h, +12h) and its pending
; entries (+1Ch, +1Eh). Returns AX = 0, which OBJ_NEXT_PASS stores as OSEG_SEARCH.
FREE_OBJ_CHILDREN:	mov	cx, word ptr es:[bp+DLIST_FIRST]	;@137B1
	push	es	;@137B5
	push	bp	;@137B6
@@1:	jcxz	@@2	;@137B7
	mov	ax, cx	;@137B9
	push	cs	;@137BB
	call	HANDLE_ADDRESS	;@137BC
	push	word ptr es:[bp+OBJ_NEXT]	;@137BF
	call	FREE_OBJ_ITEM	;@137C3
	pop	cx	;@137C6
	jmp	@@1	;@137C7
@@2:	pop	bp	;@137C9
	pop	es	;@137CA
	xor	ax, ax	;@137CB
	mov	word ptr es:[bp+DLIST_FIRST], ax	;@137CD
	mov	word ptr es:[bp+DLIST_LAST], ax	;@137D1
	mov	word ptr es:[bp+DLIST_SIZE], ax	;@137D5
	mov	word ptr es:[bp+DLIST_SIZE_HIGH], ax	;@137D9
	mov	word ptr es:[bp+DLIST_FIXUPS], ax	;@137DD
	mov	word ptr es:[bp+DLIST_PENDING], ax	;@137E1
	ret	;@137E5

; FREE_OBJ_ITEM: see the comment at OBJ_FREE_ALL, above.
FREE_OBJ_ITEM:	mov	al, byte ptr es:[bp+OBJ_KIND]	;@137E6
	cmp	al, 3	;@137EA
	jb	@@3	;@137EC
	cmp	al, 8	;@137EE
	jb	@@2	;@137F0
@@1:	push	cs	;@137F2
	call	ADDRESS_HANDLE	;@137F3
	mov	dx, 2	;@137F6
	push	cs	;@137F9
	call	FREE_BLOCK	;@137FA
	ret	;@137FD
@@2:	push	cs	;@137FE
	call	ADDRESS_HANDLE	;@137FF
	mov	dl, byte ptr es:[bp+SENT_PARAS]	;@13802
	xor	dh, dh	;@13806
	push	cs	;@13808
	call	FREE_BLOCK	;@13809
	ret	;@1380C
@@3:	mov	cx, word ptr es:[bp+DLIST_FIRST]	;@1380D
@@4:	jcxz	@@1	;@13811
	push	es	;@13813
	push	bp	;@13814
	mov	ax, cx	;@13815
	push	cs	;@13817
	call	HANDLE_ADDRESS	;@13818
	push	word ptr es:[bp+OBJ_NEXT]	;@1381B
	call	FREE_OBJ_ITEM	;@1381F
	pop	cx	;@13822
	pop	bp	;@13823
	pop	es	;@13824
	jmp	@@4	;@13825

; OBJ_ALLOC: DX paragraphs for an object item, from the item pool ([OBJ_POOL_SEG], [OBJ_POOL_LEFT] left).
OBJ_ALLOC:	cmp	word ptr ds:[OBJ_POOL_LEFT], dx	;@13827
	jae	@@2	;@1382B
	push	dx	;@1382D
	mov	dx, word ptr ds:[OBJ_POOL_LEFT]	;@1382E
	and	dx, dx	;@13832
	je	@@1	;@13834
	mov	ax, word ptr ds:[OBJ_POOL_SEG]	;@13836
	push	cs	;@13839
	call	FREE_BLOCK	;@1383A
	mov	word ptr ds:[OBJ_POOL_LEFT], 0	;@1383D
@@1:	pop	dx	;@13843
	mov	ax, dx	;@13844
	mov	cx, 100h	;@13846
	push	cs	;@13849
	call	ALLOC_BLOCK	;@1384A
	mov	word ptr ds:[OBJ_POOL_LEFT], cx	;@1384D
	mov	word ptr ds:[OBJ_POOL_SEG], ax	;@13851
@@2:	mov	ax, word ptr ds:[OBJ_POOL_SEG]	;@13854
	add	word ptr ds:[OBJ_POOL_SEG], dx	;@13857
	sub	word ptr ds:[OBJ_POOL_LEFT], dx	;@1385B
	ret	;@1385F

; SEGMENT_FLUSH_FIXUPS: put the data list ES:BP's pending fixup block (+1Eh) into its stream just
; before the entry at the end-of-pass replay's search position (+1Ah); the block becomes the list
; head (+0Ch) when that entry is first. The block is then shrunk to its contents (OBJ_SHRINK).
; Nothing is done when no block is pending.
SEGMENT_FLUSH_FIXUPS:	xor	ax, ax	;@13860
	xchg	word ptr es:[bp+DLIST_FIXUPS], ax	;@13862
	or	ax, ax	;@13866
	je	@@3	;@13868
	push	si	;@1386A
	push	cx	;@1386B
	mov	cx, es	;@1386C
	mov	ds, cx	;@1386E
	mov	si, bp	;@13870
	push	cs	;@13872
	call	HANDLE_ADDRESS	;@13873
	mov	cx, word ptr [si+DLIST_SEARCH]	;@13876
	mov	word ptr es:[bp+OBJ_NEXT], cx	;@13879
	push	ax	;@1387D
	mov	ax, cx	;@1387E
	push	cs	;@13880
	call	HANDLE_ADDRESS	;@13881
	pop	ax	;@13884
	mov	cx, word ptr es:[bp+OBJ_PREV]	;@13885
	mov	word ptr es:[bp+OBJ_PREV], ax	;@13889
	jcxz	@@1	;@1388D
	push	ax	;@1388F
	mov	ax, cx	;@13890
	push	cs	;@13892
	call	HANDLE_ADDRESS	;@13893
	pop	ax	;@13896
	mov	word ptr es:[bp+OBJ_NEXT], ax	;@13897
	jmp	short @@2	;@1389B
@@1:	mov	word ptr [si+DLIST_FIRST], ax	;@1389D
@@2:	push	cs	;@138A0
	call	HANDLE_ADDRESS	;@138A1
	mov	word ptr es:[bp+OBJ_PREV], cx	;@138A4
	jmp	short OBJ_SHRINK	;@138A8
@@3:	ret	;@138AA

; SEGMENT_FLUSH_PENDING, SEGMENT_FLUSH_LIST: the segment ES:BP's pending entries (+1Eh, then +1Ch; or
; the list at DI) moved to the end of its data stream.
SEGMENT_FLUSH_PENDING:	mov	di, 1Eh	;@138AB
	call	SEGMENT_FLUSH_LIST	;@138AE
	mov	di, 1Ch	;@138B1
SEGMENT_FLUSH_LIST:	xor	ax, ax	;@138B4
	xchg	word ptr es:[bp+di], ax	;@138B6
	or	ax, ax	;@138B9
	je	OBJ_SHRINK_RET	;@138BB
	push	si	;@138BD
	push	cx	;@138BE
	mov	cx, es	;@138BF
	mov	ds, cx	;@138C1
	mov	si, bp	;@138C3
	mov	cx, word ptr [si+DLIST_LAST]	;@138C5
	jcxz	@@1	;@138C8
	push	ax	;@138CA
	mov	ax, cx	;@138CB
	push	cs	;@138CD
	call	HANDLE_ADDRESS	;@138CE
	pop	ax	;@138D1
	mov	word ptr es:[bp+OBJ_NEXT], ax	;@138D2
	jmp	short @@2	;@138D6
@@1:	mov	word ptr [si+DLIST_FIRST], ax	;@138D8
@@2:	mov	word ptr [si+DLIST_LAST], ax	;@138DB
	push	cs	;@138DE
	call	HANDLE_ADDRESS	;@138DF
	mov	word ptr es:[bp+OBJ_PREV], cx	;@138E2
	mov	word ptr es:[bp+OBJ_NEXT], 0	;@138E6
; OBJ_SHRINK: the entry ES:BP now linked into the stream: its block cut to its used length
; (+6 in paragraphs, the new size kept in +5), the rest freed (FREE_BLOCK); ES:BP the segment again.
OBJ_SHRINK:	mov	ax, word ptr es:[bp+SENT_USED]	;@138EC
	add	ax, 0Fh	;@138F0
	mov	cl, 4	;@138F3
	shr	ax, cl	;@138F5
	push	dx	;@138F7
	mov	dx, ax	;@138F8
	xchg	byte ptr es:[bp+SENT_PARAS], dl	;@138FA
	push	ax	;@138FE
	push	cs	;@138FF
	call	ADDRESS_HANDLE	;@13900
	mov	cx, ax	;@13903
	mov	ax, ds	;@13905
	mov	es, ax	;@13907
	mov	bp, si	;@13909
	mov	ax, ss	;@1390B
	mov	ds, ax	;@1390D
	pop	ax	;@1390F
	sub	dx, ax	;@13910
	je	@@1	;@13912
	add	ax, cx	;@13914
	push	cs	;@13916
	call	FREE_BLOCK	;@13917
@@1:	pop	dx	;@1391A
	pop	cx	;@1391B
	pop	si	;@1391C
; OBJ_SHRINK_RET: return: the end of OBJ_SHRINK. SEGMENT_FLUSH_LIST also jumps here when there is
; no entry at ES:BP+DI (the word there is 0) (formerly OBJ_ALLOC_RET).
OBJ_SHRINK_RET:	ret	;@1391D

; FOR_EACH_OF_KIND_2: FOR_EACH_OF_KIND again (another copy in this module).
FOR_EACH_OF_KIND_2:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@1391E
@@1:	jcxz	@@3	;@13922
	push	ax	;@13924
	mov	ax, cx	;@13925
	push	cs	;@13927
	call	HANDLE_ADDRESS	;@13928
	pop	ax	;@1392B
	push	word ptr es:[bp+OBJ_NEXT]	;@1392C
	cmp	byte ptr es:[bp+OBJ_KIND], al	;@13930
	jne	@@2	;@13934
	push	ax	;@13936
	push	bx	;@13937
	call	bx	;@13938
	pop	bx	;@1393A
	pop	ax	;@1393B
@@2:	pop	cx	;@1393C
	jmp	@@1	;@1393D
@@3:	ret	;@1393F
; OBJ_WRITE_DEPENDENCY: a dependency item's record (COMENT E9h): its name, file time and date,
; through WRITE_DEPENDENCY.
OBJ_WRITE_DEPENDENCY	label	near
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13940
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13944
	mov	bx, word ptr es:[bp+ODEP_TIME]	;@13948
	mov	dx, word ptr es:[bp+ODEP_DATE]	;@1394C
	mov	word ptr es:[bp+OBJ_INDEX], 0	;@13950
	jmp	WRITE_DEPENDENCY	;@13956
; OBJ_WRITE_INCLUDELIB: an INCLUDELIB item's record (COMENT 9Fh), through WRITE_INCLUDELIB.
OBJ_WRITE_INCLUDELIB	label	near
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13959
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@1395D
	jmp	WRITE_INCLUDELIB	;@13961

; OBJ_WRITE_LINE_NUMBERS, OBJ_WRITE_LINE_DELTAS: the line-number records. OBJ_WRITE_LINE_NUMBERS
; walks the line stream blocks (object items of kind 4, made by STREAM_NOTE_LINE) with
; OBJ_WRITE_LINE_DELTAS. When there were none and /zi (OPTION_FLAGS 4000h) is on, it writes
; instead the source file record (WRITE_SOURCE_FILE) of the first dependency item (kind 8),
; keeping its index at +8. OBJ_WRITE_LINE_DELTAS reads one block ES:BP. A nonzero byte is a step:
; its high nibble is added to the line and its low nibble to the offset. A 0 byte starts a full
; entry (source file item, segment, group, offset as two words, line); a change of file first
; writes that file's source file record (WRITE_SOURCE_FILE, its index kept at the item's +8). Each
; line is written by WRITE_LINE_ENTRY (formerly OBJ_WRITE_SOURCE_NAMES).
OBJ_WRITE_LINE_NUMBERS:	mov	word ptr ds:[LINE_SOURCE_FILE], 0	;@13964
	call	CLEAR_PENDING_RECORD	;@1396A
	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0	;@1396D
	mov	bx, offset OBJ_WRITE_LINE_DELTAS	;@13972
	mov	al, 4	;@13975
	call	FOR_EACH_OF_KIND	;@13977
	call	FLUSH_PENDING_RECORD	;@1397A
	cmp	byte ptr ds:[KIND_ITEM_WRITTEN], 0	;@1397D
	je	@@1	;@13982
	ret	;@13984
@@1:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@13985
	je	@@4	;@1398B
	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@1398D
@@2:	jcxz	@@4	;@13991
	mov	ax, cx	;@13993
	push	cs	;@13995
	call	HANDLE_ADDRESS	;@13996
	cmp	byte ptr es:[bp+OBJ_KIND], 8	;@13999
	je	@@3	;@1399E
	mov	cx, word ptr es:[bp+OBJ_NEXT]	;@139A0
	jmp	@@2	;@139A4
@@3:	push	es	;@139A6
	push	bp	;@139A7
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@139A8
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@139AC
	mov	bx, word ptr es:[bp+ODEP_TIME]	;@139B0
	mov	dx, word ptr es:[bp+ODEP_DATE]	;@139B4
	mov	bp, word ptr es:[bp+OBJ_INDEX]	;@139B8
	call	WRITE_SOURCE_FILE	;@139BC
	pop	bp	;@139BF
	pop	es	;@139C0
	mov	word ptr es:[bp+OBJ_INDEX], ax	;@139C1
@@4:	ret	;@139C5
OBJ_WRITE_LINE_DELTAS	label	near
	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0FFh	;@139C6
	mov	si, bp	;@139CB
	add	si, 8	;@139CD
	mov	cx, word ptr es:[bp+SENT_USED]	;@139D0
	add	cx, bp	;@139D4
	cmp	cx, si	;@139D6
	je	@@6	;@139D8
@@5:	push	cx	;@139DA
	mov	al, byte ptr es:[si]	;@139DB
	inc	si	;@139DE
	and	al, al	;@139DF
	je	@@7	;@139E1
	mov	bl, al	;@139E3
	and	ax, 0Fh	;@139E5
	add	word ptr ds:[LINE_OFFSET], ax	;@139E8
	adc	word ptr ds:[LINE_OFFSET+2], 0	;@139EC
	mov	cl, 4	;@139F1
	shr	bl, cl	;@139F3
	and	bx, 0Fh	;@139F5
	add	word ptr ds:[LINE_NUMBER], bx	;@139F8
	jmp	short @@9	;@139FC
@@6:	ret	;@139FE
@@7:	mov	ax, word ptr es:[si]	;@139FF
	cmp	ax, word ptr ds:[LINE_SOURCE_FILE]	;@13A02
	je	@@8	;@13A06
	mov	word ptr ds:[LINE_SOURCE_FILE], ax	;@13A08
	push	es	;@13A0B
	push	bp	;@13A0C
	push	si	;@13A0D
	call	FLUSH_PENDING_RECORD	;@13A0E
	mov	ax, word ptr ds:[LINE_SOURCE_FILE]	;@13A11
	push	cs	;@13A14
	call	HANDLE_ADDRESS	;@13A15
	push	es	;@13A18
	push	bp	;@13A19
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13A1A
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13A1E
	mov	bx, word ptr es:[bp+ODEP_TIME]	;@13A22
	mov	dx, word ptr es:[bp+ODEP_DATE]	;@13A26
	mov	bp, word ptr es:[bp+OBJ_INDEX]	;@13A2A
	call	WRITE_SOURCE_FILE	;@13A2E
	pop	bp	;@13A31
	pop	es	;@13A32
	mov	word ptr es:[bp+OBJ_INDEX], ax	;@13A33
	call	CLEAR_PENDING_RECORD	;@13A37
	pop	si	;@13A3A
	pop	bp	;@13A3B
	pop	es	;@13A3C
@@8:	mov	ax, word ptr es:[si+LNE_SEGMENT]	;@13A3D
	mov	word ptr ds:[LINE_SEGMENT], ax	;@13A41
	mov	ax, word ptr es:[si+LNE_GROUP]	;@13A44
	mov	word ptr ds:[LINE_GROUP], ax	;@13A48
	mov	ax, word ptr es:[si+LNE_OFFSET]	;@13A4B
	mov	word ptr ds:[LINE_OFFSET], ax	;@13A4F
	mov	ax, word ptr es:[si+LNE_OFFSET_HIGH]	;@13A52
	mov	word ptr ds:[LINE_OFFSET+2], ax	;@13A56
	mov	ax, word ptr es:[si+LNE_LINE]	;@13A59
	mov	word ptr ds:[LINE_NUMBER], ax	;@13A5D
	add	si, 0Ch	;@13A60
@@9:	call	WRITE_LINE_ENTRY	;@13A63
	pop	cx	;@13A66
	cmp	si, cx	;@13A67
	je	@@10	;@13A69
	jmp	@@5	;@13A6B
@@10:	ret	;@13A6E

; WRITE_DEBUG_STREAMS: the debug entry stream (object items of kind 5): ?DEBUG C records and ?DEBUG
; L lines, scopes (PROC/ENDP and ?DEBUG B/E), and local symbol records for labels, frame items and
; structure names; each entry written by its handler in the table DEBUG_STREAM_HANDLERS.
WRITE_DEBUG_STREAMS:	call	CLEAR_PENDING_RECORD	;@13A6F
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13A72
	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@13A77
@@1:	jcxz	@@3	;@13A7B
	mov	ax, cx	;@13A7D
	push	cs	;@13A7F
	call	HANDLE_ADDRESS	;@13A80
	cmp	byte ptr es:[bp+OBJ_KIND], 5	;@13A83
	je	@@4	;@13A88
@@2:	mov	cx, word ptr es:[bp+OBJ_NEXT]	;@13A8A
	jmp	@@1	;@13A8E
@@3:	jmp	END_LINE_RECORD	;@13A90
@@4:	mov	si, bp	;@13A93
	add	si, 8	;@13A95
@@5:	mov	cx, word ptr es:[bp+SENT_USED]	;@13A98
	add	cx, bp	;@13A9C
	cmp	si, cx	;@13A9E
	je	@@2	;@13AA0
	mov	bl, byte ptr es:[si]	;@13AA2
	xor	bh, bh	;@13AA5
	shl	bx, 1	;@13AA7
	call	word ptr [bx+DEBUG_STREAM_HANDLERS]	;@13AA9
	jmp	@@5	;@13AAD

; STREAM_COMMENT, STREAM_COMMENT_END: entries 0 and 1: a ?DEBUG C record's bytes (given in hex
; text) added to the pending record; the record ended.
STREAM_COMMENT:	call	END_LINES	;@13AAF
	mov	ax, word ptr es:[si+DQC_TEXT]	;@13AB2
	mov	cl, byte ptr es:[si+DQC_LENGTH]	;@13AB6
	add	si, 4	;@13ABA
	push	si	;@13ABD
	push	es	;@13ABE
	push	bp	;@13ABF
	call	WRITE_HEX_BYTES	;@13AC0
	pop	bp	;@13AC3
	pop	es	;@13AC4
	pop	si	;@13AC5
	ret	;@13AC6
STREAM_COMMENT_END:	push	si	;@13AC7
	push	es	;@13AC8
	push	bp	;@13AC9
	call	FLUSH_PENDING_RECORD	;@13ACA
	pop	bp	;@13ACD
	pop	es	;@13ACE
	pop	si	;@13ACF
	add	si, 1	;@13AD0
	jmp	CLEAR_PENDING_RECORD	;@13AD3

; STREAM_BEGIN_SCOPE, STREAM_END_SCOPE: entries 4 and 5 (made by DEBUG_ENTRY_BEGIN_SCOPE and
; DEBUG_ENTRY_END_SCOPE). STREAM_BEGIN_SCOPE first looks ahead, across later kind 5 blocks. When
; nothing but nested begin and end pairs comes before its matching end, the scope is empty and is
; skipped whole, with ES:SI left past its end entry and nothing written. Otherwise it writes the
; scope-begin record (WRITE_BEGIN_SCOPE: AX the index (+8) of the entry's data list, BX:DX the
; offset). STREAM_END_SCOPE writes the scope-end record (WRITE_END_SCOPE_3, offset BX:DX). Each,
; when it writes its record, first ends the pending record (END_LINE_RECORD) and afterwards leaves
; no line record open (LINES_RECORD_OPEN 0).
STREAM_BEGIN_SCOPE:	push	es	;@13AD6
	push	bp	;@13AD7
	push	si	;@13AD8
	xor	cx, cx	;@13AD9
@@6:	mov	al, byte ptr es:[si]	;@13ADB
	cmp	al, 4	;@13ADE
	je	@@8	;@13AE0
	cmp	al, 5	;@13AE2
	je	@@9	;@13AE4
@@7:	pop	si	;@13AE6
	pop	bp	;@13AE7
	pop	es	;@13AE8
	call	END_LINE_RECORD	;@13AE9
	mov	ax, word ptr es:[si+DSCOPE_LIST]	;@13AEC
	mov	bx, word ptr es:[si+DSCOPE_OFFSET]	;@13AF0
	mov	dx, word ptr es:[si+DSCOPE_OFFSET_HIGH]	;@13AF4
	add	si, 7	;@13AF8
	push	es	;@13AFB
	push	bp	;@13AFC
	push	si	;@13AFD
	push	cs	;@13AFE
	call	HANDLE_ADDRESS	;@13AFF
	mov	ax, word ptr es:[bp+OBJ_INDEX]	;@13B02
	call	WRITE_BEGIN_SCOPE	;@13B06
	pop	si	;@13B09
	pop	bp	;@13B0A
	pop	es	;@13B0B
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13B0C
	jmp	CLEAR_PENDING_RECORD	;@13B11
@@8:	add	si, 7	;@13B14
	inc	cx	;@13B17
	jmp	short @@10	;@13B18
@@9:	add	si, 5	;@13B1A
	dec	cx	;@13B1D
	jne	@@10	;@13B1E
	pop	ax	;@13B20
	pop	ax	;@13B21
	pop	ax	;@13B22
	ret	;@13B23
@@10:	mov	ax, word ptr es:[bp+SENT_USED]	;@13B24
	add	ax, bp	;@13B28
	cmp	si, ax	;@13B2A
	jne	@@6	;@13B2C
@@11:	mov	ax, word ptr es:[bp+OBJ_NEXT]	;@13B2E
	and	ax, ax	;@13B32
	je	@@7	;@13B34
	push	cs	;@13B36
	call	HANDLE_ADDRESS	;@13B37
	cmp	byte ptr es:[bp+OBJ_KIND], 5	;@13B3A
	jne	@@11	;@13B3F
	mov	si, bp	;@13B41
	add	si, 8	;@13B43
	jmp	@@6	;@13B46
STREAM_END_SCOPE:	call	END_LINE_RECORD	;@13B48
	mov	bx, word ptr es:[si+DSEND_OFFSET]	;@13B4B
	mov	dx, word ptr es:[si+DSEND_OFFSET_HIGH]	;@13B4F
	add	si, 5	;@13B53
	push	es	;@13B56
	push	bp	;@13B57
	push	si	;@13B58
	call	WRITE_END_SCOPE_3	;@13B59
	pop	si	;@13B5C
	pop	bp	;@13B5D
	pop	es	;@13B5E
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13B5F
	jmp	CLEAR_PENDING_RECORD	;@13B64

; STREAM_LOCALS, STREAM_LOCALS_2, STREAM_LOCALS_3: entries 6, 7 and 8: local symbols records.
STREAM_LOCALS:	call	END_LINE_RECORD	;@13B67
	xor	di, di	;@13B6A
	mov	cx, word ptr es:[si+DLOC_GROUP]	;@13B6C
	cmp	cx, word ptr es:[si+DLOC_SEGMENT]	;@13B70
	je	@@12	;@13B74
	push	es	;@13B76
	push	bp	;@13B77
	mov	ax, cx	;@13B78
	push	cs	;@13B7A
	call	HANDLE_ADDRESS	;@13B7B
	mov	di, word ptr es:[bp+OBJ_INDEX]	;@13B7E
	pop	bp	;@13B82
	pop	es	;@13B83
@@12:	push	es	;@13B84
	push	bp	;@13B85
	push	si	;@13B86
	mov	bx, word ptr es:[si+DLOC_OFFSET]	;@13B87
	mov	dx, word ptr es:[si+DLOC_OFFSET_HIGH]	;@13B8B
	mov	bp, word ptr es:[si+DLOC_TYPE]	;@13B8F
	mov	ax, word ptr es:[si+DLOC_NAME]	;@13B93
	mov	cl, byte ptr es:[si+DLOC_NAME_LENGTH]	;@13B97
	mov	ch, byte ptr es:[si+DLOC_NAME_LENGTH+1]	;@13B9B
	push	ax	;@13B9F
	push	bp	;@13BA0
	mov	ax, word ptr es:[si+DLOC_SEGMENT]	;@13BA1
	push	cs	;@13BA5
	call	HANDLE_ADDRESS	;@13BA6
	mov	si, word ptr es:[bp+OBJ_INDEX]	;@13BA9
	pop	bp	;@13BAD
	pop	ax	;@13BAE
	call	WRITE_LOCALS	;@13BAF
	pop	si	;@13BB2
	pop	bp	;@13BB3
	pop	es	;@13BB4
	add	si, 0Fh	;@13BB5
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13BB8
	jmp	CLEAR_PENDING_RECORD	;@13BBD
STREAM_LOCALS_2:	call	END_LINE_RECORD	;@13BC0
	push	es	;@13BC3
	push	bp	;@13BC4
	mov	bx, word ptr es:[si+DSYM_OFFSET]	;@13BC5
	mov	dx, word ptr es:[si+DSYM_OFFSET_HIGH]	;@13BC9
	mov	bp, word ptr es:[si+DSYM_TYPE]	;@13BCD
	mov	ax, word ptr es:[si+DSYM_NAME]	;@13BD1
	mov	cl, byte ptr es:[si+DSYM_NAME_LENGTH]	;@13BD5
	add	si, 0Ah	;@13BD9
	push	si	;@13BDC
	call	WRITE_LOCALS_2	;@13BDD
	pop	si	;@13BE0
	pop	bp	;@13BE1
	pop	es	;@13BE2
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13BE3
	jmp	CLEAR_PENDING_RECORD	;@13BE8
STREAM_LOCALS_3:	call	END_LINE_RECORD	;@13BEB
	push	es	;@13BEE
	push	bp	;@13BEF
	mov	bp, word ptr es:[si+DSYM_TYPE]	;@13BF0
	mov	ax, word ptr es:[si+DSYM_NAME]	;@13BF4
	mov	cl, byte ptr es:[si+DSYM_NAME_LENGTH]	;@13BF8
	add	si, 6	;@13BFC
	push	si	;@13BFF
	call	WRITE_LOCALS_3	;@13C00
	pop	si	;@13C03
	pop	bp	;@13C04
	pop	es	;@13C05
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13C06
	jmp	CLEAR_PENDING_RECORD	;@13C0B

; STREAM_LINE, STREAM_LINE_STEP: entries 2 and 3: a line number and its offset (with the group and
; segment), or a step to the next (line and offset increments, a byte each), written as a line
; entry.
STREAM_LINE:	call	START_LINES	;@13C0E
	mov	ax, word ptr es:[si+DLINE_GROUP]	;@13C11
	mov	word ptr ds:[LINE_GROUP], ax	;@13C15
	mov	ax, word ptr es:[si+DLINE_SEGMENT]	;@13C18
	mov	word ptr ds:[LINE_SEGMENT], ax	;@13C1C
	mov	ax, word ptr es:[si+DLINE_LINE]	;@13C1F
	mov	word ptr ds:[LINE_NUMBER], ax	;@13C23
	mov	ax, word ptr es:[si+DLINE_OFFSET]	;@13C26
	mov	word ptr ds:[LINE_OFFSET], ax	;@13C2A
	mov	ax, word ptr es:[si+DLINE_OFFSET_HIGH]	;@13C2D
	mov	word ptr ds:[LINE_OFFSET+2], ax	;@13C31
	add	si, 0Bh	;@13C34
	jmp	short WRITE_LINE_ENTRY	;@13C37
STREAM_LINE_STEP:	call	START_LINES	;@13C39
	mov	al, byte ptr es:[si+DSTEP_LINE]	;@13C3C
	xor	ah, ah	;@13C40
	add	word ptr ds:[LINE_NUMBER], ax	;@13C42
	mov	al, byte ptr es:[si+DSTEP_OFFSET]	;@13C46
	add	word ptr ds:[LINE_OFFSET], ax	;@13C4A
	adc	word ptr ds:[LINE_OFFSET+2], 0	;@13C4E
	add	si, 3	;@13C53
	jmp	short WRITE_LINE_ENTRY	;@13C56

; END_LINE_RECORD, END_LINES, START_LINES: the pending record flushed before another kind of
; record; or ended if it holds line numbers ([LINES_RECORD_OPEN]); or a line-number record begun.
END_LINE_RECORD:	push	si	;@13C58
	push	es	;@13C59
	push	bp	;@13C5A
	cmp	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13C5B
	je	@@1	;@13C60
	call	FLUSH_PENDING_RECORD	;@13C62
	jmp	short @@2	;@13C65
@@1:	call	FLUSH_PENDING_RECORD	;@13C67
@@2:	pop	bp	;@13C6A
	pop	es	;@13C6B
	pop	si	;@13C6C
	ret	;@13C6D
END_LINES:	cmp	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13C6E
	je	@@1	;@13C73
	push	si	;@13C75
	push	es	;@13C76
	push	bp	;@13C77
	call	FLUSH_PENDING_RECORD	;@13C78
	pop	bp	;@13C7B
	pop	es	;@13C7C
	pop	si	;@13C7D
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13C7E
	jmp	CLEAR_PENDING_RECORD	;@13C83
@@1:	ret	;@13C86
START_LINES:	cmp	byte ptr ds:[LINES_RECORD_OPEN], 0	;@13C87
	jne	@@1	;@13C8C
	push	si	;@13C8E
	push	es	;@13C8F
	push	bp	;@13C90
	call	FLUSH_PENDING_RECORD	;@13C91
	pop	bp	;@13C94
	pop	es	;@13C95
	pop	si	;@13C96
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0FFh	;@13C97
	jmp	CLEAR_PENDING_RECORD	;@13C9C
@@1:	ret	;@13C9F

; WRITE_LINE_ENTRY: the current line ([LINE_OFFSET] offset, [LINE_NUMBER] line) in the line-number record of
; segment [LINE_SEGMENT] (group [LINE_GROUP]).
WRITE_LINE_ENTRY:	push	es	;@13CA0
	push	bp	;@13CA1
	push	si	;@13CA2
	mov	bx, word ptr ds:[LINE_OFFSET]	;@13CA3
	mov	dx, word ptr ds:[LINE_OFFSET+2]	;@13CA7
	mov	ax, word ptr ds:[LINE_NUMBER]	;@13CAB
	mov	si, word ptr ds:[LINE_SEGMENT]	;@13CAE
	mov	di, word ptr ds:[LINE_GROUP]	;@13CB2
	cmp	si, di	;@13CB6
	push	ax	;@13CB8
	je	@@1	;@13CB9
	mov	ax, di	;@13CBB
	push	cs	;@13CBD
	call	HANDLE_ADDRESS	;@13CBE
	mov	di, word ptr es:[bp+OBJ_INDEX]	;@13CC1
	jmp	short @@2	;@13CC5
@@1:	xor	di, di	;@13CC7
@@2:	mov	ax, si	;@13CC9
	push	cs	;@13CCB
	call	HANDLE_ADDRESS	;@13CCC
	mov	si, word ptr es:[bp+OBJ_INDEX]	;@13CCF
	pop	ax	;@13CD3
	call	WRITE_LINNUM_ENTRY	;@13CD4
	pop	si	;@13CD7
	pop	bp	;@13CD8
	pop	es	;@13CD9
	ret	;@13CDA

; OBJ_WRITE_DEBUG: with debug information (/zi), first the compile-parameters record
; (WRITE_COMPILE_PARAMS). Then, in list order, the type records of the type items: array types
; (1Fh, WRITE_TYPEDEF_8), pointer types (1Bh-1Eh: WRITE_TYPEDEF_3, _5, _6, _7), structure or
; record types (19h, WRITE_TYPEDEF) and union types (1Ah, WRITE_TYPEDEF_2). A structure, record or
; union type is written after its member records: the record fields (18h, WRITE_RECORD_FIELD) and
; structure members (17h, WRITE_STRUC_MEMBER) that come before it in the list since the previous
; one, ended by END_STRUC_MEMBERS. LINE_NUMBER is borrowed as the cursor of that member walk.
OBJ_WRITE_DEBUG:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@13CDB
	je	@@1	;@13CE1
	call	WRITE_COMPILE_PARAMS	;@13CE3
@@1:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@13CE6
	mov	word ptr ds:[LINE_NUMBER], cx	;@13CEA
@@2:	jcxz	@@4	;@13CEE
	mov	ax, cx	;@13CF0
	push	cs	;@13CF2
	call	HANDLE_ADDRESS	;@13CF3
	mov	al, byte ptr es:[bp+OBJ_KIND]	;@13CF6
	push	es	;@13CFA
	push	bp	;@13CFB
	cmp	al, 1Fh	;@13CFC
	je	@@5	;@13CFE
	cmp	al, 1Bh	;@13D00
	je	@@6	;@13D02
	cmp	al, 1Ch	;@13D04
	je	@@7	;@13D06
	cmp	al, 1Dh	;@13D08
	je	@@8	;@13D0A
	cmp	al, 1Eh	;@13D0C
	je	@@9	;@13D0E
	cmp	al, 19h	;@13D10
	je	@@11	;@13D12
	cmp	al, 1Ah	;@13D14
	je	@@12	;@13D16
@@3:	pop	bp	;@13D18
	pop	es	;@13D19
	mov	cx, word ptr es:[bp+OBJ_NEXT]	;@13D1A
	jmp	@@2	;@13D1E
@@4:	ret	;@13D20
@@5:	mov	bx, word ptr es:[bp+OTYPE_BASE]	;@13D21
	mov	ax, word ptr es:[bp+OTYPE_COUNT]	;@13D25
	mov	dx, word ptr es:[bp+OTYPE_COUNT_HIGH]	;@13D29
	mov	bp, word ptr es:[bp+OTYPE_INDEX]	;@13D2D
	call	WRITE_TYPEDEF_8	;@13D31
	jmp	@@3	;@13D34
@@6:	mov	si, offset WRITE_TYPEDEF_3	;@13D36
	jmp	short @@10	;@13D39
@@7:	mov	si, offset WRITE_TYPEDEF_5	;@13D3B
	jmp	short @@10	;@13D3E
@@8:	mov	si, offset WRITE_TYPEDEF_6	;@13D40
	jmp	short @@10	;@13D43
@@9:	mov	si, offset WRITE_TYPEDEF_7	;@13D45
@@10:	mov	bx, word ptr es:[bp+OTYPE_BASE]	;@13D48
	mov	bp, word ptr es:[bp+OTYPE_INDEX]	;@13D4C
	call	si	;@13D50
	jmp	@@3	;@13D52
@@11:	mov	si, offset WRITE_TYPEDEF	;@13D54
	jmp	short @@13	;@13D57
@@12:	mov	si, offset WRITE_TYPEDEF_2	;@13D59
@@13:	push	si	;@13D5C
	call	CLEAR_PENDING_RECORD	;@13D5D
	push	cs	;@13D60
	call	ADDRESS_HANDLE	;@13D61
@@14:	mov	cx, word ptr ds:[LINE_NUMBER]	;@13D64
	push	ax	;@13D68
	mov	ax, cx	;@13D69
	push	cs	;@13D6B
	call	HANDLE_ADDRESS	;@13D6C
	pop	ax	;@13D6F
	mov	dx, word ptr es:[bp+OBJ_NEXT]	;@13D70
	mov	word ptr ds:[LINE_NUMBER], dx	;@13D74
	cmp	ax, cx	;@13D78
	je	@@16	;@13D7A
	cmp	byte ptr es:[bp+OBJ_KIND], 18h	;@13D7C
	jne	@@15	;@13D81
	push	ax	;@13D83
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13D84
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13D88
	mov	bl, byte ptr es:[bp+OFLD_WIDTH]	;@13D8C
	mov	bp, word ptr es:[bp+OBJ_INDEX]	;@13D90
	call	WRITE_RECORD_FIELD	;@13D94
	pop	ax	;@13D97
	jmp	@@14	;@13D98
@@15:	cmp	byte ptr es:[bp+OBJ_KIND], 17h	;@13D9A
	jne	@@14	;@13D9F
	push	ax	;@13DA1
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13DA2
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13DA6
	mov	bx, word ptr es:[bp+OMEM_OFFSET]	;@13DAA
	mov	dx, word ptr es:[bp+OMEM_OFFSET_HIGH]	;@13DAE
	mov	bp, word ptr es:[bp+OBJ_INDEX]	;@13DB2
	call	WRITE_STRUC_MEMBER	;@13DB6
	pop	ax	;@13DB9
	jmp	@@14	;@13DBA
@@16:	push	ax	;@13DBC
	call	END_STRUC_MEMBERS	;@13DBD
	pop	ax	;@13DC0
	push	cs	;@13DC1
	call	HANDLE_ADDRESS	;@13DC2
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13DC5
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13DC9
	mov	bx, word ptr es:[bp+OSTR_SIZE]	;@13DCD
	mov	dx, word ptr es:[bp+OSTR_SIZE_HIGH]	;@13DD1
	mov	bp, word ptr es:[bp+OBJ_INDEX]	;@13DD5
	pop	si	;@13DD9
	call	si	;@13DDA
	jmp	@@3	;@13DDC
; OBJ_WRITE_LOCALS_SEG: an item of kind 14h written as Turbo Debugger's local symbol record
; (WRITE_LOCALS), with the indexes of the items at +0Ah and +10h (segment and group, inferred).
OBJ_WRITE_LOCALS_SEG	label	near
	xor	di, di	;@13DDF
	mov	cx, word ptr es:[bp+OLOC_GROUP]	;@13DE1
	cmp	cx, word ptr es:[bp+OLOC_SEGMENT]	;@13DE5
	je	@@17	;@13DE9
	push	es	;@13DEB
	push	bp	;@13DEC
	mov	ax, cx	;@13DED
	push	cs	;@13DEF
	call	HANDLE_ADDRESS	;@13DF0
	mov	di, word ptr es:[bp+OBJ_INDEX]	;@13DF3
	pop	bp	;@13DF7
	pop	es	;@13DF8
@@17:	mov	bx, word ptr es:[bp+OLOC_OFFSET]	;@13DF9
	mov	dx, word ptr es:[bp+OLOC_OFFSET_HIGH]	;@13DFD
	push	es	;@13E01
	push	bp	;@13E02
	mov	ax, word ptr es:[bp+OLOC_SEGMENT]	;@13E03
	push	cs	;@13E07
	call	HANDLE_ADDRESS	;@13E08
	mov	si, word ptr es:[bp+OBJ_INDEX]	;@13E0B
	pop	bp	;@13E0F
	pop	es	;@13E10
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13E11
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13E15
	xor	ch, ch	;@13E19
	mov	bp, word ptr es:[bp+OBJ_INDEX]	;@13E1B
	jmp	WRITE_LOCALS	;@13E1F
; OBJ_WRITE_LOCALS, OBJ_WRITE_LOCALS_2: object items of kinds 15h and 16h: Turbo Debugger's local
; symbol records.
OBJ_WRITE_LOCALS	label	near
	mov	bx, word ptr es:[bp+OLOC_OFFSET]	;@13E22
	mov	dx, word ptr es:[bp+OLOC_OFFSET_HIGH]	;@13E26
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13E2A
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13E2E
	mov	bp, word ptr es:[bp+OBJ_INDEX]	;@13E32
	jmp	WRITE_LOCALS_2	;@13E36
OBJ_WRITE_LOCALS_2	label	near
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13E39
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13E3D
	mov	bp, word ptr es:[bp+OBJ_INDEX]	;@13E41
	jmp	WRITE_LOCALS_3	;@13E45

; ORDER_SEGMENTS: with /a (alphabetic segment order), the segment items sorted by name.
ORDER_SEGMENTS:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@13E48
	jcxz	@@6	;@13E4C
@@1:	mov	ax, cx	;@13E4E
	push	cs	;@13E50
	call	HANDLE_ADDRESS	;@13E51
	cmp	byte ptr es:[bp+OBJ_KIND], 0	;@13E54
	je	@@4	;@13E59
@@2:	mov	cx, word ptr es:[bp+OBJ_NEXT]	;@13E5B
@@3:	jcxz	@@5	;@13E5F
	jmp	@@1	;@13E61
@@4:	test	byte ptr es:[bp+OSEG_ATTR], 2	;@13E63
	jne	@@2	;@13E68
	call	@@19	;@13E6A
	push	cs	;@13E6D
	call	ADDRESS_HANDLE	;@13E6E
	mov	dx, ax	;@13E71
	push	cx	;@13E73
	call	@@7	;@13E74
	pop	cx	;@13E77
	jmp	@@3	;@13E78
@@5:	mov	ax, word ptr ds:[SORTED_SEGMENT_HEAD]	;@13E7A
	and	ax, ax	;@13E7D
	je	@@6	;@13E7F
	xchg	word ptr ds:[OBJ_ITEM_HEAD], ax	;@13E81
	push	ax	;@13E85
	mov	ax, word ptr ds:[SORTED_SEGMENT_TAIL]	;@13E86
	push	cs	;@13E89
	call	HANDLE_ADDRESS	;@13E8A
	pop	ax	;@13E8D
	mov	word ptr es:[bp+OBJ_NEXT], ax	;@13E8E
	and	ax, ax	;@13E92
	je	@@6	;@13E94
	push	ax	;@13E96
	push	cs	;@13E97
	call	ADDRESS_HANDLE	;@13E98
	mov	cx, ax	;@13E9B
	pop	ax	;@13E9D
	push	cs	;@13E9E
	call	HANDLE_ADDRESS	;@13E9F
	mov	word ptr es:[bp+OBJ_PREV], cx	;@13EA2
@@6:	ret	;@13EA6
@@7:	mov	cx, word ptr ds:[SORTED_SEGMENT_HEAD]	;@13EA7
@@8:	jcxz	@@9	;@13EAB
	push	cx	;@13EAD
	push	dx	;@13EAE
	mov	ax, cx	;@13EAF
	call	@@14	;@13EB1
	pop	dx	;@13EB4
	pop	cx	;@13EB5
	jae	@@9	;@13EB6
	mov	ax, cx	;@13EB8
	push	cs	;@13EBA
	call	HANDLE_ADDRESS	;@13EBB
	mov	cx, word ptr es:[bp+OBJ_NEXT]	;@13EBE
	jmp	@@8	;@13EC2
@@9:	mov	ax, dx	;@13EC4
	push	cs	;@13EC6
	call	HANDLE_ADDRESS	;@13EC7
	push	bp	;@13ECA
	push	es	;@13ECB
	push	cs	;@13ECC
	call	ADDRESS_HANDLE	;@13ECD
	mov	dx, ax	;@13ED0
	jcxz	@@10	;@13ED2
	push	ds	;@13ED4
	mov	ax, cx	;@13ED5
	push	cs	;@13ED7
	call	HANDLE_ADDRESS	;@13ED8
	push	es	;@13EDB
	pop	ds	;@13EDC
	mov	ax, word ptr ds:[bp+OBJ_PREV]	;@13EDD
	mov	word ptr ds:[bp+OBJ_PREV], dx	;@13EE1
	pop	ds	;@13EE5
	jmp	short @@11	;@13EE6
@@10:	mov	ax, word ptr ds:[SORTED_SEGMENT_TAIL]	;@13EE8
	mov	word ptr ds:[SORTED_SEGMENT_TAIL], dx	;@13EEB
@@11:	and	ax, ax	;@13EEF
	je	@@12	;@13EF1
	push	ds	;@13EF3
	push	cs	;@13EF4
	call	HANDLE_ADDRESS	;@13EF5
	push	es	;@13EF8
	pop	ds	;@13EF9
	mov	word ptr ds:[bp+OBJ_NEXT], dx	;@13EFA
	pop	ds	;@13EFE
	jmp	short @@13	;@13EFF
@@12:	mov	word ptr ds:[SORTED_SEGMENT_HEAD], dx	;@13F01
@@13:	pop	es	;@13F05
	pop	bp	;@13F06
	mov	word ptr es:[bp+OBJ_PREV], ax	;@13F07
	mov	word ptr es:[bp+OBJ_NEXT], cx	;@13F0B
	ret	;@13F0F
@@14:	push	cs	;@13F10
	call	HANDLE_ADDRESS	;@13F11
	call	@@18	;@13F14
	push	es	;@13F17
	mov	si, di	;@13F18
	mov	bx, cx	;@13F1A
	mov	ax, dx	;@13F1C
	push	cs	;@13F1E
	call	HANDLE_ADDRESS	;@13F1F
	call	@@18	;@13F22
	pop	ds	;@13F25
	cmp	cx, bx	;@13F26
	mov	bh, cl	;@13F28
	jb	@@15	;@13F2A
	mov	cl, bl	;@13F2C
@@15:	repe cmpsb	;@13F2E
	je	@@17	;@13F30
@@16:	mov	ax, ss	;@13F32
	mov	ds, ax	;@13F34
	ret	;@13F36
@@17:	cmp	bl, bh	;@13F37
	jmp	@@16	;@13F39
@@18:	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13F3B
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13F3F
	mov	ch, 0	;@13F43
	push	cs	;@13F45
	call	SMALL_HANDLE_ADDRESS	;@13F46
	ret	;@13F49
@@19:	push	bp	;@13F4A
	push	es	;@13F4B
	mov	dx, word ptr es:[bp+OBJ_PREV]	;@13F4C
	mov	cx, word ptr es:[bp+OBJ_NEXT]	;@13F50
	jcxz	@@20	;@13F54
	push	ds	;@13F56
	mov	ax, cx	;@13F57
	push	cs	;@13F59
	call	HANDLE_ADDRESS	;@13F5A
	push	es	;@13F5D
	pop	ds	;@13F5E
	mov	word ptr ds:[bp+OBJ_PREV], dx	;@13F5F
	pop	ds	;@13F63
	jmp	short @@21	;@13F64
@@20:	mov	word ptr ds:[OBJ_ITEM_TAIL], dx	;@13F66
@@21:	and	dx, dx	;@13F6A
	je	@@22	;@13F6C
	push	ds	;@13F6E
	mov	ax, dx	;@13F6F
	push	cs	;@13F71
	call	HANDLE_ADDRESS	;@13F72
	push	es	;@13F75
	pop	ds	;@13F76
	mov	word ptr ds:[bp+OBJ_NEXT], cx	;@13F77
	pop	ds	;@13F7B
	jmp	short @@23	;@13F7C
@@22:	mov	word ptr ds:[OBJ_ITEM_HEAD], cx	;@13F7E
@@23:	pop	es	;@13F82
	pop	bp	;@13F83
	ret	;@13F84
; OBJ_WRITE_MODULE, OBJ_WRITE_DEPENDENCY, OBJ_WRITE_INCLUDELIB, OBJ_WRITE_GROUP, OBJ_WRITE_EXTERN,
; OBJ_WRITE_SEGMENT, OBJ_WRITE_SEGMENT_2: write an object item's records, called by
; WRITE_OBJECT_MODULE through FOR_EACH_OF_KIND. OBJ_WRITE_MODULE writes the module's THEADR
; (WRITE_THEADR) and sets KIND_ITEM_WRITTEN. OBJ_WRITE_SEGMENT writes, for a segment without
; OSEG_ATTR bit 1, its LNAMES and SEGDEF (WRITE_LNAMES_SEGDEF: name, frame, class, attributes,
; size), keeping its index at +8. OBJ_WRITE_GROUP writes a group's GRPDEF with its segments'
; indexes, keeping its index at +8. OBJ_WRITE_SEGMENT_2 writes a segment with OSEG_ATTR bit 1
; (placed in the segment OSEG_FRAME) as a COMDEF entry (WRITE_COMDEF with CH 2: the outer
; segment's index as the type, its size as the length), keeping its index ORed with 4000h at +8.
OBJ_WRITE_MODULE	label	near
	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0FFh	;@13F85
	mov	dx, word ptr es:[bp+OBJ_NAME]	;@13F8A
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13F8E
	jmp	WRITE_THEADR	;@13F92
OBJ_WRITE_SEGMENT	label	near
	mov	dl, byte ptr es:[bp+OSEG_ATTR]	;@13F95
	test	dl, 2	;@13F99
	jne	@@24	;@13F9C
	push	es	;@13F9E
	push	bp	;@13F9F
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13FA0
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13FA4
	mov	bx, word ptr es:[bp+OSEG_FRAME]	;@13FA8
	mov	si, word ptr es:[bp+OSEG_CLASS]	;@13FAC
	mov	dh, byte ptr es:[bp+OSEG_CLASS_LENGTH]	;@13FB0
	mov	di, word ptr es:[bp+OSEG_SIZE]	;@13FB4
	mov	bp, word ptr es:[bp+OSEG_SIZE_HIGH]	;@13FB8
	call	WRITE_LNAMES_SEGDEF	;@13FBC
	pop	bp	;@13FBF
	pop	es	;@13FC0
	mov	word ptr es:[bp+OBJ_INDEX], ax	;@13FC1
@@24:	ret	;@13FC5
OBJ_WRITE_GROUP	label	near
	push	es	;@13FC6
	push	bp	;@13FC7
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13FC8
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13FCC
	call	WRITE_GRPDEF	;@13FD0
	pop	bp	;@13FD3
	pop	es	;@13FD4
	mov	word ptr es:[bp+OBJ_INDEX], ax	;@13FD5
	mov	cx, word ptr es:[bp+OGRP_SEGMENTS]	;@13FD9
@@25:	jcxz	@@26	;@13FDD
	mov	ax, cx	;@13FDF
	push	cs	;@13FE1
	call	HANDLE_ADDRESS	;@13FE2
	push	es	;@13FE5
	push	bp	;@13FE6
	mov	ax, word ptr es:[bp+OBJ_INDEX]	;@13FE7
	call	WRITE_GROUP_MEMBER	;@13FEB
	pop	bp	;@13FEE
	pop	es	;@13FEF
	mov	cx, word ptr es:[bp+OSEG_GROUP_NEXT]	;@13FF0
	jmp	@@25	;@13FF4
@@26:	jmp	END_GROUP_RECORD	;@13FF6
; OBJ_WRITE_COMM: write a communal variable's COMDEF entry (WRITE_COMDEF): its name; CH 1 for FAR
; when OCOMM_FAR (+14h) is set, else 0 for NEAR; the element count DX:BX (+0Ch, +0Eh); and the
; element size DI:SI (+10h, +12h). The external index it gets is kept at +8.
OBJ_WRITE_COMM	label	near
	push	es	;@13FF9
	push	bp	;@13FFA
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@13FFB
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@13FFF
	mov	ch, byte ptr es:[bp+OCOMM_FAR]	;@14003
	and	ch, ch	;@14007
	je	@@27	;@14009
	mov	ch, 1	;@1400B
@@27:	mov	bx, word ptr es:[bp+OCOMM_COUNT]	;@1400D
	mov	dx, word ptr es:[bp+OCOMM_COUNT_HIGH]	;@14011
	mov	si, word ptr es:[bp+OCOMM_SIZE]	;@14015
	mov	di, word ptr es:[bp+OCOMM_SIZE_HIGH]	;@14019
	call	WRITE_COMDEF	;@1401D
	pop	bp	;@14020
	pop	es	;@14021
	mov	word ptr es:[bp+OBJ_INDEX], ax	;@14022
	ret	;@14026
OBJ_WRITE_SEGMENT_2	label	near
	test	byte ptr es:[bp+OSEG_ATTR], 2	;@14027
	je	@@28	;@1402C
	push	es	;@1402E
	push	bp	;@1402F
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@14030
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@14034
	mov	ch, 2	;@14038
	mov	si, word ptr es:[bp+OSEG_SIZE]	;@1403A
	mov	di, word ptr es:[bp+OSEG_SIZE_HIGH]	;@1403E
	mov	ax, word ptr es:[bp+OSEG_FRAME]	;@14042
	push	cs	;@14046
	call	HANDLE_ADDRESS	;@14047
	mov	bx, word ptr es:[bp+OBJ_INDEX]	;@1404A
	call	WRITE_COMDEF	;@1404E
	pop	bp	;@14051
	pop	es	;@14052
	or	ax, 4000h	;@14053
	mov	word ptr es:[bp+OBJ_INDEX], ax	;@14056
@@28:	ret	;@1405A
; OBJ_WRITE_EXTERN: an external's EXTDEF (index kept at +8); with /zi (OPTION_FLAGS 4000h) also its
; type record (WRITE_EXTERNAL_TYPE).
OBJ_WRITE_EXTERN	label	near
	push	es	;@1405B
	push	bp	;@1405C
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@1405D
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@14061
	call	WRITE_EXTDEF	;@14065
	pop	bp	;@14068
	pop	es	;@14069
	mov	word ptr es:[bp+OBJ_INDEX], ax	;@1406A
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@1406E
	jne	@@29	;@14074
	ret	;@14076
@@29:	push	es	;@14077
	push	bp	;@14078
	call	FLUSH_PENDING_RECORD	;@14079
	pop	bp	;@1407C
	pop	es	;@1407D
	mov	ax, word ptr es:[bp+OEXT_TYPE]	;@1407E
	call	WRITE_EXTERNAL_TYPE	;@14082
	jmp	END_EXTDEF	;@14085
; OBJ_WRITE_PUBLICDLL, OBJ_WRITE_LPUBDEF: object items of kind 12h (a PUBLICDLL: PUBDEF and EXPDEF)
; and 13h (a symbol a fixup refers to that is not public: an LPUBDEF, B6h, a local public); kind
; 0Bh, a public, is written by OBJ_WRITE_PUBDEF just after.
OBJ_WRITE_PUBLICDLL	label	near
	push	es	;@14088
	push	bp	;@14089
	call	@@30	;@1408A
	pop	bp	;@1408D
	pop	es	;@1408E
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@1408F
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@14093
	jmp	WRITE_EXPDEF	;@14097
OBJ_WRITE_PUBDEF	label	near	; a public's PUBDEF (object items of kind 0Bh, FOR_EACH_OF_KIND's routine BX)
@@30:	xor	si, si	;@1409A
	xor	di, di	;@1409C
	mov	cx, word ptr es:[bp+OPUB_SEGMENT]	;@1409E
	jcxz	@@32	;@140A2
	mov	dx, word ptr es:[bp+OPUB_GROUP]	;@140A4
	push	es	;@140A8
	push	bp	;@140A9
	mov	ax, cx	;@140AA
	push	cs	;@140AC
	call	HANDLE_ADDRESS	;@140AD
	mov	si, word ptr es:[bp+OBJ_INDEX]	;@140B0
	cmp	dx, cx	;@140B4
	je	@@31	;@140B6
	mov	ax, dx	;@140B8
	push	cs	;@140BA
	call	HANDLE_ADDRESS	;@140BB
	mov	di, word ptr es:[bp+OBJ_INDEX]	;@140BE
@@31:	pop	bp	;@140C2
	pop	es	;@140C3
@@32:	mov	bx, word ptr es:[bp+OPUB_OFFSET]	;@140C4
	mov	dx, word ptr es:[bp+OPUB_OFFSET_HIGH]	;@140C8
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@140CC
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@140D0
	push	es	;@140D4
	push	bp	;@140D5
	call	WRITE_PUBDEF	;@140D6
	pop	bp	;@140D9
	pop	es	;@140DA
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@140DB
	jne	@@33	;@140E1
	ret	;@140E3
@@33:	mov	ax, word ptr es:[bp+OPUB_NUMBER]	;@140E4
	jmp	WRITE_PUBLIC_TYPE	;@140E8
OBJ_WRITE_LPUBDEF	label	near
	xor	si, si	;@140EB
	xor	di, di	;@140ED
	mov	cx, word ptr es:[bp+OPUB_SEGMENT]	;@140EF
	jcxz	@@35	;@140F3
	mov	dx, word ptr es:[bp+OPUB_GROUP]	;@140F5
	push	es	;@140F9
	push	bp	;@140FA
	mov	ax, cx	;@140FB
	push	cs	;@140FD
	call	HANDLE_ADDRESS	;@140FE
	mov	si, word ptr es:[bp+OBJ_INDEX]	;@14101
	cmp	dx, cx	;@14105
	je	@@34	;@14107
	mov	ax, dx	;@14109
	push	cs	;@1410B
	call	HANDLE_ADDRESS	;@1410C
	mov	di, word ptr es:[bp+OBJ_INDEX]	;@1410F
@@34:	pop	bp	;@14113
	pop	es	;@14114
@@35:	mov	bx, word ptr es:[bp+OPUB_OFFSET]	;@14115
	mov	dx, word ptr es:[bp+OPUB_OFFSET_HIGH]	;@14119
	mov	ax, word ptr es:[bp+OBJ_NAME]	;@1411D
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]	;@14121
	jmp	WRITE_LPUBDEF	;@14125
; OBJ_WRITE_MODEND: the object item of kind 0Eh (END and its start address) as the MODEND record.
OBJ_WRITE_MODEND	label	near
	cmp	byte ptr es:[bp+OMOD_TYPE], 0	;@14128
	je	@@36	;@1412D
	mov	bx, DEBUG_STREAM_DATA	;@1412F
	mov	ax, word ptr es:[bp+OMOD_FRAME]	;@14132
	mov	dx, word ptr es:[bp+OMOD_TARGET]	;@14136
	push	es	;@1413A
	push	bp	;@1413B
	push	cs	;@1413C
	call	HANDLE_ADDRESS	;@1413D
	mov	si, word ptr es:[bp+OBJ_INDEX]	;@14140
	mov	al, byte ptr es:[bp+OBJ_KIND]	;@14144
	xlat	;@14148
	mov	cl, al	;@14149
	mov	ax, dx	;@1414B
	push	cs	;@1414D
	call	HANDLE_ADDRESS	;@1414E
	mov	di, word ptr es:[bp+OBJ_INDEX]	;@14151
	mov	al, byte ptr es:[bp+OBJ_KIND]	;@14155
	xlat	;@14159
	mov	ch, al	;@1415A
	pop	bp	;@1415C
	pop	es	;@1415D
	mov	bx, word ptr es:[bp+OMOD_OFFSET]	;@1415E
	mov	dx, word ptr es:[bp+OMOD_OFFSET_HIGH]	;@14162
@@36:	mov	al, byte ptr es:[bp+OMOD_TYPE]	;@14166
	jmp	WRITE_MODEND	;@1416A
; OBJ_WRITE_SEGMENT_DATA: write a segment's data stream as data records. Each run of data entries
; (kind 3, with the fixup blocks among them, up to 400h bytes) becomes one LEDATA record followed
; by the run's fixups. Each DUP entry (kind 2) becomes an LIDATA record (WRITE_DUP_BLOCK) followed
; by its fixups (DUP_BLOCK_FIXUPS). A DUP entry with an empty item list (+0Ch 0) ends the whole
; walk, so nothing after it is written. Other entries (room reserved, ORG marks) are passed over.
OBJ_WRITE_SEGMENT_DATA	label	near
	mov	ax, word ptr es:[bp+OBJ_INDEX]	;@1416D
	mov	word ptr ds:[DATA_SEGMENT_INDEX], ax	;@14171
	mov	ax, word ptr es:[bp+OSEG_FIRST]	;@14174
	and	ax, ax	;@14178
	je	@@39	;@1417A
@@37:	push	cs	;@1417C
	call	HANDLE_ADDRESS	;@1417D
	mov	al, byte ptr es:[bp+OBJ_KIND]	;@14180
	cmp	al, 6	;@14184
	je	@@40	;@14186
	cmp	al, 3	;@14188
	je	@@40	;@1418A
	cmp	al, 2	;@1418C
	jne	@@38	;@1418E
	jmp	@@50	;@14190
@@38:	mov	ax, word ptr es:[bp+OBJ_NEXT]	;@14193
	and	ax, ax	;@14197
	jne	@@37	;@14199
@@39:	ret	;@1419B
@@40:	push	cs	;@1419C
	call	ADDRESS_HANDLE	;@1419D
	mov	word ptr ds:[DATA_RUN_START], ax	;@141A0
@@41:	cmp	byte ptr es:[bp+OBJ_KIND], 3	;@141A3
	je	@@42	;@141A8
	mov	ax, word ptr es:[bp+OBJ_NEXT]	;@141AA
	push	cs	;@141AE
	call	HANDLE_ADDRESS	;@141AF
	jmp	@@41	;@141B2
@@42:	mov	bx, word ptr es:[bp+DENT_LOC]	;@141B4
	mov	ax, word ptr es:[bp+DENT_LOC_HIGH]	;@141B8
	mov	word ptr ds:[DATA_OFFSET], bx	;@141BC
	mov	word ptr ds:[DATA_OFFSET+2], ax	;@141C0
	mov	dx, word ptr ds:[DATA_SEGMENT_INDEX]	;@141C3
	push	es	;@141C7
	push	bp	;@141C8
	call	WRITE_LEDATA_BEGIN	;@141C9
	pop	bp	;@141CC
	pop	ds	;@141CD
	xor	dx, dx	;@141CE
@@43:	mov	si, bp	;@141D0
	add	si, 0Eh	;@141D2
	mov	cx, word ptr ds:[bp+DENT_COUNT]	;@141D5
	mov	di, dx	;@141D9
	add	dx, cx	;@141DB
	call	LEDATA_PUT_BYTES	;@141DD
	push	es	;@141E0
	push	ds	;@141E1
	pop	es	;@141E2
	push	cs	;@141E3
	call	ADDRESS_HANDLE	;@141E4
	mov	word ptr ss:[DATA_RUN_END], ax	;@141E7
	pop	es	;@141EB
@@44:	mov	ax, word ptr ds:[bp+OBJ_NEXT]	;@141EC
	and	ax, ax	;@141F0
	je	@@45	;@141F2
	push	es	;@141F4
	push	cs	;@141F5
	call	HANDLE_ADDRESS	;@141F6
	push	es	;@141F9
	pop	ds	;@141FA
	pop	es	;@141FB
	mov	al, byte ptr ds:[bp+OBJ_KIND]	;@141FC
	cmp	al, 6	;@14200
	je	@@44	;@14202
	cmp	al, 3	;@14204
	jne	@@45	;@14206
	mov	ax, word ptr ds:[bp+DENT_COUNT]	;@14208
	add	ax, dx	;@1420C
	cmp	ax, 400h	;@1420E
	jb	@@43	;@14211
@@45:	mov	di, dx	;@14213
	mov	ax, ss	;@14215
	mov	ds, ax	;@14217
	call	WRITE_LEDATA_END	;@14219
	call	CLEAR_PENDING_RECORD	;@1421C
	mov	ax, word ptr ds:[DATA_RUN_START]	;@1421F
@@46:	cmp	ax, word ptr ds:[DATA_RUN_END]	;@14222
	je	@@49	;@14226
	push	cs	;@14228
	call	HANDLE_ADDRESS	;@14229
	cmp	byte ptr es:[bp+OBJ_KIND], 6	;@1422C
	je	@@47	;@14231
	mov	ax, word ptr es:[bp+OBJ_NEXT]	;@14233
	jmp	@@46	;@14237
@@47:	mov	di, 0Ah	;@14239
@@48:	add	di, bp	;@1423C
	mov	ax, word ptr es:[di+FIX_LOC]	;@1423E
	sub	ax, word ptr ds:[DATA_OFFSET]	;@14242
	push	es	;@14246
	push	bp	;@14247
	push	di	;@14248
	call	OBJ_WRITE_FIXUP	;@14249
	pop	di	;@1424C
	pop	bp	;@1424D
	pop	es	;@1424E
	sub	di, bp	;@1424F
	add	di, 9	;@14251
	cmp	di, word ptr es:[bp+SENT_USED]	;@14254
	jb	@@48	;@14258
	mov	ax, word ptr es:[bp+OBJ_NEXT]	;@1425A
	jmp	@@46	;@1425E
@@49:	call	FLUSH_PENDING_RECORD	;@14260
	mov	ax, word ptr ds:[DATA_RUN_END]	;@14263
	push	cs	;@14266
	call	HANDLE_ADDRESS	;@14267
	jmp	@@38	;@1426A
@@50:	push	cs	;@1426D
	call	ADDRESS_HANDLE	;@1426E
	mov	word ptr ds:[DATA_RUN_END], ax	;@14271
	cmp	word ptr es:[bp+DLIST_FIRST], 0	;@14274
	je	@@52	;@14279
	call	@@53	;@1427B
	mov	dx, word ptr ds:[DATA_SEGMENT_INDEX]	;@1427E
	mov	bx, word ptr es:[bp+DUP_LOC]	;@14282
	mov	ax, word ptr es:[bp+DUP_LOC_HIGH]	;@14286
	mov	word ptr ds:[DATA_OFFSET], bx	;@1428A
	mov	word ptr ds:[DATA_OFFSET+2], ax	;@1428E
	call	WRITE_LIDATA_BEGIN	;@14291
	mov	byte ptr ds:[LIDATA_RECORD_OPEN], 0	;@14294
	call	WRITE_DUP_BLOCK	;@14299
	cmp	byte ptr ds:[LIDATA_RECORD_OPEN], 0	;@1429C
	je	@@51	;@142A1
	call	END_LIDATA_RECORD	;@142A3
@@51:	mov	ax, word ptr es:[bp+DLIST_SIZE]	;@142A6
	add	word ptr ds:[DATA_OFFSET], ax	;@142AA
	mov	ax, word ptr es:[bp+DLIST_SIZE_HIGH]	;@142AE
	adc	word ptr ds:[DATA_OFFSET+2], ax	;@142B2
	call	CLEAR_PENDING_RECORD	;@142B6
	call	LIDATA_HEADER_SIZES	;@142B9
	mov	word ptr ds:[LIDATA_BLOCK_HEADER], ax	;@142BC
	mov	word ptr ds:[LIDATA_LEAF_HEADER], bx	;@142BF
	xor	dx, dx	;@142C3
	call	DUP_BLOCK_FIXUPS	;@142C5
	call	FLUSH_PENDING_RECORD	;@142C8
	mov	ax, word ptr ds:[DATA_RUN_END]	;@142CB
	push	cs	;@142CE
	call	HANDLE_ADDRESS	;@142CF
	jmp	@@38	;@142D2
@@52:	ret	;@142D5
@@53:	xor	cl, cl	;@142D6
	cmp	word ptr es:[bp+DUP_LOC_HIGH], 0	;@142D8
	jne	@@59	;@142DD
	cmp	word ptr es:[bp+DUP_COUNT_HIGH], 0	;@142DF
	jne	@@59	;@142E4
@@54:	push	es	;@142E6
	push	bp	;@142E7
	mov	ax, word ptr es:[bp+DLIST_FIRST]	;@142E8
	push	cs	;@142EC
	call	HANDLE_ADDRESS	;@142ED
@@55:	cmp	byte ptr es:[bp+OBJ_KIND], 2	;@142F0
	jne	@@57	;@142F5
	cmp	word ptr es:[bp+DUP_COUNT_HIGH], 0	;@142F7
	je	@@56	;@142FC
	mov	cl, 1	;@142FE
@@56:	call	@@54	;@14300
@@57:	mov	ax, word ptr es:[bp+OBJ_NEXT]	;@14303
	or	ax, ax	;@14307
	je	@@58	;@14309
	push	cs	;@1430B
	call	HANDLE_ADDRESS	;@1430C
	jmp	@@55	;@1430F
@@58:	pop	bp	;@14311
	pop	es	;@14312
	ret	;@14313
@@59:	mov	cl, 1	;@14314
	ret	;@14316
; WRITE_DUP_BLOCK, DUP_BLOCK_NEXT, DUP_BLOCK_ITEM, DUP_BLOCK_DONE, COUNT_DUP_ITEMS: a DUP block of a
; segment's data as a repeat block: its items (data, zeros, nested blocks) counted and written.
WRITE_DUP_BLOCK	label	near
@@60:	call	COUNT_DUP_ITEMS	;@14317
	jcxz	@@61	;@1431A
	mov	byte ptr ds:[LIDATA_RECORD_OPEN], 1	;@1431C
@@61:	add	cx, bx	;@14321
	mov	ax, word ptr es:[bp+DUP_COUNT]	;@14323
	mov	dx, word ptr es:[bp+DUP_COUNT_HIGH]	;@14327
	call	WRITE_LIDATA_REPEAT	;@1432B
	push	es	;@1432E
	push	bp	;@1432F
	mov	ax, word ptr es:[bp+DLIST_FIRST]	;@14330
	push	cs	;@14334
	call	HANDLE_ADDRESS	;@14335
	jmp	short DUP_BLOCK_ITEM	;@14338
DUP_BLOCK_NEXT	label	near
@@62:	mov	ax, word ptr es:[bp+OBJ_NEXT]	;@1433A
	or	ax, ax	;@1433E
	je	DUP_BLOCK_DONE	;@14340
	push	cs	;@14342
	call	HANDLE_ADDRESS	;@14343
DUP_BLOCK_ITEM	label	near
@@63:	mov	al, byte ptr es:[bp+OBJ_KIND]	;@14346
	cmp	al, 3	;@1434A
	je	@@64	;@1434C
	cmp	al, 7	;@1434E
	je	@@65	;@14350
	cmp	al, 2	;@14352
	je	@@66	;@14354
	jmp	DUP_BLOCK_NEXT	;@14356
@@64:	mov	cx, word ptr es:[bp+DENT_COUNT]	;@14358
	mov	si, bp	;@1435C
	add	si, 0Eh	;@1435E
	call	WRITE_LIDATA_BYTES	;@14361
	jmp	DUP_BLOCK_NEXT	;@14364
@@65:	mov	cx, word ptr es:[bp+DENT_COUNT]	;@14366
	call	WRITE_LIDATA_ZEROS	;@1436A
	jmp	DUP_BLOCK_NEXT	;@1436D
@@66:	call	WRITE_DUP_BLOCK	;@1436F
	jmp	DUP_BLOCK_NEXT	;@14372
DUP_BLOCK_DONE	label	near
@@67:	pop	bp	;@14374
	pop	es	;@14375
	ret	;@14376
COUNT_DUP_ITEMS	label	near
@@68:	push	es	;@14377
	push	bp	;@14378
	xor	bx, bx	;@14379
	xor	cx, cx	;@1437B
	mov	ax, word ptr es:[bp+DLIST_FIRST]	;@1437D
	or	ax, ax	;@14381
	je	@@72	;@14383
@@69:	push	cs	;@14385
	call	HANDLE_ADDRESS	;@14386
	mov	al, byte ptr es:[bp+OBJ_KIND]	;@14389
	cmp	al, 3	;@1438D
	je	@@70	;@1438F
	cmp	al, 2	;@14391
	je	@@70	;@14393
	cmp	al, 7	;@14395
	jne	@@71	;@14397
	inc	bx	;@14399
	jmp	short @@71	;@1439A
@@70:	inc	cx	;@1439C
@@71:	mov	ax, word ptr es:[bp+OBJ_NEXT]	;@1439D
	or	ax, ax	;@143A1
	jne	@@69	;@143A3
@@72:	pop	bp	;@143A5
	pop	es	;@143A6
	ret	;@143A7
; DUP_BLOCK_FIXUPS: the fixups inside a DUP block written (their places relative to the block).
DUP_BLOCK_FIXUPS	label	near
@@73:	add	dx, word ptr ds:[LIDATA_BLOCK_HEADER]	;@143A8
	xor	cx, cx	;@143AC
	xor	bx, bx	;@143AE
	push	es	;@143B0
	push	bp	;@143B1
	mov	ax, word ptr es:[bp+DLIST_FIRST]	;@143B2
	push	cs	;@143B6
	call	HANDLE_ADDRESS	;@143B7
	jmp	short @@75	;@143BA
@@74:	mov	ax, word ptr es:[bp+OBJ_NEXT]	;@143BC
	or	ax, ax	;@143C0
	je	@@79	;@143C2
	push	cs	;@143C4
	call	HANDLE_ADDRESS	;@143C5
@@75:	mov	al, byte ptr es:[bp+OBJ_KIND]	;@143C8
	cmp	al, 3	;@143CC
	je	@@76	;@143CE
	cmp	al, 7	;@143D0
	je	@@76	;@143D2
	cmp	al, 6	;@143D4
	je	@@78	;@143D6
	cmp	al, 2	;@143D8
	je	@@77	;@143DA
	jmp	@@74	;@143DC
@@76:	add	dx, word ptr ds:[LIDATA_LEAF_HEADER]	;@143DE
	mov	ax, word ptr es:[bp+DENT_COUNT]	;@143E2
	add	dx, ax	;@143E6
	add	bx, ax	;@143E8
	adc	cx, 0	;@143EA
	jmp	@@74	;@143ED
@@77:	call	DUP_BLOCK_FIXUPS	;@143EF
	push	dx	;@143F2
	mov	si, word ptr es:[bp+DLIST_SIZE]	;@143F3
	mov	di, word ptr es:[bp+DLIST_SIZE_HIGH]	;@143F7
	mov	bx, word ptr es:[bp+DUP_COUNT]	;@143FB
	mov	cx, word ptr es:[bp+DUP_COUNT_HIGH]	;@143FF
	call	far ptr FAR_MUL_32_RESULT	;@14403
	add	bx, word ptr es:[bp+DUP_LOC]	;@14408
	adc	cx, word ptr es:[bp+DUP_LOC_HIGH]	;@1440C
	pop	dx	;@14410
	jmp	@@74	;@14411
@@78:	push	bx	;@14413
	push	cx	;@14414
	push	dx	;@14415
	mov	di, bp	;@14416
	add	di, 0Ah	;@14418
	mov	ax, word ptr es:[di+FIX_LOC]	;@1441B
	sub	ax, bx	;@1441F
	add	ax, dx	;@14421
	add	ax, word ptr ds:[LIDATA_LEAF_HEADER]	;@14423
	push	es	;@14427
	push	bp	;@14428
	call	OBJ_WRITE_FIXUP	;@14429
	pop	bp	;@1442C
	pop	es	;@1442D
	pop	dx	;@1442E
	pop	cx	;@1442F
	pop	bx	;@14430
	jmp	@@74	;@14431
@@79:	pop	bp	;@14433
	pop	es	;@14434
	ret	;@14435
; OBJ_WRITE_FIXUP: write one fixup of a fixup block (ES:DI, 9 bytes) as a FIXUPP subrecord
; (WRITE_FIXUP) at the place AX in the data record. Its kind (+0) goes in DL, the object indexes
; (+8) of its two items (+5, +7) in SI and DI, and their methods, looked up by the items' kinds in
; the table at 1A80h, in CL and CH (formerly FIXUP_TARGET_METHODS).
OBJ_WRITE_FIXUP	label	near
@@80:	push	ax	;@14436
	mov	ax, word ptr es:[di+FIX_FRAME]	;@14437
	mov	dx, word ptr es:[di+FIX_TARGET]	;@1443B
	mov	ch, byte ptr es:[di]	;@1443F
	mov	bx, DEBUG_STREAM_DATA	;@14442
	push	cs	;@14445
	call	HANDLE_ADDRESS	;@14446
	mov	si, word ptr es:[bp+OBJ_INDEX]	;@14449
	mov	al, byte ptr es:[bp+OBJ_KIND]	;@1444D
	xlat	;@14451
	mov	cl, al	;@14452
	mov	ax, dx	;@14454
	push	cs	;@14456
	call	HANDLE_ADDRESS	;@14457
	mov	di, word ptr es:[bp+OBJ_INDEX]	;@1445A
	mov	al, byte ptr es:[bp+OBJ_KIND]	;@1445E
	xlat	;@14462
	mov	dl, ch	;@14463
	mov	ch, al	;@14465
	pop	bx	;@14467
	jmp	WRITE_FIXUP	;@14468

; FOR_EACH_OF_KIND: call BX for each entry of the list at [OBJ_ITEM_HEAD] whose kind (+4) is AL.
FOR_EACH_OF_KIND:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]	;@1446B
@@1:	jcxz	@@3	;@1446F
	push	ax	;@14471
	mov	ax, cx	;@14472
	push	cs	;@14474
	call	HANDLE_ADDRESS	;@14475
	pop	ax	;@14478
	push	word ptr es:[bp+OBJ_NEXT]	;@14479
	cmp	byte ptr es:[bp+OBJ_KIND], al	;@1447D
	jne	@@2	;@14481
	push	ax	;@14483
	push	bx	;@14484
	call	bx	;@14485
	pop	bx	;@14487
	pop	ax	;@14488
@@2:	pop	cx	;@14489
	jmp	@@1	;@1448A
@@3:	ret	;@1448C
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)	;@1448D

; OBJ_FILE_INIT: the record buffer's state cleared, BX kept as the translator text, the buffer taken
; from DOS (DOS_LARGEST_BLOCK, DOS_ALLOC_SEGMENT: 400h paragraphs, or what DOS has but at least 41h;
; the RETURN_CARRY_FAR retry never runs), and the object file DX created (DOS_CREATE;
; FATAL_OBJ_WRITE if it cannot be).
OBJ_FILE_INIT:	xor	ax, ax	;@1448E
	mov	cx, 1Fh	;@14490
	push	ss	;@14493
	pop	es	;@14494
	mov	di, PENDING_RECORD_END	;@14495
	rep stosb	;@14498
	mov	word ptr ds:[TRANSLATOR_TEXT], bx	;@1449A
	push	dx	;@1449E
@@1:	push	cs	;@1449F
	call	DOS_LARGEST_BLOCK	;@144A0
	cmp	ax, 400h	;@144A3
	jae	@@2	;@144A6
	call	far ptr RETURN_CARRY_FAR	;@144A8
	jae	@@1	;@144AD
	cmp	ax, 41h	;@144AF
	jae	@@3	;@144B2
	mov	ax, 41h	;@144B4
	jmp	short @@3	;@144B7
@@2:	mov	ax, 400h	;@144B9
@@3:	pop	dx	;@144BC
	mov	cx, ax	;@144BD
	push	cs	;@144BF
	call	DOS_ALLOC_SEGMENT	;@144C0
	mov	word ptr ds:[PENDING_RECORD_END+2], ax	;@144C3
	shl	cx, 1	;@144C6
	shl	cx, 1	;@144C8
	shl	cx, 1	;@144CA
	shl	cx, 1	;@144CC
	mov	word ptr ds:[OBJ_BUFFER_SIZE], cx	;@144CE
	push	cs	;@144D2
	call	DOS_CREATE	;@144D3
	jae	@@4	;@144D6
	jmp	FATAL_OBJ_WRITE	;@144D8
@@4:	mov	word ptr ds:[OBJ_FILE_HANDLE], bx	;@144DB
	ret	;@144DF

; OBJ_FILE_DONE, OBJ_FILE_CLOSE: the record buffer freed and the object file closed; or the
; buffer flushed first.
OBJ_FILE_DONE:	mov	ax, word ptr ds:[PENDING_RECORD_END+2]	;@144E0
	mov	dx, word ptr ds:[OBJ_BUFFER_SIZE]	;@144E3
	mov	cl, 4	;@144E7
	shr	dx, cl	;@144E9
	push	cs	;@144EB
	call	DOS_FREE_SEGMENT	;@144EC
	mov	bx, word ptr ds:[OBJ_FILE_HANDLE]	;@144EF
	and	bx, bx	;@144F3
	je	@@1	;@144F5
	push	cs	;@144F7
	call	DOS_CLOSE	;@144F8
	mov	word ptr ds:[OBJ_FILE_HANDLE], 0	;@144FB
@@1:	ret	;@14501
OBJ_FILE_CLOSE:	mov	di, word ptr ds:[OBJ_BUFFER_USED]	;@14502
	and	di, di	;@14506
	je	@@1	;@14508
	mov	es, word ptr ds:[PENDING_RECORD_END+2]	;@1450A
	call	FLUSH_OBJ_BUFFER	;@1450E
@@1:	call	OBJ_FILE_DONE	;@14511
	jb	@@2	;@14514
	ret	;@14516
@@2:	jmp	FATAL_OBJ_WRITE	;@14517

; WRITE_THEADR: the THEADR record of the module's name (handle DX, CL characters), then, through
; END_THEADR, the translator COMENT unless /q.
WRITE_THEADR:	mov	al, 80h	;@1451A
	call	OMF_BEGIN_RECORD	;@1451C
	mov	ax, dx	;@1451F
	call	OMF_PUT_NAME	;@14521

; END_THEADR: the THEADR record ended; unless /q, a COMENT with the text at [TRANSLATOR_TEXT] (the
; "Turbo Assembler" translator record) follows.
END_THEADR:	call	OMF_END_RECORD	;@14524
	test	word ptr ds:[OPTION_FLAGS], 4	;@14527
	jne	@@1	;@1452D
	mov	si, word ptr ds:[TRANSLATOR_TEXT]	;@1452F
	mov	al, byte ptr [si]	;@14533
	or	al, al	;@14535
	je	@@1	;@14537
	jmp	WRITE_TRANSLATOR	;@14539
@@1:	ret	;@1453C

; WRITE_EMPTY_LNAMES: an LNAMES record of one empty name (name index 1).
WRITE_EMPTY_LNAMES:	mov	al, 96h	;@1453D
	call	OMF_BEGIN_RECORD	;@1453F
	xor	al, al	;@14542
	stosb	;@14544
	inc	word ptr ds:[LNAMES_INDEX_COUNT]	;@14545
	jmp	OMF_END_RECORD	;@14549

; WRITE_THEADR_TEXT: a THEADR record of the zero-ended name at SI, then, through END_THEADR, the
; translator COMENT unless /q. Used by WRITE_OBJECT_MODULE when there is no module item
; (THEADR_TEXT_PTR).
WRITE_THEADR_TEXT:	mov	al, 80h	;@1454C
	call	OMF_BEGIN_RECORD	;@1454E
	mov	bx, di	;@14551
	inc	di	;@14553
@@1:	lodsb	;@14554
	or	al, al	;@14555
	je	@@2	;@14557
	stosb	;@14559
	jmp	@@1	;@1455A
@@2:	mov	ax, di	;@1455C
	sub	ax, bx	;@1455E
	dec	ax	;@14560
	mov	byte ptr es:[bx], al	;@14561
	jmp	END_THEADR	;@14564

; WRITE_DEBUG_VERSION, WRITE_PASS_SEPARATOR: COMENT records of class A1h (the debug information's
; style and version) and A2h (the link pass separator).
WRITE_DEBUG_VERSION:	mov	al, 88h	;@14566
	call	OMF_BEGIN_RECORD	;@14568
	mov	al, 40h	;@1456B
	stosb	;@1456D
	mov	al, 0A1h	;@1456E
	stosb	;@14570
	jmp	OMF_END_RECORD	;@14571
WRITE_PASS_SEPARATOR:	mov	al, 88h	;@14574
	call	OMF_BEGIN_RECORD	;@14576
	mov	al, 40h	;@14579
	stosb	;@1457B
	mov	al, 0A2h	;@1457C
	stosb	;@1457E
	mov	al, 1	;@1457F
	stosb	;@14581
	jmp	OMF_END_RECORD	;@14582

; WRITE_DOSSEG: see the comment at WRITE_INCLUDELIB, below.
WRITE_DOSSEG:	mov	al, 88h	;@14585
	call	OMF_BEGIN_RECORD	;@14587
	mov	al, 0C0h	;@1458A
	stosb	;@1458C
	mov	al, 9Eh	;@1458D
	stosb	;@1458F
	jmp	OMF_END_RECORD	;@14590

; WRITE_INCLUDELIB: a COMENT record of class 9Fh (a library to search): the library's name (handle
; AX, CL characters) copied without a count byte.
WRITE_INCLUDELIB:	mov	dx, ax	;@14593
	mov	al, 88h	;@14595
	call	OMF_BEGIN_RECORD	;@14597
	mov	al, 0C0h	;@1459A
	stosb	;@1459C
	mov	al, 9Fh	;@1459D
	stosb	;@1459F
	mov	ax, dx	;@145A0
	xor	ch, ch	;@145A2
	push	es	;@145A4
	push	di	;@145A5
	push	cs	;@145A6
	call	SMALL_HANDLE_ADDRESS	;@145A7
	mov	si, di	;@145AA
	mov	ax, es	;@145AC
	mov	ds, ax	;@145AE
	pop	di	;@145B0
	pop	es	;@145B1
	rep movsb	;@145B2
	mov	ax, ss	;@145B4
	mov	ds, ax	;@145B6
	jmp	OMF_END_RECORD	;@145B8

; WRITE_DEPENDENCY: a COMENT of class E9h for MAKE's dependency checks: a source file's time BX,
; date DX and name (handle AX, CL characters); with CL 0 an empty E9h, which ends the list.
; Nothing is written with /q.
WRITE_DEPENDENCY:	test	word ptr ds:[OPTION_FLAGS], 4	;@145BB
	jne	@@2	;@145C1
	push	ax	;@145C3
	mov	al, 88h	;@145C4
	call	OMF_BEGIN_RECORD	;@145C6
	mov	al, 40h	;@145C9
	stosb	;@145CB
	mov	al, 0E9h	;@145CC
	stosb	;@145CE
	pop	ax	;@145CF
	and	cl, cl	;@145D0
	je	@@1	;@145D2
	push	ax	;@145D4
	mov	ax, bx	;@145D5
	stosw	;@145D7
	mov	ax, dx	;@145D8
	stosw	;@145DA
	pop	ax	;@145DB
	call	OMF_PUT_NAME	;@145DC
@@1:	jmp	OMF_END_RECORD	;@145DF
@@2:	ret	;@145E2

; WRITE_SOURCE_FILE, WRITE_EXTERNAL_TYPE, WRITE_PUBLIC_TYPE, END_STRUC_MEMBERS,
; WRITE_BEGIN_SCOPE, WRITE_COMPILE_PARAMS: Turbo Debugger's COMENT records: class E8h (a source
; file), E0h (an external's type), E1h (a public's type), E2h (a structure member), E5h (a scope
; begins), EAh (the compile parameters).
WRITE_SOURCE_FILE:	push	ax	;@145E3
	mov	al, 88h	;@145E4
	call	OMF_BEGIN_RECORD	;@145E6
	mov	al, 40h	;@145E9
	stosb	;@145EB
	mov	al, 0E8h	;@145EC
	stosb	;@145EE
	mov	ax, bp	;@145EF
	call	OMF_PUT_INDEX	;@145F1
	pop	ax	;@145F4
	and	bp, bp	;@145F5
	jne	@@1	;@145F7
	call	OMF_PUT_NAME	;@145F9
	mov	ax, bx	;@145FC
	stosw	;@145FE
	mov	ax, dx	;@145FF
	stosw	;@14601
	call	OMF_END_RECORD	;@14602
	inc	word ptr ds:[SOURCE_FILE_INDEX_COUNT]	;@14605
	mov	ax, word ptr ds:[SOURCE_FILE_INDEX_COUNT]	;@14609
	ret	;@1460C
@@1:	call	OMF_END_RECORD	;@1460D
	mov	ax, bp	;@14610
	ret	;@14612
WRITE_EXTERNAL_TYPE:	mov	dx, ax	;@14613
	mov	al, 88h	;@14615
	call	OMF_BEGIN_RECORD	;@14617
	mov	al, 40h	;@1461A
	stosb	;@1461C
	mov	al, 0E0h	;@1461D
	stosb	;@1461F
	mov	ax, dx	;@14620
	and	ah, 0Fh	;@14622
	call	OMF_PUT_INDEX	;@14625
	jmp	OMF_END_RECORD	;@14628
WRITE_PUBLIC_TYPE:	mov	dx, ax	;@1462B
	mov	al, 88h	;@1462D
	call	OMF_BEGIN_RECORD	;@1462F
	mov	al, 40h	;@14632
	stosb	;@14634
	mov	al, 0E1h	;@14635
	stosb	;@14637
	mov	ax, dx	;@14638
	and	ah, 0Fh	;@1463A
	call	OMF_PUT_INDEX	;@1463D
	xor	al, al	;@14640
	test	dh, 40h	;@14642
	je	@@1	;@14645
	mov	al, 28h	;@14647
@@1:	stosb	;@14649
	jmp	OMF_END_RECORD	;@1464A

; CLEAR_PENDING_RECORD: forget the object record being built ([PENDING_RECORD_TYPE] = 0).
CLEAR_PENDING_RECORD:	mov	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@1464D
	ret	;@14652

; WRITE_LINNUM_ENTRY: one line-number entry (line AX+1, offset BX:DX) for segment index SI and
; group index DI (0 for none), added to the pending LINNUM record when it is for the same segment
; and group, else in a new one.
WRITE_LINNUM_ENTRY:	inc	ax	;@14653
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14654
	je	WRITE_LINNUM_3	;@14659
	cmp	si, word ptr ds:[PENDING_RECORD_KEY]	;@1465B
	jne	WRITE_LINNUM_2	;@1465F
	cmp	di, word ptr ds:[LINNUM_GROUP_INDEX]	;@14661
	jne	WRITE_LINNUM_2	;@14665

; LINNUM_APPEND_ENTRY: add the line entry AX, BX (BX:DX with DX not 0) to the pending LINNUM
; record: 4 bytes in a 94h record, or 6 bytes in a 95h record when DX is not 0; a record of the
; other kind, or one with no room left, is flushed and a new one begun (WRITE_LINNUM_2,
; WRITE_LINNUM). On the 32-bit full-record path DI was already overwritten by the LES, so the new
; record gets a wrong group index (an original bug). (formerly LINNUM_ENTRY_32).
LINNUM_APPEND_ENTRY:	mov	cx, word ptr ds:[OBJ_BUFFER_USED]	;@14667
	and	dx, dx	;@1466B
	je	@@1	;@1466D
	test	byte ptr ds:[PENDING_RECORD_TYPE], 1	;@1466F
	je	WRITE_LINNUM_2	;@14674
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14676
	add	cx, 3FAh	;@1467A
	cmp	di, cx	;@1467E
	ja	WRITE_LINNUM_2	;@14680
	stosw	;@14682
	mov	ax, bx	;@14683
	stosw	;@14685
	mov	ax, dx	;@14686
	stosw	;@14688
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14689
	ret	;@1468D
@@1:	test	byte ptr ds:[PENDING_RECORD_TYPE], 1	;@1468E
	jne	WRITE_LINNUM_2	;@14693
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14695
	add	cx, 3FCh	;@14699
	cmp	di, cx	;@1469D
	ja	WRITE_LINNUM	;@1469F
	stosw	;@146A1
	mov	ax, bx	;@146A2
	stosw	;@146A4
	mov	word ptr ds:[PENDING_RECORD_END], di	;@146A5
	ret	;@146A9

; WRITE_LINNUM: the pending LINNUM record is full: DI reloaded with its group index
; (LINNUM_GROUP_INDEX), the record flushed and a new one begun for the same segment and group
; (WRITE_LINNUM_2, WRITE_LINNUM_3).
WRITE_LINNUM:	mov	di, word ptr ds:[LINNUM_GROUP_INDEX]	;@146AA
; WRITE_LINNUM_2: a line-number entry that does not fit the pending record (another segment SI or
; group DI, another offset size, or full): the pending record finished first (FLUSH_PENDING_RECORD).
WRITE_LINNUM_2:	push	ax	;@146AE
	push	di	;@146AF
	call	FLUSH_PENDING_RECORD	;@146B0
	pop	di	;@146B3
	pop	ax	;@146B4
; WRITE_LINNUM_3: a new LINNUM record begun (94h, or 95h for an offset DX above 0FFFFh) for the
; group DI and segment SI, kept pending; then the entry AX, DX:BX into it.
WRITE_LINNUM_3:	mov	word ptr ds:[PENDING_RECORD_KEY], si	;@146B5
	mov	word ptr ds:[LINNUM_GROUP_INDEX], di	;@146B9
	push	ax	;@146BD
	mov	al, 94h	;@146BE
	and	dx, dx	;@146C0
	je	@@1	;@146C2
	or	al, 1	;@146C4
@@1:	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@146C6
	call	OMF_BEGIN_RECORD	;@146C9
	mov	ax, word ptr ds:[LINNUM_GROUP_INDEX]	;@146CC
	call	OMF_PUT_INDEX	;@146CF
	mov	ax, si	;@146D2
	call	OMF_PUT_INDEX	;@146D4
	mov	word ptr ds:[PENDING_RECORD_END], di	;@146D7
	pop	ax	;@146DB
	jmp	LINNUM_APPEND_ENTRY	;@146DC

; FLUSH_PENDING_RECORD: the object record being built, if any (PENDING_RECORD_TYPE not 0), ended
; at PENDING_RECORD_END (OMF_END_RECORD). PENDING_RECORD_TYPE is left set; callers clear it
; (CLEAR_PENDING_RECORD) or begin a new record.
FLUSH_PENDING_RECORD:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@146DE
	je	@@1	;@146E3
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@146E5
	jmp	OMF_END_RECORD	;@146E9
@@1:	ret	;@146EC

; WRITE_HEX_BYTES, HEX_DIGIT: the hex text (handle AX, CL digits) added as CL/2 bytes to the
; pending record, which is begun as a COMENT (88h, attribute 40h, the class byte coming from the
; text) when none is pending; the record is left open. With CL below 2, HEX_BYTES_SETUP returns
; with CX 0 and nothing set up, and the LOOP then runs 65536 times (an original bug, harmless if
; ?DEBUG C text always has digits). HEX_DIGIT: AL = the value of the hex digit at DS:SI (upper or
; lower case), SI advanced.
WRITE_HEX_BYTES:	call	HEX_BYTES_SETUP	;@146ED
@@1:	call	HEX_DIGIT	;@146F0
	shl	al, 1	;@146F3
	shl	al, 1	;@146F5
	shl	al, 1	;@146F7
	shl	al, 1	;@146F9
	mov	ah, al	;@146FB
	call	HEX_DIGIT	;@146FD
	or	al, ah	;@14700
	stosb	;@14702
	loop	@@1	;@14703
	mov	ax, ss	;@14705
	mov	ds, ax	;@14707
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14709
	ret	;@1470D
HEX_DIGIT:	lodsb	;@1470E
	cmp	al, 39h	;@1470F
	ja	@@1	;@14711
	sub	al, 30h	;@14713
	ret	;@14715
@@1:	cmp	al, 61h	;@14716
	jb	@@2	;@14718
	sub	al, 20h	;@1471A
@@2:	sub	al, 37h	;@1471C
	ret	;@1471E

; HEX_BYTES_SETUP: WRITE_HEX_BYTES's setup: CX = CL/2 (returns at once when 0), the pending record
; (a COMENT 88h with attribute 40h begun when none is pending) at ES:DI, and DS:SI = the hex text
; of the handle AX (formerly HEX_TO_RECORD).
HEX_BYTES_SETUP:	xor	ch, ch	;@1471F
	shr	cx, 1	;@14721
	jcxz	@@2	;@14723
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14725
	je	@@3	;@1472A
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@1472C
@@1:	push	es	;@14730
	push	di	;@14731
	push	cs	;@14732
	call	SMALL_HANDLE_ADDRESS	;@14733
	mov	si, di	;@14736
	mov	ax, es	;@14738
	mov	ds, ax	;@1473A
	pop	di	;@1473C
	pop	es	;@1473D
@@2:	ret	;@1473E
@@3:	push	ax	;@1473F
	push	cx	;@14740
	mov	al, 88h	;@14741
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@14743
	call	OMF_BEGIN_RECORD	;@14746
	mov	al, 40h	;@14749
	stosb	;@1474B
	pop	cx	;@1474C
	pop	ax	;@1474D
	jmp	@@1	;@1474E

; WRITE_BEGIN_SCOPE: see the comment at WRITE_SOURCE_FILE, above.
WRITE_BEGIN_SCOPE:	mov	cx, ax	;@14750
	mov	al, 88h	;@14752
	call	OMF_BEGIN_RECORD	;@14754
	mov	al, 40h	;@14757
	stosb	;@14759
	mov	al, 0E5h	;@1475A
	and	dx, dx	;@1475C
	je	@@1	;@1475E
	or	al, 10h	;@14760
@@1:	stosb	;@14762
	mov	ax, cx	;@14763
	call	OMF_PUT_INDEX	;@14765

; SCOPE_PUT_OFFSET: the shared tail of the scope records (E5h from WRITE_BEGIN_SCOPE, E7h from
; WRITE_END_SCOPE_3): the offset BX, and DX when it is not 0, stored, and the record ended
; (formerly WRITE_END_SCOPE).
SCOPE_PUT_OFFSET:	mov	ax, bx	;@14768
	stosw	;@1476A
	mov	ax, dx	;@1476B
; WRITE_END_SCOPE_2: the offset's high word AX stored when not 0, then the record ended
; (OMF_END_RECORD).
WRITE_END_SCOPE_2:	and	ax, ax	;@1476D
	je	@@1	;@1476F
	stosw	;@14771
@@1:	jmp	OMF_END_RECORD	;@14772
; WRITE_END_SCOPE_3: Turbo Debugger's COMENT of class E7h (F7h for a 32-bit offset), a scope ends at
; the offset DX:BX.
WRITE_END_SCOPE_3:	mov	al, 88h	;@14775
	call	OMF_BEGIN_RECORD	;@14777
	mov	al, 40h	;@1477A
	stosb	;@1477C
	mov	al, 0E7h	;@1477D
	and	dx, dx	;@1477F
	je	@@1	;@14781
	or	al, 10h	;@14783
@@1:	stosb	;@14785
	jmp	SCOPE_PUT_OFFSET	;@14786

; WRITE_LOCALS: Turbo Debugger's COMENT of class E6h (F6h when DX is not 0), a symbol with an
; address: the name (handle AX, CL characters), the type BP (low 12 bits), a byte 28h when BP has
; 1000h set (else 0), the group index DI (0 for none), the segment index SI and the offset BX (and
; DX when not 0).
WRITE_LOCALS:	push	di	;@14788
	push	ax	;@14789
	mov	al, 88h	;@1478A
	call	OMF_BEGIN_RECORD	;@1478C
	mov	al, 40h	;@1478F
	stosb	;@14791
	mov	al, 0E6h	;@14792
	and	dx, dx	;@14794
	je	@@1	;@14796
	or	al, 10h	;@14798
@@1:	stosb	;@1479A
	pop	ax	;@1479B
	call	OMF_PUT_NAME	;@1479C
	mov	ax, bp	;@1479F
	and	ah, 0Fh	;@147A1
	call	OMF_PUT_INDEX	;@147A4
	xor	al, al	;@147A7
	test	bp, 1000h	;@147A9
	je	@@2	;@147AD
	mov	al, 28h	;@147AF
@@2:	stosb	;@147B1
	pop	ax	;@147B2
	call	OMF_PUT_INDEX	;@147B3
	mov	ax, si	;@147B6
	call	OMF_PUT_INDEX	;@147B8
	mov	ax, bx	;@147BB
	stosw	;@147BD
	mov	ax, dx	;@147BE
	and	ax, ax	;@147C0
	je	@@3	;@147C2
	stosw	;@147C4
@@3:	jmp	OMF_END_RECORD	;@147C5
; WRITE_LOCALS_2: Turbo Debugger's COMENT of class E6h, a local symbol: the name AX, the type BP
; (low 12 bits), class 2 and the word BX (a stack offset, inferred).
WRITE_LOCALS_2:	push	ax	;@147C8
	mov	al, 88h	;@147C9
	call	OMF_BEGIN_RECORD	;@147CB
	mov	al, 40h	;@147CE
	stosb	;@147D0
	mov	al, 0E6h	;@147D1
	stosb	;@147D3
	pop	ax	;@147D4
	call	OMF_PUT_NAME	;@147D5
	mov	ax, bp	;@147D8
	and	ah, 0Fh	;@147DA
	call	OMF_PUT_INDEX	;@147DD
	mov	al, 2	;@147E0
	stosb	;@147E2
	mov	ax, bx	;@147E3
	stosw	;@147E5
	jmp	OMF_END_RECORD	;@147E6
; WRITE_LOCALS_3: Turbo Debugger's COMENT of class E6h, a structure's or record's name
; (NOTE_STRUC_DEBUG_NAME: through entry 8 of the debug entry stream, or an object item of kind 16h):
; the name AX, the type BP (low 12 bits) and class 7, no value.
WRITE_LOCALS_3:	push	ax	;@147E9
	mov	al, 88h	;@147EA
	call	OMF_BEGIN_RECORD	;@147EC
	mov	al, 40h	;@147EF
	stosb	;@147F1
	mov	al, 0E6h	;@147F2
	stosb	;@147F4
	pop	ax	;@147F5
	call	OMF_PUT_NAME	;@147F6
	mov	ax, bp	;@147F9
	and	ah, 0Fh	;@147FB
	call	OMF_PUT_INDEX	;@147FE
	mov	al, 7	;@14801
	stosb	;@14803
	jmp	OMF_END_RECORD	;@14804

; WRITE_COMPILE_PARAMS: see the comment at WRITE_SOURCE_FILE, above.
WRITE_COMPILE_PARAMS:	mov	al, 88h	;@14807
	call	OMF_BEGIN_RECORD	;@14809
	mov	al, 40h	;@1480C
	stosb	;@1480E
	mov	al, 0EAh	;@1480F
	stosb	;@14811
	mov	ax, 4	;@14812
	stosw	;@14815
	call	OMF_END_RECORD	;@14816
	xor	bx, bx	;@14819
@@1:	mov	al, 88h	;@1481B
	call	OMF_BEGIN_RECORD	;@1481D
	mov	al, 40h	;@14820
	stosb	;@14822
	mov	al, 0E3h	;@14823
	stosb	;@14825
	mov	ax, bx	;@14826
	add	ax, 18h	;@14828
	call	OMF_PUT_INDEX	;@1482B
	push	bx	;@1482E
	shl	bx, 1	;@1482F
	shl	bx, 1	;@14831
	mov	si, word ptr [bx+COMPILE_PARAM_TEXTS]	;@14833
	mov	cx, word ptr [bx+COMPILE_PARAM_TEXTS+2]	;@14837
	rep movsb	;@1483B
	call	OMF_END_RECORD	;@1483D
	pop	bx	;@14840
	inc	bx	;@14841
	cmp	bx, 7	;@14842
	jne	@@1	;@14845
	ret	;@14847

; WRITE_TYPEDEF: Turbo Debugger's COMENT E3h type: the index BP, the name (handle AX, CL
; characters), the word BX, code 20h (a structure or record, item kind 19h) and the word DX.
; Called through SI by OBJ_WRITE_DEBUG, which loads this routine's code offset 44E4h as a number,
; after the type's member records (WRITE_RECORD_FIELD, WRITE_STRUC_MEMBER, END_STRUC_MEMBERS);
; WRITE_TYPEDEF_2 to _8 write the other kinds.
WRITE_TYPEDEF:	push	ax	;@14848
	mov	al, 88h	;@14849
	call	OMF_BEGIN_RECORD	;@1484B
	mov	al, 40h	;@1484E
	stosb	;@14850
	mov	al, 0E3h	;@14851
	stosb	;@14853
	mov	ax, bp	;@14854
	call	OMF_PUT_INDEX	;@14856
	pop	ax	;@14859
	call	OMF_PUT_NAME	;@1485A
	mov	ax, bx	;@1485D
	stosw	;@1485F
	mov	al, 20h	;@14860
	stosb	;@14862
	mov	ax, dx	;@14863
	stosw	;@14865
	jmp	OMF_END_RECORD	;@14866
; WRITE_TYPEDEF_2: a COMENT E3h type for a union (item kind 1Ah; WRITE_TYPEDEF's code 20h is a
; structure's): the index BP, the name AX, the word BX, code 21h and the word DX.
WRITE_TYPEDEF_2:	push	ax	;@14869
	mov	al, 88h	;@1486A
	call	OMF_BEGIN_RECORD	;@1486C
	mov	al, 40h	;@1486F
	stosb	;@14871
	mov	al, 0E3h	;@14872
	stosb	;@14874
	mov	ax, bp	;@14875
	call	OMF_PUT_INDEX	;@14877
	pop	ax	;@1487A
	call	OMF_PUT_NAME	;@1487B
	mov	ax, bx	;@1487E
	stosw	;@14880
	mov	al, 21h	;@14881
	stosb	;@14883
	mov	ax, dx	;@14884
	stosw	;@14886
	jmp	OMF_END_RECORD	;@14887
; WRITE_TYPEDEF_3: a COMENT E3h type for a near pointer (item kind 1Bh): index BP, no name, size 2,
; code 15h, to the type BX.
WRITE_TYPEDEF_3:	mov	al, 88h	;@1488A
	call	OMF_BEGIN_RECORD	;@1488C
	mov	al, 40h	;@1488F
	stosb	;@14891
	mov	al, 0E3h	;@14892
	stosb	;@14894
	mov	ax, bp	;@14895
	call	OMF_PUT_INDEX	;@14897
	xor	al, al	;@1489A
	stosb	;@1489C
	mov	ax, 2	;@1489D
	stosw	;@148A0
	mov	al, 15h	;@148A1
	stosb	;@148A3
	mov	ax, bx	;@148A4
; WRITE_TYPEDEF_4: the type index AX (low 12 bits) and a zero byte stored, and the type record
; ended.
WRITE_TYPEDEF_4:	and	ah, 0Fh	;@148A6
	call	OMF_PUT_INDEX	;@148A9
	xor	al, al	;@148AC
	stosb	;@148AE
	jmp	OMF_END_RECORD	;@148AF
; WRITE_TYPEDEF_5: a COMENT E3h type for a far pointer (item kind 1Ch): index BP, no name, size 4,
; code 16h, to the type BX.
WRITE_TYPEDEF_5:	mov	al, 88h	;@148B2
	call	OMF_BEGIN_RECORD	;@148B4
	mov	al, 40h	;@148B7
	stosb	;@148B9
	mov	al, 0E3h	;@148BA
	stosb	;@148BC
	mov	ax, bp	;@148BD
	call	OMF_PUT_INDEX	;@148BF
	xor	al, al	;@148C2
	stosb	;@148C4
	mov	ax, 4	;@148C5
	stosw	;@148C8
	mov	al, 16h	;@148C9
	stosb	;@148CB
	mov	ax, bx	;@148CC
	and	ah, 0Fh	;@148CE
	call	OMF_PUT_INDEX	;@148D1
	xor	al, al	;@148D4
	stosb	;@148D6
	jmp	OMF_END_RECORD	;@148D7
; WRITE_TYPEDEF_6: a COMENT E3h type for a 32-bit near pointer (NEW_OBJ_NEAR32_PTR_TYPE's item kind
; 1Dh): index BP, no name, size 4, code 18h, to the type BX.
WRITE_TYPEDEF_6:	mov	al, 88h	;@148DA
	call	OMF_BEGIN_RECORD	;@148DC
	mov	al, 40h	;@148DF
	stosb	;@148E1
	mov	al, 0E3h	;@148E2
	stosb	;@148E4
	mov	ax, bp	;@148E5
	call	OMF_PUT_INDEX	;@148E7
	xor	al, al	;@148EA
	stosb	;@148EC
	mov	ax, 4	;@148ED
	stosw	;@148F0
	mov	al, 18h	;@148F1
	stosb	;@148F3
	mov	ax, bx	;@148F4
	and	ah, 0Fh	;@148F6
	call	OMF_PUT_INDEX	;@148F9
	xor	al, al	;@148FC
	stosb	;@148FE
	jmp	OMF_END_RECORD	;@148FF
; WRITE_TYPEDEF_7: a COMENT E3h type for a 32-bit far pointer (item kind 1Eh): index BP, no name,
; size 6, code 19h, to the type BX.
WRITE_TYPEDEF_7:	mov	al, 88h	;@14902
	call	OMF_BEGIN_RECORD	;@14904
	mov	al, 40h	;@14907
	stosb	;@14909
	mov	al, 0E3h	;@1490A
	stosb	;@1490C
	mov	ax, bp	;@1490D
	call	OMF_PUT_INDEX	;@1490F
	xor	al, al	;@14912
	stosb	;@14914
	mov	ax, 6	;@14915
	stosw	;@14918
	mov	al, 19h	;@14919
	stosb	;@1491B
	mov	ax, bx	;@1491C
	and	ah, 0Fh	;@1491E
	call	OMF_PUT_INDEX	;@14921
	xor	al, al	;@14924
	stosb	;@14926
	jmp	OMF_END_RECORD	;@14927
; WRITE_TYPEDEF_8: a COMENT E3h type for an array (item kind 1Fh): index BP, no name, the count AX,
; then code 1Ah and the type BX, or for a count above 0FFFFh code 1Bh, the high word DX and BX.
WRITE_TYPEDEF_8:	push	ax	;@1492A
	mov	al, 88h	;@1492B
	call	OMF_BEGIN_RECORD	;@1492D
	mov	al, 40h	;@14930
	stosb	;@14932
	mov	al, 0E3h	;@14933
	stosb	;@14935
	mov	ax, bp	;@14936
	call	OMF_PUT_INDEX	;@14938
	xor	al, al	;@1493B
	stosb	;@1493D
	pop	ax	;@1493E
	stosw	;@1493F
	and	dx, dx	;@14940
	jne	@@1	;@14942
	mov	al, 1Ah	;@14944
	stosb	;@14946
	mov	ax, bx	;@14947
	and	ah, 0Fh	;@14949
	call	OMF_PUT_INDEX	;@1494C
	jmp	OMF_END_RECORD	;@1494F
@@1:	mov	al, 1Bh	;@14952
	stosb	;@14954
	mov	ax, dx	;@14955
	stosw	;@14957
	mov	ax, bx	;@14958
	and	ah, 0Fh	;@1495A
	call	OMF_PUT_INDEX	;@1495D
	jmp	OMF_END_RECORD	;@14960

; WRITE_RECORD_FIELD, WRITE_STRUC_MEMBER: a record's field, or a structure's member, in the
; structure-member records being built (COMENT E2h).
WRITE_RECORD_FIELD:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14963
	je	@@3	;@14968
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@1496A
	mov	si, word ptr ds:[OBJ_BUFFER_USED]	;@1496E
	xor	ch, ch	;@14972
	sub	si, cx	;@14974
	add	si, 3FCh	;@14976
	cmp	di, si	;@1497A
	ja	@@2	;@1497C
	push	ax	;@1497E
	mov	al, bl	;@1497F
	mov	word ptr ds:[PENDING_RECORD_KEY], di	;@14981
	stosb	;@14985
	pop	ax	;@14986
	call	OMF_PUT_NAME	;@14987
	mov	ax, bp	;@1498A
	and	ah, 0Fh	;@1498C
	call	OMF_PUT_INDEX	;@1498F
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14992
	ret	;@14996
@@2:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14997
	push	ax	;@1499B
	push	cx	;@1499C
	call	OMF_END_RECORD	;@1499D
	pop	cx	;@149A0
	pop	ax	;@149A1
@@3:	push	ax	;@149A2
	mov	al, 88h	;@149A3
	call	OMF_BEGIN_RECORD	;@149A5
	mov	al, 40h	;@149A8
	stosb	;@149AA
	mov	al, 0E2h	;@149AB
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@149AD
	stosb	;@149B0
	pop	ax	;@149B1
	mov	word ptr ds:[PENDING_RECORD_END], di	;@149B2
	jmp	@@1	;@149B6
WRITE_STRUC_MEMBER:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@149B8
	je	@@3	;@149BD
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@149BF
	mov	si, word ptr ds:[OBJ_BUFFER_USED]	;@149C3
	xor	ch, ch	;@149C7
	sub	si, cx	;@149C9
	add	si, 3F6h	;@149CB
	cmp	di, si	;@149CF
	ja	@@2	;@149D1
	push	ax	;@149D3
	mov	al, 40h	;@149D4
	stosb	;@149D6
	mov	ax, bx	;@149D7
	stosw	;@149D9
	mov	ax, dx	;@149DA
	stosw	;@149DC
	mov	word ptr ds:[PENDING_RECORD_KEY], di	;@149DD
	xor	al, al	;@149E1
	stosb	;@149E3
	pop	ax	;@149E4
	call	OMF_PUT_NAME	;@149E5
	mov	ax, bp	;@149E8
	and	ah, 0Fh	;@149EA
	call	OMF_PUT_INDEX	;@149ED
	mov	word ptr ds:[PENDING_RECORD_END], di	;@149F0
	ret	;@149F4
@@2:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@149F5
	push	ax	;@149F9
	push	cx	;@149FA
	call	OMF_END_RECORD	;@149FB
	pop	cx	;@149FE
	pop	ax	;@149FF
@@3:	push	ax	;@14A00
	mov	al, 88h	;@14A01
	call	OMF_BEGIN_RECORD	;@14A03
	mov	al, 40h	;@14A06
	stosb	;@14A08
	mov	al, 0E2h	;@14A09
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@14A0B
	stosb	;@14A0E
	pop	ax	;@14A0F
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14A10
	jmp	@@1	;@14A14

; END_STRUC_MEMBERS: the pending structure-member record (COMENT E2h) ended, its last member
; marked (80h on the flag byte at PENDING_RECORD_KEY); an empty one is begun first when none is
; pending (formerly WRITE_STRUCT_MEMBER).
END_STRUC_MEMBERS:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14A16
	je	@@2	;@14A1B
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14A1D
	mov	si, word ptr ds:[PENDING_RECORD_KEY]	;@14A21
	or	byte ptr es:[si], 80h	;@14A25
	jmp	OMF_END_RECORD	;@14A29
@@2:	mov	al, 88h	;@14A2C
	call	OMF_BEGIN_RECORD	;@14A2E
	mov	al, 40h	;@14A31
	stosb	;@14A33
	mov	al, 0E2h	;@14A34
	stosb	;@14A36
	mov	word ptr ds:[PENDING_RECORD_KEY], di	;@14A37
	mov	al, 40h	;@14A3B
	stosb	;@14A3D
	xor	ax, ax	;@14A3E
	stosw	;@14A40
	stosw	;@14A41
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14A42
	jmp	@@1	;@14A46

; WRITE_GRPDEF, WRITE_GROUP_MEMBER: a group's name (LNAMES) and its GRPDEF record, and each
; segment in it.
WRITE_GRPDEF:	push	ax	;@14A48
	mov	al, 96h	;@14A49
	call	OMF_BEGIN_RECORD	;@14A4B
	pop	ax	;@14A4E
	call	OMF_PUT_NAME	;@14A4F
	inc	word ptr ds:[LNAMES_INDEX_COUNT]	;@14A52
	call	OMF_END_RECORD	;@14A56
	mov	al, 9Ah	;@14A59
	call	OMF_BEGIN_RECORD	;@14A5B
	mov	ax, word ptr ds:[LNAMES_INDEX_COUNT]	;@14A5E
	call	OMF_PUT_INDEX	;@14A61
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14A64
	inc	word ptr ds:[GROUP_INDEX_COUNT]	;@14A68
	mov	ax, word ptr ds:[GROUP_INDEX_COUNT]	;@14A6C
	ret	;@14A6F
WRITE_GROUP_MEMBER:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14A70
	mov	cx, ax	;@14A74
	mov	al, 0FFh	;@14A76
	stosb	;@14A78
	mov	ax, cx	;@14A79
	call	OMF_PUT_INDEX	;@14A7B
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14A7E
	ret	;@14A82

; END_GROUP_RECORD: the GRPDEF record ended.
END_GROUP_RECORD:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14A83
	jmp	OMF_END_RECORD	;@14A87

; WRITE_LNAMES_SEGDEF: a segment's LNAMES record (its name, handle AX, CL characters, and its
; class, handle SI, DH characters; DH 0 gives class name index 1, the empty name), then its SEGDEF
; record; returns AX = the segment's index (SEGMENT_INDEX_COUNT). DL is the ACBP byte and DI:BP
; the size (DI low): 99h with a 32-bit length when BP is not 0, except a size of exactly 10000h,
; which sets the B bit in a 98h record. An absolute segment (alignment 0) gets the frame BX and
; offset 0 and never an access byte. For other segments with /op (OPTION_FLAGS 100h), ACBP bit 0
; is cleared, and BL is added as an access byte when it has 4 set (the 4 is cleared for a USE16
; segment). The overlay name index is 1. Called by OBJ_WRITE_SEGMENT (formerly
; WRITE_SEGMENT_LNAMES).
WRITE_LNAMES_SEGDEF:	mov	word ptr ds:[SEGDEF_SIZE_LOW], di	;@14A8A
	push	ax	;@14A8E
	mov	al, 96h	;@14A8F
	call	OMF_BEGIN_RECORD	;@14A91
	pop	ax	;@14A94
	call	OMF_PUT_NAME	;@14A95
	inc	word ptr ds:[LNAMES_INDEX_COUNT]	;@14A98
	mov	ax, word ptr ds:[LNAMES_INDEX_COUNT]	;@14A9C
	mov	word ptr ds:[SEGDEF_NAME_INDEX], ax	;@14A9F
	mov	ax, si	;@14AA2
	or	dh, dh	;@14AA4
	jne	@@1	;@14AA6
	mov	ax, 1	;@14AA8
	jmp	short @@2	;@14AAB
@@1:	mov	cl, dh	;@14AAD
	xor	ch, ch	;@14AAF
	call	OMF_PUT_NAME	;@14AB1
	inc	word ptr ds:[LNAMES_INDEX_COUNT]	;@14AB4
	mov	ax, word ptr ds:[LNAMES_INDEX_COUNT]	;@14AB8
@@2:	mov	word ptr ds:[SEGDEF_CLASS_INDEX], ax	;@14ABB
	call	OMF_END_RECORD	;@14ABE
	xor	dh, dh	;@14AC1
	mov	si, word ptr ds:[SEGDEF_SIZE_LOW]	;@14AC3
	or	si, si	;@14AC7
	jne	@@3	;@14AC9
	cmp	bp, 1	;@14ACB
	jne	@@3	;@14ACE
	or	dl, 2	;@14AD0
	jmp	short @@4	;@14AD3
@@3:	or	bp, bp	;@14AD5
	je	@@4	;@14AD7
	mov	dh, 1	;@14AD9
@@4:	mov	al, 98h	;@14ADB
	or	al, dh	;@14ADD
	call	OMF_BEGIN_RECORD	;@14ADF
	mov	al, dl	;@14AE2
	test	al, 0E0h	;@14AE4
	jne	@@5	;@14AE6
	stosb	;@14AE8
	mov	ax, bx	;@14AE9
	stosw	;@14AEB
	xor	al, al	;@14AEC
	stosb	;@14AEE
	xor	bl, bl	;@14AEF
	jmp	short @@7	;@14AF1
@@5:	test	word ptr ds:[OPTION_FLAGS], 100h	;@14AF3
	je	@@6	;@14AF9
	and	al, 0FEh	;@14AFB
@@6:	stosb	;@14AFD
@@7:	mov	ax, si	;@14AFE
	stosw	;@14B00
	or	dh, dh	;@14B01
	je	@@8	;@14B03
	mov	ax, bp	;@14B05
	stosw	;@14B07
@@8:	mov	ax, word ptr ds:[SEGDEF_NAME_INDEX]	;@14B08
	call	OMF_PUT_INDEX	;@14B0B
	mov	ax, word ptr ds:[SEGDEF_CLASS_INDEX]	;@14B0E
	call	OMF_PUT_INDEX	;@14B11
	mov	ax, 1	;@14B14
	call	OMF_PUT_INDEX	;@14B17
	test	word ptr ds:[OPTION_FLAGS], 100h	;@14B1A
	je	@@10	;@14B20
	test	bl, 4	;@14B22
	je	@@10	;@14B25
	mov	al, bl	;@14B27
	test	dl, 1	;@14B29
	jne	@@9	;@14B2C
	and	al, 0FBh	;@14B2E
@@9:	stosb	;@14B30
@@10:	call	OMF_END_RECORD	;@14B31
	inc	word ptr ds:[SEGMENT_INDEX_COUNT]	;@14B34
	mov	ax, word ptr ds:[SEGMENT_INDEX_COUNT]	;@14B38
	ret	;@14B3B

; END_EXTDEF, CLEAR_BEFORE_COMDEF: no record pending (PENDING_RECORD_TYPE cleared; nothing is
; written). END_EXTDEF lets the next WRITE_EXTDEF begin a new EXTDEF record. CLEAR_BEFORE_COMDEF,
; sitting before WRITE_COMDEF, is called once while the object file is written, after the
; externals' EXTDEF record is flushed and before the COMDEF records (OBJ_WRITE_SEGMENT_2,
; OBJ_WRITE_COMM), so that WRITE_COMDEF begins a new record (formerly END_SEGDEF).
END_EXTDEF:	mov	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14B3C
	ret	;@14B41

; WRITE_EXTDEF: an external (its name, handle AX, CL characters, and type index 0) added to the
; pending EXTDEF record (8Ch), a new one begun when none is pending or it is full; the record is
; left open. Returns AX = the external's index (EXTERNAL_INDEX_COUNT).
WRITE_EXTDEF:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14B42
	je	@@3	;@14B47
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14B49
	xor	ch, ch	;@14B4D
	mov	si, word ptr ds:[OBJ_BUFFER_USED]	;@14B4F
	sub	si, cx	;@14B53
	add	si, 3FEh	;@14B55
	cmp	di, si	;@14B59
	ja	@@2	;@14B5B
	call	OMF_PUT_NAME	;@14B5D
	xor	al, al	;@14B60
	stosb	;@14B62
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14B63
	inc	word ptr ds:[EXTERNAL_INDEX_COUNT]	;@14B67
	mov	ax, word ptr ds:[EXTERNAL_INDEX_COUNT]	;@14B6B
	ret	;@14B6E
@@2:	push	ax	;@14B6F
	push	cx	;@14B70
	call	OMF_END_RECORD	;@14B71
	pop	cx	;@14B74
	pop	ax	;@14B75
@@3:	push	ax	;@14B76
	mov	al, 8Ch	;@14B77
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@14B79
	call	OMF_BEGIN_RECORD	;@14B7C
	pop	ax	;@14B7F
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14B80
	jmp	@@1	;@14B84
CLEAR_BEFORE_COMDEF:	mov	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14B86
	ret	;@14B8B

; WRITE_COMDEF: a communal's entry added to the pending COMDEF record (B0h; a new one begun when
; none is pending or it is full): the name (handle AX, CL characters), type index 0, a data type
; by CH and the lengths; returns AX = its index (EXTERNAL_INDEX_COUNT, shared with EXTDEF). SI is
; the size's low word and DI its high word, and DX:BX the count (DX high). CH 0 (near, 62h): one
; length, the size times the count (FAR_MUL_32_RESULT_2); CH 1 (far, 61h): the count, then the
; element size; any other CH (2 from OBJ_WRITE_SEGMENT_2): the data type BL and the size as the
; length. A length is one byte up to 80h, else 81h and a word, or 88h and a doubleword. Called by
; OBJ_WRITE_COMM and OBJ_WRITE_SEGMENT_2 (formerly WRITE_SEGDEF).
WRITE_COMDEF:	mov	byte ptr ds:[COMDEF_DATA_TYPE], ch	;@14B8C
	mov	word ptr ds:[COMDEF_LENGTH], si	;@14B90
	mov	word ptr ds:[COMDEF_LENGTH+2], di	;@14B94
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14B98
	je	@@5	;@14B9D
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14B9F
	xor	ch, ch	;@14BA3
	mov	si, word ptr ds:[OBJ_BUFFER_USED]	;@14BA5
	sub	si, cx	;@14BA9
	add	si, 3F3h	;@14BAB
	cmp	di, si	;@14BAF
	ja	@@4	;@14BB1
	call	OMF_PUT_NAME	;@14BB3
	xor	al, al	;@14BB6
	stosb	;@14BB8
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 0	;@14BB9
	mov	al, 62h	;@14BBE
	je	@@2	;@14BC0
	dec	al	;@14BC2
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 1	;@14BC4
	je	@@2	;@14BC9
	mov	al, bl	;@14BCB
@@2:	stosb	;@14BCD
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 0	;@14BCE
	je	@@6	;@14BD3
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 1	;@14BD5
	je	@@3	;@14BDA
	mov	ax, word ptr ds:[COMDEF_LENGTH]	;@14BDC
	mov	dx, word ptr ds:[COMDEF_LENGTH+2]	;@14BDF
	jmp	short @@7	;@14BE3
@@3:	mov	ax, bx	;@14BE5
	call	@@9	;@14BE7
	mov	ax, word ptr ds:[COMDEF_LENGTH]	;@14BEA
	mov	dx, word ptr ds:[COMDEF_LENGTH+2]	;@14BED
	call	@@9	;@14BF1
	jmp	short @@8	;@14BF4
@@4:	push	ax	;@14BF6
	push	cx	;@14BF7
	call	OMF_END_RECORD	;@14BF8
	pop	cx	;@14BFB
	pop	ax	;@14BFC
@@5:	push	ax	;@14BFD
	mov	al, 0B0h	;@14BFE
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@14C00
	call	OMF_BEGIN_RECORD	;@14C03
	pop	ax	;@14C06
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14C07
	jmp	@@1	;@14C0B
@@6:	push	di	;@14C0D
	mov	si, word ptr ds:[COMDEF_LENGTH]	;@14C0E
	mov	di, word ptr ds:[COMDEF_LENGTH+2]	;@14C12
	mov	cx, dx	;@14C16
	call	far ptr FAR_MUL_32_RESULT_2	;@14C18
	pop	di	;@14C1D
	mov	dx, cx	;@14C1E
	mov	ax, bx	;@14C20
@@7:	call	@@9	;@14C22
@@8:	mov	word ptr ds:[PENDING_RECORD_END], di	;@14C25
	inc	word ptr ds:[EXTERNAL_INDEX_COUNT]	;@14C29
	mov	ax, word ptr ds:[EXTERNAL_INDEX_COUNT]	;@14C2D
	ret	;@14C30
@@9:	and	dx, dx	;@14C31
	jne	@@11	;@14C33
	cmp	ax, 80h	;@14C35
	ja	@@10	;@14C38
	stosb	;@14C3A
	ret	;@14C3B
@@10:	mov	dx, ax	;@14C3C
	mov	al, 81h	;@14C3E
	stosb	;@14C40
	mov	ax, dx	;@14C41
	stosw	;@14C43
	ret	;@14C44
@@11:	push	ax	;@14C45
	mov	al, 88h	;@14C46
	stosb	;@14C48
	pop	ax	;@14C49
	stosw	;@14C4A
	mov	ax, dx	;@14C4B
	stosw	;@14C4D
	ret	;@14C4E

; WRITE_EXPDEF: a COMENT of class A0h, subtype 2 (EXPDEF): an export, for PUBLICDLL.
WRITE_EXPDEF:	push	ax	;@14C4F
	mov	al, 88h	;@14C50
	call	OMF_BEGIN_RECORD	;@14C52
	mov	al, 40h	;@14C55
	stosb	;@14C57
	mov	al, 0A0h	;@14C58
	stosb	;@14C5A
	mov	ax, 2	;@14C5B
	stosw	;@14C5E
	pop	ax	;@14C5F
	call	OMF_PUT_NAME	;@14C60
	xor	al, al	;@14C63
	stosb	;@14C65
	jmp	OMF_END_RECORD	;@14C66

; WRITE_PUBDEF: a public's PUBDEF record (90h, 91h when DX is not 0), one public per record: the
; group index DI, the segment index SI (with a frame word 0 when SI is 0), the name (handle AX, CL
; characters), the offset BX (and DX when not 0) and type index 0.
WRITE_PUBDEF:	push	ax	;@14C69
	push	di	;@14C6A
	mov	al, 90h	;@14C6B

; WRITE_PUBDEF_RECORD: a PUBDEF-shaped record of type AL (+1 for 32-bit offsets).
WRITE_PUBDEF_RECORD:	or	dx, dx	;@14C6D
	je	@@1	;@14C6F
	or	al, 1	;@14C71
@@1:	call	OMF_BEGIN_RECORD	;@14C73
	pop	ax	;@14C76
	call	OMF_PUT_INDEX	;@14C77
	mov	ax, si	;@14C7A
	call	OMF_PUT_INDEX	;@14C7C
	or	ax, ax	;@14C7F
	jne	@@2	;@14C81
	stosw	;@14C83
@@2:	pop	ax	;@14C84
	call	OMF_PUT_NAME	;@14C85
	mov	ax, bx	;@14C88
	stosw	;@14C8A
	or	dx, dx	;@14C8B
	je	@@3	;@14C8D
	mov	ax, dx	;@14C8F
	stosw	;@14C91
@@3:	xor	al, al	;@14C92
	stosb	;@14C94
	jmp	OMF_END_RECORD	;@14C95

; WRITE_LPUBDEF: WRITE_PUBDEF's body as record B6h.
WRITE_LPUBDEF:	push	ax	;@14C98
	push	di	;@14C99
	mov	al, 0B6h	;@14C9A
	jmp	WRITE_PUBDEF_RECORD	;@14C9C

; WRITE_LIDATA_BEGIN: an LIDATA record begun (A2h, or A3h when CL is 1, kept in OMF_RECORD_32BIT
; for its repeat counts): segment index DX, offset BX, AX the high word (written only in an A3h
; record).
WRITE_LIDATA_BEGIN:	mov	byte ptr ds:[OMF_RECORD_32BIT], cl	;@14C9E
	mov	si, ax	;@14CA2
	push	es	;@14CA4
	mov	word ptr ds:[DATA_RECORD_SEGMENT], dx	;@14CA5
	mov	al, 0A2h	;@14CA9
	or	al, cl	;@14CAB
	call	OMF_BEGIN_RECORD	;@14CAD
	mov	ax, dx	;@14CB0

; LIDATA_HEADER: an LIDATA record's segment index and offset (32-bit with CL).
LIDATA_HEADER:	call	OMF_PUT_INDEX	;@14CB2
	mov	ax, bx	;@14CB5
	stosw	;@14CB7
	and	cl, cl	;@14CB8
	je	@@1	;@14CBA
	mov	ax, si	;@14CBC
	stosw	;@14CBE
@@1:	mov	word ptr ds:[DATA_RECORD_START], di	;@14CBF
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14CC3
	pop	es	;@14CC7
	ret	;@14CC8

; WRITE_LIDATA_REPEAT: see the comment at WRITE_LIDATA_BYTES, below.
WRITE_LIDATA_REPEAT:	mov	bx, es	;@14CC9
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14CCB
	stosw	;@14CCF
	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0	;@14CD0
	je	@@1	;@14CD5
	mov	ax, dx	;@14CD7
	stosw	;@14CD9
@@1:	mov	ax, cx	;@14CDA
	stosw	;@14CDC
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14CDD
	mov	es, bx	;@14CE1
	ret	;@14CE3

; WRITE_LIDATA_BYTES, WRITE_LIDATA_ZEROS, END_LIDATA_RECORD: an LIDATA record's parts: a block
; repeated once (count 1, no nested blocks) of CL data bytes copied from ES:SI, or of CL zeros;
; and the record's end.
WRITE_LIDATA_BYTES:	mov	dx, ds	;@14CE4
	mov	bx, es	;@14CE6
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14CE8
	mov	ds, bx	;@14CEC
	mov	ax, 1	;@14CEE
	stosw	;@14CF1
	xor	ax, ax	;@14CF2
	cmp	byte ptr ss:[OMF_RECORD_32BIT], 0	;@14CF4
	je	@@1	;@14CFA
	stosw	;@14CFC
@@1:	stosw	;@14CFD
	mov	al, cl	;@14CFE
	stosb	;@14D00
	rep movsb	;@14D01
	mov	ds, dx	;@14D03
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14D05
	mov	es, bx	;@14D09
	ret	;@14D0B
WRITE_LIDATA_ZEROS:	mov	bx, es	;@14D0C
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14D0E
	mov	ax, 1	;@14D12
	stosw	;@14D15
	xor	ax, ax	;@14D16
	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0	;@14D18
	je	@@1	;@14D1D
	stosw	;@14D1F
@@1:	stosw	;@14D20
	mov	al, cl	;@14D21
	stosb	;@14D23
	xor	al, al	;@14D24
	rep stosb	;@14D26
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14D28
	mov	es, bx	;@14D2C
	ret	;@14D2E
END_LIDATA_RECORD:	push	es	;@14D2F
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14D30
	call	OMF_END_RECORD	;@14D34
	pop	es	;@14D37
	ret	;@14D38

; WRITE_LEDATA_BEGIN, LEDATA_PUT_BYTES, WRITE_LEDATA_END: an LEDATA record (A0h, A1h for a 32-bit
; offset): the segment index and offset, the CX data bytes, its end.
WRITE_LEDATA_BEGIN:	mov	word ptr ds:[DATA_RECORD_SEGMENT], dx	;@14D39
	mov	si, ax	;@14D3D
	xor	cl, cl	;@14D3F
	and	si, si	;@14D41
	je	@@1	;@14D43
	or	cl, 1	;@14D45
@@1:	mov	al, 0A0h	;@14D48
	or	al, cl	;@14D4A
	call	OMF_BEGIN_RECORD	;@14D4C
	mov	ax, word ptr ds:[DATA_RECORD_SEGMENT]	;@14D4F
	call	OMF_PUT_INDEX	;@14D52
	mov	ax, bx	;@14D55
	stosw	;@14D57
	and	cl, cl	;@14D58
	je	@@2	;@14D5A
	mov	ax, si	;@14D5C
	stosw	;@14D5E
@@2:	mov	word ptr ds:[DATA_RECORD_START], di	;@14D5F
	ret	;@14D63
LEDATA_PUT_BYTES:	add	di, word ptr ss:[DATA_RECORD_START]	;@14D64
	rep movsb	;@14D69
	ret	;@14D6B
WRITE_LEDATA_END:	add	di, word ptr ds:[DATA_RECORD_START]	;@14D6C
	jmp	OMF_END_RECORD	;@14D70

; LIDATA_HEADER_SIZES: BX, AX = a repeat block's header sizes (5 and 4, or 7 and 6 with 32-bit
; counts).
LIDATA_HEADER_SIZES:	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0	;@14D73
	jne	@@1	;@14D78
	mov	bx, 5	;@14D7A
	mov	ax, 4	;@14D7D
	ret	;@14D80
@@1:	mov	bx, 7	;@14D81
	mov	ax, 6	;@14D84
	ret	;@14D87

; WRITE_FIXUP: one fixup subrecord added to the pending FIXUPP record (9Ch, 9Dh when DL bit 0 is
; set; a new record is begun when none is pending or the pending one is of the other kind). BX is
; the data record offset, and DL's other bits are ORed with BH and 80h into the LOCAT high byte;
; CL and CH are the frame and target methods, SI and DI the frame and target indexes. When CL = CH
; and SI = DI the frame is method 5 (FIXDAT 54h or CH, no frame index); otherwise FIXDAT is CL shl
; 4 or CH or 4, followed by SI; then the target index DI, with no displacement. When the record is
; then past OBJ_BUFFER_USED + 3F6h it is ended and PENDING_RECORD_TYPE cleared.
WRITE_FIXUP:	push	di	;@14D88
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14D89
	je	@@11	;@14D8E
	mov	al, dl	;@14D90
	xor	al, byte ptr ds:[PENDING_RECORD_TYPE]	;@14D92
	and	al, 1	;@14D96
	jne	@@10	;@14D98
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14D9A
@@1:	and	dl, 0FEh	;@14D9E
	or	bh, 80h	;@14DA1
	or	bh, dl	;@14DA4
	mov	ax, bx	;@14DA6
	xchg	al, ah	;@14DA8
	stosw	;@14DAA
	pop	bx	;@14DAB
	cmp	cl, ch	;@14DAC
	jne	@@2	;@14DAE
	cmp	si, bx	;@14DB0
	je	@@5	;@14DB2
@@2:	mov	al, cl	;@14DB4
	mov	cl, 4	;@14DB6
	shl	al, cl	;@14DB8
	or	al, ch	;@14DBA
	or	al, 4	;@14DBC
	stosb	;@14DBE
	mov	ax, si	;@14DBF
	cmp	ax, 7Fh	;@14DC1
	ja	@@3	;@14DC4
	stosb	;@14DC6
	jmp	short @@4	;@14DC7
@@3:	or	ah, 80h	;@14DC9
	xchg	ah, al	;@14DCC
	stosw	;@14DCE
@@4:	jmp	short @@6	;@14DCF
@@5:	mov	al, ch	;@14DD1
	or	al, 54h	;@14DD3
	stosb	;@14DD5
@@6:	mov	ax, bx	;@14DD6
	cmp	ax, 7Fh	;@14DD8
	ja	@@7	;@14DDB
	stosb	;@14DDD
	jmp	short @@8	;@14DDE
@@7:	or	ah, 80h	;@14DE0
	xchg	ah, al	;@14DE3
	stosw	;@14DE5
@@8:	mov	word ptr ds:[PENDING_RECORD_END], di	;@14DE6
	mov	ax, word ptr ds:[OBJ_BUFFER_USED]	;@14DEA
	add	ax, 3F6h	;@14DED
	cmp	di, ax	;@14DF0
	ja	@@9	;@14DF2
	ret	;@14DF4
@@9:	call	FLUSH_PENDING_RECORD	;@14DF5
	jmp	CLEAR_PENDING_RECORD	;@14DF8
@@10:	push	cx	;@14DFB
	push	si	;@14DFC
	push	bx	;@14DFD
	push	dx	;@14DFE
	call	FLUSH_PENDING_RECORD	;@14DFF
	pop	dx	;@14E02
	pop	bx	;@14E03
	pop	si	;@14E04
	pop	cx	;@14E05
@@11:	mov	al, 9Ch	;@14E06
	mov	ah, dl	;@14E08
	and	ah, 1	;@14E0A
	or	al, ah	;@14E0D
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@14E0F
	call	OMF_BEGIN_RECORD	;@14E12
	jmp	@@1	;@14E15

; WRITE_TRANSLATOR: a COMENT record (class 0) of the zero-ended text at SI.
WRITE_TRANSLATOR:	mov	al, 88h	;@14E17
	call	OMF_BEGIN_RECORD	;@14E19
	xor	ax, ax	;@14E1C
	stosw	;@14E1E
@@1:	lodsb	;@14E1F
	or	al, al	;@14E20
	je	@@2	;@14E22
	stosb	;@14E24
	jmp	@@1	;@14E25
@@2:	jmp	short OMF_END_RECORD	;@14E27

; WRITE_MODEND: the MODEND record (8Ah, 8Bh with a 32-bit offset): AL the module type (0, or
; a main module with its start address: frame and target methods CL, CH, indexes SI, DI, offset
; DX:BX).
WRITE_MODEND:	push	di	;@14E29
	push	ax	;@14E2A
	mov	byte ptr ds:[OMF_RECORD_32BIT], 0	;@14E2B
	or	al, al	;@14E30
	je	@@1	;@14E32
	or	dx, dx	;@14E34
	je	@@1	;@14E36
	mov	byte ptr ds:[OMF_RECORD_32BIT], 1	;@14E38
@@1:	mov	al, 8Ah	;@14E3D
	or	al, byte ptr ds:[OMF_RECORD_32BIT]	;@14E3F
	call	OMF_BEGIN_RECORD	;@14E43
	pop	ax	;@14E46
	or	al, al	;@14E47
	stosb	;@14E49
	je	@@2	;@14E4A
	mov	al, cl	;@14E4C
	mov	cl, 4	;@14E4E
	shl	al, cl	;@14E50
	or	al, ch	;@14E52
	stosb	;@14E54
	mov	ax, si	;@14E55
	call	OMF_PUT_INDEX	;@14E57
	pop	ax	;@14E5A
	call	OMF_PUT_INDEX	;@14E5B
	mov	ax, bx	;@14E5E
	stosw	;@14E60
	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0	;@14E61
	je	@@3	;@14E66
	mov	ax, dx	;@14E68
	stosw	;@14E6A
	jmp	short @@3	;@14E6B
@@2:	pop	ax	;@14E6D
@@3:	jmp	short OMF_END_RECORD	;@14E6E

; FATAL_OBJ_WRITE: the object file could not be written (fatal 6).
FATAL_OBJ_WRITE:	mov	byte ptr ds:[FATAL_ERROR_CODE], 6	;@14E70
	stc	;@14E75
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@14E76
	retf	;@14E7A

; OMF_END_RECORD: finish the record in the buffer ES that starts at OBJ_BUFFER_USED and ends at
; DI: its length, then its checksum; then OBJ_BUFFER_USED = the new end, or, when that is past
; OBJ_BUFFER_SIZE - 404h, the buffer is written to the object file (FLUSH_OBJ_BUFFER).
; PENDING_RECORD_TYPE is not changed.
OMF_END_RECORD:	push	bx	;@14E7B
	push	si	;@14E7C
	mov	bx, word ptr ds:[OBJ_BUFFER_USED]	;@14E7D
	mov	ax, di	;@14E81
	sub	ax, 2	;@14E83
	sub	ax, bx	;@14E86
	mov	word ptr es:[bx+OMFR_LENGTH], ax	;@14E88
	mov	cx, di	;@14E8C
	mov	si, word ptr ds:[OBJ_BUFFER_USED]	;@14E8E
	sub	cx, si	;@14E92
	mov	bx, ds	;@14E94
	mov	ax, es	;@14E96
	mov	ds, ax	;@14E98
	xor	ax, ax	;@14E9A
@@1:	lodsb	;@14E9C
	add	ah, al	;@14E9D
	loop	@@1	;@14E9F
	mov	ds, bx	;@14EA1
	mov	al, ah	;@14EA3
	neg	al	;@14EA5
	stosb	;@14EA7
	pop	si	;@14EA8
	pop	bx	;@14EA9
	mov	ax, word ptr ds:[OBJ_BUFFER_SIZE]	;@14EAA
	sub	ax, 404h	;@14EAD
	cmp	di, ax	;@14EB0
	ja	FLUSH_OBJ_BUFFER	;@14EB2
	mov	word ptr ds:[OBJ_BUFFER_USED], di	;@14EB4
	ret	;@14EB8

; FLUSH_OBJ_BUFFER: the record buffer (DI bytes at ES) written to the object file.
FLUSH_OBJ_BUFFER:	push	bx	;@14EB9
	push	si	;@14EBA
	push	dx	;@14EBB
	mov	cx, di	;@14EBC
	mov	ax, es	;@14EBE
	xor	dx, dx	;@14EC0
	mov	bx, word ptr ds:[OBJ_FILE_HANDLE]	;@14EC2
	push	cs	;@14EC6
	call	DOS_WRITE	;@14EC7
	pop	dx	;@14ECA
	pop	si	;@14ECB
	pop	bx	;@14ECC
	jae	@@1	;@14ECD
	jmp	FATAL_OBJ_WRITE	;@14ECF
@@1:	mov	word ptr ds:[OBJ_BUFFER_USED], 0	;@14ED1
	ret	;@14ED7

; OMF_PUT_INDEX: an OMF index AX at ES:DI: one byte below 80h, else two with 80h set.
OMF_PUT_INDEX:	cmp	ax, 7Fh	;@14ED8
	ja	@@1	;@14EDB
	stosb	;@14EDD
	ret	;@14EDE
@@1:	or	ah, 80h	;@14EDF
	xchg	ah, al	;@14EE2
	stosw	;@14EE4
	ret	;@14EE5

; OMF_PUT_NAME: a name (its handle AX, CL characters, 63 at most) as a counted name into the
; record at ES:DI.
OMF_PUT_NAME:	push	si	;@14EE6
	push	ds	;@14EE7
	push	es	;@14EE8
	xchg	si, di	;@14EE9
	cmp	cl, 3Fh	;@14EEB
	jb	@@1	;@14EEE
	mov	cl, 3Fh	;@14EF0
@@1:	push	cs	;@14EF2
	call	SMALL_HANDLE_ADDRESS	;@14EF3
	push	es	;@14EF6
	pop	ds	;@14EF7
	pop	es	;@14EF8
	xchg	di, si	;@14EF9
	xor	ch, ch	;@14EFB
	mov	al, cl	;@14EFD
	stosb	;@14EFF
	rep movsb	;@14F00
	pop	ds	;@14F02
	pop	si	;@14F03
	ret	;@14F04

; OMF_BEGIN_RECORD: start an object record of type AL in the record buffer ([5044h]:[OBJ_BUFFER_USED]),
; leaving room for its length.
OMF_BEGIN_RECORD:	mov	es, word ptr ds:[PENDING_RECORD_END+2]	;@14F05
	mov	di, word ptr ds:[OBJ_BUFFER_USED]	;@14F09
	stosb	;@14F0D
	add	di, 2	;@14F0E
	ret	;@14F11
SEG2	ends

SEG3	segment para public 'CODE'
	assume	cs:SEG3

; EXPAND_MESSAGE: copy a message to ES:DI, putting in its shared parts (01h and a string's
; address, 02h and a fragment's number).
EXPAND_MESSAGE:	lodsb	;@14F20
	cmp	al, 2	;@14F21
	jbe	@@1	;@14F23
	stosb	;@14F25
	jmp	EXPAND_MESSAGE	;@14F26
@@1:	cmp	al, 1	;@14F28
	je	@@2	;@14F2A
	cmp	al, 2	;@14F2C
	je	@@3	;@14F2E
	retf	;@14F30
@@2:	lodsw	;@14F31
	push	si	;@14F32
	push	ds	;@14F33
	mov	si, ax	;@14F34
	push	ss	;@14F36
	pop	ds	;@14F37
	push	cs	;@14F38
	call	EXPAND_MESSAGE	;@14F39
	pop	ds	;@14F3C
	pop	si	;@14F3D
	jmp	EXPAND_MESSAGE	;@14F3E
@@3:	lodsb	;@14F40
	xor	ah, ah	;@14F41
	push	si	;@14F43
	push	ds	;@14F44
	push	ss	;@14F45
	pop	ds	;@14F46
	xor	si, si	;@14F47
	cmp	al, 0Fh	;@14F49
	jae	@@4	;@14F4B
	mov	si, ax	;@14F4D
	shl	si, 1	;@14F4F
	mov	si, word ptr [si+MESSAGE_FRAGMENTS]	;@14F51
	push	cs	;@14F55
	call	EXPAND_MESSAGE	;@14F56
@@4:	pop	ds	;@14F59
	pop	si	;@14F5A
	jmp	EXPAND_MESSAGE	;@14F5B
SEG3	ends

SEG4	segment para public 'CODE'
	assume	cs:SEG4

; PRINT_TOTALS: reached by a jump from start once the command line is parsed: every file assembled
; (ASSEMBLE_FILE_SETS); then, when more than one file was assembled and the banner was printed
; (CONSOLE_FLAGS bit 0), the totals: "Files assembled", "Fatal errors", "Errors", "Warnings"; then
; the exit (EXIT_PROGRAM).
PRINT_TOTALS:	call	ASSEMBLE_FILE_SETS	;@14F60
	cmp	word ptr ds:[FILES_ASSEMBLED], 1	;@14F63
	jbe	EXIT_PROGRAM	;@14F68
	test	word ptr ds:[CONSOLE_FLAGS], 1	;@14F6A
	je	EXIT_PROGRAM	;@14F70
	push	ds	;@14F72
	pop	es	;@14F73
	mov	di, TOKEN_TABLE	;@14F74
	mov	dx, FILES_ASSEMBLED_TEXT	;@14F77
	mov	cx, word ptr ds:[FILES_ASSEMBLED]	;@14F7A
	call	@@1	;@14F7E
	mov	dx, FATAL_ERRORS_TEXT	;@14F81
	mov	cx, word ptr ds:[TOTAL_FATAL_ERRORS]	;@14F84
	call	@@1	;@14F88
	mov	dx, ERRORS_TEXT	;@14F8B
	mov	cx, word ptr ds:[TOTAL_ERRORS]	;@14F8E
	call	@@1	;@14F92
	mov	dx, WARNINGS_TEXT	;@14F95
	mov	cx, word ptr ds:[TOTAL_WARNINGS]	;@14F98
	call	@@1	;@14F9C
	mov	dx, CRLF_TEXT	;@14F9F
	call	PRINT	;@14FA2
	jmp	short EXIT_PROGRAM	;@14FA5
@@1:	push	cx	;@14FA7
	call	PRINT	;@14FA8
	mov	di, TOKEN_TABLE	;@14FAB
	pop	cx	;@14FAE
	call	PUT_DECIMAL_TEXT	;@14FAF
	mov	dx, TOKEN_TABLE	;@14FB2
	call	PRINT	;@14FB5
	ret	;@14FB8
; FATAL_OUT_OF_MEMORY: "**Fatal** Out of memory" (for the command line's option blocks), then exit code
; 2.
FATAL_OUT_OF_MEMORY:	mov	dx, MSG_FATAL_OUT_OF_MEMORY	;@14FB9
; PRINT_AND_FAIL: print the message DX, then exit code 2.
PRINT_AND_FAIL:	call	PRINT	;@14FBC
; EXIT_FAILURE: exit code 2 ([EXIT_CODE]), then the exit.
EXIT_FAILURE:	mov	byte ptr ds:[EXIT_CODE], 2	;@14FBF
; EXIT_PROGRAM: the exit to DOS with the code [EXIT_CODE] (DOS_EXIT).
EXIT_PROGRAM:	mov	al, byte ptr ds:[EXIT_CODE]	;@14FC4
	jmp	far ptr DOS_EXIT	;@14FC7

; ASSEMBLE_FILE_SETS: assemble each file of the command line's option sets in turn (from
; [FIRST_OPTION_SET]; a set starts with the word 1, its file entries of four zero-ended names each
; start at [set+0Eh] and end with a byte FFh). For each file: the file's error and warning counts
; cleared, the heap set up afresh (FAR_HEAP_INIT), the source, object, listing and xref names
; copied out, the module name (the source's base name, 8 characters, no extension) made at 383Fh,
; the set's flags, passes and symbol length taken, FAR_ASSEMBLE_INIT, the banner unless /t, the
; set's option texts applied (kind 1, the /d, /j, /p and /w lines, through FAR_ASSEMBLE_LINE;
; others, /i paths, through FAR_ADD_INCLUDE_PATH), FAR_ASSEMBLE, the errors and the file's summary
; printed, the totals added to, FAR_ASSEMBLE_DONE, the heap's blocks given back
; (FREE_HEAP_SEGMENTS), and the object file deleted after an error (DELETE_OBJECT_FILE). A fatal
; error before the assembly (heap, ASSEMBLE_INIT or an option text) returns carry set and ends the
; loop (formerly PRINT_FILE_NAMES).
ASSEMBLE_FILE_SETS:	les	di, dword ptr ds:[FIRST_OPTION_SET]	;@14FCC
@@1:	cmp	word ptr es:[di], 1	;@14FD0
	jne	@@3	;@14FD4
	mov	si, word ptr es:[di+OPTSET_FILES]	;@14FD6
@@2:	call	@@4	;@14FDA
	jb	@@3	;@14FDD
	cmp	byte ptr es:[si], 0FFh	;@14FDF
	jne	@@2	;@14FE3
	inc	si	;@14FE5
	mov	di, si	;@14FE6
	jmp	@@1	;@14FE8
@@3:	ret	;@14FEA
@@4:	cmp	byte ptr es:[si], 0FFh	;@14FEB
	jne	@@5	;@14FEF
	ret	;@14FF1
@@5:	push	di	;@14FF2
	push	es	;@14FF3
	push	di	;@14FF4
	push	es	;@14FF5
	push	si	;@14FF6
	mov	word ptr ds:[FILE_ERROR_COUNT], 0	;@14FF7
	mov	word ptr ds:[FILE_WARNING_COUNT], 0	;@14FFD
	mov	word ptr ds:[SOURCE_NAME_PTR], SOURCE_FILE_NAME	;@15003
	mov	byte ptr ds:[DELETE_OBJECT_FILE], 0	;@15009
	and	word ptr ds:[CONSOLE_FLAGS], -3	;@1500E
	call	far ptr FAR_HEAP_INIT	;@15013
	jae	@@6	;@15018
	pop	si	;@1501A
	pop	es	;@1501B
	pop	di	;@1501C
	push	si	;@1501D
	call	FATAL_EXIT_MESSAGE	;@1501E
	mov	al, 2	;@15021
	call	NOTE_EXIT_CODE	;@15023
	stc	;@15026
	jmp	@@22	;@15027
@@6:	pop	si	;@1502A
	pop	ds	;@1502B
	push	ss	;@1502C
	pop	es	;@1502D
	mov	di, SOURCE_FILE_NAME	;@1502E
	call	COPY_STRING_Z	;@15031
	mov	di, OBJECT_FILE_NAME	;@15034
	call	COPY_STRING_Z	;@15037
	mov	di, LIST_FILE_NAME	;@1503A
	call	COPY_STRING_Z	;@1503D
	mov	di, XREF_FILE_NAME	;@15040
	call	COPY_STRING_Z	;@15043
	push	ds	;@15046
	push	si	;@15047
	push	ss	;@15048
	pop	ds	;@15049
	mov	si, SOURCE_FILE_NAME	;@1504A
	call	FILE_NAME_PART	;@1504D
	mov	cx, 4	;@15050
	mov	di, XREF_FILE_NAME+050h	;@15053
	rep movsw	;@15056
	xor	al, al	;@15058
	stosb	;@1505A
	mov	si, XREF_FILE_NAME+050h	;@1505B
	call	FIND_EXTENSION	;@1505E
	mov	byte ptr [si], 0	;@15061
	pop	si	;@15064
	pop	es	;@15065
	pop	di	;@15066
	push	si	;@15067
	mov	bx, word ptr es:[di+OPTSET_HASH]	;@15068
	mov	ax, word ptr es:[di+OPTSET_FLAGS]	;@1506C
	mov	word ptr ds:[OPTION_FLAGS], ax	;@15070
	mov	ax, word ptr es:[di+OPTSET_PASSES]	;@15073
	mov	word ptr ds:[PASSES_LEFT], ax	;@15077
	mov	word ptr ds:[MAX_PASSES], ax	;@1507A
	mov	ax, word ptr es:[di+OPTSET_SIGLEN]	;@1507D
	mov	word ptr ds:[SIGNIFICANT_LENGTH], ax	;@15081
	mov	word ptr ds:[MAX_RECORDED_ERRORS], 64h	;@15084
	mov	word ptr ds:[MAX_RECORDED_MESSAGES], 0FFFFh	;@1508A
	push	ss	;@15090
	pop	es	;@15091
	mov	di, BANNER_TEXT	;@15092
	xor	dh, dh	;@15095
	dec	word ptr ds:[SOURCE_FILE_COUNT]	;@15097
	jne	@@7	;@1509B
	or	dh, 2	;@1509D
@@7:	cmp	word ptr ds:[LISTING_FILE_COUNT], 0	;@150A0
	jne	@@8	;@150A5
	or	dh, 1	;@150A7
@@8:	cmp	byte ptr ds:[LIST_FILE_NAME], 0	;@150AA
	je	@@9	;@150AF
	dec	word ptr ds:[LISTING_FILE_COUNT]	;@150B1
@@9:	push	es	;@150B5
	mov	ax, 5920h	;@150B6
	mov	word ptr ds:[EXPR_STACK_LIMIT], ax	;@150B9
	mov	ax, 205h	;@150BC
	call	far ptr FAR_ASSEMBLE_INIT	;@150BF
	pop	es	;@150C4
	mov	byte ptr ds:[ASSEMBLY_ACTIVE], 1	;@150C5
	jae	@@10	;@150CA
	call	FATAL_EXIT_MESSAGE	;@150CC
	mov	al, 2	;@150CF
	call	NOTE_EXIT_CODE	;@150D1
	stc	;@150D4
	jmp	@@20	;@150D5
@@10:	test	word ptr ds:[OPTION_FLAGS], 400h	;@150D8
	jne	@@11	;@150DE
	call	PRINT_BANNER	;@150E0
@@11:	pop	si	;@150E3
	pop	es	;@150E4
	pop	di	;@150E5
	push	di	;@150E6
	push	es	;@150E7
	push	si	;@150E8
	lea	si, [di+OPTSET_TEXT]	;@150E9
	push	es	;@150EC
	pop	ds	;@150ED
@@12:	cmp	si, word ptr es:[di+OPTSET_FILES]	;@150EE
	jae	@@15	;@150F2
	lodsb	;@150F4
	push	ds	;@150F5
	push	es	;@150F6
	push	di	;@150F7
	push	ax	;@150F8
	push	ss	;@150F9
	pop	es	;@150FA
	mov	di, LINE_BUFFER	;@150FB
	mov	dx, di	;@150FE
	call	COPY_STRING_Z	;@15100
	push	ss	;@15103
	pop	ds	;@15104
	pop	ax	;@15105
	push	si	;@15106
	cmp	al, 1	;@15107
	je	@@13	;@15109
	mov	byte ptr ds:[OPTION_SWITCH_TEXT+1], 49h	;@1510B
	call	far ptr FAR_ADD_INCLUDE_PATH	;@15110
	jmp	short @@14	;@15115
@@13:	mov	byte ptr ds:[OPTION_SWITCH_TEXT+1], 44h	;@15117
	mov	di, dx	;@1511C
	call	far ptr FAR_ASSEMBLE_LINE	;@1511E
@@14:	pop	si	;@15123
	pop	di	;@15124
	pop	es	;@15125
	pop	ds	;@15126
	jae	@@12	;@15127
	mov	ax, ss	;@15129
	mov	ds, ax	;@1512B
	mov	es, ax	;@1512D
	call	@@23	;@1512F
	mov	dx, MSG_ERROR_OCCURRED	;@15132
	call	PRINT	;@15135
	mov	al, byte ptr ds:[SWITCH_CHAR]	;@15138
	mov	byte ptr ds:[OPTION_SWITCH_TEXT], al	;@1513B
	mov	byte ptr ds:[OPTION_SWITCH_TEXT+2], 0	;@1513E
	mov	dx, OPTION_SWITCH_TEXT	;@15143
	call	PRINT	;@15146
	mov	dx, LIST_FILE_NAME	;@15149
	call	PRINT	;@1514C
	mov	dx, COLON_TEXT	;@1514F
	call	PRINT	;@15152
	call	FATAL_EXIT_MESSAGE	;@15155
	mov	dx, CRLF_TEXT	;@15158
	call	PRINT	;@1515B
	stc	;@1515E
	jmp	short @@20	;@1515F
@@15:	mov	ax, ss	;@15161
	mov	ds, ax	;@15163
	mov	es, ax	;@15165
	mov	byte ptr ds:[ASSEMBLY_FATAL], 0	;@15167
	mov	bx, SOURCE_FILE_NAME	;@1516C
	mov	dx, OBJECT_FILE_NAME	;@1516F
	mov	si, LIST_FILE_NAME	;@15172
	mov	di, XREF_FILE_NAME	;@15175
	cmp	byte ptr [si], 0	;@15178
	jne	@@16	;@1517B
	mov	byte ptr [di], 0	;@1517D
@@16:	mov	cx, XREF_FILE_NAME+050h	;@15180
	call	far ptr FAR_ASSEMBLE	;@15183
	jae	@@17	;@15188
	mov	byte ptr ds:[ASSEMBLY_FATAL], 1	;@1518A
	mov	byte ptr ds:[ASSEMBLY_FAILED], 1	;@1518F
@@17:	call	@@23	;@15194
	cmp	byte ptr ds:[ASSEMBLY_FATAL], 1	;@15197
	jne	@@18	;@1519C
	call	PRINT_BANNER	;@1519E
	call	FATAL_EXIT_MESSAGE	;@151A1
	inc	word ptr ds:[TOTAL_FATAL_ERRORS]	;@151A4
@@18:	test	word ptr ds:[CONSOLE_FLAGS], 2	;@151A8
	je	@@19	;@151AE
	mov	dx, CRLF_TEXT	;@151B0
	call	PRINT	;@151B3
@@19:	inc	word ptr ds:[FILES_ASSEMBLED]	;@151B6
	mov	ax, word ptr ds:[FILE_ERROR_COUNT]	;@151BA
	add	word ptr ds:[TOTAL_ERRORS], ax	;@151BD
	mov	ax, word ptr ds:[FILE_WARNING_COUNT]	;@151C1
	add	word ptr ds:[TOTAL_WARNINGS], ax	;@151C4
	clc	;@151C8
@@20:	pushf	;@151C9
	call	far ptr FAR_ASSEMBLE_DONE	;@151CA
	mov	byte ptr ds:[ASSEMBLY_ACTIVE], 0	;@151CF
	call	far ptr FREE_HEAP_SEGMENTS	;@151D4
	cmp	byte ptr ds:[DELETE_OBJECT_FILE], 1	;@151D9
	jne	@@21	;@151DE
	mov	dx, OBJECT_FILE_NAME	;@151E0
	call	far ptr DOS_DELETE	;@151E3
@@21:	popf	;@151E8
@@22:	pop	si	;@151E9
	pop	es	;@151EA
	pop	di	;@151EB
	mov	word ptr ds:[SOURCE_NAME_PTR], 0	;@151EC
	ret	;@151F2
@@23:	call	far ptr FAR_REPORT_ERRORS	;@151F3
	test	word ptr ds:[CONSOLE_FLAGS], 2	;@151F8
	je	@@26	;@151FE
	mov	dx, ERROR_MESSAGES_TEXT	;@15200
	call	PRINT	;@15203
	mov	cx, word ptr ds:[FILE_ERROR_COUNT]	;@15206
	call	@@27	;@1520A
	mov	dx, WARNING_MESSAGES_TEXT	;@1520D
	call	PRINT	;@15210
	mov	cx, word ptr ds:[FILE_WARNING_COUNT]	;@15213
	call	@@27	;@15217
	mov	dx, PASSES_TEXT	;@1521A
	call	PRINT	;@1521D
	mov	cx, word ptr ds:[MAX_PASSES]	;@15220
	sub	cx, word ptr ds:[PASSES_LEFT]	;@15224
	call	@@27	;@15228
	mov	dx, REMAINING_MEMORY_TEXT	;@1522B
	call	PRINT	;@1522E
	call	far ptr FAR_FREE_ALL_POOLS	;@15231
	cmp	ax, 0FFFh	;@15236
	ja	@@24	;@15239
	mov	cl, 4	;@1523B
	shl	ax, cl	;@1523D
	mov	dx, BYTES_TEXT	;@1523F
	jmp	short @@25	;@15242
@@24:	mov	cl, 6	;@15244
	shr	ax, cl	;@15246
	mov	dx, KB_TEXT	;@15248
@@25:	push	dx	;@1524B
	mov	cx, ax	;@1524C
	mov	di, ds	;@1524E
	mov	es, di	;@15250
	mov	di, LIST_FILE_NAME	;@15252
	mov	dx, di	;@15255
	call	PUT_DECIMAL_TEXT	;@15257
	call	PRINT	;@1525A
	pop	dx	;@1525D
	call	PRINT	;@1525E
@@26:	ret	;@15261
@@27:	jcxz	@@28	;@15262
	mov	dx, ds	;@15264
	mov	es, dx	;@15266
	mov	di, LIST_FILE_NAME	;@15268
	mov	dx, di	;@1526B
	call	PUT_DECIMAL_TEXT	;@1526D
	call	PRINT	;@15270
	ret	;@15273
@@28:	mov	dx, NONE_TEXT	;@15274
	call	PRINT	;@15277
	ret	;@1527A

; PRINT_MESSAGE_LINE: the banner and file line (PRINT_BANNER, each once), the message BX expanded
; (EXPAND_MESSAGE, into TOKEN_TABLE), a new line; far. CX says what it counts: -1 nothing; bit 15
; set a warning (FILE_WARNING_COUNT); otherwise an error: exit code at least 1, FILE_ERROR_COUNT
; one more, and DELETE_OBJECT_FILE set unless CX AND 7FFh is 24h. REPORT_ERRORS reaches it through
; the near stub at 0F9C3h (FAR_REPORT_ERRORS passes that stub's offset, 13h).
PRINT_MESSAGE_LINE:	push	es	;@1527B
	push	ds	;@1527C
	pop	es	;@1527D
	push	cx	;@1527E
	push	bx	;@1527F
	call	PRINT_BANNER	;@15280
	pop	si	;@15283
	mov	di, TOKEN_TABLE	;@15284
	push	di	;@15287
	call	far ptr EXPAND_MESSAGE	;@15288
	xor	al, al	;@1528D
	stosb	;@1528F
	pop	dx	;@15290
	call	PRINT	;@15291
	mov	dx, CRLF_TEXT	;@15294
	call	PRINT	;@15297
	pop	cx	;@1529A
	cmp	cx, -1	;@1529B
	je	@@1	;@1529E
	test	cx, 8000h	;@152A0
	je	@@2	;@152A4
	inc	word ptr ds:[FILE_WARNING_COUNT]	;@152A6
@@1:	clc	;@152AA
	pop	es	;@152AB
	retf	;@152AC
@@2:	mov	al, 1	;@152AD
	call	NOTE_EXIT_CODE	;@152AF
	inc	word ptr ds:[FILE_ERROR_COUNT]	;@152B2
	and	cx, 7FFh	;@152B6
	cmp	cx, 24h	;@152BA
	je	@@1	;@152BD
	mov	byte ptr ds:[DELETE_OBJECT_FILE], 1	;@152BF
	jmp	@@1	;@152C4

; TO_UPPER: AL in upper case.
TO_UPPER:	cmp	al, 61h	;@152C6
	jb	@@1	;@152C8
	cmp	al, 7Ah	;@152CA
	ja	@@1	;@152CC
	sub	al, 20h	;@152CE
@@1:	ret	;@152D0

; STRING_LENGTH: CX = the length of the zero-ended string at ES:DI.
STRING_LENGTH:	push	di	;@152D1
	push	di	;@152D2
	xor	al, al	;@152D3
	mov	cx, 0FFFFh	;@152D5
	repne scasb	;@152D8
	dec	di	;@152DA
	pop	ax	;@152DB
	sub	di, ax	;@152DC
	mov	cx, di	;@152DE
	pop	di	;@152E0
	ret	;@152E1

; COPY_STRING_Z: copy the zero-ended string at SI to DI, with its zero.
COPY_STRING_Z:	lodsb	;@152E2
	stosb	;@152E3
	or	al, al	;@152E4
	jne	COPY_STRING_Z	;@152E6
	ret	;@152E8

; FIND_CHAR: SI moved to the first character AL in the zero-ended string at SI (to its ending zero
; when AL is 0); when AL is not in it, SI is left where it was. AX kept. The flags give no useful
; result (zero flag clear after a find, from the DEC SI; set when not found); no caller tests
; them.
FIND_CHAR:	push	ax	;@152E9
	push	si	;@152EA
	mov	ah, al	;@152EB
@@1:	lodsb	;@152ED
	cmp	al, ah	;@152EE
	je	@@2	;@152F0
	or	al, al	;@152F2
	jne	@@1	;@152F4
	pop	si	;@152F6
	pop	ax	;@152F7
	ret	;@152F8
@@2:	dec	si	;@152F9
	pop	ax	;@152FA
	pop	ax	;@152FB
	ret	;@152FC

; MATCH_PREFIX: zero flag when the text at SI, up to and including its first zero or character AL,
; is the same as the text at ES:DI (ES:DI must have that ending character at the same place: with
; AL = ".", "FOO.ASM" matches "FOO.OBJ", while "FOO" matches neither "FOOBAR" nor "FOO.OBJ"). AH =
; the AL passed; SI and DI changed. PRINT_BANNER uses it to leave out the object name when that
; name is the source name (directories included) up to and including its first ".".
MATCH_PREFIX:	mov	ah, al	;@152FD
@@1:	lodsb	;@152FF
	or	al, al	;@15300
	je	@@2	;@15302
	cmp	al, ah	;@15304
	je	@@2	;@15306
	cmp	al, byte ptr es:[di]	;@15308
	jne	@@2	;@1530B
	inc	di	;@1530D
	jmp	@@1	;@1530E
@@2:	cmp	al, byte ptr es:[di]	;@15310
	ret	;@15313

; PUT_DECIMAL_TEXT: CX (unsigned) in decimal at ES:DI, without leading zeros (at least one digit),
; zero-ended; AX and DI kept, CX changed.
PUT_DECIMAL_TEXT:	push	ax	;@15314
	push	si	;@15315
	push	di	;@15316
	mov	ah, 30h	;@15317
	mov	si, 2710h	;@15319
	call	@@1	;@1531C
	mov	si, 3E8h	;@1531F
	call	@@1	;@15322
	mov	si, 64h	;@15325
	call	@@1	;@15328
	mov	si, 0Ah	;@1532B
	call	@@1	;@1532E
	mov	si, 1	;@15331
	mov	ah, 0FFh	;@15334
	call	@@1	;@15336
	xor	al, al	;@15339
	stosb	;@1533B
	pop	di	;@1533C
	pop	si	;@1533D
	pop	ax	;@1533E
	ret	;@1533F
@@1:	mov	al, 2Fh	;@15340
@@2:	inc	al	;@15342
	sub	cx, si	;@15344
	jae	@@2	;@15346
	add	cx, si	;@15348
	cmp	al, ah	;@1534A
	je	@@3	;@1534C
	mov	ah, 0FFh	;@1534E
	stosb	;@15350
@@3:	ret	;@15351

; IS_PATH_SEPARATOR: zero flag when AL is "\" or ":".
IS_PATH_SEPARATOR:	cmp	al, 5Ch	;@15352
	je	@@1	;@15354
	cmp	al, 3Ah	;@15356
@@1:	ret	;@15358

; FILE_NAME_PART, FIND_EXTENSION: SI at the name after a path's directories; then at its ".".
FILE_NAME_PART:	push	cx	;@15359
	push	di	;@1535A
	push	es	;@1535B
	mov	ax, ds	;@1535C
	mov	es, ax	;@1535E
	mov	di, si	;@15360
	xor	al, al	;@15362
	mov	cx, 0FFFFh	;@15364
	repne scasb	;@15367
	dec	di	;@15369
	std	;@1536A
	xchg	si, di	;@1536B
@@1:	lodsb	;@1536D
	call	IS_PATH_SEPARATOR	;@1536E
	je	@@2	;@15371
	cmp	si, di	;@15373
	jae	@@1	;@15375
	dec	si	;@15377
@@2:	inc	si	;@15378
	inc	si	;@15379
	cld	;@1537A
	pop	es	;@1537B
	pop	di	;@1537C
	pop	cx	;@1537D
	ret	;@1537E
FIND_EXTENSION:	lodsb	;@1537F
	or	al, al	;@15380
	je	@@1	;@15382
	cmp	al, 2Eh	;@15384
	jne	FIND_EXTENSION	;@15386
@@1:	dec	si	;@15388
	ret	;@15389

; PRINT, PRINT_CS, PRINT_STRING: write the zero-ended string at DX (in DS, or in CS) to the
; standard output.
PRINT:	push	es	;@1538A
	push	ds	;@1538B
	pop	es	;@1538C
	call	PRINT_STRING	;@1538D
	pop	es	;@15390
	ret	;@15391
PRINT_CS:	push	es	;@15392
	push	cs	;@15393
	pop	es	;@15394
	call	PRINT_STRING	;@15395
	pop	es	;@15398
	ret	;@15399
PRINT_STRING:	push	di	;@1539A
	mov	di, dx	;@1539B
	call	STRING_LENGTH	;@1539D
	mov	bx, 1	;@153A0
	mov	ax, es	;@153A3
	call	far ptr DOS_WRITE	;@153A5
	pop	di	;@153AA
	ret	;@153AB

; NOTE_EXIT_CODE: raise the exit code [1Dh] to AL.
NOTE_EXIT_CODE:	cmp	al, byte ptr ds:[EXIT_CODE]	;@153AC
	jbe	@@1	;@153B0
	mov	byte ptr ds:[EXIT_CODE], al	;@153B2
@@1:	ret	;@153B5

; FATAL_EXIT_MESSAGE: the fatal error [FATAL_ERROR_CODE]'s message (the table at FATAL_MESSAGE_TABLE); exit code 2.
FATAL_EXIT_MESSAGE:	push	ss	;@153B6
	pop	es	;@153B7
	mov	al, byte ptr ss:[FATAL_ERROR_CODE]	;@153B8
	cmp	al, 0Eh	;@153BC
	jb	@@1	;@153BE
	xor	al, al	;@153C0
@@1:	mov	bl, al	;@153C2
	xor	bh, bh	;@153C4
	shl	bx, 1	;@153C6
	mov	dx, word ptr [bx+FATAL_MESSAGE_TABLE]	;@153C8
	call	PRINT	;@153CC
	mov	al, 2	;@153CF
	call	NOTE_EXIT_CODE	;@153D1
	stc	;@153D4
	ret	;@153D5

; PRINT_BANNER: the banner (once), then "Assembling file:" with the source and object names.
PRINT_BANNER:	push	ds	;@153D6
	pop	es	;@153D7
	test	word ptr ds:[CONSOLE_FLAGS], 1	;@153D8
	jne	@@1	;@153DE
	or	word ptr ds:[CONSOLE_FLAGS], 1	;@153E0
	mov	dx, BANNER_TEXT	;@153E5
	call	PRINT	;@153E8
	mov	dx, COPYRIGHT_TEXT	;@153EB
	call	PRINT	;@153EE
@@1:	cmp	word ptr ds:[SOURCE_NAME_PTR], 0	;@153F1
	je	@@3	;@153F6
	test	word ptr ds:[CONSOLE_FLAGS], 2	;@153F8
	jne	@@3	;@153FE
	or	word ptr ds:[CONSOLE_FLAGS], 2	;@15400
	mov	dx, CRLF_TEXT	;@15405
	call	PRINT	;@15408
	mov	dx, ASSEMBLING_FILE_TEXT	;@1540B
	call	PRINT	;@1540E
	mov	dx, word ptr ds:[SOURCE_NAME_PTR]	;@15411
	call	PRINT	;@15415
	mov	si, word ptr ds:[SOURCE_NAME_PTR]	;@15418
	mov	di, OBJECT_FILE_NAME	;@1541C
	mov	al, 2Eh	;@1541F
	call	MATCH_PREFIX	;@15421
	je	@@2	;@15424
	cmp	byte ptr ds:[OBJECT_FILE_NAME], 0	;@15426
	je	@@2	;@1542B
	mov	dx, TO_TEXT	;@1542D
	call	PRINT	;@15430
	mov	dx, OBJECT_FILE_NAME	;@15433
	call	PRINT	;@15436
@@2:	mov	dx, CRLF_TEXT	;@15439
	call	PRINT	;@1543C
@@3:	ret	;@1543F

; WRITE_OUT_LINE: DI-1 characters at BX written to the standard output, then a new line (%OUT).
WRITE_OUT_LINE:	mov	dx, bx	;@15440
	mov	bx, 1	;@15442
	mov	ax, ds	;@15445
	mov	cx, di	;@15447
	dec	cx	;@15449
	call	far ptr DOS_WRITE	;@1544A
	mov	dx, CRLF_TEXT	;@1544F
	call	PRINT	;@15452
	retf	;@15455

; The fatal messages of the command line and the help screen, printed from CS (PRINT_CS).
MSG_INVALID_COMMAND_LINE	db	'**Fatal** Invalid command line', 0Dh, 0Ah, 0	;@15456
MSG_BAD_SWITCH	db	'**Fatal** Bad switch: ', 0	;@15477
MSG_SWITCH_CRLF	db	0Dh, 0Ah, 0	;@1548E
MSG_MISSING_SWITCH	db	'**Fatal** Missing switch character', 0Dh, 0Ah, 0	;@15491
MSG_INVALID_NUMBER	db	'**Fatal** Invalid number after ', 0	;@154B6
MSG_INVALID_ARGUMENT	db	'**Fatal** Invalid argument after ', 0	;@154D6
MSG_CANT_FIND_FILE	db	"**Fatal** Can't find @file ", 0	;@154F8
MSG_HELP	db	'Syntax:  TASM [options] source [,object] [,listing] [,xref]', 0Dh, 0Ah	;@15514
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
start:	cld	;@15A3D
	mov	ax, SEG5	;@15A3E
	mov	ds, ax	;@15A41
	cli	;@15A43
	mov	ss, ax	;@15A44
	mov	sp, STACK_TOP	;@15A46
	sti	;@15A49
	mov	bx, 81h	;@15A4A
	mov	word ptr ds:[COMMAND_TAIL_PTR], bx	;@15A4D
	mov	word ptr ds:[PSP_SEGMENT], es	;@15A51
	add	bl, byte ptr es:[PSP_TAIL_LENGTH]	;@15A55
	mov	byte ptr es:[bx], 0	;@15A5A
	mov	word ptr ds:[ENVIRONMENT_SEGMENT], 0	;@15A5E
	mov	ah, 30h	;@15A64
	int	21h	;@15A66
	cmp	al, 3	;@15A68
	jb	@@2	;@15A6A
	mov	ax, word ptr es:[PSP_ENV]	;@15A6C
	mov	word ptr ds:[ENVIRONMENT_SEGMENT], ax	;@15A70
	push	ds	;@15A73
	mov	ds, ax	;@15A74
	xor	si, si	;@15A76
@@1:	xor	al, al	;@15A78
	call	FIND_CHAR	;@15A7A
	inc	si	;@15A7D
	cmp	byte ptr [si], 0	;@15A7E
	jne	@@1	;@15A81
	inc	si	;@15A83
	inc	si	;@15A84
	inc	si	;@15A85
	pop	ds	;@15A86
	mov	word ptr ds:[PROGRAM_PATH_OFFSET], si	;@15A87
@@2:	push	ss	;@15A8B
	pop	es	;@15A8C
	push	es	;@15A8D
	call	far ptr DOS_INIT	;@15A8E
	pop	es	;@15A93
	call	RESPONSE_INIT	;@15A94
	call	OPTION_SETS_INIT	;@15A97
	jmp	short @@3	;@15A9A
@@3:	call	PARSE_COMMAND_LINE	;@15A9C
	jb	@@5	;@15A9F
	cmp	word ptr ds:[SOURCE_FILE_COUNT], 0	;@15AA1
	je	@@4	;@15AA6
	mov	cl, 4	;@15AA8
	mov	ax, word ptr ds:[OPTION_BLOCK_END]	;@15AAA
	sub	ax, word ptr ds:[FIRST_OPTION_SET]	;@15AAD
	add	ax, 12h	;@15AB1
	shr	ax, cl	;@15AB4
	mov	cx, ax	;@15AB6
	mov	ax, word ptr ds:[FIRST_OPTION_SET+2]	;@15AB8
	push	es	;@15ABB
	call	far ptr DOS_RESIZE_SEGMENT	;@15ABC
	pop	es	;@15AC1
	jmp	PRINT_TOTALS	;@15AC2
@@4:	call	PRINT_BANNER	;@15AC5
	mov	dx, offset MSG_HELP	;@15AC8
	call	PRINT_CS	;@15ACB
	jmp	EXIT_PROGRAM	;@15ACE
@@5:	call	PRINT_BANNER	;@15AD1
	mov	dx, offset MSG_INVALID_COMMAND_LINE	;@15AD4
	call	PRINT_CS	;@15AD7
	jmp	EXIT_FAILURE	;@15ADA

; TO_LOWER: AL in lower case.
TO_LOWER:	cmp	al, 41h	;@15ADD
	jb	@@1	;@15ADF
	cmp	al, 5Ah	;@15AE1
	ja	@@1	;@15AE3
	add	al, 20h	;@15AE5
@@1:	ret	;@15AE7

; COPY_STRING_3: copy the zero-ended string at SI to DI, with its zero; unlike COPY_STRING_Z, SI
; and DI are kept.
COPY_STRING_3:	push	si	;@15AE8
	push	di	;@15AE9
@@1:	lodsb	;@15AEA
	stosb	;@15AEB
	or	al, al	;@15AEC
	jne	@@1	;@15AEE
	pop	di	;@15AF0
	pop	si	;@15AF1
	ret	;@15AF2

; APPEND_OPTION_TEXT: the zero-ended text at SI appended to the end of the zero-ended text at DI
; (COPY_STRING_3); AX, SI and DI kept.
APPEND_OPTION_TEXT:	push	ax	;@15AF3
	push	si	;@15AF4
	push	di	;@15AF5
	xchg	si, di	;@15AF6
	xor	al, al	;@15AF8
	call	FIND_CHAR	;@15AFA
	xchg	si, di	;@15AFD
	call	COPY_STRING_3	;@15AFF
	pop	di	;@15B02
	pop	si	;@15B03
	pop	ax	;@15B04
	ret	;@15B05

; IS_SWITCH_CHAR: zero flag when AL is "-" or "/" (the one used is noted at [SWITCH_CHAR]).
IS_SWITCH_CHAR:	cmp	al, 2Dh	;@15B06
	je	@@1	;@15B08
	cmp	al, 2Fh	;@15B0A
	je	@@1	;@15B0C
	ret	;@15B0E
@@1:	mov	byte ptr ds:[SWITCH_CHAR], al	;@15B0F
	ret	;@15B12

; HAS_WILDCARD: zero flag when the name at SI has a "?" or "*".
HAS_WILDCARD:	push	si	;@15B13
@@1:	lodsb	;@15B14
	or	al, al	;@15B15
	je	@@3	;@15B17
	cmp	al, 3Fh	;@15B19
	je	@@2	;@15B1B
	cmp	al, 2Ah	;@15B1D
	jne	@@1	;@15B1F
@@2:	pop	si	;@15B21
	ret	;@15B22
@@3:	inc	al	;@15B23
	pop	si	;@15B25
	ret	;@15B26

; IS_DIRECTORY_NAME, MAKE_FILE_NAME, DEFAULT_EXTENSION, START_FILE_SET, END_OPTION_SET,
; ADD_SOURCE_NAME, ADD_FILE_NAMES: parts of PARSE_COMMAND_LINE; all but the first have their
; own comments below. IS_DIRECTORY_NAME: zero flag when the file name at SI names a directory: it
; ends in "\" or ":", or DOS_OPEN of it (with AL, here the name's last character, as the open
; mode) fails with error 5 (access denied); a file that opens is closed again (zero flag clear).
; An empty name gives AL = 1, zero flag clear, carry set. PARSE_COMMAND_LINE uses it to turn a
; directory given for the object, listing or xref file into "dir\*" (formerly SPLIT_FILE_LIST).
IS_DIRECTORY_NAME:	cmp	byte ptr [si], 0	;@15B27
	je	@@4	;@15B2A
	push	dx	;@15B2C
	push	si	;@15B2D
@@1:	lodsb	;@15B2E
	or	al, al	;@15B2F
	jne	@@1	;@15B31
	dec	si	;@15B33
	dec	si	;@15B34
	lodsb	;@15B35
	pop	si	;@15B36
	call	IS_PATH_SEPARATOR	;@15B37
	je	@@3	;@15B3A
	mov	dx, si	;@15B3C
	call	far ptr DOS_OPEN	;@15B3E
	jb	@@2	;@15B43
	call	far ptr DOS_CLOSE	;@15B45
	xor	ax, ax	;@15B4A
@@2:	cmp	ax, 5	;@15B4C
@@3:	pop	dx	;@15B4F
	ret	;@15B50
@@4:	xor	al, al	;@15B51
	inc	al	;@15B53
	stc	;@15B55
	ret	;@15B56

; FILL_WILDCARDS: the name pattern at SI written to DI with its wildcards filled from the name at
; BX: a drive ("x:") copied first; "?" takes BX's next character; "*" takes BX's characters up to
; its "." or its end; any other character is copied and BX steps one character on; the result
; zero-ended. MAKE_FILE_NAME uses it to make "*.OBJ" and the like into a name from the source's
; (formerly WILDCARD_SCAN).
FILL_WILDCARDS:	cmp	byte ptr [si], 0	;@15B57
	je	@@1	;@15B5A
	cmp	byte ptr [si+1], 3Ah	;@15B5C
	jne	@@1	;@15B60
	movsb	;@15B62
	movsb	;@15B63
@@1:	lodsb	;@15B64
	or	al, al	;@15B65
	je	@@6	;@15B67
	cmp	al, 3Fh	;@15B69
	je	@@2	;@15B6B
	cmp	al, 2Ah	;@15B6D
	je	@@3	;@15B6F
	stosb	;@15B71
	cmp	byte ptr [bx], 0	;@15B72
	je	@@1	;@15B75
	inc	bx	;@15B77
	jmp	@@1	;@15B78
@@2:	mov	al, byte ptr [bx]	;@15B7A
	inc	bx	;@15B7C
	stosb	;@15B7D
	jmp	@@1	;@15B7E
@@3:	xchg	si, bx	;@15B80
@@4:	lodsb	;@15B82
	or	al, al	;@15B83
	je	@@5	;@15B85
	cmp	al, 2Eh	;@15B87
	je	@@5	;@15B89
	stosb	;@15B8B
	jmp	@@4	;@15B8C
@@5:	xchg	si, bx	;@15B8E
	dec	bx	;@15B90
	jmp	@@1	;@15B91
@@6:	xor	al, al	;@15B93
	stosb	;@15B95
	ret	;@15B96
; MAKE_FILE_NAME: the file name pattern SI (the object, listing or xref field of the command line)
; copied to DI; then the name part of the copy, after its directories (FILE_NAME_PART), rewritten
; from the pattern's name part with its wildcards filled from the name part of the source name BX
; (FILL_WILDCARDS): "dir\*" with the source "x\FOO.ASM" gives "dir\FOO".
MAKE_FILE_NAME:	push	si	;@15B97
	push	di	;@15B98
@@1:	lodsb	;@15B99
	stosb	;@15B9A
	or	al, al	;@15B9B
	jne	@@1	;@15B9D
	pop	di	;@15B9F
	pop	si	;@15BA0
	call	FILE_NAME_PART	;@15BA1
	push	si	;@15BA4
	mov	si, di	;@15BA5
	call	FILE_NAME_PART	;@15BA7
	mov	di, si	;@15BAA
	mov	si, bx	;@15BAC
	call	FILE_NAME_PART	;@15BAE
	mov	bx, si	;@15BB1
	pop	si	;@15BB3
	call	FILL_WILDCARDS	;@15BB4
	ret	;@15BB7

; DEFAULT_EXTENSION: the extension SI added to the file name DI when it is not empty and has none.
DEFAULT_EXTENSION:	cmp	byte ptr [di], 0	;@15BB8
	je	@@3	;@15BBB
	push	si	;@15BBD
	push	di	;@15BBE
	xchg	si, di	;@15BBF
	call	FILE_NAME_PART	;@15BC1
	call	FIND_EXTENSION	;@15BC4
	cmp	byte ptr [si], 0	;@15BC7
	jne	@@2	;@15BCA
	xchg	si, di	;@15BCC
@@1:	lodsb	;@15BCE
	stosb	;@15BCF
	or	al, al	;@15BD0
	jne	@@1	;@15BD2
@@2:	pop	di	;@15BD4
	pop	si	;@15BD5
@@3:	ret	;@15BD6

; DEFAULT_OPTIONS: TASM.CFG read, the default file names and options set.
DEFAULT_OPTIONS:	call	READ_CONFIG	;@15BD7
	mov	si, STAR_NAME	;@15BDA
	mov	di, NAME_BUFFER	;@15BDD
	call	COPY_STRING_3	;@15BE0
	mov	si, EMPTY_TEXT	;@15BE3
	mov	di, NAME_BUFFER+0400h	;@15BE6
	call	COPY_STRING_3	;@15BE9
	mov	si, EMPTY_TEXT	;@15BEC
	mov	di, NUMBER_BUFFER	;@15BEF
	call	COPY_STRING_3	;@15BF2
	ret	;@15BF5

; IS_ARG_SEPARATOR, IS_NAME_END: AL ends an argument (blank, ",", ";", "=", "+", or a switch
; character), or a name in one.
IS_ARG_SEPARATOR:	cmp	al, 20h	;@15BF6
	ja	@@1	;@15BF8
	cmp	al, al	;@15BFA
	ret	;@15BFC
@@1:	push	cx	;@15BFD
	push	di	;@15BFE
	mov	di, ARG_SEPARATORS	;@15BFF
	mov	cx, 5	;@15C02
	repne scasb	;@15C05
	je	@@2	;@15C07
	call	IS_SWITCH_CHAR	;@15C09
@@2:	pop	di	;@15C0C
	pop	cx	;@15C0D
	ret	;@15C0E
IS_NAME_END:	cmp	al, 20h	;@15C0F
	jbe	@@1	;@15C11
	push	cx	;@15C13
	push	di	;@15C14
	mov	di, NAME_END_CHARS	;@15C15
	mov	cx, 0Ah	;@15C18
	repne scasb	;@15C1B
	pop	di	;@15C1D
	pop	cx	;@15C1E
	ret	;@15C1F
@@1:	cmp	al, al	;@15C20
	ret	;@15C22

; COPY_ARG_TEXT: the argument's text, up to a byte 20h or below or a character of NAME_END_CHARS
; (IS_NAME_END), copied to the buffer [ARG_TEXT_DEST] points at (ES:DI); when any was copied it is
; zero-ended and AL = 0 (zero flag set); when none, nothing is written and AL = 1 (zero flag
; clear).
COPY_ARG_TEXT:	mov	di, word ptr ds:[ARG_TEXT_DEST]	;@15C23
@@1:	call	PEEK_ARG_CHAR	;@15C27
	call	IS_NAME_END	;@15C2A
	je	@@2	;@15C2D
	call	NEXT_ARG_CHAR	;@15C2F
	stosb	;@15C32
	jmp	@@1	;@15C33
@@2:	cmp	di, word ptr ds:[ARG_TEXT_DEST]	;@15C35
	je	@@3	;@15C39
	mov	byte ptr es:[di], 0	;@15C3B
	xor	al, al	;@15C3F
	ret	;@15C41
@@3:	xor	al, al	;@15C42
	inc	al	;@15C44
	ret	;@15C46
; READ_ARG_TEXT: copy the argument text to [ARG_TEXT_DEST] (ES:DI) up to a "," or any byte 20h or
; below; when any was copied it is zero-ended and AL = 0 (zero flag set); when none, nothing is
; written and AL = 1.
READ_ARG_TEXT:	mov	di, word ptr ds:[ARG_TEXT_DEST]	;@15C47
@@1:	call	PEEK_ARG_CHAR	;@15C4B
	cmp	al, 20h	;@15C4E
	jbe	@@2	;@15C50
	cmp	al, 2Ch	;@15C52
	je	@@2	;@15C54
	call	NEXT_ARG_CHAR	;@15C56
	stosb	;@15C59
	jmp	@@1	;@15C5A
@@2:	cmp	di, word ptr ds:[ARG_TEXT_DEST]	;@15C5C
	je	@@3	;@15C60
	mov	byte ptr es:[di], 0	;@15C62
	xor	al, al	;@15C66
	ret	;@15C68
@@3:	xor	al, al	;@15C69
	inc	al	;@15C6B
	ret	;@15C6D

; SKIP_TO_ARG, SKIP_TO_ARG_2: past the blanks to the next argument, carrying out the options met
; on the way (DO_OPTION after a switch character); AX = 0 at the end of the arguments. SKIP_TO_ARG
; then copies a name (COPY_ARG_TEXT, to [ARG_TEXT_DEST]): AX = 1; when the next character ends a
; name instead, it is taken into ARG_DELIMITER and AX = 3. SKIP_TO_ARG_2 only looks: AX = 3 with
; the character in ARG_DELIMITER (not taken) when it ends a name, else AX = 1 (a name follows).
SKIP_TO_ARG:	call	PEEK_ARG_CHAR	;@15C6E
	or	al, al	;@15C71
	je	@@2	;@15C73
	cmp	al, 20h	;@15C75
	ja	@@1	;@15C77
	call	NEXT_ARG_CHAR	;@15C79
	jmp	SKIP_TO_ARG	;@15C7C
@@1:	call	IS_SWITCH_CHAR	;@15C7E
	je	@@3	;@15C81
	call	COPY_ARG_TEXT	;@15C83
	je	@@4	;@15C86
	call	NEXT_ARG_CHAR	;@15C88
	mov	byte ptr ds:[ARG_DELIMITER], al	;@15C8B
	mov	ax, 3	;@15C8E
	ret	;@15C91
@@2:	mov	ax, 0	;@15C92
	ret	;@15C95
@@3:	call	NEXT_ARG_CHAR	;@15C96
	push	word ptr ds:[ARG_TEXT_DEST]	;@15C99
	call	DO_OPTION	;@15C9D
	pop	word ptr ds:[ARG_TEXT_DEST]	;@15CA0
	jmp	SKIP_TO_ARG	;@15CA4
@@4:	mov	ax, 1	;@15CA6
	ret	;@15CA9
SKIP_TO_ARG_2:	call	PEEK_ARG_CHAR	;@15CAA
	or	al, al	;@15CAD
	je	@@3	;@15CAF
	cmp	al, 20h	;@15CB1
	ja	@@1	;@15CB3
	call	NEXT_ARG_CHAR	;@15CB5
	jmp	SKIP_TO_ARG_2	;@15CB8
@@1:	call	IS_SWITCH_CHAR	;@15CBA
	je	@@2	;@15CBD
	call	IS_NAME_END	;@15CBF
	jne	@@4	;@15CC2
	call	PEEK_ARG_CHAR	;@15CC4
	mov	byte ptr ds:[ARG_DELIMITER], al	;@15CC7
	mov	ax, 3	;@15CCA
	ret	;@15CCD
@@2:	call	NEXT_ARG_CHAR	;@15CCE
	push	word ptr ds:[ARG_TEXT_DEST]	;@15CD1
	call	DO_OPTION	;@15CD5
	pop	word ptr ds:[ARG_TEXT_DEST]	;@15CD8
	jmp	SKIP_TO_ARG_2	;@15CDC
@@3:	mov	ax, 0	;@15CDE
	ret	;@15CE1
@@4:	mov	ax, 1	;@15CE2
	ret	;@15CE5

; PARSE_ARG_NUMBER: AX = the number that comes next in the arguments (after /b, /kh, /ks, /m, /mv,
; /w): decimal, or hexadecimal when it ends in "h" (digits a-f need the "h"), at most 32 digits,
; followed by an argument separator (IS_ARG_SEPARATOR); carry set and AX = 0 when there is no such
; number.
PARSE_ARG_NUMBER:	push	bp	;@15CE6
	sub	sp, 20h	;@15CE7
	mov	bp, sp	;@15CEA
	push	si	;@15CEC
	call	PEEK_ARG_CHAR	;@15CED
	cmp	al, 30h	;@15CF0
	jb	@@8	;@15CF2
	cmp	al, 39h	;@15CF4
	ja	@@8	;@15CF6
	mov	bl, 0Ah	;@15CF8
	xor	si, si	;@15CFA
@@1:	push	si	;@15CFC
	call	PEEK_ARG_CHAR	;@15CFD
	call	TO_LOWER	;@15D00
	call	IS_ARG_SEPARATOR	;@15D03
	pop	si	;@15D06
	je	@@3	;@15D07
	cmp	si, 20h	;@15D09
	jae	@@8	;@15D0C
	cmp	al, 30h	;@15D0E
	jb	@@3	;@15D10
	cmp	al, 39h	;@15D12
	jbe	@@2	;@15D14
	cmp	al, 61h	;@15D16
	jb	@@3	;@15D18
	cmp	al, 66h	;@15D1A
	ja	@@3	;@15D1C
	mov	bl, 10h	;@15D1E
	sub	al, 27h	;@15D20
@@2:	sub	al, 30h	;@15D22
	mov	byte ptr [bp+si], al	;@15D24
	push	si	;@15D26
	call	NEXT_ARG_CHAR	;@15D27
	pop	si	;@15D2A
	inc	si	;@15D2B
	jmp	@@1	;@15D2C
@@3:	mov	byte ptr [bp+si], 0FFh	;@15D2E
	call	PEEK_ARG_CHAR	;@15D31
	call	TO_LOWER	;@15D34
	cmp	al, 68h	;@15D37
	jne	@@4	;@15D39
	call	NEXT_ARG_CHAR	;@15D3B
	mov	bl, 10h	;@15D3E
	jmp	short @@5	;@15D40
@@4:	cmp	bl, 10h	;@15D42
	je	@@8	;@15D45
@@5:	call	PEEK_ARG_CHAR	;@15D47
	call	IS_ARG_SEPARATOR	;@15D4A
	jne	@@8	;@15D4D
	xor	si, si	;@15D4F
	xor	bh, bh	;@15D51
	xor	ax, ax	;@15D53
@@6:	cmp	byte ptr [bp+si], 0FFh	;@15D55
	je	@@7	;@15D58
	mul	bx	;@15D5A
	add	al, byte ptr [bp+si]	;@15D5C
	adc	ah, 0	;@15D5E
	inc	si	;@15D61
	jmp	@@6	;@15D62
@@7:	or	si, si	;@15D64
	jne	@@9	;@15D66
@@8:	xor	ax, ax	;@15D68
	stc	;@15D6A
	jmp	short @@10	;@15D6B
@@9:	clc	;@15D6D
@@10:	pop	si	;@15D6E
	pushf	;@15D6F
	pop	bp	;@15D70
	add	sp, 20h	;@15D71
	push	bp	;@15D74
	popf	;@15D75
	pop	bp	;@15D76
	ret	;@15D77

; OPTION_SETS_INIT, RESPONSE_INIT: the option sets' memory and pointers, and the @file reader's
; state, set up.
OPTION_SETS_INIT:	mov	ax, 1000h	;@15D78
	call	far ptr DOS_ALLOC_SEGMENT	;@15D7B
	mov	word ptr ds:[CURRENT_OPTION_SET+2], ax	;@15D80
	mov	word ptr ds:[FIRST_OPTION_SET+2], ax	;@15D83
	xor	ax, ax	;@15D86
	mov	word ptr ds:[CURRENT_OPTION_SET], ax	;@15D88
	mov	word ptr ds:[FIRST_OPTION_SET], ax	;@15D8B
	mov	word ptr ds:[OPTION_BLOCK_LIMIT], 0FFFFh	;@15D8E
	ret	;@15D94

; START_FILE_SET: see the comment at IS_DIRECTORY_NAME, above.
START_FILE_SET:	push	es	;@15D95
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@15D96
	lea	ax, [di+OPTSET_TEXT]	;@15D9A
	cmp	ax, word ptr ds:[OPTION_BLOCK_LIMIT]	;@15D9D
	jae	@@1	;@15DA1
	mov	word ptr es:[di], 1	;@15DA3
	mov	word ptr es:[di+OPTSET_FLAGS], 40h	;@15DA8
	mov	word ptr es:[di+OPTSET_PASSES], 1	;@15DAE
	mov	word ptr es:[di+OPTSET_SIGLEN], 0FFh	;@15DB4
	mov	word ptr es:[di+OPTSET_HEAP], 0	;@15DBA
	mov	word ptr es:[di+OPTSET_HASH], 1FFFh	;@15DC0
	mov	word ptr es:[di+OPTSET_TEXT_END], ax	;@15DC6
	mov	word ptr es:[di+OPTSET_FILES], ax	;@15DCA
	mov	word ptr ds:[OPTION_BLOCK_END], ax	;@15DCE
	pop	es	;@15DD1
	ret	;@15DD2
@@1:	jmp	FATAL_OUT_OF_MEMORY	;@15DD3

; END_OPTION_SET: the current option set ended with a byte FFh, and [CURRENT_OPTION_SET] moved
; past it to a zero word, which ends the list of sets unless START_FILE_SET begins another set
; there (out of memory when the block is full) (formerly ADD_OPTION_BYTES).
END_OPTION_SET:	push	es	;@15DD6
	mov	es, word ptr ds:[CURRENT_OPTION_SET+2]	;@15DD7
	mov	ax, word ptr ds:[OPTION_BLOCK_END]	;@15DDB
	mov	di, ax	;@15DDE
	add	ax, 3	;@15DE0
	jb	@@1	;@15DE3
	cmp	ax, word ptr ds:[OPTION_BLOCK_LIMIT]	;@15DE5
	jae	@@1	;@15DE9
	mov	al, 0FFh	;@15DEB
	stosb	;@15DED
	mov	word ptr ds:[CURRENT_OPTION_SET], di	;@15DEE
	mov	ax, 0	;@15DF2
	stosw	;@15DF5
	pop	es	;@15DF6
	ret	;@15DF7
@@1:	jmp	FATAL_OUT_OF_MEMORY	;@15DF8

; ADD_SOURCE_NAME: the source file name (SOURCE_FILE_NAME), if any, added to the option sets'
; block, and [SOURCE_FILE_COUNT] one more (out of memory when the block is full) (formerly
; NOTE_RESPONSE_NAME).
ADD_SOURCE_NAME:	cmp	byte ptr ds:[SOURCE_FILE_NAME], 0	;@15DFB
	je	@@1	;@15E00
	mov	di, SOURCE_FILE_NAME	;@15E02
	mov	si, di	;@15E05
	call	STRING_LENGTH	;@15E07
	inc	cx	;@15E0A
	push	es	;@15E0B
	mov	es, word ptr ds:[CURRENT_OPTION_SET+2]	;@15E0C
	mov	di, word ptr ds:[OPTION_BLOCK_END]	;@15E10
	add	cx, di	;@15E14
	jb	@@2	;@15E16
	cmp	cx, word ptr ds:[OPTION_BLOCK_LIMIT]	;@15E18
	jae	@@2	;@15E1C
	call	COPY_STRING_Z	;@15E1E
	pop	es	;@15E21
	mov	word ptr ds:[OPTION_BLOCK_END], di	;@15E22
	inc	word ptr ds:[SOURCE_FILE_COUNT]	;@15E26
@@1:	ret	;@15E2A
@@2:	jmp	FATAL_OUT_OF_MEMORY	;@15E2B

; ADD_FILE_NAMES: see the comment at IS_DIRECTORY_NAME, above.
ADD_FILE_NAMES:	mov	si, di	;@15E2E
	mov	di, OBJECT_FILE_NAME	;@15E30
	call	STRING_LENGTH	;@15E33
	mov	dx, cx	;@15E36
	mov	di, LIST_FILE_NAME	;@15E38
	call	STRING_LENGTH	;@15E3B
	add	dx, cx	;@15E3E
	mov	di, XREF_FILE_NAME	;@15E40
	call	STRING_LENGTH	;@15E43
	add	cx, dx	;@15E46
	add	cx, 3	;@15E48
	mov	es, word ptr ds:[CURRENT_OPTION_SET+2]	;@15E4B
	push	si	;@15E4F
	call	OPTION_ROOM	;@15E50
	pop	di	;@15E53
	mov	si, OBJECT_FILE_NAME	;@15E54
	call	COPY_STRING_Z	;@15E57
	mov	si, LIST_FILE_NAME	;@15E5A
	call	COPY_STRING_Z	;@15E5D
	mov	si, XREF_FILE_NAME	;@15E60
	call	COPY_STRING_Z	;@15E63
	cmp	byte ptr ds:[LIST_FILE_NAME], 0	;@15E66
	je	@@1	;@15E6B
	inc	word ptr ds:[LISTING_FILE_COUNT]	;@15E6D
@@1:	ret	;@15E71

; ADD_OPTION_TEXT: the byte AL and the zero-ended string SI inserted in the current option set at
; [set+0Ch] (OPTION_ROOM): after the texts ADD_OPTION_TEXT added earlier, but ahead of any /i
; paths from TASM.CFG, which ADD_OPTION_STRING keeps between [set+0Ch] and [set+0Eh]; [set+0Ch]
; moved past it, and [set+0Eh], where the set's file names start, moved up as much. AL is the
; text's kind: 1 for a line assembled before the source (/d, /j, /p, /w), 0 for an include path
; (/i).
ADD_OPTION_TEXT:	push	es	;@15E72
	push	si	;@15E73
	push	ax	;@15E74
	mov	di, si	;@15E75
	call	STRING_LENGTH	;@15E77
	inc	cx	;@15E7A
	inc	cx	;@15E7B
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@15E7C
	mov	si, word ptr es:[di+OPTSET_TEXT_END]	;@15E80
	push	si	;@15E84
	push	cx	;@15E85
	call	OPTION_ROOM	;@15E86
	pop	cx	;@15E89
	pop	di	;@15E8A
	pop	ax	;@15E8B
	pop	si	;@15E8C
	cld	;@15E8D
	stosb	;@15E8E
	call	COPY_STRING_Z	;@15E8F
	mov	si, word ptr ds:[CURRENT_OPTION_SET]	;@15E92
	mov	word ptr es:[si+OPTSET_TEXT_END], di	;@15E96
	add	word ptr es:[si+OPTSET_FILES], cx	;@15E9A
	pop	es	;@15E9E
	ret	;@15E9F
; ADD_OPTION_STRING: the byte AL and the zero-ended string SI inserted in the current option set at
; [set+0Eh], after its option text (ADD_OPTION_TEXT inserts at [set+0Ch]); used for OPT_I_PATH's /i
; paths read from the configuration file (READING_CONFIG_FILE set).
ADD_OPTION_STRING:	push	es	;@15EA0
	push	si	;@15EA1
	push	ax	;@15EA2
	mov	di, si	;@15EA3
	call	STRING_LENGTH	;@15EA5
	inc	cx	;@15EA8
	inc	cx	;@15EA9
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@15EAA
	mov	si, word ptr es:[di+OPTSET_FILES]	;@15EAE
	push	si	;@15EB2
	call	OPTION_ROOM	;@15EB3
	pop	di	;@15EB6
	pop	ax	;@15EB7
	pop	si	;@15EB8
	stosb	;@15EB9
	call	COPY_STRING_Z	;@15EBA
	mov	si, word ptr ds:[CURRENT_OPTION_SET]	;@15EBD
	mov	word ptr es:[si+OPTSET_FILES], di	;@15EC1
	pop	es	;@15EC5
	ret	;@15EC6

; OPTION_ROOM: a gap of CX bytes opened at ES:SI in the option sets' block: the bytes from SI to
; [OPTION_BLOCK_END] moved up by CX and [OPTION_BLOCK_END] advanced by CX ("**Fatal** Out of
; memory" when the new end would reach [OPTION_BLOCK_LIMIT] or wrap); the callers then write into
; the gap at their own SI.
OPTION_ROOM:	mov	di, word ptr ds:[OPTION_BLOCK_END]	;@15EC7
	add	word ptr ds:[OPTION_BLOCK_END], cx	;@15ECB
	mov	ax, di	;@15ECF
	sub	ax, si	;@15ED1
	mov	si, di	;@15ED3
	add	di, cx	;@15ED5
	jb	@@2	;@15ED7
	cmp	di, word ptr ds:[OPTION_BLOCK_LIMIT]	;@15ED9
	jae	@@2	;@15EDD
	and	ax, ax	;@15EDF
	je	@@1	;@15EE1
	dec	si	;@15EE3
	dec	di	;@15EE4
	push	ds	;@15EE5
	mov	cx, ax	;@15EE6
	mov	ax, es	;@15EE8
	mov	ds, ax	;@15EEA
	std	;@15EEC
	rep movsb	;@15EED
	cld	;@15EEF
	pop	ds	;@15EF0
@@1:	ret	;@15EF1
@@2:	jmp	FATAL_OUT_OF_MEMORY	;@15EF2

; PARSE_COMMAND_LINE: the arguments: options, and the files (source, object, listing, xref),
; with TASM.CFG first and @files on the way.
PARSE_COMMAND_LINE:	mov	byte ptr ds:[LINE_BUFFER], 0	;@15EF5
	call	START_FILE_SET	;@15EFA
	call	DEFAULT_OPTIONS	;@15EFD
@@1:	call	SKIP_TO_ARG_2	;@15F00
	cmp	ax, 0	;@15F03
	je	@@3	;@15F06
	call	@@4	;@15F08
	jb	@@2	;@15F0B
	call	SKIP_TO_ARG_2	;@15F0D
	cmp	ax, 0	;@15F10
	je	@@3	;@15F13
	cmp	ax, 3	;@15F15
	jne	@@2	;@15F18
	cmp	byte ptr ds:[ARG_DELIMITER], 3Bh	;@15F1A
	jne	@@2	;@15F1F
	call	SKIP_TO_ARG	;@15F21
	call	END_OPTION_SET	;@15F24
	call	START_FILE_SET	;@15F27
	call	DEFAULT_OPTIONS	;@15F2A
	jmp	@@1	;@15F2D
@@2:	stc	;@15F2F
	ret	;@15F30
@@3:	call	END_OPTION_SET	;@15F31
	clc	;@15F34
	ret	;@15F35
@@4:	call	@@9	;@15F36
	jb	@@8	;@15F39
	call	SKIP_TO_ARG_2	;@15F3B
	cmp	ax, 3	;@15F3E
	jne	@@5	;@15F41
	cmp	byte ptr ds:[ARG_DELIMITER], 2Bh	;@15F43
	jne	@@5	;@15F48
	call	SKIP_TO_ARG	;@15F4A
	jmp	@@4	;@15F4D
@@5:	call	@@11	;@15F4F
	call	@@14	;@15F52
	call	@@18	;@15F55
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@15F58
	mov	di, word ptr ds:[OPTION_BLOCK_END]	;@15F5C
	lds	si, dword ptr ds:[CURRENT_OPTION_SET]	;@15F60
	mov	si, word ptr [si+OPTSET_FILES]	;@15F64
@@6:	push	ss	;@15F67
	pop	es	;@15F68
	mov	di, SOURCE_FILE_NAME	;@15F69
	call	COPY_STRING_Z	;@15F6C
	push	si	;@15F6F
	push	ss	;@15F70
	pop	ds	;@15F71
	call	@@32	;@15F72
	pop	di	;@15F75
	call	ADD_FILE_NAMES	;@15F76
	cmp	di, word ptr ds:[OPTION_BLOCK_END]	;@15F79
	jae	@@7	;@15F7D
	mov	ds, word ptr ds:[CURRENT_OPTION_SET+2]	;@15F7F
	mov	si, di	;@15F83
	jmp	@@6	;@15F85
@@7:	mov	ax, ss	;@15F87
	mov	ds, ax	;@15F89
	mov	es, ax	;@15F8B
	clc	;@15F8D
@@8:	ret	;@15F8E
@@9:	call	SKIP_TO_ARG_2	;@15F8F
	cmp	ax, 1	;@15F92
	jne	@@10	;@15F95
	mov	word ptr ds:[ARG_TEXT_DEST], LINE_BUFFER	;@15F97
	call	SKIP_TO_ARG	;@15F9D
	mov	si, EXT_ASM	;@15FA0
	mov	di, LINE_BUFFER	;@15FA3
	call	DEFAULT_EXTENSION	;@15FA6
	call	@@25	;@15FA9
	clc	;@15FAC
	ret	;@15FAD
@@10:	stc	;@15FAE
	ret	;@15FAF
@@11:	mov	word ptr ds:[ARG_TEXT_DEST], NAME_BUFFER	;@15FB0
	call	SKIP_TO_ARG_2	;@15FB6
	cmp	ax, 3	;@15FB9
	jne	@@12	;@15FBC
	cmp	byte ptr ds:[ARG_DELIMITER], 2Ch	;@15FBE
	jne	@@12	;@15FC3
	call	SKIP_TO_ARG	;@15FC5
@@12:	call	@@23	;@15FC8
	cmp	byte ptr ds:[NAME_BUFFER], 0	;@15FCB
	jne	@@13	;@15FD0
	mov	si, STAR_NAME	;@15FD2
	mov	di, NAME_BUFFER	;@15FD5
	call	COPY_STRING_3	;@15FD8
	clc	;@15FDB
	ret	;@15FDC
@@13:	clc	;@15FDD
	ret	;@15FDE
@@14:	mov	word ptr ds:[ARG_DEFAULT_NAME], 0	;@15FDF
	mov	word ptr ds:[ARG_TEXT_DEST], NAME_BUFFER+0400h	;@15FE5
	call	SKIP_TO_ARG_2	;@15FEB
	cmp	ax, 3	;@15FEE
	jne	@@15	;@15FF1
	cmp	byte ptr ds:[ARG_DELIMITER], 2Ch	;@15FF3
	jne	@@15	;@15FF8
	call	SKIP_TO_ARG	;@15FFA
	mov	word ptr ds:[ARG_DEFAULT_NAME], DEFAULT_LIST_NAME	;@15FFD
@@15:	call	SKIP_TO_ARG_2	;@16003
	cmp	ax, 1	;@16006
	jne	@@16	;@16009
	call	@@23	;@1600B
	clc	;@1600E
	ret	;@1600F
@@16:	mov	si, word ptr ds:[ARG_DEFAULT_NAME]	;@16010
	or	si, si	;@16014
	je	@@17	;@16016
	mov	di, NAME_BUFFER+0400h	;@16018
	call	COPY_STRING_3	;@1601B
@@17:	clc	;@1601E
	ret	;@1601F
@@18:	mov	word ptr ds:[ARG_DEFAULT_NAME], 0	;@16020
	mov	word ptr ds:[ARG_TEXT_DEST], NUMBER_BUFFER	;@16026
	call	SKIP_TO_ARG_2	;@1602C
	cmp	ax, 3	;@1602F
	jne	@@19	;@16032
	cmp	byte ptr ds:[ARG_DELIMITER], 2Ch	;@16034
	jne	@@19	;@16039
	call	SKIP_TO_ARG	;@1603B
	call	@@21	;@1603E
	mov	word ptr ds:[ARG_DEFAULT_NAME], STAR_NAME+07h	;@16041
@@19:	call	SKIP_TO_ARG_2	;@16047
	cmp	ax, 1	;@1604A
	je	@@20	;@1604D
	mov	si, word ptr ds:[ARG_DEFAULT_NAME]	;@1604F
	or	si, si	;@16053
	je	@@22	;@16055
	mov	di, NUMBER_BUFFER	;@16057
	call	COPY_STRING_3	;@1605A
	jmp	short @@21	;@1605D
@@20:	call	@@23	;@1605F
@@21:	push	es	;@16062
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@16063
	or	word ptr es:[di+OPTSET_FLAGS], 20h	;@16067
	pop	es	;@1606C
@@22:	clc	;@1606D
	ret	;@1606E
@@23:	call	SKIP_TO_ARG_2	;@1606F
	cmp	ax, 1	;@16072
	jne	@@24	;@16075
	call	SKIP_TO_ARG	;@16077
	clc	;@1607A
	ret	;@1607B
@@24:	mov	di, word ptr ds:[ARG_TEXT_DEST]	;@1607C
	mov	byte ptr [di], 0	;@16080
	clc	;@16083
	ret	;@16084
@@25:	mov	si, LINE_BUFFER	;@16085
	call	HAS_WILDCARD	;@16088
	jne	@@26	;@1608B
	call	@@28	;@1608D
	mov	byte ptr ds:[LINE_BUFFER], 0	;@16090
	ret	;@16095
@@26:	cmp	byte ptr [si], 0	;@16096
	je	@@27	;@16099
	mov	si, LINE_BUFFER	;@1609B
	mov	di, SOURCE_FILE_NAME	;@1609E
	call	COPY_STRING_3	;@160A1
	call	@@31	;@160A4
@@27:	mov	byte ptr ds:[LINE_BUFFER], 0	;@160A7
	ret	;@160AC
@@28:	mov	si, LINE_BUFFER	;@160AD
	mov	di, SOURCE_FILE_NAME	;@160B0
	call	COPY_STRING_3	;@160B3
	mov	dx, LINE_BUFFER	;@160B6
	mov	di, ENVIRONMENT_SEGMENT+02h	;@160B9
	xor	cx, cx	;@160BC
	call	far ptr FIND_FIRST	;@160BE
	jb	@@30	;@160C3
@@29:	push	si	;@160C5
	mov	si, SOURCE_FILE_NAME	;@160C6
	call	FILE_NAME_PART	;@160C9
	mov	di, si	;@160CC
	mov	si, ENVIRONMENT_SEGMENT+019h	;@160CE
	call	COPY_STRING_3	;@160D1
	call	@@31	;@160D4
	pop	si	;@160D7
	jb	@@30	;@160D8
	mov	di, ENVIRONMENT_SEGMENT+02h	;@160DA
	call	far ptr FIND_NEXT	;@160DD
	jae	@@29	;@160E2
@@30:	clc	;@160E4
	ret	;@160E5
@@31:	mov	byte ptr ds:[OBJECT_FILE_NAME], 0	;@160E6
	mov	byte ptr ds:[LIST_FILE_NAME], 0	;@160EB
	mov	byte ptr ds:[XREF_FILE_NAME], 0	;@160F0
	call	ADD_SOURCE_NAME	;@160F5
	ret	;@160F8
@@32:	mov	si, NAME_BUFFER	;@160F9
	call	@@35	;@160FC
	mov	si, NAME_BUFFER	;@160FF
	mov	di, OBJECT_FILE_NAME	;@16102
	mov	bx, SOURCE_FILE_NAME	;@16105
	call	MAKE_FILE_NAME	;@16108
	mov	si, EXT_OBJ	;@1610B
	mov	di, OBJECT_FILE_NAME	;@1610E
	call	DEFAULT_EXTENSION	;@16111
	mov	si, OBJECT_FILE_NAME	;@16114
	call	@@38	;@16117
	jne	@@33	;@1611A
	mov	byte ptr ds:[OBJECT_FILE_NAME], 0	;@1611C
@@33:	mov	si, NAME_BUFFER+0400h	;@16121
	call	@@35	;@16124
	mov	si, NAME_BUFFER+0400h	;@16127
	mov	di, LIST_FILE_NAME	;@1612A
	mov	bx, SOURCE_FILE_NAME	;@1612D
	call	MAKE_FILE_NAME	;@16130
	mov	si, EXT_LST	;@16133
	mov	di, LIST_FILE_NAME	;@16136
	call	DEFAULT_EXTENSION	;@16139
	mov	si, LIST_FILE_NAME	;@1613C
	call	@@38	;@1613F
	mov	si, NUMBER_BUFFER	;@16142
	call	@@35	;@16145
	mov	si, NUMBER_BUFFER	;@16148
	mov	di, XREF_FILE_NAME	;@1614B
	mov	bx, SOURCE_FILE_NAME	;@1614E
	call	MAKE_FILE_NAME	;@16151
	mov	si, EXT_XRF	;@16154
	mov	di, XREF_FILE_NAME	;@16157
	call	DEFAULT_EXTENSION	;@1615A
	mov	si, XREF_FILE_NAME	;@1615D
	call	@@38	;@16160
	jne	@@34	;@16163
	mov	byte ptr ds:[XREF_FILE_NAME], 0	;@16165
@@34:	ret	;@1616A
@@35:	push	si	;@1616B
	call	IS_DIRECTORY_NAME	;@1616C
	pop	si	;@1616F
	jne	@@37	;@16170
	xor	al, al	;@16172
	call	FIND_CHAR	;@16174
	dec	si	;@16177
	lodsb	;@16178
	call	IS_PATH_SEPARATOR	;@16179
	je	@@36	;@1617C
	mov	byte ptr [si], 5Ch	;@1617E
	inc	si	;@16181
@@36:	mov	byte ptr [si], 2Ah	;@16182
	inc	si	;@16185
	mov	byte ptr [si], 0	;@16186
@@37:	ret	;@16189
@@38:	push	si	;@1618A
	mov	di, NUL_NAME	;@1618B
@@39:	lodsb	;@1618E
	cmp	byte ptr [di], 0	;@1618F
	je	@@40	;@16192
	call	TO_UPPER	;@16194
	cmp	al, byte ptr [di]	;@16197
	jne	@@41	;@16199
	inc	di	;@1619B
	jmp	@@39	;@1619C
@@40:	and	al, al	;@1619E
	je	@@41	;@161A0
	cmp	al, 2Eh	;@161A2
@@41:	pop	si	;@161A4
	ret	;@161A5

; RESPONSE_INIT: see the comment at OPTION_SETS_INIT, above.
RESPONSE_INIT:	mov	ax, word ptr ds:[COMMAND_TAIL_PTR]	;@161A6
	mov	word ptr ds:[ARG_POINTER], ax	;@161A9
	mov	ax, word ptr ds:[PSP_SEGMENT]	;@161AC
	mov	word ptr ds:[ARG_POINTER+2], ax	;@161AF
	xor	ax, ax	;@161B2
	mov	word ptr ds:[RESPONSE_HANDLE], ax	;@161B4
	mov	byte ptr ds:[PEEKED_ARG_CHAR], al	;@161B7
	mov	word ptr ds:[RESPONSE_STACK_TOP], XREF_FILE_NAME+05Ch	;@161BA
	ret	;@161C0
CONFIG_FILE_NAME	db	'TASM.CFG', 0	;@161C1

; READ_CONFIG: read TASM.CFG, from the current directory or TASM's own.
READ_CONFIG:	push	ds	;@161CA
	push	es	;@161CB
	push	di	;@161CC
	push	cs	;@161CD
	push	ds	;@161CE
	pop	es	;@161CF
	pop	ds	;@161D0
	mov	di, SOURCE_FILE_NAME	;@161D1
	mov	si, offset CONFIG_FILE_NAME	;@161D4
	call	COPY_STRING_Z	;@161D7
	pop	di	;@161DA
	pop	es	;@161DB
	pop	ds	;@161DC
	mov	byte ptr ds:[READING_CONFIG_FILE], 1	;@161DD
	call	OPEN_RESPONSE_FILE	;@161E2
	je	@@2	;@161E5
	mov	ax, word ptr ds:[ENVIRONMENT_SEGMENT]	;@161E7
	and	ax, ax	;@161EA
	je	@@1	;@161EC
	push	ds	;@161EE
	push	es	;@161EF
	push	di	;@161F0
	mov	si, word ptr ds:[PROGRAM_PATH_OFFSET]	;@161F1
	mov	ds, ax	;@161F5
	push	ss	;@161F7
	pop	es	;@161F8
	mov	di, SOURCE_FILE_NAME	;@161F9
	call	COPY_STRING_Z	;@161FC
	push	es	;@161FF
	pop	ds	;@16200
	mov	si, SOURCE_FILE_NAME	;@16201
	call	FILE_NAME_PART	;@16204
	mov	di, si	;@16207
	push	cs	;@16209
	pop	ds	;@1620A
	mov	si, offset CONFIG_FILE_NAME	;@1620B
	call	COPY_STRING_Z	;@1620E
	pop	di	;@16211
	pop	es	;@16212
	pop	ds	;@16213
	call	OPEN_RESPONSE_FILE	;@16214
	je	@@2	;@16217
@@1:	mov	byte ptr ds:[READING_CONFIG_FILE], 0	;@16219
@@2:	ret	;@1621E

; OPEN_RESPONSE_FILE: open the file named at SOURCE_FILE_NAME (an @file, or TASM.CFG) as the
; source of the arguments: the current reader (its handle, and its file position or ARG_POINTER)
; pushed on the stack at RESPONSE_STACK_TOP (16 levels), the first 200h bytes read
; (READ_RESPONSE_BLOCK); zero flag set when opened. When it cannot be opened: while
; READING_CONFIG_FILE is set, return with the zero flag clear; otherwise, as when the stack is
; full, "**Fatal** Can't find @file" and the exit (ERROR_RESPONSE_FILE).
OPEN_RESPONSE_FILE:	cmp	word ptr ds:[RESPONSE_STACK_TOP], XREF_FILE_NAME+0BCh	;@1621F
	je	ERROR_RESPONSE_FILE	;@16225
	mov	dx, SOURCE_FILE_NAME	;@16227
	xor	al, al	;@1622A
	call	far ptr DOS_OPEN	;@1622C
	jb	@@4	;@16231
	mov	si, word ptr ds:[RESPONSE_STACK_TOP]	;@16233
	add	word ptr ds:[RESPONSE_STACK_TOP], 6	;@16237
	mov	ax, word ptr ds:[RESPONSE_HANDLE]	;@1623C
	mov	word ptr [si], ax	;@1623F
	and	ax, ax	;@16241
	je	@@1	;@16243
	push	bx	;@16245
	mov	bx, ax	;@16246
	mov	al, 1	;@16248
	xor	cx, cx	;@1624A
	xor	dx, dx	;@1624C
	call	far ptr DOS_SEEK	;@1624E
	mov	bx, word ptr ds:[RESPONSE_BUFFER_END]	;@16253
	sub	bx, word ptr ds:[ARG_POINTER]	;@16257
	sub	ax, bx	;@1625B
	sbb	dx, 0	;@1625D
	mov	word ptr [si+RSTK_POS], ax	;@16260
	mov	word ptr [si+RSTK_POS_HIGH], dx	;@16263
	pop	bx	;@16266
	jmp	short @@2	;@16267
@@1:	mov	ax, word ptr ds:[ARG_POINTER]	;@16269
	mov	word ptr [si+RSTK_POS], ax	;@1626C
	mov	ax, word ptr ds:[ARG_POINTER+2]	;@1626F
	mov	word ptr [si+RSTK_POS_HIGH], ax	;@16272
@@2:	mov	word ptr ds:[RESPONSE_HANDLE], bx	;@16275
	mov	word ptr ds:[ARG_POINTER+2], ds	;@16279
	call	READ_RESPONSE_BLOCK	;@1627D
	xor	al, al	;@16280
@@3:	ret	;@16282
@@4:	cmp	byte ptr ds:[READING_CONFIG_FILE], 0	;@16283
	jne	@@3	;@16288

; ERROR_RESPONSE_FILE: "Can't find @file" with the file's name, then the exit.
ERROR_RESPONSE_FILE:	push	ds	;@1628A
	pop	es	;@1628B
	mov	dx, offset MSG_CANT_FIND_FILE	;@1628C
	call	PRINT_CS	;@1628F
	mov	dx, SOURCE_FILE_NAME	;@16292
	call	PRINT	;@16295
	mov	dx, CRLF_TEXT	;@16298
	jmp	PRINT_AND_FAIL	;@1629B

; READ_RESPONSE_BLOCK, END_RESPONSE_FILE: the next 200h bytes of the current @file read to 460Eh
; (ARG_POINTER set there, RESPONSE_BUFFER_END after them, a zero after a short read; a read error
; is "Can't find @file"). END_RESPONSE_FILE: at an @file's end, the file closed
; (READING_CONFIG_FILE cleared) and the reader it interrupted popped from RESPONSE_STACK_TOP: an
; enclosing @file (seeked back and read again) or the command line (ARG_POINTER). Zero flag set
; when no @file was open (the end of the arguments), clear after going back to the command line;
; after going back to an @file the flags are READ_RESPONSE_BLOCK's: clear after a short read, but
; set after a full 200h-byte read, so NEXT_ARG_CHAR then returns 0 as if the arguments had ended
; (a bug in TASM: when 200h or more bytes of the enclosing @file follow a nested @file, the parser
; stops there if it was between arguments, and the rest of the enclosing file is never read).
READ_RESPONSE_BLOCK:	mov	dx, TOKEN_TABLE	;@1629E
	mov	word ptr ds:[ARG_POINTER], dx	;@162A1
	mov	bx, word ptr ds:[RESPONSE_HANDLE]	;@162A5
	mov	cx, 200h	;@162A9
	mov	ax, ds	;@162AC
	call	far ptr DOS_READ	;@162AE
	jb	@@2	;@162B3
	add	dx, ax	;@162B5
	mov	word ptr ds:[RESPONSE_BUFFER_END], dx	;@162B7
	cmp	ax, cx	;@162BB
	je	@@1	;@162BD
	mov	bx, dx	;@162BF
	mov	byte ptr [bx], 0	;@162C1
@@1:	ret	;@162C4
@@2:	call	far ptr DOS_CLOSE	;@162C5
	jmp	ERROR_RESPONSE_FILE	;@162CA
END_RESPONSE_FILE:	mov	bx, word ptr ds:[RESPONSE_HANDLE]	;@162CC
	and	bx, bx	;@162D0
	je	@@2	;@162D2
	call	far ptr DOS_CLOSE	;@162D4
	mov	byte ptr ds:[READING_CONFIG_FILE], 0	;@162D9
	mov	si, word ptr ds:[RESPONSE_STACK_TOP]	;@162DE
	sub	si, 6	;@162E2
	mov	word ptr ds:[RESPONSE_STACK_TOP], si	;@162E5
	mov	ax, word ptr [si]	;@162E9
	mov	word ptr ds:[RESPONSE_HANDLE], ax	;@162EB
	mov	dx, word ptr [si+RSTK_POS]	;@162EE
	mov	cx, word ptr [si+RSTK_POS_HIGH]	;@162F1
	and	ax, ax	;@162F4
	je	@@1	;@162F6
	mov	bx, ax	;@162F8
	xor	al, al	;@162FA
	call	far ptr DOS_SEEK	;@162FC
	jmp	READ_RESPONSE_BLOCK	;@16301
@@1:	mov	word ptr ds:[ARG_POINTER], dx	;@16303
	mov	word ptr ds:[ARG_POINTER+2], cx	;@16307
	and	cx, cx	;@1630B
@@2:	ret	;@1630D

; RESPONSE_READ_NAME: the name of an @file, the text after the "@" up to an argument separator
; (IS_ARG_SEPARATOR), read straight from the current arguments (ARG_POINTER: the command tail, or
; an @file's buffer, refilled at its end, 4828h) to SOURCE_FILE_NAME (36FFh) and zero-ended;
; ARG_POINTER left at the separator. Called by NEXT_ARG_CHAR on an "@", before OPEN_RESPONSE_FILE.
RESPONSE_READ_NAME:	push	di	;@1630E
	push	es	;@1630F
	push	ds	;@16310
	pop	es	;@16311
	mov	di, SOURCE_FILE_NAME	;@16312
@@1:	push	ds	;@16315
	lds	si, dword ptr ds:[ARG_POINTER]	;@16316
@@2:	cmp	si, TOKEN_TABLE+0200h	;@1631A
	je	@@3	;@1631E
	mov	al, byte ptr [si]	;@16320
	call	IS_ARG_SEPARATOR	;@16322
	je	@@4	;@16325
	movsb	;@16327
	jmp	@@2	;@16328
@@3:	pop	ds	;@1632A
	call	READ_RESPONSE_BLOCK	;@1632B
	jmp	@@1	;@1632E
@@4:	xor	al, al	;@16330
	stosb	;@16332
	pop	ds	;@16333
	mov	word ptr ds:[ARG_POINTER], si	;@16334
	pop	es	;@16338
	pop	di	;@16339
	ret	;@1633A

; NEXT_ARG_CHAR: the next character of the arguments (the command line, or an @file or the
; configuration file being read).
NEXT_ARG_CHAR:	mov	al, byte ptr ds:[PEEKED_ARG_CHAR]	;@1633B
	and	al, al	;@1633E
	jne	@@2	;@16340
@@1:	push	ds	;@16342
	lds	si, dword ptr ds:[ARG_POINTER]	;@16343
	cmp	si, TOKEN_TABLE+0200h	;@16347
	je	@@5	;@1634B
	lodsb	;@1634D
	pop	ds	;@1634E
	or	al, al	;@1634F
	je	@@3	;@16351
	mov	word ptr ds:[ARG_POINTER], si	;@16353
	cmp	al, 40h	;@16357
	je	@@4	;@16359
	ret	;@1635B
@@2:	mov	byte ptr ds:[PEEKED_ARG_CHAR], 0	;@1635C
	ret	;@16361
@@3:	push	bx	;@16362
	push	cx	;@16363
	push	dx	;@16364
	call	END_RESPONSE_FILE	;@16365
	pop	dx	;@16368
	pop	cx	;@16369
	pop	bx	;@1636A
	jne	NEXT_ARG_CHAR	;@1636B
	xor	al, al	;@1636D
	ret	;@1636F
@@4:	push	bx	;@16370
	push	cx	;@16371
	push	dx	;@16372
	call	RESPONSE_READ_NAME	;@16373
	call	OPEN_RESPONSE_FILE	;@16376
	pop	dx	;@16379
	pop	cx	;@1637A
	pop	bx	;@1637B
	jmp	NEXT_ARG_CHAR	;@1637C
@@5:	pop	ds	;@1637E
	push	bx	;@1637F
	push	cx	;@16380
	push	dx	;@16381
	call	READ_RESPONSE_BLOCK	;@16382
	pop	dx	;@16385
	pop	cx	;@16386
	pop	bx	;@16387
	jmp	@@1	;@16388

; PEEK_ARG_CHAR: the next character of the arguments, without taking it ([PEEKED_ARG_CHAR] holds it).
PEEK_ARG_CHAR:	mov	al, byte ptr ds:[PEEKED_ARG_CHAR]	;@1638A
	and	al, al	;@1638D
	je	@@1	;@1638F
	ret	;@16391
@@1:	call	NEXT_ARG_CHAR	;@16392
	mov	byte ptr ds:[PEEKED_ARG_CHAR], al	;@16395
	ret	;@16398

; FIND_OPTION: jump to the handler of the option letter AL in the table at CS:SI (OPTIONS):
; the table's first word is the handler of a letter it does not have.
FIND_OPTION:	mov	bx, word ptr cs:[si]	;@16399
	mov	cl, byte ptr cs:[si+OPTTAB_COUNT]	;@1639C
	xor	ch, ch	;@163A0
@@1:	add	si, 3	;@163A2
	cmp	al, byte ptr cs:[si]	;@163A5
	je	@@2	;@163A8
	loop	@@1	;@163AA
	jmp	bx	;@163AC
@@2:	mov	bx, word ptr cs:[si+OPTENT_HANDLER]	;@163AE
	clc	;@163B2
	jmp	bx	;@163B3
; ARG_ERROR: a command-line error: the message DX (in CS), the text SI (in DGROUP, the switch at
; OPTION_SWITCH_TEXT), a new line; carry set.
ARG_ERROR:	push	si	;@163B5
	call	PRINT_CS	;@163B6
	pop	dx	;@163B9
	call	PRINT	;@163BA
	mov	dx, CRLF_TEXT	;@163BD
	call	PRINT	;@163C0
	stc	;@163C3
	ret	;@163C4

; DO_OPTION: one option after the switch character: its letter, lower case, to FIND_OPTION.
DO_OPTION:	mov	al, byte ptr ds:[SWITCH_CHAR]	;@163C5
	mov	byte ptr ds:[OPTION_SWITCH_TEXT], al	;@163C8
	push	es	;@163CB
	call	NEXT_ARG_CHAR	;@163CC
	call	TO_LOWER	;@163CF
	mov	byte ptr ds:[OPTION_SWITCH_TEXT+1], al	;@163D2
	mov	si, offset OPTIONS	;@163D5
	call	FIND_OPTION	;@163D8
	pop	es	;@163DB
	jb	@@1	;@163DC
	ret	;@163DE
@@1:	mov	byte ptr ds:[EXIT_CODE], 1	;@163DF
	jmp	EXIT_PROGRAM	;@163E4

; OPTIONS: the command-line options: the handler for an unknown one, the count, then each
; option's letter and handler.
OPTIONS	dw	OPT_BAD_SWITCH	;@163E7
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
OPT_BAD_SWITCH:	mov	byte ptr ds:[OPTION_SWITCH_TEXT+2], 0	;@16432
	mov	dx, offset MSG_BAD_SWITCH	;@16437
	mov	si, OPTION_SWITCH_TEXT	;@1643A
	jmp	ARG_ERROR	;@1643D

; OPT_NO_LETTER: a switch character with nothing after it: "**Fatal** Missing switch character".
OPT_NO_LETTER:	mov	dx, offset MSG_MISSING_SWITCH	;@16440
	call	PRINT_CS	;@16443
	stc	;@16446
	ret	;@16447

; OPT_A: the option /a: alphabetic segment order.
OPT_A:	mov	ax, 10h	;@16448
	jmp	SET_OPTION_FLAGS	;@1644B

; OPT_B: the option /b, not on the help screen: a number must follow (PARSE_ARG_NUMBER, else
; "Invalid number after") and is ignored.
OPT_B:	mov	word ptr ds:[ARG_TEXT_DEST], LIST_FILE_NAME	;@1644E
	call	PARSE_ARG_NUMBER	;@16454
	jb	@@1	;@16457
	ret	;@16459
@@1:	jmp	ERROR_INVALID_NUMBER_ARG	;@1645A

; OPT_C: the option /c: cross-reference in the listing.
OPT_C:	mov	ax, 20h	;@1645D
	jmp	SET_OPTION_FLAGS	;@16460

; OPT_D: the option /d: define a symbol.
OPT_D:	mov	al, 1	;@16463
	jmp	OPT_DJ_TEXT	;@16465

; OPT_E: the option /e: emulated floating point.
OPT_E:	mov	ax, 240h	;@16468
	jmp	SET_OPTION_FLAGS	;@1646B

; OPT_HELP: the option /h, /?: help.
OPT_HELP:	call	PRINT_BANNER	;@1646E
	mov	dx, offset MSG_HELP	;@16471
	call	PRINT_CS	;@16474
	stc	;@16477
	ret	;@16478

; OPT_I: the option /i: include path.
OPT_I:	jmp	OPT_I_PATH	;@16479

; OPT_J: the option /j: jam in a directive.
OPT_J:	mov	al, 0	;@1647C
	jmp	OPT_DJ_TEXT	;@1647E

; OPT_K: the option /k: /kh# puts the hash table capacity # in the set's word at +0Ah (default
; 1FFFh; passed in BX to FAR_ASSEMBLE_INIT); /ks# puts # times 40h in the set's word at +8, which
; nothing reads (ASSEMBLE_FILE_SETS calls FAR_HEAP_INIT without it); another letter is "Bad
; switch", a bad number "Invalid number after".
OPT_K:	call	NEXT_ARG_CHAR	;@16481
	xor	ah, ah	;@16484
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax	;@16486
	mov	word ptr ds:[ARG_TEXT_DEST], LIST_FILE_NAME	;@16489
	mov	bx, ax	;@1648F
	mov	al, byte ptr ds:[OPTION_SWITCH_TEXT+2]	;@16491
	call	TO_LOWER	;@16494
	cmp	al, 68h	;@16497
	je	@@1	;@16499
	cmp	al, 73h	;@1649B
	je	@@2	;@1649D
	jmp	ERROR_BAD_SWITCH_ARG	;@1649F
@@1:	call	PARSE_ARG_NUMBER	;@164A2
	jb	@@3	;@164A5
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@164A7
	mov	word ptr es:[di+OPTSET_HASH], ax	;@164AB
	clc	;@164AF
	ret	;@164B0
@@2:	call	PARSE_ARG_NUMBER	;@164B1
	jb	@@3	;@164B4
	mov	bx, 40h	;@164B6
	mul	bx	;@164B9
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@164BB
	mov	word ptr es:[di+OPTSET_HEAP], ax	;@164BF
	clc	;@164C3
	ret	;@164C4
@@3:	jmp	ERROR_INVALID_NUMBER_ARG	;@164C5

; OPT_L: the option /l: listing (/la expanded).
OPT_L:	call	PEEK_ARG_CHAR	;@164C8
	call	TO_LOWER	;@164CB
	cmp	al, 61h	;@164CE
	jne	@@1	;@164D0
	call	NEXT_ARG_CHAR	;@164D2
	mov	ax, 8000h	;@164D5
	call	SET_OPTION_FLAGS	;@164D8
	mov	ax, ds	;@164DB
	mov	es, ax	;@164DD
@@1:	mov	si, DEFAULT_LIST_NAME	;@164DF
	mov	di, NAME_BUFFER+0400h	;@164E2
	call	COPY_STRING_3	;@164E5
	clc	;@164E8
	ret	;@164E9

; OPT_M: the option /m: case sensitivity, symbol length and passes (/ml /mx /mu /mv# /m#).
OPT_M:	call	PEEK_ARG_CHAR	;@164EA
	call	TO_LOWER	;@164ED
	cmp	al, 6Ch	;@164F0
	je	@@3	;@164F2
	cmp	al, 75h	;@164F4
	je	@@4	;@164F6
	cmp	al, 78h	;@164F8
	je	@@5	;@164FA
	cmp	al, 76h	;@164FC
	je	@@6	;@164FE
	call	PARSE_ARG_NUMBER	;@16500
	jae	@@1	;@16503
	mov	ax, 5	;@16505
@@1:	and	ax, ax	;@16508
	jne	@@2	;@1650A
	inc	ax	;@1650C
@@2:	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@1650D
	mov	word ptr es:[di+OPTSET_PASSES], ax	;@16511
	clc	;@16515
	ret	;@16516
@@3:	call	NEXT_ARG_CHAR	;@16517
	xor	ah, ah	;@1651A
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax	;@1651C
	mov	ax, 2	;@1651F
	jmp	SET_OPTION_FLAGS	;@16522
@@4:	call	NEXT_ARG_CHAR	;@16525
	xor	ah, ah	;@16528
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax	;@1652A
	mov	bx, 0FFFCh	;@1652D
	xor	ax, ax	;@16530
	jmp	MERGE_OPTION_FLAGS	;@16532
@@5:	call	NEXT_ARG_CHAR	;@16535
	xor	ah, ah	;@16538
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax	;@1653A
	mov	ax, 1	;@1653D
	jmp	SET_OPTION_FLAGS	;@16540
@@6:	call	NEXT_ARG_CHAR	;@16543
	call	PARSE_ARG_NUMBER	;@16546
	jae	@@7	;@16549
	mov	ax, 20h	;@1654B
@@7:	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@1654E
	mov	word ptr es:[di+OPTSET_SIGLEN], ax	;@16552
	clc	;@16556
	ret	;@16557

; OPT_N: the option /n: no symbol tables in the listing.
OPT_N:	mov	ax, 80h	;@16558
	jmp	SET_OPTION_FLAGS	;@1655B

; OPT_O: the option /o: overlay object code (/op Phar Lap fixups).
OPT_O:	call	PEEK_ARG_CHAR	;@1655E
	call	TO_LOWER	;@16561
	cmp	al, 70h	;@16564
	je	@@1	;@16566
	mov	ax, 800h	;@16568
	jmp	short SET_OPTION_FLAGS	;@1656B
@@1:	call	NEXT_ARG_CHAR	;@1656D
	mov	ax, 100h	;@16570
	jmp	short SET_OPTION_FLAGS	;@16573

; OPT_P: the option /p: the protected-mode CS override check.
OPT_P:	mov	bx, NOWARN_TEXT+02h	;@16575
	mov	si, WARN_CLASS_PRO	;@16578
	mov	cx, 3	;@1657B
	jmp	OPT_TEXT_COPY	;@1657E

; OPT_Q: the option /q: only the records needed for linking.
OPT_Q:	mov	ax, 4	;@16581
	jmp	short SET_OPTION_FLAGS	;@16584

; OPT_R: the option /r: real floating point.
OPT_R:	mov	bx, 0FDFFh	;@16586
	mov	ax, 40h	;@16589
	jmp	short MERGE_OPTION_FLAGS	;@1658C

; OPT_S: the option /s: source segment order.
OPT_S:	mov	bx, 0FFEFh	;@1658E
	xor	ax, ax	;@16591
	jmp	short MERGE_OPTION_FLAGS	;@16593

; OPT_T: the option /t: terse: no messages on success.
OPT_T:	mov	ax, 400h	;@16595
	jmp	short SET_OPTION_FLAGS	;@16598

; OPT_V: the option /v, not on the help screen: accepted and ignored (carry clear).
OPT_V:	clc	;@1659A
	ret	;@1659B

; OPT_W: the option /w: warning level and warnings (/w0 /w1 /w2 /w-xxx /w+xxx).
OPT_W:	jmp	OPT_W_LEVEL	;@1659C

; OPT_X: the option /x: false conditionals in the listing.
OPT_X:	mov	ax, 1000h	;@1659F
	jmp	short SET_OPTION_FLAGS	;@165A2

; OPT_Z: the option /z: the source line with error messages.
OPT_Z:	call	PEEK_ARG_CHAR	;@165A4
	call	IS_ARG_SEPARATOR	;@165A7
	jne	OPT_Z_LETTER	;@165AA
	mov	ax, 2000h	;@165AC
	jmp	short SET_OPTION_FLAGS	;@165AF

; OPT_Z_LETTER: the letter after /z (kept at OPTION_SWITCH_TEXT+2 for messages): /zd sets the
; flags 8 (line numbers), /zi 4008h (full debug information), /zz 4000h (not on the help screen);
; any other letter is "Bad switch" (ERROR_BAD_SWITCH_ARG). Reached only from OPT_Z (formerly
; OPT_NUMBER_KIND).
OPT_Z_LETTER:	call	NEXT_ARG_CHAR	;@165B1
	xor	ah, ah	;@165B4
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax	;@165B6
	call	TO_LOWER	;@165B9
	cmp	al, 64h	;@165BC
	je	@@1	;@165BE
	cmp	al, 69h	;@165C0
	je	@@2	;@165C2
	cmp	al, 7Ah	;@165C4
	je	@@3	;@165C6
	jmp	short ERROR_BAD_SWITCH_ARG	;@165C8
@@1:	mov	ax, 8	;@165CA
	jmp	short SET_OPTION_FLAGS	;@165CD
@@2:	mov	ax, 4008h	;@165CF
	jmp	short SET_OPTION_FLAGS	;@165D2
@@3:	mov	ax, 4000h	;@165D4
	jmp	short SET_OPTION_FLAGS	;@165D7
; ERROR_INVALID_NUMBER_ARG: "**Fatal** Invalid number after " the option (/b, /kh, /ks), through
; ARG_ERROR.
ERROR_INVALID_NUMBER_ARG:	mov	dx, offset MSG_INVALID_NUMBER	;@165D9
	mov	si, OPTION_SWITCH_TEXT	;@165DC
	jmp	ARG_ERROR	;@165DF
; ERROR_BAD_SWITCH_ARG: "**Fatal** Bad switch: " the option with its second letter (/k, /z), through
; ARG_ERROR.
ERROR_BAD_SWITCH_ARG:	mov	dx, offset MSG_BAD_SWITCH	;@165E2
	mov	si, OPTION_SWITCH_TEXT	;@165E5
	jmp	ARG_ERROR	;@165E8

; SET_OPTION_FLAGS, MERGE_OPTION_FLAGS: the current option set's flags ([CURRENT_OPTION_SET]+2) given the
; bits AX (or kept under the mask BX, then given AX).
SET_OPTION_FLAGS:	mov	bx, 0FFFFh	;@165EB
MERGE_OPTION_FLAGS:	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@165EE
	and	word ptr es:[di+OPTSET_FLAGS], bx	;@165F2
	or	word ptr es:[di+OPTSET_FLAGS], ax	;@165F6
	clc	;@165FA
	ret	;@165FB

; OPT_I_PATH, OPT_DJ_TEXT: /i's path, and /d's or /j's text, added as option text.
OPT_I_PATH:	mov	word ptr ds:[ARG_TEXT_DEST], LIST_FILE_NAME	;@165FC
	push	word ptr ds:[READING_CONFIG_FILE]	;@16602
	call	COPY_ARG_TEXT	;@16606
	xor	al, al	;@16609
	mov	si, LIST_FILE_NAME	;@1660B
	call	FIND_CHAR	;@1660E
	cmp	si, LIST_FILE_NAME	;@16611
	je	@@1	;@16615
	mov	al, byte ptr [si-1]	;@16617
	call	IS_PATH_SEPARATOR	;@1661A
	je	@@2	;@1661D
@@1:	mov	word ptr [si], 5Ch	;@1661F
@@2:	mov	si, LIST_FILE_NAME	;@16623
	pop	ax	;@16626
	cmp	al, 0	;@16627
	jne	@@3	;@16629
	xor	al, al	;@1662B
	jmp	ADD_OPTION_TEXT	;@1662D
@@3:	xor	al, al	;@16630
	jmp	ADD_OPTION_STRING	;@16632
OPT_DJ_TEXT:	push	ax	;@16635
	mov	byte ptr ds:[LIST_FILE_NAME], 0	;@16636
	mov	word ptr ds:[ARG_TEXT_DEST], LIST_FILE_NAME	;@1663B
	call	COPY_ARG_TEXT	;@16641
	pop	ax	;@16644
	or	al, al	;@16645
	je	@@2	;@16647
	cmp	byte ptr ds:[LIST_FILE_NAME], 0	;@16649
	je	OPT_D_EMPTY_RET	;@1664E
	call	PEEK_ARG_CHAR	;@16650
	cmp	al, 3Dh	;@16653
	jne	@@1	;@16655
	call	NEXT_ARG_CHAR	;@16657
	mov	si, EQU_OPEN_TEXT	;@1665A
	mov	di, LIST_FILE_NAME	;@1665D
	call	APPEND_OPTION_TEXT	;@16660
	xor	al, al	;@16663
	mov	si, di	;@16665
	call	FIND_CHAR	;@16667
	mov	word ptr ds:[ARG_TEXT_DEST], si	;@1666A
	call	READ_ARG_TEXT	;@1666E
	mov	si, EQU_CLOSE_TEXT	;@16671
	mov	di, LIST_FILE_NAME	;@16674
	call	APPEND_OPTION_TEXT	;@16677
	jmp	short @@2	;@1667A
@@1:	mov	si, EQU_EMPTY_TEXT	;@1667C
	mov	di, LIST_FILE_NAME	;@1667F
	call	APPEND_OPTION_TEXT	;@16682
@@2:	mov	si, LIST_FILE_NAME	;@16685
	xor	al, al	;@16688
	call	FIND_CHAR	;@1668A
	mov	word ptr [si], 0Dh	;@1668D
	mov	si, LIST_FILE_NAME	;@16691
	mov	al, 1	;@16694
	jmp	ADD_OPTION_TEXT	;@16696
; OPT_D_EMPTY_RET: return: where OPT_DJ_TEXT ends (1664Eh) when /d has no symbol name, adding
; nothing; it follows OPT_DJ_TEXT (formerly OPT_Z_RET).
OPT_D_EMPTY_RET	label	near
@@3:	ret	;@16699

; OPT_W_LEVEL: /w's level or /w-xxx, /w+xxx warning name.
OPT_W_LEVEL:	call	PEEK_ARG_CHAR	;@1669A
	mov	si, NOWARN_TEXT	;@1669D
	cmp	al, 2Dh	;@166A0
	je	@@3	;@166A2
	cmp	al, 2Bh	;@166A4
	je	@@2	;@166A6
	call	IS_ARG_SEPARATOR	;@166A8
	je	@@1	;@166AB
	call	PARSE_ARG_NUMBER	;@166AD
	jb	@@7	;@166B0
	and	ax, ax	;@166B2
	je	@@4	;@166B4
@@1:	add	si, 2	;@166B6
	mov	bx, si	;@166B9
	mov	si, WARN_CLASS_ICG	;@166BB
	mov	cx, 3	;@166BE
	jmp	short OPT_TEXT_COPY	;@166C1
@@2:	add	si, 2	;@166C3
@@3:	push	si	;@166C6
	call	NEXT_ARG_CHAR	;@166C7
	pop	si	;@166CA
@@4:	mov	di, NOWARN_TEXT+07h	;@166CB
@@5:	push	si	;@166CE
	call	PEEK_ARG_CHAR	;@166CF
	call	IS_ARG_SEPARATOR	;@166D2
	je	@@6	;@166D5
	call	NEXT_ARG_CHAR	;@166D7
	pop	si	;@166DA
	cmp	di, NOWARN_TEXT+0Ah	; a relocatable immediate keeps the word form (NOWARN_TEXT+0Ah: the end of the /w text area)	;@166DB
	je	@@7	;@166DF
	stosb	;@166E1
	jmp	@@5	;@166E2
@@6:	pop	si	;@166E4
	jmp	short OPT_TEXT_END	;@166E5
@@7:	mov	dx, offset MSG_INVALID_ARGUMENT	;@166E7
	mov	si, OPTION_SWITCH_TEXT	;@166EA
	jmp	ARG_ERROR	;@166ED

; OPT_TEXT_COPY, OPT_TEXT_END: an option's text copied after its prefix, and ended (CR) as option
; text.
OPT_TEXT_COPY:	mov	di, NOWARN_TEXT+07h	;@166F0
	rep movsb	;@166F3
	mov	si, bx	;@166F5
; OPT_TEXT_END: the option text at SI ended at DI (CR and a zero) and added as option text of
; kind 1 (ADD_OPTION_TEXT); carry clear.
OPT_TEXT_END:	mov	ax, 0Dh	;@166F7
	stosw	;@166FA
	mov	al, 1	;@166FB
	call	ADD_OPTION_TEXT	;@166FD
	clc	;@16700
	ret	;@16701
SEG4	ends

SEG5	segment para public 'DATA'	; the data segment: TASMX3.ASM
SEG5	ends
	end	start
