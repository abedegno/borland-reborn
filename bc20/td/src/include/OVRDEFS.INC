; OVRDEFS.INC: what the overlay manager's modules share: segments and the header of an overlay.

_OVRTEXT_	SEGMENT BYTE PUBLIC 'CODE'
_OVRTEXT_	ENDS

_DATA	SEGMENT	WORD PUBLIC 'DATA'
_DATA	ENDS
DGROUP	GROUP	_DATA

; _OVRGROUP_ holds the manager's data, which it reaches through DS.
_OVRDATA_	SEGMENT PARA PUBLIC 'OVRINFO'
_OVRDATA_	ENDS
_STUB_		SEGMENT PARA PUBLIC 'OVRINFO'	; laid out like an overlay's header
_STUB_		ENDS
_EXTSEG_	SEGMENT PARA PUBLIC 'OVRINFO'
_EXTSEG_	ENDS
_EMSSEG_	SEGMENT PARA PUBLIC 'OVRINFO'
_EMSSEG_	ENDS
_VDISKSEG_	SEGMENT PARA PUBLIC 'OVRINFO'
_VDISKSEG_	ENDS
_EXEINFO_	SEGMENT PARA PUBLIC 'OVRINFO'	; TLINK's segment table and the .EXE's name
	EXTRN	__SEGTABLE__:WORD, __SEGTABEND__:WORD, __EXENAME__:BYTE
_EXEINFO_	ENDS
_1STUB_		SEGMENT PARA PUBLIC 'STUBSEG'	; where TLINK puts the headers
_1STUB_		ENDS
_OVRGROUP_	GROUP	_OVRDATA_, _STUB_, _EXTSEG_, _EMSSEG_, _VDISKSEG_, _EXEINFO_

;---- an overlay's header, a segment of its own which TLINK makes. _STUB_'s data starts like one.

OVH_TRAP	equ	0	; int 0FEh (int 3Fh in other programs)
OVH_RETURN	equ	2	; while the code is out: the offset of the first return into it, for task 0
OVH_FILE_POS	equ	4	; dword: where the code is in the file
OVH_CODE_SIZE	equ	8	; bytes of code
OVH_FIXUP_SIZE	equ	0Ah	; bytes of fixups, after the code in the file
OVH_ENTRY_COUNT	equ	0Ch	; how many entries there are
OVH_SWAP_NEXT	equ	0Eh	; the next header with its code in EMS or extended memory
OVH_LOADED	equ	10h	; the segment of the code, 0 when it is out
OVH_NEXT	equ	12h	; the next header of the program
OVH_SWAP_POS	equ	14h	; dword: where the code is in EMS or extended memory
OVH_LOADER	equ	18h	; near procedure that reads the code
OVH_FLAGS	equ	1Ah	; byte
OVH_CREDIT	equ	1Bh	; byte: how often the code may stay when room is needed
OVH_CHAIN	equ	1Ch	; the next header with its code in the buffer
OVH_TASK_RETURN	equ	1Eh	; what OVH_RETURN is, for task 1
OVH_ENTRIES	equ	20h	; 5 bytes for each entry: int 0FEh, offset, 0; or jmp far
OVH_ENTRY_SIZE	equ	5

; bits of OVH_FLAGS
OVH_CREDITS	equ	3	; what OVH_CREDIT goes up by for each call
OVH_CALLED	equ	4	; a call found the code in memory
OVH_NOT_SET_UP	equ	0FFh	; all bits: leave the overlay alone

BLOCK_HEADER	equ	0Eh	; in the paragraph before an overlay's code: its header

INSN_INT	equ	0CDh	; the first byte of an entry: the code is out
INSN_JMP_FAR	equ	0EAh	; and in
INSN_CALL_FAR	equ	9Ah
INSN_CALL_NEAR	equ	0E8h
INSN_JMP_NEAR	equ	0E9h
INSN_PUSH_CS	equ	0Eh
INSN_NOP	equ	90h

;---- where a task goes on: what taskSwitch and saveFrame keep

taskState	STRUC
ts_frame	dw	0	; BP; 0: the task is not in use
ts_bp		dw	0	; the BP saved in that frame. Its low bit alone, or 0, ends the chain of frames
ts_ip		dw	0	; the return address; its segment is the header when it is in an overlay
ts_cs		dw	0
ts_di		dw	0
ts_ds		dw	0
ts_si		dw	0
taskState	ENDS

MAX_TASKS	equ	2

;---- the start of _EXTSEG_ and _EMSSEG_: memory that overlays are swapped to

swapArea	STRUC
swapStart	dd	0	; its first address (for EMS: counted from the handle's page 0)
swapEnd		dd	0	; the address after it
swapFree	dd	0	; where the next overlay goes
swapLoader	dw	0	; near procedure that reads an overlay back
swapFirst	dw	0	; the header of the oldest overlay in it (OVH_SWAP_NEXT)
swapArea	ENDS

PAGE_SIZE	equ	4000h	; an EMS page

; swapFlags
SWAP_EXT	equ	1	; _OvrInitExt has run
SWAP_EMS	equ	2	; _OvrInitEms has run

;---- the start of _VDISKSEG_, which looks like the start of VDISK's int 19h handler

VD_NAME		equ	12h	; 'VDISK'
VD_END		equ	2Ch	; 3 bytes: the address after the disk
VD_OLD_BOOT	equ	2Fh	; dword: the old int 19h handler
VD_START	equ	3Ah	; 3 bytes: the address of the disk
