; M3.ASM: DOS calls, source files, error records, symbols, macros and the lexer.
; The DOS_ routines call DOS. The SOURCE_ routines read lines from the source, its include files and
; the text of macros being expanded (PUSH_SOURCE, READ_LINE), and close and reopen files when too
; many are open. ERROR_ routines record errors and report them in the order of the source. In CODE0
; are the symbol table (HASH_LOOKUP, the DEFINE_ routines, SYMBOL_ and VALUE_BLOCK_), the macro
; arguments and their replacement in a line, and the lexer (NEXT_TOKEN, the LEX_ routines).
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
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
	public	NEXT_TOKEN, NEXT_TOKEN_DOTTED, SYMTAB_FIELD_LINE_STUB, SYMTAB_VALUE_LINE_STUB
	public	XREF_NOTE_NAME_STUB, TYPE_SIZE, SYMBOL_LENGTH, SYMBOL_SIZE, SYMBOL_MASK, SYMBOL_WIDTH
	public	MARK_PUBLICDLL, MARK_PUBLIC, MARK_REFERENCED, ADD_OBJ_PUBLIC, ADD_OBJ_PUBLICDLL
	public	ADD_OBJ_PUBLIC_REF, FOR_EACH_PUBLIC, FOR_EACH_REFERENCED, RESET_DATA_CHAINS
	public	END_PASS_DATA_CHAINS, FOR_EACH_SYMBOL, FIND_SYMBOL_OR_NUMBER, ADD_DIGIT_NAME
	public	FIND_OR_ADD_SYMBOL, LOAD_KEYWORDS, FIND_KEYWORDS, SET_SYMBOL_NUMBER, SYMBOL_NAME
	public	SYMBOL_NAME_TEXT, SYMBOL_KIND, DEBUG_TYPE, DEBUG_PROC_TYPE, DEBUG_TYPE_FAR
	public	DEBUG_NEAR_PTR_TYPE, DEBUG_FAR_PTR_TYPE, DEBUG_NEAR32_PTR_TYPE, DEBUG_FAR32_PTR_TYPE
	public	NOTE_UNDEFINED_VALUE, NOT_A_NAME, LINE_END_OR_DIGIT_NAME, NAME_SYMBOL, GLOBAL_WAS_USED
	public	IS_FAR_PROC, MARK_SEGMENT_USED, SEGMENT_USED, SEGMENT_BYTE_ALIGNED, SEGMENT_WORD_ALIGNED
	public	SEGMENT_PARA_ALIGNED, IS_EXTERNAL_SYMBOL, SEGMENT_USE32_FLAG, IS_SEGMENT, IS_ADDRESS_SYMBOL
	public	IS_DEFINED_BODY, IS_SCOPED_SYMBOL, IS_REGISTER_SYMBOL, IS_RECORD, IS_RECORD_OR_STRUC
	public	IS_MACRO_WITH_BODY, MAKE_GLOBAL, GLOBAL_TYPE, CHECK_MACRO_NAME, NEW_REPEAT_BLOCK
	public	FREE_PARAGRAPH, DEFINE_MACRO_SYMBOL, DEFINE_MACRO_WITH_BODY, ADD_MACRO_ARG, ADD_MACRO_LOCAL
	public	MACRO_STORE_LINE, CHECK_STRUC_MEMBER_NAME, DEFINE_STRUC_MEMBER, STRUC_MEMBER_FIELDS
	public	CHECK_FIELD_NAME, DEFINE_FIELD_SYMBOL, RECORD_FIELD_SHIFT, CHECK_RECORD_NAME
	public	DEFINE_WHOLE_RECORD, SET_RECORD_WIDTH, RECORD_DEFAULT_VALUE, RECORD_TYPE_INFO
	public	CHECK_STRUC_NAME, STRUC_TYPE_ITEM, STRUC_DATA_ITEM, ADD_RECORD_FIELD, ADD_STRUC_MEMBER
	public	FIND_STRUC_MEMBER, FOR_EACH_STRUC_MEMBER, FOR_EACH_RECORD_FIELD, LABEL_DEFINED_HERE
	public	CHECK_LABEL_NAME, DEFINE_EXTRN_LABEL, DEFINE_HERE, SET_SYMBOL_SIZE_LENGTH, LABEL_LOCATION
	public	SYMBOL_SEGMENT, CHECK_GROUP_NAME, DEFINE_GROUP_SYMBOL, CHECK_SEGMENT_NAME, DEFINE_SEGMENT
	public	ADD_TO_GROUP, SEGMENT_FRAME_SYMBOL, OUTERMOST_SEGMENT, SEGMENT_FRAME, SEGMENT_FIELDS
	public	SEGMENT_AND_GROUP, SEGMENT_SAVE_LOCATION, SEGMENT_LOCATION, CHECK_EXTERN_NAME
	public	DEFINE_EXTERN_SYMBOL, LOAD_EQUATE_VALUE, ALIAS_TARGET, CHECK_TEXT_NAME, STORE_TEXT_MACRO
	public	DEFINE_TEXT_SYMBOL, TEXT_MACRO_VALUE, CHECK_REGISTER_NAME, DEFINE_SEGREG_ASSUME
	public	SYMBOL_CURRENT_VALUE, CHECK_NUMERIC_EQUATE_NAME, DEFINE_EQUALS_VALUE, SYMBOL_OBJ_ITEM
	public	TOKENS_RESET, MAKE_NUMBERED_NAME, REST_OF_LINE, COMMENT_DELIMITER, TEXT_ARGUMENT
	public	FILE_NAME_TEXT, TOKEN_POSITION, NEXT_TOKEN_RAW_BACKSLASH, NEXT_TOKEN_RAW
	public	DECORATE_PUBLIC_NAME, RESTART_LINE, EXPAND_PCT_LINE, EXPAND_REPT, PARSE_IRP, PARSE_IRPC
	public	EXPAND_IRP, EXPAND_IRPC, SET_SOURCE_LINE, READ_SOURCE_LINE, SKIP_REST_OF_LINE, NEXT_TOKEN
	public	SAVE_LINE_TEXT, RESTORE_LINE_TEXT, FREE_HASH_TABLE, ALLOC_HASH_TABLE, RECLAIM_SYMBOL_POOLS
	public	DOS_INIT, DOS_EXIT, GET_TIME, GET_DATE, DOS_OPEN, DOS_CREATE, DOS_CLOSE, DOS_READ, DOS_WRITE
	public	DOS_SEEK, DOS_DELETE, FIND_FIRST, FIND_NEXT, INCLUDE_PATHS_INIT, ADD_INCLUDE_PATH
	public	FIND_INCLUDE, SOURCE_INIT, BEGIN_SOURCE_FILE, PUSH_SOURCE, QUEUE_TEXT_LINE
	public	START_QUEUED_TEXT, END_MACRO_SOURCE, RECLAIM_SOURCE_BLOCK, RECLAIM_SOURCE_POOL
	public	CLOSE_ALL_SOURCES, FAR_SOURCE_DEPTH, SET_SOURCE_INDEX, SOURCE_FILE_LINE, SOURCE_CONTEXT_NAME
	public	FAR_SET_SOURCE, FOR_EACH_SOURCE_FILE, COMPARE_SOURCE_POSITIONS, ERRORS_INIT
	public	DROP_PASS_ERRORS, ERROR_REPORT_FAR, ERRORS_REWIND, REPORT_ERRORS_HERE, REPORT_ERRORS
	public	ERROR_SOURCE_LINE, FORMAT_ERROR, IS_TEXT_MACRO, NOTE_UNDEFINED_REF, NEXT_TOKEN_REAL
	public	DEFINE_EQU, CHECK_ALIAS_NAME, DEFINE_NUMERIC_EQUATE, CHECK_EQUATE_NAME, SYMBOL_REDEFINABLE
	public	SEGMENT_DWORD_ALIGNED, DEFINE_COMM_SYMBOL, LEX_BACKSLASH, LEX_DOT, LEX_END_OF_LINE
	public	LEX_LETTER_A, LEX_LETTER_B, LEX_LETTER_C, LEX_LETTER_D, LEX_LETTER_E, LEX_LETTER_J
	public	LEX_LETTER_M, LEX_LETTER_P, LEX_LETTER_S, LEX_NAME, LEX_NEXT, LEX_NUMBER, LEX_PUNCTUATION
	public	LEX_STRING, LEX_UPPER_A, LEX_UPPER_B, LEX_UPPER_C, LEX_UPPER_D, LEX_UPPER_E, LEX_UPPER_J
	public	LEX_UPPER_M, LEX_UPPER_P, LEX_UPPER_S, CHECK_FIELD_NAME_KIND, NEW_RECORD_FIELD
	public	START_MACRO_BODY, IS_TEXT_OR_ALIAS
; routines of the other modules
	extrn	ERROR_REPORT:near, STRUCTURE_SIZE:near, STRUCTURE_TYPE:near, NEAR_PTR_TYPE:near
	extrn	FAR_PTR_TYPE:near, NEAR32_PTR_TYPE:near, FAR32_PTR_TYPE:near, CHECK_OPEN_BLOCKS:near
	extrn	NOTE_STRUC_DEBUG_NAME:near, XREF_NOTE_USE:near, NOTE_DEPENDENCY:near, MUL_CHECKED:near
	extrn	CS_ASSUMED_SEGMENT:near, NEW_OPERAND:near, SAME_VALUE:near, STORE_VALUE_INDIRECT:near
	extrn	VALUE_SYMBOL:near, CLEAR_VALUE_SYMBOL:near, STORE_VALUE:near, LOAD_VALUE:near
	extrn	REGISTER_INDEX:near, PUBLIC_SYMBOL_ITEM:near, PUBLICDLL_SYMBOL_ITEM:near
	extrn	REFERENCED_SYMBOL_ITEM:near, OPERAND_VALUE:near, PARSE_OPERAND:near, HEAP_FREE_PARAS:near
	extrn	LARGEST_FREE_BLOCK:near, LIST_ERROR_TEXT:near, APPEND_SOURCE_PLACE:near
	extrn	APPEND_HEX_WORD:near, APPEND_ES_STRING:near, APPEND_STRING_BX:near, COUNT_ERROR:near
	extrn	PRINT_ERROR:near
	extrn	ALLOC_EXACT:far, FREE_BLOCK:far, ALLOC_BLOCK:far, ALLOC_HANDLE:far, FREE_HANDLE:far
	extrn	HANDLE_ADDRESS:far, ADDRESS_HANDLE:far, LIST_TEXT:far, XREF_NOTE_NAME:far
	extrn	SYMTAB_VALUE_LINE:far, SYMTAB_FIELD_LINE:far, APPEND_TRIMMED:far, NEW_OBJ_RECORD_FIELD:far
	extrn	NEW_OBJ_STRUC_TYPE:far, NEW_OBJ_GROUP:far, NEW_OBJ_SEGMENT:far, NEW_OBJ_EXTERN:far
	extrn	NEW_OBJ_COMM:far, NEW_OBJ_PUBLIC:far, NEW_OBJ_PUBLIC_REF:far, NEW_OBJ_PUBLICDLL:far
	extrn	NEW_DATA_ENTRY:far, NEW_OBJ_NEAR_PTR_TYPE:far, NEW_OBJ_FAR_PTR_TYPE:far
	extrn	NEW_OBJ_NEAR32_PTR_TYPE:far, NEW_OBJ_FAR32_PTR_TYPE:far, NEW_TYPE_INDEXES:far
	extrn	GROUP_ADD_SEGMENT:far, FAR_FREE_OBJ_CHILDREN:far
; the variables and tables of M7.ASM this module uses
	extrn	ANOTHER_PASS_NEEDED:abs, BUFFERED_SOURCE_HEAD:abs, BUFFERED_SOURCE_TAIL:abs, BY_TEXT:abs
	extrn	CHAR_CLASSES:abs, COLON_SPACE_TEXT:abs, COMMAND_LINE_TEXT:abs, COND_DEPTH:abs
	extrn	COND_TRUE_LEVEL:abs, COUNTRY_INFO:abs, CURRENT_MACRO_BLOCK:abs, CURRENT_SEGMENT:abs
	extrn	DEBUG_PASCAL_PROC_TYPE_INDEXES:abs, DEBUG_PROC_TYPE_INDEXES:abs, DEBUG_TYPE_INDEXES:abs
	extrn	ERRORS_TO_REPORT:abs, ERROR_LINE:abs, ERROR_LIST_HEAD:abs, ERROR_LIST_TAIL:abs
	extrn	ERROR_MERGE_POS:abs, ERROR_MESSAGES:abs, ERROR_PREFIX:abs, ERROR_PRINT_ROUTINE:abs
	extrn	FAR32_PTR_TYPE_CACHE:abs, FAR_PTR_TYPE_CACHE:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs
	extrn	FATAL_PREFIX:abs, FOR_EACH_SYMBOL_ROUTINE:abs, HASH_SLOTS_LEFT:abs, HASH_SLOT_MASK:abs
	extrn	HASH_TABLE_PARAS:abs, HASH_TABLE_SEG:abs, HASH_TABLE_SLOTS:abs, H_BYTES_TEXT:abs
	extrn	INCLUDE_FILE_PATH:abs, INCLUDE_FIND_DATA:abs, INCLUDE_NAME_PART:abs, INCLUDE_PATH_HEAD:abs
	extrn	INCLUDE_PATH_TAIL:abs, KW_DB:abs, KW_DD:abs, KW_DW:abs, LEXER_FLAGS:abs
	extrn	LEX_CHAR_HANDLERS:abs, LINE_BUFFER:abs, LINE_FULLY_TOKENIZED:abs, LINE_SCAN_POS:abs
	extrn	LINE_SOURCE:abs, LINE_STATUS_FLAGS:abs, LOCAL_NAME_COUNTER:abs, LOCAL_PREFIX:abs
	extrn	LOCAL_SCOPE_PROC:abs, LOCATION_COUNTER:abs, MACRO_ARGS_LENGTH:abs, MAX_RECORDED_ERRORS:abs
	extrn	MAX_RECORDED_MESSAGES:abs, MESSAGES_TO_REPORT:abs, MODEL_AND_LANGUAGE:abs, MODE_FLAGS:abs
	extrn	NAME_BUFFER:abs, NEAR32_PTR_TYPE_CACHE:abs, NEAR_PTR_TYPE_CACHE:abs, NEXT_LISTED_ERROR:abs
	extrn	NEXT_SOURCE:abs, NUL_TEXT:abs, OPEN_FILES_LEFT:abs, OPEN_FILE_HEAD:abs, OPEN_FILE_TAIL:abs
	extrn	OPTION_FLAGS:abs, PASSES_LEFT:abs, PASS_FLAGS:abs, POWERS_OF_16:abs, POWERS_OF_8:abs
	extrn	POWERS_OF_TEN:abs, PROC_LANGUAGE_FLAGS:abs, RADIX_AND_STACK_FLAGS:abs
	extrn	READ_SOURCE_SEGMENT:abs, RECORDED_ERROR_COUNT:abs, RECORDED_MESSAGE_COUNT:abs
	extrn	REGISTER_SYMBOLS:abs, REG_AH:abs, REG_AX:abs, REG_BH:abs, REG_BL:abs, REG_BP:abs, REG_BX:abs
	extrn	REG_CH:abs, REG_CL:abs, REG_CS:abs, REG_CX:abs, REG_DH:abs, REG_DI:abs, REG_DL:abs
	extrn	REG_DS:abs, REG_DX:abs, REG_EBP:abs, REG_EBX:abs, REG_ECX:abs, REG_ES:abs, REG_SI:abs
	extrn	REG_SP:abs, REG_SS:abs, SCOPE_START_LINE:abs, SCOPE_START_SOURCE:abs, SIGNIFICANT_LENGTH:abs
	extrn	SIGNIFICANT_NAME_END:abs, SOURCE_FILE_CALLBACK:abs, SOURCE_LINE_NUMBER:abs
	extrn	SOURCE_LIST_HEAD:abs, SOURCE_LIST_TAIL:abs, SOURCE_PARAS_LEFT:abs, SOURCE_POOL_LEFT:abs
	extrn	SOURCE_POOL_SEG:abs, SOURCE_READ_SIZE:abs, SOURCE_STATE:abs, SPARE_FILE_HANDLES:abs
	extrn	SUBST_FIND_ROUTINE:abs, SUBST_TEXT_ROUTINE:abs, SYMBOL_ADD:abs, SYMBOL_CALL:abs
	extrn	SYMBOL_CMP:abs, SYMBOL_DATA_POOL_LEFT:abs, SYMBOL_DATA_POOL_NEXT:abs, SYMBOL_JMP:abs
	extrn	SYMBOL_MOV:abs, SYMBOL_POOL_LEFT:abs, SYMBOL_POOL_NEXT:abs, SYMBOL_POP:abs, SYMBOL_PUSH:abs
	extrn	SYMBOL_SUB:abs, TEXT_BUFFER:abs, TEXT_QUEUE_PTR:abs, TEXT_QUEUE_SEG:abs, TOKENS_END:abs
	extrn	TOKEN_TABLE:abs, TYPE_SIZE_TABLE:abs, WARNING_FLAGS:abs, WARNING_PREFIX:abs
C0F9B	segment byte public 'CODE'
	assume	cs:C0F9B
; FREE_HASH_TABLE: free the symbol hash table (HASH_TABLE_SEG, HASH_TABLE_PARAS paragraphs).
FREE_HASH_TABLE:	mov	ax, word ptr ds:[HASH_TABLE_SEG]
	and	ax, ax
	je	@@1
	mov	dx, word ptr ds:[HASH_TABLE_PARAS]
	nosmart
	call	far ptr FREE_BLOCK
	smart
@@1:	retf
; ALLOC_HASH_TABLE: the symbol hash table made for the size from /kh (AX, kept between 1000 and
; 32767): the slot count is the power of two above AX's top bit (HASH_TABLE_SLOTS,
; HASH_SLOTS_LEFT), its byte-offset mask goes to HASH_SLOT_MASK, and the table (slots/8 paragraphs,
; ALLOC_EXACT) is allocated at HASH_TABLE_SEG and cleared.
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
	call	far ptr ALLOC_EXACT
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
; first) read into COUNTRY_INFO; from DOS 2.11 up its date and time separators are then replaced
; by "/" and ":".
DOS_INIT:	mov	ax, ds
	mov	es, ax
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
; FIND_COMMON: FIND_FIRST's and FIND_NEXT's tail: DOS search AH, then the found name (DTA+1Eh)
; copied to DTA+17h; carry kept.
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
; INCLUDE_PATHS_INIT: no include paths yet (INCLUDE_PATH_HEAD, INCLUDE_PATH_TAIL).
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
	nosmart
	call	far ptr ALLOC_HANDLE
	smart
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
	mov	es, cx
	mov	ax, word ptr es:[INCP_NAME]
	push	es
	nosmart
	call	far ptr HANDLE_ADDRESS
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
; DOS handles less 2; SOURCE_PARAS_LEFT a quarter of HEAP_USED (at most 1200h paragraphs);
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
	call	HEAP_FREE_PARAS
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
; kept at SRC_FILE_INDEX (XREF_SOURCE_RECORD later puts the file's number there). AX = its record.
BEGIN_SOURCE_FILE:	call	FIND_EARLIER_SOURCE
	jb	@@1
	mov	word ptr ds:[READ_SOURCE_SEGMENT], cx
	mov	word ptr ds:[SOURCE_LIST_TAIL], cx
	xor	ax, ax
	mov	cx, ax
	mov	dx, ax
	call	SOURCE_SEEK_LINE
	jmp	short short @@2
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
	call	near ptr ALLOC_HANDLE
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
	push	cs
	call	FILE_GET_TIME
	jb	@@3
	mov	bx, cx
	mov	ax, word ptr es:[SRC_NAME]
	mov	cl, byte ptr es:[SRC_NAME_LENGTH]
	dec	cl
	push	es
	call	far ptr FAR_NOTE_DEPENDENCY
	pop	es
	mov	word ptr es:[SRC_FILE_INDEX], ax
@@2:	call	PARENT_SOURCE_PLACE
	mov	ax, es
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
	mov	byte ptr es:[SRC_KIND], SRCF_TEXT_IN_MEMORY
	mov	word ptr es:[SRC_LINE], 0
	jmp	short short @@2
@@1:	mov	ax, si
	mov	cx, ax
	mov	si, di
	inc	ax
	mov	dx, ax
	push	cs
	call	near ptr ALLOC_HANDLE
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
	mov	byte ptr es:[SRC_FILE_INDEX], al
	mov	al, byte ptr ds:[COND_TRUE_LEVEL]
	mov	byte ptr es:[SRC_FILE_INDEX_HIGH], al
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
@@3:	add	word ptr es:[TBLK_END], cx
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
	mov	es, ax
	push	es
	call	TEXT_QUEUE_TRIM
	pop	es
	call	SOURCE_RESET_BUFFER
	retf
; END_MACRO_SOURCE: EXITM: the current text source (a macro expansion) ended: the conditional
; state saved by PUSH_SOURCE restored (COND_DEPTH, COND_TRUE_LEVEL), its blocks freed and its
; parent made current; in a file, error E_ONLY_IN_MACRO "Can't use this outside macro".
END_MACRO_SOURCE:	mov	es, word ptr ds:[READ_SOURCE_SEGMENT]
	test	byte ptr es:[SRC_KIND], SRCF_TEXT_IN_MEMORY
	je	@@1
	mov	al, byte ptr es:[SRC_FILE_INDEX]
	mov	byte ptr ds:[COND_DEPTH], al
	mov	al, byte ptr es:[SRC_FILE_INDEX_HIGH]
	mov	byte ptr ds:[COND_TRUE_LEVEL], al
	call	FREE_SOURCE_BLOCKS
	mov	cx, word ptr es:[SRC_PARENT]
	mov	word ptr ds:[READ_SOURCE_SEGMENT], cx
	retf
@@1:	mov	cx, E_ONLY_IN_MACRO
	jmp	ERROR_REPORT_FAR
; RECLAIM_SOURCE_BLOCK: RECLAIM_MEMORY's step: the oldest buffered source's buffer given back (not
; the one being
; read unless its block is over 20h); carry when there is none.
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
	push	cs
	call	near ptr FREE_BLOCK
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
; SET_SOURCE_INDEX: the source ES's file number (+16h) := AX.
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
	jmp	near ptr HANDLE_ADDRESS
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
	mov	ax, word ptr es:[SRC_LINE]
	mov	dx, word ptr es:[SRC_FILE_POS]
	mov	cx, word ptr es:[SRC_FILE_POS+2]
	add	dx, word ptr es:[SRC_BUFFER_POS]
	adc	cx, 0
@@1:	call	SOURCE_SEEK_LINE
	pop	cx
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
; READ_LINE: the next line of the source context ES into DI (CX at most), its line feed made a
; carriage return, reading the next block of the file when needed. In MASM51 mode (MODEF_NOMASM51
; clear) a line ending in "\" is joined to the next; a longer line gives "Line too long -
; truncating" (25h). At the end of a nested source (an included file, a macro) carry is set and its
; parent resumed at its place; at the end of the outermost one, "Unexpected end of file encountered"
; (E_UNEXPECTED_END_OF_FILE).
READ_LINE:	mov	ax, word ptr es:[SRC_BUFFER]
	and	ax, ax
	je	@@5
	mov	si, word ptr es:[SRC_BUFFER_POS]
	mov	ds, ax
	push	ss
	pop	es
	mov	dx, di
	add	si, 6
@@1:	mov	bx, word ptr ds:[TBLK_END]
	sub	bx, si
	cmp	bx, cx
	jb	@@8
	mov	ah, LF
@@2:	lodsb
	stosb
	cmp	al, ah
	loopne	@@2
	jne	@@11
@@3:	mov	byte ptr es:[di-1], CR
	cmp	word ptr es:[di-3], 0D5Ch
	je	@@7
	cmp	byte ptr es:[di-2], '\'
	je	@@6
@@4:	sub	si, 6
	mov	ax, ds
	push	ss
	pop	ds
	mov	es, word ptr ds:[READ_SOURCE_SEGMENT]
	mov	word ptr es:[SRC_BUFFER], ax
	mov	word ptr es:[SRC_BUFFER_POS], si
	inc	word ptr es:[SRC_LINE]
	clc
	ret
@@5:	push	cx
	push	di
	call	SOURCE_NEXT_BLOCK
	pop	di
	pop	cx
	jae	READ_LINE
	jmp	short @@14
@@6:	inc	di
	dec	cx
@@7:	test	word ptr ss:[MODE_FLAGS], MODEF_NOMASM51
	jne	@@4
	sub	di, 3
	cmp	di, dx
	jb	@@4
	jmp	short @@12
@@8:	and	bx, bx
	je	@@10
	xchg	cx, bx
	mov	ah, LF
@@9:	lodsb
	stosb
	dec	bx
	cmp	al, ah
	loopne	@@9
	mov	cx, bx
	je	@@3
@@10:	push	cx
	push	dx
	call	NEXT_TEXT_BLOCK
	pop	dx
	pop	cx
	jb	@@13
	jcxz	@@11
	jmp	@@1
@@11:	push	cx
	push	dx
	call	@@19
	pop	dx
	pop	cx
	jb	@@13
	jmp	@@3
@@12:	call	@@4
	add	cx, 3
	mov	ax, word ptr es:[SRC_LINE]
	jmp	READ_LINE
@@13:	push	ss
	pop	ds
@@14:	push	cx
	push	di
	mov	es, word ptr ds:[READ_SOURCE_SEGMENT]
	test	byte ptr es:[SRC_KIND], SRCF_TEXT_IN_MEMORY
	je	@@15
	call	FREE_SOURCE_BLOCKS
	jmp	short @@17
@@15:	call	UNLINK_SOURCE_BLOCK
	mov	cx, word ptr ds:[BUFFERED_SOURCE_HEAD]
	mov	dx, es
	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], dx
	mov	word ptr es:[SRC_BUFFERED_PREV], cx
	mov	word ptr es:[SRC_BUFFERED_NEXT], 0
	jcxz	@@16
	push	ds
	mov	ds, cx
	mov	word ptr ds:[SRC_BUFFERED_NEXT], dx
	pop	ds
	jmp	short @@17
@@16:	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx
@@17:	mov	bx, word ptr es:[SRC_PARENT]
	or	bx, bx
	je	@@18
	mov	ax, word ptr es:[SRC_PARENT_LINE]
	mov	dx, word ptr es:[SRC_PARENT_PLACE]
	mov	cx, word ptr es:[SRC_PARENT_PLACE+2]
	mov	word ptr ds:[READ_SOURCE_SEGMENT], bx
	mov	es, bx
	call	SOURCE_SEEK_LINE
	pop	di
	pop	cx
	stc
	ret
@@18:	call	far ptr FAR_CHECK_OPEN_BLOCKS
	mov	cx, E_UNEXPECTED_END_OF_FILE+ERRF_FATAL
	jmp	ERROR_REPORT_FAR
@@19:	mov	al, LF
	dec	di
	stosb
	mov	cx, E_LINE_TOO_LONG
	push	ds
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
	pop	ds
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
	mov	es, word ptr ss:[READ_SOURCE_SEGMENT]
	mov	word ptr es:[SRC_BUFFER_POS], si
	call	SOURCE_NEXT_BLOCK
	jb	@@2
	mov	ds, word ptr es:[SRC_BLOCKS]
	mov	si, 6
	clc
@@2:	pop	di
	pop	es
	ret
; SOURCE_DEPTH: AX = how deep the source context ES is nested (its parents through +0Ch).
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
; after its 6-byte header, less when the largest free block is smaller (at least 2 paragraphs) (+2
; its size, +4 the offset filled to).
TEXT_QUEUE_RESET:	mov	word ptr ds:[TEXT_QUEUE_SEG], 0
	mov	word ptr ds:[TEXT_QUEUE_PTR], 10h
	mov	word ptr ds:[TEXT_QUEUE_PTR+2], es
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
	push	cs
	call	near ptr FREE_BLOCK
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
	call	near ptr ALLOC_BLOCK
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
	push	cs
	call	near ptr FREE_BLOCK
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
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	ds
	push	es
	pop	ds
	mov	dx, di
	mov	al, 0
	push	cs
	call	DOS_OPEN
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
; (+1Eh), or of open files (+22h).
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
	push	cs
	call	DOS_CLOSE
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
; PARENT_SOURCE_PLACE: the source ES's SRC_PARENT_PLACE (+6, +8) set to where its parent was
; reading: a text parent's offset and segment, or a file parent's file position at its read point
; (0 without a parent), for READ_LINE to return to; the parent's line is kept by
; INIT_SOURCE_RECORD.
PARENT_SOURCE_PLACE:	mov	cx, word ptr es:[SRC_PARENT]
	xor	ax, ax
	jcxz	@@3
	push	es
	mov	es, cx
	mov	ax, word ptr es:[SRC_BUFFER_POS]
	test	byte ptr es:[SRC_KIND], SRCF_TEXT_IN_MEMORY
	je	@@1
	mov	cx, word ptr es:[SRC_BUFFER]
	jmp	short @@2
@@1:	xor	cx, cx
	add	ax, word ptr es:[SRC_FILE_POS]
	adc	cx, word ptr es:[SRC_FILE_POS+2]
@@2:	pop	es
@@3:	mov	word ptr es:[SRC_PARENT_PLACE], ax
	mov	word ptr es:[SRC_PARENT_PLACE+2], cx
	ret
; SOURCE_SEEK_LINE, SOURCE_NEXT_BLOCK, SOURCE_REOPEN_AT, SOURCE_REOPEN: the source ES positioned
; at line AX and place CX:DX (a file position; for a text source its segment and offset): within
; the buffer when it holds that place, else the file (re)opened ("Can't locate file" when it
; cannot be: OPEN_SOURCE_FILE), sought and a block of up to SOURCE_READ_SIZE read (fatal code 5
; when the seek or read fails; at the end of the file a line feed added and SRCF_END_READ set), the
; block's paragraphs taken from SOURCE_PARAS_LEFT (the buffers first in BUFFERED_SOURCE_HEAD's
; list released while short) and the source made the newest buffered one. SOURCE_NEXT_BLOCK reads
; the next block from the read point; carry for a text source or after the end of the file.
; SOURCE_REOPEN_AT first gives up the old buffer.
SOURCE_SEEK_LINE:	mov	word ptr es:[SRC_LINE], ax
	test	byte ptr es:[SRC_KIND], SRCF_TEXT_IN_MEMORY
	jne	@@1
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
@@1:	mov	word ptr es:[SRC_BUFFER], cx
	mov	word ptr es:[SRC_BUFFER_POS], dx
	ret
SOURCE_NEXT_BLOCK:	test	byte ptr es:[SRC_KIND], SRCF_TEXT_IN_MEMORY+SRCF_END_READ
	jne	@@1
	mov	dx, word ptr es:[SRC_FILE_POS]
	mov	cx, word ptr es:[SRC_FILE_POS+2]
	add	dx, word ptr es:[SRC_BUFFER_POS]
	adc	cx, 0
	call	@@2
	clc
	ret
@@1:	stc
	ret
@@2:	cmp	word ptr es:[SRC_BLOCKS], 0
	je	SOURCE_REOPEN
SOURCE_REOPEN_AT:	push	cx
	push	dx
	call	RELEASE_SOURCE_BUFFER
	pop	dx
	pop	cx
SOURCE_REOPEN:	mov	word ptr es:[SRC_FILE_POS], dx
	mov	word ptr es:[SRC_FILE_POS+2], cx
	call	TEXT_QUEUE_RESET
	call	OPEN_SOURCE_FILE
	xor	al, al
	mov	bx, word ptr es:[SRC_HANDLE]
	mov	dx, word ptr es:[SRC_FILE_POS]
	mov	cx, word ptr es:[SRC_FILE_POS+2]
	push	cs
	call	DOS_SEEK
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
@@1:	push	cs
	call	DOS_READ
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
	push	cs
	call	near ptr FREE_BLOCK
@@1:	pop	dx
	mov	ax, bp
	mov	cx, 200h
	push	cs
	call	near ptr ALLOC_BLOCK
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
; ERRORS_INIT: no errors recorded (ERROR_LIST_HEAD on).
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
@@2:	mov	es, ax
	push	word ptr es:[ERR_NEXT]
	mov	cx, word ptr es:[ERR_CODE]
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
	cmp	word ptr es:[ERR_SOURCE], 0
	je	@@7
	push	ax
	mov	dx, word ptr es:[ERR_PREV]
	mov	cx, word ptr es:[ERR_NEXT]
	jcxz	@@3
	push	ds
	mov	ds, cx
	mov	word ptr ds:[ERR_PREV], dx
	pop	ds
	jmp	short @@4
@@3:	mov	word ptr ds:[ERROR_LIST_TAIL], dx
@@4:	and	dx, dx
	je	@@5
	push	ds
	mov	ds, dx
	mov	word ptr ds:[ERR_NEXT], cx
	pop	ds
	jmp	short @@6
@@5:	mov	word ptr ds:[ERROR_LIST_HEAD], cx
@@6:	pop	ax
	mov	dx, 1
	push	cs
	call	near ptr FREE_BLOCK
	dec	word ptr ds:[RECORDED_ERROR_COUNT]
@@7:	pop	ax
	jmp	@@1
; ERROR_REPORT_FAR: record the error CX for the current line (DI, DX its operands): an error
; record in the list at ERROR_LIST_HEAD/ERROR_LIST_TAIL, or in a later pass merged in by place,
; replacing the same error recorded there before; a fatal error (4000h) is always recorded,
; otherwise it is dropped when the line has a forward reference pending (LINEF_FORWARD_REF) or, for
; an error (not a warning, 8000h), when the line already has one (LINEF_ERROR_REPORTED) and MULTERRS
; is off (MODEF_MULTERRS); a fatal error then ends the assembly (FATAL_ERROR_CODE 0Ah, back to
; FATAL_EXIT_SP with carry).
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
	push	ax
	push	si
	mov	ax, 1
	push	cx
	mov	cx, ax
	push	cs
	call	near ptr ALLOC_BLOCK
	pop	cx
	mov	es, ax
	mov	word ptr es:[ERR_CODE], cx
	mov	word ptr es:[ERR_ARG], di
	mov	word ptr es:[ERR_ARG2], dx
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	word ptr es:[ERR_LINE], ax
	mov	ax, word ptr ds:[LINE_SOURCE]
	mov	word ptr es:[ERR_SOURCE], ax
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_MOVED+PASSF_SECOND
	jne	@@6
	mov	cx, word ptr ds:[ERROR_LIST_TAIL]
	mov	dx, es
	mov	word ptr ds:[ERROR_LIST_TAIL], dx
	mov	word ptr es:[ERR_PREV], cx
	mov	word ptr es:[ERR_NEXT], 0
	jcxz	@@4
	push	ds
	mov	ds, cx
	mov	word ptr ds:[ERR_NEXT], dx
	pop	ds
	jmp	short @@5
@@4:	mov	word ptr ds:[ERROR_LIST_HEAD], dx
@@5:	call	COUNT_ERROR
	jmp	@@19
@@6:	mov	bx, es
@@7:	mov	ax, word ptr ds:[ERROR_MERGE_POS]
@@8:	and	ax, ax
	je	@@14
	mov	es, bx
	mov	cx, word ptr es:[ERR_LINE]
	mov	di, word ptr es:[ERR_SOURCE]
	mov	es, ax
	mov	ax, word ptr es:[ERR_LINE]
	mov	dx, word ptr es:[ERR_SOURCE]
	push	cs
	call	COMPARE_SOURCE_POSITIONS
	ja	@@14
	mov	ax, word ptr es:[ERR_NEXT]
	mov	word ptr ds:[ERROR_MERGE_POS], ax
	jne	@@8
	mov	ax, word ptr es:[ERR_CODE]
	mov	dx, word ptr es:[ERR_ARG]
	mov	cx, es
	mov	es, bx
	cmp	ax, word ptr es:[ERR_CODE]
	jne	@@7
	test	ax, 1800h
	je	@@9
	cmp	dx, word ptr es:[ERR_ARG]
	jne	@@7
@@9:	mov	es, cx
	mov	dx, word ptr es:[ERR_PREV]
	mov	cx, word ptr es:[ERR_NEXT]
	jcxz	@@10
	push	ds
	mov	ds, cx
	mov	word ptr ds:[ERR_PREV], dx
	pop	ds
	jmp	short @@11
@@10:	mov	word ptr ds:[ERROR_LIST_TAIL], dx
@@11:	and	dx, dx
	je	@@12
	push	ds
	mov	ds, dx
	mov	word ptr ds:[ERR_NEXT], cx
	pop	ds
	jmp	short @@13
@@12:	mov	word ptr ds:[ERROR_LIST_HEAD], cx
@@13:	mov	ax, es
	mov	dx, 1
	push	cs
	call	near ptr FREE_BLOCK
@@14:	mov	cx, word ptr ds:[ERROR_MERGE_POS]
	mov	es, bx
	mov	dx, es
	jcxz	@@15
	push	ds
	mov	ds, cx
	mov	ax, word ptr ds:[ERR_PREV]
	mov	word ptr ds:[ERR_PREV], dx
	pop	ds
	jmp	short @@16
@@15:	mov	ax, word ptr ds:[ERROR_LIST_TAIL]
	mov	word ptr ds:[ERROR_LIST_TAIL], dx
@@16:	and	ax, ax
	je	@@17
	push	ds
	mov	ds, ax
	mov	word ptr ds:[ERR_NEXT], dx
	pop	ds
	jmp	short @@18
@@17:	mov	word ptr ds:[ERROR_LIST_HEAD], dx
@@18:	mov	word ptr es:[ERR_PREV], ax
	mov	word ptr es:[ERR_NEXT], cx
	call	COUNT_ERROR
@@19:	mov	ax, word ptr ds:[ERROR_LIST_HEAD]
	mov	word ptr ds:[NEXT_LISTED_ERROR], ax
	test	word ptr es:[ERR_CODE], ERRF_FATAL
	je	@@20
	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Ah
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	stc
	retf
@@20:	pop	si
	pop	ax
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
	mov	es, cx
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	dx, word ptr ds:[LINE_SOURCE]
	mov	cx, word ptr es:[ERR_LINE]
	mov	di, word ptr es:[ERR_SOURCE]
	push	cs
	call	COMPARE_SOURCE_POSITIONS
	jb	@@3
	jne	@@2
	push	es
	call	FORMAT_ERROR
	mov	si, ERROR_LINE
	push	cs
	call	LIST_ERROR_TEXT
	pop	es
@@2:	mov	cx, word ptr es:[ERR_NEXT]
	mov	word ptr ds:[NEXT_LISTED_ERROR], cx
	jmp	@@1
@@3:	retf
; REPORT_ERRORS: report the recorded errors, each through PRINT_ERROR and the routine SI
; (ERROR_PRINT_ROUTINE), at most MAX_RECORDED_MESSAGES messages and MAX_RECORDED_ERRORS errors
; (warnings not counted); past a limit, error E_TOO_MANY_ERRORS ("Too many errors or warnings") at
; that place, then only the fatal ones.
REPORT_ERRORS:	mov	word ptr ds:[ERROR_PRINT_ROUTINE], si
	mov	ax, word ptr ds:[MAX_RECORDED_MESSAGES]
	mov	word ptr ds:[MESSAGES_TO_REPORT], ax
	mov	ax, word ptr ds:[MAX_RECORDED_ERRORS]
	mov	word ptr ds:[ERRORS_TO_REPORT], ax
	mov	cx, word ptr ds:[ERROR_LIST_HEAD]
@@1:	jcxz	@@3
	mov	es, cx
	cmp	word ptr ds:[MESSAGES_TO_REPORT], 0
	je	@@4
	test	word ptr es:[ERR_CODE], ERRF_WARNING
	jne	@@2
	cmp	word ptr ds:[ERRORS_TO_REPORT], 0
	je	@@4
	dec	word ptr ds:[ERRORS_TO_REPORT]
@@2:	dec	word ptr ds:[MESSAGES_TO_REPORT]
	push	es
	call	PRINT_ERROR
	pop	es
	mov	cx, word ptr es:[ERR_NEXT]
	jmp	@@1
@@3:	retf
@@4:	push	es
	mov	ax, 1
	mov	cx, ax
	push	cs
	call	near ptr ALLOC_BLOCK
	mov	es, ax
	mov	word ptr es:[ERR_CODE], E_TOO_MANY_ERRORS
	pop	ds
	mov	ax, word ptr ds:[ERR_LINE]
	mov	word ptr es:[ERR_LINE], ax
	mov	ax, word ptr ds:[ERR_SOURCE]
	mov	word ptr es:[ERR_SOURCE], ax
	push	ds
	push	ss
	pop	ds
	push	es
	call	PRINT_ERROR
	pop	es
	mov	ax, es
	mov	dx, 1
	push	cs
	call	near ptr FREE_BLOCK
	pop	es
@@5:	test	word ptr es:[ERR_CODE], ERRF_FATAL
	je	@@6
	push	es
	call	PRINT_ERROR
	pop	es
@@6:	mov	ax, word ptr es:[ERR_NEXT]
	and	ax, ax
	je	@@3
	mov	es, ax
	jmp	@@5
; ERROR_SOURCE_LINE: (/z) the source line an error belongs to, read again from its file.
ERROR_SOURCE_LINE:	push	es
	mov	dx, word ptr es:[ERR_SOURCE]
	mov	ax, word ptr es:[ERR_LINE]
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
	pop	es
	ret
; FORMAT_ERROR: the error ES's message line at ERROR_LINE: its kind's prefix (fatal 4000h, warning
; 8000h, else error), the file and line, the macro and its line when the error is inside a macro
; expansion, and the message (01h and a pointer to it), followed by the symbol's name (code
; 1000h), a source's name (2000h) or " by n bytes" (800h) from its operands; ended by 0, DI just
; past it.
FORMAT_ERROR:	mov	bx, ERROR_LINE
	test	word ptr es:[ERR_CODE], ERRF_FATAL
	mov	si, FATAL_PREFIX
	jne	@@1
	test	word ptr es:[ERR_CODE], ERRF_WARNING
	mov	si, ERROR_PREFIX
	je	@@1
	mov	si, WARNING_PREFIX
@@1:	call	APPEND_STRING_BX
	push	es
	mov	ax, word ptr es:[ERR_LINE]
	mov	dx, word ptr es:[ERR_SOURCE]
	push	cs
	call	SOURCE_FILE_LINE
	push	ax
	push	cs
	call	SOURCE_CONTEXT_NAME
	pop	ax
	call	APPEND_SOURCE_PLACE
	pop	es
	push	es
	mov	ax, word ptr es:[ERR_LINE]
	mov	dx, word ptr es:[ERR_SOURCE]
	push	ax
	push	cs
	call	SOURCE_CONTEXT_NAME
	pop	ax
	and	dl, dl
	je	@@2
	call	APPEND_SOURCE_PLACE
@@2:	pop	es
	mov	ax, word ptr es:[ERR_CODE]
	and	ax, ERRF_NUMBER
	shl	ax, 1
	mov	si, ax
	mov	si, word ptr [si+ERROR_MESSAGES]
	mov	byte ptr [bx], 1
	inc	bx
	mov	word ptr [bx], si
	add	bx, 2
	test	word ptr es:[ERR_CODE], ERRF_SYMBOL
	je	@@3
	mov	si, COLON_SPACE_TEXT
	call	APPEND_STRING_BX
	push	es
	mov	es, word ptr es:[ERR_ARG]
	call	far ptr FAR_SYMBOL_NAME_MESSAGE
	call	near ptr APPEND_TRIMMED
	pop	es
	jmp	short @@6
@@3:	test	word ptr es:[ERR_CODE], ERRF_SOURCE
	je	@@4
	mov	si, COLON_SPACE_TEXT
	call	APPEND_STRING_BX
	push	es
	mov	dx, word ptr es:[ERR_ARG]
	push	cs
	call	SOURCE_CONTEXT_NAME
	mov	si, di
	call	APPEND_ES_STRING
	pop	es
	jmp	short @@6
@@4:	test	word ptr es:[ERR_CODE], ERRF_BYTES
	je	@@6
	mov	si, BY_TEXT
	call	APPEND_STRING_BX
	mov	cx, word ptr es:[ERR_ARG2]
	jcxz	@@5
	mov	ax, cx
	call	APPEND_HEX_WORD
@@5:	mov	ax, word ptr es:[ERR_ARG]
	call	APPEND_HEX_WORD
	mov	si, H_BYTES_TEXT
	call	APPEND_STRING_BX
@@6:	mov	byte ptr [bx], 0
	inc	bx
	mov	di, bx
	ret
C0F9B	ends

CODE0	segment byte public 'CODE'
	assume	cs:CODE0
; SYMTAB_VALUE_LINE_STUB, SYMTAB_FIELD_LINE_STUB, XREF_NOTE_NAME_STUB: near stubs calling the far
; routines, for FAR_FOR_EACH_STRUC_MEMBER, FAR_FOR_EACH_RECORD_FIELD and FAR_FOR_EACH_SYMBOL, which
; call SI with CS = CODE0.
SYMTAB_VALUE_LINE_STUB	equ	$	; equ $, not a label, to keep the @@ scope
	call	far ptr SYMTAB_VALUE_LINE
	ret
SYMTAB_FIELD_LINE_STUB	equ	$	; equ $, not a label, to keep the @@ scope
	call	far ptr SYMTAB_FIELD_LINE
	ret
XREF_NOTE_NAME_STUB	equ	$	; equ $, not a label, to keep the @@ scope
	call	far ptr XREF_NOTE_NAME
	ret
; TYPE_SIZE: DX:AX = the size of the type BL (its low 4 bits; TYPE_SIZE_TABLE), or for a
; structure type (0Ah) the size of the structure CX.
TYPE_SIZE:	and	bl, 0Fh
	cmp	bl, 0Ah
	je	@@1
	xor	bh, bh
	mov	al, byte ptr [bx+TYPE_SIZE_TABLE]
	xor	ah, ah
	xor	dx, dx
	ret
@@1:	push	es
	push	si
	mov	es, cx
	call	STRUC_DATA_ITEM
	call	STRUCTURE_SIZE
	pop	si
	pop	es
	ret
; SYMBOL_LENGTH, SYMBOL_SIZE: DX:AX = LENGTH's and SIZE's value for the symbol ES. LENGTH: a
; label's or member's element count (LABEL_LENGTH), 1 for other kinds; zero flag (BL 0) for an
; undefined symbol, which is marked used (UNDEF_FLAGS 80h). SIZE: the size of its type times its
; LENGTH (in Ideal mode, MODEF_IDEAL, a data label's or member's LABEL_SIZE, 0 for a code
; label), a structure's size, a segment's current size (LOCATION_COUNTER or SEG_LOCATION); 0 for
; other kinds. SIZE gives zero flag, DX:AX not set, for an undefined symbol (not marked) and for
; kind 10h; in MASM mode its 0 for other kinds also comes with zero flag (SYMBOL_SIZE (*1)), so
; SIZE_OF_SYMBOL takes it as undefined.
SYMBOL_LENGTH:	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	je	@@2
	test	bl, KIND_LABEL
	jne	@@1
	cmp	bl, KIND_MEMBER
	je	@@1
	xor	dx, dx
	mov	ax, 1
	and	ax, ax
	ret
@@1:	and	bl, bl
	mov	ax, word ptr es:[LABEL_LENGTH]
	mov	dx, word ptr es:[LABEL_LENGTH_HIGH]
	ret
@@2:	or	byte ptr es:[UNDEF_FLAGS], 80h
	and	bl, bl
	ret
SYMBOL_SIZE:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@7
	mov	cx, word ptr es:[LABEL_TYPE]
	mov	bl, byte ptr es:[SYM_KIND]
	test	bl, KIND_LABEL
	jne	@@5
	and	bl, KIND_MASK
	je	@@6
	cmp	bl, KIND_NEW_SEGMENT
	je	@@6
	cmp	bl, KIND_STRUCTURE
	je	@@4
	cmp	bl, KIND_MEMBER
	je	@@1
	cmp	bl, KIND_SEGMENT
	je	@@2
	xor	ax, ax	; (*1)
	xor	dx, dx
	ret
@@1:	mov	bl, byte ptr es:[MEMBER_KIND]
	mov	cx, word ptr es:[MEMBER_TYPE]
	jmp	short @@5
@@2:	mov	ax, es
	cmp	ax, word ptr ds:[CURRENT_SEGMENT]
	jne	@@3
	and	bl, bl
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	ret
@@3:	and	bl, bl
	mov	ax, word ptr es:[SEG_LOCATION]
	mov	dx, word ptr es:[SEG_LOCATION_HIGH]
	ret
@@4:	mov	cx, es
	mov	bl, 0Ah
@@5:	call	TYPE_SIZE
	push	ax
	push	dx
	call	SYMBOL_LENGTH
	pop	di
	pop	cx
	mov	bx, ax
	call	MUL_CHECKED
	mov	ax, word ptr [bx]
	mov	dx, word ptr [bx+2]
	xor	bl, bl
	dec	bl
@@6:	ret
@@7:	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	je	@@6
	cmp	bl, KIND_NEW_SEGMENT
	je	@@6
	test	bl, KIND_LABEL
	jne	@@10
	cmp	bl, KIND_MEMBER
	je	@@9
	cmp	bl, KIND_SEGMENT
	je	@@2
	cmp	bl, KIND_STRUCTURE
	je	@@8
	xor	dx, dx
	xor	ax, ax
	xor	bl, bl
	dec	bl
	ret
@@8:	mov	cx, es
	mov	bl, 0Ah
	call	TYPE_SIZE
	and	bl, bl
	ret
@@9:	and	bl, bl
	mov	ax, word ptr es:[LABEL_SIZE]
	mov	dx, word ptr es:[LABEL_SIZE_HIGH]
	ret
@@10:	and	bl, 0Fh
	je	@@9
	cmp	bl, 7
	jb	@@9
	cmp	bl, 0Ah
	je	@@9
	mov	ax, 0
	mov	dx, ax
	ret
; SYMBOL_MASK, SYMBOL_WIDTH: DX:AX = the mask or width of the symbol ES: a record (kind 0Dh) or
; a record field (0Ah); anything else is "Symbol has no width or mask", and 0.
SYMBOL_MASK:	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	je	@@7
	cmp	bl, KIND_RECORD
	je	@@1
	cmp	bl, KIND_RECORD_FIELD
	je	@@2
	mov	cx, E_SYMBOL_HAS_NO_WIDTH+ERRF_SYMBOL
	mov	di, es
	call	ERROR_REPORT
	xor	ax, ax
	mov	dx, ax
	jmp	short @@6
@@1:	push	es
	call	SYMBOL_DATA
	mov	es, ax
	mov	cx, word ptr es:[REC_WIDTH]
	pop	es
	xor	bl, bl
	jmp	short @@3
@@2:	mov	cl, byte ptr es:[FIELD_WIDTH]
	xor	ch, ch
	push	es
	mov	es, word ptr es:[FIELD_RECORD]
	mov	bl, byte ptr es:[REC_WIDTH]
	pop	es
	sub	bl, byte ptr es:[FIELD_WIDTH]
	sub	bl, byte ptr es:[FIELD_START]
@@3:	xor	ax, ax
	xor	dx, dx
	jcxz	@@6
@@4:	stc
	rcl	ax, 1
	rcl	dx, 1
	loop	@@4
	and	bl, bl
	je	@@6
@@5:	shl	ax, 1
	rcl	dx, 1
	dec	bl
	jne	@@5
@@6:	xor	bl, bl
	dec	bl
@@7:	ret
SYMBOL_WIDTH:	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	je	@@4
	cmp	bl, KIND_RECORD
	je	@@1
	cmp	bl, KIND_RECORD_FIELD
	je	@@2
	mov	cx, E_SYMBOL_HAS_NO_WIDTH+ERRF_SYMBOL
	mov	di, es
	call	ERROR_REPORT
	xor	ax, ax
	mov	dx, ax
	jmp	short @@3
@@1:	push	es
	call	SYMBOL_DATA
	mov	es, ax
	mov	ax, word ptr es:[REC_WIDTH]
	pop	es
	xor	dx, dx
	jmp	short @@3
@@2:	mov	al, byte ptr es:[FIELD_WIDTH]
	xor	ah, ah
	xor	dx, dx
@@3:	xor	bl, bl
	dec	bl
@@4:	ret
; MARK_PUBLICDLL: flag the symbol ES public for a DLL (+8 bit 14), then public (into MARK_PUBLIC).
MARK_PUBLICDLL:	or	word ptr es:[SYM_NUMBER], 4000h
; MARK_PUBLIC, MARK_PUBLICDLL, MARK_REFERENCED: flag the symbol ES public (+7 bit 7), public for a
; DLL (+8 bit 14 too), or referenced by a fixup (+8 bit 13).
MARK_PUBLIC:	or	byte ptr es:[SYM_KIND], SYMF_PUBLIC
	ret
MARK_REFERENCED:	or	word ptr es:[SYM_NUMBER], 2000h
	ret
; ADD_OBJ_PUBLIC, ADD_OBJ_PUBLICDLL, ADD_OBJ_PUBLIC_REF: the symbol ES's object item of that kind,
; from its name, number and address (DX:AX at BX:CX).
ADD_OBJ_PUBLIC:	push	si
	call	SYMBOL_ITEM_ARGS
	mov	bp, word ptr es:[SYM_NUMBER]
	and	bp, 1FFFh
	call	far ptr NEW_OBJ_PUBLIC
	pop	si
	ret
ADD_OBJ_PUBLICDLL:	push	si
	call	SYMBOL_ITEM_ARGS
	mov	bp, word ptr es:[SYM_NUMBER]
	and	bp, 1FFFh
	call	far ptr NEW_OBJ_PUBLICDLL
	pop	si
	ret
ADD_OBJ_PUBLIC_REF:	push	si
	call	SYMBOL_ITEM_ARGS
	call	far ptr NEW_OBJ_PUBLIC_REF
	pop	si
	ret
; SYMBOL_ITEM_ARGS: the registers a NEW_OBJ_PUBLIC call takes, from the symbol ES and its address.
SYMBOL_ITEM_ARGS:	mov	di, dx
	mov	dx, bx
	mov	bx, cx
	mov	si, ax
	mov	ax, word ptr es:[SYM_NAME_HANDLE]
	mov	cl, byte ptr es:[SYM_NUMBER+1]
	rol	cl, 1
	and	cx, 1
	add	cl, byte ptr es:[SYM_NAME_LENGTH]
	ret
; FOR_EACH_PUBLIC, RESET_DATA_CHAINS, END_PASS_DATA_CHAINS: FOR_EACH_SYMBOL's walk of the symbols
; with the callback OBJ_PUBLIC_CALLBACK, RESET_DATA_CALLBACK or
; END_PASS_DATA_CALLBACK.
FOR_EACH_PUBLIC:	mov	si, offset OBJ_PUBLIC_CALLBACK
	jmp	FOR_EACH_SYMBOL
; OBJ_PUBLIC_CALLBACK, OBJ_REFERENCED_CALLBACK, RESET_DATA_CALLBACK, END_PASS_DATA_CALLBACK:
; ASSEMBLE's per-symbol routines (called by FOR_EACH_SYMBOL with the symbol in AX): a public
; symbol's PUBDEF (or PUBLICDLL, SYM_NUMBER 4000h) object item; the object item of a symbol a
; fixup refers to (SYM_NUMBER 2000h) that is neither public nor an external label (SYM_KIND 90h
; clear); and, before another pass or at a pass's end, SYM_DATA_BLOCK cleared for the kinds that
; have a data block (1, 2, 3, 7, 8, 0Dh, 0Eh), so that SYMBOL_DATA starts the chain again in the
; next pass. END_PASS_DATA_CALLBACK first, for an = equate (kind 8) whose value's symbol is the
; equate itself, clears that symbol (CLEAR_VALUE_SYMBOL) and calls NOTE_PASS_DEPENDENT.
OBJ_PUBLIC_CALLBACK:	mov	es, ax
	test	byte ptr es:[SYM_KIND], SYMF_PUBLIC
	jne	@@1
	ret
@@1:	mov	dx, ax
	mov	ax, word ptr es:[SYM_TOKEN]
	test	word ptr es:[SYM_NUMBER], 4000h
	jne	@@2
	jmp	PUBLIC_SYMBOL_ITEM
@@2:	jmp	PUBLICDLL_SYMBOL_ITEM
; FOR_EACH_REFERENCED: with OPTF_OVERLAY_CODE, FOR_EACH_SYMBOL's walk with OBJ_REFERENCED_CALLBACK:
; the object items of the symbols fixups refer to; after the last pass, next to
; FOR_EACH_PUBLIC.
FOR_EACH_REFERENCED:	test	word ptr ds:[OPTION_FLAGS], OPTF_OVERLAY_CODE
	je	FOR_EACH_REFERENCED_RET
	mov	si, offset OBJ_REFERENCED_CALLBACK
	jmp	FOR_EACH_SYMBOL
OBJ_REFERENCED_CALLBACK:	mov	es, ax
	test	byte ptr es:[SYM_KIND], SYMF_PUBLIC+KIND_LABEL_EXTERNAL
	jne	FOR_EACH_REFERENCED_RET
	test	word ptr es:[SYM_NUMBER], 2000h
	jne	REFERENCED_SYMBOL_JUMP
; FOR_EACH_REFERENCED_RET: return: a jump island placed after FOR_EACH_REFERENCED, also
; OBJ_REFERENCED_CALLBACK's return.
FOR_EACH_REFERENCED_RET:	ret
; REFERENCED_SYMBOL_JUMP: on to REFERENCED_SYMBOL_ITEM for the symbol AX.
REFERENCED_SYMBOL_JUMP:	mov	dx, ax
	mov	ax, word ptr es:[SYM_TOKEN]
	jmp	REFERENCED_SYMBOL_ITEM
RESET_DATA_CHAINS:	mov	si, offset RESET_DATA_CALLBACK
	jmp	FOR_EACH_SYMBOL
RESET_DATA_CALLBACK:	mov	es, ax
	mov	al, byte ptr es:[SYM_KIND]
	test	al, KIND_LABEL
	je	@@1
	ret
@@1:	and	al, 3Fh
	cmp	al, 1
	je	@@2
	cmp	al, 2
	je	@@2
	cmp	al, 3
	je	@@2
	cmp	al, 0Dh
	je	@@2
	cmp	al, 7
	je	@@2
	cmp	al, 8
	je	@@2
	cmp	al, 0Eh
	je	@@2
	ret
@@2:	mov	word ptr es:[SYM_DATA_BLOCK], 0
	ret
END_PASS_DATA_CHAINS:	mov	si, offset END_PASS_DATA_CALLBACK
	jmp	short FOR_EACH_SYMBOL
END_PASS_DATA_CALLBACK:	mov	es, ax
	mov	dx, ax
	mov	al, byte ptr es:[SYM_KIND]
	test	al, KIND_LABEL
	je	@@1
	ret
@@1:	and	al, 3Fh
	cmp	al, 1
	je	@@4
	cmp	al, 2
	je	@@4
	cmp	al, 0Dh
	je	@@4
	cmp	al, 3
	je	@@4
	cmp	al, 7
	je	@@4
	cmp	al, 8
	je	@@2
	cmp	al, 0Eh
	je	@@4
	ret
@@2:	mov	cx, word ptr es:[SYM_DATA_BLOCK]
	jcxz	@@4
	push	es
	mov	es, cx
	mov	di, 8
	call	VALUE_SYMBOL
	cmp	ax, dx
	jne	@@3
	call	CLEAR_VALUE_SYMBOL
	pop	es
	call	NOTE_PASS_DEPENDENT
	jmp	short @@4
@@3:	pop	es
@@4:	mov	word ptr es:[SYM_DATA_BLOCK], 0
	ret
; FOR_EACH_SYMBOL: the routine SI (FOR_EACH_SYMBOL_ROUTINE) called for every symbol in the hash
; table (HASH_TABLE_SEG).
FOR_EACH_SYMBOL:	mov	word ptr ds:[FOR_EACH_SYMBOL_ROUTINE], si
	mov	es, word ptr ds:[HASH_TABLE_SEG]
	xor	bx, bx
	mov	cx, word ptr ds:[HASH_TABLE_SLOTS]
@@1:	mov	ax, word ptr es:[bx]
	and	ax, ax
	jne	@@3
@@2:	inc	bx
	inc	bx
	loop	@@1
	ret
@@3:	push	bx
	push	cx
	call	word ptr ds:[FOR_EACH_SYMBOL_ROUTINE]
	pop	cx
	pop	bx
	mov	es, word ptr ds:[HASH_TABLE_SEG]
	jmp	@@2
; FIND_SYMBOL_OR_NUMBER: FIND_OR_ADD_SYMBOL, or a name starting with a digit as kind 0Bh.
FIND_SYMBOL_OR_NUMBER:	mov	al, byte ptr [bx]
	cmp	al, '0'
	jb	FIND_OR_ADD_SYMBOL
	cmp	al, '9'
	ja	FIND_OR_ADD_SYMBOL
; ADD_DIGIT_NAME: FIND_OR_ADD_SYMBOL, the symbol made of kind 0Bh.
ADD_DIGIT_NAME:	call	FIND_OR_ADD_SYMBOL
	mov	ax, dx
	mov	es, ax
	mov	byte ptr es:[SYM_KIND], KIND_DIGIT_NAME
	ret
; FIND_OR_ADD_SYMBOL: DX = ES = the symbol of the name at BX (CX bytes), made when new (global
; scope, a block from SYMBOL_POOL_ALLOC); AX its token (SYM_TOKEN: for a new one the symbol
; itself, but when case matters, OPTF_CASE_ALL, the symbol of the name's upper-case spelling
; when there is one; see NEW_SYMBOL).
FIND_OR_ADD_SYMBOL:	push	si
	call	HASH_LOOKUP
	jb	@@1
	mov	dx, word ptr es:[bp]
	mov	es, dx
	mov	ax, word ptr es:[SYM_TOKEN]
	pop	si
	ret
@@1:	call	@@2
	xor	dx, dx
	call	NEW_SYMBOL
	pop	si
	ret
; SYMBOL_POOL_ALLOC: AX = a new 2-paragraph block from the symbol block pool (a new pool of up to
; 200h paragraphs from ALLOC_BLOCK when it is empty): a new symbol's block (FIND_OR_ADD_SYMBOL)
; and the instance blocks of kind 0Fh labels (NEW_RECORD_FIELD); LEX_LOOKUP has the same code
; inline.
SYMBOL_POOL_ALLOC	label	near
@@2:	cmp	word ptr ds:[SYMBOL_POOL_LEFT], 0
	jne	@@3
	mov	ax, 2
	mov	cx, 200h
	call	far ptr ALLOC_BLOCK
	mov	word ptr ds:[SYMBOL_POOL_LEFT], cx
	mov	word ptr ds:[SYMBOL_POOL_NEXT], ax
@@3:	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]
	add	word ptr ds:[SYMBOL_POOL_NEXT], 2
	sub	word ptr ds:[SYMBOL_POOL_LEFT], 2
	ret
; LOAD_KEYWORDS: make a symbol for each of the CX counted names at BX, marked as reserved (40h),
; in a block of 2 paragraphs each; AX = the first symbol's segment, so a keyword's number is
; its distance from there.
LOAD_KEYWORDS:	mov	ax, cx
	shl	ax, 1
	push	cx
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	pop	cx
	push	ax
@@1:	push	cx
	push	bx
	mov	cl, byte ptr [bx]
	xor	ch, ch
	inc	bx
	push	ax
	call	HASH_LOOKUP
@@2:	jae	@@2
	pop	ax
	call	NEW_SYMBOL
	mov	es, ax
	or	byte ptr es:[SYM_KIND], SYMF_RESERVED
	add	ax, 2
	pop	bx
	mov	cl, byte ptr [bx]
	xor	ch, ch
	inc	bx
	add	bx, cx
	pop	cx
	loop	@@1
	pop	ax
	ret
; FIND_KEYWORDS: the symbols of the CX counted names at BX, into the word table at DI (a name
; with 80h in its count is a number instead); AL's 40h bit marks each as reserved.
FIND_KEYWORDS:	and	al, 40h
@@1:	push	cx
	push	di
	mov	cl, byte ptr [bx]
	inc	bx
	xor	ch, ch
	test	cl, 80h
	je	@@2
	and	cl, 7Fh
	mov	dl, byte ptr [bx]
	xor	dh, dh
	jmp	short @@3
@@2:	push	bx
	push	cx
	push	ax
	call	FIND_OR_ADD_SYMBOL
	mov	es, dx
	pop	ax
	pop	cx
	pop	bx
	or	byte ptr es:[SYM_KIND], al
@@3:	add	bx, cx
	pop	di
	pop	cx
	mov	word ptr [di], dx
	inc	di
	inc	di
	loop	@@1
	ret
; SET_SYMBOL_NUMBER: the symbol ES's number in the object module (the low 13 bits of +8) := BX.
SET_SYMBOL_NUMBER:	and	word ptr es:[SYM_NUMBER], 0E000h
	or	word ptr es:[SYM_NUMBER], bx
	ret
; SYMBOL_NAME: the name of the symbol ES: ES:DI its characters, CX its length.
SYMBOL_NAME:	mov	cl, byte ptr es:[SYM_NAME_LENGTH]
	les	di, dword ptr es:[SYM_NAME]
	xor	ch, ch
	ret
; SYMBOL_NAME_TEXT: the symbol ES's name as stored (its handle +4 made an address, CX its length).
SYMBOL_NAME_TEXT:	mov	cl, byte ptr es:[SYM_NUMBER+1]
	rol	cl, 1
	and	cx, 1
	add	cl, byte ptr es:[SYM_NAME_LENGTH]
	mov	ax, word ptr es:[SYM_NAME_HANDLE]
	call	far ptr HANDLE_ADDRESS
	ret
; SYMBOL_KIND: ES = the symbol AX, AL its kind byte, DI its word at +1Ch (a label's, member's or
; GLOBAL name's type; a segment's defining source record).
SYMBOL_KIND:	mov	es, ax
	mov	al, byte ptr es:[SYM_KIND]
	mov	di, word ptr es:[LABEL_TYPE]
	ret
; DEBUG_TYPE, DEBUG_NEAR_PTR_TYPE, DEBUG_FAR_PTR_TYPE, DEBUG_NEAR32_PTR_TYPE,
; DEBUG_FAR32_PTR_TYPE: with debug information (/zi), BX = the type index of the type BL (AX the
; structure for a structure type), or of a near, far, near 32-bit or far 48-bit pointer to it
; (made the first time it is asked for); 0 without.
DEBUG_TYPE:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@2
@@1:	xor	bx, bx
	ret
@@2:	test	bl, 20h
	je	@@1
	and	bx, 0Fh
	cmp	bx, 0Ah
	je	DEBUG_STRUC_TYPE
	shl	bx, 1
	mov	bx, word ptr [bx+DEBUG_TYPE_INDEXES]
	ret
; DEBUG_STRUC_TYPE: the type index of the structure AX.
DEBUG_STRUC_TYPE:	push	es
	push	si
	mov	es, ax
	call	STRUC_DATA_ITEM
	call	STRUCTURE_TYPE
	pop	si
	pop	es
	ret
; DEBUG_PROC_TYPE, DEBUG_TYPE_FAR: DEBUG_TYPE for a procedure's label, through the table
; DEBUG_PROC_TYPE_INDEXES, or DEBUG_PASCAL_PROC_TYPE_INDEXES when the procedure's language pops its
; arguments (PROCF_CALLEE_POPS); DEBUG_TYPE_FAR the same with bit 12 set, which the label code
; (NOTE_PROC_LABEL (*1)) uses for a procedure with arguments or locals under PROCF_LANGUAGE_GIVEN.
DEBUG_PROC_TYPE:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@2
@@1:	xor	bx, bx
	ret
@@2:	test	bl, 20h
	je	@@1
	and	bx, 0Fh
	cmp	bx, 0Ah
	je	DEBUG_STRUC_TYPE
	shl	bx, 1
	mov	di, DEBUG_PROC_TYPE_INDEXES
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_CALLEE_POPS
	je	@@3
	mov	di, DEBUG_PASCAL_PROC_TYPE_INDEXES
@@3:	mov	bx, word ptr [bx+di]
	ret
DEBUG_TYPE_FAR:	call	DEBUG_PROC_TYPE
	or	bx, 1000h
	ret
DEBUG_NEAR_PTR_TYPE:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@1
	xor	bx, bx
	ret
@@1:	xor	di, di
	test	bl, 20h
	je	@@2
	mov	di, bx
	and	di, 0Fh
	cmp	di, 0Ah
	je	@@4
	shl	di, 1
@@2:	mov	cx, word ptr [di+NEAR_PTR_TYPE_CACHE]
	jcxz	@@3
	mov	bx, cx
	ret
@@3:	push	si
	push	di
	mov	bx, word ptr [di+DEBUG_TYPE_INDEXES]
	call	far ptr NEW_OBJ_NEAR_PTR_TYPE
	pop	di
	mov	word ptr [di+NEAR_PTR_TYPE_CACHE], bx
	pop	si
	ret
@@4:	push	si
	mov	es, ax
	call	STRUC_DATA_ITEM
	call	NEAR_PTR_TYPE
	pop	si
	ret
; DEBUG_FAR_PTR_TYPE: with /zi, BX = the type index of a far pointer to the type BL (made once,
; cached in
; FAR_PTR_TYPE_CACHE; a structure's through FAR_PTR_TYPE); 0 without.
DEBUG_FAR_PTR_TYPE:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@1
	xor	bx, bx
	ret
@@1:	xor	di, di
	test	bl, 20h
	je	@@2
	mov	di, bx
	and	di, 0Fh
	cmp	di, 0Ah
	je	@@4
	shl	di, 1
@@2:	mov	cx, word ptr [di+FAR_PTR_TYPE_CACHE]
	jcxz	@@3
	mov	bx, cx
	ret
@@3:	push	si
	push	di
	mov	bx, word ptr [di+DEBUG_TYPE_INDEXES]
	call	far ptr NEW_OBJ_FAR_PTR_TYPE
	pop	di
	mov	word ptr [di+FAR_PTR_TYPE_CACHE], bx
	pop	si
	ret
@@4:	push	si
	mov	es, ax
	call	STRUC_DATA_ITEM
	call	FAR_PTR_TYPE
	pop	si
	ret
; DEBUG_NEAR32_PTR_TYPE: with /zi, BX = the type index of a near 32-bit pointer to the type BL (made
; once, cached in
; NEAR32_PTR_TYPE_CACHE; a structure's through NEAR32_PTR_TYPE); 0 without.
DEBUG_NEAR32_PTR_TYPE:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@1
	xor	bx, bx
	ret
@@1:	xor	di, di
	test	bl, 20h
	je	@@2
	mov	di, bx
	and	di, 0Fh
	cmp	di, 0Ah
	je	@@4
	shl	di, 1
@@2:	mov	cx, word ptr [di+NEAR32_PTR_TYPE_CACHE]
	jcxz	@@3
	mov	bx, cx
	ret
@@3:	push	si
	push	di
	mov	bx, word ptr [di+DEBUG_TYPE_INDEXES]
	call	far ptr NEW_OBJ_NEAR32_PTR_TYPE
	pop	di
	mov	word ptr [di+NEAR32_PTR_TYPE_CACHE], bx
	pop	si
	ret
@@4:	push	si
	mov	es, ax
	call	STRUC_DATA_ITEM
	call	NEAR32_PTR_TYPE
	pop	si
	ret
; DEBUG_FAR32_PTR_TYPE: with /zi, BX = the type index of a far 48-bit pointer to the type BL (made
; once, cached in
; FAR32_PTR_TYPE_CACHE; a structure's through FAR32_PTR_TYPE); 0 without.
DEBUG_FAR32_PTR_TYPE:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@4
	xor	bx, bx
	ret
@@4:	xor	di, di
	test	bl, 20h
	je	@@1
	mov	di, bx
	and	di, 0Fh
	cmp	di, 0Ah
	je	@@3
	shl	di, 1
@@1:	mov	cx, word ptr [di+FAR32_PTR_TYPE_CACHE]
	jcxz	@@2
	mov	bx, cx
	ret
@@2:	push	si
	push	di
	mov	bx, word ptr [di+DEBUG_TYPE_INDEXES]
	call	far ptr NEW_OBJ_FAR32_PTR_TYPE
	pop	di
	mov	word ptr [di+FAR32_PTR_TYPE_CACHE], bx
	pop	si
	ret
@@3:	push	si
	mov	es, ax
	call	STRUC_DATA_ITEM
	call	FAR32_PTR_TYPE
	pop	si
	ret
; NOTE_UNDEFINED_REF, NOTE_UNDEFINED_REF_UNUSED, NOTE_UNDEFINED_VALUE: an undefined symbol's
; reference flags (+10h) given 0Ah, 6 or 1 (how it was used), if it is still undefined.
NOTE_UNDEFINED_REF:	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[UNDEF_FLAGS], 0Ah
@@1:	ret
NOTE_UNDEFINED_REF_UNUSED:	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[UNDEF_FLAGS], 6
@@1:	ret
NOTE_UNDEFINED_VALUE:	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[UNDEF_FLAGS], 1
@@1:	ret
; NOT_A_NAME, LINE_END_OR_DIGIT_NAME: zero flag when the token AX is no name: punctuation (AH 0; for
; LINE_END_OR_DIGIT_NAME only the end of the line, AL 0 too), or a symbol of kind 0Bh, a word that
; begins with a digit.
NOT_A_NAME:	and	ah, ah
	jne	@@1
	ret
@@1:	mov	bp, ds
	mov	ds, ax
	cmp	byte ptr ds:[SYM_KIND], KIND_DIGIT_NAME
	mov	ds, bp
	ret
LINE_END_OR_DIGIT_NAME:	and	ah, ah
	je	@@1
	mov	bp, ds
	mov	ds, ax
	cmp	byte ptr ds:[SYM_KIND], KIND_DIGIT_NAME
	mov	ds, bp
	ret
@@1:	and	al, al
	ret
; NAME_SYMBOL: AX = the symbol the name DX stands for (a text macro whose text is a symbol's name
; gives that symbol).
NAME_SYMBOL:	mov	es, dx
	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_TEXT_MACRO
	je	@@2
@@1:	mov	es, dx
	mov	ax, word ptr es:[SYM_TOKEN]
	ret
@@2:	push	dx
	call	SYMBOL_DATA
	pop	dx
	mov	es, ax
	cmp	word ptr es:[TEXT_TOKENS_SIZE], 0
	je	@@1
	mov	ax, word ptr es:[TEXT_TOKENS]
	call	far ptr HANDLE_ADDRESS
	mov	dx, word ptr es:[di]
	jmp	@@1
; GLOBAL_WAS_USED: zero flag clear when the undefined symbol AX has been used: its type or LENGTH
; asked for (UNDEF_FLAGS 80h, set by GLOBAL_TYPE and SYMBOL_LENGTH); a GLOBAL name so used becomes
; an external.
GLOBAL_WAS_USED:	mov	bp, ds
	mov	ds, ax
	test	byte ptr ds:[UNDEF_FLAGS], 80h
	mov	ds, bp
	ret
; IS_FAR_PROC: zero flag when the symbol AX is a far procedure label (kind 29h).
IS_FAR_PROC:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_LABEL+TC_FAR
	mov	ax, ds
	mov	ds, bp
	ret
; MARK_SEGMENT_USED, SEGMENT_USED: a segment's has-code flag (+19h): set, and tested.
MARK_SEGMENT_USED:	mov	byte ptr es:[SEG_USED], 1
	ret
SEGMENT_USED:	cmp	byte ptr es:[SEG_USED], 0
	ret
; SEGMENT_BYTE_ALIGNED, SEGMENT_WORD_ALIGNED, SEGMENT_DWORD_ALIGNED, SEGMENT_PARA_ALIGNED: zero
; flag when the segment ES's alignment (+18h, as in SEGDEF: 0 absolute, 20h byte, 40h word, A0h
; dword, 60h para) is no coarser than byte, word, dword or paragraph.
SEGMENT_BYTE_ALIGNED:	mov	al, byte ptr es:[SEG_ATTR]
	and	al, SEGF_ALIGN
	cmp	al, SEGA_BYTE
	ret
SEGMENT_WORD_ALIGNED:	mov	al, byte ptr es:[SEG_ATTR]
	and	al, SEGF_ALIGN
	cmp	al, SEGA_BYTE
	je	@@1
	cmp	al, SEGA_WORD
@@1:	ret
SEGMENT_DWORD_ALIGNED:	mov	al, byte ptr es:[SEG_ATTR]
	and	al, SEGF_ALIGN
	cmp	al, SEGA_BYTE
	je	@@1
	cmp	al, SEGA_WORD
	je	@@1
	cmp	al, SEGA_DWORD
@@1:	ret
SEGMENT_PARA_ALIGNED:	mov	al, byte ptr es:[SEG_ATTR]
	and	al, SEGF_ALIGN
	je	@@1
	cmp	al, SEGA_BYTE
	je	@@1
	cmp	al, SEGA_WORD
	je	@@1
	cmp	al, SEGA_DWORD
	je	@@1
	cmp	al, SEGA_PARA
@@1:	ret
; IS_EXTERNAL_SYMBOL: zero flag clear when the symbol AX is external: kind 9 (EXTRN without a
; type) or a label or variable of an external or communal kind (20h with 10h); AX kept.
IS_EXTERNAL_SYMBOL:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	test	al, KIND_LABEL
	je	@@1
	test	al, KIND_LABEL_EXTERNAL
	mov	ax, ds
	mov	ds, bp
	ret
@@1:	cmp	al, 9
	je	RETURN_NOT_ZERO_DS
	xor	al, al
	mov	ax, ds
	mov	ds, bp
	ret
; RETURN_NOT_ZERO_DS: zero flag clear, AX the symbol, DS restored.
RETURN_NOT_ZERO_DS:	xor	al, al
	dec	al
	mov	ax, ds
	mov	ds, bp
	ret
; SEGMENT_USE32_FLAG: zero flag clear when the segment AX is USE32.
SEGMENT_USE32_FLAG:	mov	bp, ds
	mov	ds, ax
	test	byte ptr ds:[SEG_ATTR], SEGF_USE32
	mov	ds, bp
	ret
; IS_SEGMENT, IS_TEXT_MACRO, IS_RECORD_OR_STRUC: zero flag when the symbol AX is a segment (kind
; 5), a text macro (1), or a record or structure (0Dh, 3).
IS_SEGMENT:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_SEGMENT
	mov	ax, ds
	mov	ds, bp
	ret
; IS_ADDRESS_SYMBOL: zero flag clear when the symbol AX stands for an address: any symbol but a
; segment, and a segment in MASM mode; in Ideal mode (MODEF_IDEAL) an AT segment (alignment
; 0, always private) or a private or common segment aligned PARA or PAGE gives zero flag set.
IS_ADDRESS_SYMBOL:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_SEGMENT
	jne	@@2
	test	word ptr ss:[MODE_FLAGS], MODEF_IDEAL
	je	RETURN_NOT_ZERO_DS
	mov	al, byte ptr ds:[SEG_ATTR]
	and	al, SEGF_COMBINE
	je	@@1
	cmp	al, SEGC_COMMON
	jne	@@2
@@1:	mov	al, byte ptr ds:[SEG_ATTR]
	and	al, SEGF_ALIGN
	je	@@2
	cmp	al, SEGA_PARA
	je	@@2
	cmp	al, SEGA_PAGE
@@2:	mov	ax, ds
	mov	ds, bp
	ret
; IS_DEFINED_BODY: IS_DEFINED_NAME's test by the symbol AX's kind: zero flag clear when defined: a
; label, or a text macro, macro, structure, register, = equate or alias whose data block is
; defined (DATA_FLAGS bit 0), or any other kind but 0Bh and 10h; an undefined symbol gives zero
; flag and gets UNDEF_FLAGS 1 (bit 0, as NOTE_UNDEFINED_VALUE gives it). AX and ES kept.
IS_DEFINED_BODY:	push	ax
	push	es
	mov	es, ax
	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	test	al, KIND_LABEL
	jne	@@4
	cmp	al, KIND_UNDEFINED
	je	@@2
	cmp	al, KIND_NEW_SEGMENT
	je	@@3
	cmp	al, KIND_DIGIT_NAME
	je	@@3
	cmp	al, KIND_MACRO
	je	@@1
	cmp	al, KIND_REGISTER
	je	@@1
	cmp	al, KIND_STRUCTURE
	je	@@1
	cmp	al, KIND_TEXT_MACRO
	je	@@1
	cmp	al, KIND_ALIAS
	je	@@1
	cmp	al, KIND_EQUATE
	jne	@@4
@@1:	push	bx
	push	cx
	push	dx
	push	si
	push	di
	call	SYMBOL_DATA
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	push	es
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	pop	es
	jmp	short @@4
@@2:	or	byte ptr es:[UNDEF_FLAGS], 1
@@3:	xor	al, al
@@4:	pop	es
	pop	ax
	ret
; IS_SCOPED_SYMBOL: zero flag when the symbol AX has no local scope (SYM_SCOPE 0, a global name);
; clear when it belongs to a procedure's @@ scope.
IS_SCOPED_SYMBOL:	mov	bp, ds
	mov	ds, ax
	cmp	word ptr ds:[SYM_SCOPE], 0
	mov	ds, bp
	ret
; SYMBOL_REDEFINABLE: zero flag clear when the symbol AX may be defined again (+7 bit 6, an =
; equate).
SYMBOL_REDEFINABLE:	mov	bp, ds
	mov	ds, ax
	test	byte ptr ds:[SYM_KIND], SYMF_RESERVED
	mov	ds, bp
	ret
; IS_REGISTER_SYMBOL: zero flag when the symbol AX is a register (kind 7).
IS_REGISTER_SYMBOL:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_REGISTER
	mov	ax, ds
	mov	ds, bp
	ret
; IS_RECORD: zero flag when the symbol AX is a record (kind 0Dh).
IS_RECORD:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_RECORD
	mov	ax, ds
	mov	ds, bp
	ret
; IS_TEXT_OR_ALIAS: zero flag when the symbol AX is of kind 1 or 0Eh (a text macro or an alias).
IS_TEXT_OR_ALIAS	label	near
	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_TEXT_MACRO
	je	@@1
	cmp	al, KIND_ALIAS
@@1:	mov	ax, ds
	mov	ds, bp
	ret
; IS_TEXT_MACRO: zero flag when the symbol AX is a text macro (kind 1).
IS_TEXT_MACRO:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_TEXT_MACRO
	mov	ax, ds
	mov	ds, bp
	ret
; IS_RECORD_OR_STRUC: zero flag when the symbol AX is a record (kind 0Dh) or a structure (kind 3).
IS_RECORD_OR_STRUC:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_RECORD
	je	@@1
	cmp	al, KIND_STRUCTURE
@@1:	mov	ax, ds
	mov	ds, bp
	ret
	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_MEMBER
	mov	ax, ds
	mov	ds, bp
	ret
; IS_MACRO_WITH_BODY: zero flag when the symbol AX is a macro whose data has its body (+6 bit 0).
IS_MACRO_WITH_BODY:	mov	bp, ds
	mov	ds, ax
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_MACRO
	mov	ax, ds
	mov	ds, bp
	je	@@1
	ret
@@1:	mov	es, ax
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	call	SYMBOL_DATA
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@2
	xor	al, al
	pop	ax
	ret
@@2:	xor	al, al
	dec	al
	pop	ax
	ret
; MAKE_GLOBAL: the symbol ES declared GLOBAL with the kind BL and type AX, in the current segment.
MAKE_GLOBAL:	mov	byte ptr es:[UNDEF_KIND], bl
	mov	word ptr es:[UNDEF_TYPE], ax
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	mov	word ptr es:[UNDEF_SEGMENT], ax
	or	byte ptr es:[UNDEF_FLAGS], 40h
	ret
; GLOBAL_TYPE: the kind and type a GLOBAL declaration gave the undefined symbol ES (BL =
; UNDEF_KIND, AX = UNDEF_TYPE), BH its segment's size (0 none, 1 16-bit, 2 USE32); the symbol is
; marked used (UNDEF_FLAGS 80h).
GLOBAL_TYPE:	xor	bh, bh
	mov	cx, word ptr es:[UNDEF_SEGMENT]
	jcxz	@@2
	push	es
	mov	es, cx
	inc	bh
	test	byte ptr es:[SEG_ATTR], SEGF_USE32
	je	@@1
	inc	bh
@@1:	pop	es
@@2:	mov	bl, byte ptr es:[UNDEF_KIND]
	mov	ax, word ptr es:[UNDEF_TYPE]
	or	byte ptr es:[UNDEF_FLAGS], 80h
	ret
; CHECK_MACRO_NAME, CHECK_FIELD_NAME, CHECK_RECORD_NAME, CHECK_STRUC_NAME: a name being declared
; must be new or already of that kind: macro (2), record field (0Ah), record (0Dh), structure (3);
; else ERROR_SYMBOL_KIND. A new name that is a reserved word only gets the warning of
; CHECK_RESERVED_WORD. (Segments are kind 5, groups 6.)
CHECK_MACRO_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_MACRO
	jne	@@2
	ret
@@1:	mov	bh, 9
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; NEW_REPEAT_BLOCK: a block for a REPT, IRP, IRPC or % expansion: the source place it starts at.
NEW_REPEAT_BLOCK:	call	ALLOC_SYMBOL_DATA
	mov	es, ax
	mov	ax, word ptr ds:[LINE_SOURCE]
	mov	word ptr es:[DATA_SOURCE], ax
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	word ptr es:[DATA_LINE], ax
	mov	byte ptr es:[DATA_FLAGS], 0
	call	FREE_MACRO_BODY
	or	byte ptr es:[DATA_FLAGS], 1
	ret
; FREE_PARAGRAPH: free the one-paragraph block ES.
FREE_PARAGRAPH:	mov	ax, es
	mov	dx, 1
	call	far ptr FREE_BLOCK
	ret
; DEFINE_MACRO_SYMBOL, DEFINE_RECORD_SYMBOL, DEFINE_STRUC_SYMBOL: make the symbol ES a macro (kind
; 2), a record or a structure, and set ES to its data block for this definition: a new symbol gets
; its first block, the symbol entry's own second paragraph (VALUE_BLOCK_IN_SYMBOL); one
; already defined gets a new block in the first pass or the block of this source place in later
; passes (VALUE_BLOCK_AGAIN). DEFINE_MACRO_SYMBOL then empties that block (FREE_MACRO_BODY:
; a defined block's old body and parameter list freed); DEFINE_MACRO_WITH_BODY,
; DEFINE_WHOLE_RECORD and the _DEFINED entry of structures mark it defined (DATA_FLAGS
; bit 0).
DEFINE_MACRO_SYMBOL:	mov	bx, offset VALUE_BLOCK_AGAIN
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], KIND_MACRO
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@1:	call	bx
	mov	es, ax
	jmp	FREE_MACRO_BODY
; DEFINE_MACRO_WITH_BODY: DEFINE_MACRO_SYMBOL, then its data block marked defined (+6 bit 0).
DEFINE_MACRO_WITH_BODY:	call	DEFINE_MACRO_SYMBOL
	or	byte ptr es:[DATA_FLAGS], 1
	ret
; ADD_MACRO_ARG, ADD_MACRO_LOCAL, ADD_MACRO_NAME: add a dummy argument (or a LOCAL name) to the
; macro ES's list: "Duplicate dummy argument" when it is there.
ADD_MACRO_ARG:	xor	bl, bl
	jmp	short ADD_MACRO_NAME
ADD_MACRO_LOCAL:	mov	bl, 1
ADD_MACRO_NAME:	mov	dx, ax
	mov	di, 0Ah
@@1:	mov	cx, word ptr es:[di]
	jcxz	@@2
	mov	es, cx
	cmp	word ptr es:[MPARAM_SYMBOL], dx
	je	@@3
	mov	di, 0
	jmp	@@1
@@2:	call	ALLOC_SYMBOL_DATA
	mov	word ptr es:[di], ax
	mov	es, ax
	xor	ax, ax
	mov	word ptr es:[MPARAM_TEXT_LENGTH], ax
	mov	word ptr es:[MPARAM_NEXT], ax
	mov	word ptr es:[MPARAM_SYMBOL], dx
	mov	byte ptr es:[MPARAM_LOCAL], bl
	ret
@@3:	mov	di, dx
	mov	cx, E_DUPLICATE_DUMMY_ARGUMENT+ERRF_SYMBOL
	jmp	ERROR_REPORT
; MACRO_STORE_LINE: keep the line at SI (to its carriage return, which is kept) in a new handle
; and append the handle and length to the body list (MAC_BODY, four lines to a block) of the macro
; data block ES; a line whose first non-blank characters are ";;" is left out whole (a ";;" later
; in a line is kept).
MACRO_STORE_LINE:	mov	bx, si
	xor	cx, cx
@@1:	inc	cx
	lodsb
	cmp	al, CR
	je	@@3
	cmp	al, ' '
	jbe	@@1
	cmp	word ptr [si-1], ';;'
	je	@@7
@@2:	inc	cx
	lodsb
	cmp	al, CR
	jne	@@2
@@3:	mov	ax, cx
	push	es
	call	far ptr ALLOC_HANDLE
	mov	dl, cl
	inc	cx
	shr	cx, 1
	mov	si, bx
	rep movsw
	mov	bx, ax
	pop	es
	mov	di, 8
@@4:	mov	cx, word ptr es:[di]
	jcxz	@@5
	mov	es, cx
	cmp	byte ptr es:[MBODY_COUNT], 4
	jne	@@6
	mov	di, 0
	jmp	@@4
@@5:	call	ALLOC_SYMBOL_DATA
	mov	word ptr es:[di], ax
	mov	es, ax
	xor	ax, ax
	mov	word ptr es:[MBODY_NEXT], ax
	mov	byte ptr es:[MBODY_COUNT], al
@@6:	mov	al, byte ptr es:[MBODY_COUNT]
	shl	al, 1
	add	al, byte ptr es:[MBODY_COUNT]
	cbw
	add	ax, 4
	inc	byte ptr es:[MBODY_COUNT]
	mov	di, ax
	mov	word ptr es:[di], bx
	mov	byte ptr es:[di+2], dl
@@7:	ret
; CHECK_STRUC_MEMBER_NAME, DEFINE_STRUC_MEMBER: a structure member's name must be new
; (CHECK_RESERVED_WORD) or a member (kind 4); make the symbol ES a member of type code BL (20h
; added, MEMBER_KIND) and type CX (MEMBER_TYPE) at the location counter (MEMBER_OFFSET). A member
; already defined is checked to be the same ("Symbol already defined elsewhere" when not), unless
; PASSF_MOVED or PASSF_SECOND is set, then its type and offset are stored again.
CHECK_STRUC_MEMBER_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_MEMBER
	jne	@@2
	ret
@@1:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
DEFINE_STRUC_MEMBER:	or	bl, 20h
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	test	byte ptr es:[SYM_KIND], KIND_MASK
	je	@@2
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@3
	cmp	bl, byte ptr es:[MEMBER_KIND]
	jne	@@1
	cmp	cx, word ptr es:[MEMBER_TYPE]
	jne	@@1
	cmp	ax, word ptr es:[MEMBER_OFFSET]
	jne	@@1
	cmp	dx, word ptr es:[MEMBER_OFFSET_HIGH]
	jne	@@1
	ret
@@1:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	mov	di, es
	jmp	ERROR_REPORT
@@2:	or	byte ptr es:[SYM_KIND], KIND_MEMBER
	mov	byte ptr es:[MEMBER_KIND], bl
@@3:	mov	word ptr es:[MEMBER_TYPE], cx
	mov	word ptr es:[MEMBER_OFFSET], ax
	mov	word ptr es:[MEMBER_OFFSET_HIGH], dx
	ret
; STRUC_MEMBER_FIELDS: the member ES's offset DX:AX, kind BL, type CX.
STRUC_MEMBER_FIELDS:	mov	ax, word ptr es:[MEMBER_OFFSET]
	mov	dx, word ptr es:[MEMBER_OFFSET_HIGH]
	mov	bl, byte ptr es:[MEMBER_KIND]
	mov	cx, word ptr es:[MEMBER_TYPE]
	ret
; CHECK_FIELD_NAME: a record field's name must be new (CHECK_RESERVED_WORD) or a field (kind 0Ah);
; else ERROR_SYMBOL_KIND.
CHECK_FIELD_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_RECORD_FIELD
	jne	@@2
	ret
@@1:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; DEFINE_FIELD_SYMBOL: make the symbol ES a record field (kind 0Ah) of the record whose data
; block is AX (FIELD_RECORD), DH bits wide (FIELD_WIDTH), DL the width of the fields before it
; (FIELD_START; its shift is computed by RECORD_FIELD_SHIFT); a field already defined is checked
; to be the same ("Symbol already defined elsewhere" when not), unless PASSF_MOVED or PASSF_SECOND
; is set, then stored again.
DEFINE_FIELD_SYMBOL:	test	byte ptr es:[SYM_KIND], KIND_MASK
	je	@@2
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@3
	cmp	dl, byte ptr es:[FIELD_START]
	jne	@@1
	cmp	dh, byte ptr es:[FIELD_WIDTH]
	jne	@@1
	cmp	ax, word ptr es:[FIELD_RECORD]
	jne	@@1
	ret
@@1:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	mov	di, es
	jmp	ERROR_REPORT
@@2:	or	byte ptr es:[SYM_KIND], KIND_RECORD_FIELD
@@3:	mov	byte ptr es:[FIELD_START], dl
	mov	byte ptr es:[FIELD_WIDTH], dh
	mov	word ptr es:[FIELD_RECORD], ax
	ret
; RECORD_FIELD_SHIFT: DX:AX = the field ES's shift within its record.
RECORD_FIELD_SHIFT:	push	es
	mov	es, word ptr es:[FIELD_RECORD]
	mov	al, byte ptr es:[REC_WIDTH]
	pop	es
	sub	al, byte ptr es:[FIELD_START]
	sub	al, byte ptr es:[FIELD_WIDTH]
	xor	ah, ah
	xor	dx, dx
	ret
; CHECK_RECORD_NAME: a RECORD's name must be new (CHECK_RESERVED_WORD) or a record (kind 0Dh); else
; ERROR_SYMBOL_KIND.
CHECK_RECORD_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_RECORD
	jne	@@2
	ret
@@1:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; DEFINE_RECORD_SYMBOL: make the symbol ES a record (kind 0Dh); ES its data block, its width (+8)
; and +0Ah
; cleared when it is not yet defined.
DEFINE_RECORD_SYMBOL:	mov	bx, offset VALUE_BLOCK_AGAIN
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], KIND_RECORD
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@1:	call	bx
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	jne	@@2
	xor	ax, ax
	mov	word ptr es:[REC_FIELDS], ax
	mov	word ptr es:[REC_WIDTH], ax
@@2:	ret
; DEFINE_WHOLE_RECORD: DEFINE_RECORD_SYMBOL, then its data block marked defined (+6 bit 0).
DEFINE_WHOLE_RECORD:	call	DEFINE_RECORD_SYMBOL
	or	byte ptr es:[DATA_FLAGS], 1
	ret
; SET_RECORD_WIDTH: a record's width AX bits (+8): its type byte, word or doubleword (21h, 22h,
; 23h; +0Ch); with debug information (OPTF_SYMBOLS: /zi, or the undocumented /zz), when
; PASS_FLAGS bits 0-1 are clear, the debug type records of its fields and of the record itself
; (NEW_OBJ_RECORD_FIELD, NEW_OBJ_STRUC_TYPE).
SET_RECORD_WIDTH:	mov	bl, 21h
	cmp	ax, 8
	jbe	@@1
	mov	bl, 22h
	cmp	ax, 10h
	jbe	@@1
	mov	bl, 23h
@@1:	mov	word ptr es:[REC_WIDTH], ax
	mov	byte ptr es:[REC_TYPE], bl
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@2
	ret
@@2:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@3
	mov	cx, word ptr es:[REC_FIELDS]
	push	dx
	push	es
	call	@@4
	call	far ptr NEW_TYPE_INDEXES
	pop	es
	mov	dx, bx
	mov	word ptr es:[REC_DEBUG_TYPE], dx
	mov	bl, byte ptr es:[REC_TYPE]
	pop	ax
	mov	es, ax
	and	bl, 0DFh
	xor	bh, bh
	mov	bl, byte ptr [bx+TYPE_SIZE_TABLE]
	push	si
	mov	si, bx
	push	es
	push	dx
	call	SYMBOL_NAME
	call	far ptr ADDRESS_HANDLE
	xor	di, di
	pop	bp
	push	bp
	call	far ptr NEW_OBJ_STRUC_TYPE
	pop	bx
	pop	es
	call	NOTE_STRUC_DEBUG_NAME
	pop	si
@@3:	ret
@@4:	jcxz	@@3
	mov	es, cx
	mov	cx, word ptr es:[RFNODE_NEXT]
	push	es
	call	@@4
	pop	es
	mov	bl, byte ptr es:[RFNODE_WIDTH]
	and	bl, bl
	je	@@3
	mov	es, word ptr es:[RFNODE_FIELD]
	push	si
	call	SYMBOL_NAME
	call	far ptr ADDRESS_HANDLE
	mov	bp, word ptr ds:[DEBUG_TYPE_INDEXES+6]
	call	far ptr NEW_OBJ_RECORD_FIELD
	pop	si
	ret
; RECORD_DEFAULT_VALUE: DX:AX = a value of the record ES, its fields' values packed together (the
; first field highest): for each field the routine SI is called with DX:AX its default
; (RFNODE_DEFAULT) and returns the value to use in DX:AX, which is cut to the field's width.
RECORD_DEFAULT_VALUE:	call	SYMBOL_DATA
	mov	es, ax
	xor	ax, ax
	xor	dx, dx
	mov	cx, word ptr es:[REC_FIELDS]
@@1:	jcxz	@@4
	mov	es, cx
	xor	di, di
	xor	cx, cx
	mov	bl, byte ptr es:[RFNODE_WIDTH]
	and	bl, bl
	je	@@3
@@2:	shl	ax, 1
	rcl	dx, 1
	stc
	rcl	cx, 1
	rcl	di, 1
	dec	bl
	jne	@@2
@@3:	push	word ptr es:[RFNODE_NEXT]
	push	ax
	push	dx
	push	cx
	push	di
	push	si
	mov	ax, word ptr es:[RFNODE_DEFAULT]
	mov	dx, word ptr es:[RFNODE_DEFAULT+2]
	call	si
	pop	si
	pop	di
	pop	cx
	and	cx, ax
	and	di, dx
	pop	dx
	pop	ax
	or	ax, cx
	or	dx, di
	pop	cx
	jmp	@@1
@@4:	ret
; RECORD_TYPE_INFO: a record's width (AX), type code BL (21h..23h) and debug type index BP, from
; its data block when it is defined (called after IS_RECORD).
RECORD_TYPE_INFO:	call	SYMBOL_DATA
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@1
	mov	ax, word ptr es:[REC_WIDTH]
	mov	bl, byte ptr es:[REC_TYPE]
	mov	bp, word ptr es:[REC_DEBUG_TYPE]
@@1:	ret
; CHECK_STRUC_NAME: a STRUC's name must be new (CHECK_RESERVED_WORD) or a structure (kind 3); else
; ERROR_SYMBOL_KIND.
CHECK_STRUC_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_STRUCTURE
	jne	@@2
	ret
@@1:	mov	bh, 9
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; DEFINE_STRUC_SYMBOL: make the symbol ES a structure (kind 3); ES its data block; when that is
; not yet defined, its default value's data entry (STRUCD_ITEM, +8) and member list
; (STRUCD_MEMBERS, +0Ah) are cleared.
DEFINE_STRUC_SYMBOL:	mov	bx, offset VALUE_BLOCK_AGAIN
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], KIND_STRUCTURE
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@1:	call	bx
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	jne	@@2
	xor	ax, ax
	mov	word ptr es:[STRUCD_MEMBERS], ax
	mov	word ptr es:[STRUCD_ITEM], ax
@@2:	ret
; STRUC_TYPE_ITEM: STRUC: the structure ES defined (DEFINE_STRUC_SYMBOL, ES its data block) and AX
; its data entry (STRUCD_ITEM): made (NEW_DATA_ENTRY, a stand-alone entry with the next debug type
; index) when the data block is not yet defined, which is then marked defined; an existing one has
; its contents freed (FAR_FREE_OBJ_CHILDREN) when PASSF_MOVED or PASSF_SECOND is set, to be made
; again.
STRUC_TYPE_ITEM:	call	DEFINE_STRUC_SYMBOL
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@2
	mov	ax, word ptr es:[STRUCD_ITEM]
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	je	@@1
	push	es
	push	ax
	call	far ptr FAR_FREE_OBJ_CHILDREN
	pop	ax
	pop	es
@@1:	ret
@@2:	push	es
	xor	ax, ax
	call	far ptr NEW_DATA_ENTRY
	pop	es
	mov	word ptr es:[STRUCD_ITEM], ax
	or	byte ptr es:[DATA_FLAGS], 1
	ret
; STRUC_DATA_ITEM: AX = the structure symbol ES's data entry (STRUCD_ITEM, made by
; STRUC_TYPE_ITEM), the item that carries its size (+10h, STRUCTURE_SIZE) and debug type index
; (+14h, STRUCTURE_TYPE); zero flag clear when the structure is defined (DATA_FLAGS bit 0).
STRUC_DATA_ITEM:	call	SYMBOL_DATA
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	mov	ax, word ptr es:[STRUCD_ITEM]
	ret
; ADD_RECORD_FIELD, ADD_STRUC_MEMBER: ADD_RECORD_FIELD appends the field AX (width BL, default
; DI:CX) to the field list (REC_FIELDS) of the record data block ES; ADD_STRUC_MEMBER appends the
; member AX (type code BL, 20h added; type symbol DX; offset the location counter) to the member
; list (STRUCD_MEMBERS) of the structure symbol ES's data block. An entry already in the list is
; checked instead (the field's default; the member's offset, type code and type): "Symbol already
; defined elsewhere" when it differs.
ADD_RECORD_FIELD:	push	cx
	push	di
	mov	dx, ax
	mov	di, 0Ah
@@1:	mov	cx, word ptr es:[di]
	jcxz	@@2
	mov	es, cx
	cmp	word ptr es:[RFNODE_FIELD], dx
	je	@@3
	mov	di, 0
	jmp	@@1
@@2:	call	ALLOC_SYMBOL_DATA
	mov	word ptr es:[di], ax
	mov	es, ax
	xor	ax, ax
	mov	word ptr es:[RFNODE_NEXT], ax
	mov	word ptr es:[RFNODE_FIELD], dx
	mov	byte ptr es:[RFNODE_WIDTH], bl
	pop	word ptr es:[RFNODE_DEFAULT+2]
	pop	word ptr es:[RFNODE_DEFAULT]
	ret
@@3:	pop	di
	pop	cx
	cmp	cx, word ptr es:[RFNODE_DEFAULT]
	jne	@@4
	cmp	di, word ptr es:[RFNODE_DEFAULT+2]
	jne	@@4
	ret
@@4:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
ADD_STRUC_MEMBER:	or	bl, 20h
	push	ax
	push	bx
	push	dx
	call	SYMBOL_DATA
	mov	es, ax
	pop	dx
	pop	bx
	pop	ax
	push	dx
	mov	dx, ax
	mov	di, 0Ah
@@1:	mov	cx, word ptr es:[di]
	jcxz	@@2
	mov	es, cx
	cmp	word ptr es:[SMNODE_MEMBER], dx
	je	@@4
	mov	di, 0
	jmp	@@1
@@2:	call	ALLOC_SYMBOL_DATA
	mov	word ptr es:[di], ax
	mov	es, ax
	xor	ax, ax
	mov	word ptr es:[SMNODE_NEXT], ax
	mov	word ptr es:[SMNODE_MEMBER], dx
	mov	byte ptr es:[SMNODE_KIND], bl
	pop	word ptr es:[SMNODE_TYPE]
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr es:[SMNODE_OFFSET], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr es:[SMNODE_OFFSET+2], ax
	ret
@@4:	mov	di, dx
	pop	dx
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	cmp	ax, word ptr es:[SMNODE_OFFSET]
	jne	@@3
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	cmp	ax, word ptr es:[SMNODE_OFFSET+2]
	jne	@@3
	cmp	bl, byte ptr es:[SMNODE_KIND]
	jne	@@3
	cmp	dx, word ptr es:[SMNODE_TYPE]
	jne	@@3
	ret
@@3:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
; FIND_STRUC_MEMBER: the member AX of the structure symbol ES: zero flag set (nothing else) when
; the structure is not defined; else zero flag clear with BL the member's type code (20h set), CX
; its type symbol and DX:AX its offset; a name not in the member list is "ID not member of
; structure", with BL 20h and DX:AX 0.
FIND_STRUC_MEMBER:	push	ax
	call	SYMBOL_DATA
	pop	di
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@3
	mov	cx, word ptr es:[STRUCD_MEMBERS]
@@1:	jcxz	@@2
	mov	es, cx
	mov	cx, word ptr es:[SMNODE_NEXT]
	cmp	word ptr es:[SMNODE_MEMBER], di
	jne	@@1
	mov	bl, byte ptr es:[SMNODE_KIND]
	mov	cx, word ptr es:[SMNODE_TYPE]
	mov	ax, word ptr es:[SMNODE_OFFSET]
	mov	dx, word ptr es:[SMNODE_OFFSET+2]
	and	di, di
	ret
@@2:	mov	cx, E_NOT_A_MEMBER+ERRF_SYMBOL
	call	ERROR_REPORT
	mov	bl, 20h
	xor	ax, ax
	xor	dx, dx
	and	bl, bl
@@3:	ret
; FOR_EACH_STRUC_MEMBER, FOR_EACH_RECORD_FIELD: the routine SI called for each member of the
; structure ES (with ES the member, DX:AX its offset, BL its type code, CX its type symbol), or
; each field of the record ES (with ES the field, CL its width, CH its shift).
FOR_EACH_STRUC_MEMBER:	call	SYMBOL_DATA
	mov	es, ax
	mov	cx, word ptr es:[STRUCD_MEMBERS]
@@1:	jcxz	@@2
	mov	es, cx
	mov	ax, word ptr es:[SMNODE_OFFSET]
	mov	dx, word ptr es:[SMNODE_OFFSET+2]
	mov	bl, byte ptr es:[SMNODE_KIND]
	mov	cx, word ptr es:[SMNODE_TYPE]
	push	word ptr es:[SMNODE_NEXT]
	mov	es, word ptr es:[SMNODE_MEMBER]
	push	si
	call	si
	pop	si
	pop	cx
	jmp	@@1
@@2:	ret
FOR_EACH_RECORD_FIELD:	call	SYMBOL_DATA
	mov	es, ax
	mov	bl, byte ptr es:[REC_WIDTH]
	mov	cx, word ptr es:[REC_FIELDS]
@@1:	jcxz	@@2
	mov	es, cx
	push	word ptr es:[RFNODE_NEXT]
	mov	es, word ptr es:[RFNODE_FIELD]
	mov	cl, byte ptr es:[FIELD_WIDTH]
	mov	ch, bl
	sub	ch, byte ptr es:[FIELD_START]
	sub	ch, cl
	push	bx
	push	si
	call	si
	pop	si
	pop	bx
	pop	cx
	jmp	@@1
@@2:	ret
; CHECK_FIELD_NAME_KIND: the symbol ES as the name of a label kept per source place (kind 0Fh,
; MLABEL_*; not a record field, those are kind 0Ah): undefined goes to CHECK_RESERVED_WORD, kind 0Fh
; is fine, any other kind is an error (inferred).
CHECK_FIELD_NAME_KIND	label	near
	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	je	@@3
	cmp	bl, KIND_PLACE_LABEL
	jne	@@4
	ret
@@3:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@4:	jmp	ERROR_SYMBOL_KIND
; NEW_RECORD_FIELD: the label ES kept per source place (kind 0Fh; despite the name, not a record
; field) defined here: a new instance block (INST_*) for this place, linked in source order
; (inferred).
NEW_RECORD_FIELD	label	near
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@7
	or	byte ptr es:[SYM_KIND], KIND_PLACE_LABEL
	call	near ptr SYMBOL_POOL_ALLOC
	mov	word ptr es:[MLABEL_FIRST], ax
@@5:	mov	word ptr es:[MLABEL_CURRENT], ax
	mov	es, ax
	mov	word ptr es:[INST_NEXT], 0
	mov	ax, word ptr ds:[SCOPE_START_LINE]
	mov	word ptr es:[INST_LINE], ax
	mov	ax, word ptr ds:[SCOPE_START_SOURCE]
	mov	word ptr es:[INST_SOURCE], ax
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	mov	word ptr es:[INST_SEGMENT], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr es:[INST_OFFSET], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr es:[INST_OFFSET_HIGH], ax
	push	es
	call	CS_ASSUMED_SEGMENT
	pop	es
	je	@@6
	push	bx
	mov	cx, E_CS_UNREACHABLE
	call	ERROR_REPORT
	pop	bx
@@6:	mov	word ptr es:[INST_CS_SEGMENT], ax
	mov	word ptr es:[INST_CS_FRAME], bx
	ret
@@7:	mov	cx, word ptr es:[MLABEL_CURRENT]
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_MOVED+PASSF_SECOND
	jne	@@10
	push	es
	mov	es, cx
	mov	ax, word ptr ds:[SCOPE_START_LINE]
	cmp	ax, word ptr es:[INST_LINE]
	jne	@@8
	mov	ax, word ptr ds:[SCOPE_START_SOURCE]
	cmp	ax, word ptr es:[INST_SOURCE]
	je	@@9
@@8:	call	near ptr SYMBOL_POOL_ALLOC
	mov	word ptr es:[INST_NEXT], ax
	pop	es
	jmp	@@5
@@9:	pop	es
	mov	di, es
	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
@@10:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@13
	push	es
	mov	es, cx
	mov	ax, word ptr ds:[SCOPE_START_LINE]
	mov	dx, word ptr ds:[SCOPE_START_SOURCE]
	mov	cx, word ptr es:[INST_LINE]
	mov	di, word ptr es:[INST_SOURCE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jb	@@15
@@11:	je	@@14
	mov	cx, word ptr es:[INST_NEXT]
	jcxz	@@8
	mov	bx, es
	mov	es, cx
@@12:	mov	ax, word ptr ds:[SCOPE_START_LINE]
	mov	dx, word ptr ds:[SCOPE_START_SOURCE]
	mov	cx, word ptr es:[INST_LINE]
	mov	di, word ptr es:[INST_SOURCE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jae	@@11
	mov	dx, es
	call	near ptr SYMBOL_POOL_ALLOC
	pop	es
	push	ax
	push	bx
	push	dx
	call	@@5
	pop	word ptr es:[INST_NEXT]
	pop	ax
	mov	es, ax
	pop	word ptr es:[INST_NEXT]
@@13:	ret
@@14:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr es:[INST_OFFSET], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr es:[INST_OFFSET_HIGH], ax
	mov	ax, es
	pop	es
	mov	word ptr es:[MLABEL_CURRENT], ax
	ret
@@15:	pop	es
	mov	ax, word ptr es:[MLABEL_FIRST]
	push	es
	mov	es, ax
	mov	ax, word ptr ds:[SCOPE_START_LINE]
	mov	dx, word ptr ds:[SCOPE_START_SOURCE]
	mov	cx, word ptr es:[INST_LINE]
	mov	di, word ptr es:[INST_SOURCE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jae	@@12
	mov	dx, es
	call	near ptr SYMBOL_POOL_ALLOC
	push	ax
	push	dx
	call	@@5
	pop	word ptr es:[INST_NEXT]
	pop	ax
	pop	es
	mov	word ptr es:[MLABEL_FIRST], ax
	ret
; LABEL_DEFINED_HERE: the location of the kind 0Fh label ES in the current scope. In the first
; pass (PASS_FLAGS bits 0-3 clear) zero flag clear when its current instance (MLABEL_CURRENT) was
; not made for the current scope (SCOPE_START_SOURCE, SCOPE_START_LINE). In later passes the
; instance in force at the current source line is looked up (COMPARE_SOURCE_POSITIONS along the
; chain from MLABEL_CURRENT, or from MLABEL_FIRST when the line is not after MLABEL_CURRENT's
; place: the last instance made before the line) and made MLABEL_CURRENT; when the line comes
; before the first instance, the last instance is used and MLABEL_CURRENT is left as it is. With
; zero flag set: SI its segment, DI the segment's group (when it has one; else the segment), DX:AX
; its offset, BL 1 (2 for a USE32 segment), CX and BP its CS assumption and frame.
LABEL_DEFINED_HERE:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_MOVED+PASSF_SECOND
	jne	@@2
	mov	ax, word ptr es:[MLABEL_CURRENT]
	push	es
	mov	es, ax
	mov	ax, word ptr es:[INST_LINE]
	cmp	ax, word ptr ds:[SCOPE_START_LINE]
	jne	@@1
	mov	ax, word ptr es:[INST_SOURCE]
	cmp	ax, word ptr ds:[SCOPE_START_SOURCE]
	je	@@5
@@1:	pop	es
	ret
@@2:	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	dx, word ptr ds:[LINE_SOURCE]
	mov	cx, word ptr es:[MLABEL_CURRENT]
	push	es
	mov	es, cx
	mov	di, word ptr es:[INST_SOURCE]
	mov	cx, word ptr es:[INST_LINE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jb	@@8
	je	@@8
@@3:	mov	cx, word ptr es:[INST_NEXT]
	mov	bx, es
	jcxz	@@4
	mov	es, cx
	mov	di, word ptr es:[INST_SOURCE]
	mov	cx, word ptr es:[INST_LINE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	je	@@4
	jae	@@3
@@4:	pop	es
	mov	word ptr es:[MLABEL_CURRENT], bx
	push	es
	mov	es, bx
@@5:	mov	si, word ptr es:[INST_SEGMENT]
	mov	di, si
	mov	ax, word ptr es:[INST_OFFSET]
	mov	dx, word ptr es:[INST_OFFSET_HIGH]
	push	es
	mov	es, di
	test	byte ptr es:[SEG_ATTR], SEGF_USE32
	mov	bl, 1
	je	@@6
	inc	bl
@@6:	mov	es, di
	cmp	word ptr es:[SEG_GROUP], 0
	je	@@7
	and	di, di
	je	@@7
	xor	di, di
	mov	di, word ptr es:[SEG_GROUP]
@@7:	pop	es
	pop	cx
	mov	cx, word ptr es:[INST_CS_SEGMENT]
	mov	bp, word ptr es:[INST_CS_FRAME]
	ret
@@8:	pop	es
	mov	cx, word ptr es:[MLABEL_FIRST]
	push	es
	mov	es, cx
	mov	di, word ptr es:[INST_SOURCE]
	mov	cx, word ptr es:[INST_LINE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jb	@@9
	jmp	@@3
@@9:	mov	cx, word ptr es:[INST_NEXT]
	jcxz	@@5
	mov	es, cx
	jmp	@@9
; CHECK_LABEL_NAME: a label's name ES must be new (CHECK_RESERVED_WORD, BH 1) or already a label
; of the kind BL (20h added; BH then 0), for kind 2Ah also of the same type AX (LABEL_TYPE; BH
; then 2Ah); zero flag set when it may be defined, else ERROR_SYMBOL_KIND (zero flag clear).
CHECK_LABEL_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@2
	mov	cx, word ptr es:[LABEL_TYPE]
	or	bl, 20h
	cmp	bl, bh
	jne	@@3
	cmp	bl, 2Ah
	jne	@@1
	cmp	ax, cx
	jne	@@3
	ret
@@1:	xor	bh, bh
	ret
@@2:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@3:	jmp	ERROR_SYMBOL_KIND
; DEFINE_COMM_SYMBOL, DEFINE_EXTRN_LABEL: make the symbol ES a communal variable (count DI:CX,
; LABEL_LENGTH) or an EXTRN item's external label, of the kind BL (20h added) and type AX
; (LABEL_TYPE). A new one gets its kind and its object item (NEW_OBJ_COMM or NEW_OBJ_EXTERN, with
; its debug type from DEBUG_TYPE) as its offset, at the current segment or, outside any segment,
; the symbol itself (SET_SYMBOL_LOCATION). One already defined must be at that same segment, else
; ERROR_EXTRN_ALREADY_DEFINED.
DEFINE_COMM_SYMBOL:	mov	word ptr es:[LABEL_LENGTH], cx
	mov	word ptr es:[LABEL_LENGTH_HIGH], di
	mov	word ptr es:[LABEL_TYPE], ax
	or	bl, 20h
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@3
	or	byte ptr es:[SYM_KIND], bl
	push	bx
	push	dx
	push	si
	mov	ax, word ptr es:[LABEL_TYPE]
	call	DEBUG_TYPE
	pop	di
	pop	ax
	pop	cx
	push	es
	mov	si, ax
	mov	cl, byte ptr es:[SYM_NUMBER+1]
	rol	cl, 1
	and	cl, 1
	add	cl, byte ptr es:[SYM_NAME_LENGTH]
	mov	ax, word ptr es:[SYM_NAME_HANDLE]
	push	bx
	mov	bx, word ptr es:[LABEL_LENGTH]
	mov	dx, word ptr es:[LABEL_LENGTH_HIGH]
	pop	bp
	call	far ptr NEW_OBJ_COMM
	pop	es
	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	and	cx, cx
	jne	@@1
	mov	cx, es
@@1:	xor	dx, dx
	push	word ptr es:[LABEL_LENGTH]
	push	word ptr es:[LABEL_LENGTH_HIGH]
	call	SET_SYMBOL_LOCATION
	pop	word ptr es:[LABEL_LENGTH_HIGH]
	pop	word ptr es:[LABEL_LENGTH]
@@2:	ret
@@3:	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	and	cx, cx
	jne	@@4
	mov	cx, es
@@4:	cmp	cx, word ptr es:[LABEL_SEGMENT]
	je	@@2
	jmp	short ERROR_EXTRN_ALREADY_DEFINED
DEFINE_EXTRN_LABEL:	mov	di, word ptr ds:[CURRENT_SEGMENT]
	mov	cx, di
	mov	word ptr es:[LABEL_TYPE], ax
	or	bl, 20h
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@2
	or	byte ptr es:[SYM_KIND], bl
	push	cx
	call	DEBUG_TYPE
	mov	cl, byte ptr es:[SYM_NUMBER+1]
	rol	cl, 1
	and	cl, 1
	add	cl, byte ptr es:[SYM_NAME_LENGTH]
	push	es
	push	si
	mov	ax, word ptr es:[SYM_NAME_HANDLE]
	mov	bp, bx
	call	far ptr NEW_OBJ_EXTERN
	pop	si
	pop	es
	pop	cx
	and	cx, cx
	jne	@@1
	mov	cx, es
@@1:	xor	dx, dx
	jmp	short SET_SYMBOL_LOCATION
@@2:	and	cx, cx
	jne	@@3
	mov	cx, es
@@3:	cmp	cx, word ptr es:[LABEL_SEGMENT]
	jne	@@4
	ret
; ERROR_EXTRN_ALREADY_DEFINED: DEFINE_EXTRN_LABEL's and DEFINE_COMM_SYMBOL's "Symbol already
; defined elsewhere" (error E_SYMBOL_ALREADY_DEFINED, with flags 9000h) for the symbol ES, when it
; was declared in another segment.
ERROR_EXTRN_ALREADY_DEFINED	label	near
@@4:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_WARNING+ERRF_SYMBOL
	mov	di, es
	jmp	ERROR_REPORT
; DEFINE_HERE: give the symbol ES of the kind BL (20h added; set when it is new) and type AX
; (LABEL_TYPE) the current location (CURRENT_SEGMENT, LOCATION_COUNTER) through
; SET_SYMBOL_LOCATION. For a symbol already defined: with PASSF_MOVED the location is just
; set again; otherwise a different location is "Symbol already defined elsewhere", or with
; PASSF_SECOND "Symbol redefined or moved between passes".
DEFINE_HERE:	mov	word ptr es:[LABEL_TYPE], ax
	or	bl, 20h
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	test	byte ptr es:[SYM_KIND], KIND_MASK
	je	@@3
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED
	jne	SET_SYMBOL_LOCATION
	cmp	ax, word ptr es:[LABEL_OFFSET]
	jne	@@1
	cmp	dx, word ptr es:[LABEL_OFFSET_HIGH]
	jne	@@1
	cmp	cx, word ptr es:[LABEL_SEGMENT]
	je	DEFINE_HERE_RET
@@1:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	je	@@2
	mov	cx, E_SYMBOL_MOVED_BETWEEN_PASSES+ERRF_SYMBOL
@@2:	mov	di, es
	jmp	ERROR_REPORT
@@3:	or	byte ptr es:[SYM_KIND], bl
; SET_SYMBOL_LOCATION: the symbol ES defined at segment CX, offset DX:AX, its length
; (LABEL_LENGTH) and size (LABEL_SIZE) set to 1; for a code label (types 7 to 9) the CS assumption
; (CS_ASSUMED_SEGMENT: AX, BX) is stored over the size by SET_SYMBOL_FRAME, through
; ERROR_CS_UNREACHABLE when CS cannot reach the current segment.
SET_SYMBOL_LOCATION:	mov	word ptr es:[LABEL_SEGMENT], cx
	mov	word ptr es:[LABEL_OFFSET], ax
	mov	word ptr es:[LABEL_OFFSET_HIGH], dx
	xor	ax, ax
	mov	word ptr es:[LABEL_LENGTH], 1
	mov	word ptr es:[LABEL_LENGTH_HIGH], ax
	mov	word ptr es:[LABEL_SIZE], 1
	mov	word ptr es:[LABEL_SIZE_HIGH], ax
	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_LABEL_TYPE
	cmp	bl, KIND_REGISTER
	jb	DEFINE_HERE_RET
	cmp	bl, KIND_RECORD_FIELD
	jae	DEFINE_HERE_RET
	push	es
	call	CS_ASSUMED_SEGMENT
	pop	es
	jne	ERROR_CS_UNREACHABLE
; SET_SYMBOL_FRAME: the symbol ES's frame fields (+14h, +16h) := AX, BX.
SET_SYMBOL_FRAME:	mov	word ptr es:[LABEL_CS_SEGMENT], ax
	mov	word ptr es:[LABEL_CS_FRAME], bx
; DEFINE_HERE_RET: return: a jump island placed after DEFINE_HERE.
DEFINE_HERE_RET:	ret
; ERROR_CS_UNREACHABLE: SET_SYMBOL_LOCATION's case of a code label whose segment CS cannot reach:
; "CS unreachable from current segment", then AX, BX stored all the same (SET_SYMBOL_FRAME); for
; an external or communal label (kind bit 10h) no error, and 0, 0 stored.
ERROR_CS_UNREACHABLE:	test	byte ptr es:[SYM_KIND], KIND_LABEL_EXTERNAL
	jne	@@1
	push	bx
	mov	cx, E_CS_UNREACHABLE
	call	ERROR_REPORT
	pop	bx
	jmp	SET_SYMBOL_FRAME
@@1:	xor	ax, ax
	xor	bx, bx
	jmp	SET_SYMBOL_FRAME
; SET_SYMBOL_SIZE_LENGTH: the label ES's size DX:AX (LABEL_SIZE; only for data types, below 7 or
; from 0Ah, since a code label keeps its CS assumption there) and element count DI:CX
; (LABEL_LENGTH).
SET_SYMBOL_SIZE_LENGTH:	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_LABEL_TYPE
	cmp	bl, KIND_REGISTER
	jb	@@1
	cmp	bl, KIND_RECORD_FIELD
	jb	@@2
@@1:	mov	word ptr es:[LABEL_SIZE], ax
	mov	word ptr es:[LABEL_SIZE_HIGH], dx
@@2:	mov	word ptr es:[LABEL_LENGTH], cx
	mov	word ptr es:[LABEL_LENGTH_HIGH], di
	ret
; LABEL_LOCATION: the label ES's location: DX:AX its offset, SI its segment, DI its frame (the
; segment's group, when it has one, in Ideal mode or when MODELF_GIVEN is set; else
; the segment), BL 1 (2 for a USE32 segment). An external or communal label (kind bit 10h): SI the
; symbol itself, offset 0, DI its LABEL_SEGMENT; with no segment (LABEL_SEGMENT the symbol itself)
; BL 0 and carry set, nothing more. Outside Ideal mode BH is its type, and for a code label (types
; 7 to 9) carry clear with CX its CS assumption (LABEL_CS_SEGMENT) and BP that frame; otherwise
; carry set.
LABEL_LOCATION:	test	byte ptr es:[SYM_KIND], KIND_LABEL_EXTERNAL
	jne	@@7
	mov	si, word ptr es:[LABEL_SEGMENT]
	mov	di, si
	mov	ax, word ptr es:[LABEL_OFFSET]
	mov	dx, word ptr es:[LABEL_OFFSET_HIGH]
@@1:	push	es
	mov	bl, 1
	and	di, di
	je	@@2
	mov	es, di
	test	byte ptr es:[SEG_ATTR], SEGF_USE32
	je	@@2
	inc	bl
@@2:	pop	es
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@3
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	@@5
@@3:	push	es
	and	di, di
	je	@@4
	mov	es, di
	cmp	word ptr es:[SEG_GROUP], 0
	je	@@4
	mov	di, word ptr es:[SEG_GROUP]
@@4:	pop	es
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@6
@@5:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_LABEL_TYPE
	cmp	bh, KIND_REGISTER
	jb	@@6
	cmp	bh, KIND_RECORD_FIELD
	jae	@@6
	mov	cx, word ptr es:[LABEL_SIZE]
	mov	bp, word ptr es:[LABEL_SIZE_HIGH]
	clc
	ret
@@6:	stc
	ret
@@7:	mov	si, es
	xor	ax, ax
	xor	dx, dx
	mov	di, word ptr es:[LABEL_SEGMENT]
	cmp	si, di
	jne	@@1
	xor	bl, bl
	jmp	@@6
; SYMBOL_SEGMENT: AX = the segment of the symbol ES.
SYMBOL_SEGMENT:	mov	ax, word ptr es:[LABEL_SEGMENT]
	ret
; CHECK_GROUP_NAME, DEFINE_GROUP_SYMBOL: a GROUP's name must be new or a group (kind 6); make it
; one.
CHECK_GROUP_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_GROUP
	jne	@@2
	ret
@@1:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
DEFINE_GROUP_SYMBOL:	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], KIND_GROUP
	mov	cl, byte ptr es:[SYM_NAME_LENGTH]
	xor	ch, ch
	push	si
	push	es
	les	di, dword ptr es:[SYM_NAME]
	call	far ptr ADDRESS_HANDLE
	call	far ptr NEW_OBJ_GROUP
	pop	es
	pop	si
	mov	word ptr es:[GRP_ITEM], ax
@@1:	ret
; CHECK_SEGMENT_NAME: a SEGMENT's name must be new or a segment (kind 5, or 10h for one only
; named so far); else ERROR_SYMBOL_KIND.
CHECK_SEGMENT_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@2
	cmp	bh, KIND_NEW_SEGMENT
	je	@@1
	cmp	bh, KIND_SEGMENT
	jne	@@3
@@1:	ret
@@2:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@3:	jmp	ERROR_SYMBOL_KIND
; DEFINE_SEGMENT: make or reopen the segment ES with the attributes BL (SEG_ATTR: alignment,
; combine, USE32), class AX (SEG_CLASS) and frame DI (SEG_FRAME; with BL bit 1 the segment it is
; placed in, whose attributes and class it takes). A segment already defined must have the same
; frame and, unless BL bit 1 is set, the same attributes and class, else "Segment attributes
; illegally redefined"; at the line that defined it its location counter starts at 0 again. A new
; one, or one only named in a GROUP (kind 10h), gets its SEGDEF item (NEW_OBJ_SEGMENT, SEG_ITEM),
; is added to its group's item (GROUP_ADD_SEGMENT), keeps its defining line (SEG_DEF_SOURCE,
; SEG_DEF_LINE) and becomes kind 5.
DEFINE_SEGMENT:	test	bl, 2
	je	@@1
	and	di, di
	je	@@1
	push	es
	mov	es, di
	mov	bl, byte ptr es:[SEG_ATTR]
	or	bl, SEGF_VIRTUAL
	mov	ax, word ptr es:[SEG_CLASS]
	pop	es
@@1:	mov	cx, ax
	mov	dl, byte ptr es:[SYM_KIND]
	and	dl, KIND_MASK
	je	@@6
	cmp	dl, KIND_NEW_SEGMENT
	je	@@7
	test	bl, SEGF_VIRTUAL
	jne	@@2
	cmp	bl, byte ptr es:[SEG_ATTR]
	jne	@@3
	cmp	cx, word ptr es:[SEG_CLASS]
	jne	@@3
@@2:	cmp	di, word ptr es:[SEG_FRAME]
	je	@@4
@@3:	mov	cx, E_SEGMENT_REDEFINED
	call	ERROR_REPORT
@@4:	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	dx, word ptr ds:[LINE_SOURCE]
	mov	cx, word ptr es:[SEG_DEF_LINE]
	mov	di, word ptr es:[SEG_DEF_SOURCE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jne	@@5
	xor	ax, ax
	mov	word ptr es:[SEG_LOCATION], ax
	mov	word ptr es:[SEG_LOCATION_HIGH], ax
@@5:	ret
@@6:	mov	word ptr es:[SEG_GROUP], 0
@@7:	mov	byte ptr es:[SEG_ATTR], bl
	mov	word ptr es:[SEG_FRAME], di
	mov	word ptr es:[SEG_CLASS], cx
	xor	ax, ax
	mov	byte ptr es:[SEG_USED], al
	mov	word ptr es:[SEG_LOCATION], ax
	mov	word ptr es:[SEG_LOCATION_HIGH], ax
	push	es
	les	di, dword ptr es:[SYM_NAME]
	call	far ptr ADDRESS_HANDLE
	pop	es
	mov	dl, byte ptr es:[SEG_ATTR]
	mov	bx, word ptr es:[SEG_FRAME]
	test	dl, SEGF_VIRTUAL
	je	@@8
	and	bx, bx
	je	@@8
	push	es
	mov	es, bx
	mov	bx, word ptr es:[SEG_ITEM]
	pop	es
@@8:	mov	dh, byte ptr es:[SYM_NAME_LENGTH]
	push	es
	push	si
	jcxz	@@9
	push	ax
	mov	es, cx
	push	es
	les	di, dword ptr es:[SYM_NAME]
	call	far ptr ADDRESS_HANDLE
	pop	es
	mov	si, ax
	pop	ax
	mov	ch, byte ptr es:[SYM_NAME_LENGTH]
@@9:	mov	cl, dh
	call	far ptr NEW_OBJ_SEGMENT
	pop	si
	pop	es
	mov	word ptr es:[SEG_ITEM], ax
	mov	cx, ax
	mov	ax, word ptr es:[SEG_GROUP]
	and	ax, ax
	je	@@10
	push	es
	push	si
	mov	es, ax
	mov	ax, word ptr es:[GRP_ITEM]
	call	far ptr GROUP_ADD_SEGMENT
	pop	si
	pop	es
@@10:	mov	ax, word ptr ds:[LINE_SOURCE]
	mov	word ptr es:[SEG_DEF_SOURCE], ax
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	word ptr es:[SEG_DEF_LINE], ax
	and	byte ptr es:[SYM_KIND], SYMF_RESERVED+SYMF_PUBLIC
	or	byte ptr es:[SYM_KIND], KIND_SEGMENT
	ret
; ADD_TO_GROUP: add the segment ES to the group AX: "Symbol is not a segment or already part of
; group" when it cannot be.
ADD_TO_GROUP:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@3
	cmp	bh, KIND_NEW_SEGMENT
	je	@@2
	cmp	bh, KIND_SEGMENT
	je	@@2
@@1:	mov	cx, E_NOT_A_SEGMENT_OR_IN_GROUP+ERRF_SYMBOL
	mov	di, es
	jmp	ERROR_REPORT
@@2:	cmp	word ptr es:[SEG_GROUP], 0
	je	@@5
	cmp	ax, word ptr es:[SEG_GROUP]
	jne	@@1
	cmp	bh, 10h
	ret
@@3:	mov	bh, 1
	push	ax
	call	CHECK_RESERVED_WORD
	pop	ax
	jne	@@4
	or	byte ptr es:[SYM_KIND], KIND_LABEL_EXTERNAL
	mov	word ptr es:[SEG_GROUP], ax
@@4:	xor	al, al
	ret
@@5:	mov	word ptr es:[SEG_GROUP], ax
	cmp	bh, 10h
	je	@@6
	mov	cx, word ptr es:[SEG_ITEM]
	push	es
	mov	es, word ptr es:[SEG_GROUP]
	mov	ax, word ptr es:[GRP_ITEM]
	push	si
	call	far ptr GROUP_ADD_SEGMENT
	pop	si
	pop	es
	xor	al, al
	dec	al
@@6:	ret
; SEGMENT_FRAME_SYMBOL: AX = the symbol a segment ES is addressed through: its group when it is in
; one, else itself.
SEGMENT_FRAME_SYMBOL:	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_SEGMENT
	jne	@@1
	mov	ax, word ptr es:[SEG_GROUP]
	and	ax, ax
	je	@@1
	ret
@@1:	mov	ax, es
	ret
; OUTERMOST_SEGMENT: AX = the segment ES, or the segment it lies in (+16h) when it is nested.
OUTERMOST_SEGMENT:	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_SEGMENT
	jne	@@1
	test	byte ptr es:[SEG_ATTR], SEGF_VIRTUAL
	je	@@1
	mov	ax, word ptr es:[SEG_FRAME]
	and	ax, ax
	je	@@1
	mov	es, ax
	jmp	OUTERMOST_SEGMENT
@@1:	mov	ax, es
	ret
; SEGMENT_FRAME: CX = the frame of the segment ES: its group (SEG_GROUP, when it has one) in Ideal
; mode (MODEF_IDEAL) or when MODELF_GIVEN is set, else the segment itself; AX =
; ES.
SEGMENT_FRAME:	mov	ax, es
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_GIVEN
	je	@@2
@@1:	mov	cx, word ptr es:[SEG_GROUP]
	jcxz	@@2
	ret
@@2:	mov	cx, es
	ret
; SEGMENT_FIELDS: the segment ES's group (BX, SEG_GROUP), attributes (CL, SEG_ATTR), frame (AX,
; SEG_FRAME) and class (DI, SEG_CLASS).
SEGMENT_FIELDS:	mov	bx, word ptr es:[SEG_GROUP]
	mov	cl, byte ptr es:[SEG_ATTR]
	mov	ax, word ptr es:[SEG_FRAME]
	mov	di, word ptr es:[SEG_CLASS]
	ret
; SEGMENT_AND_GROUP: AX = the segment ES's SEGDEF object item (SEG_ITEM), CX its group's GRPDEF
; item (GRP_ITEM), or the segment's item again when it has no group.
SEGMENT_AND_GROUP:	mov	ax, word ptr es:[SEG_ITEM]
	mov	cx, word ptr es:[SEG_GROUP]
	jcxz	@@1
	mov	es, cx
	mov	cx, word ptr es:[GRP_ITEM]
	ret
@@1:	mov	cx, ax
	ret
; SEGMENT_SAVE_LOCATION, SEGMENT_LOCATION: a segment symbol's location counter (DX:AX), saved
; while another segment is open, and fetched again.
SEGMENT_SAVE_LOCATION:	mov	word ptr es:[SEG_LOCATION], ax
	mov	word ptr es:[SEG_LOCATION_HIGH], dx
	ret
SEGMENT_LOCATION:	mov	ax, word ptr es:[SEG_LOCATION]
	mov	dx, word ptr es:[SEG_LOCATION_HIGH]
	ret
; CHECK_EXTERN_NAME, CHECK_EQUATE_NAME, CHECK_NUMERIC_EQUATE_NAME, CHECK_ALIAS_NAME,
; CHECK_TEXT_NAME: a name being declared must be new or already of the kind: external (9), numeric
; equate (8 =, 0Ch EQU), alias (0Eh), text macro (1). A new name goes to CHECK_RESERVED_WORD (a
; reserved word only gets a warning), another kind to ERROR_SYMBOL_KIND; zero flag set when the name
; may be declared (CHECK_TEXT_NAME's AL and flag for a register's name: see its own comment). The
; symbol kinds are those of the symbol table's listing (the writers' table at SYMTAB_VALUE_WRITERS).
CHECK_EXTERN_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_EXTERNAL
	jne	@@2
	ret
@@1:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; DEFINE_EXTERN_SYMBOL, DEFINE_NUMERIC_EQUATE, DEFINE_TEXT_SYMBOL: make the symbol ES an external
; (kind 9, its EXTDEF item from NEW_OBJ_EXTERN in EXT_ITEM; nothing when it is one already), a
; numeric EQU of the operand AX, or a text macro (see DEFINE_TEXT_SYMBOL). DEFINE_NUMERIC_EQUATE:
; a new name becomes kind 0Ch with the value in EQU_VALUE (STORE_EQUATE_VALUE); an EQU again must
; have the same value ("Symbol already defined elsewhere") unless PASSF_MOVED or PASSF_SECOND is
; set, and is stored again; EQU of a = equate (kind 8) is that error in Ideal mode, and in MASM mode
; is accepted only with the same value (nothing stored).
DEFINE_EXTERN_SYMBOL:	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], KIND_EXTERNAL
	mov	cl, byte ptr es:[SYM_NUMBER+1]
	rol	cl, 1
	and	cx, 1
	add	cl, byte ptr es:[SYM_NAME_LENGTH]
	push	si
	push	es
	mov	ax, word ptr es:[SYM_NAME_HANDLE]
	xor	bp, bp
	call	far ptr NEW_OBJ_EXTERN
	pop	es
	pop	si
	mov	word ptr es:[EXT_ITEM], ax
@@1:	ret
CHECK_EQUATE_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@2
	cmp	bh, KIND_NUMERIC_EQU
	je	@@1
	cmp	bh, KIND_EQUATE
	jne	@@3
@@1:	ret
@@2:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@3:	jmp	ERROR_SYMBOL_KIND
DEFINE_NUMERIC_EQUATE:	mov	bl, byte ptr es:[SYM_KIND]
	and	bl, KIND_MASK
	je	STORE_EQUATE_VALUE
	cmp	bl, KIND_EQUATE
	jne	@@1
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	ERROR_ALREADY_DEFINED
	push	ax
	call	SYMBOL_DATA
	pop	bx
	push	es
	mov	es, ax
	mov	di, 8
	mov	ax, bx
	call	SAME_VALUE
	pop	es
	jne	ERROR_ALREADY_DEFINED
	ret
@@1:	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@2
	push	es
	push	ax
	mov	di, 0Eh
	call	SAME_VALUE
	pop	ax
	pop	es
	jne	ERROR_ALREADY_DEFINED
@@2:	mov	di, 0Eh
	jmp	STORE_VALUE_INDIRECT
; ERROR_ALREADY_DEFINED: "Symbol already defined elsewhere" (the symbol ES).
ERROR_ALREADY_DEFINED:	mov	di, es
	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
; STORE_EQUATE_VALUE, LOAD_EQUATE_VALUE: a numeric equate's value (+0Eh) stored, or loaded.
STORE_EQUATE_VALUE:	or	byte ptr es:[SYM_KIND], KIND_NUMERIC_EQU
	mov	di, 0Eh
	jmp	STORE_VALUE
LOAD_EQUATE_VALUE:	mov	di, 0Eh
	jmp	LOAD_VALUE
; CHECK_ALIAS_NAME: an alias's name must be new (CHECK_RESERVED_WORD) or an alias (kind 0Eh); else
; ERROR_SYMBOL_KIND.
CHECK_ALIAS_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_ALIAS
	jne	@@2
	ret
@@1:	mov	bh, 5
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; DEFINE_EQU: make the symbol ES an EQU of AX ("Recursive definition not allowed for EQU" when
; it is itself), or check it against an earlier definition.
DEFINE_EQU:	mov	di, es
	cmp	ax, di
	jne	@@1
	mov	cx, E_RECURSIVE_EQU+ERRF_SYMBOL
	jmp	ERROR_REPORT
@@1:	push	ax
	mov	bx, offset VALUE_BLOCK_AGAIN
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@2
	or	byte ptr es:[SYM_KIND], KIND_ALIAS
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@2:	call	bx
	pop	bx
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@3
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@4
	cmp	bx, word ptr es:[ALIAS_SYMBOL]
	je	@@5
	mov	di, es
	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
@@3:	or	byte ptr es:[DATA_FLAGS], 1
@@4:	mov	word ptr es:[ALIAS_SYMBOL], bx
@@5:	ret
; ALIAS_TARGET, TEXT_MACRO_VALUE: an alias's target (AX), and a text macro's text (AX handle, CX
; length), from the symbol's data block.
ALIAS_TARGET:	call	SYMBOL_DATA
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	mov	ax, word ptr es:[ALIAS_SYMBOL]
	ret
; CHECK_TEXT_NAME: a text macro's name must be new or a text macro (kind 1), else ERROR_SYMBOL_KIND;
; for a new
; name AL = FFh when it is a register's name (unless MODEF_IDEAL), else 0.
CHECK_TEXT_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_TEXT_MACRO
	jne	@@3
	ret
@@1:	mov	bh, 3
	call	CHECK_RESERVED_WORD
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
	mov	ax, word ptr es:[SYM_TOKEN]
	call	REGISTER_INDEX
	jb	@@2
	xor	al, al
	dec	al
	ret
@@2:	xor	al, al
	ret
@@3:	jmp	ERROR_SYMBOL_KIND
; STORE_TEXT_MACRO: make the symbol ES a text macro (kind 1, set when it was undefined) of the CX
; characters at BX, in its data block for this source place: when that block is already defined
; and PASSF_MOVED+PASSF_SECOND is clear, a different text is "Symbol already defined elsewhere" and
; the same text changes nothing; when it is defined and 0Ch is set, the old text and tokens are
; freed; then the text is kept in a handle (TEXT_HANDLE, TEXT_LENGTH) and tokenized into TEXT_TOKENS
; (the text ended with a carriage return at BX+CX for the lexer).
STORE_TEXT_MACRO:	mov	word ptr ds:[LINE_SCAN_POS], bx
	add	bx, cx
	mov	byte ptr [bx], CR
	xor	ax, ax
	mov	word ptr ds:[TOKENS_END], ax
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al
	push	cx
	mov	bx, offset VALUE_BLOCK_AGAIN
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], KIND_TEXT_MACRO
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@1:	call	bx
	pop	cx
	mov	di, es
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@7
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@4
	cmp	cx, word ptr es:[TEXT_LENGTH]
	jne	@@3
	jcxz	@@2
	mov	ax, word ptr es:[TEXT_HANDLE]
	push	di
	call	far ptr HANDLE_ADDRESS
	mov	si, word ptr ds:[LINE_SCAN_POS]
	repe cmpsb
	pop	di
	jne	@@3
@@2:	ret
@@3:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
@@4:	push	cx
	mov	dx, word ptr es:[TEXT_LENGTH]
	and	dx, dx
	je	@@5
	mov	ax, word ptr es:[TEXT_HANDLE]
	call	far ptr FREE_HANDLE
@@5:	mov	dx, word ptr es:[TEXT_TOKENS_SIZE]
	and	dx, dx
	je	@@6
	mov	ax, word ptr es:[TEXT_TOKENS]
	call	far ptr FREE_HANDLE
@@6:	pop	cx
@@7:	or	byte ptr es:[DATA_FLAGS], 1
	xor	ax, ax
	mov	word ptr es:[TEXT_TOKENS], ax
	mov	word ptr es:[TEXT_TOKENS_SIZE], ax
	mov	word ptr es:[TEXT_LENGTH], cx
	jcxz	@@8
	mov	ax, cx
	push	es
	call	far ptr ALLOC_HANDLE
	mov	si, word ptr ds:[LINE_SCAN_POS]
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	es
	mov	word ptr es:[TEXT_HANDLE], ax
@@8:	xor	si, si
	mov	byte ptr ds:[LEXER_FLAGS], LEXF_RAW+LEXF_BACKSLASH	; (*1)
@@9:	call	NEXT_TOKEN
	jne	@@10
	add	si, 2
	jmp	@@9
@@10:	mov	byte ptr ds:[LEXER_FLAGS], 0
	mov	ax, si
	mov	word ptr es:[TEXT_TOKENS_SIZE], ax
	mov	cx, ax
	push	es
	call	far ptr ALLOC_HANDLE
	mov	si, TOKEN_TABLE
	shr	cx, 1
	rep movsw
	pop	es
	mov	word ptr es:[TEXT_TOKENS], ax
	ret
; DEFINE_TEXT_SYMBOL: make the symbol ES a text macro (kind 1) of the one token AX (a symbol whose
; name is the text; its handle and length kept at +0Ch, +0Eh). Each first-pass definition gets a
; new data block; when a later pass finds this place's block already defined, a different token is
; "Symbol already defined elsewhere" unless PASSF_MOVED or PASSF_SECOND is set, then the old tokens
; are freed and made again.
DEFINE_TEXT_SYMBOL:	push	ax
	mov	bx, offset VALUE_BLOCK_AGAIN
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], KIND_TEXT_MACRO
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@1:	call	bx
	pop	dx
	mov	di, es
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@5
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@3
	cmp	word ptr es:[TEXT_TOKENS_SIZE], 2
	jne	@@2
	mov	ax, word ptr es:[TEXT_TOKENS]
	push	di
	call	far ptr HANDLE_ADDRESS
	cmp	dx, word ptr es:[di]
	pop	di
	je	@@6
@@2:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
@@3:	push	dx
	mov	dx, word ptr es:[TEXT_TOKENS_SIZE]
	and	dx, dx
	je	@@4
	mov	ax, word ptr es:[TEXT_TOKENS]
	call	far ptr FREE_HANDLE
@@4:	pop	dx
@@5:	or	byte ptr es:[DATA_FLAGS], 1
	mov	ax, 2
	mov	word ptr es:[TEXT_TOKENS_SIZE], ax
	push	es
	call	far ptr ALLOC_HANDLE
	mov	word ptr es:[di], dx
	pop	es
	mov	word ptr es:[TEXT_TOKENS], ax
	push	es
	mov	es, dx
	mov	cl, byte ptr es:[SYM_NAME_LENGTH]
	xor	ch, ch
	les	di, dword ptr es:[SYM_NAME]
	call	far ptr ADDRESS_HANDLE
	pop	es
	mov	word ptr es:[TEXT_HANDLE], ax
	mov	word ptr es:[TEXT_LENGTH], cx
@@6:	ret
; TEXT_MACRO_VALUE: a text macro's text from its data block: AX its handle, CX its length (when it
; is defined).
TEXT_MACRO_VALUE:	call	SYMBOL_DATA
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@1
	mov	ax, word ptr es:[TEXT_HANDLE]
	mov	cx, word ptr es:[TEXT_LENGTH]
@@1:	ret
; CHECK_REGISTER_NAME: a name used as a register must be new (CHECK_RESERVED_WORD) or a register
; (kind 7), else ERROR_SYMBOL_KIND; its reserved-word bit (SYM_KIND 40h) is cleared first, for
; good.
CHECK_REGISTER_NAME:	and	byte ptr es:[SYM_KIND], not SYMF_RESERVED
	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@1
	cmp	bh, KIND_REGISTER
	jne	@@2
	ret
@@1:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@2:	jmp	ERROR_SYMBOL_KIND
; DEFINE_SEGREG_ASSUME: a segment register's assumption stored in its data ("Symbol already
; defined elsewhere" for a clash in a later pass).
DEFINE_SEGREG_ASSUME:	push	ax
	mov	bx, offset VALUE_BLOCK_AGAIN
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@1
	or	byte ptr es:[SYM_KIND], KIND_REGISTER
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@1:	call	bx
	mov	di, es
	mov	es, ax
	pop	ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@3
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@2
	push	es
	push	ax
	push	di
	mov	di, 8
	call	SAME_VALUE
	pop	di
	pop	ax
	pop	es
	je	@@2
	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	call	ERROR_REPORT
@@2:	mov	di, 8
	jmp	STORE_VALUE_INDIRECT
@@3:	or	byte ptr es:[DATA_FLAGS], 1
	mov	di, 8
	jmp	STORE_VALUE
; SYMBOL_CURRENT_VALUE: the value kept in the symbol ES's data block for this place (a = equate's,
; a segment register's assumption): when it is defined, AX a new operand holding it (LOAD_VALUE),
; BL FFh and zero flag clear; else zero flag set (BL unchanged).
SYMBOL_CURRENT_VALUE:	call	SYMBOL_DATA
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@1
	mov	di, 8
	call	LOAD_VALUE
	xor	bl, bl
	dec	bl
@@1:	ret
; CHECK_NUMERIC_EQUATE_NAME: a numeric equate's name must be new (CHECK_RESERVED_WORD) or an equate
; (kind 8 or 0Ch); else
; ERROR_SYMBOL_KIND.
CHECK_NUMERIC_EQUATE_NAME:	mov	bh, byte ptr es:[SYM_KIND]
	and	bh, KIND_MASK
	je	@@2
	cmp	bh, KIND_EQUATE
	je	@@1
	cmp	bh, KIND_NUMERIC_EQU
	jne	@@3
@@1:	ret
@@2:	mov	bh, 1
	jmp	CHECK_RESERVED_WORD
@@3:	jmp	ERROR_SYMBOL_KIND
; DEFINE_EQUALS_VALUE: a = equate's value, the operand AX, stored in its data block for this
; source place (a new name becomes kind 8; when a later pass finds the block already defined and
; PASS_FLAGS bits 2-3 are clear, a different value is "Symbol already defined elsewhere"). = on a
; numeric EQU (kind 0Ch) is that error in Ideal mode, and in MASM mode is accepted only with the
; same value (nothing stored).
DEFINE_EQUALS_VALUE:	push	ax
	mov	al, byte ptr es:[SYM_KIND]
	mov	bx, offset VALUE_BLOCK_AGAIN
	and	al, KIND_MASK
	je	@@2
	cmp	al, KIND_EQUATE
	je	@@3
	pop	bx
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@1
	push	es
	mov	di, 0Eh
	mov	ax, bx
	call	SAME_VALUE
	pop	es
	jne	@@1
	ret
@@1:	mov	di, es
	jmp	short @@4
@@2:	or	byte ptr es:[SYM_KIND], KIND_EQUATE
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL
@@3:	call	bx
	mov	di, es
	mov	es, ax
	pop	ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@6
	test	byte ptr ds:[PASS_FLAGS], PASSF_MOVED+PASSF_SECOND
	jne	@@5
	push	es
	push	ax
	push	di
	mov	di, 8
	call	SAME_VALUE
	pop	di
	pop	ax
	pop	es
	je	@@5
@@4:	mov	cx, E_SYMBOL_ALREADY_DEFINED+ERRF_SYMBOL
	jmp	ERROR_REPORT
@@5:	mov	di, 8
	jmp	STORE_VALUE_INDIRECT
@@6:	or	byte ptr es:[DATA_FLAGS], 1
	mov	di, 8
	jmp	STORE_VALUE
; SYMBOL_OBJ_ITEM: AX = the object item of the symbol ES (not its object file index, which the
; item keeps at OBJ_INDEX, +8): a segment's SEGDEF item (kind 5, SEG_ITEM), a group's GRPDEF item
; (kind 6, GRP_ITEM), for a label or variable (kinds 20h..3Fh) the word at LABEL_OFFSET (an
; external one's EXTDEF item), and for any other kind the word at +0Eh (EXT_ITEM). Used for the
; frame and target of fixups (NOTE_FIXUP_ITEMS) and of END's start address (START_ADDRESS_ITEM),
; and by PASS_RESTORE_STATE for CURRENT_DATA_LIST.
SYMBOL_OBJ_ITEM:	mov	al, byte ptr es:[SYM_KIND]
	test	al, KIND_LABEL
	jne	@@3
	and	al, 1Fh
	cmp	al, KIND_SEGMENT
	jne	@@1
	mov	ax, word ptr es:[SEG_ITEM]
	ret
@@1:	cmp	al, 6
	jne	@@2
	mov	ax, word ptr es:[GRP_ITEM]
	ret
@@2:	mov	ax, word ptr es:[EXT_ITEM]
	ret
@@3:	mov	ax, word ptr es:[LABEL_OFFSET]
	ret
; FREE_MACRO_BODY: empty the macro data block ES: when it is defined (DATA_FLAGS bit 0) its dummy
; argument and LOCAL blocks (MAC_PARAMS) and its body (each line's handle, then the body blocks)
; are freed; then MAC_BODY, MAC_PARAMS and DATA_FLAGS are cleared.
FREE_MACRO_BODY:	test	byte ptr es:[DATA_FLAGS], 1
	je	@@6
	push	es
	mov	cx, word ptr es:[MAC_PARAMS]
@@1:	jcxz	@@2
	mov	es, cx
	mov	ax, cx
	mov	cx, word ptr es:[MPARAM_NEXT]
	mov	dx, 1
	call	far ptr FREE_BLOCK
	jmp	@@1
@@2:	pop	es
	push	es
	mov	cx, word ptr es:[MAC_BODY]
@@3:	jcxz	@@5
	mov	es, cx
	mov	bx, 4
	mov	cl, byte ptr es:[MBODY_COUNT]
	xor	ch, ch
@@4:	mov	ax, word ptr es:[bx]
	mov	dl, byte ptr es:[bx+2]
	xor	dh, dh
	call	far ptr FREE_HANDLE
	add	bx, 3
	loop	@@4
	mov	cx, word ptr es:[MBODY_NEXT]
	mov	ax, es
	mov	dx, 1
	call	far ptr FREE_BLOCK
	jmp	@@3
@@5:	pop	es
@@6:	xor	ax, ax
	mov	word ptr es:[MAC_BODY], ax
	mov	word ptr es:[MAC_PARAMS], ax
	mov	byte ptr es:[DATA_FLAGS], al
	ret
; VALUE_BLOCK_IN_SYMBOL, VALUE_BLOCK_INIT, VALUE_BLOCK_AGAIN, VALUE_BLOCK_NEW, VALUE_BLOCK_ALLOC,
; VALUE_BLOCK_LINK, VALUE_BLOCK_FIND: a symbol's data blocks (macro, structure, record, text
; macro, alias, register, = equate), one per definition, chained in source order (DATA_NEXT); each
; returns AX = the block, also stored in SYM_DATA_BLOCK. VALUE_BLOCK_IN_SYMBOL (for a
; symbol not yet defined): the symbol entry's own second paragraph (ES+1). VALUE_BLOCK_INIT: the
; block AX marked with the current line (DATA_SOURCE, DATA_LINE), its DATA_FLAGS and DATA_NEXT
; cleared. VALUE_BLOCK_AGAIN (for a symbol already defined): in the first pass (PASS_FLAGS
; bits 0-3 clear) a new block linked after the current one, in later passes VALUE_BLOCK_FIND.
; VALUE_BLOCK_NEW, VALUE_BLOCK_ALLOC, VALUE_BLOCK_LINK: a new block (ALLOC_SYMBOL_DATA) linked
; after the block BX. VALUE_BLOCK_FIND: the block made at the current line looked for along the
; chain from SYM_DATA_BLOCK; when there is none a new one is inserted in source order.
VALUE_BLOCK_IN_SYMBOL:	mov	ax, es
	inc	ax
VALUE_BLOCK_INIT:	push	es
	push	ax
	mov	es, ax
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	word ptr es:[DATA_LINE], ax
	mov	ax, word ptr ds:[LINE_SOURCE]
	mov	word ptr es:[DATA_SOURCE], ax
	xor	ax, ax
	mov	byte ptr es:[DATA_FLAGS], al
	mov	word ptr es:[DATA_NEXT], ax
	pop	ax
	pop	es
	mov	word ptr es:[SYM_DATA_BLOCK], ax
	ret
VALUE_BLOCK_AGAIN:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_MOVED+PASSF_SECOND
	jne	VALUE_BLOCK_FIND
	mov	bx, word ptr es:[SYM_DATA_BLOCK]
VALUE_BLOCK_NEW:	push	es
VALUE_BLOCK_ALLOC:	call	ALLOC_SYMBOL_DATA
	mov	es, bx
VALUE_BLOCK_LINK:	mov	word ptr es:[DATA_NEXT], ax
	pop	es
	jmp	VALUE_BLOCK_INIT
VALUE_BLOCK_FIND:	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	dx, word ptr ds:[LINE_SOURCE]
	push	es
	mov	cx, word ptr es:[SYM_DATA_BLOCK]
	jcxz	@@4
	mov	es, cx
@@1:	mov	bx, es
	mov	cx, word ptr es:[DATA_NEXT]
	jcxz	VALUE_BLOCK_ALLOC
	mov	es, cx
	mov	di, word ptr es:[DATA_SOURCE]
	mov	cx, word ptr es:[DATA_LINE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	je	@@3
	jae	@@1
	mov	ax, es
	pop	es
	push	ax
	call	VALUE_BLOCK_NEW
@@2:	pop	cx
	push	es
	mov	es, ax
	mov	word ptr es:[DATA_NEXT], cx
	pop	es
	ret
@@3:	mov	ax, es
	pop	es
	mov	word ptr es:[SYM_DATA_BLOCK], ax
	ret
@@4:	pop	es
	push	es
	mov	cx, es
	inc	cx
	mov	es, cx
	mov	di, word ptr es:[DATA_SOURCE]
	mov	cx, word ptr es:[DATA_LINE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	je	@@3
	jae	@@1
	call	ALLOC_SYMBOL_DATA
	push	si
	xor	si, si
	push	es
	pop	ds
	mov	es, ax
	xor	di, di
	mov	cx, 8
	rep movsw
	push	ss
	pop	ds
	pop	si
	pop	es
	push	ax
	call	VALUE_BLOCK_IN_SYMBOL
	jmp	@@2
; SYMBOL_DATA: AX = the symbol ES's data block for the current line: in the first pass
; SYM_DATA_BLOCK itself; with PASSF_SECOND, SYM_DATA_BLOCK when set, else the last block of
; the chain; in other passes the chain (DATA_NEXT) is followed from SYM_DATA_BLOCK (from the
; symbol's second paragraph ES+1 when it is 0) to the last definition made before the current
; line, which is stored back in SYM_DATA_BLOCK; when SYM_DATA_BLOCK is 0 and the line comes before
; ES+1's definition, the last block of the chain is taken instead (not stored).
SYMBOL_DATA:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY+PASSF_MOVED+PASSF_SECOND
	jne	@@3
	mov	ax, word ptr es:[SYM_DATA_BLOCK]
	ret
@@1:	mov	cx, word ptr es:[SYM_DATA_BLOCK]
	jcxz	@@2
	mov	ax, cx
	ret
@@2:	push	es
	mov	ax, es
	inc	ax
	mov	es, ax
	jmp	short @@7
@@3:	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	jne	@@1
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	dx, word ptr ds:[LINE_SOURCE]
	mov	cx, word ptr es:[SYM_DATA_BLOCK]
	push	es
	jcxz	@@6
	mov	es, cx
@@4:	mov	cx, word ptr es:[DATA_NEXT]
	mov	bx, es
	jcxz	@@5
	mov	es, cx
	mov	di, word ptr es:[DATA_SOURCE]
	mov	cx, word ptr es:[DATA_LINE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	ja	@@4
@@5:	mov	ax, bx
	pop	es
	mov	word ptr es:[SYM_DATA_BLOCK], ax
	ret
@@6:	pop	es
	push	es
	mov	cx, es
	inc	cx
	mov	es, cx
	mov	di, word ptr es:[DATA_SOURCE]
	mov	cx, word ptr es:[DATA_LINE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jae	@@4
@@7:	mov	cx, word ptr es:[DATA_NEXT]
	jcxz	@@8
	mov	es, cx
	jmp	@@7
@@8:	mov	ax, es
	pop	es
	ret
; ALLOC_SYMBOL_DATA: AX = a one-paragraph block for a symbol's data, from a pool of 40h paragraphs.
ALLOC_SYMBOL_DATA:	cmp	word ptr ds:[SYMBOL_DATA_POOL_LEFT], 0
	jne	@@1
	mov	ax, 1
	mov	cx, 40h
	call	far ptr ALLOC_BLOCK
	mov	word ptr ds:[SYMBOL_DATA_POOL_LEFT], cx
	mov	word ptr ds:[SYMBOL_DATA_POOL_NEXT], ax
@@1:	mov	ax, word ptr ds:[SYMBOL_DATA_POOL_NEXT]
	add	word ptr ds:[SYMBOL_DATA_POOL_NEXT], 1
	sub	word ptr ds:[SYMBOL_DATA_POOL_LEFT], 1
	ret
; TOKENS_RESET: no tokens, the line not yet tokenized.
TOKENS_RESET:	xor	ax, ax
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al
	mov	word ptr ds:[TOKENS_END], ax
	ret
; MAKE_NUMBERED_NAME: the name "@" and the number AX in decimal (no leading zeros) built at
; NAME_BUFFER and looked up with FIND_OR_ADD_SYMBOL (DX the symbol, made when new; AX its
; token, SYM_TOKEN): the names of the anonymous @@ labels (ANON_LABEL_COUNTER).
MAKE_NUMBERED_NAME:	mov	di, NAME_BUFFER
	push	ss
	pop	es
	mov	cx, ax
	mov	al, '@'
	stosb
	mov	dx, 2710h
	mov	ah, '0'
	call	@@1
	mov	dx, 3E8h
	call	@@1
	mov	dx, 64h
	call	@@1
	mov	dx, 0Ah
	call	@@1
	mov	dx, 1
	mov	ah, 0FFh
	call	@@1
	mov	cx, di
	mov	bx, NAME_BUFFER
	sub	cx, bx
	jmp	FIND_OR_ADD_SYMBOL
@@1:	mov	al, '0'-1
@@2:	inc	al
	sub	cx, dx
	jae	@@2
	add	cx, dx
	cmp	al, ah
	je	@@3
	stosb
	mov	ah, 0FFh
@@3:	ret
; REST_OF_LINE: the rest of the line as text (blanks before and after left off): BX its start,
; CX its length.
REST_OF_LINE:	push	si
	mov	bx, CHAR_CLASSES
	mov	si, word ptr ds:[LINE_SCAN_POS]
@@1:	mov	al, byte ptr [si]
	xlat
	test	al, 2
	je	@@2
	inc	si
	jmp	@@1
@@2:	test	al, 1
	jne	@@5
	mov	dx, si
@@3:	test	al, 1
	jne	@@6
	mov	cx, si
@@4:	inc	si
	mov	al, byte ptr [si]
	xlat
	test	al, 2
	jne	@@4
	jmp	@@3
@@5:	mov	word ptr ds:[LINE_SCAN_POS], si
	mov	cx, 0
	pop	si
	ret
@@6:	inc	cx
	mov	word ptr ds:[LINE_SCAN_POS], si
	pop	si
	mov	bx, dx
	sub	cx, bx
	xor	al, al
	ret
; COMMENT_DELIMITER: the rest of the line after the blanks, semicolons included: BX its start (on
; COMMENT's first line, the delimiter), CX its length; LINE_SCAN_POS moved to the line's end.
; Called again for each following line while the delimiter is looked for.
COMMENT_DELIMITER:	push	si
	mov	bx, CHAR_CLASSES
	mov	si, word ptr ds:[LINE_SCAN_POS]
@@1:	mov	al, byte ptr [si]
	xlat
	test	al, 2
	je	@@2
	inc	si
	jmp	@@1
@@2:	mov	dx, si
@@3:	test	al, 1
	jne	@@5
@@4:	inc	si
	mov	al, byte ptr [si]
	xlat
	jmp	@@3
@@5:	cmp	byte ptr [si], ';'
	je	@@4
	mov	word ptr ds:[LINE_SCAN_POS], si
	mov	cx, si
	pop	si
	mov	bx, dx
	sub	cx, bx
	ret
; TEXT_ARGUMENT: a text argument after the blanks, zero flag set with BX its start and CX its
; length: <text> (to the next >, a ";" or the line's end; LINE_SCAN_POS moved on past it), a text
; macro's name (its text copied to TEXT_BUFFER; CX 0 when the macro is undefined), or %expr
; (PERCENT_ARGUMENT's text at TEXT_BUFFER); a "\" before it joins the next line (CONTINUE_LINE).
; Anything else: zero flag clear (an undefined name is marked UNDEF_FLAGS 2).
TEXT_ARGUMENT:	push	si
@@1:	mov	bx, CHAR_CLASSES
	mov	si, word ptr ds:[LINE_SCAN_POS]
@@2:	lodsb
	xlat
	test	al, 2
	jne	@@2
	dec	si
	and	al, al
	je	@@4
	mov	dx, si
	cmp	byte ptr [si], '<'
	jne	@@7
	inc	dx
@@3:	inc	si
	mov	al, byte ptr [si]
	cmp	al, '>'
	je	@@5
	xlat
	test	al, 1
	je	@@3
	mov	cx, si
	mov	word ptr ds:[LINE_SCAN_POS], si
	jmp	short @@6
@@4:	push	es
	call	CONTINUE_LINE
	pop	es
	jmp	@@1
@@5:	mov	cx, si
	inc	si
	mov	word ptr ds:[LINE_SCAN_POS], si
@@6:	pop	si
	mov	bx, dx
	sub	cx, bx
	xor	al, al
	ret
@@7:	pop	si
	push	word ptr ds:[LINE_SCAN_POS]
	call	NEXT_TOKEN_RAW
	pop	cx
	push	es
	jne	@@8
	and	ah, ah
	je	@@8
	mov	es, dx
	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	jne	@@12
	or	byte ptr es:[UNDEF_FLAGS], 2
@@8:	pop	es
	mov	word ptr ds:[LINE_SCAN_POS], cx
	mov	word ptr ds:[TOKENS_END], si
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0
	push	si
	mov	si, cx
	mov	bx, CHAR_CLASSES
@@9:	mov	al, byte ptr [si]
	xlat
	test	al, 2
	je	@@10
	inc	si
	jmp	@@9
@@10:	cmp	byte ptr [si], '%'
	jne	@@11
	inc	si
	mov	word ptr ds:[LINE_SCAN_POS], si
	pop	si
	mov	di, TEXT_BUFFER
	push	di
	call	PERCENT_ARGUMENT
	pop	bx
	mov	cx, di
	sub	cx, bx
	xor	al, al
	mov	word ptr ds:[TOKENS_END], si
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al
	ret
@@11:	pop	si
	ret
@@12:	cmp	al, 1
	jne	@@8
	add	si, 2
	call	SYMBOL_DATA
	mov	es, ax
	xor	cx, cx
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@13
	mov	ax, word ptr es:[TEXT_HANDLE]
	mov	cx, word ptr es:[TEXT_LENGTH]
	call	far ptr HANDLE_ADDRESS
	push	ds
	push	si
	push	es
	push	ds
	pop	es
	pop	ds
	mov	si, di
	mov	di, TEXT_BUFFER
	mov	bx, di
	push	cx
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	cx
	pop	si
	pop	ds
	xor	al, al
@@13:	pop	es
	ret
; FILE_NAME_TEXT: a file name in the line: after the blanks, the characters up to a blank, a
; comma, a ";" or the line's end (BX its start, CX its length, LINE_SCAN_POS moved past it); zero
; flag clear (AL FFh) when there are none.
FILE_NAME_TEXT:	push	si
	mov	bx, CHAR_CLASSES
	mov	si, word ptr ds:[LINE_SCAN_POS]
@@1:	mov	al, byte ptr [si]
	xlat
	test	al, 2
	je	@@2
	inc	si
	jmp	@@1
@@2:	mov	dx, si
@@3:	mov	al, byte ptr [si]
	cmp	al, ','
	je	@@4
	xlat
	test	al, 3
	jne	@@4
	inc	si
	jmp	@@3
@@4:	mov	cx, si
	mov	word ptr ds:[LINE_SCAN_POS], si
	pop	si
	mov	bx, dx
	sub	cx, bx
	je	@@5
	xor	al, al
	ret
@@5:	xor	al, al
	dec	al
	ret
; TOKEN_POSITION: CX = where the lexer is in the line (LINE_SCAN_POS).
TOKEN_POSITION:	mov	cx, word ptr ds:[LINE_SCAN_POS]
	ret
; NEXT_TOKEN_RAW_BACKSLASH: NEXT_TOKEN_RAW with the lexer's flag 8 too.
NEXT_TOKEN_RAW_BACKSLASH:	or	byte ptr ds:[LEXER_FLAGS], LEXF_BACKSLASH
; NEXT_TOKEN_RAW, NEXT_TOKEN_REAL: NEXT_TOKEN with the lexer's flags LEXER_FLAGS set for the one
; token (3: no text macro expansion; 4: another mode).
NEXT_TOKEN_RAW:	or	byte ptr ds:[LEXER_FLAGS], LEXF_RAW
; NEXT_TOKEN_DOTTED: NEXT_TOKEN with lexer flag 1 (a token routine PARSE_LANG_MODIFIERS passes in
; DI).
NEXT_TOKEN_DOTTED	equ	$	; equ $, not a label, to keep the @@ scope
	or	byte ptr ds:[LEXER_FLAGS], LEXF_DOTTED_NAME
	call	NEXT_TOKEN
	mov	byte ptr ds:[LEXER_FLAGS], 0
	ret
NEXT_TOKEN_REAL:	mov	byte ptr ds:[LEXER_FLAGS], LEXF_REAL
	call	NEXT_TOKEN
	mov	byte ptr ds:[LEXER_FLAGS], 0
	ret
; DECORATE_PUBLIC_NAME: the public name of the symbol DX re-made from its text in the line at CX
; into a new handle (SYM_NAME_HANDLE), not in PASS_FLAGS bits 0-1 passes and only with
; OPTF_CASE_GLOBALS or MODELF_UNDERSCORE: a leading underscore when MODELF_UNDERSCORE is set
; (SYM_NUMBER+1 bit 7 counts it); the text kept as written when OPTION_FLAGS bits 0-1 are 1 or 2 (or
; 3, with bit 40h set or bit 10h clear), else upper-cased. Skipped for a kind 0Bh symbol and when
; SYM_NAME_HANDLE no longer holds SYM_NAME (done once).
DECORATE_PUBLIC_NAME:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_GLOBALS
	jne	@@2
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_UNDERSCORE
	jne	@@2
@@1:	ret
@@2:	and	dh, dh
	je	@@1
	mov	es, dx
	cmp	byte ptr es:[SYM_KIND], KIND_DIGIT_NAME
	je	@@1
	push	ax
	push	si
	mov	si, cx
	mov	bx, CHAR_CLASSES
@@3:	lodsb
	xlat
	test	al, 2
	jne	@@3
	dec	si
	push	es
	les	di, dword ptr es:[SYM_NAME]
	call	far ptr ADDRESS_HANDLE
	pop	es
	cmp	ax, word ptr es:[SYM_NAME_HANDLE]
	jne	@@10
	mov	bx, es
	mov	al, byte ptr es:[SYM_NAME_LENGTH]
	xor	ah, ah
	mov	cx, ax
	and	byte ptr es:[SYM_NUMBER+1], 7Fh
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_UNDERSCORE
	je	@@4
	inc	al
	or	byte ptr es:[SYM_NUMBER+1], 80h
	call	far ptr ALLOC_HANDLE
	mov	byte ptr es:[di], '_'
	inc	di
	jmp	short @@5
@@4:	call	far ptr ALLOC_HANDLE
@@5:	push	es
	mov	es, bx
	mov	word ptr es:[SYM_NAME_HANDLE], ax
	pop	es
	mov	dx, bx
	mov	ax, word ptr ds:[OPTION_FLAGS]
	and	ax, OPTF_CASE_GLOBALS+OPTF_CASE_ALL
	cmp	ax, OPTF_CASE_GLOBALS+OPTF_CASE_ALL
	je	@@7
	and	ax, ax
	je	@@8
@@6:	rep movsb
	jmp	short @@10
@@7:	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_UNDERSCORE
	jne	@@6
	test	byte ptr ds:[MODEL_AND_LANGUAGE], MODELF_LANGUAGE_GIVEN
	je	@@6
@@8:	mov	bx, CHAR_CLASSES
@@9:	lodsb
	mov	ah, al
	xlat
	and	al, 20h
	sub	ah, al
	mov	al, ah
	stosb
	loop	@@9
@@10:	pop	si
	pop	ax
	ret
; RESTART_LINE: tokenize again from the text at AX (token SI), after a substitution.
RESTART_LINE:	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@1
	mov	word ptr ds:[LINE_SCAN_POS], ax
	mov	word ptr ds:[TOKENS_END], si
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0
@@1:	ret
; START_MACRO_BODY: queue a macro body: bind the call, bind its parameters, substitute, start the
; queued text.
START_MACRO_BODY	label	near
	call	MACRO_CALL_START
	call	BIND_MACRO_PARAMS
	call	SUBSTITUTE_LINE
	call	FREE_PARAM_TEXTS
	call	far ptr START_QUEUED_TEXT
	ret
; EXPAND_PCT_LINE: the % directive's line (DIR_PCT keeps it as the one body line of the block ES;
; AX the MACRO keyword names the source level): an expansion begun (MACRO_CALL_START) with
; SUBST_FIND_ROUTINE PCT_SYMBOL_FIND and SUBST_TEXT_ROUTINE PCT_SYMBOL_TEXT, so SUBSTITUTE_LINE
; replaces each text macro's name by its text (no dummy arguments), and the line queued
; (START_QUEUED_TEXT).
EXPAND_PCT_LINE:	call	MACRO_CALL_START
	mov	word ptr ds:[SUBST_FIND_ROUTINE], offset PCT_SYMBOL_FIND
	mov	word ptr ds:[SUBST_TEXT_ROUTINE], offset PCT_SYMBOL_TEXT
	call	SUBSTITUTE_LINE
	call	far ptr START_QUEUED_TEXT
	ret
; EXPAND_REPT: REPT's body queued again and again, the count in DX:BX.
EXPAND_REPT:	push	bx
	push	dx
	call	MACRO_CALL_START
	pop	dx
	pop	bx
@@1:	mov	ax, bx
	or	ax, dx
	je	@@2
	push	bx
	push	dx
	call	BIND_MACRO_PARAMS
	call	SUBSTITUTE_LINE
	call	FREE_PARAM_TEXTS
	pop	dx
	pop	bx
	sub	bx, 1
	sbb	dx, 0
	jmp	@@1
@@2:	call	far ptr START_QUEUED_TEXT
	ret
; PARSE_IRP, PARSE_IRPC, EXPAND_IRP, EXPAND_IRPC: IRP's and IRPC's list (the dummy argument is
; already added by DIR_IRP, DIR_IRPC), then the body queued once per item (per character for
; IRPC). PARSE_IRP: IRP's list copied to TEXT_BUFFER, its length in MACRO_ARGS_LENGTH: in < >
; (nested; "!" keeps the next character; quoted strings whole), or up to a blank or the line's end;
; LINE_SCAN_POS is moved past it only in the < > form.
PARSE_IRP:	push	si
	push	es
	push	ss
	pop	es
	mov	di, TEXT_BUFFER
	mov	si, word ptr ds:[LINE_SCAN_POS]
	mov	bx, CHAR_CLASSES
@@1:	lodsb
	xlat
	test	al, 2
	jne	@@1
	dec	si
	cmp	byte ptr [si], '<'
	jne	@@11
	mov	dx, si
	inc	dx
	mov	ah, 1
@@2:	inc	si
@@3:	mov	al, byte ptr [si]
	cmp	al, '<'
	je	@@4
	cmp	al, '>'
	je	@@9
	cmp	al, '!'
	je	@@5
	cmp	al, '"'
	je	@@6
	cmp	al, "'"
	je	@@6
	xlat
	test	al, 1
	je	@@2
	mov	cx, si
	mov	word ptr ds:[LINE_SCAN_POS], si
	jmp	short @@10
@@4:	inc	ah
	jmp	@@2
@@5:	inc	si
	mov	al, byte ptr [si]
	cmp	al, CR
	jne	@@2
	jmp	@@3
@@6:	mov	ch, al
	inc	si
@@7:	lodsb
	cmp	al, CR
	je	@@8
	cmp	al, ch
	jne	@@7
	cmp	byte ptr [si], ch
	jne	@@3
	inc	si
	jmp	@@7
@@8:	dec	si
	mov	cx, si
	mov	word ptr ds:[LINE_SCAN_POS], si
	jmp	short @@10
@@9:	dec	ah
	jne	@@2
	mov	cx, si
	inc	si
	mov	word ptr ds:[LINE_SCAN_POS], si
@@10:	mov	bx, dx
	sub	cx, bx
	mov	word ptr ds:[MACRO_ARGS_LENGTH], cx
	mov	si, bx
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	es
	pop	si
	ret
@@11:	inc	si
	xor	cx, cx
@@12:	test	al, 1
	jne	@@13
	mov	al, byte ptr [si-1]
	stosb
	inc	cx
	lodsb
	xlat
	test	al, 2
	je	@@12
@@13:	mov	word ptr ds:[MACRO_ARGS_LENGTH], cx
	pop	es
	pop	si
	ret
; PARSE_IRPC: IRPC's character list (in < >, nested, or up to a blank or the line's end) copied to
; TEXT_BUFFER, its length in MACRO_ARGS_LENGTH; LINE_SCAN_POS is moved past it only in the < > form.
PARSE_IRPC:	push	si
	push	es
	push	ss
	pop	es
	mov	di, TEXT_BUFFER
	mov	si, word ptr ds:[LINE_SCAN_POS]
	mov	bx, CHAR_CLASSES
@@1:	lodsb
	xlat
	test	al, 2
	jne	@@1
	dec	si
	cmp	byte ptr [si], '<'
	jne	@@6
	mov	dx, si
	inc	dx
	mov	ah, 1
@@2:	inc	si
	mov	al, byte ptr [si]
	cmp	al, '<'
	je	@@3
	cmp	al, '>'
	je	@@4
	xlat
	test	al, 1
	je	@@2
	mov	cx, si
	mov	word ptr ds:[LINE_SCAN_POS], si
	jmp	short @@5
@@3:	inc	ah
	jmp	@@2
@@4:	dec	ah
	jne	@@2
	mov	cx, si
	inc	si
	mov	word ptr ds:[LINE_SCAN_POS], si
@@5:	mov	bx, dx
	sub	cx, bx
	mov	word ptr ds:[MACRO_ARGS_LENGTH], cx
	mov	si, bx
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	es
	pop	si
	ret
@@6:	inc	si
	xor	cx, cx
@@7:	test	al, 1
	jne	@@8
	mov	al, byte ptr [si-1]
	stosb
	inc	cx
	lodsb
	xlat
	test	al, 2
	je	@@7
@@8:	mov	word ptr ds:[MACRO_ARGS_LENGTH], cx
	pop	es
	pop	si
	ret
; EXPAND_IRP: IRP's list rebuilt in LINE_BUFFER with each item in < > (a <...> or ! item kept), then
; the
; body substituted and queued for each item, and START_QUEUED_TEXT.
EXPAND_IRP:	call	MACRO_CALL_START
	push	ss
	pop	es
	mov	si, TEXT_BUFFER
	mov	di, LINE_BUFFER
	mov	cx, word ptr ds:[MACRO_ARGS_LENGTH]
	mov	word ptr ds:[LINE_SCAN_POS], di
@@1:	jcxz	@@7
@@2:	lodsb
	cmp	al, ' '
	ja	@@4
	loop	@@2
	jmp	short @@7
@@3:	call	far ptr START_QUEUED_TEXT
	ret
@@4:	dec	si
	cmp	al, '<'
	je	@@6
	cmp	al, '!'
	je	@@6
	mov	al, '<'
	stosb
	call	COPY_ARGUMENT_TEXT
	mov	al, '>'
	stosb
@@5:	jcxz	@@7
	lodsb
	stosb
	dec	cx
	jmp	@@1
@@6:	call	@@10
	jmp	@@5
@@7:	mov	al, CR
	stosb
@@8:	mov	si, word ptr ds:[LINE_SCAN_POS]
	mov	bx, CHAR_CLASSES
@@9:	lodsb
	xlat
	test	al, 2
	jne	@@9
	test	al, 1
	jne	@@3
	dec	si
	call	BIND_MACRO_PARAMS
	call	SUBSTITUTE_LINE
	call	FREE_PARAM_TEXTS
	jmp	@@8
@@10:	jcxz	@@11
	xor	dl, dl
	call	ARG_COPY_TEXT
	jb	@@10
@@11:	ret
; ARG_COPY_TEXT, ARG_COPY_DONE, ARG_COPY_CHAR, ARG_COPY_OPEN, ARG_COPY_CLOSE, ARG_COPY_CLOSED,
; ARG_COPY_QUOTED: an argument's text copied from SI to DI, CX characters at most, DL the depth of
; < > brackets: a comma at depth 0 ends it (not copied); "!" is copied with the character after
; it; "<" goes a level deeper; a ">" that closes the outermost bracket is copied and returns with
; carry set; a quoted string is copied whole. Carry clear at the comma or when CX runs out.
ARG_COPY_TEXT:	and	dl, dl
	jne	@@1
	cmp	byte ptr [si], ','
	je	ARG_COPY_DONE
@@1:	lodsb
	cmp	al, '"'
	je	ARG_COPY_QUOTED
	cmp	al, "'"
	je	ARG_COPY_QUOTED
	cmp	al, '!'
	je	ARG_COPY_CHAR
	cmp	al, '<'
	je	ARG_COPY_OPEN
	cmp	al, '>'
	je	ARG_COPY_CLOSE
; ARG_COPY_LOOP: store the character AL and go on with ARG_COPY_TEXT while CX lasts.
ARG_COPY_LOOP:	stosb
	loop	ARG_COPY_TEXT
ARG_COPY_DONE:	clc
	ret
ARG_COPY_CHAR:	stosb
	dec	cx
	je	ARG_COPY_DONE
	lodsb
	jmp	ARG_COPY_LOOP
ARG_COPY_OPEN:	inc	dl
; ARG_COPY_OPEN_STORE: the rest of ARG_COPY_OPEN (which falls into it; nothing jumps here): on to
; ARG_COPY_LOOP to store the "<".
ARG_COPY_OPEN_STORE:	jmp	ARG_COPY_LOOP
ARG_COPY_CLOSE:	and	dl, dl
	je	ARG_COPY_LOOP
	dec	dl
ARG_COPY_CLOSED:	jne	ARG_COPY_LOOP
	stosb
	dec	cx
	stc
	ret
ARG_COPY_QUOTED:	stosb
	dec	cx
	je	ARG_COPY_DONE
	mov	ah, al
@@1:	lodsb
	cmp	al, ah
	je	@@2
	stosb
	loop	@@1
	clc
	ret
@@2:	stosb
	dec	cx
	je	ARG_COPY_DONE
	cmp	byte ptr [si], al
	jne	ARG_COPY_TEXT
	jmp	@@1
; COPY_ARGUMENT_TEXT: copy an argument's text from SI to DI up to its comma (not copied) or CX
; characters, with one level of < > taken off (a stray > dropped), "!" kept with the character
; after it and quoted strings kept whole.
COPY_ARGUMENT_TEXT:	jcxz	@@4
@@1:	cmp	byte ptr [si], ','
	je	@@4
	lodsb
	cmp	al, '"'
	je	@@7
	cmp	al, "'"
	je	@@7
	cmp	al, '!'
	je	@@5
	cmp	al, '<'
	je	@@6
	cmp	al, '>'
	je	@@3
@@2:	stosb
@@3:	loop	@@1
@@4:	ret
@@5:	stosb
	dec	cx
	je	@@4
	lodsb
	jmp	@@2
@@6:	dec	cx
	jcxz	@@4
	mov	dl, 1
	call	ARG_COPY_TEXT
	jae	COPY_ARGUMENT_TEXT
	dec	di
	jmp	COPY_ARGUMENT_TEXT
@@7:	stosb
	dec	cx
	je	@@4
	mov	ah, al
@@8:	lodsb
	cmp	al, ah
	je	@@9
	stosb
	loop	@@8
	ret
@@9:	stosb
	dec	cx
	je	@@4
	cmp	byte ptr [si], al
	jne	COPY_ARGUMENT_TEXT
	jmp	@@8
; EXPAND_IRPC: IRPC's characters rebuilt in LINE_BUFFER as "!c," items (< and > left out), then the
; body
; substituted and queued for each, and START_QUEUED_TEXT.
EXPAND_IRPC:	call	MACRO_CALL_START
	mov	si, TEXT_BUFFER
	mov	di, LINE_BUFFER
	mov	cx, word ptr ds:[MACRO_ARGS_LENGTH]
	mov	word ptr ds:[LINE_SCAN_POS], di
	mov	bx, CHAR_CLASSES
	jcxz	@@3
@@1:	lodsb
	cmp	al, '<'
	je	@@2
	cmp	al, '>'
	je	@@2
	mov	byte ptr [di], '!'
	mov	byte ptr [di+1], al
	mov	byte ptr [di+2], ','
	add	di, 3
@@2:	loop	@@1
	dec	di
@@3:	mov	byte ptr [di], CR
@@4:	mov	si, word ptr ds:[LINE_SCAN_POS]
	mov	bx, CHAR_CLASSES
@@5:	mov	al, byte ptr [si]
	xlat
	test	al, 2
	je	@@6
	inc	si
	jmp	@@5
@@6:	test	al, 1
	jne	@@7
	call	BIND_MACRO_PARAMS
	call	SUBSTITUTE_LINE
	call	FREE_PARAM_TEXTS
	jmp	@@4
@@7:	call	far ptr START_QUEUED_TEXT
	ret
; MACRO_CALL_ARGS: the macro call's next argument (MACRO_ARGUMENT) copied to TEXT_BUFFER, its length
; in MACRO_ARGS_LENGTH; the blanks and one comma after it are passed over (LINE_SCAN_POS).
MACRO_CALL_ARGS:	mov	di, TEXT_BUFFER
	mov	si, word ptr ds:[LINE_SCAN_POS]
	mov	bx, CHAR_CLASSES
@@1:	lodsb
	xlat
	test	al, 2
	jne	@@1
	dec	si
	call	MACRO_ARGUMENT
	mov	bx, CHAR_CLASSES
@@2:	lodsb
	xlat
	test	al, 2
	jne	@@2
	dec	si
	test	al, 1
	jne	@@3
	cmp	byte ptr [si], ','
	jne	@@3
	inc	si
@@3:	mov	word ptr ds:[LINE_SCAN_POS], si
	sub	di, TEXT_BUFFER
	mov	word ptr ds:[MACRO_ARGS_LENGTH], di
	ret
; MACRO_CALL_START: begin an expansion of the macro, REPT, IRP, IRPC or % block ES
; (CURRENT_MACRO_BLOCK): SUBST_FIND_ROUTINE and SUBST_TEXT_ROUTINE set to the dummy argument
; search (MACRO_ARG_FIND) and text (MACRO_ARG_TEXT), and a source level pushed (PUSH_SOURCE) named
; by the symbol AX (the macro or the keyword).
MACRO_CALL_START:	mov	word ptr ds:[SUBST_FIND_ROUTINE], offset MACRO_ARG_FIND
	mov	word ptr ds:[SUBST_TEXT_ROUTINE], offset MACRO_ARG_TEXT
	mov	word ptr ds:[CURRENT_MACRO_BLOCK], es
	mov	es, ax
	mov	cl, byte ptr es:[SYM_NAME_LENGTH]
	xor	ch, ch
	les	di, dword ptr es:[SYM_NAME]
	call	far ptr PUSH_SOURCE
	ret
; BIND_MACRO_PARAMS, FREE_PARAM_TEXTS: each parameter of the expansion (MAC_PARAMS list) given its
; text (MPARAM_TEXT, MPARAM_TEXT_LENGTH): a dummy argument the call's next argument
; (MACRO_CALL_ARGS), a LOCAL name a unique "??nnnn" (four hex digits; LOCAL_NAME_COUNTER counts
; them; with LOCALS on and the name beginning with the local prefix, that prefix instead of "??");
; and those texts freed again.
BIND_MACRO_PARAMS:	mov	es, word ptr ds:[CURRENT_MACRO_BLOCK]
	mov	cx, word ptr es:[MAC_PARAMS]
@@1:	jcxz	@@4
	mov	es, cx
	cmp	byte ptr es:[MPARAM_LOCAL], 0
	je	@@5
	mov	ax, '??'
	test	word ptr ds:[MODE_FLAGS], MODEF_LOCALS
	je	@@3
	push	es
	mov	es, word ptr es:[MPARAM_SYMBOL]
	cmp	byte ptr es:[SYM_NAME_LENGTH], 1
	jbe	@@2
	les	di, dword ptr es:[SYM_NAME]
	mov	cx, word ptr ds:[LOCAL_PREFIX]
	cmp	cx, word ptr es:[di]
	jne	@@2
	mov	ax, cx
@@2:	pop	es
@@3:	mov	di, TEXT_BUFFER
	mov	word ptr [di], ax
	add	di, 2
	mov	ax, word ptr ds:[LOCAL_NAME_COUNTER]
	call	PUT_HEX_WORD_MACRO
	inc	word ptr ds:[LOCAL_NAME_COUNTER]
	mov	cx, di
	mov	si, TEXT_BUFFER
	sub	cx, si
	jmp	short @@6
@@4:	ret
@@5:	push	es
	call	MACRO_CALL_ARGS
	pop	es
	mov	cx, word ptr ds:[MACRO_ARGS_LENGTH]
	mov	si, TEXT_BUFFER
@@6:	mov	word ptr es:[MPARAM_TEXT_LENGTH], cx
	jcxz	@@7
	mov	ax, cx
	push	es
	call	far ptr ALLOC_HANDLE
	inc	cx
	shr	cx, 1
	rep movsw
	pop	es
	mov	word ptr es:[MPARAM_TEXT], ax
@@7:	mov	cx, word ptr es:[MPARAM_NEXT]
	jmp	@@1
FREE_PARAM_TEXTS:	mov	es, word ptr ds:[CURRENT_MACRO_BLOCK]
	mov	cx, word ptr es:[MAC_PARAMS]
@@1:	jcxz	@@2
	mov	es, cx
	mov	cx, word ptr es:[MPARAM_NEXT]
	mov	dx, word ptr es:[MPARAM_TEXT_LENGTH]
	and	dx, dx
	je	@@1
	mov	ax, word ptr es:[MPARAM_TEXT]
	call	far ptr FREE_HANDLE
	jmp	@@1
@@2:	ret
; SUBSTITUTE_LINE: every line of the expansion's body (CURRENT_MACRO_BLOCK's MAC_BODY) copied to
; TEXT_BUFFER with each name that SUBST_FIND_ROUTINE finds replaced by the text SUBST_TEXT_ROUTINE
; gives (& joins a name to its neighbours; in a quoted string only a name after an & is replaced;
; the text after ";;" is left out), and queued as a source line (QUEUE_TEXT_LINE).
SUBSTITUTE_LINE:	mov	es, word ptr ds:[CURRENT_MACRO_BLOCK]
	mov	cx, word ptr es:[MAC_BODY]
@@1:	jcxz	@@3
	mov	es, cx
	mov	cl, byte ptr es:[MBODY_COUNT]
	xor	ch, ch
	mov	di, 4
@@2:	push	cx
	push	di
	push	es
	mov	ax, word ptr es:[di]
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	si, di
	push	ss
	pop	es
	mov	di, TEXT_BUFFER
	call	@@4
	push	ss
	pop	ds
	mov	bx, TEXT_BUFFER
	call	far ptr QUEUE_TEXT_LINE
	pop	es
	pop	di
	pop	cx
	add	di, 3
	loop	@@2
	mov	cx, word ptr es:[MBODY_NEXT]
	jmp	@@1
@@3:	ret
@@4:	mov	bx, CHAR_CLASSES
@@5:	lodsb
@@6:	stosb
	xlat	byte ptr ss:[bx]
	test	al, 2
	jne	@@5
	dec	di
	test	al, 80h
	jne	@@12
	test	al, 40h
	jne	@@15
	test	al, 10h
	jne	@@9
	test	al, 4
	jne	@@11
	test	al, 1
	jne	@@18
@@7:	inc	di
	jmp	@@5
@@8:	lodsb
	cmp	al, '&'
	jne	@@6
	stosb
	jmp	@@8
@@9:	dec	si
@@10:	lodsb
	cmp	al, '&'
	je	@@6
	stosb
	xlat	byte ptr ss:[bx]
	test	al, 90h
	jne	@@10
	dec	si
	dec	di
	jmp	@@5
@@11:	test	word ptr ss:[MODE_FLAGS], MODEF_IDEAL
	jne	@@7
@@12:	cmp	byte ptr [si-1], '&'
	je	@@8
	dec	si
	push	di
	call	@@24
	pop	ax
	jcxz	@@5
	mov	di, ax
	call	@@27
	jmp	@@5
@@13:	mov	al, CR
@@14:	stosb
	ret
@@15:	dec	si
	lodsb
	stosb
	mov	ah, al
@@16:	lodsb
	cmp	al, CR
	je	@@14
	stosb
	cmp	al, '&'
	je	@@17
	cmp	al, ah
	jne	@@16
	lodsb
	cmp	al, ah
	jne	@@6
	stosb
	jmp	@@16
@@17:	push	ax
	call	@@21
	pop	ax
	jmp	@@16
@@18:	dec	si
	lodsb
	cmp	al, CR
	je	@@14
	stosb
	lodsb
	cmp	al, ';'
	je	@@13
	test	word ptr ss:[MODE_FLAGS], MODEF_IDEAL
	jne	@@19
	jmp	@@6
@@19:	stosb
@@20:	lodsb
	cmp	al, CR
	je	@@14
	stosb
	cmp	al, '&'
	jne	@@20
	call	@@21
	jmp	@@20
@@21:	mov	al, byte ptr [si]
	xlat	byte ptr ss:[bx]
	test	al, 80h
	je	@@23
	push	di
	call	@@24
	pop	dx
	jcxz	@@23
	mov	di, dx
	cmp	di, TEXT_BUFFER
	je	@@22
	cmp	byte ptr es:[di-1], '&'
	jne	@@22
	dec	di
@@22:	call	@@27
	cmp	byte ptr [si], '&'
	jne	@@23
	inc	si
@@23:	ret
@@24:	mov	bp, di
	lodsb
	stosb
@@25:	lodsb
	cmp	al, '&'
	je	@@26
	stosb
	xlat	byte ptr ss:[bx]
	test	al, 90h
	jne	@@25
	dec	di
@@26:	dec	si
	push	ds
	push	si
	push	es
	push	di
	mov	cx, di
	mov	si, bp
	sub	cx, si
	push	ss
	pop	ds
	call	word ptr ds:[SUBST_FIND_ROUTINE]
	pop	di
	pop	es
	pop	si
	pop	ds
	ret
@@27:	push	ds
	push	si
	push	es
	push	di
	push	ss
	pop	ds
	mov	es, cx
	call	word ptr ds:[SUBST_TEXT_ROUTINE]
	push	es
	pop	ds
	mov	si, di
	pop	di
	pop	es
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	pop	si
	pop	ds
	ret
; MACRO_ARG_FIND: MACRO_CALL_START's SUBST_FIND_ROUTINE: the dummy argument search.
MACRO_ARG_FIND	equ	$	; equ $, not a label, to keep the @@ scope
	mov	es, word ptr ds:[CURRENT_MACRO_BLOCK]
	mov	dx, cx
	mov	cx, word ptr es:[MAC_PARAMS]
; SUBST_NEXT_ARG, SUBST_SKIP_ARG, SUBST_COMPARE, SUBST_DONE: the rest of SUBSTITUTE_LINE's dummy
; argument search (SUBST_FIND_ROUTINE MACRO_ARG_FIND, which starts just above): the parameters of
; CURRENT_MACRO_BLOCK (MAC_PARAMS) searched for the name at SI, CX long: the same length, then the
; text compared (exactly with OPTF_CASE_ALL, else upper-cased); CX = the parameter's block, 0
; when none. After SUBST_DONE follow the other substitution routines: PCT_SYMBOL_FIND
; (EXPAND_PCT_LINE's
; search: CX = the name's symbol when it is a text macro, else 0, an undefined one marked
; UNDEF_FLAGS 2), MACRO_ARG_TEXT (a parameter's text, MPARAM_TEXT and MPARAM_TEXT_LENGTH) and
; PCT_SYMBOL_TEXT (a text macro's text, CX 0 when undefined).
SUBST_NEXT_ARG:	jcxz	SUBST_DONE
	mov	es, cx
	push	word ptr es:[MPARAM_NEXT]
	mov	es, word ptr es:[MPARAM_SYMBOL]
	cmp	dl, byte ptr es:[SYM_NAME_LENGTH]
	je	SUBST_COMPARE
SUBST_SKIP_ARG:	pop	cx
	jmp	SUBST_NEXT_ARG
SUBST_COMPARE:	push	cx
	mov	cx, dx
	les	di, dword ptr es:[SYM_NAME]
	push	si
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	je	@@1
	repe cmpsb
	jmp	short @@2
@@1:	lodsb
	mov	ah, al
	xlat
	and	al, 20h
	sub	ah, al
	mov	al, byte ptr es:[di]
	inc	di
	cmp	ah, al
	loope	@@1
@@2:	pop	si
	pop	cx
	jne	SUBST_SKIP_ARG
	pop	ax
SUBST_DONE:	ret
; PCT_SYMBOL_FIND: EXPAND_PCT_LINE's SUBST_FIND_ROUTINE: CX = the name's symbol when it is a text
; macro, else 0.
PCT_SYMBOL_FIND	equ	$	; equ $, not a label, to keep the @@ scope
	mov	bx, si
	call	FIND_OR_ADD_SYMBOL
	mov	bx, CHAR_CLASSES
	mov	es, dx
	xor	cx, cx
	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	jne	@@2
	or	byte ptr es:[UNDEF_FLAGS], 2
	ret
@@2:	cmp	al, 1
	je	@@1
	ret
@@1:	mov	cx, dx
	ret
; MACRO_ARG_TEXT: MACRO_CALL_START's SUBST_TEXT_ROUTINE: a parameter's text.
MACRO_ARG_TEXT	equ	$	; equ $, not a label, to keep the @@ scope
	mov	ax, word ptr es:[MPARAM_TEXT]
	mov	cx, word ptr es:[MPARAM_TEXT_LENGTH]
	call	far ptr HANDLE_ADDRESS
	ret
; PCT_SYMBOL_TEXT: EXPAND_PCT_LINE's SUBST_TEXT_ROUTINE: a text macro's text.
PCT_SYMBOL_TEXT	equ	$	; equ $, not a label, to keep the @@ scope
	push	bx
	call	SYMBOL_DATA
	pop	bx
	mov	es, ax
	test	byte ptr es:[DATA_FLAGS], 1
	je	@@3
	mov	ax, word ptr es:[TEXT_HANDLE]
	mov	cx, word ptr es:[TEXT_LENGTH]
	call	far ptr HANDLE_ADDRESS
	ret
@@3:	xor	cx, cx
	ret
; PUT_HEX_WORD_MACRO: AX in four hex digits (another copy).
PUT_HEX_WORD_MACRO:	push	ax
	mov	al, ah
	call	@@1
	pop	ax
@@1:	mov	ah, al
	mov	cl, 4
	shr	al, cl
	call	@@2
	mov	al, ah
	and	al, 0Fh
@@2:	cmp	al, 0Ah
	jae	@@3
	add	al, '0'
	mov	byte ptr [di], al
	inc	di
	ret
@@3:	add	al, 'A'-10
	mov	byte ptr [di], al
	inc	di
	ret
; MACRO_ARGUMENT: one actual argument of a macro call (<...> nesting, quotes, %expr).
MACRO_ARGUMENT:	call	@@7
	mov	al, byte ptr [si]
	cmp	al, '<'
	jne	@@1
	inc	si
	call	@@2
	mov	al, byte ptr [si]
	cmp	al, '>'
	jne	MACRO_ARGUMENT
	inc	si
	jmp	MACRO_ARGUMENT
@@1:	ret
@@2:	mov	al, byte ptr [si]
	cmp	al, '<'
	je	@@5
	call	@@7
@@3:	mov	al, byte ptr [si]
	cmp	al, CR
	je	@@6
	cmp	al, '>'
	je	@@6
	cmp	al, '!'
	jb	@@4
	cmp	al, ','
	je	@@4
	cmp	al, ';'
	jne	@@2
@@4:	inc	si
	mov	byte ptr [di], al
	inc	di
	jmp	@@3
@@5:	mov	byte ptr [di], al
	inc	si
	inc	di
	call	@@2
	mov	al, byte ptr [si]
	cmp	al, '>'
	jne	@@2
	mov	byte ptr [di], al
	inc	di
	inc	si
	jmp	@@2
@@6:	ret
@@7:	mov	al, byte ptr [si]
	cmp	al, '"'
	je	@@9
	cmp	al, "'"
	je	@@9
	cmp	al, '%'
	je	@@12
	cmp	al, '!'
	je	@@11
	cmp	al, ';'
	je	@@8
	cmp	al, ','
	je	@@8
	cmp	al, '!'
	cmc
	jae	@@8
	cmp	al, '<'
	je	@@8
	cmp	al, '>'
	je	@@8
	mov	byte ptr [di], al
	inc	di
	inc	si
	jmp	@@7
@@8:	ret
@@9:	mov	ah, al
	mov	byte ptr [di], al
	inc	di
	inc	si
@@10:	mov	al, byte ptr [si]
	cmp	al, CR
	je	@@8
	inc	si
	mov	byte ptr [di], al
	inc	di
	cmp	al, ah
	jne	@@10
	mov	al, byte ptr [si]
	cmp	al, ah
	jne	@@7
	inc	si
	mov	byte ptr [di], al
	inc	di
	jmp	@@10
@@11:	inc	si
	mov	al, byte ptr [si]
	cmp	al, CR
	je	@@8
	mov	byte ptr [di], al
	inc	si
	inc	di
	jmp	@@7
@@12:	xor	ax, ax
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al
	mov	word ptr ds:[TOKENS_END], ax
	inc	si
	mov	word ptr ds:[LINE_SCAN_POS], si
	mov	si, ax
	call	PERCENT_ARGUMENT
	mov	si, word ptr ds:[LINE_SCAN_POS]
	ret
; PERCENT_ARGUMENT: the text of a %expr argument (after the %, from LINE_SCAN_POS) written at DI,
; DI moved past it: a text macro's name gives its text (leading blanks dropped when MODEF_NOMASM51
; is set); anything else is evaluated as an expression (PARSE_OPERAND, OPERAND_VALUE) and its value
; written as a number in the current radix (no leading zeros; a 0 before a first digit that is a
; letter); then LINE_SCAN_POS is moved on to the next blank, comma, ";" or the line's end.
PERCENT_ARGUMENT:	push	es
	push	bx
	push	di
	call	NEXT_TOKEN_RAW
	jne	@@5
	and	dh, dh
	je	@@4
	mov	es, dx
	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_TEXT_MACRO
	jne	@@4
	add	si, 2
	call	SYMBOL_DATA
	mov	es, ax
	mov	ax, word ptr es:[TEXT_HANDLE]
	mov	cx, word ptr es:[TEXT_LENGTH]
	call	far ptr HANDLE_ADDRESS
	jcxz	@@7
	test	word ptr ds:[MODE_FLAGS], MODEF_NOMASM51
	je	@@2
@@1:	mov	al, byte ptr es:[di]
	cmp	al, ' '
	ja	@@2
	inc	di
	loop	@@1
	jmp	short @@7
@@2:	pop	bx
@@3:	mov	al, byte ptr es:[di]
	inc	di
	mov	byte ptr [bx], al
	inc	bx
	loop	@@3
	push	bx
	jmp	short @@7
@@4:	call	PARSE_OPERAND
	je	@@6
@@5:	call	NEW_OPERAND
@@6:	call	OPERAND_VALUE
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0
	pop	di
	call	@@10
	push	di
@@7:	call	NEXT_TOKEN
	pop	di
	pop	bx
	pop	es
	push	si
	mov	si, word ptr ds:[LINE_SCAN_POS]
	cmp	al, '!'
	jb	@@9
	dec	si
@@8:	mov	al, byte ptr [si]
	cmp	al, '!'
	jb	@@9
	cmp	al, ','
	je	@@9
	cmp	al, ';'
	je	@@9
	inc	si
	jmp	@@8
@@9:	mov	word ptr ds:[LINE_SCAN_POS], si
	pop	si
	ret
@@10:	mov	bl, byte ptr ds:[RADIX_AND_STACK_FLAGS]
	and	bl, RSF_RADIX
	je	@@13
	inc	bl
	cmp	bl, 2
	je	@@11
	cmp	bl, 8
	je	@@12
	cmp	bl, 0Ah
	je	@@13
	mov	bx, POWERS_OF_16
	jmp	short @@14
@@11:	mov	bx, offset GLOBAL_WAS_USED
	jmp	short @@14
@@12:	mov	bx, POWERS_OF_8
	jmp	short @@14
@@13:	mov	bx, POWERS_OF_TEN
@@14:	xor	dl, dl
@@15:	call	@@16
	add	bx, 4
	cmp	word ptr [bx], 1
	jne	@@15
	cmp	word ptr [bx+2], 0
	jne	@@15
	mov	dh, al
	jmp	short @@18
@@16:	mov	dh, 0FFh
@@17:	inc	dh
	sub	ax, word ptr [bx]
	sbb	cx, word ptr [bx+2]
	jae	@@17
	add	ax, word ptr [bx]
	adc	cx, word ptr [bx+2]
	cmp	dl, dh
	jne	@@18
	ret
@@18:	cmp	dh, 0Ah
	jae	@@19
	mov	dl, 0FFh
	add	dh, '0'
	mov	byte ptr [di], dh
	inc	di
	ret
@@19:	and	dl, dl
	jne	@@20
	mov	byte ptr [di], '0'
	inc	di
@@20:	mov	dl, 0FFh
	add	dh, 'A'-10
	mov	byte ptr [di], dh
	inc	di
	ret
; SET_SOURCE_LINE: copy the line at ES:DI (to its carriage return) into the line buffer.
SET_SOURCE_LINE:	mov	si, LINE_BUFFER
@@1:	mov	al, byte ptr es:[di]
	mov	byte ptr [si], al
	inc	si
	inc	di
	cmp	al, CR
	jne	@@1
	mov	si, LINE_BUFFER
	mov	word ptr ds:[LINE_SCAN_POS], si
	xor	ax, ax
	mov	word ptr ds:[TOKENS_END], ax
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al
	ret
; READ_SOURCE_LINE: the next source line into the line buffer at LINE_BUFFER, and start tokenizing
; it.
READ_SOURCE_LINE:	mov	di, LINE_BUFFER
	mov	cx, 400h
	call	far ptr FAR_READ_SOURCE_LINE
	mov	si, LINE_BUFFER
	mov	word ptr ds:[LINE_SCAN_POS], si
	xor	ax, ax
	mov	word ptr ds:[TOKENS_END], ax
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al
	ret
; a NOP to an even address (inferred: EVEN in Borland's source; here EVEN gives the same byte but
; warns, the segment being byte-aligned)
	db	90h
; SKIP_REST_OF_LINE: pass over the rest of the line, unless it is all tokenized
; (LINE_FULLY_TOKENIZED): from LINE_SCAN_POS to its carriage return or ";", quoted strings skipped
; whole and a "\" joining the next line (CONTINUE_LINE); no tokens are made and LINE_SCAN_POS is
; left as it is.
SKIP_REST_OF_LINE:	cmp	byte ptr ds:[LINE_FULLY_TOKENIZED], 0
	je	@@1
	ret
@@1:	push	si
	mov	si, word ptr ds:[LINE_SCAN_POS]
@@2:	mov	bx, CHAR_CLASSES
@@3:	lodsb
	xlat
	test	al, 1
	jne	@@6
	test	al, 40h
	jne	@@4
	and	al, al
	jne	@@3
	dec	si
	push	si
	call	CONTINUE_LINE
	pop	si
	jmp	@@2
@@4:	mov	ah, byte ptr [si-1]
@@5:	lodsb
	cmp	al, ah
	je	@@7
	cmp	al, CR
	jne	@@5
@@6:	pop	si
	ret
@@7:	cmp	byte ptr [si], ah
	jne	@@3
	inc	si
	jmp	@@5
; CONTINUE_LINE: a "\" at a line's end (in MASM mode): the next line is read onto this one.
CONTINUE_LINE:	mov	di, si
	push	ss
	pop	es
	mov	al, ' '
	stosb
	mov	cx, LINE_SCAN_POS
	sub	cx, di
	push	di
	call	far ptr FAR_READ_CURRENT_LINE
	pop	bx
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@1
	ret
@@1:	call	far ptr LIST_TEXT
	ret
; NEXT_TOKEN: the token at SI of the line's tokens (TOKEN_TABLE, up to TOKENS_END); when
; they are used up and the line is not all tokenized (LINE_FULLY_TOKENIZED) the lexer (LEX_NEXT)
; makes the next one from LINE_SCAN_POS. Zero flag clear at the end of the line, else set with the
; token in AX: for a symbol (DX) its SYM_TOKEN and BL 0; a text macro or alias is expanded
; (TOKEN_TEXT_MACRO, TOKEN_ALIAS) unless LEXF_RAW (2) is set.
NEXT_TOKEN:	cmp	si, word ptr ds:[TOKENS_END]
	jae	@@6
	mov	dx, word ptr [si+TOKEN_TABLE]
	and	dh, dh
	je	@@2
	mov	ds, dx
	mov	al, byte ptr ds:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_TEXT_MACRO
	je	@@4
	cmp	al, KIND_ALIAS
	je	@@5
@@1:	mov	ax, word ptr ds:[SYM_TOKEN]
	push	ss
	pop	ds
	xor	bl, bl
	ret
@@2:	mov	ax, dx
@@3:	ret
@@4:	test	byte ptr ss:[LEXER_FLAGS], LEXF_RAW
	jne	@@1
	push	es
	mov	es, dx
	push	ss
	pop	ds
	jmp	TOKEN_TEXT_MACRO
@@5:	test	byte ptr ss:[LEXER_FLAGS], LEXF_RAW
	jne	@@1
	push	es
	mov	es, dx
	push	ss
	pop	ds
	jmp	TOKEN_ALIAS
@@6:	cmp	byte ptr ds:[LINE_FULLY_TOKENIZED], 0
	jne	@@3
	mov	di, si
	mov	si, word ptr ds:[LINE_SCAN_POS]
; LEX_NEXT: the lexer: the next character of the line (SI) picks its handler from
; LEX_CHAR_HANDLERS, one word per character (blanks and controls come back here).
LEX_NEXT:	lodsb
	xor	ah, ah
	mov	bx, ax
	shl	bx, 1
	jmp	word ptr [bx+LEX_CHAR_HANDLERS]
; LEX_END_OF_LINE: a carriage return or ";" ends the line's tokens.
LEX_END_OF_LINE:	dec	si
	mov	word ptr ds:[LINE_SCAN_POS], si
	mov	si, di
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0FFh
	and	al, al
	ret
; a NOP to an even address (inferred: EVEN in Borland's source; here EVEN gives the same byte but
; warns, the segment being byte-aligned)
	db	90h
; LEX_PUNCTUATION: a punctuation character is a token by itself (stored at TOKEN_TABLE on).
LEX_PUNCTUATION:	mov	dx, ax
	mov	word ptr ds:[LINE_SCAN_POS], si
	mov	si, di
	mov	word ptr [si+TOKEN_TABLE], ax
	add	word ptr ds:[TOKENS_END], 2
	xor	bl, bl
	ret
; LEX_BACKSLASH: a "\" is a punctuation token (LEX_PUNCTUATION) when LEXF_BACKSLASH (8) is set,
; which STORE_TEXT_MACRO does while it tokenizes a text macro's text (LEXF_RAW+LEXF_BACKSLASH at
; STORE_TEXT_MACRO (*1)) and NEXT_TOKEN_RAW_BACKSLASH does for one token (NEXT_TOKEN_RAW_BACKSLASH;
; called by DIR_PCT and the macro body readers in M6); otherwise it continues the line
; (CONTINUE_LINE reads the next line onto this one) and lexing goes on at LEX_NEXT.
LEX_BACKSLASH:	test	byte ptr ds:[LEXER_FLAGS], LEXF_BACKSLASH
	jne	LEX_PUNCTUATION
	dec	si
	push	si
	push	di
	push	es
	call	CONTINUE_LINE
	pop	es
	pop	di
	pop	si
	jmp	LEX_NEXT
; LEX_DOT: a ".". In Ideal mode (MODEF_IDEAL), or when no name character or digit follows,
; the one-character name "." (looked up through LEX_NAME_END). Followed by a digit with reals
; allowed (LEXF_REAL), a real number 0.ddd (LEX_FRACTION). Otherwise ".name" is lexed as one
; name (LEX_NAME), kept when LEXF_DOTTED_NAME is set (NEXT_TOKEN_RAW) or the name or its
; SYM_TOKEN symbol is defined (kind not 0) or the name is declared GLOBAL (UNDEF_FLAGS 40h); else
; its token is taken back and "." is lexed alone, the name after it coming as the next token.
LEX_DOT:	dec	si
	push	es
	mov	bx, CHAR_CLASSES
	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@2
	mov	al, byte ptr [si+1]
	xlat
	test	al, 90h
	je	@@2
	test	al, 10h
	je	@@1
	test	byte ptr ds:[LEXER_FLAGS], LEXF_REAL
	je	@@1
	push	ss
	pop	es
	mov	di, NAME_BUFFER
	mov	cl, 5
	mov	ax, '0'
	stosb
	mov	bp, ax
	mov	al, '.'
	jmp	LEX_FRACTION
@@1:	push	si
	lodsb
	call	LEX_NAME
	pop	di
	test	byte ptr ds:[LEXER_FLAGS], LEXF_DOTTED_NAME
	jne	@@3
	mov	es, dx
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@3
	test	byte ptr es:[UNDEF_FLAGS], 40h
	jne	@@3
	mov	es, ax
	test	byte ptr es:[SYM_KIND], KIND_MASK
	jne	@@3
	mov	si, di
	mov	word ptr ds:[LINE_SCAN_POS], si
	sub	word ptr ds:[TOKENS_END], 2
@@2:	inc	si
	mov	di, NAME_BUFFER
	push	ss
	pop	es
	mov	ax, '.'
	stosb
	mov	bp, ax
	jmp	LEX_NAME_END
@@3:	pop	es
	xor	bl, bl
	ret
; LEX_STRING: a quoted string, to NAME_BUFFER, hashed as it is copied.
LEX_STRING:	push	es
	push	ss
	pop	es
	mov	di, NAME_BUFFER
	xor	bp, bp
	stosb
	mov	cl, 5
	mov	ch, al
@@1:	lodsb
	cmp	al, CR
	je	@@2
	stosb
	cbw
	rol	bp, cl
	xor	bp, ax
	cmp	al, ch
	jne	@@1
	lodsb
	cmp	al, ch
	jne	@@2
	stosb
	jmp	@@1
@@2:	dec	si
	jmp	short LEX_LOOKUP
; LEX_NUMBER: a number (with a fraction or exponent, a real), to NAME_BUFFER.
LEX_NUMBER:	push	es
	push	ss
	pop	es
	mov	bx, CHAR_CLASSES
	mov	di, NAME_BUFFER
	xor	bp, bp
	mov	cl, 5
	call	LEX_DIGITS
	cmp	al, '.'
	je	LEX_FRACTION
	test	byte ptr ds:[LEXER_FLAGS], LEXF_REAL
	je	@@1
	cmp	al, 'E'
	je	@@2
	cmp	al, 'e'
	je	@@2
@@1:	call	LEX_NAME_CHARS
	jmp	short LEX_LOOKUP
@@2:	mov	al, '.'
	stosb
	rol	bp, cl
	add	bp, 2Eh
	call	LEX_EXPONENT
@@3:	lodsb
	xlat
	test	al, 2
	jne	@@3
	dec	si
	test	al, 1
	jne	LEX_LOOKUP
	cmp	byte ptr [si], ','
	je	LEX_LOOKUP
	and	byte ptr ds:[LEXER_FLAGS], not LEXF_REAL
	mov	si, word ptr ds:[TOKENS_END]
	pop	es
	jmp	NEXT_TOKEN
; LEX_FRACTION: the digits after a number's ".", then its exponent.
LEX_FRACTION:	inc	si
	call	LEX_DIGITS
	call	LEX_EXPONENT
; LEX_LOOKUP: the number or quoted string at NAME_BUFFER (up to DI, cut at 255 bytes; its hash in
; BP) looked up in the symbol hash table; when it is not there, a new symbol of kind 0Bh is made for
; it (fatal error 0Bh when the table is full); on to HASH_TOKEN_DONE with DX the symbol.
LEX_LOOKUP:	mov	word ptr ds:[LINE_SCAN_POS], si
	cmp	di, NAME_BUFFER+0FFh
	jae	@@3
@@1:	mov	si, NAME_BUFFER
	shl	bp, 1
@@2:	mov	es, word ptr ds:[HASH_TABLE_SEG]
	and	bp, word ptr ds:[HASH_SLOT_MASK]
	mov	cx, word ptr es:[bp]
	jcxz	@@6
	push	cx
	mov	es, cx
	mov	cx, di
	sub	cx, si
	cmp	cl, byte ptr es:[SYM_NAME_LENGTH]
	jne	@@5
	cmp	word ptr es:[SYM_SCOPE], 0
	jne	@@5
	mov	ax, si
	mov	bx, di
	les	di, dword ptr es:[SYM_NAME]
	push	cx
	shr	cx, 1
	repe cmpsw
	pop	cx
	jne	@@4
	and	cx, 1
	repe cmpsb
	jne	@@4
	pop	ax
	mov	dx, ax
	jmp	HASH_TOKEN_DONE
@@3:	mov	di, NAME_BUFFER+0FFh
	jmp	@@1
@@4:	mov	si, ax
	mov	di, bx
@@5:	pop	cx
	add	bp, 16h
	jmp	@@2
@@6:	cmp	word ptr ds:[SYMBOL_POOL_LEFT], 0
	jne	@@7
	mov	ax, 2
	mov	cx, 200h
	call	far ptr ALLOC_BLOCK
	mov	word ptr ds:[SYMBOL_POOL_LEFT], cx
	mov	word ptr ds:[SYMBOL_POOL_NEXT], ax
@@7:	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]
	add	word ptr ds:[SYMBOL_POOL_NEXT], 2
	sub	word ptr ds:[SYMBOL_POOL_LEFT], 2
	mov	word ptr es:[bp], ax
	mov	es, ax
	push	es
	xor	ax, ax
	mov	byte ptr es:[SYM_KIND], KIND_DIGIT_NAME
	mov	word ptr es:[SYM_SCOPE], ax
	mov	word ptr es:[SYM_NUMBER], ax
	mov	cx, di
	sub	cx, si
	mov	ax, cx
	mov	byte ptr es:[SYM_NAME_LENGTH], al
	call	far ptr ALLOC_HANDLE
	mov	dx, di
	inc	cx
	shr	cx, 1
	rep movsw
	mov	cx, es
	pop	es
	mov	word ptr es:[SYM_NAME_HANDLE], ax
	mov	word ptr es:[SYM_NAME], dx
	mov	word ptr es:[SYM_NAME_SEG], cx
	dec	word ptr ds:[HASH_SLOTS_LEFT]
	je	@@8
	mov	ax, es
	mov	dx, ax
	mov	word ptr es:[SYM_TOKEN], ax
	jmp	HASH_TOKEN_DONE
@@8:	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Bh
	stc
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
; LEX_NAME_CHARS: copy a name's characters (upper case, by the character classes at CHAR_CLASSES),
; hashing them.
LEX_NAME_CHARS:	lodsb
	mov	ah, al
	xlat
	test	al, 90h
	je	@@1
	and	al, 20h
	xchg	al, ah
	sub	al, ah
	cbw
	stosb
	rol	bp, cl
	xor	bp, ax
	jmp	LEX_NAME_CHARS
@@1:	dec	si
	ret
; LEX_EXPONENT: an exponent ("E", a sign, digits) after a real number.
LEX_EXPONENT:	lodsb
	cmp	al, 'E'
	je	@@1
	cmp	al, 'e'
	je	@@1
	dec	si
	ret
@@1:	mov	al, 'E'
	stosb
	lodsb
	cmp	al, '-'
	je	LEX_DIGITS
	cmp	al, '+'
	je	LEX_DIGITS
; LEX_DIGITS_NEXT, LEX_DIGITS: copy and hash digits while they last.
LEX_DIGITS_NEXT:	mov	ah, al
	xlat
	test	al, 10h
	xchg	al, ah
	je	LEX_BACK_ONE
LEX_DIGITS:	stosb
	cbw
	rol	bp, cl
	xor	bp, ax
	lodsb
	jmp	LEX_DIGITS_NEXT
; LEX_BACK_ONE: step SI back over the character just read (the end of a number's digits).
LEX_BACK_ONE:	dec	si
	ret
; LEX_LETTER_A, LEX_LETTER_B, LEX_LETTER_C, LEX_LETTER_D, LEX_LETTER_E, LEX_LETTER_J,
; LEX_LETTER_M, LEX_LETTER_P, LEX_LETTER_S: fast paths for the names that begin with these letters
; most often: registers (AL, AX, CX, CS, DS, ...) and MOV, JMP, CMP, PUSH, POP; each goes to
; LEX_REGISTER with its symbol, or to LEX_NAME for any other name. LEX_LETTER_x is the lower case
; letter's entry in LEX_CHAR_HANDLERS: with OPTF_CASE_ALL (2) set it goes to LEX_NAME; the
; upper case letter enters at LEX_UPPER_x, past that test.
LEX_LETTER_A:	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@6
; LEX_UPPER_A: the lexer's fast path for a name that begins with "A": AX, AL, AH, ADD.
LEX_UPPER_A	label	near
	mov	cx, si
	lodsb
	cmp	al, 'X'
	je	@@3
	cmp	al, 'L'
	je	@@4
	cmp	al, 'H'
	je	@@5
	cmp	al, 'D'
	je	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@7
	cmp	al, 'x'
	je	@@3
	cmp	al, 'l'
	je	@@4
	cmp	al, 'h'
	je	@@5
	cmp	al, 'd'
	jne	@@7
@@1:	lodsb
	cmp	al, 'D'
	je	@@2
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@7
	cmp	al, 'd'
	jne	@@7
@@2:	mov	dx, word ptr ds:[SYMBOL_ADD]	; "ADD"
	jmp	LEX_REGISTER
@@3:	mov	dx, word ptr ds:[REG_AX]	; "AX"
	jmp	LEX_REGISTER
@@4:	mov	dx, word ptr ds:[REGISTER_SYMBOLS]	; "AL"
	jmp	LEX_REGISTER
@@5:	mov	dx, word ptr ds:[REG_AH]	; "AH"
	jmp	LEX_REGISTER
@@6:	jmp	LEX_NAME
@@7:	jmp	LEX_NOT_FAST
LEX_LETTER_B	label	near
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@6
; LEX_UPPER_B: the lexer's fast path for a name that begins with "B": BX, BP, BL, BH.
LEX_UPPER_B	label	near
	mov	cx, si
	lodsb
	cmp	al, 'X'
	je	LEX_BX
	cmp	al, 'P'
	je	LEX_BP
	cmp	al, 'L'
	je	LEX_BL
	cmp	al, 'H'
	je	LEX_BH
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@7
	cmp	al, 'x'
	je	LEX_BX
	cmp	al, 'p'
	je	LEX_BP
	cmp	al, 'l'
	je	LEX_BL
	cmp	al, 'h'
	jne	@@7
; LEX_BH: the lexer's fast path for BH.
LEX_BH:	mov	dx, word ptr ds:[REG_BH]	; "BH"
	jmp	LEX_REGISTER
; LEX_BL, LEX_BP, LEX_BX: the lexer's fast paths for BL, BP and BX.
LEX_BL:	mov	dx, word ptr ds:[REG_BL]	; "BL"
	jmp	LEX_REGISTER
LEX_BP:	mov	dx, word ptr ds:[REG_BP]	; "BP"
	jmp	LEX_REGISTER
LEX_BX:	mov	dx, word ptr ds:[REG_BX]	; "BX"
	jmp	LEX_REGISTER
; LEX_CMP: the lexer's fast path for CMP, after "CM".
LEX_CMP:	lodsb
	cmp	al, 'P'
	je	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST
	cmp	al, 'p'
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST
@@1:	mov	dx, word ptr ds:[SYMBOL_CMP]	; "CMP"
	jmp	LEX_REGISTER
; LEX_LETTER_C: the lexer's entry for "c": LEX_NAME when case matters (OPTF_CASE_ALL), else
; LEX_UPPER_C.
LEX_LETTER_C:	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@4
; LEX_UPPER_C: the lexer's fast path for a name that begins with "C": CX, CL, CH, CS, CMP, CALL.
LEX_UPPER_C	label	near
	mov	cx, si
	lodsb
	cmp	al, 'X'
	je	LEX_CX
	cmp	al, 'L'
	je	LEX_CL
	cmp	al, 'H'
	je	LEX_CH
	cmp	al, 'M'
	je	LEX_CMP
	cmp	al, 'S'
	je	LEX_CS
	cmp	al, 'A'
	je	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST
	cmp	al, 'x'
	je	LEX_CX
	cmp	al, 'l'
	je	LEX_CL
	cmp	al, 'h'
	je	LEX_CH
	cmp	al, 'm'
	je	LEX_CMP
	cmp	al, 's'
	je	LEX_CS
	cmp	al, 'a'
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST
@@1:	lodsb
	cmp	al, 'L'
	je	@@2
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST
	cmp	al, 'l'
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST
@@2:	lodsb
	cmp	al, 'L'
	je	@@3
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST
	cmp	al, 'l'
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST
@@3:	mov	dx, word ptr ds:[SYMBOL_CALL]	; "CALL"
	jmp	LEX_REGISTER
@@4:	jmp	LEX_NAME
; LEX_LETTER_C_TO_LEX_NOT_FAST: go on at LEX_NOT_FAST: a jump island placed after LEX_LETTER_C.
LEX_LETTER_C_TO_LEX_NOT_FAST:	jmp	LEX_NOT_FAST
; LEX_CS: the lexer's fast path for CS.
LEX_CS:	mov	dx, word ptr ds:[REG_CS]	; "CS"
	jmp	LEX_REGISTER
; LEX_CX: the lexer's fast path for CX.
LEX_CX:	mov	dx, word ptr ds:[REG_CX]	; "CX"
	jmp	LEX_REGISTER
; LEX_CL: the lexer's fast path for CL.
LEX_CL:	mov	dx, word ptr ds:[REG_CL]	; "CL"
	jmp	LEX_REGISTER
; LEX_CH: the lexer's fast path for CH.
LEX_CH:	mov	dx, word ptr ds:[REG_CH]	; "CH"
	jmp	LEX_REGISTER
; LEX_CH_TO_LEX_NAME: go on at LEX_NAME: a jump island placed after LEX_CH.
LEX_CH_TO_LEX_NAME:	jmp	LEX_NAME
; LEX_LETTER_D: the lexer's entry for "d": LEX_NAME when case matters (OPTF_CASE_ALL), else
; LEX_UPPER_D.
LEX_LETTER_D:	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_CH_TO_LEX_NAME
; LEX_UPPER_D: the lexer's fast path for a name that begins with "D": DX, DI, DL, DH, DS, DW, DB,
; DD.
LEX_UPPER_D:	mov	cx, si
	lodsb
	cmp	al, 'X'
	je	LEX_DX
	cmp	al, 'I'
	je	LEX_DI
	cmp	al, 'L'
	je	LEX_DL
	cmp	al, 'H'
	je	LEX_DH
	cmp	al, 'S'
	je	LEX_DS
	cmp	al, 'W'
	je	@@3
	cmp	al, 'B'
	je	@@2
	cmp	al, 'D'
	je	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_D_NOT_FAST
	cmp	al, 'x'
	je	LEX_DX
	cmp	al, 'i'
	je	LEX_DI
	cmp	al, 'l'
	je	LEX_DL
	cmp	al, 'h'
	je	LEX_DH
	cmp	al, 's'
	je	LEX_DS
	cmp	al, 'w'
	je	@@3
	cmp	al, 'b'
	je	@@2
	cmp	al, 'd'
	jne	LEX_D_NOT_FAST
@@1:	mov	dx, word ptr ds:[KW_DD]	; "DD"
	jmp	LEX_REGISTER
@@2:	mov	dx, word ptr ds:[KW_DB]	; "DB"
	jmp	LEX_REGISTER
@@3:	mov	dx, word ptr ds:[KW_DW]	; "DW"
	jmp	LEX_REGISTER
; LEX_DS: the lexer's fast path for DS.
LEX_DS:	mov	dx, word ptr ds:[REG_DS]	; "DS"
	jmp	LEX_REGISTER
; LEX_DX: the lexer's fast path for DX.
LEX_DX:	mov	dx, word ptr ds:[REG_DX]	; "DX"
	jmp	LEX_REGISTER
; LEX_DL: the lexer's fast path for DL.
LEX_DL:	mov	dx, word ptr ds:[REG_DL]	; "DL"
	jmp	LEX_REGISTER
; LEX_DH: the lexer's fast path for DH.
LEX_DH:	mov	dx, word ptr ds:[REG_DH]	; "DH"
	jmp	LEX_REGISTER
; LEX_DI: the lexer's fast path for DI.
LEX_DI:	mov	dx, word ptr ds:[REG_DI]	; "DI"
	jmp	LEX_REGISTER
; LEX_D_NOT_FAST: a jump island on to LEX_NOT_FAST for the D names' fast path.
LEX_D_NOT_FAST:	jmp	LEX_NOT_FAST
	lodsb
	cmp	al, 'X'
	je	@@2
	cmp	al, 'P'
	je	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_DI_TO_LEX_NOT_FAST
	cmp	al, 'x'
	je	@@2
	cmp	al, 'p'
	jne	LEX_DI_TO_LEX_NOT_FAST
@@1:	mov	dx, word ptr ds:[REG_EBP]	; "EBP"
	jmp	LEX_REGISTER
@@2:	mov	dx, word ptr ds:[REG_EBX]	; "EBX"
	jmp	LEX_REGISTER
	lodsb
	cmp	al, 'X'
	je	@@3
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_DI_TO_LEX_NOT_FAST
	cmp	al, 'x'
	jne	LEX_DI_TO_LEX_NOT_FAST
@@3:	mov	dx, word ptr ds:[REG_ECX]	; "ECX"
	jmp	LEX_REGISTER
; LEX_DI_TO_LEX_NAME: go on at LEX_NAME: a jump island placed after LEX_DI.
LEX_DI_TO_LEX_NAME:	jmp	LEX_NAME
; LEX_DI_TO_LEX_NOT_FAST: go on at LEX_NOT_FAST: a jump island placed after LEX_DI.
LEX_DI_TO_LEX_NOT_FAST:	jmp	LEX_NOT_FAST
; LEX_LETTER_E: the lexer's entry for "e": LEX_NAME when case matters (OPTF_CASE_ALL), else
; LEX_UPPER_E.
LEX_LETTER_E:	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_DI_TO_LEX_NAME
; LEX_UPPER_E: the lexer's fast path for a name that begins with "E": only ES.
LEX_UPPER_E:	mov	cx, si
	lodsb
	cmp	al, 'S'
	je	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_DI_TO_LEX_NOT_FAST
	cmp	al, 's'
	jne	LEX_DI_TO_LEX_NOT_FAST
@@1:	mov	dx, word ptr ds:[REG_ES]	; "ES"
	jmp	LEX_REGISTER
; LEX_LETTER_E_TO_LEX_NOT_FAST: go on at LEX_NOT_FAST: a jump island placed after LEX_LETTER_E.
LEX_LETTER_E_TO_LEX_NOT_FAST:	jmp	LEX_NOT_FAST
; LEX_LETTER_E_TO_LEX_NAME: go on at LEX_NAME: a jump island placed after LEX_LETTER_E.
LEX_LETTER_E_TO_LEX_NAME:	jmp	LEX_NAME
; LEX_LETTER_J: the lexer's entry for "j": LEX_NAME when case matters (OPTF_CASE_ALL), else
; LEX_UPPER_J.
LEX_LETTER_J:	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_E_TO_LEX_NAME
; LEX_UPPER_J: the lexer's fast path for a name that begins with "J": only JMP.
LEX_UPPER_J:	mov	cx, si
	lodsb
	cmp	al, 'M'
	je	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_E_TO_LEX_NOT_FAST
	cmp	al, 'm'
	jne	LEX_LETTER_E_TO_LEX_NOT_FAST
@@1:	lodsb
	cmp	al, 'P'
	je	@@2
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_E_TO_LEX_NOT_FAST
	cmp	al, 'p'
	jne	LEX_LETTER_E_TO_LEX_NOT_FAST
@@2:	mov	dx, word ptr ds:[SYMBOL_JMP]	; "JMP"
	jmp	LEX_REGISTER
; LEX_LETTER_M: the lexer's entry for "m": LEX_NAME when case matters (OPTF_CASE_ALL), else
; LEX_UPPER_M.
LEX_LETTER_M:	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_M_TO_LEX_NAME
; LEX_UPPER_M: the lexer's fast path for a name that begins with "M": only MOV.
LEX_UPPER_M:	mov	cx, si
	lodsb
	cmp	al, 'O'
	je	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST
	cmp	al, 'o'
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST
@@1:	lodsb
	cmp	al, 'V'
	je	@@2
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST
	cmp	al, 'v'
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST
@@2:	mov	dx, word ptr ds:[SYMBOL_MOV]	; "MOV"
	jmp	LEX_REGISTER
; LEX_LETTER_M_TO_LEX_NOT_FAST: go on at LEX_NOT_FAST: a jump island placed after LEX_LETTER_M.
LEX_LETTER_M_TO_LEX_NOT_FAST:	jmp	LEX_NOT_FAST
; LEX_LETTER_M_TO_LEX_NAME: go on at LEX_NAME: a jump island placed after LEX_LETTER_M.
LEX_LETTER_M_TO_LEX_NAME:	jmp	LEX_NAME
; LEX_LETTER_P: the lexer's entry for "p": LEX_NAME when case matters (OPTF_CASE_ALL), else
; LEX_UPPER_P.
LEX_LETTER_P:	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@4
; LEX_UPPER_P: the lexer's fast path for a name that begins with "P": PUSH, POP.
LEX_UPPER_P	label	near
	mov	cx, si
	lodsb
	cmp	al, 'U'
	je	@@5
	cmp	al, 'O'
	je	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@3
	cmp	al, 'u'
	je	@@5
	cmp	al, 'o'
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST
@@1:	lodsb
	cmp	al, 'P'
	je	@@2
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@3
	cmp	al, 'p'
	jne	@@3
@@2:	mov	dx, word ptr ds:[SYMBOL_POP]	; "POP"
	jmp	LEX_REGISTER
@@3:	jmp	LEX_NOT_FAST
@@4:	jmp	LEX_NAME
@@5:	lodsb
	cmp	al, 'S'
	je	@@6
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@3
	cmp	al, 's'
	jne	@@3
@@6:	lodsb
	cmp	al, 'H'
	je	@@7
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@3
	cmp	al, 'h'
	jne	@@3
@@7:	mov	dx, word ptr ds:[SYMBOL_PUSH]	; "PUSH"
	jmp	short LEX_REGISTER
; LEX_LETTER_S: the lexer's entry for "s": LEX_NAME when case matters (OPTF_CASE_ALL), else
; LEX_UPPER_S.
LEX_LETTER_S:	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@5
; LEX_UPPER_S: the lexer's fast path for a name that begins with "S": SI, SP, SS, SUB.
LEX_UPPER_S	label	near
	mov	cx, si
	lodsb
	cmp	al, 'I'
	je	@@3
	cmp	al, 'P'
	je	@@4
	cmp	al, 'S'
	je	@@7
	cmp	al, 'U'
	je	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@6
	cmp	al, 'i'
	je	@@3
	cmp	al, 'p'
	je	@@4
	cmp	al, 's'
	je	@@7
	cmp	al, 'u'
	jne	@@6
@@1:	lodsb
	cmp	al, 'B'
	je	@@2
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@6
	cmp	al, 'b'
	jne	@@6
@@2:	mov	dx, word ptr ds:[SYMBOL_SUB]	; "SUB"
	jmp	short LEX_REGISTER
@@3:	mov	dx, word ptr ds:[REG_SI]	; "SI"
	jmp	short LEX_REGISTER
@@4:	mov	dx, word ptr ds:[REG_SP]	; "SP"
	jmp	short LEX_REGISTER
@@5:	jmp	short LEX_NAME
@@6:	jmp	short LEX_NOT_FAST
@@7:	mov	dx, word ptr ds:[REG_SS]	; "SS"
; LEX_REGISTER: a fast-path name (its symbol in DX) is taken when no name character follows;
; else LEX_NOT_FAST starts it again as a name.
LEX_REGISTER:	mov	bx, CHAR_CLASSES
	mov	al, byte ptr [si]
	xlat
	test	al, 90h
	jne	LEX_NOT_FAST
	push	es
	mov	word ptr ds:[LINE_SCAN_POS], si
	jmp	TOKEN_SYMBOL
LEX_NOT_FAST:	mov	si, cx
	mov	al, byte ptr [si-1]
; LEX_NAME: a name: copied to NAME_BUFFER in upper case (unless case matters), hashed, and looked
; up.
LEX_NAME:	push	es
	xor	ah, ah
	dec	si
	mov	bx, CHAR_CLASSES
	xlat
	push	ss
	pop	es
	mov	di, NAME_BUFFER
	xor	bp, bp
	mov	cl, 5
	mov	dh, 90h
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	je	LEX_NAME_MORE
@@1:	lodsb
	stosb
	rol	bp, cl
	xor	bp, ax
	mov	al, byte ptr [si]
	xlat
	test	al, dh
	je	LEX_NAME_END
	lodsb
	stosb
	rol	bp, cl
	xor	bp, ax
	mov	al, byte ptr [si]
	xlat
	test	al, dh
	jne	@@1
	jmp	short LEX_NAME_END
; LEX_NAME_TO_REHASH_NAME: go on at REHASH_NAME: a jump island placed after LEX_NAME.
LEX_NAME_TO_REHASH_NAME:	jmp	REHASH_NAME
; LEX_NAME_MORE, LEX_NAME_END: LEX_NAME_MORE copies and hashes a name's characters upper-cased
; (the path when case does not matter; LEX_NAME copies them as they are otherwise). LEX_NAME_END
; notes the name's end in LINE_SCAN_POS; a name reaching SIGNIFICANT_NAME_END (the /mv length)
; goes to REHASH_NAME to be cut and hashed again, others fall through to the scope and hash lookup
; below.
LEX_NAME_MORE:	mov	dl, al
	lodsb
	and	dl, 20h
	sub	al, dl
	stosb
	rol	bp, cl
	xor	bp, ax
	mov	al, byte ptr [si]
	xlat
	test	al, dh
	je	LEX_NAME_END
	mov	dl, al
	lodsb
	and	dl, 20h
	sub	al, dl
	stosb
	rol	bp, cl
	xor	bp, ax
	mov	al, byte ptr [si]
	xlat
	test	al, dh
	jne	LEX_NAME_MORE
LEX_NAME_END:	mov	word ptr ds:[LINE_SCAN_POS], si
	cmp	di, word ptr ds:[SIGNIFICANT_NAME_END]
	jae	LEX_NAME_TO_REHASH_NAME
; LEX_NAME_SCOPE: the common tail for every name the lexer copied to NAME_BUFFER (from LEX_NAME_END,
; or from REHASH_NAME after cutting it): a 0Dh put at its end (DI), and DX its scope:
; LOCAL_SCOPE_PROC when LOCALS is on (MODEF_LOCALS) and the name starts with LOCAL_PREFIX
; (@@), else 0; the scope is added to the hash BP, which is doubled into a slot offset; AX =
; NAME_BUFFER, BX = the length; on to LEX_HASH_LOOKUP.
LEX_NAME_SCOPE:	mov	byte ptr [di], CR
	mov	si, NAME_BUFFER
	mov	dx, word ptr ds:[MODE_FLAGS]
	and	dx, MODEF_LOCALS
	je	@@1
	xor	dx, dx
	mov	ax, word ptr [si]
	cmp	ax, word ptr ds:[LOCAL_PREFIX]
	jne	@@1
	mov	dx, word ptr ds:[LOCAL_SCOPE_PROC]
	add	bp, dx
@@1:	shl	bp, 1
	mov	ax, si
	mov	bx, di
	sub	bx, ax
; LEX_HASH_LOOKUP: the lexer's name looked up in the hash table; a new name gets its symbol.
LEX_HASH_LOOKUP:	mov	es, word ptr ds:[HASH_TABLE_SEG]
	and	bp, word ptr ds:[HASH_SLOT_MASK]
	mov	cx, word ptr es:[bp]
	jcxz	HASH_NEW_ENTRY
	push	cx
	mov	es, cx
	mov	cx, bx
	cmp	cl, byte ptr es:[SYM_NAME_LENGTH]
	jne	HASH_NEXT_BUCKET
	cmp	dx, word ptr es:[SYM_SCOPE]
	jne	HASH_NEXT_BUCKET
	les	di, dword ptr es:[SYM_NAME]
	shr	cx, 1
	repe cmpsw
	jne	HASH_NEXT_ENTRY
	mov	cx, bx
	and	cx, 1
	repe cmpsb
	jne	HASH_NEXT_ENTRY
	pop	dx
; TOKEN_SYMBOL: store the symbol DX as the next token (TOKEN_TABLE at TOKENS_END, SI its index)
; and return AX = its SYM_TOKEN and BL 0, popping the ES the caller pushed (TOKEN_SYMBOL_DONE); a
; text macro (kind 1) or an alias (kind 0Eh) goes to TOKEN_TEXT_MACRO_IF or TOKEN_ALIAS_IF
; instead. Entered from LEX_REGISTER and from LEX_HASH_LOOKUP when the name is found.
TOKEN_SYMBOL:	mov	es, dx
	mov	si, word ptr ds:[TOKENS_END]
	mov	word ptr [si+TOKEN_TABLE], dx
	add	word ptr ds:[TOKENS_END], 2
	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_TEXT_MACRO
	je	TOKEN_TEXT_MACRO_IF
	cmp	al, KIND_ALIAS
	je	TOKEN_ALIAS_IF
; TOKEN_SYMBOL_DONE: the token is the symbol ES's (its +0Ch).
TOKEN_SYMBOL_DONE:	mov	ax, word ptr es:[SYM_TOKEN]
	pop	es
	xor	bl, bl
	ret
; HASH_NEXT_ENTRY, HASH_NEXT_BUCKET, HASH_NEW_ENTRY, HASH_TOKEN_DONE: the hash lookup's next
; entry, a later bucket, a new symbol made (the name's block allocated), the token stored.
HASH_NEXT_ENTRY:	mov	si, ax
HASH_NEXT_BUCKET:	pop	cx
	add	bp, 16h
	jmp	LEX_HASH_LOOKUP
HASH_NEW_ENTRY:	mov	di, bx
	add	di, ax
	cmp	word ptr ds:[SYMBOL_POOL_LEFT], 0
	jne	@@1
	mov	ax, 2
	mov	cx, 200h
	call	far ptr ALLOC_BLOCK
	mov	word ptr ds:[SYMBOL_POOL_LEFT], cx
	mov	word ptr ds:[SYMBOL_POOL_NEXT], ax
@@1:	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]
	add	word ptr ds:[SYMBOL_POOL_NEXT], 2
	sub	word ptr ds:[SYMBOL_POOL_LEFT], 2
	call	NEW_SYMBOL
HASH_TOKEN_DONE:	mov	si, word ptr ds:[TOKENS_END]
	mov	word ptr [si+TOKEN_TABLE], dx
	add	word ptr ds:[TOKENS_END], 2
	xor	bl, bl
	pop	es
	ret
; REHASH_NAME: hash the name at NAME_BUFFER again, to the significant length (/mv,
; SIGNIFICANT_LENGTH).
REHASH_NAME:	mov	si, NAME_BUFFER
	mov	cx, word ptr ds:[SIGNIFICANT_LENGTH]
	xor	bp, bp
@@1:	push	cx
	mov	cl, 5
	rol	bp, cl
	pop	cx
	lodsb
	cbw
	xor	bp, ax
	loop	@@1
	mov	di, si
	jmp	LEX_NAME_SCOPE
; TOKEN_TEXT_MACRO_IF, TOKEN_ALIAS_IF: a text macro or an alias, taken as itself when LEXER_FLAGS
; says not to expand it.
TOKEN_TEXT_MACRO_IF:	test	byte ptr ds:[LEXER_FLAGS], LEXF_RAW
	jne	TOKEN_SYMBOL_DONE
	jmp	short TOKEN_TEXT_MACRO
TOKEN_ALIAS_IF:	test	byte ptr ds:[LEXER_FLAGS], LEXF_RAW
	jne	TOKEN_SYMBOL_DONE
	jmp	short TOKEN_ALIAS
; TOKEN_TEXT_MACRO, TOKEN_ALIAS: the lexer met a text macro (expanded unless LEXER_FLAGS says not)
; or an alias (its target's symbol taken).
TOKEN_TEXT_MACRO:	mov	bx, es
	call	XREF_NOTE_USE
	push	si
	call	EXPAND_TEXT_MACRO
	pop	si
	pop	es
	jmp	NEXT_TOKEN
TOKEN_ALIAS:	mov	bx, es
	call	XREF_NOTE_USE
	call	SYMBOL_DATA
	mov	es, ax
	mov	dx, word ptr es:[ALIAS_SYMBOL]
	mov	es, dx
	mov	ax, word ptr es:[SYM_TOKEN]
	pop	es
	xor	bl, bl
	ret
; EXPAND_TEXT_MACRO: the text macro ES, whose token is at index SI, replaced. In the end-of-pass
; replay (PASSF_REPLAY), or when tokens follow it already, its token is replaced in
; TOKEN_TABLE by the macro's stored tokens (TEXT_TOKENS handle, TEXT_TOKENS_SIZE bytes) and
; TOKENS_END moved. Otherwise, its token being the last, the token is dropped, the macro's text
; (TEXT_HANDLE, TEXT_LENGTH bytes) is put in the line text in place of its name (LINE_SCAN_POS
; moved back to it), and LINE_FULLY_TOKENIZED is cleared so the lexer reads that text next. Error
; 89h "Text macro expansion exceeds maximum line length" when the result does not fit (the token
; table's end at TOKENS_END, the line buffer's end at LINE_SCAN_POS). Called by TOKEN_TEXT_MACRO.
EXPAND_TEXT_MACRO:	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	je	@@4
@@1:	call	SYMBOL_DATA
	mov	es, ax
	mov	ax, word ptr es:[TEXT_TOKENS]
	mov	cx, word ptr es:[TEXT_TOKENS_SIZE]
	call	far ptr HANDLE_ADDRESS
	add	si, TOKEN_TABLE
	push	es
	push	di
	push	ss
	pop	es
	mov	ax, cx
	mov	cx, word ptr ds:[TOKENS_END]
	add	cx, TOKEN_TABLE
	sub	cx, si
	shr	cx, 1
	dec	cx
	sub	word ptr ds:[TOKENS_END], 2
	jcxz	@@2
	mov	dx, cx
	mov	di, si
	add	si, 2
	rep movsw
	sub	di, 2
	mov	si, di
	add	di, ax
	cmp	di, TOKENS_END
	ja	@@3
	mov	cx, dx
	std
	jcxz	@@2
	rep movsw
	add	si, 2
@@2:	cld
	add	word ptr ds:[TOKENS_END], ax
	mov	di, si
	pop	si
	pop	ds
	shr	ax, 1
	mov	cx, ax
	rep movsw
	push	ss
	pop	ds
	ret
@@3:	pop	si
	pop	ds
	push	ss
	pop	ds
	mov	cx, E_TEXT_MACRO_TOO_LONG
	jmp	ERROR_REPORT
@@4:	mov	ax, si
	add	ax, 2
	cmp	ax, word ptr ds:[TOKENS_END]
	jne	@@1
	mov	word ptr ds:[TOKENS_END], si
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0
	push	es
	call	SYMBOL_DATA
	pop	es
	mov	cl, byte ptr es:[SYM_NAME_LENGTH]
	xor	ch, ch
	mov	es, ax
	mov	ax, word ptr es:[TEXT_HANDLE]
	mov	dx, word ptr es:[TEXT_LENGTH]
	call	far ptr HANDLE_ADDRESS
	push	es
	push	di
	mov	di, word ptr ds:[LINE_SCAN_POS]
	mov	si, di
	sub	di, cx
	mov	word ptr ds:[LINE_SCAN_POS], di
	push	ds
	pop	es
@@5:	lodsb
	stosb
	cmp	al, CR
	jne	@@5
	mov	ax, dx
	mov	dx, di
	sub	dx, word ptr ds:[LINE_SCAN_POS]
	dec	di
	mov	si, di
	add	di, ax
	cmp	di, LINE_SCAN_POS
	ja	@@3
	mov	cx, dx
	std
	rep movsb
	inc	si
	cld
	mov	di, si
	pop	si
	pop	ds
	mov	cx, ax
	rep movsb
	push	ss
	pop	ds
	ret
; SAVE_LINE_TEXT, RESTORE_LINE_TEXT: SAVE_LINE_TEXT keeps the current line in a new handle: with
; AX 0 its tokens (TOKEN_TABLE up to TOKENS_END), else its text (LINE_BUFFER up to the first
; end-of-line character, class 1, at or after LINE_SCAN_POS); returns AX the handle and CX the
; length in bytes. RESTORE_LINE_TEXT puts one back from handle AX, CX bytes: with DL 0 as the
; line's tokens (TOKENS_END = CX, LINE_FULLY_TOKENIZED FFh); else as the line's text in
; LINE_BUFFER with a 0Dh added, LINE_SCAN_POS at its start and no tokens yet, but nothing at all
; when PASSF_LISTONLY is set. Used by the pass list: PASS_ENTRY_ALLOC saves (AX 4000h for text),
; PASS_REPLAY_LIST restores.
SAVE_LINE_TEXT:	and	ax, ax
	jne	@@1
	mov	si, TOKEN_TABLE
	mov	ax, word ptr ds:[TOKENS_END]
	jmp	short @@3
@@1:	mov	si, word ptr ds:[LINE_SCAN_POS]
	mov	bx, CHAR_CLASSES
@@2:	lodsb
	xlat
	test	al, 1
	je	@@2
	mov	ax, si
	dec	ax
	mov	si, LINE_BUFFER
	sub	ax, si
@@3:	mov	cx, ax
	call	far ptr ALLOC_HANDLE
	push	cx
	inc	cx
	shr	cx, 1
	rep movsw
	pop	cx
	ret
RESTORE_LINE_TEXT:	push	dx
	call	far ptr HANDLE_ADDRESS
	pop	dx
	push	es
	pop	ds
	push	ss
	pop	es
	mov	si, di
	and	dl, dl
	jne	@@1
	mov	word ptr ss:[TOKENS_END], cx
	shr	cx, 1
	mov	di, TOKEN_TABLE
	rep movsw
	push	ss
	pop	ds
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0FFh
	ret
@@1:	test	byte ptr ss:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@2
	mov	di, LINE_BUFFER
	mov	word ptr ss:[LINE_SCAN_POS], di
	rep movsb
	mov	al, CR
	stosb
	push	ss
	pop	ds
	xor	ax, ax
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al
	mov	word ptr ds:[TOKENS_END], ax
	ret
@@2:	push	ss
	pop	ds
	ret
; HASH_LOOKUP: copy the name at BX (CX bytes) to NAME_BUFFER (upper-cased unless case matters,
; OPTF_CASE_ALL), hash it, and look it up in the symbol hash table (segment HASH_TABLE_SEG)
; among global names only (SYM_SCOPE 0). Found: carry clear, ES = HASH_TABLE_SEG and ES:[BP] the
; symbol. Not found: carry set, ES:BP the free slot, SI = NAME_BUFFER and DI the name's end, ready
; for NEW_SYMBOL. Used by FIND_OR_ADD_SYMBOL and LOAD_KEYWORDS.
HASH_LOOKUP:	mov	si, bx
	mov	dx, cx
	mov	bx, CHAR_CLASSES
	push	ss
	pop	es
	mov	di, NAME_BUFFER
	xor	bp, bp
	mov	cl, 5
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	je	@@2
@@1:	lodsb
	stosb
	cbw
	rol	bp, cl
	xor	bp, ax
	dec	dx
	jne	@@1
	jmp	short @@3
@@2:	mov	al, byte ptr [si]
	xlat
	mov	ah, al
	lodsb
	and	ah, 20h
	sub	al, ah
	stosb
	cbw
	rol	bp, cl
	xor	bp, ax
	dec	dx
	jne	@@2
@@3:	mov	si, NAME_BUFFER
	shl	bp, 1
@@4:	mov	es, word ptr ds:[HASH_TABLE_SEG]
	and	bp, word ptr ds:[HASH_SLOT_MASK]
	mov	cx, word ptr es:[bp]
	jcxz	@@7
	mov	es, cx
	mov	cx, di
	sub	cx, si
	cmp	cl, byte ptr es:[SYM_NAME_LENGTH]
	jne	@@6
	cmp	word ptr es:[SYM_SCOPE], 0
	jne	@@6
	mov	ax, si
	mov	bx, di
	les	di, dword ptr es:[SYM_NAME]
	push	cx
	shr	cx, 1
	repe cmpsw
	pop	cx
	jne	@@5
	and	cx, 1
	repe cmpsb
	jne	@@5
	mov	es, word ptr ds:[HASH_TABLE_SEG]
	ret
@@5:	mov	si, ax
	mov	di, bx
@@6:	add	bp, 16h
	jmp	@@4
@@7:	stc
	ret
; NEW_SYMBOL: make the symbol AX (a fresh 2-paragraph block) in the hash slot ES:BP, for the name
; at SI (NAME_BUFFER) up to DI (a 0Dh put at DI): SYM_KIND, UNDEF_FLAGS, UNDEF_TYPE, UNDEF_SEGMENT
; and SYM_NUMBER cleared, UNDEF_KIND 20h, SYM_SCOPE = DX, the name's length, and a copy of the name
; in a new handle (SYM_NAME_HANDLE, SYM_NAME, SYM_NAME_SEG). Fatal error 0Bh when HASH_SLOTS_LEFT
; counts down to 0. Returns DX = the new symbol and AX = its SYM_TOKEN: the symbol itself; but
; when case matters (OPTF_CASE_ALL) the name at NAME_BUFFER is upper-cased in place and looked up
; again, in the scope the lexer gives it (LOCAL_SCOPE_PROC for an @@ name under LOCALS, else 0,
; worked out anew rather than DX), and SYM_TOKEN is the symbol of the upper-case spelling when
; there is one (so, for example, mov gets MOV's token).
NEW_SYMBOL:	mov	word ptr es:[bp], ax
	mov	byte ptr [di], CR
	mov	es, ax
	mov	bx, ax
	xor	ax, ax
	mov	byte ptr es:[SYM_KIND], al
	mov	byte ptr es:[UNDEF_FLAGS], al
	mov	byte ptr es:[UNDEF_KIND], 20h
	mov	word ptr es:[UNDEF_TYPE], ax
	mov	word ptr es:[UNDEF_SEGMENT], ax
	mov	word ptr es:[SYM_NUMBER], ax
	mov	word ptr es:[SYM_SCOPE], dx
	mov	cx, di
	sub	cx, si
	mov	ax, cx
	mov	byte ptr es:[SYM_NAME_LENGTH], al
	call	far ptr ALLOC_HANDLE
	mov	dx, di
	inc	cx
	shr	cx, 1
	rep movsw
	mov	cx, es
	mov	es, bx
	mov	word ptr es:[SYM_NAME_HANDLE], ax
	mov	word ptr es:[SYM_NAME], dx
	mov	word ptr es:[SYM_NAME_SEG], cx
	dec	word ptr ds:[HASH_SLOTS_LEFT]
	je	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_CASE_ALL
	jne	@@2
	mov	ax, bx
	mov	dx, ax
	mov	word ptr es:[SYM_TOKEN], ax
	ret
@@1:	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Bh
	stc
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf
@@2:	push	es
	mov	si, NAME_BUFFER
	mov	bx, CHAR_CLASSES
	mov	cl, 5
	xor	bp, bp
	mov	al, byte ptr [si]
	xlat
@@3:	mov	ah, al
	lodsb
	and	ah, 20h
	sub	al, ah
	cbw
	mov	byte ptr [si-1], al
	rol	bp, cl
	xor	bp, ax
	mov	al, byte ptr [si]
	xlat
	test	al, 90h
	jne	@@3
	mov	di, si
	mov	si, NAME_BUFFER
	xor	dx, dx
	test	word ptr ds:[MODE_FLAGS], MODEF_LOCALS
	je	@@4
	mov	ax, word ptr [si]
	cmp	ax, word ptr ds:[LOCAL_PREFIX]
	jne	@@4
	mov	dx, word ptr ds:[LOCAL_SCOPE_PROC]
	add	bp, dx
@@4:	shl	bp, 1
@@5:	mov	es, word ptr ds:[HASH_TABLE_SEG]
	and	bp, word ptr ds:[HASH_SLOT_MASK]
	mov	cx, word ptr es:[bp]
	jcxz	@@8
	push	cx
	mov	es, cx
	mov	cx, di
	sub	cx, si
	cmp	cl, byte ptr es:[SYM_NAME_LENGTH]
	jne	@@7
	cmp	dx, word ptr es:[SYM_SCOPE]
	jne	@@7
	mov	ax, si
	mov	bx, di
	les	di, dword ptr es:[SYM_NAME]
	push	cx
	shr	cx, 1
	repe cmpsw
	pop	cx
	jne	@@6
	and	cx, 1
	repe cmpsb
	jne	@@6
	pop	ax
	pop	es
	mov	word ptr es:[SYM_TOKEN], ax
	mov	dx, es
	ret
@@6:	mov	si, ax
	mov	di, bx
@@7:	pop	cx
	add	bp, 16h
	jmp	@@5
@@8:	pop	es
	mov	ax, es
	mov	dx, ax
	mov	word ptr es:[SYM_TOKEN], ax
	ret
; ERROR_SYMBOL_KIND: the symbol ES cannot be used so: "Symbol already different kind" (for a
; number, "Labels can't start with numeric characters"); DI = FFFFh.
ERROR_SYMBOL_KIND:	mov	di, es
	mov	al, byte ptr es:[SYM_KIND]
	and	al, KIND_MASK
	cmp	al, KIND_DIGIT_NAME
	mov	cx, E_SYMBOL_OTHER_KIND+ERRF_SYMBOL
	jne	@@1
	mov	cx, E_LABEL_STARTS_WITH_DIGIT+ERRF_SYMBOL
@@1:	call	ERROR_REPORT
	xor	di, di
	dec	di
	ret
; CHECK_RESERVED_WORD: the checks for a name about to be defined (ES, still undefined): when it
; was already used in a way named by the UNDEF_FLAGS bits in BH (a forward reference),
; NOTE_PASS_DEPENDENT; then warning "Reserved word used as symbol" when ES is a keyword (SYM_KIND
; 40h) and the warning is on (WARNF_RES). DI, CX, BX, DX kept; returns with the zero
; flag set.
CHECK_RESERVED_WORD:	test	byte ptr es:[UNDEF_FLAGS], bh
	jne	@@4
@@1:	test	byte ptr es:[SYM_KIND], SYMF_RESERVED
	jne	@@3
@@2:	ret
@@3:	test	word ptr ds:[WARNING_FLAGS], WARNF_RES
	je	@@2
	push	di
	push	cx
	push	bx
	push	dx
	mov	cx, E_RESERVED_WORD_AS_SYMBOL+ERRF_WARNING+ERRF_SYMBOL
	mov	di, es
	call	ERROR_REPORT
	xor	di, di
	pop	dx
	pop	bx
	pop	cx
	pop	di
	ret
@@4:	call	NOTE_PASS_DEPENDENT
	jmp	@@1
; NOTE_PASS_DEPENDENT: a construction whose result can change between passes: when passes are left
; (PASSES_LEFT not 0), another pass is asked for (ANOTHER_PASS_NEEDED, FFh), except in
; the pass run because another pass was asked for (PASSF_SECOND, set at ASSEMBLE (*1); IF1 is false
; there); with no passes left, warning "Pass-dependent construction encountered" for the symbol ES
; when the warning is on (WARNF_PDC). DI, CX, BX, DX kept. NOTE_PASS_DEPENDENT_IF (M6) is a
; separate copy without the PASSF_SECOND test.
NOTE_PASS_DEPENDENT:	cmp	word ptr ds:[PASSES_LEFT], 0
	je	@@1
	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	jne	@@2
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED], 0FFh
	jmp	short @@2
@@1:	test	word ptr ds:[WARNING_FLAGS], WARNF_PDC
	je	@@2
	push	di
	push	cx
	push	bx
	push	dx
	mov	cx, E_PASS_DEPENDENT+ERRF_WARNING+ERRF_SYMBOL
	mov	di, es
	call	ERROR_REPORT
	pop	dx
	pop	bx
	pop	cx
	pop	di
@@2:	ret
; FAR_CHECK_OPEN_BLOCKS: a far entry (call and RETF) to CHECK_OPEN_BLOCKS.
FAR_CHECK_OPEN_BLOCKS:	call	CHECK_OPEN_BLOCKS
	retf
; FAR_NOTE_DEPENDENCY: a far entry (call and RETF) to NOTE_DEPENDENCY.
FAR_NOTE_DEPENDENCY:	call	NOTE_DEPENDENCY
	retf
; FAR_SYMBOL_NAME_MESSAGE: another far entry to SYMBOL_NAME.
FAR_SYMBOL_NAME_MESSAGE:	call	SYMBOL_NAME
	retf
CODE0	ends
	end
