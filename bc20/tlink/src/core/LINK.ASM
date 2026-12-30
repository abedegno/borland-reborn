; /* target: ovr323 */ /* place: CODE0 ovr323:446D */ /* bcx place: CODE0 ovr323:4461 */ /* bcx place: BUILTIN_NAME_TEXT new386:0000 */ /* opts: /ml /m2 /dIDE */ (for BC.EXE: bc20/bc/tools/ideasm.py, for BCX.OVY: bc20/bcx/tools/ovycheck.py)
; LINK.ASM: the link itself: reading modules, communals, stubs and frames of segments, the layout, the EXE header,
; the map's segments and publics, and PERFORM_LINK, which does it in order.
	include	LINKER.INC

COMDEF_NAME_TEXT	equ	NEAR_COMDEF_SEGMENT+2	; the counted name _COMDEF_xx_ of a far communal's segment
FBOV_HEADER	equ	OVERLAY_ENTRY_LOCATION+2	; the 14 bytes of the header of the overlays
NB02_TRAILER	equ	NAME_POOL_TOP-11	; the 8 bytes behind the debug information of a new executable

CODE_BEGIN
; MODULE_ENTRY_SIZES: three words, the length of a MODULE_ENTRY by its MD_DEBUG_KIND (0: 18h, 2 and 4: size MODULE_ENTRY), which the walks over the
; module entries add; then two pieces of messages, ' in module ' (+6) and ' and ' (+12h).
ifdef	TC101
MODULE_ENTRY_SIZES	db	18h, 0, 32h, 0, 32h, 0, ' in module ', 0	;~04A80
else
MODULE_ENTRY_SIZES	db	18h, 0, 38h, 0, 38h, 0, ' in module ', 0, ' and ', 0	;@05780
endif
; BUILTIN_SYMBOLS: the linker's own names: segments, classes and groups, the symbols it defines itself (`__SEGTABLE__`, `__EXEDATE__`,
; `_edata`) and those of the floating-point fixups. PREDEFINED_NAMES has the variable of each name (PREDEFINED_NAME_REC). In protected
; mode they are a segment of their own (NAMES_SEGMENT in LINKER.INC).
	NAMES_BEGIN
BUILTIN_SYMBOLS	label	byte
S_DGROUP	db	6, 'DGROUP'	;@05798
S_BEGDATA	db	7, 'BEGDATA'
S_ENDCODE	db	7, 'ENDCODE'
S_BSS	db	3, 'BSS'
ifdef	TC101
S_ENDBSS	db	6, 'ENDBSS'
else
S_FAR_BSS	db	7, 'FAR_BSS'
endif
S_GHOST	db	9, '__GHOST__'
S_DEBSYM	db	6, 'DEBSYM'
S_DEBTYP	db	6, 'DEBTYP'
S_COMDEF	db	8, '_COMDEF_'
S_STACK	db	5, 'STACK'
S_CODE	db	4, 'CODE'
S_OVERLAY_CLASS	db	4, '????'
S_OVYDATA	db	8, '@OVYDATA'
S_STUBSEG	db	7, 'STUBSEG'
S_EXEINFO	db	9, '_EXEINFO_'
S_OVRINFO	db	7, 'OVRINFO'
S_SEGTABLE	db	0Ch, '__SEGTABLE__'
S_SEGTABEND	db	0Dh, '__SEGTABEND__'
S_OVRTRAP	db	0Bh, '__OVRTRAP__'
S_EXENAME	db	0Bh, '__EXENAME__'
S_EXEDATE	db	0Bh, '__EXEDATE__'
S_OVRPREPARE	db	0Ch, '__OvrPrepare'
ifndef	IDE
ifndef	TC101
S_TEXT	db	5, '_TEXT'
endif
S_EDATA	db	6, '_edata'
S_END	db	4, '_end'
endif
ifndef	TC101
FP_NAMES	db	6, 'FIARQQ', 6, 'FISRQQ', 6, 'FICRQQ'
	db	6, 'FIERQQ', 6, 'FIDRQQ', 6, 'FIWRQQ', 6, 'FJARQQ', 6, 'FJSRQQ'
	db	6, 'FJCRQQ', 5, '__WEP', 3, 'WEP'
PREDEFINED_NAMES	label	byte
	dw	offset S_CODE, CODE_NAME	; CODE
	db	80h
	dw	offset S_EXEINFO, EXEINFO_NAME	; _EXEINFO_
	db	80h
	dw	offset S_OVRINFO, OVRINFO_NAME	; OVRINFO
	db	80h
	dw	offset S_STUBSEG, STUBSEG_NAME	; STUBSEG
	db	80h
	dw	offset S_DGROUP, DGROUP_NAME	; DGROUP
	db	80h
	dw	offset S_BEGDATA, BEGDATA_NAME	; BEGDATA
	db	80h
	dw	offset S_ENDCODE, ENDCODE_NAME	; ENDCODE
	db	80h
	dw	offset S_BSS, BSS_NAME	; BSS
	db	80h
	dw	offset S_FAR_BSS, FAR_BSS_NAME	; FAR_BSS
	db	80h
	dw	offset S_COMDEF, COMDEF_NAME	; _COMDEF_
	db	80h
	dw	offset S_STACK, STACK_NAME	; STACK
	db	80h
	dw	offset S_GHOST, GHOST_NAME	; __GHOST__
	db	80h
endif
ifndef	IDE
ifndef	TC101
	dw	offset S_TEXT, TEXT_NAME	; _TEXT
	db	80h
endif
endif
ifndef	TC101
	dw	offset S_DEBSYM, DEBSYM_NAME	; DEBSYM
	db	80h
	dw	offset S_DEBTYP, DEBTYP_NAME	; DEBTYP
	db	80h
	dw	offset S_OVERLAY_CLASS, OVERLAY_CLASS_NAME	; ????
	db	80h
	dw	offset S_OVYDATA, OVYDATA_NAME	; @OVYDATA
	db	80h
	dw	offset FP_NAMES, FP_NAME_ENTRIES	; FIARQQ
	db	0
	dw	offset FP_NAMES+7, FP_NAME_ENTRIES+2	; FISRQQ
	db	0
	dw	offset FP_NAMES+0Eh, FP_NAME_ENTRIES+4	; FICRQQ
	db	0
	dw	offset FP_NAMES+15h, FP_NAME_ENTRIES+6	; FIERQQ
	db	0
	dw	offset FP_NAMES+1Ch, FP_NAME_ENTRIES+8	; FIDRQQ
	db	0
	dw	offset FP_NAMES+23h, FP_NAME_ENTRIES+10	; FIWRQQ
	db	0
	dw	offset FP_NAMES+2Ah, FP_NAME_ENTRIES+12	; FJARQQ
	db	0
	dw	offset FP_NAMES+31h, FP_NAME_ENTRIES+14	; FJSRQQ
	db	0
	dw	offset FP_NAMES+38h, FP_NAME_ENTRIES+16	; FJCRQQ
	db	0
	dw	offset FP_NAMES+45h, WEP_NAME	; WEP
	db	0
	dw	offset FP_NAMES+3Fh, UNDERSCORE_WEP_NAME	; __WEP
	db	0
endif
ifdef	TLINKX
	db	6 dup (0)
endif
ifdef	BCX
	db	0Ch dup (0)
endif
	NAMES_END
; READ_MODULE: read the records of the open file from INPUT_BUFFER (NEXT_RECORD
; loop) until a handler returns, after which PROCESS_FILE_LIST closes the file: MODEND of an object
; file's module (MODULE_ORIGIN 0), STOP_RECORDS (F1h library end, A6h..AAh), LIBRARY_HEADER
; when an extended dictionary is found, or GO_TO_NEXT_LINKED_MODULE when no linked module is
; left. Sets TRIM_MODULE_SEGMENTS (LINK_PHASE 1 with NO_EXT_DICTIONARY) and MODULE_ORIGIN (0;
; in pass 2 for a library module, MD_LIBRARY_PAGE not 0: 2 in phase 4, else 1). In phase 4 a
; library module that was not linked (MD_LINK_ORDER below 2) is not read: GO_TO_NEXT_LINKED_MODULE
; goes on to the next linked one.
READ_MODULE:	mov	byte ptr ds:[TRIM_MODULE_SEGMENTS], 0	;@05942
	cmp	byte ptr ds:[LINK_PHASE], 1	;@05947
	jne	@@1	;@0594C
ifndef	IDE
	cmp	byte ptr ds:[NO_EXT_DICTIONARY], 0	;@0594E
	je	@@1	;@05953
endif
	mov	byte ptr ds:[TRIM_MODULE_SEGMENTS], 1	;@05955
@@1:	mov	byte ptr ds:[MODULE_ORIGIN], 0	;@0595A
	mov	si, INPUT_BUFFER	;@0595F
	cmp	byte ptr ds:[PASS_TWO_FLAG], 1	;@05962
	jne NEXT_RECORD	;@05967
ifdef	TC101
	LOADTAB	es, MODULE_POOL_SEGMENTS	;~04B87
endif
	mov	di, word ptr ds:[CURRENT_MODULE]	;@05969
ifndef	TC101
	push	di	;@0596D
	and	di, 3	;@0596E
	shl	di, 1	;@05971
	shl	di, 1	;@05973
	shl	di, 1	;@05975
	LOADSEG	es, <di+MODULE_POOL_SEGMENTS>	;@05977
	pop	di	;@0597B
endif
	cmp	word ptr es:[di+MD_LIBRARY_PAGE], 0	;@0597C
	je NEXT_RECORD	;@05981
ifndef	TC101
	mov	byte ptr ds:[MODULE_ORIGIN], 2	;@05983
	cmp	byte ptr ds:[LINK_PHASE], 4	;@05988
	je	@@2	;@0598D
	dec	byte ptr ds:[MODULE_ORIGIN]	;@0598F
	jmp short NEXT_RECORD	;@05993
endif
@@2:	cmp	word ptr es:[di+MD_LINK_ORDER], 2	;@05995
	jae NEXT_RECORD	;@0599A
ifdef	TC101
	mov	byte ptr ds:[MODULE_ORIGIN], 1	;~04B9D
endif
	jmp GO_TO_NEXT_LINKED_MODULE	;@0599C
; REFILL_NEXT, REFILL_DISPATCH: refill the record buffer (READ_MORE_INPUT), then go on to the next
; record, or dispatch the current one.
ifdef	IDE4
; BREAK_SEEN: Ctrl-Break in the IDE. SHOWLINKMODULE does not come back then (inferred), so the internal error is never shown.
BREAK_SEEN:	call	UPDATE_STATUS	;+4675
	mov	ax, 2	;+4678
	call	LINKER_FAULT	;+467B
endif
ifdef	IDE3
BREAK_SEEN:	call	UPDATE_STATUS
	int	3			; UPDATE_STATUS does not come back then
endif
REFILL_NEXT:	call READ_MORE_INPUT	;@0599F
	jmp short NEXT_RECORD	;@059A2
; REFILL_DISPATCH: refill the input buffer and dispatch the record at its start.
REFILL_DISPATCH:	call READ_MORE_INPUT	;@059A4
	jmp short DISPATCH_RECORD	;@059A7
; BAD_RECORD, SKIP_TYPDEF, LEAVE_REST_OF_RECORD: entries of the record tables for record types TLINK
; does not handle.  All three skip the record: BAD_RECORD (an unknown type) and SKIP_TYPDEF are
; NOPs that fall into LEAVE_REST_OF_RECORD, which counts it in SKIPPED_RECORD_COUNT, a count that is
; cleared once, before pass 1, but never read.  So an unknown record type is not reported (seen by running).
BAD_RECORD:	nop	;@059A9
; SKIP_TYPDEF: entry for TYPDEF (8Eh): falls into LEAVE_REST_OF_RECORD, as BAD_RECORD does.
SKIP_TYPDEF:	nop	;@059AA
; LEAVE_REST_OF_RECORD: skip to the next record, counting it in SKIPPED_RECORD_COUNT (which nothing reads).
LEAVE_REST_OF_RECORD:	inc word ptr ds:[SKIPPED_RECORD_COUNT]	;@059AB
	mov	si, word ptr ds:[RECORD_END]	;@059AF
	inc	si	;@059B3
ifdef	IDE
	cmp	word ptr ss:CTRL_BREAK_SEEN, 1	;+4693
	je	BREAK_SEEN	;+4699
endif
; NEXT_RECORD: the next record of the module: check its length, then go to its handler
; in the current pass's table.
NEXT_RECORD:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@059B4
	sub	cx, si	;@059B8
	cmp	cx, 3	;@059BA
	jb	REFILL_NEXT	;@059BD
	mov	bl, byte ptr [si]	;@059BF
	inc	si	;@059C1
	sub	bh, bh	;@059C2
	lodsw	;@059C4
	cmp	ax, INPUT_BUFFER_SIZE+300h	;@059C5
	ja	BAD_RECORD_LENGTH	;@059C8
; DISPATCH_RECORD: the record at SI: refill the buffer if the record is not all in it, mark
; its end (RECORD_END), and jump to its handler in the current pass's table (PASS_RECORD_TABLE).
DISPATCH_RECORD:	mov	cx, word ptr ds:[INPUT_BUFFER_END]	;@059CA
	sub	cx, si	;@059CE
	cmp	cx, ax	;@059D0
	jb	REFILL_DISPATCH	;@059D2
	mov	di, si	;@059D4
	add	di, ax	;@059D6
	dec	di	;@059D8
	mov	word ptr ds:[RECORD_END], di	;@059D9
	shr	bx, 1	;@059DD
ifdef	IDE
	jb	STOP_RECORDS	;+46C6
else
	jb	RECORD_32BIT	;@059DF
endif
ifndef	IDE
	mov	word ptr ds:[RECORD_IS_32BIT], 0	;@059E1
endif
; DISPATCH_HANDLER: jump to the handler of record type BX (a word index) in the current pass's table.
DISPATCH_HANDLER:	shl	bx, 1	;@059E7
	add	bx, word ptr ds:[PASS_RECORD_TABLE]	;@059E9
	jmp	word ptr cs:[bx]	;@059ED
; BAD_RECORD_LENGTH: a record whose length is above INPUT_BUFFER_SIZE+300h ("Bad object file").
BAD_RECORD_LENGTH:	call	CORRUPT_OBJECT	;@059F0
; RECORD_32BIT: an odd record type (the 32-bit form of a record; RECORD_IS_32BIT set): F1h
; (library end) goes to STOP_RECORDS, which ends the reading of the file; under USE32_PROCESSING
; the record goes to its handler, otherwise "32-bit record encountered" is fatal.
ifndef	IDE
RECORD_32BIT:	mov	word ptr ds:[RECORD_IS_32BIT], 1	;@059F3
	cmp	bx, 78h	;@059F9
	je	STOP_RECORDS	;@059FC
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@059FE
	jne	DISPATCH_HANDLER	;@05A03
ifdef	TC101
	call	BEGIN_ERROR	;~04C0B
	call	PUT_INLINE	;~04C0E
	db	36, '32-bit record encountered in module '	;~04C11
	call	WRITE_NAME_OF_MODULE	;~04C36
	mov	word ptr ds:[OUTPUT_POINTER], di	;~04C39
	call	FATAL_INLINE	;~04C3D
	db	18, ' : use "/3" option'	;~04C40
else
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@05A05
	xor	cx, cx	;@05A0B
	push	cx	;@05A0D
	mov	ax, M_RECORD_32BIT	;@05A0E
	push	ax	;@05A11
	call	FATAL	;@05A12
endif
endif
; STOP_RECORDS: handler for A6h, A8h, AAh (old Intel library records) and F1h (library end,
; from RECORD_32BIT): return from READ_MODULE, which ends the reading of the file (PROCESS_FILE_LIST
; then closes it).
STOP_RECORDS:	ret	;@05A15

; the pass-1 handlers of the object records, by record type / 2 (80h THEADR at 40h ...)
PASS1_RECORDS	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD	;@05A16
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, LEAVE_REST_OF_RECORD
	dw	LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD
	dw	THEADR, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, COMENT, MODEND, EXTDEF, SKIP_TYPDEF
	dw	PUBDEF, LPUBDEF_1, LINNUM, LNAMES, SEGDEF, GRPDEF, FIXUPP1, LEAVE_REST_OF_RECORD
	dw	LEDATA1, LIDATA1, LIBRARY_HEADER, STOP_RECORDS, STOP_RECORDS, STOP_RECORDS, BAD_RECORD, BAD_RECORD
	dw	READ_COMDEF, BAD_RECORD, LEXTDEF, LPUBDEF_1, LCOMDEF, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	LIBRARY_HEADER, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD

; the pass-2 handlers of the object records
PASS2_RECORDS	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD	;@05B16
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, LEAVE_REST_OF_RECORD
	dw	LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD
	dw	THEADR2, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, COMENT2, MODEND2, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD
	dw	LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LINNUM2, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, FIXUPP2, LEAVE_REST_OF_RECORD
	dw	LEDATA2, LIDATA2, LIBRARY_HEADER, STOP_RECORDS, STOP_RECORDS, STOP_RECORDS, BAD_RECORD, BAD_RECORD
	dw	LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, LEAVE_REST_OF_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
	dw	LIBRARY_HEADER, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD, BAD_RECORD
; ALLOCATE_SEGMENT: a new segment: a cleared SEGMENT_ENTRY (SEGMENT_TABLE_SEG) with SG_FRAME
; (SG_GROUP_NAME: no group), SG_PUBLICS and SG_NEXT_COMBINED FFFFh, kept in LAST_SEGMENT_ENTRY,
; and the parallel cleared SEGDEF_ENTRY (SEGDEF_TABLE_SEG). Returns DI, ES = the SEGDEF pool.
; FAIL_POOL_FULL when a pool is full.
ALLOCATE_SEGMENT:	push	cx	;@05C16
	mov	cx, size SEGMENT_ENTRY	;@05C17
ifndef	TC101
	mov	di, cx	;@05C1A
	push	di	;@05C1C
	mov	di, SEGMENT_TABLE_END-2	;@05C1D
	call	ALLOC_FROM_POOL	;@05C20
	jae	@@1	;@05C23
	call	FAIL_POOL_FULL	;@05C25
@@1:	mov	word ptr ds:[LAST_SEGMENT_ENTRY], di	;@05C28
	push	di	;@05C2C
	xor	ax, ax	;@05C2D
	cld	;@05C2F
	rep stosb	;@05C30
	pop	di	;@05C32
	dec	word ptr es:[di]	;@05C33
	dec	word ptr es:[di+SG_PUBLICS]	;@05C36
	dec	word ptr es:[di+SG_NEXT_COMBINED]	;@05C3A
	mov	cx, size SEGMENT_ENTRY	;@05C3E
endif
	mov	di, cx	;@05C41
	push	di	;@05C43
	mov	di, SEGDEF_TABLE_END-2	;@05C44
	call	ALLOC_FROM_POOL	;@05C47
	jae	@@2	;@05C4A
	call	FAIL_POOL_FULL	;@05C4C
@@2:	push	di	;@05C4F
ifdef	TC101
	sub	ax, ax	;~04E67
else
	xor	ax, ax	;@05C50
endif
	cld	;@05C52
	rep stosb	;@05C53
	pop	di	;@05C55
ifdef	TC101
	dec	word ptr es:[di+SG_FRAME]	;~04E6D
	dec	word ptr es:[di+SG_PUBLICS]	;~04E71
	dec	word ptr es:[di+SG_LEADER]	;~04E75
endif
	pop	cx	;@05C56
	ret	;@05C57
; ADD_SCALED: AX plus DX times 2 (times 8 plus 2 for a new executable, [NEW_EXE_OUTPUT]); carry in DX.
ADD_SCALED:	shl	dx, 1	;@05C58
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@05C5A
	je	@@1	;@05C5F
	shl	dx, 1	;@05C61
	shl	dx, 1	;@05C63
	add	dx, 2	;@05C65
endif
@@1:	add	ax, dx	;@05C68
	mov	dx, 0	;@05C6A
	adc	dx, dx	;@05C6D
	ret	;@05C6F
; DEFINE_EXEINFO_SYMBOLS: (a phase of PERFORM_LINK) look up __SEGTABLE__, __SEGTABEND__,
; __EXENAME__ and __EXEDATE__ (LOOK_UP_SYMBOL; their symbol entries in SEGTABLE_SYMBOL..EXEDATE_SYMBOL,
; values 1/2/4/8 in OVERLAY_PUBLICS_FOUND). If any is found, make an 18h-byte module record named
; OVRINFO and a segment _EXEINFO_ of class OVRINFO (ACBP 68h) in it, kept in EXEINFO_SEGMENT, and
; define each found symbol in that segment and module (SYF_EXTERNAL cleared).
DEFINE_EXEINFO_SYMBOLS:	mov	word ptr ds:[OVERLAY_PUBLICS_FOUND], 0	;@05C70
	mov	si, offset S_SEGTABLE	;@05C76
	mov	ah, 0	;@05C79
	mov	word ptr ds:[HASH_NAME_SEGMENT], NAMES_SEGMENT	;@05C7B
	call	LOOK_UP_SYMBOL	;@05C7F
	mov	word ptr ds:[SEGTABLE_SYMBOL], bx	;@05C82
	jb	@@1	;@05C86
	or	word ptr ds:[OVERLAY_PUBLICS_FOUND], 1	;@05C88
@@1:	mov	si, offset S_SEGTABEND	;@05C8D
	mov	ah, 0	;@05C90
	mov	word ptr ds:[HASH_NAME_SEGMENT], NAMES_SEGMENT	;@05C92
	call	LOOK_UP_SYMBOL	;@05C96
	mov	word ptr ds:[SEGTABEND_SYMBOL], bx	;@05C99
	jb	@@2	;@05C9D
	or	word ptr ds:[OVERLAY_PUBLICS_FOUND], 2	;@05C9F
@@2:	mov	si, offset S_EXENAME	;@05CA4
	mov	ah, 0	;@05CA7
	mov	word ptr ds:[HASH_NAME_SEGMENT], NAMES_SEGMENT	;@05CA9
	call	LOOK_UP_SYMBOL	;@05CAD
	mov	word ptr ds:[EXENAME_SYMBOL], bx	;@05CB0
	jb	@@3	;@05CB4
	or	word ptr ds:[OVERLAY_PUBLICS_FOUND], 4	;@05CB6
@@3:	mov	si, offset S_EXEDATE	;@05CBB
	mov	ah, 0	;@05CBE
	mov	word ptr ds:[HASH_NAME_SEGMENT], NAMES_SEGMENT	;@05CC0
	call	LOOK_UP_SYMBOL	;@05CC4
	mov	word ptr ds:[EXEDATE_SYMBOL], bx	;@05CC7
	jb	@@4	;@05CCB
	or	word ptr ds:[OVERLAY_PUBLICS_FOUND], 8	;@05CCD
@@4:	cmp	word ptr ds:[OVERLAY_PUBLICS_FOUND], 0	;@05CD2
ifdef	TC101
	jne	@@13	;~04EEC
else
	jne	@@5	;@05CD7
endif
	jmp	@@11	;@05CD9
ifdef	TC101
@@13:	mov	di, 18h	;~04EF1
	push	di	;~04EF4
	mov	di, MODULE_POOLS	;~04EF5
	call	ALLOC_FROM_POOL	;~04EF8
else
@@5:	push	bx	;@05CDC
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]	;@05CDD
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]	;@05CE1
	add	di, 18h	;@05CE4
	cmp	di, word ptr [bx]	;@05CE7
	jbe	@@6	;@05CE9
	call	POOL_ALLOC_CHAIN	;@05CEB
	pop	bx	;@05CEE
endif
	jae	@@7	;@05CEF
	call	FAIL_POOL_FULL	;@05CF1
ifndef	TC101
@@6:	xchg	word ptr [bx+PL_FREE], di	;@05CF4
	RELOADSEG	es, <bx+4>	;+49B6
	pop	bx	;@05CF7
endif
@@7:	mov	dx, di	;@05CF8
	mov	ax, word ptr ds:[OVRINFO_NAME]	;@05CFA
	stosw	;@05CFD
	mov	ax, word ptr ds:[SEGDEF_TABLE_END]	;@05CFE
	stosw	;@05D01
	mov	ax, word ptr ds:[EXTERN_TABLE_END]	;@05D02
	stosw	;@05D05
	mov	ax, word ptr ds:[MODULE_GROUPS_END]	;@05D06
	stosw	;@05D09
	mov	ax, word ptr ds:[DEBUG_SCOPE_TABLE_END]	;@05D0A
	stosw	;@05D0D
	mov	ax, 1	;@05D0E
	stosw	;@05D11
	mov	al, 0	;@05D12
	stosw	;@05D14
	stosw	;@05D15
	stosb	;@05D16
	mov	bx, word ptr ds:[EXEINFO_NAME]	;@05D17
	mov	ax, word ptr ds:[NAME_NUMBER_COUNTER]	;@05D1B
	inc	ax	;@05D1E
	mov	word ptr ds:[NAME_NUMBER_COUNTER], ax	;@05D1F
	push	bx	;@05D22
	and	bx, 3	;@05D23
	shl	bx, 1	;@05D26
	shl	bx, 1	;@05D28
	shl	bx, 1	;@05D2A
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@05D2C
	pop	bx	;@05D30
	mov	word ptr es:[bx], ax	;@05D31
	call	ALLOCATE_SEGMENT	;@05D34
	mov	word ptr es:[di+SD_NAME], bx	;@05D37
	mov	ax, word ptr ds:[OVRINFO_NAME]	;@05D3A
	mov	word ptr es:[di+SD_CLASS], ax	;@05D3D
	mov	byte ptr es:[di+SD_ACBP], 68h	;@05D41
	mov	word ptr es:[di+SD_MODULE], dx	;@05D46
	mov	word ptr ds:[EXEINFO_SEGMENT], di	;@05D4A
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 1	;@05D4E
	je	@@8	;@05D54
	mov	bx, word ptr ds:[SEGTABLE_SYMBOL]	;@05D56
	call	@@12	;@05D5A
@@8:	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 2	;@05D5D
	je	@@9	;@05D63
	mov	bx, word ptr ds:[SEGTABEND_SYMBOL]	;@05D65
	call	@@12	;@05D69
@@9:	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 4	;@05D6C
	je	@@10	;@05D72
	mov	bx, word ptr ds:[EXENAME_SYMBOL]	;@05D74
	call	@@12	;@05D78
@@10:	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 8	;@05D7B
	je	@@11	;@05D81
	mov	bx, word ptr ds:[EXEDATE_SYMBOL]	;@05D83
	call	@@12	;@05D87
@@11:	ret	;@05D8A
@@12:	push	bx	;@05D8B
	and	bx, 3	;@05D8C
	shl	bx, 1	;@05D8F
	shl	bx, 1	;@05D91
	shl	bx, 1	;@05D93
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@05D95
	pop	bx	;@05D99
	mov	word ptr es:[bx], di	;@05D9A
	and	byte ptr es:[bx+SY_FLAGS], 0FFh-SYF_EXTERNAL	;@05D9D
	mov	word ptr es:[bx+SY_MODULE], dx	;@05DA2
	ret	;@05DA6
; FIND_SYMBOL_DEBUG_SCOPE frame: push bp / mov bp,sp, no locals; ret 4. Caller: push di (symbol), push bx (module).
FMS_MODULE	equ	4	; argument: the module entry whose 11h-byte DEBUG_SCOPE_ENTRYs are searched (pushed last, BX)
FMS_SYMBOL	equ	6	; argument: the symbol entry to match, compared to each entry's extern (pushed first, DI)
; FIND_SYMBOL_DEBUG_SCOPE: carry clear and ES:SI at the DEBUG_SCOPE_ENTRY
; (DEBUG_SCOPE_TABLE_SEG) of module [bp+FMS_MODULE] whose external slot holds symbol [bp+FMS_SYMBOL]; carry set when there is none.
; bug (read, not run): the end of the module's entries is the start of the next module's. For a module that ends a full
; pool of module entries the next pool is taken from SI, which is no longer the module but an offset in the table.
FIND_SYMBOL_DEBUG_SCOPE:	push	bp	;@05DA7
	mov	bp, sp	;@05DA8
	push	bx	;@05DAA
	push	cx	;@05DAB
	push	di	;@05DAC
	mov	si, word ptr [bp+FMS_MODULE]	;@05DAD
ifdef	TC101
	LOADTAB	es, MODULE_POOL_SEGMENTS	;~04FB8
else
	push	si	;@05DB0
	and	si, 3	;@05DB1
	shl	si, 1	;@05DB4
	shl	si, 1	;@05DB6
	shl	si, 1	;@05DB8
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@05DBA
	pop	si	;@05DBE
	mov	di, si	;@05DBF
	and	di, 3	;@05DC1
	shl	di, 1	;@05DC4
	shl	di, 1	;@05DC6
	shl	di, 1	;@05DC8
	lea	di, [di+MODULE_POOLS]	;@05DCA
endif
	xor	bx, bx	;@05DCE
	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@05DD0
	mov	bx, word ptr cs:MODULE_ENTRY_SIZES[bx]	;@05DD4
	add	bx, si	;@05DD9
	mov	si, word ptr es:[si+MD_DEBUG_SCOPE_BASE]	;@05DDB
ifdef	TC101
	cmp	bx, word ptr ds:[CURRENT_MODULE_NUMBER]	;~04FCD
	je	@@3	;~04FD1
else
	cmp	bx, word ptr [di+PL_FREE]	;@05DDF
	je	@@2	;@05DE2
endif
@@1:	mov	bx, word ptr es:[bx+MD_DEBUG_SCOPE_BASE]	;@05DE4
	jmp	short @@4	;@05DE8
ifndef	TC101
@@2:	cmp	di, SYMBOL_POOL2_FREE-2	;@05DEA
	ja	@@3	;@05DEE
	mov	bx, si	;@05DF0
	and	bx, 3	;@05DF2
	inc	bx	;@05DF5
	push	bx	;@05DF6
	and	bx, 3	;@05DF7
	shl	bx, 1	;@05DFA
	shl	bx, 1	;@05DFC
	shl	bx, 1	;@05DFE
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@05E00
	pop	bx	;@05E04
	jmp	@@1	;@05E05
endif
@@3:	mov	bx, word ptr ds:[DEBUG_SCOPE_TABLE_END]	;@05E07
@@4:	cmp	si, bx	;@05E0B
	jae	@@5	;@05E0D
	LOADTAB	es, <DEBUG_SCOPE_TABLE_SEG>	;@05E0F
	mov	di, word ptr es:[si]	;@05E13
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@05E16
	mov	di, word ptr es:[di]	;@05E1A
	cmp	di, word ptr [bp+FMS_SYMBOL]	;@05E1D
	je	@@6	;@05E20
	add	si, size DEBUG_SCOPE_ENTRY	;@05E22
	jmp	@@4	;@05E25
@@5:	stc	;@05E27
	jmp	short @@7	;@05E28
@@6:	LOADTAB	es, <DEBUG_SCOPE_TABLE_SEG>	;@05E2A
	clc	;@05E2E
@@7:	pop	di	;@05E2F
	pop	cx	;@05E30
	pop	bx	;@05E31
	mov	sp, bp	;@05E32
	pop	bp	;@05E34
	ret	4	;@05E35
; RESOLVE_COMMUNALS frame: push bp / mov bp,sp / sub sp,90h; ES:DI = symbol (register). It walks a communal symbol's per-module definitions and keeps the largest far/near one (typed: the first module's); @@19 is the conflict warning.
CC_SIZE_LOW	equ	-90h	; low word of the largest communal size so far; to SY_COMMUNAL_SIZE. Its high word is at -0Eh, not next to it
CC_NAME_BUFFER	equ	-8Eh	; 80h-byte buffer: the other module's name as ASCIZ (PASCAL_TO_ASCIZ), appended to the warning text
CC_SIZE_HIGH	equ	-0Eh	; high word of the largest size
CC_RELOC_COUNT	equ	-0Ch	; CM_RELOC_COUNT of the communal record being looked at, kept as the best one's
CC_BEST_RELOC_COUNT	equ	-0Ah	; CM_RELOC_COUNT of the chosen communal record; added to the segment's SG_FIXUP_COUNT, EXE_RELOC_COUNT and the module's MD_RELOC_COUNT
CC_KIND	equ	-8	; communal kind: SY_SEGMENT at first, then the chosen record's CM_SEGMENT: a segment entry, FFFEh far or FFFFh near
CC_MODULE	equ	-6	; module entry of the chosen definition, FFFFh none yet; named in the warning
; RESOLVE_COMMUNALS: resolve a communal symbol from its COMMUNAL_RECs of linked modules: far/near,
; the largest (a tie goes to the one later in the list); typed, the last in the list, the first
; module to define it (the list is pushed at its head); keep its size and module in the symbol and link the symbol into its segment's
; publics; fold the debug counts of an external's DEBUG_SCOPE_ENTRY into its module.  Warns
; "%s conflicts with module %s" when two linked modules' definitions disagree: a far/near kind
; that differs from the one chosen so far (it then returns without resolving the symbol), or
; typed communals of different sizes (it warns and goes on).
RESOLVE_COMMUNALS:	push	bp	;@05E38
	mov	bp, sp	;@05E39
	sub	sp, 90h	;@05E3B
	push	si	;@05E3F
	push	di	;@05E40
	xor	ax, ax	;@05E41
	mov	word ptr [bp+CC_SIZE_LOW], ax	;@05E43
	mov	word ptr [bp+CC_SIZE_HIGH], ax	;@05E47
	mov	word ptr [bp+CC_BEST_RELOC_COUNT], ax	;@05E4A
	dec	ax	;@05E4D
	mov	word ptr [bp+CC_MODULE], ax	;@05E4E
	mov	ax, word ptr es:[di]	;@05E51
	mov	word ptr [bp+CC_KIND], ax	;@05E54
	mov	si, word ptr es:[di+SY_COMMUNAL_LIST]	;@05E57
ifdef	TC100
	jmp	short @@1
endif
@@1:	cmp	si, -1	;@05E5B
	JFAR	jae, jb, @@6	;@05E5E
	LOADTAB	es, <COMMUNAL_LIST_SEG>	;@05E60
	mov	ax, word ptr es:[si+CM_RELOC_COUNT]	;@05E64
	mov	word ptr [bp+CC_RELOC_COUNT], ax	;@05E68
	mov	ax, word ptr es:[si+CM_SIZE]	;@05E6B
	mov	bx, word ptr es:[si+CM_MODULE]	;@05E6F
	mov	cx, word ptr es:[si+CM_SIZE+2]	;@05E73
	mov	dx, word ptr es:[si+CM_SEGMENT]	;@05E77
	mov	si, word ptr es:[si]	;@05E7B
ifdef	TC101
	LOADTAB	es, MODULE_POOL_SEGMENTS	;~05050
else
	push	bx	;@05E7E
	and	bx, 3	;@05E7F
	shl	bx, 1	;@05E82
	shl	bx, 1	;@05E84
	shl	bx, 1	;@05E86
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@05E88
	pop	bx	;@05E8C
endif
	cmp	word ptr es:[bx+MD_LINK_ORDER], 2	;@05E8D
	jb	@@1	;@05E92
	cmp	word ptr [bp+CC_KIND], -2	;@05E94
	jb	@@4	;@05E98
	cmp	dx, word ptr [bp+CC_KIND]	;@05E9A
	je	@@2	;@05E9D
	jmp	@@17	;@05E9F
@@2:	cmp	cx, word ptr [bp+CC_SIZE_HIGH]	;@05EA2
	jb	@@1	;@05EA5
	jne	@@3	;@05EA7
	cmp	ax, word ptr [bp+CC_SIZE_LOW]	;@05EA9
	jb	@@1	;@05EAD
@@3:	mov	word ptr [bp+CC_SIZE_LOW], ax	;@05EAF
	mov	word ptr [bp+CC_MODULE], bx	;@05EB3
	mov	word ptr [bp+CC_SIZE_HIGH], cx	;@05EB6
	mov	ax, word ptr [bp+CC_RELOC_COUNT]	;@05EB9
	mov	word ptr [bp+CC_BEST_RELOC_COUNT], ax	;@05EBC
	mov	word ptr [bp+CC_KIND], dx	;@05EBF
	jmp	@@1	;@05EC2
@@4:	cmp	word ptr [bp+CC_MODULE], -1	;@05EC4
	je	@@3	;@05EC8
	cmp	ax, word ptr [bp+CC_SIZE_LOW]	;@05ECA
	jne	@@5	;@05ECE
	cmp	cx, word ptr [bp+CC_SIZE_HIGH]	;@05ED0
	jne	@@5	;@05ED3
	jmp	@@3	;@05ED5
@@5:	call	@@19	;@05ED7
	jmp	@@3	;@05EDA
ifdef	TC100
@@6:
else
@@6:	cmp	word ptr [bp+CC_MODULE], -1	;@05EDC
	jne	@@7	;@05EE0
	jmp	@@16	;@05EE2
endif
@@7:	push	di	;@05EE5
	and	di, 3	;@05EE6
	shl	di, 1	;@05EE9
	shl	di, 1	;@05EEB
	shl	di, 1	;@05EED
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@05EEF
	pop	di	;@05EF3
	mov	ax, word ptr [bp+CC_SIZE_LOW]	;@05EF4
	mov	word ptr es:[di+SY_COMMUNAL_SIZE], ax	;@05EF8
	mov	ax, word ptr [bp+CC_SIZE_HIGH]	;@05EFC
	mov	word ptr es:[di+SY_COMMUNAL_SIZE+2], ax	;@05EFF
	mov	bx, word ptr [bp+CC_MODULE]	;@05F03
	mov	word ptr es:[di+SY_MODULE], bx	;@05F06
	mov	si, word ptr [bp+CC_KIND]	;@05F0A
	mov	word ptr es:[di], si	;@05F0D
	mov	word ptr es:[di+SY_NEXT_IN_SEGMENT], 0FFFFh	;@05F10
	cmp	si, -2	;@05F16
	jb	@@8	;@05F19
	jmp	@@16	;@05F1B
@@8:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@05F1E
	mov	cx, word ptr es:[si+SG_PUBLICS]	;@05F22
	cmp	cx, -1	;@05F26
	je	@@9	;@05F29
	mov	cx, di	;@05F2B
	xchg	word ptr es:[si+SG_PUBLICS], cx	;@05F2D
	push	di	;@05F31
	and	di, 3	;@05F32
	shl	di, 1	;@05F35
	shl	di, 1	;@05F37
	shl	di, 1	;@05F39
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@05F3B
	pop	di	;@05F3F
	mov	word ptr es:[di+SY_NEXT_IN_SEGMENT], cx	;@05F40
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@05F44
@@9:	mov	cx, word ptr [bp+CC_BEST_RELOC_COUNT]	;@05F48
	add	word ptr es:[si+SG_FIXUP_COUNT], cx	;@05F4B
	add	word ptr ds:[EXE_RELOC_COUNT], cx	;@05F4F
	mov	bx, word ptr [bp+CC_MODULE]	;@05F53
ifndef	TC101
	push	bx	;@05F56
	and	bx, 3	;@05F57
	shl	bx, 1	;@05F5A
	shl	bx, 1	;@05F5C
	shl	bx, 1	;@05F5E
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@05F60
	pop	bx	;@05F64
	add	word ptr es:[bx+MD_RELOC_COUNT], cx	;@05F65
endif
	push	di	;@05F69
	push	bx	;@05F6A
	call	FIND_SYMBOL_DEBUG_SCOPE	;@05F6B
ifdef	TC101
	jb	@@16	;~05122
else
	jae	@@10	;@05F6E
	jmp	@@16	;@05F70
endif
@@10:	mov	di, bx	;@05F73
	mov	al, byte ptr es:[si+DSC_DEBUG_KIND]	;@05F75
	mov	bx, word ptr es:[si+DSC_SOURCE_COUNT]	;@05F79
	mov	cx, word ptr es:[si+DSC_LINE_COUNT]	;@05F7D
	mov	dx, word ptr es:[si+DSC_SYMBOL_COUNT]	;@05F81
ifdef	TC101
	push	word ptr es:[si+DSC_CORREL_COUNT]	;~05136
	push	word ptr es:[si+DSC_SCOPE_COUNT]	;~0513A
	LOADTAB	es, MODULE_POOL_SEGMENTS	;~0513E
else
	push	word ptr es:[si+DSC_COVERAGE_SIZE]	;@05F85
	push	word ptr es:[si+DSC_COVERAGE_COUNT]	;@05F89
	push	word ptr es:[si+DSC_CORREL_COUNT]	;@05F8D
	push	word ptr es:[si+DSC_SCOPE_COUNT]	;@05F91
	push	di	;@05F95
	and	di, 3	;@05F96
	shl	di, 1	;@05F99
	shl	di, 1	;@05F9B
	shl	di, 1	;@05F9D
	LOADSEG	es, <di+MODULE_POOL_SEGMENTS>	;@05F9F
	pop	di	;@05FA3
endif
	cmp	byte ptr es:[di+MD_DEBUG_KIND], 0	;@05FA4
	jne	@@11	;@05FA9
	mov	byte ptr es:[di+MD_DEBUG_KIND], al	;@05FAB
@@11:	add	word ptr es:[di+MD_SOURCE_FILES], bx	;@05FAF
	pop	bx	;@05FB3
	add	word ptr es:[di+MD_SCOPE_COUNT], bx	;@05FB4
	pop	bx	;@05FB8
	add	word ptr es:[di+MD_CORRELATIONS], bx	;@05FB9
	add	word ptr es:[di+MD_LINE_COUNT], cx	;@05FBD
	mov	ax, word ptr es:[di+MD_CORRELATIONS]	;@05FC1
	cmp	ax, word ptr ds:[MAX_MODULE_CORRELATIONS]	;@05FC5
	jbe	@@12	;@05FC9
	mov	word ptr ds:[MAX_MODULE_CORRELATIONS], ax	;@05FCB
@@12:	cmp	dx, word ptr ds:[MAX_MODULE_LOCALS]	;@05FCE
	jbe	@@13	;@05FD2
	mov	word ptr ds:[MAX_MODULE_LOCALS], dx	;@05FD4
@@13:	add	word ptr es:[di+MD_SYMBOL_COUNT], dx	;@05FD8
ifndef	TC101
	pop	dx	;@05FDC
	add	word ptr es:[di+MD_COVERAGE_COUNT], dx	;@05FDD
	mov	dx, word ptr es:[di+MD_COVERAGE_COUNT]	;@05FE1
	cmp	dx, word ptr ds:[MAX_COVERAGE_RECORDS]	;@05FE5
	jbe	@@14	;@05FE9
	mov	word ptr ds:[MAX_COVERAGE_RECORDS], dx	;@05FEB
@@14:	pop	dx	;@05FEF
	add	word ptr es:[di+MD_COVERAGE_SIZE], dx	;@05FF0
	mov	dx, word ptr es:[di+MD_COVERAGE_SIZE]	;@05FF4
	cmp	dx, word ptr ds:[MAX_COVERAGE_OFFSETS]	;@05FF8
	jbe	@@15	;@05FFC
	mov	word ptr ds:[MAX_COVERAGE_OFFSETS], dx	;@05FFE
@@15:	LOADTAB	es, <DEBUG_SCOPE_TABLE_SEG>	;@06002
	mov	si, word ptr es:[si]	;@06006
	LOADTAB	es, <EXTERN_TABLE_SEG>	;@06009
	mov	si, word ptr es:[si]	;@0600D
	push	si	;@06010
	and	si, 3	;@06011
	shl	si, 1	;@06014
	shl	si, 1	;@06016
	shl	si, 1	;@06018
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@0601A
	pop	si	;@0601E
	mov	si, word ptr es:[si]	;@0601F
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06022
	or	byte ptr es:[si+SG_MARK], 1	;@06026
endif
@@16:	pop	di	;@0602B
	pop	si	;@0602C
	mov	sp, bp	;@0602D
	pop	bp	;@0602F
	ret	;@06030
@@17:	cmp	word ptr [bp+CC_MODULE], -1	;@06031
	jne	@@18	;@06035
	jmp	@@2	;@06037
@@18:	call	@@19	;@0603A
	jmp	@@16	;@0603D
@@19:	push	ax	;@0603F
	push	bx	;@06040
	push	cx	;@06041
	push	dx	;@06042
	push	si	;@06043
ifndef	TL3
	push	di	;@06044
endif
	push	di	;@06045
	push	di	;@06046
	and	di, 3	;@06047
	shl	di, 1	;@0604A
	shl	di, 1	;@0604C
	shl	di, 1	;@0604E
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@06050
	pop	di	;@06054
ifdef	IDE3
	mov	word ptr ds:[MESSAGE_KIND], 1
	mov	si, word ptr es:[di+SY_NAME]
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>
	pop	si
	cmp	byte ptr es:[si+NM_TEXT], 40h
	mov	di, MESSAGE_NAME_1
	je	@@30
	call	TAKE_NAME
	jmp	short @@31
@@30:	push	bx
	call	UNMANGLE_NAME
	pop	bx
@@31:	mov	si, word ptr [bp+CC_MODULE]
	LOADTAB	es, MODULE_POOL_SEGMENTS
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
	call	far ptr STRING_APPEND
	pop	bx
	push	bx
	push	ss
	lea	ax, [bp+CC_NAME_BUFFER]
	push	ax
	LOADTAB	es, MODULE_POOL_SEGMENTS
	mov	si, word ptr es:[bx]
	push	si
	and	si, 3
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
	call	far ptr STRING_APPEND
	push	ds
	mov	ax, MESSAGE_NAME_2
	push	ax
	push	ds
	mov	ax, MESSAGE_NAME_1
	push	ax
	mov	cx, 8
	mov	ax, M_CONFLICTS_WITH_MODULE
	call	DISPLAY_MESSAGE
	pop	bx
	pop	di
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
endif
ifdef	TC101
	push	word ptr es:[di+SY_NAME]	;~051A3
	call	BEGIN_WARNING	;~051A7
else
	mov	si, word ptr es:[di+SY_NAME]	;@06055
	push	si	;@06059
	and	si, 3	;@0605A
	shl	si, 1	;@0605D
	shl	si, 1	;@0605F
	shl	si, 1	;@06061
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@06063
endif
	pop	si	;@06067
ifdef	TC101
	call	PUT_SYMBOL_NAME	;~051AB
	call	PUT_INLINE	;~051AE
	db	11, ' in module '	;~051B1
	mov	si, bx	;~051BD
	call	PUT_OTHER_MODULE_NAME	;~051BF
	call	PUT_INLINE	;~051C2
	db	23, ' conflicts with module '	;~051C5
else
	cmp	byte ptr es:[si+NM_TEXT], 40h	;@06068
	mov	di, MESSAGE_NAME_1	;@0606D
	je	@@20	;@06070
	call	TAKE_NAME	;@06072
	jmp	short @@21	;@06075
@@20:	push	bx	;@06077
	call	UNMANGLE_NAME	;@06078
	pop	bx	;@0607B
endif
@@21:	mov	si, word ptr [bp+CC_MODULE]	;@0607C
ifdef	TC101
	call	PUT_OTHER_MODULE_NAME	;~051E0
	call	CLOSE_LINE	;~051E3
else
	push	si	;@0607F
	and	si, 3	;@06080
	shl	si, 1	;@06083
	shl	si, 1	;@06085
	shl	si, 1	;@06087
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@06089
	pop	si	;@0608D
	mov	si, word ptr es:[si]	;@0608E
	mov	di, MESSAGE_NAME_2	;@06091
	call	TAKE_NAME	;@06094
	push	bx	;@06097
	mov	ds, word ptr TABLES_SEGMENT	;@06098
	push	ds	;@0609D
	mov	ax, MESSAGE_NAME_2	;@0609E
	push	ax	;@060A1
	push	cs	;@060A2
	mov	ax, offset MODULE_ENTRY_SIZES+6	;@060A3
	push	ax	;@060A6
	OUTCALL	STRING_APPEND	;@060A7
	pop	bx	;@060AC
	push	bx	;@060AD
	push	ss	;@060AE
	lea	ax, [bp+CC_NAME_BUFFER]	;@060AF
	push	ax	;@060B3
	push	bx	;@060B4
	and	bx, 3	;@060B5
	shl	bx, 1	;@060B8
	shl	bx, 1	;@060BA
	shl	bx, 1	;@060BC
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@060BE
	pop	bx	;@060C2
	mov	si, word ptr es:[bx]	;@060C3
	push	si	;@060C6
	and	si, 3	;@060C7
	shl	si, 1	;@060CA
	shl	si, 1	;@060CC
	shl	si, 1	;@060CE
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@060D0
	pop	si	;@060D4
	inc	si	;@060D5
	inc	si	;@060D6
	push	es	;@060D7
	push	si	;@060D8
	call	PASCAL_TO_ASCIZ	;@060D9
	push	ds	;@060DC
	mov	ax, MESSAGE_NAME_2	;@060DD
	push	ax	;@060E0
	push	ss	;@060E1
	lea	ax, [bp+CC_NAME_BUFFER]	;@060E2
	push	ax	;@060E6
	OUTCALL	STRING_APPEND	;@060E7
	push	ds	;@060EC
	mov	ax, MESSAGE_NAME_2	;@060ED
	push	ax	;@060F0
	push	ds	;@060F1
	mov	ax, MESSAGE_NAME_1	;@060F2
	push	ax	;@060F5
	mov	cx, 8	;@060F6
	push	cx	;@060F9
	mov	ax, M_CONFLICTS_WITH_MODULE	;@060FA
	push	ax	;@060FD
	call	WARNING	;@060FE
	pop	bx	;@06101
endif
	pop	di	;@06102
ifndef	TC101
	pop	di	;@06103
endif
	pop	si	;@06104
	pop	dx	;@06105
	pop	cx	;@06106
	pop	bx	;@06107
	pop	ax	;@06108
	ret	;@06109
; ALLOCATE_COMMUNAL frame: push bp / mov bp,sp / sub sp,0Ah; DI = symbol (register). Places a communal symbol in a segment (near: c_COMDEF in DGROUP; far: FAR_BSS segments named by @@14).
CTB_MODULE	equ	-2	; the symbol's module (SY_MODULE), FFFFh = none; stored as SD_MODULE of the new segments
CTB_SIZE_LOW	equ	-4	; low word of the communal size, SY_COMMUNAL_SIZE
CTB_SIZE_HIGH	equ	-6	; high word of the communal size
CTB_KIND	equ	-8	; SY_SEGMENT: segment entry, FFFEh far or FFFFh near; FFFFh is the only case reported as over 64K
CTB_FIRST_SEGMENT	equ	-0Ah	; first far segment entry made for this symbol, FFFFh until one is made; becomes SY_SEGMENT
; ALLOCATE_COMMUNAL: give the communal symbol DI its place (after RESOLVE_COMMUNALS; nothing,
; SYF_COMMUNAL kept, when SY_MODULE is then FFFFh). Far (SY_SEGMENT FFFEh): new FAR_BSS
; segments _COMDEF_xx_ (letters from COMDEF_NAME_COUNTER, no group) of up to 64K each (ACBP 60h,
; then 20h), added to the sort list; the symbol at offset 0 of the first. Near (FFFFh): the end
; of the _COMDEF_ segment in DGROUP (class BSS, ACBP 48h, made once, NEAR_COMDEF_SEGMENT, added to
; the sort list); any other SY_SEGMENT: the end of that segment; the segment grows by the size,
; and the near one reaching 64K (not USE32_PROCESSING) gives "Common segment exceeds 64K" once.
; Clears SYF_COMMUNAL when placed.
ALLOCATE_COMMUNAL:	push	bp	;@0610A
	mov	bp, sp	;@0610B
ifdef	TC101
	lea	sp, [bp-6]	;~051F0
else
	sub	sp, 0Ah	;@0610D
	mov	word ptr [bp+CTB_FIRST_SEGMENT], 0FFFFh	;@06110
endif
	push	ax	;@06115
	push	bx	;@06116
	push	cx	;@06117
	push	dx	;@06118
	push	si	;@06119
	push	di	;@0611A
	call	RESOLVE_COMMUNALS	;@0611B
	mov	si, di	;@0611E
	push	si	;@06120
	and	si, 3	;@06121
	shl	si, 1	;@06124
	shl	si, 1	;@06126
	shl	si, 1	;@06128
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@0612A
	pop	si	;@0612E
	mov	ax, word ptr es:[si+SY_MODULE]	;@0612F
	mov	word ptr [bp+CTB_MODULE], ax	;@06133
	cmp	ax, 0FFFFh	;@06136
	jne	@@1	;@06139
	jmp	@@12	;@0613B
@@1:	mov	ax, word ptr es:[si+SY_COMMUNAL_SIZE]	;@0613E
	mov	word ptr [bp+CTB_SIZE_LOW], ax	;@06142
ifdef	IDE
	mov	word ptr [bp-6], 0	;+4ED9
else
	mov	ax, word ptr es:[si+SY_COMMUNAL_SIZE+2]	;@06145
	mov	word ptr [bp+CTB_SIZE_HIGH], ax	;@06149
endif
	mov	di, word ptr es:[si]	;@0614C
ifndef	TC101
	mov	word ptr [bp+CTB_KIND], di	;@0614F
endif
	cmp	di, -2	;@06152
	jae	@@2	;@06155
	jmp	@@10	;@06157
@@2:	jne	@@8	;@0615A
ifdef	TC101
	mov	ax, word ptr ds:[COMDEF_NAME_COUNTER]	;~05237
	inc	ax	;~0523A
	mov	word ptr ds:[COMDEF_NAME_COUNTER], ax	;~0523B
	mov	dl, 1Ah	;~0523E
	div	dl	;~05240
	add	ax, 4141h	;~05242
	push	si	;~05245
	mov	si, COMDEF_NAME_TEXT	;~05246
	mov	byte ptr [si], 0Bh	;~05249
	mov	word ptr [si+1], 435Fh	;~0524C
	mov	word ptr [si+3], 4D4Fh	;~05251
	mov	word ptr [si+5], 4544h	;~05256
	mov	word ptr [si+7], 5F46h	;~0525B
	mov	word ptr [si+9], ax	;~05260
	mov	byte ptr [si+0Bh], 5Fh	;~05263
	mov	ah, 80h	;~05267
	mov	word ptr ds:[HASH_NAME_SEGMENT], ds	;~05269
	call	LOOKUP_COUNTED_NAME	;~0526D
	push	bx	;~05270
	call	ALLOCATE_SEGMENT	;~05271
	pop	bx	;~05274
	mov	word ptr es:[di+SD_NAME], bx	;~05275
	mov	word ptr es:[di+SG_FRAME], 0FFFFh	;~05279
	mov	al, 60h	;~0527F
	pop	si	;~05281
	mov	dx, word ptr ds:[ENDBSS_NAME]	;~05282
	jmp	short @@17	;~05286
else
	mov	dx, word ptr [bp+CTB_SIZE_HIGH]	;@0615C
	mov	ax, word ptr [bp+CTB_SIZE_LOW]	;@0615F
	mov	cx, 60h	;@06162
	jmp	short @@5	;@06165
@@3:	cmp	dx, 1	;@06167
	jb	@@7	;@0616A
	ja	@@4	;@0616C
	cmp	ax, 0	;@0616E
	je	@@7	;@06171
@@4:	push	dx	;@06173
	push	ax	;@06174
	mov	dx, 1	;@06175
	xor	ax, ax	;@06178
	call	@@14	;@0617A
	mov	cx, 20h	;@0617D
	pop	ax	;@06180
	pop	dx	;@06181
	sub	ax, 0	;@06182
	sbb	dx, 1	;@06185
	jmp	short @@5	;@06188
@@5:	cmp	dx, 0	;@0618A
	ja	@@3	;@0618D
	cmp	ax, 0	;@0618F
	jne	@@3	;@06192
@@6:	xor	ax, ax	;@06194
	push	si	;@06196
	and	si, 3	;@06197
	shl	si, 1	;@0619A
	shl	si, 1	;@0619C
	shl	si, 1	;@0619E
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@061A0
	pop	si	;@061A4
	mov	word ptr es:[si+SY_COMMUNAL_SIZE+2], ax	;@061A5
	mov	word ptr es:[si+SY_COMMUNAL_SIZE], ax	;@061A9
	mov	ax, word ptr [bp+CTB_FIRST_SEGMENT]	;@061AD
	mov	word ptr es:[si], ax	;@061B0
	and	byte ptr es:[si+SY_FLAGS], 0FFh-SYF_COMMUNAL	;@061B3
	jmp	@@12	;@061B8
@@7:	call	@@14	;@061BB
	jmp	@@6	;@061BE
endif
@@8:	mov	di, word ptr ds:[NEAR_COMDEF_SEGMENT]	;@061C0
	cmp	di, -1	;@061C4
	jne	@@10	;@061C7
	call	ALLOCATE_SEGMENT	;@061C9
	mov	word ptr ds:[NEAR_COMDEF_SEGMENT], di	;@061CC
	mov	ax, word ptr ds:[COMDEF_NAME]	;@061D0
	mov	word ptr es:[di+SD_NAME], ax	;@061D3
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@061D6
endif
	mov	ax, word ptr ds:[DGROUP_NAME]	;@061DA
	mov	word ptr es:[di+SG_FRAME], ax	;@061DD
ifdef	TC101
	mov	al, 48h	;~052A6
endif
	mov	dx, word ptr ds:[BSS_NAME]	;@061E0
ifndef	TC101
	mov	al, 48h	;@061E4
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@061E6
endif
@@17:	mov	byte ptr es:[di+SD_ACBP], al	;@061EA
	mov	word ptr es:[di+SD_CLASS], dx	;@061EE
	mov	ax, word ptr [bp+CTB_MODULE]	;@061F2
	mov	word ptr es:[di+SD_MODULE], ax	;@061F5
	xchg	ax, di	;@061F9
	push	ax	;@061FA
	mov	di, 2	;@061FB
	push	di	;@061FE
	mov	di, SORT_LIST_END-2	;@061FF
	call	ALLOC_FROM_POOL	;@06202
	jae	@@9	;@06205
	call	FAIL_POOL_FULL	;@06207
@@9:	pop	ax	;@0620A
	mov	word ptr es:[di], ax	;@0620B
	xchg	ax, di	;@0620E
@@10:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0620F
	mov	ax, word ptr es:[di+SD_LENGTH]	;@06213
	push	ax	;@06217
	add	ax, word ptr [bp+CTB_SIZE_LOW]	;@06218
	mov	word ptr es:[di+SD_LENGTH], ax	;@0621B
ifdef	IDE
ifndef	IDE3
	jb	@@13	;+4FCA
endif
else
	mov	al, byte ptr es:[di+SD_LENGTH_HI]	;@0621F
	mov	ah, 0	;@06223
	push	ax	;@06225
	adc	ax, word ptr [bp+CTB_SIZE_HIGH]	;@06226
	mov	byte ptr es:[di+SD_LENGTH_HI], al	;@06229
ifndef	TC101
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@0622D
	jne	@@11	;@06232
	cmp	ax, 0	;@06234
	jne	@@13	;@06237
endif
endif
@@11:	push	si	;@06239
	and	si, 3	;@0623A
	shl	si, 1	;@0623D
	shl	si, 1	;@0623F
	shl	si, 1	;@06241
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@06243
	pop	si	;@06247
ifdef	IDE
	pop	word ptr es:[si+4]	;+4FE2
else
	pop	word ptr es:[si+SY_COMMUNAL_SIZE+2]	;@06248
endif
ifndef	IDE
	pop	word ptr es:[si+SY_COMMUNAL_SIZE]	;@0624C
endif
	mov	word ptr es:[si], di	;@06250
	and	byte ptr es:[si+SY_FLAGS], 0FFh-SYF_COMMUNAL	;@06253
@@12:	pop	di	;@06258
	pop	si	;@06259
	pop	dx	;@0625A
	pop	cx	;@0625B
	pop	bx	;@0625C
	pop	ax	;@0625D
	mov	sp, bp	;@0625E
	pop	bp	;@06260
	ret	;@06261
ifndef	TC101
@@13:	cmp	word ptr [bp+CTB_KIND], -1	;@06262
	jne	@@11	;@06266
	cmp	word ptr ds:[COMMON_OVER_64K_REPORTED], -1	;@06268
	jne	@@11	;@0626D
	mov	word ptr ds:[COMMON_OVER_64K_REPORTED], 1	;@0626F
	push	ax	;@06275
	push	bx	;@06276
	push	cx	;@06277
	push	dx	;@06278
	push	si	;@06279
	push	di	;@0627A
	xor	ax, ax	;@0627B
	push	ax	;@0627D
	mov	ax, M_COMMON_OVER_64K	;@0627E
	push	ax	;@06281
	call	ERROR	;@06282
	pop	di	;@06285
	pop	si	;@06286
	pop	dx	;@06287
	pop	cx	;@06288
	pop	bx	;@06289
	pop	ax	;@0628A
	jmp	@@11	;@0628B
@@14:	push	cx	;@0628D
	push	dx	;@0628E
	push	ax	;@0628F
	push	cx	;@06290
	mov	ax, word ptr ds:[COMDEF_NAME_COUNTER]	;@06291
	inc	ax	;@06294
	mov	word ptr ds:[COMDEF_NAME_COUNTER], ax	;@06295
	mov	dl, 1Ah	;@06298
	div	dl	;@0629A
	add	ax, 4141h	;@0629C
	push	si	;@0629F
	mov	si, COMDEF_NAME_TEXT	;@062A0
	mov	byte ptr [si], 0Bh	;@062A3
	mov	word ptr [si+1], 435Fh	;@062A6
	mov	word ptr [si+3], 4D4Fh	;@062AB
	mov	word ptr [si+5], 4544h	;@062B0
	mov	word ptr [si+7], 5F46h	;@062B5
	mov	word ptr [si+9], ax	;@062BA
	mov	byte ptr [si+0Bh], 5Fh	;@062BD
	mov	ah, 80h	;@062C1
	mov	word ptr ds:[HASH_NAME_SEGMENT], ds	;@062C3
	call	LOOKUP_COUNTED_NAME	;@062C7
	push	bx	;@062CA
	call	ALLOCATE_SEGMENT	;@062CB
	pop	bx	;@062CE
	mov	word ptr es:[di], bx	;@062CF
	mov	ax, word ptr ds:[NAME_NUMBER_COUNTER]	;@062D2
	inc	ax	;@062D5
	mov	word ptr ds:[NAME_NUMBER_COUNTER], ax	;@062D6
	push	bx	;@062D9
	and	bx, 3	;@062DA
	shl	bx, 1	;@062DD
	shl	bx, 1	;@062DF
	shl	bx, 1	;@062E1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@062E3
	pop	bx	;@062E7
	mov	word ptr es:[bx], ax	;@062E8
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@062EB
	mov	word ptr es:[di], 0FFFFh	;@062EF
	pop	si	;@062F4
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@062F5
	pop	cx	;@062F9
	mov	byte ptr es:[di+SD_ACBP], cl	;@062FA
	mov	dx, word ptr ds:[FAR_BSS_NAME]	;@062FE
	mov	word ptr es:[di+SD_CLASS], dx	;@06302
	mov	ax, word ptr [bp+CTB_MODULE]	;@06306
	mov	word ptr es:[di+SD_MODULE], ax	;@06309
	xchg	ax, di	;@0630D
	push	ax	;@0630E
	mov	di, 2	;@0630F
	push	di	;@06312
	mov	di, SORT_LIST_END-2	;@06313
	call	ALLOC_FROM_POOL	;@06316
	jae	@@15	;@06319
	call	FAIL_POOL_FULL	;@0631B
@@15:	pop	ax	;@0631E
	mov	word ptr es:[di], ax	;@0631F
	xchg	ax, di	;@06322
	pop	ax	;@06323
	pop	dx	;@06324
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06325
	mov	word ptr es:[di+SD_LENGTH], ax	;@06329
	mov	byte ptr es:[di+SD_LENGTH_HI], dl	;@0632D
	cmp	word ptr [bp+CTB_FIRST_SEGMENT], -1	;@06331
	jne	@@16	;@06335
	mov	word ptr [bp+CTB_FIRST_SEGMENT], di	;@06337
@@16:	pop	cx	;@0633A
	ret	;@0633B
endif
; ALLOCATE_COMMUNALS: ALLOCATE_COMMUNAL for every communal symbol that is not local or
; external, in all four symbol pools (the link-order test is dead: SY_FLAGS is never just 1
; here); then empty and trim the communal record table (COMMUNAL_LIST_SEG).
ALLOCATE_COMMUNALS:	push	ax	;@0633C
	push	bx	;@0633D
	push	cx	;@0633E
	push	dx	;@0633F
	push	si	;@06340
	push	di	;@06341
	xor	di, di	;@06342
	push	di	;@06344
	mov	bx, SYMBOL_POOL0_FREE-2	;@06345
@@1:	push	di	;@06348
	and	di, 3	;@06349
	shl	di, 1	;@0634C
	shl	di, 1	;@0634E
	shl	di, 1	;@06350
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@06352
	pop	di	;@06356
	jmp	short @@5	;@06357
@@2:	test	byte ptr es:[di+SY_FLAGS], SYF_LOCAL or SYF_EXTERNAL	;@06359
	jne	@@4	;@0635E
	test	byte ptr es:[di+SY_FLAGS], SYF_COMMUNAL	;@06360
ifndef	TC101
	je	@@4	;@06365
	push	bx	;@06367
	mov	bx, word ptr es:[di+SY_MODULE]	;@06368
	push	bx	;@0636C
	and	bx, 3	;@0636D
	shl	bx, 1	;@06370
	shl	bx, 1	;@06372
	shl	bx, 1	;@06374
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@06376
	pop	bx	;@0637A
	mov	ax, word ptr es:[bx+MD_LINK_ORDER]	;@0637B
	pop	bx	;@0637F
	push	di	;@06380
	and	di, 3	;@06381
	shl	di, 1	;@06384
	shl	di, 1	;@06386
	shl	di, 1	;@06388
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@0638A
	pop	di	;@0638E
	cmp	ax, 2	;@0638F
	jae	@@3	;@06392
	cmp	byte ptr es:[di+SY_FLAGS], 1	;@06394
endif
	je	@@4	;@06399
@@3:	call	ALLOCATE_COMMUNAL	;@0639B
@@4:	add	di, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@0639E
@@5:	cmp	di, word ptr [bx+PL_FREE]	;@063A2
	jb	@@2	;@063A5
	cmp	bx, SYMBOL_POOL2_FREE-2	;@063A7
	ja	@@6	;@063AB
	add	bx, 8	;@063AD
	pop	di	;@063B0
	inc	di	;@063B1
	push	di	;@063B2
ifdef	TLINKX
	jmp	@@1	;=061E1
else
	JMPN	@@1	;@063B3
endif
@@6:	pop	ax	;@063B5
	mov	word ptr ds:[COMMUNAL_LIST_END], 0	;@063B6
	mov	di, COMMUNAL_LIST_LIMIT	;@063BC
	call	TRIM_TABLE	;@063BF
	pop	di	;@063C2
	pop	si	;@063C3
	pop	dx	;@063C4
	pop	cx	;@063C5
	pop	bx	;@063C6
	pop	ax	;@063C7
	ret	;@063C8
ifdef	TC101
; PROCESS_MODULE: link module entry SI and, first, every module it needs, unless that is done.
PROCESS_MODULE:	LOADTAB	es, MODULE_POOL_SEGMENTS	;~05370
endif
; PROCESS_MODULE frame: frame opened in the middle, after the done check: @@1: push bp / mov bp,sp / sub sp,2; recursive; SI = module (register).
PM_NEXT_MODULE	equ	-2	; the module entry after this one, whose start offsets end this one's extern and segment ranges; FFFFh when this is the current (last) module
ifndef	TC101
; PROCESS_MODULE: link module entry SI and, first, every module it needs, unless it is
; already done (MD_LINK_ORDER 2 or more). AX = running relocation total (adds MD_RELOC_COUNT),
; DX = running link order number. Marks it in progress (2), then for each of its extern slots
; sets SYF_REFERENCED in the symbol; a defined public's module (SY_MODULE) is processed in
; turn; in NE output an imported symbol gets IMP_REFERENCED = FFFFh. Then gives the module the
; next order number (DX+1 into MD_LINK_ORDER) and appends its segment entries to the sort list
; (SORT_LIST_SEG); DEBSYM/DEBTYP class segments are dropped instead (SD_ACBP FFh).
PROCESS_MODULE:	push	si	;@063C9
	and	si, 3	;@063CA
	shl	si, 1	;@063CD
	shl	si, 1	;@063CF
	shl	si, 1	;@063D1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@063D3
	pop	si	;@063D7
endif
	cmp	word ptr es:[si+MD_LINK_ORDER], 2	;@063D8
ifdef	TC101
	jb	@@17	;~05379
else
	jb	@@1	;@063DD
endif
	ret	;@063DF
ifndef	TC101
@@1:	push	bp	;@063E0
	mov	bp, sp	;@063E1
	sub	sp, 2	;@063E3
endif
@@17:	push	bx	;@063E6
	push	cx	;@063E7
	push	di	;@063E8
ifndef	TC101
	mov	di, si	;@063E9
	and	di, 3	;@063EB
	shl	di, 1	;@063EE
	shl	di, 1	;@063F0
	shl	di, 1	;@063F2
	lea	di, [di+MODULE_POOLS]	;@063F4
endif
	mov	word ptr es:[si+MD_LINK_ORDER], 2	;@063F8
	push	si	;@063FE
ifndef	TC101
	add	ax, word ptr es:[si+MD_RELOC_COUNT]	;@063FF
	cmp	si, word ptr ds:[CURRENT_MODULE_NUMBER]	;@06403
	jne	@@2	;@06407
	mov	cx, word ptr ds:[EXTERN_LIST_TAIL]	;@06409
	add	cx, 2	;@0640D
	mov	word ptr [bp+PM_NEXT_MODULE], 0FFFFh	;@06410
	jmp	short @@3	;@06415
endif
@@2:	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@06417
	mov	bh, 0	;@0641B
ifdef	TC101
	LOADTAB	es, MODULE_POOL_SEGMENTS	;~0538C
	add	ax, word ptr es:[si+MD_RELOC_COUNT]	;~05390
endif
	mov	bx, word ptr cs:MODULE_ENTRY_SIZES[bx]	;@0641D
ifndef	TC101
	push	si	;@06422
	add	si, bx	;@06423
	mov	word ptr [bp+PM_NEXT_MODULE], si	;@06425
	cmp	si, word ptr [di+PL_FREE]	;@06428
	pop	si	;@0642B
	jae	@@6	;@0642C
endif
	mov	cx, word ptr es:[bx+si+MD_EXTERN_BASE]	;@0642E
@@3:	mov	bx, word ptr es:[si+MD_EXTERN_BASE]	;@06432
@@4:	cmp	bx, cx	;@06436
ifdef	TC101
	jae	@@18	;~053A3
else
	jb	@@5	;@06438
	jmp	@@9	;@0643A
endif
@@5:	LOADTAB	es, <EXTERN_TABLE_SEG>	;@0643D
	mov	si, word ptr es:[bx]	;@06441
	push	si	;@06444
	and	si, 3	;@06445
	shl	si, 1	;@06448
	shl	si, 1	;@0644A
	shl	si, 1	;@0644C
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@0644E
	pop	si	;@06452
	or	byte ptr es:[si+SY_FLAGS], SYF_REFERENCED	;@06453
	test	byte ptr es:[si+SY_FLAGS], SYF_COMMUNAL or SYF_EXTERNAL	;@06458
	jne	@@8	;@0645D
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0645F
	je	@@7	;@06464
	test	byte ptr es:[si+SY_FLAGS], SYF_IMPORTED	;@06466
	je	@@7	;@0646B
	mov	si, word ptr es:[si+SY_IMPORT]	;@0646D
	LOADTAB	es, <IMPORT_TABLE_SEG>	;@06471
	mov	word ptr es:[si+IMP_REFERENCED], 0FFFFh	;@06475
	jmp	short @@8	;@0647B
@@6:	mov	bx, word ptr es:[si+MD_EXTERN_BASE]	;@0647D
	add	di, 8	;@06481
	push	si	;@06484
	and	si, 3	;@06485
	inc	si	;@06488
	push	si	;@06489
	and	si, 3	;@0648A
	shl	si, 1	;@0648D
	shl	si, 1	;@0648F
	shl	si, 1	;@06491
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@06493
	pop	si	;@06497
	mov	cx, word ptr es:[si+MD_EXTERN_BASE]	;@06498
	mov	word ptr [bp+PM_NEXT_MODULE], si	;@0649C
	pop	si	;@0649F
	push	si	;@064A0
	and	si, 3	;@064A1
	shl	si, 1	;@064A4
	shl	si, 1	;@064A6
	shl	si, 1	;@064A8
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@064AA
	pop	si	;@064AE
endif
ifdef	TLINKX
	jmp	@@4	;=062DD
else
ifndef	TC101
	JMPN	@@4	;@064AF
endif
endif
@@7:	mov	si, word ptr es:[si+SY_MODULE]	;@064B1
	call	PROCESS_MODULE	;@064B5
@@8:	add	bx, 2	;@064B8
	jmp	@@4	;@064BB
ifdef	TC101
@@18:	LOADTAB	es, MODULE_POOL_SEGMENTS	;~053D3
else
@@9:	pop	si	;@064BE
	push	si	;@064BF
	and	si, 3	;@064C0
	shl	si, 1	;@064C3
	shl	si, 1	;@064C5
	shl	si, 1	;@064C7
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@064C9
endif
	pop	si	;@064CD
	inc	dx	;@064CE
	mov	word ptr es:[si+MD_LINK_ORDER], dx	;@064CF
ifdef	TC101
	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;~053DD
	mov	bh, 0	;~053E1
	mov	bx, word ptr cs:MODULE_ENTRY_SIZES[bx]	;~053E3
	mov	cx, word ptr es:[bx+si+MD_SEGMENT_BASE]	;~053E8
	mov	bx, word ptr es:[si+MD_SEGMENT_BASE]	;~053EC
else
	mov	bx, word ptr es:[si+MD_SEGMENT_BASE]	;@064D3
	push	si	;@064D7
	mov	si, word ptr [bp+PM_NEXT_MODULE]	;@064D8
	cmp	si, -1	;@064DB
	jne	@@10	;@064DE
	mov	cx, word ptr ds:[LAST_SEGMENT_ENTRY]	;@064E0
	add	cx, size SEGMENT_ENTRY	;@064E4
	jmp	short @@11	;@064E7
@@10:	push	si	;@064E9
	and	si, 3	;@064EA
	shl	si, 1	;@064ED
	shl	si, 1	;@064EF
	shl	si, 1	;@064F1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@064F3
	pop	si	;@064F7
	mov	cx, word ptr es:[si+MD_SEGMENT_BASE]	;@064F8
@@11:	pop	si	;@064FC
endif
@@12:	cmp	bx, cx	;@064FD
	jae	@@16	;@064FF
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06501
	push	ax	;@06505
	mov	ax, word ptr es:[bx+SD_CLASS]	;@06506
	cmp	ax, word ptr ds:[DEBSYM_NAME]	;@0650A
	je	@@15	;@0650E
	cmp	ax, word ptr ds:[DEBTYP_NAME]	;@06510
	je	@@15	;@06514
	pop	ax	;@06516
	mov	di, 2	;@06517
	push	di	;@0651A
	mov	di, SORT_LIST_END-2	;@0651B
	call	ALLOC_FROM_POOL	;@0651E
	jae	@@13	;@06521
	call	FAIL_POOL_FULL	;@06523
@@13:	mov	word ptr es:[di], bx	;@06526
@@14:	add	bx, size SEGMENT_ENTRY	;@06529
	jmp	@@12	;@0652C
@@15:	pop	ax	;@0652E
	mov	byte ptr es:[bx+SD_ACBP], 0FFh	;@0652F
	jmp	@@14	;@06534
@@16:	pop	di	;@06536
	pop	cx	;@06537
	pop	bx	;@06538
ifndef	TC101
	mov	sp, bp	;@06539
	pop	bp	;@0653B
endif
	ret	;@0653C
; PROCESS_MODULES: (a phase of PERFORM_LINK) PROCESS_MODULE the start module (START_MODULE; in NE
; output not when it is an unneeded library module, MD_LINK_ORDER 1), then every module entry
; still at MD_LINK_ORDER 0, up to LAST_MODULE_ENTRY. Stores the last order number in
; MODULE_ORDER_COUNTER and the relocation total in EXE_RELOC_COUNT, then calls ALLOCATE_COMMUNALS.
PROCESS_MODULES:	xor	ax, ax	;@0653D
	mov	dx, 2	;@0653F
	mov	si, word ptr ds:[START_MODULE]	;@06542
	cmp	si, -1	;@06546
ifdef	TC101
	je	@@8	;~05438
else
	je	@@2	;@06549
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0654B
	jne	@@1	;@06550
	push	si	;@06552
	and	si, 3	;@06553
	shl	si, 1	;@06556
	shl	si, 1	;@06558
	shl	si, 1	;@0655A
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@0655C
	pop	si	;@06560
	cmp	word ptr es:[si+MD_LINK_ORDER], 1	;@06561
	je	@@2	;@06566
endif
@@1:	call	PROCESS_MODULE	;@06568
ifndef	TC101
@@2:	push	di	;@0656B
endif
@@8:	xor	si, si	;@0656C
ifdef	TC101
	jmp	short @@11	;~0543F
@@9:	LOADTAB	es, MODULE_POOL_SEGMENTS	;~05441
else
	push	si	;@0656E
	mov	di, MODULE_POOLS	;@0656F
	push	si	;@06572
	and	si, 3	;@06573
	shl	si, 1	;@06576
	shl	si, 1	;@06578
	shl	si, 1	;@0657A
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@0657C
	pop	si	;@06580
endif
@@3:	cmp	word ptr es:[si+MD_LINK_ORDER], 0	;@06581
ifdef	TC101
	jne	@@10	;~0544A
else
	jne	@@4	;@06586
endif
	call	PROCESS_MODULE	;@06588
ifdef	TC101
	LOADTAB	es, MODULE_POOL_SEGMENTS	;~0544F
else
@@4:	cmp	si, word ptr ds:[LAST_MODULE_ENTRY]	;@0658B
	je	@@7	;@0658F
	push	si	;@06591
	and	si, 3	;@06592
	shl	si, 1	;@06595
	shl	si, 1	;@06597
	shl	si, 1	;@06599
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@0659B
	pop	si	;@0659F
endif
@@10:	mov	bl, byte ptr es:[si+MD_DEBUG_KIND]	;@065A0
	mov	bh, 0	;@065A4
	add	si, word ptr cs:MODULE_ENTRY_SIZES[bx]	;@065A6
ifdef	TC101
@@11:	cmp	si, word ptr ds:[CURRENT_MODULE_NUMBER]	;~0545E
	jb	@@9	;~05462
else
	cmp	si, word ptr [di+PL_FREE]	;@065AB
	jae	@@5	;@065AE
	push	si	;@065B0
	add	si, size MODULE_ENTRY	;@065B1
	cmp	si, -80h	;@065B4
	pop	si	;@065B7
	jb	@@3	;@065B8
@@5:	cmp	di, MODULE_POOL2_FREE-2	;@065BA
	jbe	@@6	;@065BE
	jmp	short @@7	;@065C0
@@6:	add	di, 8	;@065C2
	and	si, 3	;@065C5
	inc	si	;@065C8
	push	si	;@065C9
	and	si, 3	;@065CA
	shl	si, 1	;@065CD
	shl	si, 1	;@065CF
	shl	si, 1	;@065D1
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@065D3
	pop	si	;@065D7
	jmp	@@3	;@065D8
@@7:	add	sp, 2	;@065DA
	pop	di	;@065DD
endif
	mov	word ptr ds:[MODULE_ORDER_COUNTER], dx	;@065DE
	mov	word ptr ds:[EXE_RELOC_COUNT], ax	;@065E2
	call	ALLOCATE_COMMUNALS	;@065E5
	ret	;@065E8
; CHECK_OVR_PREPARE: (a phase of PERFORM_LINK, with overlays) look up `__OvrPrepare`; when it is a
; defined public whose module is not linked yet (MD_LINK_ORDER below 2), link that module
; (PROCESS_MODULE), updating MODULE_ORDER_COUNTER and adding to EXE_RELOC_COUNT.
CHECK_OVR_PREPARE:	mov	si, offset S_OVRPREPARE	;@065E9
	mov	ah, 0	;@065EC
	mov	word ptr ds:[HASH_NAME_SEGMENT], NAMES_SEGMENT	;@065EE
	call	LOOK_UP_SYMBOL	;@065F2
	jb	@@1	;@065F5
	push	bx	;@065F7
	and	bx, 3	;@065F8
	shl	bx, 1	;@065FB
	shl	bx, 1	;@065FD
	shl	bx, 1	;@065FF
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@06601
	pop	bx	;@06605
	test	byte ptr es:[bx+SY_FLAGS], SYF_COMMUNAL or SYF_EXTERNAL	;@06606
	jne	@@1	;@0660B
	mov	bx, word ptr es:[bx+SY_MODULE]	;@0660D
ifdef	TC101
	LOADTAB	es, MODULE_POOL_SEGMENTS	;~05497
else
	push	bx	;@06611
	and	bx, 3	;@06612
	shl	bx, 1	;@06615
	shl	bx, 1	;@06617
	shl	bx, 1	;@06619
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@0661B
	pop	bx	;@0661F
endif
	cmp	word ptr es:[bx+MD_LINK_ORDER], 2	;@06620
	jae	@@1	;@06625
	mov	dx, word ptr ds:[MODULE_ORDER_COUNTER]	;@06627
	mov	si, bx	;@0662B
	xor	ax, ax	;@0662D
	call	PROCESS_MODULE	;@0662F
	mov	word ptr ds:[MODULE_ORDER_COUNTER], dx	;@06632
	add	word ptr ds:[EXE_RELOC_COUNT], ax	;@06636
@@1:	ret	;@0663A
; COMPARE_SEGMENT_ORDER: the SORT comparison PERFORM_LINK uses on the segment list (SORT_LIST_SEG)
; after LINK_COMBINED_SEGMENTS: carry set when segment SI sorts before DI (SORT reads only
; carry); ES left at SORT_LIST_SEG. Absolute segments (SD_ACBP align bits 0) come first, then
; by class (SD_CLASS): class FFFFh first; with overlays the OVYDATA_NAME and then
; OVERLAY_CLASS_NAME classes last; with DOSSEG (DOSSEG_ORDER) classes ending in CODE first
; (ENDCODE last of them), STACK last, other DGROUP segments after non-DGROUP ones, BEGDATA
; first and BSS last (two classes of one such kind are not ordered); otherwise by the number
; NUMBER_NAME_AND_CLASS gave the class name. In one class: by the segment name's number, then the
; DOSSEG _TEXT segment (DOSSEG_TEXT_SEGMENT) first, then entry order.
COMPARE_SEGMENT_ORDER:	push	bx	;@0663B
	push	ax	;@0663C
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0663D
	test	byte ptr es:[si+SD_ACBP], 0E0h	;@06641
	je	@@1	;@06646
	test	byte ptr es:[di+SD_ACBP], 0E0h	;@06648
	je	@@2	;@0664D
ifdef	TC101
	mov	ax, word ptr es:[si+SD_CLASS]	;~054C8
endif
	mov	bx, word ptr es:[di+SD_CLASS]	;@0664F
ifndef	TC101
	mov	ax, word ptr es:[si+SD_CLASS]	;@06653
endif
	cmp	ax, bx	;@06657
	je	@@3	;@06659
	cmp	ax, 0FFFFh	;@0665B
	je	@@1	;@0665E
	cmp	bx, -1	;@06660
	je	@@2	;@06663
ifndef	TC100
	cmp	byte ptr ds:[OVERLAYS_PRESENT], 0	;@06665
ifdef	IDE
	je	@@8	;+549C
else
	je	@@7	;@0666A
endif
endif
	cmp	ax, word ptr ds:[OVERLAY_CLASS_NAME]	;@0666C
	je	@@2	;@06670
	cmp	bx, word ptr ds:[OVERLAY_CLASS_NAME]	;@06672
	je	@@1	;@06676
	cmp	ax, word ptr ds:[OVYDATA_NAME]	;@06678
	je	@@2	;@0667C
	cmp	bx, word ptr ds:[OVYDATA_NAME]	;@0667E
ifdef	IDE
	jne	@@8	;+54B4
else
	jne	@@7	;@06682
endif
@@1:	stc	;@06684
	jmp	short @@6	;@06685
@@2:	clc	;@06687
	jmp	short @@6	;@06688
@@3:	mov	ax, word ptr es:[si+SD_NAME]	;@0668A
	cmp	ax, word ptr es:[di+SD_NAME]	;@0668D
ifdef	IDE4
	je	@@5	;+54C2
else
ifdef	TC101
	je	@@5	;~0550B
else
	je	@@4	;@06690
endif
endif
	push	ax	;@06692
	mov	bx, word ptr es:[di+SD_NAME]	;@06693
	push	bx	;@06696
	and	bx, 3	;@06697
	shl	bx, 1	;@0669A
	shl	bx, 1	;@0669C
	shl	bx, 1	;@0669E
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@066A0
	pop	bx	;@066A4
	mov	ax, word ptr es:[bx]	;@066A5
	pop	bx	;@066A8
	push	bx	;@066A9
	and	bx, 3	;@066AA
	shl	bx, 1	;@066AD
	shl	bx, 1	;@066AF
	shl	bx, 1	;@066B1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@066B3
	pop	bx	;@066B7
	cmp	word ptr es:[bx], ax	;@066B8
	jmp	short @@6	;@066BB
@@4:
ifndef	IDE
ifndef	TC101
	cmp	byte ptr ds:[DOSSEG_ORDER], 1	;@066BD
	jne	@@5	;@066C2
	mov	ax, word ptr ds:[DOSSEG_TEXT_SEGMENT]	;@066C4
	cmp	si, ax	;@066C7
	je	@@1	;@066C9
	cmp	di, ax	;@066CB
	je	@@2	;@066CD
endif
endif
@@5:	cmp	si, di	;@066CF
@@6:	lahf	;@066D1
	LOADTAB	es, <SORT_LIST_SEG>	;@066D2
	sahf	;@066D6
	pop	ax	;@066D7
	pop	bx	;@066D8
	ret	;@066D9
@@7:
ifndef	IDE
	cmp	byte ptr ds:[DOSSEG_ORDER], 1	;@066DA
	je	@@9	;@066DF
endif
@@8:	push	word ptr es:[si+SD_CLASS]	;@066E1
	mov	bx, word ptr es:[di+SD_CLASS]	;@066E5
	push	bx	;@066E9
	and	bx, 3	;@066EA
	shl	bx, 1	;@066ED
	shl	bx, 1	;@066EF
	shl	bx, 1	;@066F1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@066F3
	pop	bx	;@066F7
	mov	ax, word ptr es:[bx]	;@066F8
	pop	bx	;@066FB
	push	bx	;@066FC
	and	bx, 3	;@066FD
	shl	bx, 1	;@06700
	shl	bx, 1	;@06702
	shl	bx, 1	;@06704
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@06706
	pop	bx	;@0670A
	cmp	word ptr es:[bx], ax	;@0670B
	jmp	@@6	;@0670E
ifndef	IDE
@@9:	push	si	;@06710
	push	di	;@06711
	push	cx	;@06712
	push	si	;@06713
	push	di	;@06714
	mov	si, word ptr es:[si+SD_CLASS]	;@06715
	mov	di, word ptr es:[di+SD_CLASS]	;@06719
	push	si	;@0671D
	and	si, 3	;@0671E
	shl	si, 1	;@06721
	shl	si, 1	;@06723
	shl	si, 1	;@06725
	mov	es, word ptr [si+NAME_POOL_SEGMENTS]	;@06727
	pop	si	;@0672B
	xor	cx, cx	;@0672C
	mov	al, byte ptr es:[si+NM_LENGTH]	;@0672E
	and	ax, 3Fh	;@06732
	cmp	ax, 4	;@06735
	jb	@@10	;@06738
	add	si, ax	;@0673A
	cmp	word ptr es:[si-1], 4F43h	;@0673C
	jne	@@10	;@06742
	cmp	word ptr es:[si+1], 4544h	;@06744
	jne	@@10	;@0674A
	inc	cl	;@0674C
@@10:	push	di	;@0674E
	and	di, 3	;@0674F
	shl	di, 1	;@06752
	shl	di, 1	;@06754
	shl	di, 1	;@06756
	mov	es, word ptr [di+NAME_POOL_SEGMENTS]	;@06758
	pop	di	;@0675C
	mov	al, byte ptr es:[di+NM_LENGTH]	;@0675D
	and	ax, 3Fh	;@06761
	cmp	ax, 4	;@06764
	jb	@@11	;@06767
	add	di, ax	;@06769
	cmp	word ptr es:[di-1], 4F43h	;@0676B
	jne	@@11	;@06771
	cmp	word ptr es:[di+1], 4544h	;@06773
	jne	@@11	;@06779
	inc	ch	;@0677B
@@11:	pop	di	;@0677D
	pop	si	;@0677E
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@0677F
	cmp	ch, cl	;@06783
	je	@@12	;@06785
	jmp	@@27	;@06787
@@12:	and	cx, cx	;@0678A
	jne	@@19	;@0678C
	mov	ax, word ptr ds:[STACK_NAME]	;@0678E
	cmp	ax, word ptr es:[si+SD_CLASS]	;@06791
	jne	@@13	;@06795
	inc	cl	;@06797
@@13:	cmp	ax, word ptr es:[di+SD_CLASS]	;@06799
	jne	@@14	;@0679D
	inc	ch	;@0679F
@@14:	cmp	cl, ch	;@067A1
	je	@@15	;@067A3
	jmp	@@27	;@067A5
@@15:	and	cx, cx	;@067A8
	je	@@16	;@067AA
	jmp	@@28	;@067AC
@@16:	xor	cx, cx	;@067AF
	mov	ax, word ptr ds:[DGROUP_NAME]	;@067B1
ifndef	TC101
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@067B4
endif
	cmp	ax, word ptr es:[si+SG_FRAME]	;@067B8
	jne	@@17	;@067BB
	inc	cl	;@067BD
@@17:	cmp	ax, word ptr es:[di+SG_FRAME]	;@067BF
	jne	@@18	;@067C2
	inc	ch	;@067C4
@@18:	cmp	cl, ch	;@067C6
	jne	@@27	;@067C8
	and	cx, cx	;@067CA
	jne	@@22	;@067CC
	pop	cx	;@067CE
	pop	di	;@067CF
	pop	si	;@067D0
ifndef	TC101
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@067D1
endif
	jmp	@@8	;@067D5
@@19:	xor	cx, cx	;@067D8
	mov	ax, word ptr ds:[ENDCODE_NAME]	;@067DA
ifndef	TC101
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@067DD
endif
	cmp	ax, word ptr es:[si+SD_CLASS]	;@067E1
	jne	@@20	;@067E5
	inc	cl	;@067E7
@@20:	cmp	ax, word ptr es:[di+SD_CLASS]	;@067E9
	jne	@@21	;@067ED
	inc	ch	;@067EF
@@21:	cmp	cl, ch	;@067F1
	jne	@@27	;@067F3
	jmp	short @@28	;@067F5
@@22:	xor	cx, cx	;@067F7
	mov	ax, word ptr ds:[BEGDATA_NAME]	;@067F9
ifndef	TC101
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@067FC
endif
	cmp	ax, word ptr es:[si+SD_CLASS]	;@06800
	jne	@@23	;@06804
	inc	cl	;@06806
@@23:	cmp	ax, word ptr es:[di+SD_CLASS]	;@06808
	jne	@@24	;@0680C
	inc	ch	;@0680E
@@24:	cmp	ch, cl	;@06810
	jne	@@27	;@06812
	and	cx, cx	;@06814
	jne	@@28	;@06816
	xor	cx, cx	;@06818
	mov	ax, word ptr ds:[BSS_NAME]	;@0681A
	cmp	ax, word ptr es:[si+SD_CLASS]	;@0681D
	jne	@@25	;@06821
	inc	cl	;@06823
@@25:	cmp	ax, word ptr es:[di+SD_CLASS]	;@06825
	jne	@@26	;@06829
	inc	ch	;@0682B
@@26:	cmp	cl, ch	;@0682D
	jne	@@27	;@0682F
	and	cx, cx	;@06831
	jne	@@28	;@06833
	pop	cx	;@06835
	pop	di	;@06836
	pop	si	;@06837
	jmp	@@8	;@06838
ifdef	TC101
	cmp	cl, ch	;~05697
else
	db	3Ah, 0CDh	;@0683B
endif
@@27:	pop	cx	;@0683D
	pop	di	;@0683E
	pop	si	;@0683F
	jmp	@@6	;@06840
@@28:	xor	al, al	;@06843
	jmp	@@27	;@06845
endif
; ASSIGN_STUB_OFFSETS: BX = stub segment entry, DI = overlay segment entry (ES =
; SEGMENT_TABLE_SEG). Points the overlay segment at its stub (SG_STUB_SEGMENT), gives each of
; its publics a 5-byte stub entry (SY_STUB_OFFSET) from the stub's current length (SD_LENGTH,
; 20h for a new stub), moves them onto the stub's SG_PUBLICS chain, and stores the new length.
ASSIGN_STUB_OFFSETS:	push	ax	;@06847
	push	cx	;@06848
	push	si	;@06849
	mov	ax, word ptr es:[bx+SG_PUBLICS]	;@0684A
	mov	si, word ptr es:[di+SG_PUBLICS]	;@0684E
	mov	word ptr es:[di+SG_STUB_SEGMENT], bx	;@06852
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06856
endif
	mov	cx, word ptr es:[bx+SD_LENGTH]	;@0685A
@@1:	cmp	si, -1	;@0685E
	je	@@2	;@06861
	push	si	;@06863
	and	si, 3	;@06864
	shl	si, 1	;@06867
	shl	si, 1	;@06869
	shl	si, 1	;@0686B
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@0686D
	pop	si	;@06871
	push	word ptr es:[si+SY_NEXT_IN_SEGMENT]	;@06872
	mov	word ptr es:[si+SY_STUB_OFFSET], cx	;@06876
	mov	word ptr es:[si+SY_NEXT_IN_SEGMENT], ax	;@0687A
	mov	ax, si	;@0687E
	add	cx, 5	;@06880
	pop	si	;@06883
	jmp	@@1	;@06884
@@2:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06886
	mov	word ptr es:[bx+SG_PUBLICS], ax	;@0688A
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0688E
endif
	mov	word ptr es:[bx+SD_LENGTH], cx	;@06892
	pop	si	;@06896
	pop	cx	;@06897
	pop	ax	;@06898
	ret	;@06899
; MAKE_STUB_SEGMENTS frame: push bp / mov bp,sp / lea sp,[bp-6]; no arguments; [bp-6] unused.
MSS_TABLE_END	equ	-2	; SEGDEF_TABLE_END at the start, so that the stub entries added during the loop are not visited
MSS_KIND	equ	-4	; byte: SEGMENT_CLASS_KIND of the segment; 3 or more = overlay
; MAKE_STUB_SEGMENTS: walk each combined-segment list (SG_NEXT_COMBINED, from
; LINK_COMBINED_SEGMENTS), giving every member the head's SG_GROUP_NAME and clearing the links to
; FFFFh. When the head is of overlay kind (SEGMENT_CLASS_KIND 3 or 4) first make one stub segment
; entry for the list (ALLOCATE_SEGMENT: the head's name and module, class STUBSEG, ACBP 60h,
; length 20h), append it to the sort list (SORT_LIST_SEG), and give publics stub entries in it
; (ASSIGN_STUB_OFFSETS): the head's, and for kind 3 every member's too. Stub entries made here
; are not visited (MSS_TABLE_END).
MAKE_STUB_SEGMENTS:	push	bp	;@0689A
	mov	bp, sp	;@0689B
	lea	sp, [bp-6]	;@0689D
	push	si	;@068A0
	push	di	;@068A1
	xor	si, si	;@068A2
	mov	ax, word ptr ds:[SEGDEF_TABLE_END]	;@068A4
	mov	word ptr [bp+MSS_TABLE_END], ax	;@068A7
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@068AA
	jmp	short @@3	;@068AE
ifdef	TL3
@@1:	jmp	short @@7	;~05704
else
@@1:	jmp	@@7	;@068B0
endif
@@2:	add	si, size SEGMENT_ENTRY	;@068B3
@@3:	cmp	si, word ptr [bp+MSS_TABLE_END]	;@068B6
	jae	@@1	;@068B9
	cmp	word ptr es:[si+SG_NEXT_COMBINED], -1	;@068BB
	je	@@2	;@068C0
	mov	dx, word ptr es:[si+SG_FRAME]	;@068C2
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@068C5
endif
	call	SEGMENT_CLASS_KIND	;@068C9
	mov	byte ptr [bp+MSS_KIND], al	;@068CC
	mov	di, si	;@068CF
	cmp	al, 3	;@068D1
	jl	@@5	;@068D3
	call	ALLOCATE_SEGMENT	;@068D5
	mov	byte ptr es:[di+SD_ACBP], 60h	;@068D8
	mov	cx, word ptr es:[si+SD_NAME]	;@068DD
	mov	word ptr es:[di+SD_NAME], cx	;@068E0
	mov	cx, word ptr es:[si+SD_MODULE]	;@068E3
	mov	word ptr es:[di+SD_MODULE], cx	;@068E7
	mov	cx, word ptr ds:[STUBSEG_NAME]	;@068EB
	mov	word ptr es:[di+SD_CLASS], cx	;@068EF
	mov	word ptr es:[di+SD_LENGTH], 20h	;@068F3
	mov	bx, di	;@068F9
	mov	di, 2	;@068FB
	push	di	;@068FE
	mov	di, SORT_LIST_END-2	;@068FF
	call	ALLOC_FROM_POOL	;@06902
	jae	@@4	;@06905
	call	FAIL_POOL_FULL	;@06907
@@4:	mov	word ptr es:[di], bx	;@0690A
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0690D
	mov	di, si	;@06911
	jmp	short @@6	;@06913
@@5:	mov	ax, 0FFFFh	;@06915
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06918
endif
	xchg	word ptr es:[di+SG_NEXT_COMBINED], ax	;@0691C
	cmp	ax, 0FFFEh	;@06920
	JFAR4	je, jne, @@2	;@06923
	xchg	ax, di	;@06925
	mov	word ptr es:[di+SG_FRAME], dx	;@06926
	cmp	byte ptr [bp+MSS_KIND], 3	;@06929
	jne	@@5	;@0692D
@@6:	call	ASSIGN_STUB_OFFSETS	;@0692F
	jmp	@@5	;@06932
@@7:	pop	di	;@06934
	pop	si	;@06935
	mov	sp, bp	;@06936
	pop	bp	;@06938
	ret	;@06939
; FIND_EARLIER_SEGMENT: BX = the first entry from BX up to SI that is a live, combinable
; segment (ACBP not FFh, combine bits not 0, not big) in the same group as SI (SG_GROUP_NAME,
; not FFFFh) or of the same name (AX = SI's SD_NAME) and class; BX >= SI when there is none.
; In that case, if SI has no group, a later combinable segment of the same name and class
; that has a group gives SI its group name.
FIND_EARLIER_SEGMENT:	push	cx	;@0693A
	push	dx	;@0693B
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0693C
endif
	mov	cx, word ptr es:[si+SG_FRAME]	;@06940
	jmp	short @@2	;@06943
ifndef	TC101
@@1:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06945
endif
@@8:	add	bx, size SEGMENT_ENTRY	;@06949
@@2:	cmp	bx, si	;@0694C
	jae	@@6	;@0694E
	cmp	cx, word ptr es:[bx+SG_FRAME]	;@06950
ifdef	TC101
	jne	@@9	;~0579B
else
	jne	@@3	;@06953
endif
	cmp	cx, -1	;@06955
ifdef	TC101
	jne	@@10	;~057A0
else
	jne	@@4	;@06958
@@3:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0695A
endif
@@9:	cmp	ax, word ptr es:[bx+SD_NAME]	;@0695E
ifdef	TC101
	jne	@@8	;~057A6
else
	jne	@@1	;@06961
endif
	mov	dx, word ptr es:[si+SD_CLASS]	;@06963
	cmp	dx, word ptr es:[bx+SD_CLASS]	;@06967
ifdef	TC101
	jne	@@8	;~057B0
else
	jne	@@1	;@0696B
@@4:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0696D
endif
@@10:	mov	dh, byte ptr es:[bx+SD_ACBP]	;@06971
	cmp	dh, 0FFh	;@06975
ifdef	TC101
	je	@@8	;~057B8
else
	je	@@1	;@06978
endif
	test	dh, 1Ch	;@0697A
ifdef	TC101
	je	@@8	;~057BD
else
	je	@@1	;@0697D
endif
	test	dh, 2	;@0697F
ifdef	TC101
	jne	@@8	;~057C2
else
	jne	@@1	;@06982
endif
@@5:	pop	dx	;@06984
	pop	cx	;@06985
	ret	;@06986
@@6:	cmp	cx, -1	;@06987
	jne	@@5	;@0698A
@@7:	add	bx, size SEGMENT_ENTRY	;@0698C
	cmp	bx, word ptr ds:[SEGDEF_TABLE_END]	;@0698F
	jae	@@5	;@06993
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06995
endif
	cmp	cx, word ptr es:[bx+SG_FRAME]	;@06999
	je	@@7	;@0699C
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@0699E
endif
	cmp	ax, word ptr es:[bx+SD_NAME]	;@069A2
	jne	@@7	;@069A5
	mov	dx, word ptr es:[si+SD_CLASS]	;@069A7
	cmp	dx, word ptr es:[bx+SD_CLASS]	;@069AB
	jne	@@7	;@069AF
	mov	dh, byte ptr es:[bx+SD_ACBP]	;@069B1
	cmp	dh, 0FFh	;@069B5
	je	@@7	;@069B8
	test	dh, 1Ch	;@069BA
	je	@@7	;@069BD
	test	dh, 2	;@069BF
	jne	@@7	;@069C2
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@069C4
endif
	mov	cx, word ptr es:[bx+SG_FRAME]	;@069C8
	mov	word ptr es:[si+SG_FRAME], cx	;@069CB
	jmp	@@5	;@069CE
; LINK_COMBINED_SEGMENTS: (a phase of PERFORM_LINK) drop the segments of library modules not linked
; (MD_LINK_ORDER 1: SD_ACBP = FFh; dropped segments are skipped); start every other segment's
; SG_NEXT_COMBINED list (FFFEh ends it) and link each combinable segment (combine bits not 0,
; not big) after the earlier segment FIND_EARLIER_SEGMENT finds (same name and class, or same
; group); an earlier segment without a group takes this one's. When both have groups and
; they differ, warning M_SEGMENT_IN_TWO_GROUPS (still linked). Ends with MAKE_STUB_SEGMENTS.
LINK_COMBINED_SEGMENTS:	push	bp	;@069D0
	mov	bp, sp	;@069D1
	push	si	;@069D3
	push	di	;@069D4
	xor	si, si	;@069D5
ifdef	TC101
	LOADTAB	es, SEGDEF_TABLE_SEG	;~0580E
endif
	jmp	short @@3	;@069D7
ifndef	TC101
@@1:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@069D9
endif
@@7:	mov	byte ptr es:[si+SD_ACBP], 0FFh	;@069DD
@@2:	add	si, size SEGMENT_ENTRY	;@069E2
@@3:	cmp	si, word ptr ds:[SEGDEF_TABLE_END]	;@069E5
	JFAR4	jae, jb, @@5	;@069E9
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@069EB
endif
	mov	dl, byte ptr es:[si+SD_ACBP]	;@069EF
	cmp	dl, 0FFh	;@069F3
	je	@@2	;@069F6
	mov	bx, word ptr es:[si+SD_MODULE]	;@069F8
ifdef	TC101
	LOADTAB	es, MODULE_POOL_SEGMENTS	;~0582D
else
	push	bx	;@069FC
	and	bx, 3	;@069FD
	shl	bx, 1	;@06A00
	shl	bx, 1	;@06A02
	shl	bx, 1	;@06A04
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@06A06
	pop	bx	;@06A0A
endif
	mov	ax, word ptr es:[bx+MD_LINK_ORDER]	;@06A0B
ifdef	TC101
	LOADTAB	es, SEGDEF_TABLE_SEG	;~05835
endif
	cmp	ax, 1	;@06A0F
ifdef	TC101
	je	@@7	;~0583C
else
	je	@@1	;@06A12
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06A14
endif
	mov	word ptr es:[si+SG_NEXT_COMBINED], 0FFFEh	;@06A18
	test	dl, 1Ch	;@06A1E
	je	@@2	;@06A21
	test	dl, 2	;@06A23
	jne	@@2	;@06A26
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06A28
endif
	mov	ax, word ptr es:[si+SD_NAME]	;@06A2C
	xor	bx, bx	;@06A2F
	call	FIND_EARLIER_SEGMENT	;@06A31
	cmp	bx, si	;@06A34
	jae	@@2	;@06A36
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06A38
endif
	mov	ax, word ptr es:[si+SG_FRAME]	;@06A3C
	cmp	ax, 0FFFFh	;@06A3F
	je	@@4	;@06A42
	cmp	word ptr es:[bx+SG_FRAME], ax	;@06A44
	je	@@4	;@06A47
	cmp	word ptr es:[bx+SG_FRAME], -1	;@06A49
	jne	@@6	;@06A4D
	mov	word ptr es:[bx+SG_FRAME], ax	;@06A4F
@@4:	mov	ax, si	;@06A52
	xchg	word ptr es:[bx+SG_NEXT_COMBINED], ax	;@06A54
	mov	word ptr es:[si+SG_NEXT_COMBINED], ax	;@06A58
ifdef	TLINKX
	jmp	@@2	;=0688C
else
	JMPN	@@2	;@06A5C
endif
@@5:	call	MAKE_STUB_SEGMENTS	;@06A5E
	pop	di	;@06A61
	pop	si	;@06A62
	mov	sp, bp	;@06A63
	pop	bp	;@06A65
	ret	;@06A66
@@6:	push	bx	;@06A67
	push	si	;@06A68
ifdef	TC101
	push	ax	;~0588C
	push	word ptr es:[bx+SG_FRAME]	;~0588D
else
	push	di	;@06A69
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06A6A
endif
	push	word ptr es:[si+SD_NAME]	;@06A6E
ifdef	IDE3
	mov	si, word ptr es:[bx+SG_FRAME]
	mov	di, MESSAGE_NAME_1
	call	TAKE_NAME
	push	ds
	mov	ax, MESSAGE_NAME_1
	push	ax
	mov	word ptr ds:[MESSAGE_KIND], 1
	mov	cx, 4
	mov	ax, M_SEGMENT_IN_TWO_GROUPS
	call	DISPLAY_MESSAGE
endif
ifdef	TC101
	call	BEGIN_WARNING	;~05895
	call	PUT_INLINE	;~05898
	db	8, 'Segment '	;~0589B
	pop	si	;~058A4
	call	WRITE_ENTRYS_NAME	;~058A5
	call	PUT_INLINE	;~058A8
	db	19, ' is in two groups: '	;~058AB
else
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06A71
	push	word ptr es:[bx]	;@06A75
	mov	di, MESSAGE_NAME_2	;@06A78
	mov	si, ax	;@06A7B
	call	TAKE_NAME	;@06A7D
	push	ds	;@06A80
	mov	ax, MESSAGE_NAME_2	;@06A81
	push	ax	;@06A84
	push	cs	;@06A85
	mov	ax, offset MODULE_ENTRY_SIZES+12h	;@06A86
	push	ax	;@06A89
	OUTCALL	STRING_APPEND	;@06A8A
	mov	di, MESSAGE_NAME_1	;@06A8F
	pop	si	;@06A92
	call	TAKE_NAME	;@06A93
	push	ds	;@06A96
	mov	ax, MESSAGE_NAME_2	;@06A97
	push	ax	;@06A9A
	push	ds	;@06A9B
	mov	ax, MESSAGE_NAME_1	;@06A9C
	push	ax	;@06A9F
	OUTCALL	STRING_APPEND	;@06AA0
endif
	pop	si	;@06AA5
ifdef	TC101
	call	WRITE_ENTRYS_NAME	;~058C0
	call	PUT_INLINE	;~058C3
	db	5, ' and '	;~058C6
	pop	si	;~058CC
	call	WRITE_ENTRYS_NAME	;~058CD
	call	CLOSE_LINE	;~058D0
else
	mov	di, MESSAGE_NAME_1	;@06AA6
	call	TAKE_NAME	;@06AA9
	push	ds	;@06AAC
	mov	ax, MESSAGE_NAME_2	;@06AAD
	push	ax	;@06AB0
	push	ds	;@06AB1
	mov	ax, MESSAGE_NAME_1	;@06AB2
	push	ax	;@06AB5
	mov	cx, 8	;@06AB6
	push	cx	;@06AB9
	mov	ax, M_SEGMENT_IN_TWO_GROUPS	;@06ABA
	push	ax	;@06ABD
	call	WARNING	;@06ABE
	pop	di	;@06AC1
endif
	pop	si	;@06AC2
	pop	bx	;@06AC3
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06AC4
ifdef	TLINKX
	jmp	@@4	;=068F8
else
	JMPN	@@4	;@06AC8
endif
; CHECK_SEGMENT_SIZE frame: push bp / mov bp,sp / sub sp,0Ch; no arguments; [bp-0Ch] unused. Lays out the segments that combine, in sort-list order, and checks 64K.
CSS_END_LOW	equ	-2	; low word of the segment's length, then of its combined end, aligned start + length; STACK_END_LOW for the stack
CSS_END_HIGH	equ	-4	; high word of the same
CSS_SORT_INDEX	equ	-6	; offset in the sort list (SORT_LIST_SEG) of the current segment
CSS_PACK_RECORD	equ	-8	; 6-byte pack-size record (PACK_SIZE_TABLE_SEG) of the current leader, updated with the end
CSS_KIND	equ	-0Ah	; byte: SEGMENT_CLASS_KIND of the segment; FFh = stack
; CHECK_SEGMENT_SIZE: (a phase of PERFORM_LINK) walk the sorted segment list and form the combined
; segments: each segment's SG_LEADER is itself, or the first of a run of non-absolute, non-
; private segments with the same name; public parts are aligned and added to the run's end,
; a common part (combine 18h or 1Ch) leaves the largest SD_LENGTH in the leader. Records the
; first stack-kind segment (STACK_SEGMENT) and the run's end at the last one (STACK_END_LOW/
; HIGH); with /P keeps each leader's combined size in the pack size table (PACK_SIZE_TABLE_SEG). A run
; that grows past 64K (not with USE32_PROCESSING) is error M_SEGMENT_OVER_64K, LINK_ERROR_FLAGS 4.
CHECK_SEGMENT_SIZE:	push	bp	;@06ACA
	mov	bp, sp	;@06ACB
ifdef	TC101
	sub	sp, 4	;~058DE
else
	sub	sp, 0Ch	;@06ACD
endif
ifndef	TC100
	push	dx	;@06AD0
endif
	push	si	;@06AD1
	push	di	;@06AD2
ifndef	TC101
	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@06AD3
	jne	@@1	;@06AD8
	mov	di, PACK_SIZE_TABLE_END-2	;@06ADA
	call	SET_UP_POOL	;@06ADD
endif
@@1:	xor	di, di	;@06AE0
	mov	cx, di	;@06AE2
	mov	bx, 0FFFFh	;@06AE4
@@2:	cmp	di, word ptr ds:[SORT_LIST_END]	;@06AE7
ifdef	TC101
	jb	@@22	;~058EF
else
	jb	@@3	;@06AEB
endif
	jmp	@@20	;@06AED
ifndef	TC101
@@3:	mov	word ptr [bp+CSS_SORT_INDEX], di	;@06AF0
endif
@@22:	LOADTAB	es, <SORT_LIST_SEG>	;@06AF3
	mov	si, word ptr es:[di]	;@06AF7
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06AFA
ifndef	TC101
	call	SEGMENT_CLASS_KIND	;@06AFE
	mov	byte ptr [bp+CSS_KIND], al	;@06B01
	cmp	al, 0FFh	;@06B04
	jne	@@4	;@06B06
	cmp	word ptr ds:[STACK_SEGMENT], -1	;@06B08
	jne	@@4	;@06B0D
	mov	word ptr ds:[STACK_SEGMENT], si	;@06B0F
endif
@@4:	mov	al, byte ptr es:[si+SD_ACBP]	;@06B13
	cmp	al, 0FFh	;@06B17
ifdef	TC100
	je	@@27
else
	jne	@@5	;@06B19
ifdef	TC101
	jmp	@@27	;~05906
else
	jmp	@@18	;@06B1B
endif
endif
@@5:	test	al, 0E0h	;@06B1E
	je	@@6	;@06B20
	and	al, 1Ch	;@06B22
	je	@@6	;@06B24
	cmp	bx, word ptr es:[si+SD_NAME]	;@06B26
ifdef	TC101
	je	@@23	;~05915
else
	je	@@9	;@06B29
endif
	mov	bx, word ptr es:[si+SD_NAME]	;@06B2B
	mov	cx, si	;@06B2E
@@6:	mov	ax, word ptr es:[si+SD_LENGTH]	;@06B30
	mov	word ptr [bp+CSS_END_LOW], ax	;@06B34
	mov	al, byte ptr es:[si+SD_LENGTH_HI]	;@06B37
	mov	ah, 0	;@06B3B
	mov	word ptr [bp+CSS_END_HIGH], ax	;@06B3D
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06B40
endif
	mov	word ptr es:[si+SG_LEADER], si	;@06B44
ifdef	TC101
	jmp	short @@27	;~05931
else
	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@06B48
	jne	@@8	;@06B4D
	mov	di, 6	;@06B4F
	push	di	;@06B52
	mov	di, PACK_SIZE_TABLE_END-2	;@06B53
	call	ALLOC_FROM_POOL	;@06B56
	jae	@@7	;@06B59
	call	FAIL_POOL_FULL	;@06B5B
@@7:	mov	word ptr es:[di], si	;@06B5E
	mov	ax, word ptr [bp+CSS_END_HIGH]	;@06B61
	mov	word ptr es:[di+PK_SIZE_HI], ax	;@06B64
	mov	ax, word ptr [bp+CSS_END_LOW]	;@06B68
	mov	word ptr es:[di+PK_SIZE], ax	;@06B6B
	mov	word ptr [bp+CSS_PACK_RECORD], di	;@06B6F
@@8:	jmp	@@18	;@06B72
@@9:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06B75
endif
@@23:	mov	word ptr es:[si+SG_LEADER], cx	;@06B79
	cmp	al, 18h	;@06B7D
	jb	@@11	;@06B7F
ifdef	TC101
	xchg	cx, di	;~0593B
else
	mov	di, cx	;@06B81
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06B83
endif
	mov	ax, word ptr es:[si+SD_LENGTH]	;@06B87
	cmp	ax, word ptr es:[di+SD_LENGTH]	;@06B8B
ifdef	TC101
	jbe	@@24	;~05945
else
	jbe	@@10	;@06B8F
endif
	xchg	word ptr es:[di+SD_LENGTH], ax	;@06B91
	xchg	word ptr es:[si+SD_LENGTH], ax	;@06B95
ifdef	TC101
@@24:	xchg	di, cx	;~0594F
	jmp	short @@27	;~05951
else
@@10:	jmp	short @@18	;@06B99
endif
ifdef	TC100	; without the segments' alignment
@@11:	mov	ax, word ptr es:[si+SD_LENGTH]
	add	word ptr [bp+CSS_END_LOW], ax
	mov	al, byte ptr es:[si+SD_LENGTH_HI]
	mov	ah, 0
	adc	word ptr [bp+CSS_END_HIGH], ax
	mov	ax, word ptr [bp+CSS_END_HIGH]
	or	ax, ax
	je	@@27
	mov	ax, word ptr [bp+CSS_END_LOW]
else
@@11:	mov	dx, word ptr [bp+CSS_END_HIGH]	;@06B9B
	mov	ax, word ptr [bp+CSS_END_LOW]	;@06B9E
	push	cx	;@06BA1
ifndef	TC101
	push	bx	;@06BA2
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06BA3
endif
	mov	cl, byte ptr es:[si+SD_ACBP]	;@06BA7
	and	cl, 0E0h	;@06BAB
	cmp	cl, 40h	;@06BAE
ifdef	TC101
	jb	@@26	;~05963
	je	@@25	;~05965
	add	ax, 0Fh	;~05967
	adc	dx, 0	;~0596A
	and	al, 0F0h	;~0596D
	jmp	short @@26	;~0596F
@@25:	add	ax, 1	;~05971
	adc	dx, 0	;~05974
	and	al, 0FEh	;~05977
else
	jb	@@16	;@06BB1
	je	@@14	;@06BB3
	cmp	cl, 80h	;@06BB5
	je	@@12	;@06BB8
	ja	@@13	;@06BBA
	mov	bx, 0Fh	;@06BBC
	jmp	short @@15	;@06BBF
@@12:	mov	bx, 0FFh	;@06BC1
	jmp	short @@15	;@06BC4
@@13:	mov	bx, 3	;@06BC6
	jmp	short @@15	;@06BC9
@@14:	mov	bx, 1	;@06BCB
@@15:	add	ax, bx	;@06BCE
	adc	dx, 0	;@06BD0
	and	bx, ax	;@06BD3
	xor	ax, bx	;@06BD5
@@16:	pop	bx	;@06BD7
endif
@@26:	add	ax, word ptr es:[si+SD_LENGTH]	;@06BD8
	adc	dl, byte ptr es:[si+SD_LENGTH_HI]	;@06BDC
	mov	word ptr [bp+CSS_END_LOW], ax	;@06BE0
	mov	word ptr [bp+CSS_END_HIGH], dx	;@06BE3
	pop	cx	;@06BE6
	or	dx, dx	;@06BE7
ifdef	TC101
	je	@@27	;~0598A
else
	je	@@17	;@06BE9
endif
endif
	or	ax, ax	;@06BEB
ifdef	TC101
	je	@@27	;~0598E
else
	je	@@17	;@06BED
endif
ifdef	IDE
	jmp	short @@21	;+59D3
else
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@06BEF
	je	@@21	;@06BF4
endif
ifndef	TC101
@@17:	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@06BF6
	jne	@@18	;@06BFB
	mov	di, word ptr [bp+CSS_PACK_RECORD]	;@06BFD
	LOADTAB	es, <PACK_SIZE_TABLE_SEG>	;@06C00
	mov	word ptr es:[di+PK_SIZE_HI], dx	;@06C04
	mov	word ptr es:[di+PK_SIZE], ax	;@06C08
@@18:	cmp	byte ptr [bp+CSS_KIND], 0FFh	;@06C0C
	jne	@@19	;@06C10
	mov	ax, word ptr [bp+CSS_END_LOW]	;@06C12
	mov	word ptr ds:[STACK_END_LOW], ax	;@06C15
	mov	ax, word ptr [bp+CSS_END_HIGH]	;@06C18
	mov	word ptr ds:[STACK_END_HIGH], ax	;@06C1B
@@19:	mov	di, word ptr [bp+CSS_SORT_INDEX]	;@06C1E
endif
@@27:	add	di, 2	;@06C21
	jmp	@@2	;@06C24
@@20:	pop	di	;@06C27
	pop	si	;@06C28
ifndef	TC100
	pop	dx	;@06C29
endif
	mov	sp, bp	;@06C2A
	pop	bp	;@06C2C
	ret	;@06C2D
ifdef	TC100
@@21:
else
@@21:	cmp	word ptr ds:[SEGMENT_OVER_64K_REPORTED], -1	;@06C2E
endif
ifdef	TC101
ifndef	TC100
	jne	@@27	;~059A9
endif
ifdef	IDE3
	LOADTAB	es, SEGDEF_TABLE_SEG
	mov	si, word ptr es:[si+SD_NAME]
	mov	di, MESSAGE_NAME_1
	call	TAKE_NAME
	push	ds
	mov	bx, MESSAGE_NAME_1
	push	bx
	STOP	M_SEGMENT_OVER_64K, 4
; What follows is not reached in the IDE: STOP does not come back.
endif
	or	byte ptr ds:[LINK_ERROR_FLAGS], 4	;~059AB
	push	bx	;~059B0
	push	cx	;~059B1
	push	di	;~059B2
	push	si	;~059B3
	call	BEGIN_ERROR	;~059B4
	mov	word ptr ds:[OUTPUT_POINTER], di	;~059B7
	call	PUT_INLINE	;~059BB
	db	8, 'Segment '	;~059BE
	pop	si	;~059C7
	push	si	;~059C8
	LOADTAB	es, SEGDEF_TABLE_SEG	;~059C9
else
	jne	@@18	;@06C33
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06C35
	push	ax	;@06C39
	push	bx	;@06C3A
	push	cx	;@06C3B
	push	dx	;@06C3C
	push	si	;@06C3D
	push	di	;@06C3E
endif
	mov	si, word ptr es:[si+SD_NAME]	;@06C3F
ifdef	TC101
	call	WRITE_ENTRYS_NAME	;~059D1
	call	PUT_INLINE	;~059D4
	db	12, ' exceeds 64K'	;~059D7
	call	CLOSE_LINE	;~059E4
	pop	si	;~059E7
else
	mov	di, MESSAGE_NAME_1	;@06C42
	call	TAKE_NAME	;@06C45
	push	ds	;@06C48
	mov	bx, MESSAGE_NAME_1	;@06C49
	push	bx	;@06C4C
	mov	cx, 4	;@06C4D
	push	cx	;@06C50
	mov	ax, M_SEGMENT_OVER_64K	;@06C51
	push	ax	;@06C54
	call	ERROR	;@06C55
	or	byte ptr ds:[LINK_ERROR_FLAGS], 4	;@06C58
endif
	pop	di	;@06C5D
ifndef	TC101
	pop	si	;@06C5E
	pop	dx	;@06C5F
endif
	pop	cx	;@06C60
	pop	bx	;@06C61
ifdef	TC101
	jmp	@@27	;~059EB
else
	pop	ax	;@06C62
	jmp	@@18	;@06C63
; APPLY_DEF_STACKSIZE: give the program's stack segment the .DEF file's STACKSIZE: walking the
; segment table from its end, the last segment of stack kind gets it, and the stack segments
; just before it get length 0 (the walk stops at the next other segment; entry 0 is never examined).
APPLY_DEF_STACKSIZE:	push	ax	;@06C65
	push	bx	;@06C66
	push	cx	;@06C67
	push	si	;@06C68
	call	READ_HEAP_STACK	;@06C69
	cmp	bx, 0	;@06C6C
	je	@@5	;@06C6F
	mov	si, word ptr ds:[SEGDEF_TABLE_END]	;@06C71
	or	si, si	;@06C75
	je	@@5	;@06C77
	mov	cx, 0FFFFh	;@06C79
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06C7C
	jmp	short @@4	;@06C80
@@1:	call	SEGMENT_CLASS_KIND	;@06C82
	cmp	al, 0FFh	;@06C85
	je	@@2	;@06C87
	cmp	cx, -1	;@06C89
	jne	@@5	;@06C8C
	jmp	short @@4	;@06C8E
@@2:	cmp	cx, -1	;@06C90
	jne	@@3	;@06C93
	mov	cx, si	;@06C95
	mov	byte ptr es:[si+SD_LENGTH_HI], 0	;@06C97
	mov	word ptr es:[si+SD_LENGTH], bx	;@06C9C
	jmp	short @@4	;@06CA0
@@3:	mov	byte ptr es:[si+SD_LENGTH_HI], 0	;@06CA2
	mov	word ptr es:[si+SD_LENGTH], 0	;@06CA7
@@4:	sub	si, size SEGMENT_ENTRY	;@06CAD
	jne	@@1	;@06CB0
@@5:	pop	si	;@06CB2
	pop	cx	;@06CB3
	pop	bx	;@06CB4
	pop	ax	;@06CB5
	ret	;@06CB6
endif
; NOTE_GROUP_END: add a GROUP_END_ENTRY (GROUP_END_TABLE_SEG) for the group of the segment entry at
; ES:DI (its SG_GROUP_NAME) with SI, the segment's offset in the sort list, unless the segment has no
; group or the group has an entry.
NOTE_GROUP_END:	push	cx	;@06CB7
	push	bx	;@06CB8
	mov	cx, word ptr es:[di+SG_FRAME]	;@06CB9
	cmp	cx, -1	;@06CBC
	je	@@4	;@06CBF
	xor	bx, bx	;@06CC1
@@1:	cmp	bx, word ptr ds:[GROUP_END_TABLE_END]	;@06CC3
	jae	@@2	;@06CC7
	LOADTAB	es, <GROUP_END_TABLE_SEG>	;@06CC9
	cmp	word ptr es:[bx], cx	;@06CCD
	je	@@4	;@06CD0
	add	bx, 4	;@06CD2
	jmp	@@1	;@06CD5
@@2:	mov	di, 4	;@06CD7
	push	di	;@06CDA
	mov	di, GROUP_END_TABLE_END-2	;@06CDB
	call	ALLOC_FROM_POOL	;@06CDE
	jae	@@3	;@06CE1
	call	FAIL_POOL_FULL	;@06CE3
@@3:	mov	word ptr es:[bx], cx	;@06CE6
	mov	word ptr es:[bx+GX_LAST_SEGMENT], si	;@06CE9
@@4:	pop	bx	;@06CED
	pop	cx	;@06CEE
	ret	;@06CEF
; GET_VALUE_OF_NAME frame: push bp / mov bp,sp, no locals; ret 2. Caller pushes the group name.
FPV_NAME	equ	4	; argument: the name (group name) looked up in the table of the groups' ends
; GET_VALUE_OF_NAME: where the group [bp+FPV_NAME] ends: the offset in the sort list of its last segment
; (GROUP_END_TABLE_SEG). A name that is not there is internal error 3.
GET_VALUE_OF_NAME:	push	bp	;@06CF0
	mov	bp, sp	;@06CF1
	xor	di, di	;@06CF3
@@1:	cmp	di, word ptr ds:[GROUP_END_TABLE_END]	;@06CF5
ifdef	TC101
	jae	@@4	;~05A30
else
	jae	@@2	;@06CF9
endif
	LOADTAB	es, <GROUP_END_TABLE_SEG>	;@06CFB
	mov	ax, word ptr [bp+FPV_NAME]	;@06CFF
	cmp	word ptr es:[di], ax	;@06D02
	je	@@3	;@06D05
	add	di, 4	;@06D07
	jmp	@@1	;@06D0A
ifdef	TC101
@@4:	int	3	;~05A43
else
@@2:	mov	ax, 3	;@06D0C
	call	LINKER_FAULT	;@06D0F
endif
@@3:	mov	ax, word ptr es:[di+GX_LAST_SEGMENT]	;@06D12
	mov	sp, bp	;@06D16
	pop	bp	;@06D18
	ret	2	;@06D19
; NOTE_GROUP_ENDS: NOTE_GROUP_END for every entry of the sort list, from the end, so that the last segment of a group counts.
NOTE_GROUP_ENDS:	mov	si, word ptr ds:[SORT_LIST_END]	;@06D1C
	jmp	short @@2	;@06D20
@@1:	LOADTAB	es, <SORT_LIST_SEG>	;@06D22
	mov	di, word ptr es:[si]	;@06D26
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06D29
	call	NOTE_GROUP_END	;@06D2D
@@2:	sub	si, 2	;@06D30
	jae	@@1	;@06D33
	ret	;@06D35
; ALLOC_GROUP_ENTRY: ES:DI = a new cleared 14h-byte frame entry (GROUP_TABLE_SEG)
; with GE_FIRST_SEGMENT = SI and GE_NUMBER = the next output segment number (NE_SEGMENT_COUNT
; is counted up).
ALLOC_GROUP_ENTRY:	push	ax	;@06D36
	push	cx	;@06D37
	mov	cx, 14h	;@06D38
	mov	di, cx	;@06D3B
	push	di	;@06D3D
	mov	di, GROUP_TABLE_END-2	;@06D3E
	call	ALLOC_FROM_POOL	;@06D41
	jae	@@1	;@06D44
	call	FAIL_POOL_FULL	;@06D46
@@1:	push	di	;@06D49
	mov	al, 0	;@06D4A
	cld	;@06D4C
	rep stosb	;@06D4D
	pop	di	;@06D4F
	mov	word ptr es:[di+GE_FIRST_SEGMENT], si	;@06D50
	mov	ax, word ptr ds:[NE_SEGMENT_COUNT]	;@06D54
	inc	ax	;@06D57
	mov	word ptr ds:[NE_SEGMENT_COUNT], ax	;@06D58
	mov	word ptr es:[di+GE_NUMBER], ax	;@06D5B
	pop	cx	;@06D5F
	pop	ax	;@06D60
ifndef	TC101
	ret	;@06D61
; FITS_PACKED_FRAME: for /P: can code segment SI join a packed frame of size AX? Finds SI's
; record in the pack size table (PACK_SIZE_TABLE_SEG; missing is internal error 4). Carry
; set when it cannot: its size is 64K or more (PK_SIZE_HI), or AX + PK_SIZE overflows or is
; above PACK_CODE_LIMIT (when nonzero); otherwise carry clear, AX = the new frame size.
FITS_PACKED_FRAME:	push	di	;@06D62
	xor	di, di	;@06D63
	LOADTAB	es, <PACK_SIZE_TABLE_SEG>	;@06D65
	jmp	short @@2	;@06D69
@@1:	cmp	si, word ptr es:[di]	;@06D6B
	je	@@4	;@06D6E
	add	di, 6	;@06D70
@@2:	cmp	di, word ptr ds:[PACK_SIZE_TABLE_END]	;@06D73
	jb	@@1	;@06D77
	mov	ax, 4	;@06D79
	call	LINKER_FAULT	;@06D7C
@@3:	jmp	short @@5	;@06D7F
@@4:	cmp	word ptr es:[di+PK_SIZE_HI], 0	;@06D81
	jne	@@3	;@06D86
	cmp	word ptr ds:[PACK_CODE_LIMIT], 0	;@06D88
	je	@@7	;@06D8D
	add	ax, word ptr es:[di+PK_SIZE]	;@06D8F
	jb	@@5	;@06D93
	cmp	ax, word ptr ds:[PACK_CODE_LIMIT]	;@06D95
	jbe	@@6	;@06D99
@@5:	stc	;@06D9B
	jmp	short @@8	;@06D9C
@@6:	clc	;@06D9E
	jmp	short @@8	;@06D9F
@@7:	add	ax, word ptr es:[di+PK_SIZE]	;@06DA1
	jb	@@8	;@06DA5
@@8:	pop	di	;@06DA7
endif
	ret	;@06DA8
; ASSIGN_FRAMES frame: push bp / mov bp,sp / sub sp,1Ah; no arguments. Builds the 14h-byte frame entries (ALLOC_GROUP_ENTRY) from the sorted segments; checks group overlap and 64K.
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
ASSIGN_FRAMES:	push	bp	;@06DA9
	mov	bp, sp	;@06DAA
	sub	sp, 1Ah	;@06DAC
	push	si	;@06DAF
	push	di	;@06DB0
	call	NOTE_GROUP_ENDS	;@06DB1
	mov	ax, 0FFFFh	;@06DB4
	mov	word ptr [bp+CG_PACK_SEGMENT], ax	;@06DB7
	mov	word ptr [bp+CG_GROUP_LAST], ax	;@06DBA
	mov	word ptr [bp+CG_CURRENT_GROUP], ax	;@06DBD
	mov	word ptr [bp+CG_LAST_FRAME], ax	;@06DC0
	xor	si, si	;@06DC3
	jmp	short @@3	;@06DC5
@@1:	jmp	@@39	;@06DC7
@@2:	mov	si, word ptr [bp+CG_SORT_INDEX]	;@06DCA
	add	si, 2	;@06DCD
@@3:	cmp	si, word ptr ds:[SORT_LIST_END]	;@06DD0
	jae	@@1	;@06DD4
	mov	word ptr [bp+CG_SORT_INDEX], si	;@06DD6
	LOADTAB	es, <SORT_LIST_SEG>	;@06DD9
	mov	si, word ptr es:[si]	;@06DDD
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06DE0
ifndef	IDE
	cmp	byte ptr ds:[DOSSEG_ORDER], 1	;@06DE4
ifdef	TC101
	jne	@@44	;~05AD4
else
	jne	@@5	;@06DE9
endif
	mov	cx, word ptr es:[si+SG_FRAME]	;@06DEB
ifndef	TC101
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@06DEE
endif
	mov	dx, word ptr es:[si+SD_CLASS]	;@06DF2
	cmp	word ptr ds:[EDATA_SEGMENT], -1	;@06DF6
	jne	@@4	;@06DFB
	cmp	cx, word ptr ds:[DGROUP_NAME]	;@06DFD
	jne	@@4	;@06E01
	cmp	dx, word ptr ds:[BSS_NAME]	;@06E03
	jne	@@4	;@06E07
	mov	word ptr ds:[EDATA_SEGMENT], si	;@06E09
ifdef	TC101
	jmp	short @@44	;~05AF5
else
	jmp	short @@5	;@06E0D
endif
@@4:	cmp	word ptr ds:[END_SEGMENT], -1	;@06E0F
ifdef	TC101
	jne	@@44	;~05AFC
else
	jne	@@5	;@06E14
endif
	cmp	cx, word ptr ds:[DGROUP_NAME]	;@06E16
ifdef	TC101
	jne	@@44	;~05B02
else
	jne	@@5	;@06E1A
endif
	cmp	dx, word ptr ds:[STACK_NAME]	;@06E1C
ifdef	TC101
	jne	@@44	;~05B08
else
	jne	@@5	;@06E20
endif
	mov	word ptr ds:[END_SEGMENT], si	;@06E22
endif
ifndef	TC101
@@5:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06E26
endif
@@44:	call	SEGMENT_CLASS_KIND	;@06E2A
	mov	byte ptr [bp+CG_KIND], al	;@06E2D
	mov	dl, byte ptr es:[si+SD_ACBP]	;@06E30
	mov	byte ptr [bp+CG_ACBP], dl	;@06E34
	test	dl, 0E0h	;@06E37
	je	@@2	;@06E3A
ifdef	TC101
	sub	ax, ax	;~05B1F
	xchg	word ptr es:[si+SG_FIXUP_COUNT], ax	;~05B21
	mov	word ptr [bp+CG_RELOC_COUNT], ax	;~05B25
endif
	mov	ax, word ptr es:[si+SD_LENGTH]	;@06E3C
	mov	word ptr [bp+CG_LENGTH_LOW], ax	;@06E40
	mov	al, byte ptr es:[si+SD_LENGTH_HI]	;@06E43
	mov	ah, 0	;@06E47
	mov	word ptr [bp+CG_LENGTH_HIGH], ax	;@06E49
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06E4C
	xor	ax, ax	;@06E50
	xchg	word ptr es:[si+SG_FIXUP_COUNT], ax	;@06E52
	mov	word ptr [bp+CG_RELOC_COUNT], ax	;@06E56
endif
	mov	bx, word ptr es:[si+SG_LEADER]	;@06E59
	mov	di, 0FFFFh	;@06E5D
	xchg	word ptr es:[si+SG_FRAME], di	;@06E60
	mov	word ptr [bp+CG_GROUP_NAME], di	;@06E63
	cmp	di, -1	;@06E66
	jne	@@6	;@06E69
	cmp	word ptr [bp+CG_GROUP_LAST], -1	;@06E6B
	jne	@@8	;@06E6F
	jmp	@@12	;@06E71
@@6:	cmp	word ptr [bp+CG_GROUP_LAST], -1	;@06E74
	jne	@@8	;@06E78
	push	di	;@06E7A
	push	di	;@06E7B
	call	GET_VALUE_OF_NAME	;@06E7C
	pop	di	;@06E7F
	mov	word ptr [bp+CG_GROUP_LAST], ax	;@06E80
	mov	word ptr [bp+CG_CURRENT_GROUP], di	;@06E83
	cmp	word ptr [bp+CG_SORT_INDEX], ax	;@06E86
	je	@@7	;@06E89
	jmp	@@16	;@06E8B
@@7:	mov	word ptr [bp+CG_GROUP_LAST], 0FFFFh	;@06E8E
	jmp	@@16	;@06E93
@@8:	mov	ax, word ptr [bp+CG_SORT_INDEX]	;@06E96
	cmp	ax, word ptr [bp+CG_GROUP_LAST]	;@06E99
ifdef	TC101
	jne	@@45	;~05B7C
	jmp	@@11	;~05B7E
else
	je	@@11	;@06E9C
endif
@@45:	mov	cx, word ptr [bp+CG_GROUP_NAME]	;@06E9E
	cmp	cx, -1	;@06EA1
ifdef	IDE3
	JFAR	je, jne, @@9
else
	je	@@9	;@06EA4
endif
	cmp	cx, word ptr [bp+CG_CURRENT_GROUP]	;@06EA6
ifdef	IDE3
	JFAR	je, jne, @@9
else
	je	@@9	;@06EA9
endif
	mov	al, byte ptr ds:[NEW_EXE_OUTPUT]	;@06EAB
	or	al, byte ptr ds:[OVERLAYS_PRESENT]	;@06EAE
ifdef	IDE3
	JFAR	je, jne, @@9
else
	je	@@9	;@06EB2
endif
	push	si	;@06EB4
ifdef	IDE3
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
	mov	word ptr ds:[MESSAGE_KIND], 1
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1
	mov	cx, 8
	mov	ax, M_GROUPS_OVERLAP
	call	DISPLAY_MESSAGE
endif
ifdef	TC101
	call	BEGIN_WARNING	;~05B98
	call	PUT_INLINE	;~05B9B
	db	6, 'Group '	;~05B9E
endif
	mov	si, word ptr [bp+CG_CURRENT_GROUP]	;@06EB5
ifdef	TC101
	call	WRITE_ENTRYS_NAME	;~05BA8
	call	PUT_INLINE	;~05BAB
	db	16, ' overlaps group '	;~05BAE
else
	mov	di, MESSAGE_NAME_1	;@06EB8
	call	TAKE_NAME	;@06EBB
endif
	mov	si, word ptr [bp+CG_GROUP_NAME]	;@06EBE
ifdef	TC101
	call	WRITE_ENTRYS_NAME	;~05BC2
	call	PUT_INLINE	;~05BC5
	db	11, ' in module '	;~05BC8
	pop	si	;~05BD4
	push	si	;~05BD5
	LOADTAB	es, SEGDEF_TABLE_SEG	;~05BD6
	mov	si, word ptr es:[si+SD_MODULE]	;~05BDA
	call	PUT_OTHER_MODULE_NAME	;~05BDE
	call	CLOSE_LINE	;~05BE1
else
	mov	di, MESSAGE_NAME_2	;@06EC1
	call	TAKE_NAME	;@06EC4
	push	ds	;@06EC7
	mov	ax, MESSAGE_NAME_2	;@06EC8
	push	ax	;@06ECB
	push	ds	;@06ECC
	mov	ax, MESSAGE_NAME_1	;@06ECD
	push	ax	;@06ED0
	mov	word ptr ds:[MESSAGE_IN_MODULE], 1	;@06ED1
	mov	cx, 8	;@06ED7
	push	cx	;@06EDA
	mov	ax, M_GROUPS_OVERLAP	;@06EDB
	push	ax	;@06EDE
	call	WARNING	;@06EDF
endif
	pop	si	;@06EE2
@@9:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06EE3
	mov	ax, word ptr [bp+CG_CURRENT_GROUP]	;@06EE7
	mov	word ptr es:[si+SG_FRAME], ax	;@06EEA
@@10:	mov	di, word ptr [bp+CG_CURRENT_GROUP]	;@06EED
	push	di	;@06EF0
	and	di, 3	;@06EF1
	shl	di, 1	;@06EF4
	shl	di, 1	;@06EF6
	shl	di, 1	;@06EF8
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>	;@06EFA
	pop	di	;@06EFE
	mov	di, word ptr es:[di]	;@06EFF
	jmp	@@23	;@06F02
@@11:	mov	word ptr [bp+CG_GROUP_LAST], 0FFFFh	;@06F05
	jmp	@@10	;@06F0A
@@12:	test	dl, 1Ch	;@06F0C
	jne	@@13	;@06F0F
	jmp	@@18	;@06F11
@@13:	test	dl, 2	;@06F14
ifdef	TC101
	je	@@46	;~05C1A
else
	je	@@14	;@06F17
endif
	jmp	@@18	;@06F19
ifndef	TC101
@@14:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06F1C
endif
@@46:	mov	ax, word ptr es:[si+SD_NAME]	;@06F20
	mov	bx, word ptr [bp+CG_SORT_INDEX]	;@06F23
	sub	bx, 2	;@06F26
	jl	@@16	;@06F29
	LOADTAB	es, <SORT_LIST_SEG>	;@06F2B
	mov	bx, word ptr es:[bx]	;@06F2F
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@06F32
	cmp	ax, word ptr es:[bx+SD_NAME]	;@06F36
	jne	@@16	;@06F39
	mov	ax, word ptr es:[bx+SD_CLASS]	;@06F3B
	cmp	ax, word ptr es:[si+SD_CLASS]	;@06F3F
	jne	@@16	;@06F43
	mov	dh, byte ptr es:[bx+SD_ACBP]	;@06F45
	test	dh, 1Ch	;@06F49
	je	@@16	;@06F4C
	test	dh, 2	;@06F4E
	jne	@@16	;@06F51
ifndef	TC101
@@15:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06F53
endif
@@47:	mov	di, word ptr es:[bx+SG_FRAME]	;@06F57
	jmp	@@23	;@06F5A
@@16:	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@06F5D
	jne	@@18	;@06F62
	cmp	byte ptr [bp+CG_KIND], 1	;@06F64
	jne	@@18	;@06F68
	cmp	word ptr [bp+CG_GROUP_NAME], -1	;@06F6A
	jne	@@18	;@06F6E
	cmp	word ptr [bp+CG_PACK_SEGMENT], -1	;@06F70
	je	@@18	;@06F74
	mov	ax, word ptr [bp+CG_PACK_SIZE]	;@06F76
ifdef	TC101
	add	ax, word ptr es:[si+SD_LENGTH]	;~05C76
else
	call	FITS_PACKED_FRAME	;@06F79
endif
	jb	@@18	;@06F7C
	mov	bx, word ptr [bp+CG_PACK_SEGMENT]	;@06F7E
ifdef	TC101
	jmp	@@47	;~05C7F
else
	jmp	@@15	;@06F81
endif
@@17:	mov	di, word ptr [bp+CG_LAST_FRAME]	;@06F83
	cmp	di, -1	;@06F86
	je	@@19	;@06F89
	LOADTAB	es, <GROUP_TABLE_SEG>	;@06F8B
	cmp	word ptr es:[di+GE_SIZE], 0	;@06F8F
	jne	@@19	;@06F94
	cmp	word ptr es:[di+GE_SIZE_HI], 0	;@06F96
	jne	@@19	;@06F9B
	mov	word ptr es:[di+GE_FIRST_SEGMENT], si	;@06F9D
	jmp	short @@20	;@06FA1
@@18:	and	dl, 0E0h	;@06FA3
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@06FA6
	jne	@@17	;@06FAB
@@19:	call	ALLOC_GROUP_ENTRY	;@06FAD
	mov	word ptr [bp+CG_LAST_FRAME], di	;@06FB0
@@20:	mov	byte ptr es:[di], dl	;@06FB3
	mov	ax, word ptr [bp+CG_RELOC_COUNT]	;@06FB6
	mov	word ptr es:[di+GE_RELOC_COUNT], ax	;@06FB9
	mov	ax, word ptr [bp+CG_LENGTH_LOW]	;@06FBD
	mov	cx, word ptr [bp+CG_LENGTH_HIGH]	;@06FC0
	mov	word ptr es:[di+GE_SIZE], ax	;@06FC3
	mov	word ptr es:[di+GE_SIZE_HI], cx	;@06FC7
	mov	al, byte ptr [bp+CG_KIND]	;@06FCB
	mov	byte ptr es:[di+GE_KIND], al	;@06FCE
ifdef	TC101
ifndef	TC100
	cmp	al, 0FFh	;~05CD0
	jne	@@48	;~05CD2
	cmp	word ptr ds:[STACK_SEGMENT], 0FFFFh	;~05CD4
	jne	@@48	;~05CD9
	mov	word ptr ds:[STACK_SEGMENT], si	;~05CDB
endif
endif
@@48:	cmp	al, 3	;@06FD2
	jl	@@21	;@06FD4
	cmp	word ptr ds:[FIRST_OVERLAY_FRAME], -1	;@06FD6
	jne	@@21	;@06FDB
	mov	word ptr ds:[FIRST_OVERLAY_FRAME], di	;@06FDD
@@21:	mov	bx, word ptr [bp+CG_GROUP_NAME]	;@06FE1
	mov	word ptr es:[di+GE_GROUP_NAME], bx	;@06FE4
	cmp	bx, -1	;@06FE8
	je	@@22	;@06FEB
	push	bx	;@06FED
	and	bx, 3	;@06FEE
	shl	bx, 1	;@06FF1
	shl	bx, 1	;@06FF3
	shl	bx, 1	;@06FF5
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@06FF7
	pop	bx	;@06FFB
	mov	word ptr es:[bx], di	;@06FFC
@@22:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@06FFF
	mov	word ptr es:[si+SG_FRAME], di	;@07003
	jmp	@@37	;@07006
@@23:	LOADTAB	es, <GROUP_TABLE_SEG>	;@07009
	mov	ax, word ptr es:[di+GE_FIRST_SEGMENT]	;@0700D
	mov	word ptr [bp+CG_FRAME_FIRST], ax	;@07011
	mov	dh, dl	;@07014
	and	dx, 1CE0h	;@07016
	cmp	dl, byte ptr es:[di]	;@0701A
ifdef	TC101
	jbe	@@25	;~05D2B
else
	jbe	@@24	;@0701D
endif
	mov	byte ptr es:[di], dl	;@0701F
ifndef	TC101
@@24:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@07022
	jne	@@25	;@07027
	cmp	byte ptr [bp+CG_KIND], 1	;@07029
	jne	@@25	;@0702D
	mov	byte ptr es:[di+GE_KIND], 1	;@0702F
endif
@@25:	cmp	byte ptr [bp+CG_KIND], 0FFh	;@07034
	jne	@@27	;@07038
	cmp	word ptr ds:[STACK_SEGMENT], -1	;@0703A
	jne	@@26	;@0703F
ifdef	TC100
	cmp	word ptr [bp+CG_GROUP_NAME], -1
	je	@@26
endif
	mov	word ptr ds:[STACK_SEGMENT], bx	;@07041
@@26:	mov	byte ptr es:[di+GE_KIND], 0FFh	;@07045
@@27:	mov	ax, word ptr [bp+CG_RELOC_COUNT]	;@0704A
	add	word ptr es:[di+GE_RELOC_COUNT], ax	;@0704D
	mov	ax, word ptr es:[di+GE_SIZE]	;@07051
	mov	cx, word ptr es:[di+GE_SIZE_HI]	;@07055
	cmp	bx, si	;@07059
ifdef	TC101
	je	@@49	;~05D57
else
	je	@@28	;@0705B
endif
ifndef	TC100
	cmp	dh, 14h	;@0705D
ifdef	TC101
	je	@@49	;~05D5C
else
	je	@@28	;@07060
endif
endif
	cmp	dh, 8	;@07062
	jne	@@29	;@07065
ifndef	TC101
@@28:	push	bx	;@07067
endif
@@49:	cmp	dl, 40h	;@07068
ifdef	TC101
	jb	@@51	;~05D66
	je	@@50	;~05D68
	add	ax, 0Fh	;~05D6A
	adc	cx, 0	;~05D6D
	and	al, 0F0h	;~05D70
	jmp	short @@51	;~05D72
else
	jb	@@34	;@0706B
	je	@@32	;@0706D
	cmp	dl, 80h	;@0706F
	je	@@30	;@07072
	ja	@@31	;@07074
	mov	bx, 0Fh	;@07076
	jmp	short @@33	;@07079
endif
@@29:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0707B
	push	word ptr es:[bx+SG_OFFSET]	;@0707F
	push	word ptr es:[bx+SG_OFFSET_HI]	;@07083
	cmp	dh, 18h	;@07087
	jb	@@35	;@0708A
	jmp	short @@36	;@0708C
ifdef	TC101
@@50:	add	ax, 1	;~05D87
	adc	cx, 0	;~05D8A
	and	al, 0FEh	;~05D8D
else
@@30:	mov	bx, 0FFh	;@0708E
	jmp	short @@33	;@07091
@@31:	mov	bx, 3	;@07093
	jmp	short @@33	;@07096
@@32:	mov	bx, 1	;@07098
@@33:	add	ax, bx	;@0709B
	adc	cx, 0	;@0709D
	and	bx, ax	;@070A0
	xor	ax, bx	;@070A2
@@34:	pop	bx	;@070A4
endif
@@51:	push	ax	;@070A5
	push	cx	;@070A6
@@35:	add	ax, word ptr [bp+CG_LENGTH_LOW]	;@070A7
	adc	cx, word ptr [bp+CG_LENGTH_HIGH]	;@070AA
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@070AD
	jne	@@36	;@070B2
endif
	or	cx, cx	;@070B4
	je	@@36	;@070B6
	or	ax, ax	;@070B8
	JFAR4	jne, je, @@40	;@070BA
@@36:	LOADTAB	es, <GROUP_TABLE_SEG>	;@070BC
	mov	word ptr es:[di+GE_SIZE], ax	;@070C0
	mov	word ptr es:[di+GE_SIZE_HI], cx	;@070C4
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@070C8
	pop	cx	;@070CC
	mov	byte ptr es:[si+SG_OFFSET_HI], cl	;@070CD
	pop	word ptr es:[si+SG_OFFSET]	;@070D1
	mov	word ptr es:[si+SG_FRAME], di	;@070D5
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@070D8
	jne	@@37	;@070DD
endif
	cmp	si, word ptr [bp+CG_FRAME_FIRST]	;@070DF
	je	@@37	;@070E2
	cmp	si, word ptr es:[si+SG_LEADER]	;@070E4
	jne	@@37	;@070E8
	cmp	byte ptr [bp+CG_KIND], 1	;@070EA
	jge	@@37	;@070EE
	mov	ax, word ptr es:[si+SG_OFFSET]	;@070F0
	call	ALLOC_GROUP_ENTRY	;@070F4
	mov	byte ptr es:[di], 20h	;@070F7
	mov	word ptr es:[di+GE_RELOC_COUNT], 0	;@070FB
	mov	word ptr es:[di+GE_FRAME_OFFSET], ax	;@07101
	mov	byte ptr es:[di+GE_KIND], 0FEh	;@07105
@@37:	cmp	byte ptr ds:[PACK_CODE_SEGMENTS], 1	;@0710A
	jne	@@38	;@0710F
	mov	word ptr [bp+CG_PACK_SEGMENT], 0FFFFh	;@07111
	cmp	byte ptr [bp+CG_KIND], 1	;@07116
	jne	@@38	;@0711A
	mov	word ptr [bp+CG_PACK_SEGMENT], si	;@0711C
ifndef	TC101
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0711F
	mov	ax, word ptr es:[di+GE_SIZE]	;@07123
endif
	mov	word ptr [bp+CG_PACK_SIZE], ax	;@07127
@@38:	jmp	@@2	;@0712A
@@39:	pop	di	;@0712D
	pop	si	;@0712E
	mov	sp, bp	;@0712F
	pop	bp	;@07131
	ret	;@07132
@@40:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@07133
ifdef	TC101
	cmp	word ptr es:[si+SG_FRAME], 0FFFFh	;~05E13
ifdef	IDE3
	JFAR	je, jne, @@36
else
	je	@@36	;~05E18
endif
	cmp	word ptr ds:[GROUP_OVER_64K_REPORTED], 0FFFFh	;~05E1A
ifdef	IDE3
	JFAR	jne, je, @@36
else
	jne	@@36	;~05E1F
endif
else
	cmp	word ptr [bp+CG_CURRENT_GROUP], -1	;@07137
	jne	@@41	;@0713B
	cmp	word ptr es:[si], -1	;@0713D
	jne	@@41	;@07141
	jmp	@@36	;@07143
@@41:	cmp	word ptr ds:[GROUP_OVER_64K_REPORTED], -1	;@07146
	je	@@42	;@0714B
	jmp	@@36	;@0714D
endif
@@42:	mov	word ptr ds:[GROUP_OVER_64K_REPORTED], 1	;@07150
ifdef	IDE3
	LOADTAB	es, SEGDEF_TABLE_SEG
	mov	si, word ptr es:[si+SG_FRAME]
	mov	di, MESSAGE_NAME_1
	call	TAKE_NAME
	push	ds
	mov	bx, MESSAGE_NAME_1
	push	bx
	STOP	M_GROUP_OVER_64K, 4
; What follows is not reached in the IDE.
endif
ifdef	TC101
	or	byte ptr ds:[LINK_ERROR_FLAGS], 4	;~05E27
endif
	push	ax	;@07156
	push	bx	;@07157
	push	cx	;@07158
	push	dx	;@07159
ifdef	TC101
	push	di	;~05E30
endif
	push	si	;@0715A
ifdef	TC101
	call	BEGIN_ERROR	;~05E32
	mov	word ptr ds:[OUTPUT_POINTER], di	;~05E35
	call	PUT_INLINE	;~05E39
	db	6, 'Group '	;~05E3C
	pop	si	;~05E43
	push	si	;~05E44
	LOADTAB	es, SEGDEF_TABLE_SEG	;~05E45
else
	push	di	;@0715B
	mov	si, word ptr [bp+CG_CURRENT_GROUP]	;@0715C
	cmp	si, -1	;@0715F
	jne	@@43	;@07162
endif
	mov	si, word ptr es:[si+SG_FRAME]	;@07164
ifdef	TC101
	call	WRITE_ENTRYS_NAME	;~05E4D
	call	PUT_INLINE	;~05E50
	db	12, ' exceeds 64K'	;~05E53
	call	CLOSE_LINE	;~05E60
	pop	si	;~05E63
else
@@43:	mov	di, MESSAGE_NAME_1	;@07167
	call	TAKE_NAME	;@0716A
	push	ds	;@0716D
	mov	bx, MESSAGE_NAME_1	;@0716E
	push	bx	;@07171
	mov	cx, 4	;@07172
	push	cx	;@07175
	mov	ax, M_GROUP_OVER_64K	;@07176
	push	ax	;@07179
	call	ERROR	;@0717A
	or	byte ptr ds:[LINK_ERROR_FLAGS], 4	;@0717D
endif
	pop	di	;@07182
ifndef	TC101
	pop	si	;@07183
endif
	pop	dx	;@07184
	pop	cx	;@07185
	pop	bx	;@07186
	pop	ax	;@07187
	jmp	@@36	;@07188
; LAYOUT_FRAMES frame: push bp / mov bp,sp / sub sp,6; no arguments; [bp-6] unused. It also gives every frame its address.
CST_FRAME_SIZE	equ	-2	; the frame's size, GE_SIZE; becomes INITIAL_SP for the stack frame
CST_HAVE_STACK	equ	-4	; byte: 1 when STACK_SEGMENT is set in an old-style EXE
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
LAYOUT_FRAMES:	push	bp	;@0718B
	mov	bp, sp	;@0718C
ifdef	TC101
	sub	sp, 2	;~05E6F
else
	sub	sp, 6	;@0718E
endif
	sub	cx, cx	;@07191
ifndef	TC101
	mov	byte ptr [bp+CST_HAVE_STACK], cl	;@07193
	mov	word ptr ds:[INITIAL_SP], cx	;@07196
	mov	word ptr ds:[INITIAL_SS], cx	;@0719A
endif
	mov	word ptr ds:[EXE_INITIAL_SS], cx	;@0719E
	mov	word ptr ds:[EXE_INITIAL_SP], cx	;@071A2
	sub	cx, cx	;@071A6
	sub	dx, dx	;@071A8
	sub	si, si	;@071AA
	mov	di, si	;@071AC
	jmp	short @@5	;@071AE
ifdef	TC101
@@1:
endif
@@1:	mov	ax, 0Fh	;@071B0
	add	cx, ax	;@071B3
	adc	dl, dh	;@071B5
	and	cl, 0F0h	;@071B7
	and	ax, dx	;@071BA
	or	ax, cx	;@071BC
	ror	ax, 1	;@071BE
	ror	ax, 1	;@071C0
	ror	ax, 1	;@071C2
	ror	ax, 1	;@071C4
	mov	word ptr ds:[FBOV_HEADER_PARAGRAPH], ax	;@071C6
	add	cx, 10h	;@071C9
	adc	dl, dh	;@071CC
	ret	;@071CE
@@2:	cmp	word ptr ds:[WANT_SEGMENT_TABLE], 1	;@071CF
	jne	@@3	;@071D4
	cmp	word ptr ds:[FBOV_HEADER_PARAGRAPH], -1	;@071D6
	jne	@@3	;@071DB
	call	@@1	;@071DD
@@3:	jmp	@@23	;@071E0
ifdef	TC101
@@4:
endif
@@4:	add	si, 14h	;@071E3
@@5:	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@071E6
	jae	@@2	;@071EA
	cmp	si, word ptr ds:[FIRST_OVERLAY_FRAME]	;@071EC
	jne	@@6	;@071F0
	call	@@1	;@071F2
@@6:	LOADTAB	es, <GROUP_TABLE_SEG>	;@071F5
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@071F9
	jne	@@7	;@071FE
endif
	mov	al, byte ptr es:[si+GE_KIND]	;@07200
	cmp	al, 0FEh	;@07204
	je	@@4	;@07206
	cmp	al, 0FDh	;@07208
	je	@@4	;@0720A
	cmp	al, 3	;@0720C
	jge	@@7	;@0720E
	jmp	short @@10	;@07210
@@7:	mov	bx, word ptr ds:[SEGMENT_ALIGN_MASK]	;@07212
	add	cx, bx	;@07216
	adc	dx, 0	;@07218
	and	bx, cx	;@0721B
	xor	cx, bx	;@0721D
	mov	ax, word ptr es:[si+GE_SIZE]	;@0721F
	mov	word ptr [bp+CST_FRAME_SIZE], ax	;@07223
	mov	bx, word ptr es:[si+GE_RELOC_COUNT]	;@07226
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0722A
	jne	@@8	;@0722F
endif
	cmp	bx, 3	;@07231
ifdef	TC101
	jae	@@9	;~05EFC
else
	jae	@@8	;@07234
endif
	mov	bx, 3	;@07236
ifndef	TC101
@@8:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@07239
	je	@@9	;@0723E
	cmp	bx, 0	;@07240
	je	@@16	;@07243
endif
@@9:	xchg	dx, bx	;@07245
	call	ADD_SCALED	;@07247
	xchg	bx, dx	;@0724A
	mov	word ptr es:[si+GE_RELOC_COUNT], 0	;@0724C
	jmp	short @@16	;@07252
@@10:	cmp	byte ptr es:[si], 40h	;@07254
	jb	@@15	;@07258
ifdef	TC101
	ja	@@33	;~05F16
	mov	bx, 1	;~05F18
	jmp	short @@14	;~05F1B
@@33:
ifdef	TL3
	jl	@@34	;~05F1D
endif
else
	je	@@13	;@0725A
	cmp	byte ptr es:[si], 80h	;@0725C
	je	@@11	;@07260
	ja	@@12	;@07262
endif
	mov	bx, 0Fh	;@07264
	jmp	short @@14	;@07267
ifdef	TL3
@@34:	cmp	byte ptr es:[si], 80h	;~05F24
	jb	@@13	;~05F28
endif
ifndef	TC101
@@11:	mov	bx, 0FFh	;@07269
	jmp	short @@14	;@0726C
endif
ifndef	IDE3
@@12:	mov	bx, 3	;@0726E
	jmp	short @@14	;@07271
endif
ifdef	TL3
@@13:	mov	bx, 0FFFh	;~05F2F
endif
ifndef	TC101
@@13:	mov	bx, 1	;@07273
endif
@@14:	add	cx, bx	;@07276
	adc	dx, 0	;@07278
	and	bx, cx	;@0727B
	xor	cx, bx	;@0727D
@@15:	mov	ax, word ptr es:[si+GE_SIZE]	;@0727F
	mov	word ptr [bp+CST_FRAME_SIZE], ax	;@07283
	mov	bx, word ptr es:[si+GE_SIZE_HI]	;@07286
@@16:	push	dx	;@0728A
	push	cx	;@0728B
	push	bx	;@0728C
	push	ax	;@0728D
	mov	ax, 0Fh	;@0728E
	and	ax, cx	;@07291
	mov	word ptr es:[si+GE_FRAME_OFFSET], ax	;@07293
	xor	ax, cx	;@07297
	mov	cx, 4	;@07299
@@17:	shr	dx, 1	;@0729C
	rcr	ax, 1	;@0729E
	loop	@@17	;@072A0
	mov	word ptr es:[si+GE_PARAGRAPH], ax	;@072A2
	mov	byte ptr es:[si+GE_PARAGRAPH_HI], dl	;@072A6
	cmp	byte ptr es:[si+GE_KIND], 0FFh	;@072AA
	jne	@@21	;@072AF
	mov	byte ptr ds:[STACK_SEGMENT_FOUND], 1	;@072B1
	mov	word ptr ds:[EXE_INITIAL_SS], ax	;@072B6
ifndef	TC101
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@072B9
	je	@@18	;@072BE
	mov	bx, word ptr es:[si+GE_NUMBER]	;@072C0
	mov	word ptr ds:[INITIAL_SS], bx	;@072C4
	mov	ax, word ptr [bp+CST_FRAME_SIZE]	;@072C8
	mov	word ptr ds:[INITIAL_SP], ax	;@072CB
endif
@@18:	pop	ax	;@072CE
	pop	bx	;@072CF
	pop	cx	;@072D0
	pop	dx	;@072D1
	push	ax	;@072D2
	push	bx	;@072D3
	push	cx	;@072D4
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@072D5
	je	@@19	;@072DA
	mov	bx, word ptr ds:[STACK_SEGMENT]	;@072DC
	cmp	bx, -1	;@072E0
	je	@@19	;@072E3
ifndef	TC101
	mov	byte ptr [bp+CST_HAVE_STACK], 1	;@072E5
endif
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@072E9
	mov	ax, word ptr es:[bx+SG_OFFSET]	;@072ED
	mov	cl, 4	;@072F1
	shr	ax, cl	;@072F3
	add	word ptr ds:[EXE_INITIAL_SS], ax	;@072F5
ifdef	TC101
	mov	ax, word ptr es:[bx+SD_LENGTH]	;~05F9C
else
	mov	ax, word ptr ds:[STACK_END_LOW]	;@072F9
endif
@@19:	pop	cx	;@072FC
	pop	bx	;@072FD
	mov	word ptr ds:[EXE_INITIAL_SP], ax	;@072FE
	pop	ax	;@07301
ifndef	IDE
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@07302
	je	@@25	;@07307
endif
ifndef	TC101
	cmp	byte ptr [bp+CST_HAVE_STACK], 1	;@07309
	je	@@20	;@0730D
endif
	or	bx, bx	;@0730F
	je	@@22	;@07311
ifdef	TC101
	jmp	@@26	;~05FB1
else
	jmp	short @@26	;@07313
@@20:	cmp	word ptr ds:[STACK_END_HIGH], 0	;@07315
	jne	@@26	;@0731A
	jmp	short @@22	;@0731C
endif
@@21:	pop	ax	;@0731E
	pop	bx	;@0731F
	pop	cx	;@07320
	pop	dx	;@07321
@@22:	add	cx, ax	;@07322
	adc	dx, bx	;@07324
	jmp	@@4	;@07326
ifdef	TC101
@@23:
endif
@@23:	mov	word ptr ds:[IMAGE_SIZE+2], dx	;@07329
	mov	word ptr ds:[IMAGE_SIZE], cx	;@0732D
ifndef	IDE
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@07331
ifdef	TC101
	jne	@@30	;~05FCC
	jmp	@@27	;~05FCE
else
	je	@@27	;@07336
endif
endif
@@30:	mov	word ptr ds:[RELOC_FILE_POS], 3Eh	;@07338
	mov	word ptr ds:[RELOC_FILE_POS+2], 0	;@0733E
	mov	ax, word ptr ds:[EXE_RELOC_COUNT]	;@07344
	add	ax, 8Fh	;@07347
	and	al, 80h	;@0734A
	shr	ax, 1	;@0734C
	shr	ax, 1	;@0734E
@@24:	mov	word ptr ds:[EXE_HEADER_PARAS], ax	;@07350
	mov	word ptr ds:[HEADER_PARAGRAPHS], ax	;@07353
	mov	word ptr ds:[EXE_RELOC_TABLE_OFFSET], 3Eh	;@07356
	mov	word ptr ds:[EXE_HEADER_CHECKSUM], 0	;@0735C
	mov	word ptr ds:[EXE_RELOC_COUNT], 0	;@07362
	mov	sp, bp	;@07368
	pop	bp	;@0736A
	ret	;@0736B
ifdef	TL3
@@25:	mov	si, offset S_COM_STACK	;~06005
COM_IMPOSSIBLE	label	near	; not "COM_IMPOSSIBLE:", which would end the reach of the @@ labels
	push	si	;~06008
	call	BEGIN_ERROR	;~06009
	call	PUT_INLINE	;~0600C
	db	27, 'Cannot generate COM file : '	;~0600F
	pop	si	;~0602B
	push	cs	;~0602C
	pop	es	;~0602D
	call	PRINT_PASCAL_STRING	;~0602E
	mov	word ptr ds:[OUTPUT_POINTER], di	;~06031
	call	FATAL_INLINE	;~06035
	db	1, 0	;~06038
endif
ifndef	IDE
ifndef	TC101
@@25:	xor	ax, ax	;@0736C
	push	ax	;@0736E
	mov	ax, M_COM_STACK_SEGMENT	;@0736F
	push	ax	;@07372
	call	FATAL	;@07373
endif
endif
ifdef	TC101
@@26:
else
@@26:	push	ax	;@07376
	push	bx	;@07377
	push	cx	;@07378
	push	dx	;@07379
endif
	push	si	;@0737A
	push	di	;@0737B
ifdef	TC101
	call	BEGIN_ERROR	;~0603C
	call	PUT_INLINE	;~0603F
	db	28, 'Invalid initial stack offset'	;~06042
	call	CLOSE_LINE	;~0605F
else
	xor	cx, cx	;@0737C
	push	cx	;@0737E
	mov	ax, M_BAD_STACK_OFFSET	;@0737F
	push	ax	;@07382
	call	ERROR	;@07383
	or	byte ptr ds:[LINK_ERROR_FLAGS], 2	;@07386
endif
	pop	di	;@0738B
	pop	si	;@0738C
ifdef	IDE3
	STOP	M_BAD_STACK_OFFSET
endif
ifdef	TC101
	or	byte ptr ds:[LINK_ERROR_FLAGS], 2	;~06064
	jmp	@@22	;~06069
ifdef	TL3
S_COM_STACK	db	21, 'stack segment present'	;~0606C
endif
else
	pop	dx	;@0738D
	pop	cx	;@0738E
	pop	bx	;@0738F
	pop	ax	;@07390
	jmp	@@22	;@07391
endif
ifndef	IDE
@@27:	push	cx	;@07393
	call	IS_COM_OUTPUT	;@07394
	pop	cx	;@07397
	mov	ax, 0	;@07398
	jne	@@28	;@0739B
	or	dx, dx	;@0739D
	jne	@@29	;@0739F
@@28:	jmp	@@24	;@073A1
ifdef	TC101
@@29:	mov	si, offset S_COM_64K	;~06093
	jmp	COM_IMPOSSIBLE	;~06096
S_COM_64K	db	19, 'program exceeds 64K'	;~06099
else
@@29:	xor	ax, ax	;@073A3
	push	ax	;@073A5
	mov	ax, M_COM_OVER_64K	;@073A6
	push	ax	;@073A9
	call	FATAL	;@073AA
endif
endif
; ADD_FRAME_BASES: (a phase of PERFORM_LINK) for each live, non-absolute segment (SD_ACBP not FFh,
; align bits E0h not 0), add its frame's GE_FRAME_OFFSET (the base address AND 0Fh) to its
; SG_OFFSET (carry into SG_OFFSET_HI), so the offset counts from the frame's GE_PARAGRAPH.
ADD_FRAME_BASES:	push	ax	;@073AD
	push	bx	;@073AE
	push	dx	;@073AF
	push	si	;@073B0
	push	di	;@073B1
	sub	si, si	;@073B2
ifdef	TC101
	LOADTAB	es, SEGDEF_TABLE_SEG	;~060B4
endif
	jmp	short @@3	;@073B4
ifndef	TC101
@@1:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@073B6
endif
@@4:	cmp	byte ptr es:[si+SD_ACBP], 0FFh	;@073BA
	je	@@2	;@073BF
	test	byte ptr es:[si+SD_ACBP], 0E0h	;@073C1
	je	@@2	;@073C6
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@073C8
endif
	mov	di, word ptr es:[si+SG_FRAME]	;@073CC
	LOADTAB	es, <GROUP_TABLE_SEG>	;@073CF
	mov	ax, word ptr es:[di+GE_FRAME_OFFSET]	;@073D3
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@073D7
	add	word ptr es:[si+SG_OFFSET], ax	;@073DB
ifndef	IDE
	adc	byte ptr es:[si+SG_OFFSET_HI], 0	;@073DF
endif
@@2:	add	si, size SEGMENT_ENTRY	;@073E4
@@3:	cmp	si, word ptr ds:[SEGDEF_TABLE_END]	;@073E7
ifdef	TC101
	jb	@@4	;~060E6
else
	jb	@@1	;@073EB
endif
	pop	di	;@073ED
	pop	si	;@073EE
	pop	dx	;@073EF
	pop	bx	;@073F0
	pop	ax	;@073F1
	ret	;@073F2
; RELOCATE_PUBLICS: (a phase of PERFORM_LINK) add each public's segment offset to its value, except
; communals and undefined externals (flags 18h) and absolute publics (flag 2, SYF_ABSOLUTE).
RELOCATE_PUBLICS:	push	ax	;@073F3
	push	bx	;@073F4
	push	dx	;@073F5
	push	si	;@073F6
	push	di	;@073F7
	sub	si, si	;@073F8
	push	si	;@073FA
	mov	bx, SYMBOL_POOL0_FREE-2	;@073FB
@@1:	push	si	;@073FE
	and	si, 3	;@073FF
	shl	si, 1	;@07402
	shl	si, 1	;@07404
	shl	si, 1	;@07406
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@07408
	pop	si	;@0740C
	jmp	short @@4	;@0740D
@@2:	mov	al, byte ptr es:[si+SY_FLAGS]	;@0740F
	test	al, 18h	;@07413
	jne	@@3	;@07415
	test	al, 2	;@07417
	jne	@@3	;@07419
	mov	di, word ptr es:[si]	;@0741B
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0741E
	mov	ax, word ptr es:[di+SG_OFFSET]	;@07422
ifndef	IDE
	mov	dl, byte ptr es:[di+SG_OFFSET_HI]	;@07426
	mov	dh, 0	;@0742A
endif
	push	si	;@0742C
	and	si, 3	;@0742D
	shl	si, 1	;@07430
	shl	si, 1	;@07432
	shl	si, 1	;@07434
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@07436
	pop	si	;@0743A
	add	word ptr es:[si+SY_OFFSET], ax	;@0743B
ifndef	IDE
	adc	word ptr es:[si+SY_OFFSET+2], dx	;@0743F
endif
@@3:	add	si, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@07443
@@4:	cmp	si, word ptr [bx+PL_FREE]	;@07447
	jb	@@2	;@0744A
	cmp	bx, SYMBOL_POOL2_FREE-2	;@0744C
	ja	@@5	;@07450
	add	bx, 8	;@07452
	pop	si	;@07455
	inc	si	;@07456
	push	si	;@07457
	jmp	@@1	;@07458
@@5:	pop	si	;@0745A
	pop	di	;@0745B
	pop	si	;@0745C
	pop	dx	;@0745D
	pop	bx	;@0745E
	pop	ax	;@0745F
	ret	;@07460
; SPLIT_FRAME_BASES: (a phase of PERFORM_LINK, old exe only) for each frame entry of kind FEh, split
; the segment offset held in GE_FRAME_OFFSET: the low four bits stay there, and the
; paragraph part plus the GE_PARAGRAPH of the last frame before it that is not FEh (the
; segment's real frame) becomes its GE_PARAGRAPH; GE_SIZE = FFFFh.
SPLIT_FRAME_BASES:	push	bp	;@07461
	mov	bp, sp	;@07462
	sub	si, si	;@07464
	jmp	short @@3	;@07466
@@1:	mov	dx, word ptr es:[si+GE_PARAGRAPH]	;@07468
@@2:	add	si, 14h	;@0746C
@@3:	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@0746F
	jae	@@4	;@07473
	LOADTAB	es, <GROUP_TABLE_SEG>	;@07475
	cmp	byte ptr es:[si+GE_KIND], 0FEh	;@07479
	jne	@@1	;@0747E
	mov	ax, word ptr es:[si+GE_FRAME_OFFSET]	;@07480
	mov	cx, 0Fh	;@07484
	and	cx, ax	;@07487
	xor	ax, cx	;@07489
	mov	word ptr es:[si+GE_FRAME_OFFSET], cx	;@0748B
	mov	cl, 4	;@0748F
	ror	ax, cl	;@07491
	add	ax, dx	;@07493
	mov	word ptr es:[si+GE_PARAGRAPH], ax	;@07495
	mov	word ptr es:[si+GE_SIZE], 0FFFFh	;@07499
	jmp	@@2	;@0749F
@@4:	mov	sp, bp	;@074A1
	pop	bp	;@074A3
	ret	;@074A4
; FINISH_DEBUG_HEADER frame: push bp / mov bp,sp / sub sp,4; AX on entry (register).
EPA_END_LOW	equ	-4	; low word of the file position after the image, where the debug information starts
EPA_END_HIGH	equ	-2	; high word of that position
; FINISH_DEBUG_HEADER: AX = header paragraphs. Finds the end of the image in the file (AX*16 +
; IMAGE_SIZE, rounded up to a paragraph; for a new exe without debug information the end of
; the paged image, IMAGE_LAST_PAGE/IMAGE_LAST_PAGE_BYTES) and sets the EXE size from it
; (STORE_IMAGE_SIZE). Fills the debug header (DEBUG_HEADER_REC: 52FBh, DH_VERSION 300h or 209h with /z2,
; CASE_SENSITIVE, DH_IMAGE_SIZE = that end plus the FBOV overlay data and its 10h header) and,
; when debug information is wanted, writes it (30h bytes + DEBUG_EXTENSION_SIZE) at file
; position DH_IMAGE_SIZE (an old exe without it gets an empty write there); a new exe with
; debug information also gets 'NB02' signature records before it and at the paged end.
; Returns DX = 0 (EXE_MIN_ALLOC for WRITE_EXE_HEADER). Callers: WRITE_EXE_HEADER, WRITE_NE_HEADER.
FINISH_DEBUG_HEADER:	push	bp	;@074A5
	mov	bp, sp	;@074A6
ifdef	TC101
	lea	sp, [bp-4]	;~061A3
else
	sub	sp, 4	;@074A8
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@074AB
	je	@@1	;@074B0
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@074B2
	jne	@@1	;@074B7
	mov	ax, IMAGE_PAGE_SIZE/2	;@074B9
	mul	word ptr ds:[IMAGE_LAST_PAGE]	;@074BC
	add	ax, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@074C0
	adc	dx, 0	;@074C4
	jmp	short @@2	;@074C7
endif
@@1:	mov	dx, 10h	;@074C9
	mul	dx	;@074CC
ifdef	TC101
	add	ax, 0Fh	;~061AB
endif
	add	ax, word ptr ds:[IMAGE_SIZE]	;@074CE
	adc	dx, word ptr ds:[IMAGE_SIZE+2]	;@074D2
ifdef	TC101
	and	al, 0F0h	;~061B6
	mov	word ptr [bp+EPA_END_LOW], ax	;~061B8
	mov	word ptr [bp+EPA_END_HIGH], dx	;~061BB
	mov	bx, 200h	;~061BE
	div	bx	;~061C1
	mov	word ptr ds:[EXE_HEADER+2], dx	;~061C3
	neg	dx	;~061C7
	adc	ax, 0	;~061C9
	mov	word ptr ds:[EXE_RELOC_COUNT-2], ax	;~061CC
	mov	si, DEBUG_NAMES_POOL_SIZE-4	;~061CF
	mov	word ptr [si], 52FBh	;~061D2
	mov	word ptr [si+2], 209h	;~061D6
else
	add	ax, 0Fh	;@074D6
	adc	dx, 0	;@074D9
	and	ax, 0FFF0h	;@074DC
@@2:	call STORE_IMAGE_SIZE	;@074DF
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@074E2
	je	@@3	;@074E7
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@074E9
	je	@@3	;@074EE
	push	dx	;@074F0
	push	ax	;@074F1
	mov	di, NB02_SIGNATURE	;@074F2
	push	di	;@074F5
	push	ds	;@074F6
	pop	es	;@074F7
	mov	ax, 424Eh	;@074F8
	stosw	;@074FB
	mov	ax, 3230h	;@074FC
	stosw	;@074FF
	mov	cx, 0Ch	;@07500
	shr	cx, 1	;@07503
	mov	ax, 0FFFFh	;@07505
	rep stosw	;@07508
	pop	si	;@0750A
	pop	ax	;@0750B
	pop	dx	;@0750C
	mov	cx, 10h	;@0750D
	call	STORE_IMAGE	;@07510
@@3:	mov	word ptr [bp+EPA_END_LOW], ax	;@07513
	mov	word ptr [bp+EPA_END_HIGH], dx	;@07516
	mov	si, DEBUG_NAMES_POOL_SIZE-4	;@07519
	mov	word ptr [si], 52FBh	;@0751C
	mov	ax, 300h	;@07520
	cmp	byte ptr ds:[OPTION_Z2], 1	;@07523
	jne	@@4	;@07528
	mov	ax, 209h	;@0752A
@@4:	mov	word ptr [si+DH_VERSION], ax	;@0752D
endif
	mov	al, byte ptr ds:[CASE_SENSITIVE]	;@07530
	mov	byte ptr [si+DH_CASE_SENSITIVE], al	;@07533
	mov	ax, word ptr [bp+EPA_END_LOW]	;@07536
	mov	dx, word ptr [bp+EPA_END_HIGH]	;@07539
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0753C
	je	@@5	;@07541
endif
	cmp	word ptr ds:[FBOV_HEADER_PARAGRAPH], -1	;@07543
	je	@@5	;@07548
	add	ax, word ptr ds:[FBOV_DATA_SIZE]	;@0754A
	adc	dx, word ptr ds:[FBOV_DATA_SIZE+2]	;@0754E
	add	ax, 10h	;@07552
	adc	dx, 0	;@07555
@@5:	mov	word ptr [si+DH_IMAGE_SIZE], ax	;@07558
	mov	word ptr [si+DH_IMAGE_SIZE+2], dx	;@0755B
ifndef	TC101
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@0755E
	jne	@@6	;@07563
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@07565
	jne	@@8	;@0756A
endif
	xor	cx, cx	;@0756C
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@0756E
	je	@@7	;@07573
@@6:	mov	cx, 30h	;@07575
	add	cx, word ptr ds:[DEBUG_EXTENSION_SIZE]	;@07578
@@7:	call	STORE_IMAGE	;@0757C
ifndef	TC101
@@8:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0757F
	je	@@9	;@07584
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@07586
	je	@@9	;@0758B
	mov	di, NB02_TRAILER	;@0758D
	push	di	;@07590
	push	ds	;@07591
	pop	es	;@07592
	mov	ax, 424Eh	;@07593
	stosw	;@07596
	mov	ax, 3230h	;@07597
	stosw	;@0759A
	mov	ax, IMAGE_PAGE_SIZE/2	;@0759B
	mul	word ptr ds:[IMAGE_LAST_PAGE]	;@0759E
	add	ax, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@075A2
	adc	dx, 0	;@075A6
	push	dx	;@075A9
	push	ax	;@075AA
	sub	ax, word ptr [bp+EPA_END_LOW]	;@075AB
	sbb	dx, word ptr [bp+EPA_END_HIGH]	;@075AE
	add	ax, 10h	;@075B1
	adc	dx, 0	;@075B4
	add	ax, 8	;@075B7
	adc	dx, 0	;@075BA
	stosw	;@075BD
	mov	ax, dx	;@075BE
	stosw	;@075C0
	pop	ax	;@075C1
	pop	dx	;@075C2
	pop	si	;@075C3
	mov	cx, 8	;@075C4
	call	STORE_IMAGE	;@075C7
endif
@@9:	xor	dx, dx	;@075CA
	mov	sp, bp	;@075CC
	pop	bp	;@075CE
	ret	;@075CF
; WARN_STACK_MISSING: an EXE without a stack segment.
ifdef	TC101
WARN_STACK_MISSING:	call	BEGIN_WARNING	;~0621B
	call	PUT_INLINE	;~0621E
	db	8, 'No stack'	;~06221
	call	CLOSE_LINE	;~0622A
else
WARN_STACK_MISSING:	xor	ax, ax	;@075D0
	push	ax	;@075D2
	mov	ax, M_NO_STACK	;@075D3
	push	ax	;@075D6
	call	WARNING	;@075D7
endif
	ret	;@075DA
; WRITE_EXE_HEADER: (old-exe output, from PERFORM_LINK) finish and write the EXE header: the last page
; from EXE_HEADER_PARAS when the image is not paged; with overlays IMAGE_SIZE from
; FBOV_HEADER_PARAGRAPH; with overlays or debug information the file end and debug header
; come from FINISH_DEBUG_HEADER (EXE_MIN_ALLOC 0), otherwise EXE_MIN_ALLOC = the paragraphs of
; IMAGE_SIZE past the written image. Sets EXE_MAX_ALLOC FFFFh, overlay number 0, the TLINK
; marker and signature, 'MZ', CS:IP 0:0 when no start was given (EXE_INITIAL_CS FFFFh), and
; writes the 3Eh-byte header at file offset 0. Then puts "Program entry point at CS:IP" in the
; output buffer and WARN_STACK_MISSING unless STACK_SEGMENT_FOUND or NO_STACK_WARNING_OFF.
WRITE_EXE_HEADER:	mov	ax, word ptr ds:[IMAGE_LAST_PAGE]	;@075DB
	inc	ax	;@075DE
	jne	@@1	;@075DF
	mov	ax, 10h	;@075E1
	mul	word ptr ds:[EXE_HEADER_PARAS]	;@075E4
	push	ax	;@075E8
	and	ax, IMAGE_PAGE_SIZE-1	;@075E9
	mov	word ptr ds:[IMAGE_LAST_PAGE_BYTES], ax	;@075EC
	pop	ax	;@075EF
	mov	cl, IMAGE_PAGE_SHIFT	;@075F0
	shr	ax, cl	;@075F2
	shl	ax, 1	;@075F4
	mov	word ptr ds:[IMAGE_LAST_PAGE], ax	;@075F6
@@1:	mov	ax, word ptr ds:[FBOV_HEADER_PARAGRAPH]	;@075F9
	cmp	ax, 0FFFFh	;@075FC
	je	@@2	;@075FF
	mov	dx, 10h	;@07601
	mul	dx	;@07604
	mov	word ptr ds:[IMAGE_SIZE], ax	;@07606
	mov	word ptr ds:[IMAGE_SIZE+2], dx	;@07609
	jmp	short @@3	;@0760D
@@2:	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@0760F
	je	@@4	;@07614
@@3:	mov	ax, word ptr ds:[EXE_HEADER_PARAS]	;@07616
	call	FINISH_DEBUG_HEADER	;@07619
	jmp	short @@5	;@0761C
@@4:	mov	ax, IMAGE_PAGE_SIZE/2	;@0761E
	mul	word ptr ds:[IMAGE_LAST_PAGE]	;@07621
	add	ax, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@07625
	adc	dx, 0	;@07629
ifdef	TC101
	push	ax	;~0627F
	push	dx	;~06280
	mov	bx, 200h	;~06281
	div	bx	;~06284
	mov	word ptr ds:[EXE_HEADER+2], dx	;~06286
	neg	dx	;~0628A
	adc	ax, 0	;~0628C
	mov	word ptr ds:[EXE_RELOC_COUNT-2], ax	;~0628F
	pop	dx	;~06292
	pop	ax	;~06293
else
	call	STORE_IMAGE_SIZE	;@0762C
endif
	mov	bx, word ptr ds:[EXE_HEADER_PARAS]	;@0762F
	mov	cl, 4	;@07633
	shl	bx, cl	;@07635
	sub	ax, bx	;@07637
	sbb	dx, 0	;@07639
	mov	cx, word ptr ds:[IMAGE_SIZE+2]	;@0763C
	mov	bx, word ptr ds:[IMAGE_SIZE]	;@07640
	add	bx, 0Fh	;@07644
	adc	cx, 0	;@07647
	sub	bx, ax	;@0764A
	sbb	cx, dx	;@0764C
	shr	cx, 1	;@0764E
	rcr	bx, 1	;@07650
	shr	cx, 1	;@07652
	rcr	bx, 1	;@07654
	shr	cx, 1	;@07656
	rcr	bx, 1	;@07658
	shr	cx, 1	;@0765A
	rcr	bx, 1	;@0765C
	mov	dx, bx	;@0765E
@@5:	mov	word ptr ds:[EXE_MIN_ALLOC], dx	;@07660
	mov	word ptr ds:[EXE_MAX_ALLOC], 0FFFFh	;@07664
	mov	word ptr ds:[EXE_OVERLAY_NUMBER], 0	;@0766A
	mov	word ptr ds:[EXE_TLINK_MARKER], 1	;@07670
	cmp	word ptr ds:[EXE_INITIAL_CS], -1	;@07676
	jne	@@6	;@0767B
	mov	word ptr ds:[EXE_INITIAL_CS], 0	;@0767D
	mov	word ptr ds:[EXE_INITIAL_IP], 0	;@07683
@@6:	mov	word ptr ds:[EXE_HEADER], 5A4Dh	;@07689
	mov	word ptr ds:[EXE_TLINK_SIGNATURE], 30FBh	;@0768F
	mov	word ptr ds:[EXE_TLINK_SIGNATURE+2], 726Ah	;@07695
	sub	ax, ax	;@0769B
	cwd	;@0769D
	mov	cx, 3Eh	;@0769E
	mov	si, EXE_HEADER	;@076A1
	call	STORE_IMAGE	;@076A4
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@076A7
	call	PUT_INLINE	;@076AB
	db	17h, 'Program entry point at '	;@076AE
	mov	ax, word ptr ds:[EXE_INITIAL_CS]	;@076C6
	call	WRITE_HEXWORD	;@076C9
	mov	al, 3Ah	;@076CC
	call	EMIT_CHAR	;@076CE
	mov	ax, word ptr ds:[EXE_INITIAL_IP]	;@076D1
	call	WRITE_HEXWORD	;@076D4
	call	END_LINE	;@076D7
	mov	word ptr ds:[OUTPUT_POINTER], di	;@076DA
	cmp	byte ptr ds:[STACK_SEGMENT_FOUND], 1	;@076DE
ifndef	TL3
	je	@@7	;@076E3
	cmp	byte ptr ds:[NO_STACK_WARNING_OFF], 1	;@076E5
endif
ifdef	IDE3
	je	@@8
	push	ds
	push	ds
	pop	es
	push	ss
	pop	ds
	push	si
	xor	si, si
	mov	word ptr ds:[FUNCTION_NAME_TEXT], si
	mov	word ptr ds:[FUNCTION_NAME_TEXT+2], si
	pop	si
	xor	cx, cx
	mov	word ptr es:[MESSAGE_KIND], 1
	mov	word ptr es:[MESSAGE_IN_MODULE], 0FFFFh
	mov	ax, M_NO_STACK
	call	DISPLAY_MESSAGE
	pop	ds
@@8:
else
	je	@@7	;@076EA
endif
	call	WARN_STACK_MISSING	;@076EC
@@7:	ret	;@076EF
; PREPARE_OVERLAY_TABLES: before LAYOUT_FRAMES places the frames, size the _EXEINFO_ segment
; (EXEINFO_SEGMENT; nothing if it is absent or its SD_ACBP is FFh) for the overlay manager's publics
; (OVERLAY_PUBLICS_FOUND), counting on from its own SD_LENGTH. With __SEGTABLE__/__SEGTABEND__:
; WANT_SEGMENT_TABLE, 8 bytes and one EXE relocation (GE_RELOC_COUNT, MD_RELOC_COUNT, EXE_RELOC_COUNT)
; for each resident frame (NE_SEGMENT_COUNT, or GE_NUMBER-1 of FIRST_OVERLAY_FRAME); __SEGTABEND__
; gets the offset after them. Then 12 bytes for the file name (__EXENAME__, WANT_PROGRAM_NAME) and 4
; for the date (__EXEDATE__), always reserved. Sets SD_LENGTH and raises the frame's GE_SIZE to match.
PREPARE_OVERLAY_TABLES:	mov	word ptr ds:[WANT_SEGMENT_TABLE], 0	;@076F0
	mov	word ptr ds:[WANT_PROGRAM_NAME], 0	;@076F6
	mov	bx, word ptr ds:[EXEINFO_SEGMENT]	;@076FC
	cmp	bx, -1	;@07700
	jne	@@1	;@07703
	jmp	@@7	;@07705
@@1:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@07708
	cmp	byte ptr es:[bx+SD_ACBP], 0FFh	;@0770C
	jne	@@2	;@07711
	jmp	@@7	;@07713
@@2:	mov	si, word ptr es:[bx+SD_MODULE]	;@07716
	mov	dx, word ptr es:[bx+SD_LENGTH]	;@0771A
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0771E
endif
	mov	bx, word ptr es:[bx+SG_FRAME]	;@07722
	push	dx	;@07725
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 3	;@07726
	je	@@4	;@0772C
	mov	word ptr ds:[WANT_SEGMENT_TABLE], 1	;@0772E
	mov	ax, word ptr ds:[NE_SEGMENT_COUNT]	;@07734
	push	bx	;@07737
	LOADTAB	es, <GROUP_TABLE_SEG>	;@07738
	mov	bx, word ptr ds:[FIRST_OVERLAY_FRAME]	;@0773C
	cmp	bx, -1	;@07740
	je	@@3	;@07743
	mov	ax, word ptr es:[bx+GE_NUMBER]	;@07745
	dec	ax	;@07749
@@3:	pop	bx	;@0774A
	add	word ptr es:[bx+GE_RELOC_COUNT], ax	;@0774B
ifdef	TC101
	LOADTAB	es, MODULE_POOL_SEGMENTS	;~063A9
else
	push	si	;@0774F
	and	si, 3	;@07750
	shl	si, 1	;@07753
	shl	si, 1	;@07755
	shl	si, 1	;@07757
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@07759
	pop	si	;@0775D
endif
	add	word ptr es:[si+MD_RELOC_COUNT], ax	;@0775E
	add	word ptr ds:[EXE_RELOC_COUNT], ax	;@07762
	shl	ax, 1	;@07766
	shl	ax, 1	;@07768
	shl	ax, 1	;@0776A
	add	dx, ax	;@0776C
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 2	;@0776E
	je	@@4	;@07774
	mov	di, word ptr ds:[SEGTABEND_SYMBOL]	;@07776
	call	@@8	;@0777A
@@4:	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 4	;@0777D
	je	@@5	;@07783
	mov	word ptr ds:[WANT_PROGRAM_NAME], 1	;@07785
	mov	di, word ptr ds:[EXENAME_SYMBOL]	;@0778B
	call	@@8	;@0778F
@@5:	add	dx, 0Ch	;@07792
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 8	;@07795
	je	@@6	;@0779B
	mov	di, word ptr ds:[EXEDATE_SYMBOL]	;@0779D
	call	@@8	;@077A1
@@6:	add	dx, 4	;@077A4
	LOADTAB	es, <GROUP_TABLE_SEG>	;@077A7
	pop	ax	;@077AB
	sub	ax, dx	;@077AC
	sub	word ptr es:[bx+GE_SIZE], ax	;@077AE
	mov	bx, word ptr ds:[EXEINFO_SEGMENT]	;@077B2
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@077B6
	mov	word ptr es:[bx+SD_LENGTH], dx	;@077BA
@@7:	ret	;@077BE
@@8:	push	di	;@077BF
	and	di, 3	;@077C0
	shl	di, 1	;@077C3
	shl	di, 1	;@077C5
	shl	di, 1	;@077C7
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@077C9
	pop	di	;@077CD
	mov	word ptr es:[di+SY_OFFSET], dx	;@077CE
ifdef	TC101
	ret	;~06421
	push	ax	;~06422
	mov	ax, word ptr es:[di+SG_FRAME]	;~06423
	cmp	ax, word ptr es:[si+SG_FRAME]	;~06427
	pop	ax	;~0642B
	je	@@9	;~0642C
	clc	;~0642E
	ret	;~0642F
@@9:	stc	;~06430
endif
	ret	;@077D2
; CHECK_OVERLAY_MANAGER: find __OVRTRAP__ and keep its address in OVRTRAP_FRAME:OVRTRAP_OFFSET
; (for WRITE_OVERLAY_TRAP), CF clear. When it is missing or undefined (SYF_EXTERNAL): both FFFFh,
; CF set, and "Overlays generated and no overlay manager included" if there are overlays.
CHECK_OVERLAY_MANAGER:	mov	si, offset S_OVRTRAP	;@077D3
	mov	ah, 0	;@077D6
	mov	word ptr ds:[HASH_NAME_SEGMENT], NAMES_SEGMENT	;@077D8
	call	LOOK_UP_SYMBOL	;@077DC
	mov	ds, word ptr TABLES_SEGMENT	;@077DF
	jb	@@1	;@077E4
	push	bx	;@077E6
	and	bx, 3	;@077E7
	shl	bx, 1	;@077EA
	shl	bx, 1	;@077EC
	shl	bx, 1	;@077EE
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@077F0
	pop	bx	;@077F4
	test	byte ptr es:[bx+SY_FLAGS], SYF_EXTERNAL	;@077F5
	je	@@3	;@077FA
@@1:	mov	word ptr ds:[OVRTRAP_FRAME], 0FFFFh	;@077FC
	mov	word ptr ds:[OVRTRAP_OFFSET], 0FFFFh	;@07802
	cmp	word ptr ds:[FIRST_OVERLAY_FRAME], -1	;@07808
	je	@@2	;@0780D
ifdef	IDE3
	mov	word ptr ds:[MESSAGE_KIND], 1
	xor	cx, cx
	mov	ax, M_NO_OVERLAY_MANAGER
	call	DISPLAY_MESSAGE
endif
ifdef	TC101
	call	BEGIN_WARNING	;~0646E
	call	PUT_INLINE	;~06471
	db	50, 'Overlays generated and no overlay manager included'	;~06474
	call	CLOSE_LINE	;~064A7
else
	xor	cx, cx	;@0780F
	push	cx	;@07811
	mov	ax, M_NO_OVERLAY_MANAGER	;@07812
	push	ax	;@07815
	call	WARNING	;@07816
endif
@@2:	stc	;@07819
	ret	;@0781A
@@3:	mov	ax, word ptr es:[bx+SY_OFFSET]	;@0781B
	mov	word ptr ds:[OVRTRAP_OFFSET], ax	;@0781F
	mov	bx, word ptr es:[bx]	;@07822
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@07825
	mov	bx, word ptr es:[bx+SG_FRAME]	;@07829
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0782C
	mov	ax, word ptr es:[bx+GE_PARAGRAPH]	;@07830
	mov	word ptr ds:[OVRTRAP_FRAME], ax	;@07834
	clc	;@07837
	ret	;@07838
; SEGMENT_EXTENT: for the plain map line, the end address in DL:AX (DH 0) of the combined segment
; led by SI: SI's SG_OFFSET+SD_LENGTH, then each later sort list entry (BX = SI's place in the
; list) with SI as SG_LEADER: combine 2 sets the end to its own end, combine 3-5 add their
; length, others make DL:AX their length when it is larger. BX is left past the last such entry.
SEGMENT_EXTENT:	push	cx	;@07839
	push	di	;@0783A
	mov	di, si	;@0783B
	sub	ax, ax	;@0783D
	cwd	;@0783F
ifdef	TC101
	LOADTAB	es, SEGDEF_TABLE_SEG	;~064D2
	jmp	short @@8	;~064D6
@@7:	mov	cl, byte ptr es:[si]	;~064D8
else
	jmp	short @@4	;@07840
@@1:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@07842
	mov	cl, byte ptr es:[di+SD_ACBP]	;@07846
endif
	and	cl, 1Ch	;@0784A
	cmp	cl, 8	;@0784D
ifdef	TC101
	je	@@8	;~064E1
else
	je	@@4	;@07850
endif
	jb	@@2	;@07852
	cmp	cl, 18h	;@07854
	jae	@@2	;@07857
	add	ax, word ptr es:[di+SD_LENGTH]	;@07859
	adc	dl, byte ptr es:[di+SD_LENGTH_HI]	;@0785D
	jmp	short @@5	;@07861
@@2:	cmp	dl, byte ptr es:[di+SD_LENGTH_HI]	;@07863
	ja	@@5	;@07867
	jb	@@3	;@07869
	cmp	ax, word ptr es:[di+SD_LENGTH]	;@0786B
	jae	@@5	;@0786F
@@3:	mov	dl, byte ptr es:[di+SD_LENGTH_HI]	;@07871
	mov	ax, word ptr es:[di+SD_LENGTH]	;@07875
	jmp	short @@5	;@07879
ifndef	TC101
@@4:	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0787B
endif
@@8:	mov	ax, word ptr es:[di+SG_OFFSET]	;@0787F
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@07883
endif
	add	ax, word ptr es:[di+SD_LENGTH]	;@07887
ifdef	TC101
	mov	dl, byte ptr es:[di+SG_OFFSET_HI]	;~06514
	adc	dl, byte ptr es:[di+SD_LENGTH_HI]	;~06518
else
	mov	dl, byte ptr es:[di+SD_LENGTH_HI]	;@0788B
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0788F
	adc	dl, byte ptr es:[di+SG_OFFSET_HI]	;@07893
endif
@@5:	add	bx, 2	;@07897
	cmp	bx, word ptr ds:[SORT_LIST_END]	;@0789A
	jae	@@6	;@0789E
	LOADTAB	es, <SORT_LIST_SEG>	;@078A0
	mov	di, word ptr es:[bx]	;@078A4
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@078A7
	cmp	si, word ptr es:[di+SG_LEADER]	;@078AB
ifdef	TC101
	je	@@7	;~06534
else
	JFAR	je, jne, @@1	;@078AF
endif
@@6:	pop	di	;@078B1
	pop	cx	;@078B2
	ret	;@078B3
; MAP_SEGMENT_LINE frame: push bp / mov bp,sp / sub sp,1Ah; ret 2: one argument pushed by MAP_SEGMENTS; [bp-12h] unused.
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
; MAP_SEGMENT_LINE: one line of the map's segment list for the segment SI (DI its place in the
; sort list): with the argument 0 the plain line (start, stop, length as linear addresses through
; SEGMENT_EXTENT, or frame:offset and length for a new exe, then name and class); with 1 the
; detailed /s line (frame:offset, length, C=, S=, G=, M=, ACBP=).
MAP_SEGMENT_LINE:	push	bp	;@078B4
	mov	bp, sp	;@078B5
	sub	sp, 1Ah	;@078B7
	push	ax	;@078BA
	push	bx	;@078BB
	push	cx	;@078BC
	push	di	;@078BD
	push	si	;@078BE
	mov	bx, di	;@078BF
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@078C1
endif
	mov	al, byte ptr es:[si+SD_ACBP]	;@078C5
	mov	byte ptr [bp+MSL_ACBP], al	;@078C9
	mov	ax, word ptr es:[si+SD_NAME]	;@078CC
	mov	word ptr [bp+MSL_NAME], ax	;@078CF
	mov	ax, word ptr es:[si+SD_CLASS]	;@078D2
	mov	word ptr [bp+MSL_CLASS], ax	;@078D6
	mov	ax, word ptr es:[si+SD_MODULE]	;@078D9
	mov	word ptr [bp+MSL_MODULE], ax	;@078DD
	mov	ax, word ptr es:[si+SD_LENGTH]	;@078E0
	mov	word ptr [bp+MSL_LENGTH_LOW], ax	;@078E4
	mov	al, byte ptr es:[si+SD_LENGTH_HI]	;@078E7
	mov	byte ptr [bp+MSL_LENGTH_HIGH], al	;@078EB
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@078EE
endif
	mov	ax, word ptr es:[si+SG_OFFSET]	;@078F2
	mov	word ptr [bp+MSL_OFFSET_LOW], ax	;@078F6
	mov	al, byte ptr es:[si+SG_OFFSET_HI]	;@078F9
ifdef	TC101
	mov	al, 0	;~0657A
else
	mov	ah, 0	;@078FD
endif
	mov	word ptr [bp+MSL_OFFSET_HIGH], ax	;@078FF
	mov	di, word ptr es:[si+SG_FRAME]	;@07902
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@07905
endif
	test	byte ptr es:[si+SD_ACBP], 0E0h	;@07909
	jne	@@1	;@0790E
	mov	word ptr [bp+MSL_GROUP_NAME], 0FFFFh	;@07910
	mov	word ptr [bp+MSL_FRAME], di	;@07915
	jmp	short @@3	;@07918
@@1:	LOADTAB	es, <GROUP_TABLE_SEG>	;@0791A
	mov	ax, word ptr es:[di+GE_GROUP_NAME]	;@0791E
	mov	word ptr [bp+MSL_GROUP_NAME], ax	;@07922
	mov	ax, word ptr es:[di+GE_PARAGRAPH]	;@07925
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@07929
	jne	@@2	;@0792E
	mov	ax, word ptr es:[di+GE_NUMBER]	;@07930
endif
@@2:	mov	word ptr [bp+MSL_FRAME], ax	;@07934
@@3:	mov	di, word ptr ds:[OUTPUT_POINTER]	;@07937
	mov	al, 20h	;@0793B
	call	EMIT_CHAR	;@0793D
	cmp	word ptr [bp+MSL_DETAILED], 1	;@07940
	je	@@6	;@07944
	call	SEGMENT_EXTENT	;@07946
	mov	word ptr [bp+MSL_END_LOW], ax	;@07949
	mov	word ptr [bp+MSL_END_HIGH], dx	;@0794C
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0794F
	je	@@7	;@07954
endif
	mov	bx, word ptr [bp+MSL_FRAME]	;@07956
	mov	cl, 4	;@07959
	mov	ax, word ptr [bp+MSL_OFFSET_LOW]	;@0795B
	mov	dx, word ptr [bp+MSL_OFFSET_HIGH]	;@0795E
	call	PRINT_LINEAR_ADDRESS	;@07961
	mov	ax, word ptr [bp+MSL_END_LOW]	;@07964
	mov	dx, word ptr [bp+MSL_END_HIGH]	;@07967
	cmp	dx, word ptr [bp+MSL_OFFSET_HIGH]	;@0796A
	ja	@@4	;@0796D
	cmp	ax, word ptr [bp+MSL_OFFSET_LOW]	;@0796F
	jbe	@@5	;@07972
@@4:	sub	ax, 1	;@07974
	sbb	dx, 0	;@07977
@@5:	call	PRINT_LINEAR_ADDRESS	;@0797A
	mov	ax, word ptr [bp+MSL_END_LOW]	;@0797D
	mov	dx, word ptr [bp+MSL_END_HIGH]	;@07980
	sub	ax, word ptr [bp+MSL_OFFSET_LOW]	;@07983
	sbb	dx, word ptr [bp+MSL_OFFSET_HIGH]	;@07986
	sub	bx, bx	;@07989
	call	PRINT_LINEAR_ADDRESS	;@0798B
	jmp	short @@8	;@0798E
@@6:	jmp	short @@9	;@07990
ifndef	TC101
@@7:	mov	al, 20h	;@07992
	call	EMIT_CHAR	;@07994
	mov	ax, word ptr [bp+MSL_FRAME]	;@07997
	call	WRITE_HEXWORD	;@0799A
	call	PUT_INLINE	;@0799D
	db	1, 3Ah	;@079A0
	mov	ax, word ptr [bp+MSL_OFFSET_LOW]	;@079A2
	call	WRITE_HEXWORD	;@079A5
	call	PUT_INLINE	;@079A8
	db	4, '    '	;@079AB
	mov	ax, word ptr [bp+MSL_END_LOW]	;@079B0
	sub	ax, word ptr [bp+MSL_OFFSET_LOW]	;@079B3
	call	WRITE_HEXWORD	;@079B6
	call	PUT_INLINE	;@079B9
	db	3, 'H  '	;@079BC
endif
@@8:	mov	si, word ptr [bp+MSL_NAME]	;@079C0
	mov	cx, 12h	;@079C3
	call	PUT_NAME_PADDED	;@079C6
	mov	si, word ptr [bp+MSL_CLASS]	;@079C9
	call	WRITE_ENTRYS_NAME	;@079CC
	jmp	@@15	;@079CF
@@9:	mov	ax, word ptr [bp+MSL_FRAME]	;@079D2
	call	WRITE_HEXWORD	;@079D5
	mov	al, 3Ah	;@079D8
	call	EMIT_CHAR	;@079DA
	mov	ax, word ptr [bp+MSL_OFFSET_LOW]	;@079DD
	call	WRITE_HEXWORD	;@079E0
	mov	al, 20h	;@079E3
	call	EMIT_CHAR	;@079E5
	xor	ax, ax	;@079E8
	mov	al, byte ptr [bp+MSL_LENGTH_HIGH]	;@079EA
	cmp	al, 0	;@079ED
	je	@@10	;@079EF
	call	WRITE_HEXWORD	;@079F1
@@10:	mov	ax, word ptr [bp+MSL_LENGTH_LOW]	;@079F4
	call	WRITE_HEXWORD	;@079F7
	call	PUT_INLINE	;@079FA
	db	3, ' C='	;@079FD
	mov	si, word ptr [bp+MSL_CLASS]	;@07A01
	mov	cx, 6	;@07A04
	call	PUT_NAME_PADDED	;@07A07
	call	PUT_INLINE	;@07A0A
	db	2, 53h, 3Dh	;@07A0D
	mov	si, word ptr [bp+MSL_NAME]	;@07A10
	mov	cx, 0Eh	;@07A13
	call	PUT_NAME_PADDED	;@07A16
	call	PUT_INLINE	;@07A19
	db	2, 47h, 3Dh	;@07A1C
	test	byte ptr [bp+MSL_ACBP], 0E0h	;@07A1F
	je	@@11	;@07A23
	mov	si, word ptr [bp+MSL_GROUP_NAME]	;@07A25
	mov	cx, 7	;@07A28
	call	PUT_NAME_PADDED	;@07A2B
	jmp	short @@12	;@07A2E
@@11:	call PUT_INLINE	;@07A30
	db	7, '<none> '	;@07A33
@@12:	call PUT_INLINE	;@07A3B
	db	2, 4Dh, 3Dh	;@07A3E
	mov	si, word ptr [bp+MSL_MODULE]	;@07A41
	cmp	si, -1	;@07A44
ifdef	TC101
	jne	@@16	;~06680
else
	jne	@@13	;@07A47
endif
	call	PUT_INLINE	;@07A49
	db	0Ah, '<none>    '	;@07A4C
	jmp	short @@14	;@07A57
ifdef	TC101
@@16:	LOADTAB	es, MODULE_POOL_SEGMENTS	;~06692
else
@@13:	push	si	;@07A59
	and	si, 3	;@07A5A
	shl	si, 1	;@07A5D
	shl	si, 1	;@07A5F
	shl	si, 1	;@07A61
	LOADSEG	es, <si+MODULE_POOL_SEGMENTS>	;@07A63
	pop	si	;@07A67
endif
	mov	si, word ptr es:[si]	;@07A68
	mov	cx, 0Ah	;@07A6B
	call	PUT_NAME_PADDED	;@07A6E
@@14:	call PUT_INLINE	;@07A71
	db	5, 'ACBP='	;@07A74
	mov	al, byte ptr [bp+MSL_ACBP]	;@07A7A
	call	PUT_HEX_PAIR	;@07A7D
@@15:	call END_LINE	;@07A80
	mov	word ptr ds:[OUTPUT_POINTER], di	;@07A83
	pop	si	;@07A87
	pop	di	;@07A88
	pop	cx	;@07A89
	pop	bx	;@07A8A
	pop	ax	;@07A8B
	mov	sp, bp	;@07A8C
	pop	bp	;@07A8E
	ret	2	;@07A8F
; MAP_SEGMENTS frame: push bp / mov bp,sp / sub sp,2; AX on entry (register).
MSG_DETAILED	equ	-2	; AX on entry: 0 the plain segment list, 1 the detailed map; passed on to MAP_SEGMENT_LINE
; MAP_SEGMENTS: the segment list of the map ("Start Stop Length Name Class", and the
; detailed map with /s).
MAP_SEGMENTS:	push	bp	;@07A92
	mov	bp, sp	;@07A93
	sub	sp, 2	;@07A95
	mov	word ptr [bp+MSG_DETAILED], ax	;@07A98
	push	si	;@07A9B
	push	di	;@07A9C
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@07A9D
	call	END_LINE	;@07AA1
	cmp	word ptr [bp+MSG_DETAILED], 0	;@07AA4
ifndef	TC101
	je	@@1	;@07AA8
	call	PUT_INLINE	;@07AAA
	db	18h, 'Detailed map of segments'	;@07AAD
	jmp	short @@3	;@07AC6
@@1:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@07AC8
endif
	je	@@2	;@07ACD
	call	PUT_INLINE	;@07ACF
ifdef	TC101
	db	24, 'Detailed map of segments'	;~066DB
else
	db	'. Start         Length Name               Class'	;@07AD2
endif
	jmp	short @@3	;@07B01
@@2:	call PUT_INLINE	;@07B03
	db	'. Start  Stop   Length Name               Class'	;@07B06
@@3:	call END_LINE	;@07B35
	call	END_LINE	;@07B38
	mov	word ptr ds:[OUTPUT_POINTER], di	;@07B3B
	sub	di, di	;@07B3F
@@4:	cmp	di, word ptr ds:[SORT_LIST_END]	;@07B41
	jae	@@7	;@07B45
	LOADTAB	es, <SORT_LIST_SEG>	;@07B47
	mov	si, word ptr es:[di]	;@07B4B
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@07B4E
	mov	ax, word ptr es:[si+SG_LEADER]	;@07B52
	cmp	ax, 0FFFFh	;@07B56
	je	@@6	;@07B59
	cmp	word ptr [bp+MSG_DETAILED], 1	;@07B5B
	je	@@5	;@07B5F
ifndef	TC101
	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@07B61
endif
	test	byte ptr es:[si+SD_ACBP], 0E0h	;@07B65
	je	@@6	;@07B6A
	cmp	ax, si	;@07B6C
	jne	@@6	;@07B6E
@@5:	push	word ptr [bp+MSG_DETAILED]	;@07B70
	call	MAP_SEGMENT_LINE	;@07B73
@@6:	add	di, 2	;@07B76
	jmp	@@4	;@07B79
@@7:	pop	di	;@07B7B
	pop	si	;@07B7C
	mov	sp, bp	;@07B7D
	pop	bp	;@07B7F
	ret	;@07B80
; PUBLIC_SORT_KEYS: for the public symbols SI and DI: AX/BX = their offsets (SY_OFFSET), DL/DH =
; their flags; unless either is SYF_ABSOLUTE, SI/DI = the frame entries of their segments
; (through SG_STUB_SEGMENT for an overlay segment, which sets bit 0 of DL/DH), ES = GROUP_TABLE_SEG.
PUBLIC_SORT_KEYS:	push	si	;@07B81
	and	si, 3	;@07B82
	shl	si, 1	;@07B85
	shl	si, 1	;@07B87
	shl	si, 1	;@07B89
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@07B8B
	pop	si	;@07B8F
	mov	ax, word ptr es:[si+SY_OFFSET]	;@07B90
	mov	dl, byte ptr es:[si+SY_FLAGS]	;@07B94
	mov	si, word ptr es:[si]	;@07B98
	push	di	;@07B9B
	and	di, 3	;@07B9C
	shl	di, 1	;@07B9F
	shl	di, 1	;@07BA1
	shl	di, 1	;@07BA3
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@07BA5
	pop	di	;@07BA9
	mov	bx, word ptr es:[di+SY_OFFSET]	;@07BAA
	mov	dh, byte ptr es:[di+SY_FLAGS]	;@07BAE
	mov	di, word ptr es:[di]	;@07BB2
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@07BB5
	and	dx, 202h	;@07BB9
	jne	@@3	;@07BBD
	cmp	word ptr es:[si+SG_STUB_SEGMENT], -1	;@07BBF
	je	@@1	;@07BC4
	or	dl, 1	;@07BC6
	mov	si, word ptr es:[si+SG_STUB_SEGMENT]	;@07BC9
@@1:	mov	si, word ptr es:[si+SG_FRAME]	;@07BCD
	cmp	word ptr es:[di+SG_STUB_SEGMENT], -1	;@07BD0
	je	@@2	;@07BD5
	or	dh, 1	;@07BD7
	mov	di, word ptr es:[di+SG_STUB_SEGMENT]	;@07BDA
@@2:	mov	di, word ptr es:[di+SG_FRAME]	;@07BDE
	LOADTAB	es, <GROUP_TABLE_SEG>	;@07BE1
@@3:	ret	;@07BE5
; COMPARE_PUBLIC_ADDRESSES: the SORT comparison of the public list (SORT_LIST_SEG) for the debug
; information: absolute publics by flags (SYF_ABSOLUTE); others by linear address (frame paragraph * 16
; + offset), or paragraph then offset when either is in an overlay.
COMPARE_PUBLIC_ADDRESSES:	push	ax	;@07BE6
	push	bx	;@07BE7
	push	cx	;@07BE8
	push	dx	;@07BE9
	push	di	;@07BEA
	push	si	;@07BEB
	call	PUBLIC_SORT_KEYS	;@07BEC
	test	dx, 202h	;@07BEF
	jne	@@4	;@07BF3
	mov	si, word ptr es:[si+GE_PARAGRAPH]	;@07BF5
	mov	di, word ptr es:[di+GE_PARAGRAPH]	;@07BF9
	test	dx, 101h	;@07BFD
	je	@@1	;@07C01
	cmp	si, di	;@07C03
	jne	@@3	;@07C05
	jmp	short @@2	;@07C07
@@1:	cmp	si, di	;@07C09
	je	@@2	;@07C0B
	mov	cl, 4	;@07C0D
	rol	si, cl	;@07C0F
	rol	di, cl	;@07C11
	mov	cx, 0Fh	;@07C13
	and	cx, si	;@07C16
	xor	si, cx	;@07C18
	add	ax, si	;@07C1A
	adc	cl, ch	;@07C1C
	mov	dx, 0Fh	;@07C1E
	and	dx, di	;@07C21
	xor	di, dx	;@07C23
	add	bx, di	;@07C25
	adc	dl, dh	;@07C27
	cmp	cx, dx	;@07C29
	jne	@@3	;@07C2B
@@2:	cmp	ax, bx	;@07C2D
	je	@@5	;@07C2F
@@3:	lahf	;@07C31
	LOADTAB	es, <SORT_LIST_SEG>	;@07C32
	sahf	;@07C36
	pop	si	;@07C37
	pop	di	;@07C38
	pop	dx	;@07C39
	pop	cx	;@07C3A
	pop	bx	;@07C3B
	pop	ax	;@07C3C
	ret	;@07C3D
@@4:	and	dx, 202h	;@07C3E
	cmp	dl, dh	;@07C42
	jne	@@3	;@07C44
	jmp	@@2	;@07C46
@@5:	pop	si	;@07C48
	pop	di	;@07C49
	push	di	;@07C4A
	push	si	;@07C4B
	cmp	si, di	;@07C4C
	jmp	@@3	;@07C4E
; COMPARE_PUBLIC_VALUES: the SORT comparison of "Publics by Value" (MAP_PUBLICS): absolute
; publics by their flags (SYF_ABSOLUTE), others by frame number (GE_NUMBER), then offset, then entry address.
COMPARE_PUBLIC_VALUES:	push	ax	;@07C50
	push	bx	;@07C51
	push	cx	;@07C52
	push	dx	;@07C53
	push	di	;@07C54
	push	si	;@07C55
	call	PUBLIC_SORT_KEYS	;@07C56
	and	dx, 202h	;@07C59
	jne	@@3	;@07C5D
	mov	cx, word ptr es:[si+GE_NUMBER]	;@07C5F
	cmp	cx, word ptr es:[di+GE_NUMBER]	;@07C63
	jne	@@2	;@07C67
@@1:	cmp	ax, bx	;@07C69
	je	@@4	;@07C6B
@@2:	lahf	;@07C6D
	LOADTAB	es, <SORT_LIST_SEG>	;@07C6E
	sahf	;@07C72
	pop	si	;@07C73
	pop	di	;@07C74
	pop	dx	;@07C75
	pop	cx	;@07C76
	pop	bx	;@07C77
	pop	ax	;@07C78
	ret	;@07C79
@@3:	cmp	dh, dl	;@07C7A
	jne	@@2	;@07C7C
	jmp	@@1	;@07C7E
@@4:	pop	si	;@07C80
	pop	di	;@07C81
	push	di	;@07C82
	push	si	;@07C83
	cmp	si, di	;@07C84
	jmp	@@2	;@07C86
ifndef	IDE
; COMPARE_VALUES_3: the SORT comparison of "Publics by Value" under /3 (in place of
; COMPARE_PUBLIC_VALUES): the publics' segment frames (absolute ones as they are), then offsets.
; bug (seen by running): the offsets are subtracted the wrong way round, so with /3 /m the publics of one frame are
; listed from the highest offset down.
COMPARE_VALUES_3:	push	ax	;@07C88
	push	bx	;@07C89
	push	cx	;@07C8A
	push	dx	;@07C8B
	push	di	;@07C8C
	push	si	;@07C8D
	push	si	;@07C8E
	and	si, 3	;@07C8F
	shl	si, 1	;@07C92
	shl	si, 1	;@07C94
	shl	si, 1	;@07C96
	mov	es, word ptr [si+SYMBOL_POOL_SEGS]	;@07C98
	pop	si	;@07C9C
	push	word ptr es:[si+SY_OFFSET+2]	;@07C9D
	push	word ptr es:[si+SY_OFFSET]	;@07CA1
	mov	dl, byte ptr es:[si+SY_FLAGS]	;@07CA5
	mov	si, word ptr es:[si]	;@07CA9
	push	di	;@07CAC
	and	di, 3	;@07CAD
	shl	di, 1	;@07CB0
	shl	di, 1	;@07CB2
	shl	di, 1	;@07CB4
	mov	es, word ptr [di+SYMBOL_POOL_SEGS]	;@07CB6
	pop	di	;@07CBA
	mov	ax, word ptr es:[di+SY_OFFSET]	;@07CBB
	mov	bx, word ptr es:[di+SY_OFFSET+2]	;@07CBF
	mov	dh, byte ptr es:[di+SY_FLAGS]	;@07CC3
	mov	di, word ptr es:[di]	;@07CC7
	and	dx, 202h	;@07CCA
	cmp	dx, 202h	;@07CCE
	je	@@5	;@07CD2
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]	;@07CD4
	or	dl, dl	;@07CD8
	jne	@@1	;@07CDA
	mov	si, word ptr es:[si+SG_FRAME]	;@07CDC
@@1:	or	dh, dh	;@07CDF
	jne	@@2	;@07CE1
	mov	di, word ptr es:[di+SG_FRAME]	;@07CE3
@@2:	mov	es, word ptr ds:[GROUP_TABLE_SEG]	;@07CE6
	sub	cx, cx	;@07CEA
	or	dl, dl	;@07CEC
	jne	@@3	;@07CEE
	mov	cx, word ptr es:[si+GE_NUMBER]	;@07CF0
@@3:	or	dh, dh	;@07CF4
	mov	dx, 0	;@07CF6
	jne	@@4	;@07CF9
	mov	dx, word ptr es:[di+GE_NUMBER]	;@07CFB
@@4:	cmp	cx, dx	;@07CFF
@@5:	pop	cx	;@07D01
	pop	dx	;@07D02
	jne	@@6	;@07D03
	cmp	bx, dx	;@07D05
	jne	@@6	;@07D07
	cmp	ax, cx	;@07D09
	je	@@7	;@07D0B
@@6:	lahf	;@07D0D
	mov	es, word ptr ds:[SORT_LIST_SEG]	;@07D0E
	sahf	;@07D12
	pop	si	;@07D13
	pop	di	;@07D14
	pop	dx	;@07D15
	pop	cx	;@07D16
	pop	bx	;@07D17
	pop	ax	;@07D18
	ret	;@07D19
@@7:	pop	si	;@07D1A
	pop	di	;@07D1B
	push	di	;@07D1C
	push	si	;@07D1D
	cmp	si, di	;@07D1E
	jmp	@@6	;@07D20
endif
; COMPARE_PUBLIC_NAMES: the SORT comparison of the map's "Publics by Name": the two publics'
; names.
COMPARE_PUBLIC_NAMES:	push	ax	;@07D22
	push	bx	;@07D23
	push	cx	;@07D24
	push	di	;@07D25
	push	si	;@07D26
	push	ds	;@07D27
	push	di	;@07D28
	and	di, 3	;@07D29
	shl	di, 1	;@07D2C
	shl	di, 1	;@07D2E
	shl	di, 1	;@07D30
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@07D32
	pop	di	;@07D36
	mov	di, word ptr es:[di+SY_NAME]	;@07D37
	push	si	;@07D3B
	and	si, 3	;@07D3C
	shl	si, 1	;@07D3F
	shl	si, 1	;@07D41
	shl	si, 1	;@07D43
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@07D45
	pop	si	;@07D49
	mov	si, word ptr es:[si+SY_NAME]	;@07D4A
	push	di	;@07D4E
	and	di, 3	;@07D4F
	shl	di, 1	;@07D52
	shl	di, 1	;@07D54
	shl	di, 1	;@07D56
	LOADSEG	es, <di+NAME_POOL_SEGMENTS>	;@07D58
	pop	di	;@07D5C
	inc	di	;@07D5D
	inc	di	;@07D5E
	push	si	;@07D5F
	and	si, 3	;@07D60
	shl	si, 1	;@07D63
	shl	si, 1	;@07D65
	shl	si, 1	;@07D67
	LOADSEG	ds, <si+NAME_POOL_SEGMENTS>	;@07D69
	pop	si	;@07D6D
	inc	si	;@07D6E
	inc	si	;@07D6F
	lodsb	;@07D70
	cmp	al, byte ptr es:[di]	;@07D71
	lahf	;@07D74
	jbe	@@1	;@07D75
	mov	al, byte ptr es:[di]	;@07D77
@@1:	inc	di	;@07D7A
	mov	cl, al	;@07D7B
	xor	ch, ch	;@07D7D
@@2:	lodsb	;@07D7F
	mov	bl, byte ptr es:[di]	;@07D80
	inc	di	;@07D83
	or	al, 20h	;@07D84
	or	bl, 20h	;@07D86
	cmp	al, bl	;@07D89
	jne	@@3	;@07D8B
	loop	@@2	;@07D8D
	sahf	;@07D8F
@@3:	pop	ds	;@07D90
	lahf	;@07D91
	LOADTAB	es, <SORT_LIST_SEG>	;@07D92
	sahf	;@07D96
	pop	si	;@07D97
	pop	di	;@07D98
	pop	cx	;@07D99
	pop	bx	;@07D9A
	pop	ax	;@07D9B
	ret	;@07D9C
; BUILD_PUBLIC_LIST: refill the sort list (SORT_LIST_SEG) with the public symbols of linked modules
; (and, for NE output, referenced imports), for the sorts that follow.
BUILD_PUBLIC_LIST:	push	si	;@07D9D
	push	di	;@07D9E
	mov	word ptr ds:[SORT_LIST_END], 0	;@07D9F
	sub	si, si	;@07DA5
	push	si	;@07DA7
	mov	bx, SYMBOL_POOL0_FREE-2	;@07DA8
	JMPN	@@7	;@07DAB
ifndef	TC101
@@1:	mov	bx, word ptr es:[si+SY_IMPORT]	;@07DAD
	LOADTAB	es, <IMPORT_TABLE_SEG>	;@07DB1
	cmp	word ptr es:[bx+IMP_REFERENCED], 0	;@07DB5
	jne	@@4	;@07DBA
	jmp	short @@6	;@07DBC
endif
@@2:	push	bx	;@07DBE
	push	si	;@07DBF
	and	si, 3	;@07DC0
	shl	si, 1	;@07DC3
	shl	si, 1	;@07DC5
	shl	si, 1	;@07DC7
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@07DC9
	pop	si	;@07DCD
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@07DCE
	je	@@3	;@07DD3
	test	byte ptr es:[si+SY_FLAGS], SYF_IMPORTED	;@07DD5
	jne	@@1	;@07DDA
endif
@@3:	test	byte ptr es:[si+SY_FLAGS], SYF_LOCAL or SYF_EXTERNAL	;@07DDC
	jne	@@6	;@07DE1
	mov	bx, word ptr es:[si+SY_MODULE]	;@07DE3
	cmp	bx, -1	;@07DE7
	je	@@6	;@07DEA
ifdef	TC101
	LOADTAB	es, MODULE_POOL_SEGMENTS	;~069BF
else
	push	bx	;@07DEC
	and	bx, 3	;@07DED
	shl	bx, 1	;@07DF0
	shl	bx, 1	;@07DF2
	shl	bx, 1	;@07DF4
	LOADSEG	es, <bx+MODULE_POOL_SEGMENTS>	;@07DF6
	pop	bx	;@07DFA
endif
	cmp	word ptr es:[bx+MD_LINK_ORDER], 2	;@07DFB
	jb	@@6	;@07E00
@@4:	mov	di, 2	;@07E02
	push	di	;@07E05
	mov	di, SORT_LIST_END-2	;@07E06
	call	ALLOC_FROM_POOL	;@07E09
	jae	@@5	;@07E0C
	call	FAIL_POOL_FULL	;@07E0E
@@5:	mov	word ptr es:[di], si	;@07E11
@@6:	pop	bx	;@07E14
	add	si, word ptr ds:[SYMBOL_ENTRY_SIZE]	;@07E15
@@7:	cmp	si, word ptr [bx+PL_FREE]	;@07E19
	jb	@@2	;@07E1C
	cmp	bx, SYMBOL_POOL2_FREE-2	;@07E1E
	ja	@@8	;@07E22
	add	bx, 8	;@07E24
	pop	si	;@07E27
	inc	si	;@07E28
	push	si	;@07E29
	jmp	@@7	;@07E2A
@@8:	pop	si	;@07E2C
	pop	di	;@07E2D
	pop	si	;@07E2E
	ret	;@07E2F
; PUBLIC_ADDRESS: the address of the public at ES:SI: AX its frame, CX the offset's low word, BX its
; high word, DL its SY_FLAGS, DH 0. The frame is the GE_PARAGRAPH (GE_NUMBER for a new exe) of its
; segment's frame, through SG_STUB_SEGMENT for an overlay public; for an absolute public
; (SYF_ABSOLUTE) its SY_SEGMENT frame; for a segment of alignment 0 its SG_ABS_FRAME, with DH = 1.
; All of AX, BX, CX, DX zero for an imported public (SYF_IMPORTED).
PUBLIC_ADDRESS:	xor	ax, ax	;@07E30
	cwd	;@07E32
ifndef	TC101
	test	byte ptr es:[si+SY_FLAGS], SYF_IMPORTED	;@07E33
	je	@@1	;@07E38
	mov	cx, ax	;@07E3A
	mov	bx, ax	;@07E3C
	ret	;@07E3E
endif
@@1:	push	si	;@07E3F
	mov	cx, word ptr es:[si+SY_OFFSET]	;@07E40
ifdef	IDE
	sub	bx, bx	;+6CD8
else
	mov	bx, word ptr es:[si+SY_OFFSET+2]	;@07E44
endif
	mov	dl, byte ptr es:[si+SY_FLAGS]	;@07E48
	mov	si, word ptr es:[si]	;@07E4C
	test	dl, 2	;@07E4F
	jne	@@5	;@07E52
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@07E54
	cmp	word ptr es:[si+SG_STUB_SEGMENT], -1	;@07E58
ifdef	TC101
	je	@@6	;~06A19
else
	je	@@2	;@07E5D
endif
	mov	si, word ptr es:[si+SG_STUB_SEGMENT]	;@07E5F
ifndef	TC101
@@2:	LOADTAB	es, <SEGDEF_TABLE_SEG>	;@07E63
endif
@@6:	mov	al, byte ptr es:[si+SD_ACBP]	;@07E67
ifndef	TC101
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@07E6B
endif
	mov	si, word ptr es:[si+SG_FRAME]	;@07E6F
	test	al, 0E0h	;@07E72
	je	@@4	;@07E74
	LOADTAB	es, <GROUP_TABLE_SEG>	;@07E76
	mov	ax, word ptr es:[si+GE_PARAGRAPH]	;@07E7A
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@07E7E
	je	@@3	;@07E83
	mov	ax, word ptr es:[si+GE_NUMBER]	;@07E85
endif
@@3:	pop	si	;@07E89
	ret	;@07E8A
@@4:	mov	dh, 1	;@07E8B
@@5:	mov	ax, si	;@07E8D
	jmp	@@3	;@07E8F
; MAP_PUBLICS: the publics of the map, by name and by value ("idle" for unused ones).
MAP_PUBLICS:	call	BUILD_PUBLIC_LIST	;@07E91
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@07E94
	call	PUT_INLINE	;@07E98
	db	'!  Address         Publics by Name'	;@07E9B
	mov	bp, offset COMPARE_PUBLIC_NAMES	;@07EBD
	call	@@1	;@07EC0
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@07EC3
	call	PUT_INLINE	;@07EC7
	db	'"  Address         Publics by Value'	;@07ECA
	mov	bp, offset COMPARE_PUBLIC_VALUES	;@07EED
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@07EF0
	je	@@1	;@07EF5
	mov	bp, offset COMPARE_VALUES_3	;@07EF7
endif
	call	@@1	;@07EFA
	ret	;@07EFD
@@1:	push	di	;@07EFE
	mov	cx, word ptr ds:[SORT_LIST_END]	;@07EFF
	LOADTAB	es, <SORT_LIST_SEG>	;@07F03
	call	SORT	;@07F07
	pop	di	;@07F0A
	call	END_LINE	;@07F0B
	call	END_LINE	;@07F0E
	sub	bx, bx	;@07F11
	jmp	short @@7	;@07F13
@@2:	mov	al, 20h	;@07F15
	call	EMIT_CHAR	;@07F17
	LOADTAB	es, <SORT_LIST_SEG>	;@07F1A
	mov	si, word ptr es:[bx]	;@07F1E
	push	bx	;@07F21
	push	si	;@07F22
	and	si, 3	;@07F23
	shl	si, 1	;@07F26
	shl	si, 1	;@07F28
	shl	si, 1	;@07F2A
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@07F2C
	pop	si	;@07F30
	push	word ptr es:[si+SY_NAME]	;@07F31
	call	PUBLIC_ADDRESS	;@07F35
	call	WRITE_HEXWORD	;@07F38
	mov	al, 3Ah	;@07F3B
	call	EMIT_CHAR	;@07F3D
ifndef	IDE
	cmp	byte ptr ds:[USE32_PROCESSING], 0	;@07F40
	je	@@3	;@07F45
	xchg	ax, bx	;@07F47
	call	PUT_HEX_DIGIT	;@07F48
endif
@@3:	xchg	ax, cx	;@07F4B
	call	WRITE_HEXWORD	;@07F4C
	cmp	byte ptr ds:[MAP_DETAILED_SEGMENTS], 1	;@07F4F
	jne	@@4	;@07F54
	test	dl, 1	;@07F56
	jne	@@4	;@07F59
	call	PUT_INLINE	;@07F5B
	db	7, ' idle  '	;@07F5E
	jmp	short @@6	;@07F66
@@4:	test	dl, 2	;@07F68
	jne	@@5	;@07F6B
	call	PUT_INLINE	;@07F6D
	db	7, '       '	;@07F70
	jmp	short @@6	;@07F78
@@5:	call PUT_INLINE	;@07F7A
	db	7, '  Abs  '	;@07F7D
@@6:	pop	si	;@07F85
	call	PUT_SYMBOL_NAME	;@07F86
	call	END_LINE	;@07F89
	pop	bx	;@07F8C
	add	bx, 2	;@07F8D
@@7:	cmp	bx, word ptr ds:[SORT_LIST_END]	;@07F90
	jae	@@8	;@07F94
	jmp	@@2	;@07F96
@@8:	call END_LINE	;@07F99
	mov	word ptr ds:[OUTPUT_POINTER], di	;@07F9C
	ret	;@07FA0
; PUT_SEGTABLE_ENTRY: put the 8-byte entry at SEGTABLE_ENT_FRAME in the segment table, and its address in the
; relocation table.
PUT_SEGTABLE_ENTRY:	push	si	;@07FA1
	push	di	;@07FA2
	push	ax	;@07FA3
	push	bx	;@07FA4
	push	cx	;@07FA5
	push	dx	;@07FA6
	mov	cl, 3	;@07FA7
	dec	ax	;@07FA9
	shl	ax, cl	;@07FAA
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@07FAC
	mov	bx, word ptr ds:[EXEINFO_SEGMENT]	;@07FB0
	mov	dx, word ptr es:[bx+SG_OFFSET]	;@07FB4
	mov	cl, 4	;@07FB8
	shr	dx, cl	;@07FBA
	mov	bx, word ptr es:[bx+SG_FRAME]	;@07FBC
	LOADTAB	es, <GROUP_TABLE_SEG>	;@07FBF
	add	dx, word ptr es:[bx+GE_PARAGRAPH]	;@07FC3
	mov	word ptr ds:[RELOCATION_ITEM], ax	;@07FC7
	mov	word ptr ds:[RELOCATION_ITEM+2], dx	;@07FCA
	xchg	ax, cx	;@07FCE
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@07FCF
	mov	ax, 8	;@07FD3
	mov	si, SEGTABLE_ENT_FRAME	;@07FD6
	call	IMAGE_PUT_BUFFER	;@07FD9
	inc	word ptr ds:[EXE_RELOC_COUNT]	;@07FDC
	mov	ax, word ptr ds:[RELOC_FILE_POS]	;@07FE0
	mov	dx, word ptr ds:[RELOC_FILE_POS+2]	;@07FE3
	mov	cx, 4	;@07FE7
	add	word ptr ds:[RELOC_FILE_POS], cx	;@07FEA
	adc	word ptr ds:[RELOC_FILE_POS+2], 0	;@07FEE
	mov	si, RELOCATION_ITEM	;@07FF3
	call	STORE_IMAGE	;@07FF6
	pop	dx	;@07FF9
	pop	cx	;@07FFA
	pop	bx	;@07FFB
	pop	ax	;@07FFC
	pop	di	;@07FFD
	pop	si	;@07FFE
	ret	;@07FFF
; SEGTABLE_ENTRY: the overlay manager's segment table entry of the frame entry DI (ES =
; GROUP_TABLE_SEG): its paragraph, start offset (GE_FRAME_OFFSET), end offset (start nibble +
; GE_SIZE) and flags (1 kind 1 or 2, code or stub; 2 a stub frame ending at 20h or later; 4 kind
; FEh, an extra frame), written as entry GE_NUMBER by PUT_SEGTABLE_ENTRY.
SEGTABLE_ENTRY:	push	si	;@08000
	push	di	;@08001
	mov	ax, word ptr es:[di+GE_PARAGRAPH]	;@08002
	mov	word ptr ds:[SEGTABLE_ENT_FRAME], ax	;@08006
	mov	ax, word ptr es:[di+GE_FRAME_OFFSET]	;@08009
	mov	word ptr ds:[SEGTABLE_ENT_MIN_OFFSET], ax	;@0800D
	mov	si, 0Fh	;@08010
	and	si, ax	;@08013
	add	si, word ptr es:[di+GE_SIZE]	;@08015
	mov	word ptr ds:[SEGTABLE_ENT_MAX_OFFSET], si	;@08019
	sub	dx, dx	;@0801D
	mov	cl, byte ptr es:[di+GE_KIND]	;@0801F
	cmp	cl, 0FEh	;@08023
	jne	@@1	;@08026
	or	dx, 4	;@08028
@@1:	cmp	cl, 0	;@0802B
	jle	@@2	;@0802E
	or	dx, 1	;@08030
	cmp	cl, 2	;@08033
	jl	@@2	;@08036
	cmp	si, 20h	;@08038
	jb	@@2	;@0803B
	or	dx, 2	;@0803D
@@2:	mov	word ptr ds:[SEGTABLE_ENT_FLAGS], dx	;@08040
	mov	ax, word ptr es:[di+GE_NUMBER]	;@08044
	call	PUT_SEGTABLE_ENTRY	;@08048
	pop	di	;@0804B
	pop	si	;@0804C
	ret	;@0804D
; WRITE_PROGRAM_NAME: write 12 bytes of the output file's name from after its last backslash at
; __EXENAME__ in _EXEINFO_; with __EXEDATE__ also today's date from DOS (EXE_DATE_MONTH_DAY,
; EXE_DATE_YEAR, 4 bytes) at __EXEDATE__.
WRITE_PROGRAM_NAME:	mov	bx, word ptr ds:[EXENAME_SYMBOL]	;@0804E
	push	bx	;@08052
	and	bx, 3	;@08053
	shl	bx, 1	;@08056
	shl	bx, 1	;@08058
	shl	bx, 1	;@0805A
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@0805C
	pop	bx	;@08060
	mov	cx, word ptr es:[bx+SY_OFFSET]	;@08061
	mov	si, word ptr ds:[EXEINFO_SEGMENT]	;@08065
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@08069
	mov	si, word ptr es:[si+SG_FRAME]	;@0806D
	LOADTAB	es, <GROUP_TABLE_SEG>	;@08070
	mov	dx, word ptr es:[si+GE_PARAGRAPH]	;@08074
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@08078
	push	dx	;@0807C
	push	ds	;@0807D
	mov	si, word ptr ds:[OUTPUT_NAME_LIST]	;@0807E
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@08082
	mov	di, ds	;@08086
	mov	ds, word ptr [bx]	;@08088
	push	bx	;@0808A
	lea	si, [si+2]	;@0808B
	cld	;@0808E
@@1:	mov	bx, si	;@0808F
@@2:	lodsb	;@08091
	cmp	al, 5Ch	;@08092
	je	@@1	;@08094
	or	al, al	;@08096
	jne	@@2	;@08098
	mov	si, bx	;@0809A
	mov	ax, 0Ch	;@0809C
	pop	bx	;@0809F
	pop	ds	;@080A0
	call	SET_IMAGE	;@080A1
ifndef	TC101
	test	word ptr ds:[OVERLAY_PUBLICS_FOUND], 8	;@080A4
	je	@@4	;@080AA
endif
	mov	ah, 2Ah	;@080AC
	int	21h	;@080AE
	mov	word ptr ds:[EXE_DATE_MONTH_DAY], dx	;@080B0
	mov	word ptr ds:[EXE_DATE_YEAR], cx	;@080B4
	mov	bx, word ptr ds:[EXEDATE_SYMBOL]	;@080B8
	push	bx	;@080BC
	and	bx, 3	;@080BD
	shl	bx, 1	;@080C0
	shl	bx, 1	;@080C2
	shl	bx, 1	;@080C4
	LOADSEG	es, <bx+SYMBOL_POOL_SEGS>	;@080C6
	pop	bx	;@080CA
	mov	cx, word ptr es:[bx+SY_OFFSET]	;@080CB
	pop	dx	;@080CF
	mov	ax, 4	;@080D0
	mov	si, EXE_DATE_MONTH_DAY	;@080D3
	call	IMAGE_PUT_BUFFER	;@080D6
@@3:	ret	;@080D9
ifndef	TC101
@@4:	add	sp, 2	;@080DA
	jmp	@@3	;@080DD
endif
; WRITE_OVERLAY_TABLES: fill in the overlay manager's segment table (an entry for each
; resident segment) and the program's file name, as PREPARE_OVERLAY_TABLES asked.
WRITE_OVERLAY_TABLES:	cmp	word ptr ds:[WANT_SEGMENT_TABLE], 1	;@080DF
	je	@@1	;@080E4
	cmp	word ptr ds:[WANT_PROGRAM_NAME], 1	;@080E6
	je	@@4	;@080EB
	ret	;@080ED
@@1:	mov	bx, word ptr ds:[EXEINFO_SEGMENT]	;@080EE
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@080F2
	mov	ax, word ptr es:[bx+SG_OFFSET]	;@080F6
	mov	bx, word ptr es:[bx+SG_FRAME]	;@080FA
	LOADTAB	es, <GROUP_TABLE_SEG>	;@080FD
	mov	dx, word ptr es:[bx+GE_PARAGRAPH]	;@08101
	mov	cl, 4	;@08105
	shr	ax, cl	;@08107
	add	dx, ax	;@08109
	mov	word ptr ds:[SEGTABLE_PARAGRAPH], dx	;@0810B
	sub	si, si	;@0810F
	jmp	short @@3	;@08111
@@2:	LOADTAB	es, <GROUP_TABLE_SEG>	;@08113
	cmp	byte ptr es:[si+GE_KIND], 3	;@08117
	jge	@@4	;@0811C
	mov	di, si	;@0811E
	call	SEGTABLE_ENTRY	;@08120
	add	si, 14h	;@08123
@@3:	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@08126
	jb	@@2	;@0812A
@@4:	cmp	word ptr ds:[WANT_PROGRAM_NAME], 1	;@0812C
	jne	@@5	;@08131
	call	WRITE_PROGRAM_NAME	;@08133
@@5:	ret	;@08136
; WRITE_OVERLAY_TRAP: put the interrupt instruction of the overlay stubs (OVERLAY_INT_INSTRUCTION) at __OVRTRAP__, when
; the program has it.
WRITE_OVERLAY_TRAP:	mov	dx, word ptr ds:[OVRTRAP_FRAME]	;@08137
	cmp	dx, -1	;@0813B
	je	@@1	;@0813E
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@08140
	mov	cx, word ptr ds:[OVRTRAP_OFFSET]	;@08144
	mov	ax, 2	;@08148
	mov	si, OVERLAY_INT_INSTRUCTION	;@0814B
	call	IMAGE_PUT_BUFFER	;@0814E
@@1:	ret	;@08151
; OVERLAY_STUB_HEADER: write the 32-byte header (STUB_HEADER_INT3F on) at the start of the stub segment of the
; overlay frame BX (DI its first segment): INT 3Fh, the overlay's offset from the first overlay
; (FIRST_OVERLAY_PARAGRAPH), its size, its relocation bytes, and how many 5-byte stub entries follow.
OVERLAY_STUB_HEADER:	push	ax	;@08152
	push	bx	;@08153
	push	cx	;@08154
	push	dx	;@08155
	push	di	;@08156
	push	si	;@08157
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@08158
	mov	si, word ptr es:[di+SG_STUB_SEGMENT]	;@0815C
	mov	si, word ptr es:[si+SG_FRAME]	;@08160
	LOADTAB	es, <GROUP_TABLE_SEG>	;@08163
	mov	ax, word ptr es:[bx+GE_PARAGRAPH]	;@08167
	mov	cl, byte ptr es:[bx+GE_PARAGRAPH_HI]	;@0816B
	mov	ch, 0	;@0816F
	sub	ax, word ptr ds:[FIRST_OVERLAY_PARAGRAPH]	;@08171
	sbb	cl, ch	;@08175
	mov	ch, 4	;@08177
@@1:	shl	ax, 1	;@08179
	rcl	cl, 1	;@0817B
	dec	ch	;@0817D
	jne	@@1	;@0817F
	mov	word ptr ds:[STUB_OVERLAY_FILE_POS], ax	;@08181
	mov	word ptr ds:[STUB_OVERLAY_FILE_POS+2], cx	;@08184
	mov	ax, word ptr es:[bx+GE_SIZE]	;@08188
	mov	word ptr ds:[STUB_CODE_SIZE], ax	;@0818C
	mov	ax, word ptr es:[bx+GE_RELOC_COUNT]	;@0818F
	shl	ax, 1	;@08193
	mov	word ptr ds:[STUB_FIXUP_BYTES], ax	;@08195
	mov	ax, word ptr es:[si+GE_SIZE]	;@08198
	sub	ax, 20h	;@0819C
	mov	cx, 5	;@0819F
	sub	dx, dx	;@081A2
	div	cx	;@081A4
	mov	word ptr ds:[STUB_ENTRY_COUNT], ax	;@081A6
	mov	dx, word ptr es:[si+GE_PARAGRAPH]	;@081A9
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@081AD
	sub	cx, cx	;@081B1
	mov	ax, 20h	;@081B3
	mov	si, STUB_HEADER_INT3F	;@081B6
	call	IMAGE_PUT_BUFFER	;@081B9
	pop	si	;@081BC
	pop	di	;@081BD
	pop	dx	;@081BE
	pop	cx	;@081BF
	pop	bx	;@081C0
	pop	ax	;@081C1
	ret	;@081C2
; OVERLAY_STUB_ENTRIES: a 5-byte stub entry (an INT 3Fh and the offset) for each public of the
; overlay.
OVERLAY_STUB_ENTRIES:	push	ax	;@081C3
	push	bx	;@081C4
	push	cx	;@081C5
	push	dx	;@081C6
	push	di	;@081C7
	push	si	;@081C8
	mov	byte ptr ds:[STUB_ENTRY_ZERO], 0	;@081C9
	mov	bx, word ptr ds:[OVERLAY_INT_INSTRUCTION]	;@081CE
	mov	word ptr ds:[STUB_ENTRY_INT3F], bx	;@081D2
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@081D6
	mov	si, word ptr es:[di+SG_STUB_SEGMENT]	;@081DA
	mov	di, word ptr es:[si+SG_FRAME]	;@081DE
	mov	si, word ptr es:[si+SG_PUBLICS]	;@081E1
	LOADTAB	es, <GROUP_TABLE_SEG>	;@081E5
	mov	dx, word ptr es:[di+GE_PARAGRAPH]	;@081E9
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@081ED
@@1:	cmp	si, -1	;@081F1
	je	@@2	;@081F4
	push	si	;@081F6
	and	si, 3	;@081F7
	shl	si, 1	;@081FA
	shl	si, 1	;@081FC
	shl	si, 1	;@081FE
	LOADSEG	es, <si+SYMBOL_POOL_SEGS>	;@08200
	pop	si	;@08204
	push	word ptr es:[si+SY_NEXT_IN_SEGMENT]	;@08205
	mov	ax, word ptr es:[si+SY_OFFSET]	;@08209
	mov	word ptr ds:[STUB_ENTRY_OFFSET], ax	;@0820D
	mov	cx, word ptr es:[si+SY_STUB_OFFSET]	;@08210
	mov	ax, 5	;@08214
	mov	si, STUB_ENTRY_INT3F	;@08217
	call	IMAGE_PUT_BUFFER	;@0821A
	pop	si	;@0821D
	jmp	@@1	;@0821E
@@2:	pop	si	;@08220
	pop	di	;@08221
	pop	dx	;@08222
	pop	cx	;@08223
	pop	bx	;@08224
	pop	ax	;@08225
	ret	;@08226
; OVERLAY_DATA_SIZE: DX:AX = the bytes from the first overlay (FIRST_OVERLAY_FRAME, 16 *
; GE_PARAGRAPH) to the end of the image (IMAGE_SIZE), rounded up to a paragraph; 0 with no overlays.
OVERLAY_DATA_SIZE:	push	bx	;@08227
	push	cx	;@08228
	mov	bx, word ptr ds:[FIRST_OVERLAY_FRAME]	;@08229
	cmp	bx, -1	;@0822D
	jne	@@1	;@08230
	sub	ax, ax	;@08232
	cwd	;@08234
	jmp	short @@2	;@08235
@@1:	LOADTAB	es, <GROUP_TABLE_SEG>	;@08237
	mov	ax, 10h	;@0823B
	mul	word ptr es:[bx+GE_PARAGRAPH]	;@0823E
	xchg	ax, bx	;@08242
	mov	cx, dx	;@08243
	mov	dx, word ptr ds:[IMAGE_SIZE+2]	;@08245
	mov	ax, word ptr ds:[IMAGE_SIZE]	;@08249
	sub	ax, bx	;@0824C
	sbb	dx, cx	;@0824E
	add	ax, 0Fh	;@08250
	adc	dx, 0	;@08253
	and	al, 0F0h	;@08256
@@2:	pop	cx	;@08258
	pop	bx	;@08259
	ret	;@0825A
; WRITE_FBOV_HEADER: build the 14-byte header at FBOV_HEADER ('FBOV', the overlay data's size
; (OVERLAY_DATA_SIZE), the segment table's file offset and its entry count, 0 and 0 with no table)
; and write it at FBOV_HEADER_PARAGRAPH.
WRITE_FBOV_HEADER:	push	si	;@0825B
	push	di	;@0825C
	mov	di, FBOV_HEADER	;@0825D
	mov	word ptr [di], 4246h	;@08260
	mov	word ptr [di+2], 564Fh	;@08264
	call	OVERLAY_DATA_SIZE	;@08269
	mov	word ptr [di+4], ax	;@0826C
	mov	word ptr [di+6], dx	;@0826F
	mov	dx, word ptr ds:[SEGTABLE_PARAGRAPH]	;@08272
	cmp	dx, -1	;@08276
	jne	@@1	;@08279
	sub	ax, ax	;@0827B
	cwd	;@0827D
	sub	cx, cx	;@0827E
	jmp	short @@3	;@08280
@@1:	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@08282
	mov	ax, 10h	;@08286
	mul	dx	;@08289
	mov	bx, word ptr ds:[FIRST_OVERLAY_FRAME]	;@0828B
	cmp	bx, -1	;@0828F
	je	@@2	;@08292
	LOADTAB	es, <GROUP_TABLE_SEG>	;@08294
	mov	cx, word ptr es:[bx+GE_NUMBER]	;@08298
	dec	cx	;@0829C
	jmp	short @@3	;@0829D
@@2:	mov	cx, word ptr ds:[NE_SEGMENT_COUNT]	;@0829F
@@3:	mov	word ptr [di+8], ax	;@082A3
	mov	word ptr [di+0Ah], dx	;@082A6
	mov	word ptr [di+0Ch], cx	;@082A9
	mov	ax, 0Eh	;@082AC
	xor	cx, cx	;@082AF
	mov	dx, word ptr ds:[FBOV_HEADER_PARAGRAPH]	;@082B1
	add	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@082B5
	mov	si, FBOV_HEADER	;@082B9
	call	IMAGE_PUT_BUFFER	;@082BC
	pop	di	;@082BF
	pop	si	;@082C0
	ret	;@082C1
; WRITE_OVERLAY_STUBS: for each overlay frame from FIRST_OVERLAY_FRAME on, its stub header and
; stub entries; then the FBOV header, which is also written with no overlays when the overlay
; manager's segment table is wanted (WANT_SEGMENT_TABLE).
WRITE_OVERLAY_STUBS:	push	si	;@082C2
	push	di	;@082C3
	mov	bx, word ptr ds:[FIRST_OVERLAY_FRAME]	;@082C4
	cmp	bx, -1	;@082C8
	jne	@@1	;@082CB
	cmp	word ptr ds:[WANT_SEGMENT_TABLE], 1	;@082CD
	je	@@3	;@082D2
	jmp	short @@4	;@082D4
@@1:	push	ds	;@082D6
	pop	es	;@082D7
	xor	ax, ax	;@082D8
	mov	cx, 20h	;@082DA
	mov	di, STUB_HEADER_INT3F	;@082DD
	rep stosb	;@082E0
	mov	ax, word ptr ds:[OVERLAY_INT_INSTRUCTION]	;@082E2
	mov	word ptr ds:[STUB_HEADER_INT3F], ax	;@082E5
	LOADTAB	es, <GROUP_TABLE_SEG>	;@082E8
	mov	ax, word ptr es:[bx+GE_PARAGRAPH]	;@082EC
	mov	word ptr ds:[FIRST_OVERLAY_PARAGRAPH], ax	;@082F0
@@2:	mov	di, word ptr es:[bx+GE_FIRST_SEGMENT]	;@082F3
	call	OVERLAY_STUB_HEADER	;@082F7
	call	OVERLAY_STUB_ENTRIES	;@082FA
	add	bx, 14h	;@082FD
	cmp	bx, word ptr ds:[GROUP_TABLE_END]	;@08300
	jae	@@3	;@08304
	LOADTAB	es, <GROUP_TABLE_SEG>	;@08306
	jmp	@@2	;@0830A
@@3:	call	WRITE_FBOV_HEADER	;@0830C
@@4:	pop	di	;@0830F
	pop	si	;@08310
	ret	;@08311
; OPEN_MAP_FILE: create the map file (unless /x), its handle in [MAP_FILE_HANDLE].
OPEN_MAP_FILE:	cmp	byte ptr ds:[MAP_FILE_WANTED], 1	;@08312
	jne	@@1	;@08317
	push	ds	;@08319
	mov	dx, word ptr ds:[MAP_NAME_LIST]	;@0831A
ifndef	IDE
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0831E
	mov	ds, word ptr [bx]	;@08322
endif
	add	dx, 2	;@08324
ifndef	IDE
	mov	ah, 3Ch	;@08327
	xor	cx, cx	;@08329
endif
ifdef	IDE
	call	MAKE_FILE	;+7238
else
	call	OPEN_INPUT	;@0832B
endif
	pop	ds	;@0832E
	mov	word ptr ds:[MAP_FILE_HANDLE], ax	;@0832F
@@1:	ret	;@08332
; PREDEFINE_NAMES: hash the linker's own names from the table PREDEFINED_NAMES, each
; name entry into its PN_VARIABLE: the segment, class and group names (CODE, DGROUP, BSS, STACK,
; _TEXT, ...; flag 80h), the floating-point fixup names FIARQQ...FJCRQQ, WEP and __WEP. Then
; rewrite the text of the '????' entry (OVERLAY_CLASS_NAME) as ':OVY' (its place in the hash table is still that of '????', so that no
; object's class name can match it).
ifdef	TC101
PREDEFINE_NAMES:	mov	si, offset S_CODE	;~06ED4
	mov	ah, 80h	;~06ED7
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;~06ED9
	call	LOOKUP_COUNTED_NAME	;~06EDD
	mov	word ptr ds:[CODE_NAME], bx	;~06EE0
	mov	si, offset S_EXEINFO	;~06EE4
	mov	ah, 80h	;~06EE7
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;~06EE9
	call	LOOKUP_COUNTED_NAME	;~06EED
	mov	word ptr ds:[EXEINFO_NAME], bx	;~06EF0
	mov	si, offset S_OVRINFO	;~06EF4
	mov	ah, 80h	;~06EF7
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;~06EF9
	call	LOOKUP_COUNTED_NAME	;~06EFD
	mov	word ptr ds:[OVRINFO_NAME], bx	;~06F00
	mov	si, offset S_STUBSEG	;~06F04
	mov	ah, 80h	;~06F07
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;~06F09
	call	LOOKUP_COUNTED_NAME	;~06F0D
	mov	word ptr ds:[STUBSEG_NAME], bx	;~06F10
	mov	si, offset S_DGROUP	;~06F14
	mov	ah, 80h	;~06F17
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;~06F19
	call	LOOKUP_COUNTED_NAME	;~06F1D
	mov	word ptr ds:[DGROUP_NAME], bx	;~06F20
	mov	si, offset S_BEGDATA	;~06F24
	mov	ah, 80h	;~06F27
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;~06F29
	call	LOOKUP_COUNTED_NAME	;~06F2D
	mov	word ptr ds:[BEGDATA_NAME], bx	;~06F30
	mov	si, offset S_ENDCODE	;~06F34
	mov	ah, 80h	;~06F37
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;~06F39
	call	LOOKUP_COUNTED_NAME	;~06F3D
	mov	word ptr ds:[ENDCODE_NAME], bx	;~06F40
	mov	si, offset S_BSS	;~06F44
	mov	ah, 80h	;~06F47
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;~06F49
	call	LOOKUP_COUNTED_NAME	;~06F4D
	mov	word ptr ds:[BSS_NAME], bx	;~06F50
	mov	si, offset S_ENDBSS	;~06F54
	mov	ah, 80h	;~06F57
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;~06F59
	call	LOOKUP_COUNTED_NAME	;~06F5D
	mov	word ptr ds:[ENDBSS_NAME], bx	;~06F60
	mov	si, offset S_COMDEF	;~06F64
	mov	ah, 80h	;~06F67
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;~06F69
	call	LOOKUP_COUNTED_NAME	;~06F6D
	mov	word ptr ds:[COMDEF_NAME], bx	;~06F70
	mov	si, offset S_STACK	;~06F74
	mov	ah, 80h	;~06F77
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;~06F79
	call	LOOKUP_COUNTED_NAME	;~06F7D
	mov	word ptr ds:[STACK_NAME], bx	;~06F80
	mov	si, offset S_GHOST	;~06F84
	mov	ah, 80h	;~06F87
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;~06F89
	call	LOOKUP_COUNTED_NAME	;~06F8D
	mov	word ptr ds:[GHOST_NAME], bx	;~06F90
	mov	si, offset S_DEBSYM	;~06F94
	mov	ah, 80h	;~06F97
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;~06F99
	call	LOOKUP_COUNTED_NAME	;~06F9D
	mov	word ptr ds:[DEBSYM_NAME], bx	;~06FA0
	mov	si, offset S_DEBTYP	;~06FA4
	mov	ah, 80h	;~06FA7
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;~06FA9
	call	LOOKUP_COUNTED_NAME	;~06FAD
	mov	word ptr ds:[DEBTYP_NAME], bx	;~06FB0
	mov	si, offset S_OVERLAY_CLASS	;~06FB4
	mov	ah, 80h	;~06FB7
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;~06FB9
	call	LOOKUP_COUNTED_NAME	;~06FBD
	mov	word ptr ds:[OVERLAY_CLASS_NAME], bx	;~06FC0
	mov	word ptr es:[bx+NM_TEXT], 4F3Ah	;~06FC4
	mov	word ptr es:[bx+NM_TEXT+2], 5956h	;~06FCA
	mov	si, offset S_OVYDATA	;~06FD0
	mov	ah, 80h	;~06FD3
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;~06FD5
	call	LOOKUP_COUNTED_NAME	;~06FD9
	mov	word ptr ds:[OVYDATA_NAME], bx	;~06FDC
else
PREDEFINE_NAMES:	mov	di, offset PREDEFINED_NAMES	;@08333
endif
ifdef	IDE4
	mov	cx, 1Bh	;+7243
else
ifndef	TC101
	mov	cx, 1Ch	;@08336
endif
endif
ifndef	TC101
	NAMES_TO_ES	;@08339
@@1:	mov	si, word ptr es:[di]	;@0833B
	mov	word ptr ds:[HASH_NAME_SEGMENT], es	;@0833E
	push	cx	;@08342
	push	di	;@08343
	mov	ah, byte ptr es:[di+PN_FLAGS]	;@08344
	call	LOOKUP_COUNTED_NAME	;@08348
	pop	di	;@0834B
	pop	cx	;@0834C
	NAMES_TO_ES	;@0834D
	mov	si, word ptr es:[di+PN_VARIABLE]	;@0834F
	mov	word ptr [si], bx	;@08353
	dec	cx	;@08355
	je	@@2	;@08356
	add	di, 5	;@08358
	jmp	@@1	;@0835B
@@2:	mov	bx, word ptr ds:[OVERLAY_CLASS_NAME]	;@0835D
	push	bx	;@08361
	and	bx, 3	;@08362
	shl	bx, 1	;@08365
	shl	bx, 1	;@08367
	shl	bx, 1	;@08369
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@0836B
	pop	bx	;@0836F
	mov	word ptr es:[bx+NM_TEXT], 4F3Ah	;@08370
	mov	word ptr es:[bx+NM_TEXT+2], 5956h	;@08376
endif
	ret	;@0837C
; DEFINE_EDATA_END: under DOSSEG order with DGROUP defined, give `_edata` and `_end`, when they are
; referenced but undefined (SYF_EXTERNAL), offset 0 in EDATA_SEGMENT and END_SEGMENT, clearing
; SYF_EXTERNAL.
ifdef	IDE
; CHECK_IMAGE_SIZE: (at the place of DEFINE_EDATA_END) an image above LP_IMAGE_LIMIT is message 3, "Out of memory".
DEFINE_EDATA_END:	push	ax	;+7291
	push	cx	;+7292
	push	dx	;+7293
	mov	dx, word ptr ds:[LP_IMAGE_LIMIT+2]	;+7294
	mov	ax, word ptr ds:[LP_IMAGE_LIMIT]	;+7298
	mov	cx, dx	;+729B
	or	cx, ax	;+729D
	je	@@1	;+729F
	cmp	word ptr ds:[IMAGE_SIZE+2], dx	;+72A1
	ja	@@2	;+72A5
	jb	@@1	;+72A7
	cmp	word ptr ds:[IMAGE_SIZE], ax	;+72A9
	ja	@@2	;+72AD
@@1:	pop	dx	;+72AF
	pop	cx	;+72B0
	pop	ax	;+72B1
	ret	;+72B2
@@2:	mov	ax, M_OUT_OF_MEMORY	;+72B3
ifdef	IDE3
	xor	cx, cx
	jmp	FATAL_INLINE
else
	push	ax	;+72B6
	xor	cx, cx	;+72B7
	push	cx	;+72B9
	call	FATAL	;+72BA
endif
PERFORM_LINK:	mov	word ptr ds:[TABLES_SEGMENT_WORD], ds	;+72BD
	mov	word ptr ds:[CODE_SEGMENT_WORD], cs	;+72C1
ifdef	BCX
	mov	word ptr ds:[BUILTIN_NAMES_SLOT], NAMES_SEGMENT
endif
else
DEFINE_EDATA_END:	push	bp	;@0837D
	mov	bp, sp	;@0837E
	cmp	byte ptr ds:[DOSSEG_ORDER], 1	;@08380
	jne	@@2	;@08385
	cmp	word ptr ds:[DGROUP_ENTRY], -1	;@08387
	je	@@2	;@0838C
	mov	si, offset S_EDATA	;@0838E
	mov	ah, 0	;@08391
ifdef	TLINKX
	mov	bx, NAMES_SEGMENT	;=081CB
	mov	word ptr ds:[HASH_NAME_SEGMENT], bx	;=081CE
else
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;@08393
endif
	call	LOOK_UP_SYMBOL	;@08397
	jb	@@1	;@0839A
	push	bx	;@0839C
	and	bx, 3	;@0839D
	shl	bx, 1	;@083A0
	shl	bx, 1	;@083A2
	shl	bx, 1	;@083A4
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@083A6
	pop	bx	;@083AA
	test	byte ptr es:[bx+SY_FLAGS], SYF_EXTERNAL	;@083AB
	je	@@1	;@083B0
	mov	si, word ptr ds:[EDATA_SEGMENT]	;@083B2
	cmp	si, -1	;@083B6
	je	@@1	;@083B9
	call	@@3	;@083BB
@@1:	mov	si, offset S_END	;@083BE
	mov	ah, 0	;@083C1
ifdef	TLINKX
	mov	bx, NAMES_SEGMENT	;=081FE
	mov	word ptr ds:[HASH_NAME_SEGMENT], bx	;=08201
else
	mov	word ptr ds:[HASH_NAME_SEGMENT], cs	;@083C3
endif
	call	LOOK_UP_SYMBOL	;@083C7
	jb	@@2	;@083CA
	push	bx	;@083CC
	and	bx, 3	;@083CD
	shl	bx, 1	;@083D0
	shl	bx, 1	;@083D2
	shl	bx, 1	;@083D4
	mov	es, word ptr [bx+SYMBOL_POOL_SEGS]	;@083D6
	pop	bx	;@083DA
	test	byte ptr es:[bx+SY_FLAGS], SYF_EXTERNAL	;@083DB
	je	@@2	;@083E0
	mov	si, word ptr ds:[END_SEGMENT]	;@083E2
	cmp	si, -1	;@083E6
	je	@@2	;@083E9
	call	@@3	;@083EB
@@2:	mov	sp, bp	;@083EE
	pop	bp	;@083F0
	ret	;@083F1
@@3:	mov	word ptr es:[bx], si	;@083F2
	mov	word ptr es:[bx+SY_OFFSET], 0	;@083F5
	mov	word ptr es:[bx+SY_OFFSET+2], 0	;@083FB
	mov	al, 0EFh	;@08401
	and	byte ptr es:[bx+SY_FLAGS], al	;@08403
	ret	;@08407
; PERFORM_LINK: the link itself: pass 1 over the objects and libraries, the layout, pass 2,
; the map and the output file.
PERFORM_LINK:	mov	word ptr ds:[DS_SEGMENT_SLOT], ds	;@08408
	mov	word ptr ds:[LINKER_CODE_SEGMENT], cs	;@0840C
ifdef	TLINKX
	mov	word ptr ds:[BUILTIN_NAMES_SLOT], NAMES_SEGMENT	;=0824E
endif
	mov	al, byte ptr ds:[OVERLAYS_ENABLED]	;@08410
	or	al, byte ptr ds:[DEBUG_INFO_WANTED]	;@08413
ifndef	TC101
	or	al, byte ptr ds:[NEW_EXE_OUTPUT]	;@08417
endif
	or	byte ptr ds:[NO_EXT_DICTIONARY], al	;@0841B
	mov	word ptr ds:[COM_ENTRY_OFFSET], 0	;@0841F
endif
	mov	byte ptr ds:[LINK_ERROR_FLAGS], 0	;@08425
	cmp	word ptr ds:[OVERLAY_INT_INSTRUCTION], -1	;@0842A
	jne	@@1	;@0842F
	mov	word ptr ds:[OVERLAY_INT_INSTRUCTION], 3FCDh	;@08431
@@1:	push	ds	;@08437
	pop	es	;@08438
	xor	ax, ax	;@08439
	mov	di, EXE_HEADER	;@0843B
	mov	cx, 1Fh	;@0843E
	rep stosw	;@08441
	mov	word ptr ds:[EXE_INITIAL_CS], 0FFFFh	;@08443
	mov	di, NE_HEADER	;@08449
	mov	cx, 40h	;@0844C
	shr	cx, 1	;@0844F
	rep stosw	;@08451
	call	TEST_DEBUG_ENTRIES	;@08453
	mov	word ptr ds:[MODULE_TYPE_BASE], 0	;@08456
	mov	ax, 10h	;@0845C
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], ah	;@0845F
	je	@@2	;@08463
	push	ds	;@08465
	pop	es	;@08466
	mov	di, DEBUG_NAMES_POOL_SIZE-4	;@08467
ifdef	TC101
	mov	cx, 20h	;~070CA
else
	mov	cx, 28h	;@0846A
endif
	xor	ax, ax	;@0846D
	rep stosw	;@0846F
	mov	word ptr ds:[MAX_MODULE_SCOPES], ax	;@08471
	mov	word ptr ds:[MAX_MODULE_CORRELATIONS], ax	;@08474
	mov	word ptr ds:[MAX_MODULE_LOCALS], ax	;@08477
	mov	word ptr ds:[DEBUG_TYPES_TOTAL], ax	;@0847A
ifndef	TC101
	mov	di, COVERAGE_BUFFER_PTR	;@0847D
	mov	cx, 1Ah	;@08480
	rep stosb	;@08483
	mov	word ptr ds:[COVERAGE_OFFSET_INDEX], 1	;@08485
endif
	mov	ax, 14h	;@0848B
@@2:	mov	word ptr ds:[SYMBOL_ENTRY_SIZE], ax	;@0848E
	sub	ax, ax	;@08491
	mov	word ptr ds:[DATA_RECORD_OFFSET+2], ax	;@08493
	mov	word ptr ds:[DATA_RECORD_32BIT], ax	;@08496
	mov	word ptr ds:[RECORD_IS_32BIT], ax	;@08499
	mov	word ptr ds:[FIXUP_TARGET_HIGH], ax	;@0849C
	call	INIT_ALL_POOLS	;@0849F
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@084A2
	jne	@@3	;@084A7
	mov	di, IMPORT_TABLE_END-2	;@084A9
	call	SET_UP_POOL	;@084AC
	mov	di, IMPORT_REF_POOL_SEGS-4	;@084AF
	call	INIT_FOUR_POOLS	;@084B2
endif
@@3:	mov	byte ptr ds:[PASS_TWO_FLAG], 0	;@084B5
	mov	byte ptr ds:[MODULE_NESTING], 0	;@084BA
	mov	byte ptr ds:[OVERLAYS_PRESENT], 0	;@084BF
	call	OPEN_MAP_FILE	;@084C4
ifndef	TC101
	call	CHECK_ALIGN	;@084C7
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@084CA
	je	@@4	;@084CF
	mov	word ptr ds:[RELOC_ENTRY_SIZE], 8	;@084D1
	mov	word ptr ds:[RELOC_ENTRY_BUFFER], NE_RELOC_TYPE	;@084D7
	call	FETCH_STUB_EXE	;@084DD
	jmp	short @@5	;@084E0
endif
@@4:	mov	word ptr ds:[RELOC_ENTRY_SIZE], 2	;@084E2
	mov	word ptr ds:[RELOC_ENTRY_BUFFER], OVERLAY_ENTRY_LOCATION	;@084E8
ifdef	TC101
	mov	word ptr ds:[NE_ALIGNMENT_SHIFT], 4	;~07112
	mov	word ptr ds:[SEGMENT_ALIGN_MASK], 0Fh	;~07118
	mov	byte ptr ds:[PACK_CODE_SEGMENTS], 0	;~0711E
endif
@@5:	mov	word ptr ds:[MODULE_COMENT_FLAGS], 0	;@084EE
	call	PREDEFINE_NAMES	;@084F4
	mov	word ptr ds:[SKIPPED_RECORD_COUNT], 0	;@084F7
	mov	word ptr ds:[PASS_RECORD_TABLE], offset PASS1_RECORDS	;@084FD
	mov	byte ptr ds:[LINK_PHASE], 0	;@08503
	call	STOP_OVERLAYS	;@08508
	mov	ax, word ptr ds:[FILE_TABLE]	;@0850B
	mov	word ptr ds:[CURRENT_LIBRARY_ENTRY], ax	;@0850E
	mov	si, word ptr ds:[OBJ_FILE_LIST]	;@08511
	call	PROCESS_FILE_LIST	;@08515
	mov	byte ptr ds:[LINK_PHASE], 1	;@08518
	mov	si, word ptr ds:[LIBRARY_LIST]	;@0851D
	call	STOP_OVERLAYS	;@08521
	call	PROCESS_FILE_LIST	;@08524
	mov	word ptr ds:[CURRENT_LIBRARY_ENTRY], 0	;@08527
ifndef	IDE
	call	RELEASE_BUFFER	;@0852D
endif
ifdef	IDE4
	mov	byte ptr ds:[NO_EXT_DICTIONARY], 2	;+73CD
endif
ifndef	IDE
	mov	byte ptr ds:[NO_EXT_DICTIONARY], 1	;@08530
endif
ifndef	IDE4
	mov	byte ptr ds:[LINK_PHASE], 2	;@08535
ifdef	TC101
	call	DEFINE_EXEINFO_SYMBOLS	;~0716F
	mov	di, 18h	;~07172
	push	di	;~07175
	mov	di, MODULE_POOLS	;~07176
else
	call	@@30	;@0853A
endif
endif
ifdef	TC101
	call	ALLOC_FROM_POOL	;~07179
else
	call	DEFINE_EXEINFO_SYMBOLS	;@0853D
	push	bx	;@08540
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]	;@08541
	TOUCHSEG	<bx+4>
	les	di, dword ptr [bx+PL_FREE]	;@08545
	add	di, 18h	;@08548
	cmp	di, word ptr [bx]	;@0854B
	jbe	@@6	;@0854D
	call	POOL_ALLOC_CHAIN	;@0854F
	pop	bx	;@08552
endif
	jae	@@7	;@08553
	call	FAIL_POOL_FULL	;@08555
ifndef	TC101
@@6:	xchg	word ptr [bx+PL_FREE], di	;@08558
	RELOADSEG	es, <bx+4>	;+73F0
	pop	bx	;@0855B
endif
@@7:	stosw	;@0855C
	mov	ax, word ptr ds:[SEGDEF_TABLE_END]	;@0855D
	stosw	;@08560
	mov	ax, word ptr ds:[EXTERN_TABLE_END]	;@08561
	stosw	;@08564
	mov	ax, word ptr ds:[MODULE_GROUPS_END]	;@08565
	stosw	;@08568
	mov	ax, word ptr ds:[DEBUG_SCOPE_TABLE_END]	;@08569
	stosw	;@0856C
	mov	ax, 3	;@0856D
	stosw	;@08570
	mov	al, 0	;@08571
	stosw	;@08573
	stosw	;@08574
	stosb	;@08575
ifdef	TC101
	call	PROCESS_MODULES	;~0719B
else
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@08576
	je	@@8	;@0857B
	call	PROCESS_DEF_IMPORTS	;@0857D
	call	RESOLVE_EXPORT_SYMBOLS	;@08580
@@8:	call	PROCESS_MODULES	;@08583
	mov	ax, word ptr ds:[EXE_RELOC_COUNT]	;@08586
	mov	word ptr ds:[PASS1_RELOCATION_COUNT], ax	;@08589
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@0858C
	jne	@@10	;@08591
	call	COLLECT_MODULE_TABLE	;@08593
	and	ax, ax	;@08596
	je	@@9	;@08598
	inc	ax	;@0859A
@@9:	mov	word ptr ds:[NE_IMPORTED_NAMES_SIZE], ax	;@0859B
endif
@@10:	cmp	byte ptr ds:[OVERLAYS_PRESENT], 1	;@0859E
	jne	@@11	;@085A3
	call	CHECK_OVR_PREPARE	;@085A5
@@11:	call	LINK_COMBINED_SEGMENTS	;@085A8
	LOADTAB	es, <SORT_LIST_SEG>	;@085AB
	mov	cx, word ptr ds:[SORT_LIST_END]	;@085AF
	mov	bp, offset COMPARE_SEGMENT_ORDER	;@085B3
	call	SORT	;@085B6
	call	CHECK_SEGMENT_SIZE	;@085B9
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@085BC
	jne	@@12	;@085C1
	call	APPLY_DEF_STACKSIZE	;@085C3
endif
@@12:	mov	word ptr ds:[NE_SEGMENT_COUNT], 0	;@085C6
	call	ASSIGN_FRAMES	;@085CC
	mov	bx, word ptr ds:[DGROUP_NAME]	;@085CF
	push	bx	;@085D3
	and	bx, 3	;@085D4
	shl	bx, 1	;@085D7
	shl	bx, 1	;@085D9
	shl	bx, 1	;@085DB
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@085DD
	pop	bx	;@085E1
	mov	ax, word ptr es:[bx]	;@085E2
	cmp	ax, 0FFFFh	;@085E5
	je	@@13	;@085E8
	mov	word ptr ds:[DGROUP_ENTRY], ax	;@085EA
@@13:	call	PREPARE_OVERLAY_TABLES	;@085ED
ifdef	TC101
	call	LAYOUT_FRAMES	;~071E6
else
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 1	;@085F0
	jne	@@14	;@085F5
	call	NE_COUNT_IMPORT_RELOCS	;@085F7
@@14:	call	LAYOUT_FRAMES	;@085FA
endif
	call	DEFINE_EDATA_END	;@085FD
	call	ADD_FRAME_BASES	;@08600
	call	RELOCATE_PUBLICS	;@08603
	call	CHECK_OVERLAY_MANAGER	;@08606
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@08609
	jne	@@15	;@0860E
endif
	call	SPLIT_FRAME_BASES	;@08610
@@15:	cmp	byte ptr ds:[MAP_FILE_WANTED], 1	;@08613
	jne	@@17	;@08618
	xor	ax, ax	;@0861A
	call	MAP_SEGMENTS	;@0861C
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@0861F
	call	END_LINE	;@08623
	mov	word ptr ds:[OUTPUT_POINTER], di	;@08626
	cmp	byte ptr ds:[MAP_DETAILED_SEGMENTS], 1	;@0862A
	jne	@@16	;@0862F
	mov	ax, 1	;@08631
	call	MAP_SEGMENTS	;@08634
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@08637
	call	END_LINE	;@0863B
	mov	word ptr ds:[OUTPUT_POINTER], di	;@0863E
@@16:	cmp	byte ptr ds:[MAP_PUBLICS_WANTED], 1	;@08642
	jne	@@17	;@08647
	call	MAP_PUBLICS	;@08649
	mov	di, word ptr ds:[OUTPUT_POINTER]	;@0864C
	mov	word ptr ds:[OUTPUT_POINTER], di	;@08650
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@08654
	jne	@@18	;@08659
@@17:	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@0865B
	je	@@19	;@08660
	call	BUILD_PUBLIC_LIST	;@08662
@@18:	mov	bp, offset COMPARE_PUBLIC_ADDRESSES	;@08665
	mov	cx, word ptr ds:[SORT_LIST_END]	;@08668
	LOADTAB	es, <SORT_LIST_SEG>	;@0866C
	call	SORT	;@08670
	jmp	short @@20	;@08673
@@19:	mov	word ptr ds:[SORT_LIST_END], 0	;@08675
@@20:	mov	word ptr ds:[LNAMES_TABLE_END], 0	;@0867B
	cmp	byte ptr ds:[LINK_ERROR_FLAGS], 0	;@08681
	je	@@21	;@08686
ifdef	TC101
	call	FATAL_INLINE	;~0726D
	db	1, 0	;~07270
else
	call	END_FAILED	;@08688
endif
@@21:	mov	byte ptr ds:[FAR_CALL_CARRY_BYTES], 0	;@0868B
	call	@@29	;@08690
	mov	byte ptr ds:[PASS_TWO_FLAG], 1	;@08693
	call	SHRINK_ALL_POOLS	;@08698
ifndef	TC101
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@0869B
	je	@@22	;@086A0
	call	SET_ATTRIBUTES	;@086A2
	call	ASSIGN_ENTRY_ORDINALS	;@086A5
	call	BUILD_NE_HEADER	;@086A8
endif
@@22:	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@086AB
	je	@@23	;@086B0
	call	SUM_DEBUG_COUNTS	;@086B2
	call	BUILD_DEBUG_SEGMENTS	;@086B5
@@23:	mov	word ptr ds:[DATA_RECORD_OFFSET+2], 0	;@086B8
	xor	dx, dx	;@086BE
	cmp	byte ptr ds:[INIT_ALL_SEGMENTS], 1	;@086C0
	jne	@@24	;@086C5
	mov	dx, word ptr ds:[HEADER_PARAGRAPHS]	;@086C7
	mov	ax, 10h	;@086CB
	mul	dx	;@086CE
	add	ax, word ptr ds:[IMAGE_SIZE]	;@086D0
	adc	dx, word ptr ds:[IMAGE_SIZE+2]	;@086D4
	mov	cx, 0	;@086D8
	call	STORE_IMAGE	;@086DB
@@24:	mov	word ptr ds:[PASS_RECORD_TABLE], offset PASS2_RECORDS	;@086DE
	mov	word ptr ds:[CURRENT_MODULE], 0	;@086E4
	mov	byte ptr ds:[DATA_RECORD_KIND], 0FFh	;@086EA
	mov	byte ptr ds:[MODULE_NESTING], 0	;@086EF
	call	STOP_OVERLAYS	;@086F4
	mov	al, byte ptr ds:[FULL_DEBUG_OPTION]	;@086F7
	mov	byte ptr ds:[KEEP_DEBUG_RECORDS], al	;@086FA
	mov	byte ptr ds:[LINK_PHASE], 3	;@086FD
	mov	ax, word ptr ds:[FILE_TABLE]	;@08702
	mov	word ptr ds:[CURRENT_LIBRARY_ENTRY], ax	;@08705
	mov	si, word ptr ds:[OBJ_FILE_LIST]	;@08708
	call	PROCESS_FILE_LIST	;@0870C
	mov	byte ptr ds:[LINK_PHASE], 4	;@0870F
	call	STOP_OVERLAYS	;@08714
	mov	si, word ptr ds:[LIBRARY_LIST]	;@08717
	call	PROCESS_FILE_LIST	;@0871B
	call	WRITE_OVERLAY_TABLES	;@0871E
	call	WRITE_OVERLAY_TRAP	;@08721
	call	WRITE_OVERLAY_STUBS	;@08724
	cmp	byte ptr ds:[DEBUG_INFO_WANTED], 0	;@08727
	je	@@25	;@0872C
	call	WRITE_DEBUG_TABLES	;@0872E
@@25:
ifdef	IDE4
	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;+75E3
endif
ifndef	IDE
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 1	;@08731
endif
ifndef	IDE
ifdef	TC101
	jne	@@27	;~0730D
else
	jne	@@26	;@08736
endif
	cmp	word ptr ds:[EXE_INITIAL_IP], 100h	;@08738
	je	@@28	;@0873E
	call	IS_COM_OUTPUT	;@08740
	jne	@@28	;@08743
ifndef	TC101
	jmp	COM_BAD_ENTRY	;@08745
@@26:	cmp	byte ptr ds:[NEW_EXE_OUTPUT], 0	;@08748
endif
endif
ifdef	TL3
	jmp	COM_BAD_ENTRY	;~0731C
endif
ifndef	TC101
	je	@@27	;@0874D
	call	WRITE_NE_TABLES	;@0874F
	jmp	short @@28	;@08752
endif
@@27:	call	WRITE_EXE_HEADER	;@08754
@@28:	mov	di, word ptr ds:[OUTPUT_POINTER]	;@08757
	call	END_LINE	;@0875B
	call	WRITE_OUT_OUTPUT	;@0875E
	call	FLUSH_OUTPUT_PAGES	;@08761
	sub	ax, ax	;@08764
	ret	;@08766
@@29:	push	ds	;@08767
	mov	dx, word ptr ds:[OUTPUT_NAME_LIST]	;@08768
ifndef	IDE
	lds	bx, dword ptr ds:[DATA_SEGMENT_PTR]	;@0876C
	mov	ds, word ptr [bx]	;@08770
endif
	add	dx, 2	;@08772
ifndef	IDE
	mov	ax, 3C00h	;@08775
	xor	cx, cx	;@08778
endif
ifdef	IDE
	call	MAKE_FILE	;+760A
else
	call	OPEN_INPUT	;@0877A
endif
	pop	ds	;@0877D
	mov	word ptr ds:[OUTPUT_FILE_HANDLE], ax	;@0877E
	ret	;@08781
ifndef	IDE
ifndef	TC101
@@30:	cmp	byte ptr ds:[DOSSEG_ORDER], 1	;@08782
	jne	@@31	;@08787
	mov	bx, word ptr ds:[DOSSEG_PADDED_SEGMENT]	;@08789
	cmp	bx, -1	;@0878D
	je	@@31	;@08790
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]	;@08792
	mov	al, byte ptr es:[bx+SD_ACBP]	;@08796
	mov	cx, word ptr es:[bx]	;@0879A
	push	ax	;@0879D
	call	ALLOCATE_SEGMENT	;@0879E
	pop	ax	;@087A1
	mov	byte ptr es:[di+SD_ACBP], al	;@087A2
	mov	word ptr es:[di], cx	;@087A6
	mov	word ptr es:[di+SD_LENGTH], 10h	;@087A9
	mov	bx, word ptr ds:[TEXT_NAME]	;@087AF
	mov	word ptr es:[di], bx	;@087B3
	mov	bx, word ptr ds:[CODE_NAME]	;@087B6
	mov	word ptr es:[di+SD_CLASS], bx	;@087BA
	mov	word ptr ds:[DOSSEG_TEXT_SEGMENT], di	;@087BE
@@31:	ret	;@087C2
endif
endif
CODE_END
	end
