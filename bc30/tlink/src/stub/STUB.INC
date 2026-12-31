; STUB.INC: the constants of the BOSS stub.
CODE_BEGIN	macro
_TEXT	segment	byte public 'CODE'
	assume	cs:_TEXT, ds:_TEXT
	endm
CODE_END	macro
_TEXT	ends
	endm

; STUB_OPTIONS.
OPT_NO_PROTMODE		equ	1	; Do not use protected mode.
OPT_PROTMODE_ONLY	equ	2	; Never run this file in real mode.
OPT_NO_NOTES		equ	4	; Print no progress messages.
OPT_NO_ERRORS		equ	8	; Print no error messages.
OPT_DPMI16BI		equ	10h	; The servers that may be loaded: DPMI16BI.OVL,
OPT_DPMI32BI		equ	20h	; DPMI32BI.OVL
OPT_DPMI32VM		equ	40h	; and DPMI32VM.OVL.
OPT_REAL_MODE_EXE	equ	80h	; Without protected mode, run the EXE REAL_MODE_NAME.

; RUN_MODE.
RUN_DIRECT	equ	0	; The loader is in memory already.
RUN_LOADER	equ	1	; The loader EXEC_PATH must be run first.
RUN_REAL_EXE	equ	2	; EXEC_PATH is a real-mode EXE to run instead.
RUN_NO_LOADER	equ	3	; DPMILOAD was not found.

; CPU_KIND.
CPU_8086	equ	0
CPU_286		equ	1
CPU_386		equ	2

; Interrupt 2Fh with AX = BOSS_SERVICE: the loader's services by BX.
BOSS_SERVICE		equ	0FB42h
BOSS_LOAD_AND_RUN	equ	0Ah	; Load the program's new-EXE part and run it.
BOSS_IS_RESIDENT	equ	14h	; BX = 0 if the loader for mode CX is there.
BOSS_UNLOAD		equ	15h	; Remove the loader for mode CX.
BOSS_ENVIRONMENT	equ	0FB43h	; AX for another question, with BX = 100h: AX unchanged is "go on".

PSP_ENVIRONMENT	equ	2Ch	; In the PSP: the environment's segment.
NEF_PROTMODE_ONLY equ	8	; New-EXE header, flags word: runs in protected mode only.
EXE_NEW_HEADER	equ	3Ch	; EXE header: the place of the new-EXE header in the file.

; The start of an EXE header.
EXE_HEADER	struc
EXE_SIGNATURE	dw	?	; "MZ".
EXE_LAST_PAGE	dw	?	; Bytes in the last page of 512.
EXE_PAGES	dw	?	; Pages in the file.
EXE_RELOCATIONS	dw	?
EXE_HEADER_SIZE	dw	?	; The header's size in paragraphs.
EXE_MIN_MEMORY	dw	?
EXE_MAX_MEMORY	dw	?
EXE_STACK	dd	?
EXE_CHECKSUM	dw	?
EXE_START	dd	?	; The entry point.
EXE_HEADER	ends
