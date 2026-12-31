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
	public	CHECK_DUP_32BIT, CHECK_DUP_ITEMS_32BIT, COMPARE_OBJ_NAMES, COUNT_DUP_ITEMS
	public	DEBUG_ENTRY_BEGIN_SCOPE, DEBUG_ENTRY_CLOSE, DEBUG_ENTRY_COMMENT
	public	DEBUG_ENTRY_COMMENT_END, DEBUG_ENTRY_END_SCOPE, DEBUG_ENTRY_ROOM
	public	DEBUG_ENTRY_STACK_SYMBOL, DEBUG_ENTRY_STATIC_SYMBOL, DEBUG_ENTRY_TYPEDEF_NAME
	public	DEBUG_ENTRY_TYPE_NAME, DUP_BLOCK_DONE, DUP_BLOCK_FIXUPS, DUP_BLOCK_ITEM
	public	DUP_BLOCK_NEXT, DUP_IS_32BIT, END_LINES, END_LINES_RET, END_LINE_RECORD
	public	END_STREAM_ENTRY, END_STREAM_ENTRY_ES, ERROR_REPORT, FAR_CHECK_OPEN_BLOCKS
	public	FAR_FREE_OBJ_CHILDREN, FAR_NOTE_DEPENDENCY, FAR_OBJ_FILE_DONE, FAR_PUT_HEX_WORD
	public	FAR_SYMBOL_NAME_MESSAGE, FAR_SYMBOL_NAME_SOURCE, FAR_TEXT_VALUE, FIXUP_ADD_PENDING
	public	FIXUP_APPEND, FIXUP_FIND_BLOCK, FIXUP_FIND_DONE, FIXUP_FLUSH, FIXUP_IN_DATA
	public	FIXUP_IN_PLACE, FIXUP_ITEM_DONE, FIXUP_LINK_NEXT, FIXUP_NEW_BLOCK, FIXUP_NEW_ENTRY
	public	FIXUP_NEXT_ITEM, FIXUP_NOT_FOUND, FIXUP_SEARCH_RETF, FLUSH_ALL_FIXUPS
	public	FLUSH_ALL_SEGMENTS, FOR_EACH_OF_KIND, FOR_EACH_OF_KIND_COPY, FREE_OBJ_CHILDREN
	public	FREE_OBJ_ITEM, GROUP_ADD_SEGMENT, LINE_STREAM_CLOSE, NEW_DATA_BYTES_ENTRY
	public	NEW_DATA_ENTRY, NEW_DUP_ENTRY, NEW_FIXUP_ENTRY, NEW_LINE_STREAM_BLOCK
	public	NEW_OBJ_ARRAY_TYPE, NEW_OBJ_COMM, NEW_OBJ_DEPENDENCY, NEW_OBJ_DOSSEG, NEW_OBJ_EXTERN
	public	NEW_OBJ_FAR32_PTR_TYPE, NEW_OBJ_FAR_PTR_TYPE, NEW_OBJ_GROUP, NEW_OBJ_INCLUDELIB
	public	NEW_OBJ_ITEM, NEW_OBJ_MODEND, NEW_OBJ_MODULE, NEW_OBJ_NEAR32_PTR_TYPE
	public	NEW_OBJ_NEAR_PTR_TYPE, NEW_OBJ_PUBLIC, NEW_OBJ_PUBLICDLL, NEW_OBJ_PUBLIC_FIELDS
	public	NEW_OBJ_PUBLIC_REF, NEW_OBJ_QDEBUG_VERSION, NEW_OBJ_RECORD_FIELD, NEW_OBJ_SEGMENT
	public	NEW_OBJ_STACK_SYMBOL, NEW_OBJ_STATIC_SYMBOL, NEW_OBJ_STRUC_MEMBER, NEW_OBJ_STRUC_TYPE
	public	NEW_OBJ_TYPEDEF_NAME, NEW_OBJ_TYPE_NAME, NEW_OBJ_UNION_TYPE, NEW_TYPE_INDEXES
	public	NOTE_DATA_FIXUP, OBJ_ALLOC, OBJ_FREE_ALL, OBJ_FREE_POOL, OBJ_INIT, OBJ_ITEM_NAME
	public	OBJ_NEXT_PASS, OBJ_SHRINK, OBJ_SHRINK_RET, OBJ_WRITE_COMM, OBJ_WRITE_DEBUG
	public	OBJ_WRITE_DEPENDENCY, OBJ_WRITE_EXTERN, OBJ_WRITE_FIXUP, OBJ_WRITE_GROUP
	public	OBJ_WRITE_INCLUDELIB, OBJ_WRITE_LINE_DELTAS, OBJ_WRITE_LINE_NUMBERS, OBJ_WRITE_LPUBDEF
	public	OBJ_WRITE_MODEND, OBJ_WRITE_MODULE, OBJ_WRITE_PUBDEF, OBJ_WRITE_PUBLICDLL
	public	OBJ_WRITE_QDEBUG_VERSION, OBJ_WRITE_SEGMENT, OBJ_WRITE_SEGMENT_DATA
	public	OBJ_WRITE_STACK_SYMBOL, OBJ_WRITE_STATIC_SYMBOL, OBJ_WRITE_TYPEDEF_NAME
	public	OBJ_WRITE_TYPE_NAME, OBJ_WRITE_VIRTUAL_SEGMENT, ORDER_SEGMENTS, RESERVE_ENTRY
	public	SEGMENT_FLUSH_FIXUPS, SEGMENT_FLUSH_LIST, SEGMENT_FLUSH_PENDING, SEGMENT_MOVE_TO
	public	SEGMENT_NEW_ENTRY, SEGMENT_ORG_ENTRY, SET_TYPE_INDEX, SORT_SEGMENT_IN, START_LINES
	public	STORE_DATA_BYTES, STORE_IN_PLACE, STREAM_BEGIN_SCOPE, STREAM_BLOCK_LINK
	public	STREAM_BLOCK_LINK_RET, STREAM_COMMENT, STREAM_COMMENT_END, STREAM_END_SCOPE
	public	STREAM_LINE, STREAM_LINE_STEP, STREAM_NOTE_LINE, STREAM_NOTE_QDEBUG_LINE
	public	STREAM_STACK_SYMBOL, STREAM_STATIC_SYMBOL, STREAM_TYPEDEF_NAME, STREAM_TYPE_NAME
	public	STRUCTURE_SIZE, TRIM_PENDING_DATA, UNLINK_OBJ_ITEM, WRITE_DEBUG_STREAMS
	public	WRITE_DUP_BLOCK, WRITE_LINE_ENTRY, WRITE_OBJECT_MODULE
	extrn	CHECK_OPEN_BLOCKS:near, CLEAR_BEFORE_COMDEF:near, CLEAR_PENDING_RECORD:near
	extrn	END_EXTDEF:near, END_GROUP_RECORD:near, END_LIDATA_RECORD:near, END_STRUC_MEMBERS:near
	extrn	EVAL_TEXT:near, FLUSH_PENDING_RECORD:near, LEDATA_PUT_BYTES:near
	extrn	LIDATA_HEADER_SIZES:near, NOTE_DEPENDENCY:near, OBJ_FILE_CLOSE:near
	extrn	OBJ_FILE_DONE:near, OBJ_FILE_INIT:near, PUT_HEX_WORD:near, SYMBOL_NAME:near
	extrn	WRITE_ARRAY_TYPE:near, WRITE_BEGIN_SCOPE:near, WRITE_COMDEF:near
	extrn	WRITE_DEBUG_VERSION:near, WRITE_DEPENDENCY:near, WRITE_DOSSEG:near
	extrn	WRITE_EMPTY_LNAMES:near, WRITE_END_SCOPE_AT:near, WRITE_EXPDEF:near, WRITE_EXTDEF:near
	extrn	WRITE_EXTERNAL_TYPE:near, WRITE_FAR32_PTR_TYPE:near, WRITE_FAR_PTR_TYPE:near
	extrn	WRITE_FIXUP:near, WRITE_GROUP_MEMBER:near, WRITE_GRPDEF:near, WRITE_HEX_BYTES:near
	extrn	WRITE_INCLUDELIB:near, WRITE_LEDATA_BEGIN:near, WRITE_LEDATA_END:near
	extrn	WRITE_LIDATA_BEGIN:near, WRITE_LIDATA_BYTES:near, WRITE_LIDATA_REPEAT:near
	extrn	WRITE_LIDATA_ZEROS:near, WRITE_LINNUM_ENTRY:near, WRITE_LNAMES_SEGDEF:near
	extrn	WRITE_LPUBDEF:near, WRITE_MODEND:near, WRITE_NEAR32_PTR_TYPE:near
	extrn	WRITE_NEAR_PTR_TYPE:near, WRITE_PASS_SEPARATOR:near, WRITE_PREDEFINED_TYPES:near
	extrn	WRITE_PUBDEF:near, WRITE_PUBLIC_TYPE:near, WRITE_QDEBUG_VERSION:near
	extrn	WRITE_RECORD_FIELD:near, WRITE_SOURCE_FILE:near, WRITE_STACK_SYMBOL:near
	extrn	WRITE_STATIC_SYMBOL:near, WRITE_STRUCTURE_TYPE:near, WRITE_STRUC_MEMBER:near
	extrn	WRITE_THEADR:near, WRITE_THEADR_TEXT:near, WRITE_TYPEDEF_NAME:near
	extrn	WRITE_TYPE_NAME:near, WRITE_UNION_TYPE:near
SEG1	segment byte public 'CODE'
SEG1	ends
SEG2	segment word public 'CODE'
	extrn	ADDRESS_HANDLE:far, ALLOC_BLOCK:far, ERROR_REPORT_FAR:far, FREE_BLOCK:far
	extrn	HANDLE_ADDRESS:far, MUL_32_RESULT:far, SMALL_HANDLE_ADDRESS:far
SEG2	ends
SEG3	segment byte public 'CODE'
SEG3	ends
	extrn	DATA_OFFSET:abs, DATA_RUN_END:abs, DATA_RUN_START:abs, DATA_SEGMENT_INDEX:abs
	extrn	DEBUG_ENTRY_BLOCK:abs, DEBUG_STREAM_HANDLERS:abs, FIXUP_METHODS:abs
	extrn	KIND_ITEM_WRITTEN:abs, LIDATA_BLOCK_HEADER:abs, LIDATA_LEAF_HEADER:abs
	extrn	LIDATA_RECORD_OPEN:abs, LINES_RECORD_OPEN:abs, LINE_GROUP:abs, LINE_NUMBER:abs
	extrn	LINE_OFFSET:abs, LINE_SEGMENT:abs, LINE_SOURCE_FILE:abs, LINE_STREAM_BLOCK:abs
	extrn	NEXT_TYPE_INDEX:abs, OBJ_ITEM_HEAD:abs, OBJ_ITEM_TAIL:abs, OBJ_POOL_LEFT:abs
	extrn	OBJ_POOL_SEG:abs, OPTION_FLAGS:abs, PASS_FLAGS:abs, QDEBUG_MODULE_SET:abs
	extrn	RESPONSE_STACK_END:abs, SORTED_SEGMENT_HEAD:abs, SORTED_SEGMENT_TAIL:abs
	extrn	TABLE_VALUE_OPERAND:abs, THEADR_TEXT_PTR:abs
SEG1	segment byte public 'CODE'
	assume	cs:SEG1
; FAR_CHECK_OPEN_BLOCKS: a far entry (call and RETF) to CHECK_OPEN_BLOCKS.
FAR_CHECK_OPEN_BLOCKS:	call	CHECK_OPEN_BLOCKS
	retf
; FAR_NOTE_DEPENDENCY: a far entry (call and RETF) to NOTE_DEPENDENCY.
FAR_NOTE_DEPENDENCY:	call	NOTE_DEPENDENCY
	retf
; FAR_TEXT_VALUE: a far entry for EVAL_TEXT: DX:AX = the value of the expression in the CX
; characters at ES:DI (0 without an operand): a WHILE condition.
FAR_TEXT_VALUE:	call	EVAL_TEXT
	retf
; FAR_SYMBOL_NAME_SOURCE: a far entry to SYMBOL_NAME, for SOURCE.ASM (ADD_TEXT_PARAM).
FAR_SYMBOL_NAME_SOURCE:	call	SYMBOL_NAME
	retf
; FAR_PUT_HEX_WORD: a far entry for PUT_HEX_WORD.
FAR_PUT_HEX_WORD:	call	PUT_HEX_WORD
	retf
; FAR_SYMBOL_NAME_MESSAGE: another far entry to SYMBOL_NAME, for the messages.
FAR_SYMBOL_NAME_MESSAGE:	call	SYMBOL_NAME
	retf
; ERROR_REPORT: the error CX reported (ERROR_REPORT_FAR), for the routines of the first code
; segment.
ERROR_REPORT:	call	far ptr ERROR_REPORT_FAR
	ret
; STRUCTURE_SIZE: DX:AX = the size of a structure, read from its object data list AX (DLIST_SIZE).
; AX is the STRUCD_ITEM that STRUC_DATA_ITEM returns, not the structure symbol.
STRUCTURE_SIZE:	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+STRUC_SIZE]
	mov	dx, word ptr es:[bp+STRUC_SIZE_HIGH]
	ret
SEG1	ends
SEG2	segment word public 'CODE'
	assume	cs:SEG2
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
	call	far ptr HANDLE_ADDRESS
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
	call	NEW_LINE_STREAM_BLOCK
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
	call	far ptr HANDLE_ADDRESS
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
	call	NEW_LINE_STREAM_BLOCK
	pop	ax
	jmp	@@2
@@11:	push	cx
	push	dx
	call	LINE_STREAM_CLOSE
	pop	dx
	pop	cx
	call	NEW_LINE_STREAM_BLOCK
	pop	ax
	pop	bp
	pop	di
	jmp	@@9
; NEW_LINE_STREAM_BLOCK: a new, empty block of 40h paragraphs for the line stream (an object item of
; kind OBJK_LINES) in LINE_STREAM_BLOCK.
NEW_LINE_STREAM_BLOCK:	push	cx
	push	dx
	mov	dx, 40h
	call	OBJ_ALLOC
	pop	dx
	pop	cx
	mov	word ptr ds:[LINE_STREAM_BLOCK], ax
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_LINES
	mov	byte ptr es:[bp+SENT_PARAS], 40h
	mov	word ptr es:[bp+SENT_USED], 8
	pop	bp
	pop	es
	ret
; DEBUG_ENTRY_COMMENT, DEBUG_ENTRY_STATIC_SYMBOL, DEBUG_ENTRY_STACK_SYMBOL, DEBUG_ENTRY_TYPE_NAME,
; DEBUG_ENTRY_TYPEDEF_NAME, DEBUG_ENTRY_BEGIN_SCOPE, DEBUG_ENTRY_END_SCOPE, DEBUG_ENTRY_COMMENT_END:
; entries of the debug entry stream (object items of kind OBJK_DEBUG_STREAM, written by
; WRITE_DEBUG_STREAMS through DEBUG_STREAM_HANDLERS), by kind (the entry's first byte): 0 a ?DEBUG C
; record's text (handle AX, length CL), 1 its end, 4 a scope begins, 5 a scope ends, 6 a symbol with
; an address, 7 one on the stack, 8 a structure's or record's name, 9 a TYPEDEF's name.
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
	mov	cx, 13h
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
	mov	ax, word ptr ds:[RESPONSE_STACK_END]
	stosw
	mov	ax, word ptr ds:[TABLE_VALUE_OPERAND]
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
DEBUG_ENTRY_TYPEDEF_NAME:	push	cx
	push	ax
	mov	cx, 6
	call	DEBUG_ENTRY_ROOM
	mov	al, 9
	stosb
	pop	ax
	stosw
	pop	ax
	stosb
	mov	ax, bp
	stosw
	retf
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
DEBUG_ENTRY_END_SCOPE:	mov	cx, 5
	call	DEBUG_ENTRY_ROOM
	mov	al, 5
	stosb
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	retf
DEBUG_ENTRY_COMMENT_END:	mov	cx, 1
	call	DEBUG_ENTRY_ROOM
	mov	al, 1
	stosb
	retf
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
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr HANDLE_ADDRESS
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_DEBUG_STREAM
	mov	byte ptr es:[bp+SENT_PARAS], 40h
	mov	word ptr es:[bp+SENT_USED], 8
	pop	bp
	jmp	DEBUG_ENTRY_ROOM
; LINE_STREAM_CLOSE: the open debug stream block ([LINE_STREAM_BLOCK]) closed and linked into the
; item list.
LINE_STREAM_CLOSE:	mov	cx, word ptr ds:[LINE_STREAM_BLOCK]
	jcxz	STREAM_BLOCK_LINK_RET
	mov	word ptr ds:[LINE_STREAM_BLOCK], 0
	jmp	short STREAM_BLOCK_LINK
; DEBUG_ENTRY_CLOSE, LINE_STREAM_CLOSE, STREAM_BLOCK_LINK: the open debug entry block
; (DEBUG_ENTRY_BLOCK, or the line stream block LINE_STREAM_BLOCK) closed and linked into the item
; list.
DEBUG_ENTRY_CLOSE:	mov	cx, word ptr ds:[DEBUG_ENTRY_BLOCK]
	jcxz	STREAM_BLOCK_LINK_RET
	mov	word ptr ds:[DEBUG_ENTRY_BLOCK], 0
STREAM_BLOCK_LINK:	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	cx, word ptr ds:[OBJ_ITEM_TAIL]
	call	far ptr ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr ds:[OBJ_ITEM_TAIL], dx
	mov	word ptr es:[bp+OBJ_PREV], cx
	mov	word ptr es:[bp+OBJ_NEXT], 0
	jcxz	@@1
	push	ds
	push	bp
	push	es
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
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
; the handle of the name and CL its length; ES:BP is the item, and AX is too except for DOSSEG and
; INCLUDELIB. A dependency gets the file time BX and date DX. A group gets an empty segment list. A
; segment gets its attributes DL, frame BX and class name SI (length CH), with an empty data stream
; and size 0. An external gets its debug type index BP. Far.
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
	call	far ptr ADDRESS_HANDLE
	retf
NEW_OBJ_MODULE:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_MODULE
	call	far ptr ADDRESS_HANDLE
	retf
NEW_OBJ_GROUP:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_GROUP
	mov	word ptr es:[bp+OGRP_SEGMENTS], 0
	call	far ptr ADDRESS_HANDLE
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
	call	far ptr ADDRESS_HANDLE
	retf
NEW_OBJ_EXTERN:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_EXTERN
	pop	word ptr es:[bp+OEXT_TYPE]
	call	far ptr ADDRESS_HANDLE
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
	call	far ptr ADDRESS_HANDLE
	retf
; NEW_OBJ_PUBLIC, NEW_OBJ_PUBLICDLL, NEW_OBJ_PUBLIC_REF: an object item (kind OBJK_PUBLIC,
; OBJK_PUBLICDLL or OBJK_PUBLIC_REF) for a public symbol, a PUBLICDLL one, or one only a fixup
; refers to: its name, segment, group and offset.
NEW_OBJ_PUBLIC:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_PUBLIC
; NEW_OBJ_PUBLIC_FIELDS: a public item's fields.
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
; NEW_OBJ_STATIC_SYMBOL, NEW_OBJ_STACK_SYMBOL, NEW_OBJ_TYPE_NAME, NEW_OBJ_TYPEDEF_NAME: object items
; for Turbo Debugger's local symbols (kinds OBJK_STATIC_SYMBOL, OBJK_STACK_SYMBOL, OBJK_TYPE_NAME,
; OBJK_TYPEDEF_NAME).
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
NEW_OBJ_TYPEDEF_NAME:	push	bp
	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_TYPEDEF_NAME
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
SEGMENT_MOVE_TO:	call	far ptr HANDLE_ADDRESS
	test	byte ptr ds:[PASS_FLAGS], 3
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
SEGMENT_ORG_ENTRY:	call	far ptr HANDLE_ADDRESS
	test	byte ptr ds:[PASS_FLAGS], 3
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
@@2:	call	far ptr HANDLE_ADDRESS
@@3:	mov	ax, word ptr es:[bp+OBJ_NEXT]
@@4:	or	ax, ax
	je	@@5
	call	far ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_ORG
	jne	@@3
	cmp	dx, word ptr es:[bp+ORG_LOC_HIGH]
	jne	@@3
	cmp	bx, word ptr es:[bp+ORG_LOC]
	jne	@@3
	call	far ptr ADDRESS_HANDLE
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
; DLIST_SEARCH). AX = that entry, or 0 when there is none. Far.
NEW_DUP_ENTRY:	call	far ptr HANDLE_ADDRESS
	test	byte ptr ds:[PASS_FLAGS], 3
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
	call	far ptr ADDRESS_HANDLE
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
@@4:	call	far ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_DUP
	jne	@@2
	cmp	dx, word ptr es:[bp+DUP_LOC_HIGH]
	jne	@@2
	cmp	bx, word ptr es:[bp+DUP_LOC]
	jne	@@2
	call	far ptr ADDRESS_HANDLE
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
	jne	@@1
	mov	dx, 2
	call	OBJ_ALLOC
	call	far ptr HANDLE_ADDRESS
	jmp	short @@2
@@1:	call	far ptr HANDLE_ADDRESS
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@3
	call	SEGMENT_NEW_ENTRY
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
	call	far ptr ADDRESS_HANDLE
	retf
@@3:	push	es
	push	bp
	mov	ax, word ptr es:[bp+1Ch]
	or	ax, ax
	jne	@@6
	mov	ax, word ptr es:[bp+0Ch]
	jmp	short @@5
@@4:	mov	ax, word ptr es:[bp+2]
@@5:	or	ax, ax
	je	@@7
@@6:	call	far ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+4], 1
	jne	@@4
	cmp	dx, word ptr es:[bp+8]
	jne	@@4
	cmp	bx, word ptr es:[bp+6]
	jne	@@4
	call	far ptr ADDRESS_HANDLE
	pop	bp
	pop	es
	mov	word ptr es:[bp+STRUC_FAR_PTR_TYPE], ax
	mov	word ptr es:[bp+1Ah], ax
	retf
@@7:	pop	bp
	pop	es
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
; SET_TYPE_INDEX: the item ES:BP gets the next type index (NEXT_TYPE_INDEX); BX its element type.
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
; NEW_OBJ_QDEBUG_VERSION: the object item (kind OBJK_QDEBUG_VERSION) for ?DEBUG V, the number AX;
; far.
NEW_OBJ_QDEBUG_VERSION:	call	NEW_OBJ_ITEM
	mov	byte ptr es:[bp+OBJ_KIND], OBJK_QDEBUG_VERSION
	mov	word ptr es:[bp+5], ax
	retf
; NEW_TYPE_INDEXES: BX = two new type indexes (the second for its pointer).
NEW_TYPE_INDEXES:	mov	bx, word ptr ds:[NEXT_TYPE_INDEX]
	add	word ptr ds:[NEXT_TYPE_INDEX], 2
	retf
RESERVE_ENTRY:	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	@@1
	call	far ptr HANDLE_ADDRESS
	push	es
	push	bp
	call	SEGMENT_FLUSH_PENDING
	push	dx
	mov	dx, 1
	push	cx
	call	OBJ_ALLOC
	pop	cx
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr ADDRESS_HANDLE
	pop	bp
	pop	es
	mov	word ptr es:[bp+DLIST_PENDING], ax
	call	SEGMENT_FLUSH_PENDING
@@1:	retf
; STORE_IN_PLACE: STORE_DATA_BYTES in the end-of-pass replay (PASSF_REPLAY): the CX bytes DS:SI
; written over the data entry (kind OBJK_BYTES) already in the data list's stream that holds all of
; them at BX:DX (nothing written otherwise), the search starting at DLIST_PENDING (left at the entry
; reached) or the first entry (DLIST_FIRST).
STORE_IN_PLACE:	mov	ax, word ptr es:[bp+DLIST_PENDING]
	and	ax, ax
	jne	@@1
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	jmp	short @@6
@@1:	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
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
	nop
; STORE_DATA_BYTES: CX emitted bytes (DS:SI) at BX:DX stored in the data list AX: for a segment,
; added to its pending data entry (DLIST_PENDING) up to 1F2h bytes, else in a new data entry (kind
; OBJK_BYTES); for another list, a data entry of their own; in the listing-only pass and the
; end-of-pass replay, written in place (STORE_IN_PLACE); far.
STORE_DATA_BYTES:	call	far ptr HANDLE_ADDRESS
	test	byte ptr ds:[PASS_FLAGS], PASSF_LISTONLY+PASSF_REPLAY
	jne	STORE_IN_PLACE
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_SEGMENT
	jne	@@1
	mov	ax, word ptr es:[bp+OSEG_PENDING]
	or	ax, ax
	je	@@3
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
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
	call	NEW_DATA_BYTES_ENTRY
	call	SEGMENT_FLUSH_PENDING
	retf
@@2:	add	bx, word ptr es:[bp+DENT_LOC]
	sub	bx, cx
	pop	bp
	pop	es
	call	SEGMENT_FLUSH_PENDING
@@3:	mov	di, dx
	mov	dx, 20h
	call	NEW_DATA_BYTES_ENTRY
	retf
; NEW_DATA_BYTES_ENTRY: a data entry of DX paragraphs (kind OBJK_BYTES) at the location BX, DI (low
; and high word) with the CX bytes at DS:SI, made the pending one of the data list ES:BP
; (DLIST_PENDING).
NEW_DATA_BYTES_ENTRY:	push	es
	push	bp
	push	cx
	call	OBJ_ALLOC
	pop	cx
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr ADDRESS_HANDLE
	pop	bp
	pop	es
	mov	word ptr es:[bp+DLIST_PENDING], ax
	ret
; TRIM_PENDING_DATA: when the data list AX is a segment item (kind OBJK_SEGMENT) with a pending data
; entry (DLIST_PENDING), cut that entry to end at the location BX: its byte count (DENT_COUNT)
; becomes BX less its start (DENT_LOC), and its used size (SENT_USED) follows. Otherwise it does
; nothing. Far. Its only caller is TRIM_DATA_AT_LOCATION, which PASS_RUN calls after each line with
; the location counter.
TRIM_PENDING_DATA:	call	far ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_SEGMENT
	jne	@@1
	mov	ax, word ptr es:[bp+OSEG_PENDING]
	or	ax, ax
	je	@@1
	call	far ptr HANDLE_ADDRESS
	sub	bx, word ptr es:[bp+DENT_LOC]
	mov	di, bx
	add	di, 0Eh
	mov	word ptr es:[bp+DENT_COUNT], bx
	mov	word ptr es:[bp+SENT_USED], di
@@1:	retf
; FIXUP_NOT_FOUND: reached from FIXUP_FIND_BLOCK in the end-of-pass replay when the fixup at BX:DX
; lies before the fixup at DI of the fixup block ES:BP, so it is not in that block. DI is kept as
; the block's search position (FIXB_SEARCH), and the fixup is then added as a new one to the list's
; pending fixup block (FIXUP_ADD_PENDING).
FIXUP_NOT_FOUND:	mov	word ptr es:[bp+FIXB_SEARCH], di
	pop	di
; FIXUP_ADD_PENDING, FIXUP_FIND_BLOCK, FIXUP_FIND_DONE, FIXUP_IN_PLACE, FIXUP_NEXT_ITEM,
; FIXUP_ITEM_DONE, FIXUP_LINK_NEXT, FIXUP_IN_DATA, NOTE_DATA_FIXUP, FIXUP_NEW_ENTRY, FIXUP_FLUSH,
; FIXUP_NEW_BLOCK: a fixup's place in the segment's data stream: found among the data entries and
; their fixup blocks (a small one added in place, else a new fixup entry).
FIXUP_ADD_PENDING:	pop	bp
	pop	es
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_SEGMENT
	jne	@@1
	mov	ax, word ptr es:[bp+OSEG_FIXUPS]
	and	ax, ax
	je	@@3
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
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
FIXUP_FIND_DONE:	pop	bp
	pop	es
; FIXUP_SEARCH_RETF: return (far): the end of FIXUP_FIND_DONE. FIXUP_LINK_NEXT also jumps here when
; FIXUP_IN_PLACE's search reaches the end of the stream.
FIXUP_SEARCH_RETF:	retf
FIXUP_IN_PLACE:	mov	ax, word ptr es:[bp+DLIST_SEARCH]
	and	ax, ax
	jne	FIXUP_NEXT_ITEM
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	jmp	short FIXUP_LINK_NEXT
FIXUP_NEXT_ITEM:	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_FIXUPS
	je	FIXUP_FIND_BLOCK
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_BYTES
	je	FIXUP_IN_DATA
FIXUP_ITEM_DONE:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	pop	bp
	pop	es
FIXUP_LINK_NEXT:	and	ax, ax
	je	FIXUP_SEARCH_RETF
	mov	word ptr es:[bp+DLIST_SEARCH], ax
	jmp	FIXUP_NEXT_ITEM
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
	call	far ptr ADDRESS_HANDLE
	pop	bp
	pop	es
	push	ax
	call	SEGMENT_FLUSH_FIXUPS
	pop	ax
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	jmp	FIXUP_ITEM_DONE
NOTE_DATA_FIXUP:	call	far ptr HANDLE_ADDRESS
	test	byte ptr ds:[PASS_FLAGS], 3
	jne	FIXUP_IN_PLACE
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_SEGMENT
	jne	FIXUP_NEW_ENTRY
	mov	ax, word ptr es:[bp+OSEG_PENDING]
	or	ax, ax
	je	@@1
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+SENT_USED]
	push	di
	mov	di, bp
	add	di, ax
	add	ax, 9
	cmp	ax, 0D0h
	ja	FIXUP_FLUSH
; FIXUP_APPEND: add a fixup as 9 bytes at DI, the end of the fixup block ES:BP, whose used size
; (SENT_USED) becomes AX. The bytes are CL, BX:DX, SI, and the caller's DI, which the caller pushed
; above the saved list ES:BP. ES:BP is popped back to the list; far return.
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
FIXUP_NEW_ENTRY:	mov	ax, dx
	mov	dx, 2
	call	NEW_FIXUP_ENTRY
	mov	di, DLIST_FIXUPS
	call	SEGMENT_FLUSH_LIST
	retf
FIXUP_FLUSH:	pop	ax
	pop	bp
	pop	es
	push	ax
	mov	di, DLIST_FIXUPS
	call	SEGMENT_FLUSH_LIST
	pop	di
FIXUP_NEW_BLOCK:	mov	ax, dx
	mov	dx, 0Dh
	call	NEW_FIXUP_ENTRY
	retf
NEW_FIXUP_ENTRY:	push	es
	push	bp
	push	ax
	push	cx
	call	OBJ_ALLOC
	pop	cx
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr ADDRESS_HANDLE
	pop	bp
	pop	es
	mov	word ptr es:[bp+DLIST_FIXUPS], ax
	ret
; GROUP_ADD_SEGMENT: the segment item CX linked in at the head of the group item AX's list of
; segments (OGRP_SEGMENTS).
GROUP_ADD_SEGMENT:	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+OGRP_SEGMENTS]
	mov	word ptr es:[bp+OGRP_SEGMENTS], cx
	push	ax
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	mov	word ptr es:[bp+OSEG_GROUP_NEXT], ax
	retf
; OBJ_FREE_ALL: every object item freed (FREE_OBJ_ITEM), then the rest of the object pool
; ([OBJ_POOL_SEG]); far.
OBJ_FREE_ALL:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
@@1:	jcxz	@@2
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	word ptr es:[bp+OBJ_NEXT]
	call	FREE_OBJ_ITEM
	pop	cx
	jmp	@@1
@@2:	mov	ax, word ptr ds:[OBJ_POOL_SEG]
	mov	dx, word ptr ds:[OBJ_POOL_LEFT]
	and	dx, dx
	je	@@3
	mov	word ptr ds:[OBJ_POOL_LEFT], 0
	call	far ptr FREE_BLOCK
@@3:	retf
; FAR_FREE_OBJ_CHILDREN, FAR_OBJ_FILE_DONE: far entries.
FAR_FREE_OBJ_CHILDREN:	call	far ptr HANDLE_ADDRESS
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
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr FREE_BLOCK
	clc
	retf
@@1:	stc
	retf
; WRITE_OBJECT_MODULE: write the object file from the item list: each kind's records in OMF's order,
; through FOR_EACH_OF_KIND and the OBJ_WRITE_... routines.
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
@@2:	mov	al, OBJK_QDEBUG_VERSION
	mov	bx, offset OBJ_WRITE_QDEBUG_VERSION
	call	FOR_EACH_OF_KIND
	cmp	byte ptr ds:[QDEBUG_MODULE_SET], 0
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
	mov	al, OBJK_TYPEDEF_NAME
	mov	bx, offset OBJ_WRITE_TYPEDEF_NAME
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
	call	far ptr HANDLE_ADDRESS
	pop	ax
	mov	word ptr es:[bp+OBJ_NEXT], ax
	jmp	short @@2
@@1:	mov	word ptr [si+DLIST_FIRST], ax
@@2:	mov	word ptr [si+DLIST_LAST], ax
	call	far ptr HANDLE_ADDRESS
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
; (OBJ_ITEM_HEAD). AX is the handle of its name (OBJ_NAME) and CL its length; OSEG_PENDING and
; OSEG_FIXUPS are cleared. ES = the item; the caller sets its kind (OBJ_KIND). The kinds, and the
; records WRITE_OBJECT_MODULE writes for them: OBJK_SEGMENT (SEGDEF), OBJK_DEPENDENCY (COMENT E9h),
; OBJK_MODULE (THEADR), OBJK_GROUP (GRPDEF), OBJK_EXTERN (EXTDEF), OBJK_DOSSEG (COMENT 9Eh),
; OBJK_INCLUDELIB (COMENT 9Fh).
NEW_OBJ_ITEM:	push	ax
	push	cx
	push	dx
	mov	dx, 2
	call	OBJ_ALLOC
	call	far ptr HANDLE_ADDRESS
	mov	cx, word ptr ds:[OBJ_ITEM_TAIL]
	call	far ptr ADDRESS_HANDLE
	mov	dx, ax
	mov	word ptr ds:[OBJ_ITEM_TAIL], dx
	mov	word ptr es:[bp+OBJ_PREV], cx
	mov	word ptr es:[bp+OBJ_NEXT], 0
	jcxz	@@1
	push	ds
	push	bp
	push	es
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr HANDLE_ADDRESS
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
; FREE_OBJ_ITEM, FREE_OBJ_CHILDREN, OBJ_FREE_ALL: free an object item (with its data), an item's
; sub-items (DLIST_FIRST), or the whole list.
FREE_OBJ_ITEM:	mov	al, byte ptr es:[bp+OBJ_KIND]
	cmp	al, OBJK_BYTES
	jb	@@3
	cmp	al, OBJK_DEPENDENCY
	jb	@@2
@@1:	call	far ptr ADDRESS_HANDLE
	mov	dx, 2
	call	far ptr FREE_BLOCK
	ret
@@2:	call	far ptr ADDRESS_HANDLE
	mov	dl, byte ptr es:[bp+SENT_PARAS]
	xor	dh, dh
	call	far ptr FREE_BLOCK
	ret
@@3:	mov	cx, word ptr es:[bp+DLIST_FIRST]
@@4:	jcxz	@@1
	push	es
	push	bp
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	word ptr es:[bp+OBJ_NEXT]
	call	FREE_OBJ_ITEM
	pop	cx
	pop	bp
	pop	es
	jmp	@@4
; OBJ_ALLOC: DX paragraphs for an object item, from the item pool (OBJ_POOL_SEG, OBJ_POOL_LEFT
; left).
OBJ_ALLOC:	cmp	word ptr ds:[OBJ_POOL_LEFT], dx
	jae	@@2
	push	dx
	mov	dx, word ptr ds:[OBJ_POOL_LEFT]
	and	dx, dx
	je	@@1
	mov	ax, word ptr ds:[OBJ_POOL_SEG]
	call	far ptr FREE_BLOCK
	mov	word ptr ds:[OBJ_POOL_LEFT], 0
@@1:	pop	dx
	mov	ax, dx
	mov	cx, 100h
	call	far ptr ALLOC_BLOCK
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
	call	far ptr HANDLE_ADDRESS
	mov	cx, word ptr [si+DLIST_SEARCH]
	mov	word ptr es:[bp+OBJ_NEXT], cx
	push	ax
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	mov	cx, word ptr es:[bp+OBJ_PREV]
	mov	word ptr es:[bp+OBJ_PREV], ax
	jcxz	@@1
	push	ax
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	pop	ax
	mov	word ptr es:[bp+OBJ_NEXT], ax
	jmp	short @@2
@@1:	mov	word ptr [si+DLIST_FIRST], ax
@@2:	call	far ptr HANDLE_ADDRESS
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
	call	far ptr HANDLE_ADDRESS
	pop	ax
	mov	word ptr es:[bp+OBJ_NEXT], ax
	jmp	short @@2
@@1:	mov	word ptr [si+DLIST_FIRST], ax
@@2:	mov	word ptr [si+DLIST_LAST], ax
	call	far ptr HANDLE_ADDRESS
	mov	word ptr es:[bp+OBJ_PREV], cx
	mov	word ptr es:[bp+OBJ_NEXT], 0
; OBJ_SHRINK: an object item's block made as small as its contents (SENT_USED), the rest freed.
OBJ_SHRINK:	mov	ax, word ptr es:[bp+SENT_USED]
	add	ax, 0Fh
	mov	cl, 4
	shr	ax, cl
	push	dx
	mov	dx, ax
	xchg	byte ptr es:[bp+SENT_PARAS], dl
	push	ax
	call	far ptr ADDRESS_HANDLE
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
	call	far ptr FREE_BLOCK
@@1:	pop	dx
	pop	cx
	pop	si
; OBJ_SHRINK_RET: return: the end of OBJ_SHRINK. SEGMENT_FLUSH_LIST also jumps here when there is no
; entry at ES:DI (the word there is 0).
OBJ_SHRINK_RET:	ret
; FOR_EACH_OF_KIND_COPY: FOR_EACH_OF_KIND again (another copy in this module).
FOR_EACH_OF_KIND_COPY:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
@@1:	jcxz	@@3
	push	ax
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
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
OBJ_WRITE_DEPENDENCY:	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bx, word ptr es:[bp+ODEP_TIME]
	mov	dx, word ptr es:[bp+ODEP_DATE]
	mov	word ptr es:[bp+OBJ_INDEX], 0
	jmp	WRITE_DEPENDENCY
; OBJ_WRITE_INCLUDELIB: an INCLUDELIB item's record (COMENT 9Fh), through WRITE_INCLUDELIB.
OBJ_WRITE_INCLUDELIB:	mov	ax, word ptr es:[bp+OBJ_NAME]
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
	call	far ptr HANDLE_ADDRESS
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
OBJ_WRITE_LINE_DELTAS:	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0FFh
	mov	si, bp
	add	si, 8
	mov	cx, word ptr es:[bp+SENT_USED]
	add	cx, bp
	cmp	cx, si
	je	@@2
@@1:	push	cx
	mov	al, byte ptr es:[si]
	inc	si
	and	al, al
	je	@@3
	mov	bl, al
	and	ax, 0Fh
	add	word ptr ds:[LINE_OFFSET], ax
	adc	word ptr ds:[LINE_OFFSET+2], 0
	mov	cl, 4
	shr	bl, cl
	and	bx, 0Fh
	add	word ptr ds:[LINE_NUMBER], bx
	jmp	short @@5
@@2:	ret
@@3:	mov	ax, word ptr es:[si]
	cmp	ax, word ptr ds:[LINE_SOURCE_FILE]
	je	@@4
	mov	word ptr ds:[LINE_SOURCE_FILE], ax
	push	es
	push	bp
	push	si
	call	FLUSH_PENDING_RECORD
	mov	ax, word ptr ds:[LINE_SOURCE_FILE]
	call	far ptr HANDLE_ADDRESS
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
@@4:	mov	ax, word ptr es:[si+LNE_SEGMENT]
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
@@5:	call	WRITE_LINE_ENTRY
	pop	cx
	cmp	si, cx
	je	@@6
	jmp	@@1
@@6:	ret
; WRITE_DEBUG_STREAMS: the debug entry stream (object items of kind OBJK_DEBUG_STREAM): ?DEBUG C
; records and ?DEBUG L lines, scopes (PROC/ENDP and ?DEBUG B/E), and local symbol records for
; labels, frame items and structure names; each entry written by its handler in
; DGROUP:DEBUG_STREAM_HANDLERS.
WRITE_DEBUG_STREAMS:	call	CLEAR_PENDING_RECORD
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0
	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
@@1:	jcxz	@@3
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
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
; STREAM_COMMENT, STREAM_COMMENT_END: entries 0 and 1: a ?DEBUG C record's bytes (given in hex text)
; added to the pending record; the record ended.
STREAM_COMMENT:	call	END_LINES
	mov	ax, word ptr es:[si+DQC_TEXT]
	mov	cl, byte ptr es:[si+DQC_LENGTH]
	add	si, 4
	push	es
	push	bp
	push	si
	call	WRITE_HEX_BYTES
	pop	si
	pop	bp
	pop	es
	ret
STREAM_COMMENT_END:	push	es
	push	bp
	push	si
	call	FLUSH_PENDING_RECORD
	pop	si
	pop	bp
	pop	es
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
@@1:	mov	al, byte ptr es:[si]
	cmp	al, 4
	je	@@3
	cmp	al, 5
	je	@@4
@@2:	pop	si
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
	call	far ptr HANDLE_ADDRESS
	mov	ax, word ptr es:[bp+OBJ_INDEX]
	call	WRITE_BEGIN_SCOPE
	jmp	END_STREAM_ENTRY
@@3:	add	si, 7
	inc	cx
	jmp	short @@5
@@4:	add	si, 5
	dec	cx
	jne	@@5
	pop	ax
	pop	ax
	pop	ax
	ret
@@5:	mov	ax, word ptr es:[bp+SENT_USED]
	add	ax, bp
	cmp	si, ax
	jne	@@1
@@6:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	and	ax, ax
	je	@@2
	call	far ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_DEBUG_STREAM
	jne	@@6
	mov	si, bp
	add	si, 8
	jmp	@@1
STREAM_END_SCOPE:	call	END_LINE_RECORD
	mov	bx, word ptr es:[si+DSEND_OFFSET]
	mov	dx, word ptr es:[si+DSEND_OFFSET_HIGH]
	add	si, 5
	push	es
	push	bp
	push	si
	call	WRITE_END_SCOPE_AT
	jmp	END_STREAM_ENTRY
; STREAM_STATIC_SYMBOL, STREAM_STACK_SYMBOL, STREAM_TYPE_NAME, STREAM_TYPEDEF_NAME: entries 6 to 9:
; Turbo Debugger's local symbol, type name and TYPEDEF name records.
STREAM_STATIC_SYMBOL:	call	END_LINE_RECORD
	xor	di, di
	mov	cx, word ptr es:[si+DLOC_GROUP]
	cmp	cx, word ptr es:[si+DLOC_SEGMENT]
	je	@@1
	push	es
	push	bp
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
	pop	bp
	pop	es
@@1:	push	es
	push	bp
	push	si
	mov	ax, word ptr es:[si+0Fh]
	mov	word ptr ds:[RESPONSE_STACK_END], ax
	mov	ax, word ptr es:[si+11h]
	mov	word ptr ds:[TABLE_VALUE_OPERAND], ax
	mov	bx, word ptr es:[si+DLOC_OFFSET]
	mov	dx, word ptr es:[si+DLOC_OFFSET_HIGH]
	mov	bp, word ptr es:[si+DLOC_TYPE]
	mov	ax, word ptr es:[si+DLOC_NAME]
	mov	cl, byte ptr es:[si+DLOC_NAME_LENGTH]
	mov	ch, byte ptr es:[si+DLOC_NAME_LENGTH+1]
	push	ax
	push	bp
	mov	ax, word ptr es:[si+DLOC_SEGMENT]
	call	far ptr HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	pop	bp
	pop	ax
	call	WRITE_STATIC_SYMBOL
	pop	si
	add	si, 13h
	jmp	END_STREAM_ENTRY_ES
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
	jmp	END_STREAM_ENTRY
STREAM_TYPE_NAME:	call	END_LINE_RECORD
	push	es
	push	bp
	mov	bp, word ptr es:[si+DSYM_TYPE]
	mov	ax, word ptr es:[si+DSYM_NAME]
	mov	cl, byte ptr es:[si+DSYM_NAME_LENGTH]
	add	si, 6
	push	si
	call	WRITE_TYPE_NAME
	jmp	END_STREAM_ENTRY
STREAM_TYPEDEF_NAME:	call	END_LINE_RECORD
	push	es
	push	bp
	mov	bp, word ptr es:[si+DSYM_TYPE]
	mov	ax, word ptr es:[si+DSYM_NAME]
	mov	cl, byte ptr es:[si+DSYM_NAME_LENGTH]
	add	si, 6
	push	si
	call	WRITE_TYPEDEF_NAME
	jmp	short END_STREAM_ENTRY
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
; END_LINE_RECORD, END_LINES, START_LINES: the pending record flushed before another kind of record;
; or ended if it holds line numbers (LINES_RECORD_OPEN); or a line-number record begun.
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
	je	END_LINES_RET
	push	es
	push	bp
	push	si
	call	FLUSH_PENDING_RECORD
END_STREAM_ENTRY:	pop	si
END_STREAM_ENTRY_ES:	pop	bp
	pop	es
	mov	byte ptr ds:[LINES_RECORD_OPEN], 0
	jmp	CLEAR_PENDING_RECORD
END_LINES_RET:	ret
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
; WRITE_LINE_ENTRY: the current line (LINE_OFFSET offset, LINE_NUMBER line) in the line-number
; record of segment LINE_SEGMENT (group LINE_GROUP).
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
	call	far ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
	jmp	short @@2
@@1:	xor	di, di
@@2:	mov	ax, si
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr ADDRESS_HANDLE
@@14:	mov	cx, word ptr ds:[LINE_NUMBER]
	push	ax
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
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
	call	far ptr HANDLE_ADDRESS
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
OBJ_WRITE_STATIC_SYMBOL:	xor	di, di
	mov	cx, word ptr es:[bp+OLOC_GROUP]
	cmp	cx, word ptr es:[bp+OLOC_SEGMENT]
	je	@@1
	push	es
	push	bp
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
	pop	bp
	pop	es
@@1:	mov	bx, word ptr es:[bp+OLOC_OFFSET]
	mov	dx, word ptr es:[bp+OLOC_OFFSET_HIGH]
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OLOC_SEGMENT]
	call	far ptr HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	xor	ch, ch
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	mov	word ptr ds:[RESPONSE_STACK_END], 0FFFFh
	jmp	WRITE_STATIC_SYMBOL
; OBJ_WRITE_STACK_SYMBOL, OBJ_WRITE_TYPE_NAME, OBJ_WRITE_TYPEDEF_NAME: object items of kinds
; OBJK_STACK_SYMBOL, OBJK_TYPE_NAME and OBJK_TYPEDEF_NAME: Turbo Debugger's local symbol, type name
; and TYPEDEF name records.
OBJ_WRITE_STACK_SYMBOL:	mov	bx, word ptr es:[bp+OLOC_OFFSET]
	mov	dx, word ptr es:[bp+OLOC_OFFSET_HIGH]
	mov	ax, word ptr es:[bp+6]
	mov	cl, byte ptr es:[bp+5]
	mov	bp, word ptr es:[bp+8]
	jmp	WRITE_STACK_SYMBOL
OBJ_WRITE_TYPE_NAME:	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	jmp	WRITE_TYPE_NAME
OBJ_WRITE_TYPEDEF_NAME:	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	bp, word ptr es:[bp+OBJ_INDEX]
	jmp	WRITE_TYPEDEF_NAME
; ORDER_SEGMENTS: with /a (alphabetic segment order), the segment items sorted by name.
ORDER_SEGMENTS:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
	jcxz	@@6
@@1:	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_SEGMENT
	je	@@4
@@2:	mov	cx, word ptr es:[bp+OBJ_NEXT]
@@3:	jcxz	@@5
	jmp	@@1
@@4:	test	byte ptr es:[bp+OSEG_ATTR], SEGF_VIRTUAL
	jne	@@2
	call	UNLINK_OBJ_ITEM
	call	far ptr ADDRESS_HANDLE
	mov	dx, ax
	push	cx
	call	SORT_SEGMENT_IN
	pop	cx
	jmp	@@3
@@5:	mov	ax, word ptr ds:[SORTED_SEGMENT_HEAD]
	and	ax, ax
	je	@@6
	xchg	word ptr ds:[OBJ_ITEM_HEAD], ax
	push	ax
	mov	ax, word ptr ds:[SORTED_SEGMENT_TAIL]
	call	far ptr HANDLE_ADDRESS
	pop	ax
	mov	word ptr es:[bp+OBJ_NEXT], ax
	and	ax, ax
	je	@@6
	push	ax
	call	far ptr ADDRESS_HANDLE
	mov	cx, ax
	pop	ax
	call	far ptr HANDLE_ADDRESS
	mov	word ptr es:[bp+OBJ_PREV], cx
@@6:	ret
; SORT_SEGMENT_IN: the segment item ES:BP (DX) put into the list SORTED_SEGMENT_HEAD to
; SORTED_SEGMENT_TAIL before the first one whose name is not below its own.
SORT_SEGMENT_IN:	mov	cx, word ptr ds:[SORTED_SEGMENT_HEAD]
@@1:	jcxz	@@2
	push	cx
	push	dx
	mov	ax, cx
	call	COMPARE_OBJ_NAMES
	pop	dx
	pop	cx
	jae	@@2
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	cx, word ptr es:[bp+OBJ_NEXT]
	jmp	@@1
@@2:	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	push	bp
	push	es
	call	far ptr ADDRESS_HANDLE
	mov	dx, ax
	jcxz	@@3
	push	ds
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	ax, word ptr ds:[bp+OBJ_PREV]
	mov	word ptr ds:[bp+OBJ_PREV], dx
	pop	ds
	jmp	short @@4
@@3:	mov	ax, word ptr ds:[SORTED_SEGMENT_TAIL]
	mov	word ptr ds:[SORTED_SEGMENT_TAIL], dx
@@4:	and	ax, ax
	je	@@5
	push	ds
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+OBJ_NEXT], dx
	pop	ds
	jmp	short @@6
@@5:	mov	word ptr ds:[SORTED_SEGMENT_HEAD], dx
@@6:	pop	es
	pop	bp
	mov	word ptr es:[bp+OBJ_PREV], ax
	mov	word ptr es:[bp+OBJ_NEXT], cx
	ret
; COMPARE_OBJ_NAMES: the names of the object items AX and DX compared; the flags are those of
; comparing AX's name with DX's (a name that begins with the other is the higher one).
COMPARE_OBJ_NAMES:	call	far ptr HANDLE_ADDRESS
	call	OBJ_ITEM_NAME
	push	es
	mov	si, di
	mov	bx, cx
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	call	OBJ_ITEM_NAME
	pop	ds
	cmp	cx, bx
	mov	bh, cl
	jb	@@1
	mov	cl, bl
@@1:	repe cmpsb
	je	@@3
@@2:	push	ss
	pop	ds
	ret
@@3:	cmp	bl, bh
	jmp	@@2
; OBJ_ITEM_NAME: the object item ES:BP's name at ES:DI, CX characters.
OBJ_ITEM_NAME:	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	ch, 0
	call	far ptr SMALL_HANDLE_ADDRESS
	ret
; UNLINK_OBJ_ITEM: the object item ES:BP taken out of the list OBJ_ITEM_HEAD to OBJ_ITEM_TAIL; CX =
; the item after it, DX the one before.
UNLINK_OBJ_ITEM:	push	bp
	push	es
	mov	dx, word ptr es:[bp+OBJ_PREV]
	mov	cx, word ptr es:[bp+OBJ_NEXT]
	jcxz	@@1
	push	ds
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+OBJ_PREV], dx
	pop	ds
	jmp	short @@2
@@1:	mov	word ptr ds:[OBJ_ITEM_TAIL], dx
@@2:	and	dx, dx
	je	@@3
	push	ds
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	mov	word ptr ds:[bp+OBJ_NEXT], cx
	pop	ds
	jmp	short @@4
@@3:	mov	word ptr ds:[OBJ_ITEM_HEAD], cx
@@4:	pop	es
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
OBJ_WRITE_MODULE:	mov	byte ptr ds:[KIND_ITEM_WRITTEN], 0FFh
	mov	dx, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	jmp	WRITE_THEADR
; OBJ_WRITE_QDEBUG_VERSION: an item of kind OBJK_QDEBUG_VERSION: the version record
; (WRITE_QDEBUG_VERSION).
OBJ_WRITE_QDEBUG_VERSION:	mov	ax, word ptr es:[bp+5]
	jmp	WRITE_QDEBUG_VERSION
OBJ_WRITE_SEGMENT:	mov	dl, byte ptr es:[bp+OSEG_ATTR]
	test	dl, 2
	jne	@@1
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
@@1:	ret
OBJ_WRITE_GROUP:	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	call	WRITE_GRPDEF
	pop	bp
	pop	es
	mov	word ptr es:[bp+OBJ_INDEX], ax
	mov	cx, word ptr es:[bp+OGRP_SEGMENTS]
@@1:	jcxz	@@2
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_INDEX]
	call	WRITE_GROUP_MEMBER
	pop	bp
	pop	es
	mov	cx, word ptr es:[bp+OSEG_GROUP_NEXT]
	jmp	@@1
@@2:	jmp	END_GROUP_RECORD
OBJ_WRITE_COMM:	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	ch, byte ptr es:[bp+OCOMM_FAR]
	and	ch, ch
	je	@@1
	mov	ch, 1
@@1:	mov	bx, word ptr es:[bp+OCOMM_COUNT]
	mov	dx, word ptr es:[bp+OCOMM_COUNT_HIGH]
	mov	si, word ptr es:[bp+OCOMM_SIZE]
	mov	di, word ptr es:[bp+OCOMM_SIZE_HIGH]
	call	WRITE_COMDEF
	pop	bp
	pop	es
	mov	word ptr es:[bp+OBJ_INDEX], ax
	ret
OBJ_WRITE_VIRTUAL_SEGMENT:	test	byte ptr es:[bp+OSEG_ATTR], SEGF_VIRTUAL
	je	@@1
	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	mov	ch, 2
	mov	si, word ptr es:[bp+OSEG_SIZE]
	mov	di, word ptr es:[bp+OSEG_SIZE_HIGH]
	mov	ax, word ptr es:[bp+OSEG_FRAME]
	call	far ptr HANDLE_ADDRESS
	mov	bx, word ptr es:[bp+OBJ_INDEX]
	call	WRITE_COMDEF
	pop	bp
	pop	es
	or	ax, 4000h	; this segment has its COMDEF record
	mov	word ptr es:[bp+OBJ_INDEX], ax
@@1:	ret
OBJ_WRITE_EXTERN:	push	es
	push	bp
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	call	WRITE_EXTDEF
	pop	bp
	pop	es
	mov	word ptr es:[bp+OBJ_INDEX], ax
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@1
	ret
@@1:	push	es
	push	bp
	call	FLUSH_PENDING_RECORD
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OEXT_TYPE]
	call	WRITE_EXTERNAL_TYPE
	jmp	END_EXTDEF
; OBJ_WRITE_PUBLICDLL, OBJ_WRITE_LPUBDEF: object items of kind OBJK_PUBLICDLL (a PUBLICDLL: PUBDEF
; and EXPDEF) and 13h (a symbol a fixup refers to that is not public: an LPUBDEF, B6h, a local
; public); kind OBJK_PUBLIC, a public, is written by the local @@1 just after.
OBJ_WRITE_PUBLICDLL:	push	es
	push	bp
	call	OBJ_WRITE_PUBDEF
	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	jmp	WRITE_EXPDEF
OBJ_WRITE_PUBDEF	label	near
	xor	si, si
	xor	di, di
	mov	cx, word ptr es:[bp+OPUB_SEGMENT]
	jcxz	@@2
	mov	dx, word ptr es:[bp+OPUB_GROUP]
	push	es
	push	bp
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	cmp	dx, cx
	je	@@1
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
@@1:	pop	bp
	pop	es
@@2:	mov	bx, word ptr es:[bp+OPUB_OFFSET]
	mov	dx, word ptr es:[bp+OPUB_OFFSET_HIGH]
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	push	es
	push	bp
	call	WRITE_PUBDEF
	pop	bp
	pop	es
	test	word ptr ds:[OPTION_FLAGS], OPTF_SYMBOLS
	jne	@@3
	ret
@@3:	mov	ax, word ptr es:[bp+OPUB_TYPE]
	jmp	WRITE_PUBLIC_TYPE
OBJ_WRITE_LPUBDEF:	xor	si, si
	xor	di, di
	mov	cx, word ptr es:[bp+OPUB_SEGMENT]
	jcxz	@@2
	mov	dx, word ptr es:[bp+OPUB_GROUP]
	push	es
	push	bp
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	cmp	dx, cx
	je	@@1
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
@@1:	pop	bp
	pop	es
@@2:	mov	bx, word ptr es:[bp+OPUB_OFFSET]
	mov	dx, word ptr es:[bp+OPUB_OFFSET_HIGH]
	mov	ax, word ptr es:[bp+OBJ_NAME]
	mov	cl, byte ptr es:[bp+OBJ_NAME_LENGTH]
	jmp	WRITE_LPUBDEF
; OBJ_WRITE_MODEND: the object item of kind OBJK_MODEND (END and its start address) as the MODEND
; record.
OBJ_WRITE_MODEND:	cmp	byte ptr es:[bp+OMOD_TYPE], 0
	je	@@1
	mov	bx, FIXUP_METHODS
	mov	ax, word ptr es:[bp+OMOD_FRAME]
	mov	dx, word ptr es:[bp+OMOD_TARGET]
	push	es
	push	bp
	call	far ptr HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	mov	al, byte ptr es:[bp+OBJ_KIND]
	xlat
	mov	cl, al
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
	mov	al, byte ptr es:[bp+OBJ_KIND]
	xlat
	mov	ch, al
	pop	bp
	pop	es
	mov	bx, word ptr es:[bp+OMOD_OFFSET]
	mov	dx, word ptr es:[bp+OMOD_OFFSET_HIGH]
@@1:	mov	al, byte ptr es:[bp+OMOD_TYPE]
	jmp	WRITE_MODEND
; OBJ_WRITE_SEGMENT_DATA: write a segment's data stream as data records. Each run of data entries
; (kind OBJK_BYTES, with the fixup blocks among them, up to 400h bytes) becomes one LEDATA record
; followed by the run's fixups. Each DUP entry (kind OBJK_DUP) becomes an LIDATA record
; (WRITE_DUP_BLOCK) followed by its fixups (DUP_BLOCK_FIXUPS). A DUP entry with an empty item list
; (DLIST_FIRST 0) ends the whole walk, so nothing after it is written. Other entries (room reserved,
; ORG marks) are passed over.
OBJ_WRITE_SEGMENT_DATA:	mov	ax, word ptr es:[bp+OBJ_INDEX]
	mov	word ptr ds:[DATA_SEGMENT_INDEX], ax
	mov	ax, word ptr es:[bp+OSEG_FIRST]
	and	ax, ax
	je	@@3
@@1:	call	far ptr HANDLE_ADDRESS
	mov	al, byte ptr es:[bp+OBJ_KIND]
	cmp	al, OBJK_FIXUPS
	je	@@4
	cmp	al, OBJK_BYTES
	je	@@4
	cmp	al, OBJK_DUP
	jne	@@2
	jmp	@@14
@@2:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	and	ax, ax
	jne	@@1
@@3:	ret
@@4:	call	far ptr ADDRESS_HANDLE
	mov	word ptr ds:[DATA_RUN_START], ax
@@5:	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_BYTES
	je	@@6
	mov	ax, word ptr es:[bp+OBJ_NEXT]
	call	far ptr HANDLE_ADDRESS
	jmp	@@5
@@6:	mov	bx, word ptr es:[bp+DENT_LOC]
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
@@7:	mov	si, bp
	add	si, 0Eh
	mov	cx, word ptr ds:[bp+DENT_COUNT]
	mov	di, dx
	add	dx, cx
	call	LEDATA_PUT_BYTES
	push	es
	push	ds
	pop	es
	call	far ptr ADDRESS_HANDLE
	mov	word ptr ss:[DATA_RUN_END], ax
	pop	es
@@8:	mov	ax, word ptr ds:[bp+OBJ_NEXT]
	and	ax, ax
	je	@@9
	push	es
	call	far ptr HANDLE_ADDRESS
	push	es
	pop	ds
	pop	es
	mov	al, byte ptr ds:[bp+OBJ_KIND]
	cmp	al, OBJK_FIXUPS
	je	@@8
	cmp	al, OBJK_BYTES
	jne	@@9
	mov	ax, word ptr ds:[bp+DENT_COUNT]
	add	ax, dx
	cmp	ax, 400h
	jb	@@7
@@9:	mov	di, dx
	mov	ax, ss
	mov	ds, ax
	call	WRITE_LEDATA_END
	call	CLEAR_PENDING_RECORD
	mov	ax, word ptr ds:[DATA_RUN_START]
@@10:	cmp	ax, word ptr ds:[DATA_RUN_END]
	je	@@13
	call	far ptr HANDLE_ADDRESS
	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_FIXUPS
	je	@@11
	mov	ax, word ptr es:[bp+OBJ_NEXT]
	jmp	@@10
@@11:	mov	di, FIXB_FIRST
@@12:	add	di, bp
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
	jb	@@12
	mov	ax, word ptr es:[bp+OBJ_NEXT]
	jmp	@@10
@@13:	call	FLUSH_PENDING_RECORD
	mov	ax, word ptr ds:[DATA_RUN_END]
	call	far ptr HANDLE_ADDRESS
	jmp	@@2
@@14:	call	far ptr ADDRESS_HANDLE
	mov	word ptr ds:[DATA_RUN_END], ax
	cmp	word ptr es:[bp+DLIST_FIRST], 0
	je	@@16
	call	CHECK_DUP_32BIT
	mov	dx, word ptr ds:[DATA_SEGMENT_INDEX]
	mov	bx, word ptr es:[bp+DUP_LOC]
	mov	ax, word ptr es:[bp+DUP_LOC_HIGH]
	mov	word ptr ds:[DATA_OFFSET], bx
	mov	word ptr ds:[DATA_OFFSET+2], ax
	call	WRITE_LIDATA_BEGIN
	mov	byte ptr ds:[LIDATA_RECORD_OPEN], 0
	call	WRITE_DUP_BLOCK
	cmp	byte ptr ds:[LIDATA_RECORD_OPEN], 0
	je	@@15
	call	END_LIDATA_RECORD
@@15:	mov	ax, word ptr es:[bp+DLIST_SIZE]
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
	call	far ptr HANDLE_ADDRESS
	jmp	@@2
@@16:	ret
; CHECK_DUP_32BIT, CHECK_DUP_ITEMS_32BIT: CL = 1 when the DUP entry ES:BP needs a 32-bit LIDATA
; record: its place or its count, or the count of a DUP inside it (CHECK_DUP_ITEMS_32BIT, which only
; looks at those and leaves CL alone otherwise), does not fit in a word; else CL = 0.
CHECK_DUP_32BIT:	xor	cl, cl
	cmp	word ptr es:[bp+DUP_LOC_HIGH], 0
	jne	DUP_IS_32BIT
	cmp	word ptr es:[bp+DUP_COUNT_HIGH], 0
	jne	DUP_IS_32BIT
CHECK_DUP_ITEMS_32BIT:	push	es
	push	bp
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	call	far ptr HANDLE_ADDRESS
@@1:	cmp	byte ptr es:[bp+OBJ_KIND], OBJK_DUP
	jne	@@3
	cmp	word ptr es:[bp+DUP_COUNT_HIGH], 0
	je	@@2
	mov	cl, 1
@@2:	call	CHECK_DUP_ITEMS_32BIT
@@3:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	or	ax, ax
	je	@@4
	call	far ptr HANDLE_ADDRESS
	jmp	@@1
@@4:	pop	bp
	pop	es
	ret
DUP_IS_32BIT:	mov	cl, 1
	ret
; WRITE_DUP_BLOCK, DUP_BLOCK_NEXT, DUP_BLOCK_ITEM, DUP_BLOCK_DONE, COUNT_DUP_ITEMS: a DUP block of a
; segment's data as a repeat block: its items (data, zeros, nested blocks) counted and written.
WRITE_DUP_BLOCK:	call	COUNT_DUP_ITEMS
	jcxz	@@1
	mov	byte ptr ds:[LIDATA_RECORD_OPEN], 1
@@1:	add	cx, bx
	mov	ax, word ptr es:[bp+DUP_COUNT]
	mov	dx, word ptr es:[bp+DUP_COUNT_HIGH]
	call	WRITE_LIDATA_REPEAT
	push	es
	push	bp
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	call	far ptr HANDLE_ADDRESS
	jmp	short DUP_BLOCK_ITEM
DUP_BLOCK_NEXT:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	or	ax, ax
	je	DUP_BLOCK_DONE
	call	far ptr HANDLE_ADDRESS
DUP_BLOCK_ITEM:	mov	al, byte ptr es:[bp+OBJ_KIND]
	cmp	al, OBJK_BYTES
	je	@@1
	cmp	al, OBJK_ROOM
	je	@@2
	cmp	al, OBJK_DUP
	je	@@3
	jmp	DUP_BLOCK_NEXT
@@1:	mov	cx, word ptr es:[bp+DENT_COUNT]
	mov	si, bp
	add	si, 0Eh
	call	WRITE_LIDATA_BYTES
	jmp	DUP_BLOCK_NEXT
@@2:	mov	cx, word ptr es:[bp+DENT_COUNT]
	call	WRITE_LIDATA_ZEROS
	jmp	DUP_BLOCK_NEXT
@@3:	call	WRITE_DUP_BLOCK
	jmp	DUP_BLOCK_NEXT
DUP_BLOCK_DONE:	pop	bp
	pop	es
	ret
COUNT_DUP_ITEMS:	push	es
	push	bp
	xor	bx, bx
	xor	cx, cx
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	or	ax, ax
	je	@@4
@@1:	call	far ptr HANDLE_ADDRESS
	mov	al, byte ptr es:[bp+OBJ_KIND]
	cmp	al, OBJK_BYTES
	je	@@2
	cmp	al, OBJK_DUP
	je	@@2
	cmp	al, OBJK_ROOM
	jne	@@3
	inc	bx
	jmp	short @@3
@@2:	inc	cx
@@3:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	or	ax, ax
	jne	@@1
@@4:	pop	bp
	pop	es
	ret
; DUP_BLOCK_FIXUPS: the fixups inside a DUP block written (their places relative to the block).
DUP_BLOCK_FIXUPS:	add	dx, word ptr ds:[LIDATA_BLOCK_HEADER]
	xor	cx, cx
	xor	bx, bx
	push	es
	push	bp
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	call	far ptr HANDLE_ADDRESS
	jmp	short @@2
@@1:	mov	ax, word ptr es:[bp+OBJ_NEXT]
	or	ax, ax
	je	@@6
	call	far ptr HANDLE_ADDRESS
@@2:	mov	al, byte ptr es:[bp+OBJ_KIND]
	cmp	al, OBJK_BYTES
	je	@@3
	cmp	al, OBJK_ROOM
	je	@@3
	cmp	al, OBJK_FIXUPS
	je	@@5
	cmp	al, OBJK_DUP
	je	@@4
	jmp	@@1
@@3:	add	dx, word ptr ds:[LIDATA_LEAF_HEADER]
	mov	ax, word ptr es:[bp+DENT_COUNT]
	add	dx, ax
	add	bx, ax
	adc	cx, 0
	jmp	@@1
@@4:	call	DUP_BLOCK_FIXUPS
	push	dx
	mov	si, word ptr es:[bp+DLIST_SIZE]
	mov	di, word ptr es:[bp+DLIST_SIZE_HIGH]
	mov	bx, word ptr es:[bp+DUP_COUNT]
	mov	cx, word ptr es:[bp+DUP_COUNT_HIGH]
	call	far ptr MUL_32_RESULT
	add	bx, word ptr es:[bp+DUP_LOC]
	adc	cx, word ptr es:[bp+DUP_LOC_HIGH]
	pop	dx
	jmp	@@1
@@5:	push	bx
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
	jmp	@@1
@@6:	pop	bp
	pop	es
	ret
; OBJ_WRITE_FIXUP: write one fixup of a fixup block (ES:DI, 9 bytes) as a FIXUPP subrecord
; (WRITE_FIXUP) at the place AX in the data record. Its kind (FIX_KIND) goes in DL, the object
; indexes (OBJ_INDEX) of its two items (FIX_FRAME, FIX_TARGET) in SI and DI, and their methods,
; looked up by the items' kinds in FIXUP_METHODS, in CL and CH.
OBJ_WRITE_FIXUP:	push	ax
	mov	ax, word ptr es:[di+FIX_FRAME]
	mov	dx, word ptr es:[di+FIX_TARGET]
	mov	ch, byte ptr es:[di]
	mov	bx, FIXUP_METHODS
	call	far ptr HANDLE_ADDRESS
	mov	si, word ptr es:[bp+OBJ_INDEX]
	mov	al, byte ptr es:[bp+OBJ_KIND]
	xlat
	mov	cl, al
	mov	ax, dx
	call	far ptr HANDLE_ADDRESS
	mov	di, word ptr es:[bp+OBJ_INDEX]
	mov	al, byte ptr es:[bp+OBJ_KIND]
	xlat
	mov	dl, ch
	mov	ch, al
	pop	bx
	jmp	WRITE_FIXUP
; FOR_EACH_OF_KIND: call BX for each entry of the list at OBJ_ITEM_HEAD whose kind (OBJ_KIND) is AL.
FOR_EACH_OF_KIND:	mov	cx, word ptr ds:[OBJ_ITEM_HEAD]
@@1:	jcxz	@@3
	push	ax
	mov	ax, cx
	call	far ptr HANDLE_ADDRESS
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
SEG2	ends
	end
