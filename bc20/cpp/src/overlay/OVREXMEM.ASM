; /* target: OVREXMEM */
; /* The same file as bcc's src/overlay/OVREXMEM.ASM
;    with three edits marked "CPP.EXE:": __OVRGROUP and HEAP_PROGRAM_DS are
;    defined here (BCC: OVRMGR.ASM, which CPP.EXE lacks), BCC's two empty retf stubs
;    after MOVE_EXTENDED_MEMORY become one retf before the last stub, and the
;    owner-tag byte is named (BCC wrote its address).  The 4-digit addresses in the
;    line comments are CPP.EXE offsets in the heap frame 0054h (0054:xxxx); "image"
;    marks a CPP.EXE image offset.  The local labels, routine comments and data
;    names are the BCC file's (back-ported there from the protected-mode rebuilds
;    in bc20/xloader/src/ovy: bccx/OVREXMEM.ASM, bccx/OVRDATA.INC and
;    tlinkx/OVREXMEM.ASM; see the BCC file for where real mode differs). */
;
; Hand-written assembly: BCC's overlay manager's EMS and extended-memory support,
; kept in CPP.EXE (which has no overlay manager) as the last module of the heap's
; code segment, frame 0054h.  Its data are in the far data segment 1B2Dh
; (__OVRGROUP's segment; BCC_SEG_46 is BCC's name, DFAR.ASM holds it in CPP).  In
; BCC it is part of the same library as OVRMGR.  In CPP.EXE the heap's EMS and
; extended-memory banks (EMSBANK.C, EMSINIT.C, EXTBANK.C, EXTINIT.C) and the
; release functions in HPEMSREL.C and HPEXTREL.C call it, HEAPMAIN.C, HPEVICT.C and
; RHAPI.C call CALL_NODE_CALLBACK, RHAPI.C REGISTER_FAR_CALLBACK, POOLS.C RESIZE_POOL_BLOCK
; and MEMINIT.C FIX_HEAP_NODE_LOW.  It ends with the mode stubs that call
; CHANGE_HEAP_NODE_MODE.
;
;   25C2  EMM_NAME 'EMMXXXX0'
;   25CB  DETECT_EMS: detect EMS (device, status, version 3.2+, frame,
;         free pages); returns the free page count
;   267D  ALLOCATE_EMS_PAGES(handle, first, pages): handle 0 allocates; saves and
;         restores the page map; 0 = OK
;   26E2  FREE_EMS_HANDLE: free our EMS handle
;   270C  DETECT_EXTENDED_MEMORY: detect extended memory (286+, not OS/2, machine model
;         byte; XMS 2.0+, else int 15h/88h with VDISK checks at 1M and the
;         int 19h vector); sets start and end, returns the bytes free
;   28BC  CLAIM_EXTENDED_MEMORY(base, size): claim it (XMS allocate and lock, or a
;         VDISK header plus an int 19h hook)
;   2994  OVR_RELEASE_EXT_MEMORY: release extended memory
;   29E8  MOVE_EXTENDED_MEMORY: move DI:SI bytes from DX:AX to CX:BX (linear) by XMS
;         function 0Bh or int 15h/87h; carry set on error
;   2A95  CALLBACK_TABLE_SEG (callback-table segment) and CALLBACK_TABLE_PTR_SEG (CS)
;   2A99  CALL_NODE_CALLBACK: calls far table[node->callback_index]
;   2AB4  REGISTER_FAR_CALLBACK: register a far callback and return its index (up to 64)
;   2B7F/2B96  NODE_MODE_SHIM_SIZED/NODE_MODE_SHIM: into
;         CHANGE_HEAP_NODE_MODE(mode, mask, ptr[, size])
;   2BAE..2C0F  mode stubs (2BAE RESIZE_POOL_BLOCK: 1000h; 2BCA FIX_HEAP_NODE_LOW: 8),
;         an empty retf at 2C09 (EMPTY_FAR_STUB) and a jump to FREE_HANDLE_BLOCK at
;         2C0A (FREE_HANDLE_BLOCK_JUMP)
		locals

; ---- __OVRGROUP (BCC_SEG_46): names from bccx/OVRDATA.INC, bcc's offsets ----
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

; ---- the fake VDISK header (BCC_SEG_50), names from bccx/OVRDATA.INC ----
VDISK_DEVICE_NAME	equ	0012h	; 'VDISK' in a VDISK device header (name inferred)
VDISK_MEMORY_END	equ	002Ch	; 3 bytes: the end of the memory claimed
VDISK_SAVED_INT19	equ	002Fh	; dword: the int 19h vector before ours
VDISK_FREE_START	equ	003Ah	; 3 bytes: the start of the free memory
VDISK_INT19_HANDLER	equ	003Fh	; our int 19h handler: on to VDISK_SAVED_INT19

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
_DATA		segment word public 'DATA'
		extrn	HEAP_DEFAULT_OWNER_TAG:byte	; CPP.EXE: BCC wrote es:[6C0h] (its address)
_DATA		ends
		.186
CODE2		segment byte public 'CODE'
		assume	cs:CODE2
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
		public	HEAP_MODE_SET_BIT13	; these two for TLINK 3.01, which has this file too
		public	HEAP_MODE_SET_BITS56
		public	CALLBACK_TABLE_SEG
		public	__OVRGROUP
		public	CALLBACK_TABLE_PTR_SEG	; link: HEAPMAIN.C stores CS here
		public	HEAP_PROGRAM_DS
; CPP.EXE: CPP.EXE has no overlay manager (OVRMGR.ASM), and the two words BCC
; keeps there sit here, in front of EMM_NAME (image 2AFE: 1B2Dh and 122Ah, both
; relocated; every cs:__OVRGROUP / cs:HEAP_PROGRAM_DS in the heap frame reads them).
__OVRGROUP	dw	seg BCC_SEG_46		; the overlay data segment (CPP: the far data segment)
HEAP_PROGRAM_DS	dw	DGROUP
EMM_NAME	db	'EMMXXXX0',0		; 25C2: the EMM driver's device name

; ---------------------------------------------------------------------------
; 25CB DETECT_EMS: far, no arguments.  Looks for an EMM: the EMMXXXX0 device must
; open, be a character device that is ready for output, int 67h must be hooked,
; the EMM must report status 0 and version 3.2 or later.  Saves the page frame
; segment, then asks for the free pages.  Once EMS has been found it only asks
; for the free pages again; once it has been claimed it returns the claimed count.
; Returns the page count in AX, or 0 if there is no usable EMS.  (The 102h bytes
; of locals are not used.)
DETECT_EMS:
		push	bp		; 25CB
		mov	bp, sp		; 25CC
		sub	sp, 102h		; 25CE
		push	ds		; 25D2
		mov	ds, word ptr cs:__OVRGROUP		; 25D3
		push	si		; 25D8
		push	di		; 25D9
		test	byte ptr ds:[OVR_EMS_FLAGS], EMS_PRESENT		; 25DA
		je	@@detect		; 25DF
		test	byte ptr ds:[OVR_EMS_FLAGS], EMS_CLAIMED		; 25E1
		jne	@@claimed		; 25E6
		jmp	@@free_pages		; 25E8
@@claimed:
		mov	ax, word ptr ds:[OVR_EMS_PAGE_COUNT]		; 25EB
		jmp	@@done		; 25EE
@@detect:
		push	ds		; 25F1: open the EMM device
		push	cs		; 25F2
		pop	ds		; 25F3
		mov	dx, offset EMM_NAME		; 25F4
		mov	ax, 3D00h		; 25F7
		int	21h		; 25FA
		pop	ds		; 25FC
		mov	bx, ax		; 25FD
		jb	@@no_ems_0		; 25FF
		mov	ax, 4400h		; 2601: IOCTL: device information
		int	21h		; 2604
		jb	@@close		; 2606
		test	dx, 80h		; 2608: a device, not a file
		je	@@close		; 260C
		mov	ax, 4407h		; 260E: IOCTL: output status
		int	21h		; 2611
		jb	@@close		; 2613
		push	ax		; 2615
		mov	ah, 3Eh		; 2616
		int	21h		; 2618
		pop	ax		; 261A
		cmp	al, 0FFh		; 261B: ready
		je	@@device_ok		; 261D
@@close:
		mov	ah, 3Eh		; 261F
		int	21h		; 2621
@@no_ems_0:
		jmp	@@no_ems		; 2623
@@device_ok:
		mov	ax, 3567h		; 2626: int 67h must be set
		int	21h		; 2629
		mov	ax, es		; 262B
		or	ax, bx		; 262D
		je	@@no_ems_0		; 262F
		mov	ah, 40h		; 2631: EMS: get status
		int	67h		; 2633
		or	ah, ah		; 2635
		jne	@@no_ems_0		; 2637
		mov	byte ptr ds:[OVR_EMS_FLAGS], EMS_PRESENT		; 2639
		mov	ah, 46h		; 263E: EMS: get version
		int	67h		; 2640
		or	ah, ah		; 2642
		jne	@@no_ems_0		; 2644
		cmp	al, 32h		; 2646: 3.2 or later
		jb	@@no_ems_0		; 2648
		mov	byte ptr ds:[OVR_EMS_VERSION], al		; 264A
		mov	ah, 41h		; 264D: EMS: get page frame segment
		int	67h		; 264F
		or	ah, ah		; 2651
		jne	@@no_ems_0		; 2653
		mov	word ptr ds:[OVR_EMS_FRAME_SEG], bx		; 2655
@@free_pages:
		mov	ah, 42h		; 2659: EMS: get page counts
		int	67h		; 265B
		or	ah, ah		; 265D
		jne	@@no_ems		; 265F
		mov	word ptr ds:[OVR_EMS_PAGE_COUNT], bx		; 2661: unallocated pages
		mov	word ptr ds:[OVR_EMS_HANDLE], 0FFFFh		; 2665
		mov	ax, bx		; 266B
		jmp	short @@done		; 266D
@@no_ems:
		xor	ax, ax		; 266F
ifndef TC101				; 1.01 leaves the flags as they are
		mov	byte ptr ds:[OVR_EMS_FLAGS], 0		; 2671
endif
@@done:
		pop	di		; 2676
		pop	si		; 2677
		pop	ds		; 2678
		mov	sp, bp		; 2679
		pop	bp		; 267B
		retf		; 267C

; ---------------------------------------------------------------------------
; 267D ALLOCATE_EMS_PAGES(handle, first, pages): far pascal.  Claims EMS for the
; heap, once: pages from logical page first of handle, or of a new handle of that
; many pages when handle is 0.  Saves the page map (function 47h) and restores it
; (48h).  Returns 0 if done (or already claimed), the EMM's error code (in AH and
; AL), or -1 if there is no EMS or the calls failed.
ALLOCATE_EMS_PAGES:
		push	bp		; 267D
		mov	bp, sp		; 267E
		push	ds		; 2680
		mov	ds, word ptr cs:__OVRGROUP		; 2681
		test	byte ptr ds:[OVR_EMS_FLAGS], EMS_PRESENT		; 2686
		jne	@@present		; 268B
		jmp	@@fail		; 268D
@@present:
		test	byte ptr ds:[OVR_EMS_FLAGS], EMS_CLAIMED		; 2690
		je	@@claim		; 2695
		xor	ax, ax		; 2697
		jmp	@@done		; 2699
@@claim:
		or	byte ptr ds:[OVR_EMS_FLAGS], EMS_CLAIMED		; 269C
		mov	ax, word ptr [bp+8]		; 26A1: first
		mov	word ptr ds:[OVR_EMS_FIRST_PAGE], ax		; 26A4
		mov	bx, word ptr [bp+6]		; 26A7: pages
		mov	word ptr ds:[OVR_EMS_PAGE_COUNT], bx		; 26AA
		mov	dx, word ptr [bp+0Ah]		; 26AE: handle
		or	dx, dx		; 26B1
		jne	@@have_handle		; 26B3
		mov	ah, 43h		; 26B5: EMS: allocate BX pages
		int	67h		; 26B7
		or	ah, ah		; 26B9
		jne	@@fail		; 26BB
ifndef TC101				; 1.01 has no EMS_OWN_HANDLE
		or	byte ptr ds:[OVR_EMS_FLAGS], EMS_OWN_HANDLE		; 26BD
endif
@@have_handle:
		mov	word ptr ds:[OVR_EMS_HANDLE], dx		; 26C2
		mov	ah, 47h		; 26C6: EMS: save page map
		int	67h		; 26C8
		or	ah, ah		; 26CA
		jne	@@fail		; 26CC
		mov	dx, word ptr ds:[OVR_EMS_HANDLE]		; 26CE
		mov	ah, 48h		; 26D2: EMS: restore page map
		int	67h		; 26D4
		mov	al, ah		; 26D6
		jmp	short @@done		; 26D8
@@fail:
		mov	ax, 0FFFFh		; 26DA
@@done:
		pop	ds		; 26DD
		pop	bp		; 26DE
		retf	6		; 26DF

; ---------------------------------------------------------------------------
; 26E2 FREE_EMS_HANDLE: far, no arguments.  Frees the EMS handle if
; ALLOCATE_EMS_PAGES allocated it, and forgets EMS.
FREE_EMS_HANDLE:
		push	bp		; 26E2
		mov	bp, sp		; 26E3
		push	ds		; 26E5
		mov	ds, word ptr cs:__OVRGROUP		; 26E6
ifdef TC101				; 1.01 frees any handle, even one passed to it
		cmp	byte ptr ds:[OVR_EMS_FLAGS], 0
else
		test	byte ptr ds:[OVR_EMS_FLAGS], EMS_OWN_HANDLE		; 26EB
endif
		je	@@done		; 26F0
		mov	dx, word ptr ds:[OVR_EMS_HANDLE]		; 26F2
		or	dx, dx		; 26F6
		js	@@done		; 26F8
		mov	ah, 45h		; 26FA: EMS: deallocate pages
		int	67h		; 26FC
		mov	word ptr ds:[OVR_EMS_HANDLE], 0FFFFh		; 26FE
		mov	byte ptr ds:[OVR_EMS_FLAGS], 0		; 2704
@@done:
		pop	ds		; 2709
		pop	bp		; 270A
		retf		; 270B

; ---------------------------------------------------------------------------
; 270C DETECT_EXTENDED_MEMORY: far, no arguments.  Finds the extended memory the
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
		push	bp		; 270C
		mov	bp, sp		; 270D
		sub	sp, 22h		; 270F: [bp-22h] DOS version, [bp-20h] boot record
		push	ds		; 2712
		mov	ds, word ptr cs:__OVRGROUP		; 2713
		push	si		; 2718
		push	di		; 2719
		test	byte ptr ds:[OVR_EXT_FLAGS], EXT_PRESENT		; 271A
		je	@@first_time		; 271F
		test	byte ptr ds:[OVR_EXT_FLAGS], EXT_CLAIMED		; 2721
		je	@@detect		; 2726
		jmp	@@result		; 2728
@@first_time:
		mov	byte ptr ds:[OVR_EXT_FLAGS], EXT_PRESENT		; 272B
@@detect:
		mov	word ptr ds:[OVR_EXT_MEMORY_START], 0		; 2730: start = end = 1M
		mov	word ptr ds:[OVR_EXT_MEMORY_START+2], 10h		; 2736
		mov	word ptr ds:[OVR_EXT_MEMORY_END], 0		; 273C
		mov	word ptr ds:[OVR_EXT_MEMORY_END+2], 10h		; 2742
		push	sp		; 2748: an 8086 pushes SP after decrementing it,
		pop	ax		; 2749: a 286 or later the value before
		cmp	ax, sp		; 274A
		jne	@@none_0		; 274C
		mov	ah, 30h		; 274E: DOS version
		int	21h		; 2750
		cmp	al, 0Ah		; 2752: 10 or more is OS/2
		jb	@@dos_ok		; 2754
@@none_0:
		jmp	@@none		; 2756
@@dos_ok:
		xchg	al, ah		; 2759: AH major, AL minor
		mov	word ptr [bp-22h], ax		; 275B
		mov	ax, 0F000h		; 275E: the BIOS machine model byte at F000:FFFE
		mov	es, ax		; 2761
		mov	al, byte ptr es:[0FFFEh]		; 2763
		cmp	al, 0FCh		; 2767: FDh..FFh: PCjr, XT, PC
		ja	@@none_0		; 2769
		cmp	al, 0FBh		; 276B: a later XT
		je	@@none_0		; 276D
		cmp	al, 0F9h		; 276F: the Convertible
		je	@@none_0		; 2771
		cmp	word ptr [bp-22h], 31h		; 2773: true for any DOS: the major
		jae	@@try_xms		; 2777: version is in the high byte
@@int15_0:
		jmp	@@int15		; 2779
@@try_xms:
		mov	ax, 4300h		; 277C: XMS: driver installed?
		int	2Fh		; 277F
		cmp	al, 80h		; 2781
		jne	@@int15_0		; 2783
		mov	ax, 4310h		; 2785: XMS: driver entry point in ES:BX
		int	2Fh		; 2788
		mov	word ptr ds:[OVR_XMS_DRIVER], bx		; 278A
		mov	word ptr ds:[OVR_XMS_DRIVER+2], es		; 278E
		xor	ax, ax		; 2792: XMS: version, 2.0 or later
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 2794
		cmp	ah, 2		; 2798
		jb	@@int15		; 279B
		mov	ah, 8		; 279D: XMS: largest free block, KB
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 279F
		or	ax, ax		; 27A3
		je	@@result_0		; 27A5
		mov	si, ax		; 27A7
		xchg	dx, ax		; 27A9
		mov	ah, 9		; 27AA: XMS: allocate DX KB
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 27AC
		or	ax, ax		; 27B0
		je	@@result_0		; 27B2
		mov	word ptr ds:[OVR_XMS_HANDLE], dx		; 27B4
		mov	ah, 0Ch		; 27B8: XMS: lock, DX:BX = address
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 27BA
		or	ax, ax		; 27BE
		je	@@free_block		; 27C0
		mov	word ptr ds:[OVR_EXT_MEMORY_START], bx		; 27C2
		mov	word ptr ds:[OVR_EXT_MEMORY_START+2], dx		; 27C6
		mov	ax, 400h		; 27CA: end = start + SI KB
		mul	si		; 27CD
		add	ax, word ptr ds:[OVR_EXT_MEMORY_START]		; 27CF
		adc	dx, word ptr ds:[OVR_EXT_MEMORY_START+2]		; 27D3
		mov	word ptr ds:[OVR_EXT_MEMORY_END], ax		; 27D7
		mov	word ptr ds:[OVR_EXT_MEMORY_END+2], dx		; 27DA
@@free_block:
		mov	ah, 0Dh		; 27DE: XMS: unlock
		mov	dx, word ptr ds:[OVR_XMS_HANDLE]		; 27E0
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 27E4
		mov	ah, 0Ah		; 27E8: XMS: free
		mov	dx, word ptr ds:[OVR_XMS_HANDLE]		; 27EA
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 27EE
		mov	word ptr ds:[OVR_XMS_HANDLE], 0		; 27F2
@@result_0:
		jmp	@@result		; 27F8
@@int15:
		mov	ah, 88h		; 27FB: int 15h: KB above 1M
		int	15h		; 27FD
		or	ax, ax		; 27FF
		jne	@@have_int15		; 2801
@@none_1:
		jmp	@@none		; 2803
@@have_int15:
		mov	dx, 400h		; 2806: end = 1M + AX KB
		mul	dx		; 2809
		add	dl, 10h		; 280B
		mov	word ptr ds:[OVR_EXT_MEMORY_END], ax		; 280E
		mov	word ptr ds:[OVR_EXT_MEMORY_END+2], dx		; 2811
		mov	cx, word ptr ds:[OVR_XMS_DRIVER]		; 2815
		or	cx, word ptr ds:[OVR_XMS_DRIVER+2]		; 2819
		jcxz	@@read_boot_record		; 281D
		mov	byte ptr ds:[OVR_EXT_MEMORY_START+2], 11h		; 281F: an XMS driver: start
		mov	word ptr ds:[OVR_EXT_MEMORY_START], 0		; 2824: past the HMA, 110000h
@@read_boot_record:
		mov	ax, ss		; 282A: CX:BX = linear ss:bp-20h
		mov	dx, 10h		; 282C
		mul	dx		; 282F
		nosmart
		lea	bx, [bp+VDISK_BOOT_BUFFER]		; 2831
		smart
		xor	cx, cx		; 2834
		add	bx, ax		; 2836
		adc	cx, dx		; 2838
		mov	ax, 0		; 283A: DX:AX = 100000h
		mov	dx, 10h		; 283D
		mov	si, 20h		; 2840: DI:SI = 20h bytes
		xor	di, di		; 2843
		call	MOVE_EXTENDED_MEMORY		; 2845
		jb	@@none_1		; 2848
		nosmart
		lea	di, [bp+VDISK_BOOT_OEM_NAME]		; 284A: a VDISK boot record at 1M?
		smart
		push	ss		; 284D
		pop	es		; 284E
		nosmart
		lea	si, ds:[OVR_VDISK_NAME]		; 284F
		smart
		mov	cx, 5		; 2853
		cld		; 2856
		repe cmpsb		; 2857
		jne	@@check_int19		; 2859
		mov	ax, word ptr [bp+VDISK_BOOT_SECTOR_SIZE]		; 285B: start = 1M + its size
		mul	word ptr [bp+VDISK_BOOT_SECTORS]		; 285E
		add	dl, 10h		; 2861
		mov	word ptr ds:[OVR_EXT_MEMORY_START], ax		; 2864
		mov	byte ptr ds:[OVR_EXT_MEMORY_START+2], dl		; 2867
@@check_int19:
		xor	ax, ax		; 286B: a VDISK device header where int 19h points?
		mov	es, ax		; 286D
		mov	es, word ptr es:[19h*4+2]		; 286F
		mov	di, VDISK_DEVICE_NAME		; 2874
		nosmart
		lea	si, ds:[OVR_VDISK_NAME]		; 2877
		smart
		mov	cx, 5		; 287B
		cld		; 287E
		repe cmpsb		; 287F
		jne	@@result		; 2881
		mov	ax, word ptr es:[VDISK_MEMORY_END]		; 2883: its end, 3 bytes
		mov	dl, byte ptr es:[VDISK_MEMORY_END+2]		; 2887
		cmp	dl, byte ptr ds:[OVR_EXT_MEMORY_START+2]		; 288C: above our start?
		jb	@@result		; 2890
		ja	@@raise_start		; 2892
		cmp	ax, word ptr ds:[OVR_EXT_MEMORY_START]		; 2894
		jbe	@@result		; 2898
@@raise_start:
		mov	word ptr ds:[OVR_EXT_MEMORY_START], ax		; 289A
		mov	byte ptr ds:[OVR_EXT_MEMORY_START+2], dl		; 289D
@@result:
		mov	ax, word ptr ds:[OVR_EXT_MEMORY_END]		; 28A1: end - start
		mov	dx, word ptr ds:[OVR_EXT_MEMORY_END+2]		; 28A4
		sub	ax, word ptr ds:[OVR_EXT_MEMORY_START]		; 28A8
		sbb	dx, word ptr ds:[OVR_EXT_MEMORY_START+2]		; 28AC
		jmp	short @@done		; 28B0
@@none:
		xor	ax, ax		; 28B2
		cwd		; 28B4
@@done:
		pop	di		; 28B5
		pop	si		; 28B6
		pop	ds		; 28B7
		mov	sp, bp		; 28B8
		pop	bp		; 28BA
		retf		; 28BB

; ---------------------------------------------------------------------------
; 28BC CLAIM_EXTENDED_MEMORY(base, size): far pascal, longs.  With an XMS driver
; it allocates size bytes (rounded up to KB) and locks them; else it claims memory
; from base the VDISK way: hooks the int 19h vector to the fake VDISK header
; (BCC_SEG_50) and writes the claimed range into it, so later programs that look
; for VDISK leave it alone.  Sets OVR_EXT_MEMORY_START and END.  Returns 0 (also
; if already claimed), or -1 on failure or before DETECT_EXTENDED_MEMORY.
CLAIM_EXTENDED_MEMORY:
		push	bp		; 28BC
		mov	bp, sp		; 28BD
		push	ds		; 28BF
		mov	ds, word ptr cs:__OVRGROUP		; 28C0
		push	si		; 28C5
		push	di		; 28C6
		test	byte ptr ds:[OVR_EXT_FLAGS], EXT_PRESENT		; 28C7
		jne	@@present		; 28CC
		jmp	@@fail		; 28CE
@@present:
		test	byte ptr ds:[OVR_EXT_FLAGS], EXT_CLAIMED		; 28D1
		je	@@claim		; 28D6
		xor	ax, ax		; 28D8
		jmp	@@done		; 28DA
@@claim:
		or	byte ptr ds:[OVR_EXT_FLAGS], EXT_CLAIMED		; 28DD
		mov	ax, word ptr [bp+0Ah]		; 28E2: DX:AX = base
		mov	dx, word ptr [bp+0Ch]		; 28E5
		mov	si, word ptr [bp+6]		; 28E8: DI:SI = size
		mov	di, word ptr [bp+8]		; 28EB
		mov	bx, word ptr ds:[OVR_XMS_DRIVER]		; 28EE
		or	bx, word ptr ds:[OVR_XMS_DRIVER+2]		; 28F2
		je	@@vdisk		; 28F6
		mov	ax, si		; 28F8: KB, rounded up
		mov	dx, di		; 28FA
		add	ax, 3FFh		; 28FC
		adc	dx, 0		; 28FF
		mov	bx, 400h		; 2902
		div	bx		; 2905
		xchg	dx, ax		; 2907
		mov	ah, 9		; 2908: XMS: allocate DX KB
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 290A
		or	ax, ax		; 290E
		je	@@fail_0		; 2910
		mov	word ptr ds:[OVR_XMS_HANDLE], dx		; 2912
		mov	ah, 0Ch		; 2916: XMS: lock, DX:BX = address
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 2918
		or	ax, ax		; 291C
		je	@@fail_0		; 291E
		mov	word ptr ds:[OVR_EXT_MEMORY_START], bx		; 2920
		mov	word ptr ds:[OVR_EXT_MEMORY_START+2], dx		; 2924
		mov	word ptr ds:[OVR_XMS_BASE], bx		; 2928
		mov	word ptr ds:[OVR_XMS_BASE+2], dx		; 292C
		mov	ax, bx		; 2930
		add	ax, si		; 2932
		adc	dx, di		; 2934
		jmp	short @@set_end		; 2936
@@fail_0:
		jmp	@@fail		; 2938
@@vdisk:
		mov	word ptr ds:[OVR_EXT_MEMORY_START], ax		; 293B
		mov	word ptr ds:[OVR_EXT_MEMORY_START+2], dx		; 293E
		xor	bx, bx		; 2942: ES = segment 0, the vectors
		mov	es, bx		; 2944
		push	ds		; 2946
		mov	bx,seg BCC_SEG_50		; 2947
		mov	ds, bx		; 294A
		mov	bx, word ptr es:[19h*4]		; 294C: save int 19h
		mov	word ptr ds:[VDISK_SAVED_INT19], bx		; 2951
		mov	bx, word ptr es:[19h*4+2]		; 2955
		mov	word ptr ds:[VDISK_SAVED_INT19+2], bx		; 295A
		mov	word ptr es:[19h*4], VDISK_INT19_HANDLER		; 295E: point it at the
		mov	word ptr es:[19h*4+2],seg BCC_SEG_50		; 2965: VDISK header
		mov	word ptr ds:[VDISK_FREE_START], ax		; 296C: the header's start of free memory
		mov	byte ptr ds:[VDISK_FREE_START+2], dl		; 296F
		add	ax, si		; 2973
		adc	dx, di		; 2975
		mov	word ptr ds:[VDISK_MEMORY_END], ax		; 2977: and its end
		mov	byte ptr ds:[VDISK_MEMORY_END+2], dl		; 297A
		pop	ds		; 297E
@@set_end:
		mov	word ptr ds:[OVR_EXT_MEMORY_END], ax		; 297F
		mov	word ptr ds:[OVR_EXT_MEMORY_END+2], dx		; 2982
		xor	ax, ax		; 2986
		jmp	short @@done		; 2988
@@fail:
		mov	ax, 0FFFFh		; 298A
@@done:
		pop	di		; 298D
		pop	si		; 298E
		pop	ds		; 298F
		pop	bp		; 2990
		retf	8		; 2991

; ---------------------------------------------------------------------------
; 2994 OVR_RELEASE_EXT_MEMORY: far, no arguments.  Unlocks and frees the XMS
; block, or puts the int 19h vector back if it still points at the VDISK header.
OVR_RELEASE_EXT_MEMORY:
		push	bp		; 2994
		mov	bp, sp		; 2995
		push	ds		; 2997
		mov	ds, word ptr cs:__OVRGROUP		; 2998
		cmp	byte ptr ds:[OVR_EXT_FLAGS], 0		; 299D
		je	@@done		; 29A2
		cmp	word ptr ds:[OVR_XMS_HANDLE], 0		; 29A4
		je	@@vdisk		; 29A9
		mov	ah, 0Dh		; 29AB: XMS: unlock
		mov	dx, word ptr ds:[OVR_XMS_HANDLE]		; 29AD
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 29B1
		mov	ah, 0Ah		; 29B5: XMS: free
		mov	dx, word ptr ds:[OVR_XMS_HANDLE]		; 29B7
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 29BB
		jmp	short @@done		; 29BF
@@vdisk:
		xor	ax, ax		; 29C1
		mov	es, ax		; 29C3
		mov	ax, word ptr es:[19h*4+2]		; 29C5
		cmp	ax,seg BCC_SEG_50		; 29C9
		jne	@@done		; 29CC
		push	ds		; 29CE
		mov	ds, ax		; 29CF
		mov	ax, word ptr ds:[VDISK_SAVED_INT19]		; 29D1: the saved int 19h
		mov	word ptr es:[19h*4], ax		; 29D4
		mov	ax, word ptr ds:[VDISK_SAVED_INT19+2]		; 29D8
		mov	word ptr es:[19h*4+2], ax		; 29DB
		pop	ds		; 29DF
		mov	byte ptr ds:[OVR_EXT_FLAGS], 0		; 29E0
@@done:
		pop	ds		; 29E5
		pop	bp		; 29E6
		retf		; 29E7

; ---------------------------------------------------------------------------
; 29E8 MOVE_EXTENDED_MEMORY: near, register arguments.  Block move: DI:SI bytes
; (rounded up to even) from linear DX:AX to linear CX:BX.  Uses XMS function 0Bh
; when there is an XMS block (addresses under 1M as segment:offset), else int 15h
; function 87h.  Returns AX = 0, or carry set and AX = -1 on error.
MOVE_EXTENDED_MEMORY:
		push	ds		; 29E8
		push	es		; 29E9
		add	si, 1		; 29EA
		adc	di, 0		; 29ED
		and	si, 0FFFEh		; 29F0
		cld		; 29F3
		mov	ds, word ptr cs:__OVRGROUP		; 29F4
		cmp	word ptr ds:[OVR_XMS_HANDLE], 0		; 29F9
		je	@@int15		; 29FE
		mov	word ptr ds:[XMS_MOVE_LENGTH], si		; 2A00
		mov	word ptr ds:[XMS_MOVE_LENGTH+2], di		; 2A04
		cmp	dl, 10h		; 2A08: source at 1M or above:
		jb	@@source_low		; 2A0B
		mov	si, word ptr ds:[OVR_XMS_HANDLE]		; 2A0D: an offset in our block
		mov	word ptr ds:[XMS_MOVE_SRC_HANDLE], si		; 2A11
		sub	ax, word ptr ds:[OVR_XMS_BASE]		; 2A15
		sbb	dx, word ptr ds:[OVR_XMS_BASE+2]		; 2A19
		jmp	@@source_set		; 2A1D
@@source_low:
		mov	word ptr ds:[XMS_MOVE_SRC_HANDLE], 0		; 2A20: segment:offset,
		ror	dx, 4		; 2A26: bits 16..19 become the segment's top
@@source_set:
		mov	word ptr ds:[XMS_MOVE_SRC_OFFSET], ax		; 2A29
		mov	word ptr ds:[XMS_MOVE_SRC_OFFSET+2], dx		; 2A2C
		cmp	cl, 10h		; 2A30: the same for the destination
		jb	@@dest_low		; 2A33
		mov	si, word ptr ds:[OVR_XMS_HANDLE]		; 2A35
		mov	word ptr ds:[XMS_MOVE_DST_HANDLE], si		; 2A39
		sub	bx, word ptr ds:[OVR_XMS_BASE]		; 2A3D
		sbb	cx, word ptr ds:[OVR_XMS_BASE+2]		; 2A41
		jmp	@@dest_set		; 2A45
@@dest_low:
		mov	word ptr ds:[XMS_MOVE_DST_HANDLE], 0		; 2A48
		ror	cx, 4		; 2A4E
@@dest_set:
		mov	word ptr ds:[XMS_MOVE_DST_OFFSET], bx		; 2A51
		mov	word ptr ds:[XMS_MOVE_DST_OFFSET+2], cx		; 2A55
		mov	ah, 0Bh		; 2A59: XMS: move
		nosmart
		lea	si, ds:[XMS_MOVE_LENGTH]		; 2A5B
		smart
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 2A5F
		or	ax, ax		; 2A63
		jne	@@ok		; 2A65
		stc		; 2A67
		jmp	short @@error		; 2A68
@@int15:
		shr	di, 1		; 2A6A: words
		rcr	si, 1		; 2A6C
		mov	word ptr ds:[GDT_SOURCE_BASE], ax		; 2A6E
		mov	byte ptr ds:[GDT_SOURCE_BASE_HI], dl		; 2A71
		mov	word ptr ds:[GDT_DEST_BASE], bx		; 2A75
		mov	byte ptr ds:[GDT_DEST_BASE_HI], cl		; 2A79
		mov	cx, si		; 2A7D
		nosmart
		lea	si, ds:[XMS_MOVE_LENGTH]		; 2A7F: ES:SI = the GDT
		smart
		push	ds		; 2A83
		pop	es		; 2A84
		mov	ah, 87h		; 2A85: int 15h: move extended memory
		int	15h		; 2A87
		jae	@@ok		; 2A89
@@error:
		sbb	ax, ax		; 2A8B
		stc		; 2A8D
		jmp	short @@done		; 2A8E
@@ok:
		xor	ax, ax		; 2A90
@@done:
		pop	es		; 2A92
		pop	ds		; 2A93
		ret		; 2A94

; CPP.EXE: BCC's two empty retf stubs (BCC.EXE 445B, 445C, after
; MOVE_EXTENDED_MEMORY) are not here; CPP.EXE has one retf, in front of the last
; stub (2C09, image 3149).
CALLBACK_TABLE_SEG	dw	0		; 2A95: segment of the callback table (REGISTER_FAR_CALLBACK),
					; set by POOL_INIT through the far pointer below
CALLBACK_TABLE_PTR_SEG	dw	0		; 2A97: CS, stored at start-up (INIT_MAIN_HEAP, 1F1A), so
					; cs:2A95 can be passed as a far pointer

; ---------------------------------------------------------------------------
; 2A99 CALL_NODE_CALLBACK(node, ...): near.  Takes its own return address off and
; puts it in place of the node argument, the word 8 bytes up, then calls far the
; callback that the node's byte at 12h numbers, leaving the other arguments for
; it.  The callback's own return then goes back to our caller.
CALL_NODE_CALLBACK:
		pop	ax		; 2A99
		mov	bx, sp		; 2A9A
		xchg	word ptr ss:[bx+8], ax		; 2A9C: AX = node
		mov	bx, ax		; 2AA0
		mov	bl, byte ptr [bx+12h]		; 2AA2: the node's callback number
		xor	bh, bh		; 2AA5
		shl	bx, 1		; 2AA7
		shl	bx, 1		; 2AA9
		mov	es, word ptr cs:CALLBACK_TABLE_SEG		; 2AAB
		call	dword ptr es:[bx]		; 2AB0
		ret		; 2AB3

; ---------------------------------------------------------------------------
; 2AB4 REGISTER_FAR_CALLBACK(info): near pascal, info a far pointer.  Returns the
; callback's number in the table, adding it if it is not there: the table starts
; with 16 bytes (POOL_INIT on first use) and grows 16 bytes at a time
; (CHANGE_HEAP_NODE_MODE, resize) up to 256 bytes.  Entry 0 is never used: the
; first one added is 1.  Returns 0 if the table could not be made or is full.
REGISTER_FAR_CALLBACK:
		push	bp		; 2AB4
		mov	bp, sp		; 2AB5
		push	ds		; 2AB7
		mov	ds, word ptr cs:__OVRGROUP		; 2AB8
		mov	cx, word ptr cs:CALLBACK_TABLE_SEG		; 2ABD
		jcxz	@@new_table		; 2AC2
		mov	es, cx		; 2AC4
		mov	ax, word ptr [bp+4]		; 2AC6: DX:AX = info
		mov	dx, word ptr [bp+6]		; 2AC9
		mov	cx, word ptr ds:[OVR_CALLBACK_USED]		; 2ACC
		shr	cx, 1		; 2AD0
		shr	cx, 1		; 2AD2
		xor	bx, bx		; 2AD4
@@search:
		cmp	word ptr es:[bx+2], dx		; 2AD6
		jne	@@next		; 2ADA
		cmp	word ptr es:[bx], ax		; 2ADC
		je	@@found		; 2ADF
@@next:
		add	bx, 4		; 2AE1
		loop	@@search		; 2AE4
		mov	bx, word ptr ds:[OVR_CALLBACK_USED]		; 2AE6
		cmp	bx, word ptr ds:[OVR_CALLBACK_CAPACITY]		; 2AEA
		jb	@@add		; 2AEE
		cmp	bx, 100h		; 2AF0
		jb	@@grow		; 2AF4
		xor	bx, bx		; 2AF6: full
		jmp	@@return		; 2AF8
@@grow:
		mov	ax, 1000h		; 2AFB: mode and mask: resize
		push	ax		; 2AFE
		push	ax		; 2AFF
		push	word ptr cs:CALLBACK_TABLE_PTR_SEG		; 2B00
		mov	ax, offset CALLBACK_TABLE_SEG		; 2B05
		push	ax		; 2B08
		add	bx, 10h		; 2B09
		push	bx		; 2B0C
		call	far ptr CHANGE_HEAP_NODE_MODE		; 2B0D
		xor	bx, bx		; 2B12
		or	ax, ax		; 2B14
		jne	@@return		; 2B16
@@add:
		mov	es, word ptr cs:CALLBACK_TABLE_SEG		; 2B18
		mov	bx, word ptr ds:[OVR_CALLBACK_USED]		; 2B1D
		mov	ax, word ptr [bp+4]		; 2B21
		mov	word ptr es:[bx], ax		; 2B24
		mov	ax, word ptr [bp+6]		; 2B27
		mov	word ptr es:[bx+2], ax		; 2B2A
		add	word ptr ds:[OVR_CALLBACK_USED], 4		; 2B2E
@@found:
		shr	bx, 1		; 2B33
		shr	bx, 1		; 2B35
@@return:
		mov	ax, bx		; 2B37
		pop	ds		; 2B39
		pop	bp		; 2B3A
		ret	4		; 2B3B
@@new_table:
		mov	es, word ptr cs:HEAP_PROGRAM_DS		; 2B3E: with no default owner tag
		mov	al, byte ptr es:HEAP_DEFAULT_OWNER_TAG		; 2B43
		push	ax		; 2B47
		mov	byte ptr es:HEAP_DEFAULT_OWNER_TAG, 0		; 2B48
		push	word ptr cs:CALLBACK_TABLE_PTR_SEG		; 2B4E
		mov	ax, offset CALLBACK_TABLE_SEG		; 2B53
		push	ax		; 2B56
		mov	ax, 10h		; 2B57
		push	ax		; 2B5A
		call	far ptr POOL_INIT		; 2B5B
		mov	es, word ptr cs:HEAP_PROGRAM_DS		; 2B60
		pop	bx		; 2B65
		mov	byte ptr es:HEAP_DEFAULT_OWNER_TAG, bl		; 2B66
		xor	bx, bx		; 2B6B
		or	ax, ax		; 2B6D
		jne	@@return		; 2B6F
		mov	word ptr ds:[OVR_CALLBACK_CAPACITY], 10h		; 2B71
		mov	word ptr ds:[OVR_CALLBACK_USED], 4		; 2B77: skip entry 0
		jmp	@@add		; 2B7D

; ---------------------------------------------------------------------------
; 2B7F NODE_MODE_SHIM_SIZED, 2B96 NODE_MODE_SHIM: jumped to by the mode stubs
; below with DX = mode and AX = mask.  The stub was called far with (handle, size)
; or (handle) on the stack, pascal; the shim rebuilds the frame as
; CHANGE_HEAP_NODE_MODE(mode, mask, handle, size), size 0 for the short form, and
; jumps there, so it returns straight to the stub's caller.
NODE_MODE_SHIM_SIZED:
		mov	bx, sp		; 2B7F
		xchg	word ptr ss:[bx+8], dx		; 2B81: mode for the handle's segment
		xchg	word ptr ss:[bx+6], ax		; 2B85: mask for its offset
		pop	bx		; 2B89: the return address
		pop	es		; 2B8A
		pop	cx		; 2B8B: size
		push	dx		; 2B8C
		push	ax		; 2B8D
		push	cx		; 2B8E
		push	es		; 2B8F
		push	bx		; 2B90
		jmp	far ptr CHANGE_HEAP_NODE_MODE		; 2B91
NODE_MODE_SHIM:
		mov	bx, sp		; 2B96
		xchg	word ptr ss:[bx+6], dx		; 2B98
		xchg	word ptr ss:[bx+4], ax		; 2B9C
		pop	bx		; 2BA0
		pop	es		; 2BA1
		push	dx		; 2BA2
		push	ax		; 2BA3
		xor	cx, cx		; 2BA4: size 0
		push	cx		; 2BA6
		push	es		; 2BA7
		push	bx		; 2BA8
		jmp	far ptr CHANGE_HEAP_NODE_MODE		; 2BA9

; ---------------------------------------------------------------------------
; 2BAE..2C07: far entries, each CHANGE_HEAP_NODE_MODE with one mode and mask.
; Mode bits are set where they are in mask; the ones in mask but not in mode are
; cleared.  1000h resizes, 8 and 10h fix the block at the low or high end.  Only
; RESIZE_POOL_BLOCK, FIX_HEAP_NODE_LOW, HEAP_MODE_SET_BIT13 and HEAP_MODE_SET_BITS56
; are public here; the other names are
; BCCX's (bccx/OVREXMEM.ASM) and are local labels.
RESIZE_POOL_BLOCK:			; (handle, size): resize
		mov	dx, 1000h		; 2BAE
		mov	ax, dx		; 2BB1
		jmp	NODE_MODE_SHIM_SIZED		; 2BB3
HEAP_MODE_SET_BIT5:			; (handle)
		mov	dx, 20h		; 2BB5
		mov	ax, dx		; 2BB8
		jmp	NODE_MODE_SHIM		; 2BBA
HEAP_MODE_CLEAR_BIT5:			; (handle)
		xor	dx, dx		; 2BBC
		mov	ax, 20h		; 2BBE
		jmp	NODE_MODE_SHIM		; 2BC1
HEAP_MODE_SET_BIT13:			; (handle)
		mov	dx, 2000h		; 2BC3
		mov	ax, dx		; 2BC6
		jmp	NODE_MODE_SHIM		; 2BC8
FIX_HEAP_NODE_LOW:			; (handle)
		mov	dx, 8		; 2BCA
		mov	ax, dx		; 2BCD
		jmp	NODE_MODE_SHIM		; 2BCF
FIX_HEAP_NODE_HIGH:			; (handle)
		mov	dx, 10h		; 2BD1
		mov	ax, dx		; 2BD4
		jmp	NODE_MODE_SHIM		; 2BD6
UNFIX_HEAP_NODE:			; (handle): clear 8 and 10h
		xor	dx, dx		; 2BD8
		mov	ax, 18h		; 2BDA
		jmp	NODE_MODE_SHIM		; 2BDD
RESIZE_FIXED_LOW:			; (handle, size)
		mov	dx, 808h		; 2BDF
		mov	ax, dx		; 2BE2
		jmp	NODE_MODE_SHIM_SIZED		; 2BE4
RESIZE_FIXED_HIGH:			; (handle, size)
		mov	dx, 810h		; 2BE6
		mov	ax, dx		; 2BE9
		jmp	NODE_MODE_SHIM_SIZED		; 2BEB
HEAP_MODE_SET_BIT13_FIX_LOW:		; (handle)
		mov	dx, 2008h		; 2BED
		mov	ax, dx		; 2BF0
		jmp	NODE_MODE_SHIM		; 2BF2
HEAP_MODE_SET_BIT6:			; (handle)
		mov	dx, 40h		; 2BF4
		mov	ax, dx		; 2BF7
		jmp	NODE_MODE_SHIM		; 2BF9
HEAP_MODE_SET_BITS56:			; (handle)
		mov	dx, 60h		; 2BFB
		mov	ax, dx		; 2BFE
		jmp	NODE_MODE_SHIM		; 2C00
HEAP_MODE_CLEAR_BIT6:			; (handle)
		xor	dx, dx		; 2C02
		mov	ax, 40h		; 2C04
		jmp	NODE_MODE_SHIM		; 2C07
EMPTY_FAR_STUB:
		retf			; CPP.EXE: empty far stub (2C09, image 3149)
FREE_HANDLE_BLOCK_JUMP:
		jmp	far ptr FREE_HANDLE_BLOCK		; 2C0A

CODE2		ends
		end
