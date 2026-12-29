; OVREXMEM.ASM: image 04B63h..05170h of BCCX.OVY, in the resident code segment (F00940,
; selector 3Fh, offsets 4223h..4830h).  Hand-written assembly.
;
; This is bcc's OVREXMEM (../../../../bcc/src/overlay/OVREXMEM.ASM): the overlay
; manager's EMS and extended-memory support, the heap's callback table and the mode
; stubs into CHANGE_HEAP_NODE_MODE, rebuilt for protected mode under the DOS extender:
;   - EMS calls go through the extender (EMS_CALL) instead of int 67h;
;   - DETECT_EXTENDED_MEMORY is a stub that finds nothing, so the extended-memory
;     routines after it are bcc's code, kept but not reached in BCCX;
;   - new: a handler for exception 0Bh (segment not present), which loads an overlay
;     whose code selector is not present, and its install/remove toggle.
; Its data are named in OVRDATA.INC.
;
;   04B63  CALL_SELF_FOREVER_2  calls itself (like RHAPI.C's CALL_SELF_FOREVER)
;   04B6B  INIT_EXT_BANK        stub: no extended-memory bank
;   04B95  EMM_NAME             'EMMXXXX0'
;   04B9E  DETECT_EMS           EMS present? free pages
;   04C54  ALLOCATE_EMS_PAGES   claim pages, allocate a handle
;   04CBC  FREE_EMS_HANDLE      free our handle
;   04CE7  EMS_CALL             int 67h through the DOS extender
;   04D06  DETECT_EXTENDED_MEMORY  stub: none
;   04D0B  CLAIM_EXTENDED_MEMORY, 04DE3 OVR_RELEASE_EXT_MEMORY,
;   04E37  MOVE_EXTENDED_MEMORY  (bcc's, not reached)
;   04EE4  two empty far stubs
;   04EE6  CALLBACK_TABLE_SEG, CODE_ALIAS_SELECTOR
;   04EEA  CALL_NODE_CALLBACK     far call through the callback table
;   04F05  REGISTER_FAR_CALLBACK
;   04FD1  NOT_PRESENT_VECTOR, 04FD5 HOOK_IRQ3_VECTOR / HOOK_IRQ3_VECTOR (toggle it)
;   04FFB  NOT_PRESENT_HANDLER  exception 0Bh (or IRQ 3)
;   050E1  RETF_STUB
;   050E2  NODE_MODE_SHIM_SIZED, 050F9 NODE_MODE_SHIM, 05111..0516C the mode stubs

	.286p
	locals
	include	OVRDATA.INC

	public	CALL_NODE_CALLBACK
	public	REGISTER_FAR_CALLBACK
	public	HOOK_IRQ3_VECTOR
	public	HOOK_IRQ3_VECTOR
	public	EMS_CALL
	public	CODE_ALIAS_SELECTOR

; far entry points in FARENTRY.ASM (selector 3Fh: the resident code)
	extrn	POOL_INIT_3F:far		; 3F:1D7B
	extrn	FREE_HANDLE_BLOCK:far		; 3F:1E8A
	extrn	CHANGE_HEAP_NODE_MODE_3F:far	; 3F:25A2
	extrn	HANDLE_ITEM_POINTER_3F:far	; 3F:3249

	extrn	TOGGLE_HEAP_LOCK:near		; HEAPMAIN.C

ifdef BCX
; this module's part of the manager's data, 0000h. BCCX has all parts in OVRDATA.ASM
_OVRDATA_	segment para public 'OVRINFO'
	db	'VDISK', 0	; not used by this module or OVRMGR.ASM
	db	0Ah dup (0)
	dw	0		; OVR_CALLBACK_CAPACITY
	dw	0		; OVR_CALLBACK_USED
_OVRDATA_	ends
endif

F00940	segment byte public 'CODE'
	assume	cs:F00940
	extrn	__OVRGROUP:word			; OVRMGR.ASM: the selector of the data
	extrn	HEAP_PROGRAM_DS:word		; OVRMGR.ASM: the program's DS

; ---------------------------------------------------------------------------
; 04B63 CALL_SELF_FOREVER_2: calls itself until the stack overflows.  Nothing
; calls it; RHAPI.C has a function of the same shape.
CALL_SELF_FOREVER_2:
	push	bp
	mov	bp, sp
	call	CALL_SELF_FOREVER_2
	pop	bp
	ret

; ---------------------------------------------------------------------------
; 04B6B INIT_EXT_BANK(base, size): BCCX's stub for bcc's EXTBANK.C entry, reached
; as INIT_EXT_BANK (FARENTRY.ASM, 3F:422B).  Far pascal, loads DS like a _loadds C
; function.  It stores both long arguments back where they are and returns 0L:
; there is no extended-memory bank under the extender.
INIT_EXT_BANK:
	push	bp
	mov	bp, sp
	push	ds
	mov	ax, DGROUP_SEL
	mov	ds, ax
	mov	ax, word ptr [bp+0Ch]		; base
	mov	dx, word ptr [bp+0Ah]
	mov	word ptr [bp+0Ch], ax
	mov	word ptr [bp+0Ah], dx
	mov	ax, word ptr [bp+8]		; size
	mov	dx, word ptr [bp+6]
	mov	word ptr [bp+8], ax
	mov	word ptr [bp+6], dx
	xor	dx, dx
	xor	ax, ax
	pop	ds
	pop	bp
	retf	8

EMM_NAME	db	'EMMXXXX0', 0		; 04B95: the EMM driver's device name

; ---------------------------------------------------------------------------
; 04B9E DETECT_EMS: far, no arguments.  Looks for an EMM: the EMMXXXX0 device must
; open, be a character device that is ready for output, int 67h must be hooked,
; the EMM must report status 0 and version 3.2 or later.  Saves the page frame
; segment, then asks for the free pages.  Once EMS has been found it only asks
; for the free pages again; once it has been claimed it returns the claimed count.
; Returns the page count in AX, or 0 if there is no usable EMS.
DETECT_EMS:
	push	bp
	mov	bp, sp
	sub	sp, 102h
	push	ds
	mov	ds, word ptr cs:__OVRGROUP
	push	si
	push	di
	test	byte ptr ds:[OVR_EMS_FLAGS], EMS_PRESENT
	je	@@detect
	test	byte ptr ds:[OVR_EMS_FLAGS], EMS_CLAIMED
	jne	@@claimed
	jmp	@@free_pages
@@claimed:
	mov	ax, word ptr ds:[OVR_EMS_PAGE_COUNT]
	jmp	@@done
@@detect:
	push	ds				; open the EMM device
	push	cs
	pop	ds
	mov	dx, offset EMM_NAME
	mov	ax, 3D00h
	int	21h
	pop	ds
	mov	bx, ax
	jb	@@no_ems_0
	mov	ax, 4400h			; IOCTL: device information
	int	21h
	jb	@@close
	test	dx, 80h				; a device, not a file
	je	@@close
	mov	ax, 4407h			; IOCTL: output status
	int	21h
	jb	@@close
	push	ax
	mov	ah, 3Eh
	int	21h
	pop	ax
	cmp	al, 0FFh			; ready
	je	@@device_ok
@@close:
	mov	ah, 3Eh
	int	21h
@@no_ems_0:
	jmp	@@no_ems
@@device_ok:
	mov	ax, 3567h			; int 67h must be set
	int	21h
	mov	ax, es
	or	ax, bx
	je	@@no_ems_0
	mov	ah, 40h				; EMS: get status
	call	EMS_CALL
	or	ah, ah
	jne	@@no_ems_0
	mov	byte ptr ds:[OVR_EMS_FLAGS], EMS_PRESENT
	mov	ah, 46h				; EMS: get version
	call	EMS_CALL
	or	ah, ah
	jne	@@no_ems_0
	cmp	al, 32h				; 3.2 or later
	jb	@@no_ems_0
	mov	byte ptr ds:[OVR_EMS_VERSION], al
	mov	ah, 41h				; EMS: get page frame segment
	call	EMS_CALL
	or	ah, ah
	jne	@@no_ems_0
	mov	word ptr ds:[OVR_EMS_FRAME_SEG], bx
@@free_pages:
	mov	ah, 42h				; EMS: get page counts
	call	EMS_CALL
	or	ah, ah
	jne	@@no_ems
	mov	word ptr ds:[OVR_EMS_PAGE_COUNT], bx	; unallocated pages
	mov	word ptr ds:[OVR_EMS_HANDLE], 0FFFFh
	mov	ax, bx
	jmp	short @@done
@@no_ems:
	xor	ax, ax
	mov	byte ptr ds:[OVR_EMS_FLAGS], 0
@@done:
	pop	di
	pop	si
	pop	ds
	mov	sp, bp
	pop	bp
	retf

; ---------------------------------------------------------------------------
; 04C54 ALLOCATE_EMS_PAGES(handle, first, pages): far pascal.  Claims EMS for the
; heap, once: pages from logical page first of handle, or of a new handle of that
; many pages when handle is 0.  Saves the page map (function 47h) and restores it
; (48h).  Returns 0 if done (or already claimed), the EMM's error code, or -1 if
; there is no EMS or the calls failed.
ALLOCATE_EMS_PAGES:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:__OVRGROUP
	test	byte ptr ds:[OVR_EMS_FLAGS], EMS_PRESENT
	jne	@@present
	jmp	@@fail
@@present:
	test	byte ptr ds:[OVR_EMS_FLAGS], EMS_CLAIMED
	je	@@claim
	xor	ax, ax
	jmp	@@done
@@claim:
	or	byte ptr ds:[OVR_EMS_FLAGS], EMS_CLAIMED
	mov	ax, word ptr [bp+8]		; first
	mov	word ptr ds:[OVR_EMS_FIRST_PAGE], ax
	mov	bx, word ptr [bp+6]		; pages
	mov	word ptr ds:[OVR_EMS_PAGE_COUNT], bx
	mov	dx, word ptr [bp+0Ah]		; handle
	or	dx, dx
	jne	@@have_handle
	mov	ah, 43h				; EMS: allocate BX pages
	call	EMS_CALL
	or	ah, ah
	jne	@@fail
	or	byte ptr ds:[OVR_EMS_FLAGS], EMS_OWN_HANDLE
@@have_handle:
	mov	word ptr ds:[OVR_EMS_HANDLE], dx
	mov	ah, 47h				; EMS: save page map
	call	EMS_CALL
	or	ah, ah
	jne	@@fail
	mov	dx, word ptr ds:[OVR_EMS_HANDLE]
	mov	ah, 48h				; EMS: restore page map
	call	EMS_CALL
	mov	al, ah
	jmp	short @@done
@@fail:
	mov	ax, 0FFFFh
@@done:
	pop	ds
	pop	bp
	retf	6

; ---------------------------------------------------------------------------
; 04CBC FREE_EMS_HANDLE: far, no arguments.  Frees the EMS handle if
; ALLOCATE_EMS_PAGES allocated it, and forgets EMS.
FREE_EMS_HANDLE:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:__OVRGROUP
	test	byte ptr ds:[OVR_EMS_FLAGS], EMS_OWN_HANDLE
	je	@@done
	mov	dx, word ptr ds:[OVR_EMS_HANDLE]
ifdef BCX
	cmp	dx, -1
	je	@@done
else
	or	dx, dx
	js	@@done
endif
	mov	ah, 45h				; EMS: deallocate pages
	call	EMS_CALL
	mov	word ptr ds:[OVR_EMS_HANDLE], 0FFFFh
	mov	byte ptr ds:[OVR_EMS_FLAGS], 0
@@done:
	pop	ds
	pop	bp
	retf

; ---------------------------------------------------------------------------
; 04CE7 EMS_CALL: near.  Takes the place of int 67h in protected mode.  Pushes
; the registers as a real-mode register frame (AX, BX, CX, DX, flags, SI, DI, DS,
; ES from the top) and asks the DOS extender (int 21h, AX=0E367h: issue a real-mode
; interrupt 67h, BX=8 its frame size in words, DS:DX the frame) to run int 67h
; with them.  Returns the registers int 67h left, as they come back in the frame.
; EMSBANK.C calls it too.
EMS_CALL:
	push	es
	push	ds
	push	di
	push	si
	pushf
	push	dx
	push	cx
	push	bx
	push	ax
	mov	dx, sp				; DS:DX = the frame
	push	ss
	pop	ds
	mov	bx, 8
	mov	ax, 0E367h
	int	21h
	pop	ax
	pop	bx
	pop	cx
	pop	dx
	popf
	pop	si
	pop	di
	pop	ds
	pop	es
	ret

; ---------------------------------------------------------------------------
; 04D06 DETECT_EXTENDED_MEMORY: far.  bcc's version finds XMS or int 15h memory
; and returns the bytes free in DX:AX.  BCCX's returns AX = 0 and leaves DX as it
; was: the extender owns extended memory.
DETECT_EXTENDED_MEMORY:
	xor	ax, ax
	mov	dx, dx
	retf

; ---------------------------------------------------------------------------
; 04D0B CLAIM_EXTENDED_MEMORY(base, size): far pascal, longs.  bcc's code, which
; nothing in BCCX names (no entry in FARENTRY.ASM or bccx/symbols.tsv); with
; DETECT_EXTENDED_MEMORY a stub, EXT_PRESENT is never set.  With an XMS driver it
; allocates size bytes (rounded up to KB) and locks them; else it claims memory
; from base on the VDISK way: hooks the int 19h vector to the VDISK header segment
; and writes the end of the claimed range into it.  Sets OVR_EXT_MEMORY_START and
; END.  Returns 0 (or 0 if already claimed), -1 on failure.
CLAIM_EXTENDED_MEMORY:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:__OVRGROUP
	push	si
	push	di
	test	byte ptr ds:[OVR_EXT_FLAGS], EXT_PRESENT
	jne	@@present
	jmp	@@fail
@@present:
	test	byte ptr ds:[OVR_EXT_FLAGS], EXT_CLAIMED
	je	@@claim
	xor	ax, ax
	jmp	@@done
@@claim:
	or	byte ptr ds:[OVR_EXT_FLAGS], EXT_CLAIMED
	mov	ax, word ptr [bp+0Ah]		; DX:AX = base
	mov	dx, word ptr [bp+0Ch]
	mov	si, word ptr [bp+6]		; DI:SI = size
	mov	di, word ptr [bp+8]
	mov	bx, word ptr ds:[OVR_XMS_DRIVER]
	or	bx, word ptr ds:[OVR_XMS_DRIVER+2]
	je	@@vdisk
	mov	ax, si				; KB, rounded up
	mov	dx, di
	add	ax, 3FFh
	adc	dx, 0
	mov	bx, 400h
	div	bx
	xchg	ax, dx
	mov	ah, 9				; XMS: allocate DX KB
	call	dword ptr ds:[OVR_XMS_DRIVER]
	or	ax, ax
	je	@@fail_0
	mov	word ptr ds:[OVR_XMS_HANDLE], dx
	mov	ah, 0Ch				; XMS: lock, DX:BX = address
	call	dword ptr ds:[OVR_XMS_DRIVER]
	or	ax, ax
	je	@@fail_0
	mov	word ptr ds:[OVR_EXT_MEMORY_START], bx
	mov	word ptr ds:[OVR_EXT_MEMORY_START+2], dx
	mov	word ptr ds:[OVR_XMS_BASE], bx
	mov	word ptr ds:[OVR_XMS_BASE+2], dx
	mov	ax, bx
	add	ax, si
	adc	dx, di
	jmp	short @@set_end
@@fail_0:
	jmp	@@fail
@@vdisk:
	mov	word ptr ds:[OVR_EXT_MEMORY_START], ax
	mov	word ptr ds:[OVR_EXT_MEMORY_START+2], dx
	xor	bx, bx				; ES = segment 0, the vectors
	mov	es, bx
	push	ds
	mov	bx, VDISK_HEADER_SEL
	mov	ds, bx
	mov	bx, word ptr es:[19h*4]		; save int 19h
	mov	word ptr ds:[VDISK_SAVED_INT19], bx
	mov	bx, word ptr es:[19h*4+2]
	mov	word ptr ds:[VDISK_SAVED_INT19+2], bx
	mov	word ptr es:[19h*4], VDISK_INT19_HANDLER	; point it at the VDISK header
	mov	word ptr es:[19h*4+2], VDISK_HEADER_SEL
	mov	word ptr ds:[VDISK_FREE_START], ax		; the header's start of free memory
	mov	byte ptr ds:[VDISK_FREE_START+2], dl
	add	ax, si
	adc	dx, di
	mov	word ptr ds:[VDISK_MEMORY_END], ax		; and its end
	mov	byte ptr ds:[VDISK_MEMORY_END+2], dl
	pop	ds
@@set_end:
	mov	word ptr ds:[OVR_EXT_MEMORY_END], ax
	mov	word ptr ds:[OVR_EXT_MEMORY_END+2], dx
	xor	ax, ax
	jmp	short @@done
@@fail:
	mov	ax, 0FFFFh
@@done:
	pop	di
	pop	si
	pop	ds
	pop	bp
	retf	8

; ---------------------------------------------------------------------------
; 04DE3 OVR_RELEASE_EXT_MEMORY: far, no arguments.  bcc's: unlocks and frees the
; XMS block, or puts the int 19h vector back if it still points at the VDISK
; header.
OVR_RELEASE_EXT_MEMORY:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:__OVRGROUP
	cmp	byte ptr ds:[OVR_EXT_FLAGS], 0
	je	@@done
	cmp	word ptr ds:[OVR_XMS_HANDLE], 0
	je	@@vdisk
	mov	ah, 0Dh				; XMS: unlock
	mov	dx, word ptr ds:[OVR_XMS_HANDLE]
	call	dword ptr ds:[OVR_XMS_DRIVER]
	mov	ah, 0Ah				; XMS: free
	mov	dx, word ptr ds:[OVR_XMS_HANDLE]
	call	dword ptr ds:[OVR_XMS_DRIVER]
	jmp	short @@done
@@vdisk:
	xor	ax, ax
	mov	es, ax
	mov	ax, word ptr es:[19h*4+2]
	cmp	ax, VDISK_HEADER_SEL
	jne	@@done
	push	ds
	mov	ds, ax
	mov	ax, word ptr ds:[VDISK_SAVED_INT19]		; the saved int 19h
	mov	word ptr es:[19h*4], ax
	mov	ax, word ptr ds:[VDISK_SAVED_INT19+2]
	mov	word ptr es:[19h*4+2], ax
	pop	ds
	mov	byte ptr ds:[OVR_EXT_FLAGS], 0
@@done:
	pop	ds
	pop	bp
	retf

; ---------------------------------------------------------------------------
; 04E37 MOVE_EXTENDED_MEMORY: near, register arguments.  bcc's block move: DI:SI
; bytes (rounded up to even) from linear DX:AX to linear CX:BX.  Uses XMS function
; 0Bh when there is an XMS block (addresses under 1M as segment:offset), else int
; 15h function 87h.  Returns AX = 0, or carry set and AX = -1 on error.
MOVE_EXTENDED_MEMORY:
	push	ds
	push	es
	add	si, 1
	adc	di, 0
	and	si, -2
	cld
	mov	ds, word ptr cs:__OVRGROUP
	cmp	word ptr ds:[OVR_XMS_HANDLE], 0
	je	@@int15
	mov	word ptr ds:[XMS_MOVE_LENGTH], si
	mov	word ptr ds:[XMS_MOVE_LENGTH+2], di
	cmp	dl, 10h				; source at 1M or above:
	jb	@@source_low
	mov	si, word ptr ds:[OVR_XMS_HANDLE]	; an offset in our block
	mov	word ptr ds:[XMS_MOVE_SRC_HANDLE], si
	sub	ax, word ptr ds:[OVR_XMS_BASE]
	sbb	dx, word ptr ds:[OVR_XMS_BASE+2]
	jmp	@@source_set
@@source_low:
	mov	word ptr ds:[XMS_MOVE_SRC_HANDLE], 0	; segment:offset
	ror	dx, 4
@@source_set:
	mov	word ptr ds:[XMS_MOVE_SRC_OFFSET], ax
	mov	word ptr ds:[XMS_MOVE_SRC_OFFSET+2], dx
	cmp	cl, 10h				; the same for the destination
	jb	@@dest_low
	mov	si, word ptr ds:[OVR_XMS_HANDLE]
	mov	word ptr ds:[XMS_MOVE_DST_HANDLE], si
	sub	bx, word ptr ds:[OVR_XMS_BASE]
	sbb	cx, word ptr ds:[OVR_XMS_BASE+2]
	jmp	@@dest_set
@@dest_low:
	mov	word ptr ds:[XMS_MOVE_DST_HANDLE], 0
	ror	cx, 4
@@dest_set:
	mov	word ptr ds:[XMS_MOVE_DST_OFFSET], bx
	mov	word ptr ds:[XMS_MOVE_DST_OFFSET+2], cx
	mov	ah, 0Bh				; XMS: move
	nosmart
	lea	si, ds:[XMS_MOVE_LENGTH]
	smart
	call	dword ptr ds:[OVR_XMS_DRIVER]
	or	ax, ax
	jne	@@ok
	stc
	jmp	short @@error
@@int15:
	shr	di, 1				; words
	rcr	si, 1
	mov	word ptr ds:[GDT_SOURCE_BASE], ax
	mov	byte ptr ds:[GDT_SOURCE_BASE_HI], dl
	mov	word ptr ds:[GDT_DEST_BASE], bx
	mov	byte ptr ds:[GDT_DEST_BASE_HI], cl
	mov	cx, si
	nosmart
	lea	si, ds:[XMS_MOVE_LENGTH]	; ES:SI = the GDT
	smart
	push	ds
	pop	es
	mov	ah, 87h				; int 15h: move extended memory
	int	15h
	jae	@@ok
@@error:
	sbb	ax, ax
	stc
	jmp	short @@done
@@ok:
	xor	ax, ax
@@done:
	pop	es
	pop	ds
	ret

; 04EE4: two empty far routines, as in bcc.
EMPTY_FAR_STUB_1:
	retf
EMPTY_FAR_STUB_2:
	retf

CALLBACK_TABLE_SEG	dw	0	; 04EE6 (cs:45A6): the callback table's selector,
					; set by POOL_INIT through the far pointer below
CODE_ALIAS_SELECTOR	dw	0	; 04EE8 (cs:45A8): a writable alias of this code
					; segment, set by HEAPMAIN.C's INIT_MAIN_HEAP.  The
					; code writes its own variables through it, and
					; CODE_ALIAS_SELECTOR:CALLBACK_TABLE_SEG is the far
					; pointer to the table's handle (bcc's
					; CALLBACK_TABLE_PTR_SEG held CS for that)

; ---------------------------------------------------------------------------
; 04EEA CALL_NODE_CALLBACK(node, ...): near.  Takes its own return address off and
; puts it in place of the node argument, the word 8 bytes up, then calls far the
; callback that the node's byte at 16h numbers, leaving the other arguments for
; it.  The callback's own return then goes back to our caller.
CALL_NODE_CALLBACK:
	pop	ax
	mov	bx, sp
	xchg	word ptr ss:[bx+8], ax		; AX = node
	mov	bx, ax
	mov	bl, byte ptr [bx+16h]		; the node's callback number
	xor	bh, bh
	shl	bx, 1
	shl	bx, 1
	mov	es, word ptr cs:CALLBACK_TABLE_SEG
	call	dword ptr es:[bx]
	ret

; ---------------------------------------------------------------------------
; 04F05 REGISTER_FAR_CALLBACK(info): near pascal, info a far pointer.  Returns the
; callback's number in the table, adding it if it is not there: the table starts
; with 16 bytes (POOL_INIT on first use) and grows 16 bytes at a time
; (CHANGE_HEAP_NODE_MODE, resize) up to 256 bytes.  Entry 0 is never used: the
; first one added is 1.  Returns 0 if the table could not be made or is full.
REGISTER_FAR_CALLBACK:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:__OVRGROUP
	mov	cx, word ptr cs:CALLBACK_TABLE_SEG
	jcxz	@@new_table
	mov	es, cx
	mov	ax, word ptr [bp+4]		; DX:AX = info
	mov	dx, word ptr [bp+6]
	mov	cx, word ptr ds:[OVR_CALLBACK_USED]
	shr	cx, 1
	shr	cx, 1
	xor	bx, bx
@@search:
	cmp	word ptr es:[bx+2], dx
	jne	@@next
	cmp	word ptr es:[bx], ax
	je	@@found
@@next:
	add	bx, 4
	loop	@@search
	mov	bx, word ptr ds:[OVR_CALLBACK_USED]
	cmp	bx, word ptr ds:[OVR_CALLBACK_CAPACITY]
	jb	@@add
	cmp	bx, 100h
	jb	@@grow
	xor	bx, bx				; full
	jmp	@@return
@@grow:
	mov	ax, 1000h			; mode and mask: resize
	push	ax
	push	ax
	push	word ptr cs:CODE_ALIAS_SELECTOR
	mov	ax, offset CALLBACK_TABLE_SEG
	push	ax
	add	bx, 10h
	push	bx
	call	far ptr CHANGE_HEAP_NODE_MODE_3F
	xor	bx, bx
	or	ax, ax
	jne	@@return
@@add:
	mov	es, word ptr cs:CALLBACK_TABLE_SEG
	mov	bx, word ptr ds:[OVR_CALLBACK_USED]
	mov	ax, word ptr [bp+4]
	mov	word ptr es:[bx], ax
	mov	ax, word ptr [bp+6]
	mov	word ptr es:[bx+2], ax
	add	word ptr ds:[OVR_CALLBACK_USED], 4
@@found:
	shr	bx, 1
	shr	bx, 1
@@return:
	mov	ax, bx
	pop	ds
	pop	bp
	ret	4
@@new_table:
	mov	es, word ptr cs:HEAP_PROGRAM_DS	; with no default owner tag
	mov	al, byte ptr es:[HEAP_DEFAULT_OWNER_TAG]
	push	ax
	mov	byte ptr es:[HEAP_DEFAULT_OWNER_TAG], 0
	push	word ptr cs:CODE_ALIAS_SELECTOR
	mov	ax, offset CALLBACK_TABLE_SEG
	push	ax
	mov	ax, 10h
	push	ax
	call	far ptr POOL_INIT_3F
	mov	es, word ptr cs:HEAP_PROGRAM_DS
	pop	bx
	mov	byte ptr es:[HEAP_DEFAULT_OWNER_TAG], bl
	xor	bx, bx
	or	ax, ax
	jne	@@return
	mov	word ptr ds:[OVR_CALLBACK_CAPACITY], 10h
	mov	word ptr ds:[OVR_CALLBACK_USED], 4	; skip entry 0
	jmp	@@add

	db	0FFh		; 04FD0: not referenced

; 04FD1 (cs:4691): the far pointer HOOK_IRQ3_VECTOR swaps with the int 0Bh vector:
; NOT_PRESENT_HANDLER while it is not installed, the previous handler while it is.
NOT_PRESENT_VECTOR	dw	offset NOT_PRESENT_HANDLER, RESIDENT_CODE_SEL

; ---------------------------------------------------------------------------
; 04FD5 HOOK_IRQ3_VECTOR, HOOK_IRQ3_VECTOR: near, no arguments.  Swaps the int 0Bh
; vector with NOT_PRESENT_VECTOR, so the first call installs NOT_PRESENT_HANDLER and
; the second puts the old handler back.  HEAPMAIN.C calls it as HOOK_IRQ3_VECTOR at
; start-up and RHINIT.C as HOOK_IRQ3_VECTOR at exit.
HOOK_IRQ3_VECTOR:
HOOK_IRQ3_VECTOR:
	push	ds
	mov	ax, 350Bh			; ES:BX = the int 0Bh vector
	int	21h
	push	es
	push	bx
	mov	ax, 250Bh
	mov	dx, word ptr cs:NOT_PRESENT_VECTOR
	mov	ds, word ptr cs:NOT_PRESENT_VECTOR+2
	int	21h
	mov	ds, word ptr cs:CODE_ALIAS_SELECTOR
	pop	word ptr ds:NOT_PRESENT_VECTOR
	pop	word ptr ds:NOT_PRESENT_VECTOR+2
	pop	ds
	ret

; ---------------------------------------------------------------------------
; 04FFB NOT_PRESENT_HANDLER: the int 0Bh handler.  Int 0Bh is IRQ 3 as well as the
; processor's segment-not-present exception, so it first asks the interrupt
; controller: if IRQ 3 is in service, it passes the interrupt to real mode through
; the DOS extender (int 21h, AX=0E30Bh, DS:DX the registers) and returns.
;
; Otherwise it is the exception: the error code (the selector) is on the stack
; above IP, CS and the flags.  The heap marks a discarded overlay's code
; selector not present, so for a selector of the heap (an LDT selector between
; PM_SEL_FIRST and PM_SEL_LIMIT) whose handle item is an overlay header (it starts
; with the trap instruction), it makes the code present (CHANGE_HEAP_NODE_MODE,
; mode 2000h, which loads it) and tells OVR_HEAP_HOOK: AX = -1 if the overlay was
; not loaded before, else 0; BX = the offset being called (from the jmp far of the
; header's entry, or the return offset of a retf).  A retf to the overlay is sent
; through RETF_STUB, so that it runs again with the code in place.  For any other
; selector, a "pop ds" or "pop es" of it gets 0 instead; anything else stops at
; an int 3.
NOT_PRESENT_HANDLER:
	push	ax
	mov	al, 0Bh				; read the PIC's in-service register
	out	20h, al
	in	al, 20h
	test	al, 8				; IRQ 3?
	je	@@exception
	pop	ax
	push	ds
	push	es
	pusha
	mov	dx, sp
	push	ss
	pop	ds
	xor	bx, bx
	mov	ax, 0E30Bh			; reflect int 0Bh to real mode
	int	21h
	popa
	pop	es
	pop	ds
	iret
@@exception:
	pop	ax
	push	bp
	mov	bp, sp				; [bp+2] error code, [bp+4] IP,
	push	ds				; [bp+6] CS, [bp+8] flags
	push	bx
	mov	bx, word ptr [bp+2]
	mov	ds, word ptr cs:HEAP_PROGRAM_DS
	cmp	bx, word ptr ds:[PM_SEL_FIRST]
	jb	@@not_ours
	cmp	bx, word ptr ds:[PM_SEL_LIMIT]
	jae	@@not_ours
	and	bx, 7
	cmp	bl, 4				; an LDT selector, RPL 0
	je	@@heap_selector
@@not_ours:
	jmp	@@unhandled
@@heap_selector:
	pusha
	push	es
	push	word ptr [bp+2]
	call	far ptr HANDLE_ITEM_POINTER_3F	; DX:AX = its handle item
	mov	es, word ptr cs:__OVRGROUP
	mov	bx, word ptr es:[OVR_TRAP_INSN]
	mov	es, dx
	cmp	bx, word ptr es:[OVH_TRAP]	; an overlay header?
	jne	@@not_overlay
	push	word ptr es:[OVH_LOADED]
	push	es
	push	2000h				; mode
	push	2000h				; mask
	push	dx				; the handle
	push	ax
	push	0				; size
	call	TOGGLE_HEAP_LOCK
	call	far ptr CHANGE_HEAP_NODE_MODE_3F
	push	ax
	call	TOGGLE_HEAP_LOCK
	pop	ax
	or	ax, ax
	je	@@present
	int	3
@@present:
	pop	es				; the header
	pop	ax				; its OVH_LOADED before
	mov	dx, es
	xor	dl, 8				; the header's code selector
	mov	es, dx
	cmp	dx, word ptr [bp+6]
	je	@@in_header
	lds	bx, dword ptr [bp+4]		; a retf from elsewhere?
	cmp	byte ptr [bx], 0CBh
	jne	@@return_offset
	mov	word ptr [bp+4], offset RETF_STUB	; run it again from here
	mov	word ptr [bp+6], cs
@@return_offset:
	mov	bx, word ptr [bp+0Ah]
	jmp	short @@tell_hook
@@in_header:
	mov	bx, word ptr [bp+4]		; the entry's jmp far: its offset
	mov	bx, word ptr es:[bx+1]
@@tell_hook:
	or	ax, ax
	cmp	ax, 1				; -1 if it was not loaded, else 0
	sbb	ax, ax
	mov	ds, word ptr cs:__OVRGROUP
	call	dword ptr ds:[OVR_HEAP_HOOK]
@@return:
	pop	es
	popa
	pop	bx
	pop	ds
	pop	bp
	add	sp, 2				; drop the error code
	iret
@@unhandled:
	pop	bx
	pop	ds
	pop	bp
	int	3
	add	sp, 2
	iret
@@not_overlay:
	les	bx, dword ptr [bp+4]		; the faulting instruction
	mov	al, byte ptr es:[bx]
	cmp	al, 1Fh				; pop ds
	je	@@zero_selector
	cmp	al, 7				; pop es
	jne	@@not_a_pop
@@zero_selector:
	mov	word ptr [bp+0Ah], 0		; it pops 0 instead
	jmp	@@return
@@not_a_pop:
	pop	es
	popa
	jmp	@@unhandled

; 050E1: a far return, where NOT_PRESENT_HANDLER resumes an interrupted retf.
RETF_STUB:
	retf

; ---------------------------------------------------------------------------
; 050E2 NODE_MODE_SHIM_SIZED, 050F9 NODE_MODE_SHIM: jumped to by the mode stubs
; below with DX = mode and AX = mask.  The stub was called far with (handle, size)
; or (handle) on the stack, pascal; the shim rebuilds the frame as
; CHANGE_HEAP_NODE_MODE(mode, mask, handle, size), size 0 for the short form, and
; jumps there, so it returns straight to the stub's caller.
NODE_MODE_SHIM_SIZED:
	mov	bx, sp
	xchg	word ptr ss:[bx+8], dx		; mode for the handle's selector
	xchg	word ptr ss:[bx+6], ax		; mask for its offset
	pop	bx				; the return address
	pop	es
	pop	cx				; size
	push	dx
	push	ax
	push	cx
	push	es
	push	bx
	jmp	far ptr CHANGE_HEAP_NODE_MODE_3F
NODE_MODE_SHIM:
	mov	bx, sp
	xchg	word ptr ss:[bx+6], dx
	xchg	word ptr ss:[bx+4], ax
	pop	bx
	pop	es
	push	dx
	push	ax
	xor	cx, cx				; size 0
	push	cx
	push	es
	push	bx
	jmp	far ptr CHANGE_HEAP_NODE_MODE_3F

; ---------------------------------------------------------------------------
; 05111..0516C: far entries, each CHANGE_HEAP_NODE_MODE with one mode and mask.
; Mode bits are set where they are in mask; the ones in mask but not in mode are
; cleared.  1000h resizes, 8 and 10h fix the block at the low or high end.
; Those reached through FARENTRY.ASM keep its names (3F:47D8 on).
RESIZE_POOL_BLOCK:			; 05111 (handle, size): resize
	mov	dx, 1000h
	mov	ax, dx
	jmp	NODE_MODE_SHIM_SIZED
HEAP_MODE_SET_BIT5:			; 05118 (handle)
	mov	dx, 20h
	mov	ax, dx
	jmp	NODE_MODE_SHIM
HEAP_MODE_CLEAR_BIT5:			; 0511F (handle)
	xor	dx, dx
	mov	ax, 20h
	jmp	short NODE_MODE_SHIM
HEAP_MODE_SET_BIT13:			; 05126 (handle)
	mov	dx, 2000h
	mov	ax, dx
	jmp	NODE_MODE_SHIM
FIX_HEAP_NODE_LOW:			; 0512D (handle)
	mov	dx, 8
	mov	ax, dx
	jmp	NODE_MODE_SHIM
FIX_HEAP_NODE_HIGH:			; 05134 (handle)
	mov	dx, 10h
	mov	ax, dx
	jmp	short NODE_MODE_SHIM
UNFIX_HEAP_NODE:			; 0513B (handle): clear 8 and 10h
	xor	dx, dx
	mov	ax, 18h
	jmp	short NODE_MODE_SHIM
RESIZE_FIXED_LOW:			; 05142 (handle, size)
	mov	dx, 808h
	mov	ax, dx
	jmp	short NODE_MODE_SHIM_SIZED
RESIZE_FIXED_HIGH:			; 05149 (handle, size)
	mov	dx, 810h
	mov	ax, dx
	jmp	short NODE_MODE_SHIM_SIZED
HEAP_MODE_SET_BIT13_FIX_LOW:		; 05150 (handle)
	mov	dx, 2008h
	mov	ax, dx
	jmp	short NODE_MODE_SHIM
HEAP_MODE_SET_BIT6:			; 05157 (handle)
	mov	dx, 40h
	mov	ax, dx
	jmp	short NODE_MODE_SHIM
HEAP_MODE_SET_BITS5_6:			; 0515E (handle)
	mov	dx, 60h
	mov	ax, dx
	jmp	short NODE_MODE_SHIM
HEAP_MODE_CLEAR_BIT6:			; 05165 (handle)
	xor	dx, dx
	mov	ax, 40h
	jmp	short NODE_MODE_SHIM
FREE_HANDLE_BLOCK_JUMP:			; 0516C
	jmp	far ptr FREE_HANDLE_BLOCK
F00940	ends
	end
