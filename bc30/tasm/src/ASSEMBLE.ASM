; ASSEMBLE.ASM: the assembly of one source file. ASSEMBLE_INIT starts the parts of TASM and loads
; the keywords, ASSEMBLE runs the passes, ASSEMBLE_LINE takes a line and calls the routine of
; its statement through the dispatcher that SELECT_DISPATCHER chose; then come the routines that
; directives and instructions begin with (DIRECTIVE_START, PARSE_TWO_OPERANDS).
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	ADD_INCLUDE_PATH_DX, ASSEMBLE, ASSEMBLE_DONE, ASSEMBLE_INIT, ASSEMBLE_LINE
	public	DECORATE_PROC_NAME, DIRECTIVE_START, DIRECTIVE_START_COND, DIRECTIVE_START_CTL
	public	DIRECTIVE_START_LIST, EMIT_PENDING_PROLOG, EMIT_PROLOG_IF_PENDING, END_OF_STATEMENT
	public	EPILOG_FRAME, EPILOG_NORMAL, EPILOG_ODD, EPILOG_ODDFAR, EPILOG_ODDNEAR, EPILOG_QUEUE_LINES
	public	EPILOG_WINDOWS, ERROR_PROCESSOR, FREE_ALL_POOLS, IN_FALSE_CONDITIONAL, ERROR_UNKNOWN_CHARACTER
	public	ERROR_UNKNOWN_STATEMENT, STATEMENT_SKIP_LINE, ERROR_ILLEGAL_INSTRUCTION, PROLOG_STORE_LINE, EPILOG_NONE
	public	MEMORY_PARAGRAPHS, NEED_OPERAND, PARSE_SECOND_OPERAND, PARSE_THREE_OPERANDS
	public	PARSE_THREE_OPERANDS_TAIL, PARSE_TWO_OPERANDS, PROLOG_ENTERW, PROLOG_FRAME
	public	PROLOG_INC_BP, PROLOG_LOCALS, PROLOG_NORMAL, PROLOG_ODDFAR, PROLOG_ODDNEAR
	public	PROLOG_USES, PROLOG_WINDOWS, PUT_HEX_WORD_AT_BX, QUEUE_TEXT_LINES, RECLAIM_MEMORY
	public	RESTART_AT_STATEMENT_NAME, RESTART_STATEMENT, STATEMENT_MASM, STATEMENT_IDEAL_START
	public	SET_CPU_EQUATE, SET_TEXT_EQUATE, STATEMENT_IDEAL, SET_DATE_TIME_EQUATES, TWO_DIGITS
	public	FAR_SET_TEXT_EQUATE, FAR_SET_CPU_EQUATE, ASSEMBLE_LINE_FAR, ASSEMBLE_PASSES, PUT_HEX_BYTE_AT_BX
	public	PUT_HEX_DIGIT_AT_BX, QUEUE_PROLOG, QUEUE_EPILOG, UNLIST_UNDER_MACS, ERROR_TOO_FEW_OPERANDS
	public	ERROR_NEED_ADDRESS, PARSE_FIELD_AND_OPERANDS
	extrn	CHECK_TEXT_NAME:near, FORMAT_TEXT:near, COPY_SYMBOL_NAME:near
	extrn	DECORATE_PUBLIC_NAME:near, DEFINE_TEXT_SYMBOL:near, QUEUE_BUFFER_LINE:near, READ_QUEUED_SOURCE:near
	extrn	BEGIN_QUEUED_SOURCE:near, END_PASS_DATA_CHAINS:near, ERROR_REPORT:near
	extrn	EXPAND_MACRO_CALL:near, FOR_EACH_PUBLIC:near, FOR_EACH_REFERENCED:near
	extrn	IS_SYMBOL_OF_KIND:near, IS_MACRO_WITH_BODY:near, IS_RECORD_OR_STRUC:near
	extrn	IS_TEXT_OR_ALIAS:near, MACRO_STORE_LINE:near, NAMED_STRUC_OR_RECORD_DATA:near
	extrn	NEW_OPERAND:near, NEXT_TOKEN:near, NEXT_TOKEN_RAW:near, NEXT_TOKEN_RAW_BACKSLASH:near
	extrn	NOTE_UNDEFINED_REF:near, PARSE_OPERAND:near, PASS_RUN:near
	extrn	PASS_REPLAY_LINES:near, PASS_REPLAY_LIST:near, TOKENS_RESET:near, BEGIN_TEXT_BUFFER:near
	extrn	RESET_DATA_CHAINS:near, RESTART_LINE:near, SET_SOURCE_LINE:near
	extrn	SKIP_REST_OF_LINE:near, STRUC_OR_RECORD_DATA:near, TOKEN_POSITION:near
	extrn	XREF_DEF_IF_LISTING:near, XREF_NOTE_USE:near, FIRST_PASS:near
CODE0	segment byte public 'CODE'
CODE0	ends
C0F9B	segment byte public 'CODE'
	extrn	ADD_INCLUDE_PATH:far, ALLOC_HASH_TABLE:far, CLOSE_ALL_SOURCES:far, DOS_DELETE:far
	extrn	DROP_PASS_ERRORS:far, XREF_POOL_RESET:far, ERRORS_REWIND:far, FAR_OBJ_FILE_DONE:far
	extrn	FIND_KEYWORDS:far, FIND_SYMBOL_OR_NUMBER:far, FLUSH_ALL_FIXUPS:far
	extrn	FLUSH_ALL_SEGMENTS:far, FREE_BLOCK:far, FREE_HASH_TABLE:far, GET_DATE:far
	extrn	GET_TIME:far, HEAP_FREE_PARAS:far, INCLUDE_PATHS_INIT:far, LIST_CLOSE:far
	extrn	LIST_INIT:far, LIST_TABLES:far, LOAD_KEYWORDS:far, OBJ_FREE_ALL:far, OBJ_FREE_POOL:far
	extrn	ASSEMBLY_STATE_INIT:far, OBJ_NEXT_PASS:far, PASS_LIST_INIT:far, NUMBER_SYMBOL:far
	extrn	RECLAIM_SOURCE_BLOCK:far, RECLAIM_SOURCE_POOL:far, RECLAIM_SYMBOL_POOLS:far
	extrn	REGISTERS_INIT:far, SOURCE_CONTEXT_NAME:far, SOURCE_FILE_LINE:far, SOURCE_INIT:far
	extrn	SYMBOLS_INIT:far, UNLIST_LINE:far, UNLIST_LINE_ALWAYS:far, WRITE_OBJECT_MODULE:far
	extrn	WRITE_XREF_FILE:far, OBJ_INIT:far, XREF_POOL_FREE:far, ERRORS_INIT:far
	extrn	RECLAIM_PASS_BLOCK:far, ASSEMBLE_INIT_NOTHING:far, ASSEMBLE_DONE_NOTHING:far, KEPT_OPERANDS_INIT:far
	extrn	RECLAIM_KEPT_OPERANDS:far, RESET_OPERANDS:far
C0F9B	ends
	extrn	ANOTHER_PASS_NEEDED:abs, BANNER_STRING_PTR:abs, COND_FALSE_LEVEL:abs
	extrn	CPU_EQU_VALUE_TEXT:abs, CURRENT_STRUCTURE:abs, DATE_EQU_FIELD2:abs
	extrn	DATE_EQU_FIELD3:abs, DATE_EQU_SEPARATOR1:abs, DATE_EQU_SEPARATOR2:abs
	extrn	DATE_EQU_TEXT:abs, DATE_TEXT:abs, EPILOG_HANDLERS:abs, EPILOG_LOCALS_LINES:abs
	extrn	EPILOG_WINDOWS_LINES:abs, ERRORS_HELD_OFF:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs
	extrn	FILENAME_EQU_NAME:abs, FILENAME_EQU_TEXT:abs, HASH_TABLE_SIZE:abs
	extrn	IDEAL_FIRST_KEYWORD:abs, INIT_MEMORY_FLAGS:abs, KEYWORD_DATA_AREA:abs
	extrn	KEYWORD_LISTS:abs, KW_COLON:abs, KW_COMMA:abs, KW_EQUALS:abs, LINES_ODD_EPILOG:abs
	extrn	LINES_ODD_EPILOG_LOCALS:abs, LINE_BUFFER:abs, LINE_SOURCE:abs, LINE_STATUS_FLAGS:abs
	extrn	LISTING_CODE_AREA:abs, LISTING_DATA_AREA:abs, LISTING_FILE_OPEN:abs, LISTING_FLAGS:abs
	extrn	LIST_FILE_NAME_PTR:abs, LOCATION_CHANGED:abs, LOCATION_LISTED:abs, MACRO_KEYWORDS:abs
	extrn	MASM_KEYWORD_LIMIT:abs, MODE_FLAGS:abs, MODULE_NAME_PTR:abs, NAMED_KEYWORDS:abs
	extrn	NAMED_KEYWORD_COUNT:abs, NAMED_KEYWORD_TABLE:abs, NAMED_SLOTS:abs
	extrn	NAMED_STATEMENT_TABLE:abs, OBJ_FILE_NAME_PTR:abs, OBJ_FILE_OPEN:abs
	extrn	OBJ_FILE_WRITTEN:abs, PASSES_LEFT:abs, PASS_FLAGS:abs, PROC_ARG_SIZE:abs
	extrn	PROC_LANGUAGE_FLAGS:abs, PROC_LOCAL_SIZE:abs, PROLOG_FRAME_LINES:abs
	extrn	PROLOG_HANDLERS:abs, PROLOG_INC_BP_LINES:abs, PROLOG_WINDOWS_LINES:abs
	extrn	QDEBUG_MODULE_SET:abs, RADIX_AND_STACK_FLAGS:abs, SIMPLIFIED_SEG_DEPTH:abs
	extrn	SOURCE_FILE_NAME_PTR:abs, SOURCE_LINE_NUMBER:abs, START_LIST_FLAGS:abs
	extrn	STATEMENT_DISPATCHER:abs, STATEMENT_NAME_POS:abs, STATEMENT_RESTART_POS:abs
	extrn	STRUC_IS_UNION:abs, SYM_CPU:abs, SYM_FILENAME:abs, SYM_LT:abs, SYM_MACRO:abs
	extrn	TASM_VERSION:abs, TIME_EQU_HOURS:abs, TIME_EQU_MINUTES:abs, TIME_EQU_SECONDS:abs
	extrn	TIME_EQU_SEPARATOR1:abs, TIME_EQU_SEPARATOR2:abs, TIME_EQU_TEXT:abs
	extrn	TRIAL_PARSE_ACTIVE:abs, TXT_ENTERW:abs, TXT_POP:abs, TXT_PUSH:abs, TXT_SUB_SP:abs
	extrn	USED_386:abs, USES_COUNT:abs, USES_REGISTERS:abs, VERSION_EQU_MAJOR:abs
	extrn	VERSION_EQU_MINOR:abs, VERSION_EQU_TEXT:abs, ALL_STATEMENT_HANDLERS:abs, TXT_ENTERD:abs, LINES_EPILOG_LOCALS:abs
	extrn	LINES_EPILOG:abs, LINES_LEAVEW:abs, LINES_LEAVED:abs, START_MODE_FLAGS:abs, START_WARNING_FLAGS:abs, START_VERSION:abs, FIRST_KEYWORD_SYMBOL:abs
	extrn	SYM_PROCBEG:abs, WARNING_FLAGS:abs, XREF_FILE_NAME_PTR:abs
CODE0	segment byte public 'CODE'
	assume	cs:CODE0
; FAR_SET_TEXT_EQUATE: far entry of SET_TEXT_EQUATE, for SET_DATE_TIME_EQUATES.
FAR_SET_TEXT_EQUATE:	call	SET_TEXT_EQUATE
	retf
; FAR_SET_CPU_EQUATE: far entry of SET_CPU_EQUATE.
FAR_SET_CPU_EQUATE:	call	SET_CPU_EQUATE
	retf
; ASSEMBLE_LINE_FAR: far entry of ASSEMBLE_LINE, for the ??date, ??time, ??filename and ??version
; lines.
ASSEMBLE_LINE_FAR:	call	ASSEMBLE_LINE
	retf
; ASSEMBLE_INIT: before each source file (FAR_ASSEMBLE_INIT in MAIN.ASM, ahead of that file's /i and
; /d options and ASSEMBLE): AX the version (TASM_VERSION), BX the hash table size, DI the banner, DH
; the INIT_MEMORY_FLAGS (bit 0: LISTING_DATA_AREA and LISTING_CODE_AREA given to the heap first; bit
; 1: KEYWORD_DATA_AREA given after the keywords are loaded). The state is cleared, every part of
; TASM started, and the keywords loaded: the 550 names of instructions and directives
; (STATEMENT_KEYWORD_COUNT; the first one's symbol at FIRST_KEYWORD_SYMBOL), then the symbols from
; SYM_LT and from NAMED_SLOTS on.
ASSEMBLE_INIT:	mov	word ptr ds:[TASM_VERSION], ax
	mov	byte ptr ds:[INIT_MEMORY_FLAGS], dh
	mov	byte ptr ds:[PASS_FLAGS], 0
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED+1], 0
	mov	word ptr ds:[HASH_TABLE_SIZE], bx
	xor	ax, ax
	mov	byte ptr ds:[LISTING_FILE_OPEN], al
	mov	byte ptr ds:[OBJ_FILE_OPEN], al
	mov	byte ptr ds:[FATAL_ERROR_CODE], al
	mov	byte ptr ds:[PASS_FLAGS], al
	mov	byte ptr ds:[TRIAL_PARSE_ACTIVE], al
	mov	byte ptr ds:[ERRORS_HELD_OFF], al
	mov	word ptr ds:[BANNER_STRING_PTR], di
	mov	byte ptr ds:[USED_386], al
	mov	byte ptr ds:[QDEBUG_MODULE_SET], al
	test	byte ptr ds:[INIT_MEMORY_FLAGS], 1
	je	@@1
	mov	si, LISTING_DATA_AREA
	call	MEMORY_PARAGRAPHS
	mov	si, LISTING_CODE_AREA
	call	MEMORY_PARAGRAPHS
@@1:	call	far ptr INCLUDE_PATHS_INIT
	call	far ptr SOURCE_INIT
	call	far ptr SYMBOLS_INIT
	call	far ptr PASS_LIST_INIT
	call	TOKENS_RESET
	call	far ptr ASSEMBLY_STATE_INIT
	call	far ptr OBJ_INIT
	call	far ptr XREF_POOL_RESET
	call	far ptr ERRORS_INIT
	call	far ptr ASSEMBLE_INIT_NOTHING
	call	far ptr KEPT_OPERANDS_INIT
	mov	ax, word ptr ds:[HASH_TABLE_SIZE]
	call	far ptr ALLOC_HASH_TABLE
	mov	bx, KEYWORD_LISTS
	mov	cx, STATEMENT_KEYWORD_COUNT
	call	far ptr LOAD_KEYWORDS
	mov	word ptr ds:[FIRST_KEYWORD_SYMBOL], ax
	call	far ptr REGISTERS_INIT
	mov	di, SYM_LT
	mov	bx, MACRO_KEYWORDS
	mov	cx, 92h
	xor	al, al
	call	far ptr FIND_KEYWORDS
	mov	di, NAMED_SLOTS
	mov	bx, NAMED_KEYWORDS
	mov	cx, 57h
	mov	al, 0FFh
	call	far ptr FIND_KEYWORDS
	test	byte ptr ds:[INIT_MEMORY_FLAGS], 2
	je	@@2
	mov	si, KEYWORD_DATA_AREA
	jmp	MEMORY_PARAGRAPHS
@@2:	ret
; ASSEMBLE_DONE: after a source file: the hash table freed and all sources closed.
ASSEMBLE_DONE:	call	far ptr ASSEMBLE_DONE_NOTHING
	call	far ptr FREE_HASH_TABLE
	call	far ptr CLOSE_ALL_SOURCES
	ret
; RECLAIM_MEMORY: when the heap runs out (far), give back the unused space of one pool: each kind is
; tried in turn (source buffers, source pool, symbol pools, the pass list's block, kept operands,
; the object pool, the cross-reference pool) until one has something to give. Carry set when none
; had; AX, CX, SI, DI and BP are kept. FREE_ALL_POOLS, below, gives back all of them.
RECLAIM_MEMORY:	push	ax
	push	cx
	push	si
	push	di
	push	bp
	call	far ptr RECLAIM_SOURCE_BLOCK
	jae	@@1
	call	far ptr RECLAIM_SOURCE_POOL
	jae	@@1
	call	far ptr RECLAIM_SYMBOL_POOLS
	jae	@@1
	call	far ptr RECLAIM_PASS_BLOCK
	jae	@@1
	call	far ptr RECLAIM_KEPT_OPERANDS
	jae	@@1
	call	far ptr OBJ_FREE_POOL
	jae	@@1
	call	far ptr XREF_POOL_FREE
@@1:	pop	bp
	pop	di
	pop	si
	pop	cx
	pop	ax
	retf
; ASSEMBLE: the assembly itself, with the listing, the object file and the cross-reference file. BX
; the source file's name, DX the object file's, SI the listing file's, DI the cross-reference file's
; (an empty name: no such file), CX the module name. The work is done by the far routine
; ASSEMBLE_PASSES, so that a fatal error, which comes back from it with carry set, can be tidied up
; here: the object file and the listing closed if open, an object file already written deleted, and
; a return with carry set straight to the caller of FAR_ASSEMBLE (the stack taken back to
; FATAL_EXIT_SP). Without a fatal error it returns to FAR_ASSEMBLE, which clears carry.
ASSEMBLE:	xor	al, al
	mov	byte ptr ds:[OBJ_FILE_OPEN], al
	mov	byte ptr ds:[LISTING_FILE_OPEN], al
	mov	byte ptr ds:[OBJ_FILE_WRITTEN], al
	mov	word ptr ds:[MODULE_NAME_PTR], cx
	mov	word ptr ds:[SOURCE_FILE_NAME_PTR], bx
	mov	word ptr ds:[OBJ_FILE_NAME_PTR], dx
	mov	word ptr ds:[LIST_FILE_NAME_PTR], si
	mov	word ptr ds:[XREF_FILE_NAME_PTR], di
	push	word ptr ds:[FATAL_EXIT_SP]
	call	far ptr ASSEMBLE_PASSES
	pop	word ptr ds:[FATAL_EXIT_SP]
	jb	@@1
	ret
@@1:	cmp	byte ptr ds:[OBJ_FILE_OPEN], 0
	je	@@2
	call	far ptr FAR_OBJ_FILE_DONE
@@2:	cmp	byte ptr ds:[LISTING_FILE_OPEN], 0
	je	@@3
	call	far ptr LIST_CLOSE
@@3:	cmp	byte ptr ds:[OBJ_FILE_WRITTEN], 0
	je	@@4
	mov	dx, word ptr ds:[OBJ_FILE_NAME_PTR]
	call	far ptr DOS_DELETE
@@4:	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	stc
	retf
; ASSEMBLE_PASSES: the passes over the source; carry clear on return (a fatal error comes back from
; any depth through FATAL_EXIT_SP with carry set). The mode, version, warning and listing flags are
; kept for each pass to start with. The first pass reads the source; then the lines kept from it are
; assembled again (PASS_REPLAY_LIST), once more after each time a location changed
; (LOCATION_CHANGED). When a construct asked for another pass (ANOTHER_PASS_NEEDED) all the lines
; are assembled a second time with PASSF_SECOND, and the listing is written in that pass; else,
; after the object file (WRITE_OBJECT_MODULE), a pass only for the listing (PASSF_LISTONLY). Last
; the cross-reference file.
ASSEMBLE_PASSES:	mov	word ptr ds:[FATAL_EXIT_SP], sp
	mov	ax, word ptr ds:[MODE_FLAGS]
	mov	word ptr ds:[START_MODE_FLAGS], ax
	mov	al, byte ptr ds:[STRUC_IS_UNION+1]
	mov	byte ptr ds:[START_VERSION], al
	mov	ax, word ptr ds:[WARNING_FLAGS]
	mov	word ptr ds:[START_WARNING_FLAGS], ax
	mov	ax, word ptr ds:[LISTING_FLAGS]
	mov	word ptr ds:[START_LIST_FLAGS], ax
	xor	al, al
	mov	byte ptr ds:[LOCATION_CHANGED], al
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED], al
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED+1], al
	dec	word ptr ds:[PASSES_LEFT]
	mov	bx, word ptr ds:[SOURCE_FILE_NAME_PTR]
	call	FIRST_PASS
@@1:	or	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	call	END_PASS_DATA_CHAINS
	call	far ptr FLUSH_ALL_SEGMENTS
	call	far ptr ERRORS_REWIND
	cmp	byte ptr ds:[ANOTHER_PASS_NEEDED], 0
	jne	@@3
	push	word ptr ds:[SOURCE_LINE_NUMBER]
	push	word ptr ds:[LINE_SOURCE]
	call	PASS_REPLAY_LIST
	pop	word ptr ds:[LINE_SOURCE]
	pop	word ptr ds:[SOURCE_LINE_NUMBER]
	call	far ptr FLUSH_ALL_FIXUPS
	cmp	byte ptr ds:[LOCATION_CHANGED], 0
	je	@@2
	call	far ptr OBJ_NEXT_PASS
	call	far ptr DROP_PASS_ERRORS
	call	RESET_DATA_CHAINS
	and	byte ptr ds:[PASS_FLAGS], not PASSF_REPLAY
	or	byte ptr ds:[PASS_FLAGS], PASSF_MOVED
	mov	byte ptr ds:[LOCATION_CHANGED], 0
	dec	word ptr ds:[PASSES_LEFT]
	call	PASS_RUN
	jmp	@@1
@@2:	and	byte ptr ds:[PASS_FLAGS], not (PASSF_MOVED+PASSF_SECOND+PASSF_LISTING)
	call	FOR_EACH_PUBLIC
	call	FOR_EACH_REFERENCED
	and	byte ptr ds:[PASS_FLAGS], not PASSF_REPLAY
	jmp	short @@7
@@3:	call	far ptr FLUSH_ALL_FIXUPS
	test	word ptr ds:[WARNING_FLAGS], WARNF_MCP
	je	@@4
	mov	cx, E_MODULE_PASS_DEPENDENT+ERRF_WARNING
	call	ERROR_REPORT
@@4:	call	RESET_DATA_CHAINS
	call	far ptr OBJ_NEXT_PASS
	call	far ptr DROP_PASS_ERRORS
	mov	byte ptr ds:[PASS_FLAGS], PASSF_SECOND	; (*1)
	dec	word ptr ds:[PASSES_LEFT]
	mov	si, word ptr ds:[LIST_FILE_NAME_PTR]
	cmp	byte ptr [si], 0
	je	@@5
	or	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	mov	di, word ptr ds:[SOURCE_FILE_NAME_PTR]
	mov	dx, word ptr ds:[LIST_FILE_NAME_PTR]
	mov	bx, word ptr ds:[BANNER_STRING_PTR]
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0FFh
	call	far ptr LIST_INIT
@@5:	call	PASS_REPLAY_LINES
	or	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	call	far ptr FLUSH_ALL_SEGMENTS
	call	far ptr FLUSH_ALL_FIXUPS
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	@@6
	call	far ptr LIST_TABLES
	xor	al, al
	mov	byte ptr ds:[PASS_FLAGS], al
	mov	byte ptr ds:[LISTING_FILE_OPEN], al
	mov	si, word ptr ds:[LIST_FILE_NAME_PTR]
	mov	byte ptr [si], al
@@6:	jmp	@@2
@@7:	mov	si, word ptr ds:[OBJ_FILE_NAME_PTR]
	cmp	byte ptr [si], 0
	je	@@8
	mov	dx, si
	mov	si, word ptr ds:[SOURCE_FILE_NAME_PTR]
	mov	bx, word ptr ds:[BANNER_STRING_PTR]
	mov	byte ptr ds:[OBJ_FILE_OPEN], 0FFh
	call	far ptr WRITE_OBJECT_MODULE
	mov	byte ptr ds:[OBJ_FILE_OPEN], 0
	mov	byte ptr ds:[OBJ_FILE_WRITTEN], 0FFh
@@8:	mov	si, word ptr ds:[LIST_FILE_NAME_PTR]
	cmp	byte ptr [si], 0
	je	@@9
	call	far ptr OBJ_FREE_ALL
	mov	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_LISTING
	mov	di, word ptr ds:[SOURCE_FILE_NAME_PTR]
	mov	dx, word ptr ds:[LIST_FILE_NAME_PTR]
	mov	bx, word ptr ds:[BANNER_STRING_PTR]
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0FFh
	call	far ptr LIST_INIT
	call	END_PASS_DATA_CHAINS
	call	far ptr ERRORS_REWIND
	call	PASS_REPLAY_LINES
	call	far ptr LIST_TABLES
	xor	al, al
	mov	byte ptr ds:[PASS_FLAGS], al
	mov	byte ptr ds:[LISTING_FILE_OPEN], al
@@9:	mov	si, word ptr ds:[XREF_FILE_NAME_PTR]
	cmp	byte ptr [si], 0
	je	@@10
	mov	dx, si
	mov	si, word ptr ds:[MODULE_NAME_PTR]
	mov	bx, word ptr ds:[BANNER_STRING_PTR]
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0FFh
	call	far ptr WRITE_XREF_FILE
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0
@@10:	clc
	retf
; ADD_INCLUDE_PATH_DX: ADD_INCLUDE_PATH for the name at DX.
ADD_INCLUDE_PATH_DX:	mov	bx, dx
	call	far ptr ADD_INCLUDE_PATH
	ret
; ASSEMBLE_LINE: tokenize and assemble the one line at ES:DI (a /d option's text, or one of the ??
; equates' EQU lines); a forward reference left unresolved is "Illegal forward reference".
ASSEMBLE_LINE:	call	SET_SOURCE_LINE
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED+1], 0FFh
	xor	si, si
	call	word ptr ds:[STATEMENT_DISPATCHER]
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED+1], 0
	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	je	@@1
	mov	cx, E_ILLEGAL_FORWARD_REFERENCE
	jmp	ERROR_REPORT
@@1:	ret
; three instructions that nothing reaches (no label): SOURCE_FILE_LINE and SOURCE_CONTEXT_NAME
; called one after the other, as NEXT_LINE does for the listing
	call	far ptr SOURCE_FILE_LINE
	call	far ptr SOURCE_CONTEXT_NAME
	ret
; FREE_ALL_POOLS: give back every pool's unused space (source, symbol, pass, operand, object; not
; the cross-reference pool), each pool's reclaim repeated while it succeeds (carry clear), then AX =
; the heap's free paragraphs (HEAP_FREE_PARAS).
FREE_ALL_POOLS:	call	far ptr RECLAIM_SOURCE_BLOCK
	jae	FREE_ALL_POOLS
@@1:	call	far ptr RECLAIM_SOURCE_POOL
	jae	@@1
@@2:	call	far ptr RECLAIM_SYMBOL_POOLS
	jae	@@2
@@3:	call	far ptr RECLAIM_PASS_BLOCK
	jae	@@3
@@4:	call	far ptr RECLAIM_KEPT_OPERANDS
	jae	@@4
@@5:	call	far ptr OBJ_FREE_POOL
	jae	@@5
	call	far ptr HEAP_FREE_PARAS
	ret
; MEMORY_PARAGRAPHS: the whole paragraphs between two far pointers at SI given to the heap
; (FREE_BLOCK).
MEMORY_PARAGRAPHS:	mov	cl, 4
	mov	ax, word ptr [si]
	add	ax, 0Fh
	shr	ax, cl
	add	ax, word ptr [si+2]
	mov	dx, word ptr [si+4]
	shr	dx, cl
	add	dx, word ptr [si+6]
	sub	dx, ax
	jbe	@@1
	call	far ptr FREE_BLOCK
@@1:	ret
; SET_CPU_EQUATE: @Cpu's value, five characters at CPU_EQU_VALUE_TEXT, from the processor flags (bit
; 0 always set).
SET_CPU_EQUATE:	mov	ax, word ptr ds:[MODE_FLAGS]
	mov	cx, ax
	and	ax, MODEF_PROCESSORS
	or	al, MODEF_JUMPS
	mov	bx, CPU_EQU_VALUE_TEXT
	call	PUT_HEX_WORD_AT_BX
	mov	bx, CPU_EQU_VALUE_TEXT
	mov	cx, 5
	call	far ptr NUMBER_SYMBOL
	mov	es, word ptr ds:[SYM_CPU]	; "@Cpu"
; SET_TEXT_EQUATE: make the symbol ES a text macro whose text is the one token AX (a symbol, its
; name the text: DGROUP for @data, the module name for @FileName, the digits for @Cpu and
; @CodeSize, ...), unless it is already something else.
SET_TEXT_EQUATE:	push	ax
	call	CHECK_TEXT_NAME
	pop	ax
	jne	@@1
	call	XREF_DEF_IF_LISTING
	jmp	DEFINE_TEXT_SYMBOL
@@1:	ret
; PUT_HEX_WORD_AT_BX: AX in four hex digits at DS:[BX], BX moved past them.
PUT_HEX_WORD_AT_BX:	push	ax
	mov	al, ah
	call	PUT_HEX_BYTE_AT_BX
	pop	ax
; PUT_HEX_BYTE_AT_BX: AL in two hex digits at DS:[BX].
PUT_HEX_BYTE_AT_BX:	mov	ah, al
	mov	cl, 4
	shr	al, cl
	call	PUT_HEX_DIGIT_AT_BX
	mov	al, ah
	and	al, 0Fh
; PUT_HEX_DIGIT_AT_BX: AL, 0 to 15, as a hex digit at DS:[BX].
PUT_HEX_DIGIT_AT_BX:	add	al, '0'
	cmp	al, '9'
	jbe	@@1
	add	al, 7
@@1:	mov	byte ptr [bx], al
	inc	bx
	ret
; STATEMENT_MASM: the MASM mode dispatcher: one statement of the tokenized line at SI. "word :" and
; "word =" and anything inside a structure are first tried as a name with one of the words at
; NAMED_KEYWORD_TABLE after it (NAMED_STATEMENT_TABLE); a word that is a keyword the emulated
; version knows goes to its handler in ALL_STATEMENT_HANDLERS; a macro to EXPAND_MACRO_CALL; a
; record or structure name gives data, with or without a name before it. A word that is a text macro
; or an alias, or has a text macro after it, is replaced and the statement tried again. Anything
; else is ERROR_UNKNOWN_STATEMENT.
STATEMENT_MASM:	call	far ptr RESET_OPERANDS
	call	TOKEN_POSITION
	push	cx
	call	NEXT_TOKEN_RAW_BACKSLASH
	pop	cx
	jb	@@3
@@1:	mov	bx, ax
	add	si, 2
	and	ah, ah
	je	@@2
	mov	word ptr ds:[STATEMENT_NAME_POS], cx
	push	bx
	push	dx
	call	TOKEN_POSITION
	mov	word ptr ds:[STATEMENT_RESTART_POS], cx
	call	NEXT_TOKEN_RAW_BACKSLASH
	mov	cx, ax
	mov	di, dx
	pop	dx
	pop	bx
	jb	@@6
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	@@10
	mov	ax, bx
	sub	ax, word ptr ds:[IDEAL_FIRST_KEYWORD]
	jb	@@9
	cmp	ax, word ptr ds:[MASM_KEYWORD_LIMIT]
	jae	@@9
	cmp	cx, word ptr ds:[KW_COLON]	; ":"
	je	@@10
	cmp	cx, word ptr ds:[KW_EQUALS]	; "="
	je	@@10
	jmp	short @@8
@@2:	jmp	ERROR_UNKNOWN_CHARACTER
@@3:	jmp	DIRECTIVE_START
@@4:	add	si, 2
	jmp	NAMED_STRUC_OR_RECORD_DATA
@@5:	jmp	STRUC_OR_RECORD_DATA
@@6:	mov	ax, dx
	call	IS_MACRO_WITH_BODY
	je	@@13
@@7:	mov	ax, dx
	call	IS_RECORD_OR_STRUC
	je	@@5
@@8:	mov	di, bx
	sub	di, word ptr ds:[FIRST_KEYWORD_SYMBOL]
	jb	@@14
	cmp	di, STATEMENT_KEYWORD_COUNT*2
	jae	@@14
	mov	es, bx
	call	NOTE_UNDEFINED_REF
	jmp	word ptr [di+ALL_STATEMENT_HANDLERS]
	ret
@@9:	mov	ax, dx
	call	IS_MACRO_WITH_BODY
	je	@@13
@@10:	mov	ax, di
	and	ah, ah
	je	@@11
	call	IS_RECORD_OR_STRUC
	je	@@4
@@11:	mov	ax, cx
	push	ss
	pop	es
	mov	di, word ptr ds:[NAMED_KEYWORD_TABLE]
	mov	cx, word ptr ds:[NAMED_KEYWORD_COUNT]
	repne scasw
	jne	@@7
	add	si, 2
	sub	di, NAMED_SLOTS+2
	jmp	word ptr [di+NAMED_STATEMENT_TABLE]
@@12:	ret
@@13:	cmp	cx, word ptr ds:[SYM_MACRO]	; "MACRO"
	je	@@10
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@12
	mov	bx, dx
	call	DIRECTIVE_START
	jne	@@12
	call	XREF_NOTE_USE
	call	RESTART_STATEMENT
	mov	byte ptr ds:[LOCATION_LISTED], 0FFh
	mov	ax, dx
	jmp	EXPAND_MACRO_CALL
@@14:	call	DIRECTIVE_START
	jne	@@18
	mov	ax, dx
	call	IS_TEXT_OR_ALIAS
	jne	@@15
	call	RESTART_STATEMENT
	sub	si, 2
	call	NEXT_TOKEN
	jb	@@18
	call	RESTART_AT_STATEMENT_NAME
	call	TOKEN_POSITION
	push	cx
	call	NEXT_TOKEN
	pop	cx
	jmp	@@1
@@15:	call	NEXT_TOKEN_RAW_BACKSLASH
	jb	@@16
	and	ah, ah
	je	@@16
	mov	ax, dx
	mov	bl, KIND_TEXT_MACRO
	call	IS_SYMBOL_OF_KIND
	jne	@@16
	call	RESTART_STATEMENT
	call	NEXT_TOKEN
	sub	si, 2
	call	RESTART_AT_STATEMENT_NAME
	call	TOKEN_POSITION
	push	cx
	call	NEXT_TOKEN_RAW
	pop	cx
	jmp	@@1
@@16:	push	ax
	sub	si, 2
	call	NEXT_TOKEN_RAW_BACKSLASH
	pop	cx
	mov	ax, dx
	call	IS_MACRO_WITH_BODY
	jne	@@17
	jmp	@@13
@@17:	mov	es, ax
	jmp	ERROR_UNKNOWN_STATEMENT
@@18:	jmp	SKIP_REST_OF_LINE
; ERROR_UNKNOWN_CHARACTER: "Unknown character": the statement begins with a punctuation mark.
ERROR_UNKNOWN_CHARACTER:	call	DIRECTIVE_START
	jne	@@1
	mov	cx, E_UNKNOWN_CHARACTER
	jmp	ERROR_REPORT
@@1:	ret
; STATEMENT_IDEAL_START: the Ideal mode dispatcher's entry: the operand pool started again
; (RESET_OPERANDS), then STATEMENT_IDEAL.
STATEMENT_IDEAL_START:	call	far ptr RESET_OPERANDS
; STATEMENT_IDEAL: one statement in Ideal mode: a macro, a keyword (ALL_STATEMENT_HANDLERS), a
; record or structure name for data, or a name followed by one of the 14 words of NAMED_SLOTS or by
; a record or structure name; else ERROR_UNKNOWN_STATEMENT.
STATEMENT_IDEAL	equ	$
	call	NEXT_TOKEN_RAW	; (*1)
	jb	@@2
	and	ah, ah
	je	ERROR_UNKNOWN_CHARACTER
	mov	bx, ax
	mov	ax, dx
	call	IS_MACRO_WITH_BODY
	je	@@1
	mov	ax, bx
	sub	ax, word ptr ds:[IDEAL_FIRST_KEYWORD]
	jb	@@4
	cmp	ax, word ptr ds:[MASM_KEYWORD_LIMIT]
	jae	@@4
	add	si, 2
	mov	di, bx
	sub	di, word ptr ds:[FIRST_KEYWORD_SYMBOL]
	mov	es, dx
	call	NOTE_UNDEFINED_REF
	jmp	word ptr [di+ALL_STATEMENT_HANDLERS]
@@1:	mov	bx, dx
	call	DIRECTIVE_START
	jne	@@3
	add	si, 2
	call	XREF_NOTE_USE
	mov	ax, dx
	jmp	EXPAND_MACRO_CALL
@@2:	jmp	DIRECTIVE_START
@@3:	ret
@@4:	mov	ax, dx
	call	IS_RECORD_OR_STRUC
	je	@@5
	push	bx
	push	dx
	add	si, 2
	call	NEXT_TOKEN_RAW
	pop	cx
	pop	bx
	jb	@@7
	push	dx
	mov	dx, cx
	push	ss
	pop	es
	mov	di, NAMED_SLOTS
	mov	cx, 0Eh
	repne scasw
	pop	ax
	jne	@@6
	add	si, 2
	sub	di, NAMED_SLOTS+2
	jmp	word ptr [di+NAMED_STATEMENT_TABLE]
@@5:	add	si, 2
	jmp	STRUC_OR_RECORD_DATA
@@6:	and	ah, ah
	je	@@7
	call	IS_RECORD_OR_STRUC
	jne	@@7
	add	si, 2
	jmp	NAMED_STRUC_OR_RECORD_DATA
@@7:	call	DIRECTIVE_START
	jne	STATEMENT_SKIP_LINE
	mov	es, dx
; ERROR_UNKNOWN_STATEMENT: a statement whose word (ES) is not known: in the first pass the line is
; only marked (as having a forward reference, and to be kept with its text), since the name may be
; defined later; after that ERROR_ILLEGAL_INSTRUCTION.
ERROR_UNKNOWN_STATEMENT:	call	NOTE_UNDEFINED_REF
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	ERROR_ILLEGAL_INSTRUCTION
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_KEEP_TEXT+LINEF_HAS_CODE+LINEF_FORWARD_REF
; STATEMENT_SKIP_LINE: skip the rest of the line: an unknown statement in a false conditional or in
; the first pass.
STATEMENT_SKIP_LINE:	jmp	SKIP_REST_OF_LINE
; ERROR_ILLEGAL_INSTRUCTION: "Illegal instruction", then the rest of the line skipped.
ERROR_ILLEGAL_INSTRUCTION:	mov	cx, E_ILLEGAL_INSTRUCTION
	call	ERROR_REPORT
	jmp	SKIP_REST_OF_LINE
; ERROR_PROCESSOR: "Illegal instruction for currently selected processor(s)".
ERROR_PROCESSOR:	mov	cx, E_WRONG_PROCESSOR
	jmp	ERROR_REPORT
; END_OF_STATEMENT: anything left on the line is "Extra characters on line".
END_OF_STATEMENT:	call	NEXT_TOKEN
	jb	@@1
	call	SKIP_REST_OF_LINE
	mov	cx, E_EXTRA_CHARACTERS_ON_LINE
	jmp	ERROR_REPORT
@@1:	ret
; DECORATE_PROC_NAME: DECORATE_PUBLIC_NAME for the procedure's name (STATEMENT_NAME_POS).
DECORATE_PROC_NAME:	mov	cx, word ptr ds:[STATEMENT_NAME_POS]
	jmp	DECORATE_PUBLIC_NAME
; RESTART_AT_STATEMENT_NAME: tokenize again from the statement's name (STATEMENT_NAME_POS)
; (inferred).
RESTART_AT_STATEMENT_NAME	label	near
	mov	ax, word ptr ds:[STATEMENT_NAME_POS]
	jmp	RESTART_LINE
; RESTART_STATEMENT: (MASM mode) tokenize the statement again from its saved start
; (STATEMENT_RESTART_POS).
RESTART_STATEMENT:	testflag	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	mov	ax, word ptr ds:[STATEMENT_RESTART_POS]
	jmp	RESTART_LINE
@@1:	ret
; EMIT_PENDING_PROLOG: before the first instruction of a procedure that needs one
; (PROCF_PROLOG_PENDING), queue its entry code. Zero flag set: go on with the statement; clear: skip
; it (a false conditional, or entry code queued, with this line again after it).
EMIT_PENDING_PROLOG:	call	DIRECTIVE_START
	jne	@@1
; EMIT_PROLOG_IF_PENDING: EMIT_PENDING_PROLOG past its DIRECTIVE_START test: outside a structure the
; entry code (QUEUE_PROLOG) and this line again are queued as a source of their own, unlisted
; without %MACS (UNLIST_UNDER_MACS).
EMIT_PROLOG_IF_PENDING	label	near
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_PROLOG_PENDING
	jne	@@2
@@1:	ret
@@2:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	@@3
	and	byte ptr ds:[PROC_LANGUAGE_FLAGS], not PROCF_PROLOG_PENDING
	push	bx
	push	cx
	push	dx
	call	SKIP_REST_OF_LINE
	call	UNLIST_UNDER_MACS
	mov	ax, word ptr ds:[SYM_PROCBEG]
	call	BEGIN_QUEUED_SOURCE
	call	QUEUE_PROLOG
	mov	si, LINE_BUFFER
	call	MACRO_STORE_LINE
	call	READ_QUEUED_SOURCE
	pop	dx
	pop	cx
	pop	bx
	xor	al, al
	dec	al
	ret
@@3:	xor	al, al
	ret
; DIRECTIVE_START_CTL: DIRECTIVE_START for the listing-control directives (%LIST, %MACS, %CREF,
; %CONDS, TITLE, ...): in the listing-only pass the line is listed only under %CTLS
; (LISTF_CONTROLS); zero flag clear inside a false conditional.
DIRECTIVE_START_CTL:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	IN_FALSE_CONDITIONAL
	testflag	word ptr ds:[LISTING_FLAGS], LISTF_CONTROLS
	jne	IN_FALSE_CONDITIONAL
	call	far ptr UNLIST_LINE
	jmp	short IN_FALSE_CONDITIONAL
; DIRECTIVE_START_LIST: DIRECTIVE_START for the listing format directives (PAGE, SUBTTL, %NEWPAGE,
; %PAGESIZE, %BIN, %PUSHLCTL, ...): zero flag clear (skipped) outside the listing-only pass
; (PASSF_LISTONLY); in it the line is listed only under %CTLS (LISTF_CONTROLS), and skipped
; inside a false conditional.
DIRECTIVE_START_LIST:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@1
	testflag	word ptr ds:[LISTING_FLAGS], LISTF_CONTROLS
	jne	IN_FALSE_CONDITIONAL
	call	far ptr UNLIST_LINE
	jmp	short IN_FALSE_CONDITIONAL
@@1:	xor	al, al
	dec	al
	ret
; DIRECTIVE_START_COND: DIRECTIVE_START for the conditionals (IF, IFE, IF1 ...): in the listing-only
; pass the line is kept out of the listing unless %CONDS (LISTF_FALSE_CONDS), and with %CONDS it
; goes on as DIRECTIVE_START does (LISTF_LIST); in the other passes only IN_FALSE_CONDITIONAL.
DIRECTIVE_START_COND:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	IN_FALSE_CONDITIONAL
	testflag	word ptr ds:[LISTING_FLAGS], LISTF_FALSE_CONDS
	jne	DIRECTIVE_START
	call	far ptr UNLIST_LINE
; DIRECTIVE_START (and the _CTL, _LIST and _COND forms above, which fall or jump into it): every
; directive handler begins here: in the listing-only pass (PASSF_LISTONLY) the line is kept out of
; the listing (UNLIST_LINE) unless the list control says to show such lines (LISTING_FLAGS:
; LISTF_LIST here, LISTF_CONTROLS and LISTF_FALSE_CONDS in the other forms); then
; IN_FALSE_CONDITIONAL: zero flag clear (skip the directive) inside a false conditional. AL is
; changed.
DIRECTIVE_START:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	IN_FALSE_CONDITIONAL
	testflag	word ptr ds:[LISTING_FLAGS], LISTF_LIST
	jne	IN_FALSE_CONDITIONAL
	call	far ptr UNLIST_LINE
; IN_FALSE_CONDITIONAL: zero flag set when the line is to be assembled, clear while assembly is off
; in a false conditional (COND_FALSE_LEVEL not 0); such a line is kept out of the listing-only
; pass's listing unless %CONDS (LISTF_FALSE_CONDS). AL is changed when the flag comes back clear.
IN_FALSE_CONDITIONAL:	cmp	byte ptr ds:[COND_FALSE_LEVEL], 0
	jne	@@1
	ret
@@1:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@2
	testflag	word ptr ds:[LISTING_FLAGS], LISTF_FALSE_CONDS
	jne	@@3
	call	far ptr UNLIST_LINE
@@2:	xor	al, al
	dec	al
@@3:	ret
; QUEUE_PROLOG: a procedure's entry code queued as source lines, by its prolog type
; (PROLOG_HANDLERS: NORMAL, WINDOWS, ODDNEAR, ODDFAR); nothing without a language.
QUEUE_PROLOG:	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_LANGUAGE_GIVEN
	jne	@@1
	ret
@@1:	mov	al, byte ptr ds:[PROC_LANGUAGE_FLAGS]
	and	ax, PROCF_PROLOG_TYPE
	shl	ax, 1
	mov	bx, ax
	jmp	word ptr [bx+PROLOG_HANDLERS]
; PROLOG_WINDOWS: a WINDOWS procedure's entry: a far one gets the Windows entry lines, then the
; locals; a near one the normal entry.
PROLOG_WINDOWS:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	je	PROLOG_NORMAL
	mov	bx, PROLOG_WINDOWS_LINES
	call	QUEUE_TEXT_LINES
	jmp	short PROLOG_LOCALS
; PROLOG_ODDNEAR: an ODDNEAR procedure's entry: INC BP and the frame for a near one, the plain frame
; for a far one.
PROLOG_ODDNEAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	jne	PROLOG_FRAME
	jmp	short PROLOG_INC_BP
; PROLOG_ODDFAR: an ODDFAR procedure's entry: INC BP and the frame for a far one, the plain frame
; for a near one.
PROLOG_ODDFAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	je	PROLOG_FRAME
; PROLOG_INC_BP: queue INC BP / PUSH BP / MOV BP,SP, then the locals and USES registers.
PROLOG_INC_BP:	mov	bx, PROLOG_INC_BP_LINES
	call	QUEUE_TEXT_LINES
	jmp	short PROLOG_LOCALS
; PROLOG_NORMAL: the entry code of NORMAL (and of a near WINDOWS procedure): the frame
; (PROLOG_FRAME) only when there are arguments or locals, then the USES registers.
PROLOG_NORMAL:	mov	ax, word ptr ds:[PROC_ARG_SIZE]
	or	ax, word ptr ds:[PROC_ARG_SIZE+2]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	PROLOG_USES
; PROLOG_FRAME: queue PUSH BP / MOV BP,SP, or ENTERW for 186 or later code (MODEF_P186), then the
; locals and USES registers.
PROLOG_FRAME:	testflag	word ptr ds:[MODE_FLAGS], MODEF_P186
	jne	PROLOG_ENTERW
	mov	bx, PROLOG_FRAME_LINES
	call	QUEUE_TEXT_LINES
; PROLOG_LOCALS: queue SUB SP,n for the locals (PROC_LOCAL_SIZE), if there are any.
PROLOG_LOCALS:	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	PROLOG_USES
	call	BEGIN_TEXT_BUFFER
	mov	si, TXT_SUB_SP
	jmp	short PROLOG_STORE_LINE
; PROLOG_ENTERW: queue ENTERW n,0, or the line at TXT_ENTERD for a 32-bit stack.
PROLOG_ENTERW:	call	BEGIN_TEXT_BUFFER
	cmp	byte ptr ds:[SIMPLIFIED_SEG_DEPTH+1], 0
	mov	si, TXT_ENTERW
	je	PROLOG_STORE_LINE
	mov	si, TXT_ENTERD
; PROLOG_STORE_LINE: the line from the text SI finished and queued (QUEUE_BUFFER_LINE).
PROLOG_STORE_LINE:	call	FORMAT_TEXT
	call	QUEUE_BUFFER_LINE
; PROLOG_USES: queue a PUSH for each USES register.
PROLOG_USES:	mov	bx, USES_REGISTERS
	mov	cl, byte ptr ds:[USES_COUNT]
	xor	ch, ch
	jcxz	@@2
@@1:	push	cx
	push	bx
	call	BEGIN_TEXT_BUFFER
	mov	si, TXT_PUSH
	call	FORMAT_TEXT
	pop	bx
	mov	ax, word ptr [bx]
	push	bx
	call	COPY_SYMBOL_NAME
	call	QUEUE_BUFFER_LINE
	pop	bx
	pop	cx
	add	bx, 2
	loop	@@1
@@2:	ret
; QUEUE_EPILOG: a procedure's exit code queued as source lines: a POP for each USES register, last
; first, then by the prolog type (EPILOG_HANDLERS). The return itself is not queued here.
QUEUE_EPILOG:	mov	bx, USES_REGISTERS
	mov	cl, byte ptr ds:[USES_COUNT]
	xor	ch, ch
	jcxz	@@2
	add	bx, cx
	add	bx, cx
@@1:	sub	bx, 2
	push	cx
	push	bx
	call	BEGIN_TEXT_BUFFER
	mov	si, TXT_POP
	call	FORMAT_TEXT
	pop	bx
	mov	ax, word ptr [bx]
	push	bx
	call	COPY_SYMBOL_NAME
	call	QUEUE_BUFFER_LINE
	pop	bx
	pop	cx
	loop	@@1
@@2:	mov	al, byte ptr ds:[PROC_LANGUAGE_FLAGS]
	and	ax, PROCF_PROLOG_TYPE
	shl	ax, 1
	mov	bx, ax
	jmp	word ptr [bx+EPILOG_HANDLERS]
; EPILOG_WINDOWS: the exit code of a far WINDOWS procedure: SUB BP,2 / MOV SP,BP when there are
; locals, then EPILOG_WINDOWS_LINES; a near one as NORMAL.
EPILOG_WINDOWS:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	je	EPILOG_NORMAL
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	@@1
	mov	bx, EPILOG_LOCALS_LINES
	call	QUEUE_TEXT_LINES
@@1:	mov	bx, EPILOG_WINDOWS_LINES
	jmp	short EPILOG_QUEUE_LINES
; EPILOG_ODDNEAR: an ODDNEAR procedure's exit: the odd frame removed for a near one, the plain frame
; for a far one.
EPILOG_ODDNEAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	jne	EPILOG_FRAME
	jmp	short EPILOG_ODD
; EPILOG_ODDFAR: an ODDFAR procedure's exit: the odd frame removed for a far one, the plain frame
; for a near one.
EPILOG_ODDFAR:	test	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
	je	EPILOG_FRAME
; EPILOG_ODD: queue MOV SP,BP (when there are locals), POP BP and DEC BP.
EPILOG_ODD:	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	mov	bx, LINES_ODD_EPILOG
	je	EPILOG_QUEUE_LINES
	mov	bx, LINES_ODD_EPILOG_LOCALS
	jmp	short EPILOG_QUEUE_LINES
; EPILOG_NORMAL: the exit code of NORMAL: nothing without arguments and locals, else EPILOG_FRAME.
EPILOG_NORMAL:	mov	ax, word ptr ds:[PROC_ARG_SIZE]
	or	ax, word ptr ds:[PROC_ARG_SIZE+2]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	EPILOG_NONE
; EPILOG_FRAME: queue MOV SP,BP (when there are locals) and POP BP, or for 186 or later code
; (MODEF_P186) LEAVEW, LEAVED with a 32-bit stack.
EPILOG_FRAME:	test	byte ptr ds:[MODE_FLAGS], MODEF_P186
	jne	@@1
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	or	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	mov	bx, LINES_EPILOG
	je	EPILOG_QUEUE_LINES
	mov	bx, LINES_EPILOG_LOCALS
	jmp	short EPILOG_QUEUE_LINES
@@1:	mov	bx, LINES_LEAVEW
	cmp	byte ptr ds:[SIMPLIFIED_SEG_DEPTH+1], 0
	je	EPILOG_QUEUE_LINES
	mov	bx, LINES_LEAVED
; EPILOG_QUEUE_LINES: the lines listed at BX queued (QUEUE_TEXT_LINES).
EPILOG_QUEUE_LINES:	jmp	short QUEUE_TEXT_LINES
; EPILOG_NONE: return: a NORMAL procedure without a frame has no exit code.
EPILOG_NONE:	ret
; QUEUE_TEXT_LINES: queue the source lines whose addresses are listed at BX, up to a 0
; (MACRO_STORE_LINE for each).
QUEUE_TEXT_LINES:	mov	cx, word ptr [bx]
	jcxz	@@1
	add	bx, 2
	push	bx
	mov	si, cx
	call	MACRO_STORE_LINE
	pop	bx
	jmp	QUEUE_TEXT_LINES
@@1:	ret
; UNLIST_UNDER_MACS: in the listing-only pass with %MACS on (LISTF_MACROS) the current line is kept
; out of the listing (UNLIST_LINE_ALWAYS), the lines made from it being listed.
UNLIST_UNDER_MACS:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@1
	testflag	word ptr ds:[LISTING_FLAGS], LISTF_MACROS
	je	@@1
	call	far ptr UNLIST_LINE_ALWAYS
@@1:	ret
; NEED_OPERAND: an instruction's operand (PARSE_OPERAND: ES); none is ERROR_TOO_FEW_OPERANDS.
NEED_OPERAND:	call	PARSE_OPERAND
	jb	ERROR_TOO_FEW_OPERANDS
	ret
; ERROR_TOO_FEW_OPERANDS: "Too few operands to instruction", with an empty operand made (ES).
ERROR_TOO_FEW_OPERANDS:	call	NEW_OPERAND
	mov	cx, E_TOO_FEW_OPERANDS
	jmp	ERROR_REPORT
; PARSE_TWO_OPERANDS: an instruction's two operands "op1, op2": AX the first operand, ES the second
; (both PARSE_OPERAND); "Too few operands to instruction" when the first or the comma is missing,
; "Need address or register" when the second is, which is only a warning with QUIRKS (MODEF_NOQUIRKS
; clear); an empty operand is made in each case. The callers encode afterwards.
PARSE_TWO_OPERANDS:	call	PARSE_OPERAND
; PARSE_SECOND_OPERAND: PARSE_TWO_OPERANDS after its first PARSE_OPERAND, whose carry it tests.
PARSE_SECOND_OPERAND:	jb	@@1
	call	NEXT_TOKEN
	jb	@@2
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	jne	@@2
	add	si, 2
	push	es
	call	PARSE_OPERAND
	pop	ax
	jb	ERROR_NEED_ADDRESS
	ret
@@1:	call	NEW_OPERAND
@@2:	push	es
	call	ERROR_TOO_FEW_OPERANDS
	pop	ax
	ret
; ERROR_NEED_ADDRESS: "Need address or register", only a warning with QUIRKS (MODEF_NOQUIRKS clear),
; with an empty operand made (ES); AX is kept.
ERROR_NEED_ADDRESS:	push	ax
	call	NEW_OPERAND
	pop	ax
	mov	cx, E_NEED_ADDRESS_OR_REGISTER
	testflag	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	jne	@@1
	or	cx, ERRF_WARNING
@@1:	call	ERROR_REPORT
	ret
; PARSE_THREE_OPERANDS: SHLD's and SHRD's three operands "op1, op2, op3": DX the first, AX the
; second, ES the third; "Too few operands to instruction" when the first operand or a comma is
; missing, "Need address or register" when the second or third is (empty operands made);
; ENC_DOUBLE_SHIFT encodes afterwards (ENC_DOUBLE_SHIFT_EMIT).
PARSE_THREE_OPERANDS:	call	PARSE_OPERAND
	jb	@@1
	call	NEXT_TOKEN
	jb	@@2
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	jne	@@2
	add	si, 2
	push	es
	call	PARSE_OPERAND
	pop	ax
	jb	@@4
	push	ax
	call	NEXT_TOKEN
	pop	dx
	jb	@@3
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	jne	@@3
	add	si, 2
	push	es
	push	dx
	call	PARSE_OPERAND
	pop	dx
	pop	ax
	jb	@@5
	ret
@@1:	call	NEW_OPERAND
@@2:	push	es
	call	NEW_OPERAND
	pop	ax
@@3:	push	ax
	push	es
	call	ERROR_TOO_FEW_OPERANDS
	pop	ax
	pop	dx
	ret
@@4:	push	ax
	call	NEW_OPERAND
	pop	dx
	mov	ax, es
@@5:	push	dx
; PARSE_THREE_OPERANDS_TAIL: the end of PARSE_THREE_OPERANDS for a missing second or third operand.
PARSE_THREE_OPERANDS_TAIL:	call	ERROR_NEED_ADDRESS
	pop	dx
	ret
; PARSE_FIELD_AND_OPERANDS: the operands of SETFIELD and GETFIELD: DX a record field's name, then
; two operands (PARSE_TWO_OPERANDS: AX, ES); without a field name E_NEED_RECORD_FIELD_NAME, DX 0 and
; empty operands.
PARSE_FIELD_AND_OPERANDS:	call	NEXT_TOKEN
	jb	@@1
	mov	ax, dx
	and	ah, ah
	je	@@1
	mov	bl, KIND_RECORD_FIELD
	call	IS_SYMBOL_OF_KIND
	jne	@@1
	add	si, 2
	push	ax
	call	PARSE_TWO_OPERANDS
	pop	dx
	ret
@@1:	mov	cx, E_NEED_RECORD_FIELD_NAME
	call	ERROR_REPORT
	xor	dx, dx
	push	dx
	call	NEW_OPERAND
	push	es
	call	NEW_OPERAND
	pop	ax
	pop	dx
	ret
	db	0
CODE0	ends
C0F9B	segment byte public 'CODE'
	assume	cs:C0F9B
; SET_DATE_TIME_EQUATES: at the start of the assembly: the texts of ??date (DOS's date in the
; country's order), ??time (DOS's time), both with the country's separators, ??filename (the module
; name, blank-padded to 8) and ??version (TASM_VERSION) filled in; @FileName (unless the name is
; empty) and @Cpu set; then the four EQU lines assembled.
SET_DATE_TIME_EQUATES:	call	far ptr GET_DATE
	mov	byte ptr ds:[DATE_EQU_SEPARATOR1], al
	mov	byte ptr ds:[DATE_EQU_SEPARATOR2], al
	mov	al, ch
	call	TWO_DIGITS
	mov	word ptr ds:[DATE_TEXT], ax
	mov	al, cl
	call	TWO_DIGITS
	mov	word ptr ds:[DATE_EQU_FIELD2], ax
	mov	al, dh
	call	TWO_DIGITS
	mov	word ptr ds:[DATE_EQU_FIELD3], ax
	call	far ptr GET_TIME
	mov	byte ptr ds:[TIME_EQU_SEPARATOR1], al
	mov	byte ptr ds:[TIME_EQU_SEPARATOR2], al
	mov	al, ch
	call	TWO_DIGITS
	mov	word ptr ds:[TIME_EQU_HOURS], ax
	mov	al, cl
	call	TWO_DIGITS
	mov	word ptr ds:[TIME_EQU_MINUTES], ax
	mov	al, dh
	call	TWO_DIGITS
	mov	word ptr ds:[TIME_EQU_SECONDS], ax
	mov	di, FILENAME_EQU_NAME
	mov	si, word ptr ds:[MODULE_NAME_PTR]
	mov	cx, 8
	xor	dx, dx
	push	ss
	pop	es
@@1:	lodsb
	and	al, al
	je	@@2
	stosb
	inc	dx
	loop	@@1
	jmp	short @@3
@@2:	mov	al, ' '
	rep stosb
@@3:	mov	bx, word ptr ds:[MODULE_NAME_PTR]
	mov	cx, dx
	jcxz	@@4
	call	far ptr FIND_SYMBOL_OR_NUMBER
	mov	es, word ptr ds:[SYM_FILENAME]	; "@FileName"
	mov	ax, dx
	call	far ptr FAR_SET_TEXT_EQUATE
@@4:	call	far ptr FAR_SET_CPU_EQUATE
	mov	al, byte ptr ds:[TASM_VERSION]
	call	TWO_DIGITS
	mov	word ptr ds:[VERSION_EQU_MINOR], ax
	mov	al, byte ptr ds:[TASM_VERSION+1]
	call	TWO_DIGITS
	mov	word ptr ds:[VERSION_EQU_MAJOR], ax
	push	ds
	pop	es
	mov	di, DATE_EQU_TEXT
	call	far ptr ASSEMBLE_LINE_FAR
	push	ds
	pop	es
	mov	di, TIME_EQU_TEXT
	call	far ptr ASSEMBLE_LINE_FAR
	push	ds
	pop	es
	mov	di, FILENAME_EQU_TEXT
	call	far ptr ASSEMBLE_LINE_FAR
	push	ds
	pop	es
	mov	di, VERSION_EQU_TEXT
	call	far ptr ASSEMBLE_LINE_FAR
	retf
; TWO_DIGITS: AL, below 100, as two decimal digits: the tens in AL, the ones in AH.
TWO_DIGITS:	mov	ah, '0'-1
@@1:	inc	ah
	sub	al, 0Ah
	jae	@@1
	add	al, '0'+10
	xchg	al, ah
	ret
C0F9B	ends
	end
