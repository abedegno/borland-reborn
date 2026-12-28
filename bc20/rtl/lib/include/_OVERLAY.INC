; _OVERLAY.INC: what the overlay manager's modules share: segments, macros, and the header of an overlay.

;---- segments. _OVRGROUP_ holds the manager's data, which it reaches through DS.

OvrSegments@	MACRO
_OVRTEXT_	SEGMENT BYTE PUBLIC 'CODE'	;; the manager's code
_OVRTEXT_	ENDS
_OVRDATA_	SEGMENT PARA PUBLIC 'OVRINFO'
_OVRDATA_	ENDS
_EXEINFO_	SEGMENT PARA PUBLIC 'OVRINFO'	;; TLINK's segment table and the .EXE's name
_EXEINFO_	ENDS
_STUB_		SEGMENT PARA PUBLIC 'OVRINFO'	;; laid out like an overlay's header
_STUB_		ENDS
_EXTSEG_	SEGMENT PARA PUBLIC 'OVRINFO'
_EXTSEG_	ENDS
_EMSSEG_	SEGMENT PARA PUBLIC 'OVRINFO'
_EMSSEG_	ENDS
_VDISKSEG_	SEGMENT PARA PUBLIC 'OVRINFO'
_VDISKSEG_	ENDS
_OVRGROUP_	GROUP	_EXEINFO_, _OVRDATA_, _STUB_, _EXTSEG_, _EMSSEG_, _VDISKSEG_
		ENDM

; lea with a plain variable, which TASM would turn into a shorter mov.
; match: the TASM 1.01 these modules were assembled with did not do that yet, and has no NOSMART.
LeaMem@	MACRO	register, variable
	IF ??version GE 200h
	NOSMART
	ENDIF
	lea	register, variable
	IF ??version GE 200h
	SMART
	ENDIF
	ENDM

; a far call within the segment, which TASM would turn into push cs and a near call.
CallFar@	MACRO	procedure
	IF ??version GE 200h
	NOSMART
	ENDIF
	call	far ptr procedure
	IF ??version GE 200h
	SMART
	ENDIF
	ENDM

;---- an overlay's header, a segment of its own which TLINK makes. _STUB_'s data starts like one.

OVH_TRAP	equ	0	; int 3Fh
OVH_RETURN	equ	2	; while the code is out: the offset of the first return into it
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
OVH_ENTRIES	equ	20h	; 5 bytes for each entry: int 3Fh, offset, 0; or jmp far
OVH_ENTRY_SIZE	equ	5

; bits of OVH_FLAGS
OVH_CREDITS	equ	3	; what OVH_CREDIT goes up by for each call
OVH_CALLED	equ	4	; a call found the code in memory
OVH_WAS_OUT	equ	8	; a call had to read the code
OVH_NOT_SET_UP	equ	0FFh	; all bits: leave the overlay alone

BLOCK_HEADER	equ	0Eh	; in the paragraph before an overlay's code: its header

INSN_INT	equ	0CDh	; the first byte of an entry: the code is out
INSN_JMP_FAR	equ	0EAh	; and in

;---- __FakeVdisk, which looks like the start of VDISK's int 19h handler

VD_NAME		equ	12h	; 'VDISK'
VD_END		equ	2Ch	; 3 bytes: the address after the disk
VD_OLD_BOOT	equ	2Fh	; dword: the old int 19h handler
VD_START	equ	3Ah	; 3 bytes: the address of the disk
