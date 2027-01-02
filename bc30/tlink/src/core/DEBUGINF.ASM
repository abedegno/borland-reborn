; DEBUGINF.ASM: the debug information of the whole program, for Turbo Debugger: sizes, places in the file, segments and global symbols.
	include	LINKER.INC

SDC_MODULE	equ	-6	; current module entry (SI) while its counts are added
SDC_MODULE_POOL	equ	-8	; current module pool record, MODULE_POOLS stepping by 8
SDC_TYPE_MAP_SEG	equ	-0Ah	; segment of the type renumbering table being filled: TYPE_MAP_LOW, then TYPE_MAP_HIGH past 64K
SDC_START_POS_LOW	equ	-4	; low word of the file position where the debug tables start, subtracted to give DEBUG_INFO_SIZE
SDC_START_POS_HIGH	equ	-2	; high word of that position
FNE_NODE_NUMBER	equ	4	; of the chain node at BP: the debug name number stored with the name, returned in AX
FNE_NODE_NAME	equ	6	; of the chain node at BP: the counted name
SDC_SHARE_TYPES	equ	-0Ch	; SHARE_DEBUG_TYPES
SDC_SOURCE_FILES	equ	-0Eh	; source files of the modules before this one

; an entry of DEBUG_OUTPUT_TABLES, after its first word, the variable of the table's place
DOT_ENTRY_SIZE	equ	2	; bytes of an entry of the table
DOT_COUNT	equ	4	; the variable with its number of entries

CODE_BEGIN
DEBUG_TYPE_TABLE	db	0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 1, 0, 0, 2, 0
	db	80h, 0FFh, 0FFh, 0FFh, 7Fh, 0, 0, 0, 5, 0, 0, 2, 0, 0, 4, 0
	db	0, 80h, 0FFh, 0FFh, 0FFh, 7Fh, 0, 0, 6, 0, 0, 4, 0, 0, 6, 0
	db	0, 0, 0, 80h, 0FFh, 0FFh, 0FFh, 7Fh, 8, 0, 0, 1, 0, 0, 8, 0
	db	0, 0, 0, 0, 0FFh, 0, 0, 0, 9, 0, 0, 2, 0, 0, 0Ah, 0
	db	0, 0, 0, 0, 0FFh, 0FFh, 0, 0, 0Ah, 0, 0, 4, 0, 0, 0Ch, 0
	db	0, 0, 0, 0, 0FFh, 0FFh, 0FFh, 0FFh, 0Dh, 0, 0, 4, 0, 0, 0, 0
	db	0Fh, 0, 0, 8, 0, 0, 0, 0, 10h, 0, 0, 0Ah, 0, 0, 0, 0
	db	0Eh, 0, 0, 6, 0, 0, 0, 0, 28h, 0, 0, 1, 0, 0, 0, 0
	db	0Ch, 0, 0, 1, 0, 0, 13h, 0, 0, 0, 0, 0, 0FFh, 0, 0, 0
	db	7, 0, 0, 8, 0, 0, 0, 0, 0Bh, 0, 0, 8, 0, 0, 0, 0
	db	2Bh, 0, 0, 0Ah, 0, 0, 0, 0
DEBUG_OUTPUT_TABLES	dw	DEBUG_SYMBOLS_POS, 9, DEBUG_SYMBOLS_COUNT
	dw	DEBUG_MODULES_POS, 10h, DEBUG_MODULES_COUNT
	dw	DEBUG_SOURCES_POS, 6, DEBUG_SOURCE_FILES_COUNT
	dw	DEBUG_LINES_POS, 4, DEBUG_LINES_COUNT
	dw	DEBUG_SCOPES_POS, 0Ch, DEBUG_SCOPES_COUNT
	dw	DEBUG_SEGMENTS_POS, 10h, DEBUG_SEGMENTS_COUNT
	dw	DEBUG_CORRELATIONS_POS, 8, DEBUG_CORRELATIONS_COUNT
	dw	DEBUG_LOCALS_POS, 8, DEBUG_LOCALS_COUNT
	dw	DEBUG_TYPES_POS, 8, DEBUG_TYPES_COUNT
	dw	DEBUG_MEMBERS_POS, 5, DEBUG_MEMBERS_COUNT
	dw	DEBUG_CLASSES_POS, 0Bh, DEBUG_CLASSES_COUNT
	dw	DEBUG_PARENTS_POS, 2, DEBUG_PARENTS_COUNT
	dw	DEBUG_OVERLOADS_POS, 8, DEBUG_OVERLOADS_COUNT
	dw	DEBUG_SCOPE_CLASSES_POS, 4, DEBUG_SCOPE_CLASSES_COUNT
	dw	DEBUG_MODEXT_POS, 8, DEBUG_MODEXT_COUNT
	dw	COVERAGE_SEGMENTS_POS, 2, COVERAGE_SEGMENT_COUNT
	dw	COVERAGE_OFFSETS_POS, 2, DEBUG_COVERAGE_SIZE
	dw	DEBUG_DEFINITIONS_POS, 6, DEBUG_DEFINITIONS_COUNT
	dw	DEBUG_RANGES_POS, 9, DEBUG_RANGES_COUNT
; POOL_INIT_OR_DIE: NEWBLOCK, or FAIL_OUT_OF_MEMORY.
POOL_INIT_OR_DIE:	push	ds
	push	bx
	push	ax
	OUTCALL	NEWBLOCK
	and	ax, ax
	jne	@@1
	ret
@@1:	call	FAIL_OUT_OF_MEMORY
; DEBUG_OVERFLOW: too much debug information ("try fewer modules with debug info").
DEBUG_OVERFLOW:	xor	ax, ax
	push	ax
	mov	ax, M_DEBUG_OVERFLOW
	push	ax
	call	FATAL
; SHARED_DEBUG_OVERFLOW: as DEBUG_OVERFLOW, with /Vt already given: the message does not propose it.
SHARED_DEBUG_OVERFLOW:	xor	ax, ax
	push	ax
	mov	ax, M_DEBUG_OVERFLOW_2
	push	ax
	call	FATAL
TYPE_COUNT_BYTES	db	1, 1, 1, 1, 2, 2, 2, 1, 2, 2, 2, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 2, 1, 1, 1
	db	2, 2, 2, 1, 1, 1, 1, 1, 1, 2, 1, 1, 0, 2, 1, 0, 2, 0, 0, 2, 1, 1, 0, 0, 2
; NUMBER_MODULE_TYPES: (/Vt) give each type of module entry DS:SI that has none yet its number in the debug
; information; a type takes one or two (TYPE_COUNT_BYTES).
NUMBER_MODULE_TYPES:	cmp	word ptr [si+MD_TYPE_REF_COUNT], 0
	je	@@7
	push	si
	push	di
	push	cx
	push	bx
	push	ax
	mov	cx, word ptr [si+MD_TYPE_REF_COUNT]
	mov	di, word ptr [si+MD_TYPE_REF_START]
	mov	ds, TABLES_SEGMENT
@@1:	push	di
	push	si
	mov	si, TYPE_REF_POOLS+PL_SEG
	cmp	di, WORD_TABLE_HALF
	jb	@@2
	sub	di, WORD_TABLE_HALF
	mov	si, TYPE_REF_POOLS+1*POOL_STEP+PL_SEG
@@2:	LOADAT	es
	shl	di, 1
	pop	si
@@3:	cmp	word ptr es:[di], -1
	jne	@@5
	pop	di
	inc	di
	push	di
	push	si
	mov	si, TYPE_REF_POOLS+PL_SEG
	cmp	di, WORD_TABLE_HALF
	jb	@@4
	sub	di, WORD_TABLE_HALF
	mov	si, TYPE_REF_POOLS+1*POOL_STEP+PL_SEG
@@4:	LOADAT	es
	shl	di, 1
	pop	si
	jmp	@@3
@@5:	mov	di, word ptr es:[di]
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+TYPE_POOL_SEGS>
	pop	di
	cmp	word ptr es:[di+TY_NUMBER], -1
	jne	@@6
	mov	ax, word ptr ds:[DEBUG_TYPES_COUNT]
	mov	word ptr es:[di+TY_NUMBER], ax
	mov	al, byte ptr es:[di+TY_KIND]
	cbw
	mov	bx, offset TYPE_COUNT_BYTES
	xlat	cs:[bx]
	cbw
	add	word ptr ds:[DEBUG_TYPES_COUNT], ax
@@6:	pop	di
	inc	di
	loop	@@1
	pop	ax
	pop	bx
	pop	cx
	pop	di
	pop	si
@@7:	ret
; NUMBER_MODULE_LISTS: (/Vt) the same for the module's member lists; a list takes as many numbers as it has members.
NUMBER_MODULE_LISTS:	cmp	word ptr [si+MD_LIST_COUNT], 0
	je	@@4
	push	si
	push	di
	push	cx
	push	bx
	push	ax
	mov	cx, word ptr [si+MD_LIST_COUNT]
	mov	di, word ptr [si+MD_MEMBER_START]
	mov	ds, TABLES_SEGMENT
@@1:	push	di
	push	si
	mov	si, LIST_REF_POOLS+PL_SEG
	cmp	di, WORD_TABLE_HALF
	jb	@@2
	sub	di, WORD_TABLE_HALF
	mov	si, LIST_REF_POOLS+1*POOL_STEP+PL_SEG
@@2:	LOADAT	es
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
	mov	bx, word ptr es:[di+ML_LENGTH]
	cmp	word ptr es:[di+ML_NUMBER], -1
	jne	@@3
	mov	ax, word ptr ds:[DEBUG_MEMBERS_COUNT]
	mov	word ptr es:[di+ML_NUMBER], ax
	add	word ptr ds:[DEBUG_MEMBERS_COUNT], bx
@@3:	pop	di
	add	di, bx
	loop	@@1
	pop	ax
	pop	bx
	pop	cx
	pop	di
	pop	si
@@4:	ret
; SUM_DEBUG_COUNTS: (between the passes, debug information wanted) give every linked module its
; MD_DEBUG_NUMBER (DEBUG_MODULES_COUNT), add the pass 1 counts of each linked module with debug
; information to the debug header totals (DEBUG_HEADER_REC), number the global debug symbols
; (WALK_DEBUG_SYMBOLS); when a module that is not linked has debug types, build the type remap
; table (linked modules' types renumbered in order, unlinked ones' to 0) and rewrite through it
; each symbol's SY_DEBUG_TYPE at or above TYPE_MAP_BASE; work out the file position of each debug
; table after the image (DEBUG_OUTPUT_TABLES), DEBUG_NAMES_POS, DEBUG_INFO_SIZE and DEBUG_SYMBOL_NEXT_POS;
; then clear the header counts for pass 2 (types restart at 17h), allocate the pass 2 debug work
; buffers and write the 17h predefined types (DEBUG_TYPE_TABLE) at DEBUG_TYPES_POS.
SUM_DEBUG_COUNTS:	push	bp
	mov	bp, sp
	sub	sp, 0Eh
	xor	ax, ax
	mov	al, byte ptr ds:[SHARE_DEBUG_TYPES]
	mov	word ptr [bp+SDC_SHARE_TYPES], ax
	mov	si, MODULE_POOLS
	mov	word ptr [bp+SDC_MODULE_POOL], si
	xor	si, si
	mov	word ptr ds:[HAS_SCOPE_CLASSES], si
	mov	word ptr [bp+SDC_SOURCE_FILES], si
	mov	word ptr ds:[DEFINITIONS_TOTAL], si
	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	jne	@@1
	mov	word ptr ds:[DEBUG_TYPES_COUNT], 18h
	mov	word ptr ds:[DEBUG_MEMBERS_COUNT], 1
@@1:	push	ds
	pop	es
@@2:	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
ifdef	IDE
	LOADSEG	ds, <si+MODULE_POOL_SEGMENTS>
else
	mov	ds, word ptr es:[si+MODULE_POOL_SEGMENTS]
endif
	pop	si
	mov	bl, byte ptr [si+MD_DEBUG_KIND]
	mov	bh, 0
	and	bx, bx
	je	@@6
	cmp	word ptr [si+MD_LINK_ORDER], 2
	jb	@@6
	cmp	word ptr [bp+SDC_SHARE_TYPES], 1
	jne	@@3
	call	NUMBER_MODULE_TYPES
	mov	ds, TABLES_SEGMENT
	push	ds
	pop	es
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
ifdef	IDE
	LOADSEG	ds, <si+MODULE_POOL_SEGMENTS>
else
	mov	ds, word ptr es:[si+MODULE_POOL_SEGMENTS]
endif
	pop	si
	call	NUMBER_MODULE_LISTS
	mov	ds, TABLES_SEGMENT
	push	ds
	pop	es
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
ifdef	IDE
	LOADSEG	ds, <si+MODULE_POOL_SEGMENTS>
else
	mov	ds, word ptr es:[si+MODULE_POOL_SEGMENTS]
endif
	pop	si
@@3:	mov	ax, word ptr [bp+SDC_SOURCE_FILES]
	mov	word ptr [si+MD_SOURCE_FILE_BASE], ax
	mov	ax, word ptr [si+MD_SOURCE_FILES]
	add	word ptr [bp+SDC_SOURCE_FILES], ax
	inc	word ptr es:[DEBUG_MODULES_COUNT]
	mov	ax, word ptr es:[DEBUG_MODULES_COUNT]
	mov	word ptr [si+MD_DEBUG_NUMBER], ax
	mov	word ptr [bp+SDC_MODULE], si
	cmp	word ptr [bp+SDC_SHARE_TYPES], 1
	je	@@4
	lea	si, [si+MD_TYPE_COUNT]
	mov	di, DEBUG_TYPES_COUNT
	mov	cx, 3
	call	ADD_WORDS_CHECKED
	mov	si, word ptr [bp+SDC_MODULE]
@@4:	lea	si, [si+MD_LOCAL_COUNT]
	mov	di, DEBUG_SCOPES_COUNT-2
	mov	cx, 5
	call	ADD_WORDS_CHECKED
	mov	si, word ptr [bp+SDC_MODULE]
	mov	di, DEBUG_NAMES_POOL_SIZE-4
	cmp	word ptr [bp+SDC_SHARE_TYPES], 1
	jne	@@5
	mov	ax, word ptr [si+MD_SYMBOL_COUNT]
	add	word ptr es:[di+DH_SYMBOLS_COUNT], ax
@@5:	mov	ax, word ptr [si+MD_CORRELATIONS]
	add	word ptr es:[di+DH_CORRELATIONS_COUNT], ax
	mov	ax, word ptr [si+MD_CLASS_COUNT]
	add	word ptr es:[di+DH_CLASSES_COUNT], ax
	mov	ax, word ptr [si+MD_PARENT_COUNT]
	add	word ptr es:[di+DH_PARENTS_COUNT], ax
	mov	ax, word ptr [si+MD_OVERLOAD_COUNT]
	add	word ptr es:[di+DH_OVERLOADS_COUNT], ax
	mov	ax, word ptr [si+MD_DEFINITION_COUNT]
	add	word ptr es:[DEFINITIONS_TOTAL], ax
	mov	ax, word ptr [si+MD_RANGE_COUNT]
	add	word ptr es:[di+DH_RANGES_COUNT], ax
	mov	ax, word ptr [si+MD_COVERAGE_SIZE]
	add	word ptr es:[di+DH_COVERAGE_SIZE], ax
	mov	ax, word ptr [si+MD_COVERAGE_COUNT]
; bug (read, not run): this address is not a field of the debug header like the other sums, and nothing reads it: in
; TLINK 4.0 the same statement hit RECORD_DATA_SEGMENT.
	add	word ptr es:[COVERAGE_RECORD_TOTAL], ax
	mov	al, byte ptr [si+MD_COMPILER_FLAGS]
	or	byte ptr es:[HAS_SCOPE_CLASSES], al
	and	byte ptr [si+MD_COMPILER_FLAGS], 7Fh
@@6:	cmp	si, word ptr es:[LAST_MODULE_ENTRY]
	je	@@9
	add	si, word ptr cs:MODULE_ENTRY_SIZES[bx]
	push	es
	pop	ds
	push	di
	mov	di, word ptr [bp+SDC_MODULE_POOL]
	cmp	si, word ptr [di+PL_FREE]
	pop	di
	jae	@@7
	push	si
	add	si, size MODULE_ENTRY
	cmp	si, -80h
	pop	si
	jae	@@7
	jmp	@@2
@@7:	push	di
	mov	di, word ptr [bp+SDC_MODULE_POOL]
	cmp	di, MODULE_POOLS+2*POOL_STEP
	jbe	@@8
	pop	di
	jmp	@@9
@@8:	add	di, 8
	mov	word ptr [bp+SDC_MODULE_POOL], di
	and	si, 3
	inc	si
	pop	di
	jmp	@@2
@@9:	push	es
	pop	ds
	and	word ptr ds:[HAS_SCOPE_CLASSES], 80h
	cmp	word ptr [bp+SDC_SHARE_TYPES], 1
	jne	@@10
	dec	word ptr ds:[DEBUG_TYPES_COUNT]
	sub	word ptr ds:[DEBUG_MEMBERS_COUNT], 1
@@10:	push	bp
	mov	word ptr ds:[DEBUG_SYMBOL_NUMBER], 1
	mov	bp, offset ASSIGN_SYMBOL_NUMBER
	call	WALK_DEBUG_SYMBOLS
	pop	bp
	mov	di, DEBUG_NAMES_POOL_SIZE-4
	mov	ax, word ptr [di+DH_GLOBALS_COUNT]
	add	word ptr [di+DH_SYMBOLS_COUNT], ax
	add	word ptr [di+DH_TYPES_COUNT], 17h
	cmp	word ptr [bp+SDC_SHARE_TYPES], 1
	jne	@@11
	sub	word ptr [di+DH_TYPES_COUNT], 17h
@@11:	mov	word ptr [di+DH_SCOPE_CLASSES_COUNT], 0
	mov	ax, word ptr [di+DH_CLASSES_COUNT]
	mov	word ptr [di+DH_MODULE_CLASSES_COUNT], ax
	or	ax, word ptr [di+DH_OVERLOADS_COUNT]
	je	@@12
	mov	word ptr ds:[MODULE_CLASS_BASE], 0
	mov	ax, word ptr [di+DH_MODULES_COUNT]
	mov	word ptr [di+DH_MODULE_CLASSES_COUNT], ax
	cmp	word ptr ds:[HAS_SCOPE_CLASSES], 0
	je	@@12
	mov	ax, word ptr [di+DH_SCOPES_COUNT]
	mov	word ptr [di+DH_SCOPE_CLASSES_COUNT], ax
@@12:	mov	cx, 18h
	mov	si, MODULE_POOLS
	mov	word ptr [bp+SDC_MODULE_POOL], si
	xor	si, si
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	cmp	word ptr [bp+SDC_SHARE_TYPES], 1
	jne	@@13
	jmp	@@41
@@13:	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]
	and	bx, 0FFh
	je	@@14
	cmp	word ptr es:[si+MD_TYPE_COUNT], 0
	je	@@14
	cmp	word ptr es:[si+MD_LINK_ORDER], 2
	jb	@@19
	add	cx, word ptr es:[si+MD_TYPE_COUNT]
	jb	@@18
@@14:	cmp	si, word ptr ds:[LAST_MODULE_ENTRY]
	jne	@@15
	jmp	@@41
@@15:	add	si, word ptr cs:MODULE_ENTRY_SIZES[bx]
	push	di
	mov	di, word ptr [bp+SDC_MODULE_POOL]
	cmp	si, word ptr [di+PL_FREE]
	pop	di
	jae	@@16
	push	si
	add	si, size MODULE_ENTRY
	cmp	si, -80h
	pop	si
	jb	@@13
@@16:	push	di
	mov	di, word ptr [bp+SDC_MODULE_POOL]
	cmp	di, MODULE_POOLS+2*POOL_STEP
	jbe	@@17
	pop	di
	jmp	@@41
@@17:	add	di, 8
	mov	word ptr [bp+SDC_MODULE_POOL], di
	and	si, 3
	inc	si
	pop	di
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	jmp	@@13
@@18:	jmp	DEBUG_OVERFLOW
@@19:	mov	ax, word ptr ds:[DEBUG_TYPES_TOTAL]
	add	ax, 17h
	sub	ax, cx
	inc	ax
	mov	word ptr ds:[TYPE_MAP_BASE], cx
	push	si
	or	ax, ax
	jns	@@20
	push	ax
	mov	ax, 0FFFFh
	mov	bx, TYPE_MAP_LOW
	call	POOL_INIT_OR_DIE
	pop	ax
	sub	ax, 8000h
	shl	ax, 1
	mov	bx, TYPE_MAP_HIGH
	call	POOL_INIT_OR_DIE
	pop	si
	jmp	@@21
@@20:	shl	ax, 1
	mov	bx, TYPE_MAP_LOW
	call	POOL_INIT_OR_DIE
	pop	si
@@21:	mov	di, si
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	lea	di, [di+MODULE_POOLS]
	mov	word ptr [bp+SDC_MODULE_POOL], di
	xor	di, di
	mov	ax, word ptr ds:[TYPE_MAP_LOW]
	mov	word ptr [bp+SDC_TYPE_MAP_SEG], ax
	mov	ax, word ptr ds:[TYPE_MAP_BASE]
@@22:	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]
	and	bx, 0FFh
	je	@@30
	mov	cx, word ptr es:[si+MD_TYPE_COUNT]
	jcxz	@@30
	mov	dx, word ptr [bp+SDC_TYPE_MAP_SEG]
	cmp	dx, word ptr ds:[TYPE_MAP_HIGH]
	je	@@23
	push	di
	push	cx
	shl	cx, 1
	add	di, cx
	pop	cx
	pop	di
	jb	@@26
@@23:	cmp	word ptr es:[si+MD_LINK_ORDER], 2
	mov	es, dx
	jb	@@25
@@24:	stosw
	inc	ax
	loop	@@24
	jmp	@@30
@@25:	push	ax
	xor	ax, ax
	rep	stosw
	pop	ax
	jmp	@@30
@@26:	push	cx
	mov	cx, di
	neg	cx
	shr	cx, 1
	push	cx
	cmp	word ptr es:[si+MD_LINK_ORDER], 2
	mov	es, dx
	jb	@@29
@@27:	stosw
	inc	ax
	loop	@@27
	pop	dx
	pop	cx
	sub	cx, dx
	mov	dx, word ptr ds:[TYPE_MAP_HIGH]
	mov	word ptr [bp+SDC_TYPE_MAP_SEG], dx
	mov	es, dx
	xor	di, di
@@28:	stosw
	inc	ax
	loop	@@28
	jmp	@@30
@@29:	push	ax
	xor	ax, ax
	rep	stosw
	pop	ax
	pop	dx
	pop	cx
	sub	cx, dx
	mov	dx, word ptr ds:[TYPE_MAP_HIGH]
	mov	word ptr [bp+SDC_TYPE_MAP_SEG], dx
	mov	es, dx
	xor	di, di
	push	ax
	xor	ax, ax
	rep	stosw
	pop	ax
@@30:	cmp	si, word ptr ds:[LAST_MODULE_ENTRY]
	je	@@33
	add	si, word ptr cs:MODULE_ENTRY_SIZES[bx]
	push	di
	mov	di, word ptr [bp+SDC_MODULE_POOL]
	cmp	si, word ptr [di+PL_FREE]
	pop	di
	jae	@@31
	push	si
	add	si, size MODULE_ENTRY
	cmp	si, -80h
	pop	si
	jae	@@31
	jmp	@@22
@@31:	push	di
	mov	di, word ptr [bp+SDC_MODULE_POOL]
	cmp	di, MODULE_POOLS+2*POOL_STEP
	jbe	@@32
	pop	di
	jmp	@@33
@@32:	add	di, 8
	mov	word ptr [bp+SDC_MODULE_POOL], di
	and	si, 3
	inc	si
	pop	di
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	jmp	@@22
@@33:	sub	si, si
	push	si
	mov	bx, SYMBOL_POOLS
	mov	dx, word ptr ds:[SYMBOL_ENTRY_SIZE]
@@34:	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	mov	ax, word ptr [bx+PL_FREE]
	push	ds
	jmp	@@39
@@35:	pop	ds
	push	ds
	mov	di, word ptr es:[si+SY_DEBUG_TYPE]
	sub	di, word ptr ds:[TYPE_MAP_BASE]
	jb	@@38
	js	@@36
	shl	di, 1
	push	ax
	mov	ax, word ptr ds:[TYPE_MAP_LOW]
	mov	ds, ax
	pop	ax
	jmp	@@37
@@36:	sub	di, 8000h
	shl	di, 1
	pop	ds
	push	ds
	push	ax
	mov	ax, word ptr ds:[TYPE_MAP_HIGH]
	mov	ds, ax
	pop	ax
@@37:	mov	di, word ptr [di]
	mov	word ptr es:[si+SY_DEBUG_TYPE], di
@@38:	add	si, dx
@@39:	cmp	si, ax
	jb	@@35
	pop	ds
	cmp	bx, SYMBOL_POOLS+2*POOL_STEP
	ja	@@40
	add	bx, 8
	pop	si
	inc	si
	push	si
	jmp	@@34
@@40:	pop	ax
	push	ds
	mov	ax, TYPE_MAP_LOW
	push	ax
	OUTCALL	DISPOSEBLOCK
	cmp	word ptr ds:[TYPE_MAP_HIGH], -1
	je	@@41
	push	ds
	mov	ax, TYPE_MAP_HIGH
	push	ax
	OUTCALL	DISPOSEBLOCK
@@41:	xor	di, di
	mov	ax, 10h
	mul	word ptr ds:[HEADER_PARAGRAPHS]
	xchg	ax, si
	mov	di, dx
	add	si, word ptr ds:[IMAGE_SIZE]
	adc	di, word ptr ds:[IMAGE_SIZE+2]
	add	si, 0Fh
	adc	di, 0
	and	si, -10h
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@42
	add	si, 10h
	adc	di, 0
@@42:	add	si, 30h
	adc	di, 0
	cmp	word ptr ds:[DEBUG_COVERAGE_SIZE], 0
	je	@@43
	mov	ax, word ptr ds:[DEBUG_SEGMENTS_COUNT]
	mov	word ptr ds:[COVERAGE_SEGMENT_COUNT], ax
@@43:	xor	ax, ax
	mov	ax, 20h
	cmp	byte ptr ds:[OPTION_Z2], 1
	jne	@@44
	sub	ax, 14h
@@44:	add	si, ax
	adc	di, 0
	mov	word ptr ds:[DEBUG_EXTENSION_SIZE], ax
	mov	word ptr [bp+SDC_START_POS_LOW], si
	mov	word ptr [bp+SDC_START_POS_HIGH], di
	mov	ax, word ptr ds:[DEFINITIONS_TOTAL]
	mov	word ptr ds:[DEBUG_DEFINITIONS_COUNT], ax
	push	bp
	mov	bp, offset DEBUG_OUTPUT_TABLES
	mov	cx, 13h
@@45:	mov	bx, word ptr cs:[bp]
	mov	word ptr [bx], si
	mov	word ptr [bx+2], di
	mov	ax, word ptr cs:[bp+DOT_ENTRY_SIZE]
	mov	bx, word ptr cs:[bp+DOT_COUNT]
	mul	word ptr [bx]
	add	si, ax
	adc	di, dx
	add	bp, 6
	loop	@@45
	pop	bp
	mov	word ptr ds:[DEBUG_FA_WORDS_POS], si
	mov	word ptr ds:[DEBUG_FA_WORDS_POS+2], di
	mov	ax, word ptr ds:[DEBUG_MODULES_COUNT]
	shl	ax, 1
	shl	ax, 1
	add	si, ax
	adc	di, 0
	mov	word ptr ds:[DEBUG_NAMES_POS], si
	mov	word ptr ds:[DEBUG_NAMES_POS+2], di
	sub	si, word ptr [bp+SDC_START_POS_LOW]
	sbb	di, word ptr [bp+SDC_START_POS_HIGH]
	mov	word ptr ds:[DEBUG_INFO_SIZE], si
	mov	word ptr ds:[DEBUG_INFO_SIZE+2], di
	mov	di, DEBUG_NAMES_POOL_SIZE-4
	mov	ax, 9
	mul	word ptr [di+DH_GLOBALS_COUNT]
	add	ax, word ptr ds:[DEBUG_SYMBOLS_POS]
	adc	dx, word ptr ds:[DEBUG_SYMBOLS_POS+2]
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS], ax
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS+2], dx
	cmp	word ptr [bp+SDC_SHARE_TYPES], 1
	jne	@@46
	mov	word ptr ds:[SHARED_MEMBER_COUNT], 0
@@46:	mov	ax, word ptr [di+DH_GLOBALS_COUNT]
	mov	word ptr [di+DH_SYMBOLS_COUNT], ax
	mov	word ptr ds:[LAST_SYMBOL_NUMBER], ax
	xor	ax, ax
	mov	word ptr [di+DH_LINES_COUNT], ax
	mov	word ptr [di+DH_SCOPES_COUNT], ax
	mov	word ptr [di+DH_LOCALS_COUNT], ax
	cmp	word ptr [bp+SDC_SHARE_TYPES], 1
	je	@@47
	mov	word ptr [di+DH_TYPES_COUNT], 17h
	mov	word ptr [di+DH_MEMBERS_COUNT], ax
@@47:	mov	word ptr [di+DH_SOURCES_COUNT], ax
	mov	word ptr [di+DH_MODULES_COUNT], ax
	mov	word ptr [di+DH_SEGMENTS_COUNT], ax
	mov	word ptr [di+DH_CORRELATIONS_COUNT], ax
	mov	word ptr [di+DH_PARENTS_COUNT], ax
	mov	word ptr [di+DH_OVERLOADS_COUNT], ax
	mov	word ptr [di+DH_CLASSES_COUNT], ax
	mov	word ptr [di+DH_RANGES_COUNT], ax
	cmp	word ptr [bp+SDC_SHARE_TYPES], 1
	je	@@48
	mov	ax, 2*INPUT_BUFFER_SIZE
	mov	bx, NAME_CHAIN_TABLE+2
	call	POOL_INIT_OR_DIE
	mov	word ptr ds:[NAME_CHAIN_TABLE], 0
@@48:	mov	ax, 16h
	mul	word ptr ds:[MAX_MODULE_SCOPES]
	mov	bx, DEBUG_SEGMENTS_PTR-2
	call	POOL_INIT_OR_DIE
	mov	ax, 8
	mul	word ptr ds:[MAX_MODULE_CORRELATIONS]
	mov	bx, CORRELATION_INDEX_PTR-2
	call	POOL_INIT_OR_DIE
	mov	ax, word ptr ds:[MAX_MODULE_CORRELATIONS]
	shl	ax, 1
	mov	bx, LOCAL_SYMBOLS_PTR-2
	call	POOL_INIT_OR_DIE
	mov	ax, 0Fh
	mul	word ptr ds:[MAX_MODULE_LOCALS]
	mov	bx, LOCAL_LIST_PTR-2
	call	POOL_INIT_OR_DIE
	mov	ax, word ptr ds:[MAX_MODULE_LOCALS]
	shl	ax, 1
	mov	bx, SCOPE_STACK_TOP-2
	call	POOL_INIT_OR_DIE
	mov	ax, 7FDh
	mov	bx, NAME_BLOCK_HANDLES
	call	POOL_INIT_OR_DIE
	mov	ax, word ptr ds:[MAX_COVERAGE_OFFSETS]
	shl	ax, 1
	mov	bx, word ptr ds:[MAX_COVERAGE_RECORDS]
	shl	bx, 1
	shl	bx, 1
	add	ax, bx
	mov	bx, COVERAGE_INDEX_PTR-2
	call	POOL_INIT_OR_DIE
	mov	ax, word ptr ds:[MAX_COVERAGE_RECORDS]
	shl	ax, 1
	mov	bx, COVERAGE_OFFSETS_POS-2
	call	POOL_INIT_OR_DIE
	xor	ax, ax
	mov	word ptr ds:[SCOPE_STACK_PTR], ax
	mov	word ptr ds:[CORRELATION_PTR], ax
	mov	word ptr ds:[CORRELATION_INDEX_PTR], ax
	mov	word ptr ds:[LOCAL_SYMBOLS_PTR], ax
	mov	word ptr ds:[LOCAL_LIST_PTR], ax
	mov	word ptr ds:[DEBUG_SEGMENTS_PTR], ax
	mov	word ptr ds:[COVERAGE_BUFFER_PTR], ax
	mov	word ptr ds:[COVERAGE_INDEX_PTR], ax
	xor	ax, ax
	mov	word ptr ds:[NEW_NAME_COUNT], ax
	mov	word ptr ds:[NAME_BLOCK_FILL], ax
	mov	word ptr ds:[NAME_BLOCK_LIMIT], 7FDh
	mov	word ptr ds:[NAME_BLOCK_HANDLE], NAME_BLOCK_HANDLES
	mov	word ptr ds:[NAME_ENTRY_BYTES], ax
	mov	word ptr ds:[NAME_ENTRY_BYTES+2], ax
	mov	word ptr ds:[SYMBOL_DEBUG_NAME], ax
	cmp	word ptr [bp+SDC_SHARE_TYPES], 1
	je	@@49
	mov	word ptr ds:[MODULE_TYPE_BASE], ax
@@49:	mov	byte ptr ds:[HASH_LOOKUP_MODE], 2
	cmp	word ptr [bp+SDC_SHARE_TYPES], 1
	je	@@50
	les	di, dword ptr ds:[NAME_CHAIN_TABLE]
	mov	cx, INPUT_BUFFER_SIZE
	rep	stosw
@@50:	mov	ax, word ptr ds:[DEBUG_TYPES_POS]
	mov	dx, word ptr ds:[DEBUG_TYPES_POS_HIGH]
	mov	si, offset DEBUG_TYPE_TABLE
	mov	cx, 0B8h
	add	word ptr ds:[DEBUG_TYPES_POS], cx
	adc	word ptr ds:[DEBUG_TYPES_POS_HIGH], 0
ifdef	IDE
	mov	word ptr ds:[CODE_SEGMENT_WORD], cs
	mov	bx, CODE_SEGMENT_WORD
else
	mov	bx, LINKER_CODE_SEGMENT
endif
	call	IMAGE_WRITE_FAR
	call	WRITE_SYMBOL_DEFINITIONS
	cmp	word ptr [bp+SDC_SHARE_TYPES], 1
	jne	@@51
	mov	ax, PACKED_DEBUG_HEADER
@@51:	mov	sp, bp
	pop	bp
	ret
; WALK_DEBUG_SYMBOLS: call the routine in BP (ES:SI = the symbol) for each symbol in the
; sort list (SORT_LIST_SEG, up to SORT_LIST_END; the publics from BUILD_PUBLIC_LIST) that has a
; name (SY_NAME not FFFFh) and is linked (SYMBOL_IS_USED). SUM_DEBUG_COUNTS passes
; ASSIGN_SYMBOL_NUMBER, WRITE_DEBUG_TABLES passes WRITE_DEBUG_NAME.
WALK_DEBUG_SYMBOLS:	xor	bx, bx
	jmp	@@3
@@1:	LOADTAB	es, <SORT_LIST_SEG>
	mov	si, word ptr es:[bx]
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	cmp	word ptr es:[si+SY_NAME], -1
	je	@@2
	push	di
	mov	di, si
	call	SYMBOL_IS_USED
	pop	di
	jae	@@2
	push	bx
	push	bp
	call	bp
	pop	bp
	pop	bx
@@2:	inc	bx
	inc	bx
@@3:	cmp	bx, word ptr ds:[SORT_LIST_END]
	jb	@@1
	ret
; ASSIGN_SYMBOL_NUMBER: (WALK_DEBUG_SYMBOLS callback from SUM_DEBUG_COUNTS) give the
; symbol at ES:SI the next debug symbol number (DEBUG_SYMBOL_NUMBER), take its type from the
; name's NM_DEBUG_TYPE when SY_DEBUG_TYPE is 0, give its name the next debug name number
; (DEBUG_NAMES_COUNT, kept in NM_DEBUG_NAME), add the name's length+1 to DEBUG_NAMES_POOL_SIZE,
; and count it in DEBUG_GLOBALS_COUNT.
ASSIGN_SYMBOL_NUMBER:	mov	ax, word ptr ds:[DEBUG_SYMBOL_NUMBER]
	mov	word ptr es:[si+SY_DEBUG_NUMBER], ax
	inc	word ptr ds:[DEBUG_SYMBOL_NUMBER]
	mov	bx, word ptr es:[si+SY_NAME]
	cmp	word ptr es:[si+SY_DEBUG_TYPE], 0
	jne	@@1
	mov	bx, word ptr es:[si+SY_NAME]
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	ax, word ptr es:[bx+NM_DEBUG_TYPE]
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	mov	word ptr es:[si+SY_DEBUG_TYPE], ax
@@1:	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	al, byte ptr es:[bx+NM_LENGTH]
	and	ax, 3Fh
	inc	ax
	add	word ptr ds:[DEBUG_NAMES_POOL_SIZE], ax
	adc	word ptr ds:[DEBUG_NAMES_POOL_SIZE+2], 0
	inc	word ptr ds:[DEBUG_NAMES_COUNT]
	mov	ax, word ptr ds:[DEBUG_NAMES_COUNT]
	mov	word ptr es:[bx+NM_DEBUG_NAME], ax
	inc	word ptr ds:[DEBUG_GLOBALS_COUNT]
	ret
; WRITE_DEBUG_NAME: (WALK_DEBUG_SYMBOLS callback from WRITE_DEBUG_TABLES) write the
; name of the symbol at ES:SI, zero-terminated and without its length byte, at DEBUG_NAMES_POS
; (advancing it), set SYMBOL_DEBUG_NAME to the name's debug name number (NM_DEBUG_NAME), then
; WRITE_DEBUG_SYMBOL. Clears bits 6-7 of the name's NM_LENGTH in passing.
WRITE_DEBUG_NAME:	push	si
	push	ds
	mov	si, word ptr es:[si+SY_NAME]
	push	ds
	pop	es
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	ds, <si+NAME_POOL_SEGMENTS>
	pop	si
	mov	ax, word ptr [si+NM_DEBUG_NAME]
	mov	word ptr es:[SYMBOL_DEBUG_NAME], ax
	inc	si
	inc	si
	mov	cx, 3Fh
	and	cl, byte ptr [si]
	mov	byte ptr [si], cl
	inc	cx
	mov	bx, cx
	add	bx, si
	mov	al, 0
	xchg	byte ptr [bx], al
	pop	ds
	push	ax
	push	bx
	mov	ax, word ptr ds:[DEBUG_NAMES_POS]
	mov	dx, word ptr ds:[DEBUG_NAMES_POS+2]
	add	word ptr ds:[DEBUG_NAMES_POS], cx
	adc	word ptr ds:[DEBUG_NAMES_POS+2], 0
	dec	si
	dec	si
	mov	bx, si
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	lea	bx, [bx+NAME_POOL_SEGMENTS]
	push	si
	add	si, 3
	call	IMAGE_WRITE_FAR
	pop	si
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>
	pop	si
	pop	bx
	pop	ax
	mov	byte ptr es:[bx], al
	pop	si
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	call	WRITE_DEBUG_SYMBOL
	ret
; WRITE_SYMBOL_DEFINITION: (WALK_DEBUG_SYMBOLS callback from WRITE_SYMBOL_DEFINITIONS) write where the symbol
; ES:SI is defined, 6 bytes, when its module said so (COMENT E0h).
WRITE_SYMBOL_DEFINITION:	cmp	word ptr es:[si+SY_DEFINED_FILE], 0
	je	@@1
	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	mov	ax, word ptr ds:[DEBUG_DEFINITIONS_POS]
	mov	dx, word ptr ds:[DEBUG_DEFINITIONS_POS+2]
	mov	bx, word ptr es:[si+SY_MODULE]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>
	pop	bx
	mov	cx, word ptr es:[bx+MD_SOURCE_FILE_BASE]
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	add	cx, word ptr es:[si+SY_DEFINED_FILE]
	mov	word ptr ds:[DEBUG_RECORD+2], cx
	mov	cx, word ptr es:[si+SY_DEBUG_NUMBER]
	mov	word ptr ds:[DEBUG_RECORD], cx
	mov	cx, word ptr es:[si+SY_DEFINED_LINE]
	mov	word ptr ds:[DEBUG_RECORD+4], cx
	mov	si, DEBUG_RECORD
	mov	cx, 6
	call	STORE_IMAGE
	mov	word ptr ds:[DEBUG_DEFINITIONS_POS], ax
	mov	word ptr ds:[DEBUG_DEFINITIONS_POS+2], dx
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
@@1:	ret
; WRITE_SYMBOL_DEFINITIONS: WRITE_SYMBOL_DEFINITION for each symbol.
WRITE_SYMBOL_DEFINITIONS:	push	bp
	mov	bp, offset WRITE_SYMBOL_DEFINITION
	call	WALK_DEBUG_SYMBOLS
	pop	bp
	ret
; COMPARE_BY_FRAME: the sort comparison for segments: when their classes differ, the overlay
; class (OVERLAY_CLASS_NAME) and @OVYDATA (OVYDATA_NAME) go last; otherwise by frame (SG_FRAME), then offset
; in it (SG_OFFSET), then entry address.
COMPARE_BY_FRAME:	push	ax
	push	bx
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	ax, word ptr es:[si+SD_CLASS]
	mov	bx, word ptr es:[di+SD_CLASS]
	cmp	ax, bx
	je	@@3
	cmp	ax, word ptr ds:[OVERLAY_CLASS_NAME]
	je	@@2
	cmp	bx, word ptr ds:[OVERLAY_CLASS_NAME]
	je	@@1
	cmp	ax, word ptr ds:[OVYDATA_NAME]
	je	@@2
	cmp	bx, word ptr ds:[OVYDATA_NAME]
	jne	@@3
@@1:	stc
	jmp	@@4
@@2:	clc
	jmp	@@4
@@3:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	ax, word ptr es:[si+SG_FRAME]
	cmp	ax, word ptr es:[di+SG_FRAME]
	jne	@@4
	mov	ax, word ptr es:[si+SG_OFFSET]
	cmp	ax, word ptr es:[di+SG_OFFSET]
	je	@@5
@@4:	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]
	pop	bx
	pop	ax
	ret
@@5:	cmp	si, di
	jmp	@@4
; BUILD_DEBUG_SEGMENTS: (PERFORM_LINK, with debug information, after SUM_DEBUG_COUNTS) build the
; debug segment table: clear every segment's SG_MARK, gathering the marked (bit 0) segments that
; are not dropped (SD_ACBP not FFh) into RECORD_DATA_BUFFER; allocate DEBUG_SEGMENTS_COUNT 16-byte
; entries at DEBUG_SEGMENTS_PTR, sort them with COMPARE_BY_FRAME, give each segment
; its SG_DEBUG_NUMBER (1..255, wrapping to 1; same byte as SG_MARK), and fill each entry with the
; MD_DEBUG_NUMBER of its module, its frame (GET_FRAME), SG_OFFSET and SD_LENGTH (scope and
; correlation fields 0); set DEBUG_SEGMENTS_END. With no marked segment DEBUG_SEGMENTS_END gets
; the caller's BX (never set here).
BUILD_DEBUG_SEGMENTS:	push	si
	push	di
	xor	si, si
	mov	di, RECORD_DATA_BUFFER
	mov	dx, word ptr ds:[SEGDEF_TABLE_END]
	jmp	@@3
@@1:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	al, 0
	xchg	byte ptr es:[si+SG_MARK], al
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	cmp	byte ptr es:[si+SD_ACBP], 0FFh
	je	@@2
	test	al, 1
	je	@@2
	mov	word ptr [di], si
	inc	di
	inc	di
@@2:	add	si, size SEGMENT_ENTRY
@@3:	cmp	si, dx
	jb	@@1
	sub	di, RECORD_DATA_BUFFER
	jne	@@4
	jmp	@@6
@@4:	mov	ax, di
	shr	ax, 1
	mov	word ptr ds:[DEBUG_SEGMENTS_COUNT], ax
	mov	dx, 10h
	mul	dx
	push	ax
	push	di
	mov	bx, CORRELATION_PTR-2
	call	POOL_INIT_OR_DIE
	les	di, dword ptr ds:[DEBUG_SEGMENTS_PTR]
	mov	si, RECORD_DATA_BUFFER
	mov	cx, word ptr ds:[DEBUG_SEGMENTS_COUNT]
	rep	movsw
	mov	bp, offset COMPARE_BY_FRAME
	pop	cx
	push	cx
	call	SORT
	pop	cx
	pop	di
	mov	si, cx
	sub	di, 2
	sub	si, 2
	push	ds
	push	es
	pop	ds
	std
	shr	cx, 1
	rep	movsw
	pop	ds
	cld
	add	di, 2
	mov	dl, 0
	sub	bx, bx
@@5:	add	dl, 1
	adc	dl, 0
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]
	mov	si, word ptr es:[di]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	byte ptr es:[si+SG_DEBUG_NUMBER], dl
	push	word ptr es:[si+SG_OFFSET]
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	push	word ptr es:[si+SD_LENGTH]
	push	word ptr es:[si+SD_MODULE]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	si, word ptr es:[si+SG_FRAME]
	call	GET_FRAME
	pop	si
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	mov	si, word ptr es:[si+MD_DEBUG_NUMBER]
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]
	mov	word ptr es:[bx], si
	mov	word ptr es:[bx+DSG_FRAME], ax
	pop	word ptr es:[bx+DSG_LENGTH]
	pop	word ptr es:[bx+DSG_OFFSET]
	sub	ax, ax
	mov	word ptr es:[bx+DSG_SCOPE_INDEX], ax
	mov	word ptr es:[bx+DSG_SCOPE_COUNT], ax
	mov	word ptr es:[bx+DSG_CORREL_INDEX], ax
	mov	word ptr es:[bx+DSG_CORREL_COUNT], ax
	add	bx, 10h
	add	di, 2
	cmp	di, bx
	ja	@@5
@@6:	mov	word ptr ds:[DEBUG_SEGMENTS_END], bx
	pop	di
	pop	si
	ret
; ADD_WORDS_CHECKED: add CX words at SI to the words at ES:DI; a carry is a debug information
; overflow.
ADD_WORDS_CHECKED:	lodsw
	add	ax, word ptr es:[di]
	jb	@@1
	stosw
	loop	ADD_WORDS_CHECKED
	ret
@@1:	jmp	DEBUG_OVERFLOW
; WRITE_AT: write CX bytes from [BP]:SI (BP points at the segment word, usually
; DS_SEGMENT_SLOT) at the image offset in the doubleword [BX], advancing it.
WRITE_AT:	mov	ax, word ptr [bx]
	mov	dx, word ptr [bx+2]
	add	word ptr [bx], cx
	adc	word ptr [bx+2], 0
	mov	bx, bp
	call	IMAGE_WRITE_FAR
	ret
; DEBUG_NAME_NUMBER: the debug name number of the counted name at ES:SI (AH: LOOKUP_COUNTED_NAME
; flags), in AX: the hash-table name's NM_DEBUG_NAME when it has one, else the number of its
; node in the debug chain lists (NAME_CHAIN_TABLE, by HASH_BUCKET); a name in neither gets a
; new node in the current name block (grown by 800h, or a new block; FAIL_OUT_OF_MEMORY if that
; fails) with the next DEBUG_NAMES_COUNT, its length+1 added to DEBUG_NAMES_POOL_SIZE, its node
; size to NAME_ENTRY_BYTES, and NEW_NAME_COUNT counted; WRITE_DEBUG_TABLES writes those names
; out at the end.
DEBUG_NAME_NUMBER:	push	si
	mov	word ptr ds:[HASH_NAME_SEGMENT], es
	call	LOOKUP_COUNTED_NAME
	pop	dx
	jb	@@1
	mov	ax, word ptr es:[bx+NM_DEBUG_NAME]
	and	ax, ax
	je	@@1
	ret
@@1:	mov	es, word ptr ds:[HASH_NAME_SEGMENT]
	mov	ax, word ptr ds:[HASH_BUCKET]
	shl	ax, 1
	mov	word ptr ds:[NAME_CHAIN_HANDLE], MODULE_NAME_BUFFER-2
	lds	bx, dword ptr ds:[NAME_CHAIN_TABLE]
	add	bx, ax
@@2:	mov	si, word ptr [bx]
	and	si, si
	je	@@4
	push	ds
	push	bx
	mov	bp, word ptr [bx+2]
	mov	ds, word ptr TABLES_SEGMENT
	mov	word ptr ds:[NAME_CHAIN_HANDLE], si
	mov	ds, word ptr [si]
	lea	si, [bp+FNE_NODE_NAME]
	mov	di, dx
	lodsb
	scasb
	jne	@@3
	and	ax, 3Fh
	mov	cx, ax
	repe	cmpsb
	jne	@@3
	mov	ax, word ptr ds:[bp+FNE_NODE_NUMBER]
	add	sp, 4
	mov	ds, word ptr TABLES_SEGMENT
	ret
@@3:	add	sp, 4
	mov	bx, bp
	jmp	@@2
@@4:	mov	si, dx
	mov	al, byte ptr es:[si]
	and	ax, 3Fh
	inc	ax
	mov	cx, ax
	add	ax, 7
	push	es
	mov	ds, word ptr TABLES_SEGMENT
@@5:	mov	di, word ptr ds:[NAME_BLOCK_FILL]
	add	di, ax
	jb	@@6
	add	di, 2
	jb	@@6
	cmp	di, word ptr ds:[NAME_BLOCK_LIMIT]
	ja	@@6
	add	word ptr ds:[NAME_ENTRY_BYTES], ax
	adc	word ptr ds:[NAME_ENTRY_BYTES+2], 0
	add	word ptr ds:[DEBUG_NAMES_POOL_SIZE], cx
	adc	word ptr ds:[DEBUG_NAMES_POOL_SIZE+2], 0
	dec	di
	dec	di
	xchg	word ptr ds:[NAME_BLOCK_FILL], di
	mov	si, word ptr ds:[NAME_BLOCK_HANDLE]
	mov	ax, ds
	push	bx
	mov	bx, word ptr ds:[NAME_CHAIN_HANDLE]
	mov	ds, word ptr [bx]
	pop	bx
	mov	word ptr [bx+2], di
	mov	word ptr [bx], si
	mov	ds, ax
	mov	es, word ptr [si]
	mov	si, dx
	xor	ax, ax
	stosw
	stosw
	inc	word ptr ds:[DEBUG_NAMES_COUNT]
	mov	ax, word ptr ds:[DEBUG_NAMES_COUNT]
	stosw
	mov	dx, ds
	pop	ds
	lodsb
	and	al, 3Fh
	stosb
	dec	cx
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	xor	al, al
	stosb
	mov	ds, dx
	mov	ax, word ptr ds:[DEBUG_NAMES_COUNT]
	inc	word ptr ds:[NEW_NAME_COUNT]
	ret
@@6:	push	ax
	push	bx
	push	cx
	push	dx
	add	word ptr ds:[NAME_BLOCK_LIMIT], 800h
	jb	@@9
	push	ds
	push	word ptr ds:[NAME_BLOCK_HANDLE]
	push	word ptr ds:[NAME_BLOCK_LIMIT]
	OUTCALL	SETBLOCKSIZE
@@7:	and	ax, ax
	jne	@@8
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	jmp	@@5
@@8:	call	FAIL_OUT_OF_MEMORY
@@9:	mov	di, word ptr ds:[NAME_BLOCK_HANDLE]
	mov	es, word ptr [di]
	mov	di, word ptr ds:[NAME_BLOCK_FILL]
	mov	ax, 0FFFFh
	stosw
	add	word ptr ds:[NAME_BLOCK_HANDLE], 2
	mov	ax, 7FDh
	mov	word ptr ds:[NAME_BLOCK_LIMIT], ax
	mov	word ptr ds:[NAME_BLOCK_FILL], 0
	push	ds
	push	word ptr ds:[NAME_BLOCK_HANDLE]
	push	ax
	OUTCALL	NEWBLOCK
	jmp	@@7
; DEBUG_NAME_LOOKUP: copy the counted name at ES:SI to the buffer behind MODULE_NAME_BUFFER, upper-cased when
; AL is not 0, and return in AX its debug name number (DEBUG_NAME_NUMBER, AH = name flags; a
; missing name is added). For a C++ name (`@...$...`, `$` not after `@`) the part before the
; `$` is first given a debug name number as well (result discarded).
DEBUG_NAME_LOOKUP:	push	bp
	push	ax
	push	ds
	push	es
	pop	ds
	pop	es
	mov	di, MODULE_NAME_BUFFER+9
	cmp	al, 0
	jne	@@1
	lodsb
	and	ax, 3Fh
	stosb
	mov	cx, ax
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	jmp	@@4
@@1:	lodsb
	and	ax, 3Fh
	stosb
	mov	cx, ax
	jcxz	@@4
@@2:	lodsb
	cmp	al, 61h
	jb	@@3
	cmp	al, 7Ah
ifdef	IDE
	db	077h
	db	2, 2Ch, 20h
else
	ja	@@3
	sub	al, 20h
endif
@@3:	stosb
	loop	@@2
@@4:	push	es
	pop	ds
	mov	si, MODULE_NAME_BUFFER+9
	cmp	byte ptr es:[si+1], 40h
	jne	@@6
	cmp	byte ptr es:[si+2], 25h
	je	@@6
	mov	al, byte ptr es:[si]
	and	ax, 3Fh
	mov	cx, ax
	jcxz	@@6
	xor	bx, bx
@@5:	inc	bx
	cmp	byte ptr es:[bx+si], 24h
	loopne	@@5
	jne	@@6
	cmp	byte ptr es:[bx+si-1], 40h
	je	@@6
	push	si
	push	es
	mov	al, byte ptr es:[si]
	push	ax
	dec	bl
	mov	byte ptr es:[si], bl
	xor	ah, ah
	call	DEBUG_NAME_NUMBER
	pop	ax
	pop	es
	pop	si
	mov	byte ptr es:[si], al
@@6:	pop	ax
	call	DEBUG_NAME_NUMBER
	pop	bp
	ret
; WRITE_DEBUG_SYMBOL: build the debug entry (DEBUG_RECORD) for the symbol at ES:SI (class, type,
; value) and write it.
WRITE_DEBUG_SYMBOL:	push	bx
	push	cx
	push	dx
	push	si
	push	es
	mov	di, DEBUG_RECORD
	mov	al, byte ptr es:[si+SY_DEBUG_FLAGS]
	mov	byte ptr [di+DE_CLASS], al
	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	je	@@1
	mov	ax, word ptr es:[si+SY_DEBUG_TYPE]
	mov	word ptr [di+DE_TYPE], ax
	push	word ptr es:[si+SY_NAME]
	jmp	@@3
@@1:	mov	bx, word ptr es:[si+SY_DEBUG_TYPE]
	cmp	bx, 18h
	jb	@@2
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+TYPE_POOL_SEGS>
	pop	bx
	mov	bx, word ptr es:[bx+TY_NUMBER]
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
@@2:	mov	word ptr [di+DE_TYPE], bx
	push	word ptr es:[si+SY_NAME]
@@3:	test	byte ptr es:[si+SY_FLAGS], SYF_IMPORTED
	jne	DEBUG_SYMBOL_IMPORTED
	call	PUBLIC_ADDRESS
	cmp	dh, 1
	jne	DEBUG_SYMBOL_VALUE
	mov	dh, byte ptr [di+DE_CLASS]
	and	dh, 0F8h
	or	dh, 1
	or	byte ptr [di+DE_CLASS], dh
; DEBUG_SYMBOL_VALUE: store AX (segment word) and CX (offset word) in the entry (DEBUG_RECORD),
; and as its name the number in SYMBOL_DEBUG_NAME, or when that is 0 the number DEBUG_NAME_LOOKUP
; gives for the name entry popped from the stack; write the 9 bytes at DEBUG_SYMBOL_NEXT_POS.
DEBUG_SYMBOL_VALUE:	mov	word ptr [di+DE_SEGMENT], ax
	mov	word ptr [di+DE_OFFSET], cx
	pop	si
	mov	ax, word ptr ds:[SYMBOL_DEBUG_NAME]
	and	ax, ax
	jne	@@1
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
@@1:	mov	si, DEBUG_RECORD
	mov	word ptr [si], ax
	mov	cx, 9
	mov	bx, DEBUG_SYMBOL_NEXT_POS
	mov	bp, DS_SEGMENT_SLOT
	call	WRITE_AT
; DEBUG_SYMBOL_DONE: restore the registers and return.
DEBUG_SYMBOL_DONE:	pop	es
	pop	si
	pop	dx
	pop	cx
	pop	bx
	ret
; DEBUG_SYMBOL_IMPORTED: an imported symbol (SYF_IMPORTED): its value is segment word 8000h
; (C000h ORed with IMP_ORDINAL for an import by ordinal) and offset word the debug name number
; of its import record's module name (IMP_MODULE_IMPNAME; DEBUG_NAME_LOOKUP, AH = C0h, not
; upper-cased).
DEBUG_SYMBOL_IMPORTED:	push	di
	mov	si, word ptr es:[si+SY_MODULE]
	LOADTAB	es, <IMPORT_TABLE_SEG>
	mov	ax, word ptr es:[si+IMP_ORDINAL]
	or	ax, ax
	je	@@1
	or	ax, 4000h
@@1:	mov	si, word ptr es:[si+IMP_MODULE_IMPNAME]
	or	ax, 8000h
	push	ax
	LOADTAB	es, <IMPORT_NAMES_SEG>
	mov	si, word ptr es:[si]
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>
	pop	si
	add	si, 2
	mov	ax, 0C000h
	call	DEBUG_NAME_LOOKUP
	mov	cx, ax
	pop	ax
	pop	di
	jmp	DEBUG_SYMBOL_VALUE
; DEBUG_SYMBOL_DROP: drop the pushed name word and leave through DEBUG_SYMBOL_DONE without
; writing an entry. Nothing jumps here (unreachable).
DEBUG_SYMBOL_DROP:	add	sp, 2
	jmp	DEBUG_SYMBOL_DONE
; WRITE_DEBUG_TABLES: (end of PERFORM_LINK, with debug information) write the debug segment table
; (DEBUG_SEGMENTS_COUNT 16-byte entries, at DEBUG_SEGMENTS_POS) and free it; then write each
; linked public's name and debug symbol entry (WALK_DEBUG_SYMBOLS with WRITE_DEBUG_NAME, from
; DEBUG_SYMBOLS_POS); then append the NEW_NAME_COUNT names DEBUG_NAME_NUMBER added to the chain
; blocks, zero-terminated, to the names. bug (read, not run): the loop counts down before it tests, so
; with NEW_NAME_COUNT 0 it goes 65536 times round.
WRITE_DEBUG_TABLES:	mov	ax, 10h
	mul	word ptr ds:[DEBUG_SEGMENTS_COUNT]
	xchg	ax, cx
	jcxz	@@1
	mov	bx, CORRELATION_PTR-2
	mov	si, word ptr ds:[DEBUG_SEGMENTS_PTR]
	mov	dx, word ptr ds:[DEBUG_SEGMENTS_POS+2]
	mov	ax, word ptr ds:[DEBUG_SEGMENTS_POS]
	call	IMAGE_WRITE_FAR
	push	ds
	mov	ax, CORRELATION_PTR-2
	push	ax
	OUTCALL	DISPOSEBLOCK
@@1:	add	word ptr ds:[DEBUG_TYPES_COUNT], 0
	mov	ax, word ptr ds:[DEBUG_SYMBOLS_POS]
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS], ax
	mov	ax, word ptr ds:[DEBUG_SYMBOLS_POS+2]
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS+2], ax
	mov	bp, offset WRITE_DEBUG_NAME
	call	WALK_DEBUG_SYMBOLS
	mov	word ptr ds:[SYMBOL_DEBUG_NAME], 0
	cmp	word ptr ds:[NEW_NAME_COUNT], 0
	je	@@3
	mov	ax, word ptr ds:[DEBUG_NAMES_POS]
	mov	dx, word ptr ds:[DEBUG_NAMES_POS+2]
	mov	bx, NAME_BLOCK_HANDLES
	xor	si, si
@@2:	push	ds
	mov	ds, word ptr [bx]
	cmp	word ptr [si], -1
	je	@@4
	add	si, 6
	mov	cl, byte ptr [si]
	and	cx, 3Fh
	pop	ds
	inc	si
	inc	cx
	push	si
	call	IMAGE_WRITE_FAR
	pop	si
	add	ax, cx
	adc	dx, 0
	add	si, cx
	dec	word ptr ds:[NEW_NAME_COUNT]
	jne	@@2
@@3:	ret
@@4:	pop	ds
	add	bx, 2
	xor	si, si
	jmp	@@2
CODE_END
	end
