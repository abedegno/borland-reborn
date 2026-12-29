; ASSEMBLE.ASM: the assembly of one source file. ASSEMBLE_INIT starts the parts of TASM and loads
; the keywords, ASSEMBLE runs the passes, ASSEMBLE_STATEMENT takes a line and calls the routine of
; its statement through the dispatcher that SELECT_DISPATCHER chose; then come the routines that
; directives and instructions begin with (DIRECTIVE_START, PARSE_TWO_OPERANDS).
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286
	locals
	include	RECORDS.INC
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
	public	ASSEMBLE_INIT, ASSEMBLE_DONE, RECLAIM_MEMORY, ASSEMBLE, ADD_INCLUDE_PATH_DX, ASSEMBLE_LINE
	public	FREE_ALL_POOLS, SELECT_DISPATCHER, SET_CPU_EQUATE, SET_TEXT_EQUATE, NEXT_LINE
	public	ERROR_PROCESSOR, END_OF_STATEMENT, DECORATE_PROC_NAME, RESTART_STATEMENT
	public	EMIT_PENDING_PROLOG, EMIT_PROLOG_IF_PENDING, DIRECTIVE_START_CTL, DIRECTIVE_START_LIST
	public	DIRECTIVE_START_COND, DIRECTIVE_START, NEED_OPERAND, PARSE_TWO_OPERANDS
	public	PARSE_SECOND_OPERAND, PARSE_THREE_OPERANDS
; routines of the other modules
	extrn	ADD_DIGIT_NAME:near, CHECK_OPEN_BLOCKS:near, CHECK_TEXT_NAME:near, DECORATE_PUBLIC_NAME:near
	extrn	DEFINE_TEXT_SYMBOL:near, EMIT_PROLOG:near, ERROR_REPORT:near, FIND_KEYWORDS:near
	extrn	FIND_SYMBOL_OR_NUMBER:near, FOR_EACH_PUBLIC:near, FOR_EACH_REFERENCED:near
	extrn	FREE_KEPT_OPERANDS:near, FREE_PENDING_LISTS:near, HOOK_DIVIDE:near, IS_MACRO_WITH_BODY:near
	extrn	IS_RECORD_OR_STRUC:near, IS_TEXT_MACRO:near, IS_TEXT_OR_ALIAS:near, LOAD_KEYWORDS:near
	extrn	NAMED_STRUC_OR_RECORD_DATA:near, NEW_OPERAND:near, NEXT_TOKEN:near, NEXT_TOKEN_RAW:near
	extrn	NEXT_TOKEN_RAW_BACKSLASH:near, NOTE_UNDEFINED_REF:near, OPERANDS_INIT:near
	extrn	PARSE_OPERAND:near, PASS_LIST_INIT:near, PASS_NOTE_LINE:near, PASS_REPLAY_LINES:near
	extrn	PASS_REPLAY_LIST:near, PASS_RUN:near, PASS_STATE_INIT:near, READ_SOURCE_LINE:near
	extrn	RECLAIM_PASS_BLOCK:near, REGISTERS_INIT:near, RESET_OPERANDS:near, RESTART_LINE:near
	extrn	SET_SOURCE_LINE:near, SKIP_REST_OF_LINE:near, EXPAND_MACRO_CALL:near
	extrn	STRUC_OR_RECORD_DATA:near, TOKENS_RESET:near, TOKEN_POSITION:near, UNHOOK_DIVIDE:near
	extrn	XREF_DEF_IF_LISTING:near, XREF_NOTE_USE:near
	extrn	ADD_INCLUDE_PATH:far, ALLOC_HASH_TABLE:far, BEGIN_SOURCE_FILE:far, CLOSE_ALL_SOURCES:far
	extrn	DOS_DELETE:far, DROP_PASS_ERRORS:far, END_PASS_DATA_CHAINS:far, ERRORS_INIT:far
	extrn	ERRORS_REWIND:far, FAR_LIST_SOURCE_LINE:far, FAR_OBJ_FILE_DONE:far, FAR_SOURCE_DEPTH:far
	extrn	FLUSH_ALL_FIXUPS:far, FLUSH_ALL_SEGMENTS:far, FREE_BLOCK:far, FREE_HASH_TABLE:far
	extrn	GET_DATE:far, GET_TIME:far, HEAP_FREE_PARAS:far, INCLUDE_PATHS_INIT:far, LIST_CLOSE:far
	extrn	LIST_DEPTH:far, LIST_INIT:far, LIST_LOCATION_RETF:far, LIST_TABLES:far, LIST_TEXT:far
	extrn	OBJ_FREE_ALL:far, OBJ_FREE_POOL:far, OBJ_INIT:far, OBJ_NEXT_PASS:far
	extrn	RECLAIM_SOURCE_BLOCK:far, RECLAIM_SOURCE_POOL:far, RECLAIM_SYMBOL_POOLS:far
	extrn	REPORT_ERRORS_HERE:far, RESET_DATA_CHAINS:far, SOURCE_CONTEXT_NAME:far, SOURCE_FILE_LINE:far
	extrn	SOURCE_INIT:far, SYMBOLS_INIT:far, UNLIST_LINE:far, WRITE_OBJECT_MODULE:far
	extrn	WRITE_XREF_FILE:far, XREF_POOL_FORGET:far, XREF_POOL_FREE:far
; the variables and tables of DATA.ASM this module uses
	extrn	ANON_LABEL_COUNTER:abs, ANOTHER_PASS_NEEDED:abs, BANNER_STRING_PTR:abs, COND_FALSE_LEVEL:abs
	extrn	CPU_EQU_VALUE_TEXT:abs, CURRENT_STRUCTURE:abs, DATE_EQU_FIELD2:abs, DATE_EQU_FIELD3:abs
	extrn	DATE_EQU_SEPARATOR1:abs, DATE_EQU_SEPARATOR2:abs, DATE_EQU_TEXT:abs, DATE_TEXT:abs
	extrn	END_SEEN:abs, ERRORS_HELD_OFF:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs
	extrn	FILENAME_EQU_NAME:abs, FILENAME_EQU_TEXT:abs, FIRST_KEYWORD_SYMBOL:abs, HASH_TABLE_SIZE:abs
	extrn	IDEAL_FIRST_KEYWORD:abs, INIT_MEMORY_FLAGS:abs, KEYWORD_DATA_AREA:abs, KW_COLON:abs
	extrn	KW_COMMA:abs, KW_EQUALS:abs, LINE_SOURCE:abs, LINE_START_ANON_LABEL:abs
	extrn	LINE_START_LOCATION:abs, LINE_STATUS_FLAGS:abs, LISTING_CODE_AREA:abs, LISTING_DATA_AREA:abs
	extrn	LISTING_FILE_OPEN:abs, LISTING_FLAGS:abs, LIST_FILE_NAME_PTR:abs, LOCATION_CHANGED:abs
	extrn	LOCATION_COUNTER:abs, LOCATION_LISTED:abs, MACRO_KEYWORDS:abs, MAIN_SOURCE_HANDLE:abs
	extrn	MASM_KEYWORD_LIMIT:abs, MODE_FLAGS:abs, MODULE_NAME_PTR:abs, NAMED_HANDLER_BASE:abs
	extrn	NAMED_KEYWORDS:abs, NAMED_KEYWORD_COUNT:abs, NAMED_KEYWORD_TABLE:abs, NAMED_SLOTS:abs
	extrn	NAMED_STATEMENT_TABLE:abs, OBJ_FILE_NAME_PTR:abs, OBJ_FILE_OPEN:abs, OBJ_FILE_WRITTEN:abs
	extrn	PASSES_LEFT:abs, PASS_FLAGS:abs, PROC_LANGUAGE_FLAGS:abs, QDEBUG_MODULE_SET:abs
	extrn	SOURCE_FILE_NAME_PTR:abs, SOURCE_LINE_NUMBER:abs, START_LIST_FLAGS:abs
	extrn	START_MODE_FLAGS:abs, START_WARNING_FLAGS:abs, STATEMENT_DISPATCHER:abs
	extrn	STATEMENT_HANDLER_TABLE:abs, STATEMENT_KEYWORDS:abs, STATEMENT_NAME_POS:abs
	extrn	STATEMENT_RESTART_POS:abs, SYM_CPU:abs, SYM_FILENAME:abs, SYM_LT:abs, SYM_MACRO:abs
	extrn	TASM_VERSION:abs, TIME_EQU_HOURS:abs, TIME_EQU_MINUTES:abs, TIME_EQU_SECONDS:abs
	extrn	TIME_EQU_SEPARATOR1:abs, TIME_EQU_SEPARATOR2:abs, TIME_EQU_TEXT:abs, TRIAL_PARSE_ACTIVE:abs
	extrn	USED_386:abs, VERSION_EQU_MAJOR:abs, VERSION_EQU_MINOR:abs, VERSION_EQU_TEXT:abs
	extrn	WARNING_FLAGS:abs, XREF_FILE_NAME_PTR:abs
CODE0	segment byte public 'CODE'
	assume	cs:CODE0
; ASSEMBLE_INIT: before each source file (FAR_ASSEMBLE_INIT in MAIN.ASM, ahead of that file's /i and
; /d options and ASSEMBLE): AX the version (TASM_VERSION), BX the hash table size, DI the banner, DH
; the INIT_MEMORY_FLAGS (bit 0: LISTING_DATA_AREA and LISTING_CODE_AREA given to the heap first; bit
; 1: KEYWORD_DATA_AREA given after the keywords are loaded). The state is cleared, every part of
; TASM started, and the keywords loaded: the 530 names of instructions and directives
; (STATEMENT_KEYWORDS), then the other lists.
ASSEMBLE_INIT:	mov	word ptr ds:[TASM_VERSION], ax
	mov	byte ptr ds:[INIT_MEMORY_FLAGS], dh
	mov	byte ptr ds:[PASS_FLAGS], 0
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
	call	PASS_LIST_INIT
	call	TOKENS_RESET
	call	PASS_STATE_INIT
	call	far ptr OBJ_INIT
	call	far ptr XREF_POOL_FORGET
	call	far ptr ERRORS_INIT
	call	HOOK_DIVIDE
	call	OPERANDS_INIT
	mov	ax, word ptr ds:[HASH_TABLE_SIZE]
	call	far ptr ALLOC_HASH_TABLE
	mov	bx, STATEMENT_KEYWORDS
	mov	cx, STATEMENT_KEYWORD_COUNT
	call	LOAD_KEYWORDS
	mov	word ptr ds:[FIRST_KEYWORD_SYMBOL], ax
	add	ax, 2*IDEAL_SKIPPED_KEYWORDS
	mov	word ptr ds:[IDEAL_FIRST_KEYWORD], ax
	call	REGISTERS_INIT
	mov	di, SYM_LT
	mov	bx, MACRO_KEYWORDS
	mov	cx, 61h
	xor	al, al
	call	FIND_KEYWORDS
	mov	di, NAMED_SLOTS
	mov	bx, NAMED_KEYWORDS
	mov	cx, 53h
	mov	al, 0FFh
	call	FIND_KEYWORDS
	test	byte ptr ds:[INIT_MEMORY_FLAGS], 2
	je	@@2
	mov	si, KEYWORD_DATA_AREA
	jmp	MEMORY_PARAGRAPHS
@@2:	ret
; ASSEMBLE_DONE: after assembling: the divide hook given back, the tables freed.
ASSEMBLE_DONE:	call	UNHOOK_DIVIDE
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
	call	RECLAIM_PASS_BLOCK
	jae	@@1
	call	FREE_KEPT_OPERANDS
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
; ASSEMBLE: the assembly itself: the passes over the source (more when /m asks and the module is
; pass dependent), with the listing, the object file and the cross-reference file. BX the source
; file's name, DX the object file's, SI the listing file's, DI the cross-reference file's (an empty
; name: no such file), CX the module name. The work is done by an inner far call (@@5), so that a
; fatal error, which comes back from it with carry set, can be tidied up here: the object file and
; the listing closed if open, an object file already written deleted, and a return with carry set
; straight to the caller of FAR_ASSEMBLE (the stack taken back to FATAL_EXIT_SP). Without a fatal
; error it returns to FAR_ASSEMBLE, which clears carry.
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
	push	cs
	call	@@5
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
@@5:	mov	word ptr ds:[FATAL_EXIT_SP], sp
	mov	word ptr ds:[MAIN_SOURCE_HANDLE], 0
	mov	ax, word ptr ds:[MODE_FLAGS]
	mov	word ptr ds:[START_MODE_FLAGS], ax
	mov	ax, word ptr ds:[WARNING_FLAGS]
	mov	word ptr ds:[START_WARNING_FLAGS], ax
	mov	ax, word ptr ds:[LISTING_FLAGS]
	mov	word ptr ds:[START_LIST_FLAGS], ax
	call	FREE_PENDING_LISTS
	call	PASS_STATE_INIT
	mov	ax, word ptr ds:[START_MODE_FLAGS]
	mov	word ptr ds:[MODE_FLAGS], ax
	call	SELECT_DISPATCHER
	mov	ax, word ptr ds:[START_WARNING_FLAGS]
	mov	word ptr ds:[WARNING_FLAGS], ax
	mov	ax, word ptr ds:[START_LIST_FLAGS]
	mov	word ptr ds:[LISTING_FLAGS], ax
	call	SET_DATE_TIME_EQUATES
	mov	bx, word ptr ds:[SOURCE_FILE_NAME_PTR]
	call	far ptr BEGIN_SOURCE_FILE
	mov	word ptr ds:[MAIN_SOURCE_HANDLE], ax
	xor	ax, ax
	mov	byte ptr ds:[LOCATION_CHANGED], al
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED], al
	dec	word ptr ds:[PASSES_LEFT]
@@6:	call	READ_SOURCE_LINE
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[LINE_START_LOCATION], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr ds:[LINE_START_LOCATION+2], ax
	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]
	mov	word ptr ds:[LINE_START_ANON_LABEL], ax
	xor	ax, ax
	mov	byte ptr ds:[LINE_STATUS_FLAGS], al
	mov	si, ax
	call	word ptr ds:[STATEMENT_DISPATCHER]
	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	jne	@@9
@@7:	cmp	byte ptr ds:[END_SEEN], 0
	je	@@6
	call	CHECK_OPEN_BLOCKS
@@8:	or	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	call	near ptr END_PASS_DATA_CHAINS
	call	far ptr FLUSH_ALL_SEGMENTS
	call	far ptr ERRORS_REWIND
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0
	cmp	byte ptr ds:[ANOTHER_PASS_NEEDED], 0
	jne	@@11
	mov	si, offset ASSEMBLE_STATEMENT_QUIET
	push	word ptr ds:[SOURCE_LINE_NUMBER]
	push	word ptr ds:[LINE_SOURCE]
	call	PASS_REPLAY_LIST
	pop	word ptr ds:[LINE_SOURCE]
	pop	word ptr ds:[SOURCE_LINE_NUMBER]
	call	far ptr FLUSH_ALL_FIXUPS
	cmp	byte ptr ds:[LOCATION_CHANGED], 0
	je	@@10
	call	far ptr OBJ_NEXT_PASS
	call	far ptr DROP_PASS_ERRORS
	call	near ptr RESET_DATA_CHAINS
	and	byte ptr ds:[PASS_FLAGS], not PASSF_REPLAY
	or	byte ptr ds:[PASS_FLAGS], PASSF_MOVED
	mov	byte ptr ds:[LOCATION_CHANGED], 0
	dec	word ptr ds:[PASSES_LEFT]
	mov	dx, word ptr ds:[MAIN_SOURCE_HANDLE]
	mov	si, offset PASS_LINE_CALLBACK
	mov	di, offset PASS_STOP_TEST
	call	PASS_RUN
	jmp	@@8
@@9:	call	PASS_NOTE_LINE
	jmp	@@7
@@10:	and	byte ptr ds:[PASS_FLAGS], not (PASSF_MOVED+PASSF_SECOND+PASSF_LISTING)
	call	FOR_EACH_PUBLIC
	call	FOR_EACH_REFERENCED
	and	byte ptr ds:[PASS_FLAGS], not PASSF_REPLAY
	jmp	@@16
@@11:	call	far ptr FLUSH_ALL_FIXUPS
	test	word ptr ds:[WARNING_FLAGS], WARNF_MCP
	je	@@12
	mov	cx, E_MODULE_PASS_DEPENDENT+ERRF_WARNING
	call	ERROR_REPORT
@@12:	call	near ptr RESET_DATA_CHAINS
	call	far ptr OBJ_NEXT_PASS
	call	far ptr DROP_PASS_ERRORS
	mov	byte ptr ds:[PASS_FLAGS], PASSF_SECOND	; (*1)
	dec	word ptr ds:[PASSES_LEFT]
	mov	si, word ptr ds:[LIST_FILE_NAME_PTR]
	cmp	byte ptr [si], 0
	je	@@13
	or	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	mov	di, word ptr ds:[SOURCE_FILE_NAME_PTR]
	mov	dx, word ptr ds:[LIST_FILE_NAME_PTR]
	mov	bx, word ptr ds:[BANNER_STRING_PTR]
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0FFh
	call	far ptr LIST_INIT
	mov	si, offset LIST_ASSEMBLE_STATEMENT
	mov	di, offset FINISH_LINE
	jmp	short @@14
@@13:	mov	si, offset ASSEMBLE_STATEMENT
	mov	di, offset PASS_STOP_TEST
@@14:	mov	dx, word ptr ds:[MAIN_SOURCE_HANDLE]
	call	PASS_REPLAY_LINES
	or	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	call	far ptr FLUSH_ALL_SEGMENTS
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0
	call	far ptr FLUSH_ALL_FIXUPS
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	@@15
	call	far ptr LIST_TABLES
	xor	al, al
	mov	byte ptr ds:[PASS_FLAGS], al
	mov	byte ptr ds:[LISTING_FILE_OPEN], al
	mov	si, word ptr ds:[LIST_FILE_NAME_PTR]
	mov	byte ptr [si], al
@@15:	jmp	@@10
@@16:	mov	si, word ptr ds:[OBJ_FILE_NAME_PTR]
	cmp	byte ptr [si], 0
	je	@@17
	mov	dx, si
	mov	si, word ptr ds:[SOURCE_FILE_NAME_PTR]
	mov	bx, word ptr ds:[BANNER_STRING_PTR]
	mov	byte ptr ds:[OBJ_FILE_OPEN], 0FFh
	call	far ptr WRITE_OBJECT_MODULE
	mov	byte ptr ds:[OBJ_FILE_OPEN], 0
	mov	byte ptr ds:[OBJ_FILE_WRITTEN], 0FFh
@@17:	mov	si, word ptr ds:[LIST_FILE_NAME_PTR]
	cmp	byte ptr [si], 0
	je	@@18
	call	far ptr OBJ_FREE_ALL
	mov	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_LISTING
	mov	di, word ptr ds:[SOURCE_FILE_NAME_PTR]
	mov	dx, word ptr ds:[LIST_FILE_NAME_PTR]
	mov	bx, word ptr ds:[BANNER_STRING_PTR]
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0FFh
	call	far ptr LIST_INIT
	call	near ptr END_PASS_DATA_CHAINS
	call	far ptr ERRORS_REWIND
	mov	dx, word ptr ds:[MAIN_SOURCE_HANDLE]
	mov	si, offset LIST_ASSEMBLE_STATEMENT
	mov	di, offset FINISH_LINE
	call	PASS_REPLAY_LINES
	call	far ptr LIST_TABLES
	xor	al, al
	mov	byte ptr ds:[PASS_FLAGS], al
	mov	byte ptr ds:[LISTING_FILE_OPEN], al
@@18:	mov	si, word ptr ds:[XREF_FILE_NAME_PTR]
	cmp	byte ptr [si], 0
	je	@@19
	mov	dx, si
	mov	si, word ptr ds:[MODULE_NAME_PTR]
	mov	bx, word ptr ds:[BANNER_STRING_PTR]
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0FFh
	call	far ptr WRITE_XREF_FILE
	mov	byte ptr ds:[LISTING_FILE_OPEN], 0
@@19:	clc
	retf
; PASS_LINE_CALLBACK, PASS_STOP_TEST: the routines ASSEMBLE gives PASS_RUN: a line assembled
; from its start (through STATEMENT_DISPATCHER); zero flag when the pass goes on (END_SEEN clear).
PASS_LINE_CALLBACK:	xor	si, si
	jmp	word ptr ds:[STATEMENT_DISPATCHER]
PASS_STOP_TEST:	cmp	byte ptr ds:[END_SEEN], 0
	ret
; ADD_INCLUDE_PATH_DX: ADD_INCLUDE_PATH for the name at DX.
ADD_INCLUDE_PATH_DX:	mov	bx, dx
	call	far ptr ADD_INCLUDE_PATH
	ret
; ASSEMBLE_LINE: tokenize and assemble the one line at ES:DI (a /d option's text, or one of the ??
; equates' EQU lines); a forward reference left unresolved is "Illegal forward reference".
ASSEMBLE_LINE:	call	SET_SOURCE_LINE
	call	ASSEMBLE_STATEMENT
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
@@3:	call	RECLAIM_PASS_BLOCK
	jae	@@3
@@4:	call	FREE_KEPT_OPERANDS
	jae	@@4
@@5:	call	far ptr OBJ_FREE_POOL
	jae	@@5
	call	far ptr HEAP_FREE_PARAS
	ret
; SELECT_DISPATCHER: the statement dispatcher for the mode (STATEMENT_DISPATCHER: STATEMENT_IDEAL in
; Ideal mode, else STATEMENT_MASM); for MASM mode also the dispatch limits: QUIRKS (MODEF_NOQUIRKS
; clear) gives MASM_KEYWORD_LIMIT 60h and NAMED_HANDLER_BASE 16h (else 64h, 17h), and MASM51
; (MODEF_NOMASM51 clear) the list of named-statement keywords from NAMED_SLOTS, 4 entries more than
; from KW_COLON without it (NAMED_KEYWORD_TABLE and NAMED_KEYWORD_COUNT). Takes nothing; AX is
; changed.
SELECT_DISPATCHER:	mov	ax, word ptr ds:[MODE_FLAGS]
	test	ax, MODEF_IDEAL
	jne	@@4
	mov	word ptr ds:[STATEMENT_DISPATCHER], offset STATEMENT_MASM
	test	ax, MODEF_NOQUIRKS
	jne	@@2
	mov	word ptr ds:[MASM_KEYWORD_LIMIT], 60h
	mov	word ptr ds:[NAMED_HANDLER_BASE], 16h
	test	ax, MODEF_NOMASM51
	je	@@1
	mov	word ptr ds:[NAMED_KEYWORD_TABLE], KW_COLON
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 13h
	ret
@@1:	mov	word ptr ds:[NAMED_KEYWORD_TABLE], NAMED_SLOTS
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 17h
	ret
@@2:	mov	word ptr ds:[MASM_KEYWORD_LIMIT], 64h
	mov	word ptr ds:[NAMED_HANDLER_BASE], 17h
	test	ax, MODEF_NOMASM51
	je	@@3
	mov	word ptr ds:[NAMED_KEYWORD_TABLE], KW_COLON
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 14h
	ret
@@3:	mov	word ptr ds:[NAMED_KEYWORD_TABLE], NAMED_SLOTS
	mov	word ptr ds:[NAMED_KEYWORD_COUNT], 18h
	ret
@@4:	mov	word ptr ds:[STATEMENT_DISPATCHER], offset STATEMENT_IDEAL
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
; SET_DATE_TIME_EQUATES: fill in the texts of ??date (DOS's date in the country's order), ??time
; (DOS's time), both with the country's separators, ??filename (the module name, blank-padded to
; 8) and ??version (TASM_VERSION); set @FileName (SET_TEXT_EQUATE, unless the name is empty) and
; @Cpu, then assemble the four EQU lines.
SET_DATE_TIME_EQUATES:	call	far ptr GET_DATE
	mov	byte ptr ds:[DATE_EQU_SEPARATOR1], al
	mov	byte ptr ds:[DATE_EQU_SEPARATOR2], al
	mov	al, ch
	call	@@5
	mov	word ptr ds:[DATE_TEXT], ax
	mov	al, cl
	call	@@5
	mov	word ptr ds:[DATE_EQU_FIELD2], ax
	mov	al, dh
	call	@@5
	mov	word ptr ds:[DATE_EQU_FIELD3], ax
	call	far ptr GET_TIME
	mov	byte ptr ds:[TIME_EQU_SEPARATOR1], al
	mov	byte ptr ds:[TIME_EQU_SEPARATOR2], al
	mov	al, ch
	call	@@5
	mov	word ptr ds:[TIME_EQU_HOURS], ax
	mov	al, cl
	call	@@5
	mov	word ptr ds:[TIME_EQU_MINUTES], ax
	mov	al, dh
	call	@@5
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
	call	FIND_SYMBOL_OR_NUMBER
	mov	es, word ptr ds:[SYM_FILENAME]	; "@FileName"
	mov	ax, dx
	call	SET_TEXT_EQUATE
@@4:	call	SET_CPU_EQUATE
	mov	al, byte ptr ds:[TASM_VERSION]
	call	@@5
	mov	word ptr ds:[VERSION_EQU_MINOR], ax
	mov	al, byte ptr ds:[TASM_VERSION+1]
	call	@@5
	mov	word ptr ds:[VERSION_EQU_MAJOR], ax
	push	ds
	pop	es
	mov	di, DATE_EQU_TEXT
	call	ASSEMBLE_LINE
	push	ds
	pop	es
	mov	di, TIME_EQU_TEXT
	call	ASSEMBLE_LINE
	push	ds
	pop	es
	mov	di, FILENAME_EQU_TEXT
	call	ASSEMBLE_LINE
	push	ds
	pop	es
	mov	di, VERSION_EQU_TEXT
	jmp	ASSEMBLE_LINE
@@5:	mov	ah, '0'-1
@@6:	inc	ah
	sub	al, 0Ah
	jae	@@6
	add	al, '0'+10
	xchg	al, ah
	ret
; SET_CPU_EQUATE: @Cpu's value from the processor flags, as text.
SET_CPU_EQUATE:	mov	ax, word ptr ds:[MODE_FLAGS]
	mov	cx, ax
	and	ax, MODEF_PROCESSORS
	or	al, MODEF_JUMPS
	mov	bx, CPU_EQU_VALUE_TEXT
	call	PUT_HEX_WORD_AT_BX
	mov	bx, CPU_EQU_VALUE_TEXT
	mov	cx, 5
	call	ADD_DIGIT_NAME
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
; PUT_HEX_WORD_AT_BX: AX in four hex digits at DS:[BX] (another copy).
PUT_HEX_WORD_AT_BX:	push	ax
	mov	al, ah
	call	@@1
	pop	ax
@@1:	mov	ah, al
	mov	cl, 4
	shr	al, cl
	call	@@2
	mov	al, ah
	and	al, 0Fh
@@2:	add	al, '0'
	cmp	al, '9'
	jbe	@@3
	add	al, 7
@@3:	mov	byte ptr [bx], al
	inc	bx
	ret
; NEXT_LINE: finish the last line (in the listing pass) and read the next.
NEXT_LINE:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	jmp	READ_SOURCE_LINE
@@1:	call	FINISH_LINE
	call	READ_SOURCE_LINE
	push	si
	call	@@3
	pop	si
	test	word ptr ds:[LISTING_FLAGS], LISTF_LIST
	jne	@@2
	call	far ptr UNLIST_LINE
@@2:	ret
@@3:	mov	byte ptr ds:[LOCATION_LISTED], 0
	push	si
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	dx, word ptr ds:[LINE_SOURCE]
	call	far ptr SOURCE_FILE_LINE
	push	ax
	call	far ptr SOURCE_CONTEXT_NAME
	pop	ax
	call	far ptr LIST_LOCATION_RETF
	mov	dx, word ptr ds:[LINE_SOURCE]
	call	far ptr SOURCE_CONTEXT_NAME
	pop	bx
	cmp	dl, 1
	jne	@@4
	call	far ptr LIST_TEXT
	call	far ptr FAR_SOURCE_DEPTH
	call	far ptr LIST_DEPTH
	test	word ptr ds:[LISTING_FLAGS], LISTF_MACROS
	jne	@@5
	call	far ptr UNLIST_LINE
	ret
@@4:	call	far ptr LIST_TEXT
	call	far ptr FAR_SOURCE_DEPTH
	and	ax, ax
	je	@@5
	call	far ptr LIST_DEPTH
	test	word ptr ds:[LISTING_FLAGS], LISTF_INCLUDES
	jne	@@5
	call	far ptr UNLIST_LINE
@@5:	ret
; LIST_ASSEMBLE_STATEMENT: the listing pass line routine: the line listed (@@3 above), then
; ASSEMBLE_STATEMENT.
LIST_ASSEMBLE_STATEMENT	equ	$	; equ $, not a label, to keep the @@ scope
	call	@@3
; ASSEMBLE_STATEMENT: assemble the tokenized line through the dispatcher.
ASSEMBLE_STATEMENT:	xor	ax, ax
	mov	byte ptr ds:[LINE_STATUS_FLAGS], al
	mov	si, ax
	jmp	word ptr ds:[STATEMENT_DISPATCHER]
	nop
; ASSEMBLE_STATEMENT_QUIET: a copy of ASSEMBLE_STATEMENT, the line routine (PASS_RUN SI) of a pass
; that is not the listing pass.
ASSEMBLE_STATEMENT_QUIET	equ	$	; equ $, not a label, to keep the @@ scope
	xor	ax, ax
	mov	byte ptr ds:[LINE_STATUS_FLAGS], al
	mov	si, ax
	jmp	word ptr ds:[STATEMENT_DISPATCHER]
; FINISH_LINE: after a line in the listing pass: its errors put in the listing
; (REPORT_ERRORS_HERE), its listing line written (LIST_SOURCE_LINE; a line of a context with DL
; bit 0 whose location was not listed is unlisted unless LISTF_ALL_MACRO_LINES); zero flag while END
; has not been seen. Also PASS_REPLAY_LINES's stop routine in the listing pass (DI FINISH_LINE) and
; called by NEXT_LINE.
FINISH_LINE:	call	far ptr REPORT_ERRORS_HERE
	cmp	byte ptr ds:[LOCATION_LISTED], 0
	je	@@2
@@1:	call	far ptr FAR_LIST_SOURCE_LINE
	cmp	byte ptr ds:[END_SEEN], 0
	ret
@@2:	test	word ptr ds:[LISTING_FLAGS], LISTF_ALL_MACRO_LINES
	jne	@@1
	mov	dx, word ptr ds:[LINE_SOURCE]
	call	far ptr SOURCE_CONTEXT_NAME
	test	dl, 1
	je	@@1
	call	far ptr UNLIST_LINE
	jmp	@@1
; STATEMENT_MASM and STATEMENT_IDEAL, the statement dispatchers that SELECT_DISPATCHER puts in
; STATEMENT_DISPATCHER for the mode: a statement's keyword symbol, less the first keyword's segment
; (FIRST_KEYWORD_SYMBOL; Ideal mode IDEAL_FIRST_KEYWORD, past the 17 MASM-only ones), is twice its
; number, and picks its handler (DIR_..., INS_...) from the word table at STATEMENT_HANDLER_TABLE;
; the keywords whose symbols are in NAMED_SLOTS go through NAMED_STATEMENT_TABLE.
STATEMENT_MASM	equ	$	; equ $, not a label, to keep the @@ scope
	call	RESET_OPERANDS	; (*1)
	call	TOKEN_POSITION
	push	cx
	call	NEXT_TOKEN_RAW_BACKSLASH
	pop	cx
	jne	@@5
@@3:	mov	bx, ax
	add	si, 2
	and	ah, ah
	je	@@4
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
	jne	@@8
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	@@12
	mov	ax, bx
	sub	ax, word ptr ds:[FIRST_KEYWORD_SYMBOL]
	jb	@@11
	cmp	ax, word ptr ds:[MASM_KEYWORD_LIMIT]
	jae	@@11
	cmp	cx, word ptr ds:[KW_COLON]	; ":"
	je	@@12
	cmp	cx, word ptr ds:[KW_EQUALS]	; "="
	je	@@12
	jmp	short @@10
@@4:	jmp	@@20
@@5:	jmp	DIRECTIVE_START
@@6:	add	si, 2
	jmp	near ptr NAMED_STRUC_OR_RECORD_DATA
@@7:	jmp	near ptr STRUC_OR_RECORD_DATA
@@8:	mov	ax, dx
	call	IS_MACRO_WITH_BODY
	je	@@15
@@9:	mov	ax, dx
	call	IS_RECORD_OR_STRUC
	je	@@7
	mov	ax, bx
	sub	ax, word ptr ds:[FIRST_KEYWORD_SYMBOL]
	jb	@@16
	cmp	ax, 2*STATEMENT_KEYWORD_COUNT
	jae	@@16
@@10:	mov	di, ax
	mov	es, bx
	call	NOTE_UNDEFINED_REF
	jmp	word ptr [di+STATEMENT_HANDLER_TABLE]
	ret
@@11:	mov	ax, dx
	call	IS_MACRO_WITH_BODY
	je	@@15
@@12:	mov	ax, di
	and	ah, ah
	je	@@13
	call	IS_RECORD_OR_STRUC
	je	@@6
@@13:	mov	ax, cx
	push	ss
	pop	es
	mov	di, word ptr ds:[NAMED_KEYWORD_TABLE]
	mov	cx, word ptr ds:[NAMED_KEYWORD_COUNT]
	repne scasw
	jne	@@9
	add	si, 2
	mov	di, word ptr ds:[NAMED_HANDLER_BASE]
	sub	di, cx
	shl	di, 1
	jmp	word ptr [di+NAMED_STATEMENT_TABLE]
@@14:	ret
@@15:	cmp	cx, word ptr ds:[SYM_MACRO]	; "MACRO"
	je	@@12
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@14
	mov	bx, dx
	call	DIRECTIVE_START
	jne	@@14
	call	XREF_NOTE_USE
	call	RESTART_STATEMENT
	mov	byte ptr ds:[LOCATION_LISTED], 0FFh
	mov	ax, dx
	jmp	near ptr EXPAND_MACRO_CALL
@@16:	call	DIRECTIVE_START
	jne	@@19
	mov	ax, dx
	call	near ptr IS_TEXT_OR_ALIAS
	jne	@@17
	call	RESTART_STATEMENT
	sub	si, 2
	call	NEXT_TOKEN
	jne	@@19
	call	near ptr RESTART_AT_STATEMENT_NAME
	call	TOKEN_POSITION
	push	cx
	call	NEXT_TOKEN
	pop	cx
	jmp	@@3
@@17:	call	NEXT_TOKEN_RAW_BACKSLASH
	jne	@@18
	and	ah, ah
	je	@@18
	mov	ax, dx
	call	IS_TEXT_MACRO
	jne	@@18
	call	RESTART_STATEMENT
	call	NEXT_TOKEN
	sub	si, 2
	call	near ptr RESTART_AT_STATEMENT_NAME
	call	TOKEN_POSITION
	push	cx
	call	NEXT_TOKEN_RAW
	pop	cx
	jmp	@@3
@@18:	push	ax
	sub	si, 2
	call	NEXT_TOKEN_RAW_BACKSLASH
	pop	cx
	mov	ax, dx
	call	IS_MACRO_WITH_BODY
	je	@@15
	mov	es, ax
	jmp	@@29
@@19:	jmp	SKIP_REST_OF_LINE
@@20:	call	DIRECTIVE_START
	jne	@@21
	mov	cx, E_UNKNOWN_CHARACTER
	jmp	ERROR_REPORT
@@21:	ret
; STATEMENT_IDEAL: the Ideal mode statement dispatcher (SELECT_DISPATCHER).
STATEMENT_IDEAL	equ	$	; equ $, not a label, to keep the @@ scope
	call	RESET_OPERANDS	; (*1)
	call	NEXT_TOKEN_RAW
	jne	@@23
	and	ah, ah
	je	@@20
	mov	bx, ax
	mov	ax, dx
	call	IS_MACRO_WITH_BODY
	je	@@22
	mov	ax, bx
	sub	ax, word ptr ds:[IDEAL_FIRST_KEYWORD]
	jb	@@25
	cmp	ax, 2*IDEAL_KEYWORD_COUNT
	jae	@@25
	add	si, 2
	mov	di, ax
	mov	es, dx
	call	NOTE_UNDEFINED_REF
	jmp	word ptr [di+STATEMENT_HANDLER_TABLE+2*IDEAL_SKIPPED_KEYWORDS]
@@22:	mov	bx, dx
	call	DIRECTIVE_START
	jne	@@24
	add	si, 2
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@24
	call	XREF_NOTE_USE
	mov	ax, dx
	jmp	near ptr EXPAND_MACRO_CALL
@@23:	jmp	DIRECTIVE_START
@@24:	ret
@@25:	mov	ax, dx
	call	IS_RECORD_OR_STRUC
	je	@@26
	push	bx
	push	dx
	add	si, 2
	call	NEXT_TOKEN_RAW
	pop	cx
	pop	bx
	jne	@@28
	push	dx
	mov	dx, cx
	push	ss
	pop	es
	mov	di, NAMED_SLOTS
	mov	cx, 0Eh
	repne scasw
	pop	ax
	jne	@@27
	add	si, 2
	mov	di, 0Dh
	sub	di, cx
	shl	di, 1
	jmp	word ptr [di+NAMED_STATEMENT_TABLE]
@@26:	add	si, 2
	jmp	near ptr STRUC_OR_RECORD_DATA
@@27:	and	ah, ah
	je	@@28
	call	IS_RECORD_OR_STRUC
	jne	@@28
	add	si, 2
	jmp	near ptr NAMED_STRUC_OR_RECORD_DATA
@@28:	call	DIRECTIVE_START
	jne	@@30
	mov	es, dx
@@29:	call	NOTE_UNDEFINED_REF
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_SECOND
	jne	@@31
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF+LINEF_KEEP_TEXT
@@30:	jmp	SKIP_REST_OF_LINE
@@31:	mov	cx, E_ILLEGAL_INSTRUCTION
	call	ERROR_REPORT
	jmp	SKIP_REST_OF_LINE
; ERROR_PROCESSOR: "Illegal instruction for currently selected processor(s)".
ERROR_PROCESSOR:	mov	cx, E_WRONG_PROCESSOR
	jmp	ERROR_REPORT
; END_OF_STATEMENT: anything left on the line is "Extra characters on line".
END_OF_STATEMENT:	call	NEXT_TOKEN
	jne	@@1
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
RESTART_STATEMENT:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	mov	ax, word ptr ds:[STATEMENT_RESTART_POS]
	jmp	RESTART_LINE
@@1:	ret
; EMIT_PENDING_PROLOG: before the first instruction of a procedure that needs one
; (PROCF_PROLOG_PENDING), emit its entry code (EMIT_PROLOG). Zero flag set: go on with the
; statement; clear: skip it (a false conditional, or entry code queued to be assembled first).
EMIT_PENDING_PROLOG:	call	DIRECTIVE_START
	jne	@@1
; EMIT_PROLOG_IF_PENDING: EMIT_PENDING_PROLOG past its DIRECTIVE_START test (inferred).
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
	call	EMIT_PROLOG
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
	test	word ptr ds:[LISTING_FLAGS], LISTF_CONTROLS
	jne	IN_FALSE_CONDITIONAL
	call	far ptr UNLIST_LINE
	jmp	short IN_FALSE_CONDITIONAL
; DIRECTIVE_START_LIST: DIRECTIVE_START for the listing format directives (PAGE, SUBTTL, %NEWPAGE,
; %PAGESIZE, %BIN, %PUSHLCTL, ...): zero flag clear (skipped) outside the listing-only pass
; (PASSF_LISTONLY); in it the line is listed only under %CTLS (LISTF_CONTROLS), and skipped
; inside a false conditional.
DIRECTIVE_START_LIST:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@1
	test	word ptr ds:[LISTING_FLAGS], LISTF_CONTROLS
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
	test	word ptr ds:[LISTING_FLAGS], LISTF_FALSE_CONDS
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
	test	word ptr ds:[LISTING_FLAGS], LISTF_LIST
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
	test	word ptr ds:[LISTING_FLAGS], LISTF_FALSE_CONDS
	jne	@@3
	call	far ptr UNLIST_LINE
@@2:	xor	al, al
	dec	al
@@3:	ret
; NEED_OPERAND: an instruction with no operand left is "Too few operands to instruction".
NEED_OPERAND:	call	PARSE_OPERAND
	jne	@@1
	ret
@@1:	call	NEW_OPERAND
	mov	cx, E_TOO_FEW_OPERANDS
	jmp	ERROR_REPORT
; PARSE_TWO_OPERANDS: an instruction's two operands "op1, op2": AX the first operand, ES the second
; (both PARSE_OPERAND); "Too few operands to instruction" when the first or the comma is missing,
; "Need address or register" when the second is, which is only a warning with QUIRKS (MODEF_NOQUIRKS
; clear); an empty operand is made in each case. The callers encode afterwards.
PARSE_TWO_OPERANDS:	call	PARSE_OPERAND
; PARSE_SECOND_OPERAND: PARSE_TWO_OPERANDS after its first PARSE_OPERAND (flags and ES from it):
; the comma and the second operand, AX the first and ES the second; MOVS and CMPS enter here after
; parsing their first operand themselves, so that they can change the default segment
; (DEFAULT_SEG_DS / DEFAULT_SEG_ES) between the two operands.
PARSE_SECOND_OPERAND:	jne	@@1
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	jne	@@2
	add	si, 2
	push	es
	call	PARSE_OPERAND
	pop	ax
	jne	@@3
	ret
@@1:	call	NEW_OPERAND
@@2:	push	es
	call	NEW_OPERAND
	pop	ax
	mov	cx, E_TOO_FEW_OPERANDS
	jmp	ERROR_REPORT
@@3:	push	ax
	call	NEW_OPERAND
	pop	ax
	mov	cx, E_NEED_ADDRESS_OR_REGISTER
	test	word ptr ds:[MODE_FLAGS], MODEF_NOQUIRKS
	jne	@@4
	or	cx, ERRF_WARNING
@@4:	call	ERROR_REPORT
	ret
; PARSE_THREE_OPERANDS: SHLD's and SHRD's three operands "op1, op2, op3": DX the first, AX the
; second, ES the third; "Too few operands to instruction" when the first operand or a comma is
; missing, "Need address or register" when the second or third is (empty operands made);
; ENC_DOUBLE_SHIFT encodes afterwards (ENC_DOUBLE_SHIFT_EMIT). The code continues past the
; module's end at PARSE_THREE_OPERANDS_TAIL (MAIN.ASM).
PARSE_THREE_OPERANDS:	call	PARSE_OPERAND
	jne	@@1
	call	NEXT_TOKEN
	jne	@@2
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	jne	@@2
	add	si, 2
	push	es
	call	PARSE_OPERAND
	pop	ax
	jne	@@4
	push	ax
	call	NEXT_TOKEN
	pop	dx
	jne	@@3
	cmp	ax, word ptr ds:[KW_COMMA]	; ","
	jne	@@3
	add	si, 2
	push	es
	push	dx
	call	PARSE_OPERAND
	pop	dx
	pop	ax
	jne	@@5	; (*2)
	ret
@@1:	call	NEW_OPERAND
@@2:	push	es
	call	NEW_OPERAND
	pop	ax
@@3:	push	ax
	push	es
	call	NEW_OPERAND
	pop	ax
	pop	dx
	mov	cx, E_TOO_FEW_OPERANDS
	push	dx
	call	ERROR_REPORT
	pop	dx
	ret
@@4:	push	ax	; (*3)
	call	NEW_OPERAND
	pop	dx
	mov	ax, es
@@5:	push	dx	; (*1)
CODE0	ends

	end
