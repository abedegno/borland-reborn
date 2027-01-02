; PASS1.ASM: the object records in the first pass: names, segments, groups, publics, externals and communals go in the tables,
; and what the second pass will need is counted.
	include	LINKER.INC

RF_DISP_LOW	equ	-2	; low word of the target displacement read from the FIXUPP subrecord; written only, never read back
RF_DISP_HIGH	equ	-4	; high word of the displacement of a 32-bit record (RECORD_IS_32BIT); written only, never read back
CC1_FLAGS	equ	-2	; byte: symbol flags, AX|8 (8 = communal, 4 = local LCOMDEF); stored in SY_FLAGS
CC1_KIND	equ	-6	; the communal's data type: segment entry of a type index <= 60h, else type-63h: FFFEh far, FFFFh near; to SY_SEGMENT and CM_SEGMENT
CC1_SIZE_LOW	equ	-8	; low word of the communal size (count * element size for far, F_LXMUL@); to CM_SIZE
CC1_SIZE_HIGH	equ	-0Ah	; high word of the communal size; to CM_SIZE's high word

CODE_BEGIN
; P1_COMENT_E0: COMENT class E0h: the type of the external named last (LAST_EXTERN_NAME), kept in front of
; its name entry (NM_DEBUG_TYPE). Nothing for a library module read in a library phase (MODULE_ORIGIN 2).
P1_COMENT_E0:	cmp	byte ptr ds:[MODULE_ORIGIN], 2
	je	E0_RETURN
	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	je	@@3
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	cmp	bx, 18h
	jb	@@2
	add	bx, word ptr ds:[MODULE_TYPE_BASE]
@@2:	jmp	@@4
@@3:	call	READ_TYPE_INDEX
@@4:	mov	di, word ptr ds:[LAST_EXTERN_NAME]
	push	di
	and	di, 7
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>
	pop	di
	mov	word ptr es:[di+NM_DEBUG_TYPE], bx
	test	byte ptr ds:[MODULE_DEBUG_FLAGS], 2
	jne	E0_RETURN
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@5
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@5:	inc	si
	or	bx, bx
	je	E0_RETURN
	inc	word ptr ds:[MODULE_DEFINITION_COUNT]
	mov	di, word ptr es:[di]
	cmp	di, -1
	je	E0_RETURN
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	mov	word ptr es:[di+SY_DEFINED_FILE], bx
	lodsw
	mov	word ptr es:[di+SY_DEFINED_LINE], ax
; E0_RETURN: the common end of P1_COMENT_E0 and P1_COMENT_EB.
E0_RETURN:	ret
; P1_E1_START: COMENT class E1h: with /Vt the type index goes through the shared types.
P1_E1_START:	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	je	E1_SHARED_TYPE
; P1_COMENT_E1: COMENT class E1h: the type and the debug flags of the symbol made last (LAST_SYMBOL).
P1_COMENT_E1:	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	cmp	bx, 18h
	jb	@@2
	add	bx, word ptr ds:[MODULE_TYPE_BASE]
@@2:	jmp	E1_STORE_TYPE
; E1_SHARED_TYPE: the type of an E1h record with /Vt.
E1_SHARED_TYPE:	call	READ_TYPE_INDEX
; E1_STORE_TYPE: store type BX and the rest of the E1h record in the symbol.
E1_STORE_TYPE:	mov	di, word ptr ds:[LAST_SYMBOL]
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	mov	word ptr es:[di+SY_DEBUG_TYPE], bx
	lodsb
	or	byte ptr es:[di+SY_DEBUG_FLAGS], al
	test	byte ptr ds:[MODULE_DEBUG_FLAGS], 2
	jne	@@2
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	or	bx, bx
	je	@@2
	inc	word ptr ds:[MODULE_DEFINITION_COUNT]
	mov	word ptr es:[di+SY_DEFINED_FILE], bx
	lodsw
	mov	word ptr es:[di+SY_DEFINED_LINE], ax
@@2:	ret
; BAD_COMENT_E2, BAD_COMENT_E4: the exits of P1_COMENT_E2 and P1_COMENT_E4 for a record
; that overruns its end; two NOPs that fall into BAD_COMENT.
BAD_COMENT_E2:	nop
; BAD_COMENT_E4: entry for a bad class E4h record (second NOP).
BAD_COMENT_E4:	nop
; BAD_COMENT: a malformed Borland COMENT record ("Bad object file").
BAD_COMENT:	call	CORRUPT_OBJECT
; P1_E2_START: COMENT class E2h: counted, or with /Vt shared.
P1_E2_START:	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	je	E2_SHARED
; P1_COMENT_E2: COMENT class E2h: members of a structure or union, each an info byte, a name and a type
; index (after info 40h and C0h four plain bytes); counted in MD_MEMBER_COUNT.
P1_COMENT_E2:	cmp	si, word ptr ds:[RECORD_END]
	jb	@@2
	jne	BAD_COMENT_E2
	ret
@@1:	add	si, 4
	jmp	P1_COMENT_E2
@@2:	inc	word ptr [di+MD_MEMBER_COUNT]
	lodsb
	cmp	al, 40h
	je	@@1
	cmp	al, 0C0h
	je	@@1
	lodsb
	cbw
	add	si, ax
	cmp	byte ptr [si], 80h
	sbb	si, -2
	jmp	P1_COMENT_E2
; E2_SHARED: E2h with /Vt: the members have types.
E2_SHARED:	xor	ax, ax
; SHARE_MEMBER_LIST: (/Vt; DX 1 for an enum) read a member list; when it is complete look for an equal one, add it
; when there is none, and note it in the list references at the number of its first member.
SHARE_MEMBER_LIST:	push	di
	call	READ_MEMBER_LIST
	jb	@@4
	call	HASH_MEMBER_LIST
	call	FIND_MEMBER_LIST
	jae	@@1
	add	word ptr ds:[MODULE_MEMBER_COUNT], ax
	jb	@@6
	call	ADD_MEMBER_LIST
	jmp	@@1
@@1:	add	word ptr ds:[SHARED_MEMBER_COUNT], ax
	mov	bx, ax
	mov	ax, word ptr ds:[LAST_LIST_LENGTH]
	mov	word ptr ds:[LAST_LIST_LENGTH], bx
	mov	bx, di
	shl	ax, 1
	push	bx
	mov	bx, word ptr ds:[LIST_REF_POOL_CURRENT]
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]
	add	di, ax
	jae	@@2
	jmp	@@5
@@2:	cmp	di, word ptr [bx]
	ja	@@5
	xchg	word ptr [bx+PL_FREE], di
	dec	ax
	dec	ax
	add	di, ax
	pop	bx
@@3:	mov	word ptr es:[di], bx
	inc	word ptr ds:[MODULE_LIST_COUNT]
@@4:	pop	di
	cmp	si, word ptr ds:[RECORD_END]
	jne	BAD_COMENT_E2
	ret
@@5:	call	WORD_TABLE_ALLOC
	pop	bx
	jae	@@3
@@6:	call	SHARED_DEBUG_OVERFLOW
; P1_E3_START: COMENT class E3h: counted, or with /Vt shared.
P1_E3_START:	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	je	E3_SHARED
; P1_COMENT_E3: pass 1, Borland COMENT class E3h (a debug type definition): adds the
; number of type entries for its kind (0-2, TYPE_COUNT_BYTES) to MD_TYPE_COUNT and
; DEBUG_TYPES_TOTAL; on overflow of the total, error M_DEBUG_OVERFLOW and LINK_ERROR_FLAGS
; value 4 (overflow).
P1_COMENT_E3:	cmp	byte ptr [si], 80h
	sbb	si, -2
	lodsb
	cbw
	add	si, ax
	lodsw
	lodsb
	mov	bx, offset TYPE_COUNT_BYTES
	xlat	byte ptr cs:[bx]
	cbw
	add	word ptr [di+MD_TYPE_COUNT], ax
	add	word ptr ds:[DEBUG_TYPES_TOTAL], ax
	jb	@@1
	ret
@@1:	call	DEBUG_OVERFLOW
; E3_SHARED: (/Vt) a type definition: build its key, look for an equal type, add it when there is none, and note it in
; the type references under the module's own index.
E3_SHARED:	call	MAKE_TYPE_KEY
	push	si
	cmp	word ptr ds:[HASH_BUCKET], -1
	jne	@@1
	call	ADD_UNSHARED_TYPE
	jmp	@@2
@@1:	call	FIND_TYPE
	jae	@@2
	call	ADD_TYPE
	jmp	@@2
@@2:	cmp	word ptr ds:[TYPE_KEY_INDEX], 18h
	jb	@@10
	push	di
	mov	ax, word ptr ds:[TYPE_KEY_INDEX]
	sub	ax, 18h
	add	ax, word ptr ds:[MODULE_TYPE_REF_START]
	push	ax
	cmp	word ptr ds:[LAST_TYPE_REF], -1
	jne	@@3
	mov	word ptr ds:[LAST_TYPE_REF], ax
	inc	ax
	jmp	@@4
@@3:	cmp	ax, word ptr ds:[LAST_TYPE_REF]
	jbe	@@7
	mov	bx, ax
	sub	ax, word ptr ds:[LAST_TYPE_REF]
	mov	word ptr ds:[LAST_TYPE_REF], bx
@@4:	pop	di
	shl	ax, 1
	push	bx
	mov	bx, word ptr ds:[TYPE_REF_POOL_CURRENT]
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]
	add	di, ax
	jae	@@5
	jmp	@@11
@@5:	cmp	di, word ptr [bx]
	ja	@@11
	xchg	word ptr [bx+PL_FREE], di
	dec	ax
	dec	ax
	add	di, ax
	pop	bx
@@6:	jmp	@@9
@@7:	pop	di
	push	si
	mov	si, TYPE_REF_POOLS+PL_SEG
	cmp	di, WORD_TABLE_HALF
	jb	@@8
	sub	di, WORD_TABLE_HALF
	mov	si, TYPE_REF_POOLS+1*POOL_STEP+PL_SEG
@@8:	LOADAT	es
	shl	di, 1
	pop	si
@@9:	pop	bx
	mov	word ptr es:[di], bx
	inc	word ptr ds:[MODULE_TYPE_REF_COUNT]
@@10:	pop	si
	ret
@@11:	call	WORD_TABLE_ALLOC
	pop	bx
	jae	@@6
	call	SHARED_DEBUG_OVERFLOW
; P1_E4_START: COMENT class E4h: counted, or with /Vt shared.
P1_E4_START:	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	je	E4_SHARED
; P1_COMENT_E4: COMENT class E4h: members of an enum, each an info byte, a name and a word value; counted
; like those of class E2h.
P1_COMENT_E4:	cmp	si, word ptr ds:[RECORD_END]
	jb	@@2
	je	@@1
	jmp	BAD_COMENT_E4
@@1:	ret
@@2:	inc	word ptr [di+MD_MEMBER_COUNT]
	lodsb
	lodsb
	cbw
	add	si, ax
	lodsw
	jmp	P1_COMENT_E4
; E4_SHARED: E4h with /Vt: the members have values.
E4_SHARED:	mov	dx, 1
	jmp	SHARE_MEMBER_LIST
; FIND_DEBUG_SCOPE: find, or add, the DEBUG_SCOPE_ENTRY of debug index BX (above 4000h, a
; virtual segment) in the table DEBUG_SCOPE_TABLE_SEG; returns it at ES:DI.
FIND_DEBUG_SCOPE:	push	ax
	push	bx
	sub	bx, 4001h
	shl	bx, 1
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]
	mov	di, word ptr ds:[MODULE_DEBUG_SCOPE_BASE]
@@1:	cmp	di, word ptr ds:[DEBUG_SCOPE_TABLE_END]
	jae	@@2
	LOADTAB	es, <DEBUG_SCOPE_TABLE_SEG>
	cmp	word ptr es:[di], bx
	je	@@4
	add	di, size DEBUG_SCOPE_ENTRY
	jmp	@@1
@@2:	mov	di, size DEBUG_SCOPE_ENTRY
	push	di
	mov	di, DEBUG_SCOPE_TABLE_END-2
	call	ALLOC_FROM_POOL
	jae	@@3
	call	FAIL_TABLE_LIMIT
@@3:	push	di
	mov	cx, size DEBUG_SCOPE_ENTRY
	xor	ax, ax
	rep	stosb
	pop	di
	mov	word ptr es:[di], bx
@@4:	pop	bx
	pop	ax
	ret
; P1_COMENT_E5: COMENT class E5h, the start of a scope: keep the greatest depth in MAX_MODULE_SCOPES, count
; the scope in MD_SCOPE_COUNT and mark its segment.
P1_COMENT_E5:	inc	word ptr ds:[DEBUG_SCOPE_DEPTH]
	mov	ax, word ptr ds:[DEBUG_SCOPE_DEPTH]
	cmp	ax, word ptr ds:[MAX_MODULE_SCOPES]
	jbe	@@1
	mov	word ptr ds:[MAX_MODULE_SCOPES], ax
@@1:	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@2
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@2:	inc	si
	cmp	bx, 4000h
	jg	E5_SCOPE_INDEX
	inc	word ptr [di+MD_SCOPE_COUNT]
	call	MARK_DEBUG_SEGMENT
	mov	word ptr ds:[CURRENT_DEBUG_SCOPE], 0FFFFh
; E5_END: keep the largest count of locals in one scope (LOCAL_SYMBOL_COUNT) in MAX_MODULE_LOCALS, and reset the count.
E5_END:	mov	ax, word ptr ds:[LOCAL_SYMBOL_COUNT]
	cmp	ax, word ptr ds:[MAX_MODULE_LOCALS]
	jbe	@@1
	mov	word ptr ds:[MAX_MODULE_LOCALS], ax
@@1:	mov	word ptr ds:[LOCAL_SYMBOL_COUNT], 0
	ret
; E5_SCOPE_INDEX: an E5h record whose index is above 4000h: count it in its scope entry.
E5_SCOPE_INDEX:	call	FIND_DEBUG_SCOPE
	mov	word ptr ds:[CURRENT_DEBUG_SCOPE], bx
	inc	word ptr es:[di+DSC_SCOPE_COUNT]
	jmp	E5_END
; COUNT_DEBUG_SYMBOLS: walk a debug record's symbol entries to its end, counting them; BX
; points at a table of extra lengths by entry kind (E6_EXTRA_LENGTHS).
COUNT_DEBUG_SYMBOLS:	cmp	si, word ptr ds:[RECORD_END]
	jb	@@2
	je	@@1
	jmp	BAD_COMENT
@@1:	ret
@@2:	lodsb
	cbw
	add	si, ax
	cmp	byte ptr [si], 80h
	sbb	si, -2
	lodsb
	cmp	al, 8
	je	@@4
	and	al, 7
	xlat	byte ptr cs:[bx]
	test	al, 80h
	je	@@3
	inc	word ptr ds:[LOCAL_SYMBOL_COUNT]
	cmp	byte ptr [si], 80h
	sbb	si, -2
	cmp	al, 90h
	jb	@@3
	cmp	byte ptr [si], 80h
	sbb	si, -2
@@3:	push	bx
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0
	je	@@11
	mov	bx, word ptr ds:[CURRENT_DEBUG_SCOPE]
	cmp	bx, -1
	je	@@11
	push	di
	call	FIND_DEBUG_SCOPE
	inc	word ptr es:[di+DSC_SYMBOL_COUNT]
	pop	di
	jmp	@@12
@@4:	push	bx
	push	di
	mov	bx, -1
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0
	je	@@5
	mov	bx, word ptr ds:[CURRENT_DEBUG_SCOPE]
	cmp	bx, -1
	je	@@5
	call	FIND_DEBUG_SCOPE
@@5:	xor	ax, ax
	lodsb
	mov	cx, ax
@@6:	cmp	bx, -1
	jne	@@7
	inc	word ptr ds:[MODULE_RANGE_COUNT]
	jmp	@@8
@@7:	inc	word ptr es:[di+DSC_RANGE_COUNT]
@@8:	add	si, 4
	lodsb
	and	al, 7
	cmp	al, 4
	jne	@@9
	inc	si
	jmp	@@10
@@9:	inc	si
	inc	si
@@10:	loop	@@6
	mov	ax, 0
	cmp	bx, -1
	mov	bx, di
	pop	di
	je	@@11
	inc	word ptr es:[bx+DSC_RANGE_SYMBOLS]
	jmp	@@12
@@11:	inc	word ptr [di+MD_SYMBOL_COUNT]
@@12:	pop	bx
	and	ax, 7
	add	si, ax
	test	byte ptr ds:[MODULE_DEBUG_FLAGS], 2
	jne	COUNT_DEBUG_SYMBOLS
	push	bx
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@13
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@13:	inc	si
	or	bx, bx
	je	@@14
	lodsw
	inc	word ptr ds:[MODULE_DEFINITION_COUNT]
@@14:	pop	bx
	jmp	COUNT_DEBUG_SYMBOLS
E6_EXTRA_LENGTHS	db	92h, 82h, 2, 2, 1, 4, 0, 0
; P1_COMENT_E6: COMENT class E6h: symbols, counted for the module or for the open scope.
P1_COMENT_E6:	mov	bx, offset E6_EXTRA_LENGTHS
	call	COUNT_DEBUG_SYMBOLS
	ret
; P1_COMENT_E7: COMENT class E7h: the end of a scope.
P1_COMENT_E7:	dec	word ptr ds:[DEBUG_SCOPE_DEPTH]
	jmp	E5_END
; P1_COMENT_E8: COMENT class E8h: the source file of the lines that follow; index 0 is a new file, counted in
; MD_SOURCE_FILES.
P1_COMENT_E8:	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	cmp	si, word ptr ds:[RECORD_END]
	jae	@@2
	inc	word ptr [di+MD_SOURCE_FILES]
@@2:	mov	word ptr ds:[CURRENT_SOURCE_FILE], 1
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh
	ret
; P1_COMENT_SKIP: pass 1, a Borland COMENT class TLINK has nothing to do with.
P1_COMENT_SKIP:	ret
; P1_COMENT_EA: COMENT class EAh: two bytes about the compiler, kept for the module record.
P1_COMENT_EA:	lodsw
	mov	byte ptr [di+MD_COMPILER_FLAGS], al
	mov	byte ptr [di+MD_COMPILER_INFO], ah
	ret
; P1_COMENT_EB: COMENT class EBh: as E0h, for an external that the record names.
P1_COMENT_EB:	cmp	byte ptr ds:[MODULE_ORIGIN], 2
	je	@@6
	mov	ah, 0
	call	GET_NAME_DS
	mov	di, bx
	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	je	@@3
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	cmp	bx, 18h
	jb	@@2
	add	bx, word ptr ds:[MODULE_TYPE_BASE]
@@2:	jmp	@@4
@@3:	call	READ_TYPE_INDEX
	push	di
	and	di, 7
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>
	pop	di
@@4:	mov	word ptr es:[di+NM_DEBUG_TYPE], bx
	test	byte ptr ds:[MODULE_DEBUG_FLAGS], 2
	jne	E0_RETURN
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@5
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@5:	inc	si
	or	bx, bx
	je	@@6
	inc	word ptr ds:[MODULE_DEFINITION_COUNT]
	mov	di, word ptr es:[di]
	cmp	di, -1
	je	@@6
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	mov	word ptr es:[di+SY_DEFINED_FILE], bx
	or	bx, bx
	lodsw
	mov	word ptr es:[di+SY_DEFINED_LINE], ax
@@6:	ret
; P1_COMENT_EC: COMENT class ECh: as E1h, for a public that the record names.
P1_COMENT_EC:	mov	ah, 0
	call	GET_NAME_DS
	mov	di, word ptr es:[bx]
	cmp	di, -1
	je	@@6
	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	je	@@3
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	cmp	bx, 18h
	jb	@@2
	add	bx, word ptr ds:[MODULE_TYPE_BASE]
@@2:	jmp	@@4
@@3:	call	READ_TYPE_INDEX
@@4:	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	mov	word ptr es:[di+SY_DEBUG_TYPE], bx
	lodsb
	or	byte ptr es:[di+SY_DEBUG_FLAGS], al
	test	byte ptr ds:[MODULE_DEBUG_FLAGS], 2
	jne	@@6
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@5
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@5:	inc	si
	or	bx, bx
	je	@@6
	inc	word ptr ds:[MODULE_DEFINITION_COUNT]
	mov	word ptr es:[di+SY_DEFINED_FILE], bx
	lodsw
	mov	word ptr es:[di+SY_DEFINED_LINE], ax
@@6:	ret
; P1_COMENT_ED: COMENT class EDh: a C++ class (first byte 0), counted with its parents, or a list of overloaded
; functions, whose length goes to MD_OVERLOAD_COUNT.
P1_COMENT_ED:	lodsb
	and	al, al
	je	@@2
	lodsb
	cbw
	and	al, al
	jns	@@1
	sub	al, 80h
	mov	ah, al
	lodsb
@@1:	add	word ptr [di+MD_OVERLOAD_COUNT], ax
	ret
@@2:	mov	ax, word ptr ds:[DEBUG_SCOPE_DEPTH]
	or	word ptr ds:[HAS_SCOPE_CLASSES], ax
	cmp	byte ptr [si], 80h
	sbb	si, -2
	add	si, 2
	test	byte ptr ds:[MODULE_DEBUG_FLAGS], 2
	jne	@@4
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@3
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@3:	inc	si
@@4:	inc	si
	lodsb
	cbw
	and	al, al
	jns	@@5
	sub	al, 80h
	mov	ah, al
	lodsb
@@5:	add	word ptr [di+MD_PARENT_COUNT], ax
	inc	word ptr [di+MD_CLASS_COUNT]
	ret
; P1_COMENT_F8: COMENT class F8h: the function of a scope; here its name only goes in the hash table.
P1_COMENT_F8:	mov	ah, 0
	call	GET_NAME_DS
	ret
; P1_COMENT_F9: COMENT class F9h: the version of the module's debug records. For any but 3: warn "Debug information in
; module ... will be ignored" and skip them.
P1_COMENT_F9:	lodsw
	mov	byte ptr ds:[DEBUG_FORMAT_VERSION], al
	mov	byte ptr ds:[DEBUG_FORMAT_REVISION], ah
	cmp	al, 3
	je	@@1
	push	si
	push	di
	mov	si, word ptr ds:[MODULE_NAME]
	mov	di, MESSAGE_NAME_1
	call	TAKE_NAME
	mov	ds, TABLES_SEGMENT
	push	ds
	mov	ax, MESSAGE_NAME_1
	push	ax
	mov	cx, 4
	push	cx
	mov	ax, M_DEBUG_IGNORED
	push	ax
	call	WARNING
	pop	di
	pop	si
	or	byte ptr ds:[MODULE_DEBUG_FLAGS], 1
@@1:	mov	byte ptr ds:[DEBUG_VERSION_SEEN], 1
	ret
; P1_COMENT_FA: COMENT class FAh: a word for the module's record.
P1_COMENT_FA:	lodsw
	mov	word ptr ds:[MODULE_FA_WORD], ax
	ret
; P1_COMENT_EE: COMENT class EEh: the coverage offsets of a segment: the words and the records are counted.
; Skipped with /Z2.
P1_COMENT_EE:	cmp	byte ptr ds:[OPTION_Z2], 1
	je	@@2
	push	di
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	cmp	bx, 4000h
	jg	@@3
	call	MARK_DEBUG_SEGMENT
	mov	ax, word ptr ds:[RECORD_END]
	sub	ax, si
	shr	ax, 1
	pop	di
	add	word ptr [di+MD_COVERAGE_SIZE], ax
	inc	word ptr [di+MD_COVERAGE_COUNT]
@@2:	mov	si, word ptr ds:[RECORD_END]
	ret
@@3:	add	sp, 2
	call	FIND_DEBUG_SCOPE
	mov	ax, word ptr ds:[RECORD_END]
	sub	ax, si
	shr	ax, 1
	add	word ptr es:[di+DSC_COVERAGE_SIZE], ax
	inc	word ptr es:[di+DSC_COVERAGE_COUNT]
	jmp	@@2

; pass 1: the handlers of the COMENT classes E0h..F8h
PASS1_COMENT_CLASSES	dw	P1_COMENT_E0, P1_E1_START, P1_E2_START, P1_E3_START
	dw	P1_E4_START, P1_COMENT_E5, P1_COMENT_E6, P1_COMENT_E7
	dw	P1_COMENT_E8, P1_COMENT_SKIP, P1_COMENT_EA, P1_COMENT_EB
	dw	P1_COMENT_EC, P1_COMENT_ED, P1_COMENT_EE, P1_COMENT_SKIP
	dw	P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP
	dw	P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP
	dw	P1_COMENT_F8, P1_COMENT_F9, P1_COMENT_FA
; MARK_BITMAP_SEGMENTS: at the end of a module, set SG_MARK in each of the module's segment
; entries whose bit is set in the bitmap DEBUG_SEGMENT_BITMAP.
MARK_BITMAP_SEGMENTS:	mov	si, DEBUG_SEGMENT_BITMAP
	mov	cx, word ptr ds:[MODULE_DEBUG_SEGMENTS]
	mov	di, word ptr ds:[MODULE_SEGMENT_BASE]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	dx, word ptr ds:[SEGDEF_TABLE_END]
	mov	ax, 1
@@1:	test	word ptr [si], ax
	je	@@2
	mov	byte ptr es:[di+SG_MARK], 1
@@2:	shl	ax, 1
	jb	@@4
@@3:	add	di, size SEGMENT_ENTRY
	cmp	di, dx
	jb	@@1
	ret
@@4:	rcl	ax, 1
	inc	si
	inc	si
	jmp	@@3
; QUALIFY_LOCAL_NAME: make the counted name at SI module-local: two bytes longer, the
; module number ([CURRENT_MODULE_NUMBER]) in front.
QUALIFY_LOCAL_NAME:	mov	al, byte ptr [si]
	add	al, 2
	sub	si, 2
	mov	byte ptr [si], al
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]
	mov	word ptr [si+1], ax
	ret
; THEADR_START: THEADR and LHEADR, pass 1: a new module begins; the offset for the messages counts from here.
THEADR_START:
ifdef	IDE
	OUTCALL	NO_ACTION
endif
	mov	word ptr ds:[MODULE_RECORD_POS], 0
	mov	word ptr ds:[MODULE_RECORD_POS+2], 0
THEADR:	cmp	byte ptr ds:[MODULE_NESTING], 0
	je	@@1
	mov	si, word ptr ds:[RECORD_END]
	jmp	LEAVE_REST_OF_RECORD
@@1:	dec	byte ptr ds:[MODULE_NESTING]
	mov	byte ptr ds:[DEBUG_VERSION_SEEN], 0
	mov	byte ptr ds:[DEBUG_VERSION_ASSUMED], 0
	mov	word ptr ds:[LAST_NEEDED_SEGMENT], 0
	mov	word ptr ds:[SEGDEF_COUNT], 0
	mov	word ptr ds:[LNAMES_TABLE_END], 0
	mov	ah, 40h
	cmp	byte ptr ds:[MODULE_ORIGIN], 1
	jae	@@9
	mov	word ptr ds:[MODULE_LIBRARY_PAGE], 0
	cmp	word ptr [si], 4101h
	jne	@@10
	push	ax
	push	cx
	push	si
	push	di
	mov	word ptr ds:[MODULE_NAME_BUFFER], 4101h
	push	ds
	pop	es
	mov	bx, INPUT_FILE_NAME
	mov	si, bx
@@2:	cmp	byte ptr [bx], 3Ah
	je	@@3
	cmp	byte ptr [bx], 5Ch
	je	@@3
	cmp	byte ptr [bx], 2Fh
	jne	@@4
@@3:	lea	si, [bx+1]
@@4:	cmp	byte ptr [bx], 0
	je	@@5
	inc	bx
	jmp	@@2
@@5:	mov	cx, bx
	sub	cx, si
	je	@@8
@@6:	dec	bx
	cmp	bx, si
	jb	@@7
	cmp	byte ptr [bx], 2Eh
	jne	@@6
	mov	cx, bx
	sub	cx, si
@@7:	mov	di, MODULE_NAME_BUFFER
	cld
	mov	al, cl
	stosb
	rep	movsb
@@8:	push	es
	pop	ds
	mov	si, MODULE_NAME_BUFFER
	call	GET_NAME_DS
	pop	di
	pop	si
	pop	cx
	pop	ax
	add	si, 2
	jmp	@@11
@@9:	mov	ax, si
	sub	ax, INPUT_BUFFER+3
	sbb	dx, dx
	add	ax, word ptr ds:[BUFFER_FILE_POS]
	adc	dx, word ptr ds:[BUFFER_FILE_POS+2]
	div	word ptr ds:[LIBRARY_PAGE_SIZE]
	mov	word ptr ds:[MODULE_LIBRARY_PAGE], ax
	mov	ah, 40h
@@10:	call	GET_NAME_DS
@@11:	push	ds
	pop	es
	mov	di, MODULE_NAME
	mov	ax, bx
	stosw
	mov	ax, word ptr ds:[SEGDEF_TABLE_END]
	stosw
	mov	ax, word ptr ds:[EXTERN_TABLE_END]
	stosw
	mov	ax, word ptr ds:[MODULE_GROUPS_END]
	stosw
	mov	ax, word ptr ds:[DEBUG_SCOPE_TABLE_END]
	stosw
	xor	ax, ax
	cmp	byte ptr ds:[MODULE_ORIGIN], 2
	jne	@@12
	inc	ax
@@12:	stosw
	inc	di
	inc	di
	xor	ax, ax
	mov	cx, 3Eh
	rep	stosb
	mov	word ptr ds:[DEBUG_SCOPE_DEPTH], ax
	mov	di, DEBUG_SEGMENT_BITMAP
	mov	cx, 40h
	rep	stosw
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh
	mov	word ptr ds:[CURRENT_SOURCE_FILE], 0FFFFh
	mov	word ptr ds:[LOCAL_SYMBOL_COUNT], 0
	mov	word ptr ds:[HAS_SCOPE_CLASSES], 0
	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	jne	@@13
	mov	ax, word ptr ds:[SHARED_TYPE_START]
	mov	word ptr ds:[MODULE_TYPE_START], ax
	mov	ax, word ptr ds:[LAST_TYPE_REF]
	mov	word ptr ds:[MODULE_TYPE_REF_START], ax
	inc	word ptr ds:[MODULE_TYPE_REF_START]
	mov	word ptr ds:[MODULE_TYPE_REF_COUNT], 0
	mov	ax, word ptr ds:[SHARED_MEMBER_COUNT]
	mov	word ptr ds:[MODULE_MEMBER_START], ax
	mov	word ptr ds:[MODULE_LIST_COUNT], 0
@@13:	jmp	LEAVE_REST_OF_RECORD
; COMENT: pass 1, COMENT (88h): Microsoft and Borland comment classes.
COMENT:	lodsw
	cmp	byte ptr ds:[PASS_TWO_FLAG], 0
	jne	@@1
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@1
	mov	byte ptr ds:[LAST_COMENT_CLASS], ah
	cmp	ah, 0A0h
	jne	@@1
	call	COMENT_A0
	jmp	@@15
@@1:	mov	dx, offset LIB_EXTENSION
	or	ah, ah
	je	@@7
	cmp	ah, 0A1h
	je	@@8
	cmp	ah, 9Fh
	je	@@9
	xor	dx, dx
	cmp	ah, 0B4h
	je	@@9
ifndef	IDE
	cmp	byte ptr ds:[HONOR_DOSSEG], 1
	jne	@@2
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1
	je	@@2
	cmp	ah, 9Eh
	je	@@6
endif
@@2:	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0
	je	@@5
	test	byte ptr ds:[MODULE_DEBUG_FLAGS], 1
	jne	@@5
	mov	bl, ah
	xor	bh, bh
	sub	bx, 0E0h
	jl	@@5
	cmp	ah, 0F9h
	je	@@3
	cmp	byte ptr ds:[DEBUG_VERSION_SEEN], 0
	jne	@@3
	cmp	byte ptr ds:[DEBUG_VERSION_ASSUMED], 0
	jne	@@3
	or	byte ptr ds:[MODULE_DEBUG_FLAGS], 2
@@3:	cmp	bx, 1Bh
	jae	@@5
	mov	byte ptr ds:[MODULE_DEBUG_KIND], 4
	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	jne	@@4
	test	byte ptr ds:[MODULE_DEBUG_FLAGS], 2
	je	@@4
	or	byte ptr ds:[MODULE_DEBUG_FLAGS], 1
	jmp	@@5
@@4:	mov	di, MODULE_NAME
	shl	bx, 1
	call	word ptr cs:PASS1_COMENT_CLASSES[bx]
@@5:	jmp	@@15
ifndef	IDE
@@6:	mov	byte ptr ds:[DOSSEG_ORDER], 1
	jmp	@@15
endif
@@7:	jmp	@@15
@@8:	or	byte ptr ds:[MODULE_NEW_OMF_FLAG], 1
	jmp	@@15
@@9:	cmp	byte ptr ds:[NO_DEFAULT_LIBRARIES], 1
	je	@@5
	cmp	word ptr ds:[DEFAULT_LIB_SLOTS_LEFT], 0
	je	@@5
	mov	di, word ptr ds:[DEFAULT_LIB_NAMES_FREE]
	push	ds
	pop	es
	inc	di
	inc	di
	mov	cx, word ptr ds:[RECORD_END]
	sub	cx, si
	xor	bl, bl
@@10:	lodsb
ifdef	IDE
	cmp	al, 61h
else
	cmp	al, 41h
endif
	jb	@@11
ifdef	IDE
	cmp	al, 7Ah
else
	cmp	al, 5Ah
endif
	ja	@@11
ifdef	IDE
	sub	al, 20h
else
	add	al, 20h
endif
@@11:	cmp	di, word ptr ds:[DEFAULT_LIB_NAMES_END]
	jae	@@15
	stosb
	cmp	al, 5Ch
	je	@@12
	cmp	al, 3Ah
	je	@@12
	cmp	al, 2Fh
	je	@@12
	cmp	al, 2Eh
	jne	@@13
	mov	bl, 1
	jmp	@@13
@@12:	xor	bl, bl
@@13:	loop	@@10
	and	dx, dx
	je	@@14
	and	bl, bl
	jne	@@14
	lea	ax, [di+4]
	cmp	ax, word ptr ds:[DEFAULT_LIB_NAMES_END]
	jae	@@15
	mov	si, dx
	push	ds
	push	cs
	pop	ds
	movsw
	movsw
	pop	ds
@@14:	cmp	di, word ptr ds:[DEFAULT_LIB_NAMES_END]
	jae	@@15
	sub	al, al
	stosb
	mov	cx, di
	mov	di, word ptr ds:[DEFAULT_LIB_NAMES_FREE]
	inc	di
	inc	di
	sub	cx, di
	push	ds
	mov	si, OBJ_FILE_LIST
	call	FILE_IN_LIST
	pop	ds
	jb	@@15
	push	ds
	mov	si, LIBRARY_LIST
	call	FILE_IN_LIST
	pop	ds
	jb	@@15
	add	di, cx
	xchg	word ptr ds:[DEFAULT_LIB_NAMES_FREE], di
ifndef	IDE
	push	si
	mov	si, word ptr ds:[FILE_LIST_TAIL]
	mov	word ptr [si], di
	mov	word ptr ds:[FILE_LIST_TAIL], di
	mov	word ptr [di], 0
	pop	si
endif
	dec	word ptr ds:[DEFAULT_LIB_SLOTS_LEFT]
@@15:	jmp	LEAVE_REST_OF_RECORD
; FILE_IN_LIST: CF set when the file name at ES:DI, CX bytes, is in the list whose head is at SI.
FILE_IN_LIST:	mov	si, word ptr [si]
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]
	mov	ds, word ptr [bx]
@@1:	cmp	si, 0
	je	@@2
	push	word ptr [si]
	push	di
	push	cx
	inc	si
	inc	si
	repe	cmpsb
	pop	cx
	pop	di
	pop	si
	jne	@@1
	stc
	ret
@@2:	clc
	ret
; MODEND: pass 1, MODEND (8Ah): the end of a module, and its start address.
MODEND:	inc	byte ptr ds:[MODULE_NESTING]
	mov	bx, word ptr ds:[HANDLER_SLOT_BEFORE]
	cmp	bx, offset PASS1_RECORDS+80h	; THEADR
	jne	@@1
	mov	bx, word ptr ds:[PREVIOUS_HANDLER_SLOT]
	cmp	bx, offset PASS1_RECORDS+88h	; COMENT
	jne	@@1
	cmp	byte ptr ds:[LAST_COMENT_CLASS], 0A0h
	jne	@@1
	jmp	@@14
@@1:	mov	al, byte ptr [si]
	cmp	al, 0C1h
	jne	@@2
	cmp	word ptr ds:[START_MODULE], -1
	jne	@@2
	mov	di, word ptr ds:[CURRENT_MODULE_NUMBER]
	mov	word ptr ds:[START_MODULE], di
ifndef	IDE
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1
	jne	@@2
	inc	si
	call	DECODE_START
	mov	word ptr ds:[COM_ENTRY_OFFSET], cx
endif
@@2:	mov	ax, word ptr ds:[SEGDEF_COUNT]
	cmp	byte ptr ds:[TRIM_MODULE_SEGMENTS], 1
	jne	@@3
	cmp	ax, word ptr ds:[LAST_NEEDED_SEGMENT]
	jbe	@@3
	sub	ax, word ptr ds:[LAST_NEEDED_SEGMENT]
	nop
	mov	ah, size SEGMENT_ENTRY
	mul	ah
	nop
	sub	word ptr ds:[SEGDEF_TABLE_END], ax
	sub	word ptr ds:[SEGMENT_TABLE_END], ax
	mov	ax, word ptr ds:[LAST_NEEDED_SEGMENT]
@@3:	mov	word ptr ds:[MODULE_SEGMENT_COUNT], ax
	mov	bl, byte ptr ds:[MODULE_DEBUG_KIND]
	and	bx, 0FFh
	je	@@5
	cmp	word ptr ds:[HAS_SCOPE_CLASSES], 0
	je	@@4
	or	byte ptr ds:[MODULE_COMPILE_FLAGS], 80h
@@4:	mov	ax, word ptr ds:[MODULE_DEBUG_SEGMENTS]
	and	ax, ax
	je	@@5
	push	bx
	call	MARK_BITMAP_SEGMENTS
	pop	bx
@@5:	mov	ax, word ptr ds:[LOCAL_SYMBOL_COUNT]
	cmp	ax, word ptr ds:[MAX_MODULE_LOCALS]
	jbe	@@6
	mov	word ptr ds:[MAX_MODULE_LOCALS], ax
@@6:	mov	ax, word ptr ds:[MODULE_COVERAGE_SIZE]
	cmp	ax, word ptr ds:[MAX_COVERAGE_OFFSETS]
	jbe	@@7
	mov	word ptr ds:[MAX_COVERAGE_OFFSETS], ax
@@7:	mov	ax, word ptr ds:[MODULE_COVERAGE_COUNT]
	cmp	ax, word ptr ds:[MAX_COVERAGE_RECORDS]
	jbe	@@8
	mov	word ptr ds:[MAX_COVERAGE_RECORDS], ax
@@8:	cmp	byte ptr ds:[SHARE_DEBUG_TYPES], 1
	je	@@9
	mov	ax, word ptr ds:[MODULE_TYPE_COUNT]
	add	word ptr ds:[MODULE_TYPE_BASE], ax
@@9:	mov	cx, word ptr cs:MODULE_ENTRY_SIZES[bx]
	push	bx
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]
	add	di, cx
	jae	@@10
	call	FAIL_TABLE_LIMIT
@@10:	cmp	di, word ptr [bx]
	jbe	@@11
	call	POOL_ALLOC_CHAIN
	pop	bx
	jae	@@12
	call	FAIL_TABLE_LIMIT
@@11:	xchg	word ptr [bx+PL_FREE], di
	pop	bx
@@12:	mov	word ptr ds:[LAST_MODULE_ENTRY], di
	mov	si, di
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	lea	si, [si+MODULE_POOLS]
	mov	si, word ptr [si+PL_FREE]
	mov	word ptr ds:[CURRENT_MODULE_NUMBER], si
	add	si, size MODULE_ENTRY
	cmp	si, -80h
	jbe	@@13
	and	si, 3
	inc	si
	mov	word ptr ds:[CURRENT_MODULE_NUMBER], si
	mov	si, di
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	lea	si, [si+MODULE_POOLS]
	push	bx
	mov	bx, MODULE_POOLS
	call	CLOSE_POOL
	pop	bx
@@13:	mov	si, MODULE_NAME
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
@@14:	cmp	byte ptr ds:[MODULE_ORIGIN], 0
	je	@@17
	mov	si, word ptr ds:[RECORD_END]
	inc	si
	push	ds
	pop	es
@@15:	mov	cx, word ptr ds:[INPUT_BUFFER_END]
	sub	cx, si
	cmp	cx, 2
	jae	@@16
	call	READ_MORE_INPUT
	jmp	@@15
@@16:	sub	ax, ax
	mov	di, si
	shr	cx, 1
	repe	scasw
	mov	si, di
	je	@@15
	dec	si
	dec	si
	cmp	byte ptr [si], 1
	adc	si, ax
	call	PACK_TYPE_REFS
	jmp	NEXT_RECORD
@@17:	call	PACK_TYPE_REFS
	ret
; MAKE_SYMBOL: a new symbol entry ([SYMBOL_ENTRY_SIZE] bytes) at ES:DI from the symbol pool
; ([SYMBOL_POOL_CURRENT], chained on when full; else GOTO_TABLES_FULL), cleared but for
; SY_STUB_OFFSET and SY_NEXT_IN_SEGMENT (FFFFh), and kept in LAST_SYMBOL.
MAKE_SYMBOL:	push	ax
	push	cx
	mov	cx, word ptr ds:[SYMBOL_ENTRY_SIZE]
	push	bx
	mov	bx, word ptr ds:[SYMBOL_POOL_CURRENT]
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]
	add	di, cx
	jae	@@1
	jmp	@@3
@@1:	cmp	di, word ptr [bx]
	ja	@@3
	xchg	word ptr [bx+PL_FREE], di
	pop	bx
@@2:	mov	word ptr ds:[LAST_SYMBOL], di
	push	di
	mov	al, 0
	cld
	rep	stosb
	pop	di
	dec	word ptr es:[di+SY_STUB_OFFSET]
	dec	word ptr es:[di+SY_NEXT_IN_SEGMENT]
	pop	cx
	pop	ax
	ret
@@3:	call	POOL_ALLOC_CHAIN
	pop	bx
	jae	@@2
	jmp	GOTO_TABLES_FULL
; ADDEXTERN: give the name at ES:BX a symbol if it has none (flags DL), and append the
; symbol to the module's list of externals (EXTERN_TABLE_SEG).
ADDEXTERN:	mov	ax, word ptr es:[bx]
	cmp	ax, 0FFFFh
	jne	@@1
	call	MAKE_SYMBOL
	or	byte ptr es:[di+SY_FLAGS], dl
	mov	word ptr es:[di+SY_NAME], bx
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]
	mov	word ptr es:[di+SY_MODULE], ax
	xchg	ax, di
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	word ptr es:[bx], ax
@@1:	TOUCHTAB	<EXTERN_TABLE_SEG>
	les	di, dword ptr ds:[EXTERN_TABLE_END]
	add	di, 2
	cmp	di, word ptr ds:[EXTERN_TABLE_LIMIT]
	jbe	@@2
	mov	di, 2
	push	di
	mov	di, EXTERN_TABLE_LIMIT
	call	ALLOC_FROM_POOL
	jae	@@3
	call	FAIL_TABLE_LIMIT
@@2:	xchg	word ptr ds:[EXTERN_TABLE_END], di
@@3:	mov	word ptr ds:[EXTERN_LIST_TAIL], di
	mov	word ptr es:[di], ax
	ret
; P1_EXTDEF_NAMES: the names of an EXTDEF or LEXTDEF record (DL: their flags).
P1_EXTDEF_NAMES:	mov	bx, word ptr ds:[LAST_EXTERN_NAME]
	or	dl, 10h
	jmp	@@3
@@1:	test	dl, 4
	je	@@2
	call	QUALIFY_LOCAL_NAME
@@2:	mov	ah, 0
	call	GET_NAME_DS
	call	ADDEXTERN
	cmp	byte ptr [si], 80h
	sbb	si, -2
@@3:	cmp	si, word ptr ds:[RECORD_END]
	jb	@@1
	mov	word ptr ds:[LAST_EXTERN_NAME], bx
	jmp	LEAVE_REST_OF_RECORD
; EXTDEF: pass 1, EXTDEF (8Ch): external names.
EXTDEF:	mov	dl, 0
	jmp	P1_EXTDEF_NAMES
; LEXTDEF: pass 1, LEXTDEF (B4h): module-local external names.
LEXTDEF:	mov	dl, 4
	jmp	P1_EXTDEF_NAMES
; READ_PUBDEF_BASE: skip a PUBDEF's group index and read its segment index. Returns in AX
; the segment's 10-byte entry (MODULE_SEGMENT_BASE + 10*(index-1), an 8-bit multiply) with DL 0,
; raising LAST_NEEDED_SEGMENT to the index; for index 0 (absolute base) DL 2 and AX 0 (the frame
; word is read and discarded); FFFFh for an index above 4000h.
READ_PUBDEF_BASE:	cmp	byte ptr [si], 80h
	sbb	si, -2
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	or	bx, bx
	jne	@@2
	mov	dl, 2
	lodsw
	sub	ax, ax
	jmp	@@4
@@2:	mov	dl, 0
	cmp	bx, 4000h
	jg	@@5
	cmp	bx, word ptr ds:[LAST_NEEDED_SEGMENT]
	jbe	@@3
	mov	word ptr ds:[LAST_NEEDED_SEGMENT], bx
@@3:	dec	bx
	xchg	ax, bx
	mov	ah, size SEGMENT_ENTRY
	mul	ah
	xchg	ax, bx
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]
	xchg	ax, bx
@@4:	ret
@@5:	mov	ax, 0FFFFh
	jmp	@@4
; SYMBOL_MODULE_OF_NAME: for the name entry BX, the module that defines its symbol (SY_MODULE), in SI
; (DEF_PUBLIC, for the duplicate message).
SYMBOL_MODULE_OF_NAME:	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	si, word ptr es:[bx]
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>
	pop	si
	mov	si, word ptr es:[si+SY_MODULE]
	ret
; DEF_PUBLIC: define the public name at ES:BX from PUBDEF_BASE_SEGMENT, PUBLIC_OFFSET and
; PUBLIC_FLAGS, in a new symbol or over an external or a not yet allocated communal; a public of an
; overlay-class segment is chained on its SG_PUBLICS. A second definition is an error ("%s defined
; in module %s is duplicated"); in a library module (MODULE_ORIGIN 2) it is ignored, or a warning
; with /d.
DEF_PUBLIC:	cmp	word ptr es:[bx], -1
	je	@@1
	jmp	@@6
@@1:	call	MAKE_SYMBOL
@@2:	mov	word ptr ds:[LAST_SYMBOL], di
	mov	ax, word ptr ds:[PUBDEF_BASE_SEGMENT]
	mov	word ptr es:[di], ax
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]
	mov	word ptr es:[di+SY_MODULE], ax
	mov	ax, word ptr ds:[PUBLIC_OFFSET]
	mov	word ptr es:[di+SY_OFFSET], ax
ifndef	IDE
	mov	ax, word ptr ds:[PUBLIC_OFFSET+2]
	mov	word ptr es:[di+SY_OFFSET+2], ax
endif
	mov	word ptr es:[di+SY_NAME], bx
	mov	al, byte ptr ds:[PUBLIC_FLAGS]
	mov	byte ptr es:[di+SY_FLAGS], al
	test	al, 2
	je	@@3
	mov	byte ptr es:[di+SY_DEBUG_FLAGS], 5
@@3:	mov	dx, 0FFFFh
	push	bx
	test	al, 2
	jne	@@4
	mov	bx, word ptr ds:[PUBDEF_BASE_SEGMENT]
	mov	cx, word ptr ds:[OVERLAY_CLASS_NAME]
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	cmp	cx, word ptr es:[bx+SD_CLASS]
	jne	@@4
	mov	dx, di
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	xchg	word ptr es:[bx+SG_PUBLICS], dx
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	mov	word ptr es:[di+SY_NEXT_IN_SEGMENT], dx
@@4:	pop	bx
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	word ptr es:[bx], di
@@5:	ret
@@6:	mov	di, word ptr es:[bx]
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	test	byte ptr es:[di+SY_FLAGS], SYF_COMMUNAL or SYF_EXTERNAL
	je	@@8
	test	byte ptr es:[di+SY_FLAGS], SYF_EXTERNAL
	je	@@7
	jmp	@@2
@@7:	cmp	word ptr es:[di], -2
	jb	@@8
	jmp	@@2
@@8:	cmp	byte ptr ds:[MODULE_ORIGIN], 1
	jbe	@@9
	cmp	byte ptr ds:[WARN_DUPLICATE_SYMBOLS], 1
	jne	@@5
@@9:	push	si
	push	di
	push	bx
	push	di
	push	ax
	push	dx
	push	bx
	call	SYMBOL_MODULE_OF_NAME
	mov	bx, si
	pop	si
	push	bx
	mov	di, MESSAGE_NAME_1
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>
	pop	si
	cmp	byte ptr es:[si+NM_TEXT], 40h
	je	@@10
	call	TAKE_NAME
	jmp	@@11
@@10:	call	UNMANGLE_NAME
@@11:	pop	si
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	and	si, -2
	cmp	si, word ptr ds:[CURRENT_MODULE_NUMBER]
	je	@@13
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
	push	ds
	mov	ax, MESSAGE_NAME_2
	push	ax
	push	ds
	mov	ax, MESSAGE_NAME_1
	push	ax
	mov	cx, 8
	push	cx
	cmp	byte ptr ds:[MODULE_ORIGIN], 2
	je	@@12
	mov	ax, M_DUPLICATE_IN_MODULE
	push	ax
	call	ERROR
	jmp	@@15
@@12:	mov	ax, M_W_DUPLICATE_IN_MODULE
	push	ax
	call	WARNING
	jmp	@@15
@@13:	push	ds
	mov	ax, MESSAGE_NAME_1
	push	ax
	mov	cx, 4
	push	cx
	cmp	byte ptr ds:[MODULE_ORIGIN], 2
	je	@@14
	mov	ax, M_DUPLICATE
	push	ax
	call	ERROR
	jmp	@@15
@@14:	mov	ax, M_W_DUPLICATE
	push	ax
	call	WARNING
@@15:	pop	dx
	pop	ax
	pop	di
	pop	bx
	pop	di
	pop	si
	jmp	@@5
; P1_PUBDEF_NAMES: the names of a PUBDEF or LPUBDEF record (AL: flags, 4 local): the base
; (READ_PUBDEF_BASE), then DEF_PUBLIC for each name and offset, unless the base index was above
; 4000h. For a DLL a public WEP is defined as __WEP unless PUBDEF_ALIAS_COUNT is FFh.
P1_PUBDEF_NAMES:	mov	byte ptr ds:[PUBLIC_FLAGS], al
	call	READ_PUBDEF_BASE
	or	byte ptr ds:[PUBLIC_FLAGS], dl
	mov	word ptr ds:[PUBDEF_BASE_SEGMENT], ax
	jmp	@@6
@@1:	test	byte ptr ds:[PUBLIC_FLAGS], 4
	je	@@2
	call	QUALIFY_LOCAL_NAME
@@2:	mov	ah, 0
	call	GET_NAME_DS
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3
	jne	@@4
	cmp	bx, word ptr ds:[WEP_NAME]
	jne	@@4
	cmp	byte ptr ds:[PUBDEF_ALIAS_COUNT], 0FFh
	je	@@3
	mov	bx, word ptr ds:[UNDERSCORE_WEP_NAME]
	jmp	@@4
@@3:	inc	byte ptr ds:[PUBDEF_ALIAS_COUNT]
@@4:	push	bx
	lodsw
	mov	word ptr ds:[PUBLIC_OFFSET], ax
ifndef	IDE
	xor	ax, ax
	cmp	ax, word ptr ds:[RECORD_IS_32BIT]
	je	@@5
	lodsw
@@5:	mov	word ptr ds:[PUBLIC_OFFSET+2], ax
endif
	cmp	byte ptr [si], 80h
	sbb	si, -2
	pop	bx
	cmp	word ptr ds:[PUBDEF_BASE_SEGMENT], -1
	je	@@6
	call	DEF_PUBLIC
@@6:	cmp	si, word ptr ds:[RECORD_END]
	jb	@@1
	jmp	LEAVE_REST_OF_RECORD
; PUBDEF: pass 1, PUBDEF (90h): public names.
PUBDEF:	sub	ax, ax
	jmp	P1_PUBDEF_NAMES
; LPUBDEF_1: pass 1, LPUBDEF (B6h, and 92h): module-local public names.
LPUBDEF_1:	mov	ax, 4
	jmp	P1_PUBDEF_NAMES
; MARK_DEBUG_SEGMENT: set the bit of segment index BX (from 1) in DEBUG_SEGMENT_BITMAP, the
; module's segments that have debug information (counting new ones in [MODULE_DEBUG_SEGMENTS]).
MARK_DEBUG_SEGMENT:	push	si
	dec	bx
	cmp	bx, 400h
	jae	@@2
	mov	si, bx
	and	si, 7
	shr	bx, 1
	shr	bx, 1
	shr	bx, 1
	mov	al, byte ptr cs:BIT_MASKS[si]
	test	byte ptr [bx+DEBUG_SEGMENT_BITMAP], al
	jne	@@1
	inc	word ptr ds:[MODULE_DEBUG_SEGMENTS]
	or	byte ptr [bx+DEBUG_SEGMENT_BITMAP], al
@@1:	pop	si
	ret
@@2:	call	CORRUPT_OBJECT
; BIT_MASKS: the eight single-bit masks, 1 to 80h.
BIT_MASKS	db	1, 2, 4, 8, 10h, ' @', 80h
; LINNUM: pass 1, LINNUM (94h): count the lines and the correlation, and the source file when there is a new one.
LINNUM:	cmp	byte ptr [si], 80h
	sbb	si, -2
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0
	je	@@5
	cmp	bx, 4000h
	jg	@@6
	cmp	bx, word ptr ds:[LAST_LINNUM_SEGMENT]
	je	@@3
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], bx
	inc	word ptr ds:[MODULE_CORRELATIONS]
	mov	ax, word ptr ds:[MODULE_CORRELATIONS]
	cmp	ax, word ptr ds:[MAX_MODULE_CORRELATIONS]
	jbe	@@2
	mov	word ptr ds:[MAX_MODULE_CORRELATIONS], ax
@@2:	call	MARK_DEBUG_SEGMENT
@@3:	cmp	word ptr ds:[CURRENT_SOURCE_FILE], -1
	jne	@@4
	inc	word ptr ds:[MODULE_SOURCE_FILES]
	mov	word ptr ds:[CURRENT_SOURCE_FILE], 0
@@4:	mov	ax, word ptr ds:[RECORD_END]
	sub	ax, si
	shr	ax, 1
	shr	ax, 1
	add	word ptr ds:[MODULE_LINE_COUNT], ax
	cmp	byte ptr ds:[MODULE_DEBUG_KIND], 0
	jne	@@5
	mov	byte ptr ds:[MODULE_DEBUG_KIND], 2
@@5:	jmp	LEAVE_REST_OF_RECORD
@@6:	call	FIND_DEBUG_SCOPE
	cmp	word ptr ds:[CURRENT_SOURCE_FILE], -1
	jne	@@7
	inc	word ptr es:[di+DSC_SOURCE_COUNT]
	mov	word ptr ds:[CURRENT_SOURCE_FILE], 0
@@7:	mov	ax, word ptr ds:[RECORD_END]
	sub	ax, si
	shr	ax, 1
	shr	ax, 1
	add	word ptr es:[di+DSC_LINE_COUNT], ax
	cmp	byte ptr es:[di+DSC_DEBUG_KIND], 0
	jne	@@8
	mov	byte ptr es:[di+DSC_DEBUG_KIND], 2
@@8:	inc	word ptr es:[di+DSC_CORREL_COUNT]
	jmp	LEAVE_REST_OF_RECORD
; LNAMES: pass 1, LNAMES (96h): segment, class and group names.
LNAMES:	jmp	@@3
@@1:	mov	ah, 80h
	call	GET_NAME_DS
	mov	di, 2
	push	di
	mov	di, LNAMES_TABLE_END-2
	call	ALLOC_FROM_POOL
	jae	@@2
	call	FAIL_TABLE_LIMIT
@@2:	mov	word ptr es:[di], bx
@@3:	cmp	si, word ptr ds:[RECORD_END]
	jb	@@1
	jmp	LEAVE_REST_OF_RECORD
; NUMBER_NAME_AND_CLASS: store the name entries BX and DX at ES:DI, giving each name the next
; number (NAME_NUMBER_COUNTER) the first time it is stored; the first segment _TEXT of class CODE is
; kept in DOSSEG_PADDED_SEGMENT.
NUMBER_NAME_AND_CLASS:	mov	word ptr es:[di+SD_NAME], bx
	mov	word ptr es:[di+SD_CLASS], dx
ifndef	IDE
	cmp	word ptr ds:[DOSSEG_PADDED_SEGMENT], -1
	jne	@@1
	cmp	bx, word ptr ds:[TEXT_NAME]
	jne	@@1
	cmp	dx, word ptr ds:[CODE_NAME]
	jne	@@1
	mov	word ptr ds:[DOSSEG_PADDED_SEGMENT], di
endif
@@1:	mov	ax, word ptr ds:[NAME_NUMBER_COUNTER]
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	cmp	word ptr es:[bx], -1
	jne	@@2
	inc	ax
	mov	word ptr es:[bx], ax
@@2:	xchg	bx, dx
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	cmp	word ptr es:[bx], -1
	jne	@@3
	inc	ax
	mov	word ptr es:[bx], ax
@@3:	mov	word ptr ds:[NAME_NUMBER_COUNTER], ax
	ret
; SEGDEF: pass 1, SEGDEF (98h): a new segment entry with module, ACBP, the frame of an absolute
; segment, length and names (NUMBER_NAME_AND_CLASS). Under the overlay option a noted class, or a class
; ending in CODE for an FFFEh entry, becomes OVERLAY_CLASS_NAME. A segment that is not empty BSS/STACK
; sets LAST_NEEDED_SEGMENT. Alignment 6 or 7 is fatal (M_BAD_SEGMENT_DEF).
SEGDEF:	call	ALLOCATE_SEGMENT
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]
	mov	word ptr es:[di+SD_MODULE], ax
	lodsb
	mov	byte ptr es:[di+SD_ACBP], al
	cmp	al, 0C0h
	jb	@@1
	jmp	@@13
@@1:	test	al, 0E0h
	jne	@@2
	lodsw
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	word ptr es:[di+SG_FRAME], ax
	inc	si
@@2:	lodsw
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	word ptr es:[di+SD_LENGTH], ax
	xchg	ax, cx
	mov	ax, 2
	and	al, byte ptr es:[di+SD_ACBP]
	shr	ax, 1
	cmp	word ptr ds:[RECORD_IS_32BIT], 0
	je	@@3
	lodsw
@@3:	or	cl, al
	mov	byte ptr es:[di+SD_LENGTH_HI], al
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@4
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@4:	inc	si
	dec	bx
	shl	bx, 1
	mov	dx, bx
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@5
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@5:	inc	si
	dec	bx
	shl	bx, 1
	LOADTAB	es, <LNAMES_TABLE_SEG>
	mov	bx, word ptr es:[bx]
	xchg	dx, bx
	mov	bx, word ptr es:[bx]
	mov	ax, word ptr ds:[SEGDEF_COUNT]
	inc	ax
	mov	word ptr ds:[SEGDEF_COUNT], ax
	or	cx, cx
	jne	@@6
	cmp	dx, word ptr ds:[BSS_NAME]
	je	@@7
	cmp	dx, word ptr ds:[STACK_NAME]
	je	@@7
@@6:	mov	word ptr ds:[LAST_NEEDED_SEGMENT], ax
@@7:	push	si
	push	di
	cmp	word ptr ds:[OVERLAY_OPTION_ON], 1
	jne	@@12
	xor	di, di
@@8:	cmp	di, word ptr ds:[NAME_WORD_TABLE_END]
	jae	@@12
	LOADTAB	es, <NAME_WORD_TABLE_SEG>
	cmp	word ptr es:[di], -2
	je	@@10
	cmp	dx, word ptr es:[di]
	je	@@11
@@9:	inc	di
	inc	di
	jmp	@@8
@@10:	mov	si, dx
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>
	pop	si
	mov	al, byte ptr es:[si+NM_LENGTH]
	and	ax, 3Fh
	cmp	ax, 4
	jb	@@9
	add	si, ax
	cmp	word ptr es:[si-1], 4F43h
	jne	@@9
	cmp	word ptr es:[si+1], 4544h
	jne	@@9
@@11:	mov	dx, word ptr ds:[OVERLAY_CLASS_NAME]
@@12:	pop	di
	pop	si
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	call	NUMBER_NAME_AND_CLASS
	jmp	LEAVE_REST_OF_RECORD
@@13:	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	xor	ax, ax
	push	ax
	mov	ax, M_BAD_SEGMENT_DEF
	push	ax
	call	FATAL
; ADD_GROUP_SEGMENT: a GRPDEF member; a bad one is fatal ("Illegal group definition").
ADD_GROUP_SEGMENT:	or	bx, bx
	je	@@2
	dec	bx
	xchg	ax, bx
	mov	ah, size SEGMENT_ENTRY
	mul	ah
	xchg	ax, bx
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	cmp	word ptr es:[bx+SG_FRAME], -1
	jne	@@2
	mov	word ptr es:[bx+SG_FRAME], dx
	cmp	cx, -1
	jne	@@1
	mov	cx, bx
@@1:	ret
@@2:	mov	si, dx
	mov	di, MESSAGE_NAME_1
	call	TAKE_NAME
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	push	ds
	mov	ax, MESSAGE_NAME_1
	push	ax
	mov	cx, 4
	push	cx
	mov	ax, M_BAD_GROUP_DEF
	push	ax
	call	FATAL
; GRPDEF: pass 1, GRPDEF (9Ah): a GRPDEF_ENTRY for the group, and its name in each of its segments (ADD_GROUP_SEGMENT).
GRPDEF:	mov	byte ptr ds:[GRPDEF_FIRST_SEGMENT], 1
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	dec	bx
	shl	bx, 1
	LOADTAB	es, <LNAMES_TABLE_SEG>
	mov	dx, word ptr es:[bx]
	mov	di, 4
	push	di
	mov	di, MODULE_GROUPS_END-2
	call	ALLOC_FROM_POOL
	jae	@@2
	call	FAIL_TABLE_LIMIT
@@2:	mov	word ptr es:[di], dx
	mov	cx, 0FFFFh
	jmp	@@6
@@3:	lodsb
	cmp	al, 0FFh
	jne	@@7
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@4
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@4:	inc	si
	dec	byte ptr ds:[GRPDEF_FIRST_SEGMENT]
	jne	@@5
	cmp	bx, word ptr ds:[LAST_NEEDED_SEGMENT]
	jbe	@@5
	mov	word ptr ds:[LAST_NEEDED_SEGMENT], bx
@@5:	call	ADD_GROUP_SEGMENT
@@6:	cmp	si, word ptr ds:[RECORD_END]
	jb	@@3
	LOADTAB	es, <MODULE_GROUPS_SEG>
	mov	word ptr es:[di+GD_FIRST_SEGMENT], cx
	jmp	LEAVE_REST_OF_RECORD
@@7:	xor	bx, bx
	jmp	@@5
; LIDATA_REPEAT_COUNT: for a fixup at offset DI of the held LIDATA data (RECORD_DATA_BUFFER,
; copied by LIDATA1), walk the nested iterated blocks to the one holding that offset and
; return AX = the product of the repeat counts around it, the number of copies the expansion
; makes (callers count AX-1 more relocations). It loops until it finds the block (no end check)
; and returns CF set. A product over 16 bits, or a 32-bit repeat count over 16 bits, is fatal
; (RELOC_TABLE_OVERFLOW). (FIXUPP1, P1_FIXUPP_NE).
; bug (seen by running): both pass only the low 6 bits of the offset, so after the 64th byte the wrong block is found, the
; relocations are counted wrong, and an EXE can get a header that is too small: its table then lies over the program.
LIDATA_REPEAT_COUNT:	push	cx
	push	dx
	push	si
	push	di
	mov	si, RECORD_DATA_BUFFER
	add	di, si
@@1:	call	LIDATA_REPEATS_AT
	jae	@@1
	pop	di
	pop	si
	pop	dx
	pop	cx
	ret
; LIDATA_REPEATS_AT: walk the LIDATA block at SI: when the data byte DI lies in it, CF set and AX the number of times
; that byte is repeated.
LIDATA_REPEATS_AT:	lodsw
	push	ax
ifndef	IDE
	xor	ax, ax
	cmp	word ptr ds:[DATA_RECORD_32BIT], 0
	je	@@1
	lodsw
@@1:	push	ax
endif
	lodsw
	mov	cx, ax
	jcxz	@@3
@@2:	push	cx
	call	LIDATA_REPEATS_AT
	pop	cx
	jb	@@4
	loop	@@2
	jmp	@@5
@@3:	lodsb
	sub	ah, ah
	add	si, ax
	cmp	si, di
	jb	@@5
	mov	ax, 1
@@4:	pop	dx
ifndef	IDE
	and	dx, dx
	jne	RELOC_TABLE_OVERFLOW
	pop	dx
endif
	mul	dx
ifndef	IDE
	and	dx, dx
	jne	RELOC_TABLE_OVERFLOW
endif
	stc
	ret
@@5:	pop	dx
ifndef	IDE
	pop	dx
endif
	clc
	ret
ifndef	IDE
; RELOC_TABLE_OVERFLOW: fatal "Relocation table overflow": a FIXUPP record's relocation count
; passes 16 bits when its LIDATA repeats are added (FIXUPP1, P1_FIXUPP_NE), or the product of
; the repeat counts does, or a 32-bit repeat count has a nonzero high word (LIDATA_REPEAT_COUNT).
RELOC_TABLE_OVERFLOW:	xor	ax, ax
	push	ax
	mov	ax, M_RELOC_TABLE_OVERFLOW
	push	ax
	call	FATAL
endif
; FIXUPP1: pass 1, FIXUPP (9Ch): count the module's segment relocations (FIXUP subrecords whose
; location's low 3 bits are 2, 3 or 7, times the LIDATA repeats) into SG_FIXUP_COUNT of
; DATA_SEGMENT_ENTRY and MODULE_RELOC_COUNT (not for the overlay class or @OVYDATA), or CM_RELOC_COUNT
; of LAST_LEDATA_COMMUNAL; threads are skipped. Passing 16 bits with the LIDATA repeats is fatal
; (RELOC_TABLE_OVERFLOW). NE output goes to P1_FIXUPP_NE.
FIXUPP1:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0
	je	@@1
	jmp	P1_FIXUPP_NE
@@1:
ifndef	IDE
	mov	ax, word ptr ds:[DATA_RECORD_32BIT]
	shl	ax, 1
	mov	word ptr ds:[DISP_EXTRA_BYTES], ax
endif
	xor	cx, cx
	jmp	@@11
@@2:	and	al, 7
	jmp	@@4
@@3:	lodsb
	test	al, 80h
	jne	@@6
	shr	al, 1
	shr	al, 1
	test	al, 10h
	jne	@@2
	and	al, 3
@@4:	cmp	al, 3
	je	@@5
	ja	@@11
	cmp	byte ptr [si], 80h
	sbb	si, -2
	jmp	@@11
@@5:	add	si, 2
	jmp	@@11
@@6:	mov	ah, al
	lodsb
	mov	di, ax
ifndef	IDE
	and	ah, 1Ch
	cmp	ah, 18h
	ja	@@7
endif
	and	ah, 18h
	cmp	ah, 8
	jne	@@8
@@7:	inc	cx
	cmp	byte ptr ds:[DATA_RECORD_KIND], 1
	jne	@@8
	and	di, 3Fh
	call	LIDATA_REPEAT_COUNT
	dec	ax
	add	cx, ax
ifndef	IDE
	jae	@@8
	jmp	RELOC_TABLE_OVERFLOW
endif
@@8:	lodsb
	test	al, 80h
	jne	@@9
	cmp	al, 30h
	jae	@@17
	cmp	byte ptr [si], 80h
	sbb	si, -2
@@9:	not	al
	test	al, 8
	je	@@10
	test	al, 3
	je	@@16
	cmp	byte ptr [si], 80h
	sbb	si, -2
@@10:	test	al, 4
	je	@@11
	add	si, 2
ifndef	IDE
	add	si, word ptr ds:[DISP_EXTRA_BYTES]
endif
@@11:	cmp	si, word ptr ds:[RECORD_END]
	jae	@@12
	jmp	@@3
@@12:	mov	bx, word ptr ds:[DATA_SEGMENT_ENTRY]
	cmp	bx, -1
	je	@@14
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	add	word ptr es:[bx+SG_FIXUP_COUNT], cx
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	ax, word ptr es:[bx+SD_CLASS]
	cmp	ax, word ptr ds:[OVERLAY_CLASS_NAME]
	je	@@13
	cmp	ax, word ptr ds:[OVYDATA_NAME]
	je	@@13
	add	word ptr ds:[MODULE_RELOC_COUNT], cx
@@13:	jmp	LEAVE_REST_OF_RECORD
@@14:	mov	bx, word ptr ds:[LAST_LEDATA_COMMUNAL]
	cmp	bx, -1
	je	@@15
	LOADTAB	es, <COMMUNAL_LIST_SEG>
	add	word ptr es:[bx+CM_RELOC_COUNT], cx
@@15:	jmp	LEAVE_REST_OF_RECORD
@@16:	add	si, 2
ifndef	IDE
	add	si, word ptr ds:[DISP_EXTRA_BYTES]
endif
	jmp	@@10
@@17:	cmp	al, 40h
	jae	@@9
	add	si, 2
ifndef	IDE
	add	si, word ptr ds:[DISP_EXTRA_BYTES]
endif
	jmp	@@9
ifndef	IDE
; DECODE_START: skip the frame and target of the start address in a MODEND record and return its
; displacement (low word) in CX, unchanged when there is none (MODEND, for COM_ENTRY_OFFSET).
DECODE_START:	push	ax
	lodsb
	mov	ah, al
	and	al, 0F0h
	js	@@2
	cmp	al, 30h
	jae	@@1
	cmp	byte ptr [si], 80h
	sbb	si, -2
	jmp	@@2
@@1:	ja	@@2
	add	si, 2
@@2:	test	ah, 8
	jne	@@3
	test	ah, 4
	jne	@@7
	and	ah, 3
	cmp	ah, 3
	je	@@5
	cmp	byte ptr [si], 80h
	sbb	si, -2
	mov	cx, word ptr [si]
	add	si, 2
	cmp	word ptr ds:[RECORD_IS_32BIT], 0
	je	@@8
	add	si, 2
	jmp	@@8
@@3:	test	ah, 4
	jne	@@4
	mov	cx, word ptr [si]
	add	si, 2
	cmp	word ptr ds:[RECORD_IS_32BIT], 0
	je	@@4
	add	si, 2
@@4:	jmp	@@8
@@5:	add	si, 2
	mov	cx, word ptr [si]
	add	si, 2
	jmp	@@8
@@6:	add	si, 2
	jmp	@@8
@@7:	and	ah, 3
	cmp	ah, 3
	je	@@6
	cmp	byte ptr [si], 80h
	sbb	si, -2
@@8:	pop	ax
	ret
endif
; READ_FIXDAT: (pass 1, NE output, from P1_FIXUPP_NE) the fix data of the FIXUP subrecord at SI,
; locat word in DX: skip the frame, read the target (explicit, or from TARGET_THREAD_METHOD and TARGET_THREAD_INDEX)
; and its displacement (a doubleword in a 32-bit record; not kept). Base, pointer and location-5
; fixups add 1 to CX. An offset fixup to an external adds 1 to CX if the external is one of the
; nine floating-point names (FP_NAME_ENTRIES); otherwise it is recorded in the import reference pool (IR_SEGMENT =
; DATA_SEGMENT_ENTRY or LAST_LEDATA_COMMUNAL OR 1, IR_SYMBOL); FAIL_TABLE_LIMIT when the pool is full.
READ_FIXDAT:	push	bp
	mov	bp, sp
	sub	sp, 4
	push	dx
	xor	ax, ax
	mov	word ptr [bp+RF_DISP_LOW], ax
	mov	word ptr [bp+RF_DISP_HIGH], ax
	lodsb
	mov	ah, al
	and	al, 0F0h
	js	@@2
	cmp	al, 30h
	jae	@@1
	cmp	byte ptr [si], 80h
	sbb	si, -2
	jmp	@@2
@@1:	ja	@@2
	add	si, 2
@@2:	test	ah, 8
	jne	@@4
	test	ah, 4
	jne	@@8
	and	ah, 3
	cmp	ah, 3
	je	@@6
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@3
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@3:	inc	si
	mov	dx, word ptr [si]
	mov	word ptr [bp+RF_DISP_LOW], dx
	add	si, 2
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 0
	je	@@10
	mov	dx, word ptr [si]
	mov	word ptr [bp+RF_DISP_HIGH], dx
	add	si, 2
endif
	jmp	@@10
@@4:	test	ah, 4
	jne	@@5
	mov	dx, word ptr [si]
	mov	word ptr [bp+RF_DISP_LOW], dx
	add	si, 2
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 0
	je	@@5
	mov	dx, word ptr [si]
	mov	word ptr [bp+RF_DISP_HIGH], dx
	add	si, 2
endif
@@5:	mov	bl, ah
	and	bx, 3
	mov	ah, byte ptr [bx+TARGET_THREAD_METHOD]
	shl	bx, 1
	mov	bx, word ptr [bx+TARGET_THREAD_INDEX]
	jmp	@@10
@@6:	mov	bx, word ptr [si]
	add	si, 4
	jmp	@@10
@@7:	mov	bx, word ptr [si]
	add	si, 2
	jmp	@@10
@@8:	and	ah, 3
	cmp	ah, 3
	je	@@7
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@9
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@9:	inc	si
@@10:	pop	dx
	push	dx
	and	dh, 1Ch
	cmp	dh, 4
	je	@@12
	cmp	dh, 8
	jne	@@11
	jmp	@@20
@@11:	cmp	dh, 0Ch
	je	@@20
	cmp	dh, 14h
	je	@@20
	jmp	@@21
@@12:	cmp	ah, 2
	jne	@@21
	dec	bx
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
	push	ax
	push	bx
	push	si
	mov	ax, word ptr es:[bx+SY_NAME]
	mov	si, FP_NAME_ENTRIES
	mov	bx, 9
@@13:	cmp	ax, word ptr [si]
	je	@@19
	add	si, 2
	dec	bx
	jne	@@13
@@14:	pop	si
	pop	bx
	pop	ax
	mov	ax, word ptr ds:[DATA_SEGMENT_ENTRY]
	cmp	ax, 0FFFFh
	jne	@@15
	mov	ax, word ptr ds:[LAST_LEDATA_COMMUNAL]
	or	ax, 1
@@15:	push	bx
	mov	bx, word ptr ds:[IMPORT_REF_POOL_CURRENT]
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]
	add	di, 4
	jae	@@16
	call	FAIL_TABLE_LIMIT
@@16:	cmp	di, word ptr [bx]
	jbe	@@17
	call	POOL_ALLOC_CHAIN
	pop	bx
	jae	@@18
	call	FAIL_TABLE_LIMIT
@@17:	xchg	word ptr [bx+PL_FREE], di
	pop	bx
@@18:	mov	word ptr es:[di], ax
	mov	word ptr es:[di+IR_SYMBOL], bx
	jmp	@@21
@@19:	inc	cx
	jmp	@@14
@@20:	inc	cx
@@21:	pop	dx
	mov	sp, bp
	pop	bp
	ret
; P1_FIXUPP_NE: pass 1, FIXUPP for new-EXE output (from FIXUPP1): THREAD subrecords go to
; the thread tables (TARGET_/FRAME_THREAD_METHOD/INDEX); each FIXUP subrecord goes to READ_FIXDAT,
; which counts its relocations in CX (times the LIDATA repeats, LIDATA_REPEAT_COUNT) and records
; offset fixups to externals in the import reference pool. The count is added to SG_FIXUP_COUNT of
; DATA_SEGMENT_ENTRY and to MODULE_RELOC_COUNT (not for the overlay class or @OVYDATA), or to
; CM_RELOC_COUNT of LAST_LEDATA_COMMUNAL.
; bug (seen by running, also in FIXUPP2): the frame-thread method is decoded with shl, not shr: it is
; stored as 0 or 4 and an index is always read.
P1_FIXUPP_NE:
ifndef	IDE
	mov	ax, word ptr ds:[DATA_RECORD_32BIT]
	shl	ax, 1
	mov	word ptr ds:[DISP_EXTRA_BYTES], ax
endif
	xor	cx, cx
	jmp	@@8
@@1:	cbw
	mov	di, ax
	and	di, 3
	test	al, 40h
	jne	@@4
	shr	al, 1
	shr	al, 1
	and	al, 3
	mov	byte ptr [di+TARGET_THREAD_METHOD], al
	shl	di, 1
	cmp	al, 3
	je	@@3
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@2
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@2:	inc	si
	mov	word ptr [di+TARGET_THREAD_INDEX], bx
	jmp	@@8
@@3:	mov	bx, word ptr [si]
	add	si, 2
	mov	word ptr [di+TARGET_THREAD_INDEX], bx
	jmp	@@8
@@4:	shl	al, 1
	shl	al, 1
	and	al, 7
	mov	byte ptr [di+FRAME_THREAD_METHOD], al
	shl	di, 1
	cmp	al, 3
	je	@@6
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@5
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@5:	inc	si
	mov	word ptr [di+FRAME_THREAD_INDEX], bx
	jmp	@@8
@@6:	mov	bx, word ptr [si]
	add	si, 2
	mov	word ptr [di+FRAME_THREAD_INDEX], bx
	jmp	@@8
@@7:	lodsb
	test	al, 80h
	je	@@1
	mov	ah, al
	lodsb
	mov	dx, ax
	call	READ_FIXDAT
	cmp	byte ptr ds:[DATA_RECORD_KIND], 1
	jne	@@8
	mov	di, dx
	and	di, 3Fh
	call	LIDATA_REPEAT_COUNT
	dec	ax
	add	cx, ax
ifndef	IDE
	jae	@@8
	jmp	RELOC_TABLE_OVERFLOW
endif
@@8:	cmp	si, word ptr ds:[RECORD_END]
	jae	@@9
	jmp	@@7
@@9:	mov	bx, word ptr ds:[DATA_SEGMENT_ENTRY]
	cmp	bx, -1
	je	@@11
	LOADTAB	es, <SEGMENT_TABLE_SEG>
	add	word ptr es:[bx+SG_FIXUP_COUNT], cx
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	mov	ax, word ptr es:[bx+SD_CLASS]
	cmp	ax, word ptr ds:[OVERLAY_CLASS_NAME]
	je	@@10
	cmp	ax, word ptr ds:[OVYDATA_NAME]
	je	@@10
	add	word ptr ds:[MODULE_RELOC_COUNT], cx
@@10:	jmp	LEAVE_REST_OF_RECORD
@@11:	mov	bx, word ptr ds:[LAST_LEDATA_COMMUNAL]
	cmp	bx, -1
	je	@@12
	LOADTAB	es, <COMMUNAL_LIST_SEG>
	add	word ptr es:[bx+CM_RELOC_COUNT], cx
@@12:	jmp	LEAVE_REST_OF_RECORD
; LEDATA1: pass 1, LEDATA (A0h).
LEDATA1:	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	cmp	bx, 4000h
	jg	@@2
	dec	bx
	xchg	ax, bx
	mov	ah, size SEGMENT_ENTRY
	mul	ah
	xchg	ax, bx
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], bx
	mov	byte ptr ds:[DATA_RECORD_KIND], 0
	jmp	LEAVE_REST_OF_RECORD
@@2:	call	FIND_EXTERNAL_LINK_ENTRY
	jb	@@4
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], 0FFFFh
@@3:	mov	word ptr ds:[LAST_LEDATA_COMMUNAL], bx
	mov	byte ptr ds:[DATA_RECORD_KIND], 0
	jmp	LEAVE_REST_OF_RECORD
@@4:	cmp	bx, -1
	je	@@5
	mov	bx, 0FFFFh
	jmp	@@3
@@5:	call	CORRUPT_OBJECT
; LIDATA1: pass 1, LIDATA (A2h).
LIDATA1:	mov	byte ptr ds:[DATA_RECORD_KIND], 1
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@1
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@1:	inc	si
	dec	bx
	xchg	ax, bx
	mov	ah, size SEGMENT_ENTRY
	mul	ah
	xchg	ax, bx
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], bx
	LOADTAB	es, <SEGDEF_TABLE_SEG>
	test	byte ptr es:[bx+SD_ACBP], 0E0h
	je	@@4
	mov	word ptr ds:[RECORD_DATA_SEGMENT], bx
	lodsw
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 0
	je	@@2
	lodsw
endif
@@2:	mov	cx, word ptr ds:[RECORD_END]
	sub	cx, si
	mov	word ptr ds:[DATA_RECORD_LENGTH], cx
	push	ds
	pop	es
	mov	di, RECORD_DATA_BUFFER
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
@@3:	jmp	LEAVE_REST_OF_RECORD
@@4:	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh
	jmp	@@3
; LIBRARY_HEADER_START: the header of a library: in pass 1 the library gets a module entry of its own, named
; LIBRARY_NAME and never needed (MD_LINK_ORDER 1).
LIBRARY_HEADER_START:	cmp	byte ptr ds:[PASS_TWO_FLAG], 0
	jne	LIBRARY_HEADER
	push	si
	push	bx
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]
	add	di, 18h
	jae	@@1
	call	FAIL_TABLE_LIMIT
@@1:	cmp	di, word ptr [bx]
	jbe	@@2
	call	POOL_ALLOC_CHAIN
	pop	bx
	jae	@@3
	call	FAIL_TABLE_LIMIT
@@2:	xchg	word ptr [bx+PL_FREE], di
	pop	bx
@@3:	mov	word ptr ds:[LAST_MODULE_ENTRY], di
	mov	si, di
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	lea	si, [si+MODULE_POOLS]
	mov	si, word ptr [si+PL_FREE]
	mov	word ptr ds:[CURRENT_MODULE_NUMBER], si
	mov	ax, word ptr ds:[LIBRARY_NAME]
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
	stosw
	mov	al, 0
	stosw
	stosb
	pop	si
; LIBRARY_HEADER: a library's header record (F0h, also A4h), both passes: keep the page size
; (record length + 3) and dictionary position in the FILE_ENTRY and LIBRARY_PAGE_SIZE/LIBRARY_DICT_POS,
; set INPUT_IS_LIBRARY and MODULE_ORIGIN (2 in LINK_PHASE 1 or 4, else 1), and unless NO_EXT_DICTIONARY
; (/e, or none usable) look for the extended dictionary (FIND_EXTENDED_DICTIONARY; returns without
; LEAVE_REST_OF_RECORD when it succeeds, CF clear).
LIBRARY_HEADER:	mov	ax, word ptr ds:[RECORD_END]
	sub	ax, si
	add	ax, 4
	mov	di, word ptr ds:[CURRENT_LIBRARY_ENTRY]
	mov	word ptr [di+FL_PAGE_SIZE], ax
	mov	word ptr ds:[LIBRARY_PAGE_SIZE], ax
	lodsw
	mov	word ptr ds:[LIBRARY_DICT_POS], ax
	mov	word ptr [di+FL_DICT_POS], ax
	xchg	ax, dx
	lodsw
	mov	word ptr ds:[LIBRARY_DICT_POS+2], ax
	mov	word ptr [di+FL_DICT_POS+2], ax
	xchg	ax, cx
	mov	byte ptr ds:[INPUT_IS_LIBRARY], 1
	mov	byte ptr ds:[MODULE_ORIGIN], 2
	cmp	byte ptr ds:[LINK_PHASE], 1
	je	@@1
	cmp	byte ptr ds:[LINK_PHASE], 4
	je	@@1
	dec	byte ptr ds:[MODULE_ORIGIN]
@@1:
ifndef	IDE
	cmp	byte ptr ds:[NO_EXT_DICTIONARY], 0
	jne	@@2
	call	FIND_EXTENDED_DICTIONARY
	jb	@@2
	ret
endif
@@2:	cmp	byte ptr ds:[PASS_TWO_FLAG], 0
	je	@@3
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
	mov	ax, 4Ch
	sub	ax, cx
	add	word ptr ds:[CURRENT_MODULE], cx
	push	si
	mov	si, MODULE_POOLS
	mov	si, word ptr [si+2]
	cmp	word ptr ds:[CURRENT_MODULE], si
	pop	si
	jae	@@4
@@3:	jmp	LEAVE_REST_OF_RECORD
@@4:	mov	di, word ptr ds:[CURRENT_MODULE]
	and	di, 3
	inc	di
	mov	word ptr ds:[CURRENT_MODULE], di
	jmp	@@3
; P1_COMDEF_NAMES: (READ_COMDEF, AX 0; LCOMDEF, AX 4) the communal names of a COMDEF or
; LCOMDEF record: a symbol for each (flag 8) and a COMMUNAL_REC per defining module; a name
; already communal with a typed (segment) kind given now as far/near, or the reverse, gives
; "%s conflicts with module %s" (WARNING) and that definition is dropped without an
; externals-table slot. bug (seen by running): the module's later external indexes (FIXUPP, LINNUM,
; VIRDEF data) are then off by one, and its fixups get the addresses of the wrong names.
P1_COMDEF_NAMES:	push	bp
	mov	bp, sp
	sub	sp, 0Ah
	or	al, 8
	mov	byte ptr [bp+CC1_FLAGS], al
	jmp	@@2
@@1:	mov	sp, bp
	pop	bp
	jmp	LEAVE_REST_OF_RECORD
@@2:	cmp	si, word ptr ds:[RECORD_END]
	jae	@@1
	test	byte ptr [bp+CC1_FLAGS], 4
	je	@@3
	call	QUALIFY_LOCAL_NAME
@@3:	mov	ah, 0
	call	GET_NAME_DS
	push	bx
	cmp	byte ptr [si], 80h
	sbb	si, -2
	lodsb
	mov	ah, 0
	cmp	al, 60h
	ja	@@4
	dec	ax
	nop
	mov	ah, size SEGMENT_ENTRY
	mul	ah
	nop
	add	ax, word ptr ds:[MODULE_SEGMENT_BASE]
	jmp	@@5
@@4:	sub	ax, 63h
@@5:	mov	word ptr [bp+CC1_KIND], ax
	push	bx
	xor	ax, ax
	mov	dx, ax
	lodsb
	mov	bx, ax
	cmp	bl, 81h
	jb	@@8
	lodsw
	cmp	bl, 81h
	je	@@8
	xchg	ax, dx
	cmp	bl, 84h
	jne	@@6
	lodsb
	jmp	@@7
@@6:	lodsw
@@7:	xchg	ax, dx
@@8:	pop	bx
	cmp	word ptr [bp+CC1_KIND], -2
	jne	@@12
	push	dx
	push	ax
	push	bx
	xor	ax, ax
	mov	dx, ax
	lodsb
	mov	bx, ax
	cmp	bl, 81h
	jb	@@11
	lodsw
	cmp	bl, 81h
	je	@@11
	xchg	ax, dx
	cmp	bl, 84h
	jne	@@9
	lodsb
	jmp	@@10
@@9:	lodsw
@@10:	xchg	ax, dx
@@11:	pop	bx
	pop	bx
	pop	cx
	call	far ptr F_LXMUL@
@@12:	mov	word ptr [bp+CC1_SIZE_LOW], ax
	mov	word ptr [bp+CC1_SIZE_HIGH], dx
	pop	bx
	cmp	word ptr es:[bx], -1
	je	@@13
	jmp	@@21
@@13:	call	MAKE_SYMBOL
	mov	word ptr es:[di+SY_NAME], bx
@@14:	mov	word ptr ds:[LAST_SYMBOL], di
	mov	ax, word ptr [bp+CC1_KIND]
	mov	word ptr es:[di], ax
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]
	mov	word ptr es:[di+SY_MODULE], ax
	mov	al, byte ptr [bp+CC1_FLAGS]
	mov	byte ptr es:[di+SY_FLAGS], al
@@15:	push	di
	push	word ptr es:[di+SY_COMMUNAL_LIST]
	TOUCHTAB	<COMMUNAL_LIST_SEG>
	les	di, dword ptr ds:[COMMUNAL_LIST_END]
	add	di, 0Ch
	cmp	di, word ptr ds:[COMMUNAL_LIST_LIMIT]
	jbe	@@16
	mov	di, 0Ch
	push	di
	mov	di, COMMUNAL_LIST_LIMIT
	call	ALLOC_FROM_POOL
	jae	@@17
	call	FAIL_TABLE_LIMIT
@@16:	xchg	word ptr ds:[COMMUNAL_LIST_END], di
@@17:	push	di
	xor	ax, ax
	mov	cx, 0Ch
	cld
	rep	stosb
	pop	di
	pop	word ptr es:[di]
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]
	mov	word ptr es:[di+CM_MODULE], ax
	mov	ax, word ptr [bp+CC1_SIZE_LOW]
	mov	word ptr es:[di+CM_SIZE], ax
	mov	ax, word ptr [bp+CC1_SIZE_HIGH]
	mov	word ptr es:[di+CM_SIZE+2], ax
	mov	ax, word ptr [bp+CC1_KIND]
	mov	word ptr es:[di+CM_SEGMENT], ax
	mov	ax, di
	pop	di
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	xchg	word ptr es:[di+SY_COMMUNAL_LIST], ax
	cmp	ax, 0FFFFh
	jne	@@18
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	word ptr es:[bx], di
@@18:	mov	ax, di
	TOUCHTAB	<EXTERN_TABLE_SEG>
	les	di, dword ptr ds:[EXTERN_TABLE_END]
	add	di, 2
	cmp	di, word ptr ds:[EXTERN_TABLE_LIMIT]
	jbe	@@19
	mov	di, 2
	push	di
	mov	di, EXTERN_TABLE_LIMIT
	call	ALLOC_FROM_POOL
	jae	@@20
	call	FAIL_TABLE_LIMIT
@@19:	xchg	word ptr ds:[EXTERN_TABLE_END], di
@@20:	mov	word ptr ds:[EXTERN_LIST_TAIL], di
	mov	word ptr es:[di], ax
	mov	word ptr ds:[LAST_EXTERN_NAME], bx
	jmp	@@2
@@21:	mov	di, word ptr es:[bx]
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	test	byte ptr es:[di+SY_FLAGS], SYF_COMMUNAL or SYF_EXTERNAL
	je	@@18
	test	byte ptr es:[di+SY_FLAGS], SYF_COMMUNAL
	jne	@@22
	jmp	@@14
@@22:	cmp	word ptr [bp+CC1_KIND], -2
	jb	@@23
	cmp	word ptr es:[di], -2
	jb	@@24
	jmp	@@15
@@23:	cmp	word ptr es:[di], -2
	jae	@@24
	jmp	@@15
@@24:	push	si
	push	di
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	mov	di, word ptr es:[di+SY_COMMUNAL_LIST]
	LOADTAB	es, <COMMUNAL_LIST_SEG>
	push	word ptr es:[di+CM_MODULE]
	mov	si, bx
	mov	di, MESSAGE_NAME_1
	call	TAKE_NAME
	pop	si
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
	mov	ds, word ptr TABLES_SEGMENT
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
	pop	di
	pop	si
	jmp	@@2
; READ_COMDEF: pass 1, COMDEF (B0h): communal names.
READ_COMDEF:	sub	ax, ax
	jmp	P1_COMDEF_NAMES
; LCOMDEF: pass 1, LCOMDEF (B8h).
LCOMDEF:	mov	ax, 4
	jmp	P1_COMDEF_NAMES
CODE_END
	end
