; OBJECT.ASM: the object module, kept in memory until the last pass is over. The NEW_OBJ_ routines
; add an item (a segment, a group, an external, a type, a debug entry) to a list, OBJ_DATA_ routines
; collect a segment's bytes, FIXUP_ routines its fixups. WRITE_OBJECT_MODULE walks the list and
; calls the OBJ_WRITE_ routine of each kind, which writes the records with OMF.ASM. A mark like (*1)
; in a comment stands beside another place in this program's code or data that a comment names:
; "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
; what this module gives the others
	public	ERROR_REPORT, STRUCTURE_SIZE, STRUCTURE_TYPE, APPEND_SOURCE_PLACE, APPEND_HEX_WORD
	public	APPEND_ES_STRING, APPEND_STRING_BX, APPEND_TRIMMED, COUNT_ERROR, PRINT_ERROR, OBJ_INIT
	public	NEW_OBJ_RECORD_FIELD, NEW_OBJ_STRUC_MEMBER, NEW_OBJ_STRUC_TYPE, NEW_OBJ_UNION_TYPE
	public	STREAM_NOTE_LINE, DEBUG_ENTRY_COMMENT, DEBUG_ENTRY_STATIC_SYMBOL, DEBUG_ENTRY_STACK_SYMBOL
	public	DEBUG_ENTRY_TYPE_NAME, DEBUG_ENTRY_BEGIN_SCOPE, DEBUG_ENTRY_END_SCOPE
	public	DEBUG_ENTRY_COMMENT_END, STREAM_NOTE_QDEBUG_LINE, NEW_OBJ_DOSSEG, NEW_OBJ_INCLUDELIB
	public	NEW_OBJ_DEPENDENCY, NEW_OBJ_MODULE, NEW_OBJ_GROUP, NEW_OBJ_SEGMENT, NEW_OBJ_EXTERN
	public	NEW_OBJ_COMM, NEW_OBJ_PUBLIC, NEW_OBJ_PUBLIC_REF, NEW_OBJ_PUBLICDLL, NEW_OBJ_STATIC_SYMBOL
	public	NEW_OBJ_STACK_SYMBOL, NEW_OBJ_TYPE_NAME, NEW_OBJ_MODEND, FLUSH_ALL_SEGMENTS
	public	FLUSH_ALL_FIXUPS, SEGMENT_MOVE_TO, SEGMENT_ORG_ENTRY, NEW_DUP_ENTRY, NEW_DATA_ENTRY
	public	NEW_OBJ_ARRAY_TYPE, NEW_OBJ_NEAR_PTR_TYPE, NEW_OBJ_FAR_PTR_TYPE, NEW_OBJ_NEAR32_PTR_TYPE
	public	NEW_OBJ_FAR32_PTR_TYPE, NEW_TYPE_INDEXES, RESERVE_ENTRY, STORE_DATA_BYTES, TRIM_PENDING_DATA
	public	NOTE_DATA_FIXUP, GROUP_ADD_SEGMENT, OBJ_FREE_ALL, FAR_FREE_OBJ_CHILDREN, OBJ_NEXT_PASS
	public	OBJ_FREE_POOL, WRITE_OBJECT_MODULE, FAR_OBJ_FILE_DONE, STREAM_COMMENT, STREAM_COMMENT_END
	public	STREAM_BEGIN_SCOPE, STREAM_END_SCOPE, STREAM_STATIC_SYMBOL, STREAM_STACK_SYMBOL
	public	STREAM_TYPE_NAME, STREAM_LINE, STREAM_LINE_STEP
; routines of the other modules
	extrn	CLEAR_BEFORE_COMDEF:near, CLEAR_PENDING_RECORD:near, END_EXTDEF:near, END_GROUP_RECORD:near
	extrn	END_LIDATA_RECORD:near, END_STRUC_MEMBERS:near, ERROR_SOURCE_LINE:near
	extrn	FLUSH_PENDING_RECORD:near, FORMAT_ERROR:near, LEDATA_PUT_BYTES:near
	extrn	LIDATA_HEADER_SIZES:near, MUL_32_RESULT:near, OBJ_FILE_CLOSE:near, OBJ_FILE_DONE:near
	extrn	OBJ_FILE_INIT:near, WRITE_ARRAY_TYPE:near, WRITE_BEGIN_SCOPE:near, WRITE_COMDEF:near
	extrn	WRITE_DEBUG_VERSION:near, WRITE_DEPENDENCY:near, WRITE_DOSSEG:near, WRITE_EMPTY_LNAMES:near
	extrn	WRITE_END_SCOPE_AT:near, WRITE_EXPDEF:near, WRITE_EXTDEF:near, WRITE_EXTERNAL_TYPE:near
	extrn	WRITE_FAR32_PTR_TYPE:near, WRITE_FAR_PTR_TYPE:near, WRITE_FIXUP:near
	extrn	WRITE_GROUP_MEMBER:near, WRITE_GRPDEF:near, WRITE_HEX_BYTES:near, WRITE_INCLUDELIB:near
	extrn	WRITE_LEDATA_BEGIN:near, WRITE_LEDATA_END:near, WRITE_LIDATA_BEGIN:near
	extrn	WRITE_LIDATA_BYTES:near, WRITE_LIDATA_REPEAT:near, WRITE_LIDATA_ZEROS:near
	extrn	WRITE_LINNUM_ENTRY:near, WRITE_LNAMES_SEGDEF:near, WRITE_LPUBDEF:near, WRITE_MODEND:near
	extrn	WRITE_NEAR32_PTR_TYPE:near, WRITE_NEAR_PTR_TYPE:near, WRITE_PASS_SEPARATOR:near
	extrn	WRITE_PREDEFINED_TYPES:near, WRITE_PUBDEF:near, WRITE_PUBLIC_TYPE:near
	extrn	WRITE_RECORD_FIELD:near, WRITE_SOURCE_FILE:near, WRITE_STACK_SYMBOL:near
	extrn	WRITE_STATIC_SYMBOL:near, WRITE_STRUCTURE_TYPE:near, WRITE_STRUC_MEMBER:near
	extrn	WRITE_THEADR:near, WRITE_THEADR_TEXT:near, WRITE_TYPE_NAME:near, WRITE_UNION_TYPE:near
	extrn	ADDRESS_HANDLE:far, ALLOC_BLOCK:far, ERROR_REPORT_FAR:far, FREE_BLOCK:far
	extrn	HANDLE_ADDRESS:far, SMALL_HANDLE_ADDRESS:far, SOURCE_FILE_LINE:far
; the variables and tables of DATA.ASM this module uses
	extrn	DATA_OFFSET:abs, DATA_RUN_END:abs, DATA_RUN_START:abs, DATA_SEGMENT_INDEX:abs
	extrn	LINE_STREAM_BLOCK:abs, FIXUP_METHODS:abs, DEBUG_STREAM_HANDLERS:abs, ERROR_LINE:abs
	extrn	ERROR_PRINT_ROUTINE:abs, KIND_ITEM_WRITTEN:abs, LIDATA_BLOCK_HEADER:abs
	extrn	LIDATA_LEAF_HEADER:abs, LIDATA_RECORD_OPEN:abs, LINES_RECORD_OPEN:abs, LINE_GROUP:abs
	extrn	LINE_NUMBER:abs, LINE_OFFSET:abs, LINE_SEGMENT:abs, LINE_SOURCE_FILE:abs
	extrn	MAX_RECORDED_ERRORS:abs, MAX_RECORDED_MESSAGES:abs, NEXT_TYPE_INDEX:abs, DEBUG_ENTRY_BLOCK:abs
	extrn	OBJ_ITEM_HEAD:abs, OBJ_ITEM_TAIL:abs, OBJ_POOL_LEFT:abs, OBJ_POOL_SEG:abs, OPTION_FLAGS:abs
	extrn	PASS_FLAGS:abs, QDEBUG_MODULE_SET:abs, RECORDED_ERROR_COUNT:abs, RECORDED_MESSAGE_COUNT:abs
	extrn	SORTED_SEGMENT_HEAD:abs, SORTED_SEGMENT_TAIL:abs, THEADR_TEXT_PTR:abs
SEG1	segment byte public 'CODE'
	assume	cs:SEG1
; ERROR_REPORT: report the error CX at the current line through ERROR_REPORT_FAR, with DI and DX
; as its operands for the message. CX holds the message number in its low bits. 4000h marks a
; fatal error, which is always recorded. 8000h marks a warning: it is not counted as an error, and
; it does not stop later errors on the same line from being recorded.
ERROR_REPORT:	call	far ptr ERROR_REPORT_FAR
	ret

; FAR_MUL_32_RESULT: a far entry (call and RETF) to MUL_32_RESULT.
FAR_MUL_32_RESULT:	call	MUL_32_RESULT
	retf

; STRUCTURE_SIZE: DX:AX = the size of a structure, read from its object data list AX (DLIST_SIZE).
; AX is the STRUCD_ITEM that STRUC_DATA_ITEM returns, not the structure symbol.
STRUCTURE_SIZE:	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+STRUC_SIZE]
	mov	dx, word ptr es:[bp+STRUC_SIZE_HIGH]
	ret

; STRUCTURE_TYPE: BX = the debug type index of a structure, read from its object data list AX
; (+14h, given by NEW_DATA_ENTRY). AX is the STRUCD_ITEM that STRUC_DATA_ITEM returns, not the
; structure symbol.
STRUCTURE_TYPE:	call	far ptr HANDLE_ADDRESS
	mov	bx, word ptr es:[bp+STRUC_TYPE]
	ret
SEG1	ends

SEG2	segment word public 'CODE'
	assume	cs:SEG2
; APPEND_SOURCE_PLACE: append to the message line at [BX] the zero-ended name at ES:DI, then "(n)
; " where n is AX+1 (AX is a zero-based line), or ": " when ES is DGROUP (the "Command line" text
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

; APPEND_HEX_WORD, APPEND_DECIMAL: AX in hex, or in decimal, at [BX] on.
APPEND_HEX_WORD:	xchg	al, ah
	call	@@1
	mov	al, ah
@@1:	mov	ch, al
	mov	cl, 4
	shr	al, cl
	call	@@2
	mov	al, ch
	and	al, 0Fh
@@2:	add	al, '0'
	cmp	al, '9'
	jbe	@@3
	add	al, 7
@@3:	mov	byte ptr [bx], al
	inc	bx
	ret
APPEND_DECIMAL:	mov	ch, '0'
	mov	si, 2710h
	call	@@1
	mov	si, 3E8h
	call	@@1
	mov	si, 64h
	call	@@1
	mov	si, 0Ah
	call	@@1
	mov	si, 1
	mov	ch, 0FFh
@@1:	mov	cl, '0'-1
@@2:	inc	cl
	sub	ax, si
	jae	@@2
	add	ax, si
	cmp	cl, ch
	je	@@3
	mov	ch, 0FFh
	mov	byte ptr [bx], cl
	inc	bx
@@3:	ret

; APPEND_ES_STRING, APPEND_STRING_BX: copy the zero-ended string at ES:SI (or DS:SI) to [BX] on,
; BX left at its end (for building a message line).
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

; APPEND_TRIMMED: the CX characters at ES:DI to [BX] on, without leading blanks, controls as
; blanks.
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

; COUNT_ERROR: count the error record ES:SI. RECORDED_MESSAGE_COUNT goes up by one, and so does
; RECORDED_ERROR_COUNT unless ERR_CODE has 8000h (a warning). Each count is kept no higher than
; its most allowed (MAX_RECORDED_MESSAGES, MAX_RECORDED_ERRORS).
COUNT_ERROR:	inc	word ptr ds:[RECORDED_MESSAGE_COUNT]
	mov	ax, word ptr ds:[MAX_RECORDED_MESSAGES]
	cmp	ax, word ptr ds:[RECORDED_MESSAGE_COUNT]
	jae	@@1
	mov	word ptr ds:[RECORDED_MESSAGE_COUNT], ax
@@1:	test	word ptr es:[si+ERR_CODE], 8000h
	jne	@@2
	inc	word ptr ds:[RECORDED_ERROR_COUNT]
	mov	ax, word ptr ds:[MAX_RECORDED_ERRORS]
	cmp	ax, word ptr ds:[RECORDED_ERROR_COUNT]
	jae	@@2
	mov	word ptr ds:[RECORDED_ERROR_COUNT], ax
@@2:	ret

; PRINT_ERROR: one recorded error: its source line under /z, then the message line, through
; the routine at [ERROR_PRINT_ROUTINE].
PRINT_ERROR:	test	word ptr ds:[OPTION_FLAGS], OPTF_SHOW_LINES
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
	push	cs
	call	near ptr SOURCE_FILE_LINE
	pop	cx
	pop	di
	mov	bx, ERROR_LINE
	sub	di, bx
	jmp	word ptr ds:[ERROR_PRINT_ROUTINE]

; OBJ_INIT: an empty object module.
OBJ_INIT:	xor	ax, ax
	mov	word ptr ds:[OBJ_POOL_LEFT], ax
	mov	word ptr ds:[OBJ_ITEM_HEAD], ax
	mov	word ptr ds:[OBJ_ITEM_TAIL], ax
	mov	word ptr ds:[DEBUG_ENTRY_BLOCK], ax
	mov	word ptr ds:[LINE_STREAM_BLOCK], ax
	mov	word ptr ds:[LINE_SEGMENT], ax
	mov	word ptr ds:[NEXT_TYPE_INDEX], 1Fh
	retf

; NEW_OBJ_RECORD_FIELD, NEW_OBJ_STRUC_MEMBER, NEW_OBJ_STRUC_TYPE, NEW_OBJ_UNION_TYPE: object items
; for Turbo Debugger's type information: a record's field (kind OBJK_RECORD_FIELD), a structure's
; member (17h), a structure or record type (19h), a union type (1Ah).
NEW_OBJ_RECORD_FIELD:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_RECORD_FIELD
	mov	byte ptr es:[bp+OFLD_WIDTH], bl
	pop	word ptr es:[bp+OBJ_INDEX]
	retf
NEW_OBJ_STRUC_MEMBER:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_STRUC_MEMBER
	mov	word ptr es:[bp+OMEM_OFFSET], si
	mov	word ptr es:[bp+OMEM_OFFSET_HIGH], di
	pop	word ptr es:[bp+OBJ_INDEX]
	retf
NEW_OBJ_STRUC_TYPE:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_STRUC_TYPE
	mov	word ptr es:[bp+OSTR_SIZE], si
	mov	word ptr es:[bp+OSTR_SIZE_HIGH], di
	pop	word ptr es:[bp+OBJ_INDEX]
	retf
NEW_OBJ_UNION_TYPE:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_UNION_TYPE
	mov	word ptr es:[bp+OSTR_SIZE], si
	mov	word ptr es:[bp+OSTR_SIZE_HIGH], di
	pop	word ptr es:[bp+OBJ_INDEX]
	retf

; STREAM_NOTE_LINE, STREAM_NOTE_QDEBUG_LINE: a line number noted: STREAM_NOTE_LINE in the line
; stream (LINE_STREAM_BLOCK, items of kind OBJK_LINES): a full entry (a 0 byte, file, segment,
; group, offset as two words, line) or, when the file, segment and group are the same and the line
; is 1-0Fh and the offset 0-0Fh past the last, one byte (line step << 4 | offset step), nothing when
; the line is unchanged; STREAM_NOTE_QDEBUG_LINE (below) in the debug entry stream.
STREAM_NOTE_LINE:	cmp	word ptr ds:[LINE_STREAM_BLOCK], 0
	je	@@5
@@1:	cmp	cx, word ptr ds:[LINE_SEGMENT]
	jne	@@8
	cmp	bp, word ptr ds:[LINE_GROUP]
	jne	@@8
	cmp	ax, word ptr ds:[LINE_SOURCE_FILE]
	jne	@@8
	sub	di, word ptr ds:[LINE_NUMBER]
	je	@@4
	cmp	di, 0Fh
	ja	@@7
	sub	bx, word ptr ds:[LINE_OFFSET]
	sbb	dx, word ptr ds:[LINE_OFFSET+2]
	jne	@@6
	cmp	bx, 0Fh
	ja	@@6
	add	word ptr ds:[LINE_NUMBER], di
	add	word ptr ds:[LINE_OFFSET], bx
	adc	word ptr ds:[LINE_OFFSET+2], dx
	mov	ax, di
	mov	cl, 4
	shl	al, cl
	or	al, bl
@@2:	push	ax
	mov	ax, word ptr ds:[LINE_STREAM_BLOCK]
	push	cs
	call	near ptr HANDLE_ADDRESS
	pop	ax
	mov	di, word ptr es:[bp+SENT_USED]
	cmp	di, 3FFh
	ja	@@10
	add	di, bp
	stosb
@@3:	sub	di, bp
	mov	word ptr es:[bp+SENT_USED], di
@@4:	retf
@@5:	push	ax
	call	@@12
	pop	ax
	jmp	@@1
@@6:	add	bx, word ptr ds:[LINE_OFFSET]
	adc	dx, word ptr ds:[LINE_OFFSET+2]
@@7:	add	di, word ptr ds:[LINE_NUMBER]
@@8:	mov	word ptr ds:[LINE_SOURCE_FILE], ax
	mov	word ptr ds:[LINE_SEGMENT], cx
	mov	word ptr ds:[LINE_GROUP], bp
	mov	word ptr ds:[LINE_OFFSET], bx
	mov	word ptr ds:[LINE_OFFSET+2], dx
	mov	word ptr ds:[LINE_NUMBER], di
@@9:	push	di
	push	bp
	push	ax
	mov	ax, word ptr ds:[LINE_STREAM_BLOCK]
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+SENT_USED]
	cmp	di, 3F3h
	ja	@@11
	add	di, bp
	xor	al, al
	stosb
	pop	ax
	stosw
	mov	ax, cx
	stosw
	pop	ax
	stosw
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	pop	ax
	stosw
	jmp	@@3
@@10:	push	ax
	call	LINE_STREAM_CLOSE
	call	@@12
	pop	ax
	jmp	@@2
@@11:	push	cx
	push	dx
	call	LINE_STREAM_CLOSE
	pop	dx
	pop	cx
	call	@@12
	pop	ax
	pop	bp
	pop	di
	jmp	@@9
@@12:	push	cx
	push	dx
	mov	dx, 40h
	call	OBJ_ALLOC
	pop	dx
	pop	cx
	mov	word ptr ds:[LINE_STREAM_BLOCK], ax
	push	es
	push	bp
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_LINES
	mov	byte ptr es:[bp+SENT_PARAS], 40h
	mov	word ptr es:[bp+SENT_USED], 8
	pop	bp
	pop	es
	ret

; DEBUG_ENTRY_COMMENT, DEBUG_ENTRY_STATIC_SYMBOL, DEBUG_ENTRY_STACK_SYMBOL, DEBUG_ENTRY_TYPE_NAME,
; DEBUG_ENTRY_BEGIN_SCOPE, DEBUG_ENTRY_END_SCOPE, DEBUG_ENTRY_COMMENT_END: entries of the debug
; entry stream (object items of kind OBJK_DEBUG_STREAM, written by WRITE_DEBUG_STREAMS through
; DEBUG_STREAM_HANDLERS), by kind (the entry's first byte): 0 a ?DEBUG C record's text (handle AX,
; length CL), 1 its end, 4 a scope begins, 5 a scope ends, 6-8 local symbols.
DEBUG_ENTRY_COMMENT:	push	ax
	push	cx
	mov	cx, 4
	call	DEBUG_ENTRY_ROOM
	pop	cx
	pop	bx
	mov	al, 0
	stosb
	mov	ax, bx
	stosw
	mov	al, cl
	stosb
	retf
DEBUG_ENTRY_STATIC_SYMBOL:	push	di
	push	cx
	push	ax
	mov	cx, 0Fh
	call	DEBUG_ENTRY_ROOM
	mov	al, 6
	stosb
	pop	ax
	stosw
	pop	ax
	stosw
	mov	ax, bp
	stosw
	mov	ax, dx
	stosw
	mov	ax, bx
	stosw
	mov	ax, si
	stosw
	pop	ax
	stosw
	retf
DEBUG_ENTRY_STACK_SYMBOL:	push	di
	push	cx
	push	ax
	mov	cx, 0Ah
	call	DEBUG_ENTRY_ROOM
	mov	al, 7
	stosb
	pop	ax
	stosw
	pop	ax
	stosb
	mov	ax, bp
	stosw
	mov	ax, si
	stosw
	pop	ax
	stosw
	retf
DEBUG_ENTRY_TYPE_NAME:	push	cx
	push	ax
	mov	cx, 6
	call	DEBUG_ENTRY_ROOM
	mov	al, 8
	stosb
	pop	ax
	stosw
	pop	ax
	stosb
	mov	ax, bp
	stosw
	retf

; DEBUG_ENTRY_BEGIN_SCOPE: an entry of kind 4, a scope begins (?DEBUG B, or a PROC with /zi:
; SET_LOCAL_SCOPE_PROC): the data list AX (CURRENT_DATA_LIST) and the location BX:DX; far.
DEBUG_ENTRY_BEGIN_SCOPE:	push	ax
	mov	cx, 7
	call	DEBUG_ENTRY_ROOM
	pop	cx
	mov	al, 4
	stosb
	mov	ax, cx
	stosw
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	retf

; DEBUG_ENTRY_END_SCOPE: an entry of kind 5, a scope ends (?DEBUG E, or ENDP: CLOSE_PROCEDURE): the
; location BX:DX; far.
DEBUG_ENTRY_END_SCOPE:	mov	cx, 5
	call	DEBUG_ENTRY_ROOM
	mov	al, 5
	stosb
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	retf

; DEBUG_ENTRY_COMMENT_END: a one-byte entry of kind 1 in the debug entry stream (DEBUG_ENTRY_ROOM).
; It marks the end of a ?DEBUG C record (NOTE_QDEBUG_COMMENT_END), where STREAM_COMMENT_END finishes
; the record; far.
DEBUG_ENTRY_COMMENT_END:	mov	cx, 1
	call	DEBUG_ENTRY_ROOM
	mov	al, 1
	stosb
	retf

; STREAM_NOTE_QDEBUG_LINE: see the comment at STREAM_NOTE_LINE, above.
STREAM_NOTE_QDEBUG_LINE:	cmp	cx, word ptr ds:[LINE_SEGMENT]
	jne	@@2
	cmp	bp, word ptr ds:[LINE_GROUP]
	jne	@@2
	mov	ax, di
	sub	ax, word ptr ds:[LINE_NUMBER]
	cmp	ax, 100h
	jae	@@2
	sub	bx, word ptr ds:[LINE_OFFSET]
	sbb	dx, word ptr ds:[LINE_OFFSET+2]
	jne	@@1
	cmp	bx, 100h
	jae	@@1
	add	word ptr ds:[LINE_NUMBER], ax
	add	word ptr ds:[LINE_OFFSET], bx
	adc	word ptr ds:[LINE_OFFSET+2], dx
	mov	ah, bl
	mov	bx, ax
	mov	cx, 3
	call	DEBUG_ENTRY_ROOM
	mov	al, 3
	stosb
	mov	al, bl
	stosb
	mov	al, bh
	stosb
	retf
@@1:	add	bx, word ptr ds:[LINE_OFFSET]
	adc	dx, word ptr ds:[LINE_OFFSET+2]
@@2:	mov	word ptr ds:[LINE_NUMBER], di
	mov	word ptr ds:[LINE_OFFSET], bx
	mov	word ptr ds:[LINE_OFFSET+2], dx
	mov	word ptr ds:[LINE_SEGMENT], cx
	mov	word ptr ds:[LINE_GROUP], bp
	mov	cx, 0Bh
	call	DEBUG_ENTRY_ROOM
	mov	al, 2
	stosb
	mov	ax, bp
	stosw
	mov	ax, word ptr ds:[LINE_SEGMENT]
	stosw
	mov	ax, word ptr ds:[LINE_NUMBER]
	stosw
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	retf

; DEBUG_ENTRY_ROOM: room for CX bytes in the open debug entry block (DEBUG_ENTRY_BLOCK, an object
; item of kind OBJK_DEBUG_STREAM; a new one past 400h): ES:DI where they go.
DEBUG_ENTRY_ROOM:	push	bp
	mov	ax, word ptr ds:[DEBUG_ENTRY_BLOCK]
	and	ax, ax
	je	@@2
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+SENT_USED]
	mov	di, bp
	add	di, ax
	add	ax, cx
	cmp	ax, 400h
	ja	@@1
	mov	word ptr es:[bp+SENT_USED], ax
	pop	bp
	ret
@@1:	push	cx
	push	dx
	call	DEBUG_ENTRY_CLOSE
	pop	dx
	pop	cx
@@2:	push	cx
	push	dx
	mov	dx, 40h
	call	OBJ_ALLOC
	pop	dx
	pop	cx
	mov	word ptr ds:[DEBUG_ENTRY_BLOCK], ax
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_DEBUG_STREAM
	mov	byte ptr es:[bp+SENT_PARAS], 40h
	mov	word ptr es:[bp+SENT_USED], 8
	pop	bp
	jmp	DEBUG_ENTRY_ROOM

; DEBUG_ENTRY_CLOSE, LINE_STREAM_CLOSE, STREAM_BLOCK_LINK: the open debug entry block
; ([DEBUG_ENTRY_BLOCK], or the line stream block [LINE_STREAM_BLOCK]) closed and linked into the
; item list.
LINE_STREAM_CLOSE:	mov	cx, word ptr ds:[LINE_STREAM_BLOCK]
	jcxz	STREAM_BLOCK_LINK_RET
	mov	word ptr ds:[LINE_STREAM_BLOCK], 0
	jmp	short STREAM_BLOCK_LINK
DEBUG_ENTRY_CLOSE:	mov	cx, word ptr ds:[DEBUG_ENTRY_BLOCK]
	jcxz	STREAM_BLOCK_LINK_RET
	mov	word ptr ds:[DEBUG_ENTRY_BLOCK], 0
; STREAM_BLOCK_LINK: link the block of handle CX at the end of the object item list
; ([OBJ_ITEM_TAIL], or [OBJ_ITEM_HEAD] when empty): its +0 the old tail, +2 zero.
STREAM_BLOCK_LINK:	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	cx, word ptr ds:[OBJ_ITEM_TAIL]
	push	cs
	call	near ptr ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr ds:[OBJ_ITEM_TAIL], dx
	mov	word ptr es:[bp+OBJ_PREV], cx
	mov	word ptr es:[bp+OBJ_NEXT], 0
	jcxz	@@1
	push	ds
	push	bp
	push	es
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+OBJ_NEXT], dx
	pop	es
	pop	bp
	pop	ds
	jmp	short STREAM_BLOCK_LINK_RET
@@1:	mov	word ptr ds:[OBJ_ITEM_HEAD], dx
; STREAM_BLOCK_LINK_RET: return: the end of STREAM_BLOCK_LINK. DEBUG_ENTRY_CLOSE and
; LINE_STREAM_CLOSE also jump here when no block is open.
STREAM_BLOCK_LINK_RET:	ret

; NEW_OBJ_DOSSEG, NEW_OBJ_INCLUDELIB, NEW_OBJ_DEPENDENCY, NEW_OBJ_MODULE, NEW_OBJ_GROUP,
; NEW_OBJ_SEGMENT, NEW_OBJ_EXTERN: object items of kinds OBJK_DOSSEG, OBJK_INCLUDELIB,
; OBJK_DEPENDENCY, OBJK_MODULE, OBJK_GROUP, OBJK_SEGMENT and OBJK_EXTERN. As for NEW_OBJ_ITEM, AX is
; the handle of the name and CL its length; ES:BP is the item, and AX its handle (ADDRESS_HANDLE)
; except for DOSSEG and INCLUDELIB. A dependency gets the file time BX and date DX. A group gets an
; empty segment list. A segment gets its attributes DL, frame BX and class name SI (length CH), with
; an empty data stream and size 0. An external gets its debug type index BP. Far.
NEW_OBJ_DOSSEG:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_DOSSEG
	retf
NEW_OBJ_INCLUDELIB:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_INCLUDELIB
	retf
NEW_OBJ_DEPENDENCY:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_DEPENDENCY
	mov	word ptr es:[bp+ODEP_TIME], bx
	mov	word ptr es:[bp+ODEP_DATE], dx
	push	cs
	call	near ptr ADDRESS_HANDLE
	retf
NEW_OBJ_MODULE:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_MODULE
	push	cs
	call	near ptr ADDRESS_HANDLE
	retf
NEW_OBJ_GROUP:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_GROUP
	mov	word ptr es:[bp+OGRP_SEGMENTS], 0
	push	cs
	call	near ptr ADDRESS_HANDLE
	retf
NEW_OBJ_SEGMENT:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_SEGMENT
	mov	byte ptr es:[bp+OSEG_ATTR], dl
	mov	word ptr es:[bp+OSEG_FRAME], bx
	mov	word ptr es:[bp+OSEG_CLASS], si
	mov	byte ptr es:[bp+OSEG_CLASS_LENGTH], ch
	xor	ax, ax
	mov	word ptr es:[bp+OSEG_GROUP_NEXT], ax
	mov	word ptr es:[bp+OSEG_FIRST], ax
	mov	word ptr es:[bp+OSEG_LAST], ax
	mov	word ptr es:[bp+OSEG_SIZE], ax
	mov	word ptr es:[bp+OSEG_SIZE_HIGH], ax
	mov	word ptr es:[bp+OSEG_FIXUPS], ax
	mov	word ptr es:[bp+OSEG_PENDING], ax
	mov	word ptr es:[bp+OSEG_SEARCH], ax
	push	cs
	call	near ptr ADDRESS_HANDLE
	retf
NEW_OBJ_EXTERN:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_EXTERN
	pop	word ptr es:[bp+OEXT_TYPE]
	push	cs
	call	near ptr ADDRESS_HANDLE
	retf

; NEW_OBJ_COMM, OBJ_WRITE_COMM: a communal variable's object item (kind OBJK_COMM) and its record.
NEW_OBJ_COMM:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_COMM
	pop	word ptr es:[bp+OCOMM_TYPE]
	mov	word ptr es:[bp+OCOMM_COUNT], bx
	mov	word ptr es:[bp+OCOMM_COUNT_HIGH], dx
	mov	word ptr es:[bp+OCOMM_SIZE], si
	mov	word ptr es:[bp+OCOMM_SIZE_HIGH], di
	mov	byte ptr es:[bp+OCOMM_FAR], ch
	push	cs
	call	near ptr ADDRESS_HANDLE
	retf

; NEW_OBJ_PUBLIC, NEW_OBJ_PUBLICDLL, NEW_OBJ_PUBLIC_REF: an object item (kind OBJK_PUBLIC,
; OBJK_PUBLICDLL or OBJK_PUBLIC_REF) for a public symbol, a PUBLICDLL one, or one only a fixup
; refers to: its name, segment, group and offset.
NEW_OBJ_PUBLIC:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_PUBLIC
; NEW_OBJ_PUBLIC_FIELDS: the public item ES:BP's fields filled: DX its segment (OPUB_GROUP), BX its
; group, SI:DI its offset, the stacked word the symbol's number (OPUB_TYPE).
NEW_OBJ_PUBLIC_FIELDS:	mov	word ptr es:[bp+OPUB_GROUP], dx
	mov	word ptr es:[bp+OPUB_SEGMENT], bx
	mov	word ptr es:[bp+OPUB_OFFSET], si
	mov	word ptr es:[bp+OPUB_OFFSET_HIGH], di
	pop	word ptr es:[bp+OPUB_TYPE]
	retf
NEW_OBJ_PUBLIC_REF:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_PUBLIC_REF
	jmp	NEW_OBJ_PUBLIC_FIELDS
NEW_OBJ_PUBLICDLL:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_PUBLICDLL
	jmp	NEW_OBJ_PUBLIC_FIELDS

; NEW_OBJ_STATIC_SYMBOL, NEW_OBJ_STACK_SYMBOL, NEW_OBJ_TYPE_NAME, OBJ_WRITE_STATIC_SYMBOL: object
; items for Turbo Debugger's local symbols (kinds OBJK_STATIC_SYMBOL, OBJK_STACK_SYMBOL,
; OBJK_TYPE_NAME), and the writer of kind OBJK_STATIC_SYMBOL's.
NEW_OBJ_STATIC_SYMBOL:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_STATIC_SYMBOL
	mov	word ptr es:[bp+OLOC_SEGMENT], bx
	mov	word ptr es:[bp+OLOC_GROUP], dx
	mov	word ptr es:[bp+OLOC_OFFSET], si
	mov	word ptr es:[bp+OLOC_OFFSET_HIGH], di
	pop	word ptr es:[bp+OBJ_INDEX]
	retf
NEW_OBJ_STACK_SYMBOL:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_STACK_SYMBOL
	mov	word ptr es:[bp+OLOC_OFFSET], si
	mov	word ptr es:[bp+OLOC_OFFSET_HIGH], di
	pop	word ptr es:[bp+OBJ_INDEX]
	retf
NEW_OBJ_TYPE_NAME:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_TYPE_NAME
	pop	word ptr es:[bp+OBJ_INDEX]
	retf

; NEW_OBJ_MODEND: the object item (kind OBJK_MODEND) for END and its start address. AL is the MODEND
; type, kept in OMOD_TYPE: 0 for no start address, 0C1h with one (NOTE_START_ADDRESS). The start
; address BX:DX goes to OMOD_OFFSET, and its frame and target object items SI and DI (from
; SYMBOL_OBJ_ITEM) to OMOD_FRAME and OMOD_TARGET; far.
NEW_OBJ_MODEND:	mov	cx, ax
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_MODEND
	mov	word ptr es:[bp+OMOD_OFFSET], bx
	mov	word ptr es:[bp+OMOD_OFFSET_HIGH], dx
	mov	word ptr es:[bp+OMOD_FRAME], si
	mov	word ptr es:[bp+OMOD_TARGET], di
	mov	byte ptr es:[bp+OMOD_TYPE], cl
	retf

; FLUSH_ALL_SEGMENTS, FLUSH_ALL_FIXUPS: every segment's pending data entries (after the open data
; blocks are closed), or its pending fixups, moved into its stream.
FLUSH_ALL_SEGMENTS:	call	DEBUG_ENTRY_CLOSE
	call	LINE_STREAM_CLOSE
	mov	al, OBJK_SEGMENT
	mov	bx, offset SEGMENT_FLUSH_PENDING
	call	FOR_EACH_OF_KIND_COPY
	retf
; FLUSH_ALL_FIXUPS: every segment's pending fixups moved into its stream
; (SEGMENT_FLUSH_FIXUPS through FOR_EACH_OF_KIND_COPY).
FLUSH_ALL_FIXUPS:	mov	al, OBJK_SEGMENT
	mov	bx, offset SEGMENT_FLUSH_FIXUPS
	call	FOR_EACH_OF_KIND_COPY
	retf

; SEGMENT_MOVE_TO, SEGMENT_ORG_ENTRY: the location in the data list AX (CURRENT_DATA_LIST) moves.
; SEGMENT_MOVE_TO (ORG; closing a segment or structure) raises the list's size (DLIST_SIZE) to
; DI:SI, the location being left, if that is larger. Outside the end-of-pass replay (PASSF_REPLAY),
; it first flushes the list's pending entries when the new location BX:DX differs from DI:SI.
; SEGMENT_ORG_ENTRY (ORG, from SET_LOCATION) flushes the pending entries and adds a stream entry of
; kind OBJK_ORG for the new location BX:DX. In the replay, it finds the kind OBJK_ORG entry already
; at BX:DX and makes it the pending entry (DLIST_PENDING) and search position (DLIST_SEARCH). Far.
; The store of the location's low word is written with the equate SENT_USED (+6), whose name is
; about a data entry's bytes in use; in a kind OBJK_ORG entry that word is the location's low word.
SEGMENT_MOVE_TO:	push	cs
	call	near ptr HANDLE_ADDRESS
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@2
	cmp	dx, di
	jne	@@1
	cmp	bx, si
	je	@@2
@@1:	push	di
	call	SEGMENT_FLUSH_PENDING
	pop	di
@@2:	mov	ax, word ptr es:[bp+DLIST_SIZE]
	sub	ax, si
	mov	ax, word ptr es:[bp+DLIST_SIZE_HIGH]
	sbb	ax, di
	jae	@@3
	mov	word ptr es:[bp+DLIST_SIZE], si
	mov	word ptr es:[bp+DLIST_SIZE_HIGH], di
@@3:	retf
SEGMENT_ORG_ENTRY:	push	cs
	call	near ptr HANDLE_ADDRESS
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@1
	call	SEGMENT_FLUSH_PENDING
	call	SEGMENT_NEW_ENTRY
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_ORG
	mov	word ptr es:[bp+ORG_LOC], bx
	mov	word ptr es:[bp+ORG_LOC_HIGH], dx
	retf
@@1:	push	es
	push	bp
	call	SEGMENT_FLUSH_FIXUPS
	mov	ax, word ptr es:[bp+DLIST_PENDING]
	or	ax, ax
	jne	@@2
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	jmp	short @@4
@@2:	push	cs
	call	near ptr HANDLE_ADDRESS
@@3:	mov	ax, word ptr es:[bp+OBJ_NEXT]
@@4:	or	ax, ax
	je	@@5
	push	cs
	call	near ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_ORG
	jne	@@3
	cmp	dx, word ptr es:[bp+ORG_LOC_HIGH]
	jne	@@3
	cmp	bx, word ptr es:[bp+ORG_LOC]
	jne	@@3
	push	cs
	call	near ptr ADDRESS_HANDLE
	pop	bp
	pop	es
	mov	word ptr es:[bp+DLIST_PENDING], ax
	mov	word ptr es:[bp+DLIST_SEARCH], ax
@@5:	retf

; NEW_DUP_ENTRY: a DUP block's entry (kind OBJK_DUP) in the stream of the data list AX, added after
; the list's pending entries are flushed. It holds the location BX:DX (DUP_LOC), the count DI:SI
; (DUP_COUNT), and an empty item list (DLIST_FIRST, which WRITE_DUP_BLOCK walks) with size 0 of its
; own. AX = the entry. In the end-of-pass replay (PASSF_REPLAY), the pending fixups are placed
; first, then the kind OBJK_DUP entry already at BX:DX is found (the search starts at DLIST_PENDING,
; or at the first entry) and made the pending entry and search position (DLIST_PENDING,
; DLIST_SEARCH). AX = that entry, or 0 when there is none. Far. The store of the location's low word
; is written with the equate SENT_USED (+6), whose name is about a data entry's bytes in use; in a
; kind OBJK_DUP entry that word is the location's low word.
NEW_DUP_ENTRY:	push	cs
	call	near ptr HANDLE_ADDRESS
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@1
	push	di
	call	SEGMENT_FLUSH_PENDING
	pop	di
	call	SEGMENT_NEW_ENTRY
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_DUP
	mov	word ptr es:[bp+DUP_COUNT], si
	mov	word ptr es:[bp+DUP_COUNT_HIGH], di
	mov	word ptr es:[bp+DUP_LOC], bx
	mov	word ptr es:[bp+DUP_LOC_HIGH], dx
	xor	ax, ax
	mov	word ptr es:[bp+DLIST_FIRST], ax
	mov	word ptr es:[bp+DLIST_LAST], ax
	mov	word ptr es:[bp+DLIST_SIZE], ax
	mov	word ptr es:[bp+DLIST_SIZE_HIGH], ax
	mov	word ptr es:[bp+DLIST_PENDING], ax
	mov	word ptr es:[bp+DLIST_FIXUPS], ax
	mov	word ptr es:[bp+DLIST_SEARCH], ax
	push	cs
	call	near ptr ADDRESS_HANDLE
	retf
@@1:	push	es
	push	bp
	call	SEGMENT_FLUSH_FIXUPS
	mov	ax, word ptr es:[bp+DLIST_PENDING]
	or	ax, ax
	jne	@@4
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	jmp	short @@3
@@2:	mov	ax, word ptr es:[bp+OBJ_NEXT]
@@3:	or	ax, ax
	je	@@5
@@4:	push	cs
	call	near ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_DUP
	jne	@@2
	cmp	dx, word ptr es:[bp+DUP_LOC_HIGH]
	jne	@@2
	cmp	bx, word ptr es:[bp+DUP_LOC]
	jne	@@2
	push	cs
	call	near ptr ADDRESS_HANDLE
	pop	bp
	pop	es
	mov	word ptr es:[bp+DLIST_PENDING], ax
	mov	word ptr es:[bp+DLIST_SEARCH], ax
	retf
@@5:	pop	bp
	pop	es
	retf

; NEW_DATA_ENTRY, RESERVE_ENTRY, NEW_FIXUP_ENTRY: segment stream entries: a data list (kind
; OBJK_DATA_LIST, location BX:DX, given the next debug type index, two reserved; with AX 0 a
; stand-alone item, as STRUC_TYPE_ITEM makes, else a new entry in the data list AX's stream), room
; reserved (7), a fixup (6).
NEW_DATA_ENTRY:	or	ax, ax
	je	@@1
	push	cs
	call	near ptr HANDLE_ADDRESS
	call	SEGMENT_NEW_ENTRY
	jmp	short @@2
@@1:	mov	dx, 2
	call	OBJ_ALLOC
	push	cs
	call	near ptr HANDLE_ADDRESS
@@2:	mov	byte ptr es:[bp+OBJ_KIND], OBJK_DATA_LIST
	mov	word ptr es:[bp+STRUC_LOC], bx
	mov	word ptr es:[bp+STRUC_LOC_HIGH], dx
	xor	ax, ax
	mov	word ptr es:[bp+DLIST_FIRST], ax
	mov	word ptr es:[bp+DLIST_LAST], ax
	mov	word ptr es:[bp+DLIST_SIZE], ax
	mov	word ptr es:[bp+DLIST_SIZE_HIGH], ax
	mov	word ptr es:[bp+DLIST_PENDING], ax
	mov	word ptr es:[bp+DLIST_FIXUPS], ax
	mov	word ptr es:[bp+STRUC_NEAR_PTR_TYPE], ax
	mov	word ptr es:[bp+STRUC_FAR_PTR_TYPE], ax
	mov	word ptr es:[bp+STRUC_NEAR32_PTR_TYPE], ax
	mov	word ptr es:[bp+STRUC_FAR32_PTR_TYPE], ax
	mov	ax, word ptr ds:[NEXT_TYPE_INDEX]
	add	word ptr ds:[NEXT_TYPE_INDEX], 2
	mov	word ptr es:[bp+STRUC_TYPE], ax
	push	cs
	call	near ptr ADDRESS_HANDLE
	retf

; NEW_OBJ_ARRAY_TYPE: an object item (kind OBJK_ARRAY_TYPE) for an array type (DUP): its size in
; bytes DX:AX and element type BX.
NEW_OBJ_ARRAY_TYPE:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_ARRAY_TYPE
	mov	word ptr es:[bp+OTYPE_SIZE], ax
	mov	word ptr es:[bp+OTYPE_SIZE_HIGH], dx
	and	dx, dx
	je	SET_TYPE_INDEX
	mov	word ptr es:[bp+OTYPE_BASE], bx
	mov	bx, word ptr ds:[NEXT_TYPE_INDEX]
	mov	word ptr es:[bp+OTYPE_INDEX], bx
	add	word ptr ds:[NEXT_TYPE_INDEX], 2
	retf

; NEW_OBJ_NEAR_PTR_TYPE, NEW_OBJ_FAR_PTR_TYPE, NEW_OBJ_NEAR32_PTR_TYPE, NEW_OBJ_FAR32_PTR_TYPE:
; object items (OBJK_NEAR_PTR_TYPE to OBJK_FAR32_PTR_TYPE) for a pointer type to the type BX (TD's
; types 15h, 16h, 18h, 19h), each given the next type index.
NEW_OBJ_NEAR_PTR_TYPE:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_NEAR_PTR_TYPE
; SET_TYPE_INDEX: a type item ES:BP finished: the type BX at +16h, the next type index
; (counted up by one) at +14h; also NEW_OBJ_ARRAY_TYPE's for a count under 10000h.
SET_TYPE_INDEX:	mov	word ptr es:[bp+OTYPE_BASE], bx
	mov	bx, word ptr ds:[NEXT_TYPE_INDEX]
	mov	word ptr es:[bp+OTYPE_INDEX], bx
	inc	word ptr ds:[NEXT_TYPE_INDEX]
	retf
NEW_OBJ_FAR_PTR_TYPE:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_FAR_PTR_TYPE
	jmp	SET_TYPE_INDEX
	retf
NEW_OBJ_NEAR32_PTR_TYPE:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_NEAR32_PTR_TYPE
	jmp	SET_TYPE_INDEX
NEW_OBJ_FAR32_PTR_TYPE:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_FAR32_PTR_TYPE
	jmp	SET_TYPE_INDEX

; NEW_TYPE_INDEXES: BX = two new type indexes (the second for its pointer).
NEW_TYPE_INDEXES:	mov	bx, word ptr ds:[NEXT_TYPE_INDEX]
	add	word ptr ds:[NEXT_TYPE_INDEX], 2
	retf

; RESERVE_ENTRY: unless PASSF_REPLAY (2) is set (the end-of-pass replay), an entry of kind OBJK_ROOM
; (room reserved: BX, DX, CX) added to the segment AX's data stream as its DLIST_PENDING, pending
; data flushed around it; far.
RESERVE_ENTRY:	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	@@1
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	es
	push	bp
	call	SEGMENT_FLUSH_PENDING
	push	dx
	mov	dx, 1
	push	cx
	call	OBJ_ALLOC
	pop	cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_ROOM
	mov	byte ptr es:[bp+SENT_PARAS], dl
	mov	di, bp
	add	di, 8
	mov	ax, bx
	stosw
	pop	ax
	stosw
	mov	ax, cx
	stosw
	sub	di, bp
	mov	word ptr es:[bp+SENT_USED], di
	push	cs
	call	near ptr ADDRESS_HANDLE
	pop	bp
	pop	es
	mov	word ptr es:[bp+DLIST_PENDING], ax
	call	SEGMENT_FLUSH_PENDING
@@1:	retf
; STORE_IN_PLACE: STORE_DATA_BYTES in the end-of-pass replay (PASSF_REPLAY): the CX bytes DS:SI
; written over the data entry (kind OBJK_BYTES) already in the stream of the data list ES:BP that
; holds all of them at BX:DX (nothing written otherwise), the search starting at DLIST_PENDING (left
; at the entry reached) or the first entry (+0Ch), along each entry's +2.
STORE_IN_PLACE:	mov	ax, word ptr es:[bp+DLIST_PENDING]
	and	ax, ax
	jne	@@1
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	jmp	short @@6
@@1:	push	es
	push	bp
	push	cs
	call	near ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_BYTES
	jne	@@5
	sub	bx, word ptr es:[bp+DENT_LOC]
	sbb	dx, word ptr es:[bp+DENT_LOC_HIGH]
	jb	@@2
	jne	@@4
	cmp	bx, word ptr es:[bp+DENT_COUNT]
	jae	@@4
	mov	di, bp
	add	di, bx
	add	di, 0Eh
	add	bx, cx
	cmp	word ptr es:[bp+DENT_COUNT], bx
	jb	@@2
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
@@2:	pop	bp
	pop	es
@@3:	retf
@@4:	add	bx, word ptr es:[bp+DENT_LOC]
	adc	dx, word ptr es:[bp+DENT_LOC_HIGH]
@@5:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	pop	bp
	pop	es
@@6:	and	ax, ax
	je	@@3
	mov	word ptr es:[bp+DLIST_PENDING], ax
	jmp	@@1
	even

; STORE_DATA_BYTES: CX emitted bytes (DS:SI) at BX:DX stored in the data list AX: for a segment,
; added to its pending data entry (DLIST_PENDING) up to 1F2h bytes, else in a new data entry (kind
; OBJK_BYTES); for another list, a data entry of their own; in the end-of-pass replay, written in
; place (STORE_IN_PLACE); far.
STORE_DATA_BYTES:	push	cs
	call	near ptr HANDLE_ADDRESS
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	STORE_IN_PLACE
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_SEGMENT
	jne	@@1
	mov	ax, word ptr es:[bp+OSEG_PENDING]
	or	ax, ax
	je	@@3
	push	es
	push	bp
	push	cs
	call	near ptr HANDLE_ADDRESS
	sub	bx, word ptr es:[bp+DENT_LOC]
	mov	di, bp
	add	di, bx
	add	bx, cx
	cmp	bx, 1F2h
	ja	@@2
	add	di, 0Eh
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	sub	di, bp
	mov	word ptr es:[bp+DENT_COUNT], bx
	mov	word ptr es:[bp+SENT_USED], di
	pop	bp
	pop	es
	retf
@@1:	mov	di, dx
	mov	dx, cx
	add	dx, 1Dh
	shr	dx, 1
	shr	dx, 1
	shr	dx, 1
	shr	dx, 1
	call	@@4
	call	SEGMENT_FLUSH_PENDING
	retf
@@2:	add	bx, word ptr es:[bp+DENT_LOC]
	sub	bx, cx
	pop	bp
	pop	es
	call	SEGMENT_FLUSH_PENDING
@@3:	mov	di, dx
	mov	dx, 20h
	call	@@4
	retf
@@4:	push	es
	push	bp
	push	cx
	call	OBJ_ALLOC
	pop	cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_BYTES
	mov	byte ptr es:[bp+SENT_PARAS], dl
	push	di
	mov	di, bp
	add	di, 8
	mov	ax, bx
	stosw
	pop	ax
	stosw
	mov	ax, cx
	stosw
	shr	cx, 1
	rep movsw
	rcl	cx, 1
	rep movsb
	sub	di, bp
	mov	word ptr es:[bp+SENT_USED], di
	push	cs
	call	near ptr ADDRESS_HANDLE
	pop	bp
	pop	es
	mov	word ptr es:[bp+DLIST_PENDING], ax
	ret

; TRIM_PENDING_DATA: when the data list AX is a segment item (kind OBJK_SEGMENT) with a pending data
; entry (DLIST_PENDING), cut that entry to end at the location BX: its byte count (DENT_COUNT)
; becomes BX less its start (DENT_LOC), and its used size (SENT_USED) follows. Otherwise it does
; nothing. Far. Its only caller is TRIM_DATA_AT_LOCATION, which PASS_RUN calls after each line with
; the location counter.
TRIM_PENDING_DATA:	push	cs
	call	near ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_SEGMENT
	jne	@@1
	mov	ax, word ptr es:[bp+OSEG_PENDING]
	or	ax, ax
	je	@@1
	push	cs
	call	near ptr HANDLE_ADDRESS
	sub	bx, word ptr es:[bp+DENT_LOC]
	mov	di, bx
	add	di, 0Eh
	mov	word ptr es:[bp+DENT_COUNT], bx
	mov	word ptr es:[bp+SENT_USED], di
@@1:	retf
; FIXUP_NOT_FOUND: reached from FIXUP_FIND_BLOCK in the end-of-pass replay when the fixup at DX:BX
; lies before the fixup at DI of the fixup block ES:BP, so it is not in that block. DI is kept as
; the block's search position (FIXB_SEARCH), and the fixup is then added as a new one to the list's
; pending fixup block (FIXUP_ADD_PENDING).
FIXUP_NOT_FOUND:	mov	word ptr es:[bp+FIXB_SEARCH], di
	pop	di
; FIXUP_ADD_PENDING: NOTE_DATA_FIXUP's adding of the fixup to the stream ES:BP (popped): appended
; to the pending fixup entry +1Eh (FIXUP_APPEND) or a new one; a list whose +4 is not 0 gets
; its own.
FIXUP_ADD_PENDING:	pop	bp
	pop	es
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_SEGMENT
	jne	@@1
	mov	ax, word ptr es:[bp+OSEG_FIXUPS]
	and	ax, ax
	je	@@3
	push	es
	push	bp
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	di
	mov	ax, word ptr es:[bp+SENT_USED]
	mov	di, bp
	add	di, ax
	add	ax, 9
	cmp	ax, 0D0h
	ja	@@2
	jmp	FIXUP_APPEND
@@1:	mov	ax, dx
	mov	dx, 2
	call	NEW_FIXUP_ENTRY
	call	SEGMENT_FLUSH_FIXUPS
	retf
@@2:	pop	di
	pop	bp
	pop	es
	call	SEGMENT_FLUSH_FIXUPS
@@3:	jmp	FIXUP_NEW_BLOCK
; FIXUP_FIND_BLOCK: NOTE_DATA_FIXUP's rewrite at a fixup entry ES:BP (kind OBJK_FIXUPS): the 9-byte
; record at offset DX:BX, found from the cursor +8 on, rewritten with CL, DX:BX, SI and the stacked
; DI.
FIXUP_FIND_BLOCK:	push	di
	mov	di, word ptr es:[bp+SENT_USED]
	sub	di, 9
	mov	ax, word ptr es:[bp+di+FIX_LOC]
	sub	ax, bx
	mov	ax, word ptr es:[bp+di+FIX_LOC_HIGH]
	sbb	ax, dx
	jb	@@3
	mov	di, word ptr es:[bp+FIXB_SEARCH]
@@1:	cmp	bx, word ptr es:[bp+di+FIX_LOC]
	mov	ax, dx
	sbb	ax, word ptr es:[bp+di+FIX_LOC_HIGH]
	jb	FIXUP_NOT_FOUND
	jne	@@2
	cmp	bx, word ptr es:[bp+di+FIX_LOC]
	je	@@4
@@2:	add	di, 9
	jmp	@@1
@@3:	pop	di
	jmp	short FIXUP_ITEM_DONE
@@4:	mov	word ptr es:[bp+FIXB_SEARCH], di
	add	di, bp
	mov	al, cl
	stosb
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	mov	ax, si
	stosw
	pop	ax
	stosw
; FIXUP_FIND_DONE: pop the stream ES:BP, then a far return.
FIXUP_FIND_DONE:	pop	bp
	pop	es
; FIXUP_SEARCH_RETF: return (far): the end of FIXUP_FIND_DONE. FIXUP_LINK_NEXT also jumps here
; when FIXUP_IN_PLACE's search reaches the end of the stream.
FIXUP_SEARCH_RETF:	retf
; FIXUP_IN_PLACE: NOTE_DATA_FIXUP in the end-of-pass replay (PASSF_REPLAY): the fixup at BX:DX
; looked for among the stream ES:BP's data entries (kind OBJK_BYTES) and fixup blocks (kind
; OBJK_FIXUPS), the search starting at the last place (its cursor +1Ah) or the first entry (+0Ch):
; one already at BX:DX is rewritten, else it is added as a new fixup (FIXUP_ADD_PENDING).
FIXUP_IN_PLACE:	mov	ax, word ptr es:[bp+DLIST_SEARCH]
	and	ax, ax
	jne	FIXUP_NEXT_ITEM
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	jmp	short FIXUP_LINK_NEXT
; FIXUP_NEXT_ITEM: NOTE_DATA_FIXUP's rewrite at the entry AX: a fixup entry (kind OBJK_FIXUPS) to
; FIXUP_FIND_BLOCK, a data entry (kind OBJK_BYTES) to FIXUP_IN_DATA, any other passed by.
FIXUP_NEXT_ITEM:	push	es
	push	bp
	push	cs
	call	near ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_FIXUPS
	je	FIXUP_FIND_BLOCK
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_BYTES
	je	FIXUP_IN_DATA
; FIXUP_ITEM_DONE: FIXUP_IN_PLACE's search going on to the entry's next (+2), the stream ES:BP
; popped.
FIXUP_ITEM_DONE:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	pop	bp
	pop	es
; FIXUP_LINK_NEXT: NOTE_DATA_FIXUP's rewrite: the next entry AX, if any, kept as the stream's
; cursor (+1Ah) and looked at (FIXUP_NEXT_ITEM); none: return.
FIXUP_LINK_NEXT:	and	ax, ax
	je	FIXUP_SEARCH_RETF
	mov	word ptr es:[bp+DLIST_SEARCH], ax
	jmp	FIXUP_NEXT_ITEM
; FIXUP_IN_DATA: NOTE_DATA_FIXUP's rewrite at a data entry (kind OBJK_BYTES): offset DX:BX before
; it: done; within it: the fixup added (FIXUP_ADD_PENDING); past it: the pending fixups flushed, on
; to the next.
FIXUP_IN_DATA:	sub	bx, word ptr es:[bp+DENT_LOC]
	sbb	dx, word ptr es:[bp+DENT_LOC_HIGH]
	jb	FIXUP_FIND_DONE
	jne	@@1
	cmp	bx, word ptr es:[bp+DENT_COUNT]
	jae	@@1
	add	bx, word ptr es:[bp+DENT_LOC]
	adc	dx, word ptr es:[bp+DENT_LOC_HIGH]
	jmp	FIXUP_ADD_PENDING
@@1:	add	bx, word ptr es:[bp+DENT_LOC]
	adc	dx, word ptr es:[bp+DENT_LOC_HIGH]
	push	cs
	call	near ptr ADDRESS_HANDLE
	pop	bp
	pop	es
	push	ax
	call	SEGMENT_FLUSH_FIXUPS
	pop	ax
	push	es
	push	bp
	push	cs
	call	near ptr HANDLE_ADDRESS
	jmp	FIXUP_ITEM_DONE
; NOTE_DATA_FIXUP: note a fixup (9 bytes: CL its kind, DX:BX its location, SI and DI the object
; items it refers to) in the stream of the data list AX. For a segment item, the pending data
; entry is flushed first when more than 1F0h bytes of it are used. The fixup then goes at the end
; of the pending fixup block (DLIST_FIXUPS) while the block has room (at most 0D0h bytes). Otherwise
; the full block is flushed and a new one begun (FIXUP_FLUSH, FIXUP_NEW_BLOCK), and a new block is
; also begun when there is none. Another data list gets a fixup entry of its own (FIXUP_NEW_ENTRY).
; In the end-of-pass replay (PASSF_REPLAY), the fixup is looked for in place (FIXUP_IN_PLACE). Far.
NOTE_DATA_FIXUP:	push	cs
	call	near ptr HANDLE_ADDRESS
	test	byte ptr ds:[PASS_FLAGS], PASSF_REPLAY
	jne	FIXUP_IN_PLACE
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_SEGMENT
	jne	FIXUP_NEW_ENTRY
	mov	ax, word ptr es:[bp+OSEG_PENDING]
	or	ax, ax
	je	@@1
	push	es
	push	bp
	push	cs
	call	near ptr HANDLE_ADDRESS
	cmp	word ptr es:[bp+SENT_USED], 1F0h
	pop	bp
	pop	es
	jbe	@@1
	push	di
	call	SEGMENT_FLUSH_PENDING
	pop	di
@@1:	mov	ax, word ptr es:[bp+OSEG_FIXUPS]
	or	ax, ax
	je	FIXUP_NEW_BLOCK
	push	es
	push	bp
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+SENT_USED]
	push	di
	mov	di, bp
	add	di, ax
	add	ax, 9
	cmp	ax, 0D0h
	ja	FIXUP_FLUSH
; FIXUP_APPEND: add a fixup as 9 bytes at DI, the end of the fixup block ES:BP, whose used size
; (SENT_USED) becomes AX. The bytes are CL, BX and DX (the location DX:BX), SI, and the caller's DI,
; which the caller pushed above the saved list ES:BP. ES:BP is popped back to the list; far return.
FIXUP_APPEND:	mov	word ptr es:[bp+SENT_USED], ax
	mov	al, cl
	stosb
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	mov	ax, si
	stosw
	pop	ax
	stosw
	pop	bp
	pop	es
	retf
; FIXUP_NEW_ENTRY: for a data list ES:BP that is not a segment item (from NOTE_DATA_FIXUP), the
; fixup gets a fixup entry of its own (NEW_FIXUP_ENTRY, 2 paragraphs), which is moved at once to
; the end of the list's stream (SEGMENT_FLUSH_LIST with DI = DLIST_FIXUPS); far.
FIXUP_NEW_ENTRY:	mov	ax, dx
	mov	dx, 2
	call	NEW_FIXUP_ENTRY
	mov	di, DLIST_FIXUPS
	call	SEGMENT_FLUSH_LIST
	retf
; FIXUP_FLUSH: the pending fixup entry full: moved into the stream (SEGMENT_FLUSH_LIST of
; +1Eh), then FIXUP_NEW_BLOCK.
FIXUP_FLUSH:	pop	ax
	pop	bp
	pop	es
	push	ax
	mov	di, DLIST_FIXUPS
	call	SEGMENT_FLUSH_LIST
	pop	di
; FIXUP_NEW_BLOCK: the fixup put in a new fixup entry (NEW_FIXUP_ENTRY, 0Dh paragraphs), pending
; at +1Eh.
FIXUP_NEW_BLOCK:	mov	ax, dx
	mov	dx, 0Dh
	call	NEW_FIXUP_ENTRY
	retf

; NEW_FIXUP_ENTRY: see the comment at NEW_DATA_ENTRY, above.
NEW_FIXUP_ENTRY:	push	es
	push	bp
	push	ax
	push	cx
	call	OBJ_ALLOC
	pop	cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_FIXUPS
	mov	byte ptr es:[bp+SENT_PARAS], dl
	mov	dx, di
	mov	di, bp
	add	di, 8
	mov	ax, 0Ah
	stosw
	mov	al, cl
	stosb
	mov	ax, bx
	stosw
	pop	ax
	stosw
	mov	ax, si
	stosw
	mov	ax, dx
	stosw
	sub	di, bp
	mov	word ptr es:[bp+SENT_USED], di
	push	cs
	call	near ptr ADDRESS_HANDLE
	pop	bp
	pop	es
	mov	word ptr es:[bp+DLIST_FIXUPS], ax
	ret

; GROUP_ADD_SEGMENT: the segment item CX linked in at the head of the group item AX's list of
; segments (OGRP_SEGMENTS).
GROUP_ADD_SEGMENT:	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+OGRP_SEGMENTS]
	mov	word ptr es:[bp+OGRP_SEGMENTS], cx
	push	ax
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	pop	ax
	mov	word ptr es:[bp+OSEG_GROUP_NEXT], ax
	retf

; FREE_OBJ_ITEM, FREE_OBJ_CHILDREN, OBJ_FREE_ALL: free an object item (with its data), an item's
; sub-items (DLIST_FIRST), or the whole list.
OBJ_FREE_ALL:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
@@1:	jcxz	@@2
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	word ptr es:[bp+OBJ_NEXT]
	call	FREE_OBJ_ITEM
	pop	cx
	jmp	@@1
@@2:	mov	ax, word ptr ds:[OBJ_POOL_SEG]
	mov	dx, word ptr ds:[OBJ_POOL_LEFT]
	and	dx, dx
	je	@@3
	mov	word ptr ds:[OBJ_POOL_LEFT], 0
	push	cs
	call	near ptr FREE_BLOCK
@@3:	retf

; FAR_FREE_OBJ_CHILDREN, FAR_OBJ_FILE_DONE: far entries.
FAR_FREE_OBJ_CHILDREN:	push	cs
	call	near ptr HANDLE_ADDRESS
	call	FREE_OBJ_CHILDREN
	retf

; OBJ_NEXT_PASS: before another pass, forget the open debug blocks (DEBUG_ENTRY_BLOCK,
; LINE_STREAM_BLOCK and LINE_SEGMENT cleared). Keep only the object items for segments, groups,
; externals, communals, dependencies, and pointer and array types (kinds OBJK_SEGMENT, OBJK_GROUP,
; OBJK_EXTERN, OBJK_COMM, OBJK_DEPENDENCY, 1Bh-1Fh); the segments have their data streams freed
; (FREE_OBJ_CHILDREN) and their search position (OSEG_SEARCH) cleared. Every other item is unlinked
; and freed. Far.
OBJ_NEXT_PASS:	xor	ax, ax
	mov	word ptr ds:[DEBUG_ENTRY_BLOCK], ax
	mov	word ptr ds:[LINE_STREAM_BLOCK], ax
	mov	word ptr ds:[LINE_SEGMENT], ax
	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
@@1:	jcxz	@@6
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	al, byte ptr es:[bp+OBJ_KIND]
	cmp	al, OBJK_SEGMENT
	je	@@8
	cmp	al, OBJK_GROUP
	je	@@7
	cmp	al, OBJK_EXTERN
	je	@@7
	cmp	al, OBJK_COMM
	je	@@7
	cmp	al, OBJK_DEPENDENCY
	je	@@7
	cmp	al, OBJK_NEAR_PTR_TYPE
	je	@@7
	cmp	al, OBJK_FAR_PTR_TYPE
	je	@@7
	cmp	al, OBJK_NEAR32_PTR_TYPE
	je	@@7
	cmp	al, OBJK_FAR32_PTR_TYPE
	je	@@7
	cmp	al, OBJK_ARRAY_TYPE
	je	@@7
	push	word ptr es:[bp+OBJ_NEXT]
	push	bp
	push	es
	mov	dx, word ptr es:[bp+OBJ_PREV]
	mov	cx, word ptr es:[bp+OBJ_NEXT]
	jcxz	@@2
	push	ds
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+OBJ_PREV], dx
	pop	ds
	jmp	short @@3
@@2:	mov	word ptr ds:[OBJ_ITEM_TAIL], dx
@@3:	and	dx, dx
	je	@@4
	push	ds
	mov	ax, dx
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+OBJ_NEXT], cx
	pop	ds
	jmp	short @@5
@@4:	mov	word ptr ds:[OBJ_ITEM_HEAD], cx
@@5:	pop	es
	pop	bp
	call	FREE_OBJ_ITEM
	pop	cx
	jmp	@@1
@@6:	retf
@@7:	mov	cx, word ptr es:[bp+OBJ_NEXT]
	jmp	@@1
@@8:	call	FREE_OBJ_CHILDREN
	mov	word ptr es:[bp+OSEG_SEARCH], ax
	jmp	@@7

; OBJ_FREE_POOL: give the item pool's unused paragraphs ([OBJ_POOL_SEG], [OBJ_POOL_LEFT]) back to
; the heap. CF is clear when some were freed and set when there were none. Far.
OBJ_FREE_POOL:	mov	dx, word ptr ds:[OBJ_POOL_LEFT]
	and	dx, dx
	je	@@1
	mov	word ptr ds:[OBJ_POOL_LEFT], 0
	mov	ax, word ptr ds:[OBJ_POOL_SEG]
	push	cs
	call	near ptr FREE_BLOCK
	clc
	retf
@@1:	stc
	retf

; WRITE_OBJECT_MODULE: write the object file from the item list: each kind's records in OMF's
; order, through FOR_EACH_OF_KIND and the OBJ_WRITE_... routines.
WRITE_OBJECT_MODULE:	xor	ax, ax
	mov	word ptr ds:[SORTED_SEGMENT_HEAD], ax
	mov	word ptr ds:[SORTED_SEGMENT_TAIL], ax
	mov	word ptr ds:[THEADR_TEXT_PTR], si
	call	OBJ_FILE_INIT
	test	word ptr ds:[OPTION_FLAGS], OPTF_ALPHABETIC
	je	@@1
	call	ORDER_SEGMENTS
@@1:	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0
	mov	al, OBJK_MODULE
	mov	bx, offset OBJ_WRITE_MODULE
	call	FOR_EACH_OF_KIND
	cmp	byte ptr ds:[KIND_ITEM_WRITTEN], 0
	jne	@@2
	mov	si, word ptr ds:[THEADR_TEXT_PTR]
	call	WRITE_THEADR_TEXT
@@2:	cmp	byte ptr ds:[QDEBUG_MODULE_SET], 0
	jne	@@3
	mov	al, OBJK_DEPENDENCY
	mov	bx, offset OBJ_WRITE_DEPENDENCY
	call	FOR_EACH_OF_KIND
@@3:	xor	ax, ax
	xor	cl, cl
	call	WRITE_DEPENDENCY
	call	WRITE_EMPTY_LNAMES
	call	WRITE_DEBUG_VERSION
	mov	al, OBJK_DOSSEG
	mov	bx, offset WRITE_DOSSEG
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_INCLUDELIB
	mov	bx, offset OBJ_WRITE_INCLUDELIB
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_SEGMENT
	mov	bx, offset OBJ_WRITE_SEGMENT
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_GROUP
	mov	bx, offset OBJ_WRITE_GROUP
	call	FOR_EACH_OF_KIND
	call	END_EXTDEF
	mov	al, OBJK_EXTERN
	mov	bx, offset OBJ_WRITE_EXTERN
	call	FOR_EACH_OF_KIND
	call	FLUSH_PENDING_RECORD
	call	CLEAR_BEFORE_COMDEF
	mov	al, OBJK_SEGMENT
	mov	bx, offset OBJ_WRITE_VIRTUAL_SEGMENT
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_COMM
	mov	bx, offset OBJ_WRITE_COMM
	call	FOR_EACH_OF_KIND
	call	FLUSH_PENDING_RECORD
	mov	al, OBJK_PUBLIC
	mov	bx, offset OBJ_WRITE_PUBDEF
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_PUBLIC_REF
	mov	bx, offset OBJ_WRITE_LPUBDEF
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_PUBLICDLL
	mov	bx, offset OBJ_WRITE_PUBLICDLL
	call	FOR_EACH_OF_KIND
	cmp	byte ptr ds:[QDEBUG_MODULE_SET], 0
	jne	@@4
	call	WRITE_PASS_SEPARATOR
@@4:	call	OBJ_WRITE_DEBUG
	call	WRITE_DEBUG_STREAMS
	call	OBJ_WRITE_LINE_NUMBERS
	mov	al, OBJK_STACK_SYMBOL
	mov	bx, offset OBJ_WRITE_STACK_SYMBOL
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_TYPE_NAME
	mov	bx, offset OBJ_WRITE_TYPE_NAME
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_STATIC_SYMBOL
	mov	bx, offset OBJ_WRITE_STATIC_SYMBOL
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_SEGMENT
	mov	bx, offset OBJ_WRITE_SEGMENT_DATA
	call	FOR_EACH_OF_KIND
	mov	al, OBJK_MODEND
	mov	bx, offset OBJ_WRITE_MODEND
	call	FOR_EACH_OF_KIND
	call	OBJ_FILE_CLOSE
	retf

; FAR_OBJ_FILE_DONE: see the comment at FAR_FREE_OBJ_CHILDREN, above.
FAR_OBJ_FILE_DONE:	call	OBJ_FILE_DONE
	retf

; SEGMENT_NEW_ENTRY: a new entry at the end of the segment ES:BP's data stream (DLIST_FIRST,
; DLIST_LAST).
SEGMENT_NEW_ENTRY:	push	cx
	push	dx
	mov	dx, 2
	call	OBJ_ALLOC
	pop	dx
	push	si
	mov	cx, es
	mov	ds, cx
	mov	si, bp
	mov	cx, word ptr [si+DLIST_LAST]
	jcxz	@@1
	push	ax
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	pop	ax
	mov	word ptr es:[bp+OBJ_NEXT], ax
	jmp	short @@2
@@1:	mov	word ptr [si+DLIST_FIRST], ax
@@2:	mov	word ptr [si+DLIST_LAST], ax
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	word ptr es:[bp+OBJ_PREV], cx
	xor	cx, cx
	mov	word ptr es:[bp+OBJ_NEXT], cx
	mov	word ptr es:[bp+DLIST_PENDING], cx
	mov	word ptr es:[bp+DLIST_FIXUPS], cx
	mov	cx, ss
	mov	ds, cx
	pop	si
	pop	cx
	ret

; NEW_OBJ_ITEM: a new item (2 paragraphs from OBJ_ALLOC) at the end of the object module's list
; ([OBJ_ITEM_HEAD], OBJ_ITEM_TAIL). AX is the handle of its name (OBJ_NAME) and CL its length; +1Ch
; and +1Eh are cleared. ES:BP = the item; the caller sets its kind (+4). The kinds, and the records
; WRITE_OBJECT_MODULE writes for them: OBJK_SEGMENT (SEGDEF), OBJK_DEPENDENCY (COMENT E9h),
; OBJK_MODULE (THEADR), OBJK_GROUP (GRPDEF), OBJK_EXTERN (EXTDEF), OBJK_DOSSEG (COMENT 9Eh),
; OBJK_INCLUDELIB (COMENT 9Fh).
NEW_OBJ_ITEM:	push	ax
	push	cx
	push	dx
	mov	dx, 2
	call	OBJ_ALLOC
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	cx, word ptr ds:[OBJ_ITEM_TAIL]
	push	cs
	call	near ptr ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr ds:[OBJ_ITEM_TAIL], dx
	mov	word ptr es:[bp+OBJ_PREV], cx
	mov	word ptr es:[bp+OBJ_NEXT], 0
	jcxz	@@1
	push	ds
	push	bp
	push	es
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+OBJ_NEXT], dx
	pop	es
	pop	bp
	pop	ds
	jmp	short @@2
@@1:	mov	word ptr ds:[OBJ_ITEM_HEAD], dx
@@2:	pop	dx
	xor	ax, ax
	mov	word ptr es:[bp+1Ch], ax
	mov	word ptr es:[bp+1Eh], ax
	pop	cx
	pop	ax
	mov	word ptr es:[bp+OBJ_NAME], ax
	mov	byte ptr es:[bp+OBJ_NAME_LENGTH], cl
	ret

; FREE_OBJ_CHILDREN: free the object item ES:BP's sub-items (the stream at DLIST_FIRST, each with
; FREE_OBJ_ITEM), and clear its stream ends (DLIST_FIRST, DLIST_LAST), its size (DLIST_SIZE) and its
; pending entries (DLIST_PENDING, DLIST_FIXUPS). Returns AX = 0, which OBJ_NEXT_PASS stores as
; OSEG_SEARCH.
FREE_OBJ_CHILDREN:	mov	cx, word ptr es:[bp+DLIST_FIRST]
	push	es
	push	bp
@@1:	jcxz	@@2
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	word ptr es:[bp+OBJ_NEXT]
	call	FREE_OBJ_ITEM
	pop	cx
	jmp	@@1
@@2:	pop	bp
	pop	es
	xor	ax, ax
	mov	word ptr es:[bp+DLIST_FIRST], ax
	mov	word ptr es:[bp+DLIST_LAST], ax
	mov	word ptr es:[bp+DLIST_SIZE], ax
	mov	word ptr es:[bp+DLIST_SIZE_HIGH], ax
	mov	word ptr es:[bp+DLIST_FIXUPS], ax
	mov	word ptr es:[bp+DLIST_PENDING], ax
	ret

; FREE_OBJ_ITEM: see the comment at OBJ_FREE_ALL, above.
FREE_OBJ_ITEM:	mov	al, byte ptr es:[bp+OBJ_KIND]
	cmp	al, OBJK_BYTES
	jb	@@3
	cmp	al, OBJK_DEPENDENCY
	jb	@@2
@@1:	push	cs
	call	near ptr ADDRESS_HANDLE
	mov	dx, 2
	push	cs
	call	near ptr FREE_BLOCK
	ret
@@2:	push	cs
	call	near ptr ADDRESS_HANDLE
	mov	dl, byte ptr es:[bp+SENT_PARAS]
	xor	dh, dh
	push	cs
	call	near ptr FREE_BLOCK
	ret
@@3:	mov	cx, word ptr es:[bp+DLIST_FIRST]
@@4:	jcxz	@@1
	push	es
	push	bp
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	word ptr es:[bp+OBJ_NEXT]
	call	FREE_OBJ_ITEM
	pop	cx
	pop	bp
	pop	es
	jmp	@@4

; OBJ_ALLOC: DX paragraphs for an object item, from the item pool ([OBJ_POOL_SEG], [OBJ_POOL_LEFT]
; left).
OBJ_ALLOC:	cmp	word ptr ds:[OBJ_POOL_LEFT], dx
	jae	@@2
	push	dx
	mov	dx, word ptr ds:[OBJ_POOL_LEFT]
	and	dx, dx
	je	@@1
	mov	ax, word ptr ds:[OBJ_POOL_SEG]
	push	cs
	call	near ptr FREE_BLOCK
	mov	word ptr ds:[OBJ_POOL_LEFT], 0
@@1:	pop	dx
	mov	ax, dx
	mov	cx, 100h
	push	cs
	call	near ptr ALLOC_BLOCK
	mov	word ptr ds:[OBJ_POOL_LEFT], cx
	mov	word ptr ds:[OBJ_POOL_SEG], ax
@@2:	mov	ax, word ptr ds:[OBJ_POOL_SEG]
	add	word ptr ds:[OBJ_POOL_SEG], dx
	sub	word ptr ds:[OBJ_POOL_LEFT], dx
	ret

; SEGMENT_FLUSH_FIXUPS: put the data list ES:BP's pending fixup block (DLIST_FIXUPS) into its stream
; just before the entry at the end-of-pass replay's search position (DLIST_SEARCH); the block
; becomes the list head (DLIST_FIRST) when that entry is first. The block is then shrunk to its
; contents (OBJ_SHRINK). Nothing is done when no block is pending.
SEGMENT_FLUSH_FIXUPS:	xor	ax, ax
	xchg	word ptr es:[bp+DLIST_FIXUPS], ax
	or	ax, ax
	je	@@3
	push	si
	push	cx
	mov	cx, es
	mov	ds, cx
	mov	si, bp
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	cx, word ptr [si+DLIST_SEARCH]
	mov	word ptr es:[bp+OBJ_NEXT], cx
	push	ax
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	pop	ax
	mov	cx, word ptr es:[bp+OBJ_PREV]
	mov	word ptr es:[bp+OBJ_PREV], ax
	jcxz	@@1
	push	ax
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	pop	ax
	mov	word ptr es:[bp+OBJ_NEXT], ax
	jmp	short @@2
@@1:	mov	word ptr [si+DLIST_FIRST], ax
@@2:	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	word ptr es:[bp+OBJ_PREV], cx
	jmp	short OBJ_SHRINK
@@3:	ret

; SEGMENT_FLUSH_PENDING, SEGMENT_FLUSH_LIST: the segment ES:BP's pending entries (DLIST_FIXUPS, then
; DLIST_PENDING; or the one whose field is DI) moved to the end of its data stream.
SEGMENT_FLUSH_PENDING:	mov	di, DLIST_FIXUPS
	call	SEGMENT_FLUSH_LIST
	mov	di, DLIST_PENDING
SEGMENT_FLUSH_LIST:	xor	ax, ax
	xchg	word ptr es:[bp+di], ax
	or	ax, ax
	je	OBJ_SHRINK_RET
	push	si
	push	cx
	mov	cx, es
	mov	ds, cx
	mov	si, bp
	mov	cx, word ptr [si+DLIST_LAST]
	jcxz	@@1
	push	ax
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	pop	ax
	mov	word ptr es:[bp+OBJ_NEXT], ax
	jmp	short @@2
@@1:	mov	word ptr [si+DLIST_FIRST], ax
@@2:	mov	word ptr [si+DLIST_LAST], ax
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	word ptr es:[bp+OBJ_PREV], cx
	mov	word ptr es:[bp+OBJ_NEXT], 0
; OBJ_SHRINK: the entry ES:BP now linked into the stream: its block cut to its used length
; (+6 in paragraphs, the new size kept in +5), the rest freed (FREE_BLOCK); ES:BP the segment again.
OBJ_SHRINK:	mov	ax, word ptr es:[bp+SENT_USED]
	add	ax, 0Fh
	mov	cl, 4
	shr	ax, cl
	push	dx
	mov	dx, ax
	xchg	byte ptr es:[bp+SENT_PARAS], dl
	push	ax
	push	cs
	call	near ptr ADDRESS_HANDLE
	mov	cx, ax
	mov	ax, ds
	mov	es, ax
	mov	bp, si
	mov	ax, ss
	mov	ds, ax
	pop	ax
	sub	dx, ax
	je	@@1
	add	ax, cx
	push	cs
	call	near ptr FREE_BLOCK
@@1:	pop	dx
	pop	cx
	pop	si
; OBJ_SHRINK_RET: return: the end of OBJ_SHRINK. SEGMENT_FLUSH_LIST also jumps here when there is
; no entry at ES:BP+DI (the word there is 0).
OBJ_SHRINK_RET:	ret

; FOR_EACH_OF_KIND_COPY: FOR_EACH_OF_KIND again (another copy in this module).
FOR_EACH_OF_KIND_COPY:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
@@1:	jcxz	@@3
	push	ax
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	pop	ax
	push	word ptr es:[bp+OBJ_NEXT]
	cmp	byte ptr es:[bp+OBJ_KIND], al
	jne	@@2
	push	ax
	push	bx
	call	bx
	pop	bx
	pop	ax
@@2:	pop	cx
	jmp	@@1
@@3:	ret
; OBJ_WRITE_DEPENDENCY: a dependency item's record (COMENT E9h): its name, file time and date,
; through WRITE_DEPENDENCY.
OBJ_WRITE_DEPENDENCY	label	near
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bx, word ptr es:[bp+ODEP_TIME]
	mov	dx, word ptr es:[bp+ODEP_DATE]
	mov	word ptr es:[bp+OBJ_INDEX], 0
	jmp	WRITE_DEPENDENCY
; OBJ_WRITE_INCLUDELIB: an INCLUDELIB item's record (COMENT 9Fh), through WRITE_INCLUDELIB.
OBJ_WRITE_INCLUDELIB	label	near
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	jmp	WRITE_INCLUDELIB

; OBJ_WRITE_LINE_NUMBERS, OBJ_WRITE_LINE_DELTAS: the line-number records. OBJ_WRITE_LINE_NUMBERS
; walks the line stream blocks (object items of kind OBJK_LINES, made by STREAM_NOTE_LINE) with
; OBJ_WRITE_LINE_DELTAS. When there were none and /zi (OPTF_SYMBOLS) is on, it writes instead the
; source file record (WRITE_SOURCE_FILE) of the first dependency item (kind OBJK_DEPENDENCY),
; keeping its index in OBJ_INDEX. OBJ_WRITE_LINE_DELTAS reads one block ES:BP. A nonzero byte is a
; step: its high nibble is added to the line and its low nibble to the offset. A 0 byte starts a
; full entry (source file item, segment, group, offset as two words, line); a change of file first
; writes that file's source file record (WRITE_SOURCE_FILE, its index kept in the item's OBJ_INDEX).
; Each line is written by WRITE_LINE_ENTRY.
OBJ_WRITE_LINE_NUMBERS:	mov	word ptr ds:[LINE_SOURCE_FILE], 0
	call	CLEAR_PENDING_RECORD
	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0
	mov	bx, offset OBJ_WRITE_LINE_DELTAS
	mov	al, OBJK_LINES
	call	FOR_EACH_OF_KIND
	call	FLUSH_PENDING_RECORD
	cmp	byte ptr ds:[KIND_ITEM_WRITTEN], 0
	je	@@1
	ret
@@1:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	je	@@4
	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
@@2:	jcxz	@@4
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_DEPENDENCY
	je	@@3
	mov	cx, word ptr es:[bp+OBJ_NEXT]
	jmp	@@2
@@3:	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bx, word ptr es:[bp+ODEP_TIME]
	mov	dx, word ptr es:[bp+ODEP_DATE]
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	call	WRITE_SOURCE_FILE
	pop	bp
	pop	es
	mov	word ptr es:[bp+OBJ_INDEX], ax
@@4:	ret
OBJ_WRITE_LINE_DELTAS	label	near
	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0FFh
	mov	si, bp
	add	si, 8
	mov	cx, word ptr es:[bp+SENT_USED]
	add	cx, bp
	cmp	cx, si
	je	@@6
@@5:	push	cx
	mov	al, byte ptr es:[si]
	inc	si
	and	al, al
	je	@@7
	mov	bl, al
	and	ax, 0Fh
	add	word ptr ds:[LINE_OFFSET], ax
	adc	word ptr ds:[LINE_OFFSET+2], 0
	mov	cl, 4
	shr	bl, cl
	and	bx, 0Fh
	add	word ptr ds:[LINE_NUMBER], bx
	jmp	short @@9
@@6:	ret
@@7:	mov	ax, word ptr es:[si]
	cmp	ax, word ptr ds:[LINE_SOURCE_FILE]
	je	@@8
	mov	word ptr ds:[LINE_SOURCE_FILE], ax
	push	es
	push	bp
	push	si
	call	FLUSH_PENDING_RECORD
	mov	ax, word ptr ds:[LINE_SOURCE_FILE]
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bx, word ptr es:[bp+ODEP_TIME]
	mov	dx, word ptr es:[bp+ODEP_DATE]
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	call	WRITE_SOURCE_FILE
	pop	bp
	pop	es
	mov	word ptr es:[bp+OBJ_INDEX], ax
	call	CLEAR_PENDING_RECORD
	pop	si
	pop	bp
	pop	es
@@8:	mov	ax, word ptr es:[si+LNE_SEGMENT]
	mov	word ptr ds:[LINE_SEGMENT], ax
	mov	ax, word ptr es:[si+LNE_GROUP]
	mov	word ptr ds:[LINE_GROUP], ax
	mov	ax, word ptr es:[si+LNE_OFFSET]
	mov	word ptr ds:[LINE_OFFSET], ax
	mov	ax, word ptr es:[si+LNE_OFFSET_HIGH]
	mov	word ptr ds:[LINE_OFFSET+2], ax
	mov	ax, word ptr es:[si+LNE_LINE]
	mov	word ptr ds:[LINE_NUMBER], ax
	add	si, 0Ch
@@9:	call	WRITE_LINE_ENTRY
	pop	cx
	cmp	si, cx
	je	@@10
	jmp	@@5
@@10:	ret

; WRITE_DEBUG_STREAMS: the debug entry stream (object items of kind OBJK_DEBUG_STREAM): ?DEBUG C
; records and ?DEBUG L lines, scopes (PROC/ENDP and ?DEBUG B/E), and local symbol records for
; labels, frame items and structure names; each entry written by its handler in the table
; DEBUG_STREAM_HANDLERS.
WRITE_DEBUG_STREAMS:	call	CLEAR_PENDING_RECORD
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0
	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
@@1:	jcxz	@@3
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_DEBUG_STREAM
	je	@@4
@@2:	mov	cx, word ptr es:[bp+OBJ_NEXT]
	jmp	@@1
@@3:	jmp	END_LINE_RECORD
@@4:	mov	si, bp
	add	si, 8
@@5:	mov	cx, word ptr es:[bp+SENT_USED]
	add	cx, bp
	cmp	si, cx
	je	@@2
	mov	bl, byte ptr es:[si]
	xor	bh, bh
	shl	bx, 1
	call	word ptr [bx+DEBUG_STREAM_HANDLERS]	; (*1)
	jmp	@@5

; STREAM_COMMENT, STREAM_COMMENT_END: entries 0 and 1: a ?DEBUG C record's bytes (given in hex
; text) added to the pending record; the record ended.
STREAM_COMMENT:	call	END_LINES
	mov	ax, word ptr es:[si+DQC_TEXT]
	mov	cl, byte ptr es:[si+DQC_LENGTH]
	add	si, 4
	push	si
	push	es
	push	bp
	call	WRITE_HEX_BYTES
	pop	bp
	pop	es
	pop	si
	ret
STREAM_COMMENT_END:	push	si
	push	es
	push	bp
	call	FLUSH_PENDING_RECORD
	pop	bp
	pop	es
	pop	si
	add	si, 1
	jmp	CLEAR_PENDING_RECORD

; STREAM_BEGIN_SCOPE, STREAM_END_SCOPE: entries 4 and 5 (made by DEBUG_ENTRY_BEGIN_SCOPE and
; DEBUG_ENTRY_END_SCOPE). STREAM_BEGIN_SCOPE first looks ahead, across later kind OBJK_DEBUG_STREAM
; blocks. When nothing but nested begin and end pairs comes before its matching end, the scope is
; empty and is skipped whole, with ES:SI left past its end entry and nothing written. Otherwise it
; writes the scope-begin record (WRITE_BEGIN_SCOPE: AX the index (OBJ_INDEX) of the entry's data
; list, BX:DX the offset). STREAM_END_SCOPE writes the scope-end record (WRITE_END_SCOPE_AT, offset
; BX:DX). Each, when it writes its record, first ends the pending record (END_LINE_RECORD) and
; afterwards leaves no line record open (LINES_RECORD_OPEN 0).
STREAM_BEGIN_SCOPE:	push	es
	push	bp
	push	si
	xor	cx, cx
@@6:	mov	al, byte ptr es:[si]
	cmp	al, 4
	je	@@8
	cmp	al, 5
	je	@@9
@@7:	pop	si
	pop	bp
	pop	es
	call	END_LINE_RECORD
	mov	ax, word ptr es:[si+DSCOPE_LIST]
	mov	bx, word ptr es:[si+DSCOPE_OFFSET]
	mov	dx, word ptr es:[si+DSCOPE_OFFSET_HIGH]
	add	si, 7
	push	es
	push	bp
	push	si
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+OBJ_INDEX]
	call	WRITE_BEGIN_SCOPE
	pop	si
	pop	bp
	pop	es
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0
	jmp	CLEAR_PENDING_RECORD
@@8:	add	si, 7
	inc	cx
	jmp	short @@10
@@9:	add	si, 5
	dec	cx
	jne	@@10
	pop	ax
	pop	ax
	pop	ax
	ret
@@10:	mov	ax, word ptr es:[bp+SENT_USED]
	add	ax, bp
	cmp	si, ax
	jne	@@6
@@11:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	and	ax, ax
	je	@@7
	push	cs
	call	near ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_DEBUG_STREAM
	jne	@@11
	mov	si, bp
	add	si, 8
	jmp	@@6
STREAM_END_SCOPE:	call	END_LINE_RECORD
	mov	bx, word ptr es:[si+DSEND_OFFSET]
	mov	dx, word ptr es:[si+DSEND_OFFSET_HIGH]
	add	si, 5
	push	es
	push	bp
	push	si
	call	WRITE_END_SCOPE_AT
	pop	si
	pop	bp
	pop	es
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0
	jmp	CLEAR_PENDING_RECORD

; STREAM_STATIC_SYMBOL, STREAM_STACK_SYMBOL, STREAM_TYPE_NAME: entries 6, 7 and 8: local symbols
; records.
STREAM_STATIC_SYMBOL:	call	END_LINE_RECORD
	xor	di, di
	mov	cx, word ptr es:[si+DLOC_GROUP]
	cmp	cx, word ptr es:[si+DLOC_SEGMENT]
	je	@@12
	push	es
	push	bp
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
	pop	bp
	pop	es
@@12:	push	es
	push	bp
	push	si
	mov	bx, word ptr es:[si+DLOC_OFFSET]
	mov	dx, word ptr es:[si+DLOC_OFFSET_HIGH]
	mov	bp, word ptr es:[si+DLOC_TYPE]
	mov	ax, word ptr es:[si+DLOC_NAME]
	mov	cl, byte ptr es:[si+DLOC_NAME_LENGTH]
	mov	ch, byte ptr es:[si+DLOC_NAME_LENGTH+1]
	push	ax
	push	bp
	mov	ax, word ptr es:[si+DLOC_SEGMENT]
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	pop	bp
	pop	ax
	call	WRITE_STATIC_SYMBOL
	pop	si
	pop	bp
	pop	es
	add	si, 0Fh
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0
	jmp	CLEAR_PENDING_RECORD
STREAM_STACK_SYMBOL:	call	END_LINE_RECORD
	push	es
	push	bp
	mov	bx, word ptr es:[si+DSYM_OFFSET]
	mov	dx, word ptr es:[si+DSYM_OFFSET_HIGH]
	mov	bp, word ptr es:[si+DSYM_TYPE]
	mov	ax, word ptr es:[si+DSYM_NAME]
	mov	cl, byte ptr es:[si+DSYM_NAME_LENGTH]
	add	si, 0Ah
	push	si
	call	WRITE_STACK_SYMBOL
	pop	si
	pop	bp
	pop	es
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0
	jmp	CLEAR_PENDING_RECORD
STREAM_TYPE_NAME:	call	END_LINE_RECORD
	push	es
	push	bp
	mov	bp, word ptr es:[si+DSYM_TYPE]
	mov	ax, word ptr es:[si+DSYM_NAME]
	mov	cl, byte ptr es:[si+DSYM_NAME_LENGTH]
	add	si, 6
	push	si
	call	WRITE_TYPE_NAME
	pop	si
	pop	bp
	pop	es
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0
	jmp	CLEAR_PENDING_RECORD

; STREAM_LINE, STREAM_LINE_STEP: entries 2 and 3: a line number and its offset (with the group and
; segment), or a step to the next (line and offset increments, a byte each), written as a line
; entry.
STREAM_LINE:	call	START_LINES
	mov	ax, word ptr es:[si+DLINE_GROUP]
	mov	word ptr ds:[LINE_GROUP], ax
	mov	ax, word ptr es:[si+DLINE_SEGMENT]
	mov	word ptr ds:[LINE_SEGMENT], ax
	mov	ax, word ptr es:[si+DLINE_LINE]
	mov	word ptr ds:[LINE_NUMBER], ax
	mov	ax, word ptr es:[si+DLINE_OFFSET]
	mov	word ptr ds:[LINE_OFFSET], ax
	mov	ax, word ptr es:[si+DLINE_OFFSET_HIGH]
	mov	word ptr ds:[LINE_OFFSET+2], ax
	add	si, 0Bh
	jmp	short WRITE_LINE_ENTRY
STREAM_LINE_STEP:	call	START_LINES
	mov	al, byte ptr es:[si+DSTEP_LINE]
	xor	ah, ah
	add	word ptr ds:[LINE_NUMBER], ax
	mov	al, byte ptr es:[si+DSTEP_OFFSET]
	add	word ptr ds:[LINE_OFFSET], ax
	adc	word ptr ds:[LINE_OFFSET+2], 0
	add	si, 3
	jmp	short WRITE_LINE_ENTRY

; END_LINE_RECORD, END_LINES, START_LINES: the pending record flushed before another kind of
; record; or ended if it holds line numbers ([LINES_RECORD_OPEN]); or a line-number record begun.
END_LINE_RECORD:	push	si
	push	es
	push	bp
	cmp	byte ptr ds:[LINES_RECORD_OPEN], 0
	je	@@1
	call	FLUSH_PENDING_RECORD
	jmp	short @@2
@@1:	call	FLUSH_PENDING_RECORD
@@2:	pop	bp
	pop	es
	pop	si
	ret
END_LINES:	cmp	byte ptr ds:[LINES_RECORD_OPEN], 0
	je	@@1
	push	si
	push	es
	push	bp
	call	FLUSH_PENDING_RECORD
	pop	bp
	pop	es
	pop	si
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0
	jmp	CLEAR_PENDING_RECORD
@@1:	ret
START_LINES:	cmp	byte ptr ds:[LINES_RECORD_OPEN], 0
	jne	@@1
	push	si
	push	es
	push	bp
	call	FLUSH_PENDING_RECORD
	pop	bp
	pop	es
	pop	si
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0FFh
	jmp	CLEAR_PENDING_RECORD
@@1:	ret

; WRITE_LINE_ENTRY: the current line ([LINE_OFFSET] offset, [LINE_NUMBER] line) in the line-number
; record of segment [LINE_SEGMENT] (group [LINE_GROUP]).
WRITE_LINE_ENTRY:	push	es
	push	bp
	push	si
	mov	bx, word ptr ds:[LINE_OFFSET]
	mov	dx, word ptr ds:[LINE_OFFSET+2]
	mov	ax, word ptr ds:[LINE_NUMBER]
	mov	si, word ptr ds:[LINE_SEGMENT]
	mov	di, word ptr ds:[LINE_GROUP]
	cmp	si, di
	push	ax
	je	@@1
	mov	ax, di
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
	jmp	short @@2
@@1:	xor	di, di
@@2:	mov	ax, si
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	pop	ax
	call	WRITE_LINNUM_ENTRY
	pop	si
	pop	bp
	pop	es
	ret

; OBJ_WRITE_DEBUG: with debug information (/zi), first the compile-parameters record
; (WRITE_PREDEFINED_TYPES). Then, in list order, the type records of the type items: array types
; (1Fh, WRITE_ARRAY_TYPE), pointer types (1Bh-1Eh: WRITE_NEAR_PTR_TYPE, WRITE_FAR_PTR_TYPE,
; WRITE_NEAR32_PTR_TYPE, WRITE_FAR32_PTR_TYPE), structure or record types (19h,
; WRITE_STRUCTURE_TYPE) and union types (1Ah, WRITE_UNION_TYPE). A structure, record or union type
; is written after its member records: the record fields (18h, WRITE_RECORD_FIELD) and structure
; members (17h, WRITE_STRUC_MEMBER) that come before it in the list since the previous one, ended by
; END_STRUC_MEMBERS. LINE_NUMBER is borrowed as the cursor of that member walk.
OBJ_WRITE_DEBUG:	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	je	@@1
	call	WRITE_PREDEFINED_TYPES
@@1:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
	mov	word ptr ds:[LINE_NUMBER], cx
@@2:	jcxz	@@4
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	al, byte ptr es:[bp+OBJ_KIND]
	push	es
	push	bp
	cmp	al, OBJK_ARRAY_TYPE
	je	@@5
	cmp	al, OBJK_NEAR_PTR_TYPE
	je	@@6
	cmp	al, OBJK_FAR_PTR_TYPE
	je	@@7
	cmp	al, OBJK_NEAR32_PTR_TYPE
	je	@@8
	cmp	al, OBJK_FAR32_PTR_TYPE
	je	@@9
	cmp	al, OBJK_STRUC_TYPE
	je	@@11
	cmp	al, OBJK_UNION_TYPE
	je	@@12
@@3:	pop	bp
	pop	es
	mov	cx, word ptr es:[bp+OBJ_NEXT]
	jmp	@@2
@@4:	ret
@@5:	mov	bx, word ptr es:[bp+OTYPE_BASE]
	mov	ax, word ptr es:[bp+OTYPE_SIZE]
	mov	dx, word ptr es:[bp+OTYPE_SIZE_HIGH]
	mov	bp, word ptr es:[bp+OTYPE_INDEX]
	call	WRITE_ARRAY_TYPE
	jmp	@@3
@@6:	mov	si, offset WRITE_NEAR_PTR_TYPE
	jmp	short @@10
@@7:	mov	si, offset WRITE_FAR_PTR_TYPE
	jmp	short @@10
@@8:	mov	si, offset WRITE_NEAR32_PTR_TYPE
	jmp	short @@10
@@9:	mov	si, offset WRITE_FAR32_PTR_TYPE
@@10:	mov	bx, word ptr es:[bp+OTYPE_BASE]
	mov	bp, word ptr es:[bp+OTYPE_INDEX]
	call	si
	jmp	@@3
@@11:	mov	si, offset WRITE_STRUCTURE_TYPE
	jmp	short @@13
@@12:	mov	si, offset WRITE_UNION_TYPE
@@13:	push	si
	call	CLEAR_PENDING_RECORD
	push	cs
	call	near ptr ADDRESS_HANDLE
@@14:	mov	cx, word ptr ds:[LINE_NUMBER]
	push	ax
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	pop	ax
	mov	dx, word ptr es:[bp+OBJ_NEXT]
	mov	word ptr ds:[LINE_NUMBER], dx
	cmp	ax, cx
	je	@@16
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_RECORD_FIELD
	jne	@@15
	push	ax
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bl, byte ptr es:[bp+OFLD_WIDTH]
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	call	WRITE_RECORD_FIELD
	pop	ax
	jmp	@@14
@@15:	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_STRUC_MEMBER
	jne	@@14
	push	ax
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bx, word ptr es:[bp+OMEM_OFFSET]
	mov	dx, word ptr es:[bp+OMEM_OFFSET_HIGH]
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	call	WRITE_STRUC_MEMBER
	pop	ax
	jmp	@@14
@@16:	push	ax
	call	END_STRUC_MEMBERS
	pop	ax
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bx, word ptr es:[bp+OSTR_SIZE]
	mov	dx, word ptr es:[bp+OSTR_SIZE_HIGH]
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	pop	si
	call	si
	jmp	@@3
; OBJ_WRITE_STATIC_SYMBOL: an item of kind OBJK_STATIC_SYMBOL written as Turbo Debugger's local
; symbol record (WRITE_STATIC_SYMBOL), with the indexes of the items at OLOC_SEGMENT and OLOC_GROUP.
OBJ_WRITE_STATIC_SYMBOL	label	near
	xor	di, di
	mov	cx, word ptr es:[bp+OLOC_GROUP]
	cmp	cx, word ptr es:[bp+OLOC_SEGMENT]
	je	@@17
	push	es
	push	bp
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
	pop	bp
	pop	es
@@17:	mov	bx, word ptr es:[bp+OLOC_OFFSET]
	mov	dx, word ptr es:[bp+OLOC_OFFSET_HIGH]
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OLOC_SEGMENT]
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	xor	ch, ch
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	jmp	WRITE_STATIC_SYMBOL
; OBJ_WRITE_STACK_SYMBOL, OBJ_WRITE_TYPE_NAME: object items of kinds OBJK_STACK_SYMBOL and
; OBJK_TYPE_NAME: Turbo Debugger's local symbol records.
OBJ_WRITE_STACK_SYMBOL	label	near
	mov	bx, word ptr es:[bp+OLOC_OFFSET]
	mov	dx, word ptr es:[bp+OLOC_OFFSET_HIGH]
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	jmp	WRITE_STACK_SYMBOL
OBJ_WRITE_TYPE_NAME	label	near
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	jmp	WRITE_TYPE_NAME

; ORDER_SEGMENTS: with /a (alphabetic segment order), the segment items sorted by name.
ORDER_SEGMENTS:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
	jcxz	@@6
@@1:	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_SEGMENT
	je	@@4
@@2:	mov	cx, word ptr es:[bp+OBJ_NEXT]
@@3:	jcxz	@@5
	jmp	@@1
@@4:	test	byte ptr es:[bp+OSEG_ATTR], SEGF_VIRTUAL
	jne	@@2
	call	@@19
	push	cs
	call	near ptr ADDRESS_HANDLE
	mov	dx, ax
	push	cx
	call	@@7
	pop	cx
	jmp	@@3
@@5:	mov	ax, word ptr ds:[SORTED_SEGMENT_HEAD]
	and	ax, ax
	je	@@6
	xchg	word ptr ds:[OBJ_ITEM_HEAD], ax
	push	ax
	mov	ax, word ptr ds:[SORTED_SEGMENT_TAIL]
	push	cs
	call	near ptr HANDLE_ADDRESS
	pop	ax
	mov	word ptr es:[bp+OBJ_NEXT], ax
	and	ax, ax
	je	@@6
	push	ax
	push	cs
	call	near ptr ADDRESS_HANDLE
	mov	cx, ax
	pop	ax
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	word ptr es:[bp+OBJ_PREV], cx
@@6:	ret
@@7:	mov	cx, word ptr ds:[SORTED_SEGMENT_HEAD]
@@8:	jcxz	@@9
	push	cx
	push	dx
	mov	ax, cx
	call	@@14
	pop	dx
	pop	cx
	jae	@@9
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	cx, word ptr es:[bp+OBJ_NEXT]
	jmp	@@8
@@9:	mov	ax, dx
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	bp
	push	es
	push	cs
	call	near ptr ADDRESS_HANDLE
	mov	dx, ax
	jcxz	@@10
	push	ds
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	ax, word ptr ds:[bp+OBJ_PREV]
	mov	word ptr ds:[bp+OBJ_PREV], dx
	pop	ds
	jmp	short @@11
@@10:	mov	ax, word ptr ds:[SORTED_SEGMENT_TAIL]
	mov	word ptr ds:[SORTED_SEGMENT_TAIL], dx
@@11:	and	ax, ax
	je	@@12
	push	ds
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+OBJ_NEXT], dx
	pop	ds
	jmp	short @@13
@@12:	mov	word ptr ds:[SORTED_SEGMENT_HEAD], dx
@@13:	pop	es
	pop	bp
	mov	word ptr es:[bp+OBJ_PREV], ax
	mov	word ptr es:[bp+OBJ_NEXT], cx
	ret
@@14:	push	cs
	call	near ptr HANDLE_ADDRESS
	call	@@18
	push	es
	mov	si, di
	mov	bx, cx
	mov	ax, dx
	push	cs
	call	near ptr HANDLE_ADDRESS
	call	@@18
	pop	ds
	cmp	cx, bx
	mov	bh, cl
	jb	@@15
	mov	cl, bl
@@15:	repe cmpsb
	je	@@17
@@16:	mov	ax, ss
	mov	ds, ax
	ret
@@17:	cmp	bl, bh
	jmp	@@16
@@18:	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	ch, 0
	push	cs
	call	near ptr SMALL_HANDLE_ADDRESS
	ret
@@19:	push	bp
	push	es
	mov	dx, word ptr es:[bp+OBJ_PREV]
	mov	cx, word ptr es:[bp+OBJ_NEXT]
	jcxz	@@20
	push	ds
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+OBJ_PREV], dx
	pop	ds
	jmp	short @@21
@@20:	mov	word ptr ds:[OBJ_ITEM_TAIL], dx
@@21:	and	dx, dx
	je	@@22
	push	ds
	mov	ax, dx
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+OBJ_NEXT], cx
	pop	ds
	jmp	short @@23
@@22:	mov	word ptr ds:[OBJ_ITEM_HEAD], cx
@@23:	pop	es
	pop	bp
	ret
; OBJ_WRITE_MODULE, OBJ_WRITE_DEPENDENCY, OBJ_WRITE_INCLUDELIB, OBJ_WRITE_GROUP, OBJ_WRITE_EXTERN,
; OBJ_WRITE_SEGMENT, OBJ_WRITE_VIRTUAL_SEGMENT: write an object item's records, called by
; WRITE_OBJECT_MODULE through FOR_EACH_OF_KIND. OBJ_WRITE_MODULE writes the module's THEADR
; (WRITE_THEADR) and sets KIND_ITEM_WRITTEN. OBJ_WRITE_SEGMENT writes, for a segment without
; OSEG_ATTR bit 1, its LNAMES and SEGDEF (WRITE_LNAMES_SEGDEF: name, frame, class, attributes,
; size), keeping its index in OBJ_INDEX. OBJ_WRITE_GROUP writes a group's GRPDEF with its segments'
; indexes, keeping its index in OBJ_INDEX. OBJ_WRITE_VIRTUAL_SEGMENT writes a segment with OSEG_ATTR
; bit 1 (placed in the segment OSEG_FRAME) as a COMDEF entry (WRITE_COMDEF with CH 2: the outer
; segment's index as the type, its size as the length), keeping its index ORed with 4000h in
; OBJ_INDEX.
OBJ_WRITE_MODULE	label	near
	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0FFh
	mov	dx, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	jmp	WRITE_THEADR
OBJ_WRITE_SEGMENT	label	near
	mov	dl, byte ptr es:[bp+OSEG_ATTR]
	test	dl, 2
	jne	@@24
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bx, word ptr es:[bp+OSEG_FRAME]
	mov	si, word ptr es:[bp+OSEG_CLASS]
	mov	dh, byte ptr es:[bp+OSEG_CLASS_LENGTH]
	mov	di, word ptr es:[bp+OSEG_SIZE]
	mov	bp, word ptr es:[bp+OSEG_SIZE_HIGH]
	call	WRITE_LNAMES_SEGDEF
	pop	bp
	pop	es
	mov	word ptr es:[bp+OBJ_INDEX], ax
@@24:	ret
OBJ_WRITE_GROUP	label	near
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	call	WRITE_GRPDEF
	pop	bp
	pop	es
	mov	word ptr es:[bp+OBJ_INDEX], ax
	mov	cx, word ptr es:[bp+OGRP_SEGMENTS]
@@25:	jcxz	@@26
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_INDEX]
	call	WRITE_GROUP_MEMBER
	pop	bp
	pop	es
	mov	cx, word ptr es:[bp+OSEG_GROUP_NEXT]
	jmp	@@25
@@26:	jmp	END_GROUP_RECORD
; OBJ_WRITE_COMM: write a communal variable's COMDEF entry (WRITE_COMDEF): its name; CH 1 for FAR
; when OCOMM_FAR is set, else 0 for NEAR; the element count DX:BX (OCOMM_COUNT); and the element
; size DI:SI (OCOMM_SIZE). The external index it gets is kept in OBJ_INDEX.
OBJ_WRITE_COMM	label	near
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	ch, byte ptr es:[bp+OCOMM_FAR]
	and	ch, ch
	je	@@27
	mov	ch, 1
@@27:	mov	bx, word ptr es:[bp+OCOMM_COUNT]
	mov	dx, word ptr es:[bp+OCOMM_COUNT_HIGH]
	mov	si, word ptr es:[bp+OCOMM_SIZE]
	mov	di, word ptr es:[bp+OCOMM_SIZE_HIGH]
	call	WRITE_COMDEF
	pop	bp
	pop	es
	mov	word ptr es:[bp+OBJ_INDEX], ax
	ret
OBJ_WRITE_VIRTUAL_SEGMENT	label	near
	test	byte ptr es:[bp+OSEG_ATTR], SEGF_VIRTUAL
	je	@@28
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	ch, 2
	mov	si, word ptr es:[bp+OSEG_SIZE]
	mov	di, word ptr es:[bp+OSEG_SIZE_HIGH]
	mov	ax, word ptr es:[bp+OSEG_FRAME]
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	bx, word ptr es:[bp+OBJ_INDEX]
	call	WRITE_COMDEF
	pop	bp
	pop	es
	or	ax, 4000h
	mov	word ptr es:[bp+OBJ_INDEX], ax
@@28:	ret
; OBJ_WRITE_EXTERN: an external's EXTDEF (index kept in OBJ_INDEX); with /zi (OPTF_SYMBOLS) also its
; type record (WRITE_EXTERNAL_TYPE).
OBJ_WRITE_EXTERN	label	near
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	call	WRITE_EXTDEF
	pop	bp
	pop	es
	mov	word ptr es:[bp+OBJ_INDEX], ax
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@29
	ret
@@29:	push	es
	push	bp
	call	FLUSH_PENDING_RECORD
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OEXT_TYPE]
	call	WRITE_EXTERNAL_TYPE
	jmp	END_EXTDEF
; OBJ_WRITE_PUBLICDLL, OBJ_WRITE_LPUBDEF: object items of kind OBJK_PUBLICDLL (a PUBLICDLL: PUBDEF
; and EXPDEF) and 13h (a symbol a fixup refers to that is not public: an LPUBDEF, B6h, a local
; public); kind OBJK_PUBLIC, a public, is written by OBJ_WRITE_PUBDEF just after.
OBJ_WRITE_PUBLICDLL	label	near
	push	es
	push	bp
	call	@@30
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	jmp	WRITE_EXPDEF
OBJ_WRITE_PUBDEF	label	near	; a public's PUBDEF (object items of kind OBJK_PUBLIC, FOR_EACH_OF_KIND's routine BX)
@@30:	xor	si, si
	xor	di, di
	mov	cx, word ptr es:[bp+OPUB_SEGMENT]
	jcxz	@@32
	mov	dx, word ptr es:[bp+OPUB_GROUP]
	push	es
	push	bp
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	cmp	dx, cx
	je	@@31
	mov	ax, dx
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
@@31:	pop	bp
	pop	es
@@32:	mov	bx, word ptr es:[bp+OPUB_OFFSET]
	mov	dx, word ptr es:[bp+OPUB_OFFSET_HIGH]
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	push	es
	push	bp
	call	WRITE_PUBDEF
	pop	bp
	pop	es
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@33
	ret
@@33:	mov	ax, word ptr es:[bp+OPUB_TYPE]
	jmp	WRITE_PUBLIC_TYPE
OBJ_WRITE_LPUBDEF	label	near
	xor	si, si
	xor	di, di
	mov	cx, word ptr es:[bp+OPUB_SEGMENT]
	jcxz	@@35
	mov	dx, word ptr es:[bp+OPUB_GROUP]
	push	es
	push	bp
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	cmp	dx, cx
	je	@@34
	mov	ax, dx
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
@@34:	pop	bp
	pop	es
@@35:	mov	bx, word ptr es:[bp+OPUB_OFFSET]
	mov	dx, word ptr es:[bp+OPUB_OFFSET_HIGH]
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	jmp	WRITE_LPUBDEF
; OBJ_WRITE_MODEND: the object item of kind OBJK_MODEND (END and its start address) as the MODEND
; record.
OBJ_WRITE_MODEND	label	near
	cmp	byte ptr es:[bp+OMOD_TYPE], 0
	je	@@36
	mov	bx, FIXUP_METHODS
	mov	ax, word ptr es:[bp+OMOD_FRAME]
	mov	dx, word ptr es:[bp+OMOD_TARGET]
	push	es
	push	bp
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	mov	al, byte ptr es:[bp+OBJ_KIND]
	xlat
	mov	cl, al
	mov	ax, dx
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
	mov	al, byte ptr es:[bp+OBJ_KIND]
	xlat
	mov	ch, al
	pop	bp
	pop	es
	mov	bx, word ptr es:[bp+OMOD_OFFSET]
	mov	dx, word ptr es:[bp+OMOD_OFFSET_HIGH]
@@36:	mov	al, byte ptr es:[bp+OMOD_TYPE]
	jmp	WRITE_MODEND
; OBJ_WRITE_SEGMENT_DATA: write a segment's data stream as data records. Each run of data entries
; (kind OBJK_BYTES, with the fixup blocks among them, up to 400h bytes) becomes one LEDATA record
; followed by the run's fixups. Each DUP entry (kind OBJK_DUP) becomes an LIDATA record
; (WRITE_DUP_BLOCK) followed by its fixups (DUP_BLOCK_FIXUPS). A DUP entry with an empty item list
; (DLIST_FIRST 0) ends the whole walk, so nothing after it is written. Other entries (room reserved,
; ORG marks) are passed over.
OBJ_WRITE_SEGMENT_DATA	label	near
	mov	ax, word ptr es:[bp+OBJ_INDEX]
	mov	word ptr ds:[DATA_SEGMENT_INDEX], ax
	mov	ax, word ptr es:[bp+OSEG_FIRST]
	and	ax, ax
	je	@@39
@@37:	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	al, byte ptr es:[bp+OBJ_KIND]
	cmp	al, OBJK_FIXUPS
	je	@@40
	cmp	al, OBJK_BYTES
	je	@@40
	cmp	al, OBJK_DUP
	jne	@@38
	jmp	@@50
@@38:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	and	ax, ax
	jne	@@37
@@39:	ret
@@40:	push	cs
	call	near ptr ADDRESS_HANDLE
	mov	word ptr ds:[DATA_RUN_START], ax
@@41:	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_BYTES
	je	@@42
	mov	ax, word ptr es:[bp+OBJ_NEXT]
	push	cs
	call	near ptr HANDLE_ADDRESS
	jmp	@@41
@@42:	mov	bx, word ptr es:[bp+DENT_LOC]
	mov	ax, word ptr es:[bp+DENT_LOC_HIGH]
	mov	word ptr ds:[DATA_OFFSET], bx
	mov	word ptr ds:[DATA_OFFSET+2], ax
	mov	dx, word ptr ds:[DATA_SEGMENT_INDEX]
	push	es
	push	bp
	call	WRITE_LEDATA_BEGIN
	pop	bp
	pop	ds
	xor	dx, dx
@@43:	mov	si, bp
	add	si, 0Eh
	mov	cx, word ptr ds:[bp+DENT_COUNT]
	mov	di, dx
	add	dx, cx
	call	LEDATA_PUT_BYTES
	push	es
	push	ds
	pop	es
	push	cs
	call	near ptr ADDRESS_HANDLE
	mov	word ptr ss:[DATA_RUN_END], ax
	pop	es
@@44:	mov	ax, word ptr ds:[bp+OBJ_NEXT]
	and	ax, ax
	je	@@45
	push	es
	push	cs
	call	near ptr HANDLE_ADDRESS
	push	es
	pop	ds
	pop	es
	mov	al, byte ptr ds:[bp+OBJ_KIND]
	cmp	al, OBJK_FIXUPS
	je	@@44
	cmp	al, OBJK_BYTES
	jne	@@45
	mov	ax, word ptr ds:[bp+DENT_COUNT]
	add	ax, dx
	cmp	ax, 400h
	jb	@@43
@@45:	mov	di, dx
	mov	ax, ss
	mov	ds, ax
	call	WRITE_LEDATA_END
	call	CLEAR_PENDING_RECORD
	mov	ax, word ptr ds:[DATA_RUN_START]
@@46:	cmp	ax, word ptr ds:[DATA_RUN_END]
	je	@@49
	push	cs
	call	near ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_FIXUPS
	je	@@47
	mov	ax, word ptr es:[bp+OBJ_NEXT]
	jmp	@@46
@@47:	mov	di, FIXB_FIRST
@@48:	add	di, bp
	mov	ax, word ptr es:[di+FIX_LOC]
	sub	ax, word ptr ds:[DATA_OFFSET]
	push	es
	push	bp
	push	di
	call	OBJ_WRITE_FIXUP
	pop	di
	pop	bp
	pop	es
	sub	di, bp
	add	di, 9
	cmp	di, word ptr es:[bp+SENT_USED]
	jb	@@48
	mov	ax, word ptr es:[bp+OBJ_NEXT]
	jmp	@@46
@@49:	call	FLUSH_PENDING_RECORD
	mov	ax, word ptr ds:[DATA_RUN_END]
	push	cs
	call	near ptr HANDLE_ADDRESS
	jmp	@@38
@@50:	push	cs
	call	near ptr ADDRESS_HANDLE
	mov	word ptr ds:[DATA_RUN_END], ax
	cmp	word ptr es:[bp+DLIST_FIRST], 0
	je	@@52
	call	@@53
	mov	dx, word ptr ds:[DATA_SEGMENT_INDEX]
	mov	bx, word ptr es:[bp+DUP_LOC]
	mov	ax, word ptr es:[bp+DUP_LOC_HIGH]
	mov	word ptr ds:[DATA_OFFSET], bx
	mov	word ptr ds:[DATA_OFFSET+2], ax
	call	WRITE_LIDATA_BEGIN
	mov	byte ptr ds:[LIDATA_RECORD_OPEN], 0
	call	WRITE_DUP_BLOCK
	cmp	byte ptr ds:[LIDATA_RECORD_OPEN], 0
	je	@@51
	call	END_LIDATA_RECORD
@@51:	mov	ax, word ptr es:[bp+DLIST_SIZE]
	add	word ptr ds:[DATA_OFFSET], ax
	mov	ax, word ptr es:[bp+DLIST_SIZE_HIGH]
	adc	word ptr ds:[DATA_OFFSET+2], ax
	call	CLEAR_PENDING_RECORD
	call	LIDATA_HEADER_SIZES
	mov	word ptr ds:[LIDATA_BLOCK_HEADER], ax
	mov	word ptr ds:[LIDATA_LEAF_HEADER], bx
	xor	dx, dx
	call	DUP_BLOCK_FIXUPS
	call	FLUSH_PENDING_RECORD
	mov	ax, word ptr ds:[DATA_RUN_END]
	push	cs
	call	near ptr HANDLE_ADDRESS
	jmp	@@38
@@52:	ret
@@53:	xor	cl, cl
	cmp	word ptr es:[bp+DUP_LOC_HIGH], 0
	jne	@@59
	cmp	word ptr es:[bp+DUP_COUNT_HIGH], 0
	jne	@@59
@@54:	push	es
	push	bp
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	push	cs
	call	near ptr HANDLE_ADDRESS
@@55:	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_DUP
	jne	@@57
	cmp	word ptr es:[bp+DUP_COUNT_HIGH], 0
	je	@@56
	mov	cl, 1
@@56:	call	@@54
@@57:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	or	ax, ax
	je	@@58
	push	cs
	call	near ptr HANDLE_ADDRESS
	jmp	@@55
@@58:	pop	bp
	pop	es
	ret
@@59:	mov	cl, 1
	ret
; WRITE_DUP_BLOCK, DUP_BLOCK_NEXT, DUP_BLOCK_ITEM, DUP_BLOCK_DONE, COUNT_DUP_ITEMS: a DUP block of a
; segment's data as a repeat block: its items (data, zeros, nested blocks) counted and written.
WRITE_DUP_BLOCK	label	near
@@60:	call	COUNT_DUP_ITEMS
	jcxz	@@61
	mov	byte ptr ds:[LIDATA_RECORD_OPEN], 1
@@61:	add	cx, bx
	mov	ax, word ptr es:[bp+DUP_COUNT]
	mov	dx, word ptr es:[bp+DUP_COUNT_HIGH]
	call	WRITE_LIDATA_REPEAT
	push	es
	push	bp
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	push	cs
	call	near ptr HANDLE_ADDRESS
	jmp	short DUP_BLOCK_ITEM
DUP_BLOCK_NEXT	label	near
@@62:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	or	ax, ax
	je	DUP_BLOCK_DONE
	push	cs
	call	near ptr HANDLE_ADDRESS
DUP_BLOCK_ITEM	label	near
@@63:	mov	al, byte ptr es:[bp+OBJ_KIND]
	cmp	al, OBJK_BYTES
	je	@@64
	cmp	al, OBJK_ROOM
	je	@@65
	cmp	al, OBJK_DUP
	je	@@66
	jmp	DUP_BLOCK_NEXT
@@64:	mov	cx, word ptr es:[bp+DENT_COUNT]
	mov	si, bp
	add	si, 0Eh
	call	WRITE_LIDATA_BYTES
	jmp	DUP_BLOCK_NEXT
@@65:	mov	cx, word ptr es:[bp+DENT_COUNT]
	call	WRITE_LIDATA_ZEROS
	jmp	DUP_BLOCK_NEXT
@@66:	call	WRITE_DUP_BLOCK
	jmp	DUP_BLOCK_NEXT
DUP_BLOCK_DONE	label	near
@@67:	pop	bp
	pop	es
	ret
COUNT_DUP_ITEMS	label	near
@@68:	push	es
	push	bp
	xor	bx, bx
	xor	cx, cx
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	or	ax, ax
	je	@@72
@@69:	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	al, byte ptr es:[bp+OBJ_KIND]
	cmp	al, OBJK_BYTES
	je	@@70
	cmp	al, OBJK_DUP
	je	@@70
	cmp	al, OBJK_ROOM
	jne	@@71
	inc	bx
	jmp	short @@71
@@70:	inc	cx
@@71:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	or	ax, ax
	jne	@@69
@@72:	pop	bp
	pop	es
	ret
; DUP_BLOCK_FIXUPS: the fixups inside a DUP block written (their places relative to the block).
DUP_BLOCK_FIXUPS	label	near
@@73:	add	dx, word ptr ds:[LIDATA_BLOCK_HEADER]
	xor	cx, cx
	xor	bx, bx
	push	es
	push	bp
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	push	cs
	call	near ptr HANDLE_ADDRESS
	jmp	short @@75
@@74:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	or	ax, ax
	je	@@79
	push	cs
	call	near ptr HANDLE_ADDRESS
@@75:	mov	al, byte ptr es:[bp+OBJ_KIND]
	cmp	al, OBJK_BYTES
	je	@@76
	cmp	al, OBJK_ROOM
	je	@@76
	cmp	al, OBJK_FIXUPS
	je	@@78
	cmp	al, OBJK_DUP
	je	@@77
	jmp	@@74
@@76:	add	dx, word ptr ds:[LIDATA_LEAF_HEADER]
	mov	ax, word ptr es:[bp+DENT_COUNT]
	add	dx, ax
	add	bx, ax
	adc	cx, 0
	jmp	@@74
@@77:	call	DUP_BLOCK_FIXUPS
	push	dx
	mov	si, word ptr es:[bp+DLIST_SIZE]
	mov	di, word ptr es:[bp+DLIST_SIZE_HIGH]
	mov	bx, word ptr es:[bp+DUP_COUNT]
	mov	cx, word ptr es:[bp+DUP_COUNT_HIGH]
	call	far ptr FAR_MUL_32_RESULT
	add	bx, word ptr es:[bp+DUP_LOC]
	adc	cx, word ptr es:[bp+DUP_LOC_HIGH]
	pop	dx
	jmp	@@74
@@78:	push	bx
	push	cx
	push	dx
	mov	di, bp
	add	di, 0Ah
	mov	ax, word ptr es:[di+FIX_LOC]
	sub	ax, bx
	add	ax, dx
	add	ax, word ptr ds:[LIDATA_LEAF_HEADER]
	push	es
	push	bp
	call	OBJ_WRITE_FIXUP
	pop	bp
	pop	es
	pop	dx
	pop	cx
	pop	bx
	jmp	@@74
@@79:	pop	bp
	pop	es
	ret
; OBJ_WRITE_FIXUP: write one fixup of a fixup block (ES:DI, 9 bytes) as a FIXUPP subrecord
; (WRITE_FIXUP) at the place AX in the data record. Its kind (FIX_KIND) goes in DL, the object
; indexes (OBJ_INDEX) of its two items (FIX_FRAME, FIX_TARGET) in SI and DI, and their methods,
; looked up by the items' kinds in FIXUP_METHODS, in CL and CH.
OBJ_WRITE_FIXUP	label	near
@@80:	push	ax
	mov	ax, word ptr es:[di+FIX_FRAME]
	mov	dx, word ptr es:[di+FIX_TARGET]
	mov	ch, byte ptr es:[di]
	mov	bx, FIXUP_METHODS
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	mov	al, byte ptr es:[bp+OBJ_KIND]
	xlat
	mov	cl, al
	mov	ax, dx
	push	cs
	call	near ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
	mov	al, byte ptr es:[bp+OBJ_KIND]
	xlat
	mov	dl, ch
	mov	ch, al
	pop	bx
	jmp	WRITE_FIXUP

; FOR_EACH_OF_KIND: call BX for each entry of the list at [OBJ_ITEM_HEAD] whose kind (OBJ_KIND) is
; AL.
FOR_EACH_OF_KIND:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
@@1:	jcxz	@@3
	push	ax
	mov	ax, cx
	push	cs
	call	near ptr HANDLE_ADDRESS
	pop	ax
	push	word ptr es:[bp+OBJ_NEXT]
	cmp	byte ptr es:[bp+OBJ_KIND], al
	jne	@@2
	push	ax
	push	bx
	call	bx
	pop	bx
	pop	ax
@@2:	pop	cx
	jmp	@@1
@@3:	ret
	db	0	; a zero byte to a word boundary: the end of an original module (inferred)
SEG2	ends

	end
