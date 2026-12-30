; /* target: CODE_2_RG2BREST */
; /* opts: /ml */
;
; Hand-written assembly: the overlay manager's EMS and
; extended-memory support (its data in __OVRGROUP's segment, BCC_SEG_46),
; part of the same library as OVRMGR (OVERLAY.LIB-like; BANKINIT calls the
; set-ups in EMSBANK/EXTBANK), the heap's far callback table, and the mode
; stubs into CHANGE_HEAP_NODE_MODE.
;
; The names and comments are back-ported from the protected-mode rebuilds of this
; module, ../../../xloader/src/ovy/bccx/OVREXMEM.ASM (with bccx/OVRDATA.INC) and
; ../../../xloader/src/ovy/tlinkx/OVREXMEM.ASM.  Where this real-mode code differs
; from them: EMS is reached by int 67h itself (the ports call EMS_CALL); the real
; DETECT_EXTENDED_MEMORY is here (the ports have a stub, so the labels and comments
; in it are written for this file, marked "inferred"); CALL_NODE_CALLBACK reads the
; node's byte at 12h (BCCX: 16h); CALLBACK_TABLE_PTR_SEG holds CS (the ports use a
; writable alias selector); the data offsets are bcc's (BCCX's extended-memory data
; sit 90h bytes higher).  Data offsets are named by EQUs below; the code still
; addresses them as numbers, so there are no fixups for them, as in BCC.EXE.
;
;   EMM_NAME 'EMMXXXX0'
;   DETECT_EMS: detect EMS (device, status, version 3.2+, frame,
;         free pages); returns the free page count
;   ALLOCATE_EMS_PAGES(handle, first, pages): handle 0 allocates; saves and
;         restores the page map; 0 = OK
;   FREE_EMS_HANDLE: free our EMS handle
;   DETECT_EXTENDED_MEMORY: detect extended memory (286+, not OS/2, machine model
;         byte; XMS 2.0+, else int 15h/88h with VDISK checks at 1M and the
;         int 19h vector); sets start and end, returns the bytes free
;   CLAIM_EXTENDED_MEMORY(base, size): claim it (XMS allocate and lock, or a
;         VDISK header plus an int 19h hook)
;   OVR_RELEASE_EXT_MEMORY: release extended memory
;   MOVE_EXTENDED_MEMORY: move DI:SI bytes from DX:AX to CX:BX (linear) by
;         XMS function 0Bh or int 15h/87h; carry set on error
;   EMPTY_FAR_STUB_1/2: empty retf stubs
;   CALLBACK_TABLE_SEG (callback-table segment) and CALLBACK_TABLE_PTR_SEG (CS)
;   CALL_NODE_CALLBACK: calls far table[node->callback_index]
;   REGISTER_FAR_CALLBACK: register a far callback, return its index (up to 64)
;   NODE_MODE_SHIM_SIZED/NODE_MODE_SHIM: into
;         CHANGE_HEAP_NODE_MODE(mode, mask, ptr[, size])
;   mode stubs (RESIZE_POOL_BLOCK: 1000h; FIX_HEAP_NODE_LOW: 8)
		locals

; ---- __OVRGROUP (BCC_SEG_46): names from bccx/OVRDATA.INC, bcc's offsets ----
ifdef TC101
ifdef IDE
OVR_TABLE_DATA		equ	0000h	; TC.EXE
OVR_MEMORY_DATA		equ	0040h
else
OVR_TABLE_DATA		equ	0040h	; the VDISK name and the callback table's words
OVR_MEMORY_DATA		equ	0080h	; the EMS and extended-memory words
endif
else
OVR_TABLE_DATA		equ	0000h
OVR_MEMORY_DATA		equ	0020h
endif
OVR_VDISK_NAME		equ	OVR_TABLE_DATA+00h	; 'VDISK', the name VDISK's boot record and
					; device header carry (name inferred)
OVR_CALLBACK_CAPACITY	equ	OVR_TABLE_DATA+10h	; word: bytes the callback table can hold
OVR_CALLBACK_USED	equ	OVR_TABLE_DATA+12h	; word: bytes in use, 4 per far pointer
OVR_EMS_FRAME_SEG	equ	OVR_MEMORY_DATA+00h	; word: the page frame segment (EMS function 41h)
OVR_EMS_HANDLE		equ	OVR_MEMORY_DATA+02h	; word: our handle, -1 when there is none
OVR_EMS_FIRST_PAGE	equ	OVR_MEMORY_DATA+04h	; word: the first logical page the heap uses
OVR_EMS_PAGE_COUNT	equ	OVR_MEMORY_DATA+06h	; word: free pages (function 42h), then pages in use
OVR_EMS_FLAGS		equ	OVR_MEMORY_DATA+08h	; byte: EMS_xxx below
OVR_EMS_VERSION		equ	OVR_MEMORY_DATA+09h	; byte: the EMM version, BCD (function 46h)
EMS_PRESENT		equ	01h	; an EMM 3.2 or later was found
EMS_CLAIMED		equ	02h	; ALLOCATE_EMS_PAGES has run
EMS_OWN_HANDLE		equ	04h	; the handle is ours to free
OVR_EXT_MEMORY_START	equ	OVR_MEMORY_DATA+0Ah	; dword: first linear address the heap may use
OVR_EXT_MEMORY_END	equ	OVR_MEMORY_DATA+0Eh	; dword: the address past the last one
OVR_EXT_FLAGS		equ	OVR_MEMORY_DATA+12h	; byte: EXT_xxx below
EXT_PRESENT		equ	01h	; DETECT_EXTENDED_MEMORY has run
EXT_CLAIMED		equ	02h	; CLAIM_EXTENDED_MEMORY has run
OVR_XMS_DRIVER		equ	OVR_MEMORY_DATA+13h	; dword: the XMS driver's entry point, 0 if none
OVR_XMS_HANDLE		equ	OVR_MEMORY_DATA+17h	; word: our XMS block, 0 if none
OVR_XMS_BASE		equ	OVR_MEMORY_DATA+19h	; dword: the linear address of the locked block
; The block move's parameters: an XMS extended memory move structure, and for int 15h
; function 87h the start of its GDT, whose descriptors overlap the structure's tail.
XMS_MOVE_LENGTH		equ	OVR_MEMORY_DATA+1Dh	; dword: bytes to move
XMS_MOVE_SRC_HANDLE	equ	OVR_MEMORY_DATA+21h	; word: 0 means a real-mode seg:offset follows
XMS_MOVE_SRC_OFFSET	equ	OVR_MEMORY_DATA+23h	; dword
XMS_MOVE_DST_HANDLE	equ	OVR_MEMORY_DATA+27h	; word
XMS_MOVE_DST_OFFSET	equ	OVR_MEMORY_DATA+29h	; dword
GDT_SOURCE_BASE		equ	OVR_MEMORY_DATA+2Fh	; int 15h/87h: the source descriptor's base, low word
GDT_SOURCE_BASE_HI	equ	OVR_MEMORY_DATA+31h	; and its high byte
GDT_DEST_BASE		equ	OVR_MEMORY_DATA+37h	; the destination descriptor's base, low word
GDT_DEST_BASE_HI	equ	OVR_MEMORY_DATA+39h	; and its high byte

; ---- the fake VDISK header (BCC_SEG_50), names from bccx/OVRDATA.INC ----
VDISK_DEVICE_NAME	equ	0012h	; 'VDISK' in a VDISK device header (name inferred)
VDISK_MEMORY_END	equ	002Ch	; 3 bytes: the end of the memory claimed
VDISK_SAVED_INT19	equ	002Fh	; dword: the int 19h vector before ours
VDISK_FREE_START	equ	003Ah	; 3 bytes: the start of the free memory
VDISK_INT19_HANDLER	equ	003Fh	; our int 19h handler: on to VDISK_SAVED_INT19

; ---- the program's data segment (DGROUP), bcc's offset (bcc/symbols.tsv) ----
ifdef IDE
OWNER_TAG_BY_NAME	equ	1
endif
ifdef TC101
OWNER_TAG_BY_NAME	equ	1
endif
ifdef OWNER_TAG_BY_NAME
DEFAULT_OWNER_TAG	equ	<offset DGROUP:HEAP_DEFAULT_OWNER_TAG>	; byte
else
DEFAULT_OWNER_TAG	equ	06C0h	; the same byte, written as a number as in BCC.EXE
endif

; ---- a VDISK boot record, read from linear 1M onto the stack (inferred names) ----
VDISK_BOOT_BUFFER	equ	-20h	; [bp-20h]: its first 20h bytes
VDISK_BOOT_OEM_NAME	equ	-1Dh	; +3: 'VDISK' when VDISK is loaded
VDISK_BOOT_SECTOR_SIZE	equ	-15h	; +0Bh: bytes per sector
VDISK_BOOT_SECTORS	equ	-0Dh	; +13h: total sectors
DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
ifdef OWNER_TAG_BY_NAME
		extrn	HEAP_DEFAULT_OWNER_TAG:byte
endif
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends
		extrn	CHANGE_HEAP_NODE_MODE:far
		extrn	POOL_INIT:far
		extrn	FREE_HANDLE_BLOCK:far
BOOT_HANDLER_HERE =	0
ifdef TC101
ifndef IDE
BOOT_HANDLER_HERE =	1
endif
endif
if BOOT_HANDLER_HERE
_VDISK_		segment para public 'OVRINFO'
BCC_SEG_50	label	byte
_VDISK_		ends
else
		extrn	BCC_SEG_50:far
endif
		.186
ifdef IDE
; this file's own part of __OVRGROUP; the EQUs above have its offsets there
_OVRDATA_	segment para public 'OVRINFO'
		db	'VDISK'			; OVR_VDISK_NAME
		db	11 dup (0)
		dw	0, 0			; OVR_CALLBACK_CAPACITY, OVR_CALLBACK_USED
_OVRDATA_	ends
endif
CODE2		segment byte public 'CODE'
		assume	cs:CODE2
		extrn	__OVRGROUP:word
		extrn	HEAP_PROGRAM_DS:word
ifdef TC101
		public	CALLBACK_TABLE_PTR_SEG
endif
		public	DETECT_EMS
		public	ALLOCATE_EMS_PAGES
		public	FREE_EMS_HANDLE
		public	DETECT_EXTENDED_MEMORY
		public	CLAIM_EXTENDED_MEMORY
		public	OVR_RELEASE_EXT_MEMORY
		public	MOVE_EXTENDED_MEMORY
		public	CALL_NODE_CALLBACK
		public	REGISTER_FAR_CALLBACK
		public	RESIZE_POOL_BLOCK
		public	FIX_HEAP_NODE_LOW
		public	CALLBACK_TABLE_SEG
ifdef TC101
		public	HEAP_MODE_SET_BIT5
		public	HEAP_MODE_SET_BIT13
endif
EMM_NAME	db	'EMMXXXX0',0		; the EMM driver's device name

; ---------------------------------------------------------------------------
; DETECT_EMS: far, no arguments.  Looks for an EMM: the EMMXXXX0 device must
; open, be a character device that is ready for output, int 67h must be hooked,
; the EMM must report status 0 and version 3.2 or later.  Saves the page frame
; segment, then asks for the free pages.  Once EMS has been found it only asks
; for the free pages again; once it has been claimed it returns the claimed count.
; Returns the page count in AX, or 0 if there is no usable EMS.  (The 102h bytes
; of locals are not used.)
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
		push	ds		; open the EMM device
		push	cs
		pop	ds
		mov	dx, offset EMM_NAME
		mov	ax, 3D00h
		int	21h
		pop	ds
		mov	bx, ax
		jb	@@no_ems_0
		mov	ax, 4400h		; IOCTL: device information
		int	21h
		jb	@@close
		test	dx, 80h		; a device, not a file
		je	@@close
		mov	ax, 4407h		; IOCTL: output status
		int	21h
		jb	@@close
		push	ax
		mov	ah, 3Eh
		int	21h
		pop	ax
		cmp	al, 0FFh		; ready
		je	@@device_ok
@@close:
		mov	ah, 3Eh
		int	21h
@@no_ems_0:
		jmp	@@no_ems
@@device_ok:
		mov	ax, 3567h		; int 67h must be set
		int	21h
		mov	ax, es
		or	ax, bx
		je	@@no_ems_0
		mov	ah, 40h		; EMS: get status
		int	67h
		or	ah, ah
		jne	@@no_ems_0
		mov	byte ptr ds:[OVR_EMS_FLAGS], EMS_PRESENT
		mov	ah, 46h		; EMS: get version
		int	67h
		or	ah, ah
		jne	@@no_ems_0
		cmp	al, 32h		; 3.2 or later
		jb	@@no_ems_0
		mov	byte ptr ds:[OVR_EMS_VERSION], al
		mov	ah, 41h		; EMS: get page frame segment
		int	67h
		or	ah, ah
		jne	@@no_ems_0
		mov	word ptr ds:[OVR_EMS_FRAME_SEG], bx
@@free_pages:
		mov	ah, 42h		; EMS: get page counts
		int	67h
		or	ah, ah
		jne	@@no_ems
		mov	word ptr ds:[OVR_EMS_PAGE_COUNT], bx		; unallocated pages
		mov	word ptr ds:[OVR_EMS_HANDLE], 0FFFFh
		mov	ax, bx
		jmp	short @@done
@@no_ems:
		xor	ax, ax
ifndef TC101
		mov	byte ptr ds:[OVR_EMS_FLAGS], 0
endif
@@done:
		pop	di
		pop	si
		pop	ds
		mov	sp, bp
		pop	bp
		retf

; ---------------------------------------------------------------------------
; ALLOCATE_EMS_PAGES(handle, first, pages): far pascal.  Claims EMS for the
; heap, once: pages from logical page first of handle, or of a new handle of that
; many pages when handle is 0.  Saves the page map (function 47h) and restores it
; (48h).  Returns 0 if done (or already claimed), the EMM's error code (in AH and
; AL), or -1 if there is no EMS or the calls failed.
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
		mov	ah, 43h		; EMS: allocate BX pages
		int	67h
		or	ah, ah
		jne	@@fail
ifndef TC101
		or	byte ptr ds:[OVR_EMS_FLAGS], EMS_OWN_HANDLE
endif
@@have_handle:
		mov	word ptr ds:[OVR_EMS_HANDLE], dx
		mov	ah, 47h		; EMS: save page map
		int	67h
		or	ah, ah
		jne	@@fail
		mov	dx, word ptr ds:[OVR_EMS_HANDLE]
		mov	ah, 48h		; EMS: restore page map
		int	67h
		mov	al, ah
		jmp	short @@done
@@fail:
		mov	ax, 0FFFFh
@@done:
		pop	ds
		pop	bp
		retf	6

; ---------------------------------------------------------------------------
; FREE_EMS_HANDLE: far, no arguments.  Frees the EMS handle if
; ALLOCATE_EMS_PAGES allocated it, and forgets EMS.
FREE_EMS_HANDLE:
		push	bp
		mov	bp, sp
		push	ds
		mov	ds, word ptr cs:__OVRGROUP
ifdef TC101				; 1.01 frees any handle, also one passed in
		cmp	byte ptr ds:[OVR_EMS_FLAGS], 0
else
		test	byte ptr ds:[OVR_EMS_FLAGS], EMS_OWN_HANDLE
endif
		je	@@done
		mov	dx, word ptr ds:[OVR_EMS_HANDLE]
ifdef IDE
ifndef TC101
		cmp	dx, -1
		je	@@done
else
		or	dx, dx
		js	@@done
endif
else
		or	dx, dx
		js	@@done
endif
		mov	ah, 45h		; EMS: deallocate pages
		int	67h
		mov	word ptr ds:[OVR_EMS_HANDLE], 0FFFFh
		mov	byte ptr ds:[OVR_EMS_FLAGS], 0
@@done:
		pop	ds
		pop	bp
		retf

; ---------------------------------------------------------------------------
; DETECT_EXTENDED_MEMORY: far, no arguments.  Finds the extended memory the
; heap may use and returns its size in bytes in DX:AX (0 if none), setting
; OVR_EXT_MEMORY_START and OVR_EXT_MEMORY_END.  Needs a 286 or later, a DOS
; below 10 (not the OS/2 box) and an AT-class machine model byte.  With an XMS
; 2.0+ driver it allocates and locks the largest free block to learn where it
; lies, then unlocks and frees it again.  Else it takes the int 15h/88h size
; above 1M (from 110000h, past the HMA, if there is an older XMS driver) and
; moves the start up past any VDISK: one whose boot record is at 1M, and one
; whose device header the int 19h vector points at.  Once claimed it only
; returns the claimed size.  The ports have only a stub here: the local labels
; and comments of this routine are inferred from the code.
DETECT_EXTENDED_MEMORY:
		push	bp
		mov	bp, sp
		sub	sp, 22h		; [bp-22h] DOS version, [bp-20h] boot record
		push	ds
		mov	ds, word ptr cs:__OVRGROUP
		push	si
		push	di
		test	byte ptr ds:[OVR_EXT_FLAGS], EXT_PRESENT
		je	@@first_time
		test	byte ptr ds:[OVR_EXT_FLAGS], EXT_CLAIMED
		je	@@detect
		jmp	@@result
@@first_time:
		mov	byte ptr ds:[OVR_EXT_FLAGS], EXT_PRESENT
@@detect:
		mov	word ptr ds:[OVR_EXT_MEMORY_START], 0		; start = end = 1M
		mov	word ptr ds:[OVR_EXT_MEMORY_START+2], 10h
		mov	word ptr ds:[OVR_EXT_MEMORY_END], 0
		mov	word ptr ds:[OVR_EXT_MEMORY_END+2], 10h
		push	sp		; an 8086 pushes SP after decrementing it,
		pop	ax		; a 286 or later the value before
		cmp	ax, sp
		jne	@@none_0
		mov	ah, 30h		; DOS version
		int	21h
		cmp	al, 0Ah		; 10 or more is OS/2
		jb	@@dos_ok
@@none_0:
		jmp	@@none
@@dos_ok:
		xchg	al, ah		; AH major, AL minor
		mov	word ptr [bp-22h], ax
		mov	ax, 0F000h		; the BIOS machine model byte at F000:FFFE
		mov	es, ax
		mov	al, byte ptr es:[0FFFEh]
		cmp	al, 0FCh		; FDh..FFh: PCjr, XT, PC
		ja	@@none_0
		cmp	al, 0FBh		; a later XT
		je	@@none_0
		cmp	al, 0F9h		; the Convertible
		je	@@none_0
		cmp	word ptr [bp-22h], 31h		; true for any DOS: the major
		jae	@@try_xms		; version is in the high byte
@@int15_0:
		jmp	@@int15
@@try_xms:
		mov	ax, 4300h		; XMS: driver installed?
		int	2Fh
		cmp	al, 80h
		jne	@@int15_0
		mov	ax, 4310h		; XMS: driver entry point in ES:BX
		int	2Fh
		mov	word ptr ds:[OVR_XMS_DRIVER], bx
		mov	word ptr ds:[OVR_XMS_DRIVER+2], es
		xor	ax, ax		; XMS: version, 2.0 or later
		call	dword ptr ds:[OVR_XMS_DRIVER]
		cmp	ah, 2
		jb	@@int15
		mov	ah, 8		; XMS: largest free block, KB
		call	dword ptr ds:[OVR_XMS_DRIVER]
		or	ax, ax
		je	@@result_0
		mov	si, ax
		xchg	dx, ax
		mov	ah, 9		; XMS: allocate DX KB
		call	dword ptr ds:[OVR_XMS_DRIVER]
		or	ax, ax
		je	@@result_0
		mov	word ptr ds:[OVR_XMS_HANDLE], dx
		mov	ah, 0Ch		; XMS: lock, DX:BX = address
		call	dword ptr ds:[OVR_XMS_DRIVER]
		or	ax, ax
		je	@@free_block
		mov	word ptr ds:[OVR_EXT_MEMORY_START], bx
		mov	word ptr ds:[OVR_EXT_MEMORY_START+2], dx
		mov	ax, 400h		; end = start + SI KB
		mul	si
		add	ax, word ptr ds:[OVR_EXT_MEMORY_START]
		adc	dx, word ptr ds:[OVR_EXT_MEMORY_START+2]
		mov	word ptr ds:[OVR_EXT_MEMORY_END], ax
		mov	word ptr ds:[OVR_EXT_MEMORY_END+2], dx
@@free_block:
		mov	ah, 0Dh		; XMS: unlock
		mov	dx, word ptr ds:[OVR_XMS_HANDLE]
		call	dword ptr ds:[OVR_XMS_DRIVER]
		mov	ah, 0Ah		; XMS: free
		mov	dx, word ptr ds:[OVR_XMS_HANDLE]
		call	dword ptr ds:[OVR_XMS_DRIVER]
		mov	word ptr ds:[OVR_XMS_HANDLE], 0
@@result_0:
		jmp	@@result
@@int15:
		mov	ah, 88h		; int 15h: KB above 1M
		int	15h
		or	ax, ax
		jne	@@have_int15
@@none_1:
		jmp	@@none
@@have_int15:
		mov	dx, 400h		; end = 1M + AX KB
		mul	dx
		add	dl, 10h
		mov	word ptr ds:[OVR_EXT_MEMORY_END], ax
		mov	word ptr ds:[OVR_EXT_MEMORY_END+2], dx
		mov	cx, word ptr ds:[OVR_XMS_DRIVER]
		or	cx, word ptr ds:[OVR_XMS_DRIVER+2]
		jcxz	@@read_boot_record
		mov	byte ptr ds:[OVR_EXT_MEMORY_START+2], 11h		; an XMS driver: start
		mov	word ptr ds:[OVR_EXT_MEMORY_START], 0		; past the HMA, 110000h
@@read_boot_record:
		mov	ax, ss		; CX:BX = linear ss:bp-20h
		mov	dx, 10h
		mul	dx
		nosmart
		lea	bx, [bp+VDISK_BOOT_BUFFER]
		smart
		xor	cx, cx
		add	bx, ax
		adc	cx, dx
		mov	ax, 0		; DX:AX = 100000h
		mov	dx, 10h
		mov	si, 20h		; DI:SI = 20h bytes
		xor	di, di
		call	MOVE_EXTENDED_MEMORY
		jb	@@none_1
		nosmart
		lea	di, [bp+VDISK_BOOT_OEM_NAME]		; a VDISK boot record at 1M?
		smart
		push	ss
		pop	es
		nosmart
		lea	si, ds:[OVR_VDISK_NAME]
		smart
		mov	cx, 5
		cld
		repe cmpsb
		jne	@@check_int19
		mov	ax, word ptr [bp+VDISK_BOOT_SECTOR_SIZE]		; start = 1M + its size
		mul	word ptr [bp+VDISK_BOOT_SECTORS]
		add	dl, 10h
		mov	word ptr ds:[OVR_EXT_MEMORY_START], ax
		mov	byte ptr ds:[OVR_EXT_MEMORY_START+2], dl
@@check_int19:
		xor	ax, ax		; a VDISK device header where int 19h points?
		mov	es, ax
		mov	es, word ptr es:[19h*4+2]
		mov	di, VDISK_DEVICE_NAME
		nosmart
		lea	si, ds:[OVR_VDISK_NAME]
		smart
		mov	cx, 5
		cld
		repe cmpsb
		jne	@@result
		mov	ax, word ptr es:[VDISK_MEMORY_END]		; its end, 3 bytes
		mov	dl, byte ptr es:[VDISK_MEMORY_END+2]
		cmp	dl, byte ptr ds:[OVR_EXT_MEMORY_START+2]		; above our start?
		jb	@@result
		ja	@@raise_start
		cmp	ax, word ptr ds:[OVR_EXT_MEMORY_START]
		jbe	@@result
@@raise_start:
		mov	word ptr ds:[OVR_EXT_MEMORY_START], ax
		mov	byte ptr ds:[OVR_EXT_MEMORY_START+2], dl
@@result:
		mov	ax, word ptr ds:[OVR_EXT_MEMORY_END]		; end - start
		mov	dx, word ptr ds:[OVR_EXT_MEMORY_END+2]
		sub	ax, word ptr ds:[OVR_EXT_MEMORY_START]
		sbb	dx, word ptr ds:[OVR_EXT_MEMORY_START+2]
		jmp	short @@done
@@none:
		xor	ax, ax
		cwd
@@done:
		pop	di
		pop	si
		pop	ds
		mov	sp, bp
		pop	bp
		retf

; ---------------------------------------------------------------------------
; CLAIM_EXTENDED_MEMORY(base, size): far pascal, longs.  With an XMS driver
; it allocates size bytes (rounded up to KB) and locks them; else it claims memory
; from base the VDISK way: hooks the int 19h vector to the fake VDISK header
; (BCC_SEG_50) and writes the claimed range into it, so later programs that look
; for VDISK leave it alone.  Sets OVR_EXT_MEMORY_START and END.  Returns 0 (also
; if already claimed), or -1 on failure or before DETECT_EXTENDED_MEMORY.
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
		mov	ax, si		; KB, rounded up
		mov	dx, di
		add	ax, 3FFh
		adc	dx, 0
		mov	bx, 400h
		div	bx
		xchg	dx, ax
		mov	ah, 9		; XMS: allocate DX KB
		call	dword ptr ds:[OVR_XMS_DRIVER]
		or	ax, ax
		je	@@fail_0
		mov	word ptr ds:[OVR_XMS_HANDLE], dx
		mov	ah, 0Ch		; XMS: lock, DX:BX = address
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
		xor	bx, bx		; ES = segment 0, the vectors
		mov	es, bx
		push	ds
		mov	bx,seg BCC_SEG_50
		mov	ds, bx
		mov	bx, word ptr es:[19h*4]		; save int 19h
		mov	word ptr ds:[VDISK_SAVED_INT19], bx
		mov	bx, word ptr es:[19h*4+2]
		mov	word ptr ds:[VDISK_SAVED_INT19+2], bx
		mov	word ptr es:[19h*4], VDISK_INT19_HANDLER		; point it at the
		mov	word ptr es:[19h*4+2],seg BCC_SEG_50		; VDISK header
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
; OVR_RELEASE_EXT_MEMORY: far, no arguments.  Unlocks and frees the XMS
; block, or puts the int 19h vector back if it still points at the VDISK header.
OVR_RELEASE_EXT_MEMORY:
		push	bp
		mov	bp, sp
		push	ds
		mov	ds, word ptr cs:__OVRGROUP
		cmp	byte ptr ds:[OVR_EXT_FLAGS], 0
		je	@@done
		cmp	word ptr ds:[OVR_XMS_HANDLE], 0
		je	@@vdisk
		mov	ah, 0Dh		; XMS: unlock
		mov	dx, word ptr ds:[OVR_XMS_HANDLE]
		call	dword ptr ds:[OVR_XMS_DRIVER]
		mov	ah, 0Ah		; XMS: free
		mov	dx, word ptr ds:[OVR_XMS_HANDLE]
		call	dword ptr ds:[OVR_XMS_DRIVER]
		jmp	short @@done
@@vdisk:
		xor	ax, ax
		mov	es, ax
		mov	ax, word ptr es:[19h*4+2]
		cmp	ax,seg BCC_SEG_50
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
; MOVE_EXTENDED_MEMORY: near, register arguments.  Block move: DI:SI bytes
; (rounded up to even) from linear DX:AX to linear CX:BX.  Uses XMS function 0Bh
; when there is an XMS block (addresses under 1M as segment:offset), else int 15h
; function 87h.  Returns AX = 0, or carry set and AX = -1 on error.
MOVE_EXTENDED_MEMORY:
		push	ds
		push	es
		add	si, 1
		adc	di, 0
		and	si, 0FFFEh
		cld
		mov	ds, word ptr cs:__OVRGROUP
		cmp	word ptr ds:[OVR_XMS_HANDLE], 0
		je	@@int15
		mov	word ptr ds:[XMS_MOVE_LENGTH], si
		mov	word ptr ds:[XMS_MOVE_LENGTH+2], di
		cmp	dl, 10h		; source at 1M or above:
		jb	@@source_low
		mov	si, word ptr ds:[OVR_XMS_HANDLE]		; an offset in our block
		mov	word ptr ds:[XMS_MOVE_SRC_HANDLE], si
		sub	ax, word ptr ds:[OVR_XMS_BASE]
		sbb	dx, word ptr ds:[OVR_XMS_BASE+2]
		jmp	@@source_set
@@source_low:
		mov	word ptr ds:[XMS_MOVE_SRC_HANDLE], 0		; segment:offset,
		ror	dx, 4		; bits 16..19 become the segment's top
@@source_set:
		mov	word ptr ds:[XMS_MOVE_SRC_OFFSET], ax
		mov	word ptr ds:[XMS_MOVE_SRC_OFFSET+2], dx
		cmp	cl, 10h		; the same for the destination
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
		mov	ah, 0Bh		; XMS: move
		nosmart
		lea	si, ds:[XMS_MOVE_LENGTH]
		smart
		call	dword ptr ds:[OVR_XMS_DRIVER]
		or	ax, ax
		jne	@@ok
		stc
		jmp	short @@error
@@int15:
		shr	di, 1		; words
		rcr	si, 1
		mov	word ptr ds:[GDT_SOURCE_BASE], ax
		mov	byte ptr ds:[GDT_SOURCE_BASE_HI], dl
		mov	word ptr ds:[GDT_DEST_BASE], bx
		mov	byte ptr ds:[GDT_DEST_BASE_HI], cl
		mov	cx, si
		nosmart
		lea	si, ds:[XMS_MOVE_LENGTH]		; ES:SI = the GDT
		smart
		push	ds
		pop	es
		mov	ah, 87h		; int 15h: move extended memory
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

; Two empty far routines (names from the ports).
EMPTY_FAR_STUB_1:
		retf		; empty far stub
EMPTY_FAR_STUB_2:
		retf		; empty far stub
CALLBACK_TABLE_SEG	dw	0		; segment of the callback table (REGISTER_FAR_CALLBACK),
					; set by POOL_INIT through the far pointer below
CALLBACK_TABLE_PTR_SEG	dw	0		; CS, stored at start-up, so
					; CALLBACK_TABLE_SEG can be passed as a far pointer

; ---------------------------------------------------------------------------
; CALL_NODE_CALLBACK(node, ...): near.  Takes its own return address off and
; puts it in place of the node argument, the word 8 bytes up, then calls far the
; callback that the node's byte at 12h numbers, leaving the other arguments for
; it.  The callback's own return then goes back to our caller.
CALL_NODE_CALLBACK:
		pop	ax
		mov	bx, sp
		xchg	word ptr ss:[bx+8], ax		; AX = node
		mov	bx, ax
		mov	bl, byte ptr [bx+12h]		; the node's callback number
		xor	bh, bh
		shl	bx, 1
		shl	bx, 1
		mov	es, word ptr cs:CALLBACK_TABLE_SEG
		call	dword ptr es:[bx]
		ret

; ---------------------------------------------------------------------------
; REGISTER_FAR_CALLBACK(info): near pascal, info a far pointer.  Returns the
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
		xor	bx, bx		; full
		jmp	@@return
@@grow:
		mov	ax, 1000h		; mode and mask: resize
		push	ax
		push	ax
		push	word ptr cs:CALLBACK_TABLE_PTR_SEG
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
		mov	es, word ptr cs:HEAP_PROGRAM_DS		; with no default owner tag
		mov	al, byte ptr es:[DEFAULT_OWNER_TAG]
		push	ax
		mov	byte ptr es:[DEFAULT_OWNER_TAG], 0
		push	word ptr cs:CALLBACK_TABLE_PTR_SEG
		mov	ax, offset CALLBACK_TABLE_SEG
		push	ax
		mov	ax, 10h
		push	ax
		call	far ptr POOL_INIT
		mov	es, word ptr cs:HEAP_PROGRAM_DS
		pop	bx
		mov	byte ptr es:[DEFAULT_OWNER_TAG], bl
		xor	bx, bx
		or	ax, ax
		jne	@@return
		mov	word ptr ds:[OVR_CALLBACK_CAPACITY], 10h
		mov	word ptr ds:[OVR_CALLBACK_USED], 4		; skip entry 0
		jmp	@@add

; ---------------------------------------------------------------------------
; NODE_MODE_SHIM_SIZED, NODE_MODE_SHIM: jumped to by the mode stubs
; below with DX = mode and AX = mask.  The stub was called far with (handle, size)
; or (handle) on the stack, pascal; the shim rebuilds the frame as
; CHANGE_HEAP_NODE_MODE(mode, mask, handle, size), size 0 for the short form, and
; jumps there, so it returns straight to the stub's caller.
NODE_MODE_SHIM_SIZED:
		mov	bx, sp
		xchg	word ptr ss:[bx+8], dx		; mode for the handle's segment
		xchg	word ptr ss:[bx+6], ax		; mask for its offset
		pop	bx		; the return address
		pop	es
		pop	cx		; size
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
		xor	cx, cx		; size 0
		push	cx
		push	es
		push	bx
		jmp	far ptr CHANGE_HEAP_NODE_MODE

; ---------------------------------------------------------------------------
; The mode stubs: far entries, each CHANGE_HEAP_NODE_MODE with one mode and mask.
; Mode bits are set where they are in mask; the ones in mask but not in mode are
; cleared.  1000h resizes, 8 and 10h fix the block at the low or high end.  Only
; RESIZE_POOL_BLOCK and FIX_HEAP_NODE_LOW are public here; the other names are
; BCCX's (bccx/OVREXMEM.ASM) and are local labels.
RESIZE_POOL_BLOCK:			; (handle, size): resize
		mov	dx, 1000h
		mov	ax, dx
		jmp	NODE_MODE_SHIM_SIZED
HEAP_MODE_SET_BIT5:			; (handle)
		mov	dx, 20h
		mov	ax, dx
		jmp	NODE_MODE_SHIM
HEAP_MODE_CLEAR_BIT5:			; (handle)
		xor	dx, dx
		mov	ax, 20h
		jmp	NODE_MODE_SHIM
HEAP_MODE_SET_BIT13:			; (handle)
		mov	dx, 2000h
		mov	ax, dx
		jmp	NODE_MODE_SHIM
FIX_HEAP_NODE_LOW:			; (handle)
		mov	dx, 8
		mov	ax, dx
		jmp	NODE_MODE_SHIM
FIX_HEAP_NODE_HIGH:			; (handle)
		mov	dx, 10h
		mov	ax, dx
		jmp	NODE_MODE_SHIM
UNFIX_HEAP_NODE:			; (handle): clear 8 and 10h
		xor	dx, dx
		mov	ax, 18h
		jmp	NODE_MODE_SHIM
RESIZE_FIXED_LOW:			; (handle, size)
		mov	dx, 808h
		mov	ax, dx
		jmp	NODE_MODE_SHIM_SIZED
RESIZE_FIXED_HIGH:			; (handle, size)
		mov	dx, 810h
		mov	ax, dx
		jmp	NODE_MODE_SHIM_SIZED
HEAP_MODE_SET_BIT13_FIX_LOW:		; (handle)
		mov	dx, 2008h
		mov	ax, dx
		jmp	NODE_MODE_SHIM
HEAP_MODE_SET_BIT6:			; (handle)
		mov	dx, 40h
		mov	ax, dx
		jmp	NODE_MODE_SHIM
HEAP_MODE_SET_BITS5_6:			; (handle)
		mov	dx, 60h
		mov	ax, dx
		jmp	NODE_MODE_SHIM
HEAP_MODE_CLEAR_BIT6:			; (handle)
		xor	dx, dx
		mov	ax, 40h
		jmp	NODE_MODE_SHIM
FREE_HANDLE_BLOCK_JUMP:
		jmp	far ptr FREE_HANDLE_BLOCK

CODE2		ends
		end
