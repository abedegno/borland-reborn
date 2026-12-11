	.286
	locals
	include	DGROUP.INC
; The DGROUP names this module uses (link-time addresses from M7; see DGROUP.INC).
	extrn	ANOTHER_PASS_NEEDED:abs, BUFFERED_SOURCE_HEAD:abs, BUFFERED_SOURCE_TAIL:abs, BY_TEXT:abs, CHAR_CLASSES:abs, COLON_SPACE_TEXT:abs
	extrn	COMMAND_LINE_TEXT:abs, COND_DEPTH:abs, COND_TRUE_LEVEL:abs, COUNTRY_INFO:abs, CURRENT_MACRO_BLOCK:abs, CURRENT_SEGMENT:abs
	extrn	DEBUG_TYPE_INDEXES:abs, ERRORS_TO_REPORT:abs, ERROR_LIST_HEAD:abs, ERROR_LIST_TAIL:abs, ERROR_MERGE_POS:abs, ERROR_MESSAGES:abs
	extrn	ERROR_PREFIX:abs, ERROR_PRINT_ROUTINE:abs, FAR32_PTR_TYPE_CACHE:abs, FAR_PTR_TYPE_CACHE:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs
	extrn	FATAL_PREFIX:abs, FOR_EACH_SYMBOL_ROUTINE:abs, HASH_SLOTS_LEFT:abs, HASH_SLOT_MASK:abs, HASH_TABLE_PARAS:abs, HASH_TABLE_SEG:abs
	extrn	HASH_TABLE_SLOTS:abs, H_BYTES_TEXT:abs, INCLUDE_PATH_HEAD:abs, INCLUDE_PATH_TAIL:abs, KW_DB:abs, KW_DD:abs
	extrn	KW_DW:abs, LEXER_FLAGS:abs, LEX_CHAR_HANDLERS:abs, LINE_BUFFER:abs, LINE_FULLY_TOKENIZED:abs, LINE_SCAN_POS:abs
	extrn	LINE_SOURCE:abs, LINE_STATUS_FLAGS:abs, LOCAL_NAME_COUNTER:abs, LOCAL_PREFIX:abs, LOCAL_SCOPE_PROC:abs, LOCATION_COUNTER:abs
	extrn	MACRO_ARGS_LENGTH:abs, MAX_RECORDED_ERRORS:abs, MAX_RECORDED_MESSAGES:abs, MESSAGES_TO_REPORT:abs, MODEL_AND_LANGUAGE:abs, MODE_FLAGS:abs
	extrn	NAME_BUFFER:abs, NEAR32_PTR_TYPE_CACHE:abs, NEAR_PTR_TYPE_CACHE:abs, NEXT_LISTED_ERROR:abs, NEXT_SOURCE:abs, NUL_TEXT:abs
	extrn	OPEN_FILES_LEFT:abs, OPEN_FILE_HEAD:abs, OPEN_FILE_TAIL:abs, OPTION_FLAGS:abs, PASSES_LEFT:abs, PASS_FLAGS:abs
	extrn	POWERS_OF_16:abs, POWERS_OF_TEN:abs, PROC_LANGUAGE_FLAGS:abs, RADIX_AND_STACK_FLAGS:abs, READ_SOURCE_SEGMENT:abs, RECORDED_ERROR_COUNT:abs
	extrn	RECORDED_MESSAGE_COUNT:abs, REGISTER_SYMBOLS:abs, SCOPE_START_LINE:abs, SCOPE_START_SOURCE:abs, SIGNIFICANT_LENGTH:abs, SIGNIFICANT_NAME_END:abs
	extrn	SOURCE_FILE_CALLBACK:abs, SOURCE_LINE_NUMBER:abs, SOURCE_LIST_HEAD:abs, SOURCE_LIST_TAIL:abs, SOURCE_PARAS_LEFT:abs, SOURCE_POOL_LEFT:abs
	extrn	SOURCE_POOL_SEG:abs, SOURCE_READ_SIZE:abs, SOURCE_STATE:abs, SPARE_FILE_HANDLES:abs, SUBST_FIND_ROUTINE:abs, SUBST_TEXT_ROUTINE:abs
	extrn	SYMBOL_ADD:abs, SYMBOL_CALL:abs, SYMBOL_CMP:abs, SYMBOL_DATA_POOL_LEFT:abs, SYMBOL_DATA_POOL_NEXT:abs, SYMBOL_JMP:abs
	extrn	SYMBOL_MOV:abs, SYMBOL_POOL_LEFT:abs, SYMBOL_POOL_NEXT:abs, SYMBOL_POP:abs, SYMBOL_PUSH:abs, SYMBOL_SUB:abs
	extrn	TEXT_QUEUE_PTR:abs, TEXT_QUEUE_SEG:abs, TOKENS_END:abs, TOKEN_TABLE:abs, TYPE_SIZE_TABLE:abs, WARNING_FLAGS:abs
	extrn	WARNING_PREFIX:abs
	public	NEXT_TOKEN
	public	NEXT_TOKEN_1
	public	SYMTAB_FIELD_LINE_STUB
	public	SYMTAB_VALUE_LINE_STUB
	public	XREF_NOTE_NAME_STUB
CODE0	segment byte public 'CODE'
CODE0	ends
DATA	segment byte public 'DATA'
DATA	ends
BSS	segment byte public 'BSS'
BSS	ends
DGROUP	group	DATA,BSS
	public	TYPE_SIZE
	public	SYMBOL_LENGTH
	public	SYMBOL_SIZE
	public	SYMBOL_MASK
	public	SYMBOL_WIDTH
	public	MARK_PUBLICDLL
	public	MARK_PUBLIC
	public	MARK_REFERENCED
	public	ADD_OBJ_PUBLIC
	public	ADD_OBJ_PUBLICDLL
	public	ADD_OBJ_PUBLIC_REF
	public	FOR_EACH_PUBLIC
	public	FOR_EACH_REFERENCED
	public	RESET_DATA_CHAINS
	public	END_PASS_DATA_CHAINS
	public	FOR_EACH_SYMBOL
	public	FIND_SYMBOL_OR_NUMBER
	public	ADD_SYMBOL_KIND_0B
	public	FIND_OR_ADD_SYMBOL
	public	LOAD_KEYWORDS
	public	FIND_KEYWORDS
	public	SET_SYMBOL_NUMBER
	public	SYMBOL_NAME
	public	SYMBOL_NAME_TEXT
	public	SYMBOL_KIND
	public	DEBUG_TYPE
	public	DEBUG_TYPE_2
	public	DEBUG_TYPE_FAR
	public	DEBUG_NEAR_PTR_TYPE
	public	DEBUG_FAR_PTR_TYPE
	public	DEBUG_NEAR32_PTR_TYPE
	public	DEBUG_FAR32_PTR_TYPE
	public	NOTE_UNDEFINED_REF_3
	public	NOT_A_NAME
	public	NOT_A_NAME_2
	public	NAME_SYMBOL
	public	GLOBAL_WAS_USED
	public	IS_FAR_PROC
	public	MARK_SEGMENT_USED
	public	SEGMENT_USED
	public	SEGMENT_BYTE_ALIGNED
	public	SEGMENT_WORD_ALIGNED
	public	SEGMENT_PARA_ALIGNED
	public	IS_EXTERNAL_SYMBOL
	public	SEGMENT_USE32_FLAG
	public	IS_SEGMENT
	public	IS_ADDRESS_SYMBOL
	public	IS_DEFINED_BODY
	public	IS_SCOPED_SYMBOL
	public	IS_REGISTER_SYMBOL
	public	IS_RECORD
	public	IS_RECORD_OR_STRUC
	public	IS_MACRO_WITH_BODY
	public	MAKE_GLOBAL
	public	GLOBAL_TYPE
	public	CHECK_MACRO_NAME
	public	NEW_REPEAT_BLOCK
	public	FREE_PARAGRAPH
	public	DEFINE_MACRO_SYMBOL
	public	DEFINE_MACRO_SYMBOL_2
	public	ADD_MACRO_ARG
	public	ADD_MACRO_LOCAL
	public	MACRO_STORE_LINE
	public	CHECK_STRUC_MEMBER_NAME
	public	DEFINE_STRUC_MEMBER
	public	STRUC_MEMBER_FIELDS
	public	CHECK_FIELD_NAME
	public	DEFINE_RECORD_FIELD_2
	public	RECORD_FIELD_SHIFT
	public	CHECK_RECORD_NAME
	public	DEFINE_RECORD_SYMBOL_2
	public	SET_RECORD_WIDTH
	public	RECORD_DEFAULT_VALUE
	public	RECORD_TYPE_INFO
	public	CHECK_STRUC_NAME
	public	STRUC_TYPE_ITEM
	public	STRUC_DATA_ITEM
	public	ADD_RECORD_FIELD
	public	ADD_STRUC_MEMBER
	public	FIND_STRUC_MEMBER
	public	FOR_EACH_STRUC_MEMBER
	public	FOR_EACH_RECORD_FIELD
	public	LABEL_DEFINED_HERE
	public	CHECK_LABEL_NAME
	public	DEFINE_EXTRN_LABEL
	public	DEFINE_HERE
	public	SET_SYMBOL_SIZE_LENGTH
	public	LABEL_LOCATION
	public	SYMBOL_SEGMENT
	public	CHECK_GROUP_NAME
	public	DEFINE_GROUP_SYMBOL
	public	CHECK_SEGMENT_NAME
	public	DEFINE_SEGMENT
	public	ADD_TO_GROUP
	public	SEGMENT_FRAME_SYMBOL
	public	OUTERMOST_SEGMENT
	public	SEGMENT_FRAME
	public	SEGMENT_FIELDS
	public	SEGMENT_AND_GROUP
	public	SEGMENT_SAVE_LOCATION
	public	SEGMENT_LOCATION
	public	CHECK_EXTERN_NAME
	public	DEFINE_EXTERN_SYMBOL
	public	LOAD_EQUATE_VALUE
	public	ALIAS_TARGET
	public	CHECK_TEXT_NAME
	public	STORE_TEXT_MACRO
	public	DEFINE_TEXT_SYMBOL
	public	TEXT_MACRO_VALUE
	public	CHECK_REGISTER_NAME
	public	DEFINE_SEGREG_ASSUME
	public	SYMBOL_CURRENT_VALUE
	public	CHECK_EQUATE_NAME_2
	public	DEFINE_EQUALS_VALUE
	public	SYMBOL_OBJ_ITEM
	public	TOKENS_RESET
	public	MAKE_NUMBERED_NAME
	public	REST_OF_LINE
	public	COMMENT_DELIMITER
	public	TEXT_ARGUMENT
	public	FILE_NAME_TEXT
	public	TOKEN_POSITION
	public	NEXT_TOKEN_RAW_8
	public	NEXT_TOKEN_RAW
	public	DECORATE_PUBLIC_NAME
	public	RESTART_LINE
	public	EXPAND_PCT_LINE
	public	EXPAND_REPT
	public	PARSE_IRP
	public	PARSE_IRPC
	public	EXPAND_IRP
	public	EXPAND_IRPC
	public	SET_SOURCE_LINE
	public	READ_SOURCE_LINE
	public	SKIP_REST_OF_LINE
	public	NEXT_TOKEN
	public	SAVE_LINE_TEXT
	public	RESTORE_LINE_TEXT
	public	FREE_HASH_TABLE
	public	ALLOC_HASH_TABLE
	public	RECLAIM_SYMBOL_POOLS
	public	DOS_INIT
	public	DOS_EXIT
	public	GET_TIME
	public	GET_DATE
	public	DOS_OPEN
	public	DOS_CREATE
	public	DOS_CLOSE
	public	DOS_READ
	public	DOS_WRITE
	public	DOS_SEEK
	public	DOS_DELETE
	public	FIND_FIRST
	public	FIND_NEXT
	public	INCLUDE_PATHS_INIT
	public	ADD_INCLUDE_PATH
	public	FIND_INCLUDE
	public	SOURCE_INIT
	public	BEGIN_SOURCE_FILE
	public	PUSH_SOURCE
	public	QUEUE_TEXT_LINE
	public	START_QUEUED_TEXT
	public	END_MACRO_SOURCE
	public	RECLAIM_SOURCE_BLOCK
	public	RECLAIM_SOURCE_POOL
	public	CLOSE_ALL_SOURCES
	public	FAR_SOURCE_DEPTH
	public	SET_SOURCE_INDEX
	public	SOURCE_FILE_LINE
	public	SOURCE_CONTEXT_NAME
	public	FAR_SET_SOURCE
	public	FOR_EACH_SOURCE_FILE
	public	COMPARE_SOURCE_POSITIONS
	public	ERRORS_INIT
	public	DROP_PASS_ERRORS
	public	ERROR_REPORT_FAR
	public	ERRORS_REWIND
	public	REPORT_ERRORS_HERE
	public	REPORT_ERRORS
	public	ERROR_SOURCE_LINE
	public	FORMAT_ERROR
	public	IS_TEXT_MACRO
	public	NOTE_UNDEFINED_REF
	public	NEXT_TOKEN_4
	public	DEFINE_EQU
	public	CHECK_ALIAS_NAME
	public	DEFINE_NUMERIC_EQUATE
	public	CHECK_EQUATE_NAME
	public	SYMBOL_REDEFINABLE
	public	SEGMENT_DWORD_ALIGNED
	public	DEFINE_COMM_SYMBOL
	public	LEX_BACKSLASH
	public	LEX_DOT
	public	LEX_END_OF_LINE
	public	LEX_LETTER_A
	public	LEX_LETTER_B
	public	LEX_LETTER_C
	public	LEX_LETTER_D
	public	LEX_LETTER_E
	public	LEX_LETTER_J
	public	LEX_LETTER_M
	public	LEX_LETTER_P
	public	LEX_LETTER_S
	public	LEX_NAME
	public	LEX_NEXT
	public	LEX_NUMBER
	public	LEX_PUNCTUATION
	public	LEX_STRING
	public	LEX_UPPER_A
	public	LEX_UPPER_B
	public	LEX_UPPER_C
	public	LEX_UPPER_D
	public	LEX_UPPER_E
	public	LEX_UPPER_J
	public	LEX_UPPER_M
	public	LEX_UPPER_P
	public	LEX_UPPER_S
	public	CHECK_FIELD_NAME_KIND
	public	NEW_RECORD_FIELD
	public	START_MACRO_BODY
	public	IS_TEXT_OR_ALIAS
	extrn	ERROR_REPORT:near
	extrn	STRUCTURE_SIZE:near
	extrn	STRUCTURE_TYPE:near
	extrn	NEAR_PTR_TYPE:near
	extrn	FAR_PTR_TYPE:near
	extrn	NEAR32_PTR_TYPE:near
	extrn	FAR32_PTR_TYPE:near
	extrn	CHECK_OPEN_BLOCKS:near
	extrn	NOTE_STRUC_DEBUG_NAME:near
	extrn	XREF_NOTE_USE:near
	extrn	NOTE_DEPENDENCY:near
	extrn	MUL_CHECKED:near
	extrn	CS_ASSUMED_SEGMENT:near
	extrn	NEW_OPERAND:near
	extrn	SAME_VALUE:near
	extrn	STORE_VALUE_INDIRECT:near
	extrn	VALUE_SYMBOL:near
	extrn	CLEAR_VALUE_SYMBOL:near
	extrn	STORE_VALUE:near
	extrn	LOAD_VALUE:near
	extrn	REGISTER_INDEX:near
	extrn	PUBLIC_SYMBOL_ITEM:near
	extrn	PUBLICDLL_SYMBOL_ITEM:near
	extrn	REFERENCED_SYMBOL_ITEM:near
	extrn	OPERAND_VALUE:near
	extrn	PARSE_OPERAND:near
	extrn	HEAP_FREE_PARAS:near
	extrn	ALLOC_EXACT:far
	extrn	FREE_BLOCK:far
	extrn	LARGEST_FREE_BLOCK:near
	extrn	ALLOC_BLOCK:far
	extrn	ALLOC_HANDLE:far
	extrn	FREE_HANDLE:far
	extrn	HANDLE_ADDRESS:far
	extrn	ADDRESS_HANDLE:far
	extrn	LIST_TEXT:far
	extrn	LIST_ERROR_TEXT:near
	extrn	XREF_NOTE_NAME:far
	extrn	SYMTAB_VALUE_LINE:far
	extrn	SYMTAB_FIELD_LINE:far
	extrn	APPEND_SOURCE_PLACE:near
	extrn	APPEND_HEX_WORD:near
	extrn	APPEND_ES_STRING:near
	extrn	APPEND_STRING_BX:near
	extrn	APPEND_TRIMMED:far
	extrn	COUNT_ERROR:near
	extrn	PRINT_ERROR:near
	extrn	NEW_OBJ_RECORD_FIELD:far
	extrn	NEW_OBJ_STRUC_TYPE:far
	extrn	NEW_OBJ_GROUP:far
	extrn	NEW_OBJ_SEGMENT:far
	extrn	NEW_OBJ_EXTERN:far
	extrn	NEW_OBJ_COMM:far
	extrn	NEW_OBJ_PUBLIC:far
	extrn	NEW_OBJ_PUBLIC_REF:far
	extrn	NEW_OBJ_PUBLICDLL:far
	extrn	NEW_DATA_ENTRY:far
	extrn	NEW_OBJ_NEAR_PTR_TYPE:far
	extrn	NEW_OBJ_FAR_PTR_TYPE:far
	extrn	NEW_OBJ_NEAR32_PTR_TYPE:far
	extrn	NEW_OBJ_FAR32_PTR_TYPE:far
	extrn	NEW_TYPE_INDEXES:far
	extrn	GROUP_ADD_SEGMENT:far
	extrn	FAR_FREE_OBJ_CHILDREN:far

C0F9B	segment byte public 'CODE'
	assume	cs:C0F9B
; FREE_HASH_TABLE: free the symbol hash table ([399Eh], [39A0h] paragraphs).
FREE_HASH_TABLE:	mov	ax, word ptr ds:[HASH_TABLE_SEG]	;@1119A
	and	ax, ax	;@1119D
	je	@@1	;@1119F
	mov	dx, word ptr ds:[HASH_TABLE_PARAS]	;@111A1
	nosmart
	call	far ptr FREE_BLOCK	;@111A5
	smart
@@1:	retf	;@111AA
; ALLOC_HASH_TABLE: the symbol hash table made for the size from /kh (AX, kept between 1000 and
; 32767): the slot count is the power of two above AX's top bit (HASH_TABLE_SLOTS,
; HASH_SLOTS_LEFT), its byte-offset mask goes to [39A6h], and the table (slots/8 paragraphs,
; ALLOC_EXACT) is allocated at HASH_TABLE_SEG and cleared (formerly SET_HASH_SIZE).
ALLOC_HASH_TABLE:	cmp	ax, 3E8h	;@111AB
	jae	@@1	;@111AE
	mov	ax, 3E8h	;@111B0
@@1:	cmp	ax, 7FFFh	;@111B3
	jb	@@2	;@111B6
	mov	ax, 7FFFh	;@111B8
@@2:	mov	cl, 0FFh	;@111BB
@@3:	inc	cl	;@111BD
	shl	ax, 1	;@111BF
	jae	@@3	;@111C1
	mov	ax, 0FFFFh	;@111C3
	shr	ax, cl	;@111C6
	mov	word ptr ds:[HASH_SLOT_MASK], ax	;@111C8
	shl	word ptr ds:[HASH_SLOT_MASK], 1	;@111CB
	inc	ax	;@111CF
	mov	word ptr ds:[HASH_TABLE_SLOTS], ax	;@111D0
	mov	word ptr ds:[HASH_SLOTS_LEFT], ax	;@111D3
	shr	ax, 1	;@111D6
	shr	ax, 1	;@111D8
	shr	ax, 1	;@111DA
	mov	word ptr ds:[HASH_TABLE_PARAS], ax	;@111DC
	nosmart
	call	far ptr ALLOC_EXACT	;@111DF
	smart
	mov	word ptr ds:[HASH_TABLE_SEG], ax	;@111E4
	mov	cx, word ptr ds:[HASH_TABLE_SLOTS]	;@111E7
	mov	es, word ptr ds:[HASH_TABLE_SEG]	;@111EB
	xor	ax, ax	;@111EF
	mov	bx, ax	;@111F1
@@4:	mov	word ptr es:[bx], ax	;@111F3
	inc	bx	;@111F6
	inc	bx	;@111F7
	loop	@@4	;@111F8
	retf	;@111FA
; RECLAIM_SYMBOL_POOLS: RECLAIM_MEMORY's step: the unused rest of the symbol data pool given back,
; or else the symbol block pool's (carry when neither has any left).
RECLAIM_SYMBOL_POOLS:	mov	dx, word ptr ds:[SYMBOL_DATA_POOL_LEFT]	;@111FB
	and	dx, dx	;@111FF
	je	@@1	;@11201
	mov	word ptr ds:[SYMBOL_DATA_POOL_LEFT], 0	;@11203
	mov	ax, word ptr ds:[SYMBOL_DATA_POOL_NEXT]	;@11209
	nosmart
	call	far ptr FREE_BLOCK	;@1120C
	smart
	clc	;@11211
	retf	;@11212
@@1:	mov	dx, word ptr ds:[SYMBOL_POOL_LEFT]	;@11213
	and	dx, dx	;@11217
	je	@@2	;@11219
	mov	word ptr ds:[SYMBOL_POOL_LEFT], 0	;@1121B
	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]	;@11221
	nosmart
	call	far ptr FREE_BLOCK	;@11224
	smart
	clc	;@11229
	retf	;@1122A
@@2:	stc	;@1122B
	retf	;@1122C
; DOS_INIT: carry for DOS before 2.0; else the file handles DOS can still open counted (NUL opened
; up to 16 times, then closed) into [SPARE_FILE_HANDLES], and the country information (date format
; first) read into COUNTRY_INFO; from DOS 2.11 up its date and time separators are then replaced
; by "/" and ":".
DOS_INIT:	mov	ax, ds	;@1122D
	mov	es, ax	;@1122F
	mov	ah, 30h	;@11231
	int	21h	;@11233
	xchg	al, ah	;@11235
	cmp	ax, 200h	;@11237
	jb	@@5	;@1123A
	mov	di, COUNTRY_INFO	;@1123C
	mov	si, di	;@1123F
	xor	cx, cx	;@11241
@@1:	mov	dx, NUL_TEXT	;@11243
	mov	ax, 3D01h	;@11246
	int	21h	;@11249
	cld	;@1124B
	jb	@@2	;@1124C
	stosw	;@1124E
	inc	cx	;@1124F
	cmp	cx, 10h	;@11250
	jne	@@1	;@11253
@@2:	mov	word ptr ds:[SPARE_FILE_HANDLES], cx	;@11255
	mov	dx, si	;@11259
	jcxz	@@4	;@1125B
@@3:	lodsw	;@1125D
	mov	bx, ax	;@1125E
	mov	ah, 3Eh	;@11260
	int	21h	;@11262
	cld	;@11264
	loop	@@3	;@11265
@@4:	mov	di, dx	;@11267
	mov	ax, 3800h	;@11269
	int	21h	;@1126C
	mov	ah, 30h	;@1126E
	int	21h	;@11270
	xchg	al, ah	;@11272
	cld	;@11274
	cmp	ax, 20Bh	;@11275
	cmc	;@11278
	jae	@@5	;@11279
	mov	byte ptr [di+CTRY_DATE_SEP], 2Fh	;@1127B
	mov	byte ptr [di+CTRY_TIME_SEP], 3Ah	;@1127F
	clc	;@11283
@@5:	retf	;@11284
; DOS_EXIT: end the program with the exit code AL.
DOS_EXIT:	mov	ah, 4Ch	;@11285
	int	21h	;@11287
; GET_SPARE_HANDLES: AX = [SPARE_FILE_HANDLES], the file handles DOS_INIT found DOS could still
; open: SOURCE_INIT's limit on open source files (less 2).
GET_SPARE_HANDLES:	mov	ax, word ptr ds:[SPARE_FILE_HANDLES]	;@11289
	retf	;@1128C
; FILE_GET_TIME: the date and time of the file BX (DOS 5700h).
FILE_GET_TIME:	mov	ax, 5700h	;@1128D
	int	21h	;@11290
	retf	;@11292
; GET_TIME: DOS's time (CH:CL:DH), AL the time separator.
GET_TIME:	mov	ah, 2Ch	;@11293
	int	21h	;@11295
	cld	;@11297
	mov	al, byte ptr ds:[COUNTRY_INFO+13]	;@11298
	retf	;@1129B
; GET_DATE: DOS's date as the country writes it: CH, CL, DH the three parts in the order of the
; country's date format (COUNTRY_INFO: 0 month, day, year; 1 day, month, year; 2 year, month,
; day), the year as two digits; AL the date separator.
GET_DATE:	mov	ah, 2Ah	;@1129C
	int	21h	;@1129E
	cld	;@112A0
	sub	cx, 76Ch	;@112A1
	cmp	cx, 64h	;@112A5
	jb	@@1	;@112A8
	sub	cx, 64h	;@112AA
@@1:	mov	ch, cl	;@112AD
	mov	cl, dh	;@112AF
	mov	dh, dl	;@112B1
	mov	ax, word ptr ds:[COUNTRY_INFO]	;@112B3
	cmp	ax, 2	;@112B6
	je	@@3	;@112B9
	cmp	ax, 1	;@112BB
	je	@@2	;@112BE
	mov	dl, ch	;@112C0
	mov	ch, cl	;@112C2
	mov	cl, dh	;@112C4
	mov	dh, dl	;@112C6
	jmp	short @@3	;@112C8
@@2:	xchg	ch, dh	;@112CA
@@3:	mov	al, byte ptr ds:[COUNTRY_INFO+11]	;@112CC
	retf	;@112CF
; DOS_OPEN, DOS_CREATE, DOS_CLOSE, DOS_READ, DOS_WRITE, DOS_SEEK, DOS_DELETE: the DOS file calls
; (handle in BX; DOS_OPEN and DOS_CREATE return the new handle in BX, DOS_CREATE with a normal
; attribute; DOS_READ and DOS_WRITE take the buffer at AX:DX, CX bytes; DOS_WRITE sets carry for a
; short write too).
DOS_OPEN:	mov	ah, 3Dh	;@112D0
	int	21h	;@112D2
	cld	;@112D4
	jb	@@1	;@112D5
	mov	bx, ax	;@112D7
@@1:	retf	;@112D9
DOS_CREATE:	xor	cx, cx	;@112DA
	mov	ah, 3Ch	;@112DC
	int	21h	;@112DE
	cld	;@112E0
	jb	@@1	;@112E1
	mov	bx, ax	;@112E3
@@1:	retf	;@112E5
DOS_CLOSE:	mov	ah, 3Eh	;@112E6
	int	21h	;@112E8
	cld	;@112EA
	retf	;@112EB
DOS_READ:	push	ds	;@112EC
	mov	ds, ax	;@112ED
	mov	ah, 3Fh	;@112EF
	int	21h	;@112F1
	cld	;@112F3
	pop	ds	;@112F4
	retf	;@112F5
DOS_WRITE:	push	ds	;@112F6
	mov	ds, ax	;@112F7
	mov	ah, 40h	;@112F9
	int	21h	;@112FB
	cld	;@112FD
	pop	ds	;@112FE
	jb	@@1	;@112FF
	cmp	ax, cx	;@11301
@@1:	retf	;@11303
DOS_SEEK:	mov	ah, 42h	;@11304
	int	21h	;@11306
	cld	;@11308
	retf	;@11309
DOS_DELETE:	mov	ah, 41h	;@1130A
	int	21h	;@1130C
	cld	;@1130E
	retf	;@1130F
; FIND_FIRST, FIND_NEXT: DOS's file search (the DTA at DI), the found name (DTA+1Eh, 14 bytes)
; copied down to the DTA's +17h (FIND_COMMON); carry when none.
FIND_FIRST:	push	di	;@11310
	push	dx	;@11311
	push	ds	;@11312
	push	ss	;@11313
	pop	ds	;@11314
	mov	dx, di	;@11315
	mov	ah, 1Ah	;@11317
	int	21h	;@11319
	pop	ds	;@1131B
	pop	dx	;@1131C
	mov	ah, 4Eh	;@1131D
	jmp	short FIND_COMMON	;@1131F
FIND_NEXT:	push	di	;@11321
	mov	dx, di	;@11322
	push	ss	;@11324
	pop	ds	;@11325
	mov	ah, 1Ah	;@11326
	int	21h	;@11328
	mov	ah, 4Fh	;@1132A
; FIND_COMMON: FIND_FIRST's and FIND_NEXT's tail: DOS search AH, then the found name (DTA+1Eh)
; copied to DTA+17h; carry kept.
FIND_COMMON:	int	21h	;@1132C
	cld	;@1132E
	pop	si	;@1132F
	mov	di, si	;@11330
	push	ss	;@11332
	pop	ds	;@11333
	push	ds	;@11334
	pop	es	;@11335
	pushf	;@11336
	add	di, 17h	;@11337
	add	si, 1Eh	;@1133A
	mov	cx, 7	;@1133D
	rep movsw	;@11340
	popf	;@11342
	retf	;@11343
; INCLUDE_PATHS_INIT: no include paths yet ([4E3Ah], [4E3Ch]).
INCLUDE_PATHS_INIT:	xor	ax, ax	;@11344
	mov	word ptr ds:[INCLUDE_PATH_HEAD], ax	;@11346
	mov	word ptr ds:[INCLUDE_PATH_TAIL], ax	;@11349
	retf	;@1134C
; ADD_INCLUDE_PATH: /i: add the directory at BX to the include path list.
ADD_INCLUDE_PATH:	mov	ax, 1	;@1134D
	mov	cx, ax	;@11350
	nosmart
	call	far ptr ALLOC_BLOCK	;@11352
	smart
	mov	es, ax	;@11357
	mov	si, bx	;@11359
	xor	cx, cx	;@1135B
@@1:	inc	cx	;@1135D
	inc	bx	;@1135E
	cmp	byte ptr [bx-1], 0	;@1135F
	jne	@@1	;@11363
	mov	word ptr es:[INCP_LENGTH], cx	;@11365
	mov	ax, cx	;@1136A
	mov	dx, es	;@1136C
	nosmart
	call	far ptr ALLOC_HANDLE	;@1136E
	smart
	rep movsb	;@11373
	mov	es, dx	;@11375
	mov	word ptr es:[INCP_NAME], ax	;@11377
	mov	cx, word ptr ds:[INCLUDE_PATH_TAIL]	;@1137B
	mov	word ptr es:[INCP_PREV], cx	;@1137F
	mov	word ptr es:[INCP_NEXT], 0	;@11384
	mov	dx, es	;@1138B
	mov	word ptr ds:[INCLUDE_PATH_TAIL], dx	;@1138D
	jcxz	@@2	;@11391
	push	ds	;@11393
	mov	ds, cx	;@11394
	mov	word ptr ds:[INCP_NEXT], dx	;@11396
	pop	ds	;@1139A
	retf	;@1139B
@@2:	mov	word ptr ds:[INCLUDE_PATH_HEAD], dx	;@1139C
	retf	;@113A0
; FIND_INCLUDE: find the include file named at BX (CX long) and return BX = 4E3Eh, the path to
; open: a name with a drive or directory (":", "\" or "/") is tried as given first, then its last
; part in each include directory (INCLUDE_PATH_HEAD, FIND_FIRST); a bare name is tried in the
; include directories only; when none is found 4E3Eh holds the name as given. Nothing is opened
; here.
FIND_INCLUDE:	push	bx	;@113A1
	push	cx	;@113A2
	push	ss	;@113A3
	pop	es	;@113A4
	mov	di, INCLUDE_PATH_TAIL+2	;@113A5
	mov	si, bx	;@113A8
	rep movsb	;@113AA
	mov	byte ptr [di], 0	;@113AC
	mov	bx, di	;@113AF
	mov	cx, word ptr ds:[INCLUDE_PATH_HEAD]	;@113B1
@@1:	cmp	bx, INCLUDE_PATH_TAIL+2	;@113B5
	je	@@2	;@113B9
	mov	al, byte ptr [bx-1]	;@113BB
	cmp	al, 3Ah	;@113BE
	je	@@3	;@113C0
	cmp	al, 5Ch	;@113C2
	je	@@3	;@113C4
	cmp	al, 2Fh	;@113C6
	je	@@3	;@113C8
	dec	bx	;@113CA
	jmp	@@1	;@113CB
@@2:	call	@@11	;@113CD
	jmp	short @@5	;@113D0
@@3:	call	@@11	;@113D2
@@4:	push	cx	;@113D5
	mov	dx, INCLUDE_PATH_TAIL+2	;@113D6
	mov	di, INCLUDE_PATH_TAIL+4Fh	;@113D9
	xor	cx, cx	;@113DC
	nosmart
	nosmart
	call	far ptr FIND_FIRST	;@113DE
	smart
	smart
	pop	cx	;@113E3
	jae	@@9	;@113E4
@@5:	jcxz	@@10	;@113E6
	mov	es, cx	;@113E8
	mov	ax, word ptr es:[INCP_NAME]	;@113EA
	push	es	;@113EE
	nosmart
	call	far ptr HANDLE_ADDRESS	;@113EF
	smart
	mov	bx, INCLUDE_PATH_TAIL+2	;@113F4
@@6:	mov	al, byte ptr es:[di]	;@113F7
	and	al, al	;@113FA
	je	@@7	;@113FC
	mov	byte ptr [bx], al	;@113FE
	inc	bx	;@11400
	inc	di	;@11401
	jmp	@@6	;@11402
@@7:	mov	di, INCLUDE_PATH_TAIL+42h	;@11404
@@8:	mov	al, byte ptr [di]	;@11407
	mov	byte ptr [bx], al	;@11409
	inc	bx	;@1140B
	inc	di	;@1140C
	and	al, al	;@1140D
	jne	@@8	;@1140F
	pop	es	;@11411
	mov	cx, word ptr es:[INCP_NEXT]	;@11412
	jmp	@@4	;@11417
@@9:	pop	ax	;@11419
	pop	ax	;@1141A
	mov	bx, INCLUDE_PATH_TAIL+2	;@1141B
	retf	;@1141E
@@10:	pop	cx	;@1141F
	pop	si	;@11420
	push	ss	;@11421
	pop	es	;@11422
	mov	di, INCLUDE_PATH_TAIL+2	;@11423
	mov	bx, di	;@11426
	rep movsb	;@11428
	xor	al, al	;@1142A
	stosb	;@1142C
	retf	;@1142D
@@11:	mov	di, INCLUDE_PATH_TAIL+42h	;@1142E
@@12:	mov	al, byte ptr [bx]	;@11431
	mov	byte ptr [di], al	;@11433
	inc	bx	;@11435
	inc	di	;@11436
	and	al, al	;@11437
	jne	@@12	;@11439
	ret	;@1143B
; SOURCE_INIT: the source reader set up for an assembly (from ASSEMBLE_INIT, before the first
; pass): no source current, no source records, buffered or open files; OPEN_FILES_LEFT the spare
; DOS handles less 2; SOURCE_PARAS_LEFT a quarter of HEAP_USED (at most 1200h paragraphs);
; SOURCE_READ_SIZE the bytes read into a buffer at a time (from that, at most 0FF1h paragraphs,
; less the 6-byte header).
SOURCE_INIT:	xor	ax, ax	;@1143C
	mov	word ptr ds:[SOURCE_STATE], ax	;@1143E
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax	;@11441
	mov	word ptr ds:[SOURCE_LIST_HEAD], ax	;@11444
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax	;@11447
	mov	word ptr ds:[SOURCE_POOL_LEFT], ax	;@1144A
	xor	ax, ax	;@1144D
	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], ax	;@1144F
	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], ax	;@11452
	xor	ax, ax	;@11455
	mov	word ptr ds:[OPEN_FILE_HEAD], ax	;@11457
	mov	word ptr ds:[OPEN_FILE_TAIL], ax	;@1145A
	push	cs	;@1145D
	call	GET_SPARE_HANDLES	;@1145E
	sub	ax, 2	;@11461
	mov	word ptr ds:[OPEN_FILES_LEFT], ax	;@11464
	push	cs	;@11467
	call	HEAP_FREE_PARAS	;@11468
	shr	ax, 1	;@1146B
	shr	ax, 1	;@1146D
	cmp	ax, 1200h	;@1146F
	jb	@@1	;@11472
	mov	ax, 1200h	;@11474
@@1:	mov	word ptr ds:[SOURCE_PARAS_LEFT], ax	;@11477
	cmp	ax, 0FF1h	;@1147A
	jb	@@2	;@1147D
	mov	ax, 0FF1h	;@1147F
@@2:	mov	cl, 4	;@11482
	shl	ax, cl	;@11484
	sub	ax, 6	;@11486
	mov	word ptr ds:[SOURCE_READ_SIZE], ax	;@11489
	retf	;@1148C
; BEGIN_SOURCE_FILE: begin reading the source file named at BX, the main file or an INCLUDE
; (DIR_INCLUDE), at once: it becomes the current source (READ_SOURCE_SEGMENT), the source being
; read so far its parent, whose place is kept to return to (PARENT_SOURCE_PLACE); positioned at
; line 0. In a later pass the record the earlier pass made at this place (FIND_EARLIER_SOURCE:
; same parent and parent line) is used again; else a new record (kind 0) is made and the file's
; time given to FAR_NOTE_DEPENDENCY (fatal code 5 when the time cannot be read), whose result is
; kept at SRC_FILE_INDEX (XREF_SOURCE_RECORD later puts the file's number there). AX = its record
; (formerly OPEN_MAIN_SOURCE).
BEGIN_SOURCE_FILE:	call	FIND_EARLIER_SOURCE	;@1148D
	jb	@@1	;@11490
	mov	word ptr ds:[READ_SOURCE_SEGMENT], cx	;@11492
	mov	word ptr ds:[SOURCE_LIST_TAIL], cx	;@11496
	xor	ax, ax	;@1149A
	mov	cx, ax	;@1149C
	mov	dx, ax	;@1149E
	call	SOURCE_SEEK_LINE	;@114A0
	jmp	short short @@2	;@114A3
@@1:	mov	di, bx	;@114A5
	push	ds	;@114A7
	pop	es	;@114A8
	xor	ax, ax	;@114A9
	mov	cx, 100h	;@114AB
	repne scasb	;@114AE
	neg	cx	;@114B0
	add	cx, 100h	;@114B2
	mov	ax, cx	;@114B6
	push	cs	;@114B8
	call	near ptr ALLOC_HANDLE	;@114B9
	mov	dx, cx	;@114BC
	mov	si, bx	;@114BE
	rep movsb	;@114C0
	mov	di, ax	;@114C2
	mov	bp, 3	;@114C4
	call	ALLOC_SOURCE_RECORD	;@114C7
	xor	bl, bl	;@114CA
	call	INIT_SOURCE_RECORD	;@114CC
	mov	word ptr ds:[READ_SOURCE_SEGMENT], dx	;@114CF
	xor	ax, ax	;@114D3
	mov	cx, ax	;@114D5
	mov	dx, ax	;@114D7
	call	SOURCE_SEEK_LINE	;@114D9
	mov	bx, word ptr es:[SRC_HANDLE]	;@114DC
	push	cs	;@114E1
	call	FILE_GET_TIME	;@114E2
	jb	@@3	;@114E5
	mov	bx, cx	;@114E7
	mov	ax, word ptr es:[SRC_NAME]	;@114E9
	mov	cl, byte ptr es:[SRC_NAME_LENGTH]	;@114ED
	dec	cl	;@114F2
	push	es	;@114F4
	call	far ptr FAR_NOTE_DEPENDENCY	;@114F5
	pop	es	;@114FA
	mov	word ptr es:[SRC_FILE_INDEX], ax	;@114FB
@@2:	call	PARENT_SOURCE_PLACE	;@114FF
	mov	ax, es	;@11502
	retf	;@11504
@@3:	mov	byte ptr ds:[FATAL_ERROR_CODE], 5	;@11505
	stc	;@1150A
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@1150B
	retf	;@1150F
; PUSH_SOURCE: a text source (kind 1: a macro expansion or generated lines) named at ES:DI (CX
; bytes), made the next source (NEXT_SOURCE) to receive the lines QUEUE_TEXT_LINE queues and to
; become current at START_QUEUED_TEXT, the current one kept to return to; COND_DEPTH and
; COND_TRUE_LEVEL are saved in it (+16h, +17h) for END_MACRO_SOURCE. In a later pass the earlier
; pass's record is used again, its old text freed.
PUSH_SOURCE:	mov	bx, es	;@11510
	mov	si, cx	;@11512
	call	FIND_EARLIER_SOURCE	;@11514
	jb	@@1	;@11517
	mov	word ptr ds:[NEXT_SOURCE], cx	;@11519
	mov	word ptr ds:[SOURCE_LIST_TAIL], cx	;@1151D
	call	FREE_SOURCE_BLOCKS	;@11521
	mov	byte ptr es:[SRC_KIND], 1	;@11524
	mov	word ptr es:[SRC_LINE], 0	;@1152A
	jmp	short short @@2	;@11531
@@1:	mov	ax, si	;@11533
	mov	cx, ax	;@11535
	mov	si, di	;@11537
	inc	ax	;@11539
	mov	dx, ax	;@1153A
	push	cs	;@1153C
	call	near ptr ALLOC_HANDLE	;@1153D
	push	ds	;@11540
	mov	ds, bx	;@11541
	rep movsb	;@11543
	pop	ds	;@11545
	mov	byte ptr es:[di], 0	;@11546
	mov	di, ax	;@1154A
	mov	bp, 2	;@1154C
	call	ALLOC_SOURCE_RECORD	;@1154F
	mov	bl, 1	;@11552
	call	INIT_SOURCE_RECORD	;@11554
	mov	word ptr ds:[NEXT_SOURCE], dx	;@11557
@@2:	call	TEXT_QUEUE_RESET	;@1155B
	call	PARENT_SOURCE_PLACE	;@1155E
	mov	al, byte ptr ds:[COND_DEPTH]	;@11561
	mov	byte ptr es:[SRC_FILE_INDEX], al	;@11564
	mov	al, byte ptr ds:[COND_TRUE_LEVEL]	;@11568
	mov	byte ptr es:[SRC_FILE_INDEX_HIGH], al	;@1156B
	retf	;@1156F
; QUEUE_TEXT_LINE: append the line at BX (ended by a carriage return, kept, with a line feed added
; after it) to the text of the source PUSH_SOURCE made (NEXT_SOURCE), in its chain of text blocks
; (a new block from TEXT_QUEUE_BLOCK, about 800h bytes or less, when the current one is full); the
; lines are assembled after START_QUEUED_TEXT.
QUEUE_TEXT_LINE:	mov	cx, 0FFFFh	;@11570
	mov	di, bx	;@11573
	mov	al, 0Dh	;@11575
	push	ds	;@11577
	pop	es	;@11578
	repne scasb	;@11579
	neg	cx	;@1157B
	mov	si, bx	;@1157D
@@1:	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]	;@1157F
	and	ax, ax	;@11582
	je	@@2	;@11584
	mov	es, ax	;@11586
	mov	di, word ptr es:[TBLK_END]	;@11588
	mov	ax, word ptr es:[TBLK_SIZE]	;@1158D
	sub	ax, di	;@11591
	cmp	ax, cx	;@11593
	jae	@@3	;@11595
	sub	cx, ax	;@11597
	add	word ptr es:[TBLK_END], ax	;@11599
	push	cx	;@1159E
	mov	cx, ax	;@1159F
	shr	cx, 1	;@115A1
	rep movsw	;@115A3
	rcl	cx, 1	;@115A5
	rep movsb	;@115A7
	pop	cx	;@115A9
	push	cx	;@115AA
	push	si	;@115AB
	call	TEXT_QUEUE_CLOSE	;@115AC
	pop	si	;@115AF
	pop	cx	;@115B0
@@2:	push	cx	;@115B1
	push	si	;@115B2
	mov	ax, 800h	;@115B3
	call	TEXT_QUEUE_BLOCK	;@115B6
	pop	si	;@115B9
	pop	cx	;@115BA
	jmp	@@1	;@115BB
@@3:	add	word ptr es:[TBLK_END], cx	;@115BD
	dec	cx	;@115C2
	shr	cx, 1	;@115C3
	rep movsw	;@115C5
	rcl	cx, 1	;@115C7
	rep movsb	;@115C9
	mov	al, 0Ah	;@115CB
	stosb	;@115CD
	retf	;@115CE
; START_QUEUED_TEXT: begin assembling the queued lines.
START_QUEUED_TEXT:	mov	ax, word ptr ds:[NEXT_SOURCE]	;@115CF
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax	;@115D2
	mov	es, ax	;@115D5
	push	es	;@115D7
	call	TEXT_QUEUE_TRIM	;@115D8
	pop	es	;@115DB
	call	SOURCE_RESET_BUFFER	;@115DC
	retf	;@115DF
; END_MACRO_SOURCE: EXITM: the current text source (a macro expansion) ended: the conditional
; state saved by PUSH_SOURCE restored (COND_DEPTH, COND_TRUE_LEVEL), its blocks freed and its
; parent made current; in a file, error 28h "Can't use this outside macro".
END_MACRO_SOURCE:	mov	es, word ptr ds:[READ_SOURCE_SEGMENT]	;@115E0
	test	byte ptr es:[SRC_KIND], 1	;@115E4
	je	@@1	;@115EA
	mov	al, byte ptr es:[SRC_FILE_INDEX]	;@115EC
	mov	byte ptr ds:[COND_DEPTH], al	;@115F0
	mov	al, byte ptr es:[SRC_FILE_INDEX_HIGH]	;@115F3
	mov	byte ptr ds:[COND_TRUE_LEVEL], al	;@115F7
	call	FREE_SOURCE_BLOCKS	;@115FA
	mov	cx, word ptr es:[SRC_PARENT]	;@115FD
	mov	word ptr ds:[READ_SOURCE_SEGMENT], cx	;@11602
	retf	;@11606
@@1:	mov	cx, 28h	;@11607
	jmp	ERROR_REPORT_FAR	;@1160A
; RECLAIM_SOURCE_BLOCK: RECLAIM_MEMORY's step: the oldest buffered source's buffer given back (not
; the one being
; read unless its block is over 20h); carry when there is none.
RECLAIM_SOURCE_BLOCK:	mov	cx, word ptr ds:[BUFFERED_SOURCE_HEAD]	;@1160D
	jcxz	@@3	;@11611
	mov	es, cx	;@11613
	cmp	cx, word ptr ds:[READ_SOURCE_SEGMENT]	;@11615
	je	@@2	;@11619
@@1:	call	RELEASE_SOURCE_BUFFER	;@1161B
	clc	;@1161E
	retf	;@1161F
@@2:	push	es	;@11620
	mov	es, word ptr es:[SRC_BLOCKS]	;@11621
	cmp	word ptr es:[TBLK_SIZE], 20h	;@11626
	pop	es	;@1162C
	ja	@@1	;@1162D
@@3:	stc	;@1162F
	retf	;@11630
; RECLAIM_SOURCE_POOL: RECLAIM_MEMORY's step: the unused rest of the source record pool
; (SOURCE_POOL_SEG, SOURCE_POOL_LEFT paragraphs) freed; carry when none is left (formerly
; RECLAIM_SOURCE_BUFFER).
RECLAIM_SOURCE_POOL:	mov	dx, word ptr ds:[SOURCE_POOL_LEFT]	;@11631
	and	dx, dx	;@11635
	je	@@1	;@11637
	mov	word ptr ds:[SOURCE_POOL_LEFT], 0	;@11639
	mov	ax, word ptr ds:[SOURCE_POOL_SEG]	;@1163F
	push	cs	;@11642
	call	near ptr FREE_BLOCK	;@11643
	clc	;@11646
	retf	;@11647
@@1:	stc	;@11648
	retf	;@11649
; CLOSE_ALL_SOURCES: every open source file closed (CLOSE_LRU_FILE until none is left), then every
; source record's text blocks freed (FREE_SOURCE_BLOCKS over SOURCE_LIST_HEAD).
CLOSE_ALL_SOURCES:	cmp	word ptr ds:[OPEN_FILE_HEAD], 0	;@1164A
	je	@@1	;@1164F
	call	CLOSE_LRU_FILE	;@11651
	jmp	CLOSE_ALL_SOURCES	;@11654
@@1:	mov	cx, word ptr ds:[SOURCE_LIST_HEAD]	;@11656
@@2:	jcxz	@@3	;@1165A
	mov	es, cx	;@1165C
	call	FREE_SOURCE_BLOCKS	;@1165E
	mov	cx, word ptr es:[SRC_NEXT]	;@11661
	jmp	@@2	;@11666
@@3:	retf	;@11668
; FAR_READ_CURRENT_LINE: the current source's next line read (READ_LINE, again while it asks).
FAR_READ_CURRENT_LINE:	mov	es, word ptr ds:[READ_SOURCE_SEGMENT]	;@11669
	mov	ax, word ptr es:[SRC_LINE]	;@1166D
	call	READ_LINE	;@11671
	jb	FAR_READ_CURRENT_LINE	;@11674
	retf	;@11676
; FAR_READ_SOURCE_LINE: the current source's place noted ([515Eh], [5152h]) and its next line read.
FAR_READ_SOURCE_LINE:	mov	ax, word ptr ds:[READ_SOURCE_SEGMENT]	;@11677
	mov	es, ax	;@1167A
	mov	word ptr ds:[LINE_SOURCE], ax	;@1167C
	mov	ax, word ptr es:[SRC_LINE]	;@1167F
	mov	word ptr ds:[SOURCE_LINE_NUMBER], ax	;@11683
	call	READ_LINE	;@11686
	jb	FAR_READ_SOURCE_LINE	;@11689
	retf	;@1168B
; FAR_SOURCE_DEPTH: a far entry for SOURCE_DEPTH on the current source.
FAR_SOURCE_DEPTH:	mov	es, word ptr ds:[READ_SOURCE_SEGMENT]	;@1168C
	call	SOURCE_DEPTH	;@11690
	retf	;@11693
; SET_SOURCE_INDEX: the source ES's file number (+16h) := AX.
SET_SOURCE_INDEX:	mov	word ptr es:[SRC_FILE_INDEX], ax	;@11694
	retf	;@11698
; SOURCE_FILE_LINE: the file place of the line AX of the source context DX (through the macro
; expansions it is inside, each giving its parent's line where it began): DX = ES = the file's
; source record and AX its line there, CX = its file number (SRC_FILE_INDEX); DX and CX 0 for none
; (the command line).
SOURCE_FILE_LINE:	mov	es, dx	;@11699
	mov	cx, dx	;@1169B
	jcxz	@@1	;@1169D
	test	byte ptr es:[SRC_KIND], 1	;@1169F
	jne	@@2	;@116A5
	mov	cx, word ptr es:[SRC_FILE_INDEX]	;@116A7
@@1:	retf	;@116AC
@@2:	mov	ax, word ptr es:[SRC_START_LINE]	;@116AD
	dec	ax	;@116B1
	mov	dx, word ptr es:[SRC_PARENT]	;@116B2
	jmp	SOURCE_FILE_LINE	;@116B7
; SOURCE_CONTEXT_NAME: the name of the source context DX (a file's or macro's): ES:DI its text, CX
; its length (with its 0), DL 1 for a text source (a macro) and 0 for a file; "Command line" (DL
; 0) for none.
SOURCE_CONTEXT_NAME:	mov	cx, dx	;@116B9
	jcxz	@@1	;@116BB
	mov	es, cx	;@116BD
	mov	ax, word ptr es:[SRC_NAME]	;@116BF
	mov	cl, byte ptr es:[SRC_NAME_LENGTH]	;@116C3
	xor	ch, ch	;@116C8
	mov	dl, byte ptr es:[SRC_KIND]	;@116CA
	and	dl, 1	;@116CF
	jmp	near ptr HANDLE_ADDRESS	;@116D2
@@1:	push	ss	;@116D5
	pop	es	;@116D6
	mov	di, COMMAND_LINE_TEXT	;@116D7
	xor	dl, dl	;@116DA
	retf	;@116DC
; SOURCE_GOTO_LINE: the source DX positioned at its line AX (SOURCE_SEEK_LINE, then FIND_LINE_END
; over the lines left), so that the next read gives that line again (for /z); DI:SI its file
; position.
SOURCE_GOTO_LINE:	mov	es, dx	;@116DD
	cmp	ax, word ptr es:[SRC_LINE]	;@116DF
	jb	@@4	;@116E4
	sub	ax, word ptr es:[SRC_LINE]	;@116E6
	push	ax	;@116EB
	mov	ax, word ptr es:[SRC_LINE]	;@116EC
	mov	dx, word ptr es:[SRC_FILE_POS]	;@116F0
	mov	cx, word ptr es:[SRC_FILE_POS+2]	;@116F5
	add	dx, word ptr es:[SRC_BUFFER_POS]	;@116FA
	adc	cx, 0	;@116FF
@@1:	call	SOURCE_SEEK_LINE	;@11702
	pop	cx	;@11705
	mov	ax, es	;@11706
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax	;@11708
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax	;@1170B
	mov	si, word ptr es:[SRC_BUFFER_POS]	;@1170E
	mov	ds, word ptr es:[SRC_BUFFER]	;@11713
	add	si, 6	;@11718
	mov	dx, cx	;@1171B
	jcxz	@@3	;@1171D
	push	dx	;@1171F
@@2:	push	cx	;@11720
	call	FIND_LINE_END	;@11721
	pop	cx	;@11724
	loop	@@2	;@11725
	pop	dx	;@11727
@@3:	sub	si, 6	;@11728
	push	ss	;@1172B
	pop	ds	;@1172C
	mov	es, word ptr ds:[READ_SOURCE_SEGMENT]	;@1172D
	add	word ptr es:[SRC_LINE], dx	;@11731
	mov	word ptr es:[SRC_BUFFER_POS], si	;@11736
	xor	di, di	;@1173B
	add	si, word ptr es:[SRC_FILE_POS]	;@1173D
	adc	di, word ptr es:[SRC_FILE_POS+2]	;@11742
	retf	;@11747
@@4:	push	ax	;@11748
	xor	ax, ax	;@11749
	mov	cx, ax	;@1174B
	mov	dx, ax	;@1174D
	jmp	@@1	;@1174F
; FAR_SET_SOURCE: the source DX made current (READ_SOURCE_SEGMENT, SOURCE_LIST_TAIL) at line AX
; and place DI:CX (a file position, or a text source's segment and offset; SOURCE_SEEK_LINE).
FAR_SET_SOURCE:	mov	es, dx	;@11751
	mov	dx, cx	;@11753
	mov	cx, di	;@11755
	call	SOURCE_SEEK_LINE	;@11757
	mov	ax, es	;@1175A
	mov	word ptr ds:[READ_SOURCE_SEGMENT], ax	;@1175C
	mov	word ptr ds:[SOURCE_LIST_TAIL], ax	;@1175F
	retf	;@11762
; FOR_EACH_SOURCE_FILE: the far routine at AX:SI called for every source file.
FOR_EACH_SOURCE_FILE:	mov	word ptr ds:[SOURCE_FILE_CALLBACK], si	;@11763
	mov	word ptr ds:[SOURCE_FILE_CALLBACK+2], ax	;@11767
	mov	cx, word ptr ds:[SOURCE_LIST_HEAD]	;@1176A
@@1:	jcxz	@@3	;@1176E
	mov	es, cx	;@11770
	test	byte ptr es:[SRC_KIND], 1	;@11772
	jne	@@2	;@11778
	push	es	;@1177A
	call	dword ptr ds:[SOURCE_FILE_CALLBACK]	;@1177B
	pop	es	;@1177F
@@2:	mov	cx, word ptr es:[SRC_NEXT]	;@11780
	jmp	@@1	;@11785
@@3:	retf	;@11787
; COMPARE_SOURCE_POSITIONS: compare two places in the source, each a context (DX, DI: a file or
; macro expansion, nested through +0Ch, its line at +4) and a line (AX, CX); for different
; contexts they are compared at their common depth.
COMPARE_SOURCE_POSITIONS:	cmp	dx, di	;@11788
	jne	@@2	;@1178A
	cmp	ax, cx	;@1178C
	retf	;@1178E
@@1:	cmp	dx, di	;@1178F
	retf	;@11791
@@2:	or	dx, dx	;@11792
	je	@@1	;@11794
	or	di, di	;@11796
	je	@@1	;@11798
	push	es	;@1179A
	push	si	;@1179B
	push	dx	;@1179C
	push	bx	;@1179D
	push	ax	;@1179E
	mov	si, dx	;@1179F
	mov	dx, ax	;@117A1
	mov	es, si	;@117A3
	call	SOURCE_DEPTH	;@117A5
	push	ax	;@117A8
	mov	es, di	;@117A9
	call	SOURCE_DEPTH	;@117AB
	pop	bx	;@117AE
	push	ax	;@117AF
	push	bx	;@117B0
@@3:	cmp	ax, bx	;@117B1
	je	@@5	;@117B3
	ja	@@4	;@117B5
	mov	es, si	;@117B7
	mov	si, word ptr es:[SRC_PARENT]	;@117B9
	mov	dx, word ptr es:[SRC_PARENT_LINE]	;@117BE
	dec	dx	;@117C3
	dec	bx	;@117C4
	jmp	@@3	;@117C5
@@4:	mov	es, di	;@117C7
	mov	di, word ptr es:[SRC_PARENT]	;@117C9
	mov	cx, word ptr es:[SRC_PARENT_LINE]	;@117CE
	dec	cx	;@117D3
	dec	ax	;@117D4
	jmp	@@3	;@117D5
@@5:	cmp	si, di	;@117D7
	je	@@6	;@117D9
	mov	es, si	;@117DB
	mov	si, word ptr es:[SRC_PARENT]	;@117DD
	mov	dx, word ptr es:[SRC_PARENT_LINE]	;@117E2
	dec	dx	;@117E7
	mov	es, di	;@117E8
	mov	di, word ptr es:[SRC_PARENT]	;@117EA
	mov	cx, word ptr es:[SRC_PARENT_LINE]	;@117EF
	dec	cx	;@117F4
	jmp	@@5	;@117F5
@@6:	pop	bx	;@117F7
	pop	ax	;@117F8
	cmp	dx, cx	;@117F9
	jne	@@7	;@117FB
	cmp	bx, ax	;@117FD
@@7:	pop	ax	;@117FF
	pop	bx	;@11800
	pop	dx	;@11801
	pop	si	;@11802
	pop	es	;@11803
	retf	;@11804
; READ_LINE: the next line of the source context ES into DI (CX at most), its line feed made a
; carriage return, reading the next block of the file when needed. In MASM51 mode (MODE_FLAGS
; 4000h clear) a line ending in "\" is joined to the next; a longer line gives "Line too long -
; truncating" (25h). At the end of a nested source (an included file, a macro) carry is set and
; its parent resumed at its place; at the end of the outermost one, "Unexpected end of file
; encountered" (4026h).
READ_LINE:	mov	ax, word ptr es:[SRC_BUFFER]	;@11805
	and	ax, ax	;@11809
	je	@@5	;@1180B
	mov	si, word ptr es:[SRC_BUFFER_POS]	;@1180D
	mov	ds, ax	;@11812
	push	ss	;@11814
	pop	es	;@11815
	mov	dx, di	;@11816
	add	si, 6	;@11818
@@1:	mov	bx, word ptr ds:[TBLK_END]	;@1181B
	sub	bx, si	;@1181F
	cmp	bx, cx	;@11821
	jb	@@8	;@11823
	mov	ah, 0Ah	;@11825
@@2:	lodsb	;@11827
	stosb	;@11828
	cmp	al, ah	;@11829
	loopne	@@2	;@1182B
	jne	@@11	;@1182D
@@3:	mov	byte ptr es:[di-1], 0Dh	;@1182F
	cmp	word ptr es:[di-3], 0D5Ch	;@11834
	je	@@7	;@1183A
	cmp	byte ptr es:[di-2], 5Ch	;@1183C
	je	@@6	;@11841
@@4:	sub	si, 6	;@11843
	mov	ax, ds	;@11846
	push	ss	;@11848
	pop	ds	;@11849
	mov	es, word ptr ds:[READ_SOURCE_SEGMENT]	;@1184A
	mov	word ptr es:[SRC_BUFFER], ax	;@1184E
	mov	word ptr es:[SRC_BUFFER_POS], si	;@11852
	inc	word ptr es:[SRC_LINE]	;@11857
	clc	;@1185C
	ret	;@1185D
@@5:	push	cx	;@1185E
	push	di	;@1185F
	call	SOURCE_NEXT_BLOCK	;@11860
	pop	di	;@11863
	pop	cx	;@11864
	jae	READ_LINE	;@11865
	jmp	short @@14	;@11867
@@6:	inc	di	;@11869
	dec	cx	;@1186A
@@7:	test	word ptr ss:[MODE_FLAGS], 4000h	;@1186B
	jne	@@4	;@11872
	sub	di, 3	;@11874
	cmp	di, dx	;@11877
	jb	@@4	;@11879
	jmp	short @@12	;@1187B
@@8:	and	bx, bx	;@1187D
	je	@@10	;@1187F
	xchg	cx, bx	;@11881
	mov	ah, 0Ah	;@11883
@@9:	lodsb	;@11885
	stosb	;@11886
	dec	bx	;@11887
	cmp	al, ah	;@11888
	loopne	@@9	;@1188A
	mov	cx, bx	;@1188C
	je	@@3	;@1188E
@@10:	push	cx	;@11890
	push	dx	;@11891
	call	NEXT_TEXT_BLOCK	;@11892
	pop	dx	;@11895
	pop	cx	;@11896
	jb	@@13	;@11897
	jcxz	@@11	;@11899
	jmp	@@1	;@1189B
@@11:	push	cx	;@1189E
	push	dx	;@1189F
	call	@@19	;@118A0
	pop	dx	;@118A3
	pop	cx	;@118A4
	jb	@@13	;@118A5
	jmp	@@3	;@118A7
@@12:	call	@@4	;@118A9
	add	cx, 3	;@118AC
	mov	ax, word ptr es:[SRC_LINE]	;@118AF
	jmp	READ_LINE	;@118B3
@@13:	push	ss	;@118B6
	pop	ds	;@118B7
@@14:	push	cx	;@118B8
	push	di	;@118B9
	mov	es, word ptr ds:[READ_SOURCE_SEGMENT]	;@118BA
	test	byte ptr es:[SRC_KIND], 1	;@118BE
	je	@@15	;@118C4
	call	FREE_SOURCE_BLOCKS	;@118C6
	jmp	short @@17	;@118C9
@@15:	call	UNLINK_SOURCE_BLOCK	;@118CB
	mov	cx, word ptr ds:[BUFFERED_SOURCE_HEAD]	;@118CE
	mov	dx, es	;@118D2
	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], dx	;@118D4
	mov	word ptr es:[SRC_BUFFERED_PREV], cx	;@118D8
	mov	word ptr es:[SRC_BUFFERED_NEXT], 0	;@118DD
	jcxz	@@16	;@118E4
	push	ds	;@118E6
	mov	ds, cx	;@118E7
	mov	word ptr ds:[SRC_BUFFERED_NEXT], dx	;@118E9
	pop	ds	;@118ED
	jmp	short @@17	;@118EE
@@16:	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx	;@118F0
@@17:	mov	bx, word ptr es:[SRC_PARENT]	;@118F4
	or	bx, bx	;@118F9
	je	@@18	;@118FB
	mov	ax, word ptr es:[SRC_PARENT_LINE]	;@118FD
	mov	dx, word ptr es:[SRC_PARENT_PLACE]	;@11901
	mov	cx, word ptr es:[SRC_PARENT_PLACE+2]	;@11906
	mov	word ptr ds:[READ_SOURCE_SEGMENT], bx	;@1190B
	mov	es, bx	;@1190F
	call	SOURCE_SEEK_LINE	;@11911
	pop	di	;@11914
	pop	cx	;@11915
	stc	;@11916
	ret	;@11917
@@18:	call	far ptr FAR_CHECK_OPEN_BLOCKS	;@11918
	mov	cx, 4026h	;@1191D
	jmp	ERROR_REPORT_FAR	;@11920
@@19:	mov	al, 0Ah	;@11923
	dec	di	;@11925
	stosb	;@11926
	mov	cx, 25h	;@11927
	push	ds	;@1192A
	push	si	;@1192B
	push	es	;@1192C
	push	di	;@1192D
	push	ss	;@1192E
	pop	ds	;@1192F
	push	cs	;@11930
	call	ERROR_REPORT_FAR	;@11931
	pop	di	;@11934
	pop	es	;@11935
	pop	si	;@11936
	pop	ds	;@11937
; FIND_LINE_END, NEXT_TEXT_BLOCK: the end of the line at DS:SI in a text block (its line feed);
; or the next block of a chained text.
FIND_LINE_END:	mov	cx, word ptr ds:[TBLK_END]	;@11938
	sub	cx, si	;@1193C
	je	@@2	;@1193E
	mov	ah, 0Ah	;@11940
@@1:	lodsb	;@11942
	cmp	al, ah	;@11943
	loopne	@@1	;@11945
	je	@@3	;@11947
@@2:	call	NEXT_TEXT_BLOCK	;@11949
	jae	FIND_LINE_END	;@1194C
@@3:	ret	;@1194E
NEXT_TEXT_BLOCK:	mov	cx, word ptr ds:[TBLK_NEXT]	;@1194F
	jcxz	@@1	;@11953
	mov	ds, cx	;@11955
	mov	si, 6	;@11957
	clc	;@1195A
	ret	;@1195B
@@1:	sub	si, 6	;@1195C
	push	ss	;@1195F
	pop	ds	;@11960
	push	es	;@11961
	push	di	;@11962
	mov	es, word ptr ss:[READ_SOURCE_SEGMENT]	;@11963
	mov	word ptr es:[SRC_BUFFER_POS], si	;@11968
	call	SOURCE_NEXT_BLOCK	;@1196D
	jb	@@2	;@11970
	mov	ds, word ptr es:[SRC_BLOCKS]	;@11972
	mov	si, 6	;@11977
	clc	;@1197A
@@2:	pop	di	;@1197B
	pop	es	;@1197C
	ret	;@1197D
; SOURCE_DEPTH: AX = how deep the source context ES is nested (its parents through +0Ch).
SOURCE_DEPTH:	xor	ax, ax	;@1197E
@@1:	mov	bx, word ptr es:[SRC_PARENT]	;@11980
	and	bx, bx	;@11985
	je	@@2	;@11987
	mov	es, bx	;@11989
	inc	ax	;@1198B
	jmp	@@1	;@1198C
@@2:	ret	;@1198E
; TEXT_QUEUE_RESET, TEXT_QUEUE_CLOSE, TEXT_QUEUE_TRIM, TEXT_QUEUE_BLOCK: building the chain of
; text blocks of the source ES (generated lines for QUEUE_TEXT_LINE, or a block read from a file
; by SOURCE_REOPEN), the block being filled at [4ECCh]: RESET aims the chain at the source ES's
; SRC_BLOCKS (nothing freed); CLOSE links the current block into the chain; TRIM frees the current
; block's unused end, links it and ends the chain; BLOCK allocates a new block for AX bytes after
; its 6-byte header, less when the largest free block is smaller (at least 2 paragraphs) (+2 its
; size, +4 the offset filled to).
TEXT_QUEUE_RESET:	mov	word ptr ds:[TEXT_QUEUE_SEG], 0	;@1198F
	mov	word ptr ds:[TEXT_QUEUE_PTR], 10h	;@11995
	mov	word ptr ds:[TEXT_QUEUE_PTR+2], es	;@1199B
	ret	;@1199F
TEXT_QUEUE_CLOSE:	les	di, dword ptr ds:[TEXT_QUEUE_PTR]	;@119A0
	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]	;@119A4
	stosw	;@119A7
	mov	word ptr ds:[TEXT_QUEUE_PTR+2], ax	;@119A8
	mov	word ptr ds:[TEXT_QUEUE_PTR], 0	;@119AB
	mov	word ptr ds:[TEXT_QUEUE_SEG], 0	;@119B1
	ret	;@119B7
TEXT_QUEUE_TRIM:	mov	ax, word ptr ds:[TEXT_QUEUE_SEG]	;@119B8
	and	ax, ax	;@119BB
	je	@@2	;@119BD
	mov	es, ax	;@119BF
	mov	ax, word ptr es:[TBLK_END]	;@119C1
	add	ax, 0Fh	;@119C5
	mov	cl, 4	;@119C8
	shr	ax, cl	;@119CA
	mov	dx, word ptr es:[TBLK_SIZE]	;@119CC
	shr	dx, cl	;@119D1
	sub	dx, ax	;@119D3
	je	@@1	;@119D5
	add	ax, word ptr ds:[TEXT_QUEUE_SEG]	;@119D7
	push	cs	;@119DB
	call	near ptr FREE_BLOCK	;@119DC
	shl	dx, cl	;@119DF
	sub	word ptr es:[TBLK_SIZE], dx	;@119E1
@@1:	call	TEXT_QUEUE_CLOSE	;@119E6
@@2:	les	di, dword ptr ds:[TEXT_QUEUE_PTR]	;@119E9
	xor	ax, ax	;@119ED
	stosw	;@119EF
	ret	;@119F0
TEXT_QUEUE_BLOCK:	add	ax, 15h	;@119F1
	mov	cl, 4	;@119F4
	shr	ax, cl	;@119F6
	push	ax	;@119F8
	push	cs	;@119F9
	call	LARGEST_FREE_BLOCK	;@119FA
	pop	cx	;@119FD
	cmp	ax, cx	;@119FE
	jb	@@1	;@11A00
	mov	ax, cx	;@11A02
@@1:	cmp	ax, 2	;@11A04
	jae	@@2	;@11A07
	mov	ax, 2	;@11A09
@@2:	mov	cx, ax	;@11A0C
	push	cs	;@11A0E
	call	near ptr ALLOC_BLOCK	;@11A0F
	mov	word ptr ds:[TEXT_QUEUE_SEG], ax	;@11A12
	mov	es, ax	;@11A15
	mov	ax, cx	;@11A17
	mov	cl, 4	;@11A19
	shl	ax, cl	;@11A1B
	mov	word ptr es:[TBLK_SIZE], ax	;@11A1D
	mov	word ptr es:[TBLK_END], 6	;@11A21
	ret	;@11A28
; FREE_SOURCE_BLOCKS, SOURCE_RESET_BUFFER: the source ES's chain of text blocks freed (SRC_BLOCKS
; and SRC_BUFFER cleared); or its reading set back to the start of its first text block
; (SRC_BUFFER := SRC_BLOCKS, offset 0).
FREE_SOURCE_BLOCKS:	xor	ax, ax	;@11A29
	mov	word ptr es:[SRC_BUFFER], ax	;@11A2B
	xchg	word ptr es:[SRC_BLOCKS], ax	;@11A2F
	push	es	;@11A34
@@1:	and	ax, ax	;@11A35
	je	@@2	;@11A37
	mov	es, ax	;@11A39
	push	word ptr es:[TBLK_NEXT]	;@11A3B
	mov	dx, word ptr es:[TBLK_SIZE]	;@11A40
	mov	cl, 4	;@11A45
	shr	dx, cl	;@11A47
	push	cs	;@11A49
	call	near ptr FREE_BLOCK	;@11A4A
	pop	ax	;@11A4D
	jmp	@@1	;@11A4E
@@2:	pop	es	;@11A50
	ret	;@11A51
SOURCE_RESET_BUFFER:	mov	ax, word ptr es:[SRC_BLOCKS]	;@11A52
	mov	word ptr es:[SRC_BUFFER], ax	;@11A56
	mov	word ptr es:[SRC_BUFFER_POS], 0	;@11A5A
	ret	;@11A61
; OPEN_SOURCE_FILE: (re)open the source context ES's file, closing another when too many are
; open: "Can't locate file".
OPEN_SOURCE_FILE:	test	byte ptr es:[SRC_KIND], 80h	;@11A62
	jne	@@2	;@11A68
	cmp	word ptr ds:[OPEN_FILES_LEFT], 0	;@11A6A
	jne	@@1	;@11A6F
	push	es	;@11A71
	call	CLOSE_LRU_FILE	;@11A72
	pop	es	;@11A75
@@1:	push	es	;@11A76
	mov	ax, word ptr es:[SRC_NAME]	;@11A77
	push	cs	;@11A7B
	call	near ptr HANDLE_ADDRESS	;@11A7C
	push	ds	;@11A7F
	push	es	;@11A80
	pop	ds	;@11A81
	mov	dx, di	;@11A82
	mov	al, 0	;@11A84
	push	cs	;@11A86
	call	DOS_OPEN	;@11A87
	pop	ds	;@11A8A
	pop	es	;@11A8B
	jb	@@6	;@11A8C
	mov	word ptr es:[SRC_HANDLE], bx	;@11A8E
	or	byte ptr es:[SRC_KIND], 80h	;@11A93
	dec	word ptr ds:[OPEN_FILES_LEFT]	;@11A99
	jmp	short @@3	;@11A9D
@@2:	call	UNLINK_OPEN_FILE	;@11A9F
@@3:	mov	cx, word ptr ds:[OPEN_FILE_TAIL]	;@11AA2
	mov	dx, es	;@11AA6
	mov	word ptr ds:[OPEN_FILE_TAIL], dx	;@11AA8
	mov	word ptr es:[SRC_OPEN_NEXT], cx	;@11AAC
	mov	word ptr es:[SRC_OPEN_PREV], 0	;@11AB1
	jcxz	@@4	;@11AB8
	push	ds	;@11ABA
	mov	ds, cx	;@11ABB
	mov	word ptr ds:[SRC_OPEN_PREV], dx	;@11ABD
	pop	ds	;@11AC1
	jmp	short @@5	;@11AC2
@@4:	mov	word ptr ds:[OPEN_FILE_HEAD], dx	;@11AC4
@@5:	ret	;@11AC8
@@6:	mov	di, es	;@11AC9
	mov	cx, 6024h	;@11ACB
	jmp	ERROR_REPORT_FAR	;@11ACE
; RELEASE_SOURCE_BUFFER: the source ES's buffer given up: its file position moved to the read
; point (SRC_FILE_POS += SRC_BUFFER_POS) so that it can be read again from there, the end-of-file
; bit (40h) cleared, its blocks freed and their paragraphs returned to SOURCE_PARAS_LEFT, and the
; source taken out of the list of buffered sources (into UNLINK_SOURCE_BLOCK) (formerly
; SOURCE_ADVANCE_POSITION).
RELEASE_SOURCE_BUFFER:	mov	ax, word ptr es:[SRC_BUFFER_POS]	;@11AD1
	add	word ptr es:[SRC_FILE_POS], ax	;@11AD5
	adc	word ptr es:[SRC_FILE_POS+2], 0	;@11ADA
	mov	word ptr es:[SRC_BUFFER_POS], 0	;@11AE0
	and	byte ptr es:[SRC_KIND], 0BFh	;@11AE7
	push	es	;@11AED
	mov	es, word ptr es:[SRC_BLOCKS]	;@11AEE
	mov	dx, word ptr es:[TBLK_SIZE]	;@11AF3
	pop	es	;@11AF8
	mov	cl, 4	;@11AF9
	shr	dx, cl	;@11AFB
	add	word ptr ds:[SOURCE_PARAS_LEFT], dx	;@11AFD
	call	FREE_SOURCE_BLOCKS	;@11B01
; UNLINK_SOURCE_BLOCK, UNLINK_OPEN_FILE: the source ES taken out of the list of buffered sources
; (+1Eh), or of open files (+22h).
UNLINK_SOURCE_BLOCK:	mov	dx, word ptr es:[SRC_BUFFERED_NEXT]	;@11B04
	mov	cx, word ptr es:[SRC_BUFFERED_PREV]	;@11B09
	jcxz	@@1	;@11B0E
	push	ds	;@11B10
	mov	ds, cx	;@11B11
	mov	word ptr ds:[SRC_BUFFERED_NEXT], dx	;@11B13
	pop	ds	;@11B17
	jmp	short @@2	;@11B18
@@1:	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx	;@11B1A
@@2:	and	dx, dx	;@11B1E
	je	@@3	;@11B20
	push	ds	;@11B22
	mov	ds, dx	;@11B23
	mov	word ptr ds:[SRC_BUFFERED_PREV], cx	;@11B25
	pop	ds	;@11B29
	jmp	short @@4	;@11B2A
@@3:	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], cx	;@11B2C
@@4:	ret	;@11B30
; CLOSE_LRU_FILE: close the least recently used source file (it is reopened when needed).
CLOSE_LRU_FILE:	mov	es, word ptr ds:[OPEN_FILE_HEAD]	;@11B31
	inc	word ptr ds:[OPEN_FILES_LEFT]	;@11B35
	and	byte ptr es:[SRC_KIND], 7Fh	;@11B39
	mov	bx, word ptr es:[SRC_HANDLE]	;@11B3F
	push	cs	;@11B44
	call	DOS_CLOSE	;@11B45
UNLINK_OPEN_FILE:	mov	dx, word ptr es:[SRC_OPEN_NEXT]	;@11B48
	mov	cx, word ptr es:[SRC_OPEN_PREV]	;@11B4D
	jcxz	@@1	;@11B52
	push	ds	;@11B54
	mov	ds, cx	;@11B55
	mov	word ptr ds:[SRC_OPEN_NEXT], dx	;@11B57
	pop	ds	;@11B5B
	jmp	short @@2	;@11B5C
@@1:	mov	word ptr ds:[OPEN_FILE_TAIL], dx	;@11B5E
@@2:	and	dx, dx	;@11B62
	je	@@3	;@11B64
	push	ds	;@11B66
	mov	ds, dx	;@11B67
	mov	word ptr ds:[SRC_OPEN_PREV], cx	;@11B69
	pop	ds	;@11B6D
	jmp	short @@4	;@11B6E
@@3:	mov	word ptr ds:[OPEN_FILE_HEAD], cx	;@11B70
@@4:	ret	;@11B74
; INIT_SOURCE_RECORD: a new source record at AX: its name handle DI, name length DL (with its 0)
; and kind BL; its parent the current source (READ_SOURCE_SEGMENT, with that one's line and
; SOURCE_LINE_NUMBER+1 noted); linked into the source list after SOURCE_LIST_TAIL and made the
; tail. DX = ES = the record.
INIT_SOURCE_RECORD:	mov	ds, ax	;@11B75
	mov	byte ptr ds:[SRC_NAME_LENGTH], dl	;@11B77
	mov	word ptr ds:[SRC_NAME], di	;@11B7B
	mov	byte ptr ds:[SRC_KIND], bl	;@11B7F
	mov	dx, ax	;@11B83
	xor	ax, ax	;@11B85
	mov	word ptr ds:[SRC_LINE], ax	;@11B87
	mov	word ptr ds:[SRC_BLOCKS], ax	;@11B8A
	mov	word ptr ds:[SRC_PARENT_LINE], ax	;@11B8D
	mov	cx, word ptr ss:[READ_SOURCE_SEGMENT]	;@11B90
	mov	word ptr ds:[SRC_PARENT], cx	;@11B95
	jcxz	@@1	;@11B99
	mov	es, cx	;@11B9B
	mov	ax, word ptr es:[SRC_LINE]	;@11B9D
	mov	word ptr ds:[SRC_PARENT_LINE], ax	;@11BA1
	mov	ax, word ptr ss:[SOURCE_LINE_NUMBER]	;@11BA4
	inc	ax	;@11BA8
	mov	word ptr ds:[SRC_START_LINE], ax	;@11BA9
@@1:	mov	ax, ds	;@11BAC
	mov	es, ax	;@11BAE
	push	ss	;@11BB0
	pop	ds	;@11BB1
	mov	cx, word ptr ds:[SOURCE_LIST_TAIL]	;@11BB2
	jcxz	@@2	;@11BB6
	push	ds	;@11BB8
	mov	ds, cx	;@11BB9
	mov	cx, word ptr ds:[SRC_NEXT]	;@11BBB
	mov	word ptr ds:[SRC_NEXT], dx	;@11BBF
	pop	ds	;@11BC3
	jmp	short @@3	;@11BC4
@@2:	mov	cx, word ptr ds:[SOURCE_LIST_HEAD]	;@11BC6
	mov	word ptr ds:[SOURCE_LIST_HEAD], dx	;@11BCA
@@3:	mov	word ptr es:[SRC_NEXT], cx	;@11BCE
	mov	word ptr ds:[SOURCE_LIST_TAIL], dx	;@11BD3
	ret	;@11BD7
; PARENT_SOURCE_PLACE: the source ES's SRC_PARENT_PLACE (+6, +8) set to where its parent was
; reading: a text parent's offset and segment, or a file parent's file position at its read point
; (0 without a parent), for READ_LINE to return to; the parent's line is kept by
; INIT_SOURCE_RECORD.
PARENT_SOURCE_PLACE:	mov	cx, word ptr es:[SRC_PARENT]	;@11BD8
	xor	ax, ax	;@11BDD
	jcxz	@@3	;@11BDF
	push	es	;@11BE1
	mov	es, cx	;@11BE2
	mov	ax, word ptr es:[SRC_BUFFER_POS]	;@11BE4
	test	byte ptr es:[SRC_KIND], 1	;@11BE8
	je	@@1	;@11BEE
	mov	cx, word ptr es:[SRC_BUFFER]	;@11BF0
	jmp	short @@2	;@11BF5
@@1:	xor	cx, cx	;@11BF7
	add	ax, word ptr es:[SRC_FILE_POS]	;@11BF9
	adc	cx, word ptr es:[SRC_FILE_POS+2]	;@11BFE
@@2:	pop	es	;@11C03
@@3:	mov	word ptr es:[SRC_PARENT_PLACE], ax	;@11C04
	mov	word ptr es:[SRC_PARENT_PLACE+2], cx	;@11C08
	ret	;@11C0D
; SOURCE_SEEK_LINE, SOURCE_NEXT_BLOCK, SOURCE_REOPEN_AT, SOURCE_REOPEN: the source ES positioned
; at line AX and place CX:DX (a file position; for a text source its segment and offset): within
; the buffer when it holds that place, else the file (re)opened ("Can't locate file" when it
; cannot be: OPEN_SOURCE_FILE), sought and a block of up to SOURCE_READ_SIZE read (fatal code 5
; when the seek or read fails; at the end of the file a line feed added and SRC_KIND 40h set), the
; block's paragraphs taken from SOURCE_PARAS_LEFT (the buffers first in BUFFERED_SOURCE_HEAD's
; list released while short) and the source made the newest buffered one. SOURCE_NEXT_BLOCK reads
; the next block from the read point; carry for a text source or after the end of the file.
; SOURCE_REOPEN_AT first gives up the old buffer.
SOURCE_SEEK_LINE:	mov	word ptr es:[SRC_LINE], ax	;@11C0E
	test	byte ptr es:[SRC_KIND], 1	;@11C12
	jne	@@1	;@11C18
	cmp	word ptr es:[SRC_BLOCKS], 0	;@11C1A
	je	SOURCE_REOPEN	;@11C20
	mov	si, dx	;@11C22
	mov	di, cx	;@11C24
	sub	si, word ptr es:[SRC_FILE_POS]	;@11C26
	sbb	di, word ptr es:[SRC_FILE_POS+2]	;@11C2B
	jb	SOURCE_REOPEN_AT	;@11C30
	and	di, di	;@11C32
	jne	SOURCE_REOPEN_AT	;@11C34
	push	es	;@11C36
	mov	es, word ptr es:[SRC_BLOCKS]	;@11C37
	mov	ax, word ptr es:[TBLK_END]	;@11C3C
	sub	ax, 6	;@11C40
	cmp	si, ax	;@11C43
	pop	es	;@11C45
	jae	SOURCE_REOPEN_AT	;@11C46
	mov	word ptr es:[SRC_BUFFER_POS], si	;@11C48
	ret	;@11C4D
@@1:	mov	word ptr es:[SRC_BUFFER], cx	;@11C4E
	mov	word ptr es:[SRC_BUFFER_POS], dx	;@11C53
	ret	;@11C58
SOURCE_NEXT_BLOCK:	test	byte ptr es:[SRC_KIND], 41h	;@11C59
	jne	@@1	;@11C5F
	mov	dx, word ptr es:[SRC_FILE_POS]	;@11C61
	mov	cx, word ptr es:[SRC_FILE_POS+2]	;@11C66
	add	dx, word ptr es:[SRC_BUFFER_POS]	;@11C6B
	adc	cx, 0	;@11C70
	call	@@2	;@11C73
	clc	;@11C76
	ret	;@11C77
@@1:	stc	;@11C78
	ret	;@11C79
@@2:	cmp	word ptr es:[SRC_BLOCKS], 0	;@11C7A
	je	SOURCE_REOPEN	;@11C80
SOURCE_REOPEN_AT:	push	cx	;@11C82
	push	dx	;@11C83
	call	RELEASE_SOURCE_BUFFER	;@11C84
	pop	dx	;@11C87
	pop	cx	;@11C88
SOURCE_REOPEN:	mov	word ptr es:[SRC_FILE_POS], dx	;@11C89
	mov	word ptr es:[SRC_FILE_POS+2], cx	;@11C8E
	call	TEXT_QUEUE_RESET	;@11C93
	call	OPEN_SOURCE_FILE	;@11C96
	xor	al, al	;@11C99
	mov	bx, word ptr es:[SRC_HANDLE]	;@11C9B
	mov	dx, word ptr es:[SRC_FILE_POS]	;@11CA0
	mov	cx, word ptr es:[SRC_FILE_POS+2]	;@11CA5
	push	cs	;@11CAA
	call	DOS_SEEK	;@11CAB
	jb	@@2	;@11CAE
	mov	bx, word ptr es:[SRC_HANDLE]	;@11CB0
	mov	si, word ptr es:[SRC_FILE_POS]	;@11CB5
	push	es	;@11CBA
	mov	ax, word ptr ds:[SOURCE_READ_SIZE]	;@11CBB
	push	bx	;@11CBE
	push	si	;@11CBF
	call	TEXT_QUEUE_BLOCK	;@11CC0
	pop	si	;@11CC3
	pop	bx	;@11CC4
	mov	es, word ptr ds:[TEXT_QUEUE_SEG]	;@11CC5
	mov	cx, word ptr es:[TBLK_SIZE]	;@11CC9
	sub	cx, 6	;@11CCE
	mov	ax, es	;@11CD1
	mov	dx, 6	;@11CD3
	cmp	cx, 1000h	;@11CD6
	jb	@@1	;@11CDA
	add	cx, si	;@11CDC
	and	cx, 0F000h	;@11CDE
	sub	cx, si	;@11CE2
@@1:	push	cs	;@11CE4
	call	DOS_READ	;@11CE5
	jae	@@3	;@11CE8
@@2:	mov	byte ptr ds:[FATAL_ERROR_CODE], 5	;@11CEA
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@11CEF
	retf	;@11CF3
@@3:	mov	si, ax	;@11CF4
	add	si, 6	;@11CF6
	mov	word ptr es:[TBLK_END], si	;@11CF9
	or	ax, ax	;@11CFE
	je	@@4	;@11D00
	cmp	ax, cx	;@11D02
	je	@@7	;@11D04
@@4:	mov	byte ptr es:[si], 0Ah	;@11D06
	inc	word ptr es:[TBLK_END]	;@11D0A
	pop	es	;@11D0F
	or	byte ptr es:[SRC_KIND], 40h	;@11D10
	call	UNLINK_OPEN_FILE	;@11D16
	mov	cx, word ptr ds:[OPEN_FILE_HEAD]	;@11D19
	mov	dx, es	;@11D1D
	mov	word ptr ds:[OPEN_FILE_HEAD], dx	;@11D1F
	mov	word ptr es:[SRC_OPEN_PREV], cx	;@11D23
	mov	word ptr es:[SRC_OPEN_NEXT], 0	;@11D28
	jcxz	@@5	;@11D2F
	push	ds	;@11D31
	mov	ds, cx	;@11D32
	mov	word ptr ds:[SRC_OPEN_NEXT], dx	;@11D34
	pop	ds	;@11D38
	jmp	short @@6	;@11D39
@@5:	mov	word ptr ds:[OPEN_FILE_TAIL], dx	;@11D3B
@@6:	jmp	short @@8	;@11D3F
@@7:	pop	es	;@11D41
	and	byte ptr es:[SRC_KIND], 0BFh	;@11D42
@@8:	push	es	;@11D48
	call	TEXT_QUEUE_TRIM	;@11D49
	pop	es	;@11D4C
	call	SOURCE_RESET_BUFFER	;@11D4D
	push	es	;@11D50
	mov	es, word ptr es:[SRC_BLOCKS]	;@11D51
	mov	ax, word ptr es:[TBLK_SIZE]	;@11D56
	mov	cl, 4	;@11D5A
	shr	ax, cl	;@11D5C
@@9:	cmp	word ptr ds:[SOURCE_PARAS_LEFT], ax	;@11D5E
	jb	@@12	;@11D62
	sub	word ptr ds:[SOURCE_PARAS_LEFT], ax	;@11D64
	pop	es	;@11D68
	mov	cx, word ptr ds:[BUFFERED_SOURCE_TAIL]	;@11D69
	mov	dx, es	;@11D6D
	mov	word ptr ds:[BUFFERED_SOURCE_TAIL], dx	;@11D6F
	mov	word ptr es:[SRC_BUFFERED_NEXT], cx	;@11D73
	mov	word ptr es:[SRC_BUFFERED_PREV], 0	;@11D78
	jcxz	@@10	;@11D7F
	push	ds	;@11D81
	mov	ds, cx	;@11D82
	mov	word ptr ds:[SRC_BUFFERED_PREV], dx	;@11D84
	pop	ds	;@11D88
	jmp	short @@11	;@11D89
@@10:	mov	word ptr ds:[BUFFERED_SOURCE_HEAD], dx	;@11D8B
@@11:	ret	;@11D8F
@@12:	push	ax	;@11D90
	mov	es, word ptr ds:[BUFFERED_SOURCE_HEAD]	;@11D91
	call	RELEASE_SOURCE_BUFFER	;@11D95
	pop	ax	;@11D98
	jmp	@@9	;@11D99
; ALLOC_SOURCE_RECORD: AX = a block of BP paragraphs for a source record (3 for a file, 2 for a
; text source), carved from the source record pool (SOURCE_POOL_SEG; when it has too few left, its
; rest freed and a new pool of up to 200h paragraphs allocated) (formerly SOURCE_BUFFER_ALLOC).
ALLOC_SOURCE_RECORD:	cmp	word ptr ds:[SOURCE_POOL_LEFT], bp	;@11D9B
	jae	@@2	;@11D9F
	push	dx	;@11DA1
	mov	dx, word ptr ds:[SOURCE_POOL_LEFT]	;@11DA2
	and	dx, dx	;@11DA6
	je	@@1	;@11DA8
	mov	word ptr ds:[SOURCE_POOL_LEFT], 0	;@11DAA
	mov	ax, word ptr ds:[SOURCE_POOL_SEG]	;@11DB0
	push	cs	;@11DB3
	call	near ptr FREE_BLOCK	;@11DB4
@@1:	pop	dx	;@11DB7
	mov	ax, bp	;@11DB8
	mov	cx, 200h	;@11DBA
	push	cs	;@11DBD
	call	near ptr ALLOC_BLOCK	;@11DBE
	mov	word ptr ds:[SOURCE_POOL_LEFT], cx	;@11DC1
	mov	word ptr ds:[SOURCE_POOL_SEG], ax	;@11DC5
@@2:	mov	ax, word ptr ds:[SOURCE_POOL_SEG]	;@11DC8
	add	word ptr ds:[SOURCE_POOL_SEG], bp	;@11DCB
	sub	word ptr ds:[SOURCE_POOL_LEFT], bp	;@11DCF
	ret	;@11DD3
; FIND_EARLIER_SOURCE: in a later pass, the source record the earlier pass made at this place: ES
; = CX = the record after SOURCE_LIST_TAIL whose parent is the current source and whose parent
; line is its current line; carry in the first pass, with no current source, or when there is none
; (formerly NOTE_INCLUDE_PLACE).
FIND_EARLIER_SOURCE:	test	byte ptr ds:[PASS_FLAGS], 0Fh	;@11DD4
	je	@@2	;@11DD9
	mov	cx, word ptr ds:[READ_SOURCE_SEGMENT]	;@11DDB
	jcxz	@@2	;@11DDF
	mov	es, cx	;@11DE1
	mov	dx, cx	;@11DE3
	mov	ax, word ptr es:[SRC_LINE]	;@11DE5
	mov	es, word ptr ds:[SOURCE_LIST_TAIL]	;@11DE9
@@1:	mov	cx, word ptr es:[SRC_NEXT]	;@11DED
	jcxz	@@2	;@11DF2
	mov	es, cx	;@11DF4
	cmp	ax, word ptr es:[SRC_PARENT_LINE]	;@11DF6
	jne	@@1	;@11DFB
	cmp	dx, word ptr es:[SRC_PARENT]	;@11DFD
	jne	@@1	;@11E02
	ret	;@11E04
@@2:	stc	;@11E05
	ret	;@11E06
; ERRORS_INIT: no errors recorded ([4EDAh] on).
ERRORS_INIT:	xor	ax, ax	;@11E07
	mov	word ptr ds:[ERROR_LIST_HEAD], ax	;@11E09
	mov	word ptr ds:[ERROR_LIST_TAIL], ax	;@11E0C
	mov	word ptr ds:[ERROR_MERGE_POS], ax	;@11E0F
	mov	word ptr ds:[NEXT_LISTED_ERROR], ax	;@11E12
	mov	word ptr ds:[RECORDED_ERROR_COUNT], ax	;@11E15
	mov	word ptr ds:[RECORDED_MESSAGE_COUNT], ax	;@11E18
	retf	;@11E1B
; DROP_PASS_ERRORS: before another pass (after OBJ_NEXT_PASS), the errors recorded so far removed
; (unlinked, freed, RECORDED_ERROR_COUNT less 1 each), except fatal ones (4000h), those with no
; source (ERR_SOURCE 0) and codes 17h "Symbol already defined", 2Ah "Symbol already different
; kind", 3Bh "User generated error", 73h, 79h "Reserved word used as symbol" and 8Bh "Module is
; pass dependent"; then ERRORS_REWIND (formerly REPORT_PASS_ERRORS).
DROP_PASS_ERRORS:	mov	ax, word ptr ds:[ERROR_LIST_HEAD]	;@11E1C
@@1:	and	ax, ax	;@11E1F
	jne	@@2	;@11E21
	jmp	ERRORS_REWIND	;@11E23
@@2:	mov	es, ax	;@11E26
	push	word ptr es:[ERR_NEXT]	;@11E28
	mov	cx, word ptr es:[ERR_CODE]	;@11E2D
	test	cx, 4000h	;@11E32
	jne	@@7	;@11E36
	and	cx, 7FFh	;@11E38
	cmp	cx, 8Bh	;@11E3C
	je	@@7	;@11E40
	cmp	cx, 73h	;@11E42
	je	@@7	;@11E45
	cmp	cx, 79h	;@11E47
	je	@@7	;@11E4A
	cmp	cx, 2Ah	;@11E4C
	je	@@7	;@11E4F
	cmp	cx, 17h	;@11E51
	je	@@7	;@11E54
	cmp	cx, 3Bh	;@11E56
	je	@@7	;@11E59
	cmp	word ptr es:[ERR_SOURCE], 0	;@11E5B
	je	@@7	;@11E61
	push	ax	;@11E63
	mov	dx, word ptr es:[ERR_PREV]	;@11E64
	mov	cx, word ptr es:[ERR_NEXT]	;@11E69
	jcxz	@@3	;@11E6E
	push	ds	;@11E70
	mov	ds, cx	;@11E71
	mov	word ptr ds:[ERR_PREV], dx	;@11E73
	pop	ds	;@11E77
	jmp	short @@4	;@11E78
@@3:	mov	word ptr ds:[ERROR_LIST_TAIL], dx	;@11E7A
@@4:	and	dx, dx	;@11E7E
	je	@@5	;@11E80
	push	ds	;@11E82
	mov	ds, dx	;@11E83
	mov	word ptr ds:[ERR_NEXT], cx	;@11E85
	pop	ds	;@11E89
	jmp	short @@6	;@11E8A
@@5:	mov	word ptr ds:[ERROR_LIST_HEAD], cx	;@11E8C
@@6:	pop	ax	;@11E90
	mov	dx, 1	;@11E91
	push	cs	;@11E94
	call	near ptr FREE_BLOCK	;@11E95
	dec	word ptr ds:[RECORDED_ERROR_COUNT]	;@11E98
@@7:	pop	ax	;@11E9C
	jmp	@@1	;@11E9D
; ERROR_REPORT_FAR: record the error CX for the current line (DI, DX its operands): an error
; record in the list at 4EDAh/4EDCh, or in a later pass merged in by place, replacing the same
; error recorded there before; a fatal error (4000h) is always recorded, otherwise it is dropped
; when the line has a forward reference pending (LINE_STATUS_FLAGS bit 0) or, for an error (not a
; warning, 8000h), when the line already has one (LINE_STATUS_FLAGS 4) and MULTERRS is off
; (MODE_FLAGS 200h); a fatal error then ends the assembly (FATAL_ERROR_CODE 0Ah, back to
; FATAL_EXIT_SP with carry).
ERROR_REPORT_FAR:	test	cx, 4000h	;@11E9F
	jne	@@3	;@11EA3
	test	cx, 8000h	;@11EA5
	jne	@@1	;@11EA9
	test	word ptr ds:[MODE_FLAGS], 200h	;@11EAB
	jne	@@1	;@11EB1
	test	byte ptr ds:[LINE_STATUS_FLAGS], 4	;@11EB3
	je	@@1	;@11EB8
	retf	;@11EBA
@@1:	test	byte ptr ds:[LINE_STATUS_FLAGS], 1	;@11EBB
	je	@@2	;@11EC0
	retf	;@11EC2
@@2:	test	cx, 8000h	;@11EC3
	jne	@@3	;@11EC7
	or	byte ptr ds:[LINE_STATUS_FLAGS], 4	;@11EC9
@@3:	push	es	;@11ECE
	push	ax	;@11ECF
	push	si	;@11ED0
	mov	ax, 1	;@11ED1
	push	cx	;@11ED4
	mov	cx, ax	;@11ED5
	push	cs	;@11ED7
	call	near ptr ALLOC_BLOCK	;@11ED8
	pop	cx	;@11EDB
	mov	es, ax	;@11EDC
	mov	word ptr es:[ERR_CODE], cx	;@11EDE
	mov	word ptr es:[ERR_ARG], di	;@11EE3
	mov	word ptr es:[ERR_ARG2], dx	;@11EE8
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@11EED
	mov	word ptr es:[ERR_LINE], ax	;@11EF0
	mov	ax, word ptr ds:[LINE_SOURCE]	;@11EF4
	mov	word ptr es:[ERR_SOURCE], ax	;@11EF7
	test	byte ptr ds:[PASS_FLAGS], 0Fh	;@11EFB
	jne	@@6	;@11F00
	mov	cx, word ptr ds:[ERROR_LIST_TAIL]	;@11F02
	mov	dx, es	;@11F06
	mov	word ptr ds:[ERROR_LIST_TAIL], dx	;@11F08
	mov	word ptr es:[ERR_PREV], cx	;@11F0C
	mov	word ptr es:[ERR_NEXT], 0	;@11F11
	jcxz	@@4	;@11F18
	push	ds	;@11F1A
	mov	ds, cx	;@11F1B
	mov	word ptr ds:[ERR_NEXT], dx	;@11F1D
	pop	ds	;@11F21
	jmp	short @@5	;@11F22
@@4:	mov	word ptr ds:[ERROR_LIST_HEAD], dx	;@11F24
@@5:	call	COUNT_ERROR	;@11F28
	jmp	@@19	;@11F2B
@@6:	mov	bx, es	;@11F2E
@@7:	mov	ax, word ptr ds:[ERROR_MERGE_POS]	;@11F30
@@8:	and	ax, ax	;@11F33
	je	@@14	;@11F35
	mov	es, bx	;@11F37
	mov	cx, word ptr es:[ERR_LINE]	;@11F39
	mov	di, word ptr es:[ERR_SOURCE]	;@11F3E
	mov	es, ax	;@11F43
	mov	ax, word ptr es:[ERR_LINE]	;@11F45
	mov	dx, word ptr es:[ERR_SOURCE]	;@11F49
	push	cs	;@11F4E
	call	COMPARE_SOURCE_POSITIONS	;@11F4F
	ja	@@14	;@11F52
	mov	ax, word ptr es:[ERR_NEXT]	;@11F54
	mov	word ptr ds:[ERROR_MERGE_POS], ax	;@11F58
	jne	@@8	;@11F5B
	mov	ax, word ptr es:[ERR_CODE]	;@11F5D
	mov	dx, word ptr es:[ERR_ARG]	;@11F61
	mov	cx, es	;@11F66
	mov	es, bx	;@11F68
	cmp	ax, word ptr es:[ERR_CODE]	;@11F6A
	jne	@@7	;@11F6F
	test	ax, 1800h	;@11F71
	je	@@9	;@11F74
	cmp	dx, word ptr es:[ERR_ARG]	;@11F76
	jne	@@7	;@11F7B
@@9:	mov	es, cx	;@11F7D
	mov	dx, word ptr es:[ERR_PREV]	;@11F7F
	mov	cx, word ptr es:[ERR_NEXT]	;@11F84
	jcxz	@@10	;@11F89
	push	ds	;@11F8B
	mov	ds, cx	;@11F8C
	mov	word ptr ds:[ERR_PREV], dx	;@11F8E
	pop	ds	;@11F92
	jmp	short @@11	;@11F93
@@10:	mov	word ptr ds:[ERROR_LIST_TAIL], dx	;@11F95
@@11:	and	dx, dx	;@11F99
	je	@@12	;@11F9B
	push	ds	;@11F9D
	mov	ds, dx	;@11F9E
	mov	word ptr ds:[ERR_NEXT], cx	;@11FA0
	pop	ds	;@11FA4
	jmp	short @@13	;@11FA5
@@12:	mov	word ptr ds:[ERROR_LIST_HEAD], cx	;@11FA7
@@13:	mov	ax, es	;@11FAB
	mov	dx, 1	;@11FAD
	push	cs	;@11FB0
	call	near ptr FREE_BLOCK	;@11FB1
@@14:	mov	cx, word ptr ds:[ERROR_MERGE_POS]	;@11FB4
	mov	es, bx	;@11FB8
	mov	dx, es	;@11FBA
	jcxz	@@15	;@11FBC
	push	ds	;@11FBE
	mov	ds, cx	;@11FBF
	mov	ax, word ptr ds:[ERR_PREV]	;@11FC1
	mov	word ptr ds:[ERR_PREV], dx	;@11FC4
	pop	ds	;@11FC8
	jmp	short @@16	;@11FC9
@@15:	mov	ax, word ptr ds:[ERROR_LIST_TAIL]	;@11FCB
	mov	word ptr ds:[ERROR_LIST_TAIL], dx	;@11FCE
@@16:	and	ax, ax	;@11FD2
	je	@@17	;@11FD4
	push	ds	;@11FD6
	mov	ds, ax	;@11FD7
	mov	word ptr ds:[ERR_NEXT], dx	;@11FD9
	pop	ds	;@11FDD
	jmp	short @@18	;@11FDE
@@17:	mov	word ptr ds:[ERROR_LIST_HEAD], dx	;@11FE0
@@18:	mov	word ptr es:[ERR_PREV], ax	;@11FE4
	mov	word ptr es:[ERR_NEXT], cx	;@11FE8
	call	COUNT_ERROR	;@11FED
@@19:	mov	ax, word ptr ds:[ERROR_LIST_HEAD]	;@11FF0
	mov	word ptr ds:[NEXT_LISTED_ERROR], ax	;@11FF3
	test	word ptr es:[ERR_CODE], 4000h	;@11FF6
	je	@@20	;@11FFD
	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Ah	;@11FFF
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@12004
	stc	;@12008
	retf	;@12009
@@20:	pop	si	;@1200A
	pop	ax	;@1200B
	pop	es	;@1200C
	retf	;@1200D
; ERRORS_REWIND: start from the first recorded error again, both for merging the next pass's
; errors (ERROR_MERGE_POS) and for putting them in the listing (NEXT_LISTED_ERROR).
ERRORS_REWIND:	mov	ax, word ptr ds:[ERROR_LIST_HEAD]	;@1200E
	mov	word ptr ds:[ERROR_MERGE_POS], ax	;@12011
	mov	word ptr ds:[NEXT_LISTED_ERROR], ax	;@12014
	retf	;@12017
; REPORT_ERRORS_HERE: put the recorded errors of the current line into the listing (FORMAT_ERROR,
; LIST_ERROR_TEXT), passing over those of earlier lines unlisted and stopping at the first of a
; later line; NEXT_LISTED_ERROR moved on.
REPORT_ERRORS_HERE:	mov	cx, word ptr ds:[NEXT_LISTED_ERROR]	;@12018
@@1:	jcxz	@@3	;@1201C
	mov	es, cx	;@1201E
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@12020
	mov	dx, word ptr ds:[LINE_SOURCE]	;@12023
	mov	cx, word ptr es:[ERR_LINE]	;@12027
	mov	di, word ptr es:[ERR_SOURCE]	;@1202C
	push	cs	;@12031
	call	COMPARE_SOURCE_POSITIONS	;@12032
	jb	@@3	;@12035
	jne	@@2	;@12037
	push	es	;@12039
	call	FORMAT_ERROR	;@1203A
	mov	si, ERRORS_TO_REPORT+2	;@1203D
	push	cs	;@12040
	call	LIST_ERROR_TEXT	;@12041
	pop	es	;@12044
@@2:	mov	cx, word ptr es:[ERR_NEXT]	;@12045
	mov	word ptr ds:[NEXT_LISTED_ERROR], cx	;@1204A
	jmp	@@1	;@1204E
@@3:	retf	;@12050
; REPORT_ERRORS: report the recorded errors, each through PRINT_ERROR and the routine SI
; ([4EE2h]), at most MAX_RECORDED_MESSAGES messages and MAX_RECORDED_ERRORS errors (warnings not
; counted); past a limit, error 56h ("Too many errors or warnings") at that place, then only the
; fatal ones.
REPORT_ERRORS:	mov	word ptr ds:[ERROR_PRINT_ROUTINE], si	;@12051
	mov	ax, word ptr ds:[MAX_RECORDED_MESSAGES]	;@12055
	mov	word ptr ds:[MESSAGES_TO_REPORT], ax	;@12058
	mov	ax, word ptr ds:[MAX_RECORDED_ERRORS]	;@1205B
	mov	word ptr ds:[ERRORS_TO_REPORT], ax	;@1205E
	mov	cx, word ptr ds:[ERROR_LIST_HEAD]	;@12061
@@1:	jcxz	@@3	;@12065
	mov	es, cx	;@12067
	cmp	word ptr ds:[MESSAGES_TO_REPORT], 0	;@12069
	je	@@4	;@1206E
	test	word ptr es:[ERR_CODE], 8000h	;@12070
	jne	@@2	;@12077
	cmp	word ptr ds:[ERRORS_TO_REPORT], 0	;@12079
	je	@@4	;@1207E
	dec	word ptr ds:[ERRORS_TO_REPORT]	;@12080
@@2:	dec	word ptr ds:[MESSAGES_TO_REPORT]	;@12084
	push	es	;@12088
	call	PRINT_ERROR	;@12089
	pop	es	;@1208C
	mov	cx, word ptr es:[ERR_NEXT]	;@1208D
	jmp	@@1	;@12092
@@3:	retf	;@12094
@@4:	push	es	;@12095
	mov	ax, 1	;@12096
	mov	cx, ax	;@12099
	push	cs	;@1209B
	call	near ptr ALLOC_BLOCK	;@1209C
	mov	es, ax	;@1209F
	mov	word ptr es:[ERR_CODE], 56h	;@120A1
	pop	ds	;@120A8
	mov	ax, word ptr ds:[ERR_LINE]	;@120A9
	mov	word ptr es:[ERR_LINE], ax	;@120AC
	mov	ax, word ptr ds:[ERR_SOURCE]	;@120B0
	mov	word ptr es:[ERR_SOURCE], ax	;@120B3
	push	ds	;@120B7
	push	ss	;@120B8
	pop	ds	;@120B9
	push	es	;@120BA
	call	PRINT_ERROR	;@120BB
	pop	es	;@120BE
	mov	ax, es	;@120BF
	mov	dx, 1	;@120C1
	push	cs	;@120C4
	call	near ptr FREE_BLOCK	;@120C5
	pop	es	;@120C8
@@5:	test	word ptr es:[ERR_CODE], 4000h	;@120C9
	je	@@6	;@120D0
	push	es	;@120D2
	call	PRINT_ERROR	;@120D3
	pop	es	;@120D6
@@6:	mov	ax, word ptr es:[ERR_NEXT]	;@120D7
	and	ax, ax	;@120DB
	je	@@3	;@120DD
	mov	es, ax	;@120DF
	jmp	@@5	;@120E1
; ERROR_SOURCE_LINE: (/z) the source line an error belongs to, read again from its file.
ERROR_SOURCE_LINE:	push	es	;@120E3
	mov	dx, word ptr es:[ERR_SOURCE]	;@120E4
	mov	ax, word ptr es:[ERR_LINE]	;@120E9
	push	cs	;@120ED
	call	SOURCE_FILE_LINE	;@120EE
	and	dx, dx	;@120F1
	je	@@3	;@120F3
	push	cs	;@120F5
	call	SOURCE_GOTO_LINE	;@120F6
	mov	di, ERRORS_TO_REPORT+2	;@120F9
	mov	cx, 100h	;@120FC
	push	cs	;@120FF
	call	FAR_READ_SOURCE_LINE	;@12100
	push	ds	;@12103
	pop	es	;@12104
	mov	si, ERRORS_TO_REPORT+2	;@12105
	mov	di, si	;@12108
@@1:	lodsb	;@1210A
	cmp	al, 0Dh	;@1210B
	je	@@4	;@1210D
	cmp	al, 9	;@1210F
	je	@@2	;@12111
	cmp	al, 20h	;@12113
	jb	@@1	;@12115
@@2:	stosb	;@12117
	jmp	@@1	;@12118
@@3:	push	ds	;@1211A
	pop	es	;@1211B
	mov	di, ERRORS_TO_REPORT+2	;@1211C
@@4:	xor	al, al	;@1211F
	stosb	;@12121
	pop	es	;@12122
	ret	;@12123
; FORMAT_ERROR: the error ES's message line at 4EE8h: its kind's prefix (fatal 4000h, warning
; 8000h, else error), the file and line, the macro and its line when the error is inside a macro
; expansion, and the message (01h and a pointer to it), followed by the symbol's name (code
; 1000h), a source's name (2000h) or " by n bytes" (800h) from its operands; ended by 0, DI just
; past it.
FORMAT_ERROR:	mov	bx, ERRORS_TO_REPORT+2	;@12124
	test	word ptr es:[ERR_CODE], 4000h	;@12127
	mov	si, FATAL_PREFIX	;@1212E
	jne	@@1	;@12131
	test	word ptr es:[ERR_CODE], 8000h	;@12133
	mov	si, ERROR_PREFIX	;@1213A
	je	@@1	;@1213D
	mov	si, WARNING_PREFIX	;@1213F
@@1:	call	APPEND_STRING_BX	;@12142
	push	es	;@12145
	mov	ax, word ptr es:[ERR_LINE]	;@12146
	mov	dx, word ptr es:[ERR_SOURCE]	;@1214A
	push	cs	;@1214F
	call	SOURCE_FILE_LINE	;@12150
	push	ax	;@12153
	push	cs	;@12154
	call	SOURCE_CONTEXT_NAME	;@12155
	pop	ax	;@12158
	call	APPEND_SOURCE_PLACE	;@12159
	pop	es	;@1215C
	push	es	;@1215D
	mov	ax, word ptr es:[ERR_LINE]	;@1215E
	mov	dx, word ptr es:[ERR_SOURCE]	;@12162
	push	ax	;@12167
	push	cs	;@12168
	call	SOURCE_CONTEXT_NAME	;@12169
	pop	ax	;@1216C
	and	dl, dl	;@1216D
	je	@@2	;@1216F
	call	APPEND_SOURCE_PLACE	;@12171
@@2:	pop	es	;@12174
	mov	ax, word ptr es:[ERR_CODE]	;@12175
	and	ax, 7FFh	;@12179
	shl	ax, 1	;@1217C
	mov	si, ax	;@1217E
	mov	si, word ptr [si+ERROR_MESSAGES]	;@12180
	mov	byte ptr [bx], 1	;@12184
	inc	bx	;@12187
	mov	word ptr [bx], si	;@12188
	add	bx, 2	;@1218A
	test	word ptr es:[ERR_CODE], 1000h	;@1218D
	je	@@3	;@12194
	mov	si, COLON_SPACE_TEXT	;@12196
	call	APPEND_STRING_BX	;@12199
	push	es	;@1219C
	mov	es, word ptr es:[ERR_ARG]	;@1219D
	call	far ptr FAR_SYMBOL_NAME_2	;@121A2
	call	near ptr APPEND_TRIMMED	;@121A7
	pop	es	;@121AA
	jmp	short @@6	;@121AB
@@3:	test	word ptr es:[ERR_CODE], 2000h	;@121AD
	je	@@4	;@121B4
	mov	si, COLON_SPACE_TEXT	;@121B6
	call	APPEND_STRING_BX	;@121B9
	push	es	;@121BC
	mov	dx, word ptr es:[ERR_ARG]	;@121BD
	push	cs	;@121C2
	call	SOURCE_CONTEXT_NAME	;@121C3
	mov	si, di	;@121C6
	call	APPEND_ES_STRING	;@121C8
	pop	es	;@121CB
	jmp	short @@6	;@121CC
@@4:	test	word ptr es:[ERR_CODE], 800h	;@121CE
	je	@@6	;@121D5
	mov	si, BY_TEXT	;@121D7
	call	APPEND_STRING_BX	;@121DA
	mov	cx, word ptr es:[ERR_ARG2]	;@121DD
	jcxz	@@5	;@121E2
	mov	ax, cx	;@121E4
	call	APPEND_HEX_WORD	;@121E6
@@5:	mov	ax, word ptr es:[ERR_ARG]	;@121E9
	call	APPEND_HEX_WORD	;@121ED
	mov	si, H_BYTES_TEXT	;@121F0
	call	APPEND_STRING_BX	;@121F3
@@6:	mov	byte ptr [bx], 0	;@121F6
	inc	bx	;@121F9
	mov	di, bx	;@121FA
	ret	;@121FC
C0F9B	ends

CODE0	segment byte public 'CODE'
	assume	cs:CODE0
; SYMTAB_VALUE_LINE_STUB, SYMTAB_FIELD_LINE_STUB, XREF_NOTE_NAME_STUB: near stubs calling the far
; routines, for FAR_FOR_EACH_STRUC_MEMBER, FAR_FOR_EACH_RECORD_FIELD and FAR_FOR_EACH_SYMBOL, which
; call SI with CS = CODE0.
SYMTAB_VALUE_LINE_STUB	equ	$	; equ $, not a label, to keep the @@ scope
	call	far ptr SYMTAB_VALUE_LINE	;@00082
	ret
SYMTAB_FIELD_LINE_STUB	equ	$	; equ $, not a label, to keep the @@ scope
	call	far ptr SYMTAB_FIELD_LINE
	ret
XREF_NOTE_NAME_STUB	equ	$	; equ $, not a label, to keep the @@ scope
	call	far ptr XREF_NOTE_NAME
	ret
; TYPE_SIZE: DX:AX = the size of the type BL (its low 4 bits; the table at 608h), or for a
; structure type (0Ah) the size of the structure CX.
TYPE_SIZE:	and	bl, 0Fh	;@00094
	cmp	bl, 0Ah	;@00097
	je	@@1	;@0009A
	xor	bh, bh	;@0009C
	mov	al, byte ptr [bx+TYPE_SIZE_TABLE]	;@0009E
	xor	ah, ah	;@000A2
	xor	dx, dx	;@000A4
	ret	;@000A6
@@1:	push	es	;@000A7
	push	si	;@000A8
	mov	es, cx	;@000A9
	call	STRUC_DATA_ITEM	;@000AB
	call	STRUCTURE_SIZE	;@000AE
	pop	si	;@000B1
	pop	es	;@000B2
	ret	;@000B3
; SYMBOL_LENGTH, SYMBOL_SIZE: DX:AX = LENGTH's and SIZE's value for the symbol ES. LENGTH: a
; label's or member's element count (LABEL_LENGTH), 1 for other kinds; zero flag (BL 0) for an
; undefined symbol, which is marked used (UNDEF_FLAGS 80h). SIZE: the size of its type times its
; LENGTH (in Ideal mode, MODE_FLAGS 1000h, a data label's or member's LABEL_SIZE, 0 for a code
; label), a structure's size, a segment's current size (LOCATION_COUNTER or SEG_LOCATION); 0 for
; other kinds. SIZE gives zero flag, DX:AX not set, for an undefined symbol (not marked) and for
; kind 10h; in MASM mode its 0 for other kinds also comes with zero flag (@00115), so
; SIZE_OF_SYMBOL takes it as undefined.
SYMBOL_LENGTH:	mov	bl, byte ptr es:[SYM_KIND]	;@000B4
	and	bl, 3Fh	;@000B9
	je	@@2	;@000BC
	test	bl, 20h	;@000BE
	jne	@@1	;@000C1
	cmp	bl, 4	;@000C3
	je	@@1	;@000C6
	xor	dx, dx	;@000C8
	mov	ax, 1	;@000CA
	and	ax, ax	;@000CD
	ret	;@000CF
@@1:	and	bl, bl	;@000D0
	mov	ax, word ptr es:[LABEL_LENGTH]	;@000D2
	mov	dx, word ptr es:[LABEL_LENGTH_HIGH]	;@000D6
	ret	;@000DB
@@2:	or	byte ptr es:[UNDEF_FLAGS], 80h	;@000DC
	and	bl, bl	;@000E2
	ret	;@000E4
SYMBOL_SIZE:	test	word ptr ds:[MODE_FLAGS], 1000h	;@000E5
	jne	@@7	;@000EB
	mov	cx, word ptr es:[LABEL_TYPE]	;@000ED
	mov	bl, byte ptr es:[SYM_KIND]	;@000F2
	test	bl, 20h	;@000F7
	jne	@@5	;@000FA
	and	bl, 3Fh	;@000FC
	je	@@6	;@000FF
	cmp	bl, 10h	;@00101
	je	@@6	;@00104
	cmp	bl, 3	;@00106
	je	@@4	;@00109
	cmp	bl, 4	;@0010B
	je	@@1	;@0010E
	cmp	bl, 5	;@00110
	je	@@2	;@00113
	xor	ax, ax	;@00115
	xor	dx, dx	;@00117
	ret	;@00119
@@1:	mov	bl, byte ptr es:[MEMBER_KIND]	;@0011A
	mov	cx, word ptr es:[MEMBER_TYPE]	;@0011F
	jmp	short @@5	;@00124
@@2:	mov	ax, es	;@00126
	cmp	ax, word ptr ds:[CURRENT_SEGMENT]	;@00128
	jne	@@3	;@0012C
	and	bl, bl	;@0012E
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@00130
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@00133
	ret	;@00137
@@3:	and	bl, bl	;@00138
	mov	ax, word ptr es:[SEG_LOCATION]	;@0013A
	mov	dx, word ptr es:[SEG_LOCATION_HIGH]	;@0013E
	ret	;@00143
@@4:	mov	cx, es	;@00144
	mov	bl, 0Ah	;@00146
@@5:	call	TYPE_SIZE	;@00148
	push	ax	;@0014B
	push	dx	;@0014C
	call	SYMBOL_LENGTH	;@0014D
	pop	di	;@00150
	pop	cx	;@00151
	mov	bx, ax	;@00152
	call	MUL_CHECKED	;@00154
	mov	ax, word ptr [bx]	;@00157
	mov	dx, word ptr [bx+2]	;@00159
	xor	bl, bl	;@0015C
	dec	bl	;@0015E
@@6:	ret	;@00160
@@7:	mov	bl, byte ptr es:[SYM_KIND]	;@00161
	and	bl, 3Fh	;@00166
	je	@@6	;@00169
	cmp	bl, 10h	;@0016B
	je	@@6	;@0016E
	test	bl, 20h	;@00170
	jne	@@10	;@00173
	cmp	bl, 4	;@00175
	je	@@9	;@00178
	cmp	bl, 5	;@0017A
	je	@@2	;@0017D
	cmp	bl, 3	;@0017F
	je	@@8	;@00182
	xor	dx, dx	;@00184
	xor	ax, ax	;@00186
	xor	bl, bl	;@00188
	dec	bl	;@0018A
	ret	;@0018C
@@8:	mov	cx, es	;@0018D
	mov	bl, 0Ah	;@0018F
	call	TYPE_SIZE	;@00191
	and	bl, bl	;@00194
	ret	;@00196
@@9:	and	bl, bl	;@00197
	mov	ax, word ptr es:[LABEL_SIZE]	;@00199
	mov	dx, word ptr es:[LABEL_SIZE_HIGH]	;@0019D
	ret	;@001A2
@@10:	and	bl, 0Fh	;@001A3
	je	@@9	;@001A6
	cmp	bl, 7	;@001A8
	jb	@@9	;@001AB
	cmp	bl, 0Ah	;@001AD
	je	@@9	;@001B0
	mov	ax, 0	;@001B2
	mov	dx, ax	;@001B5
	ret	;@001B7
; SYMBOL_MASK, SYMBOL_WIDTH: DX:AX = the mask or width of the symbol ES: a record (kind 0Dh) or
; a record field (0Ah); anything else is "Symbol has no width or mask", and 0.
SYMBOL_MASK:	mov	bl, byte ptr es:[SYM_KIND]	;@001B8
	and	bl, 3Fh	;@001BD
	je	@@7	;@001C0
	cmp	bl, 0Dh	;@001C2
	je	@@1	;@001C5
	cmp	bl, 0Ah	;@001C7
	je	@@2	;@001CA
	mov	cx, 1058h	;@001CC
	mov	di, es	;@001CF
	call	ERROR_REPORT	;@001D1
	xor	ax, ax	;@001D4
	mov	dx, ax	;@001D6
	jmp	short @@6	;@001D8
@@1:	push	es	;@001DA
	call	SYMBOL_DATA	;@001DB
	mov	es, ax	;@001DE
	mov	cx, word ptr es:[REC_WIDTH]	;@001E0
	pop	es	;@001E5
	xor	bl, bl	;@001E6
	jmp	short @@3	;@001E8
@@2:	mov	cl, byte ptr es:[FIELD_WIDTH]	;@001EA
	xor	ch, ch	;@001EF
	push	es	;@001F1
	mov	es, word ptr es:[FIELD_RECORD]	;@001F2
	mov	bl, byte ptr es:[REC_WIDTH]	;@001F7
	pop	es	;@001FC
	sub	bl, byte ptr es:[FIELD_WIDTH]	;@001FD
	sub	bl, byte ptr es:[FIELD_START]	;@00202
@@3:	xor	ax, ax	;@00207
	xor	dx, dx	;@00209
	jcxz	@@6	;@0020B
@@4:	stc	;@0020D
	rcl	ax, 1	;@0020E
	rcl	dx, 1	;@00210
	loop	@@4	;@00212
	and	bl, bl	;@00214
	je	@@6	;@00216
@@5:	shl	ax, 1	;@00218
	rcl	dx, 1	;@0021A
	dec	bl	;@0021C
	jne	@@5	;@0021E
@@6:	xor	bl, bl	;@00220
	dec	bl	;@00222
@@7:	ret	;@00224
SYMBOL_WIDTH:	mov	bl, byte ptr es:[SYM_KIND]	;@00225
	and	bl, 3Fh	;@0022A
	je	@@4	;@0022D
	cmp	bl, 0Dh	;@0022F
	je	@@1	;@00232
	cmp	bl, 0Ah	;@00234
	je	@@2	;@00237
	mov	cx, 1058h	;@00239
	mov	di, es	;@0023C
	call	ERROR_REPORT	;@0023E
	xor	ax, ax	;@00241
	mov	dx, ax	;@00243
	jmp	short @@3	;@00245
@@1:	push	es	;@00247
	call	SYMBOL_DATA	;@00248
	mov	es, ax	;@0024B
	mov	ax, word ptr es:[REC_WIDTH]	;@0024D
	pop	es	;@00251
	xor	dx, dx	;@00252
	jmp	short @@3	;@00254
@@2:	mov	al, byte ptr es:[FIELD_WIDTH]	;@00256
	xor	ah, ah	;@0025A
	xor	dx, dx	;@0025C
@@3:	xor	bl, bl	;@0025E
	dec	bl	;@00260
@@4:	ret	;@00262
; MARK_PUBLICDLL: flag the symbol ES public for a DLL (+8 bit 14), then public (into MARK_PUBLIC).
MARK_PUBLICDLL:	or	word ptr es:[SYM_NUMBER], 4000h	;@00263
; MARK_PUBLIC, MARK_PUBLICDLL, MARK_REFERENCED: flag the symbol ES public (+7 bit 7), public for a
; DLL (+8 bit 14 too), or referenced by a fixup (+8 bit 13).
MARK_PUBLIC:	or	byte ptr es:[SYM_KIND], 80h	;@0026A
	ret	;@00270
MARK_REFERENCED:	or	word ptr es:[SYM_NUMBER], 2000h	;@00271
	ret	;@00278
; ADD_OBJ_PUBLIC, ADD_OBJ_PUBLICDLL, ADD_OBJ_PUBLIC_REF: the symbol ES's object item of that kind,
; from its name, number and address (DX:AX at BX:CX).
ADD_OBJ_PUBLIC:	push	si	;@00279
	call	SYMBOL_ITEM_ARGS	;@0027A
	mov	bp, word ptr es:[SYM_NUMBER]	;@0027D
	and	bp, 1FFFh	;@00282
	call	far ptr NEW_OBJ_PUBLIC	;@00286
	pop	si	;@0028B
	ret	;@0028C
ADD_OBJ_PUBLICDLL:	push	si	;@0028D
	call	SYMBOL_ITEM_ARGS	;@0028E
	mov	bp, word ptr es:[SYM_NUMBER]	;@00291
	and	bp, 1FFFh	;@00296
	call	far ptr NEW_OBJ_PUBLICDLL	;@0029A
	pop	si	;@0029F
	ret	;@002A0
ADD_OBJ_PUBLIC_REF:	push	si	;@002A1
	call	SYMBOL_ITEM_ARGS	;@002A2
	call	far ptr NEW_OBJ_PUBLIC_REF	;@002A5
	pop	si	;@002AA
	ret	;@002AB
; SYMBOL_ITEM_ARGS: the registers a NEW_OBJ_PUBLIC call takes, from the symbol ES and its address.
SYMBOL_ITEM_ARGS:	mov	di, dx	;@002AC
	mov	dx, bx	;@002AE
	mov	bx, cx	;@002B0
	mov	si, ax	;@002B2
	mov	ax, word ptr es:[SYM_NAME_HANDLE]	;@002B4
	mov	cl, byte ptr es:[SYM_NUMBER+1]	;@002B8
	rol	cl, 1	;@002BD
	and	cx, 1	;@002BF
	add	cl, byte ptr es:[SYM_NAME_LENGTH]	;@002C2
	ret	;@002C7
; FOR_EACH_PUBLIC, RESET_DATA_CHAINS, END_PASS_DATA_CHAINS: FOR_EACH_SYMBOL's walk of the symbols
; with the callback at 2CEh (OBJ_PUBLIC_CALLBACK), 31Fh (RESET_DATA_CALLBACK) or 356h
; (END_PASS_DATA_CALLBACK) (formerly FOR_EACH_UNDEFINED, END_PASS_DATA_CHAINS).
FOR_EACH_PUBLIC:	mov	si, offset OBJ_PUBLIC_CALLBACK	;@002C8
	jmp	FOR_EACH_SYMBOL	;@002CB
; OBJ_PUBLIC_CALLBACK, OBJ_REFERENCED_CALLBACK, RESET_DATA_CALLBACK, END_PASS_DATA_CALLBACK:
; ASSEMBLE's per-symbol routines (called by FOR_EACH_SYMBOL with the symbol in AX): a public
; symbol's PUBDEF (or PUBLICDLL, SYM_NUMBER 4000h) object item; the object item of a symbol a
; fixup refers to (SYM_NUMBER 2000h) that is neither public nor an external label (SYM_KIND 90h
; clear); and, before another pass or at a pass's end, SYM_DATA_BLOCK cleared for the kinds that
; have a data block (1, 2, 3, 7, 8, 0Dh, 0Eh), so that SYMBOL_DATA starts the chain again in the
; next pass. END_PASS_DATA_CALLBACK first, for an = equate (kind 8) whose value's symbol is the
; equate itself, clears that symbol (CLEAR_VALUE_SYMBOL) and calls NOTE_PASS_DEPENDENT (formerly
; CHECK_UNDEFINED_CALLBACK, END_PASS_DATA_CALLBACK).
OBJ_PUBLIC_CALLBACK:	mov	es, ax	;@002CE
	test	byte ptr es:[SYM_KIND], 80h	;@002D0
	jne	@@1	;@002D6
	ret	;@002D8
@@1:	mov	dx, ax	;@002D9
	mov	ax, word ptr es:[SYM_TOKEN]	;@002DB
	test	word ptr es:[SYM_NUMBER], 4000h	;@002DF
	jne	@@2	;@002E6
	jmp	PUBLIC_SYMBOL_ITEM	;@002E8
@@2:	jmp	PUBLICDLL_SYMBOL_ITEM	;@002EB
; FOR_EACH_REFERENCED: with OPTION_FLAGS 800h, FOR_EACH_SYMBOL's walk with OBJ_REFERENCED_CALLBACK
; (2FCh): the object items of the symbols fixups refer to; after the last pass, next to
; FOR_EACH_PUBLIC (formerly XREF_WRITE_FAILED).
FOR_EACH_REFERENCED:	test	word ptr ds:[OPTION_FLAGS], 800h	;@002EE
	je	FOR_EACH_REFERENCED_RET	;@002F4
	mov	si, offset OBJ_REFERENCED_CALLBACK	;@002F6
	jmp	FOR_EACH_SYMBOL	;@002F9
OBJ_REFERENCED_CALLBACK:	mov	es, ax	;@002FC
	test	byte ptr es:[SYM_KIND], 90h	;@002FE
	jne	FOR_EACH_REFERENCED_RET	;@00304
	test	word ptr es:[SYM_NUMBER], 2000h	;@00306
	jne	REFERENCED_SYMBOL_JUMP	;@0030D
; FOR_EACH_REFERENCED_RET: return: a jump island placed after FOR_EACH_REFERENCED, also
; OBJ_REFERENCED_CALLBACK's return (formerly XREF_WRITE_FAILED_RET).
FOR_EACH_REFERENCED_RET:	ret	;@0030F
; REFERENCED_SYMBOL_JUMP: on to REFERENCED_SYMBOL_ITEM for the symbol AX.
REFERENCED_SYMBOL_JUMP:	mov	dx, ax	;@00310
	mov	ax, word ptr es:[SYM_TOKEN]	;@00312
	jmp	REFERENCED_SYMBOL_ITEM	;@00316
RESET_DATA_CHAINS:	mov	si, offset RESET_DATA_CALLBACK	;@00319
	jmp	FOR_EACH_SYMBOL	;@0031C
RESET_DATA_CALLBACK:	mov	es, ax	;@0031F
	mov	al, byte ptr es:[SYM_KIND]	;@00321
	test	al, 20h	;@00325
	je	@@1	;@00327
	ret	;@00329
@@1:	and	al, 3Fh	;@0032A
	cmp	al, 1	;@0032C
	je	@@2	;@0032E
	cmp	al, 2	;@00330
	je	@@2	;@00332
	cmp	al, 3	;@00334
	je	@@2	;@00336
	cmp	al, 0Dh	;@00338
	je	@@2	;@0033A
	cmp	al, 7	;@0033C
	je	@@2	;@0033E
	cmp	al, 8	;@00340
	je	@@2	;@00342
	cmp	al, 0Eh	;@00344
	je	@@2	;@00346
	ret	;@00348
@@2:	mov	word ptr es:[SYM_DATA_BLOCK], 0	;@00349
	ret	;@00350
END_PASS_DATA_CHAINS:	mov	si, offset END_PASS_DATA_CALLBACK	;@00351
	jmp	short FOR_EACH_SYMBOL	;@00354
END_PASS_DATA_CALLBACK:	mov	es, ax	;@00356
	mov	dx, ax	;@00358
	mov	al, byte ptr es:[SYM_KIND]	;@0035A
	test	al, 20h	;@0035E
	je	@@1	;@00360
	ret	;@00362
@@1:	and	al, 3Fh	;@00363
	cmp	al, 1	;@00365
	je	@@4	;@00367
	cmp	al, 2	;@00369
	je	@@4	;@0036B
	cmp	al, 0Dh	;@0036D
	je	@@4	;@0036F
	cmp	al, 3	;@00371
	je	@@4	;@00373
	cmp	al, 7	;@00375
	je	@@4	;@00377
	cmp	al, 8	;@00379
	je	@@2	;@0037B
	cmp	al, 0Eh	;@0037D
	je	@@4	;@0037F
	ret	;@00381
@@2:	mov	cx, word ptr es:[SYM_DATA_BLOCK]	;@00382
	jcxz	@@4	;@00387
	push	es	;@00389
	mov	es, cx	;@0038A
	mov	di, 8	;@0038C
	call	VALUE_SYMBOL	;@0038F
	cmp	ax, dx	;@00392
	jne	@@3	;@00394
	call	CLEAR_VALUE_SYMBOL	;@00396
	pop	es	;@00399
	call	NOTE_PASS_DEPENDENT	;@0039A
	jmp	short @@4	;@0039D
@@3:	pop	es	;@0039F
@@4:	mov	word ptr es:[SYM_DATA_BLOCK], 0	;@003A0
	ret	;@003A7
; FOR_EACH_SYMBOL: the routine SI ([39B4h]) called for every symbol in the hash table ([399Eh]).
FOR_EACH_SYMBOL:	mov	word ptr ds:[FOR_EACH_SYMBOL_ROUTINE], si	;@003A8
	mov	es, word ptr ds:[HASH_TABLE_SEG]	;@003AC
	xor	bx, bx	;@003B0
	mov	cx, word ptr ds:[HASH_TABLE_SLOTS]	;@003B2
@@1:	mov	ax, word ptr es:[bx]	;@003B6
	and	ax, ax	;@003B9
	jne	@@3	;@003BB
@@2:	inc	bx	;@003BD
	inc	bx	;@003BE
	loop	@@1	;@003BF
	ret	;@003C1
@@3:	push	bx	;@003C2
	push	cx	;@003C3
	call	word ptr ds:[FOR_EACH_SYMBOL_ROUTINE]	;@003C4
	pop	cx	;@003C8
	pop	bx	;@003C9
	mov	es, word ptr ds:[HASH_TABLE_SEG]	;@003CA
	jmp	@@2	;@003CE
; FIND_SYMBOL_OR_NUMBER: FIND_OR_ADD_SYMBOL, or a name starting with a digit as kind 0Bh.
FIND_SYMBOL_OR_NUMBER:	mov	al, byte ptr [bx]	;@003D0
	cmp	al, 30h	;@003D2
	jb	FIND_OR_ADD_SYMBOL	;@003D4
	cmp	al, 39h	;@003D6
	ja	FIND_OR_ADD_SYMBOL	;@003D8
; ADD_SYMBOL_KIND_0B: FIND_OR_ADD_SYMBOL, the symbol made of kind 0Bh.
ADD_SYMBOL_KIND_0B:	call	FIND_OR_ADD_SYMBOL	;@003DA
	mov	ax, dx	;@003DD
	mov	es, ax	;@003DF
	mov	byte ptr es:[SYM_KIND], 0Bh	;@003E1
	ret	;@003E7
; FIND_OR_ADD_SYMBOL: DX = ES = the symbol of the name at BX (CX bytes), made when new (global
; scope, a block from SYMBOL_POOL_ALLOC); AX its token (SYM_TOKEN: for a new one the symbol
; itself, but when case matters, OPTION_FLAGS bit 1, the symbol of the name's upper-case spelling
; when there is one; see NEW_SYMBOL).
FIND_OR_ADD_SYMBOL:	push	si	;@003E8
	call	HASH_LOOKUP	;@003E9
	jb	@@1	;@003EC
	mov	dx, word ptr es:[bp]	;@003EE
	mov	es, dx	;@003F2
	mov	ax, word ptr es:[SYM_TOKEN]	;@003F4
	pop	si	;@003F8
	ret	;@003F9
@@1:	call	@@2	;@003FA
	xor	dx, dx	;@003FD
	call	NEW_SYMBOL	;@003FF
	pop	si	;@00402
	ret	;@00403
; SYMBOL_POOL_ALLOC: AX = a new 2-paragraph block from the symbol block pool (a new pool of up to
; 200h paragraphs from ALLOC_BLOCK when it is empty): a new symbol's block (FIND_OR_ADD_SYMBOL)
; and the instance blocks of kind 0Fh labels (NEW_RECORD_FIELD); LEX_LOOKUP has the same code
; inline.
SYMBOL_POOL_ALLOC	label	near
@@2:	cmp	word ptr ds:[SYMBOL_POOL_LEFT], 0	;@00404
	jne	@@3	;@00409
	mov	ax, 2	;@0040B
	mov	cx, 200h	;@0040E
	call	far ptr ALLOC_BLOCK	;@00411
	mov	word ptr ds:[SYMBOL_POOL_LEFT], cx	;@00416
	mov	word ptr ds:[SYMBOL_POOL_NEXT], ax	;@0041A
@@3:	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]	;@0041D
	add	word ptr ds:[SYMBOL_POOL_NEXT], 2	;@00420
	sub	word ptr ds:[SYMBOL_POOL_LEFT], 2	;@00425
	ret	;@0042A
; LOAD_KEYWORDS: make a symbol for each of the CX counted names at BX, marked as reserved (40h),
; in a block of 2 paragraphs each; AX = the first symbol's segment, so a keyword's number is
; its distance from there.
LOAD_KEYWORDS:	mov	ax, cx	;@0042B
	shl	ax, 1	;@0042D
	push	cx	;@0042F
	mov	cx, ax	;@00430
	call	far ptr ALLOC_BLOCK	;@00432
	pop	cx	;@00437
	push	ax	;@00438
@@1:	push	cx	;@00439
	push	bx	;@0043A
	mov	cl, byte ptr [bx]	;@0043B
	xor	ch, ch	;@0043D
	inc	bx	;@0043F
	push	ax	;@00440
	call	HASH_LOOKUP	;@00441
@@2:	jae	@@2	;@00444
	pop	ax	;@00446
	call	NEW_SYMBOL	;@00447
	mov	es, ax	;@0044A
	or	byte ptr es:[SYM_KIND], 40h	;@0044C
	add	ax, 2	;@00452
	pop	bx	;@00455
	mov	cl, byte ptr [bx]	;@00456
	xor	ch, ch	;@00458
	inc	bx	;@0045A
	add	bx, cx	;@0045B
	pop	cx	;@0045D
	loop	@@1	;@0045E
	pop	ax	;@00460
	ret	;@00461
; FIND_KEYWORDS: the symbols of the CX counted names at BX, into the word table at DI (a name
; with 80h in its count is a number instead); AL's 40h bit marks each as reserved.
FIND_KEYWORDS:	and	al, 40h	;@00462
@@1:	push	cx	;@00464
	push	di	;@00465
	mov	cl, byte ptr [bx]	;@00466
	inc	bx	;@00468
	xor	ch, ch	;@00469
	test	cl, 80h	;@0046B
	je	@@2	;@0046E
	and	cl, 7Fh	;@00470
	mov	dl, byte ptr [bx]	;@00473
	xor	dh, dh	;@00475
	jmp	short @@3	;@00477
@@2:	push	bx	;@00479
	push	cx	;@0047A
	push	ax	;@0047B
	call	FIND_OR_ADD_SYMBOL	;@0047C
	mov	es, dx	;@0047F
	pop	ax	;@00481
	pop	cx	;@00482
	pop	bx	;@00483
	or	byte ptr es:[SYM_KIND], al	;@00484
@@3:	add	bx, cx	;@00489
	pop	di	;@0048B
	pop	cx	;@0048C
	mov	word ptr [di], dx	;@0048D
	inc	di	;@0048F
	inc	di	;@00490
	loop	@@1	;@00491
	ret	;@00493
; SET_SYMBOL_NUMBER: the symbol ES's number in the object module (the low 13 bits of +8) := BX.
SET_SYMBOL_NUMBER:	and	word ptr es:[SYM_NUMBER], 0E000h	;@00494
	or	word ptr es:[SYM_NUMBER], bx	;@0049B
	ret	;@004A0
; SYMBOL_NAME: the name of the symbol ES: ES:DI its characters, CX its length.
SYMBOL_NAME:	mov	cl, byte ptr es:[SYM_NAME_LENGTH]	;@004A1
	les	di, dword ptr es:[SYM_NAME]	;@004A6
	xor	ch, ch	;@004AB
	ret	;@004AD
; SYMBOL_NAME_TEXT: the symbol ES's name as stored (its handle +4 made an address, CX its length).
SYMBOL_NAME_TEXT:	mov	cl, byte ptr es:[SYM_NUMBER+1]	;@004AE
	rol	cl, 1	;@004B3
	and	cx, 1	;@004B5
	add	cl, byte ptr es:[SYM_NAME_LENGTH]	;@004B8
	mov	ax, word ptr es:[SYM_NAME_HANDLE]	;@004BD
	call	far ptr HANDLE_ADDRESS	;@004C1
	ret	;@004C6
; SYMBOL_KIND: ES = the symbol AX, AL its kind byte, DI its word at +1Ch (a label's, member's or
; GLOBAL name's type; a segment's defining source record).
SYMBOL_KIND:	mov	es, ax	;@004C7
	mov	al, byte ptr es:[SYM_KIND]	;@004C9
	mov	di, word ptr es:[LABEL_TYPE]	;@004CD
	ret	;@004D2
; DEBUG_TYPE, DEBUG_NEAR_PTR_TYPE, DEBUG_FAR_PTR_TYPE, DEBUG_NEAR32_PTR_TYPE,
; DEBUG_FAR32_PTR_TYPE: with debug information (/zi), BX = the type index of the type BL (AX the
; structure for a structure type), or of a near, far, near 32-bit or far 48-bit pointer to it
; (made the first time it is asked for); 0 without.
DEBUG_TYPE:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@004D3
	jne	@@2	;@004D9
@@1:	xor	bx, bx	;@004DB
	ret	;@004DD
@@2:	test	bl, 20h	;@004DE
	je	@@1	;@004E1
	and	bx, 0Fh	;@004E3
	cmp	bx, 0Ah	;@004E6
	je	DEBUG_STRUC_TYPE	;@004E9
	shl	bx, 1	;@004EB
	mov	bx, word ptr [bx+DEBUG_TYPE_INDEXES]	;@004ED
	ret	;@004F1
; DEBUG_STRUC_TYPE: the type index of the structure AX.
DEBUG_STRUC_TYPE:	push	es	;@004F2
	push	si	;@004F3
	mov	es, ax	;@004F4
	call	STRUC_DATA_ITEM	;@004F6
	call	STRUCTURE_TYPE	;@004F9
	pop	si	;@004FC
	pop	es	;@004FD
	ret	;@004FE
; DEBUG_TYPE_2, DEBUG_TYPE_FAR: DEBUG_TYPE for a procedure's label, through the table at 626h, or
; at 63Ah when the procedure's language pops its arguments (PROC_LANGUAGE_FLAGS 20h);
; DEBUG_TYPE_FAR the same with bit 12 set, which the label code (@03F1D) uses for a procedure with
; arguments or locals under PROC_LANGUAGE_FLAGS 10h.
DEBUG_TYPE_2:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@004FF
	jne	@@2	;@00505
@@1:	xor	bx, bx	;@00507
	ret	;@00509
@@2:	test	bl, 20h	;@0050A
	je	@@1	;@0050D
	and	bx, 0Fh	;@0050F
	cmp	bx, 0Ah	;@00512
	je	DEBUG_STRUC_TYPE	;@00515
	shl	bx, 1	;@00517
	mov	di, DEBUG_TYPE_INDEXES+14h	;@00519
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], 20h	;@0051C
	je	@@3	;@00521
	mov	di, DEBUG_TYPE_INDEXES+28h	;@00523
@@3:	mov	bx, word ptr [bx+di]	;@00526
	ret	;@00528
DEBUG_TYPE_FAR:	call	DEBUG_TYPE_2	;@00529
	or	bx, 1000h	;@0052C
	ret	;@00530
DEBUG_NEAR_PTR_TYPE:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@00531
	jne	@@1	;@00537
	xor	bx, bx	;@00539
	ret	;@0053B
@@1:	xor	di, di	;@0053C
	test	bl, 20h	;@0053E
	je	@@2	;@00541
	mov	di, bx	;@00543
	and	di, 0Fh	;@00545
	cmp	di, 0Ah	;@00548
	je	@@4	;@0054B
	shl	di, 1	;@0054D
@@2:	mov	cx, word ptr [di+NEAR_PTR_TYPE_CACHE]	;@0054F
	jcxz	@@3	;@00553
	mov	bx, cx	;@00555
	ret	;@00557
@@3:	push	si	;@00558
	push	di	;@00559
	mov	bx, word ptr [di+DEBUG_TYPE_INDEXES]	;@0055A
	call	far ptr NEW_OBJ_NEAR_PTR_TYPE	;@0055E
	pop	di	;@00563
	mov	word ptr [di+NEAR_PTR_TYPE_CACHE], bx	;@00564
	pop	si	;@00568
	ret	;@00569
@@4:	push	si	;@0056A
	mov	es, ax	;@0056B
	call	STRUC_DATA_ITEM	;@0056D
	call	NEAR_PTR_TYPE	;@00570
	pop	si	;@00573
	ret	;@00574
; DEBUG_FAR_PTR_TYPE: with /zi, BX = the type index of a far pointer to the type BL (made once,
; cached in
; FAR_PTR_TYPE_CACHE; a structure's through FAR_PTR_TYPE); 0 without.
DEBUG_FAR_PTR_TYPE:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@00575
	jne	@@1	;@0057B
	xor	bx, bx	;@0057D
	ret	;@0057F
@@1:	xor	di, di	;@00580
	test	bl, 20h	;@00582
	je	@@2	;@00585
	mov	di, bx	;@00587
	and	di, 0Fh	;@00589
	cmp	di, 0Ah	;@0058C
	je	@@4	;@0058F
	shl	di, 1	;@00591
@@2:	mov	cx, word ptr [di+FAR_PTR_TYPE_CACHE]	;@00593
	jcxz	@@3	;@00597
	mov	bx, cx	;@00599
	ret	;@0059B
@@3:	push	si	;@0059C
	push	di	;@0059D
	mov	bx, word ptr [di+DEBUG_TYPE_INDEXES]	;@0059E
	call	far ptr NEW_OBJ_FAR_PTR_TYPE	;@005A2
	pop	di	;@005A7
	mov	word ptr [di+FAR_PTR_TYPE_CACHE], bx	;@005A8
	pop	si	;@005AC
	ret	;@005AD
@@4:	push	si	;@005AE
	mov	es, ax	;@005AF
	call	STRUC_DATA_ITEM	;@005B1
	call	FAR_PTR_TYPE	;@005B4
	pop	si	;@005B7
	ret	;@005B8
; DEBUG_NEAR32_PTR_TYPE: with /zi, BX = the type index of a near 32-bit pointer to the type BL (made
; once, cached in
; NEAR32_PTR_TYPE_CACHE; a structure's through NEAR32_PTR_TYPE); 0 without.
DEBUG_NEAR32_PTR_TYPE:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@005B9
	jne	@@1	;@005BF
	xor	bx, bx	;@005C1
	ret	;@005C3
@@1:	xor	di, di	;@005C4
	test	bl, 20h	;@005C6
	je	@@2	;@005C9
	mov	di, bx	;@005CB
	and	di, 0Fh	;@005CD
	cmp	di, 0Ah	;@005D0
	je	@@4	;@005D3
	shl	di, 1	;@005D5
@@2:	mov	cx, word ptr [di+NEAR32_PTR_TYPE_CACHE]	;@005D7
	jcxz	@@3	;@005DB
	mov	bx, cx	;@005DD
	ret	;@005DF
@@3:	push	si	;@005E0
	push	di	;@005E1
	mov	bx, word ptr [di+DEBUG_TYPE_INDEXES]	;@005E2
	call	far ptr NEW_OBJ_NEAR32_PTR_TYPE	;@005E6
	pop	di	;@005EB
	mov	word ptr [di+NEAR32_PTR_TYPE_CACHE], bx	;@005EC
	pop	si	;@005F0
	ret	;@005F1
@@4:	push	si	;@005F2
	mov	es, ax	;@005F3
	call	STRUC_DATA_ITEM	;@005F5
	call	NEAR32_PTR_TYPE	;@005F8
	pop	si	;@005FB
	ret	;@005FC
; DEBUG_FAR32_PTR_TYPE: with /zi, BX = the type index of a far 48-bit pointer to the type BL (made
; once, cached in
; FAR32_PTR_TYPE_CACHE; a structure's through FAR32_PTR_TYPE); 0 without.
DEBUG_FAR32_PTR_TYPE:	test	word ptr ds:[OPTION_FLAGS], 4000h	;@005FD
	jne	@@4	;@00603
	xor	bx, bx	;@00605
	ret	;@00607
@@4:	xor	di, di	;@00608
	test	bl, 20h	;@0060A
	je	@@1	;@0060D
	mov	di, bx	;@0060F
	and	di, 0Fh	;@00611
	cmp	di, 0Ah	;@00614
	je	@@3	;@00617
	shl	di, 1	;@00619
@@1:	mov	cx, word ptr [di+FAR32_PTR_TYPE_CACHE]	;@0061B
	jcxz	@@2	;@0061F
	mov	bx, cx	;@00621
	ret	;@00623
@@2:	push	si	;@00624
	push	di	;@00625
	mov	bx, word ptr [di+DEBUG_TYPE_INDEXES]	;@00626
	call	far ptr NEW_OBJ_FAR32_PTR_TYPE	;@0062A
	pop	di	;@0062F
	mov	word ptr [di+FAR32_PTR_TYPE_CACHE], bx	;@00630
	pop	si	;@00634
	ret	;@00635
@@3:	push	si	;@00636
	mov	es, ax	;@00637
	call	STRUC_DATA_ITEM	;@00639
	call	FAR32_PTR_TYPE	;@0063C
	pop	si	;@0063F
	ret	;@00640
; NOTE_UNDEFINED_REF, NOTE_UNDEFINED_REF_2, NOTE_UNDEFINED_REF_3: an undefined symbol's reference
; flags (+10h) given 0Ah, 6 or 1 (how it was used), if it is still undefined.
NOTE_UNDEFINED_REF:	test	byte ptr es:[SYM_KIND], 3Fh	;@00641
	jne	@@1	;@00647
	or	byte ptr es:[UNDEF_FLAGS], 0Ah	;@00649
@@1:	ret	;@0064F
NOTE_UNDEFINED_REF_2:	test	byte ptr es:[SYM_KIND], 3Fh	;@00650
	jne	@@1	;@00656
	or	byte ptr es:[UNDEF_FLAGS], 6	;@00658
@@1:	ret	;@0065E
NOTE_UNDEFINED_REF_3:	test	byte ptr es:[SYM_KIND], 3Fh	;@0065F
	jne	@@1	;@00665
	or	byte ptr es:[UNDEF_FLAGS], 1	;@00667
@@1:	ret	;@0066D
; NOT_A_NAME, NOT_A_NAME_2: zero flag when the token AX is no name: punctuation (AH 0; for
; NOT_A_NAME_2 only the end of the line, AL 0 too), or a symbol of kind 0Bh, a word that begins
; with a digit.
NOT_A_NAME:	and	ah, ah	;@0066E
	jne	@@1	;@00670
	ret	;@00672
@@1:	mov	bp, ds	;@00673
	mov	ds, ax	;@00675
	cmp	byte ptr ds:[SYM_KIND], 0Bh	;@00677
	mov	ds, bp	;@0067C
	ret	;@0067E
NOT_A_NAME_2:	and	ah, ah	;@0067F
	je	@@1	;@00681
	mov	bp, ds	;@00683
	mov	ds, ax	;@00685
	cmp	byte ptr ds:[SYM_KIND], 0Bh	;@00687
	mov	ds, bp	;@0068C
	ret	;@0068E
@@1:	and	al, al	;@0068F
	ret	;@00691
; NAME_SYMBOL: AX = the symbol the name DX stands for (a text macro whose text is a symbol's name
; gives that symbol).
NAME_SYMBOL:	mov	es, dx	;@00692
	mov	al, byte ptr es:[SYM_KIND]	;@00694
	and	al, 3Fh	;@00698
	cmp	al, 1	;@0069A
	je	@@2	;@0069C
@@1:	mov	es, dx	;@0069E
	mov	ax, word ptr es:[SYM_TOKEN]	;@006A0
	ret	;@006A4
@@2:	push	dx	;@006A5
	call	SYMBOL_DATA	;@006A6
	pop	dx	;@006A9
	mov	es, ax	;@006AA
	cmp	word ptr es:[TEXT_TOKENS_SIZE], 0	;@006AC
	je	@@1	;@006B2
	mov	ax, word ptr es:[TEXT_TOKENS]	;@006B4
	call	far ptr HANDLE_ADDRESS	;@006B8
	mov	dx, word ptr es:[di]	;@006BD
	jmp	@@1	;@006C0
; GLOBAL_WAS_USED: zero flag clear when the undefined symbol AX has been used: its type or LENGTH
; asked for (UNDEF_FLAGS 80h, set by GLOBAL_TYPE and SYMBOL_LENGTH); a GLOBAL name so used becomes
; an external (formerly SYMBOL_IS_GLOBAL).
GLOBAL_WAS_USED:	mov	bp, ds	;@006C2
	mov	ds, ax	;@006C4
	test	byte ptr ds:[UNDEF_FLAGS], 80h	;@006C6
	mov	ds, bp	;@006CB
	ret	;@006CD
; IS_FAR_PROC: zero flag when the symbol AX is a far procedure label (kind 29h).
IS_FAR_PROC:	mov	bp, ds	;@006CE
	mov	ds, ax	;@006D0
	mov	al, byte ptr ds:[SYM_KIND]	;@006D2
	and	al, 3Fh	;@006D5
	cmp	al, 29h	;@006D7
	mov	ax, ds	;@006D9
	mov	ds, bp	;@006DB
	ret	;@006DD
; MARK_SEGMENT_USED, SEGMENT_USED: a segment's has-code flag (+19h): set, and tested.
MARK_SEGMENT_USED:	mov	byte ptr es:[SEG_USED], 1	;@006DE
	ret	;@006E4
SEGMENT_USED:	cmp	byte ptr es:[SEG_USED], 0	;@006E5
	ret	;@006EB
; SEGMENT_BYTE_ALIGNED, SEGMENT_WORD_ALIGNED, SEGMENT_DWORD_ALIGNED, SEGMENT_PARA_ALIGNED: zero
; flag when the segment ES's alignment (+18h, as in SEGDEF: 0 absolute, 20h byte, 40h word, A0h
; dword, 60h para) is no coarser than byte, word, dword or paragraph.
SEGMENT_BYTE_ALIGNED:	mov	al, byte ptr es:[SEG_ATTR]	;@006EC
	and	al, 0E0h	;@006F0
	cmp	al, 20h	;@006F2
	ret	;@006F4
SEGMENT_WORD_ALIGNED:	mov	al, byte ptr es:[SEG_ATTR]	;@006F5
	and	al, 0E0h	;@006F9
	cmp	al, 20h	;@006FB
	je	@@1	;@006FD
	cmp	al, 40h	;@006FF
@@1:	ret	;@00701
SEGMENT_DWORD_ALIGNED:	mov	al, byte ptr es:[SEG_ATTR]	;@00702
	and	al, 0E0h	;@00706
	cmp	al, 20h	;@00708
	je	@@1	;@0070A
	cmp	al, 40h	;@0070C
	je	@@1	;@0070E
	cmp	al, 0A0h	;@00710
@@1:	ret	;@00712
SEGMENT_PARA_ALIGNED:	mov	al, byte ptr es:[SEG_ATTR]	;@00713
	and	al, 0E0h	;@00717
	je	@@1	;@00719
	cmp	al, 20h	;@0071B
	je	@@1	;@0071D
	cmp	al, 40h	;@0071F
	je	@@1	;@00721
	cmp	al, 0A0h	;@00723
	je	@@1	;@00725
	cmp	al, 60h	;@00727
@@1:	ret	;@00729
; IS_EXTERNAL_SYMBOL: zero flag clear when the symbol AX is external: kind 9 (EXTRN without a
; type) or a label or variable of an external or communal kind (20h with 10h); AX kept (formerly
; IS_SEGMENT_OR_GROUP).
IS_EXTERNAL_SYMBOL:	mov	bp, ds	;@0072A
	mov	ds, ax	;@0072C
	mov	al, byte ptr ds:[SYM_KIND]	;@0072E
	and	al, 3Fh	;@00731
	test	al, 20h	;@00733
	je	@@1	;@00735
	test	al, 10h	;@00737
	mov	ax, ds	;@00739
	mov	ds, bp	;@0073B
	ret	;@0073D
@@1:	cmp	al, 9	;@0073E
	je	RETURN_NOT_ZERO_DS	;@00740
	xor	al, al	;@00742
	mov	ax, ds	;@00744
	mov	ds, bp	;@00746
	ret	;@00748
; RETURN_NOT_ZERO_DS: zero flag clear, AX the symbol, DS restored.
RETURN_NOT_ZERO_DS:	xor	al, al	;@00749
	dec	al	;@0074B
	mov	ax, ds	;@0074D
	mov	ds, bp	;@0074F
	ret	;@00751
; SEGMENT_USE32_FLAG: zero flag clear when the segment AX is USE32.
SEGMENT_USE32_FLAG:	mov	bp, ds	;@00752
	mov	ds, ax	;@00754
	test	byte ptr ds:[SEG_ATTR], 1	;@00756
	mov	ds, bp	;@0075B
	ret	;@0075D
; IS_SEGMENT, IS_TEXT_MACRO, IS_RECORD_OR_STRUC: zero flag when the symbol AX is a segment (kind
; 5), a text macro (1), or a record or structure (0Dh, 3).
IS_SEGMENT:	mov	bp, ds	;@0075E
	mov	ds, ax	;@00760
	mov	al, byte ptr ds:[SYM_KIND]	;@00762
	and	al, 3Fh	;@00765
	cmp	al, 5	;@00767
	mov	ax, ds	;@00769
	mov	ds, bp	;@0076B
	ret	;@0076D
; IS_ADDRESS_SYMBOL: zero flag clear when the symbol AX stands for an address: any symbol but a
; segment, and a segment in MASM mode; in Ideal mode (MODE_FLAGS 1000h) an AT segment (alignment
; 0, always private) or a private or common segment aligned PARA or PAGE gives zero flag set.
IS_ADDRESS_SYMBOL:	mov	bp, ds	;@0076E
	mov	ds, ax	;@00770
	mov	al, byte ptr ds:[SYM_KIND]	;@00772
	and	al, 3Fh	;@00775
	cmp	al, 5	;@00777
	jne	@@2	;@00779
	test	word ptr ss:[MODE_FLAGS], 1000h	;@0077B
	je	RETURN_NOT_ZERO_DS	;@00782
	mov	al, byte ptr ds:[SEG_ATTR]	;@00784
	and	al, 1Ch	;@00787
	je	@@1	;@00789
	cmp	al, 18h	;@0078B
	jne	@@2	;@0078D
@@1:	mov	al, byte ptr ds:[SEG_ATTR]	;@0078F
	and	al, 0E0h	;@00792
	je	@@2	;@00794
	cmp	al, 60h	;@00796
	je	@@2	;@00798
	cmp	al, 80h	;@0079A
@@2:	mov	ax, ds	;@0079C
	mov	ds, bp	;@0079E
	ret	;@007A0
; IS_DEFINED_BODY: IS_DEFINED_NAME's test by the symbol AX's kind: zero flag clear when defined: a
; label, or a text macro, macro, structure, register, = equate or alias whose data block is
; defined (DATA_FLAGS bit 0), or any other kind but 0Bh and 10h; an undefined symbol gives zero
; flag and gets UNDEF_FLAGS 1 (bit 0, as NOTE_UNDEFINED_REF_3 gives it). AX and ES kept.
IS_DEFINED_BODY:	push	ax	;@007A1
	push	es	;@007A2
	mov	es, ax	;@007A3
	mov	al, byte ptr es:[SYM_KIND]	;@007A5
	and	al, 3Fh	;@007A9
	test	al, 20h	;@007AB
	jne	@@4	;@007AD
	cmp	al, 0	;@007AF
	je	@@2	;@007B1
	cmp	al, 10h	;@007B3
	je	@@3	;@007B5
	cmp	al, 0Bh	;@007B7
	je	@@3	;@007B9
	cmp	al, 2	;@007BB
	je	@@1	;@007BD
	cmp	al, 7	;@007BF
	je	@@1	;@007C1
	cmp	al, 3	;@007C3
	je	@@1	;@007C5
	cmp	al, 1	;@007C7
	je	@@1	;@007C9
	cmp	al, 0Eh	;@007CB
	je	@@1	;@007CD
	cmp	al, 8	;@007CF
	jne	@@4	;@007D1
@@1:	push	bx	;@007D3
	push	cx	;@007D4
	push	dx	;@007D5
	push	si	;@007D6
	push	di	;@007D7
	call	SYMBOL_DATA	;@007D8
	pop	di	;@007DB
	pop	si	;@007DC
	pop	dx	;@007DD
	pop	cx	;@007DE
	pop	bx	;@007DF
	push	es	;@007E0
	mov	es, ax	;@007E1
	test	byte ptr es:[DATA_FLAGS], 1	;@007E3
	pop	es	;@007E9
	jmp	short @@4	;@007EA
@@2:	or	byte ptr es:[UNDEF_FLAGS], 1	;@007EC
@@3:	xor	al, al	;@007F2
@@4:	pop	es	;@007F4
	pop	ax	;@007F5
	ret	;@007F6
; IS_SCOPED_SYMBOL: zero flag when the symbol AX has no local scope (SYM_SCOPE 0, a global name);
; clear when it belongs to a procedure's @@ scope.
IS_SCOPED_SYMBOL:	mov	bp, ds	;@007F7
	mov	ds, ax	;@007F9
	cmp	word ptr ds:[SYM_SCOPE], 0	;@007FB
	mov	ds, bp	;@00800
	ret	;@00802
; SYMBOL_REDEFINABLE: zero flag clear when the symbol AX may be defined again (+7 bit 6, an = equate).
SYMBOL_REDEFINABLE:	mov	bp, ds	;@00803
	mov	ds, ax	;@00805
	test	byte ptr ds:[SYM_KIND], 40h	;@00807
	mov	ds, bp	;@0080C
	ret	;@0080E
; IS_REGISTER_SYMBOL: zero flag when the symbol AX is a register (kind 7).
IS_REGISTER_SYMBOL:	mov	bp, ds	;@0080F
	mov	ds, ax	;@00811
	mov	al, byte ptr ds:[SYM_KIND]	;@00813
	and	al, 3Fh	;@00816
	cmp	al, 7	;@00818
	mov	ax, ds	;@0081A
	mov	ds, bp	;@0081C
	ret	;@0081E
; IS_RECORD: zero flag when the symbol AX is a record (kind 0Dh).
IS_RECORD:	mov	bp, ds	;@0081F
	mov	ds, ax	;@00821
	mov	al, byte ptr ds:[SYM_KIND]	;@00823
	and	al, 3Fh	;@00826
	cmp	al, 0Dh	;@00828
	mov	ax, ds	;@0082A
	mov	ds, bp	;@0082C
	ret	;@0082E
; IS_TEXT_OR_ALIAS: zero flag when the symbol AX is of kind 1 or 0Eh (a text macro or an alias).
IS_TEXT_OR_ALIAS	label	near
	mov	bp, ds	;@0082F
	mov	ds, ax	;@00831
	mov	al, byte ptr ds:[SYM_KIND]	;@00833
	and	al, 3Fh	;@00836
	cmp	al, 1	;@00838
	je	@@1	;@0083A
	cmp	al, 0Eh	;@0083C
@@1:	mov	ax, ds	;@0083E
	mov	ds, bp	;@00840
	ret	;@00842
; IS_TEXT_MACRO: zero flag when the symbol AX is a text macro (kind 1).
IS_TEXT_MACRO:	mov	bp, ds	;@00843
	mov	ds, ax	;@00845
	mov	al, byte ptr ds:[SYM_KIND]	;@00847
	and	al, 3Fh	;@0084A
	cmp	al, 1	;@0084C
	mov	ax, ds	;@0084E
	mov	ds, bp	;@00850
	ret	;@00852
; IS_RECORD_OR_STRUC: zero flag when the symbol AX is a record (kind 0Dh) or a structure (kind 3).
IS_RECORD_OR_STRUC:	mov	bp, ds	;@00853
	mov	ds, ax	;@00855
	mov	al, byte ptr ds:[SYM_KIND]	;@00857
	and	al, 3Fh	;@0085A
	cmp	al, 0Dh	;@0085C
	je	@@1	;@0085E
	cmp	al, 3	;@00860
@@1:	mov	ax, ds	;@00862
	mov	ds, bp	;@00864
	ret	;@00866
	mov	bp, ds	;@00867
	mov	ds, ax	;@00869
	mov	al, byte ptr ds:[SYM_KIND]	;@0086B
	and	al, 3Fh	;@0086E
	cmp	al, 4	;@00870
	mov	ax, ds	;@00872
	mov	ds, bp	;@00874
	ret	;@00876
; IS_MACRO_WITH_BODY: zero flag when the symbol AX is a macro whose data has its body (+6 bit 0).
IS_MACRO_WITH_BODY:	mov	bp, ds	;@00877
	mov	ds, ax	;@00879
	mov	al, byte ptr ds:[SYM_KIND]	;@0087B
	and	al, 3Fh	;@0087E
	cmp	al, 2	;@00880
	mov	ax, ds	;@00882
	mov	ds, bp	;@00884
	je	@@1	;@00886
	ret	;@00888
@@1:	mov	es, ax	;@00889
	push	ax	;@0088B
	push	bx	;@0088C
	push	cx	;@0088D
	push	dx	;@0088E
	push	si	;@0088F
	push	di	;@00890
	call	SYMBOL_DATA	;@00891
	pop	di	;@00894
	pop	si	;@00895
	pop	dx	;@00896
	pop	cx	;@00897
	pop	bx	;@00898
	mov	es, ax	;@00899
	test	byte ptr es:[DATA_FLAGS], 1	;@0089B
	je	@@2	;@008A1
	xor	al, al	;@008A3
	pop	ax	;@008A5
	ret	;@008A6
@@2:	xor	al, al	;@008A7
	dec	al	;@008A9
	pop	ax	;@008AB
	ret	;@008AC
; MAKE_GLOBAL: the symbol ES declared GLOBAL with the kind BL and type AX, in the current segment.
MAKE_GLOBAL:	mov	byte ptr es:[UNDEF_KIND], bl	;@008AD
	mov	word ptr es:[UNDEF_TYPE], ax	;@008B2
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@008B6
	mov	word ptr es:[UNDEF_SEGMENT], ax	;@008B9
	or	byte ptr es:[UNDEF_FLAGS], 40h	;@008BD
	ret	;@008C3
; GLOBAL_TYPE: the kind and type a GLOBAL declaration gave the undefined symbol ES (BL =
; UNDEF_KIND, AX = UNDEF_TYPE), BH its segment's size (0 none, 1 16-bit, 2 USE32); the symbol is
; marked used (UNDEF_FLAGS 80h).
GLOBAL_TYPE:	xor	bh, bh	;@008C4
	mov	cx, word ptr es:[UNDEF_SEGMENT]	;@008C6
	jcxz	@@2	;@008CB
	push	es	;@008CD
	mov	es, cx	;@008CE
	inc	bh	;@008D0
	test	byte ptr es:[SEG_ATTR], 1	;@008D2
	je	@@1	;@008D8
	inc	bh	;@008DA
@@1:	pop	es	;@008DC
@@2:	mov	bl, byte ptr es:[UNDEF_KIND]	;@008DD
	mov	ax, word ptr es:[UNDEF_TYPE]	;@008E2
	or	byte ptr es:[UNDEF_FLAGS], 80h	;@008E6
	ret	;@008EC
; CHECK_MACRO_NAME, CHECK_FIELD_NAME, CHECK_RECORD_NAME, CHECK_STRUC_NAME: a name being declared
; must be new or already of that kind: macro (2), record field (0Ah), record (0Dh), structure (3);
; else ERROR_SYMBOL_KIND. A new name that is a reserved word only gets the warning of
; CHECK_RESERVED_WORD. (Segments are kind 5, groups 6.)
CHECK_MACRO_NAME:	mov	bh, byte ptr es:[SYM_KIND]	;@008ED
	and	bh, 3Fh	;@008F2
	je	@@1	;@008F5
	cmp	bh, 2	;@008F7
	jne	@@2	;@008FA
	ret	;@008FC
@@1:	mov	bh, 9	;@008FD
	jmp	CHECK_RESERVED_WORD	;@008FF
@@2:	jmp	ERROR_SYMBOL_KIND	;@00902
; NEW_REPEAT_BLOCK: a block for a REPT, IRP, IRPC or % expansion: the source place it starts at.
NEW_REPEAT_BLOCK:	call	ALLOC_SYMBOL_DATA	;@00905
	mov	es, ax	;@00908
	mov	ax, word ptr ds:[LINE_SOURCE]	;@0090A
	mov	word ptr es:[DATA_SOURCE], ax	;@0090D
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@00911
	mov	word ptr es:[DATA_LINE], ax	;@00914
	mov	byte ptr es:[DATA_FLAGS], 0	;@00918
	call	FREE_MACRO_BODY	;@0091E
	or	byte ptr es:[DATA_FLAGS], 1	;@00921
	ret	;@00927
; FREE_PARAGRAPH: free the one-paragraph block ES.
FREE_PARAGRAPH:	mov	ax, es	;@00928
	mov	dx, 1	;@0092A
	call	far ptr FREE_BLOCK	;@0092D
	ret	;@00932
; DEFINE_MACRO_SYMBOL, DEFINE_RECORD_SYMBOL, DEFINE_STRUC_SYMBOL: make the symbol ES a macro (kind
; 2), a record or a structure, and set ES to its data block for this definition: a new symbol gets
; its first block, the symbol entry's own second paragraph (1A2Fh, VALUE_BLOCK_IN_SYMBOL); one
; already defined gets a new block in the first pass or the block of this source place in later
; passes (1A55h, VALUE_BLOCK_AGAIN). DEFINE_MACRO_SYMBOL then empties that block (FREE_MACRO_BODY:
; a defined block's old body and parameter list freed); the _2 entries mark it defined (DATA_FLAGS
; bit 0).
DEFINE_MACRO_SYMBOL:	mov	bx, offset VALUE_BLOCK_AGAIN	;@00933
	test	byte ptr es:[SYM_KIND], 3Fh	;@00936
	jne	@@1	;@0093C
	or	byte ptr es:[SYM_KIND], 2	;@0093E
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL	;@00944
@@1:	call	bx	;@00947
	mov	es, ax	;@00949
	jmp	FREE_MACRO_BODY	;@0094B
; DEFINE_MACRO_SYMBOL_2: DEFINE_MACRO_SYMBOL, then its data block marked defined (+6 bit 0).
DEFINE_MACRO_SYMBOL_2:	call	DEFINE_MACRO_SYMBOL	;@0094E
	or	byte ptr es:[DATA_FLAGS], 1	;@00951
	ret	;@00957
; ADD_MACRO_ARG, ADD_MACRO_LOCAL, ADD_MACRO_NAME: add a dummy argument (or a LOCAL name) to the
; macro ES's list: "Duplicate dummy argument" when it is there.
ADD_MACRO_ARG:	xor	bl, bl	;@00958
	jmp	short ADD_MACRO_NAME	;@0095A
ADD_MACRO_LOCAL:	mov	bl, 1	;@0095C
ADD_MACRO_NAME:	mov	dx, ax	;@0095E
	mov	di, 0Ah	;@00960
@@1:	mov	cx, word ptr es:[di]	;@00963
	jcxz	@@2	;@00966
	mov	es, cx	;@00968
	cmp	word ptr es:[MPARAM_SYMBOL], dx	;@0096A
	je	@@3	;@0096F
	mov	di, 0	;@00971
	jmp	@@1	;@00974
@@2:	call	ALLOC_SYMBOL_DATA	;@00976
	mov	word ptr es:[di], ax	;@00979
	mov	es, ax	;@0097C
	xor	ax, ax	;@0097E
	mov	word ptr es:[MPARAM_TEXT_LENGTH], ax	;@00980
	mov	word ptr es:[MPARAM_NEXT], ax	;@00984
	mov	word ptr es:[MPARAM_SYMBOL], dx	;@00988
	mov	byte ptr es:[MPARAM_LOCAL], bl	;@0098D
	ret	;@00992
@@3:	mov	di, dx	;@00993
	mov	cx, 1046h	;@00995
	jmp	ERROR_REPORT	;@00998
; MACRO_STORE_LINE: keep the line at SI (to its carriage return, which is kept) in a new handle
; and append the handle and length to the body list (MAC_BODY, four lines to a block) of the macro
; data block ES; a line whose first non-blank characters are ";;" is left out whole (a ";;" later
; in a line is kept).
MACRO_STORE_LINE:	mov	bx, si	;@0099B
	xor	cx, cx	;@0099D
@@1:	inc	cx	;@0099F
	lodsb	;@009A0
	cmp	al, 0Dh	;@009A1
	je	@@3	;@009A3
	cmp	al, 20h	;@009A5
	jbe	@@1	;@009A7
	cmp	word ptr [si-1], 3B3Bh	;@009A9
	je	@@7	;@009AE
@@2:	inc	cx	;@009B0
	lodsb	;@009B1
	cmp	al, 0Dh	;@009B2
	jne	@@2	;@009B4
@@3:	mov	ax, cx	;@009B6
	push	es	;@009B8
	call	far ptr ALLOC_HANDLE	;@009B9
	mov	dl, cl	;@009BE
	inc	cx	;@009C0
	shr	cx, 1	;@009C1
	mov	si, bx	;@009C3
	rep movsw	;@009C5
	mov	bx, ax	;@009C7
	pop	es	;@009C9
	mov	di, 8	;@009CA
@@4:	mov	cx, word ptr es:[di]	;@009CD
	jcxz	@@5	;@009D0
	mov	es, cx	;@009D2
	cmp	byte ptr es:[MBODY_COUNT], 4	;@009D4
	jne	@@6	;@009DA
	mov	di, 0	;@009DC
	jmp	@@4	;@009DF
@@5:	call	ALLOC_SYMBOL_DATA	;@009E1
	mov	word ptr es:[di], ax	;@009E4
	mov	es, ax	;@009E7
	xor	ax, ax	;@009E9
	mov	word ptr es:[MBODY_NEXT], ax	;@009EB
	mov	byte ptr es:[MBODY_COUNT], al	;@009EF
@@6:	mov	al, byte ptr es:[MBODY_COUNT]	;@009F3
	shl	al, 1	;@009F7
	add	al, byte ptr es:[MBODY_COUNT]	;@009F9
	cbw	;@009FE
	add	ax, 4	;@009FF
	inc	byte ptr es:[MBODY_COUNT]	;@00A02
	mov	di, ax	;@00A07
	mov	word ptr es:[di], bx	;@00A09
	mov	byte ptr es:[di+2], dl	;@00A0C
@@7:	ret	;@00A10
; CHECK_STRUC_MEMBER_NAME, DEFINE_STRUC_MEMBER: a structure member's name must be new
; (CHECK_RESERVED_WORD) or a member (kind 4); make the symbol ES a member of type code BL (20h
; added, MEMBER_KIND) and type CX (MEMBER_TYPE) at the location counter (MEMBER_OFFSET). A member
; already defined is checked to be the same ("Symbol already defined elsewhere" when not), unless
; PASS_FLAGS bit 2 or 3 is set, then its type and offset are stored again.
CHECK_STRUC_MEMBER_NAME:	mov	bh, byte ptr es:[SYM_KIND]	;@00A11
	and	bh, 3Fh	;@00A16
	je	@@1	;@00A19
	cmp	bh, 4	;@00A1B
	jne	@@2	;@00A1E
	ret	;@00A20
@@1:	mov	bh, 1	;@00A21
	jmp	CHECK_RESERVED_WORD	;@00A23
@@2:	jmp	ERROR_SYMBOL_KIND	;@00A26
DEFINE_STRUC_MEMBER:	or	bl, 20h	;@00A29
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@00A2C
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@00A2F
	test	byte ptr es:[SYM_KIND], 3Fh	;@00A33
	je	@@2	;@00A39
	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@00A3B
	jne	@@3	;@00A40
	cmp	bl, byte ptr es:[MEMBER_KIND]	;@00A42
	jne	@@1	;@00A47
	cmp	cx, word ptr es:[MEMBER_TYPE]	;@00A49
	jne	@@1	;@00A4E
	cmp	ax, word ptr es:[MEMBER_OFFSET]	;@00A50
	jne	@@1	;@00A55
	cmp	dx, word ptr es:[MEMBER_OFFSET_HIGH]	;@00A57
	jne	@@1	;@00A5C
	ret	;@00A5E
@@1:	mov	cx, 1017h	;@00A5F
	mov	di, es	;@00A62
	jmp	ERROR_REPORT	;@00A64
@@2:	or	byte ptr es:[SYM_KIND], 4	;@00A67
	mov	byte ptr es:[MEMBER_KIND], bl	;@00A6D
@@3:	mov	word ptr es:[MEMBER_TYPE], cx	;@00A72
	mov	word ptr es:[MEMBER_OFFSET], ax	;@00A77
	mov	word ptr es:[MEMBER_OFFSET_HIGH], dx	;@00A7B
	ret	;@00A80
; STRUC_MEMBER_FIELDS: the member ES's offset DX:AX, kind BL, type CX.
STRUC_MEMBER_FIELDS:	mov	ax, word ptr es:[MEMBER_OFFSET]	;@00A81
	mov	dx, word ptr es:[MEMBER_OFFSET_HIGH]	;@00A85
	mov	bl, byte ptr es:[MEMBER_KIND]	;@00A8A
	mov	cx, word ptr es:[MEMBER_TYPE]	;@00A8F
	ret	;@00A94
; CHECK_FIELD_NAME: a record field's name must be new (CHECK_RESERVED_WORD) or a field (kind 0Ah);
; else ERROR_SYMBOL_KIND.
CHECK_FIELD_NAME:	mov	bh, byte ptr es:[SYM_KIND]	;@00A95
	and	bh, 3Fh	;@00A9A
	je	@@1	;@00A9D
	cmp	bh, 0Ah	;@00A9F
	jne	@@2	;@00AA2
	ret	;@00AA4
@@1:	mov	bh, 1	;@00AA5
	jmp	CHECK_RESERVED_WORD	;@00AA7
@@2:	jmp	ERROR_SYMBOL_KIND	;@00AAA
; DEFINE_RECORD_FIELD_2: make the symbol ES a record field (kind 0Ah) of the record whose data
; block is AX (FIELD_RECORD), DH bits wide (FIELD_WIDTH), DL the width of the fields before it
; (FIELD_START; its shift is computed by RECORD_FIELD_SHIFT); a field already defined is checked
; to be the same ("Symbol already defined elsewhere" when not), unless PASS_FLAGS bit 2 or 3 is
; set, then stored again.
DEFINE_RECORD_FIELD_2:	test	byte ptr es:[SYM_KIND], 3Fh	;@00AAD
	je	@@2	;@00AB3
	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@00AB5
	jne	@@3	;@00ABA
	cmp	dl, byte ptr es:[FIELD_START]	;@00ABC
	jne	@@1	;@00AC1
	cmp	dh, byte ptr es:[FIELD_WIDTH]	;@00AC3
	jne	@@1	;@00AC8
	cmp	ax, word ptr es:[FIELD_RECORD]	;@00ACA
	jne	@@1	;@00ACF
	ret	;@00AD1
@@1:	mov	cx, 1017h	;@00AD2
	mov	di, es	;@00AD5
	jmp	ERROR_REPORT	;@00AD7
@@2:	or	byte ptr es:[SYM_KIND], 0Ah	;@00ADA
@@3:	mov	byte ptr es:[FIELD_START], dl	;@00AE0
	mov	byte ptr es:[FIELD_WIDTH], dh	;@00AE5
	mov	word ptr es:[FIELD_RECORD], ax	;@00AEA
	ret	;@00AEE
; RECORD_FIELD_SHIFT: DX:AX = the field ES's shift within its record.
RECORD_FIELD_SHIFT:	push	es	;@00AEF
	mov	es, word ptr es:[FIELD_RECORD]	;@00AF0
	mov	al, byte ptr es:[REC_WIDTH]	;@00AF5
	pop	es	;@00AF9
	sub	al, byte ptr es:[FIELD_START]	;@00AFA
	sub	al, byte ptr es:[FIELD_WIDTH]	;@00AFF
	xor	ah, ah	;@00B04
	xor	dx, dx	;@00B06
	ret	;@00B08
; CHECK_RECORD_NAME: a RECORD's name must be new (CHECK_RESERVED_WORD) or a record (kind 0Dh); else
; ERROR_SYMBOL_KIND.
CHECK_RECORD_NAME:	mov	bh, byte ptr es:[SYM_KIND]	;@00B09
	and	bh, 3Fh	;@00B0E
	je	@@1	;@00B11
	cmp	bh, 0Dh	;@00B13
	jne	@@2	;@00B16
	ret	;@00B18
@@1:	mov	bh, 1	;@00B19
	jmp	CHECK_RESERVED_WORD	;@00B1B
@@2:	jmp	ERROR_SYMBOL_KIND	;@00B1E
; DEFINE_RECORD_SYMBOL: make the symbol ES a record (kind 0Dh); ES its data block, its width (+8)
; and +0Ah
; cleared when it is not yet defined.
DEFINE_RECORD_SYMBOL:	mov	bx, offset VALUE_BLOCK_AGAIN	;@00B21
	test	byte ptr es:[SYM_KIND], 3Fh	;@00B24
	jne	@@1	;@00B2A
	or	byte ptr es:[SYM_KIND], 0Dh	;@00B2C
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL	;@00B32
@@1:	call	bx	;@00B35
	mov	es, ax	;@00B37
	test	byte ptr es:[DATA_FLAGS], 1	;@00B39
	jne	@@2	;@00B3F
	xor	ax, ax	;@00B41
	mov	word ptr es:[REC_FIELDS], ax	;@00B43
	mov	word ptr es:[REC_WIDTH], ax	;@00B47
@@2:	ret	;@00B4B
; DEFINE_RECORD_SYMBOL_2: DEFINE_RECORD_SYMBOL, then its data block marked defined (+6 bit 0).
DEFINE_RECORD_SYMBOL_2:	call	DEFINE_RECORD_SYMBOL	;@00B4C
	or	byte ptr es:[DATA_FLAGS], 1	;@00B4F
	ret	;@00B55
; SET_RECORD_WIDTH: a record's width AX bits (+8): its type byte, word or doubleword (21h, 22h,
; 23h; +0Ch); with debug information (OPTION_FLAGS 4000h: /zi, or the undocumented /zz), when
; PASS_FLAGS bits 0-1 are clear, the debug type records of its fields and of the record itself
; (NEW_OBJ_RECORD_FIELD, NEW_OBJ_STRUC_TYPE).
SET_RECORD_WIDTH:	mov	bl, 21h	;@00B56
	cmp	ax, 8	;@00B58
	jbe	@@1	;@00B5B
	mov	bl, 22h	;@00B5D
	cmp	ax, 10h	;@00B5F
	jbe	@@1	;@00B62
	mov	bl, 23h	;@00B64
@@1:	mov	word ptr es:[REC_WIDTH], ax	;@00B66
	mov	byte ptr es:[REC_TYPE], bl	;@00B6A
	test	word ptr ds:[OPTION_FLAGS], 4000h	;@00B6F
	jne	@@2	;@00B75
	ret	;@00B77
@@2:	test	byte ptr ds:[PASS_FLAGS], 3	;@00B78
	jne	@@3	;@00B7D
	mov	cx, word ptr es:[REC_FIELDS]	;@00B7F
	push	dx	;@00B84
	push	es	;@00B85
	call	@@4	;@00B86
	call	far ptr NEW_TYPE_INDEXES	;@00B89
	pop	es	;@00B8E
	mov	dx, bx	;@00B8F
	mov	word ptr es:[REC_DEBUG_TYPE], dx	;@00B91
	mov	bl, byte ptr es:[REC_TYPE]	;@00B96
	pop	ax	;@00B9B
	mov	es, ax	;@00B9C
	and	bl, 0DFh	;@00B9E
	xor	bh, bh	;@00BA1
	mov	bl, byte ptr [bx+TYPE_SIZE_TABLE]	;@00BA3
	push	si	;@00BA7
	mov	si, bx	;@00BA8
	push	es	;@00BAA
	push	dx	;@00BAB
	call	SYMBOL_NAME	;@00BAC
	call	far ptr ADDRESS_HANDLE	;@00BAF
	xor	di, di	;@00BB4
	pop	bp	;@00BB6
	push	bp	;@00BB7
	call	far ptr NEW_OBJ_STRUC_TYPE	;@00BB8
	pop	bx	;@00BBD
	pop	es	;@00BBE
	call	NOTE_STRUC_DEBUG_NAME	;@00BBF
	pop	si	;@00BC2
@@3:	ret	;@00BC3
@@4:	jcxz	@@3	;@00BC4
	mov	es, cx	;@00BC6
	mov	cx, word ptr es:[RFNODE_NEXT]	;@00BC8
	push	es	;@00BCD
	call	@@4	;@00BCE
	pop	es	;@00BD1
	mov	bl, byte ptr es:[RFNODE_WIDTH]	;@00BD2
	and	bl, bl	;@00BD7
	je	@@3	;@00BD9
	mov	es, word ptr es:[RFNODE_FIELD]	;@00BDB
	push	si	;@00BE0
	call	SYMBOL_NAME	;@00BE1
	call	far ptr ADDRESS_HANDLE	;@00BE4
	mov	bp, word ptr ds:[DEBUG_TYPE_INDEXES+6]	;@00BE9
	call	far ptr NEW_OBJ_RECORD_FIELD	;@00BED
	pop	si	;@00BF2
	ret	;@00BF3
; RECORD_DEFAULT_VALUE: DX:AX = a value of the record ES, its fields' values packed together (the
; first field highest): for each field the routine SI is called with DX:AX its default
; (RFNODE_DEFAULT) and returns the value to use in DX:AX, which is cut to the field's width.
RECORD_DEFAULT_VALUE:	call	SYMBOL_DATA	;@00BF4
	mov	es, ax	;@00BF7
	xor	ax, ax	;@00BF9
	xor	dx, dx	;@00BFB
	mov	cx, word ptr es:[REC_FIELDS]	;@00BFD
@@1:	jcxz	@@4	;@00C02
	mov	es, cx	;@00C04
	xor	di, di	;@00C06
	xor	cx, cx	;@00C08
	mov	bl, byte ptr es:[RFNODE_WIDTH]	;@00C0A
	and	bl, bl	;@00C0F
	je	@@3	;@00C11
@@2:	shl	ax, 1	;@00C13
	rcl	dx, 1	;@00C15
	stc	;@00C17
	rcl	cx, 1	;@00C18
	rcl	di, 1	;@00C1A
	dec	bl	;@00C1C
	jne	@@2	;@00C1E
@@3:	push	word ptr es:[RFNODE_NEXT]	;@00C20
	push	ax	;@00C25
	push	dx	;@00C26
	push	cx	;@00C27
	push	di	;@00C28
	push	si	;@00C29
	mov	ax, word ptr es:[RFNODE_DEFAULT]	;@00C2A
	mov	dx, word ptr es:[RFNODE_DEFAULT+2]	;@00C2E
	call	si	;@00C33
	pop	si	;@00C35
	pop	di	;@00C36
	pop	cx	;@00C37
	and	cx, ax	;@00C38
	and	di, dx	;@00C3A
	pop	dx	;@00C3C
	pop	ax	;@00C3D
	or	ax, cx	;@00C3E
	or	dx, di	;@00C40
	pop	cx	;@00C42
	jmp	@@1	;@00C43
@@4:	ret	;@00C45
; RECORD_TYPE_INFO: a record's width (AX), type code BL (21h..23h) and debug type index BP, from
; its data block when it is defined (called after IS_RECORD) (formerly STRUC_DEFAULT_INFO).
RECORD_TYPE_INFO:	call	SYMBOL_DATA	;@00C46
	mov	es, ax	;@00C49
	test	byte ptr es:[DATA_FLAGS], 1	;@00C4B
	je	@@1	;@00C51
	mov	ax, word ptr es:[REC_WIDTH]	;@00C53
	mov	bl, byte ptr es:[REC_TYPE]	;@00C57
	mov	bp, word ptr es:[REC_DEBUG_TYPE]	;@00C5C
@@1:	ret	;@00C61
; CHECK_STRUC_NAME: a STRUC's name must be new (CHECK_RESERVED_WORD) or a structure (kind 3); else
; ERROR_SYMBOL_KIND.
CHECK_STRUC_NAME:	mov	bh, byte ptr es:[SYM_KIND]	;@00C62
	and	bh, 3Fh	;@00C67
	je	@@1	;@00C6A
	cmp	bh, 3	;@00C6C
	jne	@@2	;@00C6F
	ret	;@00C71
@@1:	mov	bh, 9	;@00C72
	jmp	CHECK_RESERVED_WORD	;@00C74
@@2:	jmp	ERROR_SYMBOL_KIND	;@00C77
; DEFINE_STRUC_SYMBOL: make the symbol ES a structure (kind 3); ES its data block; when that is
; not yet defined, its default value's data entry (STRUCD_ITEM, +8) and member list
; (STRUCD_MEMBERS, +0Ah) are cleared.
DEFINE_STRUC_SYMBOL:	mov	bx, offset VALUE_BLOCK_AGAIN	;@00C7A
	test	byte ptr es:[SYM_KIND], 3Fh	;@00C7D
	jne	@@1	;@00C83
	or	byte ptr es:[SYM_KIND], 3	;@00C85
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL	;@00C8B
@@1:	call	bx	;@00C8E
	mov	es, ax	;@00C90
	test	byte ptr es:[DATA_FLAGS], 1	;@00C92
	jne	@@2	;@00C98
	xor	ax, ax	;@00C9A
	mov	word ptr es:[STRUCD_MEMBERS], ax	;@00C9C
	mov	word ptr es:[STRUCD_ITEM], ax	;@00CA0
@@2:	ret	;@00CA4
; STRUC_TYPE_ITEM: STRUC: the structure ES defined (DEFINE_STRUC_SYMBOL, ES its data block) and AX
; its data entry (STRUCD_ITEM): made (NEW_DATA_ENTRY, a stand-alone entry with the next debug type
; index) when the data block is not yet defined, which is then marked defined; an existing one has
; its contents freed (FAR_FREE_OBJ_CHILDREN) when PASS_FLAGS bit 2 or 3 is set, to be made again.
STRUC_TYPE_ITEM:	call	DEFINE_STRUC_SYMBOL	;@00CA5
	test	byte ptr es:[DATA_FLAGS], 1	;@00CA8
	je	@@2	;@00CAE
	mov	ax, word ptr es:[STRUCD_ITEM]	;@00CB0
	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@00CB4
	je	@@1	;@00CB9
	push	es	;@00CBB
	push	ax	;@00CBC
	call	far ptr FAR_FREE_OBJ_CHILDREN	;@00CBD
	pop	ax	;@00CC2
	pop	es	;@00CC3
@@1:	ret	;@00CC4
@@2:	push	es	;@00CC5
	xor	ax, ax	;@00CC6
	call	far ptr NEW_DATA_ENTRY	;@00CC8
	pop	es	;@00CCD
	mov	word ptr es:[STRUCD_ITEM], ax	;@00CCE
	or	byte ptr es:[DATA_FLAGS], 1	;@00CD2
	ret	;@00CD8
; STRUC_DATA_ITEM: AX = the structure symbol ES's data entry (STRUCD_ITEM, made by
; STRUC_TYPE_ITEM), the item that carries its size (+10h, STRUCTURE_SIZE) and debug type index
; (+14h, STRUCTURE_TYPE); zero flag clear when the structure is defined (DATA_FLAGS bit 0)
; (formerly STRUC_TYPE_INDEX).
STRUC_DATA_ITEM:	call	SYMBOL_DATA	;@00CD9
	mov	es, ax	;@00CDC
	test	byte ptr es:[DATA_FLAGS], 1	;@00CDE
	mov	ax, word ptr es:[STRUCD_ITEM]	;@00CE4
	ret	;@00CE8
; ADD_RECORD_FIELD, ADD_STRUC_MEMBER: ADD_RECORD_FIELD appends the field AX (width BL, default
; DI:CX) to the field list (REC_FIELDS) of the record data block ES; ADD_STRUC_MEMBER appends the
; member AX (type code BL, 20h added; type symbol DX; offset the location counter) to the member
; list (STRUCD_MEMBERS) of the structure symbol ES's data block. An entry already in the list is
; checked instead (the field's default; the member's offset, type code and type): "Symbol already
; defined elsewhere" when it differs.
ADD_RECORD_FIELD:	push	cx	;@00CE9
	push	di	;@00CEA
	mov	dx, ax	;@00CEB
	mov	di, 0Ah	;@00CED
@@1:	mov	cx, word ptr es:[di]	;@00CF0
	jcxz	@@2	;@00CF3
	mov	es, cx	;@00CF5
	cmp	word ptr es:[RFNODE_FIELD], dx	;@00CF7
	je	@@3	;@00CFC
	mov	di, 0	;@00CFE
	jmp	@@1	;@00D01
@@2:	call	ALLOC_SYMBOL_DATA	;@00D03
	mov	word ptr es:[di], ax	;@00D06
	mov	es, ax	;@00D09
	xor	ax, ax	;@00D0B
	mov	word ptr es:[RFNODE_NEXT], ax	;@00D0D
	mov	word ptr es:[RFNODE_FIELD], dx	;@00D11
	mov	byte ptr es:[RFNODE_WIDTH], bl	;@00D16
	pop	word ptr es:[RFNODE_DEFAULT+2]	;@00D1B
	pop	word ptr es:[RFNODE_DEFAULT]	;@00D20
	ret	;@00D25
@@3:	pop	di	;@00D26
	pop	cx	;@00D27
	cmp	cx, word ptr es:[RFNODE_DEFAULT]	;@00D28
	jne	@@4	;@00D2D
	cmp	di, word ptr es:[RFNODE_DEFAULT+2]	;@00D2F
	jne	@@4	;@00D34
	ret	;@00D36
@@4:	mov	cx, 1017h	;@00D37
	jmp	ERROR_REPORT	;@00D3A
ADD_STRUC_MEMBER:	or	bl, 20h	;@00D3D
	push	ax	;@00D40
	push	bx	;@00D41
	push	dx	;@00D42
	call	SYMBOL_DATA	;@00D43
	mov	es, ax	;@00D46
	pop	dx	;@00D48
	pop	bx	;@00D49
	pop	ax	;@00D4A
	push	dx	;@00D4B
	mov	dx, ax	;@00D4C
	mov	di, 0Ah	;@00D4E
@@1:	mov	cx, word ptr es:[di]	;@00D51
	jcxz	@@2	;@00D54
	mov	es, cx	;@00D56
	cmp	word ptr es:[SMNODE_MEMBER], dx	;@00D58
	je	@@4	;@00D5D
	mov	di, 0	;@00D5F
	jmp	@@1	;@00D62
@@2:	call	ALLOC_SYMBOL_DATA	;@00D64
	mov	word ptr es:[di], ax	;@00D67
	mov	es, ax	;@00D6A
	xor	ax, ax	;@00D6C
	mov	word ptr es:[SMNODE_NEXT], ax	;@00D6E
	mov	word ptr es:[SMNODE_MEMBER], dx	;@00D72
	mov	byte ptr es:[SMNODE_KIND], bl	;@00D77
	pop	word ptr es:[SMNODE_TYPE]	;@00D7C
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@00D81
	mov	word ptr es:[SMNODE_OFFSET], ax	;@00D84
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@00D88
	mov	word ptr es:[SMNODE_OFFSET+2], ax	;@00D8B
	ret	;@00D8F
@@4:	mov	di, dx	;@00D90
	pop	dx	;@00D92
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@00D93
	cmp	ax, word ptr es:[SMNODE_OFFSET]	;@00D96
	jne	@@3	;@00D9B
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@00D9D
	cmp	ax, word ptr es:[SMNODE_OFFSET+2]	;@00DA0
	jne	@@3	;@00DA5
	cmp	bl, byte ptr es:[SMNODE_KIND]	;@00DA7
	jne	@@3	;@00DAC
	cmp	dx, word ptr es:[SMNODE_TYPE]	;@00DAE
	jne	@@3	;@00DB3
	ret	;@00DB5
@@3:	mov	cx, 1017h	;@00DB6
	jmp	ERROR_REPORT	;@00DB9
; FIND_STRUC_MEMBER: the member AX of the structure symbol ES: zero flag set (nothing else) when
; the structure is not defined; else zero flag clear with BL the member's type code (20h set), CX
; its type symbol and DX:AX its offset; a name not in the member list is "ID not member of
; structure", with BL 20h and DX:AX 0.
FIND_STRUC_MEMBER:	push	ax	;@00DBC
	call	SYMBOL_DATA	;@00DBD
	pop	di	;@00DC0
	mov	es, ax	;@00DC1
	test	byte ptr es:[DATA_FLAGS], 1	;@00DC3
	je	@@3	;@00DC9
	mov	cx, word ptr es:[STRUCD_MEMBERS]	;@00DCB
@@1:	jcxz	@@2	;@00DD0
	mov	es, cx	;@00DD2
	mov	cx, word ptr es:[SMNODE_NEXT]	;@00DD4
	cmp	word ptr es:[SMNODE_MEMBER], di	;@00DD9
	jne	@@1	;@00DDE
	mov	bl, byte ptr es:[SMNODE_KIND]	;@00DE0
	mov	cx, word ptr es:[SMNODE_TYPE]	;@00DE5
	mov	ax, word ptr es:[SMNODE_OFFSET]	;@00DEA
	mov	dx, word ptr es:[SMNODE_OFFSET+2]	;@00DEE
	and	di, di	;@00DF3
	ret	;@00DF5
@@2:	mov	cx, 104Ch	;@00DF6
	call	ERROR_REPORT	;@00DF9
	mov	bl, 20h	;@00DFC
	xor	ax, ax	;@00DFE
	xor	dx, dx	;@00E00
	and	bl, bl	;@00E02
@@3:	ret	;@00E04
; FOR_EACH_STRUC_MEMBER, FOR_EACH_RECORD_FIELD: the routine SI called for each member of the
; structure ES (with ES the member, DX:AX its offset, BL its type code, CX its type symbol), or
; each field of the record ES (with ES the field, CL its width, CH its shift).
FOR_EACH_STRUC_MEMBER:	call	SYMBOL_DATA	;@00E05
	mov	es, ax	;@00E08
	mov	cx, word ptr es:[STRUCD_MEMBERS]	;@00E0A
@@1:	jcxz	@@2	;@00E0F
	mov	es, cx	;@00E11
	mov	ax, word ptr es:[SMNODE_OFFSET]	;@00E13
	mov	dx, word ptr es:[SMNODE_OFFSET+2]	;@00E17
	mov	bl, byte ptr es:[SMNODE_KIND]	;@00E1C
	mov	cx, word ptr es:[SMNODE_TYPE]	;@00E21
	push	word ptr es:[SMNODE_NEXT]	;@00E26
	mov	es, word ptr es:[SMNODE_MEMBER]	;@00E2B
	push	si	;@00E30
	call	si	;@00E31
	pop	si	;@00E33
	pop	cx	;@00E34
	jmp	@@1	;@00E35
@@2:	ret	;@00E37
FOR_EACH_RECORD_FIELD:	call	SYMBOL_DATA	;@00E38
	mov	es, ax	;@00E3B
	mov	bl, byte ptr es:[REC_WIDTH]	;@00E3D
	mov	cx, word ptr es:[REC_FIELDS]	;@00E42
@@1:	jcxz	@@2	;@00E47
	mov	es, cx	;@00E49
	push	word ptr es:[RFNODE_NEXT]	;@00E4B
	mov	es, word ptr es:[RFNODE_FIELD]	;@00E50
	mov	cl, byte ptr es:[FIELD_WIDTH]	;@00E55
	mov	ch, bl	;@00E5A
	sub	ch, byte ptr es:[FIELD_START]	;@00E5C
	sub	ch, cl	;@00E61
	push	bx	;@00E63
	push	si	;@00E64
	call	si	;@00E65
	pop	si	;@00E67
	pop	bx	;@00E68
	pop	cx	;@00E69
	jmp	@@1	;@00E6A
@@2:	ret	;@00E6C
; CHECK_FIELD_NAME_KIND: the symbol ES as the name of a label kept per source place (kind 0Fh, MLABEL_*;
; not a record field, those are kind 0Ah): undefined goes to CHECK_RESERVED_WORD, kind 0Fh is fine,
; any other kind is an error (inferred).
CHECK_FIELD_NAME_KIND	label	near
	mov	bl, byte ptr es:[SYM_KIND]	;@00E6D
	and	bl, 3Fh	;@00E72
	je	@@3	;@00E75
	cmp	bl, 0Fh	;@00E77
	jne	@@4	;@00E7A
	ret	;@00E7C
@@3:	mov	bh, 1	;@00E7D
	jmp	CHECK_RESERVED_WORD	;@00E7F
@@4:	jmp	ERROR_SYMBOL_KIND	;@00E82
; NEW_RECORD_FIELD: the label ES kept per source place (kind 0Fh; despite the name, not a record
; field) defined here: a new instance block (INST_*) for this place, linked in source order (inferred).
NEW_RECORD_FIELD	label	near
	test	byte ptr es:[SYM_KIND], 3Fh	;@00E85
	jne	@@7	;@00E8B
	or	byte ptr es:[SYM_KIND], 0Fh	;@00E8D
	call	near ptr SYMBOL_POOL_ALLOC	;@00E93
	mov	word ptr es:[MLABEL_FIRST], ax	;@00E96
@@5:	mov	word ptr es:[MLABEL_CURRENT], ax	;@00E9A
	mov	es, ax	;@00E9E
	mov	word ptr es:[INST_NEXT], 0	;@00EA0
	mov	ax, word ptr ds:[SCOPE_START_LINE]	;@00EA7
	mov	word ptr es:[INST_LINE], ax	;@00EAA
	mov	ax, word ptr ds:[SCOPE_START_SOURCE]	;@00EAE
	mov	word ptr es:[INST_SOURCE], ax	;@00EB1
	mov	ax, word ptr ds:[CURRENT_SEGMENT]	;@00EB5
	mov	word ptr es:[INST_SEGMENT], ax	;@00EB8
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@00EBC
	mov	word ptr es:[INST_OFFSET], ax	;@00EBF
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@00EC3
	mov	word ptr es:[INST_OFFSET_HIGH], ax	;@00EC6
	push	es	;@00ECA
	call	CS_ASSUMED_SEGMENT	;@00ECB
	pop	es	;@00ECE
	je	@@6	;@00ECF
	push	bx	;@00ED1
	mov	cx, 5Dh	;@00ED2
	call	ERROR_REPORT	;@00ED5
	pop	bx	;@00ED8
@@6:	mov	word ptr es:[INST_CS_SEGMENT], ax	;@00ED9
	mov	word ptr es:[INST_CS_FRAME], bx	;@00EDD
	ret	;@00EE2
@@7:	mov	cx, word ptr es:[MLABEL_CURRENT]	;@00EE3
	test	byte ptr ds:[PASS_FLAGS], 0Fh	;@00EE8
	jne	@@10	;@00EED
	push	es	;@00EEF
	mov	es, cx	;@00EF0
	mov	ax, word ptr ds:[SCOPE_START_LINE]	;@00EF2
	cmp	ax, word ptr es:[INST_LINE]	;@00EF5
	jne	@@8	;@00EFA
	mov	ax, word ptr ds:[SCOPE_START_SOURCE]	;@00EFC
	cmp	ax, word ptr es:[INST_SOURCE]	;@00EFF
	je	@@9	;@00F04
@@8:	call	near ptr SYMBOL_POOL_ALLOC	;@00F06
	mov	word ptr es:[INST_NEXT], ax	;@00F09
	pop	es	;@00F0D
	jmp	@@5	;@00F0E
@@9:	pop	es	;@00F10
	mov	di, es	;@00F11
	mov	cx, 1017h	;@00F13
	jmp	ERROR_REPORT	;@00F16
@@10:	test	byte ptr ds:[PASS_FLAGS], 3	;@00F19
	jne	@@13	;@00F1E
	push	es	;@00F20
	mov	es, cx	;@00F21
	mov	ax, word ptr ds:[SCOPE_START_LINE]	;@00F23
	mov	dx, word ptr ds:[SCOPE_START_SOURCE]	;@00F26
	mov	cx, word ptr es:[INST_LINE]	;@00F2A
	mov	di, word ptr es:[INST_SOURCE]	;@00F2F
	call	far ptr COMPARE_SOURCE_POSITIONS	;@00F34
	jb	@@15	;@00F39
@@11:	je	@@14	;@00F3B
	mov	cx, word ptr es:[INST_NEXT]	;@00F3D
	jcxz	@@8	;@00F42
	mov	bx, es	;@00F44
	mov	es, cx	;@00F46
@@12:	mov	ax, word ptr ds:[SCOPE_START_LINE]	;@00F48
	mov	dx, word ptr ds:[SCOPE_START_SOURCE]	;@00F4B
	mov	cx, word ptr es:[INST_LINE]	;@00F4F
	mov	di, word ptr es:[INST_SOURCE]	;@00F54
	call	far ptr COMPARE_SOURCE_POSITIONS	;@00F59
	jae	@@11	;@00F5E
	mov	dx, es	;@00F60
	call	near ptr SYMBOL_POOL_ALLOC	;@00F62
	pop	es	;@00F65
	push	ax	;@00F66
	push	bx	;@00F67
	push	dx	;@00F68
	call	@@5	;@00F69
	pop	word ptr es:[INST_NEXT]	;@00F6C
	pop	ax	;@00F71
	mov	es, ax	;@00F72
	pop	word ptr es:[INST_NEXT]	;@00F74
@@13:	ret	;@00F79
@@14:	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@00F7A
	mov	word ptr es:[INST_OFFSET], ax	;@00F7D
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]	;@00F81
	mov	word ptr es:[INST_OFFSET_HIGH], ax	;@00F84
	mov	ax, es	;@00F88
	pop	es	;@00F8A
	mov	word ptr es:[MLABEL_CURRENT], ax	;@00F8B
	ret	;@00F8F
@@15:	pop	es	;@00F90
	mov	ax, word ptr es:[MLABEL_FIRST]	;@00F91
	push	es	;@00F95
	mov	es, ax	;@00F96
	mov	ax, word ptr ds:[SCOPE_START_LINE]	;@00F98
	mov	dx, word ptr ds:[SCOPE_START_SOURCE]	;@00F9B
	mov	cx, word ptr es:[INST_LINE]	;@00F9F
	mov	di, word ptr es:[INST_SOURCE]	;@00FA4
	call	far ptr COMPARE_SOURCE_POSITIONS	;@00FA9
	jae	@@12	;@00FAE
	mov	dx, es	;@00FB0
	call	near ptr SYMBOL_POOL_ALLOC	;@00FB2
	push	ax	;@00FB5
	push	dx	;@00FB6
	call	@@5	;@00FB7
	pop	word ptr es:[INST_NEXT]	;@00FBA
	pop	ax	;@00FBF
	pop	es	;@00FC0
	mov	word ptr es:[MLABEL_FIRST], ax	;@00FC1
	ret	;@00FC5
; LABEL_DEFINED_HERE: the location of the kind 0Fh label ES in the current scope. In the first
; pass (PASS_FLAGS bits 0-3 clear) zero flag clear when its current instance (MLABEL_CURRENT) was
; not made for the current scope (SCOPE_START_SOURCE, SCOPE_START_LINE). In later passes the
; instance in force at the current source line is looked up (COMPARE_SOURCE_POSITIONS along the
; chain from MLABEL_CURRENT, or from MLABEL_FIRST when the line is not after MLABEL_CURRENT's
; place: the last instance made before the line) and made MLABEL_CURRENT; when the line comes
; before the first instance, the last instance is used and MLABEL_CURRENT is left as it is. With
; zero flag set: SI its segment, DI the segment's group (when it has one; else the segment), DX:AX
; its offset, BL 1 (2 for a USE32 segment), CX and BP its CS assumption and frame.
LABEL_DEFINED_HERE:	test	byte ptr ds:[PASS_FLAGS], 0Fh	;@00FC6
	jne	@@2	;@00FCB
	mov	ax, word ptr es:[MLABEL_CURRENT]	;@00FCD
	push	es	;@00FD1
	mov	es, ax	;@00FD2
	mov	ax, word ptr es:[INST_LINE]	;@00FD4
	cmp	ax, word ptr ds:[SCOPE_START_LINE]	;@00FD8
	jne	@@1	;@00FDC
	mov	ax, word ptr es:[INST_SOURCE]	;@00FDE
	cmp	ax, word ptr ds:[SCOPE_START_SOURCE]	;@00FE2
	je	@@5	;@00FE6
@@1:	pop	es	;@00FE8
	ret	;@00FE9
@@2:	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@00FEA
	mov	dx, word ptr ds:[LINE_SOURCE]	;@00FED
	mov	cx, word ptr es:[MLABEL_CURRENT]	;@00FF1
	push	es	;@00FF6
	mov	es, cx	;@00FF7
	mov	di, word ptr es:[INST_SOURCE]	;@00FF9
	mov	cx, word ptr es:[INST_LINE]	;@00FFE
	call	far ptr COMPARE_SOURCE_POSITIONS	;@01003
	jb	@@8	;@01008
	je	@@8	;@0100A
@@3:	mov	cx, word ptr es:[INST_NEXT]	;@0100C
	mov	bx, es	;@01011
	jcxz	@@4	;@01013
	mov	es, cx	;@01015
	mov	di, word ptr es:[INST_SOURCE]	;@01017
	mov	cx, word ptr es:[INST_LINE]	;@0101C
	call	far ptr COMPARE_SOURCE_POSITIONS	;@01021
	je	@@4	;@01026
	jae	@@3	;@01028
@@4:	pop	es	;@0102A
	mov	word ptr es:[MLABEL_CURRENT], bx	;@0102B
	push	es	;@01030
	mov	es, bx	;@01031
@@5:	mov	si, word ptr es:[INST_SEGMENT]	;@01033
	mov	di, si	;@01038
	mov	ax, word ptr es:[INST_OFFSET]	;@0103A
	mov	dx, word ptr es:[INST_OFFSET_HIGH]	;@0103E
	push	es	;@01043
	mov	es, di	;@01044
	test	byte ptr es:[SEG_ATTR], 1	;@01046
	mov	bl, 1	;@0104C
	je	@@6	;@0104E
	inc	bl	;@01050
@@6:	mov	es, di	;@01052
	cmp	word ptr es:[SEG_GROUP], 0	;@01054
	je	@@7	;@0105A
	and	di, di	;@0105C
	je	@@7	;@0105E
	xor	di, di	;@01060
	mov	di, word ptr es:[SEG_GROUP]	;@01062
@@7:	pop	es	;@01067
	pop	cx	;@01068
	mov	cx, word ptr es:[INST_CS_SEGMENT]	;@01069
	mov	bp, word ptr es:[INST_CS_FRAME]	;@0106E
	ret	;@01073
@@8:	pop	es	;@01074
	mov	cx, word ptr es:[MLABEL_FIRST]	;@01075
	push	es	;@0107A
	mov	es, cx	;@0107B
	mov	di, word ptr es:[INST_SOURCE]	;@0107D
	mov	cx, word ptr es:[INST_LINE]	;@01082
	call	far ptr COMPARE_SOURCE_POSITIONS	;@01087
	jb	@@9	;@0108C
	jmp	@@3	;@0108E
@@9:	mov	cx, word ptr es:[INST_NEXT]	;@01091
	jcxz	@@5	;@01096
	mov	es, cx	;@01098
	jmp	@@9	;@0109A
; CHECK_LABEL_NAME: a label's name ES must be new (CHECK_RESERVED_WORD, BH 1) or already a label
; of the kind BL (20h added; BH then 0), for kind 2Ah also of the same type AX (LABEL_TYPE; BH
; then 2Ah); zero flag set when it may be defined, else ERROR_SYMBOL_KIND (zero flag clear).
CHECK_LABEL_NAME:	mov	bh, byte ptr es:[SYM_KIND]	;@0109C
	and	bh, 3Fh	;@010A1
	je	@@2	;@010A4
	mov	cx, word ptr es:[LABEL_TYPE]	;@010A6
	or	bl, 20h	;@010AB
	cmp	bl, bh	;@010AE
	jne	@@3	;@010B0
	cmp	bl, 2Ah	;@010B2
	jne	@@1	;@010B5
	cmp	ax, cx	;@010B7
	jne	@@3	;@010B9
	ret	;@010BB
@@1:	xor	bh, bh	;@010BC
	ret	;@010BE
@@2:	mov	bh, 1	;@010BF
	jmp	CHECK_RESERVED_WORD	;@010C1
@@3:	jmp	ERROR_SYMBOL_KIND	;@010C4
; DEFINE_COMM_SYMBOL, DEFINE_EXTRN_LABEL: make the symbol ES a communal variable (count DI:CX,
; LABEL_LENGTH) or an EXTRN item's external label, of the kind BL (20h added) and type AX
; (LABEL_TYPE). A new one gets its kind and its object item (NEW_OBJ_COMM or NEW_OBJ_EXTERN, with
; its debug type from DEBUG_TYPE) as its offset, at the current segment or, outside any segment,
; the symbol itself (SET_SYMBOL_LOCATION). One already defined must be at that same segment, else
; ERROR_EXTRN_ALREADY_DEFINED.
DEFINE_COMM_SYMBOL:	mov	word ptr es:[LABEL_LENGTH], cx	;@010C7
	mov	word ptr es:[LABEL_LENGTH_HIGH], di	;@010CC
	mov	word ptr es:[LABEL_TYPE], ax	;@010D1
	or	bl, 20h	;@010D5
	test	byte ptr es:[SYM_KIND], 3Fh	;@010D8
	jne	@@3	;@010DE
	or	byte ptr es:[SYM_KIND], bl	;@010E0
	push	bx	;@010E5
	push	dx	;@010E6
	push	si	;@010E7
	mov	ax, word ptr es:[LABEL_TYPE]	;@010E8
	call	DEBUG_TYPE	;@010EC
	pop	di	;@010EF
	pop	ax	;@010F0
	pop	cx	;@010F1
	push	es	;@010F2
	mov	si, ax	;@010F3
	mov	cl, byte ptr es:[SYM_NUMBER+1]	;@010F5
	rol	cl, 1	;@010FA
	and	cl, 1	;@010FC
	add	cl, byte ptr es:[SYM_NAME_LENGTH]	;@010FF
	mov	ax, word ptr es:[SYM_NAME_HANDLE]	;@01104
	push	bx	;@01108
	mov	bx, word ptr es:[LABEL_LENGTH]	;@01109
	mov	dx, word ptr es:[LABEL_LENGTH_HIGH]	;@0110E
	pop	bp	;@01113
	call	far ptr NEW_OBJ_COMM	;@01114
	pop	es	;@01119
	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@0111A
	and	cx, cx	;@0111E
	jne	@@1	;@01120
	mov	cx, es	;@01122
@@1:	xor	dx, dx	;@01124
	push	word ptr es:[LABEL_LENGTH]	;@01126
	push	word ptr es:[LABEL_LENGTH_HIGH]	;@0112B
	call	SET_SYMBOL_LOCATION	;@01130
	pop	word ptr es:[LABEL_LENGTH_HIGH]	;@01133
	pop	word ptr es:[LABEL_LENGTH]	;@01138
@@2:	ret	;@0113D
@@3:	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@0113E
	and	cx, cx	;@01142
	jne	@@4	;@01144
	mov	cx, es	;@01146
@@4:	cmp	cx, word ptr es:[LABEL_SEGMENT]	;@01148
	je	@@2	;@0114D
	jmp	short ERROR_EXTRN_ALREADY_DEFINED	;@0114F
DEFINE_EXTRN_LABEL:	mov	di, word ptr ds:[CURRENT_SEGMENT]	;@01151
	mov	cx, di	;@01155
	mov	word ptr es:[LABEL_TYPE], ax	;@01157
	or	bl, 20h	;@0115B
	test	byte ptr es:[SYM_KIND], 3Fh	;@0115E
	jne	@@2	;@01164
	or	byte ptr es:[SYM_KIND], bl	;@01166
	push	cx	;@0116B
	call	DEBUG_TYPE	;@0116C
	mov	cl, byte ptr es:[SYM_NUMBER+1]	;@0116F
	rol	cl, 1	;@01174
	and	cl, 1	;@01176
	add	cl, byte ptr es:[SYM_NAME_LENGTH]	;@01179
	push	es	;@0117E
	push	si	;@0117F
	mov	ax, word ptr es:[SYM_NAME_HANDLE]	;@01180
	mov	bp, bx	;@01184
	call	far ptr NEW_OBJ_EXTERN	;@01186
	pop	si	;@0118B
	pop	es	;@0118C
	pop	cx	;@0118D
	and	cx, cx	;@0118E
	jne	@@1	;@01190
	mov	cx, es	;@01192
@@1:	xor	dx, dx	;@01194
	jmp	short SET_SYMBOL_LOCATION	;@01196
@@2:	and	cx, cx	;@01198
	jne	@@3	;@0119A
	mov	cx, es	;@0119C
@@3:	cmp	cx, word ptr es:[LABEL_SEGMENT]	;@0119E
	jne	@@4	;@011A3
	ret	;@011A5
; ERROR_EXTRN_ALREADY_DEFINED: DEFINE_EXTRN_LABEL's and DEFINE_COMM_SYMBOL's "Symbol already
; defined elsewhere" (error 17h, with flags 9000h) for the symbol ES, when it was declared in
; another segment.
ERROR_EXTRN_ALREADY_DEFINED	label	near
@@4:	mov	cx, 9017h	;@011A6
	mov	di, es	;@011A9
	jmp	ERROR_REPORT	;@011AB
; DEFINE_HERE: give the symbol ES of the kind BL (20h added; set when it is new) and type AX
; (LABEL_TYPE) the current location (CURRENT_SEGMENT, LOCATION_COUNTER) through
; SET_SYMBOL_LOCATION. For a symbol already defined: with PASS_FLAGS bit 2 the location is just
; set again; otherwise a different location is "Symbol already defined elsewhere", or with
; PASS_FLAGS bit 3 "Symbol redefined or moved between passes".
DEFINE_HERE:	mov	word ptr es:[LABEL_TYPE], ax	;@011AE
	or	bl, 20h	;@011B2
	mov	ax, word ptr ds:[LOCATION_COUNTER]	;@011B5
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]	;@011B8
	mov	cx, word ptr ds:[CURRENT_SEGMENT]	;@011BC
	test	byte ptr es:[SYM_KIND], 3Fh	;@011C0
	je	@@3	;@011C6
	test	byte ptr ds:[PASS_FLAGS], 4	;@011C8
	jne	SET_SYMBOL_LOCATION	;@011CD
	cmp	ax, word ptr es:[LABEL_OFFSET]	;@011CF
	jne	@@1	;@011D4
	cmp	dx, word ptr es:[LABEL_OFFSET_HIGH]	;@011D6
	jne	@@1	;@011DB
	cmp	cx, word ptr es:[LABEL_SEGMENT]	;@011DD
	je	DEFINE_HERE_RET	;@011E2
@@1:	mov	cx, 1017h	;@011E4
	test	byte ptr ds:[PASS_FLAGS], 8	;@011E7
	je	@@2	;@011EC
	mov	cx, 108Eh	;@011EE
@@2:	mov	di, es	;@011F1
	jmp	ERROR_REPORT	;@011F3
@@3:	or	byte ptr es:[SYM_KIND], bl	;@011F6
; SET_SYMBOL_LOCATION: the symbol ES defined at segment CX, offset DX:AX, its length
; (LABEL_LENGTH) and size (LABEL_SIZE) set to 1; for a code label (types 7 to 9) the CS assumption
; (CS_ASSUMED_SEGMENT: AX, BX) is stored over the size by SET_SYMBOL_FRAME, through
; ERROR_CS_UNREACHABLE when CS cannot reach the current segment.
SET_SYMBOL_LOCATION:	mov	word ptr es:[LABEL_SEGMENT], cx	;@011FB
	mov	word ptr es:[LABEL_OFFSET], ax	;@01200
	mov	word ptr es:[LABEL_OFFSET_HIGH], dx	;@01204
	xor	ax, ax	;@01209
	mov	word ptr es:[LABEL_LENGTH], 1	;@0120B
	mov	word ptr es:[LABEL_LENGTH_HIGH], ax	;@01212
	mov	word ptr es:[LABEL_SIZE], 1	;@01216
	mov	word ptr es:[LABEL_SIZE_HIGH], ax	;@0121D
	mov	bl, byte ptr es:[SYM_KIND]	;@01221
	and	bl, 0Fh	;@01226
	cmp	bl, 7	;@01229
	jb	DEFINE_HERE_RET	;@0122C
	cmp	bl, 0Ah	;@0122E
	jae	DEFINE_HERE_RET	;@01231
	push	es	;@01233
	call	CS_ASSUMED_SEGMENT	;@01234
	pop	es	;@01237
	jne	ERROR_CS_UNREACHABLE	;@01238
; SET_SYMBOL_FRAME: the symbol ES's frame fields (+14h, +16h) := AX, BX.
SET_SYMBOL_FRAME:	mov	word ptr es:[LABEL_CS_SEGMENT], ax	;@0123A
	mov	word ptr es:[LABEL_CS_FRAME], bx	;@0123E
; DEFINE_HERE_RET: return: a jump island placed after DEFINE_HERE.
DEFINE_HERE_RET:	ret	;@01243
; ERROR_CS_UNREACHABLE: SET_SYMBOL_LOCATION's case of a code label whose segment CS cannot reach:
; "CS unreachable from current segment", then AX, BX stored all the same (SET_SYMBOL_FRAME); for
; an external or communal label (kind bit 10h) no error, and 0, 0 stored.
ERROR_CS_UNREACHABLE:	test	byte ptr es:[SYM_KIND], 10h	;@01244
	jne	@@1	;@0124A
	push	bx	;@0124C
	mov	cx, 5Dh	;@0124D
	call	ERROR_REPORT	;@01250
	pop	bx	;@01253
	jmp	SET_SYMBOL_FRAME	;@01254
@@1:	xor	ax, ax	;@01256
	xor	bx, bx	;@01258
	jmp	SET_SYMBOL_FRAME	;@0125A
; SET_SYMBOL_SIZE_LENGTH: the label ES's size DX:AX (LABEL_SIZE; only for data types, below 7 or
; from 0Ah, since a code label keeps its CS assumption there) and element count DI:CX
; (LABEL_LENGTH) (formerly SET_SYMBOL_TYPE).
SET_SYMBOL_SIZE_LENGTH:	mov	bl, byte ptr es:[SYM_KIND]	;@0125C
	and	bl, 0Fh	;@01261
	cmp	bl, 7	;@01264
	jb	@@1	;@01267
	cmp	bl, 0Ah	;@01269
	jb	@@2	;@0126C
@@1:	mov	word ptr es:[LABEL_SIZE], ax	;@0126E
	mov	word ptr es:[LABEL_SIZE_HIGH], dx	;@01272
@@2:	mov	word ptr es:[LABEL_LENGTH], cx	;@01277
	mov	word ptr es:[LABEL_LENGTH_HIGH], di	;@0127C
	ret	;@01281
; LABEL_LOCATION: the label ES's location: DX:AX its offset, SI its segment, DI its frame (the
; segment's group, when it has one, in Ideal mode or when MODEL_AND_LANGUAGE bit 0 is set; else
; the segment), BL 1 (2 for a USE32 segment). An external or communal label (kind bit 10h): SI the
; symbol itself, offset 0, DI its LABEL_SEGMENT; with no segment (LABEL_SEGMENT the symbol itself)
; BL 0 and carry set, nothing more. Outside Ideal mode BH is its type, and for a code label (types
; 7 to 9) carry clear with CX its CS assumption (LABEL_CS_SEGMENT) and BP that frame; otherwise
; carry set.
LABEL_LOCATION:	test	byte ptr es:[SYM_KIND], 10h	;@01282
	jne	@@7	;@01288
	mov	si, word ptr es:[LABEL_SEGMENT]	;@0128A
	mov	di, si	;@0128F
	mov	ax, word ptr es:[LABEL_OFFSET]	;@01291
	mov	dx, word ptr es:[LABEL_OFFSET_HIGH]	;@01295
@@1:	push	es	;@0129A
	mov	bl, 1	;@0129B
	and	di, di	;@0129D
	je	@@2	;@0129F
	mov	es, di	;@012A1
	test	byte ptr es:[SEG_ATTR], 1	;@012A3
	je	@@2	;@012A9
	inc	bl	;@012AB
@@2:	pop	es	;@012AD
	test	word ptr ds:[MODE_FLAGS], 1000h	;@012AE
	jne	@@3	;@012B4
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@012B6
	je	@@5	;@012BB
@@3:	push	es	;@012BD
	and	di, di	;@012BE
	je	@@4	;@012C0
	mov	es, di	;@012C2
	cmp	word ptr es:[SEG_GROUP], 0	;@012C4
	je	@@4	;@012CA
	mov	di, word ptr es:[SEG_GROUP]	;@012CC
@@4:	pop	es	;@012D1
	test	word ptr ds:[MODE_FLAGS], 1000h	;@012D2
	jne	@@6	;@012D8
@@5:	mov	bh, byte ptr es:[SYM_KIND]	;@012DA
	and	bh, 0Fh	;@012DF
	cmp	bh, 7	;@012E2
	jb	@@6	;@012E5
	cmp	bh, 0Ah	;@012E7
	jae	@@6	;@012EA
	mov	cx, word ptr es:[LABEL_SIZE]	;@012EC
	mov	bp, word ptr es:[LABEL_SIZE_HIGH]	;@012F1
	clc	;@012F6
	ret	;@012F7
@@6:	stc	;@012F8
	ret	;@012F9
@@7:	mov	si, es	;@012FA
	xor	ax, ax	;@012FC
	xor	dx, dx	;@012FE
	mov	di, word ptr es:[LABEL_SEGMENT]	;@01300
	cmp	si, di	;@01305
	jne	@@1	;@01307
	xor	bl, bl	;@01309
	jmp	@@6	;@0130B
; SYMBOL_SEGMENT: AX = the segment of the symbol ES.
SYMBOL_SEGMENT:	mov	ax, word ptr es:[LABEL_SEGMENT]	;@0130D
	ret	;@01311
; CHECK_GROUP_NAME, DEFINE_GROUP_SYMBOL: a GROUP's name must be new or a group (kind 6); make it
; one.
CHECK_GROUP_NAME:	mov	bh, byte ptr es:[SYM_KIND]	;@01312
	and	bh, 3Fh	;@01317
	je	@@1	;@0131A
	cmp	bh, 6	;@0131C
	jne	@@2	;@0131F
	ret	;@01321
@@1:	mov	bh, 1	;@01322
	jmp	CHECK_RESERVED_WORD	;@01324
@@2:	jmp	ERROR_SYMBOL_KIND	;@01327
DEFINE_GROUP_SYMBOL:	test	byte ptr es:[SYM_KIND], 3Fh	;@0132A
	jne	@@1	;@01330
	or	byte ptr es:[SYM_KIND], 6	;@01332
	mov	cl, byte ptr es:[SYM_NAME_LENGTH]	;@01338
	xor	ch, ch	;@0133D
	push	si	;@0133F
	push	es	;@01340
	les	di, dword ptr es:[SYM_NAME]	;@01341
	call	far ptr ADDRESS_HANDLE	;@01346
	call	far ptr NEW_OBJ_GROUP	;@0134B
	pop	es	;@01350
	pop	si	;@01351
	mov	word ptr es:[GRP_ITEM], ax	;@01352
@@1:	ret	;@01356
; CHECK_SEGMENT_NAME: a SEGMENT's name must be new or a segment (kind 5, or 10h for one only
; named so far); else ERROR_SYMBOL_KIND.
CHECK_SEGMENT_NAME:	mov	bh, byte ptr es:[SYM_KIND]	;@01357
	and	bh, 3Fh	;@0135C
	je	@@2	;@0135F
	cmp	bh, 10h	;@01361
	je	@@1	;@01364
	cmp	bh, 5	;@01366
	jne	@@3	;@01369
@@1:	ret	;@0136B
@@2:	mov	bh, 1	;@0136C
	jmp	CHECK_RESERVED_WORD	;@0136E
@@3:	jmp	ERROR_SYMBOL_KIND	;@01371
; DEFINE_SEGMENT: make or reopen the segment ES with the attributes BL (SEG_ATTR: alignment,
; combine, USE32), class AX (SEG_CLASS) and frame DI (SEG_FRAME; with BL bit 1 the segment it is
; placed in, whose attributes and class it takes). A segment already defined must have the same
; frame and, unless BL bit 1 is set, the same attributes and class, else "Segment attributes
; illegally redefined"; at the line that defined it its location counter starts at 0 again. A new
; one, or one only named in a GROUP (kind 10h), gets its SEGDEF item (NEW_OBJ_SEGMENT, SEG_ITEM),
; is added to its group's item (GROUP_ADD_SEGMENT), keeps its defining line (SEG_DEF_SOURCE,
; SEG_DEF_LINE) and becomes kind 5.
DEFINE_SEGMENT:	test	bl, 2	;@01374
	je	@@1	;@01377
	and	di, di	;@01379
	je	@@1	;@0137B
	push	es	;@0137D
	mov	es, di	;@0137E
	mov	bl, byte ptr es:[SEG_ATTR]	;@01380
	or	bl, 2	;@01385
	mov	ax, word ptr es:[SEG_CLASS]	;@01388
	pop	es	;@0138C
@@1:	mov	cx, ax	;@0138D
	mov	dl, byte ptr es:[SYM_KIND]	;@0138F
	and	dl, 3Fh	;@01394
	je	@@6	;@01397
	cmp	dl, 10h	;@01399
	je	@@7	;@0139C
	test	bl, 2	;@0139E
	jne	@@2	;@013A1
	cmp	bl, byte ptr es:[SEG_ATTR]	;@013A3
	jne	@@3	;@013A8
	cmp	cx, word ptr es:[SEG_CLASS]	;@013AA
	jne	@@3	;@013AF
@@2:	cmp	di, word ptr es:[SEG_FRAME]	;@013B1
	je	@@4	;@013B6
@@3:	mov	cx, 51h	;@013B8
	call	ERROR_REPORT	;@013BB
@@4:	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@013BE
	mov	dx, word ptr ds:[LINE_SOURCE]	;@013C1
	mov	cx, word ptr es:[SEG_DEF_LINE]	;@013C5
	mov	di, word ptr es:[SEG_DEF_SOURCE]	;@013CA
	call	far ptr COMPARE_SOURCE_POSITIONS	;@013CF
	jne	@@5	;@013D4
	xor	ax, ax	;@013D6
	mov	word ptr es:[SEG_LOCATION], ax	;@013D8
	mov	word ptr es:[SEG_LOCATION_HIGH], ax	;@013DC
@@5:	ret	;@013E0
@@6:	mov	word ptr es:[SEG_GROUP], 0	;@013E1
@@7:	mov	byte ptr es:[SEG_ATTR], bl	;@013E8
	mov	word ptr es:[SEG_FRAME], di	;@013ED
	mov	word ptr es:[SEG_CLASS], cx	;@013F2
	xor	ax, ax	;@013F7
	mov	byte ptr es:[SEG_USED], al	;@013F9
	mov	word ptr es:[SEG_LOCATION], ax	;@013FD
	mov	word ptr es:[SEG_LOCATION_HIGH], ax	;@01401
	push	es	;@01405
	les	di, dword ptr es:[SYM_NAME]	;@01406
	call	far ptr ADDRESS_HANDLE	;@0140B
	pop	es	;@01410
	mov	dl, byte ptr es:[SEG_ATTR]	;@01411
	mov	bx, word ptr es:[SEG_FRAME]	;@01416
	test	dl, 2	;@0141B
	je	@@8	;@0141E
	and	bx, bx	;@01420
	je	@@8	;@01422
	push	es	;@01424
	mov	es, bx	;@01425
	mov	bx, word ptr es:[SEG_ITEM]	;@01427
	pop	es	;@0142C
@@8:	mov	dh, byte ptr es:[SYM_NAME_LENGTH]	;@0142D
	push	es	;@01432
	push	si	;@01433
	jcxz	@@9	;@01434
	push	ax	;@01436
	mov	es, cx	;@01437
	push	es	;@01439
	les	di, dword ptr es:[SYM_NAME]	;@0143A
	call	far ptr ADDRESS_HANDLE	;@0143F
	pop	es	;@01444
	mov	si, ax	;@01445
	pop	ax	;@01447
	mov	ch, byte ptr es:[SYM_NAME_LENGTH]	;@01448
@@9:	mov	cl, dh	;@0144D
	call	far ptr NEW_OBJ_SEGMENT	;@0144F
	pop	si	;@01454
	pop	es	;@01455
	mov	word ptr es:[SEG_ITEM], ax	;@01456
	mov	cx, ax	;@0145A
	mov	ax, word ptr es:[SEG_GROUP]	;@0145C
	and	ax, ax	;@01460
	je	@@10	;@01462
	push	es	;@01464
	push	si	;@01465
	mov	es, ax	;@01466
	mov	ax, word ptr es:[GRP_ITEM]	;@01468
	call	far ptr GROUP_ADD_SEGMENT	;@0146C
	pop	si	;@01471
	pop	es	;@01472
@@10:	mov	ax, word ptr ds:[LINE_SOURCE]	;@01473
	mov	word ptr es:[SEG_DEF_SOURCE], ax	;@01476
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@0147A
	mov	word ptr es:[SEG_DEF_LINE], ax	;@0147D
	and	byte ptr es:[SYM_KIND], 0C0h	;@01481
	or	byte ptr es:[SYM_KIND], 5	;@01487
	ret	;@0148D
; ADD_TO_GROUP: add the segment ES to the group AX: "Symbol is not a segment or already part of
; group" when it cannot be.
ADD_TO_GROUP:	mov	bh, byte ptr es:[SYM_KIND]	;@0148E
	and	bh, 3Fh	;@01493
	je	@@3	;@01496
	cmp	bh, 10h	;@01498
	je	@@2	;@0149B
	cmp	bh, 5	;@0149D
	je	@@2	;@014A0
@@1:	mov	cx, 1027h	;@014A2
	mov	di, es	;@014A5
	jmp	ERROR_REPORT	;@014A7
@@2:	cmp	word ptr es:[SEG_GROUP], 0	;@014AA
	je	@@5	;@014B0
	cmp	ax, word ptr es:[SEG_GROUP]	;@014B2
	jne	@@1	;@014B7
	cmp	bh, 10h	;@014B9
	ret	;@014BC
@@3:	mov	bh, 1	;@014BD
	push	ax	;@014BF
	call	CHECK_RESERVED_WORD	;@014C0
	pop	ax	;@014C3
	jne	@@4	;@014C4
	or	byte ptr es:[SYM_KIND], 10h	;@014C6
	mov	word ptr es:[SEG_GROUP], ax	;@014CC
@@4:	xor	al, al	;@014D0
	ret	;@014D2
@@5:	mov	word ptr es:[SEG_GROUP], ax	;@014D3
	cmp	bh, 10h	;@014D7
	je	@@6	;@014DA
	mov	cx, word ptr es:[SEG_ITEM]	;@014DC
	push	es	;@014E1
	mov	es, word ptr es:[SEG_GROUP]	;@014E2
	mov	ax, word ptr es:[GRP_ITEM]	;@014E7
	push	si	;@014EB
	call	far ptr GROUP_ADD_SEGMENT	;@014EC
	pop	si	;@014F1
	pop	es	;@014F2
	xor	al, al	;@014F3
	dec	al	;@014F5
@@6:	ret	;@014F7
; SEGMENT_FRAME_SYMBOL: AX = the symbol a segment ES is addressed through: its group when it is in one,
; else itself.
SEGMENT_FRAME_SYMBOL:	mov	al, byte ptr es:[SYM_KIND]	;@014F8
	and	al, 3Fh	;@014FC
	cmp	al, 5	;@014FE
	jne	@@1	;@01500
	mov	ax, word ptr es:[SEG_GROUP]	;@01502
	and	ax, ax	;@01506
	je	@@1	;@01508
	ret	;@0150A
@@1:	mov	ax, es	;@0150B
	ret	;@0150D
; OUTERMOST_SEGMENT: AX = the segment ES, or the segment it lies in (+16h) when it is nested.
OUTERMOST_SEGMENT:	mov	al, byte ptr es:[SYM_KIND]	;@0150E
	and	al, 3Fh	;@01512
	cmp	al, 5	;@01514
	jne	@@1	;@01516
	test	byte ptr es:[SEG_ATTR], 2	;@01518
	je	@@1	;@0151E
	mov	ax, word ptr es:[SEG_FRAME]	;@01520
	and	ax, ax	;@01524
	je	@@1	;@01526
	mov	es, ax	;@01528
	jmp	OUTERMOST_SEGMENT	;@0152A
@@1:	mov	ax, es	;@0152C
	ret	;@0152E
; SEGMENT_FRAME: CX = the frame of the segment ES: its group (SEG_GROUP, when it has one) in Ideal
; mode (MODE_FLAGS 1000h) or when MODEL_AND_LANGUAGE bit 0 is set, else the segment itself; AX =
; ES.
SEGMENT_FRAME:	mov	ax, es	;@0152F
	test	word ptr ds:[MODE_FLAGS], 1000h	;@01531
	jne	@@1	;@01537
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 1	;@01539
	je	@@2	;@0153E
@@1:	mov	cx, word ptr es:[SEG_GROUP]	;@01540
	jcxz	@@2	;@01545
	ret	;@01547
@@2:	mov	cx, es	;@01548
	ret	;@0154A
; SEGMENT_FIELDS: the segment ES's group (BX, SEG_GROUP), attributes (CL, SEG_ATTR), frame (AX,
; SEG_FRAME) and class (DI, SEG_CLASS).
SEGMENT_FIELDS:	mov	bx, word ptr es:[SEG_GROUP]	;@0154B
	mov	cl, byte ptr es:[SEG_ATTR]	;@01550
	mov	ax, word ptr es:[SEG_FRAME]	;@01555
	mov	di, word ptr es:[SEG_CLASS]	;@01559
	ret	;@0155E
; SEGMENT_AND_GROUP: AX = the segment ES's SEGDEF object item (SEG_ITEM), CX its group's GRPDEF
; item (GRP_ITEM), or the segment's item again when it has no group.
SEGMENT_AND_GROUP:	mov	ax, word ptr es:[SEG_ITEM]	;@0155F
	mov	cx, word ptr es:[SEG_GROUP]	;@01563
	jcxz	@@1	;@01568
	mov	es, cx	;@0156A
	mov	cx, word ptr es:[GRP_ITEM]	;@0156C
	ret	;@01571
@@1:	mov	cx, ax	;@01572
	ret	;@01574
; SEGMENT_SAVE_LOCATION, SEGMENT_LOCATION: a segment symbol's location counter (DX:AX), saved
; while another segment is open, and fetched again.
SEGMENT_SAVE_LOCATION:	mov	word ptr es:[SEG_LOCATION], ax	;@01575
	mov	word ptr es:[SEG_LOCATION_HIGH], dx	;@01579
	ret	;@0157E
SEGMENT_LOCATION:	mov	ax, word ptr es:[SEG_LOCATION]	;@0157F
	mov	dx, word ptr es:[SEG_LOCATION_HIGH]	;@01583
	ret	;@01588
; CHECK_EXTERN_NAME, CHECK_EQUATE_NAME, CHECK_EQUATE_NAME_2, CHECK_ALIAS_NAME, CHECK_TEXT_NAME: a
; name being declared must be new or already of the kind: external (9), numeric equate (8 =, 0Ch
; EQU), alias (0Eh), text macro (1). A new name goes to CHECK_RESERVED_WORD (a reserved word only
; gets a warning), another kind to ERROR_SYMBOL_KIND; zero flag set when the name may be declared
; (CHECK_TEXT_NAME's AL and flag for a register's name: see its own comment). The symbol kinds are
; those of the symbol table's listing (the writers' table at 418h).
CHECK_EXTERN_NAME:	mov	bh, byte ptr es:[SYM_KIND]	;@01589
	and	bh, 3Fh	;@0158E
	je	@@1	;@01591
	cmp	bh, 9	;@01593
	jne	@@2	;@01596
	ret	;@01598
@@1:	mov	bh, 1	;@01599
	jmp	CHECK_RESERVED_WORD	;@0159B
@@2:	jmp	ERROR_SYMBOL_KIND	;@0159E
; DEFINE_EXTERN_SYMBOL, DEFINE_NUMERIC_EQUATE, DEFINE_TEXT_SYMBOL: make the symbol ES an external
; (kind 9, its EXTDEF item from NEW_OBJ_EXTERN in EXT_ITEM; nothing when it is one already), a
; numeric EQU of the operand AX, or a text macro (see DEFINE_TEXT_SYMBOL). DEFINE_NUMERIC_EQUATE:
; a new name becomes kind 0Ch with the value in EQU_VALUE (STORE_EQUATE_VALUE); an EQU again must
; have the same value ("Symbol already defined elsewhere") unless PASS_FLAGS bit 2 or 3 is set,
; and is stored again; EQU of a = equate (kind 8) is that error in Ideal mode, and in MASM mode is
; accepted only with the same value (nothing stored).
DEFINE_EXTERN_SYMBOL:	test	byte ptr es:[SYM_KIND], 3Fh	;@015A1
	jne	@@1	;@015A7
	or	byte ptr es:[SYM_KIND], 9	;@015A9
	mov	cl, byte ptr es:[SYM_NUMBER+1]	;@015AF
	rol	cl, 1	;@015B4
	and	cx, 1	;@015B6
	add	cl, byte ptr es:[SYM_NAME_LENGTH]	;@015B9
	push	si	;@015BE
	push	es	;@015BF
	mov	ax, word ptr es:[SYM_NAME_HANDLE]	;@015C0
	xor	bp, bp	;@015C4
	call	far ptr NEW_OBJ_EXTERN	;@015C6
	pop	es	;@015CB
	pop	si	;@015CC
	mov	word ptr es:[EXT_ITEM], ax	;@015CD
@@1:	ret	;@015D1
CHECK_EQUATE_NAME:	mov	bh, byte ptr es:[SYM_KIND]	;@015D2
	and	bh, 3Fh	;@015D7
	je	@@2	;@015DA
	cmp	bh, 0Ch	;@015DC
	je	@@1	;@015DF
	cmp	bh, 8	;@015E1
	jne	@@3	;@015E4
@@1:	ret	;@015E6
@@2:	mov	bh, 1	;@015E7
	jmp	CHECK_RESERVED_WORD	;@015E9
@@3:	jmp	ERROR_SYMBOL_KIND	;@015EC
DEFINE_NUMERIC_EQUATE:	mov	bl, byte ptr es:[SYM_KIND]	;@015EF
	and	bl, 3Fh	;@015F4
	je	STORE_EQUATE_VALUE	;@015F7
	cmp	bl, 8	;@015F9
	jne	@@1	;@015FC
	test	word ptr ds:[MODE_FLAGS], 1000h	;@015FE
	jne	ERROR_ALREADY_DEFINED	;@01604
	push	ax	;@01606
	call	SYMBOL_DATA	;@01607
	pop	bx	;@0160A
	push	es	;@0160B
	mov	es, ax	;@0160C
	mov	di, 8	;@0160E
	mov	ax, bx	;@01611
	call	SAME_VALUE	;@01613
	pop	es	;@01616
	jne	ERROR_ALREADY_DEFINED	;@01617
	ret	;@01619
@@1:	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@0161A
	jne	@@2	;@0161F
	push	es	;@01621
	push	ax	;@01622
	mov	di, 0Eh	;@01623
	call	SAME_VALUE	;@01626
	pop	ax	;@01629
	pop	es	;@0162A
	jne	ERROR_ALREADY_DEFINED	;@0162B
@@2:	mov	di, 0Eh	;@0162D
	jmp	STORE_VALUE_INDIRECT	;@01630
; ERROR_ALREADY_DEFINED: "Symbol already defined elsewhere" (the symbol ES).
ERROR_ALREADY_DEFINED:	mov	di, es	;@01633
	mov	cx, 1017h	;@01635
	jmp	ERROR_REPORT	;@01638
; STORE_EQUATE_VALUE, LOAD_EQUATE_VALUE: a numeric equate's value (+0Eh) stored, or loaded.
STORE_EQUATE_VALUE:	or	byte ptr es:[SYM_KIND], 0Ch	;@0163B
	mov	di, 0Eh	;@01641
	jmp	STORE_VALUE	;@01644
LOAD_EQUATE_VALUE:	mov	di, 0Eh	;@01647
	jmp	LOAD_VALUE	;@0164A
; CHECK_ALIAS_NAME: an alias's name must be new (CHECK_RESERVED_WORD) or an alias (kind 0Eh); else
; ERROR_SYMBOL_KIND.
CHECK_ALIAS_NAME:	mov	bh, byte ptr es:[SYM_KIND]	;@0164D
	and	bh, 3Fh	;@01652
	je	@@1	;@01655
	cmp	bh, 0Eh	;@01657
	jne	@@2	;@0165A
	ret	;@0165C
@@1:	mov	bh, 5	;@0165D
	jmp	CHECK_RESERVED_WORD	;@0165F
@@2:	jmp	ERROR_SYMBOL_KIND	;@01662
; DEFINE_EQU: make the symbol ES an EQU of AX ("Recursive definition not allowed for EQU" when
; it is itself), or check it against an earlier definition.
DEFINE_EQU:	mov	di, es	;@01665
	cmp	ax, di	;@01667
	jne	@@1	;@01669
	mov	cx, 1034h	;@0166B
	jmp	ERROR_REPORT	;@0166E
@@1:	push	ax	;@01671
	mov	bx, offset VALUE_BLOCK_AGAIN	;@01672
	test	byte ptr es:[SYM_KIND], 3Fh	;@01675
	jne	@@2	;@0167B
	or	byte ptr es:[SYM_KIND], 0Eh	;@0167D
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL	;@01683
@@2:	call	bx	;@01686
	pop	bx	;@01688
	mov	es, ax	;@01689
	test	byte ptr es:[DATA_FLAGS], 1	;@0168B
	je	@@3	;@01691
	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@01693
	jne	@@4	;@01698
	cmp	bx, word ptr es:[ALIAS_SYMBOL]	;@0169A
	je	@@5	;@0169F
	mov	di, es	;@016A1
	mov	cx, 1017h	;@016A3
	jmp	ERROR_REPORT	;@016A6
@@3:	or	byte ptr es:[DATA_FLAGS], 1	;@016A9
@@4:	mov	word ptr es:[ALIAS_SYMBOL], bx	;@016AF
@@5:	ret	;@016B4
; ALIAS_TARGET, TEXT_MACRO_VALUE: an alias's target (AX), and a text macro's text (AX handle, CX
; length), from the symbol's data block.
ALIAS_TARGET:	call	SYMBOL_DATA	;@016B5
	mov	es, ax	;@016B8
	test	byte ptr es:[DATA_FLAGS], 1	;@016BA
	mov	ax, word ptr es:[ALIAS_SYMBOL]	;@016C0
	ret	;@016C4
; CHECK_TEXT_NAME: a text macro's name must be new or a text macro (kind 1), else ERROR_SYMBOL_KIND;
; for a new
; name AL = FFh when it is a register's name (unless MODE_FLAGS bit 12), else 0.
CHECK_TEXT_NAME:	mov	bh, byte ptr es:[SYM_KIND]	;@016C5
	and	bh, 3Fh	;@016CA
	je	@@1	;@016CD
	cmp	bh, 1	;@016CF
	jne	@@3	;@016D2
	ret	;@016D4
@@1:	mov	bh, 3	;@016D5
	call	CHECK_RESERVED_WORD	;@016D7
	test	word ptr ds:[MODE_FLAGS], 1000h	;@016DA
	jne	@@2	;@016E0
	mov	ax, word ptr es:[SYM_TOKEN]	;@016E2
	call	REGISTER_INDEX	;@016E6
	jb	@@2	;@016E9
	xor	al, al	;@016EB
	dec	al	;@016ED
	ret	;@016EF
@@2:	xor	al, al	;@016F0
	ret	;@016F2
@@3:	jmp	ERROR_SYMBOL_KIND	;@016F3
; STORE_TEXT_MACRO: make the symbol ES a text macro (kind 1, set when it was undefined) of the CX
; characters at BX, in its data block for this source place: when that block is already defined
; and PASS_FLAGS 0Ch is clear, a different text is "Symbol already defined elsewhere" and the same
; text changes nothing; when it is defined and 0Ch is set, the old text and tokens are freed; then
; the text is kept in a handle (TEXT_HANDLE, TEXT_LENGTH) and tokenized into TEXT_TOKENS (the text
; ended with a carriage return at BX+CX for the lexer).
STORE_TEXT_MACRO:	mov	word ptr ds:[LINE_SCAN_POS], bx	;@016F6
	add	bx, cx	;@016FA
	mov	byte ptr [bx], 0Dh	;@016FC
	xor	ax, ax	;@016FF
	mov	word ptr ds:[TOKENS_END], ax	;@01701
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al	;@01704
	push	cx	;@01707
	mov	bx, offset VALUE_BLOCK_AGAIN	;@01708
	test	byte ptr es:[SYM_KIND], 3Fh	;@0170B
	jne	@@1	;@01711
	or	byte ptr es:[SYM_KIND], 1	;@01713
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL	;@01719
@@1:	call	bx	;@0171C
	pop	cx	;@0171E
	mov	di, es	;@0171F
	mov	es, ax	;@01721
	test	byte ptr es:[DATA_FLAGS], 1	;@01723
	je	@@7	;@01729
	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@0172B
	jne	@@4	;@01730
	cmp	cx, word ptr es:[TEXT_LENGTH]	;@01732
	jne	@@3	;@01737
	jcxz	@@2	;@01739
	mov	ax, word ptr es:[TEXT_HANDLE]	;@0173B
	push	di	;@0173F
	call	far ptr HANDLE_ADDRESS	;@01740
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@01745
	repe cmpsb	;@01749
	pop	di	;@0174B
	jne	@@3	;@0174C
@@2:	ret	;@0174E
@@3:	mov	cx, 1017h	;@0174F
	jmp	ERROR_REPORT	;@01752
@@4:	push	cx	;@01755
	mov	dx, word ptr es:[TEXT_LENGTH]	;@01756
	and	dx, dx	;@0175B
	je	@@5	;@0175D
	mov	ax, word ptr es:[TEXT_HANDLE]	;@0175F
	call	far ptr FREE_HANDLE	;@01763
@@5:	mov	dx, word ptr es:[TEXT_TOKENS_SIZE]	;@01768
	and	dx, dx	;@0176D
	je	@@6	;@0176F
	mov	ax, word ptr es:[TEXT_TOKENS]	;@01771
	call	far ptr FREE_HANDLE	;@01775
@@6:	pop	cx	;@0177A
@@7:	or	byte ptr es:[DATA_FLAGS], 1	;@0177B
	xor	ax, ax	;@01781
	mov	word ptr es:[TEXT_TOKENS], ax	;@01783
	mov	word ptr es:[TEXT_TOKENS_SIZE], ax	;@01787
	mov	word ptr es:[TEXT_LENGTH], cx	;@0178B
	jcxz	@@8	;@01790
	mov	ax, cx	;@01792
	push	es	;@01794
	call	far ptr ALLOC_HANDLE	;@01795
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@0179A
	shr	cx, 1	;@0179E
	rep movsw	;@017A0
	rcl	cx, 1	;@017A2
	rep movsb	;@017A4
	pop	es	;@017A6
	mov	word ptr es:[TEXT_HANDLE], ax	;@017A7
@@8:	xor	si, si	;@017AB
	mov	byte ptr ds:[LEXER_FLAGS], 0Ah	;@017AD
@@9:	call	NEXT_TOKEN	;@017B2
	jne	@@10	;@017B5
	add	si, 2	;@017B7
	jmp	@@9	;@017BA
@@10:	mov	byte ptr ds:[LEXER_FLAGS], 0	;@017BC
	mov	ax, si	;@017C1
	mov	word ptr es:[TEXT_TOKENS_SIZE], ax	;@017C3
	mov	cx, ax	;@017C7
	push	es	;@017C9
	call	far ptr ALLOC_HANDLE	;@017CA
	mov	si, TOKEN_TABLE	;@017CF
	shr	cx, 1	;@017D2
	rep movsw	;@017D4
	pop	es	;@017D6
	mov	word ptr es:[TEXT_TOKENS], ax	;@017D7
	ret	;@017DB
; DEFINE_TEXT_SYMBOL: make the symbol ES a text macro (kind 1) of the one token AX (a symbol whose
; name is the text; its handle and length kept at +0Ch, +0Eh). Each first-pass definition gets a
; new data block; when a later pass finds this place's block already defined, a different token is
; "Symbol already defined elsewhere" unless PASS_FLAGS bit 2 or 3 is set, then the old tokens are
; freed and made again.
DEFINE_TEXT_SYMBOL:	push	ax	;@017DC
	mov	bx, offset VALUE_BLOCK_AGAIN	;@017DD
	test	byte ptr es:[SYM_KIND], 3Fh	;@017E0
	jne	@@1	;@017E6
	or	byte ptr es:[SYM_KIND], 1	;@017E8
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL	;@017EE
@@1:	call	bx	;@017F1
	pop	dx	;@017F3
	mov	di, es	;@017F4
	mov	es, ax	;@017F6
	test	byte ptr es:[DATA_FLAGS], 1	;@017F8
	je	@@5	;@017FE
	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@01800
	jne	@@3	;@01805
	cmp	word ptr es:[TEXT_TOKENS_SIZE], 2	;@01807
	jne	@@2	;@0180D
	mov	ax, word ptr es:[TEXT_TOKENS]	;@0180F
	push	di	;@01813
	call	far ptr HANDLE_ADDRESS	;@01814
	cmp	dx, word ptr es:[di]	;@01819
	pop	di	;@0181C
	je	@@6	;@0181D
@@2:	mov	cx, 1017h	;@0181F
	jmp	ERROR_REPORT	;@01822
@@3:	push	dx	;@01825
	mov	dx, word ptr es:[TEXT_TOKENS_SIZE]	;@01826
	and	dx, dx	;@0182B
	je	@@4	;@0182D
	mov	ax, word ptr es:[TEXT_TOKENS]	;@0182F
	call	far ptr FREE_HANDLE	;@01833
@@4:	pop	dx	;@01838
@@5:	or	byte ptr es:[DATA_FLAGS], 1	;@01839
	mov	ax, 2	;@0183F
	mov	word ptr es:[TEXT_TOKENS_SIZE], ax	;@01842
	push	es	;@01846
	call	far ptr ALLOC_HANDLE	;@01847
	mov	word ptr es:[di], dx	;@0184C
	pop	es	;@0184F
	mov	word ptr es:[TEXT_TOKENS], ax	;@01850
	push	es	;@01854
	mov	es, dx	;@01855
	mov	cl, byte ptr es:[SYM_NAME_LENGTH]	;@01857
	xor	ch, ch	;@0185C
	les	di, dword ptr es:[SYM_NAME]	;@0185E
	call	far ptr ADDRESS_HANDLE	;@01863
	pop	es	;@01868
	mov	word ptr es:[TEXT_HANDLE], ax	;@01869
	mov	word ptr es:[TEXT_LENGTH], cx	;@0186D
@@6:	ret	;@01872
; TEXT_MACRO_VALUE: a text macro's text from its data block: AX its handle, CX its length (when it
; is defined).
TEXT_MACRO_VALUE:	call	SYMBOL_DATA	;@01873
	mov	es, ax	;@01876
	test	byte ptr es:[DATA_FLAGS], 1	;@01878
	je	@@1	;@0187E
	mov	ax, word ptr es:[TEXT_HANDLE]	;@01880
	mov	cx, word ptr es:[TEXT_LENGTH]	;@01884
@@1:	ret	;@01889
; CHECK_REGISTER_NAME: a name used as a register must be new (CHECK_RESERVED_WORD) or a register
; (kind 7), else ERROR_SYMBOL_KIND; its reserved-word bit (SYM_KIND 40h) is cleared first, for
; good.
CHECK_REGISTER_NAME:	and	byte ptr es:[SYM_KIND], 0BFh	;@0188A
	mov	bh, byte ptr es:[SYM_KIND]	;@01890
	and	bh, 3Fh	;@01895
	je	@@1	;@01898
	cmp	bh, 7	;@0189A
	jne	@@2	;@0189D
	ret	;@0189F
@@1:	mov	bh, 1	;@018A0
	jmp	CHECK_RESERVED_WORD	;@018A2
@@2:	jmp	ERROR_SYMBOL_KIND	;@018A5
; DEFINE_SEGREG_ASSUME: a segment register's assumption stored in its data ("Symbol already
; defined elsewhere" for a clash in a later pass).
DEFINE_SEGREG_ASSUME:	push	ax	;@018A8
	mov	bx, offset VALUE_BLOCK_AGAIN	;@018A9
	test	byte ptr es:[SYM_KIND], 3Fh	;@018AC
	jne	@@1	;@018B2
	or	byte ptr es:[SYM_KIND], 7	;@018B4
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL	;@018BA
@@1:	call	bx	;@018BD
	mov	di, es	;@018BF
	mov	es, ax	;@018C1
	pop	ax	;@018C3
	test	byte ptr es:[DATA_FLAGS], 1	;@018C4
	je	@@3	;@018CA
	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@018CC
	jne	@@2	;@018D1
	push	es	;@018D3
	push	ax	;@018D4
	push	di	;@018D5
	mov	di, 8	;@018D6
	call	SAME_VALUE	;@018D9
	pop	di	;@018DC
	pop	ax	;@018DD
	pop	es	;@018DE
	je	@@2	;@018DF
	mov	cx, 1017h	;@018E1
	call	ERROR_REPORT	;@018E4
@@2:	mov	di, 8	;@018E7
	jmp	STORE_VALUE_INDIRECT	;@018EA
@@3:	or	byte ptr es:[DATA_FLAGS], 1	;@018ED
	mov	di, 8	;@018F3
	jmp	STORE_VALUE	;@018F6
; SYMBOL_CURRENT_VALUE: the value kept in the symbol ES's data block for this place (a = equate's,
; a segment register's assumption): when it is defined, AX a new operand holding it (LOAD_VALUE),
; BL FFh and zero flag clear; else zero flag set (BL unchanged).
SYMBOL_CURRENT_VALUE:	call	SYMBOL_DATA	;@018F9
	mov	es, ax	;@018FC
	test	byte ptr es:[DATA_FLAGS], 1	;@018FE
	je	@@1	;@01904
	mov	di, 8	;@01906
	call	LOAD_VALUE	;@01909
	xor	bl, bl	;@0190C
	dec	bl	;@0190E
@@1:	ret	;@01910
; CHECK_EQUATE_NAME_2: a numeric equate's name must be new (CHECK_RESERVED_WORD) or an equate (kind
; 8 or 0Ch); else
; ERROR_SYMBOL_KIND.
CHECK_EQUATE_NAME_2:	mov	bh, byte ptr es:[SYM_KIND]	;@01911
	and	bh, 3Fh	;@01916
	je	@@2	;@01919
	cmp	bh, 8	;@0191B
	je	@@1	;@0191E
	cmp	bh, 0Ch	;@01920
	jne	@@3	;@01923
@@1:	ret	;@01925
@@2:	mov	bh, 1	;@01926
	jmp	CHECK_RESERVED_WORD	;@01928
@@3:	jmp	ERROR_SYMBOL_KIND	;@0192B
; DEFINE_EQUALS_VALUE: a = equate's value, the operand AX, stored in its data block for this
; source place (a new name becomes kind 8; when a later pass finds the block already defined and
; PASS_FLAGS bits 2-3 are clear, a different value is "Symbol already defined elsewhere"). = on a
; numeric EQU (kind 0Ch) is that error in Ideal mode, and in MASM mode is accepted only with the
; same value (nothing stored).
DEFINE_EQUALS_VALUE:	push	ax	;@0192E
	mov	al, byte ptr es:[SYM_KIND]	;@0192F
	mov	bx, offset VALUE_BLOCK_AGAIN	;@01933
	and	al, 3Fh	;@01936
	je	@@2	;@01938
	cmp	al, 8	;@0193A
	je	@@3	;@0193C
	pop	bx	;@0193E
	test	word ptr ds:[MODE_FLAGS], 1000h	;@0193F
	jne	@@1	;@01945
	push	es	;@01947
	mov	di, 0Eh	;@01948
	mov	ax, bx	;@0194B
	call	SAME_VALUE	;@0194D
	pop	es	;@01950
	jne	@@1	;@01951
	ret	;@01953
@@1:	mov	di, es	;@01954
	jmp	short @@4	;@01956
@@2:	or	byte ptr es:[SYM_KIND], 8	;@01958
	mov	bx, offset VALUE_BLOCK_IN_SYMBOL	;@0195E
@@3:	call	bx	;@01961
	mov	di, es	;@01963
	mov	es, ax	;@01965
	pop	ax	;@01967
	test	byte ptr es:[DATA_FLAGS], 1	;@01968
	je	@@6	;@0196E
	test	byte ptr ds:[PASS_FLAGS], 0Ch	;@01970
	jne	@@5	;@01975
	push	es	;@01977
	push	ax	;@01978
	push	di	;@01979
	mov	di, 8	;@0197A
	call	SAME_VALUE	;@0197D
	pop	di	;@01980
	pop	ax	;@01981
	pop	es	;@01982
	je	@@5	;@01983
@@4:	mov	cx, 1017h	;@01985
	jmp	ERROR_REPORT	;@01988
@@5:	mov	di, 8	;@0198B
	jmp	STORE_VALUE_INDIRECT	;@0198E
@@6:	or	byte ptr es:[DATA_FLAGS], 1	;@01991
	mov	di, 8	;@01997
	jmp	STORE_VALUE	;@0199A
; SYMBOL_OBJ_ITEM: AX = the object item of the symbol ES (not its object file index, which the
; item keeps at OBJ_INDEX, +8): a segment's SEGDEF item (kind 5, SEG_ITEM), a group's GRPDEF item
; (kind 6, GRP_ITEM), for a label or variable (kinds 20h..3Fh) the word at LABEL_OFFSET (an
; external one's EXTDEF item), and for any other kind the word at +0Eh (EXT_ITEM). Used for the
; frame and target of fixups (NOTE_FIXUP_ITEMS) and of END's start address (START_ADDRESS_ITEM),
; and by PASS_RESTORE_STATE for CURRENT_DATA_LIST (formerly FRAME_INDEX).
SYMBOL_OBJ_ITEM:	mov	al, byte ptr es:[SYM_KIND]	;@0199D
	test	al, 20h	;@019A1
	jne	@@3	;@019A3
	and	al, 1Fh	;@019A5
	cmp	al, 5	;@019A7
	jne	@@1	;@019A9
	mov	ax, word ptr es:[SEG_ITEM]	;@019AB
	ret	;@019AF
@@1:	cmp	al, 6	;@019B0
	jne	@@2	;@019B2
	mov	ax, word ptr es:[GRP_ITEM]	;@019B4
	ret	;@019B8
@@2:	mov	ax, word ptr es:[EXT_ITEM]	;@019B9
	ret	;@019BD
@@3:	mov	ax, word ptr es:[LABEL_OFFSET]	;@019BE
	ret	;@019C2
; FREE_MACRO_BODY: empty the macro data block ES: when it is defined (DATA_FLAGS bit 0) its dummy
; argument and LOCAL blocks (MAC_PARAMS) and its body (each line's handle, then the body blocks)
; are freed; then MAC_BODY, MAC_PARAMS and DATA_FLAGS are cleared.
FREE_MACRO_BODY:	test	byte ptr es:[DATA_FLAGS], 1	;@019C3
	je	@@6	;@019C9
	push	es	;@019CB
	mov	cx, word ptr es:[MAC_PARAMS]	;@019CC
@@1:	jcxz	@@2	;@019D1
	mov	es, cx	;@019D3
	mov	ax, cx	;@019D5
	mov	cx, word ptr es:[MPARAM_NEXT]	;@019D7
	mov	dx, 1	;@019DC
	call	far ptr FREE_BLOCK	;@019DF
	jmp	@@1	;@019E4
@@2:	pop	es	;@019E6
	push	es	;@019E7
	mov	cx, word ptr es:[MAC_BODY]	;@019E8
@@3:	jcxz	@@5	;@019ED
	mov	es, cx	;@019EF
	mov	bx, 4	;@019F1
	mov	cl, byte ptr es:[MBODY_COUNT]	;@019F4
	xor	ch, ch	;@019F9
@@4:	mov	ax, word ptr es:[bx]	;@019FB
	mov	dl, byte ptr es:[bx+2]	;@019FE
	xor	dh, dh	;@01A02
	call	far ptr FREE_HANDLE	;@01A04
	add	bx, 3	;@01A09
	loop	@@4	;@01A0C
	mov	cx, word ptr es:[MBODY_NEXT]	;@01A0E
	mov	ax, es	;@01A13
	mov	dx, 1	;@01A15
	call	far ptr FREE_BLOCK	;@01A18
	jmp	@@3	;@01A1D
@@5:	pop	es	;@01A1F
@@6:	xor	ax, ax	;@01A20
	mov	word ptr es:[MAC_BODY], ax	;@01A22
	mov	word ptr es:[MAC_PARAMS], ax	;@01A26
	mov	byte ptr es:[DATA_FLAGS], al	;@01A2A
	ret	;@01A2E
; VALUE_BLOCK_IN_SYMBOL, VALUE_BLOCK_INIT, VALUE_BLOCK_AGAIN, VALUE_BLOCK_NEW, VALUE_BLOCK_ALLOC,
; VALUE_BLOCK_LINK, VALUE_BLOCK_FIND: a symbol's data blocks (macro, structure, record, text
; macro, alias, register, = equate), one per definition, chained in source order (DATA_NEXT); each
; returns AX = the block, also stored in SYM_DATA_BLOCK. VALUE_BLOCK_IN_SYMBOL (1A2Fh, for a
; symbol not yet defined): the symbol entry's own second paragraph (ES+1). VALUE_BLOCK_INIT: the
; block AX marked with the current line (DATA_SOURCE, DATA_LINE), its DATA_FLAGS and DATA_NEXT
; cleared. VALUE_BLOCK_AGAIN (1A55h, for a symbol already defined): in the first pass (PASS_FLAGS
; bits 0-3 clear) a new block linked after the current one, in later passes VALUE_BLOCK_FIND.
; VALUE_BLOCK_NEW, VALUE_BLOCK_ALLOC, VALUE_BLOCK_LINK: a new block (ALLOC_SYMBOL_DATA) linked
; after the block BX. VALUE_BLOCK_FIND: the block made at the current line looked for along the
; chain from SYM_DATA_BLOCK; when there is none a new one is inserted in source order (formerly
; VALUE_BLOCK_NEXT, VALUE_BLOCK_AGAIN).
VALUE_BLOCK_IN_SYMBOL:	mov	ax, es	;@01A2F
	inc	ax	;@01A31
VALUE_BLOCK_INIT:	push	es	;@01A32
	push	ax	;@01A33
	mov	es, ax	;@01A34
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@01A36
	mov	word ptr es:[DATA_LINE], ax	;@01A39
	mov	ax, word ptr ds:[LINE_SOURCE]	;@01A3D
	mov	word ptr es:[DATA_SOURCE], ax	;@01A40
	xor	ax, ax	;@01A44
	mov	byte ptr es:[DATA_FLAGS], al	;@01A46
	mov	word ptr es:[DATA_NEXT], ax	;@01A4A
	pop	ax	;@01A4E
	pop	es	;@01A4F
	mov	word ptr es:[SYM_DATA_BLOCK], ax	;@01A50
	ret	;@01A54
VALUE_BLOCK_AGAIN:	test	byte ptr ds:[PASS_FLAGS], 0Fh	;@01A55
	jne	VALUE_BLOCK_FIND	;@01A5A
	mov	bx, word ptr es:[SYM_DATA_BLOCK]	;@01A5C
VALUE_BLOCK_NEW:	push	es	;@01A61
VALUE_BLOCK_ALLOC:	call	ALLOC_SYMBOL_DATA	;@01A62
	mov	es, bx	;@01A65
VALUE_BLOCK_LINK:	mov	word ptr es:[DATA_NEXT], ax	;@01A67
	pop	es	;@01A6B
	jmp	VALUE_BLOCK_INIT	;@01A6C
VALUE_BLOCK_FIND:	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@01A6E
	mov	dx, word ptr ds:[LINE_SOURCE]	;@01A71
	push	es	;@01A75
	mov	cx, word ptr es:[SYM_DATA_BLOCK]	;@01A76
	jcxz	@@4	;@01A7B
	mov	es, cx	;@01A7D
@@1:	mov	bx, es	;@01A7F
	mov	cx, word ptr es:[DATA_NEXT]	;@01A81
	jcxz	VALUE_BLOCK_ALLOC	;@01A86
	mov	es, cx	;@01A88
	mov	di, word ptr es:[DATA_SOURCE]	;@01A8A
	mov	cx, word ptr es:[DATA_LINE]	;@01A8F
	call	far ptr COMPARE_SOURCE_POSITIONS	;@01A94
	je	@@3	;@01A99
	jae	@@1	;@01A9B
	mov	ax, es	;@01A9D
	pop	es	;@01A9F
	push	ax	;@01AA0
	call	VALUE_BLOCK_NEW	;@01AA1
@@2:	pop	cx	;@01AA4
	push	es	;@01AA5
	mov	es, ax	;@01AA6
	mov	word ptr es:[DATA_NEXT], cx	;@01AA8
	pop	es	;@01AAD
	ret	;@01AAE
@@3:	mov	ax, es	;@01AAF
	pop	es	;@01AB1
	mov	word ptr es:[SYM_DATA_BLOCK], ax	;@01AB2
	ret	;@01AB6
@@4:	pop	es	;@01AB7
	push	es	;@01AB8
	mov	cx, es	;@01AB9
	inc	cx	;@01ABB
	mov	es, cx	;@01ABC
	mov	di, word ptr es:[DATA_SOURCE]	;@01ABE
	mov	cx, word ptr es:[DATA_LINE]	;@01AC3
	call	far ptr COMPARE_SOURCE_POSITIONS	;@01AC8
	je	@@3	;@01ACD
	jae	@@1	;@01ACF
	call	ALLOC_SYMBOL_DATA	;@01AD1
	push	si	;@01AD4
	xor	si, si	;@01AD5
	push	es	;@01AD7
	pop	ds	;@01AD8
	mov	es, ax	;@01AD9
	xor	di, di	;@01ADB
	mov	cx, 8	;@01ADD
	rep movsw	;@01AE0
	push	ss	;@01AE2
	pop	ds	;@01AE3
	pop	si	;@01AE4
	pop	es	;@01AE5
	push	ax	;@01AE6
	call	VALUE_BLOCK_IN_SYMBOL	;@01AE7
	jmp	@@2	;@01AEA
; SYMBOL_DATA: AX = the symbol ES's data block for the current line: in the first pass
; SYM_DATA_BLOCK itself; with PASS_FLAGS bit 3, SYM_DATA_BLOCK when set, else the last block of
; the chain; in other passes the chain (DATA_NEXT) is followed from SYM_DATA_BLOCK (from the
; symbol's second paragraph ES+1 when it is 0) to the last definition made before the current
; line, which is stored back in SYM_DATA_BLOCK; when SYM_DATA_BLOCK is 0 and the line comes before
; ES+1's definition, the last block of the chain is taken instead (not stored).
SYMBOL_DATA:	test	byte ptr ds:[PASS_FLAGS], 0Fh	;@01AEC
	jne	@@3	;@01AF1
	mov	ax, word ptr es:[SYM_DATA_BLOCK]	;@01AF3
	ret	;@01AF7
@@1:	mov	cx, word ptr es:[SYM_DATA_BLOCK]	;@01AF8
	jcxz	@@2	;@01AFD
	mov	ax, cx	;@01AFF
	ret	;@01B01
@@2:	push	es	;@01B02
	mov	ax, es	;@01B03
	inc	ax	;@01B05
	mov	es, ax	;@01B06
	jmp	short @@7	;@01B08
@@3:	test	byte ptr ds:[PASS_FLAGS], 8	;@01B0A
	jne	@@1	;@01B0F
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]	;@01B11
	mov	dx, word ptr ds:[LINE_SOURCE]	;@01B14
	mov	cx, word ptr es:[SYM_DATA_BLOCK]	;@01B18
	push	es	;@01B1D
	jcxz	@@6	;@01B1E
	mov	es, cx	;@01B20
@@4:	mov	cx, word ptr es:[DATA_NEXT]	;@01B22
	mov	bx, es	;@01B27
	jcxz	@@5	;@01B29
	mov	es, cx	;@01B2B
	mov	di, word ptr es:[DATA_SOURCE]	;@01B2D
	mov	cx, word ptr es:[DATA_LINE]	;@01B32
	call	far ptr COMPARE_SOURCE_POSITIONS	;@01B37
	ja	@@4	;@01B3C
@@5:	mov	ax, bx	;@01B3E
	pop	es	;@01B40
	mov	word ptr es:[SYM_DATA_BLOCK], ax	;@01B41
	ret	;@01B45
@@6:	pop	es	;@01B46
	push	es	;@01B47
	mov	cx, es	;@01B48
	inc	cx	;@01B4A
	mov	es, cx	;@01B4B
	mov	di, word ptr es:[DATA_SOURCE]	;@01B4D
	mov	cx, word ptr es:[DATA_LINE]	;@01B52
	call	far ptr COMPARE_SOURCE_POSITIONS	;@01B57
	jae	@@4	;@01B5C
@@7:	mov	cx, word ptr es:[DATA_NEXT]	;@01B5E
	jcxz	@@8	;@01B63
	mov	es, cx	;@01B65
	jmp	@@7	;@01B67
@@8:	mov	ax, es	;@01B69
	pop	es	;@01B6B
	ret	;@01B6C
; ALLOC_SYMBOL_DATA: AX = a one-paragraph block for a symbol's data, from a pool of 40h paragraphs.
ALLOC_SYMBOL_DATA:	cmp	word ptr ds:[SYMBOL_DATA_POOL_LEFT], 0	;@01B6D
	jne	@@1	;@01B72
	mov	ax, 1	;@01B74
	mov	cx, 40h	;@01B77
	call	far ptr ALLOC_BLOCK	;@01B7A
	mov	word ptr ds:[SYMBOL_DATA_POOL_LEFT], cx	;@01B7F
	mov	word ptr ds:[SYMBOL_DATA_POOL_NEXT], ax	;@01B83
@@1:	mov	ax, word ptr ds:[SYMBOL_DATA_POOL_NEXT]	;@01B86
	add	word ptr ds:[SYMBOL_DATA_POOL_NEXT], 1	;@01B89
	sub	word ptr ds:[SYMBOL_DATA_POOL_LEFT], 1	;@01B8E
	ret	;@01B93
; TOKENS_RESET: no tokens, the line not yet tokenized.
TOKENS_RESET:	xor	ax, ax	;@01B94
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al	;@01B96
	mov	word ptr ds:[TOKENS_END], ax	;@01B99
	ret	;@01B9C
; MAKE_NUMBERED_NAME: the name "@" and the number AX in decimal (no leading zeros) built at
; NAME_BUFFER (3E0Ch) and looked up with FIND_OR_ADD_SYMBOL (DX the symbol, made when new; AX its
; token, SYM_TOKEN): the names of the anonymous @@ labels (ANON_LABEL_COUNTER).
MAKE_NUMBERED_NAME:	mov	di, NAME_BUFFER	;@01B9D
	push	ss	;@01BA0
	pop	es	;@01BA1
	mov	cx, ax	;@01BA2
	mov	al, 40h	;@01BA4
	stosb	;@01BA6
	mov	dx, 2710h	;@01BA7
	mov	ah, 30h	;@01BAA
	call	@@1	;@01BAC
	mov	dx, 3E8h	;@01BAF
	call	@@1	;@01BB2
	mov	dx, 64h	;@01BB5
	call	@@1	;@01BB8
	mov	dx, 0Ah	;@01BBB
	call	@@1	;@01BBE
	mov	dx, 1	;@01BC1
	mov	ah, 0FFh	;@01BC4
	call	@@1	;@01BC6
	mov	cx, di	;@01BC9
	mov	bx, NAME_BUFFER	;@01BCB
	sub	cx, bx	;@01BCE
	jmp	FIND_OR_ADD_SYMBOL	;@01BD0
@@1:	mov	al, 2Fh	;@01BD3
@@2:	inc	al	;@01BD5
	sub	cx, dx	;@01BD7
	jae	@@2	;@01BD9
	add	cx, dx	;@01BDB
	cmp	al, ah	;@01BDD
	je	@@3	;@01BDF
	stosb	;@01BE1
	mov	ah, 0FFh	;@01BE2
@@3:	ret	;@01BE4
; REST_OF_LINE: the rest of the line as text (blanks before and after left off): BX its start,
; CX its length.
REST_OF_LINE:	push	si	;@01BE5
	mov	bx, CHAR_CLASSES	;@01BE6
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@01BE9
@@1:	mov	al, byte ptr [si]	;@01BED
	xlat	;@01BEF
	test	al, 2	;@01BF0
	je	@@2	;@01BF2
	inc	si	;@01BF4
	jmp	@@1	;@01BF5
@@2:	test	al, 1	;@01BF7
	jne	@@5	;@01BF9
	mov	dx, si	;@01BFB
@@3:	test	al, 1	;@01BFD
	jne	@@6	;@01BFF
	mov	cx, si	;@01C01
@@4:	inc	si	;@01C03
	mov	al, byte ptr [si]	;@01C04
	xlat	;@01C06
	test	al, 2	;@01C07
	jne	@@4	;@01C09
	jmp	@@3	;@01C0B
@@5:	mov	word ptr ds:[LINE_SCAN_POS], si	;@01C0D
	mov	cx, 0	;@01C11
	pop	si	;@01C14
	ret	;@01C15
@@6:	inc	cx	;@01C16
	mov	word ptr ds:[LINE_SCAN_POS], si	;@01C17
	pop	si	;@01C1B
	mov	bx, dx	;@01C1C
	sub	cx, bx	;@01C1E
	xor	al, al	;@01C20
	ret	;@01C22
; COMMENT_DELIMITER: the rest of the line after the blanks, semicolons included: BX its start (on
; COMMENT's first line, the delimiter), CX its length; LINE_SCAN_POS moved to the line's end.
; Called again for each following line while the delimiter is looked for.
COMMENT_DELIMITER:	push	si	;@01C23
	mov	bx, CHAR_CLASSES	;@01C24
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@01C27
@@1:	mov	al, byte ptr [si]	;@01C2B
	xlat	;@01C2D
	test	al, 2	;@01C2E
	je	@@2	;@01C30
	inc	si	;@01C32
	jmp	@@1	;@01C33
@@2:	mov	dx, si	;@01C35
@@3:	test	al, 1	;@01C37
	jne	@@5	;@01C39
@@4:	inc	si	;@01C3B
	mov	al, byte ptr [si]	;@01C3C
	xlat	;@01C3E
	jmp	@@3	;@01C3F
@@5:	cmp	byte ptr [si], 3Bh	;@01C41
	je	@@4	;@01C44
	mov	word ptr ds:[LINE_SCAN_POS], si	;@01C46
	mov	cx, si	;@01C4A
	pop	si	;@01C4C
	mov	bx, dx	;@01C4D
	sub	cx, bx	;@01C4F
	ret	;@01C51
; TEXT_ARGUMENT: a text argument after the blanks, zero flag set with BX its start and CX its
; length: <text> (to the next >, a ";" or the line's end; LINE_SCAN_POS moved on past it), a text
; macro's name (its text copied to 420Ch; CX 0 when the macro is undefined), or %expr
; (PERCENT_ARGUMENT's text at 420Ch); a "\" before it joins the next line (CONTINUE_LINE).
; Anything else: zero flag clear (an undefined name is marked UNDEF_FLAGS 2).
TEXT_ARGUMENT:	push	si	;@01C52
@@1:	mov	bx, CHAR_CLASSES	;@01C53
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@01C56
@@2:	lodsb	;@01C5A
	xlat	;@01C5B
	test	al, 2	;@01C5C
	jne	@@2	;@01C5E
	dec	si	;@01C60
	and	al, al	;@01C61
	je	@@4	;@01C63
	mov	dx, si	;@01C65
	cmp	byte ptr [si], 3Ch	;@01C67
	jne	@@7	;@01C6A
	inc	dx	;@01C6C
@@3:	inc	si	;@01C6D
	mov	al, byte ptr [si]	;@01C6E
	cmp	al, 3Eh	;@01C70
	je	@@5	;@01C72
	xlat	;@01C74
	test	al, 1	;@01C75
	je	@@3	;@01C77
	mov	cx, si	;@01C79
	mov	word ptr ds:[LINE_SCAN_POS], si	;@01C7B
	jmp	short @@6	;@01C7F
@@4:	push	es	;@01C81
	call	CONTINUE_LINE	;@01C82
	pop	es	;@01C85
	jmp	@@1	;@01C86
@@5:	mov	cx, si	;@01C88
	inc	si	;@01C8A
	mov	word ptr ds:[LINE_SCAN_POS], si	;@01C8B
@@6:	pop	si	;@01C8F
	mov	bx, dx	;@01C90
	sub	cx, bx	;@01C92
	xor	al, al	;@01C94
	ret	;@01C96
@@7:	pop	si	;@01C97
	push	word ptr ds:[LINE_SCAN_POS]	;@01C98
	call	NEXT_TOKEN_RAW	;@01C9C
	pop	cx	;@01C9F
	push	es	;@01CA0
	jne	@@8	;@01CA1
	and	ah, ah	;@01CA3
	je	@@8	;@01CA5
	mov	es, dx	;@01CA7
	mov	al, byte ptr es:[SYM_KIND]	;@01CA9
	and	al, 3Fh	;@01CAD
	jne	@@12	;@01CAF
	or	byte ptr es:[UNDEF_FLAGS], 2	;@01CB1
@@8:	pop	es	;@01CB7
	mov	word ptr ds:[LINE_SCAN_POS], cx	;@01CB8
	mov	word ptr ds:[TOKENS_END], si	;@01CBC
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0	;@01CC0
	push	si	;@01CC5
	mov	si, cx	;@01CC6
	mov	bx, CHAR_CLASSES	;@01CC8
@@9:	mov	al, byte ptr [si]	;@01CCB
	xlat	;@01CCD
	test	al, 2	;@01CCE
	je	@@10	;@01CD0
	inc	si	;@01CD2
	jmp	@@9	;@01CD3
@@10:	cmp	byte ptr [si], 25h	;@01CD5
	jne	@@11	;@01CD8
	inc	si	;@01CDA
	mov	word ptr ds:[LINE_SCAN_POS], si	;@01CDB
	pop	si	;@01CDF
	mov	di, NAME_BUFFER+400h	;@01CE0
	push	di	;@01CE3
	call	PERCENT_ARGUMENT	;@01CE4
	pop	bx	;@01CE7
	mov	cx, di	;@01CE8
	sub	cx, bx	;@01CEA
	xor	al, al	;@01CEC
	mov	word ptr ds:[TOKENS_END], si	;@01CEE
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al	;@01CF2
	ret	;@01CF5
@@11:	pop	si	;@01CF6
	ret	;@01CF7
@@12:	cmp	al, 1	;@01CF8
	jne	@@8	;@01CFA
	add	si, 2	;@01CFC
	call	SYMBOL_DATA	;@01CFF
	mov	es, ax	;@01D02
	xor	cx, cx	;@01D04
	test	byte ptr es:[DATA_FLAGS], 1	;@01D06
	je	@@13	;@01D0C
	mov	ax, word ptr es:[TEXT_HANDLE]	;@01D0E
	mov	cx, word ptr es:[TEXT_LENGTH]	;@01D12
	call	far ptr HANDLE_ADDRESS	;@01D17
	push	ds	;@01D1C
	push	si	;@01D1D
	push	es	;@01D1E
	push	ds	;@01D1F
	pop	es	;@01D20
	pop	ds	;@01D21
	mov	si, di	;@01D22
	mov	di, NAME_BUFFER+400h	;@01D24
	mov	bx, di	;@01D27
	push	cx	;@01D29
	shr	cx, 1	;@01D2A
	rep movsw	;@01D2C
	rcl	cx, 1	;@01D2E
	rep movsb	;@01D30
	pop	cx	;@01D32
	pop	si	;@01D33
	pop	ds	;@01D34
	xor	al, al	;@01D35
@@13:	pop	es	;@01D37
	ret	;@01D38
; FILE_NAME_TEXT: a file name in the line: after the blanks, the characters up to a blank, a
; comma, a ";" or the line's end (BX its start, CX its length, LINE_SCAN_POS moved past it); zero
; flag clear (AL FFh) when there are none.
FILE_NAME_TEXT:	push	si	;@01D39
	mov	bx, CHAR_CLASSES	;@01D3A
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@01D3D
@@1:	mov	al, byte ptr [si]	;@01D41
	xlat	;@01D43
	test	al, 2	;@01D44
	je	@@2	;@01D46
	inc	si	;@01D48
	jmp	@@1	;@01D49
@@2:	mov	dx, si	;@01D4B
@@3:	mov	al, byte ptr [si]	;@01D4D
	cmp	al, 2Ch	;@01D4F
	je	@@4	;@01D51
	xlat	;@01D53
	test	al, 3	;@01D54
	jne	@@4	;@01D56
	inc	si	;@01D58
	jmp	@@3	;@01D59
@@4:	mov	cx, si	;@01D5B
	mov	word ptr ds:[LINE_SCAN_POS], si	;@01D5D
	pop	si	;@01D61
	mov	bx, dx	;@01D62
	sub	cx, bx	;@01D64
	je	@@5	;@01D66
	xor	al, al	;@01D68
	ret	;@01D6A
@@5:	xor	al, al	;@01D6B
	dec	al	;@01D6D
	ret	;@01D6F
; TOKEN_POSITION: CX = where the lexer is in the line ([3E0Ah]).
TOKEN_POSITION:	mov	cx, word ptr ds:[LINE_SCAN_POS]	;@01D70
	ret	;@01D74
; NEXT_TOKEN_RAW_8: NEXT_TOKEN_RAW with the lexer's flag 8 too.
NEXT_TOKEN_RAW_8:	or	byte ptr ds:[LEXER_FLAGS], 8	;@01D75
; NEXT_TOKEN_RAW, NEXT_TOKEN_4: NEXT_TOKEN with the lexer's flags [39B8h] set for the one token
; (3: no text macro expansion; 4: another mode).
NEXT_TOKEN_RAW:	or	byte ptr ds:[LEXER_FLAGS], 2	;@01D7A
; NEXT_TOKEN_1: NEXT_TOKEN with lexer flag 1 (a token routine PARSE_LANG_MODIFIERS passes in DI).
NEXT_TOKEN_1	equ	$	; equ $, not a label, to keep the @@ scope
	or	byte ptr ds:[LEXER_FLAGS], 1	;@01D7F
	call	NEXT_TOKEN	;@01D84
	mov	byte ptr ds:[LEXER_FLAGS], 0	;@01D87
	ret	;@01D8C
NEXT_TOKEN_4:	mov	byte ptr ds:[LEXER_FLAGS], 4	;@01D8D
	call	NEXT_TOKEN	;@01D92
	mov	byte ptr ds:[LEXER_FLAGS], 0	;@01D95
	ret	;@01D9A
; DECORATE_PUBLIC_NAME: the public name of the symbol DX re-made from its text in the line at CX
; into a new handle (SYM_NAME_HANDLE), not in PASS_FLAGS bits 0-1 passes and only with
; OPTION_FLAGS bit 0 or MODEL_AND_LANGUAGE bit 40h: a leading underscore when MODEL_AND_LANGUAGE
; bit 40h is set (SYM_NUMBER+1 bit 7 counts it); the text kept as written when OPTION_FLAGS bits
; 0-1 are 1 or 2 (or 3, with bit 40h set or bit 10h clear), else upper-cased. Skipped for a kind
; 0Bh symbol and when SYM_NAME_HANDLE no longer holds SYM_NAME (done once).
DECORATE_PUBLIC_NAME:	test	byte ptr ds:[PASS_FLAGS], 3	;@01D9B
	jne	@@1	;@01DA0
	test	word ptr ds:[OPTION_FLAGS], 1	;@01DA2
	jne	@@2	;@01DA8
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 40h	;@01DAA
	jne	@@2	;@01DAF
@@1:	ret	;@01DB1
@@2:	and	dh, dh	;@01DB2
	je	@@1	;@01DB4
	mov	es, dx	;@01DB6
	cmp	byte ptr es:[SYM_KIND], 0Bh	;@01DB8
	je	@@1	;@01DBE
	push	ax	;@01DC0
	push	si	;@01DC1
	mov	si, cx	;@01DC2
	mov	bx, CHAR_CLASSES	;@01DC4
@@3:	lodsb	;@01DC7
	xlat	;@01DC8
	test	al, 2	;@01DC9
	jne	@@3	;@01DCB
	dec	si	;@01DCD
	push	es	;@01DCE
	les	di, dword ptr es:[SYM_NAME]	;@01DCF
	call	far ptr ADDRESS_HANDLE	;@01DD4
	pop	es	;@01DD9
	cmp	ax, word ptr es:[SYM_NAME_HANDLE]	;@01DDA
	jne	@@10	;@01DDF
	mov	bx, es	;@01DE1
	mov	al, byte ptr es:[SYM_NAME_LENGTH]	;@01DE3
	xor	ah, ah	;@01DE7
	mov	cx, ax	;@01DE9
	and	byte ptr es:[SYM_NUMBER+1], 7Fh	;@01DEB
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 40h	;@01DF1
	je	@@4	;@01DF6
	inc	al	;@01DF8
	or	byte ptr es:[SYM_NUMBER+1], 80h	;@01DFA
	call	far ptr ALLOC_HANDLE	;@01E00
	mov	byte ptr es:[di], 5Fh	;@01E05
	inc	di	;@01E09
	jmp	short @@5	;@01E0A
@@4:	call	far ptr ALLOC_HANDLE	;@01E0C
@@5:	push	es	;@01E11
	mov	es, bx	;@01E12
	mov	word ptr es:[SYM_NAME_HANDLE], ax	;@01E14
	pop	es	;@01E18
	mov	dx, bx	;@01E19
	mov	ax, word ptr ds:[OPTION_FLAGS]	;@01E1B
	and	ax, 3	;@01E1E
	cmp	ax, 3	;@01E21
	je	@@7	;@01E24
	and	ax, ax	;@01E26
	je	@@8	;@01E28
@@6:	rep movsb	;@01E2A
	jmp	short @@10	;@01E2C
@@7:	test	byte ptr ds:[MODEL_AND_LANGUAGE], 40h	;@01E2E
	jne	@@6	;@01E33
	test	byte ptr ds:[MODEL_AND_LANGUAGE], 10h	;@01E35
	je	@@6	;@01E3A
@@8:	mov	bx, CHAR_CLASSES	;@01E3C
@@9:	lodsb	;@01E3F
	mov	ah, al	;@01E40
	xlat	;@01E42
	and	al, 20h	;@01E43
	sub	ah, al	;@01E45
	mov	al, ah	;@01E47
	stosb	;@01E49
	loop	@@9	;@01E4A
@@10:	pop	si	;@01E4C
	pop	ax	;@01E4D
	ret	;@01E4E
; RESTART_LINE: tokenize again from the text at AX (token SI), after a substitution.
RESTART_LINE:	test	byte ptr ds:[PASS_FLAGS], 2	;@01E4F
	jne	@@1	;@01E54
	mov	word ptr ds:[LINE_SCAN_POS], ax	;@01E56
	mov	word ptr ds:[TOKENS_END], si	;@01E59
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0	;@01E5D
@@1:	ret	;@01E62
; START_MACRO_BODY: queue a macro body: bind the call, bind its parameters, substitute, start the
; queued text.
START_MACRO_BODY	label	near
	call	MACRO_CALL_START	;@01E63
	call	BIND_MACRO_PARAMS	;@01E66
	call	SUBSTITUTE_LINE	;@01E69
	call	FREE_PARAM_TEXTS	;@01E6C
	call	far ptr START_QUEUED_TEXT	;@01E6F
	ret
; EXPAND_PCT_LINE: the % directive's line (DIR_PCT keeps it as the one body line of the block ES;
; AX the MACRO keyword names the source level): an expansion begun (MACRO_CALL_START) with
; SUBST_FIND_ROUTINE PCT_SYMBOL_FIND and SUBST_TEXT_ROUTINE PCT_SYMBOL_TEXT, so SUBSTITUTE_LINE replaces each text
; macro's name by its text (no dummy arguments), and the line queued (START_QUEUED_TEXT) (formerly
; EXPAND_MACRO).
EXPAND_PCT_LINE:	call	MACRO_CALL_START	;@01E75
	mov	word ptr ds:[SUBST_FIND_ROUTINE], offset PCT_SYMBOL_FIND	;@01E78
	mov	word ptr ds:[SUBST_TEXT_ROUTINE], offset PCT_SYMBOL_TEXT	;@01E7E
	call	SUBSTITUTE_LINE	;@01E84
	call	far ptr START_QUEUED_TEXT	;@01E87
	ret	;@01E8C
; EXPAND_REPT: REPT's body queued again and again, the count in DX:BX.
EXPAND_REPT:	push	bx	;@01E8D
	push	dx	;@01E8E
	call	MACRO_CALL_START	;@01E8F
	pop	dx	;@01E92
	pop	bx	;@01E93
@@1:	mov	ax, bx	;@01E94
	or	ax, dx	;@01E96
	je	@@2	;@01E98
	push	bx	;@01E9A
	push	dx	;@01E9B
	call	BIND_MACRO_PARAMS	;@01E9C
	call	SUBSTITUTE_LINE	;@01E9F
	call	FREE_PARAM_TEXTS	;@01EA2
	pop	dx	;@01EA5
	pop	bx	;@01EA6
	sub	bx, 1	;@01EA7
	sbb	dx, 0	;@01EAA
	jmp	@@1	;@01EAD
@@2:	call	far ptr START_QUEUED_TEXT	;@01EAF
	ret	;@01EB4
; PARSE_IRP, PARSE_IRPC, EXPAND_IRP, EXPAND_IRPC: IRP's and IRPC's list (the dummy argument is
; already added by DIR_IRP, DIR_IRPC), then the body queued once per item (per character for
; IRPC). PARSE_IRP: IRP's list copied to 420Ch, its length in MACRO_ARGS_LENGTH: in < > (nested;
; "!" keeps the next character; quoted strings whole), or up to a blank or the line's end;
; LINE_SCAN_POS is moved past it only in the < > form.
PARSE_IRP:	push	si	;@01EB5
	push	es	;@01EB6
	push	ss	;@01EB7
	pop	es	;@01EB8
	mov	di, NAME_BUFFER+400h	;@01EB9
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@01EBC
	mov	bx, CHAR_CLASSES	;@01EC0
@@1:	lodsb	;@01EC3
	xlat	;@01EC4
	test	al, 2	;@01EC5
	jne	@@1	;@01EC7
	dec	si	;@01EC9
	cmp	byte ptr [si], 3Ch	;@01ECA
	jne	@@11	;@01ECD
	mov	dx, si	;@01ECF
	inc	dx	;@01ED1
	mov	ah, 1	;@01ED2
@@2:	inc	si	;@01ED4
@@3:	mov	al, byte ptr [si]	;@01ED5
	cmp	al, 3Ch	;@01ED7
	je	@@4	;@01ED9
	cmp	al, 3Eh	;@01EDB
	je	@@9	;@01EDD
	cmp	al, 21h	;@01EDF
	je	@@5	;@01EE1
	cmp	al, 22h	;@01EE3
	je	@@6	;@01EE5
	cmp	al, 27h	;@01EE7
	je	@@6	;@01EE9
	xlat	;@01EEB
	test	al, 1	;@01EEC
	je	@@2	;@01EEE
	mov	cx, si	;@01EF0
	mov	word ptr ds:[LINE_SCAN_POS], si	;@01EF2
	jmp	short @@10	;@01EF6
@@4:	inc	ah	;@01EF8
	jmp	@@2	;@01EFA
@@5:	inc	si	;@01EFC
	mov	al, byte ptr [si]	;@01EFD
	cmp	al, 0Dh	;@01EFF
	jne	@@2	;@01F01
	jmp	@@3	;@01F03
@@6:	mov	ch, al	;@01F05
	inc	si	;@01F07
@@7:	lodsb	;@01F08
	cmp	al, 0Dh	;@01F09
	je	@@8	;@01F0B
	cmp	al, ch	;@01F0D
	jne	@@7	;@01F0F
	cmp	byte ptr [si], ch	;@01F11
	jne	@@3	;@01F13
	inc	si	;@01F15
	jmp	@@7	;@01F16
@@8:	dec	si	;@01F18
	mov	cx, si	;@01F19
	mov	word ptr ds:[LINE_SCAN_POS], si	;@01F1B
	jmp	short @@10	;@01F1F
@@9:	dec	ah	;@01F21
	jne	@@2	;@01F23
	mov	cx, si	;@01F25
	inc	si	;@01F27
	mov	word ptr ds:[LINE_SCAN_POS], si	;@01F28
@@10:	mov	bx, dx	;@01F2C
	sub	cx, bx	;@01F2E
	mov	word ptr ds:[MACRO_ARGS_LENGTH], cx	;@01F30
	mov	si, bx	;@01F34
	shr	cx, 1	;@01F36
	rep movsw	;@01F38
	rcl	cx, 1	;@01F3A
	rep movsb	;@01F3C
	pop	es	;@01F3E
	pop	si	;@01F3F
	ret	;@01F40
@@11:	inc	si	;@01F41
	xor	cx, cx	;@01F42
@@12:	test	al, 1	;@01F44
	jne	@@13	;@01F46
	mov	al, byte ptr [si-1]	;@01F48
	stosb	;@01F4B
	inc	cx	;@01F4C
	lodsb	;@01F4D
	xlat	;@01F4E
	test	al, 2	;@01F4F
	je	@@12	;@01F51
@@13:	mov	word ptr ds:[MACRO_ARGS_LENGTH], cx	;@01F53
	pop	es	;@01F57
	pop	si	;@01F58
	ret	;@01F59
; PARSE_IRPC: IRPC's character list (in < >, nested, or up to a blank or the line's end) copied to
; 420Ch, its length in MACRO_ARGS_LENGTH; LINE_SCAN_POS is moved past it only in the < > form.
PARSE_IRPC:	push	si	;@01F5A
	push	es	;@01F5B
	push	ss	;@01F5C
	pop	es	;@01F5D
	mov	di, NAME_BUFFER+400h	;@01F5E
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@01F61
	mov	bx, CHAR_CLASSES	;@01F65
@@1:	lodsb	;@01F68
	xlat	;@01F69
	test	al, 2	;@01F6A
	jne	@@1	;@01F6C
	dec	si	;@01F6E
	cmp	byte ptr [si], 3Ch	;@01F6F
	jne	@@6	;@01F72
	mov	dx, si	;@01F74
	inc	dx	;@01F76
	mov	ah, 1	;@01F77
@@2:	inc	si	;@01F79
	mov	al, byte ptr [si]	;@01F7A
	cmp	al, 3Ch	;@01F7C
	je	@@3	;@01F7E
	cmp	al, 3Eh	;@01F80
	je	@@4	;@01F82
	xlat	;@01F84
	test	al, 1	;@01F85
	je	@@2	;@01F87
	mov	cx, si	;@01F89
	mov	word ptr ds:[LINE_SCAN_POS], si	;@01F8B
	jmp	short @@5	;@01F8F
@@3:	inc	ah	;@01F91
	jmp	@@2	;@01F93
@@4:	dec	ah	;@01F95
	jne	@@2	;@01F97
	mov	cx, si	;@01F99
	inc	si	;@01F9B
	mov	word ptr ds:[LINE_SCAN_POS], si	;@01F9C
@@5:	mov	bx, dx	;@01FA0
	sub	cx, bx	;@01FA2
	mov	word ptr ds:[MACRO_ARGS_LENGTH], cx	;@01FA4
	mov	si, bx	;@01FA8
	shr	cx, 1	;@01FAA
	rep movsw	;@01FAC
	rcl	cx, 1	;@01FAE
	rep movsb	;@01FB0
	pop	es	;@01FB2
	pop	si	;@01FB3
	ret	;@01FB4
@@6:	inc	si	;@01FB5
	xor	cx, cx	;@01FB6
@@7:	test	al, 1	;@01FB8
	jne	@@8	;@01FBA
	mov	al, byte ptr [si-1]	;@01FBC
	stosb	;@01FBF
	inc	cx	;@01FC0
	lodsb	;@01FC1
	xlat	;@01FC2
	test	al, 2	;@01FC3
	je	@@7	;@01FC5
@@8:	mov	word ptr ds:[MACRO_ARGS_LENGTH], cx	;@01FC7
	pop	es	;@01FCB
	pop	si	;@01FCC
	ret	;@01FCD
; EXPAND_IRP: IRP's list rebuilt in LINE_BUFFER with each item in < > (a <...> or ! item kept), then
; the
; body substituted and queued for each item, and START_QUEUED_TEXT.
EXPAND_IRP:	call	MACRO_CALL_START	;@01FCE
	push	ss	;@01FD1
	pop	es	;@01FD2
	mov	si, NAME_BUFFER+400h	;@01FD3
	mov	di, LINE_BUFFER	;@01FD6
	mov	cx, word ptr ds:[MACRO_ARGS_LENGTH]	;@01FD9
	mov	word ptr ds:[LINE_SCAN_POS], di	;@01FDD
@@1:	jcxz	@@7	;@01FE1
@@2:	lodsb	;@01FE3
	cmp	al, 20h	;@01FE4
	ja	@@4	;@01FE6
	loop	@@2	;@01FE8
	jmp	short @@7	;@01FEA
@@3:	call	far ptr START_QUEUED_TEXT	;@01FEC
	ret	;@01FF1
@@4:	dec	si	;@01FF2
	cmp	al, 3Ch	;@01FF3
	je	@@6	;@01FF5
	cmp	al, 21h	;@01FF7
	je	@@6	;@01FF9
	mov	al, 3Ch	;@01FFB
	stosb	;@01FFD
	call	COPY_ARGUMENT_TEXT	;@01FFE
	mov	al, 3Eh	;@02001
	stosb	;@02003
@@5:	jcxz	@@7	;@02004
	lodsb	;@02006
	stosb	;@02007
	dec	cx	;@02008
	jmp	@@1	;@02009
@@6:	call	@@10	;@0200B
	jmp	@@5	;@0200E
@@7:	mov	al, 0Dh	;@02010
	stosb	;@02012
@@8:	mov	si, word ptr ds:[LINE_SCAN_POS]	;@02013
	mov	bx, CHAR_CLASSES	;@02017
@@9:	lodsb	;@0201A
	xlat	;@0201B
	test	al, 2	;@0201C
	jne	@@9	;@0201E
	test	al, 1	;@02020
	jne	@@3	;@02022
	dec	si	;@02024
	call	BIND_MACRO_PARAMS	;@02025
	call	SUBSTITUTE_LINE	;@02028
	call	FREE_PARAM_TEXTS	;@0202B
	jmp	@@8	;@0202E
@@10:	jcxz	@@11	;@02030
	xor	dl, dl	;@02032
	call	ARG_COPY_TEXT	;@02034
	jb	@@10	;@02037
@@11:	ret	;@02039
; ARG_COPY_TEXT, ARG_COPY_DONE, ARG_COPY_CHAR, ARG_COPY_OPEN, ARG_COPY_CLOSE, ARG_COPY_CLOSED,
; ARG_COPY_QUOTED: an argument's text copied from SI to DI, CX characters at most, DL the depth of
; < > brackets: a comma at depth 0 ends it (not copied); "!" is copied with the character after
; it; "<" goes a level deeper; a ">" that closes the outermost bracket is copied and returns with
; carry set; a quoted string is copied whole. Carry clear at the comma or when CX runs out.
ARG_COPY_TEXT:	and	dl, dl	;@0203A
	jne	@@1	;@0203C
	cmp	byte ptr [si], 2Ch	;@0203E
	je	ARG_COPY_DONE	;@02041
@@1:	lodsb	;@02043
	cmp	al, 22h	;@02044
	je	ARG_COPY_QUOTED	;@02046
	cmp	al, 27h	;@02048
	je	ARG_COPY_QUOTED	;@0204A
	cmp	al, 21h	;@0204C
	je	ARG_COPY_CHAR	;@0204E
	cmp	al, 3Ch	;@02050
	je	ARG_COPY_OPEN	;@02052
	cmp	al, 3Eh	;@02054
	je	ARG_COPY_CLOSE	;@02056
; ARG_COPY_LOOP: store the character AL and go on with ARG_COPY_TEXT while CX lasts.
ARG_COPY_LOOP:	stosb	;@02058
	loop	ARG_COPY_TEXT	;@02059
ARG_COPY_DONE:	clc	;@0205B
	ret	;@0205C
ARG_COPY_CHAR:	stosb	;@0205D
	dec	cx	;@0205E
	je	ARG_COPY_DONE	;@0205F
	lodsb	;@02061
	jmp	ARG_COPY_LOOP	;@02062
ARG_COPY_OPEN:	inc	dl	;@02064
; ARG_COPY_OPEN_STORE: the rest of ARG_COPY_OPEN (which falls into it; nothing jumps here): on to
; ARG_COPY_LOOP to store the "<" (formerly EXPAND_IRP_TO_ARG_COPY_LOOP).
ARG_COPY_OPEN_STORE:	jmp	ARG_COPY_LOOP	;@02066
ARG_COPY_CLOSE:	and	dl, dl	;@02068
	je	ARG_COPY_LOOP	;@0206A
	dec	dl	;@0206C
ARG_COPY_CLOSED:	jne	ARG_COPY_LOOP	;@0206E
	stosb	;@02070
	dec	cx	;@02071
	stc	;@02072
	ret	;@02073
ARG_COPY_QUOTED:	stosb	;@02074
	dec	cx	;@02075
	je	ARG_COPY_DONE	;@02076
	mov	ah, al	;@02078
@@1:	lodsb	;@0207A
	cmp	al, ah	;@0207B
	je	@@2	;@0207D
	stosb	;@0207F
	loop	@@1	;@02080
	clc	;@02082
	ret	;@02083
@@2:	stosb	;@02084
	dec	cx	;@02085
	je	ARG_COPY_DONE	;@02086
	cmp	byte ptr [si], al	;@02088
	jne	ARG_COPY_TEXT	;@0208A
	jmp	@@1	;@0208C
; COPY_ARGUMENT_TEXT: copy an argument's text from SI to DI up to its comma (not copied) or CX
; characters, with one level of < > taken off (a stray > dropped), "!" kept with the character
; after it and quoted strings kept whole.
COPY_ARGUMENT_TEXT:	jcxz	@@4	;@0208E
@@1:	cmp	byte ptr [si], 2Ch	;@02090
	je	@@4	;@02093
	lodsb	;@02095
	cmp	al, 22h	;@02096
	je	@@7	;@02098
	cmp	al, 27h	;@0209A
	je	@@7	;@0209C
	cmp	al, 21h	;@0209E
	je	@@5	;@020A0
	cmp	al, 3Ch	;@020A2
	je	@@6	;@020A4
	cmp	al, 3Eh	;@020A6
	je	@@3	;@020A8
@@2:	stosb	;@020AA
@@3:	loop	@@1	;@020AB
@@4:	ret	;@020AD
@@5:	stosb	;@020AE
	dec	cx	;@020AF
	je	@@4	;@020B0
	lodsb	;@020B2
	jmp	@@2	;@020B3
@@6:	dec	cx	;@020B5
	jcxz	@@4	;@020B6
	mov	dl, 1	;@020B8
	call	ARG_COPY_TEXT	;@020BA
	jae	COPY_ARGUMENT_TEXT	;@020BD
	dec	di	;@020BF
	jmp	COPY_ARGUMENT_TEXT	;@020C0
@@7:	stosb	;@020C2
	dec	cx	;@020C3
	je	@@4	;@020C4
	mov	ah, al	;@020C6
@@8:	lodsb	;@020C8
	cmp	al, ah	;@020C9
	je	@@9	;@020CB
	stosb	;@020CD
	loop	@@8	;@020CE
	ret	;@020D0
@@9:	stosb	;@020D1
	dec	cx	;@020D2
	je	@@4	;@020D3
	cmp	byte ptr [si], al	;@020D5
	jne	COPY_ARGUMENT_TEXT	;@020D7
	jmp	@@8	;@020D9
; EXPAND_IRPC: IRPC's characters rebuilt in LINE_BUFFER as "!c," items (< and > left out), then the
; body
; substituted and queued for each, and START_QUEUED_TEXT.
EXPAND_IRPC:	call	MACRO_CALL_START	;@020DB
	mov	si, NAME_BUFFER+400h	;@020DE
	mov	di, LINE_BUFFER	;@020E1
	mov	cx, word ptr ds:[MACRO_ARGS_LENGTH]	;@020E4
	mov	word ptr ds:[LINE_SCAN_POS], di	;@020E8
	mov	bx, CHAR_CLASSES	;@020EC
	jcxz	@@3	;@020EF
@@1:	lodsb	;@020F1
	cmp	al, 3Ch	;@020F2
	je	@@2	;@020F4
	cmp	al, 3Eh	;@020F6
	je	@@2	;@020F8
	mov	byte ptr [di], 21h	;@020FA
	mov	byte ptr [di+1], al	;@020FD
	mov	byte ptr [di+2], 2Ch	;@02100
	add	di, 3	;@02104
@@2:	loop	@@1	;@02107
	dec	di	;@02109
@@3:	mov	byte ptr [di], 0Dh	;@0210A
@@4:	mov	si, word ptr ds:[LINE_SCAN_POS]	;@0210D
	mov	bx, CHAR_CLASSES	;@02111
@@5:	mov	al, byte ptr [si]	;@02114
	xlat	;@02116
	test	al, 2	;@02117
	je	@@6	;@02119
	inc	si	;@0211B
	jmp	@@5	;@0211C
@@6:	test	al, 1	;@0211E
	jne	@@7	;@02120
	call	BIND_MACRO_PARAMS	;@02122
	call	SUBSTITUTE_LINE	;@02125
	call	FREE_PARAM_TEXTS	;@02128
	jmp	@@4	;@0212B
@@7:	call	far ptr START_QUEUED_TEXT	;@0212D
	ret	;@02132
; MACRO_CALL_ARGS: the macro call's next argument (MACRO_ARGUMENT) copied to 420Ch, its length in
; MACRO_ARGS_LENGTH; the blanks and one comma after it are passed over (LINE_SCAN_POS).
MACRO_CALL_ARGS:	mov	di, NAME_BUFFER+400h	;@02133
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@02136
	mov	bx, CHAR_CLASSES	;@0213A
@@1:	lodsb	;@0213D
	xlat	;@0213E
	test	al, 2	;@0213F
	jne	@@1	;@02141
	dec	si	;@02143
	call	MACRO_ARGUMENT	;@02144
	mov	bx, CHAR_CLASSES	;@02147
@@2:	lodsb	;@0214A
	xlat	;@0214B
	test	al, 2	;@0214C
	jne	@@2	;@0214E
	dec	si	;@02150
	test	al, 1	;@02151
	jne	@@3	;@02153
	cmp	byte ptr [si], 2Ch	;@02155
	jne	@@3	;@02158
	inc	si	;@0215A
@@3:	mov	word ptr ds:[LINE_SCAN_POS], si	;@0215B
	sub	di, NAME_BUFFER+400h	;@0215F
	mov	word ptr ds:[MACRO_ARGS_LENGTH], di	;@02163
	ret	;@02167
; MACRO_CALL_START: begin an expansion of the macro, REPT, IRP, IRPC or % block ES
; (CURRENT_MACRO_BLOCK): SUBST_FIND_ROUTINE and SUBST_TEXT_ROUTINE set to the dummy argument
; search (MACRO_ARG_FIND) and text (MACRO_ARG_TEXT), and a source level pushed (PUSH_SOURCE) named by the symbol AX
; (the macro or the keyword).
MACRO_CALL_START:	mov	word ptr ds:[SUBST_FIND_ROUTINE], offset MACRO_ARG_FIND	;@02168
	mov	word ptr ds:[SUBST_TEXT_ROUTINE], offset MACRO_ARG_TEXT	;@0216E
	mov	word ptr ds:[CURRENT_MACRO_BLOCK], es	;@02174
	mov	es, ax	;@02178
	mov	cl, byte ptr es:[SYM_NAME_LENGTH]	;@0217A
	xor	ch, ch	;@0217F
	les	di, dword ptr es:[SYM_NAME]	;@02181
	call	far ptr PUSH_SOURCE	;@02186
	ret	;@0218B
; BIND_MACRO_PARAMS, FREE_PARAM_TEXTS: each parameter of the expansion (MAC_PARAMS list) given its
; text (MPARAM_TEXT, MPARAM_TEXT_LENGTH): a dummy argument the call's next argument
; (MACRO_CALL_ARGS), a LOCAL name a unique "??nnnn" (four hex digits; LOCAL_NAME_COUNTER counts
; them; with LOCALS on and the name beginning with the local prefix, that prefix instead of "??");
; and those texts freed again.
BIND_MACRO_PARAMS:	mov	es, word ptr ds:[CURRENT_MACRO_BLOCK]	;@0218C
	mov	cx, word ptr es:[MAC_PARAMS]	;@02190
@@1:	jcxz	@@4	;@02195
	mov	es, cx	;@02197
	cmp	byte ptr es:[MPARAM_LOCAL], 0	;@02199
	je	@@5	;@0219F
	mov	ax, 3F3Fh	;@021A1
	test	word ptr ds:[MODE_FLAGS], 8000h	;@021A4
	je	@@3	;@021AA
	push	es	;@021AC
	mov	es, word ptr es:[MPARAM_SYMBOL]	;@021AD
	cmp	byte ptr es:[SYM_NAME_LENGTH], 1	;@021B2
	jbe	@@2	;@021B8
	les	di, dword ptr es:[SYM_NAME]	;@021BA
	mov	cx, word ptr ds:[LOCAL_PREFIX]	;@021BF
	cmp	cx, word ptr es:[di]	;@021C3
	jne	@@2	;@021C6
	mov	ax, cx	;@021C8
@@2:	pop	es	;@021CA
@@3:	mov	di, NAME_BUFFER+400h	;@021CB
	mov	word ptr [di], ax	;@021CE
	add	di, 2	;@021D0
	mov	ax, word ptr ds:[LOCAL_NAME_COUNTER]	;@021D3
	call	PUT_HEX_WORD_3	;@021D6
	inc	word ptr ds:[LOCAL_NAME_COUNTER]	;@021D9
	mov	cx, di	;@021DD
	mov	si, NAME_BUFFER+400h	;@021DF
	sub	cx, si	;@021E2
	jmp	short @@6	;@021E4
@@4:	ret	;@021E6
@@5:	push	es	;@021E7
	call	MACRO_CALL_ARGS	;@021E8
	pop	es	;@021EB
	mov	cx, word ptr ds:[MACRO_ARGS_LENGTH]	;@021EC
	mov	si, NAME_BUFFER+400h	;@021F0
@@6:	mov	word ptr es:[MPARAM_TEXT_LENGTH], cx	;@021F3
	jcxz	@@7	;@021F8
	mov	ax, cx	;@021FA
	push	es	;@021FC
	call	far ptr ALLOC_HANDLE	;@021FD
	inc	cx	;@02202
	shr	cx, 1	;@02203
	rep movsw	;@02205
	pop	es	;@02207
	mov	word ptr es:[MPARAM_TEXT], ax	;@02208
@@7:	mov	cx, word ptr es:[MPARAM_NEXT]	;@0220C
	jmp	@@1	;@02211
FREE_PARAM_TEXTS:	mov	es, word ptr ds:[CURRENT_MACRO_BLOCK]	;@02213
	mov	cx, word ptr es:[MAC_PARAMS]	;@02217
@@1:	jcxz	@@2	;@0221C
	mov	es, cx	;@0221E
	mov	cx, word ptr es:[MPARAM_NEXT]	;@02220
	mov	dx, word ptr es:[MPARAM_TEXT_LENGTH]	;@02225
	and	dx, dx	;@0222A
	je	@@1	;@0222C
	mov	ax, word ptr es:[MPARAM_TEXT]	;@0222E
	call	far ptr FREE_HANDLE	;@02232
	jmp	@@1	;@02237
@@2:	ret	;@02239
; SUBSTITUTE_LINE: every line of the expansion's body (CURRENT_MACRO_BLOCK's MAC_BODY) copied to
; 420Ch with each name that SUBST_FIND_ROUTINE finds replaced by the text SUBST_TEXT_ROUTINE gives
; (& joins a name to its neighbours; in a quoted string only a name after an & is replaced; the
; text after ";;" is left out), and queued as a source line (QUEUE_TEXT_LINE).
SUBSTITUTE_LINE:	mov	es, word ptr ds:[CURRENT_MACRO_BLOCK]	;@0223A
	mov	cx, word ptr es:[MAC_BODY]	;@0223E
@@1:	jcxz	@@3	;@02243
	mov	es, cx	;@02245
	mov	cl, byte ptr es:[MBODY_COUNT]	;@02247
	xor	ch, ch	;@0224C
	mov	di, 4	;@0224E
@@2:	push	cx	;@02251
	push	di	;@02252
	push	es	;@02253
	mov	ax, word ptr es:[di]	;@02254
	call	far ptr HANDLE_ADDRESS	;@02257
	push	es	;@0225C
	pop	ds	;@0225D
	mov	si, di	;@0225E
	push	ss	;@02260
	pop	es	;@02261
	mov	di, NAME_BUFFER+400h	;@02262
	call	@@4	;@02265
	push	ss	;@02268
	pop	ds	;@02269
	mov	bx, NAME_BUFFER+400h	;@0226A
	call	far ptr QUEUE_TEXT_LINE	;@0226D
	pop	es	;@02272
	pop	di	;@02273
	pop	cx	;@02274
	add	di, 3	;@02275
	loop	@@2	;@02278
	mov	cx, word ptr es:[MBODY_NEXT]	;@0227A
	jmp	@@1	;@0227F
@@3:	ret	;@02281
@@4:	mov	bx, CHAR_CLASSES	;@02282
@@5:	lodsb	;@02285
@@6:	stosb	;@02286
	xlat	byte ptr ss:[bx]	;@02287
	test	al, 2	;@02289
	jne	@@5	;@0228B
	dec	di	;@0228D
	test	al, 80h	;@0228E
	jne	@@12	;@02290
	test	al, 40h	;@02292
	jne	@@15	;@02294
	test	al, 10h	;@02296
	jne	@@9	;@02298
	test	al, 4	;@0229A
	jne	@@11	;@0229C
	test	al, 1	;@0229E
	jne	@@18	;@022A0
@@7:	inc	di	;@022A2
	jmp	@@5	;@022A3
@@8:	lodsb	;@022A5
	cmp	al, 26h	;@022A6
	jne	@@6	;@022A8
	stosb	;@022AA
	jmp	@@8	;@022AB
@@9:	dec	si	;@022AD
@@10:	lodsb	;@022AE
	cmp	al, 26h	;@022AF
	je	@@6	;@022B1
	stosb	;@022B3
	xlat	byte ptr ss:[bx]	;@022B4
	test	al, 90h	;@022B6
	jne	@@10	;@022B8
	dec	si	;@022BA
	dec	di	;@022BB
	jmp	@@5	;@022BC
@@11:	test	word ptr ss:[MODE_FLAGS], 1000h	;@022BE
	jne	@@7	;@022C5
@@12:	cmp	byte ptr [si-1], 26h	;@022C7
	je	@@8	;@022CB
	dec	si	;@022CD
	push	di	;@022CE
	call	@@24	;@022CF
	pop	ax	;@022D2
	jcxz	@@5	;@022D3
	mov	di, ax	;@022D5
	call	@@27	;@022D7
	jmp	@@5	;@022DA
@@13:	mov	al, 0Dh	;@022DC
@@14:	stosb	;@022DE
	ret	;@022DF
@@15:	dec	si	;@022E0
	lodsb	;@022E1
	stosb	;@022E2
	mov	ah, al	;@022E3
@@16:	lodsb	;@022E5
	cmp	al, 0Dh	;@022E6
	je	@@14	;@022E8
	stosb	;@022EA
	cmp	al, 26h	;@022EB
	je	@@17	;@022ED
	cmp	al, ah	;@022EF
	jne	@@16	;@022F1
	lodsb	;@022F3
	cmp	al, ah	;@022F4
	jne	@@6	;@022F6
	stosb	;@022F8
	jmp	@@16	;@022F9
@@17:	push	ax	;@022FB
	call	@@21	;@022FC
	pop	ax	;@022FF
	jmp	@@16	;@02300
@@18:	dec	si	;@02302
	lodsb	;@02303
	cmp	al, 0Dh	;@02304
	je	@@14	;@02306
	stosb	;@02308
	lodsb	;@02309
	cmp	al, 3Bh	;@0230A
	je	@@13	;@0230C
	test	word ptr ss:[MODE_FLAGS], 1000h	;@0230E
	jne	@@19	;@02315
	jmp	@@6	;@02317
@@19:	stosb	;@0231A
@@20:	lodsb	;@0231B
	cmp	al, 0Dh	;@0231C
	je	@@14	;@0231E
	stosb	;@02320
	cmp	al, 26h	;@02321
	jne	@@20	;@02323
	call	@@21	;@02325
	jmp	@@20	;@02328
@@21:	mov	al, byte ptr [si]	;@0232A
	xlat	byte ptr ss:[bx]	;@0232C
	test	al, 80h	;@0232E
	je	@@23	;@02330
	push	di	;@02332
	call	@@24	;@02333
	pop	dx	;@02336
	jcxz	@@23	;@02337
	mov	di, dx	;@02339
	cmp	di, NAME_BUFFER+400h	;@0233B
	je	@@22	;@0233F
	cmp	byte ptr es:[di-1], 26h	;@02341
	jne	@@22	;@02346
	dec	di	;@02348
@@22:	call	@@27	;@02349
	cmp	byte ptr [si], 26h	;@0234C
	jne	@@23	;@0234F
	inc	si	;@02351
@@23:	ret	;@02352
@@24:	mov	bp, di	;@02353
	lodsb	;@02355
	stosb	;@02356
@@25:	lodsb	;@02357
	cmp	al, 26h	;@02358
	je	@@26	;@0235A
	stosb	;@0235C
	xlat	byte ptr ss:[bx]	;@0235D
	test	al, 90h	;@0235F
	jne	@@25	;@02361
	dec	di	;@02363
@@26:	dec	si	;@02364
	push	ds	;@02365
	push	si	;@02366
	push	es	;@02367
	push	di	;@02368
	mov	cx, di	;@02369
	mov	si, bp	;@0236B
	sub	cx, si	;@0236D
	push	ss	;@0236F
	pop	ds	;@02370
	call	word ptr ds:[SUBST_FIND_ROUTINE]	;@02371
	pop	di	;@02375
	pop	es	;@02376
	pop	si	;@02377
	pop	ds	;@02378
	ret	;@02379
@@27:	push	ds	;@0237A
	push	si	;@0237B
	push	es	;@0237C
	push	di	;@0237D
	push	ss	;@0237E
	pop	ds	;@0237F
	mov	es, cx	;@02380
	call	word ptr ds:[SUBST_TEXT_ROUTINE]	;@02382
	push	es	;@02386
	pop	ds	;@02387
	mov	si, di	;@02388
	pop	di	;@0238A
	pop	es	;@0238B
	shr	cx, 1	;@0238C
	rep movsw	;@0238E
	rcl	cx, 1	;@02390
	rep movsb	;@02392
	pop	si	;@02394
	pop	ds	;@02395
	ret	;@02396
; MACRO_ARG_FIND: MACRO_CALL_START's SUBST_FIND_ROUTINE: the dummy argument search.
MACRO_ARG_FIND	equ	$	; equ $, not a label, to keep the @@ scope
	mov	es, word ptr ds:[CURRENT_MACRO_BLOCK]	;@02397
	mov	dx, cx	;@0239B
	mov	cx, word ptr es:[MAC_PARAMS]	;@0239D
; SUBST_NEXT_ARG, SUBST_SKIP_ARG, SUBST_COMPARE, SUBST_DONE: the rest of SUBSTITUTE_LINE's dummy
; argument search (SUBST_FIND_ROUTINE MACRO_ARG_FIND, which starts just above): the parameters of
; CURRENT_MACRO_BLOCK (MAC_PARAMS) searched for the name at SI, CX long: the same length, then the
; text compared (exactly with OPTION_FLAGS bit 1, else upper-cased); CX = the parameter's block, 0
; when none. After SUBST_DONE follow the other substitution routines: PCT_SYMBOL_FIND (EXPAND_PCT_LINE's
; search: CX = the name's symbol when it is a text macro, else 0, an undefined one marked
; UNDEF_FLAGS 2), MACRO_ARG_TEXT (a parameter's text, MPARAM_TEXT and MPARAM_TEXT_LENGTH) and PCT_SYMBOL_TEXT (a text
; macro's text, CX 0 when undefined).
SUBST_NEXT_ARG:	jcxz	SUBST_DONE	;@023A2
	mov	es, cx	;@023A4
	push	word ptr es:[MPARAM_NEXT]	;@023A6
	mov	es, word ptr es:[MPARAM_SYMBOL]	;@023AB
	cmp	dl, byte ptr es:[SYM_NAME_LENGTH]	;@023B0
	je	SUBST_COMPARE	;@023B5
SUBST_SKIP_ARG:	pop	cx	;@023B7
	jmp	SUBST_NEXT_ARG	;@023B8
SUBST_COMPARE:	push	cx	;@023BA
	mov	cx, dx	;@023BB
	les	di, dword ptr es:[SYM_NAME]	;@023BD
	push	si	;@023C2
	test	word ptr ds:[OPTION_FLAGS], 2	;@023C3
	je	@@1	;@023C9
	repe cmpsb	;@023CB
	jmp	short @@2	;@023CD
@@1:	lodsb	;@023CF
	mov	ah, al	;@023D0
	xlat	;@023D2
	and	al, 20h	;@023D3
	sub	ah, al	;@023D5
	mov	al, byte ptr es:[di]	;@023D7
	inc	di	;@023DA
	cmp	ah, al	;@023DB
	loope	@@1	;@023DD
@@2:	pop	si	;@023DF
	pop	cx	;@023E0
	jne	SUBST_SKIP_ARG	;@023E1
	pop	ax	;@023E3
SUBST_DONE:	ret	;@023E4
; PCT_SYMBOL_FIND: EXPAND_PCT_LINE's SUBST_FIND_ROUTINE: CX = the name's symbol when it is a text
; macro, else 0.
PCT_SYMBOL_FIND	equ	$	; equ $, not a label, to keep the @@ scope
	mov	bx, si	;@023E5
	call	FIND_OR_ADD_SYMBOL	;@023E7
	mov	bx, CHAR_CLASSES	;@023EA
	mov	es, dx	;@023ED
	xor	cx, cx	;@023EF
	mov	al, byte ptr es:[SYM_KIND]	;@023F1
	and	al, 3Fh	;@023F5
	jne	@@2	;@023F7
	or	byte ptr es:[UNDEF_FLAGS], 2	;@023F9
	ret	;@023FF
@@2:	cmp	al, 1	;@02400
	je	@@1	;@02402
	ret	;@02404
@@1:	mov	cx, dx	;@02405
	ret	;@02407
; MACRO_ARG_TEXT: MACRO_CALL_START's SUBST_TEXT_ROUTINE: a parameter's text.
MACRO_ARG_TEXT	equ	$	; equ $, not a label, to keep the @@ scope
	mov	ax, word ptr es:[MPARAM_TEXT]	;@02408
	mov	cx, word ptr es:[MPARAM_TEXT_LENGTH]	;@0240C
	call	far ptr HANDLE_ADDRESS	;@02411
	ret	;@02416
; PCT_SYMBOL_TEXT: EXPAND_PCT_LINE's SUBST_TEXT_ROUTINE: a text macro's text.
PCT_SYMBOL_TEXT	equ	$	; equ $, not a label, to keep the @@ scope
	push	bx	;@02417
	call	SYMBOL_DATA	;@02418
	pop	bx	;@0241B
	mov	es, ax	;@0241C
	test	byte ptr es:[DATA_FLAGS], 1	;@0241E
	je	@@3	;@02424
	mov	ax, word ptr es:[TEXT_HANDLE]	;@02426
	mov	cx, word ptr es:[TEXT_LENGTH]	;@0242A
	call	far ptr HANDLE_ADDRESS	;@0242F
	ret	;@02434
@@3:	xor	cx, cx	;@02435
	ret	;@02437
; PUT_HEX_WORD_3: AX in four hex digits (another copy).
PUT_HEX_WORD_3:	push	ax	;@02438
	mov	al, ah	;@02439
	call	@@1	;@0243B
	pop	ax	;@0243E
@@1:	mov	ah, al	;@0243F
	mov	cl, 4	;@02441
	shr	al, cl	;@02443
	call	@@2	;@02445
	mov	al, ah	;@02448
	and	al, 0Fh	;@0244A
@@2:	cmp	al, 0Ah	;@0244C
	jae	@@3	;@0244E
	add	al, 30h	;@02450
	mov	byte ptr [di], al	;@02452
	inc	di	;@02454
	ret	;@02455
@@3:	add	al, 37h	;@02456
	mov	byte ptr [di], al	;@02458
	inc	di	;@0245A
	ret	;@0245B
; MACRO_ARGUMENT: one actual argument of a macro call (<...> nesting, quotes, %expr).
MACRO_ARGUMENT:	call	@@7	;@0245C
	mov	al, byte ptr [si]	;@0245F
	cmp	al, 3Ch	;@02461
	jne	@@1	;@02463
	inc	si	;@02465
	call	@@2	;@02466
	mov	al, byte ptr [si]	;@02469
	cmp	al, 3Eh	;@0246B
	jne	MACRO_ARGUMENT	;@0246D
	inc	si	;@0246F
	jmp	MACRO_ARGUMENT	;@02470
@@1:	ret	;@02472
@@2:	mov	al, byte ptr [si]	;@02473
	cmp	al, 3Ch	;@02475
	je	@@5	;@02477
	call	@@7	;@02479
@@3:	mov	al, byte ptr [si]	;@0247C
	cmp	al, 0Dh	;@0247E
	je	@@6	;@02480
	cmp	al, 3Eh	;@02482
	je	@@6	;@02484
	cmp	al, 21h	;@02486
	jb	@@4	;@02488
	cmp	al, 2Ch	;@0248A
	je	@@4	;@0248C
	cmp	al, 3Bh	;@0248E
	jne	@@2	;@02490
@@4:	inc	si	;@02492
	mov	byte ptr [di], al	;@02493
	inc	di	;@02495
	jmp	@@3	;@02496
@@5:	mov	byte ptr [di], al	;@02498
	inc	si	;@0249A
	inc	di	;@0249B
	call	@@2	;@0249C
	mov	al, byte ptr [si]	;@0249F
	cmp	al, 3Eh	;@024A1
	jne	@@2	;@024A3
	mov	byte ptr [di], al	;@024A5
	inc	di	;@024A7
	inc	si	;@024A8
	jmp	@@2	;@024A9
@@6:	ret	;@024AB
@@7:	mov	al, byte ptr [si]	;@024AC
	cmp	al, 22h	;@024AE
	je	@@9	;@024B0
	cmp	al, 27h	;@024B2
	je	@@9	;@024B4
	cmp	al, 25h	;@024B6
	je	@@12	;@024B8
	cmp	al, 21h	;@024BA
	je	@@11	;@024BC
	cmp	al, 3Bh	;@024BE
	je	@@8	;@024C0
	cmp	al, 2Ch	;@024C2
	je	@@8	;@024C4
	cmp	al, 21h	;@024C6
	cmc	;@024C8
	jae	@@8	;@024C9
	cmp	al, 3Ch	;@024CB
	je	@@8	;@024CD
	cmp	al, 3Eh	;@024CF
	je	@@8	;@024D1
	mov	byte ptr [di], al	;@024D3
	inc	di	;@024D5
	inc	si	;@024D6
	jmp	@@7	;@024D7
@@8:	ret	;@024D9
@@9:	mov	ah, al	;@024DA
	mov	byte ptr [di], al	;@024DC
	inc	di	;@024DE
	inc	si	;@024DF
@@10:	mov	al, byte ptr [si]	;@024E0
	cmp	al, 0Dh	;@024E2
	je	@@8	;@024E4
	inc	si	;@024E6
	mov	byte ptr [di], al	;@024E7
	inc	di	;@024E9
	cmp	al, ah	;@024EA
	jne	@@10	;@024EC
	mov	al, byte ptr [si]	;@024EE
	cmp	al, ah	;@024F0
	jne	@@7	;@024F2
	inc	si	;@024F4
	mov	byte ptr [di], al	;@024F5
	inc	di	;@024F7
	jmp	@@10	;@024F8
@@11:	inc	si	;@024FA
	mov	al, byte ptr [si]	;@024FB
	cmp	al, 0Dh	;@024FD
	je	@@8	;@024FF
	mov	byte ptr [di], al	;@02501
	inc	si	;@02503
	inc	di	;@02504
	jmp	@@7	;@02505
@@12:	xor	ax, ax	;@02507
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al	;@02509
	mov	word ptr ds:[TOKENS_END], ax	;@0250C
	inc	si	;@0250F
	mov	word ptr ds:[LINE_SCAN_POS], si	;@02510
	mov	si, ax	;@02514
	call	PERCENT_ARGUMENT	;@02516
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@02519
	ret	;@0251D
; PERCENT_ARGUMENT: the text of a %expr argument (after the %, from LINE_SCAN_POS) written at DI,
; DI moved past it: a text macro's name gives its text (leading blanks dropped when MODE_FLAGS
; 4000h is set); anything else is evaluated as an expression (PARSE_OPERAND, OPERAND_VALUE) and
; its value written as a number in the current radix (no leading zeros; a 0 before a first digit
; that is a letter); then LINE_SCAN_POS is moved on to the next blank, comma, ";" or the line's
; end (formerly MACRO_TEXT_ARGUMENT).
PERCENT_ARGUMENT:	push	es	;@0251E
	push	bx	;@0251F
	push	di	;@02520
	call	NEXT_TOKEN_RAW	;@02521
	jne	@@5	;@02524
	and	dh, dh	;@02526
	je	@@4	;@02528
	mov	es, dx	;@0252A
	mov	al, byte ptr es:[SYM_KIND]	;@0252C
	and	al, 3Fh	;@02530
	cmp	al, 1	;@02532
	jne	@@4	;@02534
	add	si, 2	;@02536
	call	SYMBOL_DATA	;@02539
	mov	es, ax	;@0253C
	mov	ax, word ptr es:[TEXT_HANDLE]	;@0253E
	mov	cx, word ptr es:[TEXT_LENGTH]	;@02542
	call	far ptr HANDLE_ADDRESS	;@02547
	jcxz	@@7	;@0254C
	test	word ptr ds:[MODE_FLAGS], 4000h	;@0254E
	je	@@2	;@02554
@@1:	mov	al, byte ptr es:[di]	;@02556
	cmp	al, 20h	;@02559
	ja	@@2	;@0255B
	inc	di	;@0255D
	loop	@@1	;@0255E
	jmp	short @@7	;@02560
@@2:	pop	bx	;@02562
@@3:	mov	al, byte ptr es:[di]	;@02563
	inc	di	;@02566
	mov	byte ptr [bx], al	;@02567
	inc	bx	;@02569
	loop	@@3	;@0256A
	push	bx	;@0256C
	jmp	short @@7	;@0256D
@@4:	call	PARSE_OPERAND	;@0256F
	je	@@6	;@02572
@@5:	call	NEW_OPERAND	;@02574
@@6:	call	OPERAND_VALUE	;@02577
	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0	;@0257A
	pop	di	;@0257F
	call	@@10	;@02580
	push	di	;@02583
@@7:	call	NEXT_TOKEN	;@02584
	pop	di	;@02587
	pop	bx	;@02588
	pop	es	;@02589
	push	si	;@0258A
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@0258B
	cmp	al, 21h	;@0258F
	jb	@@9	;@02591
	dec	si	;@02593
@@8:	mov	al, byte ptr [si]	;@02594
	cmp	al, 21h	;@02596
	jb	@@9	;@02598
	cmp	al, 2Ch	;@0259A
	je	@@9	;@0259C
	cmp	al, 3Bh	;@0259E
	je	@@9	;@025A0
	inc	si	;@025A2
	jmp	@@8	;@025A3
@@9:	mov	word ptr ds:[LINE_SCAN_POS], si	;@025A5
	pop	si	;@025A9
	ret	;@025AA
@@10:	mov	bl, byte ptr ds:[RADIX_AND_STACK_FLAGS]	;@025AB
	and	bl, 0Fh	;@025AF
	je	@@13	;@025B2
	inc	bl	;@025B4
	cmp	bl, 2	;@025B6
	je	@@11	;@025B9
	cmp	bl, 8	;@025BB
	je	@@12	;@025BE
	cmp	bl, 0Ah	;@025C0
	je	@@13	;@025C3
	mov	bx, POWERS_OF_16	;@025C5
	jmp	short @@14	;@025C8
@@11:	mov	bx, offset GLOBAL_WAS_USED	;@025CA
	jmp	short @@14	;@025CD
@@12:	mov	bx, POWERS_OF_16+20h	;@025CF
	jmp	short @@14	;@025D2
@@13:	mov	bx, POWERS_OF_TEN	;@025D4
@@14:	xor	dl, dl	;@025D7
@@15:	call	@@16	;@025D9
	add	bx, 4	;@025DC
	cmp	word ptr [bx], 1	;@025DF
	jne	@@15	;@025E2
	cmp	word ptr [bx+2], 0	;@025E4
	jne	@@15	;@025E8
	mov	dh, al	;@025EA
	jmp	short @@18	;@025EC
@@16:	mov	dh, 0FFh	;@025EE
@@17:	inc	dh	;@025F0
	sub	ax, word ptr [bx]	;@025F2
	sbb	cx, word ptr [bx+2]	;@025F4
	jae	@@17	;@025F7
	add	ax, word ptr [bx]	;@025F9
	adc	cx, word ptr [bx+2]	;@025FB
	cmp	dl, dh	;@025FE
	jne	@@18	;@02600
	ret	;@02602
@@18:	cmp	dh, 0Ah	;@02603
	jae	@@19	;@02606
	mov	dl, 0FFh	;@02608
	add	dh, 30h	;@0260A
	mov	byte ptr [di], dh	;@0260D
	inc	di	;@0260F
	ret	;@02610
@@19:	and	dl, dl	;@02611
	jne	@@20	;@02613
	mov	byte ptr [di], 30h	;@02615
	inc	di	;@02618
@@20:	mov	dl, 0FFh	;@02619
	add	dh, 37h	;@0261B
	mov	byte ptr [di], dh	;@0261E
	inc	di	;@02620
	ret	;@02621
; SET_SOURCE_LINE: copy the line at ES:DI (to its carriage return) into the line buffer.
SET_SOURCE_LINE:	mov	si, LINE_BUFFER	;@02622
@@1:	mov	al, byte ptr es:[di]	;@02625
	mov	byte ptr [si], al	;@02628
	inc	si	;@0262A
	inc	di	;@0262B
	cmp	al, 0Dh	;@0262C
	jne	@@1	;@0262E
	mov	si, LINE_BUFFER	;@02630
	mov	word ptr ds:[LINE_SCAN_POS], si	;@02633
	xor	ax, ax	;@02637
	mov	word ptr ds:[TOKENS_END], ax	;@02639
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al	;@0263C
	ret	;@0263F
; READ_SOURCE_LINE: the next source line into the line buffer at 3A0Ah, and start tokenizing it.
READ_SOURCE_LINE:	mov	di, LINE_BUFFER	;@02640
	mov	cx, 400h	;@02643
	call	far ptr FAR_READ_SOURCE_LINE	;@02646
	mov	si, LINE_BUFFER	;@0264B
	mov	word ptr ds:[LINE_SCAN_POS], si	;@0264E
	xor	ax, ax	;@02652
	mov	word ptr ds:[TOKENS_END], ax	;@02654
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al	;@02657
	ret	;@0265A
	db	90h	; a NOP to an even address (inferred: EVEN in Borland's source; here EVEN gives the same byte but warns, the segment being byte-aligned)	;@0265B
; SKIP_REST_OF_LINE: pass over the rest of the line, unless it is all tokenized
; (LINE_FULLY_TOKENIZED): from LINE_SCAN_POS to its carriage return or ";", quoted strings skipped
; whole and a "\" joining the next line (CONTINUE_LINE); no tokens are made and LINE_SCAN_POS is
; left as it is (formerly TOKENIZE_REST).
SKIP_REST_OF_LINE:	cmp	byte ptr ds:[LINE_FULLY_TOKENIZED], 0	;@0265C
	je	@@1	;@02661
	ret	;@02663
@@1:	push	si	;@02664
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@02665
@@2:	mov	bx, CHAR_CLASSES	;@02669
@@3:	lodsb	;@0266C
	xlat	;@0266D
	test	al, 1	;@0266E
	jne	@@6	;@02670
	test	al, 40h	;@02672
	jne	@@4	;@02674
	and	al, al	;@02676
	jne	@@3	;@02678
	dec	si	;@0267A
	push	si	;@0267B
	call	CONTINUE_LINE	;@0267C
	pop	si	;@0267F
	jmp	@@2	;@02680
@@4:	mov	ah, byte ptr [si-1]	;@02682
@@5:	lodsb	;@02685
	cmp	al, ah	;@02686
	je	@@7	;@02688
	cmp	al, 0Dh	;@0268A
	jne	@@5	;@0268C
@@6:	pop	si	;@0268E
	ret	;@0268F
@@7:	cmp	byte ptr [si], ah	;@02690
	jne	@@3	;@02692
	inc	si	;@02694
	jmp	@@5	;@02695
; CONTINUE_LINE: a "\" at a line's end (in MASM mode): the next line is read onto this one.
CONTINUE_LINE:	mov	di, si	;@02697
	push	ss	;@02699
	pop	es	;@0269A
	mov	al, 20h	;@0269B
	stosb	;@0269D
	mov	cx, LINE_SCAN_POS	;@0269E
	sub	cx, di	;@026A1
	push	di	;@026A3
	call	far ptr FAR_READ_CURRENT_LINE	;@026A4
	pop	bx	;@026A9
	test	byte ptr ds:[PASS_FLAGS], 1	;@026AA
	jne	@@1	;@026AF
	ret	;@026B1
@@1:	call	far ptr LIST_TEXT	;@026B2
	ret	;@026B7
; NEXT_TOKEN: the token at SI of the line's tokens (TOKEN_TABLE at 460Eh, up to TOKENS_END); when
; they are used up and the line is not all tokenized (LINE_FULLY_TOKENIZED) the lexer (LEX_NEXT)
; makes the next one from LINE_SCAN_POS. Zero flag clear at the end of the line, else set with the
; token in AX: for a symbol (DX) its SYM_TOKEN and BL 0; a text macro or alias is expanded
; (TOKEN_TEXT_MACRO, TOKEN_ALIAS) unless LEXER_FLAGS bit 1 (2) is set.
NEXT_TOKEN:	cmp	si, word ptr ds:[TOKENS_END]	;@026B8
	jae	@@6	;@026BC
	mov	dx, word ptr [si+TOKEN_TABLE]	;@026BE
	and	dh, dh	;@026C2
	je	@@2	;@026C4
	mov	ds, dx	;@026C6
	mov	al, byte ptr ds:[SYM_KIND]	;@026C8
	and	al, 3Fh	;@026CB
	cmp	al, 1	;@026CD
	je	@@4	;@026CF
	cmp	al, 0Eh	;@026D1
	je	@@5	;@026D3
@@1:	mov	ax, word ptr ds:[SYM_TOKEN]	;@026D5
	push	ss	;@026D8
	pop	ds	;@026D9
	xor	bl, bl	;@026DA
	ret	;@026DC
@@2:	mov	ax, dx	;@026DD
@@3:	ret	;@026DF
@@4:	test	byte ptr ss:[LEXER_FLAGS], 2	;@026E0
	jne	@@1	;@026E6
	push	es	;@026E8
	mov	es, dx	;@026E9
	push	ss	;@026EB
	pop	ds	;@026EC
	jmp	TOKEN_TEXT_MACRO	;@026ED
@@5:	test	byte ptr ss:[LEXER_FLAGS], 2	;@026F0
	jne	@@1	;@026F6
	push	es	;@026F8
	mov	es, dx	;@026F9
	push	ss	;@026FB
	pop	ds	;@026FC
	jmp	TOKEN_ALIAS	;@026FD
@@6:	cmp	byte ptr ds:[LINE_FULLY_TOKENIZED], 0	;@02700
	jne	@@3	;@02705
	mov	di, si	;@02707
	mov	si, word ptr ds:[LINE_SCAN_POS]	;@02709
; LEX_NEXT: the lexer: the next character of the line (SI) picks its handler from the table at
; 842h, one word per character (blanks and controls come back here).
LEX_NEXT:	lodsb	;@0270D
	xor	ah, ah	;@0270E
	mov	bx, ax	;@02710
	shl	bx, 1	;@02712
	jmp	word ptr [bx+LEX_CHAR_HANDLERS]	;@02714
; LEX_END_OF_LINE: a carriage return or ";" ends the line's tokens.
LEX_END_OF_LINE:	dec	si	;@02718
	mov	word ptr ds:[LINE_SCAN_POS], si	;@02719
	mov	si, di	;@0271D
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0FFh	;@0271F
	and	al, al	;@02724
	ret	;@02726
	db	90h	; a NOP to an even address (inferred: EVEN in Borland's source; here EVEN gives the same byte but warns, the segment being byte-aligned)	;@02727
; LEX_PUNCTUATION: a punctuation character is a token by itself (stored at 460Eh on).
LEX_PUNCTUATION:	mov	dx, ax	;@02728
	mov	word ptr ds:[LINE_SCAN_POS], si	;@0272A
	mov	si, di	;@0272E
	mov	word ptr [si+TOKEN_TABLE], ax	;@02730
	add	word ptr ds:[TOKENS_END], 2	;@02734
	xor	bl, bl	;@02739
	ret	;@0273B
; LEX_BACKSLASH: a "\" is a punctuation token (LEX_PUNCTUATION) when LEXER_FLAGS bit 3 (8) is set,
; which STORE_TEXT_MACRO does while it tokenizes a text macro's text (LEXER_FLAGS 0Ah at 017ADh)
; and NEXT_TOKEN_RAW_8 does for one token (01D75h; called by DIR_PCT and the macro body readers in
; M6); otherwise it continues the line (CONTINUE_LINE reads the next line onto this one) and
; lexing goes on at LEX_NEXT.
LEX_BACKSLASH:	test	byte ptr ds:[LEXER_FLAGS], 8	;@0273C
	jne	LEX_PUNCTUATION	;@02741
	dec	si	;@02743
	push	si	;@02744
	push	di	;@02745
	push	es	;@02746
	call	CONTINUE_LINE	;@02747
	pop	es	;@0274A
	pop	di	;@0274B
	pop	si	;@0274C
	jmp	LEX_NEXT	;@0274D
; LEX_DOT: a ".". In Ideal mode (MODE_FLAGS 1000h), or when no name character or digit follows,
; the one-character name "." (looked up through LEX_NAME_END). Followed by a digit with reals
; allowed (LEXER_FLAGS 4), a real number 0.ddd (LEX_FRACTION). Otherwise ".name" is lexed as one
; name (LEX_NAME), kept when LEXER_FLAGS bit 0 is set (NEXT_TOKEN_RAW) or the name or its
; SYM_TOKEN symbol is defined (kind not 0) or the name is declared GLOBAL (UNDEF_FLAGS 40h); else
; its token is taken back and "." is lexed alone, the name after it coming as the next token.
LEX_DOT:	dec	si	;@0274F
	push	es	;@02750
	mov	bx, CHAR_CLASSES	;@02751
	test	word ptr ds:[MODE_FLAGS], 1000h	;@02754
	jne	@@2	;@0275A
	mov	al, byte ptr [si+1]	;@0275C
	xlat	;@0275F
	test	al, 90h	;@02760
	je	@@2	;@02762
	test	al, 10h	;@02764
	je	@@1	;@02766
	test	byte ptr ds:[LEXER_FLAGS], 4	;@02768
	je	@@1	;@0276D
	push	ss	;@0276F
	pop	es	;@02770
	mov	di, NAME_BUFFER	;@02771
	mov	cl, 5	;@02774
	mov	ax, 30h	;@02776
	stosb	;@02779
	mov	bp, ax	;@0277A
	mov	al, 2Eh	;@0277C
	jmp	LEX_FRACTION	;@0277E
@@1:	push	si	;@02781
	lodsb	;@02782
	call	LEX_NAME	;@02783
	pop	di	;@02786
	test	byte ptr ds:[LEXER_FLAGS], 1	;@02787
	jne	@@3	;@0278C
	mov	es, dx	;@0278E
	test	byte ptr es:[SYM_KIND], 3Fh	;@02790
	jne	@@3	;@02796
	test	byte ptr es:[UNDEF_FLAGS], 40h	;@02798
	jne	@@3	;@0279E
	mov	es, ax	;@027A0
	test	byte ptr es:[SYM_KIND], 3Fh	;@027A2
	jne	@@3	;@027A8
	mov	si, di	;@027AA
	mov	word ptr ds:[LINE_SCAN_POS], si	;@027AC
	sub	word ptr ds:[TOKENS_END], 2	;@027B0
@@2:	inc	si	;@027B5
	mov	di, NAME_BUFFER	;@027B6
	push	ss	;@027B9
	pop	es	;@027BA
	mov	ax, 2Eh	;@027BB
	stosb	;@027BE
	mov	bp, ax	;@027BF
	jmp	LEX_NAME_END	;@027C1
@@3:	pop	es	;@027C4
	xor	bl, bl	;@027C5
	ret	;@027C7
; LEX_STRING: a quoted string, to 3E0Ch, hashed as it is copied.
LEX_STRING:	push	es	;@027C8
	push	ss	;@027C9
	pop	es	;@027CA
	mov	di, NAME_BUFFER	;@027CB
	xor	bp, bp	;@027CE
	stosb	;@027D0
	mov	cl, 5	;@027D1
	mov	ch, al	;@027D3
@@1:	lodsb	;@027D5
	cmp	al, 0Dh	;@027D6
	je	@@2	;@027D8
	stosb	;@027DA
	cbw	;@027DB
	rol	bp, cl	;@027DC
	xor	bp, ax	;@027DE
	cmp	al, ch	;@027E0
	jne	@@1	;@027E2
	lodsb	;@027E4
	cmp	al, ch	;@027E5
	jne	@@2	;@027E7
	stosb	;@027E9
	jmp	@@1	;@027EA
@@2:	dec	si	;@027EC
	jmp	short LEX_LOOKUP	;@027ED
; LEX_NUMBER: a number (with a fraction or exponent, a real), to 3E0Ch.
LEX_NUMBER:	push	es	;@027EF
	push	ss	;@027F0
	pop	es	;@027F1
	mov	bx, CHAR_CLASSES	;@027F2
	mov	di, NAME_BUFFER	;@027F5
	xor	bp, bp	;@027F8
	mov	cl, 5	;@027FA
	call	LEX_DIGITS	;@027FC
	cmp	al, 2Eh	;@027FF
	je	LEX_FRACTION	;@02801
	test	byte ptr ds:[LEXER_FLAGS], 4	;@02803
	je	@@1	;@02808
	cmp	al, 45h	;@0280A
	je	@@2	;@0280C
	cmp	al, 65h	;@0280E
	je	@@2	;@02810
@@1:	call	LEX_NAME_CHARS	;@02812
	jmp	short LEX_LOOKUP	;@02815
@@2:	mov	al, 2Eh	;@02817
	stosb	;@02819
	rol	bp, cl	;@0281A
	add	bp, 2Eh	;@0281C
	call	LEX_EXPONENT	;@0281F
@@3:	lodsb	;@02822
	xlat	;@02823
	test	al, 2	;@02824
	jne	@@3	;@02826
	dec	si	;@02828
	test	al, 1	;@02829
	jne	LEX_LOOKUP	;@0282B
	cmp	byte ptr [si], 2Ch	;@0282D
	je	LEX_LOOKUP	;@02830
	and	byte ptr ds:[LEXER_FLAGS], 0FBh	;@02832
	mov	si, word ptr ds:[TOKENS_END]	;@02837
	pop	es	;@0283B
	jmp	NEXT_TOKEN	;@0283C
; LEX_FRACTION: the digits after a number's ".", then its exponent.
LEX_FRACTION:	inc	si	;@0283F
	call	LEX_DIGITS	;@02840
	call	LEX_EXPONENT	;@02843
; LEX_LOOKUP: the number or quoted string at 3E0Ch (up to DI, cut at 255 bytes; its hash in BP)
; looked up in the symbol hash table; when it is not there, a new symbol of kind 0Bh is made for
; it (fatal error 0Bh when the table is full); on to HASH_TOKEN_DONE with DX the symbol.
LEX_LOOKUP:	mov	word ptr ds:[LINE_SCAN_POS], si	;@02846
	cmp	di, NAME_BUFFER+0FFh	;@0284A
	jae	@@3	;@0284E
@@1:	mov	si, NAME_BUFFER	;@02850
	shl	bp, 1	;@02853
@@2:	mov	es, word ptr ds:[HASH_TABLE_SEG]	;@02855
	and	bp, word ptr ds:[HASH_SLOT_MASK]	;@02859
	mov	cx, word ptr es:[bp]	;@0285D
	jcxz	@@6	;@02861
	push	cx	;@02863
	mov	es, cx	;@02864
	mov	cx, di	;@02866
	sub	cx, si	;@02868
	cmp	cl, byte ptr es:[SYM_NAME_LENGTH]	;@0286A
	jne	@@5	;@0286F
	cmp	word ptr es:[SYM_SCOPE], 0	;@02871
	jne	@@5	;@02877
	mov	ax, si	;@02879
	mov	bx, di	;@0287B
	les	di, dword ptr es:[SYM_NAME]	;@0287D
	push	cx	;@02882
	shr	cx, 1	;@02883
	repe cmpsw	;@02885
	pop	cx	;@02887
	jne	@@4	;@02888
	and	cx, 1	;@0288A
	repe cmpsb	;@0288D
	jne	@@4	;@0288F
	pop	ax	;@02891
	mov	dx, ax	;@02892
	jmp	HASH_TOKEN_DONE	;@02894
@@3:	mov	di, NAME_BUFFER+0FFh	;@02897
	jmp	@@1	;@0289A
@@4:	mov	si, ax	;@0289C
	mov	di, bx	;@0289E
@@5:	pop	cx	;@028A0
	add	bp, 16h	;@028A1
	jmp	@@2	;@028A4
@@6:	cmp	word ptr ds:[SYMBOL_POOL_LEFT], 0	;@028A6
	jne	@@7	;@028AB
	mov	ax, 2	;@028AD
	mov	cx, 200h	;@028B0
	call	far ptr ALLOC_BLOCK	;@028B3
	mov	word ptr ds:[SYMBOL_POOL_LEFT], cx	;@028B8
	mov	word ptr ds:[SYMBOL_POOL_NEXT], ax	;@028BC
@@7:	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]	;@028BF
	add	word ptr ds:[SYMBOL_POOL_NEXT], 2	;@028C2
	sub	word ptr ds:[SYMBOL_POOL_LEFT], 2	;@028C7
	mov	word ptr es:[bp], ax	;@028CC
	mov	es, ax	;@028D0
	push	es	;@028D2
	xor	ax, ax	;@028D3
	mov	byte ptr es:[SYM_KIND], 0Bh	;@028D5
	mov	word ptr es:[SYM_SCOPE], ax	;@028DB
	mov	word ptr es:[SYM_NUMBER], ax	;@028DF
	mov	cx, di	;@028E3
	sub	cx, si	;@028E5
	mov	ax, cx	;@028E7
	mov	byte ptr es:[SYM_NAME_LENGTH], al	;@028E9
	call	far ptr ALLOC_HANDLE	;@028ED
	mov	dx, di	;@028F2
	inc	cx	;@028F4
	shr	cx, 1	;@028F5
	rep movsw	;@028F7
	mov	cx, es	;@028F9
	pop	es	;@028FB
	mov	word ptr es:[SYM_NAME_HANDLE], ax	;@028FC
	mov	word ptr es:[SYM_NAME], dx	;@02900
	mov	word ptr es:[SYM_NAME_SEG], cx	;@02905
	dec	word ptr ds:[HASH_SLOTS_LEFT]	;@0290A
	je	@@8	;@0290E
	mov	ax, es	;@02910
	mov	dx, ax	;@02912
	mov	word ptr es:[SYM_TOKEN], ax	;@02914
	jmp	HASH_TOKEN_DONE	;@02918
@@8:	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Bh	;@0291B
	stc	;@02920
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@02921
	retf	;@02925
; LEX_NAME_CHARS: copy a name's characters (upper case, by the character classes at 742h),
; hashing them.
LEX_NAME_CHARS:	lodsb	;@02926
	mov	ah, al	;@02927
	xlat	;@02929
	test	al, 90h	;@0292A
	je	@@1	;@0292C
	and	al, 20h	;@0292E
	xchg	al, ah	;@02930
	sub	al, ah	;@02932
	cbw	;@02934
	stosb	;@02935
	rol	bp, cl	;@02936
	xor	bp, ax	;@02938
	jmp	LEX_NAME_CHARS	;@0293A
@@1:	dec	si	;@0293C
	ret	;@0293D
; LEX_EXPONENT: an exponent ("E", a sign, digits) after a real number.
LEX_EXPONENT:	lodsb	;@0293E
	cmp	al, 45h	;@0293F
	je	@@1	;@02941
	cmp	al, 65h	;@02943
	je	@@1	;@02945
	dec	si	;@02947
	ret	;@02948
@@1:	mov	al, 45h	;@02949
	stosb	;@0294B
	lodsb	;@0294C
	cmp	al, 2Dh	;@0294D
	je	LEX_DIGITS	;@0294F
	cmp	al, 2Bh	;@02951
	je	LEX_DIGITS	;@02953
; LEX_DIGITS_NEXT, LEX_DIGITS: copy and hash digits while they last.
LEX_DIGITS_NEXT:	mov	ah, al	;@02955
	xlat	;@02957
	test	al, 10h	;@02958
	xchg	al, ah	;@0295A
	je	LEX_BACK_ONE	;@0295C
LEX_DIGITS:	stosb	;@0295E
	cbw	;@0295F
	rol	bp, cl	;@02960
	xor	bp, ax	;@02962
	lodsb	;@02964
	jmp	LEX_DIGITS_NEXT	;@02965
; LEX_BACK_ONE: step SI back over the character just read (the end of a number's digits).
LEX_BACK_ONE:	dec	si	;@02967
	ret	;@02968
; LEX_LETTER_A, LEX_LETTER_B, LEX_LETTER_C, LEX_LETTER_D, LEX_LETTER_E, LEX_LETTER_J,
; LEX_LETTER_M, LEX_LETTER_P, LEX_LETTER_S: fast paths for the names that begin with these letters
; most often: registers (AL, AX, CX, CS, DS, ...) and MOV, JMP, CMP, PUSH, POP; each goes to
; LEX_REGISTER with its symbol, or to LEX_NAME for any other name. LEX_LETTER_x is the lower case
; letter's entry in LEX_CHAR_HANDLERS: with OPTION_FLAGS bit 1 (2) set it goes to LEX_NAME; the
; upper case letter enters at LEX_UPPER_x, past that test.
LEX_LETTER_A:	test	word ptr ds:[OPTION_FLAGS], 2	;@02969
	jne	@@6	;@0296F
; LEX_UPPER_A: the lexer's fast path for a name that begins with "A": AX, AL, AH, ADD.
LEX_UPPER_A	label	near
	mov	cx, si	;@02971
	lodsb	;@02973
	cmp	al, 58h	;@02974
	je	@@3	;@02976
	cmp	al, 4Ch	;@02978
	je	@@4	;@0297A
	cmp	al, 48h	;@0297C
	je	@@5	;@0297E
	cmp	al, 44h	;@02980
	je	@@1	;@02982
	test	word ptr ds:[OPTION_FLAGS], 2	;@02984
	jne	@@7	;@0298A
	cmp	al, 78h	;@0298C
	je	@@3	;@0298E
	cmp	al, 6Ch	;@02990
	je	@@4	;@02992
	cmp	al, 68h	;@02994
	je	@@5	;@02996
	cmp	al, 64h	;@02998
	jne	@@7	;@0299A
@@1:	lodsb	;@0299C
	cmp	al, 44h	;@0299D
	je	@@2	;@0299F
	test	word ptr ds:[OPTION_FLAGS], 2	;@029A1
	jne	@@7	;@029A7
	cmp	al, 64h	;@029A9
	jne	@@7	;@029AB
@@2:	mov	dx, word ptr ds:[SYMBOL_ADD]	; "ADD"	;@029AD
	jmp	LEX_REGISTER	;@029B1
@@3:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+60]	; "AX"	;@029B4
	jmp	LEX_REGISTER	;@029B8
@@4:	mov	dx, word ptr ds:[REGISTER_SYMBOLS]	; "AL"	;@029BB
	jmp	LEX_REGISTER	;@029BF
@@5:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+8]	; "AH"	;@029C2
	jmp	LEX_REGISTER	;@029C6
@@6:	jmp	LEX_NAME	;@029C9
@@7:	jmp	LEX_NOT_FAST	;@029CC
LEX_LETTER_B	label	near
	test	word ptr ds:[OPTION_FLAGS], 2	;@029CF
	jne	@@6	;@029D5
; LEX_UPPER_B: the lexer's fast path for a name that begins with "B": BX, BP, BL, BH.
LEX_UPPER_B	label	near
	mov	cx, si	;@029D7
	lodsb	;@029D9
	cmp	al, 58h	;@029DA
	je	LEX_BX	;@029DC
	cmp	al, 50h	;@029DE
	je	LEX_BP	;@029E0
	cmp	al, 4Ch	;@029E2
	je	LEX_BL	;@029E4
	cmp	al, 48h	;@029E6
	je	LEX_BH	;@029E8
	test	word ptr ds:[OPTION_FLAGS], 2	;@029EA
	jne	@@7	;@029F0
	cmp	al, 78h	;@029F2
	je	LEX_BX	;@029F4
	cmp	al, 70h	;@029F6
	je	LEX_BP	;@029F8
	cmp	al, 6Ch	;@029FA
	je	LEX_BL	;@029FC
	cmp	al, 68h	;@029FE
	jne	@@7	;@02A00
; LEX_BH: the lexer's fast path for BH.
LEX_BH:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+14]	; "BH"	;@02A02
	jmp	LEX_REGISTER	;@02A06
; LEX_BL, LEX_BP, LEX_BX: the lexer's fast paths for BL, BP and BX.
LEX_BL:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+6]	; "BL"	;@02A09
	jmp	LEX_REGISTER	;@02A0D
LEX_BP:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+70]	; "BP"	;@02A10
	jmp	LEX_REGISTER	;@02A14
LEX_BX:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+66]	; "BX"	;@02A17
	jmp	LEX_REGISTER	;@02A1B
; LEX_CMP: the lexer's fast path for CMP, after "CM".
LEX_CMP:	lodsb	;@02A1E
	cmp	al, 50h	;@02A1F
	je	@@1	;@02A21
	test	word ptr ds:[OPTION_FLAGS], 2	;@02A23
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST	;@02A29
	cmp	al, 70h	;@02A2B
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST	;@02A2D
@@1:	mov	dx, word ptr ds:[SYMBOL_CMP]	; "CMP"	;@02A2F
	jmp	LEX_REGISTER	;@02A33
; LEX_LETTER_C: the lexer's entry for "c": LEX_NAME when case matters (OPTION_FLAGS bit 1), else
; LEX_UPPER_C.
LEX_LETTER_C:	test	word ptr ds:[OPTION_FLAGS], 2	;@02A36
	jne	@@4	;@02A3C
; LEX_UPPER_C: the lexer's fast path for a name that begins with "C": CX, CL, CH, CS, CMP, CALL.
LEX_UPPER_C	label	near
	mov	cx, si	;@02A3E
	lodsb	;@02A40
	cmp	al, 58h	;@02A41
	je	LEX_CX	;@02A43
	cmp	al, 4Ch	;@02A45
	je	LEX_CL	;@02A47
	cmp	al, 48h	;@02A49
	je	LEX_CH	;@02A4B
	cmp	al, 4Dh	;@02A4D
	je	LEX_CMP	;@02A4F
	cmp	al, 53h	;@02A51
	je	LEX_CS	;@02A53
	cmp	al, 41h	;@02A55
	je	@@1	;@02A57
	test	word ptr ds:[OPTION_FLAGS], 2	;@02A59
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST	;@02A5F
	cmp	al, 78h	;@02A61
	je	LEX_CX	;@02A63
	cmp	al, 6Ch	;@02A65
	je	LEX_CL	;@02A67
	cmp	al, 68h	;@02A69
	je	LEX_CH	;@02A6B
	cmp	al, 6Dh	;@02A6D
	je	LEX_CMP	;@02A6F
	cmp	al, 73h	;@02A71
	je	LEX_CS	;@02A73
	cmp	al, 61h	;@02A75
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST	;@02A77
@@1:	lodsb	;@02A79
	cmp	al, 4Ch	;@02A7A
	je	@@2	;@02A7C
	test	word ptr ds:[OPTION_FLAGS], 2	;@02A7E
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST	;@02A84
	cmp	al, 6Ch	;@02A86
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST	;@02A88
@@2:	lodsb	;@02A8A
	cmp	al, 4Ch	;@02A8B
	je	@@3	;@02A8D
	test	word ptr ds:[OPTION_FLAGS], 2	;@02A8F
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST	;@02A95
	cmp	al, 6Ch	;@02A97
	jne	LEX_LETTER_C_TO_LEX_NOT_FAST	;@02A99
@@3:	mov	dx, word ptr ds:[SYMBOL_CALL]	; "CALL"	;@02A9B
	jmp	LEX_REGISTER	;@02A9F
@@4:	jmp	LEX_NAME	;@02AA2
; LEX_LETTER_C_TO_LEX_NOT_FAST: go on at LEX_NOT_FAST: a jump island placed after LEX_LETTER_C.
LEX_LETTER_C_TO_LEX_NOT_FAST:	jmp	LEX_NOT_FAST	;@02AA5
; LEX_CS: the lexer's fast path for CS.
LEX_CS:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+78]	; "CS"	;@02AA8
	jmp	LEX_REGISTER	;@02AAC
; LEX_CX: the lexer's fast path for CX.
LEX_CX:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+62]	; "CX"	;@02AAF
	jmp	LEX_REGISTER	;@02AB3
; LEX_CL: the lexer's fast path for CL.
LEX_CL:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+2]	; "CL"	;@02AB6
	jmp	LEX_REGISTER	;@02ABA
; LEX_CH: the lexer's fast path for CH.
LEX_CH:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+10]	; "CH"	;@02ABD
	jmp	LEX_REGISTER	;@02AC1
; LEX_CH_TO_LEX_NAME: go on at LEX_NAME: a jump island placed after LEX_CH.
LEX_CH_TO_LEX_NAME:	jmp	LEX_NAME	;@02AC4
; LEX_LETTER_D: the lexer's entry for "d": LEX_NAME when case matters (OPTION_FLAGS bit 1), else
; LEX_UPPER_D.
LEX_LETTER_D:	test	word ptr ds:[OPTION_FLAGS], 2	;@02AC7
	jne	LEX_CH_TO_LEX_NAME	;@02ACD
; LEX_UPPER_D: the lexer's fast path for a name that begins with "D": DX, DI, DL, DH, DS, DW, DB,
; DD.
LEX_UPPER_D:	mov	cx, si	;@02ACF
	lodsb	;@02AD1
	cmp	al, 58h	;@02AD2
	je	LEX_DX	;@02AD4
	cmp	al, 49h	;@02AD6
	je	LEX_DI	;@02AD8
	cmp	al, 4Ch	;@02ADA
	je	LEX_DL	;@02ADC
	cmp	al, 48h	;@02ADE
	je	LEX_DH	;@02AE0
	cmp	al, 53h	;@02AE2
	je	LEX_DS	;@02AE4
	cmp	al, 57h	;@02AE6
	je	@@3	;@02AE8
	cmp	al, 42h	;@02AEA
	je	@@2	;@02AEC
	cmp	al, 44h	;@02AEE
	je	@@1	;@02AF0
	test	word ptr ds:[OPTION_FLAGS], 2	;@02AF2
	jne	LEX_D_NOT_FAST	;@02AF8
	cmp	al, 78h	;@02AFA
	je	LEX_DX	;@02AFC
	cmp	al, 69h	;@02AFE
	je	LEX_DI	;@02B00
	cmp	al, 6Ch	;@02B02
	je	LEX_DL	;@02B04
	cmp	al, 68h	;@02B06
	je	LEX_DH	;@02B08
	cmp	al, 73h	;@02B0A
	je	LEX_DS	;@02B0C
	cmp	al, 77h	;@02B0E
	je	@@3	;@02B10
	cmp	al, 62h	;@02B12
	je	@@2	;@02B14
	cmp	al, 64h	;@02B16
	jne	LEX_D_NOT_FAST	;@02B18
@@1:	mov	dx, word ptr ds:[KW_DD]	; "DD"	;@02B1A
	jmp	LEX_REGISTER	;@02B1E
@@2:	mov	dx, word ptr ds:[KW_DB]	; "DB"	;@02B21
	jmp	LEX_REGISTER	;@02B25
@@3:	mov	dx, word ptr ds:[KW_DW]	; "DW"	;@02B28
	jmp	LEX_REGISTER	;@02B2C
; LEX_DS: the lexer's fast path for DS.
LEX_DS:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+82]	; "DS"	;@02B2F
	jmp	LEX_REGISTER	;@02B33
; LEX_DX: the lexer's fast path for DX.
LEX_DX:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+64]	; "DX"	;@02B36
	jmp	LEX_REGISTER	;@02B3A
; LEX_DL: the lexer's fast path for DL.
LEX_DL:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+4]	; "DL"	;@02B3D
	jmp	LEX_REGISTER	;@02B41
; LEX_DH: the lexer's fast path for DH.
LEX_DH:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+12]	; "DH"	;@02B44
	jmp	LEX_REGISTER	;@02B48
; LEX_DI: the lexer's fast path for DI.
LEX_DI:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+74]	; "DI"	;@02B4B
	jmp	LEX_REGISTER	;@02B4F
; LEX_D_NOT_FAST: a jump island on to LEX_NOT_FAST for the D names' fast path.
LEX_D_NOT_FAST:	jmp	LEX_NOT_FAST	;@02B52
	lodsb	;@02B55
	cmp	al, 58h	;@02B56
	je	@@2	;@02B58
	cmp	al, 50h	;@02B5A
	je	@@1	;@02B5C
	test	word ptr ds:[OPTION_FLAGS], 2	;@02B5E
	jne	LEX_DI_TO_LEX_NOT_FAST	;@02B64
	cmp	al, 78h	;@02B66
	je	@@2	;@02B68
	cmp	al, 70h	;@02B6A
	jne	LEX_DI_TO_LEX_NOT_FAST	;@02B6C
@@1:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+26]	; "EBP"	;@02B6E
	jmp	LEX_REGISTER	;@02B72
@@2:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+22]	; "EBX"	;@02B75
	jmp	LEX_REGISTER	;@02B79
	lodsb	;@02B7C
	cmp	al, 58h	;@02B7D
	je	@@3	;@02B7F
	test	word ptr ds:[OPTION_FLAGS], 2	;@02B81
	jne	LEX_DI_TO_LEX_NOT_FAST	;@02B87
	cmp	al, 78h	;@02B89
	jne	LEX_DI_TO_LEX_NOT_FAST	;@02B8B
@@3:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+18]	; "ECX"	;@02B8D
	jmp	LEX_REGISTER	;@02B91
; LEX_DI_TO_LEX_NAME: go on at LEX_NAME: a jump island placed after LEX_DI.
LEX_DI_TO_LEX_NAME:	jmp	LEX_NAME	;@02B94
; LEX_DI_TO_LEX_NOT_FAST: go on at LEX_NOT_FAST: a jump island placed after LEX_DI.
LEX_DI_TO_LEX_NOT_FAST:	jmp	LEX_NOT_FAST	;@02B97
; LEX_LETTER_E: the lexer's entry for "e": LEX_NAME when case matters (OPTION_FLAGS bit 1), else
; LEX_UPPER_E.
LEX_LETTER_E:	test	word ptr ds:[OPTION_FLAGS], 2	;@02B9A
	jne	LEX_DI_TO_LEX_NAME	;@02BA0
; LEX_UPPER_E: the lexer's fast path for a name that begins with "E": only ES.
LEX_UPPER_E:	mov	cx, si	;@02BA2
	lodsb	;@02BA4
	cmp	al, 53h	;@02BA5
	je	@@1	;@02BA7
	test	word ptr ds:[OPTION_FLAGS], 2	;@02BA9
	jne	LEX_DI_TO_LEX_NOT_FAST	;@02BAF
	cmp	al, 73h	;@02BB1
	jne	LEX_DI_TO_LEX_NOT_FAST	;@02BB3
@@1:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+76]	; "ES"	;@02BB5
	jmp	LEX_REGISTER	;@02BB9
; LEX_LETTER_E_TO_LEX_NOT_FAST: go on at LEX_NOT_FAST: a jump island placed after LEX_LETTER_E.
LEX_LETTER_E_TO_LEX_NOT_FAST:	jmp	LEX_NOT_FAST	;@02BBC
; LEX_LETTER_E_TO_LEX_NAME: go on at LEX_NAME: a jump island placed after LEX_LETTER_E.
LEX_LETTER_E_TO_LEX_NAME:	jmp	LEX_NAME	;@02BBF
; LEX_LETTER_J: the lexer's entry for "j": LEX_NAME when case matters (OPTION_FLAGS bit 1), else
; LEX_UPPER_J.
LEX_LETTER_J:	test	word ptr ds:[OPTION_FLAGS], 2	;@02BC2
	jne	LEX_LETTER_E_TO_LEX_NAME	;@02BC8
; LEX_UPPER_J: the lexer's fast path for a name that begins with "J": only JMP.
LEX_UPPER_J:	mov	cx, si	;@02BCA
	lodsb	;@02BCC
	cmp	al, 4Dh	;@02BCD
	je	@@1	;@02BCF
	test	word ptr ds:[OPTION_FLAGS], 2	;@02BD1
	jne	LEX_LETTER_E_TO_LEX_NOT_FAST	;@02BD7
	cmp	al, 6Dh	;@02BD9
	jne	LEX_LETTER_E_TO_LEX_NOT_FAST	;@02BDB
@@1:	lodsb	;@02BDD
	cmp	al, 50h	;@02BDE
	je	@@2	;@02BE0
	test	word ptr ds:[OPTION_FLAGS], 2	;@02BE2
	jne	LEX_LETTER_E_TO_LEX_NOT_FAST	;@02BE8
	cmp	al, 70h	;@02BEA
	jne	LEX_LETTER_E_TO_LEX_NOT_FAST	;@02BEC
@@2:	mov	dx, word ptr ds:[SYMBOL_JMP]	; "JMP"	;@02BEE
	jmp	LEX_REGISTER	;@02BF2
; LEX_LETTER_M: the lexer's entry for "m": LEX_NAME when case matters (OPTION_FLAGS bit 1), else
; LEX_UPPER_M.
LEX_LETTER_M:	test	word ptr ds:[OPTION_FLAGS], 2	;@02BF5
	jne	LEX_LETTER_M_TO_LEX_NAME	;@02BFB
; LEX_UPPER_M: the lexer's fast path for a name that begins with "M": only MOV.
LEX_UPPER_M:	mov	cx, si	;@02BFD
	lodsb	;@02BFF
	cmp	al, 4Fh	;@02C00
	je	@@1	;@02C02
	test	word ptr ds:[OPTION_FLAGS], 2	;@02C04
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST	;@02C0A
	cmp	al, 6Fh	;@02C0C
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST	;@02C0E
@@1:	lodsb	;@02C10
	cmp	al, 56h	;@02C11
	je	@@2	;@02C13
	test	word ptr ds:[OPTION_FLAGS], 2	;@02C15
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST	;@02C1B
	cmp	al, 76h	;@02C1D
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST	;@02C1F
@@2:	mov	dx, word ptr ds:[SYMBOL_MOV]	; "MOV"	;@02C21
	jmp	LEX_REGISTER	;@02C25
; LEX_LETTER_M_TO_LEX_NOT_FAST: go on at LEX_NOT_FAST: a jump island placed after LEX_LETTER_M.
LEX_LETTER_M_TO_LEX_NOT_FAST:	jmp	LEX_NOT_FAST	;@02C28
; LEX_LETTER_M_TO_LEX_NAME: go on at LEX_NAME: a jump island placed after LEX_LETTER_M.
LEX_LETTER_M_TO_LEX_NAME:	jmp	LEX_NAME	;@02C2B
; LEX_LETTER_P: the lexer's entry for "p": LEX_NAME when case matters (OPTION_FLAGS bit 1), else
; LEX_UPPER_P.
LEX_LETTER_P:	test	word ptr ds:[OPTION_FLAGS], 2	;@02C2E
	jne	@@4	;@02C34
; LEX_UPPER_P: the lexer's fast path for a name that begins with "P": PUSH, POP.
LEX_UPPER_P	label	near
	mov	cx, si	;@02C36
	lodsb	;@02C38
	cmp	al, 55h	;@02C39
	je	@@5	;@02C3B
	cmp	al, 4Fh	;@02C3D
	je	@@1	;@02C3F
	test	word ptr ds:[OPTION_FLAGS], 2	;@02C41
	jne	@@3	;@02C47
	cmp	al, 75h	;@02C49
	je	@@5	;@02C4B
	cmp	al, 6Fh	;@02C4D
	jne	LEX_LETTER_M_TO_LEX_NOT_FAST	;@02C4F
@@1:	lodsb	;@02C51
	cmp	al, 50h	;@02C52
	je	@@2	;@02C54
	test	word ptr ds:[OPTION_FLAGS], 2	;@02C56
	jne	@@3	;@02C5C
	cmp	al, 70h	;@02C5E
	jne	@@3	;@02C60
@@2:	mov	dx, word ptr ds:[SYMBOL_POP]	; "POP"	;@02C62
	jmp	LEX_REGISTER	;@02C66
@@3:	jmp	LEX_NOT_FAST	;@02C69
@@4:	jmp	LEX_NAME	;@02C6C
@@5:	lodsb	;@02C6F
	cmp	al, 53h	;@02C70
	je	@@6	;@02C72
	test	word ptr ds:[OPTION_FLAGS], 2	;@02C74
	jne	@@3	;@02C7A
	cmp	al, 73h	;@02C7C
	jne	@@3	;@02C7E
@@6:	lodsb	;@02C80
	cmp	al, 48h	;@02C81
	je	@@7	;@02C83
	test	word ptr ds:[OPTION_FLAGS], 2	;@02C85
	jne	@@3	;@02C8B
	cmp	al, 68h	;@02C8D
	jne	@@3	;@02C8F
@@7:	mov	dx, word ptr ds:[SYMBOL_PUSH]	; "PUSH"	;@02C91
	jmp	short LEX_REGISTER	;@02C95
; LEX_LETTER_S: the lexer's entry for "s": LEX_NAME when case matters (OPTION_FLAGS bit 1), else
; LEX_UPPER_S.
LEX_LETTER_S:	test	word ptr ds:[OPTION_FLAGS], 2	;@02C97
	jne	@@5	;@02C9D
; LEX_UPPER_S: the lexer's fast path for a name that begins with "S": SI, SP, SS, SUB.
LEX_UPPER_S	label	near
	mov	cx, si	;@02C9F
	lodsb	;@02CA1
	cmp	al, 49h	;@02CA2
	je	@@3	;@02CA4
	cmp	al, 50h	;@02CA6
	je	@@4	;@02CA8
	cmp	al, 53h	;@02CAA
	je	@@7	;@02CAC
	cmp	al, 55h	;@02CAE
	je	@@1	;@02CB0
	test	word ptr ds:[OPTION_FLAGS], 2	;@02CB2
	jne	@@6	;@02CB8
	cmp	al, 69h	;@02CBA
	je	@@3	;@02CBC
	cmp	al, 70h	;@02CBE
	je	@@4	;@02CC0
	cmp	al, 73h	;@02CC2
	je	@@7	;@02CC4
	cmp	al, 75h	;@02CC6
	jne	@@6	;@02CC8
@@1:	lodsb	;@02CCA
	cmp	al, 42h	;@02CCB
	je	@@2	;@02CCD
	test	word ptr ds:[OPTION_FLAGS], 2	;@02CCF
	jne	@@6	;@02CD5
	cmp	al, 62h	;@02CD7
	jne	@@6	;@02CD9
@@2:	mov	dx, word ptr ds:[SYMBOL_SUB]	; "SUB"	;@02CDB
	jmp	short LEX_REGISTER	;@02CDF
@@3:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+72]	; "SI"	;@02CE1
	jmp	short LEX_REGISTER	;@02CE5
@@4:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+68]	; "SP"	;@02CE7
	jmp	short LEX_REGISTER	;@02CEB
@@5:	jmp	short LEX_NAME	;@02CED
@@6:	jmp	short LEX_NOT_FAST	;@02CEF
@@7:	mov	dx, word ptr ds:[REGISTER_SYMBOLS+80]	; "SS"	;@02CF1
; LEX_REGISTER: a fast-path name (its symbol in DX) is taken when no name character follows;
; else LEX_NOT_FAST starts it again as a name.
LEX_REGISTER:	mov	bx, CHAR_CLASSES	;@02CF5
	mov	al, byte ptr [si]	;@02CF8
	xlat	;@02CFA
	test	al, 90h	;@02CFB
	jne	LEX_NOT_FAST	;@02CFD
	push	es	;@02CFF
	mov	word ptr ds:[LINE_SCAN_POS], si	;@02D00
	jmp	TOKEN_SYMBOL	;@02D04
LEX_NOT_FAST:	mov	si, cx	;@02D07
	mov	al, byte ptr [si-1]	;@02D09
; LEX_NAME: a name: copied to 3E0Ch in upper case (unless case matters), hashed, and looked up.
LEX_NAME:	push	es	;@02D0C
	xor	ah, ah	;@02D0D
	dec	si	;@02D0F
	mov	bx, CHAR_CLASSES	;@02D10
	xlat	;@02D13
	push	ss	;@02D14
	pop	es	;@02D15
	mov	di, NAME_BUFFER	;@02D16
	xor	bp, bp	;@02D19
	mov	cl, 5	;@02D1B
	mov	dh, 90h	;@02D1D
	test	word ptr ds:[OPTION_FLAGS], 2	;@02D1F
	je	LEX_NAME_MORE	;@02D25
@@1:	lodsb	;@02D27
	stosb	;@02D28
	rol	bp, cl	;@02D29
	xor	bp, ax	;@02D2B
	mov	al, byte ptr [si]	;@02D2D
	xlat	;@02D2F
	test	al, dh	;@02D30
	je	LEX_NAME_END	;@02D32
	lodsb	;@02D34
	stosb	;@02D35
	rol	bp, cl	;@02D36
	xor	bp, ax	;@02D38
	mov	al, byte ptr [si]	;@02D3A
	xlat	;@02D3C
	test	al, dh	;@02D3D
	jne	@@1	;@02D3F
	jmp	short LEX_NAME_END	;@02D41
; LEX_NAME_TO_REHASH_NAME: go on at REHASH_NAME: a jump island placed after LEX_NAME.
LEX_NAME_TO_REHASH_NAME:	jmp	REHASH_NAME	;@02D43
; LEX_NAME_MORE, LEX_NAME_END: LEX_NAME_MORE copies and hashes a name's characters upper-cased
; (the path when case does not matter; LEX_NAME copies them as they are otherwise). LEX_NAME_END
; notes the name's end in LINE_SCAN_POS; a name reaching SIGNIFICANT_NAME_END (the /mv length)
; goes to REHASH_NAME to be cut and hashed again, others fall through to the scope and hash lookup
; below.
LEX_NAME_MORE:	mov	dl, al	;@02D46
	lodsb	;@02D48
	and	dl, 20h	;@02D49
	sub	al, dl	;@02D4C
	stosb	;@02D4E
	rol	bp, cl	;@02D4F
	xor	bp, ax	;@02D51
	mov	al, byte ptr [si]	;@02D53
	xlat	;@02D55
	test	al, dh	;@02D56
	je	LEX_NAME_END	;@02D58
	mov	dl, al	;@02D5A
	lodsb	;@02D5C
	and	dl, 20h	;@02D5D
	sub	al, dl	;@02D60
	stosb	;@02D62
	rol	bp, cl	;@02D63
	xor	bp, ax	;@02D65
	mov	al, byte ptr [si]	;@02D67
	xlat	;@02D69
	test	al, dh	;@02D6A
	jne	LEX_NAME_MORE	;@02D6C
LEX_NAME_END:	mov	word ptr ds:[LINE_SCAN_POS], si	;@02D6E
	cmp	di, word ptr ds:[SIGNIFICANT_NAME_END]	;@02D72
	jae	LEX_NAME_TO_REHASH_NAME	;@02D76
; LEX_NAME_SCOPE: the common tail for every name the lexer copied to 3E0Ch (from LEX_NAME_END, or
; from REHASH_NAME after cutting it): a 0Dh put at its end (DI), and DX its scope:
; LOCAL_SCOPE_PROC when LOCALS is on (MODE_FLAGS 8000h) and the name starts with LOCAL_PREFIX
; (@@), else 0; the scope is added to the hash BP, which is doubled into a slot offset; AX =
; 3E0Ch, BX = the length; on to LEX_HASH_LOOKUP. (formerly REHASH_FOR_LOCAL).
LEX_NAME_SCOPE:	mov	byte ptr [di], 0Dh	;@02D78
	mov	si, NAME_BUFFER	;@02D7B
	mov	dx, word ptr ds:[MODE_FLAGS]	;@02D7E
	and	dx, 8000h	;@02D82
	je	@@1	;@02D86
	xor	dx, dx	;@02D88
	mov	ax, word ptr [si]	;@02D8A
	cmp	ax, word ptr ds:[LOCAL_PREFIX]	;@02D8C
	jne	@@1	;@02D90
	mov	dx, word ptr ds:[LOCAL_SCOPE_PROC]	;@02D92
	add	bp, dx	;@02D96
@@1:	shl	bp, 1	;@02D98
	mov	ax, si	;@02D9A
	mov	bx, di	;@02D9C
	sub	bx, ax	;@02D9E
; LEX_HASH_LOOKUP: the lexer's name looked up in the hash table; a new name gets its symbol.
LEX_HASH_LOOKUP:	mov	es, word ptr ds:[HASH_TABLE_SEG]	;@02DA0
	and	bp, word ptr ds:[HASH_SLOT_MASK]	;@02DA4
	mov	cx, word ptr es:[bp]	;@02DA8
	jcxz	HASH_NEW_ENTRY	;@02DAC
	push	cx	;@02DAE
	mov	es, cx	;@02DAF
	mov	cx, bx	;@02DB1
	cmp	cl, byte ptr es:[SYM_NAME_LENGTH]	;@02DB3
	jne	HASH_NEXT_BUCKET	;@02DB8
	cmp	dx, word ptr es:[SYM_SCOPE]	;@02DBA
	jne	HASH_NEXT_BUCKET	;@02DBF
	les	di, dword ptr es:[SYM_NAME]	;@02DC1
	shr	cx, 1	;@02DC6
	repe cmpsw	;@02DC8
	jne	HASH_NEXT_ENTRY	;@02DCA
	mov	cx, bx	;@02DCC
	and	cx, 1	;@02DCE
	repe cmpsb	;@02DD1
	jne	HASH_NEXT_ENTRY	;@02DD3
	pop	dx	;@02DD5
; TOKEN_SYMBOL: store the symbol DX as the next token (TOKEN_TABLE at TOKENS_END, SI its index)
; and return AX = its SYM_TOKEN and BL 0, popping the ES the caller pushed (TOKEN_SYMBOL_DONE); a
; text macro (kind 1) or an alias (kind 0Eh) goes to TOKEN_TEXT_MACRO_IF or TOKEN_ALIAS_IF
; instead. Entered from LEX_REGISTER and from LEX_HASH_LOOKUP when the name is found.
TOKEN_SYMBOL:	mov	es, dx	;@02DD6
	mov	si, word ptr ds:[TOKENS_END]	;@02DD8
	mov	word ptr [si+TOKEN_TABLE], dx	;@02DDC
	add	word ptr ds:[TOKENS_END], 2	;@02DE0
	mov	al, byte ptr es:[SYM_KIND]	;@02DE5
	and	al, 3Fh	;@02DE9
	cmp	al, 1	;@02DEB
	je	TOKEN_TEXT_MACRO_IF	;@02DED
	cmp	al, 0Eh	;@02DEF
	je	TOKEN_ALIAS_IF	;@02DF1
; TOKEN_SYMBOL_DONE: the token is the symbol ES's (its +0Ch).
TOKEN_SYMBOL_DONE:	mov	ax, word ptr es:[SYM_TOKEN]	;@02DF3
	pop	es	;@02DF7
	xor	bl, bl	;@02DF8
	ret	;@02DFA
; HASH_NEXT_ENTRY, HASH_NEXT_BUCKET, HASH_NEW_ENTRY, HASH_TOKEN_DONE: the hash lookup's next
; entry, a later bucket, a new symbol made (the name's block allocated), the token stored.
HASH_NEXT_ENTRY:	mov	si, ax	;@02DFB
HASH_NEXT_BUCKET:	pop	cx	;@02DFD
	add	bp, 16h	;@02DFE
	jmp	LEX_HASH_LOOKUP	;@02E01
HASH_NEW_ENTRY:	mov	di, bx	;@02E03
	add	di, ax	;@02E05
	cmp	word ptr ds:[SYMBOL_POOL_LEFT], 0	;@02E07
	jne	@@1	;@02E0C
	mov	ax, 2	;@02E0E
	mov	cx, 200h	;@02E11
	call	far ptr ALLOC_BLOCK	;@02E14
	mov	word ptr ds:[SYMBOL_POOL_LEFT], cx	;@02E19
	mov	word ptr ds:[SYMBOL_POOL_NEXT], ax	;@02E1D
@@1:	mov	ax, word ptr ds:[SYMBOL_POOL_NEXT]	;@02E20
	add	word ptr ds:[SYMBOL_POOL_NEXT], 2	;@02E23
	sub	word ptr ds:[SYMBOL_POOL_LEFT], 2	;@02E28
	call	NEW_SYMBOL	;@02E2D
HASH_TOKEN_DONE:	mov	si, word ptr ds:[TOKENS_END]	;@02E30
	mov	word ptr [si+TOKEN_TABLE], dx	;@02E34
	add	word ptr ds:[TOKENS_END], 2	;@02E38
	xor	bl, bl	;@02E3D
	pop	es	;@02E3F
	ret	;@02E40
; REHASH_NAME: hash the name at 3E0Ch again, to the significant length (/mv, [38C8h]).
REHASH_NAME:	mov	si, NAME_BUFFER	;@02E41
	mov	cx, word ptr ds:[SIGNIFICANT_LENGTH]	;@02E44
	xor	bp, bp	;@02E48
@@1:	push	cx	;@02E4A
	mov	cl, 5	;@02E4B
	rol	bp, cl	;@02E4D
	pop	cx	;@02E4F
	lodsb	;@02E50
	cbw	;@02E51
	xor	bp, ax	;@02E52
	loop	@@1	;@02E54
	mov	di, si	;@02E56
	jmp	LEX_NAME_SCOPE	;@02E58
; TOKEN_TEXT_MACRO_IF, TOKEN_ALIAS_IF: a text macro or an alias, taken as itself when [39B8h] says
; not to expand it.
TOKEN_TEXT_MACRO_IF:	test	byte ptr ds:[LEXER_FLAGS], 2	;@02E5B
	jne	TOKEN_SYMBOL_DONE	;@02E60
	jmp	short TOKEN_TEXT_MACRO	;@02E62
TOKEN_ALIAS_IF:	test	byte ptr ds:[LEXER_FLAGS], 2	;@02E64
	jne	TOKEN_SYMBOL_DONE	;@02E69
	jmp	short TOKEN_ALIAS	;@02E6B
; TOKEN_TEXT_MACRO, TOKEN_ALIAS: the lexer met a text macro (expanded unless [39B8h] says not)
; or an alias (its target's symbol taken).
TOKEN_TEXT_MACRO:	mov	bx, es	;@02E6D
	call	XREF_NOTE_USE	;@02E6F
	push	si	;@02E72
	call	EXPAND_TEXT_MACRO	;@02E73
	pop	si	;@02E76
	pop	es	;@02E77
	jmp	NEXT_TOKEN	;@02E78
TOKEN_ALIAS:	mov	bx, es	;@02E7B
	call	XREF_NOTE_USE	;@02E7D
	call	SYMBOL_DATA	;@02E80
	mov	es, ax	;@02E83
	mov	dx, word ptr es:[ALIAS_SYMBOL]	;@02E85
	mov	es, dx	;@02E8A
	mov	ax, word ptr es:[SYM_TOKEN]	;@02E8C
	pop	es	;@02E90
	xor	bl, bl	;@02E91
	ret	;@02E93
; EXPAND_TEXT_MACRO: the text macro ES, whose token is at index SI, replaced. In the end-of-pass
; replay (PASS_FLAGS bit 1), or when tokens follow it already, its token is replaced in
; TOKEN_TABLE by the macro's stored tokens (TEXT_TOKENS handle, TEXT_TOKENS_SIZE bytes) and
; TOKENS_END moved. Otherwise, its token being the last, the token is dropped, the macro's text
; (TEXT_HANDLE, TEXT_LENGTH bytes) is put in the line text in place of its name (LINE_SCAN_POS
; moved back to it), and LINE_FULLY_TOKENIZED is cleared so the lexer reads that text next. Error
; 89h "Text macro expansion exceeds maximum line length" when the result does not fit (the token
; table's end at 4E0Eh, the line buffer's end at 3E0Ah). Called by TOKEN_TEXT_MACRO.
EXPAND_TEXT_MACRO:	test	byte ptr ds:[PASS_FLAGS], 2	;@02E94
	je	@@4	;@02E99
@@1:	call	SYMBOL_DATA	;@02E9B
	mov	es, ax	;@02E9E
	mov	ax, word ptr es:[TEXT_TOKENS]	;@02EA0
	mov	cx, word ptr es:[TEXT_TOKENS_SIZE]	;@02EA4
	call	far ptr HANDLE_ADDRESS	;@02EA9
	add	si, TOKEN_TABLE	;@02EAE
	push	es	;@02EB2
	push	di	;@02EB3
	push	ss	;@02EB4
	pop	es	;@02EB5
	mov	ax, cx	;@02EB6
	mov	cx, word ptr ds:[TOKENS_END]	;@02EB8
	add	cx, TOKEN_TABLE	;@02EBC
	sub	cx, si	;@02EC0
	shr	cx, 1	;@02EC2
	dec	cx	;@02EC4
	sub	word ptr ds:[TOKENS_END], 2	;@02EC5
	jcxz	@@2	;@02ECA
	mov	dx, cx	;@02ECC
	mov	di, si	;@02ECE
	add	si, 2	;@02ED0
	rep movsw	;@02ED3
	sub	di, 2	;@02ED5
	mov	si, di	;@02ED8
	add	di, ax	;@02EDA
	cmp	di, TOKENS_END	;@02EDC
	ja	@@3	;@02EE0
	mov	cx, dx	;@02EE2
	std	;@02EE4
	jcxz	@@2	;@02EE5
	rep movsw	;@02EE7
	add	si, 2	;@02EE9
@@2:	cld	;@02EEC
	add	word ptr ds:[TOKENS_END], ax	;@02EED
	mov	di, si	;@02EF1
	pop	si	;@02EF3
	pop	ds	;@02EF4
	shr	ax, 1	;@02EF5
	mov	cx, ax	;@02EF7
	rep movsw	;@02EF9
	push	ss	;@02EFB
	pop	ds	;@02EFC
	ret	;@02EFD
@@3:	pop	si	;@02EFE
	pop	ds	;@02EFF
	push	ss	;@02F00
	pop	ds	;@02F01
	mov	cx, 89h	;@02F02
	jmp	ERROR_REPORT	;@02F05
@@4:	mov	ax, si	;@02F08
	add	ax, 2	;@02F0A
	cmp	ax, word ptr ds:[TOKENS_END]	;@02F0D
	jne	@@1	;@02F11
	mov	word ptr ds:[TOKENS_END], si	;@02F13
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0	;@02F17
	push	es	;@02F1C
	call	SYMBOL_DATA	;@02F1D
	pop	es	;@02F20
	mov	cl, byte ptr es:[SYM_NAME_LENGTH]	;@02F21
	xor	ch, ch	;@02F26
	mov	es, ax	;@02F28
	mov	ax, word ptr es:[TEXT_HANDLE]	;@02F2A
	mov	dx, word ptr es:[TEXT_LENGTH]	;@02F2E
	call	far ptr HANDLE_ADDRESS	;@02F33
	push	es	;@02F38
	push	di	;@02F39
	mov	di, word ptr ds:[LINE_SCAN_POS]	;@02F3A
	mov	si, di	;@02F3E
	sub	di, cx	;@02F40
	mov	word ptr ds:[LINE_SCAN_POS], di	;@02F42
	push	ds	;@02F46
	pop	es	;@02F47
@@5:	lodsb	;@02F48
	stosb	;@02F49
	cmp	al, 0Dh	;@02F4A
	jne	@@5	;@02F4C
	mov	ax, dx	;@02F4E
	mov	dx, di	;@02F50
	sub	dx, word ptr ds:[LINE_SCAN_POS]	;@02F52
	dec	di	;@02F56
	mov	si, di	;@02F57
	add	di, ax	;@02F59
	cmp	di, LINE_SCAN_POS	;@02F5B
	ja	@@3	;@02F5F
	mov	cx, dx	;@02F61
	std	;@02F63
	rep movsb	;@02F64
	inc	si	;@02F66
	cld	;@02F67
	mov	di, si	;@02F68
	pop	si	;@02F6A
	pop	ds	;@02F6B
	mov	cx, ax	;@02F6C
	rep movsb	;@02F6E
	push	ss	;@02F70
	pop	ds	;@02F71
	ret	;@02F72
; SAVE_LINE_TEXT, RESTORE_LINE_TEXT: SAVE_LINE_TEXT keeps the current line in a new handle: with
; AX 0 its tokens (TOKEN_TABLE up to TOKENS_END), else its text (LINE_BUFFER up to the first
; end-of-line character, class 1, at or after LINE_SCAN_POS); returns AX the handle and CX the
; length in bytes. RESTORE_LINE_TEXT puts one back from handle AX, CX bytes: with DL 0 as the
; line's tokens (TOKENS_END = CX, LINE_FULLY_TOKENIZED FFh); else as the line's text in
; LINE_BUFFER with a 0Dh added, LINE_SCAN_POS at its start and no tokens yet, but nothing at all
; when PASS_FLAGS bit 0 is set. Used by the pass list: PASS_ENTRY_ALLOC saves (AX 4000h for text),
; PASS_REPLAY_LIST restores.
SAVE_LINE_TEXT:	and	ax, ax	;@02F73
	jne	@@1	;@02F75
	mov	si, TOKEN_TABLE	;@02F77
	mov	ax, word ptr ds:[TOKENS_END]	;@02F7A
	jmp	short @@3	;@02F7D
@@1:	mov	si, word ptr ds:[LINE_SCAN_POS]	;@02F7F
	mov	bx, CHAR_CLASSES	;@02F83
@@2:	lodsb	;@02F86
	xlat	;@02F87
	test	al, 1	;@02F88
	je	@@2	;@02F8A
	mov	ax, si	;@02F8C
	dec	ax	;@02F8E
	mov	si, LINE_BUFFER	;@02F8F
	sub	ax, si	;@02F92
@@3:	mov	cx, ax	;@02F94
	call	far ptr ALLOC_HANDLE	;@02F96
	push	cx	;@02F9B
	inc	cx	;@02F9C
	shr	cx, 1	;@02F9D
	rep movsw	;@02F9F
	pop	cx	;@02FA1
	ret	;@02FA2
RESTORE_LINE_TEXT:	push	dx	;@02FA3
	call	far ptr HANDLE_ADDRESS	;@02FA4
	pop	dx	;@02FA9
	push	es	;@02FAA
	pop	ds	;@02FAB
	push	ss	;@02FAC
	pop	es	;@02FAD
	mov	si, di	;@02FAE
	and	dl, dl	;@02FB0
	jne	@@1	;@02FB2
	mov	word ptr ss:[TOKENS_END], cx	;@02FB4
	shr	cx, 1	;@02FB9
	mov	di, TOKEN_TABLE	;@02FBB
	rep movsw	;@02FBE
	push	ss	;@02FC0
	pop	ds	;@02FC1
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], 0FFh	;@02FC2
	ret	;@02FC7
@@1:	test	byte ptr ss:[PASS_FLAGS], 1	;@02FC8
	jne	@@2	;@02FCE
	mov	di, LINE_BUFFER	;@02FD0
	mov	word ptr ss:[LINE_SCAN_POS], di	;@02FD3
	rep movsb	;@02FD8
	mov	al, 0Dh	;@02FDA
	stosb	;@02FDC
	push	ss	;@02FDD
	pop	ds	;@02FDE
	xor	ax, ax	;@02FDF
	mov	byte ptr ds:[LINE_FULLY_TOKENIZED], al	;@02FE1
	mov	word ptr ds:[TOKENS_END], ax	;@02FE4
	ret	;@02FE7
@@2:	push	ss	;@02FE8
	pop	ds	;@02FE9
	ret	;@02FEA
; HASH_LOOKUP: copy the name at BX (CX bytes) to 3E0Ch (upper-cased unless case matters,
; OPTION_FLAGS bit 1), hash it, and look it up in the symbol hash table (segment HASH_TABLE_SEG)
; among global names only (SYM_SCOPE 0). Found: carry clear, ES = HASH_TABLE_SEG and ES:[BP] the
; symbol. Not found: carry set, ES:BP the free slot, SI = 3E0Ch and DI the name's end, ready for
; NEW_SYMBOL. Used by FIND_OR_ADD_SYMBOL and LOAD_KEYWORDS.
HASH_LOOKUP:	mov	si, bx	;@02FEB
	mov	dx, cx	;@02FED
	mov	bx, CHAR_CLASSES	;@02FEF
	push	ss	;@02FF2
	pop	es	;@02FF3
	mov	di, NAME_BUFFER	;@02FF4
	xor	bp, bp	;@02FF7
	mov	cl, 5	;@02FF9
	test	word ptr ds:[OPTION_FLAGS], 2	;@02FFB
	je	@@2	;@03001
@@1:	lodsb	;@03003
	stosb	;@03004
	cbw	;@03005
	rol	bp, cl	;@03006
	xor	bp, ax	;@03008
	dec	dx	;@0300A
	jne	@@1	;@0300B
	jmp	short @@3	;@0300D
@@2:	mov	al, byte ptr [si]	;@0300F
	xlat	;@03011
	mov	ah, al	;@03012
	lodsb	;@03014
	and	ah, 20h	;@03015
	sub	al, ah	;@03018
	stosb	;@0301A
	cbw	;@0301B
	rol	bp, cl	;@0301C
	xor	bp, ax	;@0301E
	dec	dx	;@03020
	jne	@@2	;@03021
@@3:	mov	si, NAME_BUFFER	;@03023
	shl	bp, 1	;@03026
@@4:	mov	es, word ptr ds:[HASH_TABLE_SEG]	;@03028
	and	bp, word ptr ds:[HASH_SLOT_MASK]	;@0302C
	mov	cx, word ptr es:[bp]	;@03030
	jcxz	@@7	;@03034
	mov	es, cx	;@03036
	mov	cx, di	;@03038
	sub	cx, si	;@0303A
	cmp	cl, byte ptr es:[SYM_NAME_LENGTH]	;@0303C
	jne	@@6	;@03041
	cmp	word ptr es:[SYM_SCOPE], 0	;@03043
	jne	@@6	;@03049
	mov	ax, si	;@0304B
	mov	bx, di	;@0304D
	les	di, dword ptr es:[SYM_NAME]	;@0304F
	push	cx	;@03054
	shr	cx, 1	;@03055
	repe cmpsw	;@03057
	pop	cx	;@03059
	jne	@@5	;@0305A
	and	cx, 1	;@0305C
	repe cmpsb	;@0305F
	jne	@@5	;@03061
	mov	es, word ptr ds:[HASH_TABLE_SEG]	;@03063
	ret	;@03067
@@5:	mov	si, ax	;@03068
	mov	di, bx	;@0306A
@@6:	add	bp, 16h	;@0306C
	jmp	@@4	;@0306F
@@7:	stc	;@03071
	ret	;@03072
; NEW_SYMBOL: make the symbol AX (a fresh 2-paragraph block) in the hash slot ES:BP, for the name
; at SI (3E0Ch) up to DI (a 0Dh put at DI): SYM_KIND, UNDEF_FLAGS, UNDEF_TYPE, UNDEF_SEGMENT and
; SYM_NUMBER cleared, UNDEF_KIND 20h, SYM_SCOPE = DX, the name's length, and a copy of the name in
; a new handle (SYM_NAME_HANDLE, SYM_NAME, SYM_NAME_SEG). Fatal error 0Bh when HASH_SLOTS_LEFT
; counts down to 0. Returns DX = the new symbol and AX = its SYM_TOKEN: the symbol itself; but
; when case matters (OPTION_FLAGS bit 1) the name at 3E0Ch is upper-cased in place and looked up
; again, in the scope the lexer gives it (LOCAL_SCOPE_PROC for an @@ name under LOCALS, else 0,
; worked out anew rather than DX), and SYM_TOKEN is the symbol of the upper-case spelling when
; there is one (so, for example, mov gets MOV's token).
NEW_SYMBOL:	mov	word ptr es:[bp], ax	;@03073
	mov	byte ptr [di], 0Dh	;@03077
	mov	es, ax	;@0307A
	mov	bx, ax	;@0307C
	xor	ax, ax	;@0307E
	mov	byte ptr es:[SYM_KIND], al	;@03080
	mov	byte ptr es:[UNDEF_FLAGS], al	;@03084
	mov	byte ptr es:[UNDEF_KIND], 20h	;@03088
	mov	word ptr es:[UNDEF_TYPE], ax	;@0308E
	mov	word ptr es:[UNDEF_SEGMENT], ax	;@03092
	mov	word ptr es:[SYM_NUMBER], ax	;@03096
	mov	word ptr es:[SYM_SCOPE], dx	;@0309A
	mov	cx, di	;@0309F
	sub	cx, si	;@030A1
	mov	ax, cx	;@030A3
	mov	byte ptr es:[SYM_NAME_LENGTH], al	;@030A5
	call	far ptr ALLOC_HANDLE	;@030A9
	mov	dx, di	;@030AE
	inc	cx	;@030B0
	shr	cx, 1	;@030B1
	rep movsw	;@030B3
	mov	cx, es	;@030B5
	mov	es, bx	;@030B7
	mov	word ptr es:[SYM_NAME_HANDLE], ax	;@030B9
	mov	word ptr es:[SYM_NAME], dx	;@030BD
	mov	word ptr es:[SYM_NAME_SEG], cx	;@030C2
	dec	word ptr ds:[HASH_SLOTS_LEFT]	;@030C7
	je	@@1	;@030CB
	test	word ptr ds:[OPTION_FLAGS], 2	;@030CD
	jne	@@2	;@030D3
	mov	ax, bx	;@030D5
	mov	dx, ax	;@030D7
	mov	word ptr es:[SYM_TOKEN], ax	;@030D9
	ret	;@030DD
@@1:	mov	byte ptr ds:[FATAL_ERROR_CODE], 0Bh	;@030DE
	stc	;@030E3
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@030E4
	retf	;@030E8
@@2:	push	es	;@030E9
	mov	si, NAME_BUFFER	;@030EA
	mov	bx, CHAR_CLASSES	;@030ED
	mov	cl, 5	;@030F0
	xor	bp, bp	;@030F2
	mov	al, byte ptr [si]	;@030F4
	xlat	;@030F6
@@3:	mov	ah, al	;@030F7
	lodsb	;@030F9
	and	ah, 20h	;@030FA
	sub	al, ah	;@030FD
	cbw	;@030FF
	mov	byte ptr [si-1], al	;@03100
	rol	bp, cl	;@03103
	xor	bp, ax	;@03105
	mov	al, byte ptr [si]	;@03107
	xlat	;@03109
	test	al, 90h	;@0310A
	jne	@@3	;@0310C
	mov	di, si	;@0310E
	mov	si, NAME_BUFFER	;@03110
	xor	dx, dx	;@03113
	test	word ptr ds:[MODE_FLAGS], 8000h	;@03115
	je	@@4	;@0311B
	mov	ax, word ptr [si]	;@0311D
	cmp	ax, word ptr ds:[LOCAL_PREFIX]	;@0311F
	jne	@@4	;@03123
	mov	dx, word ptr ds:[LOCAL_SCOPE_PROC]	;@03125
	add	bp, dx	;@03129
@@4:	shl	bp, 1	;@0312B
@@5:	mov	es, word ptr ds:[HASH_TABLE_SEG]	;@0312D
	and	bp, word ptr ds:[HASH_SLOT_MASK]	;@03131
	mov	cx, word ptr es:[bp]	;@03135
	jcxz	@@8	;@03139
	push	cx	;@0313B
	mov	es, cx	;@0313C
	mov	cx, di	;@0313E
	sub	cx, si	;@03140
	cmp	cl, byte ptr es:[SYM_NAME_LENGTH]	;@03142
	jne	@@7	;@03147
	cmp	dx, word ptr es:[SYM_SCOPE]	;@03149
	jne	@@7	;@0314E
	mov	ax, si	;@03150
	mov	bx, di	;@03152
	les	di, dword ptr es:[SYM_NAME]	;@03154
	push	cx	;@03159
	shr	cx, 1	;@0315A
	repe cmpsw	;@0315C
	pop	cx	;@0315E
	jne	@@6	;@0315F
	and	cx, 1	;@03161
	repe cmpsb	;@03164
	jne	@@6	;@03166
	pop	ax	;@03168
	pop	es	;@03169
	mov	word ptr es:[SYM_TOKEN], ax	;@0316A
	mov	dx, es	;@0316E
	ret	;@03170
@@6:	mov	si, ax	;@03171
	mov	di, bx	;@03173
@@7:	pop	cx	;@03175
	add	bp, 16h	;@03176
	jmp	@@5	;@03179
@@8:	pop	es	;@0317B
	mov	ax, es	;@0317C
	mov	dx, ax	;@0317E
	mov	word ptr es:[SYM_TOKEN], ax	;@03180
	ret	;@03184
; ERROR_SYMBOL_KIND: the symbol ES cannot be used so: "Symbol already different kind" (for a
; number, "Labels can't start with numeric characters"); DI = FFFFh.
ERROR_SYMBOL_KIND:	mov	di, es	;@03185
	mov	al, byte ptr es:[SYM_KIND]	;@03187
	and	al, 3Fh	;@0318B
	cmp	al, 0Bh	;@0318D
	mov	cx, 102Ah	;@0318F
	jne	@@1	;@03192
	mov	cx, 107Dh	;@03194
@@1:	call	ERROR_REPORT	;@03197
	xor	di, di	;@0319A
	dec	di	;@0319C
	ret	;@0319D
; CHECK_RESERVED_WORD: the checks for a name about to be defined (ES, still undefined): when it
; was already used in a way named by the UNDEF_FLAGS bits in BH (a forward reference),
; NOTE_PASS_DEPENDENT; then warning "Reserved word used as symbol" when ES is a keyword (SYM_KIND
; 40h) and the warning is on (WARNING_FLAGS 2000h). DI, CX, BX, DX kept; returns with the zero
; flag set.
CHECK_RESERVED_WORD:	test	byte ptr es:[UNDEF_FLAGS], bh	;@0319E
	jne	@@4	;@031A3
@@1:	test	byte ptr es:[SYM_KIND], 40h	;@031A5
	jne	@@3	;@031AB
@@2:	ret	;@031AD
@@3:	test	word ptr ds:[WARNING_FLAGS], 2000h	;@031AE
	je	@@2	;@031B4
	push	di	;@031B6
	push	cx	;@031B7
	push	bx	;@031B8
	push	dx	;@031B9
	mov	cx, 9079h	;@031BA
	mov	di, es	;@031BD
	call	ERROR_REPORT	;@031BF
	xor	di, di	;@031C2
	pop	dx	;@031C4
	pop	bx	;@031C5
	pop	cx	;@031C6
	pop	di	;@031C7
	ret	;@031C8
@@4:	call	NOTE_PASS_DEPENDENT	;@031C9
	jmp	@@1	;@031CC
; NOTE_PASS_DEPENDENT: a construction whose result can change between passes: when passes are left
; (PASSES_LEFT not 0), another pass is asked for (ANOTHER_PASS_NEEDED, [38DEh], FFh), except in
; the pass run because another pass was asked for (PASS_FLAGS 8, set at 0F25Dh; IF1 is false
; there); with no passes left, warning "Pass-dependent construction encountered" for the symbol ES
; when the warning is on (WARNING_FLAGS 10h). DI, CX, BX, DX kept. NOTE_PASS_DEPENDENT_2 (M6) is a
; separate copy without the PASS_FLAGS 8 test.
NOTE_PASS_DEPENDENT:	cmp	word ptr ds:[PASSES_LEFT], 0	;@031CE
	je	@@1	;@031D3
	test	byte ptr ds:[PASS_FLAGS], 8	;@031D5
	jne	@@2	;@031DA
	mov	byte ptr ds:[ANOTHER_PASS_NEEDED], 0FFh	;@031DC
	jmp	short @@2	;@031E1
@@1:	test	word ptr ds:[WARNING_FLAGS], 10h	;@031E3
	je	@@2	;@031E9
	push	di	;@031EB
	push	cx	;@031EC
	push	bx	;@031ED
	push	dx	;@031EE
	mov	cx, 905Ch	;@031EF
	mov	di, es	;@031F2
	call	ERROR_REPORT	;@031F4
	pop	dx	;@031F7
	pop	bx	;@031F8
	pop	cx	;@031F9
	pop	di	;@031FA
@@2:	ret	;@031FB
; FAR_CHECK_OPEN_BLOCKS: a far entry (call and RETF) to CHECK_OPEN_BLOCKS.
FAR_CHECK_OPEN_BLOCKS:	call	CHECK_OPEN_BLOCKS	;@031FC
	retf	;@031FF
; FAR_NOTE_DEPENDENCY: a far entry (call and RETF) to NOTE_DEPENDENCY.
FAR_NOTE_DEPENDENCY:	call	NOTE_DEPENDENCY	;@03200
	retf	;@03203
; FAR_SYMBOL_NAME_2: another far entry to SYMBOL_NAME.
FAR_SYMBOL_NAME_2:	call	SYMBOL_NAME	;@03204
	retf	;@03207
CODE0	ends
	end
