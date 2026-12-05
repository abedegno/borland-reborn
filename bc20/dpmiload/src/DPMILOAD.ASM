; DPMILOAD.ASM: the DPMI Loader 1.000 of Borland C++ 2.0 (DPMILOAD.EXE). It runs under a
; DPMI host and loads a protected-mode program linked by TLINK /2 (BCCX, TLINKX), loading its
; segments on demand through the segment-not-present exception (exc0bhandler), and hooks
; INT 21h (to catch the program's exit) and INT 2Fh. DPMILOAD.EXE keeps no symbols: the
; names are descriptive. The program is a TLINK /2 New Executable: the NE header is read at
; NE_HEADER, and each module's header block in memory keeps the NE header's fields at their
; NE offsets (segment count +1Ch, alignment shift +32h, ...) and the loader's own past +40h.
;
; It refers to __SEGTABLE__, so TLINK writes the segment table (FBOV) into the program.
; The two far jumps at int2fhook and int21hook hold the old vectors, saved through a data
; alias of the code segment (the [17Eh], [180h], [2C2h], [2C4h] below).

	.286
	locals
	extrn	__SEGTABLE__:far
_TEXT	segment byte public 'CODE'
_TEXT	ends
_DATA	segment byte public 'DATA'
_DATA	ends
_STACK	segment byte stack 'STACK'
_STACK	ends

_TEXT	segment byte public 'CODE'
	assume	cs:_TEXT,ds:_DATA
	db	13, 10, 45h, 58h, 43h, 45h, 50h, 54h, 49h, 4Fh, 4Eh, 31h, 31h, 48h, 41h, 4Eh
	db	44h, 4Ch, 45h, 52h, 3Ah, 45h, 72h, 72h, 6Fh, 72h, 20h, 77h, 68h, 69h, 6Ch, 65h
	db	20h, 6Ch, 6Fh, 61h, 64h, 69h, 6Eh, 67h, 20h, 73h, 65h, 67h, 6Dh, 65h, 6Eh, 74h
	db	24h
start:	int	3
	mov	ax, ds
	mov	es, ax
	mov	bx, _DATA
	mov	ds, bx
	mov	bx, ss
	mov	cx, sp
	shr	cx, 4
	inc	cx
	add	bx, cx
	sub	bx, ax
	mov	ax, 4A00h
	int	21h
	jae	@@1
	jmp	@@8
@@1:	call	dpmiinit
	jae	@@2
	jmp	@@7
@@2:	mov	word ptr DPMI_PROCESSOR, cx
	mov	word ptr DPMI_VERSION, dx
	mov	ax, 3
	int	31h
	jae	@@3
	jmp	@@7
@@3:	mov	word ptr ds:[0], ax
	push	es
	mov	bl, 11
	mov	cx, cs
	mov	dx, 0F6h
	mov	ax, 203h
	int	31h
	jae	@@4
	jmp	@@6
@@4:	push	ds
	mov	ax, 10
	mov	bx, cs
	int	31h
	jb	@@5
	mov	ds, ax
	mov	bl, 2Fh
	mov	ax, 204h
	int	31h
	jb	@@6
	mov	word ptr ds:[180h], cx
	mov	word ptr ds:[17Eh], dx
	mov	bl, 2Fh
	mov	cx, cs
	mov	dx, 178h
	mov	ax, 205h
	int	31h
	jb	@@5
	mov	ax, 204h
	mov	bl, 21h
	int	31h
	jb	@@5
	mov	word ptr ds:[2C4h], cx
	mov	word ptr ds:[2C2h], dx
	mov	ax, 1
	mov	bx, ds
	pop	ds
	int	31h
	jb	@@5
	jb	@@6
	mov	bl, 21h
	mov	cx, cs
	mov	dx, 2BCh
	mov	ax, 205h
	int	31h
	jb	@@6
	pop	es
	jmp	LOADER_MAIN
@@5:	pop	ds
@@6:	pop	es
@@7:	mov	dx, offset s_INITIAL_Error_in
	mov	ax, 900h
	int	21h
	mov	ax, 4C00h
	int	21h
@@8:	mov	dx, offset s_INITIAL_Shrink_Error
	mov	ax, 900h
	int	21h
	mov	ax, 4C00h
	int	21h
exc0bhandler:	push	bp
	mov	bp, sp
	push	ds
	push	es
	push	bx
	push	cx
	push	si
	push	di
	push	dx
	push	ax
	mov	bx, word ptr [bp+6]
	mov	ax, cs
	and	ax, 3
	or	bx, ax
	call	SELECTOR_ADDRESS
	jb	@@5
	test	word ptr es:[si+4], 4
	je	@@1
	call	EXC0B_FIX_CALL
	jb	@@2
	add	sp, 4
	jmp	@@4
@@1:	push	ds
	mov	ax, es
	mov	ds, ax
	mov	dx, 58h
	mov	ax, 3D00h
	int	21h
	pop	ds
	jb	@@5
	mov	word ptr es:[56h], ax
	mov	dx, word ptr es:[si]
	call	SECTOR_OFFSET
	mov	word ptr es:[si+1Ah], cx
	mov	word ptr es:[si+1Ch], dx
	call	LOAD_SEGMENT
	jb	@@5
	call	CALL_LIBRARY_INIT
	jae	@@3
	mov	ax, offset s_DLL_Initialization_E
@@2:	call	REPORT_ERROR
	add	sp, 12h
	mov	ax, 4C00h
	int	21h
@@3:	pop	ax
	pop	dx
@@4:	pop	di
	pop	si
	pop	cx
	pop	bx
	pop	es
	pop	ds
	pop	bp
	retf
@@5:	mov	dx, 0
	mov	ax, 900h
	int	21h
	pop	es
	pop	ds
	popa
	pop	bp
	mov	ax, 4C00h
	int	21h
int2fhook:	cmp	ax, 0FB42h
	je	@@1
	db	0EAh	; jmp far 0000:0000, patched at run time
	dd	0
@@1:	push	ds
	push	ax
	push	bx
	mov	bx, _DATA
	mov	ax, 2
	int	31h
	pop	bx
	jae	@@2
	jmp	INT2F_RETURN_POP
@@2:	mov	ds, ax
	pop	ax
	cmp	bx, 1
	jne	@@3
	mov	ax, 1
	mov	cx, word ptr ds:[0]
	mov	dx, word ptr DPMI_VERSION
	mov	es, word ptr DATA_SELECTOR
	mov	bx, word ptr MODULE_TABLE
	jmp	INT2F_RETURN
@@3:	cmp	bx, 2
	jne	@@5
	push	es
	mov	ax, si
	mov	bx, di
	call	ALLOC_SEGMENT_MEMORY
	pop	es
	jb	@@4
	jmp	INT2F_RETURN
@@4:	call	REPORT_ERROR
	sub	ax, ax
	jmp	INT2F_RETURN
@@5:	cmp	bx, 3
	jne	@@7
	push	di
	push	es
	mov	ax, ds
	mov	es, ax
	mov	ax, 500h
	mov	di, 6
	int	31h
	pop	es
	jb	@@6
	mov	dx, word ptr [di+2]
	mov	ax, word ptr [di]
	pop	di
	shr	dx, 1
	rcr	ax, 1
	shr	dx, 1
	rcr	ax, 1
	shr	dx, 1
	rcr	ax, 1
	shr	dx, 1
	rcr	ax, 1
	jmp	INT2F_RETURN
@@6:	mov	dx, offset s_INTERRUPT_2F_HOOKx
	mov	ax, 900h
	int	21h
	pop	di
	pop	ds
	iret
@@7:	cmp	bx, 4
	jne	@@9
	pop	ax
	push	ax
	push	es
	pusha
	call	LOAD_MODULE
	jb	@@8
	popa
	mov	cx, es
	pop	es
	mov	ax, 0FB42h
	jmp	INT2F_RETURN
@@8:	call	REPORT_ERROR
	popa
	pop	es
	mov	ax, 0FB42h
	xor	cx, cx
	jmp	INT2F_RETURN
@@9:	cmp	bx, 5
	jne	@@11
	pop	ax
	push	ax
	push	es
	push	si
	push	ds
	mov	ds, ax
	mov	si, dx
	mov	es, cx
	call	FIND_RESIDENT_NAME
	pop	ds
	jb	@@10
	push	bx
	call	FIND_ENTRY
	mov	dx, bx
	pop	bx
	pop	si
	pop	es
	pop	ds
	push	ax
	mov	ax, 0FB42h
	jmp	INT2F_RETURN
@@10:	pop	si
	pop	es
	mov	dx, 0FFFFh
	mov	ax, 0FB42h
	jmp	INT2F_RETURN
@@11:	cmp	bx, 6
	jne	@@12
	push	es
	push	bx
	mov	ax, dx
	mov	es, cx
	call	FIND_ENTRY
	mov	dx, bx
	pop	bx
	pop	es
	pop	ds
	push	ax
	mov	ax, 0FB42h
	jmp	INT2F_RETURN
@@12:	cmp	bx, 7
	jne	@@13
	push	es
	mov	es, cx
	pusha
	call	CALL_WEP
	call	UNLOAD_SEGMENTS
	popa
	pop	es
	jmp	INT2F_RETURN
@@13:	cmp	bx, 8
	jne	@@15
	push	ax
	push	dx
	mov	ax, dx
	mov	dx, cx
	call	FREE_SEGMENT_MEMORY
	pop	dx
	pop	ax
	jb	@@14
	jmp	INT2F_RETURN
@@14:	call	REPORT_ERROR
	sub	dx, dx
	jmp	INT2F_RETURN
@@15:	jmp	INT2F_REPORT
INT2F_RETURN:	pop	ds
	iret
INT2F_RETURN_POP:	pop	ax
	pop	ds
	iret
INT2F_REPORT:	pusha
	mov	dx, offset s_INTERRUPT_2F_HOOK
	mov	ax, 900h
	int	21h
	popa
	jmp	short INT2F_RETURN
int21hook:	cmp	ah, 4Ch
	je	INT21_EXIT
INT21_CHAIN:	db	0EAh	; jmp far 0000:0000, patched at run time
	dd	0
INT21_EXIT:	push	ds
	push	es
	pusha
	mov	bx, _DATA
	mov	ax, 2
	int	31h
	jb	@@1
	mov	ds, ax
	call	CALL_ALL_WEPS
@@1:	mov	bl, 2Fh
	mov	cx, word ptr cs:[180h]
	mov	dx, word ptr cs:[17Eh]
	mov	ax, 205h
	int	31h
	mov	bl, 21h
	mov	cx, word ptr cs:[2C4h]
	mov	dx, word ptr cs:[2C2h]
	mov	ax, 205h
	int	31h
	popa
	pop	es
	pop	ds
	jmp	short INT21_CHAIN
LOADER_MAIN:	mov	word ptr PSP_SEGMENT, es
	mov	dx, offset s_DPMI_Loader_Version
	mov	ax, 900h
	int	21h
	mov	word ptr DATA_SELECTOR, ds
	mov	ax, 477h
	mov	word ptr MODULE_TABLE, ax
	mov	word ptr MODULE_TABLE_END, ax
	call	PARSE_COMMAND_LINE
	jb	@@2
	call	LOAD_MODULE
	jb	@@2
	push	es
	call	SET_COMMAND_TAIL
	pop	es
	mov	ax, word ptr es:[16h]
	call	SEGMENT_HANDLE
	mov	word ptr es:[16h], ax
	call	RESOLVE_ENTRY_SEGMENTS
	jb	@@1
	push	ds
	mov	ds, ax
	pop	ds
	cli
	mov	ss, ax
	mov	sp, bx
	sti
@@1:	mov	ax, word ptr es:[16h]
	push	ax
	mov	ax, word ptr es:[14h]
	push	ax
	mov	ax, word ptr PSP_SEGMENT
	mov	ds, ax
	mov	es, ax
	retf
	sub	ax, ax
@@2:	call	REPORT_ERROR
	mov	dx, offset s_Error_loading_proces
	mov	ax, 900h
	int	21h
	mov	ax, 4C00h
	int	21h
ADD_MODULE:	mov	si, word ptr MODULE_TABLE_END
	mov	word ptr [si], es
	inc	word ptr MODULE_TABLE_END
	inc	word ptr MODULE_TABLE_END
	inc	word ptr MODULE_COUNT
	ret
PARSE_COMMAND_LINE:	mov	es, word ptr PSP_SEGMENT
	mov	si, 81h
	mov	di, 418h
	sub	cx, cx
	mov	cl, byte ptr es:[80h]
	cmp	cx, 0
	je	@@7
@@1:	mov	al, byte ptr es:[si]
	cmp	al, 20h
	jne	@@3
	inc	si
	dec	cx
	cmp	cx, 0
	je	@@7
	jmp	short @@1
@@3:	mov	al, byte ptr es:[si]
	cmp	al, 20h
	je	@@4
	cmp	al, 2Eh
	jne	@@2
	inc	word ptr NAME_FOUND
@@2:	mov	byte ptr [di], al
	inc	di
	inc	si
	loop	@@3
@@4:	cmp	word ptr NAME_FOUND, 0
	jne	@@5
	mov	byte ptr [di], 2Eh
	inc	di
	mov	byte ptr [di], 65h
	inc	di
	mov	byte ptr [di], 78h
	inc	di
	mov	byte ptr [di], 65h
	inc	di
@@5:	mov	byte ptr [di], 0
	cmp	cx, 0
	je	@@6
	mov	word ptr ARGS_START, si
	mov	word ptr ARGS_LENGTH, cx
@@6:	mov	ax, ds
	mov	dx, 418h
	clc
	ret
@@7:	mov	ax, offset s_Missing_filename
	stc
	ret
SET_COMMAND_TAIL:	mov	es, word ptr PSP_SEGMENT
	mov	si, word ptr ARGS_START
	mov	di, 81h
	mov	cx, word ptr ARGS_LENGTH
	push	ds
	mov	ax, es
	mov	ds, ax
	mov	byte ptr es:[80h], cl
	cmp	cx, 0
	je	@@1
	rep movsb
	mov	byte ptr [di], 13
@@1:	pop	ds
	ret
RESOLVE_ENTRY_SEGMENTS:	mov	ax, word ptr es:[1Ah]
	test	ax, ax
	je	@@3
	push	ax
	call	SEGMENT_HANDLE
	mov	word ptr es:[1Ah], ax
	pop	ax
	mov	bx, word ptr es:[18h]
	test	bx, bx
	jne	@@2
	call	SEGMENT_SIZE
	mov	bx, word ptr es:[12h]
	test	bx, bx
	jne	@@1
	mov	bx, 13E8h
@@1:	add	bx, ax
@@2:	mov	ax, word ptr es:[1Ah]
	clc
	ret
@@3:	stc
	ret
LOAD_MODULE:	push	ax
	push	dx
	push	ds
	mov	ds, ax
	mov	ax, 3D00h
	int	21h
	pop	ds
	jae	@@1
	jmp	@@6
@@1:	mov	bx, ax
	push	bx
	call	@@8
	pop	bx
	jae	@@2
	jmp	@@5
@@2:	push	bx
	call	@@9
	pop	bx
	jb	@@5
	push	bx
	call	@@12
	pop	bx
	jb	@@5
	call	ADD_MODULE
	mov	word ptr es:[56h], bx
	mov	ax, word ptr MODULE_NUMBER
	mov	word ptr es:[43h], ax
	pop	dx
	pop	ax
	mov	byte ptr es:[42h], 0
	mov	byte ptr es:[45h], 0
	mov	word ptr es:[40h], ds
	call	@@16
	call	@@19
	call	@@20
	jb	@@4
	call	@@24
	jb	@@4
	call	@@30
	jb	@@4
	call	LOAD_REFERENCED_MODULES
	jb	@@4
	call	SETUP_SEGMENTS
	jb	@@4
	call	CALL_LIBRARY_INIT
	jae	@@3
	mov	bx, word ptr es:[56h]
	mov	word ptr es:[56h], 0FFFFh
	mov	ax, 3E00h
	int	21h
	mov	ax, offset s_DLL_Initialization_E
	stc
	ret
@@3:	mov	bx, word ptr es:[56h]
	mov	word ptr es:[56h], 0FFFFh
	mov	ax, 3E00h
	int	21h
	jb	@@7
@@4:	ret
@@5:	pop	dx
	pop	dx
	ret
@@6:	pop	ax
	pop	ax
@@7:	sub	ax, ax
	stc
	ret
@@8:	mov	cx, 2A8h
	mov	dx, 170h
	mov	ax, 3F00h
	int	21h
	ret
@@9:	push	bx
	mov	cx, word ptr MZ_NEW_HEADER_HIGH
	mov	dx, word ptr MZ_NEW_HEADER
	mov	word ptr NE_FILE_OFFSET, dx
	mov	ax, 4200h
	int	21h
	pop	bx
	jb	@@10
	mov	cx, 40h
	mov	dx, 0F0h
	mov	ax, 3F00h
	int	21h
	jb	@@10
	mov	ax, word ptr NE_HEADER
	cmp	ax, 454Eh
	jne	@@11
	clc
@@10:	ret
@@11:	mov	ax, offset s_Invalid_format_tlink
	stc
	ret
@@12:	mov	bx, word ptr NE_SEGMENT_COUNT
	cmp	bx, 0
	je	@@13
	mov	ax, word ptr NE_SEGMENT_COUNT
	mov	bx, 1Eh
	mul	bl
	mov	dx, word ptr NE_FILE_OFFSET
	add	dx, word ptr NE_RESOURCE_TABLE
	mov	cx, word ptr NE_NONRESIDENT_OFFSET
	sub	cx, dx
	add	cx, word ptr NE_NONRESIDENT_SIZE
	add	cx, 80h
	add	cx, ax
	mov	word ptr MODULE_BLOCK_SIZE, cx
	push	cx
	mov	bx, 1
	call	ALLOC_DESCRIPTORS
	pop	cx
	jb	@@14
	mov	si, ax
	mov	di, bx
	mov	ax, 0FB42h
	mov	bx, 2
	int	2Fh
	cmp	ax, 0
	je	@@15
	call	MARK_PRESENT
	mov	es, ax
	clc
	ret
@@13:	mov	ax, offset s_JLOADER_CheckSegTabl
	stc
	ret
@@14:	mov	ax, offset s_Cannot_allocate_LDT
	stc
	ret
@@15:	mov	ax, offset s_Cannot_allocate_requ
	stc
	ret
@@16:	push	ds
	mov	ds, ax
	mov	si, dx
	mov	di, 58h
@@17:	mov	al, byte ptr [si]
	cmp	al, 0
	je	@@18
	mov	byte ptr es:[di], al
	inc	si
	inc	di
	jmp	short @@17
@@18:	mov	byte ptr es:[di], 0
	pop	ds
	ret
@@19:	mov	si, 0F0h
	sub	di, di
	mov	cx, 40h
	shr	cx, 1
	rep movsw
	mov	word ptr es:[46h], 0
	mov	word ptr es:[48h], 80h
	ret
@@20:	cmp	word ptr NE_SEGMENT_COUNT, 0
	je	@@22
	mov	bx, word ptr es:[56h]
	sub	cx, cx
	mov	dx, word ptr NE_FILE_OFFSET
	add	dx, word ptr es:[22h]
	adc	cx, cx
	mov	ax, 4200h
	int	21h
	jb	@@21
	mov	ax, word ptr NE_SEGMENT_COUNT
	mov	bx, 8
	mul	bl
	cmp	ax, 2A8h
	jg	@@23
	mov	cx, ax
	mov	bx, word ptr es:[56h]
	mov	dx, 170h
	mov	ax, 3F00h
	int	21h
	jb	@@21
	ret
@@21:	sub	ax, ax
	stc
	ret
@@22:	mov	ax, offset s_JLOADER_CheckSegTabl
	stc
	ret
@@23:	mov	ax, offset s_Cannot_load_EXE
	stc
	ret
@@24:	mov	di, word ptr es:[48h]
	mov	si, 170h
	mov	bx, word ptr es:[1Ch]
@@27:	push	bx
	mov	bx, word ptr [si+4]
	call	ALLOC_DESCRIPTORS
	jae	@@25
	jmp	@@29
@@25:	mov	dx, word ptr [si]
	mov	word ptr es:[di], dx
	mov	dx, word ptr [si+2]
	mov	word ptr es:[di+2], dx
	mov	dx, word ptr [si+4]
	mov	word ptr es:[di+4], dx
	mov	dx, word ptr [si+6]
	mov	word ptr es:[di+6], dx
	mov	word ptr es:[di+10], ax
	mov	word ptr es:[di+12], bx
	mov	word ptr es:[di+8], cx
	test	byte ptr es:[di+4], 4
	je	@@26
	push	si
	push	di
	pop	si
	call	ALLOC_SEGMENT_2F
	pop	si
	jb	@@29
@@26:	add	si, 8
	add	di, 1Eh
	pop	bx
	dec	bx
	je	@@28
	jmp	short @@27
@@28:	mov	ax, word ptr es:[1Ch]
	mov	bx, 1Eh
	mul	bl
	sub	di, word ptr es:[48h]
	cmp	ax, di
	jne	@@29
	add	di, word ptr es:[48h]
	mov	word ptr es:[4Ah], di
	clc
	ret
@@29:	stc
	ret
@@30:	mov	di, word ptr es:[4Ah]
	call	READ_RESOURCE_TABLE
	jb	@@31
	mov	word ptr es:[4Ch], di
	call	READ_RESIDENT_NAMES
	jb	@@31
	mov	word ptr es:[4Eh], di
	call	READ_MODULE_REFS
	jb	@@31
	mov	word ptr es:[50h], di
	call	READ_IMPORTED_NAMES
	jb	@@31
	mov	word ptr es:[52h], di
	call	READ_ENTRY_TABLE
	jb	@@31
	mov	word ptr es:[54h], di
	call	READ_NONRESIDENT_NAMES
	jb	@@31
	cmp	di, word ptr MODULE_BLOCK_SIZE
	jne	@@32
	clc
@@31:	ret
@@32:	mov	ax, offset s_JLOADER_Inconsistent
	stc
	ret
REPORT_ERROR:	cmp	ax, 0
	je	@@1
	mov	dx, ax
	jmp	@@2
@@1:	mov	ax, 5900h
	mov	bx, 0
	int	21h
	mov	di, 0A9Fh
	call	@@3
	mov	di, 0AB1h
	sub	ax, ax
	mov	al, bh
	call	@@3
	mov	di, 0AC8h
	sub	ax, ax
	mov	al, bl
	call	@@3
	mov	di, 0AD4h
	sub	ax, ax
	mov	al, ch
	call	@@3
	mov	dx, offset s_DOS_V3_30
@@2:	mov	ax, 900h
	int	21h
	ret
@@3:	cmp	ax, 10
	jge	@@4
	add	ax, 30h
	mov	word ptr [di], ax
	ret
@@4:	mov	word ptr [di], 3939h
	ret
ALLOC_DESCRIPTORS:	test	bx, 1
	jne	@@4
	test	bx, 4
	je	@@1
	mov	cx, 3
	jmp	@@2
@@1:	mov	cx, 2
@@2:	mov	ax, 0
	int	31h
	jb	@@5
	mov	cx, 0FFFFh
	test	bx, 4
	je	@@3
	push	ax
	call	@@7
	jb	@@6
	pop	cx
	add	ax, word ptr ds:[0]
@@3:	push	ax
	call	@@7
	jb	@@6
	add	ax, word ptr ds:[0]
	call	@@8
	jb	@@6
	mov	bx, ax
	pop	ax
	clc
	ret
@@4:	mov	cx, 1
	mov	ax, 0
	int	31h
	jb	@@5
	push	ax
	call	@@8
	jb	@@6
	pop	bx
	clc
	ret
@@5:	mov	ax, offset s_DPMIALLOC_AllocateLD
	stc
	ret
@@6:	add	sp, 2
	mov	ax, offset s_DPMIALLOC_AllocateLDx
	stc
	ret
@@7:	push	cx
	push	ax
	mov	bx, ax
	mov	cx, word ptr CODE_RIGHTS
	mov	ax, cs
	and	ax, 3
	shl	ax, 5
	or	cx, ax
	mov	ax, 9
	int	31h
	pop	ax
	pop	cx
	ret
@@8:	push	cx
	push	ax
	mov	bx, ax
	mov	cx, word ptr DATA_RIGHTS
	mov	ax, cs
	and	ax, 3
	shl	ax, 5
	or	cx, ax
	mov	ax, 9
	int	31h
	pop	ax
	pop	cx
	ret
ALLOC_SEGMENT_MEMORY:	push	ax
	push	bx
	sub	bx, bx
	mov	word ptr MEMORY_SIZE_HIGH, bx
	mov	word ptr MEMORY_SIZE, cx
	test	dx, 4
	jne	@@1
	mov	ax, 501h
	int	31h
	jb	@@3
	mov	word ptr MEMORY_HANDLE_HIGH, bx
	mov	word ptr MEMORY_HANDLE, cx
	pop	bx
	pop	ax
	push	si
	push	di
	call	SET_SEGMENT_DESCRIPTORS
	pop	di
	pop	si
	jb	@@2
	mov	cx, word ptr MEMORY_HANDLE_HIGH
	mov	dx, word ptr MEMORY_HANDLE
	clc
	ret
@@1:	mov	ax, 100h
	mov	bx, cx
	shr	bx, 4
	inc	bx
	int	31h
	jb	@@3
	mov	cx, ax
	mov	di, dx
	mov	bx, 4
	mul	bx
	mov	word ptr MEMORY_HANDLE_HIGH, dx
	mov	word ptr MEMORY_HANDLE, ax
	pop	bx
	pop	ax
	push	cx
	push	di
	call	SET_SEGMENT_DESCRIPTORS
	pop	dx
	pop	cx
	jb	@@2
	mov	si, 0FFFFh
	mov	di, si
	clc
@@2:	ret
@@3:	add	sp, 4
	mov	ax, offset s_xxxALLOC_AllocateMem
	stc
	ret
FREE_SEGMENT_MEMORY:	test	dx, 4
	jne	@@1
	mov	ax, 502h
	int	31h
	jb	@@2
	ret
@@1:	mov	dx, ax
	mov	ax, 101h
	int	31h
	jb	@@2
	ret
@@2:	mov	ax, offset s_xxxALLOC_DeallocateM
	stc
	ret
SET_SEGMENT_DESCRIPTORS:	push	bx
	push	ax
	mov	cx, word ptr MEMORY_HANDLE_HIGH
	mov	dx, word ptr MEMORY_HANDLE
	mov	bx, ax
	mov	ax, 7
	int	31h
	pop	bx
	jb	@@3
	mov	cx, word ptr MEMORY_SIZE_HIGH
	mov	dx, word ptr MEMORY_SIZE
	mov	ax, 8
	push	bx
	int	31h
	pop	bx
	jb	@@2
	mov	ax, bx
	pop	bx
	cmp	ax, bx
	je	@@1
	mov	cx, word ptr MEMORY_HANDLE_HIGH
	mov	dx, word ptr MEMORY_HANDLE
	push	ax
	push	bx
	mov	ax, 7
	int	31h
	pop	bx
	jb	@@3
	mov	cx, word ptr MEMORY_SIZE_HIGH
	mov	dx, word ptr MEMORY_SIZE
	mov	ax, 8
	push	bx
	int	31h
	pop	bx
	jb	@@2
	pop	ax
@@1:	clc
	ret
@@2:	mov	ax, offset s_DPMIALLOC_SetupLDT_S
	jmp	@@4
@@3:	mov	ax, offset s_DPMIALLOC_SetupLDT_Sx
@@4:	add	sp, 2
	stc
	ret
dpmiinit:	mov	ax, 1687h
	int	2Fh
	cmp	ax, 0
	jne	@@2
	mov	word ptr DPMI_ENTRY_SEGMENT, es
	mov	word ptr DPMI_ENTRY, di
	test	si, si
	je	@@1
	push	bx
	push	cx
	push	dx
	mov	bx, si
	mov	ax, 4800h
	int	21h
	pop	dx
	pop	cx
	pop	bx
	jb	@@3
	mov	es, ax
@@1:	xor	ax, ax
	call	dword ptr DPMI_ENTRY
	jb	@@4
	ret
@@2:	mov	dx, offset s_Error_getting_protec
	mov	ax, 900h
	int	21h
	stc
	ret
@@3:	mov	dx, offset s_Error_allocating_mem
	mov	ax, 900h
	int	21h
	stc
	ret
@@4:	mov	dx, offset s_Error_switching_to
	mov	ax, 900h
	int	21h
	stc
	ret
	db	13, 10, 44h, 50h, 4Dh, 49h, 4Ch, 44h, 54h, 3Ah, 47h, 65h, 74h, 53h, 65h, 67h
	db	6Dh, 65h, 6Eh, 74h, 49h, 6Eh, 66h, 6Fh, 3Ah, 44h, 50h, 4Dh, 49h, 47h, 65h, 74h
	db	41h, 64h, 64h, 72h, 65h, 73h, 73h, 20h, 46h, 61h, 69h, 6Ch, 65h, 64h, 24h
MARK_PRESENT:	mov	word ptr SELECTOR_1, ax
	mov	word ptr SELECTOR_2, bx
	push	es
	push	si
	mov	bx, ax
	mov	ax, ds
	mov	es, ax
	mov	di, 0B70h
	mov	ax, 11
	int	31h
	jb	GET_DESCRIPTOR_FAILED
	mov	cx, word ptr DESCRIPTOR_ACCESS
	or	cx, 80h
	mov	bx, word ptr SELECTOR_1
	mov	ax, 9
	int	31h
	jb	SET_DESCRIPTOR_FAILED
	mov	bx, word ptr SELECTOR_2
	cmp	bx, word ptr SELECTOR_1
	je	@@1
	mov	ax, ds
	mov	es, ax
	mov	di, 0B70h
	mov	ax, 11
	int	31h
	jb	GET_DESCRIPTOR_FAILED
	mov	cx, word ptr DESCRIPTOR_ACCESS
	or	cx, 80h
	mov	ax, 9
	mov	bx, word ptr SELECTOR_2
	int	31h
	jb	SET_DESCRIPTOR_FAILED
@@1:	pop	si
	pop	es
	mov	ax, word ptr SELECTOR_1
	mov	bx, word ptr SELECTOR_2
	clc
	ret
GET_DESCRIPTOR_FAILED:	mov	ax, offset s_DPMISETP_Cannot_get
	jmp	DESCRIPTOR_FAILED
SET_DESCRIPTOR_FAILED:	mov	ax, offset s_DPMISETP_Cannot_set
DESCRIPTOR_FAILED:	pop	si
	pop	es
	stc
	ret
TOGGLE_PRESENT:	mov	word ptr SELECTOR_1, ax
	mov	word ptr SELECTOR_2, bx
	push	es
	push	si
	mov	bx, ax
	mov	ax, ds
	mov	es, ax
	mov	di, 0B70h
	mov	ax, 11
	int	31h
	jb	GET_DESCRIPTOR_FAILED
	mov	cx, word ptr DESCRIPTOR_ACCESS
	xor	cx, 80h
	mov	bx, word ptr SELECTOR_1
	mov	ax, 9
	int	31h
	jb	SET_DESCRIPTOR_FAILED
	mov	bx, word ptr SELECTOR_2
	cmp	bx, word ptr SELECTOR_1
	je	@@1
	mov	ax, ds
	mov	es, ax
	mov	di, 0B70h
	mov	ax, 11
	int	31h
	jb	GET_DESCRIPTOR_FAILED
	mov	cx, word ptr DESCRIPTOR_ACCESS
	xor	cx, 80h
	mov	ax, 9
	mov	bx, word ptr SELECTOR_2
	int	31h
	jb	SET_DESCRIPTOR_FAILED
@@1:	pop	si
	pop	es
	mov	ax, word ptr SELECTOR_1
	mov	bx, word ptr SELECTOR_2
	clc
	ret
SET_SELECTOR_BASE:	push	bx
	mov	cx, es
	mov	dx, si
	mov	ax, 7
	int	31h
	pop	bx
	jb	@@1
	ret
@@1:	mov	ax, offset s_DPMILDT_SaveSegmentI
	stc
	ret
SELECTOR_ADDRESS:	mov	ax, 6
	push	bx
	int	31h
	pop	bx
	jae	@@1
	jmp	@@2
@@1:	mov	es, cx
	mov	si, dx
	mov	ds, word ptr es:[40h]
	clc
	ret
@@2:	mov	dx, 8E2h
	mov	ax, 900h
	int	21h
	mov	ax, offset s_DPMILDT_GetSegmentIn
	stc
	ret
LOAD_SEGMENT:	test	byte ptr es:[si+4], 4
	jne	@@1
	call	ALLOC_SEGMENT_2F
	jae	@@1
	jmp	@@5
@@1:	cmp	word ptr es:[si+2], 0
	je	@@3
	mov	bx, word ptr es:[56h]
	mov	cx, word ptr es:[si+1Ah]
	mov	dx, word ptr es:[si+1Ch]
	mov	ax, 4200h
	int	21h
	jb	@@4
	mov	cx, word ptr es:[si+2]
	mov	bx, word ptr es:[56h]
	mov	dx, word ptr es:[si+12]
	test	byte ptr es:[si+4], 4
	je	@@2
	mov	dx, word ptr es:[si+12h]
@@2:	push	ds
	mov	ds, dx
	sub	dx, dx
	mov	ax, 3F00h
	int	21h
	pop	ds
	jb	@@4
	call	CLEAR_SEGMENT_TAIL
	mov	ax, word ptr es:[si+4]
	and	ax, 100h
	je	@@3
	push	si
	mov	bx, word ptr es:[56h]
	call	APPLY_RELOCATIONS
	pop	si
	jb	@@5
@@3:	inc	byte ptr es:[45h]
	clc
	ret
@@4:	sub	ax, ax
	stc
	ret
@@5:	pop	si
	pop	di
	ret
ALLOC_SEGMENT_2F:	push	di
	push	si
	push	es
	mov	dx, word ptr es:[si+4]
	mov	cx, word ptr es:[si+6]
	mov	di, word ptr es:[si+12]
	mov	si, word ptr es:[si+10]
	mov	ax, 0FB42h
	mov	bx, 2
	int	2Fh
	pop	es
	cmp	ax, 0
	je	@@3
	push	si
	push	bp
	mov	bp, sp
	mov	si, word ptr [bp+4]
	test	word ptr es:[si+4], 4
	je	@@1
	mov	word ptr es:[si+14h], cx
	mov	word ptr es:[si+12h], dx
	mov	word ptr es:[si+14], 0FFFFh
	mov	word ptr es:[si+10h], 0FFFFh
	mov	word ptr es:[si+16h], 0FFFFh
	mov	word ptr es:[si+18h], 0FFFFh
	jmp	@@2
@@1:	mov	word ptr es:[si+14], cx
	mov	word ptr es:[si+10h], dx
	mov	cx, word ptr [bp+2]
	mov	word ptr es:[si+16h], cx
	mov	word ptr es:[si+18h], di
	mov	word ptr es:[si+14h], 0FFFFh
	mov	word ptr es:[si+12h], 0FFFFh
@@2:	pop	bp
	add	sp, 4
	call	MARK_PRESENT
	pop	di
	ret
@@3:	pop	si
	pop	di
	ret
	sub	ax, ax
	mov	cx, word ptr es:[32h]
@@4:	shl	dx, 1
	rcl	ax, 1
	loop	@@4
	mov	cx, ax
	ret
CLEAR_SEGMENT_TAIL:	mov	cx, word ptr es:[si+6]
	sub	cx, word ptr es:[si+2]
	je	@@3
	push	es
	push	si
	mov	di, word ptr es:[si+2]
	mov	es, word ptr es:[si+12]
	sub	ax, ax
	clc
	shr	cx, 1
	je	@@1
	rep stosw
	jae	@@2
@@1:	stosb
@@2:	pop	si
	pop	es
@@3:	ret
SETUP_SEGMENTS:	mov	bx, word ptr es:[1Ch]
	cmp	bx, 0
	jne	@@1
	jmp	@@9
@@1:	mov	si, 80h
@@6:	push	bx
	mov	dx, word ptr es:[si]
	call	SECTOR_OFFSET
	mov	word ptr es:[si+1Ah], cx
	mov	word ptr es:[si+1Ch], dx
	test	word ptr es:[si+4], 4
	je	@@5
	test	word ptr es:[si+4], 1
	jne	@@2
	mov	bx, word ptr es:[si+8]
	call	SET_SELECTOR_BASE
	jmp	@@2
@@5:	test	word ptr es:[si+4], 40h
	je	@@3
@@2:	call	LOAD_SEGMENT
	jb	@@10
	jmp	@@4
@@3:	mov	bx, word ptr es:[si+10]
	call	SET_SELECTOR_BASE
	jb	@@8
@@4:	add	si, 1Eh
	pop	bx
	dec	bx
	je	@@7
	jmp	short @@6
@@7:	clc
@@8:	ret
@@9:	mov	ax, offset s_JLOADER_CheckSegTabl
	stc
	ret
@@10:	mov	ax, offset s_JLOADER_Error_while
	stc
	ret
SECTOR_OFFSET:	sub	ax, ax
	mov	cx, word ptr es:[32h]
@@1:	shl	dx, 1
	rcl	ax, 1
	loop	@@1
	mov	cx, ax
	ret
UNLOAD_SEGMENTS:	xor	cx, cx
	mov	cl, byte ptr es:[45h]
	cmp	cx, 0
	je	@@2
	mov	si, word ptr es:[48h]
@@1:	push	cx
	call	@@3
	pop	cx
	add	si, 1Eh
	loop	@@1
@@2:	clc
	ret
@@3:	mov	ax, word ptr es:[si+10]
	mov	bx, word ptr es:[si+12]
	call	TOGGLE_PRESENT
	jb	@@4
	push	dx
	push	cx
	push	di
	push	ax
	push	bx
	push	si
	mov	dx, word ptr es:[si+12h]
	mov	cx, word ptr es:[si+4]
	mov	di, word ptr es:[si+18h]
	mov	ax, word ptr es:[si+16h]
	mov	word ptr es:[si+18h], 0FFFFh
	mov	word ptr es:[si+16h], 0FFFFh
	mov	word ptr es:[si+14], 0FFFFh
	mov	word ptr es:[si+10h], 0FFFh
	mov	word ptr es:[si+12h], 0FFFFh
	mov	word ptr es:[si+14h], 0FFFFh
	mov	si, ax
	mov	ax, 0FB42h
	mov	bx, 8
	int	2Fh
	pop	si
	pop	bx
	pop	ax
	pop	di
	pop	cx
	cmp	dx, 0
	je	@@5
	pop	dx
@@4:	ret
@@5:	pop	dx
	mov	ax, offset s_xxxALLOC_DeallocateM
	stc
	ret
SEGMENT_HANDLE:	dec	ax
	push	bx
	mov	bx, 1Eh
	imul	bl
	mov	bl, byte ptr es:[si+4]
	push	si
	mov	si, ax
	add	si, 80h
	mov	ax, word ptr es:[si+10]
	test	byte ptr es:[si+4], 4
	je	@@2
	test	byte ptr es:[si+4], 1
	jne	@@1
	mov	ax, word ptr es:[si+8]
	jmp	@@2
@@1:	mov	ax, word ptr es:[si+12h]
	test	bl, 4
	je	@@2
	mov	ax, word ptr es:[si+14h]
@@2:	pop	si
	pop	bx
	ret
	dec	ax
	push	bx
	mov	bx, 1Eh
	imul	bl
	pop	bx
	push	si
	mov	si, ax
	add	si, 80h
	mov	ax, word ptr es:[si+12]
	test	byte ptr es:[si+4], 4
	je	@@3
	mov	ax, word ptr es:[si+12h]
@@3:	pop	si
	ret
SEGMENT_SIZE:	dec	ax
	push	bx
	mov	bx, 1Eh
	imul	bl
	pop	bx
	push	si
	mov	si, ax
	add	si, 80h
	mov	ax, word ptr es:[si+6]
	pop	si
	ret
APPLY_RELOCATIONS:	mov	word ptr RELOCATION_FILE, bx
	mov	cx, 2
	mov	dx, 1238h
	mov	ax, 3F00h
	int	21h
	jb	@@4
	mov	cx, word ptr RELOCATION_COUNT
	cmp	cx, 0
	je	@@3
	mov	ax, 0F90h
	add	ax, 2A8h
	mov	word ptr RELOCATION_POINTER, ax
@@1:	push	cx
	call	@@5
	jb	@@4
	call	@@8
	pop	cx
	jb	@@2
	loop	@@1
	clc
@@2:	ret
@@3:	stc
	ret
@@4:	pop	cx
	ret
@@5:	mov	di, word ptr RELOCATION_POINTER
	add	di, 8
	mov	dx, 0F90h
	add	dx, 2A8h
	cmp	di, dx
	jl	@@6
	mov	bx, word ptr RELOCATION_FILE
	mov	cx, 2A8h
	mov	dx, 0F90h
	mov	ax, 3F00h
	int	21h
	jb	@@7
	mov	di, 0F90h
@@6:	mov	word ptr RELOCATION_POINTER, di
	clc
@@7:	ret
@@8:	mov	cl, byte ptr [di+1]
	and	cl, 3
	cmp	cl, 0
	jne	@@9
	jmp	@@17
@@9:	cmp	cl, 1
	jne	@@10
	jmp	@@13
@@10:	cmp	cl, 2
	jne	@@11
	jmp	@@15
@@11:	cmp	cl, 3
	je	@@12
	mov	ax, offset s_RELOCATE_FixIt_Inval
	stc
	ret
@@12:	mov	bx, word ptr [di+4]
	dec	bx
	shl	bx, 1
	add	bx, 1240h
	mov	dx, word ptr [bx]
	jmp	@@19
@@13:	push	es
	push	si
	mov	ax, word ptr [di+4]
	add	ax, word ptr es:[43h]
	shl	ax, 1
	mov	si, word ptr MODULE_TABLE_PTR
	add	si, ax
	mov	es, word ptr [si]
	mov	ax, word ptr [di+6]
	call	FIND_ENTRY
	jb	@@14
	mov	dx, ax
	mov	cx, bx
	pop	si
	pop	es
	jmp	@@19
@@14:	pop	si
	pop	es
	ret
@@15:	push	es
	push	si
	mov	si, word ptr es:[50h]
	add	si, word ptr [di+6]
	inc	si
	mov	ax, word ptr [di+4]
	add	ax, word ptr es:[43h]
	shl	ax, 1
	push	di
	mov	di, word ptr MODULE_TABLE_PTR
	add	di, ax
	push	ds
	mov	ax, es
	mov	es, word ptr [di]
	mov	ds, ax
	call	FIND_RESIDENT_NAME
	pop	ds
	pop	di
	jb	@@16
	call	FIND_ENTRY
	mov	dx, ax
	mov	cx, bx
	pop	si
	pop	es
	jmp	@@19
@@16:	pop	si
	pop	es
	mov	ax, offset s_RELOCATE_FixIt_Unabl
	stc
	ret
@@17:	mov	ax, word ptr [di+4]
	cmp	ax, 0FFh
	jne	@@18
	mov	ax, word ptr [di+6]
	call	FIND_ENTRY
	mov	dx, ax
	mov	cx, bx
	jmp	@@19
@@18:	call	SEGMENT_HANDLE
	mov	dx, ax
	mov	cx, word ptr [di+6]
@@19:	mov	ax, word ptr es:[si+12]
	test	byte ptr es:[si+4], 4
	je	@@20
	mov	ax, word ptr es:[si+12h]
@@20:	mov	bx, word ptr [di+2]
	push	di
	push	ds
	test	byte ptr [di+1], 4
	je	@@22
	cmp	byte ptr [di], 3
	je	@@21
	mov	ds, ax
	add	word ptr [bx], dx
	jmp	@@26
@@21:	mov	ds, ax
	add	word ptr [bx+2], dx
	add	word ptr [bx], cx
	jmp	@@26
@@22:	cmp	byte ptr [di], 3
	je	@@24
	mov	ds, ax
@@23:	mov	di, word ptr [bx]
	mov	word ptr [bx], dx
	cmp	di, -1
	je	@@26
	mov	bx, di
	jmp	short @@23
@@24:	mov	ds, ax
@@25:	mov	di, word ptr [bx]
	mov	word ptr [bx+2], dx
	mov	word ptr [bx], cx
	cmp	di, -1
	je	@@26
	mov	bx, di
	jmp	short @@25
@@26:	pop	ds
	pop	di
	clc
	ret
READ_RESOURCE_TABLE:	mov	cx, word ptr es:[26h]
	cmp	cx, word ptr es:[24h]
	je	@@1
	mov	bx, word ptr es:[56h]
	sub	cx, cx
	mov	dx, word ptr NE_FILE_OFFSET
	add	dx, word ptr es:[24h]
	adc	cx, cx
	mov	ax, 4200h
	int	21h
	jb	@@2
	mov	bx, word ptr es:[56h]
	mov	cx, word ptr es:[26h]
	sub	cx, word ptr es:[24h]
	mov	dx, di
	push	ds
	mov	ax, es
	mov	ds, ax
	mov	ax, 3F00h
	int	21h
	pop	ds
	jb	@@2
	add	di, cx
@@1:	clc
	ret
@@2:	ret
READ_RESIDENT_NAMES:	mov	cx, word ptr es:[28h]
	cmp	cx, word ptr es:[26h]
	je	@@1
	mov	bx, word ptr es:[56h]
	sub	cx, cx
	mov	dx, word ptr NE_FILE_OFFSET
	add	dx, word ptr es:[26h]
	adc	cx, cx
	mov	ax, 4200h
	int	21h
	jb	@@2
	mov	bx, word ptr es:[56h]
	mov	cx, word ptr es:[28h]
	sub	cx, word ptr es:[26h]
	mov	dx, di
	push	ds
	mov	ax, es
	mov	ds, ax
	mov	ax, 3F00h
	int	21h
	pop	ds
	jb	@@2
	add	di, cx
@@1:	clc
	ret
@@2:	stc
	ret
READ_MODULE_REFS:	mov	cx, word ptr es:[2Ah]
	cmp	cx, word ptr es:[28h]
	je	@@1
	mov	bx, word ptr es:[56h]
	sub	cx, cx
	mov	dx, word ptr NE_FILE_OFFSET
	add	dx, word ptr es:[28h]
	adc	cx, cx
	mov	ax, 4200h
	int	21h
	jb	@@2
	mov	bx, word ptr es:[56h]
	mov	cx, word ptr es:[2Ah]
	sub	cx, word ptr es:[28h]
	mov	dx, di
	push	ds
	mov	ax, es
	mov	ds, ax
	mov	ax, 3F00h
	int	21h
	pop	ds
	jb	@@2
	add	di, cx
@@1:	clc
	ret
@@2:	stc
	ret
READ_IMPORTED_NAMES:	mov	bx, word ptr es:[56h]
	sub	cx, cx
	mov	dx, word ptr NE_FILE_OFFSET
	add	dx, word ptr es:[2Ah]
	adc	cx, cx
	cmp	dx, word ptr es:[2Ch]
	jne	@@1
	cmp	cx, word ptr es:[2Eh]
	je	@@2
@@1:	mov	ax, 4200h
	int	21h
	jb	@@3
	mov	bx, word ptr es:[56h]
	mov	cx, word ptr es:[4]
	sub	cx, word ptr es:[2Ah]
	mov	dx, di
	push	ds
	mov	ax, es
	mov	ds, ax
	mov	ax, 3F00h
	int	21h
	pop	ds
	jb	@@3
	add	di, cx
@@2:	clc
	ret
@@3:	stc
	ret
READ_NONRESIDENT_NAMES:	mov	cx, word ptr es:[20h]
	cmp	cx, 0
	je	@@1
	mov	bx, word ptr es:[56h]
	mov	cx, word ptr es:[2Eh]
	mov	dx, word ptr es:[2Ch]
	mov	ax, 4200h
	int	21h
	jb	@@2
	mov	bx, word ptr es:[56h]
	mov	cx, word ptr es:[20h]
	mov	dx, di
	push	ds
	mov	ax, es
	mov	ds, ax
	mov	ax, 3F00h
	int	21h
	pop	ds
	jb	@@2
	add	di, cx
@@1:	clc
	ret
@@2:	stc
	ret
READ_ENTRY_TABLE:	mov	cx, word ptr es:[6]
	cmp	cx, 0
	je	@@1
	mov	bx, word ptr es:[56h]
	sub	cx, cx
	mov	dx, word ptr NE_FILE_OFFSET
	add	dx, word ptr es:[4]
	adc	cx, cx
	mov	ax, 4200h
	int	21h
	jb	@@2
	mov	bx, word ptr es:[56h]
	mov	cx, word ptr es:[6]
	mov	dx, di
	push	ds
	mov	ax, es
	mov	ds, ax
	mov	ax, 3F00h
	int	21h
	pop	ds
	jb	@@2
	add	di, cx
@@1:	clc
	ret
@@2:	stc
	ret
CALL_LIBRARY_INIT:	test	word ptr es:[12], 8000h
	je	@@1
	cmp	byte ptr es:[42h], 0
	jne	@@1
	cmp	byte ptr es:[45h], 0
	je	@@1
	mov	ax, word ptr es:[16h]
	cmp	ax, 0
	je	@@1
	push	ds
	push	es
	push	si
	call	SEGMENT_HANDLE
	inc	byte ptr es:[42h]
	push	ax
	push	word ptr es:[14h]
	mov	bp, sp
	call	dword ptr [bp]
	add	sp, 4
	pop	si
	pop	es
	pop	ds
	cmp	ax, 1
	jne	@@2
@@1:	clc
	ret
@@2:	pusha
	mov	byte ptr es:[42h], 0
	call	@@5
	mov	di, 127Eh
	mov	si, 58h
@@3:	mov	al, byte ptr es:[si]
	cmp	al, 0
	je	@@4
	mov	byte ptr [di], al
	inc	si
	inc	di
	jmp	short @@3
@@4:	mov	byte ptr [di], 24h
	mov	ax, offset s_Error_code
	call	REPORT_ERROR
	popa
	mov	ax, offset s_DLL_Initialization_E
	stc
	ret
@@5:	pusha
	mov	word ptr LIBRARY_INIT_RESULT, ax
	mov	di, 1279h
	mov	cx, 4
@@7:	mov	ax, word ptr LIBRARY_INIT_RESULT
	and	ax, 15
	add	ax, 30h
	cmp	ax, 39h
	jle	@@6
	add	ax, 7
@@6:	mov	dx, ax
	mov	byte ptr [di+3], dl
	shr	word ptr LIBRARY_INIT_RESULT, 4
	dec	di
	loop	@@7
	popa
	ret
LOAD_REFERENCED_MODULES:	mov	cx, word ptr es:[2Ah]
	sub	cx, word ptr es:[28h]
	cmp	cx, 0
	je	@@3
	shr	cx, 1
	mov	si, word ptr es:[4Eh]
	inc	word ptr MODULE_NUMBER
@@2:	push	cx
	push	si
	mov	ax, word ptr es:[si]
	mov	si, word ptr es:[50h]
	add	si, ax
	sub	cx, cx
	mov	cl, byte ptr es:[si]
	inc	si
	mov	di, 418h
@@1:	mov	al, byte ptr es:[si]
	mov	byte ptr [di], al
	inc	di
	inc	si
	loop	@@1
	mov	si, 1263h
	mov	cx, 5
	push	es
	mov	ax, ds
	mov	es, ax
	rep movsb
	pop	es
	push	es
	mov	ax, ds
	mov	dx, 418h
	call	LOAD_MODULE
	pop	es
	jb	@@4
	pop	si
	inc	si
	inc	si
	pop	cx
	loop	@@2
	dec	word ptr MODULE_NUMBER
@@3:	clc
	ret
@@4:	pop	si
	pop	cx
	stc
	ret
CALL_ALL_WEPS:	mov	cx, word ptr MODULE_COUNT
	cmp	cx, 0
	je	@@3
	mov	si, word ptr MODULE_TABLE_PTR_2
@@2:	mov	es, word ptr [si]
	test	word ptr es:[12], 8000h
	je	@@1
	call	CALL_WEP
@@1:	inc	si
	inc	si
	loop	@@2
@@3:	clc
	ret
CALL_WEP:	cmp	byte ptr es:[42h], 0
	je	@@2
	push	si
	push	cx
	mov	si, offset s_WEP_DLL
	call	FIND_RESIDENT_NAME
	jb	@@1
	call	FIND_ENTRY
	push	es
	push	ds
	push	ax
	push	bx
	mov	bp, sp
	call	dword ptr [bp]
	add	sp, 4
	pop	ds
	pop	es
	mov	byte ptr es:[42h], 0
@@1:	pop	cx
	pop	si
@@2:	ret
FIND_RESIDENT_NAME:	push	di
	push	cx
	mov	di, word ptr es:[4Ch]
@@1:	push	si
	sub	cx, cx
	mov	cl, byte ptr es:[di]
	cmp	cx, 0
	je	@@3
	inc	di
	repe cmpsb
	je	@@2
	add	di, cx
	add	di, 2
	pop	si
	jmp	short @@1
@@2:	mov	ax, word ptr es:[di]
	pop	si
	pop	cx
	pop	di
	clc
	ret
@@3:	pop	si
	pop	cx
	pop	di
	stc
	ret
FIND_ENTRY:	push	cx
	push	dx
	push	si
	push	di
	and	ax, 0FFh
	cmp	ax, 0
	je	@@5
	mov	si, word ptr es:[52h]
	mov	dx, 1
	xor	cx, cx
@@2:	mov	cl, byte ptr es:[si]
	cmp	cx, 0
	je	@@5
	inc	si
	mov	di, si
	inc	si
	mov	bx, 3
	cmp	byte ptr es:[di], 0FFh
	jne	@@1
	add	bx, 3
@@1:	cmp	ax, dx
	je	@@3
	add	si, bx
	inc	dx
	loop	@@1
	jmp	short @@2
@@3:	xor	ax, ax
	mov	al, byte ptr es:[di]
	mov	bx, word ptr es:[si+1]
	cmp	al, 0FFh
	jne	@@4
	mov	al, byte ptr es:[si+3]
	mov	bx, word ptr es:[si+4]
@@4:	call	SEGMENT_HANDLE
	pop	di
	pop	si
	pop	dx
	pop	cx
	clc
	ret
@@5:	pop	di
	pop	si
	pop	dx
	pop	cx
	mov	bx, 0FFFFh
	mov	ax, offset s_EXETABLES_ConvertOrd
	stc
	ret
EXC0B_FIX_CALL:	mov	ax, word ptr es:[si+14h]
	push	es
	push	di
	push	si
	push	ds
	push	ds
	pop	es
	mov	di, 12B0h
	mov	word ptr es:[di+2Ch], ax
	lds	si, dword ptr [bp+8]
	cmp	byte ptr [si], 9Ah
	jne	EXC0B_NOT_CALL
	pop	ds
	pop	si
	push	bp
	mov	ax, ss
	mov	bx, word ptr [bp+10h]
	mov	bp, word ptr [bp+14]
	mov	ss, bx
	mov	cx, word ptr [bp]
	mov	bx, word ptr [bp+2]
	mov	ss, ax
	pop	bp
	push	cx
	call	SELECTOR_PARAGRAPH
	pop	cx
	jb	EXC0B_NO_SEGMENT
	push	bx
	push	cx
	mov	cx, 2
	xor	bx, bx
	mov	ax, 301h
	int	31h
	jb	EXC0B_BAD_SEGMENT
	add	sp, 4
	mov	ax, word ptr es:[di+1Ch]
	mov	dx, word ptr es:[di+14h]
	add	word ptr [bp+8], 5
	clc
EXC0B_RETURN:	pop	di
	pop	es
	ret
EXC0B_NO_SEGMENT:	mov	ax, offset s_EXCEPTION_11_HANDLER
	stc
	jmp	short EXC0B_RETURN
EXC0B_BAD_SEGMENT:	mov	ax, offset s_EXCEPTION_11_HANDLERx
	add	sp, 4
	stc
	jmp	short EXC0B_RETURN
EXC0B_NOT_CALL:	mov	ax, offset s_EXCEPTION_11_HANDER
	stc
	jmp	short EXC0B_RETURN
SELECTOR_PARAGRAPH:	mov	ax, 6
	int	31h
	jb	@@1
	mov	ax, dx
	mov	dx, cx
	mov	bx, 10h
	div	bx
	cmp	dx, 0
	jne	@@1
	mov	bx, ax
	clc
@@1:	ret
_TEXT	ends

_DATA	segment byte public 'DATA'
	assume	cs:_DATA,ds:_DATA
	db	0, 0
DPMI_PROCESSOR	db	0, 0
DPMI_VERSION	db	50 dup (0)
s_INITIAL_Error_in	db	13, 10, 'INITIAL: Error in loader initialization -- loading process terminated$'
s_INTERRUPT_2F_HOOK	db	13, 10, 'INTERRUPT_2F_HOOK: Invalid request code$'
s_INTERRUPT_2F_HOOKx	db	13, 10, 'INTERRUPT_2F_HOOK: Get Available Memory Error$'
s_INITIAL_Shrink_Error	db	13, 10, 'INITIAL: Shrink Error$'
NE_HEADER	db	28 dup (0)
NE_SEGMENT_COUNT	db	0, 0, 0, 0
NE_NONRESIDENT_SIZE	db	0, 0, 0, 0
NE_RESOURCE_TABLE	db	8 dup (0)
NE_NONRESIDENT_OFFSET	db	144 dup (0)
MZ_NEW_HEADER	db	0, 0
MZ_NEW_HEADER_HIGH	db	658 dup (0)
NE_FILE_OFFSET	db	0, 0
PSP_SEGMENT	db	0, 0
DATA_SELECTOR	db	0, 0
MODULE_TABLE	db	0, 0
MODULE_BLOCK_SIZE	db	0, 0
ARGS_START	db	0, 0
ARGS_LENGTH	db	0, 0
NAME_FOUND	db	0, 0
s_Error_loading_proces	db	13, 10, 'Error: loading process aborted', 13, 10, '$'
MODULE_COUNT	db	0, 0
MODULE_TABLE_END	db	82 dup (0)
s_DPMI_Loader_Version	db	13, 10, 'DPMI Loader Version 1.000 Copyright (c) 1991 Borland International', 13, 10, '$'
	db	20h, 24h, 2Ah, 24h, 2Ah, 24h, 2Ah, 5, 2, 0, 0
s_DPMI_LOADER	db	'DPMI LOADER', 0, 0
s_EXCEPTION_11_HANDLER	db	13, 10, 'EXCEPTION_11_HANDLER:PMtoRMCallTHUNK:ConvertDOSSelectorToDOSSegmentAddressError$'
s_EXCEPTION_11_HANDLERx	db	13, 10, 'EXCEPTION_11_HANDLER:PMtoRMCallTHUNK:DPMICallRealModeProcedureError$'
s_EXCEPTION_11_HANDER	db	13, 10, 'EXCEPTION_11_HANDER:PMtoRMCallTHUNK:InvalidTHUNKInstruction$'
s_EXETABLES_ConvertOrd	db	13, 10, 'EXETABLES:ConvertOrdNumToSelectorOffset:InvalidOrdinalNumber$'
s_xxxALLOC_AllocateMem	db	13, 10, 'xxxALLOC:AllocateMemory:MemoryAllocationError$'
s_xxxALLOC_DeallocateM	db	13, 10, 'xxxALLOC:DeallocateMemory:MemoryDeallocationError$'
s_DPMIALLOC_AllocateLD	db	13, 10, 'DPMIALLOC:AllocateLDT:GetLDTError$'
s_DPMIALLOC_AllocateLDx	db	13, 10, 'DPMIALLOC:AllocateLDT:SetLDTAccessError$'
s_DPMIALLOC_SetupLDT_S	db	13, 10, 'DPMIALLOC:SetupLDT:SetLDTLimitError$'
s_DPMIALLOC_SetupLDT_Sx	db	13, 10, 'DPMIALLOC:SetupLDT:SetLDTAddressError$'
s_DLL_Initialization_E	db	' -- DLL Initialization Error$'
s_RELOCATE_FixIt_Reloc	db	13, 10, 'RELOCATE:FixIt:Relocatable code has zero relocations$'
s_RELOCATE_FixIt_Unabl	db	13, 10, 'RELOCATE:FixIt:Unable to find imported name in resident name table$'
s_RELOCATE_FixIt_Inval	db	13, 10, 'RELOCATE:FixIt:Invalid Fix Up Type in relocation table$'
s_DPMILDT_SaveSegmentI	db	13, 10, 'DPMILDT:SaveSegmentInfo:Failed to set segment base address$'
s_DPMILDT_SaveSegmentIx	db	13, 10, 'DPMILDT:SaveSegmentInfo:Failed to set segment limit$'
s_DPMILDT_GetSegmentIn	db	13, 10, 'DPMILDT:GetSegmentInfo:Failed to get segment base address$'
s_Invalid_format_tlink	db	13, 10, 'Invalid format -- tlink with /2 option', 13, 10, '$'
s_Cannot_load_EXE	db	13, 10, 'Cannot load EXE file with more than 85 segments', 13, 10, '$'
s_JLOADER_CheckSegTabl	db	13, 10, 'JLOADER:CheckSegTableSpace: 0 segments in EXE file', 13, 10, '$'
s_Cannot_allocate_requ	db	13, 10, 'Cannot allocate required memory', 13, 10, '$'
s_Cannot_allocate_LDT	db	13, 10, 'Cannot allocate LDT', 13, 10, '$'
s_Missing_filename	db	13, 10, 'Missing filename', 13, 10, '$'
s_DPMISETP_Cannot_get	db	13, 10, 'DPMISETP: Cannot get descriptor', 13, 10, '$'
s_DPMISETP_Cannot_set	db	13, 10, 'DPMISETP: Cannot set descriptor access rights', 13, 10, '$'
s_JLOADER_Error_while	db	13, 10, 'JLOADER: Error while loading segment', 13, 10, '$'
s_JLOADER_Inconsistent	db	13, 10, 'JLOADER: Inconsistent Module Table size', 13, 10, '$'
s_DOS_V3_30	db	13, 10, 'DOS V3.30 Error (pp 6-42 thru 6-46/Technical Ref Manual', 13, 10, '  Extended Error Code ', 0, 0
s_Error_Class	db	13, 10, '  Error Class ', 0, 0
s_Suggested_Action	db	13, 10, '  Suggested Action ', 0, 0
s_Locus	db	13, 10, '  Locus ', 0
	db	0, 13, 10, 24h, 0, 0, 0, 0, 0, 0, 0
MEMORY_SIZE_HIGH	db	0, 0
MEMORY_SIZE	db	0, 0
MEMORY_HANDLE_HIGH	db	0, 0
MEMORY_HANDLE	db	0, 0
DATA_RIGHTS	db	12h, 0
CODE_RIGHTS	db	1Ah, 0
DPMI_ENTRY	db	0, 0
DPMI_ENTRY_SEGMENT	db	0, 0
s_Error_getting_protec	db	13, 10, 'Error getting protected mode entry point$'
s_Error_allocating_mem	db	13, 10, 'Error allocating memory for DOS extender$'
s_Error_switching_to	db	13, 10, 'Error switching to protected mode$'
	db	11 dup (0)
DESCRIPTOR_ACCESS	db	0, 0, 0
SELECTOR_1	db	0, 0
SELECTOR_2	db	822 dup (0)
s_LOADMODULE_DemandLoa	db	13, 10, 'LOADMODULE:DemandLoad Segment$'
s_LOADMODULE_Begin_Loa	db	13, 10, 'LOADMODULE:Begin Loading$'
s_LOADMODULE_Segment	db	13, 10, 'LOADMODULE:Segment ', 0
	db	0, 24h
	db	821 dup (0)
RELOCATION_COUNT	db	0, 0
RELOCATION_POINTER	db	0, 0
RELOCATION_FILE	db	0, 0
MODULE_TABLE_PTR	db	77h, 4, 32h, 0FEh, 32h, 6, 32h, 14, 32h, 16h, 32h, 5Ch, 3Dh, 0A2h, 0, 40h
	db	0, 80h, 0, 0C0h
	db	14 dup (0)
s_WEP_DLL	db	'WEP.DLL', 0
MODULE_TABLE_PTR_2	db	77h, 4
MODULE_NUMBER	db	0, 0
s_Error_code	db	13, 10, 'Error code:', 0
	db	0, 0, 0, 20h
	db	40 dup (0)
LIBRARY_INIT_RESULT	db	60 dup (0)
_DATA	ends

_STACK	segment byte stack 'STACK'
	assume	cs:_STACK,ds:_DATA
	db	320h dup (?)
_STACK	ends
	end	start
