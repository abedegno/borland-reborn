; /* target: CODE_2_RG2CEND */
; /* opts: /ml */
;
; CODE_2:4682..5060, hand-written assembly: the overlay manager (Borland's
; VROOMM, OVERLAY.LIB-like; the publics __OVRINIT, __OVRGROUP and
; __OvrPrepare keep Borland's names).
;
; Names: BCCX.OVY carries a protected-mode port of this file,
; ../../../xloader/src/ovy/bccx/M00_06.ASM, with its data named in OVRDATA.INC there.
; The routine names, local labels and most comments here are taken from it.  Where
; the real-mode code differs, the comments say so.  The port works with selectors and
; linear addresses, locks descriptors and faults on not-present segments.  This file
; works with paragraphs: an overlay header is a segment of its own (no XOR 8), its
; code goes into a block of the far heap whose paragraph before it names the header
; (BLOCK_OWNER), and a call to an unloaded overlay always goes through INT 3Fh.
; Names marked (inferred) below are not in the port.
;
; Overlay code lives in the far heap: each overlay header gets a heap block with no
; memory (ALLOC_BANK5_NODE), and the heap calls OVR_HEAP_EVENT to load, discard or
; move the code.  An entry of an unloaded overlay is "int 3Fh, offset"; the trap
; handler has the heap load the code and rewrites the entries as "jmp far".
;
;   4682  RH_DOS_DUP             DOS dup handle (AH=45h), like the HPDOSIO wrappers
;   4694  __OVRGROUP (the manager's data segment), HEAP_PROGRAM_DS, PATH_PREFIX,
;         PROGRAM_LOAD_SEGMENT
;   469F  __OVRINIT              open the overlay file, find the FBOV header, set up
;                                the overlays and the memory limit
;   47DA  OVR_TOGGLE_TRAP        swap the INT 3Fh vector, open/close the file
;   482F  OVR_SHUTDOWN
;   4847  OVR_OPEN_BY_NAME, 4853 OVR_OPEN_IN_EXE_DIR, 4893 OVR_OPEN_ALONG_PATH,
;   48F0  OVR_COPY_NAME_AND_OPEN, 4916 OVR_READ_HEADER
;   4924  OVR_INIT_SEGMENTS      a heap block for each overlay
;   49FB  OVR_READ_AT_OFFSET     read a run of overlays to a segment
;   4A87  __OvrPrepare           fix up a loaded overlay and patch its entries
;   4AE4  LINEAR_TO_PARAGRAPHS   (not called)
;   4AF1  OVR_LOAD_OVERLAY_FAR, 4AFC OVR_SEEK_AND_READ
;   4B3D  OVR_RELOCATE_LOADED, 4B4A OVR_RELOCATE, 4B7A OVR_FIX_THUNK
;   4BDA  OVR_LOAD_SEGMENT       read and fix up an overlay
;   4C08  OVR_TRAP_HANDLER       INT 3Fh: a call to an overlay not loaded
;   4C71  OVR_MAKE_RESIDENT, 4CAE OVR_PRELOAD_SEGMENT
;   4CF0  OVR_PATCH_TRAPS, 4D2F OVR_UNPATCH_TRAPS   entries to jmp far / back to int 3Fh
;   4D62  OVR_FIX_RETURNS, 4D6E OVR_SCAN_RETURNS    return frames on the stack
;   4D94  OVR_SPACE_LEFT, 4DB0 OVR_CODE_PARAGRAPHS, 4DBC OVR_LOAD_PARAGRAPHS
;         (sizes; not called)
;   4DD4  OVR_SEGMENT_TO_STUB    the header of a loaded overlay's segment
;   4E0B  SET_JUMP            overlay-aware setjmp
;   4E3C  LONG_JUMP           overlay-aware longjmp
;   4F4D  OVR_HEAP_EVENT         the heap's callback, dispatching through the word
;         table OVR_EVENT_HANDLERS (ds:76h): 4F73 OVR_EVENT_LOAD, 4FF7
;         OVR_EVENT_DISCARD, 5011 OVR_EVENT_SET_ADDRESS, 501A OVR_EVENT_MOVED
;   504A  OVR_IMAGE_SIZE         overlay image size
;
; Bytes kept as db: call word ptr [bx+76h] at 4F64 has a 16-bit displacement,
; which TASM never emits for a small constant (no fixup in the baseline).
;
; The offsets below are plain numbers, so "ds:[NAME]" assembles exactly as
; "ds:[number]" did.  They are bcc's offsets.  BCCX's OVRDATA.INC has the same names
; 90h higher from 2Ah on (bcc 120h is BCCX 1B0h).

; ---- __OVRGROUP's segment (BCC_SEG_46, _OVERLAY_ in tools/modlink.py), reached as DS ----
OVR_FIXUP_BUFFER	equ	0070h	; word: a heap block (a segment here) for an overlay's
					; fixups when its code and fixups do not fit one segment
OVR_TRAP_VECTOR		equ	0072h	; dword: the INT 3Fh handler not installed now (in the
					; image OVR_TRAP_HANDLER; the old vector while ours is in)
OVR_EVENT_HANDLERS	equ	0076h	; words: near handler for each heap event, by event-1:
					; 1 and 4 discard, 2 load, 3 moved, 5 set address,
					; 6 back to INT 3Fh, 7 to jmp far (OVR_HEAP_EVENT)
OVR_HEAP_HOOK		equ	0090h	; dword: a far routine told about loads and calls of
					; overlays (AX = -1, 0, 1 or 8; BX = an offset or -1);
					; in the image C0's retf at 0000:0280
OVR_FILE_NAME		equ	009Ah	; the overlay file's path, as it was found
OVR_TRAP_INSN		equ	0120h	; word: the "int 3Fh" an unloaded entry starts with
					; (0CDh, then the number; TLINK writes it, __OVRTRAP__);
					; 0 if there are no overlays
OVR_TRAP_NUMBER		equ	0121h	; byte: the interrupt number in it
OVR_DATA_OFFSET		equ	0124h	; dword: the file offset of the overlay data (FBOV)
OVR_MAX_SIZE		equ	012Ah	; word: the paragraphs of the largest overlay block,
					; plus 2 (the port keeps bytes)
OVR_AREA_BASE		equ	0130h	; word: the base the size routines measure from
OVR_DISABLED		equ	0132h	; word: not 0: __OVRINIT does nothing
OVR_HEAP_START		equ	0134h	; word: the heap's first segment (__OVRINIT's start_seg;
					; the port's OVR_STUB_FIRST)
OVR_HEAP_END		equ	0136h	; word: the segment past the heap (end_seg; the port's
					; OVR_STUB_LIMIT)
OVR_FILE_HANDLE		equ	0138h	; word: the open overlay file, 0 when it is closed
OVR_CURRENT_HEADER	equ	013Ch	; word: the header OVR_READ_AT_OFFSET reads for
OVR_SEGMENT_TABLE	equ	01B0h	; TLINK's segment table, SEGTAB_SIZE bytes per segment
ifdef IDE
OVR_SEGMENT_TABLE_END	equ	0DD8h	; the IDE has more overlays
else
OVR_SEGMENT_TABLE_END	equ	0790h
endif

; ---- an entry of OVR_SEGMENT_TABLE ----
SEGTAB_SEGMENT		equ	0	; word: the segment (an overlay's: its header) (the
					; port's SEGTAB_SELECTOR)
SEGTAB_MAX_OFFSET	equ	2	; word: probably TLINK's maxoff, the segment's size;
					; an entry with 0 here is skipped
SEGTAB_FLAGS		equ	4	; word: SEGTAB_OVERLAY
SEGTAB_OVERLAY		equ	02h	; the segment is an overlay
SEGTAB_SIZE		equ	8

; ---- an overlay header (the stub segment TLINK writes for each overlay), reached as ES ----
OVH_TRAP		equ	0000h	; word: int 3Fh, the same as OVR_TRAP_INSN
OVH_RETURN_LIST		equ	0002h	; word: while the code is out, the real return offset
					; of the first stack frame sent to this header
OVH_FILE_POS		equ	0004h	; dword: where the code is in the file
OVH_CODE_SIZE		equ	0008h	; word: bytes of code
OVH_FIXUP_SIZE		equ	000Ah	; word: bytes of fixups after the code
OVH_ENTRY_COUNT		equ	000Ch	; word: entries at OVH_ENTRIES
OVH_HANDLE		equ	000Eh	; word: the heap handle of the code block (its segment
					; while it has memory)
OVH_LOADED		equ	0010h	; word: the code's segment while it is loaded, else 0
OVH_NEXT		equ	0012h	; word: the next header in the list
OVH_LOADER		equ	0018h	; word: near routine that loads it (OVR_LOAD_SEGMENT)
OVH_FLAGS		equ	001Ah	; byte: 0FFh = not set up; OVH_WAS_UNLOADED
OVH_WAS_UNLOADED	equ	08h	; set while it is made resident from unloaded
OVH_CHAIN		equ	001Ch	; word: the next header OVR_READ_AT_OFFSET read with
					; this one, 0 after the last
OVH_ENTRIES		equ	0020h	; 5 bytes each: "int 3Fh, offset, 0" while the code is
					; out, "jmp far offset:segment" while it is in
OVH_ENTRY_SIZE		equ	5

; ---- the paragraph before a heap block (inferred; the port has no such word) ----
BLOCK_OWNER		equ	000Ch	; word: the overlay header the block's code belongs to
					; (inferred)

; ---- elsewhere ----
ifdef IDE
SEGTABLE_OVR_NAME	equ	0C28h	; as below, after the IDE's longer table
else
SEGTABLE_OVR_NAME	equ	05E0h	; __SEGTABLE__:5E0h, the overlay file name __OVRINIT
					; uses when it is given none
endif
ENVIRONMENT_SEG		equ	0014h	; DGROUP word: the environment's segment
PROGRAM_PSP		equ	0016h	; DGROUP word: the PSP's segment
DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
		extrn	OVERLAY_DATA_SIZE:word	; DS:06FE: the overlay data size, from the FBOV header (inferred)
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends
		extrn	BCC_SEG_46:far
		extrn	BCC_SEG_47:far
		extrn	__SEGTABLE__:far
		extrn	_abort:far
		extrn	SET_MEMORY_LIMIT:far
		extrn	ALLOC_BANK5_NODE:far
		extrn	POOL_INIT:far
		extrn	HEAP_MODE_SET_BIT13:far
		extrn	HANDLE_ITEM_POINTER:far
		.186
		locals
CODE2		segment byte public 'CODE'
		assume	cs:CODE2
		extrn	RH_DOS_CLOSE:near
		extrn	RH_DOS_SEEK:near
		extrn	RH_DOS_OPEN:near
		extrn	RH_DOS_READ:near
		extrn	RESIZE_HANDLE_BLOCK_NEAR:near
		public	RH_DOS_DUP
		public	__OVRINIT
		public	OVR_SHUTDOWN
		public	OVR_READ_AT_OFFSET
		public	__OvrPrepare
		public	SET_JUMP
		public	LONG_JUMP
		public	HEAP_PROGRAM_DS
		public	__OVRGROUP

; ---------------------------------------------------------------------------
; 4682 RH_DOS_DUP(handle): near pascal.  DOS function 45h, duplicate a handle.
; Returns the new handle, or -1 with carry set.
RH_DOS_DUP:
		push	bp		; 4682
		mov	bp, sp		; 4683
		mov	bx, word ptr [bp+4]		; 4685
		mov	ah, 45h		; 4688
		int	21h		; 468A
		jae	@@done		; 468C
		sbb	ax, ax		; 468E
@@done:
		pop	bp		; 4690
		ret	2		; 4691
ifdef IDE
		extrn	HEAP_STATUS:word
; The next three are only in the IDE and no direct call to them was found there.  The first
; calls only itself, probably a leftover.  The other two are DOS's allocate and free with
; the interface of the port's heap functions.
DOS_UNUSED:
		push	bp
		mov	bp, sp
		call	DOS_UNUSED
		pop	bp
		ret

; DOS_ALLOCATE(long size): far pascal.  DOS function 48h.  Returns a far pointer to at least
; size bytes, 0 when there is no such block (or size is 1M or more), and for size -1 the
; largest block there is.
DOS_ALLOCATE:
		push	bp
		mov	bp, sp
		sub	sp, 4
		push	ds
		mov	ax, DGROUP
		mov	ds, ax
		cmp	word ptr [bp+8], -1
		jne	@@round
		cmp	word ptr [bp+6], -1
		jne	@@round
		mov	bx, 0FFFFh		; fails with the largest size in BX; ask again for that
		mov	ax, 4800h
		int	21h
		mov	ax, 4800h
		int	21h
		mov	word ptr [bp-4], 0
		mov	word ptr [bp-2], ax
		jmp	short @@allocated
@@round:
		mov	cx, word ptr [bp+8]		; BX = the paragraphs, rounded up
		mov	bx, word ptr [bp+6]
		add	bx, 0Fh
		adc	cx, 0
		mov	bl, bh
		mov	bh, cl
		or	ch, ch
		je	@@ask
		xor	dx, dx
		xor	ax, ax
		jmp	short @@return
@@ask:
		mov	ax, 4800h
		int	21h
		mov	word ptr [bp-4], 0
		mov	word ptr [bp-2], ax
		jae	@@allocated
		xor	dx, dx
		xor	ax, ax
		jmp	short @@return
@@allocated:
		mov	dx, word ptr [bp-2]
		mov	ax, word ptr [bp-4]
@@return:
		pop	ds
		mov	sp, bp
		pop	bp
		retf	4

; DOS_FREE(void far *block): far pascal.  DOS function 49h.  Returns 0, or HEAP_STATUS when
; DOS refuses.
DOS_FREE:
		push	bp
		mov	bp, sp
		push	ds
		mov	ax, DGROUP
		mov	ds, ax
		mov	es, word ptr [bp+8]
		mov	ax, 4900h
		int	21h
		jae	@@freed
		mov	ax, word ptr ds:HEAP_STATUS
		jmp	short @@return
@@freed:
		xor	ax, ax
@@return:
		pop	ds
		pop	bp
		retf	4
endif
__OVRGROUP	dw	seg BCC_SEG_46		; 4694: the overlay manager's data segment
HEAP_PROGRAM_DS	dw	DGROUP		; 4696: the program's DS (DGROUP)
PATH_PREFIX	db	'PATH='		; 4698
PROGRAM_LOAD_SEGMENT	dw	0		; 469D: the program's load segment (PSP+10h)

; ---------------------------------------------------------------------------
; 469F __OVRINIT(start_seg, end_seg, name): far pascal (RHINIT.C's INIT_HEAP).
; start_seg..end_seg is the far heap, name a far pointer to the overlay file's
; name (0: SEGTABLE_OVR_NAME).  Does nothing if the manager is disabled or there
; are no overlays.  Opens the file (from the directory of argv[0], by its name as
; given, then along the PATH), finds the overlay data: past the MZ image, the chain
; of blocks up to the 'FBOV' one.  Keeps its offset and size, closes the file and
; installs the INT 3Fh handler (which opens it again), sets up the overlays and
; sets the heap's memory limit to the largest overlay block (the port: three
; times that, and it also knows YO files).  Returns 0, -1 (file trouble or not
; enough memory), -2 (no file), -3 (cannot read) or -4 (no overlay data).
; [bp-14h]: the header buffer.
__OVRINIT:
		push	bp		; 469F
		mov	bp, sp		; 46A0
		sub	sp, 14h		; 46A2
		push	ds		; 46A5
		mov	ds, word ptr cs:__OVRGROUP		; 46A6
		push	si		; 46AB
		push	di		; 46AC
		cmp	word ptr ds:[OVR_DISABLED], 0		; 46AD
		je	@@enabled		; 46B2
		jmp	@@ok		; 46B4
@@enabled:
		cld		; 46B7
		cmp	word ptr ds:[OVR_TRAP_INSN], 0		; 46B8
		jne	@@have_overlays		; 46BD
		jmp	@@ok		; 46BF
@@have_overlays:
		call	OVR_OPEN_IN_EXE_DIR		; 46C2
		jae	@@opened		; 46C5
		mov	ax, word ptr [bp+6]		; 46C7
		or	ax, word ptr [bp+8]		; 46CA
		jne	@@have_name		; 46CD
		mov	word ptr [bp+6], SEGTABLE_OVR_NAME		; 46CF
		mov	word ptr [bp+8],seg __SEGTABLE__		; 46D4
@@have_name:
		call	OVR_OPEN_BY_NAME		; 46D9
		jae	@@opened		; 46DC
		call	OVR_OPEN_ALONG_PATH		; 46DE
		jae	@@opened		; 46E1
		mov	ax, 0FFFEh		; 46E3: no file
		jmp	@@return		; 46E6
@@close_fail:
		push	word ptr ds:[OVR_FILE_HANDLE]		; 46E9
		call	RH_DOS_CLOSE		; 46ED
		mov	ax, 0FFFFh		; 46F0
		jmp	@@return		; 46F3
@@opened:
		mov	bx, ax		; 46F6
		mov	word ptr ds:[OVR_FILE_HANDLE], bx		; 46F8
		mov	cx, 14h		; 46FC
		call	OVR_READ_HEADER		; 46FF
		mov	cx, 0FFFDh		; 4702
		jb	@@close_fail		; 4705
		xor	ax, ax		; 4707
		xor	dx, dx		; 4709
		cmp	word ptr [bp-14h], 5A4Dh		; 470B: 'MZ'
		je	@@mz		; 4710
		mov	cx, 0FFFCh		; 4712
		jmp	@@close_fail		; 4715
@@mz:
		mov	ax, word ptr [bp-10h]		; 4717: pages
		mov	cx, word ptr [bp-12h]		; 471A: bytes in the last page
		jcxz	@@whole_pages		; 471D
		dec	ax		; 471F
@@whole_pages:
		mov	dx, 200h		; 4720
		mul	dx		; 4723
		add	ax, cx		; 4725
ifdef IDE
		add	ax, 0Fh		; the IDE's overlay data starts at a multiple of 16
		adc	dx, 0
		and	ax, 0FFF0h
endif
@@next_block:
		push	dx		; 4727: DX:AX = the next block
		push	ax		; 4728
		push	word ptr ds:[OVR_FILE_HANDLE]		; 4729
		push	dx		; 472D
		push	ax		; 472E
		xor	ax, ax		; 472F
		push	ax		; 4731
		call	RH_DOS_SEEK		; 4732
		mov	cx, 10h		; 4735
		call	OVR_READ_HEADER		; 4738
		pop	ax		; 473B
		pop	dx		; 473C
		mov	cx, 0FFFDh		; 473D
		jb	@@close_fail		; 4740
		add	ax, 10h		; 4742
		adc	dx, 0		; 4745
		cmp	word ptr [bp-14h], 4246h		; 4748: 'FB'
		mov	cx, 0FFFCh		; 474D
ifdef IDE
		je	@@block		; the jump below, written the long way round
		jmp	@@close_fail
@@block:
else
		jne	@@close_fail		; 4750
endif
		cmp	word ptr [bp-12h], 564Fh		; 4752: 'OV'
		je	@@found		; 4757
		add	ax, word ptr [bp-10h]		; 4759: skip this block
		adc	dx, word ptr [bp-0Eh]		; 475C
		jmp	@@next_block		; 475F
@@found:
		mov	word ptr ds:[OVR_DATA_OFFSET], ax		; 4761
		mov	word ptr ds:[OVR_DATA_OFFSET+2], dx		; 4764
		mov	es, word ptr cs:HEAP_PROGRAM_DS		; 4768
		mov	ax, word ptr [bp-10h]		; 476D
		mov	word ptr es:OVERLAY_DATA_SIZE, ax		; 4770
		mov	ax, word ptr [bp-0Eh]		; 4774
		mov	word ptr es:OVERLAY_DATA_SIZE+2, ax		; 4777
		push	word ptr ds:[OVR_FILE_HANDLE]		; 477B
		call	RH_DOS_CLOSE		; 477F
		mov	word ptr ds:[OVR_FILE_HANDLE], 0		; 4782
		nosmart
		call	far ptr OVR_TOGGLE_TRAP
		smart		; 4788
		mov	ax, word ptr [bp+0Ch]		; 478D
		mov	word ptr ds:[OVR_HEAP_START], ax		; 4790
		mov	ax, word ptr [bp+0Ah]		; 4793
		mov	word ptr ds:[OVR_HEAP_END], ax		; 4796
		call	OVR_INIT_SEGMENTS		; 4799
		or	ax, ax		; 479C
		jne	@@return		; 479E
		mov	ax, word ptr ds:[OVR_MAX_SIZE]		; 47A0: the largest block, paragraphs to bytes
		xor	dx, dx		; 47A3
		shl	ax, 1		; 47A5
		rcl	dx, 1		; 47A7
		shl	ax, 1		; 47A9
		rcl	dx, 1		; 47AB
		shl	ax, 1		; 47AD
		rcl	dx, 1		; 47AF
		shl	ax, 1		; 47B1
		rcl	dx, 1		; 47B3
		push	dx		; 47B5
		push	ax		; 47B6
		mov	di, dx		; 47B7
		mov	si, ax		; 47B9
		call	far ptr SET_MEMORY_LIMIT		; 47BB
		cmp	dx, di		; 47C0
		jb	@@no_memory		; 47C2
		ja	@@ok		; 47C4
		cmp	ax, si		; 47C6
		jae	@@ok		; 47C8
@@no_memory:
		mov	ax, 0FFFFh		; 47CA
		jmp	short @@return		; 47CD
@@ok:
		xor	ax, ax		; 47CF
@@return:
		pop	di		; 47D1
		pop	si		; 47D2
		pop	ds		; 47D3
		mov	sp, bp		; 47D4
		pop	bp		; 47D6
		retf	8		; 47D7

; ---------------------------------------------------------------------------
; 47DA OVR_TOGGLE_TRAP: far, no arguments (called far from this segment).
; Swaps the INT 3Fh vector with OVR_TRAP_VECTOR, then closes the overlay file if it
; is open, else opens it (OVR_FILE_NAME, read-only).  So the first call installs
; the trap handler and opens the file, the second undoes both.
OVR_TOGGLE_TRAP:
		push	bp		; 47DA
		mov	bp, sp		; 47DB
		push	ds		; 47DD
		mov	ds, word ptr cs:__OVRGROUP		; 47DE
		mov	al, byte ptr ds:[OVR_TRAP_NUMBER]		; 47E3
		mov	ah, 35h		; 47E6
		int	21h		; 47E8
		push	es		; 47EA
		push	bx		; 47EB
		push	ds		; 47EC
		mov	al, byte ptr ds:[OVR_TRAP_NUMBER]		; 47ED
		mov	dx, word ptr ds:[OVR_TRAP_VECTOR]		; 47F0
		mov	ds, word ptr ds:[OVR_TRAP_VECTOR+2]		; 47F4
		mov	ah, 25h		; 47F8
		int	21h		; 47FA
		pop	ds		; 47FC
		pop	word ptr ds:[OVR_TRAP_VECTOR]		; 47FD
		pop	word ptr ds:[OVR_TRAP_VECTOR+2]		; 4801
		cmp	word ptr ds:[OVR_FILE_HANDLE], 0		; 4805
		je	@@open		; 480A
		push	word ptr ds:[OVR_FILE_HANDLE]		; 480C
		call	RH_DOS_CLOSE		; 4810
		mov	word ptr ds:[OVR_FILE_HANDLE], 0		; 4813
		jmp	short @@done		; 4819
@@open:
		mov	ax,seg BCC_SEG_46		; 481B
		push	ax		; 481E
		mov	ax, OVR_FILE_NAME		; 481F
		push	ax		; 4822
		xor	ax, ax		; 4823
		push	ax		; 4825
		call	RH_DOS_OPEN		; 4826
		mov	word ptr ds:[OVR_FILE_HANDLE], ax		; 4829
@@done:
		pop	ds		; 482C
		pop	bp		; 482D
		retf		; 482E

; ---------------------------------------------------------------------------
; 482F OVR_SHUTDOWN: far, no arguments (HPSHUTDN.C).  Takes the trap handler out and
; closes the file, if __OVRINIT put them in.
OVR_SHUTDOWN:
		push	bp		; 482F
		mov	bp, sp		; 4830
		push	ds		; 4832
		mov	ds, word ptr cs:__OVRGROUP		; 4833
		cmp	word ptr ds:[OVR_FILE_HANDLE], 0		; 4838
		je	@@done		; 483D
		nosmart
		call	far ptr OVR_TOGGLE_TRAP
		smart		; 483F
@@done:
		pop	ds		; 4844
		pop	bp		; 4845
		retf		; 4846

; ---------------------------------------------------------------------------
; 4847 OVR_OPEN_BY_NAME: near, in __OVRINIT's frame.  Opens the name argument as
; it is.  Returns the handle in AX, or carry set.
OVR_OPEN_BY_NAME:
		push	ds		; 4847
		nosmart
		lea	di, ds:[OVR_FILE_NAME]		; 4848
		smart
		push	ds		; 484C
		pop	es		; 484D
		call	OVR_COPY_NAME_AND_OPEN		; 484E
		pop	ds		; 4851
		ret		; 4852

; ---------------------------------------------------------------------------
; 4853 OVR_OPEN_IN_EXE_DIR: near, in __OVRINIT's frame.  Under DOS 3 or later,
; takes the program's path from after its environment, keeps its directory and
; opens the name argument there.  Returns the handle in AX, or carry set (also
; under DOS 2, with AL from function 30h).
OVR_OPEN_IN_EXE_DIR:
		mov	ah, 30h		; 4853
		int	21h		; 4855
		cmp	al, 3		; 4857
		jb	@@done		; 4859
		push	ds		; 485B
		mov	ax,DGROUP		; 485C
		mov	ds, ax		; 485F
		mov	ds, word ptr ds:[ENVIRONMENT_SEG]		; 4861
		xor	si, si		; 4865
		cld		; 4867
@@skip_variable:
		lodsb		; 4868: to the empty string at the end
		or	al, al		; 4869
		jne	@@skip_variable		; 486B
		lodsb		; 486D
		or	al, al		; 486E
		jne	@@skip_variable		; 4870
		lodsw		; 4872: the string count
		nosmart
		lea	di, ds:[OVR_FILE_NAME]		; 4873
		smart
		mov	ax,seg BCC_SEG_46		; 4877
		mov	es, ax		; 487A
		mov	bx, di		; 487C
@@copy_path:
		lodsb		; 487E
		stosb		; 487F
		or	al, al		; 4880
		je	@@end_of_path		; 4882
		cmp	al, '\'		; 4884
		jne	@@copy_path		; 4886
		mov	bx, di		; 4888: after the last backslash
		jmp	@@copy_path		; 488A
@@end_of_path:
		mov	di, bx		; 488C
		call	OVR_COPY_NAME_AND_OPEN		; 488E
		pop	ds		; 4891
@@done:
		ret		; 4892

; ---------------------------------------------------------------------------
; 4893 OVR_OPEN_ALONG_PATH: near, in __OVRINIT's frame.  Finds PATH= in the
; environment and tries the name argument in each of its directories.  Returns the
; handle in AX, or carry set.
OVR_OPEN_ALONG_PATH:
		push	ds		; 4893
		mov	ax,DGROUP		; 4894
		mov	ds, ax		; 4897
		mov	ds, word ptr ds:[ENVIRONMENT_SEG]		; 4899
		xor	si, si		; 489D
@@compare:
		mov	di, offset PATH_PREFIX		; 489F
		push	cs		; 48A2
		pop	es		; 48A3
		mov	cx, 5		; 48A4
		cld		; 48A7
		repe cmpsb		; 48A8
		je	@@next_dir		; 48AA
		dec	si		; 48AC
@@skip_variable:
		lodsb		; 48AD
		or	al, al		; 48AE
		jne	@@skip_variable		; 48B0
		cmp	al, byte ptr [si]		; 48B2: the empty string: no PATH
		jne	@@compare		; 48B4
@@fail:
		pop	ds		; 48B6
		stc		; 48B7
		ret		; 48B8
@@next_dir:
		cmp	byte ptr [si], 0		; 48B9
		je	@@fail		; 48BC
		nosmart
		lea	di, ds:[OVR_FILE_NAME]		; 48BE
		smart
		mov	ax,seg BCC_SEG_46		; 48C2
		mov	es, ax		; 48C5
		xor	al, al		; 48C7
@@copy_dir:
		mov	ah, al		; 48C9
		lodsb		; 48CB
		or	al, al		; 48CC
		je	@@last_dir		; 48CE
		cmp	al, ';'		; 48D0
		je	@@end_of_dir		; 48D2
		stosb		; 48D4
		jmp	@@copy_dir		; 48D5
@@last_dir:
		dec	si		; 48D7
@@end_of_dir:
		cmp	ah, ':'		; 48D8
		je	@@try		; 48DB
		cmp	ah, '\'		; 48DD
		je	@@try		; 48E0
		mov	al, '\'		; 48E2
		stosb		; 48E4
@@try:
		push	ds		; 48E5
		push	si		; 48E6
		call	OVR_COPY_NAME_AND_OPEN		; 48E7
		pop	si		; 48EA
		pop	ds		; 48EB
		jb	@@next_dir		; 48EC
		pop	ds		; 48EE
		ret		; 48EF

; ---------------------------------------------------------------------------
; 48F0 OVR_COPY_NAME_AND_OPEN: near, in __OVRINIT's frame.  Appends the name
; argument (up to 12 characters) at ES:DI, then opens OVR_FILE_NAME read-only.
; Returns the handle in AX, or carry set.
OVR_COPY_NAME_AND_OPEN:
		lds	si, dword ptr [bp+6]		; 48F0
		mov	ax, ds		; 48F3
		or	ax, si		; 48F5
		je	@@open		; 48F7
		mov	cx, 0Ch		; 48F9
@@copy:
		lodsb		; 48FC
		stosb		; 48FD
		or	al, al		; 48FE
		je	@@open		; 4900
		loop	@@copy		; 4902
		sub	al, al		; 4904
		stosb		; 4906
@@open:
		mov	ax,seg BCC_SEG_46		; 4907
		push	ax		; 490A
		mov	ax, OVR_FILE_NAME		; 490B
		push	ax		; 490E
		xor	ax, ax		; 490F
		push	ax		; 4911
		call	RH_DOS_OPEN		; 4912
		ret		; 4915

; ---------------------------------------------------------------------------
; 4916 OVR_READ_HEADER: near, in __OVRINIT's frame.  Reads CX bytes of the
; overlay file into the header buffer at [bp-14h].  Carry set on error.
OVR_READ_HEADER:
		push	word ptr ds:[OVR_FILE_HANDLE]		; 4916
		push	ss		; 491A
		nosmart
		lea	ax, [bp-14h]		; 491B
		smart
		push	ax		; 491E
		push	cx		; 491F
		call	RH_DOS_READ		; 4920
		ret		; 4923

; ---------------------------------------------------------------------------
; 4924 OVR_INIT_SEGMENTS: near, DS = __OVRGROUP.  Notes the program's load segment
; (PSP+10h) in PROGRAM_LOAD_SEGMENT.  For each overlay in TLINK's segment table:
; links its header into the list that starts at BCC_SEG_47, makes its file position
; absolute, sets OVR_LOAD_SEGMENT as its loader and makes a heap block for it with
; no memory yet (ALLOC_BANK5_NODE, handle at OVH_HANDLE, callback OVR_HEAP_EVENT), of
; its code and fixups, or its code alone when both do not fit 64K.  A header marked
; 0FFh is unlinked again and gets no block (the port gives it one).  Sets
; OVR_MAX_SIZE to the largest block in paragraphs plus 2 and makes the fixup buffer
; (POOL_INIT) for the largest separate fixups.  Unlike the port it does not tell
; OVR_HEAP_HOOK and leaves the entries as int 3Fh.
; Returns AX = 0; stops the program (abort, 0F000h) if a block cannot be made.
OVR_INIT_SEGMENTS:
		mov	ax,DGROUP		; 4924
		mov	es, ax		; 4927
		mov	ax, word ptr es:[PROGRAM_PSP]		; 4929
		add	ax, 10h		; 492D
		mov	word ptr cs:PROGRAM_LOAD_SEGMENT, ax		; 4930: the PSP is 10h paragraphs below the image
		mov	ax,seg BCC_SEG_47		; 4934
		mov	es, ax		; 4937
		xor	bx, bx		; 4939: the largest block
		xor	di, di		; 493B: the largest separate fixups
		nosmart
		lea	si, ds:[OVR_SEGMENT_TABLE]		; 493D
		smart
@@entry:
		test	word ptr [si+SEGTAB_FLAGS], SEGTAB_OVERLAY		; 4941
		je	@@skip		; 4946
		cmp	word ptr [si+SEGTAB_MAX_OFFSET], 0		; 4948
		jne	@@overlay		; 494C
@@skip:
		jmp	@@next		; 494E
@@overlay:
		mov	ax, word ptr [si]		; 4951: SEGTAB_SEGMENT: the header
		push	es		; 4953
		mov	word ptr es:[OVH_NEXT], ax		; 4954: link it after the previous header
		mov	es, ax		; 4958
		cmp	byte ptr es:[OVH_FLAGS], 0FFh		; 495A
		jne	@@set_up		; 4960
		pop	es		; 4962
		mov	word ptr es:[OVH_NEXT], 0		; 4963: not set up: unlink it again
		jmp	@@next		; 496A
@@set_up:
		pop	ax		; 496D
		mov	word ptr es:[OVH_LOADER], offset OVR_LOAD_SEGMENT		; 496E
		mov	ax, word ptr ds:[OVR_DATA_OFFSET]		; 4975
		mov	dx, word ptr ds:[OVR_DATA_OFFSET+2]		; 4978
		add	word ptr es:[OVH_FILE_POS], ax		; 497C
		adc	word ptr es:[OVH_FILE_POS+2], dx		; 4981
		mov	dx, word ptr es:[OVH_CODE_SIZE]		; 4986
		add	dx, word ptr es:[OVH_FIXUP_SIZE]		; 498B
		jae	@@size_known		; 4990
		mov	dx, word ptr es:[OVH_CODE_SIZE]		; 4992: fixups apart
		cmp	di, word ptr es:[OVH_FIXUP_SIZE]		; 4997
		jae	@@size_known		; 499C
		mov	di, word ptr es:[OVH_FIXUP_SIZE]		; 499E
@@size_known:
		cmp	bx, dx		; 49A3
		jae	@@not_larger		; 49A5
		mov	bx, dx		; 49A7
@@not_larger:
		push	es		; 49A9
		push	bx		; 49AA
		push	es		; 49AB
		mov	ax, OVH_HANDLE		; 49AC
		push	ax		; 49AF
		push	dx		; 49B0
		mov	ax,CODE2		; 49B1
		push	ax		; 49B4
		mov	ax, offset OVR_HEAP_EVENT		; 49B5
		push	ax		; 49B8
		call	far ptr ALLOC_BANK5_NODE		; 49B9
		pop	bx		; 49BE
		pop	es		; 49BF
		or	ax, ax		; 49C0
		je	@@next		; 49C2
		mov	ax, 0F000h		; 49C4
		jmp	far ptr _abort		; 49C7
@@next:
		add	si, SEGTAB_SIZE		; 49CC
		cmp	si, OVR_SEGMENT_TABLE_END		; 49CF
		jae	@@last		; 49D3
		jmp	@@entry		; 49D5
@@last:
		xor	ax, ax		; 49D8
		add	bx, 0Fh		; 49DA: bytes to paragraphs
		mov	cl, 4		; 49DD
		shr	bx, cl		; 49DF
		add	bx, 2		; 49E1
		mov	word ptr ds:[OVR_MAX_SIZE], bx		; 49E4
		or	di, di		; 49E8
		je	@@done		; 49EA
		mov	ax,seg BCC_SEG_46		; 49EC
		push	ax		; 49EF
		mov	ax, OVR_FIXUP_BUFFER		; 49F0
		push	ax		; 49F3
		push	di		; 49F4
		call	far ptr POOL_INIT		; 49F5
@@done:
		ret		; 49FA

; ---------------------------------------------------------------------------
; 49FB OVR_READ_AT_OFFSET(header, segment, size): near pascal, segment and size
; longs of which the low words count (RHAPI.C: target, key, limit).  Reads, from
; header's file position on, the overlays that start before that position plus
; size paragraphs, into memory at segment, and chains the headers it read through
; OVH_CHAIN (the last one read gets 0).  Returns 0, or -1 if there was nothing to
; read or the read failed.  The port takes a linear address instead of the segment.
OVR_READ_AT_OFFSET:
		push	bp		; 49FB
		mov	bp, sp		; 49FC
		push	ds		; 49FE
		mov	ds, word ptr cs:__OVRGROUP		; 49FF
		push	si		; 4A04
		push	di		; 4A05
		mov	cx, word ptr [bp+0Ch]		; 4A06: header
		mov	word ptr ds:[OVR_CURRENT_HEADER], cx		; 4A09
		mov	ds, cx		; 4A0D
		mov	si, word ptr ds:[OVH_FILE_POS]		; 4A0F
		mov	di, word ptr ds:[OVH_FILE_POS+2]		; 4A13
		mov	ax, word ptr [bp+4]		; 4A17: size, paragraphs
		mov	dx, 10h		; 4A1A
		mul	dx		; 4A1D
		add	si, ax		; 4A1F: DI:SI = the end position
		adc	di, dx		; 4A21
		xor	bx, bx		; 4A23
@@follow:
		mov	ds, cx		; 4A25
		mov	cx, word ptr ds:[OVH_NEXT]		; 4A27
		jcxz	@@last		; 4A2B
		mov	es, cx		; 4A2D
		mov	ax, word ptr es:[OVH_FILE_POS]		; 4A2F
		mov	dx, word ptr es:[OVH_FILE_POS+2]		; 4A33
		sub	ax, si		; 4A38
		sbb	dx, di		; 4A3A
		jns	@@last		; 4A3C: it starts at the end or later
		mov	word ptr ds:[OVH_CHAIN], cx		; 4A3E
		mov	bx, ds		; 4A42
		jmp	@@follow		; 4A44
@@last:
		or	bx, bx		; 4A46
		je	@@fail		; 4A48
		mov	si, word ptr ds:[OVH_FILE_POS]		; 4A4A: read up to this one
		mov	di, word ptr ds:[OVH_FILE_POS+2]		; 4A4E
		mov	ds, bx		; 4A52
		mov	word ptr ds:[OVH_CHAIN], 0		; 4A54
		mov	ds, word ptr cs:__OVRGROUP		; 4A5A
		mov	ax, word ptr [bp+8]		; 4A5F: the destination segment
		mov	es, word ptr ds:[OVR_CURRENT_HEADER]		; 4A62
		mov	dx, word ptr es:[OVH_FILE_POS]		; 4A66
		mov	cx, word ptr es:[OVH_FILE_POS+2]		; 4A6B
		sub	si, dx		; 4A70
		sbb	di, cx		; 4A72
		call	OVR_SEEK_AND_READ		; 4A74
		jae	@@ok		; 4A77
@@fail:
		mov	ax, 0FFFFh		; 4A79
		jmp	short @@done		; 4A7C
@@ok:
		xor	ax, ax		; 4A7E
@@done:
		pop	di		; 4A80
		pop	si		; 4A81
		pop	ds		; 4A82
		pop	bp		; 4A83
		ret	0Ah		; 4A84

; ---------------------------------------------------------------------------
; 4A87 __OvrPrepare: near, ES = an overlay header whose code has just been put in
; its block (RHAPI.C's ADOPT_EXTERNAL_REGIONS).  The code becomes the loaded copy
; (OVH_LOADED = OVH_HANDLE) and gets its fixups applied: they follow the code, at
; OVH_LOADED:OVH_CODE_SIZE (OVR_RELOCATE_LOADED), or as a normalized segment:offset
; when code and fixups pass 64K.  Then the entries are patched to jmp far, the block
; names its header (BLOCK_OWNER), and OVR_HEAP_HOOK is told (AX = BX = -1).
; The port locks the descriptor meanwhile and reaches the fixups through a scratch
; selector.
__OvrPrepare:
		push	ds		; 4A87
		push	si		; 4A88
		push	di		; 4A89
		mov	ds, word ptr cs:__OVRGROUP		; 4A8A
		mov	di, word ptr es:[OVH_HANDLE]		; 4A8F
		mov	word ptr es:[OVH_LOADED], di		; 4A94
		mov	cx, word ptr es:[OVH_FIXUP_SIZE]		; 4A99
		jcxz	@@patch		; 4A9E
		mov	ax, word ptr es:[OVH_CODE_SIZE]		; 4AA0
		add	ax, cx		; 4AA4
		jae	@@fits		; 4AA6
		push	cx		; 4AA8
		mov	ax, word ptr es:[OVH_CODE_SIZE]		; 4AA9: fixups at segment+size/16 : size%16
		mov	si, ax		; 4AAD
		and	si, 0Fh		; 4AAF
		mov	cl, 4		; 4AB2
		shr	ax, cl		; 4AB4
		add	ax, word ptr es:[OVH_LOADED]		; 4AB6
		pop	cx		; 4ABB
		call	OVR_RELOCATE		; 4ABC
		jmp	short @@patch		; 4ABF
@@fits:
		call	OVR_RELOCATE_LOADED		; 4AC1
@@patch:
		call	OVR_PATCH_TRAPS		; 4AC4
		mov	ax, word ptr es:[OVH_LOADED]		; 4AC7
		dec	ax		; 4ACB
		mov	ds, ax		; 4ACC
		mov	word ptr ds:[BLOCK_OWNER], es		; 4ACE: the block names its header
		mov	ax, 0FFFFh		; 4AD2
		mov	bx, ax		; 4AD5
		mov	ds, word ptr cs:__OVRGROUP		; 4AD7
		call	dword ptr ds:[OVR_HEAP_HOOK]		; 4ADC
		pop	di		; 4AE0
		pop	si		; 4AE1
		pop	ds		; 4AE2
		ret		; 4AE3

; ---------------------------------------------------------------------------
; 4AE4 LINEAR_TO_PARAGRAPHS: near.  DX:AX, a linear address, as a paragraph number
; in AX.  Nothing calls it.
LINEAR_TO_PARAGRAPHS:
		mov	cl, 4		; 4AE4
		shr	ax, cl		; 4AE6
		ror	dx, cl		; 4AE8
		and	dx, 0F000h		; 4AEA
		or	ax, dx		; 4AEE
		ret		; 4AF0

; ---------------------------------------------------------------------------
; 4AF1 OVR_LOAD_OVERLAY_FAR: far, ES = an overlay header.  OVR_LOAD_SEGMENT with
; DS = __OVRGROUP.  Nothing in this file calls it; its name is the one symbols.tsv
; gives it.
OVR_LOAD_OVERLAY_FAR:
		push	ds		; 4AF1
		mov	ax,seg BCC_SEG_46		; 4AF2
		mov	ds, ax		; 4AF5
		call	OVR_LOAD_SEGMENT		; 4AF7
		pop	ds		; 4AFA
		retf		; 4AFB

; ---------------------------------------------------------------------------
; 4AFC OVR_SEEK_AND_READ: near, DS = __OVRGROUP.  Reads DI:SI bytes of the overlay
; file from offset CX:DX into memory at segment AX, 0FFF0h bytes at a time, moving
; the segment on by 0FFFh paragraphs after each piece (the port moves a selector's
; base).  Carry set on error.
OVR_SEEK_AND_READ:
		push	ax		; 4AFC
		push	word ptr ds:[OVR_FILE_HANDLE]		; 4AFD
		push	cx		; 4B01
		push	dx		; 4B02
		xor	ax, ax		; 4B03
		push	ax		; 4B05
		call	RH_DOS_SEEK		; 4B06
		mov	bx, word ptr ds:[OVR_FILE_HANDLE]		; 4B09
		pop	ax		; 4B0D
		push	ds		; 4B0E
		mov	ds, ax		; 4B0F
		jmp	short @@piece		; 4B11
@@advance:
		mov	ax, ds		; 4B13
		add	ax, 0FFFh		; 4B15
		mov	ds, ax		; 4B18
@@piece:
		mov	cx, 0FFF0h		; 4B1A
		or	di, di		; 4B1D
		jne	@@read		; 4B1F
		mov	cx, si		; 4B21: the rest
@@read:
		push	bx		; 4B23
		push	bx		; 4B24
		push	ds		; 4B25
		xor	ax, ax		; 4B26
		push	ax		; 4B28
		push	cx		; 4B29
		call	RH_DOS_READ		; 4B2A
		pop	bx		; 4B2D
		jb	@@done		; 4B2E
		sub	si, ax		; 4B30
		sbb	di, 0		; 4B32
		mov	ax, si		; 4B35
		or	ax, di		; 4B37
		jne	@@advance		; 4B39
@@done:
		pop	ds		; 4B3B
		ret		; 4B3C

; ---------------------------------------------------------------------------
; 4B3D OVR_RELOCATE_LOADED: near, ES = a loaded overlay's header, CX = bytes of
; fixups.  The fixups follow the code in its block.
; 4B4A OVR_RELOCATE: near, the same with the fixups at AX:SI.
; Each fixup is the offset of a segment word in the code; the word holds a segment
; number (times 8) with flags in its low bits, and becomes that segment's paragraph
; from __SEGTABLE__.  With flag 1 the word may be part of a pushed far address
; (OVR_FIX_THUNK).  The port also handles a flag 4 (far pointers to an entry) that
; this code does not have.
OVR_RELOCATE_LOADED:
		push	ds		; 4B3D
		push	es		; 4B3E
		mov	si, word ptr es:[OVH_CODE_SIZE]		; 4B3F
		mov	ax, word ptr es:[OVH_LOADED]		; 4B44
		jmp	short OVR_RELOCATE_ENTRY		; 4B48
OVR_RELOCATE:
		push	ds		; 4B4A
		push	es		; 4B4B
OVR_RELOCATE_ENTRY:
		mov	ds, ax		; 4B4C
		mov	es, word ptr es:[OVH_LOADED]		; 4B4E
		shr	cx, 1		; 4B53
		cld		; 4B55
@@fixup:
		lodsw		; 4B56
		mov	bx, ax		; 4B57
		mov	di, word ptr es:[bx]		; 4B59: segment number and flags
		push	ds		; 4B5C
		mov	ax,seg __SEGTABLE__		; 4B5D
		mov	ds, ax		; 4B60
		mov	ax, di		; 4B62
		and	di, 0FFF8h		; 4B64
		mov	dx, word ptr [di]		; 4B67: its paragraph
		mov	word ptr es:[bx], dx		; 4B69
		test	ax, 1		; 4B6C
		je	@@next		; 4B6F
		call	OVR_FIX_THUNK		; 4B71
@@next:
		pop	ds		; 4B74
		loop	@@fixup		; 4B75
		pop	es		; 4B77
		pop	ds		; 4B78
		ret		; 4B79

; ---------------------------------------------------------------------------
; 4B7A OVR_FIX_THUNK: near, from OVR_RELOCATE.  ES:BX = the fixed segment word, DX
; its segment.  If the word is the immediate of "mov r16, segment / push r16 /
; mov r16, offset / push r16" (the same register throughout), and the segment is an
; overlay header with an entry whose offset is that offset, the offset becomes the
; entry's offset in the header.  Here the entries are still "int 3Fh, offset", so
; the offset is compared at entry+2; the port compares a jmp far's target at +1.
OVR_FIX_THUNK:
		push	cx		; 4B7A
		mov	ds, dx		; 4B7B
		mov	ah, byte ptr es:[bx-1]		; 4B7D: mov r16, imm16
		mov	al, ah		; 4B81
		and	ax, 0F807h		; 4B83
		cmp	ah, 0B8h		; 4B86
		jne	@@done		; 4B89
		mov	cx, ax		; 4B8B
		mov	ah, byte ptr es:[bx+2]		; 4B8D: push r16
		mov	al, ah		; 4B91
		and	ax, 0F807h		; 4B93
		cmp	ah, 50h		; 4B96
		jne	@@done		; 4B99
		cmp	al, cl		; 4B9B
		jne	@@done		; 4B9D
		mov	dx, ax		; 4B9F
		mov	ah, byte ptr es:[bx+3]		; 4BA1: mov r16, imm16
		mov	al, ah		; 4BA5
		and	ax, 0F807h		; 4BA7
		cmp	cx, ax		; 4BAA
		jne	@@done		; 4BAC
		mov	ah, byte ptr es:[bx+6]		; 4BAE: push r16
		mov	al, ah		; 4BB2
		and	ax, 0F807h		; 4BB4
		cmp	ax, dx		; 4BB7
		jne	@@done		; 4BB9
		mov	di, OVH_ENTRIES		; 4BBB
		mov	cx, word ptr ds:[OVH_ENTRY_COUNT]		; 4BBE
		mov	ax, word ptr es:[bx+4]		; 4BC2: the offset
@@search:
		cmp	ax, word ptr [di+2]		; 4BC6: an unpatched entry's offset
		je	@@found		; 4BC9
		add	di, OVH_ENTRY_SIZE		; 4BCB
		loop	@@search		; 4BCE
		jmp	short @@not_found		; 4BD0
@@found:
		mov	word ptr es:[bx+4], di		; 4BD2
@@done:
		pop	cx		; 4BD6
		ret		; 4BD7
@@not_found:
		pop	cx		; 4BD8
		ret		; 4BD9

; ---------------------------------------------------------------------------
; 4BDA OVR_LOAD_SEGMENT: near, ES = an overlay header, DS = __OVRGROUP; the
; header's OVH_LOADER.  Reads its code and fixups into its loaded block and
; applies the fixups.  Carry set on a read error.
OVR_LOAD_SEGMENT:
		mov	si, word ptr es:[OVH_CODE_SIZE]		; 4BDA
		xor	di, di		; 4BDF
		add	si, word ptr es:[OVH_FIXUP_SIZE]		; 4BE1
		adc	di, 0		; 4BE6
		mov	dx, word ptr es:[OVH_FILE_POS]		; 4BE9
		mov	cx, word ptr es:[OVH_FILE_POS+2]		; 4BEE
		mov	ax, word ptr es:[OVH_LOADED]		; 4BF3
		call	OVR_SEEK_AND_READ		; 4BF7
		jb	@@done		; 4BFA
		mov	cx, word ptr es:[OVH_FIXUP_SIZE]		; 4BFC
		jcxz	@@ok		; 4C01
		call	OVR_RELOCATE_LOADED		; 4C03
@@ok:
		clc		; 4C06
@@done:
		ret		; 4C07

; ---------------------------------------------------------------------------
; 4C08 OVR_TRAP_HANDLER: the INT 3Fh handler, installed from OVR_TRAP_VECTOR.  An
; entry of an overlay that is not loaded is "int 3Fh, offset": the return address
; points at the offset word in the header, and the return segment is the header.
; Stops the program (abort, 0F001h) if SP is odd.  Makes the overlay resident
; (OVR_MAKE_RESIDENT) and points the return address back 2 bytes, at the entry, now
; a jmp far, so the call goes on into the overlay.  If that leaves offset 0, the
; header's own int 3Fh was hit: a return into an overlay that was discarded
; (OVR_UNPATCH_TRAPS pointed its frame there), which the load fixes like any other
; return frame.  For a call through an entry, the word above the interrupt frame
; trades places with the saved BP during the load, so that the scan of return
; frames starts at the caller's.  Then tells OVR_HEAP_HOOK: AX = 8 if the overlay had
; to be loaded, else 0; BX = the offset.
OVR_TRAP_HANDLER:
		push	bp		; 4C08
		mov	bp, sp		; 4C09
		test	bp, 1		; 4C0B
		je	@@even		; 4C0F
		mov	ax, 0F001h		; 4C11
		jmp	far ptr _abort		; 4C14
@@even:
		push	ax		; 4C19
		push	bx		; 4C1A
		push	cx		; 4C1B
		push	dx		; 4C1C
		push	si		; 4C1D
		push	di		; 4C1E
		push	ds		; 4C1F
		push	es		; 4C20
		mov	ax,seg BCC_SEG_46		; 4C21
		mov	ds, ax		; 4C24
		sti		; 4C26
		les	bx, dword ptr [bp+2]		; 4C27: ES:BX = the entry's offset word
		push	word ptr es:[bx]		; 4C2A
		sub	word ptr [bp+2], 2		; 4C2D: back to the entry
		jne	@@entry_call		; 4C31
		call	OVR_MAKE_RESIDENT		; 4C33
		jmp	short @@tell_hook		; 4C36
@@entry_call:
		add	bp, 6		; 4C38
		mov	ax, word ptr [bp]		; 4C3B
		xchg	word ptr [bp-6], ax		; 4C3E
		mov	word ptr [bp], ax		; 4C41
		call	OVR_MAKE_RESIDENT		; 4C44
		mov	ax, word ptr [bp]		; 4C47
		xchg	word ptr [bp-6], ax		; 4C4A
		mov	word ptr [bp], ax		; 4C4D
@@tell_hook:
		pop	bx		; 4C50
		mov	al, byte ptr es:[OVH_FLAGS]		; 4C51
		and	al, OVH_WAS_UNLOADED		; 4C55
		and	byte ptr es:[OVH_FLAGS], not OVH_WAS_UNLOADED		; 4C57
		cbw		; 4C5D
		mov	ds, word ptr cs:__OVRGROUP		; 4C5E
		call	dword ptr ds:[OVR_HEAP_HOOK]		; 4C63
		pop	es		; 4C67
		pop	ds		; 4C68
		pop	di		; 4C69
		pop	si		; 4C6A
		pop	dx		; 4C6B
		pop	cx		; 4C6C
		pop	bx		; 4C6D
		pop	ax		; 4C6E
		pop	bp		; 4C6F
		iret		; 4C70

; ---------------------------------------------------------------------------
; 4C71 OVR_MAKE_RESIDENT: near, ES = an overlay header (the port gets its code
; selector and XORs it with 8).  Notes in OVH_FLAGS if the code was not loaded, and
; has the heap give the block memory (HEAP_MODE_SET_BIT13, which loads it through
; OVR_HEAP_EVENT).  Then OVH_LOADED = OVH_HANDLE, the block names its header
; (BLOCK_OWNER) and the entries are patched to jmp far.  Stops the program (abort,
; 0F004h) if the heap fails.
OVR_MAKE_RESIDENT:
		cmp	word ptr es:[OVH_LOADED], 0		; 4C71
		je	@@unloaded		; 4C77
		jmp	short @@load		; 4C79
@@unloaded:
		or	byte ptr es:[OVH_FLAGS], OVH_WAS_UNLOADED		; 4C7B
@@load:
		push	es		; 4C81
		push	es		; 4C82
		mov	ax, OVH_HANDLE		; 4C83
		push	ax		; 4C86
		call	far ptr HEAP_MODE_SET_BIT13		; 4C87
		pop	es		; 4C8C
		or	ax, ax		; 4C8D
		jne	@@fail		; 4C8F
		mov	ax, word ptr es:[OVH_HANDLE]		; 4C91
		mov	word ptr es:[OVH_LOADED], ax		; 4C95
		push	ds		; 4C99
		dec	ax		; 4C9A
		mov	ds, ax		; 4C9B
		mov	word ptr ds:[BLOCK_OWNER], es		; 4C9D
		pop	ds		; 4CA1
		call	OVR_PATCH_TRAPS		; 4CA2
		ret		; 4CA5
@@fail:
		mov	ax, 0F004h		; 4CA6
		jmp	far ptr _abort		; 4CA9

; ---------------------------------------------------------------------------
; 4CAE OVR_PRELOAD_SEGMENT(header): far pascal (HEAPMAIN.C's PIN_SEGMENT).  Makes an
; overlay resident unless it is loaded and its handle is 1000h or above, and tells
; OVR_HEAP_HOOK as the trap handler does (BX = -1).  Name from symbols.tsv.
OVR_PRELOAD_SEGMENT:
		push	bp		; 4CAE
		mov	bp, sp		; 4CAF
		push	ds		; 4CB1
		mov	ds, word ptr cs:__OVRGROUP		; 4CB2
		push	si		; 4CB7
		push	di		; 4CB8
		mov	es, word ptr [bp+6]		; 4CB9
		cmp	word ptr es:[OVH_LOADED], 0		; 4CBC
		je	@@load		; 4CC2
		cmp	word ptr es:[OVH_HANDLE], 1000h		; 4CC4
		jae	@@done		; 4CCB
@@load:
		call	OVR_MAKE_RESIDENT		; 4CCD
		mov	bx, 0FFFFh		; 4CD0
		mov	al, byte ptr es:[OVH_FLAGS]		; 4CD3
		and	al, OVH_WAS_UNLOADED		; 4CD7
		and	byte ptr es:[OVH_FLAGS], not OVH_WAS_UNLOADED		; 4CD9
		cbw		; 4CDF
		mov	ds, word ptr cs:__OVRGROUP		; 4CE0
		call	dword ptr ds:[OVR_HEAP_HOOK]		; 4CE5
@@done:
		pop	di		; 4CE9
		pop	si		; 4CEA
		pop	ds		; 4CEB
		pop	bp		; 4CEC
		retf	2		; 4CED

; ---------------------------------------------------------------------------
; 4CF0 OVR_PATCH_TRAPS: near, ES = an overlay header (heap event 7).  If its entries
; are still "int 3Fh, offset", points the return frames that name the header at the
; loaded code (OVR_FIX_RETURNS) and rewrites each entry as
; "jmp far offset:OVH_LOADED".
OVR_PATCH_TRAPS:
		cmp	word ptr es:[OVH_ENTRY_COUNT], 0		; 4CF0
		jne	@@have_entries		; 4CF6
		ret		; 4CF8
@@have_entries:
		cmp	byte ptr es:[OVH_ENTRIES], 0EAh		; 4CF9
		je	@@done		; 4CFF
		mov	cx, word ptr es:[OVH_RETURN_LIST]		; 4D01
		jcxz	@@no_returns		; 4D06
		mov	ax, word ptr es:[OVH_LOADED]		; 4D08
		mov	dx, es		; 4D0C
		call	OVR_FIX_RETURNS		; 4D0E
@@no_returns:
		mov	bx, word ptr es:[OVH_LOADED]		; 4D11
		mov	cx, word ptr es:[OVH_ENTRY_COUNT]		; 4D16
		mov	di, OVH_ENTRIES		; 4D1B
		cld		; 4D1E
@@entry:
		mov	dx, word ptr es:[di+2]		; 4D1F: the offset
		mov	al, 0EAh		; 4D23
		stosb		; 4D25
		mov	ax, dx		; 4D26
		stosw		; 4D28
		mov	ax, bx		; 4D29
		stosw		; 4D2B
		loop	@@entry		; 4D2C
@@done:
		ret		; 4D2E

; ---------------------------------------------------------------------------
; 4D2F OVR_UNPATCH_TRAPS: near, ES = an overlay header (heap event 6, and the first
; step of a discard).  The reverse of OVR_PATCH_TRAPS: points the return frames that
; name the loaded code back at the header, keeping the first in OVH_RETURN_LIST,
; and rewrites each entry as "int 3Fh, offset, 0".
OVR_UNPATCH_TRAPS:
		cmp	byte ptr es:[OVH_ENTRIES], 0CDh		; 4D2F
		je	@@done		; 4D35
		mov	ax, es		; 4D37
		mov	dx, word ptr es:[OVH_LOADED]		; 4D39
		xor	cx, cx		; 4D3E
		call	OVR_FIX_RETURNS		; 4D40
		mov	word ptr es:[OVH_RETURN_LIST], cx		; 4D43
		mov	cx, word ptr es:[OVH_ENTRY_COUNT]		; 4D48
		mov	di, OVH_ENTRIES		; 4D4D
		cld		; 4D50
@@entry:
		mov	dx, word ptr es:[di+1]		; 4D51: the jmp far's offset
		mov	ax, word ptr ds:[OVR_TRAP_INSN]		; 4D55
		stosw		; 4D58
		mov	ax, dx		; 4D59
		stosw		; 4D5B
		xor	al, al		; 4D5C
		stosb		; 4D5E
		loop	@@entry		; 4D5F
@@done:
		ret		; 4D61

; ---------------------------------------------------------------------------
; 4D62 OVR_FIX_RETURNS: near.  OVR_SCAN_RETURNS, then, if a frame was changed,
; swaps CX with the first one's return offset.
OVR_FIX_RETURNS:
		call	OVR_SCAN_RETURNS		; 4D62
		or	bx, bx		; 4D65
		je	@@done		; 4D67
		xchg	word ptr ss:[bx+2], cx		; 4D69
@@done:
		ret		; 4D6D

; ---------------------------------------------------------------------------
; 4D6E OVR_SCAN_RETURNS: near.  Walks the chain of BP frames on the stack from
; BP and, in each frame whose return segment is DX, puts AX instead (frames
; whose saved BP has bit 0 set are not checked).  Returns BX = the first frame
; changed, or 0.
OVR_SCAN_RETURNS:
		xor	bx, bx		; 4D6E
		push	cx		; 4D70
		push	bp		; 4D71
		jmp	short @@frame		; 4D72
@@link:
		shl	cx, 1		; 4D74
		mov	bp, cx		; 4D76
@@frame:
		mov	cx, word ptr [bp]		; 4D78
		shr	cx, 1		; 4D7B
		je	@@done		; 4D7D
		jb	@@link		; 4D7F
		cmp	dx, word ptr [bp+4]		; 4D81
		jne	@@link		; 4D84
		mov	word ptr [bp+4], ax		; 4D86
		or	bx, bx		; 4D89
		jne	@@link		; 4D8B
		mov	bx, bp		; 4D8D
		jmp	@@link		; 4D8F
@@done:
		pop	bp		; 4D91
		pop	cx		; 4D92
		ret		; 4D93

; ---------------------------------------------------------------------------
; 4D94 OVR_SPACE_LEFT, 4DB0 OVR_CODE_PARAGRAPHS, 4DBC OVR_LOAD_PARAGRAPHS: size
; routines, in paragraphs; nothing calls them.  OVR_SPACE_LEFT: the current
; header's loaded segment, or OVR_HEAP_END (then carry set), less OVR_AREA_BASE.
; OVR_CODE_PARAGRAPHS: AX = the paragraphs of ES's code (plus a spare byte).
; OVR_LOAD_PARAGRAPHS: the same in AX, and DX = that plus the fixups' paragraphs.
OVR_SPACE_LEFT:
		mov	ax, word ptr ds:[OVR_CURRENT_HEADER]		; 4D94
		or	ax, ax		; 4D97
		je	@@from_limit		; 4D99
		mov	es, ax		; 4D9B
		mov	ax, word ptr es:[OVH_LOADED]		; 4D9D
		sub	ax, word ptr ds:[OVR_AREA_BASE]		; 4DA1
		jae	@@done		; 4DA5
@@from_limit:
		mov	ax, word ptr ds:[OVR_HEAP_END]		; 4DA7
		sub	ax, word ptr ds:[OVR_AREA_BASE]		; 4DAA
		stc		; 4DAE
@@done:
		ret		; 4DAF
OVR_CODE_PARAGRAPHS:
		mov	ax, word ptr es:[OVH_CODE_SIZE]		; 4DB0
		add	ax, 11h		; 4DB4
		mov	cl, 4		; 4DB7
		shr	ax, cl		; 4DB9
		ret		; 4DBB
OVR_LOAD_PARAGRAPHS:
		mov	cl, 4		; 4DBC
		mov	ax, word ptr es:[OVH_CODE_SIZE]		; 4DBE
		add	ax, 11h		; 4DC2
		shr	ax, cl		; 4DC5
		mov	dx, word ptr es:[OVH_FIXUP_SIZE]		; 4DC7
		add	dx, 0Fh		; 4DCC
		shr	dx, cl		; 4DCF
		add	dx, ax		; 4DD1
		ret		; 4DD3

; ---------------------------------------------------------------------------
; 4DD4 OVR_SEGMENT_TO_STUB: far (SET_JUMP calls it).  AX = a segment.  If it lies
; in the heap (OVR_HEAP_START..OVR_HEAP_END) and its handle item is an overlay
; header whose loaded code is AX, returns the header in AX; else AX = 0 and carry
; set.  The port tests the heap's selector range instead.
OVR_SEGMENT_TO_STUB:
		push	ds		; 4DD4
		push	es		; 4DD5
		mov	ds, word ptr cs:__OVRGROUP		; 4DD6
		cmp	ax, word ptr ds:[OVR_HEAP_START]		; 4DDB
		jb	@@fail		; 4DDF
		cmp	ax, word ptr ds:[OVR_HEAP_END]		; 4DE1
		jae	@@fail		; 4DE5
		push	ax		; 4DE7
		push	ax		; 4DE8
		call	far ptr HANDLE_ITEM_POINTER		; 4DE9
		pop	ax		; 4DEE
		mov	es, dx		; 4DEF
		mov	bx, word ptr ds:[OVR_TRAP_INSN]		; 4DF1
		cmp	bx, word ptr es:[OVH_TRAP]		; 4DF5
		jne	@@fail		; 4DFA
		cmp	ax, word ptr es:[OVH_LOADED]		; 4DFC
		mov	ax, es		; 4E01
		je	@@done		; 4E03
@@fail:
		xor	ax, ax		; 4E05
		stc		; 4E07
@@done:
		pop	es		; 4E08
		pop	ds		; 4E09
		retf		; 4E0A

; ---------------------------------------------------------------------------
; 4E0B SET_JUMP(jmp_buf): far pascal, a far pointer.  setjmp: saves BP, the
; caller's BP, the return address, DI, DS and SI in the buffer, returns 0.  A
; return segment that is a loaded overlay's code is saved as its header
; (OVR_SEGMENT_TO_STUB), so that LONG_JUMP can find the code wherever it is then.
; The port does not need this step.
SET_JUMP:
		push	bp		; 4E0B
		mov	bp, sp		; 4E0C
		push	di		; 4E0E
		push	di		; 4E0F
		les	di, dword ptr [bp+6]		; 4E10
		cld		; 4E13
		mov	ax, bp		; 4E14
		stosw		; 4E16
		mov	ax, word ptr [bp]		; 4E17
		stosw		; 4E1A
		mov	ax, word ptr [bp+2]		; 4E1B
		stosw		; 4E1E
		mov	ax, word ptr [bp+4]		; 4E1F: the return segment
		nosmart
		call	far ptr OVR_SEGMENT_TO_STUB
		smart		; 4E22
		jae	@@save_segment		; 4E27
		mov	ax, word ptr [bp+4]		; 4E29
@@save_segment:
		stosw		; 4E2C
		pop	ax		; 4E2D
		stosw		; 4E2E
		mov	ax, ds		; 4E2F
		stosw		; 4E31
		mov	ax, si		; 4E32
		stosw		; 4E34
		xor	ax, ax		; 4E35
		pop	di		; 4E37
		pop	bp		; 4E38
		retf	4		; 4E39

; ---------------------------------------------------------------------------
; 4E3C LONG_JUMP(jmp_buf, value): far pascal.  longjmp: restores what SET_JUMP
; saved and returns value from it (1 if value is 0).  The port's is only the restore.
; Here, first, the stack frames being dropped (from BP up to the saved caller's
; BP) are searched for a return parked at a discarded overlay's header (return
; segment below OVR_HEAP_START, offset 0, the segment starting with int 3Fh): that
; header's OVH_RETURN_LIST is cleared.  If one was found, the frames that stay are
; searched for returns to such a header with no parked return yet, and the first
; for each header becomes the parked one (its offset goes to OVH_RETURN_LIST, the
; frame gets offset 0), as OVR_UNPATCH_TRAPS would have done.  Then, if the saved
; return segment is a header whose code is out or still unpatched, the overlay is
; made resident and OVR_HEAP_HOOK told (BX = the return offset); the return goes to
; its loaded segment.  The loop's names and this description are (inferred).
LONG_JUMP:
		push	bp		; 4E3C
		mov	bp, sp		; 4E3D
		sub	sp, 2		; 4E3F
		mov	ds, word ptr cs:__OVRGROUP		; 4E42
		mov	byte ptr [bp-2], 0		; 4E47
		les	si, dword ptr [bp+8]		; 4E4B
		mov	cx, word ptr es:[si+2]		; 4E4E: the caller's BP: the frames below it are dropped
		mov	bx, bp		; 4E52
		mov	ax, word ptr ds:[OVR_TRAP_INSN]		; 4E54
		mov	dx, word ptr ds:[OVR_HEAP_START]		; 4E57
		jmp	short @@dropped_frame		; 4E5B
@@next_dropped:
		shl	si, 1		; 4E5D
		mov	bx, si		; 4E5F
@@dropped_frame:
		cmp	bx, cx		; 4E61
		jae	@@dropped_done		; 4E63
		mov	si, word ptr ss:[bx]		; 4E65
		shr	si, 1		; 4E68
		je	@@dropped_done		; 4E6A
		jb	@@next_dropped		; 4E6C
		mov	di, word ptr ss:[bx+4]		; 4E6E: return segment
		cmp	di, dx		; 4E72
		jae	@@next_dropped		; 4E74
		mov	es, di		; 4E76
		mov	di, word ptr ss:[bx+2]		; 4E78: return offset; 0 = parked at the header
		or	di, di		; 4E7C
		jne	@@next_dropped		; 4E7E
		cmp	word ptr es:[di], ax		; 4E80
		jne	@@next_dropped		; 4E83
		mov	byte ptr [bp-2], 1		; 4E85: one was found
		mov	word ptr es:[di+2], di		; 4E89: OVH_RETURN_LIST = 0
		jmp	@@next_dropped		; 4E8D
@@dropped_done:
		cmp	byte ptr [bp-2], 1		; 4E8F
		je	@@kept_frame		; 4E93
		jmp	@@restore		; 4E95
@@next_kept:
		shl	si, 1		; 4E98
		mov	bx, si		; 4E9A
@@kept_frame:
		mov	si, word ptr ss:[bx]		; 4E9C
		shr	si, 1		; 4E9F
		je	@@restore		; 4EA1
		jb	@@next_kept		; 4EA3
		mov	di, word ptr ss:[bx+4]		; 4EA5
		cmp	di, dx		; 4EA9
		jae	@@next_kept		; 4EAB
		mov	es, di		; 4EAD
		mov	di, word ptr ss:[bx+2]		; 4EAF
		or	di, di		; 4EB3
		je	@@next_kept		; 4EB5
		cmp	word ptr es:[OVH_TRAP], ax		; 4EB7: an overlay header
		jne	@@next_kept		; 4EBC
		cmp	word ptr es:[OVH_RETURN_LIST], 0		; 4EBE: with no parked return yet
		jne	@@next_kept		; 4EC4
		xchg	word ptr es:[OVH_RETURN_LIST], di		; 4EC6: park this one
		mov	word ptr ss:[bx+2], di		; 4ECB
		jmp	@@next_kept		; 4ECF
@@restore:
		mov	di, word ptr [bp+6]		; 4ED1: value
		les	si, dword ptr [bp+8]		; 4ED4
		cld		; 4ED7
		lods	word ptr es:[si]		; 4ED8
		xchg	bp, ax		; 4EDA
		lods	word ptr es:[si]		; 4EDB
		mov	word ptr [bp], ax		; 4EDD
		lods	word ptr es:[si]		; 4EE0
		mov	word ptr [bp+2], ax		; 4EE2
		lods	word ptr es:[si]		; 4EE5
		push	es		; 4EE7
		mov	es, ax		; 4EE8
		mov	cx, word ptr ds:[OVR_TRAP_INSN]		; 4EEA
		cmp	cx, word ptr es:[OVH_TRAP]		; 4EEE: the return segment is a header?
		jne	@@set_segment		; 4EF3
		cmp	word ptr es:[OVH_LOADED], 0		; 4EF5
		je	@@load_target		; 4EFB
		cmp	byte ptr es:[OVH_ENTRIES], 0CDh		; 4EFD
		jne	@@target_loaded		; 4F03
@@load_target:
		mov	word ptr [bp+4], 0		; 4F05: keep the scan off this frame (inferred)
		push	si		; 4F0A
		push	di		; 4F0B
		call	OVR_MAKE_RESIDENT		; 4F0C
		pop	di		; 4F0F
		pop	si		; 4F10
		mov	bx, word ptr [bp+2]		; 4F11
		push	es		; 4F14
		mov	al, byte ptr es:[OVH_FLAGS]		; 4F15
		and	al, OVH_WAS_UNLOADED		; 4F19
		and	byte ptr es:[OVH_FLAGS], not OVH_WAS_UNLOADED		; 4F1B
		cbw		; 4F21
		mov	ds, word ptr cs:__OVRGROUP		; 4F22
		call	dword ptr ds:[OVR_HEAP_HOOK]		; 4F27
		pop	es		; 4F2B
@@target_loaded:
		mov	ax, word ptr es:[OVH_LOADED]		; 4F2C
@@set_segment:
		pop	es		; 4F30
		mov	word ptr [bp+4], ax		; 4F31
		mov	dx, di		; 4F34
		lods	word ptr es:[si]		; 4F36
		xchg	di, ax		; 4F38
		lods	word ptr es:[si]		; 4F39
		mov	ds, ax		; 4F3B
		lods	word ptr es:[si]		; 4F3D
		xchg	si, ax		; 4F3F
		cmp	dx, 1		; 4F40
		adc	dx, 0		; 4F43
		xchg	dx, ax		; 4F46
		mov	sp, bp		; 4F47
		pop	bp		; 4F49
		retf	4		; 4F4A

; ---------------------------------------------------------------------------
; 4F4D OVR_HEAP_EVENT(event, handle, arg): far pascal, the callback
; OVR_INIT_SEGMENTS registers for each overlay's block; handle is the far pointer
; to the block's handle word, OVH_HANDLE in the header.  Calls the event's handler
; in OVR_EVENT_HANDLERS with ES = the header and arg at [bp+6].  Returns 0.
OVR_HEAP_EVENT:
		push	bp		; 4F4D
		mov	bp, sp		; 4F4E
		sub	sp, 2		; 4F50
		push	ds		; 4F53
		mov	ds, word ptr cs:__OVRGROUP		; 4F54
		push	si		; 4F59
		push	di		; 4F5A
		mov	es, word ptr [bp+0Ah]		; 4F5B: the handle's segment: the header
		mov	bx, word ptr [bp+0Ch]		; 4F5E: event
		dec	bx		; 4F61
		shl	bx, 1		; 4F62
		db	0FFh,97h		; 4F64: call word ptr [bx+OVR_EVENT_HANDLERS] with a 16-bit
		dw	OVR_EVENT_HANDLERS	; displacement, which TASM never emits for a small constant
		pop	di		; 4F68
		pop	si		; 4F69
		xor	ax, ax		; 4F6A
		pop	ds		; 4F6C
		mov	sp, bp		; 4F6D
		pop	bp		; 4F6F
		retf	8		; 4F70

; ---------------------------------------------------------------------------
; 4F73 OVR_EVENT_LOAD: heap event 2, the block has memory: read the overlay into
; it.  Its code and fixups in one read when they fit one segment: then the fixups
; are applied in place and the block shrinks to the code.  Else the fixups are
; read into OVR_FIXUP_BUFFER and applied from there.  Stops the program (abort,
; 0F002h) on a read error.  (Reached through OVR_EVENT_HANDLERS.)
OVR_EVENT_LOAD:
		mov	ax, word ptr es:[OVH_HANDLE]		; 4F73
		mov	word ptr es:[OVH_LOADED], ax		; 4F77
		push	word ptr ds:[OVR_FILE_HANDLE]		; 4F7B
		push	word ptr es:[OVH_FILE_POS+2]		; 4F7F
		push	word ptr es:[OVH_FILE_POS]		; 4F84
		xor	ax, ax		; 4F89
		push	ax		; 4F8B
		call	RH_DOS_SEEK		; 4F8C
		mov	cx, word ptr es:[OVH_CODE_SIZE]		; 4F8F
		add	cx, word ptr es:[OVH_FIXUP_SIZE]		; 4F94
		jae	@@one_read		; 4F99
		mov	cx, word ptr es:[OVH_CODE_SIZE]		; 4F9B
@@one_read:
		pushf		; 4FA0: carry: the fixups apart
		push	word ptr ds:[OVR_FILE_HANDLE]		; 4FA1
		push	word ptr es:[OVH_LOADED]		; 4FA5
		xor	ax, ax		; 4FAA
		push	ax		; 4FAC
		push	cx		; 4FAD
		call	RH_DOS_READ		; 4FAE
		jb	@@read_error		; 4FB1
		mov	cx, word ptr es:[OVH_FIXUP_SIZE]		; 4FB3
		popf		; 4FB8
		jcxz	@@done		; 4FB9
		jb	@@separate		; 4FBB
		call	OVR_RELOCATE_LOADED		; 4FBD
		push	es		; 4FC0
		push	es		; 4FC1
		mov	ax, OVH_HANDLE		; 4FC2
		push	ax		; 4FC5
		push	word ptr es:[OVH_CODE_SIZE]		; 4FC6
		call	RESIZE_HANDLE_BLOCK_NEAR		; 4FCB
		pop	es		; 4FCE
		jmp	short @@done		; 4FCF
@@separate:
		push	word ptr ds:[OVR_FILE_HANDLE]		; 4FD1
		push	word ptr ds:[OVR_FIXUP_BUFFER]		; 4FD5
		xor	ax, ax		; 4FD9
		push	ax		; 4FDB
		push	word ptr es:[OVH_FIXUP_SIZE]		; 4FDC
		call	RH_DOS_READ		; 4FE1
		jb	@@read_error		; 4FE4
		mov	ax, word ptr ds:[OVR_FIXUP_BUFFER]		; 4FE6
		xor	si, si		; 4FE9
		call	OVR_RELOCATE		; 4FEB
@@done:
		ret		; 4FEE
@@read_error:
		mov	ax, 0F002h		; 4FEF
		jmp	far ptr _abort		; 4FF2

; ---------------------------------------------------------------------------
; 4FF7 OVR_EVENT_DISCARD: heap events 1 and 4, the block loses its memory.  Puts
; the entries back to int 3Fh (OVR_UNPATCH_TRAPS; the port leaves that to event 6),
; then if arg is not 0 tells OVR_HEAP_HOOK (AX = 1).  The overlay is no longer
; loaded.
OVR_EVENT_DISCARD:
		call	OVR_UNPATCH_TRAPS		; 4FF7
		cmp	word ptr [bp+6], 0		; 4FFA
		je	@@forget		; 4FFE
		push	es		; 5000
		mov	ax, 1		; 5001
		call	dword ptr ds:[OVR_HEAP_HOOK]		; 5004
		pop	es		; 5008
@@forget:
		mov	word ptr es:[OVH_LOADED], 0		; 5009
		ret		; 5010

; ---------------------------------------------------------------------------
; 5011 OVR_EVENT_SET_ADDRESS: heap event 5: OVH_LOADED = OVH_HANDLE.
OVR_EVENT_SET_ADDRESS:
		mov	ax, word ptr es:[OVH_HANDLE]		; 5011
		mov	word ptr es:[OVH_LOADED], ax		; 5015
		ret		; 5019

; ---------------------------------------------------------------------------
; 501A OVR_EVENT_MOVED: heap event 3, the code is now at segment arg.  Return
; frames into the old copy and the patched entries (when they are jmp far) get
; the new segment, and the block at the new place names its header (BLOCK_OWNER).
OVR_EVENT_MOVED:
		mov	ax, word ptr [bp+6]		; 501A
		cmp	byte ptr es:[OVH_ENTRIES], 0CDh		; 501D
		je	@@set		; 5023
		mov	dx, word ptr es:[OVH_LOADED]		; 5025
		call	OVR_SCAN_RETURNS		; 502A
		mov	cx, word ptr es:[OVH_ENTRY_COUNT]		; 502D
		mov	di, OVH_ENTRIES+3		; 5032: the jmp far's segment
		cld		; 5035
@@entry:
		stosw		; 5036
		add	di, 3		; 5037
		loop	@@entry		; 503A
@@set:
		mov	word ptr es:[OVH_LOADED], ax		; 503C
		push	ds		; 5040
		dec	ax		; 5041
		mov	ds, ax		; 5042
		mov	word ptr ds:[BLOCK_OWNER], es		; 5044
		pop	ds		; 5048
		ret		; 5049

; ---------------------------------------------------------------------------
; 504A OVR_IMAGE_SIZE(header): near pascal, a far pointer whose segment is a header
; (HPEVICT.C).  Returns its code and fixups' size, or the code's alone when the sum
; does not fit 16 bits.  Name from symbols.tsv.
OVR_IMAGE_SIZE:
		push	bp		; 504A
		mov	bp, sp		; 504B
		mov	es, word ptr [bp+6]		; 504D
		mov	ax, word ptr es:[OVH_CODE_SIZE]		; 5050
		add	ax, word ptr es:[OVH_FIXUP_SIZE]		; 5054
		jae	@@done		; 5059
		mov	ax, word ptr es:[OVH_CODE_SIZE]		; 505B
@@done:
		pop	bp		; 505F
		ret	4		; 5060

CODE2		ends
ifdef IDE
; the manager's own part of __OVRGROUP; the EQUs above have its offsets there
_OVRDATA_	segment para public 'OVRINFO'
		dw	0			; OVR_FIXUP_BUFFER
		dd	OVR_TRAP_HANDLER	; OVR_TRAP_VECTOR
		dw	OVR_EVENT_DISCARD, OVR_EVENT_LOAD, OVR_EVENT_MOVED, OVR_EVENT_DISCARD	; OVR_EVENT_HANDLERS
		dw	OVR_EVENT_SET_ADDRESS, OVR_UNPATCH_TRAPS, OVR_PATCH_TRAPS
_OVRDATA_	ends
endif
		end
