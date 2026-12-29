; ERRORS.ASM: the errors and warnings of the assembly. ERROR_REPORT_FAR records one at its place in
; the source, REPORT_ERRORS gives them out in the order of the source, FORMAT_ERROR makes the line
; that is printed.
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
	public	ERRORS_INIT, DROP_PASS_ERRORS, ERROR_REPORT_FAR, ERRORS_REWIND, REPORT_ERRORS_HERE
	public	REPORT_ERRORS, ERROR_SOURCE_LINE, FORMAT_ERROR
; routines of the other modules
	extrn	APPEND_ES_STRING:near, APPEND_HEX_WORD:near, APPEND_SOURCE_PLACE:near, APPEND_STRING_BX:near
	extrn	COMPARE_SOURCE_POSITIONS:near, COUNT_ERROR:near, FAR_READ_SOURCE_LINE:near
	extrn	LIST_ERROR_TEXT:near, PRINT_ERROR:near, SOURCE_CONTEXT_NAME:near, SOURCE_FILE_LINE:near
	extrn	SOURCE_GOTO_LINE:near
	extrn	ALLOC_BLOCK:far, APPEND_TRIMMED:far, FAR_SYMBOL_NAME_MESSAGE:far, FREE_BLOCK:far
; the variables and tables of DATA.ASM this module uses
	extrn	BY_TEXT:abs, COLON_SPACE_TEXT:abs, ERRORS_TO_REPORT:abs, ERROR_LINE:abs, ERROR_LIST_HEAD:abs
	extrn	ERROR_LIST_TAIL:abs, ERROR_MERGE_POS:abs, ERROR_MESSAGES:abs, ERROR_PREFIX:abs
	extrn	ERROR_PRINT_ROUTINE:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs, FATAL_PREFIX:abs
	extrn	H_BYTES_TEXT:abs, LINE_SOURCE:abs, LINE_STATUS_FLAGS:abs, MAX_RECORDED_ERRORS:abs
	extrn	MAX_RECORDED_MESSAGES:abs, MESSAGES_TO_REPORT:abs, MODE_FLAGS:abs, NEXT_LISTED_ERROR:abs
	extrn	PASS_FLAGS:abs, RECORDED_ERROR_COUNT:abs, RECORDED_MESSAGE_COUNT:abs, SOURCE_LINE_NUMBER:abs
	extrn	WARNING_PREFIX:abs
C0F9B	segment byte public 'CODE'
	assume	cs:C0F9B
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

	end
