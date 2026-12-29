; /* target: H_OVREXMEM */
; /* opts: /ml */
;
; CODE2:2A79..30CA, hand-written assembly: the overlay manager's EMS and
; extended-memory support (its data in __OVRGROUP's segment, BCC_SEG_46),
; part of the same library as OVRMGR (OVERLAY.LIB-like; BANKINIT calls the
; set-ups in EMSBANK/EXTBANK), the heap's far callback table, and the mode
; stubs into CHANGE_HEAP_NODE_MODE.  The addresses are offsets in TLINK.EXE's
; heap code segment CODE2 (0D02h in TLINK.MAP; image address = offset + 0D020h).
;
; This is bcc's OVREXMEM (../../../bcc/src/overlay/OVREXMEM.ASM), instruction for
; instruction, and its names and comments are back-ported from there (bcc took them
; from the protected-mode rebuilds, ../../../xloader/src/ovy/bccx/OVREXMEM.ASM and
; ../../../xloader/src/ovy/tlinkx/OVREXMEM.ASM; TLINKX's is this file rebuilt).
; Where TLINK's differs from bcc's:
;   - the two code words the heap loads its data segments from, __OVRGROUP and
;     HEAP_PROGRAM_DS, are defined here (bcc has them in OVRMGR);
;   - FREE_EMS_HANDLE tests the handle with "cmp dx, -1 / je" (bcc: "or dx, dx / js"),
;     one byte longer;
;   - bcc's two empty far stubs after MOVE_EXTENDED_MEMORY are one empty far stub at
;     the end, just before FREE_HANDLE_BLOCK_JUMP;
;   - HEAP_DEFAULT_OWNER_TAG is at DS:0382h (bcc: 06C0h);
;   - HEAP_MODE_SET_BIT13, HEAP_MODE_SET_BITS56 and CALLBACK_TABLE_PTR_SEG are public.
; Data offsets are named by EQUs below; the code still addresses them as numbers, so
; there are no fixups for them, as in TLINK.EXE.
;
;   2A79  __OVRGROUP, HEAP_PROGRAM_DS: the two data segment words
;   2A7D  EMM_NAME 'EMMXXXX0'
;   2A86  DETECT_EMS: detect EMS (device, status, version 3.2+, frame,
;         free pages); returns the free page count
;   2B38  ALLOCATE_EMS_PAGES(handle, first, pages): handle 0 allocates; saves and
;         restores the page map; 0 = OK
;   2B9D  FREE_EMS_HANDLE: free our EMS handle
;   2BC8  DETECT_EXTENDED_MEMORY: detect extended memory (286+, not OS/2, machine model
;         byte; XMS 2.0+, else int 15h/88h with VDISK checks at 1M and the
;         int 19h vector); sets start and end, returns the bytes free
;   2D78  CLAIM_EXTENDED_MEMORY(base, size): claim it (XMS allocate and lock, or a
;         VDISK header plus an int 19h hook)
;   2E50  OVR_RELEASE_EXT_MEMORY: release extended memory
;   2EA4  MOVE_EXTENDED_MEMORY: move DI:SI bytes from DX:AX to CX:BX (linear) by
;         XMS function 0Bh or int 15h/87h; carry set on error
;   2F51  CALLBACK_TABLE_SEG (callback-table segment) and CALLBACK_TABLE_PTR_SEG (CS)
;   2F55  CALL_NODE_CALLBACK: calls far table[node->callback_index]
;   2F70  REGISTER_FAR_CALLBACK: register a far callback, return its index (up to 64)
;   303B/3052  NODE_MODE_SHIM_SIZED/NODE_MODE_SHIM: into
;         CHANGE_HEAP_NODE_MODE(mode, mask, ptr[, size])
;   306A..30C4  mode stubs (306A RESIZE_POOL_BLOCK: 1000h; 3086 FIX_HEAP_NODE_LOW: 8)
;   30C5  EMPTY_FAR_STUB, 30C6 FREE_HANDLE_BLOCK_JUMP
		locals

; ---- __OVRGROUP (BCC_SEG_46, OVRDATA.ASM's FAR46): bcc's names and offsets, which are TLINK's ----
OVR_VDISK_NAME		equ	0000h	; 'VDISK', the name VDISK's boot record and
					; device header carry (name inferred)
OVR_CALLBACK_CAPACITY	equ	0010h	; word: bytes the callback table can hold
OVR_CALLBACK_USED	equ	0012h	; word: bytes in use, 4 per far pointer
OVR_EMS_FRAME_SEG	equ	0020h	; word: the page frame segment (EMS function 41h)
OVR_EMS_HANDLE		equ	0022h	; word: our handle, -1 when there is none
OVR_EMS_FIRST_PAGE	equ	0024h	; word: the first logical page the heap uses
OVR_EMS_PAGE_COUNT	equ	0026h	; word: free pages (function 42h), then pages in use
OVR_EMS_FLAGS		equ	0028h	; byte: EMS_xxx below
OVR_EMS_VERSION		equ	0029h	; byte: the EMM version, BCD (function 46h)
EMS_PRESENT		equ	01h	; an EMM 3.2 or later was found
EMS_CLAIMED		equ	02h	; ALLOCATE_EMS_PAGES has run
EMS_OWN_HANDLE		equ	04h	; the handle is ours to free
OVR_EXT_MEMORY_START	equ	002Ah	; dword: first linear address the heap may use
OVR_EXT_MEMORY_END	equ	002Eh	; dword: the address past the last one
OVR_EXT_FLAGS		equ	0032h	; byte: EXT_xxx below
EXT_PRESENT		equ	01h	; DETECT_EXTENDED_MEMORY has run
EXT_CLAIMED		equ	02h	; CLAIM_EXTENDED_MEMORY has run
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

; ---- the fake VDISK header (BCC_SEG_50, OVRDATA.ASM's FAR50), bcc's names ----
VDISK_DEVICE_NAME	equ	0012h	; 'VDISK' in a VDISK device header (name inferred)
VDISK_MEMORY_END	equ	002Ch	; 3 bytes: the end of the memory claimed
VDISK_SAVED_INT19	equ	002Fh	; dword: the int 19h vector before ours
VDISK_FREE_START	equ	003Ah	; 3 bytes: the start of the free memory
VDISK_INT19_HANDLER	equ	003Fh	; our int 19h handler: on to VDISK_SAVED_INT19

; ---- the program's data segment (DGROUP), TLINK's offset (HEAPDATA.ASM, TLINK.MAP) ----
HEAP_DEFAULT_OWNER_TAG	equ	0382h	; byte, written as a number as in TLINK.EXE

; ---- a VDISK boot record, read from linear 1M onto the stack (inferred names) ----
VDISK_BOOT_BUFFER	equ	-20h	; [bp-20h]: its first 20h bytes
VDISK_BOOT_OEM_NAME	equ	-1Dh	; +3: 'VDISK' when VDISK is loaded
VDISK_BOOT_SECTOR_SIZE	equ	-15h	; +0Bh: bytes per sector
VDISK_BOOT_SECTORS	equ	-0Dh	; +13h: total sectors
DGROUP		group	_DATA,_BSS
_DATA		segment word public 'DATA'
_DATA		ends
_BSS		segment word public 'BSS'
_BSS		ends
		extrn	CHANGE_HEAP_NODE_MODE:far
		extrn	POOL_INIT:far
		extrn	FREE_HANDLE_BLOCK:far
		extrn	BCC_SEG_50:far
		extrn	BCC_SEG_46:far
		.186
CODE2		segment byte public 'CODE'
		assume	cs:CODE2
		public	__OVRGROUP
		public	HEAP_PROGRAM_DS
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
		public	HEAP_MODE_SET_BIT13
		public	HEAP_MODE_SET_BITS56
		public	CALLBACK_TABLE_SEG
		public	CALLBACK_TABLE_PTR_SEG
__OVRGROUP	dw	seg BCC_SEG_46		; 2A79: the overlay manager's data segment
HEAP_PROGRAM_DS	dw	DGROUP		; 2A7B: the program's DS (DGROUP), loaded through CS
EMM_NAME	db	'EMMXXXX0',0		; 2A7D: the EMM driver's device name

; ---------------------------------------------------------------------------
; 2A86 DETECT_EMS: far, no arguments.  Looks for an EMM: the EMMXXXX0 device must
; open, be a character device that is ready for output, int 67h must be hooked,
; the EMM must report status 0 and version 3.2 or later.  Saves the page frame
; segment, then asks for the free pages.  Once EMS has been found it only asks
; for the free pages again; once it has been claimed it returns the claimed count.
; Returns the page count in AX, or 0 if there is no usable EMS.  (The 102h bytes
; of locals are not used.)
DETECT_EMS:
		push	bp		; 2A86
		mov	bp, sp		; 2A87
		sub	sp, 102h		; 2A89
		push	ds		; 2A8D
		mov	ds, word ptr cs:__OVRGROUP		; 2A8E
		push	si		; 2A93
		push	di		; 2A94
		test	byte ptr ds:[OVR_EMS_FLAGS], EMS_PRESENT		; 2A95
		je	@@detect		; 2A9A
		test	byte ptr ds:[OVR_EMS_FLAGS], EMS_CLAIMED		; 2A9C
		jne	@@claimed		; 2AA1
		jmp	@@free_pages		; 2AA3
@@claimed:
		mov	ax, word ptr ds:[OVR_EMS_PAGE_COUNT]		; 2AA6
		jmp	@@done		; 2AA9
@@detect:
		push	ds		; 2AAC: open the EMM device
		push	cs		; 2AAD
		pop	ds		; 2AAE
		mov	dx, offset EMM_NAME		; 2AAF
		mov	ax, 3D00h		; 2AB2
		int	21h		; 2AB5
		pop	ds		; 2AB7
		mov	bx, ax		; 2AB8
		jb	@@no_ems_0		; 2ABA
		mov	ax, 4400h		; 2ABC: IOCTL: device information
		int	21h		; 2ABF
		jb	@@close		; 2AC1
		test	dx, 80h		; 2AC3: a device, not a file
		je	@@close		; 2AC7
		mov	ax, 4407h		; 2AC9: IOCTL: output status
		int	21h		; 2ACC
		jb	@@close		; 2ACE
		push	ax		; 2AD0
		mov	ah, 3Eh		; 2AD1
		int	21h		; 2AD3
		pop	ax		; 2AD5
		cmp	al, 0FFh		; 2AD6: ready
		je	@@device_ok		; 2AD8
@@close:
		mov	ah, 3Eh		; 2ADA
		int	21h		; 2ADC
@@no_ems_0:
		jmp	@@no_ems		; 2ADE
@@device_ok:
		mov	ax, 3567h		; 2AE1: int 67h must be set
		int	21h		; 2AE4
		mov	ax, es		; 2AE6
		or	ax, bx		; 2AE8
		je	@@no_ems_0		; 2AEA
		mov	ah, 40h		; 2AEC: EMS: get status
		int	67h		; 2AEE
		or	ah, ah		; 2AF0
		jne	@@no_ems_0		; 2AF2
		mov	byte ptr ds:[OVR_EMS_FLAGS], EMS_PRESENT		; 2AF4
		mov	ah, 46h		; 2AF9: EMS: get version
		int	67h		; 2AFB
		or	ah, ah		; 2AFD
		jne	@@no_ems_0		; 2AFF
		cmp	al, 32h		; 2B01: 3.2 or later
		jb	@@no_ems_0		; 2B03
		mov	byte ptr ds:[OVR_EMS_VERSION], al		; 2B05
		mov	ah, 41h		; 2B08: EMS: get page frame segment
		int	67h		; 2B0A
		or	ah, ah		; 2B0C
		jne	@@no_ems_0		; 2B0E
		mov	word ptr ds:[OVR_EMS_FRAME_SEG], bx		; 2B10
@@free_pages:
		mov	ah, 42h		; 2B14: EMS: get page counts
		int	67h		; 2B16
		or	ah, ah		; 2B18
		jne	@@no_ems		; 2B1A
		mov	word ptr ds:[OVR_EMS_PAGE_COUNT], bx		; 2B1C: unallocated pages
		mov	word ptr ds:[OVR_EMS_HANDLE], 0FFFFh		; 2B20
		mov	ax, bx		; 2B26
		jmp	short @@done		; 2B28
@@no_ems:
		xor	ax, ax		; 2B2A
		mov	byte ptr ds:[OVR_EMS_FLAGS], 0		; 2B2C
@@done:
		pop	di		; 2B31
		pop	si		; 2B32
		pop	ds		; 2B33
		mov	sp, bp		; 2B34
		pop	bp		; 2B36
		retf		; 2B37

; ---------------------------------------------------------------------------
; 2B38 ALLOCATE_EMS_PAGES(handle, first, pages): far pascal.  Claims EMS for the
; heap, once: pages from logical page first of handle, or of a new handle of that
; many pages when handle is 0.  Saves the page map (function 47h) and restores it
; (48h).  Returns 0 if done (or already claimed), the EMM's error code (in AH and
; AL), or -1 if there is no EMS or the calls failed.
ALLOCATE_EMS_PAGES:
		push	bp		; 2B38
		mov	bp, sp		; 2B39
		push	ds		; 2B3B
		mov	ds, word ptr cs:__OVRGROUP		; 2B3C
		test	byte ptr ds:[OVR_EMS_FLAGS], EMS_PRESENT		; 2B41
		jne	@@present		; 2B46
		jmp	@@fail		; 2B48
@@present:
		test	byte ptr ds:[OVR_EMS_FLAGS], EMS_CLAIMED		; 2B4B
		je	@@claim		; 2B50
		xor	ax, ax		; 2B52
		jmp	@@done		; 2B54
@@claim:
		or	byte ptr ds:[OVR_EMS_FLAGS], EMS_CLAIMED		; 2B57
		mov	ax, word ptr [bp+8]		; 2B5C: first
		mov	word ptr ds:[OVR_EMS_FIRST_PAGE], ax		; 2B5F
		mov	bx, word ptr [bp+6]		; 2B62: pages
		mov	word ptr ds:[OVR_EMS_PAGE_COUNT], bx		; 2B65
		mov	dx, word ptr [bp+0Ah]		; 2B69: handle
		or	dx, dx		; 2B6C
		jne	@@have_handle		; 2B6E
		mov	ah, 43h		; 2B70: EMS: allocate BX pages
		int	67h		; 2B72
		or	ah, ah		; 2B74
		jne	@@fail		; 2B76
		or	byte ptr ds:[OVR_EMS_FLAGS], EMS_OWN_HANDLE		; 2B78
@@have_handle:
		mov	word ptr ds:[OVR_EMS_HANDLE], dx		; 2B7D
		mov	ah, 47h		; 2B81: EMS: save page map
		int	67h		; 2B83
		or	ah, ah		; 2B85
		jne	@@fail		; 2B87
		mov	dx, word ptr ds:[OVR_EMS_HANDLE]		; 2B89
		mov	ah, 48h		; 2B8D: EMS: restore page map
		int	67h		; 2B8F
		mov	al, ah		; 2B91
		jmp	short @@done		; 2B93
@@fail:
		mov	ax, 0FFFFh		; 2B95
@@done:
		pop	ds		; 2B98
		pop	bp		; 2B99
		retf	6		; 2B9A

; ---------------------------------------------------------------------------
; 2B9D FREE_EMS_HANDLE: far, no arguments.  Frees the EMS handle if
; ALLOCATE_EMS_PAGES allocated it, and forgets EMS.
FREE_EMS_HANDLE:
		push	bp		; 2B9D
		mov	bp, sp		; 2B9E
		push	ds		; 2BA0
		mov	ds, word ptr cs:__OVRGROUP		; 2BA1
		test	byte ptr ds:[OVR_EMS_FLAGS], EMS_OWN_HANDLE		; 2BA6
		je	@@done		; 2BAB
		mov	dx, word ptr ds:[OVR_EMS_HANDLE]		; 2BAD
		cmp	dx, -1		; 2BB1: no handle
		je	@@done		; 2BB4
		mov	ah, 45h		; 2BB6: EMS: deallocate pages
		int	67h		; 2BB8
		mov	word ptr ds:[OVR_EMS_HANDLE], 0FFFFh		; 2BBA
		mov	byte ptr ds:[OVR_EMS_FLAGS], 0		; 2BC0
@@done:
		pop	ds		; 2BC5
		pop	bp		; 2BC6
		retf		; 2BC7

; ---------------------------------------------------------------------------
; 2BC8 DETECT_EXTENDED_MEMORY: far, no arguments.  Finds the extended memory the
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
		push	bp		; 2BC8
		mov	bp, sp		; 2BC9
		sub	sp, 22h		; 2BCB: [bp-22h] DOS version, [bp-20h] boot record
		push	ds		; 2BCE
		mov	ds, word ptr cs:__OVRGROUP		; 2BCF
		push	si		; 2BD4
		push	di		; 2BD5
		test	byte ptr ds:[OVR_EXT_FLAGS], EXT_PRESENT		; 2BD6
		je	@@first_time		; 2BDB
		test	byte ptr ds:[OVR_EXT_FLAGS], EXT_CLAIMED		; 2BDD
		je	@@detect		; 2BE2
		jmp	@@result		; 2BE4
@@first_time:
		mov	byte ptr ds:[OVR_EXT_FLAGS], EXT_PRESENT		; 2BE7
@@detect:
		mov	word ptr ds:[OVR_EXT_MEMORY_START], 0		; 2BEC: start = end = 1M
		mov	word ptr ds:[OVR_EXT_MEMORY_START+2], 10h		; 2BF2
		mov	word ptr ds:[OVR_EXT_MEMORY_END], 0		; 2BF8
		mov	word ptr ds:[OVR_EXT_MEMORY_END+2], 10h		; 2BFE
		push	sp		; 2C04: an 8086 pushes SP after decrementing it,
		pop	ax		; 2C05: a 286 or later the value before
		cmp	ax, sp		; 2C06
		jne	@@none_0		; 2C08
		mov	ah, 30h		; 2C0A: DOS version
		int	21h		; 2C0C
		cmp	al, 0Ah		; 2C0E: 10 or more is OS/2
		jb	@@dos_ok		; 2C10
@@none_0:
		jmp	@@none		; 2C12
@@dos_ok:
		xchg	al, ah		; 2C15: AH major, AL minor
		mov	word ptr [bp-22h], ax		; 2C17
		mov	ax, 0F000h		; 2C1A: the BIOS machine model byte at F000:FFFE
		mov	es, ax		; 2C1D
		mov	al, byte ptr es:[0FFFEh]		; 2C1F
		cmp	al, 0FCh		; 2C23: FDh..FFh: PCjr, XT, PC
		ja	@@none_0		; 2C25
		cmp	al, 0FBh		; 2C27: a later XT
		je	@@none_0		; 2C29
		cmp	al, 0F9h		; 2C2B: the Convertible
		je	@@none_0		; 2C2D
		cmp	word ptr [bp-22h], 31h		; 2C2F: true for any DOS: the major
		jae	@@try_xms		; 2C33: version is in the high byte
@@int15_0:
		jmp	@@int15		; 2C35
@@try_xms:
		mov	ax, 4300h		; 2C38: XMS: driver installed?
		int	2Fh		; 2C3B
		cmp	al, 80h		; 2C3D
		jne	@@int15_0		; 2C3F
		mov	ax, 4310h		; 2C41: XMS: driver entry point in ES:BX
		int	2Fh		; 2C44
		mov	word ptr ds:[OVR_XMS_DRIVER], bx		; 2C46
		mov	word ptr ds:[OVR_XMS_DRIVER+2], es		; 2C4A
		xor	ax, ax		; 2C4E: XMS: version, 2.0 or later
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 2C50
		cmp	ah, 2		; 2C54
		jb	@@int15		; 2C57
		mov	ah, 8		; 2C59: XMS: largest free block, KB
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 2C5B
		or	ax, ax		; 2C5F
		je	@@result_0		; 2C61
		mov	si, ax		; 2C63
		xchg	dx, ax		; 2C65
		mov	ah, 9		; 2C66: XMS: allocate DX KB
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 2C68
		or	ax, ax		; 2C6C
		je	@@result_0		; 2C6E
		mov	word ptr ds:[OVR_XMS_HANDLE], dx		; 2C70
		mov	ah, 0Ch		; 2C74: XMS: lock, DX:BX = address
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 2C76
		or	ax, ax		; 2C7A
		je	@@free_block		; 2C7C
		mov	word ptr ds:[OVR_EXT_MEMORY_START], bx		; 2C7E
		mov	word ptr ds:[OVR_EXT_MEMORY_START+2], dx		; 2C82
		mov	ax, 400h		; 2C86: end = start + SI KB
		mul	si		; 2C89
		add	ax, word ptr ds:[OVR_EXT_MEMORY_START]		; 2C8B
		adc	dx, word ptr ds:[OVR_EXT_MEMORY_START+2]		; 2C8F
		mov	word ptr ds:[OVR_EXT_MEMORY_END], ax		; 2C93
		mov	word ptr ds:[OVR_EXT_MEMORY_END+2], dx		; 2C96
@@free_block:
		mov	ah, 0Dh		; 2C9A: XMS: unlock
		mov	dx, word ptr ds:[OVR_XMS_HANDLE]		; 2C9C
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 2CA0
		mov	ah, 0Ah		; 2CA4: XMS: free
		mov	dx, word ptr ds:[OVR_XMS_HANDLE]		; 2CA6
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 2CAA
		mov	word ptr ds:[OVR_XMS_HANDLE], 0		; 2CAE
@@result_0:
		jmp	@@result		; 2CB4
@@int15:
		mov	ah, 88h		; 2CB7: int 15h: KB above 1M
		int	15h		; 2CB9
		or	ax, ax		; 2CBB
		jne	@@have_int15		; 2CBD
@@none_1:
		jmp	@@none		; 2CBF
@@have_int15:
		mov	dx, 400h		; 2CC2: end = 1M + AX KB
		mul	dx		; 2CC5
		add	dl, 10h		; 2CC7
		mov	word ptr ds:[OVR_EXT_MEMORY_END], ax		; 2CCA
		mov	word ptr ds:[OVR_EXT_MEMORY_END+2], dx		; 2CCD
		mov	cx, word ptr ds:[OVR_XMS_DRIVER]		; 2CD1
		or	cx, word ptr ds:[OVR_XMS_DRIVER+2]		; 2CD5
		jcxz	@@read_boot_record		; 2CD9
		mov	byte ptr ds:[OVR_EXT_MEMORY_START+2], 11h		; 2CDB: an XMS driver: start
		mov	word ptr ds:[OVR_EXT_MEMORY_START], 0		; 2CE0: past the HMA, 110000h
@@read_boot_record:
		mov	ax, ss		; 2CE6: CX:BX = linear ss:bp-20h
		mov	dx, 10h		; 2CE8
		mul	dx		; 2CEB
		nosmart
		lea	bx, [bp+VDISK_BOOT_BUFFER]		; 2CED
		smart
		xor	cx, cx		; 2CF0
		add	bx, ax		; 2CF2
		adc	cx, dx		; 2CF4
		mov	ax, 0		; 2CF6: DX:AX = 100000h
		mov	dx, 10h		; 2CF9
		mov	si, 20h		; 2CFC: DI:SI = 20h bytes
		xor	di, di		; 2CFF
		call	MOVE_EXTENDED_MEMORY		; 2D01
		jb	@@none_1		; 2D04
		nosmart
		lea	di, [bp+VDISK_BOOT_OEM_NAME]		; 2D06: a VDISK boot record at 1M?
		smart
		push	ss		; 2D09
		pop	es		; 2D0A
		nosmart
		lea	si, ds:[OVR_VDISK_NAME]		; 2D0B
		smart
		mov	cx, 5		; 2D0F
		cld		; 2D12
		repe cmpsb		; 2D13
		jne	@@check_int19		; 2D15
		mov	ax, word ptr [bp+VDISK_BOOT_SECTOR_SIZE]		; 2D17: start = 1M + its size
		mul	word ptr [bp+VDISK_BOOT_SECTORS]		; 2D1A
		add	dl, 10h		; 2D1D
		mov	word ptr ds:[OVR_EXT_MEMORY_START], ax		; 2D20
		mov	byte ptr ds:[OVR_EXT_MEMORY_START+2], dl		; 2D23
@@check_int19:
		xor	ax, ax		; 2D27: a VDISK device header where int 19h points?
		mov	es, ax		; 2D29
		mov	es, word ptr es:[19h*4+2]		; 2D2B
		mov	di, VDISK_DEVICE_NAME		; 2D30
		nosmart
		lea	si, ds:[OVR_VDISK_NAME]		; 2D33
		smart
		mov	cx, 5		; 2D37
		cld		; 2D3A
		repe cmpsb		; 2D3B
		jne	@@result		; 2D3D
		mov	ax, word ptr es:[VDISK_MEMORY_END]		; 2D3F: its end, 3 bytes
		mov	dl, byte ptr es:[VDISK_MEMORY_END+2]		; 2D43
		cmp	dl, byte ptr ds:[OVR_EXT_MEMORY_START+2]		; 2D48: above our start?
		jb	@@result		; 2D4C
		ja	@@raise_start		; 2D4E
		cmp	ax, word ptr ds:[OVR_EXT_MEMORY_START]		; 2D50
		jbe	@@result		; 2D54
@@raise_start:
		mov	word ptr ds:[OVR_EXT_MEMORY_START], ax		; 2D56
		mov	byte ptr ds:[OVR_EXT_MEMORY_START+2], dl		; 2D59
@@result:
		mov	ax, word ptr ds:[OVR_EXT_MEMORY_END]		; 2D5D: end - start
		mov	dx, word ptr ds:[OVR_EXT_MEMORY_END+2]		; 2D60
		sub	ax, word ptr ds:[OVR_EXT_MEMORY_START]		; 2D64
		sbb	dx, word ptr ds:[OVR_EXT_MEMORY_START+2]		; 2D68
		jmp	short @@done		; 2D6C
@@none:
		xor	ax, ax		; 2D6E
		cwd		; 2D70
@@done:
		pop	di		; 2D71
		pop	si		; 2D72
		pop	ds		; 2D73
		mov	sp, bp		; 2D74
		pop	bp		; 2D76
		retf		; 2D77

; ---------------------------------------------------------------------------
; 2D78 CLAIM_EXTENDED_MEMORY(base, size): far pascal, longs.  With an XMS driver
; it allocates size bytes (rounded up to KB) and locks them; else it claims memory
; from base the VDISK way: hooks the int 19h vector to the fake VDISK header
; (BCC_SEG_50) and writes the claimed range into it, so later programs that look
; for VDISK leave it alone.  Sets OVR_EXT_MEMORY_START and END.  Returns 0 (also
; if already claimed), or -1 on failure or before DETECT_EXTENDED_MEMORY.
CLAIM_EXTENDED_MEMORY:
		push	bp		; 2D78
		mov	bp, sp		; 2D79
		push	ds		; 2D7B
		mov	ds, word ptr cs:__OVRGROUP		; 2D7C
		push	si		; 2D81
		push	di		; 2D82
		test	byte ptr ds:[OVR_EXT_FLAGS], EXT_PRESENT		; 2D83
		jne	@@present		; 2D88
		jmp	@@fail		; 2D8A
@@present:
		test	byte ptr ds:[OVR_EXT_FLAGS], EXT_CLAIMED		; 2D8D
		je	@@claim		; 2D92
		xor	ax, ax		; 2D94
		jmp	@@done		; 2D96
@@claim:
		or	byte ptr ds:[OVR_EXT_FLAGS], EXT_CLAIMED		; 2D99
		mov	ax, word ptr [bp+0Ah]		; 2D9E: DX:AX = base
		mov	dx, word ptr [bp+0Ch]		; 2DA1
		mov	si, word ptr [bp+6]		; 2DA4: DI:SI = size
		mov	di, word ptr [bp+8]		; 2DA7
		mov	bx, word ptr ds:[OVR_XMS_DRIVER]		; 2DAA
		or	bx, word ptr ds:[OVR_XMS_DRIVER+2]		; 2DAE
		je	@@vdisk		; 2DB2
		mov	ax, si		; 2DB4: KB, rounded up
		mov	dx, di		; 2DB6
		add	ax, 3FFh		; 2DB8
		adc	dx, 0		; 2DBB
		mov	bx, 400h		; 2DBE
		div	bx		; 2DC1
		xchg	dx, ax		; 2DC3
		mov	ah, 9		; 2DC4: XMS: allocate DX KB
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 2DC6
		or	ax, ax		; 2DCA
		je	@@fail_0		; 2DCC
		mov	word ptr ds:[OVR_XMS_HANDLE], dx		; 2DCE
		mov	ah, 0Ch		; 2DD2: XMS: lock, DX:BX = address
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 2DD4
		or	ax, ax		; 2DD8
		je	@@fail_0		; 2DDA
		mov	word ptr ds:[OVR_EXT_MEMORY_START], bx		; 2DDC
		mov	word ptr ds:[OVR_EXT_MEMORY_START+2], dx		; 2DE0
		mov	word ptr ds:[OVR_XMS_BASE], bx		; 2DE4
		mov	word ptr ds:[OVR_XMS_BASE+2], dx		; 2DE8
		mov	ax, bx		; 2DEC
		add	ax, si		; 2DEE
		adc	dx, di		; 2DF0
		jmp	short @@set_end		; 2DF2
@@fail_0:
		jmp	@@fail		; 2DF4
@@vdisk:
		mov	word ptr ds:[OVR_EXT_MEMORY_START], ax		; 2DF7
		mov	word ptr ds:[OVR_EXT_MEMORY_START+2], dx		; 2DFA
		xor	bx, bx		; 2DFE: ES = segment 0, the vectors
		mov	es, bx		; 2E00
		push	ds		; 2E02
		mov	bx,seg BCC_SEG_50		; 2E03
		mov	ds, bx		; 2E06
		mov	bx, word ptr es:[19h*4]		; 2E08: save int 19h
		mov	word ptr ds:[VDISK_SAVED_INT19], bx		; 2E0D
		mov	bx, word ptr es:[19h*4+2]		; 2E11
		mov	word ptr ds:[VDISK_SAVED_INT19+2], bx		; 2E16
		mov	word ptr es:[19h*4], VDISK_INT19_HANDLER		; 2E1A: point it at the
		mov	word ptr es:[19h*4+2],seg BCC_SEG_50		; 2E21: VDISK header
		mov	word ptr ds:[VDISK_FREE_START], ax		; 2E28: the header's start of free memory
		mov	byte ptr ds:[VDISK_FREE_START+2], dl		; 2E2B
		add	ax, si		; 2E2F
		adc	dx, di		; 2E31
		mov	word ptr ds:[VDISK_MEMORY_END], ax		; 2E33: and its end
		mov	byte ptr ds:[VDISK_MEMORY_END+2], dl		; 2E36
		pop	ds		; 2E3A
@@set_end:
		mov	word ptr ds:[OVR_EXT_MEMORY_END], ax		; 2E3B
		mov	word ptr ds:[OVR_EXT_MEMORY_END+2], dx		; 2E3E
		xor	ax, ax		; 2E42
		jmp	short @@done		; 2E44
@@fail:
		mov	ax, 0FFFFh		; 2E46
@@done:
		pop	di		; 2E49
		pop	si		; 2E4A
		pop	ds		; 2E4B
		pop	bp		; 2E4C
		retf	8		; 2E4D

; ---------------------------------------------------------------------------
; 2E50 OVR_RELEASE_EXT_MEMORY: far, no arguments.  Unlocks and frees the XMS
; block, or puts the int 19h vector back if it still points at the VDISK header.
OVR_RELEASE_EXT_MEMORY:
		push	bp		; 2E50
		mov	bp, sp		; 2E51
		push	ds		; 2E53
		mov	ds, word ptr cs:__OVRGROUP		; 2E54
		cmp	byte ptr ds:[OVR_EXT_FLAGS], 0		; 2E59
		je	@@done		; 2E5E
		cmp	word ptr ds:[OVR_XMS_HANDLE], 0		; 2E60
		je	@@vdisk		; 2E65
		mov	ah, 0Dh		; 2E67: XMS: unlock
		mov	dx, word ptr ds:[OVR_XMS_HANDLE]		; 2E69
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 2E6D
		mov	ah, 0Ah		; 2E71: XMS: free
		mov	dx, word ptr ds:[OVR_XMS_HANDLE]		; 2E73
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 2E77
		jmp	short @@done		; 2E7B
@@vdisk:
		xor	ax, ax		; 2E7D
		mov	es, ax		; 2E7F
		mov	ax, word ptr es:[19h*4+2]		; 2E81
		cmp	ax,seg BCC_SEG_50		; 2E85
		jne	@@done		; 2E88
		push	ds		; 2E8A
		mov	ds, ax		; 2E8B
		mov	ax, word ptr ds:[VDISK_SAVED_INT19]		; 2E8D: the saved int 19h
		mov	word ptr es:[19h*4], ax		; 2E90
		mov	ax, word ptr ds:[VDISK_SAVED_INT19+2]		; 2E94
		mov	word ptr es:[19h*4+2], ax		; 2E97
		pop	ds		; 2E9B
		mov	byte ptr ds:[OVR_EXT_FLAGS], 0		; 2E9C
@@done:
		pop	ds		; 2EA1
		pop	bp		; 2EA2
		retf		; 2EA3

; ---------------------------------------------------------------------------
; 2EA4 MOVE_EXTENDED_MEMORY: near, register arguments.  Block move: DI:SI bytes
; (rounded up to even) from linear DX:AX to linear CX:BX.  Uses XMS function 0Bh
; when there is an XMS block (addresses under 1M as segment:offset), else int 15h
; function 87h.  Returns AX = 0, or carry set and AX = -1 on error.
MOVE_EXTENDED_MEMORY:
		push	ds		; 2EA4
		push	es		; 2EA5
		add	si, 1		; 2EA6
		adc	di, 0		; 2EA9
		and	si, 0FFFEh		; 2EAC
		cld		; 2EAF
		mov	ds, word ptr cs:__OVRGROUP		; 2EB0
		cmp	word ptr ds:[OVR_XMS_HANDLE], 0		; 2EB5
		je	@@int15		; 2EBA
		mov	word ptr ds:[XMS_MOVE_LENGTH], si		; 2EBC
		mov	word ptr ds:[XMS_MOVE_LENGTH+2], di		; 2EC0
		cmp	dl, 10h		; 2EC4: source at 1M or above:
		jb	@@source_low		; 2EC7
		mov	si, word ptr ds:[OVR_XMS_HANDLE]		; 2EC9: an offset in our block
		mov	word ptr ds:[XMS_MOVE_SRC_HANDLE], si		; 2ECD
		sub	ax, word ptr ds:[OVR_XMS_BASE]		; 2ED1
		sbb	dx, word ptr ds:[OVR_XMS_BASE+2]		; 2ED5
		jmp	@@source_set		; 2ED9
@@source_low:
		mov	word ptr ds:[XMS_MOVE_SRC_HANDLE], 0		; 2EDC: segment:offset,
		ror	dx, 4		; 2EE2: bits 16..19 become the segment's top
@@source_set:
		mov	word ptr ds:[XMS_MOVE_SRC_OFFSET], ax		; 2EE5
		mov	word ptr ds:[XMS_MOVE_SRC_OFFSET+2], dx		; 2EE8
		cmp	cl, 10h		; 2EEC: the same for the destination
		jb	@@dest_low		; 2EEF
		mov	si, word ptr ds:[OVR_XMS_HANDLE]		; 2EF1
		mov	word ptr ds:[XMS_MOVE_DST_HANDLE], si		; 2EF5
		sub	bx, word ptr ds:[OVR_XMS_BASE]		; 2EF9
		sbb	cx, word ptr ds:[OVR_XMS_BASE+2]		; 2EFD
		jmp	@@dest_set		; 2F01
@@dest_low:
		mov	word ptr ds:[XMS_MOVE_DST_HANDLE], 0		; 2F04
		ror	cx, 4		; 2F0A
@@dest_set:
		mov	word ptr ds:[XMS_MOVE_DST_OFFSET], bx		; 2F0D
		mov	word ptr ds:[XMS_MOVE_DST_OFFSET+2], cx		; 2F11
		mov	ah, 0Bh		; 2F15: XMS: move
		nosmart
		lea	si, ds:[XMS_MOVE_LENGTH]		; 2F17
		smart
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 2F1B
		or	ax, ax		; 2F1F
		jne	@@ok		; 2F21
		stc		; 2F23
		jmp	short @@error		; 2F24
@@int15:
		shr	di, 1		; 2F26: words
		rcr	si, 1		; 2F28
		mov	word ptr ds:[GDT_SOURCE_BASE], ax		; 2F2A
		mov	byte ptr ds:[GDT_SOURCE_BASE_HI], dl		; 2F2D
		mov	word ptr ds:[GDT_DEST_BASE], bx		; 2F31
		mov	byte ptr ds:[GDT_DEST_BASE_HI], cl		; 2F35
		mov	cx, si		; 2F39
		nosmart
		lea	si, ds:[XMS_MOVE_LENGTH]		; 2F3B: ES:SI = the GDT
		smart
		push	ds		; 2F3F
		pop	es		; 2F40
		mov	ah, 87h		; 2F41: int 15h: move extended memory
		int	15h		; 2F43
		jae	@@ok		; 2F45
@@error:
		sbb	ax, ax		; 2F47
		stc		; 2F49
		jmp	short @@done		; 2F4A
@@ok:
		xor	ax, ax		; 2F4C
@@done:
		pop	es		; 2F4E
		pop	ds		; 2F4F
		ret		; 2F50

CALLBACK_TABLE_SEG	dw	0		; 2F51: segment of the callback table (REGISTER_FAR_CALLBACK),
					; set by POOL_INIT through the far pointer below
CALLBACK_TABLE_PTR_SEG	dw	0		; 2F53: CS, stored at start-up (HEAPMAIN.C's INIT_MAIN_HEAP), so
					; cs:2F51 can be passed as a far pointer

; ---------------------------------------------------------------------------
; 2F55 CALL_NODE_CALLBACK(node, ...): near.  Takes its own return address off and
; puts it in place of the node argument, the word 8 bytes up, then calls far the
; callback that the node's byte at 12h numbers, leaving the other arguments for
; it.  The callback's own return then goes back to our caller.
CALL_NODE_CALLBACK:
		pop	ax		; 2F55
		mov	bx, sp		; 2F56
		xchg	word ptr ss:[bx+8], ax		; 2F58: AX = node
		mov	bx, ax		; 2F5C
		mov	bl, byte ptr [bx+12h]		; 2F5E: the node's callback number
		xor	bh, bh		; 2F61
		shl	bx, 1		; 2F63
		shl	bx, 1		; 2F65
		mov	es, word ptr cs:CALLBACK_TABLE_SEG		; 2F67
		call	dword ptr es:[bx]		; 2F6C
		ret		; 2F6F

; ---------------------------------------------------------------------------
; 2F70 REGISTER_FAR_CALLBACK(info): near pascal, info a far pointer.  Returns the
; callback's number in the table, adding it if it is not there: the table starts
; with 16 bytes (POOL_INIT on first use) and grows 16 bytes at a time
; (CHANGE_HEAP_NODE_MODE, resize) up to 256 bytes.  Entry 0 is never used: the
; first one added is 1.  Returns 0 if the table could not be made or is full.
REGISTER_FAR_CALLBACK:
		push	bp		; 2F70
		mov	bp, sp		; 2F71
		push	ds		; 2F73
		mov	ds, word ptr cs:__OVRGROUP		; 2F74
		mov	cx, word ptr cs:CALLBACK_TABLE_SEG		; 2F79
		jcxz	@@new_table		; 2F7E
		mov	es, cx		; 2F80
		mov	ax, word ptr [bp+4]		; 2F82: DX:AX = info
		mov	dx, word ptr [bp+6]		; 2F85
		mov	cx, word ptr ds:[OVR_CALLBACK_USED]		; 2F88
		shr	cx, 1		; 2F8C
		shr	cx, 1		; 2F8E
		xor	bx, bx		; 2F90
@@search:
		cmp	word ptr es:[bx+2], dx		; 2F92
		jne	@@next		; 2F96
		cmp	word ptr es:[bx], ax		; 2F98
		je	@@found		; 2F9B
@@next:
		add	bx, 4		; 2F9D
		loop	@@search		; 2FA0
		mov	bx, word ptr ds:[OVR_CALLBACK_USED]		; 2FA2
		cmp	bx, word ptr ds:[OVR_CALLBACK_CAPACITY]		; 2FA6
		jb	@@add		; 2FAA
		cmp	bx, 100h		; 2FAC
		jb	@@grow		; 2FB0
		xor	bx, bx		; 2FB2: full
		jmp	@@return		; 2FB4
@@grow:
		mov	ax, 1000h		; 2FB7: mode and mask: resize
		push	ax		; 2FBA
		push	ax		; 2FBB
		push	word ptr cs:CALLBACK_TABLE_PTR_SEG		; 2FBC
		mov	ax, offset CALLBACK_TABLE_SEG		; 2FC1
		push	ax		; 2FC4
		add	bx, 10h		; 2FC5
		push	bx		; 2FC8
		call	far ptr CHANGE_HEAP_NODE_MODE		; 2FC9
		xor	bx, bx		; 2FCE
		or	ax, ax		; 2FD0
		jne	@@return		; 2FD2
@@add:
		mov	es, word ptr cs:CALLBACK_TABLE_SEG		; 2FD4
		mov	bx, word ptr ds:[OVR_CALLBACK_USED]		; 2FD9
		mov	ax, word ptr [bp+4]		; 2FDD
		mov	word ptr es:[bx], ax		; 2FE0
		mov	ax, word ptr [bp+6]		; 2FE3
		mov	word ptr es:[bx+2], ax		; 2FE6
		add	word ptr ds:[OVR_CALLBACK_USED], 4		; 2FEA
@@found:
		shr	bx, 1		; 2FEF
		shr	bx, 1		; 2FF1
@@return:
		mov	ax, bx		; 2FF3
		pop	ds		; 2FF5
		pop	bp		; 2FF6
		ret	4		; 2FF7
@@new_table:
		mov	es, word ptr cs:HEAP_PROGRAM_DS		; 2FFA: with no default owner tag
		mov	al, byte ptr es:[HEAP_DEFAULT_OWNER_TAG]		; 2FFF
		push	ax		; 3003
		mov	byte ptr es:[HEAP_DEFAULT_OWNER_TAG], 0		; 3004
		push	word ptr cs:CALLBACK_TABLE_PTR_SEG		; 300A
		mov	ax, offset CALLBACK_TABLE_SEG		; 300F
		push	ax		; 3012
		mov	ax, 10h		; 3013
		push	ax		; 3016
		call	far ptr POOL_INIT		; 3017
		mov	es, word ptr cs:HEAP_PROGRAM_DS		; 301C
		pop	bx		; 3021
		mov	byte ptr es:[HEAP_DEFAULT_OWNER_TAG], bl		; 3022
		xor	bx, bx		; 3027
		or	ax, ax		; 3029
		jne	@@return		; 302B
		mov	word ptr ds:[OVR_CALLBACK_CAPACITY], 10h		; 302D
		mov	word ptr ds:[OVR_CALLBACK_USED], 4		; 3033: skip entry 0
		jmp	@@add		; 3039

; ---------------------------------------------------------------------------
; 303B NODE_MODE_SHIM_SIZED, 3052 NODE_MODE_SHIM: jumped to by the mode stubs
; below with DX = mode and AX = mask.  The stub was called far with (handle, size)
; or (handle) on the stack, pascal; the shim rebuilds the frame as
; CHANGE_HEAP_NODE_MODE(mode, mask, handle, size), size 0 for the short form, and
; jumps there, so it returns straight to the stub's caller.
NODE_MODE_SHIM_SIZED:
		mov	bx, sp		; 303B
		xchg	word ptr ss:[bx+8], dx		; 303D: mode for the handle's segment
		xchg	word ptr ss:[bx+6], ax		; 3041: mask for its offset
		pop	bx		; 3045: the return address
		pop	es		; 3046
		pop	cx		; 3047: size
		push	dx		; 3048
		push	ax		; 3049
		push	cx		; 304A
		push	es		; 304B
		push	bx		; 304C
		jmp	far ptr CHANGE_HEAP_NODE_MODE		; 304D
NODE_MODE_SHIM:
		mov	bx, sp		; 3052
		xchg	word ptr ss:[bx+6], dx		; 3054
		xchg	word ptr ss:[bx+4], ax		; 3058
		pop	bx		; 305C
		pop	es		; 305D
		push	dx		; 305E
		push	ax		; 305F
		xor	cx, cx		; 3060: size 0
		push	cx		; 3062
		push	es		; 3063
		push	bx		; 3064
		jmp	far ptr CHANGE_HEAP_NODE_MODE		; 3065

; ---------------------------------------------------------------------------
; 306A..30C4: far entries, each CHANGE_HEAP_NODE_MODE with one mode and mask.
; Mode bits are set where they are in mask; the ones in mask but not in mode are
; cleared.  1000h resizes, 8 and 10h fix the block at the low or high end.  Only
; RESIZE_POOL_BLOCK, HEAP_MODE_SET_BIT13, FIX_HEAP_NODE_LOW and HEAP_MODE_SET_BITS56
; are public; the other names are BCCX's (bccx/OVREXMEM.ASM) and are local labels.
RESIZE_POOL_BLOCK:			; (handle, size): resize
		mov	dx, 1000h		; 306A
		mov	ax, dx		; 306D
		jmp	NODE_MODE_SHIM_SIZED		; 306F
HEAP_MODE_SET_BIT5:			; (handle)
		mov	dx, 20h		; 3071
		mov	ax, dx		; 3074
		jmp	NODE_MODE_SHIM		; 3076
HEAP_MODE_CLEAR_BIT5:			; (handle)
		xor	dx, dx		; 3078
		mov	ax, 20h		; 307A
		jmp	NODE_MODE_SHIM		; 307D
HEAP_MODE_SET_BIT13:			; (handle)
		mov	dx, 2000h		; 307F
		mov	ax, dx		; 3082
		jmp	NODE_MODE_SHIM		; 3084
FIX_HEAP_NODE_LOW:			; (handle)
		mov	dx, 8		; 3086
		mov	ax, dx		; 3089
		jmp	NODE_MODE_SHIM		; 308B
FIX_HEAP_NODE_HIGH:			; (handle)
		mov	dx, 10h		; 308D
		mov	ax, dx		; 3090
		jmp	NODE_MODE_SHIM		; 3092
UNFIX_HEAP_NODE:			; (handle): clear 8 and 10h
		xor	dx, dx		; 3094
		mov	ax, 18h		; 3096
		jmp	NODE_MODE_SHIM		; 3099
RESIZE_FIXED_LOW:			; (handle, size)
		mov	dx, 808h		; 309B
		mov	ax, dx		; 309E
		jmp	NODE_MODE_SHIM_SIZED		; 30A0
RESIZE_FIXED_HIGH:			; (handle, size)
		mov	dx, 810h		; 30A2
		mov	ax, dx		; 30A5
		jmp	NODE_MODE_SHIM_SIZED		; 30A7
HEAP_MODE_SET_BIT13_FIX_LOW:		; (handle)
		mov	dx, 2008h		; 30A9
		mov	ax, dx		; 30AC
		jmp	NODE_MODE_SHIM		; 30AE
HEAP_MODE_SET_BIT6:			; (handle)
		mov	dx, 40h		; 30B0
		mov	ax, dx		; 30B3
		jmp	NODE_MODE_SHIM		; 30B5
HEAP_MODE_SET_BITS56:			; (handle)
		mov	dx, 60h		; 30B7
		mov	ax, dx		; 30BA
		jmp	NODE_MODE_SHIM		; 30BC
HEAP_MODE_CLEAR_BIT6:			; (handle)
		xor	dx, dx		; 30BE
		mov	ax, 40h		; 30C0
		jmp	NODE_MODE_SHIM		; 30C3
EMPTY_FAR_STUB:
		retf		; 30C5: empty far stub
FREE_HANDLE_BLOCK_JUMP:
		jmp	far ptr FREE_HANDLE_BLOCK		; 30C6

CODE2		ends
		end
