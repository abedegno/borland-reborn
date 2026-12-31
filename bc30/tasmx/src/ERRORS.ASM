; ERRORS.ASM: the errors and warnings of the assembly. ERROR_REPORT_FAR records one at its place in
; the source, REPORT_ERRORS gives them out in the order of the source, FORMAT_ERROR makes the line
; that is printed.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
	public	APPEND_DECIMAL, APPEND_DECIMAL_DIGIT, APPEND_ES_STRING, APPEND_HEX_BYTE
	public	APPEND_HEX_DIGIT, APPEND_HEX_WORD, APPEND_SOURCE_PLACE, APPEND_STRING_BX
	public	APPEND_STRING_BX_RET, APPEND_TRIMMED, COUNT_ERROR, DROP_PASS_ERRORS, ERRORS_INIT
	public	ERRORS_REWIND, ERROR_REPORT_FAR, ERROR_SOURCE_LINE, FORMAT_ERROR, PRINT_ERROR
	public	REPORT_ERRORS, REPORT_ERRORS_HERE
SEG1	segment byte public 'CODE'
	extrn	FAR_SYMBOL_NAME_MESSAGE:far
SEG1	ends
SEG2	segment byte public 'CODE'
	extrn	ADDRESS_HANDLE:far, ALLOC_BLOCK:far, COMPARE_SOURCE_POSITIONS:far
	extrn	FAR_READ_SOURCE_LINE:far, FREE_BLOCK:far, HANDLE_ADDRESS:far, LIST_ERROR_TEXT:far
	extrn	SOURCE_CONTEXT_NAME:far, SOURCE_FILE_LINE:far, SOURCE_GOTO_LINE:far
SEG2	ends
SEG3	segment byte public 'CODE'
SEG3	ends
	extrn	BY_TEXT:abs, COLON_SPACE_TEXT:abs, ERRORS_TO_REPORT:abs, ERROR_LINE:abs
	extrn	ERROR_LIST_HEAD:abs, ERROR_LIST_TAIL:abs, ERROR_MERGE_POS:abs, ERROR_MESSAGES:abs
	extrn	ERROR_PREFIX:abs, ERROR_PRINT_ROUTINE:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs
	extrn	FATAL_PREFIX:abs, H_BYTES_TEXT:abs, LINE_SOURCE:abs, LINE_STATUS_FLAGS:abs
	extrn	MAX_RECORDED_ERRORS:abs, MAX_RECORDED_MESSAGES:abs, MESSAGES_TO_REPORT:abs
	extrn	MODE_FLAGS:abs, NEXT_LISTED_ERROR:abs, OPTION_FLAGS:abs, PASS_FLAGS:abs
	extrn	RECORDED_ERROR_COUNT:abs, RECORDED_MESSAGE_COUNT:abs, SOURCE_LINE_NUMBER:abs
	extrn	WARNING_PREFIX:abs
SEG2	segment byte public 'CODE'
	assume	cs:SEG2
; ERRORS_INIT: no errors recorded (ERROR_LIST_HEAD on); far.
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
; source (ERR_SOURCE 0) and codes E_SYMBOL_ALREADY_DEFINED, E_SYMBOL_OTHER_KIND,
; E_USER_GENERATED_ERROR, E_RESERVED_WORD_AS_SYMBOL and E_MODULE_PASS_DEPENDENT; then ERRORS_REWIND.
DROP_PASS_ERRORS:	mov	ax, word ptr ds:[ERROR_LIST_HEAD]
@@1:	and	ax, ax
	jne	@@2
	jmp	ERRORS_REWIND
@@2:	call	far ptr HANDLE_ADDRESS
	push	word ptr es:[bp+ERR_NEXT]
	mov	cx, word ptr es:[bp+ERR_CODE]
	test	ch, 40h
	jne	@@7
	and	cx, ERRF_NUMBER
	cmp	cx, E_MODULE_PASS_DEPENDENT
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
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr FREE_BLOCK
	dec	word ptr ds:[RECORDED_ERROR_COUNT]
@@7:	pop	ax
	jmp	@@1
; ERROR_REPORT_FAR: record the error CX for the current line (DI, DX its operands): an error record
; in the list at ERROR_LIST_HEAD/ERROR_LIST_TAIL, or in a later pass merged in by place, replacing
; the same error recorded there before; a fatal error (ERRF_FATAL) is always recorded, otherwise it
; is dropped when the line has a forward reference pending (LINEF_FORWARD_REF) or, for an error (not
; a warning, ERRF_WARNING), when the line already has one (LINEF_ERROR_REPORTED) and MULTERRS is off
; (MODEF_MULTERRS); a fatal error then ends the assembly (FATAL_ERROR_CODE 0Ah, back to
; FATAL_EXIT_SP with carry).
ERROR_REPORT_FAR:	test	cx, ERRF_FATAL
	jne	@@3
	test	cx, ERRF_WARNING
	jne	@@1
	testflag	word ptr ds:[MODE_FLAGS], MODEF_MULTERRS
	jne	@@1
	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_ERROR_REPORTED
	je	@@1
	retf
@@1:	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	je	@@2
	retf
@@2:	test	cx, ERRF_WARNING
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
	call	far ptr ALLOC_BLOCK
	pop	cx
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr ds:[ERROR_LIST_TAIL], dx
	mov	word ptr es:[bp+ERR_PREV], cx
	mov	word ptr es:[bp+ERR_NEXT], 0
	jcxz	@@4
	push	ds
	push	bp
	push	es
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr HANDLE_ADDRESS
	mov	si, bp
	pop	bp
	mov	ax, word ptr es:[si+ERR_LINE]
	mov	dx, word ptr es:[si+ERR_SOURCE]
	call	far ptr COMPARE_SOURCE_POSITIONS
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
	test	ax, ERRF_SYMBOL+ERRF_BYTES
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
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+ERR_NEXT], cx
	pop	ds
	jmp	short @@14
@@13:	mov	word ptr ds:[ERROR_LIST_HEAD], cx
@@14:	pop	es
	pop	bp
	call	far ptr ADDRESS_HANDLE
	pop	bp
	mov	dx, 1
	call	far ptr FREE_BLOCK
@@15:	mov	cx, word ptr ds:[ERROR_MERGE_POS]
	mov	es, bx
	mov	si, bp
	push	bp
	push	es
	call	far ptr ADDRESS_HANDLE
	mov	dx, ax
	jcxz	@@16
	push	ds
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr HANDLE_ADDRESS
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
	test	word ptr es:[si+ERR_CODE], ERRF_FATAL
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
; ERRORS_REWIND: start from the first recorded error again, both for merging the next pass's errors
; (ERROR_MERGE_POS) and for putting them in the listing (NEXT_LISTED_ERROR).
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
	call	far ptr HANDLE_ADDRESS
	mov	si, bp
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	dx, word ptr ds:[LINE_SOURCE]
	mov	cx, word ptr es:[si+ERR_LINE]
	mov	di, word ptr es:[si+ERR_SOURCE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	jb	@@3
	jne	@@2
	push	es
	push	si
	call	FORMAT_ERROR
	mov	si, ERROR_LINE
	call	far ptr LIST_ERROR_TEXT
	pop	si
	pop	es
@@2:	mov	cx, word ptr es:[si+ERR_NEXT]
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
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	si, bp
	cmp	word ptr ds:[MESSAGES_TO_REPORT], 0
	je	@@4
	test	word ptr es:[si+ERR_CODE], ERRF_WARNING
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
	call	far ptr ALLOC_BLOCK
	call	far ptr HANDLE_ADDRESS
	mov	si, bp
	mov	word ptr es:[si+ERR_CODE], E_TOO_MANY_ERRORS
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
	call	far ptr ADDRESS_HANDLE
	mov	dx, 1
	call	far ptr FREE_BLOCK
	pop	si
	pop	es
@@5:	test	word ptr es:[si+ERR_CODE], ERRF_FATAL
	je	@@6
	push	es
	push	si
	call	PRINT_ERROR
	pop	si
	pop	es
@@6:	mov	ax, word ptr es:[si+ERR_NEXT]
	and	ax, ax
	je	@@3
	call	far ptr HANDLE_ADDRESS
	mov	si, bp
	jmp	@@5
; ERROR_SOURCE_LINE: (/z) the source line an error belongs to, read again from its file.
ERROR_SOURCE_LINE:	push	es
	push	si
	mov	dx, word ptr es:[si+ERR_SOURCE]
	mov	ax, word ptr es:[si+ERR_LINE]
	call	far ptr SOURCE_FILE_LINE
	and	dx, dx
	je	@@3
	call	far ptr SOURCE_GOTO_LINE
	mov	di, ERROR_LINE
	mov	cx, 1000h
	call	far ptr FAR_READ_SOURCE_LINE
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
; FORMAT_ERROR: the error ES:BP's message line at ERROR_LINE: its kind's prefix (fatal 4000h,
; warning 8000h, else error), the file and line, the macro and its line when the error is inside a
; macro expansion, and the message (01h and a pointer to it), followed by the symbol's name (code
; 1000h), a source's name (2000h) or " by n bytes" (800h) from its operands; ended by 0, DI just
; past it.
FORMAT_ERROR:	mov	bp, si
	mov	bx, ERROR_LINE
	test	word ptr es:[bp+ERR_CODE], ERRF_FATAL
	mov	si, FATAL_PREFIX
	jne	@@1
	test	word ptr es:[bp+ERR_CODE], ERRF_WARNING
	mov	si, ERROR_PREFIX
	je	@@1
	mov	si, WARNING_PREFIX
@@1:	call	APPEND_STRING_BX
	push	es
	push	bp
	mov	ax, word ptr es:[bp+ERR_LINE]
	mov	dx, word ptr es:[bp+ERR_SOURCE]
	call	far ptr SOURCE_FILE_LINE
	push	ax
	call	far ptr SOURCE_CONTEXT_NAME
	pop	ax
	call	APPEND_SOURCE_PLACE
	pop	bp
	pop	es
	push	es
	push	bp
	mov	ax, word ptr es:[bp+ERR_LINE]
	mov	dx, word ptr es:[bp+ERR_SOURCE]
	push	ax
	call	far ptr SOURCE_CONTEXT_NAME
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
	test	byte ptr es:[bp+5], 10h
	je	@@3
	mov	si, COLON_SPACE_TEXT
	call	APPEND_STRING_BX
	push	es
	push	bp
	mov	ax, word ptr es:[bp+ERR_ARG]
	call	far ptr HANDLE_ADDRESS
	call	far ptr FAR_SYMBOL_NAME_MESSAGE
	call	APPEND_TRIMMED
	pop	bp
	pop	es
	jmp	short @@6
@@3:	test	byte ptr es:[bp+5], 20h
	je	@@4
	mov	si, COLON_SPACE_TEXT
	call	APPEND_STRING_BX
	push	es
	push	bp
	mov	dx, word ptr es:[bp+ERR_ARG]
	call	far ptr SOURCE_CONTEXT_NAME
	mov	si, di
	call	APPEND_ES_STRING
	pop	bp
	pop	es
	jmp	short @@6
@@4:	test	byte ptr es:[bp+5], 8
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
; APPEND_SOURCE_PLACE: append to the message line at [BX] the zero-ended name at ES:DI, then "(n) "
; where n is AX+1 (AX is a zero-based line), or ": " when ES:BP is DGROUP (the "Command line" text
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
; APPEND_HEX_WORD, APPEND_HEX_BYTE, APPEND_HEX_DIGIT: AX as four hex digits, AL as two, or AL (0 to
; 0Fh) as one, at [BX] on.
APPEND_HEX_WORD:	xchg	al, ah
	call	APPEND_HEX_BYTE
	mov	al, ah
APPEND_HEX_BYTE:	mov	ch, al
	mov	cl, 4
	shr	al, cl
	call	APPEND_HEX_DIGIT
	mov	al, ch
	and	al, 0Fh
APPEND_HEX_DIGIT:	add	al, '0'
	cmp	al, '9'
	jbe	@@1
	add	al, 7
@@1:	mov	byte ptr [bx], al
	inc	bx
	ret
; APPEND_DECIMAL: AX in decimal at [BX] on, without leading zeros.
APPEND_DECIMAL:	mov	ch, '0'
	mov	si, 2710h
	call	APPEND_DECIMAL_DIGIT
	mov	si, 3E8h
	call	APPEND_DECIMAL_DIGIT
	mov	si, 64h
	call	APPEND_DECIMAL_DIGIT
	mov	si, 0Ah
	call	APPEND_DECIMAL_DIGIT
	mov	si, 1
	mov	ch, 0FFh
; APPEND_DECIMAL_DIGIT: the digit of AX for the power of ten SI, which is taken off AX, at [BX]. A
; digit equal to CH is left out: CH is "0" until a digit was written, then 0FFh.
APPEND_DECIMAL_DIGIT:	mov	cl, '0'-1
@@1:	inc	cl
	sub	ax, si
	jae	@@1
	add	ax, si
	cmp	cl, ch
	je	@@2
	mov	ch, 0FFh
	mov	byte ptr [bx], cl
	inc	bx
@@2:	ret
; APPEND_ES_STRING, APPEND_STRING_BX: copy the zero-ended string at ES:SI (or DS:SI) to [BX] on, BX
; left at its end (for building a message line).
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
; APPEND_TRIMMED: the CX characters at ES:DI to [BX] on, without leading blanks, controls as blanks.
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
; COUNT_ERROR: count the error record ES:BP. RECORDED_MESSAGE_COUNT goes up by one, and so does
; RECORDED_ERROR_COUNT unless ERR_CODE has 8000h (a warning). Each count is kept no higher than its
; most allowed (MAX_RECORDED_MESSAGES, MAX_RECORDED_ERRORS).
COUNT_ERROR:	inc	word ptr ds:[RECORDED_MESSAGE_COUNT]
	mov	ax, word ptr ds:[MAX_RECORDED_MESSAGES]
	cmp	ax, word ptr ds:[RECORDED_MESSAGE_COUNT]
	jae	@@1
	mov	word ptr ds:[RECORDED_MESSAGE_COUNT], ax
@@1:	test	word ptr es:[si+ERR_CODE], ERRF_WARNING
	jne	@@2
	inc	word ptr ds:[RECORDED_ERROR_COUNT]
	mov	ax, word ptr ds:[MAX_RECORDED_ERRORS]
	cmp	ax, word ptr ds:[RECORDED_ERROR_COUNT]
	jae	@@2
	mov	word ptr ds:[RECORDED_ERROR_COUNT], ax
@@2:	ret
; PRINT_ERROR: one recorded error: its source line under /z, then the message line, through the
; routine at ERROR_PRINT_ROUTINE.
PRINT_ERROR:	testflag	word ptr ds:[OPTION_FLAGS], OPTF_SHOW_LINES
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
	call	far ptr SOURCE_FILE_LINE
	pop	cx
	pop	di
	mov	bx, ERROR_LINE
	sub	di, bx
	jmp	word ptr ds:[ERROR_PRINT_ROUTINE]
SEG2	ends
	end
