; LINK.ASM: the link itself: reading modules, communals, stubs and frames of segments, the layout, the EXE header,
; the map's segments and publics, and PERFORM_LINK, which does it in order.
	include	LINKER.INC

COMDEF_NAME_TEXT	equ	NEAR_COMDEF_SEGMENT+2	; the counted name _COMDEF_xx_ of a far communal's segment
FBOV_HEADER	equ	OVERLAY_ENTRY_LOCATION+2	; the 14 bytes of the header of the overlays
NB02_TRAILER	equ	NAME_POOL_TOP-11	; the 8 bytes behind the debug information of a new executable
FMS_MODULE	equ	4	; argument: the module entry whose 11h-byte DEBUG_SCOPE_ENTRYs are searched (pushed last, BX)
FMS_SYMBOL	equ	6	; argument: the symbol entry to match, compared to each entry's extern (pushed first, DI)
CC_SIZE_LOW	equ	-94h	; low word of the largest communal size so far; to SY_COMMUNAL_SIZE. Its high word is at -0Eh, not next to it
CC_NAME_BUFFER	equ	-92h	; 80h-byte buffer: the other module's name as ASCIZ (PASCAL_TO_ASCIZ), appended to the warning text
CC_RECORD	equ	-12h	; communal record being looked at
CC_BEST_RECORD	equ	-10h	; the chosen one
CC_SIZE_HIGH	equ	-0Eh	; high word of the largest size
CC_RELOC_COUNT	equ	-0Ch	; CM_RELOC_COUNT of the communal record being looked at, kept as the best one's
CC_BEST_RELOC_COUNT	equ	-0Ah	; CM_RELOC_COUNT of the chosen communal record; added to the segment's SG_FIXUP_COUNT, EXE_RELOC_COUNT and the module's MD_RELOC_COUNT
CC_KIND	equ	-8	; communal kind: SY_SEGMENT at first, then the chosen record's CM_SEGMENT: a segment entry, FFFEh far or FFFFh near
CC_MODULE	equ	-6	; module entry of the chosen definition, FFFFh none yet; named in the warning
CTB_MODULE	equ	-2	; the symbol's module (SY_MODULE), FFFFh = none; stored as SD_MODULE of the new segments
CTB_SIZE_LOW	equ	-4	; low word of the communal size, SY_COMMUNAL_SIZE
CTB_SIZE_HIGH	equ	-6	; high word of the communal size
CTB_KIND	equ	-8	; SY_SEGMENT: segment entry, FFFEh far or FFFFh near; FFFFh is the only case reported as over 64K
CTB_FIRST_SEGMENT	equ	-0Ah	; first far segment entry made for this symbol, FFFFh until one is made; becomes SY_SEGMENT
PM_NEXT_MODULE	equ	-2	; the module entry after this one, whose start offsets end this one's extern and segment ranges; FFFFh when this is the current (last) module
MSS_TABLE_END	equ	-2	; SEGDEF_TABLE_END at the start, so that the stub entries added during the loop are not visited
MSS_KIND	equ	-4	; byte: SEGMENT_CLASS_KIND of the segment; 3 or more = overlay
CSS_END_LOW	equ	-2	; low word of the segment's length, then of its combined end, aligned start + length; STACK_END_LOW for the stack
CSS_END_HIGH	equ	-4	; high word of the same
CSS_SORT_INDEX	equ	-6	; offset in the sort list (SORT_LIST_SEG) of the current segment
CSS_PACK_RECORD	equ	-8	; 6-byte pack-size record (PACK_SIZE_TABLE_SEG) of the current leader, updated with the end
CSS_KIND	equ	-0Ah	; byte: SEGMENT_CLASS_KIND of the segment; FFh = stack
FPV_NAME	equ	4	; argument: the name (group name) looked up in the table of the groups' ends
CG_GROUP_NAME	equ	-2	; the segment's group name taken from SG_GROUP_NAME (replaced by FFFFh); FFFFh = no group
CG_RELOC_COUNT	equ	-4	; SG_FIXUP_COUNT taken from the segment (cleared), stored in the frame's GE_RELOC_COUNT for its first segment and added for the others
CG_SORT_INDEX	equ	-6	; offset of the current segment in the sort list
CG_PACK_SEGMENT	equ	-8	; with /P: the last code segment (kind 1) seen, FFFFh after any other; FITS_PACKED_FRAME packs into its frame
CG_PACK_SIZE	equ	-0Ah	; that segment's frame size (GE_SIZE), passed to FITS_PACKED_FRAME
CG_LENGTH_HIGH	equ	-0Ch	; high byte (as a word) of the segment length, SD_LENGTH_HI
CG_LENGTH_LOW	equ	-0Eh	; low word of the segment length, SD_LENGTH
CG_FRAME_FIRST	equ	-10h	; the frame's first segment (GE_FIRST_SEGMENT)
CG_GROUP_LAST	equ	-12h	; sort-list offset of the current group's last segment (GET_VALUE_OF_NAME); FFFFh outside a group or at its end
CG_CURRENT_GROUP	equ	-14h	; name of the group being built; FFFFh at the start
CG_KIND	equ	-16h	; byte: SEGMENT_CLASS_KIND of the segment: 1 code, FFh stack, 3+ overlay
CG_ACBP	equ	-18h	; byte: the segment's attributes, SD_ACBP; written only, the code uses DL
CG_LAST_FRAME	equ	-1Ah	; the frame entry last allocated, FFFFh none; a new-exe segment may reuse it while empty
CST_FRAME_SIZE	equ	-2	; the frame's size, GE_SIZE; becomes INITIAL_SP for the stack frame
CST_HAVE_STACK	equ	-4	; byte: 1 when STACK_SEGMENT is set in an old-style EXE
EPA_END_LOW	equ	-4	; low word of the file position after the image, where the debug information starts
EPA_END_HIGH	equ	-2	; high word of that position
MSL_DETAILED	equ	4	; argument: 1 for the detailed map line with /s, as MAP_SEGMENTS got it
MSL_NAME	equ	-2	; segment name, SD_NAME
MSL_CLASS	equ	-4	; class name, SD_CLASS
MSL_MODULE	equ	-6	; module, SD_MODULE, FFFFh none
MSL_FRAME	equ	-8	; the frame's paragraph (GE_PARAGRAPH; GE_NUMBER in a new exe), or the segment-table word when it has no frame
MSL_OFFSET_LOW	equ	-0Ah	; low word of the segment's address, SG_OFFSET
MSL_OFFSET_HIGH	equ	-0Ch	; high byte (as a word) of that address, SG_OFFSET_HI
MSL_END_LOW	equ	-0Eh	; low word of SEGMENT_EXTENT's end address
MSL_END_HIGH	equ	-10h	; high word of the end address
MSL_GROUP_NAME	equ	-14h	; group name (GE_GROUP_NAME), FFFFh none
MSL_LENGTH_LOW	equ	-16h	; low word of the length, SD_LENGTH
MSL_ACBP	equ	-18h	; byte: attributes, SD_ACBP, printed as ACBP=
MSL_LENGTH_HIGH	equ	-1Ah	; byte: high byte of the length, SD_LENGTH_HI
MSG_DETAILED	equ	-2	; AX on entry: 0 the plain segment list, 1 the detailed map; passed on to MAP_SEGMENT_LINE

CODE_BEGIN
; MODULE_ENTRY_SIZES: three words, the length of a MODULE_ENTRY by its MD_DEBUG_KIND (0: 18h, 2 and 4: size MODULE_ENTRY), which the walks over the
; module entries add; then two pieces of messages, ' in module ' (+6) and ' and ' (+12h).
MODULE_ENTRY_SIZES	dw	18h, size MODULE_ENTRY, size MODULE_ENTRY
	db	' in module ', 0, ' and ', 0
; READ_MODULE: read the records of the open file from INPUT_BUFFER (NEXT_RECORD
; loop) until a handler returns, after which PROCESS_FILE_LIST closes the file: MODEND of an object
; file's module (MODULE_ORIGIN 0), STOP_RECORDS (F1h library end, A6h..AAh), LIBRARY_HEADER
; when an extended dictionary is found, or GO_TO_NEXT_LINKED_MODULE when no linked module is
; left. Sets TRIM_MODULE_SEGMENTS (LINK_PHASE 1 with NO_EXT_DICTIONARY) and MODULE_ORIGIN (0;
; in pass 2 for a library module, MD_LIBRARY_PAGE not 0: 2 in phase 4, else 1). In phase 4 a
; library module that was not linked (MD_LINK_ORDER below 2) is not read: GO_TO_NEXT_LINKED_MODULE
; goes on to the next linked one.
READ_MODULE:	mov	byte ptr ds:[TRIM_MODULE_SEGMENTS], 0
	mov	word ptr ds:[MODULE_NAME], -1
	xor	ax, ax
	mov	word ptr ds:[RECORD_LENGTH], ax
	mov	word ptr ds:[MODULE_RECORD_POS], ax
	mov	word ptr ds:[MODULE_RECORD_POS+2], ax
	cmp	byte ptr ds:[LINK_PHASE], 1
	jne	@@1
ifndef	IDE
	cmp	byte ptr ds:[NO_EXT_DICTIONARY], 0
	je	@@1
endif
	mov	byte ptr ds:[TRIM_MODULE_SEGMENTS], 1
@@1:	mov	byte ptr ds:[MODULE_ORIGIN], 0
	mov	si, INPUT_BUFFER
	mov	word ptr ds:[MEMBER_LIST_LENGTH], 0
	mov	word ptr ds:[MEMBER_LIST_BYTES], 0
	cmp	byte ptr ds:[PASS_TWO_FLAG], 1
	jne	NEXT_RECORD
	mov	di, word ptr ds:[CURRENT_MODULE]
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+MODULE_POOL_SEGMENTS>
	pop	di
	cmp	word ptr es:[di+MD_LIBRARY_PAGE], 0
	je	NEXT_RECORD
	mov	byte ptr ds:[MODULE_ORIGIN], 2
	cmp	byte ptr ds:[LINK_PHASE], 4
	je	@@2
	dec	byte ptr ds:[MODULE_ORIGIN]
	jmp	NEXT_RECORD
@@2:	cmp	word ptr es:[di+MD_LINK_ORDER], 2
	jae	NEXT_RECORD
	jmp	GO_TO_NEXT_LINKED_MODULE
ifdef	IDE
; BREAK_SEEN: the user pressed Ctrl-Break: end the link.
BREAK_SEEN:	call	UPDATE_STATUS
	mov	ax, 2
	call	LINKER_FAULT
else
; STOP_ON_BREAK: Ctrl-Break was pressed (BREAK_PRESSED): give INT 23h back and stop with "Terminated by user".
STOP_ON_BREAK:	PUSH_CONSTANT	<0>
	PUSH_CONSTANT	<0>
	call	far ptr RESTORE_CTRL_BREAK
	add	sp, 4
	xor	ax, ax
	push	ax
	mov	ax, 3
	push	ax
	call	FATAL_BREAK
endif
; REFILL_NEXT, REFILL_DISPATCH: refill the record buffer (READ_MORE_INPUT), then go on to the next
; record, or dispatch the current one.
REFILL_NEXT:	call	READ_MORE_INPUT
	jmp	READ_RECORD_START
; REFILL_DISPATCH: refill the input buffer and dispatch the record at its start.
REFILL_DISPATCH:	call	READ_MORE_INPUT
	jmp	DISPATCH_RECORD
; BAD_RECORD, SKIP_TYPDEF, LEAVE_REST_OF_RECORD: entries of the record tables for record types TLINK
; does not handle.  All three skip the record: BAD_RECORD (an unknown type) and SKIP_TYPDEF are
; NOPs that fall into LEAVE_REST_OF_RECORD, which counts it in SKIPPED_RECORD_COUNT, a count that is
; cleared once, before pass 1, but never read.  So an unknown record type is not reported (seen by running).
BAD_RECORD:	nop
; SKIP_TYPDEF: entry for TYPDEF (8Eh): falls into LEAVE_REST_OF_RECORD, as BAD_RECORD does.
SKIP_TYPDEF:	nop
; LEAVE_REST_OF_RECORD: skip to the next record, counting it in SKIPPED_RECORD_COUNT (which nothing reads).
LEAVE_REST_OF_RECORD:	inc	word ptr ds:[SKIPPED_RECORD_COUNT]
	mov	si, word ptr ds:[RECORD_END]
	inc	si
ifdef	IDE
	mov	ax, DGROUP
	mov	es, ax
	cmp	word ptr es:CTRL_C_PRESSED, 1
	je	BREAK_SEEN
else
	mov	ax, _BSS
	mov	es, ax
	cmp	word ptr es:BREAK_PRESSED, 1
	je	STOP_ON_BREAK
endif
; NEXT_RECORD: the next record of the module: check its length, then go to its handler
; in the current pass's table.
NEXT_RECORD:	mov	ax, word ptr ds:[RECORD_LENGTH]
	add	word ptr ds:[MODULE_RECORD_POS], ax
	adc	word ptr ds:[MODULE_RECORD_POS+2], 0
READ_RECORD_START:	mov	cx, word ptr ds:[INPUT_BUFFER_END]
	sub	cx, si
	cmp	cx, 3
	jb	REFILL_NEXT
	mov	bl, byte ptr [si]
	inc	si
	sub	bh, bh
	lodsw
	cmp	ax, INPUT_BUFFER_SIZE+300h
	ja	BAD_RECORD_LENGTH
; DISPATCH_RECORD: the record at SI: refill the buffer if the record is not all in it, mark
; its end (RECORD_END), and jump to its handler in the current pass's table (PASS_RECORD_TABLE).
DISPATCH_RECORD:	mov	cx, word ptr ds:[INPUT_BUFFER_END]
	sub	cx, si
	cmp	cx, ax
	jb	REFILL_DISPATCH
	mov	di, si
	add	di, ax
	dec	di
	mov	word ptr ds:[RECORD_END], di
	mov	word ptr ds:[RECORD_LENGTH], ax
	add	word ptr ds:[RECORD_LENGTH], 3
	shr	bx, 1
ifdef	IDE
	jb	STOP_RECORDS
else
	jb	RECORD_32BIT
	mov	word ptr ds:[RECORD_IS_32BIT], 0
endif
; DISPATCH_HANDLER: jump to the handler of record type BX (a word index) in the current pass's table.
DISPATCH_HANDLER:	shl	bx, 1
	add	bx, word ptr ds:[PASS_RECORD_TABLE]
	mov	ax, word ptr ds:[PREVIOUS_HANDLER_SLOT]
	mov	word ptr ds:[HANDLER_SLOT_BEFORE], ax
	mov	ax, word ptr ds:[RECORD_HANDLER_SLOT]
	mov	word ptr ds:[PREVIOUS_HANDLER_SLOT], ax
	mov	ax, word ptr cs:[bx]
	mov	word ptr ds:[RECORD_HANDLER_SLOT], bx
	jmp	word ptr cs:[bx]
; BAD_RECORD_LENGTH: a record whose length is above INPUT_BUFFER_SIZE+300h ("Bad object file").
BAD_RECORD_LENGTH:	call	CORRUPT_OBJECT
ifndef	IDE
; RECORD_32BIT: an odd record type (the 32-bit form of a record; RECORD_IS_32BIT set): F1h
; (library end) goes to STOP_RECORDS, which ends the reading of the file; under USE32_PROCESSING
; the record goes to its handler, otherwise "32-bit record encountered" is fatal.
RECORD_32BIT:	mov	word ptr ds:[RECORD_IS_32BIT], 1
	cmp	bx, 78h
	je	STOP_RECORDS
	cmp	byte ptr ds:[USE32_PROCESSING], 0
	jne	DISPATCH_HANDLER
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	xor	cx, cx
	push	cx
	mov	ax, M_RECORD_32BIT
	push	ax
	call	FATAL
endif
; STOP_RECORDS: handler for A6h, A8h, AAh (old Intel library records) and F1h (library end,
; from RECORD_32BIT): return from READ_MODULE, which ends the reading of the file (PROCESS_FILE_LIST
; then closes it).
STOP_RECORDS:	ret

; the pass-1 handlers of the object records, by record type / 2 (80h THEADR at 40h ...)
PASS1_RECORDS	dw	55 dup (BAD_RECORD)
	dw	9 dup (LEAVE_REST_OF_RECORD)
	dw	THEADR_START, THEADR_START, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, COMENT
	dw	MODEND, EXTDEF, SKIP_TYPDEF, PUBDEF, LPUBDEF_1
	dw	LINNUM, LNAMES, SEGDEF, GRPDEF, FIXUPP1
	dw	LEAVE_REST_OF_RECORD, LEDATA1, LIDATA1, LIBRARY_HEADER_START
	dw	3 dup (STOP_RECORDS)
	dw	BAD_RECORD, BAD_RECORD, READ_COMDEF, BAD_RECORD, LEXTDEF
	dw	LPUBDEF_1, LCOMDEF
	dw	27 dup (BAD_RECORD)
	dw	LIBRARY_HEADER_START
	dw	7 dup (BAD_RECORD)
PASS2_RECORDS	dw	55 dup (BAD_RECORD)
	dw	9 dup (LEAVE_REST_OF_RECORD)
	dw	THEADR2_START, THEADR2_START, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, COMENT2
	dw	MODEND2
	dw	4 dup (LEAVE_REST_OF_RECORD)
	dw	LINNUM2
	dw	3 dup (LEAVE_REST_OF_RECORD)
	dw	FIXUPP2, LEAVE_REST_OF_RECORD, LEDATA2, LIDATA2, LIBRARY_HEADER_START
	dw	3 dup (STOP_RECORDS)
	dw	BAD_RECORD, BAD_RECORD
	dw	5 dup (LEAVE_REST_OF_RECORD)
	dw	27 dup (BAD_RECORD)
	dw	LIBRARY_HEADER_START
	dw	7 dup (BAD_RECORD)
; ALLOCATE_SEGMENT: a new segment: a cleared SEGMENT_ENTRY (SEGMENT_TABLE_SEG) with SG_FRAME
; (SG_GROUP_NAME: no group), SG_PUBLICS and SG_NEXT_COMBINED FFFFh, kept in LAST_SEGMENT_ENTRY,
; and the parallel cleared SEGDEF_ENTRY (SEGDEF_TABLE_SEG). Returns DI, ES = the SEGDEF pool.
; FAIL_TABLE_LIMIT when a pool is full.
ALLOCATE_SEGMENT:	push	cx
	mov	cx, size SEGMENT_ENTRY
	mov	di, cx
	push	di
	mov	di, SEGMENT_TABLE_END-2
	call	ALLOC_FROM_POOL
	jae	@@1
	call	FAIL_TABLE_LIMIT
@@1:	mov	word ptr ds:[LAST_SEGMENT_ENTRY], di
	push	di
	xor	ax, ax
	cld
	rep	stosb
	pop	di
	dec	word ptr es:[di]
	dec	word ptr es:[di+SG_PUBLICS]
	dec	word ptr es:[di+SG_NEXT_COMBINED]
	mov	cx, size SEGMENT_ENTRY
	mov	di, cx
	push	di
	mov	di, SEGDEF_TABLE_END-2
	call	ALLOC_FROM_POOL
	jae	@@2
	call	FAIL_TABLE_LIMIT
@@2:	push	di
	xor	ax, ax
	cld
	rep	stosb
	pop	di
	pop	cx
	ret
; ADD_SCALED: AX plus DX times 2 (times 8 plus 2 for a new executable, [NEW_EXE_OUTPUT]); carry in DX.
ADD_SCALED:	shl	dx, 1
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@1
	shl	dx, 1
	shl	dx, 1
	add	dx, 2
@@1:	add	ax, dx
	mov	dx, 0
	adc	dx, dx
	ret
; DEFINE_EXEINFO_SYMBOLS: (a phase of PERFORM_LINK) look up __SEGTABLE__, __SEGTABEND__,
; __EXENAME__ and __EXEDATE__ (LOOK_UP_SYMBOL; their symbol entries in SEGTABLE_SYMBOL..EXEDATE_SYMBOL,
; values 1/2/4/8 in OVERLAY_PUBLICS_FOUND). If any is found, make an 18h-byte module record named
; OVRINFO and a segment _EXEINFO_ of class OVRINFO (ACBP 68h) in it, kept in EXEINFO_SEGMENT, and
; define each found symbol in that segment and module (SYF_EXTERNAL cleared).
DEFINE_EXEINFO_SYMBOLS:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	je	@@12
	mov	word ptr ds:[OVERLAY_PUBLICS_FOUND], 0
	mov	si, offset S_SEGTABLE
	mov	ah, 0
	mov	word ptr ds:[HASH_NAME_SEGMENT], BUILTIN_TEXT
	call	LOOK_UP_SYMBOL
	mov	word ptr ds:[SEGTABLE_SYMBOL], bx
	jb	@@1
	or	word ptr ds:[OVERLAY_PUBLICS_FOUND], 1
@@1:	mov	si, offset S_SEGTABEND
	mov	ah, 0
	mov	word ptr ds:[HASH_NAME_SEGMENT], BUILTIN_TEXT
	call	LOOK_UP_SYMBOL
	mov	word ptr ds:[SEGTABEND_SYMBOL], bx
	jb	@@2
	or	word ptr ds:[OVERLAY_PUBLICS_FOUND], 2
@@2:	mov	si, offset S_EXENAME
	mov	ah, 0
	mov	word ptr ds:[HASH_NAME_SEGMENT], BUILTIN_TEXT
	call	LOOK_UP_SYMBOL
	mov	word ptr ds:[EXENAME_SYMBOL], bx
	jb	@@3
	or	word ptr ds:[OVERLAY_PUBLICS_FOUND], 4
@@3:	mov	si, offset S_EXEDATE
	mov	ah, 0
	mov	word ptr ds:[HASH_NAME_SEGMENT], BUILTIN_TEXT
	call	LOOK_UP_SYMBOL
	mov	word ptr ds:[EXEDATE_SYMBOL], bx
	jb	@@4
	or	word ptr ds:[OVERLAY_PUBLICS_FOUND], 8
@@4:	cmp	word ptr ds:[OVERLAY_PUBLICS_FOUND], 0
	jne	@@5
	jmp	@@12
@@5:	push	bx
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]
	add	di, 18h
	jae	@@6
	call	FAIL_TABLE_LIMIT
@@6:	cmp	di, word ptr [bx]
	jbe	@@7
	call	POOL_ALLOC_CHAIN
	pop	bx
	jae	@@8
	call	FAIL_TABLE_LIMIT
@@7:	xchg	word ptr [bx+PL_FREE], di
	pop	bx
@@8:	mov	dx, di
	mov	word ptr ds:[LAST_MODULE_ENTRY], di
	mov	si, di
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	lea	si, [si+MODULE_POOLS]
	mov	si, word ptr [si+PL_FREE]
	mov	word ptr ds:[CURRENT_MODULE_NUMBER], si
	mov	ax, word ptr ds:[OVRINFO_NAME]
	stosw
	mov	ax, word ptr ds:[SEGDEF_TABLE_END]
	stosw
	mov	ax, word ptr ds:[EXTERN_TABLE_END]
	stosw
	mov	ax, word ptr ds:[MODULE_GROUPS_END]
	stosw
	mov	ax, word ptr ds:[DEBUG_SCOPE_TABLE_END]
	stosw
	mov	ax, 1
	stosw
	mov	al, 0
	stosw
	stosw
	stosb
	mov	bx, word ptr ds:[EXEINFO_NAME]
	mov	ax, word ptr ds:[NAME_NUMBER_COUNTER]
	inc	ax
	mov	word ptr ds:[NAME_NUMBER_COUNTER], ax
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	word ptr es:[bx], ax
	call	ALLOCATE_SEGMENT
	mov	word ptr es:[di+SD_NAME], bx
	mov	ax, word ptr ds:[OVRINFO_NAME]
	mov	word ptr es:[di+SD_CLASS], ax
	mov	byte ptr es:[di+SD_ACBP], 68h
	mov	word ptr es:[di+SD_MODULE], dx
	mov	word ptr ds:[EXEINFO_SEGMENT], di
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 1
	je	@@9
	mov	bx, word ptr ds:[SEGTABLE_SYMBOL]
	call	DEFINE_OVERLAY_SYMBOL
@@9:	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 2
	je	@@10
	mov	bx, word ptr ds:[SEGTABEND_SYMBOL]
	call	DEFINE_OVERLAY_SYMBOL
@@10:	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 4
	je	@@11
	mov	bx, word ptr ds:[EXENAME_SYMBOL]
	call	DEFINE_OVERLAY_SYMBOL
@@11:	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 8
	je	@@12
	mov	bx, word ptr ds:[EXEDATE_SYMBOL]
	call	DEFINE_OVERLAY_SYMBOL
@@12:	ret
; DEFINE_OVERLAY_SYMBOL: define symbol BX, one of the overlay manager's, in segment DI of module DX.
DEFINE_OVERLAY_SYMBOL:	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>
	pop	bx
	mov	word ptr es:[bx], di
	and	byte ptr es:[bx+SY_FLAGS], 0FFh-SYF_EXTERNAL
	mov	word ptr es:[bx+SY_MODULE], dx
	ret
; FIND_SYMBOL_DEBUG_SCOPE: carry clear and ES:SI at the DEBUG_SCOPE_ENTRY
; (DEBUG_SCOPE_TABLE_SEG) of module [bp+FMS_MODULE] whose external slot holds symbol [bp+FMS_SYMBOL]; carry set when there is none.
; bug (read, not run): the end of the module's entries is the start of the next module's. For a module that ends a full
; pool of module entries the next pool is taken from SI, which is no longer the module but an offset in the table.
FIND_SYMBOL_DEBUG_SCOPE:	push	bp
	mov	bp, sp
	push	bx
	push	cx
	push	di
	mov	si, word ptr [bp+FMS_MODULE]
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	mov	di, si
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	lea	di, [di+MODULE_POOLS]
	xor	bx, bx
	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]
	mov	bx, word ptr cs:MODULE_ENTRY_SIZES[bx]
	add	bx, si
	mov	si, word ptr es:[si+MD_DEBUG_SCOPE_BASE]
	cmp	bx, word ptr [di+PL_FREE]
	je	@@2
@@1:	mov	bx, word ptr es:[bx+MD_DEBUG_SCOPE_BASE]
	jmp	@@4
@@2:	cmp	di, SYMBOL_POOLS+2*POOL_STEP
	ja	@@3
	mov	bx, si
	and	bx, 3
	inc	bx
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>
	pop	bx
	jmp	@@1
@@3:	mov	bx, word ptr ds:[DEBUG_SCOPE_TABLE_END]
@@4:	cmp	si, bx
	jae	@@5
	LOADTAB	es, <DEBUG_SCOPE_TABLE_SEG>
	mov	di, word ptr es:[si]
	LOADTAB	es, <EXTERN_TABLE_SEG>
	mov	di, word ptr es:[di]
	cmp	di, word ptr [bp+FMS_SYMBOL]
	je	@@6
	add	si, size DEBUG_SCOPE_ENTRY
	jmp	@@4
@@5:	stc
	jmp	@@7
@@6:	LOADTAB	es, <DEBUG_SCOPE_TABLE_SEG>
	clc
@@7:	pop	di
	pop	cx
	pop	bx
	mov	sp, bp
	pop	bp
	ret	4
; RESOLVE_COMMUNALS: resolve a communal symbol from its COMMUNAL_RECs of linked modules: far/near,
; the largest (a tie goes to the one later in the list); typed, the last in the list, the first
; module to define it (the list is pushed at its head); keep its size and module in the symbol and link the symbol into its segment's
; publics; fold the debug counts of an external's DEBUG_SCOPE_ENTRY into its module.  Warns
; "%s conflicts with module %s" when two linked modules' definitions disagree: a far/near kind
; that differs from the one chosen so far (it then returns without resolving the symbol), or
; typed communals of different sizes (it warns and goes on).
RESOLVE_COMMUNALS:	push	bp
	mov	bp, sp
	sub	sp, 94h
	push	si
	push	di
	xor	ax, ax
	mov	word ptr [bp+CC_SIZE_LOW], ax
	mov	word ptr [bp+CC_SIZE_HIGH], ax
	mov	word ptr [bp+CC_BEST_RELOC_COUNT], ax
	dec	ax
	mov	word ptr [bp+CC_MODULE], ax
	mov	ax, word ptr es:[di]
	mov	word ptr [bp+CC_KIND], ax
	mov	si, word ptr es:[di+SY_COMMUNAL_LIST]
@@1:	cmp	si, -1
	jae	@@4
	LOADTAB	es, <COMMUNAL_LIST_SEG>
	mov	word ptr [bp+CC_RECORD], si
	mov	ax, word ptr es:[si+CM_RELOC_COUNT]
	mov	word ptr [bp+CC_RELOC_COUNT], ax
	mov	ax, word ptr es:[si+CM_SIZE]
	mov	bx, word ptr es:[si+CM_MODULE]
	mov	cx, word ptr es:[si+CM_SIZE+2]
	mov	dx, word ptr es:[si+CM_SEGMENT]
	mov	si, word ptr es:[si]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>
	pop	bx
	cmp	word ptr es:[bx+MD_LINK_ORDER], 2
	jb	@@1
	cmp	word ptr [bp+CC_KIND], -2
	jb	@@3
	cmp	dx, word ptr [bp+CC_KIND]
	je	@@2
	jmp	@@16
@@2:	cmp	cx, word ptr [bp+CC_SIZE_HIGH]
	jb	@@1
	jne	@@3
	cmp	ax, word ptr [bp+CC_SIZE_LOW]
	jb	@@1
@@3:	mov	word ptr [bp+CC_SIZE_LOW], ax
	mov	word ptr [bp+CC_MODULE], bx
	mov	word ptr [bp+CC_SIZE_HIGH], cx
	mov	ax, word ptr [bp+CC_RELOC_COUNT]
	mov	word ptr [bp+CC_BEST_RELOC_COUNT], ax
	mov	ax, word ptr [bp+CC_RECORD]
	mov	word ptr [bp+CC_BEST_RECORD], ax
	mov	word ptr [bp+CC_KIND], dx
	jmp	@@1
@@4:	cmp	word ptr [bp+CC_MODULE], -1
	jne	@@5
	jmp	@@15
@@5:	LOADTAB	es, <COMMUNAL_LIST_SEG>
	mov	si, word ptr [bp+CC_BEST_RECORD]
	mov	word ptr es:[si], -2
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	mov	ax, word ptr [bp+CC_SIZE_LOW]
	mov	word ptr es:[di+SY_COMMUNAL_SIZE], ax
	mov	ax, word ptr [bp+CC_SIZE_HIGH]
	mov	word ptr es:[di+SY_COMMUNAL_SIZE+2], ax
	mov	bx, word ptr [bp+CC_MODULE]
	mov	word ptr es:[di+SY_MODULE], bx
	mov	si, word ptr [bp+CC_KIND]
	mov	word ptr es:[di], si
	mov	word ptr es:[di+SY_NEXT_IN_SEGMENT], 0FFFFh
	cmp	si, -2
	jb	@@6
	jmp	@@15
@@6:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	cx, word ptr es:[si+SG_PUBLICS]
	cmp	cx, -1
	je	@@7
	mov	cx, di
	xchg	word ptr es:[si+SG_PUBLICS], cx
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	mov	word ptr es:[di+SY_NEXT_IN_SEGMENT], cx
	LOADTAB	es, <SEGMENT_TABLE_SEG>
@@7:	mov	cx, word ptr [bp+CC_BEST_RELOC_COUNT]
	add	word ptr es:[si+SG_FIXUP_COUNT], cx
	add	word ptr ds:[EXE_RELOC_COUNT], cx
	mov	bx, word ptr [bp+CC_MODULE]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>
	pop	bx
	add	word ptr es:[bx+MD_RELOC_COUNT], cx
	push	di
	push	bx
	call	FIND_SYMBOL_DEBUG_SCOPE
	jae	@@8
	jmp	@@15
@@8:	mov	di, bx
	mov	al, byte ptr es:[si+DSC_DEBUG_KIND]
	mov	bx, word ptr es:[si+DSC_SOURCE_COUNT]
	mov	cx, word ptr es:[si+DSC_LINE_COUNT]
	mov	dx, word ptr es:[si+DSC_SYMBOL_COUNT]
	push	word ptr es:[si+DSC_COVERAGE_SIZE]
	push	word ptr es:[si+DSC_COVERAGE_COUNT]
	push	word ptr es:[si+DSC_RANGE_COUNT]
	push	word ptr es:[si+DSC_RANGE_SYMBOLS]
	push	word ptr es:[si+DSC_CORREL_COUNT]
	push	word ptr es:[si+DSC_SCOPE_COUNT]
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+MODULE_POOL_SEGMENTS>
	pop	di
	cmp	byte ptr es:[di+MD_DEBUG_KIND], 0
	jne	@@9
	mov	byte ptr es:[di+MD_DEBUG_KIND], al
@@9:	cmp	word ptr es:[di+MD_DEBUG_SEGMENTS], 0
	jne	@@10
	inc	word ptr es:[di+MD_DEBUG_SEGMENTS]
@@10:	add	word ptr es:[di+MD_SOURCE_FILES], bx
	pop	bx
	add	word ptr es:[di+MD_SCOPE_COUNT], bx
	pop	bx
	add	word ptr es:[di+MD_CORRELATIONS], bx
	add	word ptr es:[di+MD_LINE_COUNT], cx
	mov	ax, word ptr es:[di+MD_CORRELATIONS]
	cmp	ax, word ptr ds:[MAX_MODULE_CORRELATIONS]
	jbe	@@11
	mov	word ptr ds:[MAX_MODULE_CORRELATIONS], ax
@@11:	cmp	dx, word ptr ds:[MAX_MODULE_LOCALS]
	jbe	@@12
	mov	word ptr ds:[MAX_MODULE_LOCALS], dx
@@12:	pop	bx
	add	dx, bx
	add	word ptr es:[di+MD_SYMBOL_COUNT], dx
	pop	bx
	add	word ptr es:[di+MD_RANGE_COUNT], bx
	pop	dx
	add	word ptr es:[di+MD_COVERAGE_COUNT], dx
	mov	dx, word ptr es:[di+MD_COVERAGE_COUNT]
	cmp	dx, word ptr ds:[MAX_COVERAGE_RECORDS]
	jbe	@@13
	mov	word ptr ds:[MAX_COVERAGE_RECORDS], dx
@@13:	pop	dx
	add	word ptr es:[di+MD_COVERAGE_SIZE], dx
	mov	dx, word ptr es:[di+MD_COVERAGE_SIZE]
	cmp	dx, word ptr ds:[MAX_COVERAGE_OFFSETS]
	jbe	@@14
	mov	word ptr ds:[MAX_COVERAGE_OFFSETS], dx
@@14:	LOADTAB	es, <DEBUG_SCOPE_TABLE_SEG>
	mov	si, word ptr es:[si]
	LOADTAB	es, <EXTERN_TABLE_SEG>
	mov	si, word ptr es:[si]
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	mov	si, word ptr es:[si]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	or	byte ptr es:[si+SG_MARK], 1
@@15:	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret
@@16:	cmp	word ptr [bp+CC_MODULE], -1
	jne	@@17
	jmp	@@2
@@17:	call	REPORT_SYMBOL_CONFLICT
	jmp	@@15
; REPORT_SYMBOL_CONFLICT: report the symbol DI against the current module (CC_MODULE).
REPORT_SYMBOL_CONFLICT:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	di
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	mov	si, word ptr es:[di+SY_NAME]
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>
	pop	si
	cmp	byte ptr es:[si+NM_TEXT], 40h
	mov	di, MESSAGE_NAME_1
	je	@@1
	call	TAKE_NAME
	jmp	@@2
@@1:	push	bx
	call	UNMANGLE_NAME
	pop	bx
@@2:	mov	si, word ptr [bp+CC_MODULE]
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	mov	si, word ptr es:[si]
	mov	di, MESSAGE_NAME_2
	call	TAKE_NAME
	push	bx
	mov	ds, word ptr TABLES_SEGMENT
	push	ds
	mov	ax, MESSAGE_NAME_2
	push	ax
	push	cs
	mov	ax, offset MODULE_ENTRY_SIZES+6
	push	ax
	OUTCALL	STRING_APPEND
	pop	bx
	push	bx
	push	ss
	lea	ax, [bp+CC_NAME_BUFFER]
	push	ax
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>
	pop	bx
	mov	si, word ptr es:[bx]
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>
	pop	si
	inc	si
	inc	si
	push	es
	push	si
	call	PASCAL_TO_ASCIZ
	push	ds
	mov	ax, MESSAGE_NAME_2
	push	ax
	push	ss
	lea	ax, [bp+CC_NAME_BUFFER]
	push	ax
	OUTCALL	STRING_APPEND
	push	ds
	mov	ax, MESSAGE_NAME_2
	push	ax
	push	ds
	mov	ax, MESSAGE_NAME_1
	push	ax
	mov	cx, 8
	push	cx
	mov	ax, M_CONFLICTS_WITH_MODULE
	push	ax
	call	WARNING
	pop	bx
	pop	di
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; ALLOCATE_COMMUNAL: give the communal symbol DI its place (after RESOLVE_COMMUNALS; nothing,
; SYF_COMMUNAL kept, when SY_MODULE is then FFFFh). Far (SY_SEGMENT FFFEh): new FAR_BSS
; segments _COMDEF_xx_ (letters from COMDEF_NAME_COUNTER, no group) of up to 64K each (ACBP 60h,
; then 20h), added to the sort list; the symbol at offset 0 of the first. Near (FFFFh): the end
; of the _COMDEF_ segment in DGROUP (class BSS, ACBP 48h, made once, NEAR_COMDEF_SEGMENT, added to
; the sort list); any other SY_SEGMENT: the end of that segment; the segment grows by the size,
; and the near one reaching 64K (not USE32_PROCESSING) gives "Common segment exceeds 64K" once.
; Clears SYF_COMMUNAL when placed.
ALLOCATE_COMMUNAL:	push	bp
	mov	bp, sp
	sub	sp, 0Ah
	mov	word ptr [bp+CTB_FIRST_SEGMENT], 0FFFFh
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	call	RESOLVE_COMMUNALS
	mov	si, di
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	mov	ax, word ptr es:[si+SY_MODULE]
	mov	word ptr [bp+CTB_MODULE], ax
	cmp	ax, 0FFFFh
	jne	@@1
	jmp	@@12
@@1:	mov	ax, word ptr es:[si+SY_COMMUNAL_SIZE]
	mov	word ptr [bp+CTB_SIZE_LOW], ax
ifdef	IDE
	mov	word ptr [bp-6], 0
else
	mov	ax, word ptr es:[si+SY_COMMUNAL_SIZE+2]
	mov	word ptr [bp+CTB_SIZE_HIGH], ax
endif
	mov	di, word ptr es:[si]
	mov	word ptr [bp+CTB_KIND], di
	cmp	di, -2
	jae	@@2
	jmp	@@10
@@2:	jne	@@8
	mov	dx, word ptr [bp+CTB_SIZE_HIGH]
	mov	ax, word ptr [bp+CTB_SIZE_LOW]
	mov	cx, 60h
	jmp	@@5
@@3:	cmp	dx, 1
	jb	@@7
	ja	@@4
	cmp	ax, 0
	je	@@7
@@4:	push	dx
	push	ax
	mov	dx, 1
	xor	ax, ax
	call	NEW_COMDEF_SEGMENT
	mov	cx, 20h
	pop	ax
	pop	dx
	sub	ax, 0
	sbb	dx, 1
	jmp	@@5
@@5:	cmp	dx, 0
	ja	@@3
	cmp	ax, 0
	jne	@@3
@@6:	xor	ax, ax
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	mov	word ptr es:[si+SY_COMMUNAL_SIZE+2], ax
	mov	word ptr es:[si+SY_COMMUNAL_SIZE], ax
	mov	ax, word ptr [bp+CTB_FIRST_SEGMENT]
	mov	word ptr es:[si], ax
	and	byte ptr es:[si+SY_FLAGS], 0FFh-SYF_COMMUNAL
	jmp	@@12
@@7:	call	NEW_COMDEF_SEGMENT
	jmp	@@6
@@8:	mov	di, word ptr ds:[NEAR_COMDEF_SEGMENT]
	cmp	di, -1
	jne	@@10
	call	ALLOCATE_SEGMENT
	mov	word ptr ds:[NEAR_COMDEF_SEGMENT], di
	mov	ax, word ptr ds:[COMDEF_NAME]
	mov	word ptr es:[di+SD_NAME], ax
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	ax, word ptr ds:[DGROUP_NAME]
	mov	word ptr es:[di+SG_FRAME], ax
	mov	dx, word ptr ds:[BSS_NAME]
	mov	al, 48h
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	byte ptr es:[di+SD_ACBP], al
	mov	word ptr es:[di+SD_CLASS], dx
	mov	ax, word ptr [bp+CTB_MODULE]
	mov	word ptr es:[di+SD_MODULE], ax
	xchg	ax, di
	push	ax
	mov	di, 2
	push	di
	mov	di, SORT_LIST_END-2
	call	ALLOC_FROM_POOL
	jae	@@9
	call	FAIL_TABLE_LIMIT
@@9:	pop	ax
	mov	word ptr es:[di], ax
	xchg	ax, di
@@10:	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	ax, word ptr es:[di+SD_LENGTH]
	push	ax
	add	ax, word ptr [bp+CTB_SIZE_LOW]
	mov	word ptr es:[di+SD_LENGTH], ax
ifdef	IDE
	jb	@@13
else
	mov	al, byte ptr es:[di+SD_LENGTH_HI]
	mov	ah, 0
	push	ax
	adc	ax, word ptr [bp+CTB_SIZE_HIGH]
	mov	byte ptr es:[di+SD_LENGTH_HI], al
	cmp	byte ptr ds:[USE32_PROCESSING], 0
	jne	@@11
	cmp	ax, 0
	jne	@@13
endif
@@11:	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
ifdef	IDE
	pop	word ptr es:[si+4]
else
	pop	word ptr es:[si+SY_COMMUNAL_SIZE+2]
	pop	word ptr es:[si+SY_COMMUNAL_SIZE]
endif
	mov	word ptr es:[si], di
	and	byte ptr es:[si+SY_FLAGS], 0FFh-SYF_COMMUNAL
@@12:	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	mov	sp, bp
	pop	bp
	ret
@@13:	cmp	word ptr [bp+CTB_KIND], -1
	jne	@@11
	cmp	word ptr ds:[COMMON_OVER_64K_REPORTED], -1
	jne	@@11
	mov	word ptr ds:[COMMON_OVER_64K_REPORTED], 1
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	xor	ax, ax
	push	ax
	mov	ax, M_COMMON_OVER_64K
	push	ax
	call	ERROR
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	jmp	@@11
; NEW_COMDEF_SEGMENT: a new segment, named _COMDEF_xx_ with two letters that count, for a far communal; its class is
; FAR_BSS.
NEW_COMDEF_SEGMENT:	push	cx
	push	dx
	push	ax
	push	cx
	mov	ax, word ptr ds:[COMDEF_NAME_COUNTER]
	inc	ax
	mov	word ptr ds:[COMDEF_NAME_COUNTER], ax
	mov	dl, 1Ah
	div	dl
	add	ax, 4141h
	push	si
	mov	si, COMDEF_NAME_TEXT
	mov	byte ptr [si], 0Bh
	mov	word ptr [si+1], 435Fh
	mov	word ptr [si+3], 4D4Fh
	mov	word ptr [si+5], 4544h
	mov	word ptr [si+7], 5F46h
	mov	word ptr [si+9], ax
	mov	byte ptr [si+0Bh], 5Fh
	mov	ah, 80h
	mov	word ptr ds:[HASH_NAME_SEGMENT], ds
	call	LOOKUP_COUNTED_NAME
	push	bx
	call	ALLOCATE_SEGMENT
	pop	bx
	mov	word ptr es:[di], bx
	mov	ax, word ptr ds:[NAME_NUMBER_COUNTER]
	inc	ax
	mov	word ptr ds:[NAME_NUMBER_COUNTER], ax
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	word ptr es:[bx], ax
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	word ptr es:[di], 0FFFFh
	pop	si
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	pop	cx
	mov	byte ptr es:[di+SD_ACBP], cl
	mov	dx, word ptr ds:[FAR_BSS_NAME]
	mov	word ptr es:[di+SD_CLASS], dx
	mov	ax, word ptr [bp+CTB_MODULE]
	mov	word ptr es:[di+SD_MODULE], ax
	xchg	ax, di
	push	ax
	mov	di, 2
	push	di
	mov	di, SORT_LIST_END-2
	call	ALLOC_FROM_POOL
	jae	@@1
	call	FAIL_TABLE_LIMIT
@@1:	pop	ax
	mov	word ptr es:[di], ax
	xchg	ax, di
	pop	ax
	pop	dx
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	word ptr es:[di+SD_LENGTH], ax
	mov	byte ptr es:[di+SD_LENGTH_HI], dl
	cmp	word ptr [bp+CTB_FIRST_SEGMENT], -1
	jne	@@2
	mov	word ptr [bp+CTB_FIRST_SEGMENT], di
@@2:	pop	cx
	ret
; ALLOCATE_COMMUNALS: ALLOCATE_COMMUNAL for every communal symbol that is not local or
; external, in all four symbol pools (the link-order test is dead: SY_FLAGS is never just 1
; here); then empty and trim the communal record table (COMMUNAL_LIST_SEG).
ALLOCATE_COMMUNALS:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	xor	di, di
	push	di
	mov	bx, SYMBOL_POOLS
@@1:	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	jmp	@@5
@@2:	test	byte ptr es:[di+SY_FLAGS], SYF_LOCAL or SYF_EXTERNAL
	jne	@@4
	test	byte ptr es:[di+SY_FLAGS], SYF_COMMUNAL
	je	@@4
	push	bx
	mov	bx, word ptr es:[di+SY_MODULE]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>
	pop	bx
	mov	ax, word ptr es:[bx+MD_LINK_ORDER]
	pop	bx
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	cmp	ax, 2
	jae	@@3
	cmp	byte ptr es:[di+SY_FLAGS], 1
	je	@@4
@@3:	call	ALLOCATE_COMMUNAL
@@4:	add	di, word ptr ds:[SYMBOL_ENTRY_SIZE]
@@5:	cmp	di, word ptr [bx+PL_FREE]
	jb	@@2
	cmp	bx, SYMBOL_POOLS+2*POOL_STEP
	ja	@@6
	add	bx, 8
	pop	di
	inc	di
	push	di
	jmp	@@1
@@6:	pop	ax
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; PROCESS_MODULE: link module entry SI and, first, every module it needs, unless it is
; already done (MD_LINK_ORDER 2 or more). AX = running relocation total (adds MD_RELOC_COUNT),
; DX = running link order number. Marks it in progress (2), then for each of its extern slots
; sets SYF_REFERENCED in the symbol; a defined public's module (SY_MODULE) is processed in
; turn; in NE output an imported symbol gets IMP_REFERENCED = FFFFh. Then gives the module the
; next order number (DX+1 into MD_LINK_ORDER) and appends its segment entries to the sort list
; (SORT_LIST_SEG); DEBSYM/DEBTYP class segments are dropped instead (SD_ACBP FFh).
PROCESS_MODULE:	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	cmp	word ptr es:[si+MD_LINK_ORDER], 2
	jb	@@2
	ret
@@1:	mov	ax, M_LINKER_STACK_OVERFLOW
	push	ax
	call	FATAL
@@2:	push	bp
	mov	bp, sp
	cmp	bp, offset STACK_LIMIT
	jb	@@1
	sub	sp, 2
	push	bx
	push	cx
	push	di
	mov	di, si
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	lea	di, [di+MODULE_POOLS]
	mov	word ptr es:[si+MD_LINK_ORDER], 2
	push	si
	add	ax, word ptr es:[si+MD_RELOC_COUNT]
	cmp	si, word ptr ds:[CURRENT_MODULE_NUMBER]
	jne	@@3
	mov	cx, word ptr ds:[EXTERN_LIST_TAIL]
	add	cx, 2
	mov	word ptr [bp+PM_NEXT_MODULE], 0FFFFh
	jmp	@@4
@@3:	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]
	mov	bh, 0
	mov	bx, word ptr cs:MODULE_ENTRY_SIZES[bx]
	push	si
	add	si, bx
	mov	word ptr [bp+PM_NEXT_MODULE], si
	cmp	si, word ptr [di+PL_FREE]
	pop	si
	jae	@@7
	mov	cx, word ptr es:[bx+si+MD_EXTERN_BASE]
@@4:	mov	bx, word ptr es:[si+MD_EXTERN_BASE]
@@5:	cmp	bx, cx
	jb	@@6
	jmp	@@10
@@6:	LOADTAB	es, <EXTERN_TABLE_SEG>
	mov	si, word ptr es:[bx]
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	or	byte ptr es:[si+SY_FLAGS], SYF_REFERENCED
	test	byte ptr es:[si+SY_FLAGS], SYF_COMMUNAL or SYF_EXTERNAL
	jne	@@9
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@8
	test	byte ptr es:[si+SY_FLAGS], SYF_IMPORTED
	je	@@8
	mov	si, word ptr es:[si+SY_IMPORT]
	LOADTAB	es, <IMPORT_TABLE_SEG>
	mov	word ptr es:[si+IMP_REFERENCED], 0FFFFh
	jmp	@@9
@@7:	mov	bx, word ptr es:[si+MD_EXTERN_BASE]
	add	di, 8
	push	si
	and	si, 3
	inc	si
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	mov	cx, word ptr es:[si+MD_EXTERN_BASE]
	mov	word ptr [bp+PM_NEXT_MODULE], si
	pop	si
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	jmp	@@5
@@8:	mov	si, word ptr es:[si+SY_MODULE]
	call	PROCESS_MODULE
@@9:	add	bx, 2
	jmp	@@5
@@10:	pop	si
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	inc	dx
	mov	word ptr es:[si+MD_LINK_ORDER], dx
	mov	bx, word ptr es:[si+MD_SEGMENT_BASE]
	push	si
	mov	si, word ptr [bp+PM_NEXT_MODULE]
	cmp	si, -1
	jne	@@11
	mov	cx, word ptr ds:[LAST_SEGMENT_ENTRY]
	add	cx, size SEGMENT_ENTRY
	jmp	@@12
@@11:	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	mov	cx, word ptr es:[si+MD_SEGMENT_BASE]
@@12:	pop	si
@@13:	cmp	bx, cx
	jae	@@17
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	push	ax
	mov	ax, word ptr es:[bx+SD_CLASS]
	cmp	ax, word ptr ds:[DEBSYM_NAME]
	je	@@16
	cmp	ax, word ptr ds:[DEBTYP_NAME]
	je	@@16
	pop	ax
	mov	di, 2
	push	di
	mov	di, SORT_LIST_END-2
	call	ALLOC_FROM_POOL
	jae	@@14
	call	FAIL_TABLE_LIMIT
@@14:	mov	word ptr es:[di], bx
@@15:	add	bx, size SEGMENT_ENTRY
	jmp	@@13
@@16:	pop	ax
	mov	byte ptr es:[bx+SD_ACBP], 0FFh
	jmp	@@15
@@17:	pop	di
	pop	cx
	pop	bx
	mov	sp, bp
	pop	bp
	ret
; PROCESS_MODULES: (a phase of PERFORM_LINK) PROCESS_MODULE the start module (START_MODULE; in NE
; output not when it is an unneeded library module, MD_LINK_ORDER 1), then every module entry
; still at MD_LINK_ORDER 0, up to LAST_MODULE_ENTRY. Stores the last order number in
; MODULE_ORDER_COUNTER and the relocation total in EXE_RELOC_COUNT, then calls ALLOCATE_COMMUNALS.
PROCESS_MODULES:	xor	ax, ax
	mov	dx, 2
	mov	si, word ptr ds:[START_MODULE]
	cmp	si, -1
	je	@@2
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	jne	@@1
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	cmp	word ptr es:[si+MD_LINK_ORDER], 1
	je	@@2
@@1:	call	PROCESS_MODULE
@@2:	push	di
	xor	si, si
	push	si
	mov	di, MODULE_POOLS
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
@@3:	cmp	word ptr es:[si+MD_LINK_ORDER], 0
	jne	@@4
	call	PROCESS_MODULE
@@4:	cmp	si, word ptr ds:[LAST_MODULE_ENTRY]
	je	@@6
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]
	mov	bh, 0
	add	si, word ptr cs:MODULE_ENTRY_SIZES[bx]
	cmp	si, word ptr [di+PL_FREE]
	jb	@@3
	cmp	di, MODULE_POOLS+2*POOL_STEP
	jbe	@@5
	jmp	@@6
@@5:	add	di, 8
	and	si, 3
	inc	si
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	jmp	@@3
@@6:	add	sp, 2
	pop	di
	mov	word ptr ds:[MODULE_ORDER_COUNTER], dx
	mov	word ptr ds:[EXE_RELOC_COUNT], ax
	call	ALLOCATE_COMMUNALS
	ret
; CHECK_OVR_PREPARE: (a phase of PERFORM_LINK, with overlays) look up `__OvrPrepare`; when it is a
; defined public whose module is not linked yet (MD_LINK_ORDER below 2), link that module
; (PROCESS_MODULE), updating MODULE_ORDER_COUNTER and adding to EXE_RELOC_COUNT.
CHECK_OVR_PREPARE:	mov	si, offset S_OVRPREPARE
	mov	ah, 0
	mov	word ptr ds:[HASH_NAME_SEGMENT], BUILTIN_TEXT
	call	LOOK_UP_SYMBOL
	jb	@@1
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>
	pop	bx
	test	byte ptr es:[bx+SY_FLAGS], SYF_COMMUNAL or SYF_EXTERNAL
	jne	@@1
	mov	bx, word ptr es:[bx+SY_MODULE]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>
	pop	bx
	cmp	word ptr es:[bx+MD_LINK_ORDER], 2
	jae	@@1
	mov	dx, word ptr ds:[MODULE_ORDER_COUNTER]
	mov	si, bx
	xor	ax, ax
	call	PROCESS_MODULE
	mov	word ptr ds:[MODULE_ORDER_COUNTER], dx
	add	word ptr ds:[EXE_RELOC_COUNT], ax
@@1:	ret
; COMPARE_SEGMENT_ORDER: the SORT comparison PERFORM_LINK uses on the segment list (SORT_LIST_SEG)
; after LINK_COMBINED_SEGMENTS: carry set when segment SI sorts before DI (SORT reads only
; carry); ES left at SORT_LIST_SEG. Absolute segments (SD_ACBP align bits 0) come first, then
; by class (SD_CLASS): class FFFFh first; with overlays the OVYDATA_NAME and then
; OVERLAY_CLASS_NAME classes last; with DOSSEG (DOSSEG_ORDER) classes ending in CODE first
; (ENDCODE last of them), STACK last, other DGROUP segments after non-DGROUP ones, BEGDATA
; first and BSS last (two classes of one such kind are not ordered); otherwise by the number
; NUMBER_NAME_AND_CLASS gave the class name. In one class: by the segment name's number, then the
; DOSSEG _TEXT segment (DOSSEG_TEXT_SEGMENT) first, then entry order.
COMPARE_SEGMENT_ORDER:	push	bx
	push	ax
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	test	byte ptr es:[si+SD_ACBP], 0E0h
	je	@@1
	test	byte ptr es:[di+SD_ACBP], 0E0h
	je	@@2
	mov	bx, word ptr es:[di+SD_CLASS]
	mov	ax, word ptr es:[si+SD_CLASS]
	cmp	ax, bx
	je	@@3
	cmp	ax, 0FFFFh
	je	@@1
	cmp	bx, -1
	je	@@2
	cmp	byte ptr ds:[OVERLAYS_PRESENT], 0
	je	@@7
	cmp	ax, word ptr ds:[OVERLAY_CLASS_NAME]
	je	@@2
	cmp	bx, word ptr ds:[OVERLAY_CLASS_NAME]
	je	@@1
	cmp	ax, word ptr ds:[OVYDATA_NAME]
	je	@@2
	cmp	bx, word ptr ds:[OVYDATA_NAME]
	jne	@@7
@@1:	stc
	jmp	@@6
@@2:	clc
	jmp	@@6
@@3:	mov	ax, word ptr es:[si+SD_NAME]
	cmp	ax, word ptr es:[di+SD_NAME]
	je	@@4
	push	ax
	mov	bx, word ptr es:[di+SD_NAME]
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	ax, word ptr es:[bx]
	pop	bx
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	cmp	word ptr es:[bx], ax
	jmp	@@6
@@4:
ifndef	IDE
	cmp	byte ptr ds:[DOSSEG_ORDER], 1
	jne	@@5
	mov	ax, word ptr ds:[DOSSEG_TEXT_SEGMENT]
	cmp	si, ax
	je	@@1
	cmp	di, ax
	je	@@2
endif
@@5:	cmp	si, di
@@6:	lahf
	LOADTAB	es, <SORT_LIST_SEG>
	sahf
	pop	ax
	pop	bx
	ret
@@7:
ifndef	IDE
	cmp	byte ptr ds:[DOSSEG_ORDER], 1
	je	@@9
endif
@@8:	push	word ptr es:[si+SD_CLASS]
	mov	bx, word ptr es:[di+SD_CLASS]
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	ax, word ptr es:[bx]
	pop	bx
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	cmp	word ptr es:[bx], ax
	jmp	@@6
ifndef	IDE
@@9:	push	si
	push	di
	push	cx
	push	si
	push	di
	mov	si, word ptr es:[si+SD_CLASS]
	mov	di, word ptr es:[di+SD_CLASS]
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]
	pop	si
	xor	cx, cx
	mov	al, byte ptr es:[si+NM_LENGTH]
	and	ax, 3Fh
	cmp	ax, 4
	jb	@@10
	add	si, ax
	cmp	word ptr es:[si-1], 4F43h
	jne	@@10
	cmp	word ptr es:[si+1], 4544h
	jne	@@10
	inc	cl
@@10:	push	di
	and	di, 7
	shl	di, 1
	shl	di, 1
	shl	di, 1
	mov	es, word ptr [di+NAME_POOL_SEGMENTS]
	pop	di
	mov	al, byte ptr es:[di+NM_LENGTH]
	and	ax, 3Fh
	cmp	ax, 4
	jb	@@11
	add	di, ax
	cmp	word ptr es:[di-1], 4F43h
	jne	@@11
	cmp	word ptr es:[di+1], 4544h
	jne	@@11
	inc	ch
@@11:	pop	di
	pop	si
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]
	cmp	ch, cl
	je	@@12
	jmp	@@27
@@12:	and	cx, cx
	jne	@@19
	mov	ax, word ptr ds:[STACK_NAME]
	cmp	ax, word ptr es:[si+SD_CLASS]
	jne	@@13
	inc	cl
@@13:	cmp	ax, word ptr es:[di+SD_CLASS]
	jne	@@14
	inc	ch
@@14:	cmp	cl, ch
	je	@@15
	jmp	@@27
@@15:	and	cx, cx
	je	@@16
	jmp	@@28
@@16:	xor	cx, cx
	mov	ax, word ptr ds:[DGROUP_NAME]
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]
	cmp	ax, word ptr es:[si+SG_FRAME]
	jne	@@17
	inc	cl
@@17:	cmp	ax, word ptr es:[di+SG_FRAME]
	jne	@@18
	inc	ch
@@18:	cmp	cl, ch
	jne	@@27
	and	cx, cx
	jne	@@22
	pop	cx
	pop	di
	pop	si
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]
	jmp	@@8
@@19:	xor	cx, cx
	mov	ax, word ptr ds:[ENDCODE_NAME]
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]
	cmp	ax, word ptr es:[si+SD_CLASS]
	jne	@@20
	inc	cl
@@20:	cmp	ax, word ptr es:[di+SD_CLASS]
	jne	@@21
	inc	ch
@@21:	cmp	cl, ch
	jne	@@27
	jmp	@@28
@@22:	xor	cx, cx
	mov	ax, word ptr ds:[BEGDATA_NAME]
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]
	cmp	ax, word ptr es:[si+SD_CLASS]
	jne	@@23
	inc	cl
@@23:	cmp	ax, word ptr es:[di+SD_CLASS]
	jne	@@24
	inc	ch
@@24:	cmp	ch, cl
	jne	@@27
	and	cx, cx
	jne	@@28
	xor	cx, cx
	mov	ax, word ptr ds:[BSS_NAME]
	cmp	ax, word ptr es:[si+SD_CLASS]
	jne	@@25
	inc	cl
@@25:	cmp	ax, word ptr es:[di+SD_CLASS]
	jne	@@26
	inc	ch
@@26:	cmp	cl, ch
	jne	@@27
	and	cx, cx
	jne	@@28
	pop	cx
	pop	di
	pop	si
	jmp	@@8
	cmp	cl, ch
@@27:	pop	cx
	pop	di
	pop	si
	jmp	@@6
@@28:	xor	al, al
	jmp	@@27
endif
; ASSIGN_STUB_OFFSETS: BX = stub segment entry, DI = overlay segment entry (ES =
; SEGMENT_TABLE_SEG). Points the overlay segment at its stub (SG_STUB_SEGMENT), gives each of
; its publics a 5-byte stub entry (SY_STUB_OFFSET) from the stub's current length (SD_LENGTH,
; 20h for a new stub), moves them onto the stub's SG_PUBLICS chain, and stores the new length.
ASSIGN_STUB_OFFSETS:	push	ax
	push	cx
	push	si
	mov	ax, word ptr es:[bx+SG_PUBLICS]
	mov	si, word ptr es:[di+SG_PUBLICS]
	mov	word ptr es:[di+SG_STUB_SEGMENT], bx
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	cx, word ptr es:[bx+SD_LENGTH]
@@1:	cmp	si, -1
	je	@@2
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	push	word ptr es:[si+SY_NEXT_IN_SEGMENT]
	mov	word ptr es:[si+SY_STUB_OFFSET], cx
	mov	word ptr es:[si+SY_NEXT_IN_SEGMENT], ax
	mov	ax, si
	add	cx, 5
	pop	si
	jmp	@@1
@@2:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	word ptr es:[bx+SG_PUBLICS], ax
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	word ptr es:[bx+SD_LENGTH], cx
	pop	si
	pop	cx
	pop	ax
	ret
; MAKE_STUB_SEGMENTS: walk each combined-segment list (SG_NEXT_COMBINED, from
; LINK_COMBINED_SEGMENTS), giving every member the head's SG_GROUP_NAME and clearing the links to
; FFFFh. When the head is of overlay kind (SEGMENT_CLASS_KIND 3 or 4) first make one stub segment
; entry for the list (ALLOCATE_SEGMENT: the head's name and module, class STUBSEG, ACBP 60h,
; length 20h), append it to the sort list (SORT_LIST_SEG), and give publics stub entries in it
; (ASSIGN_STUB_OFFSETS): the head's, and for kind 3 every member's too. Stub entries made here
; are not visited (MSS_TABLE_END).
MAKE_STUB_SEGMENTS:	push	bp
	mov	bp, sp
	lea	sp, [bp-6]
	push	si
	push	di
	xor	si, si
	mov	ax, word ptr ds:[SEGDEF_TABLE_END]
	mov	word ptr [bp+MSS_TABLE_END], ax
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	jmp	@@3
@@1:	jmp	@@7
@@2:	add	si, size SEGMENT_ENTRY
@@3:	cmp	si, word ptr [bp+MSS_TABLE_END]
	jae	@@1
	cmp	word ptr es:[si+SG_NEXT_COMBINED], -1
	je	@@2
	mov	dx, word ptr es:[si+SG_FRAME]
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	call	SEGMENT_CLASS_KIND
	mov	byte ptr [bp+MSS_KIND], al
	mov	di, si
	cmp	al, 3
	jl	@@5
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	je	@@5
	call	ALLOCATE_SEGMENT
	mov	byte ptr es:[di+SD_ACBP], 60h
	mov	cx, word ptr es:[si+SD_NAME]
	mov	word ptr es:[di+SD_NAME], cx
	mov	cx, word ptr es:[si+SD_MODULE]
	mov	word ptr es:[di+SD_MODULE], cx
	mov	cx, word ptr ds:[STUBSEG_NAME]
	mov	word ptr es:[di+SD_CLASS], cx
	mov	word ptr es:[di+SD_LENGTH], 20h
	mov	bx, di
	mov	di, 2
	push	di
	mov	di, SORT_LIST_END-2
	call	ALLOC_FROM_POOL
	jae	@@4
	call	FAIL_TABLE_LIMIT
@@4:	mov	word ptr es:[di], bx
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	di, si
	jmp	@@6
@@5:	mov	ax, 0FFFFh
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	xchg	word ptr es:[di+SG_NEXT_COMBINED], ax
	cmp	ax, 0FFFEh
	je	@@2
	xchg	ax, di
	mov	word ptr es:[di+SG_FRAME], dx
	cmp	byte ptr [bp+MSS_KIND], 3
	jne	@@5
@@6:	call	ASSIGN_STUB_OFFSETS
	jmp	@@5
@@7:	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret
; FIND_EARLIER_SEGMENT: BX = the first entry from BX up to SI that is a live, combinable
; segment (ACBP not FFh, combine bits not 0, not big) in the same group as SI (SG_GROUP_NAME,
; not FFFFh) or of the same name (AX = SI's SD_NAME) and class; BX >= SI when there is none.
; In that case, if SI has no group, a later combinable segment of the same name and class
; that has a group gives SI its group name.
FIND_EARLIER_SEGMENT:	push	cx
	push	dx
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	cx, word ptr es:[si+SG_FRAME]
	jmp	@@2
@@1:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	add	bx, size SEGMENT_ENTRY
@@2:	cmp	bx, si
	jae	@@6
	cmp	cx, word ptr es:[bx+SG_FRAME]
	jne	@@3
	cmp	cx, -1
	jne	@@4
@@3:	LOADTAB	es, <SEGDEF_TABLE_SEG>
	cmp	ax, word ptr es:[bx+SD_NAME]
	jne	@@1
	mov	dx, word ptr es:[si+SD_CLASS]
	cmp	dx, word ptr es:[bx+SD_CLASS]
	jne	@@1
@@4:	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	dh, byte ptr es:[bx+SD_ACBP]
	cmp	dh, 0FFh
	je	@@1
	test	dh, 1Ch
	je	@@1
	test	dh, 2
	jne	@@1
@@5:	pop	dx
	pop	cx
	ret
@@6:	cmp	cx, -1
	jne	@@5
@@7:	add	bx, size SEGMENT_ENTRY
	cmp	bx, word ptr ds:[SEGDEF_TABLE_END]
	jae	@@5
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	cmp	cx, word ptr es:[bx+SG_FRAME]
	je	@@7
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	cmp	ax, word ptr es:[bx+SD_NAME]
	jne	@@7
	mov	dx, word ptr es:[si+SD_CLASS]
	cmp	dx, word ptr es:[bx+SD_CLASS]
	jne	@@7
	mov	dh, byte ptr es:[bx+SD_ACBP]
	cmp	dh, 0FFh
	je	@@7
	test	dh, 1Ch
	je	@@7
	test	dh, 2
	jne	@@7
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	cx, word ptr es:[bx+SG_FRAME]
	mov	word ptr es:[si+SG_FRAME], cx
	jmp	@@5
; LINK_COMBINED_SEGMENTS: (a phase of PERFORM_LINK) drop the segments of library modules not linked
; (MD_LINK_ORDER 1: SD_ACBP = FFh; dropped segments are skipped); start every other segment's
; SG_NEXT_COMBINED list (FFFEh ends it) and link each combinable segment (combine bits not 0,
; not big) after the earlier segment FIND_EARLIER_SEGMENT finds (same name and class, or same
; group); an earlier segment without a group takes this one's. When both have groups and
; they differ, warning M_SEGMENT_IN_TWO_GROUPS (still linked). Ends with MAKE_STUB_SEGMENTS.
LINK_COMBINED_SEGMENTS:	push	bp
	mov	bp, sp
	push	si
	push	di
	xor	si, si
	jmp	@@3
@@1:	cmp	si, word ptr ds:[NEAR_COMDEF_SEGMENT]
	je	@@4
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	byte ptr es:[si+SD_ACBP], 0FFh
@@2:	add	si, size SEGMENT_ENTRY
@@3:	cmp	si, word ptr ds:[SEGDEF_TABLE_END]
	jae	@@6
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	dl, byte ptr es:[si+SD_ACBP]
	cmp	dl, 0FFh
	je	@@2
	mov	bx, word ptr es:[si+SD_MODULE]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>
	pop	bx
	mov	ax, word ptr es:[bx+MD_LINK_ORDER]
	cmp	ax, 1
	je	@@1
@@4:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	word ptr es:[si+SG_NEXT_COMBINED], 0FFFEh
	test	dl, 1Ch
	je	@@2
	test	dl, 2
	jne	@@2
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	ax, word ptr es:[si+SD_NAME]
	xor	bx, bx
	call	FIND_EARLIER_SEGMENT
	cmp	bx, si
	jae	@@2
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	ax, word ptr es:[si+SG_FRAME]
	cmp	ax, 0FFFFh
	je	@@5
	cmp	word ptr es:[bx+SG_FRAME], ax
	je	@@5
	cmp	word ptr es:[bx+SG_FRAME], -1
	jne	@@7
	mov	word ptr es:[bx+SG_FRAME], ax
@@5:	mov	ax, si
	xchg	word ptr es:[bx+SG_NEXT_COMBINED], ax
	mov	word ptr es:[si+SG_NEXT_COMBINED], ax
	jmp	@@2
@@6:	call	MAKE_STUB_SEGMENTS
	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret
@@7:	push	bx
	push	si
	push	di
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	push	word ptr es:[si+SD_NAME]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	push	word ptr es:[bx]
	mov	di, MESSAGE_NAME_2
	mov	si, ax
	call	TAKE_NAME
	push	ds
	mov	ax, MESSAGE_NAME_2
	push	ax
	push	cs
	mov	ax, offset MODULE_ENTRY_SIZES+12h
	push	ax
	OUTCALL	STRING_APPEND
	mov	di, MESSAGE_NAME_1
	pop	si
	call	TAKE_NAME
	push	ds
	mov	ax, MESSAGE_NAME_2
	push	ax
	push	ds
	mov	ax, MESSAGE_NAME_1
	push	ax
	OUTCALL	STRING_APPEND
	pop	si
	mov	di, MESSAGE_NAME_1
	call	TAKE_NAME
	push	ds
	mov	ax, MESSAGE_NAME_2
	push	ax
	push	ds
	mov	ax, MESSAGE_NAME_1
	push	ax
	mov	cx, 8
	push	cx
	mov	ax, M_SEGMENT_IN_TWO_GROUPS
	push	ax
	call	WARNING
	pop	di
	pop	si
	pop	bx
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	jmp	@@5
; CHECK_SEGMENT_SIZE: (a phase of PERFORM_LINK) walk the sorted segment list and form the combined
; segments: each segment's SG_LEADER is itself, or the first of a run of non-absolute, non-
; private segments with the same name; public parts are aligned and added to the run's end,
; a common part (combine 18h or 1Ch) leaves the largest SD_LENGTH in the leader. Records the
; first stack-kind segment (STACK_SEGMENT) and the run's end at the last one (STACK_END_LOW/
; HIGH); with /P keeps each leader's combined size in the pack size table (PACK_SIZE_TABLE_SEG). A run
; that grows past 64K (not with USE32_PROCESSING) is error M_SEGMENT_OVER_64K, LINK_ERROR_FLAGS 4.
CHECK_SEGMENT_SIZE:	push	bp
	mov	bp, sp
	sub	sp, 0Ch
	push	dx
	push	si
	push	di
	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1
	jne	@@1
	mov	di, PACK_SIZE_TABLE_END-2
	call	SET_UP_POOL
@@1:	xor	di, di
	mov	cx, di
	mov	bx, 0FFFFh
@@2:	cmp	di, word ptr ds:[SORT_LIST_END]
	jb	@@3
	jmp	@@20
@@3:	mov	word ptr [bp+CSS_SORT_INDEX], di
	LOADTAB	es, <SORT_LIST_SEG>
	mov	si, word ptr es:[di]
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	call	SEGMENT_CLASS_KIND
	mov	byte ptr [bp+CSS_KIND], al
	cmp	al, 0FFh
	jne	@@4
	cmp	word ptr ds:[STACK_SEGMENT], -1
	jne	@@4
	mov	word ptr ds:[STACK_SEGMENT], si
@@4:	mov	al, byte ptr es:[si+SD_ACBP]
	cmp	al, 0FFh
	jne	@@5
	jmp	@@18
@@5:	test	al, 0E0h
	je	@@6
	and	al, 1Ch
	je	@@6
	cmp	bx, word ptr es:[si+SD_NAME]
	je	@@9
	mov	bx, word ptr es:[si+SD_NAME]
	mov	cx, si
@@6:	mov	ax, word ptr es:[si+SD_LENGTH]
	mov	word ptr [bp+CSS_END_LOW], ax
	mov	al, byte ptr es:[si+SD_LENGTH_HI]
	mov	ah, 0
	mov	word ptr [bp+CSS_END_HIGH], ax
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	word ptr es:[si+SG_LEADER], si
	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1
	jne	@@8
	mov	di, 6
	push	di
	mov	di, PACK_SIZE_TABLE_END-2
	call	ALLOC_FROM_POOL
	jae	@@7
	call	FAIL_TABLE_LIMIT
@@7:	mov	word ptr es:[di], si
	mov	ax, word ptr [bp+CSS_END_HIGH]
	mov	word ptr es:[di+PK_SIZE_HI], ax
	mov	ax, word ptr [bp+CSS_END_LOW]
	mov	word ptr es:[di+PK_SIZE], ax
	mov	word ptr [bp+CSS_PACK_RECORD], di
@@8:	jmp	@@18
@@9:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	word ptr es:[si+SG_LEADER], cx
	cmp	al, 18h
	jb	@@11
	mov	di, cx
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	ax, word ptr es:[si+SD_LENGTH]
	cmp	ax, word ptr es:[di+SD_LENGTH]
	jbe	@@10
	xchg	word ptr es:[di+SD_LENGTH], ax
	xchg	word ptr es:[si+SD_LENGTH], ax
@@10:	jmp	@@18
@@11:	mov	dx, word ptr [bp+CSS_END_HIGH]
	mov	ax, word ptr [bp+CSS_END_LOW]
	push	cx
	push	bx
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	cl, byte ptr es:[si+SD_ACBP]
	and	cl, 0E0h
	cmp	cl, 40h
	jb	@@16
	je	@@14
	cmp	cl, 80h
	je	@@12
	ja	@@13
	mov	bx, 0Fh
	jmp	@@15
@@12:	mov	bx, 0FFh
	jmp	@@15
@@13:	mov	bx, 3
	jmp	@@15
@@14:	mov	bx, 1
@@15:	add	ax, bx
	adc	dx, 0
	and	bx, ax
	xor	ax, bx
@@16:	pop	bx
	add	ax, word ptr es:[si+SD_LENGTH]
	adc	dl, byte ptr es:[si+SD_LENGTH_HI]
	mov	word ptr [bp+CSS_END_LOW], ax
	mov	word ptr [bp+CSS_END_HIGH], dx
	pop	cx
	or	dx, dx
	je	@@17
	or	ax, ax
	je	@@17
ifdef	IDE
	jmp	short @@21
else
	cmp	byte ptr ds:[USE32_PROCESSING], 0
	je	@@21
endif
@@17:	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1
	jne	@@18
	mov	di, word ptr [bp+CSS_PACK_RECORD]
	LOADTAB	es, <PACK_SIZE_TABLE_SEG>
	mov	word ptr es:[di+PK_SIZE_HI], dx
	mov	word ptr es:[di+PK_SIZE], ax
@@18:	cmp	byte ptr [bp+CSS_KIND], 0FFh
	jne	@@19
	mov	ax, word ptr [bp+CSS_END_LOW]
	mov	word ptr ds:[STACK_END_LOW], ax
	mov	ax, word ptr [bp+CSS_END_HIGH]
	mov	word ptr ds:[STACK_END_HIGH], ax
@@19:	mov	di, word ptr [bp+CSS_SORT_INDEX]
	add	di, 2
	jmp	@@2
@@20:	pop	di
	pop	si
	pop	dx
	mov	sp, bp
	pop	bp
	ret
@@21:	cmp	word ptr ds:[SEGMENT_OVER_64K_REPORTED], -1
	jne	@@18
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	mov	si, word ptr es:[si+SD_NAME]
	mov	di, MESSAGE_NAME_1
	call	TAKE_NAME
	push	ds
	mov	bx, MESSAGE_NAME_1
	push	bx
	mov	cx, 4
	push	cx
	mov	ax, M_SEGMENT_OVER_64K
	push	ax
	call	ERROR
	or	byte ptr ds:[LINK_ERROR_FLAGS], 4
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	jmp	@@18
; SET_STACK_SEGMENT_SIZE: give the program's stack segment the .DEF file's STACKSIZE: walking the
; segment table from its end, the last segment of stack kind gets it, and the stack segments
; just before it get length 0 (the walk stops at the next other segment; entry 0 is never examined).
SET_STACK_SEGMENT_SIZE:	push	ax
	push	bx
	push	cx
	push	si
	call	READ_HEAP_STACK
	cmp	bx, 0
	je	@@5
	mov	si, word ptr ds:[SEGDEF_TABLE_END]
	or	si, si
	je	@@5
	mov	cx, 0FFFFh
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	jmp	@@4
@@1:	call	SEGMENT_CLASS_KIND
	cmp	al, 0FFh
	je	@@2
	cmp	cx, -1
	jne	@@5
	jmp	@@4
@@2:	cmp	cx, -1
	jne	@@3
	mov	cx, si
	mov	byte ptr es:[si+SD_LENGTH_HI], 0
	mov	word ptr es:[si+SD_LENGTH], bx
	jmp	@@4
@@3:	mov	byte ptr es:[si+SD_LENGTH_HI], 0
	mov	word ptr es:[si+SD_LENGTH], 0
@@4:	sub	si, size SEGMENT_ENTRY
	jne	@@1
@@5:	pop	si
	pop	cx
	pop	bx
	pop	ax
	ret
; NOTE_GROUP_END: add a GROUP_END_ENTRY (GROUP_END_TABLE_SEG) for the group of the segment entry at
; ES:DI (its SG_GROUP_NAME) with SI, the segment's offset in the sort list, unless the segment has no
; group or the group has an entry.
NOTE_GROUP_END:	push	cx
	push	bx
	mov	cx, word ptr es:[di+SG_FRAME]
	cmp	cx, -1
	je	@@4
	xor	bx, bx
@@1:	cmp	bx, word ptr ds:[GROUP_END_TABLE_END]
	jae	@@2
	LOADTAB	es, <GROUP_END_TABLE_SEG>
	cmp	word ptr es:[bx], cx
	je	@@4
	add	bx, 4
	jmp	@@1
@@2:	mov	di, 4
	push	di
	mov	di, GROUP_END_TABLE_END-2
	call	ALLOC_FROM_POOL
	jae	@@3
	call	FAIL_TABLE_LIMIT
@@3:	mov	word ptr es:[bx], cx
	mov	word ptr es:[bx+GX_LAST_SEGMENT], si
@@4:	pop	bx
	pop	cx
	ret
; GET_VALUE_OF_NAME: where the group [bp+FPV_NAME] ends: the offset in the sort list of its last segment
; (GROUP_END_TABLE_SEG). A name that is not there is internal error 3.
GET_VALUE_OF_NAME:	push	bp
	mov	bp, sp
	xor	di, di
@@1:	cmp	di, word ptr ds:[GROUP_END_TABLE_END]
	jae	@@2
	LOADTAB	es, <GROUP_END_TABLE_SEG>
	mov	ax, word ptr [bp+FPV_NAME]
	cmp	word ptr es:[di], ax
	je	@@3
	add	di, 4
	jmp	@@1
@@2:	mov	ax, 3
	call	LINKER_FAULT
@@3:	mov	ax, word ptr es:[di+GX_LAST_SEGMENT]
	mov	sp, bp
	pop	bp
	ret	2
; NOTE_GROUP_ENDS: NOTE_GROUP_END for every entry of the sort list, from the end, so that the last segment of a group counts.
NOTE_GROUP_ENDS:	mov	si, word ptr ds:[SORT_LIST_END]
	jmp	@@2
@@1:	LOADTAB	es, <SORT_LIST_SEG>
	mov	di, word ptr es:[si]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	call	NOTE_GROUP_END
@@2:	sub	si, 2
	jae	@@1
	ret
; ALLOC_GROUP_ENTRY: ES:DI = a new cleared 14h-byte frame entry (GROUP_TABLE_SEG)
; with GE_FIRST_SEGMENT = SI and GE_NUMBER = the next output segment number (NE_SEGMENT_COUNT
; is counted up).
ALLOC_GROUP_ENTRY:	push	ax
	push	cx
	mov	cx, 14h
	mov	di, cx
	push	di
	mov	di, GROUP_TABLE_END-2
	call	ALLOC_FROM_POOL
	jae	@@1
	call	FAIL_TABLE_LIMIT
@@1:	push	di
	mov	al, 0
	cld
	rep	stosb
	pop	di
	mov	word ptr es:[di+GE_FIRST_SEGMENT], si
	mov	ax, word ptr ds:[NE_SEGMENT_COUNT]
	inc	ax
	mov	word ptr ds:[NE_SEGMENT_COUNT], ax
	mov	word ptr es:[di+GE_NUMBER], ax
	pop	cx
	pop	ax
	ret
; FITS_PACKED_FRAME: for /P: can code segment SI join a packed frame of size AX? Finds SI's
; record in the pack size table (PACK_SIZE_TABLE_SEG; missing is internal error 4). Carry
; set when it cannot: its size is 64K or more (PK_SIZE_HI), or AX + PK_SIZE overflows or is
; above PACK_CODE_LIMIT (when nonzero); otherwise carry clear, AX = the new frame size.
FITS_PACKED_FRAME:	push	di
	xor	di, di
	LOADTAB	es, <PACK_SIZE_TABLE_SEG>
	jmp	@@2
@@1:	cmp	si, word ptr es:[di]
	je	@@4
	add	di, 6
@@2:	cmp	di, word ptr ds:[PACK_SIZE_TABLE_END]
	jb	@@1
	mov	ax, 4
	call	LINKER_FAULT
@@3:	jmp	@@5
@@4:	cmp	word ptr es:[di+PK_SIZE_HI], 0
	jne	@@3
	cmp	word ptr ds:[PACK_CODE_LIMIT], 0
	je	@@7
	add	ax, word ptr es:[di+PK_SIZE]
	jb	@@5
	cmp	ax, word ptr ds:[PACK_CODE_LIMIT]
	jbe	@@6
@@5:	stc
	jmp	@@8
@@6:	clc
	jmp	@@8
@@7:	add	ax, word ptr es:[di+PK_SIZE]
	jb	@@8
@@8:	pop	di
	ret
; ASSIGN_FRAMES: (a phase of PERFORM_LINK) walk the sorted segment list and put each non-absolute
; segment in a frame entry (ALLOC_GROUP_ENTRY, GROUP_TABLE_SEG) at an offset in it (SG_FRAME,
; SG_OFFSET), keeping each frame's strictest alignment, size, kind and relocation count (from
; SG_FIXUP_COUNT). The segments from a group's first to its last in the list (GROUP_END_TABLE_SEG,
; NOTE_GROUP_ENDS) share its frame, whose entry the group name's word +0 then holds; a segment
; of another group inside that range is put there too (warning M_GROUPS_OVERLAP, new exe or
; overlays only). Another segment joins the previous segment's frame when that one has the
; same name and class and is combinable, or with /P, when both are ungrouped code and
; FITS_PACKED_FRAME allows; otherwise a new frame (a new-exe output reuses an empty last
; frame). Parts of a common segment share the leader's offset. In an old exe a data, stack
; or ghost segment that leads its combined segment but is not first in its frame also gets a
; kind FEh frame holding its offset (see SPLIT_FRAME_BASES). Records EDATA_SEGMENT and
; END_SEGMENT (DOSSEG), FIRST_OVERLAY_FRAME (the first overlay frame) and, if still unset,
; STACK_SEGMENT. A frame over 64K once a group has been seen is error M_GROUP_OVER_64K, given
; once (LINK_ERROR_FLAGS 4). bug (seen by running): also when the frame is in no group; the message names the last group.
ASSIGN_FRAMES:	push	bp
	mov	bp, sp
	sub	sp, 1Ah
	push	si
	push	di
	call	NOTE_GROUP_ENDS
	mov	ax, 0FFFFh
	mov	word ptr [bp+CG_PACK_SEGMENT], ax
	mov	word ptr [bp+CG_GROUP_LAST], ax
	mov	word ptr [bp+CG_CURRENT_GROUP], ax
	mov	word ptr [bp+CG_LAST_FRAME], ax
	xor	si, si
	jmp	@@3
@@1:	jmp	@@39
@@2:	mov	si, word ptr [bp+CG_SORT_INDEX]
	add	si, 2
@@3:	cmp	si, word ptr ds:[SORT_LIST_END]
	jae	@@1
	mov	word ptr [bp+CG_SORT_INDEX], si
	LOADTAB	es, <SORT_LIST_SEG>
	mov	si, word ptr es:[si]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
ifndef	IDE
	cmp	byte ptr ds:[DOSSEG_ORDER], 1
	jne	@@5
	mov	cx, word ptr es:[si+SG_FRAME]
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]
	mov	dx, word ptr es:[si+SD_CLASS]
	cmp	word ptr ds:[EDATA_SEGMENT], -1
	jne	@@4
	cmp	cx, word ptr ds:[DGROUP_NAME]
	jne	@@4
	cmp	dx, word ptr ds:[BSS_NAME]
	jne	@@4
	mov	word ptr ds:[EDATA_SEGMENT], si
	jmp	@@5
@@4:	cmp	word ptr ds:[END_SEGMENT], -1
	jne	@@5
	cmp	cx, word ptr ds:[DGROUP_NAME]
	jne	@@5
	cmp	dx, word ptr ds:[STACK_NAME]
	jne	@@5
	mov	word ptr ds:[END_SEGMENT], si
endif
@@5:	LOADTAB	es, <SEGDEF_TABLE_SEG>
	call	SEGMENT_CLASS_KIND
	mov	byte ptr [bp+CG_KIND], al
	mov	dl, byte ptr es:[si+SD_ACBP]
	mov	byte ptr [bp+CG_ACBP], dl
	test	dl, 0E0h
	je	@@2
	mov	ax, word ptr es:[si+SD_LENGTH]
	mov	word ptr [bp+CG_LENGTH_LOW], ax
	mov	al, byte ptr es:[si+SD_LENGTH_HI]
	mov	ah, 0
	mov	word ptr [bp+CG_LENGTH_HIGH], ax
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	xor	ax, ax
	xchg	word ptr es:[si+SG_FIXUP_COUNT], ax
	mov	word ptr [bp+CG_RELOC_COUNT], ax
	mov	bx, word ptr es:[si+SG_LEADER]
	mov	di, 0FFFFh
	xchg	word ptr es:[si+SG_FRAME], di
	mov	word ptr [bp+CG_GROUP_NAME], di
	cmp	di, -1
	jne	@@6
	cmp	word ptr [bp+CG_GROUP_LAST], -1
	jne	@@8
	jmp	@@12
@@6:	cmp	word ptr [bp+CG_GROUP_LAST], -1
	jne	@@8
	push	di
	push	di
	call	GET_VALUE_OF_NAME
	pop	di
	mov	word ptr [bp+CG_GROUP_LAST], ax
	mov	word ptr [bp+CG_CURRENT_GROUP], di
	cmp	word ptr [bp+CG_SORT_INDEX], ax
	je	@@7
	jmp	@@16
@@7:	mov	word ptr [bp+CG_GROUP_LAST], 0FFFFh
	jmp	@@16
@@8:	mov	ax, word ptr [bp+CG_SORT_INDEX]
	cmp	ax, word ptr [bp+CG_GROUP_LAST]
	je	@@11
	mov	cx, word ptr [bp+CG_GROUP_NAME]
	cmp	cx, -1
	je	@@9
	cmp	cx, word ptr [bp+CG_CURRENT_GROUP]
	je	@@9
	mov	al, byte ptr ds:[NEW_EXE_OUTPUT]
	or	al, byte ptr ds:[OVERLAYS_PRESENT]
	je	@@9
	push	si
	mov	si, word ptr [bp+CG_CURRENT_GROUP]
	mov	di, MESSAGE_NAME_1
	call	TAKE_NAME
	mov	si, word ptr [bp+CG_GROUP_NAME]
	mov	di, MESSAGE_NAME_2
	call	TAKE_NAME
	push	ds
	mov	ax, MESSAGE_NAME_2
	push	ax
	push	ds
	mov	ax, MESSAGE_NAME_1
	push	ax
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	mov	cx, 8
	push	cx
	mov	ax, M_GROUPS_OVERLAP
	push	ax
	call	WARNING
	pop	si
@@9:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	ax, word ptr [bp+CG_CURRENT_GROUP]
	mov	word ptr es:[si+SG_FRAME], ax
@@10:	mov	di, word ptr [bp+CG_CURRENT_GROUP]
	push	di
	and	di, 7
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>
	pop	di
	mov	di, word ptr es:[di]
	jmp	@@23
@@11:	mov	word ptr [bp+CG_GROUP_LAST], 0FFFFh
	jmp	@@10
@@12:	test	dl, 1Ch
	jne	@@13
	jmp	@@18
@@13:	test	dl, 2
	je	@@14
	jmp	@@18
@@14:	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	ax, word ptr es:[si+SD_NAME]
	mov	bx, word ptr [bp+CG_SORT_INDEX]
	sub	bx, 2
	jl	@@16
	LOADTAB	es, <SORT_LIST_SEG>
	mov	bx, word ptr es:[bx]
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	cmp	ax, word ptr es:[bx+SD_NAME]
	jne	@@16
	mov	ax, word ptr es:[bx+SD_CLASS]
	cmp	ax, word ptr es:[si+SD_CLASS]
	jne	@@16
	mov	dh, byte ptr es:[bx+SD_ACBP]
	test	dh, 1Ch
	je	@@16
	test	dh, 2
	jne	@@16
@@15:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	di, word ptr es:[bx+SG_FRAME]
	jmp	@@23
@@16:	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1
	jne	@@18
	cmp	byte ptr [bp+CG_KIND], 1
	jne	@@18
	cmp	word ptr [bp+CG_GROUP_NAME], -1
	jne	@@18
	cmp	word ptr [bp+CG_PACK_SEGMENT], -1
	je	@@18
	push	word ptr [bp+CG_PACK_SEGMENT]
	push	si
	call	SAME_CODE_ATTRIBUTES
	jne	@@18
	mov	ax, word ptr [bp+CG_PACK_SIZE]
	call	FITS_PACKED_FRAME
	jb	@@18
	mov	bx, word ptr [bp+CG_PACK_SEGMENT]
	jmp	@@15
@@17:	mov	di, word ptr [bp+CG_LAST_FRAME]
	cmp	di, -1
	je	@@19
	LOADTAB	es, <GROUP_TABLE_SEG>
	cmp	word ptr es:[di+GE_SIZE], 0
	jne	@@19
	cmp	word ptr es:[di+GE_SIZE_HI], 0
	jne	@@19
	mov	word ptr es:[di+GE_FIRST_SEGMENT], si
	jmp	@@20
@@18:	and	dl, 0E0h
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	jne	@@17
@@19:	call	ALLOC_GROUP_ENTRY
	mov	word ptr [bp+CG_LAST_FRAME], di
@@20:	mov	byte ptr es:[di], dl
	mov	ax, word ptr [bp+CG_RELOC_COUNT]
	mov	word ptr es:[di+GE_RELOC_COUNT], ax
	mov	ax, word ptr [bp+CG_LENGTH_LOW]
	mov	cx, word ptr [bp+CG_LENGTH_HIGH]
	mov	word ptr es:[di+GE_SIZE], ax
	mov	word ptr es:[di+GE_SIZE_HI], cx
	mov	al, byte ptr [bp+CG_KIND]
	mov	byte ptr es:[di+GE_KIND], al
	cmp	al, 3
	jl	@@21
	cmp	word ptr ds:[FIRST_OVERLAY_FRAME], -1
	jne	@@21
	mov	word ptr ds:[FIRST_OVERLAY_FRAME], di
@@21:	mov	bx, word ptr [bp+CG_GROUP_NAME]
	mov	word ptr es:[di+GE_GROUP_NAME], bx
	cmp	bx, -1
	je	@@22
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	word ptr es:[bx], di
@@22:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	word ptr es:[si+SG_FRAME], di
	jmp	@@37
@@23:	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	ax, word ptr es:[di+GE_FIRST_SEGMENT]
	mov	word ptr [bp+CG_FRAME_FIRST], ax
	mov	dh, dl
	and	dx, 1CE0h
	cmp	dl, byte ptr es:[di]
	jbe	@@24
	mov	byte ptr es:[di], dl
@@24:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	jne	@@25
	cmp	byte ptr [bp+CG_KIND], 1
	jne	@@25
	mov	byte ptr es:[di+GE_KIND], 1
@@25:	cmp	byte ptr [bp+CG_KIND], 0FFh
	jne	@@27
	cmp	word ptr ds:[STACK_SEGMENT], -1
	jne	@@26
	mov	word ptr ds:[STACK_SEGMENT], bx
@@26:	mov	byte ptr es:[di+GE_KIND], 0FFh
@@27:	mov	ax, word ptr [bp+CG_RELOC_COUNT]
	add	word ptr es:[di+GE_RELOC_COUNT], ax
	mov	ax, word ptr es:[di+GE_SIZE]
	mov	cx, word ptr es:[di+GE_SIZE_HI]
	cmp	bx, si
	je	@@28
	cmp	dh, 14h
	je	@@28
	cmp	dh, 8
	jne	@@29
@@28:	push	bx
	cmp	dl, 40h
	jb	@@34
	je	@@32
	cmp	dl, 80h
	je	@@30
	ja	@@31
	mov	bx, 0Fh
	jmp	@@33
@@29:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	push	word ptr es:[bx+SG_OFFSET]
	push	word ptr es:[bx+SG_OFFSET_HI]
	cmp	dh, 18h
	jb	@@35
	jmp	@@36
@@30:	mov	bx, 0FFh
	jmp	@@33
@@31:	mov	bx, 3
	jmp	@@33
@@32:	mov	bx, 1
@@33:	add	ax, bx
	adc	cx, 0
	and	bx, ax
	xor	ax, bx
@@34:	pop	bx
	push	ax
	push	cx
@@35:	add	ax, word ptr [bp+CG_LENGTH_LOW]
	adc	cx, word ptr [bp+CG_LENGTH_HIGH]
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0
	jne	@@36
endif
	or	cx, cx
	je	@@36
	or	ax, ax
	jne	@@40
@@36:	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	word ptr es:[di+GE_SIZE], ax
	mov	word ptr es:[di+GE_SIZE_HI], cx
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	pop	cx
	mov	byte ptr es:[si+SG_OFFSET_HI], cl
	pop	word ptr es:[si+SG_OFFSET]
	mov	word ptr es:[si+SG_FRAME], di
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	jne	@@37
	cmp	si, word ptr [bp+CG_FRAME_FIRST]
	je	@@37
	cmp	si, word ptr es:[si+SG_LEADER]
	jne	@@37
	cmp	byte ptr [bp+CG_KIND], 1
	jge	@@37
	mov	ax, word ptr es:[si+SG_OFFSET]
	call	ALLOC_GROUP_ENTRY
	mov	byte ptr es:[di], 20h
	mov	word ptr es:[di+GE_RELOC_COUNT], 0
	mov	word ptr es:[di+GE_FRAME_OFFSET], ax
	mov	byte ptr es:[di+GE_KIND], 0FEh
@@37:	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1
	jne	@@38
	mov	word ptr [bp+CG_PACK_SEGMENT], 0FFFFh
	cmp	byte ptr [bp+CG_KIND], 1
	jne	@@38
	mov	word ptr [bp+CG_PACK_SEGMENT], si
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	ax, word ptr es:[di+GE_SIZE]
	mov	word ptr [bp+CG_PACK_SIZE], ax
@@38:	jmp	@@2
@@39:	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret
@@40:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	cmp	word ptr [bp+CG_CURRENT_GROUP], -1
	jne	@@41
	cmp	word ptr es:[si], -1
	jne	@@41
	jmp	@@36
@@41:	cmp	word ptr ds:[GROUP_OVER_64K_REPORTED], -1
	je	@@42
	jmp	@@36
@@42:	mov	word ptr ds:[GROUP_OVER_64K_REPORTED], 1
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	mov	si, word ptr [bp+CG_CURRENT_GROUP]
	cmp	si, -1
	jne	@@43
	mov	si, word ptr es:[si+SG_FRAME]
@@43:	mov	di, MESSAGE_NAME_1
	call	TAKE_NAME
	push	ds
	mov	bx, MESSAGE_NAME_1
	push	bx
	mov	cx, 4
	push	cx
	mov	ax, M_GROUP_OVER_64K
	push	ax
	call	ERROR
	or	byte ptr ds:[LINK_ERROR_FLAGS], 4
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	jmp	@@36
; LAYOUT_FRAMES: (a phase of PERFORM_LINK) give each frame in the group table its address: a running
; address rounded up to the frame's GE_ALIGN (to SEGMENT_ALIGN_MASK for new-exe and overlay
; frames) goes into GE_PARAGRAPH/_HI and GE_FRAME_OFFSET (low four bits), then the frame's
; size is added; new-exe and overlay frames also count room for their relocations
; (ADD_SCALED; old-exe overlays at least 3; GE_RELOC_COUNT cleared); in an old exe kind
; FEh/FDh frames are skipped (no address, no space). Places the FBOV header
; (FBOV_HEADER_PARAGRAPH) before the first overlay frame, or at the end when
; WANT_SEGMENT_TABLE asks. For the stack frame: STACK_SEGMENT_FOUND; EXE_INITIAL_SS/SP = its
; paragraph and size, or in an old exe with STACK_SEGMENT that segment's paragraph and
; STACK_END_LOW; and, but for a DLL, INITIAL_SS/SP (GE_NUMBER, size). A stack in a COM file
; is fatal M_COM_STACK_SEGMENT; a stack over 64K is error M_BAD_STACK_OFFSET. Ends with
; IMAGE_SIZE and the header size (EXE_HEADER_PARAS, HEADER_PARAGRAPHS; 0 for COM) from
; EXE_RELOC_COUNT, which is cleared; a .com-named COM image over 64K is fatal M_COM_OVER_64K.
LAYOUT_FRAMES:	push	bp
	mov	bp, sp
	sub	sp, 6
	sub	cx, cx
	mov	byte ptr [bp+CST_HAVE_STACK], cl
	mov	word ptr ds:[INITIAL_SP], cx
	mov	word ptr ds:[INITIAL_SS], cx
	mov	word ptr ds:[EXE_INITIAL_SS], cx
	mov	word ptr ds:[EXE_INITIAL_SP], cx
	sub	cx, cx
	sub	dx, dx
	sub	si, si
	mov	di, si
	jmp	PLACE_FRAME
; PLACE_FBOV_HEADER: round the image size DX:CX up to a paragraph, keep it as the place of the FBOV header, and make
; room for that.
PLACE_FBOV_HEADER:	mov	ax, 0Fh
	add	cx, ax
	adc	dl, dh
	and	cl, 0F0h
	and	ax, dx
	or	ax, cx
	ror	ax, 1
	ror	ax, 1
	ror	ax, 1
	ror	ax, 1
	mov	word ptr ds:[FBOV_HEADER_PARAGRAPH], ax
	add	cx, 10h
	adc	dl, dh
	ret
; FRAMES_DONE: the last frame is placed: the header goes behind it when there are no overlays but a segment table.
FRAMES_DONE:	cmp	word ptr ds:[WANT_SEGMENT_TABLE], 1
	jne	@@1
	cmp	word ptr ds:[FBOV_HEADER_PARAGRAPH], -1
	jne	@@1
	call	PLACE_FBOV_HEADER
@@1:	jmp	IMAGE_SIZE_KNOWN
; NEXT_FRAME: the next entry of the frame table.
NEXT_FRAME:	add	si, 14h
; PLACE_FRAME: place frame SI behind the image so far.
PLACE_FRAME:	cmp	si, word ptr ds:[GROUP_TABLE_END]
	jae	FRAMES_DONE
	cmp	si, word ptr ds:[FIRST_OVERLAY_FRAME]
	jne	@@1
	call	PLACE_FBOV_HEADER
@@1:	LOADTAB	es, <GROUP_TABLE_SEG>
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	jne	@@2
	mov	al, byte ptr es:[si+GE_KIND]
	cmp	al, 0FEh
	je	NEXT_FRAME
	cmp	al, 0FDh
	je	NEXT_FRAME
	cmp	al, 3
	jge	@@2
	jmp	@@5
@@2:	mov	bx, word ptr ds:[SEGMENT_ALIGN_MASK]
	add	cx, bx
	adc	dx, 0
	and	bx, cx
	xor	cx, bx
	mov	ax, word ptr es:[si+GE_SIZE]
	mov	word ptr [bp+CST_FRAME_SIZE], ax
	mov	bx, word ptr es:[si+GE_RELOC_COUNT]
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	jne	@@3
	cmp	bx, 3
	jae	@@3
	mov	bx, 3
@@3:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@4
	cmp	bx, 0
	je	@@11
@@4:	xchg	dx, bx
	call	ADD_SCALED
	xchg	bx, dx
	mov	word ptr es:[si+GE_RELOC_COUNT], 0
	jmp	@@11
@@5:	cmp	byte ptr es:[si], 40h
	jb	@@10
	je	@@8
	cmp	byte ptr es:[si], 80h
	je	@@6
	ja	@@7
	mov	bx, 0Fh
	jmp	@@9
@@6:	mov	bx, 0FFh
	jmp	@@9
@@7:	mov	bx, 3
	jmp	@@9
@@8:	mov	bx, 1
@@9:	add	cx, bx
	adc	dx, 0
	and	bx, cx
	xor	cx, bx
@@10:	mov	ax, word ptr es:[si+GE_SIZE]
	mov	word ptr [bp+CST_FRAME_SIZE], ax
	mov	bx, word ptr es:[si+GE_SIZE_HI]
@@11:	push	dx
	push	cx
	push	bx
	push	ax
	mov	ax, 0Fh
	and	ax, cx
	mov	word ptr es:[si+GE_FRAME_OFFSET], ax
	xor	ax, cx
	mov	cx, 4
@@12:	shr	dx, 1
	rcr	ax, 1
	loop	@@12
	mov	word ptr es:[si+GE_PARAGRAPH], ax
	mov	byte ptr es:[si+GE_PARAGRAPH_HI], dl
	cmp	byte ptr es:[si+GE_KIND], 0FFh
	jne	@@16
	mov	byte ptr ds:[STACK_SEGMENT_FOUND], 1
	mov	word ptr ds:[EXE_INITIAL_SS], ax
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3
	je	@@13
	mov	bx, word ptr es:[si+GE_NUMBER]
	mov	word ptr ds:[INITIAL_SS], bx
	mov	ax, word ptr [bp+CST_FRAME_SIZE]
	mov	word ptr ds:[INITIAL_SP], ax
@@13:	pop	ax
	pop	bx
	pop	cx
	pop	dx
	push	ax
	push	bx
	push	cx
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	je	@@14
	mov	bx, word ptr ds:[STACK_SEGMENT]
	cmp	bx, -1
	je	@@14
	mov	byte ptr [bp+CST_HAVE_STACK], 1
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	ax, word ptr es:[bx+SG_OFFSET]
	mov	cl, 4
	shr	ax, cl
	add	word ptr ds:[EXE_INITIAL_SS], ax
	mov	ax, word ptr ds:[STACK_END_LOW]
@@14:	pop	cx
	pop	bx
	mov	word ptr ds:[EXE_INITIAL_SP], ax
	pop	ax
ifndef	IDE
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1
	je	COM_HAS_STACK
endif
	cmp	byte ptr [bp+CST_HAVE_STACK], 1
	je	@@15
	LOADTAB	es, <GROUP_TABLE_SEG>
	cmp	word ptr es:[si+GE_SIZE_HI], 0
	je	ADVANCE_IMAGE_SIZE
	jmp	BAD_STACK_OFFSET
@@15:	cmp	word ptr ds:[STACK_END_HIGH], 0
	jne	BAD_STACK_OFFSET
	jmp	ADVANCE_IMAGE_SIZE
@@16:	pop	ax
	pop	bx
	pop	cx
	pop	dx
; ADVANCE_IMAGE_SIZE: the image grows by BX:AX.
ADVANCE_IMAGE_SIZE:	add	cx, ax
	adc	dx, bx
	jmp	NEXT_FRAME
; IMAGE_SIZE_KNOWN: keep the image's size; the header of a DOS program has room for its relocations in units of 200h
; bytes.
IMAGE_SIZE_KNOWN:	mov	word ptr ds:[IMAGE_SIZE+2], dx
	mov	word ptr ds:[IMAGE_SIZE], cx
ifndef	IDE
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1
	je	COM_HEADER_SIZE
endif
	mov	word ptr ds:[RELOC_FILE_POS], 3Eh
	mov	word ptr ds:[RELOC_FILE_POS+2], 0
	mov	ax, word ptr ds:[EXE_RELOC_COUNT]
	add	ax, 8Fh
	and	al, 80h
	shr	ax, 1
	shr	ax, 1
; STORE_HEADER_SIZE: AX paragraphs of header.
STORE_HEADER_SIZE:	mov	word ptr ds:[EXE_HEADER_PARAS], ax
	mov	word ptr ds:[HEADER_PARAGRAPHS], ax
	mov	word ptr ds:[EXE_RELOC_TABLE_OFFSET], 3Eh
	mov	word ptr ds:[EXE_HEADER_CHECKSUM], 0
	mov	word ptr ds:[EXE_RELOC_COUNT], 0
	mov	sp, bp
	pop	bp
	ret
ifndef	IDE
; COM_HAS_STACK: a COM file cannot have a stack segment.
COM_HAS_STACK:	xor	ax, ax
	push	ax
	mov	ax, M_COM_STACK_SEGMENT
	push	ax
	call	FATAL
endif
; BAD_STACK_OFFSET: the program's stack would start at a bad offset: report it and go on.
BAD_STACK_OFFSET:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	xor	cx, cx
	push	cx
	mov	ax, M_BAD_STACK_OFFSET
	push	ax
	call	ERROR
	or	byte ptr ds:[LINK_ERROR_FLAGS], 2
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	jmp	ADVANCE_IMAGE_SIZE
ifndef	IDE
; COM_HEADER_SIZE: a COM file has no header, and at most 64K.
COM_HEADER_SIZE:	push	cx
	call	IS_COM_OUTPUT
	pop	cx
	mov	ax, 0
	jne	@@1
	or	dx, dx
	jne	@@2
@@1:	jmp	STORE_HEADER_SIZE
@@2:	xor	ax, ax
	push	ax
	mov	ax, M_COM_OVER_64K
	push	ax
	call	FATAL
endif
; ADD_FRAME_BASES: (a phase of PERFORM_LINK) for each live, non-absolute segment (SD_ACBP not FFh,
; align bits E0h not 0), add its frame's GE_FRAME_OFFSET (the base address AND 0Fh) to its
; SG_OFFSET (carry into SG_OFFSET_HI), so the offset counts from the frame's GE_PARAGRAPH.
ADD_FRAME_BASES:	push	ax
	push	bx
	push	dx
	push	si
	push	di
	sub	si, si
	jmp	@@3
@@1:	LOADTAB	es, <SEGDEF_TABLE_SEG>
	cmp	byte ptr es:[si+SD_ACBP], 0FFh
	je	@@2
	test	byte ptr es:[si+SD_ACBP], 0E0h
	je	@@2
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	di, word ptr es:[si+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	ax, word ptr es:[di+GE_FRAME_OFFSET]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	add	word ptr es:[si+SG_OFFSET], ax
ifndef	IDE
	adc	byte ptr es:[si+SG_OFFSET_HI], 0
endif
@@2:	add	si, size SEGMENT_ENTRY
@@3:	cmp	si, word ptr ds:[SEGDEF_TABLE_END]
	jb	@@1
	pop	di
	pop	si
	pop	dx
	pop	bx
	pop	ax
	ret
; RELOCATE_PUBLICS: (a phase of PERFORM_LINK) add each public's segment offset to its value, except
; communals and undefined externals (flags 18h) and absolute publics (flag 2, SYF_ABSOLUTE).
RELOCATE_PUBLICS:	push	ax
	push	bx
	push	dx
	push	si
	push	di
	sub	si, si
	push	si
	mov	bx, SYMBOL_POOLS
@@1:	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	jmp	@@4
@@2:	mov	al, byte ptr es:[si+SY_FLAGS]
	test	al, 18h
	jne	@@3
	test	al, 2
	jne	@@3
	mov	di, word ptr es:[si]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	ax, word ptr es:[di+SG_OFFSET]
ifndef	IDE
	mov	dl, byte ptr es:[di+SG_OFFSET_HI]
	mov	dh, 0
endif
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	add	word ptr es:[si+SY_OFFSET], ax
ifndef	IDE
	adc	word ptr es:[si+SY_OFFSET+2], dx
endif
@@3:	add	si, word ptr ds:[SYMBOL_ENTRY_SIZE]
@@4:	cmp	si, word ptr [bx+PL_FREE]
	jb	@@2
	cmp	bx, SYMBOL_POOLS+2*POOL_STEP
	ja	@@5
	add	bx, 8
	pop	si
	inc	si
	push	si
	jmp	@@1
@@5:	pop	si
	pop	di
	pop	si
	pop	dx
	pop	bx
	pop	ax
	ret
; SPLIT_FRAME_BASES: (a phase of PERFORM_LINK, old exe only) for each frame entry of kind FEh, split
; the segment offset held in GE_FRAME_OFFSET: the low four bits stay there, and the
; paragraph part plus the GE_PARAGRAPH of the last frame before it that is not FEh (the
; segment's real frame) becomes its GE_PARAGRAPH; GE_SIZE = FFFFh.
SPLIT_FRAME_BASES:	push	bp
	mov	bp, sp
	sub	si, si
	jmp	@@3
@@1:	mov	dx, word ptr es:[si+GE_PARAGRAPH]
@@2:	add	si, 14h
@@3:	cmp	si, word ptr ds:[GROUP_TABLE_END]
	jae	@@4
	LOADTAB	es, <GROUP_TABLE_SEG>
	cmp	byte ptr es:[si+GE_KIND], 0FEh
	jne	@@1
	mov	ax, word ptr es:[si+GE_FRAME_OFFSET]
	mov	cx, 0Fh
	and	cx, ax
	xor	ax, cx
	mov	word ptr es:[si+GE_FRAME_OFFSET], cx
	mov	cl, 4
	ror	ax, cl
	add	ax, dx
	mov	word ptr es:[si+GE_PARAGRAPH], ax
	mov	word ptr es:[si+GE_SIZE], 0FFFFh
	jmp	@@2
@@4:	mov	sp, bp
	pop	bp
	ret
; FINISH_DEBUG_HEADER: AX = header paragraphs. Finds the end of the image in the file (AX*16 +
; IMAGE_SIZE, rounded up to a paragraph; for a new exe without debug information the end of
; the paged image, IMAGE_LAST_PAGE/IMAGE_LAST_PAGE_BYTES) and sets the EXE size from it
; (STORE_IMAGE_SIZE). Fills the debug header (DEBUG_HEADER_REC: 52FBh, DH_VERSION 300h or 209h with /z2,
; CASE_SENSITIVE, DH_IMAGE_SIZE = that end plus the FBOV overlay data and its 10h header) and,
; when debug information is wanted, writes it (30h bytes + DEBUG_EXTENSION_SIZE) at file
; position DH_IMAGE_SIZE (an old exe without it gets an empty write there); a new exe with
; debug information also gets 'NB02' signature records before it and at the paged end.
; Returns DX = 0 (EXE_MIN_ALLOC for WRITE_EXE_HEADER). Callers: WRITE_EXE_HEADER, WRITE_NE_HEADER.
FINISH_DEBUG_HEADER:	push	bp
	mov	bp, sp
	sub	sp, 4
	mov	dx, 10h
	mul	dx
	add	ax, word ptr ds:[IMAGE_SIZE]
	adc	dx, word ptr ds:[IMAGE_SIZE+2]
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0
	je	@@1
	add	ax, 0Fh
	adc	dx, 0
	and	ax, 0FFF0h
@@1:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	jne	@@2
	call	STORE_IMAGE_SIZE
@@2:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@3
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0
	je	@@3
	push	dx
	push	ax
	mov	di, NB02_SIGNATURE
	push	di
	push	ds
	pop	es
	mov	ax, 424Eh
	stosw
	mov	ax, 3230h
	stosw
	mov	cx, 0Ch
	shr	cx, 1
	mov	ax, 0FFFFh
	rep	stosw
	pop	si
	pop	ax
	pop	dx
	mov	cx, 10h
	call	STORE_IMAGE
@@3:	mov	word ptr [bp+EPA_END_LOW], ax
	mov	word ptr [bp+EPA_END_HIGH], dx
	mov	si, DEBUG_NAMES_POOL_SIZE-4
	mov	word ptr [si], 52FBh
	mov	ax, 310h
	cmp	byte ptr ds:[OPTION_Z2], 1
	jne	@@4
	mov	ax, 209h
@@4:	mov	word ptr [si+DH_VERSION], ax
	mov	al, byte ptr ds:[CASE_SENSITIVE]
	mov	byte ptr [si+DH_CASE_SENSITIVE], al
	mov	ax, word ptr [bp+EPA_END_LOW]
	mov	dx, word ptr [bp+EPA_END_HIGH]
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	je	@@5
	cmp	word ptr ds:[FBOV_HEADER_PARAGRAPH], -1
	je	@@5
	add	ax, word ptr ds:[FBOV_DATA_SIZE]
	adc	dx, word ptr ds:[FBOV_DATA_SIZE+2]
	add	ax, 10h
	adc	dx, 0
@@5:	mov	word ptr [si+DH_IMAGE_SIZE], ax
	mov	word ptr [si+DH_IMAGE_SIZE+2], dx
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0
	jne	@@6
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	jne	@@8
	xor	cx, cx
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0
	je	@@7
@@6:	mov	cx, 30h
	add	cx, word ptr ds:[DEBUG_EXTENSION_SIZE]
@@7:	call	STORE_IMAGE
@@8:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@9
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0
	je	@@9
	mov	di, NB02_TRAILER
	push	di
	push	ds
	pop	es
	mov	ax, 424Eh
	stosw
	mov	ax, 3230h
	stosw
	mov	ax, IMAGE_PAGE_SIZE/2
	mul	word ptr ds:[IMAGE_LAST_PAGE]
	add	ax, word ptr ds:[IMAGE_LAST_PAGE_BYTES]
	adc	dx, 0
	push	dx
	push	ax
	sub	ax, word ptr [bp+EPA_END_LOW]
	sbb	dx, word ptr [bp+EPA_END_HIGH]
	add	ax, 10h
	adc	dx, 0
	add	ax, 8
	adc	dx, 0
	stosw
	mov	ax, dx
	stosw
	pop	ax
	pop	dx
	pop	si
	mov	cx, 8
	call	STORE_IMAGE
@@9:	xor	dx, dx
	mov	sp, bp
	pop	bp
	ret
; WARN_STACK_MISSING: an EXE without a stack segment.
WARN_STACK_MISSING:	xor	ax, ax
	push	ax
	mov	ax, M_NO_STACK
	push	ax
	call	WARNING
	ret
; WRITE_EXE_HEADER: (old-exe output, from PERFORM_LINK) finish and write the EXE header: the last page
; from EXE_HEADER_PARAS when the image is not paged; with overlays IMAGE_SIZE from
; FBOV_HEADER_PARAGRAPH; with overlays or debug information the file end and debug header
; come from FINISH_DEBUG_HEADER (EXE_MIN_ALLOC 0), otherwise EXE_MIN_ALLOC = the paragraphs of
; IMAGE_SIZE past the written image. Sets EXE_MAX_ALLOC FFFFh, overlay number 0, the TLINK
; marker and signature, 'MZ', CS:IP 0:0 when no start was given (EXE_INITIAL_CS FFFFh), and
; writes the 3Eh-byte header at file offset 0. Then puts "Program entry point at CS:IP" in the
; output buffer and WARN_STACK_MISSING unless STACK_SEGMENT_FOUND or NO_STACK_WARNING_OFF.
WRITE_EXE_HEADER:	mov	ax, word ptr ds:[IMAGE_LAST_PAGE]
	inc	ax
	jne	@@1
	mov	ax, 10h
	mul	word ptr ds:[EXE_HEADER_PARAS]
	push	ax
	and	ax, IMAGE_PAGE_SIZE-1
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], ax
	pop	ax
	mov	cl, IMAGE_PAGE_SHIFT
	shr	ax, cl
	shl	ax, 1
	mov	word ptr ds:[IMAGE_LAST_PAGE], ax
@@1:	mov	ax, word ptr ds:[FBOV_HEADER_PARAGRAPH]
	cmp	ax, 0FFFFh
	je	@@2
	mov	dx, 10h
	mul	dx
	mov	word ptr ds:[IMAGE_SIZE], ax
	mov	word ptr ds:[IMAGE_SIZE+2], dx
	jmp	@@3
@@2:	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0
	je	@@4
@@3:	mov	ax, word ptr ds:[EXE_HEADER_PARAS]
	call	FINISH_DEBUG_HEADER
	jmp	@@5
@@4:	mov	ax, IMAGE_PAGE_SIZE/2
	mul	word ptr ds:[IMAGE_LAST_PAGE]
	add	ax, word ptr ds:[IMAGE_LAST_PAGE_BYTES]
	adc	dx, 0
	call	STORE_IMAGE_SIZE
	mov	bx, word ptr ds:[EXE_HEADER_PARAS]
	mov	cl, 4
	shl	bx, cl
	sub	ax, bx
	sbb	dx, 0
	mov	bx, word ptr ds:[EXE_HEADER_PARAS]
	mov	cl, 0Ch
	shr	bx, cl
	sub	dx, bx
	mov	cx, word ptr ds:[IMAGE_SIZE+2]
	mov	bx, word ptr ds:[IMAGE_SIZE]
	add	bx, 0Fh
	adc	cx, 0
	sub	bx, ax
	sbb	cx, dx
	shr	cx, 1
	rcr	bx, 1
	shr	cx, 1
	rcr	bx, 1
	shr	cx, 1
	rcr	bx, 1
	shr	cx, 1
	rcr	bx, 1
	mov	dx, bx
@@5:	mov	word ptr ds:[EXE_MIN_ALLOC], dx
	mov	word ptr ds:[EXE_MAX_ALLOC], 0FFFFh
	mov	word ptr ds:[EXE_OVERLAY_NUMBER], 0
	mov	word ptr ds:[EXE_TLINK_MARKER], 1
	cmp	word ptr ds:[EXE_INITIAL_CS], -1
	jne	@@6
	mov	word ptr ds:[EXE_INITIAL_CS], 0
	mov	word ptr ds:[EXE_INITIAL_IP], 0
@@6:	mov	word ptr ds:[EXE_HEADER], 5A4Dh
	mov	word ptr ds:[EXE_TLINK_SIGNATURE], 50FBh
	mov	word ptr ds:[EXE_TLINK_SIGNATURE+2], 726Ah
	sub	ax, ax
	cwd
	mov	cx, 3Eh
	mov	si, EXE_HEADER
	call	STORE_IMAGE
	mov	di, word ptr ds:[OUTPUT_POINTER]
	call	PUT_INLINE
	db	17h, 'Program entry point at '
	mov	ax, word ptr ds:[EXE_INITIAL_CS]
	call	WRITE_HEXWORD
	mov	al, 3Ah
	call	EMIT_CHAR
	mov	ax, word ptr ds:[EXE_INITIAL_IP]
	call	WRITE_HEXWORD
	call	END_LINE
	mov	word ptr ds:[OUTPUT_POINTER], di
	cmp	byte ptr ds:[STACK_SEGMENT_FOUND], 1
	je	@@7
	cmp	byte ptr ds:[NO_STACK_WARNING_OFF], 1
	je	@@7
	call	WARN_STACK_MISSING
@@7:	ret
; PREPARE_OVERLAY_TABLES: before LAYOUT_FRAMES places the frames, size the _EXEINFO_ segment
; (EXEINFO_SEGMENT; nothing if it is absent or its SD_ACBP is FFh) for the overlay manager's publics
; (OVERLAY_PUBLICS_FOUND), counting on from its own SD_LENGTH. With __SEGTABLE__/__SEGTABEND__:
; WANT_SEGMENT_TABLE, 8 bytes and one EXE relocation (GE_RELOC_COUNT, MD_RELOC_COUNT, EXE_RELOC_COUNT)
; for each resident frame (NE_SEGMENT_COUNT, or GE_NUMBER-1 of FIRST_OVERLAY_FRAME); __SEGTABEND__
; gets the offset after them. Then 12 bytes for the file name (__EXENAME__, WANT_PROGRAM_NAME) and 4
; for the date (__EXEDATE__), always reserved. Sets SD_LENGTH and raises the frame's GE_SIZE to match.
PREPARE_OVERLAY_TABLES:	mov	word ptr ds:[WANT_SEGMENT_TABLE], 0
	mov	word ptr ds:[WANT_PROGRAM_NAME], 0
	mov	bx, word ptr ds:[EXEINFO_SEGMENT]
	cmp	bx, -1
	jne	@@1
	jmp	@@7
@@1:	LOADTAB	es, <SEGDEF_TABLE_SEG>
	cmp	byte ptr es:[bx+SD_ACBP], 0FFh
	jne	@@2
	jmp	@@7
@@2:	mov	si, word ptr es:[bx+SD_MODULE]
	mov	dx, word ptr es:[bx+SD_LENGTH]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	bx, word ptr es:[bx+SG_FRAME]
	push	dx
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 3
	je	@@4
	mov	word ptr ds:[WANT_SEGMENT_TABLE], 1
	mov	ax, word ptr ds:[NE_SEGMENT_COUNT]
	push	bx
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	bx, word ptr ds:[FIRST_OVERLAY_FRAME]
	cmp	bx, -1
	je	@@3
	mov	ax, word ptr es:[bx+GE_NUMBER]
	dec	ax
@@3:	pop	bx
	add	word ptr es:[bx+GE_RELOC_COUNT], ax
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	add	word ptr es:[si+MD_RELOC_COUNT], ax
	add	word ptr ds:[EXE_RELOC_COUNT], ax
	shl	ax, 1
	shl	ax, 1
	shl	ax, 1
	add	dx, ax
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 2
	je	@@4
	mov	di, word ptr ds:[SEGTABEND_SYMBOL]
	call	SET_SYMBOL_OFFSET
@@4:	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 4
	je	@@5
	mov	word ptr ds:[WANT_PROGRAM_NAME], 1
	mov	di, word ptr ds:[EXENAME_SYMBOL]
	call	SET_SYMBOL_OFFSET
@@5:	add	dx, 0Ch
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 8
	je	@@6
	mov	di, word ptr ds:[EXEDATE_SYMBOL]
	call	SET_SYMBOL_OFFSET
@@6:	add	dx, 4
	LOADTAB	es, <GROUP_TABLE_SEG>
	pop	ax
	sub	ax, dx
	sub	word ptr es:[bx+GE_SIZE], ax
	mov	bx, word ptr ds:[EXEINFO_SEGMENT]
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	word ptr es:[bx+SD_LENGTH], dx
@@7:	ret
; SET_SYMBOL_OFFSET: give symbol DI the offset DX.
SET_SYMBOL_OFFSET:	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	mov	word ptr es:[di+SY_OFFSET], dx
	ret
; CHECK_OVERLAY_MANAGER: find __OVRTRAP__ and keep its address in OVRTRAP_FRAME:OVRTRAP_OFFSET
; (for WRITE_OVERLAY_TRAP), CF clear. When it is missing or undefined (SYF_EXTERNAL): both FFFFh,
; CF set, and "Overlays generated and no overlay manager included" if there are overlays.
CHECK_OVERLAY_MANAGER:	mov	si, offset S_OVRTRAP
	mov	ah, 0
	mov	word ptr ds:[HASH_NAME_SEGMENT], BUILTIN_TEXT
	call	LOOK_UP_SYMBOL
	mov	ds, word ptr TABLES_SEGMENT
	jb	@@1
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>
	pop	bx
	test	byte ptr es:[bx+SY_FLAGS], SYF_EXTERNAL
	je	@@3
@@1:	mov	word ptr ds:[OVRTRAP_FRAME], 0FFFFh
	mov	word ptr ds:[OVRTRAP_OFFSET], 0FFFFh
	cmp	word ptr ds:[FIRST_OVERLAY_FRAME], -1
	je	@@2
	xor	cx, cx
	push	cx
	mov	ax, M_NO_OVERLAY_MANAGER
	push	ax
	call	WARNING
@@2:	stc
	ret
@@3:	mov	ax, word ptr es:[bx+SY_OFFSET]
	mov	word ptr ds:[OVRTRAP_OFFSET], ax
	mov	bx, word ptr es:[bx]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	bx, word ptr es:[bx+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	ax, word ptr es:[bx+GE_PARAGRAPH]
	mov	word ptr ds:[OVRTRAP_FRAME], ax
	clc
	ret
; SEGMENT_EXTENT: for the plain map line, the end address in DL:AX (DH 0) of the combined segment
; led by SI: SI's SG_OFFSET+SD_LENGTH, then each later sort list entry (BX = SI's place in the
; list) with SI as SG_LEADER: combine 2 sets the end to its own end, combine 3-5 add their
; length, others make DL:AX their length when it is larger. BX is left past the last such entry.
SEGMENT_EXTENT:	push	cx
	push	di
	mov	di, si
	sub	ax, ax
	cwd
	jmp	@@4
@@1:	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	cl, byte ptr es:[di+SD_ACBP]
	and	cl, 1Ch
	cmp	cl, 8
	je	@@4
	jb	@@2
	cmp	cl, 18h
	jae	@@2
	add	ax, word ptr es:[di+SD_LENGTH]
	adc	dl, byte ptr es:[di+SD_LENGTH_HI]
	jmp	@@5
@@2:	cmp	dl, byte ptr es:[di+SD_LENGTH_HI]
	ja	@@5
	jb	@@3
	cmp	ax, word ptr es:[di+SD_LENGTH]
	jae	@@5
@@3:	mov	dl, byte ptr es:[di+SD_LENGTH_HI]
	mov	ax, word ptr es:[di+SD_LENGTH]
	jmp	@@5
@@4:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	ax, word ptr es:[di+SG_OFFSET]
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	add	ax, word ptr es:[di+SD_LENGTH]
	mov	dl, byte ptr es:[di+SD_LENGTH_HI]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	adc	dl, byte ptr es:[di+SG_OFFSET_HI]
@@5:	add	bx, 2
	cmp	bx, word ptr ds:[SORT_LIST_END]
	jae	@@6
	LOADTAB	es, <SORT_LIST_SEG>
	mov	di, word ptr es:[bx]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	cmp	si, word ptr es:[di+SG_LEADER]
	je	@@1
@@6:	pop	di
	pop	cx
	ret
; MAP_SEGMENT_LINE: one line of the map's segment list for the segment SI (DI its place in the
; sort list): with the argument 0 the plain line (start, stop, length as linear addresses through
; SEGMENT_EXTENT, or frame:offset and length for a new exe, then name and class); with 1 the
; detailed /s line (frame:offset, length, C=, S=, G=, M=, ACBP=).
MAP_SEGMENT_LINE:	push	bp
	mov	bp, sp
	sub	sp, 1Ah
	push	ax
	push	bx
	push	cx
	push	di
	push	si
	mov	bx, di
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	al, byte ptr es:[si+SD_ACBP]
	mov	byte ptr [bp+MSL_ACBP], al
	mov	ax, word ptr es:[si+SD_NAME]
	mov	word ptr [bp+MSL_NAME], ax
	mov	ax, word ptr es:[si+SD_CLASS]
	mov	word ptr [bp+MSL_CLASS], ax
	mov	ax, word ptr es:[si+SD_MODULE]
	mov	word ptr [bp+MSL_MODULE], ax
	mov	ax, word ptr es:[si+SD_LENGTH]
	mov	word ptr [bp+MSL_LENGTH_LOW], ax
	mov	al, byte ptr es:[si+SD_LENGTH_HI]
	mov	byte ptr [bp+MSL_LENGTH_HIGH], al
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	ax, word ptr es:[si+SG_OFFSET]
	mov	word ptr [bp+MSL_OFFSET_LOW], ax
	mov	al, byte ptr es:[si+SG_OFFSET_HI]
	mov	ah, 0
	mov	word ptr [bp+MSL_OFFSET_HIGH], ax
	mov	di, word ptr es:[si+SG_FRAME]
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	test	byte ptr es:[si+SD_ACBP], 0E0h
	jne	@@1
	mov	word ptr [bp+MSL_GROUP_NAME], 0FFFFh
	mov	word ptr [bp+MSL_FRAME], di
	jmp	@@3
@@1:	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	ax, word ptr es:[di+GE_GROUP_NAME]
	mov	word ptr [bp+MSL_GROUP_NAME], ax
	mov	ax, word ptr es:[di+GE_PARAGRAPH]
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	jne	@@2
	mov	ax, word ptr es:[di+GE_NUMBER]
@@2:	mov	word ptr [bp+MSL_FRAME], ax
@@3:	mov	di, word ptr ds:[OUTPUT_POINTER]
	mov	al, 20h
	call	EMIT_CHAR
	cmp	word ptr [bp+MSL_DETAILED], 1
	je	@@6
	call	SEGMENT_EXTENT
	mov	word ptr [bp+MSL_END_LOW], ax
	mov	word ptr [bp+MSL_END_HIGH], dx
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	je	@@7
	mov	bx, word ptr [bp+MSL_FRAME]
	mov	cl, 4
	mov	ax, word ptr [bp+MSL_OFFSET_LOW]
	mov	dx, word ptr [bp+MSL_OFFSET_HIGH]
	call	PRINT_LINEAR_ADDRESS
	mov	ax, word ptr [bp+MSL_END_LOW]
	mov	dx, word ptr [bp+MSL_END_HIGH]
	cmp	dx, word ptr [bp+MSL_OFFSET_HIGH]
	ja	@@4
	cmp	ax, word ptr [bp+MSL_OFFSET_LOW]
	jbe	@@5
@@4:	sub	ax, 1
	sbb	dx, 0
@@5:	call	PRINT_LINEAR_ADDRESS
	mov	ax, word ptr [bp+MSL_END_LOW]
	mov	dx, word ptr [bp+MSL_END_HIGH]
	sub	ax, word ptr [bp+MSL_OFFSET_LOW]
	sbb	dx, word ptr [bp+MSL_OFFSET_HIGH]
	sub	bx, bx
	call	PRINT_LINEAR_ADDRESS
	jmp	@@8
@@6:	jmp	@@9
@@7:	mov	al, 20h
	call	EMIT_CHAR
	mov	ax, word ptr [bp+MSL_FRAME]
	call	WRITE_HEXWORD
	call	PUT_INLINE
	db	1, ':'
	mov	ax, word ptr [bp+MSL_OFFSET_LOW]
	call	WRITE_HEXWORD
	call	PUT_INLINE
	db	4, '    '
	mov	ax, word ptr [bp+MSL_END_LOW]
	sub	ax, word ptr [bp+MSL_OFFSET_LOW]
	call	WRITE_HEXWORD
	call	PUT_INLINE
	db	3, 'H  '
@@8:	mov	si, word ptr [bp+MSL_NAME]
	mov	cx, 12h
	call	PUT_NAME_PADDED
	mov	si, word ptr [bp+MSL_CLASS]
	call	WRITE_ENTRYS_NAME
	jmp	@@15
@@9:	mov	ax, word ptr [bp+MSL_FRAME]
	call	WRITE_HEXWORD
	mov	al, 3Ah
	call	EMIT_CHAR
	mov	ax, word ptr [bp+MSL_OFFSET_LOW]
	call	WRITE_HEXWORD
	mov	al, 20h
	call	EMIT_CHAR
	xor	ax, ax
	mov	al, byte ptr [bp+MSL_LENGTH_HIGH]
	cmp	al, 0
	je	@@10
	call	WRITE_HEXWORD
@@10:	mov	ax, word ptr [bp+MSL_LENGTH_LOW]
	call	WRITE_HEXWORD
	call	PUT_INLINE
	db	3, ' C='
	mov	si, word ptr [bp+MSL_CLASS]
	mov	cx, 6
	call	PUT_NAME_PADDED
	call	PUT_INLINE
	db	2, 'S='
	mov	si, word ptr [bp+MSL_NAME]
	mov	cx, 0Eh
	call	PUT_NAME_PADDED
	call	PUT_INLINE
	db	2, 'G='
	test	byte ptr [bp+MSL_ACBP], 0E0h
	je	@@11
	mov	si, word ptr [bp+MSL_GROUP_NAME]
	mov	cx, 7
	call	PUT_NAME_PADDED
	jmp	@@12
@@11:	call	PUT_INLINE
	db	7, '<none> '
@@12:	call	PUT_INLINE
	db	2, 'M='
	mov	si, word ptr [bp+MSL_MODULE]
	cmp	si, -1
	jne	@@13
	call	PUT_INLINE
	db	0Ah, '<none>    '
	jmp	@@14
@@13:	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>
	pop	si
	mov	si, word ptr es:[si]
	mov	cx, 0Ah
	call	PUT_NAME_PADDED
@@14:	call	PUT_INLINE
	db	5, 'ACBP='
	mov	al, byte ptr [bp+MSL_ACBP]
	call	PUT_HEX_PAIR
@@15:	call	END_LINE
	mov	word ptr ds:[OUTPUT_POINTER], di
	pop	si
	pop	di
	pop	cx
	pop	bx
	pop	ax
	mov	sp, bp
	pop	bp
	ret	2
; MAP_SEGMENTS: the segment list of the map ("Start Stop Length Name Class", and the
; detailed map with /s).
MAP_SEGMENTS:	push	bp
	mov	bp, sp
	sub	sp, 2
	mov	word ptr [bp+MSG_DETAILED], ax
	push	si
	push	di
	mov	di, word ptr ds:[OUTPUT_POINTER]
	call	END_LINE
	cmp	word ptr [bp+MSG_DETAILED], 0
	je	@@1
	call	PUT_INLINE
	db	18h, 'Detailed map of segments'
	jmp	@@3
@@1:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@2
	call	PUT_INLINE
	db	2Eh, ' Start         Length Name               Class'
	jmp	@@3
@@2:	call	PUT_INLINE
	db	2Eh, ' Start  Stop   Length Name               Class'
@@3:	call	END_LINE
	call	END_LINE
	mov	word ptr ds:[OUTPUT_POINTER], di
	sub	di, di
@@4:	cmp	di, word ptr ds:[SORT_LIST_END]
	jae	@@7
	LOADTAB	es, <SORT_LIST_SEG>
	mov	si, word ptr es:[di]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	ax, word ptr es:[si+SG_LEADER]
	cmp	ax, 0FFFFh
	je	@@6
	cmp	word ptr [bp+MSG_DETAILED], 1
	je	@@5
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	test	byte ptr es:[si+SD_ACBP], 0E0h
	je	@@6
	cmp	ax, si
	jne	@@6
@@5:	push	word ptr [bp+MSG_DETAILED]
	call	MAP_SEGMENT_LINE
@@6:	add	di, 2
	jmp	@@4
@@7:	pop	di
	pop	si
	mov	sp, bp
	pop	bp
	ret
; PUBLIC_SORT_KEYS: for the public symbols SI and DI: AX/BX = their offsets (SY_OFFSET), DL/DH =
; their flags; unless either is SYF_ABSOLUTE, SI/DI = the frame entries of their segments
; (through SG_STUB_SEGMENT for an overlay segment, which sets bit 0 of DL/DH), ES = GROUP_TABLE_SEG.
PUBLIC_SORT_KEYS:	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	mov	ax, word ptr es:[si+SY_OFFSET]
	mov	dl, byte ptr es:[si+SY_FLAGS]
	mov	si, word ptr es:[si]
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	mov	bx, word ptr es:[di+SY_OFFSET]
	mov	dh, byte ptr es:[di+SY_FLAGS]
	mov	di, word ptr es:[di]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	and	dx, 202h
	jne	@@3
	cmp	word ptr es:[si+SG_STUB_SEGMENT], -1
	je	@@1
	or	dl, 1
	mov	si, word ptr es:[si+SG_STUB_SEGMENT]
@@1:	mov	si, word ptr es:[si+SG_FRAME]
	cmp	word ptr es:[di+SG_STUB_SEGMENT], -1
	je	@@2
	or	dh, 1
	mov	di, word ptr es:[di+SG_STUB_SEGMENT]
@@2:	mov	di, word ptr es:[di+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
@@3:	ret
; COMPARE_PUBLIC_ADDRESSES: the SORT comparison of the public list (SORT_LIST_SEG) for the debug
; information: absolute publics by flags (SYF_ABSOLUTE); others by linear address (frame paragraph * 16
; + offset), or paragraph then offset when either is in an overlay.
COMPARE_PUBLIC_ADDRESSES:	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	call	PUBLIC_SORT_KEYS
	test	dx, 202h
	jne	@@4
	mov	si, word ptr es:[si+GE_PARAGRAPH]
	mov	di, word ptr es:[di+GE_PARAGRAPH]
	test	dx, 101h
	je	@@1
	cmp	si, di
	jne	@@3
	jmp	@@2
@@1:	cmp	si, di
	je	@@2
	mov	cl, 4
	rol	si, cl
	rol	di, cl
	mov	cx, 0Fh
	and	cx, si
	xor	si, cx
	add	ax, si
	adc	cl, ch
	mov	dx, 0Fh
	and	dx, di
	xor	di, dx
	add	bx, di
	adc	dl, dh
	cmp	cx, dx
	jne	@@3
@@2:	cmp	ax, bx
	je	@@5
@@3:	lahf
	LOADTAB	es, <SORT_LIST_SEG>
	sahf
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@4:	and	dx, 202h
	cmp	dl, dh
	jne	@@3
	jmp	@@2
@@5:	pop	si
	pop	di
	push	di
	push	si
	cmp	si, di
	jmp	@@3
; COMPARE_PUBLIC_VALUES: the SORT comparison of "Publics by Value" (MAP_PUBLICS): absolute
; publics by their flags (SYF_ABSOLUTE), others by frame number (GE_NUMBER), then offset, then entry address.
COMPARE_PUBLIC_VALUES:	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	call	PUBLIC_SORT_KEYS
	and	dx, 202h
	jne	@@3
	mov	cx, word ptr es:[si+GE_NUMBER]
	cmp	cx, word ptr es:[di+GE_NUMBER]
	jne	@@2
@@1:	cmp	ax, bx
	je	@@4
@@2:	lahf
	LOADTAB	es, <SORT_LIST_SEG>
	sahf
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@3:	cmp	dh, dl
	jne	@@2
	jmp	@@1
@@4:	pop	si
	pop	di
	push	di
	push	si
	cmp	si, di
	jmp	@@2
ifndef	IDE
; COMPARE_VALUES_3: the SORT comparison of "Publics by Value" under /3 (in place of
; COMPARE_PUBLIC_VALUES): the publics' segment frames (absolute ones as they are), then offsets.
; bug (seen by running): the offsets are subtracted the wrong way round, so with /3 /m the publics of one frame are
; listed from the highest offset down.
COMPARE_VALUES_3:	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]
	pop	si
	push	word ptr es:[si+SY_OFFSET+2]
	push	word ptr es:[si+SY_OFFSET]
	mov	dl, byte ptr es:[si+SY_FLAGS]
	mov	si, word ptr es:[si]
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]
	pop	di
	mov	ax, word ptr es:[di+SY_OFFSET]
	mov	bx, word ptr es:[di+SY_OFFSET+2]
	mov	dh, byte ptr es:[di+SY_FLAGS]
	mov	di, word ptr es:[di]
	and	dx, 202h
	cmp	dx, 202h
	je	@@5
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]
	or	dl, dl
	jne	@@1
	mov	si, word ptr es:[si+SG_FRAME]
@@1:	or	dh, dh
	jne	@@2
	mov	di, word ptr es:[di+SG_FRAME]
@@2:	mov	es, word ptr ds:[GROUP_TABLE_SEG]
	sub	cx, cx
	or	dl, dl
	jne	@@3
	mov	cx, word ptr es:[si+GE_NUMBER]
@@3:	or	dh, dh
	mov	dx, 0
	jne	@@4
	mov	dx, word ptr es:[di+GE_NUMBER]
@@4:	cmp	cx, dx
@@5:	pop	cx
	pop	dx
	jne	@@6
	cmp	bx, dx
	jne	@@6
	cmp	ax, cx
	je	@@7
@@6:	lahf
	mov	es, word ptr ds:[SORT_LIST_SEG]
	sahf
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@7:	pop	si
	pop	di
	push	di
	push	si
	cmp	si, di
	jmp	@@6
endif
; COMPARE_PUBLIC_NAMES: the SORT comparison of the map's "Publics by Name": the two publics'
; names.
COMPARE_PUBLIC_NAMES:	push	ax
	push	bx
	push	cx
	push	di
	push	si
	push	ds
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	mov	di, word ptr es:[di+SY_NAME]
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	mov	si, word ptr es:[si+SY_NAME]
	push	di
	and	di, 7
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>
	pop	di
	inc	di
	inc	di
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	ds, <si+NAME_POOL_SEGMENTS>
	pop	si
	inc	si
	inc	si
	lodsb
	cmp	al, byte ptr es:[di]
	lahf
	jbe	@@1
	mov	al, byte ptr es:[di]
@@1:	inc	di
	mov	cl, al
	xor	ch, ch
@@2:	lodsb
	mov	bl, byte ptr es:[di]
	inc	di
	or	al, 20h
	or	bl, 20h
	cmp	al, bl
	jne	@@3
	loop	@@2
	sahf
@@3:	pop	ds
	lahf
	LOADTAB	es, <SORT_LIST_SEG>
	sahf
	pop	si
	pop	di
	pop	cx
	pop	bx
	pop	ax
	ret
; BUILD_PUBLIC_LIST: refill the sort list (SORT_LIST_SEG) with the public symbols of linked modules
; (and, for NE output, referenced imports), for the sorts that follow.
BUILD_PUBLIC_LIST:	push	si
	push	di
	mov	word ptr ds:[SORT_LIST_END], 0
	sub	si, si
	push	si
	mov	bx, SYMBOL_POOLS
	jmp	@@7
@@1:	mov	bx, word ptr es:[si+SY_IMPORT]
	LOADTAB	es, <IMPORT_TABLE_SEG>
	cmp	word ptr es:[bx+IMP_REFERENCED], 0
	jne	@@4
	jmp	@@6
@@2:	push	bx
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@3
	test	byte ptr es:[si+SY_FLAGS], SYF_IMPORTED
	jne	@@1
@@3:	test	byte ptr es:[si+SY_FLAGS], SYF_LOCAL or SYF_EXTERNAL
	jne	@@6
	mov	bx, word ptr es:[si+SY_MODULE]
	cmp	bx, -1
	je	@@6
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>
	pop	bx
	cmp	word ptr es:[bx+MD_LINK_ORDER], 2
	jb	@@6
@@4:	mov	di, 2
	push	di
	mov	di, SORT_LIST_END-2
	call	ALLOC_FROM_POOL
	jae	@@5
	call	FAIL_TABLE_LIMIT
@@5:	mov	word ptr es:[di], si
@@6:	pop	bx
	add	si, word ptr ds:[SYMBOL_ENTRY_SIZE]
@@7:	cmp	si, word ptr [bx+PL_FREE]
	jb	@@2
	cmp	bx, SYMBOL_POOLS+2*POOL_STEP
	ja	@@8
	add	bx, 8
	pop	si
	inc	si
	push	si
	jmp	@@7
@@8:	pop	si
	pop	di
	pop	si
	ret
; PUBLIC_ADDRESS: the address of the public at ES:SI: AX its frame, CX the offset's low word, BX its
; high word, DL its SY_FLAGS, DH 0. The frame is the GE_PARAGRAPH (GE_NUMBER for a new exe) of its
; segment's frame, through SG_STUB_SEGMENT for an overlay public; for an absolute public
; (SYF_ABSOLUTE) its SY_SEGMENT frame; for a segment of alignment 0 its SG_ABS_FRAME, with DH = 1.
; All of AX, BX, CX, DX zero for an imported public (SYF_IMPORTED).
PUBLIC_ADDRESS:	xor	ax, ax
	cwd
	test	byte ptr es:[si+SY_FLAGS], SYF_IMPORTED
	je	@@1
	mov	cx, ax
	mov	bx, ax
	ret
@@1:	push	si
	mov	cx, word ptr es:[si+SY_OFFSET]
ifdef	IDE
	sub	bx, bx
else
	mov	bx, word ptr es:[si+SY_OFFSET+2]
endif
	mov	dl, byte ptr es:[si+SY_FLAGS]
	mov	si, word ptr es:[si]
	test	dl, 2
	jne	@@5
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	cmp	word ptr es:[si+SG_STUB_SEGMENT], -1
	je	@@2
	mov	si, word ptr es:[si+SG_STUB_SEGMENT]
@@2:	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	al, byte ptr es:[si+SD_ACBP]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	si, word ptr es:[si+SG_FRAME]
	test	al, 0E0h
	je	@@4
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	ax, word ptr es:[si+GE_PARAGRAPH]
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@3
	mov	ax, word ptr es:[si+GE_NUMBER]
@@3:	pop	si
	ret
@@4:	mov	dh, 1
@@5:	mov	ax, si
	jmp	@@3
; MAP_PUBLICS: the publics of the map, by name and by value ("idle" for unused ones).
MAP_PUBLICS:	call	BUILD_PUBLIC_LIST
	mov	di, word ptr ds:[OUTPUT_POINTER]
	call	PUT_INLINE
	db	21h, '  Address         Publics by Name'
	mov	bp, offset COMPARE_PUBLIC_NAMES
	call	WRITE_PUBLICS_LIST
	mov	di, word ptr ds:[OUTPUT_POINTER]
	call	PUT_INLINE
	db	22h, '  Address         Publics by Value'
	mov	bp, offset COMPARE_PUBLIC_VALUES
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0
	je	WRITE_PUBLICS_LIST
	mov	bp, offset COMPARE_VALUES_3
endif
	call	WRITE_PUBLICS_LIST
	ret
; WRITE_PUBLICS_LIST: sort the list of publics with the comparison BP and write it.
WRITE_PUBLICS_LIST:	push	di
	mov	cx, word ptr ds:[SORT_LIST_END]
	LOADTAB	es, <SORT_LIST_SEG>
	call	SORT
	pop	di
	call	END_LINE
	call	END_LINE
	sub	bx, bx
	jmp	@@6
@@1:	mov	al, 20h
	call	EMIT_CHAR
	LOADTAB	es, <SORT_LIST_SEG>
	mov	si, word ptr es:[bx]
	push	bx
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	push	word ptr es:[si+SY_NAME]
	call	PUBLIC_ADDRESS
	call	WRITE_HEXWORD
	mov	al, 3Ah
	call	EMIT_CHAR
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0
	je	@@2
	xchg	ax, bx
	call	PUT_HEX_DIGIT
endif
@@2:	xchg	ax, cx
	call	WRITE_HEXWORD
	cmp	byte ptr ds:[MAP_DETAILED_SEGMENTS], 1
	jne	@@3
	test	dl, 1
	jne	@@3
	call	PUT_INLINE
	db	7, ' idle  '
	jmp	@@5
@@3:	test	dl, 2
	jne	@@4
	call	PUT_INLINE
	db	7, '       '
	jmp	@@5
@@4:	call	PUT_INLINE
	db	7, '  Abs  '
@@5:	pop	si
	call	PUT_SYMBOL_NAME
	call	END_LINE
	pop	bx
	add	bx, 2
@@6:	cmp	bx, word ptr ds:[SORT_LIST_END]
	jae	@@7
	jmp	@@1
@@7:	call	END_LINE
	mov	word ptr ds:[OUTPUT_POINTER], di
	ret
; PUT_SEGTABLE_ENTRY: put the 8-byte entry at SEGTABLE_ENT_FRAME in the segment table, and its address in the
; relocation table.
PUT_SEGTABLE_ENTRY:	push	si
	push	di
	push	ax
	push	bx
	push	cx
	push	dx
	mov	cl, 3
	dec	ax
	shl	ax, cl
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	bx, word ptr ds:[EXEINFO_SEGMENT]
	mov	dx, word ptr es:[bx+SG_OFFSET]
	mov	cl, 4
	shr	dx, cl
	mov	bx, word ptr es:[bx+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
	add	dx, word ptr es:[bx+GE_PARAGRAPH]
	mov	word ptr ds:[RELOCATION_ITEM], ax
	mov	word ptr ds:[RELOCATION_ITEM+2], dx
	xchg	ax, cx
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]
	mov	ax, 8
	mov	si, SEGTABLE_ENT_FRAME
	call	IMAGE_PUT_BUFFER
	inc	word ptr ds:[EXE_RELOC_COUNT]
	mov	ax, word ptr ds:[RELOC_FILE_POS]
	mov	dx, word ptr ds:[RELOC_FILE_POS+2]
	mov	cx, 4
	add	word ptr ds:[RELOC_FILE_POS], cx
	adc	word ptr ds:[RELOC_FILE_POS+2], 0
	mov	si, RELOCATION_ITEM
	call	STORE_IMAGE
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	di
	pop	si
	ret
; SEGTABLE_ENTRY: the overlay manager's segment table entry of the frame entry DI (ES =
; GROUP_TABLE_SEG): its paragraph, start offset (GE_FRAME_OFFSET), end offset (start nibble +
; GE_SIZE) and flags (1 kind 1 or 2, code or stub; 2 a stub frame ending at 20h or later; 4 kind
; FEh, an extra frame), written as entry GE_NUMBER by PUT_SEGTABLE_ENTRY.
SEGTABLE_ENTRY:	push	si
	push	di
	mov	ax, word ptr es:[di+GE_PARAGRAPH]
	mov	word ptr ds:[SEGTABLE_ENT_FRAME], ax
	mov	ax, word ptr es:[di+GE_FRAME_OFFSET]
	mov	word ptr ds:[SEGTABLE_ENT_MIN_OFFSET], ax
	mov	si, 0Fh
	and	si, ax
	add	si, word ptr es:[di+GE_SIZE]
	mov	word ptr ds:[SEGTABLE_ENT_MAX_OFFSET], si
	sub	dx, dx
	mov	cl, byte ptr es:[di+GE_KIND]
	cmp	cl, 0FEh
	jne	@@1
	or	dx, 4
@@1:	cmp	cl, 0
	jle	@@2
	or	dx, 1
	cmp	cl, 2
	jl	@@2
	cmp	si, 20h
	jb	@@2
	or	dx, 2
@@2:	mov	word ptr ds:[SEGTABLE_ENT_FLAGS], dx
	mov	ax, word ptr es:[di+GE_NUMBER]
	call	PUT_SEGTABLE_ENTRY
	pop	di
	pop	si
	ret
; WRITE_PROGRAM_NAME: write 12 bytes of the output file's name from after its last backslash at
; __EXENAME__ in _EXEINFO_; with __EXEDATE__ also today's date from DOS (EXE_DATE_MONTH_DAY,
; EXE_DATE_YEAR, 4 bytes) at __EXEDATE__.
WRITE_PROGRAM_NAME:	mov	bx, word ptr ds:[EXENAME_SYMBOL]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>
	pop	bx
	mov	cx, word ptr es:[bx+SY_OFFSET]
	mov	si, word ptr ds:[EXEINFO_SEGMENT]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	si, word ptr es:[si+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	dx, word ptr es:[si+GE_PARAGRAPH]
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]
	push	dx
	push	ds
	mov	si, word ptr ds:[OUTPUT_NAME_LIST]
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]
	mov	di, ds
	mov	ds, word ptr [bx]
	push	bx
	lea	si, [si+2]
	cld
@@1:	mov	bx, si
@@2:	lodsb
	cmp	al, 5Ch
	je	@@1
	or	al, al
	jne	@@2
	mov	si, bx
	mov	ax, 0Ch
	pop	bx
	pop	ds
	call	SET_IMAGE
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 8
	je	@@4
	mov	ah, 2Ah
	int	21h
	mov	word ptr ds:[EXE_DATE_MONTH_DAY], dx
	mov	word ptr ds:[EXE_DATE_YEAR], cx
	mov	bx, word ptr ds:[EXEDATE_SYMBOL]
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>
	pop	bx
	mov	cx, word ptr es:[bx+SY_OFFSET]
	pop	dx
	mov	ax, 4
	mov	si, EXE_DATE_MONTH_DAY
	call	IMAGE_PUT_BUFFER
@@3:	ret
@@4:	add	sp, 2
	jmp	@@3
; WRITE_OVERLAY_TABLES: fill in the overlay manager's segment table (an entry for each
; resident segment) and the program's file name, as PREPARE_OVERLAY_TABLES asked.
WRITE_OVERLAY_TABLES:	cmp	word ptr ds:[WANT_SEGMENT_TABLE], 1
	je	@@1
	cmp	word ptr ds:[WANT_PROGRAM_NAME], 1
	je	@@4
	ret
@@1:	mov	bx, word ptr ds:[EXEINFO_SEGMENT]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	ax, word ptr es:[bx+SG_OFFSET]
	mov	bx, word ptr es:[bx+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	dx, word ptr es:[bx+GE_PARAGRAPH]
	mov	cl, 4
	shr	ax, cl
	add	dx, ax
	mov	word ptr ds:[SEGTABLE_PARAGRAPH], dx
	sub	si, si
	jmp	@@3
@@2:	LOADTAB	es, <GROUP_TABLE_SEG>
	cmp	byte ptr es:[si+GE_KIND], 3
	jge	@@4
	mov	di, si
	call	SEGTABLE_ENTRY
	add	si, 14h
@@3:	cmp	si, word ptr ds:[GROUP_TABLE_END]
	jb	@@2
@@4:	cmp	word ptr ds:[WANT_PROGRAM_NAME], 1
	jne	@@5
	call	WRITE_PROGRAM_NAME
@@5:	ret
; WRITE_OVERLAY_TRAP: put the interrupt instruction of the overlay stubs (OVERLAY_INT_INSTRUCTION) at __OVRTRAP__, when
; the program has it.
WRITE_OVERLAY_TRAP:	mov	dx, word ptr ds:[OVRTRAP_FRAME]
	cmp	dx, -1
	je	@@1
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]
	mov	cx, word ptr ds:[OVRTRAP_OFFSET]
	mov	ax, 2
	mov	si, OVERLAY_INT_INSTRUCTION
	call	IMAGE_PUT_BUFFER
@@1:	ret
; OVERLAY_STUB_HEADER: write the 32-byte header (STUB_HEADER_INT3F on) at the start of the stub segment of the
; overlay frame BX (DI its first segment): INT 3Fh, the overlay's offset from the first overlay
; (FIRST_OVERLAY_PARAGRAPH), its size, its relocation bytes, and how many 5-byte stub entries follow.
OVERLAY_STUB_HEADER:	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	si, word ptr es:[di+SG_STUB_SEGMENT]
	mov	si, word ptr es:[si+SG_FRAME]
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	ax, word ptr es:[bx+GE_PARAGRAPH]
	mov	cl, byte ptr es:[bx+GE_PARAGRAPH_HI]
	mov	ch, 0
	sub	ax, word ptr ds:[FIRST_OVERLAY_PARAGRAPH]
	sbb	cl, ch
	mov	ch, 4
@@1:	shl	ax, 1
	rcl	cl, 1
	dec	ch
	jne	@@1
	mov	word ptr ds:[STUB_OVERLAY_FILE_POS], ax
	mov	word ptr ds:[STUB_OVERLAY_FILE_POS+2], cx
	mov	ax, word ptr es:[bx+GE_SIZE]
	mov	word ptr ds:[STUB_CODE_SIZE], ax
	mov	ax, word ptr es:[bx+GE_RELOC_COUNT]
	shl	ax, 1
	mov	word ptr ds:[STUB_FIXUP_BYTES], ax
	mov	ax, word ptr es:[si+GE_SIZE]
	sub	ax, 20h
	mov	cx, 5
	sub	dx, dx
	div	cx
	mov	word ptr ds:[STUB_ENTRY_COUNT], ax
	mov	dx, word ptr es:[si+GE_PARAGRAPH]
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]
	sub	cx, cx
	mov	ax, 20h
	mov	si, STUB_HEADER_INT3F
	call	IMAGE_PUT_BUFFER
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; OVERLAY_STUB_ENTRIES: a 5-byte stub entry (an INT 3Fh and the offset) for each public of the
; overlay.
OVERLAY_STUB_ENTRIES:	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	mov	byte ptr ds:[STUB_ENTRY_ZERO], 0
	mov	bx, word ptr ds:[OVERLAY_INT_INSTRUCTION]
	mov	word ptr ds:[STUB_ENTRY_INT3F], bx
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	si, word ptr es:[di+SG_STUB_SEGMENT]
	mov	di, word ptr es:[si+SG_FRAME]
	mov	si, word ptr es:[si+SG_PUBLICS]
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	dx, word ptr es:[di+GE_PARAGRAPH]
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]
@@1:	cmp	si, -1
	je	@@2
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	push	word ptr es:[si+SY_NEXT_IN_SEGMENT]
	mov	ax, word ptr es:[si+SY_OFFSET]
	mov	word ptr ds:[STUB_ENTRY_OFFSET], ax
	mov	cx, word ptr es:[si+SY_STUB_OFFSET]
	mov	ax, 5
	mov	si, STUB_ENTRY_INT3F
	call	IMAGE_PUT_BUFFER
	pop	si
	jmp	@@1
@@2:	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
; OVERLAY_DATA_SIZE: DX:AX = the bytes from the first overlay (FIRST_OVERLAY_FRAME, 16 *
; GE_PARAGRAPH) to the end of the image (IMAGE_SIZE), rounded up to a paragraph; 0 with no overlays.
OVERLAY_DATA_SIZE:	push	bx
	push	cx
	mov	bx, word ptr ds:[FIRST_OVERLAY_FRAME]
	cmp	bx, -1
	jne	@@1
	sub	ax, ax
	cwd
	jmp	@@2
@@1:	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	ax, 10h
	mul	word ptr es:[bx+GE_PARAGRAPH]
	xchg	ax, bx
	mov	cx, dx
	mov	dx, word ptr ds:[IMAGE_SIZE+2]
	mov	ax, word ptr ds:[IMAGE_SIZE]
	sub	ax, bx
	sbb	dx, cx
	add	ax, 0Fh
	adc	dx, 0
	and	al, 0F0h
@@2:	pop	cx
	pop	bx
	ret
; WRITE_FBOV_HEADER: build the 14-byte header at FBOV_HEADER ('FBOV', the overlay data's size
; (OVERLAY_DATA_SIZE), the segment table's file offset and its entry count, 0 and 0 with no table)
; and write it at FBOV_HEADER_PARAGRAPH.
WRITE_FBOV_HEADER:	push	si
	push	di
	mov	di, FBOV_HEADER
	mov	word ptr [di], 4246h
	mov	word ptr [di+2], 564Fh
	call	OVERLAY_DATA_SIZE
	mov	word ptr [di+4], ax
	mov	word ptr [di+6], dx
	mov	dx, word ptr ds:[SEGTABLE_PARAGRAPH]
	cmp	dx, -1
	jne	@@1
	sub	ax, ax
	cwd
	sub	cx, cx
	jmp	@@3
@@1:	add	dx, word ptr ds:[HEADER_PARAGRAPHS]
	mov	ax, 10h
	mul	dx
	mov	bx, word ptr ds:[FIRST_OVERLAY_FRAME]
	cmp	bx, -1
	je	@@2
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	cx, word ptr es:[bx+GE_NUMBER]
	dec	cx
	jmp	@@3
@@2:	mov	cx, word ptr ds:[NE_SEGMENT_COUNT]
@@3:	mov	word ptr [di+8], ax
	mov	word ptr [di+0Ah], dx
	mov	word ptr [di+0Ch], cx
	mov	ax, 0Eh
	xor	cx, cx
	mov	dx, word ptr ds:[FBOV_HEADER_PARAGRAPH]
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]
	mov	si, FBOV_HEADER
	call	IMAGE_PUT_BUFFER
	pop	di
	pop	si
	ret
; WRITE_OVERLAY_STUBS: for each overlay frame from FIRST_OVERLAY_FRAME on, its stub header and
; stub entries; then the FBOV header, which is also written with no overlays when the overlay
; manager's segment table is wanted (WANT_SEGMENT_TABLE).
WRITE_OVERLAY_STUBS:	push	si
	push	di
	mov	bx, word ptr ds:[FIRST_OVERLAY_FRAME]
	cmp	bx, -1
	jne	@@1
	cmp	word ptr ds:[WANT_SEGMENT_TABLE], 1
	je	@@3
	jmp	@@4
@@1:	push	ds
	pop	es
	xor	ax, ax
	mov	cx, 20h
	mov	di, STUB_HEADER_INT3F
	rep	stosb
	mov	ax, word ptr ds:[OVERLAY_INT_INSTRUCTION]
	mov	word ptr ds:[STUB_HEADER_INT3F], ax
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	ax, word ptr es:[bx+GE_PARAGRAPH]
	mov	word ptr ds:[FIRST_OVERLAY_PARAGRAPH], ax
@@2:	mov	di, word ptr es:[bx+GE_FIRST_SEGMENT]
	call	OVERLAY_STUB_HEADER
	call	OVERLAY_STUB_ENTRIES
	add	bx, 14h
	cmp	bx, word ptr ds:[GROUP_TABLE_END]
	jae	@@3
	LOADTAB	es, <GROUP_TABLE_SEG>
	jmp	@@2
@@3:	call	WRITE_FBOV_HEADER
@@4:	pop	di
	pop	si
	ret
; OPEN_MAP_FILE: create the map file (unless /x), its handle in [MAP_FILE_HANDLE].
OPEN_MAP_FILE:	cmp	byte ptr ds:[MAP_FILE_WANTED], 1
	jne	@@1
	push	ds
	mov	dx, word ptr ds:[MAP_NAME_LIST]
ifndef	IDE
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]
	mov	ds, word ptr [bx]
endif
	add	dx, 2
ifdef	IDE
	call	MAKE_FILE
else
	mov	ah, 3Ch
	xor	cx, cx
	call	OPEN_INPUT
endif
	pop	ds
	mov	word ptr ds:[MAP_FILE_HANDLE], ax
@@1:	ret
; PREDEFINE_NAMES: hash the linker's own names from the table PREDEFINED_NAMES, each
; name entry into its PN_VARIABLE: the segment, class and group names (CODE, DGROUP, BSS, STACK,
; _TEXT, ...; flag 80h), the floating-point fixup names FIARQQ...FJCRQQ, WEP and __WEP. Then
; rewrite the text of the '????' entry (OVERLAY_CLASS_NAME) as ':OVY' (its place in the hash table is still that of '????', so that no
; object's class name can match it).
PREDEFINE_NAMES:	mov	di, offset PREDEFINED_NAMES
ifdef	IDE
	mov	cx, 1Ch
else
	mov	cx, 1Dh
endif
	mov	ax, BUILTIN_TEXT
	mov	es, ax
@@1:	mov	si, word ptr es:[di]
	mov	word ptr ds:[HASH_NAME_SEGMENT], es
	push	cx
	push	di
	mov	ah, byte ptr es:[di+PN_FLAGS]
	call	LOOKUP_COUNTED_NAME
	pop	di
	pop	cx
	mov	ax, BUILTIN_TEXT
	mov	es, ax
	mov	si, word ptr es:[di+PN_VARIABLE]
	mov	word ptr [si], bx
	dec	cx
	je	@@2
	add	di, 5
	jmp	@@1
@@2:	mov	bx, word ptr ds:[OVERLAY_CLASS_NAME]
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	word ptr es:[bx+NM_TEXT], 4F3Ah
	mov	word ptr es:[bx+NM_TEXT+2], 5956h
	ret
ifdef	IDE
; CHECK_IMAGE_SIZE: an image above IMAGE_LIMIT, when the IDE gives one, is "Out of memory".
CHECK_IMAGE_SIZE:	push	ax
	push	cx
	push	dx
	mov	dx, word ptr ds:[LP_IMAGE_LIMIT+2]
	mov	ax, word ptr ds:[LP_IMAGE_LIMIT]
	mov	cx, dx
	or	cx, ax
	je	@@1
	cmp	word ptr ds:[IMAGE_SIZE+2], dx
	ja	@@2
	jb	@@1
	cmp	word ptr ds:[IMAGE_SIZE], ax
	ja	@@2
@@1:	pop	dx
	pop	cx
	pop	ax
	ret
@@2:	mov	ax, M_OUT_OF_MEMORY
	push	ax
	xor	cx, cx
	push	cx
	call	FATAL
else
; DEFINE_EDATA_END: under DOSSEG order with DGROUP defined, give `_edata` and `_end`, when they are
; referenced but undefined (SYF_EXTERNAL), offset 0 in EDATA_SEGMENT and END_SEGMENT, clearing
; SYF_EXTERNAL.
DEFINE_EDATA_END:	push	bp
	mov	bp, sp
	cmp	byte ptr ds:[DOSSEG_ORDER], 1
	jne	@@2
	cmp	word ptr ds:[DGROUP_ENTRY], -1
	je	@@2
	mov	si, offset S_EDATA
	mov	ah, 0
	mov	bx, BUILTIN_TEXT
	mov	word ptr ds:[HASH_NAME_SEGMENT], bx
	call	LOOK_UP_SYMBOL
	jb	@@1
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]
	pop	bx
	test	byte ptr es:[bx+SY_FLAGS], SYF_EXTERNAL
	je	@@1
	mov	si, word ptr ds:[EDATA_SEGMENT]
	cmp	si, -1
	je	@@1
	call	DEFINE_AT_SEGMENT_START
@@1:	mov	si, offset S_END
	mov	ah, 0
	mov	bx, BUILTIN_TEXT
	mov	word ptr ds:[HASH_NAME_SEGMENT], bx
	call	LOOK_UP_SYMBOL
	jb	@@2
	push	bx
	and	bx, 3
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]
	pop	bx
	test	byte ptr es:[bx+SY_FLAGS], SYF_EXTERNAL
	je	@@2
	mov	si, word ptr ds:[END_SEGMENT]
	cmp	si, -1
	je	@@2
	call	DEFINE_AT_SEGMENT_START
@@2:	mov	sp, bp
	pop	bp
	ret
; DEFINE_AT_SEGMENT_START: define symbol BX (_edata or _end) at the start of segment SI.
DEFINE_AT_SEGMENT_START:	mov	word ptr es:[bx], si
	mov	word ptr es:[bx+SY_OFFSET], 0
	mov	word ptr es:[bx+SY_OFFSET+2], 0
	mov	al, 0EFh
	and	byte ptr es:[bx+SY_FLAGS], al
	ret
endif
; PERFORM_LINK: the link itself: pass 1 over the objects and libraries, the layout, pass 2,
; the map and the output file.
PERFORM_LINK:	mov	word ptr ds:[DS_SEGMENT_SLOT], ds
	mov	word ptr ds:[LINKER_CODE_SEGMENT], cs
	mov	word ptr ds:[LINKER_CODE_SEGMENT+2], BUILTIN_TEXT
ifndef	IDE
	mov	al, byte ptr ds:[OVERLAYS_ENABLED]
	or	al, byte ptr ds:[DEBUG_INFO_WANTED]
	or	al, byte ptr ds:[NEW_EXE_OUTPUT]
	or	byte ptr ds:[NO_EXT_DICTIONARY], al
	mov	word ptr ds:[COM_ENTRY_OFFSET], 0
endif
	mov	byte ptr ds:[LINK_ERROR_FLAGS], 0
	mov	word ptr ds:[SHARED_TYPE_START], 0
	mov	word ptr ds:[SHARED_MEMBER_COUNT], 0
	mov	word ptr ds:[LAST_LIST_LENGTH], 1
	cmp	word ptr ds:[OVERLAY_INT_INSTRUCTION], -1
	jne	@@1
	mov	word ptr ds:[OVERLAY_INT_INSTRUCTION], 3FCDh
@@1:	push	ds
	pop	es
	xor	ax, ax
	mov	di, EXE_HEADER
	mov	cx, 1Fh
	rep	stosw
	mov	word ptr ds:[EXE_INITIAL_CS], 0FFFFh
	mov	di, NE_HEADER
	mov	cx, 40h
	shr	cx, 1
	rep	stosw
	call	TEST_DEBUG_ENTRIES
	mov	word ptr ds:[MODULE_TYPE_BASE], 0
	mov	ax, 10h
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], ah
	je	@@3
	push	ds
	pop	es
	mov	di, DEBUG_NAMES_POOL_SIZE-4
	mov	cx, 28h
	xor	ax, ax
	rep	stosw
	mov	word ptr ds:[MAX_MODULE_SCOPES], ax
	mov	word ptr ds:[MAX_MODULE_CORRELATIONS], ax
	mov	word ptr ds:[MAX_MODULE_LOCALS], ax
	mov	word ptr ds:[DEBUG_TYPES_TOTAL], ax
	mov	di, COVERAGE_BUFFER_PTR
	mov	cx, 1Ah
	rep	stosb
	mov	word ptr ds:[COVERAGE_OFFSET_INDEX], 1
	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	jne	@@2
	mov	di, TYPE_DATA_POOL
	call	SET_UP_POOL
	mov	di, TYPE_REF_POOLS
	call	SET_UP_WORD_TABLE
	mov	di, LIST_REF_POOLS
	call	SET_UP_WORD_TABLE
@@2:	mov	ax, 18h
@@3:	mov	word ptr ds:[SYMBOL_ENTRY_SIZE], ax
	sub	ax, ax
	mov	word ptr ds:[DATA_RECORD_OFFSET+2], ax
	mov	word ptr ds:[DATA_RECORD_32BIT], ax
	mov	word ptr ds:[RECORD_IS_32BIT], ax
	mov	word ptr ds:[FIXUP_TARGET_HIGH], ax
	call	INIT_ALL_POOLS
	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	jne	@@6
	push	bx
	mov	bx, word ptr ds:[TYPE_POOL_CURRENT]
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]
	add	di, 18h
	jae	@@4
	call	FAIL_TABLE_LIMIT
@@4:	cmp	di, word ptr [bx]
	jbe	@@5
	call	POOL_ALLOC_CHAIN
	pop	bx
	jae	@@6
	call	FAIL_TABLE_LIMIT
@@5:	xchg	word ptr [bx+PL_FREE], di
	pop	bx
@@6:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	jne	@@7
	mov	di, IMPORT_TABLE_END-2
	call	SET_UP_POOL
	mov	di, IMPORT_REF_POOL_SEGS-4
	call	INIT_FOUR_POOLS
@@7:	mov	byte ptr ds:[PASS_TWO_FLAG], 0
	mov	byte ptr ds:[MODULE_NESTING], 0
	mov	byte ptr ds:[OVERLAYS_PRESENT], 0
	call	OPEN_MAP_FILE
	call	CHECK_ALIGN
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@8
	mov	word ptr ds:[RELOC_ENTRY_SIZE], 8
	mov	word ptr ds:[RELOC_ENTRY_BUFFER], NE_RELOC_TYPE
	call	FETCH_STUB_EXE
	jmp	@@9
@@8:	mov	word ptr ds:[RELOC_ENTRY_SIZE], 2
	mov	word ptr ds:[RELOC_ENTRY_BUFFER], OVERLAY_ENTRY_LOCATION
@@9:	mov	word ptr ds:[MODULE_COMENT_FLAGS], 0
	call	PREDEFINE_NAMES
	mov	word ptr ds:[SKIPPED_RECORD_COUNT], 0
	mov	word ptr ds:[PASS_RECORD_TABLE], offset PASS1_RECORDS
	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	jne	@@10
	mov	ax, 2*NAME_HASH_BYTES
	mov	bx, NAME_CHAIN_TABLE+2
	call	POOL_INIT_OR_DIE
	mov	word ptr ds:[NAME_CHAIN_TABLE], 0
	les	di, dword ptr ds:[NAME_CHAIN_TABLE]
	mov	cx, NAME_HASH_BYTES
	rep	stosw
@@10:	mov	byte ptr ds:[LINK_PHASE], 0
	call	STOP_OVERLAYS
	mov	ax, word ptr ds:[FILE_TABLE]
	mov	word ptr ds:[CURRENT_LIBRARY_ENTRY], ax
	mov	si, word ptr ds:[OBJ_FILE_LIST]
	call	PROCESS_FILE_LIST
	mov	byte ptr ds:[LINK_PHASE], 1
	mov	si, word ptr ds:[LIBRARY_LIST]
	call	STOP_OVERLAYS
	call	PROCESS_FILE_LIST
	mov	word ptr ds:[CURRENT_LIBRARY_ENTRY], 0
ifndef	IDE
	call	RELEASE_BUFFER
	mov	byte ptr ds:[NO_EXT_DICTIONARY], 1
endif
	mov	byte ptr ds:[LINK_PHASE], 2
ifndef	IDE
	call	ADD_DOSSEG_PADDING
endif
	call	DEFINE_EXEINFO_SYMBOLS
	push	bx
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]
	add	di, 18h
	jae	@@11
	call	FAIL_TABLE_LIMIT
@@11:	cmp	di, word ptr [bx]
	jbe	@@12
	call	POOL_ALLOC_CHAIN
	pop	bx
	jae	@@13
	call	FAIL_TABLE_LIMIT
@@12:	xchg	word ptr [bx+PL_FREE], di
	pop	bx
@@13:	mov	word ptr ds:[LAST_MODULE_ENTRY], di
	mov	si, di
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	lea	si, [si+MODULE_POOLS]
	mov	si, word ptr [si+PL_FREE]
	mov	word ptr ds:[CURRENT_MODULE_NUMBER], si
	mov	ax, word ptr ds:[COMDEF_NAME]
	stosw
	mov	ax, word ptr ds:[SEGDEF_TABLE_END]
	stosw
	mov	ax, word ptr ds:[EXTERN_TABLE_END]
	stosw
	mov	ax, word ptr ds:[MODULE_GROUPS_END]
	stosw
	mov	ax, word ptr ds:[DEBUG_SCOPE_TABLE_END]
	stosw
	mov	ax, 3
	stosw
	mov	al, 0
	stosw
	stosw
	stosb
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@14
	call	PROCESS_DEF_IMPORTS
	xor	ax, ax
	push	ax
	call	RESOLVE_EXPORT_SYMBOLS
@@14:	call	PROCESS_MODULES
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@15
	push	ax
	mov	ax, 1
	push	ax
	call	RESOLVE_EXPORT_SYMBOLS
	pop	ax
@@15:	mov	ax, word ptr ds:[EXE_RELOC_COUNT]
	mov	word ptr ds:[PASS1_RELOCATION_COUNT], ax
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	jne	@@17
	call	COLLECT_MODULE_TABLE
	and	ax, ax
	je	@@16
	inc	ax
@@16:	mov	word ptr ds:[NE_IMPORTED_NAMES_SIZE], ax
@@17:	cmp	byte ptr ds:[OVERLAYS_PRESENT], 1
	jne	@@18
	call	CHECK_OVR_PREPARE
@@18:	call	LINK_COMBINED_SEGMENTS
	LOADTAB	es, <SORT_LIST_SEG>
	mov	cx, word ptr ds:[SORT_LIST_END]
	mov	bp, offset COMPARE_SEGMENT_ORDER
	call	SORT
	call	CHECK_SEGMENT_SIZE
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	jne	@@19
	call	MATCH_DEF_SEGMENTS
	call	SET_STACK_SEGMENT_SIZE
@@19:	mov	word ptr ds:[NE_SEGMENT_COUNT], 0
	call	ASSIGN_FRAMES
	mov	bx, word ptr ds:[DGROUP_NAME]
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	ax, word ptr es:[bx]
	cmp	ax, 0FFFFh
	je	@@20
	mov	word ptr ds:[DGROUP_ENTRY], ax
@@20:	call	PREPARE_OVERLAY_TABLES
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1
	jne	@@21
	call	NE_COUNT_IMPORT_RELOCS
@@21:	call	LAYOUT_FRAMES
ifdef	IDE
	call	CHECK_IMAGE_SIZE
else
	call	DEFINE_EDATA_END
endif
	call	ADD_FRAME_BASES
	call	RELOCATE_PUBLICS
	call	CHECK_OVERLAY_MANAGER
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	jne	@@22
	call	SPLIT_FRAME_BASES
@@22:	cmp	byte ptr ds:[MAP_FILE_WANTED], 1
	jne	@@24
	xor	ax, ax
	call	MAP_SEGMENTS
	mov	di, word ptr ds:[OUTPUT_POINTER]
	call	END_LINE
	mov	word ptr ds:[OUTPUT_POINTER], di
	cmp	byte ptr ds:[MAP_DETAILED_SEGMENTS], 1
	jne	@@23
	mov	ax, 1
	call	MAP_SEGMENTS
	mov	di, word ptr ds:[OUTPUT_POINTER]
	call	END_LINE
	mov	word ptr ds:[OUTPUT_POINTER], di
@@23:	cmp	byte ptr ds:[MAP_PUBLICS_WANTED], 1
	jne	@@24
	call	MAP_PUBLICS
	mov	di, word ptr ds:[OUTPUT_POINTER]
	mov	word ptr ds:[OUTPUT_POINTER], di
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0
	jne	@@25
@@24:	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0
	je	@@26
	call	BUILD_PUBLIC_LIST
@@25:	mov	bp, offset COMPARE_PUBLIC_ADDRESSES
	mov	cx, word ptr ds:[SORT_LIST_END]
	LOADTAB	es, <SORT_LIST_SEG>
	call	SORT
	jmp	@@27
@@26:	mov	word ptr ds:[SORT_LIST_END], 0
@@27:	mov	word ptr ds:[LNAMES_TABLE_END], 0
	cmp	byte ptr ds:[LINK_ERROR_FLAGS], 0
	je	@@28
	mov	ax, 2
	push	ax
	call	END_FAILED
@@28:	mov	byte ptr ds:[FAR_CALL_CARRY_BYTES], 0
	call	CREATE_OUTPUT_FILE
	mov	byte ptr ds:[PASS_TWO_FLAG], 1
	call	SHRINK_ALL_POOLS
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@29
	call	SET_ATTRIBUTES
	call	ASSIGN_ENTRY_ORDINALS
	call	BUILD_NE_HEADER
@@29:	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0
	je	@@30
	call	SUM_DEBUG_COUNTS
	call	BUILD_DEBUG_SEGMENTS
@@30:	mov	word ptr ds:[DATA_RECORD_OFFSET+2], 0
	xor	dx, dx
	cmp	byte ptr ds:[INIT_ALL_SEGMENTS], 1
	jne	@@31
	mov	dx, word ptr ds:[HEADER_PARAGRAPHS]
	mov	ax, 10h
	mul	dx
	add	ax, word ptr ds:[IMAGE_SIZE]
	adc	dx, word ptr ds:[IMAGE_SIZE+2]
	mov	cx, 0
	call	STORE_IMAGE
@@31:	mov	word ptr ds:[PASS_RECORD_TABLE], offset PASS2_RECORDS
	mov	word ptr ds:[CURRENT_MODULE], 0
	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh
	mov	byte ptr ds:[MODULE_NESTING], 0
	call	STOP_OVERLAYS
	mov	al, byte ptr ds:[FULL_DEBUG_OPTION]
	mov	byte ptr ds:[KEEP_DEBUG_RECORDS], al
	mov	byte ptr ds:[LINK_PHASE], 3
	mov	ax, word ptr ds:[FILE_TABLE]
	mov	word ptr ds:[CURRENT_LIBRARY_ENTRY], ax
	mov	si, word ptr ds:[OBJ_FILE_LIST]
	call	PROCESS_FILE_LIST
	mov	byte ptr ds:[LINK_PHASE], 4
	call	STOP_OVERLAYS
	mov	si, word ptr ds:[LIBRARY_LIST]
	call	PROCESS_FILE_LIST
	call	WRITE_OVERLAY_TABLES
	call	WRITE_OVERLAY_TRAP
	call	WRITE_OVERLAY_STUBS
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0
	je	@@32
	call	WRITE_DEBUG_TABLES
@@32:
ifdef	IDE
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
else
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1
	jne	@@33
	cmp	word ptr ds:[EXE_INITIAL_IP], 100h
	je	@@35
	call	IS_COM_OUTPUT
	jne	@@35
	jmp	COM_BAD_ENTRY
@@33:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
endif
	je	@@34
	call	WRITE_NE_TABLES
	jmp	@@35
@@34:	call	WRITE_EXE_HEADER
@@35:	mov	di, word ptr ds:[OUTPUT_POINTER]
	call	END_LINE
	call	WRITE_OUT_OUTPUT
	call	FLUSH_OUTPUT_PAGES
	sub	ax, ax
	ret
; CREATE_OUTPUT_FILE: create the output file and keep its handle.
CREATE_OUTPUT_FILE:	push	ds
	mov	dx, word ptr ds:[OUTPUT_NAME_LIST]
ifndef	IDE
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]
	mov	ds, word ptr [bx]
endif
	add	dx, 2
ifdef	IDE
	call	MAKE_FILE
else
	mov	ax, 3C00h
	xor	cx, cx
	call	OPEN_INPUT
endif
	pop	ds
	mov	word ptr ds:[OUTPUT_FILE_HANDLE], ax
	ret
ifndef	IDE
; ADD_DOSSEG_PADDING: under DOSSEG, 10h bytes in front of _TEXT: a segment of their own with the name and class of
; _TEXT.
ADD_DOSSEG_PADDING:	cmp	byte ptr ds:[DOSSEG_ORDER], 1
	jne	@@1
	mov	bx, word ptr ds:[DOSSEG_PADDED_SEGMENT]
	cmp	bx, -1
	je	@@1
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]
	mov	al, byte ptr es:[bx+SD_ACBP]
	mov	cx, word ptr es:[bx]
	push	ax
	call	ALLOCATE_SEGMENT
	pop	ax
	mov	byte ptr es:[di+SD_ACBP], al
	mov	word ptr es:[di], cx
	mov	word ptr es:[di+SD_LENGTH], 10h
	mov	bx, word ptr ds:[TEXT_NAME]
	mov	word ptr es:[di], bx
	mov	bx, word ptr ds:[CODE_NAME]
	mov	word ptr es:[di+SD_CLASS], bx
	mov	word ptr ds:[DOSSEG_TEXT_SEGMENT], di
@@1:	ret
endif
CODE_END
	end
