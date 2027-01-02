; NEWEXE.ASM: a new executable (Windows, OS/2): its relocations, module references, stub program, header and segment table.
	include	LINKER.INC

COE_EXP_FLAGS	equ	-2	; EXPDEF flag byte (as a word); bit 80h = an ordinal follows; stored |80h at EX_FLAGS
COE_EXPORT_NAME	equ	-4	; name entry of the exported name; EX_NAME
COE_INTERNAL_NAME	equ	-6	; name entry of the internal name, or the exported one when none; its symbol must exist
COE_ORDINAL	equ	-8	; the ordinal, 0 when none; EX_ORDINAL
RS_HANDLE	equ	-2	; the stub file's handle (OPEN_INPUT), closed by @@14
RS_SIZE	equ	-4	; the stub file's size (seek to end); ALLOC_FROM_POOL size and read count, STUB_IMAGE_SIZE
RS_PATH_SEG	equ	-6	; segment of the path of the stub file to open
RS_PATH_OFF	equ	-8	; offset of that path
RS_PATH_BUFFER	equ	-88h	; 80h-byte buffer: the stub file found along PATH= (SCAN_PATHS)
NA_FILE_POS_LOW	equ	-2	; low word of the frame's file position, (HEADER_PARAGRAPHS + frame paragraph) * 16
NA_FILE_POS_HIGH	equ	-4	; high word of that position
NA_IMAGE_END_LOW	equ	-6	; low word of the image end, IMAGE_LAST_PAGE*1000h + IMAGE_LAST_PAGE_BYTES
NA_IMAGE_END_HIGH	equ	-8	; high word of the image end
NA_FRAME_SIZE	equ	-0Ah	; the frame's size, GE_SIZE; NE_SEG_MIN_ALLOC

CODE_BEGIN
; COMENT_A0: a COMENT of class A0h, Microsoft's OMF extensions: an IMPDEF (1) or
; EXPDEF (2) of a Windows link.
; bug (seen by running): an EXPDEF's ordinal is lost, and its name is always resident: its flags are kept as they are in
; the record, and read later as those of a .DEF file.
COMENT_A0:	push	bp
	mov	bp, sp
	sub	sp, 8
	xor	ax, ax
	lodsb
	cmp	ax, 2
	je	@@7
	cmp	ax, 1
	je	@@1
	call	CORRUPT_OBJECT
@@1:	xor	ax, ax
	lodsb
	push	ax
	xor	bx, bx
	cmp	byte ptr [si], 0
	je	@@3
	xor	ax, ax
	cmp	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0
	je	@@2
	inc	ax
@@2:	push	word ptr ds:[CASE_SENSITIVE]
	mov	byte ptr ds:[CASE_SENSITIVE], al
	mov	ah, 0
	call	GET_NAME_DS
	pop	ax
	mov	byte ptr ds:[CASE_SENSITIVE], al
@@3:	mov	word ptr ds:[IMPORT_SYMBOL], bx
	mov	word ptr ds:[IMPORT_ENTRY_NAME], bx
	mov	ah, 0C0h
	call	GET_NAME_DS
	mov	word ptr ds:[IMPORT_MODULE_NAME], bx
	pop	ax
	or	ax, ax
	je	@@4
	lodsw
	jmp	@@6
@@4:	cmp	byte ptr [si], 0
	je	@@5
	mov	ah, 0
	call	GET_NAME_DS
	mov	word ptr ds:[IMPORT_ENTRY_NAME], bx
@@5:	xor	ax, ax
@@6:	mov	word ptr ds:[IMPORT_ORDINAL], ax
	mov	word ptr ds:[IMPORT_REFERENCED], 0
	call	NEW_IMPORT
	mov	word ptr ds:[MODULE_IMPORT_ENTRY], di
	jmp	@@11
@@7:	xor	ax, ax
	lodsb
	mov	word ptr [bp+COE_EXP_FLAGS], ax
	mov	ah, 0
	call	GET_NAME_DS
	mov	word ptr [bp+COE_EXPORT_NAME], bx
	lodsb
	cmp	al, 0
	je	@@9
	dec	si
	xor	ax, ax
	cmp	byte ptr ds:[CASE_SENSITIVE_EXPORTS], 0
	je	@@8
	inc	ax
@@8:	push	word ptr ds:[CASE_SENSITIVE]
	mov	byte ptr ds:[CASE_SENSITIVE], al
	mov	ah, 0
	call	GET_NAME_DS
	pop	ax
	mov	byte ptr ds:[CASE_SENSITIVE], al
@@9:	mov	word ptr [bp+COE_INTERNAL_NAME], bx
	mov	bx, 0
	mov	ax, word ptr [bp+COE_EXP_FLAGS]
	test	al, 80h
	je	@@10
	mov	bx, word ptr [si]
@@10:	mov	word ptr [bp+COE_ORDINAL], bx
	mov	bx, word ptr [bp+COE_INTERNAL_NAME]
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	mov	bx, word ptr es:[bx]
	cmp	bx, -1
	je	@@11
	call	NEW_EXPORT
	mov	word ptr es:[di+EX_INTERNAL], bx
	mov	bx, word ptr [bp+COE_EXPORT_NAME]
	mov	word ptr es:[di+EX_NAME], bx
	mov	bx, word ptr [bp+COE_ORDINAL]
	mov	word ptr es:[di+EX_ORDINAL], bx
	mov	ax, word ptr [bp+COE_EXP_FLAGS]
	or	al, 1
	mov	byte ptr es:[di+EX_FLAGS], al
	inc	word ptr ds:[EXPORT_COUNT]
	test	word ptr [bp+COE_EXP_FLAGS], 80h
	jne	@@11
	inc	word ptr ds:[UNNUMBERED_EXPORT_COUNT]
@@11:	mov	sp, bp
	pop	bp
	ret
OSFIXUP_NAME_SLOTS	dw	FP_NAME_ENTRIES, FP_NAME_ENTRIES+2, FP_NAME_ENTRIES+4, FP_NAME_ENTRIES+6, FP_NAME_ENTRIES+8, FP_NAME_ENTRIES+10
; NE_FLOAT_OSFIXUP: (NE output) an offset fixup whose target name (FP_FIXUP_NAME, set by
; FIND_FP_FIXUP_NAME) is one of the floating-point fixup names FIARQQ, FISRQQ, FICRQQ, FIERQQ,
; FIDRQQ, FIWRQQ (their name words from FP_NAME_ENTRIES) gets an NE relocation record (WRITE_RELOCATION) at
; DI + DATA_RECORD_OFFSET: type 5 (offset), flags 7 (OS fixup, additive), target the OS fixup
; number 1..6. FJARQQ, FJSRQQ, FJCRQQ (flagged too) are not in its table and get none.
NE_FLOAT_OSFIXUP:	push	bx
	push	cx
	push	si
	push	di
	mov	si, offset OSFIXUP_NAME_SLOTS
	mov	cx, 6
@@1:	mov	bx, word ptr cs:[si]
	mov	bx, word ptr [bx]
	cmp	bx, word ptr ds:[FP_FIXUP_NAME]
	je	@@2
	add	si, 2
	dec	cx
	jne	@@1
	jmp	@@3
@@2:	not	cx
	and	cx, 7
	mov	byte ptr ds:[NE_RELOC_TYPE], 5
	mov	byte ptr ds:[NE_RELOC_FLAGS], 7
	add	di, word ptr ds:[DATA_RECORD_OFFSET]
	mov	word ptr ds:[NE_RELOC_LOCATION], di
	mov	word ptr ds:[NE_RELOC_TARGET], cx
	mov	word ptr ds:[NE_RELOC_OFFSET], 0
	call	WRITE_RELOCATION
@@3:	pop	di
	pop	si
	pop	cx
	pop	bx
	ret
; NE_ADD_RELOCATION: (NE output) build the NE relocation record (NE_RELOC_TYPE) of the fixup at DI
; and write it (WRITE_RELOCATION): an import by ordinal (flag 1) or name (2), or an internal
; reference by segment number, or, for a movable segment outside PROTMODE, through the entry
; table (LOOK_UP_ENTRY_NUMBER; warning "Invalid entry ... real mode" when there is none).
NE_ADD_RELOCATION:	push	si
	push	di
	nop
	mov	al, dh
	shr	al, 1
	shr	al, 1
	cmp	al, 1
	jne	@@1
	mov	al, 5
@@1:	mov	byte ptr ds:[NE_RELOC_TYPE], al
	cmp	bx, -3
	jne	@@4
	mov	byte ptr ds:[NE_RELOC_FLAGS], 1
	LOADTAB	es, <IMPORT_TABLE_SEG>
	mov	si, cx
	mov	bx, word ptr es:[si+IMP_MODREF_INDEX]
	mov	cx, word ptr es:[si+IMP_ORDINAL]
	and	cx, 7FFFh
	or	cx, cx
	jne	@@2
	mov	byte ptr ds:[NE_RELOC_FLAGS], 2
	mov	cx, word ptr es:[si+IMP_NAME_OFFSET]
@@2:	cmp	dh, 4
	jne	@@3
	or	byte ptr ds:[NE_RELOC_FLAGS], 4
	jmp	@@9
@@3:	jmp	@@10
@@4:	LOADTAB	es, <GROUP_TABLE_SEG>
	cmp	byte ptr ds:[PROTMODE_FLAG], 1
	je	@@6
	test	byte ptr es:[bx+GE_NE_FLAGS], 1
	je	@@6
	push	cx
	add	cx, word ptr ds:[FIXUP_LOCATION]
	test	byte ptr ds:[FIXUP_FLAGS], 20h
	jne	@@5
	add	cx, word ptr [di+RECORD_DATA_BUFFER]
	cmp	dh, 8
	jne	@@5
	xor	cx, cx
@@5:	call	LOOK_UP_ENTRY_NUMBER
	cmp	ax, 0FFFFh
	je	@@12
	add	sp, 2
	mov	cx, ax
	mov	bx, 0FFFFh
	jmp	@@7
@@6:	mov	bx, word ptr es:[bx+GE_NUMBER]
@@7:	xor	bh, bh
	mov	byte ptr ds:[NE_RELOC_FLAGS], 0
	cmp	dh, 8
	jne	@@8
	test	byte ptr ds:[FIXUP_FLAGS], 10h
	jne	@@8
	or	byte ptr ds:[NE_RELOC_FLAGS], 4
	jmp	@@9
@@8:	cmp	bl, 0FFh
	je	@@9
	add	cx, word ptr [di+RECORD_DATA_BUFFER]
@@9:	test	byte ptr ds:[NE_RELOC_FLAGS], 4
	jne	@@11
@@10:	mov	word ptr [di+RECORD_DATA_BUFFER], 0FFFFh
@@11:	mov	word ptr ds:[NE_RELOC_TARGET], bx
	mov	word ptr ds:[NE_RELOC_OFFSET], cx
	add	di, word ptr ds:[DATA_RECORD_OFFSET]
	mov	word ptr ds:[NE_RELOC_LOCATION], di
	call	WRITE_RELOCATION
	nop
	pop	di
	pop	si
	ret
@@12:	push	ax
	push	bx
	push	dx
	push	si
	push	di
	push	cx
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	bx, word ptr es:[bx+GE_NUMBER]
	push	bx
	mov	cx, 4
	push	cx
	mov	ax, M_REAL_MODE_ENTRY
	push	ax
	call	WARNING
	pop	di
	pop	si
	pop	dx
	pop	bx
	pop	ax
	pop	cx
	LOADTAB	es, <GROUP_TABLE_SEG>
	jmp	@@6
; FIND_OR_ADD_NAME_COUNT: find the 6-byte entry for name AX in the table IMPORT_NAMES_SEG, or add one;
; a new one gets IN_NAME_OFFSET (+4) = CX + 1; returns BX = the entry and AX = the bytes a
; new name takes (length + 1), or 0 when it was already there.
FIND_OR_ADD_NAME_COUNT:	push	es
	push	si
	xor	si, si
	LOADTAB	es, <IMPORT_NAMES_SEG>
@@1:	cmp	si, word ptr ds:[IMPORT_NAMES_END]
	jae	@@2
	cmp	ax, word ptr es:[si]
	je	@@4
	add	si, 6
	jmp	@@1
@@2:	mov	di, 6
	push	di
	mov	di, IMPORT_NAMES_END-2
	call	ALLOC_FROM_POOL
	jae	@@3
	call	FAIL_TABLE_LIMIT
@@3:	mov	word ptr es:[di], ax
	mov	word ptr es:[di+IN_NAME_OFFSET], cx
	inc	word ptr es:[di+IN_NAME_OFFSET]
	mov	bx, ax
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	LOADSEG	es, <bx+NAME_POOL_SEGMENTS>
	pop	bx
	add	bx, 2
	mov	al, byte ptr es:[bx]
	and	ax, 3Fh
	inc	ax
	mov	bx, di
	jmp	@@5
@@4:	mov	bx, si
	xor	ax, ax
@@5:	pop	si
	pop	es
	ret
; COLLECT_MODULE_TABLE: (NE output) for each referenced import (IMP_REFERENCED FFFFh), add its
; module's name once to the imported names (FIND_OR_ADD_NAME_COUNT) with a
; module-reference word holding the name's offset in the imported-names table,
; and for a by-name import (IMP_ORDINAL 0) its entry name too; sets IMP_MODREF_INDEX,
; IMP_MODULE_IMPNAME and IMP_NAME_OFFSET. Returns AX = the bytes the names take (the
; imported-names table less its first byte); PERFORM_LINK keeps AX+1, the size of the table, in NE_IMPORTED_NAMES_SIZE.
COLLECT_MODULE_TABLE:	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	es
	mov	di, MODREF_TABLE_SIZE-2
	call	SET_UP_POOL
	mov	di, IMPORT_NAMES_END-2
	call	SET_UP_POOL
	xor	si, si
	xor	cx, cx
	jmp	@@3
@@1:	LOADTAB	es, <IMPORT_TABLE_SEG>
	cmp	word ptr es:[si+IMP_REFERENCED], -1
	je	@@4
@@2:	add	si, 0Ch
@@3:	cmp	si, word ptr ds:[IMPORT_TABLE_END]
	jb	@@1
	mov	ax, cx
	pop	es
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	ret
@@4:	mov	ax, word ptr es:[si+IMP_MODULE]
	call	FIND_OR_ADD_NAME_COUNT
	or	ax, ax
	je	@@6
	mov	dx, bx
	mov	di, 2
	push	di
	mov	di, MODREF_TABLE_SIZE-2
	call	ALLOC_FROM_POOL
	jae	@@5
	call	FAIL_TABLE_LIMIT
@@5:	mov	bx, di
	mov	word ptr es:[bx], cx
	inc	word ptr es:[bx]
	shr	bx, 1
	inc	bx
	xchg	dx, bx
	LOADTAB	es, <IMPORT_NAMES_SEG>
	mov	word ptr es:[bx+IN_MODREF], dx
	LOADTAB	es, <IMPORT_TABLE_SEG>
	mov	word ptr es:[si+IMP_MODREF_INDEX], dx
	mov	word ptr es:[si+IMP_MODULE_IMPNAME], bx
	add	cx, ax
	jmp	@@7
@@6:	LOADTAB	es, <IMPORT_NAMES_SEG>
	mov	ax, word ptr es:[bx+IN_MODREF]
	LOADTAB	es, <IMPORT_TABLE_SEG>
	mov	word ptr es:[si+IMP_MODREF_INDEX], ax
	mov	word ptr es:[si+IMP_MODULE_IMPNAME], bx
@@7:	mov	ax, word ptr es:[si+IMP_ORDINAL]
	or	ax, ax
	jne	@@2
	mov	ax, word ptr es:[si]
	call	FIND_OR_ADD_NAME_COUNT
	add	cx, ax
	LOADTAB	es, <IMPORT_NAMES_SEG>
	mov	ax, word ptr es:[bx+IN_NAME_OFFSET]
	LOADTAB	es, <IMPORT_TABLE_SEG>
	mov	word ptr es:[si+IMP_NAME_OFFSET], ax
	jmp	@@2
PATH_PREFIX	db	'PATH='
; FETCH_STUB_EXE: the DOS stub program of a new executable into its buffer: the file
; named by STUB (searched for, then along PATH=, when it has no path), or else the built-in
; DEFAULT_STUB (Windows or OS/2 message by OUTPUT_PLATFORM). Sets STUB_IMAGE_SIZE,
; STUB_FILE_SIZE and NE_HEADER_OFFSET (the size rounded to 16). Fatal when the file cannot
; be opened or is over 64K.
FETCH_STUB_EXE:	push	bp
	mov	bp, sp
	sub	sp, 88h
	mov	di, STUB_FILE_SIZE-2
	call	SET_UP_POOL
	mov	bx, word ptr ds:[STUB_FILE_NAME]
	cmp	bx, 0
	jne	@@5
	mov	cx, 40h
	mov	ax, 44h
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2
	je	@@1
	mov	ax, 37h
@@1:	add	cx, ax
	add	cx, 0Fh
	and	cl, 0F0h
	push	cx
	mov	di, cx
	push	di
	mov	di, STUB_FILE_SIZE-2
	call	ALLOC_FROM_POOL
	jae	@@2
	call	FAIL_TABLE_LIMIT
@@2:	xor	ax, ax
	rep	stosb
	pop	cx
	push	cx
	push	cs
	pop	ds
	mov	si, offset DEFAULT_STUB
	mov	cx, 1Ah
	xor	di, di
	rep	movsb
	mov	di, 3Eh
	add	di, 0Fh
	and	di, -10h
	mov	ds, word ptr TABLES_SEGMENT
	mov	si, offset DEFAULT_STUB+1Ah
	mov	cx, 44h
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2
	je	@@3
	mov	si, offset DEFAULT_STUB+5Eh
	mov	cx, 37h
@@3:	push	cs
	pop	ds
	rep	movsb
	mov	ds, word ptr TABLES_SEGMENT
	pop	ax
	jmp	@@11
@@4:	mov	ax, MESSAGE_NAME_1
	mov	dx, ds
	jmp	@@9
@@5:	LOADTAB	es, <DEF_NAME_POOL_SEG>
	mov	di, MESSAGE_NAME_1
	push	di
	xor	cx, cx
	mov	cl, byte ptr es:[bx]
	push	cx
	push	ds
	push	di
	push	es
	push	bx
	call	PASCAL_TO_ASCIZ
	pop	cx
	jcxz	@@7
	mov	bx, MESSAGE_NAME_1
@@6:	cmp	byte ptr [bx], 5Ch
	je	@@4
	cmp	byte ptr [bx], 3Ah
	je	@@4
	inc	bx
	loop	@@6
	push	ds
	mov	ax, MESSAGE_NAME_1
	push	ax
	call	LOCATE_FILE
	jb	@@8
@@7:	mov	dx, ds
	mov	ax, MESSAGE_NAME_1
	jmp	@@9
@@8:	mov	ax, 5
	push	ax
	push	cs
	mov	ax, offset PATH_PREFIX
	push	ax
	mov	ax, _DATA
	mov	es, ax
ifdef	IDE
	mov	ax, word ptr es:[14h]
else
	mov	ax, word ptr es:[DGROUP_ENV_SEGMENT]
endif
	push	ax
	xor	ax, ax
	push	ax
	call	LOOK_UP_ENV_STRING
	push	dx
	push	ax
	mov	di, MESSAGE_NAME_1
	push	ds
	push	di
	push	ss
	lea	ax, [bp+RS_PATH_BUFFER]
	push	ax
	mov	ax, 80h
	push	ax
	call	SCAN_PATHS
	jb	@@12
@@9:	mov	word ptr [bp+RS_PATH_SEG], dx
	mov	word ptr [bp+RS_PATH_OFF], ax
	mov	ax, 3D00h
ifdef	IDE
	push	ax
	push	ds
	mov	di, MESSAGE_NAME_1
	push	di
	mov	ax, word ptr [bp-6]
	push	ax
	mov	ax, word ptr [bp-8]
	push	ax
	OUTCALL	STRING_COPY
	push	ds
	pop	es
	mov	bx, TABLES_SEGMENT_WORD
	mov	dx, MESSAGE_NAME_1
	pop	ax
else
	mov	ds, word ptr [bp+RS_PATH_SEG]
	mov	dx, word ptr [bp+RS_PATH_OFF]
endif
	call	OPEN_INPUT
	mov	ds, word ptr TABLES_SEGMENT
	mov	word ptr [bp+RS_HANDLE], ax
	mov	bx, ax
	xor	cx, cx
	mov	dx, cx
	mov	ax, 4202h
ifdef	IDE
	push	bx
	push	cx
	push	dx
	xor	ah, ah
	push	ax
	OUTCALL	RTL_LSEEK
else
	call	DOS_CALL
endif
	cmp	dx, 0
	jne	@@13
	mov	word ptr [bp+RS_SIZE], ax
	mov	di, ax
	push	di
	mov	di, STUB_FILE_SIZE-2
	call	ALLOC_FROM_POOL
	jae	@@10
	call	FAIL_TABLE_LIMIT
@@10:	mov	bx, word ptr [bp+RS_HANDLE]
	xor	cx, cx
	mov	dx, cx
	mov	ax, 4200h
ifdef	IDE
	push	bx
	push	cx
	push	dx
	xor	ah, ah
	push	ax
	OUTCALL	RTL_LSEEK
else
	call	DOS_CALL
endif
	mov	bx, word ptr [bp+RS_HANDLE]
	push	ds
	LOADTAB	ds, <STUB_BUFFER_SEG>
	xor	dx, dx
	mov	cx, word ptr [bp+RS_SIZE]
ifdef	IDE
	push	bx
	mov	ax, TABLES_SEGMENT
	push	ax
	mov	ax, STUB_BUFFER_SEG
	push	ax
	push	dx
	push	cx
	OUTCALL	IDE_READ
else
	mov	ax, 3F00h
	call	DOS_CALL
endif
	pop	ds
	call	CLOSE_STUB_FILE
	mov	ax, word ptr [bp+RS_SIZE]
@@11:	mov	word ptr ds:[STUB_IMAGE_SIZE], ax
	mov	word ptr ds:[STUB_FILE_SIZE], ax
	add	ax, 0Fh
	and	ax, 0FFF0h
	mov	word ptr ds:[NE_HEADER_OFFSET], ax
	mov	sp, bp
	pop	bp
	ret
@@12:	mov	ax, MESSAGE_NAME_1
	push	ds
	push	ax
	mov	ax, 4
	push	ax
	mov	ax, M_CANT_OPEN_FILE
	push	ax
	call	FATAL
@@13:	call	CLOSE_STUB_FILE
	xor	ax, ax
	push	ax
	mov	ax, M_STUB_OVER_64K
	push	ax
	call	FATAL
; CLOSE_STUB_FILE: close the file with the DOS stub.
CLOSE_STUB_FILE:	mov	bx, word ptr [bp+RS_HANDLE]
ifdef	IDE
	push	bx
	OUTCALL	IDE_CLOSE
else
	call	CLOSE_FILE
endif
	ret
; WRITE_NE_STUB: (NE output) fix up the DOS stub's MZ header in its buffer (STUB_BUFFER_SEG): its
; relocation table at 40h (the entries, if any, moved there); NE_HEADER_OFFSET to 3Ch
; (MZ_NEW_HEADER, a doubleword); MZ_MIN_ALLOC 0 for a stub file named by STUB; then write the
; stub (STUB_IMAGE_SIZE bytes) at the start of the output image.
WRITE_NE_STUB:	push	ds
	push	word ptr ds:[NE_HEADER_OFFSET]
	push	word ptr ds:[STUB_FILE_NAME]
	LOADTAB	ds, <STUB_BUFFER_SEG>
	cmp	word ptr ds:[MZ_RELOC_COUNT], 0
	je	@@1
	cmp	word ptr ds:[MZ_RELOC_TABLE], 40h
	je	@@1
	mov	cx, word ptr ds:[MZ_RELOC_COUNT]
	shl	cx, 1
	push	cx
	shl	cx, 1
	push	ds
	pop	es
	mov	si, word ptr ds:[MZ_RELOC_TABLE]
	add	si, cx
	sub	si, 2
	mov	di, 40h
	add	di, cx
	sub	di, 2
	pop	cx
	std
	rep	movsw
	cld
@@1:	pop	bx
	pop	ax
	mov	word ptr ds:[MZ_NEW_HEADER], ax
	mov	word ptr ds:[MZ_NEW_HEADER+2], 0
	mov	word ptr ds:[MZ_RELOC_TABLE], 40h
	or	bx, bx
	je	@@2
	mov	word ptr ds:[MZ_MIN_ALLOC], 0
@@2:	pop	ds
	mov	cx, word ptr ds:[STUB_IMAGE_SIZE]
	sub	ax, ax
	cwd
	xor	si, si
	mov	bx, STUB_BUFFER_SEG
	call	IMAGE_WRITE_FAR
	ret
; BUILD_NE_HEADER: (NE output) fill in the new executable header (NE_HEADER, 40h bytes) and lay
; out its tables: signature, linker version 5.10, flags, heap and stack sizes, the automatic
; data segment (warning when there is none, error when it, the heap and the stack pass 64K),
; initial SS, the "no stack" warning, the module-reference count, the nonresident names
; (MAKE_NONRESIDENT_NAMES), resident names (CREATE_RESIDENT_TABLE) and entry table
; (BUILD_ENTRY_TABLE), the offset of each table (no resources), the target OS and
; HEADER_PARAGRAPHS. Fatal over 254 segments; an empty last segment is not counted.
BUILD_NE_HEADER:	mov	word ptr ds:[NE_HEADER], 454Eh
	mov	byte ptr ds:[NE_LINKER_VERSION], 5
	mov	byte ptr ds:[NE_LINKER_REVISION], 0Ah
	mov	ax, word ptr ds:[NE_PROGRAM_FLAGS]
	cmp	byte ptr ds:[PROTMODE_FLAG], 1
	jne	@@1
	or	ax, 8
@@1:	mov	word ptr ds:[NE_FLAGS], ax
	call	READ_HEAP_STACK
	mov	word ptr ds:[NE_HEAP_SIZE], ax
	cmp	byte ptr ds:[STACK_SEGMENT_FOUND], 1
	je	@@2
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3
	je	@@2
	mov	word ptr ds:[NE_STACK_SIZE], bx
	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2
	jne	@@2
	cmp	bx, 1400h
	jae	@@2
	mov	word ptr ds:[NE_STACK_SIZE], 1400h
	xor	cx, cx
	push	cx
	mov	ax, M_STACK_TOO_SMALL
	push	ax
	call	WARNING
@@2:	cmp	byte ptr ds:[OUTPUT_PLATFORM], 2
	jne	@@3
	mov	word ptr ds:[NE_WINDOWS_VERSION], 300h
@@3:	xor	ax, ax
	test	word ptr ds:[NE_PROGRAM_FLAGS], 3
	je	@@7
	mov	bx, word ptr ds:[DGROUP_ENTRY]
	cmp	bx, -1
	jne	@@5
	xor	cx, cx
	push	cx
	mov	ax, M_NO_AUTO_DATA
	push	ax
	call	WARNING
	jmp	@@8
@@4:	xor	cx, cx
	push	cx
	mov	ax, M_AUTO_DATA_OVER_64K
	push	ax
	call	ERROR
	jmp	@@6
@@5:	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	ax, word ptr es:[bx+GE_NUMBER]
	push	ax
	mov	ax, word ptr es:[bx+GE_SIZE]
	add	ax, word ptr ds:[NE_HEAP_SIZE]
	jb	@@4
	add	ax, word ptr ds:[NE_STACK_SIZE]
	jae	@@6
	cmp	ax, 0
	jne	@@4
@@6:	pop	ax
@@7:	mov	word ptr ds:[NE_AUTODATA_SEGMENT], ax
@@8:	cmp	word ptr ds:[INITIAL_SS], 0
	jne	@@9
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3
	je	@@9
	mov	ax, word ptr ds:[NE_AUTODATA_SEGMENT]
	mov	word ptr ds:[INITIAL_SS], ax
@@9:	cmp	byte ptr ds:[STACK_SEGMENT_FOUND], 1
	je	@@10
	cmp	word ptr ds:[NE_STACK_SIZE], 0
	jne	@@10
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3
	je	@@10
	call	WARN_STACK_MISSING
@@10:	mov	ax, word ptr ds:[MODREF_TABLE_SIZE]
	shr	ax, 1
	mov	word ptr ds:[NE_MODREF_COUNT], ax
	call	MAKE_NONRESIDENT_NAMES
	mov	word ptr ds:[NE_NONRES_NAMES_SIZE], cx
	mov	ax, 40h
	mov	word ptr ds:[NE_SEGMENT_TABLE_OFFSET], ax
	mov	cx, word ptr ds:[NE_SEGMENT_COUNT]
	cmp	cx, 0FEh
	jbe	@@11
	jmp	@@14
@@11:	mov	bx, word ptr ds:[GROUP_TABLE_END]
	or	bx, bx
	je	@@13
	sub	bx, 14h
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	dx, word ptr ds:[FIRST_OVERLAY_FRAME]
	cmp	dx, -1
	je	@@12
	mov	bx, dx
	mov	cx, word ptr es:[bx+GE_NUMBER]
@@12:	push	ax
	mov	ax, word ptr es:[bx+GE_SIZE]
	or	ax, word ptr es:[bx+GE_SIZE_HI]
	pop	ax
	jne	@@13
	dec	cx
	mov	word ptr ds:[NE_SEGMENT_COUNT], cx
@@13:	shl	cx, 1
	shl	cx, 1
	shl	cx, 1
	add	ax, cx
	mov	word ptr ds:[NE_RESOURCE_TABLE_OFFSET], ax
	mov	word ptr ds:[NE_RESIDENT_NAMES_OFFSET], ax
	push	ax
	call	CREATE_RESIDENT_TABLE
	pop	ax
	add	ax, cx
	jb	@@15
	mov	word ptr ds:[NE_MODREF_TABLE_OFFSET], ax
	add	ax, word ptr ds:[MODREF_TABLE_SIZE]
	jb	@@15
	mov	word ptr ds:[NE_IMPORT_NAMES_OFFSET], ax
	add	ax, word ptr ds:[NE_IMPORTED_NAMES_SIZE]
	jb	@@15
	mov	word ptr ds:[NE_ENTRY_TABLE_OFFSET], ax
	jb	@@15
	push	ax
	call	BUILD_ENTRY_TABLE
	mov	word ptr ds:[NE_ENTRY_TABLE_LENGTH], ax
	pop	ax
	add	ax, word ptr ds:[NE_ENTRY_TABLE_LENGTH]
	jb	@@15
	push	ax
	push	cx
	add	ax, word ptr ds:[NE_HEADER_OFFSET]
	mov	word ptr ds:[NE_NONRES_NAMES_OFFSET], ax
	mov	word ptr ds:[NE_NONRES_NAMES_OFFSET+2], 0
	mov	word ptr ds:[NE_RESOURCE_SEG_COUNT], 0
	call	FIND_EXETYPE_OS
	mov	byte ptr ds:[NE_TARGET_OS], al
	mov	ax, word ptr ds:[NE_NONRES_NAMES_OFFSET]
	add	ax, word ptr ds:[NE_NONRES_NAMES_SIZE]
	add	ax, 0Fh
	and	ax, 0FFF0h
	mov	bx, word ptr ds:[SEGMENT_ALIGN_MASK]
	add	ax, bx
	and	bx, ax
	xor	ax, bx
	mov	cl, 4
	shr	ax, cl
	mov	word ptr ds:[HEADER_PARAGRAPHS], ax
	pop	cx
	pop	ax
	ret
@@14:	xor	ax, ax
	push	ax
	mov	ax, M_NE_SEGMENT_LIMIT
	push	ax
	call	FATAL
@@15:	xor	ax, ax
	push	ax
	mov	ax, 1
	push	ax
	call	FATAL
; WRITE_NE_HEADER: (NE output) warn "No program starting address defined" when there is none (not
; for a DLL), write the stub (WRITE_NE_STUB), set the file size (FINISH_DEBUG_HEADER) and put it
; in the stub's MZ header (EXE_LAST_PAGE_BYTES, EXE_PAGE_COUNT at file offset 2), then write the
; NE header (NE_HEADER, 40h bytes) at NE_HEADER_OFFSET.
WRITE_NE_HEADER:	mov	ax, word ptr ds:[START_IP]
	or	ax, word ptr ds:[START_CS]
	jne	@@1
	cmp	byte ptr ds:[OUTPUT_FILE_KIND], 3
	je	@@1
	xor	ax, ax
	push	ax
	mov	ax, M_NO_START_ADDRESS
	push	ax
	call	WARNING
@@1:	call	WRITE_NE_STUB
	mov	ax, word ptr ds:[HEADER_PARAGRAPHS]
	call	FINISH_DEBUG_HEADER
	mov	cx, 40h
	mov	si, NE_HEADER
	mov	ax, word ptr ds:[NE_HEADER_OFFSET]
	xor	dx, dx
	call	STORE_IMAGE
	ret
; BUILD_NE_SEGMENT_ENTRY: (NE output) build the NE segment-table entry (8 bytes at
; NE_SEG_FILE_SECTOR) of the frame at BX: its file place shifted by NE_ALIGNMENT_SHIFT, the
; length of its bytes in the image (place and length 0 when it starts past the image end), its
; size as the minimum allocation, and its flag word from GE_KIND, GE_RELOC_COUNT and GE_NE_FLAGS.
; Fatal "Segment alignment factor too small" when the place does not fit 16 bits, "Segment too
; large for segment table" when its bytes in the image pass 64K. Only caller
; WRITE_NE_SEGMENT_TABLE.
BUILD_NE_SEGMENT_ENTRY:	push	bp
	mov	bp, sp
	sub	sp, 0Ah
	push	ax
	push	bx
	push	cx
	push	dx
	push	di
	mov	ax, IMAGE_PAGE_SIZE/2
	mul	word ptr ds:[IMAGE_LAST_PAGE]
	add	ax, word ptr ds:[IMAGE_LAST_PAGE_BYTES]
	adc	dx, 0
	mov	word ptr [bp+NA_IMAGE_END_HIGH], dx
	mov	word ptr [bp+NA_IMAGE_END_LOW], ax
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	ax, word ptr es:[bx+GE_SIZE]
	mov	word ptr [bp+NA_FRAME_SIZE], ax
	mov	di, bx
	mov	ax, word ptr ds:[HEADER_PARAGRAPHS]
	xor	dx, dx
	add	ax, word ptr es:[di+GE_PARAGRAPH]
	adc	dl, byte ptr es:[di+GE_PARAGRAPH_HI]
	mov	cx, 4
@@1:	shl	ax, 1
	rcl	dx, 1
	loop	@@1
	mov	word ptr [bp+NA_FILE_POS_HIGH], dx
	mov	word ptr [bp+NA_FILE_POS_LOW], ax
	cmp	dx, word ptr [bp+NA_IMAGE_END_HIGH]
	ja	@@7
	jb	@@2
	cmp	ax, word ptr [bp+NA_IMAGE_END_LOW]
	jae	@@7
@@2:	add	ax, word ptr [bp+NA_FRAME_SIZE]
	adc	dx, 0
	cmp	dx, word ptr [bp+NA_IMAGE_END_HIGH]
	ja	@@8
	jb	@@3
	cmp	ax, word ptr [bp+NA_IMAGE_END_LOW]
	ja	@@8
@@3:	mov	ax, word ptr [bp+NA_FRAME_SIZE]
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax
	mov	word ptr ds:[NE_SEG_FILE_LENGTH], ax
	jmp	@@9
@@4:	jbe	@@5
	jmp	@@22
@@5:	or	ax, ax
	je	@@6
	jmp	@@22
@@6:	mov	word ptr ds:[NE_SEG_FILE_LENGTH], 0
	mov	ax, word ptr [bp+NA_FRAME_SIZE]
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax
	jmp	@@9
@@7:	mov	ax, 0
	mov	word ptr ds:[NE_SEG_FILE_SECTOR], ax
	mov	word ptr ds:[NE_SEG_FILE_LENGTH], ax
	mov	ax, word ptr [bp+NA_FRAME_SIZE]
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax
	jmp	@@11
@@8:	mov	dx, word ptr [bp+NA_IMAGE_END_HIGH]
	mov	ax, word ptr [bp+NA_IMAGE_END_LOW]
	sub	ax, word ptr [bp+NA_FILE_POS_LOW]
	sbb	dx, word ptr [bp+NA_FILE_POS_HIGH]
	cmp	dx, 1
	jae	@@4
	mov	word ptr ds:[NE_SEG_FILE_LENGTH], ax
	mov	ax, word ptr [bp+NA_FRAME_SIZE]
	mov	word ptr ds:[NE_SEG_MIN_ALLOC], ax
@@9:	mov	dx, word ptr [bp+NA_FILE_POS_HIGH]
	mov	ax, word ptr [bp+NA_FILE_POS_LOW]
	mov	cx, word ptr ds:[NE_ALIGNMENT_SHIFT]
@@10:	shr	dx, 1
	rcr	ax, 1
	loop	@@10
	or	dx, dx
	jne	@@21
	mov	word ptr ds:[NE_SEG_FILE_SECTOR], ax
@@11:	mov	dx, 0C00h
	cmp	byte ptr es:[di+GE_KIND], 4
	jne	@@12
	or	dx, 11h
@@12:	cmp	byte ptr es:[di+GE_KIND], 0
	jg	@@13
	or	dx, 1
@@13:	cmp	word ptr es:[di+GE_RELOC_COUNT], 0
	je	@@14
	or	dx, 100h
@@14:	test	byte ptr es:[di+GE_NE_FLAGS], 1
	je	@@15
	or	dx, 10h
@@15:	test	byte ptr es:[di+GE_NE_FLAGS], 2
	je	@@16
	or	dx, 20h
@@16:	test	byte ptr es:[di+GE_NE_FLAGS], 4
	je	@@17
	or	dx, 40h
@@17:	test	byte ptr es:[di+GE_NE_FLAGS], 8
	je	@@18
	or	dx, 80h
@@18:	test	byte ptr es:[di+GE_NE_FLAGS], 10h
	je	@@19
	or	dx, 1000h
@@19:	test	byte ptr es:[di+GE_NE_FLAGS], 20h
	je	@@20
	or	dx, 4
@@20:	mov	word ptr ds:[NE_SEG_FLAGS], dx
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	mov	sp, bp
	pop	bp
	ret
@@21:	xor	ax, ax
	push	ax
	mov	ax, M_ALIGNMENT_TOO_SMALL
	push	ax
	call	FATAL
@@22:	xor	ax, ax
	push	ax
	mov	ax, M_SEGMENT_TABLE_SIZE
	push	ax
	call	FATAL
; WRITE_NE_SEGMENT_TABLE: (NE output) the NE segment table, 8 bytes a segment, at the
; header's segment-table offset (from the header's place NE_HEADER_OFFSET).
WRITE_NE_SEGMENT_TABLE:	mov	ax, word ptr ds:[NE_HEADER_OFFSET]
	add	ax, word ptr ds:[NE_SEGMENT_TABLE_OFFSET]
	xor	bx, bx
@@1:	cmp	bx, word ptr ds:[GROUP_TABLE_END]
	jae	@@3
	LOADTAB	es, <GROUP_TABLE_SEG>
	push	ax
	mov	ax, word ptr es:[bx+GE_SIZE]
	or	ax, word ptr es:[bx+GE_SIZE_HI]
	pop	ax
	je	@@2
	call	BUILD_NE_SEGMENT_ENTRY
	mov	cx, 8
	mov	si, NE_SEG_FILE_SECTOR
	xor	dx, dx
	call	STORE_IMAGE
@@2:	add	bx, 14h
	jmp	@@1
@@3:	ret
; WRITE_NE_MODULE_REFS: the NE module-reference table, at
; its offset.
WRITE_NE_MODULE_REFS:	mov	cx, word ptr ds:[MODREF_TABLE_SIZE]
	jcxz	@@1
	push	ds
	push	si
	mov	ax, word ptr ds:[NE_HEADER_OFFSET]
	add	ax, word ptr ds:[NE_MODREF_TABLE_OFFSET]
	xor	dx, dx
	xor	si, si
	mov	bx, MODREF_TABLE_SIZE+2
	call	IMAGE_WRITE_FAR
	pop	si
	pop	ds
@@1:	ret
; WRITE_NE_IMPORTED_NAMES: the NE imported-names table (the names in the table IMPORT_NAMES_SEG), at
; its offset, after its first byte.
WRITE_NE_IMPORTED_NAMES:	xor	bx, bx
	mov	cx, word ptr ds:[NE_HEADER_OFFSET]
	add	cx, word ptr ds:[NE_IMPORT_NAMES_OFFSET]
	inc	cx
@@1:	cmp	bx, word ptr ds:[IMPORT_NAMES_END]
	jae	@@2
	LOADTAB	es, <IMPORT_NAMES_SEG>
	mov	si, word ptr es:[bx]
	push	bx
	xchg	ax, cx
	xor	dx, dx
	mov	bx, si
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	lea	bx, [bx+NAME_POOL_SEGMENTS]
	push	si
	and	si, 7
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+NAME_POOL_SEGMENTS>
	pop	si
	add	si, 2
	mov	cl, byte ptr es:[si]
	and	cx, 3Fh
	mov	byte ptr es:[si], cl
	inc	cx
	call	IMAGE_WRITE_FAR
	add	cx, ax
	pop	bx
	add	bx, 6
	jmp	@@1
@@2:	ret
; WRITE_NE_RELOC_COUNTS: for each frame with relocations, write its relocation count
; (GE_RELOC_COUNT, a word) into the image just after its bytes, at (HEADER_PARAGRAPHS +
; GE_PARAGRAPH) * 16 + GE_SIZE, where its NE relocation records start.
WRITE_NE_RELOC_COUNTS:	push	bx
	push	cx
	push	dx
	push	si
	push	di
	sub	si, si
@@1:	cmp	si, word ptr ds:[GROUP_TABLE_END]
	jae	@@3
	LOADTAB	es, <GROUP_TABLE_SEG>
	mov	ax, word ptr es:[si+GE_PARAGRAPH]
	mov	dl, byte ptr es:[si+GE_PARAGRAPH_HI]
	mov	dh, 0
	add	ax, word ptr ds:[HEADER_PARAGRAPHS]
	adc	dl, dh
	shl	ax, 1
	rcl	dx, 1
	shl	ax, 1
	rcl	dx, 1
	shl	ax, 1
	rcl	dx, 1
	shl	ax, 1
	rcl	dx, 1
	add	ax, word ptr es:[si+GE_SIZE]
	adc	dx, word ptr es:[si+GE_SIZE_HI]
	push	si
	mov	cx, 2
	cmp	word ptr es:[si+GE_RELOC_COUNT], 0
	je	@@2
	lea	si, [si+GE_RELOC_COUNT]
	mov	bx, GROUP_TABLE_SEG
	call	IMAGE_WRITE_FAR
@@2:	pop	si
	add	si, 14h
	jmp	@@1
@@3:	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	ret
; WRITE_NE_TABLES: the tables of a new executable, in file order.
WRITE_NE_TABLES:	call	WRITE_NE_HEADER
	call	WRITE_NE_SEGMENT_TABLE
	call	WRITE_RESIDENT_NAMES
	call	WRITE_NE_MODULE_REFS
	call	WRITE_NE_IMPORTED_NAMES
	call	PUT_ENTRY_TABLE
	call	WRITE_NONRESIDENT_NAMES
	call	WRITE_NE_RELOC_COUNTS
	ret
; NE_COUNT_IMPORT_RELOCS: count one relocation (GE_RELOC_COUNT) in the frame of each fixup that
; refers to an imported symbol (the import-reference pools IMPORT_REF_POOL_SEGS); a reference from a
; communal record (VIRDEF, IR_SEGMENT bit 0) is an error (M_VIRDEF_IMPORT). Then free the pools.
NE_COUNT_IMPORT_RELOCS:	push	si
	push	di
	xor	si, si
	push	si
	mov	bx, IMPORT_REF_POOL_SEGS-4
	jmp	@@5
@@1:	dec	bx
	LOADTAB	es, <COMMUNAL_LIST_SEG>
	cmp	word ptr es:[bx], -2
	jne	@@4
	mov	bx, word ptr es:[bx+CM_SEGMENT]
	jmp	@@3
@@2:	push	bx
	push	si
	and	si, 3
	shl	si, 1
	shl	si, 1
	shl	si, 1
	LOADSEG	es, <si+IMPORT_REF_POOL_SEGS>
	pop	si
	mov	di, word ptr es:[si+IR_SYMBOL]
	mov	bx, word ptr es:[si]
	push	di
	and	di, 3
	shl	di, 1
	shl	di, 1
	shl	di, 1
	LOADSEG	es, <di+SYMBOL_POOL_SEGS>
	pop	di
	test	byte ptr es:[di+SY_FLAGS], SYF_IMPORTED
	je	@@4
	test	bx, 1
	jne	@@1
@@3:	LOADTAB	es, <SEGMENT_TABLE_SEG>
	mov	bx, word ptr es:[bx]
	cmp	bx, -1
	je	@@4
	LOADTAB	es, <GROUP_TABLE_SEG>
	inc	word ptr es:[bx+GE_RELOC_COUNT]
@@4:	pop	bx
	add	si, 4
@@5:	cmp	si, word ptr [bx+PL_FREE]
	jb	@@2
	cmp	bx, IMPORT_REF_POOL_CURRENT+10
	ja	@@6
	add	bx, 8
	pop	si
	inc	si
	push	si
	jmp	@@5
@@6:	pop	si
	mov	di, IMPORT_REF_POOL_SEGS-4
	call	CLEAR_LIST_POOLS
	call	FREE_FOUR_POOLS
	pop	di
	pop	si
	ret
; DEFAULT_STUB: the DOS program a Windows executable gets when the .DEF file names none
; ("This program must be run under Microsoft Windows").
DEFAULT_STUB	db	'MZP', 0, 2, 0, 0, 0, 4, 0, 0Fh, 0, 0FFh, 0FFh, 0, 0, 0B8h, 0, 0, 0, 0, 0, 0, 0, '@', 0, 0BAh
	db	10h, 0, 0Eh, 1Fh, 0B4h, 9, 0CDh, '!', 0B8h, 1, 'L', 0CDh, '!', 90h, 90h
	db	'This program must be run under Microsoft Windows.', 0Dh, 0Ah, '$', 0BAh, 10h, 0, 0Eh, 1Fh, 0B4h
	db	9, 0CDh, '!', 0B8h, 1, 'L', 0CDh, '!', 90h, 90h, 'This program must be run under OS/2.', 0Dh
	db	0Ah, '$'
CODE_END
	end
