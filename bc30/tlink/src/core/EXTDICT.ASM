; EXTDICT.ASM: a library's extended dictionary: which modules need which, so that the library is not searched symbol by symbol.
	include	LINKER.INC


CODE_BEGIN
COMMON_SEGDEFS	db	1, 5, '(', 2, 6, 'H', 3, 7, 'H', 0, 0, 0, 0E0h, 5, '(', 0E1h, 6, 'H', 0, 0, 0, 0, 0, 0
DEFAULT_SEGMENT_NAMES	dw	NAME_TEXT, NAME_DATA
NAME_TEXT	db	'_TEXT'
NAME_DATA	db	'_DATA'
; FIND_EXTENDED_DICTIONARY: (LIBRARY_HEADER, unless NO_EXT_DICTIONARY) find, read and take in the
; library's extended dictionary: it lies from the end of the dictionary (at CX:DX, block count at SI)
; to the end of the file; the dictionary and it are read together into EXT_DICT_BUFFER, the 2BADh
; signature checked, READ_EXTENDED_DICTIONARY called and FL_FLAGS set to 1 (carry clear). Carry when
; there is none worth reading; after a failed seek or allocation it also seeks back to
; LIBRARY_SAVED_POS and sets NO_EXT_DICTIONARY, and after a failed read or a bad signature it first
; frees the buffer (RELEASE_BUFFER).
FIND_EXTENDED_DICTIONARY:	mov	word ptr ds:[DICTIONARY_POS], dx
	mov	word ptr ds:[DICTIONARY_POS+2], cx
	lodsw
	cmp	ax, 80h
	jae	@@2
	shl	ax, 1
	xchg	al, ah
	mov	word ptr ds:[DICTIONARY_SIZE], ax
	mov	word ptr ds:[EXT_DICT_OFFSET], ax
	add	dx, ax
	adc	cx, 0
	mov	ax, word ptr ds:[LIBRARY_FILE_SIZE]
	mov	bx, word ptr ds:[LIBRARY_FILE_SIZE+2]
	or	bx, bx
	jne	@@1
	cmp	ax, INPUT_BUFFER_SIZE
	jb	@@2
@@1:	sub	ax, dx
	sbb	bx, cx
	jne	@@2
	and	ax, ax
	je	@@2
	mov	word ptr ds:[EXT_DICT_SIZE], ax
	add	ax, word ptr ds:[DICTIONARY_SIZE]
	mov	word ptr ds:[EXT_DICT_READ_SIZE], ax
	jae	@@4
@@2:	stc
	ret
@@3:	mov	dx, word ptr ds:[LIBRARY_SAVED_POS]
	mov	cx, word ptr ds:[LIBRARY_SAVED_POS+2]
	mov	ax, 4200h
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]
	call	DOS_CALL
	mov	byte ptr ds:[NO_EXT_DICTIONARY], 1
	jmp	@@2
@@4:	mov	ax, word ptr ds:[INPUT_BUFFER_END]
	sub	ax, INPUT_BUFFER
	sub	dx, dx
	mov	word ptr ds:[LIBRARY_SAVED_POS], ax
	mov	word ptr ds:[LIBRARY_SAVED_POS+2], dx
	mov	ax, 4200h
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]
	mov	dx, word ptr ds:[DICTIONARY_POS]
	mov	cx, word ptr ds:[DICTIONARY_POS+2]
	call	DOS_CALL
	jb	@@3
	push	ds
	mov	ax, EXT_DICT_BUFFER
	push	ax
	push	word ptr ds:[EXT_DICT_READ_SIZE]
	cmp	byte ptr ds:[EXT_DICT_ALLOCATED], 1
	je	@@5
	call	far ptr NEWBLOCK
	jmp	@@6
@@5:	call	far ptr SETBLOCKSIZE
@@6:	and	ax, ax
	jne	@@3
	mov	byte ptr ds:[EXT_DICT_ALLOCATED], 1
	push	ds
	mov	ah, 3Fh
	mov	bx, word ptr ds:[INPUT_FILE_HANDLE]
	mov	cx, word ptr ds:[EXT_DICT_READ_SIZE]
	xor	dx, dx
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]
	call	DOS_CALL
	pop	ds
	jb	@@7
	cmp	ax, word ptr ds:[EXT_DICT_READ_SIZE]
	jne	@@7
	les	bx, dword ptr ds:[EXT_DICT_OFFSET]
	cmp	word ptr es:[bx], 2BADh
	jne	@@7
	call	READ_EXTENDED_DICTIONARY
	jb	@@7
	mov	di, word ptr ds:[CURRENT_LIBRARY_ENTRY]
	mov	byte ptr [di+FL_FLAGS], 1
	ret
@@7:	call	RELEASE_BUFFER
	jmp	@@3
; RELEASE_BUFFER: give back EXT_DICT_BUFFER when this module allocated it (EXT_DICT_ALLOCATED).
RELEASE_BUFFER:	cmp	byte ptr ds:[EXT_DICT_ALLOCATED], 1
	jne	@@1
	push	ds
	mov	ax, EXT_DICT_BUFFER
	push	ax
	xor	ax, ax
	push	ax
	call	far ptr SETBLOCKSIZE
@@1:	ret
; READ_PACKED_NUMBER: read a number of one to three bytes at SI (a set top bit means more
; bytes follow).
READ_PACKED_NUMBER:	lodsb
	cbw
	and	al, al
	js	@@1
	ret
@@1:	push	bx
	mov	bl, al
	lodsb
	mov	bh, al
	shl	bl, 1
	shr	bx, 1
	and	al, al
	jns	@@2
	lodsb
	and	bh, 3Fh
	ror	al, 1
	ror	al, 1
	or	bh, al
@@2:	mov	ax, bx
	pop	bx
	ret
; READ_EXTENDED_DICTIONARY: take in the extended dictionary just read (signed 2BADh): for each library
; module it lists, make the MODULE_ENTRY and declare the module's segments, groups, publics and
; externals (its pass 1 information), so that the library can be resolved without reading the
; modules. Always returns carry clear.
READ_EXTENDED_DICTIONARY:	push	ds
	pop	es
	mov	di, MODULE_NAME
	mov	cx, size MODULE_ENTRY
	mov	al, 0
	rep	stosb
	lds	si, dword ptr ds:[EXT_DICT_OFFSET]
	push	word ptr [si+2]
	add	si, 8
	lodsw
	mov	cx, ax
	lodsw
	mov	word ptr es:[XDICT_LNAME_TABLE], si
	mov	bx, si
	add	bx, ax
	push	bx
	jcxz	@@1
	mov	ah, 80h
	call	XDICT_HASH_NAMES
@@1:	pop	si
	lodsw
	mov	cx, ax
	lodsw
	mov	word ptr es:[XDICT_EXTERN_TABLE], si
	mov	bx, si
	add	bx, ax
	push	bx
	jcxz	@@2
	mov	ah, 0
	call	XDICT_HASH_NAMES
@@2:	pop	si
	pop	bp
@@3:	push	bp
	lodsw
	mov	cl, 40h
	call	XDICT_LOOKUP_NAME
	mov	word ptr es:[XDICT_MODULE_NAME], ax
	mov	di, MODULE_NAME
	mov	ax, bx
	stosw
	mov	ax, word ptr es:[SEGMENT_TABLE_END]
	stosw
	mov	ax, word ptr es:[EXTERN_TABLE_END]
	stosw
	mov	ax, word ptr es:[MODULE_GROUPS_END]
	stosw
	mov	ax, word ptr es:[DEBUG_SCOPE_TABLE_END]
	stosw
	mov	ax, 1
	stosw
	mov	ax, dx
	stosw
	lodsb
	cbw
	and	al, al
	jns	@@4
	sub	al, 80h
	mov	ah, al
	lodsb
@@4:	stosw
	xor	ax, ax
	stosb
	stosw
	dec	ax
	stosw
	inc	ax
	stosb
	stosw
	lodsw
	push	ax
	and	ax, 7
	je	@@5
	call	XDICT_ADD_SEGMENTS
@@5:	pop	ax
	shr	al, 1
	shr	al, 1
	shr	al, 1
	push	ax
	and	ax, 3
	je	@@6
	call	XDICT_ADD_GROUPS
@@6:	pop	ax
	mov	al, ah
	push	ax
	and	ax, 0Fh
	je	@@7
	call	XDICT_ADD_PUBLICS
@@7:	pop	ax
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	shr	ax, 1
	and	ax, 7
	je	@@8
	call	XDICT_ADD_EXTERNS
@@8:	push	si
	push	es
	pop	ds
	push	bx
	mov	bx, word ptr ds:[MODULE_LIST_CURRENT_POOL]
	les	di, dword ptr [bx+PL_FREE]
	add	di, 18h
	jae	@@9
	call	FAIL_TABLE_LIMIT
@@9:	cmp	di, word ptr [bx]
	jbe	@@10
	call	POOL_ALLOC_CHAIN
	pop	bx
	jae	@@11
	call	FAIL_TABLE_LIMIT
@@10:	xchg	word ptr [bx+PL_FREE], di
	pop	bx
@@11:	mov	si, MODULE_NAME
	mov	cx, 18h
	shr	cx, 1
	rep	movsw
	rcl	cx, 1
	rep	movsb
	push	ds
	pop	es
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]
	pop	si
	pop	bp
	dec	bp
	je	@@12
	jmp	@@3
@@12:	push	es
	pop	ds
	clc
	ret
; XDICT_HASH_NAMES: turn CX counted names at SI of the extended dictionary into name entries, in place.
XDICT_HASH_NAMES:	push	ds
	push	es
	pop	ds
	pop	es
	mov	di, si
	add	si, cx
	add	si, cx
@@1:	push	ax
	push	cx
	push	di
	mov	word ptr ds:[HASH_NAME_SEGMENT], es
	call	LOOKUP_COUNTED_NAME
	mov	es, word ptr ds:[EXT_DICT_BUFFER]
	pop	di
	mov	ax, bx
	stosw
	pop	cx
	pop	ax
	loop	@@1
	push	ds
	push	es
	pop	ds
	pop	es
	ret
; XDICT_LOOKUP_NAME: the name entry (BX) of the counted name at offset AX of the dictionary; a name with ! behind it
; loses its last character.
XDICT_LOOKUP_NAME:	push	si
	push	ds
	push	es
	pop	ds
	pop	es
	mov	si, ax
	push	si
	mov	bl, byte ptr es:[si]
	and	bx, 3Fh
	push	word ptr es:[bx+si+1]
	cmp	byte ptr es:[bx+si], 21h
	jne	@@1
	dec	byte ptr es:[si]
@@1:	mov	ah, cl
	and	byte ptr es:[si], 3Fh
	mov	word ptr ds:[HASH_NAME_SEGMENT], es
	call	LOOKUP_COUNTED_NAME
	push	ds
	pop	es
	pop	dx
	pop	ax
	pop	si
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]
	ret
; XDICT_READ_NAME_INDEX: read a name index at SI: E0h and up stands for a default segment name.
XDICT_READ_NAME_INDEX:	lodsb
	cbw
	cmp	al, 0E0h
	jae	XDICT_NAME_OF_INDEX
	dec	si
	lodsb
	cbw
	and	al, al
	jns	XDICT_NAME_OF_INDEX
	sub	al, 80h
	mov	ah, al
	lodsb
; XDICT_NAME_OF_INDEX: name entry BX of index AX; a negative one is the module's name with one of
; DEFAULT_SEGMENT_NAMES.
XDICT_NAME_OF_INDEX:	and	ax, ax
	js	@@1
	mov	bx, ax
	shl	bx, 1
	add	bx, word ptr es:[XDICT_LNAME_TABLE]
	mov	bx, word ptr [bx]
	ret
@@1:	push	si
	push	di
	mov	bl, al
	mov	si, word ptr es:[XDICT_MODULE_NAME]
	lodsb
	and	ax, 3Fh
	mov	cx, ax
	mov	di, XDICT_SEGMENT_NAME+1
	rep	movsb
	and	bx, 7
	shl	bx, 1
	mov	si, word ptr cs:DEFAULT_SEGMENT_NAMES[bx]
	push	cs
	pop	ds
	mov	cx, 5
	rep	movsb
	push	es
	pop	ds
	mov	si, XDICT_SEGMENT_NAME
	mov	ax, di
	sub	ax, si
	dec	ax
	mov	byte ptr [si], al
	mov	ah, 80h
	call	GET_NAME_DS
	push	ds
	pop	es
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]
	pop	di
	pop	si
	ret
; XDICT_ADD_SEGMENTS: the module's segments; the usual combinations are a number in COMMON_SEGDEFS.
XDICT_ADD_SEGMENTS:	cmp	ax, 7
	jb	@@1
	lodsb
	cbw
	and	al, al
	jns	@@1
	sub	al, 80h
	mov	ah, al
	lodsb
@@1:	push	ax
	mov	al, byte ptr [si]
	and	al, 0E0h
	cmp	al, 0C0h
	jne	@@2
	lodsb
	and	ax, 7
	mov	di, ax
	shl	ax, 1
	add	di, ax
	add	di, offset COMMON_SEGDEFS
	mov	al, byte ptr cs:[di+1]
	cbw
	call	XDICT_NAME_OF_INDEX
	push	bx
	mov	al, byte ptr cs:[di]
	cbw
	call	XDICT_NAME_OF_INDEX
	push	bx
	mov	al, byte ptr cs:[di+2]
	jmp	@@3
@@2:	call	XDICT_READ_NAME_INDEX
	push	bx
	call	XDICT_READ_NAME_INDEX
	push	bx
	lodsb
@@3:	push	ax
	and	al, 0E0h
	jne	@@4
	lodsw
	push	ax
@@4:	call	READ_PACKED_NUMBER
	push	ax
	push	es
	pop	ds
	call	ALLOCATE_SEGMENT
	mov	ax, word ptr ds:[MODULE_POOL_TOP]
	mov	word ptr es:[di+SD_MODULE], ax
	pop	word ptr es:[di+SD_LENGTH]
	pop	ax
	mov	byte ptr es:[di+SD_ACBP], al
	test	al, 0E0h
	jne	@@5
	mov	es, word ptr ds:[SEGMENT_TABLE_SEG]
	pop	word ptr es:[di+SG_FRAME]
@@5:	pop	bx
	pop	dx
	mov	es, word ptr ds:[SEGDEF_TABLE_SEG]
	call	NUMBER_NAME_AND_CLASS
	push	ds
	pop	es
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]
	pop	ax
	dec	ax
	je	@@6
	jmp	@@1
@@6:	ret
; XDICT_ADD_GROUPS: the module's groups.
XDICT_ADD_GROUPS:	cmp	ax, 3
	jb	@@1
	lodsb
	cbw
	and	al, al
	jns	@@1
	sub	al, 80h
	mov	ah, al
	lodsb
@@1:	xchg	ax, cx
@@2:	push	cx
	lodsw
	mov	cx, ax
	and	ax, 0Fh
	mov	bx, cx
	mov	cl, 4
	shr	bx, cl
	shl	bx, 1
	add	bx, word ptr es:[XDICT_LNAME_TABLE]
	mov	dx, word ptr [bx]
	push	es
	pop	ds
	mov	di, 4
	push	di
	mov	di, MODULE_GROUPS_END-2
	call	ALLOC_FROM_POOL
	jae	@@3
	call	FAIL_TABLE_LIMIT
@@3:	mov	word ptr es:[di], dx
	mov	cx, 0FFFFh
	jmp	@@6
@@4:	mov	es, word ptr ds:[EXT_DICT_BUFFER]
	sub	bx, bx
	add	bl, byte ptr es:[si]
	jge	@@5
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr es:[si]
@@5:	inc	si
	call	ADD_GROUP_SEGMENT
@@6:	dec	ax
	jge	@@4
	mov	es, word ptr ds:[MODULE_GROUPS_SEG]
	mov	word ptr es:[di+GD_FIRST_SEGMENT], cx
	push	ds
	pop	es
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]
	pop	cx
	loop	@@2
	ret
; XDICT_ADD_EXTERNS: the module's externals.
XDICT_ADD_EXTERNS:	cmp	ax, 7
	jb	@@1
	lodsb
	cbw
	and	al, al
	jns	@@1
	sub	al, 80h
	mov	ah, al
	lodsb
@@1:	mov	cx, ax
@@2:	push	cx
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@3
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@3:	inc	si
	and	bx, bx
	je	@@4
	dec	bx
	shl	bx, 1
	add	bx, word ptr es:[XDICT_EXTERN_TABLE]
	mov	bx, word ptr [bx]
	jmp	@@6
@@4:	lodsb
	cbw
	and	al, al
	jns	@@5
	sub	al, 80h
	mov	ah, al
	lodsb
@@5:	mov	cl, 0
	call	XDICT_LOOKUP_NAME
@@6:	push	es
	pop	ds
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]
	pop	bx
	mov	dl, 10h
	call	ADDEXTERN
	push	ds
	pop	es
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]
	pop	cx
	loop	@@2
	ret
; XDICT_ADD_PUBLICS: the module's publics, through DEF_PUBLIC.
XDICT_ADD_PUBLICS:	cmp	ax, 0Fh
	jb	@@1
	lodsb
	cbw
	and	al, al
	jns	@@1
	sub	al, 80h
	mov	ah, al
	lodsb
@@1:	push	ax
	lodsw
	mov	cl, 0
	call	XDICT_LOOKUP_NAME
	push	bx
	cmp	byte ptr [si], 80h
	sbb	si, -2
	sub	bx, bx
	add	bl, byte ptr [si]
	jge	@@2
	inc	si
	sub	bl, 80h
	mov	bh, bl
	mov	bl, byte ptr [si]
@@2:	inc	si
	mov	dl, 0
	or	bx, bx
	jne	@@3
	mov	dl, 2
	lodsw
@@3:	lodsw
	push	es
	pop	ds
	mov	byte ptr ds:[PUBLIC_FLAGS], dl
	mov	word ptr ds:[PUBLIC_OFFSET], ax
	mov	word ptr ds:[PUBLIC_OFFSET+2], 0
	test	dl, 2
	jne	@@4
	dec	bx
	xchg	ax, bx
	mov	ah, size SEGMENT_ENTRY
	mul	ah
	xchg	ax, bx
	add	bx, word ptr ds:[MODULE_SEGMENT_BASE]
@@4:	mov	word ptr ds:[PUBDEF_BASE_SEGMENT], bx
	pop	bx
	push	bx
	and	bx, 7
	shl	bx, 1
	shl	bx, 1
	shl	bx, 1
	mov	es, word ptr [bx+NAME_POOL_SEGMENTS]
	pop	bx
	call	DEF_PUBLIC
	push	ds
	pop	es
	mov	ds, word ptr ds:[EXT_DICT_BUFFER]
	pop	ax
	dec	ax
	jne	@@1
	ret
CODE_END
	end
