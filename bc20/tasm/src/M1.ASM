; M1.ASM: the program around the assembler: the command line, the messages on the screen, the exit.
; start sets up the stack and memory, reads TASM.CFG and the command line (PARSE_COMMAND_LINE,
; FIND_OPTION and the OPT_ routines, @files), and ASSEMBLE_FILE_SETS assembles each source named,
; printing what is wrong (PRINT_MESSAGE_LINE) and the totals (PRINT_TOTALS). A set of options and
; file names, up to a ";" on the command line, is kept in OPTSET_ records. The FAR_ routines at the
; front are far entries to near routines of CODE0, for the modules of the other segments.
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
	public	WRITE_OUT_LINE_NEAR, FAR_SYMBOL_NAME, FAR_SYMBOL_NAME_TEXT, FAR_SYMBOL_KIND
	public	FAR_LABEL_LOCATION, FAR_LABEL_DEFINED_HERE, FAR_SYMBOL_CURRENT_VALUE, FAR_LOAD_EQUATE_VALUE
	public	FAR_TEXT_MACRO_VALUE, FAR_ALIAS_TARGET, FAR_SEGMENT_FIELDS, FAR_SEGMENT_LOCATION
	public	FAR_FOR_EACH_STRUC_MEMBER, FAR_FOR_EACH_RECORD_FIELD, FAR_FOR_EACH_SYMBOL
	public	FAR_WRITE_OPERAND_TEXT, FAR_RESET_OPERANDS, HEAP_FREE_PARAS, OMF_BEGIN_RECORD
	public	EXPAND_MESSAGE
; routines of the other modules
	extrn	FOR_EACH_SYMBOL:near, SYMBOL_NAME:near, SYMBOL_NAME_TEXT:near, SYMBOL_KIND:near
	extrn	FOR_EACH_STRUC_MEMBER:near, FOR_EACH_RECORD_FIELD:near, LABEL_DEFINED_HERE:near
	extrn	LABEL_LOCATION:near, SEGMENT_FIELDS:near, SEGMENT_LOCATION:near, LOAD_EQUATE_VALUE:near
	extrn	ALIAS_TARGET:near, TEXT_MACRO_VALUE:near, SYMBOL_CURRENT_VALUE:near, RESET_OPERANDS:near
	extrn	WRITE_OPERAND_TEXT:near, ASSEMBLE_INIT:near, ASSEMBLE_DONE:near, ASSEMBLE:near
	extrn	ADD_INCLUDE_PATH_DX:near, ASSEMBLE_LINE:near, FREE_ALL_POOLS:near, REPORT_ERRORS:near
	extrn	OUTERMOST_SEGMENT:near
	extrn	FREE_BLOCK:far, DOS_INIT:far, DOS_EXIT:far, DOS_OPEN:far, DOS_CLOSE:far, DOS_READ:far
	extrn	DOS_WRITE:far, DOS_SEEK:far, DOS_DELETE:far, FIND_FIRST:far, FIND_NEXT:far
	extrn	DATA_START:byte
; the variables and tables of M7.ASM this module uses
	extrn	ARG_DEFAULT_NAME:abs, ARG_DELIMITER:abs, ARG_POINTER:abs, ARG_SEPARATORS:abs
	extrn	ARG_TEXT_DEST:abs, ASSEMBLING_FILE_TEXT:abs, ASSEMBLY_ACTIVE:abs, ASSEMBLY_FAILED:abs
	extrn	ASSEMBLY_FATAL:abs, BANNER_TEXT:abs, BYTES_TEXT:abs, COLON_TEXT:abs, COMMAND_TAIL_PTR:abs
	extrn	CONSOLE_FLAGS:abs, COPYRIGHT_TEXT:abs, CRLF_TEXT:abs, CURRENT_OPTION_SET:abs
	extrn	DEFAULT_LIST_NAME:abs, DELETE_OBJECT_FILE:abs, EMPTY_TEXT:abs, ENVIRONMENT_SEGMENT:abs
	extrn	EQU_CLOSE_TEXT:abs, EQU_EMPTY_TEXT:abs, EQU_OPEN_TEXT:abs, ERRORS_TEXT:abs
	extrn	ERROR_MESSAGES_TEXT:abs, EXIT_CODE:abs, EXPR_STACK_LIMIT:abs, EXT_ASM:abs, EXT_LST:abs
	extrn	EXT_OBJ:abs, EXT_XRF:abs, FATAL_ERRORS_TEXT:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs
	extrn	FATAL_MESSAGE_TABLE:abs, FILES_ASSEMBLED:abs, FILES_ASSEMBLED_TEXT:abs, FILE_ERROR_COUNT:abs
	extrn	FILE_WARNING_COUNT:abs, FIND_DATA:abs, FIRST_HANDLE_TABLE:abs, FIRST_OPTION_SET:abs
	extrn	FOUND_NAME:abs, FREE_LIST:abs, FREE_MEMORY_PARAS:abs, FREE_MEMORY_SEGMENT:abs
	extrn	HANDLE_FREE_LIST:abs, KB_TEXT:abs, LAST_HANDLE_TABLE:abs, LINE_BUFFER:abs
	extrn	LISTING_FILE_COUNT:abs, LIST_FILE_NAME:abs, MAX_PASSES:abs, MAX_RECORDED_ERRORS:abs
	extrn	MAX_RECORDED_MESSAGES:abs, MESSAGE_FRAGMENTS:abs, MODULE_NAME:abs, MSG_ERROR_OCCURRED:abs
	extrn	MSG_FATAL_OUT_OF_MEMORY:abs, NAME_BUFFER:abs, NAME_END_CHARS:abs, NONE_TEXT:abs
	extrn	NOWARN_TEXT:abs, NUL_NAME:abs, NUMBER_BUFFER:abs, OBJECT_FILE_NAME:abs, OBJ_BUFFER_USED:abs
	extrn	OPTION_BLOCK_END:abs, OPTION_BLOCK_LIMIT:abs, OPTION_FLAGS:abs, OPTION_SWITCH_TEXT:abs
	extrn	PASSES_LEFT:abs, PASSES_TEXT:abs, PEEKED_ARG_CHAR:abs, PENDING_RECORD_END:abs
	extrn	PROGRAM_PATH_OFFSET:abs, PSP_SEGMENT:abs, READING_CONFIG_FILE:abs, REMAINING_MEMORY_TEXT:abs
	extrn	RESPONSE_BUFFER_END:abs, RESPONSE_HANDLE:abs, RESPONSE_STACK:abs, RESPONSE_STACK_END:abs
	extrn	RESPONSE_STACK_TOP:abs, SAVED_INT18_VECTOR:abs, SIGNIFICANT_LENGTH:abs
	extrn	SOURCE_FILE_COUNT:abs, SOURCE_FILE_NAME:abs, SOURCE_NAME_PTR:abs, STACK_AREA:abs
	extrn	STACK_END:abs, STARTUP_CODE_PARAS:abs, STARTUP_CODE_SEGMENT:abs, STAR_NAME:abs
	extrn	STAR_XRF_NAME:abs, SWITCH_CHAR:abs, TEXT_BUFFER:abs, TOKEN_TABLE:abs, TOTAL_ERRORS:abs
	extrn	TOTAL_FATAL_ERRORS:abs, TOTAL_WARNINGS:abs, TO_TEXT:abs, WARNINGS_TEXT:abs
	extrn	WARNING_MESSAGES_TEXT:abs, WARN_CLASS_END:abs, WARN_CLASS_ICG:abs, WARN_CLASS_PRO:abs
	extrn	WARN_CLASS_TEXT:abs, WARN_TEXT:abs, XREF_FILE_NAME:abs
CODE0	segment byte public 'CODE'
	assume	cs:CODE0
; WRITE_OUT_LINE_NEAR: a near entry for WRITE_OUT_LINE.
WRITE_OUT_LINE_NEAR:	call	far ptr WRITE_OUT_LINE
	ret
; FAR_HEAP_INIT, FAR_ASSEMBLE, FAR_ADD_INCLUDE_PATH, FAR_ASSEMBLE_LINE: far entries for M1's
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
; a 0 to an even address: TLINK's fill before a word-aligned segment piece, so likely a boundary of
; Borland's modules (inferred)
	db	0
; FAR_SYMBOL_NAME, FAR_FOR_EACH_SYMBOL, FAR_RESET_OPERANDS: far entries (call and RETF) for the
; listing code; the far entries at FAR_SYMBOL_NAME-FAR_RESET_OPERANDS are all of this kind.
FAR_SYMBOL_NAME:	call	SYMBOL_NAME
	retf
; FAR_SYMBOL_NAME_TEXT, FAR_SYMBOL_KIND, FAR_SEGMENT_FIELDS: far entries for the listing code.
FAR_SYMBOL_NAME_TEXT:	call	SYMBOL_NAME_TEXT
	retf
FAR_SYMBOL_KIND:	call	SYMBOL_KIND
	retf
; FAR_LABEL_LOCATION, FAR_LABEL_DEFINED_HERE, FAR_SYMBOL_CURRENT_VALUE, FAR_LOAD_EQUATE_VALUE,
; FAR_TEXT_MACRO_VALUE, FAR_ALIAS_TARGET, FAR_FOR_EACH_STRUC_MEMBER, FAR_FOR_EACH_RECORD_FIELD: far
; entries for the listing code.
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
; FAR_SEGMENT_LOCATION: a far entry (call and RETF) to SEGMENT_LOCATION.
FAR_SEGMENT_LOCATION:	call	SEGMENT_LOCATION
	retf
FAR_FOR_EACH_STRUC_MEMBER:	call	FOR_EACH_STRUC_MEMBER
	retf
FAR_FOR_EACH_RECORD_FIELD:	call	FOR_EACH_RECORD_FIELD
	retf
FAR_FOR_EACH_SYMBOL:	call	FOR_EACH_SYMBOL
	retf
; FAR_WRITE_OPERAND_TEXT: a far entry for WRITE_OPERAND_TEXT.
FAR_WRITE_OPERAND_TEXT:	call	WRITE_OPERAND_TEXT
	retf
FAR_RESET_OPERANDS:	call	RESET_OPERANDS
	retf
CODE0	ends

C0F9B	segment byte public 'CODE'
	assume	cs:C0F9B
; PARSE_THREE_OPERANDS_TAIL: the last bytes of PARSE_THREE_OPERANDS (M6), which runs on into this
; segment from its "push dx" (*1), reached by the jne (*2) and from the line before it (*3), with
; CS still frame 0, so the near call goes to CS:0F944h (PARSE_SECOND_OPERAND's @@3: an
; empty operand made with NEW_OPERAND and the "Need address or register" error), then DX is
; restored and it returns. Nothing refers to the label; the call's target only looks like
; CS:0FF94h, past the end of the program, if read in this segment's own frame.
PARSE_THREE_OPERANDS_TAIL:	call	near ptr $-6Ch	; run with CS = frame 0: to CS:0F944h (in PARSE_SECOND_OPERAND)
	pop	dx
	ret
; a 0 to an even address: TLINK's fill before a word-aligned segment piece, so likely a boundary of
; Borland's modules (inferred)
	db	0
; FAR_REPORT_ERRORS: a far entry reporting the recorded errors (to the screen).
FAR_REPORT_ERRORS:	mov	si, offset PRINT_LINE_STUB
	mov	word ptr ds:[FATAL_EXIT_SP], sp
	push	cs
	call	REPORT_ERRORS
	clc
	retf
; PRINT_LINE_STUB: the near stub REPORT_ERRORS calls for each message (FAR_REPORT_ERRORS passes its
; offset).
PRINT_LINE_STUB	equ	$	; equ $, not a label, to keep the @@ scope
	call	far ptr PRINT_MESSAGE_LINE
	ret
; a 0 to an even address: TLINK's fill before a word-aligned segment piece, so likely a boundary of
; Borland's modules (inferred)
	db	0
; HEAP_INIT: TASM's heap: one free block (AX, CX paragraphs), no handle tables yet.
HEAP_INIT:	mov	word ptr ds:[FREE_LIST], ax
	mov	es, ax
	xor	ax, ax
	mov	word ptr es:[FBLK_NEXT], ax
	mov	word ptr es:[FBLK_PARAS], cx
	mov	word ptr ds:[HANDLE_FREE_LIST], ax
	mov	word ptr ds:[FIRST_HANDLE_TABLE], ax
	mov	word ptr ds:[LAST_HANDLE_TABLE], ax
	retf
; FAR_NULL_RETF: a lone RETF (far return) between HEAP_INIT and HEAP_FREE_PARAS. Its only caller,
; ASSEMBLE_FILE_SETS (after FAR_ASSEMBLE_DONE), thus does nothing there; it is not next to
; FAR_RESET_OPERANDS (in CODE0) and resets nothing.
FAR_NULL_RETF:	retf
; HEAP_FREE_PARAS: AX = the free heap memory in paragraphs: the free small blocks on the handle
; tables' free list (HANDLE_FREE_LIST, sizes in doublewords) and the unused end of the last handle
; table (LAST_HANDLE_TABLE: its paragraphs at +6 times 4, less the doublewords used at +4),
; divided by 4, plus the free blocks on FREE_LIST (paragraphs at +2); far. FREE_ALL_POOLS returns
; it for the "Remaining memory" line, and SOURCE_INIT sizes the source buffers from it.
HEAP_FREE_PARAS:	xor	ax, ax
	mov	cx, word ptr ds:[HANDLE_FREE_LIST]
@@1:	jcxz	@@4
	mov	di, cx
	mov	es, word ptr ds:[FIRST_HANDLE_TABLE]
@@2:	sub	di, word ptr es:[HTAB_USED]
	jb	@@3
	mov	es, word ptr es:[HTAB_NEXT]
	jmp	@@2
@@3:	add	di, word ptr es:[HTAB_USED]
	shl	di, 1
	shl	di, 1
	add	ax, word ptr es:[di+HFREE_SIZE]
	mov	cx, word ptr es:[di]
	jmp	@@1
@@4:	mov	cx, word ptr ds:[LAST_HANDLE_TABLE]
	jcxz	@@5
	mov	es, cx
	mov	cx, word ptr es:[HTAB_PARAS]
	shl	cx, 1
	shl	cx, 1
	sub	cx, word ptr es:[HTAB_USED]
	add	ax, cx
@@5:	shr	ax, 1
	shr	ax, 1
	mov	cx, word ptr ds:[FREE_LIST]
@@6:	jcxz	@@7
	mov	es, cx
	add	ax, word ptr es:[FBLK_PARAS]
	mov	cx, word ptr es:[FBLK_NEXT]
	jmp	@@6
@@7:	retf
C0F9B	ends

C1455	segment byte public 'CODE'
	assume	cs:C1455
	ret
; OMF_BEGIN_RECORD: start an object record of type AL in the record buffer
; (PENDING_RECORD_END+2:OBJ_BUFFER_USED), leaving room for its length.
OMF_BEGIN_RECORD:	mov	es, word ptr ds:[PENDING_RECORD_END+2]
	mov	di, word ptr ds:[OBJ_BUFFER_USED]
	stosb
	add	di, 2
	ret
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
C1455	ends

C1459	segment word public 'CODE'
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
; FATAL_OUT_OF_MEMORY: "**Fatal** Out of memory", and stop.
FATAL_OUT_OF_MEMORY:	mov	dx, MSG_FATAL_OUT_OF_MEMORY
; PRINT_AND_FAIL, EXIT_FAILURE: the message DX printed; exit code 2, and the exit.
PRINT_AND_FAIL:	call	PRINT
EXIT_FAILURE:	mov	byte ptr ds:[EXIT_CODE], 2
; EXIT_PROGRAM: give back the vectors TASM took, and exit with the worst error level (EXIT_CODE).
EXIT_PROGRAM:	call	RESTORE_INT18
	mov	al, byte ptr ds:[EXIT_CODE]
	jmp	far ptr DOS_EXIT
; ASSEMBLE_FILE_SETS: assemble each file of the command line's option sets in turn (from
; [FIRST_OPTION_SET]; a set starts with the word 1, its file entries of four zero-ended names each
; start at [set+0Eh] and end with a byte FFh). For each file: the file's error and warning counts
; cleared, the heap set up afresh (FAR_HEAP_INIT) and the start-up code's paragraphs given to it,
; the source, object, listing and xref names copied out, the module name (the source's base name,
; 8 characters, no extension) made at MODULE_NAME, the set's flags, passes and symbol length taken,
; FAR_ASSEMBLE_INIT, the banner unless /t, the set's option texts applied (kind 1, the /d, /j, /p
; and /w lines, through FAR_ASSEMBLE_LINE; others, /i paths, through FAR_ADD_INCLUDE_PATH),
; FAR_ASSEMBLE, the errors and the file's summary printed, the totals added to, FAR_ASSEMBLE_DONE,
; and the object file deleted after an error (DELETE_OBJECT_FILE). A fatal error before the
; assembly (heap, ASSEMBLE_INIT or an option text) returns carry set and ends the loop.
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
	mov	ax, word ptr ds:[FREE_MEMORY_SEGMENT]
	mov	cx, word ptr ds:[FREE_MEMORY_PARAS]
	mov	dx, word ptr es:[di+OPTSET_HEAP]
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
@@6:	mov	ax, word ptr ds:[STARTUP_CODE_SEGMENT]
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
	jne	@@7
	or	dh, 2
@@7:	cmp	word ptr ds:[LISTING_FILE_COUNT], 0
	jne	@@8
	or	dh, 1
@@8:	cmp	byte ptr ds:[LIST_FILE_NAME], 0
	je	@@9
	dec	word ptr ds:[LISTING_FILE_COUNT]
@@9:	push	es
	mov	ax, STACK_AREA+4Ah	; 4Ah bytes above the bottom of the stack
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
	call	far ptr FAR_NULL_RETF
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
	mov	dx, WARNING_MESSAGES_TEXT	; (*3)
	call	PRINT
	mov	cx, word ptr ds:[FILE_WARNING_COUNT]
	call	@@27
	mov	dx, PASSES_TEXT	; (*4)
	call	PRINT
	mov	cx, word ptr ds:[MAX_PASSES]
	sub	cx, word ptr ds:[PASSES_LEFT]
	call	@@27
	mov	dx, REMAINING_MEMORY_TEXT	; (*5)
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
; the near stub PRINT_LINE_STUB (FAR_REPORT_ERRORS passes that stub's offset).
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
; FATAL_EXIT_MESSAGE: the fatal error FATAL_ERROR_CODE's message (FATAL_MESSAGE_TABLE); exit code 2.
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
; RESTORE_INT18: the INT 18h vector put back from SAVED_INT18_VECTOR (DOS function 25h).
RESTORE_INT18:	push	ds
	lds	dx, dword ptr ds:[SAVED_INT18_VECTOR]
	mov	al, 18h
	mov	ah, FN_SET_VECTOR
	int	21h
	cld
	pop	ds
	ret
; INT18_HANDLER: TASM's INT 18h handler (HOOK_INT18 points INT 18h at it): an `int 18h`
; followed by a byte n would jump to the near routine whose address is the word 2n bytes
; before INT18_TABLE+100h,
; which must return far to the byte after n. Nothing in TASM issues int 18h, and the table
; holds only 256 NOP bytes (90h), so the handler is never used.
INT18_HANDLER:	sti
	push	bx
	push	bp
	mov	bp, sp
	push	es
	mov	bx, word ptr [bp+4]
	xchg	bx, word ptr [bp+6]
	xchg	bx, word ptr [bp+8]
	xchg	bx, word ptr [bp+2]
	mov	word ptr [bp+4], bx
	les	bx, dword ptr [bp+6]
	inc	word ptr [bp+6]
	mov	bl, byte ptr es:[bx]
	mov	bh, 0
	shl	bx, 1
	neg	bx
	mov	bx, word ptr cs:[bx+INT18_TABLE+0FEh]
	xchg	bx, word ptr [bp+4]
	pop	es
	pop	bp
	popf
	ret
INT18_TABLE	db	256 dup (90h)
; BREAK_EXIT: TASM's Ctrl-C handler (HOOK_CTRL_C): DS set to DGROUP, the assembly finished if one
; is under way, then exit with code 3.
BREAK_EXIT:	push	ax
	push	ds
	mov	ax, seg DATA_START
	mov	ds, ax
	cmp	byte ptr ds:[ASSEMBLY_ACTIVE], 1
	jne	@@1
	call	far ptr FAR_ASSEMBLE_DONE
@@1:	mov	byte ptr ds:[EXIT_CODE], 3
	jmp	EXIT_PROGRAM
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
; The start-up part of C1459: from here to the end of the segment, the command-line messages
; and the code that runs only before assembly starts; once the command line is parsed, its
; paragraphs (STARTUP_CODE_SEGMENT, STARTUP_CODE_PARAS) are given back to the heap.
STARTUP_CODE	label	byte
; MSG_NEED_DOS2: "**Fatal** Need DOS version 2.0 or higher" (printed by DOS function 9, so it ends
; in "$").
MSG_NEED_DOS2	db	'**Fatal** Need DOS version 2.0 or higher', 0Dh, 0Ah, '$'
MSG_INVALID_COMMAND_LINE	db	'**Fatal** Invalid command line', 0Dh, 0Ah, 0
MSG_BAD_SWITCH	db	'**Fatal** Bad switch: ', 0
; MSG_CS_NEWLINE: a new line (nothing refers to it by its address).
MSG_CS_NEWLINE	db	0Dh, 0Ah, 0
MSG_MISSING_SWITCH	db	'**Fatal** Missing switch character', 0Dh, 0Ah, 0
MSG_INVALID_NUMBER	db	'**Fatal** Invalid number after ', 0
MSG_INVALID_ARGUMENT	db	'**Fatal** Invalid argument after ', 0
MSG_CANT_FIND_AT_FILE	db	"**Fatal** Can't find @file ", 0
; HELP_TEXT: the help screen (TASM with no file names, /h or /?).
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
	db	'/w0,/w1,/w2   Set warning level: w0=none, w1=w2=warnings on', 0Dh, 0Ah
	db	'/w-xxx,/w+xxx Disable (-) or enable (+) warning xxx', 0Dh, 0Ah
	db	'/x            Include false conditionals in listing', 0Dh, 0Ah
	db	'/z            Display source line with error message', 0Dh, 0Ah
	db	'/zi,/zd       Debug info: zi=full, zd=line numbers only', 0
start:	cld
	mov	ax, seg DATA_START
	mov	ds, ax
	cli
	mov	ss, ax
	mov	sp, STACK_END
	sti
	mov	ax, STACK_END
	add	ax, 0Fh
	mov	cl, 4
	shr	ax, cl
	mov	cx, ds
	add	ax, cx
	mov	word ptr ds:[FREE_MEMORY_SEGMENT], ax
	mov	ax, word ptr es:[PSP_MEM_TOP]
	sub	ax, word ptr ds:[FREE_MEMORY_SEGMENT]
	mov	word ptr ds:[FREE_MEMORY_PARAS], ax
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
	jb	@@3
	call	RESPONSE_INIT
	call	HOOK_INT18
	call	HOOK_CTRL_C
	call	OPTION_SETS_INIT
	jmp	short @@4
@@3:	push	word ptr ds:[PSP_SEGMENT]
	xor	ax, ax
	push	ax
	push	cs
	pop	ds
	mov	dx, offset MSG_NEED_DOS2
	mov	ah, FN_PRINT
	int	21h
	retf
@@4:	call	PARSE_COMMAND_LINE
	jb	@@6
	cmp	word ptr ds:[SOURCE_FILE_COUNT], 0
	je	@@5
	mov	cl, 4
	mov	ax, word ptr ds:[OPTION_BLOCK_END]
	sub	ax, word ptr ds:[FIRST_OPTION_SET]
	add	ax, 12h
	shr	ax, cl
	add	word ptr ds:[FREE_MEMORY_SEGMENT], ax
	sub	word ptr ds:[FREE_MEMORY_PARAS], ax
	mov	ax, offset STARTUP_CODE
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
@@5:	call	PRINT_BANNER
	mov	dx, offset HELP_TEXT
	call	PRINT_CS
	jmp	EXIT_PROGRAM
@@6:	call	PRINT_BANNER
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
; (OPTION_ROOM),
; and [LISTING_FILE_COUNT] one more when a listing name is given.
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
; ADD_OPTION_STRING: the byte AL and the zero-ended string SI inserted in the current option set
; at [set+0Eh], after its option text (ADD_OPTION_TEXT inserts at [set+0Ch]); used for an /i path
; read from the configuration file (READING_CONFIG_FILE set).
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
	mov	di, FIND_DATA	; (*1)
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
; RESPONSE_INIT: the argument reader starts at the command tail (ARG_POINTER), with no @file open,
; no
; character read ahead, and an empty stack of @files (RESPONSE_STACK_TOP).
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
; at INT18_HANDLER; INT 23h pointed at BREAK_EXIT; INT 18h given back at the exit.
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
HOOK_CTRL_C:	push	ds
	push	cs
	pop	ds
	mov	dx, offset BREAK_EXIT
	mov	ax, FN_SET_VECTOR*256+23h
	int	21h
	cld
	pop	ds
	mov	byte ptr ds:[ASSEMBLY_ACTIVE], 0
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
; OPTIONS: the command-line options, for FIND_OPTION: the handler of an unknown letter, the
; count of entries (24), then each entry's letter and handler; the first is the end of the
; argument (no letter after the switch character). /b and /v are not on the help screen.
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
@@1:	jmp	near ptr ERROR_INVALID_NUMBER_ARG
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
; OPT_K: the option /k: /kh# puts the hash table capacity # in the set's word at +0Ah (default
; 1FFFh; passed in BX to FAR_ASSEMBLE_INIT); /ks# puts # times 40h in the set's word at +8 (passed
; in DX to FAR_HEAP_INIT, which HEAP_INIT does not use); another letter is "Bad switch", a bad
; number "Invalid number after".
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
	jmp	near ptr ERROR_BAD_SWITCH_ARG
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
@@3:	jmp	near ptr ERROR_INVALID_NUMBER_ARG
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
	jmp	short @@4
@@1:	mov	ax, OPTF_LINE_NUMBERS
	jmp	short SET_OPTION_FLAGS
@@2:	mov	ax, OPTF_LINE_NUMBERS+OPTF_SYMBOLS
	jmp	short SET_OPTION_FLAGS
@@3:	mov	ax, OPTF_SYMBOLS
	jmp	short SET_OPTION_FLAGS
; ERROR_INVALID_NUMBER_ARG: "**Fatal** Invalid number after" the switch.
ERROR_INVALID_NUMBER_ARG	label	near
	mov	dx, offset MSG_INVALID_NUMBER
	mov	si, OPTION_SWITCH_TEXT
	jmp	ARG_ERROR
; ERROR_BAD_SWITCH_ARG: "**Fatal** Bad switch:" the switch.
ERROR_BAD_SWITCH_ARG	label	near
@@4:	mov	dx, offset MSG_BAD_SWITCH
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
	jmp	near ptr ADD_OPTION_STRING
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
	call	near ptr READ_ARG_TEXT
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
	cmp	di, WARN_CLASS_END	; the end of the /w text area (a link-time address: the word-immediate form)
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
; STARTUP_CODE_END: the end of C1459 and of the start-up code (DGROUP starts here).
STARTUP_CODE_END	label	byte
C1459	ends
	end	start
