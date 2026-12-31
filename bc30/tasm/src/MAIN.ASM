; MAIN.ASM: the program around the assembler: the command line, the messages on the screen, the
; exit. start sets up the stack and memory, reads TASM.CFG and the command line (PARSE_COMMAND_LINE,
; FIND_OPTION and the OPT_ routines, @files), and ASSEMBLE_FILE_SETS assembles each source named,
; printing what is wrong (PRINT_MESSAGE_LINE) and the totals (PRINT_TOTALS). A set of options and
; file names, up to a ";" on the command line, is kept in OPTSET_ records. The FAR_ routines at the
; front are far entries to near routines of the first code segment, for the modules of the other
; segments.
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	ADD_FILE_NAMES, ADD_OPTION_STRING, ADD_OPTION_TEXT, ADD_SOURCE_NAME
	public	APPEND_OPTION_TEXT, ARG_ERROR, ASSEMBLE_FILE_SETS, CONFIG_FILE_NAME, COPY_ARG_TEXT
	public	COPY_STRING_KEEP, COPY_STRING_Z, DEFAULT_EXTENSION, DEFAULT_OPTIONS, DO_OPTION
	public	END_OPTION_SET, END_RESPONSE_FILE, ERROR_BAD_SWITCH_ARG, ERROR_INVALID_NUMBER_ARG
	public	ERROR_RESPONSE_FILE, EXIT_FAILURE, EXIT_PROGRAM, EXPAND_MESSAGE, FAR_ADD_INCLUDE_PATH
	public	FAR_ALIAS_TARGET, FAR_ASSEMBLE, FAR_ASSEMBLE_DONE, FAR_ASSEMBLE_INIT
	public	FAR_ASSEMBLE_LINE, FAR_FREE_ALL_POOLS, FAR_HEAP_INIT, FAR_LABEL_DEFINED_HERE
	public	FAR_LABEL_LOCATION, FAR_LOAD_EQUATE_VALUE, FAR_REPORT_ERRORS, FAR_SEGMENT_FIELDS
	public	FAR_SEGMENT_LOCATION, FAR_ENUM_TYPE_INFO, FAR_SYMBOL_KIND, FAR_SYMBOL_NAME
	public	FAR_SYMBOL_NAME_TEXT, FAR_TEXT_MACRO_VALUE, FATAL_EXIT_MESSAGE, FATAL_OUT_OF_MEMORY
	public	FILE_NAME_PART, FILL_WILDCARDS, FIND_CHAR, FIND_EXTENSION, FIND_OPTION, HAS_WILDCARD
	public	HELP_TEXT, HOOK_INT18, INT18_HANDLER, IS_ARG_SEPARATOR, IS_DIRECTORY_NAME, IS_NAME_END
	public	IS_PATH_SEPARATOR, IS_SWITCH_CHAR, PARSE_XREF_ARG_RET, OPT_U_VERSION, MAKE_FILE_NAME
	public	MATCH_PREFIX, MERGE_OPTION_FLAGS, MSG_BAD_SWITCH, MSG_CANT_FIND_AT_FILE
	public	MSG_INVALID_ARGUMENT, MSG_INVALID_COMMAND_LINE, MSG_INVALID_NUMBER, MSG_MISSING_SWITCH
	public	NEXT_ARG_CHAR, NOTE_EXIT_CODE, OPEN_RESPONSE_FILE, OPTIONS, OPTION_ROOM
	public	OPTION_SETS_INIT, OPT_A, OPT_B, OPT_BAD_SWITCH, OPT_C, OPT_D, OPT_DJ_TEXT
	public	OPT_D_EMPTY_RET, OPT_E, OPT_HELP, OPT_I, OPT_I_PATH, OPT_J, OPT_K, OPT_L, OPT_M, OPT_N
	public	OPT_NO_LETTER, OPT_O, OPT_P, OPT_Q, OPT_R, OPT_S, OPT_T, OPT_TEXT_COPY, OPT_TEXT_END
	public	OPT_U, OPT_V, OPT_W, OPT_W_LEVEL, OPT_X, OPT_Z, OPT_Z_LETTER, PARSE_ARG_NUMBER
	public	PARSE_COMMAND_LINE, PEEK_ARG_CHAR, PRINT, PRINT_AND_FAIL, PRINT_BANNER, PRINT_CS
	public	PRINT_LINE_STUB, PRINT_MESSAGE_LINE, PRINT_STRING, PRINT_TOTALS, PUT_DECIMAL_TEXT
	public	READ_ARG_TEXT, READ_CONFIG, READ_RESPONSE_BLOCK, RESPONSE_INIT, RESPONSE_READ_NAME
	public	RESTORE_INT18, SET_OPTION_FLAGS, SKIP_TO_ARG, SKIP_TO_NEXT_ARG, START_FILE_SET
	public	STRING_LENGTH, TO_LOWER, TO_UPPER, WRITE_OUT_LINE, PRINT_TOTAL_COUNT, CHECK_BREAK
	public	ASSEMBLE_FILE_ENTRY, PRINT_FILE_SUMMARY, PRINT_COUNT_OR_NONE, PUT_DECIMAL_TEXT_DIGIT, START_PROGRAM
	public	PARSE_FILE_ARGS, PARSE_SOURCE_ARG, PARSE_OBJECT_ARG, PARSE_LISTING_ARG, PARSE_XREF_ARG
	public	SET_CREF_OPTION, READ_FILE_NAME_ARG, ADD_SOURCE_ARG, ADD_WILDCARD_SOURCES, ADD_SOURCE_ONLY
	public	MAKE_OUTPUT_NAMES, ADD_STAR_TO_DIRECTORY, IS_NUL_NAME, FAR_IS_PUBLIC, FAR_SYMBOL_CURRENT_VALUE
	extrn	ADD_INCLUDE_PATH_DX:near, ALIAS_TARGET:near, ASSEMBLE:near, ASSEMBLE_DONE:near
	extrn	ASSEMBLE_INIT:near, ASSEMBLE_LINE:near, FREE_ALL_POOLS:near, LABEL_DEFINED_HERE:near
	extrn	LABEL_LOCATION:near, LOAD_EQUATE_VALUE:near, OUTERMOST_SEGMENT:near
	extrn	SEGMENT_FIELDS:near, SEGMENT_LOCATION:near, SYMBOL_CURRENT_VALUE:near
	extrn	SYMBOL_KIND:near, SYMBOL_NAME:near, TEXT_MACRO_VALUE:near, SYMBOL_NAME_TEXT:near
	extrn	IS_PUBLIC_SYMBOL:near, ENUM_TYPE_INFO:near
CODE0	segment byte public 'CODE'
CODE0	ends
C0F9B	segment byte public 'CODE'
	extrn	DOS_CLOSE:far, DOS_DELETE:far, DOS_OPEN:far, DOS_READ:far, DOS_SEEK:far, DOS_WRITE:far
	extrn	FAR_NULL_RETF:far, FIND_FIRST:far, FIND_NEXT:far, FREE_BLOCK:far, HEAP_INIT:far
	extrn	REPORT_ERRORS:far, CHECK_CTRL_C:far
C0F9B	ends
C1455	segment byte public 'CODE'
C1455	ends
C1459	segment byte public 'CODE'
C1459	ends
	extrn	ARG_DEFAULT_NAME:abs, ARG_DELIMITER:abs, ARG_POINTER:abs, ARG_SEPARATORS:abs
	extrn	ARG_TEXT_DEST:abs, ASSEMBLING_FILE_TEXT:abs, ASSEMBLY_ACTIVE:abs, ASSEMBLY_FAILED:abs
	extrn	ASSEMBLY_FATAL:abs, BANNER_TEXT:abs, BYTES_TEXT:abs, COLON_TEXT:abs
	extrn	COMMAND_TAIL_PTR:abs, CONSOLE_FLAGS:abs, COPYRIGHT_TEXT:abs, CRLF_TEXT:abs
	extrn	CURRENT_OPTION_SET:abs, DEFAULT_LIST_NAME:abs, DELETE_OBJECT_FILE:abs, EMPTY_TEXT:abs
	extrn	EXIT_SP:abs, EQU_CLOSE_TEXT:abs, EQU_EMPTY_TEXT:abs, EQU_OPEN_TEXT:abs
	extrn	ERRORS_TEXT:abs, ERROR_MESSAGES_TEXT:abs, EXIT_CODE:abs, EXT_ASM:abs, EXT_LST:abs
	extrn	EXT_OBJ:abs, EXT_XRF:abs, FATAL_ERRORS_TEXT:abs, FATAL_ERROR_CODE:abs
	extrn	FATAL_EXIT_SP:abs, FATAL_MESSAGE_TABLE:abs, FILES_ASSEMBLED:abs
	extrn	FILES_ASSEMBLED_TEXT:abs, FILE_ERROR_COUNT:abs, FILE_WARNING_COUNT:abs, FIND_DATA:abs
	extrn	FIRST_OPTION_SET:abs, FOUND_NAME:abs, FREE_MEMORY_PARAS:abs, FREE_MEMORY_SEGMENT:abs
	extrn	KB_TEXT:abs, LINE_BUFFER:abs, LISTING_FILE_COUNT:abs, LIST_FILE_NAME:abs
	extrn	MAX_PASSES:abs, MAX_RECORDED_ERRORS:abs, MAX_RECORDED_MESSAGES:abs
	extrn	MESSAGE_FRAGMENTS:abs, MODULE_NAME:abs, MSG_ERROR_OCCURRED:abs
	extrn	MSG_FATAL_OUT_OF_MEMORY:abs, NAME_BUFFER:abs, NAME_END_CHARS:abs, NONE_TEXT:abs
	extrn	NOWARN_TEXT:abs, NUL_NAME:abs, NUMBER_BUFFER:abs, OBJECT_FILE_NAME:abs
	extrn	OPTION_BLOCK_END:abs, OPTION_BLOCK_LIMIT:abs, OPTION_FLAGS:abs, OPTION_SWITCH_TEXT:abs
	extrn	PASSES_LEFT:abs, PASSES_TEXT:abs, PEEKED_ARG_CHAR:abs, PROGRAM_PATH_OFFSET:abs
	extrn	COMMAND_TAIL_SEGMENT:abs, READING_CONFIG_FILE:abs, REMAINING_MEMORY_TEXT:abs
	extrn	RESPONSE_BUFFER_END:abs, RESPONSE_HANDLE:abs, RESPONSE_STACK_END:abs
	extrn	RESPONSE_STACK_TOP:abs, SAVED_INT18_VECTOR:abs, SIGNIFICANT_LENGTH:abs
	extrn	SOURCE_FILE_COUNT:abs, SOURCE_FILE_NAME:abs, SOURCE_NAME_PTR:abs
	extrn	STARTUP_CODE_PARAS:abs, STARTUP_CODE_SEGMENT:abs, STAR_NAME:abs, STAR_XRF_NAME:abs
	extrn	SWITCH_CHAR:abs, TEXT_BUFFER:abs, TOKEN_TABLE:abs, TOTAL_ERRORS:abs
	extrn	TOTAL_FATAL_ERRORS:abs, TOTAL_WARNINGS:abs, TO_TEXT:abs, VERSION_TEXT:abs, VERSION_ID_TEXT:abs
	extrn	VERSION_ID_END:abs, PROGRAM_PATH_SEGMENT:abs, RESPONSE_STACK_BASE:abs, WARNINGS_TEXT:abs, WARNING_MESSAGES_TEXT:abs
	extrn	WARN_CLASS_END:abs, WARN_CLASS_ICG:abs, WARN_CLASS_PRO:abs, WARN_CLASS_TEXT:abs
	extrn	WARN_TEXT:abs, XREF_FILE_NAME:abs
CODE0	segment byte public 'CODE'
	assume	cs:CODE0
; FAR_HEAP_INIT, FAR_ASSEMBLE, FAR_ADD_INCLUDE_PATH, FAR_ASSEMBLE_LINE: far entries for the
; start-up code (each keeps the stack at FATAL_EXIT_SP for a fatal error's return).
FAR_HEAP_INIT:	mov	word ptr ds:[FATAL_EXIT_SP], sp
	call	far ptr HEAP_INIT
	clc
	retf
; FAR_ASSEMBLE_INIT: a far entry to ASSEMBLE_INIT, the stack noted first ([FATAL_EXIT_SP]) for a
; fatal exit.
FAR_ASSEMBLE_INIT:	mov	word ptr ds:[FATAL_EXIT_SP], sp
	call	ASSEMBLE_INIT
	clc
	retf
FAR_ASSEMBLE:	mov	word ptr ds:[FATAL_EXIT_SP], sp
	call	ASSEMBLE
	clc
	retf
FAR_ADD_INCLUDE_PATH:	mov	word ptr ds:[FATAL_EXIT_SP], sp
	call	ADD_INCLUDE_PATH_DX
	clc
	retf
FAR_ASSEMBLE_LINE:	mov	word ptr ds:[FATAL_EXIT_SP], sp
	call	ASSEMBLE_LINE
	clc
	retf
; FAR_ASSEMBLE_DONE: a far entry (call and RETF) to ASSEMBLE_DONE.
FAR_ASSEMBLE_DONE:	call	ASSEMBLE_DONE
	retf
; FAR_FREE_ALL_POOLS: a far entry (call and RETF) to FREE_ALL_POOLS.
FAR_FREE_ALL_POOLS:	call	FREE_ALL_POOLS
	retf
; FAR_SYMBOL_NAME, FAR_SYMBOL_NAME_TEXT, FAR_SYMBOL_KIND, FAR_IS_PUBLIC, FAR_LABEL_LOCATION,
; FAR_LABEL_DEFINED_HERE, FAR_SYMBOL_CURRENT_VALUE, FAR_LOAD_EQUATE_VALUE, FAR_TEXT_MACRO_VALUE,
; FAR_ALIAS_TARGET, FAR_SEGMENT_FIELDS, FAR_SEGMENT_LOCATION, FAR_ENUM_TYPE_INFO: far entries
; (call and RETF) to the routines that give a symbol's parts, for the listing and the
; cross-reference file. FAR_IS_PUBLIC: zero flag clear when it is public. FAR_ENUM_TYPE_INFO: an
; enumeration's AX, its size code BL and debug type BP. A call of OUTERMOST_SEGMENT among them has
; no label: nothing calls it.
FAR_SYMBOL_NAME:	call	SYMBOL_NAME
	retf
FAR_SYMBOL_NAME_TEXT:	call	SYMBOL_NAME_TEXT
	retf
FAR_SYMBOL_KIND:	call	SYMBOL_KIND
	retf
FAR_IS_PUBLIC:	call	IS_PUBLIC_SYMBOL
	retf
FAR_LABEL_LOCATION:	call	LABEL_LOCATION
	retf
FAR_LABEL_DEFINED_HERE:	call	LABEL_DEFINED_HERE
	retf
FAR_SYMBOL_CURRENT_VALUE:	call	SYMBOL_CURRENT_VALUE
	retf
FAR_LOAD_EQUATE_VALUE:	call	LOAD_EQUATE_VALUE
	retf
FAR_TEXT_MACRO_VALUE:	call	TEXT_MACRO_VALUE
	retf
FAR_ALIAS_TARGET:	call	ALIAS_TARGET
	retf
	call	OUTERMOST_SEGMENT
	retf
FAR_SEGMENT_FIELDS:	call	SEGMENT_FIELDS
	retf
FAR_SEGMENT_LOCATION:	call	SEGMENT_LOCATION
	retf
FAR_ENUM_TYPE_INFO:	call	ENUM_TYPE_INFO
	retf
	db	0
CODE0	ends
C0F9B	segment byte public 'CODE'
	assume	cs:C0F9B
; FAR_REPORT_ERRORS: a far entry reporting the recorded errors (to the screen).
FAR_REPORT_ERRORS:	mov	si, offset PRINT_LINE_STUB
	mov	word ptr ds:[FATAL_EXIT_SP], sp
	call	far ptr REPORT_ERRORS
	clc
	retf
; PRINT_LINE_STUB: the near stub REPORT_ERRORS calls for each message (FAR_REPORT_ERRORS passes its
; offset).
PRINT_LINE_STUB	equ	$
	call	far ptr PRINT_MESSAGE_LINE
	ret
	db	0
C0F9B	ends
C1455	segment byte public 'CODE'
	assume	cs:C1455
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
	call	far ptr EXPAND_MESSAGE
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
	call	far ptr EXPAND_MESSAGE
@@4:	pop	ds
	pop	si
	jmp	EXPAND_MESSAGE
	db	0
C1455	ends
C1459	segment byte public 'CODE'
	assume	cs:C1459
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
	call	PRINT_TOTAL_COUNT
	mov	dx, FATAL_ERRORS_TEXT
	mov	cx, word ptr ds:[TOTAL_FATAL_ERRORS]
	call	PRINT_TOTAL_COUNT
	mov	dx, ERRORS_TEXT
	mov	cx, word ptr ds:[TOTAL_ERRORS]
	call	PRINT_TOTAL_COUNT
	mov	dx, WARNINGS_TEXT
	mov	cx, word ptr ds:[TOTAL_WARNINGS]
	call	PRINT_TOTAL_COUNT
	mov	dx, CRLF_TEXT
	call	PRINT
	jmp	short EXIT_PROGRAM
; PRINT_TOTAL_COUNT: the text DX and the number CX printed.
PRINT_TOTAL_COUNT:	push	cx
	call	PRINT
	mov	di, TOKEN_TABLE
	pop	cx
	call	PUT_DECIMAL_TEXT
	mov	dx, TOKEN_TABLE
	call	PRINT
	ret
; FATAL_OUT_OF_MEMORY: "**Fatal** Out of memory", and stop.
FATAL_OUT_OF_MEMORY:	mov	dx, MSG_FATAL_OUT_OF_MEMORY
; PRINT_AND_FAIL, EXIT_FAILURE: the message DX printed; exit code 2, and the exit.
PRINT_AND_FAIL:	call	PRINT
EXIT_FAILURE:	mov	byte ptr ds:[EXIT_CODE], 2
; EXIT_PROGRAM: the INT 18h vector given back (RESTORE_INT18), and the exit to DOS with the worst
; error level (EXIT_CODE, DOS_EXIT).
EXIT_PROGRAM:	mov	sp, word ptr ds:[EXIT_SP]
	call	RESTORE_INT18
	mov	al, byte ptr ds:[EXIT_CODE]
	retf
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
; CHECK_BREAK: when the break key was pressed (CHECK_CTRL_C), the assembly under way ended
; (FAR_ASSEMBLE_DONE) and the program left with exit code 3; else nothing. Far.
CHECK_BREAK:	call	far ptr CHECK_CTRL_C
	jae	@@2
	cmp	byte ptr ds:[ASSEMBLY_ACTIVE], 1
	jne	@@1
	call	far ptr FAR_ASSEMBLE_DONE
@@1:	mov	byte ptr ds:[EXIT_CODE], 3
	jmp	EXIT_PROGRAM
@@2:	retf
; ASSEMBLE_FILE_SETS: assemble each file of the command line's option sets in turn (from
; [FIRST_OPTION_SET]; a set starts with the word 1, its file entries of four zero-ended names each
; start where its word OPTSET_FILES points and end with a byte FFh). For each file,
; ASSEMBLE_FILE_ENTRY: the file's error and warning counts cleared, the heap set up afresh
; (FAR_HEAP_INIT) and the start-up code's paragraphs given to it, the source, object, listing and
; xref names copied out, the module name (the source's base name, 8 characters, no extension) made
; at MODULE_NAME, the set's flags, passes and symbol length taken, FAR_ASSEMBLE_INIT, the banner
; unless /t, the set's option texts applied (kind 1, the /d, /j, /p and /w lines, through
; FAR_ASSEMBLE_LINE; others, /i paths, through FAR_ADD_INCLUDE_PATH), FAR_ASSEMBLE, the errors and
; the file's summary printed, the totals added to, FAR_ASSEMBLE_DONE, and the object file deleted
; after an error (DELETE_OBJECT_FILE). A fatal error before the assembly (heap, ASSEMBLE_INIT or
; an option text) returns carry set and ends the loop.
ASSEMBLE_FILE_SETS:	les	di, dword ptr ds:[FIRST_OPTION_SET]
@@1:	cmp	word ptr es:[di], 1
	jne	@@3
	mov	si, word ptr es:[di+OPTSET_FILES]
@@2:	call	ASSEMBLE_FILE_ENTRY
	jb	@@3
	cmp	byte ptr es:[si], 0FFh
	jne	@@2
	inc	si
	mov	di, si
	jmp	@@1
@@3:	ret
; ASSEMBLE_FILE_ENTRY: one file of the option set ES:DI, its entry at ES:SI, assembled (see
; ASSEMBLE_FILE_SETS); nothing at the ending FFh. SI past the entry; carry when a fatal error came
; before the assembly.
ASSEMBLE_FILE_ENTRY:	cmp	byte ptr es:[si], 0FFh
	jne	@@1
	ret
@@1:	push	di
	push	es
	push	di
	push	es
	push	si
	mov	word ptr ds:[FILE_ERROR_COUNT], 0
	mov	word ptr ds:[FILE_WARNING_COUNT], 0
	mov	word ptr ds:[SOURCE_NAME_PTR], SOURCE_FILE_NAME
	mov	byte ptr ds:[DELETE_OBJECT_FILE], 0
	and	word ptr ds:[CONSOLE_FLAGS], not CONF_FILE_LINE_SHOWN
	mov	ax, word ptr ds:[FREE_MEMORY_SEGMENT]
	mov	cx, word ptr ds:[FREE_MEMORY_PARAS]
	mov	dx, word ptr es:[di+OPTSET_HEAP]
	call	far ptr FAR_HEAP_INIT
	jae	@@2
	pop	si
	pop	es
	pop	di
	push	si
	call	FATAL_EXIT_MESSAGE
	mov	al, 2
	call	NOTE_EXIT_CODE
	stc
	jmp	@@18
@@2:	mov	ax, word ptr ds:[STARTUP_CODE_SEGMENT]
	mov	dx, word ptr ds:[STARTUP_CODE_PARAS]
	call	far ptr FREE_BLOCK
	pop	si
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
	jne	@@3
	or	dh, 2
@@3:	cmp	word ptr ds:[LISTING_FILE_COUNT], 0
	jne	@@4
	or	dh, 1
@@4:	cmp	byte ptr ds:[LIST_FILE_NAME], 0
	je	@@5
	dec	word ptr ds:[LISTING_FILE_COUNT]
@@5:	push	es
	mov	ax, 300h
	call	far ptr FAR_ASSEMBLE_INIT
	pop	es
	mov	byte ptr ds:[ASSEMBLY_ACTIVE], 1
	jae	@@6
	call	FATAL_EXIT_MESSAGE
	mov	al, 2
	call	NOTE_EXIT_CODE
	stc
	jmp	@@16
@@6:	test	word ptr ds:[OPTION_FLAGS], OPTF_QUIET
	jne	@@7
	call	PRINT_BANNER
@@7:	pop	si
	pop	es
	pop	di
	push	di
	push	es
	push	si
	lea	si, [di+OPTSET_TEXT]
	push	es
	pop	ds
@@8:	cmp	si, word ptr es:[di+OPTSET_FILES]
	jae	@@11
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
	je	@@9
	mov	byte ptr ds:[OPTION_SWITCH_TEXT+1], 'I'
	call	far ptr FAR_ADD_INCLUDE_PATH
	jmp	short @@10
@@9:	mov	byte ptr ds:[OPTION_SWITCH_TEXT+1], 'D'
	mov	di, dx
	call	far ptr FAR_ASSEMBLE_LINE
@@10:	pop	si
	pop	di
	pop	es
	pop	ds
	jae	@@8
	mov	ax, ss
	mov	ds, ax
	mov	es, ax
	call	PRINT_FILE_SUMMARY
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
	jmp	short @@16
@@11:	mov	ax, ss
	mov	ds, ax
	mov	es, ax
	mov	byte ptr ds:[ASSEMBLY_FATAL], 0
	mov	bx, SOURCE_FILE_NAME
	mov	dx, OBJECT_FILE_NAME
	mov	si, LIST_FILE_NAME
	mov	di, XREF_FILE_NAME
	cmp	byte ptr [si], 0
	jne	@@12
	mov	byte ptr [di], 0
@@12:	mov	cx, MODULE_NAME
	call	far ptr FAR_ASSEMBLE
	jae	@@13
	mov	byte ptr ds:[ASSEMBLY_FATAL], 1
	mov	byte ptr ds:[ASSEMBLY_FAILED], 1	; (*1)
@@13:	call	PRINT_FILE_SUMMARY
	cmp	byte ptr ds:[ASSEMBLY_FATAL], 1
	jne	@@14
	call	PRINT_BANNER
	call	FATAL_EXIT_MESSAGE
	inc	word ptr ds:[TOTAL_FATAL_ERRORS]
@@14:	test	word ptr ds:[CONSOLE_FLAGS], CONF_FILE_LINE_SHOWN
	je	@@15
	mov	dx, CRLF_TEXT
	call	PRINT
@@15:	inc	word ptr ds:[FILES_ASSEMBLED]
	mov	ax, word ptr ds:[FILE_ERROR_COUNT]
	add	word ptr ds:[TOTAL_ERRORS], ax
	mov	ax, word ptr ds:[FILE_WARNING_COUNT]
	add	word ptr ds:[TOTAL_WARNINGS], ax
	clc
@@16:	pushf
	call	far ptr FAR_ASSEMBLE_DONE
	mov	byte ptr ds:[ASSEMBLY_ACTIVE], 0
	call	far ptr FAR_NULL_RETF
	cmp	byte ptr ds:[DELETE_OBJECT_FILE], 1
	jne	@@17
	mov	dx, OBJECT_FILE_NAME
	call	far ptr DOS_DELETE
@@17:	popf
@@18:	pop	si
	pop	es
	pop	di
	mov	word ptr ds:[SOURCE_NAME_PTR], 0
	ret
; PRINT_FILE_SUMMARY: the errors of the file just assembled (FAR_REPORT_ERRORS), then, when its
; "Assembling file" line was printed, how many errors and warnings, how many passes, and the
; memory left (in bytes below 64K, else in K).
PRINT_FILE_SUMMARY:	call	far ptr FAR_REPORT_ERRORS
	test	word ptr ds:[CONSOLE_FLAGS], CONF_FILE_LINE_SHOWN
	je	@@3
	mov	dx, ERROR_MESSAGES_TEXT
	call	PRINT
	mov	cx, word ptr ds:[FILE_ERROR_COUNT]
	call	PRINT_COUNT_OR_NONE
	mov	dx, WARNING_MESSAGES_TEXT	; (*3)
	call	PRINT
	mov	cx, word ptr ds:[FILE_WARNING_COUNT]
	call	PRINT_COUNT_OR_NONE
	mov	dx, PASSES_TEXT	; (*4)
	call	PRINT
	mov	cx, word ptr ds:[MAX_PASSES]
	sub	cx, word ptr ds:[PASSES_LEFT]
	call	PRINT_COUNT_OR_NONE
	mov	dx, REMAINING_MEMORY_TEXT	; (*5)
	call	PRINT
	call	far ptr FAR_FREE_ALL_POOLS
	cmp	ax, 0FFFh
	ja	@@1
	mov	cl, 4
	shl	ax, cl
	mov	dx, BYTES_TEXT
	jmp	short @@2
@@1:	mov	cl, 6
	shr	ax, cl
	mov	dx, KB_TEXT
@@2:	push	dx
	mov	cx, ax
	mov	di, ds
	mov	es, di
	mov	di, LIST_FILE_NAME
	mov	dx, di
	call	PUT_DECIMAL_TEXT
	call	PRINT
	pop	dx
	call	PRINT
@@3:	ret
; PRINT_COUNT_OR_NONE: the number CX printed, "None" for 0.
PRINT_COUNT_OR_NONE:	jcxz	@@1
	mov	dx, ds
	mov	es, dx
	mov	di, LIST_FILE_NAME
	mov	dx, di
	call	PUT_DECIMAL_TEXT
	call	PRINT
	ret
@@1:	mov	dx, NONE_TEXT
	call	PRINT
	ret
; PRINT_MESSAGE_LINE: the banner and file line (PRINT_BANNER, each once), the message BX expanded
; (EXPAND_MESSAGE, into TOKEN_TABLE), a new line; far. CX says what it counts: -1 nothing; bit 15
; set a warning (FILE_WARNING_COUNT); otherwise an error: exit code at least 1, FILE_ERROR_COUNT
; one more, and DELETE_OBJECT_FILE set unless it is E_CANT_LOCATE_FILE. REPORT_ERRORS reaches it
; through the near stub PRINT_LINE_STUB (FAR_REPORT_ERRORS passes that stub's offset).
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
	test	cx, ERRF_WARNING
	je	@@2
	inc	word ptr ds:[FILE_WARNING_COUNT]
@@1:	clc
	pop	es
	retf
@@2:	mov	al, 1
	call	NOTE_EXIT_CODE
	inc	word ptr ds:[FILE_ERROR_COUNT]
	and	cx, ERRF_NUMBER
	cmp	cx, E_CANT_LOCATE_FILE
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
	call	PUT_DECIMAL_TEXT_DIGIT
	mov	si, 3E8h
	call	PUT_DECIMAL_TEXT_DIGIT
	mov	si, 64h
	call	PUT_DECIMAL_TEXT_DIGIT
	mov	si, 0Ah
	call	PUT_DECIMAL_TEXT_DIGIT
	mov	si, 1
	mov	ah, 0FFh
	call	PUT_DECIMAL_TEXT_DIGIT
	xor	al, al
	stosb
	pop	di
	pop	si
	pop	ax
	ret
; PUT_DECIMAL_TEXT_DIGIT: the digit of CX for the power of ten SI, which is taken off CX, at
; ES:DI. A digit equal to AH is left out: AH is "0" until a digit was written, then 0FFh.
PUT_DECIMAL_TEXT_DIGIT:	mov	al, '0'-1
@@1:	inc	al
	sub	cx, si
	jae	@@1
	add	cx, si
	cmp	al, ah
	je	@@2
	mov	ah, 0FFh
	stosb
@@2:	ret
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
	call	far ptr CHECK_BREAK
	pop	di
	ret
; NOTE_EXIT_CODE: raise the exit code (EXIT_CODE) to AL.
NOTE_EXIT_CODE:	cmp	al, byte ptr ds:[EXIT_CODE]
	jbe	@@1
	mov	byte ptr ds:[EXIT_CODE], al
@@1:	ret
; FATAL_EXIT_MESSAGE: the message of the fatal error FATAL_ERROR_CODE printed (FATAL_MESSAGE_TABLE;
; a code of 0Eh or more takes entry 0); the exit code raised to 2; carry set.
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
; PRINT_BANNER: the banner and copyright, once (CONF_BANNER_SHOWN); then, once for each file
; (CONF_FILE_LINE_SHOWN) and only while a file is being assembled (SOURCE_NAME_PTR), "Assembling
; file:" with the source's name, and " to " the object file's name when that is not empty and
; differs from the source's before the "." (MATCH_PREFIX).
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
; RESTORE_INT18: the INT 18h vector put back from SAVED_INT18_VECTOR (DOS function 25h).
RESTORE_INT18:	push	ds
	lds	dx, dword ptr ds:[SAVED_INT18_VECTOR]
	mov	al, 18h
	mov	ah, FN_SET_VECTOR
	int	21h
	cld
	pop	ds
	ret
; INT18_HANDLER: TASM's INT 18h handler (HOOK_INT18 points INT 18h at it): an `int 18h` followed by
; a byte n would jump to the near routine whose address is the word 2n bytes before
; INT18_TABLE+100h, which must return far to the byte after n. Nothing in TASM issues int 18h, and
; the table holds only 256 NOP bytes (90h), so the handler is never used.
INT18_HANDLER:	sti
	push	bx
	push	bp
	mov	bp, sp
	push	es
	mov	bx, word ptr [bp+4]
	xchg	word ptr [bp+6], bx
	xchg	word ptr [bp+8], bx
	xchg	word ptr [bp+2], bx
	mov	word ptr [bp+4], bx
	les	bx, dword ptr [bp+6]
	inc	word ptr [bp+6]
	mov	bl, byte ptr es:[bx]
	mov	bh, 0
	shl	bx, 1
	neg	bx
	mov	bx, word ptr cs:[bx+INT18_TABLE+0FEh]
	xchg	word ptr [bp+4], bx
	pop	es
	pop	bp
	popf
	ret
	nop
INT18_TABLE	db	256 dup (90h)
MSG_INVALID_COMMAND_LINE	db	'**Fatal** Invalid command line', 0Dh, 0Ah, 0
MSG_BAD_SWITCH	db	'**Fatal** Bad switch: ', 0
	db	0Dh, 0Ah, 0
MSG_MISSING_SWITCH	db	'**Fatal** Missing switch character', 0Dh, 0Ah, 0
MSG_INVALID_NUMBER	db	'**Fatal** Invalid number after ', 0
MSG_INVALID_ARGUMENT	db	'**Fatal** Invalid argument after ', 0
MSG_CANT_FIND_AT_FILE	db	"**Fatal** Can't find @file ", 0
HELP_TEXT	db	'Syntax:  TASM [options] source [,object] [,listing] [,xref]', 0Dh, 0Ah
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
	db	'/uxxxx        Set version emulation, version xxxx', 0Dh, 0Ah
	db	'/w0,/w1,/w2   Set warning level: w0=none, w1=w2=warnings on', 0Dh, 0Ah
	db	'/w-xxx,/w+xxx Disable (-) or enable (+) warning xxx', 0Dh, 0Ah
	db	'/x            Include false conditionals in listing', 0Dh, 0Ah
	db	'/z            Display source line with error message', 0Dh, 0Ah
	db	'/zi,/zd,/zn   Debug info: zi=full, zd=line numbers only, zn=none', 0
; START_PROGRAM: the program after the start-up code, which calls it with the command tail at
; DX:AX, TASM's own path at DI:CX (DI 0 before DOS 3) and the free memory from the segment BX up
; to SI. The command line is parsed; without a source file the banner and the help are printed;
; when it is wrong, "Invalid command line". Else the paragraphs the option sets use are taken off
; the free memory, those of the start-up code (from MSG_INVALID_COMMAND_LINE to STARTUP_CODE_END)
; noted for each file's heap, and PRINT_TOTALS assembles the files. AL = the exit code; far.
START_PROGRAM:	mov	word ptr ds:[COMMAND_TAIL_PTR], ax
	mov	word ptr ds:[COMMAND_TAIL_SEGMENT], dx
	mov	word ptr ds:[PROGRAM_PATH_OFFSET], cx
	mov	word ptr ds:[PROGRAM_PATH_SEGMENT], di
	sub	si, bx
	mov	word ptr ds:[FREE_MEMORY_SEGMENT], bx
	mov	word ptr ds:[FREE_MEMORY_PARAS], si
	push	ss
	pop	es
	mov	word ptr ds:[EXIT_SP], sp
	mov	di, EXIT_CODE
	mov	cx, 21h
	xor	al, al
	rep stosb
	call	RESPONSE_INIT
	call	HOOK_INT18
	call	OPTION_SETS_INIT
	call	PARSE_COMMAND_LINE
	jb	@@2
	cmp	word ptr ds:[SOURCE_FILE_COUNT], 0
	je	@@1
	mov	cl, 4
	mov	ax, word ptr ds:[OPTION_BLOCK_END]
	sub	ax, word ptr ds:[FIRST_OPTION_SET]
	add	ax, 12h
	shr	ax, cl
	add	word ptr ds:[FREE_MEMORY_SEGMENT], ax
	sub	word ptr ds:[FREE_MEMORY_PARAS], ax
	mov	ax, offset MSG_INVALID_COMMAND_LINE
	add	ax, 0Fh
	shr	ax, cl
	mov	bx, offset STARTUP_CODE_END
	shr	bx, cl
	sub	bx, ax
	mov	cx, cs
	add	ax, cx
	mov	word ptr ds:[STARTUP_CODE_SEGMENT], ax
	mov	word ptr ds:[STARTUP_CODE_PARAS], bx
	jmp	PRINT_TOTALS
@@1:	call	PRINT_BANNER
	mov	dx, offset HELP_TEXT
	call	PRINT_CS
	jmp	EXIT_PROGRAM
@@2:	call	PRINT_BANNER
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
; IS_SWITCH_CHAR: zero flag when AL is "-" or "/" (the one used is noted at SWITCH_CHAR).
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
; DEFAULT_OPTIONS: TASM.CFG read (READ_CONFIG), then the file name patterns PARSE_COMMAND_LINE
; starts a set of files with: the object file's "*" (STAR_NAME, in NAME_BUFFER), the listing's and
; the cross-reference file's empty (TEXT_BUFFER, NUMBER_BUFFER).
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
READ_ARG_TEXT	label	near
	mov	di, word ptr ds:[ARG_TEXT_DEST]
@@4:	call	PEEK_ARG_CHAR
	cmp	al, ' '
	jbe	@@5
	cmp	al, ','
	je	@@5
	call	NEXT_ARG_CHAR
	stosb
	jmp	@@4
@@5:	cmp	di, word ptr ds:[ARG_TEXT_DEST]
	je	@@6
	mov	byte ptr es:[di], 0
	xor	al, al
	ret
@@6:	xor	al, al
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
OPTION_SETS_INIT:	mov	ax, word ptr ds:[FREE_MEMORY_SEGMENT]
	mov	word ptr ds:[CURRENT_OPTION_SET+2], ax
	mov	word ptr ds:[FIRST_OPTION_SET+2], ax
	xor	ax, ax
	mov	word ptr ds:[CURRENT_OPTION_SET], ax
	mov	word ptr ds:[FIRST_OPTION_SET], ax
	mov	word ptr ds:[OPTION_BLOCK_LIMIT], 0FFFFh
	mov	ax, word ptr ds:[FREE_MEMORY_PARAS]
	cmp	ax, 1000h
	jae	@@1
	mov	cl, 4
	shl	ax, cl
	mov	word ptr ds:[OPTION_BLOCK_LIMIT], ax
@@1:	ret
; START_FILE_SET: a new option set begun at [CURRENT_OPTION_SET]: its 16-byte header of defaults,
; and
; [OPTION_BLOCK_END] past it (out of memory when [OPTION_BLOCK_LIMIT] is reached).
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
; ADD_FILE_NAMES: the object, listing and xref names stored at DI in the option sets' block
; (OPTION_ROOM), and [LISTING_FILE_COUNT] one more when a listing name is given.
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
; [set+OPTSET_TEXT_END] (OPTION_ROOM): after the texts ADD_OPTION_TEXT added earlier, but ahead of
; any /i paths from TASM.CFG, which ADD_OPTION_STRING keeps between [set+OPTSET_TEXT_END] and
; [set+OPTSET_FILES]; [set+OPTSET_TEXT_END] moved past it, and [set+OPTSET_FILES], where the set's
; file names start, moved up as much. AL is the text's kind: 1 for a line assembled before the
; source (/d, /j, /p, /w), 0 for an include path (/i).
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
; [set+OPTSET_FILES], after its option text (ADD_OPTION_TEXT inserts at [set+OPTSET_TEXT_END]); used
; for an /i path read from the configuration file (READING_CONFIG_FILE set).
ADD_OPTION_STRING	label	near
	push	es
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
; PARSE_COMMAND_LINE: the arguments: options, and the files (source, object, listing, xref), one
; PARSE_FILE_ARGS for each set of them, a ";" between two sets, with TASM.CFG first and @files on
; the way; carry when an argument does not fit.
PARSE_COMMAND_LINE:	mov	byte ptr ds:[LINE_BUFFER], 0
	call	START_FILE_SET
	call	DEFAULT_OPTIONS
@@1:	call	SKIP_TO_NEXT_ARG
	cmp	ax, 0
	je	@@3
	call	PARSE_FILE_ARGS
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
; PARSE_FILE_ARGS: the files of one set: the sources, joined by "+", then the object file, the
; listing and the cross-reference file; the three output names are then made for each source in
; the set (MAKE_OUTPUT_NAMES) and put after it in its entry (ADD_FILE_NAMES). Carry without a
; source.
PARSE_FILE_ARGS:	call	PARSE_SOURCE_ARG
	jb	@@4
	call	SKIP_TO_NEXT_ARG
	cmp	ax, 3
	jne	@@1
	cmp	byte ptr ds:[ARG_DELIMITER], '+'
	jne	@@1
	call	SKIP_TO_ARG
	jmp	PARSE_FILE_ARGS
@@1:	call	PARSE_OBJECT_ARG
	call	PARSE_LISTING_ARG
	call	PARSE_XREF_ARG
	les	di, dword ptr ds:[CURRENT_OPTION_SET]
	mov	di, word ptr ds:[OPTION_BLOCK_END]
	lds	si, dword ptr ds:[CURRENT_OPTION_SET]
	mov	si, word ptr [si+OPTSET_FILES]
@@2:	push	ss
	pop	es
	mov	di, SOURCE_FILE_NAME
	call	COPY_STRING_Z
	push	si
	push	ss
	pop	ds
	call	MAKE_OUTPUT_NAMES
	pop	di
	call	ADD_FILE_NAMES
	cmp	di, word ptr ds:[OPTION_BLOCK_END]
	jae	@@3
	mov	ds, word ptr ds:[CURRENT_OPTION_SET+2]
	mov	si, di
	jmp	@@2
@@3:	mov	ax, ss
	mov	ds, ax
	mov	es, ax
	clc
@@4:	ret
; PARSE_SOURCE_ARG: a source file argument, with .ASM when it has no extension, added to the set
; (ADD_SOURCE_ARG); carry when the next argument is not a name.
PARSE_SOURCE_ARG:	call	SKIP_TO_NEXT_ARG
	cmp	ax, 1
	jne	@@1
	mov	word ptr ds:[ARG_TEXT_DEST], LINE_BUFFER
	call	SKIP_TO_ARG
	mov	si, EXT_ASM
	mov	di, LINE_BUFFER
	call	DEFAULT_EXTENSION
	call	ADD_SOURCE_ARG
	clc
	ret
@@1:	stc
	ret
; PARSE_OBJECT_ARG: the object file argument, after an optional ",", into NAME_BUFFER; "*" (the
; source's name) when it is left out.
PARSE_OBJECT_ARG:	mov	word ptr ds:[ARG_TEXT_DEST], NAME_BUFFER
	call	SKIP_TO_NEXT_ARG
	cmp	ax, 3
	jne	@@1
	cmp	byte ptr ds:[ARG_DELIMITER], ','
	jne	@@1
	call	SKIP_TO_ARG
@@1:	call	READ_FILE_NAME_ARG
	cmp	byte ptr ds:[NAME_BUFFER], 0
	jne	@@2
	mov	si, STAR_NAME
	mov	di, NAME_BUFFER
	call	COPY_STRING_KEEP
	clc
	ret
@@2:	clc
	ret
; PARSE_LISTING_ARG: the listing argument, after an optional ",", into TEXT_BUFFER; when it is
; left out, DEFAULT_LIST_NAME after a ",", else nothing.
PARSE_LISTING_ARG:	mov	word ptr ds:[ARG_DEFAULT_NAME], 0
	mov	word ptr ds:[ARG_TEXT_DEST], TEXT_BUFFER
	call	SKIP_TO_NEXT_ARG
	cmp	ax, 3
	jne	@@1
	cmp	byte ptr ds:[ARG_DELIMITER], ','
	jne	@@1
	call	SKIP_TO_ARG
	mov	word ptr ds:[ARG_DEFAULT_NAME], DEFAULT_LIST_NAME
@@1:	call	SKIP_TO_NEXT_ARG
	cmp	ax, 1
	jne	@@2
	call	READ_FILE_NAME_ARG
	clc
	ret
@@2:	mov	si, word ptr ds:[ARG_DEFAULT_NAME]
	or	si, si
	je	@@3
	mov	di, TEXT_BUFFER
	call	COPY_STRING_KEEP
@@3:	clc
	ret
; PARSE_XREF_ARG: the cross-reference file argument, after an optional ",", into NUMBER_BUFFER;
; when it is left out, "*.XRF" after a ",", else nothing. A name or a "," turns on the
; cross-reference information (SET_CREF_OPTION).
PARSE_XREF_ARG:	mov	word ptr ds:[ARG_DEFAULT_NAME], 0
	mov	word ptr ds:[ARG_TEXT_DEST], NUMBER_BUFFER
	call	SKIP_TO_NEXT_ARG
	cmp	ax, 3
	jne	@@1
	cmp	byte ptr ds:[ARG_DELIMITER], ','
	jne	@@1
	call	SKIP_TO_ARG
	call	SET_CREF_OPTION
	mov	word ptr ds:[ARG_DEFAULT_NAME], STAR_XRF_NAME
@@1:	call	SKIP_TO_NEXT_ARG
	cmp	ax, 1
	je	@@2
	mov	si, word ptr ds:[ARG_DEFAULT_NAME]
	or	si, si
	je	PARSE_XREF_ARG_RET
	mov	di, NUMBER_BUFFER
	call	COPY_STRING_KEEP
	jmp	short SET_CREF_OPTION
@@2:	call	READ_FILE_NAME_ARG
; SET_CREF_OPTION: OPTF_CREF_IN_LISTING set in the current option set; carry clear.
SET_CREF_OPTION:	push	es
	les	di, dword ptr ds:[CURRENT_OPTION_SET]
	or	word ptr es:[di+OPTSET_FLAGS], OPTF_CREF_IN_LISTING
	pop	es
PARSE_XREF_ARG_RET:	clc
	ret
; READ_FILE_NAME_ARG: the next argument, when it is a name, read to where ARG_TEXT_DEST points,
; else an empty string put there; carry clear.
READ_FILE_NAME_ARG:	call	SKIP_TO_NEXT_ARG
	cmp	ax, 1
	jne	@@1
	call	SKIP_TO_ARG
	clc
	ret
@@1:	mov	di, word ptr ds:[ARG_TEXT_DEST]
	mov	byte ptr [di], 0
	clc
	ret
; ADD_SOURCE_ARG: the source named at LINE_BUFFER added to the set, or all the files it stands for
; when it has a "?" or "*"; LINE_BUFFER is then empty.
ADD_SOURCE_ARG:	mov	si, LINE_BUFFER
	call	HAS_WILDCARD
	jne	@@1
	call	ADD_WILDCARD_SOURCES
	mov	byte ptr ds:[LINE_BUFFER], 0
	ret
@@1:	cmp	byte ptr [si], 0
	je	@@2
	mov	si, LINE_BUFFER
	mov	di, SOURCE_FILE_NAME
	call	COPY_STRING_KEEP
	call	ADD_SOURCE_ONLY
@@2:	mov	byte ptr ds:[LINE_BUFFER], 0
	ret
; ADD_WILDCARD_SOURCES: each file that the name at LINE_BUFFER stands for (FIND_FIRST, FIND_NEXT),
; with its directory, added to the set.
ADD_WILDCARD_SOURCES:	mov	si, LINE_BUFFER
	mov	di, SOURCE_FILE_NAME
	call	COPY_STRING_KEEP
	mov	dx, LINE_BUFFER
	mov	di, FIND_DATA	; (*1)
	xor	cx, cx
	call	far ptr FIND_FIRST
	jb	@@2
@@1:	push	si
	mov	si, SOURCE_FILE_NAME
	call	FILE_NAME_PART
	mov	di, si
	mov	si, FOUND_NAME
	call	COPY_STRING_KEEP
	call	ADD_SOURCE_ONLY
	pop	si
	jb	@@2
	mov	di, FIND_DATA
	call	far ptr FIND_NEXT
	jae	@@1
@@2:	clc
	ret
; ADD_SOURCE_ONLY: the source SOURCE_FILE_NAME added to the set (ADD_SOURCE_NAME), its output
; names still empty.
ADD_SOURCE_ONLY:	mov	byte ptr ds:[OBJECT_FILE_NAME], 0
	mov	byte ptr ds:[LIST_FILE_NAME], 0
	mov	byte ptr ds:[XREF_FILE_NAME], 0
	call	ADD_SOURCE_NAME
	ret
; MAKE_OUTPUT_NAMES: OBJECT_FILE_NAME, LIST_FILE_NAME and XREF_FILE_NAME made for the source
; SOURCE_FILE_NAME from the arguments (NAME_BUFFER, TEXT_BUFFER, NUMBER_BUFFER): a directory gets
; "*", "*" becomes the source's name (MAKE_FILE_NAME), and the usual extensions are added. "NUL"
; makes the object or cross-reference name empty; the listing's name is looked at too, but nothing
; is done with the answer.
MAKE_OUTPUT_NAMES:	mov	si, NAME_BUFFER
	call	ADD_STAR_TO_DIRECTORY
	mov	si, NAME_BUFFER
	mov	di, OBJECT_FILE_NAME
	mov	bx, SOURCE_FILE_NAME
	call	MAKE_FILE_NAME
	mov	si, EXT_OBJ
	mov	di, OBJECT_FILE_NAME
	call	DEFAULT_EXTENSION
	mov	si, OBJECT_FILE_NAME
	call	IS_NUL_NAME
	jne	@@1
	mov	byte ptr ds:[OBJECT_FILE_NAME], 0
@@1:	mov	si, TEXT_BUFFER
	call	ADD_STAR_TO_DIRECTORY
	mov	si, TEXT_BUFFER
	mov	di, LIST_FILE_NAME
	mov	bx, SOURCE_FILE_NAME
	call	MAKE_FILE_NAME
	mov	si, EXT_LST
	mov	di, LIST_FILE_NAME
	call	DEFAULT_EXTENSION
	mov	si, LIST_FILE_NAME
	call	IS_NUL_NAME
	mov	si, NUMBER_BUFFER
	call	ADD_STAR_TO_DIRECTORY
	mov	si, NUMBER_BUFFER
	mov	di, XREF_FILE_NAME
	mov	bx, SOURCE_FILE_NAME
	call	MAKE_FILE_NAME
	mov	si, EXT_XRF
	mov	di, XREF_FILE_NAME
	call	DEFAULT_EXTENSION
	mov	si, XREF_FILE_NAME
	call	IS_NUL_NAME
	jne	@@2
	mov	byte ptr ds:[XREF_FILE_NAME], 0
@@2:	ret
; ADD_STAR_TO_DIRECTORY: "*" added to the name at SI when it names a directory
; (IS_DIRECTORY_NAME), after a "\" when it does not end in one or in ":".
ADD_STAR_TO_DIRECTORY:	push	si
	call	IS_DIRECTORY_NAME
	pop	si
	jne	@@2
	xor	al, al
	call	FIND_CHAR
	dec	si
	lodsb
	call	IS_PATH_SEPARATOR
	je	@@1
	mov	byte ptr [si], '\'
	inc	si
@@1:	mov	byte ptr [si], '*'
	inc	si
	mov	byte ptr [si], 0
@@2:	ret
; IS_NUL_NAME: zero flag when the name at SI is "NUL", alone or with an extension, in any case.
IS_NUL_NAME:	push	si
	mov	di, NUL_NAME
@@1:	lodsb
	cmp	byte ptr [di], 0
	je	@@2
	call	TO_UPPER
	cmp	al, byte ptr [di]
	jne	@@3
	inc	di
	jmp	@@1
@@2:	and	al, al
	je	@@3
	cmp	al, '.'
@@3:	pop	si
	ret
; RESPONSE_INIT: the argument reader starts at the command tail (ARG_POINTER), with no @file open,
; no character read ahead, and an empty stack of @files (RESPONSE_STACK_TOP).
RESPONSE_INIT:	mov	ax, word ptr ds:[COMMAND_TAIL_PTR]
	mov	word ptr ds:[ARG_POINTER], ax
	mov	ax, word ptr ds:[COMMAND_TAIL_SEGMENT]
	mov	word ptr ds:[ARG_POINTER+2], ax
	xor	ax, ax
	mov	word ptr ds:[RESPONSE_HANDLE], ax
	mov	byte ptr ds:[PEEKED_ARG_CHAR], al
	mov	word ptr ds:[RESPONSE_STACK_TOP], RESPONSE_STACK_BASE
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
	mov	ax, word ptr ds:[PROGRAM_PATH_SEGMENT]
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
	mov	dx, offset MSG_CANT_FIND_AT_FILE
	call	PRINT_CS
	mov	dx, SOURCE_FILE_NAME
	call	PRINT
	mov	dx, CRLF_TEXT
	jmp	PRINT_AND_FAIL
; READ_RESPONSE_BLOCK, END_RESPONSE_FILE: the next 200h bytes of the current @file read to
; TOKEN_TABLE (ARG_POINTER set there, RESPONSE_BUFFER_END after them, a zero after a short read; a
; read error is "Can't find @file"). END_RESPONSE_FILE: at an @file's end, the file closed
; (READING_CONFIG_FILE cleared) and the reader it interrupted popped from RESPONSE_STACK_TOP: an
; enclosing @file (seeked back and read again) or the command line (ARG_POINTER). Zero flag set when
; no @file was open (the end of the arguments), clear after going back to the command line; after
; going back to an @file the flags are READ_RESPONSE_BLOCK's: clear after a short read, but set
; after a full 200h-byte read, so NEXT_ARG_CHAR then returns 0 as if the arguments had ended (bug
; (seen by running): when 200h or more bytes of the enclosing @file follow a nested @file, the
; parser stops there if it was between arguments, and the rest of the enclosing file is never read).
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
@@2:	cmp	si, TOKEN_TABLE+200h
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
	cmp	si, TOKEN_TABLE+200h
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
; PEEK_ARG_CHAR: the next character of the arguments, without taking it (PEEKED_ARG_CHAR holds it).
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
; HOOK_INT18, HOOK_CTRL_C, RESTORE_INT18: the INT 18h vector saved (SAVED_INT18_VECTOR) and pointed
; at INT18_HANDLER; INT 23h pointed at CTRL_C_HANDLER; INT 18h given back at the exit.
HOOK_INT18:	push	es
	mov	ax, FN_GET_VECTOR*256+18h
	int	21h
	mov	word ptr ds:[SAVED_INT18_VECTOR], bx
	mov	word ptr ds:[SAVED_INT18_VECTOR+2], es
	push	ds
	push	cs
	pop	ds
	mov	dx, offset INT18_HANDLER
	mov	ax, FN_SET_VECTOR*256+18h
	int	21h
	cld
	pop	ds
	pop	es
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
OPTIONS	dw	OPT_BAD_SWITCH
	db	25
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
	db	'u'
	dw	OPT_U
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
	mov	dx, offset HELP_TEXT
	call	PRINT_CS
	stc
	ret
; OPT_I: the option /i: include path.
OPT_I:	jmp	OPT_I_PATH
; OPT_J: the option /j: jam in a directive.
OPT_J:	mov	al, 0
	jmp	OPT_DJ_TEXT
; OPT_K: the option /k: /kh# puts the hash table capacity # in the set's OPTSET_HASH (default 1FFFh;
; passed in BX to FAR_ASSEMBLE_INIT); /ks# puts # times 40h in the set's OPTSET_HEAP (passed in DX
; to FAR_HEAP_INIT, which HEAP_INIT does not use); another letter is "Bad switch", a bad number
; "Invalid number after".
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
	jmp	SET_OPTION_FLAGS
@@1:	call	NEXT_ARG_CHAR
	mov	ax, OPTF_PHAR_LAP
	jmp	SET_OPTION_FLAGS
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
; OPT_U: the option /u: the version to emulate (/uxxxx).
OPT_U:	jmp	OPT_U_VERSION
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
; OPT_Z_LETTER: the letter after /z (kept at OPTION_SWITCH_TEXT+2 for messages): /zd sets
; OPTF_LINE_NUMBERS, /zi OPTF_LINE_NUMBERS and OPTF_SYMBOLS (full debug information), /zz
; OPTF_SYMBOLS (not on the help screen), /zn clears both; any other letter is "Bad switch"
; (ERROR_BAD_SWITCH_ARG). Reached only from OPT_Z.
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
	cmp	al, 'n'
	je	@@4
	jmp	short ERROR_BAD_SWITCH_ARG
@@1:	mov	ax, OPTF_LINE_NUMBERS
	jmp	short SET_OPTION_FLAGS
@@2:	mov	ax, OPTF_LINE_NUMBERS+OPTF_SYMBOLS
	jmp	short SET_OPTION_FLAGS
@@3:	mov	ax, OPTF_SYMBOLS
	jmp	short SET_OPTION_FLAGS
@@4:	mov	bx, not (OPTF_LINE_NUMBERS+OPTF_SYMBOLS)
	xor	ax, ax
	jmp	short MERGE_OPTION_FLAGS
; ERROR_INVALID_NUMBER_ARG: "**Fatal** Invalid number after" the switch.
ERROR_INVALID_NUMBER_ARG	label	near
	mov	dx, offset MSG_INVALID_NUMBER
	mov	si, OPTION_SWITCH_TEXT
	jmp	ARG_ERROR
; ERROR_BAD_SWITCH_ARG: "**Fatal** Bad switch:" the switch.
ERROR_BAD_SWITCH_ARG	label	near
	mov	dx, offset MSG_BAD_SWITCH
	mov	si, OPTION_SWITCH_TEXT
	jmp	ARG_ERROR
; SET_OPTION_FLAGS, MERGE_OPTION_FLAGS: the current option set's flags (CURRENT_OPTION_SET+2) given
; the bits AX (or kept under the mask BX, then given AX).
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
OPT_D_EMPTY_RET:	ret
; OPT_U_VERSION: the text after /u, 4 characters at most, put after "VERSION " (VERSION_ID_TEXT),
; and the VERSION line added to the option texts, to be assembled before the source; "Invalid
; argument" when it is longer.
OPT_U_VERSION:	mov	si, VERSION_TEXT
	mov	di, VERSION_ID_TEXT
@@1:	push	si
	call	PEEK_ARG_CHAR
	call	IS_ARG_SEPARATOR
	je	@@2
	call	NEXT_ARG_CHAR
	pop	si
	cmp	di, VERSION_ID_END
	je	@@3
	stosb
	jmp	@@1
@@2:	pop	si
	jmp	short OPT_TEXT_END
@@3:	mov	dx, offset MSG_INVALID_ARGUMENT
	mov	si, OPTION_SWITCH_TEXT
	jmp	ARG_ERROR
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
	cmp	di, WARN_CLASS_END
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
OPT_TEXT_END:	mov	ax, CR
	stosw
	mov	al, 1
	call	ADD_OPTION_TEXT
	clc
	ret
STARTUP_CODE_END	equ	$
C1459	ends
	end
