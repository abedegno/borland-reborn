; OVRDATA.INC: names for the data BCCX's overlay manager works on (OVREXMEM.ASM, OVRMGR.ASM).
;
; BCCX.OVY's overlay manager is bcc's (../../../../bcc/src/overlay/OVRMGR.ASM, OVREXMEM.ASM)
; rebuilt for protected mode.  Its data lives in __OVRGROUP's segment (bcc's BCC_SEG_46,
; here selector 317h, image 0B3F0h, assembled in OVRDATA.ASM).  The code reaches it as DS
; after "mov ds, word ptr cs:__OVRGROUP".  BCCX's copy is laid out like bcc's up to 29h;
; from bcc's 2Ah on everything sits 90h bytes higher (bcc 33h is BCCX 0C3h, bcc 120h is
; BCCX 1B0h).
;
; With /dBCX this is the same manager in BCX.OVY, the protected-mode IDE: more segments, a longer segment
; table and other places in DGROUP.
;
; BCCX's selectors are numbers here: the .OVY has no relocations, and tools/bccx_link.py, which
; lays out its image, does not make any for them.  For BCX.OVY they are segments: TLINK relocates
; them, and the conversion to the YO format writes the selector of each segment.

; ---- selectors (bccx_ovy.py's descriptor table) ----
ifdef BCX
F00940		segment byte public 'CODE'	; the resident code
F00940		ends
_OVRDATA_	segment para public 'OVRINFO'	; the manager's data
_OVRDATA_	ends
_STUB_		segment para public 'OVRINFO'	; laid out like an overlay's header: the head of the list
_STUB_		ends
_VDISKSEG_	segment para public 'OVRINFO'	; the fake VDISK header
_VDISKSEG_	ends
_EXEINFO_	segment para public 'OVRINFO'	; TLINK's segment table
_EXEINFO_	ends
_DATA		segment word public 'DATA'
_DATA		ends
DGROUP		group	_DATA
RESIDENT_CODE_SEL	equ	<seg F00940>
OVRGROUP_SEL		equ	<seg _OVRDATA_>
OVR_LIST_SEL		equ	<seg _STUB_>
VDISK_HEADER_SEL	equ	<seg _VDISKSEG_>
SEGTABLE_SEL		equ	<seg _EXEINFO_>
DGROUP_SEL		equ	<seg DGROUP>
SEGTABLE_OVR_NAME	equ	0C38h
else
RESIDENT_CODE_SEL	equ	003Fh	; the resident code (F00940..), image base 0940h
OVRGROUP_SEL		equ	0317h	; __OVRGROUP's data (bcc's BCC_SEG_46)
OVR_LIST_SEL		equ	0327h	; bcc's BCC_SEG_47: its OVH_NEXT word heads the list
					; of overlay headers
VDISK_HEADER_SEL	equ	0367h	; bcc's BCC_SEG_50: the fake VDISK header
SEGTABLE_SEL		equ	0377h	; __SEGTABLE__: the selector of each segment, 8 bytes
					; per segment number, and the default overlay file name
DGROUP_SEL		equ	0B87h	; the program's data segment (DGROUP)
SEGTABLE_OVR_NAME	equ	05E0h	; SEGTABLE_SEL:05E0h, the overlay file name __OVRINIT
					; uses when it is given none (bcc: __SEGTABLE__:5E0h)
endif

; ---- the fake VDISK header (VDISK_HEADER_SEL, __OVRGROUP:1F0h in OVRDATA.ASM) ----
VDISK_MEMORY_END	equ	002Ch	; 3 bytes: the end of the memory claimed
VDISK_SAVED_INT19	equ	002Fh	; dword: the int 19h vector before ours
VDISK_FREE_START	equ	003Ah	; 3 bytes: the start of the free memory
VDISK_INT19_HANDLER	equ	003Fh	; our int 19h handler: on to VDISK_SAVED_INT19
; ---- __OVRGROUP: the callback table (REGISTER_FAR_CALLBACK) ----
OVR_CALLBACK_CAPACITY	equ	0010h	; word: bytes the table can hold
OVR_CALLBACK_USED	equ	0012h	; word: bytes in use, 4 per far pointer

; ---- __OVRGROUP: EMS (DETECT_EMS, ALLOCATE_EMS_PAGES, FREE_EMS_HANDLE) ----
OVR_EMS_FRAME_SEG	equ	0020h	; word: the page frame segment (EMS function 41h)
OVR_EMS_HANDLE		equ	0022h	; word: our handle, -1 when there is none
OVR_EMS_FIRST_PAGE	equ	0024h	; word: the first logical page the heap uses
OVR_EMS_PAGE_COUNT	equ	0026h	; word: free pages (function 42h), then pages in use
OVR_EMS_FLAGS		equ	0028h	; byte: EMS_xxx below
OVR_EMS_VERSION		equ	0029h	; byte: the EMM version, BCD (function 46h)
EMS_PRESENT		equ	01h	; an EMM 3.2 or later was found
EMS_CLAIMED		equ	02h	; ALLOCATE_EMS_PAGES has run
EMS_OWN_HANDLE		equ	04h	; the handle is ours to free

; ---- __OVRGROUP: extended memory (CLAIM_EXTENDED_MEMORY and the rest) ----
OVR_EXT_MEMORY_START	equ	00BAh	; dword: first linear address the heap may use
OVR_EXT_MEMORY_END	equ	00BEh	; dword: the address past the last one
OVR_EXT_FLAGS		equ	00C2h	; byte: EXT_xxx below
EXT_PRESENT		equ	01h
EXT_CLAIMED		equ	02h
OVR_XMS_DRIVER		equ	00C3h	; dword: the XMS driver's entry point, 0 if none
OVR_XMS_HANDLE		equ	00C7h	; word: our XMS block, 0 if none
OVR_XMS_BASE		equ	00C9h	; dword: the linear address of the locked block
; The block move's parameters.  For XMS function 0Bh they are an extended memory move
; structure; for int 15h function 87h the same bytes are the start of the GDT it takes,
; whose source and destination descriptors overlap the move structure's tail.
XMS_MOVE_LENGTH		equ	00CDh	; dword: bytes to move
XMS_MOVE_SRC_HANDLE	equ	00D1h	; word: 0 means a real-mode seg:offset follows
XMS_MOVE_SRC_OFFSET	equ	00D3h	; dword
XMS_MOVE_DST_HANDLE	equ	00D7h	; word
XMS_MOVE_DST_OFFSET	equ	00D9h	; dword
GDT_SOURCE_BASE		equ	00DFh	; int 15h/87h: the source descriptor's base, low word
GDT_SOURCE_BASE_HI	equ	00E1h	; and its high byte
GDT_DEST_BASE		equ	00E7h	; the destination descriptor's base, low word
GDT_DEST_BASE_HI	equ	00E9h	; and its high byte

; ---- __OVRGROUP: the overlay manager (OVRMGR.ASM) ----
OVR_FIXUP_BUFFER	equ	0100h	; word: a heap block for an overlay's fixups when its
					; code and fixups do not fit one segment
OVR_TRAP_VECTOR		equ	0102h	; dword: the INT 3Fh handler not installed now (the
					; manager's own while it is off, the old one while on)
OVR_EVENT_HANDLERS	equ	0106h	; words: near handler for each heap event, by event-1:
					; 1 and 4 discard, 2 load, 3 moved, 5 set address,
					; 6 back to INT 3Fh, 7 to jmp far (OVR_HEAP_EVENT)
OVR_HEAP_HOOK		equ	0120h	; dword: a far routine told about loads and calls of
					; overlays (AX = -1, 0, 1, 2 or 8; BX = a handle, an offset
					; or -1)
OVR_FIRST_HANDLE	equ	0128h	; word: the heap handle of the first overlay set up
OVR_FILE_NAME		equ	012Ah	; the overlay file's path, as it was found
OVR_TRAP_INSN		equ	01B0h	; word: the "int 3Fh" an unloaded entry starts with
					; (0CDh, then the number); 0 if there are no overlays
OVR_TRAP_NUMBER		equ	01B1h	; byte: the interrupt number in it
OVR_DATA_OFFSET		equ	01B4h	; dword: the file offset of the overlay data (FBOV)
OVR_MAX_SIZE		equ	01BAh	; word: the largest overlay (code, or fixups) plus 2
OVR_AREA_BASE		equ	01C0h	; word: bcc's 130h, the base the size routines
					; measure from
OVR_DISABLED		equ	01C2h	; word: not 0: __OVRINIT does nothing
OVR_STUB_FIRST		equ	01C4h	; word: the first selector of the overlay headers
OVR_STUB_LIMIT		equ	01C6h	; word: the selector past the last one
OVR_FILE_HANDLE		equ	01C8h	; word: the open overlay file, 0 when it is closed
OVR_CURRENT_HEADER	equ	01CCh	; word: the header OVR_READ_AT_OFFSET reads for
OVR_SEGMENT_TABLE	equ	0240h	; TLINK's segment table, SEGTAB_SIZE bytes per segment
ifdef BCX
OVR_SEGMENT_TABLE_END	equ	0E78h
else
OVR_SEGMENT_TABLE_END	equ	0820h
endif

; ---- an entry of OVR_SEGMENT_TABLE ----
SEGTAB_SELECTOR		equ	0	; word: the segment's selector (an overlay's: its code)
SEGTAB_MAX_OFFSET	equ	2	; word: probably TLINK's maxoff, the segment's size;
					; an entry with 0 here is skipped
SEGTAB_FLAGS		equ	4	; word: SEGTAB_OVERLAY
SEGTAB_OVERLAY		equ	02h	; the segment is an overlay
SEGTAB_SIZE		equ	8

; ---- an overlay header (the stub segment TLINK writes for each overlay) ----
; Reached as ES.  Its data selector is its code selector XOR 8 (each segment has a code
; and a data descriptor, next to each other).
OVH_TRAP		equ	0000h	; word: int 3Fh, the same as OVR_TRAP_INSN
OVH_RETURN_LIST		equ	0002h	; word: while the code is out, the real return offset
					; of the first stack frame sent to this header
OVH_FILE_POS		equ	0004h	; dword: where the code is in the file
OVH_CODE_SIZE		equ	0008h	; word: bytes of code
OVH_FIXUP_SIZE		equ	000Ah	; word: bytes of fixups after the code
OVH_ENTRY_COUNT		equ	000Ch	; word: entries at OVH_ENTRIES
OVH_HANDLE		equ	000Eh	; word: the heap handle (a selector) of the code block
OVH_LOADED		equ	0010h	; word: the code's selector while it is loaded, else 0
OVH_NEXT		equ	0012h	; word: the next header in the list
OVH_LOADER		equ	0018h	; word: near routine that loads it (OVR_LOAD_SEGMENT)
OVH_FLAGS		equ	001Ah	; byte: 0FFh = not set up; OVH_WAS_UNLOADED
OVH_WAS_UNLOADED	equ	08h	; set while it is made resident from unloaded
OVH_CHAIN		equ	001Ch	; word: the next header OVR_READ_AT_OFFSET read with
					; this one, 0 after the last
OVH_ENTRIES		equ	0020h	; 5 bytes each: "int 3Fh, offset, 0" while the code is
					; out, "jmp far offset:selector" while it is in
OVH_ENTRY_SIZE		equ	5

; ---- the program's data segment (DGROUP_SEL), BCCX's offsets ----
ENVIRONMENT_SEG		equ	0014h	; word: the environment's selector
ifdef BCX
HEAP_DEFAULT_OWNER_TAG	equ	2C96h
HEAP_STATUS		equ	2C98h	; word: the last error of the heap
PM_TEMP_SEL_A		equ	2CD8h
OVERLAY_DATA_SIZE	equ	2CE8h
PM_SEL_LIMIT		equ	0AB94h
PM_SEL_FIRST		equ	0AB98h
else
HEAP_DEFAULT_OWNER_TAG	equ	06CCh	; byte
PM_TEMP_SEL_A		equ	070Eh	; word: a scratch selector, based where needed
OVERLAY_DATA_SIZE	equ	071Eh	; dword: the overlay data size, from the FBOV header
PM_SEL_LIMIT		equ	60BEh	; word: the selector past the heap's selectors
PM_SEL_FIRST		equ	60C2h	; word: the first of the heap's selectors
endif
