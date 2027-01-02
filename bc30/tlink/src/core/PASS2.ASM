; PASS2.ASM: the object records in the second pass: data goes in the image with its fixups applied; line numbers and
; the debug information of the modules are written.
	include	LINKER.INC

PNM_MODULE_FLAGS	equ	-2	; the compiler's two bytes of the current module (MD_COMPILER_FLAGS) with bit 7 cleared, stored as DM_FLAGS
PNM_FILE_NAME	equ	-82h	; 80h-byte counted string: the input file's base name from INPUT_FILE_NAME, upper-cased, looked up with DEBUG_NAME_LOOKUP
P2E5_SEGMENT	equ	-2	; the scope's segment: OMF segment index, or the segment entry of the external it names
P2E5_OFFSET	equ	-4	; 0, or the external's offset (SY_OFFSET); when not 0 it becomes DEBUG_SEGMENT_BASE
P2E5_SCOPE	equ	-6	; offset of the new 16h-byte scope record on the scope stack (SCOPE_STACK_TOP); its +8 gets the record's word
P2E5_FROM_SYMBOL	equ	-8	; byte: FFh when the segment came from an external, so it is already an entry and LINNUM_LAST_SEGMENT is reset
SDR_BASE_LOW	equ	-2	; AX on entry: low word of the offset added to the record's offset; callers pass the symbol's SY_OFFSET or the segment's SG_OFFSET
SDR_BASE_HIGH	equ	-4	; high word of that offset: SG_OFFSET_HI of the segment entry
E6_RECORD_PTR	equ	-2	; the place in the E6h record, while SI is used

CODE_BEGIN
FORMAT_16	db	'%s:%x', 0
FORMAT_32	db	'%s:%x%x', 0
; P2_NEW_MODULE: (THEADR2, debug information only) count the module (DEBUG_MODULES_COUNT) and
; start its debug record (DEBUG_MODULE_REC): its name number (the THEADR name, also kept in MODULE_NAME_ENTRY;
; for an object-file module the object file's name without path and its last 4 characters, the
; extension, upper-cased), source file and correlation counts and indexes, flags; then reset the
; per-module debug counters.
P2_NEW_MODULE:	push	bp
	mov	bp, sp
	sub	sp, 82h
	inc	word ptr ds:[DEBUG_MODULES_COUNT]
	push	ds
	pop	es
	mov	di, DEBUG_MOD_SYMBOL_INDEX-4
	mov	cx, 10h
	xor	ax, ax
	rep	stosb
	mov	si, word ptr ds:[MODULE_NAME]
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>
	pop	si
	add	si, 2
	xor	ax, ax
	call	DEBUG_NAME_LOOKUP
	mov	word ptr ds:[MODULE_NAME_ENTRY], ax
	cmp	byte ptr ds:[MODULE_ORIGIN], 1
	jae	@@5
	push	ds
	pop	es
	mov	di, INPUT_FILE_NAME
	mov	si, di
	xor	al, al
	mov	cx, 0FFFFh
	repne	scasb
	sub	di, 5
	xor	cx, cx
@@1:	cmp	si, di
	je	@@2
	mov	al, byte ptr es:[di-1]
	cmp	al, 5Ch
	je	@@2
	cmp	al, 3Ah
	je	@@2
	cmp	al, 2Fh
	je	@@2
	dec	di
	inc	cx
	jmp	@@1
@@2:	mov	si, di
	mov	ax, es
	mov	ds, ax
	mov	ax, ss
	mov	es, ax
	lea	di, [bp+PNM_FILE_NAME]
	push	es
	push	di
	mov	al, cl
	stosb
@@3:	lodsb
	cmp	al, 61h
	jb	@@4
	cmp	al, 7Ah
	ja	@@4
	sub	al, 20h
@@4:	stosb
	dec	cl
	jne	@@3
	pop	si
	pop	es
	mov	ds, word ptr TABLES_SEGMENT
	xor	ax, ax
	call	DEBUG_NAME_LOOKUP
@@5:	mov	di, DEBUG_MOD_SYMBOL_INDEX-4
	mov	word ptr [di], ax
	mov	si, MODULE_NAME
	xor	ax, ax
	mov	bx, ax
	mov	cx, ax
	mov	dx, ax
	mov	word ptr [bp+PNM_MODULE_FLAGS], ax
	cmp	byte ptr [si+MD_DEBUG_KIND], 0
	je	@@8
	mov	ax, word ptr [si+MD_SOURCE_FILES]
	and	ax, ax
	je	@@6
	mov	bx, word ptr ds:[DEBUG_SOURCE_FILES_COUNT]
	inc	bx
@@6:	mov	cx, word ptr [si+MD_CORRELATIONS]
	jcxz	@@7
	mov	dx, word ptr ds:[DEBUG_CORRELATIONS_COUNT]
	inc	dx
@@7:	push	ax
	mov	ax, word ptr [si+MD_COMPILER_FLAGS]
	mov	word ptr [bp+PNM_MODULE_FLAGS], ax
	pop	ax
	and	word ptr [bp+PNM_MODULE_FLAGS], 0FF7Fh
@@8:	mov	word ptr [di+DM_SOURCE_COUNT], ax
	mov	word ptr [di+DM_SOURCE_INDEX], bx
	mov	word ptr [di+DM_CORREL_COUNT], cx
	mov	word ptr [di+DM_CORREL_INDEX], dx
	mov	ax, word ptr [bp+PNM_MODULE_FLAGS]
	mov	word ptr [di+DM_FLAGS], ax
	mov	ax, word ptr ds:[DEBUG_CLASSES_COUNT]
	inc	ax
	mov	word ptr ds:[DEBUG_MODEXT_RECORD+4], ax
	mov	ax, word ptr ds:[DEBUG_OVERLOADS_COUNT]
	inc	ax
	mov	word ptr ds:[DEBUG_MODEXT_RECORD], ax
	mov	ax, word ptr ds:[DEBUG_MEMBERS_COUNT]
	inc	ax
	mov	word ptr ds:[MEMBER_LIST_INDEX], ax
	mov	ax, word ptr ds:[DEBUG_SOURCE_FILES_COUNT]
	mov	word ptr ds:[MODULE_SOURCE_BASE], ax
	xor	ax, ax
	mov	word ptr ds:[CORRELATION_FILL], ax
	mov	word ptr ds:[CORRELATION_COUNT], ax
	mov	word ptr ds:[CORRELATION_INDEX_FILL], ax
	mov	word ptr ds:[LOCAL_SYMBOLS_FILL], ax
	mov	word ptr ds:[LOCAL_SYMBOL_COUNT], ax
	mov	word ptr ds:[LOCAL_LIST_FILL], ax
	mov	word ptr ds:[SCOPE_STACK_TOP], ax
	mov	word ptr ds:[DEBUG_SCOPE_DEPTH], ax
	mov	word ptr ds:[MODULE_FIRST_SYMBOL], ax
	dec	ax
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], ax
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], ax
	mov	word ptr ds:[CURRENT_SOURCE_FILE], ax
	mov	sp, bp
	pop	bp
	ret
; THEADR2_START: THEADR and LHEADR, pass 2: as THEADR_START.
THEADR2_START:
ifdef	IDE
	OUTCALL	NO_ACTION
endif
	mov	word ptr ds:[MODULE_RECORD_POS], 0
	mov	word ptr ds:[MODULE_RECORD_POS+2], 0
THEADR2:	cmp	byte ptr ds:[MODULE_NESTING], 0
	je	@@1
	mov	si, word ptr ds:[RECORD_END]
	jmp	LEAVE_REST_OF_RECORD
@@1:	dec	byte ptr ds:[MODULE_NESTING]
	mov	si, word ptr ds:[CURRENT_MODULE]
	mov	word ptr ds:[PASS2_MODULE], si
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]
	mov	bh, 0
	mov	cx, word ptr cs:MODULE_ENTRY_SIZES[bx]
	mov	ax, size MODULE_ENTRY
	sub	ax, cx
	add	word ptr ds:[CURRENT_MODULE], cx
	push	si
	mov	si, MODULE_POOLS
	mov	si, word ptr [si+2]
	cmp	word ptr ds:[CURRENT_MODULE], si
	pop	si
	jb	@@2
	jmp	@@10
@@2:	cmp	word ptr es:[si+MD_LINK_ORDER], 2
	jb	@@5
	mov	di, MODULE_NAME
	push	es
	push	ds
	pop	es
	pop	ds
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	xchg	ax, cx
	rep	stosb
	push	es
	push	ds
	pop	es
	pop	ds
	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	jne	@@3
	mov	ax, word ptr ds:[MODULE_TYPE_START]
	mov	word ptr ds:[SHARED_TYPE_START], ax
	call	BUILD_MODULE_TYPES
@@3:	mov	al, byte ptr ds:[MODULE_NEW_OMF_FLAG]
	mov	byte ptr ds:[MODULE_COMENT_FLAGS], al
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0
	je	@@4
	and	bx, bx
	je	@@4
	push	word ptr ds:[CASE_SENSITIVE]
	mov	byte ptr ds:[CASE_SENSITIVE], 0
	call	P2_NEW_MODULE
	pop	ax
	mov	byte ptr ds:[CASE_SENSITIVE], al
@@4:	jmp	LEAVE_REST_OF_RECORD
@@5:	mov	si, word ptr ds:[RECORD_END]
	inc	si
@@6:	mov	cx, word ptr ds:[INPUT_BUFFER_END]
	sub	cx, si
	cmp	cx, 3
	jae	@@7
	call	READ_MORE_INPUT
	jmp	@@6
@@7:	mov	bl, byte ptr [si]
	inc	si
	lodsw
@@8:	mov	cx, word ptr ds:[INPUT_BUFFER_END]
	sub	cx, si
	cmp	cx, ax
	jae	@@9
	call	READ_MORE_INPUT
	jmp	@@8
@@9:	mov	di, si
	add	di, ax
	dec	di
	mov	word ptr ds:[RECORD_END], di
	cmp	bl, 8Ah
	jne	@@5
	jmp	MODEND_NEXT_MODULE
@@10:	mov	di, word ptr ds:[CURRENT_MODULE]
	and	di, 3
	inc	di
	mov	word ptr ds:[CURRENT_MODULE], di
	jmp	@@2
; LOOKUP_NAME_SKIP: look up the counted name at DS:SI (DEBUG_NAME_LOOKUP, AL: upper-case flag)
; and step SI past it; returns its debug name number in AX (and BX), a new name being added to the
; debug name table with the next number.
LOOKUP_NAME_SKIP:	push	di
	push	ds
	pop	es
	push	si
	call	DEBUG_NAME_LOOKUP
	pop	si
	mov	bx, ax
	lodsb
	cbw
	add	si, ax
	mov	ax, bx
	pop	di
	ret
; SYMBOL_NUMBER_OF_NAME: hash the name at SI (GET_NAME_DS) and return in AX the debug symbol number
; (SY_DEBUG_NUMBER) of its symbol, 0 when the name has no symbol.
SYMBOL_NUMBER_OF_NAME:	mov	ah, 0
	call	GET_NAME_DS
	cmp	word ptr es:[bx], -1
	je	@@1
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	bx, word ptr es:[bx]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>
	pop	bx
	mov	ax, word ptr es:[bx+SY_DEBUG_NUMBER]
	ret
@@1:	xor	ax, ax
	ret
; P2_COMENT_E2: COMENT class E2h: write the members of a structure or union.
P2_COMENT_E2:	xor	dx, dx
; P2_E2_NEXT: the loop over the member entries of an E2h (DX 0) or E4h (DX 1) record: each
; becomes a 5-byte entry in DEBUG_RECORD (info, name number, type) written with WRITE_AT and counted in
; DEBUG_MEMBERS_COUNT. Info 40h/C0h (list start/end) carries two raw words. Otherwise the type is a
; type index (E2h; for info 60h the debug symbol number of the named symbol, SYMBOL_NUMBER_OF_NAME) or a word
; (E4h); a type of 18h or more gets MODULE_TYPE_BASE added.
P2_E2_NEXT:	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	je	@@10
	jmp	@@6
@@1:	inc	word ptr ds:[DEBUG_MEMBERS_COUNT]
	mov	di, DEBUG_RECORD
	lodsb
	mov	byte ptr [di], al
	cmp	al, 40h
	je	@@7
	cmp	al, 0C0h
	je	@@7
	push	si
	lodsb
	cbw
	and	ax, ax
	je	@@2
	dec	si
	push	dx
	xor	ax, ax
	call	LOOKUP_NAME_SKIP
	pop	dx
@@2:	pop	bx
	mov	word ptr [di+DEM_NAME], ax
	and	dx, dx
	jne	@@8
	cmp	byte ptr [di], 60h
	je	@@9
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@3
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@3:	inc	si
	cmp	bx, 18h
	jb	@@4
	add	bx, word ptr ds:[MODULE_TYPE_BASE]
@@4:	mov	word ptr [di+DEM_TYPE], bx
@@5:	push	dx
	push	si
	mov	si, di
	mov	cx, 5
	mov	bp, DS_SEGMENT_SLOT
	mov	bx, DEBUG_MEMBERS_POS
	call	WRITE_AT
	pop	si
	pop	dx
@@6:	cmp	si, word ptr ds:[RECORD_END]
	jb	@@1
	ret
@@7:	lodsw
	mov	word ptr [di+DEM_NAME], ax
	lodsw
	mov	word ptr [di+DEM_TYPE], ax
	jmp	@@5
@@8:	lodsw
	mov	bx, ax
	jmp	@@4
@@9:	push	si
	push	di
	push	dx
	mov	si, bx
	call	SYMBOL_NUMBER_OF_NAME
	mov	bx, ax
	pop	dx
	pop	di
	pop	si
	cmp	byte ptr [si], 80h
	sbb	si, -2
	jmp	@@4
@@10:	cmp	si, word ptr ds:[RECORD_END]
	jb	@@11
	ret
@@11:	call	SKIP_MEMBER_LIST
	jb	@@13
	push	ax
	mov	di, word ptr ds:[MODULE_MEMBER_START]
	mov	ax, word ptr ds:[SHARED_MEMBER_COUNT]
	add	di, ax
	push	si
	mov	si, LIST_REF_POOLS+PL_SEG
	cmp	di, WORD_TABLE_HALF
	jb	@@12
	sub	di, WORD_TABLE_HALF
	mov	si, LIST_REF_POOLS+1*POOL_STEP+PL_SEG
@@12:	LOADAT	es
	shl	di, 1
	pop	si
	mov	di, word ptr es:[di]
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+MEMBER_LIST_POOL_SEGS>
	pop	di
	pop	cx
	add	word ptr ds:[SHARED_MEMBER_COUNT], cx
	cmp	byte ptr es:[di+ML_WRITTEN], 0
	je	@@14
	mov	si, word ptr ds:[RECORD_END]
@@13:	ret
@@14:	inc	byte ptr es:[di+ML_WRITTEN]
	push	di
	pop	si
	add	si, 7
	push	di
	push	es
	pop	ds
@@15:	mov	es, TABLES_SEGMENT
	mov	di, DEBUG_RECORD
	lodsb
	mov	byte ptr es:[di], al
	cmp	al, 40h
	je	@@20
	cmp	al, 0C0h
	je	@@20
	cmp	al, 60h
	je	@@23
	call	GET_MEMBER_NAME
	push	si
	mov	si, TYPE_KEY_BUFFER
	mov	ds, TABLES_SEGMENT
	cmp	byte ptr [si], 0
	je	@@16
	push	dx
	push	cx
	xor	ax, ax
	call	DEBUG_NAME_LOOKUP
	pop	cx
	pop	dx
@@16:	pop	si
@@17:	pop	bx
	push	bx
	mov	ds, TABLES_SEGMENT
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	ds, <bx+MEMBER_LIST_POOL_SEGS>
	pop	bx
	mov	es, TABLES_SEGMENT
	mov	di, DEBUG_RECORD
	mov	word ptr es:[di+1], ax
	and	dx, dx
	jne	@@21
	lodsw
	mov	bx, ax
	cmp	ax, 18h
	jb	@@18
	mov	bx, ax
	mov	ds, TABLES_SEGMENT
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+TYPE_POOL_SEGS>
	pop	bx
	mov	bx, word ptr es:[bx+TY_NUMBER]
@@18:	mov	es, TABLES_SEGMENT
	mov	word ptr es:[di+3], bx
@@19:	push	dx
	push	si
	mov	si, di
	push	cx
	mov	cx, 5
	mov	bp, DS_SEGMENT_SLOT
	mov	bx, DEBUG_MEMBERS_POS
	mov	ds, TABLES_SEGMENT
	call	WRITE_AT
	pop	cx
	pop	si
	pop	dx
	dec	cx
	je	@@22
	pop	di
	push	di
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	ds, <di+MEMBER_LIST_POOL_SEGS>
	pop	di
	jmp	@@15
@@20:	lodsw
	mov	word ptr es:[di+1], ax
	lodsw
	mov	word ptr es:[di+3], ax
	jmp	@@19
@@21:	lodsw
	mov	bx, ax
	jmp	@@18
@@22:	pop	di
	mov	si, word ptr ds:[RECORD_END]
	ret
@@23:	push	di
	push	dx
	push	cx
	lodsw
	mov	bx, ax
	mov	ds, TABLES_SEGMENT
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	bx, word ptr es:[bx]
	cmp	bx, -1
	jne	@@24
	xor	ax, ax
	jmp	@@25
@@24:	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>
	pop	bx
	mov	ax, word ptr es:[bx+SY_DEBUG_NUMBER]
@@25:	pop	cx
	pop	dx
	pop	di
	jmp	@@17
; GET_MEMBER_NAME: copy the name of the next member (its name entry is at DS:SI) to TYPE_KEY_BUFFER, ended with a
; zero.
GET_MEMBER_NAME:	push	cx
	lodsw
	push	si
	mov	si, ax
	mov	ds, TABLES_SEGMENT
	mov	es, TABLES_SEGMENT
	mov	di, TYPE_KEY_BUFFER
	cmp	si, 0
	je	@@1
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	ds, <si+NAME_POOL_SEGMENTS>
	pop	si
	inc	si
	inc	si
	xor	cx, cx
	mov	cl, byte ptr [si]
	jcxz	@@1
	inc	cx
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
@@1:	mov	byte ptr es:[di], 0
	pop	si
	pop	cx
	ret
; P2_COMENT_E4: COMENT class E4h: write the members of an enum.
P2_COMENT_E4:	mov	dx, 1
	jmp	P2_E2_NEXT
; the kinds of type in a COMENT E3h record: (kind, handler) for 20 kinds, then the handler for any other
P2_TYPE_HANDLERS	db	23h
	dw	E3_TYPE_23
	db	1Eh
	dw	E3_TYPE_1E_1F
	db	1Fh
	dw	E3_TYPE_1E_1F
	db	15h
	dw	E3_TYPE_INDEXED
	db	16h
	dw	E3_TYPE_INDEXED
	db	1Ah
	dw	E3_TYPE_1A
	db	22h
	dw	E3_TYPE_22
	db	24h
	dw	E3_TYPE_24
	db	2Eh
	dw	E3_TYPE_2E
	db	34h
	dw	E3_TYPE_INDEXED
	db	35h
	dw	E3_TYPE_INDEXED
	db	2Dh
	dw	E3_TYPE_2D
	db	33h
	dw	E3_TYPE_33
	db	38h
	dw	E3_TYPE_38
	db	20h
	dw	E3_TYPE_20_21
	db	21h
	dw	E3_TYPE_20_21
	db	17h
	dw	E3_TYPE_INDEXED
	db	30h
	dw	E3_TYPE_30
	db	18h
	dw	E3_TYPE_INDEXED
	db	19h
	dw	E3_TYPE_INDEXED
	db	1Bh
	dw	E3_TYPE_1B
	dw	E3_WRITE_ENTRY
P2_SHARED_TYPE_HANDLERS	db	23h
	dw	SHARED_TYPE_23
	db	1Eh
	dw	SHARED_TYPE_1E_1F
	db	1Fh
	dw	SHARED_TYPE_1E_1F
	db	15h
	dw	SHARED_TYPE_INDEXED
	db	16h
	dw	SHARED_TYPE_INDEXED
	db	1Ah
	dw	SHARED_TYPE_1A
	db	22h
	dw	SHARED_TYPE_22
	db	24h
	dw	SHARED_TYPE_24
	db	2Eh
	dw	SHARED_TYPE_2E
	db	34h
	dw	SHARED_TYPE_INDEXED
	db	35h
	dw	SHARED_TYPE_INDEXED
	db	2Dh
	dw	SHARED_TYPE_2D
	db	33h
	dw	SHARED_TYPE_33
	db	38h
	dw	SHARED_TYPE_38
	db	20h
	dw	SHARED_TYPE_20_21
	db	21h
	dw	SHARED_TYPE_20_21
	db	17h
	dw	SHARED_TYPE_INDEXED
	db	30h
	dw	SHARED_TYPE_30
	db	18h
	dw	SHARED_TYPE_INDEXED
	db	19h
	dw	SHARED_TYPE_INDEXED
	db	1Bh
	dw	SHARED_TYPE_1B
	dw	SHARED_WRITE_ENTRY
; P2_E3_START: COMENT class E3h: by the module's own numbers, or with /Vt by the shared ones.
P2_E3_START:	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	je	P2_E3_SHARED
; P2_COMENT_E3: COMENT class E3h: write the definition of a type, through the handler of its kind
; (P2_TYPE_HANDLERS), at the place of its number.
P2_COMENT_E3:	mov	di, DEBUG_RECORD
	xor	ax, ax
	push	ds
	pop	es
	mov	cx, 4
	rep	stosw
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	push	bx
	lodsb
	cbw
	and	ax, ax
	je	@@2
	dec	si
	xor	ax, ax
	call	LOOKUP_NAME_SKIP
@@2:	mov	bx, DEBUG_RECORD
	mov	word ptr [bx+DET_NAME], ax
	lodsw
	mov	word ptr [bx+DET_SIZE], ax
	lodsb
	mov	byte ptr [bx], al
	mov	di, offset P2_TYPE_HANDLERS
	push	cs
	pop	es
	mov	cx, 15h
@@3:	scasb
	je	@@4
	scasw
	loop	@@3
@@4:	push	word ptr es:[di]
	push	ds
	pop	es
	lea	di, [bx+DET_DATA]
	mov	cx, 8
	mov	dx, word ptr ds:[MODULE_TYPE_BASE]
	ret
; E3_TYPE_xx: the handlers of P2_TYPE_HANDLERS, one per kind of type in a COMENT E3h record.
; Each turns the record into the linker's 16-byte (CX = 10h) or 8-byte type entry in DEBUG_RECORD;
; type indices below 18h are predefined, larger ones are moved by the module's base (DX).
; E3_TYPE_20_21: kinds 20h and 21h.
E3_TYPE_20_21:	movsw
	mov	cx, 10h
	jmp	E3_TYPE_LIST
; E3_TYPE_1B: kind 1Bh, a word and one type index.
E3_TYPE_1B:	movsw
	mov	cx, 10h
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	mov	word ptr [di], bx
	cmp	bx, 18h
	jb	E3_WRITE_ENTRY
	add	word ptr [di], dx
	jmp	E3_WRITE_ENTRY
; E3_TYPE_1E_1F: kinds 1Eh and 1Fh.
E3_TYPE_1E_1F:	inc	di
; E3_TYPE_LIST: store the current member list (MEMBER_LIST_INDEX) and start a new one.
E3_TYPE_LIST:	mov	ax, word ptr ds:[MEMBER_LIST_INDEX]
	test	byte ptr ds:[MODULE_DEBUG_FLAGS], 2
	je	E3_ADD_LIST_INDEX
	stosw
	jmp	E3_NEW_LIST
; E3_TYPE_1A: kind 1Ah, one type index.
E3_TYPE_1A:	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	mov	word ptr [di+DET_INDEX-DET_DATA], bx
	cmp	bx, 18h
	jb	E3_WRITE_ENTRY
	add	word ptr [di+DET_INDEX-DET_DATA], dx
	jmp	E3_WRITE_ENTRY
; E3_TYPE_23: kind 23h.
E3_TYPE_23:	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	push	bx
	lodsw
	ror	ah, 1
	and	ah, 80h
	or	al, ah
	stosb
	jmp	E3_STORE_INDEX
; E3_TYPE_INDEXED: kinds 15h-19h, 34h and 35h: a type index and one byte.
E3_TYPE_INDEXED:	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	push	bx
	movsb
; E3_STORE_INDEX: store the type index on the stack, moved by the module's base if not
; predefined, and write the entry.
E3_STORE_INDEX:	pop	ax
	stosw
	cmp	ax, 18h
	jb	E3_WRITE_ENTRY
	add	word ptr [di-2], dx
	jmp	E3_WRITE_ENTRY
; E3_TYPE_24: kind 24h, one byte.
E3_TYPE_24:	movsb
	jmp	E3_WRITE_ENTRY
; E3_TYPE_22: kind 22h.
E3_TYPE_22:	cmp	byte ptr [si], 80h
	sbb	si, -2
	mov	cx, 10h
	add	di, 3
	movsw
	movsw
	mov	ax, word ptr ds:[MEMBER_LIST_INDEX]
	test	byte ptr ds:[MODULE_DEBUG_FLAGS], 2
	je	E3_ADD_LIST_INDEX
	stosw
	jmp	E3_NEW_LIST
; E3_ADD_LIST_INDEX: records of version 3 name their member list: AX becomes the index read, counted from the module's
; first member.
E3_ADD_LIST_INDEX:	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	add	ax, bx
	dec	ax
	stosw
	jmp	E3_WRITE_ENTRY
; E3_NEW_LIST: the next member list starts after the last one written (DEBUG_MEMBERS_COUNT).
E3_NEW_LIST:	mov	ax, word ptr ds:[DEBUG_MEMBERS_COUNT]
	inc	ax
	mov	word ptr ds:[MEMBER_LIST_INDEX], ax
; E3_WRITE_ENTRY: write the entry in DEBUG_RECORD (CX bytes) as type number AX (popped) of the
; output's type table, and count its size in units of 8 bytes (DEBUG_TYPES_COUNT).
E3_WRITE_ENTRY:	pop	ax
; E3_WRITE_AX: as E3_WRITE_ENTRY, with the type number already in AX.
E3_WRITE_AX:	sub	ax, 18h
	mov	di, cx
	push	cx
	mov	cl, 3
	shl	ax, cl
	shr	di, cl
	add	word ptr ds:[DEBUG_TYPES_COUNT], di
	pop	cx
	push	si
	mov	si, DEBUG_RECORD
	mov	dx, word ptr ds:[DEBUG_TYPES_POS_HIGH]
	add	ax, word ptr ds:[DEBUG_TYPES_POS]
	adc	dx, 0
	mov	bx, DS_SEGMENT_SLOT
	call	IMAGE_WRITE_FAR
	pop	si
	ret
; E3_TYPE_30: kind 30h, a type index and a name.
E3_TYPE_30:	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	push	bx
	xor	al, al
	stosb
	push	di
	push	dx
	push	es
	xor	ax, ax
	call	LOOKUP_NAME_SKIP
	pop	es
	pop	dx
	pop	di
	mov	word ptr [di+DET_EXTRA_NAME-DET_INDEX], ax
	mov	cx, 10h
	jmp	E3_STORE_INDEX
; E3_TYPE_2E: kind 2Eh, the type of a C++ class: a class index moved by
; MODULE_CLASS_BASE (also kept in LAST_CLASS_INDEX); the entry's name is kept in LAST_CLASS_NAME
; for the class record of P2_COMENT_ED and its type number in E3_TYPE_2E_VALUE; an 8-byte entry.
E3_TYPE_2E:	mov	ax, word ptr [bx+DET_NAME]
	mov	word ptr ds:[LAST_CLASS_NAME], ax
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	add	bx, word ptr ds:[MODULE_CLASS_BASE]
	mov	word ptr ds:[LAST_CLASS_INDEX], bx
	mov	word ptr [di+DET_INDEX-DET_DATA], bx
	pop	ax
	mov	word ptr ds:[E3_TYPE_2E_VALUE], ax
	jmp	E3_WRITE_AX
; E3_TYPE_2D: kind 2Dh: a type index, one byte (stored before it) and a flags byte; when flag
; bit 0 is set, a type index (always moved by DX), an index stored doubled and, unless flag bit
; 3, a name (else 0); then a word with the flags' low nibble in bits 12-15. A 16-byte entry.
; Field meanings unknown.
E3_TYPE_2D:	lodsb
	cbw
	and	al, al
	jns	@@1
	sub	al, 80h
	mov	ah, al
	lodsb
@@1:	movsb
	cmp	ax, 18h
	jb	@@2
	add	ax, dx
@@2:	stosw
	lodsb
	mov	cl, al
	test	al, 1
	je	@@7
	lodsb
	cbw
	and	al, al
	jns	@@3
	sub	al, 80h
	mov	ah, al
	lodsb
@@3:	add	ax, dx
	stosw
	lodsb
	cbw
	and	al, al
	jns	@@4
	sub	al, 80h
	mov	ah, al
	lodsb
@@4:	shl	ax, 1
	stosw
	xor	ax, ax
	test	cl, 8
	jne	@@5
	push	di
	push	cx
	call	SYMBOL_NUMBER_OF_NAME
	pop	cx
	pop	di
	push	ds
	pop	es
@@5:	stosw
@@6:	xor	ax, ax
	mov	ah, cl
	mov	cl, 4
	shl	ah, cl
	stosw
	mov	cx, 10h
	jmp	E3_WRITE_ENTRY
@@7:	add	di, 6
	jmp	@@6
; E3_TYPE_33: kind 33h.
E3_TYPE_33:	inc	di
	lodsb
	cbw
	and	al, al
	jns	@@1
	sub	al, 80h
	mov	ah, al
	lodsb
@@1:	cmp	ax, 18h
	jb	@@2
	add	ax, dx
@@2:	stosw
	lodsb
	cbw
	and	al, al
	jns	@@3
	sub	al, 80h
	mov	ah, al
	lodsb
@@3:	add	ax, word ptr ds:[MODULE_CLASS_BASE]
	stosw
	mov	cx, 10h
	jmp	E3_WRITE_ENTRY
; E3_TYPE_38: kind 38h, as 33h with a byte first.
E3_TYPE_38:	lodsb
	stosb
	lodsb
	cbw
	and	al, al
	jns	@@1
	sub	al, 80h
	mov	ah, al
	lodsb
@@1:	cmp	ax, 18h
	jb	@@2
	add	ax, dx
@@2:	stosw
	lodsb
	cbw
	and	al, al
	jns	@@3
	sub	al, 80h
	mov	ah, al
	lodsb
@@3:	add	ax, word ptr ds:[MODULE_CLASS_BASE]
	stosw
	mov	cx, 10h
	jmp	E3_WRITE_ENTRY
; P2_E3_SHARED: (/Vt) write a type definition unless the shared type was written before; then only the name of a class
; (kind 2Eh) is kept. The handlers SHARED_TYPE_xx follow the E3_TYPE_xx above, but read type and list indexes as
; shared numbers.
P2_E3_SHARED:	lodsb
	cbw
	and	al, al
	jns	@@1
	sub	al, 80h
	mov	ah, al
	lodsb
@@1:	sub	ax, 18h
	mov	di, ax
	push	si
	mov	si, TYPE_DATA_POOL+PL_SEG
	cmp	di, WORD_TABLE_HALF
	jb	@@2
	sub	di, WORD_TABLE_HALF
	mov	si, TYPE_REF_POOLS+PL_SEG
@@2:	LOADAT	es
	shl	di, 1
	pop	si
	mov	di, word ptr es:[di]
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+TYPE_POOL_SEGS>
	pop	di
	cmp	byte ptr es:[di+TY_WRITTEN], 0
	je	@@5
	xor	ax, ax
	mov	al, byte ptr [si]
	or	ax, ax
	je	@@3
	push	si
	inc	si
	add	si, ax
	inc	si
	inc	si
	cmp	byte ptr [si], 2Eh
	pop	si
	jne	@@4
	xor	ax, ax
	push	ds
	pop	es
	call	DEBUG_NAME_LOOKUP
@@3:	mov	word ptr ds:[LAST_CLASS_NAME], ax
@@4:	mov	si, word ptr ds:[RECORD_END]
	ret
@@5:	inc	byte ptr es:[di+TY_WRITTEN]
	mov	bx, word ptr es:[di+TY_NUMBER]
	mov	word ptr ds:[SHARED_TYPE_NUMBER], bx
	mov	di, DEBUG_RECORD
	xor	ax, ax
	push	ds
	pop	es
	mov	cx, 4
	rep	stosw
	lodsb
	cbw
	and	ax, ax
	je	@@6
	dec	si
	xor	ax, ax
	call	LOOKUP_NAME_SKIP
@@6:	mov	bx, DEBUG_RECORD
	mov	word ptr [bx+DET_NAME], ax
	lodsw
	mov	word ptr [bx+DET_SIZE], ax
	lodsb
	mov	byte ptr [bx], al
	mov	di, offset P2_SHARED_TYPE_HANDLERS
	push	cs
	pop	es
	mov	cx, 15h
@@7:	scasb
	je	@@8
	scasw
	loop	@@7
@@8:	push	word ptr es:[di]
	push	ds
	pop	es
	lea	di, [bx+DET_DATA]
	mov	cx, 8
	ret
SHARED_TYPE_20_21:	movsw
	mov	cx, 10h
	jmp	SHARED_TYPE_LIST
SHARED_TYPE_1B:	movsw
	mov	cx, 10h
	call	READ_TYPE_INDEX
	mov	word ptr [di], bx
	jmp	SHARED_WRITE_ENTRY
SHARED_TYPE_1E_1F:	inc	di
SHARED_TYPE_LIST:	call	READ_LIST_INDEX
	push	ds
	pop	es
	mov	ax, bx
	stosw
	jmp	SHARED_WRITE_ENTRY
SHARED_TYPE_1A:	call	READ_TYPE_INDEX
	mov	word ptr [di+1], bx
	jmp	SHARED_WRITE_ENTRY
SHARED_TYPE_23:	call	READ_TYPE_INDEX
	push	ds
	pop	es
	push	bx
	lodsw
	ror	ah, 1
	and	ah, 80h
	or	al, ah
	stosb
	jmp	SHARED_STORE_INDEX
SHARED_TYPE_INDEXED:	call	READ_TYPE_INDEX
	push	ds
	pop	es
	push	bx
	movsb
SHARED_STORE_INDEX:	pop	ax
	stosw
	jmp	SHARED_WRITE_ENTRY
SHARED_TYPE_24:	movsb
	jmp	SHARED_WRITE_ENTRY
SHARED_TYPE_22:	cmp	byte ptr [si], 80h
	sbb	si, 0FFFEh
	mov	cx, 10h
	add	di, 3
	movsw
	movsw
	call	READ_LIST_INDEX
	push	ds
	pop	es
	mov	ax, bx
	xor	ax, ax
	stosw
; SHARED_WRITE_ENTRY: write the CX bytes of DEBUG_RECORD as type SHARED_TYPE_NUMBER.
SHARED_WRITE_ENTRY:	push	si
	push	cx
	mov	ax, word ptr ds:[SHARED_TYPE_NUMBER]
	sub	ax, 18h
	xor	cx, cx
	shl	ax, 1
	rcl	cx, 1
	shl	ax, 1
	rcl	cx, 1
	shl	ax, 1
	rcl	cx, 1
	mov	si, DEBUG_RECORD
	add	ax, word ptr ds:[DEBUG_TYPES_POS]
	mov	dx, word ptr ds:[DEBUG_TYPES_POS_HIGH]
	adc	dx, cx
	mov	bx, DS_SEGMENT_SLOT
	pop	cx
	call	IMAGE_WRITE_FAR
	pop	si
	ret
SHARED_TYPE_30:	call	READ_TYPE_INDEX
	push	ds
	pop	es
	push	bx
	xor	al, al
	stosb
	push	di
	push	dx
	push	es
	xor	ax, ax
	call	LOOKUP_NAME_SKIP
	pop	es
	pop	dx
	pop	di
	mov	word ptr [di+2], ax
	mov	cx, 10h
	jmp	SHARED_STORE_INDEX
SHARED_TYPE_2E:	mov	ax, word ptr [bx+1]
	mov	word ptr ds:[LAST_CLASS_NAME], ax
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	add	bx, word ptr ds:[MODULE_CLASS_BASE]
	mov	word ptr ds:[LAST_CLASS_INDEX], bx
	mov	word ptr [di+1], bx
	mov	ax, word ptr ds:[SHARED_TYPE_NUMBER]
	mov	word ptr ds:[E3_TYPE_2E_VALUE], ax
	jmp	SHARED_WRITE_ENTRY
SHARED_TYPE_2D:	call	READ_TYPE_INDEX
	push	ds
	pop	es
	movsb
	mov	ax, bx
	stosw
	lodsb
	mov	cl, al
	test	al, 1
	je	@@4
	call	READ_TYPE_INDEX
	push	ds
	pop	es
	mov	ax, bx
	stosw
	lodsb
	cbw
	and	al, al
	jns	@@1
	sub	al, 80h
	mov	ah, al
	lodsb
@@1:	shl	ax, 1
	stosw
	xor	ax, ax
	test	cl, 8
	jne	@@2
	push	di
	push	cx
	call	SYMBOL_NUMBER_OF_NAME
	pop	cx
	pop	di
	push	ds
	pop	es
@@2:	stosw
@@3:	xor	ax, ax
	mov	ah, cl
	mov	cl, 4
	shl	ah, cl
	stosw
	mov	cx, 10h
	jmp	SHARED_WRITE_ENTRY
@@4:	add	di, 6
	jmp	@@3
SHARED_TYPE_33:	inc	di
	call	READ_TYPE_INDEX
	push	ds
	pop	es
	mov	ax, bx
	stosw
	lodsb
	cbw
	and	al, al
	jns	@@1
	sub	al, 80h
	mov	ah, al
	lodsb
@@1:	add	ax, word ptr ds:[MODULE_CLASS_BASE]
	stosw
	mov	cx, 10h
	jmp	SHARED_WRITE_ENTRY
SHARED_TYPE_38:	lodsb
	stosb
	call	READ_TYPE_INDEX
	push	ds
	pop	es
	mov	ax, bx
	stosw
	lodsb
	cbw
	and	al, al
	jns	@@1
	sub	al, 80h
	mov	ah, al
	lodsb
@@1:	add	ax, word ptr ds:[MODULE_CLASS_BASE]
	stosw
	mov	cx, 10h
	jmp	SHARED_WRITE_ENTRY
; COMPARE_LOCAL_SYMBOLS: the SORT comparison of the kept local symbols: class, then frame, then offset.
COMPARE_LOCAL_SYMBOLS:	push	ax
	push	es
	mov	es, word ptr ds:[LOCAL_SYMBOLS_PTR+2]
	mov	al, byte ptr es:[si+LS_CLASS]
	mov	ah, byte ptr es:[di+LS_CLASS]
	and	ax, 303h
	cmp	ah, al
	jne	@@1
	mov	ax, word ptr es:[si+LS_SEGMENT]
	cmp	ax, word ptr es:[di+LS_SEGMENT]
	jne	@@1
	mov	ax, word ptr es:[si+LS_OFFSET]
	cmp	ax, word ptr es:[di+LS_OFFSET]
@@1:	pop	es
	pop	ax
	ret
; WRITE_LOCAL_SYMBOLS: flush the kept local symbols (LOCAL_SYMBOL_COUNT, class 0 and 1 from
; E6_KEEP_LOCAL): sort them by class, frame and offset (COMPARE_LOCAL_SYMBOLS), write each
; 9-byte entry at DEBUG_SYMBOL_NEXT_POS and empty the buffers; then, inside a scope with
; HAS_SCOPE_CLASSES, fill the innermost scope's SC_CLASS_COUNT if still FFFFh. Called by
; P2_COMENT_E5, P2_COMENT_E7 and FINISH_MODULE_DEBUG.
WRITE_LOCAL_SYMBOLS:	push	bp
	mov	cx, word ptr ds:[LOCAL_SYMBOL_COUNT]
	jcxz	@@4
	cmp	cx, 1
	je	@@1
	shl	cx, 1
	mov	bp, offset COMPARE_LOCAL_SYMBOLS
	mov	es, word ptr ds:[LOCAL_LIST_PTR+2]
	call	SORT
@@1:	mov	cx, word ptr ds:[LOCAL_SYMBOL_COUNT]
	xor	bx, bx
@@2:	mov	es, word ptr ds:[LOCAL_LIST_PTR+2]
	mov	si, word ptr es:[bx]
	push	bx
	push	cx
	mov	bp, LOCAL_LIST_PTR-2
	mov	cx, 9
	mov	bx, DEBUG_SYMBOL_NEXT_POS
	call	WRITE_AT
	inc	word ptr ds:[LAST_SYMBOL_NUMBER]
	mov	cx, word ptr ds:[LAST_SYMBOL_NUMBER]
	push	ds
	mov	bx, bp
	mov	ds, word ptr [bx]
	mov	word ptr [si], cx
	cmp	word ptr [si+DED_FILE], 0
	pop	ds
	je	@@3
	mov	cx, 6
	mov	bx, DEBUG_DEFINITIONS_POS
	call	WRITE_AT
@@3:	pop	cx
	pop	bx
	inc	bx
	inc	bx
	loop	@@2
@@4:	xor	ax, ax
	mov	word ptr ds:[LOCAL_SYMBOLS_FILL], ax
	mov	word ptr ds:[LOCAL_SYMBOL_COUNT], ax
	mov	word ptr ds:[LOCAL_LIST_FILL], ax
	mov	ax, word ptr ds:[LOCAL_SYMBOL_COUNT]
	add	word ptr ds:[LAST_SYMBOL_NUMBER], ax
	cmp	word ptr ds:[E5_SCOPE_STATE], 1
	je	@@5
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0
	je	@@5
	cmp	word ptr ds:[HAS_SCOPE_CLASSES], 0
	je	@@5
	mov	di, word ptr ds:[SCOPE_STACK_TOP]
	sub	di, 16h
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]
	cmp	word ptr es:[di+SC_CLASS_COUNT], -1
	jne	@@5
	mov	ax, word ptr ds:[DEBUG_CLASSES_COUNT]
	inc	ax
	sub	ax, word ptr es:[di+SC_FIRST_CLASS]
	mov	word ptr es:[di+SC_CLASS_COUNT], ax
@@5:	pop	bp
	ret
; FIND_DEBUG_SEGMENT: for segment entry BX, find its record in the debug segment table (16-byte
; entries at DEBUG_SEGMENTS_PTR, in chunks of FF0h bytes); keeps the record's offset in DEBUG_SEGMENT_RECORD
; and the segment's offset in its frame (SG_OFFSET) in DEBUG_SEGMENT_BASE, and returns its number (from 1) in AX.
FIND_DEBUG_SEGMENT:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	cx, word ptr es:[bx+SG_OFFSET]
	mov	al, byte ptr es:[bx+SG_DEBUG_NUMBER]
	and	ax, 0FFh
	je	@@2
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	bx, word ptr es:[bx+SD_MODULE]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>
	pop	bx
	mov	bx, word ptr es:[bx+MD_DEBUG_NUMBER]
	dec	ax
	push	ax
	mov	ah, 10h
	mul	ah
	xchg	ax, si
	pop	ax
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]
@@1:	cmp	bx, word ptr es:[si]
	je	@@3
	add	ax, 0FFh
	add	si, 0FF0h
	cmp	si, word ptr ds:[DEBUG_SEGMENTS_END]
	jb	@@1
@@2:	call	CORRUPT_OBJECT
@@3:	mov	word ptr ds:[DEBUG_SEGMENT_BASE], cx
	inc	ax
	mov	word ptr ds:[DEBUG_SEGMENT_RECORD], si
	ret
; P2_COMENT_E5: COMENT class E5h, the start of a scope: write the locals kept so far, and push a
; SCOPE_STACK_ENTRY. A scope in a virtual segment that another module defined is skipped up to its
; end (E5_SCOPE_STATE 1).
P2_COMENT_E5:	push	bp
	mov	bp, sp
	sub	sp, 8
	push	si
	call	WRITE_LOCAL_SYMBOLS
	pop	si
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	cmp	bx, 4000h
	jle	@@2
	jmp	@@10
@@2:	mov	byte ptr [bp+P2E5_FROM_SYMBOL], 0
	xor	ax, ax
@@3:	mov	word ptr [bp+P2E5_SEGMENT], bx
	mov	word ptr [bp+P2E5_OFFSET], ax
	mov	di, word ptr ds:[SCOPE_STACK_TOP]
	add	word ptr ds:[SCOPE_STACK_TOP], 16h
	mov	bx, di
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]
	mov	cx, 0Bh
	xor	ax, ax
	rep	stosw
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0
	je	@@4
	mov	ax, word ptr es:[bx+NM_DEBUG_TYPE]
	mov	word ptr es:[bx+SC_PARENT], ax
@@4:	mov	word ptr [bp+P2E5_SCOPE], bx
	inc	word ptr ds:[DEBUG_SCOPES_COUNT]
	mov	ax, word ptr ds:[DEBUG_SCOPES_COUNT]
	mov	word ptr es:[bx+SC_NUMBER], ax
	mov	ax, word ptr ds:[DEBUG_SCOPES_POS]
	mov	word ptr es:[bx+SC_FILE_POS], ax
	mov	ax, word ptr ds:[DEBUG_SCOPES_POS+2]
	mov	word ptr es:[bx+SC_FILE_POS+2], ax
	mov	ax, word ptr ds:[DEBUG_CLASSES_COUNT]
	inc	ax
	mov	word ptr es:[bx+SC_FIRST_CLASS], ax
	mov	word ptr es:[bx+SC_CLASS_COUNT], 0FFFFh
	add	word ptr ds:[DEBUG_SCOPES_POS], 0Ch
	adc	word ptr ds:[DEBUG_SCOPES_POS+2], 0
	mov	bx, word ptr [bp+P2E5_SEGMENT]
	push	si
	push	es
	cmp	byte ptr [bp+P2E5_FROM_SYMBOL], 0
	je	@@5
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], 0FFFFh
	jmp	@@6
@@5:	cmp	bx, word ptr ds:[LINNUM_LAST_SEGMENT]
	je	@@7
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], bx
	dec	bx
	xchg	ax, bx
	mov	ah, size SEGMENT_ENTRY
	mul	ah
	xchg	ax, bx
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]
@@6:	call	FIND_DEBUG_SEGMENT
	mov	ax, word ptr [bp+P2E5_OFFSET]
	and	ax, ax
	je	@@7
	mov	word ptr ds:[DEBUG_SEGMENT_BASE], ax
@@7:	mov	si, word ptr ds:[DEBUG_SEGMENT_RECORD]
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]
	cmp	word ptr es:[si+DSG_SCOPE_COUNT], 0
	jne	@@8
	mov	ax, word ptr ds:[DEBUG_SCOPES_COUNT]
	mov	word ptr es:[si+DSG_SCOPE_INDEX], ax
@@8:	inc	word ptr es:[si+DSG_SCOPE_COUNT]
	pop	es
	pop	si
	lodsw
	mov	bx, word ptr [bp+P2E5_SCOPE]
	mov	word ptr es:[bx+SC_OFFSET], ax
	inc	word ptr ds:[DEBUG_SCOPE_DEPTH]
	mov	word ptr ds:[E5_SCOPE_STATE], 0FFFFh
@@9:	mov	sp, bp
	pop	bp
	ret
@@10:	sub	bx, 4001h
	shl	bx, 1
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]
	LOADTAB	es, <EXTERN_TABLE_SEG>
	mov	bx, word ptr es:[bx]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>
	pop	bx
	mov	ax, word ptr es:[bx+SY_MODULE]
	cmp	ax, word ptr ds:[PASS2_MODULE]
	jne	@@11
	mov	ax, word ptr es:[bx+SY_OFFSET]
	mov	bx, word ptr es:[bx]
	mov	byte ptr [bp+P2E5_FROM_SYMBOL], 0FFh
	jmp	@@3
@@11:	inc	word ptr ds:[DEBUG_SCOPE_DEPTH]
	mov	word ptr ds:[E5_SCOPE_STATE], 1
	mov	si, word ptr ds:[RECORD_END]
	jmp	@@9
; SEGMENT_INDEX_BASE: for segment index BX of the module: CX = the segment's offset in its
; frame (SG_OFFSET); for a relocatable segment AX = the frame value (GET_FRAME of SG_FRAME)
; and BX = 0; for an absolute segment (align 0) AX = its frame number (SG_ABS_FRAME) and BX = 1.
; Only caller E6_SEGMENT_ADDRESS.
SEGMENT_INDEX_BASE:	dec	bx
	xchg	ax, bx
	mov	ah, size SEGMENT_ENTRY
	mul	ah
	xchg	ax, bx
	mov	si, bx
	add	si, word ptr ds:[MODULE_SEGMENT_BASE]
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	al, byte ptr es:[si+SD_ACBP]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	cx, word ptr es:[si+SG_OFFSET]
	mov	si, word ptr es:[si+SG_FRAME]
	test	al, 0E0h
	je	@@2
	call	GET_FRAME
	xor	bx, bx
@@1:	ret
@@2:	mov	ax, si
	mov	bx, 1
	jmp	@@1
; P2_E6_START: COMENT class E6h: the frame that E6_DONE takes down.
P2_E6_START:	push	bp
	mov	bp, sp
	sub	sp, 2
; P2_COMENT_E6: COMENT class E6h: write the symbols, or keep the ones that WRITE_LOCAL_SYMBOLS sorts.
P2_COMENT_E6:	cmp	word ptr ds:[E5_SCOPE_STATE], 1
	jne	@@1
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0
	je	@@1
	jmp	E6_SKIP
@@1:	mov	ax, word ptr ds:[DEBUG_SYMBOLS_COUNT]
	inc	ax
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0
	jne	@@3
	cmp	word ptr ds:[MODULE_FIRST_SYMBOL], 0
	jne	@@2
	mov	word ptr ds:[MODULE_FIRST_SYMBOL], ax
@@2:	jmp	E6_LOOP
@@3:	mov	di, word ptr ds:[SCOPE_STACK_TOP]
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]
	cmp	word ptr es:[di-size SCOPE_STACK_ENTRY+SC_SYMBOL_INDEX], 0
	jne	E6_LOOP
	mov	word ptr es:[di-size SCOPE_STACK_ENTRY+SC_SYMBOL_INDEX], ax
	jmp	E6_LOOP
; E6_NEXT_SYMBOL: one symbol of a COMENT E6h record: name, type index (moved by the module's
; base) and a class byte whose low three bits choose how its value is read (E6_CLASS_HANDLERS).
; Class 0 and 1 symbols go to the module's local list (E6_KEEP_LOCAL), others are written.
E6_NEXT_SYMBOL:	inc	word ptr ds:[DEBUG_SYMBOLS_COUNT]
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0
	je	@@1
	mov	di, word ptr ds:[SCOPE_STACK_TOP]
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]
	inc	word ptr es:[di-size SCOPE_STACK_ENTRY+SC_SYMBOL_COUNT]
@@1:	xor	ax, ax
	call	LOOKUP_NAME_SKIP
	mov	di, DEBUG_RECORD
	mov	word ptr [di], ax
	mov	word ptr [di+DE_OFFSET], 0
	mov	word ptr [di+DE_SEGMENT], 0
	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	je	@@4
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@2
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@2:	inc	si
	cmp	bx, 18h
	jb	@@3
	add	bx, word ptr ds:[MODULE_TYPE_BASE]
@@3:	jmp	@@5
@@4:	call	READ_TYPE_INDEX
@@5:	mov	word ptr [di+DE_TYPE], bx
	lodsb
	mov	byte ptr [di+DE_CLASS], al
	cmp	al, 8
	jne	@@6
	call	E6_RANGES
	jmp	@@7
@@6:	and	ax, 7
	mov	bx, ax
	shl	bx, 1
	call	word ptr cs:E6_CLASS_HANDLERS[bx]
@@7:	mov	word ptr [bp+E6_RECORD_PTR], si
	mov	si, DEBUG_RECORD
	mov	al, byte ptr [si+DE_CLASS]
	and	al, 7
	cmp	al, 1
	jbe	E6_KEEP_LOCAL
	push	bp
	mov	bp, DS_SEGMENT_SLOT
	mov	bx, DEBUG_SYMBOL_NEXT_POS
	mov	cx, 9
	call	WRITE_AT
; E6_SYMBOL_DONE: one symbol written; restore the record pointer.
	pop	bp
	inc	word ptr ds:[LAST_SYMBOL_NUMBER]
	test	byte ptr ds:[MODULE_DEBUG_FLAGS], 2
	jne	E6_SYMBOL_DONE
	mov	si, word ptr [bp+E6_RECORD_PTR]
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@8
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@8:	inc	si
	mov	word ptr [bp+E6_RECORD_PTR], si
	or	bx, bx
	je	E6_SYMBOL_DONE
	lodsw
	mov	word ptr [bp+E6_RECORD_PTR], si
	mov	si, DEBUG_RECORD
	add	si, size DEBUG_SYMBOL_REC
	mov	cx, word ptr ds:[LAST_SYMBOL_NUMBER]
	mov	word ptr [si], cx
	add	bx, word ptr ds:[MODULE_SOURCE_FILE_BASE]
	mov	word ptr [si+DED_FILE], bx
	mov	word ptr [si+DED_LINE], ax
	push	bp
	mov	bx, DEBUG_DEFINITIONS_POS
	mov	cx, 6
	mov	bp, DS_SEGMENT_SLOT
	call	WRITE_AT
	pop	bp
E6_SYMBOL_DONE:	mov	si, word ptr [bp+E6_RECORD_PTR]
; E6_LOOP: the next symbol of the record, while any is left.
E6_LOOP:	cmp	si, word ptr ds:[RECORD_END]
	jae	E6_DONE
	jmp	E6_NEXT_SYMBOL
; E6_DONE: the record is done.
E6_DONE:	mov	sp, bp
	pop	bp
	ret
E6_KEEP_LOCAL:	mov	word ptr [si+size DEBUG_SYMBOL_REC+DED_FILE], 0
	test	byte ptr ds:[MODULE_DEBUG_FLAGS], 2
	jne	@@2
	mov	si, word ptr [bp+E6_RECORD_PTR]
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	mov	word ptr [bp+E6_RECORD_PTR], si
	or	bx, bx
	je	@@2
	lodsw
	mov	word ptr [bp+E6_RECORD_PTR], si
	mov	si, DEBUG_RECORD
	add	si, size DEBUG_SYMBOL_REC
	add	bx, word ptr ds:[MODULE_SOURCE_FILE_BASE]
	mov	word ptr [si+DED_FILE], bx
	mov	word ptr [si+DED_LINE], ax
@@2:	mov	si, DEBUG_RECORD
	mov	cx, 0Fh
; E6_KEEP_LOCAL: keep the 9-byte entry in DEBUG_RECORD in the local symbol buffer (LOCAL_SYMBOLS_PTR), with its
; offset in the list at LOCAL_LIST_PTR.
	mov	es, word ptr ds:[LOCAL_LIST_PTR+2]
	mov	di, word ptr ds:[LOCAL_LIST_FILL]
	mov	ax, word ptr ds:[LOCAL_SYMBOLS_FILL]
	stosw
	mov	word ptr ds:[LOCAL_LIST_FILL], di
	mov	di, ax
	mov	es, word ptr ds:[LOCAL_SYMBOLS_PTR+2]
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	inc	word ptr ds:[LOCAL_SYMBOL_COUNT]
	mov	word ptr ds:[LOCAL_SYMBOLS_FILL], di
	jmp	E6_SYMBOL_DONE
; E6_CLASS_HANDLERS: how a symbol's value is read, by the low three bits of its class byte.
E6_CLASS_HANDLERS	dw	E6_GROUP_ADDRESS, E6_SEGMENT_ADDRESS, E6_WORD, E6_WORD
	dw	E6_BYTE, E6_DWORD, E6_NOTHING, E6_NOTHING
; E6_DWORD: class 5, two words.
E6_DWORD:	lodsw
	mov	word ptr [di+DE_OFFSET], ax
	lodsw
	mov	word ptr [di+DE_SEGMENT], ax
	ret
; E6_GROUP_ADDRESS: class 0, a group index, then a segment index and offset.
E6_GROUP_ADDRESS:	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	and	bx, bx
	je	E6_SEGMENT_ADDRESS
	dec	bx
	shl	bx, 1
	shl	bx, 1
	add	bx, word ptr ds:[MODULE_GROUP_BASE]
	LOADTAB	es, <MODULE_GROUPS_SEG>
	mov	bx, word ptr es:[bx]
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	ax, word ptr es:[bx]
	xor	cx, cx
	cmp	byte ptr [si], 0
	jne	E6_SEGMENT_ADDRESS
	cmp	byte ptr [si], 80h
	sbb	si, -2
	jmp	E6_STORE_ADDRESS
; E6_SEGMENT_ADDRESS: class 1 (and class 0 with a segment index), a segment index and an
; offset: the frame value from SEGMENT_INDEX_BASE and the offset plus the segment's offset in
; its frame; for an absolute segment, bit 0 is set in DE_CLASS.
E6_SEGMENT_ADDRESS:	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	push	si
	call	SEGMENT_INDEX_BASE
	pop	si
	cmp	bx, 1
	jne	E6_STORE_ADDRESS
	mov	bl, byte ptr [di+DE_CLASS]
	and	bl, 0F8h
	or	bl, 1
	or	byte ptr [di+DE_CLASS], bl
; E6_STORE_ADDRESS: store segment AX and the offset after it (plus CX, the segment's base).
E6_STORE_ADDRESS:	mov	word ptr [di+DE_SEGMENT], ax
	lodsw
	add	ax, cx
	mov	word ptr [di+DE_OFFSET], ax
; E6_NOTHING: classes 6 and 7, no value.
E6_NOTHING:	ret
; E6_WORD: classes 2 and 3, one word.
E6_WORD:	lodsw
; E6_STORE_WORD: store AX as the value, high word 0.
E6_STORE_WORD:	mov	word ptr [di+DE_SEGMENT], 0
	mov	word ptr [di+DE_OFFSET], ax
	ret
; E6_BYTE: class 4, one signed byte.
E6_BYTE:	lodsb
	cbw
	jmp	E6_STORE_WORD
; E6_RANGES: class 8, a symbol that is in different places during its life: a count byte, then for each range its
; start, end, class and value. The symbol's own value is the number of the first range, plus 28h.
E6_RANGES:	mov	byte ptr [di+DE_CLASS], 4
	mov	word ptr [di+DE_SEGMENT], 0
	mov	ax, word ptr ds:[DEBUG_RANGES_COUNT]
	add	ax, 28h
	mov	word ptr [di+DE_OFFSET], ax
	xor	ax, ax
	lodsb
	mov	cx, ax
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]
	xor	bx, bx
	mov	bx, word ptr es:[bx+SC_OFFSET]
	add	bx, word ptr ds:[DEBUG_SEGMENT_BASE]
@@1:	inc	word ptr ds:[DEBUG_RANGES_COUNT]
	lodsw
	mov	word ptr ds:[RANGE_START], ax
	add	word ptr ds:[RANGE_START], bx
	lodsw
	mov	word ptr ds:[RANGE_END], ax
	add	word ptr ds:[RANGE_END], bx
	lodsb
	mov	byte ptr ds:[RANGE_CLASS], al
	and	ax, 7
	cmp	al, 4
	jne	@@2
	lodsb
	jmp	@@3
@@2:	lodsw
@@3:	mov	word ptr ds:[RANGE_VALUE], ax
	xor	ax, ax
	cmp	cx, 1
	je	@@4
	mov	ax, word ptr ds:[DEBUG_RANGES_COUNT]
	inc	ax
@@4:	mov	word ptr ds:[RANGE_NEXT], ax
	push	cx
	push	bp
	push	si
	mov	si, RANGE_RECORD
	mov	cx, 9
	mov	bx, DEBUG_RANGES_POS
	mov	bp, DS_SEGMENT_SLOT
	call	WRITE_AT
	pop	si
	pop	bp
	pop	cx
	loop	@@1
	ret
; E6_SKIP: skip the rest of the record.
E6_SKIP:	mov	si, word ptr ds:[RECORD_END]
	jmp	E6_DONE
; P2_COMENT_E7: COMENT class E7h, the end of a scope: write its locals, then the scope itself.
P2_COMENT_E7:	push	si
	call	WRITE_LOCAL_SYMBOLS
	pop	si
	cmp	word ptr ds:[E5_SCOPE_STATE], 1
	je	@@4
	sub	word ptr ds:[SCOPE_STACK_TOP], 16h
	jl	@@3
	mov	bx, word ptr ds:[SCOPE_STACK_TOP]
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]
	lodsw
	sub	ax, word ptr es:[bx+SC_OFFSET]
	mov	word ptr es:[bx+SC_LENGTH], ax
	mov	ax, word ptr ds:[DEBUG_SEGMENT_BASE]
	add	word ptr es:[bx+SC_OFFSET], ax
	push	si
	mov	ax, word ptr es:[bx+SC_FILE_POS]
	mov	dx, word ptr es:[bx+SC_FILE_POS+2]
	mov	si, bx
	mov	cx, 0Ch
	mov	bx, DEBUG_SEGMENTS_PTR-2
	call	IMAGE_WRITE_FAR
	dec	word ptr ds:[DEBUG_SCOPE_DEPTH]
	cmp	word ptr ds:[HAS_SCOPE_CLASSES], 0
	je	@@1
	mov	si, word ptr ds:[SCOPE_STACK_TOP]
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]
	mov	cx, 4
	mov	ax, word ptr es:[si+SC_NUMBER]
	dec	ax
	mul	cx
	add	ax, word ptr ds:[DEBUG_SCOPE_CLASSES_POS]
	adc	dx, word ptr ds:[DEBUG_SCOPE_CLASSES_POS+2]
	add	si, 12h
	mov	bx, DEBUG_SEGMENTS_PTR-2
	call	IMAGE_WRITE_FAR
@@1:	pop	si
@@2:	ret
@@3:	call	CORRUPT_OBJECT
@@4:	dec	word ptr ds:[DEBUG_SCOPE_DEPTH]
	mov	si, word ptr ds:[RECORD_END]
	jmp	@@2
; WRITE_SOURCE_ENTRY: write a 6-byte source file entry, numbered by DEBUG_SOURCE_FILES_COUNT (also kept in CURRENT_SOURCE_FILE): AX and
; the two words at SI.
WRITE_SOURCE_ENTRY:	inc	word ptr ds:[DEBUG_SOURCE_FILES_COUNT]
	mov	bx, word ptr ds:[DEBUG_SOURCE_FILES_COUNT]
	mov	word ptr ds:[CURRENT_SOURCE_FILE], bx
	mov	di, DEBUG_RECORD
	mov	bx, di
	push	ds
	pop	es
	stosw
	movsw
	movsw
	push	si
	mov	si, bx
	mov	cx, 6
	mov	bp, DS_SEGMENT_SLOT
	mov	bx, DEBUG_SCOPES_POS-8
	call	WRITE_AT
	pop	si
	ret
; P2_COMENT_E8: COMENT class E8h: the source file of the lines that follow: index 0 is a new file, which is
; written; another index makes CURRENT_SOURCE_FILE one of the files written before.
P2_COMENT_E8:	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	cmp	si, word ptr ds:[RECORD_END]
	jae	@@2
	mov	ax, 1
	call	LOOKUP_NAME_SKIP
	call	WRITE_SOURCE_ENTRY
	jmp	@@3
@@2:	add	bx, word ptr ds:[MODULE_SOURCE_BASE]
	mov	word ptr ds:[CURRENT_SOURCE_FILE], bx
	mov	si, word ptr ds:[RECORD_END]
@@3:	ret
; P2_COMENT_SKIP: pass 2, a Borland COMENT class TLINK has nothing to do with.
P2_COMENT_SKIP:	mov	si, word ptr ds:[RECORD_END]
	ret
; P2_COMENT_ED: COMENT class EDh: write a C++ class with its parents, or a list of overloaded functions.
P2_COMENT_ED:	lodsb
	and	al, al
	je	@@4
	lodsb
	cbw
	and	al, al
	jns	@@1
	sub	al, 80h
	mov	ah, al
	lodsb
@@1:	add	word ptr ds:[DEBUG_OVERLOADS_COUNT], ax
	mov	cx, ax
@@2:	push	ds
	pop	es
	mov	di, DEBUG_RECORD
	lodsb
	cbw
	and	al, al
	jns	@@3
	sub	al, 80h
	mov	ah, al
	lodsb
@@3:	add	ax, word ptr ds:[MODULE_SOURCE_BASE]
	stosw
	movsw
	lodsb
	mov	ah, 0
	stosw
	push	cx
	xor	ax, ax
	call	LOOKUP_NAME_SKIP
	push	si
	mov	si, DEBUG_RECORD
	mov	word ptr [si+DEO_NAME], ax
	mov	cx, 8
	mov	bx, DEBUG_SCOPE_CLASSES_POS-4
	mov	bp, DS_SEGMENT_SLOT
	call	WRITE_AT
	pop	si
	pop	cx
	loop	@@2
	ret
@@4:	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@5
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@5:	inc	si
	push	bx
	mov	di, DEBUG_RECORD
	mov	ax, word ptr ds:[LAST_CLASS_NAME]
	mov	word ptr [di+DEC_NAME], ax
	lodsw
	mov	word ptr [di+DEC_WORD_8], ax
	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	je	@@8
	test	byte ptr ds:[MODULE_DEBUG_FLAGS], 2
	jne	@@7
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@6
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@6:	inc	si
	mov	ax, word ptr ds:[MEMBER_LIST_INDEX]
	add	ax, bx
	dec	ax
	mov	word ptr [di+DEC_MEMBER_LIST], ax
	jmp	@@9
@@7:	mov	ax, word ptr ds:[MEMBER_LIST_INDEX]
	mov	word ptr [di+DEC_MEMBER_LIST], ax
	mov	ax, word ptr ds:[DEBUG_MEMBERS_COUNT]
	inc	ax
	mov	word ptr ds:[MEMBER_LIST_INDEX], ax
	jmp	@@9
@@8:	call	READ_LIST_INDEX
	mov	word ptr [di+DEC_MEMBER_LIST], bx
@@9:	lodsb
	mov	byte ptr [di+DEC_FLAGS], al
	mov	ax, word ptr ds:[DEBUG_PARENTS_COUNT]
	inc	ax
	mov	word ptr [di], ax
	lodsb
	cbw
	and	al, al
	jns	@@10
	sub	al, 80h
	mov	ah, al
	lodsb
@@10:	mov	word ptr [di+DEC_PARENT_COUNT], ax
	add	word ptr ds:[DEBUG_PARENTS_COUNT], ax
	mov	cx, ax
	pop	ax
	push	si
	push	cx
	add	ax, word ptr ds:[MODULE_CLASS_BASE]
	dec	ax
	mov	cx, 0Bh
	mul	cx
	add	ax, word ptr ds:[DEBUG_CLASSES_POS]
	adc	dx, word ptr ds:[DEBUG_CLASSES_POS+2]
	mov	si, DEBUG_RECORD
	mov	bx, DS_SEGMENT_SLOT
	call	IMAGE_WRITE_FAR
	pop	cx
	pop	si
	jcxz	@@12
	mov	bx, si
	mov	dx, cx
	mov	ax, word ptr ds:[MODULE_CLASS_BASE]
@@11:	add	word ptr [bx], ax
	inc	bx
	inc	bx
	loop	@@11
	push	bx
	mov	cx, dx
	shl	cx, 1
	mov	bx, DEBUG_PARENTS_POS
	mov	bp, DS_SEGMENT_SLOT
	call	WRITE_AT
	pop	si
@@12:	inc	word ptr ds:[DEBUG_CLASSES_COUNT]
	ret
; P2_COMENT_F8: COMENT class F8h: the symbol number of the function goes in the outermost scope open.
P2_COMENT_F8:	call	SYMBOL_NUMBER_OF_NAME
	and	ax, ax
	jne	@@1
	mov	ax, 0FFFFh
@@1:	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]
	mov	word ptr es:[SC_FUNCTION_SYMBOL], ax
	ret
; P2_COMENT_EE: COMENT class EEh: keep the coverage offsets of a segment, moved by the segment's place, for
; FINISH_MODULE_DEBUG.
P2_COMENT_EE:	cmp	byte ptr ds:[OPTION_Z2], 1
	je	@@6
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	cmp	bx, 4000h
	jg	@@7
	dec	bx
	xchg	ax, bx
	mov	ah, size SEGMENT_ENTRY
	mul	ah
	xchg	ax, bx
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]
	xor	cx, cx
@@2:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	dx, word ptr es:[bx+SG_OFFSET]
	or	cx, cx
	je	@@3
	mov	dx, cx
@@3:	les	di, dword ptr ds:[COVERAGE_BUFFER_PTR]
	mov	word ptr es:[di], bx
	inc	di
	inc	di
	mov	cx, word ptr ds:[RECORD_END]
	sub	cx, si
	shr	cx, 1
	mov	word ptr es:[di], cx
	inc	di
	inc	di
	jcxz	@@5
@@4:	lodsw
	add	ax, dx
	stosw
	mov	word ptr ds:[COVERAGE_BUFFER_PTR], di
	loop	@@4
@@5:	ret
@@6:	mov	si, word ptr ds:[RECORD_END]
	jmp	@@5
@@7:	sub	bx, 4001h
	shl	bx, 1
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]
	LOADTAB	es, <EXTERN_TABLE_SEG>
	mov	bx, word ptr es:[bx]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>
	pop	bx
	mov	ax, word ptr es:[bx+SY_MODULE]
	cmp	ax, word ptr ds:[PASS2_MODULE]
	jne	@@8
	mov	cx, word ptr es:[bx+SY_OFFSET]
	mov	bx, word ptr es:[bx]
	jmp	@@2
@@8:	mov	si, word ptr ds:[RECORD_END]
	jmp	@@5

; pass 2: the handlers of the COMENT classes E2h..F8h
PASS2_COMENT_CLASSES	dw	P2_COMENT_E2, P2_E3_START, P2_COMENT_E4, P2_COMENT_E5
	dw	P2_E6_START, P2_COMENT_E7, P2_COMENT_E8, P2_COMENT_SKIP
	dw	P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_ED
	dw	P2_COMENT_EE, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP
	dw	P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP
	dw	P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_F8
; COMENT2: pass 2, COMENT (88h).
COMENT2:	lodsw
	mov	byte ptr ds:[LAST_COMENT_CLASS], ah
	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0
	je	@@1
ifndef	IDE
	cmp	byte ptr ds:[FILE_NO_DEBUG], 0
	jne	@@1
endif
	test	byte ptr ds:[MODULE_DEBUG_FLAGS], 1
	jne	@@1
	mov	bl, ah
	xor	bh, bh
	sub	bx, 0E2h
	jl	@@1
	cmp	bx, 17h
	jae	@@1
	shl	bx, 1
	call	word ptr cs:PASS2_COMENT_CLASSES[bx]
	cmp	si, word ptr ds:[RECORD_END]
	je	@@1
	call	CORRUPT_OBJECT
@@1:	jmp	LEAVE_REST_OF_RECORD
; EXPAND_LIDATA_BLOCK: expand one iterated data block of a LIDATA record (a repeat count, then
; nested blocks or the data), recursively.
EXPAND_LIDATA_BLOCK:	push	ax
	lodsw
	xchg	ax, bx
ifndef	IDE
	mov	di, word ptr ds:[DATA_RECORD_32BIT]
	and	di, di
	je	@@2
	lodsw
	xchg	ax, di
endif
	jmp	@@2
@@1:	pop	si
@@2:	push	si
	lodsw
	or	ax, ax
	je	@@5
ifndef	IDE
	push	di
endif
	push	bx
@@3:	call	EXPAND_LIDATA_BLOCK
	dec	ax
	jne	@@3
	pop	bx
ifdef	IDE
	dec	bx
else
	pop	di
	sub	bx, 1
	sbb	di, 0
	jne	@@1
	or	bx, bx
endif
	jne	@@1
	jmp	@@6
@@4:	pop	si
@@5:	push	si
ifndef	IDE
	push	di
endif
	push	bx
	lodsb
	mov	ah, 0
	xchg	ax, cx
	call	STORE_IMAGE
	xchg	ax, cx
	pop	bx
ifdef	IDE
	dec	bx
else
	pop	di
	sub	bx, 1
	sbb	di, 0
	jne	@@4
	or	bx, bx
endif
	jne	@@4
	pop	ax
@@6:	pop	ax
	pop	ax
	ret
; P2_FLUSH_DATA: write the data record held from the last LEDATA (DATA_RECORD_KIND 0) or LIDATA
; (1, expanded by EXPAND_LIDATA_BLOCK), its fixups already applied, to the image at
; (DATA_SEGMENT_OVERLAY:(DATA_SEGMENT_FRAME + HEADER_PARAGRAPHS)) * 16 + DATA_RECORD_OFFSET (32
; bits), with one byte more in front when FAR_CALL_CARRY_BYTES is set (CHECK_FAR_CALL rewrote the
; opcode before the record); then no record is held (DATA_RECORD_KIND FFh). Keeps
; HELD_DATA_LAST_BYTE, HELD_DATA_END and HELD_DATA_SEGMENT for CHECK_FAR_CALL (FFFFh when no
; record was held). Called by LEDATA2, LIDATA2 and MODEND2.
P2_FLUSH_DATA:	push	si
	cmp	byte ptr ds:[DATA_RECORD_KIND], 0FFh
	je	@@5
	mov	cx, word ptr ds:[DATA_RECORD_LENGTH]
	mov	si, RECORD_DATA_BUFFER
	mov	bx, cx
	mov	al, byte ptr [bx+si-1]
	mov	byte ptr ds:[HELD_DATA_LAST_BYTE], al
	mov	bx, word ptr ds:[DATA_RECORD_OFFSET]
	mov	dx, cx
	add	dx, bx
	mov	word ptr ds:[HELD_DATA_END], dx
	mov	dx, word ptr ds:[RECORD_DATA_SEGMENT]
	mov	word ptr ds:[HELD_DATA_SEGMENT], dx
	sub	ax, ax
	xchg	byte ptr ds:[FAR_CALL_CARRY_BYTES], al
	add	cx, ax
	sub	si, ax
	sub	bx, ax
	mov	ax, word ptr ds:[DATA_SEGMENT_FRAME]
	add	ax, word ptr ds:[HEADER_PARAGRAPHS]
	mov	dl, byte ptr ds:[DATA_SEGMENT_OVERLAY]
	mov	dh, 0
	adc	dl, dh
	shl	ax, 1
	rcl	dx, 1
	shl	ax, 1
	rcl	dx, 1
	shl	ax, 1
	rcl	dx, 1
	shl	ax, 1
	rcl	dx, 1
	add	ax, bx
ifdef	IDE
	adc	dl, dh
else
	adc	dx, word ptr ds:[DATA_RECORD_OFFSET+2]
endif
	cmp	byte ptr ds:[DATA_RECORD_KIND], 1
	je	@@2
	call	STORE_IMAGE
@@1:	pop	si
	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh
	ret
@@2:	xchg	ax, cx
	add	ax, RECORD_DATA_BUFFER
	jmp	@@4
@@3:	call	EXPAND_LIDATA_BLOCK
@@4:	cmp	si, ax
	jb	@@3
	jmp	@@1
@@5:	mov	word ptr ds:[HELD_DATA_SEGMENT], 0FFFFh
	jmp	@@1
; CHECK_FAR_CALL: a pointer fixup whose target segment BX is the first segment of the frame
; holding the fixup (RECORD_DATA_SEGMENT), that frame being code or overlay (GE_KIND 1 or 3):
; if the opcode before the fixup at DX (DATA_BUFFER_OPCODE, or HELD_DATA_LAST_BYTE when the
; fixup starts a record continuing the held one) is a far call 9Ah, it becomes NOP, PUSH CS,
; CALL near (90h 0Eh E8h); a far jump EAh becomes NOP, NOP, JMP near (90h 90h E9h). The fixup
; then becomes a near offset 2 bytes on (DX += F802h: offset +2, pointer -> offset location),
; CX = the displacement from the next instruction, FIXUP_DEFAULT_OFFSET = FFFFh, and
; FAR_CALL_CARRY_BYTES = 1 when the opcode was in the previous record; returns carry set.
; Otherwise carry clear and nothing changed. Callers FIX_POINTER, DECODE_FIXUP (NE output).
CHECK_FAR_CALL:	push	di
	push	si
	push	ax
	mov	di, word ptr ds:[RECORD_DATA_SEGMENT]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	di, word ptr es:[di+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
	cmp	byte ptr es:[di+GE_KIND], 1
	je	@@1
	cmp	byte ptr es:[di+GE_KIND], 3
	jne	@@7
@@1:	cmp	bx, word ptr es:[di+GE_FIRST_SEGMENT]
	jne	@@7
	mov	di, 3FFh
	and	di, dx
	je	@@6
	mov	al, byte ptr [di+DATA_BUFFER_OPCODE]
@@2:	mov	si, word ptr [di+RECORD_DATA_BUFFER]
	cmp	al, 9Ah
	je	@@3
	cmp	al, 0EAh
	jne	@@7
	mov	word ptr [di+DATA_BUFFER_OPCODE], 9090h
	mov	byte ptr [di+RECORD_DATA_BUFFER+1], 0E9h
	jmp	@@4
@@3:	mov	word ptr [di+DATA_BUFFER_OPCODE], 0E90h
	mov	byte ptr [di+RECORD_DATA_BUFFER+1], 0E8h
@@4:	or	di, di
	jne	@@5
	mov	byte ptr ds:[FAR_CALL_CARRY_BYTES], 1
@@5:	add	dx, 0F802h
	mov	word ptr [di+RECORD_DATA_BUFFER+2], si
	sub	cx, di
	sub	cx, 4
	sub	cx, word ptr ds:[DATA_RECORD_OFFSET]
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh
	stc
	jmp	@@8
@@6:	mov	si, word ptr ds:[HELD_DATA_SEGMENT]
	cmp	si, word ptr ds:[RECORD_DATA_SEGMENT]
	jne	@@7
	mov	si, word ptr ds:[HELD_DATA_END]
	cmp	si, word ptr ds:[DATA_RECORD_OFFSET]
	jne	@@7
	mov	al, byte ptr ds:[HELD_DATA_LAST_BYTE]
	jmp	@@2
@@7:	clc
@@8:	pop	ax
	pop	si
	pop	di
	ret
; TARGET_OFFSET: the target offset of the fixup at DX in the record buffer: CX plus the word
; already there (or the default in FIXUP_DEFAULT_OFFSET), with the target's segment entry BX.
TARGET_OFFSET:	mov	di, 3FFh
	and	di, dx
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	bx, word ptr es:[bx+SG_STUB_SEGMENT]
	cmp	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0
	je	@@1
	cmp	word ptr [di+RECORD_DATA_BUFFER], 0
	jne	@@1
	mov	cx, word ptr ds:[FIXUP_DEFAULT_OFFSET]
	ret
@@1:	add	cx, word ptr [di+RECORD_DATA_BUFFER]
	mov	si, word ptr es:[bx+SG_PUBLICS]
	jmp	@@3
@@2:	mov	si, word ptr es:[si+SY_NEXT_IN_SEGMENT]
@@3:	cmp	si, -1
	je	@@4
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	cmp	cx, word ptr es:[si+SY_OFFSET]
	jne	@@2
	mov	word ptr [di+RECORD_DATA_BUFFER], 0
	mov	cx, word ptr es:[si+SY_STUB_OFFSET]
	ret
@@4:	sub	cx, word ptr [di+RECORD_DATA_BUFFER]
	ret

; the fixup handlers, by location type (bits 2-4 of the locat byte: lobyte, offset, base, pointer, hibyte, loader-resolved offset)
FIXUP_LOCATIONS	dw	FIX_LOBYTE, FIX_OFFSET, FIX_BASE, FIX_POINTER
	dw	FIX_LOBYTE, FIX_LOADER_OFFSET, FIX_LOBYTE, FIX_LOBYTE
; FIXUP_BY_LOCATION: (DECODE_IN_FRAME) segment BX is in the overlay class or @OVYDATA: go to
; the handler of the fixup's location type (FIXUP_LOCATIONS, bits 2-4 of DH), which may point
; the target at its overlay stub (stub segment in BX, stub offset in CX) or make a far call or
; jump near (CHECK_FAR_CALL). Saves DI, SI and AX; every handler returns through FIX_LOBYTE.
FIXUP_BY_LOCATION:	push	di
	push	si
	push	ax
	mov	ax, 1Ch
	and	al, dh
	shr	ax, 1
	xchg	ax, di
	jmp	word ptr cs:FIXUP_LOCATIONS[di]
; FIX_OFFSET: offset location: nothing for a target in @OVYDATA, for a fixup in a frame that
; is not code or overlay (GE_KIND 1 or 3), or for a target segment BX that is that frame's first
; segment; otherwise use the target's overlay stub (FIX_LOADER_OFFSET).
FIX_OFFSET:	mov	ax, word ptr ds:[OVYDATA_NAME]
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	cmp	ax, word ptr es:[bx+SD_CLASS]
	je	FIX_LOBYTE
	mov	di, word ptr ds:[RECORD_DATA_SEGMENT]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	di, word ptr es:[di+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
	cmp	byte ptr es:[di+GE_KIND], 1
	je	@@1
	cmp	byte ptr es:[di+GE_KIND], 3
	jne	FIX_LOBYTE
@@1:	cmp	bx, word ptr es:[di+GE_FIRST_SEGMENT]
	jne	FIX_LOADER_OFFSET
	jmp	FIX_LOBYTE
; FIX_POINTER: far pointer location: a target in @OVYDATA gets its stub segment
; (FIX_LOBYTE_SEGMENT); a far call or jump into the same code frame is made near (CHECK_FAR_CALL,
; done when it was); otherwise the target becomes its overlay stub (FIX_LOADER_OFFSET).
FIX_POINTER:	mov	ax, word ptr ds:[OVYDATA_NAME]
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	cmp	ax, word ptr es:[bx+SD_CLASS]
	je	FIX_LOBYTE_SEGMENT
	call	CHECK_FAR_CALL
	jb	FIX_LOBYTE
; FIX_LOADER_OFFSET: loader-resolved offset location, also the tail of FIX_OFFSET and
; FIX_POINTER: point the target at its overlay stub (TARGET_OFFSET): BX = the stub segment, CX =
; the external's stub offset (FIXUP_DEFAULT_OFFSET) when the word at the fixup is 0, else the
; SY_STUB_OFFSET of the overlay segment's public at the target offset (the word cleared); when
; no public is at that offset (SI = FFFFh), warn (FIXUP_OVERLAY_STUB).
FIX_LOADER_OFFSET:	call	TARGET_OFFSET
	cmp	si, -1
	je	FIXUP_OVERLAY_STUB
; FIX_LOBYTE: low byte, high byte and unknown locations: no overlay redirection; also the
; common exit of every FIXUP_LOCATIONS handler (restores AX, SI and DI).
FIX_LOBYTE:	pop	ax
	pop	si
	pop	di
	ret
; FIX_BASE: segment (base) location: the target segment becomes its overlay stub segment
; (FIX_LOBYTE_SEGMENT); for a target in @OVYDATA BASE_FIXUP_SEGMENT is also set to FFFFh.
FIX_BASE:	mov	ax, word ptr ds:[OVYDATA_NAME]
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	cmp	ax, word ptr es:[bx+SD_CLASS]
	jne	FIX_LOBYTE_SEGMENT
	mov	word ptr ds:[BASE_FIXUP_SEGMENT], 0FFFFh
; FIX_LOBYTE_SEGMENT: replace the target segment BX with its overlay stub segment (SG_STUB_SEGMENT) and return through FIX_LOBYTE.
FIX_LOBYTE_SEGMENT:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	bx, word ptr es:[bx+SG_STUB_SEGMENT]
	jmp	FIX_LOBYTE
; FIXUP_OVERLAY_STUB: (FIX_LOADER_OFFSET) no public of the overlay segment is at the target
; offset: warn "No stub for fixup at <segment>:<offset>" with the fixup's own segment
; (RECORD_DATA_SEGMENT) and offset, and return through FIX_LOBYTE with the offset unchanged (BX
; is already the stub segment).
FIXUP_OVERLAY_STUB:	push	si
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	si, word ptr es:[si+SD_NAME]
	mov	di, MESSAGE_NAME_1
	call	TAKE_NAME
	mov	ax, word ptr ds:[FIXUP_LOCAT_WORD]
	and	ax, 3FFh
	add	ax, word ptr ds:[DATA_RECORD_OFFSET]
	mov	di, MESSAGE_NAME_2
	push	ax
	mov	al, ah
	call	BYTE_IN_HEX
	pop	ax
	call	BYTE_IN_HEX
	mov	byte ptr [di], 0
	mov	ds, word ptr TABLES_SEGMENT
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	push	ds
	mov	ax, MESSAGE_NAME_2
	push	ax
	push	ds
	mov	ax, MESSAGE_NAME_1
	push	ax
	mov	cx, 8
	push	cx
	mov	ax, M_NO_STUB_FOR_FIXUP
	push	ax
	call	WARNING
	pop	si
	jmp	FIX_LOBYTE
; FIND_FP_FIXUP_NAME: (DECODE_FIXUP, NE output) for an absolute external ES:BX, look its name
; up among the nine floating-point fixup names (FP_NAME_ENTRIES: FIARQQ .. FJCRQQ, entered by
; PREDEFINE_NAMES); when found, the target value is 0 (CX, FIXUP_TARGET_HIGH), FIXUP_FLAGS gets
; 40h and the name is kept in FP_FIXUP_NAME, from which NE_FLOAT_OSFIXUP (called by
; FIXUPP2) makes an NE OS fixup for the first six names. Keeps AX, BX, SI.
FIND_FP_FIXUP_NAME:	push	ax
	push	bx
	push	si
	mov	ax, word ptr es:[bx+SY_NAME]
	mov	si, FP_NAME_ENTRIES
	mov	bx, 9
@@1:	cmp	ax, word ptr [si]
	je	@@3
	add	si, 2
	dec	bx
	jne	@@1
@@2:	pop	si
	pop	bx
	pop	ax
	ret
@@3:	xor	cx, cx
	mov	word ptr ds:[FIXUP_TARGET_HIGH], cx
	or	byte ptr ds:[FIXUP_FLAGS], 40h
	mov	word ptr ds:[FP_FIXUP_NAME], ax
	jmp	@@2
; DECODE_FIXUP: decode one fixup (FIXUPP2) or the start address (MODEND2): DX = the locat
; word (location in DH bits 2-4, M bit 40h, offset in the low 10 bits), SI at the fix data byte.
; Reads the frame and target (explicit or from the threads) and returns CX (high word in
; FIXUP_TARGET_HIGH) = the target value relative to the frame, BX = the frame's segment entry
; (a frame number for an absolute frame; FFFDh, with CX = SY_MODULE, for an imported target),
; DI = the fixup's offset in the record buffer, carry clear. Self-relative fixups have their
; location subtracted; DOS overlay targets are redirected to stubs (DECODE_IN_FRAME,
; FIXUP_BY_LOCATION); far calls into the same code frame are made near (CHECK_FAR_CALL) for NE
; output and in overlays; NE floating-point fixup names are marked (FIND_FP_FIXUP_NAME). Carry
; set after "Fixup overflow" or "Undefined symbol".
DECODE_FIXUP:	mov	word ptr ds:[FIXUP_LOCAT_WORD], dx
	xor	ax, ax
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], ax
	mov	word ptr ds:[FIXUP_LOCATION], ax
ifndef	IDE
	mov	word ptr ds:[FIXUP_LOCATION_HIGH], ax
endif
	mov	byte ptr ds:[FIXUP_FLAGS], al
	mov	word ptr ds:[FIXUP_TARGET_HIGH], ax
	dec	ax
	mov	word ptr ds:[FIXUP_TARGET_NAME], ax
	mov	word ptr ds:[FIXUP_TARGET_SYMBOL], ax
	lodsb
	mov	ah, al
	and	al, 0F0h
	js	@@2
	cmp	al, 30h
	jae	@@3
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	mov	bp, bx
	jmp	@@4
@@2:	shr	al, 1
	shr	al, 1
	shr	al, 1
	mov	bx, ax
	and	bx, 6
	mov	bp, word ptr [bx+FRAME_THREAD_INDEX]
	shr	bx, 1
	mov	al, byte ptr [bx+FRAME_THREAD_METHOD]
	jmp	@@4
@@3:	ja	@@4
	xchg	ax, bp
	lodsw
	xchg	ax, bp
@@4:	test	ah, 8
	jne	@@6
	test	ah, 4
	jne	@@10
	and	ah, 3
	cmp	ah, 3
	je	@@8
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@5
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@5:	inc	si
	xchg	ax, cx
	lodsw
	xchg	ax, cx
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 0
	je	@@12
	push	word ptr [si]
	inc	si
	inc	si
	pop	word ptr ds:[FIXUP_TARGET_HIGH]
endif
	jmp	@@12
@@6:	sub	cx, cx
	test	ah, 4
	jne	@@7
	xchg	ax, cx
	lodsw
	xchg	ax, cx
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 0
	je	@@7
	xchg	ax, bx
	lodsw
	xchg	ax, bx
	mov	word ptr ds:[FIXUP_TARGET_HIGH], bx
endif
@@7:	mov	bl, ah
	and	bx, 3
	mov	ah, byte ptr [bx+TARGET_THREAD_METHOD]
	shl	bx, 1
	mov	bx, word ptr [bx+TARGET_THREAD_INDEX]
	jmp	@@12
@@8:	mov	bx, word ptr [si]
	mov	cx, word ptr [si+2]
	add	si, 4
	jmp	@@12
@@9:	mov	bx, word ptr [si]
	add	si, 2
	jmp	@@12
@@10:	sub	cx, cx
	and	ah, 3
	cmp	ah, 3
	je	@@9
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@11
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@11:	inc	si
@@12:	cmp	ah, 2
	je	@@13
	ja	@@14
	or	ah, ah
	je	@@16
	jmp	@@20
@@13:	jmp	@@27
@@14:	jmp	@@35
@@15:	jmp	FIXUP_OVERFLOW
@@16:	cmp	bx, 4000h
	jle	@@17
	jmp	@@26
@@17:	or	byte ptr ds:[FIXUP_FLAGS], 4
	cmp	bx, word ptr ds:[MODULE_SEGMENT_COUNT]
	ja	@@15
	dec	bx
	xchg	ax, bx
	mov	ah, size SEGMENT_ENTRY
	mul	ah
	xchg	ax, bx
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	add	cx, word ptr es:[bx+SG_OFFSET]
ifndef	IDE
	xchg	ax, di
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]
	mov	ah, 0
	adc	word ptr ds:[FIXUP_TARGET_HIGH], ax
	xchg	ax, di
endif
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	test	byte ptr es:[bx+SD_ACBP], 0E0h
	je	@@18
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	di, word ptr es:[bx+SG_LEADER]
	or	byte ptr ds:[FIXUP_FLAGS], 10h
	jmp	@@21
@@18:	or	byte ptr ds:[FIXUP_FLAGS], 1
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	di, word ptr es:[bx]
	jmp	@@36
@@19:	mov	bx, word ptr es:[bx]
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	bx, word ptr es:[bx]
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	di, word ptr es:[bx+GE_FIRST_SEGMENT]
	jmp	@@21
@@20:	dec	bx
	shl	bx, 1
	shl	bx, 1
	add	bx, word ptr ds:[MODULE_GROUP_BASE]
	LOADTAB	es, <MODULE_GROUPS_SEG>
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	je	@@19
	mov	di, word ptr es:[bx]
	mov	bx, word ptr es:[bx+GD_FIRST_SEGMENT]
	push	di
	and	di, 7
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>
	pop	di
	mov	di, word ptr es:[di]
	mov	word ptr ds:[FRAME_GROUP_ENTRY], di
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	di, word ptr es:[bx+SG_FRAME]
	cmp	di, word ptr ds:[FRAME_GROUP_ENTRY]
	jne	@@24
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	di, word ptr es:[di+GE_FIRST_SEGMENT]
@@21:	test	dh, 40h
	je	@@22
	jmp	@@36
@@22:	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh
	push	ax
	mov	ax, 3FFh
	and	ax, dx
ifndef	IDE
	push	dx
	mov	dx, word ptr ds:[DATA_RECORD_OFFSET+2]
endif
	add	ax, word ptr ds:[DATA_RECORD_OFFSET]
ifndef	IDE
	adc	dx, 0
endif
	add	ax, 2
ifndef	IDE
	adc	dx, 0
	cmp	word ptr ds:[RECORD_IS_32BIT], 0
	je	@@23
	add	ax, 2
	adc	dx, 0
endif
@@23:	mov	word ptr ds:[FIXUP_LOCATION], ax
ifndef	IDE
	mov	word ptr ds:[FIXUP_LOCATION_HIGH], dx
	pop	dx
endif
	pop	ax
	jmp	@@36
@@24:	mov	di, word ptr es:[bx+SG_LEADER]
	jmp	@@21
@@25:	jmp	UNDEFINED_SYMBOL
@@26:	sub	bx, 4000h
@@27:	dec	bx
	shl	bx, 1
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]
	LOADTAB	es, <EXTERN_TABLE_SEG>
	mov	bx, word ptr es:[bx]
	mov	word ptr ds:[FIXUP_TARGET_SYMBOL], bx
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>
	pop	bx
	push	word ptr es:[bx+SY_NAME]
	pop	word ptr ds:[FIXUP_TARGET_NAME]
	test	byte ptr es:[bx+SY_FLAGS], SYF_EXTERNAL
	jne	@@25
	cmp	word ptr es:[bx], -1
	je	@@25
	add	cx, word ptr es:[bx+SY_OFFSET]
ifndef	IDE
	mov	di, word ptr es:[bx+SY_OFFSET+2]
	adc	word ptr ds:[FIXUP_TARGET_HIGH], di
endif
	test	dh, 40h
	je	@@28
	mov	di, word ptr es:[bx+SY_STUB_OFFSET]
	cmp	di, -1
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], di
	je	@@30
	jmp	@@31
@@28:	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh
	push	ax
	mov	ax, 3FFh
	and	ax, dx
ifndef	IDE
	push	dx
	mov	dx, word ptr ds:[DATA_RECORD_OFFSET+2]
endif
	add	ax, word ptr ds:[DATA_RECORD_OFFSET]
ifndef	IDE
	adc	dx, 0
endif
	add	ax, 2
ifndef	IDE
	adc	dx, 0
	cmp	word ptr ds:[RECORD_IS_32BIT], 0
	je	@@29
	add	ax, 2
	adc	dx, 0
endif
@@29:	mov	word ptr ds:[FIXUP_LOCATION], ax
ifndef	IDE
	mov	word ptr ds:[FIXUP_LOCATION_HIGH], dx
	pop	dx
endif
	pop	ax
@@30:	test	byte ptr es:[bx+SY_FLAGS], SYF_IMPORTED
	jne	@@32
	test	byte ptr es:[bx+SY_FLAGS], SYF_ABSOLUTE
	jne	@@33
@@31:	mov	di, word ptr es:[bx]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	bx, word ptr es:[di+SG_FRAME]
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	test	byte ptr es:[di+SD_ACBP], 0E0h
	je	@@35
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	di, word ptr es:[di+SG_LEADER]
	jmp	@@36
@@32:	mov	cx, word ptr es:[bx+SY_MODULE]
	mov	bx, 0FFFDh
	jmp	DECODE_DONE
@@33:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@34
	call	FIND_FP_FIXUP_NAME
@@34:	mov	bx, word ptr es:[bx]
@@35:	or	byte ptr ds:[FIXUP_FLAGS], 1
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh
	mov	di, bx
@@36:	mov	bx, bp
	cmp	al, 20h
	jbe	@@37
	jmp	@@50
@@37:	jne	@@38
	jmp	@@52
@@38:	or	al, al
	jne	@@44
	cmp	bx, 4000h
	jle	@@39
	jmp	@@51
@@39:	cmp	bx, word ptr ds:[MODULE_SEGMENT_COUNT]
	ja	@@42
	dec	bx
	xchg	ax, bx
	mov	ah, size SEGMENT_ENTRY
	mul	ah
	xchg	ax, bx
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]
@@40:	LOADTAB	es, <SEGDEF_TABLE_SEG>
	test	byte ptr es:[bx+SD_ACBP], 0E0h
	je	@@43
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	bx, word ptr es:[bx+SG_LEADER]
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	jne	@@41
	jmp	@@59
@@41:	or	byte ptr ds:[FIXUP_FLAGS], 4
	mov	ax, word ptr es:[bx+SG_OFFSET]
	and	al, 0F0h
	sub	cx, ax
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]
	mov	ah, 0
	sbb	word ptr ds:[FIXUP_TARGET_HIGH], ax
	or	byte ptr ds:[FIXUP_FLAGS], 10h
	jmp	@@59
@@42:	jmp	FIXUP_OVERFLOW
@@43:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	bx, word ptr es:[bx+SG_FRAME]
	jmp	@@53
@@44:	dec	bx
	jge	@@45
	jmp	@@49
@@45:	shl	bx, 1
	shl	bx, 1
	add	bx, word ptr ds:[MODULE_GROUP_BASE]
	LOADTAB	es, <MODULE_GROUPS_SEG>
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	je	@@48
	push	di
	mov	di, word ptr es:[bx]
	mov	bx, word ptr es:[bx+GD_FIRST_SEGMENT]
	push	di
	and	di, 7
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>
	pop	di
	mov	di, word ptr es:[di]
	mov	word ptr ds:[FRAME_GROUP_ENTRY], di
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	di, word ptr es:[bx+SG_FRAME]
	cmp	di, word ptr ds:[FRAME_GROUP_ENTRY]
	jne	@@46
	mov	bx, di
	pop	di
	jmp	@@58
@@46:	pop	di
	test	byte ptr ds:[FIXUP_FLAGS], 1
	je	@@47
	jmp	DECODE_OVERFLOW
@@47:	mov	bx, word ptr es:[bx+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	bx, word ptr es:[bx+GE_FIRST_SEGMENT]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	di, word ptr es:[di+SG_LEADER]
	or	byte ptr ds:[FIXUP_FLAGS], 4
	jmp	@@59
@@48:	mov	bx, word ptr es:[bx]
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	bx, word ptr es:[bx]
	or	byte ptr ds:[FIXUP_FLAGS], 10h
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	jmp	@@58
@@49:	inc	bx
	jmp	@@45
@@50:	cmp	al, 40h
	je	@@56
	jb	@@53
	jmp	@@55
@@51:	sub	bx, 4000h
@@52:	dec	bx
	shl	bx, 1
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]
	LOADTAB	es, <EXTERN_TABLE_SEG>
	mov	bx, word ptr es:[bx]
	mov	word ptr ds:[FIXUP_TARGET_SYMBOL], bx
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>
	pop	bx
	push	word ptr es:[bx+SY_NAME]
	pop	word ptr ds:[FIXUP_TARGET_NAME]
	test	byte ptr es:[bx+SY_FLAGS], SYF_EXTERNAL
	jne	@@54
	test	byte ptr es:[bx+SY_FLAGS], SYF_ABSOLUTE
	mov	bx, word ptr es:[bx]
	jne	@@53
	jmp	@@57
@@53:	or	byte ptr ds:[FIXUP_FLAGS], 2
	jmp	@@59
@@54:	jmp	UNDEFINED_SYMBOL
@@55:	mov	bx, di
	mov	al, byte ptr ds:[FIXUP_FLAGS]
	test	al, 1
	jne	@@53
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	je	@@59
	test	al, 4
	je	@@59
	jmp	@@40
@@56:	test	byte ptr ds:[FIXUP_FLAGS], 1
	jne	@@55
	mov	bx, word ptr ds:[RECORD_DATA_SEGMENT]
@@57:	LOADTAB	es, <SEGDEF_TABLE_SEG>
	test	byte ptr es:[bx+SD_ACBP], 0E0h
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	bx, word ptr es:[bx+SG_FRAME]
	je	@@53
@@58:	mov	di, word ptr es:[di+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	bx, word ptr es:[bx+GE_FIRST_SEGMENT]
	test	byte ptr ds:[FIXUP_FLAGS], 1
	jne	@@59
	mov	di, word ptr es:[di+GE_FIRST_SEGMENT]
@@59:	mov	al, byte ptr ds:[FIXUP_FLAGS]
	test	al, 3
	je	@@60
	jmp	DECODE_NO_FRAME
@@60:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	cmp	bx, di
	je	@@61
	jmp	DECODE_OTHER_FRAME
@@61:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	DECODE_IN_FRAME
	sub	cx, word ptr ds:[FIXUP_LOCATION]
ifndef	IDE
	push	dx
	mov	dx, word ptr ds:[FIXUP_TARGET_HIGH]
	sbb	dx, word ptr ds:[FIXUP_LOCATION_HIGH]
	mov	word ptr ds:[FIXUP_TARGET_HIGH], dx
	pop	dx
endif
	mov	al, 1Ch
	and	al, dh
	cmp	al, 0Ch
	je	@@62
	jmp	DECODE_DONE
@@62:	call	CHECK_FAR_CALL
	jmp	DECODE_DONE
; DECODE_IN_FRAME: (part of DECODE_FIXUP, DOS output) the target lies in the frame of the
; frame segment BX (BX is the target segment, or DECODE_OTHER_FRAME accepted the distance):
; subtract the location (FIXUP_LOCATION, 0 unless the fixup is self-relative); a self-relative
; fixup whose own frame (RECORD_DATA_SEGMENT) is not within 64K above BX's frame overflows.
; With /3 FIXUP_DEFAULT_OFFSET becomes FFFFh. When segment BX is in @OVYDATA, or is in the
; overlay class and FIXUP_DEFAULT_OFFSET is not FFFFh (0 for a segment or group target, the
; stub offset of an external), go through FIXUP_BY_LOCATION, first ADD_FRAME_BASE when AL bit 2
; is set (FIXUP_FLAGS bit 2 on the entry from DECODE_FIXUP) and SG_OFFSET & FFF0h is nonzero.
; Ends at DECODE_DONE. Entered from DECODE_OTHER_FRAME's other-frame path ES is still
; GROUP_TABLE_SEG, so the 64K check then reads the wrong table: bug (read, not run).
DECODE_IN_FRAME:	sub	cx, word ptr ds:[FIXUP_LOCATION]
ifndef	IDE
	push	dx
	mov	dx, word ptr ds:[FIXUP_TARGET_HIGH]
	sbb	dx, word ptr ds:[FIXUP_LOCATION_HIGH]
	mov	word ptr ds:[FIXUP_TARGET_HIGH], dx
	pop	dx
endif
	mov	al, 1Ch
	and	al, dh
	cmp	al, 0Ch
	jne	@@1
	call	CHECK_FAR_CALL
	jb	DECODE_DONE
@@1:
ifdef	IDE
	cmp	word ptr ds:[FIXUP_LOCATION], 0
else
	push	dx
	mov	dx, word ptr ds:[FIXUP_LOCATION]
	or	dx, word ptr ds:[FIXUP_LOCATION_HIGH]
	pop	dx
endif
	je	@@2
	push	di
	push	bx
	mov	di, word ptr es:[bx+SG_FRAME]
	mov	bx, word ptr ds:[RECORD_DATA_SEGMENT]
	mov	bx, word ptr es:[bx+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	bx, word ptr es:[bx+GE_PARAGRAPH]
	mov	di, word ptr es:[di+GE_PARAGRAPH]
	sub	bx, di
	cmp	bx, 1000h
	pop	bx
	pop	di
	jb	@@2
	jmp	DECODE_OVERFLOW
@@2:
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0
	je	@@3
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh
endif
@@3:	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	di, word ptr es:[bx+SD_CLASS]
	cmp	di, word ptr ds:[OVYDATA_NAME]
	je	@@4
	cmp	word ptr ds:[FIXUP_DEFAULT_OFFSET], -1
	je	DECODE_DONE
	mov	di, word ptr es:[bx+SD_CLASS]
	cmp	di, word ptr ds:[OVERLAY_CLASS_NAME]
	je	@@4
	cmp	di, word ptr ds:[OVYDATA_NAME]
	jne	DECODE_DONE
@@4:	test	al, 4
	je	@@5
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	test	word ptr es:[bx+SG_OFFSET], 0FFF0h
	je	@@5
	call	ADD_FRAME_BASE
@@5:	call	FIXUP_BY_LOCATION
; DECODE_DONE: DI = the fixup's offset in the record buffer, carry clear.
DECODE_DONE:	mov	di, 3FFh
	and	di, dx
	clc
	ret
; ADD_FRAME_BASE: (DECODE_IN_FRAME, overlay segment BX) segment BX starts past the first
; paragraph of its frame: when the frame (SG_FRAME) is not a data frame (GE_KIND 1 or more),
; add the paragraph part of the segment's offset (SG_OFFSET & FFF0h, SG_OFFSET_HI into
; FIXUP_TARGET_HIGH) to CX, clear FIXUP_FLAGS bit 2 and continue with the frame's first segment
; in BX; in a data frame (GE_KIND 0) drop the return address and report a fixup overflow
; (DECODE_OVERFLOW).
ADD_FRAME_BASE:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	di, word ptr es:[bx+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
	cmp	byte ptr es:[di+GE_KIND], 1
	jb	@@1
	and	byte ptr ds:[FIXUP_FLAGS], 0FBh
	mov	di, word ptr es:[di+GE_FIRST_SEGMENT]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	ax, word ptr es:[bx+SG_OFFSET]
	and	al, 0F0h
	add	cx, ax
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]
	mov	ah, 0
	adc	word ptr ds:[FIXUP_TARGET_HIGH], ax
	mov	bx, di
	ret
@@1:	pop	di
; DECODE_OVERFLOW: the fixup does not fit (FIXUP_OVERFLOW).
DECODE_OVERFLOW:	jmp	FIXUP_OVERFLOW
; DECODE_NO_FRAME: the target or the frame is absolute (FIXUP_FLAGS bit 0 target, bit 1
; frame): an absolute frame with a relocatable target is a fixup overflow (DECODE_OVERFLOW);
; otherwise the value in CX stands (DECODE_DONE). Clears BP.
DECODE_NO_FRAME:	sub	bp, bp
	and	al, 3
	cmp	al, 2
	je	DECODE_OVERFLOW
	jmp	DECODE_DONE
; DECODE_SAME_FRAME: target and frame are one segment: subtract the location (nothing refers
; to this entry).
DECODE_SAME_FRAME:	cmp	bx, di
	jne	DECODE_OTHER_FRAME
	sub	cx, word ptr ds:[FIXUP_LOCATION]
ifndef	IDE
	push	dx
	mov	dx, word ptr ds:[FIXUP_TARGET_HIGH]
	sbb	dx, word ptr ds:[FIXUP_LOCATION_HIGH]
	mov	word ptr ds:[FIXUP_TARGET_HIGH], dx
	pop	dx
endif
	jmp	DECODE_DONE
; DECODE_OTHER_FRAME: the target segment DI is not the frame segment BX: a fixup overflow for NE
; output or when the target is an overlay segment (SG_STUB_SEGMENT not FFFFh); in the same frame
; allowed when the target starts at or above the frame segment; in another frame the paragraph
; distance is added to CX, allowed when the frame starts at or below the target within 64K
; (ES is left at GROUP_TABLE_SEG). Allowed fixups go on at DECODE_IN_FRAME.
DECODE_OTHER_FRAME:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	jne	DECODE_OVERFLOW
	cmp	word ptr es:[di+SG_STUB_SEGMENT], -1
	jne	DECODE_OVERFLOW
	mov	ax, word ptr es:[bx+SG_FRAME]
	cmp	ax, word ptr es:[di+SG_FRAME]
	jne	@@2
	mov	ax, word ptr es:[di+SG_OFFSET]
	sub	ax, word ptr es:[bx+SG_OFFSET]
	mov	al, byte ptr es:[di+SG_OFFSET_HI]
	sbb	al, byte ptr es:[bx+SG_OFFSET_HI]
	jb	@@1
	jmp	DECODE_IN_FRAME
@@1:	add	cx, word ptr es:[bx+SG_OFFSET]
	sub	cx, word ptr es:[di+SG_OFFSET]
	adc	cl, byte ptr es:[bx+SG_OFFSET_HI]
	sbb	cl, byte ptr es:[di+SG_OFFSET_HI]
	jmp	DECODE_OVERFLOW
@@2:	push	bx
	push	di
	mov	di, word ptr es:[di+SG_FRAME]
	mov	bx, word ptr es:[bx+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	ax, word ptr es:[di+GE_PARAGRAPH]
	sub	ax, word ptr es:[bx+GE_PARAGRAPH]
	pop	di
	pop	bx
	test	ah, 0F0h
	jne	DECODE_OVERFLOW
	shl	ax, 1
	shl	ax, 1
	shl	ax, 1
	shl	ax, 1
	add	cx, ax
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	jb	@@3
	jmp	DECODE_IN_FRAME
@@3:	jmp	DECODE_OVERFLOW
; FIXUP_OVERFLOW: report a fixup whose value does not fit ("Fixup overflow at ...").
FIXUP_OVERFLOW:	push	dx
	push	si
	push	di
	push	cx
	xor	dx, dx
	mov	ax, word ptr ds:[FIXUP_LOCAT_WORD]
	and	ax, 3FFh
	add	ax, word ptr ds:[DATA_RECORD_OFFSET]
	adc	dx, word ptr ds:[DATA_RECORD_OFFSET+2]
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	sub	ax, word ptr es:[si+SG_OFFSET]
	sbb	dl, byte ptr es:[si+SG_OFFSET_HI]
	push	ax
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0
	je	@@1
	push	dx
endif
@@1:	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	si, word ptr es:[si]
	mov	di, MESSAGE_NAME_3
	call	TAKE_NAME
	mov	ax, MESSAGE_NAME_3
	push	ds
	push	ax
	mov	ax, offset FORMAT_16
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0
	je	@@2
	mov	ax, offset FORMAT_32
endif
@@2:	push	cs
	push	ax
	mov	ax, MESSAGE_NAME_1
	push	ds
	push	ax
	push	cs
	call	FORMAT_TEXT
	mov	si, word ptr ds:[FIXUP_TARGET_NAME]
	inc	si
	je	@@3
	dec	si
	mov	di, MESSAGE_NAME_2
	call	TAKE_NAME
	add	sp, 4
	jmp	@@6
@@3:	pop	ax
	mov	dx, word ptr ds:[FIXUP_TARGET_HIGH]
	add	ax, word ptr ds:[FIXUP_LOCATION]
ifndef	IDE
	adc	dx, word ptr ds:[FIXUP_LOCATION_HIGH]
endif
	pop	si
	push	ax
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0
	je	@@4
	push	dx
endif
@@4:	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	si, word ptr es:[si]
	mov	di, MESSAGE_NAME_3
	call	TAKE_NAME
	mov	ax, MESSAGE_NAME_3
	push	ds
	push	ax
	mov	ax, offset FORMAT_16
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0
	je	@@5
	mov	ax, offset FORMAT_32
endif
@@5:	push	cs
	push	ax
	push	ds
	mov	ax, MESSAGE_NAME_2
	push	ax
	push	cs
	call	FORMAT_TEXT
@@6:	mov	ax, MESSAGE_NAME_2
	push	ds
	push	ax
	mov	ax, MESSAGE_NAME_1
	push	ds
	push	ax
	mov	ax, 8
	push	ax
	mov	ax, M_FIXUP_OVERFLOW
	push	ax
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	call	ERROR
	pop	si
	pop	dx
	jmp	RETURN_CARRY
; UNDEFINED_SYMBOL: (DECODE_FIXUP) the fixup's target or frame external ES:BX is not defined:
; report "Undefined symbol" (demangled for a name starting with @) the first time only
; (SYF_UNDEF_REPORTED), and return with carry set.
UNDEFINED_SYMBOL:	test	byte ptr es:[bx+SY_FLAGS], SYF_UNDEF_REPORTED
	jne	RETURN_CARRY
	or	byte ptr es:[bx+SY_FLAGS], SYF_UNDEF_REPORTED
	mov	bx, word ptr ds:[FIXUP_TARGET_NAME]
	push	bx
	push	si
	mov	si, bx
	mov	di, MESSAGE_NAME_1
	push	ds
	push	di
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>
	pop	si
	cmp	byte ptr es:[si+NM_TEXT], 40h
	je	@@1
	call	TAKE_NAME
	jmp	@@2
@@1:	call	UNMANGLE_NAME
@@2:	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	mov	cx, 4
	push	cx
	mov	ax, M_UNDEFINED_SYMBOL
	push	ax
	call	ERROR
	pop	si
	pop	bx
; RETURN_CARRY: return with carry set: the error exit of FIXUP_OVERFLOW and UNDEFINED_SYMBOL
; (FIXUPP2 then skips the fixup; MODEND2 does not test it).
RETURN_CARRY:	stc
	ret
; COMPARE_CORRELATIONS: the sort comparison of the line correlations: the words at ES:SI and ES:DI
; (the buffer at CORRELATION_PTR), equal keys ordered by address.
COMPARE_CORRELATIONS:	push	ax
	push	es
	mov	es, word ptr ds:[CORRELATION_PTR+2]
	mov	ax, word ptr es:[si]
	cmp	ax, word ptr es:[di]
	jne	@@1
	cmp	si, di
@@1:	pop	es
	pop	ax
	ret
; FINISH_MODULE_DEBUG: (MODEND_DEBUG, when DEBUG_INFO_WANTED) finish the module's debug
; information: flush the kept local symbols (WRITE_LOCAL_SYMBOLS); fill the module record
; (DEBUG_MODULE_REC) with its first symbol and symbol count (from MODULE_FIRST_SYMBOL) and its correlation
; count, and write it; with class data write the 8-byte record DEBUG_MODEXT_RECORD (overload and class
; counts) and move MODULE_CLASS_BASE on; move MODULE_TYPE_BASE and DEBUG_TYPES_POS past the
; module's types; sort the line correlations by debug segment (COMPARE_CORRELATIONS), set each
; segment's DSG_CORREL_INDEX and DSG_CORREL_COUNT and write them; sort the COMENT EEh coverage
; records by segment (COMPARE_COVERAGE_RECORDS) and write their offsets (COVERAGE_OFFSETS_POS), with each
; segment's first offset number in the coverage segment table (COVERAGE_SEGMENTS_POS).
FINISH_MODULE_DEBUG:	push	bp
	cmp	byte ptr ds:[MODULE_DEBUG_KIND], 0
	je	@@22
	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	jne	@@1
	mov	word ptr ds:[SHARED_MEMBER_COUNT], 0
@@1:	test	byte ptr ds:[MODULE_DEBUG_FLAGS], 2
	jne	@@2
	mov	ax, word ptr ds:[DEBUG_MEMBERS_COUNT]
	mov	word ptr ds:[MEMBER_LIST_INDEX], ax
@@2:	call	WRITE_LOCAL_SYMBOLS
	mov	bx, DEBUG_MOD_SYMBOL_INDEX-4
	mov	di, DEBUG_NAMES_POOL_SIZE-4
	mov	ax, word ptr ds:[MODULE_FA_WORD]
	or	ax, ax
	je	@@3
	or	word ptr [di+DH_HAS_FA_WORDS], 1
@@3:	mov	cx, word ptr ds:[MODULE_FIRST_SYMBOL]
	mov	ax, word ptr [di+DH_SYMBOLS_COUNT]
	inc	ax
	jcxz	@@4
	sub	ax, cx
	xchg	ax, cx
	jmp	@@5
@@4:	xor	cx, cx
@@5:	mov	word ptr [bx+DM_SYMBOL_INDEX], ax
	mov	word ptr [bx+DM_SYMBOL_COUNT], cx
	mov	ax, word ptr ds:[DEBUG_MOD_SYMBOL_COUNT]
	and	ax, ax
	jne	@@6
	mov	word ptr ds:[DEBUG_MOD_SYMBOL_INDEX], ax
@@6:	mov	si, word ptr ds:[CORRELATION_COUNT]
	mov	word ptr ds:[DEBUG_MOD_CORR_COUNT], si
	mov	si, DEBUG_MOD_SYMBOL_INDEX-4
	mov	cx, 10h
	mov	bp, DS_SEGMENT_SLOT
	mov	bx, DEBUG_MODULES_POS
	call	WRITE_AT
	mov	ax, word ptr ds:[MODULE_FA_WORD]
	mov	word ptr ds:[FA_WORD_RECORD], ax
	xor	ax, ax
	mov	word ptr ds:[FA_WORD_RECORD+2], ax
	mov	si, FA_WORD_RECORD
	mov	cx, 4
	mov	bp, DS_SEGMENT_SLOT
	mov	bx, DEBUG_FA_WORDS_POS
	call	WRITE_AT
	cmp	word ptr ds:[DEBUG_MODEXT_COUNT], 0
	je	@@7
	mov	si, DEBUG_MODEXT_RECORD
	mov	ax, word ptr ds:[MODULE_OVERLOAD_COUNT]
	mov	word ptr [si+DMX_OVERLOAD_COUNT], ax
	mov	ax, word ptr ds:[MODULE_CLASS_COUNT]
	mov	word ptr [si+DMX_CLASS_COUNT], ax
	add	word ptr ds:[MODULE_CLASS_BASE], ax
	mov	cx, 8
	mov	bp, DS_SEGMENT_SLOT
	mov	bx, DEBUG_MODEXT_POS
	call	WRITE_AT
@@7:	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	je	@@8
	mov	ax, word ptr ds:[DEBUG_TYPES_COUNT]
	sub	ax, 17h
	mov	bx, word ptr ds:[MODULE_TYPE_BASE]
	mov	word ptr ds:[MODULE_TYPE_BASE], ax
	sub	ax, bx
	xor	dx, dx
	shl	ax, 1
	rcl	dx, 1
	shl	ax, 1
	rcl	dx, 1
	shl	ax, 1
	rcl	dx, 1
	add	word ptr ds:[DEBUG_TYPES_POS], ax
	adc	word ptr ds:[DEBUG_TYPES_POS_HIGH], dx
@@8:	cmp	word ptr ds:[MODULE_DEBUG_SEGMENTS], 0
	jne	@@9
	jmp	@@16
@@9:	cmp	word ptr ds:[CORRELATION_COUNT], 0
	jne	@@10
	jmp	@@16
@@10:	mov	cx, word ptr ds:[CORRELATION_COUNT]
	cmp	cx, 1
	jbe	@@11
	shl	cx, 1
	mov	bp, offset COMPARE_CORRELATIONS
	mov	es, word ptr ds:[CORRELATION_INDEX_PTR+2]
	call	SORT
@@11:	mov	ax, word ptr ds:[DEBUG_CORRELATIONS_COUNT]
	inc	ax
	mov	cx, word ptr ds:[CORRELATION_COUNT]
	add	word ptr ds:[DEBUG_CORRELATIONS_COUNT], cx
	xor	si, si
@@12:	mov	es, word ptr ds:[CORRELATION_INDEX_PTR+2]
	mov	di, word ptr es:[si]
	mov	es, word ptr ds:[CORRELATION_PTR+2]
	mov	bx, word ptr es:[di]
	mov	bp, bx
	dec	bx
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]
	mov	word ptr es:[bx+DSG_CORREL_INDEX], ax
	mov	es, word ptr ds:[CORRELATION_PTR+2]
	push	ds
	mov	ds, word ptr ds:[CORRELATION_INDEX_PTR+2]
	mov	dx, 1
	dec	cx
	je	@@14
@@13:	inc	si
	inc	si
	mov	di, word ptr [si]
	cmp	bp, word ptr es:[di]
	jne	@@14
	inc	dx
	loop	@@13
@@14:	pop	ds
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]
	mov	word ptr es:[bx+DSG_CORREL_COUNT], dx
	add	ax, dx
	inc	cx
	loop	@@12
	mov	cx, word ptr ds:[CORRELATION_COUNT]
	xor	bx, bx
@@15:	push	bx
	push	cx
	mov	es, word ptr ds:[CORRELATION_INDEX_PTR+2]
	mov	si, word ptr es:[bx]
	mov	cx, 8
	mov	bx, DEBUG_CLASSES_POS-4
	mov	bp, CORRELATION_INDEX_PTR-2
	call	WRITE_AT
	pop	cx
	pop	bx
	add	bx, 2
	loop	@@15
@@16:	mov	cx, word ptr ds:[MODULE_COVERAGE_COUNT]
	jcxz	@@17
	jmp	@@18
@@17:	jmp	@@22
@@18:	xor	si, si
	xor	di, di
	push	cx
@@19:	mov	es, word ptr ds:[COVERAGE_INDEX_PTR+2]
	mov	word ptr es:[di], si
	mov	es, word ptr ds:[COVERAGE_BUFFER_PTR+2]
	mov	dx, word ptr es:[si+CV_COUNT]
	shl	dx, 1
	add	si, 4
	add	si, dx
	inc	di
	inc	di
	loop	@@19
	pop	cx
	push	cx
	mov	bp, offset COMPARE_COVERAGE_RECORDS
	shl	cx, 1
	mov	es, word ptr ds:[COVERAGE_INDEX_PTR+2]
	call	SORT
	pop	cx
	xor	di, di
	mov	dx, 0FFFFh
@@20:	push	cx
	mov	es, word ptr ds:[COVERAGE_INDEX_PTR+2]
	mov	si, word ptr es:[di]
	mov	es, word ptr ds:[COVERAGE_BUFFER_PTR+2]
	mov	bx, word ptr es:[si]
	cmp	bx, dx
	je	@@21
	push	si
	mov	dx, bx
	push	dx
	call	FIND_DEBUG_SEGMENT
	xor	dx, dx
	mov	ax, si
	mov	bx, 10h
	div	bx
	shl	ax, 1
	mov	bx, DS_SEGMENT_SLOT
	mov	si, COVERAGE_OFFSET_INDEX
	mov	dx, word ptr ds:[COVERAGE_SEGMENTS_POS+2]
	add	ax, word ptr ds:[COVERAGE_SEGMENTS_POS]
	mov	cx, 2
	push	di
	call	IMAGE_WRITE_FAR
	pop	di
	pop	dx
	pop	si
@@21:	push	dx
	inc	si
	inc	si
	mov	es, word ptr ds:[COVERAGE_BUFFER_PTR+2]
	mov	cx, word ptr es:[si]
	add	word ptr ds:[COVERAGE_OFFSET_INDEX], cx
	shl	cx, 1
	inc	si
	inc	si
	mov	bx, COVERAGE_INDEX_PTR-2
	mov	dx, word ptr ds:[COVERAGE_OFFSETS_POS+2]
	mov	ax, word ptr ds:[COVERAGE_OFFSETS_POS]
	add	word ptr ds:[COVERAGE_OFFSETS_POS], cx
	adc	word ptr ds:[COVERAGE_OFFSETS_POS+2], 0
	push	di
	call	IMAGE_WRITE_FAR
	pop	di
	pop	dx
	pop	cx
	inc	di
	inc	di
	loop	@@20
	mov	word ptr ds:[COVERAGE_BUFFER_PTR], 0
@@22:	pop	bp
	ret
; MODEND2: pass 2, MODEND (8Ah): flush the held data; take the program start address from the
; first module whose MODEND gives one (type byte C1h while EXE_INITIAL_CS is FFFFh): error if it lies
; in an overlay, set EXE_INITIAL_IP/CS and START_IP/CS (NE: segment number; else frame paragraph);
; for COM output a nonzero segment, or an IP other than 100h with a .COM name, is fatal (COM_BAD_ENTRY).
; Then BAD_ENTRY_OFFSET, MODEND_DEBUG and MODEND_NEXT_MODULE follow.
MODEND2:	inc	byte ptr ds:[MODULE_NESTING]
	call	P2_FLUSH_DATA
	mov	al, byte ptr [si]
	cmp	al, 0C1h
ifdef	IDE
	jne	MODEND_DEBUG
	cmp	word ptr ds:[EXE_INITIAL_CS], -1
	jne	MODEND_DEBUG
else
	je	@@1
	jmp	MODEND_DEBUG
@@1:	cmp	word ptr ds:[EXE_INITIAL_CS], -1
	je	@@2
	jmp	MODEND_DEBUG
endif
@@2:	inc	si
	mov	dx, 0CC00h
	call	DECODE_FIXUP
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	push	si
	mov	si, bx
	call	SEGMENT_CLASS_KIND
	pop	si
	cmp	al, 2
	jl	@@3
	xor	cx, cx
	push	cx
	mov	ax, M_ENTRY_IN_OVERLAY
	push	ax
	call	ERROR
@@3:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	ax, word ptr es:[bx+SG_OFFSET]
	mov	bx, word ptr es:[bx+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@4
	mov	bx, word ptr es:[bx+GE_NUMBER]
	jmp	@@5
@@4:	mov	bx, word ptr es:[bx+GE_PARAGRAPH]
	test	byte ptr ds:[FIXUP_FLAGS], 4
	je	@@5
	push	cx
	mov	cl, 4
	shr	ax, cl
	add	bx, ax
	pop	cx
@@5:	mov	word ptr ds:[EXE_INITIAL_IP], cx
	mov	word ptr ds:[EXE_INITIAL_CS], bx
	mov	word ptr ds:[START_IP], cx
	mov	word ptr ds:[START_CS], bx
ifndef	IDE
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1
	jne	BAD_ENTRY_OFFSET
	and	bx, bx
	jne	COM_BAD_ENTRY
	cmp	cx, 100h
	je	BAD_ENTRY_OFFSET
	call	IS_COM_OUTPUT
	jne	BAD_ENTRY_OFFSET
; COM_BAD_ENTRY: a COM file's entry point must be 100h in the first segment.
COM_BAD_ENTRY:	xor	ax, ax
	push	ax
	mov	ax, M_COM_BAD_ENTRY
	push	ax
	call	FATAL
; BAD_ENTRY_OFFSET: (MODEND2, after a start address is taken) error "Invalid entry point offset"
; when the start address's offset in its frame does not fit 16 bits (FIXUP_TARGET_HIGH nonzero);
; sets LINK_ERROR_FLAGS value 1 (bad start address) and goes on.
BAD_ENTRY_OFFSET:	cmp	word ptr ds:[FIXUP_TARGET_HIGH], 0
	je	MODEND_DEBUG
	xor	ax, ax
	push	ax
	mov	ax, M_BAD_ENTRY_OFFSET
	push	ax
	call	ERROR
	or	byte ptr ds:[LINK_ERROR_FLAGS], 1
endif
; MODEND_DEBUG: (pass 2, MODEND) finish the module's debug information when it has any (DEBUG_INFO_WANTED).
MODEND_DEBUG:	mov	bx, word ptr ds:[HANDLER_SLOT_BEFORE]
	cmp	bx, offset PASS2_RECORDS+80h	; THEADR
	jne	@@1
	mov	bx, word ptr ds:[PREVIOUS_HANDLER_SLOT]
	cmp	bx, offset PASS2_RECORDS+88h	; COMENT
	jne	@@1
	cmp	byte ptr ds:[LAST_COMENT_CLASS], 0A0h
	jne	@@1
	jmp	SKIP_MODULE_PADDING
@@1:	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0
	je	MODEND_NEXT_MODULE
	call	FINISH_MODULE_DEBUG
; MODEND_NEXT_MODULE: (pass 2, end of a module: after MODEND, or from THEADR2's skip of an
; unlinked module) where reading goes next: returns for a module not from a library
; (MODULE_ORIGIN 0); for a library module skips the zero padding after the MODEND and reads on
; (NEXT_RECORD), or, with MODULE_ORIGIN 2 and the module not linked (MD_LINK_ORDER below 2),
; seeks to the next linked module (GO_TO_NEXT_LINKED_MODULE).
MODEND_NEXT_MODULE:	cmp	byte ptr ds:[MODULE_ORIGIN], 1
	jb	MODEND_RETURN
	je	SKIP_MODULE_PADDING
	mov	di, word ptr ds:[CURRENT_MODULE]
	push	si
	mov	si, MODULE_POOLS
	mov	si, word ptr [si+2]
	cmp	di, si
	pop	si
	jae	NEXT_MODULE_POOL
; CHECK_MODULE_LINKED: go on with the module of entry DI when it is linked, else seek to the next linked one.
CHECK_MODULE_LINKED:	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+MODULE_POOL_SEGMENTS>
	pop	di
	cmp	word ptr es:[di+MD_LINK_ORDER], 2
	jae	SKIP_MODULE_PADDING
	mov	di, word ptr ds:[PASS2_MODULE]
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+MODULE_POOL_SEGMENTS>
	pop	di
	jmp	GO_TO_NEXT_LINKED_MODULE
; SKIP_MODULE_PADDING: skip the zero bytes up to the library's next page.
SKIP_MODULE_PADDING:	mov	si, word ptr ds:[RECORD_END]
	inc	si
	push	ds
	pop	es
@@1:	mov	cx, word ptr ds:[INPUT_BUFFER_END]
	sub	cx, si
	cmp	cx, 2
	jae	@@2
	call	READ_MORE_INPUT
	jmp	@@1
@@2:	sub	ax, ax
	mov	di, si
	shr	cx, 1
	repe	scasw
	mov	si, di
	je	@@1
	dec	si
	dec	si
	cmp	byte ptr [si], 1
	adc	si, ax
	jmp	NEXT_RECORD
; NEXT_MODULE_POOL: the module entries go on in the next pool.
NEXT_MODULE_POOL:	and	di, 3
	inc	di
	mov	word ptr ds:[CURRENT_MODULE], di
	jmp	CHECK_MODULE_LINKED
MODEND_RETURN:	ret
; WRITE_LINE_NUMBERS: the line numbers of a LINNUM record (4 bytes each), written to the debug
; information; writes a source file entry first (named after the module) when
; CURRENT_SOURCE_FILE is FFFFh.
WRITE_LINE_NUMBERS:	push	si
	cmp	word ptr ds:[CURRENT_SOURCE_FILE], -1
	jne	@@1
	push	ax
	push	cx
	push	dx
	push	si
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh
	mov	ax, word ptr ds:[MODULE_NAME_ENTRY]
	call	WRITE_SOURCE_ENTRY
	pop	si
	pop	dx
	pop	cx
	pop	ax
@@1:	push	bx
	mov	bx, word ptr ds:[RECORD_END]
	sub	bx, si
	shr	bx, 1
	shr	bx, 1
	or	dx, dx
	je	@@2
	add	sp, 2
	cmp	dx, word ptr ds:[LAST_LINNUM_SEGMENT]
	jne	@@3
	mov	si, word ptr ds:[CORRELATION_FILL]
	sub	si, 8
	mov	es, word ptr ds:[CORRELATION_PTR+2]
	jmp	@@5
@@2:	pop	dx
	push	ax
	push	bx
	push	cx
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], 0FFFFh
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh
	mov	bx, dx
	jmp	@@4
@@3:	mov	word ptr ds:[LAST_LINNUM_SEGMENT], dx
	push	ax
	push	bx
	push	cx
	mov	bx, dx
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], bx
	dec	bx
	xchg	ax, bx
	mov	ah, size SEGMENT_ENTRY
	mul	ah
	xchg	ax, bx
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]
@@4:	call	FIND_DEBUG_SEGMENT
	mov	si, word ptr ds:[CORRELATION_FILL]
	add	word ptr ds:[CORRELATION_FILL], 8
	mov	es, word ptr ds:[CORRELATION_PTR+2]
	mov	word ptr es:[si], ax
	mov	ax, word ptr ds:[CURRENT_SOURCE_FILE]
	mov	word ptr es:[si+CR_SOURCE], ax
	mov	ax, word ptr ds:[DEBUG_LINES_COUNT]
	inc	ax
	mov	word ptr es:[si+CR_LINE_INDEX], ax
	mov	word ptr es:[si+CR_LINE_COUNT], 0
	push	es
	mov	es, word ptr ds:[CORRELATION_INDEX_PTR+2]
	mov	di, word ptr ds:[CORRELATION_INDEX_FILL]
	mov	ax, si
	stosw
	mov	word ptr ds:[CORRELATION_INDEX_FILL], di
	pop	es
	pop	cx
	pop	bx
	pop	ax
	inc	word ptr ds:[CORRELATION_COUNT]
@@5:	add	word ptr es:[si+CR_LINE_COUNT], bx
	add	word ptr ds:[DEBUG_LINES_COUNT], bx
	xchg	cx, bx
	pop	si
	mov	dx, si
	inc	si
	inc	si
	push	cx
@@6:	add	word ptr [si], bx
	add	si, 4
	loop	@@6
	mov	si, dx
	pop	cx
	shl	cx, 1
	shl	cx, 1
	mov	bp, DS_SEGMENT_SLOT
	mov	bx, DEBUG_SCOPES_POS-4
	call	WRITE_AT
	mov	si, word ptr ds:[RECORD_END]
	ret
; LINNUM2: pass 2, LINNUM (94h): the line numbers go to the debug information (WRITE_LINE_NUMBERS,
; when KEEP_DEBUG_RECORDS and the file's FILE_NO_DEBUG is 0) and to the map (/l, MAP_LINE_NUMBERS).
; A segment index above 4000h names a virtual segment external; its lines are used only when that
; symbol was defined from this module.
LINNUM2:
ifndef	IDE
	cmp	byte ptr ds:[FILE_NO_DEBUG], 0
	jne	@@1
endif
	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0
	jne	@@2
@@1:	cmp	byte ptr ds:[MAP_LINE_NUMBERS], 1
	je	@@2
	jmp	LEAVE_REST_OF_RECORD
@@2:	cmp	byte ptr [si], 80h
	sbb	si, -2
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@3
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@3:	inc	si
	cmp	bx, 4000h
	jle	@@4
	jmp	@@17
@@4:	mov	dx, bx
	dec	bx
	xchg	ax, bx
	mov	ah, size SEGMENT_ENTRY
	mul	ah
	xchg	ax, bx
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	cx, word ptr es:[bx+SG_OFFSET]
	mov	di, word ptr es:[bx+SG_FRAME]
@@5:
ifndef	IDE
	xor	bp, bp
	cmp	byte ptr ds:[USE32_PROCESSING], 0
	je	@@6
	xchg	ax, bp
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]
	mov	ah, 0
	xchg	ax, bp
endif
@@6:	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	ax, word ptr es:[di+GE_PARAGRAPH]
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@7
	mov	ax, word ptr es:[di+GE_NUMBER]
@@7:	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0
	je	@@9
ifndef	IDE
	cmp	byte ptr ds:[FILE_NO_DEBUG], 0
	jne	@@8
endif
	push	ax
	push	bx
	push	si
	push	bp
	call	WRITE_LINE_NUMBERS
	pop	bp
	pop	si
	pop	bx
	pop	ax
	xor	cx, cx
@@8:	cmp	byte ptr ds:[MAP_LINE_NUMBERS], 1
	je	@@9
	jmp	LEAVE_REST_OF_RECORD
@@9:	mov	dx, ax
	mov	di, word ptr ds:[OUTPUT_POINTER]
	cmp	bx, word ptr ds:[MAP_LINNUM_SEGMENT]
	mov	word ptr ds:[MAP_LINNUM_SEGMENT], bx
	je	@@10
	push	si
	call	PUT_INLINE
	db	11h, 'Line numbers for '
	call	WRITE_PATH_NAME
	mov	al, 28h
	call	EMIT_CHAR
	call	WRITE_NAME_OF_MODULE
	call	PUT_INLINE
	db	0Ah, ') segment '
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	si, word ptr es:[bx+SD_NAME]
	call	WRITE_ENTRYS_NAME
	call	END_LINE
	call	END_LINE
	pop	si
@@10:	xor	bx, bx
	jmp	@@14
@@11:	cmp	bx, 4
	jb	@@12
	call	END_LINE
	xor	bx, bx
@@12:	inc	bx
	lodsw
	push	cx
	mov	cx, 5
	call	PRINT_DECIMAL_PADDED
	pop	cx
	mov	al, 20h
	call	EMIT_CHAR
	mov	ax, dx
	call	WRITE_HEXWORD
	mov	al, 3Ah
	call	EMIT_CHAR
	lodsw
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0
	jne	@@15
endif
	add	ax, cx
@@13:	call	WRITE_HEXWORD
@@14:	cmp	si, word ptr ds:[RECORD_END]
	jb	@@11
	call	END_LINE
	mov	word ptr ds:[OUTPUT_POINTER], di
	jmp	LEAVE_REST_OF_RECORD
ifndef	IDE
@@15:	push	dx
	xor	dx, dx
	cmp	word ptr ds:[RECORD_IS_32BIT], 0
	je	@@16
	mov	dx, word ptr [si]
	inc	si
	inc	si
@@16:	add	ax, cx
	adc	dx, bp
	push	ax
	mov	ax, dx
	call	WRITE_HEXWORD
	pop	ax
	pop	dx
	jmp	@@13
endif
@@17:	sub	bx, 4001h
	shl	bx, 1
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]
	LOADTAB	es, <EXTERN_TABLE_SEG>
	mov	bx, word ptr es:[bx]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>
	pop	bx
	mov	ax, word ptr es:[bx+SY_MODULE]
	cmp	ax, word ptr ds:[PASS2_MODULE]
	jne	@@18
	mov	cx, word ptr es:[bx+SY_OFFSET]
	mov	bx, word ptr es:[bx]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	di, word ptr es:[bx+SG_FRAME]
	xor	dx, dx
	jmp	@@5
@@18:	jmp	LEAVE_REST_OF_RECORD
; LIDATA_RELOCATIONS: (FIXUPP2, relocation in a held LIDATA) record the relocation of the fixup
; at DI (offset in the LIDATA data) once for every repeated copy: walks the iterated blocks in
; RECORD_DATA_BUFFER, BX counting the offset in the expanded data, and for each copy of the leaf
; block that holds DI calls [RELOCATION_HANDLER] with DI = the fixup's offset in the expanded data
; for that copy. The data itself was already patched by FIXUPP2.
; bug (read, not run): for a 32-bit LIDATA the block count is read again from the repeat count's high word.
LIDATA_RELOCATIONS:	push	si
	mov	si, RECORD_DATA_BUFFER
	add	di, si
	sub	bx, bx
	mov	ax, word ptr ds:[DATA_RECORD_LENGTH]
	add	ax, RECORD_DATA_BUFFER
@@1:	push	ax
	call	RELOCATE_LIDATA_BLOCK
	pop	ax
	cmp	si, ax
	jb	@@1
	pop	si
	ret
; RELOCATE_LIDATA_BLOCK: for each time the data byte at DI is repeated in the LIDATA block at SI, call
; RELOCATION_HANDLER with its place (BX counts the bytes made).
RELOCATE_LIDATA_BLOCK:	push	bp
	push	cx
	lodsw
	mov	cx, ax
	mov	bp, si
ifndef	IDE
	cmp	word ptr ds:[DATA_RECORD_32BIT], 0
	je	@@1
	lodsw
endif
@@1:	mov	si, bp
	lodsw
	push	cx
	mov	cx, ax
	jcxz	@@3
@@2:	call	RELOCATE_LIDATA_BLOCK
	loop	@@2
	jmp	@@5
@@3:	lodsb
	sub	ah, ah
	cmp	di, si
	jb	@@4
	mov	dx, si
	add	dx, ax
	cmp	di, dx
	jae	@@4
	push	di
	sub	di, si
	add	di, bx
	call	word ptr ds:[RELOCATION_HANDLER]
	pop	di
@@4:	add	si, ax
	add	bx, ax
@@5:	pop	cx
	loop	@@1
	pop	cx
	pop	bp
	ret
; OVERLAY_ENTRY_AT, WRITE_RELOCATION: write a relocation entry (RELOC_ENTRY_SIZE bytes from
; [RELOC_ENTRY_BUFFER]: the 2-byte location OVERLAY_ENTRY_LOCATION for DOS overlays, the 8-byte NE record at
; NE_RELOC_TYPE) into the current frame's relocation table after its data, at GE_SIZE + GE_RELOC_COUNT
; entries (+2 for the NE count word), counting it in GE_RELOC_COUNT; OVERLAY_ENTRY_AT first keeps the
; place (DI plus the offset of the data record) in OVERLAY_ENTRY_LOCATION.
OVERLAY_ENTRY_AT:	add	di, word ptr ds:[DATA_RECORD_OFFSET]
	mov	word ptr ds:[OVERLAY_ENTRY_LOCATION], di
	sub	di, word ptr ds:[DATA_RECORD_OFFSET]
WRITE_RELOCATION:	nop
	push	si
	push	di
	push	ax
	push	bx
	push	cx
	push	dx
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	si, word ptr es:[si+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	ax, word ptr es:[si+GE_SIZE]
	mov	dx, word ptr es:[si+GE_RELOC_COUNT]
	inc	word ptr es:[si+GE_RELOC_COUNT]
	call	ADD_SCALED
	mov	bx, word ptr es:[si+GE_PARAGRAPH]
	mov	cl, byte ptr es:[si+GE_PARAGRAPH_HI]
	mov	ch, 0
	add	bx, word ptr ds:[HEADER_PARAGRAPHS]
	adc	cl, ch
	shl	bx, 1
	rcl	cx, 1
	shl	bx, 1
	rcl	cx, 1
	shl	bx, 1
	rcl	cx, 1
	shl	bx, 1
	rcl	cx, 1
	add	ax, bx
	adc	dx, cx
	mov	cx, word ptr ds:[RELOC_ENTRY_SIZE]
	mov	si, word ptr ds:[RELOC_ENTRY_BUFFER]
	call	STORE_IMAGE
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	di
	pop	si
	nop
	ret
; ADD_RELOCATION: a segment fixup: an EXE relocation (impossible in a COM file).
ADD_RELOCATION:	test	byte ptr ds:[FIXUP_FLAGS], 1
	je	@@2
	ret
ifdef	IDE
@@2:
else
@@1:	xor	ax, ax
	push	ax
	mov	ax, M_COM_RELOCATIONS
	push	ax
	call	FATAL
@@2:	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1
	je	@@1
endif
	inc	word ptr ds:[EXE_RELOC_COUNT]
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	bp
ifndef	IDE
	cmp	word ptr ds:[DATA_RECORD_32BIT], 0
	je	@@3
	xor	bx, bx
	add	di, word ptr ds:[DATA_RECORD_OFFSET]
	adc	bx, word ptr ds:[DATA_RECORD_OFFSET+2]
	je	@@4
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	xor	ax, ax
	push	ax
	mov	ax, M_RELOC_OFFSET_OVERFLOW
	push	ax
	call	FATAL
endif
@@3:	add	di, word ptr ds:[DATA_RECORD_OFFSET]
@@4:	mov	word ptr ds:[RELOCATION_ITEM], di
	mov	di, word ptr ds:[DATA_SEGMENT_FRAME]
	mov	word ptr ds:[RELOCATION_ITEM+2], di
	mov	ax, word ptr ds:[RELOC_FILE_POS]
	mov	dx, word ptr ds:[RELOC_FILE_POS+2]
	mov	cx, 4
	add	word ptr ds:[RELOC_FILE_POS], cx
	adc	word ptr ds:[RELOC_FILE_POS+2], 0
	mov	si, RELOCATION_ITEM
	call	STORE_IMAGE
	pop	bp
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; FIXUPP2: pass 2, FIXUPP (9Ch): apply the fixups to the data just read.
; bug (seen by running): a frame thread's method is decoded with shl, not shr. Programs for DOS come here too: a word
; whose frame is a group, given by thread 0, gets a wrong offset without a message.
FIXUPP2:	jmp	@@17
@@1:	jmp	LEAVE_REST_OF_RECORD
@@2:	cbw
	mov	di, ax
	and	di, 3
	test	al, 40h
	jne	@@5
	shr	al, 1
	shr	al, 1
	and	al, 3
	mov	byte ptr [di+TARGET_THREAD_METHOD], al
	shl	di, 1
	cmp	al, 3
	je	@@4
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@3
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@3:	inc	si
	mov	word ptr [di+TARGET_THREAD_INDEX], bx
	jmp	@@17
@@4:	mov	bx, word ptr [si]
	add	si, 2
	mov	word ptr [di+TARGET_THREAD_INDEX], bx
	jmp	@@17
@@5:	shl	al, 1
	shl	al, 1
	and	al, 7
	mov	byte ptr [di+FRAME_THREAD_METHOD], al
	shl	di, 1
	cmp	al, 3
	je	@@7
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@6
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@6:	inc	si
	mov	word ptr [di+FRAME_THREAD_INDEX], bx
	jmp	@@17
@@7:	mov	bx, word ptr [si]
	add	si, 2
	mov	word ptr [di+FRAME_THREAD_INDEX], bx
	jmp	@@17
@@8:	cmp	bx, -3
	je	@@10
	cmp	dh, 4
	je	@@15
	jb	@@14
	cmp	dh, 10h
	ja	@@9
	je	@@13
@@9:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	bx, word ptr es:[bx]
@@10:	cmp	dh, 4
	jne	@@11
	and	byte ptr ds:[FIXUP_FLAGS], 0EFh
@@11:	call	NE_ADD_RELOCATION
	jmp	@@17
ifndef	IDE
@@12:	add	word ptr [di+RECORD_DATA_BUFFER], cx
	mov	ax, word ptr ds:[FIXUP_TARGET_HIGH]
	adc	word ptr [di+RECORD_DATA_BUFFER+2], ax
	jmp	@@17
endif
@@13:	mov	cl, ch
@@14:	add	byte ptr [di+RECORD_DATA_BUFFER], cl
	jmp	@@17
@@15:	add	word ptr [di+RECORD_DATA_BUFFER], cx
	test	byte ptr ds:[FIXUP_FLAGS], 40h
	je	@@17
	call	NE_FLOAT_OSFIXUP
	jmp	@@17
@@16:
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 1
	je	@@12
endif
	add	word ptr [di+RECORD_DATA_BUFFER], cx
@@17:	cmp	si, word ptr ds:[RECORD_END]
	jb	@@18
	jmp	@@1
@@18:	lodsb
	test	al, 80h
	jne	@@19
	jmp	@@2
@@19:	cmp	byte ptr ds:[DATA_RECORD_KIND], 0FFh
	jne	@@20
	jmp	@@1
@@20:	mov	dh, al
	mov	dl, byte ptr [si]
	inc	si
	call	DECODE_FIXUP
	jb	@@17
	and	dh, 1Ch
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	jne	@@8
	cmp	dh, 4
	je	@@16
	jb	@@14
	cmp	dh, 10h
ifdef	IDE
	ja	@@23A
else
	ja	@@23
endif
	je	@@13
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	cmp	dh, 8
	je	@@27
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 1
	je	@@22
endif
	add	word ptr [di+RECORD_DATA_BUFFER], cx
	inc	di
	inc	di
@@21:	mov	word ptr ds:[BASE_FIXUP_SEGMENT], 0FFFFh
	or	byte ptr ds:[FIXUP_FLAGS], 8
	jmp	@@28
ifdef	IDE
@@23A:
else
@@22:	add	word ptr [di+RECORD_DATA_BUFFER], cx
	push	ax
	mov	ax, word ptr ds:[FIXUP_TARGET_HIGH]
	add	word ptr [di+RECORD_DATA_BUFFER+2], ax
	pop	ax
	add	di, 4
	jmp	@@21
@@23:	cmp	byte ptr ds:[USE32_PROCESSING], 0
	jne	@@25
endif
	cmp	dh, 14h
ifdef	IDE
	je	@@16
else
	jne	@@24
	jmp	@@16
endif
@@24:	jmp	@@17
@@25:	add	word ptr [di+RECORD_DATA_BUFFER], cx
ifndef	IDE
	push	ax
	mov	ax, word ptr ds:[FIXUP_TARGET_HIGH]
	add	word ptr [di+RECORD_DATA_BUFFER+2], ax
	pop	ax
	add	di, 4
	cmp	dh, 14h
	jne	@@26
	jmp	@@17
@@26:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]
	mov	word ptr ds:[BASE_FIXUP_SEGMENT], 0FFFFh
	jmp	@@28
endif
@@27:	test	word ptr ds:[MODULE_COMENT_FLAGS], 1
	jne	@@28
	mov	word ptr ds:[BASE_FIXUP_SEGMENT], bx
@@28:	push	si
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]
	mov	dx, word ptr es:[si+SG_STUB_SEGMENT]
	test	byte ptr ds:[FIXUP_FLAGS], 1
	jne	@@29
	mov	cx, word ptr es:[bx+SG_OFFSET]
	mov	si, word ptr es:[bx+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
@@29:	cmp	dx, -1
	je	@@33
	mov	word ptr ds:[RELOCATION_HANDLER], offset OVERLAY_ENTRY_AT
	test	byte ptr ds:[FIXUP_FLAGS], 4
	je	@@31
@@30:	cmp	bx, word ptr es:[si+GE_FIRST_SEGMENT]
	je	@@31
	add	si, 14h
	cmp	si, word ptr ds:[GROUP_TABLE_END]
	jb	@@30
	mov	ax, 1
	call	LINKER_FAULT
@@31:	mov	bx, word ptr es:[si+GE_NUMBER]
	dec	bx
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	pop	si
	cmp	dx, word ptr ds:[BASE_FIXUP_SEGMENT]
	jne	@@32
	or	bl, 1
	jmp	@@34
@@32:	test	byte ptr ds:[FIXUP_FLAGS], 8
	je	@@34
	jmp	@@34
@@33:	mov	word ptr ds:[RELOCATION_HANDLER], offset ADD_RELOCATION
	test	byte ptr ds:[FIXUP_FLAGS], 1
	jne	@@36
	cmp	byte ptr es:[si+GE_PARAGRAPH_HI], 0
	jne	@@35
	mov	bx, word ptr es:[si+GE_PARAGRAPH]
	pop	si
	test	byte ptr ds:[FIXUP_FLAGS], 4
	je	@@34
	xchg	ax, cx
	mov	cl, 4
	shr	ax, cl
	add	bx, ax
@@34:	add	word ptr [di+RECORD_DATA_BUFFER], bx
	cmp	byte ptr ds:[DATA_RECORD_KIND], 1
	je	@@37
	call	word ptr ds:[RELOCATION_HANDLER]
	jmp	@@17
@@35:	xor	ax, ax
	push	ax
	mov	ax, M_RELOC_OVER_1MEG
	push	ax
	call	FATAL
@@36:	pop	si
	jmp	@@34
@@37:	call	LIDATA_RELOCATIONS
	jmp	@@17
; START_DATA_RECORD: hold the LEDATA/LIDATA data for segment entry BX (in RECORD_DATA_SEGMENT): AX is
; the base offset (SG_OFFSET, or SY_OFFSET for a virtual segment); keeps the frame (DATA_SEGMENT_FRAME)
; and its high byte (DATA_SEGMENT_OVERLAY), reads the record's offset at SI (32 bit when RECORD_IS_32BIT)
; plus the base into DATA_RECORD_OFFSET, and copies the rest of the record to RECORD_DATA_BUFFER
; (DATA_RECORD_LENGTH bytes).
START_DATA_RECORD:	push	bp
	mov	bp, sp
	lea	sp, [bp-4]
	mov	word ptr [bp+SDR_BASE_LOW], ax
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]
	mov	ah, 0
	mov	word ptr [bp+SDR_BASE_HIGH], ax
	mov	word ptr ds:[RECORD_DATA_SEGMENT], bx
	mov	bx, word ptr es:[bx+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	ax, word ptr es:[bx+GE_PARAGRAPH]
	mov	word ptr ds:[DATA_SEGMENT_FRAME], ax
	mov	dl, byte ptr es:[bx+GE_PARAGRAPH_HI]
	mov	byte ptr ds:[DATA_SEGMENT_OVERLAY], dl
	lodsw
	xor	dx, dx
ifndef	IDE
	mov	cx, word ptr ds:[RECORD_IS_32BIT]
	mov	word ptr ds:[DATA_RECORD_32BIT], cx
	jcxz	@@1
	xchg	ax, dx
	lodsw
	xchg	ax, dx
endif
@@1:	add	ax, word ptr [bp+SDR_BASE_LOW]
	adc	dx, word ptr [bp+SDR_BASE_HIGH]
ifndef	IDE
	mov	word ptr ds:[DATA_RECORD_OFFSET+2], dx
endif
	mov	word ptr ds:[DATA_RECORD_OFFSET], ax
	mov	cx, word ptr ds:[RECORD_END]
	sub	cx, si
	mov	word ptr ds:[DATA_RECORD_LENGTH], cx
	push	ds
	pop	es
	mov	di, RECORD_DATA_BUFFER
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	mov	sp, bp
	pop	bp
	ret
; LEDATA2: pass 2, LEDATA (A0h): data for the output.
LEDATA2:	call	P2_FLUSH_DATA
	mov	byte ptr ds:[DATA_RECORD_KIND], 0
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	cmp	bx, 4000h
	jle	DATA_SEGMENT_INDEX
; DATA_VIRDEF_SEGMENT: (LEDATA2, LIDATA2) segment index BX above 4000h: the data belongs to
; the external (index - 4000h) of the module's externals table, a virtual segment (VIRDEF); it is
; kept only when that symbol was defined from this module (SY_MODULE = PASS2_MODULE) and goes to
; the symbol's segment at its offset (START_DATA_RECORD); otherwise DATA_RECORD_KIND is set to FFh
; and the record dropped. Indexes up to 4000h go to DATA_SEGMENT_INDEX.
DATA_VIRDEF_SEGMENT:	sub	bx, 4001h
	shl	bx, 1
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]
	LOADTAB	es, <EXTERN_TABLE_SEG>
	mov	bx, word ptr es:[bx]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>
	pop	bx
	mov	ax, word ptr es:[bx+SY_MODULE]
	cmp	ax, word ptr ds:[PASS2_MODULE]
	jne	@@2
	mov	ax, word ptr es:[bx+SY_OFFSET]
	mov	bx, word ptr es:[bx]
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], bx
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	call	START_DATA_RECORD
@@1:	jmp	LEAVE_REST_OF_RECORD
@@2:	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh
	jmp	@@1
; LIDATA2: pass 2, LIDATA (A2h): iterated data for the output.
LIDATA2:	call	P2_FLUSH_DATA
	mov	byte ptr ds:[DATA_RECORD_KIND], 1
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	cmp	bx, 4000h
	jle	DATA_SEGMENT_INDEX
	jmp	DATA_VIRDEF_SEGMENT
; DATA_SEGMENT_INDEX: (LEDATA2, LIDATA2) segment index BX: the data goes to its segment entry unless that is absolute, dropped or __GHOST__.
DATA_SEGMENT_INDEX:	dec	bx
	xchg	ax, bx
	mov	ah, size SEGMENT_ENTRY
	mul	ah
	xchg	ax, bx
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], bx
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	test	byte ptr es:[bx+SD_ACBP], 0E0h
	je	@@2
	cmp	byte ptr es:[bx+SD_ACBP], 0FFh
	je	@@2
	mov	ax, word ptr es:[bx+SD_CLASS]
	cmp	ax, word ptr ds:[GHOST_NAME]
	je	@@2
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	ax, word ptr es:[bx+SG_OFFSET]
	call	START_DATA_RECORD
@@1:	jmp	LEAVE_REST_OF_RECORD
@@2:	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh
	jmp	@@1
; COMPARE_COVERAGE_RECORDS: the sort comparison of the coverage records (COVERAGE_BUFFER_PTR), by CV_SEGMENT: carry when the word at SI is
; below the word at DI, equal keys ordered by address.
COMPARE_COVERAGE_RECORDS:	push	ax
	mov	es, word ptr ds:[COVERAGE_BUFFER_PTR+2]
	mov	ax, word ptr es:[si]
	cmp	ax, word ptr es:[di]
	je	@@3
	jb	@@2
	clc
@@1:	mov	es, word ptr ds:[COVERAGE_INDEX_PTR+2]
	pop	ax
	ret
@@2:	stc
	jmp	@@1
@@3:	cmp	si, di
	jmp	@@1
	ret
CODE_END
	end
