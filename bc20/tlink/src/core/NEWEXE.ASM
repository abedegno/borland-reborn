; /* target: ovr323 */ /* place: CODE0 ovr323:8AF5 */ /* bcx place: CODE0 ovr323:8968 */ /* opts: /ml /m2 /dIDE */ (for BC.EXE: bc20/bc/tools/ideasm.py, for BCX.OVY: bc20/bcx/tools/ovycheck.py)
; NEWEXE.ASM: a new executable (Windows, OS/2): its relocations, module references, stub program, header and segment table.
	include	LINKER.INC

CODE_BEGIN
; COMENT_A0 frame: push bp / mov bp,sp / sub sp,8; locals used only by the EXPDEF branch (@@7).
COE_EXP_FLAGS	equ	-2	; EXPDEF flag byte (as a word, @09B0A); bit 80h = an ordinal follows (@09B3D); stored |80h at export +8 (@09B75-@09B7A)
COE_EXPORT_NAME	equ	-4	; name entry of the exported name (@09B12); export +2 (@09B67-@09B6A)
COE_INTERNAL_NAME	equ	-6	; name entry of the internal name, or the exported one when none (@09B34); its symbol must exist (@09B46-@09B5E)
COE_ORDINAL	equ	-8	; the ordinal, 0 when none (@09B43); export +6 (@09B6E-@09B71)
; COMENT_A0: a COMENT of class A0h, Microsoft's OMF extensions: an IMPDEF (1) or
; EXPDEF (2) of a Windows link.
; bug (seen by running): an EXPDEF's ordinal is lost, and its name is always resident: its flags are kept as they are in
; the record, and read later as those of a .DEF file.
COMENT_A0:	push	bp	;@09A90
	mov	bp, sp	;@09A91
	sub	sp, 8	;@09A93
	xor	ax, ax	;@09A96
	lodsb	;@09A98
	cmp	ax, 2	;@09A99
	je	@@7	;@09A9C
	cmp	ax, 1	;@09A9E
	je	@@1	;@09AA1
	call	CORRUPT_OBJECT	;@09AA3
@@1:	xor	ax, ax	;@09AA6
	lodsb	;@09AA8
	push	ax	;@09AA9
	xor	bx, bx	;@09AAA
	cmp	byte ptr [si], 0	;@09AAC
	je	@@3	;@09AAF
	xor	ax, ax	;@09AB1
	cmp	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0	;@09AB3
	je	@@2	;@09AB8
	inc	ax	;@09ABA
@@2:	push	word ptr ds:[CASE_SENSITIVE]	;@09ABB
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@09ABF
	mov	ah, 0	;@09AC2
	call	GET_NAME_DS	;@09AC4
	pop	ax	;@09AC7
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@09AC8
@@3:	mov	word ptr ds:[IMPORT_SYMBOL], bx	;@09ACB
	mov	word ptr ds:[IMPORT_ENTRY_NAME], bx	;@09ACF
	mov	ah, 0C0h	;@09AD3
	call	GET_NAME_DS	;@09AD5
	mov	word ptr ds:[IMPORT_MODULE_NAME], bx	;@09AD8
	pop	ax	;@09ADC
	or	ax, ax	;@09ADD
	je	@@4	;@09ADF
	lodsw	;@09AE1
	jmp	short @@6	;@09AE2
@@4:	cmp	byte ptr [si], 0	;@09AE4
	je	@@5	;@09AE7
	mov	ah, 0	;@09AE9
	call	GET_NAME_DS	;@09AEB
	mov	word ptr ds:[IMPORT_ENTRY_NAME], bx	;@09AEE
@@5:	xor	ax, ax	;@09AF2
@@6:	mov	word ptr ds:[IMPORT_ORDINAL], ax	;@09AF4
	mov	word ptr ds:[IMPORT_REFERENCED], 0	;@09AF7
	call	NEW_IMPORT	;@09AFD
	mov	word ptr ds:[MODULE_IMPORT_ENTRY], di	;@09B00
	jmp	@@11	;@09B04
@@7:	xor	ax, ax	;@09B07
	lodsb	;@09B09
	mov	word ptr [bp+COE_EXP_FLAGS], ax	;@09B0A
	mov	ah, 0	;@09B0D
	call	GET_NAME_DS	;@09B0F
	mov	word ptr [bp+COE_EXPORT_NAME], bx	;@09B12
	cmp	byte ptr [si], 0	;@09B15
	je	@@9	;@09B18
	xor	ax, ax	;@09B1A
	cmp	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0	;@09B1C
	je	@@8	;@09B21
	inc	ax	;@09B23
@@8:	push	word ptr ds:[CASE_SENSITIVE]	;@09B24
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@09B28
	mov	ah, 0	;@09B2B
	call	GET_NAME_DS	;@09B2D
	pop	ax	;@09B30
	mov	byte ptr ds:[CASE_SENSITIVE], al	;@09B31
@@9:	mov	word ptr [bp+COE_INTERNAL_NAME], bx	;@09B34
	mov	bx, 0	;@09B37
	mov	ax, word ptr [bp+COE_EXP_FLAGS]	;@09B3A
	test	al, 80h	;@09B3D
	je	@@10	;@09B3F
	mov	bx, word ptr [si]	;@09B41
@@10:	mov	word ptr [bp+COE_ORDINAL], bx	;@09B43
	mov	bx, word ptr [bp+COE_INTERNAL_NAME]	;@09B46
	push	bx	;@09B49
	and	bx, 3	;@09B4A
	shl	bx, 1	;@09B4D
	shl	bx, 1	;@09B4F
	shl	bx, 1	;@09B51
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@09B53
	pop	bx	;@09B57
	mov	bx, word ptr es:[bx]	;@09B58
	cmp	bx, -1	;@09B5B
	je	@@11	;@09B5E
	call	NEW_EXPORT	;@09B60
	mov	word ptr es:[di+EX_INTERNAL], bx	;@09B63
	mov	bx, word ptr [bp+COE_EXPORT_NAME]	;@09B67
	mov	word ptr es:[di+EX_NAME], bx	;@09B6A
	mov	bx, word ptr [bp+COE_ORDINAL]	;@09B6E
	mov	word ptr es:[di+EX_ORDINAL], bx	;@09B71
	mov	ax, word ptr [bp+COE_EXP_FLAGS]	;@09B75
	or	al, 80h	;@09B78
	mov	byte ptr es:[di+EX_FLAGS], al	;@09B7A
	inc	word ptr ds:[EXPORT_COUNT]	;@09B7E
	inc	word ptr ds:[UNNUMBERED_EXPORT_COUNT]	;@09B82
@@11:	mov	sp, bp	;@09B86
	pop	bp	;@09B88
	ret	;@09B89
; OSFIXUP_NAME_SLOTS: the variables that hold the name entries of FIARQQ, FISRQQ, FICRQQ, FIERQQ, FIDRQQ and FIWRQQ,
; in the order of the NE OS fixup numbers 1 to 6 (NE_FLOAT_OSFIXUP).
OSFIXUP_NAME_SLOTS	label	byte
	dw	FP_NAME_ENTRIES, FP_NAME_ENTRIES+2, FP_NAME_ENTRIES+4	;@09B8A
	dw	FP_NAME_ENTRIES+6, FP_NAME_ENTRIES+8, FP_NAME_ENTRIES+10
; NE_FLOAT_OSFIXUP: (NE output) an offset fixup whose target name (FP_FIXUP_NAME, set by
; FIND_FP_FIXUP_NAME) is one of the floating-point fixup names FIARQQ, FISRQQ, FICRQQ, FIERQQ,
; FIDRQQ, FIWRQQ (their name words at 460h-46Ah) gets an NE relocation record (WRITE_RELOCATION) at
; DI + DATA_RECORD_OFFSET: type 5 (offset), flags 7 (OS fixup, additive), target the OS fixup
; number 1..6. FJARQQ, FJSRQQ, FJCRQQ (flagged too) are not in its table and get none.
NE_FLOAT_OSFIXUP:	push	bx	;@09B96
	push	cx	;@09B97
	push	si	;@09B98
	push	di	;@09B99
	mov	si, offset OSFIXUP_NAME_SLOTS	;@09B9A
	mov	cx, 6	;@09B9D
@@1:	mov	bx, word ptr cs:[si]	;@09BA0
	mov	bx, word ptr [bx]	;@09BA3
	cmp	bx, word ptr ds:[FP_FIXUP_NAME]	;@09BA5
	je	@@2	;@09BA9
	add	si, 2	;@09BAB
	dec	cx	;@09BAE
	jne	@@1	;@09BAF
	jmp	short @@3	;@09BB1
@@2:	not	cx	;@09BB3
	and	cx, 7	;@09BB5
	mov	byte ptr ds:[NE_RELOC_TYPE], 5	;@09BB8
	mov	byte ptr ds:[NE_RELOC_FLAGS], 7	;@09BBD
	add	di, word ptr ds:[DATA_RECORD_OFFSET]	;@09BC2
	mov	word ptr ds:[NE_RELOC_LOCATION], di	;@09BC6
	mov	word ptr ds:[NE_RELOC_TARGET], cx	;@09BCA
	mov	word ptr ds:[NE_RELOC_OFFSET], 0	;@09BCE
	call	WRITE_RELOCATION	;@09BD4
@@3:	pop	di	;@09BD7
	pop	si	;@09BD8
	pop	cx	;@09BD9
	pop	bx	;@09BDA
	ret	;@09BDB
; NE_ADD_RELOCATION: (NE output) build the NE relocation record (6F1h) of the fixup at DI
; and write it (WRITE_RELOCATION): an import by ordinal (flag 1) or name (2), or an internal
; reference by segment number, or, for a movable segment outside PROTMODE, through the entry
; table (LOOK_UP_ENTRY_NUMBER; warning "Invalid entry ... real mode" when there is none).
NE_ADD_RELOCATION:	push	si	;@09BDC
	push	di	;@09BDD
	push	es	;@09BDE
	mov	al, dh	;@09BDF
	shr	al, 1	;@09BE1
	shr	al, 1	;@09BE3
	cmp	al, 1	;@09BE5
	jne	@@1	;@09BE7
	mov	al, 5	;@09BE9
@@1:	mov	byte ptr ds:[NE_RELOC_TYPE], al	;@09BEB
	cmp	bx, -3	;@09BEE
	jne	@@3	;@09BF1
	mov	byte ptr ds:[NE_RELOC_FLAGS], 1	;@09BF3
	LOADTAB	es, <IMPORT_TABLE_SEG>	;@09BF8
	mov	si, cx	;@09BFC
	mov	bx, word ptr es:[si+IMP_MODREF_INDEX]	;@09BFE
	mov	cx, word ptr es:[si+IMP_ORDINAL]	;@09C02
	and	cx, 7FFFh	;@09C06
	or	cx, cx	;@09C0A
	jne	@@2	;@09C0C
	mov	byte ptr ds:[NE_RELOC_FLAGS], 2	;@09C0E
	mov	cx, word ptr es:[si+IMP_NAME_OFFSET]	;@09C13
@@2:	jmp	short @@9	;@09C17
@@3:	LOADTAB	es, <GROUP_TABLE_SEG>	;@09C19
	cmp	byte ptr ds:[PROTMODE_FLAG], 1	;@09C1D
	je	@@5	;@09C22
	test	byte ptr es:[bx+GE_NE_FLAGS], 1	;@09C24
	je	@@5	;@09C29
	push	cx	;@09C2B
	add	cx, word ptr ds:[FIXUP_LOCATION]	;@09C2C
	test	byte ptr ds:[FIXUP_FLAGS], 20h	;@09C30
	jne	@@4	;@09C35
	add	cx, word ptr [di+RECORD_DATA_BUFFER]	;@09C37
	cmp	dh, 8	;@09C3B
	jne	@@4	;@09C3E
	xor	cx, cx	;@09C40
@@4:	call	LOOK_UP_ENTRY_NUMBER	;@09C42
	cmp	ax, 0FFFFh	;@09C45
	je	@@11	;@09C48
	add	sp, 2	;@09C4A
	mov	cx, ax	;@09C4D
	mov	bx, 0FFFFh	;@09C4F
	jmp	short @@6	;@09C52
@@5:	mov	bx, word ptr es:[bx+GE_NUMBER]	;@09C54
@@6:	xor	bh, bh	;@09C58
	mov	byte ptr ds:[NE_RELOC_FLAGS], 0	;@09C5A
	cmp	dh, 8	;@09C5F
	jne	@@7	;@09C62
	test	byte ptr ds:[FIXUP_FLAGS], 10h	;@09C64
	jne	@@7	;@09C69
	or	byte ptr ds:[NE_RELOC_FLAGS], 4	;@09C6B
	jmp	short @@8	;@09C70
@@7:	cmp	bl, 0FFh	;@09C72
	je	@@8	;@09C75
	add	cx, word ptr [di+RECORD_DATA_BUFFER]	;@09C77
@@8:	test	byte ptr ds:[NE_RELOC_FLAGS], 4	;@09C7B
	jne	@@10	;@09C80
@@9:	mov	word ptr [di+RECORD_DATA_BUFFER], 0FFFFh	;@09C82
@@10:	mov	word ptr ds:[NE_RELOC_TARGET], bx	;@09C88
	mov	word ptr ds:[NE_RELOC_OFFSET], cx	;@09C8C
	add	di, word ptr ds:[DATA_RECORD_OFFSET]	;@09C90
	mov	word ptr ds:[NE_RELOC_LOCATION], di	;@09C94
	call	WRITE_RELOCATION	;@09C98
	pop	es	;@09C9B
	pop	di	;@09C9C
	pop	si	;@09C9D
	ret	;@09C9E
@@11:	push	ax	;@09C9F
	push	bx	;@09CA0
	push	dx	;@09CA1
	push	si	;@09CA2
	push	di	;@09CA3
	push	cx	;@09CA4
	LOADTAB	es, <GROUP_TABLE_SEG>	;@09CA5
	mov	bx, word ptr es:[bx+GE_NUMBER]	;@09CA9
	push	bx	;@09CAD
	mov	cx, 4	;@09CAE
	push	cx	;@09CB1
	mov	ax, M_REAL_MODE_ENTRY	;@09CB2
	push	ax	;@09CB5
	call	WARNING	;@09CB6
	pop	di	;@09CB9
	pop	si	;@09CBA
	pop	dx	;@09CBB
	pop	bx	;@09CBC
	pop	ax	;@09CBD
	pop	cx	;@09CBE
	LOADTAB	es, <GROUP_TABLE_SEG>	;@09CBF
	jmp	@@5	;@09CC3
; FIND_OR_ADD_NAME_COUNT: find the 6-byte entry for name AX in the table at 7CEh, or add one;
; a new one gets IN_NAME_OFFSET (+4) = CX + 1; returns BX = the entry and AX = the bytes a
; new name takes (length + 1), or 0 when it was already there.
FIND_OR_ADD_NAME_COUNT:	push	es	;@09CC5
	push	si	;@09CC6
	xor	si, si	;@09CC7
	LOADTAB	es, <IMPORT_NAMES_SEG>	;@09CC9
@@1:	cmp	si, word ptr ds:[IMPORT_NAMES_END]	;@09CCD
	jae	@@2	;@09CD1
	cmp	ax, word ptr es:[si]	;@09CD3
	je	@@4	;@09CD6
	add	si, 6	;@09CD8
	jmp	@@1	;@09CDB
@@2:	mov	di, 6	;@09CDD
	push	di	;@09CE0
	mov	di, IMPORT_NAMES_END-2	;@09CE1
	call	ALLOC_FROM_POOL	;@09CE4
	jae	@@3	;@09CE7
	call	FAIL_POOL_FULL	;@09CE9
@@3:	mov	word ptr es:[di], ax	;@09CEC
	mov	word ptr es:[di+IN_NAME_OFFSET], cx	;@09CEF
	inc	word ptr es:[di+IN_NAME_OFFSET]	;@09CF3
	mov	bx, ax	;@09CF7
	push	bx	;@09CF9
	and	bx, 3	;@09CFA
	shl	bx, 1	;@09CFD
	shl	bx, 1	;@09CFF
	shl	bx, 1	;@09D01
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>	;@09D03
	pop	bx	;@09D07
	add	bx, 2	;@09D08
	mov	al, byte ptr es:[bx]	;@09D0B
	and	ax, 3Fh	;@09D0E
	inc	ax	;@09D11
	mov	bx, di	;@09D12
	jmp	short @@5	;@09D14
@@4:	mov	bx, si	;@09D16
	xor	ax, ax	;@09D18
@@5:	pop	si	;@09D1A
	pop	es	;@09D1B
	ret	;@09D1C
; COLLECT_MODULE_TABLE: (NE output) for each referenced import (IMP_REFERENCED FFFFh), add its
; module's name once to the imported names (pool 7CAh, FIND_OR_ADD_NAME_COUNT) with a
; module-reference word (pool 7C2h) holding the name's offset in the imported-names table,
; and for a by-name import (IMP_ORDINAL 0) its entry name too; sets IMP_MODREF_INDEX,
; IMP_MODULE_IMPNAME and IMP_NAME_OFFSET. Returns AX = the bytes the names take (the
; imported-names table less its first byte); PERFORM_LINK keeps AX+1, the size of the table, in NE_IMPORTED_NAMES_SIZE.
COLLECT_MODULE_TABLE:	push	bx	;@09D1D
	push	cx	;@09D1E
	push	dx	;@09D1F
	push	si	;@09D20
	push	di	;@09D21
	push	es	;@09D22
	mov	di, MODREF_TABLE_SIZE-2	;@09D23
	call	SET_UP_POOL	;@09D26
	mov	di, IMPORT_NAMES_END-2	;@09D29
	call	SET_UP_POOL	;@09D2C
	xor	si, si	;@09D2F
	xor	cx, cx	;@09D31
	jmp	short @@3	;@09D33
@@1:	LOADTAB	es, <IMPORT_TABLE_SEG>	;@09D35
	cmp	word ptr es:[si+IMP_REFERENCED], -1	;@09D39
	je	@@4	;@09D3E
@@2:	add	si, 0Ch	;@09D40
@@3:	cmp	si, word ptr ds:[IMPORT_TABLE_END]	;@09D43
	jb	@@1	;@09D47
	mov	ax, cx	;@09D49
	pop	es	;@09D4B
	pop	di	;@09D4C
	pop	si	;@09D4D
	pop	dx	;@09D4E
	pop	cx	;@09D4F
	pop	bx	;@09D50
	ret	;@09D51
@@4:	mov	ax, word ptr es:[si+IMP_MODULE]	;@09D52
	call	FIND_OR_ADD_NAME_COUNT	;@09D56
	or	ax, ax	;@09D59
	je	@@6	;@09D5B
	mov	dx, bx	;@09D5D
	mov	di, 2	;@09D5F
	push	di	;@09D62
	mov	di, MODREF_TABLE_SIZE-2	;@09D63
	call	ALLOC_FROM_POOL	;@09D66
	jae	@@5	;@09D69
	call	FAIL_POOL_FULL	;@09D6B
@@5:	mov	bx, di	;@09D6E
	mov	word ptr es:[bx], cx	;@09D70
	inc	word ptr es:[bx]	;@09D73
	shr	bx, 1	;@09D76
	inc	bx	;@09D78
	xchg	dx, bx	;@09D79
	LOADTAB	es, <IMPORT_NAMES_SEG>	;@09D7B
	mov	word ptr es:[bx+IN_MODREF], dx	;@09D7F
	LOADTAB	es, <IMPORT_TABLE_SEG>	;@09D83
	mov	word ptr es:[si+IMP_MODREF_INDEX], dx	;@09D87
	mov	word ptr es:[si+IMP_MODULE_IMPNAME], bx	;@09D8B
	add	cx, ax	;@09D8F
	jmp	short @@7	;@09D91
@@6:	LOADTAB	es, <IMPORT_NAMES_SEG>	;@09D93
	mov	ax, word ptr es:[bx+IN_MODREF]	;@09D97
	LOADTAB	es, <IMPORT_TABLE_SEG>	;@09D9B
	mov	word ptr es:[si+IMP_MODREF_INDEX], ax	;@09D9F
	mov	word ptr es:[si+IMP_MODULE_IMPNAME], bx	;@09DA3
@@7:	mov	ax, word ptr es:[si+IMP_ORDINAL]	;@09DA7
	or	ax, ax	;@09DAB
	JFAR	jne, je, @@2	;@09DAD
	mov	ax, word ptr es:[si]	;@09DAF
	call	FIND_OR_ADD_NAME_COUNT	;@09DB2
	add	cx, ax	;@09DB5
	LOADTAB	es, <IMPORT_NAMES_SEG>	;@09DB7
	mov	ax, word ptr es:[bx+IN_NAME_OFFSET]	;@09DBB
	LOADTAB	es, <IMPORT_TABLE_SEG>	;@09DBF
	mov	word ptr es:[si+IMP_NAME_OFFSET], ax	;@09DC3
	jmp	@@2	;@09DC7
PATH_PREFIX	label	byte
	db	'PATH='	;@09DCA
; FETCH_STUB_EXE frame: push bp / mov bp,sp / sub sp,88h; no arguments.
RS_HANDLE	equ	-2	; the stub file's handle (OPEN_INPUT, @09ED2), closed by @@14 (@09F4E)
RS_SIZE	equ	-4	; the stub file's size (seek to end, @09EE6); ALLOC_FROM_POOL size and read count (@09F0E), STUB_IMAGE_SIZE (@09F1B-@09F1E)
RS_PATH_SEG	equ	-6	; segment of the path of the stub file to open (@09EBB, @09EC4)
RS_PATH_OFF	equ	-8	; offset of that path (@09EBE, @09EC7)
RS_PATH_BUFFER	equ	-88h	; 80h-byte buffer: the stub file found along PATH= (SCAN_PATHS, @09EAD)
; FETCH_STUB_EXE: the DOS stub program of a new executable into its buffer (pool 7FAh): the file
; named by STUB (searched for, then along PATH=, when it has no path), or else the built-in
; DEFAULT_STUB (Windows or OS/2 message by OUTPUT_PLATFORM). Sets STUB_IMAGE_SIZE,
; STUB_FILE_SIZE and NE_HEADER_OFFSET (the size rounded to 16). Fatal when the file cannot
; be opened or is over 64K.
FETCH_STUB_EXE:	push	bp	;@09DCF
	mov	bp, sp	;@09DD0
	sub	sp, 88h	;@09DD2
	mov	di, STUB_FILE_SIZE-2	;@09DD6
	call	SET_UP_POOL	;@09DD9
	mov	bx, word ptr ds:[STUB_FILE_NAME]	;@09DDC
	cmp	bx, 0	;@09DE0
	jne	@@5	;@09DE3
	mov	cx, 40h	;@09DE5
	mov	ax, 44h	;@09DE8
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2	;@09DEB
	je	@@1	;@09DF0
	mov	ax, 37h	;@09DF2
@@1:	add	cx, ax	;@09DF5
	add	cx, 0Fh	;@09DF7
	and	cl, 0F0h	;@09DFA
	push	cx	;@09DFD
	mov	di, cx	;@09DFE
	push	di	;@09E00
	mov	di, STUB_FILE_SIZE-2	;@09E01
	call	ALLOC_FROM_POOL	;@09E04
	jae	@@2	;@09E07
	call	FAIL_POOL_FULL	;@09E09
@@2:	xor	ax, ax	;@09E0C
	rep stosb	;@09E0E
	pop	cx	;@09E10
	push	cx	;@09E11
	push	cs	;@09E12
	pop	ds	;@09E13
	mov	si, offset DEFAULT_STUB	;@09E14
	mov	cx, 1Ah	;@09E17
	xor	di, di	;@09E1A
	rep movsb	;@09E1C
	mov	di, 3Eh	;@09E1E
	add	di, 0Fh	;@09E21
	and	di, -10h	;@09E24
	mov	ds, word ptr TABLES_SEGMENT	;@09E27
	mov	si, offset DEFAULT_STUB+1Ah	;@09E2C
	mov	cx, 44h	;@09E2F
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2	;@09E32
	je	@@3	;@09E37
	mov	si, offset DEFAULT_STUB+5Eh	;@09E39
	mov	cx, 37h	;@09E3C
@@3:	push	cs	;@09E3F
	pop	ds	;@09E40
	rep movsb	;@09E41
	mov	ds, word ptr TABLES_SEGMENT	;@09E43
	pop	ax	;@09E48
	jmp	@@11	;@09E49
@@4:	mov	ax, MESSAGE_NAME_1	;@09E4C
	mov	dx, ds	;@09E4F
	jmp	short @@9	;@09E51
@@5:	LOADTAB	es, <DEF_NAME_POOL_SEG>	;@09E53
	mov	di, MESSAGE_NAME_1	;@09E57
	push	di	;@09E5A
	xor	cx, cx	;@09E5B
	mov	cl, byte ptr es:[bx]	;@09E5D
	push	cx	;@09E60
	push	ds	;@09E61
	push	di	;@09E62
	push	es	;@09E63
	push	bx	;@09E64
	call	PASCAL_TO_ASCIZ	;@09E65
	pop	cx	;@09E68
	jcxz	@@7	;@09E69
	mov	bx, MESSAGE_NAME_1	;@09E6B
@@6:	cmp	byte ptr [bx], 5Ch	;@09E6E
	je	@@4	;@09E71
	cmp	byte ptr [bx], 3Ah	;@09E73
	je	@@4	;@09E76
	inc	bx	;@09E78
	loop	@@6	;@09E79
	push	ds	;@09E7B
	mov	ax, MESSAGE_NAME_1	;@09E7C
	push	ax	;@09E7F
	call	LOCATE_FILE	;@09E80
	jb	@@8	;@09E83
@@7:	mov	dx, ds	;@09E85
	mov	ax, MESSAGE_NAME_1	;@09E87
	jmp	short @@9	;@09E8A
@@8:	mov	ax, 5	;@09E8C
	push	ax	;@09E8F
	push	cs	;@09E90
	mov	ax, offset PATH_PREFIX	;@09E91
	push	ax	;@09E94
ifdef	IDE
	mov	ax, DGROUP	;+8F59
else
ifdef	TLINKX
	mov	ax, 1A7h	;=09BA5
else
	mov	ax, DGROUP	;@09E95
endif
endif
	mov	es, ax	;@09E98
ifdef	IDE
	mov	ax, word ptr es:[14h]	;+8F5E
else
	mov	ax, word ptr es:[DGROUP_ENV_SEGMENT]	;@09E9A
endif
	push	ax	;@09E9E
	xor	ax, ax	;@09E9F
	push	ax	;@09EA1
	call	LOOK_UP_ENV_STRING	;@09EA2
	push	dx	;@09EA5
	push	ax	;@09EA6
	mov	di, MESSAGE_NAME_1	;@09EA7
	push	ds	;@09EAA
	push	di	;@09EAB
	push	ss	;@09EAC
	lea	ax, [bp+RS_PATH_BUFFER]	;@09EAD
	push	ax	;@09EB1
	mov	ax, 80h	;@09EB2
	push	ax	;@09EB5
	call	SCAN_PATHS	;@09EB6
	JFAR	jb, jae, @@12	;@09EB9
@@9:	mov	word ptr [bp+RS_PATH_SEG], dx	;@09EBB
	mov	word ptr [bp+RS_PATH_OFF], ax	;@09EBE
	mov	ax, 3D00h	;@09EC1
ifdef	IDE
	push	ax	;+8F8B
	push	ds	;+8F8C
	mov	di, MESSAGE_NAME_1	;+8F8D
	push	di	;+8F90
	mov	ax, word ptr [bp-6]	;+8F91
	push	ax	;+8F94
	mov	ax, word ptr [bp-8]	;+8F95
	push	ax	;+8F98
	OUTCALL	STRING_COPY	;+8F99
	push	ds	;+8FAF
	pop	es	;+8FB0
	mov	bx, TABLES_SEGMENT_WORD	;+8FB1
	mov	dx, MESSAGE_NAME_1	;+8FB4
	pop	ax	;+8FB7
else
	mov	ds, word ptr [bp+RS_PATH_SEG]	;@09EC4
	mov	dx, word ptr [bp+RS_PATH_OFF]	;@09EC7
endif
	call	OPEN_INPUT	;@09ECA
	mov	ds, word ptr TABLES_SEGMENT	;@09ECD
	mov	word ptr [bp+RS_HANDLE], ax	;@09ED2
	mov	bx, ax	;@09ED5
	xor	cx, cx	;@09ED7
	mov	dx, cx	;@09ED9
	mov	ax, 4202h	;@09EDB
ifdef	IDE
	push	bx	;+8FCC
	push	cx	;+8FCD
	push	dx	;+8FCE
	xor	ah, ah	;+8FCF
	push	ax	;+8FD1
	OUTCALL	IDE_LSEEK	;+8FD2
	cmp	dx, 0	;+8FE8
	je	@@15	;+8FEB
	jmp	near ptr @@13	;+8FED
else
	call	DOS_CALL	;@09EDE
	cmp	dx, 0	;@09EE1
	jne	@@13	;@09EE4
endif
@@15:	mov	word ptr [bp+RS_SIZE], ax	;@09EE6
	mov	di, ax	;@09EE9
	push	di	;@09EEB
	mov	di, STUB_FILE_SIZE-2	;@09EEC
	call	ALLOC_FROM_POOL	;@09EEF
	jae	@@10	;@09EF2
	call	FAIL_POOL_FULL	;@09EF4
@@10:	mov	bx, word ptr [bp+RS_HANDLE]	;@09EF7
	xor	cx, cx	;@09EFA
	mov	dx, cx	;@09EFC
	mov	ax, 4200h	;@09EFE
ifdef	IDE
	push	bx	;+900B
	push	cx	;+900C
	push	dx	;+900D
	xor	ah, ah	;+900E
	push	ax	;+9010
	OUTCALL	IDE_LSEEK	;+9011
else
	call	DOS_CALL	;@09F01
endif
	mov	bx, word ptr [bp+RS_HANDLE]	;@09F04
	push	ds	;@09F07
	LOADTAB	ds, <STUB_BUFFER_SEG>	;@09F08
	xor	dx, dx	;@09F0C
	mov	cx, word ptr [bp+RS_SIZE]	;@09F0E
ifdef	IDE
	push	bx	;+903A
	mov	ax, TABLES_SEGMENT	;+903B
	push	ax	;+903F
	mov	ax, STUB_BUFFER_SEG	;+9040
	push	ax	;+9043
	push	dx	;+9044
	push	cx	;+9045
	OUTCALL	IDE_READ	;+9046
else
	mov	ax, 3F00h	;@09F11
	call	DOS_CALL	;@09F14
endif
	pop	ds	;@09F17
	call	@@14	;@09F18
	mov	ax, word ptr [bp+RS_SIZE]	;@09F1B
@@11:	mov	word ptr ds:[STUB_IMAGE_SIZE], ax	;@09F1E
	mov	word ptr ds:[STUB_FILE_SIZE], ax	;@09F21
	add	ax, 0Fh	;@09F24
	and	ax, 0FFF0h	;@09F27
	mov	word ptr ds:[NE_HEADER_OFFSET], ax	;@09F2A
	mov	sp, bp	;@09F2D
	pop	bp	;@09F2F
	ret	;@09F30
@@12:	mov	ax, MESSAGE_NAME_1	;@09F31
	push	ds	;@09F34
	push	ax	;@09F35
	mov	ax, 4	;@09F36
	push	ax	;@09F39
	mov	ax, M_CANT_OPEN_FILE	;@09F3A
	push	ax	;@09F3D
	call	FATAL	;@09F3E
@@13:	call	@@14	;@09F41
	xor	ax, ax	;@09F44
	push	ax	;@09F46
	mov	ax, M_STUB_OVER_64K	;@09F47
	push	ax	;@09F4A
	call	FATAL	;@09F4B
@@14:	mov	bx, word ptr [bp+RS_HANDLE]	;@09F4E
ifdef	IDE
	push	bx	;+9096
	OUTCALL	IDE_CLOSE	;+9097
else
	call	CLOSE_FILE	;@09F51
endif
	ret	;@09F54
; WRITE_NE_STUB: (NE output) fix up the DOS stub's MZ header in its buffer (STUB_BUFFER_SEG): its
; relocation table at 40h (the entries, if any, moved there); NE_HEADER_OFFSET to 3Ch
; (MZ_NEW_HEADER, a doubleword); MZ_MIN_ALLOC 0 for a stub file named by STUB; then write the
; stub (STUB_IMAGE_SIZE bytes) at the start of the output image.
WRITE_NE_STUB:	push	ds	;@09F55
	push	word ptr ds:[NE_HEADER_OFFSET]	;@09F56
	push	word ptr ds:[STUB_FILE_NAME]	;@09F5A
	LOADTAB	ds, <STUB_BUFFER_SEG>	;@09F5E
	cmp	word ptr ds:[MZ_RELOC_COUNT], 0	;@09F62
	je	@@1	;@09F67
	cmp	word ptr ds:[MZ_RELOC_TABLE], 40h	;@09F69
	je	@@1	;@09F6E
	mov	cx, word ptr ds:[MZ_RELOC_COUNT]	;@09F70
	shl	cx, 1	;@09F74
	push	cx	;@09F76
	shl	cx, 1	;@09F77
	push	ds	;@09F79
	pop	es	;@09F7A
	mov	si, word ptr ds:[MZ_RELOC_TABLE]	;@09F7B
	add	si, cx	;@09F7F
	sub	si, 2	;@09F81
	mov	di, 40h	;@09F84
	add	di, cx	;@09F87
	sub	di, 2	;@09F89
	pop	cx	;@09F8C
	std	;@09F8D
	rep movsw	;@09F8E
	cld	;@09F90
@@1:	pop	bx	;@09F91
	pop	ax	;@09F92
	mov	word ptr ds:[MZ_NEW_HEADER], ax	;@09F93
	mov	word ptr ds:[MZ_NEW_HEADER+2], 0	;@09F96
	mov	word ptr ds:[MZ_RELOC_TABLE], 40h	;@09F9C
	or	bx, bx	;@09FA2
	je	@@2	;@09FA4
	mov	word ptr ds:[MZ_MIN_ALLOC], 0	;@09FA6
@@2:	pop	ds	;@09FAC
	mov	cx, word ptr ds:[STUB_IMAGE_SIZE]	;@09FAD
	sub	ax, ax	;@09FB1
	cwd	;@09FB3
	xor	si, si	;@09FB4
	mov	bx, STUB_BUFFER_SEG	;@09FB6
	call	IMAGE_WRITE_FAR	;@09FB9
	ret	;@09FBC
; BUILD_NE_HEADER: (NE output) fill in the new executable header (NE_HEADER, 40h bytes) and lay
; out its tables: signature, linker version 5.10, flags, heap and stack sizes, the automatic
; data segment (warning when there is none, error when it, the heap and the stack pass 64K),
; initial SS, the "no stack" warning, the module-reference count, the nonresident names
; (MAKE_NONRESIDENT_NAMES), resident names (CREATE_RESIDENT_TABLE) and entry table
; (BUILD_ENTRY_TABLE), the offset of each table (no resources), the target OS and
; HEADER_PARAGRAPHS. Fatal over 254 segments; an empty last segment is not counted.
BUILD_NE_HEADER:	mov	word ptr ds:[NE_HEADER], 454Eh	;@09FBD
	mov	byte ptr ds:[NE_LINKER_VERSION], 5	;@09FC3
	mov	byte ptr ds:[NE_LINKER_REVISION], 0Ah	;@09FC8
	mov	ax, word ptr ds:[NE_PROGRAM_FLAGS]	;@09FCD
	cmp	byte ptr ds:[PROTMODE_FLAG], 1	;@09FD0
	jne	@@1	;@09FD5
	or	ax, 8	;@09FD7
@@1:	mov	word ptr ds:[NE_FLAGS], ax	;@09FDA
	call	READ_HEAP_STACK	;@09FDD
	mov	word ptr ds:[NE_HEAP_SIZE], ax	;@09FE0
	cmp	byte ptr ds:[STACK_SEGMENT_FOUND], 1	;@09FE3
	je	@@2	;@09FE8
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@09FEA
	je	@@2	;@09FEF
	mov	word ptr ds:[NE_STACK_SIZE], bx	;@09FF1
@@2:	xor	ax, ax	;@09FF5
	test	word ptr ds:[NE_PROGRAM_FLAGS], 3	;@09FF7
	je	@@6	;@09FFD
	mov	bx, word ptr ds:[DGROUP_ENTRY]	;@09FFF
	cmp	bx, -1	;@0A003
	jne	@@4	;@0A006
	xor	cx, cx	;@0A008
	push	cx	;@0A00A
	mov	ax, M_NO_AUTO_DATA	;@0A00B
	push	ax	;@0A00E
	call	WARNING	;@0A00F
	jmp	short @@7	;@0A012
@@3:	xor	cx, cx	;@0A014
	push	cx	;@0A016
	mov	ax, M_AUTO_DATA_OVER_64K	;@0A017
	push	ax	;@0A01A
	call	ERROR	;@0A01B
	jmp	short @@5	;@0A01E
@@4:	LOADTAB	es, <GROUP_TABLE_SEG>	;@0A020
	mov	ax, word ptr es:[bx+GE_NUMBER]	;@0A024
	push	ax	;@0A028
	mov	ax, word ptr es:[bx+GE_SIZE]	;@0A029
	add	ax, word ptr ds:[NE_HEAP_SIZE]	;@0A02D
	jb	@@3	;@0A031
	add	ax, word ptr ds:[NE_STACK_SIZE]	;@0A033
	jae	@@5	;@0A037
	cmp	ax, 0	;@0A039
	jne	@@3	;@0A03C
@@5:	pop	ax	;@0A03E
@@6:	mov	word ptr ds:[NE_AUTODATA_SEGMENT], ax	;@0A03F
@@7:	cmp	word ptr ds:[INITIAL_SS], 0	;@0A042
	jne	@@8	;@0A047
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0A049
	je	@@8	;@0A04E
	mov	ax, word ptr ds:[NE_AUTODATA_SEGMENT]	;@0A050
	mov	word ptr ds:[INITIAL_SS], ax	;@0A053
@@8:	cmp	byte ptr ds:[STACK_SEGMENT_FOUND], 1	;@0A056
	je	@@9	;@0A05B
	cmp	word ptr ds:[NE_STACK_SIZE], 0	;@0A05D
	jne	@@9	;@0A062
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0A064
	je	@@9	;@0A069
	call	WARN_STACK_MISSING	;@0A06B
@@9:	mov	ax, word ptr ds:[MODREF_TABLE_SIZE]	;@0A06E
	shr	ax, 1	;@0A071
	mov	word ptr ds:[NE_MODREF_COUNT], ax	;@0A073
	call	MAKE_NONRESIDENT_NAMES	;@0A076
	mov	word ptr ds:[NE_NONRES_NAMES_SIZE], cx	;@0A079
	mov	ax, 40h	;@0A07D
	mov	word ptr ds:[NE_SEGMENT_TABLE_OFFSET], ax	;@0A080
	mov	cx, word ptr ds:[NE_SEGMENT_COUNT]	;@0A083
	cmp	cx, 0FEh	;@0A087
	jbe	@@10	;@0A08B
	jmp	@@13	;@0A08D
@@10:	mov	bx, word ptr ds:[GROUP_TABLE_END]	;@0A090
	or	bx, bx	;@0A094
	je	@@12	;@0A096
	sub	bx, 14h	;@0A098
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0A09B
	mov	dx, word ptr ds:[FIRST_OVERLAY_FRAME]	;@0A09F
	cmp	dx, -1	;@0A0A3
	je	@@11	;@0A0A6
	mov	bx, dx	;@0A0A8
	mov	cx, word ptr es:[bx+GE_NUMBER]	;@0A0AA
@@11:	push	ax	;@0A0AE
	mov	ax, word ptr es:[bx+GE_SIZE]	;@0A0AF
	or	ax, word ptr es:[bx+GE_SIZE_HI]	;@0A0B3
	pop	ax	;@0A0B7
	jne	@@12	;@0A0B8
	dec	cx	;@0A0BA
	mov	word ptr ds:[NE_SEGMENT_COUNT], cx	;@0A0BB
@@12:	shl	cx, 1	;@0A0BF
	shl	cx, 1	;@0A0C1
	shl	cx, 1	;@0A0C3
	add	ax, cx	;@0A0C5
	mov	word ptr ds:[NE_RESOURCE_TABLE_OFFSET], ax	;@0A0C7
	mov	word ptr ds:[NE_RESIDENT_NAMES_OFFSET], ax	;@0A0CA
	push	ax	;@0A0CD
	call	CREATE_RESIDENT_TABLE	;@0A0CE
	pop	ax	;@0A0D1
	add	ax, cx	;@0A0D2
	mov	word ptr ds:[NE_MODREF_TABLE_OFFSET], ax	;@0A0D4
	add	ax, word ptr ds:[MODREF_TABLE_SIZE]	;@0A0D7
	mov	word ptr ds:[NE_IMPORT_NAMES_OFFSET], ax	;@0A0DB
	add	ax, word ptr ds:[NE_IMPORTED_NAMES_SIZE]	;@0A0DE
	mov	word ptr ds:[NE_ENTRY_TABLE_OFFSET], ax	;@0A0E2
	push	ax	;@0A0E5
	call	BUILD_ENTRY_TABLE	;@0A0E6
	mov	word ptr ds:[NE_ENTRY_TABLE_LENGTH], ax	;@0A0E9
	pop	ax	;@0A0EC
	add	ax, word ptr ds:[NE_ENTRY_TABLE_LENGTH]	;@0A0ED
	push	ax	;@0A0F1
	push	cx	;@0A0F2
	add	ax, word ptr ds:[NE_HEADER_OFFSET]	;@0A0F3
	mov	word ptr ds:[NE_NONRES_NAMES_OFFSET], ax	;@0A0F7
	mov	word ptr ds:[NE_NONRES_NAMES_OFFSET+2], 0	;@0A0FA
	mov	word ptr ds:[NE_RESOURCE_SEG_COUNT], 0	;@0A100
	call	FIND_EXETYPE_OS	;@0A106
	mov	byte ptr ds:[NE_TARGET_OS], al	;@0A109
	mov	ax, word ptr ds:[NE_NONRES_NAMES_OFFSET]	;@0A10C
	add	ax, word ptr ds:[NE_NONRES_NAMES_SIZE]	;@0A10F
	add	ax, 0Fh	;@0A113
	and	ax, 0FFF0h	;@0A116
	mov	bx, word ptr ds:[SEGMENT_ALIGN_MASK]	;@0A119
	add	ax, bx	;@0A11D
	and	bx, ax	;@0A11F
	xor	ax, bx	;@0A121
	mov	cl, 4	;@0A123
	shr	ax, cl	;@0A125
	mov	word ptr ds:[HEADER_PARAGRAPHS], ax	;@0A127
	pop	cx	;@0A12A
	pop	ax	;@0A12B
	ret	;@0A12C
@@13:	xor	ax, ax	;@0A12D
	push	ax	;@0A12F
	mov	ax, M_NE_SEGMENT_LIMIT	;@0A130
	push	ax	;@0A133
	call	FATAL	;@0A134
; WRITE_NE_HEADER: (NE output) warn "No program starting address defined" when there is none (not
; for a DLL), write the stub (WRITE_NE_STUB), set the file size (FINISH_DEBUG_HEADER) and put it
; in the stub's MZ header (EXE_LAST_PAGE_BYTES, EXE_PAGE_COUNT at file offset 2), then write the
; NE header (NE_HEADER, 40h bytes) at NE_HEADER_OFFSET.
WRITE_NE_HEADER:	mov	ax, word ptr ds:[START_IP]	;@0A137
	or	ax, word ptr ds:[START_CS]	;@0A13A
	jne	@@1	;@0A13E
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3	;@0A140
	je	@@1	;@0A145
	xor	ax, ax	;@0A147
	push	ax	;@0A149
	mov	ax, M_NO_START_ADDRESS	;@0A14A
	push	ax	;@0A14D
	call	WARNING	;@0A14E
@@1:	call	WRITE_NE_STUB	;@0A151
	mov	ax, word ptr ds:[HEADER_PARAGRAPHS]	;@0A154
	call	FINISH_DEBUG_HEADER	;@0A157
	mov	ax, 2	;@0A15A
	cwd	;@0A15D
	mov	cx, 4	;@0A15E
	mov	si, EXE_LAST_PAGE_BYTES	;@0A161
	call	STORE_IMAGE	;@0A164
	mov	cx, 40h	;@0A167
	mov	si, NE_HEADER	;@0A16A
	mov	ax, word ptr ds:[NE_HEADER_OFFSET]	;@0A16D
	xor	dx, dx	;@0A170
	call	STORE_IMAGE	;@0A172
	ret	;@0A175
; BUILD_NE_SEGMENT_ENTRY frame: push bp / mov bp,sp / sub sp,0Ah; BX = frame entry (register). It fills one NE segment-table entry.
NA_FILE_POS_LOW	equ	-2	; low word of the frame's file position, (HEADER_PARAGRAPHS + frame paragraph) * 16 (@0A1BB)
NA_FILE_POS_HIGH	equ	-4	; high word of that position (@0A1B8)
NA_IMAGE_END_LOW	equ	-6	; low word of the image end, IMAGE_LAST_PAGE*1000h + IMAGE_LAST_PAGE_BYTES (@0A192)
NA_IMAGE_END_HIGH	equ	-8	; high word of the image end (@0A18F)
NA_FRAME_SIZE	equ	-0Ah	; the frame's size, +0Dh (@0A199-@0A19D); NE_SEG_MIN_ALLOC (@0A1DF)
; BUILD_NE_SEGMENT_ENTRY: (NE output) build the NE segment-table entry (8 bytes at
; NE_SEG_FILE_SECTOR) of the frame at BX: its file place shifted by NE_ALIGNMENT_SHIFT, the
; length of its bytes in the image (place and length 0 when it starts past the image end), its
; size as the minimum allocation, and its flag word from GE_KIND, GE_RELOC_COUNT and GE_NE_FLAGS.
; Fatal "Segment alignment factor too small" when the place does not fit 16 bits, "Segment too
; large for segment table" when its bytes in the image pass 64K. Only caller
; WRITE_NE_SEGMENT_TABLE.
BUILD_NE_SEGMENT_ENTRY:	push	bp	;@0A176
	mov	bp, sp	;@0A177
	sub	sp, 0Ah	;@0A179
	push	ax	;@0A17C
	push	bx	;@0A17D
	push	cx	;@0A17E
	push	dx	;@0A17F
	push	di	;@0A180
	mov	ax, IMAGE_PAGE_SIZE/2	;@0A181
	mul	word ptr ds:[IMAGE_LAST_PAGE]	;@0A184
	add	ax, word ptr ds:[IMAGE_LAST_PAGE_BYTES]	;@0A188
	adc	dx, 0	;@0A18C
	mov	word ptr [bp+NA_IMAGE_END_HIGH], dx	;@0A18F
	mov	word ptr [bp+NA_IMAGE_END_LOW], ax	;@0A192
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0A195
	mov	ax, word ptr es:[bx+GE_SIZE]	;@0A199
	mov	word ptr [bp+NA_FRAME_SIZE], ax	;@0A19D
	mov	di, bx	;@0A1A0
	mov	ax, word ptr ds:[HEADER_PARAGRAPHS]	;@0A1A2
	xor	dx, dx	;@0A1A5
	add	ax, word ptr es:[di+GE_PARAGRAPH]	;@0A1A7
	adc	dl, byte ptr es:[di+GE_PARAGRAPH_HI]	;@0A1AB
	mov	cx, 4	;@0A1AF
@@1:	shl	ax, 1	;@0A1B2
	rcl	dx, 1	;@0A1B4
	loop	@@1	;@0A1B6
	mov	word ptr [bp+NA_FILE_POS_HIGH], dx	;@0A1B8
	mov	word ptr [bp+NA_FILE_POS_LOW], ax	;@0A1BB
	cmp	dx, word ptr [bp+NA_IMAGE_END_HIGH]	;@0A1BE
	ja	@@7	;@0A1C1
	jb	@@2	;@0A1C3
	cmp	ax, word ptr [bp+NA_IMAGE_END_LOW]	;@0A1C5
	jae	@@7	;@0A1C8
@@2:	add	ax, word ptr [bp+NA_FRAME_SIZE]	;@0A1CA
	adc	dx, 0	;@0A1CD
	cmp	dx, word ptr [bp+NA_IMAGE_END_HIGH]	;@0A1D0
	ja	@@8	;@0A1D3
	jb	@@3	;@0A1D5
	cmp	ax, word ptr [bp+NA_IMAGE_END_LOW]	;@0A1D7
	ja	@@8	;@0A1DA
@@3:	mov	ax, word ptr [bp+NA_FRAME_SIZE]	;@0A1DC
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax	;@0A1DF
	mov	word ptr ds:[NE_SEG_FILE_LENGTH], ax	;@0A1E2
	jmp	short @@9	;@0A1E5
@@4:	jbe	@@5	;@0A1E7
	jmp	@@21	;@0A1E9
@@5:	or	ax, ax	;@0A1EC
	je	@@6	;@0A1EE
	jmp	@@21	;@0A1F0
@@6:	mov	word ptr ds:[NE_SEG_FILE_LENGTH], 0	;@0A1F3
	mov	ax, word ptr [bp+NA_FRAME_SIZE]	;@0A1F9
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax	;@0A1FC
	jmp	short @@9	;@0A1FF
@@7:	mov	ax, 0	;@0A201
	mov	word ptr ds:[NE_SEG_FILE_SECTOR], ax	;@0A204
	mov	word ptr ds:[NE_SEG_FILE_LENGTH], ax	;@0A207
	mov	ax, word ptr [bp+NA_FRAME_SIZE]	;@0A20A
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax	;@0A20D
	jmp	short @@11	;@0A210
@@8:	mov	dx, word ptr [bp+NA_IMAGE_END_HIGH]	;@0A212
	mov	ax, word ptr [bp+NA_IMAGE_END_LOW]	;@0A215
	sub	ax, word ptr [bp+NA_FILE_POS_LOW]	;@0A218
	sbb	dx, word ptr [bp+NA_FILE_POS_HIGH]	;@0A21B
	cmp	dx, 1	;@0A21E
	jae	@@4	;@0A221
	mov	word ptr ds:[NE_SEG_FILE_LENGTH], ax	;@0A223
	mov	ax, word ptr [bp+NA_FRAME_SIZE]	;@0A226
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax	;@0A229
@@9:	mov	dx, word ptr [bp+NA_FILE_POS_HIGH]	;@0A22C
	mov	ax, word ptr [bp+NA_FILE_POS_LOW]	;@0A22F
	mov	cx, word ptr ds:[NE_ALIGNMENT_SHIFT]	;@0A232
@@10:	shr	dx, 1	;@0A236
	rcr	ax, 1	;@0A238
	loop	@@10	;@0A23A
	or	dx, dx	;@0A23C
	jne	@@20	;@0A23E
	mov	word ptr ds:[NE_SEG_FILE_SECTOR], ax	;@0A240
@@11:	mov	dx, 0C00h	;@0A243
	cmp	byte ptr es:[di+GE_KIND], 4	;@0A246
	jne	@@12	;@0A24B
	or	dx, 11h	;@0A24D
@@12:	cmp	byte ptr es:[di+GE_KIND], 0	;@0A250
	jg	@@13	;@0A255
	or	dx, 1	;@0A257
@@13:	cmp	word ptr es:[di+GE_RELOC_COUNT], 0	;@0A25A
	je	@@14	;@0A25F
	or	dx, 100h	;@0A261
@@14:	test	byte ptr es:[di+GE_NE_FLAGS], 1	;@0A265
	je	@@15	;@0A26A
	or	dx, 10h	;@0A26C
@@15:	test	byte ptr es:[di+GE_NE_FLAGS], 2	;@0A26F
	je	@@16	;@0A274
	or	dx, 20h	;@0A276
@@16:	test	byte ptr es:[di+GE_NE_FLAGS], 4	;@0A279
	je	@@17	;@0A27E
	or	dx, 40h	;@0A280
@@17:	test	byte ptr es:[di+GE_NE_FLAGS], 8	;@0A283
	je	@@18	;@0A288
	or	dx, 80h	;@0A28A
@@18:	test	byte ptr es:[di+GE_NE_FLAGS], 10h	;@0A28E
	je	@@19	;@0A293
	or	dx, 1000h	;@0A295
@@19:	mov	word ptr ds:[NE_SEG_FLAGS], dx	;@0A299
	pop	di	;@0A29D
	pop	dx	;@0A29E
	pop	cx	;@0A29F
	pop	bx	;@0A2A0
	pop	ax	;@0A2A1
	mov	sp, bp	;@0A2A2
	pop	bp	;@0A2A4
	ret	;@0A2A5
@@20:	xor	ax, ax	;@0A2A6
	push	ax	;@0A2A8
	mov	ax, M_ALIGNMENT_TOO_SMALL	;@0A2A9
	push	ax	;@0A2AC
	call	FATAL	;@0A2AD
@@21:	xor	ax, ax	;@0A2B0
	push	ax	;@0A2B2
	mov	ax, M_SEGMENT_TABLE_SIZE	;@0A2B3
	push	ax	;@0A2B6
	call	FATAL	;@0A2B7
; WRITE_NE_SEGMENT_TABLE: (NE output) the NE segment table, 8 bytes a segment, at the
; header's segment-table offset (6BFh, from the header's place 7652h).
WRITE_NE_SEGMENT_TABLE:	mov	ax, word ptr ds:[NE_HEADER_OFFSET]	;@0A2BA
	add	ax, word ptr ds:[NE_SEGMENT_TABLE_OFFSET]	;@0A2BD
	xor	bx, bx	;@0A2C1
@@1:	cmp	bx, word ptr ds:[GROUP_TABLE_END]	;@0A2C3
	jae	@@3	;@0A2C7
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0A2C9
	push	ax	;@0A2CD
	mov	ax, word ptr es:[bx+GE_SIZE]	;@0A2CE
	or	ax, word ptr es:[bx+GE_SIZE_HI]	;@0A2D2
	pop	ax	;@0A2D6
	je	@@2	;@0A2D7
	call	BUILD_NE_SEGMENT_ENTRY	;@0A2D9
	mov	cx, 8	;@0A2DC
	mov	si, NE_SEG_FILE_SECTOR	;@0A2DF
	xor	dx, dx	;@0A2E2
	call	STORE_IMAGE	;@0A2E4
@@2:	add	bx, 14h	;@0A2E7
	jmp	@@1	;@0A2EA
@@3:	ret	;@0A2EC
; WRITE_NE_MODULE_REFS: the NE module-reference table (7C4h bytes from the pool at 7C6h), at
; its offset (6C5h).
WRITE_NE_MODULE_REFS:	mov	cx, word ptr ds:[MODREF_TABLE_SIZE]	;@0A2ED
	jcxz	@@1	;@0A2F1
	push	ds	;@0A2F3
	push	si	;@0A2F4
	mov	ax, word ptr ds:[NE_HEADER_OFFSET]	;@0A2F5
	add	ax, word ptr ds:[NE_MODREF_TABLE_OFFSET]	;@0A2F8
	xor	dx, dx	;@0A2FC
	xor	si, si	;@0A2FE
	mov	bx, MODREF_TABLE_SIZE+2	;@0A300
	call	IMAGE_WRITE_FAR	;@0A303
	pop	si	;@0A306
	pop	ds	;@0A307
@@1:	ret	;@0A308
; WRITE_NE_IMPORTED_NAMES: the NE imported-names table (the names in the table at 7CEh), at
; its offset (6C7h), after its first byte.
WRITE_NE_IMPORTED_NAMES:	xor	bx, bx	;@0A309
	mov	cx, word ptr ds:[NE_HEADER_OFFSET]	;@0A30B
	add	cx, word ptr ds:[NE_IMPORT_NAMES_OFFSET]	;@0A30F
	inc	cx	;@0A313
@@1:	cmp	bx, word ptr ds:[IMPORT_NAMES_END]	;@0A314
	jae	@@2	;@0A318
	LOADTAB	es, <IMPORT_NAMES_SEG>	;@0A31A
	mov	si, word ptr es:[bx]	;@0A31E
	push	bx	;@0A321
	xchg	ax, cx	;@0A322
	xor	dx, dx	;@0A323
	mov	bx, si	;@0A325
	and	bx, 3	;@0A327
	shl	bx, 1	;@0A32A
	shl	bx, 1	;@0A32C
	shl	bx, 1	;@0A32E
	lea	bx, [bx+NAME_POOL_SEGMENTS]	;@0A330
	push	si	;@0A334
	and	si, 3	;@0A335
	shl	si, 1	;@0A338
	shl	si, 1	;@0A33A
	shl	si, 1	;@0A33C
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>	;@0A33E
	pop	si	;@0A342
	add	si, 2	;@0A343
	mov	cl, byte ptr es:[si]	;@0A346
	and	cx, 3Fh	;@0A349
	mov	byte ptr es:[si], cl	;@0A34C
	inc	cx	;@0A34F
	call	IMAGE_WRITE_FAR	;@0A350
	add	cx, ax	;@0A353
	pop	bx	;@0A355
	add	bx, 6	;@0A356
	jmp	@@1	;@0A359
@@2:	ret	;@0A35B
; WRITE_NE_RELOC_COUNTS: for each frame with relocations, write its relocation count
; (GE_RELOC_COUNT, a word) into the image just after its bytes, at (HEADER_PARAGRAPHS +
; GE_PARAGRAPH) * 16 + GE_SIZE, where its NE relocation records start.
WRITE_NE_RELOC_COUNTS:	push	bx	;@0A35C
	push	cx	;@0A35D
	push	dx	;@0A35E
	push	si	;@0A35F
	push	di	;@0A360
	sub	si, si	;@0A361
@@1:	cmp	si, word ptr ds:[GROUP_TABLE_END]	;@0A363
	jae	@@3	;@0A367
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0A369
	mov	ax, word ptr es:[si+GE_PARAGRAPH]	;@0A36D
	mov	dl, byte ptr es:[si+GE_PARAGRAPH_HI]	;@0A371
	mov	dh, 0	;@0A375
	add	ax, word ptr ds:[HEADER_PARAGRAPHS]	;@0A377
	adc	dl, dh	;@0A37B
	shl	ax, 1	;@0A37D
	rcl	dx, 1	;@0A37F
	shl	ax, 1	;@0A381
	rcl	dx, 1	;@0A383
	shl	ax, 1	;@0A385
	rcl	dx, 1	;@0A387
	shl	ax, 1	;@0A389
	rcl	dx, 1	;@0A38B
	add	ax, word ptr es:[si+GE_SIZE]	;@0A38D
	adc	dx, word ptr es:[si+GE_SIZE_HI]	;@0A391
	push	si	;@0A395
	mov	cx, 2	;@0A396
	cmp	word ptr es:[si+GE_RELOC_COUNT], 0	;@0A399
	je	@@2	;@0A39E
	lea	si, [si+GE_RELOC_COUNT]	;@0A3A0
	mov	bx, GROUP_TABLE_SEG	;@0A3A3
	call	IMAGE_WRITE_FAR	;@0A3A6
@@2:	pop	si	;@0A3A9
	add	si, 14h	;@0A3AA
	jmp	@@1	;@0A3AD
@@3:	pop	di	;@0A3AF
	pop	si	;@0A3B0
	pop	dx	;@0A3B1
	pop	cx	;@0A3B2
	pop	bx	;@0A3B3
	ret	;@0A3B4
; WRITE_NE_TABLES: the tables of a new executable, in file order.
WRITE_NE_TABLES:	call	WRITE_NE_HEADER	;@0A3B5
	call	WRITE_NE_SEGMENT_TABLE	;@0A3B8
	call	WRITE_RESIDENT_NAMES	;@0A3BB
	call	WRITE_NE_MODULE_REFS	;@0A3BE
	call	WRITE_NE_IMPORTED_NAMES	;@0A3C1
	call	PUT_ENTRY_TABLE	;@0A3C4
	call	WRITE_NONRESIDENT_NAMES	;@0A3C7
	call	WRITE_NE_RELOC_COUNTS	;@0A3CA
	ret	;@0A3CD
; NE_COUNT_IMPORT_RELOCS: count one relocation (GE_RELOC_COUNT) in the frame of each fixup that
; refers to an imported symbol (the import-reference pools at 80Ah); a reference from a
; communal record (VIRDEF, IR_SEGMENT bit 0) is an error (M_VIRDEF_IMPORT). Then free the pools.
NE_COUNT_IMPORT_RELOCS:	push	si	;@0A3CE
	push	di	;@0A3CF
	xor	si, si	;@0A3D0
	push	si	;@0A3D2
	mov	bx, IMPORT_REF_POOL_SEGS-4	;@0A3D3
	jmp	short @@4	;@0A3D6
@@1:	push	si	;@0A3D8
	xor	ax, ax	;@0A3D9
	push	ax	;@0A3DB
	mov	ax, M_VIRDEF_IMPORT	;@0A3DC
	push	ax	;@0A3DF
	call	ERROR	;@0A3E0
	pop	si	;@0A3E3
	jmp	short @@3	;@0A3E4
@@2:	push	bx	;@0A3E6
	push	si	;@0A3E7
	and	si, 3	;@0A3E8
	shl	si, 1	;@0A3EB
	shl	si, 1	;@0A3ED
	shl	si, 1	;@0A3EF
	LOADSEG	es, <si+IMPORT_REF_POOL_SEGS>	;@0A3F1
	pop	si	;@0A3F5
	mov	di, word ptr es:[si+IR_SYMBOL]	;@0A3F6
	mov	bx, word ptr es:[si]	;@0A3FA
	push	di	;@0A3FD
	and	di, 3	;@0A3FE
	shl	di, 1	;@0A401
	shl	di, 1	;@0A403
	shl	di, 1	;@0A405
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>	;@0A407
	pop	di	;@0A40B
	test	byte ptr es:[di+SY_FLAGS], 20h	;@0A40C
	je	@@3	;@0A411
	test	bx, 1	;@0A413
	jne	@@1	;@0A417
	LOADTAB	es, <SEGMENT_TABLE_SEG>	;@0A419
	mov	bx, word ptr es:[bx]	;@0A41D
	cmp	bx, -1	;@0A420
	je	@@3	;@0A423
	LOADTAB	es, <GROUP_TABLE_SEG>	;@0A425
	inc	word ptr es:[bx+GE_RELOC_COUNT]	;@0A429
@@3:	pop	bx	;@0A42D
	add	si, 4	;@0A42E
@@4:	cmp	si, word ptr [bx+PL_FREE]	;@0A431
	jb	@@2	;@0A434
	cmp	bx, IMPORT_REF_POOL_CURRENT+10	;@0A436
	ja	@@5	;@0A43A
	add	bx, 8	;@0A43C
	pop	si	;@0A43F
	inc	si	;@0A440
	push	si	;@0A441
	jmp	@@4	;@0A442
@@5:	pop	si	;@0A444
	mov	di, IMPORT_REF_POOL_SEGS-4	;@0A445
	call	CLEAR_LIST_POOLS	;@0A448
	call	FREE_FOUR_POOLS	;@0A44B
	pop	di	;@0A44E
	pop	si	;@0A44F
	ret	;@0A450
; DEFAULT_STUB: the DOS program a Windows executable gets when the .DEF file names none
; ("This program must be run under Microsoft Windows").
DEFAULT_STUB	db	4Dh, 5Ah, 0, 0, 0, 0, 0, 0, 4, 0, 0Fh, 0, 0FFh, 0FFh, 0, 0, 0B8h	;@0A451
	db	0, 0, 0, 0, 0, 0, 0, 40h, 0, 0BAh, 10h, 0, 0Eh, 1Fh, 0B4h, 9, 0CDh
	db	21h, 0B8h, 1, 4Ch, 0CDh, 21h, 90h, 90h, 'This program must be run under Microsoft Windows.'
	db	0Dh, 0Ah, 24h, 0BAh, 10h, 0, 0Eh, 1Fh, 0B4h, 9, 0CDh, 21h, 0B8h
	db	1, 4Ch, 0CDh, 21h, 90h, 90h, 'This program must be run under OS/2.'
	db	0Dh, 0Ah, 24h
CODE_END
	end
