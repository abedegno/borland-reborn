; M00_06: image 0521Dh..05BB5h of BCCX.OVY, in the resident code segment (F00940,
; selector 3Fh, offsets 48DDh..5275h).  Hand-written assembly.
;
; This is bcc's OVRMGR (../../../../bcc/src/overlay/OVRMGR.ASM), Borland's overlay
; manager (VROOMM), rebuilt for protected mode: overlay code lives in blocks of the
; far heap whose handles are selectors, so the manager works with selectors and
; linear addresses instead of paragraphs, reads through a scratch selector whose base
; it moves, and keeps a selector's descriptor locked while it writes code through it.
; The heap tells it when to load, discard or move an overlay (OVR_HEAP_EVENT), and a
; jump to a discarded overlay's code faults as "segment not present" (M00_05's
; NOT_PRESENT_HANDLER).  Names and data: OVRDATA.INC.
;
;   0521D  RH_DOS_DUP             DOS dup handle
;   0522F  __OVRGROUP, HEAP_PROGRAM_DS, PATH_PREFIX, PROGRAM_LOAD_SEGMENT
;   0523A  __OVRINIT              open the overlay file, find FBOV, set up
;   0537F  OVR_TOGGLE_TRAP        swap the INT 3Fh vector, open/close the file
;   053D4  OVR_SHUTDOWN
;   053EC  OVR_OPEN_BY_NAME, 053F8 OVR_OPEN_IN_EXE_DIR, 05438 OVR_OPEN_ALONG_PATH,
;   05495  OVR_COPY_NAME_AND_OPEN, 054BB OVR_READ_HEADER
;   054C9  OVR_INIT_SEGMENTS      a heap block and trap stubs for each overlay
;   055CF  OVR_READ_AT_OFFSET     read a range of overlays to a linear address
;   05667  __OvrPrepare           fix up a loaded overlay, patch its entries
;   056D2  LINEAR_TO_PARAGRAPHS   (bcc's, not called)
;   056DF  OVR_LOAD_OVERLAY_FAR, 056EA OVR_SEEK_AND_READ
;   05738  OVR_RELOCATE_LOADED, 05745 OVR_RELOCATE, 0579B OVR_FIX_THUNK
;   057FB  OVR_LOAD_SEGMENT       read and fix up an overlay
;   05829  OVR_TRAP_HANDLER       INT 3Fh: a call to an overlay not loaded
;   05892  OVR_MAKE_RESIDENT, 058CD OVR_PRELOAD_SEGMENT
;   0590F  OVR_PATCH_TRAPS, 0594E OVR_UNPATCH_TRAPS
;   05981  OVR_FIX_RETURNS, 0598D OVR_SCAN_RETURNS   return frames on the stack
;   059B3  OVR_SPACE_LEFT, 059CF OVR_CODE_PARAGRAPHS, 059DB OVR_LOAD_PARAGRAPHS
;          (bcc's, not called)
;   059F3  OVR_SEGMENT_TO_STUB    the header of a selector
;   05A42  C45_SETJUMP, 05A69 C45_LONGJUMP
;   05A9E  OVR_HEAP_EVENT         the heap's callback; 05AC4 OVR_EVENT_LOAD,
;          05B56 OVR_EVENT_DISCARD, 05B6D OVR_EVENT_SET_ADDRESS, 05B76 OVR_EVENT_MOVED
;   05B9D  OVR_IMAGE_SIZE

	.286p
	locals
	include	OVRDATA.INC

	public	RH_DOS_DUP
	public	OVR_TRAP_HANDLER, OVR_EVENT_LOAD, OVR_EVENT_DISCARD, OVR_EVENT_MOVED
	public	OVR_EVENT_SET_ADDRESS, OVR_PATCH_TRAPS, OVR_UNPATCH_TRAPS	; for M01_08
	public	__OVRGROUP
	public	HEAP_PROGRAM_DS
	public	OVR_READ_AT_OFFSET
	public	__OvrPrepare
	public	OVR_IMAGE_SIZE

; far entry points in STUBS.ASM
	extrn	_abort_1F:far			; 1F:029B, C0's abort
	extrn	POOL_INIT_3F:far		; 3F:1D7B
	extrn	ALLOC_BANK5_NODE_3F:far		; 3F:2090
	extrn	C31_SET_MEMORY_LIMIT_3F:far	; 3F:2100
	extrn	HANDLE_ITEM_POINTER_3F:far	; 3F:3249
	extrn	HEAP_MODE_SET_BIT13:far		; 3F:47E6, in M00_05
	extrn	OVR_TOGGLE_TRAP_3F:far		; 3F:4A3F, OVR_TOGGLE_TRAP below

; near routines of the C objects
	extrn	RESIZE_HANDLE_BLOCK_NEAR:near	; HPRESIZH.C's RESIZE_HANDLE_BLOCK
	extrn	GET_SELECTOR_BASE:near		; HEAPMAIN.C: DX:AX = the base of BX
	extrn	SET_SELECTOR_BASE:near		; HEAPMAIN.C: base of BX = DX:AX
	extrn	TOGGLE_DESCRIPTOR_LOCK:near	; HEAPMAIN.C
	extrn	OVR_INIT_STUBS:near		; HEAPMAIN.C
	extrn	RH_DOS_CLOSE:near		; HPDOSCLS.C
	extrn	RH_DOS_OPEN:near		; HPDOSIO.ASM
	extrn	RH_DOS_READ:near
	extrn	RH_DOS_SEEK:near

F00940	segment byte public 'CODE'
	assume	cs:F00940

; ---------------------------------------------------------------------------
; 0521D RH_DOS_DUP(handle): near pascal.  DOS function 45h, duplicate a handle.
; Returns the new handle, or -1 with carry set.
RH_DOS_DUP:
	push	bp
	mov	bp, sp
	mov	bx, word ptr [bp+4]
	mov	ah, 45h
	int	21h
	jae	@@done
	sbb	ax, ax
@@done:
	pop	bp
	ret	2

ifdef BCX
; ---------------------------------------------------------------------------
; Three routines that only the IDE has; no direct call to them was found.  The first calls only
; itself, probably a leftover.  The other two are the extender's allocate and DOS's free, with
; the interface that they have in BC.EXE (bcc's OVRMGR.ASM).
DOS_UNUSED:
	push	bp
	mov	bp, sp
	call	DOS_UNUSED
	pop	bp
	ret

; DOS_ALLOCATE(long size): far pascal.  Function E800h of the extender, with the size in CX:DX.
; Returns a far pointer to the block.  For size -1 it asks twice, as BC.EXE does; there the first
; call fails and gives the largest size for the second one.
; bug: the test for a failure compares 0 with 0, so it never finds one.
DOS_ALLOCATE:
	push	bp
	mov	bp, sp
	sub	sp, 4
	push	ds
	mov	ax, DGROUP_SEL
	mov	ds, ax
	cmp	word ptr [bp+8], -1
	jne	@@sized
	cmp	word ptr [bp+6], -1
	jne	@@sized
	mov	cx, 0FFFFh
	mov	dx, cx
	mov	ax, 0E800h
	int	21h
	mov	ax, 0E800h
	int	21h
	mov	word ptr [bp-4], 0
	mov	word ptr [bp-2], ax
	jmp	short @@allocated
@@sized:
	mov	cx, word ptr [bp+8]
	mov	dx, word ptr [bp+6]
	mov	ax, 0E800h
	int	21h
	mov	word ptr [bp-4], 0
	mov	word ptr [bp-2], ax
	cmp	word ptr [bp-4], 0
	jae	@@allocated
	xor	dx, dx
	xor	ax, ax
	jmp	short @@return
@@allocated:
	mov	dx, word ptr [bp-2]
	mov	ax, word ptr [bp-4]
@@return:
	pop	ds
	leave
	retf	4

; DOS_FREE(void far *block): far pascal.  DOS function 49h.  Returns HEAP_STATUS when AX comes
; back as an error number (below 0Ah), else 0.
DOS_FREE:
	push	bp
	mov	bp, sp
	push	ds
	mov	ax, DGROUP_SEL
	mov	ds, ax
	mov	es, word ptr [bp+8]
	mov	ax, 4900h
	int	21h
	cmp	ax, 0Ah
	jae	@@freed
	mov	ax, word ptr ds:[HEAP_STATUS]
	jmp	short @@free_done
@@freed:
	xor	ax, ax
@@free_done:
	pop	ds
	pop	bp
	retf	4

endif
__OVRGROUP	dw	OVRGROUP_SEL	; 0522F (cs:48EF): the selector of the manager's data
HEAP_PROGRAM_DS	dw	DGROUP_SEL	; 05231 (cs:48F1): the program's DS
PATH_PREFIX	db	'PATH='		; 05233 (cs:48F3)
PROGRAM_LOAD_SEGMENT	dw	0	; 05238: bcc's load segment (PSP+10h); nothing sets it here

; ---------------------------------------------------------------------------
; 0523A __OVRINIT(first, limit, name): far pascal, reached as __OVRINIT (STUBS.ASM,
; 3F:48FA).  first..limit are the selectors of the overlay headers, name a far
; pointer to the overlay file's name (0: SEGTABLE_OVR_NAME).  Does nothing if the
; manager is disabled or there are no overlays.  Opens the file (by its full name,
; from the directory of argv[0], then along the PATH), finds the overlay data: past
; the image of an MZ or a YO file, the chain of blocks up to the 'FBOV' one.  Keeps
; its offset and size, closes the file and installs the INT 3Fh handler (which opens
; it again), sets up the overlays and sets the heap's memory limit to three times
; the largest overlay.  Returns 0, -1 (file trouble or not enough memory), -2 (no
; file), -3 (cannot read) or -4 (no overlay data).  [bp-14h]: the header buffer.
__OVRINIT:
	push	bp
	mov	bp, sp
	sub	sp, 14h
	push	ds
	mov	ds, word ptr cs:__OVRGROUP
	push	si
	push	di
	cmp	word ptr ds:[OVR_DISABLED], 0
	je	@@enabled
	jmp	@@ok
@@enabled:
	cld
	cmp	word ptr ds:[OVR_TRAP_INSN], 0
	jne	@@have_overlays
	jmp	@@ok
@@have_overlays:
	call	OVR_OPEN_IN_EXE_DIR
	jae	@@opened
	mov	ax, word ptr [bp+6]
	or	ax, word ptr [bp+8]
	jne	@@have_name
	mov	word ptr [bp+6], SEGTABLE_OVR_NAME
	mov	word ptr [bp+8], SEGTABLE_SEL
@@have_name:
	call	OVR_OPEN_BY_NAME
	jae	@@opened
	call	OVR_OPEN_ALONG_PATH
	jae	@@opened
	mov	ax, 0FFFEh			; no file
	jmp	@@return
@@close_fail:
	push	word ptr ds:[OVR_FILE_HANDLE]
	call	RH_DOS_CLOSE
	mov	ax, 0FFFFh
	jmp	@@return
@@opened:
	mov	bx, ax
	mov	word ptr ds:[OVR_FILE_HANDLE], bx
	mov	cx, 14h
	call	OVR_READ_HEADER
	mov	cx, 0FFFDh
	jb	@@close_fail
	xor	ax, ax
	xor	dx, dx
	cmp	word ptr [bp-14h], 5A4Dh	; 'MZ'
	je	@@mz
	cmp	word ptr [bp-14h], 4F59h	; 'YO': the image's offset plus its size
	jne	@@bad_file
	mov	ax, word ptr [bp-8]
	mov	dx, word ptr [bp-6]
	add	ax, word ptr [bp-4]
	adc	dx, word ptr [bp-2]
	jmp	short @@next_block
@@bad_file:
	mov	cx, 0FFFCh
	jmp	@@close_fail
@@mz:
	mov	ax, word ptr [bp-10h]		; pages
	mov	cx, word ptr [bp-12h]		; bytes in the last page
	jcxz	@@whole_pages
	dec	ax
@@whole_pages:
	mov	dx, 200h
	mul	dx
	add	ax, cx
ifdef BCX
	add	ax, 0Fh				; the IDE's overlay data starts at a multiple of 16
	adc	dx, 0
	and	ax, 0FFF0h
endif
@@next_block:
	push	dx				; DX:AX = the next block
	push	ax
	push	word ptr ds:[OVR_FILE_HANDLE]
	push	dx
	push	ax
	xor	ax, ax
	push	ax
	call	RH_DOS_SEEK
	mov	cx, 10h
	call	OVR_READ_HEADER
	pop	ax
	pop	dx
	mov	cx, 0FFFDh
	jb	@@close_fail
	add	ax, 10h
	adc	dx, 0
	cmp	word ptr [bp-14h], 4246h	; 'FB'
	mov	cx, 0FFFCh
ifdef BCX
	je	@@block			; the jump below, written the long way round
	jmp	@@close_fail
@@block:
else
	jne	@@close_fail
endif
	cmp	word ptr [bp-12h], 564Fh	; 'OV'
	je	@@found
	add	ax, word ptr [bp-10h]		; skip this block
	adc	dx, word ptr [bp-0Eh]
	jmp	@@next_block
@@found:
	mov	word ptr ds:[OVR_DATA_OFFSET], ax
	mov	word ptr ds:[OVR_DATA_OFFSET+2], dx
	mov	es, word ptr cs:HEAP_PROGRAM_DS
	mov	ax, word ptr [bp-10h]
	mov	word ptr es:[OVERLAY_DATA_SIZE], ax
	mov	ax, word ptr [bp-0Eh]
	mov	word ptr es:[OVERLAY_DATA_SIZE+2], ax
	push	word ptr ds:[OVR_FILE_HANDLE]
	call	RH_DOS_CLOSE
	mov	word ptr ds:[OVR_FILE_HANDLE], 0
	call	far ptr OVR_TOGGLE_TRAP_3F
	mov	ax, word ptr [bp+0Ch]
	mov	word ptr ds:[OVR_STUB_FIRST], ax
	mov	ax, word ptr [bp+0Ah]
	mov	word ptr ds:[OVR_STUB_LIMIT], ax
	call	OVR_INIT_SEGMENTS
	or	ax, ax
	jne	@@return
	mov	ax, 3
	mul	word ptr ds:[OVR_MAX_SIZE]
	push	dx
	push	ax
	mov	di, dx
	mov	si, ax
	call	far ptr C31_SET_MEMORY_LIMIT_3F
	cmp	dx, di
	jb	@@no_memory
	ja	@@init_stubs
	cmp	ax, si
	jae	@@init_stubs
@@no_memory:
	mov	ax, 0FFFFh
	jmp	short @@return
@@init_stubs:
	call	OVR_INIT_STUBS
@@ok:
	xor	ax, ax
@@return:
	pop	di
	pop	si
	pop	ds
	mov	sp, bp
	pop	bp
	retf	8

; ---------------------------------------------------------------------------
; 0537F OVR_TOGGLE_TRAP: far, no arguments; called far as OVR_TOGGLE_TRAP_3F.
; Swaps the INT 3Fh vector with OVR_TRAP_VECTOR, then closes the overlay file if it
; is open, else opens it (OVR_FILE_NAME, read-only).  So the first call installs
; the trap handler and opens the file, the second undoes both.
OVR_TOGGLE_TRAP:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:__OVRGROUP
	mov	al, byte ptr ds:[OVR_TRAP_NUMBER]
	mov	ah, 35h
	int	21h
	push	es
	push	bx
	push	ds
	mov	al, byte ptr ds:[OVR_TRAP_NUMBER]
	mov	dx, word ptr ds:[OVR_TRAP_VECTOR]
	mov	ds, word ptr ds:[OVR_TRAP_VECTOR+2]
	mov	ah, 25h
	int	21h
	pop	ds
	pop	word ptr ds:[OVR_TRAP_VECTOR]
	pop	word ptr ds:[OVR_TRAP_VECTOR+2]
	cmp	word ptr ds:[OVR_FILE_HANDLE], 0
	je	@@open
	push	word ptr ds:[OVR_FILE_HANDLE]
	call	RH_DOS_CLOSE
	mov	word ptr ds:[OVR_FILE_HANDLE], 0
	jmp	short @@done
@@open:
	mov	ax, OVRGROUP_SEL
	push	ax
	mov	ax, OVR_FILE_NAME
	push	ax
	xor	ax, ax
	push	ax
	call	RH_DOS_OPEN
	mov	word ptr ds:[OVR_FILE_HANDLE], ax
@@done:
	pop	ds
	pop	bp
	retf

; ---------------------------------------------------------------------------
; 053D4 OVR_SHUTDOWN: far, no arguments, reached as OVR_SHUTDOWN (STUBS.ASM).
; Takes the trap handler out and closes the file, if __OVRINIT put them in.
OVR_SHUTDOWN:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:__OVRGROUP
	cmp	word ptr ds:[OVR_FILE_HANDLE], 0
	je	@@done
	call	far ptr OVR_TOGGLE_TRAP_3F
@@done:
	pop	ds
	pop	bp
	retf

; ---------------------------------------------------------------------------
; 053EC OVR_OPEN_BY_NAME: near, in __OVRINIT's frame.  Opens the name argument as
; it is.  Returns the handle in AX, or carry set.
OVR_OPEN_BY_NAME:
	push	ds
	nosmart
	lea	di, ds:[OVR_FILE_NAME]
	smart
	push	ds
	pop	es
	call	OVR_COPY_NAME_AND_OPEN
	pop	ds
	ret

; ---------------------------------------------------------------------------
; 053F8 OVR_OPEN_IN_EXE_DIR: near, in __OVRINIT's frame.  Under DOS 3 or later,
; takes the program's path from after its environment, keeps its directory and
; opens the name argument there.  Returns the handle in AX, or carry set.
OVR_OPEN_IN_EXE_DIR:
	mov	ah, 30h
	int	21h
	cmp	al, 3
	jb	@@done
	push	ds
	mov	ax, DGROUP_SEL
	mov	ds, ax
	mov	ds, word ptr ds:[ENVIRONMENT_SEG]
	xor	si, si
	cld
@@skip_variable:
	lodsb					; to the empty string at the end
	or	al, al
	jne	@@skip_variable
	lodsb
	or	al, al
	jne	@@skip_variable
	lodsw					; the string count
	nosmart
	lea	di, ds:[OVR_FILE_NAME]
	smart
	mov	ax, OVRGROUP_SEL
	mov	es, ax
	mov	bx, di
@@copy_path:
	lodsb
	stosb
	or	al, al
	je	@@end_of_path
	cmp	al, '\'
	jne	@@copy_path
	mov	bx, di				; after the last backslash
	jmp	@@copy_path
@@end_of_path:
	mov	di, bx
	call	OVR_COPY_NAME_AND_OPEN
	pop	ds
@@done:
	ret

; ---------------------------------------------------------------------------
; 05438 OVR_OPEN_ALONG_PATH: near, in __OVRINIT's frame.  Finds PATH= in the
; environment and tries the name argument in each of its directories.  Returns the
; handle in AX, or carry set.
OVR_OPEN_ALONG_PATH:
	push	ds
	mov	ax, DGROUP_SEL
	mov	ds, ax
	mov	ds, word ptr ds:[ENVIRONMENT_SEG]
	xor	si, si
@@compare:
	mov	di, offset PATH_PREFIX
	push	cs
	pop	es
	mov	cx, 5
	cld
	repe	cmpsb
	je	@@next_dir
	dec	si
@@skip_variable:
	lodsb
	or	al, al
	jne	@@skip_variable
	cmp	al, byte ptr [si]		; the empty string: no PATH
	jne	@@compare
@@fail:
	pop	ds
	stc
	ret
@@next_dir:
	cmp	byte ptr [si], 0
	je	@@fail
	nosmart
	lea	di, ds:[OVR_FILE_NAME]
	smart
	mov	ax, OVRGROUP_SEL
	mov	es, ax
	xor	al, al
@@copy_dir:
	mov	ah, al
	lodsb
	or	al, al
	je	@@last_dir
	cmp	al, ';'
	je	@@end_of_dir
	stosb
	jmp	@@copy_dir
@@last_dir:
	dec	si
@@end_of_dir:
	cmp	ah, ':'
	je	@@try
	cmp	ah, '\'
	je	@@try
	mov	al, '\'
	stosb
@@try:
	push	ds
	push	si
	call	OVR_COPY_NAME_AND_OPEN
	pop	si
	pop	ds
	jb	@@next_dir
	pop	ds
	ret

; ---------------------------------------------------------------------------
; 05495 OVR_COPY_NAME_AND_OPEN: near, in __OVRINIT's frame.  Appends the name
; argument (up to 12 characters) at ES:DI, then opens OVR_FILE_NAME read-only.
; Returns the handle in AX, or carry set.
OVR_COPY_NAME_AND_OPEN:
	lds	si, dword ptr [bp+6]
	mov	ax, ds
	or	ax, si
	je	@@open
	mov	cx, 0Ch
@@copy:
	lodsb
	stosb
	or	al, al
	je	@@open
	loop	@@copy
	sub	al, al
	stosb
@@open:
	mov	ax, OVRGROUP_SEL
	push	ax
	mov	ax, OVR_FILE_NAME
	push	ax
	xor	ax, ax
	push	ax
	call	RH_DOS_OPEN
	ret

; ---------------------------------------------------------------------------
; 054BB OVR_READ_HEADER: near, in __OVRINIT's frame.  Reads CX bytes of the
; overlay file into the header buffer at [bp-14h].  Carry set on error.
OVR_READ_HEADER:
	push	word ptr ds:[OVR_FILE_HANDLE]
	push	ss
	lea	ax, [bp-14h]
	push	ax
	push	cx
	call	RH_DOS_READ
	ret

; ---------------------------------------------------------------------------
; 054C9 OVR_INIT_SEGMENTS: near, DS = __OVRGROUP.  For each overlay in TLINK's
; segment table: links its header into the list that starts at OVR_LIST_SEL, makes
; its file position absolute, sets OVR_LOAD_SEGMENT as its loader and makes a heap
; block for it with no memory yet (ALLOC_BANK5_NODE, callback OVR_HEAP_EVENT), of
; its code and fixups, or its code alone when both do not fit 64K; the first one
; is announced to OVR_HEAP_HOOK (AX = 2).  Then patches its entries to jmp far.  A
; header marked 0FFh gets a block for its code but stays out of the list.  Sets
; OVR_MAX_SIZE and makes the fixup buffer for the largest separate fixups.  The
; entries jump to the block's selector, which faults as not present (M00_05's
; NOT_PRESENT_HANDLER) until the heap has loaded the code.
; Returns AX = 0; stops the program (abort, 0F000h) if a block cannot be made.
OVR_INIT_SEGMENTS:
	mov	ax, OVR_LIST_SEL
	mov	es, ax
	xor	bx, bx				; the largest block
	xor	di, di				; the largest separate fixups
	nosmart
	lea	si, ds:[OVR_SEGMENT_TABLE]
	smart
@@entry:
	test	word ptr [si+SEGTAB_FLAGS], SEGTAB_OVERLAY
	je	@@skip
	cmp	word ptr [si+SEGTAB_MAX_OFFSET], 0
	jne	@@overlay
@@skip:
	jmp	@@next
@@overlay:
	mov	ax, word ptr [si+SEGTAB_SELECTOR]
	xor	ax, 8				; the header's data selector
	push	es
	mov	word ptr es:[OVH_NEXT], ax
	mov	es, ax
	cmp	byte ptr es:[OVH_FLAGS], 0FFh
	jne	@@set_up
	push	es
	mov	ax, OVH_HANDLE
	push	ax
	push	word ptr es:[OVH_CODE_SIZE]
	mov	ax, RESIDENT_CODE_SEL
	push	ax
	mov	ax, offset OVR_HEAP_EVENT
	push	ax
	call	far ptr ALLOC_BANK5_NODE_3F
	pop	es
	mov	word ptr es:[OVH_NEXT], 0	; unlink it again
	jmp	@@next
@@set_up:
	pop	ax
	mov	word ptr es:[OVH_LOADER], offset OVR_LOAD_SEGMENT
	mov	ax, word ptr ds:[OVR_DATA_OFFSET]
	mov	dx, word ptr ds:[OVR_DATA_OFFSET+2]
	add	word ptr es:[OVH_FILE_POS], ax
	adc	word ptr es:[OVH_FILE_POS+2], dx
	mov	dx, word ptr es:[OVH_CODE_SIZE]
	add	dx, word ptr es:[OVH_FIXUP_SIZE]
	jae	@@size_known
	mov	dx, word ptr es:[OVH_CODE_SIZE]	; fixups apart
	cmp	di, word ptr es:[OVH_FIXUP_SIZE]
	jae	@@size_known
	mov	di, word ptr es:[OVH_FIXUP_SIZE]
@@size_known:
	cmp	bx, dx
	jae	@@not_larger
	mov	bx, dx
@@not_larger:
	push	es
	push	bx
	push	es
	mov	ax, OVH_HANDLE
	push	ax
	push	dx
	mov	ax, RESIDENT_CODE_SEL
	push	ax
	mov	ax, offset OVR_HEAP_EVENT
	push	ax
	call	far ptr ALLOC_BANK5_NODE_3F
	pop	bx
	pop	es
	or	ax, ax
	je	@@allocated
	mov	ax, 0F000h
	jmp	far ptr _abort_1F
@@allocated:
	push	di
	push	bx
	mov	bx, word ptr es:[OVH_HANDLE]
	mov	word ptr es:[OVH_LOADED], bx
	cmp	word ptr ds:[OVR_FIRST_HANDLE], 0
	jne	@@patch
	mov	word ptr ds:[OVR_FIRST_HANDLE], bx
	mov	ax, 2
	push	es
	call	dword ptr ds:[OVR_HEAP_HOOK]
	pop	es
@@patch:
	call	OVR_PATCH_TRAPS
	mov	word ptr es:[OVH_LOADED], 0
	pop	bx
	pop	di
@@next:
	add	si, SEGTAB_SIZE
	cmp	si, OVR_SEGMENT_TABLE_END
	jae	@@last
	jmp	@@entry
@@last:
	xor	ax, ax
	add	bx, 2
	mov	word ptr ds:[OVR_MAX_SIZE], bx
	or	di, di
	je	@@done
	mov	ax, OVRGROUP_SEL
	push	ax
	mov	ax, OVR_FIXUP_BUFFER
	push	ax
	push	di
	call	far ptr POOL_INIT_3F
@@done:
	ret

; ---------------------------------------------------------------------------
; 055CF OVR_READ_AT_OFFSET(offset, linear, header): near pascal, offset and linear
; longs.  Reads, from header's file position on, the overlays that start before
; that position plus offset, into memory at the linear address (through
; PM_TEMP_SEL_A), and chains the headers it read through OVH_CHAIN.  Returns 0, or
; -1 if there was nothing to read or the read failed.
OVR_READ_AT_OFFSET:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:__OVRGROUP
	push	si
	push	di
	mov	cx, word ptr [bp+0Ch]		; header
	mov	word ptr ds:[OVR_CURRENT_HEADER], cx
	mov	ds, cx
	mov	si, word ptr ds:[OVH_FILE_POS]	; DI:SI = the end position
	mov	di, word ptr ds:[OVH_FILE_POS+2]
	add	si, word ptr [bp+4]
	adc	di, word ptr [bp+6]
	xor	bx, bx
@@follow:
	mov	ds, cx
	mov	cx, word ptr ds:[OVH_NEXT]
	jcxz	@@last
	mov	es, cx
	mov	ax, word ptr es:[OVH_FILE_POS]
	mov	dx, word ptr es:[OVH_FILE_POS+2]
	sub	ax, si
	sbb	dx, di
	jns	@@last				; it starts at the end or later
	mov	word ptr ds:[OVH_CHAIN], cx
	mov	bx, ds
	jmp	@@follow
@@last:
	or	bx, bx
	je	@@fail
	mov	si, word ptr ds:[OVH_FILE_POS]	; read up to this one
	mov	di, word ptr ds:[OVH_FILE_POS+2]
	mov	ds, bx
	mov	word ptr ds:[OVH_CHAIN], 0
	mov	ds, word ptr cs:__OVRGROUP
	mov	ax, word ptr [bp+8]		; based at linear
	mov	dx, word ptr [bp+0Ah]
	mov	es, word ptr cs:HEAP_PROGRAM_DS
	mov	bx, word ptr es:[PM_TEMP_SEL_A]
	call	SET_SELECTOR_BASE
	mov	ax, bx
	mov	es, word ptr ds:[OVR_CURRENT_HEADER]
	mov	dx, word ptr es:[OVH_FILE_POS]
	mov	cx, word ptr es:[OVH_FILE_POS+2]
	sub	si, dx
	sbb	di, cx
	call	OVR_SEEK_AND_READ
	jae	@@ok
@@fail:
	mov	ax, 0FFFFh
	jmp	short @@done
@@ok:
	xor	ax, ax
@@done:
	pop	di
	pop	si
	pop	ds
	pop	bp
	ret	0Ah

; ---------------------------------------------------------------------------
; 05667 __OvrPrepare: near, ES = an overlay header whose code has just been put
; in its block.  The code becomes the loaded copy (OVH_LOADED = OVH_HANDLE) and,
; with its descriptor locked, gets its fixups applied (they follow the code in the
; block; the scratch selector reaches them) and its entries patched to jmp far.
; Then tells OVR_HEAP_HOOK (AX = BX = -1).
__OvrPrepare:
	push	ds
	push	si
	push	di
	mov	ds, word ptr cs:__OVRGROUP
	mov	di, word ptr es:[OVH_HANDLE]
	mov	word ptr es:[OVH_LOADED], di
	push	es
	mov	bx, di
	call	TOGGLE_DESCRIPTOR_LOCK
	pop	es
	mov	cx, word ptr es:[OVH_FIXUP_SIZE]
	jcxz	@@patch
	push	es
	push	cx
	mov	si, word ptr es:[OVH_CODE_SIZE]
	mov	bx, di
	call	GET_SELECTOR_BASE
	add	ax, si				; the fixups' linear address
	adc	dx, 0
	mov	es, word ptr cs:HEAP_PROGRAM_DS
	mov	bx, word ptr es:[PM_TEMP_SEL_A]
	call	SET_SELECTOR_BASE
	mov	ax, bx
	pop	cx
	pop	es
	xor	si, si
	call	OVR_RELOCATE
	jmp	short @@patch
	call	OVR_RELOCATE_LOADED		; bcc's other case, not reached
@@patch:
	call	OVR_PATCH_TRAPS
	push	es
	mov	bx, word ptr es:[OVH_LOADED]
	call	TOGGLE_DESCRIPTOR_LOCK
	pop	es
	mov	ax, 0FFFFh
	mov	bx, ax
	mov	ds, word ptr cs:__OVRGROUP
	call	dword ptr ds:[OVR_HEAP_HOOK]
	pop	di
	pop	si
	pop	ds
	ret

; ---------------------------------------------------------------------------
; 056D2 LINEAR_TO_PARAGRAPHS: near.  bcc's: DX:AX, a linear address, as a
; paragraph number in AX.  Nothing calls it.
LINEAR_TO_PARAGRAPHS:
	mov	cl, 4
	shr	ax, cl
	ror	dx, cl
	and	dx, 0F000h
	or	ax, dx
	ret

; ---------------------------------------------------------------------------
; 056DF OVR_LOAD_OVERLAY_FAR: far, ES = an overlay header, reached as
; OVR_LOAD_OVERLAY_FAR (STUBS.ASM).  OVR_LOAD_SEGMENT with DS = __OVRGROUP.
OVR_LOAD_OVERLAY_FAR:
	push	ds
	mov	ax, OVRGROUP_SEL
	mov	ds, ax
	call	OVR_LOAD_SEGMENT
	pop	ds
	retf

; ---------------------------------------------------------------------------
; 056EA OVR_SEEK_AND_READ: near.  Reads DI:SI bytes of the overlay file from
; offset CX:DX into memory at selector AX, 0FFF0h bytes at a time, moving the
; selector's base on by 0FFF0h after each piece.  Carry set on error.
OVR_SEEK_AND_READ:
	push	ax
	push	word ptr ds:[OVR_FILE_HANDLE]
	push	cx
	push	dx
	xor	ax, ax
	push	ax
	call	RH_DOS_SEEK
	mov	bx, word ptr ds:[OVR_FILE_HANDLE]
	pop	ax
	push	ds
	mov	ds, ax
	jmp	short @@piece
@@advance:
	push	bx
	mov	bx, ds
	push	es
	call	GET_SELECTOR_BASE
	add	ax, 0FFF0h
	adc	dx, 0
	call	SET_SELECTOR_BASE
	mov	ds, bx
	pop	es
	pop	bx
@@piece:
	mov	cx, 0FFF0h
	or	di, di
	jne	@@read
	mov	cx, si				; the rest
@@read:
	push	bx
	push	bx
	push	ds
	xor	ax, ax
	push	ax
	push	cx
	call	RH_DOS_READ
	pop	bx
	jb	@@done
	sub	si, ax
	sbb	di, 0
	mov	ax, si
	or	ax, di
	jne	@@advance
@@done:
	pop	ds
	ret

; ---------------------------------------------------------------------------
; 05738 OVR_RELOCATE_LOADED: near, ES = a loaded overlay's header, CX = bytes of
; fixups.  The fixups follow the code in its block.
; 05745 OVR_RELOCATE: near, the same with the fixups at AX:SI.
; Each fixup is the offset of a segment word in the code; the word holds a segment
; number (times 8) with flags in its low bits, and becomes that segment's selector
; from __SEGTABLE__.  With flag 4, a far pointer to an overlay header whose entry
; is already a jmp far is pointed at the entry's target instead.  With flag 1 the
; word may be part of a pushed far address (OVR_FIX_THUNK).
OVR_RELOCATE_LOADED:
	push	ds
	push	es
	mov	si, word ptr es:[OVH_CODE_SIZE]
	mov	ax, word ptr es:[OVH_LOADED]
	jmp	short OVR_RELOCATE_ENTRY
OVR_RELOCATE:
	push	ds
	push	es
OVR_RELOCATE_ENTRY:
	mov	ds, ax
	mov	es, word ptr es:[OVH_LOADED]
	shr	cx, 1
	cld
@@fixup:
	lodsw
	mov	bx, ax
	mov	di, word ptr es:[bx]		; segment number and flags
	push	ds
	mov	ax, SEGTABLE_SEL
	mov	ds, ax
	mov	ax, di
	and	di, -8
	mov	dx, word ptr [di]		; its selector
	test	ax, 4
	je	@@store
	mov	ds, dx
	cmp	byte ptr ds:[OVH_TRAP], 0CDh	; an overlay header?
	jne	@@store
	mov	di, word ptr es:[bx-2]		; the entry the pointer names
	cmp	byte ptr [di], 0EAh		; is a jmp far:
	jne	@@store
	mov	ax, word ptr [di+1]		; take its target
	mov	word ptr es:[bx-2], ax
	mov	dx, word ptr [di+3]
	mov	word ptr es:[bx], dx
	jmp	short @@next
@@store:
	mov	word ptr es:[bx], dx
	test	ax, 1
	je	@@next
	call	OVR_FIX_THUNK
@@next:
	pop	ds
	loop	@@fixup
	pop	es
	pop	ds
	ret

; ---------------------------------------------------------------------------
; 0579B OVR_FIX_THUNK: near, from OVR_RELOCATE.  ES:BX = the fixed segment word, DX
; its selector.  If the word is the immediate of "mov r16, segment / push r16 /
; mov r16, offset / push r16" (the same register throughout), and the segment is an
; overlay header with an entry whose target offset is that offset, the offset
; becomes the entry's offset in the header.
OVR_FIX_THUNK:
	push	cx
	mov	ds, dx
	mov	ah, byte ptr es:[bx-1]		; mov r16, imm16
	mov	al, ah
	and	ax, 0F807h
	cmp	ah, 0B8h
	jne	@@done
	mov	cx, ax
	mov	ah, byte ptr es:[bx+2]		; push r16
	mov	al, ah
	and	ax, 0F807h
	cmp	ah, 50h
	jne	@@done
	cmp	al, cl
	jne	@@done
	mov	dx, ax
	mov	ah, byte ptr es:[bx+3]		; mov r16, imm16
	mov	al, ah
	and	ax, 0F807h
	cmp	cx, ax
	jne	@@done
	mov	ah, byte ptr es:[bx+6]		; push r16
	mov	al, ah
	and	ax, 0F807h
	cmp	ax, dx
	jne	@@done
	mov	di, OVH_ENTRIES
	mov	cx, word ptr ds:[OVH_ENTRY_COUNT]
	mov	ax, word ptr es:[bx+4]		; the offset
@@search:
	cmp	ax, word ptr [di+1]		; a patched entry's target
	je	@@found
	add	di, OVH_ENTRY_SIZE
	loop	@@search
	jmp	short @@not_found
@@found:
	mov	word ptr es:[bx+4], di
@@done:
	pop	cx
	ret
@@not_found:
	pop	cx
	ret

; ---------------------------------------------------------------------------
; 057FB OVR_LOAD_SEGMENT: near, ES = an overlay header, DS = __OVRGROUP; the
; header's OVH_LOADER.  Reads its code and fixups into its loaded block and
; applies the fixups.  Carry set on a read error.
OVR_LOAD_SEGMENT:
	mov	si, word ptr es:[OVH_CODE_SIZE]
	xor	di, di
	add	si, word ptr es:[OVH_FIXUP_SIZE]
	adc	di, 0
	mov	dx, word ptr es:[OVH_FILE_POS]
	mov	cx, word ptr es:[OVH_FILE_POS+2]
	mov	ax, word ptr es:[OVH_LOADED]
	call	OVR_SEEK_AND_READ
	jb	@@done
	mov	cx, word ptr es:[OVH_FIXUP_SIZE]
	jcxz	@@ok
	call	OVR_RELOCATE_LOADED
@@ok:
	clc
@@done:
	ret

; ---------------------------------------------------------------------------
; 05829 OVR_TRAP_HANDLER: the INT 3Fh handler.  An entry of an overlay that is
; not loaded is "int 3Fh, offset": the return address points at the offset word
; in the header.  Stops the program (abort, 0F001h) if SP is odd.  Makes the
; overlay resident (OVR_MAKE_RESIDENT) and points the return address back 2 bytes,
; at the entry, now a jmp far, so the call goes on into the overlay.  If that
; leaves offset 0, the header's own int 3Fh was hit: a return into an overlay that
; was discarded (OVR_UNPATCH_TRAPS pointed its frame there), which the load fixes
; like any other return frame.  For a call through an entry, the word above the
; interrupt frame trades places with the saved BP during the load, so that the
; scan of return frames starts at the caller's.  Then tells OVR_HEAP_HOOK: AX = 8
; if the overlay had to be loaded, else 0; BX = the offset.
OVR_TRAP_HANDLER:
	push	bp
	mov	bp, sp
	test	bp, 1
	je	@@even
	mov	ax, 0F001h
	jmp	far ptr _abort_1F
@@even:
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	ds
	push	es
	mov	ax, OVRGROUP_SEL
	mov	ds, ax
	sti
	les	bx, dword ptr [bp+2]		; ES:BX = the entry's offset word
	push	word ptr es:[bx]
	sub	word ptr [bp+2], 2		; back to the entry
	jne	@@entry_call
	call	OVR_MAKE_RESIDENT
	jmp	short @@tell_hook
@@entry_call:
	add	bp, 6
	mov	ax, word ptr [bp]
	xchg	word ptr [bp-6], ax
	mov	word ptr [bp], ax
	call	OVR_MAKE_RESIDENT
	mov	ax, word ptr [bp]
	xchg	word ptr [bp-6], ax
	mov	word ptr [bp], ax
@@tell_hook:
	pop	bx
	mov	al, byte ptr es:[OVH_FLAGS]
	and	al, OVH_WAS_UNLOADED
	and	byte ptr es:[OVH_FLAGS], not OVH_WAS_UNLOADED
	cbw
	mov	ds, word ptr cs:__OVRGROUP
	call	dword ptr ds:[OVR_HEAP_HOOK]
	pop	es
	pop	ds
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	bp
	iret

; ---------------------------------------------------------------------------
; 05892 OVR_MAKE_RESIDENT: near, ES = an overlay header's code selector.  Turns ES
; into the header's data selector, notes in OVH_FLAGS if the code was not loaded,
; and has the heap make the code present (HEAP_MODE_SET_BIT13, which loads it
; through OVR_HEAP_EVENT).  Then OVH_LOADED = OVH_HANDLE and the entries are
; patched to jmp far.  Stops the program (abort, 0F004h) if the heap fails.
OVR_MAKE_RESIDENT:
	mov	ax, es
	xor	ax, 8
	mov	es, ax
	cmp	word ptr es:[OVH_LOADED], 0
	je	@@unloaded
	jmp	short @@load
@@unloaded:
	or	byte ptr es:[OVH_FLAGS], OVH_WAS_UNLOADED
@@load:
	push	es
	push	es
	mov	ax, OVH_HANDLE
	push	ax
	call	far ptr HEAP_MODE_SET_BIT13
	pop	es
	or	ax, ax
	jne	@@fail
	mov	ax, word ptr es:[OVH_HANDLE]
	mov	word ptr es:[OVH_LOADED], ax
	call	OVR_PATCH_TRAPS
	ret
@@fail:
	mov	ax, 0F004h
	jmp	far ptr _abort_1F

; ---------------------------------------------------------------------------
; 058CD OVR_PRELOAD_SEGMENT(header): far pascal.  Makes an overlay resident unless
; it is loaded and its handle is 1000h or above, and tells OVR_HEAP_HOOK as the
; trap handler does (BX = -1).
OVR_PRELOAD_SEGMENT:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:__OVRGROUP
	push	si
	push	di
	mov	es, word ptr [bp+6]
	cmp	word ptr es:[OVH_LOADED], 0
	je	@@load
	cmp	word ptr es:[OVH_HANDLE], 1000h
	jae	@@done
@@load:
	call	OVR_MAKE_RESIDENT
	mov	bx, 0FFFFh
	mov	al, byte ptr es:[OVH_FLAGS]
	and	al, OVH_WAS_UNLOADED
	and	byte ptr es:[OVH_FLAGS], not OVH_WAS_UNLOADED
	cbw
	mov	ds, word ptr cs:__OVRGROUP
	call	dword ptr ds:[OVR_HEAP_HOOK]
@@done:
	pop	di
	pop	si
	pop	ds
	pop	bp
	retf	2

; ---------------------------------------------------------------------------
; 0590F OVR_PATCH_TRAPS: near, ES = an overlay header.  If its entries are still
; "int 3Fh, offset", points the return frames that name the header at the loaded
; code (OVR_FIX_RETURNS) and rewrites each entry as "jmp far offset:OVH_LOADED".
OVR_PATCH_TRAPS:
	cmp	word ptr es:[OVH_ENTRY_COUNT], 0
	jne	@@have_entries
	ret
@@have_entries:
	cmp	byte ptr es:[OVH_ENTRIES], 0EAh
	je	@@done
	mov	cx, word ptr es:[OVH_RETURN_LIST]
	jcxz	@@no_returns
	mov	ax, word ptr es:[OVH_LOADED]
	mov	dx, es
	call	OVR_FIX_RETURNS
@@no_returns:
	mov	bx, word ptr es:[OVH_LOADED]
	mov	cx, word ptr es:[OVH_ENTRY_COUNT]
	mov	di, OVH_ENTRIES
	cld
@@entry:
	mov	dx, word ptr es:[di+2]		; the offset
	mov	al, 0EAh
	stosb
	mov	ax, dx
	stosw
	mov	ax, bx
	stosw
	loop	@@entry
@@done:
	ret

; ---------------------------------------------------------------------------
; 0594E OVR_UNPATCH_TRAPS: near, ES = an overlay header (heap event 6).  The
; reverse of OVR_PATCH_TRAPS: points the return frames that name the loaded code
; back at the header, keeping the first in OVH_RETURN_LIST, and rewrites each entry
; as "int 3Fh, offset, 0".
OVR_UNPATCH_TRAPS:
	cmp	byte ptr es:[OVH_ENTRIES], 0CDh
	je	@@done
	mov	ax, es
	mov	dx, word ptr es:[OVH_LOADED]
	xor	cx, cx
	call	OVR_FIX_RETURNS
	mov	word ptr es:[OVH_RETURN_LIST], cx
	mov	cx, word ptr es:[OVH_ENTRY_COUNT]
	mov	di, OVH_ENTRIES
	cld
@@entry:
	mov	dx, word ptr es:[di+1]		; the jmp far's offset
	mov	ax, word ptr ds:[OVR_TRAP_INSN]
	stosw
	mov	ax, dx
	stosw
	xor	al, al
	stosb
	loop	@@entry
@@done:
	ret

; ---------------------------------------------------------------------------
; 05981 OVR_FIX_RETURNS: near.  OVR_SCAN_RETURNS, then, if a frame was changed,
; swaps CX with the first one's return offset.
OVR_FIX_RETURNS:
	call	OVR_SCAN_RETURNS
	or	bx, bx
	je	@@done
	xchg	word ptr ss:[bx+2], cx
@@done:
	ret

; ---------------------------------------------------------------------------
; 0598D OVR_SCAN_RETURNS: near.  Walks the chain of BP frames on the stack from
; BP and, in each frame whose return segment is DX, puts AX instead (frames
; whose saved BP has bit 0 set are not checked).  Returns BX = the first frame changed, or 0.
OVR_SCAN_RETURNS:
	xor	bx, bx
	push	cx
	push	bp
	jmp	short @@frame
@@link:
	shl	cx, 1
	mov	bp, cx
@@frame:
	mov	cx, word ptr [bp]
	shr	cx, 1
	je	@@done
	jb	@@link
	cmp	dx, word ptr [bp+4]
	jne	@@link
	mov	word ptr [bp+4], ax
	or	bx, bx
	jne	@@link
	mov	bx, bp
	jmp	@@link
@@done:
	pop	bp
	pop	cx
	ret

; ---------------------------------------------------------------------------
; 059B3 OVR_SPACE_LEFT, 059CF OVR_CODE_PARAGRAPHS, 059DB OVR_LOAD_PARAGRAPHS: bcc's
; size routines, in paragraphs; nothing in BCCX calls them.  OVR_SPACE_LEFT: the
; current header's loaded segment, or the stub limit (then carry set), less
; OVR_AREA_BASE.  OVR_CODE_PARAGRAPHS: AX = the paragraphs of ES's code (plus a
; spare byte).  OVR_LOAD_PARAGRAPHS: the same in AX, and DX = that plus the
; fixups' paragraphs.
OVR_SPACE_LEFT:
	mov	ax, word ptr ds:[OVR_CURRENT_HEADER]
	or	ax, ax
	je	@@from_limit
	mov	es, ax
	mov	ax, word ptr es:[OVH_LOADED]
	sub	ax, word ptr ds:[OVR_AREA_BASE]
	jae	@@done
@@from_limit:
	mov	ax, word ptr ds:[OVR_STUB_LIMIT]
	sub	ax, word ptr ds:[OVR_AREA_BASE]
	stc
@@done:
	ret
OVR_CODE_PARAGRAPHS:
	mov	ax, word ptr es:[OVH_CODE_SIZE]
	add	ax, 11h
	mov	cl, 4
	shr	ax, cl
	ret
OVR_LOAD_PARAGRAPHS:
	mov	cl, 4
	mov	ax, word ptr es:[OVH_CODE_SIZE]
	add	ax, 11h
	shr	ax, cl
	mov	dx, word ptr es:[OVH_FIXUP_SIZE]
	add	dx, 0Fh
	shr	dx, cl
	add	dx, ax
	ret

; ---------------------------------------------------------------------------
; 059F3 OVR_SEGMENT_TO_STUB: far, reached as OVR_SEGMENT_TO_STUB (STUBS.ASM).  AX
; = a selector.  If it is one of the heap's and its handle item is an overlay
; header whose loaded code is AX, returns the header in AX; else AX = 0 and carry
; set.
OVR_SEGMENT_TO_STUB:
	push	ds
	push	es
	mov	ds, word ptr cs:HEAP_PROGRAM_DS
	cmp	ax, word ptr ds:[PM_SEL_FIRST]
	jb	@@fail
	cmp	ax, word ptr ds:[PM_SEL_LIMIT]
	jae	@@fail
	mov	ds, word ptr cs:__OVRGROUP
	jmp	short @@lookup
	mov	ds, word ptr cs:__OVRGROUP	; bcc's test, not reached: within
	cmp	ax, word ptr ds:[OVR_STUB_FIRST]	; the headers' selectors
	jb	@@fail
	cmp	ax, word ptr ds:[OVR_STUB_LIMIT]
	jae	@@fail
@@lookup:
	push	ax
	push	ax
	call	far ptr HANDLE_ITEM_POINTER_3F
	pop	ax
	mov	es, dx
	mov	bx, word ptr ds:[OVR_TRAP_INSN]
	cmp	bx, word ptr es:[OVH_TRAP]
	jne	@@fail
	cmp	ax, word ptr es:[OVH_LOADED]
	mov	ax, es
	je	@@done
@@fail:
	xor	ax, ax
	stc
@@done:
	pop	es
	pop	ds
	retf

; ---------------------------------------------------------------------------
; 05A42 C45_SETJUMP(jmp_buf): far pascal, a far pointer.  setjmp: saves BP, the
; caller's BP, the return address, DI, DS and SI in the buffer, returns 0.
; bcc's version also turned a return into overlay code into its header; BCCX's
; does not need to.
C45_SETJUMP:
	push	bp
	mov	bp, sp
	push	di
	push	di
	les	di, dword ptr [bp+6]
	cld
	mov	ax, bp
	stosw
	mov	ax, word ptr [bp]
	stosw
	mov	ax, word ptr [bp+2]
	stosw
	mov	ax, word ptr [bp+4]
	stosw
	pop	ax
	stosw
	mov	ax, ds
	stosw
	mov	ax, si
	stosw
	xor	ax, ax
	pop	di
	pop	bp
	retf	4

; ---------------------------------------------------------------------------
; 05A69 C45_LONGJUMP(jmp_buf, value): far pascal, reached as C45_LONGJUMP
; (STUBS.ASM).  longjmp: restores what C45_SETJUMP saved and returns value from
; it (1 if value is 0).
C45_LONGJUMP:
	push	bp
	mov	bp, sp
	mov	di, word ptr [bp+6]		; value
	les	si, dword ptr [bp+8]		; jmp_buf
	cld
	lods	word ptr es:[si]
	xchg	ax, bp
	lods	word ptr es:[si]
	mov	word ptr [bp], ax
	lods	word ptr es:[si]
	mov	word ptr [bp+2], ax
	lods	word ptr es:[si]
	mov	word ptr [bp+4], ax
	mov	dx, di
	lods	word ptr es:[si]
	xchg	ax, di
	lods	word ptr es:[si]
	mov	ds, ax
	lods	word ptr es:[si]
	xchg	ax, si
	cmp	dx, 1
	adc	dx, 0
	xchg	ax, dx
	mov	sp, bp
	pop	bp
	retf	4

; ---------------------------------------------------------------------------
; 05A9E OVR_HEAP_EVENT(event, handle, arg): far pascal, the callback
; OVR_INIT_SEGMENTS registers for each overlay's block; handle is the far pointer
; to the block's handle word, OVH_HANDLE in the header.  Calls the event's handler
; in OVR_EVENT_HANDLERS with ES = the header and arg at [bp+6].  Returns 0.
OVR_HEAP_EVENT:
	push	bp
	mov	bp, sp
	sub	sp, 2
	push	ds
	mov	ds, word ptr cs:__OVRGROUP
	push	si
	push	di
	mov	es, word ptr [bp+0Ah]		; the handle's selector: the header
	mov	bx, word ptr [bp+0Ch]		; event
	dec	bx
	shl	bx, 1
	call	word ptr [bx+OVR_EVENT_HANDLERS]
	pop	di
	pop	si
	xor	ax, ax
	pop	ds
	mov	sp, bp
	pop	bp
	retf	8

; ---------------------------------------------------------------------------
; 05AC4 OVR_EVENT_LOAD: heap event 2, the block has memory: read the overlay into
; it.  Its code and fixups in one read when they fit one segment: then the fixups
; are applied in place and the block shrinks to the code.  Else the fixups are
; read into OVR_FIXUP_BUFFER and applied from there.  The descriptor stays locked
; meanwhile.  Stops the program (abort, 0F002h) on a read error.
OVR_EVENT_LOAD:
	mov	ax, word ptr es:[OVH_HANDLE]
	mov	word ptr es:[OVH_LOADED], ax
	push	word ptr ds:[OVR_FILE_HANDLE]
	push	word ptr es:[OVH_FILE_POS+2]
	push	word ptr es:[OVH_FILE_POS]
	xor	ax, ax
	push	ax
	call	RH_DOS_SEEK
	mov	cx, word ptr es:[OVH_CODE_SIZE]
	add	cx, word ptr es:[OVH_FIXUP_SIZE]
	jae	@@one_read
	mov	cx, word ptr es:[OVH_CODE_SIZE]
@@one_read:
	pushf					; carry: the fixups apart
	push	word ptr ds:[OVR_FILE_HANDLE]
	mov	bx, word ptr es:[OVH_LOADED]
	push	bx
	push	es
	call	TOGGLE_DESCRIPTOR_LOCK
	pop	es
	xor	ax, ax
	push	ax
	push	cx
	call	RH_DOS_READ
	jb	@@read_error
	mov	cx, word ptr es:[OVH_FIXUP_SIZE]
	popf
	jcxz	@@done
	jb	@@separate
	call	OVR_RELOCATE_LOADED
	push	es
	push	es
	mov	ax, OVH_HANDLE
	push	ax
	push	word ptr es:[OVH_CODE_SIZE]
	call	RESIZE_HANDLE_BLOCK_NEAR
	pop	es
	jmp	short @@done
@@separate:
	push	word ptr ds:[OVR_FILE_HANDLE]
	push	word ptr ds:[OVR_FIXUP_BUFFER]
	xor	ax, ax
	push	ax
	push	word ptr es:[OVH_FIXUP_SIZE]
	call	RH_DOS_READ
	jb	@@read_error
	mov	ax, word ptr ds:[OVR_FIXUP_BUFFER]
	xor	si, si
	call	OVR_RELOCATE
@@done:
	mov	bx, word ptr es:[OVH_LOADED]
	call	TOGGLE_DESCRIPTOR_LOCK
	ret
@@read_error:
	mov	ax, 0F002h
	jmp	far ptr _abort_1F

; ---------------------------------------------------------------------------
; 05B56 OVR_EVENT_DISCARD: heap events 1 and 4, the block loses its memory.  If
; arg is not 0, tells OVR_HEAP_HOOK (AX = 1).  The overlay is no longer loaded.
OVR_EVENT_DISCARD:
	cmp	word ptr [bp+6], 0
	je	@@forget
	push	es
	mov	ax, 1
	call	dword ptr ds:[OVR_HEAP_HOOK]
	pop	es
@@forget:
	mov	word ptr es:[OVH_LOADED], 0
	ret

; ---------------------------------------------------------------------------
; 05B6D OVR_EVENT_SET_ADDRESS: heap event 5: OVH_LOADED = OVH_HANDLE.
OVR_EVENT_SET_ADDRESS:
	mov	ax, word ptr es:[OVH_HANDLE]
	mov	word ptr es:[OVH_LOADED], ax
	ret

; ---------------------------------------------------------------------------
; 05B76 OVR_EVENT_MOVED: heap event 3, the code is now at selector arg.  Return
; frames into the old copy and the patched entries (when they are jmp far) get
; the new selector.
OVR_EVENT_MOVED:
	mov	ax, word ptr [bp+6]
	cmp	byte ptr es:[OVH_ENTRIES], 0CDh
	je	@@set
	mov	dx, word ptr es:[OVH_LOADED]
	call	OVR_SCAN_RETURNS
	mov	cx, word ptr es:[OVH_ENTRY_COUNT]
	mov	di, OVH_ENTRIES+3		; the jmp far's selector
	cld
@@entry:
	stosw
	add	di, 3
	loop	@@entry
@@set:
	mov	word ptr es:[OVH_LOADED], ax
	ret

; ---------------------------------------------------------------------------
; 05B9D OVR_IMAGE_SIZE(header): near pascal, a far pointer whose selector is a
; header.  Returns its code and fixups' size, or the code's alone when the sum
; does not fit 16 bits.
OVR_IMAGE_SIZE:
	push	bp
	mov	bp, sp
	mov	es, word ptr [bp+6]
	mov	ax, word ptr es:[OVH_CODE_SIZE]
	add	ax, word ptr es:[OVH_FIXUP_SIZE]
	jae	@@done
	mov	ax, word ptr es:[OVH_CODE_SIZE]
@@done:
	pop	bp
	ret	4
F00940	ends
F05BB0	segment byte public 'CODE'
	assume	cs:F05BB0
F05BB0	ends
	end
