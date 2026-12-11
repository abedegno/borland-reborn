	.286
	locals
	include	DGROUP.INC
; The DGROUP names this module uses (link-time addresses from M7; see DGROUP.INC).
	extrn	ARG_DEFAULT_NAME:abs, ARG_DELIMITER:abs, ARG_POINTER:abs, ARG_SEPARATORS:abs, ARG_TEXT_DEST:abs, ASSEMBLING_FILE_TEXT:abs
	extrn	ASSEMBLY_ACTIVE:abs, ASSEMBLY_FAILED:abs, ASSEMBLY_FATAL:abs, BANNER_TEXT:abs, BYTES_TEXT:abs, COLON_TEXT:abs
	extrn	COMMAND_TAIL_PTR:abs, CONSOLE_FLAGS:abs, COPYRIGHT_TEXT:abs, CRLF_TEXT:abs, CURRENT_OPTION_SET:abs, DEFAULT_LIST_NAME:abs
	extrn	DELETE_OBJECT_FILE:abs, EMPTY_TEXT:abs, ENVIRONMENT_SEGMENT:abs, EQU_CLOSE_TEXT:abs, EQU_EMPTY_TEXT:abs, EQU_OPEN_TEXT:abs
	extrn	ERRORS_TEXT:abs, ERROR_MESSAGES_TEXT:abs, EXIT_CODE:abs, EXPR_STACK_LIMIT:abs, EXT_ASM:abs, EXT_LST:abs
	extrn	EXT_OBJ:abs, EXT_XRF:abs, FATAL_ERRORS_TEXT:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs, FATAL_MESSAGE_TABLE:abs
	extrn	FILES_ASSEMBLED:abs, FILES_ASSEMBLED_TEXT:abs, FILE_ERROR_COUNT:abs, FILE_WARNING_COUNT:abs, FIRST_HANDLE_TABLE:abs, FIRST_OPTION_SET:abs
	extrn	FREE_LIST:abs, FREE_MEMORY_PARAS:abs, FREE_MEMORY_SEGMENT:abs, HANDLE_FREE_LIST:abs, KB_TEXT:abs, LAST_HANDLE_TABLE:abs
	extrn	LINE_BUFFER:abs, LISTING_FILE_COUNT:abs, LIST_FILE_NAME:abs, MAX_PASSES:abs, MAX_RECORDED_ERRORS:abs, MAX_RECORDED_MESSAGES:abs
	extrn	MESSAGE_FRAGMENTS:abs, MSG_ERROR_OCCURRED:abs, MSG_FATAL_OUT_OF_MEMORY:abs, NAME_BUFFER:abs, NAME_END_CHARS:abs, NONE_TEXT:abs
	extrn	NOWARN_TEXT:abs, NUL_NAME:abs, NUMBER_BUFFER:abs, OBJECT_FILE_NAME:abs, OBJ_BUFFER_USED:abs, OPTION_BLOCK_END:abs
	extrn	OPTION_BLOCK_LIMIT:abs, OPTION_FLAGS:abs, OPTION_SWITCH_TEXT:abs, PASSES_LEFT:abs, PASSES_TEXT:abs, PEEKED_ARG_CHAR:abs
	extrn	PENDING_RECORD_END:abs, PROGRAM_PATH_OFFSET:abs, PSP_SEGMENT:abs, READING_CONFIG_FILE:abs, REMAINING_MEMORY_TEXT:abs, RESPONSE_BUFFER_END:abs
	extrn	RESPONSE_HANDLE:abs, RESPONSE_STACK_TOP:abs, SAVED_INT18_VECTOR:abs, SIGNIFICANT_LENGTH:abs, SOURCE_FILE_COUNT:abs, SOURCE_FILE_NAME:abs
	extrn	SOURCE_NAME_PTR:abs, STACK_END:abs, STARTUP_CODE_PARAS:abs, STARTUP_CODE_SEGMENT:abs, STAR_NAME:abs, SWITCH_CHAR:abs
	extrn	TOKEN_TABLE:abs, TOTAL_ERRORS:abs, TOTAL_FATAL_ERRORS:abs, TOTAL_WARNINGS:abs, TO_TEXT:abs, WARNINGS_TEXT:abs
	extrn	WARNING_MESSAGES_TEXT:abs, WARN_CLASS_ICG:abs, WARN_CLASS_PRO:abs, XREF_FILE_NAME:abs
CODE0	segment byte public 'CODE'
CODE0	ends
DATA	segment byte public 'DATA'
DATA	ends
BSS	segment byte public 'BSS'
BSS	ends
DGROUP	group	DATA,BSS
	public	WRITE_OUT_LINE_NEAR
	public	FAR_SYMBOL_NAME
	public	FAR_SYMBOL_NAME_TEXT
	public	FAR_SYMBOL_KIND
	public	FAR_LABEL_LOCATION
	public	FAR_LABEL_DEFINED_HERE
	public	FAR_SYMBOL_CURRENT_VALUE
	public	FAR_LOAD_EQUATE_VALUE
	public	FAR_TEXT_MACRO_VALUE
	public	FAR_ALIAS_TARGET
	public	FAR_SEGMENT_FIELDS
	public	FAR_SEGMENT_LOCATION
	public	FAR_FOR_EACH_STRUC_MEMBER
	public	FAR_FOR_EACH_RECORD_FIELD
	public	FAR_FOR_EACH_SYMBOL
	public	FAR_WRITE_OPERAND_TEXT
	public	FAR_RESET_OPERANDS
	public	HEAP_FREE_PARAS
	public	OMF_BEGIN_RECORD
	public	EXPAND_MESSAGE
	extrn	FOR_EACH_SYMBOL:near
	extrn	SYMBOL_NAME:near
	extrn	SYMBOL_NAME_TEXT:near
	extrn	SYMBOL_KIND:near
	extrn	FOR_EACH_STRUC_MEMBER:near
	extrn	FOR_EACH_RECORD_FIELD:near
	extrn	LABEL_DEFINED_HERE:near
	extrn	LABEL_LOCATION:near
	extrn	SEGMENT_FIELDS:near
	extrn	SEGMENT_LOCATION:near
	extrn	LOAD_EQUATE_VALUE:near
	extrn	ALIAS_TARGET:near
	extrn	TEXT_MACRO_VALUE:near
	extrn	SYMBOL_CURRENT_VALUE:near
	extrn	RESET_OPERANDS:near
	extrn	WRITE_OPERAND_TEXT:near
	extrn	ASSEMBLE_INIT:near
	extrn	ASSEMBLE_DONE:near
	extrn	ASSEMBLE:near
	extrn	ADD_INCLUDE_PATH_DX:near
	extrn	ASSEMBLE_LINE:near
	extrn	FREE_ALL_POOLS:near
	extrn	FREE_BLOCK:far
	extrn	DOS_INIT:far
	extrn	DOS_EXIT:far
	extrn	DOS_OPEN:far
	extrn	DOS_CLOSE:far
	extrn	DOS_READ:far
	extrn	DOS_WRITE:far
	extrn	DOS_SEEK:far
	extrn	DOS_DELETE:far
	extrn	FIND_FIRST:far
	extrn	FIND_NEXT:far
	extrn	REPORT_ERRORS:near
	extrn	DATA_START:byte
	extrn	STACK_AREA:abs
	extrn	OUTERMOST_SEGMENT:near

CODE0	segment byte public 'CODE'
	assume	cs:CODE0
; WRITE_OUT_LINE_NEAR: a near entry for WRITE_OUT_LINE.
WRITE_OUT_LINE_NEAR:	call	far ptr WRITE_OUT_LINE	;@00000
	ret	;@00005
; FAR_HEAP_INIT, FAR_ASSEMBLE, FAR_ADD_INCLUDE_PATH, FAR_ASSEMBLE_LINE: far entries for M1's start-up
; code (each keeps the stack at [38BAh] for a fatal error's return).
FAR_HEAP_INIT:	mov	word ptr ds:[FATAL_EXIT_SP], sp	;@00006
	call	far ptr HEAP_INIT	;@0000A
	clc	;@0000F
	retf	;@00010
; FAR_ASSEMBLE_INIT: a far entry to ASSEMBLE_INIT, the stack noted first ([FATAL_EXIT_SP]) for a
; fatal exit.
FAR_ASSEMBLE_INIT:	mov	word ptr ds:[FATAL_EXIT_SP], sp	;@00011
	call	ASSEMBLE_INIT	;@00015
	clc	;@00018
	retf	;@00019
FAR_ASSEMBLE:	mov	word ptr ds:[FATAL_EXIT_SP], sp	;@0001A
	call	ASSEMBLE	;@0001E
	clc	;@00021
	retf	;@00022
FAR_ADD_INCLUDE_PATH:	mov	word ptr ds:[FATAL_EXIT_SP], sp	;@00023
	call	ADD_INCLUDE_PATH_DX	;@00027
	clc	;@0002A
	retf	;@0002B
FAR_ASSEMBLE_LINE:	mov	word ptr ds:[FATAL_EXIT_SP], sp	;@0002C
	call	ASSEMBLE_LINE	;@00030
	clc	;@00033
	retf	;@00034
; FAR_ASSEMBLE_DONE: a far entry (call and RETF) to ASSEMBLE_DONE.
FAR_ASSEMBLE_DONE:	call	ASSEMBLE_DONE	;@00035
	retf	;@00038
; FAR_FREE_ALL_POOLS: a far entry (call and RETF) to FREE_ALL_POOLS.
FAR_FREE_ALL_POOLS:	call	FREE_ALL_POOLS	;@00039
	retf	;@0003C
	db	0	; a 0 to an even address: TLINK's fill before a word-aligned segment piece, so likely a boundary of Borland's modules (inferred)	;@0003D
; FAR_SYMBOL_NAME, FAR_FOR_EACH_SYMBOL, FAR_RESET_OPERANDS: far entries (call and RETF) for the
; listing code; the far entries at 0003Eh-0007Eh are all of this kind.
FAR_SYMBOL_NAME:	call	SYMBOL_NAME	;@0003E
	retf	;@00041
; FAR_SYMBOL_NAME_TEXT, FAR_SYMBOL_KIND, FAR_SEGMENT_FIELDS: far entries for the listing code.
FAR_SYMBOL_NAME_TEXT:	call	SYMBOL_NAME_TEXT	;@00042
	retf	;@00045
FAR_SYMBOL_KIND:	call	SYMBOL_KIND	;@00046
	retf	;@00049
; FAR_LABEL_LOCATION, FAR_LABEL_DEFINED_HERE, FAR_SYMBOL_CURRENT_VALUE, FAR_LOAD_EQUATE_VALUE,
; FAR_TEXT_MACRO_VALUE, FAR_ALIAS_TARGET, FAR_FOR_EACH_STRUC_MEMBER, FAR_FOR_EACH_RECORD_FIELD: far
; entries for the listing code.
FAR_LABEL_LOCATION:	call	LABEL_LOCATION	;@0004A
	retf	;@0004D
FAR_LABEL_DEFINED_HERE:	call	LABEL_DEFINED_HERE	;@0004E
	retf	;@00051
FAR_SYMBOL_CURRENT_VALUE:	call	SYMBOL_CURRENT_VALUE	;@00052
	retf	;@00055
FAR_LOAD_EQUATE_VALUE:	call	LOAD_EQUATE_VALUE	;@00056
	retf	;@00059
FAR_TEXT_MACRO_VALUE:	call	TEXT_MACRO_VALUE	;@0005A
	retf	;@0005D
FAR_ALIAS_TARGET:	call	ALIAS_TARGET	;@0005E
	retf	;@00061
	call	OUTERMOST_SEGMENT	;@00062
	retf	;@00065
FAR_SEGMENT_FIELDS:	call	SEGMENT_FIELDS	;@00066
	retf	;@00069
; FAR_SEGMENT_LOCATION: a far entry (call and RETF) to SEGMENT_LOCATION.
FAR_SEGMENT_LOCATION:	call	SEGMENT_LOCATION	;@0006A
	retf	;@0006D
FAR_FOR_EACH_STRUC_MEMBER:	call	FOR_EACH_STRUC_MEMBER	;@0006E
	retf	;@00071
FAR_FOR_EACH_RECORD_FIELD:	call	FOR_EACH_RECORD_FIELD	;@00072
	retf	;@00075
FAR_FOR_EACH_SYMBOL:	call	FOR_EACH_SYMBOL	;@00076
	retf	;@00079
; FAR_WRITE_OPERAND_TEXT: a far entry for WRITE_OPERAND_TEXT.
FAR_WRITE_OPERAND_TEXT:	call	WRITE_OPERAND_TEXT	;@0007A
	retf	;@0007D
FAR_RESET_OPERANDS:	call	RESET_OPERANDS	;@0007E
	retf	;@00081
CODE0	ends

C0F9B	segment byte public 'CODE'
	assume	cs:C0F9B
; PARSE_THREE_OPERANDS_TAIL: the last bytes of PARSE_THREE_OPERANDS (M6), which runs on into this
; segment from its "push dx" at 0F9AF (reached by jne @@5 at 0F98D and by fall-through from @@4 at
; 0F9A8) with CS still frame 0, so the near call goes to CS:0F944h (PARSE_SECOND_OPERAND's @@3: an
; empty operand made with NEW_OPERAND and the "Need address or register" error), then DX is
; restored and it returns. Nothing refers to the label; the call's target only looks like
; CS:0FF94h, past the end of the program, if read in this segment's own frame (formerly
; NEVER_RUN_CALL).
PARSE_THREE_OPERANDS_TAIL:	call	near ptr $-6Ch	; run with CS = frame 0: to CS:0F944h (in PARSE_SECOND_OPERAND)	;@0F9B0
	pop	dx	;@0F9B3
	ret	;@0F9B4
	db	0	; a 0 to an even address: TLINK's fill before a word-aligned segment piece, so likely a boundary of Borland's modules (inferred)	;@0F9B5
; FAR_REPORT_ERRORS: a far entry reporting the recorded errors (to the screen).
FAR_REPORT_ERRORS:	mov	si, offset PRINT_LINE_STUB	;@0F9B6
	mov	word ptr ds:[FATAL_EXIT_SP], sp	;@0F9B9
	push	cs	;@0F9BD
	call	REPORT_ERRORS	;@0F9BE
	clc	;@0F9C1
	retf	;@0F9C2
; PRINT_LINE_STUB: the near stub REPORT_ERRORS calls for each message (FAR_REPORT_ERRORS passes its
; offset).
PRINT_LINE_STUB	equ	$	; equ $, not a label, to keep the @@ scope
	call	far ptr PRINT_MESSAGE_LINE	;@0F9C3
	ret
	db	0	; a 0 to an even address: TLINK's fill before a word-aligned segment piece, so likely a boundary of Borland's modules (inferred)
; HEAP_INIT: TASM's heap: one free block (AX, CX paragraphs), no handle tables yet.
HEAP_INIT:	mov	word ptr ds:[FREE_LIST], ax	;@0F9CA
	mov	es, ax	;@0F9CD
	xor	ax, ax	;@0F9CF
	mov	word ptr es:[FBLK_NEXT], ax	;@0F9D1
	mov	word ptr es:[FBLK_PARAS], cx	;@0F9D5
	mov	word ptr ds:[HANDLE_FREE_LIST], ax	;@0F9DA
	mov	word ptr ds:[FIRST_HANDLE_TABLE], ax	;@0F9DD
	mov	word ptr ds:[LAST_HANDLE_TABLE], ax	;@0F9E0
	retf	;@0F9E3
; FAR_NULL_RETF: a lone RETF (far return) between HEAP_INIT and HEAP_FREE_PARAS. Its only caller,
; ASSEMBLE_FILE_SETS at 1482Ah (after FAR_ASSEMBLE_DONE), thus does nothing there; it is not next to
; FAR_RESET_OPERANDS (0007Eh, in CODE0) and resets nothing (formerly FAR_RESET_OPERANDS_RETF).
FAR_NULL_RETF:	retf	;@0F9E4
; HEAP_FREE_PARAS: AX = the free heap memory in paragraphs: the free small blocks on the handle
; tables' free list (HANDLE_FREE_LIST, sizes in doublewords) and the unused end of the last handle
; table (LAST_HANDLE_TABLE: its paragraphs at +6 times 4, less the doublewords used at +4),
; divided by 4, plus the free blocks on FREE_LIST (paragraphs at +2); far. FREE_ALL_POOLS returns
; it for the "Remaining memory" line, and SOURCE_INIT sizes the source buffers from it (formerly
; HEAP_USED).
HEAP_FREE_PARAS:	xor	ax, ax	;@0F9E5
	mov	cx, word ptr ds:[HANDLE_FREE_LIST]	;@0F9E7
@@1:	jcxz	@@4	;@0F9EB
	mov	di, cx	;@0F9ED
	mov	es, word ptr ds:[FIRST_HANDLE_TABLE]	;@0F9EF
@@2:	sub	di, word ptr es:[HTAB_USED]	;@0F9F3
	jb	@@3	;@0F9F8
	mov	es, word ptr es:[HTAB_NEXT]	;@0F9FA
	jmp	@@2	;@0F9FF
@@3:	add	di, word ptr es:[HTAB_USED]	;@0FA01
	shl	di, 1	;@0FA06
	shl	di, 1	;@0FA08
	add	ax, word ptr es:[di+HFREE_SIZE]	;@0FA0A
	mov	cx, word ptr es:[di]	;@0FA0E
	jmp	@@1	;@0FA11
@@4:	mov	cx, word ptr ds:[LAST_HANDLE_TABLE]	;@0FA13
	jcxz	@@5	;@0FA17
	mov	es, cx	;@0FA19
	mov	cx, word ptr es:[HTAB_PARAS]	;@0FA1B
	shl	cx, 1	;@0FA20
	shl	cx, 1	;@0FA22
	sub	cx, word ptr es:[HTAB_USED]	;@0FA24
	add	ax, cx	;@0FA29
@@5:	shr	ax, 1	;@0FA2B
	shr	ax, 1	;@0FA2D
	mov	cx, word ptr ds:[FREE_LIST]	;@0FA2F
@@6:	jcxz	@@7	;@0FA33
	mov	es, cx	;@0FA35
	add	ax, word ptr es:[FBLK_PARAS]	;@0FA37
	mov	cx, word ptr es:[FBLK_NEXT]	;@0FA3C
	jmp	@@6	;@0FA41
@@7:	retf	;@0FA43
C0F9B	ends

C1455	segment byte public 'CODE'
	assume	cs:C1455
	ret	;@14550
; OMF_BEGIN_RECORD: start an object record of type AL in the record buffer ([5028h]:[502Ah]),
; leaving room for its length.
OMF_BEGIN_RECORD:	mov	es, word ptr ds:[PENDING_RECORD_END+2]	;@14551
	mov	di, word ptr ds:[OBJ_BUFFER_USED]	;@14555
	stosb	;@14559
	add	di, 2	;@1455A
	ret	;@1455D
; EXPAND_MESSAGE: copy a message to ES:DI, putting in its shared parts (01h and a string's
; address, 02h and a fragment's number).
EXPAND_MESSAGE:	lodsb	;@1455E
	cmp	al, 2	;@1455F
	jbe	@@1	;@14561
	stosb	;@14563
	jmp	EXPAND_MESSAGE	;@14564
@@1:	cmp	al, 1	;@14566
	je	@@2	;@14568
	cmp	al, 2	;@1456A
	je	@@3	;@1456C
	retf	;@1456E
@@2:	lodsw	;@1456F
	push	si	;@14570
	push	ds	;@14571
	mov	si, ax	;@14572
	push	ss	;@14574
	pop	ds	;@14575
	push	cs	;@14576
	call	EXPAND_MESSAGE	;@14577
	pop	ds	;@1457A
	pop	si	;@1457B
	jmp	EXPAND_MESSAGE	;@1457C
@@3:	lodsb	;@1457E
	xor	ah, ah	;@1457F
	push	si	;@14581
	push	ds	;@14582
	push	ss	;@14583
	pop	ds	;@14584
	xor	si, si	;@14585
	cmp	al, 0Fh	;@14587
	jae	@@4	;@14589
	mov	si, ax	;@1458B
	shl	si, 1	;@1458D
	mov	si, word ptr [si+MESSAGE_FRAGMENTS]	;@1458F
	push	cs	;@14593
	call	EXPAND_MESSAGE	;@14594
@@4:	pop	ds	;@14597
	pop	si	;@14598
	jmp	EXPAND_MESSAGE	;@14599
C1455	ends

C1459	segment word public 'CODE'
	assume	cs:C1459
; PRINT_TOTALS: reached by a jump from start once the command line is parsed: every file assembled
; (ASSEMBLE_FILE_SETS); then, when more than one file was assembled and the banner was printed
; (CONSOLE_FLAGS bit 0), the totals: "Files assembled", "Fatal errors", "Errors", "Warnings"; then
; the exit (EXIT_PROGRAM).
PRINT_TOTALS:	call	ASSEMBLE_FILE_SETS	;@1459C
	cmp	word ptr ds:[FILES_ASSEMBLED], 1	;@1459F
	jbe	EXIT_PROGRAM	;@145A4
	test	word ptr ds:[CONSOLE_FLAGS], 1	;@145A6
	je	EXIT_PROGRAM	;@145AC
	push	ds	;@145AE
	pop	es	;@145AF
	mov	di, TOKEN_TABLE	;@145B0
	mov	dx, FILES_ASSEMBLED_TEXT	;@145B3
	mov	cx, word ptr ds:[FILES_ASSEMBLED]	;@145B6
	call	@@1	;@145BA
	mov	dx, FATAL_ERRORS_TEXT	;@145BD
	mov	cx, word ptr ds:[TOTAL_FATAL_ERRORS]	;@145C0
	call	@@1	;@145C4
	mov	dx, ERRORS_TEXT	;@145C7
	mov	cx, word ptr ds:[TOTAL_ERRORS]	;@145CA
	call	@@1	;@145CE
	mov	dx, WARNINGS_TEXT	;@145D1
	mov	cx, word ptr ds:[TOTAL_WARNINGS]	;@145D4
	call	@@1	;@145D8
	mov	dx, CRLF_TEXT	;@145DB
	call	PRINT	;@145DE
	jmp	short EXIT_PROGRAM	;@145E1
@@1:	push	cx	;@145E3
	call	PRINT	;@145E4
	mov	di, TOKEN_TABLE	;@145E7
	pop	cx	;@145EA
	call	PUT_DECIMAL_TEXT	;@145EB
	mov	dx, TOKEN_TABLE	;@145EE
	call	PRINT	;@145F1
	ret	;@145F4
; FATAL_OUT_OF_MEMORY: "**Fatal** Out of memory", and stop.
FATAL_OUT_OF_MEMORY:	mov	dx, MSG_FATAL_OUT_OF_MEMORY	;@145F5
; PRINT_AND_FAIL, EXIT_FAILURE: the message DX printed; exit code 2, and the exit.
PRINT_AND_FAIL:	call	PRINT	;@145F8
EXIT_FAILURE:	mov	byte ptr ds:[EXIT_CODE], 2	;@145FB
; EXIT_PROGRAM: give back the vectors TASM took, and exit with the worst error level ([1Dh]).
EXIT_PROGRAM:	call	RESTORE_INT18	;@14600
	mov	al, byte ptr ds:[EXIT_CODE]	;@14603
	jmp	far ptr DOS_EXIT	;@14606
; ASSEMBLE_FILE_SETS: assemble each file of the command line's option sets in turn (from
; [FIRST_OPTION_SET]; a set starts with the word 1, its file entries of four zero-ended names each
; start at [set+0Eh] and end with a byte FFh). For each file: the file's error and warning counts
; cleared, the heap set up afresh (FAR_HEAP_INIT) and the start-up code's paragraphs given to it,
; the source, object, listing and xref names copied out, the module name (the source's base name,
; 8 characters, no extension) made at 384Dh, the set's flags, passes and symbol length taken,
; FAR_ASSEMBLE_INIT, the banner unless /t, the set's option texts applied (kind 1, the /d, /j, /p
; and /w lines, through FAR_ASSEMBLE_LINE; others, /i paths, through FAR_ADD_INCLUDE_PATH),
; FAR_ASSEMBLE, the errors and the file's summary printed, the totals added to, FAR_ASSEMBLE_DONE,
; and the object file deleted after an error (DELETE_OBJECT_FILE). A fatal error before the
; assembly (heap, ASSEMBLE_INIT or an option text) returns carry set and ends the loop (formerly
; PRINT_FILE_NAMES).
ASSEMBLE_FILE_SETS:	les	di, dword ptr ds:[FIRST_OPTION_SET]	;@1460B
@@1:	cmp	word ptr es:[di], 1	;@1460F
	jne	@@3	;@14613
	mov	si, word ptr es:[di+OPTSET_FILES]	;@14615
@@2:	call	@@4	;@14619
	jb	@@3	;@1461C
	cmp	byte ptr es:[si], 0FFh	;@1461E
	jne	@@2	;@14622
	inc	si	;@14624
	mov	di, si	;@14625
	jmp	@@1	;@14627
@@3:	ret	;@14629
@@4:	cmp	byte ptr es:[si], 0FFh	;@1462A
	jne	@@5	;@1462E
	ret	;@14630
@@5:	push	di	;@14631
	push	es	;@14632
	push	di	;@14633
	push	es	;@14634
	push	si	;@14635
	mov	word ptr ds:[FILE_ERROR_COUNT], 0	;@14636
	mov	word ptr ds:[FILE_WARNING_COUNT], 0	;@1463C
	mov	word ptr ds:[SOURCE_NAME_PTR], SOURCE_FILE_NAME	;@14642
	mov	byte ptr ds:[DELETE_OBJECT_FILE], 0	;@14648
	and	word ptr ds:[CONSOLE_FLAGS], -3	;@1464D
	mov	ax, word ptr ds:[FREE_MEMORY_SEGMENT]	;@14652
	mov	cx, word ptr ds:[FREE_MEMORY_PARAS]	;@14655
	mov	dx, word ptr es:[di+OPTSET_HEAP]	;@14659
	call	far ptr FAR_HEAP_INIT	;@1465D
	jae	@@6	;@14662
	pop	si	;@14664
	pop	es	;@14665
	pop	di	;@14666
	push	si	;@14667
	call	FATAL_EXIT_MESSAGE	;@14668
	mov	al, 2	;@1466B
	call	NOTE_EXIT_CODE	;@1466D
	stc	;@14670
	jmp	@@22	;@14671
@@6:	mov	ax, word ptr ds:[STARTUP_CODE_SEGMENT]	;@14674
	mov	dx, word ptr ds:[STARTUP_CODE_PARAS]	;@14677
	call	far ptr FREE_BLOCK	;@1467B
	pop	si	;@14680
	pop	ds	;@14681
	push	ss	;@14682
	pop	es	;@14683
	mov	di, SOURCE_FILE_NAME	;@14684
	call	COPY_STRING_Z	;@14687
	mov	di, OBJECT_FILE_NAME	;@1468A
	call	COPY_STRING_Z	;@1468D
	mov	di, LIST_FILE_NAME	;@14690
	call	COPY_STRING_Z	;@14693
	mov	di, XREF_FILE_NAME	;@14696
	call	COPY_STRING_Z	;@14699
	push	ds	;@1469C
	push	si	;@1469D
	push	ss	;@1469E
	pop	ds	;@1469F
	mov	si, SOURCE_FILE_NAME	;@146A0
	call	FILE_NAME_PART	;@146A3
	mov	cx, 4	;@146A6
	mov	di, XREF_FILE_NAME+50h	;@146A9
	rep movsw	;@146AC
	xor	al, al	;@146AE
	stosb	;@146B0
	mov	si, XREF_FILE_NAME+50h	;@146B1
	call	FIND_EXTENSION	;@146B4
	mov	byte ptr [si], 0	;@146B7
	pop	si	;@146BA
	pop	es	;@146BB
	pop	di	;@146BC
	push	si	;@146BD
	mov	bx, word ptr es:[di+OPTSET_HASH]	;@146BE
	mov	ax, word ptr es:[di+OPTSET_FLAGS]	;@146C2
	mov	word ptr ds:[OPTION_FLAGS], ax	;@146C6
	mov	ax, word ptr es:[di+OPTSET_PASSES]	;@146C9
	mov	word ptr ds:[PASSES_LEFT], ax	;@146CD
	mov	word ptr ds:[MAX_PASSES], ax	;@146D0
	mov	ax, word ptr es:[di+OPTSET_SIGLEN]	;@146D3
	mov	word ptr ds:[SIGNIFICANT_LENGTH], ax	;@146D7
	mov	word ptr ds:[MAX_RECORDED_ERRORS], 64h	;@146DA
	mov	word ptr ds:[MAX_RECORDED_MESSAGES], 0FFFFh	;@146E0
	push	ss	;@146E6
	pop	es	;@146E7
	mov	di, BANNER_TEXT	;@146E8
	xor	dh, dh	;@146EB
	dec	word ptr ds:[SOURCE_FILE_COUNT]	;@146ED
	jne	@@7	;@146F1
	or	dh, 2	;@146F3
@@7:	cmp	word ptr ds:[LISTING_FILE_COUNT], 0	;@146F6
	jne	@@8	;@146FB
	or	dh, 1	;@146FD
@@8:	cmp	byte ptr ds:[LIST_FILE_NAME], 0	;@14700
	je	@@9	;@14705
	dec	word ptr ds:[LISTING_FILE_COUNT]	;@14707
@@9:	push	es	;@1470B
	mov	ax, STACK_AREA+4Ah	; 4Ah bytes above the bottom of the stack	;@1470C
	mov	word ptr ds:[EXPR_STACK_LIMIT], ax	;@1470F
	mov	ax, 205h	;@14712
	call	far ptr FAR_ASSEMBLE_INIT	;@14715
	pop	es	;@1471A
	mov	byte ptr ds:[ASSEMBLY_ACTIVE], 1	;@1471B
	jae	@@10	;@14720
	call	FATAL_EXIT_MESSAGE	;@14722
	mov	al, 2	;@14725
	call	NOTE_EXIT_CODE	;@14727
	stc	;@1472A
	jmp	@@20	;@1472B
@@10:	test	word ptr ds:[OPTION_FLAGS], 400h	;@1472E
	jne	@@11	;@14734
	call	PRINT_BANNER	;@14736
@@11:	pop	si	;@14739
	pop	es	;@1473A
	pop	di	;@1473B
	push	di	;@1473C
	push	es	;@1473D
	push	si	;@1473E
	lea	si, [di+OPTSET_TEXT]	;@1473F
	push	es	;@14742
	pop	ds	;@14743
@@12:	cmp	si, word ptr es:[di+OPTSET_FILES]	;@14744
	jae	@@15	;@14748
	lodsb	;@1474A
	push	ds	;@1474B
	push	es	;@1474C
	push	di	;@1474D
	push	ax	;@1474E
	push	ss	;@1474F
	pop	es	;@14750
	mov	di, LINE_BUFFER	;@14751
	mov	dx, di	;@14754
	call	COPY_STRING_Z	;@14756
	push	ss	;@14759
	pop	ds	;@1475A
	pop	ax	;@1475B
	push	si	;@1475C
	cmp	al, 1	;@1475D
	je	@@13	;@1475F
	mov	byte ptr ds:[OPTION_SWITCH_TEXT+1], 49h	;@14761
	call	far ptr FAR_ADD_INCLUDE_PATH	;@14766
	jmp	short @@14	;@1476B
@@13:	mov	byte ptr ds:[OPTION_SWITCH_TEXT+1], 44h	;@1476D
	mov	di, dx	;@14772
	call	far ptr FAR_ASSEMBLE_LINE	;@14774
@@14:	pop	si	;@14779
	pop	di	;@1477A
	pop	es	;@1477B
	pop	ds	;@1477C
	jae	@@12	;@1477D
	mov	ax, ss	;@1477F
	mov	ds, ax	;@14781
	mov	es, ax	;@14783
	call	@@23	;@14785
	mov	dx, MSG_ERROR_OCCURRED	;@14788
	call	PRINT	;@1478B
	mov	al, byte ptr ds:[SWITCH_CHAR]	;@1478E
	mov	byte ptr ds:[OPTION_SWITCH_TEXT], al	;@14791
	mov	byte ptr ds:[OPTION_SWITCH_TEXT+2], 0	;@14794
	mov	dx, OPTION_SWITCH_TEXT	;@14799
	call	PRINT	;@1479C
	mov	dx, LIST_FILE_NAME	;@1479F
	call	PRINT	;@147A2
	mov	dx, COLON_TEXT	;@147A5
	call	PRINT	;@147A8
	call	FATAL_EXIT_MESSAGE	;@147AB
	mov	dx, CRLF_TEXT	;@147AE
	call	PRINT	;@147B1
	stc	;@147B4
	jmp	short @@20	;@147B5
@@15:	mov	ax, ss	;@147B7
	mov	ds, ax	;@147B9
	mov	es, ax	;@147BB
	mov	byte ptr ds:[ASSEMBLY_FATAL], 0	;@147BD
	mov	bx, SOURCE_FILE_NAME	;@147C2
	mov	dx, OBJECT_FILE_NAME	;@147C5
	mov	si, LIST_FILE_NAME	;@147C8
	mov	di, XREF_FILE_NAME	;@147CB
	cmp	byte ptr [si], 0	;@147CE
	jne	@@16	;@147D1
	mov	byte ptr [di], 0	;@147D3
@@16:	mov	cx, XREF_FILE_NAME+50h	;@147D6
	call	far ptr FAR_ASSEMBLE	;@147D9
	jae	@@17	;@147DE
	mov	byte ptr ds:[ASSEMBLY_FATAL], 1	;@147E0
	mov	byte ptr ds:[ASSEMBLY_FAILED], 1	;@147E5
@@17:	call	@@23	;@147EA
	cmp	byte ptr ds:[ASSEMBLY_FATAL], 1	;@147ED
	jne	@@18	;@147F2
	call	PRINT_BANNER	;@147F4
	call	FATAL_EXIT_MESSAGE	;@147F7
	inc	word ptr ds:[TOTAL_FATAL_ERRORS]	;@147FA
@@18:	test	word ptr ds:[CONSOLE_FLAGS], 2	;@147FE
	je	@@19	;@14804
	mov	dx, CRLF_TEXT	;@14806
	call	PRINT	;@14809
@@19:	inc	word ptr ds:[FILES_ASSEMBLED]	;@1480C
	mov	ax, word ptr ds:[FILE_ERROR_COUNT]	;@14810
	add	word ptr ds:[TOTAL_ERRORS], ax	;@14813
	mov	ax, word ptr ds:[FILE_WARNING_COUNT]	;@14817
	add	word ptr ds:[TOTAL_WARNINGS], ax	;@1481A
	clc	;@1481E
@@20:	pushf	;@1481F
	call	far ptr FAR_ASSEMBLE_DONE	;@14820
	mov	byte ptr ds:[ASSEMBLY_ACTIVE], 0	;@14825
	call	far ptr FAR_NULL_RETF	;@1482A
	cmp	byte ptr ds:[DELETE_OBJECT_FILE], 1	;@1482F
	jne	@@21	;@14834
	mov	dx, OBJECT_FILE_NAME	;@14836
	call	far ptr DOS_DELETE	;@14839
@@21:	popf	;@1483E
@@22:	pop	si	;@1483F
	pop	es	;@14840
	pop	di	;@14841
	mov	word ptr ds:[SOURCE_NAME_PTR], 0	;@14842
	ret	;@14848
@@23:	call	far ptr FAR_REPORT_ERRORS	;@14849
	test	word ptr ds:[CONSOLE_FLAGS], 2	;@1484E
	je	@@26	;@14854
	mov	dx, ERROR_MESSAGES_TEXT	;@14856
	call	PRINT	;@14859
	mov	cx, word ptr ds:[FILE_ERROR_COUNT]	;@1485C
	call	@@27	;@14860
	mov	dx, WARNING_MESSAGES_TEXT	;@14863
	call	PRINT	;@14866
	mov	cx, word ptr ds:[FILE_WARNING_COUNT]	;@14869
	call	@@27	;@1486D
	mov	dx, PASSES_TEXT	;@14870
	call	PRINT	;@14873
	mov	cx, word ptr ds:[MAX_PASSES]	;@14876
	sub	cx, word ptr ds:[PASSES_LEFT]	;@1487A
	call	@@27	;@1487E
	mov	dx, REMAINING_MEMORY_TEXT	;@14881
	call	PRINT	;@14884
	call	far ptr FAR_FREE_ALL_POOLS	;@14887
	cmp	ax, 0FFFh	;@1488C
	ja	@@24	;@1488F
	mov	cl, 4	;@14891
	shl	ax, cl	;@14893
	mov	dx, BYTES_TEXT	;@14895
	jmp	short @@25	;@14898
@@24:	mov	cl, 6	;@1489A
	shr	ax, cl	;@1489C
	mov	dx, KB_TEXT	;@1489E
@@25:	push	dx	;@148A1
	mov	cx, ax	;@148A2
	mov	di, ds	;@148A4
	mov	es, di	;@148A6
	mov	di, LIST_FILE_NAME	;@148A8
	mov	dx, di	;@148AB
	call	PUT_DECIMAL_TEXT	;@148AD
	call	PRINT	;@148B0
	pop	dx	;@148B3
	call	PRINT	;@148B4
@@26:	ret	;@148B7
@@27:	jcxz	@@28	;@148B8
	mov	dx, ds	;@148BA
	mov	es, dx	;@148BC
	mov	di, LIST_FILE_NAME	;@148BE
	mov	dx, di	;@148C1
	call	PUT_DECIMAL_TEXT	;@148C3
	call	PRINT	;@148C6
	ret	;@148C9
@@28:	mov	dx, NONE_TEXT	;@148CA
	call	PRINT	;@148CD
	ret	;@148D0
; PRINT_MESSAGE_LINE: the banner and file line (PRINT_BANNER, each once), the message BX expanded
; (EXPAND_MESSAGE, into TOKEN_TABLE), a new line; far. CX says what it counts: -1 nothing; bit 15
; set a warning (FILE_WARNING_COUNT); otherwise an error: exit code at least 1, FILE_ERROR_COUNT
; one more, and DELETE_OBJECT_FILE set unless CX AND 7FFh is 24h. REPORT_ERRORS reaches it through
; the near stub PRINT_LINE_STUB (FAR_REPORT_ERRORS passes that stub's offset).
PRINT_MESSAGE_LINE:	push	es	;@148D1
	push	ds	;@148D2
	pop	es	;@148D3
	push	cx	;@148D4
	push	bx	;@148D5
	call	PRINT_BANNER	;@148D6
	pop	si	;@148D9
	mov	di, TOKEN_TABLE	;@148DA
	push	di	;@148DD
	call	far ptr EXPAND_MESSAGE	;@148DE
	xor	al, al	;@148E3
	stosb	;@148E5
	pop	dx	;@148E6
	call	PRINT	;@148E7
	mov	dx, CRLF_TEXT	;@148EA
	call	PRINT	;@148ED
	pop	cx	;@148F0
	cmp	cx, -1	;@148F1
	je	@@1	;@148F4
	test	cx, 8000h	;@148F6
	je	@@2	;@148FA
	inc	word ptr ds:[FILE_WARNING_COUNT]	;@148FC
@@1:	clc	;@14900
	pop	es	;@14901
	retf	;@14902
@@2:	mov	al, 1	;@14903
	call	NOTE_EXIT_CODE	;@14905
	inc	word ptr ds:[FILE_ERROR_COUNT]	;@14908
	and	cx, 7FFh	;@1490C
	cmp	cx, 24h	;@14910
	je	@@1	;@14913
	mov	byte ptr ds:[DELETE_OBJECT_FILE], 1	;@14915
	jmp	@@1	;@1491A
; TO_UPPER: AL in upper case.
TO_UPPER:	cmp	al, 61h	;@1491C
	jb	@@1	;@1491E
	cmp	al, 7Ah	;@14920
	ja	@@1	;@14922
	sub	al, 20h	;@14924
@@1:	ret	;@14926
; STRING_LENGTH: CX = the length of the zero-ended string at ES:DI.
STRING_LENGTH:	push	di	;@14927
	push	di	;@14928
	xor	al, al	;@14929
	mov	cx, 0FFFFh	;@1492B
	repne scasb	;@1492E
	dec	di	;@14930
	pop	ax	;@14931
	sub	di, ax	;@14932
	mov	cx, di	;@14934
	pop	di	;@14936
	ret	;@14937
; COPY_STRING_Z: copy the zero-ended string at SI to DI, with its zero.
COPY_STRING_Z:	lodsb	;@14938
	stosb	;@14939
	or	al, al	;@1493A
	jne	COPY_STRING_Z	;@1493C
	ret	;@1493E
; FIND_CHAR: SI moved to the first character AL in the zero-ended string at SI (to its ending zero
; when AL is 0); when AL is not in it, SI is left where it was. AX kept. The flags give no useful
; result (zero flag clear after a find, from the DEC SI; set when not found); no caller tests
; them.
FIND_CHAR:	push	ax	;@1493F
	push	si	;@14940
	mov	ah, al	;@14941
@@1:	lodsb	;@14943
	cmp	al, ah	;@14944
	je	@@2	;@14946
	or	al, al	;@14948
	jne	@@1	;@1494A
	pop	si	;@1494C
	pop	ax	;@1494D
	ret	;@1494E
@@2:	dec	si	;@1494F
	pop	ax	;@14950
	pop	ax	;@14951
	ret	;@14952
; MATCH_PREFIX: zero flag when the text at SI, up to and including its first zero or character AL,
; is the same as the text at ES:DI (ES:DI must have that ending character at the same place: with
; AL = ".", "FOO.ASM" matches "FOO.OBJ", while "FOO" matches neither "FOOBAR" nor "FOO.OBJ"). AH =
; the AL passed; SI and DI changed. PRINT_BANNER uses it to leave out the object name when that
; name is the source name (directories included) up to and including its first ".".
MATCH_PREFIX:	mov	ah, al	;@14953
@@1:	lodsb	;@14955
	or	al, al	;@14956
	je	@@2	;@14958
	cmp	al, ah	;@1495A
	je	@@2	;@1495C
	cmp	al, byte ptr es:[di]	;@1495E
	jne	@@2	;@14961
	inc	di	;@14963
	jmp	@@1	;@14964
@@2:	cmp	al, byte ptr es:[di]	;@14966
	ret	;@14969
; PUT_DECIMAL_TEXT: CX (unsigned) in decimal at ES:DI, without leading zeros (at least one digit),
; zero-ended; AX and DI kept, CX changed.
PUT_DECIMAL_TEXT:	push	ax	;@1496A
	push	si	;@1496B
	push	di	;@1496C
	mov	ah, 30h	;@1496D
	mov	si, 2710h	;@1496F
	call	@@1	;@14972
	mov	si, 3E8h	;@14975
	call	@@1	;@14978
	mov	si, 64h	;@1497B
	call	@@1	;@1497E
	mov	si, 0Ah	;@14981
	call	@@1	;@14984
	mov	si, 1	;@14987
	mov	ah, 0FFh	;@1498A
	call	@@1	;@1498C
	xor	al, al	;@1498F
	stosb	;@14991
	pop	di	;@14992
	pop	si	;@14993
	pop	ax	;@14994
	ret	;@14995
@@1:	mov	al, 2Fh	;@14996
@@2:	inc	al	;@14998
	sub	cx, si	;@1499A
	jae	@@2	;@1499C
	add	cx, si	;@1499E
	cmp	al, ah	;@149A0
	je	@@3	;@149A2
	mov	ah, 0FFh	;@149A4
	stosb	;@149A6
@@3:	ret	;@149A7
; IS_PATH_SEPARATOR: zero flag when AL is "\" or ":".
IS_PATH_SEPARATOR:	cmp	al, 5Ch	;@149A8
	je	@@1	;@149AA
	cmp	al, 3Ah	;@149AC
@@1:	ret	;@149AE
; FILE_NAME_PART, FIND_EXTENSION: SI at the name after a path's directories; then at its ".".
FILE_NAME_PART:	push	cx	;@149AF
	push	di	;@149B0
	push	es	;@149B1
	mov	ax, ds	;@149B2
	mov	es, ax	;@149B4
	mov	di, si	;@149B6
	xor	al, al	;@149B8
	mov	cx, 0FFFFh	;@149BA
	repne scasb	;@149BD
	dec	di	;@149BF
	std	;@149C0
	xchg	si, di	;@149C1
@@1:	lodsb	;@149C3
	call	IS_PATH_SEPARATOR	;@149C4
	je	@@2	;@149C7
	cmp	si, di	;@149C9
	jae	@@1	;@149CB
	dec	si	;@149CD
@@2:	inc	si	;@149CE
	inc	si	;@149CF
	cld	;@149D0
	pop	es	;@149D1
	pop	di	;@149D2
	pop	cx	;@149D3
	ret	;@149D4
FIND_EXTENSION:	lodsb	;@149D5
	or	al, al	;@149D6
	je	@@1	;@149D8
	cmp	al, 2Eh	;@149DA
	jne	FIND_EXTENSION	;@149DC
@@1:	dec	si	;@149DE
	ret	;@149DF
; PRINT, PRINT_CS, PRINT_STRING: write the zero-ended string at DX (in DS, or in CS) to the
; standard output.
PRINT:	push	es	;@149E0
	push	ds	;@149E1
	pop	es	;@149E2
	call	PRINT_STRING	;@149E3
	pop	es	;@149E6
	ret	;@149E7
PRINT_CS:	push	es	;@149E8
	push	cs	;@149E9
	pop	es	;@149EA
	call	PRINT_STRING	;@149EB
	pop	es	;@149EE
	ret	;@149EF
PRINT_STRING:	push	di	;@149F0
	mov	di, dx	;@149F1
	call	STRING_LENGTH	;@149F3
	mov	bx, 1	;@149F6
	mov	ax, es	;@149F9
	call	far ptr DOS_WRITE	;@149FB
	pop	di	;@14A00
	ret	;@14A01
; NOTE_EXIT_CODE: raise the exit code [1Dh] to AL.
NOTE_EXIT_CODE:	cmp	al, byte ptr ds:[EXIT_CODE]	;@14A02
	jbe	@@1	;@14A06
	mov	byte ptr ds:[EXIT_CODE], al	;@14A08
@@1:	ret	;@14A0B
; FATAL_EXIT_MESSAGE: the fatal error [38D6h]'s message (the table at 1BEh); exit code 2.
FATAL_EXIT_MESSAGE:	push	ss	;@14A0C
	pop	es	;@14A0D
	mov	al, byte ptr ss:[FATAL_ERROR_CODE]	;@14A0E
	cmp	al, 0Eh	;@14A12
	jb	@@1	;@14A14
	xor	al, al	;@14A16
@@1:	mov	bl, al	;@14A18
	xor	bh, bh	;@14A1A
	shl	bx, 1	;@14A1C
	mov	dx, word ptr [bx+FATAL_MESSAGE_TABLE]	;@14A1E
	call	PRINT	;@14A22
	mov	al, 2	;@14A25
	call	NOTE_EXIT_CODE	;@14A27
	stc	;@14A2A
	ret	;@14A2B
; PRINT_BANNER: the banner (once), then "Assembling file:" with the source and object names.
PRINT_BANNER:	push	ds	;@14A2C
	pop	es	;@14A2D
	test	word ptr ds:[CONSOLE_FLAGS], 1	;@14A2E
	jne	@@1	;@14A34
	or	word ptr ds:[CONSOLE_FLAGS], 1	;@14A36
	mov	dx, BANNER_TEXT	;@14A3B
	call	PRINT	;@14A3E
	mov	dx, COPYRIGHT_TEXT	;@14A41
	call	PRINT	;@14A44
@@1:	cmp	word ptr ds:[SOURCE_NAME_PTR], 0	;@14A47
	je	@@3	;@14A4C
	test	word ptr ds:[CONSOLE_FLAGS], 2	;@14A4E
	jne	@@3	;@14A54
	or	word ptr ds:[CONSOLE_FLAGS], 2	;@14A56
	mov	dx, CRLF_TEXT	;@14A5B
	call	PRINT	;@14A5E
	mov	dx, ASSEMBLING_FILE_TEXT	;@14A61
	call	PRINT	;@14A64
	mov	dx, word ptr ds:[SOURCE_NAME_PTR]	;@14A67
	call	PRINT	;@14A6B
	mov	si, word ptr ds:[SOURCE_NAME_PTR]	;@14A6E
	mov	di, OBJECT_FILE_NAME	;@14A72
	mov	al, 2Eh	;@14A75
	call	MATCH_PREFIX	;@14A77
	je	@@2	;@14A7A
	cmp	byte ptr ds:[OBJECT_FILE_NAME], 0	;@14A7C
	je	@@2	;@14A81
	mov	dx, TO_TEXT	;@14A83
	call	PRINT	;@14A86
	mov	dx, OBJECT_FILE_NAME	;@14A89
	call	PRINT	;@14A8C
@@2:	mov	dx, CRLF_TEXT	;@14A8F
	call	PRINT	;@14A92
@@3:	ret	;@14A95
; RESTORE_INT18: the INT 18h vector put back from SAVED_INT18_VECTOR (DOS function 25h).
RESTORE_INT18:	push	ds	;@14A96
	lds	dx, dword ptr ds:[SAVED_INT18_VECTOR]	;@14A97
	mov	al, 18h	;@14A9B
	mov	ah, 25h	;@14A9D
	int	21h	;@14A9F
	cld	;@14AA1
	pop	ds	;@14AA2
	ret	;@14AA3
; INT18_HANDLER: TASM's INT 18h handler (HOOK_INT18 points INT 18h at it, CS:514h): an `int 18h`
; followed by a byte n would jump to the near routine whose address is the word at CS:642h-2n,
; which must return far to the byte after n. Nothing in TASM issues int 18h, and the words below
; CS:642h are the 256 NOP bytes (9090h) at 14AD4h-14BD3h, so the handler is never used.
INT18_HANDLER:	sti	;@14AA4
	push	bx	;@14AA5
	push	bp	;@14AA6
	mov	bp, sp	;@14AA7
	push	es	;@14AA9
	mov	bx, word ptr [bp+4]	;@14AAA
	xchg	bx, word ptr [bp+6]	;@14AAD
	xchg	bx, word ptr [bp+8]	;@14AB0
	xchg	bx, word ptr [bp+2]	;@14AB3
	mov	word ptr [bp+4], bx	;@14AB6
	les	bx, dword ptr [bp+6]	;@14AB9
	inc	word ptr [bp+6]	;@14ABC
	mov	bl, byte ptr es:[bx]	;@14ABF
	mov	bh, 0	;@14AC2
	shl	bx, 1	;@14AC4
	neg	bx	;@14AC6
	mov	bx, word ptr cs:[bx+INT18_TABLE+0FEh]	;@14AC8
	xchg	bx, word ptr [bp+4]	;@14ACD
	pop	es	;@14AD0
	pop	bp	;@14AD1
	popf	;@14AD2
	ret	;@14AD3
INT18_TABLE	db	256 dup (90h)	;@14AD4
; BREAK_EXIT: TASM's Ctrl-C handler (HOOK_CTRL_C): DS set to DGROUP, the assembly finished if one
; is under way, then exit with code 3.
BREAK_EXIT:	push	ax	;@14BD4
	push	ds	;@14BD5
	mov	ax, seg DATA_START	;@14BD6
	mov	ds, ax	;@14BD9
	cmp	byte ptr ds:[ASSEMBLY_ACTIVE], 1	;@14BDB
	jne	@@1	;@14BE0
	call	far ptr FAR_ASSEMBLE_DONE	;@14BE2
@@1:	mov	byte ptr ds:[EXIT_CODE], 3	;@14BE7
	jmp	EXIT_PROGRAM	;@14BEC
; WRITE_OUT_LINE: DI-1 characters at BX written to the standard output, then a new line (%OUT).
WRITE_OUT_LINE:	mov	dx, bx	;@14BEF
	mov	bx, 1	;@14BF1
	mov	ax, ds	;@14BF4
	mov	cx, di	;@14BF6
	dec	cx	;@14BF8
	call	far ptr DOS_WRITE	;@14BF9
	mov	dx, CRLF_TEXT	;@14BFE
	call	PRINT	;@14C01
	retf	;@14C04
; The start-up part of C1459: from here to the end of the segment, the command-line messages
; and the code that runs only before assembly starts; once the command line is parsed, its
; paragraphs (STARTUP_CODE_SEGMENT, STARTUP_CODE_PARAS) are given back to the heap.
STARTUP_CODE	label	byte
; MSG_NEED_DOS2: "**Fatal** Need DOS version 2.0 or higher" (printed by DOS function 9, so it ends in "$").
MSG_NEED_DOS2	db	'**Fatal** Need DOS version 2.0 or higher', 0Dh, 0Ah, '$'	;@14C05
MSG_INVALID_COMMAND_LINE	db	'**Fatal** Invalid command line', 0Dh, 0Ah, 0	;@14C30
MSG_BAD_SWITCH	db	'**Fatal** Bad switch: ', 0	;@14C51
; MSG_CS_NEWLINE: a new line (nothing refers to it by its address).
MSG_CS_NEWLINE	db	0Dh, 0Ah, 0	;@14C68
MSG_MISSING_SWITCH	db	'**Fatal** Missing switch character', 0Dh, 0Ah, 0	;@14C6B
MSG_INVALID_NUMBER	db	'**Fatal** Invalid number after ', 0	;@14C90
MSG_INVALID_ARGUMENT	db	'**Fatal** Invalid argument after ', 0	;@14CB0
MSG_CANT_FIND_AT_FILE	db	"**Fatal** Can't find @file ", 0	;@14CD2
; HELP_TEXT: the help screen (TASM with no file names, /h or /?).
HELP_TEXT	db	'Syntax:  TASM [options] source [,object] [,listing] [,xref]', 0Dh, 0Ah	;@14CEE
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
start:	cld	;@15217
	mov	ax, seg DATA_START	;@15218
	mov	ds, ax	;@1521B
	cli	;@1521D
	mov	ss, ax	;@1521E
	mov	sp, STACK_END	;@15220
	sti	;@15223
	mov	ax, STACK_END	;@15224
	add	ax, 0Fh	;@15227
	mov	cl, 4	;@1522A
	shr	ax, cl	;@1522C
	mov	cx, ds	;@1522E
	add	ax, cx	;@15230
	mov	word ptr ds:[FREE_MEMORY_SEGMENT], ax	;@15232
	mov	ax, word ptr es:[PSP_MEM_TOP]	;@15235
	sub	ax, word ptr ds:[FREE_MEMORY_SEGMENT]	;@15239
	mov	word ptr ds:[FREE_MEMORY_PARAS], ax	;@1523D
	mov	bx, 81h	;@15240
	mov	word ptr ds:[COMMAND_TAIL_PTR], bx	;@15243
	mov	word ptr ds:[PSP_SEGMENT], es	;@15247
	add	bl, byte ptr es:[PSP_TAIL_LENGTH]	;@1524B
	mov	byte ptr es:[bx], 0	;@15250
	mov	word ptr ds:[ENVIRONMENT_SEGMENT], 0	;@15254
	mov	ah, 30h	;@1525A
	int	21h	;@1525C
	cmp	al, 3	;@1525E
	jb	@@2	;@15260
	mov	ax, word ptr es:[PSP_ENV]	;@15262
	mov	word ptr ds:[ENVIRONMENT_SEGMENT], ax	;@15266
	push	ds	;@15269
	mov	ds, ax	;@1526A
	xor	si, si	;@1526C
@@1:	xor	al, al	;@1526E
	call	FIND_CHAR	;@15270
	inc	si	;@15273
	cmp	byte ptr [si], 0	;@15274
	jne	@@1	;@15277
	inc	si	;@15279
	inc	si	;@1527A
	inc	si	;@1527B
	pop	ds	;@1527C
	mov	word ptr ds:[PROGRAM_PATH_OFFSET], si	;@1527D
@@2:	push	ss	;@15281
	pop	es	;@15282
	push	es	;@15283
	call	far ptr DOS_INIT	;@15284
	pop	es	;@15289
	jb	@@3	;@1528A
	call	RESPONSE_INIT	;@1528C
	call	HOOK_INT18	;@1528F
	call	HOOK_CTRL_C	;@15292
	call	OPTION_SETS_INIT	;@15295
	jmp	short @@4	;@15298
@@3:	push	word ptr ds:[PSP_SEGMENT]	;@1529A
	xor	ax, ax	;@1529E
	push	ax	;@152A0
	push	cs	;@152A1
	pop	ds	;@152A2
	mov	dx, offset MSG_NEED_DOS2	;@152A3
	mov	ah, 9	;@152A6
	int	21h	;@152A8
	retf	;@152AA
@@4:	call	PARSE_COMMAND_LINE	;@152AB
	jb	@@6	;@152AE
	cmp	word ptr ds:[SOURCE_FILE_COUNT], 0	;@152B0
	je	@@5	;@152B5
	mov	cl, 4	;@152B7
	mov	ax, word ptr ds:[OPTION_BLOCK_END]	;@152B9
	sub	ax, word ptr ds:[FIRST_OPTION_SET]	;@152BC
	add	ax, 12h	;@152C0
	shr	ax, cl	;@152C3
	add	word ptr ds:[FREE_MEMORY_SEGMENT], ax	;@152C5
	sub	word ptr ds:[FREE_MEMORY_PARAS], ax	;@152C9
	mov	ax, offset STARTUP_CODE	;@152CD
	add	ax, 0Fh	;@152D0
	shr	ax, cl	;@152D3
	mov	bx, offset STARTUP_CODE_END	;@152D5
	shr	bx, cl	;@152D8
	sub	bx, ax	;@152DA
	mov	cx, cs	;@152DC
	add	ax, cx	;@152DE
	mov	word ptr ds:[STARTUP_CODE_SEGMENT], ax	;@152E0
	mov	word ptr ds:[STARTUP_CODE_PARAS], bx	;@152E3
	jmp	PRINT_TOTALS	;@152E7
@@5:	call	PRINT_BANNER	;@152EA
	mov	dx, offset HELP_TEXT	;@152ED
	call	PRINT_CS	;@152F0
	jmp	EXIT_PROGRAM	;@152F3
@@6:	call	PRINT_BANNER	;@152F6
	mov	dx, offset MSG_INVALID_COMMAND_LINE	;@152F9
	call	PRINT_CS	;@152FC
	jmp	EXIT_FAILURE	;@152FF
; TO_LOWER: AL in lower case.
TO_LOWER:	cmp	al, 41h	;@15302
	jb	@@1	;@15304
	cmp	al, 5Ah	;@15306
	ja	@@1	;@15308
	add	al, 20h	;@1530A
@@1:	ret	;@1530C
; COPY_STRING_3: copy the zero-ended string at SI to DI, with its zero; unlike COPY_STRING_Z, SI
; and DI are kept.
COPY_STRING_3:	push	si	;@1530D
	push	di	;@1530E
@@1:	lodsb	;@1530F
	stosb	;@15310
	or	al, al	;@15311
	jne	@@1	;@15313
	pop	di	;@15315
	pop	si	;@15316
	ret	;@15317
; APPEND_OPTION_TEXT: the zero-ended text at SI appended to the end of the zero-ended text at DI
; (COPY_STRING_3); AX, SI and DI kept.
APPEND_OPTION_TEXT:	push	ax	;@15318
	push	si	;@15319
	push	di	;@1531A
	xchg	si, di	;@1531B
	xor	al, al	;@1531D
	call	FIND_CHAR	;@1531F
	xchg	si, di	;@15322
	call	COPY_STRING_3	;@15324
	pop	di	;@15327
	pop	si	;@15328
	pop	ax	;@15329
	ret	;@1532A
; IS_SWITCH_CHAR: zero flag when AL is "-" or "/" (the one used is noted at [36D9h]).
IS_SWITCH_CHAR:	cmp	al, 2Dh	;@1532B
	je	@@1	;@1532D
	cmp	al, 2Fh	;@1532F
	je	@@1	;@15331
	ret	;@15333
@@1:	mov	byte ptr ds:[SWITCH_CHAR], al	;@15334
	ret	;@15337
; HAS_WILDCARD: zero flag when the name at SI has a "?" or "*".
HAS_WILDCARD:	push	si	;@15338
@@1:	lodsb	;@15339
	or	al, al	;@1533A
	je	@@3	;@1533C
	cmp	al, 3Fh	;@1533E
	je	@@2	;@15340
	cmp	al, 2Ah	;@15342
	jne	@@1	;@15344
@@2:	pop	si	;@15346
	ret	;@15347
@@3:	inc	al	;@15348
	pop	si	;@1534A
	ret	;@1534B
; IS_DIRECTORY_NAME, MAKE_FILE_NAME, DEFAULT_EXTENSION, START_FILE_SET, END_OPTION_SET,
; ADD_SOURCE_NAME, ADD_FILE_NAMES: parts of PARSE_COMMAND_LINE; all but the first have their
; own comments below. IS_DIRECTORY_NAME: zero flag when the file name at SI names a directory: it
; ends in "\" or ":", or DOS_OPEN of it (with AL, here the name's last character, as the open
; mode) fails with error 5 (access denied); a file that opens is closed again (zero flag clear).
; An empty name gives AL = 1, zero flag clear, carry set. PARSE_COMMAND_LINE uses it to turn a
; directory given for the object, listing or xref file into "dir\*" (formerly SPLIT_FILE_LIST).
IS_DIRECTORY_NAME:	cmp	byte ptr [si], 0	;@1534C
	je	@@4	;@1534F
	push	dx	;@15351
	push	si	;@15352
@@1:	lodsb	;@15353
	or	al, al	;@15354
	jne	@@1	;@15356
	dec	si	;@15358
	dec	si	;@15359
	lodsb	;@1535A
	pop	si	;@1535B
	call	IS_PATH_SEPARATOR	;@1535C
	je	@@3	;@1535F
	mov	dx, si	;@15361
	call	far ptr DOS_OPEN	;@15363
	jb	@@2	;@15368
	call	far ptr DOS_CLOSE	;@1536A
	xor	ax, ax	;@1536F
@@2:	cmp	ax, 5	;@15371
@@3:	pop	dx	;@15374
	ret	;@15375
@@4:	xor	al, al	;@15376
	inc	al	;@15378
	stc	;@1537A
	ret	;@1537B
; FILL_WILDCARDS: the name pattern at SI written to DI with its wildcards filled from the name at
; BX: a drive ("x:") copied first; "?" takes BX's next character; "*" takes BX's characters up to
; its "." or its end; any other character is copied and BX steps one character on; the result
; zero-ended. MAKE_FILE_NAME uses it to make "*.OBJ" and the like into a name from the source's
; (formerly WILDCARD_SCAN).
FILL_WILDCARDS:	cmp	byte ptr [si], 0	;@1537C
	je	@@1	;@1537F
	cmp	byte ptr [si+1], 3Ah	;@15381
	jne	@@1	;@15385
	movsb	;@15387
	movsb	;@15388
@@1:	lodsb	;@15389
	or	al, al	;@1538A
	je	@@6	;@1538C
	cmp	al, 3Fh	;@1538E
	je	@@2	;@15390
	cmp	al, 2Ah	;@15392
	je	@@3	;@15394
	stosb	;@15396
	cmp	byte ptr [bx], 0	;@15397
	je	@@1	;@1539A
	inc	bx	;@1539C
	jmp	@@1	;@1539D
@@2:	mov	al, byte ptr [bx]	;@1539F
	inc	bx	;@153A1
	stosb	;@153A2
	jmp	@@1	;@153A3
@@3:	xchg	si, bx	;@153A5
@@4:	lodsb	;@153A7
	or	al, al	;@153A8
	je	@@5	;@153AA
	cmp	al, 2Eh	;@153AC
	je	@@5	;@153AE
	stosb	;@153B0
	jmp	@@4	;@153B1
@@5:	xchg	si, bx	;@153B3
	dec	bx	;@153B5
	jmp	@@1	;@153B6
@@6:	xor	al, al	;@153B8
	stosb	;@153BA
	ret	;@153BB
; MAKE_FILE_NAME: the file name pattern SI (the object, listing or xref field of the command line)
; copied to DI; then the name part of the copy, after its directories (FILE_NAME_PART), rewritten
; from the pattern's name part with its wildcards filled from the name part of the source name BX
; (FILL_WILDCARDS): "dir\*" with the source "x\FOO.ASM" gives "dir\FOO".
MAKE_FILE_NAME:	push	si	;@153BC
	push	di	;@153BD
@@1:	lodsb	;@153BE
	stosb	;@153BF
	or	al, al	;@153C0
	jne	@@1	;@153C2
	pop	di	;@153C4
	pop	si	;@153C5
	call	FILE_NAME_PART	;@153C6
	push	si	;@153C9
	mov	si, di	;@153CA
	call	FILE_NAME_PART	;@153CC
	mov	di, si	;@153CF
	mov	si, bx	;@153D1
	call	FILE_NAME_PART	;@153D3
	mov	bx, si	;@153D6
	pop	si	;@153D8
	call	FILL_WILDCARDS	;@153D9
	ret	;@153DC
; DEFAULT_EXTENSION: the extension SI added to the file name DI when it is not empty and has none.
DEFAULT_EXTENSION:	cmp	byte ptr [di], 0	;@153DD
	je	@@3	;@153E0
	push	si	;@153E2
	push	di	;@153E3
	xchg	si, di	;@153E4
	call	FILE_NAME_PART	;@153E6
	call	FIND_EXTENSION	;@153E9
	cmp	byte ptr [si], 0	;@153EC
	jne	@@2	;@153EF
	xchg	si, di	;@153F1
@@1:	lodsb	;@153F3
	stosb	;@153F4
	or	al, al	;@153F5
	jne	@@1	;@153F7
@@2:	pop	di	;@153F9
	pop	si	;@153FA
@@3:	ret	;@153FB
; DEFAULT_OPTIONS: TASM.CFG read, the default file names and options set.
DEFAULT_OPTIONS:	call	READ_CONFIG	;@153FC
	mov	si, STAR_NAME	;@153FF
	mov	di, NAME_BUFFER	;@15402
	call	COPY_STRING_3	;@15405
	mov	si, EMPTY_TEXT	;@15408
	mov	di, NAME_BUFFER+400h	;@1540B
	call	COPY_STRING_3	;@1540E
	mov	si, EMPTY_TEXT	;@15411
	mov	di, NUMBER_BUFFER	;@15414
	call	COPY_STRING_3	;@15417
	ret	;@1541A
; IS_ARG_SEPARATOR, IS_NAME_END: AL ends an argument (blank, ",", ";", "=", "+", or a switch
; character), or a name in one.
IS_ARG_SEPARATOR:	cmp	al, 20h	;@1541B
	ja	@@1	;@1541D
	cmp	al, al	;@1541F
	ret	;@15421
@@1:	push	cx	;@15422
	push	di	;@15423
	mov	di, ARG_SEPARATORS	;@15424
	mov	cx, 5	;@15427
	repne scasb	;@1542A
	je	@@2	;@1542C
	call	IS_SWITCH_CHAR	;@1542E
@@2:	pop	di	;@15431
	pop	cx	;@15432
	ret	;@15433
IS_NAME_END:	cmp	al, 20h	;@15434
	jbe	@@1	;@15436
	push	cx	;@15438
	push	di	;@15439
	mov	di, NAME_END_CHARS	;@1543A
	mov	cx, 0Ah	;@1543D
	repne scasb	;@15440
	pop	di	;@15442
	pop	cx	;@15443
	ret	;@15444
@@1:	cmp	al, al	;@15445
	ret	;@15447
; COPY_ARG_TEXT: the argument's text, up to a byte 20h or below or a character of NAME_END_CHARS
; (IS_NAME_END), copied to the buffer [ARG_TEXT_DEST] points at (ES:DI); when any was copied it is
; zero-ended and AL = 0 (zero flag set); when none, nothing is written and AL = 1 (zero flag
; clear).
COPY_ARG_TEXT:	mov	di, word ptr ds:[ARG_TEXT_DEST]	;@15448
@@1:	call	PEEK_ARG_CHAR	;@1544C
	call	IS_NAME_END	;@1544F
	je	@@2	;@15452
	call	NEXT_ARG_CHAR	;@15454
	stosb	;@15457
	jmp	@@1	;@15458
@@2:	cmp	di, word ptr ds:[ARG_TEXT_DEST]	;@1545A
	je	@@3	;@1545E
	mov	byte ptr es:[di], 0	;@15460
	xor	al, al	;@15464
	ret	;@15466
@@3:	xor	al, al	;@15467
	inc	al	;@15469
	ret	;@1546B
; READ_ARG_TEXT: copy the argument text to [ARG_TEXT_DEST] (ES:DI) up to a "," or any byte 20h or
; below; when any was copied it is zero-ended and AL = 0 (zero flag set); when none, nothing is
; written and AL = 1.
READ_ARG_TEXT	label	near
	mov	di, word ptr ds:[ARG_TEXT_DEST]	;@1546C
@@4:	call	PEEK_ARG_CHAR	;@15470
	cmp	al, 20h	;@15473
	jbe	@@5	;@15475
	cmp	al, 2Ch	;@15477
	je	@@5	;@15479
	call	NEXT_ARG_CHAR	;@1547B
	stosb	;@1547E
	jmp	@@4	;@1547F
@@5:	cmp	di, word ptr ds:[ARG_TEXT_DEST]	;@15481
	je	@@6	;@15485
	mov	byte ptr es:[di], 0	;@15487
	xor	al, al	;@1548B
	ret	;@1548D
@@6:	xor	al, al	;@1548E
	inc	al	;@15490
	ret	;@15492
; SKIP_TO_ARG, SKIP_TO_ARG_2: past the blanks to the next argument, carrying out the options met
; on the way (DO_OPTION after a switch character); AX = 0 at the end of the arguments. SKIP_TO_ARG
; then copies a name (COPY_ARG_TEXT, to [ARG_TEXT_DEST]): AX = 1; when the next character ends a
; name instead, it is taken into ARG_DELIMITER and AX = 3. SKIP_TO_ARG_2 only looks: AX = 3 with
; the character in ARG_DELIMITER (not taken) when it ends a name, else AX = 1 (a name follows).
SKIP_TO_ARG:	call	PEEK_ARG_CHAR	;@15493
	or	al, al	;@15496
	je	@@2	;@15498
	cmp	al, 20h	;@1549A
	ja	@@1	;@1549C
	call	NEXT_ARG_CHAR	;@1549E
	jmp	SKIP_TO_ARG	;@154A1
@@1:	call	IS_SWITCH_CHAR	;@154A3
	je	@@3	;@154A6
	call	COPY_ARG_TEXT	;@154A8
	je	@@4	;@154AB
	call	NEXT_ARG_CHAR	;@154AD
	mov	byte ptr ds:[ARG_DELIMITER], al	;@154B0
	mov	ax, 3	;@154B3
	ret	;@154B6
@@2:	mov	ax, 0	;@154B7
	ret	;@154BA
@@3:	call	NEXT_ARG_CHAR	;@154BB
	push	word ptr ds:[ARG_TEXT_DEST]	;@154BE
	call	DO_OPTION	;@154C2
	pop	word ptr ds:[ARG_TEXT_DEST]	;@154C5
	jmp	SKIP_TO_ARG	;@154C9
@@4:	mov	ax, 1	;@154CB
	ret	;@154CE
SKIP_TO_ARG_2:	call	PEEK_ARG_CHAR	;@154CF
	or	al, al	;@154D2
	je	@@3	;@154D4
	cmp	al, 20h	;@154D6
	ja	@@1	;@154D8
	call	NEXT_ARG_CHAR	;@154DA
	jmp	SKIP_TO_ARG_2	;@154DD
@@1:	call	IS_SWITCH_CHAR	;@154DF
	je	@@2	;@154E2
	call	IS_NAME_END	;@154E4
	jne	@@4	;@154E7
	call	PEEK_ARG_CHAR	;@154E9
	mov	byte ptr ds:[ARG_DELIMITER], al	;@154EC
	mov	ax, 3	;@154EF
	ret	;@154F2
@@2:	call	NEXT_ARG_CHAR	;@154F3
	push	word ptr ds:[ARG_TEXT_DEST]	;@154F6
	call	DO_OPTION	;@154FA
	pop	word ptr ds:[ARG_TEXT_DEST]	;@154FD
	jmp	SKIP_TO_ARG_2	;@15501
@@3:	mov	ax, 0	;@15503
	ret	;@15506
@@4:	mov	ax, 1	;@15507
	ret	;@1550A
; PARSE_ARG_NUMBER: AX = the number that comes next in the arguments (after /b, /kh, /ks, /m, /mv,
; /w): decimal, or hexadecimal when it ends in "h" (digits a-f need the "h"), at most 32 digits,
; followed by an argument separator (IS_ARG_SEPARATOR); carry set and AX = 0 when there is no such
; number.
PARSE_ARG_NUMBER:	push	bp	;@1550B
	sub	sp, 20h	;@1550C
	mov	bp, sp	;@1550F
	push	si	;@15511
	call	PEEK_ARG_CHAR	;@15512
	cmp	al, 30h	;@15515
	jb	@@8	;@15517
	cmp	al, 39h	;@15519
	ja	@@8	;@1551B
	mov	bl, 0Ah	;@1551D
	xor	si, si	;@1551F
@@1:	push	si	;@15521
	call	PEEK_ARG_CHAR	;@15522
	call	TO_LOWER	;@15525
	call	IS_ARG_SEPARATOR	;@15528
	pop	si	;@1552B
	je	@@3	;@1552C
	cmp	si, 20h	;@1552E
	jae	@@8	;@15531
	cmp	al, 30h	;@15533
	jb	@@3	;@15535
	cmp	al, 39h	;@15537
	jbe	@@2	;@15539
	cmp	al, 61h	;@1553B
	jb	@@3	;@1553D
	cmp	al, 66h	;@1553F
	ja	@@3	;@15541
	mov	bl, 10h	;@15543
	sub	al, 27h	;@15545
@@2:	sub	al, 30h	;@15547
	mov	byte ptr [bp+si], al	;@15549
	push	si	;@1554B
	call	NEXT_ARG_CHAR	;@1554C
	pop	si	;@1554F
	inc	si	;@15550
	jmp	@@1	;@15551
@@3:	mov	byte ptr [bp+si], 0FFh	;@15553
	call	PEEK_ARG_CHAR	;@15556
	call	TO_LOWER	;@15559
	cmp	al, 68h	;@1555C
	jne	@@4	;@1555E
	call	NEXT_ARG_CHAR	;@15560
	mov	bl, 10h	;@15563
	jmp	short @@5	;@15565
@@4:	cmp	bl, 10h	;@15567
	je	@@8	;@1556A
@@5:	call	PEEK_ARG_CHAR	;@1556C
	call	IS_ARG_SEPARATOR	;@1556F
	jne	@@8	;@15572
	xor	si, si	;@15574
	xor	bh, bh	;@15576
	xor	ax, ax	;@15578
@@6:	cmp	byte ptr [bp+si], 0FFh	;@1557A
	je	@@7	;@1557D
	mul	bx	;@1557F
	add	al, byte ptr [bp+si]	;@15581
	adc	ah, 0	;@15583
	inc	si	;@15586
	jmp	@@6	;@15587
@@7:	or	si, si	;@15589
	jne	@@9	;@1558B
@@8:	xor	ax, ax	;@1558D
	stc	;@1558F
	jmp	short @@10	;@15590
@@9:	clc	;@15592
@@10:	pop	si	;@15593
	pushf	;@15594
	pop	bp	;@15595
	add	sp, 20h	;@15596
	push	bp	;@15599
	popf	;@1559A
	pop	bp	;@1559B
	ret	;@1559C
; OPTION_SETS_INIT, RESPONSE_INIT: the option sets' memory and pointers, and the @file reader's
; state, set up.
OPTION_SETS_INIT:	mov	ax, word ptr ds:[FREE_MEMORY_SEGMENT]	;@1559D
	mov	word ptr ds:[CURRENT_OPTION_SET+2], ax	;@155A0
	mov	word ptr ds:[FIRST_OPTION_SET+2], ax	;@155A3
	xor	ax, ax	;@155A6
	mov	word ptr ds:[CURRENT_OPTION_SET], ax	;@155A8
	mov	word ptr ds:[FIRST_OPTION_SET], ax	;@155AB
	mov	word ptr ds:[OPTION_BLOCK_LIMIT], 0FFFFh	;@155AE
	mov	ax, word ptr ds:[FREE_MEMORY_PARAS]	;@155B4
	cmp	ax, 1000h	;@155B7
	jae	@@1	;@155BA
	mov	cl, 4	;@155BC
	shl	ax, cl	;@155BE
	mov	word ptr ds:[OPTION_BLOCK_LIMIT], ax	;@155C0
@@1:	ret	;@155C3
; START_FILE_SET: a new option set begun at [CURRENT_OPTION_SET]: its 16-byte header of defaults,
; and
; [OPTION_BLOCK_END] past it (out of memory when [OPTION_BLOCK_LIMIT] is reached).
START_FILE_SET:	push	es	;@155C4
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@155C5
	lea	ax, [di+OPTSET_TEXT]	;@155C9
	cmp	ax, word ptr ds:[OPTION_BLOCK_LIMIT]	;@155CC
	jae	@@1	;@155D0
	mov	word ptr es:[di], 1	;@155D2
	mov	word ptr es:[di+OPTSET_FLAGS], 40h	;@155D7
	mov	word ptr es:[di+OPTSET_PASSES], 1	;@155DD
	mov	word ptr es:[di+OPTSET_SIGLEN], 0FFh	;@155E3
	mov	word ptr es:[di+OPTSET_HEAP], 0	;@155E9
	mov	word ptr es:[di+OPTSET_HASH], 1FFFh	;@155EF
	mov	word ptr es:[di+OPTSET_TEXT_END], ax	;@155F5
	mov	word ptr es:[di+OPTSET_FILES], ax	;@155F9
	mov	word ptr ds:[OPTION_BLOCK_END], ax	;@155FD
	pop	es	;@15600
	ret	;@15601
@@1:	jmp	FATAL_OUT_OF_MEMORY	;@15602
; END_OPTION_SET: the current option set ended with a byte FFh, and [CURRENT_OPTION_SET] moved
; past it to a zero word, which ends the list of sets unless START_FILE_SET begins another set
; there (out of memory when the block is full) (formerly ADD_OPTION_BYTES).
END_OPTION_SET:	push	es	;@15605
	mov	es, word ptr ds:[CURRENT_OPTION_SET+2]	;@15606
	mov	ax, word ptr ds:[OPTION_BLOCK_END]	;@1560A
	mov	di, ax	;@1560D
	add	ax, 3	;@1560F
	jb	@@1	;@15612
	cmp	ax, word ptr ds:[OPTION_BLOCK_LIMIT]	;@15614
	jae	@@1	;@15618
	mov	al, 0FFh	;@1561A
	stosb	;@1561C
	mov	word ptr ds:[CURRENT_OPTION_SET], di	;@1561D
	mov	ax, 0	;@15621
	stosw	;@15624
	pop	es	;@15625
	ret	;@15626
@@1:	jmp	FATAL_OUT_OF_MEMORY	;@15627
; ADD_SOURCE_NAME: the source file name (SOURCE_FILE_NAME), if any, added to the option sets'
; block, and [SOURCE_FILE_COUNT] one more (out of memory when the block is full) (formerly
; NOTE_RESPONSE_NAME).
ADD_SOURCE_NAME:	cmp	byte ptr ds:[SOURCE_FILE_NAME], 0	;@1562A
	je	@@1	;@1562F
	mov	di, SOURCE_FILE_NAME	;@15631
	mov	si, di	;@15634
	call	STRING_LENGTH	;@15636
	inc	cx	;@15639
	push	es	;@1563A
	mov	es, word ptr ds:[CURRENT_OPTION_SET+2]	;@1563B
	mov	di, word ptr ds:[OPTION_BLOCK_END]	;@1563F
	add	cx, di	;@15643
	jb	@@2	;@15645
	cmp	cx, word ptr ds:[OPTION_BLOCK_LIMIT]	;@15647
	jae	@@2	;@1564B
	call	COPY_STRING_Z	;@1564D
	pop	es	;@15650
	mov	word ptr ds:[OPTION_BLOCK_END], di	;@15651
	inc	word ptr ds:[SOURCE_FILE_COUNT]	;@15655
@@1:	ret	;@15659
@@2:	jmp	FATAL_OUT_OF_MEMORY	;@1565A
; ADD_FILE_NAMES: the object, listing and xref names stored at DI in the option sets' block
; (OPTION_ROOM),
; and [LISTING_FILE_COUNT] one more when a listing name is given.
ADD_FILE_NAMES:	mov	si, di	;@1565D
	mov	di, OBJECT_FILE_NAME	;@1565F
	call	STRING_LENGTH	;@15662
	mov	dx, cx	;@15665
	mov	di, LIST_FILE_NAME	;@15667
	call	STRING_LENGTH	;@1566A
	add	dx, cx	;@1566D
	mov	di, XREF_FILE_NAME	;@1566F
	call	STRING_LENGTH	;@15672
	add	cx, dx	;@15675
	add	cx, 3	;@15677
	mov	es, word ptr ds:[CURRENT_OPTION_SET+2]	;@1567A
	push	si	;@1567E
	call	OPTION_ROOM	;@1567F
	pop	di	;@15682
	mov	si, OBJECT_FILE_NAME	;@15683
	call	COPY_STRING_Z	;@15686
	mov	si, LIST_FILE_NAME	;@15689
	call	COPY_STRING_Z	;@1568C
	mov	si, XREF_FILE_NAME	;@1568F
	call	COPY_STRING_Z	;@15692
	cmp	byte ptr ds:[LIST_FILE_NAME], 0	;@15695
	je	@@1	;@1569A
	inc	word ptr ds:[LISTING_FILE_COUNT]	;@1569C
@@1:	ret	;@156A0
; ADD_OPTION_TEXT: the byte AL and the zero-ended string SI inserted in the current option set at
; [set+0Ch] (OPTION_ROOM): after the texts ADD_OPTION_TEXT added earlier, but ahead of any /i
; paths from TASM.CFG, which ADD_OPTION_STRING keeps between [set+0Ch] and [set+0Eh]; [set+0Ch]
; moved past it, and [set+0Eh], where the set's file names start, moved up as much. AL is the
; text's kind: 1 for a line assembled before the source (/d, /j, /p, /w), 0 for an include path
; (/i).
ADD_OPTION_TEXT:	push	es	;@156A1
	push	si	;@156A2
	push	ax	;@156A3
	mov	di, si	;@156A4
	call	STRING_LENGTH	;@156A6
	inc	cx	;@156A9
	inc	cx	;@156AA
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@156AB
	mov	si, word ptr es:[di+OPTSET_TEXT_END]	;@156AF
	push	si	;@156B3
	push	cx	;@156B4
	call	OPTION_ROOM	;@156B5
	pop	cx	;@156B8
	pop	di	;@156B9
	pop	ax	;@156BA
	pop	si	;@156BB
	cld	;@156BC
	stosb	;@156BD
	call	COPY_STRING_Z	;@156BE
	mov	si, word ptr ds:[CURRENT_OPTION_SET]	;@156C1
	mov	word ptr es:[si+OPTSET_TEXT_END], di	;@156C5
	add	word ptr es:[si+OPTSET_FILES], cx	;@156C9
	pop	es	;@156CD
	ret	;@156CE
; ADD_OPTION_STRING: the byte AL and the zero-ended string SI inserted in the current option set
; at [set+0Eh], after its option text (ADD_OPTION_TEXT inserts at [set+0Ch]); used for an /i path
; read from the configuration file (READING_CONFIG_FILE set).
ADD_OPTION_STRING	label	near
	push	es	;@156CF
	push	si	;@156D0
	push	ax	;@156D1
	mov	di, si	;@156D2
	call	STRING_LENGTH	;@156D4
	inc	cx	;@156D7
	inc	cx	;@156D8
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@156D9
	mov	si, word ptr es:[di+OPTSET_FILES]	;@156DD
	push	si	;@156E1
	call	OPTION_ROOM	;@156E2
	pop	di	;@156E5
	pop	ax	;@156E6
	pop	si	;@156E7
	stosb	;@156E8
	call	COPY_STRING_Z	;@156E9
	mov	si, word ptr ds:[CURRENT_OPTION_SET]	;@156EC
	mov	word ptr es:[si+OPTSET_FILES], di	;@156F0
	pop	es	;@156F4
	ret	;@156F5
; OPTION_ROOM: a gap of CX bytes opened at ES:SI in the option sets' block: the bytes from SI to
; [OPTION_BLOCK_END] moved up by CX and [OPTION_BLOCK_END] advanced by CX ("**Fatal** Out of
; memory" when the new end would reach [OPTION_BLOCK_LIMIT] or wrap); the callers then write into
; the gap at their own SI.
OPTION_ROOM:	mov	di, word ptr ds:[OPTION_BLOCK_END]	;@156F6
	add	word ptr ds:[OPTION_BLOCK_END], cx	;@156FA
	mov	ax, di	;@156FE
	sub	ax, si	;@15700
	mov	si, di	;@15702
	add	di, cx	;@15704
	jb	@@2	;@15706
	cmp	di, word ptr ds:[OPTION_BLOCK_LIMIT]	;@15708
	jae	@@2	;@1570C
	and	ax, ax	;@1570E
	je	@@1	;@15710
	dec	si	;@15712
	dec	di	;@15713
	push	ds	;@15714
	mov	cx, ax	;@15715
	mov	ax, es	;@15717
	mov	ds, ax	;@15719
	std	;@1571B
	rep movsb	;@1571C
	cld	;@1571E
	pop	ds	;@1571F
@@1:	ret	;@15720
@@2:	jmp	FATAL_OUT_OF_MEMORY	;@15721
; PARSE_COMMAND_LINE: the arguments: options, and the files (source, object, listing, xref),
; with TASM.CFG first and @files on the way.
PARSE_COMMAND_LINE:	mov	byte ptr ds:[LINE_BUFFER], 0	;@15724
	call	START_FILE_SET	;@15729
	call	DEFAULT_OPTIONS	;@1572C
@@1:	call	SKIP_TO_ARG_2	;@1572F
	cmp	ax, 0	;@15732
	je	@@3	;@15735
	call	@@4	;@15737
	jb	@@2	;@1573A
	call	SKIP_TO_ARG_2	;@1573C
	cmp	ax, 0	;@1573F
	je	@@3	;@15742
	cmp	ax, 3	;@15744
	jne	@@2	;@15747
	cmp	byte ptr ds:[ARG_DELIMITER], 3Bh	;@15749
	jne	@@2	;@1574E
	call	SKIP_TO_ARG	;@15750
	call	END_OPTION_SET	;@15753
	call	START_FILE_SET	;@15756
	call	DEFAULT_OPTIONS	;@15759
	jmp	@@1	;@1575C
@@2:	stc	;@1575E
	ret	;@1575F
@@3:	call	END_OPTION_SET	;@15760
	clc	;@15763
	ret	;@15764
@@4:	call	@@9	;@15765
	jb	@@8	;@15768
	call	SKIP_TO_ARG_2	;@1576A
	cmp	ax, 3	;@1576D
	jne	@@5	;@15770
	cmp	byte ptr ds:[ARG_DELIMITER], 2Bh	;@15772
	jne	@@5	;@15777
	call	SKIP_TO_ARG	;@15779
	jmp	@@4	;@1577C
@@5:	call	@@11	;@1577E
	call	@@14	;@15781
	call	@@18	;@15784
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@15787
	mov	di, word ptr ds:[OPTION_BLOCK_END]	;@1578B
	lds	si, dword ptr ds:[CURRENT_OPTION_SET]	;@1578F
	mov	si, word ptr [si+OPTSET_FILES]	;@15793
@@6:	push	ss	;@15796
	pop	es	;@15797
	mov	di, SOURCE_FILE_NAME	;@15798
	call	COPY_STRING_Z	;@1579B
	push	si	;@1579E
	push	ss	;@1579F
	pop	ds	;@157A0
	call	@@32	;@157A1
	pop	di	;@157A4
	call	ADD_FILE_NAMES	;@157A5
	cmp	di, word ptr ds:[OPTION_BLOCK_END]	;@157A8
	jae	@@7	;@157AC
	mov	ds, word ptr ds:[CURRENT_OPTION_SET+2]	;@157AE
	mov	si, di	;@157B2
	jmp	@@6	;@157B4
@@7:	mov	ax, ss	;@157B6
	mov	ds, ax	;@157B8
	mov	es, ax	;@157BA
	clc	;@157BC
@@8:	ret	;@157BD
@@9:	call	SKIP_TO_ARG_2	;@157BE
	cmp	ax, 1	;@157C1
	jne	@@10	;@157C4
	mov	word ptr ds:[ARG_TEXT_DEST], LINE_BUFFER	;@157C6
	call	SKIP_TO_ARG	;@157CC
	mov	si, EXT_ASM	;@157CF
	mov	di, LINE_BUFFER	;@157D2
	call	DEFAULT_EXTENSION	;@157D5
	call	@@25	;@157D8
	clc	;@157DB
	ret	;@157DC
@@10:	stc	;@157DD
	ret	;@157DE
@@11:	mov	word ptr ds:[ARG_TEXT_DEST], NAME_BUFFER	;@157DF
	call	SKIP_TO_ARG_2	;@157E5
	cmp	ax, 3	;@157E8
	jne	@@12	;@157EB
	cmp	byte ptr ds:[ARG_DELIMITER], 2Ch	;@157ED
	jne	@@12	;@157F2
	call	SKIP_TO_ARG	;@157F4
@@12:	call	@@23	;@157F7
	cmp	byte ptr ds:[NAME_BUFFER], 0	;@157FA
	jne	@@13	;@157FF
	mov	si, STAR_NAME	;@15801
	mov	di, NAME_BUFFER	;@15804
	call	COPY_STRING_3	;@15807
	clc	;@1580A
	ret	;@1580B
@@13:	clc	;@1580C
	ret	;@1580D
@@14:	mov	word ptr ds:[ARG_DEFAULT_NAME], 0	;@1580E
	mov	word ptr ds:[ARG_TEXT_DEST], NAME_BUFFER+400h	;@15814
	call	SKIP_TO_ARG_2	;@1581A
	cmp	ax, 3	;@1581D
	jne	@@15	;@15820
	cmp	byte ptr ds:[ARG_DELIMITER], 2Ch	;@15822
	jne	@@15	;@15827
	call	SKIP_TO_ARG	;@15829
	mov	word ptr ds:[ARG_DEFAULT_NAME], DEFAULT_LIST_NAME	;@1582C
@@15:	call	SKIP_TO_ARG_2	;@15832
	cmp	ax, 1	;@15835
	jne	@@16	;@15838
	call	@@23	;@1583A
	clc	;@1583D
	ret	;@1583E
@@16:	mov	si, word ptr ds:[ARG_DEFAULT_NAME]	;@1583F
	or	si, si	;@15843
	je	@@17	;@15845
	mov	di, NAME_BUFFER+400h	;@15847
	call	COPY_STRING_3	;@1584A
@@17:	clc	;@1584D
	ret	;@1584E
@@18:	mov	word ptr ds:[ARG_DEFAULT_NAME], 0	;@1584F
	mov	word ptr ds:[ARG_TEXT_DEST], NUMBER_BUFFER	;@15855
	call	SKIP_TO_ARG_2	;@1585B
	cmp	ax, 3	;@1585E
	jne	@@19	;@15861
	cmp	byte ptr ds:[ARG_DELIMITER], 2Ch	;@15863
	jne	@@19	;@15868
	call	SKIP_TO_ARG	;@1586A
	call	@@21	;@1586D
	mov	word ptr ds:[ARG_DEFAULT_NAME], STAR_NAME+7	;@15870
@@19:	call	SKIP_TO_ARG_2	;@15876
	cmp	ax, 1	;@15879
	je	@@20	;@1587C
	mov	si, word ptr ds:[ARG_DEFAULT_NAME]	;@1587E
	or	si, si	;@15882
	je	@@22	;@15884
	mov	di, NUMBER_BUFFER	;@15886
	call	COPY_STRING_3	;@15889
	jmp	short @@21	;@1588C
@@20:	call	@@23	;@1588E
@@21:	push	es	;@15891
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@15892
	or	word ptr es:[di+OPTSET_FLAGS], 20h	;@15896
	pop	es	;@1589B
@@22:	clc	;@1589C
	ret	;@1589D
@@23:	call	SKIP_TO_ARG_2	;@1589E
	cmp	ax, 1	;@158A1
	jne	@@24	;@158A4
	call	SKIP_TO_ARG	;@158A6
	clc	;@158A9
	ret	;@158AA
@@24:	mov	di, word ptr ds:[ARG_TEXT_DEST]	;@158AB
	mov	byte ptr [di], 0	;@158AF
	clc	;@158B2
	ret	;@158B3
@@25:	mov	si, LINE_BUFFER	;@158B4
	call	HAS_WILDCARD	;@158B7
	jne	@@26	;@158BA
	call	@@28	;@158BC
	mov	byte ptr ds:[LINE_BUFFER], 0	;@158BF
	ret	;@158C4
@@26:	cmp	byte ptr [si], 0	;@158C5
	je	@@27	;@158C8
	mov	si, LINE_BUFFER	;@158CA
	mov	di, SOURCE_FILE_NAME	;@158CD
	call	COPY_STRING_3	;@158D0
	call	@@31	;@158D3
@@27:	mov	byte ptr ds:[LINE_BUFFER], 0	;@158D6
	ret	;@158DB
@@28:	mov	si, LINE_BUFFER	;@158DC
	mov	di, SOURCE_FILE_NAME	;@158DF
	call	COPY_STRING_3	;@158E2
	mov	dx, LINE_BUFFER	;@158E5
	mov	di, SAVED_INT18_VECTOR+4	;@158E8
	xor	cx, cx	;@158EB
	call	far ptr FIND_FIRST	;@158ED
	jb	@@30	;@158F2
@@29:	push	si	;@158F4
	mov	si, SOURCE_FILE_NAME	;@158F5
	call	FILE_NAME_PART	;@158F8
	mov	di, si	;@158FB
	mov	si, SAVED_INT18_VECTOR+1Bh	;@158FD
	call	COPY_STRING_3	;@15900
	call	@@31	;@15903
	pop	si	;@15906
	jb	@@30	;@15907
	mov	di, SAVED_INT18_VECTOR+4	;@15909
	call	far ptr FIND_NEXT	;@1590C
	jae	@@29	;@15911
@@30:	clc	;@15913
	ret	;@15914
@@31:	mov	byte ptr ds:[OBJECT_FILE_NAME], 0	;@15915
	mov	byte ptr ds:[LIST_FILE_NAME], 0	;@1591A
	mov	byte ptr ds:[XREF_FILE_NAME], 0	;@1591F
	call	ADD_SOURCE_NAME	;@15924
	ret	;@15927
@@32:	mov	si, NAME_BUFFER	;@15928
	call	@@35	;@1592B
	mov	si, NAME_BUFFER	;@1592E
	mov	di, OBJECT_FILE_NAME	;@15931
	mov	bx, SOURCE_FILE_NAME	;@15934
	call	MAKE_FILE_NAME	;@15937
	mov	si, EXT_OBJ	;@1593A
	mov	di, OBJECT_FILE_NAME	;@1593D
	call	DEFAULT_EXTENSION	;@15940
	mov	si, OBJECT_FILE_NAME	;@15943
	call	@@38	;@15946
	jne	@@33	;@15949
	mov	byte ptr ds:[OBJECT_FILE_NAME], 0	;@1594B
@@33:	mov	si, NAME_BUFFER+400h	;@15950
	call	@@35	;@15953
	mov	si, NAME_BUFFER+400h	;@15956
	mov	di, LIST_FILE_NAME	;@15959
	mov	bx, SOURCE_FILE_NAME	;@1595C
	call	MAKE_FILE_NAME	;@1595F
	mov	si, EXT_LST	;@15962
	mov	di, LIST_FILE_NAME	;@15965
	call	DEFAULT_EXTENSION	;@15968
	mov	si, LIST_FILE_NAME	;@1596B
	call	@@38	;@1596E
	mov	si, NUMBER_BUFFER	;@15971
	call	@@35	;@15974
	mov	si, NUMBER_BUFFER	;@15977
	mov	di, XREF_FILE_NAME	;@1597A
	mov	bx, SOURCE_FILE_NAME	;@1597D
	call	MAKE_FILE_NAME	;@15980
	mov	si, EXT_XRF	;@15983
	mov	di, XREF_FILE_NAME	;@15986
	call	DEFAULT_EXTENSION	;@15989
	mov	si, XREF_FILE_NAME	;@1598C
	call	@@38	;@1598F
	jne	@@34	;@15992
	mov	byte ptr ds:[XREF_FILE_NAME], 0	;@15994
@@34:	ret	;@15999
@@35:	push	si	;@1599A
	call	IS_DIRECTORY_NAME	;@1599B
	pop	si	;@1599E
	jne	@@37	;@1599F
	xor	al, al	;@159A1
	call	FIND_CHAR	;@159A3
	dec	si	;@159A6
	lodsb	;@159A7
	call	IS_PATH_SEPARATOR	;@159A8
	je	@@36	;@159AB
	mov	byte ptr [si], 5Ch	;@159AD
	inc	si	;@159B0
@@36:	mov	byte ptr [si], 2Ah	;@159B1
	inc	si	;@159B4
	mov	byte ptr [si], 0	;@159B5
@@37:	ret	;@159B8
@@38:	push	si	;@159B9
	mov	di, NUL_NAME	;@159BA
@@39:	lodsb	;@159BD
	cmp	byte ptr [di], 0	;@159BE
	je	@@40	;@159C1
	call	TO_UPPER	;@159C3
	cmp	al, byte ptr [di]	;@159C6
	jne	@@41	;@159C8
	inc	di	;@159CA
	jmp	@@39	;@159CB
@@40:	and	al, al	;@159CD
	je	@@41	;@159CF
	cmp	al, 2Eh	;@159D1
@@41:	pop	si	;@159D3
	ret	;@159D4
; RESPONSE_INIT: the argument reader starts at the command tail (ARG_POINTER), with no @file open,
; no
; character read ahead, and an empty stack of @files (RESPONSE_STACK_TOP).
RESPONSE_INIT:	mov	ax, word ptr ds:[COMMAND_TAIL_PTR]	;@159D5
	mov	word ptr ds:[ARG_POINTER], ax	;@159D8
	mov	ax, word ptr ds:[PSP_SEGMENT]	;@159DB
	mov	word ptr ds:[ARG_POINTER+2], ax	;@159DE
	xor	ax, ax	;@159E1
	mov	word ptr ds:[RESPONSE_HANDLE], ax	;@159E3
	mov	byte ptr ds:[PEEKED_ARG_CHAR], al	;@159E6
	mov	word ptr ds:[RESPONSE_STACK_TOP], XREF_FILE_NAME+5Ch	;@159E9
	ret	;@159EF
CONFIG_FILE_NAME	db	'TASM.CFG', 0	;@159F0
; READ_CONFIG: read TASM.CFG, from the current directory or TASM's own.
READ_CONFIG:	push	ds	;@159F9
	push	es	;@159FA
	push	di	;@159FB
	push	cs	;@159FC
	push	ds	;@159FD
	pop	es	;@159FE
	pop	ds	;@159FF
	mov	di, SOURCE_FILE_NAME	;@15A00
	mov	si, offset CONFIG_FILE_NAME	;@15A03
	call	COPY_STRING_Z	;@15A06
	pop	di	;@15A09
	pop	es	;@15A0A
	pop	ds	;@15A0B
	mov	byte ptr ds:[READING_CONFIG_FILE], 1	;@15A0C
	call	OPEN_RESPONSE_FILE	;@15A11
	je	@@2	;@15A14
	mov	ax, word ptr ds:[ENVIRONMENT_SEGMENT]	;@15A16
	and	ax, ax	;@15A19
	je	@@1	;@15A1B
	push	ds	;@15A1D
	push	es	;@15A1E
	push	di	;@15A1F
	mov	si, word ptr ds:[PROGRAM_PATH_OFFSET]	;@15A20
	mov	ds, ax	;@15A24
	push	ss	;@15A26
	pop	es	;@15A27
	mov	di, SOURCE_FILE_NAME	;@15A28
	call	COPY_STRING_Z	;@15A2B
	push	es	;@15A2E
	pop	ds	;@15A2F
	mov	si, SOURCE_FILE_NAME	;@15A30
	call	FILE_NAME_PART	;@15A33
	mov	di, si	;@15A36
	push	cs	;@15A38
	pop	ds	;@15A39
	mov	si, offset CONFIG_FILE_NAME	;@15A3A
	call	COPY_STRING_Z	;@15A3D
	pop	di	;@15A40
	pop	es	;@15A41
	pop	ds	;@15A42
	call	OPEN_RESPONSE_FILE	;@15A43
	je	@@2	;@15A46
@@1:	mov	byte ptr ds:[READING_CONFIG_FILE], 0	;@15A48
@@2:	ret	;@15A4D
; OPEN_RESPONSE_FILE: open the file named at SOURCE_FILE_NAME (an @file, or TASM.CFG) as the
; source of the arguments: the current reader (its handle, and its file position or ARG_POINTER)
; pushed on the stack at RESPONSE_STACK_TOP (16 levels), the first 200h bytes read
; (READ_RESPONSE_BLOCK); zero flag set when opened. When it cannot be opened: while
; READING_CONFIG_FILE is set, return with the zero flag clear; otherwise, as when the stack is
; full, "**Fatal** Can't find @file" and the exit (ERROR_RESPONSE_FILE).
OPEN_RESPONSE_FILE:	cmp	word ptr ds:[RESPONSE_STACK_TOP], XREF_FILE_NAME+0BCh	;@15A4E
	je	ERROR_RESPONSE_FILE	;@15A54
	mov	dx, SOURCE_FILE_NAME	;@15A56
	xor	al, al	;@15A59
	call	far ptr DOS_OPEN	;@15A5B
	jb	@@4	;@15A60
	mov	si, word ptr ds:[RESPONSE_STACK_TOP]	;@15A62
	add	word ptr ds:[RESPONSE_STACK_TOP], 6	;@15A66
	mov	ax, word ptr ds:[RESPONSE_HANDLE]	;@15A6B
	mov	word ptr [si], ax	;@15A6E
	and	ax, ax	;@15A70
	je	@@1	;@15A72
	push	bx	;@15A74
	mov	bx, ax	;@15A75
	mov	al, 1	;@15A77
	xor	cx, cx	;@15A79
	xor	dx, dx	;@15A7B
	call	far ptr DOS_SEEK	;@15A7D
	mov	bx, word ptr ds:[RESPONSE_BUFFER_END]	;@15A82
	sub	bx, word ptr ds:[ARG_POINTER]	;@15A86
	sub	ax, bx	;@15A8A
	sbb	dx, 0	;@15A8C
	mov	word ptr [si+RSTK_POS], ax	;@15A8F
	mov	word ptr [si+RSTK_POS_HIGH], dx	;@15A92
	pop	bx	;@15A95
	jmp	short @@2	;@15A96
@@1:	mov	ax, word ptr ds:[ARG_POINTER]	;@15A98
	mov	word ptr [si+RSTK_POS], ax	;@15A9B
	mov	ax, word ptr ds:[ARG_POINTER+2]	;@15A9E
	mov	word ptr [si+RSTK_POS_HIGH], ax	;@15AA1
@@2:	mov	word ptr ds:[RESPONSE_HANDLE], bx	;@15AA4
	mov	word ptr ds:[ARG_POINTER+2], ds	;@15AA8
	call	READ_RESPONSE_BLOCK	;@15AAC
	xor	al, al	;@15AAF
@@3:	ret	;@15AB1
@@4:	cmp	byte ptr ds:[READING_CONFIG_FILE], 0	;@15AB2
	jne	@@3	;@15AB7
; ERROR_RESPONSE_FILE: "Can't find @file" with the file's name, then the exit.
ERROR_RESPONSE_FILE:	push	ds	;@15AB9
	pop	es	;@15ABA
	mov	dx, offset MSG_CANT_FIND_AT_FILE	;@15ABB
	call	PRINT_CS	;@15ABE
	mov	dx, SOURCE_FILE_NAME	;@15AC1
	call	PRINT	;@15AC4
	mov	dx, CRLF_TEXT	;@15AC7
	jmp	PRINT_AND_FAIL	;@15ACA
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
READ_RESPONSE_BLOCK:	mov	dx, TOKEN_TABLE	;@15ACD
	mov	word ptr ds:[ARG_POINTER], dx	;@15AD0
	mov	bx, word ptr ds:[RESPONSE_HANDLE]	;@15AD4
	mov	cx, 200h	;@15AD8
	mov	ax, ds	;@15ADB
	call	far ptr DOS_READ	;@15ADD
	jb	@@2	;@15AE2
	add	dx, ax	;@15AE4
	mov	word ptr ds:[RESPONSE_BUFFER_END], dx	;@15AE6
	cmp	ax, cx	;@15AEA
	je	@@1	;@15AEC
	mov	bx, dx	;@15AEE
	mov	byte ptr [bx], 0	;@15AF0
@@1:	ret	;@15AF3
@@2:	call	far ptr DOS_CLOSE	;@15AF4
	jmp	ERROR_RESPONSE_FILE	;@15AF9
END_RESPONSE_FILE:	mov	bx, word ptr ds:[RESPONSE_HANDLE]	;@15AFB
	and	bx, bx	;@15AFF
	je	@@2	;@15B01
	call	far ptr DOS_CLOSE	;@15B03
	mov	byte ptr ds:[READING_CONFIG_FILE], 0	;@15B08
	mov	si, word ptr ds:[RESPONSE_STACK_TOP]	;@15B0D
	sub	si, 6	;@15B11
	mov	word ptr ds:[RESPONSE_STACK_TOP], si	;@15B14
	mov	ax, word ptr [si]	;@15B18
	mov	word ptr ds:[RESPONSE_HANDLE], ax	;@15B1A
	mov	dx, word ptr [si+RSTK_POS]	;@15B1D
	mov	cx, word ptr [si+RSTK_POS_HIGH]	;@15B20
	and	ax, ax	;@15B23
	je	@@1	;@15B25
	mov	bx, ax	;@15B27
	xor	al, al	;@15B29
	call	far ptr DOS_SEEK	;@15B2B
	jmp	READ_RESPONSE_BLOCK	;@15B30
@@1:	mov	word ptr ds:[ARG_POINTER], dx	;@15B32
	mov	word ptr ds:[ARG_POINTER+2], cx	;@15B36
	and	cx, cx	;@15B3A
@@2:	ret	;@15B3C
; RESPONSE_READ_NAME: the name of an @file, the text after the "@" up to an argument separator
; (IS_ARG_SEPARATOR), read straight from the current arguments (ARG_POINTER: the command tail, or
; an @file's buffer, refilled at its end, 480Eh) to SOURCE_FILE_NAME (370Dh) and zero-ended;
; ARG_POINTER left at the separator. Called by NEXT_ARG_CHAR on an "@", before OPEN_RESPONSE_FILE.
RESPONSE_READ_NAME:	push	di	;@15B3D
	push	es	;@15B3E
	push	ds	;@15B3F
	pop	es	;@15B40
	mov	di, SOURCE_FILE_NAME	;@15B41
@@1:	push	ds	;@15B44
	lds	si, dword ptr ds:[ARG_POINTER]	;@15B45
@@2:	cmp	si, TOKEN_TABLE+200h	;@15B49
	je	@@3	;@15B4D
	mov	al, byte ptr [si]	;@15B4F
	call	IS_ARG_SEPARATOR	;@15B51
	je	@@4	;@15B54
	movsb	;@15B56
	jmp	@@2	;@15B57
@@3:	pop	ds	;@15B59
	call	READ_RESPONSE_BLOCK	;@15B5A
	jmp	@@1	;@15B5D
@@4:	xor	al, al	;@15B5F
	stosb	;@15B61
	pop	ds	;@15B62
	mov	word ptr ds:[ARG_POINTER], si	;@15B63
	pop	es	;@15B67
	pop	di	;@15B68
	ret	;@15B69
; NEXT_ARG_CHAR: the next character of the arguments (the command line, or an @file or the
; configuration file being read).
NEXT_ARG_CHAR:	mov	al, byte ptr ds:[PEEKED_ARG_CHAR]	;@15B6A
	and	al, al	;@15B6D
	jne	@@2	;@15B6F
@@1:	push	ds	;@15B71
	lds	si, dword ptr ds:[ARG_POINTER]	;@15B72
	cmp	si, TOKEN_TABLE+200h	;@15B76
	je	@@5	;@15B7A
	lodsb	;@15B7C
	pop	ds	;@15B7D
	or	al, al	;@15B7E
	je	@@3	;@15B80
	mov	word ptr ds:[ARG_POINTER], si	;@15B82
	cmp	al, 40h	;@15B86
	je	@@4	;@15B88
	ret	;@15B8A
@@2:	mov	byte ptr ds:[PEEKED_ARG_CHAR], 0	;@15B8B
	ret	;@15B90
@@3:	push	bx	;@15B91
	push	cx	;@15B92
	push	dx	;@15B93
	call	END_RESPONSE_FILE	;@15B94
	pop	dx	;@15B97
	pop	cx	;@15B98
	pop	bx	;@15B99
	jne	NEXT_ARG_CHAR	;@15B9A
	xor	al, al	;@15B9C
	ret	;@15B9E
@@4:	push	bx	;@15B9F
	push	cx	;@15BA0
	push	dx	;@15BA1
	call	RESPONSE_READ_NAME	;@15BA2
	call	OPEN_RESPONSE_FILE	;@15BA5
	pop	dx	;@15BA8
	pop	cx	;@15BA9
	pop	bx	;@15BAA
	jmp	NEXT_ARG_CHAR	;@15BAB
@@5:	pop	ds	;@15BAD
	push	bx	;@15BAE
	push	cx	;@15BAF
	push	dx	;@15BB0
	call	READ_RESPONSE_BLOCK	;@15BB1
	pop	dx	;@15BB4
	pop	cx	;@15BB5
	pop	bx	;@15BB6
	jmp	@@1	;@15BB7
; PEEK_ARG_CHAR: the next character of the arguments, without taking it ([36FCh] holds it).
PEEK_ARG_CHAR:	mov	al, byte ptr ds:[PEEKED_ARG_CHAR]	;@15BB9
	and	al, al	;@15BBC
	je	@@1	;@15BBE
	ret	;@15BC0
@@1:	call	NEXT_ARG_CHAR	;@15BC1
	mov	byte ptr ds:[PEEKED_ARG_CHAR], al	;@15BC4
	ret	;@15BC7
; FIND_OPTION: jump to the handler of the option letter AL in the table at CS:SI (OPTIONS):
; the table's first word is the handler of a letter it does not have.
FIND_OPTION:	mov	bx, word ptr cs:[si]	;@15BC8
	mov	cl, byte ptr cs:[si+OPTTAB_COUNT]	;@15BCB
	xor	ch, ch	;@15BCF
@@1:	add	si, 3	;@15BD1
	cmp	al, byte ptr cs:[si]	;@15BD4
	je	@@2	;@15BD7
	loop	@@1	;@15BD9
	jmp	bx	;@15BDB
@@2:	mov	bx, word ptr cs:[si+OPTENT_HANDLER]	;@15BDD
	clc	;@15BE1
	jmp	bx	;@15BE2
; ARG_ERROR: a command-line error: the message DX (in CS), the text SI (in DGROUP, the switch at
; OPTION_SWITCH_TEXT), a new line; carry set.
ARG_ERROR:	push	si	;@15BE4
	call	PRINT_CS	;@15BE5
	pop	dx	;@15BE8
	call	PRINT	;@15BE9
	mov	dx, CRLF_TEXT	;@15BEC
	call	PRINT	;@15BEF
	stc	;@15BF2
	ret	;@15BF3
; HOOK_INT18, HOOK_CTRL_C, RESTORE_INT18: the INT 18h vector saved ([36AAh]) and pointed at
; INT18_HANDLER; INT 23h pointed at BREAK_EXIT; INT 18h given back at the exit.
HOOK_INT18:	push	es	;@15BF4
	mov	ax, 3518h	;@15BF5
	int	21h	;@15BF8
	mov	word ptr ds:[SAVED_INT18_VECTOR], bx	;@15BFA
	mov	word ptr ds:[SAVED_INT18_VECTOR+2], es	;@15BFE
	push	ds	;@15C02
	push	cs	;@15C03
	pop	ds	;@15C04
	mov	dx, offset INT18_HANDLER	;@15C05
	mov	ax, 2518h	;@15C08
	int	21h	;@15C0B
	cld	;@15C0D
	pop	ds	;@15C0E
	pop	es	;@15C0F
	ret	;@15C10
HOOK_CTRL_C:	push	ds	;@15C11
	push	cs	;@15C12
	pop	ds	;@15C13
	mov	dx, offset BREAK_EXIT	;@15C14
	mov	ax, 2523h	;@15C17
	int	21h	;@15C1A
	cld	;@15C1C
	pop	ds	;@15C1D
	mov	byte ptr ds:[ASSEMBLY_ACTIVE], 0	;@15C1E
	ret	;@15C23
; DO_OPTION: one option after the switch character: its letter, lower case, to FIND_OPTION.
DO_OPTION:	mov	al, byte ptr ds:[SWITCH_CHAR]	;@15C24
	mov	byte ptr ds:[OPTION_SWITCH_TEXT], al	;@15C27
	push	es	;@15C2A
	call	NEXT_ARG_CHAR	;@15C2B
	call	TO_LOWER	;@15C2E
	mov	byte ptr ds:[OPTION_SWITCH_TEXT+1], al	;@15C31
	mov	si, offset OPTIONS	;@15C34
	call	FIND_OPTION	;@15C37
	pop	es	;@15C3A
	jb	@@1	;@15C3B
	ret	;@15C3D
@@1:	mov	byte ptr ds:[EXIT_CODE], 1	;@15C3E
	jmp	EXIT_PROGRAM	;@15C43
; OPTIONS: the command-line options, for FIND_OPTION: the handler of an unknown letter, the
; count of entries (24), then each entry's letter and handler; the first is the end of the
; argument (no letter after the switch character). /b and /v are not on the help screen.
OPTIONS	dw	OPT_BAD_SWITCH	;@15C46
	db	24	;@15C48
	db	0	;@15C49
	dw	OPT_NO_LETTER
	db	'a'	;@15C4C
	dw	OPT_A
	db	'b'	;@15C4F
	dw	OPT_B
	db	'c'	;@15C52
	dw	OPT_C
	db	'd'	;@15C55
	dw	OPT_D
	db	'e'	;@15C58
	dw	OPT_E
	db	'h'	;@15C5B
	dw	OPT_HELP
	db	'i'	;@15C5E
	dw	OPT_I
	db	'j'	;@15C61
	dw	OPT_J
	db	'k'	;@15C64
	dw	OPT_K
	db	'l'	;@15C67
	dw	OPT_L
	db	'm'	;@15C6A
	dw	OPT_M
	db	'n'	;@15C6D
	dw	OPT_N
	db	'o'	;@15C70
	dw	OPT_O
	db	'p'	;@15C73
	dw	OPT_P
	db	'q'	;@15C76
	dw	OPT_Q
	db	'r'	;@15C79
	dw	OPT_R
	db	's'	;@15C7C
	dw	OPT_S
	db	't'	;@15C7F
	dw	OPT_T
	db	'v'	;@15C82
	dw	OPT_V
	db	'w'	;@15C85
	dw	OPT_W
	db	'x'	;@15C88
	dw	OPT_X
	db	'z'	;@15C8B
	dw	OPT_Z
	db	'?'	;@15C8E
	dw	OPT_HELP
; OPT_BAD_SWITCH: an unknown option letter: "**Fatal** Bad switch: ".
OPT_BAD_SWITCH:	mov	byte ptr ds:[OPTION_SWITCH_TEXT+2], 0	;@15C91
	mov	dx, offset MSG_BAD_SWITCH	;@15C96
	mov	si, OPTION_SWITCH_TEXT	;@15C99
	jmp	ARG_ERROR	;@15C9C
; OPT_NO_LETTER: a switch character with nothing after it: "**Fatal** Missing switch character".
OPT_NO_LETTER:	mov	dx, offset MSG_MISSING_SWITCH	;@15C9F
	call	PRINT_CS	;@15CA2
	stc	;@15CA5
	ret	;@15CA6
; OPT_A: the option /a: alphabetic segment order.
OPT_A:	mov	ax, 10h	;@15CA7
	jmp	SET_OPTION_FLAGS	;@15CAA
; OPT_B: the option /b, not on the help screen: a number must follow (PARSE_ARG_NUMBER, else
; "Invalid number after") and is ignored.
OPT_B:	mov	word ptr ds:[ARG_TEXT_DEST], LIST_FILE_NAME	;@15CAD
	call	PARSE_ARG_NUMBER	;@15CB3
	jb	@@1	;@15CB6
	ret	;@15CB8
@@1:	jmp	near ptr ERROR_INVALID_NUMBER_ARG	;@15CB9
; OPT_C: the option /c: cross-reference in the listing.
OPT_C:	mov	ax, 20h	;@15CBC
	jmp	SET_OPTION_FLAGS	;@15CBF
; OPT_D: the option /d: define a symbol.
OPT_D:	mov	al, 1	;@15CC2
	jmp	OPT_DJ_TEXT	;@15CC4
; OPT_E: the option /e: emulated floating point.
OPT_E:	mov	ax, 240h	;@15CC7
	jmp	SET_OPTION_FLAGS	;@15CCA
; OPT_HELP: the option /h, /?: help.
OPT_HELP:	call	PRINT_BANNER	;@15CCD
	mov	dx, offset HELP_TEXT	;@15CD0
	call	PRINT_CS	;@15CD3
	stc	;@15CD6
	ret	;@15CD7
; OPT_I: the option /i: include path.
OPT_I:	jmp	OPT_I_PATH	;@15CD8
; OPT_J: the option /j: jam in a directive.
OPT_J:	mov	al, 0	;@15CDB
	jmp	OPT_DJ_TEXT	;@15CDD
; OPT_K: the option /k: /kh# puts the hash table capacity # in the set's word at +0Ah (default
; 1FFFh; passed in BX to FAR_ASSEMBLE_INIT); /ks# puts # times 40h in the set's word at +8 (passed
; in DX to FAR_HEAP_INIT, which HEAP_INIT does not use); another letter is "Bad switch", a bad
; number "Invalid number after".
OPT_K:	call	NEXT_ARG_CHAR	;@15CE0
	xor	ah, ah	;@15CE3
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax	;@15CE5
	mov	word ptr ds:[ARG_TEXT_DEST], LIST_FILE_NAME	;@15CE8
	mov	bx, ax	;@15CEE
	mov	al, byte ptr ds:[OPTION_SWITCH_TEXT+2]	;@15CF0
	call	TO_LOWER	;@15CF3
	cmp	al, 68h	;@15CF6
	je	@@1	;@15CF8
	cmp	al, 73h	;@15CFA
	je	@@2	;@15CFC
	jmp	near ptr ERROR_BAD_SWITCH_ARG	;@15CFE
@@1:	call	PARSE_ARG_NUMBER	;@15D01
	jb	@@3	;@15D04
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@15D06
	mov	word ptr es:[di+OPTSET_HASH], ax	;@15D0A
	clc	;@15D0E
	ret	;@15D0F
@@2:	call	PARSE_ARG_NUMBER	;@15D10
	jb	@@3	;@15D13
	mov	bx, 40h	;@15D15
	mul	bx	;@15D18
	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@15D1A
	mov	word ptr es:[di+OPTSET_HEAP], ax	;@15D1E
	clc	;@15D22
	ret	;@15D23
@@3:	jmp	near ptr ERROR_INVALID_NUMBER_ARG	;@15D24
; OPT_L: the option /l: listing (/la expanded).
OPT_L:	call	PEEK_ARG_CHAR	;@15D27
	call	TO_LOWER	;@15D2A
	cmp	al, 61h	;@15D2D
	jne	@@1	;@15D2F
	call	NEXT_ARG_CHAR	;@15D31
	mov	ax, 8000h	;@15D34
	call	SET_OPTION_FLAGS	;@15D37
	mov	ax, ds	;@15D3A
	mov	es, ax	;@15D3C
@@1:	mov	si, DEFAULT_LIST_NAME	;@15D3E
	mov	di, NAME_BUFFER+400h	;@15D41
	call	COPY_STRING_3	;@15D44
	clc	;@15D47
	ret	;@15D48
; OPT_M: the option /m: case sensitivity, symbol length and passes (/ml /mx /mu /mv# /m#).
OPT_M:	call	PEEK_ARG_CHAR	;@15D49
	call	TO_LOWER	;@15D4C
	cmp	al, 6Ch	;@15D4F
	je	@@3	;@15D51
	cmp	al, 75h	;@15D53
	je	@@4	;@15D55
	cmp	al, 78h	;@15D57
	je	@@5	;@15D59
	cmp	al, 76h	;@15D5B
	je	@@6	;@15D5D
	call	PARSE_ARG_NUMBER	;@15D5F
	jae	@@1	;@15D62
	mov	ax, 5	;@15D64
@@1:	and	ax, ax	;@15D67
	jne	@@2	;@15D69
	inc	ax	;@15D6B
@@2:	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@15D6C
	mov	word ptr es:[di+OPTSET_PASSES], ax	;@15D70
	clc	;@15D74
	ret	;@15D75
@@3:	call	NEXT_ARG_CHAR	;@15D76
	xor	ah, ah	;@15D79
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax	;@15D7B
	mov	ax, 2	;@15D7E
	jmp	SET_OPTION_FLAGS	;@15D81
@@4:	call	NEXT_ARG_CHAR	;@15D84
	xor	ah, ah	;@15D87
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax	;@15D89
	mov	bx, 0FFFCh	;@15D8C
	xor	ax, ax	;@15D8F
	jmp	MERGE_OPTION_FLAGS	;@15D91
@@5:	call	NEXT_ARG_CHAR	;@15D94
	xor	ah, ah	;@15D97
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax	;@15D99
	mov	ax, 1	;@15D9C
	jmp	SET_OPTION_FLAGS	;@15D9F
@@6:	call	NEXT_ARG_CHAR	;@15DA2
	call	PARSE_ARG_NUMBER	;@15DA5
	jae	@@7	;@15DA8
	mov	ax, 20h	;@15DAA
@@7:	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@15DAD
	mov	word ptr es:[di+OPTSET_SIGLEN], ax	;@15DB1
	clc	;@15DB5
	ret	;@15DB6
; OPT_N: the option /n: no symbol tables in the listing.
OPT_N:	mov	ax, 80h	;@15DB7
	jmp	SET_OPTION_FLAGS	;@15DBA
; OPT_O: the option /o: overlay object code (/op Phar Lap fixups).
OPT_O:	call	PEEK_ARG_CHAR	;@15DBD
	call	TO_LOWER	;@15DC0
	cmp	al, 70h	;@15DC3
	je	@@1	;@15DC5
	mov	ax, 800h	;@15DC7
	jmp	short SET_OPTION_FLAGS	;@15DCA
@@1:	call	NEXT_ARG_CHAR	;@15DCC
	mov	ax, 100h	;@15DCF
	jmp	short SET_OPTION_FLAGS	;@15DD2
; OPT_P: the option /p: the protected-mode CS override check.
OPT_P:	mov	bx, NOWARN_TEXT+2	;@15DD4
	mov	si, WARN_CLASS_PRO	;@15DD7
	mov	cx, 3	;@15DDA
	jmp	OPT_TEXT_COPY	;@15DDD
; OPT_Q: the option /q: only the records needed for linking.
OPT_Q:	mov	ax, 4	;@15DE0
	jmp	short SET_OPTION_FLAGS	;@15DE3
; OPT_R: the option /r: real floating point.
OPT_R:	mov	bx, 0FDFFh	;@15DE5
	mov	ax, 40h	;@15DE8
	jmp	short MERGE_OPTION_FLAGS	;@15DEB
; OPT_S: the option /s: source segment order.
OPT_S:	mov	bx, 0FFEFh	;@15DED
	xor	ax, ax	;@15DF0
	jmp	short MERGE_OPTION_FLAGS	;@15DF2
; OPT_T: the option /t: terse: no messages on success.
OPT_T:	mov	ax, 400h	;@15DF4
	jmp	short SET_OPTION_FLAGS	;@15DF7
; OPT_V: the option /v, not on the help screen: accepted and ignored (carry clear).
OPT_V:	clc	;@15DF9
	ret	;@15DFA
; OPT_W: the option /w: warning level and warnings (/w0 /w1 /w2 /w-xxx /w+xxx).
OPT_W:	jmp	OPT_W_LEVEL	;@15DFB
; OPT_X: the option /x: false conditionals in the listing.
OPT_X:	mov	ax, 1000h	;@15DFE
	jmp	short SET_OPTION_FLAGS	;@15E01
; OPT_Z: the option /z: the source line with error messages.
OPT_Z:	call	PEEK_ARG_CHAR	;@15E03
	call	IS_ARG_SEPARATOR	;@15E06
	jne	OPT_Z_LETTER	;@15E09
	mov	ax, 2000h	;@15E0B
	jmp	short SET_OPTION_FLAGS	;@15E0E
; OPT_Z_LETTER: the letter after /z (kept at OPTION_SWITCH_TEXT+2 for messages): /zd sets the
; flags 8 (line numbers), /zi 4008h (full debug information), /zz 4000h (not on the help screen);
; any other letter is "Bad switch" (ERROR_BAD_SWITCH_ARG). Reached only from OPT_Z (formerly
; OPT_NUMBER_KIND).
OPT_Z_LETTER:	call	NEXT_ARG_CHAR	;@15E10
	xor	ah, ah	;@15E13
	mov	word ptr ds:[OPTION_SWITCH_TEXT+2], ax	;@15E15
	call	TO_LOWER	;@15E18
	cmp	al, 64h	;@15E1B
	je	@@1	;@15E1D
	cmp	al, 69h	;@15E1F
	je	@@2	;@15E21
	cmp	al, 7Ah	;@15E23
	je	@@3	;@15E25
	jmp	short @@4	;@15E27
@@1:	mov	ax, 8	;@15E29
	jmp	short SET_OPTION_FLAGS	;@15E2C
@@2:	mov	ax, 4008h	;@15E2E
	jmp	short SET_OPTION_FLAGS	;@15E31
@@3:	mov	ax, 4000h	;@15E33
	jmp	short SET_OPTION_FLAGS	;@15E36
; ERROR_INVALID_NUMBER_ARG: "**Fatal** Invalid number after" the switch.
ERROR_INVALID_NUMBER_ARG	label	near
	mov	dx, offset MSG_INVALID_NUMBER	;@15E38
	mov	si, OPTION_SWITCH_TEXT	;@15E3B
	jmp	ARG_ERROR	;@15E3E
; ERROR_BAD_SWITCH_ARG: "**Fatal** Bad switch:" the switch.
ERROR_BAD_SWITCH_ARG	label	near
@@4:	mov	dx, offset MSG_BAD_SWITCH	;@15E41
	mov	si, OPTION_SWITCH_TEXT	;@15E44
	jmp	ARG_ERROR	;@15E47
; SET_OPTION_FLAGS, MERGE_OPTION_FLAGS: the current option set's flags ([36E4h]+2) given the
; bits AX (or kept under the mask BX, then given AX).
SET_OPTION_FLAGS:	mov	bx, 0FFFFh	;@15E4A
MERGE_OPTION_FLAGS:	les	di, dword ptr ds:[CURRENT_OPTION_SET]	;@15E4D
	and	word ptr es:[di+OPTSET_FLAGS], bx	;@15E51
	or	word ptr es:[di+OPTSET_FLAGS], ax	;@15E55
	clc	;@15E59
	ret	;@15E5A
; OPT_I_PATH, OPT_DJ_TEXT: /i's path, and /d's or /j's text, added as option text.
OPT_I_PATH:	mov	word ptr ds:[ARG_TEXT_DEST], LIST_FILE_NAME	;@15E5B
	push	word ptr ds:[READING_CONFIG_FILE]	;@15E61
	call	COPY_ARG_TEXT	;@15E65
	xor	al, al	;@15E68
	mov	si, LIST_FILE_NAME	;@15E6A
	call	FIND_CHAR	;@15E6D
	cmp	si, LIST_FILE_NAME	;@15E70
	je	@@1	;@15E74
	mov	al, byte ptr [si-1]	;@15E76
	call	IS_PATH_SEPARATOR	;@15E79
	je	@@2	;@15E7C
@@1:	mov	word ptr [si], 5Ch	;@15E7E
@@2:	mov	si, LIST_FILE_NAME	;@15E82
	pop	ax	;@15E85
	cmp	al, 0	;@15E86
	jne	@@3	;@15E88
	xor	al, al	;@15E8A
	jmp	ADD_OPTION_TEXT	;@15E8C
@@3:	xor	al, al	;@15E8F
	jmp	near ptr ADD_OPTION_STRING	;@15E91
OPT_DJ_TEXT:	push	ax	;@15E94
	mov	byte ptr ds:[LIST_FILE_NAME], 0	;@15E95
	mov	word ptr ds:[ARG_TEXT_DEST], LIST_FILE_NAME	;@15E9A
	call	COPY_ARG_TEXT	;@15EA0
	pop	ax	;@15EA3
	or	al, al	;@15EA4
	je	@@2	;@15EA6
	cmp	byte ptr ds:[LIST_FILE_NAME], 0	;@15EA8
	je	OPT_D_EMPTY_RET	;@15EAD
	call	PEEK_ARG_CHAR	;@15EAF
	cmp	al, 3Dh	;@15EB2
	jne	@@1	;@15EB4
	call	NEXT_ARG_CHAR	;@15EB6
	mov	si, EQU_OPEN_TEXT	;@15EB9
	mov	di, LIST_FILE_NAME	;@15EBC
	call	APPEND_OPTION_TEXT	;@15EBF
	xor	al, al	;@15EC2
	mov	si, di	;@15EC4
	call	FIND_CHAR	;@15EC6
	mov	word ptr ds:[ARG_TEXT_DEST], si	;@15EC9
	call	near ptr READ_ARG_TEXT	;@15ECD
	mov	si, EQU_CLOSE_TEXT	;@15ED0
	mov	di, LIST_FILE_NAME	;@15ED3
	call	APPEND_OPTION_TEXT	;@15ED6
	jmp	short @@2	;@15ED9
@@1:	mov	si, EQU_EMPTY_TEXT	;@15EDB
	mov	di, LIST_FILE_NAME	;@15EDE
	call	APPEND_OPTION_TEXT	;@15EE1
@@2:	mov	si, LIST_FILE_NAME	;@15EE4
	xor	al, al	;@15EE7
	call	FIND_CHAR	;@15EE9
	mov	word ptr [si], 0Dh	;@15EEC
	mov	si, LIST_FILE_NAME	;@15EF0
	mov	al, 1	;@15EF3
	jmp	ADD_OPTION_TEXT	;@15EF5
; OPT_D_EMPTY_RET: return: where OPT_DJ_TEXT ends (15EADh) when /d has no symbol name, adding
; nothing; it follows OPT_DJ_TEXT (formerly OPT_Z_RET).
OPT_D_EMPTY_RET:	ret	;@15EF8
; OPT_W_LEVEL: /w's level or /w-xxx, /w+xxx warning name.
OPT_W_LEVEL:	call	PEEK_ARG_CHAR	;@15EF9
	mov	si, NOWARN_TEXT	;@15EFC
	cmp	al, 2Dh	;@15EFF
	je	@@3	;@15F01
	cmp	al, 2Bh	;@15F03
	je	@@2	;@15F05
	call	IS_ARG_SEPARATOR	;@15F07
	je	@@1	;@15F0A
	call	PARSE_ARG_NUMBER	;@15F0C
	jb	@@7	;@15F0F
	and	ax, ax	;@15F11
	je	@@4	;@15F13
@@1:	add	si, 2	;@15F15
	mov	bx, si	;@15F18
	mov	si, WARN_CLASS_ICG	;@15F1A
	mov	cx, 3	;@15F1D
	jmp	short OPT_TEXT_COPY	;@15F20
@@2:	add	si, 2	;@15F22
@@3:	push	si	;@15F25
	call	NEXT_ARG_CHAR	;@15F26
	pop	si	;@15F29
@@4:	mov	di, NOWARN_TEXT+7	;@15F2A
@@5:	push	si	;@15F2D
	call	PEEK_ARG_CHAR	;@15F2E
	call	IS_ARG_SEPARATOR	;@15F31
	je	@@6	;@15F34
	call	NEXT_ARG_CHAR	;@15F36
	pop	si	;@15F39
	cmp	di, NOWARN_TEXT+0Ah	; the end of the /w text area (a link-time address: the word-immediate form)	;@15F3A
	je	@@7	;@15F3E
	stosb	;@15F40
	jmp	@@5	;@15F41
@@6:	pop	si	;@15F43
	jmp	short OPT_TEXT_END	;@15F44
@@7:	mov	dx, offset MSG_INVALID_ARGUMENT	;@15F46
	mov	si, OPTION_SWITCH_TEXT	;@15F49
	jmp	ARG_ERROR	;@15F4C
; OPT_TEXT_COPY, OPT_TEXT_END: an option's text copied after its prefix, and ended (CR) as option
; text.
OPT_TEXT_COPY:	mov	di, NOWARN_TEXT+7	;@15F4F
	rep movsb	;@15F52
	mov	si, bx	;@15F54
OPT_TEXT_END:	mov	ax, 0Dh	;@15F56
	stosw	;@15F59
	mov	al, 1	;@15F5A
	call	ADD_OPTION_TEXT	;@15F5C
	clc	;@15F5F
	ret	;@15F60
; STARTUP_CODE_END: the end of C1459 and of the start-up code (DGROUP starts here).
STARTUP_CODE_END	label	byte
C1459	ends
	end	start
