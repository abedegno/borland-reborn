; LOCATION.ASM: the place in the program being assembled, and what is put there. The EMIT_ routines
; collect a line's bytes, FLUSH_EMITTED puts them in the segment and moves the location counter on;
; RESERVE_BYTES makes room; NOTE_ routines keep fixups and debug entries. Segments, structures and
; procedures are opened and closed here (SWITCH_SEGMENT, FINISH_STRUCTURE, OPEN_PROCEDURE). The
; PASS_ routines keep the lines that a further pass (/m) has to assemble again.
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
; what this module gives the others
	public	FREE_PENDING_LISTS, CHECK_OPEN_BLOCKS, NOTE_STRUC_MEMBER_DEBUG, NOTE_MLABEL_DEFINED
	public	NOTE_LABEL_DEFINED, NOTE_FRAME_ITEM_DEFINED, XREF_DEF_IF_LISTING, NOTE_STRUC_DEBUG_NAME
	public	XREF_NOTE_USE, NOTE_ARRAY_TYPE, LIST_EQUATE_IF, LIST_EQUATE_TEXT, DOLLAR_LOCATION
	public	CLEAR_EMITTED, CURRENT_LOCATION, FLUSH_EMITTED_ANY, FLUSH_EMITTED, INIT_COPY_VALUE
	public	NOTE_ADDRESS_FIXUP, NOTE_START_ADDRESS, NOTE_EMULATOR_FIXUP, NOTE_FIXUP_KIND, OPEN_NESTED_STRUCTURE
	public	PUSH_STRUCTURE, FINISH_STRUCTURE, STRUC_MEMBER_DONE, NOTE_DOSSEG, NOTE_INCLUDELIB
	public	NOTE_QDEBUG_COMMENT, NOTE_QDEBUG_COMMENT_END, QDEBUG_B, QDEBUG_E, NOTE_QDEBUG_SYMBOL
	public	NOTE_QDEBUG_LINE, NOTE_DEPENDENCY, NOTE_DUP_START, NOTE_DUP_END, OPEN_PROCEDURE
	public	SET_LOCAL_SCOPE_PROC, CLOSE_PROCEDURE, END_LOCAL_SCOPE, NOTE_MODULE, SET_LOCATION
	public	SWITCH_SEGMENT, CLOSE_SEGMENT, EMIT_OVERRIDE_BYTE, EMIT_PREFIX_BYTE, EMIT_SIZE_PREFIX_BYTE
	public	EMIT_BYTE, EMIT_WORD, EMIT_DWORD, EMIT_3WORDS, EMIT_BYTES, EMIT_LONG_VALUE, RESERVE_BYTES
	public	PASS_LIST_INIT, RECLAIM_PASS_BLOCK, PASS_NOTE_LINE, PASS_REPLAY_LIST, PASS_RUN
	public	PASS_REPLAY_LINES
; routines of the other modules
	extrn	DEBUG_PROC_TYPE:near, DEBUG_TYPE_FAR:near, EMIT_PENDING_PROLOG:near, ERROR_REPORT:near
	extrn	IS_EXTERNAL_SYMBOL:near, IS_FAR_PROC:near, IS_SCOPED_SYMBOL:near, LABEL_LOCATION:near
	extrn	MARK_SEGMENT_USED:near, MUL_32_RESULT:near, PASS_STATE_INIT:near, READ_SOURCE_LINE:near
	extrn	RESTORE_LINE_TEXT:near, SAVE_LINE_TEXT:near, SEGMENT_AND_GROUP:near, SEGMENT_LOCATION:near
	extrn	SEGMENT_SAVE_LOCATION:near, SEGMENT_USE32_FLAG:near, SELECT_DISPATCHER:near
	extrn	SET_SYMBOL_DEBUG_TYPE:near, STRUCTURE_TYPE:near, STRUC_DATA_ITEM:near, SYMBOL_KIND:near
	extrn	SYMBOL_NAME:near, SYMBOL_OBJ_ITEM:near, SYMBOL_SEGMENT:near, WRITE_OPERAND_TEXT:near
	extrn	ADDRESS_HANDLE:far, ALLOC_BLOCK:far, ALLOC_HANDLE:far, COMPARE_SOURCE_POSITIONS:far
	extrn	DEBUG_ENTRY_BEGIN_SCOPE:far, DEBUG_ENTRY_COMMENT:far, DEBUG_ENTRY_COMMENT_END:far
	extrn	DEBUG_ENTRY_END_SCOPE:far, DEBUG_ENTRY_STACK_SYMBOL:far, DEBUG_ENTRY_STATIC_SYMBOL:far
	extrn	DEBUG_ENTRY_TYPE_NAME:far, FAR_SET_SOURCE:far, FAR_XREF_NOTE_DEF:far, FAR_XREF_NOTE_USE:far
	extrn	FREE_BLOCK:far, FREE_HANDLE:far, HANDLE_ADDRESS:far, LIST_CLOSE_PAREN:far
	extrn	LIST_CODE_TEXT:far, LIST_DUP_COUNT:far, LIST_HEX_WITH_SUFFIX:far, LIST_LOCATION:far
	extrn	LIST_REP_PREFIX:far, LIST_RESERVED_BYTES:far, LIST_SEGMENT_PREFIX:far, LIST_SIZE_PREFIX:far
	extrn	NEW_DATA_ENTRY:far, NEW_DUP_ENTRY:far, NEW_OBJ_ARRAY_TYPE:far, NEW_OBJ_DEPENDENCY:far
	extrn	NEW_OBJ_DOSSEG:far, NEW_OBJ_INCLUDELIB:far, NEW_OBJ_MODEND:far, NEW_OBJ_MODULE:far
	extrn	NEW_OBJ_STACK_SYMBOL:far, NEW_OBJ_STATIC_SYMBOL:far, NEW_OBJ_STRUC_MEMBER:far
	extrn	NEW_OBJ_STRUC_TYPE:far, NEW_OBJ_TYPE_NAME:far, NEW_OBJ_UNION_TYPE:far, NOTE_DATA_FIXUP:far
	extrn	PUT_CODE_CHAR:far, RESERVE_ENTRY:far, SEGMENT_MOVE_TO:far, SEGMENT_ORG_ENTRY:far
	extrn	SMALL_ADDRESS_HANDLE:far, SOURCE_FILE_LINE:far, STORE_DATA_BYTES:far, STREAM_NOTE_LINE:far
	extrn	STREAM_NOTE_QDEBUG_LINE:far, TRIM_PENDING_DATA:far
; the variables and tables of DATA.ASM this module uses
	extrn	ANON_LABEL_COUNTER:abs, COND_DEPTH:abs, CURRENT_DATA_LIST:abs, CURRENT_PROC:abs
	extrn	CURRENT_SEGMENT:abs, CURRENT_STRUCTURE:abs, DUP_STACK:abs, EMITTED_BYTES:abs
	extrn	EMITTED_COUNT:abs, FIXUP_LOCATION_TYPES:abs, LINE_SOURCE:abs, LINE_START_ANON_LABEL:abs
	extrn	LINE_START_LOCATION:abs, LINE_STATUS_FLAGS:abs, LISTING_FLAGS:abs, LIST_FIXUP_MARK:abs
	extrn	LOCAL_SCOPE_PROC:abs, LOCATION_CHANGED:abs, LOCATION_COUNTER:abs, LOCATION_LISTED:abs
	extrn	MODEL_AND_LANGUAGE:abs, MODEL_PROLOG_TYPE:abs, MODE_FLAGS:abs, OPTION_FLAGS:abs
	extrn	PASSES_LEFT:abs, PASS_BLOCK_NEXT:abs, PASS_BLOCK_PARAS_LEFT:abs, PASS_EXPECTED_LOCATION:abs
	extrn	PASS_FLAGS:abs, PASS_LAST_STATE_ENTRY:abs, PASS_LINE_ROUTINE:abs, PASS_LIST_HEAD:abs
	extrn	PASS_STATE_SOURCE:abs, PASS_STOP_ROUTINE:abs, PASS_TAIL_LINK:abs, PREFIX_EMITTED:abs
	extrn	PROC_ARG_SIZE:abs, PROC_LANGUAGE_FLAGS:abs, PROC_LOCAL_SIZE:abs, PROC_STACK:abs
	extrn	RADIX_AND_STACK_FLAGS:abs, SCOPE_START_LINE:abs, SCOPE_START_SOURCE:abs, SEGMENT_STACK:abs
	extrn	SIMPLIFIED_SEG_DEPTH:abs, SOURCE_LINE_NUMBER:abs, START_LIST_FLAGS:abs
	extrn	START_MODE_FLAGS:abs, START_WARNING_FLAGS:abs, STRUCTURE_STACK:abs, STRUC_IS_UNION:abs
	extrn	STRUC_SIZE_SO_FAR:abs, TITLE_LENGTH:abs, STRUC_START_LOCATION:abs, USES_COUNT:abs
	extrn	USES_REGISTERS:abs, WARNING_FLAGS:abs
SEG1	segment word public 'CODE'
	assume	cs:SEG1
; FREE_PENDING_LISTS: the nesting stacks SEGMENT_STACK and DUP_STACK (blocks of 1 paragraph) and
; PROC_STACK (2 paragraphs) freed and emptied, at the start of a pass (PASS_START) and in ASSEMBLE.
FREE_PENDING_LISTS:	mov	ax, word ptr ds:[SEGMENT_STACK]
	mov	word ptr ds:[SEGMENT_STACK], 0
	call	@@2
	mov	ax, word ptr ds:[DUP_STACK]
	mov	word ptr ds:[DUP_STACK], 0
	call	@@2
	mov	ax, word ptr ds:[PROC_STACK]
	mov	word ptr ds:[PROC_STACK], 0
@@1:	and	ax, ax
	je	@@3
	call	far ptr HANDLE_ADDRESS
	push	word ptr es:[bp+PSAVE_NEXT]
	mov	dx, 2
	call	far ptr FREE_BLOCK
	pop	ax
	jmp	@@1
@@2:	and	ax, ax
	je	@@3
	call	far ptr HANDLE_ADDRESS
	push	word ptr es:[bp]
	mov	dx, 1
	call	far ptr FREE_BLOCK
	pop	ax
	jmp	@@2
@@3:	ret

; CHECK_OPEN_BLOCKS: at the end of the source, report and close what is still open: each open
; procedure (warning "Open procedure" when that warning is on, CLOSE_PROCEDURE), then the local
; debug scope ended (END_LOCAL_SCOPE), each open segment (warning "Open segment" when on,
; except for simplified segments, whose depth SIMPLIFIED_SEG_DEPTH is counted down;
; CLOSE_SEGMENT), an open conditional (warning "Open conditional" when on; nothing closed), and
; each open structure (error "Open structure definition", FINISH_STRUCTURE).
CHECK_OPEN_BLOCKS:	mov	di, word ptr ds:[CURRENT_PROC]
	and	di, di
	je	@@2
	test	word ptr ds:[WARNING_FLAGS], WARNF_OPP
	je	@@1
	mov	cx, E_OPEN_PROCEDURE+ERRF_WARNING+ERRF_SYMBOL
	call	ERROR_REPORT
@@1:	call	CLOSE_PROCEDURE
	jmp	CHECK_OPEN_BLOCKS
@@2:	call	END_LOCAL_SCOPE
@@3:	mov	di, word ptr ds:[CURRENT_SEGMENT]
	and	di, di
	je	@@6
	cmp	byte ptr ds:[SIMPLIFIED_SEG_DEPTH], 0
	jne	@@5
	test	word ptr ds:[WARNING_FLAGS], WARNF_OPS
	je	@@4
	mov	cx, E_OPEN_SEGMENT+ERRF_WARNING+ERRF_SYMBOL
	call	ERROR_REPORT
@@4:	call	CLOSE_SEGMENT
	jmp	@@3
@@5:	dec	byte ptr ds:[SIMPLIFIED_SEG_DEPTH]
	jmp	@@4
@@6:	cmp	byte ptr ds:[COND_DEPTH], 0
	je	@@7
	test	word ptr ds:[WARNING_FLAGS], WARNF_OPI
	je	@@7
	mov	cx, E_OPEN_CONDITIONAL+ERRF_WARNING
	call	ERROR_REPORT
@@7:	mov	di, word ptr ds:[CURRENT_STRUCTURE]
	and	di, di
	je	@@8
	mov	cx, E_OPEN_STRUCTURE_DEFINITION+ERRF_SYMBOL
	call	ERROR_REPORT
	call	FINISH_STRUCTURE
	jmp	@@7
@@8:	ret

; NOTE_STRUC_MEMBER_DEBUG: with debug information (/zi, not in PASSF_LISTONLY and PASSF_REPLAY), a
; structure member's type item for Turbo Debugger (NEW_OBJ_STRUC_MEMBER, kind OBJK_STRUC_MEMBER),
; for a data definition inside a structure (DEFINE_DATA): its offset DX:AX, its type BX and, when CX
; is not 0, the name of the member symbol CX.
NOTE_STRUC_MEMBER_DEBUG:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@2
@@1:	ret
@@2:	push	si
	mov	si, ax
	jcxz	@@3
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_NAME
	call	far ptr SMALL_ADDRESS_HANDLE
@@3:	mov	di, dx
	mov	bp, bx
	call	far ptr NEW_OBJ_STRUC_MEMBER
	pop	si
	ret

; NOTE_MLABEL_DEFINED: NOTE_LABEL_DEFINED for a label kept per source place (KIND_PLACE_LABEL, made
; by DEFINE_PLACE_LABEL in NAMED_COLON): in the listing pass its location and cross-reference; with
; debug information (not in PASSF_LISTONLY and PASSF_REPLAY) its symbol number BX and always a debug
; entry of kind 6 (NOTE_LABEL_DEBUG_ENTRY) at DX:AX in the segment CX, which, unlike
; NOTE_LABEL_DEFINED, it takes from its caller unchecked (NAMED_COLON leaves no segment in CX).
NOTE_MLABEL_DEFINED:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@2
@@1:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@4
	ret
@@2:	call	LIST_LOCATION_KEEP_ES
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@1
@@3:	ret
@@4:	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@3
	call	SET_SYMBOL_DEBUG_TYPE
	push	si
	mov	si, ax
	push	dx
	jmp	short NOTE_LABEL_DEBUG_ENTRY
; NOTE_LABEL_DEFINED, NOTE_FRAME_ITEM_DEFINED: a label's (or a frame item's) definition: in the
; listing pass its listing location and cross-reference (a frame item: only the cross-reference),
; and with debug information its symbol number and local symbol record: a label's
; (NOTE_LABEL_DEBUG_ENTRY, or NOTE_LABEL_GLOBAL for a label with no local scope: IS_SCOPED_SYMBOL)
; only inside a segment (CURRENT_SEGMENT), a frame item's through DEBUG_ENTRY_STACK_SYMBOL or, for a
; global name, NEW_OBJ_STACK_SYMBOL.
NOTE_LABEL_DEFINED:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@2
@@1:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@4
	ret
@@2:	call	LIST_LOCATION_KEEP_ES
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@1
@@3:	ret
@@4:	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@3
	call	SET_SYMBOL_DEBUG_TYPE
	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	jcxz	@@3
	push	si
	mov	si, ax
	push	dx
	call	far ptr ADDRESS_HANDLE
	call	IS_SCOPED_SYMBOL
	je	NOTE_LABEL_GLOBAL
; NOTE_LABEL_DEBUG_ENTRY: the end of NOTE_LABEL_DEFINED (and NOTE_MLABEL_DEFINED): a label's debug
; local symbol as a debug entry of kind 6 (DEBUG_ENTRY_STATIC_SYMBOL): the object items of the
; segment CX and its group (SEGMENT_AND_GROUP), the name (SMALL_ADDRESS_HANDLE), the offset DX:AX
; (SI and the caller's pushed DX) and BX; NOTE_LABEL_GLOBAL, for a global label (no local scope,
; IS_SCOPED_SYMBOL), an object item instead (NEW_OBJ_STATIC_SYMBOL).
NOTE_LABEL_DEBUG_ENTRY:	push	es
	push	bp
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_AND_GROUP
	pop	bp
	pop	es
	push	bx
	mov	bx, ax
	mov	dx, cx
	call	SYMBOL_NAME
	call	far ptr SMALL_ADDRESS_HANDLE
	pop	bp
	pop	di
	call	far ptr DEBUG_ENTRY_STATIC_SYMBOL
	pop	si
	ret
; NOTE_LABEL_GLOBAL: as NOTE_LABEL_DEBUG_ENTRY for a label with no local scope (SYM_SCOPE 0): the
; local symbol record written at once (NEW_OBJ_STATIC_SYMBOL).
NOTE_LABEL_GLOBAL:	push	es
	push	bp
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_AND_GROUP
	pop	bp
	pop	es
	push	bx
	mov	bx, ax
	mov	dx, cx
	call	SYMBOL_NAME
	call	far ptr SMALL_ADDRESS_HANDLE
	pop	bp
	pop	di
	call	far ptr NEW_OBJ_STATIC_SYMBOL
	pop	si
	ret
NOTE_FRAME_ITEM_DEFINED:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@2
@@1:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@4
	ret
@@2:	call	XREF_NOTE_DEF
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@1
@@3:	ret
@@4:	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@3
	call	SET_SYMBOL_DEBUG_TYPE
	push	si
	mov	si, ax
	push	dx
	call	far ptr ADDRESS_HANDLE
	call	IS_SCOPED_SYMBOL
	je	@@5
	call	SYMBOL_NAME
	call	far ptr SMALL_ADDRESS_HANDLE
	pop	di
	mov	bp, bx
	call	far ptr DEBUG_ENTRY_STACK_SYMBOL
	pop	si
	ret
@@5:	call	SYMBOL_NAME
	call	far ptr SMALL_ADDRESS_HANDLE
	pop	di
	mov	bp, bx
	call	far ptr NEW_OBJ_STACK_SYMBOL
	pop	si
	ret

; XREF_NOTE_USE, XREF_NOTE_DEF, XREF_DEF_IF_LISTING: in the listing pass, note a use (or the
; definition) of the symbol ES:BP for the cross-reference.
XREF_DEF_IF_LISTING:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	XREF_NOTE_DEF
	ret

; LIST_LOCATION_KEEP_ES: LIST_LINE_LOCATION with ES kept, then XREF_NOTE_DEF.
LIST_LOCATION_KEEP_ES:	push	es
	push	bp
	call	LIST_LINE_LOCATION
	pop	bp
	pop	es
XREF_NOTE_DEF:	push	si
	push	es
	push	bp
	push	ax
	push	bx
	call	far ptr ADDRESS_HANDLE
	call	far ptr FAR_XREF_NOTE_DEF
	pop	bx
	pop	ax
	pop	bp
	pop	es
	pop	si
	ret

; NOTE_STRUC_DEBUG_NAME: a structure's or record's name (the symbol ES:BP, its debug type BX) for
; the debug information: a debug entry of kind 8 (DEBUG_ENTRY_TYPE_NAME) when it has a local scope
; (IS_SCOPED_SYMBOL), else a local symbols object item (NEW_OBJ_TYPE_NAME).
NOTE_STRUC_DEBUG_NAME:	call	far ptr ADDRESS_HANDLE
	call	IS_SCOPED_SYMBOL
	je	@@1
	call	SYMBOL_NAME
	call	far ptr SMALL_ADDRESS_HANDLE
	mov	bp, bx
	call	far ptr DEBUG_ENTRY_TYPE_NAME
	ret
@@1:	call	SYMBOL_NAME
	call	far ptr SMALL_ADDRESS_HANDLE
	mov	bp, bx
	call	far ptr NEW_OBJ_TYPE_NAME
	ret
XREF_NOTE_USE:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	push	si
	push	es
	push	bp
	push	bx
	push	dx
	call	far ptr FAR_XREF_NOTE_USE
	pop	dx
	pop	bx
	pop	bp
	pop	es
	pop	si
	ret

; NOTE_ARRAY_TYPE: with debug information, an array type (DUP: the count times the element size).
NOTE_ARRAY_TYPE:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@2
@@1:	ret
@@2:	push	si
	mov	si, ax
	mov	di, dx
	xchg	bx, bp
	call	MUL_32_RESULT
	mov	ax, bx
	mov	dx, cx
	mov	bx, bp
	call	far ptr NEW_OBJ_ARRAY_TYPE
	pop	si
	ret

; LIST_EQUATE_IF: LIST_EQUATE when listing.
LIST_EQUATE_IF:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	LIST_EQUATE
	ret
; LIST_EQUATE, LIST_EQUATE_TEXT: "= " and an equate's value in the listing's code field: the operand
; ES (WRITE_OPERAND_TEXT), or for LIST_EQUATE_TEXT, only in the listing pass, the text BX of CX
; letters (LIST_CODE_TEXT).
LIST_EQUATE	label	near
@@1:	push	si
	push	es
	push	bp
	mov	al, '='
	call	far ptr PUT_CODE_CHAR
	mov	al, ' '
	call	far ptr PUT_CODE_CHAR
	pop	bp
	pop	es
	call	WRITE_OPERAND_TEXT
	pop	si
	ret
LIST_EQUATE_TEXT:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	push	si
	push	es
	push	bp
	push	bx
	push	cx
	mov	al, '='
	call	far ptr PUT_CODE_CHAR
	mov	al, ' '
	call	far ptr PUT_CODE_CHAR
	pop	cx
	pop	di
	push	di
	push	cx
	push	ss
	pop	es
	call	far ptr LIST_CODE_TEXT
	pop	cx
	pop	bx
	pop	bp
	pop	es
	pop	si
	ret

; DOLLAR_LOCATION: DX:AX = the location for $: the location counter, or inside DUP blocks (whose
; location counter counts from 0) the location where the outermost open DUP block started (the
; last block of the DUP_STACK chain, +4).
DOLLAR_LOCATION:	mov	cx, word ptr ds:[DUP_STACK]
	jcxz	@@2
@@1:	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	cx, word ptr es:[bp+DSAVE_NEXT]
	and	cx, cx
	jne	@@1
	mov	ax, word ptr es:[bp+DSAVE_LOC]
	mov	dx, word ptr es:[bp+DSAVE_LOC+2]
	ret
@@2:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	ret

; CLEAR_EMITTED: start the line with no code bytes ([EMITTED_COUNT], [LIST_FIXUP_MARK] cleared).
CLEAR_EMITTED:	xor	ax, ax
	mov	byte ptr ds:[LIST_FIXUP_MARK], al
	mov	word ptr ds:[EMITTED_COUNT], ax
	ret

; CURRENT_LOCATION: DX:AX = the location counter after the line's code bytes so far.
CURRENT_LOCATION:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	add	ax, word ptr ds:[EMITTED_COUNT]
	adc	dx, 0
	ret

; FLUSH_EMITTED_ANY: FLUSH_EMITTED without the structure-definition check, and without marking the
; segment used (MARK_SEGMENT_USED) or noting the /zd line number: the bytes go straight to
; STORE_EMITTED (data items, also inside a structure).
FLUSH_EMITTED_ANY:	mov	cx, word ptr ds:[EMITTED_COUNT]
	jcxz	ADVANCE_LOCATION_RET
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	and	ax, ax
	je	ERROR_NO_SEGMENT
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	STORE_EMITTED
	push	ax
	call	LIST_LINE_LOCATION
	pop	ax
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	ADVANCE_LOCATION
	jmp	short STORE_EMITTED

; FLUSH_EMITTED: give the current line's code bytes ([EMITTED_COUNT]) to the current segment
; ([CURRENT_DATA_LIST]); in a structure definition that is an error, and with no segment open
; another.
FLUSH_EMITTED:	mov	cx, word ptr ds:[EMITTED_COUNT]
	jcxz	ADVANCE_LOCATION_RET
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	ERROR_IN_STRUCTURE
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	and	ax, ax
	je	ERROR_NO_SEGMENT
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	@@1
	push	ax
	call	LIST_LINE_LOCATION
	pop	ax
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	ADVANCE_LOCATION
@@1:	push	ax
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	call	MARK_SEGMENT_USED
	test	word ptr ds:[OPTION_FLAGS], OPTF_LINE_NUMBERS
	jne	FLUSH_NOTE_LINE

; STORE_EMITTED: give the line's code bytes (EMITTED_BYTES, [EMITTED_COUNT] of them) to the
; segment's data at the location counter.
STORE_EMITTED:	push	si
	mov	si, EMITTED_BYTES
	mov	cx, word ptr ds:[EMITTED_COUNT]
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	far ptr STORE_DATA_BYTES
	pop	si

; ADVANCE_LOCATION: move the location counter past the line's code bytes; beyond 64K it is
; "Location counter overflow" in a 16-bit segment.
ADVANCE_LOCATION:	mov	ax, word ptr ds:[EMITTED_COUNT]
	add	word ptr ds:[LOCATION_COUNTER], ax
	jb	ADVANCE_LOCATION_HIGH
; ADVANCE_LOCATION_RET: ADVANCE_LOCATION's return, shared as the exit for no bytes to flush.
ADVANCE_LOCATION_RET:	ret

; ERROR_IN_STRUCTURE: "Directive not allowed inside structure definition".
ERROR_IN_STRUCTURE:	and	byte ptr ds:[LINE_STATUS_FLAGS], not LINEF_FORWARD_REF
	mov	cx, E_NOT_ALLOWED_IN_STRUCTURE
	jmp	ERROR_REPORT
; ERROR_NO_SEGMENT: "Code or data emission to undeclared segment".
ERROR_NO_SEGMENT:	mov	cx, E_NO_SEGMENT_OPEN
	jmp	ERROR_REPORT

; ADVANCE_LOCATION_HIGH: the carry into the location counter's high word; "Location counter
; overflow" unless the segment is 32-bit.
ADVANCE_LOCATION_HIGH:	inc	word ptr ds:[LOCATION_COUNTER+2]
	je	@@1
	call	SEGMENT_IS_32
	jne	ADVANCE_LOCATION_RET
@@1:	jmp	WARN_LOCATION_OVERFLOW

; FLUSH_NOTE_LINE: FLUSH_EMITTED's /zd step (OPTF_LINE_NUMBERS): in the last pass, outside a
; structure and a DUP block, and unless a prefix was emitted alone before (PREFIX_EMITTED, cleared
; here), the source line (SOURCE_FILE_LINE: file and line) noted in the line-number stream
; (STREAM_NOTE_LINE) with the current segment and its group (SEGMENT_AND_GROUP) and the location
; counter; then STORE_EMITTED.
FLUSH_NOTE_LINE:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	STORE_EMITTED
	xor	cx, cx
	cmp	word ptr ds:[CURRENT_STRUCTURE], cx
	jne	STORE_EMITTED
	cmp	word ptr ds:[DUP_STACK], cx
	jne	STORE_EMITTED
	cmp	byte ptr ds:[PREFIX_EMITTED], cl
	mov	byte ptr ds:[PREFIX_EMITTED], cl
	jne	STORE_EMITTED
	mov	dx, word ptr ds:[LINE_SOURCE]
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	push	si
	call	far ptr SOURCE_FILE_LINE
	pop	si
	mov	dx, cx
	push	ax
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_AND_GROUP
	mov	bp, cx
	mov	cx, ax
	pop	di
	mov	ax, dx
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	push	si
	call	far ptr STREAM_NOTE_LINE
	pop	si
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	jmp	STORE_EMITTED

; TRIM_DATA_AT_LOCATION: when there is a current data list (CURRENT_DATA_LIST nonzero),
; TRIM_PENDING_DATA with it and the location counter (BX low word, DX high word): a segment's
; pending data entry is cut to end at the location counter. SI is kept. Called by PASS_RUN after
; each line.
TRIM_DATA_AT_LOCATION:	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	and	ax, ax
	je	@@1
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	push	si
	call	far ptr TRIM_PENDING_DATA
	pop	si
@@1:	ret

; INIT_COPY_VALUE: a data-bytes entry's default value bytes (CX at ES:DI) copied to EMITTED_BYTES,
; listed in the listing pass, then flushed (FOR_EACH_MEMBER's tables at MEMBER_INIT_ROUTINES,
; STRUC_DEFAULT_ROUTINES and MEMBER_EMIT_ROUTINES; see INIT_DUP_BLOCK).
INIT_COPY_VALUE:	push	es
	pop	ds
	push	ss
	pop	es
	mov	si, di
	mov	di, EMITTED_BYTES
	mov	bx, di
	push	cx
	rep movsb
	pop	cx
	push	ss
	pop	ds
	mov	word ptr ds:[EMITTED_COUNT], cx
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	@@1
	mov	ax, cx
	call	LIST_CODE_BYTES
@@1:	jmp	FLUSH_EMITTED_ANY

; NOTE_ADDRESS_FIXUP: an address in a structure's default value noted as a fixup (or, when
; listing, its kind as the listing's fixup letter).
NOTE_ADDRESS_FIXUP:	cmp	word ptr ds:[CURRENT_DATA_LIST], 0
	je	@@4
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@2
@@1:	push	si
	mov	si, ax
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	call	far ptr NOTE_DATA_FIXUP
	pop	si
	ret
@@2:	sub	bx, word ptr ds:[LOCATION_COUNTER]
	sbb	dx, word ptr ds:[LOCATION_COUNTER+2]
	or	bx, dx
	mov	al, 2
	jne	@@3
	and	cl, 1Ch
	mov	al, 5
	je	@@3
	sub	cl, 4
	mov	al, 1
	je	@@3
	sub	cl, 4
	mov	al, 4
	je	@@3
	sub	cl, 4
	mov	al, 3
	je	@@3
	sub	cl, 4
	mov	al, 6
	je	@@3
	sub	cl, 4
	mov	al, 1
	je	@@3
	mov	al, 3
@@3:	mov	byte ptr ds:[LIST_FIXUP_MARK], al
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@1
	ret
@@4:	mov	cx, E_NO_SEGMENT_OPEN
	jmp	ERROR_REPORT
; NOTE_START_ADDRESS: in the last pass, END's MODEND object item (NEW_OBJ_MODEND): with a start
; address (CL nonzero) the object items of the frame symbol BX and the segment symbol DI
; (SYMBOL_OBJ_ITEM; NEW_OBJ_MODEND keeps them, and OBJ_WRITE_MODEND reads their OBJ_INDEX), the
; offset DX:AX and AL = 0C1h; without one (CL 0) AL = 0. Called by END_START_ADDRESS and
; NO_START_ADDRESS.
NOTE_START_ADDRESS:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	NOTE_START_ADDRESS_RET
	push	si
	push	cx
	and	cl, cl
	jne	@@1
	xor	al, al
	jmp	short START_ADDRESS_DONE
@@1:	push	ax
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
; START_ADDRESS_ITEM, START_ADDRESS_DONE: END's start address: its frame and target indexes, the
; MODEND item.
START_ADDRESS_ITEM	label	near
	pop	bx
	call	SYMBOL_OBJ_ITEM
	mov	si, ax
	mov	ax, di
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_OBJ_ITEM
	mov	di, ax
	mov	al, 0C1h
START_ADDRESS_DONE:	call	far ptr NEW_OBJ_MODEND
	pop	cx
	pop	si
; NOTE_START_ADDRESS_RET: START_ADDRESS_DONE's return, also the exit when this is not the last pass.
NOTE_START_ADDRESS_RET:	ret

; NOTE_EMULATOR_FIXUP: an FPU emulator fixup (location kind 44h).
NOTE_EMULATOR_FIXUP:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@1
	push	cx
	push	si
	mov	cl, 44h
	mov	si, ax
	mov	di, ax
	xor	ch, ch
	jmp	short NOTE_FIXUP_AT
@@1:	ret

; NOTE_FIXUP_KIND, NOTE_FIXUP_FROM, NOTE_FIXUP_LISTED: a fixup's location kind; when listing,
; its kind noted for the listing's fixup letter.
NOTE_FIXUP_KIND:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	NOTE_FIXUP_LISTED
; NOTE_FIXUP_FROM: NOTE_FIXUP_FROM in tasm, past the listing: the fixup of location kind AL to
; the target BX, frame DI: their indexes and the location type (FIXUP_LOCATION_TYPES, by DH and
; OPTF_PHAR_LAP), on to NOTE_FIXUP_AT.
NOTE_FIXUP_FROM:	push	cx
	push	si
	mov	cl, al
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
; NOTE_FIXUP_ITEMS, NOTE_FIXUP_AT: a fixup's frame and target indexes and its location type (the
; table at FIXUP_LOCATION_TYPES), stored at the emitted bytes' place.
NOTE_FIXUP_ITEMS	label	near
	call	SYMBOL_OBJ_ITEM
	mov	si, ax
	mov	ax, di
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_OBJ_ITEM
	mov	di, ax
	xor	ch, ch
	mov	bx, cx
	shl	bx, 1
	cmp	dh, 2	; (*1)
	je	@@1
	add	bx, 40h
	test	word ptr ds:[OPTION_FLAGS], OPTF_PHAR_LAP
	je	@@1
	add	bx, 40h
@@1:	mov	cx, word ptr [bx+FIXUP_LOCATION_TYPES]
NOTE_FIXUP_AT:	xor	ax, ax
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	add	bx, word ptr ds:[EMITTED_COUNT]
	adc	dx, ax
	add	bl, ch
	adc	bh, al
	adc	dx, ax
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	and	ax, ax
	je	ERROR_EMIT_NO_SEGMENT
	call	far ptr NOTE_DATA_FIXUP
	pop	si
	pop	cx
	ret
NOTE_FIXUP_LISTED:	push	ax
	and	al, 7
	mov	byte ptr ds:[LIST_FIXUP_MARK], al
	mov	ax, di
	call	IS_EXTERNAL_SYMBOL
	pop	ax
	je	@@1
	or	byte ptr ds:[LIST_FIXUP_MARK], 8
@@1:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	NOTE_FIXUP_FROM
	ret

; ERROR_EMIT_NO_SEGMENT: "Code or data emission to undeclared segment" for a fixup.
ERROR_EMIT_NO_SEGMENT:	mov	cx, E_NO_SEGMENT_OPEN
	call	ERROR_REPORT
	pop	si
	pop	cx
	ret

; OPEN_NESTED_STRUCTURE: a nested structure or union inside a structure being defined: a new data
; entry in the current data list at the location counter (NEW_DATA_ENTRY), then PUSH_STRUCTURE makes
; it the current data list (BL: STRUC_KIND, nonzero for a union).
OPEN_NESTED_STRUCTURE:	push	si
	push	bx
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	far ptr NEW_DATA_ENTRY
	pop	bx
	pop	si

; PUSH_STRUCTURE: a structure or union begins (OPEN_STRUCTURE, or nested through
; OPEN_NESTED_STRUCTURE): a block chained at STRUCTURE_STACK saves the enclosing state (data list,
; location counter, size so far, union flag); then AX becomes the current data list, BL the union
; flag (STRUC_IS_UNION), the size so far 0 and STRUC_START_LOCATION the location counter; listed in
; the listing pass.
PUSH_STRUCTURE:	push	si
	mov	dx, ax
	mov	ax, 1
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	call	far ptr HANDLE_ADDRESS
	mov	cx, word ptr ds:[STRUCTURE_STACK]
	mov	word ptr es:[bp+SSAVE_NEXT], cx
	mov	word ptr ds:[STRUCTURE_STACK], ax
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	mov	word ptr es:[bp+SSAVE_LIST], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr es:[bp+SSAVE_LOC], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr es:[bp+SSAVE_LOC+2], ax
	mov	ax, word ptr ds:[STRUC_SIZE_SO_FAR]
	mov	word ptr es:[bp+SSAVE_SIZE], ax
	mov	ax, word ptr ds:[STRUC_SIZE_SO_FAR+2]
	mov	word ptr es:[bp+SSAVE_SIZE+2], ax
	mov	al, byte ptr ds:[STRUC_IS_UNION]
	mov	byte ptr es:[bp+SSAVE_UNION], al
	mov	byte ptr ds:[STRUC_IS_UNION], bl
	mov	word ptr ds:[CURRENT_DATA_LIST], dx
	xor	ax, ax
	mov	word ptr ds:[STRUC_SIZE_SO_FAR], ax
	mov	word ptr ds:[STRUC_SIZE_SO_FAR+2], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[STRUC_START_LOCATION], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr ds:[STRUC_START_LOCATION+2], ax
	pop	si
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	jmp	LIST_LINE_LOCATION
; FINISH_STRUCTURE_RET: a bare return, also FINISH_STRUCTURE's exit when no structure is open.
FINISH_STRUCTURE_RET:	ret

; FINISH_STRUCTURE: the innermost open structure or union (STRUCTURE_STACK; nothing when none)
; ends: its end placed (SEGMENT_MOVE_TO), the enclosing state restored from the block; for the
; outermost one, with debug information, its type item (NEW_OBJ_STRUC_TYPE or NEW_OBJ_UNION_TYPE)
; and name (NOTE_STRUC_DEBUG_NAME), and CURRENT_STRUCTURE cleared; for a nested one the location
; moved past its size ("Location counter overflow" on a carry); then STRUC_MEMBER_DONE for the
; enclosing one.
FINISH_STRUCTURE:	mov	cx, word ptr ds:[STRUCTURE_STACK]
	jcxz	FINISH_STRUCTURE_RET
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	je	@@2
	push	word ptr ds:[LOCATION_COUNTER]
	push	word ptr ds:[LOCATION_COUNTER+2]
	cmp	byte ptr ds:[STRUC_IS_UNION], 0
	je	@@1
	mov	ax, word ptr ds:[STRUC_SIZE_SO_FAR]
	add	word ptr ds:[LOCATION_COUNTER], ax
	mov	ax, word ptr ds:[STRUC_SIZE_SO_FAR+2]
	add	word ptr ds:[LOCATION_COUNTER+2], ax
@@1:	call	LIST_LINE_LOCATION
	pop	word ptr ds:[LOCATION_COUNTER+2]
	pop	word ptr ds:[LOCATION_COUNTER]
@@2:	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	push	si
	mov	si, bx
	mov	di, dx
	call	far ptr SEGMENT_MOVE_TO
	pop	si
	mov	ax, word ptr ds:[STRUCTURE_STACK]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+SSAVE_NEXT]
	mov	word ptr ds:[STRUCTURE_STACK], ax
	and	ax, ax
	jne	@@6
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@5
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	je	@@5
	push	es
	push	bp
	push	si
	mov	ax, word ptr ds:[CURRENT_STRUCTURE]
	call	far ptr HANDLE_ADDRESS
	call	STRUC_DATA_ITEM
	call	STRUCTURE_TYPE
	push	bx
	mov	ax, word ptr ds:[CURRENT_STRUCTURE]
	call	far ptr HANDLE_ADDRESS
	push	es
	push	bp
	call	SYMBOL_NAME
	call	far ptr SMALL_ADDRESS_HANDLE
	mov	bp, bx
	mov	si, word ptr ds:[STRUC_SIZE_SO_FAR]
	mov	di, word ptr ds:[STRUC_SIZE_SO_FAR+2]
	cmp	byte ptr ds:[STRUC_IS_UNION], 0
	je	@@3
	call	far ptr NEW_OBJ_UNION_TYPE
	jmp	short @@4
@@3:	call	far ptr NEW_OBJ_STRUC_TYPE
@@4:	pop	bp
	pop	es
	pop	bx
	call	NOTE_STRUC_DEBUG_NAME
	pop	si
	pop	bp
	pop	es
	xor	ax, ax
@@5:	mov	word ptr ds:[CURRENT_STRUCTURE], ax
@@6:	mov	ax, word ptr es:[bp+SSAVE_LIST]
	mov	word ptr ds:[CURRENT_DATA_LIST], ax
	mov	al, byte ptr es:[bp+SSAVE_UNION]
	mov	byte ptr ds:[STRUC_IS_UNION], al
	and	al, al
	jne	@@7
	mov	ax, word ptr es:[bp+SSAVE_LOC]
	sub	ax, word ptr es:[bp+SSAVE_SIZE]
	mov	word ptr ds:[STRUC_START_LOCATION], ax
	mov	ax, word ptr es:[bp+SSAVE_LOC+2]
	sbb	ax, word ptr es:[bp+SSAVE_SIZE+2]
	mov	word ptr ds:[STRUC_START_LOCATION+2], ax
	jmp	short @@8
@@7:	mov	ax, word ptr es:[bp+SSAVE_LOC]
	mov	word ptr ds:[STRUC_START_LOCATION], ax
	mov	ax, word ptr es:[bp+SSAVE_LOC+2]
	mov	word ptr ds:[STRUC_START_LOCATION+2], ax
@@8:	mov	ax, word ptr es:[bp+SSAVE_LOC]
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	ax, word ptr es:[bp+SSAVE_LOC+2]
	mov	word ptr ds:[LOCATION_COUNTER+2], ax
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	je	@@9
	mov	ax, word ptr ds:[STRUC_SIZE_SO_FAR]
	add	word ptr ds:[LOCATION_COUNTER], ax
	mov	ax, word ptr ds:[STRUC_SIZE_SO_FAR+2]
	adc	word ptr ds:[LOCATION_COUNTER+2], ax
	jae	@@9
	mov	cx, E_LOCATION_COUNTER_OVERFLOW
	call	ERROR_REPORT
@@9:	mov	ax, word ptr es:[bp+SSAVE_SIZE]
	mov	word ptr ds:[STRUC_SIZE_SO_FAR], ax
	mov	ax, word ptr es:[bp+SSAVE_SIZE+2]
	mov	word ptr ds:[STRUC_SIZE_SO_FAR+2], ax
	call	far ptr ADDRESS_HANDLE
	mov	dx, 1
	call	far ptr FREE_BLOCK

; STRUC_MEMBER_DONE: in a structure, the furthest end reached kept as the size so far (and a union's
; location put back to its start).
STRUC_MEMBER_DONE:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	sub	ax, word ptr ds:[STRUC_START_LOCATION]
	sbb	dx, word ptr ds:[STRUC_START_LOCATION+2]
	mov	cx, word ptr ds:[STRUC_SIZE_SO_FAR]
	sub	cx, ax
	mov	cx, word ptr ds:[STRUC_SIZE_SO_FAR+2]
	sbb	cx, dx
	jae	@@1
	mov	word ptr ds:[STRUC_SIZE_SO_FAR], ax
	mov	word ptr ds:[STRUC_SIZE_SO_FAR+2], dx
@@1:	cmp	byte ptr ds:[STRUC_IS_UNION], 0
	jne	@@2
	ret
@@2:	mov	ax, word ptr ds:[STRUC_START_LOCATION]
	mov	dx, word ptr ds:[STRUC_START_LOCATION+2]
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	push	si
	mov	si, bx
	mov	di, dx
	call	far ptr SEGMENT_MOVE_TO
	pop	si
	mov	ax, word ptr ds:[STRUC_START_LOCATION]
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	ax, word ptr ds:[STRUC_START_LOCATION+2]
	mov	word ptr ds:[LOCATION_COUNTER+2], ax
	ret

; NOTE_DOSSEG, NOTE_INCLUDELIB: in the last pass, the object items for DOSSEG and for INCLUDELIB
; (the library name at BX, CX long, copied into a handle block, ALLOC_HANDLE).
NOTE_DOSSEG:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	push	si
	call	far ptr NEW_OBJ_DOSSEG
	pop	si
@@1:	ret
NOTE_INCLUDELIB:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	mov	ax, cx
	call	far ptr ALLOC_HANDLE
	push	si
	mov	si, bx
	push	cx
	rep movsb
	pop	cx
	call	far ptr NEW_OBJ_INCLUDELIB
	pop	si
@@1:	ret

; NOTE_QDEBUG_COMMENT, NOTE_QDEBUG_COMMENT_END: ?DEBUG C's debug entries (DEBUG_ENTRY_COMMENT,
; DEBUG_ENTRY_COMMENT_END), not in the listing-only pass or at the end of a pass (PASSF_LISTONLY and
; PASSF_REPLAY).
NOTE_QDEBUG_COMMENT:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	push	si
	call	far ptr DEBUG_ENTRY_COMMENT
	pop	si
@@1:	ret
NOTE_QDEBUG_COMMENT_END:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	push	si
	call	far ptr DEBUG_ENTRY_COMMENT_END
	pop	si
@@1:	ret

; QDEBUG_B: the ?DEBUG option B.
QDEBUG_B:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	push	si
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	far ptr DEBUG_ENTRY_BEGIN_SCOPE
	pop	si
@@1:	ret

; QDEBUG_E: the ?DEBUG option E.
QDEBUG_E:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	push	si
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	far ptr DEBUG_ENTRY_END_SCOPE
	pop	si
@@1:	ret

; NOTE_QDEBUG_SYMBOL, NOTE_QDEBUG_LINE: the debug entries ?DEBUG F and ?DEBUG L ask for (not in
; the listing-only pass or at a pass's end, PASSF_LISTONLY and PASSF_REPLAY): for F a label's local
; symbol, a debug entry of kind 6 (DEBUG_ENTRY_STATIC_SYMBOL) like NOTE_LABEL_DEBUG_ENTRY's: the
; label ES's name, the numbers BX and CH, its offset and the items of its segment DI and group; for
; L the line AX at the location counter in the current segment (nothing outside one), through
; STREAM_NOTE_QDEBUG_LINE.
NOTE_QDEBUG_SYMBOL:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	push	si
	push	ax
	push	dx
	push	cx
	push	di
	call	SYMBOL_NAME
	mov	bp, bx
	call	far ptr SMALL_ADDRESS_HANDLE
	pop	di
	pop	dx
	mov	ch, dh
	push	ax
	push	cx
	mov	ax, di
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_AND_GROUP
	mov	dx, cx
	mov	bx, ax
	pop	cx
	pop	ax
	pop	di
	pop	si
	call	far ptr DEBUG_ENTRY_STATIC_SYMBOL
	pop	si
@@1:	ret
; NOTE_QDEBUG_LINE: in the last pass, ?DEBUG L's line record: line AX of the file DX at the location
; counter in the current segment and group (STREAM_NOTE_QDEBUG_LINE).
NOTE_QDEBUG_LINE:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	jcxz	@@1
	push	ax
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_AND_GROUP
	mov	bp, cx
	mov	cx, ax
	pop	di
	mov	ax, dx
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	push	si
	call	far ptr STREAM_NOTE_QDEBUG_LINE
	pop	si
@@1:	ret

; NOTE_DEPENDENCY, NOTE_MODULE: in the last pass, the object items for a source file's
; dependency record and for the module (THEADR).
NOTE_DEPENDENCY:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	push	si
	call	far ptr NEW_OBJ_DEPENDENCY
	pop	si
@@1:	ret

; NOTE_DUP_START, NOTE_DUP_END: a DUP block's start (its count, listed) and end in the segment's
; data stream ("Code or data emission to undeclared segment" outside one).
NOTE_DUP_START:	push	si
	mov	si, ax
	mov	di, cx
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	and	ax, ax
	jne	@@1
	mov	cx, E_NO_SEGMENT_OPEN
	call	ERROR_REPORT
	jmp	short @@4
@@1:	push	si
	push	di
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	@@2
	push	ax
	push	bx
	push	dx
	push	si
	push	di
	call	LIST_LINE_LOCATION
	pop	dx
	pop	ax
	push	ax
	push	dx
	call	far ptr LIST_DUP_COUNT
	pop	di
	pop	si
	pop	dx
	pop	bx
	pop	cx
	mov	ax, 0FFFFh
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@3
	mov	ax, cx
@@2:	call	far ptr NEW_DUP_ENTRY
@@3:	pop	di
	pop	si
	mov	bx, ax
	mov	ax, 1
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	call	far ptr HANDLE_ADDRESS
	mov	cx, word ptr ds:[DUP_STACK]
	mov	word ptr es:[bp+DSAVE_NEXT], cx
	mov	word ptr ds:[DUP_STACK], ax
	mov	word ptr es:[bp+DSAVE_COUNT], si
	mov	word ptr es:[bp+DSAVE_COUNT+2], di
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	mov	word ptr es:[bp+DSAVE_LIST], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr es:[bp+DSAVE_LOC], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr es:[bp+DSAVE_LOC+2], ax
	mov	word ptr ds:[CURRENT_DATA_LIST], bx
	xor	ax, ax
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[LOCATION_COUNTER+2], ax
@@4:	pop	si
	ret
NOTE_DUP_END:	push	si
	cmp	word ptr ds:[CURRENT_DATA_LIST], 0
	jne	@@1
	mov	cx, E_NO_SEGMENT_OPEN
	call	ERROR_REPORT
	pop	si
	ret
@@1:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	@@2
	call	far ptr LIST_CLOSE_PAREN
@@2:	mov	cx, word ptr ds:[DUP_STACK]
	jcxz	@@6
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+DSAVE_NEXT]
	mov	word ptr ds:[DUP_STACK], ax
	mov	ax, word ptr es:[bp+DSAVE_LIST]
	mov	word ptr ds:[CURRENT_DATA_LIST], ax
	mov	bx, word ptr es:[bp+DSAVE_COUNT]
	mov	cx, word ptr es:[bp+DSAVE_COUNT+2]
	mov	si, word ptr ds:[LOCATION_COUNTER]
	mov	di, word ptr ds:[LOCATION_COUNTER+2]
	push	bp
	call	MUL_32_RESULT
	pop	bp
	jb	@@3
	and	cx, cx
	jne	@@4
	add	bx, word ptr es:[bp+DSAVE_LOC]
	mov	cx, word ptr es:[bp+DSAVE_LOC+2]
	jae	@@5
	inc	cx
	je	@@3
	call	SEGMENT_IS_32
	jne	@@5
@@3:	push	bx
	push	cx
	call	WARN_LOCATION_OVERFLOW
	pop	cx
	pop	bx
	jmp	short @@5
@@4:	add	bx, word ptr es:[bp+DSAVE_LOC]
	adc	cx, word ptr es:[bp+DSAVE_LOC+2]
	jb	@@3
	call	SEGMENT_IS_32
	je	@@3
@@5:	mov	word ptr ds:[LOCATION_COUNTER], bx
	mov	word ptr ds:[LOCATION_COUNTER+2], cx
	call	far ptr ADDRESS_HANDLE
	mov	dx, 1
	call	far ptr FREE_BLOCK
	jmp	short @@7
@@6:	mov	ax, cx
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[LOCATION_COUNTER+2], ax
	mov	word ptr ds:[CURRENT_DATA_LIST], ax
@@7:	pop	si
	ret

; OPEN_PROCEDURE, CLOSE_PROCEDURE: a procedure begins or ends. OPEN_PROCEDURE: AX the procedure
; symbol; the scope's start line noted, the enclosing procedure's state (USES, local and argument
; sizes, language) pushed on PROC_STACK, or with none open the local debug scope ended
; (END_LOCAL_SCOPE); the state cleared for the new one, then SET_CURRENT_PROC.
; CLOSE_PROCEDURE: its debug scope ended and its label recorded (NOTE_PROC_LABEL), the enclosing
; state back.
OPEN_PROCEDURE:	mov	bx, ax
	mov	ax, word ptr ds:[LINE_SOURCE]
	mov	word ptr ds:[SCOPE_START_SOURCE], ax
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	word ptr ds:[SCOPE_START_LINE], ax
	mov	cx, word ptr ds:[CURRENT_PROC]
	jcxz	@@1
	mov	ax, 2
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	call	far ptr HANDLE_ADDRESS
	mov	cx, word ptr ds:[PROC_STACK]
	mov	word ptr es:[bp+PSAVE_NEXT], cx
	mov	word ptr ds:[PROC_STACK], ax
	mov	ax, word ptr ds:[CURRENT_PROC]
	mov	word ptr es:[bp+PSAVE_PROC], ax
	mov	ax, word ptr ds:[LOCAL_SCOPE_PROC]
	mov	word ptr es:[bp+PSAVE_SCOPE], ax
	mov	al, byte ptr ds:[USES_COUNT]
	mov	byte ptr es:[bp+PSAVE_USES], al
	xor	ah, ah
	push	si
	mov	si, USES_REGISTERS
	mov	di, bp
	add	di, 10h
	mov	cx, ax
	rep movsw
	pop	si
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE]
	mov	word ptr es:[bp+PSAVE_LOCALS], ax
	mov	ax, word ptr ds:[PROC_LOCAL_SIZE+2]
	mov	word ptr es:[bp+PSAVE_LOCALS+2], ax
	mov	ax, word ptr ds:[PROC_ARG_SIZE]
	mov	word ptr es:[bp+PSAVE_ARGS], ax
	mov	ax, word ptr ds:[PROC_ARG_SIZE+2]
	mov	word ptr es:[bp+PSAVE_ARGS+2], ax
	mov	al, byte ptr ds:[PROC_LANGUAGE_FLAGS]
	mov	byte ptr es:[bp+PSAVE_LANG], al
	jmp	short @@2
@@1:	push	bx
	call	END_LOCAL_SCOPE
	pop	bx
@@2:	xor	ax, ax
	mov	byte ptr ds:[USES_COUNT], al
	mov	word ptr ds:[PROC_ARG_SIZE], ax
	mov	word ptr ds:[PROC_ARG_SIZE+2], ax
	mov	word ptr ds:[PROC_LOCAL_SIZE], ax
	mov	word ptr ds:[PROC_LOCAL_SIZE+2], ax
	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]
	and	al, MODELF_LANGUAGE_GIVEN+MODELF_CALLEE_POPS
	or	al, byte ptr ds:[MODEL_PROLOG_TYPE]
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], al
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_IN_PROC
	mov	ax, bx

; SET_CURRENT_PROC: make AX the open procedure ([CURRENT_PROC]), noting whether it is far.
SET_CURRENT_PROC:	mov	word ptr ds:[CURRENT_PROC], ax
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], not RSF_FAR_PROC
	call	IS_FAR_PROC
	jne	SET_LOCAL_SCOPE_PROC
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC

; SET_LOCAL_SCOPE_PROC: make AX the symbol that scopes local symbols (LOCAL_SCOPE_PROC): a
; procedure, or outside one a label (NAMED_COLON); with debug information (/zi) and PASSF_LISTONLY
; and PASSF_REPLAY clear, a scope-begin debug entry of kind 4 (DEBUG_ENTRY_BEGIN_SCOPE:
; CURRENT_DATA_LIST and the location counter). SET_CURRENT_PROC ends in it.
SET_LOCAL_SCOPE_PROC:	mov	word ptr ds:[LOCAL_SCOPE_PROC], ax
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@1
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@2
@@1:	ret
@@2:	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@1
	push	si
	push	es
	push	bp
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	far ptr DEBUG_ENTRY_BEGIN_SCOPE
	pop	bp
	pop	es
	pop	si
	ret
; CLOSE_PROCEDURE: a procedure ends: its local debug scope ended (END_LOCAL_SCOPE) and its
; label recorded with its final type (NOTE_PROC_LABEL); then the enclosing one's state
; (CURRENT_PROC and its far flag, LOCAL_SCOPE_PROC, USES, local and argument sizes, language) back
; from PROC_STACK, or with none open the procedure state cleared.
CLOSE_PROCEDURE:	call	END_LOCAL_SCOPE
	push	si
	call	NOTE_PROC_LABEL
	pop	si
	mov	cx, word ptr ds:[PROC_STACK]
	jcxz	@@1
	jmp	short @@2
@@1:	db	0E9h	; jmp near ptr @@4: a forward jump TASM would make short (EBh, nop), the displacement an expression
	dw	@@4-($+2)
@@2:	push	cx
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+PSAVE_NEXT]
	mov	word ptr ds:[PROC_STACK], ax
	mov	ax, word ptr es:[bp+PSAVE_PROC]
	mov	word ptr ds:[CURRENT_PROC], ax
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], not RSF_FAR_PROC
	and	ax, ax
	je	@@3
	call	IS_FAR_PROC
	jne	@@3
	or	byte ptr ds:[RADIX_AND_STACK_FLAGS], RSF_FAR_PROC
@@3:	mov	ax, word ptr es:[bp+PSAVE_SCOPE]
	mov	word ptr ds:[LOCAL_SCOPE_PROC], ax
	mov	al, byte ptr es:[bp+PSAVE_USES]
	mov	byte ptr ds:[USES_COUNT], al
	xor	ah, ah
	push	si
	push	es
	pop	ds
	push	ss
	pop	es
	mov	si, bp
	add	si, 10h
	mov	di, USES_REGISTERS
	mov	cx, ax
	rep movsw
	push	ds
	pop	es
	push	ss
	pop	ds
	pop	si
	mov	ax, word ptr es:[bp+PSAVE_LOCALS]
	mov	word ptr ds:[PROC_LOCAL_SIZE], ax
	mov	ax, word ptr es:[bp+PSAVE_LOCALS+2]
	mov	word ptr ds:[PROC_LOCAL_SIZE+2], ax
	mov	ax, word ptr es:[bp+PSAVE_ARGS]
	mov	word ptr ds:[PROC_ARG_SIZE], ax
	mov	ax, word ptr es:[bp+PSAVE_ARGS+2]
	mov	word ptr ds:[PROC_ARG_SIZE+2], ax
	mov	al, byte ptr es:[bp+PSAVE_LANG]
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], al
	pop	ax
	mov	dx, 2
	call	far ptr FREE_BLOCK
	ret
@@4:	xor	ax, ax
	mov	word ptr ds:[CURRENT_PROC], ax
	mov	byte ptr ds:[USES_COUNT], al
	mov	word ptr ds:[PROC_ARG_SIZE], ax
	mov	word ptr ds:[PROC_ARG_SIZE+2], ax
	mov	word ptr ds:[PROC_LOCAL_SIZE], ax
	mov	word ptr ds:[PROC_LOCAL_SIZE+2], ax
	mov	al, byte ptr ds:[MODEL_AND_LANGUAGE]
	and	al, MODELF_LANGUAGE_GIVEN+MODELF_CALLEE_POPS
	or	al, byte ptr ds:[MODEL_PROLOG_TYPE]
	mov	byte ptr ds:[PROC_LANGUAGE_FLAGS], al
	and	byte ptr ds:[RADIX_AND_STACK_FLAGS], not (RSF_FAR_PROC+RSF_IN_PROC)
	ret

; END_LOCAL_SCOPE: the local scope of LOCAL_SCOPE_PROC (a procedure, or a label) ends: with debug
; information (/zi, not in PASSF_LISTONLY and PASSF_REPLAY) a scope-end debug entry
; (DEBUG_ENTRY_END_SCOPE, kind 5) at the location counter, or at its own segment's location when
; that is not the current segment; LOCAL_SCOPE_PROC then cleared. The counterpart of
; SET_LOCAL_SCOPE_PROC's scope-begin entry.
END_LOCAL_SCOPE:	cmp	word ptr ds:[LOCAL_SCOPE_PROC], 0
	je	@@3
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	je	@@3
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@3
	push	si
	push	es
	push	bp
	mov	ax, word ptr ds:[LOCAL_SCOPE_PROC]
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_SEGMENT
	cmp	ax, word ptr ds:[CURRENT_SEGMENT]
	je	@@1
	call	far ptr HANDLE_ADDRESS
	push	es
	push	bp
	call	SEGMENT_AND_GROUP
	pop	bp
	pop	es
	push	ax
	call	SEGMENT_LOCATION
	mov	bx, ax
	pop	ax
	jmp	short @@2
@@1:	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
@@2:	call	far ptr DEBUG_ENTRY_END_SCOPE
	pop	bp
	pop	es
	pop	si
@@3:	mov	word ptr ds:[LOCAL_SCOPE_PROC], 0
	ret

; NOTE_PROC_LABEL: a procedure's label: listed, its type (with its frame) and location, then
; NOTE_LABEL_DEFINED.
NOTE_PROC_LABEL:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	@@1
	call	LIST_LINE_LOCATION
@@1:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@2
	mov	ax, word ptr ds:[CURRENT_PROC]
	and	ax, ax
	je	@@2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_KIND
	mov	bl, al
	mov	ax, di
	test	byte ptr ds:[PROC_LANGUAGE_FLAGS], PROCF_LANGUAGE_GIVEN
	jne	@@3
	jmp	short @@4
@@2:	ret
@@3:	mov	cx, word ptr ds:[PROC_ARG_SIZE]
	or	cx, word ptr ds:[PROC_ARG_SIZE+2]
	or	cx, word ptr ds:[PROC_LOCAL_SIZE]
	or	cx, word ptr ds:[PROC_LOCAL_SIZE+2]
	je	@@4
	call	DEBUG_TYPE_FAR	; (*1)
	jmp	short @@5
@@4:	call	DEBUG_PROC_TYPE
@@5:	push	bx
	push	bp
	call	LABEL_LOCATION
	pop	bp
	pop	bx
	jmp	NOTE_LABEL_DEFINED

; NOTE_MODULE: see the comment at NOTE_DEPENDENCY, above.
NOTE_MODULE:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@1
	push	si
	call	far ptr SMALL_ADDRESS_HANDLE
	call	far ptr NEW_OBJ_MODULE
	pop	si
@@1:	ret

; SET_LOCATION: ORG: move the location counter to DX:AX ("Location counter overflow" past 64K in
; a 16-bit segment).
SET_LOCATION:	mov	cx, word ptr ds:[CURRENT_DATA_LIST]
	jcxz	@@4
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@1
	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	@@1
	push	si
	push	ax
	push	dx
	mov	bx, ax
	mov	ax, cx
	call	far ptr SEGMENT_ORG_ENTRY
	pop	dx
	pop	ax
	pop	si
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY+PASSF_SECOND
	jne	@@1
	or	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF+LINEF_HAS_CODE
@@1:	push	si
	mov	si, word ptr ds:[LOCATION_COUNTER]
	mov	di, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[LOCATION_COUNTER+2], dx
	and	dx, dx
	je	@@2
	mov	bx, ax
	call	SEGMENT_IS_32
	mov	ax, bx
	jne	@@2
	push	dx
	mov	cx, E_LOCATION_COUNTER_OVERFLOW
	call	ERROR_REPORT
	pop	dx
@@2:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@3
	mov	bx, ax
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	call	far ptr SEGMENT_MOVE_TO
@@3:	pop	si
	ret
@@4:	test	word ptr ds:[MODE_FLAGS], MODEF_IDEAL
	jne	@@5
	ret
@@5:	mov	cx, E_NO_SEGMENT_OPEN
	jmp	ERROR_REPORT
; SWITCH_SEGMENT: make AX the current segment, nested in the old one: the old one's location saved
; (SEGMENT_SAVE_LOCATION) and the old segment pushed on SEGMENT_STACK for CLOSE_SEGMENT; the new
; one's location and data list (CURRENT_DATA_LIST) taken; listed in the listing pass.
SWITCH_SEGMENT:	mov	bx, ax
	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	jcxz	@@1
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	SEGMENT_SAVE_LOCATION
	mov	ax, 1
	mov	cx, ax
	call	far ptr ALLOC_BLOCK
	call	far ptr HANDLE_ADDRESS
	mov	cx, word ptr ds:[SEGMENT_STACK]
	mov	word ptr es:[bp+GSAVE_NEXT], cx
	mov	word ptr ds:[SEGMENT_STACK], ax
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	mov	word ptr es:[bp+GSAVE_SEG], ax
@@1:	mov	word ptr ds:[CURRENT_SEGMENT], bx
	mov	ax, bx
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_LOCATION
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[LOCATION_COUNTER+2], dx
	call	SEGMENT_AND_GROUP
	mov	word ptr ds:[CURRENT_DATA_LIST], ax
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	SWITCH_SEGMENT_TO_LIST_LINE_LOCATION
	ret
; SWITCH_SEGMENT_TO_LIST_LINE_LOCATION: go on at LIST_LINE_LOCATION: a jump island placed after
; SWITCH_SEGMENT.
SWITCH_SEGMENT_TO_LIST_LINE_LOCATION	label	near
@@2:	jmp	LIST_LINE_LOCATION

; CLOSE_SEGMENT: end the current segment: its location saved, the enclosing one restored.
CLOSE_SEGMENT:	mov	cx, word ptr ds:[CURRENT_SEGMENT]
	jcxz	@@1
	jmp	short @@2
@@1:	db	0E9h	; jmp near ptr @@5: a forward jump TASM would make short (EBh, nop), the displacement an expression
	dw	@@5-($+2)
@@2:	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	call	SEGMENT_SAVE_LOCATION
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	@@3
	call	LIST_LINE_LOCATION
@@3:	mov	cx, word ptr ds:[CURRENT_DATA_LIST]
	jcxz	@@7
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@4
	push	si
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	mov	ax, cx
	mov	si, bx
	mov	di, dx
	call	far ptr SEGMENT_MOVE_TO
	pop	si
@@4:	mov	cx, word ptr ds:[SEGMENT_STACK]
	jcxz	@@6
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+GSAVE_NEXT]
	mov	word ptr ds:[SEGMENT_STACK], ax
	mov	ax, word ptr es:[bp+GSAVE_SEG]
	mov	word ptr ds:[CURRENT_SEGMENT], ax
	mov	ax, cx
	mov	dx, 1
	call	far ptr FREE_BLOCK
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	call	far ptr HANDLE_ADDRESS
	call	SEGMENT_LOCATION
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[LOCATION_COUNTER+2], dx
	call	SEGMENT_AND_GROUP
	mov	word ptr ds:[CURRENT_DATA_LIST], ax
@@5:	ret
@@6:	mov	ax, cx
	mov	word ptr ds:[CURRENT_DATA_LIST], ax
	mov	word ptr ds:[CURRENT_SEGMENT], ax
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[LOCATION_COUNTER+2], ax
	ret
@@7:	mov	cx, E_NO_SEGMENT_OPEN
	jmp	ERROR_REPORT

; EMIT_OVERRIDE_BYTE, EMIT_PREFIX_BYTE, EMIT_SIZE_PREFIX_BYTE: EMIT_BYTE for a prefix byte AL,
; listed in the listing pass with its own mark (fixup mark cleared): a segment override followed
; by ":" (LIST_SEGMENT_PREFIX), an instruction prefix (ENC_PREFIX) by ">" (LIST_REP_PREFIX), an
; operand- or address-size prefix (66h, 67h) by "|" (LIST_SIZE_PREFIX).
EMIT_OVERRIDE_BYTE:	mov	bx, word ptr ds:[EMITTED_COUNT]
	mov	byte ptr [bx+EMITTED_BYTES], al
	inc	word ptr ds:[EMITTED_COUNT]
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	push	es
	push	bp
	push	si
	push	cx
	mov	al, byte ptr [bx+EMITTED_BYTES]
	mov	byte ptr ds:[LIST_FIXUP_MARK], 0
	call	far ptr LIST_SEGMENT_PREFIX
	pop	cx
	pop	si
	pop	bp
	pop	es
	ret
EMIT_PREFIX_BYTE:	mov	bx, word ptr ds:[EMITTED_COUNT]
	mov	byte ptr [bx+EMITTED_BYTES], al
	inc	word ptr ds:[EMITTED_COUNT]
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	push	es
	push	bp
	push	si
	push	cx
	mov	al, byte ptr [bx+EMITTED_BYTES]
	mov	byte ptr ds:[LIST_FIXUP_MARK], 0
	call	far ptr LIST_REP_PREFIX
	pop	cx
	pop	si
	pop	bp
	pop	es
	ret
; EMIT_SIZE_PREFIX_BYTE: EMIT_PREFIX_BYTE for a prefix byte: AL added to the line's code bytes,
; listed with "|".
EMIT_SIZE_PREFIX_BYTE:	mov	bx, word ptr ds:[EMITTED_COUNT]
	mov	byte ptr [bx+EMITTED_BYTES], al
	inc	word ptr ds:[EMITTED_COUNT]
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	push	es
	push	bp
	push	si
	push	cx
	mov	al, byte ptr [bx+EMITTED_BYTES]
	mov	byte ptr ds:[LIST_FIXUP_MARK], 0
	call	far ptr LIST_SIZE_PREFIX
	pop	cx
	pop	si
	pop	bp
	pop	es
	ret
	even

; EMIT_BYTE: add AL to the current line's code bytes (EMITTED_BYTES on, [EMITTED_COUNT] of them),
; listing it when the listing wants code.
EMIT_BYTE:	mov	bx, word ptr ds:[EMITTED_COUNT]
	mov	byte ptr [bx+EMITTED_BYTES], al
	inc	word ptr ds:[EMITTED_COUNT]
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	push	ax
	mov	ax, 1
	call	LIST_EMITTED
	pop	ax
	ret
	even

; EMIT_WORD, EMIT_DWORD, EMIT_3WORDS, EMIT_BYTES: add AX (and CX, DI) or the CX bytes at BX to
; the line's code bytes, listing them when the listing wants code.
EMIT_WORD:	mov	bx, word ptr ds:[EMITTED_COUNT]
	mov	word ptr [bx+EMITTED_BYTES], ax
	add	word ptr ds:[EMITTED_COUNT], 2
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	mov	ax, 2
	jmp	LIST_EMITTED
	even
EMIT_DWORD:	mov	bx, word ptr ds:[EMITTED_COUNT]
	mov	word ptr [bx+EMITTED_BYTES], ax
	mov	word ptr [bx+EMITTED_BYTES+2], cx
	add	word ptr ds:[EMITTED_COUNT], 4
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	mov	ax, 4
	jmp	LIST_EMITTED
EMIT_3WORDS:	mov	bx, word ptr ds:[EMITTED_COUNT]
	mov	word ptr [bx+EMITTED_BYTES], ax
	mov	word ptr [bx+EMITTED_BYTES+2], cx
	mov	word ptr [bx+EMITTED_BYTES+4], di
	add	word ptr ds:[EMITTED_COUNT], 6
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	mov	ax, 6
	jmp	LIST_EMITTED
EMIT_BYTES:	push	es
	push	ss
	pop	es
	mov	di, EMITTED_BYTES
	add	di, word ptr ds:[EMITTED_COUNT]
	add	word ptr ds:[EMITTED_COUNT], cx
	mov	ax, cx
	push	si
	mov	si, bx
	rep movsb
	pop	si
	pop	es
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@1
	ret
@@1:	mov	bx, di
	sub	bx, ax
	jmp	LIST_CODE_BYTES

; EMIT_LONG_VALUE: BX:AX as a CX-byte value (CX at least 4), the bytes past the fourth filled from
; DH. bug (seen by running): the count, saved in DX (*3), has overwritten the sign fill in DH, so
; they are always 0: "dq 5-6" gives 00000000FFFFFFFFh. ("dq -1", a plain number, does not come
; here.)
EMIT_LONG_VALUE:	push	es
	push	ss
	pop	es
	mov	di, EMITTED_BYTES
	add	di, word ptr ds:[EMITTED_COUNT]
	add	word ptr ds:[EMITTED_COUNT], cx
	mov	word ptr [di], ax
	mov	word ptr [di+2], bx
	mov	dx, cx	; (*3)
	add	di, 4
	sub	cx, 4
	je	@@2
	mov	al, dh
@@1:	stosb
	loop	@@1
@@2:	pop	es
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@3
	ret
@@3:	mov	ax, dx
	mov	bx, di
	sub	bx, ax
	jmp	LIST_CODE_BYTES

; EMIT_FILL_BYTES: CX copies of AL emitted, listed in the listing pass through
; LIST_EMITTED_BYTES. Dead code (from EMIT_FILL_BYTES to RESERVE_BYTES): nothing calls it or jumps
; to it, and the jmp above ends EMIT_LONG_VALUE.
EMIT_FILL_BYTES:	push	es
	push	ss
	pop	es
	mov	di, EMITTED_BYTES
	add	di, word ptr ds:[EMITTED_COUNT]
	add	word ptr ds:[EMITTED_COUNT], cx
	mov	dx, cx
@@4:	stosb
	loop	@@4
	pop	es
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	jne	@@5
	ret
@@5:	mov	ax, dx

; LIST_EMITTED_BYTES (reached only from the dead EMIT_FILL_BYTES): the AX bytes just stored,
; ending at DI, listed (LIST_CODE_BYTES).
LIST_EMITTED_BYTES:	mov	bx, di
	sub	bx, ax
	jmp	short LIST_CODE_BYTES

; RESERVE_BYTES: AX bytes of no value ("?") at the location counter: listed as "??" in the listing
; pass (LIST_RESERVED_BYTES), a reserve entry in the data stream (RESERVE_ENTRY; not in the
; listing-only pass), and the location moved on (WARN_LOCATION_OVERFLOW past 64K in a 16-bit
; segment or past 4G, when that warning is on); error E_NO_SEGMENT_OPEN with no data list (outside a
; segment).
RESERVE_BYTES:	mov	cx, ax
	mov	bx, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	mov	ax, word ptr ds:[CURRENT_DATA_LIST]
	and	ax, ax
	jne	@@1
	mov	cx, E_NO_SEGMENT_OPEN
	jmp	ERROR_REPORT
@@1:	push	cx
	push	si
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTING
	je	@@2
	push	ax
	push	bx
	push	cx
	push	dx
	call	far ptr LIST_RESERVED_BYTES
	call	LIST_LINE_LOCATION
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY
	jne	@@3
@@2:	call	far ptr RESERVE_ENTRY
@@3:	pop	si
	pop	cx
	add	word ptr ds:[LOCATION_COUNTER], cx
	jb	@@5
@@4:	ret
@@5:	inc	word ptr ds:[LOCATION_COUNTER+2]
	je	@@6
	call	SEGMENT_IS_32
	jne	@@4
@@6:	jmp	short WARN_LOCATION_OVERFLOW

; LIST_LINE_LOCATION: the location counter (four or eight digits) into the listing line.
LIST_LINE_LOCATION:	call	SEGMENT_IS_32
	mov	cx, 2
	je	@@1
	shl	cx, 1
@@1:	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	dx, word ptr ds:[LOCATION_COUNTER+2]
	push	si
	call	far ptr LIST_LOCATION
	mov	byte ptr ds:[LOCATION_LISTED], 0FFh
	pop	si
	ret

; LIST_EMITTED, LIST_CODE_BYTES: AX of the line's code bytes from BX into the listing's code
; field (with the mark of [LIST_FIXUP_MARK]).
LIST_EMITTED:	add	bx, EMITTED_BYTES
LIST_CODE_BYTES:	push	es
	push	bp
	push	si
	push	cx
	mov	cx, ax
	mov	si, bx
	mov	dl, byte ptr ds:[LIST_FIXUP_MARK]
	mov	byte ptr ds:[LIST_FIXUP_MARK], 0
	call	far ptr LIST_HEX_WITH_SUFFIX
	pop	cx
	pop	si
	pop	bp
	pop	es
	ret

; SEGMENT_IS_32: zero flag clear when the current segment is a USE32 one (SEGMENT_USE32_FLAG);
; also clear inside a structure definition and when no segment is open, which so count as 32-bit
; (no 64K overflow, eight-digit listing location).
SEGMENT_IS_32:	cmp	word ptr ds:[CURRENT_STRUCTURE], 0
	jne	@@2
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@1
	jmp	SEGMENT_USE32_FLAG
@@1:	xor	al, al
	dec	al
@@2:	ret

; WARN_LOCATION_OVERFLOW: "Location counter overflow", when that warning is on.
WARN_LOCATION_OVERFLOW:	test	word ptr ds:[WARNING_FLAGS], WARNF_LCO
	je	@@1
	mov	cx, E_LOCATION_COUNTER_OVERFLOW+ERRF_WARNING
	jmp	ERROR_REPORT
@@1:	ret

; PASS_LIST_INIT, RECLAIM_PASS_BLOCK, PASS_NOTE_LINE, PASS_REPLAY_LIST, PASS_RUN, PASS_REPLAY_LINES,
; PASS_RESTORE_STATE, PASS_COMPARE_LOCATION, PASS_START, PASS_ENTRY_LOCATION, PASS_ENTRY_STATE,
; PASS_ENTRY_ALLOC, PASS_SAME_STATE, PASS_ENTRY_TAKE: the multi-pass (/m) machinery: the list at
; [PASS_LIST_HEAD] of source places and their location counters and states, noted in one pass and
; played back in the next (each entry through the routine [PASS_LINE_ROUTINE]); a location that
; differs from the last pass's is reported ("Instruction can be compacted with override" and the
; like).
PASS_LIST_INIT:	xor	ax, ax
	mov	word ptr ds:[PASS_LIST_HEAD], ax
	mov	word ptr ds:[PASS_TAIL_LINK], PASS_LIST_HEAD
	mov	word ptr ds:[PASS_TAIL_LINK+2], ds
	mov	word ptr ds:[PASS_LAST_STATE_ENTRY], ax
	mov	word ptr ds:[PASS_BLOCK_PARAS_LEFT], ax
	ret
RECLAIM_PASS_BLOCK:	mov	dx, word ptr ds:[PASS_BLOCK_PARAS_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[PASS_BLOCK_PARAS_LEFT], 0
	mov	ax, word ptr ds:[PASS_BLOCK_NEXT]
	call	far ptr FREE_BLOCK
	clc
	ret
@@1:	stc
	ret
PASS_NOTE_LINE:	call	PASS_SAME_STATE
	jb	@@1
	call	PASS_ENTRY_LOCATION
	jmp	short @@2
@@1:	call	PASS_ENTRY_STATE
@@2:	mov	ax, bp
	add	ax, 0
	mov	word ptr ds:[PASS_TAIL_LINK], ax
	mov	word ptr ds:[PASS_TAIL_LINK+2], es
	ret
PASS_REPLAY_LIST:	cmp	word ptr ds:[PASS_LIST_HEAD], 0
	je	@@2
	mov	word ptr ds:[PASS_LINE_ROUTINE], si
	mov	word ptr ds:[PASS_STOP_ROUTINE], offset PASS_REPLAY_STOP
	call	PASS_START
	mov	cx, word ptr ds:[PASS_LIST_HEAD]
@@1:	jcxz	@@2
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	call	PASS_RESTORE_STATE
	push	es
	push	bp
	mov	cx, word ptr es:[bp+PE_TEXT_LEN]
	mov	dl, ch
	and	cx, PEF_LENGTH
	and	dl, PEF_KEEP_TEXT
	mov	ax, word ptr es:[bp+PE_TEXT]
	call	RESTORE_LINE_TEXT
	mov	si, bx
	call	word ptr ds:[PASS_LINE_ROUTINE]
	pop	bp
	pop	es
	call	PASS_COMPARE_LOCATION
	mov	cx, word ptr es:[bp+PE_NEXT]
	jmp	@@1
PASS_REPLAY_STOP	label	near	; PASS_REPLAY_LIST's PASS_STOP_ROUTINE: a plain return
@@2:	ret
PASS_RUN:	mov	word ptr ds:[PASS_LINE_ROUTINE], si
	mov	word ptr ds:[PASS_STOP_ROUTINE], di
	xor	ax, ax
	mov	cx, ax
	mov	di, ax
	call	far ptr FAR_SET_SOURCE
	call	PASS_START
	xor	ax, ax
	mov	word ptr ds:[PASS_LAST_STATE_ENTRY], ax
	mov	word ptr ds:[PASS_TAIL_LINK], PASS_LIST_HEAD
	mov	word ptr ds:[PASS_TAIL_LINK+2], ds
@@1:	call	READ_SOURCE_LINE
@@2:	les	bx, dword ptr ds:[PASS_TAIL_LINK]
	mov	cx, word ptr es:[bx]
	jcxz	@@3
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	dx, word ptr ds:[LINE_SOURCE]
	test	byte ptr es:[bp+PE_FLAGS], PEF_LOCATION
	je	@@8
	mov	cx, word ptr es:[bp+PE_LINE]
	mov	di, word ptr ds:[PASS_STATE_SOURCE]
	call	far ptr COMPARE_SOURCE_POSITIONS
	je	@@10
	jb	@@3
	mov	dx, 1
	jmp	short @@9
@@3:	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[LINE_START_LOCATION], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr ds:[LINE_START_LOCATION+2], ax
	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]
	mov	word ptr ds:[LINE_START_ANON_LABEL], ax
	call	word ptr ds:[PASS_LINE_ROUTINE]
	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	je	@@6
	call	PASS_SAME_STATE
	jb	@@4
	call	PASS_ENTRY_LOCATION
	jmp	short @@5
@@4:	call	PASS_ENTRY_STATE
@@5:	mov	ax, bp
	add	ax, 0
	mov	word ptr ds:[PASS_TAIL_LINK], ax
	mov	word ptr ds:[PASS_TAIL_LINK+2], es
@@6:	call	word ptr ds:[PASS_STOP_ROUTINE]
	je	@@1
@@7:	jmp	CHECK_OPEN_BLOCKS
@@8:	mov	cx, word ptr es:[bp+PE_LINE]
	mov	di, word ptr es:[bp+PE_SOURCE]
	mov	word ptr ds:[PASS_STATE_SOURCE], di
	call	far ptr COMPARE_SOURCE_POSITIONS
	je	@@10
	jb	@@3
	mov	dx, 2
@@9:	call	PASS_ENTRY_TAKE
	jmp	@@2
@@10:	mov	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_FORWARD_REF
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[LINE_START_LOCATION], ax
	push	ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr ds:[LINE_START_LOCATION+2], ax
	push	ax
	mov	ax, word ptr ds:[ANON_LABEL_COUNTER]
	mov	word ptr ds:[LINE_START_ANON_LABEL], ax
	push	es
	push	bp
	call	word ptr ds:[PASS_LINE_ROUTINE]
	pop	bp
	pop	es
	test	byte ptr es:[bp+PE_FLAGS], PEF_HAS_CODE
	jne	@@12
	pop	word ptr ds:[LOCATION_COUNTER+2]
	pop	word ptr ds:[LOCATION_COUNTER]
	test	byte ptr es:[bp+PE_FLAGS], PEF_LOCATION
	je	@@14
	mov	ax, word ptr es:[bp+PE_LENGTH]
	add	word ptr ds:[LOCATION_COUNTER], ax
	adc	word ptr ds:[LOCATION_COUNTER+2], 0
@@11:	push	es
	push	bp
	call	PASS_SAME_STATE
	pop	bp
	pop	es
	jb	@@13
	mov	word ptr es:[bp+PE_LENGTH], dx
	mov	ax, word ptr ds:[LINE_START_LOCATION]
	mov	word ptr es:[bp+PE_LOC], ax
	mov	ax, word ptr ds:[LINE_START_LOCATION+2]
	mov	word ptr es:[bp+PE_LOC+2], ax
	mov	ax, word ptr ds:[LOCAL_SCOPE_PROC]
	mov	word ptr es:[bp+PE_SCOPE], ax
	jmp	short @@16
@@12:	pop	ax
	pop	ax
	test	byte ptr es:[bp+PE_FLAGS], PEF_LOCATION
	jne	@@11
	jmp	short @@15
@@13:	call	PASS_ENTRY_TAKE
	call	PASS_ENTRY_STATE
	jmp	short @@16
@@14:	mov	ax, word ptr es:[bp+PE_LOC]
	sub	ax, word ptr es:[bp+PE_START]
	mov	cx, word ptr es:[bp+PE_LOC+2]
	sbb	cx, word ptr es:[bp+PE_START+2]
	add	word ptr ds:[LOCATION_COUNTER], ax
	adc	word ptr ds:[LOCATION_COUNTER+2], cx
@@15:	mov	cx, 0Dh
	mov	di, bp
	add	di, 6
	mov	si, SOURCE_LINE_NUMBER
	rep movsw
	call	far ptr ADDRESS_HANDLE
	mov	word ptr ds:[PASS_LAST_STATE_ENTRY], ax
@@16:	mov	byte ptr ds:[LINE_STATUS_FLAGS], 0
	push	es
	push	bp
	call	TRIM_DATA_AT_LOCATION
	call	word ptr ds:[PASS_STOP_ROUTINE]
	pop	bp
	pop	es
	jne	@@17
	mov	ax, bp
	add	ax, 0
	mov	word ptr ds:[PASS_TAIL_LINK], ax
	mov	word ptr ds:[PASS_TAIL_LINK+2], es
	jmp	@@1
@@17:	jmp	@@7

; PASS_REPLAY_LINES: see the comment at PASS_LIST_INIT, above.
PASS_REPLAY_LINES:	mov	word ptr ds:[PASS_LINE_ROUTINE], si
	mov	word ptr ds:[PASS_STOP_ROUTINE], di
	xor	ax, ax
	mov	cx, ax
	mov	di, ax
	call	far ptr FAR_SET_SOURCE
	call	PASS_START
	mov	ax, word ptr ds:[PASS_LIST_HEAD]
	mov	word ptr ds:[PASS_TAIL_LINK], ax
@@1:	call	READ_SOURCE_LINE
	mov	cx, word ptr ds:[PASS_TAIL_LINK]
	jcxz	@@4
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	test	byte ptr es:[bp+PE_FLAGS], PEF_LOCATION
	je	@@2
	cmp	ax, word ptr es:[bp+PE_LINE]
	jne	@@4
	mov	ax, word ptr ds:[LINE_SOURCE]
	cmp	ax, word ptr ds:[PASS_STATE_SOURCE]
	jne	@@4
	jmp	short @@3
@@2:	cmp	ax, word ptr es:[bp+PE_LINE]
	jne	@@4
	mov	ax, word ptr ds:[LINE_SOURCE]
	cmp	ax, word ptr es:[bp+PE_SOURCE]
	jne	@@4
	mov	word ptr ds:[PASS_STATE_SOURCE], ax
@@3:	push	word ptr ds:[LOCATION_COUNTER]
	push	word ptr ds:[LOCATION_COUNTER+2]
	push	si
	call	PASS_RESTORE_STATE
	pop	si
	pop	word ptr ds:[LOCATION_COUNTER+2]
	pop	word ptr ds:[LOCATION_COUNTER]
	push	es
	push	bp
	call	word ptr ds:[PASS_LINE_ROUTINE]
	pop	bp
	pop	es
	call	PASS_COMPARE_LOCATION
	mov	ax, word ptr es:[bp+PE_NEXT]
	mov	word ptr ds:[PASS_TAIL_LINK], ax
	je	@@1
	jmp	short @@5
@@4:	call	word ptr ds:[PASS_LINE_ROUTINE]
	call	word ptr ds:[PASS_STOP_ROUTINE]
	je	@@1
@@5:	jmp	CHECK_OPEN_BLOCKS

; PASS_RESTORE_STATE: see the comment at PASS_LIST_INIT, above.
PASS_RESTORE_STATE:	mov	bx, si
	test	byte ptr es:[bp+PE_FLAGS], PEF_LOCATION
	je	@@1
	mov	ax, word ptr es:[bp+PE_SCOPE]
	mov	word ptr ds:[LOCAL_SCOPE_PROC], ax
	mov	ax, word ptr es:[bp+PE_LINE]
	mov	word ptr ds:[SOURCE_LINE_NUMBER], ax
	mov	ax, word ptr es:[bp+PE_LOC]
	mov	cx, word ptr es:[bp+PE_LOC+2]
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	word ptr ds:[LOCATION_COUNTER+2], cx
	mov	word ptr ds:[LINE_START_LOCATION], ax
	mov	word ptr ds:[LINE_START_LOCATION+2], cx
	add	ax, word ptr es:[bp+PE_LENGTH]
	adc	cx, 0
	mov	word ptr ds:[PASS_EXPECTED_LOCATION], ax
	mov	word ptr ds:[PASS_EXPECTED_LOCATION+2], cx
	ret
@@1:	push	es
	pop	ds
	push	ss
	pop	es
	mov	si, bp
	add	si, 6
	mov	di, SOURCE_LINE_NUMBER
	mov	cx, 0Dh
	rep movsw
	push	ds
	push	bp
	push	ss
	pop	ds
	call	SELECT_DISPATCHER
	mov	ax, word ptr ds:[CURRENT_SEGMENT]
	and	ax, ax
	je	@@2
	call	far ptr HANDLE_ADDRESS
	call	SYMBOL_OBJ_ITEM
@@2:	pop	bp
	pop	es
	mov	word ptr ds:[CURRENT_DATA_LIST], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER]
	mov	word ptr ds:[PASS_EXPECTED_LOCATION], ax
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	mov	word ptr ds:[PASS_EXPECTED_LOCATION+2], ax
	mov	ax, word ptr ds:[LINE_START_LOCATION]
	mov	word ptr ds:[LOCATION_COUNTER], ax
	mov	ax, word ptr ds:[LINE_START_LOCATION+2]
	mov	word ptr ds:[LOCATION_COUNTER+2], ax
	mov	ax, word ptr ds:[LINE_START_ANON_LABEL]
	mov	word ptr ds:[ANON_LABEL_COUNTER], ax
	ret

; PASS_COMPARE_LOCATION: the location counter checked against PASS_EXPECTED_LOCATION. A shorter
; line: while passes remain (PASSES_LEFT) and not in a PASSF_SECOND pass, its pass list entry is
; shortened and LOCATION_CHANGED set (another pass), and the line padded with NOPs; in a
; PASSF_SECOND pass with passes left, nothing more when EMIT_PENDING_PROLOG queues entry code (zero
; flag clear); otherwise "Instruction can be compacted with override" when that warning is on, then
; the NOP padding. A longer one is set back to the expected location; while passes remain and not in
; a PASSF_SECOND pass only its entry is adjusted (LOCATION_CHANGED), else "Forward reference needs
; override". Then [PASS_STOP_ROUTINE].
PASS_COMPARE_LOCATION:	mov	ax, word ptr ds:[PASS_EXPECTED_LOCATION]
	mov	dx, word ptr ds:[PASS_EXPECTED_LOCATION+2]
	mov	bx, ax
	mov	cx, dx
	sub	ax, word ptr ds:[LOCATION_COUNTER]
	sbb	dx, word ptr ds:[LOCATION_COUNTER+2]
	jb	@@6
	and	ax, ax
	je	@@5
	cmp	word ptr ds:[PASSES_LEFT], 0
	je	@@2
	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	jne	@@1
	call	@@8
	jmp	short @@3
@@1:	push	ax
	call	EMIT_PENDING_PROLOG
	pop	ax
	jne	@@5
@@2:	test	word ptr ds:[WARNING_FLAGS], WARNF_ICG
	je	@@3
	mov	cx, E_CAN_BE_COMPACTED+ERRF_WARNING
	call	ERROR_REPORT
@@3:	mov	cx, ax
	push	es
	push	bp
	call	CLEAR_EMITTED
@@4:	mov	al, 90h
	call	EMIT_BYTE
	loop	@@4
	call	FLUSH_EMITTED
	pop	bp
	pop	es
@@5:	push	es
	push	bp
	call	word ptr ds:[PASS_STOP_ROUTINE]
	pop	bp
	pop	es
	ret
@@6:	mov	word ptr ds:[LOCATION_COUNTER], bx
	mov	word ptr ds:[LOCATION_COUNTER+2], cx
	cmp	word ptr ds:[PASSES_LEFT], 0
	je	@@7
	test	byte ptr ds:[PASS_FLAGS], PASSF_SECOND
	jne	@@7
	call	@@8
	jmp	@@5
@@7:	mov	cx, E_FORWARD_REF_NEEDS_OVERRIDE
	call	ERROR_REPORT
	jmp	@@5
@@8:	mov	byte ptr ds:[LOCATION_CHANGED], 0FFh
	test	byte ptr es:[bp+PE_FLAGS], PEF_LOCATION
	je	@@9
	sub	word ptr es:[bp+PE_LENGTH], ax
	ret
@@9:	sub	word ptr es:[bp+PE_LOC], ax
	sbb	word ptr es:[bp+PE_LOC+2], dx
	ret

; PASS_START: see the comment at PASS_LIST_INIT, above.
PASS_START:	push	word ptr ds:[TITLE_LENGTH]
	call	FREE_PENDING_LISTS
	call	PASS_STATE_INIT
	pop	word ptr ds:[TITLE_LENGTH]
	mov	ax, word ptr ds:[START_MODE_FLAGS]
	mov	word ptr ds:[MODE_FLAGS], ax
	call	SELECT_DISPATCHER
	mov	ax, word ptr ds:[START_WARNING_FLAGS]
	mov	word ptr ds:[WARNING_FLAGS], ax
	mov	ax, word ptr ds:[START_LIST_FLAGS]
	mov	word ptr ds:[LISTING_FLAGS], ax
	ret

; PASS_ENTRY_LOCATION: see the comment at PASS_LIST_INIT, above.
PASS_ENTRY_LOCATION:	mov	bp, 1
	push	dx
	call	PASS_ENTRY_ALLOC
	pop	dx
	or	byte ptr es:[bp+PE_FLAGS], PEF_LOCATION
	mov	word ptr es:[bp+PE_LENGTH], dx
	mov	ax, word ptr ds:[LINE_START_LOCATION]
	mov	word ptr es:[bp+PE_LOC], ax
	mov	ax, word ptr ds:[LINE_START_LOCATION+2]
	mov	word ptr es:[bp+PE_LOC+2], ax
	mov	ax, word ptr ds:[SOURCE_LINE_NUMBER]
	mov	word ptr es:[bp+PE_LINE], ax
	mov	ax, word ptr ds:[LOCAL_SCOPE_PROC]
	mov	word ptr es:[bp+PE_SCOPE], ax
	ret

; PASS_ENTRY_STATE: see the comment at PASS_LIST_INIT, above.
PASS_ENTRY_STATE:	mov	bp, 2
	call	PASS_ENTRY_ALLOC
	mov	cx, 0Dh
	mov	di, bp
	add	di, 6
	mov	si, SOURCE_LINE_NUMBER
	rep movsw
	call	far ptr ADDRESS_HANDLE
	mov	word ptr ds:[PASS_LAST_STATE_ENTRY], ax
	ret

; PASS_ENTRY_ALLOC: see the comment at PASS_LIST_INIT, above.
PASS_ENTRY_ALLOC:	cmp	word ptr ds:[PASS_BLOCK_PARAS_LEFT], bp
	jae	@@2
	mov	dx, word ptr ds:[PASS_BLOCK_PARAS_LEFT]
	and	dx, dx
	je	@@1
	mov	ax, word ptr ds:[PASS_BLOCK_NEXT]
	call	far ptr FREE_BLOCK
	mov	word ptr ds:[PASS_BLOCK_PARAS_LEFT], 0
@@1:	mov	cx, 100h
	mov	ax, bp
	call	far ptr ALLOC_BLOCK
	mov	word ptr ds:[PASS_BLOCK_PARAS_LEFT], cx
	mov	word ptr ds:[PASS_BLOCK_NEXT], ax
@@2:	push	bp
	mov	ax, word ptr ds:[PASS_BLOCK_NEXT]
	call	far ptr HANDLE_ADDRESS
	mov	bx, bp
	pop	bp
	add	word ptr ds:[PASS_BLOCK_NEXT], bp
	sub	word ptr ds:[PASS_BLOCK_PARAS_LEFT], bp
	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_KEEP_TEXT
	mov	ax, 4000h
	jne	@@3
	xor	ax, ax
@@3:	push	ax
	push	es
	push	bx
	call	SAVE_LINE_TEXT
	pop	bp
	pop	es
	mov	word ptr es:[bp+PE_TEXT], ax
	pop	ax
	test	byte ptr ds:[LINE_STATUS_FLAGS], LINEF_HAS_CODE
	je	@@4
	or	ah, 20h
@@4:	or	ax, cx
	mov	word ptr es:[bp+PE_TEXT_LEN], ax
	call	far ptr ADDRESS_HANDLE
	push	es
	les	bx, dword ptr ds:[PASS_TAIL_LINK]
	xchg	word ptr es:[bx], ax
	pop	es
	mov	word ptr es:[bp+PE_NEXT], ax
	ret

; PASS_SAME_STATE: carry clear when the assembly state words at LINE_SOURCE (7 words: source
; block, mode flags, segment, local prefix, warnings, anonymous label count, radix and model) are
; the same as in the copy PASS_LAST_STATE_ENTRY holds (at +12h of that entry, left in ES:BP), and
; the line's code length (the location counter less LINE_START_LOCATION) fits in a word; DX = that
; length. Carry set (a full state entry needed) otherwise or with no state entry yet.
PASS_SAME_STATE:	mov	cx, word ptr ds:[PASS_LAST_STATE_ENTRY]
	jcxz	@@1
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	si, LINE_SOURCE
	mov	cx, 7
	mov	di, bp
	add	di, 12h
	repe cmpsw
	jne	@@1
	mov	dx, word ptr ds:[LOCATION_COUNTER]
	sub	dx, word ptr ds:[LINE_START_LOCATION]
	mov	ax, word ptr ds:[LOCATION_COUNTER+2]
	sbb	ax, word ptr ds:[LINE_START_LOCATION+2]
	jne	@@1
	ret
@@1:	stc
	ret

; PASS_ENTRY_TAKE: see the comment at PASS_LIST_INIT, above.
PASS_ENTRY_TAKE:	mov	ax, word ptr es:[bp+PE_NEXT]
	push	es
	push	bp
	les	bx, dword ptr ds:[PASS_TAIL_LINK]
	xchg	word ptr es:[bx], ax
	pop	bp
	pop	es
	push	ax
	push	dx
	mov	ax, word ptr es:[bp+PE_TEXT]
	mov	dx, word ptr es:[bp+PE_TEXT_LEN]
	and	dx, 1FFFh
	call	far ptr FREE_HANDLE
	pop	dx
	pop	ax
	call	far ptr FREE_BLOCK
	ret
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)
SEG1	ends

	end
