; /* target: ovr323 */ /* place: CODE0 ovr323:00C6 */ /* opts: /ml /m2 /dIDE */ (for BC.EXE: bc20/bc/tools/ideasm.py, for BCX.OVY: bc20/bcx/tools/ovycheck.py)
; PASS1.ASM: the object records in the first pass: names, segments, groups, publics, externals and communals go in the tables,
; and what the second pass will need is counted.
	include	LINKER.INC

CODE_BEGIN
; P1_COMENT_E0: COMENT class E0h: the type of the external named last (LAST_EXTERN_NAME), kept in front of
; its name entry (NM_DEBUG_TYPE). Nothing for a library module read in a library phase (MODULE_ORIGIN 2).
ifdef	TC101
P1_COMENT_E0:	cmp	byte ptr ds:[MODULE_ORIGIN], 0	;~00C80
	jne	@@3	;~00C85
else
P1_COMENT_E0:	cmp	byte ptr ds:[MODULE_ORIGIN], 2	;@010C0
	je	@@3	;@010C5
endif
	sub	bx, bx	;@010C7
	add	bl, byte ptr [si]	;@010C9
	jge	@@1	;@010CB
	inc	si	;@010CD
	sub	bl, 80h	;@010CE
	mov	bh, bl	;@010D1
	mov	bl, byte ptr [si]	;@010D3
@@1:	inc	si	;@010D5
	cmp	bx, 18h	;@010D6
	jb	@@2	;@010D9
	add	bx, word ptr ds:[MODULE_TYPE_BASE]	;@010DB
@@2:	mov	di, word ptr ds:[LAST_EXTERN_NAME]	;@010DF
	push	di	;@010E3
	and	di, 3	;@010E4
	shl	di, 1	;@010E7
	shl	di, 1	;@010E9
	shl	di, 1	;@010EB
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>	;@010ED
	pop	di	;@010F1
	mov	word ptr es:[di+NM_DEBUG_TYPE], bx	;@010F2
@@3:	ret	;@010F6
; P1_COMENT_E1: COMENT class E1h: the type and the debug flags of the symbol made last (LAST_SYMBOL).
P1_COMENT_E1:	sub	bx, bx	;@010F7
	add	bl, byte ptr [si]	;@010F9
	jge	@@1	;@010FB
	inc	si	;@010FD
	sub	bl, 80h	;@010FE
	mov	bh, bl	;@01101
	mov	bl, byte ptr [si]	;@01103
@@1:	inc	si	;@01105
	cmp	bx, 18h	;@01106
	jb	@@2	;@01109
	add	bx, word ptr ds:[MODULE_TYPE_BASE]	;@0110B
@@2:	mov	di, word ptr ds:[LAST_SYMBOL]	;@0110F
	push	di	;@01113
	and	di, 3	;@01114
	shl	di, 1	;@01117
	shl	di, 1	;@01119
	shl	di, 1	;@0111B
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@0111D
	pop	di	;@01121
	mov	word ptr es:[di+SY_DEBUG_TYPE], bx	;@01122
	lodsb	;@01126
	or	byte ptr es:[di+SY_DEBUG_FLAGS], al	;@01127
	ret	;@0112B
; BAD_COMENT_E2, BAD_COMENT_E4: the exits of P1_COMENT_E2 and P1_COMENT_E4 for a record
; that overruns its end; two NOPs that fall into BAD_COMENT.
BAD_COMENT_E2:	nop	;@0112C
; BAD_COMENT_E4: entry for a bad class E4h record (second NOP).
BAD_COMENT_E4:	nop	;@0112D
; BAD_COMENT: a malformed Borland COMENT record ("Bad object file").
BAD_COMENT:	call	CORRUPT_OBJECT	;@0112E
; P1_COMENT_E2: COMENT class E2h: members of a structure or union, each an info byte, a name and a type
; index (after info 40h and C0h four plain bytes); counted in MD_MEMBER_COUNT.
P1_COMENT_E2:	cmp	si, word ptr ds:[RECORD_END]	;@01131
	jb	@@2	;@01135
	jne	BAD_COMENT_E2	;@01137
	ret	;@01139
@@1:	add	si, 4	;@0113A
	jmp	P1_COMENT_E2	;@0113D
@@2:	inc	word ptr [di+MD_MEMBER_COUNT]	;@0113F
	lodsb	;@01142
	cmp	al, 40h	;@01143
	je	@@1	;@01145
	cmp	al, 0C0h	;@01147
	je	@@1	;@01149
	lodsb	;@0114B
	cbw	;@0114C
	add	si, ax	;@0114D
	cmp	byte ptr [si], 80h	;@0114F
	sbb	si, -2	;@01152
	jmp	P1_COMENT_E2	;@01155
TYPE_COUNT_BYTES	label	byte
	db	1, 1, 1, 1, 2, 2, 2, 1, 2, 2, 2, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1	;@01157
	db	1, 1, 1, 1, 1, 1, 2, 2, 1, 1, 1, 2, 2, 2, 1, 1, 1, 1, 1, 1, 2
	db	1, 1, 0, 2, 1, 0, 2, 0, 0, 2, 1, 1
; P1_COMENT_E3: pass 1, Borland COMENT class E3h (a debug type definition): adds the
; number of type entries for its kind (0-2, TYPE_COUNT_BYTES) to MD_TYPE_COUNT and
; DEBUG_TYPES_TOTAL; on overflow of the total, error M_DEBUG_OVERFLOW and LINK_ERROR_FLAGS
; value 4 (overflow).
P1_COMENT_E3:	cmp	byte ptr [si], 80h	;@0118D
	sbb	si, -2	;@01190
	lodsb	;@01193
	cbw	;@01194
	add	si, ax	;@01195
	lodsw	;@01197
	lodsb	;@01198
	mov	bx, offset TYPE_COUNT_BYTES	;@01199
	xlat	byte ptr cs:[bx]	;@0119C
	cbw	;@0119E
	add	word ptr [di+MD_TYPE_COUNT], ax	;@0119F
	add	word ptr ds:[DEBUG_TYPES_TOTAL], ax	;@011A2
ifndef	TC101
	jb	@@2	;@011A6
endif
@@1:	ret	;@011A8
ifndef	TC101
@@2:	xor	ax, ax	;@011A9
	push	ax	;@011AB
	mov	ax, M_DEBUG_OVERFLOW	;@011AC
	push	ax	;@011AF
	call	ERROR	;@011B0
	or	byte ptr ds:[LINK_ERROR_FLAGS], 4	;@011B3
	jmp	@@1	;@011B8
endif
; P1_COMENT_E4: COMENT class E4h: members of an enum, each an info byte, a name and a word value; counted
; like those of class E2h.
P1_COMENT_E4:	cmp	si, word ptr ds:[RECORD_END]	;@011BA
	jb	@@2	;@011BE
	je	@@1	;@011C0
	jmp	BAD_COMENT_E4	;@011C2
@@1:	ret	;@011C5
@@2:	inc	word ptr [di+MD_MEMBER_COUNT]	;@011C6
	lodsb	;@011C9
	lodsb	;@011CA
	cbw	;@011CB
	add	si, ax	;@011CC
	lodsw	;@011CE
	jmp	P1_COMENT_E4	;@011CF
; FIND_DEBUG_SCOPE: find, or add, the DEBUG_SCOPE_ENTRY of debug index BX (above 4000h, a
; virtual segment) in the table DEBUG_SCOPE_TABLE_SEG; returns it at ES:DI.
FIND_DEBUG_SCOPE:	push	ax	;@011D1
	push	bx	;@011D2
	sub	bx, 4001h	;@011D3
	shl	bx, 1	;@011D7
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@011D9
	mov	di, word ptr ds:[MODULE_DEBUG_SCOPE_BASE]	;@011DD
@@1:	cmp	di, word ptr ds:[DEBUG_SCOPE_TABLE_END]	;@011E1
	jae	@@2	;@011E5
	LOADTAB	es, <DEBUG_SCOPE_TABLE_SEG>	;@011E7
	cmp	word ptr es:[di], bx	;@011EB
	je	@@4	;@011EE
	add	di, size DEBUG_SCOPE_ENTRY	;@011F0
	jmp	@@1	;@011F3
@@2:	mov	di, size DEBUG_SCOPE_ENTRY	;@011F5
	push	di	;@011F8
	mov	di, DEBUG_SCOPE_TABLE_END-2	;@011F9
	call	ALLOC_FROM_POOL	;@011FC
	jae	@@3	;@011FF
	call	FAIL_POOL_FULL	;@01201
@@3:	push	di	;@01204
	mov	cx, size DEBUG_SCOPE_ENTRY	;@01205
	xor	ax, ax	;@01208
	rep stosb	;@0120A
	pop	di	;@0120C
	mov	word ptr es:[di], bx	;@0120D
@@4:	pop	bx	;@01210
	pop	ax	;@01211
	ret	;@01212
; P1_COMENT_E5: COMENT class E5h, the start of a scope: keep the greatest depth in MAX_MODULE_SCOPES, count
; the scope in MD_SCOPE_COUNT and mark its segment.
P1_COMENT_E5:	inc	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@01213
	mov	ax, word ptr ds:[DEBUG_SCOPE_DEPTH]	;@01217
	cmp	ax, word ptr ds:[MAX_MODULE_SCOPES]	;@0121A
	jbe	@@1	;@0121E
	mov	word ptr ds:[MAX_MODULE_SCOPES], ax	;@01220
@@1:	sub	bx, bx	;@01223
	add	bl, byte ptr [si]	;@01225
	jge	@@2	;@01227
	inc	si	;@01229
	sub	bl, 80h	;@0122A
	mov	bh, bl	;@0122D
	mov	bl, byte ptr [si]	;@0122F
@@2:	inc	si	;@01231
	cmp	bx, 4000h	;@01232
	jg	E5_SCOPE_INDEX	;@01236
	inc	word ptr [di+MD_SCOPE_COUNT]	;@01238
	call	MARK_DEBUG_SEGMENT	;@0123B
	mov	word ptr ds:[CURRENT_DEBUG_SCOPE], 0FFFFh	;@0123E
; E5_END: keep the largest count of locals in one scope (LOCAL_SYMBOL_COUNT) in MAX_MODULE_LOCALS, and reset the count.
E5_END:	mov	ax, word ptr ds:[LOCAL_SYMBOL_COUNT]	;@01244
	cmp	ax, word ptr ds:[MAX_MODULE_LOCALS]	;@01247
	jbe	@@1	;@0124B
	mov	word ptr ds:[MAX_MODULE_LOCALS], ax	;@0124D
@@1:	mov	word ptr ds:[LOCAL_SYMBOL_COUNT], 0	;@01250
	ret	;@01256
; E5_SCOPE_INDEX: an E5h record whose index is above 4000h: count it in its scope entry.
E5_SCOPE_INDEX:	call	FIND_DEBUG_SCOPE	;@01257
	mov	word ptr ds:[CURRENT_DEBUG_SCOPE], bx	;@0125A
	inc	word ptr es:[di+DSC_SCOPE_COUNT]	;@0125E
	jmp	E5_END	;@01262
; COUNT_DEBUG_SYMBOLS: walk a debug record's symbol entries to its end, counting them; BX
; points at a table of extra lengths by entry kind (E6_EXTRA_LENGTHS).
COUNT_DEBUG_SYMBOLS:	cmp	si, word ptr ds:[RECORD_END]	;@01264
	jb	@@2	;@01268
	je	@@1	;@0126A
	jmp	BAD_COMENT	;@0126C
@@1:	ret	;@0126F
@@2:	lodsb	;@01270
	cbw	;@01271
	add	si, ax	;@01272
	cmp	byte ptr [si], 80h	;@01274
	sbb	si, -2	;@01277
	lodsb	;@0127A
	and	al, 7	;@0127B
	xlat	byte ptr cs:[bx]	;@0127D
	test	al, 80h	;@0127F
	je	@@3	;@01281
	inc	word ptr ds:[LOCAL_SYMBOL_COUNT]	;@01283
	cmp	byte ptr [si], 80h	;@01287
	sbb	si, -2	;@0128A
	cmp	al, 90h	;@0128D
	jb	@@3	;@0128F
	cmp	byte ptr [si], 80h	;@01291
	sbb	si, -2	;@01294
@@3:	push	bx	;@01297
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@01298
	je	@@4	;@0129D
	mov	bx, word ptr ds:[CURRENT_DEBUG_SCOPE]	;@0129F
	cmp	bx, -1	;@012A3
	je	@@4	;@012A6
	push	di	;@012A8
	call	FIND_DEBUG_SCOPE	;@012A9
	inc	word ptr es:[di+DSC_SYMBOL_COUNT]	;@012AC
	pop	di	;@012B0
	jmp	short @@5	;@012B1
@@4:	inc	word ptr [di+MD_SYMBOL_COUNT]	;@012B3
@@5:	pop	bx	;@012B6
	and	ax, 7	;@012B7
	add	si, ax	;@012BA
	jmp	COUNT_DEBUG_SYMBOLS	;@012BC
E6_EXTRA_LENGTHS	label	byte
	db	92h, 82h, 2, 2, 1, 4, 0, 0	;@012BE
; P1_COMENT_E6: COMENT class E6h: symbols, counted for the module or for the open scope.
P1_COMENT_E6:	mov	bx, offset E6_EXTRA_LENGTHS	;@012C6
	call	COUNT_DEBUG_SYMBOLS	;@012C9
	ret	;@012CC
; P1_COMENT_E7: COMENT class E7h: the end of a scope.
P1_COMENT_E7:	dec	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@012CD
	jmp	E5_END	;@012D1
; P1_COMENT_E8: COMENT class E8h: the source file of the lines that follow; index 0 is a new file, counted in
; MD_SOURCE_FILES.
P1_COMENT_E8:	sub	bx, bx	;@012D4
	add	bl, byte ptr [si]	;@012D6
	jge	@@1	;@012D8
	inc	si	;@012DA
	sub	bl, 80h	;@012DB
	mov	bh, bl	;@012DE
	mov	bl, byte ptr [si]	;@012E0
@@1:	inc	si	;@012E2
	and	bx, bx	;@012E3
	jne	@@2	;@012E5
	inc	word ptr [di+MD_SOURCE_FILES]	;@012E7
@@2:	mov	word ptr ds:[CURRENT_SOURCE_FILE], 1	;@012EA
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh	;@012F0
	ret	;@012F6
; P1_COMENT_SKIP: pass 1, a Borland COMENT class TLINK has nothing to do with.
P1_COMENT_SKIP:	ret	;@012F7
; P1_COMENT_EA: COMENT class EAh: two bytes about the compiler, kept for the module record.
P1_COMENT_EA:	lodsw	;@012F8
	mov	byte ptr [di+MD_COMPILER_FLAGS], al	;@012F9
	mov	byte ptr [di+MD_COMPILER_INFO], ah	;@012FC
	ret	;@012FF
; P1_COMENT_EB: COMENT class EBh: as E0h, for an external that the record names.
ifdef	TC101
P1_COMENT_EB:	cmp	byte ptr ds:[MODULE_ORIGIN], 0	;~00EAD
	jne	@@3	;~00EB2
else
P1_COMENT_EB:	cmp	byte ptr ds:[MODULE_ORIGIN], 2	;@01300
	je	@@3	;@01305
endif
	mov	ah, 0	;@01307
	call	GET_NAME_DS	;@01309
	mov	di, bx	;@0130C
	sub	bx, bx	;@0130E
	add	bl, byte ptr [si]	;@01310
	jge	@@1	;@01312
	inc	si	;@01314
	sub	bl, 80h	;@01315
	mov	bh, bl	;@01318
	mov	bl, byte ptr [si]	;@0131A
@@1:	inc	si	;@0131C
	cmp	bx, 18h	;@0131D
	jb	@@2	;@01320
	add	bx, word ptr ds:[MODULE_TYPE_BASE]	;@01322
@@2:	mov	word ptr es:[di+NM_DEBUG_TYPE], bx	;@01326
@@3:	ret	;@0132A
; P1_COMENT_EC: COMENT class ECh: as E1h, for a public that the record names.
P1_COMENT_EC:	mov	ah, 0	;@0132B
	call	GET_NAME_DS	;@0132D
	mov	di, word ptr es:[bx]	;@01330
	cmp	di, -1	;@01333
	je	@@3	;@01336
	push	di	;@01338
	and	di, 3	;@01339
	shl	di, 1	;@0133C
	shl	di, 1	;@0133E
	shl	di, 1	;@01340
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@01342
	pop	di	;@01346
	sub	bx, bx	;@01347
	add	bl, byte ptr [si]	;@01349
	jge	@@1	;@0134B
	inc	si	;@0134D
	sub	bl, 80h	;@0134E
	mov	bh, bl	;@01351
	mov	bl, byte ptr [si]	;@01353
@@1:	inc	si	;@01355
	cmp	bx, 18h	;@01356
	jb	@@2	;@01359
	add	bx, word ptr ds:[MODULE_TYPE_BASE]	;@0135B
@@2:	mov	word ptr es:[di+SY_DEBUG_TYPE], bx	;@0135F
	lodsb	;@01363
	or	byte ptr es:[di+SY_DEBUG_FLAGS], al	;@01364
@@3:	ret	;@01368
; P1_COMENT_ED: COMENT class EDh: a C++ class (first byte 0), counted with its parents, or a list of overloaded
; functions, whose length goes to MD_OVERLOAD_COUNT.
P1_COMENT_ED:	lodsb	;@01369
	and	al, al	;@0136A
	je	@@2	;@0136C
	lodsb	;@0136E
	cbw	;@0136F
	and	al, al	;@01370
	jns	@@1	;@01372
	sub	al, 80h	;@01374
	mov	ah, al	;@01376
	lodsb	;@01378
@@1:	add	word ptr [di+MD_OVERLOAD_COUNT], ax	;@01379
	ret	;@0137C
@@2:	mov	ax, word ptr ds:[DEBUG_SCOPE_DEPTH]	;@0137D
	or	word ptr ds:[HAS_SCOPE_CLASSES], ax	;@01380
	cmp	byte ptr [si], 80h	;@01384
	sbb	si, -2	;@01387
	add	si, 3	;@0138A
	lodsb	;@0138D
	cbw	;@0138E
	and	al, al	;@0138F
	jns	@@3	;@01391
	sub	al, 80h	;@01393
	mov	ah, al	;@01395
	lodsb	;@01397
@@3:	add	word ptr [di+MD_PARENT_COUNT], ax	;@01398
	inc	word ptr [di+MD_CLASS_COUNT]	;@0139B
	ret	;@0139E
; P1_COMENT_F8: COMENT class F8h: the function of a scope; here its name only goes in the hash table.
P1_COMENT_F8:	mov	ah, 0	;@0139F
	call	GET_NAME_DS	;@013A1
	ret	;@013A4
ifdef	TC101
P1_COMENT_EE	equ	P1_COMENT_SKIP	; no coverage in 3.01
else
; P1_COMENT_EE: COMENT class EEh: the coverage offsets of a segment: the words and the records are counted.
; Skipped with /Z2.
P1_COMENT_EE:	cmp	byte ptr ds:[OPTION_Z2], 1	;@013A5
	je	@@2	;@013AA
	push	di	;@013AC
	sub	bx, bx	;@013AD
	add	bl, byte ptr [si]	;@013AF
	jge	@@1	;@013B1
	inc	si	;@013B3
	sub	bl, 80h	;@013B4
	mov	bh, bl	;@013B7
	mov	bl, byte ptr [si]	;@013B9
@@1:	inc	si	;@013BB
	cmp	bx, 4000h	;@013BC
	jg	@@3	;@013C0
	call	MARK_DEBUG_SEGMENT	;@013C2
	mov	ax, word ptr ds:[RECORD_END]	;@013C5
	sub	ax, si	;@013C8
	shr	ax, 1	;@013CA
	pop	di	;@013CC
	add	word ptr [di+MD_COVERAGE_SIZE], ax	;@013CD
	inc	word ptr [di+MD_COVERAGE_COUNT]	;@013D0
@@2:	mov	si, word ptr ds:[RECORD_END]	;@013D3
	ret	;@013D7
@@3:	add	sp, 2	;@013D8
	call	FIND_DEBUG_SCOPE	;@013DB
	mov	ax, word ptr ds:[RECORD_END]	;@013DE
	sub	ax, si	;@013E1
	shr	ax, 1	;@013E3
	add	word ptr es:[di+DSC_COVERAGE_SIZE], ax	;@013E5
	inc	word ptr es:[di+DSC_COVERAGE_COUNT]	;@013E9
	jmp	@@2	;@013ED
endif

; pass 1: the handlers of the COMENT classes E0h..F8h
PASS1_COMENT_CLASSES	dw	P1_COMENT_E0, P1_COMENT_E1, P1_COMENT_E2, P1_COMENT_E3, P1_COMENT_E4, P1_COMENT_E5, P1_COMENT_E6, P1_COMENT_E7	;@013EF
	dw	P1_COMENT_E8, P1_COMENT_SKIP, P1_COMENT_EA, P1_COMENT_EB, P1_COMENT_EC, P1_COMENT_ED, P1_COMENT_EE, P1_COMENT_SKIP
	dw	P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP, P1_COMENT_SKIP
	dw	P1_COMENT_F8
; MARK_BITMAP_SEGMENTS: at the end of a module, set SG_MARK in each of the module's segment
; entries whose bit is set in the bitmap DEBUG_SEGMENT_BITMAP.
MARK_BITMAP_SEGMENTS:	mov	si, DEBUG_SEGMENT_BITMAP	;@01421
	mov	cx, word ptr ds:[MODULE_DEBUG_SEGMENTS]	;@01424
	mov	di, word ptr ds:[MODULE_SEGMENT_BASE]	;@01428
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0142C
	mov	dx, word ptr ds:[SEGDEF_TABLE_END]	;@01430
	mov	ax, 1	;@01434
@@1:	test	word ptr [si], ax	;@01437
	je	@@2	;@01439
	mov	byte ptr es:[di+SG_MARK], 1	;@0143B
@@2:	shl	ax, 1	;@01440
	jb	@@4	;@01442
@@3:	add	di, size SEGMENT_ENTRY	;@01444
	cmp	di, dx	;@01447
	jb	@@1	;@01449
	ret	;@0144B
@@4:	rcl	ax, 1	;@0144C
	inc	si	;@0144E
	inc	si	;@0144F
	jmp	@@3	;@01450
; QUALIFY_LOCAL_NAME: make the counted name at SI module-local: two bytes longer, the
; module number ([CURRENT_MODULE_NUMBER]) in front.
QUALIFY_LOCAL_NAME:	mov	al, byte ptr [si]	;@01452
	add	al, 2	;@01454
	sub	si, 2	;@01456
	mov	byte ptr [si], al	;@01459
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@0145B
	mov	word ptr [si+1], ax	;@0145E
	ret	;@01461
; THEADR: pass 1, THEADR (80h): a new module.
THEADR:
ifdef	IDE
	OUTCALL	NO_ACTION	;+0489
endif
	cmp	byte ptr ds:[MODULE_NESTING], 0	;@01462
	je	@@1	;@01467
	mov	si, word ptr ds:[RECORD_END]	;@01469
	jmp	LEAVE_REST_OF_RECORD	;@0146D
@@1:	dec	byte ptr ds:[MODULE_NESTING]	;@01470
	mov	word ptr ds:[LAST_NEEDED_SEGMENT], 0	;@01474
	mov	word ptr ds:[SEGDEF_COUNT], 0	;@0147A
	mov	word ptr ds:[LNAMES_TABLE_END], 0	;@01480
	mov	ah, 40h	;@01486
	cmp	byte ptr ds:[MODULE_ORIGIN], 1	;@01488
ifdef	TC101
	je	@@9	;~00FF0
else
	jae	@@9	;@0148D
endif
	mov	word ptr ds:[MODULE_LIBRARY_PAGE], 0	;@0148F
	cmp	word ptr [si], 4101h	;@01495
	jne	@@10	;@01499
	push	ax	;@0149B
	push	cx	;@0149C
	push	si	;@0149D
	push	di	;@0149E
	mov	word ptr ds:[MODULE_NAME_BUFFER], 4101h	;@0149F
	push	ds	;@014A5
	pop	es	;@014A6
ifdef	TC101
	mov	bx, word ptr ds:[FILE_CACHING_ENABLED+2]	;~0100A
	lds	si, dword ptr ds:[DATA_SEGMENT_PTR]	;~0100E
	mov	ds, word ptr [si]	;~01012
else
	mov	bx, INPUT_FILE_NAME	;@014A7
endif
	mov	si, bx	;@014AA
@@2:	cmp	byte ptr [bx], 3Ah	;@014AC
	je	@@3	;@014AF
	cmp	byte ptr [bx], 5Ch	;@014B1
	je	@@3	;@014B4
	cmp	byte ptr [bx], 2Fh	;@014B6
	jne	@@4	;@014B9
@@3:	lea	si, [bx+1]	;@014BB
@@4:	cmp	byte ptr [bx], 0	;@014BE
	je	@@5	;@014C1
	inc	bx	;@014C3
	jmp	@@2	;@014C4
@@5:	mov	cx, bx	;@014C6
	sub	cx, si	;@014C8
	je	@@8	;@014CA
@@6:	dec	bx	;@014CC
	cmp	bx, si	;@014CD
	jb	@@7	;@014CF
	cmp	byte ptr [bx], 2Eh	;@014D1
	jne	@@6	;@014D4
	mov	cx, bx	;@014D6
	sub	cx, si	;@014D8
@@7:	mov	di, MODULE_NAME_BUFFER	;@014DA
	cld	;@014DD
	mov	al, cl	;@014DE
	stosb	;@014E0
	rep movsb	;@014E1
@@8:	push	es	;@014E3
	pop	ds	;@014E4
	mov	si, MODULE_NAME_BUFFER	;@014E5
	call	GET_NAME_DS	;@014E8
	pop	di	;@014EB
	pop	si	;@014EC
	pop	cx	;@014ED
	pop	ax	;@014EE
	add	si, 2	;@014EF
	jmp	short @@11	;@014F2
@@9:	mov	ax, si	;@014F4
	sub	ax, INPUT_BUFFER+3	;@014F6
	sbb	dx, dx	;@014F9
	add	ax, word ptr ds:[BUFFER_FILE_POS]	;@014FB
	adc	dx, word ptr ds:[BUFFER_FILE_POS+2]	;@014FF
	div	word ptr ds:[LIBRARY_PAGE_SIZE]	;@01503
	mov	word ptr ds:[MODULE_LIBRARY_PAGE], ax	;@01507
	mov	ah, 40h	;@0150A
@@10:	call	GET_NAME_DS	;@0150C
@@11:	push	ds	;@0150F
	pop	es	;@01510
	mov	di, MODULE_NAME	;@01511
	mov	ax, bx	;@01514
	stosw	;@01516
	mov	ax, word ptr ds:[SEGDEF_TABLE_END]	;@01517
	stosw	;@0151A
	mov	ax, word ptr ds:[EXTERN_TABLE_END]	;@0151B
	stosw	;@0151E
	mov	ax, word ptr ds:[MODULE_GROUPS_END]	;@0151F
	stosw	;@01522
	mov	ax, word ptr ds:[DEBUG_SCOPE_TABLE_END]	;@01523
	stosw	;@01526
ifdef	TC101
	mov	al, byte ptr ds:[MODULE_ORIGIN]	;~01091
	mov	ah, 0	;~01094
else
	xor	ax, ax	;@01527
	cmp	byte ptr ds:[MODULE_ORIGIN], 2	;@01529
	jne	@@12	;@0152E
	inc	ax	;@01530
endif
@@12:	stosw	;@01531
	inc	di	;@01532
	inc	di	;@01533
	xor	ax, ax	;@01534
ifdef	TC101
	mov	cx, 24h	;~0109B
else
	mov	cx, 2Ah	;@01536
endif
	rep stosb	;@01539
	mov	word ptr ds:[DEBUG_SCOPE_DEPTH], ax	;@0153B
	mov	di, DEBUG_SEGMENT_BITMAP	;@0153E
	mov	cx, 40h	;@01541
	rep stosw	;@01544
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh	;@01546
	mov	word ptr ds:[CURRENT_SOURCE_FILE], 0FFFFh	;@0154C
	mov	word ptr ds:[LOCAL_SYMBOL_COUNT], 0	;@01552
	mov	word ptr ds:[HAS_SCOPE_CLASSES], 0	;@01558
	jmp	LEAVE_REST_OF_RECORD	;@0155E
; COMENT: pass 1, COMENT (88h): Microsoft and Borland comment classes.
COMENT:	lodsw	;@01561
ifndef	TC101
	cmp	byte ptr ds:[PASS_TWO_FLAG], 0	;@01562
	jne	@@1	;@01567
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@01569
	je	@@1	;@0156E
	cmp	ah, 0A0h	;@01570
	jne	@@1	;@01573
	call	COMENT_A0	;@01575
	jmp	@@13	;@01578
endif
@@1:	mov	dx, offset LIB_EXTENSION	;@0157B
	or	ah, ah	;@0157E
	je	@@5	;@01580
	cmp	ah, 0A1h	;@01582
	je	@@6	;@01585
	cmp	ah, 9Fh	;@01587
	je	@@7	;@0158A
	xor	dx, dx	;@0158C
	cmp	ah, 0B4h	;@0158E
	je	@@7	;@01591
ifdef	IDE
	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;+05D0
else
ifndef	TC101
	cmp	byte ptr ds:[HONOR_DOSSEG], 1	;@01593
endif
endif
ifndef	IDE
ifndef	TC101
	jne	@@2	;@01598
endif
	cmp	ah, 9Eh	;@0159A
	je	@@4	;@0159D
@@2:	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@0159F
endif
	je	@@3	;@015A4
	mov	bl, ah	;@015A6
	xor	bh, bh	;@015A8
	sub	bx, 0E0h	;@015AA
	jl	@@3	;@015AE
	cmp	bx, 19h	;@015B0
	jae	@@3	;@015B3
	mov	di, MODULE_NAME	;@015B5
	shl	bx, 1	;@015B8
	call	word ptr cs:PASS1_COMENT_CLASSES[bx]	;@015BA
	mov	byte ptr ds:[MODULE_DEBUG_KIND], 4	;@015BF
@@3:	jmp	@@13	;@015C4
ifndef	IDE
@@4:	mov	byte ptr ds:[DOSSEG_ORDER], 1	;@015C7
	jmp	@@13	;@015CC
endif
@@5:	jmp	@@13	;@015CF
@@6:	or	byte ptr ds:[MODULE_NEW_OMF_FLAG], 1	;@015D2
	jmp	@@13	;@015D7
@@7:	cmp	byte ptr ds:[NO_DEFAULT_LIBRARIES], 1	;@015DA
	je	@@3	;@015DF
	cmp	word ptr ds:[DEFAULT_LIB_SLOTS_LEFT], 0	;@015E1
	je	@@3	;@015E6
	mov	di, word ptr ds:[DEFAULT_LIB_NAMES_FREE]	;@015E8
	push	ds	;@015EC
	pop	es	;@015ED
	inc	di	;@015EE
	inc	di	;@015EF
	mov	cx, word ptr ds:[RECORD_END]	;@015F0
	sub	cx, si	;@015F4
	xor	bl, bl	;@015F6
@@8:	lodsb	;@015F8
ifdef	IDE
	cmp	al, 61h	;+0622
else
	cmp	al, 41h	;@015F9
endif
	jb	@@9	;@015FB
ifdef	IDE
	cmp	al, 7Ah	;+0626
else
	cmp	al, 5Ah	;@015FD
endif
	ja	@@9	;@015FF
ifdef	IDE
	sub	al, 20h	;+062A
else
	add	al, 20h	;@01601
endif
@@9:	cmp	di, word ptr ds:[DEFAULT_LIB_NAMES_END]	;@01603
	jae	@@13	;@01607
	stosb	;@01609
	cmp	al, 5Ch	;@0160A
	je	@@10	;@0160C
	cmp	al, 3Ah	;@0160E
	je	@@10	;@01610
	cmp	al, 2Fh	;@01612
	je	@@10	;@01614
	cmp	al, 2Eh	;@01616
	jne	@@11	;@01618
	mov	bl, 1	;@0161A
	jmp	short @@11	;@0161C
@@10:	xor	bl, bl	;@0161E
@@11:	loop	@@8	;@01620
	and	dx, dx	;@01622
	je	@@12	;@01624
	and	bl, bl	;@01626
	jne	@@12	;@01628
	lea	ax, [di+4]	;@0162A
	cmp	ax, word ptr ds:[DEFAULT_LIB_NAMES_END]	;@0162D
	jae	@@13	;@01631
	mov	si, dx	;@01633
	push	ds	;@01635
	push	cs	;@01636
	pop	ds	;@01637
	movsw	;@01638
	movsw	;@01639
	pop	ds	;@0163A
@@12:	cmp	di, word ptr ds:[DEFAULT_LIB_NAMES_END]	;@0163B
	jae	@@13	;@0163F
	sub	al, al	;@01641
	stosb	;@01643
	mov	cx, di	;@01644
	mov	di, word ptr ds:[DEFAULT_LIB_NAMES_FREE]	;@01646
	inc	di	;@0164A
	inc	di	;@0164B
	sub	cx, di	;@0164C
	push	ds	;@0164E
	mov	si, OBJ_FILE_LIST	;@0164F
	call	@@14	;@01652
	pop	ds	;@01655
	jb	@@13	;@01656
	push	ds	;@01658
	mov	si, LIBRARY_LIST	;@01659
	call	@@14	;@0165C
	pop	ds	;@0165F
	jb	@@13	;@01660
	add	di, cx	;@01662
	xchg	word ptr ds:[DEFAULT_LIB_NAMES_FREE], di	;@01664
ifndef	IDE
	push	si	;@01668
	mov	si, word ptr ds:[FILE_LIST_TAIL]	;@01669
	mov	word ptr [si], di	;@0166D
	mov	word ptr ds:[FILE_LIST_TAIL], di	;@0166F
	mov	word ptr [di], 0	;@01673
	pop	si	;@01677
endif
	dec	word ptr ds:[DEFAULT_LIB_SLOTS_LEFT]	;@01678
@@13:	jmp	LEAVE_REST_OF_RECORD	;@0167C
@@14:	mov	si, word ptr [si]	;@0167F
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@01681
	mov	ds, word ptr [bx]	;@01685
@@15:	cmp	si, 0	;@01687
	je	@@16	;@0168A
	push	word ptr [si]	;@0168C
	push	di	;@0168E
	push	cx	;@0168F
	inc	si	;@01690
	inc	si	;@01691
	repe cmpsb	;@01692
	pop	cx	;@01694
	pop	di	;@01695
	pop	si	;@01696
	jne	@@15	;@01697
	stc	;@01699
	ret	;@0169A
@@16:	clc	;@0169B
	ret	;@0169C
; MODEND: pass 1, MODEND (8Ah): the end of a module, and its start address.
MODEND:	inc	byte ptr ds:[MODULE_NESTING]	;@0169D
	mov	al, byte ptr [si]	;@016A1
	cmp	al, 0C1h	;@016A3
	jne	@@1	;@016A5
	cmp	word ptr ds:[START_MODULE], -1	;@016A7
	jne	@@1	;@016AC
	mov	di, word ptr ds:[CURRENT_MODULE_NUMBER]	;@016AE
	mov	word ptr ds:[START_MODULE], di	;@016B2
ifndef	IDE
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@016B6
	jne	@@1	;@016BB
	inc	si	;@016BD
	call	DECODE_START	;@016BE
	mov	word ptr ds:[COM_ENTRY_OFFSET], cx	;@016C1
endif
@@1:	mov	ax, word ptr ds:[SEGDEF_COUNT]	;@016C5
	cmp	byte ptr ds:[TRIM_MODULE_SEGMENTS], 1	;@016C8
	jne	@@2	;@016CD
	cmp	ax, word ptr ds:[LAST_NEEDED_SEGMENT]	;@016CF
	jbe	@@2	;@016D3
	sub	ax, word ptr ds:[LAST_NEEDED_SEGMENT]	;@016D5
	nop	;@016D9
	mov	ah, size SEGMENT_ENTRY	;@016DA
	mul	ah	;@016DC
	nop	;@016DE
ifndef	TC101
	sub	word ptr ds:[SEGDEF_TABLE_END], ax	;@016DF
endif
	sub	word ptr ds:[SEGMENT_TABLE_END], ax	;@016E3
	mov	ax, word ptr ds:[LAST_NEEDED_SEGMENT]	;@016E7
@@2:	mov	word ptr ds:[MODULE_SEGMENT_COUNT], ax	;@016EA
	mov	bl, byte ptr ds:[MODULE_DEBUG_KIND]	;@016ED
	and	bx, 0FFh	;@016F1
ifdef	TC101
	je	@@6	;~01236
else
	je	@@4	;@016F5
endif
	cmp	word ptr ds:[HAS_SCOPE_CLASSES], 0	;@016F7
	je	@@3	;@016FC
	or	byte ptr ds:[MODULE_COMPILE_FLAGS], 80h	;@016FE
@@3:	mov	ax, word ptr ds:[MODULE_DEBUG_SEGMENTS]	;@01703
	and	ax, ax	;@01706
ifdef	TC101
	je	@@6	;~01249
else
	je	@@4	;@01708
endif
	push	bx	;@0170A
	call	MARK_BITMAP_SEGMENTS	;@0170B
	pop	bx	;@0170E
ifdef	TC101
@@6:	mov	ax, word ptr ds:[LOCAL_SYMBOL_COUNT]	;~01250
	cmp	ax, word ptr ds:[MAX_MODULE_LOCALS]	;~01253
else
@@4:	mov	ax, word ptr ds:[LOCAL_SYMBOL_COUNT]	;@0170F
	cmp	ax, word ptr ds:[MAX_MODULE_LOCALS]	;@01712
	jbe	@@5	;@01716
	mov	word ptr ds:[MAX_MODULE_LOCALS], ax	;@01718
@@5:	mov	ax, word ptr ds:[MODULE_COVERAGE_SIZE]	;@0171B
	cmp	ax, word ptr ds:[MAX_COVERAGE_OFFSETS]	;@0171E
	jbe	@@6	;@01722
	mov	word ptr ds:[MAX_COVERAGE_OFFSETS], ax	;@01724
@@6:	mov	ax, word ptr ds:[MODULE_COVERAGE_COUNT]	;@01727
	cmp	ax, word ptr ds:[MAX_COVERAGE_RECORDS]	;@0172A
endif
	jbe	@@7	;@0172E
ifdef	TC101
	mov	word ptr ds:[MAX_MODULE_LOCALS], ax	;~01259
else
	mov	word ptr ds:[MAX_COVERAGE_RECORDS], ax	;@01730
endif
@@7:	mov	ax, word ptr ds:[MODULE_TYPE_COUNT]	;@01733
	add	word ptr ds:[MODULE_TYPE_BASE], ax	;@01736
	mov	cx, word ptr cs:MODULE_ENTRY_SIZES[bx]	;@0173A
ifdef	TC101
	mov	di, cx	;~01268
	push	di	;~0126A
	mov	di, MODULE_POOLS	;~0126B
	call	ALLOC_FROM_POOL	;~0126E
	jae	@@10	;~01271
else
	push	bx	;@0173F
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]	;@01740
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]	;@01744
	add	di, cx	;@01747
	cmp	di, word ptr [bx]	;@01749
	jbe	@@8	;@0174B
	call	POOL_ALLOC_CHAIN	;@0174D
	pop	bx	;@01750
	jae	@@9	;@01751
endif
	call	FAIL_POOL_FULL	;@01753
ifndef	TC101
@@8:	xchg	word ptr [bx+PL_FREE], di	;@01756
	RELOADSEG	es, <bx+4>	;+0763
	pop	bx	;@01759
@@9:	mov	word ptr ds:[LAST_MODULE_ENTRY], di	;@0175A
	mov	si, di	;@0175E
	and	si, 3	;@01760
	shl	si, 1	;@01763
	shl	si, 1	;@01765
	shl	si, 1	;@01767
	lea	si, [si+MODULE_POOLS]	;@01769
	mov	si, word ptr [si+PL_FREE]	;@0176D
	mov	word ptr ds:[CURRENT_MODULE_NUMBER], si	;@01770
	add	si, size MODULE_ENTRY	;@01774
	cmp	si, -80h	;@01777
	jbe	@@10	;@0177A
	and	si, 3	;@0177C
	inc	si	;@0177F
	mov	word ptr ds:[CURRENT_MODULE_NUMBER], si	;@01780
	mov	si, di	;@01784
	and	si, 3	;@01786
	shl	si, 1	;@01789
	shl	si, 1	;@0178B
	shl	si, 1	;@0178D
	lea	si, [si+MODULE_POOLS]	;@0178F
	mov	word ptr [si+PL_FREE], 0FF80h	;@01793
endif
@@10:	mov	si, MODULE_NAME	;@01798
	shr	cx, 1	;@0179B
	rep movsw	;@0179D
	rcl	cx, 1	;@0179F
	rep movsb	;@017A1
ifdef	TC101
	cmp	byte ptr ds:[MODULE_ORIGIN], 1	;~01281
	jne	@@13	;~01286
else
	cmp	byte ptr ds:[MODULE_ORIGIN], 0	;@017A3
	je	@@13	;@017A8
endif
	mov	si, word ptr ds:[RECORD_END]	;@017AA
	inc	si	;@017AE
	push	ds	;@017AF
	pop	es	;@017B0
@@11:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@017B1
	sub	cx, si	;@017B5
	cmp	cx, 2	;@017B7
	jae	@@12	;@017BA
	call	READ_MORE_INPUT	;@017BC
	jmp	@@11	;@017BF
@@12:	sub	ax, ax	;@017C1
	mov	di, si	;@017C3
	shr	cx, 1	;@017C5
	repe scasw	;@017C7
	mov	si, di	;@017C9
	je	@@11	;@017CB
	dec	si	;@017CD
	dec	si	;@017CE
	cmp	byte ptr [si], 1	;@017CF
	adc	si, ax	;@017D2
	jmp	NEXT_RECORD	;@017D4
@@13:	ret	;@017D7
; MAKE_SYMBOL: a new symbol entry ([SYMBOL_ENTRY_SIZE] bytes) at ES:DI from the symbol pool
; ([SYMBOL_POOL_CURRENT], chained on when full; else GOTO_TABLES_FULL), cleared but for
; SY_STUB_OFFSET and SY_NEXT_IN_SEGMENT (FFFFh), and kept in LAST_SYMBOL.
MAKE_SYMBOL:	push	ax	;@017D8
	push	cx	;@017D9
	mov	cx, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@017DA
	push	bx	;@017DE
	mov	bx, word ptr ds:[SYMBOL_POOL_CURRENT]	;@017DF
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]	;@017E3
	add	di, cx	;@017E6
	cmp	di, word ptr [bx]	;@017E8
	ja	@@2	;@017EA
	xchg	word ptr [bx+PL_FREE], di	;@017EC
	RELOADSEG	es, <bx+4>	;+0803
	pop	bx	;@017EF
@@1:	mov	word ptr ds:[LAST_SYMBOL], di	;@017F0
	push	di	;@017F4
	mov	al, 0	;@017F5
	cld	;@017F7
	rep stosb	;@017F8
	pop	di	;@017FA
	dec	word ptr es:[di+SY_STUB_OFFSET]	;@017FB
	dec	word ptr es:[di+SY_NEXT_IN_SEGMENT]	;@017FF
	pop	cx	;@01803
	pop	ax	;@01804
	ret	;@01805
@@2:	call	POOL_ALLOC_CHAIN	;@01806
	pop	bx	;@01809
	jae	@@1	;@0180A
	jmp GOTO_TABLES_FULL	;@0180C
; ADDEXTERN: give the name at ES:BX a symbol if it has none (flags DL), and append the
; symbol to the module's list of externals (EXTERN_TABLE_SEG).
ADDEXTERN:	mov	ax, word ptr es:[bx]	;@0180F
	cmp	ax, 0FFFFh	;@01812
ifdef	TC101
	jne	@@4	;~012F3
else
	jne	@@1	;@01815
endif
	call	MAKE_SYMBOL	;@01817
	or	byte ptr es:[di+SY_FLAGS], dl	;@0181A
	mov	word ptr es:[di+SY_NAME], bx	;@0181E
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@01822
	mov	word ptr es:[di+SY_MODULE], ax	;@01825
	xchg	ax, di	;@01829
	push	bx	;@0182A
	and	bx, 3	;@0182B
	shl	bx, 1	;@0182E
	shl	bx, 1	;@01830
	shl	bx, 1	;@01832
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@01834
	pop	bx	;@01838
	mov	word ptr es:[bx], ax	;@01839
@@1:	TOUCHTAB	<EXTERN_TABLE_SEG>
@@4:	les	di, dword ptr ds:[EXTERN_TABLE_END]	;@0183C
	add	di, 2	;@01840
	cmp	di, word ptr ds:[EXTERN_TABLE_LIMIT]	;@01843
	jbe	@@2	;@01847
	mov	di, 2	;@01849
	push	di	;@0184C
	mov	di, EXTERN_TABLE_LIMIT	;@0184D
	call	ALLOC_FROM_POOL	;@01850
ifdef	TC101
	jae	@@5	;~01331
else
	jae	@@3	;@01853
endif
	call	FAIL_POOL_FULL	;@01855
@@2:	xchg	word ptr ds:[EXTERN_TABLE_END], di	;@01858
ifdef	IDE3
	RELOADTAB	es, <EXTERN_TABLE_SEG>
endif
ifndef	TC101
	RELOADTAB	es, <EXTERN_TABLE_SEG>	;+0881
@@3:	mov	word ptr ds:[EXTERN_LIST_TAIL], di	;@0185C
endif
@@5:	mov	word ptr es:[di], ax	;@01860
	ret	;@01863
; P1_EXTDEF_NAMES: the names of an EXTDEF or LEXTDEF record (DL: their flags).
P1_EXTDEF_NAMES:	mov	bx, word ptr ds:[LAST_EXTERN_NAME]	;@01864
	or	dl, 10h	;@01868
	jmp	short @@3	;@0186B
@@1:	test	dl, 4	;@0186D
	je	@@2	;@01870
	call	QUALIFY_LOCAL_NAME	;@01872
@@2:	mov	ah, 0	;@01875
	call	GET_NAME_DS	;@01877
	call	ADDEXTERN	;@0187A
	cmp	byte ptr [si], 80h	;@0187D
	sbb	si, -2	;@01880
@@3:	cmp	si, word ptr ds:[RECORD_END]	;@01883
	jb	@@1	;@01887
	mov	word ptr ds:[LAST_EXTERN_NAME], bx	;@01889
	jmp	LEAVE_REST_OF_RECORD	;@0188D
; EXTDEF: pass 1, EXTDEF (8Ch): external names.
EXTDEF:	mov	dl, 0	;@01890
	jmp	P1_EXTDEF_NAMES	;@01892
; LEXTDEF: pass 1, LEXTDEF (B4h): module-local external names.
LEXTDEF:	mov	dl, 4	;@01894
	jmp	P1_EXTDEF_NAMES	;@01896
; READ_PUBDEF_BASE: skip a PUBDEF's group index and read its segment index. Returns in AX
; the segment's 10-byte entry (MODULE_SEGMENT_BASE + 10*(index-1), an 8-bit multiply) with DL 0,
; raising LAST_NEEDED_SEGMENT to the index; for index 0 (absolute base) DL 2 and AX 0 (the frame
; word is read and discarded); FFFFh for an index above 4000h.
READ_PUBDEF_BASE:	cmp	byte ptr [si], 80h	;@01898
	sbb	si, -2	;@0189B
	sub	bx, bx	;@0189E
	add	bl, byte ptr [si]	;@018A0
	jge	@@1	;@018A2
	inc	si	;@018A4
	sub	bl, 80h	;@018A5
	mov	bh, bl	;@018A8
	mov	bl, byte ptr [si]	;@018AA
@@1:	inc	si	;@018AC
	or	bx, bx	;@018AD
	jne	@@2	;@018AF
	mov	dl, 2	;@018B1
	lodsw	;@018B3
	sub	ax, ax	;@018B4
	jmp	short @@4	;@018B6
@@2:	mov	dl, 0	;@018B8
ifndef	TC101
	cmp	bx, 4000h	;@018BA
	jg	@@5	;@018BE
endif
	cmp	bx, word ptr ds:[LAST_NEEDED_SEGMENT]	;@018C0
	jbe	@@3	;@018C4
	mov	word ptr ds:[LAST_NEEDED_SEGMENT], bx	;@018C6
@@3:	dec	bx	;@018CA
	xchg	ax, bx	;@018CB
	mov	ah, size SEGMENT_ENTRY	;@018CC
	mul	ah	;@018CE
	xchg	ax, bx	;@018D0
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@018D1
	xchg	ax, bx	;@018D5
@@4:	ret	;@018D6
ifndef	TC101
@@5:	mov	ax, 0FFFFh	;@018D7
	jmp	@@4	;@018DA
endif
; SYMBOL_MODULE_OF_NAME: for the name entry BX, the module that defines its symbol (SY_MODULE), in SI
; (DEF_PUBLIC, for the duplicate message).
SYMBOL_MODULE_OF_NAME:	push	bx	;@018DC
	and	bx, 3	;@018DD
	shl	bx, 1	;@018E0
	shl	bx, 1	;@018E2
	shl	bx, 1	;@018E4
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@018E6
	pop	bx	;@018EA
	mov	si, word ptr es:[bx]	;@018EB
	push	si	;@018EE
	and	si, 3	;@018EF
	shl	si, 1	;@018F2
	shl	si, 1	;@018F4
	shl	si, 1	;@018F6
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@018F8
	pop	si	;@018FC
	mov	si, word ptr es:[si+SY_MODULE]	;@018FD
	ret	;@01901
; DEF_PUBLIC: define the public name at ES:BX from PUBDEF_BASE_SEGMENT, PUBLIC_OFFSET and
; PUBLIC_FLAGS, in a new symbol or over an external or a not yet allocated communal; a public of an
; overlay-class segment is chained on its SG_PUBLICS. A second definition is an error ("%s defined
; in module %s is duplicated"); in a library module (MODULE_ORIGIN 2) it is ignored, or a warning
; with /d.
DEF_PUBLIC:	cmp	word ptr es:[bx], -1	;@01902
	je	@@1	;@01906
ifdef	TL3
	db	0E9h	;~013D7
	dw	@@6-$-2	; jmp near ptr: TASM would make it short
else
	jmp	@@6	;@01908
endif
@@1:	call	MAKE_SYMBOL	;@0190B
@@2:	mov	word ptr ds:[LAST_SYMBOL], di	;@0190E
	mov	ax, word ptr ds:[PUBDEF_BASE_SEGMENT]	;@01912
	mov	word ptr es:[di], ax	;@01915
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@01918
	mov	word ptr es:[di+SY_MODULE], ax	;@0191B
	mov	ax, word ptr ds:[PUBLIC_OFFSET]	;@0191F
	mov	word ptr es:[di+SY_OFFSET], ax	;@01922
ifndef	IDE
	mov	ax, word ptr ds:[PUBLIC_OFFSET+2]	;@01926
	mov	word ptr es:[di+SY_OFFSET+2], ax	;@01929
endif
	mov	word ptr es:[di+SY_NAME], bx	;@0192D
	mov	al, byte ptr ds:[PUBLIC_FLAGS]	;@01931
	mov	byte ptr es:[di+SY_FLAGS], al	;@01934
	test	al, 2	;@01938
	je	@@3	;@0193A
	mov	byte ptr es:[di+SY_DEBUG_FLAGS], 5	;@0193C
@@3:	mov	dx, 0FFFFh	;@01941
	push	bx	;@01944
	test	al, 2	;@01945
	jne	@@4	;@01947
ifdef	TC101
	LOADTAB	es, SEGDEF_TABLE_SEG	;~01418
endif
	mov	bx, word ptr ds:[PUBDEF_BASE_SEGMENT]	;@01949
	mov	cx, word ptr ds:[OVERLAY_CLASS_NAME]	;@0194D
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@01951
endif
	cmp	cx, word ptr es:[bx+SD_CLASS]	;@01955
	jne	@@4	;@01959
	mov	dx, di	;@0195B
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0195D
endif
	xchg	word ptr es:[bx+SG_PUBLICS], dx	;@01961
	push	di	;@01965
	and	di, 3	;@01966
	shl	di, 1	;@01969
	shl	di, 1	;@0196B
	shl	di, 1	;@0196D
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@0196F
	pop	di	;@01973
	mov	word ptr es:[di+SY_NEXT_IN_SEGMENT], dx	;@01974
@@4:	pop	bx	;@01978
	push	bx	;@01979
	and	bx, 3	;@0197A
	shl	bx, 1	;@0197D
	shl	bx, 1	;@0197F
	shl	bx, 1	;@01981
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@01983
	pop	bx	;@01987
	mov	word ptr es:[bx], di	;@01988
@@5:	ret	;@0198B
@@6:	mov	di, word ptr es:[bx]	;@0198C
	push	di	;@0198F
	and	di, 3	;@01990
	shl	di, 1	;@01993
	shl	di, 1	;@01995
	shl	di, 1	;@01997
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@01999
	pop	di	;@0199D
	test	byte ptr es:[di+SY_FLAGS], SYF_COMMUNAL or SYF_EXTERNAL	;@0199E
	je	@@8	;@019A3
	test	byte ptr es:[di+SY_FLAGS], SYF_EXTERNAL	;@019A5
	je	@@7	;@019AA
	jmp	@@2	;@019AC
@@7:	cmp	word ptr es:[di], -2	;@019AF
	jb	@@8	;@019B3
	jmp	@@2	;@019B5
@@8:	cmp	byte ptr ds:[MODULE_ORIGIN], 1	;@019B8
ifdef	TC101
	jne	@@9	;~01488
else
	jbe	@@9	;@019BD
endif
	cmp	byte ptr ds:[WARN_DUPLICATE_SYMBOLS], 1	;@019BF
	jne	@@5	;@019C4
@@9:	push	si	;@019C6
	push	di	;@019C7
ifdef	IDE3
; the IDE's message; then the text for the map file, as in the other program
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
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>
	pop	si
	cmp	byte ptr es:[si+NM_TEXT], 40h
	je	@@20
	call	TAKE_NAME
	jmp	short @@21
@@20:	call	UNMANGLE_NAME
@@21:	pop	si
	mov	word ptr ds:[MESSAGE_KIND], 1
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	and	si, -2
	cmp	si, word ptr ds:[CURRENT_MODULE_NUMBER]
	je	@@23
	LOADTAB	es, MODULE_POOL_SEGMENTS
	mov	si, word ptr es:[si]
	mov	di, MESSAGE_NAME_2
	call	TAKE_NAME
	push	ds
	mov	ax, MESSAGE_NAME_2
	push	ax
	push	ds
	mov	ax, MESSAGE_NAME_1
	push	ax
	mov	ax, M_W_DUPLICATE_IN_MODULE
	cmp	byte ptr ds:[MODULE_ORIGIN], 1
	je	@@22
	mov	byte ptr ds:[EXIT_CODE], 1
	mov	ax, M_DUPLICATE_IN_MODULE
	mov	word ptr ds:[MESSAGE_KIND], 0FFFFh
@@22:	mov	cx, 8
	call	DISPLAY_MESSAGE
	jmp	short @@25
@@23:	push	ds
	mov	ax, MESSAGE_NAME_1
	push	ax
	mov	ax, M_W_DUPLICATE
	cmp	byte ptr ds:[MODULE_ORIGIN], 1
	je	@@24
	mov	byte ptr ds:[EXIT_CODE], 1
	mov	ax, M_DUPLICATE
	mov	word ptr ds:[MESSAGE_KIND], 0FFFFh
@@24:	mov	cx, 4
	call	DISPLAY_MESSAGE
@@25:	pop	dx
	pop	ax
	pop	di
	pop	bx
endif
ifdef	TC101
	cmp	byte ptr ds:[MODULE_ORIGIN], 1	;~01493
else
	push	bx	;@019C8
	push	di	;@019C9
	push	ax	;@019CA
	push	dx	;@019CB
	push	bx	;@019CC
	call	SYMBOL_MODULE_OF_NAME	;@019CD
	mov	bx, si	;@019D0
	pop	si	;@019D2
	push	bx	;@019D3
	mov	di, MESSAGE_NAME_1	;@019D4
	push	si	;@019D7
	and	si, 3	;@019D8
	shl	si, 1	;@019DB
	shl	si, 1	;@019DD
	shl	si, 1	;@019DF
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@019E1
	pop	si	;@019E5
	cmp	byte ptr es:[si+NM_TEXT], 40h	;@019E6
endif
	je	@@10	;@019EB
ifdef	TC101
	call	BEGIN_ERROR	;~0149A
	jmp	short @@16	;~0149D
@@10:	call	BEGIN_WARNING	;~0149F
@@16:	mov	si, bx	;~014A2
	call	PUT_SYMBOL_NAME	;~014A4
	call	SYMBOL_MODULE_OF_NAME	;~014A7
else
	call	TAKE_NAME	;@019ED
	jmp	short @@11	;@019F0
@@10:	call	UNMANGLE_NAME	;@019F2
@@11:	pop	si	;@019F5
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@019F6
	and	si, -2	;@019FC
endif
	cmp	si, word ptr ds:[CURRENT_MODULE_NUMBER]	;@019FF
ifdef	TC101
	je	@@17	;~014AE
else
	je	@@13	;@01A03
endif
	push	si	;@01A05
ifdef	TC101
	call	PUT_INLINE	;~014B1
	db	19, ' defined in module '	;~014B4
else
	and	si, 3	;@01A06
	shl	si, 1	;@01A09
	shl	si, 1	;@01A0B
	shl	si, 1	;@01A0D
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@01A0F
endif
	pop	si	;@01A13
ifdef	TC101
	call	PUT_OTHER_MODULE_NAME	;~014C9
@@17:	call	PUT_INLINE	;~014CC
	db	25, ' is duplicated in module '	;~014CF
	call	WRITE_NAME_OF_MODULE	;~014E9
	call	CLOSE_LINE	;~014EC
else
	mov	si, word ptr es:[si]	;@01A14
	mov	di, MESSAGE_NAME_2	;@01A17
	call	TAKE_NAME	;@01A1A
	push	ds	;@01A1D
	mov	ax, MESSAGE_NAME_2	;@01A1E
	push	ax	;@01A21
	push	ds	;@01A22
	mov	ax, MESSAGE_NAME_1	;@01A23
	push	ax	;@01A26
	mov	cx, 8	;@01A27
	push	cx	;@01A2A
	cmp	byte ptr ds:[MODULE_ORIGIN], 2	;@01A2B
	je	@@12	;@01A30
	mov	ax, M_DUPLICATE_IN_MODULE	;@01A32
	push	ax	;@01A35
	call	ERROR	;@01A36
	jmp	short @@15	;@01A39
@@12:	mov	ax, M_W_DUPLICATE_IN_MODULE	;@01A3B
	push	ax	;@01A3E
	call	WARNING	;@01A3F
	jmp	short @@15	;@01A42
@@13:	push	ds	;@01A44
	mov	ax, MESSAGE_NAME_1	;@01A45
	push	ax	;@01A48
	mov	cx, 4	;@01A49
	push	cx	;@01A4C
	cmp	byte ptr ds:[MODULE_ORIGIN], 2	;@01A4D
	je	@@14	;@01A52
	mov	ax, M_DUPLICATE	;@01A54
	push	ax	;@01A57
	call	ERROR	;@01A58
	jmp	short @@15	;@01A5B
@@14:	mov	ax, M_W_DUPLICATE	;@01A5D
	push	ax	;@01A60
	call	WARNING	;@01A61
@@15:	pop	dx	;@01A64
	pop	ax	;@01A65
	pop	di	;@01A66
	pop	bx	;@01A67
endif
	pop	di	;@01A68
	pop	si	;@01A69
	jmp	@@5	;@01A6A
; P1_PUBDEF_NAMES: the names of a PUBDEF or LPUBDEF record (AL: flags, 4 local): the base
; (READ_PUBDEF_BASE), then DEF_PUBLIC for each name and offset, unless the base index was above
; 4000h. For a DLL a public WEP is defined as __WEP unless PUBDEF_ALIAS_COUNT is FFh.
P1_PUBDEF_NAMES:	mov	byte ptr ds:[PUBLIC_FLAGS], al	;@01A6D
	call	READ_PUBDEF_BASE	;@01A70
	or	byte ptr ds:[PUBLIC_FLAGS], dl	;@01A73
	mov	word ptr ds:[PUBDEF_BASE_SEGMENT], ax	;@01A77
	jmp	short @@6	;@01A7A
@@1:	test	byte ptr ds:[PUBLIC_FLAGS], 4	;@01A7C
	je	@@2	;@01A81
	call	QUALIFY_LOCAL_NAME	;@01A83
@@2:	mov	ah, 0	;@01A86
	call	GET_NAME_DS	;@01A88
ifndef	TC101
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@01A8B
	jne	@@4	;@01A90
	cmp	bx, word ptr ds:[WEP_NAME]	;@01A92
	jne	@@4	;@01A96
	cmp	byte ptr ds:[PUBDEF_ALIAS_COUNT], 0FFh	;@01A98
	je	@@3	;@01A9D
	mov	bx, word ptr ds:[UNDERSCORE_WEP_NAME]	;@01A9F
	jmp	short @@4	;@01AA3
@@3:	inc	byte ptr ds:[PUBDEF_ALIAS_COUNT]	;@01AA5
endif
@@4:	push	bx	;@01AA9
	lodsw	;@01AAA
	mov	word ptr ds:[PUBLIC_OFFSET], ax	;@01AAB
ifndef	IDE
	xor	ax, ax	;@01AAE
	cmp	ax, word ptr ds:[RECORD_IS_32BIT]	;@01AB0
	je	@@5	;@01AB4
	lodsw	;@01AB6
@@5:	mov	word ptr ds:[PUBLIC_OFFSET+2], ax	;@01AB7
endif
	cmp	byte ptr [si], 80h	;@01ABA
	sbb	si, -2	;@01ABD
	pop	bx	;@01AC0
ifndef	TC101
	cmp	word ptr ds:[PUBDEF_BASE_SEGMENT], -1	;@01AC1
	je	@@6	;@01AC6
endif
	call	DEF_PUBLIC	;@01AC8
@@6:	cmp	si, word ptr ds:[RECORD_END]	;@01ACB
	jb	@@1	;@01ACF
	jmp	LEAVE_REST_OF_RECORD	;@01AD1
; PUBDEF: pass 1, PUBDEF (90h): public names.
PUBDEF:	sub	ax, ax	;@01AD4
	jmp	P1_PUBDEF_NAMES	;@01AD6
; LPUBDEF_1: pass 1, LPUBDEF (B6h, and 92h): module-local public names.
LPUBDEF_1:	mov	ax, 4	;@01AD8
	jmp	P1_PUBDEF_NAMES	;@01ADB
; MARK_DEBUG_SEGMENT: set the bit of segment index BX (from 1) in DEBUG_SEGMENT_BITMAP, the
; module's segments that have debug information (counting new ones in [MODULE_DEBUG_SEGMENTS]).
MARK_DEBUG_SEGMENT:	push	si	;@01ADD
	dec	bx	;@01ADE
	cmp	bx, 400h	;@01ADF
	jae	@@2	;@01AE3
	mov	si, bx	;@01AE5
	and	si, 7	;@01AE7
	shr	bx, 1	;@01AEA
	shr	bx, 1	;@01AEC
	shr	bx, 1	;@01AEE
	mov	al, byte ptr cs:BIT_MASKS[si]	;@01AF0
	test	byte ptr [bx+DEBUG_SEGMENT_BITMAP], al	;@01AF5
	jne	@@1	;@01AF9
	inc	word ptr ds:[MODULE_DEBUG_SEGMENTS]	;@01AFB
	or	byte ptr [bx+DEBUG_SEGMENT_BITMAP], al	;@01AFF
@@1:	pop	si	;@01B03
	ret	;@01B04
@@2:	call	CORRUPT_OBJECT	;@01B05
; BIT_MASKS: the eight single-bit masks, 1 to 80h.
BIT_MASKS	db	1, 2, 4, 8, 10h, 20h, 40h, 80h	;@01B08
; LINNUM: pass 1, LINNUM (94h): count the lines and the correlation, and the source file when there is a new one.
LINNUM:	cmp	byte ptr [si], 80h	;@01B10
	sbb	si, -2	;@01B13
	sub	bx, bx	;@01B16
	add	bl, byte ptr [si]	;@01B18
	jge	@@1	;@01B1A
	inc	si	;@01B1C
	sub	bl, 80h	;@01B1D
	mov	bh, bl	;@01B20
	mov	bl, byte ptr [si]	;@01B22
@@1:	inc	si	;@01B24
	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@01B25
	je	@@5	;@01B2A
	cmp	bx, 4000h	;@01B2C
	jg	@@6	;@01B30
	cmp	bx, word ptr ds:[LAST_LINNUM_SEGMENT]	;@01B32
	je	@@3	;@01B36
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], bx	;@01B38
	inc	word ptr ds:[MODULE_CORRELATIONS]	;@01B3C
	mov	ax, word ptr ds:[MODULE_CORRELATIONS]	;@01B40
	cmp	ax, word ptr ds:[MAX_MODULE_CORRELATIONS]	;@01B43
	jbe	@@2	;@01B47
	mov	word ptr ds:[MAX_MODULE_CORRELATIONS], ax	;@01B49
@@2:	call	MARK_DEBUG_SEGMENT	;@01B4C
@@3:	cmp	word ptr ds:[CURRENT_SOURCE_FILE], -1	;@01B4F
	jne	@@4	;@01B54
	inc	word ptr ds:[MODULE_SOURCE_FILES]	;@01B56
	mov	word ptr ds:[CURRENT_SOURCE_FILE], 0	;@01B5A
@@4:	mov	ax, word ptr ds:[RECORD_END]	;@01B60
	sub	ax, si	;@01B63
	shr	ax, 1	;@01B65
	shr	ax, 1	;@01B67
	add	word ptr ds:[MODULE_LINE_COUNT], ax	;@01B69
	cmp	byte ptr ds:[MODULE_DEBUG_KIND], 0	;@01B6D
	jne	@@5	;@01B72
	mov	byte ptr ds:[MODULE_DEBUG_KIND], 2	;@01B74
@@5:	jmp	LEAVE_REST_OF_RECORD	;@01B79
@@6:	call	FIND_DEBUG_SCOPE	;@01B7C
	cmp	word ptr ds:[CURRENT_SOURCE_FILE], -1	;@01B7F
	jne	@@7	;@01B84
	inc	word ptr es:[di+DSC_SOURCE_COUNT]	;@01B86
	mov	word ptr ds:[CURRENT_SOURCE_FILE], 0	;@01B8A
@@7:	mov	ax, word ptr ds:[RECORD_END]	;@01B90
	sub	ax, si	;@01B93
	shr	ax, 1	;@01B95
	shr	ax, 1	;@01B97
	add	word ptr es:[di+DSC_LINE_COUNT], ax	;@01B99
	cmp	byte ptr es:[di+DSC_DEBUG_KIND], 0	;@01B9D
	jne	@@8	;@01BA2
	mov	byte ptr es:[di+DSC_DEBUG_KIND], 2	;@01BA4
@@8:	inc	word ptr es:[di+DSC_CORREL_COUNT]	;@01BA9
	jmp	LEAVE_REST_OF_RECORD	;@01BAD
; LNAMES: pass 1, LNAMES (96h): segment, class and group names.
LNAMES:	jmp	short @@3	;@01BB0
@@1:	mov	ah, 80h	;@01BB2
	call	GET_NAME_DS	;@01BB4
	mov	di, 2	;@01BB7
	push	di	;@01BBA
	mov	di, LNAMES_TABLE_END-2	;@01BBB
	call	ALLOC_FROM_POOL	;@01BBE
	jae	@@2	;@01BC1
	call	FAIL_POOL_FULL	;@01BC3
@@2:	mov	word ptr es:[di], bx	;@01BC6
@@3:	cmp	si, word ptr ds:[RECORD_END]	;@01BC9
	jb	@@1	;@01BCD
	jmp	LEAVE_REST_OF_RECORD	;@01BCF
; NUMBER_NAME_AND_CLASS: store the name entries BX and DX at ES:DI, giving each name the next
; number (NAME_NUMBER_COUNTER) the first time it is stored; the first segment _TEXT of class CODE is
; kept in DOSSEG_PADDED_SEGMENT.
NUMBER_NAME_AND_CLASS:	mov	word ptr es:[di+SD_NAME], bx	;@01BD2
	mov	word ptr es:[di+SD_CLASS], dx	;@01BD5
ifndef	IDE
ifndef	TC101
	cmp	word ptr ds:[DOSSEG_PADDED_SEGMENT], -1	;@01BD9
	jne	@@1	;@01BDE
	cmp	bx, word ptr ds:[TEXT_NAME]	;@01BE0
	jne	@@1	;@01BE4
	cmp	dx, word ptr ds:[CODE_NAME]	;@01BE6
	jne	@@1	;@01BEA
	mov	word ptr ds:[DOSSEG_PADDED_SEGMENT], di	;@01BEC
endif
endif
@@1:	mov	ax, word ptr ds:[NAME_NUMBER_COUNTER]	;@01BF0
	push	bx	;@01BF3
	and	bx, 3	;@01BF4
	shl	bx, 1	;@01BF7
	shl	bx, 1	;@01BF9
	shl	bx, 1	;@01BFB
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@01BFD
	pop	bx	;@01C01
	cmp	word ptr es:[bx], -1	;@01C02
	jne	@@2	;@01C06
	inc	ax	;@01C08
	mov	word ptr es:[bx], ax	;@01C09
@@2:	xchg	bx, dx	;@01C0C
	push	bx	;@01C0E
	and	bx, 3	;@01C0F
	shl	bx, 1	;@01C12
	shl	bx, 1	;@01C14
	shl	bx, 1	;@01C16
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@01C18
	pop	bx	;@01C1C
	cmp	word ptr es:[bx], -1	;@01C1D
	jne	@@3	;@01C21
	inc	ax	;@01C23
	mov	word ptr es:[bx], ax	;@01C24
@@3:	mov	word ptr ds:[NAME_NUMBER_COUNTER], ax	;@01C27
	ret	;@01C2A
; SEGDEF: pass 1, SEGDEF (98h): a new segment entry with module, ACBP, the frame of an absolute
; segment, length and names (NUMBER_NAME_AND_CLASS). Under the overlay option a noted class, or a class
; ending in CODE for an FFFEh entry, becomes OVERLAY_CLASS_NAME. A segment that is not empty BSS/STACK
; sets LAST_NEEDED_SEGMENT. Alignment 6 or 7 is fatal (M_BAD_SEGMENT_DEF).
SEGDEF:	call	ALLOCATE_SEGMENT	;@01C2B
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@01C2E
	mov	word ptr es:[di+SD_MODULE], ax	;@01C31
	lodsb	;@01C35
	mov	byte ptr es:[di+SD_ACBP], al	;@01C36
	cmp	al, 0C0h	;@01C3A
	jb	@@1	;@01C3C
ifdef	TC101
	jmp	@@15	;~01689
else
	jmp	@@13	;@01C3E
endif
@@1:	test	al, 0E0h	;@01C41
	jne	@@2	;@01C43
	lodsw	;@01C45
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@01C46
endif
	mov	word ptr es:[di+SG_FRAME], ax	;@01C4A
	inc	si	;@01C4D
@@2:	lodsw	;@01C4E
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@01C4F
endif
	mov	word ptr es:[di+SD_LENGTH], ax	;@01C53
	xchg	ax, cx	;@01C57
	mov	ax, 2	;@01C58
	and	al, byte ptr es:[di+SD_ACBP]	;@01C5B
	shr	ax, 1	;@01C5F
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@01C61
	je	@@3	;@01C66
	lodsw	;@01C68
@@3:	or	cl, al	;@01C69
	mov	byte ptr es:[di+SD_LENGTH_HI], al	;@01C6B
	sub	bx, bx	;@01C6F
	add	bl, byte ptr [si]	;@01C71
	jge	@@4	;@01C73
	inc	si	;@01C75
	sub	bl, 80h	;@01C76
	mov	bh, bl	;@01C79
	mov	bl, byte ptr [si]	;@01C7B
@@4:	inc	si	;@01C7D
	dec	bx	;@01C7E
	shl	bx, 1	;@01C7F
	mov	dx, bx	;@01C81
	sub	bx, bx	;@01C83
	add	bl, byte ptr [si]	;@01C85
	jge	@@5	;@01C87
	inc	si	;@01C89
	sub	bl, 80h	;@01C8A
	mov	bh, bl	;@01C8D
	mov	bl, byte ptr [si]	;@01C8F
@@5:	inc	si	;@01C91
	dec	bx	;@01C92
	shl	bx, 1	;@01C93
	LOADTAB	es, <LNAMES_TABLE_SEG>	;@01C95
	mov	bx, word ptr es:[bx]	;@01C99
	xchg	dx, bx	;@01C9C
	mov	bx, word ptr es:[bx]	;@01C9E
	mov	ax, word ptr ds:[SEGDEF_COUNT]	;@01CA1
	inc	ax	;@01CA4
	mov	word ptr ds:[SEGDEF_COUNT], ax	;@01CA5
	or	cx, cx	;@01CA8
	jne	@@6	;@01CAA
	cmp	dx, word ptr ds:[BSS_NAME]	;@01CAC
	je	@@7	;@01CB0
	cmp	dx, word ptr ds:[STACK_NAME]	;@01CB2
	je	@@7	;@01CB6
@@6:	mov	word ptr ds:[LAST_NEEDED_SEGMENT], ax	;@01CB8
@@7:	push	si	;@01CBB
	push	di	;@01CBC
	cmp	word ptr ds:[OVERLAY_OPTION_ON], 1	;@01CBD
	jne	@@12	;@01CC2
ifdef	TC101
	mov	di, NAME_WORDS	;~01707
@@14:	cmp	word ptr [di], 0FFFFh	;~0170A
	je	@@12	;~0170D
	cmp	word ptr [di], 0FFFEh	;~0170F
	je	@@10	;~01712
	cmp	dx, word ptr [di]	;~01714
else
	xor	di, di	;@01CC4
@@8:	cmp	di, word ptr ds:[NAME_WORD_TABLE_END]	;@01CC6
	jae	@@12	;@01CCA
	LOADTAB	es, <NAME_WORD_TABLE_SEG>	;@01CCC
	cmp	word ptr es:[di], -2	;@01CD0
	je	@@10	;@01CD4
	cmp	dx, word ptr es:[di]	;@01CD6
endif
	je	@@11	;@01CD9
@@9:	inc	di	;@01CDB
	inc	di	;@01CDC
ifdef	TC101
	jmp	@@14	;~0171A
else
	jmp	@@8	;@01CDD
endif
@@10:	mov	si, dx	;@01CDF
	push	si	;@01CE1
	and	si, 3	;@01CE2
	shl	si, 1	;@01CE5
	shl	si, 1	;@01CE7
	shl	si, 1	;@01CE9
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@01CEB
	pop	si	;@01CEF
	mov	al, byte ptr es:[si+NM_LENGTH]	;@01CF0
	and	ax, 3Fh	;@01CF4
	cmp	ax, 4	;@01CF7
	jb	@@9	;@01CFA
	add	si, ax	;@01CFC
	cmp	word ptr es:[si-1], 4F43h	;@01CFE
	jne	@@9	;@01D04
	cmp	word ptr es:[si+1], 4544h	;@01D06
	jne	@@9	;@01D0C
@@11:	mov	dx, word ptr ds:[OVERLAY_CLASS_NAME]	;@01D0E
@@12:	pop	di	;@01D12
	pop	si	;@01D13
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@01D14
	call	NUMBER_NAME_AND_CLASS	;@01D18
	jmp	LEAVE_REST_OF_RECORD	;@01D1B
ifdef	IDE3
@@15:	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	STOP	M_BAD_SEGMENT_DEF
endif
ifdef	TL3
@@15:	call	BEGIN_ERROR	;~0175B
	call	PUT_INLINE	;~0175E
	db	37, 'Invalid segment definition in module '	;~01761
	call	WRITE_NAME_OF_MODULE	;~01787
	mov	word ptr ds:[OUTPUT_POINTER], di	;~0178A
	call	FATAL_INLINE	;~0178E
	db	1, 0	;~01791
endif
ifndef	TC101
@@13:	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@01D1E
	xor	ax, ax	;@01D24
	push	ax	;@01D26
	mov	ax, M_BAD_SEGMENT_DEF	;@01D27
	push	ax	;@01D2A
	call	FATAL	;@01D2B
endif
; ADD_GROUP_SEGMENT: a GRPDEF member; a bad one is fatal ("Illegal group definition").
ADD_GROUP_SEGMENT:	or	bx, bx	;@01D2E
ifdef	TC101
	je	@@3	;~01795
else
	je	@@2	;@01D30
endif
	dec	bx	;@01D32
	xchg	ax, bx	;@01D33
	mov	ah, size SEGMENT_ENTRY	;@01D34
	mul	ah	;@01D36
	xchg	ax, bx	;@01D38
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@01D39
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@01D3D
	cmp	word ptr es:[bx+SG_FRAME], -1	;@01D41
ifdef	TC101
	jne	@@3	;~017AB
else
	jne	@@2	;@01D45
endif
	mov	word ptr es:[bx+SG_FRAME], dx	;@01D47
	cmp	cx, -1	;@01D4A
	jne	@@1	;@01D4D
	mov	cx, bx	;@01D4F
@@1:	ret	;@01D51
ifdef	TL3
@@3:	call	BEGIN_ERROR	;~017B9
	call	PUT_INLINE	;~017BC
	db	26, 'Invalid group definition: '	;~017BF
endif
ifdef	IDE3
@@3:
endif
@@2:	mov	si, dx	;@01D52
ifdef	IDE3
	mov	di, MESSAGE_NAME_1
	call	TAKE_NAME
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	push	ds
	mov	ax, MESSAGE_NAME_1
	push	ax
	STOP	M_BAD_GROUP_DEF, 4
endif
ifdef	TL3
	call	WRITE_ENTRYS_NAME	;~017DC
	call	PUT_INLINE	;~017DF
	db	11, ' in module '	;~017E2
	call	WRITE_NAME_OF_MODULE	;~017EE
	mov	word ptr ds:[OUTPUT_POINTER], di	;~017F1
	call	FATAL_INLINE	;~017F5
	db	1, 0	;~017F8
endif
ifndef	TC101
	mov	di, MESSAGE_NAME_1	;@01D54
	call	TAKE_NAME	;@01D57
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@01D5A
	push	ds	;@01D60
	mov	ax, MESSAGE_NAME_1	;@01D61
	push	ax	;@01D64
	mov	cx, 4	;@01D65
	push	cx	;@01D68
	mov	ax, M_BAD_GROUP_DEF	;@01D69
	push	ax	;@01D6C
	call	FATAL	;@01D6D
endif
; GRPDEF: pass 1, GRPDEF (9Ah): a GRPDEF_ENTRY for the group, and its name in each of its segments (ADD_GROUP_SEGMENT).
GRPDEF:	mov	byte ptr ds:[GRPDEF_FIRST_SEGMENT], 1	;@01D70
	sub	bx, bx	;@01D75
	add	bl, byte ptr [si]	;@01D77
	jge	@@1	;@01D79
	inc	si	;@01D7B
	sub	bl, 80h	;@01D7C
	mov	bh, bl	;@01D7F
	mov	bl, byte ptr [si]	;@01D81
@@1:	inc	si	;@01D83
	dec	bx	;@01D84
	shl	bx, 1	;@01D85
	LOADTAB	es, <LNAMES_TABLE_SEG>	;@01D87
	mov	dx, word ptr es:[bx]	;@01D8B
	mov	di, 4	;@01D8E
	push	di	;@01D91
	mov	di, MODULE_GROUPS_END-2	;@01D92
	call	ALLOC_FROM_POOL	;@01D95
	jae	@@2	;@01D98
	call	FAIL_POOL_FULL	;@01D9A
@@2:	mov	word ptr es:[di], dx	;@01D9D
	mov	cx, 0FFFFh	;@01DA0
	jmp	short @@6	;@01DA3
@@3:	lodsb	;@01DA5
	cmp	al, 0FFh	;@01DA6
	jne	@@7	;@01DA8
	sub	bx, bx	;@01DAA
	add	bl, byte ptr [si]	;@01DAC
	jge	@@4	;@01DAE
	inc	si	;@01DB0
	sub	bl, 80h	;@01DB1
	mov	bh, bl	;@01DB4
	mov	bl, byte ptr [si]	;@01DB6
@@4:	inc	si	;@01DB8
	dec	byte ptr ds:[GRPDEF_FIRST_SEGMENT]	;@01DB9
	jne	@@5	;@01DBD
	cmp	bx, word ptr ds:[LAST_NEEDED_SEGMENT]	;@01DBF
	jbe	@@5	;@01DC3
	mov	word ptr ds:[LAST_NEEDED_SEGMENT], bx	;@01DC5
@@5:	call	ADD_GROUP_SEGMENT	;@01DC9
@@6:	cmp	si, word ptr ds:[RECORD_END]	;@01DCC
	jb	@@3	;@01DD0
	LOADTAB	es, <MODULE_GROUPS_SEG>	;@01DD2
	mov	word ptr es:[di+GD_FIRST_SEGMENT], cx	;@01DD6
	jmp	LEAVE_REST_OF_RECORD	;@01DDA
@@7:	xor	bx, bx	;@01DDD
	jmp	@@5	;@01DDF
; LIDATA_REPEAT_COUNT: for a fixup at offset DI of the held LIDATA data (RECORD_DATA_BUFFER,
; copied by LIDATA1), walk the nested iterated blocks to the one holding that offset and
; return AX = the product of the repeat counts around it, the number of copies the expansion
; makes (callers count AX-1 more relocations). It loops until it finds the block (no end check)
; and returns CF set. A product over 16 bits, or a 32-bit repeat count over 16 bits, is fatal
; (RELOC_TABLE_OVERFLOW). (FIXUPP1, P1_FIXUPP_NE).
; bug (seen by running): both pass only the low 6 bits of the offset, so after the 64th byte the wrong block is found, the
; relocations are counted wrong, and an EXE can get a header that is too small: its table then lies over the program.
LIDATA_REPEAT_COUNT:	push	cx	;@01DE1
	push	dx	;@01DE2
	push	si	;@01DE3
	push	di	;@01DE4
	mov	si, RECORD_DATA_BUFFER	;@01DE5
	add	di, si	;@01DE8
@@1:	call	@@2	;@01DEA
	jae	@@1	;@01DED
	pop	di	;@01DEF
	pop	si	;@01DF0
	pop	dx	;@01DF1
	pop	cx	;@01DF2
	ret	;@01DF3
@@2:	lodsw	;@01DF4
	push	ax	;@01DF5
ifndef	IDE
	xor	ax, ax	;@01DF6
	cmp	word ptr ds:[DATA_RECORD_32BIT], 0	;@01DF8
	je	@@3	;@01DFD
	lodsw	;@01DFF
@@3:	push	ax	;@01E00
endif
	lodsw	;@01E01
	mov	cx, ax	;@01E02
	jcxz	@@5	;@01E04
@@4:	push	cx	;@01E06
	call	@@2	;@01E07
	pop	cx	;@01E0A
	jb	@@6	;@01E0B
	loop	@@4	;@01E0D
	jmp	short @@7	;@01E0F
@@5:	lodsb	;@01E11
	sub	ah, ah	;@01E12
	add	si, ax	;@01E14
	cmp	si, di	;@01E16
	jb	@@7	;@01E18
	mov	ax, 1	;@01E1A
@@6:	pop	dx	;@01E1D
ifndef	IDE
	and	dx, dx	;@01E1E
	jne	RELOC_TABLE_OVERFLOW	;@01E20
	pop	dx	;@01E22
endif
	mul	dx	;@01E23
ifndef	IDE
	and	dx, dx	;@01E25
	jne	RELOC_TABLE_OVERFLOW	;@01E27
endif
	stc	;@01E29
	ret	;@01E2A
@@7:	pop	dx	;@01E2B
ifndef	IDE
	pop	dx	;@01E2C
endif
	clc	;@01E2D
	ret	;@01E2E
; RELOC_TABLE_OVERFLOW: fatal "Relocation table overflow": a FIXUPP record's relocation count
; passes 16 bits when its LIDATA repeats are added (FIXUPP1, P1_FIXUPP_NE), or the product of
; the repeat counts does, or a 32-bit repeat count has a nonzero high word (LIDATA_REPEAT_COUNT).
ifndef	IDE
ifdef	TC101
RELOC_TABLE_OVERFLOW:	call	FATAL_INLINE	;~018B9
	db	21, 'Relocation table full'	;~018BC
else
RELOC_TABLE_OVERFLOW:	xor	ax, ax	;@01E2F
	push	ax	;@01E31
	mov	ax, M_RELOC_TABLE_OVERFLOW	;@01E32
	push	ax	;@01E35
	call	FATAL	;@01E36
endif
endif
ifndef	TC101
; FIXUPP1: pass 1, FIXUPP (9Ch): count the module's segment relocations (FIXUP subrecords whose
; location's low 3 bits are 2, 3 or 7, times the LIDATA repeats) into SG_FIXUP_COUNT of
; DATA_SEGMENT_ENTRY and MODULE_RELOC_COUNT (not for the overlay class or @OVYDATA), or CM_RELOC_COUNT
; of LAST_LEDATA_COMMUNAL; threads are skipped. Passing 16 bits with the LIDATA repeats is fatal
; (RELOC_TABLE_OVERFLOW). NE output goes to P1_FIXUPP_NE.
FIXUPP1:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@01E39
endif
ifdef	IDE4
	je	@@18	;+0EA6
else
ifndef	TC101
	je	@@1	;@01E3E
endif
endif
ifndef	TC101
	jmp	P1_FIXUPP_NE	;@01E40
endif
ifdef	IDE3
FIXUPP1:
else
@@1:
ifdef	TC101
FIXUPP1:
endif
endif
ifndef	IDE
	mov	ax, word ptr ds:[DATA_RECORD_32BIT]	;@01E43
	shl	ax, 1	;@01E46
	mov	word ptr ds:[DISP_EXTRA_BYTES], ax	;@01E48
endif
@@18:	xor	cx, cx	;@01E4B
	jmp	short @@11	;@01E4D
ifdef	TC101
@@19:	mov	al, byte ptr [si]	;~018DE
	inc	si	;~018E0
else
@@2:	and	al, 7	;@01E4F
	jmp	short @@4	;@01E51
@@3:	lodsb	;@01E53
endif
	test	al, 80h	;@01E54
	jne	@@6	;@01E56
	shr	al, 1	;@01E58
	shr	al, 1	;@01E5A
	test	al, 10h	;@01E5C
ifdef	TC101
	jne	@@20	;~018EB
else
	jne	@@2	;@01E5E
endif
	and	al, 3	;@01E60
ifdef	TC101
@@20:	and	al, 7	;~018EF
endif
@@4:	cmp	al, 3	;@01E62
	je	@@5	;@01E64
	ja	@@11	;@01E66
	cmp	byte ptr [si], 80h	;@01E68
	sbb	si, -2	;@01E6B
	jmp	short @@11	;@01E6E
@@5:	add	si, 2	;@01E70
	jmp	short @@11	;@01E73
@@6:	mov	ah, al	;@01E75
	lodsb	;@01E77
	mov	di, ax	;@01E78
ifdef	IDE
	and	ah, 18h	;+0EDA
else
	and	ah, 1Ch	;@01E7A
endif
ifdef	IDE
	cmp	ah, 8	;+0EDD
else
	cmp	ah, 18h	;@01E7D
endif
ifndef	IDE
	ja	@@7	;@01E80
	and	ah, 18h	;@01E82
	cmp	ah, 8	;@01E85
endif
	jne	@@8	;@01E88
@@7:	inc	cx	;@01E8A
	cmp	byte ptr ds:[DATA_RECORD_KIND], 1	;@01E8B
	jne	@@8	;@01E90
	and	di, 3Fh	;@01E92
	call	LIDATA_REPEAT_COUNT	;@01E95
	dec	ax	;@01E98
	add	cx, ax	;@01E99
ifndef	IDE
	jae	@@8	;@01E9B
	jmp	RELOC_TABLE_OVERFLOW	;@01E9D
endif
@@8:	lodsb	;@01E9F
	test	al, 80h	;@01EA0
	jne	@@9	;@01EA2
	cmp	al, 30h	;@01EA4
	jae	@@17	;@01EA6
	cmp	byte ptr [si], 80h	;@01EA8
	sbb	si, -2	;@01EAB
@@9:	not	al	;@01EAE
	test	al, 8	;@01EB0
	je	@@10	;@01EB2
	test	al, 3	;@01EB4
	je	@@16	;@01EB6
	cmp	byte ptr [si], 80h	;@01EB8
	sbb	si, -2	;@01EBB
@@10:	test	al, 4	;@01EBE
	je	@@11	;@01EC0
	add	si, 2	;@01EC2
ifndef	IDE
	add	si, word ptr ds:[DISP_EXTRA_BYTES]	;@01EC5
endif
@@11:	cmp	si, word ptr ds:[RECORD_END]	;@01EC9
	jae	@@12	;@01ECD
ifdef	TC101
	jmp	@@19	;~0195E
else
	jmp	@@3	;@01ECF
endif
@@12:	mov	bx, word ptr ds:[DATA_SEGMENT_ENTRY]	;@01ED1
	cmp	bx, -1	;@01ED5
	je	@@14	;@01ED8
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@01EDA
	add	word ptr es:[bx+SG_FIXUP_COUNT], cx	;@01EDE
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@01EE2
endif
	mov	ax, word ptr es:[bx+SD_CLASS]	;@01EE6
	cmp	ax, word ptr ds:[OVERLAY_CLASS_NAME]	;@01EEA
	je	@@13	;@01EEE
	cmp	ax, word ptr ds:[OVYDATA_NAME]	;@01EF0
	je	@@13	;@01EF4
	add	word ptr ds:[MODULE_RELOC_COUNT], cx	;@01EF6
@@13:	jmp	LEAVE_REST_OF_RECORD	;@01EFA
@@14:	mov	bx, word ptr ds:[LAST_LEDATA_COMMUNAL]	;@01EFD
	cmp	bx, -1	;@01F01
	je	@@15	;@01F04
	LOADTAB	es, <COMMUNAL_LIST_SEG>	;@01F06
	add	word ptr es:[bx+CM_RELOC_COUNT], cx	;@01F0A
@@15:	jmp	LEAVE_REST_OF_RECORD	;@01F0E
@@16:	add	si, 2	;@01F11
ifndef	IDE
	add	si, word ptr ds:[DISP_EXTRA_BYTES]	;@01F14
endif
	jmp	@@10	;@01F18
@@17:	cmp	al, 40h	;@01F1A
	jae	@@9	;@01F1C
	add	si, 2	;@01F1E
ifndef	IDE
	add	si, word ptr ds:[DISP_EXTRA_BYTES]	;@01F21
endif
	jmp	@@9	;@01F25
; DECODE_START: skip the frame and target of the start address in a MODEND record and return its
; displacement (low word) in CX, unchanged when there is none (MODEND, for COM_ENTRY_OFFSET).
ifndef	IDE
DECODE_START:	push	ax	;@01F27
	lodsb	;@01F28
	mov	ah, al	;@01F29
	and	al, 0F0h	;@01F2B
	js	@@2	;@01F2D
	cmp	al, 30h	;@01F2F
	jae	@@1	;@01F31
	cmp	byte ptr [si], 80h	;@01F33
	sbb	si, -2	;@01F36
	jmp	short @@2	;@01F39
@@1:	ja	@@2	;@01F3B
	add	si, 2	;@01F3D
@@2:	test	ah, 8	;@01F40
	jne	@@3	;@01F43
	test	ah, 4	;@01F45
	jne	@@7	;@01F48
	and	ah, 3	;@01F4A
	cmp	ah, 3	;@01F4D
	je	@@5	;@01F50
	cmp	byte ptr [si], 80h	;@01F52
	sbb	si, -2	;@01F55
	mov	cx, word ptr [si]	;@01F58
	add	si, 2	;@01F5A
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@01F5D
	je	@@8	;@01F62
	add	si, 2	;@01F64
	jmp	short @@8	;@01F67
@@3:	test	ah, 4	;@01F69
	jne	@@4	;@01F6C
	mov	cx, word ptr [si]	;@01F6E
	add	si, 2	;@01F70
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@01F73
	je	@@4	;@01F78
	add	si, 2	;@01F7A
@@4:	jmp	short @@8	;@01F7D
@@5:	add	si, 2	;@01F7F
	mov	cx, word ptr [si]	;@01F82
	add	si, 2	;@01F84
	jmp	short @@8	;@01F87
@@6:	add	si, 2	;@01F89
	jmp	short @@8	;@01F8C
@@7:	and	ah, 3	;@01F8E
	cmp	ah, 3	;@01F91
	je	@@6	;@01F94
	cmp	byte ptr [si], 80h	;@01F96
	sbb	si, -2	;@01F99
@@8:	pop	ax	;@01F9C
	ret	;@01F9D
endif
; READ_FIXDAT frame: push bp / mov bp,sp / sub sp,4; register arguments only.
RF_DISP_LOW	equ	-2	; low word of the target displacement read from the FIXUPP subrecord; written only, never read back
RF_DISP_HIGH	equ	-4	; high word of the displacement of a 32-bit record (RECORD_IS_32BIT); written only, never read back
ifndef	TC101
; READ_FIXDAT: (pass 1, NE output, from P1_FIXUPP_NE) the fix data of the FIXUP subrecord at SI,
; locat word in DX: skip the frame, read the target (explicit, or from TARGET_THREAD_METHOD and TARGET_THREAD_INDEX)
; and its displacement (a doubleword in a 32-bit record; not kept). Base, pointer and location-5
; fixups add 1 to CX. An offset fixup to an external adds 1 to CX if the external is one of the
; nine floating-point names (FP_NAME_ENTRIES); otherwise it is recorded in the import reference pool (IR_SEGMENT =
; DATA_SEGMENT_ENTRY or LAST_LEDATA_COMMUNAL OR 1, IR_SYMBOL); FAIL_POOL_FULL when the pool is full.
READ_FIXDAT:	push	bp	;@01F9E
	mov	bp, sp	;@01F9F
	sub	sp, 4	;@01FA1
	push	dx	;@01FA4
	xor	ax, ax	;@01FA5
	mov	word ptr [bp+RF_DISP_LOW], ax	;@01FA7
	mov	word ptr [bp+RF_DISP_HIGH], ax	;@01FAA
	lodsb	;@01FAD
	mov	ah, al	;@01FAE
	and	al, 0F0h	;@01FB0
	js	@@2	;@01FB2
	cmp	al, 30h	;@01FB4
	jae	@@1	;@01FB6
	cmp	byte ptr [si], 80h	;@01FB8
	sbb	si, -2	;@01FBB
	jmp	short @@2	;@01FBE
@@1:	ja	@@2	;@01FC0
	add	si, 2	;@01FC2
@@2:	test	ah, 8	;@01FC5
	jne	@@4	;@01FC8
	test	ah, 4	;@01FCA
	jne	@@8	;@01FCD
	and	ah, 3	;@01FCF
	cmp	ah, 3	;@01FD2
	je	@@6	;@01FD5
	sub	bx, bx	;@01FD7
	add	bl, byte ptr [si]	;@01FD9
	jge	@@3	;@01FDB
	inc	si	;@01FDD
	sub	bl, 80h	;@01FDE
	mov	bh, bl	;@01FE1
	mov	bl, byte ptr [si]	;@01FE3
@@3:	inc	si	;@01FE5
	mov	dx, word ptr [si]	;@01FE6
	mov	word ptr [bp+RF_DISP_LOW], dx	;@01FE8
	add	si, 2	;@01FEB
endif
ifndef	IDE
ifndef	TC101
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@01FEE
	je	@@10	;@01FF3
	mov	dx, word ptr [si]	;@01FF5
	mov	word ptr [bp+RF_DISP_HIGH], dx	;@01FF7
	add	si, 2	;@01FFA
endif
endif
ifndef	TC101
	jmp	short @@10	;@01FFD
@@4:	test	ah, 4	;@01FFF
	jne	@@5	;@02002
	mov	dx, word ptr [si]	;@02004
	mov	word ptr [bp+RF_DISP_LOW], dx	;@02006
	add	si, 2	;@02009
endif
ifndef	IDE
ifndef	TC101
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@0200C
	je	@@5	;@02011
	mov	dx, word ptr [si]	;@02013
	mov	word ptr [bp+RF_DISP_HIGH], dx	;@02015
	add	si, 2	;@02018
endif
endif
ifndef	TC101
@@5:	mov	bl, ah	;@0201B
	and	bx, 3	;@0201D
	mov	ah, byte ptr [bx+TARGET_THREAD_METHOD]	;@02020
	shl	bx, 1	;@02024
	mov	bx, word ptr [bx+TARGET_THREAD_INDEX]	;@02026
	jmp	short @@10	;@0202A
@@6:	mov	bx, word ptr [si]	;@0202C
	add	si, 4	;@0202E
	jmp	short @@10	;@02031
@@7:	mov	bx, word ptr [si]	;@02033
	add	si, 2	;@02035
	jmp	short @@10	;@02038
@@8:	and	ah, 3	;@0203A
	cmp	ah, 3	;@0203D
	je	@@7	;@02040
	sub	bx, bx	;@02042
	add	bl, byte ptr [si]	;@02044
	jge	@@9	;@02046
	inc	si	;@02048
	sub	bl, 80h	;@02049
	mov	bh, bl	;@0204C
	mov	bl, byte ptr [si]	;@0204E
@@9:	inc	si	;@02050
@@10:	pop	dx	;@02051
	push	dx	;@02052
	and	dh, 1Ch	;@02053
	cmp	dh, 4	;@02056
	je	@@12	;@02059
	cmp	dh, 8	;@0205B
	jne	@@11	;@0205E
	db	0E9h	;@02060
	dw	@@19-$-2		; jmp near ptr @@19: a near jump TASM's one pass would make short + nop
@@11:	cmp	dh, 0Ch	;@02063
	JFAR	je, jne, @@19	;@02066
	cmp	dh, 14h	;@02068
endif
ifdef	IDE4
	jne	@@21	;+1033
else
ifndef	TC101
	je	@@19	;@0206B
endif
endif
ifdef	IDE4
	jmp	near ptr @@19	;+1035
else
ifndef	TC101
	jmp	short @@20	;@0206D
endif
endif
ifdef	IDE4
@@21:	jmp	near ptr @@20	;+1038
endif
ifndef	TC101
@@12:	cmp	ah, 2	;@0206F
	JFAR	jne, je, @@20	;@02072
	dec	bx	;@02074
	shl	bx, 1	;@02075
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@02077
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@0207B
	mov	bx, word ptr es:[bx]	;@0207F
	push	bx	;@02082
	and	bx, 3	;@02083
	shl	bx, 1	;@02086
	shl	bx, 1	;@02088
	shl	bx, 1	;@0208A
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@0208C
	pop	bx	;@02090
	push	ax	;@02091
	push	bx	;@02092
	push	si	;@02093
	mov	ax, word ptr es:[bx+SY_NAME]	;@02094
	mov	si, FP_NAME_ENTRIES	;@02098
	mov	bx, 9	;@0209B
@@13:	cmp	ax, word ptr [si]	;@0209E
	je	@@18	;@020A0
	add	si, 2	;@020A2
	dec	bx	;@020A5
	jne	@@13	;@020A6
@@14:	pop	si	;@020A8
	pop	bx	;@020A9
	pop	ax	;@020AA
	mov	ax, word ptr ds:[DATA_SEGMENT_ENTRY]	;@020AB
	cmp	ax, 0FFFFh	;@020AE
	jne	@@15	;@020B1
	mov	ax, word ptr ds:[LAST_LEDATA_COMMUNAL]	;@020B3
	or	ax, 1	;@020B6
@@15:	push	bx	;@020B9
	mov	bx, word ptr ds:[IMPORT_REF_POOL_CURRENT]	;@020BA
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]	;@020BE
	add	di, 4	;@020C1
	cmp	di, word ptr [bx]	;@020C4
	jbe	@@16	;@020C6
	call	POOL_ALLOC_CHAIN	;@020C8
	pop	bx	;@020CB
	jae	@@17	;@020CC
	call	FAIL_POOL_FULL	;@020CE
@@16:	xchg	word ptr [bx+PL_FREE], di	;@020D1
	RELOADSEG	es, <bx+4>	;+10B0
	pop	bx	;@020D4
@@17:	mov	word ptr es:[di], ax	;@020D5
	mov	word ptr es:[di+IR_SYMBOL], bx	;@020D8
	jmp	short @@20	;@020DC
@@18:	inc	cx	;@020DE
	jmp	@@14	;@020DF
@@19:	inc	cx	;@020E1
@@20:	pop	dx	;@020E2
	mov	sp, bp	;@020E3
	pop	bp	;@020E5
	ret	;@020E6
endif
; P1_FIXUPP_NE: pass 1, FIXUPP for new-EXE output (from FIXUPP1): THREAD subrecords go to
; the thread tables (TARGET_/FRAME_THREAD_METHOD/INDEX); each FIXUP subrecord goes to READ_FIXDAT,
; which counts its relocations in CX (times the LIDATA repeats, LIDATA_REPEAT_COUNT) and records
; offset fixups to externals in the import reference pool. The count is added to SG_FIXUP_COUNT of
; DATA_SEGMENT_ENTRY and to MODULE_RELOC_COUNT (not for the overlay class or @OVYDATA), or to
; CM_RELOC_COUNT of LAST_LEDATA_COMMUNAL.
; bug (seen by running, also in FIXUPP2): the frame-thread method is decoded with shl, not shr: it is
; stored as 0 or 4 and an index is always read.
ifdef	IDE
P1_FIXUPP_NE:
else
ifndef	TC101
P1_FIXUPP_NE:	mov	ax, word ptr ds:[DATA_RECORD_32BIT]	;@020E7
	shl	ax, 1	;@020EA
	mov	word ptr ds:[DISP_EXTRA_BYTES], ax	;@020EC
endif
endif
ifndef	TC101
	xor	cx, cx	;@020EF
	jmp	@@8	;@020F1
@@1:	cbw	;@020F4
	mov	di, ax	;@020F5
	and	di, 3	;@020F7
	test	al, 40h	;@020FA
	jne	@@4	;@020FC
	shr	al, 1	;@020FE
	shr	al, 1	;@02100
	and	al, 3	;@02102
	mov	byte ptr [di+TARGET_THREAD_METHOD], al	;@02104
	shl	di, 1	;@02108
	cmp	al, 3	;@0210A
	je	@@3	;@0210C
	sub	bx, bx	;@0210E
	add	bl, byte ptr [si]	;@02110
	jge	@@2	;@02112
	inc	si	;@02114
	sub	bl, 80h	;@02115
	mov	bh, bl	;@02118
	mov	bl, byte ptr [si]	;@0211A
@@2:	inc	si	;@0211C
	mov	word ptr [di+TARGET_THREAD_INDEX], bx	;@0211D
	jmp	short @@8	;@02121
@@3:	mov	bx, word ptr [si]	;@02123
	add	si, 2	;@02125
	mov	word ptr [di+TARGET_THREAD_INDEX], bx	;@02128
	jmp	short @@8	;@0212C
@@4:	shl	al, 1	;@0212E
	shl	al, 1	;@02130
	and	al, 7	;@02132
	mov	byte ptr [di+FRAME_THREAD_METHOD], al	;@02134
	shl	di, 1	;@02138
	cmp	al, 3	;@0213A
	je	@@6	;@0213C
	sub	bx, bx	;@0213E
	add	bl, byte ptr [si]	;@02140
	jge	@@5	;@02142
	inc	si	;@02144
	sub	bl, 80h	;@02145
	mov	bh, bl	;@02148
	mov	bl, byte ptr [si]	;@0214A
@@5:	inc	si	;@0214C
	mov	word ptr [di+FRAME_THREAD_INDEX], bx	;@0214D
	jmp	short @@8	;@02151
@@6:	mov	bx, word ptr [si]	;@02153
	add	si, 2	;@02155
	mov	word ptr [di+FRAME_THREAD_INDEX], bx	;@02158
	jmp	short @@8	;@0215C
@@7:	lodsb	;@0215E
	test	al, 80h	;@0215F
	je	@@1	;@02161
	mov	ah, al	;@02163
	lodsb	;@02165
	mov	dx, ax	;@02166
	call	READ_FIXDAT	;@02168
	cmp	byte ptr ds:[DATA_RECORD_KIND], 1	;@0216B
	jne	@@8	;@02170
	mov	di, dx	;@02172
	and	di, 3Fh	;@02174
	call	LIDATA_REPEAT_COUNT	;@02177
	dec	ax	;@0217A
	add	cx, ax	;@0217B
endif
ifndef	IDE
ifndef	TC101
	jae	@@8	;@0217D
	jmp	RELOC_TABLE_OVERFLOW	;@0217F
endif
endif
ifndef	TC101
@@8:	cmp	si, word ptr ds:[RECORD_END]	;@02182
	jae	@@9	;@02186
	jmp	@@7	;@02188
@@9:	mov	bx, word ptr ds:[DATA_SEGMENT_ENTRY]	;@0218A
	cmp	bx, -1	;@0218E
	je	@@11	;@02191
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@02193
	add	word ptr es:[bx+SG_FIXUP_COUNT], cx	;@02197
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0219B
	mov	ax, word ptr es:[bx+SD_CLASS]	;@0219F
	cmp	ax, word ptr ds:[OVERLAY_CLASS_NAME]	;@021A3
	je	@@10	;@021A7
	cmp	ax, word ptr ds:[OVYDATA_NAME]	;@021A9
	je	@@10	;@021AD
	add	word ptr ds:[MODULE_RELOC_COUNT], cx	;@021AF
@@10:	jmp	LEAVE_REST_OF_RECORD	;@021B3
@@11:	mov	bx, word ptr ds:[LAST_LEDATA_COMMUNAL]	;@021B6
	cmp	bx, -1	;@021BA
	je	@@12	;@021BD
	LOADTAB	es, <COMMUNAL_LIST_SEG>	;@021BF
	add	word ptr es:[bx+CM_RELOC_COUNT], cx	;@021C3
@@12:	jmp	LEAVE_REST_OF_RECORD	;@021C7
endif
; LEDATA1: pass 1, LEDATA (A0h).
LEDATA1:	sub	bx, bx	;@021CA
	add	bl, byte ptr [si]	;@021CC
	jge	@@1	;@021CE
	inc	si	;@021D0
	sub	bl, 80h	;@021D1
	mov	bh, bl	;@021D4
	mov	bl, byte ptr [si]	;@021D6
@@1:	inc	si	;@021D8
	cmp	bx, 4000h	;@021D9
	jg	@@2	;@021DD
	dec	bx	;@021DF
	xchg	ax, bx	;@021E0
	mov	ah, size SEGMENT_ENTRY	;@021E1
	mul	ah	;@021E3
	xchg	ax, bx	;@021E5
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@021E6
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], bx	;@021EA
	mov	byte ptr ds:[DATA_RECORD_KIND], 0	;@021EE
	jmp	LEAVE_REST_OF_RECORD	;@021F3
@@2:	call	FIND_EXTERNAL_LINK_ENTRY	;@021F6
	jb	@@4	;@021F9
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], 0FFFFh	;@021FB
@@3:	mov	word ptr ds:[LAST_LEDATA_COMMUNAL], bx	;@02201
	mov	byte ptr ds:[DATA_RECORD_KIND], 0	;@02205
	jmp	LEAVE_REST_OF_RECORD	;@0220A
@@4:	cmp	bx, -1	;@0220D
	je	@@5	;@02210
	mov	bx, 0FFFFh	;@02212
	jmp	@@3	;@02215
@@5:	call	CORRUPT_OBJECT	;@02217
; LIDATA1: pass 1, LIDATA (A2h).
LIDATA1:	mov	byte ptr ds:[DATA_RECORD_KIND], 1	;@0221A
	sub	bx, bx	;@0221F
	add	bl, byte ptr [si]	;@02221
	jge	@@1	;@02223
	inc	si	;@02225
	sub	bl, 80h	;@02226
	mov	bh, bl	;@02229
	mov	bl, byte ptr [si]	;@0222B
@@1:	inc	si	;@0222D
	dec	bx	;@0222E
	xchg	ax, bx	;@0222F
	mov	ah, size SEGMENT_ENTRY	;@02230
	mul	ah	;@02232
	xchg	ax, bx	;@02234
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@02235
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], bx	;@02239
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0223D
	test	byte ptr es:[bx+SD_ACBP], 0E0h	;@02241
	je	@@4	;@02246
	mov	word ptr ds:[RECORD_DATA_SEGMENT], bx	;@02248
	lodsw	;@0224C
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@0224D
	je	@@2	;@02252
	lodsw	;@02254
endif
@@2:	mov	cx, word ptr ds:[RECORD_END]	;@02255
	sub	cx, si	;@02259
	mov	word ptr ds:[DATA_RECORD_LENGTH], cx	;@0225B
	push	ds	;@0225F
	pop	es	;@02260
	mov	di, RECORD_DATA_BUFFER	;@02261
	shr	cx, 1	;@02264
	rep movsw	;@02266
	rcl	cx, 1	;@02268
	rep movsb	;@0226A
@@3:	jmp	LEAVE_REST_OF_RECORD	;@0226C
@@4:	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@0226F
	jmp	@@3	;@02274
; LIBRARY_HEADER: a library's header record (F0h, also A4h), both passes: keep the page size
; (record length + 3) and dictionary position in the FILE_ENTRY and LIBRARY_PAGE_SIZE/LIBRARY_DICT_POS,
; set INPUT_IS_LIBRARY and MODULE_ORIGIN (2 in LINK_PHASE 1 or 4, else 1), and unless NO_EXT_DICTIONARY
; (/e, or none usable) look for the extended dictionary (FIND_EXTENDED_DICTIONARY; returns without
; LEAVE_REST_OF_RECORD when it succeeds, CF clear).
LIBRARY_HEADER:	mov	ax, word ptr ds:[RECORD_END]	;@02276
	sub	ax, si	;@02279
	add	ax, 4	;@0227B
	mov	di, word ptr ds:[CURRENT_LIBRARY_ENTRY]	;@0227E
	mov	word ptr [di+FL_PAGE_SIZE], ax	;@02282
	mov	word ptr ds:[LIBRARY_PAGE_SIZE], ax	;@02285
	lodsw	;@02288
	mov	word ptr ds:[LIBRARY_DICT_POS], ax	;@02289
	mov	word ptr [di+FL_DICT_POS], ax	;@0228C
	xchg	ax, dx	;@0228F
	lodsw	;@02290
	mov	word ptr ds:[LIBRARY_DICT_POS+2], ax	;@02291
	mov	word ptr [di+FL_DICT_POS+2], ax	;@02294
	xchg	ax, cx	;@02297
	mov	byte ptr ds:[INPUT_IS_LIBRARY], 1	;@02298
ifdef	TC101
	mov	byte ptr ds:[MODULE_ORIGIN], 1	;~01AFC
else
	mov	byte ptr ds:[MODULE_ORIGIN], 2	;@0229D
	cmp	byte ptr ds:[LINK_PHASE], 1	;@022A2
endif
ifdef	IDE4
	je	@@2	;+1290
else
ifndef	TC101
	je	@@1	;@022A7
endif
endif
ifndef	TC101
	cmp	byte ptr ds:[LINK_PHASE], 4	;@022A9
endif
ifdef	IDE4
	je	@@2	;+1297
else
ifndef	TC101
	je	@@1	;@022AE
endif
endif
ifndef	TC101
	dec	byte ptr ds:[MODULE_ORIGIN]	;@022B0
endif
@@1:
ifndef	IDE
	cmp	byte ptr ds:[NO_EXT_DICTIONARY], 0	;@022B4
	jne	@@2	;@022B9
	call	FIND_EXTENDED_DICTIONARY	;@022BB
	jb	@@2	;@022BE
	ret	;@022C0
endif
@@2:	jmp	LEAVE_REST_OF_RECORD	;@022C1
; P1_COMDEF_NAMES frame: push bp / mov bp,sp / sub sp,0Ah; entered by jmp from READ_COMDEF (AX=0) and LCOMDEF (AX=4), left by jmp LEAVE_REST_OF_RECORD.
CC1_FLAGS	equ	-2	; byte: symbol flags, AX|8 (8 = communal, 4 = local LCOMDEF); stored in SY_FLAGS
CC1_KIND	equ	-6	; the communal's data type: segment entry of a type index <= 60h, else type-63h: FFFEh far, FFFFh near; to SY_SEGMENT and CM_SEGMENT
CC1_SIZE_LOW	equ	-8	; low word of the communal size (count * element size for far, F_LXMUL@); to CM_SIZE
CC1_SIZE_HIGH	equ	-0Ah	; high word of the communal size; to CM_SIZE's high word
; P1_COMDEF_NAMES: (READ_COMDEF, AX 0; LCOMDEF, AX 4) the communal names of a COMDEF or
; LCOMDEF record: a symbol for each (flag 8) and a COMMUNAL_REC per defining module; a name
; already communal with a typed (segment) kind given now as far/near, or the reverse, gives
; "%s conflicts with module %s" (WARNING) and that definition is dropped without an
; externals-table slot. bug (seen by running): the module's later external indexes (FIXUPP, LINNUM,
; VIRDEF data) are then off by one, and its fixups get the addresses of the wrong names.
P1_COMDEF_NAMES:	push	bp	;@022C4
	mov	bp, sp	;@022C5
	sub	sp, 0Ah	;@022C7
	or	al, 8	;@022CA
	mov	byte ptr [bp+CC1_FLAGS], al	;@022CC
	jmp	short @@2	;@022CF
@@1:	mov	sp, bp	;@022D1
	pop	bp	;@022D3
	jmp LEAVE_REST_OF_RECORD	;@022D4
@@2:	cmp	si, word ptr ds:[RECORD_END]	;@022D7
	jae	@@1	;@022DB
	test	byte ptr [bp+CC1_FLAGS], 4	;@022DD
	je	@@3	;@022E1
	call	QUALIFY_LOCAL_NAME	;@022E3
@@3:	mov	ah, 0	;@022E6
	call	GET_NAME_DS	;@022E8
	push	bx	;@022EB
	cmp	byte ptr [si], 80h	;@022EC
	sbb	si, -2	;@022EF
	lodsb	;@022F2
	mov	ah, 0	;@022F3
	cmp	al, 60h	;@022F5
	ja	@@4	;@022F7
	dec	ax	;@022F9
	nop	;@022FA
	mov	ah, size SEGMENT_ENTRY	;@022FB
	mul	ah	;@022FD
	nop	;@022FF
	add	ax, word ptr ds:[MODULE_SEGMENT_BASE]	;@02300
	jmp	short @@5	;@02304
@@4:	sub	ax, 63h	;@02306
@@5:	mov	word ptr [bp+CC1_KIND], ax	;@02309
ifdef	TC101
	xor	dx, dx	;~01B59
	lodsb	;~01B5B
	mov	ah, 0	;~01B5C
	cmp	al, 81h	;~01B5E
	jb	@@25	;~01B60
else
	push	bx	;@0230C
	xor	ax, ax	;@0230D
	mov	dx, ax	;@0230F
	lodsb	;@02311
	mov	bx, ax	;@02312
	cmp	bl, 81h	;@02314
	jb	@@8	;@02317
endif
	lodsw	;@02319
ifndef	TC101
	cmp	bl, 81h	;@0231A
	je	@@8	;@0231D
	xchg	ax, dx	;@0231F
	cmp	bl, 84h	;@02320
	jne	@@6	;@02323
	lodsb	;@02325
	jmp	short @@7	;@02326
@@6:	lodsw	;@02328
@@7:	xchg	ax, dx	;@02329
@@8:	pop	bx	;@0232A
endif
@@25:	cmp	word ptr [bp+CC1_KIND], -2	;@0232B
	jne	@@12	;@0232F
ifdef	TC101
	xchg	dx, ax	;~01B69
	lodsb	;~01B6A
	mov	ah, 0	;~01B6B
	cmp	al, 81h	;~01B6D
	jb	@@26	;~01B6F
	lodsw	;~01B71
@@26:	mul	dx	;~01B72
else
	push	dx	;@02331
	push	ax	;@02332
	push	bx	;@02333
	xor	ax, ax	;@02334
	mov	dx, ax	;@02336
	lodsb	;@02338
	mov	bx, ax	;@02339
	cmp	bl, 81h	;@0233B
	jb	@@11	;@0233E
	lodsw	;@02340
	cmp	bl, 81h	;@02341
	je	@@11	;@02344
	xchg	ax, dx	;@02346
	cmp	bl, 84h	;@02347
	jne	@@9	;@0234A
	lodsb	;@0234C
	jmp	short @@10	;@0234D
@@9:	lodsw	;@0234F
@@10:	xchg	ax, dx	;@02350
@@11:	pop	bx	;@02351
	pop	bx	;@02352
	pop	cx	;@02353
	call	far ptr F_LXMUL@	;@02354
endif
@@12:	mov	word ptr [bp+CC1_SIZE_LOW], ax	;@02359
	mov	word ptr [bp+CC1_SIZE_HIGH], dx	;@0235C
	pop	bx	;@0235F
	cmp	word ptr es:[bx], -1	;@02360
	je	@@13	;@02364
	jmp	@@21	;@02366
@@13:	call	MAKE_SYMBOL	;@02369
	mov	word ptr es:[di+SY_NAME], bx	;@0236C
@@14:	mov	word ptr ds:[LAST_SYMBOL], di	;@02370
	mov	ax, word ptr [bp+CC1_KIND]	;@02374
	mov	word ptr es:[di], ax	;@02377
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@0237A
	mov	word ptr es:[di+SY_MODULE], ax	;@0237D
	mov	al, byte ptr [bp+CC1_FLAGS]	;@02381
	mov	byte ptr es:[di+SY_FLAGS], al	;@02384
@@15:	push	di	;@02388
	push	word ptr es:[di+SY_COMMUNAL_LIST]	;@02389
	TOUCHTAB	<COMMUNAL_LIST_SEG>
	les	di, dword ptr ds:[COMMUNAL_LIST_END]	;@0238D
	add	di, 0Ch	;@02391
	cmp	di, word ptr ds:[COMMUNAL_LIST_LIMIT]	;@02394
	jbe	@@16	;@02398
	mov	di, 0Ch	;@0239A
	push	di	;@0239D
	mov	di, COMMUNAL_LIST_LIMIT	;@0239E
	call	ALLOC_FROM_POOL	;@023A1
	jae	@@17	;@023A4
	call	FAIL_POOL_FULL	;@023A6
@@16:	xchg	word ptr ds:[COMMUNAL_LIST_END], di	;@023A9
	RELOADTAB	es, <COMMUNAL_LIST_SEG>	;+1389
@@17:	push	di	;@023AD
	xor	ax, ax	;@023AE
	mov	cx, 0Ch	;@023B0
	cld	;@023B3
	rep stosb	;@023B4
	pop	di	;@023B6
	pop	word ptr es:[di]	;@023B7
	mov	ax, word ptr ds:[CURRENT_MODULE_NUMBER]	;@023BA
	mov	word ptr es:[di+CM_MODULE], ax	;@023BD
	mov	ax, word ptr [bp+CC1_SIZE_LOW]	;@023C1
	mov	word ptr es:[di+CM_SIZE], ax	;@023C4
	mov	ax, word ptr [bp+CC1_SIZE_HIGH]	;@023C8
	mov	word ptr es:[di+CM_SIZE+2], ax	;@023CB
	mov	ax, word ptr [bp+CC1_KIND]	;@023CF
	mov	word ptr es:[di+CM_SEGMENT], ax	;@023D2
	mov	ax, di	;@023D6
	pop	di	;@023D8
	push	di	;@023D9
	and	di, 3	;@023DA
	shl	di, 1	;@023DD
	shl	di, 1	;@023DF
	shl	di, 1	;@023E1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@023E3
	pop	di	;@023E7
	xchg	word ptr es:[di+SY_COMMUNAL_LIST], ax	;@023E8
	cmp	ax, 0FFFFh	;@023EC
	jne	@@18	;@023EF
	push	bx	;@023F1
	and	bx, 3	;@023F2
	shl	bx, 1	;@023F5
	shl	bx, 1	;@023F7
	shl	bx, 1	;@023F9
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@023FB
	pop	bx	;@023FF
	mov	word ptr es:[bx], di	;@02400
@@18:	mov	ax, di	;@02403
	TOUCHTAB	<EXTERN_TABLE_SEG>
	les	di, dword ptr ds:[EXTERN_TABLE_END]	;@02405
	add	di, 2	;@02409
	cmp	di, word ptr ds:[EXTERN_TABLE_LIMIT]	;@0240C
	jbe	@@19	;@02410
	mov	di, 2	;@02412
	push	di	;@02415
	mov	di, EXTERN_TABLE_LIMIT	;@02416
	call	ALLOC_FROM_POOL	;@02419
ifdef	TC101
	jae	@@27	;~01C37
else
	jae	@@20	;@0241C
endif
	call	FAIL_POOL_FULL	;@0241E
@@19:	xchg	word ptr ds:[EXTERN_TABLE_END], di	;@02421
ifdef	IDE3
	RELOADTAB	es, <EXTERN_TABLE_SEG>
endif
ifndef	TC101
	RELOADTAB	es, <EXTERN_TABLE_SEG>	;+1419
@@20:	mov	word ptr ds:[EXTERN_LIST_TAIL], di	;@02425
endif
@@27:	mov	word ptr es:[di], ax	;@02429
	mov	word ptr ds:[LAST_EXTERN_NAME], bx	;@0242C
	jmp	@@2	;@02430
@@21:	mov	di, word ptr es:[bx]	;@02433
	push	di	;@02436
	and	di, 3	;@02437
	shl	di, 1	;@0243A
	shl	di, 1	;@0243C
	shl	di, 1	;@0243E
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@02440
	pop	di	;@02444
	test	byte ptr es:[di+SY_FLAGS], SYF_COMMUNAL or SYF_EXTERNAL	;@02445
	je	@@18	;@0244A
	test	byte ptr es:[di+SY_FLAGS], SYF_COMMUNAL	;@0244C
	jne	@@22	;@02451
	jmp	@@14	;@02453
@@22:	cmp	word ptr [bp+CC1_KIND], -2	;@02456
	jb	@@23	;@0245A
	cmp	word ptr es:[di], -2	;@0245C
	jb	@@24	;@02460
	jmp	@@15	;@02462
@@23:	cmp	word ptr es:[di], -2	;@02465
	jae	@@24	;@02469
	jmp	@@15	;@0246B
@@24:	push	si	;@0246E
	push	di	;@0246F
ifdef	IDE3
	mov	word ptr ds:[MESSAGE_KIND], 1
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	push	di
	mov	di, word ptr es:[di+SY_COMMUNAL_LIST]
	LOADTAB	es, COMMUNAL_LIST_SEG
	push	word ptr es:[di+CM_MODULE]
	mov	si, bx
	mov	di, MESSAGE_NAME_1
	call	TAKE_NAME
	pop	si
	LOADTAB	es, MODULE_POOL_SEGMENTS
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
	mov	ax, M_CONFLICTS_WITH_MODULE
	call	DISPLAY_MESSAGE
	pop	di
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
endif
ifndef	TC101
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@02470
endif
	mov	di, word ptr es:[di+SY_COMMUNAL_LIST]	;@02476
	LOADTAB	es, <COMMUNAL_LIST_SEG>	;@0247A
	push	word ptr es:[di+CM_MODULE]	;@0247E
ifdef	TC101
	push	bx	;~01C93
	call	BEGIN_ERROR	;~01C94
	pop	si	;~01C97
	call	PUT_SYMBOL_NAME	;~01C98
	call	PUT_INLINE	;~01C9B
	db	11, ' in module '	;~01C9E
	call	WRITE_NAME_OF_MODULE	;~01CAA
	call	PUT_INLINE	;~01CAD
	db	23, ' conflicts with module '	;~01CB0
else
	mov	si, bx	;@02482
	mov	di, MESSAGE_NAME_1	;@02484
	call	TAKE_NAME	;@02487
	pop	si	;@0248A
	push	si	;@0248B
	and	si, 3	;@0248C
	shl	si, 1	;@0248F
	shl	si, 1	;@02491
	shl	si, 1	;@02493
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@02495
endif
	pop	si	;@02499
ifdef	TC101
	call	PUT_OTHER_MODULE_NAME	;~01CC9
	call	CLOSE_LINE	;~01CCC
else
	mov	si, word ptr es:[si]	;@0249A
	mov	di, MESSAGE_NAME_2	;@0249D
	call	TAKE_NAME	;@024A0
	mov	ds, word ptr TABLES_SEGMENT	;@024A3
	push	ds	;@024A8
	mov	ax, MESSAGE_NAME_2	;@024A9
	push	ax	;@024AC
	push	ds	;@024AD
	mov	ax, MESSAGE_NAME_1	;@024AE
	push	ax	;@024B1
	mov	cx, 8	;@024B2
	push	cx	;@024B5
	mov	ax, M_CONFLICTS_WITH_MODULE	;@024B6
	push	ax	;@024B9
	call	WARNING	;@024BA
endif
	pop	di	;@024BD
	pop	si	;@024BE
	jmp	@@2	;@024BF
; READ_COMDEF: pass 1, COMDEF (B0h): communal names.
READ_COMDEF:	sub	ax, ax	;@024C2
	jmp	P1_COMDEF_NAMES	;@024C4
; LCOMDEF: pass 1, LCOMDEF (B8h).
LCOMDEF:	mov	ax, 4	;@024C7
	jmp	P1_COMDEF_NAMES	;@024CA
CODE_END
	end
