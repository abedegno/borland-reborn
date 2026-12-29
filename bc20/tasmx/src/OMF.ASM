; OMF.ASM: the records of the object file. Each WRITE_ routine writes one kind of record in Intel's
; object format (THEADR, LNAMES, SEGDEF, EXTDEF, PUBDEF, LEDATA, LIDATA, FIXUPP, MODEND) or a
; comment record of Turbo Debugger's, through OMF_BEGIN_RECORD (in MAIN.ASM), the OMF_PUT_ routines
; and OMF_END_RECORD, which keeps the checksum and the file's buffer. PASS_STATE_INIT, which starts
; a pass, is here too.
; A mark like (*1) in a comment stands beside another place in this program's code or data that a
; comment names: "ROUTINE (*1)" is the line marked (*1) in or near ROUTINE.
	.286p
	locals
	include	RECORDS.INC
	include	CONST.INC
	include	ERRNUM.INC
; what this module gives the others
	public	NEAR_PTR_TYPE, FAR_PTR_TYPE, NEAR32_PTR_TYPE, FAR32_PTR_TYPE, FOR_EACH_MEMBER
	public	PASS_STATE_INIT, OBJ_FILE_INIT, OBJ_FILE_DONE, OBJ_FILE_CLOSE, WRITE_THEADR
	public	WRITE_EMPTY_LNAMES, WRITE_THEADR_TEXT, WRITE_DEBUG_VERSION, WRITE_PASS_SEPARATOR
	public	WRITE_DOSSEG, WRITE_INCLUDELIB, WRITE_DEPENDENCY, WRITE_SOURCE_FILE, WRITE_EXTERNAL_TYPE
	public	WRITE_PUBLIC_TYPE, CLEAR_PENDING_RECORD, WRITE_LINNUM_ENTRY, FLUSH_PENDING_RECORD
	public	WRITE_HEX_BYTES, WRITE_BEGIN_SCOPE, WRITE_END_SCOPE_AT, WRITE_STATIC_SYMBOL
	public	WRITE_STACK_SYMBOL, WRITE_TYPE_NAME, WRITE_PREDEFINED_TYPES, WRITE_STRUCTURE_TYPE
	public	WRITE_UNION_TYPE, WRITE_NEAR_PTR_TYPE, WRITE_FAR_PTR_TYPE, WRITE_NEAR32_PTR_TYPE
	public	WRITE_FAR32_PTR_TYPE, WRITE_ARRAY_TYPE, WRITE_RECORD_FIELD, WRITE_STRUC_MEMBER
	public	END_STRUC_MEMBERS, WRITE_GRPDEF, WRITE_GROUP_MEMBER, END_GROUP_RECORD, WRITE_LNAMES_SEGDEF
	public	END_EXTDEF, WRITE_EXTDEF, CLEAR_BEFORE_COMDEF, WRITE_COMDEF, WRITE_EXPDEF, WRITE_PUBDEF
	public	WRITE_LPUBDEF, WRITE_LIDATA_BEGIN, WRITE_LIDATA_REPEAT, WRITE_LIDATA_BYTES
	public	WRITE_LIDATA_ZEROS, END_LIDATA_RECORD, WRITE_LEDATA_BEGIN, LEDATA_PUT_BYTES
	public	WRITE_LEDATA_END, LIDATA_HEADER_SIZES, WRITE_FIXUP, WRITE_MODEND
; routines of the other modules
	extrn	DOS_ALLOC_SEGMENT:near, DOS_CLOSE:near, DOS_CREATE:near, DOS_FREE_SEGMENT:near
	extrn	DOS_LARGEST_BLOCK:near, DOS_WRITE:near, MUL_32_RESULT:near, RETURN_CARRY_FAR:near
	extrn	SELECT_DISPATCHER:near
	extrn	HANDLE_ADDRESS:far, NEW_OBJ_FAR32_PTR_TYPE:far, NEW_OBJ_FAR_PTR_TYPE:far
	extrn	NEW_OBJ_NEAR32_PTR_TYPE:far, NEW_OBJ_NEAR_PTR_TYPE:far, SMALL_HANDLE_ADDRESS:far
; the variables and tables of DATA.ASM this module uses
	extrn	COMDEF_DATA_TYPE:abs, COMDEF_LENGTH:abs, DATA_RECORD_SEGMENT:abs, DATA_RECORD_START:abs
	extrn	DUP_STACK:abs, EXTERNAL_INDEX_COUNT:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs
	extrn	GROUP_INDEX_COUNT:abs, LINNUM_GROUP_INDEX:abs, LISTING_FLAGS:abs, LNAMES_INDEX_COUNT:abs
	extrn	LOCAL_PREFIX:abs, MODE_FLAGS:abs, OBJ_BUFFER_SIZE:abs, OBJ_BUFFER_USED:abs
	extrn	OBJ_FILE_HANDLE:abs, OMF_RECORD_32BIT:abs, OPTION_FLAGS:abs, PENDING_RECORD_END:abs
	extrn	PENDING_RECORD_KEY:abs, PENDING_RECORD_TYPE:abs, PREDEFINED_TYPE_RECORDS:abs, PROC_STACK:abs
	extrn	SEGDEF_CLASS_INDEX:abs, SEGDEF_NAME_INDEX:abs, SEGDEF_SIZE_LOW:abs, SEGMENT_INDEX_COUNT:abs
	extrn	SEGMENT_STACK:abs, SOURCE_FILE_INDEX_COUNT:abs, SOURCE_LINE_NUMBER:abs, STRUCTURE_STACK:abs
	extrn	TRANSLATOR_TEXT:abs, WARNING_FLAGS:abs
SEG1	segment byte public 'CODE'
	assume	cs:SEG1
; NEAR_PTR_TYPE, FAR_PTR_TYPE, NEAR32_PTR_TYPE, FAR32_PTR_TYPE: BX = the type index of a pointer
; to the structure AX, made the first time it is asked for.
NEAR_PTR_TYPE:	call	far ptr HANDLE_ADDRESS
	mov	bx, word ptr es:[bp+STRUC_NEAR_PTR_TYPE]
	and	bx, bx
	je	@@1
	ret
@@1:	mov	bx, word ptr es:[bp+STRUC_TYPE]
	push	es
	push	bp
	call	far ptr NEW_OBJ_NEAR_PTR_TYPE
	pop	bp
	pop	es
	mov	word ptr es:[bp+STRUC_NEAR_PTR_TYPE], bx
	ret
FAR_PTR_TYPE:	call	far ptr HANDLE_ADDRESS
	mov	bx, word ptr es:[bp+STRUC_FAR_PTR_TYPE]
	and	bx, bx
	je	@@1
	ret
@@1:	mov	bx, word ptr es:[bp+STRUC_TYPE]
	push	es
	push	bp
	call	far ptr NEW_OBJ_FAR_PTR_TYPE
	pop	bp
	pop	es
	mov	word ptr es:[bp+STRUC_FAR_PTR_TYPE], bx
	ret
NEAR32_PTR_TYPE:	call	far ptr HANDLE_ADDRESS
	mov	bx, word ptr es:[bp+STRUC_NEAR32_PTR_TYPE]
	and	bx, bx
	je	@@1
	ret
@@1:	mov	bx, word ptr es:[bp+STRUC_TYPE]
	push	es
	push	bp
	call	far ptr NEW_OBJ_NEAR32_PTR_TYPE
	pop	bp
	pop	es
	mov	word ptr es:[bp+STRUC_NEAR32_PTR_TYPE], bx
	ret
FAR32_PTR_TYPE:	call	far ptr HANDLE_ADDRESS
	mov	bx, word ptr es:[bp+STRUC_FAR32_PTR_TYPE]
	and	bx, bx
	je	@@1
	ret
@@1:	mov	bx, word ptr es:[bp+STRUC_TYPE]
	push	es
	push	bp
	call	far ptr NEW_OBJ_FAR32_PTR_TYPE
	pop	bp
	pop	es
	mov	word ptr es:[bp+STRUC_FAR32_PTR_TYPE], bx
	ret

; FOR_EACH_MEMBER: walk the data stream of ES:BP, a structure's default-value data entry
; (STRUCD_ITEM; first entry DLIST_FIRST, linked through OBJ_NEXT, both handles), calling for each
; entry one handler of the five-word table at DS:SI chosen by its kind (OBJ_KIND): OBJK_DUP [SI],
; OBJK_BYTES [SI+2], OBJK_ROOM [SI+4], OBJK_FIXUPS [SI+6], OBJK_DATA_LIST [SI+8]; other kinds are
; skipped. The registers loaded for the handler depend on the kind. A handler returning carry set
; stops the walk; nested structures are walked by handlers that call FOR_EACH_MEMBER again
; (STRUC_HAS_DATA), not by this routine. Returns AX, DX = the data entry's size (DLIST_SIZE), ES:BP
; kept. The tables follow
; DATA_VALUE_HANDLERS (MEMBER_INIT_ROUTINES to MEMBER_DATA_ROUTINES): SI = MEMBER_INIT_ROUTINES and
; the seven after it.
FOR_EACH_MEMBER:	push	es
	push	bp
	mov	ax, word ptr es:[bp+DLIST_FIRST]
	jmp	short @@2
@@1:	mov	ax, word ptr es:[bp+OBJ_NEXT]
@@2:	or	ax, ax
	je	@@4
	call	far ptr HANDLE_ADDRESS
	mov	al, byte ptr es:[bp+OBJ_KIND]
	push	es
	push	bp
	push	si
	cmp	al, OBJK_DUP
	je	@@5
	cmp	al, OBJK_BYTES
	je	@@6
	cmp	al, OBJK_ROOM
	je	@@7
	cmp	al, OBJK_FIXUPS
	je	@@8
	cmp	al, OBJK_DATA_LIST
	je	@@9
	clc
@@3:	pop	si
	pop	bp
	pop	es
	jae	@@1
@@4:	pop	bp
	pop	es
	mov	ax, word ptr es:[bp+DLIST_SIZE]
	mov	dx, word ptr es:[bp+DLIST_SIZE_HIGH]
	ret
@@5:	mov	bx, word ptr es:[bp+DUP_LOC]
	mov	dx, word ptr es:[bp+DUP_LOC_HIGH]
	mov	ax, word ptr es:[bp+DUP_COUNT]
	mov	cx, word ptr es:[bp+DUP_COUNT_HIGH]
	call	word ptr [si]
	jmp	@@3
@@6:	mov	bx, word ptr es:[bp+DENT_LOC]
	mov	dx, word ptr es:[bp+DENT_LOC_HIGH]
	mov	cx, word ptr es:[bp+DENT_COUNT]
	mov	di, bp
	add	di, 0Eh
	call	word ptr [si+2]
	jmp	@@3
@@7:	mov	bx, word ptr es:[bp+DENT_LOC]
	mov	dx, word ptr es:[bp+DENT_LOC_HIGH]
	mov	cx, word ptr es:[bp+DENT_COUNT]
	call	word ptr [si+4]
	jmp	@@3
@@8:	mov	cl, byte ptr es:[bp+FIXB_FIRST+FIX_KIND]
	mov	bx, word ptr es:[bp+FIXB_FIRST+FIX_LOC]
	mov	dx, word ptr es:[bp+FIXB_FIRST+FIX_LOC_HIGH]
	mov	ax, word ptr es:[bp+FIXB_FIRST+FIX_FRAME]
	mov	di, word ptr es:[bp+FIXB_FIRST+FIX_TARGET]
	call	word ptr [si+6]
	jmp	@@3
@@9:	mov	bx, word ptr es:[bp+STRUC_LOC]
	mov	dx, word ptr es:[bp+STRUC_LOC_HIGH]
	call	word ptr [si+8]
	jmp	@@3

; FAR_MUL_32_RESULT_OBJ: a far entry (call and RETF) to MUL_32_RESULT.
FAR_MUL_32_RESULT_OBJ:	call	MUL_32_RESULT
	retf

; PASS_STATE_INIT: reset the assembly state for a pass: SEGMENT_STACK, DUP_STACK, PROC_STACK and
; STRUCTURE_STACK cleared and the variables from SOURCE_LINE_NUMBER to
; SIMPLIFIED_SEG_DEPTH zeroed (TITLE_LENGTH too, so PASS_START saves it), then the
; settings a source starts with (SELECT_DISPATCHER called) and LOCAL_PREFIX "@@"; then the options
; /c, /x, /la, /n, /r and /e change them. Nothing is emitted.
PASS_STATE_INIT:	xor	ax, ax
	mov	word ptr ds:[SEGMENT_STACK], ax
	mov	word ptr ds:[DUP_STACK], ax
	mov	word ptr ds:[PROC_STACK], ax
	mov	word ptr ds:[STRUCTURE_STACK], ax
	mov	ax, ss
	mov	es, ax
	mov	di, SOURCE_LINE_NUMBER
	mov	cx, 59h
	xor	al, al
	rep stosb
	mov	word ptr ds:[MODE_FLAGS], MODEF_SMART+MODEF_NOQUIRKS+MODEF_NOMASM51
	call	SELECT_DISPATCHER
	mov	word ptr ds:[LISTING_FLAGS], LISTF_LIST+LISTF_INCLUDES+LISTF_MACROS+LISTF_SYMBOLS
	mov	word ptr ds:[WARNING_FLAGS], not (WARNF_PRO+WARNF_ICG)
	mov	word ptr ds:[LOCAL_PREFIX], '@@'
	test	word ptr ds:[OPTION_FLAGS], OPTF_CREF_IN_LISTING
	je	@@1
	or	word ptr ds:[LISTING_FLAGS], LISTF_CREF+LISTF_CREF_COLUMN
@@1:	test	word ptr ds:[OPTION_FLAGS], OPTF_LIST_FALSE_CONDS
	je	@@2
	or	word ptr ds:[LISTING_FLAGS], LISTF_FALSE_CONDS
@@2:	test	word ptr ds:[OPTION_FLAGS], OPTF_EXPANDED_LISTING
	je	@@3
	or	word ptr ds:[LISTING_FLAGS], LISTF_FALSE_CONDS+LISTF_ALL_MACRO_LINES+LISTF_SYMBOLS+LISTF_CREF
@@3:	test	word ptr ds:[OPTION_FLAGS], OPTF_NO_SYMBOL_TABLE
	je	@@4
	and	word ptr ds:[LISTING_FLAGS], not LISTF_SYMBOLS
@@4:	test	word ptr ds:[OPTION_FLAGS], OPTF_REAL_8087
	je	@@5
	or	word ptr ds:[MODE_FLAGS], MODEF_P8087
@@5:	test	word ptr ds:[OPTION_FLAGS], OPTF_EMULATE_8087
	je	@@6
	or	word ptr ds:[MODE_FLAGS], MODEF_EMUL
@@6:	ret
SEG1	ends

SEG2	segment byte public 'CODE'
	assume	cs:SEG2
; OBJ_FILE_INIT: the record buffer's state cleared, BX kept as the translator text, the buffer taken
; from DOS (DOS_LARGEST_BLOCK, DOS_ALLOC_SEGMENT: 400h paragraphs, or what DOS has but at least 41h;
; the RETURN_CARRY_FAR retry never runs), and the object file DX created (DOS_CREATE;
; FATAL_OBJ_WRITE if it cannot be).
OBJ_FILE_INIT:	xor	ax, ax
	mov	cx, 1Fh
	push	ss
	pop	es
	mov	di, PENDING_RECORD_END
	rep stosb
	mov	word ptr ds:[TRANSLATOR_TEXT], bx
	push	dx
@@1:	push	cs
	call	DOS_LARGEST_BLOCK
	cmp	ax, 400h
	jae	@@2
	call	far ptr RETURN_CARRY_FAR
	jae	@@1
	cmp	ax, 41h
	jae	@@3
	mov	ax, 41h
	jmp	short @@3
@@2:	mov	ax, 400h
@@3:	pop	dx
	mov	cx, ax
	push	cs
	call	DOS_ALLOC_SEGMENT
	mov	word ptr ds:[PENDING_RECORD_END+2], ax
	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	mov	word ptr ds:[OBJ_BUFFER_SIZE], cx
	push	cs
	call	DOS_CREATE
	jae	@@4
	jmp	FATAL_OBJ_WRITE
@@4:	mov	word ptr ds:[OBJ_FILE_HANDLE], bx
	ret

; OBJ_FILE_DONE, OBJ_FILE_CLOSE: the record buffer freed and the object file closed; or the
; buffer flushed first.
OBJ_FILE_DONE:	mov	ax, word ptr ds:[PENDING_RECORD_END+2]
	mov	dx, word ptr ds:[OBJ_BUFFER_SIZE]
	mov	cl, 4
	shr	dx, cl
	push	cs
	call	DOS_FREE_SEGMENT
	mov	bx, word ptr ds:[OBJ_FILE_HANDLE]
	and	bx, bx
	je	@@1
	push	cs
	call	DOS_CLOSE
	mov	word ptr ds:[OBJ_FILE_HANDLE], 0
@@1:	ret
OBJ_FILE_CLOSE:	mov	di, word ptr ds:[OBJ_BUFFER_USED]
	and	di, di
	je	@@1
	mov	es, word ptr ds:[PENDING_RECORD_END+2]
	call	FLUSH_OBJ_BUFFER
@@1:	call	OBJ_FILE_DONE
	jb	@@2
	ret
@@2:	jmp	FATAL_OBJ_WRITE

; WRITE_THEADR: the THEADR record of the module's name (handle DX, CL characters), then, through
; END_THEADR, the translator COMENT unless /q.
WRITE_THEADR:	mov	al, OMF_THEADR
	call	OMF_BEGIN_RECORD
	mov	ax, dx
	call	OMF_PUT_NAME

; END_THEADR: the THEADR record ended; unless /q, a COMENT with the text at [TRANSLATOR_TEXT] (the
; "Turbo Assembler" translator record) follows.
END_THEADR:	call	OMF_END_RECORD
	test	word ptr ds:[OPTION_FLAGS], OPTF_NO_DEBUG_COMENTS
	jne	@@1
	mov	si, word ptr ds:[TRANSLATOR_TEXT]
	mov	al, byte ptr [si]
	or	al, al
	je	@@1
	jmp	WRITE_TRANSLATOR
@@1:	ret

; WRITE_EMPTY_LNAMES: an LNAMES record of one empty name (name index 1).
WRITE_EMPTY_LNAMES:	mov	al, OMF_LNAMES
	call	OMF_BEGIN_RECORD
	xor	al, al
	stosb
	inc	word ptr ds:[LNAMES_INDEX_COUNT]
	jmp	OMF_END_RECORD

; WRITE_THEADR_TEXT: a THEADR record of the zero-ended name at SI, then, through END_THEADR, the
; translator COMENT unless /q. Used by WRITE_OBJECT_MODULE when there is no module item
; (THEADR_TEXT_PTR).
WRITE_THEADR_TEXT:	mov	al, OMF_THEADR
	call	OMF_BEGIN_RECORD
	mov	bx, di
	inc	di
@@1:	lodsb
	or	al, al
	je	@@2
	stosb
	jmp	@@1
@@2:	mov	ax, di
	sub	ax, bx
	dec	ax
	mov	byte ptr es:[bx], al
	jmp	END_THEADR

; WRITE_DEBUG_VERSION, WRITE_PASS_SEPARATOR: COMENT records of class A1h (the debug information's
; style and version) and A2h (the link pass separator).
WRITE_DEBUG_VERSION:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0A1h
	stosb
	jmp	OMF_END_RECORD
WRITE_PASS_SEPARATOR:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0A2h
	stosb
	mov	al, 1
	stosb
	jmp	OMF_END_RECORD

; WRITE_DOSSEG: see the comment at WRITE_INCLUDELIB, below.
WRITE_DOSSEG:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 0C0h
	stosb
	mov	al, 9Eh
	stosb
	jmp	OMF_END_RECORD

; WRITE_INCLUDELIB: a COMENT record of class 9Fh (a library to search): the library's name (handle
; AX, CL characters) copied without a count byte.
WRITE_INCLUDELIB:	mov	dx, ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 0C0h
	stosb
	mov	al, 9Fh
	stosb
	mov	ax, dx
	xor	ch, ch
	push	es
	push	di
	push	cs
	call	near ptr SMALL_HANDLE_ADDRESS
	mov	si, di
	mov	ax, es
	mov	ds, ax
	pop	di
	pop	es
	rep movsb
	mov	ax, ss
	mov	ds, ax
	jmp	OMF_END_RECORD

; WRITE_DEPENDENCY: a COMENT of class E9h for MAKE's dependency checks: a source file's time BX,
; date DX and name (handle AX, CL characters); with CL 0 an empty E9h, which ends the list.
; Nothing is written with /q.
WRITE_DEPENDENCY:	test	word ptr ds:[OPTION_FLAGS], OPTF_NO_DEBUG_COMENTS
	jne	@@2
	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E9h
	stosb
	pop	ax
	and	cl, cl
	je	@@1
	push	ax
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	pop	ax
	call	OMF_PUT_NAME
@@1:	jmp	OMF_END_RECORD
@@2:	ret

; WRITE_SOURCE_FILE, WRITE_EXTERNAL_TYPE, WRITE_PUBLIC_TYPE, END_STRUC_MEMBERS,
; WRITE_BEGIN_SCOPE, WRITE_PREDEFINED_TYPES: Turbo Debugger's COMENT records: class E8h (a source
; file), E0h (an external's type), E1h (a public's type), E2h (a structure member), E5h (a scope
; begins), EAh (the compile parameters).
WRITE_SOURCE_FILE:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E8h
	stosb
	mov	ax, bp
	call	OMF_PUT_INDEX
	pop	ax
	and	bp, bp
	jne	@@1
	call	OMF_PUT_NAME
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	call	OMF_END_RECORD
	inc	word ptr ds:[SOURCE_FILE_INDEX_COUNT]
	mov	ax, word ptr ds:[SOURCE_FILE_INDEX_COUNT]
	ret
@@1:	call	OMF_END_RECORD
	mov	ax, bp
	ret
WRITE_EXTERNAL_TYPE:	mov	dx, ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E0h
	stosb
	mov	ax, dx
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	jmp	OMF_END_RECORD
WRITE_PUBLIC_TYPE:	mov	dx, ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E1h
	stosb
	mov	ax, dx
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	xor	al, al
	test	dh, 40h
	je	@@1
	mov	al, 28h
@@1:	stosb
	jmp	OMF_END_RECORD

; CLEAR_PENDING_RECORD: forget the object record being built ([PENDING_RECORD_TYPE] = 0).
CLEAR_PENDING_RECORD:	mov	byte ptr ds:[PENDING_RECORD_TYPE], 0
	ret

; WRITE_LINNUM_ENTRY: one line-number entry (line AX+1, offset BX:DX) for segment index SI and
; group index DI (0 for none), added to the pending LINNUM record when it is for the same segment
; and group, else in a new one.
WRITE_LINNUM_ENTRY:	inc	ax
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	BEGIN_LINNUM_RECORD
	cmp	si, word ptr ds:[PENDING_RECORD_KEY]
	jne	NEXT_LINNUM_RECORD
	cmp	di, word ptr ds:[LINNUM_GROUP_INDEX]
	jne	NEXT_LINNUM_RECORD

; LINNUM_APPEND_ENTRY: add the line entry AX, BX (BX:DX with DX not 0) to the pending LINNUM record:
; 4 bytes in a 94h record, or 6 bytes in a 95h record when DX is not 0; a record of the other kind,
; or one with no room left, is flushed and a new one begun (NEXT_LINNUM_RECORD, LINNUM_RECORD_FULL).
; On the 32-bit full-record path DI was already overwritten by the LES, so the new record gets a
; wrong group index (an original bug).
LINNUM_APPEND_ENTRY:	mov	cx, word ptr ds:[OBJ_BUFFER_USED]
	and	dx, dx
	je	@@1
	test	byte ptr ds:[PENDING_RECORD_TYPE], 1
	je	NEXT_LINNUM_RECORD
	les	di, dword ptr ds:[PENDING_RECORD_END]
	add	cx, 3FAh
	cmp	di, cx
	ja	NEXT_LINNUM_RECORD
	stosw
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	mov	word ptr ds:[PENDING_RECORD_END], di
	ret
@@1:	test	byte ptr ds:[PENDING_RECORD_TYPE], 1
	jne	NEXT_LINNUM_RECORD
	les	di, dword ptr ds:[PENDING_RECORD_END]
	add	cx, 3FCh
	cmp	di, cx
	ja	LINNUM_RECORD_FULL
	stosw
	mov	ax, bx
	stosw
	mov	word ptr ds:[PENDING_RECORD_END], di
	ret

; LINNUM_RECORD_FULL: the pending LINNUM record is full: DI reloaded with its group index
; (LINNUM_GROUP_INDEX), the record flushed and a new one begun for the same segment and group
; (NEXT_LINNUM_RECORD, BEGIN_LINNUM_RECORD).
LINNUM_RECORD_FULL:	mov	di, word ptr ds:[LINNUM_GROUP_INDEX]
; NEXT_LINNUM_RECORD: a line-number entry that does not fit the pending record (another segment SI
; or group DI, another offset size, or full): the pending record finished first
; (FLUSH_PENDING_RECORD).
NEXT_LINNUM_RECORD:	push	ax
	push	di
	call	FLUSH_PENDING_RECORD
	pop	di
	pop	ax
; BEGIN_LINNUM_RECORD: a new LINNUM record begun (94h, or 95h for an offset DX above 0FFFFh) for the
; group DI and segment SI, kept pending; then the entry AX, DX:BX into it.
BEGIN_LINNUM_RECORD:	mov	word ptr ds:[PENDING_RECORD_KEY], si
	mov	word ptr ds:[LINNUM_GROUP_INDEX], di
	push	ax
	mov	al, 94h
	and	dx, dx
	je	@@1
	or	al, 1
@@1:	mov	byte ptr ds:[PENDING_RECORD_TYPE], al
	call	OMF_BEGIN_RECORD
	mov	ax, word ptr ds:[LINNUM_GROUP_INDEX]
	call	OMF_PUT_INDEX
	mov	ax, si
	call	OMF_PUT_INDEX
	mov	word ptr ds:[PENDING_RECORD_END], di
	pop	ax
	jmp	LINNUM_APPEND_ENTRY

; FLUSH_PENDING_RECORD: the object record being built, if any (PENDING_RECORD_TYPE not 0), ended
; at PENDING_RECORD_END (OMF_END_RECORD). PENDING_RECORD_TYPE is left set; callers clear it
; (CLEAR_PENDING_RECORD) or begin a new record.
FLUSH_PENDING_RECORD:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	@@1
	les	di, dword ptr ds:[PENDING_RECORD_END]
	jmp	OMF_END_RECORD
@@1:	ret

; WRITE_HEX_BYTES, HEX_DIGIT: the hex text (handle AX, CL digits) added as CL/2 bytes to the
; pending record, which is begun as a COMENT (88h, attribute 40h, the class byte coming from the
; text) when none is pending; the record is left open. With CL below 2, HEX_BYTES_SETUP returns
; with CX 0 and nothing set up, and the LOOP then runs 65536 times (an original bug, harmless if
; ?DEBUG C text always has digits). HEX_DIGIT: AL = the value of the hex digit at DS:SI (upper or
; lower case), SI advanced.
WRITE_HEX_BYTES:	call	HEX_BYTES_SETUP
@@1:	call	HEX_DIGIT
	shl	al, 1
	shl	al, 1
	shl	al, 1
	shl	al, 1
	mov	ah, al
	call	HEX_DIGIT
	or	al, ah
	stosb
	loop	@@1
	mov	ax, ss
	mov	ds, ax
	mov	word ptr ds:[PENDING_RECORD_END], di
	ret
HEX_DIGIT:	lodsb
	cmp	al, '9'
	ja	@@1
	sub	al, '0'
	ret
@@1:	cmp	al, 'a'
	jb	@@2
	sub	al, 'a'-'A'
@@2:	sub	al, 'A'-10
	ret

; HEX_BYTES_SETUP: WRITE_HEX_BYTES's setup: CX = CL/2 (returns at once when 0), the pending record
; (a COMENT 88h with attribute 40h begun when none is pending) at ES:DI, and DS:SI = the hex text
; of the handle AX.
HEX_BYTES_SETUP:	xor	ch, ch
	shr	cx, 1
	jcxz	@@2
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	@@3
	les	di, dword ptr ds:[PENDING_RECORD_END]
@@1:	push	es
	push	di
	push	cs
	call	near ptr SMALL_HANDLE_ADDRESS
	mov	si, di
	mov	ax, es
	mov	ds, ax
	pop	di
	pop	es
@@2:	ret
@@3:	push	ax
	push	cx
	mov	al, OMF_COMENT
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	pop	cx
	pop	ax
	jmp	@@1

; WRITE_BEGIN_SCOPE: see the comment at WRITE_SOURCE_FILE, above.
WRITE_BEGIN_SCOPE:	mov	cx, ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E5h
	and	dx, dx
	je	@@1
	or	al, 10h
@@1:	stosb
	mov	ax, cx
	call	OMF_PUT_INDEX

; SCOPE_PUT_OFFSET: the shared tail of the scope records (E5h from WRITE_BEGIN_SCOPE, E7h from
; WRITE_END_SCOPE_AT): the offset BX, and DX when it is not 0, stored, and the record ended.
SCOPE_PUT_OFFSET:	mov	ax, bx
	stosw
	mov	ax, dx
; END_SCOPE_OFFSET_HIGH: the offset's high word AX stored when not 0, then the record ended
; (OMF_END_RECORD).
END_SCOPE_OFFSET_HIGH:	and	ax, ax
	je	@@1
	stosw
@@1:	jmp	OMF_END_RECORD
; WRITE_END_SCOPE_AT: Turbo Debugger's COMENT of class E7h (F7h for a 32-bit offset), a scope ends
; at the offset DX:BX.
WRITE_END_SCOPE_AT:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E7h
	and	dx, dx
	je	@@1
	or	al, 10h
@@1:	stosb
	jmp	SCOPE_PUT_OFFSET

; WRITE_STATIC_SYMBOL: Turbo Debugger's COMENT of class E6h (F6h when DX is not 0), a symbol with an
; address: the name (handle AX, CL characters), the type BP (low 12 bits), a byte 28h when BP has
; 1000h set (else 0), the group index DI (0 for none), the segment index SI and the offset BX (and
; DX when not 0).
WRITE_STATIC_SYMBOL:	push	di
	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E6h
	and	dx, dx
	je	@@1
	or	al, 10h
@@1:	stosb
	pop	ax
	call	OMF_PUT_NAME
	mov	ax, bp
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	xor	al, al
	test	bp, 1000h
	je	@@2
	mov	al, 28h
@@2:	stosb
	pop	ax
	call	OMF_PUT_INDEX
	mov	ax, si
	call	OMF_PUT_INDEX
	mov	ax, bx
	stosw
	mov	ax, dx
	and	ax, ax
	je	@@3
	stosw
@@3:	jmp	OMF_END_RECORD
; WRITE_STACK_SYMBOL: Turbo Debugger's COMENT of class E6h, a local symbol: the name AX, the type BP
; (low 12 bits), class 2 and the word BX (a stack offset, inferred).
WRITE_STACK_SYMBOL:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E6h
	stosb
	pop	ax
	call	OMF_PUT_NAME
	mov	ax, bp
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	mov	al, 2
	stosb
	mov	ax, bx
	stosw
	jmp	OMF_END_RECORD
; WRITE_TYPE_NAME: Turbo Debugger's COMENT of class E6h, a structure's or record's name
; (NOTE_STRUC_DEBUG_NAME: through entry 8 of the debug entry stream, or an object item of kind
; OBJK_TYPE_NAME): the name AX, the type BP (low 12 bits) and class 7, no value.
WRITE_TYPE_NAME:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E6h
	stosb
	pop	ax
	call	OMF_PUT_NAME
	mov	ax, bp
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	mov	al, 7
	stosb
	jmp	OMF_END_RECORD

; WRITE_PREDEFINED_TYPES: see the comment at WRITE_SOURCE_FILE, above.
WRITE_PREDEFINED_TYPES:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0EAh
	stosb
	mov	ax, 4
	stosw
	call	OMF_END_RECORD
	xor	bx, bx
@@1:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E3h
	stosb
	mov	ax, bx
	add	ax, 18h
	call	OMF_PUT_INDEX
	push	bx
	shl	bx, 1
	shl	bx, 1
	mov	si, word ptr [bx+PREDEFINED_TYPE_RECORDS]
	mov	cx, word ptr [bx+PREDEFINED_TYPE_RECORDS+2]
	rep movsb
	call	OMF_END_RECORD
	pop	bx
	inc	bx
	cmp	bx, 7
	jne	@@1
	ret

; WRITE_STRUCTURE_TYPE: Turbo Debugger's COMENT E3h type: the index BP, the name (handle AX, CL
; characters), the word BX, code 20h (a structure or record, item kind OBJK_STRUC_TYPE) and the word
; DX. Called through SI by OBJ_WRITE_DEBUG, which loads this routine's offset, after the type's
; member records (WRITE_RECORD_FIELD, WRITE_STRUC_MEMBER, END_STRUC_MEMBERS); the routines after it
; write the other kinds.
WRITE_STRUCTURE_TYPE:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E3h
	stosb
	mov	ax, bp
	call	OMF_PUT_INDEX
	pop	ax
	call	OMF_PUT_NAME
	mov	ax, bx
	stosw
	mov	al, 20h
	stosb
	mov	ax, dx
	stosw
	jmp	OMF_END_RECORD
; WRITE_UNION_TYPE: a COMENT E3h type for a union (item kind OBJK_UNION_TYPE; WRITE_STRUCTURE_TYPE's
; code 20h is a structure's): the index BP, the name AX, the word BX, code 21h and the word DX.
WRITE_UNION_TYPE:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E3h
	stosb
	mov	ax, bp
	call	OMF_PUT_INDEX
	pop	ax
	call	OMF_PUT_NAME
	mov	ax, bx
	stosw
	mov	al, 21h	; (*1)
	stosb
	mov	ax, dx
	stosw
	jmp	OMF_END_RECORD
; WRITE_NEAR_PTR_TYPE: a COMENT E3h type for a near pointer (item kind OBJK_NEAR_PTR_TYPE): index
; BP, no name, size 2, code 15h, to the type BX.
WRITE_NEAR_PTR_TYPE:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E3h
	stosb
	mov	ax, bp
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	mov	ax, 2
	stosw
	mov	al, 15h
	stosb
	mov	ax, bx
; END_PTR_TYPE_RECORD: the type index AX (low 12 bits) and a zero byte stored, and the type record
; ended.
END_PTR_TYPE_RECORD:	and	ah, 0Fh
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	jmp	OMF_END_RECORD
; WRITE_FAR_PTR_TYPE: a COMENT E3h type for a far pointer (item kind OBJK_FAR_PTR_TYPE): index BP,
; no name, size 4, code 16h, to the type BX.
WRITE_FAR_PTR_TYPE:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E3h
	stosb
	mov	ax, bp
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	mov	ax, 4
	stosw
	mov	al, 16h
	stosb
	mov	ax, bx
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	jmp	OMF_END_RECORD
; WRITE_NEAR32_PTR_TYPE: a COMENT E3h type for a 32-bit near pointer (NEW_OBJ_NEAR32_PTR_TYPE's item
; kind OBJK_NEAR32_PTR_TYPE): index BP, no name, size 4, code 18h, to the type BX.
WRITE_NEAR32_PTR_TYPE:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E3h
	stosb
	mov	ax, bp
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	mov	ax, 4
	stosw
	mov	al, 18h
	stosb
	mov	ax, bx
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	jmp	OMF_END_RECORD
; WRITE_FAR32_PTR_TYPE: a COMENT E3h type for a 32-bit far pointer (item kind OBJK_FAR32_PTR_TYPE):
; index BP, no name, size 6, code 19h, to the type BX.
WRITE_FAR32_PTR_TYPE:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E3h
	stosb
	mov	ax, bp
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	mov	ax, 6
	stosw
	mov	al, 19h
	stosb
	mov	ax, bx
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	jmp	OMF_END_RECORD
; WRITE_ARRAY_TYPE: a COMENT E3h type for an array (item kind OBJK_ARRAY_TYPE): index BP, no name,
; the count AX, then code 1Ah and the type BX, or for a count above 0FFFFh code 1Bh, the high word
; DX and BX.
WRITE_ARRAY_TYPE:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E3h
	stosb
	mov	ax, bp
	call	OMF_PUT_INDEX
	xor	al, al
	stosb
	pop	ax
	stosw
	and	dx, dx
	jne	@@1
	mov	al, 1Ah
	stosb
	mov	ax, bx
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	jmp	OMF_END_RECORD
@@1:	mov	al, 1Bh
	stosb
	mov	ax, dx
	stosw
	mov	ax, bx
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	jmp	OMF_END_RECORD

; WRITE_RECORD_FIELD, WRITE_STRUC_MEMBER: a record's field, or a structure's member, in the
; structure-member records being built (COMENT E2h).
WRITE_RECORD_FIELD:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	@@3
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]
	mov	si, word ptr ds:[OBJ_BUFFER_USED]
	xor	ch, ch
	sub	si, cx
	add	si, 3FCh
	cmp	di, si
	ja	@@2
	push	ax
	mov	al, bl
	mov	word ptr ds:[PENDING_RECORD_KEY], di
	stosb
	pop	ax
	call	OMF_PUT_NAME
	mov	ax, bp
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	mov	word ptr ds:[PENDING_RECORD_END], di
	ret
@@2:	les	di, dword ptr ds:[PENDING_RECORD_END]
	push	ax
	push	cx
	call	OMF_END_RECORD
	pop	cx
	pop	ax
@@3:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E2h
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al
	stosb
	pop	ax
	mov	word ptr ds:[PENDING_RECORD_END], di
	jmp	@@1
WRITE_STRUC_MEMBER:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	@@3
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]
	mov	si, word ptr ds:[OBJ_BUFFER_USED]
	xor	ch, ch
	sub	si, cx
	add	si, 3F6h
	cmp	di, si
	ja	@@2
	push	ax
	mov	al, 40h
	stosb
	mov	ax, bx
	stosw
	mov	ax, dx
	stosw
	mov	word ptr ds:[PENDING_RECORD_KEY], di
	xor	al, al
	stosb
	pop	ax
	call	OMF_PUT_NAME
	mov	ax, bp
	and	ah, 0Fh
	call	OMF_PUT_INDEX
	mov	word ptr ds:[PENDING_RECORD_END], di
	ret
@@2:	les	di, dword ptr ds:[PENDING_RECORD_END]
	push	ax
	push	cx
	call	OMF_END_RECORD
	pop	cx
	pop	ax
@@3:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E2h
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al
	stosb
	pop	ax
	mov	word ptr ds:[PENDING_RECORD_END], di
	jmp	@@1

; END_STRUC_MEMBERS: the pending structure-member record (COMENT E2h) ended, its last member
; marked (80h on the flag byte at PENDING_RECORD_KEY); an empty one is begun first when none is
; pending.
END_STRUC_MEMBERS:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	@@2
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]
	mov	si, word ptr ds:[PENDING_RECORD_KEY]
	or	byte ptr es:[si], 80h
	jmp	OMF_END_RECORD
@@2:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0E2h
	stosb
	mov	word ptr ds:[PENDING_RECORD_KEY], di
	mov	al, 40h
	stosb
	xor	ax, ax
	stosw
	stosw
	mov	word ptr ds:[PENDING_RECORD_END], di
	jmp	@@1

; WRITE_GRPDEF, WRITE_GROUP_MEMBER: a group's name (LNAMES) and its GRPDEF record, and each
; segment in it.
WRITE_GRPDEF:	push	ax
	mov	al, OMF_LNAMES
	call	OMF_BEGIN_RECORD
	pop	ax
	call	OMF_PUT_NAME
	inc	word ptr ds:[LNAMES_INDEX_COUNT]
	call	OMF_END_RECORD
	mov	al, OMF_GRPDEF
	call	OMF_BEGIN_RECORD
	mov	ax, word ptr ds:[LNAMES_INDEX_COUNT]
	call	OMF_PUT_INDEX
	mov	word ptr ds:[PENDING_RECORD_END], di
	inc	word ptr ds:[GROUP_INDEX_COUNT]
	mov	ax, word ptr ds:[GROUP_INDEX_COUNT]
	ret
WRITE_GROUP_MEMBER:	les	di, dword ptr ds:[PENDING_RECORD_END]
	mov	cx, ax
	mov	al, 0FFh
	stosb
	mov	ax, cx
	call	OMF_PUT_INDEX
	mov	word ptr ds:[PENDING_RECORD_END], di
	ret

; END_GROUP_RECORD: the GRPDEF record ended.
END_GROUP_RECORD:	les	di, dword ptr ds:[PENDING_RECORD_END]
	jmp	OMF_END_RECORD

; WRITE_LNAMES_SEGDEF: a segment's LNAMES record (its name, handle AX, CL characters, and its
; class, handle SI, DH characters; DH 0 gives class name index 1, the empty name), then its SEGDEF
; record; returns AX = the segment's index (SEGMENT_INDEX_COUNT). DL is the ACBP byte and DI:BP
; the size (DI low): 99h with a 32-bit length when BP is not 0, except a size of exactly 10000h,
; which sets the B bit in a 98h record. An absolute segment (alignment 0) gets the frame BX and
; offset 0 and never an access byte. For other segments with /op (OPTF_PHAR_LAP), ACBP bit 0
; is cleared, and BL is added as an access byte when it has 4 set (the 4 is cleared for a USE16
; segment). The overlay name index is 1. Called by OBJ_WRITE_SEGMENT.
WRITE_LNAMES_SEGDEF:	mov	word ptr ds:[SEGDEF_SIZE_LOW], di
	push	ax
	mov	al, OMF_LNAMES
	call	OMF_BEGIN_RECORD
	pop	ax
	call	OMF_PUT_NAME
	inc	word ptr ds:[LNAMES_INDEX_COUNT]
	mov	ax, word ptr ds:[LNAMES_INDEX_COUNT]
	mov	word ptr ds:[SEGDEF_NAME_INDEX], ax
	mov	ax, si
	or	dh, dh
	jne	@@1
	mov	ax, 1
	jmp	short @@2
@@1:	mov	cl, dh
	xor	ch, ch
	call	OMF_PUT_NAME
	inc	word ptr ds:[LNAMES_INDEX_COUNT]
	mov	ax, word ptr ds:[LNAMES_INDEX_COUNT]
@@2:	mov	word ptr ds:[SEGDEF_CLASS_INDEX], ax
	call	OMF_END_RECORD
	xor	dh, dh
	mov	si, word ptr ds:[SEGDEF_SIZE_LOW]
	or	si, si
	jne	@@3
	cmp	bp, 1
	jne	@@3
	or	dl, 2
	jmp	short @@4
@@3:	or	bp, bp
	je	@@4
	mov	dh, 1
@@4:	mov	al, 98h
	or	al, dh
	call	OMF_BEGIN_RECORD
	mov	al, dl
	test	al, 0E0h
	jne	@@5
	stosb
	mov	ax, bx
	stosw
	xor	al, al
	stosb
	xor	bl, bl
	jmp	short @@7
@@5:	test	word ptr ds:[OPTION_FLAGS], OPTF_PHAR_LAP
	je	@@6
	and	al, 0FEh
@@6:	stosb
@@7:	mov	ax, si
	stosw
	or	dh, dh
	je	@@8
	mov	ax, bp
	stosw
@@8:	mov	ax, word ptr ds:[SEGDEF_NAME_INDEX]
	call	OMF_PUT_INDEX
	mov	ax, word ptr ds:[SEGDEF_CLASS_INDEX]
	call	OMF_PUT_INDEX
	mov	ax, 1
	call	OMF_PUT_INDEX
	test	word ptr ds:[OPTION_FLAGS], OPTF_PHAR_LAP
	je	@@10
	test	bl, 4
	je	@@10
	mov	al, bl
	test	dl, 1
	jne	@@9
	and	al, 0FBh
@@9:	stosb
@@10:	call	OMF_END_RECORD
	inc	word ptr ds:[SEGMENT_INDEX_COUNT]
	mov	ax, word ptr ds:[SEGMENT_INDEX_COUNT]
	ret

; END_EXTDEF, CLEAR_BEFORE_COMDEF: no record pending (PENDING_RECORD_TYPE cleared; nothing is
; written). END_EXTDEF lets the next WRITE_EXTDEF begin a new EXTDEF record. CLEAR_BEFORE_COMDEF,
; sitting before WRITE_COMDEF, is called once while the object file is written, after the
; externals' EXTDEF record is flushed and before the COMDEF records (OBJ_WRITE_VIRTUAL_SEGMENT,
; OBJ_WRITE_COMM), so that WRITE_COMDEF begins a new record.
END_EXTDEF:	mov	byte ptr ds:[PENDING_RECORD_TYPE], 0
	ret

; WRITE_EXTDEF: an external (its name, handle AX, CL characters, and type index 0) added to the
; pending EXTDEF record (8Ch), a new one begun when none is pending or it is full; the record is
; left open. Returns AX = the external's index (EXTERNAL_INDEX_COUNT).
WRITE_EXTDEF:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	@@3
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]
	xor	ch, ch
	mov	si, word ptr ds:[OBJ_BUFFER_USED]
	sub	si, cx
	add	si, 3FEh
	cmp	di, si
	ja	@@2
	call	OMF_PUT_NAME
	xor	al, al
	stosb
	mov	word ptr ds:[PENDING_RECORD_END], di
	inc	word ptr ds:[EXTERNAL_INDEX_COUNT]
	mov	ax, word ptr ds:[EXTERNAL_INDEX_COUNT]
	ret
@@2:	push	ax
	push	cx
	call	OMF_END_RECORD
	pop	cx
	pop	ax
@@3:	push	ax
	mov	al, OMF_EXTDEF
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al
	call	OMF_BEGIN_RECORD
	pop	ax
	mov	word ptr ds:[PENDING_RECORD_END], di
	jmp	@@1
CLEAR_BEFORE_COMDEF:	mov	byte ptr ds:[PENDING_RECORD_TYPE], 0
	ret

; WRITE_COMDEF: a communal's entry added to the pending COMDEF record (B0h; a new one begun when
; none is pending or it is full): the name (handle AX, CL characters), type index 0, a data type
; by CH and the lengths; returns AX = its index (EXTERNAL_INDEX_COUNT, shared with EXTDEF). SI is
; the size's low word and DI its high word, and DX:BX the count (DX high). CH 0 (near, 62h): one
; length, the size times the count (FAR_MUL_32_RESULT_OBJ); CH 1 (far, 61h): the count, then the
; element size; any other CH (2 from OBJ_WRITE_VIRTUAL_SEGMENT): the data type BL and the size as
; the length. A length is one byte up to 80h, else 81h and a word, or 88h and a doubleword. Called
; by OBJ_WRITE_COMM and OBJ_WRITE_VIRTUAL_SEGMENT.
WRITE_COMDEF:	mov	byte ptr ds:[COMDEF_DATA_TYPE], ch
	mov	word ptr ds:[COMDEF_LENGTH], si
	mov	word ptr ds:[COMDEF_LENGTH+2], di
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	@@5
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]
	xor	ch, ch
	mov	si, word ptr ds:[OBJ_BUFFER_USED]
	sub	si, cx
	add	si, 3F3h
	cmp	di, si
	ja	@@4
	call	OMF_PUT_NAME
	xor	al, al
	stosb
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 0
	mov	al, 62h
	je	@@2
	dec	al
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 1
	je	@@2
	mov	al, bl
@@2:	stosb
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 0
	je	@@6
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 1
	je	@@3
	mov	ax, word ptr ds:[COMDEF_LENGTH]
	mov	dx, word ptr ds:[COMDEF_LENGTH+2]
	jmp	short @@7
@@3:	mov	ax, bx
	call	@@9
	mov	ax, word ptr ds:[COMDEF_LENGTH]
	mov	dx, word ptr ds:[COMDEF_LENGTH+2]
	call	@@9
	jmp	short @@8
@@4:	push	ax
	push	cx
	call	OMF_END_RECORD
	pop	cx
	pop	ax
@@5:	push	ax
	mov	al, OMF_COMDEF
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al
	call	OMF_BEGIN_RECORD
	pop	ax
	mov	word ptr ds:[PENDING_RECORD_END], di
	jmp	@@1
@@6:	push	di
	mov	si, word ptr ds:[COMDEF_LENGTH]
	mov	di, word ptr ds:[COMDEF_LENGTH+2]
	mov	cx, dx
	call	far ptr FAR_MUL_32_RESULT_OBJ
	pop	di
	mov	dx, cx
	mov	ax, bx
@@7:	call	@@9
@@8:	mov	word ptr ds:[PENDING_RECORD_END], di
	inc	word ptr ds:[EXTERNAL_INDEX_COUNT]
	mov	ax, word ptr ds:[EXTERNAL_INDEX_COUNT]
	ret
@@9:	and	dx, dx
	jne	@@11
	cmp	ax, 80h
	ja	@@10
	stosb
	ret
@@10:	mov	dx, ax
	mov	al, 81h
	stosb
	mov	ax, dx
	stosw
	ret
@@11:	push	ax
	mov	al, 88h
	stosb
	pop	ax
	stosw
	mov	ax, dx
	stosw
	ret

; WRITE_EXPDEF: a COMENT of class A0h, subtype 2 (EXPDEF): an export, for PUBLICDLL.
WRITE_EXPDEF:	push	ax
	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	mov	al, 40h
	stosb
	mov	al, 0A0h
	stosb
	mov	ax, 2
	stosw
	pop	ax
	call	OMF_PUT_NAME
	xor	al, al
	stosb
	jmp	OMF_END_RECORD

; WRITE_PUBDEF: a public's PUBDEF record (90h, 91h when DX is not 0), one public per record: the
; group index DI, the segment index SI (with a frame word 0 when SI is 0), the name (handle AX, CL
; characters), the offset BX (and DX when not 0) and type index 0.
WRITE_PUBDEF:	push	ax
	push	di
	mov	al, 90h

; WRITE_PUBDEF_RECORD: a PUBDEF-shaped record of type AL (+1 for 32-bit offsets).
WRITE_PUBDEF_RECORD:	or	dx, dx
	je	@@1
	or	al, 1
@@1:	call	OMF_BEGIN_RECORD
	pop	ax
	call	OMF_PUT_INDEX
	mov	ax, si
	call	OMF_PUT_INDEX
	or	ax, ax
	jne	@@2
	stosw
@@2:	pop	ax
	call	OMF_PUT_NAME
	mov	ax, bx
	stosw
	or	dx, dx
	je	@@3
	mov	ax, dx
	stosw
@@3:	xor	al, al
	stosb
	jmp	OMF_END_RECORD

; WRITE_LPUBDEF: WRITE_PUBDEF's body as record B6h.
WRITE_LPUBDEF:	push	ax
	push	di
	mov	al, OMF_LPUBDEF
	jmp	WRITE_PUBDEF_RECORD

; WRITE_LIDATA_BEGIN: an LIDATA record begun (A2h, or A3h when CL is 1, kept in OMF_RECORD_32BIT
; for its repeat counts): segment index DX, offset BX, AX the high word (written only in an A3h
; record).
WRITE_LIDATA_BEGIN:	mov	byte ptr ds:[OMF_RECORD_32BIT], cl
	mov	si, ax
	push	es
	mov	word ptr ds:[DATA_RECORD_SEGMENT], dx
	mov	al, 0A2h
	or	al, cl
	call	OMF_BEGIN_RECORD
	mov	ax, dx

; LIDATA_HEADER: an LIDATA record's segment index and offset (32-bit with CL).
LIDATA_HEADER:	call	OMF_PUT_INDEX
	mov	ax, bx
	stosw
	and	cl, cl
	je	@@1
	mov	ax, si
	stosw
@@1:	mov	word ptr ds:[DATA_RECORD_START], di
	mov	word ptr ds:[PENDING_RECORD_END], di
	pop	es
	ret

; WRITE_LIDATA_REPEAT: see the comment at WRITE_LIDATA_BYTES, below.
WRITE_LIDATA_REPEAT:	mov	bx, es
	les	di, dword ptr ds:[PENDING_RECORD_END]
	stosw
	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0
	je	@@1
	mov	ax, dx
	stosw
@@1:	mov	ax, cx
	stosw
	mov	word ptr ds:[PENDING_RECORD_END], di
	mov	es, bx
	ret

; WRITE_LIDATA_BYTES, WRITE_LIDATA_ZEROS, END_LIDATA_RECORD: an LIDATA record's parts: a block
; repeated once (count 1, no nested blocks) of CL data bytes copied from ES:SI, or of CL zeros;
; and the record's end.
WRITE_LIDATA_BYTES:	mov	dx, ds
	mov	bx, es
	les	di, dword ptr ds:[PENDING_RECORD_END]
	mov	ds, bx
	mov	ax, 1
	stosw
	xor	ax, ax
	cmp	byte ptr ss:[OMF_RECORD_32BIT], 0
	je	@@1
	stosw
@@1:	stosw
	mov	al, cl
	stosb
	rep movsb
	mov	ds, dx
	mov	word ptr ds:[PENDING_RECORD_END], di
	mov	es, bx
	ret
WRITE_LIDATA_ZEROS:	mov	bx, es
	les	di, dword ptr ds:[PENDING_RECORD_END]
	mov	ax, 1
	stosw
	xor	ax, ax
	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0
	je	@@1
	stosw
@@1:	stosw
	mov	al, cl
	stosb
	xor	al, al
	rep stosb
	mov	word ptr ds:[PENDING_RECORD_END], di
	mov	es, bx
	ret
END_LIDATA_RECORD:	push	es
	les	di, dword ptr ds:[PENDING_RECORD_END]
	call	OMF_END_RECORD
	pop	es
	ret

; WRITE_LEDATA_BEGIN, LEDATA_PUT_BYTES, WRITE_LEDATA_END: an LEDATA record (A0h, A1h for a 32-bit
; offset): the segment index and offset, the CX data bytes, its end.
WRITE_LEDATA_BEGIN:	mov	word ptr ds:[DATA_RECORD_SEGMENT], dx
	mov	si, ax
	xor	cl, cl
	and	si, si
	je	@@1
	or	cl, 1
@@1:	mov	al, 0A0h
	or	al, cl
	call	OMF_BEGIN_RECORD
	mov	ax, word ptr ds:[DATA_RECORD_SEGMENT]
	call	OMF_PUT_INDEX
	mov	ax, bx
	stosw
	and	cl, cl
	je	@@2
	mov	ax, si
	stosw
@@2:	mov	word ptr ds:[DATA_RECORD_START], di
	ret
LEDATA_PUT_BYTES:	add	di, word ptr ss:[DATA_RECORD_START]
	rep movsb
	ret
WRITE_LEDATA_END:	add	di, word ptr ds:[DATA_RECORD_START]
	jmp	OMF_END_RECORD

; LIDATA_HEADER_SIZES: BX, AX = a repeat block's header sizes (5 and 4, or 7 and 6 with 32-bit
; counts).
LIDATA_HEADER_SIZES:	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0
	jne	@@1
	mov	bx, 5
	mov	ax, 4
	ret
@@1:	mov	bx, 7
	mov	ax, 6
	ret

; WRITE_FIXUP: one fixup subrecord added to the pending FIXUPP record (9Ch, 9Dh when DL bit 0 is
; set; a new record is begun when none is pending or the pending one is of the other kind). BX is
; the data record offset, and DL's other bits are ORed with BH and 80h into the LOCAT high byte;
; CL and CH are the frame and target methods, SI and DI the frame and target indexes. When CL = CH
; and SI = DI the frame is method 5 (FIXDAT 54h or CH, no frame index); otherwise FIXDAT is CL shl
; 4 or CH or 4, followed by SI; then the target index DI, with no displacement. When the record is
; then past OBJ_BUFFER_USED + 3F6h it is ended and PENDING_RECORD_TYPE cleared.
WRITE_FIXUP:	push	di
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0
	je	@@11
	mov	al, dl
	xor	al, byte ptr ds:[PENDING_RECORD_TYPE]
	and	al, 1
	jne	@@10
	les	di, dword ptr ds:[PENDING_RECORD_END]
@@1:	and	dl, 0FEh
	or	bh, 80h
	or	bh, dl
	mov	ax, bx
	xchg	al, ah
	stosw
	pop	bx
	cmp	cl, ch
	jne	@@2
	cmp	si, bx
	je	@@5
@@2:	mov	al, cl
	mov	cl, 4
	shl	al, cl
	or	al, ch
	or	al, 4
	stosb
	mov	ax, si
	cmp	ax, 7Fh
	ja	@@3
	stosb
	jmp	short @@4
@@3:	or	ah, 80h
	xchg	ah, al
	stosw
@@4:	jmp	short @@6
@@5:	mov	al, ch
	or	al, 54h
	stosb
@@6:	mov	ax, bx
	cmp	ax, 7Fh
	ja	@@7
	stosb
	jmp	short @@8
@@7:	or	ah, 80h
	xchg	ah, al
	stosw
@@8:	mov	word ptr ds:[PENDING_RECORD_END], di
	mov	ax, word ptr ds:[OBJ_BUFFER_USED]
	add	ax, 3F6h
	cmp	di, ax
	ja	@@9
	ret
@@9:	call	FLUSH_PENDING_RECORD
	jmp	CLEAR_PENDING_RECORD
@@10:	push	cx
	push	si
	push	bx
	push	dx
	call	FLUSH_PENDING_RECORD
	pop	dx
	pop	bx
	pop	si
	pop	cx
@@11:	mov	al, 9Ch
	mov	ah, dl
	and	ah, 1
	or	al, ah
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al
	call	OMF_BEGIN_RECORD
	jmp	@@1

; WRITE_TRANSLATOR: a COMENT record (class 0) of the zero-ended text at SI.
WRITE_TRANSLATOR:	mov	al, OMF_COMENT
	call	OMF_BEGIN_RECORD
	xor	ax, ax
	stosw
@@1:	lodsb
	or	al, al
	je	@@2
	stosb
	jmp	@@1
@@2:	jmp	short OMF_END_RECORD

; WRITE_MODEND: the MODEND record (8Ah, 8Bh with a 32-bit offset): AL the module type (0, or
; a main module with its start address: frame and target methods CL, CH, indexes SI, DI, offset
; DX:BX).
WRITE_MODEND:	push	di
	push	ax
	mov	byte ptr ds:[OMF_RECORD_32BIT], 0
	or	al, al
	je	@@1
	or	dx, dx
	je	@@1
	mov	byte ptr ds:[OMF_RECORD_32BIT], 1
@@1:	mov	al, 8Ah
	or	al, byte ptr ds:[OMF_RECORD_32BIT]
	call	OMF_BEGIN_RECORD
	pop	ax
	or	al, al
	stosb
	je	@@2
	mov	al, cl
	mov	cl, 4
	shl	al, cl
	or	al, ch
	stosb
	mov	ax, si
	call	OMF_PUT_INDEX
	pop	ax
	call	OMF_PUT_INDEX
	mov	ax, bx
	stosw
	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0
	je	@@3
	mov	ax, dx
	stosw
	jmp	short @@3
@@2:	pop	ax
@@3:	jmp	short OMF_END_RECORD

; FATAL_OBJ_WRITE: the object file could not be written (fatal 6).
FATAL_OBJ_WRITE:	mov	byte ptr ds:[FATAL_ERROR_CODE], 6
	stc
	mov	sp, word ptr ds:[FATAL_EXIT_SP]
	retf

; OMF_END_RECORD: finish the record in the buffer ES that starts at OBJ_BUFFER_USED and ends at
; DI: its length, then its checksum; then OBJ_BUFFER_USED = the new end, or, when that is past
; OBJ_BUFFER_SIZE - 404h, the buffer is written to the object file (FLUSH_OBJ_BUFFER).
; PENDING_RECORD_TYPE is not changed.
OMF_END_RECORD:	push	bx
	push	si
	mov	bx, word ptr ds:[OBJ_BUFFER_USED]
	mov	ax, di
	sub	ax, 2
	sub	ax, bx
	mov	word ptr es:[bx+OMFR_LENGTH], ax
	mov	cx, di
	mov	si, word ptr ds:[OBJ_BUFFER_USED]
	sub	cx, si
	mov	bx, ds
	mov	ax, es
	mov	ds, ax
	xor	ax, ax
@@1:	lodsb
	add	ah, al
	loop	@@1
	mov	ds, bx
	mov	al, ah
	neg	al
	stosb
	pop	si
	pop	bx
	mov	ax, word ptr ds:[OBJ_BUFFER_SIZE]
	sub	ax, 404h
	cmp	di, ax
	ja	FLUSH_OBJ_BUFFER
	mov	word ptr ds:[OBJ_BUFFER_USED], di
	ret

; FLUSH_OBJ_BUFFER: the record buffer (DI bytes at ES) written to the object file.
FLUSH_OBJ_BUFFER:	push	bx
	push	si
	push	dx
	mov	cx, di
	mov	ax, es
	xor	dx, dx
	mov	bx, word ptr ds:[OBJ_FILE_HANDLE]
	push	cs
	call	DOS_WRITE
	pop	dx
	pop	si
	pop	bx
	jae	@@1
	jmp	FATAL_OBJ_WRITE
@@1:	mov	word ptr ds:[OBJ_BUFFER_USED], 0
	ret

; OMF_PUT_INDEX: an OMF index AX at ES:DI: one byte below 80h, else two with 80h set.
OMF_PUT_INDEX:	cmp	ax, 7Fh
	ja	@@1
	stosb
	ret
@@1:	or	ah, 80h
	xchg	ah, al
	stosw
	ret

; OMF_PUT_NAME: a name (its handle AX, CL characters, 63 at most) as a counted name into the
; record at ES:DI.
OMF_PUT_NAME:	push	si
	push	ds
	push	es
	xchg	si, di
	cmp	cl, 3Fh
	jb	@@1
	mov	cl, 3Fh
@@1:	push	cs
	call	near ptr SMALL_HANDLE_ADDRESS
	push	es
	pop	ds
	pop	es
	xchg	di, si
	xor	ch, ch
	mov	al, cl
	stosb
	rep movsb
	pop	ds
	pop	si
	ret

; OMF_BEGIN_RECORD: start an object record of type AL in the record buffer
; (PENDING_RECORD_END+2:[OBJ_BUFFER_USED]), leaving room for its length.
OMF_BEGIN_RECORD:	mov	es, word ptr ds:[PENDING_RECORD_END+2]
	mov	di, word ptr ds:[OBJ_BUFFER_USED]
	stosb
	add	di, 2
	ret
SEG2	ends

	end
