; /* target: ovr323 */ /* place: CODE0 ovr323:3471 */ /* bcx place: CODE0 ovr323:3465 */ /* opts: /ml /m2 /dIDE */ (for BC.EXE: bc20/bc/tools/ideasm.py, for BCX.OVY: bc20/bcx/tools/ovycheck.py)
; DEBUGINF.ASM: the debug information of the whole program, for Turbo Debugger: sizes, places in the file, segments and global symbols.
	include	LINKER.INC

CODE_BEGIN
DEBUG_TYPE_TABLE	label	byte
	db	0, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0, 1, 0, 0, 2, 0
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
; DEBUG_OUTPUT_TABLES: a pointer to the buffer, the size of an entry and the count of the entries
DEBUG_OUTPUT_TABLES	label	word
	dw	DEBUG_SYMBOLS_POS, 9, DEBUG_SYMBOLS_COUNT
	dw	DEBUG_SYMBOL_NEXT_POS+4, 10h, DEBUG_MODULES_COUNT
	dw	DEBUG_SYMBOL_NEXT_POS+8, 6, DEBUG_SOURCE_FILES_COUNT
	dw	DEBUG_SCOPES_POS-4, 4, DEBUG_LINES_COUNT
	dw	DEBUG_SCOPES_POS, 0Ch, DEBUG_SCOPES_COUNT
	dw	DEBUG_SEGMENTS_POS, 10h, DEBUG_SEGMENTS_COUNT
	dw	DEBUG_SEGMENTS_POS+4, 8, DEBUG_CORRELATIONS_COUNT
	dw	DEBUG_SCOPES_POS+4, 8, DEBUG_MODULES_COUNT+2
	dw	DEBUG_TYPES_POS, 8, DEBUG_TYPES_COUNT
	dw	DEBUG_TYPES_POS_HIGH+2, 5, DEBUG_MEMBERS_COUNT
	dw	DEBUG_CLASSES_POS, 0Bh, DEBUG_CLASSES_COUNT
	dw	DEBUG_CLASSES_POS+4, 2, DEBUG_PARENTS_COUNT
	dw	DEBUG_SCOPE_CLASSES_POS-4, 8, DEBUG_OVERLOADS_COUNT
	dw	DEBUG_SCOPE_CLASSES_POS, 4, DEBUG_OVERLOADS_COUNT+2
	dw	DEBUG_SCOPE_CLASSES_POS+4, 8, DEBUG_MODEXT_COUNT
ifndef	TC101
	dw	COVERAGE_SEGMENTS_POS, 2, COVERAGE_SEGMENT_COUNT
	dw	COVERAGE_OFFSETS_POS, 2, DEBUG_COVERAGE_SIZE
endif
; POOL_INIT_OR_DIE: POOL_INIT, or FAIL_OUT_OF_MEMORY.
POOL_INIT_OR_DIE:	push	ds	;@04A2E
	push	bx	;@04A2F
	push	ax	;@04A30
	OUTCALL	POOL_INIT	;@04A31
	and	ax, ax	;@04A36
	jne	@@1	;@04A38
	ret	;@04A3A
@@1:	jmp	FAIL_OUT_OF_MEMORY	;@04A3B
ifdef	TC101
; SUM_DEBUG_COUNTS: add up the counts that the modules to be linked have in their entries, in one table of modules.
SUM_DEBUG_COUNTS:	mov	dx, word ptr ds:[CURRENT_MODULE_NUMBER]	;~03FA2
	sub	dx, 18h	;~03FA6
	cmp	word ptr ds:[EXEINFO_SEGMENT], 0FFFFh	;~03FA9
	je	@@2	;~03FAE
	sub	dx, 18h	;~03FB0
@@2:	mov	word ptr ds:[HAS_SCOPE_CLASSES+2], dx	;~03FB3
else
; DEBUG_OVERFLOW: too much debug information ("try fewer modules with debug info").
DEBUG_OVERFLOW:	xor	ax, ax	;@04A3E
	push	ax	;@04A40
	mov	ax, M_DEBUG_OVERFLOW	;@04A41
	push	ax	;@04A44
	call	FATAL	;@04A45
endif
; SUM_DEBUG_COUNTS frame: push bp / mov bp,sp / sub sp,0Ah; no arguments. BP is also reloaded inside: offset ASSIGN_SYMBOL_NUMBER as a callback and DEBUG_OUTPUT_TABLES as a pointer in CS, both pushed/popped around.
SDC_MODULE	equ	-6	; current module entry (SI) while its counts are added
SDC_MODULE_POOL	equ	-8	; current module pool record, MODULE_POOLS stepping by 8
SDC_TYPE_MAP_SEG	equ	-0Ah	; segment of the type renumbering table being filled: TYPE_MAP_LOW, then TYPE_MAP_HIGH past 64K
SDC_START_POS_LOW	equ	-4	; low word of the file position where the debug tables start, subtracted to give DEBUG_INFO_SIZE
SDC_START_POS_HIGH	equ	-2	; high word of that position
ifndef	TC101
; SUM_DEBUG_COUNTS: (between the passes, debug information wanted) give every linked module its
; MD_DEBUG_NUMBER (DEBUG_MODULES_COUNT), add the pass 1 counts of each linked module with debug
; information to the debug header totals (DEBUG_HEADER_REC), number the global debug symbols
; (WALK_DEBUG_SYMBOLS); when a module that is not linked has debug types, build the type remap
; table (linked modules' types renumbered in order, unlinked ones' to 0) and rewrite through it
; each symbol's SY_DEBUG_TYPE at or above TYPE_MAP_BASE; work out the file position of each debug
; table after the image (DEBUG_OUTPUT_TABLES), DEBUG_NAMES_POS, DEBUG_INFO_SIZE and DEBUG_SYMBOL_NEXT_POS;
; then clear the header counts for pass 2 (types restart at 17h), allocate the pass 2 debug work
; buffers and write the 17h predefined types (DEBUG_TYPE_TABLE) at DEBUG_TYPES_POS.
SUM_DEBUG_COUNTS:	push	bp	;@04A48
	mov	bp, sp	;@04A49
	sub	sp, 0Ah	;@04A4B
	mov	si, MODULE_POOLS	;@04A4E
	mov	word ptr [bp+SDC_MODULE_POOL], si	;@04A51
endif
	xor	si, si	;@04A54
	mov	word ptr ds:[HAS_SCOPE_CLASSES], si	;@04A56
	push	ds	;@04A5A
	pop	es	;@04A5B
ifdef	TC101
	mov	ds, word ptr ds:[MODULE_POOL_SEGMENTS]	;~03FBF
	jmp	short @@42	;~03FC3
else
@@1:	push	si	;@04A5C
	and	si, 3	;@04A5D
	shl	si, 1	;@04A60
	shl	si, 1	;@04A62
	shl	si, 1	;@04A64
endif
ifdef	IDE
	LOADSEG	ds, <si+MODULE_POOL_SEGMENTS>	;+35D8
else
ifndef	TC101
	mov	ds, word ptr es:[si+MODULE_POOL_SEGMENTS]	;@04A66
endif
endif
ifndef	TC101
	pop	si	;@04A6B
endif
@@40:	mov	bl, byte ptr [si+MD_DEBUG_KIND]	;@04A6C
	mov	bh, 0	;@04A6F
	cmp	word ptr [si+MD_LINK_ORDER], 2	;@04A71
ifdef	TC101
	jb	@@41	;~03FCE
else
	jb	@@2	;@04A75
endif
	inc	word ptr es:[DEBUG_MODULES_COUNT]	;@04A77
	mov	ax, word ptr es:[DEBUG_MODULES_COUNT]	;@04A7C
	mov	word ptr [si+MD_DEBUG_NUMBER], ax	;@04A80
	and	bx, bx	;@04A83
ifdef	TC101
	je	@@41	;~03FDE
	mov	bp, si	;~03FE0
	lea	si, [bp+18h]	;~03FE2
else
	je	@@2	;@04A85
	mov	word ptr [bp+SDC_MODULE], si	;@04A87
	lea	si, [si+MD_TYPE_COUNT]	;@04A8A
endif
	mov	di, DEBUG_TYPES_COUNT	;@04A8D
	mov	cx, 3	;@04A90
	call	ADD_WORDS_CHECKED	;@04A93
ifdef	TC101
	lea	si, [bp+1Eh]	;~03FEE
else
	mov	si, word ptr [bp+SDC_MODULE]	;@04A96
	lea	si, [si+MD_LOCAL_COUNT]	;@04A99
endif
	mov	di, DEBUG_SCOPES_COUNT-2	;@04A9C
	mov	cx, 5	;@04A9F
	call	ADD_WORDS_CHECKED	;@04AA2
ifdef	TC101
	mov	si, bp	;~03FFA
else
	mov	si, word ptr [bp+SDC_MODULE]	;@04AA5
endif
	mov	di, DEBUG_NAMES_POOL_SIZE-4	;@04AA8
	mov	ax, word ptr [si+MD_CORRELATIONS]	;@04AAB
	add	word ptr es:[di+DH_CORRELATIONS_COUNT], ax	;@04AAE
	mov	ax, word ptr [si+MD_CLASS_COUNT]	;@04AB2
	add	word ptr es:[di+DH_CLASSES_COUNT], ax	;@04AB5
	mov	ax, word ptr [si+MD_PARENT_COUNT]	;@04AB9
	add	word ptr es:[di+DH_PARENTS_COUNT], ax	;@04ABC
	mov	ax, word ptr [si+MD_OVERLOAD_COUNT]	;@04AC0
	add	word ptr es:[di+DH_OVERLOADS_COUNT], ax	;@04AC3
ifndef	TC101
	mov	ax, word ptr [si+MD_COVERAGE_SIZE]	;@04AC7
	add	word ptr es:[di+DH_COVERAGE_SIZE], ax	;@04ACA
	mov	ax, word ptr [si+MD_COVERAGE_COUNT]	;@04ACE
; bug (read, not run): this is RECORD_DATA_SEGMENT, not a field of the debug header like the other sums.
; START_DATA_RECORD overwrites it in pass 2, so the total of the modules' coverage records is lost.
	add	word ptr es:[RECORD_DATA_SEGMENT], ax	;@04AD1
endif
	mov	al, byte ptr [si+MD_COMPILER_FLAGS]	;@04AD6
	or	byte ptr es:[HAS_SCOPE_CLASSES], al	;@04AD9
	and	byte ptr [si+MD_COMPILER_FLAGS], 7Fh	;@04ADE
ifndef	TC101
@@2:	cmp	si, word ptr es:[LAST_MODULE_ENTRY]	;@04AE2
	je	@@5	;@04AE7
endif
@@41:	add	si, word ptr cs:MODULE_ENTRY_SIZES[bx]	;@04AE9
ifdef	TC101
@@42:	cmp	si, dx	;~0402C
	jb	@@40	;~0402E
else
	push	es	;@04AEE
	pop	ds	;@04AEF
	push	di	;@04AF0
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04AF1
	cmp	si, word ptr [di+PL_FREE]	;@04AF4
	pop	di	;@04AF7
	jae	@@3	;@04AF8
	push	si	;@04AFA
	add	si, size MODULE_ENTRY	;@04AFB
	cmp	si, -80h	;@04AFE
	pop	si	;@04B01
	jae	@@3	;@04B02
	jmp	@@1	;@04B04
@@3:	push	di	;@04B07
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04B08
	cmp	di, MODULE_POOL2_FREE-2	;@04B0B
	jbe	@@4	;@04B0F
	pop	di	;@04B11
	jmp	short @@5	;@04B12
@@4:	add	di, 8	;@04B14
	mov	word ptr [bp+SDC_MODULE_POOL], di	;@04B17
	and	si, 3	;@04B1A
	inc	si	;@04B1D
	pop	di	;@04B1E
	jmp	@@1	;@04B1F
endif
@@5:	push	es	;@04B22
	pop	ds	;@04B23
	and	word ptr ds:[HAS_SCOPE_CLASSES], 80h	;@04B24
ifndef	TC101
	push	bp	;@04B2A
endif
	mov	word ptr ds:[DEBUG_SYMBOL_NUMBER], 1	;@04B2B
	mov	bp, offset ASSIGN_SYMBOL_NUMBER	;@04B31
	call	WALK_DEBUG_SYMBOLS	;@04B34
ifndef	TC101
	pop	bp	;@04B37
endif
	mov	di, DEBUG_NAMES_POOL_SIZE-4	;@04B38
	mov	ax, word ptr [di+DH_GLOBALS_COUNT]	;@04B3B
	add	word ptr [di+DH_SYMBOLS_COUNT], ax	;@04B3E
	add	word ptr [di+DH_TYPES_COUNT], 17h	;@04B41
	mov	word ptr [di+DH_SCOPE_CLASSES_COUNT], 0	;@04B45
	mov	ax, word ptr [di+DH_CLASSES_COUNT]	;@04B4A
	mov	word ptr [di+DH_MODULE_CLASSES_COUNT], ax	;@04B4D
	or	ax, word ptr [di+DH_OVERLOADS_COUNT]	;@04B50
	je	@@6	;@04B53
	mov	word ptr ds:[MODULE_CLASS_BASE], 0	;@04B55
	mov	ax, word ptr [di+DH_MODULES_COUNT]	;@04B5B
	mov	word ptr [di+DH_MODULE_CLASSES_COUNT], ax	;@04B5E
	cmp	word ptr ds:[HAS_SCOPE_CLASSES], 0	;@04B61
	je	@@6	;@04B66
	mov	ax, word ptr [di+DH_SCOPES_COUNT]	;@04B68
	mov	word ptr [di+DH_SCOPE_CLASSES_COUNT], ax	;@04B6B
@@6:	mov	cx, 18h	;@04B6E
ifdef	TC101
	mov	dx, word ptr ds:[HAS_SCOPE_CLASSES+2]	;~0407D
	xor	si, si	;~04081
	mov	es, word ptr ds:[MODULE_POOL_SEGMENTS]	;~04083
else
	mov	si, MODULE_POOLS	;@04B71
	mov	word ptr [bp+SDC_MODULE_POOL], si	;@04B74
	xor	si, si	;@04B77
	push	si	;@04B79
	and	si, 3	;@04B7A
	shl	si, 1	;@04B7D
	shl	si, 1	;@04B7F
	shl	si, 1	;@04B81
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@04B83
	pop	si	;@04B87
endif
@@7:	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@04B88
	and	bx, 0FFh	;@04B8C
ifdef	TC101
	je	@@43	;~0408F
else
	je	@@8	;@04B90
endif
	cmp	word ptr es:[si+MD_TYPE_COUNT], 0	;@04B92
ifdef	TC101
	je	@@43	;~04096
else
	je	@@8	;@04B97
endif
	cmp	word ptr es:[si+MD_LINK_ORDER], 2	;@04B99
	jb	@@12	;@04B9E
	add	cx, word ptr es:[si+MD_TYPE_COUNT]	;@04BA0
ifdef	TC101
@@43:	add	si, word ptr cs:MODULE_ENTRY_SIZES[bx]	;~040A3
	cmp	si, dx	;~040A8
	jb	@@7	;~040AA
else
@@8:	cmp	si, word ptr ds:[LAST_MODULE_ENTRY]	;@04BA4
	jne	@@9	;@04BA8
endif
	jmp	@@34	;@04BAA
ifndef	TC101
@@9:	add	si, word ptr cs:MODULE_ENTRY_SIZES[bx]	;@04BAD
	push	di	;@04BB2
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04BB3
	cmp	si, word ptr [di+PL_FREE]	;@04BB6
	pop	di	;@04BB9
	jae	@@10	;@04BBA
	push	si	;@04BBC
	add	si, size MODULE_ENTRY	;@04BBD
	cmp	si, -80h	;@04BC0
	pop	si	;@04BC3
	jb	@@7	;@04BC4
@@10:	push	di	;@04BC6
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04BC7
	cmp	di, MODULE_POOL2_FREE-2	;@04BCA
	jbe	@@11	;@04BCE
	pop	di	;@04BD0
	jmp	@@34	;@04BD1
@@11:	add	di, 8	;@04BD4
	mov	word ptr [bp+SDC_MODULE_POOL], di	;@04BD7
	and	si, 3	;@04BDA
	inc	si	;@04BDD
	pop	di	;@04BDE
	push	si	;@04BDF
	and	si, 3	;@04BE0
	shl	si, 1	;@04BE3
	shl	si, 1	;@04BE5
	shl	si, 1	;@04BE7
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@04BE9
	pop	si	;@04BED
	jmp	@@7	;@04BEE
endif
ifdef	TLINKX
	jmp	DEBUG_OVERFLOW	;=04BC0
else
ifndef	TC101
	db	0E9h	;@04BF0
	dw	DEBUG_OVERFLOW-$-2	; jmp near ptr DEBUG_OVERFLOW
endif
endif
@@12:	mov	ax, word ptr ds:[DEBUG_TYPES_TOTAL]	;@04BF3
	add	ax, 17h	;@04BF6
	sub	ax, cx	;@04BF9
	inc	ax	;@04BFB
	mov	word ptr ds:[TYPE_MAP_BASE], cx	;@04BFC
ifdef	TC101
	shl	ax, 1	;~040BC
	jae	@@44	;~040BE
	jmp	@@34	;~040C0
endif
@@44:	push	si	;@04C00
ifdef	TC101
	mov	bx, TYPE_MAP_LOW	;~040C4
else
	or	ax, ax	;@04C01
	jns	@@13	;@04C03
	push	ax	;@04C05
	mov	ax, 0FFFFh	;@04C06
	mov	bx, TYPE_MAP_LOW	;@04C09
	call	POOL_INIT_OR_DIE	;@04C0C
	pop	ax	;@04C0F
	sub	ax, 8000h	;@04C10
	shl	ax, 1	;@04C13
	mov	bx, TYPE_MAP_HIGH	;@04C15
endif
	call	POOL_INIT_OR_DIE	;@04C18
	pop	si	;@04C1B
ifndef	TC101
	jmp	short @@14	;@04C1C
@@13:	shl	ax, 1	;@04C1E
	mov	bx, TYPE_MAP_LOW	;@04C20
	call	POOL_INIT_OR_DIE	;@04C23
	pop	si	;@04C26
@@14:	mov	di, si	;@04C27
	and	di, 3	;@04C29
	shl	di, 1	;@04C2C
	shl	di, 1	;@04C2E
	shl	di, 1	;@04C30
	lea	di, [di+MODULE_POOLS]	;@04C32
	mov	word ptr [bp+SDC_MODULE_POOL], di	;@04C36
endif
	xor	di, di	;@04C39
ifdef	TC101
	mov	dx, word ptr ds:[HAS_SCOPE_CLASSES+2]	;~040CD
	mov	ax, word ptr ds:[TYPE_MAP_BASE]	;~040D1
@@45:	mov	es, word ptr ds:[MODULE_POOL_SEGMENTS]	;~040D4
else
	mov	ax, word ptr ds:[TYPE_MAP_LOW]	;@04C3B
	mov	word ptr [bp+SDC_TYPE_MAP_SEG], ax	;@04C3E
	mov	ax, word ptr ds:[TYPE_MAP_BASE]	;@04C41
@@15:	push	si	;@04C44
	and	si, 3	;@04C45
	shl	si, 1	;@04C48
	shl	si, 1	;@04C4A
	shl	si, 1	;@04C4C
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@04C4E
	pop	si	;@04C52
endif
	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@04C53
	and	bx, 0FFh	;@04C57
ifdef	TC101
	je	@@46	;~040E0
else
	je	@@23	;@04C5B
endif
	mov	cx, word ptr es:[si+MD_TYPE_COUNT]	;@04C5D
ifdef	TC101
	jcxz	@@46	;~040E6
else
	jcxz	@@23	;@04C61
	mov	dx, word ptr [bp+SDC_TYPE_MAP_SEG]	;@04C63
	cmp	dx, word ptr ds:[TYPE_MAP_HIGH]	;@04C66
	je	@@16	;@04C6A
	push	di	;@04C6C
	push	cx	;@04C6D
	shl	cx, 1	;@04C6E
	add	di, cx	;@04C70
	pop	cx	;@04C72
	pop	di	;@04C73
	jb	@@19	;@04C74
endif
@@16:	cmp	word ptr es:[si+MD_LINK_ORDER], 2	;@04C76
ifdef	TC101
	mov	es, word ptr ds:[TYPE_MAP_LOW]	;~040ED
else
	mov	es, dx	;@04C7B
endif
	jb	@@18	;@04C7D
@@17:	stosw	;@04C7F
	inc	ax	;@04C80
	loop	@@17	;@04C81
ifdef	TC101
	jmp	short @@46	;~040F7
else
	jmp	short @@23	;@04C83
endif
@@18:	push	ax	;@04C85
	xor	ax, ax	;@04C86
	rep stosw	;@04C88
	pop	ax	;@04C8A
ifdef	TC101
@@46:	mov	es, word ptr ds:[MODULE_POOL_SEGMENTS]	;~040FF
	add	si, word ptr cs:MODULE_ENTRY_SIZES[bx]	;~04103
	cmp	si, dx	;~04108
	jb	@@45	;~0410A
	mov	dx, word ptr ds:[TYPE_MAP_BASE]	;~0410C
else
	jmp	short @@23	;@04C8B
@@19:	push	cx	;@04C8D
	mov	cx, di	;@04C8E
	neg	cx	;@04C90
	shr	cx, 1	;@04C92
	push	cx	;@04C94
	cmp	word ptr es:[si+MD_LINK_ORDER], 2	;@04C95
	mov	es, dx	;@04C9A
	jb	@@22	;@04C9C
@@20:	stosw	;@04C9E
	inc	ax	;@04C9F
	loop	@@20	;@04CA0
	pop	dx	;@04CA2
	pop	cx	;@04CA3
	sub	cx, dx	;@04CA4
	mov	dx, word ptr ds:[TYPE_MAP_HIGH]	;@04CA6
	mov	word ptr [bp+SDC_TYPE_MAP_SEG], dx	;@04CAA
	mov	es, dx	;@04CAD
	xor	di, di	;@04CAF
@@21:	stosw	;@04CB1
	inc	ax	;@04CB2
	loop	@@21	;@04CB3
	jmp	short @@23	;@04CB5
@@22:	push	ax	;@04CB7
	xor	ax, ax	;@04CB8
	rep stosw	;@04CBA
	pop	ax	;@04CBC
	pop	dx	;@04CBD
	pop	cx	;@04CBE
	sub	cx, dx	;@04CBF
	mov	dx, word ptr ds:[TYPE_MAP_HIGH]	;@04CC1
	mov	word ptr [bp+SDC_TYPE_MAP_SEG], dx	;@04CC5
	mov	es, dx	;@04CC8
	xor	di, di	;@04CCA
	push	ax	;@04CCC
	xor	ax, ax	;@04CCD
	rep stosw	;@04CCF
	pop	ax	;@04CD1
@@23:	cmp	si, word ptr ds:[LAST_MODULE_ENTRY]	;@04CD2
	je	@@26	;@04CD6
	add	si, word ptr cs:MODULE_ENTRY_SIZES[bx]	;@04CD8
	push	di	;@04CDD
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04CDE
	cmp	si, word ptr [di+PL_FREE]	;@04CE1
	pop	di	;@04CE4
	jae	@@24	;@04CE5
	push	si	;@04CE7
	add	si, size MODULE_ENTRY	;@04CE8
	cmp	si, -80h	;@04CEB
	pop	si	;@04CEE
	jae	@@24	;@04CEF
	jmp	@@15	;@04CF1
@@24:	push	di	;@04CF4
	mov	di, word ptr [bp+SDC_MODULE_POOL]	;@04CF5
	cmp	di, MODULE_POOL2_FREE-2	;@04CF8
	jbe	@@25	;@04CFC
	pop	di	;@04CFE
	jmp	short @@26	;@04CFF
@@25:	add	di, 8	;@04D01
	mov	word ptr [bp+SDC_MODULE_POOL], di	;@04D04
	and	si, 3	;@04D07
	inc	si	;@04D0A
	pop	di	;@04D0B
	push	si	;@04D0C
	and	si, 3	;@04D0D
	shl	si, 1	;@04D10
	shl	si, 1	;@04D12
	shl	si, 1	;@04D14
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@04D16
	pop	si	;@04D1A
	jmp	@@15	;@04D1B
endif
@@26:	sub	si, si	;@04D1E
	push	si	;@04D20
	mov	bx, SYMBOL_POOL0_FREE-2	;@04D21
ifdef	TC101
	mov	cx, word ptr ds:[SYMBOL_ENTRY_SIZE]	;~04116
else
	mov	dx, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@04D24
endif
@@27:	push	si	;@04D28
	and	si, 3	;@04D29
	shl	si, 1	;@04D2C
	shl	si, 1	;@04D2E
	shl	si, 1	;@04D30
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@04D32
	pop	si	;@04D36
	mov	ax, word ptr [bx+PL_FREE]	;@04D37
	push	ds	;@04D3A
ifdef	TC101
	mov	ds, word ptr ds:[TYPE_MAP_LOW]	;~0412D
endif
	jmp	short @@32	;@04D3B
ifndef	TC101
@@28:	pop	ds	;@04D3D
	push	ds	;@04D3E
endif
@@47:	mov	di, word ptr es:[si+SY_DEBUG_TYPE]	;@04D3F
ifdef	TC101
	sub	di, dx	;~04137
	js	@@48	;~04139
else
	sub	di, word ptr ds:[TYPE_MAP_BASE]	;@04D43
	jb	@@31	;@04D47
	js	@@29	;@04D49
endif
	shl	di, 1	;@04D4B
ifndef	TC101
	push	ax	;@04D4D
	mov	ax, word ptr ds:[TYPE_MAP_LOW]	;@04D4E
	mov	ds, ax	;@04D51
	pop	ax	;@04D53
	jmp	short @@30	;@04D54
@@29:	sub	di, 8000h	;@04D56
	shl	di, 1	;@04D5A
	pop	ds	;@04D5C
	push	ds	;@04D5D
	push	ax	;@04D5E
	mov	ax, word ptr ds:[TYPE_MAP_HIGH]	;@04D5F
	mov	ds, ax	;@04D62
	pop	ax	;@04D64
endif
@@30:	mov	di, word ptr [di]	;@04D65
	mov	word ptr es:[si+SY_DEBUG_TYPE], di	;@04D67
ifdef	TC101
@@48:	add	si, cx	;~04143
else
@@31:	add	si, dx	;@04D6B
endif
@@32:	cmp	si, ax	;@04D6D
ifdef	TC101
	jb	@@47	;~04147
else
	jb	@@28	;@04D6F
endif
	pop	ds	;@04D71
	cmp	bx, SYMBOL_POOL2_FREE-2	;@04D72
	ja	@@33	;@04D76
	add	bx, 8	;@04D78
	pop	si	;@04D7B
	inc	si	;@04D7C
	push	si	;@04D7D
	jmp	@@27	;@04D7E
@@33:	pop	ax	;@04D80
ifndef	TC101
	push	ds	;@04D81
	mov	ax, TYPE_MAP_LOW	;@04D82
	push	ax	;@04D85
	OUTCALL	FREE_HANDLE_BLOCK	;@04D86
	cmp	word ptr ds:[TYPE_MAP_HIGH], -1	;@04D8B
	je	@@34	;@04D90
endif
	push	ds	;@04D92
ifdef	TC101
	mov	ax, TYPE_MAP_LOW	;~0415A
else
	mov	ax, TYPE_MAP_HIGH	;@04D93
endif
	push	ax	;@04D96
	OUTCALL	FREE_HANDLE_BLOCK	;@04D97
@@34:	xor	di, di	;@04D9C
	mov	ax, 10h	;@04D9E
	mul	word ptr ds:[HEADER_PARAGRAPHS]	;@04DA1
	xchg	ax, si	;@04DA5
	mov	di, dx	;@04DA6
	add	si, word ptr ds:[IMAGE_SIZE]	;@04DA8
	adc	di, word ptr ds:[IMAGE_SIZE+2]	;@04DAC
	add	si, 0Fh	;@04DB0
	adc	di, 0	;@04DB3
	and	si, -10h	;@04DB6
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@04DB9
	je	@@35	;@04DBE
	add	si, 10h	;@04DC0
	adc	di, 0	;@04DC3
endif
@@35:	add	si, 30h	;@04DC6
	adc	di, 0	;@04DC9
	xor	ax, ax	;@04DCC
	cmp	word ptr ds:[DEBUG_MODEXT_COUNT], 0	;@04DCE
ifndef	TC101
	jne	@@36	;@04DD3
	cmp	word ptr ds:[DEBUG_COVERAGE_SIZE], 0	;@04DD5
endif
	je	@@38	;@04DDA
ifdef	TC101
	mov	ax, 10h	;~0418F
else
	mov	ax, word ptr ds:[DEBUG_SEGMENTS_COUNT]	;@04DDC
	mov	word ptr ds:[COVERAGE_SEGMENT_COUNT], ax	;@04DDF
@@36:	mov	ax, 20h	;@04DE2
	cmp	byte ptr ds:[OPTION_Z2], 1	;@04DE5
	jne	@@37	;@04DEA
	sub	ax, 14h	;@04DEC
endif
@@37:	add	si, ax	;@04DEF
	adc	di, 0	;@04DF1
@@38:	mov	word ptr ds:[DEBUG_EXTENSION_SIZE], ax	;@04DF4
ifdef	TC101
	mov	bp, offset DEBUG_OUTPUT_TABLES	;~0419A
	mov	cx, 0Fh	;~0419D
else
	mov	word ptr [bp+SDC_START_POS_LOW], si	;@04DF7
	mov	word ptr [bp+SDC_START_POS_HIGH], di	;@04DFA
	push	bp	;@04DFD
	mov	bp, offset DEBUG_OUTPUT_TABLES	;@04DFE
	mov	cx, 11h	;@04E01
endif
@@39:	mov	bx, word ptr cs:[bp]	;@04E04
	mov	word ptr [bx], si	;@04E08
	mov	word ptr [bx+2], di	;@04E0A
	mov	ax, word ptr cs:[bp+2]	;@04E0D
	mov	bx, word ptr cs:[bp+4]	;@04E11
	mul	word ptr [bx]	;@04E15
	add	si, ax	;@04E17
	adc	di, dx	;@04E19
	add	bp, 6	;@04E1B
	loop	@@39	;@04E1E
ifdef	TC101
	mov	word ptr ds:[DEBUG_NAMES_POS], si	;~041BC
	mov	word ptr ds:[DEBUG_NAMES_POS+2], di	;~041C0
else
	pop	bp	;@04E20
	mov	word ptr ds:[DEBUG_NAMES_POS], si	;@04E21
	mov	word ptr ds:[DEBUG_NAMES_POS+2], di	;@04E25
	sub	si, word ptr [bp+SDC_START_POS_LOW]	;@04E29
	sbb	di, word ptr [bp+SDC_START_POS_HIGH]	;@04E2C
	mov	word ptr ds:[DEBUG_INFO_SIZE], si	;@04E2F
	mov	word ptr ds:[DEBUG_INFO_SIZE+2], di	;@04E33
endif
	mov	di, DEBUG_NAMES_POOL_SIZE-4	;@04E37
	mov	ax, 9	;@04E3A
	mul	word ptr [di+DH_GLOBALS_COUNT]	;@04E3D
	add	ax, word ptr ds:[DEBUG_SYMBOLS_POS]	;@04E40
	adc	dx, word ptr ds:[DEBUG_SYMBOLS_POS+2]	;@04E44
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS], ax	;@04E48
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS+2], dx	;@04E4B
	mov	ax, word ptr [di+DH_GLOBALS_COUNT]	;@04E4F
	mov	word ptr [di+DH_SYMBOLS_COUNT], ax	;@04E52
	xor	ax, ax	;@04E55
	mov	word ptr [di+DH_LINES_COUNT], ax	;@04E57
	mov	word ptr [di+DH_SCOPES_COUNT], ax	;@04E5A
	mov	word ptr [di+DH_LOCALS_COUNT], ax	;@04E5D
	mov	word ptr [di+DH_TYPES_COUNT], 17h	;@04E60
	mov	word ptr [di+DH_MEMBERS_COUNT], ax	;@04E65
	mov	word ptr [di+DH_SOURCES_COUNT], ax	;@04E68
	mov	word ptr [di+DH_MODULES_COUNT], ax	;@04E6B
	mov	word ptr [di+DH_SEGMENTS_COUNT], ax	;@04E6E
	mov	word ptr [di+DH_CORRELATIONS_COUNT], ax	;@04E71
	mov	word ptr [di+DH_PARENTS_COUNT], ax	;@04E74
	mov	word ptr [di+DH_OVERLOADS_COUNT], ax	;@04E77
	mov	word ptr [di+DH_CLASSES_COUNT], ax	;@04E7A
	mov	ax, 2*INPUT_BUFFER_SIZE	;@04E7D
	mov	bx, MODULE_NAME_BUFFER-2	;@04E80
	call	POOL_INIT_OR_DIE	;@04E83
	mov	word ptr ds:[NAME_CHAIN_TABLE], 0	;@04E86
	mov	ax, 16h	;@04E8C
	mul	word ptr ds:[MAX_MODULE_SCOPES]	;@04E8F
	mov	bx, DEBUG_SEGMENTS_PTR-2	;@04E93
	call	POOL_INIT_OR_DIE	;@04E96
	mov	ax, 8	;@04E99
	mul	word ptr ds:[MAX_MODULE_CORRELATIONS]	;@04E9C
	mov	bx, CORRELATION_INDEX_PTR-2	;@04EA0
	call	POOL_INIT_OR_DIE	;@04EA3
	mov	ax, word ptr ds:[MAX_MODULE_CORRELATIONS]	;@04EA6
	shl	ax, 1	;@04EA9
	mov	bx, LOCAL_SYMBOLS_PTR-2	;@04EAB
	call	POOL_INIT_OR_DIE	;@04EAE
	mov	ax, 9	;@04EB1
	mul	word ptr ds:[MAX_MODULE_LOCALS]	;@04EB4
	mov	bx, LOCAL_LIST_PTR-2	;@04EB8
	call	POOL_INIT_OR_DIE	;@04EBB
	mov	ax, word ptr ds:[MAX_MODULE_LOCALS]	;@04EBE
	shl	ax, 1	;@04EC1
	mov	bx, SCOPE_STACK_TOP-2	;@04EC3
	call	POOL_INIT_OR_DIE	;@04EC6
	mov	ax, 7FDh	;@04EC9
	mov	bx, DEBUG_SCOPE_CLASSES_POS+8	;@04ECC
ifndef	TC101
	call	POOL_INIT_OR_DIE	;@04ECF
	mov	ax, word ptr ds:[MAX_COVERAGE_OFFSETS]	;@04ED2
	shl	ax, 1	;@04ED5
	mov	bx, word ptr ds:[MAX_COVERAGE_RECORDS]	;@04ED7
	shl	bx, 1	;@04EDB
	shl	bx, 1	;@04EDD
	add	ax, bx	;@04EDF
	mov	bx, COVERAGE_INDEX_PTR-2	;@04EE1
	call	POOL_INIT_OR_DIE	;@04EE4
	mov	ax, word ptr ds:[MAX_COVERAGE_RECORDS]	;@04EE7
	shl	ax, 1	;@04EEA
	mov	bx, COVERAGE_OFFSETS_POS-2	;@04EEC
endif
	call	POOL_INIT_OR_DIE	;@04EEF
	xor	ax, ax	;@04EF2
	mov	word ptr ds:[SCOPE_STACK_PTR], ax	;@04EF4
	mov	word ptr ds:[CORRELATION_PTR], ax	;@04EF7
	mov	word ptr ds:[CORRELATION_INDEX_PTR], ax	;@04EFA
	mov	word ptr ds:[LOCAL_SYMBOLS_PTR], ax	;@04EFD
	mov	word ptr ds:[LOCAL_LIST_PTR], ax	;@04F00
	mov	word ptr ds:[DEBUG_SEGMENTS_PTR], ax	;@04F03
ifndef	TC101
	mov	word ptr ds:[COVERAGE_BUFFER_PTR], ax	;@04F06
	mov	word ptr ds:[COVERAGE_INDEX_PTR], ax	;@04F09
endif
	xor	ax, ax	;@04F0C
	mov	word ptr ds:[NEW_NAME_COUNT], ax	;@04F0E
	mov	word ptr ds:[NAME_BLOCK_FILL], ax	;@04F11
	mov	word ptr ds:[NAME_BLOCK_LIMIT], 7FDh	;@04F14
	mov	word ptr ds:[NAME_BLOCK_HANDLE], DEBUG_SCOPE_CLASSES_POS+8	;@04F1A
	mov	word ptr ds:[NAME_ENTRY_BYTES], ax	;@04F20
	mov	word ptr ds:[NAME_ENTRY_BYTES+2], ax	;@04F23
	mov	word ptr ds:[SYMBOL_DEBUG_NAME], ax	;@04F26
	mov	word ptr ds:[MODULE_TYPE_BASE], ax	;@04F29
	mov	byte ptr ds:[HASH_LOOKUP_MODE], 2	;@04F2C
	les	di, dword ptr ds:[NAME_CHAIN_TABLE]	;@04F31
	mov	cx, INPUT_BUFFER_SIZE	;@04F35
	rep stosw	;@04F38
	mov	ax, word ptr ds:[DEBUG_TYPES_POS]	;@04F3A
	mov	dx, word ptr ds:[DEBUG_TYPES_POS_HIGH]	;@04F3D
	mov	si, offset DEBUG_TYPE_TABLE	;@04F41
	mov	cx, 0B8h	;@04F44
	add	word ptr ds:[DEBUG_TYPES_POS], cx	;@04F47
	adc	word ptr ds:[DEBUG_TYPES_POS_HIGH], 0	;@04F4B
ifdef	IDE
	mov	word ptr ds:[CODE_SEGMENT_WORD], cs	;+3B0D
	mov	bx, CODE_SEGMENT_WORD	;+3B11
else
	mov	bx, LINKER_CODE_SEGMENT	;@04F50
endif
	call	IMAGE_WRITE_FAR	;@04F53
ifndef	TC101
	mov	sp, bp	;@04F56
	pop	bp	;@04F58
endif
	ret	;@04F59
; WALK_DEBUG_SYMBOLS: call the routine in BP (ES:SI = the symbol) for each symbol in the
; sort list (SORT_LIST_SEG, up to SORT_LIST_END; the publics from BUILD_PUBLIC_LIST) that has a
; name (SY_NAME not FFFFh) and is linked (SYMBOL_IS_USED). SUM_DEBUG_COUNTS passes
; ASSIGN_SYMBOL_NUMBER, WRITE_DEBUG_TABLES passes WRITE_DEBUG_NAME.
WALK_DEBUG_SYMBOLS:	xor	bx, bx	;@04F5A
	jmp	short @@3	;@04F5C
@@1:	LOADTAB	es, <SORT_LIST_SEG>	;@04F5E
	mov	si, word ptr es:[bx]	;@04F62
	push	si	;@04F65
	and	si, 3	;@04F66
	shl	si, 1	;@04F69
	shl	si, 1	;@04F6B
	shl	si, 1	;@04F6D
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@04F6F
	pop	si	;@04F73
	cmp	word ptr es:[si+SY_NAME], -1	;@04F74
	je	@@2	;@04F79
	push	di	;@04F7B
	mov	di, si	;@04F7C
	call	SYMBOL_IS_USED	;@04F7E
	pop	di	;@04F81
	jae	@@2	;@04F82
	push	bx	;@04F84
	push	bp	;@04F85
	call	bp	;@04F86
	pop	bp	;@04F88
	pop	bx	;@04F89
@@2:	inc	bx	;@04F8A
	inc	bx	;@04F8B
@@3:	cmp	bx, word ptr ds:[SORT_LIST_END]	;@04F8C
	jb	@@1	;@04F90
	ret	;@04F92
; ASSIGN_SYMBOL_NUMBER: (WALK_DEBUG_SYMBOLS callback from SUM_DEBUG_COUNTS) give the
; symbol at ES:SI the next debug symbol number (DEBUG_SYMBOL_NUMBER), take its type from the
; name's NM_DEBUG_TYPE when SY_DEBUG_TYPE is 0, give its name the next debug name number
; (DEBUG_NAMES_COUNT, kept in NM_DEBUG_NAME), add the name's length+1 to DEBUG_NAMES_POOL_SIZE,
; and count it in DEBUG_GLOBALS_COUNT.
ASSIGN_SYMBOL_NUMBER:	mov	ax, word ptr ds:[DEBUG_SYMBOL_NUMBER]	;@04F93
	mov	word ptr es:[si+SY_DEBUG_NUMBER], ax	;@04F96
	inc	word ptr ds:[DEBUG_SYMBOL_NUMBER]	;@04F9A
	mov	bx, word ptr es:[si+SY_NAME]	;@04F9E
	cmp	word ptr es:[si+SY_DEBUG_TYPE], 0	;@04FA2
	jne	@@1	;@04FA7
	mov	bx, word ptr es:[si+SY_NAME]	;@04FA9
	push	bx	;@04FAD
	and	bx, 3	;@04FAE
	shl	bx, 1	;@04FB1
	shl	bx, 1	;@04FB3
	shl	bx, 1	;@04FB5
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@04FB7
	pop	bx	;@04FBB
	mov	ax, word ptr es:[bx+NM_DEBUG_TYPE]	;@04FBC
	push	si	;@04FC0
	and	si, 3	;@04FC1
	shl	si, 1	;@04FC4
	shl	si, 1	;@04FC6
	shl	si, 1	;@04FC8
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@04FCA
	pop	si	;@04FCE
	mov	word ptr es:[si+SY_DEBUG_TYPE], ax	;@04FCF
@@1:	push	bx	;@04FD3
	and	bx, 3	;@04FD4
	shl	bx, 1	;@04FD7
	shl	bx, 1	;@04FD9
	shl	bx, 1	;@04FDB
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@04FDD
	pop	bx	;@04FE1
	mov	al, byte ptr es:[bx+NM_LENGTH]	;@04FE2
	and	ax, 3Fh	;@04FE6
	inc	ax	;@04FE9
	add	word ptr ds:[DEBUG_NAMES_POOL_SIZE], ax	;@04FEA
	adc	word ptr ds:[DEBUG_NAMES_POOL_SIZE+2], 0	;@04FEE
	inc	word ptr ds:[DEBUG_NAMES_COUNT]	;@04FF3
	mov	ax, word ptr ds:[DEBUG_NAMES_COUNT]	;@04FF7
	mov	word ptr es:[bx+NM_DEBUG_NAME], ax	;@04FFA
	inc	word ptr ds:[DEBUG_GLOBALS_COUNT]	;@04FFE
	ret	;@05002
; WRITE_DEBUG_NAME: (WALK_DEBUG_SYMBOLS callback from WRITE_DEBUG_TABLES) write the
; name of the symbol at ES:SI, zero-terminated and without its length byte, at DEBUG_NAMES_POS
; (advancing it), set SYMBOL_DEBUG_NAME to the name's debug name number (NM_DEBUG_NAME), then
; WRITE_DEBUG_SYMBOL. Clears bits 6-7 of the name's NM_LENGTH in passing.
WRITE_DEBUG_NAME:	push	si	;@05003
	push	ds	;@05004
	mov	si, word ptr es:[si+SY_NAME]	;@05005
	push	ds	;@05009
	pop	es	;@0500A
	push	si	;@0500B
	and	si, 3	;@0500C
	shl	si, 1	;@0500F
	shl	si, 1	;@05011
	shl	si, 1	;@05013
	LOADSEG	ds, <si+NAME_POOL_SEGMENTS>	;@05015
	pop	si	;@05019
	mov	ax, word ptr [si+NM_DEBUG_NAME]	;@0501A
	mov	word ptr es:[SYMBOL_DEBUG_NAME], ax	;@0501D
	inc	si	;@05021
	inc	si	;@05022
	mov	cx, 3Fh	;@05023
	and	cl, byte ptr [si]	;@05026
	mov	byte ptr [si], cl	;@05028
	inc	cx	;@0502A
	mov	bx, cx	;@0502B
	add	bx, si	;@0502D
	mov	al, 0	;@0502F
	xchg	byte ptr [bx], al	;@05031
	pop	ds	;@05033
	push	ax	;@05034
	push	bx	;@05035
	mov	ax, word ptr ds:[DEBUG_NAMES_POS]	;@05036
	mov	dx, word ptr ds:[DEBUG_NAMES_POS+2]	;@05039
	add	word ptr ds:[DEBUG_NAMES_POS], cx	;@0503D
	adc	word ptr ds:[DEBUG_NAMES_POS+2], 0	;@05041
	dec	si	;@05046
	dec	si	;@05047
	mov	bx, si	;@05048
	and	bx, 3	;@0504A
	shl	bx, 1	;@0504D
	shl	bx, 1	;@0504F
	shl	bx, 1	;@05051
	lea	bx, [bx+NAME_POOL_SEGMENTS]	;@05053
	push	si	;@05057
	add	si, 3	;@05058
	call	IMAGE_WRITE_FAR	;@0505B
	pop	si	;@0505E
	push	si	;@0505F
	and	si, 3	;@05060
	shl	si, 1	;@05063
	shl	si, 1	;@05065
	shl	si, 1	;@05067
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@05069
	pop	si	;@0506D
	pop	bx	;@0506E
	pop	ax	;@0506F
	mov	byte ptr es:[bx], al	;@05070
	pop	si	;@05073
	push	si	;@05074
	and	si, 3	;@05075
	shl	si, 1	;@05078
	shl	si, 1	;@0507A
	shl	si, 1	;@0507C
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@0507E
	pop	si	;@05082
	call	WRITE_DEBUG_SYMBOL	;@05083
	ret	;@05086
; COMPARE_BY_FRAME: the sort comparison for segments: when their classes differ, the overlay
; class (OVERLAY_CLASS_NAME) and @OVYDATA (OVYDATA_NAME) go last; otherwise by frame (SG_FRAME), then offset
; in it (SG_OFFSET), then entry address.
COMPARE_BY_FRAME:	push	ax	;@05087
	push	bx	;@05088
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@05089
	mov	ax, word ptr es:[si+SD_CLASS]	;@0508D
	mov	bx, word ptr es:[di+SD_CLASS]	;@05091
	cmp	ax, bx	;@05095
ifdef	TC101
	je	@@6	;~043FB
else
	je	@@3	;@05097
endif
	cmp	ax, word ptr ds:[OVERLAY_CLASS_NAME]	;@05099
	je	@@2	;@0509D
	cmp	bx, word ptr ds:[OVERLAY_CLASS_NAME]	;@0509F
	je	@@1	;@050A3
	cmp	ax, word ptr ds:[OVYDATA_NAME]	;@050A5
	je	@@2	;@050A9
	cmp	bx, word ptr ds:[OVYDATA_NAME]	;@050AB
ifdef	TC101
	jne	@@6	;~04413
else
	jne	@@3	;@050AF
endif
@@1:	stc	;@050B1
	jmp	short @@4	;@050B2
@@2:	clc	;@050B4
	jmp	short @@4	;@050B5
ifndef	TC101
@@3:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@050B7
endif
@@6:	mov	ax, word ptr es:[si+SG_FRAME]	;@050BB
	cmp	ax, word ptr es:[di+SG_FRAME]	;@050BE
	jne	@@4	;@050C1
	mov	ax, word ptr es:[si+SG_OFFSET]	;@050C3
	cmp	ax, word ptr es:[di+SG_OFFSET]	;@050C7
	je	@@5	;@050CB
@@4:	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@050CD
	pop	bx	;@050D1
	pop	ax	;@050D2
	ret	;@050D3
@@5:	cmp	si, di	;@050D4
	jmp	@@4	;@050D6
; BUILD_DEBUG_SEGMENTS: (PERFORM_LINK, with debug information, after SUM_DEBUG_COUNTS) build the
; debug segment table: clear every segment's SG_MARK, gathering the marked (bit 0) segments that
; are not dropped (SD_ACBP not FFh) into RECORD_DATA_BUFFER; allocate DEBUG_SEGMENTS_COUNT 16-byte
; entries at DEBUG_SEGMENTS_PTR, sort them with COMPARE_BY_FRAME, give each segment
; its SG_DEBUG_NUMBER (1..255, wrapping to 1; same byte as SG_MARK), and fill each entry with the
; MD_DEBUG_NUMBER of its module, its frame (GET_FRAME), SG_OFFSET and SD_LENGTH (scope and
; correlation fields 0); set DEBUG_SEGMENTS_END. With no marked segment DEBUG_SEGMENTS_END gets
; the caller's BX (never set here).
BUILD_DEBUG_SEGMENTS:	push	si	;@050D8
	push	di	;@050D9
	xor	si, si	;@050DA
	mov	di, RECORD_DATA_BUFFER	;@050DC
	mov	dx, word ptr ds:[SEGDEF_TABLE_END]	;@050DF
ifdef	TC101
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;~04445
endif
	jmp	short @@3	;@050E3
ifndef	TC101
@@1:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@050E5
endif
@@7:	mov	al, 0	;@050E9
	xchg	byte ptr es:[si+SG_MARK], al	;@050EB
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@050EF
endif
	cmp	byte ptr es:[si+SD_ACBP], 0FFh	;@050F3
	je	@@2	;@050F8
	test	al, 1	;@050FA
	je	@@2	;@050FC
	mov	word ptr [di], si	;@050FE
	inc	di	;@05100
	inc	di	;@05101
@@2:	add	si, size SEGMENT_ENTRY	;@05102
@@3:	cmp	si, dx	;@05105
ifdef	TC101
	jb	@@7	;~04464
else
	jb	@@1	;@05107
endif
	sub	di, RECORD_DATA_BUFFER	;@05109
	jne	@@4	;@0510D
	jmp	@@6	;@0510F
@@4:	mov	ax, di	;@05112
	shr	ax, 1	;@05114
	mov	word ptr ds:[DEBUG_SEGMENTS_COUNT], ax	;@05116
	mov	dx, 10h	;@05119
	mul	dx	;@0511C
	push	ax	;@0511E
	push	di	;@0511F
	mov	bx, CORRELATION_PTR-2	;@05120
	call	POOL_INIT_OR_DIE	;@05123
	les	di, dword ptr ds:[DEBUG_SEGMENTS_PTR]	;@05126
	mov	si, RECORD_DATA_BUFFER	;@0512A
	mov	cx, word ptr ds:[DEBUG_SEGMENTS_COUNT]	;@0512D
	rep movsw	;@05131
	mov	bp, offset COMPARE_BY_FRAME	;@05133
	pop	cx	;@05136
	push	cx	;@05137
	call	SORT	;@05138
	pop	cx	;@0513B
	pop	di	;@0513C
	mov	si, cx	;@0513D
	sub	di, 2	;@0513F
	sub	si, 2	;@05142
	push	ds	;@05145
	push	es	;@05146
	pop	ds	;@05147
	std	;@05148
	shr	cx, 1	;@05149
	rep movsw	;@0514B
	pop	ds	;@0514D
	cld	;@0514E
	add	di, 2	;@0514F
	mov	dl, 0	;@05152
	sub	bx, bx	;@05154
@@5:	add	dl, 1	;@05156
	adc	dl, 0	;@05159
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@0515C
	mov	si, word ptr es:[di]	;@05160
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@05163
	mov	byte ptr es:[si+SG_DEBUG_NUMBER], dl	;@05167
ifdef	TC101
	push	word ptr es:[si+SD_LENGTH]	;~044C8
	push	word ptr es:[si+SG_OFFSET]	;~044CC
else
	push	word ptr es:[si+SG_OFFSET]	;@0516B
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0516F
	push	word ptr es:[si+SD_LENGTH]	;@05173
endif
	push	word ptr es:[si+SD_MODULE]	;@05177
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0517B
endif
	mov	si, word ptr es:[si+SG_FRAME]	;@0517F
	call	GET_FRAME	;@05182
	pop	si	;@05185
ifdef	TC101
	mov	es, word ptr ds:[MODULE_POOL_SEGMENTS]	;~044DC
else
	push	si	;@05186
	and	si, 3	;@05187
	shl	si, 1	;@0518A
	shl	si, 1	;@0518C
	shl	si, 1	;@0518E
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@05190
	pop	si	;@05194
endif
	mov	si, word ptr es:[si+MD_DEBUG_NUMBER]	;@05195
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@05199
	mov	word ptr es:[bx], si	;@0519D
	mov	word ptr es:[bx+DSG_FRAME], ax	;@051A0
ifdef	TC101
	pop	word ptr es:[bx+DSG_OFFSET]	;~044EF
	pop	word ptr es:[bx+DSG_LENGTH]	;~044F3
else
	pop	word ptr es:[bx+DSG_LENGTH]	;@051A4
	pop	word ptr es:[bx+DSG_OFFSET]	;@051A8
endif
	sub	ax, ax	;@051AC
	mov	word ptr es:[bx+DSG_SCOPE_INDEX], ax	;@051AE
	mov	word ptr es:[bx+DSG_SCOPE_COUNT], ax	;@051B2
	mov	word ptr es:[bx+DSG_CORREL_INDEX], ax	;@051B6
	mov	word ptr es:[bx+DSG_CORREL_COUNT], ax	;@051BA
	add	bx, 10h	;@051BE
	add	di, 2	;@051C1
	cmp	di, bx	;@051C4
	JFAR	ja, jbe, @@5	;@051C6
@@6:	mov	word ptr ds:[DEBUG_SEGMENTS_END], bx	;@051C8
	pop	di	;@051CC
	pop	si	;@051CD
	ret	;@051CE
; ADD_WORDS_CHECKED: add CX words at SI to the words at ES:DI; a carry is a debug information
; overflow.
ADD_WORDS_CHECKED:	lodsw	;@051CF
	add	ax, word ptr es:[di]	;@051D0
ifndef	TC101
	jb	@@1	;@051D3
endif
	stosw	;@051D5
	loop	ADD_WORDS_CHECKED	;@051D6
	ret	;@051D8
ifndef	TC101
@@1:	jmp	DEBUG_OVERFLOW	;@051D9
endif
; WRITE_AT: write CX bytes from [BP]:SI (BP points at the segment word, usually
; DS_SEGMENT_SLOT) at the image offset in the doubleword [BX], advancing it.
WRITE_AT:	mov	ax, word ptr [bx]	;@051DC
	mov	dx, word ptr [bx+2]	;@051DE
	add	word ptr [bx], cx	;@051E1
	adc	word ptr [bx+2], 0	;@051E3
	mov	bx, bp	;@051E7
	call	IMAGE_WRITE_FAR	;@051E9
	ret	;@051EC
; DEBUG_NAME_NUMBER frame: no frame: BP is a plain register, the current node of a chained name list; the caller DEBUG_NAME_LOOKUP pushes BP around it. A node: the handle and the offset of the next node, FNE_NODE_NUMBER, FNE_NODE_NAME.
FNE_NODE_NUMBER	equ	4	; of the chain node at BP: the debug name number stored with the name, returned in AX
FNE_NODE_NAME	equ	6	; of the chain node at BP: the counted name
; DEBUG_NAME_NUMBER: the debug name number of the counted name at ES:SI (AH: LOOKUP_COUNTED_NAME
; flags), in AX: the hash-table name's NM_DEBUG_NAME when it has one, else the number of its
; node in the debug chain lists (NAME_CHAIN_TABLE, by HASH_BUCKET); a name in neither gets a
; new node in the current name block (grown by 800h, or a new block; FAIL_OUT_OF_MEMORY if that
; fails) with the next DEBUG_NAMES_COUNT, its length+1 added to DEBUG_NAMES_POOL_SIZE, its node
; size to NAME_ENTRY_BYTES, and NEW_NAME_COUNT counted; WRITE_DEBUG_TABLES writes those names
; out at the end.
DEBUG_NAME_NUMBER:	push	si	;@051ED
ifdef	TC101
	xor	ah, ah	;~04534
endif
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@051EE
	call	LOOKUP_COUNTED_NAME	;@051F2
	pop	dx	;@051F5
	jb	@@1	;@051F6
	mov	ax, word ptr es:[bx+NM_DEBUG_NAME]	;@051F8
	and	ax, ax	;@051FC
	je	@@1	;@051FE
	ret	;@05200
@@1:	mov	es, word ptr ds:[HASH_NAME_SEGMENT]	;@05201
	mov	ax, word ptr ds:[HASH_BUCKET]	;@05205
	shl	ax, 1	;@05208
	mov	word ptr ds:[NAME_CHAIN_HANDLE], MODULE_NAME_BUFFER-2	;@0520A
	lds	bx, dword ptr ds:[NAME_CHAIN_TABLE]	;@05210
	add	bx, ax	;@05214
@@2:	mov	si, word ptr [bx]	;@05216
	and	si, si	;@05218
	je	@@4	;@0521A
	push	ds	;@0521C
	push	bx	;@0521D
	mov	bp, word ptr [bx+2]	;@0521E
	mov	ds, word ptr TABLES_SEGMENT	;@05221
	mov	word ptr ds:[NAME_CHAIN_HANDLE], si	;@05226
	mov	ds, word ptr [si]	;@0522A
	lea	si, [bp+FNE_NODE_NAME]	;@0522C
	mov	di, dx	;@0522F
	lodsb	;@05231
	scasb	;@05232
	jne	@@3	;@05233
	and	ax, 3Fh	;@05235
	mov	cx, ax	;@05238
	repe cmpsb	;@0523A
	jne	@@3	;@0523C
	mov	ax, word ptr ds:[bp+FNE_NODE_NUMBER]	;@0523E
	add	sp, 4	;@05242
	mov	ds, word ptr TABLES_SEGMENT	;@05245
	ret	;@0524A
@@3:	add	sp, 4	;@0524B
	mov	bx, bp	;@0524E
	jmp	@@2	;@05250
@@4:	mov	si, dx	;@05252
	mov	al, byte ptr es:[si]	;@05254
	and	ax, 3Fh	;@05257
	inc	ax	;@0525A
	mov	cx, ax	;@0525B
	add	ax, 7	;@0525D
	push	es	;@05260
	mov	ds, word ptr TABLES_SEGMENT	;@05261
@@5:	mov	di, word ptr ds:[NAME_BLOCK_FILL]	;@05266
	add	di, ax	;@0526A
	jb	@@6	;@0526C
	add	di, 2	;@0526E
	jb	@@6	;@05271
	cmp	di, word ptr ds:[NAME_BLOCK_LIMIT]	;@05273
	ja	@@6	;@05277
	add	word ptr ds:[NAME_ENTRY_BYTES], ax	;@05279
	adc	word ptr ds:[NAME_ENTRY_BYTES+2], 0	;@0527D
	add	word ptr ds:[DEBUG_NAMES_POOL_SIZE], cx	;@05282
	adc	word ptr ds:[DEBUG_NAMES_POOL_SIZE+2], 0	;@05286
	dec	di	;@0528B
	dec	di	;@0528C
	xchg	word ptr ds:[NAME_BLOCK_FILL], di	;@0528D
	mov	si, word ptr ds:[NAME_BLOCK_HANDLE]	;@05291
	mov	ax, ds	;@05295
	push	bx	;@05297
	mov	bx, word ptr ds:[NAME_CHAIN_HANDLE]	;@05298
	mov	ds, word ptr [bx]	;@0529C
	pop	bx	;@0529E
	mov	word ptr [bx+2], di	;@0529F
	mov	word ptr [bx], si	;@052A2
	mov	ds, ax	;@052A4
	mov	es, word ptr [si]	;@052A6
	mov	si, dx	;@052A8
	xor	ax, ax	;@052AA
	stosw	;@052AC
	stosw	;@052AD
	inc	word ptr ds:[DEBUG_NAMES_COUNT]	;@052AE
	mov	ax, word ptr ds:[DEBUG_NAMES_COUNT]	;@052B2
	stosw	;@052B5
	mov	dx, ds	;@052B6
	pop	ds	;@052B8
	lodsb	;@052B9
	and	al, 3Fh	;@052BA
	stosb	;@052BC
	dec	cx	;@052BD
	shr	cx, 1	;@052BE
	rep movsw	;@052C0
	rcl	cx, 1	;@052C2
	rep movsb	;@052C4
	xor	al, al	;@052C6
	stosb	;@052C8
	mov	ds, dx	;@052C9
	mov	ax, word ptr ds:[DEBUG_NAMES_COUNT]	;@052CB
	inc	word ptr ds:[NEW_NAME_COUNT]	;@052CE
	ret	;@052D2
@@6:	push	ax	;@052D3
	push	bx	;@052D4
	push	cx	;@052D5
	push	dx	;@052D6
	add	word ptr ds:[NAME_BLOCK_LIMIT], 800h	;@052D7
	jb	@@9	;@052DD
	push	ds	;@052DF
	push	word ptr ds:[NAME_BLOCK_HANDLE]	;@052E0
	push	word ptr ds:[NAME_BLOCK_LIMIT]	;@052E4
	OUTCALL	RESIZE_POOL_BLOCK	;@052E8
@@7:	and	ax, ax	;@052ED
	jne	@@8	;@052EF
	pop	dx	;@052F1
	pop	cx	;@052F2
	pop	bx	;@052F3
	pop	ax	;@052F4
	jmp	@@5	;@052F5
@@8:	jmp	FAIL_OUT_OF_MEMORY	;@052F8
@@9:	mov	di, word ptr ds:[NAME_BLOCK_HANDLE]	;@052FB
	mov	es, word ptr [di]	;@052FF
	mov	di, word ptr ds:[NAME_BLOCK_FILL]	;@05301
	mov	ax, 0FFFFh	;@05305
	stosw	;@05308
	add	word ptr ds:[NAME_BLOCK_HANDLE], 2	;@05309
	mov	ax, 7FDh	;@0530E
	mov	word ptr ds:[NAME_BLOCK_LIMIT], ax	;@05311
	mov	word ptr ds:[NAME_BLOCK_FILL], 0	;@05314
	push	ds	;@0531A
	push	word ptr ds:[NAME_BLOCK_HANDLE]	;@0531B
	push	ax	;@0531F
	OUTCALL	POOL_INIT	;@05320
	jmp	@@7	;@05325
; DEBUG_NAME_LOOKUP: copy the counted name at ES:SI to the buffer behind MODULE_NAME_BUFFER, upper-cased when
; AL is not 0, and return in AX its debug name number (DEBUG_NAME_NUMBER, AH = name flags; a
; missing name is added). For a C++ name (`@...$...`, `$` not after `@`) the part before the
; `$` is first given a debug name number as well (result discarded).
DEBUG_NAME_LOOKUP:	push	bp	;@05327
ifndef	TC101
	push	ax	;@05328
endif
	push	ds	;@05329
	push	es	;@0532A
	pop	ds	;@0532B
	pop	es	;@0532C
	mov	di, MODULE_NAME_BUFFER+9	;@0532D
ifdef	TC101
	cmp	ax, 0	;~04677
else
	cmp	al, 0	;@05330
endif
	jne	@@1	;@05332
	lodsb	;@05334
ifdef	TC101
	stosb	;~0467D
endif
	and	ax, 3Fh	;@05335
ifndef	TC101
	stosb	;@05338
endif
	mov	cx, ax	;@05339
	shr	cx, 1	;@0533B
	rep movsw	;@0533D
	rcl	cx, 1	;@0533F
	rep movsb	;@05341
	jmp	short @@4	;@05343
@@1:	lodsb	;@05345
ifdef	TC101
	stosb	;~0468E
endif
	and	ax, 3Fh	;@05346
ifndef	TC101
	stosb	;@05349
endif
	mov	cx, ax	;@0534A
@@7:	jcxz	@@4	;@0534C
@@2:	lodsb	;@0534E
	cmp	al, 61h	;@0534F
	jb	@@3	;@05351
	cmp	al, 7Ah	;@05353
ifdef	IDE
	db	077h	;+3FA3
	db	2, 2Ch, 20h	;+3FA4
else
	ja	@@3	;@05355
	sub	al, 20h	;@05357
endif
@@3:	stosb	;@05359
ifdef	TC101
	dec	cx	;~046A2
	jmp	@@7	;~046A3
else
	loop	@@2	;@0535A
endif
@@4:	push	es	;@0535C
	pop	ds	;@0535D
	mov	si, MODULE_NAME_BUFFER+9	;@0535E
	cmp	byte ptr es:[si+1], 40h	;@05361
ifdef	TC101
	jne	@@8	;~046AF
else
	jne	@@6	;@05366
endif
	mov	al, byte ptr es:[si]	;@05368
	and	ax, 3Fh	;@0536B
	mov	cx, ax	;@0536E
ifdef	TC101
	jcxz	@@8	;~046B9
else
	jcxz	@@6	;@05370
endif
	xor	bx, bx	;@05372
@@5:	inc	bx	;@05374
	cmp	byte ptr es:[bx+si], 24h	;@05375
	loopne	@@5	;@05379
ifdef	TC101
	jne	@@8	;~046C4
else
	jne	@@6	;@0537B
endif
	cmp	byte ptr es:[bx+si-1], 40h	;@0537D
ifdef	TC101
	je	@@8	;~046CB
else
	je	@@6	;@05382
endif
	push	si	;@05384
	push	es	;@05385
	mov	al, byte ptr es:[si]	;@05386
	push	ax	;@05389
	dec	bl	;@0538A
	mov	byte ptr es:[si], bl	;@0538C
ifndef	TC101
	xor	ah, ah	;@0538F
endif
	call	DEBUG_NAME_NUMBER	;@05391
	pop	ax	;@05394
	pop	es	;@05395
	pop	si	;@05396
	mov	byte ptr es:[si], al	;@05397
ifndef	TC101
@@6:	pop	ax	;@0539A
endif
@@8:	call	DEBUG_NAME_NUMBER	;@0539B
	pop	bp	;@0539E
	ret	;@0539F
; WRITE_DEBUG_SYMBOL: build the debug entry (DEBUG_RECORD) for the symbol at ES:SI (class, type,
; value) and write it.
WRITE_DEBUG_SYMBOL:	push	bx	;@053A0
	push	cx	;@053A1
	push	dx	;@053A2
	push	si	;@053A3
	push	es	;@053A4
	mov	di, DEBUG_RECORD	;@053A5
	mov	al, byte ptr es:[si+SY_DEBUG_FLAGS]	;@053A8
	mov	byte ptr [di+DE_CLASS], al	;@053AC
	mov	ax, word ptr es:[si+SY_DEBUG_TYPE]	;@053AF
	mov	word ptr [di+DE_TYPE], ax	;@053B3
	push	word ptr es:[si+SY_NAME]	;@053B6
ifndef	TC101
	test	byte ptr es:[si+SY_FLAGS], SYF_IMPORTED	;@053BA
	jne	DEBUG_SYMBOL_IMPORTED	;@053BF
endif
	call	PUBLIC_ADDRESS	;@053C1
	cmp	dh, 1	;@053C4
	jne	DEBUG_SYMBOL_VALUE	;@053C7
	mov	dh, byte ptr [di+DE_CLASS]	;@053C9
	and	dh, 0F8h	;@053CC
	or	dh, 1	;@053CF
	or	byte ptr [di+DE_CLASS], dh	;@053D2
; DEBUG_SYMBOL_VALUE: store AX (segment word) and CX (offset word) in the entry (DEBUG_RECORD),
; and as its name the number in SYMBOL_DEBUG_NAME, or when that is 0 the number DEBUG_NAME_LOOKUP
; gives for the name entry popped from the stack; write the 9 bytes at DEBUG_SYMBOL_NEXT_POS.
DEBUG_SYMBOL_VALUE:	mov	word ptr [di+DE_SEGMENT], ax	;@053D5
	mov	word ptr [di+DE_OFFSET], cx	;@053D8
	pop	si	;@053DB
	mov	ax, word ptr ds:[SYMBOL_DEBUG_NAME]	;@053DC
	and	ax, ax	;@053DF
	jne	@@1	;@053E1
	push	si	;@053E3
	and	si, 3	;@053E4
	shl	si, 1	;@053E7
	shl	si, 1	;@053E9
	shl	si, 1	;@053EB
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@053ED
	pop	si	;@053F1
	add	si, 2	;@053F2
	xor	ax, ax	;@053F5
	call	DEBUG_NAME_LOOKUP	;@053F7
@@1:	mov	si, DEBUG_RECORD	;@053FA
	mov	word ptr [si], ax	;@053FD
	mov	cx, 9	;@053FF
	mov	bx, DEBUG_SYMBOL_NEXT_POS	;@05402
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@05405
	call	WRITE_AT	;@05408
; DEBUG_SYMBOL_DONE: restore the registers and return.
DEBUG_SYMBOL_DONE:	pop	es	;@0540B
	pop	si	;@0540C
	pop	dx	;@0540D
	pop	cx	;@0540E
	pop	bx	;@0540F
	ret	;@05410
ifndef	TC101
; DEBUG_SYMBOL_IMPORTED: an imported symbol (SYF_IMPORTED): its value is segment word 8000h
; (C000h ORed with IMP_ORDINAL for an import by ordinal) and offset word the debug name number
; of its import record's module name (IMP_MODULE_IMPNAME; DEBUG_NAME_LOOKUP, AH = C0h, not
; upper-cased).
DEBUG_SYMBOL_IMPORTED:	push	di	;@05411
	mov	si, word ptr es:[si+SY_MODULE]	;@05412
	LOADTAB	es, <IMPORT_TABLE_SEG>	;@05416
	mov	ax, word ptr es:[si+IMP_ORDINAL]	;@0541A
	or	ax, ax	;@0541E
	je	@@1	;@05420
	or	ax, 4000h	;@05422
@@1:	mov	si, word ptr es:[si+IMP_MODULE_IMPNAME]	;@05425
	or	ax, 8000h	;@05429
	push	ax	;@0542C
	LOADTAB	es, <IMPORT_NAMES_SEG>	;@0542D
	mov	si, word ptr es:[si]	;@05431
	push	si	;@05434
	and	si, 3	;@05435
	shl	si, 1	;@05438
	shl	si, 1	;@0543A
	shl	si, 1	;@0543C
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@0543E
	pop	si	;@05442
	add	si, 2	;@05443
	mov	ax, 0C000h	;@05446
	call	DEBUG_NAME_LOOKUP	;@05449
	mov	cx, ax	;@0544C
	pop	ax	;@0544E
	pop	di	;@0544F
endif
ifdef	TLINKX
	jmp	DEBUG_SYMBOL_VALUE	;=05420
else
ifndef	TC101
	JMPN	DEBUG_SYMBOL_VALUE	;@05450
endif
endif
ifndef	TC101
; DEBUG_SYMBOL_DROP: drop the pushed name word and leave through DEBUG_SYMBOL_DONE without
; writing an entry. Nothing jumps here (unreachable).
DEBUG_SYMBOL_DROP:	add	sp, 2	;@05452
	jmp	DEBUG_SYMBOL_DONE	;@05455
endif
; WRITE_DEBUG_TABLES: (end of PERFORM_LINK, with debug information) write the debug segment table
; (DEBUG_SEGMENTS_COUNT 16-byte entries, at DEBUG_SEGMENTS_POS) and free it; then write each
; linked public's name and debug symbol entry (WALK_DEBUG_SYMBOLS with WRITE_DEBUG_NAME, from
; DEBUG_SYMBOLS_POS); then append the NEW_NAME_COUNT names DEBUG_NAME_NUMBER added to the chain
; blocks, zero-terminated, to the names. bug (read, not run): the loop counts down before it tests, so
; with NEW_NAME_COUNT 0 it goes 65536 times round.
WRITE_DEBUG_TABLES:	mov	ax, 10h	;@05457
	mul	word ptr ds:[DEBUG_SEGMENTS_COUNT]	;@0545A
	xchg	ax, cx	;@0545E
	jcxz	@@1	;@0545F
	mov	bx, CORRELATION_PTR-2	;@05461
	mov	si, word ptr ds:[DEBUG_SEGMENTS_PTR]	;@05464
	mov	dx, word ptr ds:[DEBUG_SEGMENTS_POS+2]	;@05468
	mov	ax, word ptr ds:[DEBUG_SEGMENTS_POS]	;@0546C
	call	IMAGE_WRITE_FAR	;@0546F
	push	ds	;@05472
	mov	ax, CORRELATION_PTR-2	;@05473
	push	ax	;@05476
	OUTCALL	FREE_HANDLE_BLOCK	;@05477
@@1:	add	word ptr ds:[DEBUG_TYPES_COUNT], 0	;@0547C
	mov	ax, word ptr ds:[DEBUG_SYMBOLS_POS]	;@05481
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS], ax	;@05484
	mov	ax, word ptr ds:[DEBUG_SYMBOLS_POS+2]	;@05487
	mov	word ptr ds:[DEBUG_SYMBOL_NEXT_POS+2], ax	;@0548A
	mov	bp, offset WRITE_DEBUG_NAME	;@0548D
	call	WALK_DEBUG_SYMBOLS	;@05490
	mov	word ptr ds:[SYMBOL_DEBUG_NAME], 0	;@05493
	mov	ax, word ptr ds:[DEBUG_NAMES_POS]	;@05499
	mov	dx, word ptr ds:[DEBUG_NAMES_POS+2]	;@0549C
	mov	bx, DEBUG_SCOPE_CLASSES_POS+8	;@054A0
	xor	si, si	;@054A3
@@2:	push	ds	;@054A5
	mov	ds, word ptr [bx]	;@054A6
	cmp	word ptr [si], -1	;@054A8
	je	@@3	;@054AB
	add	si, 6	;@054AD
	mov	cl, byte ptr [si]	;@054B0
	and	cx, 3Fh	;@054B2
	pop	ds	;@054B5
	inc	si	;@054B6
	inc	cx	;@054B7
	push	si	;@054B8
	call	IMAGE_WRITE_FAR	;@054B9
	pop	si	;@054BC
	add	ax, cx	;@054BD
	adc	dx, 0	;@054BF
	add	si, cx	;@054C2
	dec	word ptr ds:[NEW_NAME_COUNT]	;@054C4
	jne	@@2	;@054C8
	ret	;@054CA
@@3:	pop	ds	;@054CB
	add	bx, 2	;@054CC
	xor	si, si	;@054CF
	jmp	@@2	;@054D1
CODE_END
	end
