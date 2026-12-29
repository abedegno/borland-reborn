; /* target: CODE_2_RG2BREST */
; /* opts: /ml */
;
; CODE_2:3F88..45D6, hand-written assembly: the overlay manager's EMS and
; extended-memory support (its data in __OVRGROUP's segment, BCC_SEG_46),
; part of the same library as OVRMGR (OVERLAY.LIB-like; BANKINIT calls the
; set-ups in EMSBANK/EXTBANK), the heap's far callback table, and the mode
; stubs into CHANGE_HEAP_NODE_MODE.  The mode-switch stubs are at 4576..45D6.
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
;   3F88  EMM_NAME 'EMMXXXX0'
;   3F91  DETECT_EMS: detect EMS (device, status, version 3.2+, frame,
;         free pages); returns the free page count
;   4043  ALLOCATE_EMS_PAGES(handle, first, pages): handle 0 allocates; saves and
;         restores the page map; 0 = OK
;   40A8  FREE_EMS_HANDLE: free our EMS handle
;   40D2  DETECT_EXTENDED_MEMORY: detect extended memory (286+, not OS/2, machine model
;         byte; XMS 2.0+, else int 15h/88h with VDISK checks at 1M and the
;         int 19h vector); sets start and end, returns the bytes free
;   4282  CLAIM_EXTENDED_MEMORY(base, size): claim it (XMS allocate and lock, or a
;         VDISK header plus an int 19h hook)
;   435A  OVR_RELEASE_EXT_MEMORY: release extended memory
;   43AE  MOVE_EXTENDED_MEMORY: move DI:SI bytes from DX:AX to CX:BX (linear) by
;         XMS function 0Bh or int 15h/87h; carry set on error
;   445B, 445C  EMPTY_FAR_STUB_1/2: empty retf stubs
;   445D  CALLBACK_TABLE_SEG (callback-table segment) and CALLBACK_TABLE_PTR_SEG (CS)
;   4461  CALL_NODE_CALLBACK: calls far table[node->callback_index]
;   447C  REGISTER_FAR_CALLBACK: register a far callback, return its index (up to 64)
;   4547/455E  NODE_MODE_SHIM_SIZED/NODE_MODE_SHIM: into
;         CHANGE_HEAP_NODE_MODE(mode, mask, ptr[, size])
;   4576..45D1  mode stubs (4576 RESIZE_POOL_BLOCK: 1000h; 4592 FIX_HEAP_NODE_LOW: 8)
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

; ---- the program's data segment (DGROUP), bcc's offset (bcc/symbols.tsv) ----
ifdef IDE
HEAP_DEFAULT_OWNER_TAG	equ	8780h	; byte, written as a number as in BC.EXE
else
HEAP_DEFAULT_OWNER_TAG	equ	06C0h	; byte, written as a number as in BCC.EXE
endif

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
EMM_NAME	db	'EMMXXXX0',0		; 3F88: the EMM driver's device name

; ---------------------------------------------------------------------------
; 3F91 DETECT_EMS: far, no arguments.  Looks for an EMM: the EMMXXXX0 device must
; open, be a character device that is ready for output, int 67h must be hooked,
; the EMM must report status 0 and version 3.2 or later.  Saves the page frame
; segment, then asks for the free pages.  Once EMS has been found it only asks
; for the free pages again; once it has been claimed it returns the claimed count.
; Returns the page count in AX, or 0 if there is no usable EMS.  (The 102h bytes
; of locals are not used.)
DETECT_EMS:
		push	bp		; 3F91
		mov	bp, sp		; 3F92
		sub	sp, 102h		; 3F94
		push	ds		; 3F98
		mov	ds, word ptr cs:__OVRGROUP		; 3F99
		push	si		; 3F9E
		push	di		; 3F9F
		test	byte ptr ds:[OVR_EMS_FLAGS], EMS_PRESENT		; 3FA0
		je	@@detect		; 3FA5
		test	byte ptr ds:[OVR_EMS_FLAGS], EMS_CLAIMED		; 3FA7
		jne	@@claimed		; 3FAC
		jmp	@@free_pages		; 3FAE
@@claimed:
		mov	ax, word ptr ds:[OVR_EMS_PAGE_COUNT]		; 3FB1
		jmp	@@done		; 3FB4
@@detect:
		push	ds		; 3FB7: open the EMM device
		push	cs		; 3FB8
		pop	ds		; 3FB9
		mov	dx, offset EMM_NAME		; 3FBA
		mov	ax, 3D00h		; 3FBD
		int	21h		; 3FC0
		pop	ds		; 3FC2
		mov	bx, ax		; 3FC3
		jb	@@no_ems_0		; 3FC5
		mov	ax, 4400h		; 3FC7: IOCTL: device information
		int	21h		; 3FCA
		jb	@@close		; 3FCC
		test	dx, 80h		; 3FCE: a device, not a file
		je	@@close		; 3FD2
		mov	ax, 4407h		; 3FD4: IOCTL: output status
		int	21h		; 3FD7
		jb	@@close		; 3FD9
		push	ax		; 3FDB
		mov	ah, 3Eh		; 3FDC
		int	21h		; 3FDE
		pop	ax		; 3FE0
		cmp	al, 0FFh		; 3FE1: ready
		je	@@device_ok		; 3FE3
@@close:
		mov	ah, 3Eh		; 3FE5
		int	21h		; 3FE7
@@no_ems_0:
		jmp	@@no_ems		; 3FE9
@@device_ok:
		mov	ax, 3567h		; 3FEC: int 67h must be set
		int	21h		; 3FEF
		mov	ax, es		; 3FF1
		or	ax, bx		; 3FF3
		je	@@no_ems_0		; 3FF5
		mov	ah, 40h		; 3FF7: EMS: get status
		int	67h		; 3FF9
		or	ah, ah		; 3FFB
		jne	@@no_ems_0		; 3FFD
		mov	byte ptr ds:[OVR_EMS_FLAGS], EMS_PRESENT		; 3FFF
		mov	ah, 46h		; 4004: EMS: get version
		int	67h		; 4006
		or	ah, ah		; 4008
		jne	@@no_ems_0		; 400A
		cmp	al, 32h		; 400C: 3.2 or later
		jb	@@no_ems_0		; 400E
		mov	byte ptr ds:[OVR_EMS_VERSION], al		; 4010
		mov	ah, 41h		; 4013: EMS: get page frame segment
		int	67h		; 4015
		or	ah, ah		; 4017
		jne	@@no_ems_0		; 4019
		mov	word ptr ds:[OVR_EMS_FRAME_SEG], bx		; 401B
@@free_pages:
		mov	ah, 42h		; 401F: EMS: get page counts
		int	67h		; 4021
		or	ah, ah		; 4023
		jne	@@no_ems		; 4025
		mov	word ptr ds:[OVR_EMS_PAGE_COUNT], bx		; 4027: unallocated pages
		mov	word ptr ds:[OVR_EMS_HANDLE], 0FFFFh		; 402B
		mov	ax, bx		; 4031
		jmp	short @@done		; 4033
@@no_ems:
		xor	ax, ax		; 4035
		mov	byte ptr ds:[OVR_EMS_FLAGS], 0		; 4037
@@done:
		pop	di		; 403C
		pop	si		; 403D
		pop	ds		; 403E
		mov	sp, bp		; 403F
		pop	bp		; 4041
		retf		; 4042

; ---------------------------------------------------------------------------
; 4043 ALLOCATE_EMS_PAGES(handle, first, pages): far pascal.  Claims EMS for the
; heap, once: pages from logical page first of handle, or of a new handle of that
; many pages when handle is 0.  Saves the page map (function 47h) and restores it
; (48h).  Returns 0 if done (or already claimed), the EMM's error code (in AH and
; AL), or -1 if there is no EMS or the calls failed.
ALLOCATE_EMS_PAGES:
		push	bp		; 4043
		mov	bp, sp		; 4044
		push	ds		; 4046
		mov	ds, word ptr cs:__OVRGROUP		; 4047
		test	byte ptr ds:[OVR_EMS_FLAGS], EMS_PRESENT		; 404C
		jne	@@present		; 4051
		jmp	@@fail		; 4053
@@present:
		test	byte ptr ds:[OVR_EMS_FLAGS], EMS_CLAIMED		; 4056
		je	@@claim		; 405B
		xor	ax, ax		; 405D
		jmp	@@done		; 405F
@@claim:
		or	byte ptr ds:[OVR_EMS_FLAGS], EMS_CLAIMED		; 4062
		mov	ax, word ptr [bp+8]		; 4067: first
		mov	word ptr ds:[OVR_EMS_FIRST_PAGE], ax		; 406A
		mov	bx, word ptr [bp+6]		; 406D: pages
		mov	word ptr ds:[OVR_EMS_PAGE_COUNT], bx		; 4070
		mov	dx, word ptr [bp+0Ah]		; 4074: handle
		or	dx, dx		; 4077
		jne	@@have_handle		; 4079
		mov	ah, 43h		; 407B: EMS: allocate BX pages
		int	67h		; 407D
		or	ah, ah		; 407F
		jne	@@fail		; 4081
		or	byte ptr ds:[OVR_EMS_FLAGS], EMS_OWN_HANDLE		; 4083
@@have_handle:
		mov	word ptr ds:[OVR_EMS_HANDLE], dx		; 4088
		mov	ah, 47h		; 408C: EMS: save page map
		int	67h		; 408E
		or	ah, ah		; 4090
		jne	@@fail		; 4092
		mov	dx, word ptr ds:[OVR_EMS_HANDLE]		; 4094
		mov	ah, 48h		; 4098: EMS: restore page map
		int	67h		; 409A
		mov	al, ah		; 409C
		jmp	short @@done		; 409E
@@fail:
		mov	ax, 0FFFFh		; 40A0
@@done:
		pop	ds		; 40A3
		pop	bp		; 40A4
		retf	6		; 40A5

; ---------------------------------------------------------------------------
; 40A8 FREE_EMS_HANDLE: far, no arguments.  Frees the EMS handle if
; ALLOCATE_EMS_PAGES allocated it, and forgets EMS.
FREE_EMS_HANDLE:
		push	bp		; 40A8
		mov	bp, sp		; 40A9
		push	ds		; 40AB
		mov	ds, word ptr cs:__OVRGROUP		; 40AC
		test	byte ptr ds:[OVR_EMS_FLAGS], EMS_OWN_HANDLE		; 40B1
		je	@@done		; 40B6
		mov	dx, word ptr ds:[OVR_EMS_HANDLE]		; 40B8
ifdef IDE
		cmp	dx, -1
		je	@@done
else
		or	dx, dx		; 40BC
		js	@@done		; 40BE
endif
		mov	ah, 45h		; 40C0: EMS: deallocate pages
		int	67h		; 40C2
		mov	word ptr ds:[OVR_EMS_HANDLE], 0FFFFh		; 40C4
		mov	byte ptr ds:[OVR_EMS_FLAGS], 0		; 40CA
@@done:
		pop	ds		; 40CF
		pop	bp		; 40D0
		retf		; 40D1

; ---------------------------------------------------------------------------
; 40D2 DETECT_EXTENDED_MEMORY: far, no arguments.  Finds the extended memory the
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
		push	bp		; 40D2
		mov	bp, sp		; 40D3
		sub	sp, 22h		; 40D5: [bp-22h] DOS version, [bp-20h] boot record
		push	ds		; 40D8
		mov	ds, word ptr cs:__OVRGROUP		; 40D9
		push	si		; 40DE
		push	di		; 40DF
		test	byte ptr ds:[OVR_EXT_FLAGS], EXT_PRESENT		; 40E0
		je	@@first_time		; 40E5
		test	byte ptr ds:[OVR_EXT_FLAGS], EXT_CLAIMED		; 40E7
		je	@@detect		; 40EC
		jmp	@@result		; 40EE
@@first_time:
		mov	byte ptr ds:[OVR_EXT_FLAGS], EXT_PRESENT		; 40F1
@@detect:
		mov	word ptr ds:[OVR_EXT_MEMORY_START], 0		; 40F6: start = end = 1M
		mov	word ptr ds:[OVR_EXT_MEMORY_START+2], 10h		; 40FC
		mov	word ptr ds:[OVR_EXT_MEMORY_END], 0		; 4102
		mov	word ptr ds:[OVR_EXT_MEMORY_END+2], 10h		; 4108
		push	sp		; 410E: an 8086 pushes SP after decrementing it,
		pop	ax		; 410F: a 286 or later the value before
		cmp	ax, sp		; 4110
		jne	@@none_0		; 4112
		mov	ah, 30h		; 4114: DOS version
		int	21h		; 4116
		cmp	al, 0Ah		; 4118: 10 or more is OS/2
		jb	@@dos_ok		; 411A
@@none_0:
		jmp	@@none		; 411C
@@dos_ok:
		xchg	al, ah		; 411F: AH major, AL minor
		mov	word ptr [bp-22h], ax		; 4121
		mov	ax, 0F000h		; 4124: the BIOS machine model byte at F000:FFFE
		mov	es, ax		; 4127
		mov	al, byte ptr es:[0FFFEh]		; 4129
		cmp	al, 0FCh		; 412D: FDh..FFh: PCjr, XT, PC
		ja	@@none_0		; 412F
		cmp	al, 0FBh		; 4131: a later XT
		je	@@none_0		; 4133
		cmp	al, 0F9h		; 4135: the Convertible
		je	@@none_0		; 4137
		cmp	word ptr [bp-22h], 31h		; 4139: true for any DOS: the major
		jae	@@try_xms		; 413D: version is in the high byte
@@int15_0:
		jmp	@@int15		; 413F
@@try_xms:
		mov	ax, 4300h		; 4142: XMS: driver installed?
		int	2Fh		; 4145
		cmp	al, 80h		; 4147
		jne	@@int15_0		; 4149
		mov	ax, 4310h		; 414B: XMS: driver entry point in ES:BX
		int	2Fh		; 414E
		mov	word ptr ds:[OVR_XMS_DRIVER], bx		; 4150
		mov	word ptr ds:[OVR_XMS_DRIVER+2], es		; 4154
		xor	ax, ax		; 4158: XMS: version, 2.0 or later
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 415A
		cmp	ah, 2		; 415E
		jb	@@int15		; 4161
		mov	ah, 8		; 4163: XMS: largest free block, KB
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 4165
		or	ax, ax		; 4169
		je	@@result_0		; 416B
		mov	si, ax		; 416D
		xchg	dx, ax		; 416F
		mov	ah, 9		; 4170: XMS: allocate DX KB
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 4172
		or	ax, ax		; 4176
		je	@@result_0		; 4178
		mov	word ptr ds:[OVR_XMS_HANDLE], dx		; 417A
		mov	ah, 0Ch		; 417E: XMS: lock, DX:BX = address
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 4180
		or	ax, ax		; 4184
		je	@@free_block		; 4186
		mov	word ptr ds:[OVR_EXT_MEMORY_START], bx		; 4188
		mov	word ptr ds:[OVR_EXT_MEMORY_START+2], dx		; 418C
		mov	ax, 400h		; 4190: end = start + SI KB
		mul	si		; 4193
		add	ax, word ptr ds:[OVR_EXT_MEMORY_START]		; 4195
		adc	dx, word ptr ds:[OVR_EXT_MEMORY_START+2]		; 4199
		mov	word ptr ds:[OVR_EXT_MEMORY_END], ax		; 419D
		mov	word ptr ds:[OVR_EXT_MEMORY_END+2], dx		; 41A0
@@free_block:
		mov	ah, 0Dh		; 41A4: XMS: unlock
		mov	dx, word ptr ds:[OVR_XMS_HANDLE]		; 41A6
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 41AA
		mov	ah, 0Ah		; 41AE: XMS: free
		mov	dx, word ptr ds:[OVR_XMS_HANDLE]		; 41B0
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 41B4
		mov	word ptr ds:[OVR_XMS_HANDLE], 0		; 41B8
@@result_0:
		jmp	@@result		; 41BE
@@int15:
		mov	ah, 88h		; 41C1: int 15h: KB above 1M
		int	15h		; 41C3
		or	ax, ax		; 41C5
		jne	@@have_int15		; 41C7
@@none_1:
		jmp	@@none		; 41C9
@@have_int15:
		mov	dx, 400h		; 41CC: end = 1M + AX KB
		mul	dx		; 41CF
		add	dl, 10h		; 41D1
		mov	word ptr ds:[OVR_EXT_MEMORY_END], ax		; 41D4
		mov	word ptr ds:[OVR_EXT_MEMORY_END+2], dx		; 41D7
		mov	cx, word ptr ds:[OVR_XMS_DRIVER]		; 41DB
		or	cx, word ptr ds:[OVR_XMS_DRIVER+2]		; 41DF
		jcxz	@@read_boot_record		; 41E3
		mov	byte ptr ds:[OVR_EXT_MEMORY_START+2], 11h		; 41E5: an XMS driver: start
		mov	word ptr ds:[OVR_EXT_MEMORY_START], 0		; 41EA: past the HMA, 110000h
@@read_boot_record:
		mov	ax, ss		; 41F0: CX:BX = linear ss:bp-20h
		mov	dx, 10h		; 41F2
		mul	dx		; 41F5
		nosmart
		lea	bx, [bp+VDISK_BOOT_BUFFER]		; 41F7
		smart
		xor	cx, cx		; 41FA
		add	bx, ax		; 41FC
		adc	cx, dx		; 41FE
		mov	ax, 0		; 4200: DX:AX = 100000h
		mov	dx, 10h		; 4203
		mov	si, 20h		; 4206: DI:SI = 20h bytes
		xor	di, di		; 4209
		call	MOVE_EXTENDED_MEMORY		; 420B
		jb	@@none_1		; 420E
		nosmart
		lea	di, [bp+VDISK_BOOT_OEM_NAME]		; 4210: a VDISK boot record at 1M?
		smart
		push	ss		; 4213
		pop	es		; 4214
		nosmart
		lea	si, ds:[OVR_VDISK_NAME]		; 4215
		smart
		mov	cx, 5		; 4219
		cld		; 421C
		repe cmpsb		; 421D
		jne	@@check_int19		; 421F
		mov	ax, word ptr [bp+VDISK_BOOT_SECTOR_SIZE]		; 4221: start = 1M + its size
		mul	word ptr [bp+VDISK_BOOT_SECTORS]		; 4224
		add	dl, 10h		; 4227
		mov	word ptr ds:[OVR_EXT_MEMORY_START], ax		; 422A
		mov	byte ptr ds:[OVR_EXT_MEMORY_START+2], dl		; 422D
@@check_int19:
		xor	ax, ax		; 4231: a VDISK device header where int 19h points?
		mov	es, ax		; 4233
		mov	es, word ptr es:[19h*4+2]		; 4235
		mov	di, VDISK_DEVICE_NAME		; 423A
		nosmart
		lea	si, ds:[OVR_VDISK_NAME]		; 423D
		smart
		mov	cx, 5		; 4241
		cld		; 4244
		repe cmpsb		; 4245
		jne	@@result		; 4247
		mov	ax, word ptr es:[VDISK_MEMORY_END]		; 4249: its end, 3 bytes
		mov	dl, byte ptr es:[VDISK_MEMORY_END+2]		; 424D
		cmp	dl, byte ptr ds:[OVR_EXT_MEMORY_START+2]		; 4252: above our start?
		jb	@@result		; 4256
		ja	@@raise_start		; 4258
		cmp	ax, word ptr ds:[OVR_EXT_MEMORY_START]		; 425A
		jbe	@@result		; 425E
@@raise_start:
		mov	word ptr ds:[OVR_EXT_MEMORY_START], ax		; 4260
		mov	byte ptr ds:[OVR_EXT_MEMORY_START+2], dl		; 4263
@@result:
		mov	ax, word ptr ds:[OVR_EXT_MEMORY_END]		; 4267: end - start
		mov	dx, word ptr ds:[OVR_EXT_MEMORY_END+2]		; 426A
		sub	ax, word ptr ds:[OVR_EXT_MEMORY_START]		; 426E
		sbb	dx, word ptr ds:[OVR_EXT_MEMORY_START+2]		; 4272
		jmp	short @@done		; 4276
@@none:
		xor	ax, ax		; 4278
		cwd		; 427A
@@done:
		pop	di		; 427B
		pop	si		; 427C
		pop	ds		; 427D
		mov	sp, bp		; 427E
		pop	bp		; 4280
		retf		; 4281

; ---------------------------------------------------------------------------
; 4282 CLAIM_EXTENDED_MEMORY(base, size): far pascal, longs.  With an XMS driver
; it allocates size bytes (rounded up to KB) and locks them; else it claims memory
; from base the VDISK way: hooks the int 19h vector to the fake VDISK header
; (BCC_SEG_50) and writes the claimed range into it, so later programs that look
; for VDISK leave it alone.  Sets OVR_EXT_MEMORY_START and END.  Returns 0 (also
; if already claimed), or -1 on failure or before DETECT_EXTENDED_MEMORY.
CLAIM_EXTENDED_MEMORY:
		push	bp		; 4282
		mov	bp, sp		; 4283
		push	ds		; 4285
		mov	ds, word ptr cs:__OVRGROUP		; 4286
		push	si		; 428B
		push	di		; 428C
		test	byte ptr ds:[OVR_EXT_FLAGS], EXT_PRESENT		; 428D
		jne	@@present		; 4292
		jmp	@@fail		; 4294
@@present:
		test	byte ptr ds:[OVR_EXT_FLAGS], EXT_CLAIMED		; 4297
		je	@@claim		; 429C
		xor	ax, ax		; 429E
		jmp	@@done		; 42A0
@@claim:
		or	byte ptr ds:[OVR_EXT_FLAGS], EXT_CLAIMED		; 42A3
		mov	ax, word ptr [bp+0Ah]		; 42A8: DX:AX = base
		mov	dx, word ptr [bp+0Ch]		; 42AB
		mov	si, word ptr [bp+6]		; 42AE: DI:SI = size
		mov	di, word ptr [bp+8]		; 42B1
		mov	bx, word ptr ds:[OVR_XMS_DRIVER]		; 42B4
		or	bx, word ptr ds:[OVR_XMS_DRIVER+2]		; 42B8
		je	@@vdisk		; 42BC
		mov	ax, si		; 42BE: KB, rounded up
		mov	dx, di		; 42C0
		add	ax, 3FFh		; 42C2
		adc	dx, 0		; 42C5
		mov	bx, 400h		; 42C8
		div	bx		; 42CB
		xchg	dx, ax		; 42CD
		mov	ah, 9		; 42CE: XMS: allocate DX KB
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 42D0
		or	ax, ax		; 42D4
		je	@@fail_0		; 42D6
		mov	word ptr ds:[OVR_XMS_HANDLE], dx		; 42D8
		mov	ah, 0Ch		; 42DC: XMS: lock, DX:BX = address
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 42DE
		or	ax, ax		; 42E2
		je	@@fail_0		; 42E4
		mov	word ptr ds:[OVR_EXT_MEMORY_START], bx		; 42E6
		mov	word ptr ds:[OVR_EXT_MEMORY_START+2], dx		; 42EA
		mov	word ptr ds:[OVR_XMS_BASE], bx		; 42EE
		mov	word ptr ds:[OVR_XMS_BASE+2], dx		; 42F2
		mov	ax, bx		; 42F6
		add	ax, si		; 42F8
		adc	dx, di		; 42FA
		jmp	short @@set_end		; 42FC
@@fail_0:
		jmp	@@fail		; 42FE
@@vdisk:
		mov	word ptr ds:[OVR_EXT_MEMORY_START], ax		; 4301
		mov	word ptr ds:[OVR_EXT_MEMORY_START+2], dx		; 4304
		xor	bx, bx		; 4308: ES = segment 0, the vectors
		mov	es, bx		; 430A
		push	ds		; 430C
		mov	bx,seg BCC_SEG_50		; 430D
		mov	ds, bx		; 4310
		mov	bx, word ptr es:[19h*4]		; 4312: save int 19h
		mov	word ptr ds:[VDISK_SAVED_INT19], bx		; 4317
		mov	bx, word ptr es:[19h*4+2]		; 431B
		mov	word ptr ds:[VDISK_SAVED_INT19+2], bx		; 4320
		mov	word ptr es:[19h*4], VDISK_INT19_HANDLER		; 4324: point it at the
		mov	word ptr es:[19h*4+2],seg BCC_SEG_50		; 432B: VDISK header
		mov	word ptr ds:[VDISK_FREE_START], ax		; 4332: the header's start of free memory
		mov	byte ptr ds:[VDISK_FREE_START+2], dl		; 4335
		add	ax, si		; 4339
		adc	dx, di		; 433B
		mov	word ptr ds:[VDISK_MEMORY_END], ax		; 433D: and its end
		mov	byte ptr ds:[VDISK_MEMORY_END+2], dl		; 4340
		pop	ds		; 4344
@@set_end:
		mov	word ptr ds:[OVR_EXT_MEMORY_END], ax		; 4345
		mov	word ptr ds:[OVR_EXT_MEMORY_END+2], dx		; 4348
		xor	ax, ax		; 434C
		jmp	short @@done		; 434E
@@fail:
		mov	ax, 0FFFFh		; 4350
@@done:
		pop	di		; 4353
		pop	si		; 4354
		pop	ds		; 4355
		pop	bp		; 4356
		retf	8		; 4357

; ---------------------------------------------------------------------------
; 435A OVR_RELEASE_EXT_MEMORY: far, no arguments.  Unlocks and frees the XMS
; block, or puts the int 19h vector back if it still points at the VDISK header.
OVR_RELEASE_EXT_MEMORY:
		push	bp		; 435A
		mov	bp, sp		; 435B
		push	ds		; 435D
		mov	ds, word ptr cs:__OVRGROUP		; 435E
		cmp	byte ptr ds:[OVR_EXT_FLAGS], 0		; 4363
		je	@@done		; 4368
		cmp	word ptr ds:[OVR_XMS_HANDLE], 0		; 436A
		je	@@vdisk		; 436F
		mov	ah, 0Dh		; 4371: XMS: unlock
		mov	dx, word ptr ds:[OVR_XMS_HANDLE]		; 4373
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 4377
		mov	ah, 0Ah		; 437B: XMS: free
		mov	dx, word ptr ds:[OVR_XMS_HANDLE]		; 437D
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 4381
		jmp	short @@done		; 4385
@@vdisk:
		xor	ax, ax		; 4387
		mov	es, ax		; 4389
		mov	ax, word ptr es:[19h*4+2]		; 438B
		cmp	ax,seg BCC_SEG_50		; 438F
		jne	@@done		; 4392
		push	ds		; 4394
		mov	ds, ax		; 4395
		mov	ax, word ptr ds:[VDISK_SAVED_INT19]		; 4397: the saved int 19h
		mov	word ptr es:[19h*4], ax		; 439A
		mov	ax, word ptr ds:[VDISK_SAVED_INT19+2]		; 439E
		mov	word ptr es:[19h*4+2], ax		; 43A1
		pop	ds		; 43A5
		mov	byte ptr ds:[OVR_EXT_FLAGS], 0		; 43A6
@@done:
		pop	ds		; 43AB
		pop	bp		; 43AC
		retf		; 43AD

; ---------------------------------------------------------------------------
; 43AE MOVE_EXTENDED_MEMORY: near, register arguments.  Block move: DI:SI bytes
; (rounded up to even) from linear DX:AX to linear CX:BX.  Uses XMS function 0Bh
; when there is an XMS block (addresses under 1M as segment:offset), else int 15h
; function 87h.  Returns AX = 0, or carry set and AX = -1 on error.
MOVE_EXTENDED_MEMORY:
		push	ds		; 43AE
		push	es		; 43AF
		add	si, 1		; 43B0
		adc	di, 0		; 43B3
		and	si, 0FFFEh		; 43B6
		cld		; 43B9
		mov	ds, word ptr cs:__OVRGROUP		; 43BA
		cmp	word ptr ds:[OVR_XMS_HANDLE], 0		; 43BF
		je	@@int15		; 43C4
		mov	word ptr ds:[XMS_MOVE_LENGTH], si		; 43C6
		mov	word ptr ds:[XMS_MOVE_LENGTH+2], di		; 43CA
		cmp	dl, 10h		; 43CE: source at 1M or above:
		jb	@@source_low		; 43D1
		mov	si, word ptr ds:[OVR_XMS_HANDLE]		; 43D3: an offset in our block
		mov	word ptr ds:[XMS_MOVE_SRC_HANDLE], si		; 43D7
		sub	ax, word ptr ds:[OVR_XMS_BASE]		; 43DB
		sbb	dx, word ptr ds:[OVR_XMS_BASE+2]		; 43DF
		jmp	@@source_set		; 43E3
@@source_low:
		mov	word ptr ds:[XMS_MOVE_SRC_HANDLE], 0		; 43E6: segment:offset,
		ror	dx, 4		; 43EC: bits 16..19 become the segment's top
@@source_set:
		mov	word ptr ds:[XMS_MOVE_SRC_OFFSET], ax		; 43EF
		mov	word ptr ds:[XMS_MOVE_SRC_OFFSET+2], dx		; 43F2
		cmp	cl, 10h		; 43F6: the same for the destination
		jb	@@dest_low		; 43F9
		mov	si, word ptr ds:[OVR_XMS_HANDLE]		; 43FB
		mov	word ptr ds:[XMS_MOVE_DST_HANDLE], si		; 43FF
		sub	bx, word ptr ds:[OVR_XMS_BASE]		; 4403
		sbb	cx, word ptr ds:[OVR_XMS_BASE+2]		; 4407
		jmp	@@dest_set		; 440B
@@dest_low:
		mov	word ptr ds:[XMS_MOVE_DST_HANDLE], 0		; 440E
		ror	cx, 4		; 4414
@@dest_set:
		mov	word ptr ds:[XMS_MOVE_DST_OFFSET], bx		; 4417
		mov	word ptr ds:[XMS_MOVE_DST_OFFSET+2], cx		; 441B
		mov	ah, 0Bh		; 441F: XMS: move
		nosmart
		lea	si, ds:[XMS_MOVE_LENGTH]		; 4421
		smart
		call	dword ptr ds:[OVR_XMS_DRIVER]		; 4425
		or	ax, ax		; 4429
		jne	@@ok		; 442B
		stc		; 442D
		jmp	short @@error		; 442E
@@int15:
		shr	di, 1		; 4430: words
		rcr	si, 1		; 4432
		mov	word ptr ds:[GDT_SOURCE_BASE], ax		; 4434
		mov	byte ptr ds:[GDT_SOURCE_BASE_HI], dl		; 4437
		mov	word ptr ds:[GDT_DEST_BASE], bx		; 443B
		mov	byte ptr ds:[GDT_DEST_BASE_HI], cl		; 443F
		mov	cx, si		; 4443
		nosmart
		lea	si, ds:[XMS_MOVE_LENGTH]		; 4445: ES:SI = the GDT
		smart
		push	ds		; 4449
		pop	es		; 444A
		mov	ah, 87h		; 444B: int 15h: move extended memory
		int	15h		; 444D
		jae	@@ok		; 444F
@@error:
		sbb	ax, ax		; 4451
		stc		; 4453
		jmp	short @@done		; 4454
@@ok:
		xor	ax, ax		; 4456
@@done:
		pop	es		; 4458
		pop	ds		; 4459
		ret		; 445A

; 445B: two empty far routines (names from the ports).
EMPTY_FAR_STUB_1:
		retf		; 445B: empty far stub
EMPTY_FAR_STUB_2:
		retf		; 445C: empty far stub
CALLBACK_TABLE_SEG	dw	0		; 445D: segment of the callback table (REGISTER_FAR_CALLBACK),
					; set by POOL_INIT through the far pointer below
CALLBACK_TABLE_PTR_SEG	dw	0		; 445F: CS, stored at start-up (HEAPMAIN 332C), so
					; cs:445D can be passed as a far pointer

; ---------------------------------------------------------------------------
; 4461 CALL_NODE_CALLBACK(node, ...): near.  Takes its own return address off and
; puts it in place of the node argument, the word 8 bytes up, then calls far the
; callback that the node's byte at 12h numbers, leaving the other arguments for
; it.  The callback's own return then goes back to our caller.
CALL_NODE_CALLBACK:
		pop	ax		; 4461
		mov	bx, sp		; 4462
		xchg	word ptr ss:[bx+8], ax		; 4464: AX = node
		mov	bx, ax		; 4468
		mov	bl, byte ptr [bx+12h]		; 446A: the node's callback number
		xor	bh, bh		; 446D
		shl	bx, 1		; 446F
		shl	bx, 1		; 4471
		mov	es, word ptr cs:CALLBACK_TABLE_SEG		; 4473
		call	dword ptr es:[bx]		; 4478
		ret		; 447B

; ---------------------------------------------------------------------------
; 447C REGISTER_FAR_CALLBACK(info): near pascal, info a far pointer.  Returns the
; callback's number in the table, adding it if it is not there: the table starts
; with 16 bytes (POOL_INIT on first use) and grows 16 bytes at a time
; (CHANGE_HEAP_NODE_MODE, resize) up to 256 bytes.  Entry 0 is never used: the
; first one added is 1.  Returns 0 if the table could not be made or is full.
REGISTER_FAR_CALLBACK:
		push	bp		; 447C
		mov	bp, sp		; 447D
		push	ds		; 447F
		mov	ds, word ptr cs:__OVRGROUP		; 4480
		mov	cx, word ptr cs:CALLBACK_TABLE_SEG		; 4485
		jcxz	@@new_table		; 448A
		mov	es, cx		; 448C
		mov	ax, word ptr [bp+4]		; 448E: DX:AX = info
		mov	dx, word ptr [bp+6]		; 4491
		mov	cx, word ptr ds:[OVR_CALLBACK_USED]		; 4494
		shr	cx, 1		; 4498
		shr	cx, 1		; 449A
		xor	bx, bx		; 449C
@@search:
		cmp	word ptr es:[bx+2], dx		; 449E
		jne	@@next		; 44A2
		cmp	word ptr es:[bx], ax		; 44A4
		je	@@found		; 44A7
@@next:
		add	bx, 4		; 44A9
		loop	@@search		; 44AC
		mov	bx, word ptr ds:[OVR_CALLBACK_USED]		; 44AE
		cmp	bx, word ptr ds:[OVR_CALLBACK_CAPACITY]		; 44B2
		jb	@@add		; 44B6
		cmp	bx, 100h		; 44B8
		jb	@@grow		; 44BC
		xor	bx, bx		; 44BE: full
		jmp	@@return		; 44C0
@@grow:
		mov	ax, 1000h		; 44C3: mode and mask: resize
		push	ax		; 44C6
		push	ax		; 44C7
		push	word ptr cs:CALLBACK_TABLE_PTR_SEG		; 44C8
		mov	ax, offset CALLBACK_TABLE_SEG		; 44CD
		push	ax		; 44D0
		add	bx, 10h		; 44D1
		push	bx		; 44D4
		call	far ptr CHANGE_HEAP_NODE_MODE		; 44D5
		xor	bx, bx		; 44DA
		or	ax, ax		; 44DC
		jne	@@return		; 44DE
@@add:
		mov	es, word ptr cs:CALLBACK_TABLE_SEG		; 44E0
		mov	bx, word ptr ds:[OVR_CALLBACK_USED]		; 44E5
		mov	ax, word ptr [bp+4]		; 44E9
		mov	word ptr es:[bx], ax		; 44EC
		mov	ax, word ptr [bp+6]		; 44EF
		mov	word ptr es:[bx+2], ax		; 44F2
		add	word ptr ds:[OVR_CALLBACK_USED], 4		; 44F6
@@found:
		shr	bx, 1		; 44FB
		shr	bx, 1		; 44FD
@@return:
		mov	ax, bx		; 44FF
		pop	ds		; 4501
		pop	bp		; 4502
		ret	4		; 4503
@@new_table:
		mov	es, word ptr cs:HEAP_PROGRAM_DS		; 4506: with no default owner tag
		mov	al, byte ptr es:[HEAP_DEFAULT_OWNER_TAG]		; 450B
		push	ax		; 450F
		mov	byte ptr es:[HEAP_DEFAULT_OWNER_TAG], 0		; 4510
		push	word ptr cs:CALLBACK_TABLE_PTR_SEG		; 4516
		mov	ax, offset CALLBACK_TABLE_SEG		; 451B
		push	ax		; 451E
		mov	ax, 10h		; 451F
		push	ax		; 4522
		call	far ptr POOL_INIT		; 4523
		mov	es, word ptr cs:HEAP_PROGRAM_DS		; 4528
		pop	bx		; 452D
		mov	byte ptr es:[HEAP_DEFAULT_OWNER_TAG], bl		; 452E
		xor	bx, bx		; 4533
		or	ax, ax		; 4535
		jne	@@return		; 4537
		mov	word ptr ds:[OVR_CALLBACK_CAPACITY], 10h		; 4539
		mov	word ptr ds:[OVR_CALLBACK_USED], 4		; 453F: skip entry 0
		jmp	@@add		; 4545

; ---------------------------------------------------------------------------
; 4547 NODE_MODE_SHIM_SIZED, 455E NODE_MODE_SHIM: jumped to by the mode stubs
; below with DX = mode and AX = mask.  The stub was called far with (handle, size)
; or (handle) on the stack, pascal; the shim rebuilds the frame as
; CHANGE_HEAP_NODE_MODE(mode, mask, handle, size), size 0 for the short form, and
; jumps there, so it returns straight to the stub's caller.
NODE_MODE_SHIM_SIZED:
		mov	bx, sp		; 4547
		xchg	word ptr ss:[bx+8], dx		; 4549: mode for the handle's segment
		xchg	word ptr ss:[bx+6], ax		; 454D: mask for its offset
		pop	bx		; 4551: the return address
		pop	es		; 4552
		pop	cx		; 4553: size
		push	dx		; 4554
		push	ax		; 4555
		push	cx		; 4556
		push	es		; 4557
		push	bx		; 4558
		jmp	far ptr CHANGE_HEAP_NODE_MODE		; 4559
NODE_MODE_SHIM:
		mov	bx, sp		; 455E
		xchg	word ptr ss:[bx+6], dx		; 4560
		xchg	word ptr ss:[bx+4], ax		; 4564
		pop	bx		; 4568
		pop	es		; 4569
		push	dx		; 456A
		push	ax		; 456B
		xor	cx, cx		; 456C: size 0
		push	cx		; 456E
		push	es		; 456F
		push	bx		; 4570
		jmp	far ptr CHANGE_HEAP_NODE_MODE		; 4571

; ---------------------------------------------------------------------------
; 4576..45D1: far entries, each CHANGE_HEAP_NODE_MODE with one mode and mask.
; Mode bits are set where they are in mask; the ones in mask but not in mode are
; cleared.  1000h resizes, 8 and 10h fix the block at the low or high end.  Only
; RESIZE_POOL_BLOCK and FIX_HEAP_NODE_LOW are public here; the other names are
; BCCX's (bccx/OVREXMEM.ASM) and are local labels.
RESIZE_POOL_BLOCK:			; (handle, size): resize
		mov	dx, 1000h		; 4576
		mov	ax, dx		; 4579
		jmp	NODE_MODE_SHIM_SIZED		; 457B
HEAP_MODE_SET_BIT5:			; (handle)
		mov	dx, 20h		; 457D
		mov	ax, dx		; 4580
		jmp	NODE_MODE_SHIM		; 4582
HEAP_MODE_CLEAR_BIT5:			; (handle)
		xor	dx, dx		; 4584
		mov	ax, 20h		; 4586
		jmp	NODE_MODE_SHIM		; 4589
HEAP_MODE_SET_BIT13:			; (handle)
		mov	dx, 2000h		; 458B
		mov	ax, dx		; 458E
		jmp	NODE_MODE_SHIM		; 4590
FIX_HEAP_NODE_LOW:			; (handle)
		mov	dx, 8		; 4592
		mov	ax, dx		; 4595
		jmp	NODE_MODE_SHIM		; 4597
FIX_HEAP_NODE_HIGH:			; (handle)
		mov	dx, 10h		; 4599
		mov	ax, dx		; 459C
		jmp	NODE_MODE_SHIM		; 459E
UNFIX_HEAP_NODE:			; (handle): clear 8 and 10h
		xor	dx, dx		; 45A0
		mov	ax, 18h		; 45A2
		jmp	NODE_MODE_SHIM		; 45A5
RESIZE_FIXED_LOW:			; (handle, size)
		mov	dx, 808h		; 45A7
		mov	ax, dx		; 45AA
		jmp	NODE_MODE_SHIM_SIZED		; 45AC
RESIZE_FIXED_HIGH:			; (handle, size)
		mov	dx, 810h		; 45AE
		mov	ax, dx		; 45B1
		jmp	NODE_MODE_SHIM_SIZED		; 45B3
HEAP_MODE_SET_BIT13_FIX_LOW:		; (handle)
		mov	dx, 2008h		; 45B5
		mov	ax, dx		; 45B8
		jmp	NODE_MODE_SHIM		; 45BA
HEAP_MODE_SET_BIT6:			; (handle)
		mov	dx, 40h		; 45BC
		mov	ax, dx		; 45BF
		jmp	NODE_MODE_SHIM		; 45C1
HEAP_MODE_SET_BITS5_6:			; (handle)
		mov	dx, 60h		; 45C3
		mov	ax, dx		; 45C6
		jmp	NODE_MODE_SHIM		; 45C8
HEAP_MODE_CLEAR_BIT6:			; (handle)
		xor	dx, dx		; 45CA
		mov	ax, 40h		; 45CC
		jmp	NODE_MODE_SHIM		; 45CF
FREE_HANDLE_BLOCK_JUMP:
		jmp	far ptr FREE_HANDLE_BLOCK		; 45D1

CODE2		ends
		end
