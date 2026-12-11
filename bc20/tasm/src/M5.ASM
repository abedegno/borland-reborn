	.286
	locals
	include	DGROUP.INC
; The DGROUP names this module uses (link-time addresses from M7; see DGROUP.INC).
	extrn	COMDEF_DATA_TYPE:abs, COMDEF_LENGTH:abs, COMPILE_PARAM_TEXTS:abs, DATA_RECORD_SEGMENT:abs, DATA_RECORD_START:abs, DUP_STACK:abs
	extrn	EXTERNAL_INDEX_COUNT:abs, FATAL_ERROR_CODE:abs, FATAL_EXIT_SP:abs, GROUP_INDEX_COUNT:abs, LINNUM_GROUP_INDEX:abs, LISTING_FLAGS:abs
	extrn	LNAMES_INDEX_COUNT:abs, LOCAL_PREFIX:abs, MODE_FLAGS:abs, OBJ_BUFFER_SIZE:abs, OBJ_BUFFER_USED:abs, OBJ_FILE_HANDLE:abs
	extrn	OMF_RECORD_32BIT:abs, OPTION_FLAGS:abs, PENDING_RECORD_END:abs, PENDING_RECORD_KEY:abs, PENDING_RECORD_TYPE:abs, PROC_STACK:abs
	extrn	SEGDEF_CLASS_INDEX:abs, SEGDEF_NAME_INDEX:abs, SEGDEF_SIZE_LOW:abs, SEGMENT_ALIGN_NAMES:abs, SEGMENT_INDEX_COUNT:abs, SEGMENT_STACK:abs
	extrn	SOURCE_FILE_INDEX_COUNT:abs, SOURCE_LINE_NUMBER:abs, STRUCTURE_STACK:abs, TRANSLATOR_TEXT:abs, WARNING_FLAGS:abs
	public	WRITE_DOSSEG
	public	WRITE_TYPEDEF
	public	WRITE_TYPEDEF_2
	public	WRITE_TYPEDEF_3
	public	WRITE_TYPEDEF_5
	public	WRITE_TYPEDEF_6
	public	WRITE_TYPEDEF_7
CODE0	segment byte public 'CODE'
CODE0	ends
DATA	segment byte public 'DATA'
DATA	ends
BSS	segment byte public 'BSS'
BSS	ends
DGROUP	group	DATA,BSS
	public	NEAR_PTR_TYPE
	public	FAR_PTR_TYPE
	public	NEAR32_PTR_TYPE
	public	FAR32_PTR_TYPE
	public	FOR_EACH_MEMBER
	public	PASS_STATE_INIT
	public	OBJ_FILE_INIT
	public	OBJ_FILE_DONE
	public	OBJ_FILE_CLOSE
	public	WRITE_THEADR
	public	WRITE_EMPTY_LNAMES
	public	WRITE_THEADR_TEXT
	public	WRITE_DEBUG_VERSION
	public	WRITE_PASS_SEPARATOR
	public	WRITE_INCLUDELIB
	public	WRITE_DEPENDENCY
	public	WRITE_SOURCE_FILE
	public	WRITE_EXTERNAL_TYPE
	public	WRITE_PUBLIC_TYPE
	public	CLEAR_PENDING_RECORD
	public	WRITE_LINNUM_ENTRY
	public	FLUSH_PENDING_RECORD
	public	WRITE_HEX_BYTES
	public	WRITE_BEGIN_SCOPE
	public	WRITE_END_SCOPE_3
	public	WRITE_LOCALS
	public	WRITE_LOCALS_2
	public	WRITE_LOCALS_3
	public	WRITE_COMPILE_PARAMS
	public	WRITE_TYPEDEF_8
	public	WRITE_RECORD_FIELD
	public	WRITE_STRUC_MEMBER
	public	END_STRUC_MEMBERS
	public	WRITE_GRPDEF
	public	WRITE_GROUP_MEMBER
	public	END_GROUP_RECORD
	public	WRITE_LNAMES_SEGDEF
	public	END_EXTDEF
	public	WRITE_EXTDEF
	public	CLEAR_BEFORE_COMDEF
	public	WRITE_COMDEF
	public	WRITE_EXPDEF
	public	WRITE_PUBDEF
	public	WRITE_LPUBDEF
	public	WRITE_LIDATA_BEGIN
	public	WRITE_LIDATA_REPEAT
	public	WRITE_LIDATA_BYTES
	public	WRITE_LIDATA_ZEROS
	public	END_LIDATA_RECORD
	public	WRITE_LEDATA_BEGIN
	public	LEDATA_PUT_BYTES
	public	WRITE_LEDATA_END
	public	LIDATA_HEADER_SIZES
	public	WRITE_FIXUP
	public	WRITE_MODEND
	extrn	MUL_32_RESULT:near
	extrn	RECLAIM_MEMORY:far
	extrn	SELECT_DISPATCHER:near
	extrn	ALLOC_EXACT:near
	extrn	FREE_BLOCK:near
	extrn	LARGEST_FREE_BLOCK:near
	extrn	HANDLE_ADDRESS:near
	extrn	DOS_CREATE:near
	extrn	DOS_CLOSE:near
	extrn	DOS_WRITE:near
	extrn	NEW_OBJ_NEAR_PTR_TYPE:far
	extrn	NEW_OBJ_FAR_PTR_TYPE:far
	extrn	NEW_OBJ_NEAR32_PTR_TYPE:far
	extrn	NEW_OBJ_FAR32_PTR_TYPE:far
	extrn	OMF_BEGIN_RECORD:near

CODE0	segment byte public 'CODE'
	assume	cs:CODE0
; NEAR_PTR_TYPE, FAR_PTR_TYPE, NEAR32_PTR_TYPE, FAR32_PTR_TYPE: BX = the type index of a pointer
; to the structure AX, made the first time it is asked for.
NEAR_PTR_TYPE:	mov	es, ax	;@03226
	mov	bx, word ptr es:[STRUC_NEAR_PTR_TYPE]	;@03228
	and	bx, bx	;@0322D
	je	@@1	;@0322F
	ret	;@03231
@@1:	mov	bx, word ptr es:[STRUC_TYPE]	;@03232
	push	es	;@03237
	call	far ptr NEW_OBJ_NEAR_PTR_TYPE	;@03238
	pop	es	;@0323D
	mov	word ptr es:[STRUC_NEAR_PTR_TYPE], bx	;@0323E
	ret	;@03243
FAR_PTR_TYPE:	mov	es, ax	;@03244
	mov	bx, word ptr es:[STRUC_FAR_PTR_TYPE]	;@03246
	and	bx, bx	;@0324B
	je	@@1	;@0324D
	ret	;@0324F
@@1:	mov	bx, word ptr es:[STRUC_TYPE]	;@03250
	push	es	;@03255
	call	far ptr NEW_OBJ_FAR_PTR_TYPE	;@03256
	pop	es	;@0325B
	mov	word ptr es:[STRUC_FAR_PTR_TYPE], bx	;@0325C
	ret	;@03261
NEAR32_PTR_TYPE:	mov	es, ax	;@03262
	mov	bx, word ptr es:[STRUC_NEAR32_PTR_TYPE]	;@03264
	and	bx, bx	;@03269
	je	@@1	;@0326B
	ret	;@0326D
@@1:	mov	bx, word ptr es:[STRUC_TYPE]	;@0326E
	push	es	;@03273
	call	far ptr NEW_OBJ_NEAR32_PTR_TYPE	;@03274
	pop	es	;@03279
	mov	word ptr es:[STRUC_NEAR32_PTR_TYPE], bx	;@0327A
	ret	;@0327F
FAR32_PTR_TYPE:	mov	es, ax	;@03280
	mov	bx, word ptr es:[STRUC_FAR32_PTR_TYPE]	;@03282
	and	bx, bx	;@03287
	je	@@1	;@03289
	ret	;@0328B
@@1:	mov	bx, word ptr es:[STRUC_TYPE]	;@0328C
	push	es	;@03291
	call	far ptr NEW_OBJ_FAR32_PTR_TYPE	;@03292
	pop	es	;@03297
	mov	word ptr es:[STRUC_FAR32_PTR_TYPE], bx	;@03298
	ret	;@0329D
; FOR_EACH_MEMBER: walk the data stream of ES, a structure's default-value data entry
; (STRUCD_ITEM; first entry at +0Ch, linked through +2), calling for each entry one handler of the
; five-word table at DS:SI chosen by its kind (+4): kind 2 [SI], 3 [SI+2], 7 [SI+4], 6 [SI+6], 1
; [SI+8]; other kinds are skipped. The registers loaded for the handler depend on the kind. A
; handler returning carry set stops the walk; nested structures are walked by handlers that call
; FOR_EACH_MEMBER again (STRUC_HAS_DATA), not by this routine. Returns AX, DX = the words at +10h
; and +12h of the data entry (its size, as OSEG_SIZE). The tables are parts of
; DATA_VALUE_HANDLERS: SI = 1F9Eh, 1FA8h, 1FB2h, 1FBCh, 1FC6h, 1FD0h, 1FDAh or 1FE4h (every 0Ah
; from 1F9Eh).
FOR_EACH_MEMBER:	push	es	;@0329E
	mov	ax, word ptr es:[DLIST_FIRST]	;@0329F
	jmp	short @@2	;@032A3
@@1:	mov	ax, word ptr es:[OBJ_NEXT]	;@032A5
@@2:	or	ax, ax	;@032A9
	je	@@4	;@032AB
	mov	es, ax	;@032AD
	mov	al, byte ptr es:[OBJ_KIND]	;@032AF
	push	es	;@032B3
	push	si	;@032B4
	cmp	al, 2	;@032B5
	je	@@5	;@032B7
	cmp	al, 3	;@032B9
	je	@@6	;@032BB
	cmp	al, 7	;@032BD
	je	@@7	;@032BF
	cmp	al, 6	;@032C1
	je	@@8	;@032C3
	cmp	al, 1	;@032C5
	je	@@9	;@032C7
	clc	;@032C9
@@3:	pop	si	;@032CA
	pop	es	;@032CB
	jae	@@1	;@032CC
@@4:	pop	es	;@032CE
	mov	ax, word ptr es:[DLIST_SIZE]	;@032CF
	mov	dx, word ptr es:[DLIST_SIZE_HIGH]	;@032D3
	ret	;@032D8
@@5:	mov	bx, word ptr es:[DUP_LOC]	;@032D9
	mov	dx, word ptr es:[DUP_LOC_HIGH]	;@032DE
	mov	ax, word ptr es:[DUP_COUNT]	;@032E3
	mov	cx, word ptr es:[DUP_COUNT_HIGH]	;@032E7
	call	word ptr [si]	;@032EC
	jmp	@@3	;@032EE
@@6:	mov	bx, word ptr es:[DENT_LOC]	;@032F0
	mov	dx, word ptr es:[DENT_LOC_HIGH]	;@032F5
	mov	cx, word ptr es:[DENT_COUNT]	;@032FA
	mov	di, 0Eh	;@032FF
	call	word ptr [si+2]	;@03302
	jmp	@@3	;@03305
@@7:	mov	bx, word ptr es:[DENT_LOC]	;@03307
	mov	dx, word ptr es:[DENT_LOC_HIGH]	;@0330C
	mov	cx, word ptr es:[DENT_COUNT]	;@03311
	call	word ptr [si+4]	;@03316
	jmp	@@3	;@03319
@@8:	mov	cl, byte ptr es:[FIXB_FIRST+FIX_KIND]	;@0331B
	mov	bx, word ptr es:[FIXB_FIRST+FIX_LOC]	;@03320
	mov	dx, word ptr es:[FIXB_FIRST+FIX_LOC_HIGH]	;@03325
	mov	ax, word ptr es:[FIXB_FIRST+FIX_FRAME]	;@0332A
	mov	di, word ptr es:[FIXB_FIRST+FIX_TARGET]	;@0332E
	call	word ptr [si+6]	;@03333
	jmp	@@3	;@03336
@@9:	mov	bx, word ptr es:[STRUC_LOC]	;@03338
	mov	dx, word ptr es:[STRUC_LOC_HIGH]	;@0333D
	call	word ptr [si+8]	;@03342
	jmp	@@3	;@03345
	db	0	; a 0 to an even address: TLINK's fill before a word-aligned segment piece, so likely a boundary of Borland's modules (inferred)	;@03347
; FAR_MUL_32_RESULT_2: a far entry (call and RETF) to MUL_32_RESULT.
FAR_MUL_32_RESULT_2:	call	MUL_32_RESULT	;@03348
	retf	;@0334B
; PASS_STATE_INIT: reset the assembly state for a pass: SEGMENT_STACK, DUP_STACK, PROC_STACK and
; STRUCTURE_STACK cleared and the 59h bytes from SOURCE_LINE_NUMBER to SIMPLIFIED_SEG_DEPTH
; (5152h..51AAh) zeroed (TITLE_LENGTH too, so PASS_START saves it), then MODE_FLAGS 6020h
; (SELECT_DISPATCHER called), LISTING_FLAGS 8Dh, WARNING_FLAGS 0FFF3h and LOCAL_PREFIX "@@" set,
; then the options applied: OPTION_FLAGS 20h (/c) adds LISTING_FLAGS 0C00h, 1000h (/x) adds 10h,
; 8000h (/la) adds 4B0h, 80h (/n) clears 80h, 40h (/r or /e) adds MODE_FLAGS 100h, 200h (/e) adds
; MODE_FLAGS 40h. Nothing is emitted (formerly EMIT_INIT).
PASS_STATE_INIT:	xor	ax, ax	;@0334C
	mov	word ptr ds:[SEGMENT_STACK], ax	;@0334E
	mov	word ptr ds:[DUP_STACK], ax	;@03351
	mov	word ptr ds:[PROC_STACK], ax	;@03354
	mov	word ptr ds:[STRUCTURE_STACK], ax	;@03357
	mov	ax, ss	;@0335A
	mov	es, ax	;@0335C
	mov	di, SOURCE_LINE_NUMBER	;@0335E
	mov	cx, 59h	;@03361
	xor	al, al	;@03364
	rep stosb	;@03366
	mov	word ptr ds:[MODE_FLAGS], 6020h	;@03368
	call	SELECT_DISPATCHER	;@0336E
	mov	word ptr ds:[LISTING_FLAGS], 8Dh	;@03371
	mov	word ptr ds:[WARNING_FLAGS], 0FFF3h	;@03377
	mov	word ptr ds:[LOCAL_PREFIX], 4040h	;@0337D
	test	word ptr ds:[OPTION_FLAGS], 20h	;@03383
	je	@@1	;@03389
	or	word ptr ds:[LISTING_FLAGS], 0C00h	;@0338B
@@1:	test	word ptr ds:[OPTION_FLAGS], 1000h	;@03391
	je	@@2	;@03397
	or	word ptr ds:[LISTING_FLAGS], 10h	;@03399
@@2:	test	word ptr ds:[OPTION_FLAGS], 8000h	;@0339E
	je	@@3	;@033A4
	or	word ptr ds:[LISTING_FLAGS], 4B0h	;@033A6
@@3:	test	word ptr ds:[OPTION_FLAGS], 80h	;@033AC
	je	@@4	;@033B2
	and	word ptr ds:[LISTING_FLAGS], 0FF7Fh	;@033B4
@@4:	test	word ptr ds:[OPTION_FLAGS], 40h	;@033BA
	je	@@5	;@033C0
	or	word ptr ds:[MODE_FLAGS], 100h	;@033C2
@@5:	test	word ptr ds:[OPTION_FLAGS], 200h	;@033C8
	je	@@6	;@033CE
	or	word ptr ds:[MODE_FLAGS], 40h	;@033D0
@@6:	ret	;@033D5
CODE0	ends

C0F9B	segment byte public 'CODE'
	assume	cs:C0F9B
	db	0	; a 0 to an even address: TLINK's fill before a word-aligned segment piece, so likely a boundary of Borland's modules (inferred)	;@13AD9
; OBJ_FILE_INIT: the record buffer's state cleared, BX kept as the translator text, the buffer
; allocated (up to 400h paragraphs, memory reclaimed first if need be; at least 41h), and the
; object file DX created (FATAL_OBJ_WRITE if it cannot be).
OBJ_FILE_INIT:	xor	ax, ax	;@13ADA
	mov	cx, 1Fh	;@13ADC
	push	ss	;@13ADF
	pop	es	;@13AE0
	mov	di, PENDING_RECORD_END	;@13AE1
	rep stosb	;@13AE4
	mov	word ptr ds:[TRANSLATOR_TEXT], bx	;@13AE6
	push	dx	;@13AEA
@@1:	push	cs	;@13AEB
	call	LARGEST_FREE_BLOCK	;@13AEC
	cmp	ax, 400h	;@13AEF
	jae	@@2	;@13AF2
	call	far ptr RECLAIM_MEMORY	;@13AF4
	jae	@@1	;@13AF9
	cmp	ax, 41h	;@13AFB
	jae	@@3	;@13AFE
	mov	ax, 41h	;@13B00
	jmp	short @@3	;@13B03
@@2:	mov	ax, 400h	;@13B05
@@3:	pop	dx	;@13B08
	mov	cx, ax	;@13B09
	push	cs	;@13B0B
	call	ALLOC_EXACT	;@13B0C
	mov	word ptr ds:[PENDING_RECORD_END+2], ax	;@13B0F
	shl	cx, 1	;@13B12
	shl	cx, 1	;@13B14
	shl	cx, 1	;@13B16
	shl	cx, 1	;@13B18
	mov	word ptr ds:[OBJ_BUFFER_SIZE], cx	;@13B1A
	push	cs	;@13B1E
	call	DOS_CREATE	;@13B1F
	jae	@@4	;@13B22
	jmp	FATAL_OBJ_WRITE	;@13B24
@@4:	mov	word ptr ds:[OBJ_FILE_HANDLE], bx	;@13B27
	ret	;@13B2B
; OBJ_FILE_DONE, OBJ_FILE_CLOSE: the record buffer freed and the object file closed; or the
; buffer flushed first.
OBJ_FILE_DONE:	mov	ax, word ptr ds:[PENDING_RECORD_END+2]	;@13B2C
	mov	dx, word ptr ds:[OBJ_BUFFER_SIZE]	;@13B2F
	mov	cl, 4	;@13B33
	shr	dx, cl	;@13B35
	push	cs	;@13B37
	call	FREE_BLOCK	;@13B38
	mov	bx, word ptr ds:[OBJ_FILE_HANDLE]	;@13B3B
	and	bx, bx	;@13B3F
	je	@@1	;@13B41
	push	cs	;@13B43
	call	DOS_CLOSE	;@13B44
	mov	word ptr ds:[OBJ_FILE_HANDLE], 0	;@13B47
@@1:	ret	;@13B4D
OBJ_FILE_CLOSE:	mov	di, word ptr ds:[OBJ_BUFFER_USED]	;@13B4E
	and	di, di	;@13B52
	je	@@1	;@13B54
	mov	es, word ptr ds:[PENDING_RECORD_END+2]	;@13B56
	call	FLUSH_OBJ_BUFFER	;@13B5A
@@1:	call	OBJ_FILE_DONE	;@13B5D
	jb	@@2	;@13B60
	ret	;@13B62
@@2:	jmp	FATAL_OBJ_WRITE	;@13B63
; WRITE_THEADR: the THEADR record of the module's name (handle DX, CL characters), then, through
; END_THEADR, the translator COMENT unless /q.
WRITE_THEADR:	mov	al, 80h	;@13B66
	call	OMF_BEGIN_RECORD	;@13B68
	mov	ax, dx	;@13B6B
	call	OMF_PUT_NAME	;@13B6D
; END_THEADR: the THEADR record ended; unless /q, a COMENT with the text at [502Ch] (the
; "Turbo Assembler" translator record) follows.
END_THEADR:	call	OMF_END_RECORD	;@13B70
	test	word ptr ds:[OPTION_FLAGS], 4	;@13B73
	jne	@@1	;@13B79
	mov	si, word ptr ds:[TRANSLATOR_TEXT]	;@13B7B
	mov	al, byte ptr [si]	;@13B7F
	or	al, al	;@13B81
	je	@@1	;@13B83
	jmp	WRITE_TRANSLATOR	;@13B85
@@1:	ret	;@13B88
; WRITE_EMPTY_LNAMES: an LNAMES record of one empty name (name index 1).
WRITE_EMPTY_LNAMES:	mov	al, 96h	;@13B89
	call	OMF_BEGIN_RECORD	;@13B8B
	xor	al, al	;@13B8E
	stosb	;@13B90
	inc	word ptr ds:[LNAMES_INDEX_COUNT]	;@13B91
	jmp	OMF_END_RECORD	;@13B95
; WRITE_THEADR_TEXT: a THEADR record of the zero-ended name at SI, then, through END_THEADR, the
; translator COMENT unless /q. Used by WRITE_OBJECT_MODULE when there is no module item
; (THEADR_TEXT_PTR).
WRITE_THEADR_TEXT:	mov	al, 80h	;@13B98
	call	OMF_BEGIN_RECORD	;@13B9A
	mov	bx, di	;@13B9D
	inc	di	;@13B9F
@@1:	lodsb	;@13BA0
	or	al, al	;@13BA1
	je	@@2	;@13BA3
	stosb	;@13BA5
	jmp	@@1	;@13BA6
@@2:	mov	ax, di	;@13BA8
	sub	ax, bx	;@13BAA
	dec	ax	;@13BAC
	mov	byte ptr es:[bx], al	;@13BAD
	jmp	END_THEADR	;@13BB0
; WRITE_DEBUG_VERSION, WRITE_PASS_SEPARATOR: COMENT records of class A1h (the debug information's
; style and version) and A2h (the link pass separator).
WRITE_DEBUG_VERSION:	mov	al, 88h	;@13BB2
	call	OMF_BEGIN_RECORD	;@13BB4
	mov	al, 40h	;@13BB7
	stosb	;@13BB9
	mov	al, 0A1h	;@13BBA
	stosb	;@13BBC
	jmp	OMF_END_RECORD	;@13BBD
WRITE_PASS_SEPARATOR:	mov	al, 88h	;@13BC0
	call	OMF_BEGIN_RECORD	;@13BC2
	mov	al, 40h	;@13BC5
	stosb	;@13BC7
	mov	al, 0A2h	;@13BC8
	stosb	;@13BCA
	mov	al, 1	;@13BCB
	stosb	;@13BCD
	jmp	OMF_END_RECORD	;@13BCE
; WRITE_DOSSEG: a COMENT record of class 9Eh (DOSSEG segment order).
WRITE_DOSSEG:	mov	al, 88h	;@13BD1
	call	OMF_BEGIN_RECORD	;@13BD3
	mov	al, 0C0h	;@13BD6
	stosb	;@13BD8
	mov	al, 9Eh	;@13BD9
	stosb	;@13BDB
	jmp	OMF_END_RECORD	;@13BDC
; WRITE_INCLUDELIB: a COMENT record of class 9Fh (a library to search): the library's name (handle
; AX, CL characters) copied without a count byte.
WRITE_INCLUDELIB:	mov	dx, ax	;@13BDF
	mov	al, 88h	;@13BE1
	call	OMF_BEGIN_RECORD	;@13BE3
	mov	al, 0C0h	;@13BE6
	stosb	;@13BE8
	mov	al, 9Fh	;@13BE9
	stosb	;@13BEB
	mov	ax, dx	;@13BEC
	xor	ch, ch	;@13BEE
	push	es	;@13BF0
	push	di	;@13BF1
	push	cs	;@13BF2
	call	HANDLE_ADDRESS	;@13BF3
	mov	si, di	;@13BF6
	mov	ax, es	;@13BF8
	mov	ds, ax	;@13BFA
	pop	di	;@13BFC
	pop	es	;@13BFD
	rep movsb	;@13BFE
	mov	ax, ss	;@13C00
	mov	ds, ax	;@13C02
	jmp	OMF_END_RECORD	;@13C04
; WRITE_DEPENDENCY: a COMENT of class E9h for MAKE's dependency checks: a source file's time BX,
; date DX and name (handle AX, CL characters); with CL 0 an empty E9h, which ends the list.
; Nothing is written with /q.
WRITE_DEPENDENCY:	test	word ptr ds:[OPTION_FLAGS], 4	;@13C07
	jne	@@2	;@13C0D
	push	ax	;@13C0F
	mov	al, 88h	;@13C10
	call	OMF_BEGIN_RECORD	;@13C12
	mov	al, 40h	;@13C15
	stosb	;@13C17
	mov	al, 0E9h	;@13C18
	stosb	;@13C1A
	pop	ax	;@13C1B
	and	cl, cl	;@13C1C
	je	@@1	;@13C1E
	push	ax	;@13C20
	mov	ax, bx	;@13C21
	stosw	;@13C23
	mov	ax, dx	;@13C24
	stosw	;@13C26
	pop	ax	;@13C27
	call	OMF_PUT_NAME	;@13C28
@@1:	jmp	OMF_END_RECORD	;@13C2B
@@2:	ret	;@13C2E
; WRITE_SOURCE_FILE, WRITE_EXTERNAL_TYPE, WRITE_PUBLIC_TYPE, END_STRUC_MEMBERS,
; WRITE_BEGIN_SCOPE, WRITE_COMPILE_PARAMS: Turbo Debugger's COMENT records: class E8h (a source
; file), E0h (an external's type), E1h (a public's type), E2h (a structure member), E5h (a scope
; begins), EAh (the compile parameters).
WRITE_SOURCE_FILE:	push	ax	;@13C2F
	mov	al, 88h	;@13C30
	call	OMF_BEGIN_RECORD	;@13C32
	mov	al, 40h	;@13C35
	stosb	;@13C37
	mov	al, 0E8h	;@13C38
	stosb	;@13C3A
	mov	ax, bp	;@13C3B
	call	OMF_PUT_INDEX	;@13C3D
	pop	ax	;@13C40
	and	bp, bp	;@13C41
	jne	@@1	;@13C43
	call	OMF_PUT_NAME	;@13C45
	mov	ax, bx	;@13C48
	stosw	;@13C4A
	mov	ax, dx	;@13C4B
	stosw	;@13C4D
	call	OMF_END_RECORD	;@13C4E
	inc	word ptr ds:[SOURCE_FILE_INDEX_COUNT]	;@13C51
	mov	ax, word ptr ds:[SOURCE_FILE_INDEX_COUNT]	;@13C55
	ret	;@13C58
@@1:	call	OMF_END_RECORD	;@13C59
	mov	ax, bp	;@13C5C
	ret	;@13C5E
WRITE_EXTERNAL_TYPE:	mov	dx, ax	;@13C5F
	mov	al, 88h	;@13C61
	call	OMF_BEGIN_RECORD	;@13C63
	mov	al, 40h	;@13C66
	stosb	;@13C68
	mov	al, 0E0h	;@13C69
	stosb	;@13C6B
	mov	ax, dx	;@13C6C
	and	ah, 0Fh	;@13C6E
	call	OMF_PUT_INDEX	;@13C71
	jmp	OMF_END_RECORD	;@13C74
WRITE_PUBLIC_TYPE:	mov	dx, ax	;@13C77
	mov	al, 88h	;@13C79
	call	OMF_BEGIN_RECORD	;@13C7B
	mov	al, 40h	;@13C7E
	stosb	;@13C80
	mov	al, 0E1h	;@13C81
	stosb	;@13C83
	mov	ax, dx	;@13C84
	and	ah, 0Fh	;@13C86
	call	OMF_PUT_INDEX	;@13C89
	xor	al, al	;@13C8C
	test	dh, 40h	;@13C8E
	je	@@1	;@13C91
	mov	al, 28h	;@13C93
@@1:	stosb	;@13C95
	jmp	OMF_END_RECORD	;@13C96
; CLEAR_PENDING_RECORD: forget the object record being built ([PENDING_RECORD_TYPE] = 0).
CLEAR_PENDING_RECORD:	mov	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@13C99
	ret	;@13C9E
; WRITE_LINNUM_ENTRY: one line-number entry (line AX+1, offset BX:DX) for segment index SI and
; group index DI (0 for none), added to the pending LINNUM record when it is for the same segment
; and group, else in a new one.
WRITE_LINNUM_ENTRY:	inc	ax	;@13C9F
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@13CA0
	je	WRITE_LINNUM_3	;@13CA5
	cmp	si, word ptr ds:[PENDING_RECORD_KEY]	;@13CA7
	jne	WRITE_LINNUM_2	;@13CAB
	cmp	di, word ptr ds:[LINNUM_GROUP_INDEX]	;@13CAD
	jne	WRITE_LINNUM_2	;@13CB1
; LINNUM_APPEND_ENTRY: add the line entry AX, BX (BX:DX with DX not 0) to the pending LINNUM
; record: 4 bytes in a 94h record, or 6 bytes in a 95h record when DX is not 0; a record of the
; other kind, or one with no room left, is flushed and a new one begun (WRITE_LINNUM_2,
; WRITE_LINNUM). On the 32-bit full-record path DI was already overwritten by the LES, so the new
; record gets a wrong group index (an original bug). (formerly LINNUM_ENTRY_32).
LINNUM_APPEND_ENTRY:	mov	cx, word ptr ds:[OBJ_BUFFER_USED]	;@13CB3
	and	dx, dx	;@13CB7
	je	@@1	;@13CB9
	test	byte ptr ds:[PENDING_RECORD_TYPE], 1	;@13CBB
	je	WRITE_LINNUM_2	;@13CC0
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@13CC2
	add	cx, 3FAh	;@13CC6
	cmp	di, cx	;@13CCA
	ja	WRITE_LINNUM_2	;@13CCC
	stosw	;@13CCE
	mov	ax, bx	;@13CCF
	stosw	;@13CD1
	mov	ax, dx	;@13CD2
	stosw	;@13CD4
	mov	word ptr ds:[PENDING_RECORD_END], di	;@13CD5
	ret	;@13CD9
@@1:	test	byte ptr ds:[PENDING_RECORD_TYPE], 1	;@13CDA
	jne	WRITE_LINNUM_2	;@13CDF
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@13CE1
	add	cx, 3FCh	;@13CE5
	cmp	di, cx	;@13CE9
	ja	WRITE_LINNUM	;@13CEB
	stosw	;@13CED
	mov	ax, bx	;@13CEE
	stosw	;@13CF0
	mov	word ptr ds:[PENDING_RECORD_END], di	;@13CF1
	ret	;@13CF5
; WRITE_LINNUM: the pending LINNUM record is full: DI reloaded with its group index
; (LINNUM_GROUP_INDEX), the record flushed and a new one begun for the same segment and group
; (WRITE_LINNUM_2, WRITE_LINNUM_3).
WRITE_LINNUM:	mov	di, word ptr ds:[LINNUM_GROUP_INDEX]	;@13CF6
; WRITE_LINNUM_2: the pending record flushed, then a new LINNUM record begun (WRITE_LINNUM_3).
WRITE_LINNUM_2:	push	ax	;@13CFA
	push	di	;@13CFB
	call	FLUSH_PENDING_RECORD	;@13CFC
	pop	di	;@13CFF
	pop	ax	;@13D00
; WRITE_LINNUM_3: a new LINNUM record (95h when DX is not 0) for group DI, segment SI, kept as the
; pending record, with its first entry.
WRITE_LINNUM_3:	mov	word ptr ds:[PENDING_RECORD_KEY], si	;@13D01
	mov	word ptr ds:[LINNUM_GROUP_INDEX], di	;@13D05
	push	ax	;@13D09
	mov	al, 94h	;@13D0A
	and	dx, dx	;@13D0C
	je	@@1	;@13D0E
	or	al, 1	;@13D10
@@1:	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@13D12
	call	OMF_BEGIN_RECORD	;@13D15
	mov	ax, word ptr ds:[LINNUM_GROUP_INDEX]	;@13D18
	call	OMF_PUT_INDEX	;@13D1B
	mov	ax, si	;@13D1E
	call	OMF_PUT_INDEX	;@13D20
	mov	word ptr ds:[PENDING_RECORD_END], di	;@13D23
	pop	ax	;@13D27
	jmp	LINNUM_APPEND_ENTRY	;@13D28
; FLUSH_PENDING_RECORD: the object record being built, if any (PENDING_RECORD_TYPE not 0), ended
; at PENDING_RECORD_END (OMF_END_RECORD). PENDING_RECORD_TYPE is left set; callers clear it
; (CLEAR_PENDING_RECORD) or begin a new record.
FLUSH_PENDING_RECORD:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@13D2A
	je	@@1	;@13D2F
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@13D31
	jmp	OMF_END_RECORD	;@13D35
@@1:	ret	;@13D38
; WRITE_HEX_BYTES, HEX_DIGIT: the hex text (handle AX, CL digits) added as CL/2 bytes to the
; pending record, which is begun as a COMENT (88h, attribute 40h, the class byte coming from the
; text) when none is pending; the record is left open. With CL below 2, HEX_BYTES_SETUP returns
; with CX 0 and nothing set up, and the LOOP then runs 65536 times (an original bug, harmless if
; ?DEBUG C text always has digits). HEX_DIGIT: AL = the value of the hex digit at DS:SI (upper or
; lower case), SI advanced.
WRITE_HEX_BYTES:	call	HEX_BYTES_SETUP	;@13D39
@@1:	call	HEX_DIGIT	;@13D3C
	shl	al, 1	;@13D3F
	shl	al, 1	;@13D41
	shl	al, 1	;@13D43
	shl	al, 1	;@13D45
	mov	ah, al	;@13D47
	call	HEX_DIGIT	;@13D49
	or	al, ah	;@13D4C
	stosb	;@13D4E
	loop	@@1	;@13D4F
	mov	ax, ss	;@13D51
	mov	ds, ax	;@13D53
	mov	word ptr ds:[PENDING_RECORD_END], di	;@13D55
	ret	;@13D59
HEX_DIGIT:	lodsb	;@13D5A
	cmp	al, 39h	;@13D5B
	ja	@@1	;@13D5D
	sub	al, 30h	;@13D5F
	ret	;@13D61
@@1:	cmp	al, 61h	;@13D62
	jb	@@2	;@13D64
	sub	al, 20h	;@13D66
@@2:	sub	al, 37h	;@13D68
	ret	;@13D6A
; HEX_BYTES_SETUP: WRITE_HEX_BYTES's setup: CX = CL/2 (returns at once when 0), the pending record
; (a COMENT 88h with attribute 40h begun when none is pending) at ES:DI, and DS:SI = the hex text
; of the handle AX (formerly HEX_TO_RECORD).
HEX_BYTES_SETUP:	xor	ch, ch	;@13D6B
	shr	cx, 1	;@13D6D
	jcxz	@@2	;@13D6F
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@13D71
	je	@@3	;@13D76
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@13D78
@@1:	push	es	;@13D7C
	push	di	;@13D7D
	push	cs	;@13D7E
	call	HANDLE_ADDRESS	;@13D7F
	mov	si, di	;@13D82
	mov	ax, es	;@13D84
	mov	ds, ax	;@13D86
	pop	di	;@13D88
	pop	es	;@13D89
@@2:	ret	;@13D8A
@@3:	push	ax	;@13D8B
	push	cx	;@13D8C
	mov	al, 88h	;@13D8D
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@13D8F
	call	OMF_BEGIN_RECORD	;@13D92
	mov	al, 40h	;@13D95
	stosb	;@13D97
	pop	cx	;@13D98
	pop	ax	;@13D99
	jmp	@@1	;@13D9A
; WRITE_BEGIN_SCOPE: Turbo Debugger's COMENT of class E5h, a scope begins: the index AX and the
; offset BX:DX
; (class F5h for a 32-bit offset).
WRITE_BEGIN_SCOPE:	mov	cx, ax	;@13D9C
	mov	al, 88h	;@13D9E
	call	OMF_BEGIN_RECORD	;@13DA0
	mov	al, 40h	;@13DA3
	stosb	;@13DA5
	mov	al, 0E5h	;@13DA6
	and	dx, dx	;@13DA8
	je	@@1	;@13DAA
	or	al, 10h	;@13DAC
@@1:	stosb	;@13DAE
	mov	ax, cx	;@13DAF
	call	OMF_PUT_INDEX	;@13DB1
; SCOPE_PUT_OFFSET: the shared tail of the scope records (E5h from WRITE_BEGIN_SCOPE, E7h from
; WRITE_END_SCOPE_3): the offset BX, and DX when it is not 0, stored, and the record ended
; (formerly WRITE_END_SCOPE).
SCOPE_PUT_OFFSET:	mov	ax, bx	;@13DB4
	stosw	;@13DB6
	mov	ax, dx	;@13DB7
; WRITE_END_SCOPE_2: the high offset word AX stored when it is not 0, and the record ended.
WRITE_END_SCOPE_2:	and	ax, ax	;@13DB9
	je	@@1	;@13DBB
	stosw	;@13DBD
@@1:	jmp	OMF_END_RECORD	;@13DBE
; WRITE_END_SCOPE_3: Turbo Debugger's COMENT of class E7h (F7h for a 32-bit offset), a scope ends at
; BX:DX.
WRITE_END_SCOPE_3:	mov	al, 88h	;@13DC1
	call	OMF_BEGIN_RECORD	;@13DC3
	mov	al, 40h	;@13DC6
	stosb	;@13DC8
	mov	al, 0E7h	;@13DC9
	and	dx, dx	;@13DCB
	je	@@1	;@13DCD
	or	al, 10h	;@13DCF
@@1:	stosb	;@13DD1
	jmp	SCOPE_PUT_OFFSET	;@13DD2
; WRITE_LOCALS: Turbo Debugger's COMENT of class E6h (F6h when DX is not 0), a symbol with an
; address: the name (handle AX, CL characters), the type BP (low 12 bits), a byte 28h when BP has
; 1000h set (else 0), the group index DI (0 for none), the segment index SI and the offset BX (and
; DX when not 0).
WRITE_LOCALS:	push	di	;@13DD4
	push	ax	;@13DD5
	mov	al, 88h	;@13DD6
	call	OMF_BEGIN_RECORD	;@13DD8
	mov	al, 40h	;@13DDB
	stosb	;@13DDD
	mov	al, 0E6h	;@13DDE
	and	dx, dx	;@13DE0
	je	@@1	;@13DE2
	or	al, 10h	;@13DE4
@@1:	stosb	;@13DE6
	pop	ax	;@13DE7
	call	OMF_PUT_NAME	;@13DE8
	mov	ax, bp	;@13DEB
	and	ah, 0Fh	;@13DED
	call	OMF_PUT_INDEX	;@13DF0
	xor	al, al	;@13DF3
	test	bp, 1000h	;@13DF5
	je	@@2	;@13DF9
	mov	al, 28h	;@13DFB
@@2:	stosb	;@13DFD
	pop	ax	;@13DFE
	call	OMF_PUT_INDEX	;@13DFF
	mov	ax, si	;@13E02
	call	OMF_PUT_INDEX	;@13E04
	mov	ax, bx	;@13E07
	stosw	;@13E09
	mov	ax, dx	;@13E0A
	and	ax, ax	;@13E0C
	je	@@3	;@13E0E
	stosw	;@13E10
@@3:	jmp	OMF_END_RECORD	;@13E11
; WRITE_LOCALS_2: Turbo Debugger's COMENT of class E6h, a local symbol: the name AX, the type BP,
; class 2
; and the word BX (a stack offset, inferred).
WRITE_LOCALS_2:	push	ax	;@13E14
	mov	al, 88h	;@13E15
	call	OMF_BEGIN_RECORD	;@13E17
	mov	al, 40h	;@13E1A
	stosb	;@13E1C
	mov	al, 0E6h	;@13E1D
	stosb	;@13E1F
	pop	ax	;@13E20
	call	OMF_PUT_NAME	;@13E21
	mov	ax, bp	;@13E24
	and	ah, 0Fh	;@13E26
	call	OMF_PUT_INDEX	;@13E29
	mov	al, 2	;@13E2C
	stosb	;@13E2E
	mov	ax, bx	;@13E2F
	stosw	;@13E31
	jmp	OMF_END_RECORD	;@13E32
; WRITE_LOCALS_3: Turbo Debugger's COMENT of class E6h, a structure's or record's name
; (NOTE_STRUC_DEBUG_NAME: through entry 8 of the debug entry stream, or an object item of kind
; 16h): the name AX, the type BP and class 7.
WRITE_LOCALS_3:	push	ax	;@13E35
	mov	al, 88h	;@13E36
	call	OMF_BEGIN_RECORD	;@13E38
	mov	al, 40h	;@13E3B
	stosb	;@13E3D
	mov	al, 0E6h	;@13E3E
	stosb	;@13E40
	pop	ax	;@13E41
	call	OMF_PUT_NAME	;@13E42
	mov	ax, bp	;@13E45
	and	ah, 0Fh	;@13E47
	call	OMF_PUT_INDEX	;@13E4A
	mov	al, 7	;@13E4D
	stosb	;@13E4F
	jmp	OMF_END_RECORD	;@13E50
; WRITE_COMPILE_PARAMS: Turbo Debugger's COMENT of class EAh (compile parameters), then seven COMENT
; E3h
; records, types 18h to 1Eh, from COMPILE_PARAM_TEXTS.
WRITE_COMPILE_PARAMS:	mov	al, 88h	;@13E53
	call	OMF_BEGIN_RECORD	;@13E55
	mov	al, 40h	;@13E58
	stosb	;@13E5A
	mov	al, 0EAh	;@13E5B
	stosb	;@13E5D
	mov	ax, 4	;@13E5E
	stosw	;@13E61
	call	OMF_END_RECORD	;@13E62
	xor	bx, bx	;@13E65
@@1:	mov	al, 88h	;@13E67
	call	OMF_BEGIN_RECORD	;@13E69
	mov	al, 40h	;@13E6C
	stosb	;@13E6E
	mov	al, 0E3h	;@13E6F
	stosb	;@13E71
	mov	ax, bx	;@13E72
	add	ax, 18h	;@13E74
	call	OMF_PUT_INDEX	;@13E77
	push	bx	;@13E7A
	shl	bx, 1	;@13E7B
	shl	bx, 1	;@13E7D
	mov	si, word ptr [bx+COMPILE_PARAM_TEXTS]	;@13E7F
	mov	cx, word ptr [bx+COMPILE_PARAM_TEXTS+2]	;@13E83
	rep movsb	;@13E87
	call	OMF_END_RECORD	;@13E89
	pop	bx	;@13E8C
	inc	bx	;@13E8D
	cmp	bx, 7	;@13E8E
	jne	@@1	;@13E91
	ret	;@13E93
; WRITE_TYPEDEF: Turbo Debugger's COMENT E3h type: the index BP, the name (handle AX, CL
; characters), the word BX, code 20h (a structure or record, item kind 19h) and the word DX.
; Called through SI by OBJ_WRITE_DEBUG, which loads this routine's offset,
; after the type's member records (WRITE_RECORD_FIELD, WRITE_STRUC_MEMBER, WRITE_STRUCT_MEMBER);
; WRITE_TYPEDEF_2 to _8 write the other kinds.
WRITE_TYPEDEF:	push	ax	;@13E94
	mov	al, 88h	;@13E95
	call	OMF_BEGIN_RECORD	;@13E97
	mov	al, 40h	;@13E9A
	stosb	;@13E9C
	mov	al, 0E3h	;@13E9D
	stosb	;@13E9F
	mov	ax, bp	;@13EA0
	call	OMF_PUT_INDEX	;@13EA2
	pop	ax	;@13EA5
	call	OMF_PUT_NAME	;@13EA6
	mov	ax, bx	;@13EA9
	stosw	;@13EAB
	mov	al, 20h	;@13EAC
	stosb	;@13EAE
	mov	ax, dx	;@13EAF
	stosw	;@13EB1
	jmp	OMF_END_RECORD	;@13EB2
; WRITE_TYPEDEF_2: a COMENT E3h type: the index BP, the name AX, the word BX, code 21h and the word
; DX (a union, item kind 1Ah). Called by OBJ_WRITE_DEBUG (M4) through SI, which it loads with this
; routine's offset by item kind, as WRITE_TYPEDEF_3 to _7 with theirs; this is a compare chain on
; the kind, not a table.
WRITE_TYPEDEF_2:	push	ax	;@13EB5
	mov	al, 88h	;@13EB6
	call	OMF_BEGIN_RECORD	;@13EB8
	mov	al, 40h	;@13EBB
	stosb	;@13EBD
	mov	al, 0E3h	;@13EBE
	stosb	;@13EC0
	mov	ax, bp	;@13EC1
	call	OMF_PUT_INDEX	;@13EC3
	pop	ax	;@13EC6
	call	OMF_PUT_NAME	;@13EC7
	mov	ax, bx	;@13ECA
	stosw	;@13ECC
	mov	al, 21h	;@13ECD
	stosb	;@13ECF
	mov	ax, dx	;@13ED0
	stosw	;@13ED2
	jmp	OMF_END_RECORD	;@13ED3
; WRITE_TYPEDEF_3: a COMENT E3h type: index BP, size 2, code 15h, of the type BX (a near pointer,
; item kind 1Bh; called through SI by OBJ_WRITE_DEBUG at 4526h).
WRITE_TYPEDEF_3:	mov	al, 88h	;@13ED6
	call	OMF_BEGIN_RECORD	;@13ED8
	mov	al, 40h	;@13EDB
	stosb	;@13EDD
	mov	al, 0E3h	;@13EDE
	stosb	;@13EE0
	mov	ax, bp	;@13EE1
	call	OMF_PUT_INDEX	;@13EE3
	xor	al, al	;@13EE6
	stosb	;@13EE8
	mov	ax, 2	;@13EE9
	stosw	;@13EEC
	mov	al, 15h	;@13EED
	stosb	;@13EEF
	mov	ax, bx	;@13EF0
; WRITE_TYPEDEF_4: the type index BX (low 12 bits) and a zero byte stored, and the type record
; ended.
WRITE_TYPEDEF_4:	and	ah, 0Fh	;@13EF2
	call	OMF_PUT_INDEX	;@13EF5
	xor	al, al	;@13EF8
	stosb	;@13EFA
	jmp	OMF_END_RECORD	;@13EFB
; WRITE_TYPEDEF_5: a COMENT E3h type: index BP, size 4, code 16h, of the type BX (a far pointer,
; item kind 1Ch; called through SI by OBJ_WRITE_DEBUG at 454Eh).
WRITE_TYPEDEF_5:	mov	al, 88h	;@13EFE
	call	OMF_BEGIN_RECORD	;@13F00
	mov	al, 40h	;@13F03
	stosb	;@13F05
	mov	al, 0E3h	;@13F06
	stosb	;@13F08
	mov	ax, bp	;@13F09
	call	OMF_PUT_INDEX	;@13F0B
	xor	al, al	;@13F0E
	stosb	;@13F10
	mov	ax, 4	;@13F11
	stosw	;@13F14
	mov	al, 16h	;@13F15
	stosb	;@13F17
	mov	ax, bx	;@13F18
	and	ah, 0Fh	;@13F1A
	call	OMF_PUT_INDEX	;@13F1D
	xor	al, al	;@13F20
	stosb	;@13F22
	jmp	OMF_END_RECORD	;@13F23
; WRITE_TYPEDEF_6: a COMENT E3h type: index BP, size 4, code 18h, of the type BX (a 32-bit near
; pointer, NEW_OBJ_NEAR32_PTR_TYPE's item kind 1Dh; called through SI by OBJ_WRITE_DEBUG at 4576h).
WRITE_TYPEDEF_6:	mov	al, 88h	;@13F26
	call	OMF_BEGIN_RECORD	;@13F28
	mov	al, 40h	;@13F2B
	stosb	;@13F2D
	mov	al, 0E3h	;@13F2E
	stosb	;@13F30
	mov	ax, bp	;@13F31
	call	OMF_PUT_INDEX	;@13F33
	xor	al, al	;@13F36
	stosb	;@13F38
	mov	ax, 4	;@13F39
	stosw	;@13F3C
	mov	al, 18h	;@13F3D
	stosb	;@13F3F
	mov	ax, bx	;@13F40
	and	ah, 0Fh	;@13F42
	call	OMF_PUT_INDEX	;@13F45
	xor	al, al	;@13F48
	stosb	;@13F4A
	jmp	OMF_END_RECORD	;@13F4B
; WRITE_TYPEDEF_7: a COMENT E3h type: index BP, size 6, code 19h, of the type BX (a 48-bit pointer,
; item kind 1Eh; called through SI by OBJ_WRITE_DEBUG at 459Eh).
WRITE_TYPEDEF_7:	mov	al, 88h	;@13F4E
	call	OMF_BEGIN_RECORD	;@13F50
	mov	al, 40h	;@13F53
	stosb	;@13F55
	mov	al, 0E3h	;@13F56
	stosb	;@13F58
	mov	ax, bp	;@13F59
	call	OMF_PUT_INDEX	;@13F5B
	xor	al, al	;@13F5E
	stosb	;@13F60
	mov	ax, 6	;@13F61
	stosw	;@13F64
	mov	al, 19h	;@13F65
	stosb	;@13F67
	mov	ax, bx	;@13F68
	and	ah, 0Fh	;@13F6A
	call	OMF_PUT_INDEX	;@13F6D
	xor	al, al	;@13F70
	stosb	;@13F72
	jmp	OMF_END_RECORD	;@13F73
; WRITE_TYPEDEF_8: a COMENT E3h type: index BP, size AX, code 1Ah with the type BX, or 1Bh with DX
; and
; the type BX when DX is not 0 (an array type, inferred).
WRITE_TYPEDEF_8:	push	ax	;@13F76
	mov	al, 88h	;@13F77
	call	OMF_BEGIN_RECORD	;@13F79
	mov	al, 40h	;@13F7C
	stosb	;@13F7E
	mov	al, 0E3h	;@13F7F
	stosb	;@13F81
	mov	ax, bp	;@13F82
	call	OMF_PUT_INDEX	;@13F84
	xor	al, al	;@13F87
	stosb	;@13F89
	pop	ax	;@13F8A
	stosw	;@13F8B
	and	dx, dx	;@13F8C
	jne	@@1	;@13F8E
	mov	al, 1Ah	;@13F90
	stosb	;@13F92
	mov	ax, bx	;@13F93
	and	ah, 0Fh	;@13F95
	call	OMF_PUT_INDEX	;@13F98
	jmp	OMF_END_RECORD	;@13F9B
@@1:	mov	al, 1Bh	;@13F9E
	stosb	;@13FA0
	mov	ax, dx	;@13FA1
	stosw	;@13FA3
	mov	ax, bx	;@13FA4
	and	ah, 0Fh	;@13FA6
	call	OMF_PUT_INDEX	;@13FA9
	jmp	OMF_END_RECORD	;@13FAC
; WRITE_RECORD_FIELD, WRITE_STRUC_MEMBER: a record's field, or a structure's member, in the
; structure-member records being built (COMENT E2h).
WRITE_RECORD_FIELD:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@13FAF
	je	@@3	;@13FB4
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@13FB6
	mov	si, word ptr ds:[OBJ_BUFFER_USED]	;@13FBA
	xor	ch, ch	;@13FBE
	sub	si, cx	;@13FC0
	add	si, 3FCh	;@13FC2
	cmp	di, si	;@13FC6
	ja	@@2	;@13FC8
	push	ax	;@13FCA
	mov	al, bl	;@13FCB
	mov	word ptr ds:[PENDING_RECORD_KEY], di	;@13FCD
	stosb	;@13FD1
	pop	ax	;@13FD2
	call	OMF_PUT_NAME	;@13FD3
	mov	ax, bp	;@13FD6
	and	ah, 0Fh	;@13FD8
	call	OMF_PUT_INDEX	;@13FDB
	mov	word ptr ds:[PENDING_RECORD_END], di	;@13FDE
	ret	;@13FE2
@@2:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@13FE3
	push	ax	;@13FE7
	push	cx	;@13FE8
	call	OMF_END_RECORD	;@13FE9
	pop	cx	;@13FEC
	pop	ax	;@13FED
@@3:	push	ax	;@13FEE
	mov	al, 88h	;@13FEF
	call	OMF_BEGIN_RECORD	;@13FF1
	mov	al, 40h	;@13FF4
	stosb	;@13FF6
	mov	al, 0E2h	;@13FF7
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@13FF9
	stosb	;@13FFC
	pop	ax	;@13FFD
	mov	word ptr ds:[PENDING_RECORD_END], di	;@13FFE
	jmp	@@1	;@14002
WRITE_STRUC_MEMBER:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14004
	je	@@3	;@14009
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@1400B
	mov	si, word ptr ds:[OBJ_BUFFER_USED]	;@1400F
	xor	ch, ch	;@14013
	sub	si, cx	;@14015
	add	si, 3F6h	;@14017
	cmp	di, si	;@1401B
	ja	@@2	;@1401D
	push	ax	;@1401F
	mov	al, 40h	;@14020
	stosb	;@14022
	mov	ax, bx	;@14023
	stosw	;@14025
	mov	ax, dx	;@14026
	stosw	;@14028
	mov	word ptr ds:[PENDING_RECORD_KEY], di	;@14029
	xor	al, al	;@1402D
	stosb	;@1402F
	pop	ax	;@14030
	call	OMF_PUT_NAME	;@14031
	mov	ax, bp	;@14034
	and	ah, 0Fh	;@14036
	call	OMF_PUT_INDEX	;@14039
	mov	word ptr ds:[PENDING_RECORD_END], di	;@1403C
	ret	;@14040
@@2:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14041
	push	ax	;@14045
	push	cx	;@14046
	call	OMF_END_RECORD	;@14047
	pop	cx	;@1404A
	pop	ax	;@1404B
@@3:	push	ax	;@1404C
	mov	al, 88h	;@1404D
	call	OMF_BEGIN_RECORD	;@1404F
	mov	al, 40h	;@14052
	stosb	;@14054
	mov	al, 0E2h	;@14055
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@14057
	stosb	;@1405A
	pop	ax	;@1405B
	mov	word ptr ds:[PENDING_RECORD_END], di	;@1405C
	jmp	@@1	;@14060
; END_STRUC_MEMBERS: the pending structure-member record (COMENT E2h) ended, its last member
; marked (80h on the flag byte at PENDING_RECORD_KEY); an empty one is begun first when none is
; pending (formerly WRITE_STRUCT_MEMBER).
END_STRUC_MEMBERS:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14062
	je	@@2	;@14067
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14069
	mov	si, word ptr ds:[PENDING_RECORD_KEY]	;@1406D
	or	byte ptr es:[si], 80h	;@14071
	jmp	OMF_END_RECORD	;@14075
@@2:	mov	al, 88h	;@14078
	call	OMF_BEGIN_RECORD	;@1407A
	mov	al, 40h	;@1407D
	stosb	;@1407F
	mov	al, 0E2h	;@14080
	stosb	;@14082
	mov	word ptr ds:[PENDING_RECORD_KEY], di	;@14083
	mov	al, 40h	;@14087
	stosb	;@14089
	xor	ax, ax	;@1408A
	stosw	;@1408C
	stosw	;@1408D
	mov	word ptr ds:[PENDING_RECORD_END], di	;@1408E
	jmp	@@1	;@14092
; WRITE_GRPDEF, WRITE_GROUP_MEMBER: a group's name (LNAMES) and its GRPDEF record, and each
; segment in it.
WRITE_GRPDEF:	push	ax	;@14094
	mov	al, 96h	;@14095
	call	OMF_BEGIN_RECORD	;@14097
	pop	ax	;@1409A
	call	OMF_PUT_NAME	;@1409B
	inc	word ptr ds:[LNAMES_INDEX_COUNT]	;@1409E
	call	OMF_END_RECORD	;@140A2
	mov	al, 9Ah	;@140A5
	call	OMF_BEGIN_RECORD	;@140A7
	mov	ax, word ptr ds:[LNAMES_INDEX_COUNT]	;@140AA
	call	OMF_PUT_INDEX	;@140AD
	mov	word ptr ds:[PENDING_RECORD_END], di	;@140B0
	inc	word ptr ds:[GROUP_INDEX_COUNT]	;@140B4
	mov	ax, word ptr ds:[GROUP_INDEX_COUNT]	;@140B8
	ret	;@140BB
WRITE_GROUP_MEMBER:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@140BC
	mov	cx, ax	;@140C0
	mov	al, 0FFh	;@140C2
	stosb	;@140C4
	mov	ax, cx	;@140C5
	call	OMF_PUT_INDEX	;@140C7
	mov	word ptr ds:[PENDING_RECORD_END], di	;@140CA
	ret	;@140CE
; END_GROUP_RECORD: the GRPDEF record ended.
END_GROUP_RECORD:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@140CF
	jmp	OMF_END_RECORD	;@140D3
; WRITE_LNAMES_SEGDEF: a segment's LNAMES record (its name, handle AX, CL characters, and its
; class, handle SI, DH characters; DH 0 gives class name index 1, the empty name), then its SEGDEF
; record; returns AX = the segment's index (SEGMENT_INDEX_COUNT). DL is the ACBP byte and DI:BP
; the size (DI low): 99h with a 32-bit length when BP is not 0, except a size of exactly 10000h,
; which sets the B bit in a 98h record. An absolute segment (alignment 0) gets the frame BX and
; offset 0 and never an access byte. For other segments with /op (OPTION_FLAGS 100h), ACBP bit 0
; is cleared, and BL is added as an access byte when it has 4 set (the 4 is cleared for a USE16
; segment). The overlay name index is 1. Called by OBJ_WRITE_SEGMENT (formerly
; WRITE_SEGMENT_LNAMES).
WRITE_LNAMES_SEGDEF:	mov	word ptr ds:[SEGDEF_SIZE_LOW], di	;@140D6
	push	ax	;@140DA
	mov	al, 96h	;@140DB
	call	OMF_BEGIN_RECORD	;@140DD
	pop	ax	;@140E0
	call	OMF_PUT_NAME	;@140E1
	inc	word ptr ds:[LNAMES_INDEX_COUNT]	;@140E4
	mov	ax, word ptr ds:[LNAMES_INDEX_COUNT]	;@140E8
	mov	word ptr ds:[SEGDEF_NAME_INDEX], ax	;@140EB
	mov	ax, si	;@140EE
	or	dh, dh	;@140F0
	jne	@@1	;@140F2
	mov	ax, 1	;@140F4
	jmp	short @@2	;@140F7
@@1:	mov	cl, dh	;@140F9
	xor	ch, ch	;@140FB
	call	OMF_PUT_NAME	;@140FD
	inc	word ptr ds:[LNAMES_INDEX_COUNT]	;@14100
	mov	ax, word ptr ds:[LNAMES_INDEX_COUNT]	;@14104
@@2:	mov	word ptr ds:[SEGDEF_CLASS_INDEX], ax	;@14107
	call	OMF_END_RECORD	;@1410A
	xor	dh, dh	;@1410D
	mov	si, word ptr ds:[SEGDEF_SIZE_LOW]	;@1410F
	or	si, si	;@14113
	jne	@@3	;@14115
	cmp	bp, 1	;@14117
	jne	@@3	;@1411A
	or	dl, 2	;@1411C
	jmp	short @@4	;@1411F
@@3:	or	bp, bp	;@14121
	je	@@4	;@14123
	mov	dh, 1	;@14125
@@4:	mov	al, 98h	;@14127
	or	al, dh	;@14129
	call	OMF_BEGIN_RECORD	;@1412B
	mov	al, dl	;@1412E
	test	al, 0E0h	;@14130
	jne	@@5	;@14132
	stosb	;@14134
	mov	ax, bx	;@14135
	stosw	;@14137
	xor	al, al	;@14138
	stosb	;@1413A
	xor	bl, bl	;@1413B
	jmp	short @@7	;@1413D
@@5:	test	word ptr ds:[OPTION_FLAGS], 100h	;@1413F
	je	@@6	;@14145
	and	al, 0FEh	;@14147
@@6:	stosb	;@14149
@@7:	mov	ax, si	;@1414A
	stosw	;@1414C
	or	dh, dh	;@1414D
	je	@@8	;@1414F
	mov	ax, bp	;@14151
	stosw	;@14153
@@8:	mov	ax, word ptr ds:[SEGDEF_NAME_INDEX]	;@14154
	call	OMF_PUT_INDEX	;@14157
	mov	ax, word ptr ds:[SEGDEF_CLASS_INDEX]	;@1415A
	call	OMF_PUT_INDEX	;@1415D
	mov	ax, 1	;@14160
	call	OMF_PUT_INDEX	;@14163
	test	word ptr ds:[OPTION_FLAGS], 100h	;@14166
	je	@@10	;@1416C
	test	bl, 4	;@1416E
	je	@@10	;@14171
	mov	al, bl	;@14173
	test	dl, 1	;@14175
	jne	@@9	;@14178
	and	al, 0FBh	;@1417A
@@9:	stosb	;@1417C
@@10:	call	OMF_END_RECORD	;@1417D
	inc	word ptr ds:[SEGMENT_INDEX_COUNT]	;@14180
	mov	ax, word ptr ds:[SEGMENT_INDEX_COUNT]	;@14184
	ret	;@14187
; END_EXTDEF, CLEAR_BEFORE_COMDEF: no record pending (PENDING_RECORD_TYPE cleared; nothing is
; written). END_EXTDEF lets the next WRITE_EXTDEF begin a new EXTDEF record. CLEAR_BEFORE_COMDEF,
; sitting before WRITE_COMDEF, is called once while the object file is written, after the
; externals' EXTDEF record is flushed and before the COMDEF records (OBJ_WRITE_SEGMENT_2,
; OBJ_WRITE_COMM), so that WRITE_COMDEF begins a new record (formerly END_SEGDEF).
END_EXTDEF:	mov	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@14188
	ret	;@1418D
; WRITE_EXTDEF: an external (its name, handle AX, CL characters, and type index 0) added to the
; pending EXTDEF record (8Ch), a new one begun when none is pending or it is full; the record is
; left open. Returns AX = the external's index (EXTERNAL_INDEX_COUNT).
WRITE_EXTDEF:	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@1418E
	je	@@3	;@14193
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14195
	xor	ch, ch	;@14199
	mov	si, word ptr ds:[OBJ_BUFFER_USED]	;@1419B
	sub	si, cx	;@1419F
	add	si, SEGMENT_ALIGN_NAMES	;@141A1
	cmp	di, si	;@141A5
	ja	@@2	;@141A7
	call	OMF_PUT_NAME	;@141A9
	xor	al, al	;@141AC
	stosb	;@141AE
	mov	word ptr ds:[PENDING_RECORD_END], di	;@141AF
	inc	word ptr ds:[EXTERNAL_INDEX_COUNT]	;@141B3
	mov	ax, word ptr ds:[EXTERNAL_INDEX_COUNT]	;@141B7
	ret	;@141BA
@@2:	push	ax	;@141BB
	push	cx	;@141BC
	call	OMF_END_RECORD	;@141BD
	pop	cx	;@141C0
	pop	ax	;@141C1
@@3:	push	ax	;@141C2
	mov	al, 8Ch	;@141C3
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@141C5
	call	OMF_BEGIN_RECORD	;@141C8
	pop	ax	;@141CB
	mov	word ptr ds:[PENDING_RECORD_END], di	;@141CC
	jmp	@@1	;@141D0
CLEAR_BEFORE_COMDEF:	mov	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@141D2
	ret	;@141D7
; WRITE_COMDEF: a communal's entry added to the pending COMDEF record (B0h; a new one begun when
; none is pending or it is full): the name (handle AX, CL characters), type index 0, a data type
; by CH and the lengths; returns AX = its index (EXTERNAL_INDEX_COUNT, shared with EXTDEF). SI is
; the size's low word and DI its high word, and DX:BX the count (DX high). CH 0 (near, 62h): one
; length, the size times the count (FAR_MUL_32_RESULT_2); CH 1 (far, 61h): the count, then the
; element size; any other CH (2 from OBJ_WRITE_SEGMENT_2): the data type BL and the size as the
; length. A length is one byte up to 80h, else 81h and a word, or 88h and a doubleword. Called by
; OBJ_WRITE_COMM and OBJ_WRITE_SEGMENT_2 (formerly WRITE_SEGDEF).
WRITE_COMDEF:	mov	byte ptr ds:[COMDEF_DATA_TYPE], ch	;@141D8
	mov	word ptr ds:[COMDEF_LENGTH], si	;@141DC
	mov	word ptr ds:[COMDEF_LENGTH+2], di	;@141E0
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@141E4
	je	@@5	;@141E9
@@1:	les	di, dword ptr ds:[PENDING_RECORD_END]	;@141EB
	xor	ch, ch	;@141EF
	mov	si, word ptr ds:[OBJ_BUFFER_USED]	;@141F1
	sub	si, cx	;@141F5
	add	si, 3F3h	;@141F7
	cmp	di, si	;@141FB
	ja	@@4	;@141FD
	call	OMF_PUT_NAME	;@141FF
	xor	al, al	;@14202
	stosb	;@14204
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 0	;@14205
	mov	al, 62h	;@1420A
	je	@@2	;@1420C
	dec	al	;@1420E
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 1	;@14210
	je	@@2	;@14215
	mov	al, bl	;@14217
@@2:	stosb	;@14219
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 0	;@1421A
	je	@@6	;@1421F
	cmp	byte ptr ds:[COMDEF_DATA_TYPE], 1	;@14221
	je	@@3	;@14226
	mov	ax, word ptr ds:[COMDEF_LENGTH]	;@14228
	mov	dx, word ptr ds:[COMDEF_LENGTH+2]	;@1422B
	jmp	short @@7	;@1422F
@@3:	mov	ax, bx	;@14231
	call	@@9	;@14233
	mov	ax, word ptr ds:[COMDEF_LENGTH]	;@14236
	mov	dx, word ptr ds:[COMDEF_LENGTH+2]	;@14239
	call	@@9	;@1423D
	jmp	short @@8	;@14240
@@4:	push	ax	;@14242
	push	cx	;@14243
	call	OMF_END_RECORD	;@14244
	pop	cx	;@14247
	pop	ax	;@14248
@@5:	push	ax	;@14249
	mov	al, 0B0h	;@1424A
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@1424C
	call	OMF_BEGIN_RECORD	;@1424F
	pop	ax	;@14252
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14253
	jmp	@@1	;@14257
@@6:	push	di	;@14259
	mov	si, word ptr ds:[COMDEF_LENGTH]	;@1425A
	mov	di, word ptr ds:[COMDEF_LENGTH+2]	;@1425E
	mov	cx, dx	;@14262
	call	far ptr FAR_MUL_32_RESULT_2	;@14264
	pop	di	;@14269
	mov	dx, cx	;@1426A
	mov	ax, bx	;@1426C
@@7:	call	@@9	;@1426E
@@8:	mov	word ptr ds:[PENDING_RECORD_END], di	;@14271
	inc	word ptr ds:[EXTERNAL_INDEX_COUNT]	;@14275
	mov	ax, word ptr ds:[EXTERNAL_INDEX_COUNT]	;@14279
	ret	;@1427C
@@9:	and	dx, dx	;@1427D
	jne	@@11	;@1427F
	cmp	ax, 80h	;@14281
	ja	@@10	;@14284
	stosb	;@14286
	ret	;@14287
@@10:	mov	dx, ax	;@14288
	mov	al, 81h	;@1428A
	stosb	;@1428C
	mov	ax, dx	;@1428D
	stosw	;@1428F
	ret	;@14290
@@11:	push	ax	;@14291
	mov	al, 88h	;@14292
	stosb	;@14294
	pop	ax	;@14295
	stosw	;@14296
	mov	ax, dx	;@14297
	stosw	;@14299
	ret	;@1429A
; WRITE_EXPDEF: a COMENT of class A0h, subtype 2 (EXPDEF): an export, for PUBLICDLL.
WRITE_EXPDEF:	push	ax	;@1429B
	mov	al, 88h	;@1429C
	call	OMF_BEGIN_RECORD	;@1429E
	mov	al, 40h	;@142A1
	stosb	;@142A3
	mov	al, 0A0h	;@142A4
	stosb	;@142A6
	mov	ax, 2	;@142A7
	stosw	;@142AA
	pop	ax	;@142AB
	call	OMF_PUT_NAME	;@142AC
	xor	al, al	;@142AF
	stosb	;@142B1
	jmp	OMF_END_RECORD	;@142B2
; WRITE_PUBDEF: a public's PUBDEF record (90h, 91h when DX is not 0), one public per record: the
; group index DI, the segment index SI (with a frame word 0 when SI is 0), the name (handle AX, CL
; characters), the offset BX (and DX when not 0) and type index 0.
WRITE_PUBDEF:	push	ax	;@142B5
	push	di	;@142B6
	mov	al, 90h	;@142B7
; WRITE_PUBDEF_RECORD: a PUBDEF-shaped record of type AL (+1 for 32-bit offsets).
WRITE_PUBDEF_RECORD:	or	dx, dx	;@142B9
	je	@@1	;@142BB
	or	al, 1	;@142BD
@@1:	call	OMF_BEGIN_RECORD	;@142BF
	pop	ax	;@142C2
	call	OMF_PUT_INDEX	;@142C3
	mov	ax, si	;@142C6
	call	OMF_PUT_INDEX	;@142C8
	or	ax, ax	;@142CB
	jne	@@2	;@142CD
	stosw	;@142CF
@@2:	pop	ax	;@142D0
	call	OMF_PUT_NAME	;@142D1
	mov	ax, bx	;@142D4
	stosw	;@142D6
	or	dx, dx	;@142D7
	je	@@3	;@142D9
	mov	ax, dx	;@142DB
	stosw	;@142DD
@@3:	xor	al, al	;@142DE
	stosb	;@142E0
	jmp	OMF_END_RECORD	;@142E1
; WRITE_LPUBDEF: WRITE_PUBDEF's body as record B6h.
WRITE_LPUBDEF:	push	ax	;@142E4
	push	di	;@142E5
	mov	al, 0B6h	;@142E6
	jmp	WRITE_PUBDEF_RECORD	;@142E8
; WRITE_LIDATA_BEGIN: an LIDATA record begun (A2h, or A3h when CL is 1, kept in OMF_RECORD_32BIT
; for its repeat counts): segment index DX, offset BX, AX the high word (written only in an A3h
; record).
WRITE_LIDATA_BEGIN:	mov	byte ptr ds:[OMF_RECORD_32BIT], cl	;@142EA
	mov	si, ax	;@142EE
	push	es	;@142F0
	mov	word ptr ds:[DATA_RECORD_SEGMENT], dx	;@142F1
	mov	al, 0A2h	;@142F5
	or	al, cl	;@142F7
	call	OMF_BEGIN_RECORD	;@142F9
	mov	ax, dx	;@142FC
; LIDATA_HEADER: an LIDATA record's segment index and offset (32-bit with CL).
LIDATA_HEADER:	call	OMF_PUT_INDEX	;@142FE
	mov	ax, bx	;@14301
	stosw	;@14303
	and	cl, cl	;@14304
	je	@@1	;@14306
	mov	ax, si	;@14308
	stosw	;@1430A
@@1:	mov	word ptr ds:[DATA_RECORD_START], di	;@1430B
	mov	word ptr ds:[PENDING_RECORD_END], di	;@1430F
	pop	es	;@14313
	ret	;@14314
; WRITE_LIDATA_REPEAT: a repeat count AX (DX:AX in a 32-bit record) and the block count CX added to
; the
; pending LIDATA record.
WRITE_LIDATA_REPEAT:	mov	bx, es	;@14315
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14317
	stosw	;@1431B
	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0	;@1431C
	je	@@1	;@14321
	mov	ax, dx	;@14323
	stosw	;@14325
@@1:	mov	ax, cx	;@14326
	stosw	;@14328
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14329
	mov	es, bx	;@1432D
	ret	;@1432F
; WRITE_LIDATA_BYTES, WRITE_LIDATA_ZEROS, END_LIDATA_RECORD: an LIDATA record's parts: a block
; repeated once (count 1, no nested blocks) of CL data bytes copied from ES:SI, or of CL zeros;
; and the record's end.
WRITE_LIDATA_BYTES:	mov	dx, ds	;@14330
	mov	bx, es	;@14332
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@14334
	mov	ds, bx	;@14338
	mov	ax, 1	;@1433A
	stosw	;@1433D
	xor	ax, ax	;@1433E
	cmp	byte ptr ss:[OMF_RECORD_32BIT], 0	;@14340
	je	@@1	;@14346
	stosw	;@14348
@@1:	stosw	;@14349
	mov	al, cl	;@1434A
	stosb	;@1434C
	rep movsb	;@1434D
	mov	ds, dx	;@1434F
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14351
	mov	es, bx	;@14355
	ret	;@14357
WRITE_LIDATA_ZEROS:	mov	bx, es	;@14358
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@1435A
	mov	ax, 1	;@1435E
	stosw	;@14361
	xor	ax, ax	;@14362
	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0	;@14364
	je	@@1	;@14369
	stosw	;@1436B
@@1:	stosw	;@1436C
	mov	al, cl	;@1436D
	stosb	;@1436F
	xor	al, al	;@14370
	rep stosb	;@14372
	mov	word ptr ds:[PENDING_RECORD_END], di	;@14374
	mov	es, bx	;@14378
	ret	;@1437A
END_LIDATA_RECORD:	push	es	;@1437B
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@1437C
	call	OMF_END_RECORD	;@14380
	pop	es	;@14383
	ret	;@14384
; WRITE_LEDATA_BEGIN, LEDATA_PUT_BYTES, WRITE_LEDATA_END: an LEDATA record (A0h, A1h for a 32-bit
; offset): the segment index and offset, the CX data bytes, its end.
WRITE_LEDATA_BEGIN:	mov	word ptr ds:[DATA_RECORD_SEGMENT], dx	;@14385
	mov	si, ax	;@14389
	xor	cl, cl	;@1438B
	and	si, si	;@1438D
	je	@@1	;@1438F
	or	cl, 1	;@14391
@@1:	mov	al, 0A0h	;@14394
	or	al, cl	;@14396
	call	OMF_BEGIN_RECORD	;@14398
	mov	ax, word ptr ds:[DATA_RECORD_SEGMENT]	;@1439B
	call	OMF_PUT_INDEX	;@1439E
	mov	ax, bx	;@143A1
	stosw	;@143A3
	and	cl, cl	;@143A4
	je	@@2	;@143A6
	mov	ax, si	;@143A8
	stosw	;@143AA
@@2:	mov	word ptr ds:[DATA_RECORD_START], di	;@143AB
	ret	;@143AF
LEDATA_PUT_BYTES:	add	di, word ptr ss:[DATA_RECORD_START]	;@143B0
	rep movsb	;@143B5
	ret	;@143B7
WRITE_LEDATA_END:	add	di, word ptr ds:[DATA_RECORD_START]	;@143B8
	jmp	OMF_END_RECORD	;@143BC
; LIDATA_HEADER_SIZES: BX, AX = a repeat block's header sizes (5 and 4, or 7 and 6 with 32-bit
; counts).
LIDATA_HEADER_SIZES:	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0	;@143BF
	jne	@@1	;@143C4
	mov	bx, 5	;@143C6
	mov	ax, 4	;@143C9
	ret	;@143CC
@@1:	mov	bx, 7	;@143CD
	mov	ax, 6	;@143D0
	ret	;@143D3
; WRITE_FIXUP: one fixup subrecord added to the pending FIXUPP record (9Ch, 9Dh when DL bit 0 is
; set; a new record is begun when none is pending or the pending one is of the other kind). BX is
; the data record offset, and DL's other bits are ORed with BH and 80h into the LOCAT high byte;
; CL and CH are the frame and target methods, SI and DI the frame and target indexes. When CL = CH
; and SI = DI the frame is method 5 (FIXDAT 54h or CH, no frame index); otherwise FIXDAT is CL shl
; 4 or CH or 4, followed by SI; then the target index DI, with no displacement. When the record is
; then past OBJ_BUFFER_USED + 3F6h it is ended and PENDING_RECORD_TYPE cleared.
WRITE_FIXUP:	push	di	;@143D4
	cmp	byte ptr ds:[PENDING_RECORD_TYPE], 0	;@143D5
	je	@@11	;@143DA
	mov	al, dl	;@143DC
	xor	al, byte ptr ds:[PENDING_RECORD_TYPE]	;@143DE
	and	al, 1	;@143E2
	jne	@@10	;@143E4
	les	di, dword ptr ds:[PENDING_RECORD_END]	;@143E6
@@1:	and	dl, 0FEh	;@143EA
	or	bh, 80h	;@143ED
	or	bh, dl	;@143F0
	mov	ax, bx	;@143F2
	xchg	al, ah	;@143F4
	stosw	;@143F6
	pop	bx	;@143F7
	cmp	cl, ch	;@143F8
	jne	@@2	;@143FA
	cmp	si, bx	;@143FC
	je	@@5	;@143FE
@@2:	mov	al, cl	;@14400
	mov	cl, 4	;@14402
	shl	al, cl	;@14404
	or	al, ch	;@14406
	or	al, 4	;@14408
	stosb	;@1440A
	mov	ax, si	;@1440B
	cmp	ax, 7Fh	;@1440D
	ja	@@3	;@14410
	stosb	;@14412
	jmp	short @@4	;@14413
@@3:	or	ah, 80h	;@14415
	xchg	ah, al	;@14418
	stosw	;@1441A
@@4:	jmp	short @@6	;@1441B
@@5:	mov	al, ch	;@1441D
	or	al, 54h	;@1441F
	stosb	;@14421
@@6:	mov	ax, bx	;@14422
	cmp	ax, 7Fh	;@14424
	ja	@@7	;@14427
	stosb	;@14429
	jmp	short @@8	;@1442A
@@7:	or	ah, 80h	;@1442C
	xchg	ah, al	;@1442F
	stosw	;@14431
@@8:	mov	word ptr ds:[PENDING_RECORD_END], di	;@14432
	mov	ax, word ptr ds:[OBJ_BUFFER_USED]	;@14436
	add	ax, 3F6h	;@14439
	cmp	di, ax	;@1443C
	ja	@@9	;@1443E
	ret	;@14440
@@9:	call	FLUSH_PENDING_RECORD	;@14441
	jmp	CLEAR_PENDING_RECORD	;@14444
@@10:	push	cx	;@14447
	push	si	;@14448
	push	bx	;@14449
	push	dx	;@1444A
	call	FLUSH_PENDING_RECORD	;@1444B
	pop	dx	;@1444E
	pop	bx	;@1444F
	pop	si	;@14450
	pop	cx	;@14451
@@11:	mov	al, 9Ch	;@14452
	mov	ah, dl	;@14454
	and	ah, 1	;@14456
	or	al, ah	;@14459
	mov	byte ptr ds:[PENDING_RECORD_TYPE], al	;@1445B
	call	OMF_BEGIN_RECORD	;@1445E
	jmp	@@1	;@14461
; WRITE_TRANSLATOR: a COMENT record (class 0) of the zero-ended text at SI.
WRITE_TRANSLATOR:	mov	al, 88h	;@14463
	call	OMF_BEGIN_RECORD	;@14465
	xor	ax, ax	;@14468
	stosw	;@1446A
@@1:	lodsb	;@1446B
	or	al, al	;@1446C
	je	@@2	;@1446E
	stosb	;@14470
	jmp	@@1	;@14471
@@2:	jmp	short OMF_END_RECORD	;@14473
; WRITE_MODEND: the MODEND record (8Ah, 8Bh with a 32-bit offset): AL the module type (0, or
; a main module with its start address: frame and target methods CL, CH, indexes SI, DI, offset
; DX:BX).
WRITE_MODEND:	push	di	;@14475
	push	ax	;@14476
	mov	byte ptr ds:[OMF_RECORD_32BIT], 0	;@14477
	or	al, al	;@1447C
	je	@@1	;@1447E
	or	dx, dx	;@14480
	je	@@1	;@14482
	mov	byte ptr ds:[OMF_RECORD_32BIT], 1	;@14484
@@1:	mov	al, 8Ah	;@14489
	or	al, byte ptr ds:[OMF_RECORD_32BIT]	;@1448B
	call	OMF_BEGIN_RECORD	;@1448F
	pop	ax	;@14492
	or	al, al	;@14493
	stosb	;@14495
	je	@@2	;@14496
	mov	al, cl	;@14498
	mov	cl, 4	;@1449A
	shl	al, cl	;@1449C
	or	al, ch	;@1449E
	stosb	;@144A0
	mov	ax, si	;@144A1
	call	OMF_PUT_INDEX	;@144A3
	pop	ax	;@144A6
	call	OMF_PUT_INDEX	;@144A7
	mov	ax, bx	;@144AA
	stosw	;@144AC
	cmp	byte ptr ds:[OMF_RECORD_32BIT], 0	;@144AD
	je	@@3	;@144B2
	mov	ax, dx	;@144B4
	stosw	;@144B6
	jmp	short @@3	;@144B7
@@2:	pop	ax	;@144B9
@@3:	jmp	short OMF_END_RECORD	;@144BA
; FATAL_OBJ_WRITE: the object file could not be written (fatal 6).
FATAL_OBJ_WRITE:	mov	byte ptr ds:[FATAL_ERROR_CODE], 6	;@144BC
	stc	;@144C1
	mov	sp, word ptr ds:[FATAL_EXIT_SP]	;@144C2
	retf	;@144C6
; OMF_END_RECORD: finish the record in the buffer ES that starts at OBJ_BUFFER_USED and ends at
; DI: its length, then its checksum; then OBJ_BUFFER_USED = the new end, or, when that is past
; OBJ_BUFFER_SIZE - 404h, the buffer is written to the object file (FLUSH_OBJ_BUFFER).
; PENDING_RECORD_TYPE is not changed.
OMF_END_RECORD:	push	bx	;@144C7
	push	si	;@144C8
	mov	bx, word ptr ds:[OBJ_BUFFER_USED]	;@144C9
	mov	ax, di	;@144CD
	sub	ax, 2	;@144CF
	sub	ax, bx	;@144D2
	mov	word ptr es:[bx+OMFR_LENGTH], ax	;@144D4
	mov	cx, di	;@144D8
	mov	si, word ptr ds:[OBJ_BUFFER_USED]	;@144DA
	sub	cx, si	;@144DE
	mov	bx, ds	;@144E0
	mov	ax, es	;@144E2
	mov	ds, ax	;@144E4
	xor	ax, ax	;@144E6
@@1:	lodsb	;@144E8
	add	ah, al	;@144E9
	loop	@@1	;@144EB
	mov	ds, bx	;@144ED
	mov	al, ah	;@144EF
	neg	al	;@144F1
	stosb	;@144F3
	pop	si	;@144F4
	pop	bx	;@144F5
	mov	ax, word ptr ds:[OBJ_BUFFER_SIZE]	;@144F6
	sub	ax, 404h	;@144F9
	cmp	di, ax	;@144FC
	ja	FLUSH_OBJ_BUFFER	;@144FE
	mov	word ptr ds:[OBJ_BUFFER_USED], di	;@14500
	ret	;@14504
; FLUSH_OBJ_BUFFER: the record buffer (DI bytes at ES) written to the object file.
FLUSH_OBJ_BUFFER:	push	bx	;@14505
	push	si	;@14506
	push	dx	;@14507
	mov	cx, di	;@14508
	mov	ax, es	;@1450A
	xor	dx, dx	;@1450C
	mov	bx, word ptr ds:[OBJ_FILE_HANDLE]	;@1450E
	push	cs	;@14512
	call	DOS_WRITE	;@14513
	pop	dx	;@14516
	pop	si	;@14517
	pop	bx	;@14518
	jae	@@1	;@14519
	jmp	FATAL_OBJ_WRITE	;@1451B
@@1:	mov	word ptr ds:[OBJ_BUFFER_USED], 0	;@1451D
	ret	;@14523
; OMF_PUT_INDEX: an OMF index AX at ES:DI: one byte below 80h, else two with 80h set.
OMF_PUT_INDEX:	cmp	ax, 7Fh	;@14524
	ja	@@1	;@14527
	stosb	;@14529
	ret	;@1452A
@@1:	or	ah, 80h	;@1452B
	xchg	ah, al	;@1452E
	stosw	;@14530
	ret	;@14531
; OMF_PUT_NAME: a name (its handle AX, CL characters, 63 at most) as a counted name into the
; record at ES:DI.
OMF_PUT_NAME:	push	si	;@14532
	push	ds	;@14533
	push	es	;@14534
	xchg	si, di	;@14535
	cmp	cl, 3Fh	;@14537
	jb	@@1	;@1453A
	mov	cl, 3Fh	;@1453C
@@1:	push	cs	;@1453E
	call	HANDLE_ADDRESS	;@1453F
	push	es	;@14542
	pop	ds	;@14543
	pop	es	;@14544
	xchg	di, si	;@14545
	xor	ch, ch	;@14547
	mov	al, cl	;@14549
	stosb	;@1454B
	rep movsb	;@1454C
	pop	ds	;@1454E
	pop	si	;@1454F
C0F9B	ends
	end
