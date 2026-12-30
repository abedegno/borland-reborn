; /* target: CODE_2_RG2CEND */
; /* opts: /ml */
;
; Hand-written assembly: the overlay manager (Borland's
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
; memory (ALLOC_DISCARDED_NODE), and the heap calls OVR_HEAP_EVENT to load, discard or
; move the code.  An entry of an unloaded overlay is "int 3Fh, offset"; the trap
; handler has the heap load the code and rewrites the entries as "jmp far".
;
;   __OVRGROUP (the manager's data segment), HEAP_PROGRAM_DS, PATH_PREFIX,
;         PROGRAM_LOAD_SEGMENT
;   __OVRINIT               open the overlay file, find the FBOV header, set up
;                           the overlays and the memory limit
;   OVR_TOGGLE_TRAP         swap the INT 3Fh vector, open/close the file
;   OVR_SHUTDOWN
;   OVR_OPEN_BY_NAME, OVR_OPEN_IN_EXE_DIR, OVR_OPEN_ALONG_PATH,
;   OVR_COPY_NAME_AND_OPEN, OVR_READ_HEADER
;   OVR_INIT_SEGMENTS       a heap block for each overlay
;   OVR_READ_AT_OFFSET      read a run of overlays to a segment
;   __OvrPrepare            fix up a loaded overlay and patch its entries
;   LINEAR_TO_PARAGRAPHS    (not called)
;   OVR_LOAD_OVERLAY_FAR, OVR_SEEK_AND_READ
;   OVR_RELOCATE_LOADED, OVR_RELOCATE, OVR_FIX_THUNK
;   OVR_LOAD_SEGMENT        read and fix up an overlay
;   OVR_TRAP_HANDLER        INT 3Fh: a call to an overlay not loaded
;   OVR_MAKE_RESIDENT, OVR_PRELOAD_SEGMENT
;   OVR_PATCH_TRAPS, OVR_UNPATCH_TRAPS  entries to jmp far / back to int 3Fh
;   OVR_FIX_RETURNS, OVR_SCAN_RETURNS  return frames on the stack
;   OVR_SPACE_LEFT, OVR_CODE_PARAGRAPHS, OVR_LOAD_PARAGRAPHS
;         (sizes; not called)
;   OVR_SEGMENT_TO_STUB     the header of a loaded overlay's segment
;   SET_JUMP                overlay-aware setjmp
;   LONG_JUMP               overlay-aware longjmp
;   OVR_HEAP_EVENT          the heap's callback, dispatching through the word
;         table OVR_EVENT_HANDLERS: OVR_EVENT_LOAD,
;         OVR_EVENT_DISCARD, OVR_EVENT_SET_ADDRESS, OVR_EVENT_MOVED
;   OVR_IMAGE_SIZE          overlay image size
;
; Bytes kept as db: call word ptr [bx+76h] has a 16-bit displacement,
; which TASM never emits for a small constant.
;
; The offsets below are plain numbers, so "ds:[NAME]" assembles exactly as
; "ds:[number]" did.  They are bcc's offsets.  BCCX's OVRDATA.INC has the same names
; 90h higher from 2Ah on (bcc 120h is BCCX 1B0h).

; ---- __OVRGROUP's segment (BCC_SEG_46, _OVERLAY_ in tools/modlink.py), reached as DS ----
ifdef TC101
ifdef IDE
OVR_BUFFER_DATA		equ	0020h	; TC.EXE
OVR_HOOK_DATA		equ	0090h
OVR_FILE_DATA		equ	0120h
OVR_DATA_START		equ	0000h
else
OVR_BUFFER_DATA		equ	0060h	; the fixup buffer, the trap vector and the event table
OVR_HOOK_DATA		equ	00D0h	; the hook and the file name
OVR_FILE_DATA		equ	0000h	; the words from OVR_TRAP_INSN on
OVR_DATA_START		equ	0040h	; where the manager's own data (OVR_DATA_SEG) start in __OVRGROUP
endif
else
OVR_BUFFER_DATA		equ	0070h
OVR_HOOK_DATA		equ	0090h
OVR_FILE_DATA		equ	0120h
endif
OVR_FIXUP_BUFFER	equ	OVR_BUFFER_DATA+00h	; word: a heap block (a segment here) for an overlay's
					; fixups when its code and fixups do not fit one segment
OVR_TRAP_VECTOR		equ	OVR_BUFFER_DATA+02h	; dword: the INT 3Fh handler not installed now (in the
					; image OVR_TRAP_HANDLER; the old vector while ours is in)
OVR_EVENT_HANDLERS	equ	OVR_BUFFER_DATA+06h	; words: near handler for each heap event, by event-1:
					; 1 and 4 discard, 2 load, 3 moved, 5 set address,
					; 6 back to INT 3Fh, 7 to jmp far (OVR_HEAP_EVENT)
OVR_HEAP_HOOK		equ	OVR_HOOK_DATA+00h	; dword: a far routine told about loads and calls of
					; overlays (AX = -1, 0, 1 or 8; BX = an offset or -1);
					; in the image C0's retf at 0000:0280
OVR_FILE_NAME		equ	OVR_HOOK_DATA+0Ah	; the overlay file's path, as it was found
OVR_TRAP_INSN		equ	OVR_FILE_DATA+00h	; word: the "int 3Fh" an unloaded entry starts with
					; (0CDh, then the number; TLINK writes it, __OVRTRAP__);
					; 0 if there are no overlays
OVR_TRAP_NUMBER		equ	OVR_FILE_DATA+01h	; byte: the interrupt number in it
OVR_DATA_OFFSET		equ	OVR_FILE_DATA+04h	; dword: the file offset of the overlay data (FBOV)
OVR_MAX_SIZE		equ	OVR_FILE_DATA+0Ah	; word: the paragraphs of the largest overlay block,
					; plus 2 (the port keeps bytes)
OVR_AREA_BASE		equ	OVR_FILE_DATA+10h	; word: the base the size routines measure from
OVR_DISABLED		equ	OVR_FILE_DATA+12h	; word: not 0: __OVRINIT does nothing
OVR_HEAP_START		equ	OVR_FILE_DATA+14h	; word: the heap's first segment (__OVRINIT's start_seg;
					; the port's OVR_STUB_FIRST)
OVR_HEAP_END		equ	OVR_FILE_DATA+16h	; word: the segment past the heap (end_seg; the port's
					; OVR_STUB_LIMIT)
OVR_FILE_HANDLE		equ	OVR_FILE_DATA+18h	; word: the open overlay file, 0 when it is closed
OVR_CURRENT_HEADER	equ	OVR_FILE_DATA+1Ch	; word: the header OVR_READ_AT_OFFSET reads for
OVR_SEGMENT_TABLE	equ	01B0h	; TLINK's segment table, SEGTAB_SIZE bytes per segment
ifdef IDE
ifdef TC101
OVR_SEGMENT_TABLE_END	equ	0D68h
else
OVR_SEGMENT_TABLE_END	equ	0DD8h	; the IDE has more overlays
endif
else
ifdef TC101
OVR_SEGMENT_TABLE_END	equ	0770h
else
OVR_SEGMENT_TABLE_END	equ	0790h
endif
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
ifdef TC101
SEGTABLE_OVR_NAME	equ	0BB8h
else
SEGTABLE_OVR_NAME	equ	0C28h	; as below, after the IDE's longer table
endif
else
ifdef TC101
SEGTABLE_OVR_NAME	equ	05C0h	; as below
else
SEGTABLE_OVR_NAME	equ	05E0h	; __SEGTABLE__:5E0h, the overlay file name __OVRINIT
					; uses when it is given none
endif
endif
; OWN_START: the start-up words are where BCC 2.0 and both IDEs have them; TCC.EXE 1.01 has
; the preprocessor's start-up code, with these two in other places.
OWN_START		=	1
ifdef TC101
ifndef IDE
OWN_START		=	0
endif
endif
if OWN_START
ENVIRONMENT_SEG		equ	0014h	; DGROUP word: the environment's segment
PROGRAM_PSP		equ	0016h	; DGROUP word: the PSP's segment
else
ENVIRONMENT_SEG		equ	001Eh	; as above
PROGRAM_PSP		equ	001Ch
endif
DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
		extrn	OVERLAY_DATA_SIZE:word	; the overlay data size, from the FBOV header (inferred)
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends
		extrn	BCC_SEG_46:far
		extrn	BCC_SEG_47:far
ifdef IDE
CODE2		segment byte public 'CODE'	; the code's relocations come first
CODE2		ends
endif
ifdef TC101
; two pieces of __OVRGROUP, reached here by their own segments
_OVRDATA_	segment para public 'OVRINFO'
OVR_DATA_SEG	label	byte		; 4 paragraphs above BCC_SEG_46, the group's base
_OVRDATA_	ends
_EXEINFO_	segment byte public 'OVRINFO'
		extrn	__SEGTABLE__:byte
_EXEINFO_	ends
else
		extrn	__SEGTABLE__:far
endif
		extrn	_abort:far
		extrn	SET_MEMORY_LIMIT:far
		extrn	ALLOC_DISCARDED_NODE:far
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
		public	__OVRINIT
		public	OVR_SHUTDOWN
		public	OVR_READ_AT_OFFSET
		public	__OvrPrepare
		public	SET_JUMP
		public	LONG_JUMP
		public	HEAP_PROGRAM_DS
		public	__OVRGROUP
ifdef TC101
		public	OVR_TRAP_HANDLER
		public	OVR_IMAGE_SIZE
		public	OVR_LOAD_OVERLAY_FAR
		public	OVR_PRELOAD_SEGMENT
		public	OVR_SEGMENT_TO_STUB
		public	OVR_EVENT_DISCARD
		public	OVR_EVENT_LOAD
		public	OVR_EVENT_MOVED
		public	OVR_EVENT_SET_ADDRESS
		public	OVR_PATCH_TRAPS
		public	OVR_UNPATCH_TRAPS
endif

__OVRGROUP	dw	seg BCC_SEG_46		; the overlay manager's data segment
HEAP_PROGRAM_DS	dw	DGROUP		; the program's DS (DGROUP)
PATH_PREFIX	db	'PATH='
PROGRAM_LOAD_SEGMENT	dw	0		; the program's load segment (PSP+10h)

; ---------------------------------------------------------------------------
; __OVRINIT(start_seg, end_seg, name): far pascal (RHINIT.C's INIT_HEAP).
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
		mov	word ptr [bp+8],seg __SEGTABLE__
@@have_name:
		call	OVR_OPEN_BY_NAME
		jae	@@opened
		call	OVR_OPEN_ALONG_PATH
		jae	@@opened
		mov	ax, 0FFFEh		; no file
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
		cmp	word ptr [bp-14h], 5A4Dh		; 'MZ'
		je	@@mz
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
ifdef IDE
ifndef TC101
		add	ax, 0Fh		; the overlay data of 2.0's IDE starts at a multiple of 16
		adc	dx, 0
		and	ax, 0FFF0h
endif
endif
@@next_block:
		push	dx		; DX:AX = the next block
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
		cmp	word ptr [bp-14h], 4246h		; 'FB'
		mov	cx, 0FFFCh
ifdef TC101
		jne	@@close_fail
else
ifdef IDE
		je	@@block		; the jump below, written the long way round
		jmp	@@close_fail
@@block:
else
		jne	@@close_fail
endif
endif
		cmp	word ptr [bp-12h], 564Fh		; 'OV'
		je	@@found
		add	ax, word ptr [bp-10h]		; skip this block
		adc	dx, word ptr [bp-0Eh]
		jmp	@@next_block
@@found:
		mov	word ptr ds:[OVR_DATA_OFFSET], ax
		mov	word ptr ds:[OVR_DATA_OFFSET+2], dx
		mov	es, word ptr cs:HEAP_PROGRAM_DS
		assume	es:DGROUP
		mov	ax, word ptr [bp-10h]
		mov	word ptr es:OVERLAY_DATA_SIZE, ax
		mov	ax, word ptr [bp-0Eh]
		mov	word ptr es:OVERLAY_DATA_SIZE+2, ax
		assume	es:nothing
		push	word ptr ds:[OVR_FILE_HANDLE]
		call	RH_DOS_CLOSE
		mov	word ptr ds:[OVR_FILE_HANDLE], 0
		nosmart
		call	far ptr OVR_TOGGLE_TRAP
		smart
		mov	ax, word ptr [bp+0Ch]
		mov	word ptr ds:[OVR_HEAP_START], ax
		mov	ax, word ptr [bp+0Ah]
		mov	word ptr ds:[OVR_HEAP_END], ax
		call	OVR_INIT_SEGMENTS
		or	ax, ax
		jne	@@return
ifdef TC101
		xor	di, di		; the largest block: 1.01's limit is in paragraphs
		push	di
		mov	si, word ptr ds:[OVR_MAX_SIZE]
		push	si
else
		mov	ax, word ptr ds:[OVR_MAX_SIZE]		; the largest block, paragraphs to bytes
		xor	dx, dx
		shl	ax, 1
		rcl	dx, 1
		shl	ax, 1
		rcl	dx, 1
		shl	ax, 1
		rcl	dx, 1
		shl	ax, 1
		rcl	dx, 1
		push	dx
		push	ax
		mov	di, dx
		mov	si, ax
endif
		call	far ptr SET_MEMORY_LIMIT
		cmp	dx, di
		jb	@@no_memory
		ja	@@ok
		cmp	ax, si
		jae	@@ok
@@no_memory:
		mov	ax, 0FFFFh
		jmp	short @@return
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
; OVR_TOGGLE_TRAP: far, no arguments (called far from this segment).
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
ifdef TC101
		mov	ax,seg OVR_DATA_SEG
else
		mov	ax,seg BCC_SEG_46
endif
		push	ax
ifdef TC101
		mov	ax, OVR_FILE_NAME-OVR_DATA_START
else
		mov	ax, OVR_FILE_NAME
endif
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
; OVR_SHUTDOWN: far, no arguments (HPSHUTDN.C).  Takes the trap handler out and
; closes the file, if __OVRINIT put them in.
OVR_SHUTDOWN:
		push	bp
		mov	bp, sp
		push	ds
		mov	ds, word ptr cs:__OVRGROUP
		cmp	word ptr ds:[OVR_FILE_HANDLE], 0
		je	@@done
		nosmart
		call	far ptr OVR_TOGGLE_TRAP
		smart
@@done:
		pop	ds
		pop	bp
		retf

; ---------------------------------------------------------------------------
; OVR_OPEN_BY_NAME: near, in __OVRINIT's frame.  Opens the name argument as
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
; OVR_OPEN_IN_EXE_DIR: near, in __OVRINIT's frame.  Under DOS 3 or later,
; takes the program's path from after its environment, keeps its directory and
; opens the name argument there.  Returns the handle in AX, or carry set (also
; under DOS 2, with AL from function 30h).
OVR_OPEN_IN_EXE_DIR:
		mov	ah, 30h
		int	21h
		cmp	al, 3
		jb	@@done
		push	ds
		mov	ax,DGROUP
		mov	ds, ax
		mov	ds, word ptr ds:[ENVIRONMENT_SEG]
		xor	si, si
		cld
@@skip_variable:
		lodsb		; to the empty string at the end
		or	al, al
		jne	@@skip_variable
		lodsb
		or	al, al
		jne	@@skip_variable
		lodsw		; the string count
		nosmart
		lea	di, ds:[OVR_FILE_NAME]
		smart
		mov	ax,seg BCC_SEG_46
		mov	es, ax
		mov	bx, di
@@copy_path:
		lodsb
		stosb
		or	al, al
		je	@@end_of_path
		cmp	al, '\'
		jne	@@copy_path
		mov	bx, di		; after the last backslash
		jmp	@@copy_path
@@end_of_path:
		mov	di, bx
		call	OVR_COPY_NAME_AND_OPEN
		pop	ds
@@done:
		ret

; ---------------------------------------------------------------------------
; OVR_OPEN_ALONG_PATH: near, in __OVRINIT's frame.  Finds PATH= in the
; environment and tries the name argument in each of its directories.  Returns the
; handle in AX, or carry set.
OVR_OPEN_ALONG_PATH:
		push	ds
		mov	ax,DGROUP
		mov	ds, ax
		mov	ds, word ptr ds:[ENVIRONMENT_SEG]
		xor	si, si
@@compare:
		mov	di, offset PATH_PREFIX
		push	cs
		pop	es
		mov	cx, 5
		cld
		repe cmpsb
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
		mov	ax,seg BCC_SEG_46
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
; OVR_COPY_NAME_AND_OPEN: near, in __OVRINIT's frame.  Appends the name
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
ifdef TC101
		mov	ax,seg OVR_DATA_SEG
else
		mov	ax,seg BCC_SEG_46
endif
		push	ax
ifdef TC101
		mov	ax, OVR_FILE_NAME-OVR_DATA_START
else
		mov	ax, OVR_FILE_NAME
endif
		push	ax
		xor	ax, ax
		push	ax
		call	RH_DOS_OPEN
		ret

; ---------------------------------------------------------------------------
; OVR_READ_HEADER: near, in __OVRINIT's frame.  Reads CX bytes of the
; overlay file into the header buffer at [bp-14h].  Carry set on error.
OVR_READ_HEADER:
		push	word ptr ds:[OVR_FILE_HANDLE]
		push	ss
		nosmart
		lea	ax, [bp-14h]
		smart
		push	ax
		push	cx
		call	RH_DOS_READ
		ret

; ---------------------------------------------------------------------------
; OVR_INIT_SEGMENTS: near, DS = __OVRGROUP.  Notes the program's load segment
; (PSP+10h) in PROGRAM_LOAD_SEGMENT.  For each overlay in TLINK's segment table:
; links its header into the list that starts at BCC_SEG_47, makes its file position
; absolute, sets OVR_LOAD_SEGMENT as its loader and makes a heap block for it with
; no memory yet (ALLOC_DISCARDED_NODE, handle at OVH_HANDLE, callback OVR_HEAP_EVENT), of
; its code and fixups, or its code alone when both do not fit 64K.  A header marked
; 0FFh is unlinked again and gets no block (the port gives it one).  Sets
; OVR_MAX_SIZE to the largest block in paragraphs plus 2 and makes the fixup buffer
; (POOL_INIT) for the largest separate fixups.  Unlike the port it does not tell
; OVR_HEAP_HOOK and leaves the entries as int 3Fh.
; Returns AX = 0; stops the program (abort, 0F000h) if a block cannot be made.
OVR_INIT_SEGMENTS:
		mov	ax,DGROUP
		mov	es, ax
		mov	ax, word ptr es:[PROGRAM_PSP]
		add	ax, 10h
		mov	word ptr cs:PROGRAM_LOAD_SEGMENT, ax		; the PSP is 10h paragraphs below the image
		mov	ax,seg BCC_SEG_47
		mov	es, ax
		xor	bx, bx		; the largest block
		xor	di, di		; the largest separate fixups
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
		mov	ax, word ptr [si]		; SEGTAB_SEGMENT: the header
		push	es
		mov	word ptr es:[OVH_NEXT], ax		; link it after the previous header
		mov	es, ax
		cmp	byte ptr es:[OVH_FLAGS], 0FFh
		jne	@@set_up
		pop	es
ifndef TC101
		mov	word ptr es:[OVH_NEXT], 0		; not set up: unlink it again
endif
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
		mov	dx, word ptr es:[OVH_CODE_SIZE]		; fixups apart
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
		mov	ax, seg OVR_HEAP_EVENT
		push	ax
		mov	ax, offset OVR_HEAP_EVENT
		push	ax
		call	far ptr ALLOC_DISCARDED_NODE
		pop	bx
		pop	es
		or	ax, ax
		je	@@next
		mov	ax, 0F000h
		jmp	far ptr _abort
@@next:
		add	si, SEGTAB_SIZE
		cmp	si, OVR_SEGMENT_TABLE_END
		jae	@@last
		jmp	@@entry
@@last:
		xor	ax, ax
		add	bx, 0Fh		; bytes to paragraphs
		mov	cl, 4
		shr	bx, cl
		add	bx, 2
		mov	word ptr ds:[OVR_MAX_SIZE], bx
		or	di, di
		je	@@done
		mov	ax,seg BCC_SEG_46
		push	ax
		mov	ax, OVR_FIXUP_BUFFER
		push	ax
		push	di
		call	far ptr POOL_INIT
@@done:
		ret

; ---------------------------------------------------------------------------
; OVR_READ_AT_OFFSET(header, segment, size): near pascal, segment and size
; longs of which the low words count (RHAPI.C: target, key, limit).  Reads, from
; header's file position on, the overlays that start before that position plus
; size paragraphs, into memory at segment, and chains the headers it read through
; OVH_CHAIN (the last one read gets 0).  Returns 0, or -1 if there was nothing to
; read or the read failed.  The port takes a linear address instead of the segment.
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
		mov	si, word ptr ds:[OVH_FILE_POS]
		mov	di, word ptr ds:[OVH_FILE_POS+2]
		mov	ax, word ptr [bp+4]		; size, paragraphs
		mov	dx, 10h
		mul	dx
		add	si, ax		; DI:SI = the end position
		adc	di, dx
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
		jns	@@last		; it starts at the end or later
		mov	word ptr ds:[OVH_CHAIN], cx
		mov	bx, ds
		jmp	@@follow
@@last:
		or	bx, bx
		je	@@fail
		mov	si, word ptr ds:[OVH_FILE_POS]		; read up to this one
		mov	di, word ptr ds:[OVH_FILE_POS+2]
		mov	ds, bx
		mov	word ptr ds:[OVH_CHAIN], 0
		mov	ds, word ptr cs:__OVRGROUP
		mov	ax, word ptr [bp+8]		; the destination segment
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
; __OvrPrepare: near, ES = an overlay header whose code has just been put in
; its block (RHAPI.C's ADOPT_EXTERNAL_REGIONS).  The code becomes the loaded copy
; (OVH_LOADED = OVH_HANDLE) and gets its fixups applied: they follow the code, at
; OVH_LOADED:OVH_CODE_SIZE (OVR_RELOCATE_LOADED), or as a normalized segment:offset
; when code and fixups pass 64K.  Then the entries are patched to jmp far, the block
; names its header (BLOCK_OWNER), and OVR_HEAP_HOOK is told (AX = BX = -1).
; The port locks the descriptor meanwhile and reaches the fixups through a scratch
; selector.
__OvrPrepare:
		push	ds
		push	si
		push	di
		mov	ds, word ptr cs:__OVRGROUP
		mov	di, word ptr es:[OVH_HANDLE]
		mov	word ptr es:[OVH_LOADED], di
		mov	cx, word ptr es:[OVH_FIXUP_SIZE]
		jcxz	@@patch
		mov	ax, word ptr es:[OVH_CODE_SIZE]
		add	ax, cx
		jae	@@fits
		push	cx
		mov	ax, word ptr es:[OVH_CODE_SIZE]		; fixups at segment+size/16 : size%16
		mov	si, ax
		and	si, 0Fh
		mov	cl, 4
		shr	ax, cl
		add	ax, word ptr es:[OVH_LOADED]
		pop	cx
		call	OVR_RELOCATE
		jmp	short @@patch
@@fits:
		call	OVR_RELOCATE_LOADED
@@patch:
		call	OVR_PATCH_TRAPS
		mov	ax, word ptr es:[OVH_LOADED]
		dec	ax
		mov	ds, ax
		mov	word ptr ds:[BLOCK_OWNER], es		; the block names its header
		mov	ax, 0FFFFh
		mov	bx, ax
		mov	ds, word ptr cs:__OVRGROUP
		call	dword ptr ds:[OVR_HEAP_HOOK]
		pop	di
		pop	si
		pop	ds
		ret

; ---------------------------------------------------------------------------
; LINEAR_TO_PARAGRAPHS: near.  DX:AX, a linear address, as a paragraph number
; in AX.  Nothing calls it.
LINEAR_TO_PARAGRAPHS:
		mov	cl, 4
		shr	ax, cl
		ror	dx, cl
		and	dx, 0F000h
		or	ax, dx
		ret

; ---------------------------------------------------------------------------
; OVR_LOAD_OVERLAY_FAR: far, ES = an overlay header.  OVR_LOAD_SEGMENT with
; DS = __OVRGROUP.  Nothing in this file calls it; its name is the one symbols.tsv
; gives it.
OVR_LOAD_OVERLAY_FAR:
		push	ds
		mov	ax,seg BCC_SEG_46
		mov	ds, ax
		call	OVR_LOAD_SEGMENT
		pop	ds
		retf

; ---------------------------------------------------------------------------
; OVR_SEEK_AND_READ: near, DS = __OVRGROUP.  Reads DI:SI bytes of the overlay
; file from offset CX:DX into memory at segment AX, 0FFF0h bytes at a time, moving
; the segment on by 0FFFh paragraphs after each piece (the port moves a selector's
; base).  Carry set on error.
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
		mov	ax, ds
		add	ax, 0FFFh
		mov	ds, ax
@@piece:
		mov	cx, 0FFF0h
		or	di, di
		jne	@@read
		mov	cx, si		; the rest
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
; OVR_RELOCATE_LOADED: near, ES = a loaded overlay's header, CX = bytes of
; fixups.  The fixups follow the code in its block.
; OVR_RELOCATE: near, the same with the fixups at AX:SI.
; Each fixup is the offset of a segment word in the code; the word holds a segment
; number (times 8) with flags in its low bits, and becomes that segment's paragraph
; from __SEGTABLE__.  With flag 1 the word may be part of a pushed far address
; (OVR_FIX_THUNK).  The port also handles a flag 4 (far pointers to an entry) that
; this code does not have.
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
		mov	ax,seg __SEGTABLE__
		mov	ds, ax
		mov	ax, di
		and	di, 0FFF8h
		mov	dx, word ptr [di]		; its paragraph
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
; OVR_FIX_THUNK: near, from OVR_RELOCATE.  ES:BX = the fixed segment word, DX
; its segment.  If the word is the immediate of "mov r16, segment / push r16 /
; mov r16, offset / push r16" (the same register throughout), and the segment is an
; overlay header with an entry whose offset is that offset, the offset becomes the
; entry's offset in the header.  Here the entries are still "int 3Fh, offset", so
; the offset is compared at entry+2; the port compares a jmp far's target at +1.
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
		cmp	ax, word ptr [di+2]		; an unpatched entry's offset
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
; OVR_LOAD_SEGMENT: near, ES = an overlay header, DS = __OVRGROUP; the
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
; OVR_TRAP_HANDLER: the INT 3Fh handler, installed from OVR_TRAP_VECTOR.  An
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
		push	bp
		mov	bp, sp
		test	bp, 1
		je	@@even
		mov	ax, 0F001h
		jmp	far ptr _abort
@@even:
		push	ax
		push	bx
		push	cx
		push	dx
		push	si
		push	di
		push	ds
		push	es
		mov	ax,seg BCC_SEG_46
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
; OVR_MAKE_RESIDENT: near, ES = an overlay header (the port gets its code
; selector and XORs it with 8).  Notes in OVH_FLAGS if the code was not loaded, and
; has the heap give the block memory (HEAP_MODE_SET_BIT13, which loads it through
; OVR_HEAP_EVENT).  Then OVH_LOADED = OVH_HANDLE, the block names its header
; (BLOCK_OWNER) and the entries are patched to jmp far.  Stops the program (abort,
; 0F004h) if the heap fails.
OVR_MAKE_RESIDENT:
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
		push	ds
		dec	ax
		mov	ds, ax
		mov	word ptr ds:[BLOCK_OWNER], es
		pop	ds
		call	OVR_PATCH_TRAPS
		ret
@@fail:
		mov	ax, 0F004h
		jmp	far ptr _abort

; ---------------------------------------------------------------------------
; OVR_PRELOAD_SEGMENT(header): far pascal (HEAPMAIN.C's PIN_SEGMENT).  Makes an
; overlay resident unless it is loaded and its handle is 1000h or above, and tells
; OVR_HEAP_HOOK as the trap handler does (BX = -1).  Name from symbols.tsv.
OVR_PRELOAD_SEGMENT:
		push	bp
		mov	bp, sp
		push	ds
		mov	ds, word ptr cs:__OVRGROUP
ifndef TC101
		push	si
		push	di
endif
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
ifndef TC101
		pop	di
		pop	si
endif
		pop	ds
		pop	bp
		retf	2

; ---------------------------------------------------------------------------
; OVR_PATCH_TRAPS: near, ES = an overlay header (heap event 7).  If its entries
; are still "int 3Fh, offset", points the return frames that name the header at the
; loaded code (OVR_FIX_RETURNS) and rewrites each entry as
; "jmp far offset:OVH_LOADED".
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
; OVR_UNPATCH_TRAPS: near, ES = an overlay header (heap event 6, and the first
; step of a discard).  The reverse of OVR_PATCH_TRAPS: points the return frames that
; name the loaded code back at the header, keeping the first in OVH_RETURN_LIST,
; and rewrites each entry as "int 3Fh, offset, 0".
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
; OVR_FIX_RETURNS: near.  OVR_SCAN_RETURNS, then, if a frame was changed,
; swaps CX with the first one's return offset.
OVR_FIX_RETURNS:
		call	OVR_SCAN_RETURNS
		or	bx, bx
		je	@@done
		xchg	word ptr ss:[bx+2], cx
@@done:
		ret

; ---------------------------------------------------------------------------
; OVR_SCAN_RETURNS: near.  Walks the chain of BP frames on the stack from
; BP and, in each frame whose return segment is DX, puts AX instead (frames
; whose saved BP has bit 0 set are not checked).  Returns BX = the first frame
; changed, or 0.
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
; OVR_SPACE_LEFT, OVR_CODE_PARAGRAPHS, OVR_LOAD_PARAGRAPHS: size
; routines, in paragraphs; nothing calls them.  OVR_SPACE_LEFT: the current
; header's loaded segment, or OVR_HEAP_END (then carry set), less OVR_AREA_BASE.
; OVR_CODE_PARAGRAPHS: AX = the paragraphs of ES's code (plus a spare byte).
; OVR_LOAD_PARAGRAPHS: the same in AX, and DX = that plus the fixups' paragraphs.
OVR_SPACE_LEFT:
		mov	ax, word ptr ds:[OVR_CURRENT_HEADER]
		or	ax, ax
		je	@@from_limit
		mov	es, ax
		mov	ax, word ptr es:[OVH_LOADED]
		sub	ax, word ptr ds:[OVR_AREA_BASE]
		jae	@@done
@@from_limit:
		mov	ax, word ptr ds:[OVR_HEAP_END]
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
; OVR_SEGMENT_TO_STUB: far (SET_JUMP calls it).  AX = a segment.  If it lies
; in the heap (OVR_HEAP_START..OVR_HEAP_END) and its handle item is an overlay
; header whose loaded code is AX, returns the header in AX; else AX = 0 and carry
; set.  The port tests the heap's selector range instead.
OVR_SEGMENT_TO_STUB:
		push	ds
		push	es
		mov	ds, word ptr cs:__OVRGROUP
		cmp	ax, word ptr ds:[OVR_HEAP_START]
		jb	@@fail
		cmp	ax, word ptr ds:[OVR_HEAP_END]
		jae	@@fail
		push	ax
		push	ax
		call	far ptr HANDLE_ITEM_POINTER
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
; SET_JUMP(jmp_buf): far pascal, a far pointer.  setjmp: saves BP, the
; caller's BP, the return address, DI, DS and SI in the buffer, returns 0.  A
; return segment that is a loaded overlay's code is saved as its header
; (OVR_SEGMENT_TO_STUB), so that LONG_JUMP can find the code wherever it is then.
; The port does not need this step.
SET_JUMP:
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
		mov	ax, word ptr [bp+4]		; the return segment
		nosmart
		call	far ptr OVR_SEGMENT_TO_STUB
		smart
		jae	@@save_segment
		mov	ax, word ptr [bp+4]
@@save_segment:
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
; LONG_JUMP(jmp_buf, value): far pascal.  longjmp: restores what SET_JUMP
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
		push	bp
		mov	bp, sp
		sub	sp, 2
		mov	ds, word ptr cs:__OVRGROUP
		mov	byte ptr [bp-2], 0
		les	si, dword ptr [bp+8]
ifdef TC101
		mov	cx, word ptr es:[si]		; SET_JUMP's BP: the frames up to it are dropped
else
		mov	cx, word ptr es:[si+2]		; the caller's BP: the frames below it are dropped
endif
		mov	bx, bp
		mov	ax, word ptr ds:[OVR_TRAP_INSN]
		mov	dx, word ptr ds:[OVR_HEAP_START]
		jmp	short @@dropped_frame
@@next_dropped:
		shl	si, 1
		mov	bx, si
@@dropped_frame:
		cmp	bx, cx
ifdef TC101
		ja	@@dropped_done
else
		jae	@@dropped_done
endif
		mov	si, word ptr ss:[bx]
		shr	si, 1
		je	@@dropped_done
		jb	@@next_dropped
		mov	di, word ptr ss:[bx+4]		; return segment
		cmp	di, dx
		jae	@@next_dropped
		mov	es, di
		mov	di, word ptr ss:[bx+2]		; return offset; 0 = parked at the header
		or	di, di
		jne	@@next_dropped
		cmp	word ptr es:[di], ax
		jne	@@next_dropped
		mov	byte ptr [bp-2], 1		; one was found
		mov	word ptr es:[di+2], di		; OVH_RETURN_LIST = 0
		jmp	@@next_dropped
@@dropped_done:
		cmp	byte ptr [bp-2], 1
		je	@@kept_frame
		jmp	@@restore
@@next_kept:
		shl	si, 1
		mov	bx, si
@@kept_frame:
		mov	si, word ptr ss:[bx]
		shr	si, 1
		je	@@restore
		jb	@@next_kept
		mov	di, word ptr ss:[bx+4]
		cmp	di, dx
		jae	@@next_kept
		mov	es, di
		mov	di, word ptr ss:[bx+2]
		or	di, di
		je	@@next_kept
		cmp	word ptr es:[OVH_TRAP], ax		; an overlay header
		jne	@@next_kept
		cmp	word ptr es:[OVH_RETURN_LIST], 0		; with no parked return yet
		jne	@@next_kept
		xchg	word ptr es:[OVH_RETURN_LIST], di		; park this one
		mov	word ptr ss:[bx+2], di
		jmp	@@next_kept
@@restore:
		mov	di, word ptr [bp+6]		; value
		les	si, dword ptr [bp+8]
		cld
		lods	word ptr es:[si]
		xchg	bp, ax
		lods	word ptr es:[si]
		mov	word ptr [bp], ax
		lods	word ptr es:[si]
		mov	word ptr [bp+2], ax
		lods	word ptr es:[si]
		push	es
		mov	es, ax
		mov	cx, word ptr ds:[OVR_TRAP_INSN]
		cmp	cx, word ptr es:[OVH_TRAP]		; the return segment is a header?
		jne	@@set_segment
		cmp	word ptr es:[OVH_LOADED], 0
		je	@@load_target
		cmp	byte ptr es:[OVH_ENTRIES], 0CDh
		jne	@@target_loaded
@@load_target:
		mov	word ptr [bp+4], 0		; keep the scan off this frame (inferred)
		push	si
		push	di
		call	OVR_MAKE_RESIDENT
		pop	di
		pop	si
		mov	bx, word ptr [bp+2]
		push	es
		mov	al, byte ptr es:[OVH_FLAGS]
		and	al, OVH_WAS_UNLOADED
		and	byte ptr es:[OVH_FLAGS], not OVH_WAS_UNLOADED
		cbw
		mov	ds, word ptr cs:__OVRGROUP
		call	dword ptr ds:[OVR_HEAP_HOOK]
		pop	es
@@target_loaded:
		mov	ax, word ptr es:[OVH_LOADED]
@@set_segment:
		pop	es
		mov	word ptr [bp+4], ax
		mov	dx, di
		lods	word ptr es:[si]
		xchg	di, ax
		lods	word ptr es:[si]
		mov	ds, ax
		lods	word ptr es:[si]
		xchg	si, ax
		cmp	dx, 1
		adc	dx, 0
		xchg	dx, ax
		mov	sp, bp
		pop	bp
		retf	4

; ---------------------------------------------------------------------------
; OVR_HEAP_EVENT(event, handle, arg): far pascal, the callback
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
		mov	es, word ptr [bp+0Ah]		; the handle's segment: the header
		mov	bx, word ptr [bp+0Ch]		; event
		dec	bx
		shl	bx, 1
		db	0FFh,97h		; call word ptr [bx+OVR_EVENT_HANDLERS] with a 16-bit
		dw	OVR_EVENT_HANDLERS	; displacement, which TASM never emits for a small constant
		pop	di
		pop	si
		xor	ax, ax
		pop	ds
		mov	sp, bp
		pop	bp
		retf	8

; ---------------------------------------------------------------------------
; OVR_EVENT_LOAD: heap event 2, the block has memory: read the overlay into
; it.  Its code and fixups in one read when they fit one segment: then the fixups
; are applied in place and the block shrinks to the code.  Else the fixups are
; read into OVR_FIXUP_BUFFER and applied from there.  Stops the program (abort,
; 0F002h) on a read error.  (Reached through OVR_EVENT_HANDLERS.)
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
		pushf		; carry: the fixups apart
		push	word ptr ds:[OVR_FILE_HANDLE]
		push	word ptr es:[OVH_LOADED]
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
		ret
@@read_error:
		mov	ax, 0F002h
		jmp	far ptr _abort

; ---------------------------------------------------------------------------
; OVR_EVENT_DISCARD: heap events 1 and 4, the block loses its memory.  Puts
; the entries back to int 3Fh (OVR_UNPATCH_TRAPS; the port leaves that to event 6),
; then if arg is not 0 tells OVR_HEAP_HOOK (AX = 1).  The overlay is no longer
; loaded.
OVR_EVENT_DISCARD:
		call	OVR_UNPATCH_TRAPS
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
; OVR_EVENT_SET_ADDRESS: heap event 5: OVH_LOADED = OVH_HANDLE.
OVR_EVENT_SET_ADDRESS:
		mov	ax, word ptr es:[OVH_HANDLE]
		mov	word ptr es:[OVH_LOADED], ax
		ret

; ---------------------------------------------------------------------------
; OVR_EVENT_MOVED: heap event 3, the code is now at segment arg.  Return
; frames into the old copy and the patched entries (when they are jmp far) get
; the new segment, and the block at the new place names its header (BLOCK_OWNER).
OVR_EVENT_MOVED:
		mov	ax, word ptr [bp+6]
		cmp	byte ptr es:[OVH_ENTRIES], 0CDh
		je	@@set
		mov	dx, word ptr es:[OVH_LOADED]
		call	OVR_SCAN_RETURNS
		mov	cx, word ptr es:[OVH_ENTRY_COUNT]
		mov	di, OVH_ENTRIES+3		; the jmp far's segment
		cld
@@entry:
		stosw
		add	di, 3
		loop	@@entry
@@set:
		mov	word ptr es:[OVH_LOADED], ax
		push	ds
		dec	ax
		mov	ds, ax
		mov	word ptr ds:[BLOCK_OWNER], es
		pop	ds
		ret

; ---------------------------------------------------------------------------
; OVR_IMAGE_SIZE(header): near pascal, a far pointer whose segment is a header
; (HPEVICT.C).  Returns its code and fixups' size, or the code's alone when the sum
; does not fit 16 bits.  Name from symbols.tsv.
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
