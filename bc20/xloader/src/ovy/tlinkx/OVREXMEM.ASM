; OVREXMEM.ASM: image 0F68Dh..0FB5Bh of TLINKX.OVY, in the heap's code segment CODE2
; (selector 0DFh, frame image 0CD30h, offsets 295Dh..2E2Bh).  Hand-written assembly.
;
; This is TLINK's OVREXMEM (../../../../tlink/src/heap/OVREXMEM.ASM): the overlay
; manager library's EMS and extended-memory support, the heap's callback table and
; the mode stubs into CHANGE_HEAP_NODE_MODE, rebuilt for protected mode under the DOS
; extender.  It is the same rebuild as BCCX's (../bccx/OVREXMEM.ASM), instruction for
; instruction where both have the code, with TLINKX's own data offsets and selectors:
;   - EMS calls go through the extender (EMS_CALL) instead of int 67h;
;   - DETECT_EXTENDED_MEMORY is a stub that finds nothing, so the extended-memory
;     routines after it are TLINK's code, kept but not reached;
;   - the callback number is the node's byte at 16h (TLINK's is at 12h), and the
;     callback table's far pointer uses CODE_ALIAS_SELECTOR, as in BCCX.
; Where it differs from BCCX's:
;   - no CALL_SELF_FOREVER_2 or INIT_EXT_BANK in front: TLINKX has EXTBANK.C as C,
;     linked just before this module;
;   - TLINKX has no overlays, so there is no segment-not-present handler
;     (BCCX's NOT_PRESENT_VECTOR .. RETF_STUB, 04FD0..050E1);
;   - the two empty far stubs BCCX has after MOVE_EXTENDED_MEMORY are one empty far
;     stub at the end, just before FREE_HANDLE_BLOCK_JUMP, where TLINK has it;
;   - FREE_EMS_HANDLE tests the handle with "cmp dx, -1 / je", BCCX's with
;     "or dx, dx / js".
; It also holds the two code words the heap loads its data selectors from.
; Linked into CODE2 after EXTBANK.OBJ (tools/tlinkx_link.py).
;
;   0F68D  OVRGROUP_SELECTOR     the overlay data selector (137h)
;   0F68F  HEAP_PROGRAM_DS       the program's data selector (1A7h)
;   0F691  EMM_NAME              'EMMXXXX0'
;   0F69A  DETECT_EMS            EMS present? free pages
;   0F750  ALLOCATE_EMS_PAGES    claim pages, allocate a handle
;   0F7B8  FREE_EMS_HANDLE       free our handle
;   0F7E4  EMS_CALL              int 67h through the DOS extender
;   0F803  DETECT_EXTENDED_MEMORY  stub: none
;   0F808  CLAIM_EXTENDED_MEMORY, 0F8E0 OVR_RELEASE_EXT_MEMORY,
;   0F934  MOVE_EXTENDED_MEMORY  (TLINK's, not reached)
;   0F9E1  CALLBACK_TABLE_SEG, 0F9E3 CODE_ALIAS_SELECTOR
;   0F9E5  CALL_NODE_CALLBACK      far call through the callback table
;   0FA00  REGISTER_FAR_CALLBACK
;   0FACB  NODE_MODE_SHIM_SIZED, 0FAE2 NODE_MODE_SHIM, 0FAFA..0FB4E the mode stubs
;   0FB55  EMPTY_FAR_STUB, 0FB56 FREE_HANDLE_BLOCK_JUMP

	.286p
	locals

; ---- selectors (the image has no relocations: they are numbers) ----
OVRGROUP_SEL		equ	0137h	; the overlay manager's data (BCCX's __OVRGROUP)
DGROUP_SEL		equ	01A7h	; the program's data segment (DGROUP)
VDISK_HEADER_SEL	equ	0177h	; the fake VDISK header (TLINK's BCC_SEG_50)

; ---- the fake VDISK header (VDISK_HEADER_SEL) ----
VDISK_MEMORY_END	equ	002Ch	; 3 bytes: the end of the memory claimed
VDISK_SAVED_INT19	equ	002Fh	; dword: the int 19h vector before ours
VDISK_FREE_START	equ	003Ah	; 3 bytes: the start of the free memory
VDISK_INT19_HANDLER	equ	003Fh	; our int 19h handler: on to VDISK_SAVED_INT19

; ---- OVRGROUP_SEL: the callback table (REGISTER_FAR_CALLBACK) ----
OVR_CALLBACK_CAPACITY	equ	0010h	; word: bytes the table can hold
OVR_CALLBACK_USED	equ	0012h	; word: bytes in use, 4 per far pointer

; ---- OVRGROUP_SEL: EMS (the C names the first three: tlinkx/symbols.tsv) ----
OVR_EMS_FRAME_SEG	equ	0020h	; word: the page frame segment (EMS function 41h)
OVR_EMS_HANDLE		equ	0022h	; word: our handle, -1 when there is none
OVR_EMS_FIRST_PAGE	equ	0024h	; word: the first logical page the heap uses
OVR_EMS_PAGE_COUNT	equ	0026h	; word: free pages (function 42h), then pages in use
OVR_EMS_FLAGS		equ	0028h	; byte: EMS_xxx below
OVR_EMS_VERSION		equ	0029h	; byte: the EMM version, BCD (function 46h)
EMS_PRESENT		equ	01h	; an EMM 3.2 or later was found
EMS_CLAIMED		equ	02h	; ALLOCATE_EMS_PAGES has run
EMS_OWN_HANDLE		equ	04h	; the handle is ours to free

; ---- OVRGROUP_SEL: extended memory (CLAIM_EXTENDED_MEMORY and the rest) ----
; TLINK's layout, as in bcc: BCCX's copy has these 90h bytes higher.
OVR_EXT_MEMORY_START	equ	002Ah	; dword: first linear address the heap may use
OVR_EXT_MEMORY_END	equ	002Eh	; dword: the address past the last one
OVR_EXT_FLAGS		equ	0032h	; byte: EXT_xxx below
EXT_PRESENT		equ	01h
EXT_CLAIMED		equ	02h
OVR_XMS_DRIVER		equ	0033h	; dword: the XMS driver's entry point, 0 if none
OVR_XMS_HANDLE		equ	0037h	; word: our XMS block, 0 if none
OVR_XMS_BASE		equ	0039h	; dword: the linear address of the locked block
; The block move's parameters: an XMS extended memory move structure, and for int 15h
; function 87h the start of its GDT, whose descriptors overlap the structure's tail.
XMS_MOVE_LENGTH		equ	003Dh	; dword: bytes to move
XMS_MOVE_SRC_HANDLE	equ	0041h	; word: 0 means a real-mode seg:offset follows
XMS_MOVE_SRC_OFFSET	equ	0043h	; dword
XMS_MOVE_DST_HANDLE	equ	0047h	; word
XMS_MOVE_DST_OFFSET	equ	0049h	; dword
GDT_SOURCE_BASE		equ	004Fh	; int 15h/87h: the source descriptor's base, low word
GDT_SOURCE_BASE_HI	equ	0051h	; and its high byte
GDT_DEST_BASE		equ	0057h	; the destination descriptor's base, low word
GDT_DEST_BASE_HI	equ	0059h	; and its high byte

; ---- the program's data segment (DGROUP_SEL), TLINKX's offsets ----
HEAP_DEFAULT_OWNER_TAG	equ	038Eh	; byte

; Far entry points in the heap's own code segment (CODE2, selector 0DFh, frame image
; 0CD30h): offset = image address - 0CD30h.  They are C functions of other objects,
; static there, so they are reached at fixed addresses.
HEAP_CODE	segment at 0DFh
	org	1518h
POOL_INIT	label	far		; 0E248 (POOLINIT.C)
	org	15FCh
FREE_HANDLE_BLOCK	label	far	; 0E32C (HPFREEHB.C)
	org	1928h
CHANGE_HEAP_NODE_MODE	label	far	; 0E658 (RHAPI.C)
HEAP_CODE	ends

CODE2	segment byte public 'CODE'
	assume	cs:CODE2
	public	HEAP_PROGRAM_DS
	public	DETECT_EMS
	public	ALLOCATE_EMS_PAGES
	public	FREE_EMS_HANDLE
	public	EMS_CALL
	public	CODE_ALIAS_SELECTOR
	public	CALL_NODE_CALLBACK
	public	REGISTER_FAR_CALLBACK

OVRGROUP_SELECTOR	dw	OVRGROUP_SEL	; 0F68D: the overlay data's selector
HEAP_PROGRAM_DS		dw	DGROUP_SEL	; 0F68F: the program's DS, loaded through CS
EMM_NAME		db	'EMMXXXX0', 0	; 0F691: the EMM driver's device name

; ---------------------------------------------------------------------------
; 0F69A DETECT_EMS: far, no arguments.  Looks for an EMM: the EMMXXXX0 device must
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
	mov	ds, word ptr cs:OVRGROUP_SELECTOR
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
; 0F750 ALLOCATE_EMS_PAGES(handle, first, pages): far pascal.  Claims EMS for the
; heap, once: pages from logical page first of handle, or of a new handle of that
; many pages when handle is 0.  Saves the page map (function 47h) and restores it
; (48h).  Returns 0 if done (or already claimed), the EMM's error code, or -1 if
; there is no EMS or the calls failed.
ALLOCATE_EMS_PAGES:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:OVRGROUP_SELECTOR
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
; 0F7B8 FREE_EMS_HANDLE: far, no arguments.  Frees the EMS handle if
; ALLOCATE_EMS_PAGES allocated it, and forgets EMS.  (BCCX's tests the handle's
; sign; this one compares it with -1, as TLINK's does.)
FREE_EMS_HANDLE:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:OVRGROUP_SELECTOR
	test	byte ptr ds:[OVR_EMS_FLAGS], EMS_OWN_HANDLE
	je	@@done
	mov	dx, word ptr ds:[OVR_EMS_HANDLE]
	cmp	dx, -1				; none
	je	@@done
	mov	ah, 45h				; EMS: deallocate pages
	call	EMS_CALL
	mov	word ptr ds:[OVR_EMS_HANDLE], 0FFFFh
	mov	byte ptr ds:[OVR_EMS_FLAGS], 0
@@done:
	pop	ds
	pop	bp
	retf

; ---------------------------------------------------------------------------
; 0F7E4 EMS_CALL: near.  Takes the place of int 67h in protected mode.  Pushes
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
; 0F803 DETECT_EXTENDED_MEMORY: far.  TLINK's version finds XMS or int 15h memory
; and returns the bytes free in DX:AX.  This one returns AX = 0 and leaves DX as it
; was: the extender owns extended memory.  Nothing in TLINKX names it.
DETECT_EXTENDED_MEMORY:
	xor	ax, ax
	mov	dx, dx
	retf

; ---------------------------------------------------------------------------
; 0F808 CLAIM_EXTENDED_MEMORY(base, size): far pascal, longs.  TLINK's code, which
; nothing in TLINKX names; with DETECT_EXTENDED_MEMORY a stub, EXT_PRESENT is never
; set.  With an XMS driver it allocates size bytes (rounded up to KB) and locks
; them; else it claims memory from base on the VDISK way: hooks the int 19h vector
; to the VDISK header segment and writes the end of the claimed range into it.
; Sets OVR_EXT_MEMORY_START and END.  Returns 0 (or 0 if already claimed), -1 on
; failure.
CLAIM_EXTENDED_MEMORY:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:OVRGROUP_SELECTOR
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
; 0F8E0 OVR_RELEASE_EXT_MEMORY: far, no arguments.  TLINK's: unlocks and frees the
; XMS block, or puts the int 19h vector back if it still points at the VDISK
; header.  Not reached.
OVR_RELEASE_EXT_MEMORY:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:OVRGROUP_SELECTOR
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
; 0F934 MOVE_EXTENDED_MEMORY: near, register arguments.  TLINK's block move: DI:SI
; bytes (rounded up to even) from linear DX:AX to linear CX:BX.  Uses XMS function
; 0Bh when there is an XMS block (addresses under 1M as segment:offset), else int
; 15h function 87h.  Returns AX = 0, or carry set and AX = -1 on error.  Not
; reached.
MOVE_EXTENDED_MEMORY:
	push	ds
	push	es
	add	si, 1
	adc	di, 0
	and	si, -2
	cld
	mov	ds, word ptr cs:OVRGROUP_SELECTOR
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
	nosmart					; keep the lea (TASM would make it a mov)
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

CALLBACK_TABLE_SEG	dw	0	; 0F9E1 (cs:2CB1): the callback table's selector,
					; set by POOL_INIT through the far pointer below
CODE_ALIAS_SELECTOR	dw	0	; 0F9E3 (cs:2CB3): a writable alias of this code
					; segment, set at start-up.  The code writes its
					; own variables through it, and
					; CODE_ALIAS_SELECTOR:CALLBACK_TABLE_SEG is the far
					; pointer to the table's handle (TLINK's
					; CALLBACK_TABLE_PTR_SEG held CS for that)

; ---------------------------------------------------------------------------
; 0F9E5 CALL_NODE_CALLBACK(node, ...): near.  Takes its own return address off and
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
; 0FA00 REGISTER_FAR_CALLBACK(info): near pascal, info a far pointer.  Returns the
; callback's number in the table, adding it if it is not there: the table starts
; with 16 bytes (POOL_INIT on first use) and grows 16 bytes at a time
; (CHANGE_HEAP_NODE_MODE, resize) up to 256 bytes.  Entry 0 is never used: the
; first one added is 1.  Returns 0 if the table could not be made or is full.
REGISTER_FAR_CALLBACK:
	push	bp
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:OVRGROUP_SELECTOR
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
	call	far ptr CHANGE_HEAP_NODE_MODE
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
	call	far ptr POOL_INIT
	mov	es, word ptr cs:HEAP_PROGRAM_DS
	pop	bx
	mov	byte ptr es:[HEAP_DEFAULT_OWNER_TAG], bl
	xor	bx, bx
	or	ax, ax
	jne	@@return
	mov	word ptr ds:[OVR_CALLBACK_CAPACITY], 10h
	mov	word ptr ds:[OVR_CALLBACK_USED], 4	; skip entry 0
	jmp	@@add

; ---------------------------------------------------------------------------
; 0FACB NODE_MODE_SHIM_SIZED, 0FAE2 NODE_MODE_SHIM: jumped to by the mode stubs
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
	jmp	far ptr CHANGE_HEAP_NODE_MODE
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
	jmp	far ptr CHANGE_HEAP_NODE_MODE

; ---------------------------------------------------------------------------
; 0FAFA..0FB4E: far entries, each CHANGE_HEAP_NODE_MODE with one mode and mask.
; Mode bits are set where they are in mask; the ones in mask but not in mode are
; cleared.  1000h resizes, 8 and 10h fix the block at the low or high end.  Named
; as in BCCX's OVREXMEM.ASM; nothing in TLINKX's link names them.
RESIZE_POOL_BLOCK:			; 0FAFA (handle, size): resize
	mov	dx, 1000h
	mov	ax, dx
	jmp	NODE_MODE_SHIM_SIZED
HEAP_MODE_SET_BIT5:			; 0FB01 (handle)
	mov	dx, 20h
	mov	ax, dx
	jmp	NODE_MODE_SHIM
HEAP_MODE_CLEAR_BIT5:			; 0FB08 (handle)
	xor	dx, dx
	mov	ax, 20h
	jmp	NODE_MODE_SHIM
HEAP_MODE_SET_BIT13:			; 0FB0F (handle)
	mov	dx, 2000h
	mov	ax, dx
	jmp	NODE_MODE_SHIM
FIX_HEAP_NODE_LOW:			; 0FB16 (handle)
	mov	dx, 8
	mov	ax, dx
	jmp	NODE_MODE_SHIM
FIX_HEAP_NODE_HIGH:			; 0FB1D (handle)
	mov	dx, 10h
	mov	ax, dx
	jmp	NODE_MODE_SHIM
UNFIX_HEAP_NODE:			; 0FB24 (handle): clear 8 and 10h
	xor	dx, dx
	mov	ax, 18h
	jmp	NODE_MODE_SHIM
RESIZE_FIXED_LOW:			; 0FB2B (handle, size)
	mov	dx, 808h
	mov	ax, dx
	jmp	NODE_MODE_SHIM_SIZED
RESIZE_FIXED_HIGH:			; 0FB32 (handle, size)
	mov	dx, 810h
	mov	ax, dx
	jmp	NODE_MODE_SHIM_SIZED
HEAP_MODE_SET_BIT13_FIX_LOW:		; 0FB39 (handle)
	mov	dx, 2008h
	mov	ax, dx
	jmp	NODE_MODE_SHIM
HEAP_MODE_SET_BIT6:			; 0FB40 (handle)
	mov	dx, 40h
	mov	ax, dx
	jmp	NODE_MODE_SHIM
HEAP_MODE_SET_BITS5_6:			; 0FB47 (handle)
	mov	dx, 60h
	mov	ax, dx
	jmp	NODE_MODE_SHIM
HEAP_MODE_CLEAR_BIT6:			; 0FB4E (handle)
	xor	dx, dx
	mov	ax, 40h
	jmp	NODE_MODE_SHIM

; 0FB55: an empty far routine, where TLINK has it.
EMPTY_FAR_STUB:
	retf
FREE_HANDLE_BLOCK_JUMP:			; 0FB56
	jmp	far ptr FREE_HANDLE_BLOCK
CODE2	ends
	end
