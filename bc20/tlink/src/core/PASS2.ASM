; /* target: ovr323 */ /* place: CODE0 ovr323:14DF */ /* bcx place: CODE0 ovr323:14D3 */ /* opts: /ml /m2 /dIDE */ (for BC.EXE: bc20/bc/tools/ideasm.py, for BCX.OVY: bc20/bcx/tools/ovycheck.py)
; PASS2.ASM: the object records in the second pass: data goes in the image with its fixups applied; line numbers and
; the debug information of the modules are written.
	include	LINKER.INC

CODE_BEGIN
ifndef	TC101
FORMAT_16	db	'%s:%x', 0
FORMAT_32	db	'%s:%x%x', 0
endif
; P2_NEW_MODULE frame: push bp / mov bp,sp / sub sp,82h; no arguments.
PNM_MODULE_FLAGS	equ	-2	; the compiler's two bytes of the current module (MD_COMPILER_FLAGS) with bit 7 cleared, stored as DM_FLAGS
PNM_FILE_NAME	equ	-82h	; 80h-byte counted string: the input file's base name from INPUT_FILE_NAME, upper-cased, looked up with DEBUG_NAME_LOOKUP
; P2_NEW_MODULE: (THEADR2, debug information only) count the module (DEBUG_MODULES_COUNT) and
; start its debug record (DEBUG_MODULE_REC): its name number (the THEADR name, also kept in MODULE_NAME_ENTRY;
; for an object-file module the object file's name without path and its last 4 characters, the
; extension, upper-cased), source file and correlation counts and indexes, flags; then reset the
; per-module debug counters.
P2_NEW_MODULE:	push	bp	;@024DE
	mov	bp, sp	;@024DF
	sub	sp, 82h	;@024E1
	inc	word ptr ds:[DEBUG_MODULES_COUNT]	;@024E5
	push	ds	;@024E9
	pop	es	;@024EA
	mov	di, DEBUG_MOD_SYMBOL_INDEX-4	;@024EB
	mov	cx, 10h	;@024EE
	xor	ax, ax	;@024F1
	rep stosb	;@024F3
	mov	si, word ptr ds:[MODULE_NAME]	;@024F5
	push	si	;@024F9
	and	si, 3	;@024FA
	shl	si, 1	;@024FD
	shl	si, 1	;@024FF
	shl	si, 1	;@02501
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@02503
	pop	si	;@02507
	add	si, 2	;@02508
	xor	ax, ax	;@0250B
	call	DEBUG_NAME_LOOKUP	;@0250D
	mov	word ptr ds:[MODULE_NAME_ENTRY], ax	;@02510
	cmp	byte ptr ds:[MODULE_ORIGIN], 1	;@02513
ifdef	TC101
	je	@@5	;~01D1A
	les	di, dword ptr ds:[DATA_SEGMENT_PTR]	;~01D1C
	mov	es, word ptr es:[di]	;~01D20
	mov	di, word ptr ds:[FILE_CACHING_ENABLED+2]	;~01D23
else
	jae	@@5	;@02518
	push	ds	;@0251A
	pop	es	;@0251B
	mov	di, INPUT_FILE_NAME	;@0251C
endif
	mov	si, di	;@0251F
	xor	al, al	;@02521
	mov	cx, 0FFFFh	;@02523
	repne scasb	;@02526
	sub	di, 5	;@02528
	xor	cx, cx	;@0252B
@@1:	cmp	si, di	;@0252D
	je	@@2	;@0252F
	mov	al, byte ptr es:[di-1]	;@02531
	cmp	al, 5Ch	;@02535
	je	@@2	;@02537
	cmp	al, 3Ah	;@02539
	je	@@2	;@0253B
	cmp	al, 2Fh	;@0253D
	je	@@2	;@0253F
	dec	di	;@02541
	inc	cx	;@02542
	jmp	@@1	;@02543
@@2:	mov	si, di	;@02545
	mov	ax, es	;@02547
	mov	ds, ax	;@02549
	mov	ax, ss	;@0254B
	mov	es, ax	;@0254D
	lea	di, [bp+PNM_FILE_NAME]	;@0254F
	push	es	;@02553
	push	di	;@02554
	mov	al, cl	;@02555
	stosb	;@02557
@@3:	lodsb	;@02558
	cmp	al, 61h	;@02559
	jb	@@4	;@0255B
	cmp	al, 7Ah	;@0255D
	ja	@@4	;@0255F
	sub	al, 20h	;@02561
@@4:	stosb	;@02563
	dec	cl	;@02564
	jne	@@3	;@02566
	pop	si	;@02568
	pop	es	;@02569
	mov	ds, word ptr TABLES_SEGMENT	;@0256A
	xor	ax, ax	;@0256F
	call	DEBUG_NAME_LOOKUP	;@02571
@@5:	mov	di, DEBUG_MOD_SYMBOL_INDEX-4	;@02574
	mov	word ptr [di], ax	;@02577
	mov	si, MODULE_NAME	;@02579
	xor	ax, ax	;@0257C
	mov	bx, ax	;@0257E
	mov	cx, ax	;@02580
	mov	dx, ax	;@02582
	mov	word ptr [bp+PNM_MODULE_FLAGS], ax	;@02584
	cmp	byte ptr [si+MD_DEBUG_KIND], 0	;@02587
	je	@@8	;@0258B
	mov	ax, word ptr [si+MD_SOURCE_FILES]	;@0258D
	and	ax, ax	;@02590
	je	@@6	;@02592
	mov	bx, word ptr ds:[DEBUG_SOURCE_FILES_COUNT]	;@02594
	inc	bx	;@02598
@@6:	mov	cx, word ptr [si+MD_CORRELATIONS]	;@02599
	jcxz	@@7	;@0259C
	mov	dx, word ptr ds:[DEBUG_CORRELATIONS_COUNT]	;@0259E
	inc	dx	;@025A2
@@7:	push	ax	;@025A3
	mov	ax, word ptr [si+MD_COMPILER_FLAGS]	;@025A4
	mov	word ptr [bp+PNM_MODULE_FLAGS], ax	;@025A7
	pop	ax	;@025AA
	and	word ptr [bp+PNM_MODULE_FLAGS], 0FF7Fh	;@025AB
@@8:	mov	word ptr [di+DM_SOURCE_COUNT], ax	;@025B0
	mov	word ptr [di+DM_SOURCE_INDEX], bx	;@025B3
	mov	word ptr [di+DM_CORREL_COUNT], cx	;@025B6
	mov	word ptr [di+DM_CORREL_INDEX], dx	;@025B9
	mov	ax, word ptr [bp+PNM_MODULE_FLAGS]	;@025BC
	mov	word ptr [di+DM_FLAGS], ax	;@025BF
	mov	ax, word ptr ds:[DEBUG_CLASSES_COUNT]	;@025C2
	inc	ax	;@025C5
	mov	word ptr ds:[DEBUG_MODEXT_RECORD+4], ax	;@025C6
	mov	ax, word ptr ds:[DEBUG_OVERLOADS_COUNT]	;@025C9
	inc	ax	;@025CC
	mov	word ptr ds:[DEBUG_MODEXT_RECORD], ax	;@025CD
	mov	ax, word ptr ds:[DEBUG_MEMBERS_COUNT]	;@025D0
	inc	ax	;@025D3
	mov	word ptr ds:[MEMBER_LIST_INDEX], ax	;@025D4
	mov	ax, word ptr ds:[DEBUG_SOURCE_FILES_COUNT]	;@025D7
	mov	word ptr ds:[MODULE_SOURCE_BASE], ax	;@025DA
	xor	ax, ax	;@025DD
	mov	word ptr ds:[CORRELATION_FILL], ax	;@025DF
	mov	word ptr ds:[CORRELATION_COUNT], ax	;@025E2
	mov	word ptr ds:[CORRELATION_INDEX_FILL], ax	;@025E5
	mov	word ptr ds:[LOCAL_SYMBOLS_FILL], ax	;@025E8
	mov	word ptr ds:[LOCAL_SYMBOL_COUNT], ax	;@025EB
	mov	word ptr ds:[LOCAL_LIST_FILL], ax	;@025EE
	mov	word ptr ds:[SCOPE_STACK_TOP], ax	;@025F1
	mov	word ptr ds:[DEBUG_SCOPE_DEPTH], ax	;@025F4
	mov	word ptr ds:[MODULE_FIRST_SYMBOL], ax	;@025F7
	dec	ax	;@025FA
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], ax	;@025FB
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], ax	;@025FE
	mov	word ptr ds:[CURRENT_SOURCE_FILE], ax	;@02601
	mov	sp, bp	;@02604
	pop	bp	;@02606
	ret	;@02607
; THEADR2: pass 2, THEADR (80h): take the next module entry (CURRENT_MODULE, kept in PASS2_MODULE;
; CURRENT_MODULE steps past it). A module not linked (MD_LINK_ORDER < 2) is skipped up to its MODEND
; (8Ah, MODEND_NEXT_MODULE); a linked one is copied to MODULE_NAME and, with debug information,
; P2_NEW_MODULE. Ignored inside a module (MODULE_NESTING nonzero).
THEADR2:
ifdef	IDE
	OUTCALL	NO_ACTION	;+161E
endif
	cmp	byte ptr ds:[MODULE_NESTING], 0	;@02608
	je	@@1	;@0260D
	mov	si, word ptr ds:[RECORD_END]	;@0260F
	jmp	LEAVE_REST_OF_RECORD	;@02613
@@1:	dec	byte ptr ds:[MODULE_NESTING]	;@02616
ifdef	TC101
	LOADTAB	es, MODULE_POOL_SEGMENTS	;~01E22
endif
	mov	si, word ptr ds:[CURRENT_MODULE]	;@0261A
	mov	word ptr ds:[PASS2_MODULE], si	;@0261E
ifndef	TC101
	push	si	;@02622
	and	si, 3	;@02623
	shl	si, 1	;@02626
	shl	si, 1	;@02628
	shl	si, 1	;@0262A
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@0262C
	pop	si	;@02630
endif
	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@02631
	mov	bh, 0	;@02635
	mov	cx, word ptr cs:MODULE_ENTRY_SIZES[bx]	;@02637
	mov	ax, size MODULE_ENTRY	;@0263C
	sub	ax, cx	;@0263F
	add	word ptr ds:[CURRENT_MODULE], cx	;@02641
	cmp	word ptr es:[si+MD_LINK_ORDER], 2	;@02645
	jb	@@3	;@0264A
	mov	di, MODULE_NAME	;@0264C
	push	es	;@0264F
	push	ds	;@02650
	pop	es	;@02651
	pop	ds	;@02652
	shr	cx, 1	;@02653
	rep movsw	;@02655
	rcl	cx, 1	;@02657
	rep movsb	;@02659
	xchg	ax, cx	;@0265B
	rep stosb	;@0265C
	push	es	;@0265E
	push	ds	;@0265F
	pop	es	;@02660
	pop	ds	;@02661
	mov	al, byte ptr ds:[MODULE_NEW_OMF_FLAG]	;@02662
	mov	byte ptr ds:[MODULE_COMENT_FLAGS], al	;@02665
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@02668
	je	@@2	;@0266D
	push	word ptr ds:[CASE_SENSITIVE]	;@0266F
	mov	byte ptr ds:[CASE_SENSITIVE], 0	;@02673
	call	P2_NEW_MODULE	;@02678
	pop	ax	;@0267B
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@0267C
@@2:	jmp	LEAVE_REST_OF_RECORD	;@0267F
@@3:	mov	si, word ptr ds:[RECORD_END]	;@02682
	inc	si	;@02686
@@4:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@02687
	sub	cx, si	;@0268B
	cmp	cx, 3	;@0268D
	jae	@@5	;@02690
	call	READ_MORE_INPUT	;@02692
	jmp	@@4	;@02695
@@5:	mov	bl, byte ptr [si]	;@02697
	inc	si	;@02699
	lodsw	;@0269A
@@6:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@0269B
	sub	cx, si	;@0269F
	cmp	cx, ax	;@026A1
	jae	@@7	;@026A3
	call	READ_MORE_INPUT	;@026A5
	jmp	@@6	;@026A8
@@7:	mov	di, si	;@026AA
	add	di, ax	;@026AC
	dec	di	;@026AE
	mov	word ptr ds:[RECORD_END], di	;@026AF
	cmp	bl, 8Ah	;@026B3
	jne	@@3	;@026B6
	jmp	MODEND_NEXT_MODULE	;@026B8
; LOOKUP_NAME_SKIP: look up the counted name at DS:SI (DEBUG_NAME_LOOKUP, AL: upper-case flag)
; and step SI past it; returns its debug name number in AX (and BX), a new name being added to the
; debug name table with the next number.
LOOKUP_NAME_SKIP:	push	di	;@026BB
	push	ds	;@026BC
	pop	es	;@026BD
	push	si	;@026BE
	call	DEBUG_NAME_LOOKUP	;@026BF
	pop	si	;@026C2
	mov	bx, ax	;@026C3
	lodsb	;@026C5
	cbw	;@026C6
	add	si, ax	;@026C7
	mov	ax, bx	;@026C9
	pop	di	;@026CB
	ret	;@026CC
; SYMBOL_NUMBER_OF_NAME: hash the name at SI (GET_NAME_DS) and return in AX the debug symbol number
; (SY_DEBUG_NUMBER) of its symbol, 0 when the name has no symbol.
SYMBOL_NUMBER_OF_NAME:	mov	ah, 0	;@026CD
	call	GET_NAME_DS	;@026CF
	cmp	word ptr es:[bx], -1	;@026D2
	je	@@1	;@026D6
	push	bx	;@026D8
	and	bx, 3	;@026D9
	shl	bx, 1	;@026DC
	shl	bx, 1	;@026DE
	shl	bx, 1	;@026E0
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@026E2
	pop	bx	;@026E6
	mov	bx, word ptr es:[bx]	;@026E7
	push	bx	;@026EA
	and	bx, 3	;@026EB
	shl	bx, 1	;@026EE
	shl	bx, 1	;@026F0
	shl	bx, 1	;@026F2
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@026F4
	pop	bx	;@026F8
	mov	ax, word ptr es:[bx+SY_DEBUG_NUMBER]	;@026F9
	ret	;@026FD
@@1:	xor	ax, ax	;@026FE
	ret	;@02700
; P2_COMENT_E2: COMENT class E2h: write the members of a structure or union.
P2_COMENT_E2:	xor	dx, dx	;@02701
; P2_E2_NEXT: the loop over the member entries of an E2h (DX 0) or E4h (DX 1) record: each
; becomes a 5-byte entry in DEBUG_RECORD (info, name number, type) written with WRITE_AT and counted in
; DEBUG_MEMBERS_COUNT. Info 40h/C0h (list start/end) carries two raw words. Otherwise the type is a
; type index (E2h; for info 60h the debug symbol number of the named symbol, SYMBOL_NUMBER_OF_NAME) or a word
; (E4h); a type of 18h or more gets MODULE_TYPE_BASE added.
P2_E2_NEXT:	jmp	short @@6	;@02703
@@1:	inc	word ptr ds:[DEBUG_MEMBERS_COUNT]	;@02705
	mov	di, DEBUG_RECORD	;@02709
	lodsb	;@0270C
	mov	byte ptr [di], al	;@0270D
	cmp	al, 40h	;@0270F
	je	@@7	;@02711
	cmp	al, 0C0h	;@02713
	je	@@7	;@02715
	push	si	;@02717
	lodsb	;@02718
	cbw	;@02719
	and	ax, ax	;@0271A
	je	@@2	;@0271C
	dec	si	;@0271E
	push	dx	;@0271F
	xor	ax, ax	;@02720
	call	LOOKUP_NAME_SKIP	;@02722
	pop	dx	;@02725
@@2:	pop	bx	;@02726
	mov	word ptr [di+DEM_NAME], ax	;@02727
	and	dx, dx	;@0272A
	jne	@@8	;@0272C
	cmp	byte ptr [di], 60h	;@0272E
	je	@@9	;@02731
	sub	bx, bx	;@02733
	add	bl, byte ptr [si]	;@02735
	jge	@@3	;@02737
	inc	si	;@02739
	sub	bl, 80h	;@0273A
	mov	bh, bl	;@0273D
	mov	bl, byte ptr [si]	;@0273F
@@3:	inc	si	;@02741
	cmp	bx, 18h	;@02742
	jb	@@4	;@02745
	add	bx, word ptr ds:[MODULE_TYPE_BASE]	;@02747
@@4:	mov	word ptr [di+DEM_TYPE], bx	;@0274B
@@5:	push	dx	;@0274E
	push	si	;@0274F
	mov	si, di	;@02750
	mov	cx, 5	;@02752
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@02755
	mov	bx, DEBUG_TYPES_POS_HIGH+2	;@02758
	call	WRITE_AT	;@0275B
	pop	si	;@0275E
	pop	dx	;@0275F
@@6:	cmp	si, word ptr ds:[RECORD_END]	;@02760
	jb	@@1	;@02764
	ret	;@02766
@@7:	lodsw	;@02767
	mov	word ptr [di+DEM_NAME], ax	;@02768
	lodsw	;@0276B
	mov	word ptr [di+DEM_TYPE], ax	;@0276C
	jmp	@@5	;@0276F
@@8:	lodsw	;@02771
	mov	bx, ax	;@02772
	jmp	@@4	;@02774
@@9:	push	si	;@02776
	push	di	;@02777
	push	dx	;@02778
	mov	si, bx	;@02779
	call	SYMBOL_NUMBER_OF_NAME	;@0277B
	mov	bx, ax	;@0277E
	pop	dx	;@02780
	pop	di	;@02781
	pop	si	;@02782
	cmp	byte ptr [si], 80h	;@02783
	sbb	si, -2	;@02786
	jmp	@@4	;@02789
; P2_COMENT_E4: COMENT class E4h: write the members of an enum.
P2_COMENT_E4:	mov	dx, 1	;@0278B
	jmp	P2_E2_NEXT	;@0278E
; the kinds of type in a COMENT E3h record: (kind, handler) for 20 kinds, then the handler for any other
P2_TYPE_HANDLERS	db	23h	;@02791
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
ifndef	TC101
	db	1Bh
	dw	E3_TYPE_1B
endif
	dw	E3_WRITE_ENTRY
; P2_COMENT_E3: COMENT class E3h: write the definition of a type, through the handler of its kind
; (P2_TYPE_HANDLERS), at the place of its number.
P2_COMENT_E3:	mov	di, DEBUG_RECORD	;@027CF
	xor	ax, ax	;@027D2
	push	ds	;@027D4
	pop	es	;@027D5
	mov	cx, 4	;@027D6
	rep stosw	;@027D9
	sub	bx, bx	;@027DB
	add	bl, byte ptr [si]	;@027DD
	jge	@@1	;@027DF
	inc	si	;@027E1
	sub	bl, 80h	;@027E2
	mov	bh, bl	;@027E5
	mov	bl, byte ptr [si]	;@027E7
@@1:	inc	si	;@027E9
	push	bx	;@027EA
	lodsb	;@027EB
	cbw	;@027EC
	and	ax, ax	;@027ED
	je	@@2	;@027EF
	dec	si	;@027F1
	xor	ax, ax	;@027F2
	call	LOOKUP_NAME_SKIP	;@027F4
@@2:	mov	bx, DEBUG_RECORD	;@027F7
	mov	word ptr [bx+DET_NAME], ax	;@027FA
	lodsw	;@027FD
	mov	word ptr [bx+DET_SIZE], ax	;@027FE
	lodsb	;@02801
	mov	byte ptr [bx], al	;@02802
	mov	di, offset P2_TYPE_HANDLERS	;@02804
	push	cs	;@02807
	pop	es	;@02808
ifdef	TC101
	mov	cx, 13h	;~02003
else
	mov	cx, 14h	;@02809
endif
@@3:	scasb	;@0280C
	je	@@4	;@0280D
	scasw	;@0280F
	loop	@@3	;@02810
@@4:	push	word ptr es:[di]	;@02812
	push	ds	;@02815
	pop	es	;@02816
	lea	di, [bx+DET_DATA]	;@02817
	mov	cx, 8	;@0281A
	mov	dx, word ptr ds:[MODULE_TYPE_BASE]	;@0281D
	ret	;@02821
; E3_TYPE_xx: the handlers of P2_TYPE_HANDLERS, one per kind of type in a COMENT E3h record.
; Each turns the record into the linker's 16-byte (CX = 10h) or 8-byte type entry in DEBUG_RECORD;
; type indices below 18h are predefined, larger ones are moved by the module's base (DX).
; E3_TYPE_20_21: kinds 20h and 21h.
E3_TYPE_20_21:	movsw	;@02822
	mov	cx, 10h	;@02823
	jmp	short E3_TYPE_LIST	;@02826
ifndef	TC101
; E3_TYPE_1B: kind 1Bh, a word and one type index.
E3_TYPE_1B:	movsw	;@02828
	mov	cx, 10h	;@02829
	sub	bx, bx	;@0282C
	add	bl, byte ptr [si]	;@0282E
	jge	@@1	;@02830
	inc	si	;@02832
	sub	bl, 80h	;@02833
	mov	bh, bl	;@02836
	mov	bl, byte ptr [si]	;@02838
@@1:	inc	si	;@0283A
	mov	word ptr [di], bx	;@0283B
	cmp	bx, 18h	;@0283D
	jb	E3_WRITE_ENTRY	;@02840
	add	word ptr [di], dx	;@02842
	jmp	short E3_WRITE_ENTRY	;@02844
endif
; E3_TYPE_1E_1F: kinds 1Eh and 1Fh.
E3_TYPE_1E_1F:	inc	di	;@02846
; E3_TYPE_LIST: store the current member list (MEMBER_LIST_INDEX) and start a new one.
E3_TYPE_LIST:	mov	ax, word ptr ds:[MEMBER_LIST_INDEX]	;@02847
	stosw	;@0284A
	jmp	short E3_NEW_LIST	;@0284B
; E3_TYPE_1A: kind 1Ah, one type index.
E3_TYPE_1A:	sub	bx, bx	;@0284D
	add	bl, byte ptr [si]	;@0284F
	jge	@@1	;@02851
	inc	si	;@02853
	sub	bl, 80h	;@02854
	mov	bh, bl	;@02857
	mov	bl, byte ptr [si]	;@02859
@@1:	inc	si	;@0285B
	mov	word ptr [di+DET_INDEX-DET_DATA], bx	;@0285C
	cmp	bx, 18h	;@0285F
	jb	E3_WRITE_ENTRY	;@02862
	add	word ptr [di+DET_INDEX-DET_DATA], dx	;@02864
	jmp	short E3_WRITE_ENTRY	;@02867
; E3_TYPE_23: kind 23h.
E3_TYPE_23:	sub	bx, bx	;@02869
	add	bl, byte ptr [si]	;@0286B
	jge	@@1	;@0286D
	inc	si	;@0286F
	sub	bl, 80h	;@02870
	mov	bh, bl	;@02873
	mov	bl, byte ptr [si]	;@02875
@@1:	inc	si	;@02877
	push	bx	;@02878
	lodsw	;@02879
	ror	ah, 1	;@0287A
	and	ah, 80h	;@0287C
	or	al, ah	;@0287F
	stosb	;@02881
	jmp	short E3_STORE_INDEX	;@02882
; E3_TYPE_INDEXED: kinds 15h-19h, 34h and 35h: a type index and one byte.
E3_TYPE_INDEXED:	sub	bx, bx	;@02884
	add	bl, byte ptr [si]	;@02886
	jge	@@1	;@02888
	inc	si	;@0288A
	sub	bl, 80h	;@0288B
	mov	bh, bl	;@0288E
	mov	bl, byte ptr [si]	;@02890
@@1:	inc	si	;@02892
	push	bx	;@02893
	movsb	;@02894
; E3_STORE_INDEX: store the type index on the stack, moved by the module's base if not
; predefined, and write the entry.
E3_STORE_INDEX:	pop	ax	;@02895
	stosw	;@02896
	cmp	ax, 18h	;@02897
	jb	E3_WRITE_ENTRY	;@0289A
	add	word ptr [di-2], dx	;@0289C
	jmp	short E3_WRITE_ENTRY	;@0289F
; E3_TYPE_24: kind 24h, one byte.
E3_TYPE_24:	movsb	;@028A1
	jmp	short E3_WRITE_ENTRY	;@028A2
; E3_TYPE_22: kind 22h.
E3_TYPE_22:	cmp	byte ptr [si], 80h	;@028A4
	sbb	si, -2	;@028A7
	mov	cx, 10h	;@028AA
	add	di, 3	;@028AD
	movsw	;@028B0
	movsw	;@028B1
	mov	ax, word ptr ds:[MEMBER_LIST_INDEX]	;@028B2
	stosw	;@028B5
; E3_NEW_LIST: the next member list starts after the last one written (DEBUG_MEMBERS_COUNT).
E3_NEW_LIST:	mov	ax, word ptr ds:[DEBUG_MEMBERS_COUNT]	;@028B6
	inc	ax	;@028B9
	mov	word ptr ds:[MEMBER_LIST_INDEX], ax	;@028BA
; E3_WRITE_ENTRY: write the entry in DEBUG_RECORD (CX bytes) as type number AX (popped) of the
; output's type table, and count its size in units of 8 bytes (DEBUG_TYPES_COUNT).
E3_WRITE_ENTRY:	pop	ax	;@028BD
; E3_WRITE_AX: as E3_WRITE_ENTRY, with the type number already in AX.
E3_WRITE_AX:	sub	ax, 18h	;@028BE
	mov	di, cx	;@028C1
	push	cx	;@028C3
	mov	cl, 3	;@028C4
	shl	ax, cl	;@028C6
	shr	di, cl	;@028C8
	add	word ptr ds:[DEBUG_TYPES_COUNT], di	;@028CA
	pop	cx	;@028CE
	push	si	;@028CF
	mov	si, DEBUG_RECORD	;@028D0
	mov	dx, word ptr ds:[DEBUG_TYPES_POS_HIGH]	;@028D3
	add	ax, word ptr ds:[DEBUG_TYPES_POS]	;@028D7
	adc	dx, 0	;@028DB
	mov	bx, OVERLAY_INT_INSTRUCTION+2	;@028DE
	call	IMAGE_WRITE_FAR	;@028E1
	pop	si	;@028E4
	ret	;@028E5
; E3_TYPE_30: kind 30h, a type index and a name.
E3_TYPE_30:	sub	bx, bx	;@028E6
	add	bl, byte ptr [si]	;@028E8
	jge	@@1	;@028EA
	inc	si	;@028EC
	sub	bl, 80h	;@028ED
	mov	bh, bl	;@028F0
	mov	bl, byte ptr [si]	;@028F2
@@1:	inc	si	;@028F4
	push	bx	;@028F5
	xor	al, al	;@028F6
	stosb	;@028F8
	push	di	;@028F9
	push	dx	;@028FA
	push	es	;@028FB
	xor	ax, ax	;@028FC
	call	LOOKUP_NAME_SKIP	;@028FE
	pop	es	;@02901
	pop	dx	;@02902
	pop	di	;@02903
	mov	word ptr [di+DET_EXTRA_NAME-DET_INDEX], ax	;@02904
	mov	cx, 10h	;@02907
	jmp	E3_STORE_INDEX	;@0290A
; E3_TYPE_2E: kind 2Eh, the type of a C++ class: a class index moved by
; MODULE_CLASS_BASE (also kept in LAST_CLASS_INDEX); the entry's name is kept in LAST_CLASS_NAME
; for the class record of P2_COMENT_ED and its type number in E3_TYPE_2E_VALUE; an 8-byte entry.
E3_TYPE_2E:	mov	ax, word ptr [bx+DET_NAME]	;@0290C
	mov	word ptr ds:[LAST_CLASS_NAME], ax	;@0290F
	sub	bx, bx	;@02912
	add	bl, byte ptr [si]	;@02914
	jge	@@1	;@02916
	inc	si	;@02918
	sub	bl, 80h	;@02919
	mov	bh, bl	;@0291C
	mov	bl, byte ptr [si]	;@0291E
@@1:	inc	si	;@02920
	add	bx, word ptr ds:[MODULE_CLASS_BASE]	;@02921
	mov	word ptr ds:[LAST_CLASS_INDEX], bx	;@02925
	mov	word ptr [di+DET_INDEX-DET_DATA], bx	;@02929
	pop	ax	;@0292C
	mov	word ptr ds:[E3_TYPE_2E_VALUE], ax	;@0292D
	jmp	E3_WRITE_AX	;@02930
; E3_TYPE_2D: kind 2Dh: a type index, one byte (stored before it) and a flags byte; when flag
; bit 0 is set, a type index (always moved by DX), an index stored doubled and, unless flag bit
; 3, a name (else 0); then a word with the flags' low nibble in bits 12-15. A 16-byte entry.
; Field meanings unknown.
E3_TYPE_2D:	lodsb	;@02932
	cbw	;@02933
	and	al, al	;@02934
	jns	@@1	;@02936
	sub	al, 80h	;@02938
	mov	ah, al	;@0293A
	lodsb	;@0293C
@@1:	movsb	;@0293D
	cmp	ax, 18h	;@0293E
	jb	@@2	;@02941
	add	ax, dx	;@02943
@@2:	stosw	;@02945
	lodsb	;@02946
	mov	cl, al	;@02947
	test	al, 1	;@02949
	je	@@7	;@0294B
	lodsb	;@0294D
	cbw	;@0294E
	and	al, al	;@0294F
	jns	@@3	;@02951
	sub	al, 80h	;@02953
	mov	ah, al	;@02955
	lodsb	;@02957
@@3:	add	ax, dx	;@02958
	stosw	;@0295A
	lodsb	;@0295B
	cbw	;@0295C
	and	al, al	;@0295D
	jns	@@4	;@0295F
	sub	al, 80h	;@02961
	mov	ah, al	;@02963
	lodsb	;@02965
@@4:	shl	ax, 1	;@02966
	stosw	;@02968
	xor	ax, ax	;@02969
	test	cl, 8	;@0296B
	jne	@@5	;@0296E
	push	di	;@02970
	push	cx	;@02971
	call	SYMBOL_NUMBER_OF_NAME	;@02972
	pop	cx	;@02975
	pop	di	;@02976
	push	ds	;@02977
	pop	es	;@02978
@@5:	stosw	;@02979
@@6:	xor	ax, ax	;@0297A
	mov	ah, cl	;@0297C
	mov	cl, 4	;@0297E
	shl	ah, cl	;@02980
	stosw	;@02982
	mov	cx, 10h	;@02983
	jmp	E3_WRITE_ENTRY	;@02986
@@7:	add	di, 6	;@02989
	jmp	@@6	;@0298C
; E3_TYPE_33: kind 33h.
E3_TYPE_33:	inc	di	;@0298E
	lodsb	;@0298F
	cbw	;@02990
	and	al, al	;@02991
	jns	@@1	;@02993
	sub	al, 80h	;@02995
	mov	ah, al	;@02997
	lodsb	;@02999
@@1:	cmp	ax, 18h	;@0299A
	jb	@@2	;@0299D
	add	ax, dx	;@0299F
@@2:	stosw	;@029A1
	lodsb	;@029A2
	cbw	;@029A3
	and	al, al	;@029A4
	jns	@@3	;@029A6
	sub	al, 80h	;@029A8
	mov	ah, al	;@029AA
	lodsb	;@029AC
@@3:	add	ax, word ptr ds:[MODULE_CLASS_BASE]	;@029AD
	stosw	;@029B1
	mov	cx, 10h	;@029B2
	jmp	E3_WRITE_ENTRY	;@029B5
; COMPARE_LOCAL_SYMBOLS: the SORT comparison of the kept local symbols: class, then frame, then offset.
COMPARE_LOCAL_SYMBOLS:	push	ax	;@029B8
	push	es	;@029B9
	mov	es, word ptr ds:[LOCAL_SYMBOLS_PTR+2]	;@029BA
	mov	al, byte ptr es:[si+LS_CLASS]	;@029BE
	mov	ah, byte ptr es:[di+LS_CLASS]	;@029C2
	and	ax, 303h	;@029C6
	cmp	ah, al	;@029C9
	jne	@@1	;@029CB
	mov	ax, word ptr es:[si+LS_SEGMENT]	;@029CD
	cmp	ax, word ptr es:[di+LS_SEGMENT]	;@029D1
	jne	@@1	;@029D5
	mov	ax, word ptr es:[si+LS_OFFSET]	;@029D7
	cmp	ax, word ptr es:[di+LS_OFFSET]	;@029DB
@@1:	pop	es	;@029DF
	pop	ax	;@029E0
	ret	;@029E1
; WRITE_LOCAL_SYMBOLS: flush the kept local symbols (LOCAL_SYMBOL_COUNT, class 0 and 1 from
; E6_KEEP_LOCAL): sort them by class, frame and offset (COMPARE_LOCAL_SYMBOLS), write each
; 9-byte entry at DEBUG_SYMBOL_NEXT_POS and empty the buffers; then, inside a scope with
; HAS_SCOPE_CLASSES, fill the innermost scope's SC_CLASS_COUNT if still FFFFh. Called by
; P2_COMENT_E5, P2_COMENT_E7 and FINISH_MODULE_DEBUG.
WRITE_LOCAL_SYMBOLS:	push	bp	;@029E2
	mov	cx, word ptr ds:[LOCAL_SYMBOL_COUNT]	;@029E3
	jcxz	@@3	;@029E7
	cmp	cx, 1	;@029E9
	je	@@1	;@029EC
	shl	cx, 1	;@029EE
	mov	bp, offset COMPARE_LOCAL_SYMBOLS	;@029F0
	mov	es, word ptr ds:[LOCAL_LIST_PTR+2]	;@029F3
	call	SORT	;@029F7
@@1:	mov	cx, word ptr ds:[LOCAL_SYMBOL_COUNT]	;@029FA
	xor	bx, bx	;@029FE
@@2:	mov	es, word ptr ds:[LOCAL_LIST_PTR+2]	;@02A00
	mov	si, word ptr es:[bx]	;@02A04
	push	bx	;@02A07
	push	cx	;@02A08
	mov	bp, LOCAL_LIST_PTR-2	;@02A09
	mov	cx, 9	;@02A0C
	mov	bx, DEBUG_SYMBOL_NEXT_POS	;@02A0F
	call	WRITE_AT	;@02A12
	pop	cx	;@02A15
	pop	bx	;@02A16
	inc	bx	;@02A17
	inc	bx	;@02A18
	loop	@@2	;@02A19
	xor	ax, ax	;@02A1B
	mov	word ptr ds:[LOCAL_SYMBOLS_FILL], ax	;@02A1D
	mov	word ptr ds:[LOCAL_SYMBOL_COUNT], ax	;@02A20
	mov	word ptr ds:[LOCAL_LIST_FILL], ax	;@02A23
@@3:	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@02A26
	je	@@4	;@02A2B
	cmp	word ptr ds:[HAS_SCOPE_CLASSES], 0	;@02A2D
	je	@@4	;@02A32
	mov	di, word ptr ds:[SCOPE_STACK_TOP]	;@02A34
	sub	di, 16h	;@02A38
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02A3B
	cmp	word ptr es:[di+SC_CLASS_COUNT], -1	;@02A3F
	jne	@@4	;@02A44
	mov	ax, word ptr ds:[DEBUG_CLASSES_COUNT]	;@02A46
	inc	ax	;@02A49
	sub	ax, word ptr es:[di+SC_FIRST_CLASS]	;@02A4A
	mov	word ptr es:[di+SC_CLASS_COUNT], ax	;@02A4E
@@4:	pop	bp	;@02A52
	ret	;@02A53
; FIND_DEBUG_SEGMENT: for segment entry BX, find its record in the debug segment table (16-byte
; entries at DEBUG_SEGMENTS_PTR, in chunks of FF0h bytes); keeps the record's offset in DEBUG_SEGMENT_RECORD
; and the segment's offset in its frame (SG_OFFSET) in DEBUG_SEGMENT_BASE, and returns its number (from 1) in AX.
FIND_DEBUG_SEGMENT:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@02A54
	mov	cx, word ptr es:[bx+SG_OFFSET]	;@02A58
	mov	al, byte ptr es:[bx+SG_DEBUG_NUMBER]	;@02A5C
	and	ax, 0FFh	;@02A60
	je	@@2	;@02A63
ifdef	TC101
	mov	bx, word ptr es:[bx+SD_MODULE]	;~02241
	LOADTAB	es, MODULE_POOL_SEGMENTS	;~02245
else
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@02A65
	mov	bx, word ptr es:[bx+SD_MODULE]	;@02A69
	push	bx	;@02A6D
	and	bx, 3	;@02A6E
	shl	bx, 1	;@02A71
	shl	bx, 1	;@02A73
	shl	bx, 1	;@02A75
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@02A77
	pop	bx	;@02A7B
endif
	mov	bx, word ptr es:[bx+MD_DEBUG_NUMBER]	;@02A7C
	dec	ax	;@02A80
	push	ax	;@02A81
	mov	ah, 10h	;@02A82
	mul	ah	;@02A84
	xchg	ax, si	;@02A86
	pop	ax	;@02A87
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@02A88
@@1:	cmp	bx, word ptr es:[si]	;@02A8C
	je	@@3	;@02A8F
	add	ax, 0FFh	;@02A91
	add	si, 0FF0h	;@02A94
	cmp	si, word ptr ds:[DEBUG_SEGMENTS_END]	;@02A98
	jb	@@1	;@02A9C
@@2:	call CORRUPT_OBJECT	;@02A9E
@@3:	mov	word ptr ds:[DEBUG_SEGMENT_BASE], cx	;@02AA1
	inc	ax	;@02AA5
	mov	word ptr ds:[DEBUG_SEGMENT_RECORD], si	;@02AA6
	ret	;@02AAA
; P2_COMENT_E5 frame: push bp / mov bp,sp / sub sp,8; register arguments only.
P2E5_SEGMENT	equ	-2	; the scope's segment: OMF segment index, or the segment entry of the external it names
P2E5_OFFSET	equ	-4	; 0, or the external's offset (SY_OFFSET); when not 0 it becomes DEBUG_SEGMENT_BASE
P2E5_SCOPE	equ	-6	; offset of the new 16h-byte scope record on the scope stack (SCOPE_STACK_TOP); its +8 gets the record's word
P2E5_FROM_SYMBOL	equ	-8	; byte: FFh when the segment came from an external, so it is already an entry and LINNUM_LAST_SEGMENT is reset
; P2_COMENT_E5: COMENT class E5h, the start of a scope: write the locals kept so far, and push a
; SCOPE_STACK_ENTRY. A scope in a virtual segment that another module defined is skipped up to its
; end (E5_SCOPE_STATE 1).
P2_COMENT_E5:	push	bp	;@02AAB
	mov	bp, sp	;@02AAC
	sub	sp, 8	;@02AAE
	push	si	;@02AB1
	call	WRITE_LOCAL_SYMBOLS	;@02AB2
	pop	si	;@02AB5
	sub	bx, bx	;@02AB6
	add	bl, byte ptr [si]	;@02AB8
	jge	@@1	;@02ABA
	inc	si	;@02ABC
	sub	bl, 80h	;@02ABD
	mov	bh, bl	;@02AC0
	mov	bl, byte ptr [si]	;@02AC2
@@1:	inc	si	;@02AC4
	cmp	bx, 4000h	;@02AC5
	jle	@@2	;@02AC9
	jmp	@@10	;@02ACB
@@2:	mov	byte ptr [bp+P2E5_FROM_SYMBOL], 0	;@02ACE
	xor	ax, ax	;@02AD2
@@3:	mov	word ptr [bp+P2E5_SEGMENT], bx	;@02AD4
	mov	word ptr [bp+P2E5_OFFSET], ax	;@02AD7
	mov	di, word ptr ds:[SCOPE_STACK_TOP]	;@02ADA
	add	word ptr ds:[SCOPE_STACK_TOP], 16h	;@02ADE
	mov	bx, di	;@02AE3
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02AE5
	mov	cx, 0Bh	;@02AE9
	xor	ax, ax	;@02AEC
	rep stosw	;@02AEE
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@02AF0
	je	@@4	;@02AF5
	mov	ax, word ptr es:[bx+NM_DEBUG_TYPE]	;@02AF7
	mov	word ptr es:[bx+SC_PARENT], ax	;@02AFB
@@4:	mov	word ptr [bp+P2E5_SCOPE], bx	;@02AFF
	inc	word ptr ds:[DEBUG_SCOPES_COUNT]	;@02B02
	mov	ax, word ptr ds:[DEBUG_SCOPES_COUNT]	;@02B06
	mov	word ptr es:[bx+SC_NUMBER], ax	;@02B09
	mov	ax, word ptr ds:[DEBUG_SCOPES_POS]	;@02B0D
	mov	word ptr es:[bx+SC_FILE_POS], ax	;@02B10
	mov	ax, word ptr ds:[DEBUG_SCOPES_POS+2]	;@02B14
	mov	word ptr es:[bx+SC_FILE_POS+2], ax	;@02B17
	mov	ax, word ptr ds:[DEBUG_CLASSES_COUNT]	;@02B1B
	inc	ax	;@02B1E
	mov	word ptr es:[bx+SC_FIRST_CLASS], ax	;@02B1F
	mov	word ptr es:[bx+SC_CLASS_COUNT], 0FFFFh	;@02B23
	add	word ptr ds:[DEBUG_SCOPES_POS], 0Ch	;@02B29
	adc	word ptr ds:[DEBUG_SCOPES_POS+2], 0	;@02B2E
	mov	bx, word ptr [bp+P2E5_SEGMENT]	;@02B33
	push	si	;@02B36
	push	es	;@02B37
	cmp	byte ptr [bp+P2E5_FROM_SYMBOL], 0	;@02B38
	je	@@5	;@02B3C
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], 0FFFFh	;@02B3E
	jmp	short @@6	;@02B44
@@5:	cmp	bx, word ptr ds:[LINNUM_LAST_SEGMENT]	;@02B46
	je	@@7	;@02B4A
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], bx	;@02B4C
	dec	bx	;@02B50
	xchg	ax, bx	;@02B51
	mov	ah, size SEGMENT_ENTRY	;@02B52
	mul	ah	;@02B54
	xchg	ax, bx	;@02B56
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@02B57
@@6:	call	FIND_DEBUG_SEGMENT	;@02B5B
	mov	ax, word ptr [bp+P2E5_OFFSET]	;@02B5E
	and	ax, ax	;@02B61
	je	@@7	;@02B63
	mov	word ptr ds:[DEBUG_SEGMENT_BASE], ax	;@02B65
@@7:	mov	si, word ptr ds:[DEBUG_SEGMENT_RECORD]	;@02B68
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@02B6C
	cmp	word ptr es:[si+DSG_SCOPE_COUNT], 0	;@02B70
	jne	@@8	;@02B75
	mov	ax, word ptr ds:[DEBUG_SCOPES_COUNT]	;@02B77
	mov	word ptr es:[si+DSG_SCOPE_INDEX], ax	;@02B7A
@@8:	inc	word ptr es:[si+DSG_SCOPE_COUNT]	;@02B7E
	pop	es	;@02B82
	pop	si	;@02B83
	lodsw	;@02B84
	mov	bx, word ptr [bp+P2E5_SCOPE]	;@02B85
	mov	word ptr es:[bx+SC_OFFSET], ax	;@02B88
	inc	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@02B8C
	mov	word ptr ds:[E5_SCOPE_STATE], 0FFFFh	;@02B90
@@9:	mov	sp, bp	;@02B96
	pop	bp	;@02B98
	ret	;@02B99
@@10:	sub	bx, 4001h	;@02B9A
	shl	bx, 1	;@02B9E
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@02BA0
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@02BA4
	mov	bx, word ptr es:[bx]	;@02BA8
	push	bx	;@02BAB
	and	bx, 3	;@02BAC
	shl	bx, 1	;@02BAF
	shl	bx, 1	;@02BB1
	shl	bx, 1	;@02BB3
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@02BB5
	pop	bx	;@02BB9
	mov	ax, word ptr es:[bx+SY_MODULE]	;@02BBA
	cmp	ax, word ptr ds:[PASS2_MODULE]	;@02BBE
	jne	@@11	;@02BC2
	mov	ax, word ptr es:[bx+SY_OFFSET]	;@02BC4
	mov	bx, word ptr es:[bx]	;@02BC8
	mov	byte ptr [bp+P2E5_FROM_SYMBOL], 0FFh	;@02BCB
	jmp	@@3	;@02BCF
@@11:	inc	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@02BD2
	mov	word ptr ds:[E5_SCOPE_STATE], 1	;@02BD6
	mov	si, word ptr ds:[RECORD_END]	;@02BDC
	jmp	@@9	;@02BE0
; SEGMENT_INDEX_BASE: for segment index BX of the module: CX = the segment's offset in its
; frame (SG_OFFSET); for a relocatable segment AX = the frame value (GET_FRAME of SG_FRAME)
; and BX = 0; for an absolute segment (align 0) AX = its frame number (SG_ABS_FRAME) and BX = 1.
; Only caller E6_SEGMENT_ADDRESS.
SEGMENT_INDEX_BASE:	dec	bx	;@02BE2
	xchg	ax, bx	;@02BE3
	mov	ah, size SEGMENT_ENTRY	;@02BE4
	mul	ah	;@02BE6
	xchg	ax, bx	;@02BE8
	mov	si, bx	;@02BE9
	add	si, word ptr ds:[MODULE_SEGMENT_BASE]	;@02BEB
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@02BEF
ifdef	TC101
	mov	cx, word ptr es:[si+SG_OFFSET]	;~023C0
endif
	mov	al, byte ptr es:[si+SD_ACBP]	;@02BF3
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@02BF7
	mov	cx, word ptr es:[si+SG_OFFSET]	;@02BFB
endif
	mov	si, word ptr es:[si+SG_FRAME]	;@02BFF
	test	al, 0E0h	;@02C02
	je	@@2	;@02C04
	call	GET_FRAME	;@02C06
	xor	bx, bx	;@02C09
@@1:	ret	;@02C0B
@@2:	mov	ax, si	;@02C0C
	mov	bx, 1	;@02C0E
	jmp	@@1	;@02C11
; P2_COMENT_E6: COMENT class E6h: write the symbols, or keep the ones that WRITE_LOCAL_SYMBOLS sorts.
P2_COMENT_E6:	cmp	word ptr ds:[E5_SCOPE_STATE], 1	;@02C13
	jne	@@1	;@02C18
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@02C1A
	je	@@1	;@02C1F
	jmp	E6_SKIP	;@02C21
@@1:	mov	ax, word ptr ds:[DEBUG_SYMBOLS_COUNT]	;@02C24
	inc	ax	;@02C27
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@02C28
	jne	@@3	;@02C2D
	cmp	word ptr ds:[MODULE_FIRST_SYMBOL], 0	;@02C2F
	jne	@@2	;@02C34
	mov	word ptr ds:[MODULE_FIRST_SYMBOL], ax	;@02C36
@@2:	jmp	short E6_LOOP	;@02C39
@@3:	mov	di, word ptr ds:[SCOPE_STACK_TOP]	;@02C3B
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02C3F
	cmp	word ptr es:[di-16h], 0	;@02C43
	jne	E6_LOOP	;@02C48
	mov	word ptr es:[di-16h], ax	;@02C4A
	jmp	short E6_LOOP	;@02C4E
; E6_NEXT_SYMBOL: one symbol of a COMENT E6h record: name, type index (moved by the module's
; base) and a class byte whose low three bits choose how its value is read (E6_CLASS_HANDLERS).
; Class 0 and 1 symbols go to the module's local list (E6_KEEP_LOCAL), others are written.
E6_NEXT_SYMBOL:	inc	word ptr ds:[DEBUG_SYMBOLS_COUNT]	;@02C50
	cmp	word ptr ds:[DEBUG_SCOPE_DEPTH], 0	;@02C54
	je	@@1	;@02C59
	mov	di, word ptr ds:[SCOPE_STACK_TOP]	;@02C5B
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02C5F
	inc	word ptr es:[di-14h]	;@02C63
@@1:	xor	ax, ax	;@02C67
	call	LOOKUP_NAME_SKIP	;@02C69
	mov	di, DEBUG_RECORD	;@02C6C
	mov	word ptr [di], ax	;@02C6F
	sub	bx, bx	;@02C71
	add	bl, byte ptr [si]	;@02C73
	jge	@@2	;@02C75
	inc	si	;@02C77
	sub	bl, 80h	;@02C78
	mov	bh, bl	;@02C7B
	mov	bl, byte ptr [si]	;@02C7D
@@2:	inc	si	;@02C7F
	cmp	bx, 18h	;@02C80
	jb	@@3	;@02C83
	add	bx, word ptr ds:[MODULE_TYPE_BASE]	;@02C85
@@3:	mov	word ptr [di+DE_TYPE], bx	;@02C89
	lodsb	;@02C8C
	mov	byte ptr [di+DE_CLASS], al	;@02C8D
	and	ax, 7	;@02C90
	mov	bx, ax	;@02C93
	shl	bx, 1	;@02C95
	call	word ptr cs:E6_CLASS_HANDLERS[bx]	;@02C97
	push	si	;@02C9C
	mov	si, DEBUG_RECORD	;@02C9D
	mov	cx, 9	;@02CA0
	mov	al, byte ptr [si+DE_CLASS]	;@02CA3
	and	al, 7	;@02CA6
	cmp	al, 1	;@02CA8
	jbe	E6_KEEP_LOCAL	;@02CAA
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@02CAC
	mov	bx, DEBUG_SYMBOL_NEXT_POS	;@02CAF
	call	WRITE_AT	;@02CB2
; E6_SYMBOL_DONE: one symbol written; restore the record pointer.
E6_SYMBOL_DONE:	pop	si	;@02CB5
; E6_LOOP: the next symbol of the record, while any is left.
E6_LOOP:	cmp	si, word ptr ds:[RECORD_END]	;@02CB6
	jb	E6_NEXT_SYMBOL	;@02CBA
; E6_DONE: the record is done.
E6_DONE:	ret	;@02CBC
; E6_KEEP_LOCAL: keep the 9-byte entry in DEBUG_RECORD in the local symbol buffer (LOCAL_SYMBOLS_PTR), with its
; offset in the list at LOCAL_LIST_PTR.
E6_KEEP_LOCAL:	mov	es, word ptr ds:[LOCAL_LIST_PTR+2]	;@02CBD
	mov	di, word ptr ds:[LOCAL_LIST_FILL]	;@02CC1
	mov	ax, word ptr ds:[LOCAL_SYMBOLS_FILL]	;@02CC5
	stosw	;@02CC8
	mov	word ptr ds:[LOCAL_LIST_FILL], di	;@02CC9
	mov	di, ax	;@02CCD
	mov	es, word ptr ds:[LOCAL_SYMBOLS_PTR+2]	;@02CCF
	shr	cx, 1	;@02CD3
	rep movsw	;@02CD5
	rcl	cx, 1	;@02CD7
	rep movsb	;@02CD9
	inc	word ptr ds:[LOCAL_SYMBOL_COUNT]	;@02CDB
	mov	word ptr ds:[LOCAL_SYMBOLS_FILL], di	;@02CDF
	jmp	E6_SYMBOL_DONE	;@02CE3
; E6_CLASS_HANDLERS: how a symbol's value is read, by the low three bits of its class byte.
E6_CLASS_HANDLERS	dw	E6_GROUP_ADDRESS, E6_SEGMENT_ADDRESS, E6_WORD, E6_WORD, E6_BYTE, E6_DWORD, E6_NOTHING, E6_NOTHING	;@02CE5
; E6_DWORD: class 5, two words.
E6_DWORD:	lodsw	;@02CF5
	mov	word ptr [di+DE_OFFSET], ax	;@02CF6
	lodsw	;@02CF9
	mov	word ptr [di+DE_SEGMENT], ax	;@02CFA
	ret	;@02CFD
; E6_GROUP_ADDRESS: class 0, a group index, then a segment index and offset.
E6_GROUP_ADDRESS:	sub	bx, bx	;@02CFE
	add	bl, byte ptr [si]	;@02D00
	jge	@@1	;@02D02
	inc	si	;@02D04
	sub	bl, 80h	;@02D05
	mov	bh, bl	;@02D08
	mov	bl, byte ptr [si]	;@02D0A
@@1:	inc	si	;@02D0C
	and	bx, bx	;@02D0D
	je	E6_SEGMENT_ADDRESS	;@02D0F
	dec	bx	;@02D11
	shl	bx, 1	;@02D12
	shl	bx, 1	;@02D14
	add	bx, word ptr ds:[MODULE_GROUP_BASE]	;@02D16
	LOADTAB	es, <MODULE_GROUPS_SEG>	;@02D1A
	mov	bx, word ptr es:[bx]	;@02D1E
	push	bx	;@02D21
	and	bx, 3	;@02D22
	shl	bx, 1	;@02D25
	shl	bx, 1	;@02D27
	shl	bx, 1	;@02D29
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@02D2B
	pop	bx	;@02D2F
	mov	ax, word ptr es:[bx]	;@02D30
	xor	cx, cx	;@02D33
	cmp	byte ptr [si], 0	;@02D35
	jne	E6_SEGMENT_ADDRESS	;@02D38
	cmp	byte ptr [si], 80h	;@02D3A
	sbb	si, -2	;@02D3D
	jmp	short E6_STORE_ADDRESS	;@02D40
; E6_SEGMENT_ADDRESS: class 1 (and class 0 with a segment index), a segment index and an
; offset: the frame value from SEGMENT_INDEX_BASE and the offset plus the segment's offset in
; its frame; for an absolute segment, bit 0 is set in DE_CLASS.
E6_SEGMENT_ADDRESS:	sub	bx, bx	;@02D42
	add	bl, byte ptr [si]	;@02D44
	jge	@@1	;@02D46
	inc	si	;@02D48
	sub	bl, 80h	;@02D49
	mov	bh, bl	;@02D4C
	mov	bl, byte ptr [si]	;@02D4E
@@1:	inc	si	;@02D50
	push	si	;@02D51
	call	SEGMENT_INDEX_BASE	;@02D52
	pop	si	;@02D55
ifndef	TC101
	cmp	bx, 1	;@02D56
	jne	E6_STORE_ADDRESS	;@02D59
	mov	bl, byte ptr [di+DE_CLASS]	;@02D5B
	and	bl, 0F8h	;@02D5E
	or	bl, 1	;@02D61
	or	byte ptr [di+DE_CLASS], bl	;@02D64
endif
; E6_STORE_ADDRESS: store segment AX and the offset after it (plus CX, the segment's base).
E6_STORE_ADDRESS:	mov	word ptr [di+DE_SEGMENT], ax	;@02D67
	lodsw	;@02D6A
	add	ax, cx	;@02D6B
	mov	word ptr [di+DE_OFFSET], ax	;@02D6D
; E6_NOTHING: classes 6 and 7, no value.
E6_NOTHING:	ret	;@02D70
; E6_WORD: classes 2 and 3, one word.
E6_WORD:	lodsw	;@02D71
; E6_STORE_WORD: store AX as the value, high word 0.
E6_STORE_WORD:	mov	word ptr [di+DE_SEGMENT], 0	;@02D72
	mov	word ptr [di+DE_OFFSET], ax	;@02D77
	ret	;@02D7A
; E6_BYTE: class 4, one signed byte.
E6_BYTE:	lodsb	;@02D7B
	cbw	;@02D7C
	jmp	E6_STORE_WORD	;@02D7D
; E6_SKIP: skip the rest of the record.
E6_SKIP:	mov	si, word ptr ds:[RECORD_END]	;@02D7F
	jmp	E6_DONE	;@02D83
; P2_COMENT_E7: COMENT class E7h, the end of a scope: write its locals, then the scope itself.
P2_COMENT_E7:	push	si	;@02D86
	call	WRITE_LOCAL_SYMBOLS	;@02D87
	pop	si	;@02D8A
	cmp	word ptr ds:[E5_SCOPE_STATE], 1	;@02D8B
	je	@@4	;@02D90
	sub	word ptr ds:[SCOPE_STACK_TOP], 16h	;@02D92
	jl	@@3	;@02D97
	mov	bx, word ptr ds:[SCOPE_STACK_TOP]	;@02D99
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02D9D
	lodsw	;@02DA1
	sub	ax, word ptr es:[bx+SC_OFFSET]	;@02DA2
	mov	word ptr es:[bx+SC_LENGTH], ax	;@02DA6
	mov	ax, word ptr ds:[DEBUG_SEGMENT_BASE]	;@02DAA
	add	word ptr es:[bx+SC_OFFSET], ax	;@02DAD
	push	si	;@02DB1
	mov	ax, word ptr es:[bx+SC_FILE_POS]	;@02DB2
	mov	dx, word ptr es:[bx+SC_FILE_POS+2]	;@02DB6
	mov	si, bx	;@02DBA
	mov	cx, 0Ch	;@02DBC
	mov	bx, DEBUG_SEGMENTS_PTR-2	;@02DBF
	call	IMAGE_WRITE_FAR	;@02DC2
	dec	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@02DC5
	cmp	word ptr ds:[HAS_SCOPE_CLASSES], 0	;@02DC9
	je	@@1	;@02DCE
	mov	si, word ptr ds:[SCOPE_STACK_TOP]	;@02DD0
	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02DD4
	mov	cx, 4	;@02DD8
	mov	ax, word ptr es:[si+SC_NUMBER]	;@02DDB
	dec	ax	;@02DDF
	mul	cx	;@02DE0
	add	ax, word ptr ds:[DEBUG_SCOPE_CLASSES_POS]	;@02DE2
	adc	dx, word ptr ds:[DEBUG_SCOPE_CLASSES_POS+2]	;@02DE6
	add	si, 12h	;@02DEA
	mov	bx, DEBUG_SEGMENTS_PTR-2	;@02DED
	call	IMAGE_WRITE_FAR	;@02DF0
@@1:	pop	si	;@02DF3
@@2:	ret	;@02DF4
@@3:	call	CORRUPT_OBJECT	;@02DF5
@@4:	dec	word ptr ds:[DEBUG_SCOPE_DEPTH]	;@02DF8
	mov	si, word ptr ds:[RECORD_END]	;@02DFC
	jmp	@@2	;@02E00
; WRITE_SOURCE_ENTRY: write a 6-byte source file entry, numbered by DEBUG_SOURCE_FILES_COUNT (also kept in CURRENT_SOURCE_FILE): AX and
; the two words at SI.
WRITE_SOURCE_ENTRY:	inc	word ptr ds:[DEBUG_SOURCE_FILES_COUNT]	;@02E02
	mov	bx, word ptr ds:[DEBUG_SOURCE_FILES_COUNT]	;@02E06
	mov	word ptr ds:[CURRENT_SOURCE_FILE], bx	;@02E0A
	mov	di, DEBUG_RECORD	;@02E0E
	mov	bx, di	;@02E11
	push	ds	;@02E13
	pop	es	;@02E14
	stosw	;@02E15
	movsw	;@02E16
	movsw	;@02E17
	push	si	;@02E18
	mov	si, bx	;@02E19
	mov	cx, 6	;@02E1B
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@02E1E
	mov	bx, DEBUG_SCOPES_POS-8	;@02E21
	call	WRITE_AT	;@02E24
	pop	si	;@02E27
	ret	;@02E28
; P2_COMENT_E8: COMENT class E8h: the source file of the lines that follow: index 0 is a new file, which is
; written; another index makes CURRENT_SOURCE_FILE one of the files written before.
P2_COMENT_E8:	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh	;@02E29
	sub	bx, bx	;@02E2F
	add	bl, byte ptr [si]	;@02E31
	jge	@@1	;@02E33
	inc	si	;@02E35
	sub	bl, 80h	;@02E36
	mov	bh, bl	;@02E39
	mov	bl, byte ptr [si]	;@02E3B
@@1:	inc	si	;@02E3D
	and	bx, bx	;@02E3E
	jne	@@2	;@02E40
	mov	ax, 1	;@02E42
	call	LOOKUP_NAME_SKIP	;@02E45
	call	WRITE_SOURCE_ENTRY	;@02E48
	jmp	short @@3	;@02E4B
@@2:	add	bx, word ptr ds:[MODULE_SOURCE_BASE]	;@02E4D
	mov	word ptr ds:[CURRENT_SOURCE_FILE], bx	;@02E51
	mov	si, word ptr ds:[RECORD_END]	;@02E55
@@3:	ret	;@02E59
; P2_COMENT_SKIP: pass 2, a Borland COMENT class TLINK has nothing to do with.
P2_COMENT_SKIP:	mov	si, word ptr ds:[RECORD_END]	;@02E5A
	ret	;@02E5E
; P2_COMENT_ED: COMENT class EDh: write a C++ class with its parents, or a list of overloaded functions.
P2_COMENT_ED:	lodsb	;@02E5F
	and	al, al	;@02E60
	je	@@4	;@02E62
	lodsb	;@02E64
	cbw	;@02E65
	and	al, al	;@02E66
	jns	@@1	;@02E68
	sub	al, 80h	;@02E6A
	mov	ah, al	;@02E6C
	lodsb	;@02E6E
@@1:	add	word ptr ds:[DEBUG_OVERLOADS_COUNT], ax	;@02E6F
	mov	cx, ax	;@02E73
@@2:	push	ds	;@02E75
	pop	es	;@02E76
	mov	di, DEBUG_RECORD	;@02E77
	lodsb	;@02E7A
	cbw	;@02E7B
	and	al, al	;@02E7C
	jns	@@3	;@02E7E
	sub	al, 80h	;@02E80
	mov	ah, al	;@02E82
	lodsb	;@02E84
@@3:	add	ax, word ptr ds:[MODULE_SOURCE_BASE]	;@02E85
	stosw	;@02E89
	movsw	;@02E8A
	lodsb	;@02E8B
	mov	ah, 0	;@02E8C
	stosw	;@02E8E
	push	cx	;@02E8F
	xor	ax, ax	;@02E90
	call	LOOKUP_NAME_SKIP	;@02E92
	push	si	;@02E95
	mov	si, DEBUG_RECORD	;@02E96
	mov	word ptr [si+DEO_NAME], ax	;@02E99
	mov	cx, 8	;@02E9C
	mov	bx, DEBUG_SCOPE_CLASSES_POS-4	;@02E9F
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@02EA2
	call	WRITE_AT	;@02EA5
	pop	si	;@02EA8
	pop	cx	;@02EA9
	loop	@@2	;@02EAA
	ret	;@02EAC
@@4:	sub	bx, bx	;@02EAD
	add	bl, byte ptr [si]	;@02EAF
	jge	@@5	;@02EB1
	inc	si	;@02EB3
	sub	bl, 80h	;@02EB4
	mov	bh, bl	;@02EB7
	mov	bl, byte ptr [si]	;@02EB9
@@5:	inc	si	;@02EBB
	push	bx	;@02EBC
	mov	di, DEBUG_RECORD	;@02EBD
	mov	ax, word ptr ds:[LAST_CLASS_NAME]	;@02EC0
	mov	word ptr [di+DEC_NAME], ax	;@02EC3
	mov	ax, word ptr ds:[MEMBER_LIST_INDEX]	;@02EC6
	mov	word ptr [di+DEC_MEMBER_LIST], ax	;@02EC9
	mov	ax, word ptr ds:[DEBUG_MEMBERS_COUNT]	;@02ECC
	inc	ax	;@02ECF
	mov	word ptr ds:[MEMBER_LIST_INDEX], ax	;@02ED0
	lodsw	;@02ED3
	mov	word ptr [di+DEC_WORD_8], ax	;@02ED4
	lodsb	;@02ED7
	mov	byte ptr [di+DEC_FLAGS], al	;@02ED8
	mov	ax, word ptr ds:[DEBUG_PARENTS_COUNT]	;@02EDB
	inc	ax	;@02EDE
	mov	word ptr [di], ax	;@02EDF
	lodsb	;@02EE1
	cbw	;@02EE2
	and	al, al	;@02EE3
	jns	@@6	;@02EE5
	sub	al, 80h	;@02EE7
	mov	ah, al	;@02EE9
	lodsb	;@02EEB
@@6:	mov	word ptr [di+DEC_PARENT_COUNT], ax	;@02EEC
	add	word ptr ds:[DEBUG_PARENTS_COUNT], ax	;@02EEF
	mov	cx, ax	;@02EF3
	pop	ax	;@02EF5
	push	si	;@02EF6
	push	cx	;@02EF7
	add	ax, word ptr ds:[MODULE_CLASS_BASE]	;@02EF8
	dec	ax	;@02EFC
	mov	cx, 0Bh	;@02EFD
	mul	cx	;@02F00
	add	ax, word ptr ds:[DEBUG_CLASSES_POS]	;@02F02
	adc	dx, word ptr ds:[DEBUG_CLASSES_POS+2]	;@02F06
	mov	si, DEBUG_RECORD	;@02F0A
	mov	bx, OVERLAY_INT_INSTRUCTION+2	;@02F0D
	call	IMAGE_WRITE_FAR	;@02F10
	pop	cx	;@02F13
	pop	si	;@02F14
	jcxz	@@8	;@02F15
	mov	bx, si	;@02F17
	mov	dx, cx	;@02F19
	mov	ax, word ptr ds:[MODULE_CLASS_BASE]	;@02F1B
@@7:	add	word ptr [bx], ax	;@02F1E
	inc	bx	;@02F20
	inc	bx	;@02F21
	loop	@@7	;@02F22
	push	bx	;@02F24
	mov	cx, dx	;@02F25
	shl	cx, 1	;@02F27
	mov	bx, DEBUG_CLASSES_POS+4	;@02F29
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@02F2C
	call	WRITE_AT	;@02F2F
	pop	si	;@02F32
@@8:	inc	word ptr ds:[DEBUG_CLASSES_COUNT]	;@02F33
	ret	;@02F37
; P2_COMENT_F8: COMENT class F8h: the symbol number of the function goes in the outermost scope open.
P2_COMENT_F8:	call	SYMBOL_NUMBER_OF_NAME	;@02F38
	and	ax, ax	;@02F3B
	jne	@@1	;@02F3D
	mov	ax, 0FFFFh	;@02F3F
@@1:	mov	es, word ptr ds:[SCOPE_STACK_PTR+2]	;@02F42
	mov	word ptr es:[SC_FUNCTION_SYMBOL], ax	;@02F46
	ret	;@02F4A
ifdef	TC101
P2_COMENT_EE	equ	P2_COMENT_SKIP	; no coverage in 3.01
else
; P2_COMENT_EE: COMENT class EEh: keep the coverage offsets of a segment, moved by the segment's place, for
; FINISH_MODULE_DEBUG.
P2_COMENT_EE:	cmp	byte ptr ds:[OPTION_Z2], 1	;@02F4B
	je	@@5	;@02F50
	sub	bx, bx	;@02F52
	add	bl, byte ptr [si]	;@02F54
	jge	@@1	;@02F56
	inc	si	;@02F58
	sub	bl, 80h	;@02F59
	mov	bh, bl	;@02F5C
	mov	bl, byte ptr [si]	;@02F5E
@@1:	inc	si	;@02F60
	cmp	bx, 4000h	;@02F61
	jg	@@6	;@02F65
	dec	bx	;@02F67
	xchg	ax, bx	;@02F68
	mov	ah, size SEGMENT_ENTRY	;@02F69
	mul	ah	;@02F6B
	xchg	ax, bx	;@02F6D
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@02F6E
@@2:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@02F72
	mov	dx, word ptr es:[bx+SG_OFFSET]	;@02F76
	les	di, dword ptr ds:[COVERAGE_BUFFER_PTR]	;@02F7A
	mov	word ptr es:[di], bx	;@02F7E
	inc	di	;@02F81
	inc	di	;@02F82
	mov	cx, word ptr ds:[RECORD_END]	;@02F83
	sub	cx, si	;@02F87
	shr	cx, 1	;@02F89
	mov	word ptr es:[di], cx	;@02F8B
	inc	di	;@02F8E
	inc	di	;@02F8F
	jcxz	@@4	;@02F90
@@3:	lodsw	;@02F92
	add	ax, dx	;@02F93
	stosw	;@02F95
	mov	word ptr ds:[COVERAGE_BUFFER_PTR], di	;@02F96
	loop	@@3	;@02F9A
@@4:	ret	;@02F9C
@@5:	mov	si, word ptr ds:[RECORD_END]	;@02F9D
	jmp	@@4	;@02FA1
@@6:	sub	bx, 4001h	;@02FA3
	shl	bx, 1	;@02FA7
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@02FA9
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@02FAD
	mov	bx, word ptr es:[bx]	;@02FB1
	push	bx	;@02FB4
	and	bx, 3	;@02FB5
	shl	bx, 1	;@02FB8
	shl	bx, 1	;@02FBA
	shl	bx, 1	;@02FBC
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@02FBE
	pop	bx	;@02FC2
	mov	ax, word ptr es:[bx+SY_MODULE]	;@02FC3
	cmp	ax, word ptr ds:[PASS2_MODULE]	;@02FC7
	jne	@@7	;@02FCB
	mov	bx, word ptr es:[bx]	;@02FCD
	jmp	@@2	;@02FD0
@@7:	mov	si, word ptr ds:[RECORD_END]	;@02FD2
	jmp	@@4	;@02FD6
endif

; pass 2: the handlers of the COMENT classes E2h..F8h
PASS2_COMENT_CLASSES	dw	P2_COMENT_E2, P2_COMENT_E3, P2_COMENT_E4, P2_COMENT_E5, P2_COMENT_E6, P2_COMENT_E7, P2_COMENT_E8, P2_COMENT_SKIP	;@02FD8
	dw	P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_ED, P2_COMENT_EE, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP
	dw	P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_SKIP, P2_COMENT_F8
; COMENT2: pass 2, COMENT (88h).
COMENT2:	lodsw	;@03006
	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@03007
	je	@@1	;@0300C
ifndef	IDE
	cmp	byte ptr ds:[FILE_NO_DEBUG], 0	;@0300E
	jne	@@1	;@03013
endif
	mov	bl, ah	;@03015
	xor	bh, bh	;@03017
	sub	bx, 0E2h	;@03019
	jl	@@1	;@0301D
	cmp	bx, 17h	;@0301F
	jae	@@1	;@03022
	shl	bx, 1	;@03024
	call	word ptr cs:PASS2_COMENT_CLASSES[bx]	;@03026
	cmp	si, word ptr ds:[RECORD_END]	;@0302B
	je	@@1	;@0302F
	call	CORRUPT_OBJECT	;@03031
@@1:	jmp	LEAVE_REST_OF_RECORD	;@03034
; EXPAND_LIDATA_BLOCK: expand one iterated data block of a LIDATA record (a repeat count, then
; nested blocks or the data), recursively.
EXPAND_LIDATA_BLOCK:	push	ax	;@03037
	lodsw	;@03038
	xchg	ax, bx	;@03039
ifndef	IDE
	mov	di, word ptr ds:[DATA_RECORD_32BIT]	;@0303A
	and	di, di	;@0303E
	je	@@2	;@03040
	lodsw	;@03042
	xchg	ax, di	;@03043
endif
	jmp	short @@2	;@03044
@@1:	pop	si	;@03046
@@2:	push	si	;@03047
	lodsw	;@03048
	or	ax, ax	;@03049
	je	@@5	;@0304B
ifndef	IDE
	push	di	;@0304D
endif
	push	bx	;@0304E
@@3:	call	EXPAND_LIDATA_BLOCK	;@0304F
	dec	ax	;@03052
	jne	@@3	;@03053
	pop	bx	;@03055
ifdef	IDE
	dec	bx	;+20D1
else
	pop	di	;@03056
	sub	bx, 1	;@03057
	sbb	di, 0	;@0305A
	jne	@@1	;@0305D
	or	bx, bx	;@0305F
endif
	jne	@@1	;@03061
	jmp	short @@6	;@03063
@@4:	pop	si	;@03065
@@5:	push	si	;@03066
ifndef	IDE
	push	di	;@03067
endif
	push	bx	;@03068
	lodsb	;@03069
	mov	ah, 0	;@0306A
	xchg	ax, cx	;@0306C
	call	STORE_IMAGE	;@0306D
	xchg	ax, cx	;@03070
	pop	bx	;@03071
ifdef	IDE
	dec	bx	;+20E2
else
	pop	di	;@03072
	sub	bx, 1	;@03073
	sbb	di, 0	;@03076
	jne	@@4	;@03079
	or	bx, bx	;@0307B
endif
	jne	@@4	;@0307D
	pop	ax	;@0307F
@@6:	pop	ax	;@03080
	pop	ax	;@03081
	ret	;@03082
; P2_FLUSH_DATA: write the data record held from the last LEDATA (DATA_RECORD_KIND 0) or LIDATA
; (1, expanded by EXPAND_LIDATA_BLOCK), its fixups already applied, to the image at
; (DATA_SEGMENT_OVERLAY:(DATA_SEGMENT_FRAME + HEADER_PARAGRAPHS)) * 16 + DATA_RECORD_OFFSET (32
; bits), with one byte more in front when FAR_CALL_CARRY_BYTES is set (CHECK_FAR_CALL rewrote the
; opcode before the record); then no record is held (DATA_RECORD_KIND FFh). Keeps
; HELD_DATA_LAST_BYTE, HELD_DATA_END and HELD_DATA_SEGMENT for CHECK_FAR_CALL (FFFFh when no
; record was held). Called by LEDATA2, LIDATA2 and MODEND2.
P2_FLUSH_DATA:	push	si	;@03083
	cmp	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@03084
	je	@@5	;@03089
	mov	cx, word ptr ds:[DATA_RECORD_LENGTH]	;@0308B
	mov	si, RECORD_DATA_BUFFER	;@0308F
	mov	bx, cx	;@03092
	mov	al, byte ptr [bx+si-1]	;@03094
	mov	byte ptr ds:[HELD_DATA_LAST_BYTE], al	;@03097
	mov	bx, word ptr ds:[DATA_RECORD_OFFSET]	;@0309A
	mov	dx, cx	;@0309E
	add	dx, bx	;@030A0
	mov	word ptr ds:[HELD_DATA_END], dx	;@030A2
	mov	dx, word ptr ds:[RECORD_DATA_SEGMENT]	;@030A6
	mov	word ptr ds:[HELD_DATA_SEGMENT], dx	;@030AA
	sub	ax, ax	;@030AE
	xchg	byte ptr ds:[FAR_CALL_CARRY_BYTES], al	;@030B0
	add	cx, ax	;@030B4
	sub	si, ax	;@030B6
	sub	bx, ax	;@030B8
	mov	ax, word ptr ds:[DATA_SEGMENT_FRAME]	;@030BA
	add	ax, word ptr ds:[HEADER_PARAGRAPHS]	;@030BD
	mov	dl, byte ptr ds:[DATA_SEGMENT_OVERLAY]	;@030C1
	mov	dh, 0	;@030C5
	adc	dl, dh	;@030C7
	shl	ax, 1	;@030C9
	rcl	dx, 1	;@030CB
	shl	ax, 1	;@030CD
	rcl	dx, 1	;@030CF
	shl	ax, 1	;@030D1
	rcl	dx, 1	;@030D3
	shl	ax, 1	;@030D5
	rcl	dx, 1	;@030D7
	add	ax, bx	;@030D9
ifdef	IDE
	adc	dl, dh	;+2141
else
	adc	dx, word ptr ds:[DATA_RECORD_OFFSET+2]	;@030DB
endif
	cmp	byte ptr ds:[DATA_RECORD_KIND], 1	;@030DF
	je	@@2	;@030E4
	call	STORE_IMAGE	;@030E6
@@1:	pop	si	;@030E9
	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@030EA
	ret	;@030EF
@@2:	xchg	ax, cx	;@030F0
	add	ax, RECORD_DATA_BUFFER	;@030F1
	jmp	short @@4	;@030F4
@@3:	call	EXPAND_LIDATA_BLOCK	;@030F6
@@4:	cmp	si, ax	;@030F9
	jb	@@3	;@030FB
	jmp	@@1	;@030FD
@@5:	mov	word ptr ds:[HELD_DATA_SEGMENT], 0FFFFh	;@030FF
	jmp	@@1	;@03105
; CHECK_FAR_CALL: a pointer fixup whose target segment BX is the first segment of the frame
; holding the fixup (RECORD_DATA_SEGMENT), that frame being code or overlay (GE_KIND 1 or 3):
; if the opcode before the fixup at DX (DATA_BUFFER_OPCODE, or HELD_DATA_LAST_BYTE when the
; fixup starts a record continuing the held one) is a far call 9Ah, it becomes NOP, PUSH CS,
; CALL near (90h 0Eh E8h); a far jump EAh becomes NOP, NOP, JMP near (90h 90h E9h). The fixup
; then becomes a near offset 2 bytes on (DX += F802h: offset +2, pointer -> offset location),
; CX = the displacement from the next instruction, FIXUP_DEFAULT_OFFSET = FFFFh, and
; FAR_CALL_CARRY_BYTES = 1 when the opcode was in the previous record; returns carry set.
; Otherwise carry clear and nothing changed. Callers FIX_POINTER, DECODE_FIXUP (NE output).
CHECK_FAR_CALL:	push	di	;@03107
	push	si	;@03108
	push	ax	;@03109
	mov	di, word ptr ds:[RECORD_DATA_SEGMENT]	;@0310A
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0310E
endif
	mov	di, word ptr es:[di+SG_FRAME]	;@03112
	LOADTAB	es, <GROUP_TABLE_SEG>	;@03115
	cmp	byte ptr es:[di+GE_KIND], 1	;@03119
	je	@@1	;@0311E
	cmp	byte ptr es:[di+GE_KIND], 3	;@03120
	jne	@@7	;@03125
@@1:	cmp	bx, word ptr es:[di+GE_FIRST_SEGMENT]	;@03127
	jne	@@7	;@0312B
	mov	di, 3FFh	;@0312D
	and	di, dx	;@03130
	je	@@6	;@03132
	mov	al, byte ptr [di+DATA_BUFFER_OPCODE]	;@03134
@@2:	mov	si, word ptr [di+RECORD_DATA_BUFFER]	;@03138
	cmp	al, 9Ah	;@0313C
	je	@@3	;@0313E
	cmp	al, 0EAh	;@03140
	jne	@@7	;@03142
	mov	word ptr [di+DATA_BUFFER_OPCODE], 9090h	;@03144
	mov	byte ptr [di+RECORD_DATA_BUFFER+1], 0E9h	;@0314A
	jmp	short @@4	;@0314F
@@3:	mov	word ptr [di+DATA_BUFFER_OPCODE], 0E90h	;@03151
	mov	byte ptr [di+RECORD_DATA_BUFFER+1], 0E8h	;@03157
@@4:	or	di, di	;@0315C
	jne	@@5	;@0315E
	mov	byte ptr ds:[FAR_CALL_CARRY_BYTES], 1	;@03160
@@5:	add	dx, 0F802h	;@03165
	mov	word ptr [di+RECORD_DATA_BUFFER+2], si	;@03169
	sub	cx, di	;@0316D
	sub	cx, 4	;@0316F
	sub	cx, word ptr ds:[DATA_RECORD_OFFSET]	;@03172
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@03176
	stc	;@0317C
	jmp	short @@8	;@0317D
@@6:	mov	si, word ptr ds:[HELD_DATA_SEGMENT]	;@0317F
	cmp	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@03183
	jne	@@7	;@03187
	mov	si, word ptr ds:[HELD_DATA_END]	;@03189
	cmp	si, word ptr ds:[DATA_RECORD_OFFSET]	;@0318D
	jne	@@7	;@03191
	mov	al, byte ptr ds:[HELD_DATA_LAST_BYTE]	;@03193
	jmp	@@2	;@03196
@@7:	clc	;@03198
@@8:	pop	ax	;@03199
	pop	si	;@0319A
	pop	di	;@0319B
	ret	;@0319C
; TARGET_OFFSET: the target offset of the fixup at DX in the record buffer: CX plus the word
; already there (or the default in FIXUP_DEFAULT_OFFSET), with the target's segment entry BX.
TARGET_OFFSET:	mov	di, 3FFh	;@0319D
	and	di, dx	;@031A0
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@031A2
	mov	bx, word ptr es:[bx+SG_STUB_SEGMENT]	;@031A6
	cmp	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0	;@031AA
	je	@@1	;@031AF
	cmp	word ptr [di+RECORD_DATA_BUFFER], 0	;@031B1
	jne	@@1	;@031B6
	mov	cx, word ptr ds:[FIXUP_DEFAULT_OFFSET]	;@031B8
	ret	;@031BC
@@1:	add	cx, word ptr [di+RECORD_DATA_BUFFER]	;@031BD
	mov	si, word ptr es:[bx+SG_PUBLICS]	;@031C1
	jmp	short @@3	;@031C5
@@2:	mov	si, word ptr es:[si+SY_NEXT_IN_SEGMENT]	;@031C7
@@3:	cmp	si, -1	;@031CB
	je	@@4	;@031CE
	push	si	;@031D0
	and	si, 3	;@031D1
	shl	si, 1	;@031D4
	shl	si, 1	;@031D6
	shl	si, 1	;@031D8
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@031DA
	pop	si	;@031DE
	cmp	cx, word ptr es:[si+SY_OFFSET]	;@031DF
	jne	@@2	;@031E3
	mov	word ptr [di+RECORD_DATA_BUFFER], 0	;@031E5
	mov	cx, word ptr es:[si+SY_STUB_OFFSET]	;@031EB
	ret	;@031EF
@@4:	sub	cx, word ptr [di+RECORD_DATA_BUFFER]	;@031F0
	ret	;@031F4

; the fixup handlers, by location type (bits 2-4 of the locat byte: lobyte, offset, base, pointer, hibyte, loader-resolved offset)
FIXUP_LOCATIONS	dw	FIX_LOBYTE, FIX_OFFSET, FIX_BASE, FIX_POINTER, FIX_LOBYTE, FIX_LOADER_OFFSET, FIX_LOBYTE, FIX_LOBYTE	;@031F5
; FIXUP_BY_LOCATION: (DECODE_IN_FRAME) segment BX is in the overlay class or @OVYDATA: go to
; the handler of the fixup's location type (FIXUP_LOCATIONS, bits 2-4 of DH), which may point
; the target at its overlay stub (stub segment in BX, stub offset in CX) or make a far call or
; jump near (CHECK_FAR_CALL). Saves DI, SI and AX; every handler returns through FIX_LOBYTE.
FIXUP_BY_LOCATION:	push	di	;@03205
	push	si	;@03206
	push	ax	;@03207
	mov	ax, 1Ch	;@03208
	and	al, dh	;@0320B
	shr	ax, 1	;@0320D
	xchg	ax, di	;@0320F
	jmp	word ptr cs:FIXUP_LOCATIONS[di]	;@03210
; FIX_OFFSET: offset location: nothing for a target in @OVYDATA, for a fixup in a frame that
; is not code or overlay (GE_KIND 1 or 3), or for a target segment BX that is that frame's first
; segment; otherwise use the target's overlay stub (FIX_LOADER_OFFSET).
FIX_OFFSET:	mov	ax, word ptr ds:[OVYDATA_NAME]	;@03215
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@03218
endif
	cmp	ax, word ptr es:[bx+SD_CLASS]	;@0321C
	je	FIX_LOBYTE	;@03220
	mov	di, word ptr ds:[RECORD_DATA_SEGMENT]	;@03222
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03226
endif
	mov	di, word ptr es:[di+SG_FRAME]	;@0322A
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0322D
	cmp	byte ptr es:[di+GE_KIND], 1	;@03231
	je	@@1	;@03236
	cmp	byte ptr es:[di+GE_KIND], 3	;@03238
	jne	FIX_LOBYTE	;@0323D
@@1:	cmp	bx, word ptr es:[di+GE_FIRST_SEGMENT]	;@0323F
	jne	FIX_LOADER_OFFSET	;@03243
	jmp	short FIX_LOBYTE	;@03245
; FIX_POINTER: far pointer location: a target in @OVYDATA gets its stub segment
; (FIX_LOBYTE_SEGMENT); a far call or jump into the same code frame is made near (CHECK_FAR_CALL,
; done when it was); otherwise the target becomes its overlay stub (FIX_LOADER_OFFSET).
FIX_POINTER:	mov	ax, word ptr ds:[OVYDATA_NAME]	;@03247
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0324A
endif
	cmp	ax, word ptr es:[bx+SD_CLASS]	;@0324E
	je	FIX_LOBYTE_SEGMENT	;@03252
	call	CHECK_FAR_CALL	;@03254
	jb	FIX_LOBYTE	;@03257
; FIX_LOADER_OFFSET: loader-resolved offset location, also the tail of FIX_OFFSET and
; FIX_POINTER: point the target at its overlay stub (TARGET_OFFSET): BX = the stub segment, CX =
; the external's stub offset (FIXUP_DEFAULT_OFFSET) when the word at the fixup is 0, else the
; SY_STUB_OFFSET of the overlay segment's public at the target offset (the word cleared); when
; no public is at that offset (SI = FFFFh), warn (FIXUP_OVERLAY_STUB).
FIX_LOADER_OFFSET:	call	TARGET_OFFSET	;@03259
	cmp	si, -1	;@0325C
	je	FIXUP_OVERLAY_STUB	;@0325F
; FIX_LOBYTE: low byte, high byte and unknown locations: no overlay redirection; also the
; common exit of every FIXUP_LOCATIONS handler (restores AX, SI and DI).
FIX_LOBYTE:	pop	ax	;@03261
	pop	si	;@03262
	pop	di	;@03263
	ret	;@03264
; FIX_BASE: segment (base) location: the target segment becomes its overlay stub segment
; (FIX_LOBYTE_SEGMENT); for a target in @OVYDATA BASE_FIXUP_SEGMENT is also set to FFFFh.
FIX_BASE:	mov	ax, word ptr ds:[OVYDATA_NAME]	;@03265
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@03268
endif
	cmp	ax, word ptr es:[bx+SD_CLASS]	;@0326C
	jne	FIX_LOBYTE_SEGMENT	;@03270
	mov	word ptr ds:[BASE_FIXUP_SEGMENT], 0FFFFh	;@03272
; FIX_LOBYTE_SEGMENT: replace the target segment BX with its overlay stub segment (SG_STUB_SEGMENT) and return through FIX_LOBYTE.
ifdef	TC101
FIX_LOBYTE_SEGMENT:
else
FIX_LOBYTE_SEGMENT:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03278
endif
	mov	bx, word ptr es:[bx+SG_STUB_SEGMENT]	;@0327C
	jmp	FIX_LOBYTE	;@03280
; FIXUP_OVERLAY_STUB: (FIX_LOADER_OFFSET) no public of the overlay segment is at the target
; offset: warn "No stub for fixup at <segment>:<offset>" with the fixup's own segment
; (RECORD_DATA_SEGMENT) and offset, and return through FIX_LOBYTE with the offset unchanged (BX
; is already the stub segment).
ifdef	IDE3
; the IDE's message; then the text for the map file, as in the other program
FIXUP_OVERLAY_STUB:	push	si
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]
	LOADTAB	es, SEGDEF_TABLE_SEG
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
	mov	word ptr ds:[MESSAGE_KIND], 1
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	push	ds
	mov	ax, MESSAGE_NAME_2
	push	ax
	push	ds
	mov	ax, MESSAGE_NAME_1
	push	ax
	mov	cx, 8
	mov	ax, M_NO_STUB_FOR_FIXUP
	call	DISPLAY_MESSAGE
	pop	si
	push	bx
endif
ifdef	TL3
FIXUP_OVERLAY_STUB:	push	bx	;~02997
endif
ifdef	TC101
	push	cx	;~02998
	push	ds	;~02999
	call	BEGIN_WARNING	;~0299A
	call	PUT_INLINE	;~0299D
	db	21, 'No stub for fixup at '	;~029A0
else
FIXUP_OVERLAY_STUB:	push	si	;@03282
endif
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@03283
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@03287
	mov	si, word ptr es:[si+SD_NAME]	;@0328B
ifdef	TC101
	call	WRITE_ENTRYS_NAME	;~029C2
	mov	al, 3Ah	;~029C5
	call	EMIT_CHAR	;~029C7
else
	mov	di, MESSAGE_NAME_1	;@0328E
	call	TAKE_NAME	;@03291
endif
	mov	ax, word ptr ds:[FIXUP_LOCAT_WORD]	;@03294
	and	ax, 3FFh	;@03297
	add	ax, word ptr ds:[DATA_RECORD_OFFSET]	;@0329A
ifdef	TC101
	call	WRITE_HEXWORD	;~029D4
	call	PUT_INLINE	;~029D7
	db	11, ' in module '	;~029DA
	call	WRITE_NAME_OF_MODULE	;~029E6
	call	CLOSE_LINE	;~029E9
	pop	ds	;~029EC
	pop	cx	;~029ED
else
	mov	di, MESSAGE_NAME_2	;@0329E
	push	ax	;@032A1
	mov	al, ah	;@032A2
	call	BYTE_IN_HEX	;@032A4
	pop	ax	;@032A7
	call	BYTE_IN_HEX	;@032A8
	mov	byte ptr [di], 0	;@032AB
	mov	ds, word ptr TABLES_SEGMENT	;@032AE
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@032B3
	push	ds	;@032B9
	mov	ax, MESSAGE_NAME_2	;@032BA
	push	ax	;@032BD
	push	ds	;@032BE
	mov	ax, MESSAGE_NAME_1	;@032BF
	push	ax	;@032C2
	mov	cx, 8	;@032C3
	push	cx	;@032C6
	mov	ax, M_NO_STUB_FOR_FIXUP	;@032C7
	push	ax	;@032CA
	call	WARNING	;@032CB
	pop	si	;@032CE
endif
ifdef	TLINKX
	jmp	FIX_LOBYTE	;=0329F
else
ifndef	TC101
	JMPN	FIX_LOBYTE	;@032CF
endif
endif
ifndef	TC101
; FIND_FP_FIXUP_NAME: (DECODE_FIXUP, NE output) for an absolute external ES:BX, look its name
; up among the nine floating-point fixup names (FP_NAME_ENTRIES: FIARQQ .. FJCRQQ, entered by
; PREDEFINE_NAMES); when found, the target value is 0 (CX, FIXUP_TARGET_HIGH), FIXUP_FLAGS gets
; 40h and the name is kept in FP_FIXUP_NAME, from which NE_FLOAT_OSFIXUP (called by
; FIXUPP2) makes an NE OS fixup for the first six names. Keeps AX, BX, SI.
FIND_FP_FIXUP_NAME:	push	ax	;@032D1
	push	bx	;@032D2
	push	si	;@032D3
	mov	ax, word ptr es:[bx+SY_NAME]	;@032D4
	mov	si, FP_NAME_ENTRIES	;@032D8
	mov	bx, 9	;@032DB
@@1:	cmp	ax, word ptr [si]	;@032DE
	je	@@3	;@032E0
	add	si, 2	;@032E2
	dec	bx	;@032E5
	jne	@@1	;@032E6
@@2:	pop	si	;@032E8
endif
	pop	bx	;@032E9
ifdef	TC101
	jmp	FIX_LOBYTE	;~029EF
else
	pop	ax	;@032EA
	ret	;@032EB
@@3:	xor	cx, cx	;@032EC
	mov	word ptr ds:[FIXUP_TARGET_HIGH], cx	;@032EE
	or	byte ptr ds:[FIXUP_FLAGS], 40h	;@032F2
	mov	word ptr ds:[FP_FIXUP_NAME], ax	;@032F7
	jmp	@@2	;@032FA
endif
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
DECODE_FIXUP:	mov	word ptr ds:[FIXUP_LOCAT_WORD], dx	;@032FC
	xor	ax, ax	;@03300
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], ax	;@03302
	mov	word ptr ds:[FIXUP_LOCATION], ax	;@03305
ifndef	IDE
	mov	word ptr ds:[FIXUP_LOCATION+2], ax	;@03308
endif
	mov	byte ptr ds:[FIXUP_FLAGS], al	;@0330B
	mov	word ptr ds:[FIXUP_TARGET_HIGH], ax	;@0330E
	dec	ax	;@03311
	mov	word ptr ds:[FIXUP_TARGET_NAME], ax	;@03312
	mov	word ptr ds:[FIXUP_TARGET_SYMBOL], ax	;@03315
	lodsb	;@03318
	mov	ah, al	;@03319
	and	al, 0F0h	;@0331B
	js	@@2	;@0331D
	cmp	al, 30h	;@0331F
	jae	@@3	;@03321
	sub	bx, bx	;@03323
	add	bl, byte ptr [si]	;@03325
	jge	@@1	;@03327
	inc	si	;@03329
	sub	bl, 80h	;@0332A
	mov	bh, bl	;@0332D
	mov	bl, byte ptr [si]	;@0332F
@@1:	inc	si	;@03331
	mov	bp, bx	;@03332
	jmp	short @@4	;@03334
@@2:	shr	al, 1	;@03336
	shr	al, 1	;@03338
	shr	al, 1	;@0333A
	mov	bx, ax	;@0333C
	and	bx, 6	;@0333E
	mov	bp, word ptr [bx+FRAME_THREAD_INDEX]	;@03341
	shr	bx, 1	;@03345
	mov	al, byte ptr [bx+FRAME_THREAD_METHOD]	;@03347
	jmp	short @@4	;@0334B
@@3:	ja	@@4	;@0334D
	xchg	ax, bp	;@0334F
	lodsw	;@03350
	xchg	ax, bp	;@03351
@@4:	test	ah, 8	;@03352
	jne	@@6	;@03355
	test	ah, 4	;@03357
	jne	@@10	;@0335A
	and	ah, 3	;@0335C
	cmp	ah, 3	;@0335F
	je	@@8	;@03362
	sub	bx, bx	;@03364
	add	bl, byte ptr [si]	;@03366
	jge	@@5	;@03368
	inc	si	;@0336A
	sub	bl, 80h	;@0336B
	mov	bh, bl	;@0336E
	mov	bl, byte ptr [si]	;@03370
@@5:	inc	si	;@03372
	xchg	ax, cx	;@03373
	lodsw	;@03374
	xchg	ax, cx	;@03375
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@03376
	je	@@12	;@0337B
	push	word ptr [si]	;@0337D
	inc	si	;@0337F
	inc	si	;@03380
	pop	word ptr ds:[FIXUP_TARGET_HIGH]	;@03381
endif
	jmp	short @@12	;@03385
@@6:	sub	cx, cx	;@03387
	test	ah, 4	;@03389
	jne	@@7	;@0338C
	xchg	ax, cx	;@0338E
	lodsw	;@0338F
	xchg	ax, cx	;@03390
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@03391
	je	@@7	;@03396
	xchg	ax, bx	;@03398
	lodsw	;@03399
	xchg	ax, bx	;@0339A
	mov	word ptr ds:[FIXUP_TARGET_HIGH], bx	;@0339B
endif
@@7:	mov	bl, ah	;@0339F
	and	bx, 3	;@033A1
	mov	ah, byte ptr [bx+TARGET_THREAD_METHOD]	;@033A4
	shl	bx, 1	;@033A8
	mov	bx, word ptr [bx+TARGET_THREAD_INDEX]	;@033AA
	jmp	short @@12	;@033AE
@@8:	mov	bx, word ptr [si]	;@033B0
	mov	cx, word ptr [si+2]	;@033B2
	add	si, 4	;@033B5
	jmp	short @@12	;@033B8
@@9:	mov	bx, word ptr [si]	;@033BA
	add	si, 2	;@033BC
	jmp	short @@12	;@033BF
@@10:	sub	cx, cx	;@033C1
	and	ah, 3	;@033C3
	cmp	ah, 3	;@033C6
	je	@@9	;@033C9
	sub	bx, bx	;@033CB
	add	bl, byte ptr [si]	;@033CD
	jge	@@11	;@033CF
	inc	si	;@033D1
	sub	bl, 80h	;@033D2
	mov	bh, bl	;@033D5
	mov	bl, byte ptr [si]	;@033D7
@@11:	inc	si	;@033D9
@@12:	cmp	ah, 2	;@033DA
	je	@@13	;@033DD
	ja	@@14	;@033DF
	or	ah, ah	;@033E1
	je	@@16	;@033E3
ifdef	TC101
	jmp	short @@20	;~02ADA
else
	jmp	@@20	;@033E5
endif
@@13:	jmp	@@27	;@033E8
@@14:	jmp	@@35	;@033EB
@@15:	jmp	FIXUP_OVERFLOW	;@033EE
@@16:	cmp	bx, 4000h	;@033F1
	jle	@@17	;@033F5
	jmp	@@26	;@033F7
@@17:	or	byte ptr ds:[FIXUP_FLAGS], 4	;@033FA
	cmp	bx, word ptr ds:[MODULE_SEGMENT_COUNT]	;@033FF
	ja	@@15	;@03403
	dec	bx	;@03405
	xchg	ax, bx	;@03406
	mov	ah, size SEGMENT_ENTRY	;@03407
	mul	ah	;@03409
	xchg	ax, bx	;@0340B
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@0340C
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03410
	add	cx, word ptr es:[bx+SG_OFFSET]	;@03414
ifndef	IDE
	xchg	ax, di	;@03418
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]	;@03419
	mov	ah, 0	;@0341D
	adc	word ptr ds:[FIXUP_TARGET_HIGH], ax	;@0341F
	xchg	ax, di	;@03423
endif
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@03424
endif
	test	byte ptr es:[bx+SD_ACBP], 0E0h	;@03428
	je	@@18	;@0342D
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0342F
endif
	mov	di, word ptr es:[bx+SG_LEADER]	;@03433
	or	byte ptr ds:[FIXUP_FLAGS], 10h	;@03437
	JMPN	@@21	;@0343C
@@18:	or	byte ptr ds:[FIXUP_FLAGS], 1	;@0343E
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@03443
ifdef	TC101
	mov	di, word ptr es:[bx+SG_FRAME]	;~02B34
	jmp	@@36	;~02B38
else
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03449
	mov	di, word ptr es:[bx]	;@0344D
	jmp	@@36	;@03450
@@19:	mov	bx, word ptr es:[bx]	;@03453
	push	bx	;@03456
	and	bx, 3	;@03457
	shl	bx, 1	;@0345A
	shl	bx, 1	;@0345C
	shl	bx, 1	;@0345E
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@03460
	pop	bx	;@03464
	mov	bx, word ptr es:[bx]	;@03465
	LOADTAB	es, <GROUP_TABLE_SEG>	;@03468
	mov	di, word ptr es:[bx+GE_FIRST_SEGMENT]	;@0346C
	jmp	short @@21	;@03470
endif
@@20:	dec	bx	;@03472
	shl	bx, 1	;@03473
	shl	bx, 1	;@03475
	add	bx, word ptr ds:[MODULE_GROUP_BASE]	;@03477
	LOADTAB	es, <MODULE_GROUPS_SEG>	;@0347B
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0347F
	je	@@19	;@03484
endif
	mov	di, word ptr es:[bx]	;@03486
	mov	bx, word ptr es:[bx+GD_FIRST_SEGMENT]	;@03489
	push	di	;@0348D
	and	di, 3	;@0348E
	shl	di, 1	;@03491
	shl	di, 1	;@03493
	shl	di, 1	;@03495
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>	;@03497
	pop	di	;@0349B
	mov	di, word ptr es:[di]	;@0349C
	mov	word ptr ds:[FRAME_GROUP_ENTRY], di	;@0349F
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@034A3
	mov	di, word ptr es:[bx+SG_FRAME]	;@034A7
	cmp	di, word ptr ds:[FRAME_GROUP_ENTRY]	;@034AA
	jne	@@24	;@034AE
	LOADTAB	es, <GROUP_TABLE_SEG>	;@034B0
	mov	di, word ptr es:[di+GE_FIRST_SEGMENT]	;@034B4
@@21:	test	dh, 40h	;@034B8
	je	@@22	;@034BB
	jmp	@@36	;@034BD
@@22:	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@034C0
	push	ax	;@034C6
	mov	ax, 3FFh	;@034C7
	and	ax, dx	;@034CA
ifndef	IDE
	push	dx	;@034CC
	mov	dx, word ptr ds:[DATA_RECORD_OFFSET+2]	;@034CD
endif
	add	ax, word ptr ds:[DATA_RECORD_OFFSET]	;@034D1
ifndef	IDE
	adc	dx, 0	;@034D5
endif
	add	ax, 2	;@034D8
ifndef	IDE
	adc	dx, 0	;@034DB
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@034DE
	je	@@23	;@034E3
	add	ax, 2	;@034E5
	adc	dx, 0	;@034E8
endif
@@23:	mov	word ptr ds:[FIXUP_LOCATION], ax	;@034EB
ifndef	IDE
	mov	word ptr ds:[FIXUP_LOCATION+2], dx	;@034EE
	pop	dx	;@034F2
endif
	pop	ax	;@034F3
	jmp	@@36	;@034F4
@@24:	mov	di, word ptr es:[bx+SG_LEADER]	;@034F7
	jmp	@@21	;@034FB
@@25:	jmp	UNDEFINED_SYMBOL	;@034FD
@@26:	sub	bx, 4000h	;@03500
@@27:	dec	bx	;@03504
	shl	bx, 1	;@03505
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@03507
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@0350B
	mov	bx, word ptr es:[bx]	;@0350F
	mov	word ptr ds:[FIXUP_TARGET_SYMBOL], bx	;@03512
	push	bx	;@03516
	and	bx, 3	;@03517
	shl	bx, 1	;@0351A
	shl	bx, 1	;@0351C
	shl	bx, 1	;@0351E
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@03520
	pop	bx	;@03524
	push	word ptr es:[bx+SY_NAME]	;@03525
	pop	word ptr ds:[FIXUP_TARGET_NAME]	;@03529
	test	byte ptr es:[bx+SY_FLAGS], SYF_EXTERNAL	;@0352D
	jne	@@25	;@03532
ifndef	TC101
	cmp	word ptr es:[bx], -1	;@03534
	je	@@25	;@03538
endif
	add	cx, word ptr es:[bx+SY_OFFSET]	;@0353A
ifndef	IDE
	mov	di, word ptr es:[bx+SY_OFFSET+2]	;@0353E
	adc	word ptr ds:[FIXUP_TARGET_HIGH], di	;@03542
endif
	test	dh, 40h	;@03546
	je	@@28	;@03549
	mov	di, word ptr es:[bx+SY_STUB_OFFSET]	;@0354B
	cmp	di, -1	;@0354F
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], di	;@03552
ifdef	TC101
	je	@@63	;~02C13
else
	je	@@30	;@03556
endif
	jmp	short @@31	;@03558
@@28:	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@0355A
	push	ax	;@03560
	mov	ax, 3FFh	;@03561
	and	ax, dx	;@03564
ifndef	IDE
	push	dx	;@03566
	mov	dx, word ptr ds:[DATA_RECORD_OFFSET+2]	;@03567
endif
	add	ax, word ptr ds:[DATA_RECORD_OFFSET]	;@0356B
ifndef	IDE
	adc	dx, 0	;@0356F
endif
	add	ax, 2	;@03572
ifndef	IDE
	adc	dx, 0	;@03575
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@03578
	je	@@29	;@0357D
	add	ax, 2	;@0357F
	adc	dx, 0	;@03582
endif
@@29:	mov	word ptr ds:[FIXUP_LOCATION], ax	;@03585
ifndef	IDE
	mov	word ptr ds:[FIXUP_LOCATION+2], dx	;@03588
	pop	dx	;@0358C
endif
	pop	ax	;@0358D
ifndef	TC101
@@30:	test	byte ptr es:[bx+SY_FLAGS], SYF_IMPORTED	;@0358E
	jne	@@32	;@03593
endif
@@63:	test	byte ptr es:[bx+SY_FLAGS], SYF_ABSOLUTE	;@03595
ifdef	TC101
	jne	@@34	;~02C50
else
	jne	@@33	;@0359A
endif
@@31:	mov	di, word ptr es:[bx]	;@0359C
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0359F
	mov	bx, word ptr es:[di+SG_FRAME]	;@035A3
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@035A6
endif
	test	byte ptr es:[di+SD_ACBP], 0E0h	;@035AA
	je	@@35	;@035AF
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@035B1
endif
	mov	di, word ptr es:[di+SG_LEADER]	;@035B5
	jmp	short @@36	;@035B9
ifndef	TC101
@@32:	mov	cx, word ptr es:[bx+SY_MODULE]	;@035BB
	mov	bx, 0FFFDh	;@035BF
	jmp	DECODE_DONE	;@035C2
@@33:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@035C5
	je	@@34	;@035CA
	call	FIND_FP_FIXUP_NAME	;@035CC
endif
@@34:	mov	bx, word ptr es:[bx]	;@035CF
@@35:	or	byte ptr ds:[FIXUP_FLAGS], 1	;@035D2
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@035D7
	mov	di, bx	;@035DD
@@36:	mov	bx, bp	;@035DF
	cmp	al, 20h	;@035E1
	jbe	@@37	;@035E3
	jmp	@@50	;@035E5
@@37:	jne	@@38	;@035E8
	jmp	@@52	;@035EA
@@38:	or	al, al	;@035ED
	jne	@@44	;@035EF
	cmp	bx, 4000h	;@035F1
	jle	@@39	;@035F5
	jmp	@@51	;@035F7
@@39:	cmp	bx, word ptr ds:[MODULE_SEGMENT_COUNT]	;@035FA
	ja	@@42	;@035FE
	dec	bx	;@03600
	xchg	ax, bx	;@03601
	mov	ah, size SEGMENT_ENTRY	;@03602
	mul	ah	;@03604
	xchg	ax, bx	;@03606
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@03607
@@40:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0360B
	test	byte ptr es:[bx+SD_ACBP], 0E0h	;@0360F
ifdef	TC101
	je	@@64	;~02CAD
else
	je	@@43	;@03614
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03616
endif
	mov	bx, word ptr es:[bx+SG_LEADER]	;@0361A
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0361E
	jne	@@41	;@03623
	jmp	@@59	;@03625
endif
@@41:	or	byte ptr ds:[FIXUP_FLAGS], 4	;@03628
	mov	ax, word ptr es:[bx+SG_OFFSET]	;@0362D
	and	al, 0F0h	;@03631
	sub	cx, ax	;@03633
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]	;@03635
	mov	ah, 0	;@03639
	sbb	word ptr ds:[FIXUP_TARGET_HIGH], ax	;@0363B
	or	byte ptr ds:[FIXUP_FLAGS], 10h	;@0363F
	jmp	@@59	;@03644
@@42:	jmp	FIXUP_OVERFLOW	;@03647
ifndef	TC101
@@43:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0364A
endif
@@64:	mov	bx, word ptr es:[bx+SG_FRAME]	;@0364E
	jmp	@@53	;@03651
@@44:	dec	bx	;@03654
ifdef	TL3
	jl	@@49	;~02CDD
else
	jge	@@45	;@03655
	jmp	@@49	;@03657
endif
@@45:	shl	bx, 1	;@0365A
	shl	bx, 1	;@0365C
	add	bx, word ptr ds:[MODULE_GROUP_BASE]	;@0365E
	LOADTAB	es, <MODULE_GROUPS_SEG>	;@03662
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@03666
	je	@@48	;@0366B
endif
	push	di	;@0366D
	mov	di, word ptr es:[bx]	;@0366E
	mov	bx, word ptr es:[bx+GD_FIRST_SEGMENT]	;@03671
	push	di	;@03675
	and	di, 3	;@03676
	shl	di, 1	;@03679
	shl	di, 1	;@0367B
	shl	di, 1	;@0367D
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>	;@0367F
	pop	di	;@03683
	mov	di, word ptr es:[di]	;@03684
	mov	word ptr ds:[FRAME_GROUP_ENTRY], di	;@03687
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0368B
	mov	di, word ptr es:[bx+SG_FRAME]	;@0368F
	cmp	di, word ptr ds:[FRAME_GROUP_ENTRY]	;@03692
	jne	@@46	;@03696
	mov	bx, di	;@03698
	pop	di	;@0369A
	jmp	@@58	;@0369B
@@46:	pop	di	;@0369E
	test	byte ptr ds:[FIXUP_FLAGS], 1	;@0369F
	je	@@47	;@036A4
	jmp	DECODE_OVERFLOW	;@036A6
@@47:	mov	bx, word ptr es:[bx+SG_FRAME]	;@036A9
	LOADTAB	es, <GROUP_TABLE_SEG>	;@036AC
	mov	bx, word ptr es:[bx+GE_FIRST_SEGMENT]	;@036B0
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@036B4
	mov	di, word ptr es:[di+SG_LEADER]	;@036B8
	or	byte ptr ds:[FIXUP_FLAGS], 4	;@036BC
	jmp	@@59	;@036C1
ifndef	TC101
@@48:	mov	bx, word ptr es:[bx]	;@036C4
	push	bx	;@036C7
	and	bx, 3	;@036C8
	shl	bx, 1	;@036CB
	shl	bx, 1	;@036CD
	shl	bx, 1	;@036CF
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@036D1
	pop	bx	;@036D5
	mov	bx, word ptr es:[bx]	;@036D6
	or	byte ptr ds:[FIXUP_FLAGS], 10h	;@036D9
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@036DE
	jmp	@@58	;@036E2
endif
@@49:	inc	bx	;@036E5
	jmp	@@45	;@036E6
@@50:	cmp	al, 40h	;@036E9
	je	@@56	;@036EB
	jb	@@53	;@036ED
	jmp	short @@55	;@036EF
@@51:	sub	bx, 4000h	;@036F1
@@52:	dec	bx	;@036F5
	shl	bx, 1	;@036F6
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@036F8
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@036FC
	mov	bx, word ptr es:[bx]	;@03700
	mov	word ptr ds:[FIXUP_TARGET_SYMBOL], bx	;@03703
	push	bx	;@03707
	and	bx, 3	;@03708
	shl	bx, 1	;@0370B
	shl	bx, 1	;@0370D
	shl	bx, 1	;@0370F
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@03711
	pop	bx	;@03715
	push	word ptr es:[bx+SY_NAME]	;@03716
	pop	word ptr ds:[FIXUP_TARGET_NAME]	;@0371A
	test	byte ptr es:[bx+SY_FLAGS], SYF_EXTERNAL	;@0371E
	jne	@@54	;@03723
	test	byte ptr es:[bx+SY_FLAGS], SYF_ABSOLUTE	;@03725
	mov	bx, word ptr es:[bx]	;@0372A
	jne	@@53	;@0372D
	jmp	short @@57	;@0372F
@@53:	or	byte ptr ds:[FIXUP_FLAGS], 2	;@03731
	jmp	short @@59	;@03736
@@54:	jmp	UNDEFINED_SYMBOL	;@03738
@@55:	mov	bx, di	;@0373B
	mov	al, byte ptr ds:[FIXUP_FLAGS]	;@0373D
	test	al, 1	;@03740
	jne	@@53	;@03742
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@03744
	je	@@59	;@03749
endif
	test	al, 4	;@0374B
	je	@@59	;@0374D
	jmp	@@40	;@0374F
@@56:	test	byte ptr ds:[FIXUP_FLAGS], 1	;@03752
	jne	@@55	;@03757
	mov	bx, word ptr ds:[RECORD_DATA_SEGMENT]	;@03759
@@57:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0375D
	test	byte ptr es:[bx+SD_ACBP], 0E0h	;@03761
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03766
endif
	mov	bx, word ptr es:[bx+SG_FRAME]	;@0376A
	je	@@53	;@0376D
@@58:	mov	di, word ptr es:[di+SG_FRAME]	;@0376F
	LOADTAB	es, <GROUP_TABLE_SEG>	;@03772
ifdef	TC100
	test	byte ptr ds:[FIXUP_FLAGS], 1
	je	@@65
	jmp	DECODE_OVERFLOW
@@65:	mov	bx, word ptr es:[bx+GE_FIRST_SEGMENT]
else
	mov	bx, word ptr es:[bx+GE_FIRST_SEGMENT]	;@03776
	test	byte ptr ds:[FIXUP_FLAGS], 1	;@0377A
	jne	@@59	;@0377F
endif
	mov	di, word ptr es:[di+GE_FIRST_SEGMENT]	;@03781
@@59:	mov	al, byte ptr ds:[FIXUP_FLAGS]	;@03785
	test	al, 3	;@03788
	je	@@60	;@0378A
	jmp	DECODE_NO_FRAME	;@0378C
@@60:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0378F
	cmp	bx, di	;@03793
ifdef	TC101
	je	DECODE_IN_FRAME	;~02DE9
else
	je	@@61	;@03795
	jmp	DECODE_OTHER_FRAME	;@03797
@@61:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0379A
	je	DECODE_IN_FRAME	;@0379F
	sub	cx, word ptr ds:[FIXUP_LOCATION]	;@037A1
endif
ifndef	IDE
ifndef	TC101
	push	dx	;@037A5
	mov	dx, word ptr ds:[FIXUP_TARGET_HIGH]	;@037A6
	sbb	dx, word ptr ds:[FIXUP_LOCATION+2]	;@037AA
	mov	word ptr ds:[FIXUP_TARGET_HIGH], dx	;@037AE
	pop	dx	;@037B2
endif
endif
ifndef	TC101
	mov	al, 1Ch	;@037B3
	and	al, dh	;@037B5
	cmp	al, 0Ch	;@037B7
	je	@@62	;@037B9
	jmp	DECODE_DONE	;@037BB
@@62:	call	CHECK_FAR_CALL	;@037BE
endif
ifdef	TLINKX
	jmp	DECODE_DONE	;=03791
else
ifdef	TC101
	jmp	DECODE_OTHER_FRAME	;~02DEB
else
	JMPS	DECODE_DONE	;@037C1
endif
endif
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
DECODE_IN_FRAME:	sub	cx, word ptr ds:[FIXUP_LOCATION]	;@037C4
ifdef	IDE
	cmp	word ptr ds:[FIXUP_LOCATION], 0	;+28B4
else
	push	dx	;@037C8
	mov	dx, word ptr ds:[FIXUP_TARGET_HIGH]	;@037C9
	sbb	dx, word ptr ds:[FIXUP_LOCATION+2]	;@037CD
	mov	word ptr ds:[FIXUP_TARGET_HIGH], dx	;@037D1
	pop	dx	;@037D5
	push	dx	;@037D6
	mov	dx, word ptr ds:[FIXUP_LOCATION]	;@037D7
	or	dx, word ptr ds:[FIXUP_LOCATION+2]	;@037DB
	pop	dx	;@037DF
endif
ifdef	IDE
	je	@@2	;+28B9
else
	je	@@1	;@037E0
endif
	push	di	;@037E2
	push	bx	;@037E3
	mov	di, word ptr es:[bx+SG_FRAME]	;@037E4
	mov	bx, word ptr ds:[RECORD_DATA_SEGMENT]	;@037E7
	mov	bx, word ptr es:[bx+SG_FRAME]	;@037EB
	LOADTAB	es, <GROUP_TABLE_SEG>	;@037EE
	mov	bx, word ptr es:[bx+GE_PARAGRAPH]	;@037F2
	mov	di, word ptr es:[di+GE_PARAGRAPH]	;@037F6
	sub	bx, di	;@037FA
	cmp	bx, 1000h	;@037FC
	pop	bx	;@03800
	pop	di	;@03801
ifdef	TC101
	pushf	;~02E2E
	LOADTAB	es, SEGDEF_TABLE_SEG	;~02E2F
	popf	;~02E33
	jae	DECODE_OVERFLOW	;~02E34
endif
ifdef	IDE4
	jb	@@2	;+28E1
else
ifndef	TC101
	jb	@@1	;@03802
endif
endif
ifndef	TC101
	jmp	DECODE_OVERFLOW	;@03804
endif
@@1:
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03807
ifdef	TC101
	je	@@5	;~02E3B
else
	je	@@2	;@0380C
endif
	mov	word ptr ds:[FIXUP_DEFAULT_OFFSET], 0FFFFh	;@0380E
endif
ifndef	TC101
@@2:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@03814
endif
ifdef	IDE3
@@2:
endif
@@5:	mov	di, word ptr es:[bx+SD_CLASS]	;@03818
	cmp	di, word ptr ds:[OVYDATA_NAME]	;@0381C
	je	@@3	;@03820
	cmp	word ptr ds:[FIXUP_DEFAULT_OFFSET], -1	;@03822
	je	DECODE_DONE	;@03827
	mov	di, word ptr es:[bx+SD_CLASS]	;@03829
	cmp	di, word ptr ds:[OVERLAY_CLASS_NAME]	;@0382D
	je	@@3	;@03831
	cmp	di, word ptr ds:[OVYDATA_NAME]	;@03833
	jne	DECODE_DONE	;@03837
@@3:	test	al, 4	;@03839
	je	@@4	;@0383B
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0383D
endif
	test	word ptr es:[bx+SG_OFFSET], 0FFF0h	;@03841
	je	@@4	;@03847
	call	ADD_FRAME_BASE	;@03849
@@4:	call	FIXUP_BY_LOCATION	;@0384C
; DECODE_DONE: DI = the fixup's offset in the record buffer, carry clear.
DECODE_DONE:	mov	di, 3FFh	;@0384F
	and	di, dx	;@03852
	clc	;@03854
	ret	;@03855
; ADD_FRAME_BASE: (DECODE_IN_FRAME, overlay segment BX) segment BX starts past the first
; paragraph of its frame: when the frame (SG_FRAME) is not a data frame (GE_KIND 1 or more),
; add the paragraph part of the segment's offset (SG_OFFSET & FFF0h, SG_OFFSET_HI into
; FIXUP_TARGET_HIGH) to CX, clear FIXUP_FLAGS bit 2 and continue with the frame's first segment
; in BX; in a data frame (GE_KIND 0) drop the return address and report a fixup overflow
; (DECODE_OVERFLOW).
ifdef	TC101
ADD_FRAME_BASE:
else
ADD_FRAME_BASE:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03856
endif
	mov	di, word ptr es:[bx+SG_FRAME]	;@0385A
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0385D
	cmp	byte ptr es:[di+GE_KIND], 1	;@03861
	jb	@@1	;@03866
	and	byte ptr ds:[FIXUP_FLAGS], 0FBh	;@03868
	mov	di, word ptr es:[di+GE_FIRST_SEGMENT]	;@0386D
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03871
	mov	ax, word ptr es:[bx+SG_OFFSET]	;@03875
	and	al, 0F0h	;@03879
	add	cx, ax	;@0387B
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]	;@0387D
	mov	ah, 0	;@03881
	adc	word ptr ds:[FIXUP_TARGET_HIGH], ax	;@03883
	mov	bx, di	;@03887
	ret	;@03889
@@1:	pop	di	;@0388A
; DECODE_OVERFLOW: the fixup does not fit (FIXUP_OVERFLOW).
DECODE_OVERFLOW:	jmp	FIXUP_OVERFLOW	;@0388B
; DECODE_NO_FRAME: the target or the frame is absolute (FIXUP_FLAGS bit 0 target, bit 1
; frame): an absolute frame with a relocatable target is a fixup overflow (DECODE_OVERFLOW);
; otherwise the value in CX stands (DECODE_DONE). Clears BP.
DECODE_NO_FRAME:	sub	bp, bp	;@0388E
	and	al, 3	;@03890
ifdef	TC100	; here only two absolute ones pass: an absolute target alone overflows, too
	cmp	al, 3
	jne	DECODE_OVERFLOW
else
	cmp	al, 2	;@03892
	je	DECODE_OVERFLOW	;@03894
	jmp	DECODE_DONE	;@03896
endif
; DECODE_SAME_FRAME: target and frame are one segment: subtract the location (nothing refers
; to this entry).
DECODE_SAME_FRAME:	cmp	bx, di	;@03898
	jne	DECODE_OTHER_FRAME	;@0389A
	sub	cx, word ptr ds:[FIXUP_LOCATION]	;@0389C
ifndef	IDE
	push	dx	;@038A0
	mov	dx, word ptr ds:[FIXUP_TARGET_HIGH]	;@038A1
	sbb	dx, word ptr ds:[FIXUP_LOCATION+2]	;@038A5
	mov	word ptr ds:[FIXUP_TARGET_HIGH], dx	;@038A9
	pop	dx	;@038AD
endif
	jmp	DECODE_DONE	;@038AE
; DECODE_OTHER_FRAME: the target segment DI is not the frame segment BX: a fixup overflow for NE
; output or when the target is an overlay segment (SG_STUB_SEGMENT not FFFFh); in the same frame
; allowed when the target starts at or above the frame segment; in another frame the paragraph
; distance is added to CX, allowed when the frame starts at or below the target within 64K
; (ES is left at GROUP_TABLE_SEG). Allowed fixups go on at DECODE_IN_FRAME.
ifdef	TC101
DECODE_OTHER_FRAME:
else
DECODE_OTHER_FRAME:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@038B0
	jne	DECODE_OVERFLOW	;@038B5
endif
	cmp	word ptr es:[di+SG_STUB_SEGMENT], -1	;@038B7
	jne	DECODE_OVERFLOW	;@038BC
	mov	ax, word ptr es:[bx+SG_FRAME]	;@038BE
	cmp	ax, word ptr es:[di+SG_FRAME]	;@038C1
	jne	@@2	;@038C4
	mov	ax, word ptr es:[di+SG_OFFSET]	;@038C6
	sub	ax, word ptr es:[bx+SG_OFFSET]	;@038CA
	mov	al, byte ptr es:[di+SG_OFFSET_HI]	;@038CE
	sbb	al, byte ptr es:[bx+SG_OFFSET_HI]	;@038D2
	jb	@@1	;@038D6
	jmp	DECODE_IN_FRAME	;@038D8
@@1:	add	cx, word ptr es:[bx+SG_OFFSET]	;@038DB
	sub	cx, word ptr es:[di+SG_OFFSET]	;@038DF
	adc	cl, byte ptr es:[bx+SG_OFFSET_HI]	;@038E3
	sbb	cl, byte ptr es:[di+SG_OFFSET_HI]	;@038E7
	jmp	DECODE_OVERFLOW	;@038EB
@@2:	push	bx	;@038ED
	push	di	;@038EE
	mov	di, word ptr es:[di+SG_FRAME]	;@038EF
	mov	bx, word ptr es:[bx+SG_FRAME]	;@038F2
	LOADTAB	es, <GROUP_TABLE_SEG>	;@038F5
	mov	ax, word ptr es:[di+GE_PARAGRAPH]	;@038F9
	sub	ax, word ptr es:[bx+GE_PARAGRAPH]	;@038FD
	pop	di	;@03901
	pop	bx	;@03902
ifdef	TC101
	LOADTAB	es, SEGDEF_TABLE_SEG	;~02F24
endif
	test	ah, 0F0h	;@03903
	jne	DECODE_OVERFLOW	;@03906
	shl	ax, 1	;@03908
	shl	ax, 1	;@0390A
	shl	ax, 1	;@0390C
	shl	ax, 1	;@0390E
	add	cx, ax	;@03910
	jb	@@3	;@03912
	jmp	DECODE_IN_FRAME	;@03914
@@3:	jmp	DECODE_OVERFLOW	;@03917
; FIXUP_OVERFLOW: report a fixup whose value does not fit ("Fixup overflow at ...").
ifdef	TC101
FIXUP_OVERFLOW:
else
FIXUP_OVERFLOW:	push	dx	;@0391A
endif
	push	si	;@0391B
ifdef	TC101
	push	cx	;~02F40
endif
	push	di	;@0391C
ifdef	IDE3
	call	BEGIN_ERROR
	call	PUT_INLINE
	db	26, 'Fixup overflow in segment '
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]
	LOADTAB	es, SEGDEF_TABLE_SEG
	mov	si, word ptr es:[si+SD_NAME]
	push	di
	push	si
	mov	di, MESSAGE_NAME_1
	call	TAKE_NAME
	pop	si
	pop	di
	call	WRITE_ENTRYS_NAME
	call	PUT_INLINE
	db	11, ', target = '
	mov	si, word ptr ds:[FIXUP_TARGET_NAME]
	inc	si
	je	@@8
	dec	si
	add	sp, 4
	push	di
	push	si
	mov	di, MESSAGE_NAME_2
	call	TAKE_NAME
	pop	si
	pop	di
	call	PUT_SYMBOL_NAME
	jmp	short @@9
@@8:	pop	si
	LOADTAB	es, SEGDEF_TABLE_SEG
	mov	si, word ptr es:[si+SD_NAME]
	call	WRITE_ENTRYS_NAME
	call	PUT_INLINE
	db	1, 3Ah
	pop	ax
	add	ax, word ptr ds:[FIXUP_LOCATION]
	call	WRITE_HEXWORD
@@9:	push	di
	push	ds
	mov	ax, MESSAGE_NAME_2
	push	ax
	push	ds
	mov	ax, MESSAGE_NAME_1
	push	ax
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	mov	cx, 8
	mov	ax, M_FIXUP_OVERFLOW
	call	DISPLAY_MESSAGE
	pop	di
	jmp	END_FIXUP_MESSAGE
else
ifdef	TL3
	call	BEGIN_ERROR	;~02F42
	call	PUT_INLINE	;~02F45
	db	25, 'Fixup overflow in module '	;~02F48
	call	WRITE_NAME_OF_MODULE	;~02F62
	call	PUT_INLINE	;~02F65
	db	4, ' at '	;~02F68
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]	;~02F6D
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;~02F71
	mov	si, word ptr es:[si+SD_NAME]	;~02F75
	call	WRITE_ENTRYS_NAME	;~02F79
	mov	al, 3Ah	;~02F7C
	call	EMIT_CHAR	;~02F7E
	mov	ax, word ptr ds:[FIXUP_LOCAT_WORD]	;~02F81
	and	ax, 3FFh	;~02F84
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;~02F87
	je	@@7	;~02F8C
	add	word ptr ds:[DATA_RECORD_OFFSET], ax	;~02F8E
	mov	ax, word ptr ds:[DATA_RECORD_OFFSET+2]	;~02F92
	adc	ax, 0	;~02F95
	call	WRITE_HEXWORD	;~02F98
	xor	ax, ax	;~02F9B
else
	push	cx	;@0391D
	xor	dx, dx	;@0391E
	mov	ax, word ptr ds:[FIXUP_LOCAT_WORD]	;@03920
	and	ax, 3FFh	;@03923
endif
@@7:	add	ax, word ptr ds:[DATA_RECORD_OFFSET]	;@03926
ifndef	TC101
	adc	dx, word ptr ds:[DATA_RECORD_OFFSET+2]	;@0392A
endif
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@0392E
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03932
	sub	ax, word ptr es:[si+SG_OFFSET]	;@03936
ifdef	TC101
	sbb	al, byte ptr es:[si+SG_OFFSET_HI]	;~02FAD
else
	sbb	dl, byte ptr es:[si+SG_OFFSET_HI]	;@0393A
	push	ax	;@0393E
endif
ifndef	IDE
ifndef	TC101
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@0393F
	je	@@1	;@03944
	push	dx	;@03946
endif
endif
ifdef	TC101
	call	WRITE_HEXWORD	;~02FB1
else
@@1:	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@03947
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0394B
	mov	si, word ptr es:[si]	;@0394F
	mov	di, MESSAGE_NAME_3	;@03952
	call	TAKE_NAME	;@03955
	mov	ax, MESSAGE_NAME_3	;@03958
	push	ds	;@0395B
	push	ax	;@0395C
	mov	ax, offset FORMAT_16	;@0395D
endif
ifndef	IDE
ifndef	TC101
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03960
	je	@@2	;@03965
	mov	ax, offset FORMAT_32	;@03967
endif
endif
ifdef	TC101
	call	PUT_INLINE	;~02FB4
	db	11, ', target = '	;~02FB7
else
@@2:	push	cs	;@0396A
	push	ax	;@0396B
	mov	ax, MESSAGE_NAME_1	;@0396C
	push	ds	;@0396F
	push	ax	;@03970
	push	cs	;@03971
	call	FORMAT_TEXT	;@03972
endif
	mov	si, word ptr ds:[FIXUP_TARGET_NAME]	;@03975
	inc	si	;@03979
ifdef	TC101
	je	@@8	;~02FC8
else
	je	@@3	;@0397A
endif
	dec	si	;@0397C
ifdef	TC101
	add	sp, 4	;~02FCB
	call	PUT_SYMBOL_NAME	;~02FCE
	jmp	END_FIXUP_MESSAGE	;~02FD1
@@8:	pop	si	;~02FD4
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;~02FD5
	mov	si, word ptr es:[si+SD_NAME]	;~02FD9
	call	WRITE_ENTRYS_NAME	;~02FDD
	call	PUT_INLINE	;~02FE0
	db	1, 3Ah	;~02FE3
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;~02FE5
	je	@@9	;~02FEA
else
	mov	di, MESSAGE_NAME_2	;@0397D
	call	TAKE_NAME	;@03980
	add	sp, 4	;@03983
	jmp	short @@6	;@03986
endif
@@3:	pop	ax	;@03988
ifdef	TL3
	push	dx	;~02FED
endif
	mov	dx, word ptr ds:[FIXUP_TARGET_HIGH]	;@03989
	add	ax, word ptr ds:[FIXUP_LOCATION]	;@0398D
ifndef	IDE
	adc	dx, word ptr ds:[FIXUP_LOCATION+2]	;@03991
endif
ifndef	TC101
	pop	si	;@03995
endif
	push	ax	;@03996
ifdef	TL3
	mov	ax, dx	;~02FFB
	call	WRITE_HEXWORD	;~02FFD
	mov	al, 3Ah	;~03000
	call	EMIT_CHAR	;~03002
	pop	ax	;~03005
endif
ifndef	IDE
ifndef	TC101
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03997
	je	@@4	;@0399C
	push	dx	;@0399E
endif
endif
ifndef	TC101
@@4:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0399F
	mov	si, word ptr es:[si]	;@039A3
	mov	di, MESSAGE_NAME_3	;@039A6
	call	TAKE_NAME	;@039A9
	mov	ax, MESSAGE_NAME_3	;@039AC
	push	ds	;@039AF
	push	ax	;@039B0
	mov	ax, offset FORMAT_16	;@039B1
endif
ifndef	IDE
ifndef	TC101
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@039B4
	je	@@5	;@039B9
	mov	ax, offset FORMAT_32	;@039BB
endif
endif
ifdef	TC101
	call	WRITE_HEXWORD	;~03006
else
@@5:	push	cs	;@039BE
	push	ax	;@039BF
	push	ds	;@039C0
	mov	ax, MESSAGE_NAME_2	;@039C1
	push	ax	;@039C4
	push	cs	;@039C5
	call	FORMAT_TEXT	;@039C6
@@6:	mov	ax, MESSAGE_NAME_2	;@039C9
	push	ds	;@039CC
	push	ax	;@039CD
	mov	ax, MESSAGE_NAME_1	;@039CE
	push	ds	;@039D1
	push	ax	;@039D2
	mov	ax, 8	;@039D3
	push	ax	;@039D6
	mov	ax, M_FIXUP_OVERFLOW	;@039D7
	push	ax	;@039DA
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@039DB
	call	ERROR	;@039E1
	pop	si	;@039E4
endif
	pop	dx	;@039E5
ifdef	TC101
	jmp	short @@10	;~0300A
@@9:	pop	ax	;~0300C
	add	ax, word ptr ds:[FIXUP_LOCATION]	;~0300D
	call	WRITE_HEXWORD	;~03011
@@10:	jmp	short END_FIXUP_MESSAGE	;~03014
else
	jmp	short RETURN_CARRY	;@039E6
endif
endif
; UNDEFINED_SYMBOL: (DECODE_FIXUP) the fixup's target or frame external ES:BX is not defined:
; report "Undefined symbol" (demangled for a name starting with @) the first time only
; (SYF_UNDEF_REPORTED), and return with carry set.
UNDEFINED_SYMBOL:	test	byte ptr es:[bx+SY_FLAGS], SYF_UNDEF_REPORTED	;@039E8
ifdef	IDE3
	JFAR	jne, je, RETURN_CARRY	;@039ED
else
	jne	RETURN_CARRY	;@039ED
endif
	or	byte ptr es:[bx+SY_FLAGS], SYF_UNDEF_REPORTED	;@039EF
ifndef	TL3
	mov	bx, word ptr ds:[FIXUP_TARGET_NAME]	;@039F4
	push	bx	;@039F8
endif
	push	si	;@039F9
ifdef	IDE3
	mov	si, bx
	mov	di, MESSAGE_NAME_1
	push	ds
	push	di
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>
	pop	si
	cmp	byte ptr es:[si+NM_TEXT], 40h
	je	@@3
	call	TAKE_NAME
	jmp	short @@4
@@3:	call	UNMANGLE_NAME
@@4:	mov	cx, 4
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	mov	ax, M_UNDEFINED_SYMBOL
	call	DISPLAY_MESSAGE
	pop	si
	pop	bx
	push	si
endif
ifdef	TC101
	call	BEGIN_ERROR	;~03023
	call	PUT_INLINE	;~03026
	db	17, 'Undefined symbol '	;~03029
	mov	si, word ptr ds:[FIXUP_TARGET_NAME]	;~0303B
	call	PUT_SYMBOL_NAME	;~0303F
	call	PUT_INLINE	;~03042
	db	11, ' in module '	;~03045
	call	WRITE_NAME_OF_MODULE	;~03051
; END_FIXUP_MESSAGE: the end of the messages about fixups.
END_FIXUP_MESSAGE:	call	CLOSE_LINE	;~03054
else
	mov	si, bx	;@039FA
	mov	di, MESSAGE_NAME_1	;@039FC
	push	ds	;@039FF
	push	di	;@03A00
	push	si	;@03A01
	and	si, 3	;@03A02
	shl	si, 1	;@03A05
	shl	si, 1	;@03A07
	shl	si, 1	;@03A09
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@03A0B
	pop	si	;@03A0F
	cmp	byte ptr es:[si+NM_TEXT], 40h	;@03A10
	je	@@1	;@03A15
	call	TAKE_NAME	;@03A17
	jmp	short @@2	;@03A1A
@@1:	call	UNMANGLE_NAME	;@03A1C
@@2:	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@03A1F
	mov	cx, 4	;@03A25
	push	cx	;@03A28
	mov	ax, M_UNDEFINED_SYMBOL	;@03A29
	push	ax	;@03A2C
	call	ERROR	;@03A2D
endif
	pop	si	;@03A30
ifndef	TC101
	pop	bx	;@03A31
endif
; RETURN_CARRY: return with carry set: the error exit of FIXUP_OVERFLOW and UNDEFINED_SYMBOL
; (FIXUPP2 then skips the fixup; MODEND2 does not test it).
RETURN_CARRY:	stc	;@03A32
	ret	;@03A33
; COMPARE_CORRELATIONS: the sort comparison of the line correlations: the words at ES:SI and ES:DI
; (the buffer at CORRELATION_PTR), equal keys ordered by address.
COMPARE_CORRELATIONS:	push	ax	;@03A34
	push	es	;@03A35
	mov	es, word ptr ds:[CORRELATION_PTR+2]	;@03A36
	mov	ax, word ptr es:[si]	;@03A3A
	cmp	ax, word ptr es:[di]	;@03A3D
	jne	@@1	;@03A40
	cmp	si, di	;@03A42
@@1:	pop	es	;@03A44
	pop	ax	;@03A45
	ret	;@03A46
; FINISH_MODULE_DEBUG: (MODEND_DEBUG, when DEBUG_INFO_WANTED) finish the module's debug
; information: flush the kept local symbols (WRITE_LOCAL_SYMBOLS); fill the module record
; (DEBUG_MODULE_REC) with its first symbol and symbol count (from MODULE_FIRST_SYMBOL) and its correlation
; count, and write it; with class data write the 8-byte record DEBUG_MODEXT_RECORD (overload and class
; counts) and move MODULE_CLASS_BASE on; move MODULE_TYPE_BASE and DEBUG_TYPES_POS past the
; module's types; sort the line correlations by debug segment (COMPARE_CORRELATIONS), set each
; segment's DSG_CORREL_INDEX and DSG_CORREL_COUNT and write them; sort the COMENT EEh coverage
; records by segment (COMPARE_COVERAGE_RECORDS) and write their offsets (COVERAGE_OFFSETS_POS), with each
; segment's first offset number in the coverage segment table (COVERAGE_SEGMENTS_POS).
ifdef	TC101
FINISH_MODULE_DEBUG:
else
FINISH_MODULE_DEBUG:	push	bp	;@03A47
endif
	call	WRITE_LOCAL_SYMBOLS	;@03A48
	mov	bx, DEBUG_MOD_SYMBOL_INDEX-4	;@03A4B
	mov	di, DEBUG_NAMES_POOL_SIZE-4	;@03A4E
	mov	cx, word ptr ds:[MODULE_FIRST_SYMBOL]	;@03A51
	mov	ax, word ptr [di+DH_SYMBOLS_COUNT]	;@03A55
	inc	ax	;@03A58
	jcxz	@@1	;@03A59
	sub	ax, cx	;@03A5B
	xchg	ax, cx	;@03A5D
	jmp	short @@2	;@03A5E
@@1:	xor	cx, cx	;@03A60
@@2:	mov	word ptr [bx+DM_SYMBOL_INDEX], ax	;@03A62
	mov	word ptr [bx+DM_SYMBOL_COUNT], cx	;@03A65
	mov	ax, word ptr ds:[DEBUG_MOD_SYMBOL_COUNT]	;@03A68
	and	ax, ax	;@03A6B
	jne	@@3	;@03A6D
	mov	word ptr ds:[DEBUG_MOD_SYMBOL_INDEX], ax	;@03A6F
@@3:	mov	si, word ptr ds:[CORRELATION_COUNT]	;@03A72
	mov	word ptr ds:[DEBUG_MOD_CORR_COUNT], si	;@03A76
	mov	si, DEBUG_MOD_SYMBOL_INDEX-4	;@03A7A
	mov	cx, 10h	;@03A7D
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@03A80
	mov	bx, DEBUG_SYMBOL_NEXT_POS+4	;@03A83
	call	WRITE_AT	;@03A86
	cmp	word ptr ds:[DEBUG_MODEXT_COUNT], 0	;@03A89
	je	@@4	;@03A8E
	mov	si, DEBUG_MODEXT_RECORD	;@03A90
	mov	ax, word ptr ds:[MODULE_OVERLOAD_COUNT]	;@03A93
	mov	word ptr [si+DMX_OVERLOAD_COUNT], ax	;@03A96
	mov	ax, word ptr ds:[MODULE_CLASS_COUNT]	;@03A99
	mov	word ptr [si+DMX_CLASS_COUNT], ax	;@03A9C
	add	word ptr ds:[MODULE_CLASS_BASE], ax	;@03A9F
	mov	cx, 8	;@03AA3
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@03AA6
	mov	bx, DEBUG_SCOPE_CLASSES_POS+4	;@03AA9
	call	WRITE_AT	;@03AAC
@@4:	mov	ax, word ptr ds:[DEBUG_TYPES_COUNT]	;@03AAF
	sub	ax, 17h	;@03AB2
	mov	bx, word ptr ds:[MODULE_TYPE_BASE]	;@03AB5
	mov	word ptr ds:[MODULE_TYPE_BASE], ax	;@03AB9
	sub	ax, bx	;@03ABC
	xor	dx, dx	;@03ABE
	shl	ax, 1	;@03AC0
	rcl	dx, 1	;@03AC2
	shl	ax, 1	;@03AC4
	rcl	dx, 1	;@03AC6
	shl	ax, 1	;@03AC8
	rcl	dx, 1	;@03ACA
	add	word ptr ds:[DEBUG_TYPES_POS], ax	;@03ACC
	adc	word ptr ds:[DEBUG_TYPES_POS_HIGH], dx	;@03AD0
	cmp	word ptr ds:[MODULE_DEBUG_SEGMENTS], 0	;@03AD4
	jne	@@5	;@03AD9
ifdef	TC101
	jmp	@@19	;~03100
else
	jmp	@@12	;@03ADB
endif
@@5:	cmp	word ptr ds:[CORRELATION_COUNT], 0	;@03ADE
	jne	@@6	;@03AE3
ifdef	TC101
	jmp	@@19	;~0310A
else
	jmp	@@12	;@03AE5
endif
@@6:	mov	cx, word ptr ds:[CORRELATION_COUNT]	;@03AE8
	cmp	cx, 1	;@03AEC
	jbe	@@7	;@03AEF
	shl	cx, 1	;@03AF1
	mov	bp, offset COMPARE_CORRELATIONS	;@03AF3
	mov	es, word ptr ds:[CORRELATION_INDEX_PTR+2]	;@03AF6
	call	SORT	;@03AFA
@@7:	mov	ax, word ptr ds:[DEBUG_CORRELATIONS_COUNT]	;@03AFD
	inc	ax	;@03B00
	mov	cx, word ptr ds:[CORRELATION_COUNT]	;@03B01
	add	word ptr ds:[DEBUG_CORRELATIONS_COUNT], cx	;@03B05
	xor	si, si	;@03B09
@@8:	mov	es, word ptr ds:[CORRELATION_INDEX_PTR+2]	;@03B0B
	mov	di, word ptr es:[si]	;@03B0F
	mov	es, word ptr ds:[CORRELATION_PTR+2]	;@03B12
	mov	bx, word ptr es:[di]	;@03B16
	mov	bp, bx	;@03B19
	dec	bx	;@03B1B
	shl	bx, 1	;@03B1C
	shl	bx, 1	;@03B1E
	shl	bx, 1	;@03B20
	shl	bx, 1	;@03B22
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@03B24
	mov	word ptr es:[bx+DSG_CORREL_INDEX], ax	;@03B28
	mov	es, word ptr ds:[CORRELATION_PTR+2]	;@03B2C
	push	ds	;@03B30
	mov	ds, word ptr ds:[CORRELATION_INDEX_PTR+2]	;@03B31
	mov	dx, 1	;@03B35
	dec	cx	;@03B38
	je	@@10	;@03B39
@@9:	inc	si	;@03B3B
	inc	si	;@03B3C
	mov	di, word ptr [si]	;@03B3D
	cmp	bp, word ptr es:[di]	;@03B3F
	jne	@@10	;@03B42
	inc	dx	;@03B44
	loop	@@9	;@03B45
@@10:	pop	ds	;@03B47
	mov	es, word ptr ds:[DEBUG_SEGMENTS_PTR+2]	;@03B48
	mov	word ptr es:[bx+DSG_CORREL_COUNT], dx	;@03B4C
	add	ax, dx	;@03B50
	inc	cx	;@03B52
	loop	@@8	;@03B53
	mov	cx, word ptr ds:[CORRELATION_COUNT]	;@03B55
	xor	bx, bx	;@03B59
@@11:	push	bx	;@03B5B
	push	cx	;@03B5C
	mov	es, word ptr ds:[CORRELATION_INDEX_PTR+2]	;@03B5D
	mov	si, word ptr es:[bx]	;@03B61
	mov	cx, 8	;@03B64
	mov	bx, DEBUG_CLASSES_POS-4	;@03B67
	mov	bp, CORRELATION_INDEX_PTR-2	;@03B6A
	call	WRITE_AT	;@03B6D
	pop	cx	;@03B70
	pop	bx	;@03B71
	add	bx, 2	;@03B72
	loop	@@11	;@03B75
ifndef	TC101
@@12:	mov	cx, word ptr ds:[MODULE_COVERAGE_COUNT]	;@03B77
	jcxz	@@13	;@03B7B
	jmp	short @@14	;@03B7D
@@13:	jmp	@@18	;@03B7F
@@14:	xor	si, si	;@03B82
	xor	di, di	;@03B84
	push	cx	;@03B86
@@15:	mov	es, word ptr ds:[COVERAGE_INDEX_PTR+2]	;@03B87
	mov	word ptr es:[di], si	;@03B8B
	mov	es, word ptr ds:[COVERAGE_BUFFER_PTR+2]	;@03B8E
	mov	dx, word ptr es:[si+CV_COUNT]	;@03B92
	shl	dx, 1	;@03B96
	add	si, 4	;@03B98
	add	si, dx	;@03B9B
	inc	di	;@03B9D
	inc	di	;@03B9E
	loop	@@15	;@03B9F
	pop	cx	;@03BA1
	push	cx	;@03BA2
	mov	bp, offset COMPARE_COVERAGE_RECORDS	;@03BA3
	shl	cx, 1	;@03BA6
	mov	es, word ptr ds:[COVERAGE_INDEX_PTR+2]	;@03BA8
	call	SORT	;@03BAC
	pop	cx	;@03BAF
	xor	di, di	;@03BB0
	mov	dx, 0FFFFh	;@03BB2
@@16:	push	cx	;@03BB5
	mov	es, word ptr ds:[COVERAGE_INDEX_PTR+2]	;@03BB6
	mov	si, word ptr es:[di]	;@03BBA
	mov	es, word ptr ds:[COVERAGE_BUFFER_PTR+2]	;@03BBD
	mov	bx, word ptr es:[si]	;@03BC1
	cmp	bx, dx	;@03BC4
	je	@@17	;@03BC6
	push	si	;@03BC8
	mov	dx, bx	;@03BC9
	push	dx	;@03BCB
	call	FIND_DEBUG_SEGMENT	;@03BCC
	xor	dx, dx	;@03BCF
	mov	ax, si	;@03BD1
	mov	bx, 10h	;@03BD3
	div	bx	;@03BD6
	shl	ax, 1	;@03BD8
	mov	bx, OVERLAY_INT_INSTRUCTION+2	;@03BDA
	mov	si, COVERAGE_OFFSET_INDEX	;@03BDD
	mov	dx, word ptr ds:[COVERAGE_SEGMENTS_POS+2]	;@03BE0
	add	ax, word ptr ds:[COVERAGE_SEGMENTS_POS]	;@03BE4
	mov	cx, 2	;@03BE8
	push	di	;@03BEB
	call	IMAGE_WRITE_FAR	;@03BEC
	pop	di	;@03BEF
	pop	dx	;@03BF0
	pop	si	;@03BF1
@@17:	push	dx	;@03BF2
	inc	si	;@03BF3
	inc	si	;@03BF4
	mov	es, word ptr ds:[COVERAGE_BUFFER_PTR+2]	;@03BF5
	mov	cx, word ptr es:[si]	;@03BF9
	add	word ptr ds:[COVERAGE_OFFSET_INDEX], cx	;@03BFC
	shl	cx, 1	;@03C00
	inc	si	;@03C02
	inc	si	;@03C03
	mov	bx, COVERAGE_INDEX_PTR-2	;@03C04
	mov	dx, word ptr ds:[COVERAGE_OFFSETS_POS+2]	;@03C07
	mov	ax, word ptr ds:[COVERAGE_OFFSETS_POS]	;@03C0B
	add	word ptr ds:[COVERAGE_OFFSETS_POS], cx	;@03C0E
	adc	word ptr ds:[COVERAGE_OFFSETS_POS+2], 0	;@03C12
	push	di	;@03C17
	call	IMAGE_WRITE_FAR	;@03C18
	pop	di	;@03C1B
	pop	dx	;@03C1C
	pop	cx	;@03C1D
	inc	di	;@03C1E
	inc	di	;@03C1F
	loop	@@16	;@03C20
	mov	word ptr ds:[COVERAGE_BUFFER_PTR], 0	;@03C22
@@18:	pop	bp	;@03C28
endif
@@19:	ret	;@03C29
; MODEND2: pass 2, MODEND (8Ah): flush the held data; take the program start address from the
; first module whose MODEND gives one (type byte C1h while EXE_INITIAL_CS is FFFFh): error if it lies
; in an overlay, set EXE_INITIAL_IP/CS and START_IP/CS (NE: segment number; else frame paragraph);
; for COM output a nonzero segment, or an IP other than 100h with a .COM name, is fatal (COM_BAD_ENTRY).
; Then BAD_ENTRY_OFFSET, MODEND_DEBUG and MODEND_NEXT_MODULE follow.
MODEND2:	inc	byte ptr ds:[MODULE_NESTING]	;@03C2A
	call	P2_FLUSH_DATA	;@03C2E
	mov	al, byte ptr [si]	;@03C31
	cmp	al, 0C1h	;@03C33
ifdef	IDE4
	jne	@@6	;+2D0E
	cmp	word ptr ds:[EXE_INITIAL_CS], 0FFFFh	;+2D10
	jne	@@6	;+2D15
else
	je	@@1	;@03C35
	jmp	MODEND_DEBUG	;@03C37
@@1:	cmp	word ptr ds:[EXE_INITIAL_CS], -1	;@03C3A
	je	@@2	;@03C3F
	jmp	MODEND_DEBUG	;@03C41
endif
@@2:	inc	si	;@03C44
	mov	dx, 0CC00h	;@03C45
	call	DECODE_FIXUP	;@03C48
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@03C4B
	push	si	;@03C4F
	mov	si, bx	;@03C50
	call	SEGMENT_CLASS_KIND	;@03C52
	pop	si	;@03C55
	cmp	al, 2	;@03C56
ifdef	TC101
	jl	@@7	;~031CB
ifdef	IDE3
	xor	cx, cx
	mov	ax, M_ENTRY_IN_OVERLAY
	call	DISPLAY_MESSAGE
endif
	push	si	;~031CD
	call	BEGIN_ERROR	;~031CE
	call	PUT_INLINE	;~031D1
	db	48, 'Program entry point may not reside in an overlay'	;~031D4
	call	CLOSE_LINE	;~03205
	pop	si	;~03208
else
	jl	@@3	;@03C58
	xor	cx, cx	;@03C5A
	push	cx	;@03C5C
	mov	ax, M_ENTRY_IN_OVERLAY	;@03C5D
	push	ax	;@03C60
	call	ERROR	;@03C61
@@3:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03C64
endif
@@7:	mov	ax, word ptr es:[bx+SG_OFFSET]	;@03C68
	mov	bx, word ptr es:[bx+SG_FRAME]	;@03C6C
	LOADTAB	es, <GROUP_TABLE_SEG>	;@03C6F
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@03C73
	je	@@4	;@03C78
	mov	bx, word ptr es:[bx+GE_NUMBER]	;@03C7A
	jmp	short @@5	;@03C7E
endif
@@4:	mov	bx, word ptr es:[bx+GE_PARAGRAPH]	;@03C80
	test	byte ptr ds:[FIXUP_FLAGS], 4	;@03C84
	je	@@5	;@03C89
	push	cx	;@03C8B
	mov	cl, 4	;@03C8C
	shr	ax, cl	;@03C8E
	add	bx, ax	;@03C90
	pop	cx	;@03C92
@@5:	mov	word ptr ds:[EXE_INITIAL_IP], cx	;@03C93
	mov	word ptr ds:[EXE_INITIAL_CS], bx	;@03C97
ifndef	TC101
@@8:	mov	word ptr ds:[START_IP], cx	;@03C9B
	mov	word ptr ds:[START_CS], bx	;@03C9F
endif
@@6:
ifdef	IDE3
MODEND_DEBUG:
endif
ifdef	IDE
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;+2D88
else
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@03CA3
endif
ifdef	IDE4
MODEND_DEBUG:
endif
ifndef	IDE
	jne	BAD_ENTRY_OFFSET	;@03CA8
	and	bx, bx	;@03CAA
	jne	COM_BAD_ENTRY	;@03CAC
	cmp	cx, 100h	;@03CAE
	je	BAD_ENTRY_OFFSET	;@03CB2
	call	IS_COM_OUTPUT	;@03CB4
	jne	BAD_ENTRY_OFFSET	;@03CB7
; COM_BAD_ENTRY: a COM file's entry point must be 100h in the first segment.
ifdef	TC101
COM_BAD_ENTRY:	mov	si, offset S_COM_ENTRY	;~03246
	jmp	COM_IMPOSSIBLE	;~03249
BAD_ENTRY_OFFSET:	cmp	word ptr ds:[FIXUP_TARGET_HIGH], 0	;~0324C
	je	MODEND_DEBUG	;~03251
	push	si	;~03253
	push	di	;~03254
	call	BEGIN_ERROR	;~03255
	call	PUT_INLINE	;~03258
	db	26, 'Invalid entry point offset'	;~0325B
	call	CLOSE_LINE	;~03276
	pop	di	;~03279
	pop	si	;~0327A
else
COM_BAD_ENTRY:	xor	ax, ax	;@03CB9
	push	ax	;@03CBB
	mov	ax, M_COM_BAD_ENTRY	;@03CBC
	push	ax	;@03CBF
	call	FATAL	;@03CC0
; BAD_ENTRY_OFFSET: (MODEND2, after a start address is taken) error "Invalid entry point offset"
; when the start address's offset in its frame does not fit 16 bits (FIXUP_TARGET_HIGH nonzero);
; sets LINK_ERROR_FLAGS value 1 (bad start address) and goes on.
BAD_ENTRY_OFFSET:	cmp	word ptr ds:[FIXUP_TARGET_HIGH], 0	;@03CC3
	je	MODEND_DEBUG	;@03CC8
	xor	ax, ax	;@03CCA
	push	ax	;@03CCC
	mov	ax, M_BAD_ENTRY_OFFSET	;@03CCD
	push	ax	;@03CD0
	call	ERROR	;@03CD1
endif
	or	byte ptr ds:[LINK_ERROR_FLAGS], 1	;@03CD4
; MODEND_DEBUG: (pass 2, MODEND) finish the module's debug information when it has any (DEBUG_INFO_WANTED).
MODEND_DEBUG:	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@03CD9
endif
	je	MODEND_NEXT_MODULE	;@03CDE
	call	FINISH_MODULE_DEBUG	;@03CE0
; MODEND_NEXT_MODULE: (pass 2, end of a module: after MODEND, or from THEADR2's skip of an
; unlinked module) where reading goes next: returns for a module not from a library
; (MODULE_ORIGIN 0); for a library module skips the zero padding after the MODEND and reads on
; (NEXT_RECORD), or, with MODULE_ORIGIN 2 and the module not linked (MD_LINK_ORDER below 2),
; seeks to the next linked module (GO_TO_NEXT_LINKED_MODULE).
MODEND_NEXT_MODULE:	cmp	byte ptr ds:[MODULE_ORIGIN], 1	;@03CE3
ifdef	TC101
	jne	@@4	;~0328F
	LOADTAB	es, MODULE_POOL_SEGMENTS	;~03291
else
	jb	@@4	;@03CE8
	je	@@1	;@03CEA
endif
	mov	di, word ptr ds:[CURRENT_MODULE]	;@03CEC
ifndef	TC101
	push	di	;@03CF0
	and	di, 3	;@03CF1
	shl	di, 1	;@03CF4
	shl	di, 1	;@03CF6
	shl	di, 1	;@03CF8
	LOADSEG	es, <di+MODULE_POOL_SEGMENTS>	;@03CFA
	pop	di	;@03CFE
endif
	cmp	word ptr es:[di+MD_LINK_ORDER], 2	;@03CFF
	jae	@@1	;@03D04
	mov	di, word ptr ds:[PASS2_MODULE]	;@03D06
	jmp GO_TO_NEXT_LINKED_MODULE	;@03D0A
@@1:	mov	si, word ptr ds:[RECORD_END]	;@03D0D
	inc	si	;@03D11
	push	ds	;@03D12
	pop	es	;@03D13
@@2:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@03D14
	sub	cx, si	;@03D18
	cmp	cx, 2	;@03D1A
	jae	@@3	;@03D1D
	call	READ_MORE_INPUT	;@03D1F
	jmp	@@2	;@03D22
@@3:	sub	ax, ax	;@03D24
	mov	di, si	;@03D26
	shr	cx, 1	;@03D28
	repe scasw	;@03D2A
	mov	si, di	;@03D2C
	je	@@2	;@03D2E
	dec	si	;@03D30
	dec	si	;@03D31
	cmp	byte ptr [si], 1	;@03D32
	adc	si, ax	;@03D35
	jmp NEXT_RECORD	;@03D37
@@4:	ret	;@03D3A
ifdef	TL3
S_COM_ENTRY	db	35, 'invalid initial entry point address'	;~032D5
endif
; WRITE_LINE_NUMBERS: the line numbers of a LINNUM record (4 bytes each), written to the debug
; information; writes a source file entry first (named after the module) when
; CURRENT_SOURCE_FILE is FFFFh.
WRITE_LINE_NUMBERS:	push	si	;@03D3B
	cmp	word ptr ds:[CURRENT_SOURCE_FILE], -1	;@03D3C
	jne	@@1	;@03D41
	push	ax	;@03D43
	push	cx	;@03D44
	push	dx	;@03D45
	push	si	;@03D46
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh	;@03D47
	mov	ax, word ptr ds:[MODULE_NAME_ENTRY]	;@03D4D
	call	WRITE_SOURCE_ENTRY	;@03D50
	pop	si	;@03D53
	pop	dx	;@03D54
	pop	cx	;@03D55
	pop	ax	;@03D56
@@1:	push	bx	;@03D57
	mov	bx, word ptr ds:[RECORD_END]	;@03D58
	sub	bx, si	;@03D5C
	shr	bx, 1	;@03D5E
	shr	bx, 1	;@03D60
	or	dx, dx	;@03D62
	je	@@2	;@03D64
	add	sp, 2	;@03D66
	cmp	dx, word ptr ds:[LAST_LINNUM_SEGMENT]	;@03D69
	jne	@@3	;@03D6D
	mov	si, word ptr ds:[CORRELATION_FILL]	;@03D6F
	sub	si, 8	;@03D73
	mov	es, word ptr ds:[CORRELATION_PTR+2]	;@03D76
	jmp	short @@5	;@03D7A
@@2:	pop	dx	;@03D7C
	push	ax	;@03D7D
	push	bx	;@03D7E
	push	cx	;@03D7F
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], 0FFFFh	;@03D80
	mov	word ptr ds:[LAST_LINNUM_SEGMENT], 0FFFFh	;@03D86
	mov	bx, dx	;@03D8C
	jmp	short @@4	;@03D8E
@@3:	mov	word ptr ds:[LAST_LINNUM_SEGMENT], dx	;@03D90
	push	ax	;@03D94
	push	bx	;@03D95
	push	cx	;@03D96
	mov	bx, dx	;@03D97
	mov	word ptr ds:[LINNUM_LAST_SEGMENT], bx	;@03D99
	dec	bx	;@03D9D
	xchg	ax, bx	;@03D9E
	mov	ah, size SEGMENT_ENTRY	;@03D9F
	mul	ah	;@03DA1
	xchg	ax, bx	;@03DA3
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@03DA4
@@4:	call	FIND_DEBUG_SEGMENT	;@03DA8
	mov	si, word ptr ds:[CORRELATION_FILL]	;@03DAB
	add	word ptr ds:[CORRELATION_FILL], 8	;@03DAF
	mov	es, word ptr ds:[CORRELATION_PTR+2]	;@03DB4
	mov	word ptr es:[si], ax	;@03DB8
	mov	ax, word ptr ds:[CURRENT_SOURCE_FILE]	;@03DBB
	mov	word ptr es:[si+CR_SOURCE], ax	;@03DBE
	mov	ax, word ptr ds:[DEBUG_LINES_COUNT]	;@03DC2
	inc	ax	;@03DC5
	mov	word ptr es:[si+CR_LINE_INDEX], ax	;@03DC6
	mov	word ptr es:[si+CR_LINE_COUNT], 0	;@03DCA
	push	es	;@03DD0
	mov	es, word ptr ds:[CORRELATION_INDEX_PTR+2]	;@03DD1
	mov	di, word ptr ds:[CORRELATION_INDEX_FILL]	;@03DD5
	mov	ax, si	;@03DD9
	stosw	;@03DDB
	mov	word ptr ds:[CORRELATION_INDEX_FILL], di	;@03DDC
	pop	es	;@03DE0
	pop	cx	;@03DE1
	pop	bx	;@03DE2
	pop	ax	;@03DE3
	inc	word ptr ds:[CORRELATION_COUNT]	;@03DE4
@@5:	add	word ptr es:[si+CR_LINE_COUNT], bx	;@03DE8
	add	word ptr ds:[DEBUG_LINES_COUNT], bx	;@03DEC
	xchg	cx, bx	;@03DF0
	pop	si	;@03DF2
	mov	dx, si	;@03DF3
	inc	si	;@03DF5
	inc	si	;@03DF6
	push	cx	;@03DF7
@@6:	add	word ptr [si], bx	;@03DF8
	add	si, 4	;@03DFA
	loop	@@6	;@03DFD
	mov	si, dx	;@03DFF
	pop	cx	;@03E01
	shl	cx, 1	;@03E02
	shl	cx, 1	;@03E04
	mov	bp, OVERLAY_INT_INSTRUCTION+2	;@03E06
	mov	bx, DEBUG_SCOPES_POS-4	;@03E09
	call	WRITE_AT	;@03E0C
	mov	si, word ptr ds:[RECORD_END]	;@03E0F
	ret	;@03E13
; LINNUM2: pass 2, LINNUM (94h): the line numbers go to the debug information (WRITE_LINE_NUMBERS,
; when KEEP_DEBUG_RECORDS and the file's FILE_NO_DEBUG is 0) and to the map (/l, MAP_LINE_NUMBERS).
; A segment index above 4000h names a virtual segment external; its lines are used only when that
; symbol was defined from this module.
LINNUM2:	cmp	byte ptr ds:[FILE_NO_DEBUG], 0	;@03E14
ifdef	IDE
	jne	@@2	;+2ECF
else
	jne	@@1	;@03E19
endif
ifdef	IDE
	cmp	byte ptr ds:[MAP_LINE_NUMBERS], 1	;+2ED1
else
	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@03E1B
endif
ifdef	IDE
@@1:
else
	jne	@@2	;@03E20
@@1:	cmp	byte ptr ds:[MAP_LINE_NUMBERS], 1	;@03E22
endif
	je	@@2	;@03E27
	jmp	LEAVE_REST_OF_RECORD	;@03E29
@@2:	cmp	byte ptr [si], 80h	;@03E2C
	sbb	si, -2	;@03E2F
	sub	bx, bx	;@03E32
	add	bl, byte ptr [si]	;@03E34
	jge	@@3	;@03E36
	inc	si	;@03E38
	sub	bl, 80h	;@03E39
	mov	bh, bl	;@03E3C
	mov	bl, byte ptr [si]	;@03E3E
@@3:	inc	si	;@03E40
	cmp	bx, 4000h	;@03E41
	jle	@@4	;@03E45
	jmp	@@17	;@03E47
@@4:	mov	dx, bx	;@03E4A
	dec	bx	;@03E4C
	xchg	ax, bx	;@03E4D
	mov	ah, size SEGMENT_ENTRY	;@03E4E
	mul	ah	;@03E50
	xchg	ax, bx	;@03E52
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@03E53
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03E57
	mov	cx, word ptr es:[bx+SG_OFFSET]	;@03E5B
	mov	di, word ptr es:[bx+SG_FRAME]	;@03E5F
@@5:
ifndef	IDE
	xor	bp, bp	;@03E62
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03E64
	je	@@6	;@03E69
	xchg	ax, bp	;@03E6B
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]	;@03E6C
	mov	ah, 0	;@03E70
	xchg	ax, bp	;@03E72
endif
@@6:	LOADTAB	es, <GROUP_TABLE_SEG>	;@03E73
	mov	ax, word ptr es:[di+GE_PARAGRAPH]	;@03E77
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@03E7B
	je	@@7	;@03E80
	mov	ax, word ptr es:[di+GE_NUMBER]	;@03E82
endif
@@7:	cmp	byte ptr ds:[KEEP_DEBUG_RECORDS], 0	;@03E86
	je	@@9	;@03E8B
ifndef	IDE
	cmp	byte ptr ds:[FILE_NO_DEBUG], 0	;@03E8D
	jne	@@8	;@03E92
endif
	push	ax	;@03E94
	push	bx	;@03E95
	push	si	;@03E96
	push	bp	;@03E97
	call	WRITE_LINE_NUMBERS	;@03E98
	pop	bp	;@03E9B
	pop	si	;@03E9C
	pop	bx	;@03E9D
	pop	ax	;@03E9E
	xor	cx, cx	;@03E9F
@@8:	cmp	byte ptr ds:[MAP_LINE_NUMBERS], 1	;@03EA1
	je	@@9	;@03EA6
	jmp	LEAVE_REST_OF_RECORD	;@03EA8
@@9:	mov	dx, ax	;@03EAB
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@03EAD
	cmp	bx, word ptr ds:[MAP_LINNUM_SEGMENT]	;@03EB1
	mov	word ptr ds:[MAP_LINNUM_SEGMENT], bx	;@03EB5
	je	@@10	;@03EB9
	push	si	;@03EBB
	call	PUT_INLINE	;@03EBC
	db	11h, 'Line numbers for '	;@03EBF
	call	WRITE_PATH_NAME	;@03ED1
	mov	al, 28h	;@03ED4
	call	EMIT_CHAR	;@03ED6
	call	WRITE_NAME_OF_MODULE	;@03ED9
	call	PUT_INLINE	;@03EDC
	db	0Ah, ') segment '	;@03EDF
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@03EEA
	mov	si, word ptr es:[bx+SD_NAME]	;@03EEE
	call	WRITE_ENTRYS_NAME	;@03EF1
	call	END_LINE	;@03EF4
	call	END_LINE	;@03EF7
	pop	si	;@03EFA
@@10:	xor	bx, bx	;@03EFB
	jmp	short @@14	;@03EFD
@@11:	cmp	bx, 4	;@03EFF
	jb	@@12	;@03F02
	call	END_LINE	;@03F04
	xor	bx, bx	;@03F07
@@12:	inc	bx	;@03F09
	lodsw	;@03F0A
	push	cx	;@03F0B
	mov	cx, 5	;@03F0C
	call	PRINT_DECIMAL_PADDED	;@03F0F
	pop	cx	;@03F12
	mov	al, 20h	;@03F13
	call	EMIT_CHAR	;@03F15
	mov	ax, dx	;@03F18
	call	WRITE_HEXWORD	;@03F1A
	mov	al, 3Ah	;@03F1D
	call	EMIT_CHAR	;@03F1F
	lodsw	;@03F22
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@03F23
	jne	@@15	;@03F28
endif
	add	ax, cx	;@03F2A
@@13:	call	WRITE_HEXWORD	;@03F2C
@@14:	cmp	si, word ptr ds:[RECORD_END]	;@03F2F
	jb	@@11	;@03F33
	call	END_LINE	;@03F35
	mov	word ptr ds:[OUTPUT_POINTER], di	;@03F38
	jmp	LEAVE_REST_OF_RECORD	;@03F3C
ifndef	IDE
@@15:	push	dx	;@03F3F
	xor	dx, dx	;@03F40
	cmp	word ptr ds:[RECORD_IS_32BIT], 0	;@03F42
	je	@@16	;@03F47
	mov	dx, word ptr [si]	;@03F49
	inc	si	;@03F4B
	inc	si	;@03F4C
@@16:	add	ax, cx	;@03F4D
	adc	dx, bp	;@03F4F
	push	ax	;@03F51
	mov	ax, dx	;@03F52
	call	WRITE_HEXWORD	;@03F54
	pop	ax	;@03F57
	pop	dx	;@03F58
	jmp	@@13	;@03F59
endif
@@17:	sub	bx, 4001h	;@03F5B
	shl	bx, 1	;@03F5F
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@03F61
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@03F65
	mov	bx, word ptr es:[bx]	;@03F69
	push	bx	;@03F6C
	and	bx, 3	;@03F6D
	shl	bx, 1	;@03F70
	shl	bx, 1	;@03F72
	shl	bx, 1	;@03F74
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@03F76
	pop	bx	;@03F7A
	mov	ax, word ptr es:[bx+SY_MODULE]	;@03F7B
	cmp	ax, word ptr ds:[PASS2_MODULE]	;@03F7F
	jne	@@18	;@03F83
	mov	cx, word ptr es:[bx+SY_OFFSET]	;@03F85
	mov	bx, word ptr es:[bx]	;@03F89
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@03F8C
	mov	di, word ptr es:[bx+SG_FRAME]	;@03F90
	xor	dx, dx	;@03F93
ifdef	IDE
	jmp	near ptr @@6	;+302E
else
	jmp	@@5	;@03F95
endif
@@18:	jmp	LEAVE_REST_OF_RECORD	;@03F98
; LIDATA_RELOCATIONS: (FIXUPP2, relocation in a held LIDATA) record the relocation of the fixup
; at DI (offset in the LIDATA data) once for every repeated copy: walks the iterated blocks in
; RECORD_DATA_BUFFER, BX counting the offset in the expanded data, and for each copy of the leaf
; block that holds DI calls [RELOCATION_HANDLER] with DI = the fixup's offset in the expanded data
; for that copy. The data itself was already patched by FIXUPP2.
; bug (read, not run): for a 32-bit LIDATA the block count is read again from the repeat count's high word.
LIDATA_RELOCATIONS:	push	si	;@03F9B
	mov	si, RECORD_DATA_BUFFER	;@03F9C
	add	di, si	;@03F9F
	sub	bx, bx	;@03FA1
	mov	ax, word ptr ds:[DATA_RECORD_LENGTH]	;@03FA3
	add	ax, RECORD_DATA_BUFFER	;@03FA6
@@1:	push	ax	;@03FA9
	call	@@2	;@03FAA
	pop	ax	;@03FAD
	cmp	si, ax	;@03FAE
	jb	@@1	;@03FB0
	pop	si	;@03FB2
	ret	;@03FB3
@@2:	push	bp	;@03FB4
	push	cx	;@03FB5
	lodsw	;@03FB6
	mov	cx, ax	;@03FB7
	mov	bp, si	;@03FB9
ifndef	IDE
	cmp	word ptr ds:[DATA_RECORD_32BIT], 0	;@03FBB
	je	@@3	;@03FC0
	lodsw	;@03FC2
endif
@@3:	mov	si, bp	;@03FC3
	lodsw	;@03FC5
	push	cx	;@03FC6
	mov	cx, ax	;@03FC7
	jcxz	@@5	;@03FC9
@@4:	call	@@2	;@03FCB
	loop	@@4	;@03FCE
	jmp	short @@7	;@03FD0
@@5:	lodsb	;@03FD2
	sub	ah, ah	;@03FD3
	cmp	di, si	;@03FD5
	jb	@@6	;@03FD7
	mov	dx, si	;@03FD9
	add	dx, ax	;@03FDB
	cmp	di, dx	;@03FDD
	jae	@@6	;@03FDF
	push	di	;@03FE1
	sub	di, si	;@03FE2
	add	di, bx	;@03FE4
	call	word ptr ds:[RELOCATION_HANDLER]	;@03FE6
	pop	di	;@03FEA
@@6:	add	si, ax	;@03FEB
	add	bx, ax	;@03FED
@@7:	pop	cx	;@03FEF
	loop	@@3	;@03FF0
	pop	cx	;@03FF2
	pop	bp	;@03FF3
	ret	;@03FF4
; OVERLAY_ENTRY_AT, WRITE_RELOCATION: write a relocation entry (RELOC_ENTRY_SIZE bytes from
; [RELOC_ENTRY_BUFFER]: the 2-byte location OVERLAY_ENTRY_LOCATION for DOS overlays, the 8-byte NE record at
; NE_RELOC_TYPE) into the current frame's relocation table after its data, at GE_SIZE + GE_RELOC_COUNT
; entries (+2 for the NE count word), counting it in GE_RELOC_COUNT; OVERLAY_ENTRY_AT first keeps the
; place (DI plus the offset of the data record) in OVERLAY_ENTRY_LOCATION.
OVERLAY_ENTRY_AT:	add	di, word ptr ds:[DATA_RECORD_OFFSET]	;@03FF5
	mov	word ptr ds:[OVERLAY_ENTRY_LOCATION], di	;@03FF9
	sub	di, word ptr ds:[DATA_RECORD_OFFSET]	;@03FFD
; WRITE_RELOCATION: (see OVERLAY_ENTRY_AT above; also called by NE_FLOAT_OSFIXUP and NE_ADD_RELOCATION)
; write the entry already built in [RELOC_ENTRY_BUFFER] into the relocation table of
; RECORD_DATA_SEGMENT's frame and count it (GE_RELOC_COUNT); DI is kept, not used.
WRITE_RELOCATION:	push	es	;@04001
	push	si	;@04002
	push	di	;@04003
	push	ax	;@04004
	push	bx	;@04005
	push	cx	;@04006
	push	dx	;@04007
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@04008
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0400C
	mov	si, word ptr es:[si+SG_FRAME]	;@04010
	LOADTAB	es, <GROUP_TABLE_SEG>	;@04013
	mov	ax, word ptr es:[si+GE_SIZE]	;@04017
	mov	dx, word ptr es:[si+GE_RELOC_COUNT]	;@0401B
	inc	word ptr es:[si+GE_RELOC_COUNT]	;@0401F
	call	ADD_SCALED	;@04023
	mov	bx, word ptr es:[si+GE_PARAGRAPH]	;@04026
	mov	cl, byte ptr es:[si+GE_PARAGRAPH_HI]	;@0402A
	mov	ch, 0	;@0402E
	add	bx, word ptr ds:[HEADER_PARAGRAPHS]	;@04030
	adc	cl, ch	;@04034
	shl	bx, 1	;@04036
	rcl	cx, 1	;@04038
	shl	bx, 1	;@0403A
	rcl	cx, 1	;@0403C
	shl	bx, 1	;@0403E
	rcl	cx, 1	;@04040
	shl	bx, 1	;@04042
	rcl	cx, 1	;@04044
	add	ax, bx	;@04046
	adc	dx, cx	;@04048
	mov	cx, word ptr ds:[RELOC_ENTRY_SIZE]	;@0404A
	mov	si, word ptr ds:[RELOC_ENTRY_BUFFER]	;@0404E
	call	STORE_IMAGE	;@04052
	pop	dx	;@04055
	pop	cx	;@04056
	pop	bx	;@04057
	pop	ax	;@04058
	pop	di	;@04059
	pop	si	;@0405A
	pop	es	;@0405B
	ret	;@0405C
; ADD_RELOCATION: a segment fixup: an EXE relocation (impossible in a COM file).
ADD_RELOCATION:	test	byte ptr ds:[FIXUP_FLAGS], 1	;@0405D
ifdef	IDE
	je	@@5	;+30FF
else
	je	@@2	;@04062
endif
	ret	;@04064
ifdef	TL3
@@6:	mov	si, offset S_COM_RELOCATIONS	;~0361C
	jmp	COM_IMPOSSIBLE	;~0361F
S_COM_RELOCATIONS	db	33, 'segment-relocatable items present'	;~03622
endif
ifdef	IDE
@@2:
else
ifndef	TC101
@@1:	xor	ax, ax	;@04065
	push	ax	;@04067
	mov	ax, M_COM_RELOCATIONS	;@04068
	push	ax	;@0406B
	call	FATAL	;@0406C
endif
@@2:	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@0406F
ifdef	TC101
	je	@@6	;~03649
else
	je	@@1	;@04074
endif
endif
@@5:	inc	word ptr ds:[EXE_RELOC_COUNT]	;@04076
	push	ax	;@0407A
	push	bx	;@0407B
	push	cx	;@0407C
	push	dx	;@0407D
	push	si	;@0407E
	push	di	;@0407F
	push	bp	;@04080
ifndef	IDE
	cmp	word ptr ds:[DATA_RECORD_32BIT], 0	;@04081
	je	@@3	;@04086
	xor	bx, bx	;@04088
	add	di, word ptr ds:[DATA_RECORD_OFFSET]	;@0408A
	adc	bx, word ptr ds:[DATA_RECORD_OFFSET+2]	;@0408E
	je	@@4	;@04092
ifdef	TC101
	call	BEGIN_ERROR	;~03669
	call	PUT_INLINE	;~0366C
	db	37, 'Relocation offset overflow in module '	;~0366F
	call	WRITE_NAME_OF_MODULE	;~03695
	mov	word ptr ds:[OUTPUT_POINTER], di	;~03698
	call	FATAL_INLINE	;~0369C
	db	1, 0	;~0369F
else
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@04094
	xor	ax, ax	;@0409A
	push	ax	;@0409C
	mov	ax, M_RELOC_OFFSET_OVERFLOW	;@0409D
	push	ax	;@040A0
	call	FATAL	;@040A1
endif
endif
@@3:	add	di, word ptr ds:[DATA_RECORD_OFFSET]	;@040A4
@@4:	mov	word ptr ds:[RELOCATION_ITEM], di	;@040A8
	mov	di, word ptr ds:[DATA_SEGMENT_FRAME]	;@040AC
	mov	word ptr ds:[RELOCATION_ITEM+2], di	;@040B0
	mov	ax, word ptr ds:[RELOC_FILE_POS]	;@040B4
	mov	dx, word ptr ds:[RELOC_FILE_POS+2]	;@040B7
	mov	cx, 4	;@040BB
	add	word ptr ds:[RELOC_FILE_POS], cx	;@040BE
	adc	word ptr ds:[RELOC_FILE_POS+2], 0	;@040C2
	mov	si, RELOCATION_ITEM	;@040C7
	call	STORE_IMAGE	;@040CA
	pop	bp	;@040CD
	pop	di	;@040CE
	pop	si	;@040CF
	pop	dx	;@040D0
	pop	cx	;@040D1
	pop	bx	;@040D2
	pop	ax	;@040D3
	ret	;@040D4
; FIXUPP2: pass 2, FIXUPP (9Ch): apply the fixups to the data just read.
; bug (seen by running): a frame thread's method is decoded with shl, not shr. Programs for DOS come here too: a word
; whose frame is a group, given by thread 0, gets a wrong offset without a message.
FIXUPP2:	jmp	@@16	;@040D5
@@1:	jmp	LEAVE_REST_OF_RECORD	;@040D8
@@2:	cbw	;@040DB
	mov	di, ax	;@040DC
	and	di, 3	;@040DE
	test	al, 40h	;@040E1
ifdef	TC101
	jne	@@39	;~036E0
else
	jne	@@5	;@040E3
endif
	shr	al, 1	;@040E5
	shr	al, 1	;@040E7
	and	al, 3	;@040E9
	mov	byte ptr [di+TARGET_THREAD_METHOD], al	;@040EB
	shl	di, 1	;@040EF
	cmp	al, 3	;@040F1
	je	@@4	;@040F3
	sub	bx, bx	;@040F5
	add	bl, byte ptr [si]	;@040F7
	jge	@@3	;@040F9
	inc	si	;@040FB
	sub	bl, 80h	;@040FC
	mov	bh, bl	;@040FF
	mov	bl, byte ptr [si]	;@04101
@@3:	inc	si	;@04103
	mov	word ptr [di+TARGET_THREAD_INDEX], bx	;@04104
ifdef	TLINKX
	jmp	@@16	;=040D8
else
ifdef	TC101
	jmp	short @@16	;~03705
else
	JMPS	@@16	;@04108
endif
endif
@@4:	mov	bx, word ptr [si]	;@0410B
	add	si, 2	;@0410D
	mov	word ptr [di+TARGET_THREAD_INDEX], bx	;@04110
ifdef	TLINKX
	jmp	@@16	;=040E4
else
ifdef	TC101
	jmp	short @@16	;~03710
@@39:	and	al, 1Ch	;~03712
else
	JMPS	@@16	;@04114
endif
endif
@@5:	shl	al, 1	;@04117
	shl	al, 1	;@04119
ifndef	TC101
	and	al, 7	;@0411B
endif
	mov	byte ptr [di+FRAME_THREAD_METHOD], al	;@0411D
	shl	di, 1	;@04121
ifdef	TC101
	cmp	al, 30h	;~0371E
else
	cmp	al, 3	;@04123
endif
	je	@@7	;@04125
	sub	bx, bx	;@04127
	add	bl, byte ptr [si]	;@04129
	jge	@@6	;@0412B
	inc	si	;@0412D
	sub	bl, 80h	;@0412E
	mov	bh, bl	;@04131
	mov	bl, byte ptr [si]	;@04133
@@6:	inc	si	;@04135
	mov	word ptr [di+FRAME_THREAD_INDEX], bx	;@04136
	jmp	short @@16	;@0413A
@@7:	mov	bx, word ptr [si]	;@0413C
	add	si, 2	;@0413E
	mov	word ptr [di+FRAME_THREAD_INDEX], bx	;@04141
ifndef	TC101
	jmp	short @@16	;@04145
@@8:	cmp	bx, -3	;@04147
	je	@@10	;@0414A
	cmp	dh, 4	;@0414C
	je	@@14	;@0414F
	jb	@@13	;@04151
	cmp	dh, 10h	;@04153
	ja	@@9	;@04156
	je	@@12	;@04158
@@9:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0415A
	mov	bx, word ptr es:[bx]	;@0415E
@@10:	call	NE_ADD_RELOCATION	;@04161
endif
	jmp	short @@16	;@04164
ifndef	IDE
@@11:	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@04166
	mov	ax, word ptr ds:[FIXUP_TARGET_HIGH]	;@0416A
	adc	word ptr [di+RECORD_DATA_BUFFER+2], ax	;@0416D
	jmp	short @@16	;@04171
endif
@@12:	mov	cl, ch	;@04173
ifdef	TC100
@@13:	mov	ch, 0
else
@@13:	add	byte ptr [di+RECORD_DATA_BUFFER], cl	;@04175
endif
ifndef	TC101
	jmp	short @@16	;@04179
@@14:	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@0417B
	test	byte ptr ds:[FIXUP_FLAGS], 40h	;@0417F
	je	@@16	;@04184
	call	NE_FLOAT_OSFIXUP	;@04186
endif
ifndef	TC100
	jmp	short @@16	;@04189
endif
@@15:
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 1	;@0418B
	je	@@11	;@04190
endif
@@37:	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@04192
@@16:	cmp	si, word ptr ds:[RECORD_END]	;@04196
ifdef	IDE3
	jae	@@1	;@0419A
else
	jb	@@17	;@0419A
	jmp	@@1	;@0419C
endif
@@17:	lodsb	;@0419F
	test	al, 80h	;@041A0
	jne	@@18	;@041A2
	jmp	@@2	;@041A4
@@18:	cmp	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@041A7
	jne	@@19	;@041AC
	jmp	@@1	;@041AE
@@19:	mov	dh, al	;@041B1
	mov	dl, byte ptr [si]	;@041B3
	inc	si	;@041B5
	call	DECODE_FIXUP	;@041B6
	jb	@@16	;@041B9
	and	dh, 1Ch	;@041BB
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@041BE
	jne	@@8	;@041C3
endif
	cmp	dh, 4	;@041C5
ifdef	IDE
	je	@@37	;+3221
else
	je	@@15	;@041C8
endif
	jb	@@13	;@041CA
	cmp	dh, 10h	;@041CC
ifdef	IDE
	ja	@@38	;+3228
else
	ja	@@22	;@041CF
endif
	je	@@12	;@041D1
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@041D3
	cmp	dh, 8	;@041D7
	je	@@26	;@041DA
ifndef	IDE
	cmp	word ptr ds:[RECORD_IS_32BIT], 1	;@041DC
	je	@@21	;@041E1
endif
	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@041E3
	inc	di	;@041E7
	inc	di	;@041E8
@@20:	mov	word ptr ds:[BASE_FIXUP_SEGMENT], 0FFFFh	;@041E9
	or	byte ptr ds:[FIXUP_FLAGS], 8	;@041EF
	jmp	short @@27	;@041F4
ifdef	IDE
@@22:
else
@@21:	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@041F6
	push	ax	;@041FA
	mov	ax, word ptr ds:[FIXUP_TARGET_HIGH]	;@041FB
	add	word ptr [di+RECORD_DATA_BUFFER+2], ax	;@041FE
	pop	ax	;@04202
	add	di, 4	;@04203
	jmp	@@20	;@04206
@@22:	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@04208
	jne	@@24	;@0420D
endif
@@38:	cmp	dh, 14h	;@0420F
ifdef	IDE
	je	@@37	;+3251
else
	jne	@@23	;@04212
endif
ifdef	IDE
	jmp	short @@16	;+3253
else
	jmp	@@15	;@04214
endif
ifndef	IDE
@@23:	jmp	@@16	;@04217
endif
@@24:	add	word ptr [di+RECORD_DATA_BUFFER], cx	;@0421A
ifndef	IDE
	push	ax	;@0421E
	mov	ax, word ptr ds:[FIXUP_TARGET_HIGH]	;@0421F
	add	word ptr [di+RECORD_DATA_BUFFER+2], ax	;@04222
	pop	ax	;@04226
	add	di, 4	;@04227
	cmp	dh, 14h	;@0422A
	jne	@@25	;@0422D
	jmp	@@16	;@0422F
@@25:	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@04232
	mov	word ptr ds:[BASE_FIXUP_SEGMENT], 0FFFFh	;@04236
	jmp	short @@27	;@0423C
endif
@@26:	test	word ptr ds:[MODULE_COMENT_FLAGS], 1	;@0423E
	jne	@@27	;@04244
	mov	word ptr ds:[BASE_FIXUP_SEGMENT], bx	;@04246
@@27:	push	si	;@0424A
	mov	si, word ptr ds:[RECORD_DATA_SEGMENT]	;@0424B
	mov	dx, word ptr es:[si+SG_STUB_SEGMENT]	;@0424F
	test	byte ptr ds:[FIXUP_FLAGS], 1	;@04253
	jne	@@28	;@04258
	mov	cx, word ptr es:[bx+SG_OFFSET]	;@0425A
	mov	si, word ptr es:[bx+SG_FRAME]	;@0425E
	LOADTAB	es, <GROUP_TABLE_SEG>	;@04261
@@28:	cmp	dx, -1	;@04265
	je	@@32	;@04268
	mov	word ptr ds:[RELOCATION_HANDLER], offset OVERLAY_ENTRY_AT	;@0426A
	test	byte ptr ds:[FIXUP_FLAGS], 4	;@04270
	je	@@30	;@04275
@@29:	cmp	bx, word ptr es:[si+GE_FIRST_SEGMENT]	;@04277
	je	@@30	;@0427B
	add	si, 14h	;@0427D
ifdef	TC101
	jmp	@@29	;~03845
else
	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@04280
	jb	@@29	;@04284
	mov	ax, 1	;@04286
	call	LINKER_FAULT	;@04289
endif
@@30:	mov	bx, word ptr es:[si+GE_NUMBER]	;@0428C
	dec	bx	;@04290
	shl	bx, 1	;@04291
	shl	bx, 1	;@04293
	shl	bx, 1	;@04295
	pop	si	;@04297
	cmp	dx, word ptr ds:[BASE_FIXUP_SEGMENT]	;@04298
	jne	@@31	;@0429C
	or	bl, 1	;@0429E
	jmp	short @@33	;@042A1
@@31:	test	byte ptr ds:[FIXUP_FLAGS], 8	;@042A3
	je	@@33	;@042A8
	jmp	short @@33	;@042AA
@@32:	mov	word ptr ds:[RELOCATION_HANDLER], offset ADD_RELOCATION	;@042AC
	test	byte ptr ds:[FIXUP_FLAGS], 1	;@042B2
	jne	@@35	;@042B7
ifndef	TC101
	cmp	byte ptr es:[si+GE_PARAGRAPH_HI], 0	;@042B9
	jne	@@34	;@042BE
endif
	mov	bx, word ptr es:[si+GE_PARAGRAPH]	;@042C0
	pop	si	;@042C4
	test	byte ptr ds:[FIXUP_FLAGS], 4	;@042C5
	je	@@33	;@042CA
	xchg	ax, cx	;@042CC
	mov	cl, 4	;@042CD
	shr	ax, cl	;@042CF
	add	bx, ax	;@042D1
@@33:	add	word ptr [di+RECORD_DATA_BUFFER], bx	;@042D3
	cmp	byte ptr ds:[DATA_RECORD_KIND], 1	;@042D7
	je	@@36	;@042DC
	call	word ptr ds:[RELOCATION_HANDLER]	;@042DE
	jmp	@@16	;@042E2
ifndef	TC101
@@34:	xor	ax, ax	;@042E5
	push	ax	;@042E7
	mov	ax, M_RELOC_OVER_1MEG	;@042E8
	push	ax	;@042EB
	call	FATAL	;@042EC
endif
@@35:	pop	si	;@042EF
	jmp	@@33	;@042F0
@@36:	call	LIDATA_RELOCATIONS	;@042F2
	jmp	@@16	;@042F5
; START_DATA_RECORD frame: push bp / mov bp,sp / lea sp,[bp-4] (lea instead of sub).
SDR_BASE_LOW	equ	-2	; AX on entry: low word of the offset added to the record's offset; callers pass the symbol's SY_OFFSET or the segment's SG_OFFSET
SDR_BASE_HIGH	equ	-4	; high word of that offset: SG_OFFSET_HI of the segment entry
; START_DATA_RECORD: hold the LEDATA/LIDATA data for segment entry BX (in RECORD_DATA_SEGMENT): AX is
; the base offset (SG_OFFSET, or SY_OFFSET for a virtual segment); keeps the frame (DATA_SEGMENT_FRAME)
; and its high byte (DATA_SEGMENT_OVERLAY), reads the record's offset at SI (32 bit when RECORD_IS_32BIT)
; plus the base into DATA_RECORD_OFFSET, and copies the rest of the record to RECORD_DATA_BUFFER
; (DATA_RECORD_LENGTH bytes).
START_DATA_RECORD:	push	bp	;@042F8
	mov	bp, sp	;@042F9
	lea	sp, [bp-4]	;@042FB
	mov	word ptr [bp+SDR_BASE_LOW], ax	;@042FE
	mov	al, byte ptr es:[bx+SG_OFFSET_HI]	;@04301
	mov	ah, 0	;@04305
	mov	word ptr [bp+SDR_BASE_HIGH], ax	;@04307
	mov	word ptr ds:[RECORD_DATA_SEGMENT], bx	;@0430A
	mov	bx, word ptr es:[bx+SG_FRAME]	;@0430E
	LOADTAB	es, <GROUP_TABLE_SEG>	;@04311
	mov	ax, word ptr es:[bx+GE_PARAGRAPH]	;@04315
	mov	word ptr ds:[DATA_SEGMENT_FRAME], ax	;@04319
	mov	dl, byte ptr es:[bx+GE_PARAGRAPH_HI]	;@0431C
	mov	byte ptr ds:[DATA_SEGMENT_OVERLAY], dl	;@04320
	lodsw	;@04324
	xor	dx, dx	;@04325
ifndef	IDE
	mov	cx, word ptr ds:[RECORD_IS_32BIT]	;@04327
	mov	word ptr ds:[DATA_RECORD_32BIT], cx	;@0432B
	jcxz	@@1	;@0432F
	xchg	ax, dx	;@04331
	lodsw	;@04332
	xchg	ax, dx	;@04333
endif
@@1:	add	ax, word ptr [bp+SDR_BASE_LOW]	;@04334
	adc	dx, word ptr [bp+SDR_BASE_HIGH]	;@04337
ifndef	IDE
	mov	word ptr ds:[DATA_RECORD_OFFSET+2], dx	;@0433A
endif
	mov	word ptr ds:[DATA_RECORD_OFFSET], ax	;@0433E
	mov	cx, word ptr ds:[RECORD_END]	;@04341
	sub	cx, si	;@04345
	mov	word ptr ds:[DATA_RECORD_LENGTH], cx	;@04347
	push	ds	;@0434B
	pop	es	;@0434C
	mov	di, RECORD_DATA_BUFFER	;@0434D
	shr	cx, 1	;@04350
	rep movsw	;@04352
	rcl	cx, 1	;@04354
	rep movsb	;@04356
	mov	sp, bp	;@04358
	pop	bp	;@0435A
	ret	;@0435B
; LEDATA2: pass 2, LEDATA (A0h): data for the output.
LEDATA2:	call	P2_FLUSH_DATA	;@0435C
	mov	byte ptr ds:[DATA_RECORD_KIND], 0	;@0435F
	sub	bx, bx	;@04364
	add	bl, byte ptr [si]	;@04366
	jge	@@1	;@04368
	inc	si	;@0436A
	sub	bl, 80h	;@0436B
	mov	bh, bl	;@0436E
	mov	bl, byte ptr [si]	;@04370
@@1:	inc	si	;@04372
	cmp	bx, 4000h	;@04373
	jle	DATA_SEGMENT_INDEX	;@04377
; DATA_VIRDEF_SEGMENT: (LEDATA2, LIDATA2) segment index BX above 4000h: the data belongs to
; the external (index - 4000h) of the module's externals table, a virtual segment (VIRDEF); it is
; kept only when that symbol was defined from this module (SY_MODULE = PASS2_MODULE) and goes to
; the symbol's segment at its offset (START_DATA_RECORD); otherwise DATA_RECORD_KIND is set to FFh
; and the record dropped. Indexes up to 4000h go to DATA_SEGMENT_INDEX.
DATA_VIRDEF_SEGMENT:	sub	bx, 4001h	;@04379
	shl	bx, 1	;@0437D
	add	bx, word ptr ds:[MODULE_EXTERN_BASE]	;@0437F
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@04383
	mov	bx, word ptr es:[bx]	;@04387
	push	bx	;@0438A
	and	bx, 3	;@0438B
	shl	bx, 1	;@0438E
	shl	bx, 1	;@04390
	shl	bx, 1	;@04392
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@04394
	pop	bx	;@04398
	mov	ax, word ptr es:[bx+SY_MODULE]	;@04399
	cmp	ax, word ptr ds:[PASS2_MODULE]	;@0439D
	jne	@@2	;@043A1
	mov	ax, word ptr es:[bx+SY_OFFSET]	;@043A3
	mov	bx, word ptr es:[bx]	;@043A7
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], bx	;@043AA
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@043AE
	call	START_DATA_RECORD	;@043B2
@@1:	jmp	LEAVE_REST_OF_RECORD	;@043B5
@@2:	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@043B8
	jmp	@@1	;@043BD
; LIDATA2: pass 2, LIDATA (A2h): iterated data for the output.
LIDATA2:	call	P2_FLUSH_DATA	;@043BF
	mov	byte ptr ds:[DATA_RECORD_KIND], 1	;@043C2
	sub	bx, bx	;@043C7
	add	bl, byte ptr [si]	;@043C9
	jge	@@1	;@043CB
	inc	si	;@043CD
	sub	bl, 80h	;@043CE
	mov	bh, bl	;@043D1
	mov	bl, byte ptr [si]	;@043D3
@@1:	inc	si	;@043D5
	cmp	bx, 4000h	;@043D6
	jle	DATA_SEGMENT_INDEX	;@043DA
	jmp	DATA_VIRDEF_SEGMENT	;@043DC
; DATA_SEGMENT_INDEX: (LEDATA2, LIDATA2) segment index BX: the data goes to its segment entry unless that is absolute, dropped or __GHOST__.
DATA_SEGMENT_INDEX:	dec	bx	;@043DE
	xchg	ax, bx	;@043DF
	mov	ah, size SEGMENT_ENTRY	;@043E0
	mul	ah	;@043E2
	xchg	ax, bx	;@043E4
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]	;@043E5
	mov	word ptr ds:[DATA_SEGMENT_ENTRY], bx	;@043E9
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@043ED
	test	byte ptr es:[bx+SD_ACBP], 0E0h	;@043F1
	je	@@2	;@043F6
	cmp	byte ptr es:[bx+SD_ACBP], 0FFh	;@043F8
	je	@@2	;@043FD
	mov	ax, word ptr es:[bx+SD_CLASS]	;@043FF
	cmp	ax, word ptr ds:[GHOST_NAME]	;@04403
	je	@@2	;@04407
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@04409
endif
	mov	ax, word ptr es:[bx+SG_OFFSET]	;@0440D
	call	START_DATA_RECORD	;@04411
@@1:	jmp	LEAVE_REST_OF_RECORD	;@04414
@@2:	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@04417
	jmp	@@1	;@0441C
ifndef	TC101
; COMPARE_COVERAGE_RECORDS: the sort comparison of the coverage records (COVERAGE_BUFFER_PTR), by CV_SEGMENT: carry when the word at SI is
; below the word at DI, equal keys ordered by address.
COMPARE_COVERAGE_RECORDS:	push	ax	;@0441E
	mov	es, word ptr ds:[COVERAGE_BUFFER_PTR+2]	;@0441F
	mov	ax, word ptr es:[si]	;@04423
	cmp	ax, word ptr es:[di]	;@04426
	je	@@3	;@04429
	jb	@@2	;@0442B
	clc	;@0442D
@@1:	mov	es, word ptr ds:[COVERAGE_INDEX_PTR+2]	;@0442E
	pop	ax	;@04432
	ret	;@04433
@@2:	stc	;@04434
	jmp	@@1	;@04435
@@3:	cmp	si, di	;@04437
	jmp	@@1	;@04439
	ret	;@0443B
endif
CODE_END
	end
