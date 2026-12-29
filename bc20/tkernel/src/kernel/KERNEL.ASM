; TKERNEL's kernel: the protected mode program the driver loads and enters at KCODE:0. It gives each
; program (task) its own LDT and TSS, serves INT 21h, 10h, 13h, 15h, 16h and 33h for it by sending
; the driver requests in packets (REQUEST numbers in COMMAREA.INC), manages the linear memory above
; 1M, loads programs (PX and YO files and those bound into an .EXE), and catches the processor's
; exceptions. DOS functions from E0h up are its own services to programs (INT21_EXT_TABLE).
; Segments: KIDT the interrupt table, KDATA the data, KSTUBS the interrupt stubs and the code
; reached by far calls, KCODE the code.
	.286p
	locals
	include	DOS.INC
	include	COMMAREA.INC
	include	DESCR.INC
	include	MESSAGES.INC
; TRACE: message TM_x sent to the driver to be printed; its arguments, ARGBYTES bytes, have been
; pushed and are taken away.
TRACE	macro	message, argbytes
	push	argbytes+0
	push	message
	call	SEND_TRACE
	add	sp, 4+argbytes+0
	endm
; A PSP's command tail: its length byte, then the text and a CR. In the communication area the tail
; is a word count at 7Fh and the text from 81h, without a CR (SVC_EXEC, INT21_4B_RUN_CHILD).
PSP_COMMAND_TAIL	equ	80h
GDT_WINDOW_BASE_LO	equ	32h	; Low base word of GDT descriptor 30h, the movable memory window.
GDT_WINDOW_BASE_MID	equ	34h	; Base bits 16 to 23 of GDT descriptor 30h, the movable memory window.
GDT_WINDOW_BASE_HI	equ	37h	; Base bits 24 to 31 of GDT descriptor 30h, the movable memory window.
; Low base word of GDT descriptor E0h, used as the second copy window when loading.
GDT_COPY_BASE_LO	equ	0E2h
GDT_COPY_BASE_MID	equ	0E4h	; Base bits 16 to 23 of GDT descriptor E0h, the second copy window.
GDT_COPY_BASE_HI	equ	0E7h	; Base bits 24 to 31 of GDT descriptor E0h, the second copy window.
; Selector field of the INT 20h gate in the IDT alias, set to the kernel code selector A3h.
IDT_INT20_SELECTOR	equ	102h
IDT_INT23_OFFSET	equ	118h	; Offset field of the INT 23h gate in the IDT alias.
IDT_INT23_SELECTOR	equ	11Ah	; Selector field of the INT 23h gate in the IDT alias.
; Word count and access byte of the INT 23h gate, set to an interrupt gate 86h.
IDT_INT23_ACCESS	equ	11Ch
IDT_INT23_RESERVED	equ	11Eh	; Reserved last word of the INT 23h gate, cleared.
BIOS_KBD_HEAD	equ	1Ah	; The keyboard buffer's head pointer, in the BIOS data at 40h.
BIOS_KBD_TAIL	equ	1Ch	; The keyboard buffer's tail pointer.
BIOS_KBD_START	equ	80h	; The keyboard buffer's start offset.
BIOS_KBD_END	equ	82h	; The keyboard buffer's end offset.
; Second word of file data just read into the memory window, loaded and then discarded.
LOADED_DATA_HIGH	equ	2h
; The bits of KD_OPTION_FLAGS (the TRACE option).
TRO_INT21	equ	1	; every INT 21h call printed
TRO_VECTORS	equ	2	; every change of a vector printed
TRO_MESSAGES	equ	10h	; the trace messages sent and errors stopped at (TRACE_ENABLED)
TRO_COMMANDS	equ	40h	; the driver's KRQ_RUN_TASK requests printed
PSP_MEM_TOP	equ	2h	; Top of memory segment in the task's PSP.
PSP_ENV_SELECTOR	equ	2Ch	; The environment selector in a task's PSP.

; REG_FRAME: the register frame INT 21h, INT 13h and INT 15h build on entry (BP points at it while
; their functions run): a kind word (1; 3 is tested for), the registers as doublewords, ES, the
; flags given back (carry), then what the interrupt pushed. DS is pushed below it (FR_DS).
REG_FRAME	struc
FR_KIND	dw	?, ?
FR_DI	dw	?, ?
FR_SI	dw	?, ?
FR_BP	dw	?, ?
FR_DX	dw	?, ?
FR_CX	dw	?, ?
FR_BX	dw	?, ?
FR_AX	dw	?, ?
FR_ES	dw	?
FR_FLAGS	dw	?
FR_IP	dw	?
FR_CS	dw	?
FR_IFLAGS	dw	?
REG_FRAME	ends
FR_DS	equ	-2

; TASK_FRAME: the frame CALL_TASK_HANDLER builds on the target task's outer stack (below the SP of
; its ring 0 frame, TASK_OUTER_STACK) for a call of state 24h: the registers of the task's current
; service call (its REG_FRAME at TASK_CALL_FRAME), with the IRET frame to A3h:TASK_HANDLER_RETURN
; below it; copied back into that REG_FRAME at its @@14 when the call returns.
TASK_FRAME	struc
TF_AX	dw	?
TF_BX	dw	?
TF_CX	dw	?
TF_DX	dw	?
TF_SI	dw	?
TF_DI	dw	?
TF_BP	dw	?
TF_ZERO	dw	?	; set to 0, not read back
TF_ES	dw	?
TF_IP	dw	?
TF_CS	dw	?
TF_FLAGS	dw	?
TASK_FRAME	ends

; TASK_BLOCK: a task's block, the data alias of its TSS (the TSS selector plus 8, TASK_DATA):
; the 80286 TSS (named as the loaders name it, ../../../xloader/src/loader/SERVER.ASM's T_*), then
; the kernel's fields for the task.
TASK_BLOCK	struc
T_BACKLINK	dw	?
T_SP0	dw	?	; 02h: the ring 0 stack
T_SS0	dw	?
T_SP1	dw	?
T_SS1	dw	?
T_SP2	dw	?
T_SS2	dw	?
T_IP	dw	?	; 0Eh
T_FLAGS	dw	?
T_AX	dw	?	; 12h
T_CX	dw	?
T_DX	dw	?
T_BX	dw	?
T_SP	dw	?	; 1Ah
T_BP	dw	?
T_SI	dw	?
T_DI	dw	?
T_ES	dw	?	; 22h
T_CS	dw	?
T_SS	dw	?
T_DS	dw	?
T_LDT	dw	?	; 2Ah: the LDT selector
TASK_DATA_SELECTOR	dw	?	; 2Ch: the task's own data selector (this block)
TASK_LDT_ALIAS	dw	?	; 2Eh: a data selector aliasing the task's LDT (ALLOC_TASK_LDT)
TASK_GDT_ALIAS_SEL	dw	?	; 30h: the task's second descriptor table, used as its GDT alias
TASK_KIND	db	?	; 32h: a byte ALLOC_TSS sets to 6 in every task block (meaning not known)
; 33h: a flag byte, its meaning not clear here (a new PSP gets COMM_REAL_MEM_TOP, SET_TASK_DTA
; copies the DTA's segment into LDT selector 9Fh, ...)
TASK_SPECIAL	db	?
TASK_FPU_STATE	db	100h dup (?)	; 34h: the FNSAVE area for the task's coprocessor state
; 134h: the task that started this one, which INT21_00_4C_TERMINATE goes back to (0: the kernel
; ends)
TASK_PARENT	dw	?
; 136h: the flags taken from the task's interrupt frame (bit 0 tested as carry)
TASK_SAVED_FLAGS	dw	?
TASK_ENV_SEL	dw	?	; 138h: the task's environment selector
TASK_PSP_SEL	dw	?	; 13Ah: the task's PSP selector
TASK_EXIT_CODE	dw	?	; 13Ch: the result of the last child or request, returned in AX
; 13Eh: the stack pointer at the task's outermost level (SET_TASK_STACK), the lowest SP allowed
TASK_BASE_SP	dw	?
TASK_IDT_SELECTOR	dw	?	; 140h: the IDT alias (60h)
TASK_IDT_REGISTER	dw	3 dup (?)	; 142h: the IDT's limit and base (sidt)
	db	0Eh dup (?)
; 156h: bit 0 the task has coprocessor state in TASK_FPU_STATE (INT07_FPU_SWITCH_HANDLER), bit 1 the
; task set a mouse event handler (MOUSE_SET_EVENT_HANDLER; removed by REMOVE_TASK_MOUSE_HANDLER),
; bit 2 a failed child, bit 3 a service switch
TASK_FLAGS	dw	?
TASK_SAVED_SP	dw	?	; 158h: the stack pointer taken from the task's interrupt frame
	dw	2 dup (?)
TASK_DTA_SEL	dw	?	; 15Eh: the task's disk transfer area
TASK_DTA_OFF	dw	?
	dw	?
TASK_TWO_BYTES	db	2 dup (?)	; 164h: two bytes ALLOC_TSS sets to 79h (meaning not known)
TASK_INHERITED_WORD	dw	?	; 166h: copied from the parent's block into a child's
TASK_REAL_PSP	dw	?	; 168h: the task's real mode PSP, passed to the base with INT 21h function 50h
TASK_INT7_SEL	dw	?	; 16Ah: the task's own INT 7 (coprocessor) handler
TASK_INT7_OFF	dw	?
	dw	?
; 170h: the offset (index times 8) of the highest LDT entry handed out; FREE_SELECTOR lowers it by 1
; when that entry is freed (which still reads, shr 3, as the entry below)
TASK_LDT_TOP	dw	?
TASK_SEGPOOL_NEXT	dw	?	; 172h: the next selector to hand out from the task's pool of 32
TASK_SEGPOOL_FIRST	dw	?	; 174h: the pool's first selector
TASK_SEGPOOL_LAST	dw	?	; 176h: its last; the search wraps to the first there
TASK_MEMORY_TOP	dw	2 dup (?)	; 178h: the linear address of the top of the task's memory
TASK_CALL_FRAME	dw	?	; 17Ch: the REG_FRAME of the task's current service call
; 17Eh: the IDT gate a task gate to this task replaced (INT21_E4_SET_TASK_GATE)
TASK_SAVED_GATE	db	8 dup (?)
TASK_BACK_TSS	dw	?	; 186h: the TSS of the task that made this one (CREATE_INTERRUPT_TASK)
; 188h: 4 words: the GDT selectors (RPL 3, with linear memory) INT21_E8 subfunction 6 made, 0 when
; free; IS_RESERVED_SELECTOR, INT21_49_FREE_SEGMENT and FREE_RESERVED_SELECTORS use them
TASK_RESERVED_SELS	dw	?
TASK_BLOCK	ends

; MEMBLK: the 10h-byte header of a block of the linear memory the kernel manages.
MEMBLK	struc
MEMBLK_SIGNATURE	db	?	; 'R' for a block with more following, 'S' for a region's last
MEMBLK_OWNER	dw	?	; 0 when free, else the owning TSS selector or FFFFh
MEMBLK_SIZE	dw	2 dup (?)	; the size in bytes, not counting the header
	db	9 dup (?)
MEMBLK	ends


; IDT_GATE: a gate in the IDT (8 bytes), as the GATE macro writes them.
IDT_GATE	struc
G_OFFSET	dw	?	; the handler's offset
G_SELECTOR	dw	?	; its selector (for a task gate, the TSS)
G_COUNT	db	?	; the word count (call gates)
G_ACCESS	db	?	; access byte: E6h an interrupt gate, E5h a task gate (DPL 3)
G_OFFSET_HI	dw	?	; a 386 gate's offset bits 16 to 31 (INT21_25_SET_VECTOR stores FR_DX's high word)
IDT_GATE	ends

; VIDEO_FRAME: the frame INT10_VIDEO_HANDLER (and INT 42h's) builds; BP points at it while the
; video functions run (through VIDEO_FUNCTION_TABLE): the caller's registers, then the interrupt's.
VIDEO_FRAME	struc
VF_BP	dw	?
VF_ES	dw	?
VF_AX	dw	?
VF_BX	dw	?
VF_CX	dw	?
VF_DX	dw	?
VF_IP	dw	?
VF_CS	dw	?
VF_FLAGS	dw	?
VIDEO_FRAME	ends

; BIOS_FRAME: the frame the other BIOS interrupt handlers (INT 11h, 16h, 33h and the like) build
; with DI, BX, ES and BP pushed; BP points at it for REFLECT_INTERRUPT and the mouse functions.
BIOS_FRAME	struc
BF_BP	dw	?
BF_ES	dw	?
BF_BX	dw	?
BF_DI	dw	?
BF_IP	dw	?
BF_CS	dw	?
BF_FLAGS	dw	?
BIOS_FRAME	ends

; IRET_IP, IRET_CS, IRET_FLAGS: the interrupt frame as the handlers' common exit sees it with
; only BP pushed (VIDEO_INT_EXIT and its copies: the caller's IOPL and ring tested).
IRET_IP	equ	2
IRET_CS	equ	4
IRET_FLAGS	equ	6

; SEG_INFO: an entry of the task's second descriptor table (TASK_GDT_ALIAS_SEL, which
; TASK_GDT_ALIAS loads into ES), 8 bytes kept beside each LDT descriptor at the same offset, so
; that ES:SI and DS:SI address the two halves of one segment: the kernel's own record of the
; segment. The names are inferred from the bits MAKE_SELECTOR, FREE_SELECTOR, MAKE_DATA_CODE_PAIR
; and LOAD_PX_IMAGE set and test (the code tests them as rol/and pairs and sets them as ror).
SEG_INFO	struc
; bit 15 in use; 14 has aliases; 13 DOS memory (given back through the base, DOS 49h); 0-12 the
; index of the segment it aliases
SG_FLAGS	dw	?
SG_SIZE_HI	dw	?	; the segment's allocated size, the high word first (loaded as AX:BX)
SG_SIZE_LO	dw	?
; bit 15 the memory is not its own (none freed with it); 14 second of a data/code pair; 13 an alias;
; 0-12 the pair's other index
SG_LINK	dw	?
SEG_INFO	ends

; NAME_ENTRY: an entry (0Dh bytes) of the kernel's table of named values (NAME_TABLE, up to
; NAME_BUFFER, which has the same layout), kept by NAME_TABLE_REQUEST.
NAME_ENTRY	struc
NE_USED	db	?	; 1 in use, 0 free
NE_NAME	db	8 dup (?)	; the name, up to 8 characters (compared case sensitively)
NE_VALUE_OFF	dw	?	; the value (NAME_TABLE_SET_VALUE's BX)
NE_VALUE_SEG	dw	?	; (its AX)
NAME_ENTRY	ends

; YO_HEADER: the header of a YO image (an .OVY file, ../tools/mz2yo.py, whose "start-up values"
; hold from 2Ch the program's first registers, as named here), 64h bytes, which the
; LOAD_PX_IMAGE requests read onto the stack (BP points at it).
YO_HEADER	struc
YO_SIGNATURE	dw	?	; 'YO'
; mz2yo's version word; bit 0 sets FIX_SELECTOR_FAULT_ON, bit 1 the mode byte 1, bit 2 EXEC_FLAGS+2
YO_FLAGS	dw	?
YO_DESC_OFFSET	dw	2 dup (?)	; 04h: where the descriptor table is in the file
YO_DESC_COUNT	dw	2 dup (?)	; 08h: the number of descriptors
YO_IMAGE_OFFSET	dw	2 dup (?)	; 0Ch: where the image is
YO_IMAGE_SIZE	dw	2 dup (?)	; 10h: its size
YO_MEMORY_SIZE	dw	2 dup (?)	; 14h: its memory size
	dw	2 dup (?)
YO_EXTRA_DATA	dw	2 dup (?)	; 1Ch: bytes added to the end of the program's last data segment (inferred)
	db	0Ch dup (?)	; 20h: not read by the kernel
YO_DS	dw	2 dup (?)	; 2Ch: the program's first registers (the kernel takes the low words into its TSS;
YO_SS	dw	2 dup (?)	; 30h: the segment registers through LOAD_PX_IMAGE's check of each selector)
YO_CS	dw	2 dup (?)	; 34h
YO_ES	dw	2 dup (?)	; 38h
YO_EDI	dw	2 dup (?)	; 3Ch
YO_ESI	dw	2 dup (?)	; 40h
YO_EBP	dw	2 dup (?)	; 44h
YO_ESP	dw	2 dup (?)	; 48h
YO_EBX	dw	2 dup (?)	; 4Ch
YO_EDX	dw	2 dup (?)	; 50h
YO_ECX	dw	2 dup (?)	; 54h
YO_EAX	dw	2 dup (?)	; 58h
YO_EFLAGS	dw	2 dup (?)	; 5Ch: not read (the kernel sets the flags to 3202h)
YO_EIP	dw	2 dup (?)	; 60h
YO_HEADER	ends
; YO68: LOAD_PX_IMAGE reads a header of 68h bytes, whose registers (YO_DS on) are 4 bytes later.
YO68	equ	4

; The kernel's segments (named from what they hold): KHEAD, its first paragraph (2, 2, 2, 2, then
; zeros; meaning not known); KIDT, the IDT; KDATA, the kernel's data (selector 38h); KSTUBS,
; INT_STUBS and the name table service (code selector 100h); KCODE, the kernel's code (selector
; 20h); KBSS, empty.
KHEAD	segment para public 'CODE'
KHEAD	ends
KIDT	segment para public 'CODE'
KIDT	ends
KDATA	segment para public 'CODE'
KDATA	ends
KSTUBS	segment para public 'CODE'
KSTUBS	ends
KCODE	segment para public 'CODE'
KCODE	ends
KBSS	segment para public 'BSS'
KBSS	ends

; CALLBACK_GATE_SEG: selector 0ABh, GDT entry A8h at RPL 3, which start makes a call gate to
; KCODE:CALLBACK_RETURN (the code after CALLBACK_EXIT's INT 21h) with one word parameter.
CALLBACK_GATE_SEG	segment at 0ABh
	org	0
CALLBACK_GATE	label	far
CALLBACK_GATE_SEG	ends
; DRIVER_CODE_SEL_SEG: selector 118h, a code descriptor the driver bases on its own code (the
; segment of SHL_32_C and MACHINE_INIT, COMM_DRIVER_CODE_SEG). SWITCH_TO_DRIVER jumps to it at
; DRIVER_SWITCH_JUMP with the offset from COMM_DRIVER_PM_ENTRY (47Dh: the driver's way back to
; real mode, which returns to DRIVER_SWITCH_RETURN by iret).
DRIVER_CODE_SEL_SEG	segment at 118h
	org	0
DRIVER_PM_ENTRY	label	far
DRIVER_CODE_SEL_SEG	ends

KHEAD	segment para public 'CODE'
	assume	cs:KHEAD
	db	2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
KHEAD	ends

KIDT	segment para public 'CODE'
	assume	cs:KIDT
; The interrupt descriptor table: a gate for each interrupt (access E6h: a present 286
; interrupt gate, DPL 3), to a handler in the kernel's code (selector 20h) or to its entry in
; INT_STUBS (selector 100h).
GATE	macro	offs, sel
	dw	offs, sel
	db	0, 0E6h
	dw	0
	endm
IDT	label	word
	GATE	<offset INT00_DIVIDE_ERROR>, 20h	; 00h
	GATE	<offset EXCEPTION_01_HANDLER>, 20h	; 01h
	GATE	<offset EXCEPTION_02_HANDLER>, 20h	; 02h
	GATE	<offset INT03_BREAKPOINT_HANDLER>, 20h	; 03h
	GATE	<offset INT04_OVERFLOW_FAULT>, 20h	; 04h
	GATE	<offset INT05_BOUND_OR_PRTSC>, 20h	; 05h
	GATE	<offset INT06_INVALID_OPCODE_TRAP>, 20h	; 06h
	GATE	<offset INT07_FPU_SWITCH_HANDLER>, 20h	; 07h
	GATE	<offset EXCEPTION_08_HANDLER>, 20h	; 08h
	GATE	<offset INT09_KEYBOARD_HANDLER>, 20h	; 09h
	GATE	<offset INT0A_HANDLER>, 20h	; 0Ah
	GATE	<offset EXCEPTION_0B_HANDLER>, 20h	; 0Bh
	GATE	<offset INT0C_IRQ4_OR_FAULT>, 20h	; 0Ch
	GATE	<offset GP_FAULT_HANDLER>, 20h	; 0Dh
	GATE	<offset INT0E_IRQ6_OR_FAULT>, 20h	; 0Eh
	GATE	<offset INT_STUBS+3Ch>, 100h	; 0Fh
	GATE	<offset INT10_VIDEO_HANDLER>, 20h	; 10h
	GATE	<offset INT11_EQUIPMENT_HANDLER>, 20h	; 11h
	GATE	<offset INT12_MEMORY_SIZE>, 20h	; 12h
	GATE	<offset INT13_DISK_HANDLER>, 20h	; 13h
	GATE	<offset INT14_SERIAL_HANDLER>, 20h	; 14h
	GATE	<offset INT15_PM_HANDLER>, 20h	; 15h
	GATE	<offset INT16_KEYBOARD_HANDLER>, 20h	; 16h
	GATE	<offset INT17_PRINTER_HANDLER>, 20h	; 17h
	GATE	<offset INT_STUBS+60h>, 100h	; 18h
	GATE	<offset INT_STUBS+64h>, 100h	; 19h
	GATE	<offset INT1A_HANDLER>, 20h	; 1Ah
	GATE	<offset INT1B_BREAK_HANDLER>, 20h	; 1Bh
	GATE	<offset INT1C_TIMER_TICK>, 20h	; 1Ch
	GATE	<offset INT_STUBS+74h>, 100h	; 1Dh
	GATE	<offset INT_STUBS+78h>, 100h	; 1Eh
	GATE	<offset INT_STUBS+7Ch>, 100h	; 1Fh
	GATE	<offset INT23_CTRL_BREAK_EXIT>, 0A0h	; 20h (A0h: a code selector the driver bases on KCODE)
	GATE	<offset INT21_PM_HANDLER>, 20h	; 21h
	GATE	<offset INT_STUBS+88h>, 100h	; 22h
	GATE	<offset INT23_CTRL_BREAK_EXIT>, 20h	; 23h
	GATE	<offset INT_STUBS+90h>, 100h	; 24h
	GATE	<offset INT25_NOT_SUPPORTED>, 20h	; 25h
	GATE	<offset INT_STUBS+98h>, 100h	; 26h
	GATE	<offset INT_STUBS+9Ch>, 100h	; 27h
	GATE	<offset INT_STUBS+0A0h>, 100h	; 28h
	GATE	<offset INT_STUBS+0A4h>, 100h	; 29h
	GATE	<offset INT2A_REFLECT_HANDLER>, 20h	; 2Ah
	GATE	<offset INT_STUBS+0ACh>, 100h	; 2Bh
	GATE	<offset INT_STUBS+0B0h>, 100h	; 2Ch
	GATE	<offset INT_STUBS+0B4h>, 100h	; 2Dh
	GATE	<offset INT_STUBS+0B8h>, 100h	; 2Eh
	GATE	<offset INT2F_IGNORED>, 20h	; 2Fh
	GATE	<offset INT_STUBS+0C0h>, 100h	; 30h
	GATE	<offset INT_STUBS+0C4h>, 100h	; 31h
	GATE	<offset INT_STUBS+0C8h>, 100h	; 32h
	GATE	<offset INT33_MOUSE_HANDLER>, 20h	; 33h
	GATE	<offset INT_STUBS+0D0h>, 100h	; 34h
	GATE	<offset INT_STUBS+0D4h>, 100h	; 35h
	GATE	<offset INT_STUBS+0D8h>, 100h	; 36h
	GATE	<offset INT_STUBS+0DCh>, 100h	; 37h
	GATE	<offset INT_STUBS+0E0h>, 100h	; 38h
	GATE	<offset INT_STUBS+0E4h>, 100h	; 39h
	GATE	<offset INT_STUBS+0E8h>, 100h	; 3Ah
	GATE	<offset INT_STUBS+0ECh>, 100h	; 3Bh
	GATE	<offset INT_STUBS+0F0h>, 100h	; 3Ch
	GATE	<offset INT_STUBS+0F4h>, 100h	; 3Dh
	GATE	<offset INT_STUBS+0F8h>, 100h	; 3Eh
	GATE	<offset INT_STUBS+0FCh>, 100h	; 3Fh
	GATE	<offset INT40_FAULT_HANDLER>, 20h	; 40h
	GATE	<offset INT41_EXCEPTION_TRAP>, 20h	; 41h
	GATE	<offset INT42_VIDEO_HANDLER>, 20h	; 42h
	GATE	<offset INT_STUBS+10Ch>, 100h	; 43h
	GATE	<offset INT_STUBS+110h>, 100h	; 44h
	GATE	<offset INT_STUBS+114h>, 100h	; 45h
	GATE	<offset INT_STUBS+118h>, 100h	; 46h
	GATE	<offset INT_STUBS+11Ch>, 100h	; 47h
	GATE	<offset INT_STUBS+120h>, 100h	; 48h
	GATE	<offset INT_STUBS+124h>, 100h	; 49h
	GATE	<offset INT_STUBS+128h>, 100h	; 4Ah
	GATE	<offset INT_STUBS+12Ch>, 100h	; 4Bh
	GATE	<offset INT_STUBS+130h>, 100h	; 4Ch
	GATE	<offset INT_STUBS+134h>, 100h	; 4Dh
	GATE	<offset INT_STUBS+138h>, 100h	; 4Eh
	GATE	<offset INT_STUBS+13Ch>, 100h	; 4Fh
	GATE	<offset INT_STUBS+140h>, 100h	; 50h
	GATE	<offset INT_STUBS+144h>, 100h	; 51h
	GATE	<offset INT_STUBS+148h>, 100h	; 52h
	GATE	<offset INT_STUBS+14Ch>, 100h	; 53h
	GATE	<offset INT_STUBS+150h>, 100h	; 54h
	GATE	<offset INT_STUBS+154h>, 100h	; 55h
	GATE	<offset INT_STUBS+158h>, 100h	; 56h
	GATE	<offset INT_STUBS+15Ch>, 100h	; 57h
	GATE	<offset INT_STUBS+160h>, 100h	; 58h
	GATE	<offset INT_STUBS+164h>, 100h	; 59h
	GATE	<offset INT_STUBS+168h>, 100h	; 5Ah
	GATE	<offset INT_STUBS+16Ch>, 100h	; 5Bh
	GATE	<offset INT_STUBS+170h>, 100h	; 5Ch
	GATE	<offset INT_STUBS+174h>, 100h	; 5Dh
	GATE	<offset INT_STUBS+178h>, 100h	; 5Eh
	GATE	<offset INT_STUBS+17Ch>, 100h	; 5Fh
	GATE	<offset INT_STUBS+180h>, 100h	; 60h
	GATE	<offset INT_STUBS+184h>, 100h	; 61h
	GATE	<offset INT_STUBS+188h>, 100h	; 62h
	GATE	<offset INT_STUBS+18Ch>, 100h	; 63h
	GATE	<offset INT_STUBS+190h>, 100h	; 64h
	GATE	<offset INT_STUBS+194h>, 100h	; 65h
	GATE	<offset INT_STUBS+198h>, 100h	; 66h
	GATE	<offset INT_STUBS+19Ch>, 100h	; 67h
	GATE	<offset INT_STUBS+1A0h>, 100h	; 68h
	GATE	<offset INT_STUBS+1A4h>, 100h	; 69h
	GATE	<offset INT_STUBS+1A8h>, 100h	; 6Ah
	GATE	<offset INT_STUBS+1ACh>, 100h	; 6Bh
	GATE	<offset INT_STUBS+1B0h>, 100h	; 6Ch
	GATE	<offset INT_STUBS+1B4h>, 100h	; 6Dh
	GATE	<offset INT_STUBS+1B8h>, 100h	; 6Eh
	GATE	<offset INT_STUBS+1BCh>, 100h	; 6Fh
	GATE	<offset INT_STUBS+1C0h>, 100h	; 70h
	GATE	<offset INT_STUBS+1C4h>, 100h	; 71h
	GATE	<offset INT_STUBS+1C8h>, 100h	; 72h
	GATE	<offset INT_STUBS+1CCh>, 100h	; 73h
	GATE	<offset INT_STUBS+1D0h>, 100h	; 74h
	GATE	<offset INT_STUBS+1D4h>, 100h	; 75h
	GATE	<offset INT_STUBS+1D8h>, 100h	; 76h
	GATE	<offset INT_STUBS+1DCh>, 100h	; 77h
	GATE	<offset INT_STUBS+1E0h>, 100h	; 78h
	GATE	<offset INT_STUBS+1E4h>, 100h	; 79h
	GATE	<offset INT_STUBS+1E8h>, 100h	; 7Ah
	GATE	<offset INT_STUBS+1ECh>, 100h	; 7Bh
	GATE	<offset INT_STUBS+1F0h>, 100h	; 7Ch
	GATE	<offset INT_STUBS+1F4h>, 100h	; 7Dh
	GATE	<offset INT_STUBS+1F8h>, 100h	; 7Eh
	GATE	<offset INT_STUBS+1FCh>, 100h	; 7Fh
	GATE	<offset INT_STUBS+200h>, 100h	; 80h
	GATE	<offset INT_STUBS+204h>, 100h	; 81h
	GATE	<offset INT_STUBS+208h>, 100h	; 82h
	GATE	<offset INT_STUBS+20Ch>, 100h	; 83h
	GATE	<offset INT_STUBS+210h>, 100h	; 84h
	GATE	<offset INT_STUBS+214h>, 100h	; 85h
	GATE	<offset INT_STUBS+218h>, 100h	; 86h
	GATE	<offset INT_STUBS+21Ch>, 100h	; 87h
	GATE	<offset INT_STUBS+220h>, 100h	; 88h
	GATE	<offset INT_STUBS+224h>, 100h	; 89h
	GATE	<offset INT_STUBS+228h>, 100h	; 8Ah
	GATE	<offset INT_STUBS+22Ch>, 100h	; 8Bh
	GATE	<offset INT_STUBS+230h>, 100h	; 8Ch
	GATE	<offset INT_STUBS+234h>, 100h	; 8Dh
	GATE	<offset INT_STUBS+238h>, 100h	; 8Eh
	GATE	<offset INT_STUBS+23Ch>, 100h	; 8Fh
	GATE	<offset INT_STUBS+240h>, 100h	; 90h
	GATE	<offset INT_STUBS+244h>, 100h	; 91h
	GATE	<offset INT_STUBS+248h>, 100h	; 92h
	GATE	<offset INT_STUBS+24Ch>, 100h	; 93h
	GATE	<offset INT_STUBS+250h>, 100h	; 94h
	GATE	<offset INT_STUBS+254h>, 100h	; 95h
	GATE	<offset INT_STUBS+258h>, 100h	; 96h
	GATE	<offset INT_STUBS+25Ch>, 100h	; 97h
	GATE	<offset INT_STUBS+260h>, 100h	; 98h
	GATE	<offset INT_STUBS+264h>, 100h	; 99h
	GATE	<offset INT_STUBS+268h>, 100h	; 9Ah
	GATE	<offset INT_STUBS+26Ch>, 100h	; 9Bh
	GATE	<offset INT_STUBS+270h>, 100h	; 9Ch
	GATE	<offset INT_STUBS+274h>, 100h	; 9Dh
	GATE	<offset INT_STUBS+278h>, 100h	; 9Eh
	GATE	<offset INT_STUBS+27Ch>, 100h	; 9Fh
	GATE	<offset INT_STUBS+280h>, 100h	; A0h
	GATE	<offset INT_STUBS+284h>, 100h	; A1h
	GATE	<offset INT_STUBS+288h>, 100h	; A2h
	GATE	<offset INT_STUBS+28Ch>, 100h	; A3h
	GATE	<offset INT_STUBS+290h>, 100h	; A4h
	GATE	<offset INT_STUBS+294h>, 100h	; A5h
	GATE	<offset INT_STUBS+298h>, 100h	; A6h
	GATE	<offset INT_STUBS+29Ch>, 100h	; A7h
	GATE	<offset INT_STUBS+2A0h>, 100h	; A8h
	GATE	<offset INT_STUBS+2A4h>, 100h	; A9h
	GATE	<offset INT_STUBS+2A8h>, 100h	; AAh
	GATE	<offset INT_STUBS+2ACh>, 100h	; ABh
	GATE	<offset INT_STUBS+2B0h>, 100h	; ACh
	GATE	<offset INT_STUBS+2B4h>, 100h	; ADh
	GATE	<offset INT_STUBS+2B8h>, 100h	; AEh
	GATE	<offset INT_STUBS+2BCh>, 100h	; AFh
	GATE	<offset INT_STUBS+2C0h>, 100h	; B0h
	GATE	<offset INT_STUBS+2C4h>, 100h	; B1h
	GATE	<offset INT_STUBS+2C8h>, 100h	; B2h
	GATE	<offset INT_STUBS+2CCh>, 100h	; B3h
	GATE	<offset INT_STUBS+2D0h>, 100h	; B4h
	GATE	<offset INT_STUBS+2D4h>, 100h	; B5h
	GATE	<offset INT_STUBS+2D8h>, 100h	; B6h
	GATE	<offset INT_STUBS+2DCh>, 100h	; B7h
	GATE	<offset INT_STUBS+2E0h>, 100h	; B8h
	GATE	<offset INT_STUBS+2E4h>, 100h	; B9h
	GATE	<offset INT_STUBS+2E8h>, 100h	; BAh
	GATE	<offset INT_STUBS+2ECh>, 100h	; BBh
	GATE	<offset INT_STUBS+2F0h>, 100h	; BCh
	GATE	<offset INT_STUBS+2F4h>, 100h	; BDh
	GATE	<offset INT_STUBS+2F8h>, 100h	; BEh
	GATE	<offset INT_STUBS+2FCh>, 100h	; BFh
	GATE	<offset INT_STUBS+300h>, 100h	; C0h
	GATE	<offset INT_STUBS+304h>, 100h	; C1h
	GATE	<offset INT_STUBS+308h>, 100h	; C2h
	GATE	<offset INT_STUBS+30Ch>, 100h	; C3h
	GATE	<offset INT_STUBS+310h>, 100h	; C4h
	GATE	<offset INT_STUBS+314h>, 100h	; C5h
	GATE	<offset INT_STUBS+318h>, 100h	; C6h
	GATE	<offset INT_STUBS+31Ch>, 100h	; C7h
	GATE	<offset INT_STUBS+320h>, 100h	; C8h
	GATE	<offset INT_STUBS+324h>, 100h	; C9h
	GATE	<offset INT_STUBS+328h>, 100h	; CAh
	GATE	<offset INT_STUBS+32Ch>, 100h	; CBh
	GATE	<offset INT_STUBS+330h>, 100h	; CCh
	GATE	<offset INT_STUBS+334h>, 100h	; CDh
	GATE	<offset INT_STUBS+338h>, 100h	; CEh
	GATE	<offset INT_STUBS+33Ch>, 100h	; CFh
	GATE	<offset INT_STUBS+340h>, 100h	; D0h
	GATE	<offset INT_STUBS+344h>, 100h	; D1h
	GATE	<offset INT_STUBS+348h>, 100h	; D2h
	GATE	<offset INT_STUBS+34Ch>, 100h	; D3h
	GATE	<offset INT_STUBS+350h>, 100h	; D4h
	GATE	<offset INT_STUBS+354h>, 100h	; D5h
	GATE	<offset INT_STUBS+358h>, 100h	; D6h
	GATE	<offset INT_STUBS+35Ch>, 100h	; D7h
	GATE	<offset INT_STUBS+360h>, 100h	; D8h
	GATE	<offset INT_STUBS+364h>, 100h	; D9h
	GATE	<offset INT_STUBS+368h>, 100h	; DAh
	GATE	<offset INT_STUBS+36Ch>, 100h	; DBh
	GATE	<offset INT_STUBS+370h>, 100h	; DCh
	GATE	<offset INT_STUBS+374h>, 100h	; DDh
	GATE	<offset INT_STUBS+378h>, 100h	; DEh
	GATE	<offset INT_STUBS+37Ch>, 100h	; DFh
	GATE	<offset INT_STUBS+380h>, 100h	; E0h
	GATE	<offset INT_STUBS+384h>, 100h	; E1h
	GATE	<offset INT_STUBS+388h>, 100h	; E2h
	GATE	<offset INT_STUBS+38Ch>, 100h	; E3h
	GATE	<offset INT_STUBS+390h>, 100h	; E4h
	GATE	<offset INT_STUBS+394h>, 100h	; E5h
	GATE	<offset INT_STUBS+398h>, 100h	; E6h
	GATE	<offset INT_STUBS+39Ch>, 100h	; E7h
	GATE	<offset INT_STUBS+3A0h>, 100h	; E8h
	GATE	<offset INT_STUBS+3A4h>, 100h	; E9h
	GATE	<offset INT_STUBS+3A8h>, 100h	; EAh
	GATE	<offset INT_STUBS+3ACh>, 100h	; EBh
	GATE	<offset INT_STUBS+3B0h>, 100h	; ECh
	GATE	<offset INT_STUBS+3B4h>, 100h	; EDh
	GATE	<offset INT_STUBS+3B8h>, 100h	; EEh
	GATE	<offset INT_STUBS+3BCh>, 100h	; EFh
	GATE	<offset INT_STUBS+3C0h>, 100h	; F0h
	GATE	<offset INT_STUBS+3C4h>, 100h	; F1h
	GATE	<offset INT_STUBS+3C8h>, 100h	; F2h
	GATE	<offset INT_STUBS+3CCh>, 100h	; F3h
	GATE	<offset INT_STUBS+3D0h>, 100h	; F4h
	GATE	<offset INT_STUBS+3D4h>, 100h	; F5h
	GATE	<offset INT_STUBS+3D8h>, 100h	; F6h
	GATE	<offset INT_STUBS+3DCh>, 100h	; F7h
	GATE	<offset INT_STUBS+3E0h>, 100h	; F8h
	GATE	<offset INT_STUBS+3E4h>, 100h	; F9h
	GATE	<offset INT_STUBS+3E8h>, 100h	; FAh
	GATE	<offset INT_STUBS+3ECh>, 100h	; FBh
	GATE	<offset INT_STUBS+3F0h>, 100h	; FCh
	GATE	<offset INT_STUBS+3F4h>, 100h	; FDh
	GATE	<offset INT_STUBS+3F8h>, 100h	; FEh
	GATE	<offset INT_STUBS+3FCh>, 100h	; FFh
KIDT	ends

KDATA	segment para public 'CODE'
	assume	cs:KDATA
; KDATA: the kernel's data (selector 38h, SEL_KERNEL_DATA). The first 92h bytes are the driver's
; parameters, copied in at start over the values here; the kernel's own variables, gates and
; tables, its messages (PRINT_DOLLAR strings) and its INT 21h dispatch tables follow.
; 00h: the driver's parameters for the kernel (DRIVER_DATA from A1h, through the communication
; area's 58h), 92h bytes copied in at start; these values are overwritten then
KD_PARAMS	db	4, 2, 2, 2, 2, 0, 0
; machine flags from the driver (its PARAM_SYSTEM_FLAGS); bit 4 and bits 60h make start install
; extra IDT entries
KD_MACHINE_FLAGS	dw	2
	db	19h dup (0)
KD_QUERY_MODE	db	0	; INT21_2B_KERNEL_QUERY answers CH 2 when set, else 1 (inferred)
	db	0, 1, 1, 0
; kernel option flags from the driver; 10h (bit 4) turns tracing on; 1 (bit 0) makes
; INT21_PM_HANDLER print each INT 21h call from outside ring 0
KD_OPTION_FLAGS	dw	10h
KD_CODE_FLAG	db	0	; copied at start to CODE_FLAG in KERNEL_SELECTORS
; the default of the exec requests' mode byte (EXEC_FLAGS+1 and the like), 1 when the YO
; header's flag bit 1 is set
KD_EXEC_MODE	db	1
	db	0, 0, 0, 1, 0
; when set, a started program is given a real mode PSP from the base (SET_TASK_REAL_PSP) and
; handles below 5 are closed in DOS too (inferred)
KD_REAL_PSP_MODE	db	1
; extra memory size allocated for a loaded program (its environment), set from an exec request
KD_EXEC_EXTRA_SIZE	dw	400h
	db	0, 0, 0, 40h, 0, 0, 50h, 0, 0, 60h, 0, 0, 70h, 0, 0, 0, 0, 0, 0D0h
; linear address where the kernel's free memory starts (the driver's PARAM_POOL_NEXT)
KD_FREE_LINEAR	dd	0
KD_KEEP_INT68_GATES	db	0	; when set, INSTALL_INT68_GATES leaves IDT gates 68h to 6Bh as they are
KD_QUERY_WORD	dw	200h	; the word INT21_2B_KERNEL_QUERY answers in BX
	db	0, 0, 40h, 0, 1, 0, 0
; nonzero to fail an unsupported DOS or BIOS call with carry instead of stopping
KD_DOS_ERROR_RETURN	db	1
	db	0, 1
; linear base of the extended memory region given by the driver (its PARAM_POOL_BASE)
KD_EXT_MEMORY_BASE	dd	0
KD_EXT_MEMORY_SIZE	dd	0	; size in bytes of that region (PARAM_POOL_SIZE)
	db	40h
KD_KERNEL_OPTIONS	dw	0	; copied at start to OPTION_WORD in KERNEL_SELECTORS
	db	0, 0, 3Ch, 0
; real mode paragraph of the conventional memory block the driver took for the kernel's pool
; (the driver's PARAM_LOW_MEM_SEG)
DOS_BUFFER_SEGMENT	dw	0
DOS_BUFFER_KB	dw	0	; size of that block in kilobytes, zero when there is none (PARAM_LOW_MEM_TAKEN)
; number of descriptors in a task LDT, the bound when selectors are searched or allocated
LDT_ENTRY_COUNT	dw	1000h
	db	21h dup (0)
TRACE_SCREEN_SEL	dw	0	; selector of the screen buffer the trace characters are written to
; the last offset for trace characters (inferred: TRACE_CHAR reads 8Fh after loading DS with
; the screen selector)
KD_TRACE_SCREEN_END	dw	0
	db	0
	db	5 dup (0)	; the kernel's own variables
; stack pointer of the request loop, saved before a request runs and restored when it ends
DISPATCH_SAVED_SP	dw	0
	db	2 dup (0)
DISPATCH_SAVED_SS	dw	0	; stack segment of the request loop
RUNNING_PROGRAM_COUNT	dw	0	; number of programs started and not yet ended
; four interrupt gates not referenced by address here (to INT10_VIDEO_HANDLER,
; INT16_KEYBOARD_HANDLER, stub 6Ah, PORT_IO_INT_HANDLER)
KD_SPARE_GATES	label	byte
	GATE	<offset INT10_VIDEO_HANDLER>, 20h
	GATE	<offset INT16_KEYBOARD_HANDLER>, 20h
	GATE	<offset INT_STUBS+1A8h>, 100h
	GATE	<offset PORT_IO_INT_HANDLER>, 20h
; the gates for INT 68h to 6Bh, which INSTALL_INT68_GATES copies into the IDT (from
; LOAD_PROGRAM)
KD_INT68_GATES	label	byte
	GATE	<offset INT_STUBS+1A0h>, 100h
	GATE	<offset INT_STUBS+1A4h>, 100h
	GATE	<offset INT_STUBS+1A8h>, 100h
	GATE	<offset INT_STUBS+1ACh>, 100h
; seven interrupt gates for vectors 11h to 17h, copied into the IDT when flag bit 4 is set
BIOS_INT_GATES	label	byte
	GATE	<offset INT_STUBS+44h>, 100h
	GATE	<offset INT_STUBS+48h>, 100h
	GATE	<offset INT_STUBS+4Ch>, 100h
	GATE	<offset INT_STUBS+50h>, 100h
	GATE	<offset INT_STUBS+54h>, 100h
	GATE	<offset INT_STUBS+58h>, 100h
	GATE	<offset INT_STUBS+5Ch>, 100h
INT42_GATE	label	byte	; interrupt gate for vector 42h, copied into the IDT when flag bits 60h are set
	GATE	<offset INT_STUBS+108h>, 100h
	db	0
; the PSP BUILD_TASK_PSP copies into a new program's PSP: INT 20h, a far call to
; 20h:PSP_CALL5_ENTRY at 5, and at 26h and 3Fh to 53h short stubs calling INT 21h functions F1h, F2h
; and CCh
PSP_TEMPLATE	db	0CDh, 20h, 0, 0, 0, 9Ah
	dw	offset PSP_CALL5_ENTRY, 20h
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8Bh, 0E8h, 0B4h, 0F1h
	db	0CDh, 21h, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0CFh, 53h, 8Ah, 0FCh, 0B4h, 0F2h, 0CDh, 21h, 8Ah, 0E7h, 5Bh, 0CBh, 6
	db	0, 50h, 0B4h, 0CCh, 0CDh, 21h, 0CBh, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
	db	1200h dup (0)
MSG_VECTOR_CHANGE	db	'Vector change $'
MSG_VECTOR_CHANGE_END	db	20h, 0Dh, 0Ah, 24h
	db	0Dh dup (0)
MSG_FREE_BYTES	db	'free_bytes called in OS286', 0Dh, 0Ah, 24h
MSG_ZERO_64K	db	'cannot zero more than 64K bytes in mm386 at present$'
MSG_ZERO_64K_END	db	20h, 0Dh, 0Ah, 24h
	db	0Bh dup (0)
MSG_HVID386	db	'hvid386 - INPUT - terminated for test purposes$'
MSG_HVID386_END	db	20h, 0Dh, 0Ah, 24h
	db	0Dh dup (0)
CRITICAL_ERROR_FLAG	db	0	; set when a critical request failed, so the file operation stops
; INT21_TABLE: INT21_DISPATCH's handler for each INT 21h function 00h to 94h (the entry for 94h is
; INT21_EXT_TABLE's first)
INT21_TABLE	dw	offset INT21_00_4C_TERMINATE
	dw	offset PASS_TO_DOS_CRITICAL	; 01h
	dw	offset INT21_PASS_REGISTERS	; 02h
	dw	offset PASS_TO_DOS_CRITICAL	; 03h
	dw	offset INT21_PASS_REGISTERS	; 04h
	dw	offset INT21_PASS_REGISTERS	; 05h
	dw	offset DOS_DIRECT_CONSOLE_IO	; 06h
	dw	offset PASS_TO_DOS_CRITICAL	; 07h
	dw	offset PASS_TO_DOS_CRITICAL	; 08h
	dw	offset INT21_09_PRINT_STRING	; 09h
	dw	offset DOS_BUFFERED_INPUT	; 0Ah
	dw	offset PASS_TO_DOS	; 0Bh
	dw	offset DOS_FLUSH_AND_INPUT	; 0Ch
	dw	offset INT21_PASS_REGISTERS	; 0Dh
	dw	offset PASS_TO_DOS	; 0Eh
	dw	offset INT21_FCB_CALL	; 0Fh
	dw	offset INT21_FCB_CALL	; 10h
	dw	offset INT21_FCB_FIND	; 11h
	dw	offset INT21_FCB_FIND	; 12h
	dw	offset INT21_FCB_CALL	; 13h
	dw	offset INT21_FCB_READ	; 14h
	dw	offset INT21_FCB_WRITE	; 15h
	dw	offset INT21_FCB_CALL	; 16h
	dw	offset INT21_FCB_CALL	; 17h
	dw	offset INT21_UNSUPPORTED	; 18h
	dw	offset PASS_TO_DOS	; 19h
	dw	offset INT21_1A_SET_DTA	; 1Ah
	dw	offset INT21_ALLOC_INFO	; 1Bh
	dw	offset INT21_ALLOC_INFO	; 1Ch
	dw	offset INT21_UNSUPPORTED	; 1Dh
	dw	offset INT21_UNSUPPORTED	; 1Eh
	dw	offset INT21_UNSUPPORTED	; 1Fh
	dw	offset INT21_UNSUPPORTED	; 20h
	dw	offset INT21_FCB_READ	; 21h
	dw	offset INT21_FCB_WRITE	; 22h
	dw	offset INT21_FCB_CALL	; 23h
	dw	offset INT21_FCB_CALL	; 24h
	dw	offset INT21_25_SET_VECTOR	; 25h
	dw	offset INT21_26_CREATE_PSP	; 26h
	dw	offset INT21_27_RANDOM_BLOCK_READ	; 27h
	dw	offset FCB_RANDOM_BLOCK_WRITE	; 28h
	dw	offset INT21_29_PARSE_NAME	; 29h
	dw	offset PASS_TO_DOS	; 2Ah
	dw	offset INT21_2B_KERNEL_QUERY	; 2Bh
	dw	offset PASS_TO_DOS	; 2Ch
	dw	offset PASS_TO_DOS	; 2Dh
	dw	offset INT21_PASS_REGISTERS	; 2Eh
	dw	offset INT21_2F_GET_DTA	; 2Fh
	dw	offset INT21_30_GET_VERSION	; 30h
	dw	offset INT21_UNSUPPORTED	; 31h
	dw	offset INT21_UNSUPPORTED	; 32h
	dw	offset PASS_TO_DOS	; 33h
	dw	offset INT21_UNSUPPORTED	; 34h
	dw	offset DOS_GET_PM_VECTOR	; 35h
	dw	offset INT21_36_DISK_FREE	; 36h
	dw	offset PASS_TO_DOS	; 37h
	dw	offset INT21_38_COUNTRY_INFO	; 38h
	dw	offset INT21_PATH_CALL	; 39h
	dw	offset INT21_PATH_CALL	; 3Ah
	dw	offset INT21_PATH_CALL	; 3Bh
	dw	offset INT21_PATH_CALL	; 3Ch
	dw	offset INT21_3D_OPEN	; 3Dh
	dw	offset INT21_3E_CLOSE	; 3Eh
	dw	offset INT21_3F_READ	; 3Fh
	dw	offset INT21_40_WRITE	; 40h
	dw	offset INT21_PATH_CALL	; 41h
	dw	offset PASS_TO_DOS	; 42h
	dw	offset INT21_PATH_CALL	; 43h
	dw	offset INT21_FUNC_44_IOCTL	; 44h
	dw	offset PASS_TO_DOS	; 45h
	dw	offset PASS_TO_DOS	; 46h
	dw	offset INT21_47_GET_CWD	; 47h
	dw	offset INT21_48_ALLOC_MEMORY	; 48h
	dw	offset INT21_49_FREE_SEGMENT	; 49h
	dw	offset INT21_4A_RESIZE_MEMORY	; 4Ah
	dw	offset INT21_4B_EXEC	; 4Bh
	dw	offset INT21_00_4C_TERMINATE	; 4Ch
	dw	offset INT21_4D_GET_RETURN_CODE	; 4Dh
	dw	offset INT21_4E_FIND_FIRST	; 4Eh
	dw	offset INT21_4F_FIND_NEXT	; 4Fh
	dw	offset INT21_50_SET_PSP	; 50h
	dw	offset INT21_51_62_GET_PSP	; 51h
	dw	offset INT21_52_LIST_OF_LISTS	; 52h
	dw	offset INT21_UNSUPPORTED	; 53h
	dw	offset PASS_TO_DOS	; 54h
	dw	offset INT21_UNSUPPORTED	; 55h
	dw	offset INT21_56_RENAME	; 56h
	dw	offset PASS_TO_DOS	; 57h
	dw	offset INT21_58_63_IGNORE	; 58h
	dw	offset INT21_59_EXT_ERROR	; 59h
	dw	offset INT21_5A_CREATE_TEMP	; 5Ah
	dw	offset INT21_PATH_CALL	; 5Bh
	dw	offset INT21_5C_LOCK	; 5Ch
	dw	offset PASS_TO_DOS	; 5Dh
	dw	offset INT21_FUNC_5E_HANDLER	; 5Eh
	dw	offset INT21_5F_REDIRECTION	; 5Fh
	dw	offset INT21_60_TRUENAME	; 60h
	dw	offset INT21_UNSUPPORTED	; 61h
	dw	offset INT21_51_62_GET_PSP	; 62h
	dw	offset INT21_58_63_IGNORE	; 63h
	dw	offset INT21_UNSUPPORTED	; 64h
	dw	offset INT21_65_EXT_COUNTRY_INFO	; 65h
	dw	offset PASS_TO_DOS	; 66h
	dw	offset PASS_TO_DOS	; 67h
	dw	offset PASS_TO_DOS	; 68h
	dw	offset INT21_UNSUPPORTED	; 69h
	dw	offset INT21_UNSUPPORTED	; 6Ah
	dw	offset INT21_UNSUPPORTED	; 6Bh
	dw	offset INT21_UNSUPPORTED	; 6Ch
	dw	offset INT21_UNSUPPORTED	; 6Dh
	dw	offset INT21_UNSUPPORTED	; 6Eh
	dw	offset INT21_UNSUPPORTED	; 6Fh
	dw	offset INT21_UNSUPPORTED	; 70h
	dw	offset INT21_UNSUPPORTED	; 71h
	dw	offset INT21_UNSUPPORTED	; 72h
	dw	offset INT21_UNSUPPORTED	; 73h
	dw	offset INT21_UNSUPPORTED	; 74h
	dw	offset INT21_UNSUPPORTED	; 75h
	dw	offset INT21_UNSUPPORTED	; 76h
	dw	offset INT21_UNSUPPORTED	; 77h
	dw	offset INT21_UNSUPPORTED	; 78h
	dw	offset INT21_UNSUPPORTED	; 79h
	dw	offset INT21_UNSUPPORTED	; 7Ah
	dw	offset INT21_UNSUPPORTED	; 7Bh
	dw	offset INT21_UNSUPPORTED	; 7Ch
	dw	offset INT21_UNSUPPORTED	; 7Dh
	dw	offset INT21_UNSUPPORTED	; 7Eh
	dw	offset INT21_UNSUPPORTED	; 7Fh
	dw	offset INT21_80	; 80h
	dw	offset INT21_81	; 81h
	dw	offset INT21_82_83_84_93	; 82h
	dw	offset INT21_82_83_84_93	; 83h
	dw	offset INT21_82_83_84_93	; 84h
	dw	offset INT21_85_86	; 85h
	dw	offset INT21_85_86	; 86h
	dw	offset INT21_87	; 87h
	dw	offset INT21_88	; 88h
	dw	offset INT21_89	; 89h
	dw	offset INT21_UNSUPPORTED	; 8Ah
	dw	offset INT21_UNSUPPORTED	; 8Bh
	dw	offset INT21_UNSUPPORTED	; 8Ch
	dw	offset INT21_UNSUPPORTED	; 8Dh
	dw	offset INT21_8E_94_E0	; 8Eh
	dw	offset INT21_8F_E1	; 8Fh
	dw	offset MOVE_MEMORY_BY_KIND	; 90h
	dw	offset INT21_91	; 91h
	dw	offset INT21_92_FREE_SEGMENT_DX	; 92h
	dw	offset INT21_82_83_84_93	; 93h
INT21_EXT_TABLE	dw	offset INT21_8E_94_E0	; the handlers of functions E0h to F6h, the extender's
	dw	offset INT21_8F_E1	; E1h
	dw	offset INT21_E2	; E2h
	dw	offset INT21_E3	; E3h
	dw	offset INT21_E4	; E4h
	dw	offset INT21_E5	; E5h
	dw	offset INT21_E6	; E6h
	dw	offset INT21_E7	; E7h
	dw	offset INT21_E8	; E8h
	dw	offset SET_SELECTOR_ATTRIBUTES	; E9h
	dw	offset INT21_EA	; EAh
	dw	offset INT21_UNSUPPORTED	; EBh
	dw	offset MOVE_BLOCK_SI_DI	; ECh
	dw	offset INT21_ED	; EDh
	dw	offset INT21_EE	; EEh
	dw	offset INT21_EF	; EFh
	dw	offset INT21_F0	; F0h
	dw	offset INT21_UNSUPPORTED	; F1h
	dw	offset INT21_F2_CASE_MAP	; F2h
	dw	offset SET_MSW_FPU_BITS	; F3h
	dw	offset INT21_F4	; F4h
	dw	offset INT21_F5	; F5h
	dw	offset INT21_F6	; F6h
MSG_INT21_AX	db	'int 21h AX=$'
MSG_AT	db	40h, 24h
MSG_BX_DX	db	' BX-DX $'
MSG_DS_ES	db	' DS,ES $'
MSG_INT21_END	db	20h, 0Dh, 0Ah, 24h
	db	7 dup (0)
COMSPEC_NAME	db	'COMSPEC='	; the string searched for in the task environment
	db	108h dup (0)
MSG_GP_AT	db	'GP at $'
MSG_EC	db	'EC $'
MSG_GP_AT_END	db	20h, 0Dh, 0Ah, 24h
	db	0
MSG_COMMAND	db	'Command $'
MSG_COMMAND_END	db	20h, 0Dh, 0Ah, 24h
	db	13h dup (0)
; the table of named 32-bit values: 32 entries of 13 bytes (an in-use byte, the name of up to
; 8 characters, the value's offset and segment words)
NAME_TABLE	db	1A0h dup (0)
NAME_BUFFER	db	10h dup (0)	; where NAME_TABLE_REQUEST copies the caller's name
; 16 exception handler entries of 8 bytes (offset, unused word, selector, owner TSS), cleared
; by EXCEPTION_TABLE_INIT, which makes the first A3h:EXCEPTION_DEFAULT_IRET (an iret)
EXCEPTION_HANDLERS	db	80h dup (0)
	db	10h dup (0)
MSG_UNKNOWN_ERROR	db	'Unknown error', 0Dh, 0Ah, 24h
MSG_BUGINF	db	'Buginf', 0Dh, 0Ah, 24h
MSG_BUGCHECK	db	'Bugcheck', 0Dh, 0Ah, 24h
MSG_BUGHALT	db	'Bughalt', 0Dh, 0Ah, 24h
BUG_MESSAGES	dw	offset MSG_UNKNOWN_ERROR	; the four messages above, printed by BUG_PRINT
	dw	offset MSG_BUGINF
	dw	offset MSG_BUGCHECK
	dw	offset MSG_BUGHALT
	db	0Ah dup (0)
MSG_INT25	db	'disk386: int 25 handling not supported ', 0Dh, 0Ah, 24h
	db	6 dup (0)
KDATA	ends

KSTUBS	segment para public 'CODE'
	assume	cs:KSTUBS
; INT_STUBS: an entry for each of the 256 interrupts (the IDT's gates of selector 100h point
; here): each calls INT_COMMON, which tells the interrupt by the return address.
INT_STUBS:
	rept	256
	nop
	call	INT_COMMON
	endm
INT_COMMON:	db	0EAh	; jmp far 100h:INT_STUB_REFLECT
	dw	offset INT_STUB_REFLECT, 100h
ISR_STUB_RETURN	equ	2	; after push bp: the INT_STUBS entry's return address, swapped with BX
; INT_STUB_REFLECT: Common tail of the 256 INT_STUBS entries. It turns the stub's return address
; into BX = interrupt number times 4, then jumps far to REFLECT_IRQ_IRET, which reflects the
; interrupt to its real-mode vector (REFLECT_IRQ) and returns with iret.
INT_STUB_REFLECT:	push	bp
	mov	bp, sp
	xchg	word ptr [bp+ISR_STUB_RETURN], bx
	db	81h, 0EBh, 4, 0	; sub bx, 4 with a word immediate (TASM writes 83h)
	pop	bp
	db	0EAh	; jmp far 20h:REFLECT_IRQ_IRET
	dw	offset REFLECT_IRQ_IRET, 20h
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
; NAME_TABLE_REQUEST: INT 21h function F6h (INT21_F6, far through selector 100h, BP the REG_FRAME):
; the name at DS:SI (the caller's SI) copied, up to 8 characters, to NAME_BUFFER+1, then by the
; caller's AL: 0 adds the name, 1 sets its value from CX (segment word) and DX (offset word), 2
; returns the value in CX and DX, 3 removes it. Carry in the frame's flags reports failure (and
; any other AL).
NAME_TABLE_REQUEST:	push	es
	push	ds
	mov	si, word ptr [bp+FR_SI]
	mov	ax, 38h
	mov	es, ax
	mov	di, offset NAME_BUFFER
	lea	di, [di+NE_NAME]
	xor	cx, cx
	cld
@@1:	lodsb
	nop
	stosb
	inc	cx
	cmp	cx, 8
	je	@@2
	cmp	al, 0
	jne	@@1
@@2:	push	es
	pop	ds
	mov	si, offset NAME_BUFFER
	lea	si, [si+NE_NAME]
	mov	ax, word ptr [bp+FR_AX]
	cmp	al, 0
	jne	@@3
	call	ADD_NAMED_ENTRY
	jb	@@8
	jmp	@@7
@@3:	cmp	al, 1
	jne	@@4
	mov	ax, word ptr [bp+FR_CX]
	mov	bx, word ptr [bp+FR_DX]
	call	NAME_TABLE_SET_VALUE
	jb	@@8
	jmp	@@7
@@4:	cmp	al, 2
	jne	@@5
	call	GET_NAMED_ENTRY_VALUE
	jb	@@8
	mov	word ptr [bp+FR_CX], ax
	mov	word ptr [bp+FR_DX], bx
	jmp	@@7
@@5:	cmp	al, 3
	jne	@@6
	call	DELETE_NAME_ENTRY
	jb	@@8
	jmp	@@7
@@6:	jmp	@@8
@@7:	and	word ptr [bp+FR_FLAGS], -2
	jmp	@@9
@@8:	or	word ptr [bp+FR_FLAGS], 1
	jmp	short @@9
@@9:	pop	ds
	pop	es
	retf
; NAME_TABLE_PACKET_SERVICE: the name table service for a packet (base request KRQ_NAMED_VALUE,
; KSERVE_NAMED_VALUE, far through selector 100h): the name at DS:SI (the packet's data area;
; DS = ES), PK_FUNCTION 0 adds it, 1 sets its value from PK_CX (segment word) and PK_DX (offset
; word), 2 returns the value in them, 3 removes it; PK_AX gets 0, or 3Ch on failure (a function
; above 3 does nothing and reports 0).
NAME_TABLE_PACKET_SERVICE:	push	es
	push	di
	push	ds
	push	si
	push	ax
	push	bx
	push	cx
	push	dx
	push	es
	pop	ds
	mov	ax, word ptr es:[di+PK_FUNCTION]
	cmp	ax, 0
	jne	@@1
	call	ADD_NAMED_ENTRY
	jmp	@@5
@@1:	cmp	ax, 1
	jne	@@2
	mov	ax, word ptr es:[di+PK_CX]
	mov	bx, word ptr es:[di+PK_DX]
	call	NAME_TABLE_SET_VALUE
	jmp	@@5
@@2:	cmp	ax, 2
	jne	@@4
	call	GET_NAMED_ENTRY_VALUE
	jb	@@3
	mov	word ptr es:[di+PK_CX], ax
	mov	word ptr es:[di+PK_DX], bx
	clc
@@3:	jmp	@@5
@@4:	cmp	ax, 3
	jne	@@5
	call	DELETE_NAME_ENTRY
@@5:	jae	@@6
	mov	word ptr es:[di+PK_AX], 3Ch
	jmp	@@7
@@6:	mov	word ptr es:[di+PK_AX], 0
@@7:	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	si
	pop	ds
	pop	di
	pop	es
	retf
; ADD_NAMED_ENTRY: Adds the name at DS:SI (up to 8 bytes) to the 13 byte name table at
; NAME_TABLE. Fails with carry set if the name is already there or no slot is free. Otherwise
; marks a free slot used and copies the name into it.
ADD_NAMED_ENTRY:	push	es
	push	di
	call	FIND_NAME_ENTRY
	jb	@@1
	stc
	jmp	short @@4
@@1:	call	FIND_FREE_NAME_SLOT
	jb	@@4
	mov	byte ptr es:[di+NE_USED], 1
	lea	di, [di+NE_NAME]
	xor	cx, cx
	cld
@@2:	lodsb
	stosb
	inc	cx
	cmp	cx, 8
	je	@@3
	cmp	al, 0
	jne	@@2
@@3:	clc
@@4:	pop	di
	pop	es
	ret
; NAME_TABLE_SET_VALUE: Finds the named entry for the name at DS:SI in the 8 character name
; table (NAME_TABLE) and stores the far value AX:BX in it (NE_*).
; Carry set if the name is not found. Subfunction 1 of the name table service.
NAME_TABLE_SET_VALUE:	push	es
	push	di
	call	FIND_NAME_ENTRY
	jb	@@1
	mov	word ptr es:[di+NE_VALUE_OFF], bx
	mov	word ptr es:[di+NE_VALUE_SEG], ax
	clc
@@1:	pop	di
	pop	es
	ret
; GET_NAMED_ENTRY_VALUE: Finds the entry named at DS:SI in the name table (via
; FIND_NAME_ENTRY) and returns its stored doubleword: the segment in AX, the offset in BX. Carry set
; if the name is not found.
GET_NAMED_ENTRY_VALUE:	push	es
	push	di
	call	FIND_NAME_ENTRY
	jb	@@1
	mov	ax, word ptr es:[di+NE_VALUE_SEG]
	mov	bx, word ptr es:[di+NE_VALUE_OFF]
	clc
@@1:	pop	di
	pop	es
	ret
; DELETE_NAME_ENTRY: Subfunction 3 of the named entry service. Looks up the name at DS:SI in the
; 13 byte entry table NAME_TABLE and clears the entry's first byte. Carry set if the name is
; not found.
DELETE_NAME_ENTRY:	push	es
	push	di
	call	FIND_NAME_ENTRY
	jb	@@1
	mov	byte ptr es:[di+NE_USED], 0
	clc
@@1:	pop	di
	pop	es
	ret
; FIND_NAME_ENTRY: the name at DS:SI looked up in NAME_TABLE (13-byte entries: an in
; use byte, the name and a dword value): CX = its length with the ending 0, at most 8 (never 0, so
; the test for an empty name at (*1) is never true), compared with each used entry's name; ES:DI
; the entry with carry clear, carry set when none matches. A bug at (*2): a match is taken from
; CX 0 after repe cmpsb, which is also so when only the last byte differs, so a name matches any
; entry it is a prefix of (and the empty name the first used entry).
FIND_NAME_ENTRY:	push	ax
	push	bx
	push	cx
	push	ds
	push	si
	cld
	mov	ax, 38h
	mov	es, ax
	mov	di, offset NAME_TABLE
	xor	bx, bx
@@1:	inc	bx
	cmp	bx, 8
	je	@@2
	cmp	byte ptr [bx+si-1], 0
	jne	@@1
@@2:	mov	cx, bx
	cmp	cx, 0	; (*1)
	jne	@@3
	stc
	jmp	@@8
@@3:	cmp	di, offset NAME_BUFFER
	jae	@@7
	cmp	byte ptr es:[di+NE_USED], 0
	je	@@6
	push	si
	push	di
	push	cx
	lea	di, [di+NE_NAME]
@@4:	repe	cmpsb
	cmp	cx, 0	; (*2)
	jne	@@5
	clc
	pop	cx
	pop	di
	pop	si
	jmp	@@8
@@5:	pop	cx
	pop	di
	pop	si
@@6:	add	di, size NAME_ENTRY
	jmp	short @@3
@@7:	stc
@@8:	pop	si
	pop	ds
	pop	cx
	pop	bx
	pop	ax
	ret
; FIND_FREE_NAME_SLOT: Scans the 32 entries of 13 bytes at NAME_TABLE for one whose first byte is
; zero. On success it returns ES:DI pointing at the free entry with CF clear. It sets CF if the
; table is full.
FIND_FREE_NAME_SLOT:	push	ax
	push	bx
	mov	ax, 38h
	mov	es, ax
	mov	di, offset NAME_TABLE
	xor	bx, bx
@@1:	cmp	bx, 1A0h
	jae	@@2
	cmp	byte ptr es:[bx+di], 0
	je	@@3
	add	bx, size NAME_ENTRY
	jmp	short @@1
@@2:	stc
	jmp	short @@4
@@3:	add	di, bx
	clc
@@4:	pop	bx
	pop	ax
	ret
	db	0, 0, 0, 0, 0, 0, 0, 0
KSTUBS	ends

KCODE	segment para public 'CODE'
	assume	cs:KCODE
; start: the kernel's entry: jumps over KERNEL_SELECTORS (the start-up table of segment words and
; selectors) to the start-up code.
start:	jmp	short @@1

; KERNEL_SELECTORS: the paragraphs of the kernel's segments, then the selectors the code loads
; through cs: (from +19, at odd offsets).
KERNEL_SELECTORS	db	90h, 90h
	dw	KIDT
	dw	KDATA
	dw	KSTUBS
	dw	KCODE
	dw	KCODE
	dw	KBSS
; +14: the kernel's re-entry offset (KERNEL_REENTRY), which the driver copies to COMM_KERNEL_ENTRY
	dw	offset KERNEL_REENTRY
CODE_FLAG	db	0	; +16: copied at start from KD_CODE_FLAG; nothing here reads it
OPTION_WORD	dw	0	; +17: the options, copied at start from the kernel data's 60h (KD_KERNEL_OPTIONS
			; through the code alias); GET_PACKET tests bit 0
SEL_GDT_ALIAS	dw	8	; +19: the GDT as data, for editing descriptors
SEL_WINDOW	dw	30h	; +21: a scratch selector SET_WINDOW_BASE points where it is needed
SEL_IDT_ALIAS	dw	60h	; +23: the IDT as data, for writing gates
SEL_KERNEL_DATA	dw	38h	; +25: the kernel's data (KDATA)
SEL_KERNEL_CODE_ALIAS	dw	48h	; +27: a writable alias of the kernel's code (KCODE)
SEL_COMM_AREA	dw	28h	; +29: the communication area shared with the driver
SEL_KERNEL_STACK	dw	90h	; +31: the start-up stack
	dw	68h	; +33: not loaded through this table
@@1:	cli
	xor	sp, sp
	mov	ss, word ptr cs:SEL_KERNEL_STACK
	mov	sp, 100h
	xor	si, si
	xor	di, di
	xor	cx, cx
	mov	ds, word ptr cs:SEL_COMM_AREA
	mov	si, 58h
	mov	es, word ptr cs:SEL_KERNEL_DATA
	mov	di, 0
	mov	cx, 92h
	call	COPY_BYTES
	mov	byte ptr ds:[COMM_PROTECTED_READY], 0
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	al, byte ptr es:[KD_CODE_FLAG]
	mov	byte ptr ds:[CODE_FLAG], al
	mov	ax, word ptr es:[KD_KERNEL_OPTIONS]
	mov	word ptr ds:[OPTION_WORD], ax
	mov	es, word ptr cs:SEL_COMM_AREA
	call	COMM_AREA_INIT
	mov	word ptr es:[COMM_GDT_ALIAS_SEL], 8
	mov	word ptr es:[COMM_AREA_SEL], 28h
	mov	ax, offset CALLBACK_RETURN
	mov	ds, word ptr cs:SEL_GDT_ALIAS
	mov	si, 0A8h
	mov	word ptr [si+G_OFFSET], ax
	mov	byte ptr [si+G_COUNT], 1
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	test	word ptr ds:[KD_MACHINE_FLAGS], 4
	je	@@2
	push	ds
	push	es
	mov	cx, 1Ch
	nosmart
	lea	si, ds:[BIOS_INT_GATES]
	smart
	mov	di, 88h
	mov	es, word ptr cs:SEL_IDT_ALIAS
	cld
	rep movsw
	pop	es
	pop	ds
@@2:	test	word ptr ds:[KD_MACHINE_FLAGS], 60h
	je	@@3
	push	ds
	push	es
	mov	cx, 4
	nosmart
	lea	si, ds:[INT42_GATE]
	smart
	mov	di, 210h
	mov	es, word ptr cs:SEL_IDT_ALIAS
	cld
	rep movsw
	pop	es
	pop	ds
@@3:	call	SET_DRIVER_JUMP
	call	SWITCH_TO_DRIVER
	cli
	mov	byte ptr es:[COMM_TSS386], 0
	call	ADD_EXT_MEMORY_REGION
	call	DETECT_FPU
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	call	ADD_DOS_BLOCK_REGION
	call	ALLOC_TSS
	jae	@@5
	TRACE	TM_CONTROL_TASK_FAILED
	call	TRACE_ENABLED
	jb	@@4
	TRACE	TM_CANNOT_CONTINUE
	jmp	ABORT_TO_KERNEL
@@4:	int	3
@@5:	ltr	ax
	mov	byte ptr es:[COMM_PROTECTED_READY], 1
	mov	word ptr es:[COMM_KERNEL_TSS], ax
	mov	word ptr es:[COMM_CLIENT_TSS], ax
	call	TASK_STACK
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	word ptr ds:[DISPATCH_SAVED_SP], sp
	mov	word ptr ds:[DISPATCH_SAVED_SS], ss
	jmp	KERNEL_MAIN_LOOP

; INSTALL_INT68_GATES: the four gates at SI in the kernel data (KD_INT68_GATES, from LOAD_PROGRAM
; (*1)) copied into the IDT for INT 68h to 6Bh (16 words at 340h through the IDT alias), unless
; KD_KEEP_INT68_GATES is set.
INSTALL_INT68_GATES:	push	ds
	push	es
	push	di
	push	cx
	mov	cx, 10h
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	cmp	byte ptr ds:[KD_KEEP_INT68_GATES], 0
	jne	@@1
	mov	di, 340h
	mov	es, word ptr cs:SEL_IDT_ALIAS
	cld
	rep movsw
@@1:	pop	cx
	pop	di
	pop	es
	pop	ds
	ret

; The memory regions: MEM_REGION_TABLE holds each region's linear base (a dword each, a zero
; entry ends the list), FREE_HINT where the next allocation starts looking; then the join
; lock count and COMPACT_ALLOWED. RG_LO and RG_HI are an entry's low and high words, RG_NEXT the
; next entry.
RG_LO	equ	0
RG_HI	equ	2
RG_NEXT	equ	4
MEM_REGION_TABLE	dd	4 dup (0)	; 150h
FREE_HINT	dd	0	; the linear address of the last split free block
; while nonzero FREE_LINEAR does not join free blocks; when JOIN_LOCK lowers it to zero they
; are joined (JOIN_FREE_BLOCKS)
JOIN_LOCK_COUNT	db	0
; nonzero lets ALLOCATE_LINEAR compact memory (COMPACT_IF_ALLOWED); 0 while a child runs
; (SET_COMPACT_ALLOWED)
COMPACT_ALLOWED	dw	1

; INT21_E5: INT 21h function E5h (from INT21_EXT_TABLE), by AL: 0 the order of the first two
; memory regions (SET_REGION_ORDER), 1 the linear memory compacted (COMPACT_MEMORY), 2 a data
; selector for the task's LDT (ALIAS_TASK_LDT), 3 that and one for its SEG_INFO table
; (ALIAS_TASK_TABLES); FR_AX gets 0 (AL 0, 1), the LDT alias (2, 3) or 101h for any other AL.
INT21_E5:	mov	ax, word ptr [bp+FR_AX]
	cmp	al, 0
	jne	@@1
	call	SET_REGION_ORDER
	mov	ax, 0
	jmp	@@5
@@1:	cmp	al, 1
	jne	@@2
	call	COMPACT_MEMORY
	mov	ax, 0
	jmp	@@5
@@2:	cmp	al, 2
	jne	@@3
	call	ALIAS_TASK_LDT
	jmp	@@5
@@3:	cmp	al, 3
	jne	@@4
	call	ALIAS_TASK_TABLES
	jmp	@@5
@@4:	mov	ax, 101h
@@5:	mov	word ptr [bp+FR_AX], ax
	ret

; SET_COMPACT_ALLOWED: COMPACT_ALLOWED (1 at start) exchanged with AX; INT21_4B_RUN_CHILD sets it
; to 0 while a child runs, so that ALLOCATE_LINEAR does not compact memory meanwhile.
SET_COMPACT_ALLOWED:	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	xchg	word ptr ds:[COMPACT_ALLOWED], ax
	pop	ds
	ret

; ADD_MEMORY_REGION: the linear memory at AX:BX, CX:DX bytes, added to the pool as a region: its
; base put in MEM_REGION_TABLE (in the zero entry that ends it, or in place of the last entry,
; which moves up one), and a free block header written at it through the window (MEMBLK_SIZE
; CX:DX less 10h, signature 53h, owner 0).
ADD_MEMORY_REGION:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	ds
	push	cx
	push	dx
	push	ax
	push	bx
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	nosmart
	lea	si, ds:[MEM_REGION_TABLE]
	smart
@@1:	mov	bx, word ptr [si]
	mov	ax, word ptr [si+RG_HI]
	or	ax, bx
	je	@@2
	add	si, 4
	jmp	@@1
@@2:	cmp	si, offset MEM_REGION_TABLE
	je	@@3
	sub	si, 4
	mov	bx, word ptr [si]
	mov	ax, word ptr [si+RG_HI]
	mov	word ptr [si+RG_NEXT+RG_LO], bx
	mov	word ptr [si+RG_NEXT+RG_HI], ax
@@3:	pop	bx
	pop	ax
	mov	word ptr [si], bx
	mov	word ptr [si+RG_HI], ax
	call	SET_WINDOW_BASE
	mov	ds, word ptr cs:SEL_WINDOW
	pop	bx
	pop	ax
	sub	bx, 10h
	sbb	ax, 0
	mov	word ptr ds:[MEMBLK_SIZE], bx
	mov	word ptr ds:[MEMBLK_SIZE+2], ax
	mov	byte ptr ds:[MEMBLK_SIGNATURE], 53h
	mov	word ptr ds:[MEMBLK_OWNER], 0
	pop	ds
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

GEA_LARGEST	equ	-4	; the largest free block size found so far (dword), returned in AX:BX
; LARGEST_FREE_BLOCK: AX:BX = the size of the largest free block of linear memory: every region
; of MEM_REGION_TABLE walked block by block through the memory window (GDT entry 30h, whose base
; is put back at the end), the free blocks' (MEMBLK_OWNER 0) MEMBLK_SIZE compared.
LARGEST_FREE_BLOCK:	push	cx
	push	di
	push	si
	push	ds
	push	bp
	mov	bp, sp
	sub	sp, 4
	mov	ds, word ptr cs:SEL_GDT_ALIAS
	mov	bx, word ptr ds:[GDT_WINDOW_BASE_LO]
	mov	al, byte ptr ds:[GDT_WINDOW_BASE_MID]
	mov	ah, byte ptr ds:[GDT_WINDOW_BASE_HI]
	push	ax
	push	bx
	xor	ax, ax
	mov	word ptr [bp+GEA_LARGEST], ax
	mov	word ptr [bp+GEA_LARGEST+2], ax
	nosmart
	lea	si, ds:[MEM_REGION_TABLE]
	smart
@@1:	mov	bx, word ptr cs:[si]
	mov	ax, word ptr cs:[si+RG_HI]
	mov	cx, ax
	or	cx, bx
	jne	@@2
	jmp	@@8
@@2:	push	ax
	push	bx
	call	SET_WINDOW_BASE
	mov	ds, word ptr cs:SEL_WINDOW
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 52h
	je	@@3
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h
	je	@@3
	jmp	MEMORY_TABLE_ERROR
@@3:	cmp	word ptr ds:[MEMBLK_OWNER], 0
	jne	@@6
	mov	bx, word ptr ds:[MEMBLK_SIZE]
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]
	cmp	ax, word ptr [bp+GEA_LARGEST+2]
	jne	@@4
	cmp	bx, word ptr [bp+GEA_LARGEST]
@@4:	jae	@@5
	mov	bx, word ptr [bp+GEA_LARGEST]
	mov	ax, word ptr [bp+GEA_LARGEST+2]
@@5:	mov	word ptr [bp+GEA_LARGEST], bx
	mov	word ptr [bp+GEA_LARGEST+2], ax
@@6:	pop	bx
	pop	ax
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h
	je	@@7
	add	bx, word ptr ds:[MEMBLK_SIZE]
	adc	ax, word ptr ds:[MEMBLK_SIZE+2]
	add	bx, 10h
	adc	ax, 0
	jmp	@@2
@@7:	add	si, 4
	jmp	@@1
@@8:	pop	bx
	pop	ax
	mov	ds, word ptr cs:SEL_GDT_ALIAS
	mov	word ptr ds:[GDT_WINDOW_BASE_LO], bx
	mov	byte ptr ds:[GDT_WINDOW_BASE_MID], al
	mov	byte ptr ds:[GDT_WINDOW_BASE_HI], ah
	mov	bx, word ptr [bp+GEA_LARGEST]
	mov	ax, word ptr [bp+GEA_LARGEST+2]
	mov	sp, bp
	pop	bp
	pop	ds
	pop	si
	pop	di
	pop	cx
	ret

ALN_SIZE	equ	-4	; the size wanted (dword, AX:BX on entry)
ALN_WINDOW	equ	-8	; the memory window's base on entry (dword), put back at the end
ALN_TABLE_INIT_TRIED	equ	-0Ah	; 1 once JOIN_FREE_BLOCKS has been tried
ALN_COMPACT_TRIED	equ	-0Ch	; 1 once COMPACT_IF_ALLOWED has been tried
; ALLOCATE_LINEAR: AX:BX bytes of linear memory: the FREE_HINT block if it is big enough, else the
; first free block big enough in MEM_REGION_TABLE's regions, retried once after JOIN_FREE_BLOCKS
; and once after COMPACT_IF_ALLOWED; the block is cut to the size (SPLIT_MEMORY_BLOCK) and owned
; by the current TSS (FFFFh before COMM_PROTECTED_READY). Returns AX:BX = the data's linear
; address (header + 10h), carry clear; AX:BX 0 and carry when there is none. The window's base is
; put back.
ALLOCATE_LINEAR:	push	ds
	push	es
	push	cx
	push	dx
	push	di
	push	si
	push	bp
	mov	bp, sp
	sub	sp, 0Ch
	mov	word ptr [bp+ALN_TABLE_INIT_TRIED], 0
	mov	word ptr [bp+ALN_COMPACT_TRIED], 0
	mov	word ptr [bp+ALN_SIZE], bx
	mov	word ptr [bp+ALN_SIZE+2], ax
	mov	ds, word ptr cs:SEL_GDT_ALIAS
	mov	bx, word ptr ds:[GDT_WINDOW_BASE_LO]
	mov	al, byte ptr ds:[GDT_WINDOW_BASE_MID]
	mov	ah, byte ptr ds:[GDT_WINDOW_BASE_HI]
	mov	word ptr [bp+ALN_WINDOW], bx
	mov	word ptr [bp+ALN_WINDOW+2], ax
	mov	bx, word ptr cs:FREE_HINT
	mov	ax, word ptr cs:FREE_HINT+2
	mov	cx, ax
	or	cx, bx
	je	@@2
	call	SET_WINDOW_BASE
	mov	ds, word ptr cs:SEL_WINDOW
	xor	ax, ax
	xor	bx, bx
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	word ptr ds:[FREE_HINT], bx
	mov	word ptr ds:[FREE_HINT+2], ax
	pop	ds
	mov	bx, word ptr ds:[MEMBLK_SIZE]
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]
	cmp	ax, word ptr [bp+ALN_SIZE+2]
	jne	@@1
	cmp	bx, word ptr [bp+ALN_SIZE]
@@1:	jb	@@2
	jmp	@@13
@@2:	nosmart
	lea	si, ds:[MEM_REGION_TABLE]
	smart
@@3:	mov	bx, word ptr cs:[si]
	mov	ax, word ptr cs:[si+RG_HI]
	mov	cx, ax
	or	cx, bx
	jne	@@4
	jmp	@@9
@@4:	push	ax
	push	bx
	call	SET_WINDOW_BASE
	mov	ds, word ptr cs:SEL_WINDOW
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 52h
	je	@@5
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h
	je	@@5
	jmp	MEMORY_TABLE_ERROR
@@5:	cmp	word ptr ds:[MEMBLK_OWNER], 0
	jne	@@7
	mov	bx, word ptr ds:[MEMBLK_SIZE]
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]
	cmp	ax, word ptr [bp+ALN_SIZE+2]
	jne	@@6
	cmp	bx, word ptr [bp+ALN_SIZE]
@@6:	jae	@@12
@@7:	pop	bx
	pop	ax
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h
	je	@@8
	add	bx, word ptr ds:[MEMBLK_SIZE]
	adc	ax, word ptr ds:[MEMBLK_SIZE+2]
	add	bx, 10h
	adc	ax, 0
	jmp	@@4
@@8:	add	si, 4
	jmp	@@3
@@9:	mov	ax, word ptr [bp+ALN_TABLE_INIT_TRIED]
	cmp	ax, 0
	jne	@@10
	call	JOIN_FREE_BLOCKS
	mov	word ptr [bp+ALN_TABLE_INIT_TRIED], 1
	jmp	@@2
@@10:	mov	ax, word ptr [bp+ALN_COMPACT_TRIED]
	cmp	ax, 0
	jne	@@11
	call	COMPACT_IF_ALLOWED
	mov	word ptr [bp+ALN_COMPACT_TRIED], 1
	jmp	@@2
@@11:	xor	ax, ax
	mov	bx, ax
	stc
	jmp	short @@14
@@12:	pop	bx
	pop	ax
@@13:	mov	bx, word ptr [bp+ALN_SIZE]
	mov	ax, word ptr [bp+ALN_SIZE+2]
	call	@@15
	clc
@@14:	push	ax
	push	bx
	mov	ds, word ptr cs:SEL_GDT_ALIAS
	mov	bx, word ptr [bp+ALN_WINDOW]
	mov	ax, word ptr [bp+ALN_WINDOW+2]
	mov	word ptr ds:[GDT_WINDOW_BASE_LO], bx
	mov	byte ptr ds:[GDT_WINDOW_BASE_MID], al
	mov	byte ptr ds:[GDT_WINDOW_BASE_HI], ah
	pop	bx
	pop	ax
	mov	sp, bp
	pop	bp
	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	es
	pop	ds
	ret
@@15:	push	es
	push	cx
	push	dx
	push	si
	call	SPLIT_MEMORY_BLOCK
	mov	es, word ptr cs:SEL_COMM_AREA
	cmp	byte ptr es:[COMM_PROTECTED_READY], 0
	jne	@@16
	mov	ax, 0FFFFh
	jmp	@@17
@@16:	str	ax
@@17:	mov	word ptr ds:[MEMBLK_OWNER], ax
	mov	cx, ds
	call	DESCRIPTOR_ADDRESS
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	add	bx, 10h
	adc	ax, 0
	pop	si
	pop	dx
	pop	cx
	pop	es
	ret

CDB_SIZE	equ	-4	; the size the block keeps (dword, AX:BX on entry)
CDB_REST	equ	-8	; the size of the free block split off after it, header excluded (dword)
; SPLIT_MEMORY_BLOCK: the block whose header is at DS:0 cut to AX:BX bytes: unless the size is
; already that or the rest would be 10h bytes or less, the rest becomes a free block after it (it
; takes the old signature, the kept block gets 'R'), and FREE_HINT points at the new free block.
SPLIT_MEMORY_BLOCK:	push	ax
	push	bx
	push	si
	push	bp
	mov	bp, sp
	sub	sp, 8
	mov	word ptr [bp+CDB_SIZE], bx
	mov	word ptr [bp+CDB_SIZE+2], ax
	cmp	ax, word ptr ds:[MEMBLK_SIZE+2]
	jne	@@1
	cmp	bx, word ptr ds:[MEMBLK_SIZE]
@@1:	jne	@@2
	jmp	@@4
@@2:	mov	bx, word ptr ds:[MEMBLK_SIZE]
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]
	sub	bx, word ptr [bp+CDB_SIZE]
	sbb	ax, word ptr [bp+CDB_SIZE+2]
	sub	bx, 10h
	sbb	ax, 0
	mov	word ptr [bp+CDB_REST], bx
	mov	word ptr [bp+CDB_REST+2], ax
	cmp	ax, 0
	jne	@@3
	cmp	bx, 10h
	ja	@@3
	jmp	@@4
@@3:	push	ds
	mov	cx, ds
	call	DESCRIPTOR_ADDRESS
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	pop	ds
	push	ax
	push	bx
	mov	bx, word ptr [bp+CDB_SIZE]
	mov	ax, word ptr [bp+CDB_SIZE+2]
	mov	word ptr ds:[MEMBLK_SIZE], bx
	mov	word ptr ds:[MEMBLK_SIZE+2], ax
	mov	al, 52h
	xchg	byte ptr ds:[MEMBLK_SIGNATURE], al
	push	ax
	mov	bx, word ptr [bp+CDB_SIZE]
	mov	ax, word ptr [bp+CDB_SIZE+2]
	add	bx, 10h
	adc	ax, 0
	call	ADVANCE_WINDOW
	mov	ds, word ptr cs:SEL_WINDOW
	mov	word ptr ds:[MEMBLK_OWNER], 0
	mov	bx, word ptr [bp+CDB_REST]
	mov	ax, word ptr [bp+CDB_REST+2]
	mov	word ptr ds:[MEMBLK_SIZE], bx
	mov	word ptr ds:[MEMBLK_SIZE+2], ax
	pop	ax
	mov	byte ptr ds:[MEMBLK_SIGNATURE], al
	push	ds
	mov	cx, ds
	call	DESCRIPTOR_ADDRESS
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	word ptr ds:[FREE_HINT], bx
	mov	word ptr ds:[FREE_HINT+2], ax
	pop	ds
	pop	bx
	pop	ax
	call	SET_WINDOW_BASE
	mov	ds, word ptr cs:SEL_WINDOW
@@4:	mov	sp, bp
	pop	bp
	pop	si
	pop	bx
	pop	ax
	ret

; JOIN_LOCK: JOIN_LOCK_COUNT raised (AX 0) or lowered (AX nonzero); when it is 0 after that, the
; free blocks are joined (JOIN_FREE_BLOCKS). While it is nonzero FREE_LINEAR does not join.
; DESTROY_TASK holds it around freeing a task's memory.
JOIN_LOCK:	push	bx
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	bl, byte ptr ds:[JOIN_LOCK_COUNT]
	cmp	ax, 0
	jne	@@1
	inc	bl
	jmp	@@2
@@1:	dec	bl
@@2:	mov	byte ptr ds:[JOIN_LOCK_COUNT], bl
	cmp	bl, 0
	jne	@@3
	call	JOIN_FREE_BLOCKS
@@3:	pop	ds
	pop	bx
	ret

; FREE_LINEAR: linear memory at AX:BX given back.
FREE_LINEAR:	push	ds
	sub	bx, 10h
	sbb	ax, 0
	call	SET_WINDOW_BASE
	mov	ds, word ptr cs:SEL_WINDOW
	cmp	word ptr ds:[MEMBLK_OWNER], 0
	jne	@@2
	TRACE	TM_DOUBLE_FREE
	call	TRACE_ENABLED
	jb	@@1
	TRACE	TM_CANNOT_CONTINUE
	jmp	ABORT_TO_KERNEL
@@1:	int	3
@@2:	mov	word ptr ds:[MEMBLK_OWNER], 0
	cmp	byte ptr cs:JOIN_LOCK_COUNT, 0
	jne	@@3
	call	JOIN_FREE_BLOCKS
@@3:	pop	ds
	ret

CSO_BASE	equ	-4	; the linear address of this block's header (dword)
CSO_NEXT_SIG	equ	-6	; byte: the signature of the free block after it, which the joined block takes
; JOIN_NEXT_FREE_BLOCK: the block whose header is at DS:0 joined with the block after it when that
; one is free (MEMBLK_OWNER 0): the sizes added, the next block's signature taken, carry set (CX
; destroyed); carry clear with CX 0 when DS's block is a region's last ('S') or the next block is
; in use; in the latter case the window is left on the next block (the code at (*1) that would
; put it back is not reached), so callers set the window again.
JOIN_NEXT_FREE_BLOCK:	push	ax
	push	bx
	push	dx
	push	si
	push	es
	push	bp
	mov	bp, sp
	sub	sp, 6
	xor	cx, cx
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h
	jne	@@1
	jmp	@@4
@@1:	push	ds
	mov	cx, ds
	call	DESCRIPTOR_ADDRESS
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	mov	word ptr [bp+CSO_BASE], bx
	mov	word ptr [bp+CSO_BASE+2], ax
	pop	ds
	mov	bx, word ptr ds:[MEMBLK_SIZE]
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]
	add	bx, 10h
	adc	ax, 0
	call	ADVANCE_WINDOW
	mov	es, word ptr cs:SEL_WINDOW
	mov	dl, byte ptr es:[MEMBLK_SIGNATURE]
	cmp	dl, 52h
	je	@@2
	cmp	dl, 53h
	je	@@2
	jmp	MEMORY_TABLE_ERROR
@@2:	cmp	word ptr es:[MEMBLK_OWNER], 0
	jne	@@3
	mov	bx, word ptr es:[MEMBLK_SIZE]
	mov	ax, word ptr es:[MEMBLK_SIZE+2]
	add	bx, 10h
	adc	ax, 0
	push	ax
	push	bx
	mov	al, byte ptr es:[MEMBLK_SIGNATURE]
	mov	byte ptr [bp+CSO_NEXT_SIG], al
	mov	bx, word ptr [bp+CSO_BASE]
	mov	ax, word ptr [bp+CSO_BASE+2]
	call	SET_WINDOW_BASE
	mov	ds, word ptr cs:SEL_WINDOW
	mov	bx, word ptr ds:[MEMBLK_SIZE]
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	mov	word ptr ds:[MEMBLK_SIZE], bx
	mov	word ptr ds:[MEMBLK_SIZE+2], ax
	mov	al, byte ptr [bp+CSO_NEXT_SIG]
	mov	byte ptr ds:[MEMBLK_SIGNATURE], al
	stc
	jmp	@@5
@@3:	jmp	@@4
	mov	bx, word ptr [bp+CSO_BASE]	; (*1)
	mov	ax, word ptr [bp+CSO_BASE+2]
	call	SET_WINDOW_BASE
@@4:	clc
@@5:	mov	sp, bp
	pop	bp
	pop	es
	pop	si
	pop	dx
	pop	bx
	pop	ax
	ret

; JOIN_FREE_BLOCKS: FREE_HINT cleared, then every region of MEM_REGION_TABLE walked block by
; block, each free block joined with the free blocks after it (JOIN_NEXT_FREE_BLOCK); a bad
; signature goes to MEMORY_TABLE_ERROR. JOIN_LOCK runs it when the lock count falls to 0.
JOIN_FREE_BLOCKS:	push	ds
	push	ax
	push	cx
	push	dx
	push	di
	push	si
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	xor	ax, ax
	mov	bx, ax
	mov	word ptr ds:[FREE_HINT], bx
	mov	word ptr ds:[FREE_HINT+2], ax
	nosmart
	lea	si, ds:[MEM_REGION_TABLE]
	smart
@@1:	mov	bx, word ptr cs:[si]
	mov	ax, word ptr cs:[si+RG_HI]
	mov	cx, ax
	or	cx, bx
	jne	@@2
	jmp	@@7
@@2:	push	ax
	push	bx
	call	SET_WINDOW_BASE
	mov	ds, word ptr cs:SEL_WINDOW
	mov	dl, byte ptr ds:[MEMBLK_SIGNATURE]
	cmp	dl, 52h
	je	@@3
	cmp	dl, 53h
	je	@@3
	jmp	MEMORY_TABLE_ERROR
@@3:	cmp	word ptr ds:[MEMBLK_OWNER], 0
	jne	@@5
@@4:	call	JOIN_NEXT_FREE_BLOCK
	jb	@@4
@@5:	pop	bx
	pop	ax
	call	SET_WINDOW_BASE
	mov	ds, word ptr cs:SEL_WINDOW
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h
	jne	@@6
	add	si, 4
	jmp	@@1
@@6:	add	bx, word ptr ds:[MEMBLK_SIZE]
	adc	ax, word ptr ds:[MEMBLK_SIZE+2]
	add	bx, 10h
	adc	ax, 0
	jmp	@@2
@@7:	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	ax
	pop	ds
	ret

RL_BLOCK	equ	-4	; the linear address of the block's header (dword)
RL_NEW_SIZE	equ	-8	; the size wanted (dword, CX:DX on entry)
RL_OLD_SIZE	equ	-0Ch	; the block's size before (dword)
; RESIZE_LINEAR: the block whose data is at linear AX:BX resized to CX:DX bytes: the free blocks
; after it joined to it; if CX:DX is more than it then has, it is cut back to its old size,
; FREE_HINT cleared, AX = 8 and CX:DX = the size it could have; else CX:DX rounded up to 10h, the
; block cut to that (SPLIT_MEMORY_BLOCK) and AX = 0. A free block goes to MEMORY_TABLE_ERROR.
RESIZE_LINEAR:	push	ds
	push	bp
	mov	bp, sp
	sub	sp, 0Ch
	sub	bx, 10h
	sbb	ax, 0
	mov	word ptr [bp+RL_BLOCK], bx
	mov	word ptr [bp+RL_BLOCK+2], ax
	mov	word ptr [bp+RL_NEW_SIZE+2], cx
	mov	word ptr [bp+RL_NEW_SIZE], dx
	call	SET_WINDOW_BASE
	mov	ds, word ptr cs:SEL_WINDOW
	cmp	word ptr ds:[MEMBLK_OWNER], 0
	jne	@@1
	jmp	MEMORY_TABLE_ERROR
@@1:	mov	ax, word ptr ds:[MEMBLK_SIZE]
	mov	word ptr [bp+RL_OLD_SIZE], ax
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]
	mov	word ptr [bp+RL_OLD_SIZE+2], ax
@@2:	call	JOIN_NEXT_FREE_BLOCK
	jb	@@2
	mov	bx, word ptr [bp+RL_BLOCK]
	mov	ax, word ptr [bp+RL_BLOCK+2]
	call	SET_WINDOW_BASE
	mov	ds, word ptr cs:SEL_WINDOW
	mov	bx, word ptr [bp+RL_NEW_SIZE]
	mov	ax, word ptr [bp+RL_NEW_SIZE+2]
	cmp	ax, word ptr ds:[MEMBLK_SIZE+2]
	jne	@@3
	cmp	bx, word ptr ds:[MEMBLK_SIZE]
@@3:	jbe	@@4
	mov	dx, word ptr ds:[MEMBLK_SIZE]
	mov	cx, word ptr ds:[MEMBLK_SIZE+2]
	mov	bx, word ptr [bp+RL_OLD_SIZE]
	mov	ax, word ptr [bp+RL_OLD_SIZE+2]
	push	cx
	push	dx
	call	SPLIT_MEMORY_BLOCK
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	word ptr ds:[FREE_HINT], 0
	mov	word ptr ds:[FREE_HINT+2], 0
	pop	ds
	pop	dx
	pop	cx
	mov	ax, 8
	jmp	@@5
@@4:	add	bx, 0Fh
	adc	ax, 0
	and	bx, -10h
	call	SPLIT_MEMORY_BLOCK
	xor	ax, ax
@@5:	mov	sp, bp
	pop	bp
	pop	ds
	ret
; MEMORY_TABLE_ERROR: the failure path of the linear memory routines: trace TM_HEAP_CORRUPT, then a
; breakpoint when tracing is on (TRACE_ENABLED), else trace TM_CANNOT_CONTINUE and ABORT_TO_KERNEL.
MEMORY_TABLE_ERROR:	TRACE	TM_HEAP_CORRUPT
	call	TRACE_ENABLED
	jb	@@1
	TRACE	TM_CANNOT_CONTINUE
	jmp	ABORT_TO_KERNEL
@@1:	int	3

; SET_REGION_ORDER: function E5h AL 0: no totals: MEM_REGION_TABLE's first two entries swapped
; when needed (and FREE_HINT set to the new first base) so that with the frame's BX 0 a region at
; or above 1 MB (base high word 10h or more) comes first, with BX nonzero one below 1 MB (the
; second entry's side is not checked).
SET_REGION_ORDER:	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	bx, word ptr ds:[MEM_REGION_TABLE]
	mov	ax, word ptr ds:[MEM_REGION_TABLE+2]
	cmp	word ptr [bp+FR_BX], 0
	jne	@@2
	cmp	ax, 10h
	jae	@@1
	jmp	@@4
@@1:	jmp	@@3
@@2:	cmp	ax, 10h
	jb	@@3
	jmp	@@4
@@3:	jmp	@@6
@@4:	push	ax
	push	bx
	mov	bx, word ptr ds:[MEM_REGION_TABLE+4]
	mov	ax, word ptr ds:[MEM_REGION_TABLE+6]
	cmp	ax, 0
	jne	@@5
	cmp	bx, 0
	jne	@@5
	pop	bx
	pop	ax
	jmp	@@6
@@5:	mov	word ptr ds:[MEM_REGION_TABLE], bx
	mov	word ptr ds:[MEM_REGION_TABLE+2], ax
	mov	word ptr ds:[FREE_HINT], bx
	mov	word ptr ds:[FREE_HINT+2], ax
	pop	bx
	pop	ax
	mov	word ptr ds:[MEM_REGION_TABLE+4], bx
	mov	word ptr ds:[MEM_REGION_TABLE+6], ax
@@6:	pop	ds
	ret

; COMPACT_IF_ALLOWED: COMPACT_MEMORY when COMPACT_ALLOWED is nonzero (ALLOCATE_LINEAR's last
; retry).
COMPACT_IF_ALLOWED:	cmp	word ptr cs:COMPACT_ALLOWED, 0
	je	@@1
	call	COMPACT_MEMORY
@@1:	ret
; COMPACT_MEMORY: every region of MEM_REGION_TABLE compacted: through a scratch LDT selector
; (ALLOC_ONE_SELECTOR; nothing is done without one), each free block is joined with a free block
; after it, or the block in use after it is moved down over it (REBASE_DESCRIPTORS, then
; MOVE_MEMORY_BLOCK at @@8), until the region's last block. INT21_E5 AL 1 calls it, and
; ALLOCATE_LINEAR through COMPACT_IF_ALLOWED.
COMPACT_MEMORY:	push	ax
	push	bx
	push	cx
	push	si
	xor	si, si
@@1:	mov	bx, word ptr cs:[si+MEM_REGION_TABLE]
	mov	ax, word ptr cs:[si+MEM_REGION_TABLE+2]
	mov	cx, ax
	or	cx, bx
	jne	@@2
	jmp	@@3
@@2:	call	@@4
	add	si, 4
	jmp	@@1
@@3:	pop	si
	pop	cx
	pop	bx
	pop	ax
	ret
@@4:	push	ax
	push	bx
	push	cx
	push	si
	push	ds
	push	es
	call	ALLOC_ONE_SELECTOR
	jae	@@5
	pop	es
	pop	ds
	pop	si
	pop	cx
	pop	bx
	pop	ax
	ret
@@5:	push	ax
	push	bx
	call	SET_WINDOW_BASE
	mov	ds, word ptr cs:SEL_WINDOW
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 52h
	je	@@6
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h
	je	@@6
	jmp	MEMORY_TABLE_ERROR
@@6:	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h
	jne	@@7
	pop	bx
	pop	ax
	jmp	@@11
@@7:	cmp	word ptr ds:[MEMBLK_OWNER], 0
	jne	@@10
	add	bx, word ptr ds:[MEMBLK_SIZE]
	adc	ax, word ptr ds:[MEMBLK_SIZE+2]
	add	bx, 10h
	adc	ax, 0
	mov	cx, es
	call	SET_DESCRIPTOR_BASE
	mov	es, cx
	cmp	word ptr es:[MEMBLK_OWNER], 0
	jne	@@8
	mov	bx, word ptr ds:[MEMBLK_SIZE]
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]
	add	bx, word ptr es:[MEMBLK_SIZE]
	adc	ax, word ptr es:[MEMBLK_SIZE+2]	; (*1)
	add	bx, 10h
	adc	ax, 0
	mov	word ptr ds:[MEMBLK_SIZE], bx
	mov	word ptr ds:[MEMBLK_SIZE+2], ax
	mov	ah, byte ptr es:[MEMBLK_SIGNATURE]
	mov	byte ptr ds:[MEMBLK_SIGNATURE], ah
	pop	bx
	pop	ax
	jmp	@@5
	jmp	@@9
@@8:	call	REBASE_DESCRIPTORS
	mov	cx, es
	call	SET_DESCRIPTOR_BASE
	mov	es, cx
	call	MOVE_MEMORY_BLOCK
	pop	bx
	pop	ax
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h
	je	@@9
	add	bx, word ptr ds:[MEMBLK_SIZE]
	adc	ax, word ptr ds:[MEMBLK_SIZE+2]
	add	bx, 10h
	adc	ax, 0
	jmp	@@5
@@9:	jmp	@@11
@@10:	pop	bx
	pop	ax
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h
	je	@@11
	add	bx, word ptr ds:[MEMBLK_SIZE]
	adc	ax, word ptr ds:[MEMBLK_SIZE+2]
	add	bx, 10h
	adc	ax, 0
	jmp	@@5
@@11:	mov	cx, es
	call	FREE_TASK_SELECTOR
	pop	es
	pop	ds
	pop	si
	pop	cx
	pop	bx
	pop	ax
	ret

; ALLOC_ONE_SELECTOR: one free LDT entry (ALLOC_SELECTORS) made a DPL 0 data descriptor (92h,
; limit word FFFFh, limit bits 16 to 19 set to 0Eh; base and SEG_INFO left as they are), its
; selector (RPL 0) returned in ES with carry clear; carry and ES unchanged when there is none.
ALLOC_ONE_SELECTOR:	push	ax
	push	bx
	push	ds
	push	si
	mov	ax, 1
	call	ALLOC_SELECTORS
	cmp	ax, 0
	jne	@@1
	shl	bx, 3
	or	bx, 4
	push	bx
	push	cx
	mov	cx, bx
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	ax, 0FFFFh
	mov	bx, 0
	push	cx
	push	ax
	push	bx
	sub	bx, 1
	sbb	ax, 0
	mov	word ptr [si+D_LIMIT], bx
	mov	cl, byte ptr [si+D_LIMIT_HI]
	and	cl, 0F0h
	and	al, 0Fh
	or	cl, al
	mov	byte ptr [si+D_LIMIT_HI], cl
	pop	bx
	pop	ax
	pop	cx
	mov	byte ptr [si+D_ACCESS], 92h
	pop	es
	clc
	jmp	@@2
@@1:	stc
@@2:	pop	si
	pop	ds
	pop	bx
	pop	ax
	ret

CD_ES_SIG	equ	-1	; byte: the signature of the block at ES:0, written back at the end
CD_DS_SIZE	equ	-5	; the size of the block at DS:0 (dword)
CD_DS_BASE	equ	-9	; the linear base of the segment DS before the copy (dword)
; MOVE_MEMORY_BLOCK: COMPACT_MEMORY's compaction step: the block in use at ES:0 moved down over the
; free block at DS:0 (the push ds/push es and pop ds/pop es at (*1) and (*2) exchange the two, so
; COPY_BYTES copies the used block, header included, from its old place to the free block's, in
; pieces of up to FFFFh with both windows' bases advanced); then the free block's header is
; written after it. A bug: both headers keep the used block's signature (*3), so when it was its
; region's last ('S') the walkers stop at the moved block and the free block after it is lost.
MOVE_MEMORY_BLOCK:	push	ax
	push	bx
	push	cx
	push	dx
	push	es
	push	ds
	push	si
	push	di
	push	bp
	mov	bp, sp
	sub	sp, 9
	mov	ah, byte ptr es:[MEMBLK_SIGNATURE]
	mov	byte ptr [bp+CD_ES_SIG], ah
	mov	bx, word ptr ds:[MEMBLK_SIZE]
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]
	mov	word ptr [bp+CD_DS_SIZE], bx
	mov	word ptr [bp+CD_DS_SIZE+2], ax
	push	ds	; (*1)
	push	es
	push	cx
	mov	cx, ds
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	mov	word ptr [bp+CD_DS_BASE], bx
	mov	word ptr [bp+CD_DS_BASE+2], ax
	pop	ds
	pop	es	; (*2)
	mov	bx, word ptr ds:[MEMBLK_SIZE]
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]
	add	bx, 10h
	adc	ax, 0
	cld
@@1:	cmp	ax, 0
	je	@@2
	mov	cx, 0FFFFh
	jmp	@@3
@@2:	mov	cx, bx
@@3:	cmp	cx, 0
	jne	@@4
	jmp	@@5
@@4:	sub	bx, cx
	sbb	ax, 0
	push	cx
	xor	si, si
	xor	di, di
	call	COPY_BYTES
	pop	cx
	mov	dx, ds
	call	@@6
	mov	ds, dx
	mov	dx, es
	call	@@6
	mov	es, dx
	jmp	@@1
@@5:	push	ds
	push	es
	push	cx
	mov	cx, es
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	bx, word ptr [bp+CD_DS_BASE]
	mov	ax, word ptr [bp+CD_DS_BASE+2]
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	pop	ds
	pop	es
	push	ds
	push	es
	add	bx, word ptr ds:[MEMBLK_SIZE]
	adc	ax, word ptr ds:[MEMBLK_SIZE+2]
	add	bx, 10h
	adc	ax, 0
	push	cx
	mov	cx, es
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	pop	es
	pop	ds
	mov	ah, byte ptr [bp+CD_ES_SIG]	; (*3)
	mov	byte ptr es:[MEMBLK_SIGNATURE], ah
	mov	word ptr es:[MEMBLK_OWNER], 0
	mov	bx, word ptr [bp+CD_DS_SIZE]
	mov	ax, word ptr [bp+CD_DS_SIZE+2]
	mov	word ptr es:[MEMBLK_SIZE], bx
	mov	word ptr es:[MEMBLK_SIZE+2], ax
	mov	sp, bp
	pop	bp
	pop	di
	pop	si
	pop	ds
	pop	es
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@6:	push	ax
	push	bx
	push	ds
	push	si
	push	cx
	mov	cx, dx
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	add	bx, cx
	adc	ax, 0
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	pop	si
	pop	ds
	pop	bx
	pop	ax
	ret

CA_ES_BASE	equ	-4	; the linear base of the segment ES (dword)
CA_ES_SIZE	equ	-8	; the size of ES's block with its header (dword)
CA_ES_END	equ	-0Ch	; CA_ES_BASE plus CA_ES_SIZE (dword)
CA_DS_BASE	equ	-10h	; the linear base of the segment DS (dword)
CA_DELTA	equ	-14h	; CA_DS_BASE minus CA_ES_BASE, added to each base inside ES's block (dword)
; REBASE_DESCRIPTORS: before MOVE_MEMORY_BLOCK moves the block at ES:0 down to DS:0, every
; descriptor of the GDT (selector 8) and, through each LDT descriptor (type 2) in it, of every LDT
; whose base lies inside ES's block (header included) has CA_DELTA added to its base, so that it
; points where the bytes will be. @@8 skips empty descriptors and gates (types 0, 4 to 8, 0Ah, 0Ch
; to 0Fh); TSS and LDT descriptors are rebased too; each LDT is walked through the GDT entry after
; its descriptor (its alias).
REBASE_DESCRIPTORS:	push	ax
	push	bx
	push	si
	push	di
	push	es
	push	ds
	push	bp
	mov	bp, sp
	sub	sp, 14h
	mov	dx, ds
	push	cx
	mov	cx, es
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	mov	word ptr [bp+CA_ES_BASE], bx
	mov	word ptr [bp+CA_ES_BASE+2], ax
	mov	bx, word ptr es:[MEMBLK_SIZE]
	mov	ax, word ptr es:[MEMBLK_SIZE+2]
	add	bx, 10h
	adc	ax, 0
	mov	word ptr [bp+CA_ES_SIZE], bx
	mov	word ptr [bp+CA_ES_SIZE+2], ax
	mov	ds, dx
	mov	bx, word ptr [bp+CA_ES_BASE]
	mov	ax, word ptr [bp+CA_ES_BASE+2]
	add	bx, word ptr [bp+CA_ES_SIZE]
	adc	ax, word ptr [bp+CA_ES_SIZE+2]
	mov	word ptr [bp+CA_ES_END], bx
	mov	word ptr [bp+CA_ES_END+2], ax
	push	cx
	mov	cx, ds
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	mov	word ptr [bp+CA_DS_BASE], bx
	mov	word ptr [bp+CA_DS_BASE+2], ax
	sub	bx, word ptr [bp+CA_ES_BASE]
	sbb	ax, word ptr [bp+CA_ES_BASE+2]
	mov	word ptr [bp+CA_DELTA], bx
	mov	word ptr [bp+CA_DELTA+2], ax
	mov	ax, 8
	call	@@1
	mov	sp, bp
	pop	bp
	pop	ds
	pop	es
	pop	di
	pop	si
	pop	bx
	pop	ax
	ret
@@1:	push	si
	push	di
	push	ds
	push	cx
	mov	cx, ax
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	di, word ptr [si+D_LIMIT]
	mov	ds, ax
	xor	si, si
@@2:	cmp	si, di
	jae	@@7
	mov	ah, byte ptr [si+D_ACCESS]
	and	ah, 1Fh
	call	@@8
	jb	@@6
	cmp	ah, 2
	jne	@@3
	push	si
	add	si, 8
	mov	ax, si
	call	@@1
	pop	si
@@3:	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	cmp	ax, word ptr [bp+CA_ES_BASE+2]
	jne	@@4
	cmp	bx, word ptr [bp+CA_ES_BASE]
@@4:	jb	@@6
	cmp	ax, word ptr [bp+CA_ES_END+2]
	jne	@@5
	cmp	bx, word ptr [bp+CA_ES_END]
@@5:	jae	@@6
	add	bx, word ptr [bp+CA_DELTA]
	adc	ax, word ptr [bp+CA_DELTA+2]
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
@@6:	add	si, 8
	jmp	@@2
@@7:	pop	ds
	pop	di
	pop	si
	ret
@@8:	cmp	ah, 0
	je	@@9
	cmp	ah, 10h
	jae	@@10
	cmp	ah, 1
	je	@@10
	cmp	ah, 2
	je	@@10
	cmp	ah, 3
	je	@@10
	cmp	ah, 9
	je	@@10
	cmp	ah, 0Bh
	je	@@10
@@9:	stc
	ret
@@10:	clc
	ret

; ALIAS_TASK_LDT: INT21_E5 AL 2: a ring 3 writable data selector (F2h, limit FFFFh) for the
; current task's LDT (the base of its TASK_LDT_ALIAS) in a new LDT entry (ALLOC_ONE_SELECTOR),
; marked in use, DOS memory and not its own memory (SG_LINK bit 15: FREE_SELECTOR frees no memory
; with it); returned in FR_AX and AX (RPL 3). The base's top byte is cleared. A bug: the carry of
; ALLOC_ONE_SELECTOR is not tested, so with the LDT full ES is still the communication area (28h)
; and GDT entry 28h is overwritten (FR_AX 2Bh).
ALIAS_TASK_LDT:	call	ALLOC_ONE_SELECTOR
	mov	word ptr [bp+FR_AX], es	; (*1)
	or	word ptr [bp+FR_AX], 3
	call	TASK_LDT_DATA
	push	cx
	mov	cx, ds
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	push	cx
	mov	cx, es
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	mov	word ptr [si+D_LIMIT], 0FFFFh
	mov	byte ptr [si+D_ACCESS], 0F2h
	mov	byte ptr [si+D_LIMIT_HI], 0
	mov	byte ptr [si+D_BASE_HI], 0
	call	TASK_GDT_ALIAS
	or	word ptr es:[si+SG_FLAGS], 8000h
	push	cx
	mov	cx, 1
	and	cx, 1
	ror	cx, 3
	and	word ptr es:[si+SG_FLAGS], 0DFFFh
	or	word ptr es:[si+SG_FLAGS], cx
	pop	cx
	push	cx
	mov	cx, 1
	and	cx, 1
	ror	cx, 1
	and	word ptr es:[si+SG_LINK], 7FFFh
	or	word ptr es:[si+SG_LINK], cx
	pop	cx
	mov	ax, word ptr [bp+FR_AX]
	ret
; ALIAS_TASK_TABLES: INT21_E5 AL 3: ALIAS_TASK_LDT (FR_AX), then a second selector the same way for
; the task's SEG_INFO table (TASK_GDT_ALIAS_SEL's base) in FR_BX (RPL 3); FR_CX the highest in-use
; entry's index plus 1, FR_DX LDT_ENTRY_COUNT. The second ALLOC_ONE_SELECTOR's carry is not tested
; either (with the LDT full the SEG_INFO alias's own descriptor is rewritten).
ALIAS_TASK_TABLES:	call	ALIAS_TASK_LDT
	call	ALLOC_ONE_SELECTOR
	mov	word ptr [bp+FR_BX], es	; (*1)
	or	word ptr [bp+FR_BX], 3
	push	es
	call	TASK_GDT_ALIAS
	push	cx
	mov	cx, es
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	pop	dx
	push	cx
	mov	cx, dx
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	mov	word ptr [si+D_LIMIT], 0FFFFh
	mov	byte ptr [si+D_ACCESS], 0F2h
	mov	byte ptr [si+D_LIMIT_HI], 0
	mov	byte ptr [si+D_BASE_HI], 0
	call	TASK_GDT_ALIAS
	or	word ptr es:[si+SG_FLAGS], 8000h
	push	cx
	mov	cx, 1
	and	cx, 1
	ror	cx, 3
	and	word ptr es:[si+SG_FLAGS], 0DFFFh
	or	word ptr es:[si+SG_FLAGS], cx
	pop	cx
	push	cx
	mov	cx, 1
	and	cx, 1
	ror	cx, 1
	and	word ptr es:[si+SG_LINK], 7FFFh
	or	word ptr es:[si+SG_LINK], cx
	pop	cx
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	ax, word ptr ds:[LDT_ENTRY_COUNT]
	pop	ds
	mov	word ptr [bp+FR_DX], ax
	shl	ax, 3
	mov	si, ax
	call	TASK_GDT_ALIAS
@@1:	sub	si, 8
	test	word ptr es:[si+SG_FLAGS], 8000h
	je	@@1
	shr	si, 3
	inc	si
	mov	word ptr [bp+FR_CX], si
	mov	ax, word ptr [bp+FR_AX]
	ret
	db	0, 0, 0

; ALLOC_SELECTORS: AX consecutive free LDT entries (SG_FLAGS bit 15 clear and access byte 0) found
; from index 1: AX 0 and BX the first index, TASK_LDT_TOP raised to the run's last entry; AX 15h
; when there are none. Nothing is marked in use.
ALLOC_SELECTORS:	push	ds
	push	si
	push	di
	push	es
	push	cx
	push	dx
	call	TASK_LDT_DATA
	call	TASK_GDT_ALIAS
	mov	cx, ax
	push	cx
	xor	dx, dx
	mov	di, dx
	mov	si, dx
@@1:	inc	dx
	add	si, 8
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	ax, word ptr ds:[LDT_ENTRY_COUNT]
	cmp	dx, ax
	pop	ds
	jl	@@2
	mov	ax, 15h
	jmp	@@9
@@2:	mov	ax, word ptr es:[si+SG_FLAGS]
	rol	ax, 1
	and	ax, 1
	cmp	ax, 0
	je	@@3
	jmp	@@6
@@3:	mov	al, byte ptr [si+D_ACCESS]
	cmp	al, 0
	jne	@@6
	cmp	di, 0
	jne	@@4
	mov	di, dx
@@4:	dec	cx
	jne	@@5
	xor	ax, ax
	mov	bx, di
	jmp	@@8
@@5:	jmp	@@7
@@6:	xor	di, di
	pop	cx
	push	cx
@@7:	jmp	@@1
@@8:	call	TASK_DATA
	cmp	word ptr ds:[TASK_LDT_TOP], si
	jae	@@9
	mov	word ptr ds:[TASK_LDT_TOP], si
@@9:	pop	cx
	pop	dx
	pop	cx
	pop	es
	pop	di
	pop	si
	pop	ds
	ret

; ALLOC_SELECTOR_PAIR: two consecutive free LDT entries, AX 0 and BX the first (else
; ALLOC_SELECTORS' error): the first free pair if it starts at an even index, else the first free
; run of three, from its second entry, which is even only if that run starts at an odd index (so
; an odd pair can be returned).
ALLOC_SELECTOR_PAIR:	mov	ax, 2
	call	ALLOC_SELECTORS
	cmp	ax, 0
	je	@@1
	ret
@@1:	mov	ax, bx
	test	al, 1
	je	@@3
	mov	ax, 3	; (*1)
	call	ALLOC_SELECTORS
	cmp	ax, 0
	je	@@2
	ret
@@2:	inc	bx
@@3:	xor	ax, ax
	ret

; INT21_49_FREE_SEGMENT: INT 21h function 49h (from INT21_TABLE): the selector in the frame's ES
; freed: one of the task's list at 188h has its memory and descriptor given back
; (FREE_SEGMENT_PAGES) and its list word cleared, any other is checked (CHECK_LDT_SELECTOR: error
; 9 or 17h with carry) and freed (FREE_SELECTOR); FR_ES is then 0. A bug: the list loop at (*1)
; never advances BX (IS_RESERVED_SELECTOR's has add bx, 2), so a selector not in the list's first
; word loops for ever.
INT21_49_FREE_SEGMENT:	push	es
	push	ds
	xor	bx, bx
	mov	ds, bx
	mov	di, word ptr [bp+FR_ES]
	call	IS_RESERVED_SELECTOR
	cmp	ax, 0
	jne	@@4
	mov	ax, di
	mov	es, word ptr cs:SEL_COMM_AREA
	call	FREE_SEGMENT_PAGES
	call	TASK_DATA
	mov	si, 188h
	xor	bx, bx
@@1:	cmp	bx, 8	; (*1)
	jge	@@3
	cmp	di, word ptr [bx+si]
	jne	@@2
	mov	word ptr [bx+si], 0
	xor	ax, ax
	jmp	@@6
@@2:	jmp	@@1
@@3:	xor	ax, ax
	jmp	@@6
@@4:	call	CHECK_LDT_SELECTOR
	cmp	ax, 0
	je	@@5
	pop	bx
	jmp	@@8
@@5:	mov	ax, word ptr [bp+FR_ES]
	shr	ax, 3
	call	FREE_SELECTOR
@@6:	mov	word ptr [bp+FR_ES], 0
	pop	di
	mov	bx, di
	push	ax
	call	CHECK_LDT_SELECTOR
	cmp	ax, 0
	je	@@7
	call	IS_RESERVED_SELECTOR
	cmp	ax, 0
	je	@@7
	xor	bx, bx
@@7:	pop	ax
@@8:	mov	ds, bx
	cmp	ax, 0
	jne	@@9
	and	word ptr [bp+FR_FLAGS], -2
	jmp	@@10
@@9:	mov	word ptr [bp+FR_AX], ax
	or	word ptr [bp+FR_FLAGS], 1
@@10:	pop	es
	ret

; FREE_SELECTOR: the LDT entry of index AX freed (DS the LDT alias, ES the SEG_INFO table): AX 9
; for an entry of the task's selector pool or one not in use; for a pair's second, its first is
; freed; its aliases (SG_LINK bit 13 with AX as parent) freed first when it has any; its memory
; given back unless SG_LINK bit 15 (a DOS block through FREE_DOS_BLOCK for SG_FLAGS bit 13, else
; FREE_SEGMENT_MEMORY); its descriptor and SEG_INFO entry, and its pair's, cleared; AX 0.
FREE_SELECTOR:	push	bx
	push	cx
	push	dx
	push	si
	push	di
	mov	si, ax
	shl	si, 3
	push	ds
	call	TASK_DATA
	mov	bx, word ptr ds:[TASK_SEGPOOL_FIRST]
	mov	cx, word ptr ds:[TASK_SEGPOOL_LAST]
	and	bx, -8
	and	cx, -8
	pop	ds
	cmp	si, bx
	jb	@@1
	cmp	si, cx
	jbe	@@2
@@1:	mov	bx, word ptr es:[si+SG_FLAGS]
	rol	bx, 1
	and	bx, 1
	cmp	bx, 0
	jne	@@3
@@2:	mov	ax, 9
	jmp	@@17
@@3:	mov	bx, word ptr es:[si+SG_LINK]
	rol	bx, 2
	and	bx, 1
	cmp	bx, 0
	je	@@4
	mov	si, word ptr es:[si+SG_LINK]
	and	si, 1FFFh
	shl	si, 3
	jmp	@@1
@@4:	mov	bx, word ptr es:[si+SG_FLAGS]
	rol	bx, 2
	and	bx, 1
	cmp	bx, 0
	jne	@@5
	jmp	@@9
@@5:	push	ds
	call	TASK_DATA
	mov	cx, word ptr ds:[TASK_LDT_TOP]
	shr	cx, 3
	add	cx, 1
	pop	ds
	xor	di, di
@@6:	add	di, 8
	push	ds
	push	ax
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	ax, word ptr ds:[LDT_ENTRY_COUNT]
	shl	ax, 3
	cmp	di, ax
	pop	ax
	pop	ds
	jb	@@7
	jmp	@@9
@@7:	test	word ptr es:[di+SG_LINK], 2000h
	je	@@8
	mov	bx, word ptr es:[di+SG_FLAGS]
	and	bx, 1FFFh
	cmp	ax, bx	; (*1)
	jne	@@8
	push	ax
	mov	ax, di
	shr	ax, 3
	call	FREE_SELECTOR
	pop	ax
@@8:	loop	@@6
@@9:	push	ds
	call	TASK_DATA
	cmp	word ptr ds:[TASK_LDT_TOP], si
	jne	@@10
	dec	word ptr ds:[TASK_LDT_TOP]
@@10:	pop	ds
	xor	ax, ax
	mov	bx, word ptr es:[si+SG_LINK]
	rol	bx, 1
	and	bx, 1
	cmp	bx, 0
	jne	@@12
	mov	bx, word ptr es:[si+SG_FLAGS]
	rol	bx, 3
	and	bx, 1
	cmp	bx, 0
	je	@@11
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	call	FREE_DOS_BLOCK
	jmp	@@12
@@11:	call	FREE_SEGMENT_MEMORY
@@12:	mov	cx, word ptr es:[si+SG_LINK]
	and	cx, 1FFFh
	push	cx
	xor	bx, bx
	mov	cx, 4
@@13:	mov	word ptr es:[si], bx
	mov	word ptr [si], bx
	add	si, 2
	loop	@@13
	pop	si
	push	ds
	call	TASK_DATA
	cmp	word ptr ds:[TASK_LDT_TOP], si
	jne	@@14
	dec	word ptr ds:[TASK_LDT_TOP]
@@14:	pop	ds
	cmp	si, 0
	je	@@16
	shl	si, 3
	mov	cx, 4
@@15:	mov	word ptr es:[si], bx
	mov	word ptr [si], bx
	add	si, 2
	loop	@@15
@@16:	xor	ax, ax
@@17:	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	ret

; FREE_DOS_BLOCK: the real-mode DOS block at segment BX freed: request RQ_DOS_CALL, DF_SEGMENT (the
; driver's SERVE_DOS_SEGMENT: ES = CX, then the DOS call) with AX 4900h;
; AX 0, or DOS's error.
FREE_DOS_BLOCK:	cmp	bx, 0
	jne	@@1
	ret
@@1:	push	es
	push	ax
	push	di
	push	bx
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_SEGMENT
	pop	word ptr es:[di+PK_CX]
	mov	word ptr es:[di+PK_AX], 4900h
	call	SEND_AND_WAIT
	test	word ptr es:[di+PK_REG_FLAGS], 1
	jne	@@2
	xor	ax, ax
	jmp	@@3
@@2:	mov	ax, word ptr es:[di+PK_AX]
@@3:	call	RELEASE_PACKET
	pop	di
	pop	ax
	pop	es
	ret

; FREE_SEGMENT_MEMORY: the memory of the descriptor at SI given back.
FREE_SEGMENT_MEMORY:	push	bx
	push	cx
	push	dx
	push	es
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	call	FREE_LINEAR
	xor	ax, ax
	pop	es
	pop	dx
	pop	cx
	pop	bx
	ret
	push	bp
	mov	bp, sp
	push	ax
	push	bx
	push	cx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	push	ax
	push	bx
	mov	ax, word ptr es:[si+SG_SIZE_HI]
	mov	bx, word ptr es:[si+SG_SIZE_LO]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	push	ax
	push	bx
	call	GET_DOS_BLOCK
	add	bx, 1
	adc	ax, 0
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	or	ax, bx
	cmp	ax, 0
	jne	@@1
	stc
	jmp	@@2
@@1:	clc
@@2:	pop	cx
	pop	bx
	pop	ax
	mov	sp, bp
	pop	bp
	ret

MS_BIG	equ	4	; argument (ret 10h removes all 8 words); bit 0: the default size bit (D_LIMIT_HI bit 6)
MS_ACCESS	equ	6	; the access byte (DPL forced to 3; the selector is always RPL 3)
MS_SIZE	equ	8	; the size in bytes (dword, for SET_SEGMENT_SIZE)
MS_BASE	equ	0Ch	; the linear base (dword)
MS_PARENT	equ	10h	; the index of the segment this one aliases, FFFFh for none
MS_INDEX	equ	12h	; the LDT index to fill
; MAKE_SELECTOR: the LDT entry MS_INDEX built: descriptor and SEG_INFO entry cleared, the size set
; (SET_SEGMENT_SIZE), base MS_BASE, default size bit MS_BIG bit 0, access MS_ACCESS with DPL 3
; forced (or 60h); SEG_INFO in use, not DOS memory; with MS_PARENT not FFFFh, an alias of it
; (SG_FLAGS index the parent, the parent's has-aliases bit, SG_LINK bits 13 and 15). TASK_LDT_TOP
; raised. Returns AX = the selector, always RPL 3. Pops its 8 argument words.
MAKE_SELECTOR:	push	bp
	mov	bp, sp
	push	ds
	push	si
	push	es
	mov	bx, word ptr [bp+MS_ACCESS]
	xor	bh, bh
	shr	bl, 5
	and	bl, 3
	mov	ax, word ptr [bp+MS_INDEX]
	shl	ax, 1
	or	ax, 1
	shl	ax, 2
	or	ax, bx
	push	ax
	call	TASK_LDT_DATA
	call	TASK_GDT_ALIAS
	mov	si, word ptr [bp+MS_INDEX]
	shl	si, 3
	mov	cx, 4
	xor	ax, ax
@@1:	mov	word ptr es:[si], ax
	mov	word ptr [si], ax
	add	si, 2
	loop	@@1
	mov	si, word ptr [bp+MS_INDEX]
	shl	si, 3
	mov	bx, word ptr [bp+MS_SIZE]
	mov	ax, word ptr [bp+MS_SIZE+2]
	call	SET_SEGMENT_SIZE
	mov	bx, word ptr [bp+MS_BASE]
	mov	ax, word ptr [bp+MS_BASE+2]
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	mov	ax, word ptr [bp+MS_BIG]
	push	cx
	mov	cl, al
	and	cl, 1
	shl	cl, 6
	and	byte ptr [si+D_LIMIT_HI], 0BFh
	or	byte ptr [si+D_LIMIT_HI], cl
	pop	cx
	mov	ax, word ptr [bp+MS_ACCESS]
	or	al, 60h
	mov	byte ptr [si+D_ACCESS], al
	push	cx
	mov	cx, 1
	and	cx, 1
	ror	cx, 1
	and	word ptr es:[si+SG_FLAGS], 7FFFh
	or	word ptr es:[si+SG_FLAGS], cx
	pop	cx
	push	cx
	mov	cx, 0
	and	cx, 1
	ror	cx, 3
	and	word ptr es:[si+SG_FLAGS], 0DFFFh
	or	word ptr es:[si+SG_FLAGS], cx
	pop	cx
	mov	ax, word ptr [bp+MS_PARENT]
	cmp	ax, 0FFFFh
	jne	@@2
	push	cx
	mov	cx, 0
	and	cx, 1
	ror	cx, 3
	and	word ptr es:[si+SG_LINK], 0DFFFh
	or	word ptr es:[si+SG_LINK], cx
	pop	cx
	push	cx
	mov	cx, 0
	and	cx, 1
	ror	cx, 1
	and	word ptr es:[si+SG_LINK], 7FFFh
	or	word ptr es:[si+SG_LINK], cx
	pop	cx
	jmp	@@3
@@2:	and	ax, 1FFFh
	and	word ptr es:[si+SG_FLAGS], 0E000h
	or	word ptr es:[si+SG_FLAGS], ax
	push	si
	mov	si, ax
	shl	si, 3
	push	cx
	mov	cx, 1
	and	cx, 1
	ror	cx, 2
	and	word ptr es:[si+SG_FLAGS], 0BFFFh
	or	word ptr es:[si+SG_FLAGS], cx
	pop	cx
	pop	si
	push	cx
	mov	cx, 1
	and	cx, 1
	ror	cx, 3
	and	word ptr es:[si+SG_LINK], 0DFFFh
	or	word ptr es:[si+SG_LINK], cx
	pop	cx
	push	cx
	mov	cx, 1
	and	cx, 1
	ror	cx, 1
	and	word ptr es:[si+SG_LINK], 7FFFh
	or	word ptr es:[si+SG_LINK], cx
	pop	cx
@@3:	call	TASK_DATA
	cmp	word ptr ds:[TASK_LDT_TOP], si
	jae	@@4
	mov	word ptr ds:[TASK_LDT_TOP], si
@@4:	pop	ax
	or	ax, 3
	pop	es
	pop	si
	pop	ds
	pop	bp
	ret	10h

; SYNC_PAIR_DESCRIPTOR: for the LDT entry of index AX (DS the LDT alias, ES the SEG_INFO table),
; its data/code pair's other entry (SG_LINK's index; none when 0) given the same limit, base,
; granularity bit and SG_SIZE (not the default size bit).
SYNC_PAIR_DESCRIPTOR:	push	si
	push	di
	push	bx
	push	cx
	mov	si, ax
	shl	si, 3
	mov	di, word ptr es:[si+SG_LINK]
	and	di, 1FFFh
	cmp	di, 0
	jne	@@1
	jmp	@@2
@@1:	shl	di, 3
	mov	bx, word ptr [si+D_LIMIT]
	mov	al, byte ptr [si+D_LIMIT_HI]
	and	ax, 0Fh
	add	bx, 1
	adc	ax, 0
	push	cx
	push	ax
	push	bx
	sub	bx, 1
	sbb	ax, 0
	mov	word ptr [di+D_LIMIT], bx
	mov	cl, byte ptr [di+D_LIMIT_HI]
	and	cl, 0F0h
	and	al, 0Fh
	or	cl, al
	mov	byte ptr [di+D_LIMIT_HI], cl
	pop	bx
	pop	ax
	pop	cx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	mov	word ptr [di+D_BASE_LO], bx
	mov	byte ptr [di+D_BASE_MID], al
	mov	byte ptr [di+D_BASE_HI], ah
	mov	al, byte ptr [si+D_LIMIT_HI]
	shr	al, 7
	push	cx
	mov	cl, al
	shl	cl, 7
	and	byte ptr [di+D_LIMIT_HI], 7Fh
	or	byte ptr [di+D_LIMIT_HI], cl
	pop	cx
	mov	ax, word ptr es:[si+SG_SIZE_HI]
	mov	bx, word ptr es:[si+SG_SIZE_LO]
	mov	word ptr es:[di+SG_SIZE_HI], ax
	mov	word ptr es:[di+SG_SIZE_LO], bx
@@2:	pop	cx
	pop	bx
	pop	di
	pop	si
	ret

CFS_LEFT	equ	-2	; the LDT entries still to look at
; HIGHEST_ALIAS_END: AX:BX = the highest end, as an offset in the segment at SI, of the aliases
; of it (entries whose SG_LINK has bit 13 and whose SG_FLAGS index is SI's): each alias's base
; less the segment's plus its DESCRIPTOR_LIMIT, the largest kept (compared signed); 0 when SI has
; none (SG_FLAGS bit 14 clear). RESIZE_SEGMENT refuses to shrink a segment below it (error 1Ah).
HIGHEST_ALIAS_END:	push	cx
	push	si
	push	di
	push	bp
	mov	bp, sp
	sub	sp, 2
	push	ds
	call	TASK_DATA
	mov	cx, word ptr ds:[TASK_LDT_TOP]
	shr	cx, 3
	add	cx, 1
	mov	word ptr [bp+CFS_LEFT], cx
	pop	ds
	xor	ax, ax
	xor	bx, bx
	mov	cx, word ptr es:[si+SG_FLAGS]
	rol	cx, 2
	and	cx, 1
	cmp	cx, 0
	jne	@@1
	jmp	@@7
@@1:	shr	si, 3
	xor	di, di
@@2:	test	word ptr es:[di+SG_LINK], 2000h
	jne	@@3
	jmp	@@6
@@3:	mov	cx, word ptr es:[di+SG_FLAGS]
	and	cx, 1FFFh
	cmp	cx, si
	je	@@4
	jmp	@@6
@@4:	push	ax
	push	bx
	shl	si, 3
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	shr	si, 3
	push	ax
	push	bx
	mov	bx, word ptr [di+D_BASE_LO]
	mov	al, byte ptr [di+D_BASE_MID]
	mov	ah, byte ptr [di+D_BASE_HI]
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	push	ax
	push	bx
	xchg	di, si
	call	DESCRIPTOR_LIMIT
	xchg	di, si
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	pop	dx
	pop	cx
	cmp	cx, ax
	jne	@@5
	cmp	dx, bx
	jbe	@@6
	mov	bx, dx
	jmp	short @@6
@@5:	jl	@@6
	mov	ax, cx
	mov	bx, dx
@@6:	add	di, 8
	dec	word ptr [bp+CFS_LEFT]
	je	@@7
	jmp	@@2
@@7:	mov	sp, bp
	pop	bp
	pop	di
	pop	si
	pop	cx
	ret

; RESIZE_SEGMENT_PARAS: INT21_4A_RESIZE_MEMORY's work: the segment FR_ES resized to FR_BX
; paragraphs (RESIZE_SEGMENT); AX 0, or the error with BX the size it could have in paragraphs.
RESIZE_SEGMENT_PARAS:	mov	bx, word ptr [bp+FR_BX]
	mov	al, 4
	call	SHL_32
	mov	cx, word ptr [bp+FR_ES]
	call	@@2
	cmp	ax, 0
	je	@@1
	push	ax
	mov	ax, cx
	mov	bx, dx
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	pop	ax
@@1:	ret
; RESIZE_SEGMENT: Resizes the memory behind selector CX to the byte size AX:BX, growing or
; shrinking its linear block and descriptor limit. Returns AX = 0 on success, or an error code
; (8 no memory, 9 or 1Ah invalid), with CX:DX the size or largest available. RESIZE_SEGMENT_PARAS also
; calls it as its @@2.
RESIZE_SEGMENT	equ	$	; (an equate: a label would end the routine's @@ scope)
RS_SIZE	equ	-4	; the size wanted (dword, AX:BX on entry), later the size set
RS_RECORDED_SIZE	equ	-8	; the size recorded in the task's descriptor table (dword; saved, not read)
RS_BASE	equ	-0Ch	; the segment's linear base (dword)
RS_PARAS	equ	-0Eh	; the new size in paragraphs (the DOS memory path)
@@2:	push	ds
	push	es
	push	si
	push	di
	push	bp
	mov	bp, sp
	sub	sp, 0Eh
	mov	word ptr [bp+RS_SIZE], bx
	mov	word ptr [bp+RS_SIZE+2], ax
	test	ax, 8000h
	je	@@4
	mov	ax, 8
@@3:	call	LARGEST_FREE_LESS_8K
	mov	cx, ax
	mov	dx, bx
	jmp	@@31
@@4:	mov	dx, ax
	or	dx, bx
	cmp	dx, 0
	jne	@@5
	mov	ax, 1Ah
	jmp	@@3
@@5:	sub	bx, 1
	sbb	ax, 0
	mov	dx, ax
	or	dx, bx
	cmp	dx, 0
	jne	@@6
	mov	ax, 1Ah
	jmp	@@3
@@6:	mov	di, cx
	call	CHECK_LDT_SELECTOR
	cmp	ax, 0
	je	@@7
	jmp	@@3
@@7:	mov	ax, word ptr es:[si+SG_LINK]
	rol	ax, 2
	and	ax, 1
	cmp	ax, 0
	je	@@8
	mov	si, word ptr es:[si+SG_LINK]
	and	si, 1FFFh
	shl	si, 3
@@8:	mov	ax, word ptr es:[si+SG_FLAGS]
	rol	ax, 3
	and	ax, 1
	cmp	ax, 0
	je	@@9
	jmp	@@23
@@9:	mov	ax, word ptr es:[si+SG_SIZE_HI]
	mov	bx, word ptr es:[si+SG_SIZE_LO]
	mov	word ptr [bp+RS_RECORDED_SIZE], bx
	mov	word ptr [bp+RS_RECORDED_SIZE+2], ax
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	mov	word ptr [bp+RS_BASE], bx
	mov	word ptr [bp+RS_BASE+2], ax
	call	DESCRIPTOR_LIMIT
	cmp	ax, word ptr [bp+RS_SIZE+2]
	jne	@@10
	cmp	bx, word ptr [bp+RS_SIZE]
@@10:	jne	@@11
	xor	ax, ax
	jmp	@@31
@@11:	jae	@@12
	jmp	@@16
@@12:	call	HIGHEST_ALIAS_END
	cmp	ax, word ptr [bp+RS_SIZE+2]
	jne	@@13
	cmp	bx, word ptr [bp+RS_SIZE]
@@13:	jb	@@14
	mov	ax, 1Ah
	jmp	@@31
@@14:	mov	bx, word ptr [bp+RS_SIZE]
	mov	ax, word ptr [bp+RS_SIZE+2]
	call	SET_SEGMENT_SIZE
	call	DESCRIPTOR_LIMIT
	mov	word ptr [bp+RS_SIZE], bx
	mov	word ptr [bp+RS_SIZE+2], ax
	test	word ptr es:[si+SG_LINK], 8000h
	jne	@@15
	mov	bx, word ptr [bp+RS_BASE]
	mov	ax, word ptr [bp+RS_BASE+2]
	mov	cx, word ptr [bp+RS_SIZE+2]
	mov	dx, word ptr [bp+RS_SIZE]
	call	RESIZE_LINEAR
@@15:	jmp	@@30
@@16:	test	word ptr es:[si+SG_LINK], 8000h
	je	@@17
	jmp	@@20
@@17:	mov	bx, word ptr [bp+RS_BASE]
	mov	ax, word ptr [bp+RS_BASE+2]
	mov	cx, word ptr [bp+RS_SIZE+2]
	mov	dx, word ptr [bp+RS_SIZE]
	call	RESIZE_LINEAR
	cmp	ax, 0
	jne	@@18
	mov	bx, word ptr [bp+RS_SIZE]
	mov	ax, word ptr [bp+RS_SIZE+2]
	call	SET_SEGMENT_SIZE
	xor	ax, ax
	jmp	@@19
@@18:	pop	bx
	pop	ax
	mov	ax, 8
@@19:	jmp	@@31
@@20:	mov	di, word ptr es:[si+SG_FLAGS]
	and	di, 1FFFh
	shl	di, 3
	mov	bx, word ptr [di+D_BASE_LO]
	mov	al, byte ptr [di+D_BASE_MID]
	mov	ah, byte ptr [di+D_BASE_HI]
	push	ax
	push	bx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	push	ax
	push	bx
	xchg	di, si
	call	DESCRIPTOR_LIMIT
	xchg	di, si
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	cmp	ax, word ptr [bp+RS_SIZE+2]
	jne	@@21
	cmp	bx, word ptr [bp+RS_SIZE]
@@21:	jae	@@22
	mov	ax, 1Ah
	jmp	@@31
@@22:	mov	bx, word ptr [bp+RS_SIZE]
	mov	ax, word ptr [bp+RS_SIZE+2]
	call	SET_SEGMENT_SIZE
	xor	ax, ax
	jmp	@@31
@@23:	test	word ptr es:[si+SG_LINK], 8000h
	je	@@24
	mov	ax, 9
	jmp	@@3
@@24:	mov	bx, word ptr [bp+RS_SIZE]
	mov	ax, word ptr [bp+RS_SIZE+2]
	add	bx, 0Fh
	adc	ax, 0
	jb	@@25
	and	bx, -10h
	mov	word ptr [bp+RS_SIZE], bx
	mov	word ptr [bp+RS_SIZE+2], ax
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	cmp	ax, 0
	je	@@26
@@25:	mov	ax, 1Ah
	jmp	@@31
@@26:	mov	word ptr [bp+RS_PARAS], bx
	mov	es, word ptr cs:SEL_COMM_AREA	; (*1)
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	push	di
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_SEGMENT
	mov	ax, bx
	mov	word ptr es:[di+PK_CX], ax
	mov	word ptr es:[di+PK_AX], 4A00h
	mov	ax, word ptr [bp+RS_PARAS]
	mov	word ptr es:[di+PK_BX], ax
	call	SEND_AND_WAIT
	test	word ptr es:[di+PK_REG_FLAGS], 1
	jne	@@27
	xor	ax, ax
	jmp	@@28
@@27:	mov	cx, word ptr es:[di+PK_BX]
	mov	ax, word ptr es:[di+PK_AX]
@@28:	call	RELEASE_PACKET
	pop	di
	cmp	ax, 0
	je	@@29
	push	ax
	mov	bx, cx
	xor	ax, ax
	mov	al, 4
	call	SHL_32
	mov	cx, ax
	mov	dx, bx
	pop	ax
	jmp	@@31
	jmp	@@30
@@29:	xor	ax, ax
	mov	al, 4
	call	SHL_32
; a bug: ES is still the communication area (*1), so this stores into it, not into the task's
; SEG_INFO (SET_SEGMENT_SIZE below writes the right entry, but SYNC_PAIR_DESCRIPTOR at @@31 reads
; SG_LINK from the communication area too)
	mov	word ptr es:[si+SG_SIZE_HI], ax	; (*2)
	mov	word ptr es:[si+SG_SIZE_LO], bx
	call	SET_SEGMENT_SIZE
@@30:	xor	ax, ax
@@31:	push	ax
	mov	ax, si
	shr	ax, 3
	call	SYNC_PAIR_DESCRIPTOR
	pop	ax
	mov	sp, bp
	pop	bp
	pop	di
	pop	si
	pop	es
	pop	ds
	ret

; CHECK_SIZE_LIMIT: carry when AX:BX is 0 or beyond what a segment can hold (clear for 1 to
; 10000h).
CHECK_SIZE_LIMIT:	clc
	cmp	bx, 0
	jne	@@2
	cmp	ax, 1
	je	@@1
	jmp	@@3
@@1:	jmp	@@4
	jmp	@@3	; 	(a forward jmp: TASM writes it short, then a nop)
@@2:	cmp	ax, 0
	je	@@4
@@3:	stc
@@4:	ret

; ALLOC_DOS_SEGMENT: a new LDT entry (ALLOC_SELECTORS; AX 15h and CX:DX 0 when none) given AX:BX
; bytes of conventional memory (ALLOC_DOS_BLOCK, with the frame's flags); BX the selector, CX the
; real mode segment.
ALLOC_DOS_SEGMENT:	push	si
	mov	cx, ax
	mov	dx, bx
	mov	ax, 1
	call	ALLOC_SELECTORS
	cmp	ax, 0
	je	@@1
	xor	cx, cx
	xor	dx, dx
	jmp	@@2
@@1:	mov	si, bx
	mov	ax, cx
	mov	bx, dx
	mov	cx, word ptr [bp+FR_FLAGS]
	call	ALLOC_DOS_BLOCK
@@2:	pop	si
	ret

AM_SIZE	equ	-4	; the size rounded to paragraphs (dword)
AM_DOS_SEG	equ	-6	; the real mode segment the base allocated, returned in CX
AM_FLAGS	equ	-8	; CX on entry, passed in the request's PK_REG_FLAGS
; ALLOC_DOS_BLOCK: AX:BX bytes (rounded to paragraphs) of conventional memory from the base (request
; RQ_DOS_CALL, DF_REGS, DOS 48h; CX passed as the packet's flags) made the LDT entry SI: a data
; selector (92h) marked DOS memory with its SG_SIZE; AX 0, BX the selector, CX the real mode
; segment; else AX the DOS error and CX:DX the largest block in bytes.
ALLOC_DOS_BLOCK:	push	ds
	push	es
	push	di
	push	bp
	mov	bp, sp
	sub	sp, 8
	mov	word ptr [bp+AM_FLAGS], cx
	mov	es, word ptr cs:SEL_COMM_AREA
	test	ax, 0FFF0h
	jne	@@1
	add	bx, 0Fh
	adc	ax, 0
	and	bx, -10h
	mov	word ptr [bp+AM_SIZE], bx
	mov	word ptr [bp+AM_SIZE+2], ax
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	cmp	ax, 0
	je	@@2
@@1:	mov	bx, 0FFFFh
@@2:	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_REGS
	mov	word ptr es:[di+PK_AX], 4800h
	mov	word ptr es:[di+PK_BX], bx
	mov	ax, word ptr [bp+AM_FLAGS]
	mov	word ptr es:[di+PK_REG_FLAGS], ax
	call	SEND_AND_WAIT
	test	word ptr es:[di+PK_REG_FLAGS], 1
	jne	@@3
	xor	ax, ax
	mov	bx, word ptr es:[di+PK_AX]
	jmp	@@4
@@3:	mov	ax, word ptr es:[di+PK_AX]
	mov	bx, word ptr es:[di+PK_BX]
@@4:	call	RELEASE_PACKET
	cmp	ax, 0
	je	@@5
	push	ax
	mov	al, 4
	call	SHL_32
	mov	cx, ax
	mov	dx, bx
	pop	ax
	jmp	@@6
@@5:	mov	word ptr [bp+AM_DOS_SEG], bx
	mov	al, 4
	call	SHL_32
	push	si
	push	0FFFFh
	push	ax
	push	bx
	mov	bx, word ptr [bp+AM_SIZE]
	mov	ax, word ptr [bp+AM_SIZE+2]
	push	ax
	push	bx
	push	92h
; MS_BIG: a bug: the LDT index again, so an odd index gets the 386 default size bit (MAKE_SELECTOR
; keeps bit 0); ALLOC_LINEAR_SEGMENT pushes 0 here
	push	si	; (*1)
	call	MAKE_SELECTOR
	push	ax
	push	cx
	mov	cx, ax
	call	DESCRIPTOR_ADDRESS
	pop	cx
	call	TASK_GDT_ALIAS
	push	cx
	mov	cx, 1
	and	cx, 1
	ror	cx, 3
	and	word ptr es:[si+SG_FLAGS], 0DFFFh
	or	word ptr es:[si+SG_FLAGS], cx
	pop	cx
	mov	bx, word ptr [bp+AM_SIZE]
	mov	ax, word ptr [bp+AM_SIZE+2]
	mov	word ptr es:[si+SG_SIZE_HI], ax
	mov	word ptr es:[si+SG_SIZE_LO], bx
	pop	bx
	mov	cx, word ptr [bp+AM_DOS_SEG]
	xor	ax, ax
@@6:	mov	sp, bp
	pop	bp
	pop	di
	pop	es
	pop	ds
	ret

; SELECTOR_FOR_LINEAR: a new LDT data selector (92h) for the existing memory at linear CX:DX
; (below 16 MB: CH 0, else error 19h), AX:BX bytes, marked DOS memory and not its own
; (FREE_SELECTOR frees no memory with it); AX 0, BX the selector, CX the address in paragraphs.
; Callers: INT21_E8 AL 3, INT21_88, INT21_65. A bug at (*1): with no free LDT entry add sp,8
; drops four words where two were pushed, so the pops and the ret go wrong.
SELECTOR_FOR_LINEAR:	push	ds
	push	es
	push	si
	push	di
	cmp	ch, 0
	je	@@1
	mov	ax, 19h
	jmp	@@3
@@1:	push	ax
	push	bx
	mov	ax, 1
	call	ALLOC_SELECTORS
	cmp	ax, 0
	je	@@2
	add	sp, 8	; (*1)
	jmp	@@3
@@2:	mov	si, bx
	pop	bx
	pop	ax
	push	ax
	push	bx
	push	si
	push	0FFFFh
	push	cx
	push	dx
	push	ax
	push	bx
	mov	ax, cx
	mov	bx, dx
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	mov	di, bx
	push	92h
	push	si	; MS_BIG: the same bug as ALLOC_DOS_BLOCK (*1) (the LDT index as the default size bit)  (*2)
	call	MAKE_SELECTOR
	push	cx
	mov	cx, ax
	call	DESCRIPTOR_ADDRESS
	pop	cx
	call	TASK_GDT_ALIAS
	mov	cx, ax
	push	cx
	mov	cx, 1
	and	cx, 1
	ror	cx, 3
	and	word ptr es:[si+SG_FLAGS], 0DFFFh
	or	word ptr es:[si+SG_FLAGS], cx
	pop	cx
	push	cx
	mov	cx, 1
	and	cx, 1
	ror	cx, 1
	and	word ptr es:[si+SG_LINK], 7FFFh
	or	word ptr es:[si+SG_LINK], cx
	pop	cx
	pop	bx
	pop	ax
	mov	word ptr es:[si+SG_SIZE_HI], ax
	mov	word ptr es:[si+SG_SIZE_LO], bx
	mov	bx, cx
	mov	cx, di
	xor	ax, ax
@@3:	pop	di
	pop	si
	pop	es
	pop	ds
	ret
; INT21_E8: INT 21h function E8h (from INT21_EXT_TABLE).
INT21_E8	equ	$
	push	es
	mov	ax, word ptr [bp+FR_AX]
	cmp	al, 0
	jne	@@5
	mov	ax, word ptr [bp+FR_CX]
	mov	bx, word ptr [bp+FR_DX]
	call	ALLOC_LINEAR_SEGMENT
	cmp	ax, 0
	je	@@4
	call	LARGEST_FREE_LESS_8K
	mov	word ptr [bp+FR_CX], cx
	mov	word ptr [bp+FR_DX], dx
@@4:	jmp	@@15
@@5:	cmp	al, 1
	jne	@@6
	call	MAKE_SUB_ALIAS
	jmp	@@15
@@6:	cmp	al, 2
	jne	@@9
	mov	ax, word ptr [bp+FR_CX]
	mov	bx, word ptr [bp+FR_DX]
	call	ALLOC_DOS_SEGMENT
	cmp	ax, 0
	je	@@7
	mov	word ptr [bp+FR_CX], cx
	mov	word ptr [bp+FR_DX], dx
	jmp	@@8
@@7:	mov	word ptr [bp+FR_BX], cx
@@8:	jmp	@@15
@@9:	cmp	al, 3
	jne	@@11
	mov	ax, word ptr [bp+FR_CX]
	mov	bx, word ptr [bp+FR_DX]
	mov	cx, word ptr [bp+FR_SI]
	mov	dx, word ptr [bp+FR_BX]
	call	SELECTOR_FOR_LINEAR
	cmp	ax, 0
	jne	@@10
	mov	word ptr [bp+FR_BX], cx
@@10:	jmp	@@15
@@11:	cmp	al, 4
	jne	@@12
	mov	ax, word ptr [bp+FR_CX]
	mov	bx, word ptr [bp+FR_DX]
	mov	cx, word ptr [bp+FR_BX]
	call	@@24
	jmp	@@15
@@12:	cmp	al, 5
	jne	@@13
	call	MAKE_SUB_ALIAS_PAIR
	jmp	@@15
@@13:	cmp	al, 6
	jne	@@14
	call	@@17
	jmp	@@15
@@14:	mov	ax, 1
@@15:	pop	es
	cmp	ax, 0
	jne	@@16
	mov	word ptr [bp+FR_AX], bx
	and	word ptr [bp+FR_FLAGS], -2
	ret
	jmp	@@17	; (not reached)
@@16:	or	word ptr [bp+FR_FLAGS], 1
	mov	word ptr [bp+FR_AX], ax
	ret
@@17:	push	ds
	call	TASK_DATA
	mov	si, 188h
	mov	bx, 0
@@18:	cmp	bx, 8
	jge	@@19
	cmp	word ptr [bx+si], 0
	je	@@20
	add	bx, 2
	jmp	@@18
@@19:	jmp	@@23
@@20:	push	bx
	mov	cx, 1
	call	FIND_FREE_GDT
	jb	@@23
	or	ax, 3
	push	ax
	xor	ax, ax
	mov	bx, word ptr [bp+FR_CX]
	call	ALLOC_MAPPED
	cmp	ax, 0
	je	@@21
	add	sp, 4
	jmp	short @@23
@@21:	pop	ax
	pop	bx
	push	ax
	call	TASK_DATA
	mov	word ptr [bx+TASK_RESERVED_SELS], ax
	push	cx
	mov	cx, ax
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	ax, cx
	mov	bx, dx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	xor	ax, ax
	mov	bx, word ptr [bp+FR_CX]
	push	cx
	push	ax
	push	bx
	sub	bx, 1
	sbb	ax, 0
	mov	word ptr [si+D_LIMIT], bx
	mov	cl, byte ptr [si+D_LIMIT_HI]
	and	cl, 0F0h
	and	al, 0Fh
	or	cl, al
	mov	byte ptr [si+D_LIMIT_HI], cl
	pop	bx
	pop	ax
	pop	cx
	mov	byte ptr [si+D_ACCESS], 0F2h
	pop	bx
	xor	ax, ax
@@22:	pop	ds
	ret
@@23:	or	word ptr [bp+FR_FLAGS], 1
	mov	ax, 1
	jmp	@@22
@@24:	jmp	INT21_UNSUPPORTED

; argument (ret 0Eh removes all 7 words): the parent index for both descriptors (MS_PARENT), FFFFh
; for none
CRM_PARENT	equ	4
CRM_INDEX	equ	6	; the LDT index of the data descriptor; the code descriptor takes the next
CRM_BIG	equ	8	; the code descriptor's default size bit (MS_BIG)
CRM_SIZE	equ	0Ah	; the size of both (dword)
CRM_BASE	equ	0Eh	; the linear base of both (dword)
; MAKE_DATA_CODE_PAIR: two descriptors with the same base and size made with MAKE_SELECTOR, a
; data segment (92h) at CRM_INDEX and a code segment (9Ah, its default size bit CRM_BIG) at the
; next index, each one's SG_LINK the other's index and the code one's bit 14 set (the second of
; the pair); returns AX the data selector (RPL 3).
MAKE_DATA_CODE_PAIR:	push	bp
	mov	bp, sp
	push	es
	push	ds
	push	si
	mov	bx, word ptr [bp+CRM_INDEX]
	push	bx
	push	word ptr [bp+CRM_PARENT]
	push	word ptr [bp+CRM_BASE+2]
	push	word ptr [bp+CRM_BASE]
	push	word ptr [bp+CRM_SIZE+2]
	push	word ptr [bp+CRM_SIZE]
	push	92h
	push	0
	inc	bx
	push	bx
	push	word ptr [bp+CRM_PARENT]
	push	word ptr [bp+CRM_BASE+2]
	push	word ptr [bp+CRM_BASE]
	push	word ptr [bp+CRM_SIZE+2]
	push	word ptr [bp+CRM_SIZE]
	push	9Ah
	push	word ptr [bp+CRM_BIG]
	call	MAKE_SELECTOR
	call	MAKE_SELECTOR
	mov	bx, ax
	push	cx
	mov	cx, ax
	call	DESCRIPTOR_ADDRESS
	pop	cx
	call	TASK_GDT_ALIAS
	mov	cx, ax
	shr	cx, 3
	inc	cx
	and	cx, 1FFFh
	and	word ptr es:[si+SG_LINK], 0E000h
	or	word ptr es:[si+SG_LINK], cx
	dec	cx
	add	si, 8
	and	cx, 1FFFh
	and	word ptr es:[si+SG_LINK], 0E000h
	or	word ptr es:[si+SG_LINK], cx
	push	cx
	mov	cx, 1
	and	cx, 1
	ror	cx, 2
	and	word ptr es:[si+SG_LINK], 0BFFFh
	or	word ptr es:[si+SG_LINK], cx
	pop	cx
	pop	si
	pop	ds
	pop	es
	pop	bp
	ret	0Eh
; INT21_E7: INT 21h function E7h (from INT21_EXT_TABLE).
INT21_E7	equ	$
	push	ds
	push	es
	mov	ax, word ptr [bp+FR_BX]
; RETURN_ZERO_AX clears carry, so the jae always jumps: error 1Ch is never returned
	call	RETURN_ZERO_AX	; (*1)
	jae	@@1
	mov	ax, 1Ch
	jmp	@@4
@@1:	mov	si, ax
	call	ALLOC_SELECTOR_PAIR
	cmp	ax, 0
	je	@@2
	jmp	@@4
@@2:	push	bx
	mov	ax, word ptr [bp+FR_CX]
	mov	bx, word ptr [bp+FR_DX]
	call	ALLOC_LINEAR_ROUNDED
	cmp	ax, 0
	je	@@3
	pop	bx
	jmp	@@4
@@3:	pop	bx
	push	cx
	push	dx
	push	word ptr [bp+FR_CX]
	push	word ptr [bp+FR_DX]
	push	si
	push	bx
	push	0FFFFh
	call	MAKE_DATA_CODE_PAIR
	add	ax, 8
	mov	word ptr [bp+FR_AX], ax
	jmp	@@5
@@4:	mov	word ptr [bp+FR_AX], ax
	call	LARGEST_FREE_LESS_8K
	mov	word ptr [bp+FR_CX], cx
	mov	word ptr [bp+FR_DX], dx
	or	word ptr [bp+FR_FLAGS], 1
	jmp	@@6
@@5:	and	word ptr [bp+FR_FLAGS], -2
@@6:	pop	es
	pop	ds
	ret

AS2_SIZE_HI	equ	-4	; AX on entry: the size's high word
AS2_SIZE_LO	equ	-2	; BX on entry: the size's low word
; ALLOC_LINEAR_SEGMENT: a new LDT data selector (92h) for AX:BX bytes of the kernel's linear memory
; (ALLOC_LINEAR_ROUNDED); AX 0 and BX the selector, else ALLOC_SELECTORS' or ALLOC_LINEAR_ROUNDED's
; error.
ALLOC_LINEAR_SEGMENT:	push	bp
	mov	bp, sp
	sub	sp, 4
	mov	word ptr [bp+AS2_SIZE_LO], bx
	mov	word ptr [bp+AS2_SIZE_HI], ax
	mov	ax, 1
	call	ALLOC_SELECTORS
	cmp	ax, 0
	je	@@1
	jmp	@@3
@@1:	push	bx
	mov	ax, word ptr [bp+AS2_SIZE_HI]
	mov	bx, word ptr [bp+AS2_SIZE_LO]
	call	ALLOC_LINEAR_ROUNDED
	cmp	ax, 0
	je	@@2
	pop	bx
	jmp	@@3
@@2:	push	0FFFFh
	push	cx
	push	dx
	push	word ptr [bp+AS2_SIZE_HI]
	push	word ptr [bp+AS2_SIZE_LO]
	push	92h
	push	0
	call	MAKE_SELECTOR
	mov	bx, ax
	xor	ax, ax
@@3:	mov	sp, bp
	pop	bp
	ret

; CHECK_DESCRIPTOR: AX 0 when DS is an LDT selector in use (CHECK_LDT_SELECTOR, whose error it
; returns otherwise) whose memory is not DOS memory (SG_FLAGS bit 13 of it, or of its pair's first
; when SG_LINK bit 14 is set), else 9; no carry. ES:SI is left at the SEG_INFO entry (the pair's
; first). DS is left as the task's LDT alias, with DS:SI the descriptor (CHECK_LDT_SELECTOR);
; MAKE_SUB_ALIAS relies on this.
CHECK_DESCRIPTOR:	push	di
	mov	di, ds
	call	CHECK_LDT_SELECTOR
	cmp	ax, 0
	je	@@1
	jmp	@@4
@@1:	mov	ax, word ptr es:[si+SG_LINK]
	rol	ax, 2
	and	ax, 1
	cmp	ax, 0
	je	@@2
	mov	si, word ptr es:[si+SG_LINK]
	and	si, 1FFFh
	shl	si, 3
@@2:	mov	ax, word ptr es:[si+SG_FLAGS]
	rol	ax, 3
	and	ax, 1
	cmp	ax, 0
	je	@@3
	mov	ax, 9
	jmp	@@4
@@3:	xor	ax, ax
@@4:	pop	di
	ret

; MAKE_SUB_ALIAS: INT21_E8 function 1: a new descriptor aliasing part of the caller's DS segment
; (checked by CHECK_DESCRIPTOR, errors 9 and 17h; its pair's first for a code half; SI its entry
; then; the frame's SI:BX the offset in it, CX:DX the size; error 1Ah when that passes the
; segment's SG_SIZE, compared signed), with the segment's access byte and default size bit and
; SI's index as its parent; BX the new selector; 15h when no LDT entry is free.
MAKE_SUB_ALIAS:	push	ds
	push	es
	push	di
	push	si
	call	CHECK_DESCRIPTOR
	cmp	ax, 0
	je	@@1
	jmp	@@4
@@1:	mov	ax, word ptr [bp+FR_SI]
	mov	bx, word ptr [bp+FR_BX]
	push	ax
	push	bx
	mov	ax, word ptr [bp+FR_CX]
	mov	bx, word ptr [bp+FR_DX]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	push	ax
	push	bx
	mov	ax, word ptr es:[si+SG_SIZE_HI]
	mov	bx, word ptr es:[si+SG_SIZE_LO]
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	jge	@@2
	mov	ax, 1Ah
	jmp	@@4
@@2:	mov	ax, 1
	call	ALLOC_SELECTORS
	cmp	ax, 0
	je	@@3
	jmp	@@4
@@3:	push	bx
	shr	si, 3
	push	si
	shl	si, 3
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	push	ax
	push	bx
	mov	ax, word ptr [bp+FR_SI]
	mov	bx, word ptr [bp+FR_BX]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	push	ax
	push	bx
	push	word ptr [bp+FR_CX]
	push	word ptr [bp+FR_DX]
	mov	al, byte ptr [si+D_ACCESS]
	push	ax
	mov	al, byte ptr [si+D_LIMIT_HI]
	shr	al, 6
	and	al, 1
	push	ax
	call	MAKE_SELECTOR
	mov	bx, ax
	xor	ax, ax
@@4:	pop	si
	pop	di
	pop	es
	pop	ds
	ret
; after the push bp of MAKE_SUB_ALIAS_PAIR (*1): the offset in the segment (dword, the caller's
; SI:DI)
GD_OFFSET	equ	-4
GD_SIZE	equ	-8	; the size (dword, the caller's CX:DX)
GD_BIG	equ	-0Ah	; the default size bit for the code descriptor (from RETURN_ZERO_AX: always 0)
GD_INDEX	equ	-0Ch	; the first index of the pair ALLOC_SELECTOR_PAIR found
; MAKE_SUB_ALIAS_PAIR: INT21_E8 function 5: as MAKE_SUB_ALIAS, but a data/code pair (through
; MAKE_DATA_CODE_PAIR) over the part of the segment given (the frame's SI:DI the offset, CX:DX the
; size), both with the segment as parent; BX the pair's code selector.
MAKE_SUB_ALIAS_PAIR:	push	ds
	push	es
	push	di
	push	si
	mov	ax, word ptr [bp+FR_CX]
	mov	bx, word ptr [bp+FR_DX]
	mov	cx, word ptr [bp+FR_SI]
	mov	dx, word ptr [bp+FR_DI]
	mov	di, word ptr [bp+FR_BX]
	push	bp	; (*1)
	mov	bp, sp
	sub	sp, 0Ch
	mov	word ptr [bp+GD_SIZE], bx
	mov	word ptr [bp+GD_SIZE+2], ax
	mov	word ptr [bp+GD_OFFSET+2], cx
	mov	word ptr [bp+GD_OFFSET], dx
	mov	ax, di
; as in INT21_E7: carry is always clear, error 1Ch is never returned, and GD_BIG is 0
	call	RETURN_ZERO_AX	; (*2)
	jae	@@1
	mov	ax, 1Ch
	jmp	@@6
@@1:	mov	word ptr [bp+GD_BIG], ax
	call	CHECK_DESCRIPTOR
	cmp	ax, 0
	je	@@2
	jmp	@@6
@@2:	mov	bx, word ptr [bp+GD_OFFSET]
	mov	ax, word ptr [bp+GD_OFFSET+2]
	add	bx, word ptr [bp+GD_SIZE]
	adc	ax, word ptr [bp+GD_SIZE+2]
	push	ax
	push	bx
	mov	ax, word ptr es:[si+SG_SIZE_HI]
	mov	bx, word ptr es:[si+SG_SIZE_LO]
	pop	dx
	pop	cx
	cmp	ax, cx
	jne	@@3
	cmp	bx, dx
@@3:	jae	@@4
	mov	ax, 1Ah
	jmp	@@6
@@4:	call	ALLOC_SELECTOR_PAIR
	cmp	ax, 0
	je	@@5
	jmp	@@6
@@5:	mov	word ptr [bp+GD_INDEX], bx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	add	bx, word ptr [bp+GD_OFFSET]
	adc	ax, word ptr [bp+GD_OFFSET+2]
	push	ax
	push	bx
	push	word ptr [bp+GD_SIZE+2]
	push	word ptr [bp+GD_SIZE]
	push	word ptr [bp+GD_BIG]
	push	word ptr [bp+GD_INDEX]
	shr	si, 3
	push	si
	call	MAKE_DATA_CODE_PAIR
	add	ax, 8
	mov	bx, ax
	xor	ax, ax
@@6:	mov	sp, bp
	pop	bp
	pop	si
	pop	di
	pop	es
	pop	ds
	ret
; INT21_EA: INT 21h function EAh (from INT21_EXT_TABLE). The div at (*1) overflows when the
; segment would take 10000h or more pieces of the step (a step under 100h on a large segment).
INT21_EA	equ	$
; locals at positive offsets (BP = SP after sub sp, 1Eh): the size of each piece (the caller's
; CX:DX), high word
EA_PIECE_HI	equ	0
EA_PIECE_LO	equ	2	; its low word
EA_STEP_HI	equ	4	; the distance between the pieces' bases (the caller's SI:BX), high word
EA_STEP_LO	equ	6	; its low word
EA_COUNT	equ	8	; the number of pieces, returned in BX
EA_LEFT	equ	0Ah	; the pieces still to make
EA_INDEX	equ	0Ch	; the LDT index of the next piece
EA_PARENT	equ	0Eh	; the segment's own index, each piece's parent
EA_BASE_HI	equ	10h	; the next piece's linear base, high word
EA_BASE_LO	equ	12h	; its low word
EA_ACCESS	equ	14h	; the segment's access byte, for each piece
EA_BIG	equ	16h	; the segment's default size bit, for each piece
EA_REST_HI	equ	18h	; the bytes of the segment from the next piece's base, high word
EA_REST_LO	equ	1Ah	; its low word
EA_FIRST	equ	1Ch	; the first piece's selector, returned in AX
	push	ds
	push	es
	push	di
	push	si
	mov	ax, word ptr [bp+FR_CX]
	mov	bx, word ptr [bp+FR_DX]
	mov	cx, word ptr [bp+FR_SI]
	mov	dx, word ptr [bp+FR_BX]
	push	bp
	sub	sp, 1Eh
	mov	bp, sp
	mov	word ptr [bp+EA_PIECE_HI], ax
	mov	word ptr [bp+EA_PIECE_LO], bx
	mov	word ptr [bp+EA_STEP_HI], cx
	mov	word ptr [bp+EA_STEP_LO], dx
	push	ax
	push	bx
	mov	ax, cx
	mov	bx, dx
	call	CHECK_SIZE_LIMIT
	jae	@@7
	pop	ax
	pop	ax
	mov	ax, 1Bh
	jmp	@@20
@@7:	pop	bx
	pop	ax
	call	CHECK_DESCRIPTOR
	cmp	ax, 0
	je	@@8
	jmp	@@20
@@8:	mov	ax, word ptr es:[si+SG_SIZE_HI]
	mov	bx, word ptr es:[si+SG_SIZE_LO]
	mov	dx, ax
	mov	ax, bx
	cmp	word ptr [bp+EA_STEP_HI], 0
	jne	@@10
	div	word ptr [bp+EA_STEP_LO]	; (*1)
	cmp	dx, 0
	je	@@9
	inc	ax
@@9:	jmp	@@12
@@10:	cmp	ax, 0
	je	@@11
	inc	dx
@@11:	mov	ax, dx
@@12:	push	ax
	call	ALLOC_SELECTORS
	cmp	ax, 0
	je	@@13
	pop	ax
	jmp	@@20
@@13:	pop	ax
	mov	word ptr [bp+EA_COUNT], ax
	mov	word ptr [bp+EA_LEFT], ax
	mov	word ptr [bp+EA_INDEX], bx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	mov	word ptr [bp+EA_BASE_HI], ax
	mov	word ptr [bp+EA_BASE_LO], bx
	shr	si, 3
	mov	word ptr [bp+EA_PARENT], si
	shl	si, 3
	mov	al, byte ptr [si+D_ACCESS]
	mov	word ptr [bp+EA_ACCESS], ax
	mov	al, byte ptr [si+D_LIMIT_HI]
	shr	al, 6
	and	al, 1
	mov	word ptr [bp+EA_BIG], ax
	mov	ax, word ptr es:[si+SG_SIZE_HI]
	mov	bx, word ptr es:[si+SG_SIZE_LO]
	mov	word ptr [bp+EA_REST_HI], ax
	mov	word ptr [bp+EA_REST_LO], bx
	mov	word ptr [bp+EA_FIRST], 0
@@14:	push	word ptr [bp+EA_INDEX]
	push	word ptr [bp+EA_PARENT]
	push	word ptr [bp+EA_BASE_HI]
	push	word ptr [bp+EA_BASE_LO]
	mov	ax, word ptr [bp+EA_PIECE_HI]
	mov	bx, word ptr [bp+EA_PIECE_LO]
	push	ax
	push	bx
	mov	ax, word ptr [bp+EA_REST_HI]
	mov	bx, word ptr [bp+EA_REST_LO]
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	jge	@@15
	push	word ptr [bp+EA_REST_HI]
	push	word ptr [bp+EA_REST_LO]
	jmp	@@16
@@15:	push	word ptr [bp+EA_PIECE_HI]
	push	word ptr [bp+EA_PIECE_LO]
@@16:	push	word ptr [bp+EA_ACCESS]
	push	word ptr [bp+EA_BIG]
	call	MAKE_SELECTOR
	cmp	word ptr [bp+EA_FIRST], 0
	jne	@@17
	mov	word ptr [bp+EA_FIRST], ax
@@17:	dec	word ptr [bp+EA_LEFT]
	jne	@@18
	jmp	@@19
@@18:	mov	ax, word ptr [bp+EA_BASE_HI]
	mov	bx, word ptr [bp+EA_BASE_LO]
	add	bx, word ptr [bp+EA_STEP_LO]
	adc	ax, word ptr [bp+EA_STEP_HI]
	mov	word ptr [bp+EA_BASE_HI], ax
	mov	word ptr [bp+EA_BASE_LO], bx
	mov	ax, word ptr [bp+EA_REST_HI]
	mov	bx, word ptr [bp+EA_REST_LO]
	sub	bx, word ptr [bp+EA_STEP_LO]
	sbb	ax, word ptr [bp+EA_STEP_HI]
	mov	word ptr [bp+EA_REST_HI], ax
	mov	word ptr [bp+EA_REST_LO], bx
	inc	word ptr [bp+EA_INDEX]
	jmp	@@14
@@19:	mov	ax, word ptr [bp+EA_FIRST]
	mov	bx, word ptr [bp+EA_COUNT]
	xor	cx, cx
	jmp	@@21
@@20:	mov	cx, 1
@@21:	add	sp, 1Eh
	pop	bp
	mov	word ptr [bp+FR_AX], ax
	mov	word ptr [bp+FR_BX], bx
	cmp	cx, 0
	jne	@@22
	and	word ptr [bp+FR_FLAGS], -2
	jmp	@@23
@@22:	or	word ptr [bp+FR_FLAGS], 1
@@23:	pop	si
	pop	di
	pop	es
	pop	ds
	ret
; INT21_ED: INT 21h function EDh (from INT21_EXT_TABLE).
INT21_ED	equ	$
	push	ds
	push	es
	mov	di, word ptr [bp+FR_BX]
	cmp	di, 0
	jne	@@24
	mov	word ptr [bp+FR_AX], 0
	mov	word ptr [bp+FR_CX], 0
	mov	word ptr [bp+FR_DX], 0
	mov	word ptr [bp+FR_SI], 0
	mov	word ptr [bp+FR_BX], 0
	jmp	@@33
@@24:	mov	ax, di
	shr	ax, 2
	and	ax, 1
	cmp	ax, 0
	jne	@@25
	mov	ax, 17h
	jmp	@@34
@@25:	mov	ax, di
	shr	ax, 3
	push	cx
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	cx, word ptr ds:[LDT_ENTRY_COUNT]
	cmp	ax, cx
	pop	ds
	pop	cx
	jb	@@26
	mov	ax, 9
	jmp	@@34
@@26:	push	cx
	mov	cx, di
	call	DESCRIPTOR_ADDRESS
	pop	cx
	call	TASK_GDT_ALIAS
	mov	ax, word ptr es:[si+SG_FLAGS]
	rol	ax, 1
	and	ax, 1
	cmp	ax, 0
	jne	@@28
@@27:	mov	ax, 9
	jmp	@@34
@@28:	test	byte ptr [si+D_ACCESS], 80h
	je	@@27
	mov	ax, word ptr es:[si+SG_SIZE_HI]
	mov	bx, word ptr es:[si+SG_SIZE_LO]
	push	ax
	push	bx
	call	DESCRIPTOR_LIMIT
	pop	dx
	pop	cx
	cmp	cx, ax
	jne	@@29
	cmp	dx, bx
	jbe	@@30
	mov	bx, dx
	jmp	short @@30
@@29:	jl	@@30
	mov	ax, cx
	mov	bx, dx
@@30:	mov	word ptr [bp+FR_CX], ax
	mov	word ptr [bp+FR_DX], bx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	mov	word ptr [bp+FR_SI], ax
	mov	word ptr [bp+FR_BX], bx
	mov	ax, word ptr es:[si+SG_FLAGS]
	rol	ax, 3
	and	ax, 1
	cmp	ax, 0
	je	@@31
	mov	word ptr [bp+FR_AX], 2
	jmp	@@33
@@31:	test	word ptr es:[si+SG_LINK], 2000h
	je	@@32
	mov	word ptr [bp+FR_AX], 1
	mov	di, word ptr es:[si+SG_FLAGS]
	and	di, 1FFFh
	mov	ax, di
	shl	ax, 1
	or	ax, 1
	shl	ax, 2
	or	ax, 3
	mov	word ptr [bp+FR_DI], ax
	shl	di, 3
	mov	bx, word ptr [di+D_BASE_LO]
	mov	al, byte ptr [di+D_BASE_MID]
	mov	ah, byte ptr [di+D_BASE_HI]
	push	ax
	push	bx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	mov	word ptr [bp+FR_SI], ax
	mov	word ptr [bp+FR_BX], bx
	jmp	@@33
@@32:	mov	word ptr [bp+FR_AX], 0
@@33:	and	word ptr [bp+FR_FLAGS], -2
	jmp	@@35
@@34:	mov	word ptr [bp+FR_AX], ax
	or	word ptr [bp+FR_FLAGS], 1
@@35:	pop	es
	pop	ds
	ret
; @@36 (moves the base of the descriptor at SI and of its aliases): the amount added to the base
; (dword, AX:BX on entry)
MB_DELTA	equ	-4
@@36:	push	bp
	mov	bp, sp
	sub	sp, 4
	push	cx
	push	si
	push	di
	mov	word ptr [bp+MB_DELTA+2], ax
	mov	word ptr [bp+MB_DELTA], bx
	mov	cx, word ptr es:[si+SG_FLAGS]
	rol	cx, 2
	and	cx, 1
	cmp	cx, 0
	jne	@@37
	jmp	@@40
@@37:	xor	di, di
	shr	si, 3	; (*1)
	push	ds
	call	TASK_DATA
	mov	cx, word ptr ds:[TASK_LDT_TOP]
	shr	cx, 3
	add	cx, 1
	pop	ds
@@38:	add	di, 8
	test	word ptr es:[di+SG_LINK], 2000h
	je	@@39
	mov	bx, word ptr es:[di+SG_FLAGS]
	and	bx, 1FFFh
	cmp	bx, si
	jne	@@39
	mov	ax, word ptr [bp+MB_DELTA+2]
	mov	bx, word ptr [bp+MB_DELTA]
	push	si
	mov	si, di
	call	@@36
	pop	si
@@39:	loop	@@38
@@40:	mov	ax, word ptr [bp+MB_DELTA+2]
	mov	bx, word ptr [bp+MB_DELTA]
	push	ax
	push	bx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	mov	ax, si
	shr	ax, 3
	call	SYNC_PAIR_DESCRIPTOR
	pop	di
	pop	si
	pop	cx
	mov	sp, bp
	pop	bp
	ret
; SET_ALIAS_BASE: INT 21h function E9h, AL 6: moves the alias descriptor at SI to AX:BX after
; checking that it still fits inside its parent segment, and its own aliases with it (@@36). Returns
; AX 9 if SI is not an alias, 1Ah if it would pass the parent's end, else adjusts the base by the
; difference. Two bugs: the check takes AX:BX as an offset in the parent (*1), the move as a linear
; base (*2); and @@36 shifts SI right by 3 (INT21_ED (*1)) for a descriptor with aliases and does
; not shift it back before patching [si+D_BASE_*], so the wrong descriptor is changed.
SET_ALIAS_BASE	equ	$	; (an equate: a label would end the routine's @@ scope)
SAB_BASE	equ	-4	; AX:BX on entry: the base wanted (dword)
	push	bp
	mov	bp, sp
	sub	sp, 4
	test	word ptr es:[si+SG_LINK], 2000h
	jne	@@41
	mov	ax, 9
	jmp	@@43
@@41:	mov	di, word ptr es:[si+SG_FLAGS]
	and	di, 1FFFh
	shl	di, 3
	mov	word ptr [bp+SAB_BASE+2], ax	; (*1)
	mov	word ptr [bp+SAB_BASE], bx
	push	ax
	push	bx
	mov	ax, word ptr es:[si+SG_SIZE_HI]
	mov	bx, word ptr es:[si+SG_SIZE_LO]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	push	ax
	push	bx
	mov	ax, word ptr es:[di+SG_SIZE_HI]
	mov	bx, word ptr es:[di+SG_SIZE_LO]
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	jge	@@42
	mov	ax, 1Ah
	jmp	@@43
@@42:	mov	bx, word ptr [si+D_BASE_LO]	; (*2)
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	push	ax
	push	bx
	mov	ax, word ptr [bp+SAB_BASE+2]
	mov	bx, word ptr [bp+SAB_BASE]
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	call	@@36
@@43:	mov	sp, bp
	pop	bp
	ret
; SET_SELECTOR_ATTRIBUTES: INT 21h function E9h (from INT21_EXT_TABLE): the LDT selector BX changed
; by the caller's AL: 1 a code segment (access FAh), 2 a data segment (F2h), 3 and 4 the default
; size bit cleared or set, 5 resized to CX:DX (RESIZE_SEGMENT; on failure CX:DX the largest
; available), 6 an alias moved to CX:DX (SET_ALIAS_BASE); others error 14h. Errors in AX with
; carry: 9 (null, index past LDT_ENTRY_COUNT, not in use) or 17h (a GDT selector). A bug: the index
; test is jle (*1), so index 1000h passes and the SEG_INFO read at (*2) faults past the table.
SET_SELECTOR_ATTRIBUTES:	push	ds
	push	es
	push	si
	push	di
	mov	bx, word ptr [bp+FR_BX]
	cmp	bx, 0
	jne	@@1
	mov	ax, 9
	jmp	near ptr @@12
@@1:	mov	ax, bx
	shr	ax, 2
	and	ax, 1
	cmp	ax, 0
	jne	@@2
	mov	ax, 17h
	jmp	near ptr @@12
@@2:	mov	ax, bx
	shr	ax, 3
	push	cx
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	cx, word ptr ds:[LDT_ENTRY_COUNT]	; (*1)
	cmp	ax, cx
	pop	ds
	pop	cx
	jle	@@3
	mov	ax, 9
	jmp	near ptr @@12
@@3:	push	cx
	mov	cx, bx
	call	DESCRIPTOR_ADDRESS
	pop	cx
	call	TASK_GDT_ALIAS
	mov	ax, word ptr es:[si+SG_FLAGS]	; (*2)
	rol	ax, 1
	and	ax, 1
	cmp	ax, 0
	jne	@@4
	mov	ax, 9
	jmp	near ptr @@12
@@4:	mov	ax, word ptr [bp+FR_AX]
	cmp	al, 1
	jne	@@5
	mov	byte ptr [si+D_ACCESS], -6
	xor	ax, ax
	jmp	@@12
@@5:	cmp	al, 2
	jne	@@6
	mov	byte ptr [si+D_ACCESS], -0Eh
	xor	ax, ax
	jmp	@@12
@@6:	cmp	al, 3
	jne	@@7
	push	cx
	mov	cl, 0
	and	cl, 1
	shl	cl, 6
	and	byte ptr [si+D_LIMIT_HI], -41h
	or	byte ptr [si+D_LIMIT_HI], cl
	pop	cx
	xor	ax, ax
	jmp	@@12
@@7:	cmp	al, 4
	jne	@@8
	push	cx
	mov	cl, 1
	and	cl, 1
	shl	cl, 6
	and	byte ptr [si+D_LIMIT_HI], -41h
	or	byte ptr [si+D_LIMIT_HI], cl
	pop	cx
	xor	ax, ax
	jmp	@@12
@@8:	cmp	al, 5
	jne	@@10
	mov	cx, word ptr [bp+FR_BX]
	mov	ax, word ptr [bp+FR_CX]
	mov	bx, word ptr [bp+FR_DX]
	call	RESIZE_SEGMENT
	cmp	ax, 0
	je	@@9
	mov	word ptr [bp+FR_CX], cx
	mov	word ptr [bp+FR_DX], dx
@@9:	jmp	@@12
@@10:	cmp	al, 6
	jne	@@11
	mov	ax, word ptr [bp+FR_CX]
	mov	bx, word ptr [bp+FR_DX]
	call	SET_ALIAS_BASE
	jmp	@@12
@@11:	mov	ax, 14h
@@12:	cmp	ax, 0
	je	@@13
	mov	word ptr [bp+FR_AX], ax
	or	word ptr [bp+FR_FLAGS], 1
	jmp	@@14
@@13:	and	word ptr [bp+FR_FLAGS], -2
@@14:	pop	di
	pop	si
	pop	es
	pop	ds
	ret

; SET_SEGMENT_SIZE: the segment at SI given the size AX:BX: its SEG_INFO entry (ES:SI,
; TASK_GDT_ALIAS) gets SG_SIZE rounded up to a paragraph, and its descriptor (DS:SI) the limit for
; the size itself (SET_DESCRIPTOR_LIMIT_BODY: capped at 64K).
SET_SEGMENT_SIZE:	push	bp
	mov	bp, sp
	push	es
	call	TASK_GDT_ALIAS
	push	ax
	push	bx
	add	bx, 0Fh
	adc	ax, 0
	and	bx, -10h
	mov	word ptr es:[si+SG_SIZE_HI], ax
	mov	word ptr es:[si+SG_SIZE_LO], bx
	pop	bx
	pop	ax
	call	SET_DESCRIPTOR_LIMIT_BODY
	pop	es
	mov	sp, bp
	pop	bp
	ret

; SET_DESCRIPTOR_LIMIT, SET_DESCRIPTOR_LIMIT_BODY: the descriptor at DS:SI given the limit for the
; size AX:BX (0 taken as 1, a size of 10000h or more capped at 10000h); AX:BX is given back capped.
SET_DESCRIPTOR_LIMIT:	push	bp
	mov	bp, sp
	call	SET_DESCRIPTOR_LIMIT_BODY
	mov	sp, bp
	pop	bp
	ret
; SET_DESCRIPTOR_LIMIT_BODY: SET_DESCRIPTOR_LIMIT's work, without its BP frame (SET_SEGMENT_SIZE
; calls it). The code after its ret ((*1), no label) is not reached.
SET_DESCRIPTOR_LIMIT_BODY:	push	bp
	mov	bp, sp
	push	cx
	cmp	bx, 0
	jne	@@1
	cmp	ax, 0
	jne	@@1
	mov	bx, 1
@@1:	cmp	ax, 0
	je	@@2
	mov	ax, 1
	xor	bx, bx
@@2:	push	cx
	push	ax
	push	bx
	sub	bx, 1
	sbb	ax, 0
	mov	word ptr [si+D_LIMIT], bx
	mov	cl, byte ptr [si+D_LIMIT_HI]
	and	cl, 0F0h
	and	al, 0Fh
	or	cl, al
	mov	byte ptr [si+D_LIMIT_HI], cl
	pop	bx
	pop	ax
	pop	cx
	pop	cx
	mov	sp, bp
	pop	bp
	ret
	push	es	; (*1)
	push	cx
	xor	ax, ax
	mov	bx, cx
	call	ALLOC_LINEAR_SEGMENT
	cmp	ax, 0
	jne	@@3
	mov	ds, bx
	jmp	@@4
@@3:	mov	ax, 8
@@4:	pop	cx
	pop	es
	ret

; CHECK_LDT_SELECTOR: AX 0 when DI is an LDT selector in use, else 17h (a GDT selector) or 9 (null,
; past TASK_LDT_TOP, or not in use); carry is not a result (it is set on the past-TASK_LDT_TOP
; path). DS:SI is left at its descriptor (DESCRIPTOR_ADDRESS) and ES:SI at its SEG_INFO entry.
CHECK_LDT_SELECTOR:	or	di, di
	je	@@2
	mov	ax, di
	shr	ax, 2
	and	ax, 1
	cmp	ax, 0
	jne	@@1
	mov	ax, 17h
	ret
@@1:	push	cx
	mov	cx, di
	call	DESCRIPTOR_ADDRESS
	pop	cx
	call	TASK_GDT_ALIAS
	push	ds
	call	TASK_DATA
	cmp	word ptr ds:[TASK_LDT_TOP], si
	pop	ds
	jb	@@2
	mov	ax, word ptr es:[si+SG_FLAGS]
	rol	ax, 1
	and	ax, 1
	je	@@2
	xor	ax, ax
	ret
@@2:	mov	ax, 9
	ret

; IS_RESERVED_SELECTOR: AX 0 when DI is one of the task's 4 reserved selectors (TASK_RESERVED_SELS,
; the words at 188h that INT21_E8 function 6 fills), else FFFFh.
IS_RESERVED_SELECTOR:	push	ds
	push	es
	push	si
	push	di
	push	bx
	call	TASK_DATA
	mov	si, 188h
	xor	bx, bx
@@1:	cmp	bx, 8
	jge	@@3
	cmp	word ptr [bx+si], di
	jne	@@2
	xor	ax, ax
	jmp	@@4
@@2:	add	bx, 2
	jmp	@@1
@@3:	mov	ax, 0FFFFh
@@4:	pop	bx
	pop	di
	pop	si
	pop	es
	pop	ds
	ret

; RETURN_ZERO_AX: AX = 0.
RETURN_ZERO_AX:	xor	ax, ax
	ret
	db	0, 0

; RETURN_ERROR_8: error 8 in the caller's frame, its carry set (INT21_4B_EXEC refuses the
; load-overlay form, AL 3, with it).
RETURN_ERROR_8:	mov	word ptr [bp+FR_AX], 8
	or	word ptr [bp+FR_FLAGS], 1
	ret
	db	6 dup (0)

SR_NEW_TASK	equ	-1	; byte: AL on entry, nonzero to create the client task (CREATE_TASK)
; LOAD_PROGRAM: the program named in COMM_PROGRAM_NAME loaded (not started:
; KSERVE_RUN_TASK functions 4 and 5 run it): the exit reason, load error, COMM_MAP_LOCK and client
; TSS cleared, the client task made (CREATE_TASK) when AL is nonzero, FIX_SELECTOR_FAULT_ON cleared,
; the INT 20h gate set, the file opened (OPEN_PROGRAM_FILE) and its kind found (IDENTIFY_PROGRAM),
; INSTALL_INT68_GATES, the loader for kinds 5 to 8 run (others: error 16h), and on any failure the
; client task destroyed; AX = COMM_EXIT_REASON (0 when loaded). Callers: KSERVE_RUN_TASK function 3
; and INT21_4B_RUN_CHILD, both with AL 1.
LOAD_PROGRAM:	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	bp
	mov	bp, sp
	sub	sp, 1
	mov	byte ptr [bp+SR_NEW_TASK], al
	mov	word ptr es:[COMM_EXIT_REASON], 0
	mov	byte ptr es:[COMM_LOAD_ERROR], 0
	mov	word ptr es:[COMM_MAP_LOCK], 0
	mov	word ptr es:[COMM_CLIENT_TSS], 0
	cmp	byte ptr [bp+SR_NEW_TASK], 0
	je	@@2
	call	CREATE_TASK
	jae	@@1
	jmp	@@11
@@1:	mov	word ptr es:[COMM_CLIENT_TSS], ax
@@2:	push	es
	mov	es, word ptr cs:SEL_KERNEL_CODE_ALIAS
	xor	ax, ax
	mov	word ptr es:[FIX_SELECTOR_FAULT_ON], ax
	pop	es
	mov	ax, 60h
	mov	ds, ax
	mov	word ptr ds:[IDT_INT20_SELECTOR], 0A3h
	mov	ax, es
	mov	ds, ax
	call	OPEN_PROGRAM_FILE
	cmp	ax, 0
	je	@@3
	mov	byte ptr es:[COMM_LOAD_ERROR], al
	mov	word ptr es:[COMM_EXIT_REASON], 15h
	jmp	@@12
@@3:	call	IDENTIFY_PROGRAM
	jae	@@4
	jmp	@@11
@@4:	mov	ax, word ptr es:[COMM_PROGRAM_TYPE]
	cmp	byte ptr [bp+SR_NEW_TASK], 0
	je	@@5
	call	CLEAR_VECTOR_THUNKS
@@5:	mov	si, offset KD_INT68_GATES	; (*1)
	call	INSTALL_INT68_GATES
	cmp	ax, 5
	jne	@@6
	call	LOAD_PX_TASK
	jmp	@@10
@@6:	cmp	ax, 6
	jne	@@7
	call	LOAD_YO_TASK
	jmp	@@10
@@7:	cmp	ax, 7
	jne	@@8
	call	LOAD_MEMORY_TASK
	jmp	@@10
@@8:	cmp	ax, 8
	jne	@@9
	call	LOAD_XX_TASK
	jmp	@@10
@@9:	mov	ax, 16h
	jmp	@@11
@@10:	jmp	@@12
@@11:	mov	es, word ptr cs:SEL_COMM_AREA
	mov	byte ptr es:[COMM_LOAD_ERROR], al
@@12:	mov	es, word ptr cs:SEL_COMM_AREA
	cmp	word ptr es:[COMM_EXIT_REASON], 0
	jne	@@13
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0
	je	@@15
	mov	word ptr es:[COMM_EXIT_REASON], 16h
@@13:	mov	ax, word ptr es:[COMM_KERNEL_TSS]
	call	SELECT_TASK
	call	LOAD_TASK_LDT
	mov	ax, word ptr es:[COMM_CLIENT_TSS]
	cmp	ax, 0
	je	@@14
	call	DESTROY_TASK
@@14:	jmp	@@16
@@15:	cmp	byte ptr [bp+SR_NEW_TASK], 0
	je	@@16
	call	ALLOC_SELECTOR_POOL
@@16:	xor	ax, ax
	xor	bx, bx
	mov	word ptr es:[COMM_PROGRAM_POS], bx
	mov	word ptr es:[COMM_PROGRAM_POS+2], ax
	mov	ax, word ptr es:[COMM_EXIT_REASON]
	mov	sp, bp
	pop	bp
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	ret

; IDENTIFY_PROGRAM: the kind of the open program file (COMM_PROGRAM_HANDLE, named in
; COMM_PROGRAM_NAME) put in
; COMM_PROGRAM_TYPE: 6 for a .YO name, 7 for a .EXE name when COMM_PROGRAM_POS is set, 8 for .EXX;
; else from the header at COMM_PROGRAM_POS (READ_PROGRAM_HEADER), first following an MZ file's
; bind record ('AI', read 200h bytes before its header's end) to the bound program: 5 for 'PX', 6
; for 'YO', 8 for 'XX', else 1 (COMM_PROGRAM_POS cleared). The test for kind 4 (*1) can never
; succeed. Carry and AX a DOS error, or 1Fh for a bind record without a program. Nothing is loaded.
IDENTIFY_PROGRAM:	push	bx
	push	cx
	push	dx
	push	ds
	push	si
	mov	word ptr es:[COMM_PROGRAM_TYPE], 0FFh
	call	FILE_EXTENSION
	push	es
	push	si
	push	di
	push	cx
	push	cs
	pop	es
	jmp	@@1
EXT_YO	equ	$
	db	'.YO'
@@1:	mov	di, offset EXT_YO
	mov	cx, 3
	cld
	repe cmpsb
	pop	cx
	pop	di
	pop	si
	pop	es
	jne	@@2
	mov	word ptr es:[COMM_PROGRAM_TYPE], 6
	jmp	@@20
@@2:	push	es
	push	si
	push	di
	push	cx
	push	cs
	pop	es
	jmp	@@3
EXT_EXE	equ	$
	db	'.EXE'
@@3:	mov	di, offset EXT_EXE
	mov	cx, 4
	cld
	repe cmpsb
	pop	cx
	pop	di
	pop	si
	pop	es
	jne	@@4
	mov	ax, word ptr es:[COMM_PROGRAM_POS]
	or	ax, word ptr es:[COMM_PROGRAM_POS+2]
	cmp	ax, 0
	je	@@4
	mov	word ptr es:[COMM_PROGRAM_TYPE], 7
	jmp	@@20
@@4:	push	es
	push	si
	push	di
	push	cx
	push	cs
	pop	es
	jmp	@@5
EXT_EXX	equ	$
	db	'.EXX'
@@5:	mov	di, offset EXT_EXX
	mov	cx, 4
	cld
	repe cmpsb
	pop	cx
	pop	di
	pop	si
	pop	es
	jne	@@6
	mov	word ptr es:[COMM_PROGRAM_TYPE], 8
	jmp	@@20
@@6:	call	READ_PROGRAM_HEADER
	cmp	ax, 0
	je	@@7
	jmp	@@19
@@7:	call	@@22
	cmp	ax, 0FFFFh
	jne	@@8
	jmp	@@11
	jmp	@@9	; 	(a forward jmp: TASM writes it short, then a nop)
@@8:	cmp	ax, 0
	je	@@9
	jmp	@@19
@@9:	mov	bx, word ptr es:[COMM_BIND_PROGRAM_POS]
	mov	ax, word ptr es:[COMM_BIND_PROGRAM_POS+2]
	cmp	ax, 0FFFFh
	jne	@@10
	cmp	bx, -1
	jne	@@10
	mov	ax, 1Fh
	jmp	@@19
@@10:	mov	word ptr es:[COMM_PROGRAM_POS], bx
	mov	word ptr es:[COMM_PROGRAM_POS+2], ax
	call	READ_PROGRAM_HEADER
	cmp	ax, 0
	je	@@11
	jmp	@@19
@@11:	mov	bx, word ptr es:[COMM_PROGRAM_POS]
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]
	mov	cx, ax
	or	cx, bx
	mov	ax, word ptr es:[COMM_EXE_HEADER]
	cmp	word ptr es:[COMM_PROGRAM_TYPE], 4	; (*1)
	jne	@@12
	cmp	ax, 'ZM'
	jne	@@12
	jmp	@@20
@@12:	cmp	ax, 5850h
	jne	@@13
	mov	ax, 5
	jmp	@@18
@@13:	cmp	ax, 5058h
	jne	@@14
	mov	ax, 5
	jmp	@@18
@@14:	cmp	ax, 5858h
	jne	@@15
	mov	ax, 8
	jmp	@@18
@@15:	cmp	ax, 594Fh
	jne	@@16
	mov	ax, 6
	jmp	@@18
@@16:	cmp	ax, 4F59h
	jne	@@17
	mov	ax, 6
	jmp	@@18
@@17:	xor	ax, ax
	mov	word ptr es:[COMM_PROGRAM_POS], ax
	mov	word ptr es:[COMM_PROGRAM_POS+2], ax
	mov	ax, 1
@@18:	mov	word ptr es:[COMM_PROGRAM_TYPE], ax
	jmp	@@20
@@19:	stc
	jmp	short @@21
@@20:	clc
@@21:	pop	si
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	ret
@@22:	mov	ax, word ptr es:[COMM_EXE_HEADER]
	cmp	ax, 'ZM'
	je	@@23
	mov	ax, 0FFFFh
	ret
@@23:	mov	bx, word ptr es:[COMM_EXE_HEADER+8]
	cmp	bx, 20h
	jg	@@24
	mov	ax, 0FFFFh
	ret
@@24:	sub	bx, 20h
	mov	al, 4
	call	SHL_32
	mov	cx, ax
	mov	dx, bx
	xor	al, al
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	ah, 42h
	call	DOS_INT21
	jae	@@25
	ret
@@25:	xor	cx, cx
	mov	cx, 10h
	xor	dx, dx
	mov	dx, 105h
	push	ds
	push	es
	pop	ds
	mov	ah, 3Fh
	call	DOS_INT21
	pop	ds
	jae	@@26
	ret
@@26:	cmp	word ptr es:[COMM_BIND_RECORD], 'IA'
	je	@@27
	mov	ax, 0FFFFh
	ret
@@27:	xor	ax, ax
	ret

; LOAD_PX_TASK, LOAD_YO_TASK, LOAD_MEMORY_TASK, LOAD_XX_TASK: LOAD_PROGRAM's loaders for kinds 5
; ('PX'), 6 (YO), 7 (an image in memory) and 8 ('XX'): the image loaded (LOAD_PX_IMAGE and the
; others), then the new program's PSP built (BUILD_TASK_PSP) and its real mode PSP and environment
; set (SET_TASK_REAL_PSP) unless the load failed (exit reason 16h).
LOAD_PX_TASK:	call	LOAD_PX_IMAGE
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0
	jne	@@1
	call	BUILD_TASK_PSP
	call	SET_TASK_REAL_PSP
	jmp	@@2
@@1:	mov	word ptr es:[COMM_EXIT_REASON], 16h
@@2:	ret
; LOAD_YO_TASK: LOAD_YO_IMAGE, then the PSP built and the real mode PSP set, or the exit reason 16h
; on a load error.
LOAD_YO_TASK:	call	LOAD_YO_IMAGE
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0
	jne	@@1
	call	BUILD_TASK_PSP
	call	SET_TASK_REAL_PSP
	jmp	@@2
@@1:	mov	word ptr es:[COMM_EXIT_REASON], 16h
@@2:	ret
; LOAD_MEMORY_TASK: the same for LOAD_MEMORY_IMAGE.
LOAD_MEMORY_TASK:	call	LOAD_MEMORY_IMAGE
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0
	jne	@@1
	call	BUILD_TASK_PSP
	call	SET_TASK_REAL_PSP
	jmp	@@2
@@1:	mov	word ptr es:[COMM_EXIT_REASON], 16h
@@2:	ret
; LOAD_XX_TASK: the same for LOAD_XX_IMAGE.
LOAD_XX_TASK:	call	LOAD_XX_IMAGE
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0
	jne	@@1
	call	BUILD_TASK_PSP
	call	SET_TASK_REAL_PSP
	jmp	@@2
@@1:	mov	word ptr es:[COMM_EXIT_REASON], 16h
@@2:	ret

; SET_TASK_REAL_PSP: no cursor: TASK_REAL_PSP (168h) set to a real mode PSP from the base
; (CREATE_REAL_PSP, made current) when KD_REAL_PSP_MODE is set, else 0; then COMM_EXEC_ENV_SEL put in
; the task's PSP (over the environment selector BUILD_TASK_PSP wrote).
SET_TASK_REAL_PSP:	push	ax
	push	bx
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	xor	ax, ax
	mov	bl, byte ptr ds:[KD_REAL_PSP_MODE]
	call	TASK_DATA
	cmp	bl, 0
	je	@@1
	mov	ah, 1
	call	CREATE_REAL_PSP
@@1:	mov	word ptr ds:[TASK_REAL_PSP], ax
	call	TASK_PSP
	mov	ds, ax
	mov	ax, word ptr es:[COMM_EXEC_ENV_SEL]
	mov	word ptr ds:[PSP_ENV_SELECTOR], ax
	pop	bx
	pop	ax
	ret
PSP_CALL5_ENTRY	equ	$	; a task's CALL 5 (PSP_TEMPLATE's far call at PSP:5) comes here through 20h
	int	21h
	retf
; BUILD_TASK_PSP: no screen: the task's PSP built: PSP_TEMPLATE copied, the memory top
; (COMM_REAL_MEM_TOP for TASK_SPECIAL, else COMM_EXT_MEM_TOP), the DTA set to PSP:80h
; (SET_TASK_DTA), the environment selector, the command tail from the communication area
; (at most 7Eh bytes, CR-ended), and the two FCBs parsed (DOS 29h) with the results in the task's
; T_AX.
BUILD_TASK_PSP:	push	es
	push	ds
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	call	TASK_PSP
	mov	ds, ax
	push	es
	push	ds
	mov	es, ax
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	cx, 100h
	mov	si, offset PSP_TEMPLATE
	xor	di, di
	cld
	rep movsb
	pop	ds
	pop	es
	push	ds
	call	TASK_DATA
	cmp	byte ptr ds:[TASK_SPECIAL], 0
	je	@@1
	mov	ax, word ptr es:[COMM_REAL_MEM_TOP]
	jmp	@@2
@@1:	mov	ax, word ptr es:[COMM_EXT_MEM_TOP]
@@2:	pop	ds
	mov	word ptr ds:[PSP_MEM_TOP], ax
	xor	si, si
	mov	si, 80h
	call	SET_TASK_DTA
	call	TASK_ENVIRONMENT
	push	ds
	call	TASK_DATA
	pop	ds
	mov	word ptr ds:[PSP_ENV_SELECTOR], ax
	push	ds
	push	es
	pop	ds
	pop	es
	mov	si, COMM_COMMAND_TAIL
	mov	cx, word ptr [si]
	cmp	cx, 7Eh
	jbe	@@3
	mov	cx, 7Eh
@@3:	mov	di, 81h
	add	si, 2
	mov	byte ptr es:[PSP_COMMAND_TAIL], cl
	cld
	rep movsb
	mov	al, 0Dh
	stosb
	xor	si, si
	xor	di, di
	mov	ax, es
	mov	ds, ax
	mov	al, 1
	mov	si, 81h
	mov	di, 5Ch
	mov	ah, 29h
	call	DOS_INT21
	push	ax
	mov	al, 1
	mov	di, 6Ch
	mov	ah, 29h
	call	DOS_INT21
	pop	dx
	mov	dh, al
	mov	es, word ptr cs:SEL_COMM_AREA
	call	TASK_DATA
	mov	word ptr ds:[T_AX], dx
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	ds
	pop	es
	ret

; ALLOC_SELECTOR_POOL: the task's pool of 20h LDT selectors made, once (TASK_SEGPOOL_FIRST, _NEXT,
; _LAST; descriptors base 0, limit FFFFh, access 12h: not present), from which ALLOC_TASK_SELECTOR
; hands out selectors for real mode segments in a ring.
ALLOC_SELECTOR_POOL:	push	ax
	push	bx
	push	cx
	push	ds
	push	si
	call	TASK_DATA
	cmp	word ptr ds:[TASK_SEGPOOL_FIRST], 0
	je	@@1
	jmp	@@4
@@1:	mov	ax, 20h
	call	ALLOC_SELECTORS
	cmp	ax, 0
	je	@@2
	jmp	@@4
@@2:	shl	bx, 3
	or	bx, 4
	mov	word ptr ds:[TASK_SEGPOOL_FIRST], bx
	mov	word ptr ds:[TASK_SEGPOOL_NEXT], bx
	mov	ax, 20h
	dec	ax
	shl	ax, 3
	add	ax, bx
	mov	word ptr ds:[TASK_SEGPOOL_LAST], ax
	mov	cx, bx
	call	DESCRIPTOR_ADDRESS
	mov	cx, 20h
	xor	ax, ax
	xor	bx, bx
@@3:	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	mov	byte ptr [si+D_ACCESS], 12h
	mov	word ptr [si+D_LIMIT], 0FFFFh
	mov	byte ptr [si+D_LIMIT_HI], 0
	add	si, 8
	loop	@@3
@@4:	pop	si
	pop	ds
	pop	cx
	pop	bx
	pop	ax
	ret
	db	5 dup (0)
	push	bp
	mov	bp, sp
	cmp	cx, 1000h
	jbe	@@6
	TRACE	TM_COPY_FROM_BASE
	call	TRACE_ENABLED
	jb	@@5
	TRACE	TM_CANNOT_CONTINUE
	jmp	ABORT_TO_KERNEL
@@5:	int	3
@@6:	push	ax
	push	dx
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	call	ATTACH_BUFFER
	pop	dx
	pop	ax
	mov	byte ptr es:[di+PK_FLAGS], PF_REQUEST+PF_KEEP
	mov	word ptr es:[di+PK_REQUEST], RQ_READ_MEMORY
	mov	word ptr es:[di+PK_AX], ax
	mov	word ptr es:[di+PK_BX], bx
	mov	word ptr es:[di+PK_CX], cx
	call	SEND_AND_WAIT
	mov	sp, bp
	pop	bp
	ret

RBS_WINDOW	equ	-4	; the short path: the memory window's base on entry (dword), put back
RBL_COUNT	equ	-4	; the long path (@@3): the bytes still to read (dword, CX:DX on entry)
RBL_LINEAR	equ	-8	; the long path: the linear address of the next piece (dword, AX:BX on entry)
RBL_PACKET	equ	-0Ah	; the long path: the packet's offset
RBL_BUFFER	equ	-0Ch	; the long path: the offset of the packet's buffer
; READ_LINEAR_BLOCK, WRITE_LINEAR_BLOCK: CX:DX bytes copied from the linear address AX:BX to DS:SI
; (or from DS:SI to it): under 1000h bytes directly through the memory window (descriptor 30h, its
; base put back after), larger ones through the driver in pieces of 1000h in a packet's buffer
; (requests 10h, 11h). Used by the INT 21h large reads and writes.
READ_LINEAR_BLOCK:	cmp	cx, 0
	jne	@@1
	cmp	dx, 1000h
	jae	@@1
	jmp	@@2
@@1:	jmp	@@3
@@2:	push	ax
	push	bx
	push	dx
	push	es
	push	ds
	push	cx
	push	si
	push	di
	push	bp
	mov	bp, sp
	sub	sp, 4
	push	ds
	pop	es
	mov	di, si
	push	ax
	push	bx
	mov	ds, word ptr cs:SEL_GDT_ALIAS
	mov	bx, word ptr ds:[GDT_WINDOW_BASE_LO]
	mov	al, byte ptr ds:[GDT_WINDOW_BASE_MID]
	mov	ah, byte ptr ds:[GDT_WINDOW_BASE_HI]
	mov	word ptr [bp+RBS_WINDOW], bx
	mov	word ptr [bp+RBS_WINDOW+2], ax
	pop	bx
	pop	ax
	mov	word ptr ds:[GDT_WINDOW_BASE_LO], bx
	mov	byte ptr ds:[GDT_WINDOW_BASE_MID], al
	mov	byte ptr ds:[GDT_WINDOW_BASE_HI], ah
	mov	ds, word ptr cs:SEL_WINDOW
	xor	si, si
	xor	cx, cx
	mov	cx, dx
	call	COPY_BYTES
	mov	ds, word ptr cs:SEL_GDT_ALIAS
	mov	bx, word ptr [bp+RBS_WINDOW]
	mov	ax, word ptr [bp+RBS_WINDOW+2]
	mov	word ptr ds:[GDT_WINDOW_BASE_LO], bx
	mov	byte ptr ds:[GDT_WINDOW_BASE_MID], al
	mov	byte ptr ds:[GDT_WINDOW_BASE_HI], ah
	mov	sp, bp
	pop	bp
	pop	di
	pop	si
	pop	cx
	pop	ds
	pop	es
	pop	dx
	pop	bx
	pop	ax
	ret
@@3:	push	bp
	mov	bp, sp
	sub	sp, 0Ch
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	mov	word ptr [bp+RBL_LINEAR+2], ax
	mov	word ptr [bp+RBL_LINEAR], bx
	mov	word ptr [bp+RBL_COUNT+2], cx
	mov	word ptr [bp+RBL_COUNT], dx
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr [bp+RBL_PACKET], di
	push	si
	mov	cx, 1000h
	call	ATTACH_BUFFER
	mov	word ptr [bp+RBL_BUFFER], si
	pop	si
@@4:	mov	ax, word ptr [bp+RBL_COUNT+2]
	mov	bx, word ptr [bp+RBL_COUNT]
	or	ax, ax
	jne	@@5
	or	bx, bx
	jne	@@5
	jmp	@@8
@@5:	push	ax
	push	bx
	mov	byte ptr es:[di+PK_FLAGS], PF_REQUEST+PF_KEEP
	mov	word ptr es:[di+PK_REQUEST], RQ_READ_MEMORY
	mov	ax, word ptr [bp+RBL_LINEAR+2]
	mov	word ptr es:[di+PK_AX], ax
	mov	ax, word ptr [bp+RBL_LINEAR]
	mov	word ptr es:[di+PK_BX], ax
	xor	ax, ax
	mov	bx, 1000h
	pop	dx
	pop	cx
	cmp	cx, ax
	jne	@@6
	cmp	dx, bx
	jae	@@7
	mov	bx, dx
	jmp	short @@7
@@6:	ja	@@7
	mov	ax, cx
	mov	bx, dx
@@7:	sub	word ptr [bp+RBL_COUNT], bx
	sbb	word ptr [bp+RBL_COUNT+2], 0
	add	word ptr [bp+RBL_LINEAR], bx
	adc	word ptr [bp+RBL_LINEAR+2], 0
	mov	word ptr es:[di+PK_CX], bx
	call	SEND_AND_WAIT
	mov	cx, bx
	push	ds
	push	es
	pop	ds
	pop	es
	mov	di, si
	xor	si, si
	mov	si, word ptr [bp+RBL_BUFFER]
	call	COPY_BYTES
	mov	si, di
	mov	di, word ptr [bp+RBL_PACKET]
	push	ds
	push	es
	pop	ds
	pop	es
	jmp	@@4
@@8:	call	RELEASE_PACKET
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	mov	sp, bp
	pop	bp
	ret
WBS_WINDOW	equ	-4	; the short path: the memory window's base on entry (dword), put back
WBL_COUNT	equ	-4	; the long path (@@3): the bytes still to write (dword, CX:DX on entry)
WBL_LINEAR	equ	-8	; the long path: the linear address of the next piece (dword, AX:BX on entry)
WBL_PACKET	equ	-0Ah	; the long path: the packet's offset
WBL_BUFFER	equ	-0Ch	; the long path: the offset of the packet's buffer
; WRITE_LINEAR_BLOCK: the writing half of the pair (request RQ_WRITE_MEMORY, a packet per piece).
WRITE_LINEAR_BLOCK:	cmp	cx, 0
	jne	@@1
	cmp	dx, 1000h
	jae	@@1
	jmp	@@2
@@1:	jmp	@@3
@@2:	push	ax
	push	bx
	push	dx
	push	es
	push	cx
	push	si
	push	di
	push	bp
	mov	bp, sp
	sub	sp, 4
	push	ax
	push	bx
	mov	es, word ptr cs:SEL_GDT_ALIAS
	mov	bx, word ptr es:[GDT_WINDOW_BASE_LO]
	mov	al, byte ptr es:[GDT_WINDOW_BASE_MID]
	mov	ah, byte ptr es:[GDT_WINDOW_BASE_HI]
	mov	word ptr [bp+WBS_WINDOW], bx
	mov	word ptr [bp+WBS_WINDOW+2], ax
	pop	bx
	pop	ax
	mov	word ptr es:[GDT_WINDOW_BASE_LO], bx
	mov	byte ptr es:[GDT_WINDOW_BASE_MID], al
	mov	byte ptr es:[GDT_WINDOW_BASE_HI], ah
	mov	es, word ptr cs:SEL_WINDOW
	xor	di, di
	mov	cx, dx
	call	COPY_BYTES
	mov	es, word ptr cs:SEL_GDT_ALIAS
	mov	bx, word ptr [bp+WBS_WINDOW]
	mov	ax, word ptr [bp+WBS_WINDOW+2]
	mov	word ptr es:[GDT_WINDOW_BASE_LO], bx
	mov	byte ptr es:[GDT_WINDOW_BASE_MID], al
	mov	byte ptr es:[GDT_WINDOW_BASE_HI], ah
	mov	sp, bp
	pop	bp
	pop	di
	pop	si
	pop	cx
	pop	es
	pop	dx
	pop	bx
	pop	ax
	ret
@@3:	push	bp
	mov	bp, sp
	sub	sp, 0Ch
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	mov	word ptr [bp+WBL_LINEAR+2], ax
	mov	word ptr [bp+WBL_LINEAR], bx
	mov	word ptr [bp+WBL_COUNT+2], cx
	mov	word ptr [bp+WBL_COUNT], dx
@@4:	mov	ax, word ptr [bp+WBL_COUNT+2]
	mov	bx, word ptr [bp+WBL_COUNT]
	or	ax, ax
	jne	@@5
	or	bx, bx
	jne	@@5
	jmp	@@8
@@5:	push	ax
	push	bx
	mov	al, PF_REQUEST
	call	GET_PACKET
	mov	word ptr [bp+WBL_PACKET], di
	xor	ax, ax
	mov	bx, 1000h
	pop	dx
	pop	cx
	cmp	cx, ax
	jne	@@6
	cmp	dx, bx
	jae	@@7
	mov	bx, dx
	jmp	short @@7
@@6:	ja	@@7
	mov	ax, cx
	mov	bx, dx
@@7:	mov	cx, bx
	push	si
	call	ATTACH_BUFFER
	mov	word ptr [bp+WBL_BUFFER], si
	pop	si
	mov	word ptr es:[di+PK_REQUEST], RQ_WRITE_MEMORY
	mov	ax, word ptr [bp+WBL_LINEAR+2]
	mov	word ptr es:[di+PK_AX], ax
	mov	ax, word ptr [bp+WBL_LINEAR]
	mov	word ptr es:[di+PK_BX], ax
	mov	word ptr es:[di+PK_CX], cx
	sub	word ptr [bp+WBL_COUNT], cx
	sbb	word ptr [bp+WBL_COUNT+2], 0
	add	word ptr [bp+WBL_LINEAR], cx
	adc	word ptr [bp+WBL_LINEAR+2], 0
	xor	di, di
	mov	di, word ptr [bp+WBL_BUFFER]
	call	COPY_BYTES
	mov	di, word ptr [bp+WBL_PACKET]
	call	SEND_AND_WAIT
	jmp	@@4
@@8:	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	mov	sp, bp
	pop	bp
	ret
; BASE_LINEAR_COPY: Sends request RQ_COPY_MEMORY asking the base to move SI bytes between the linear
; addresses AX:BX and CX:DX, with the mode word from DI, and waits for it. Used when a selector
; of a copy is not directly reachable.
BASE_LINEAR_COPY	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	bp
	mov	bp, sp
	push	di
	push	ax
	mov	al, PF_REQUEST
	push	di
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_COPY_MEMORY
	pop	word ptr es:[di+PK_FUNCTION]
	pop	ax
	mov	word ptr es:[di+PK_AX], ax
	mov	word ptr es:[di+PK_BX], bx
	mov	word ptr es:[di+PK_CX], cx
	mov	word ptr es:[di+PK_DX], dx
	mov	word ptr es:[di+PK_SI], si
	call	SEND_AND_WAIT
	pop	di
	mov	sp, bp
	pop	bp
	ret
; MOVE_BLOCK_SI_DI: INT 21h function ECh (from INT21_EXT_TABLE): MOVE_MEMORY_BY_KIND with the
; caller's SI as the source offset and DI as the destination's (put in the frame's DX and BX
; words, which are saved and put back).
MOVE_BLOCK_SI_DI:	push	word ptr [bp+FR_BX]
	push	word ptr [bp+FR_BX+2]
	push	word ptr [bp+FR_DX]
	push	word ptr [bp+FR_DX+2]
	mov	ax, word ptr [bp+FR_SI]
	mov	word ptr [bp+FR_DX], ax
	mov	ax, word ptr [bp+FR_DI]
	mov	word ptr [bp+FR_BX], ax
	call	MOVE_MEMORY_BY_KIND
	pop	word ptr [bp+FR_DX+2]
	pop	word ptr [bp+FR_DX]
	pop	word ptr [bp+FR_BX+2]
	pop	word ptr [bp+FR_BX]
	ret
; MOVE_MEMORY_BY_KIND: INT 21h function 90h: CX bytes copied from DS:DX to FR_ES:BX, by which of
; the two selectors are SELECTOR_IS_SPECIAL: neither MOVE_PM_TO_PM_OVERLAP, only the destination
; COPY_CHECK_DS_LIMIT (the source's limit checked), only the source COPY_CHECKED_DEST (the
; destination's checked), both MOVE_BLOCK_VIA_BASE.
MOVE_MEMORY_BY_KIND:	push	di
	xor	di, di
	mov	ax, ds
	call	SELECTOR_IS_SPECIAL
	jae	@@1
	or	di, 2
@@1:	mov	ax, word ptr [bp+FR_ES]
	call	SELECTOR_IS_SPECIAL
	jae	@@2
	or	di, 1
@@2:	cmp	di, 0
	jne	@@3
	call	MOVE_PM_TO_PM_OVERLAP
	jmp	@@6
@@3:	cmp	di, 1
	jne	@@4
	call	COPY_CHECK_DS_LIMIT
	jmp	@@6
@@4:	cmp	di, 2
	jne	@@5
	call	COPY_CHECKED_DEST
	jmp	@@6
@@5:	cmp	di, 3
	jne	@@6
	call	MOVE_BLOCK_VIA_BASE
@@6:	pop	di
	ret
; MOVE_PM_TO_PM_OVERLAP: Copies [bp+14h] bytes from DS:[bp+10h] to ES:[bp+18h] (ES from the
; frame at [bp+20h]) when both selectors are protected mode memory. Compares the linear
; addresses and copies backward when the target lies above the source, so overlapping blocks
; move safely. Clears the caller's carry.
MOVE_PM_TO_PM_OVERLAP:	push	es
	push	ds
	mov	cx, word ptr [bp+FR_ES]
	mov	es, cx
	push	cx
	mov	cx, cx
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	add	bx, word ptr [bp+FR_BX]
	adc	ax, word ptr [bp+FR_BX+2]
	pop	ds
	push	ax
	push	bx
	push	ds
	push	cx
	mov	cx, ds
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	add	bx, word ptr [bp+FR_DX]
	adc	ax, word ptr [bp+FR_DX+2]
	pop	ds
	pop	dx
	pop	cx
	cmp	ax, cx
	jne	@@1
	cmp	bx, dx
@@1:	pushf
	xor	cx, cx
	mov	cx, word ptr [bp+FR_CX]
	mov	si, word ptr [bp+FR_DX]
	mov	di, word ptr [bp+FR_BX]
	popf
	jae	@@3
	add	si, cx
	add	di, cx
	dec	si
	dec	di
	push	cx
	and	cx, 1
	std
@@2:	rep	movsb
	pop	cx
	dec	si
	dec	di
	shr	cx, 1
	rep	movsw
	nop
	cld
	jmp	@@4
@@3:	call	COPY_BYTES
@@4:	and	word ptr [bp+FR_FLAGS], -2
	pop	es
	ret
; MOVE_BLOCK_VIA_BASE: Block copy for the case where neither the caller's DS nor its ES can be
; reached directly. It works out the linear addresses of DS:DX (source) and ES:BX (destination),
; then calls BASE_LINEAR_COPY to have the base copy CX bytes with request RQ_COPY_MEMORY. It clears
; the caller's CF.
MOVE_BLOCK_VIA_BASE:	push	ds
	push	es
	mov	es, word ptr cs:SEL_COMM_AREA
	push	cx
	mov	cx, ds
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	add	bx, word ptr [bp+FR_DX]
	adc	ax, 0
	push	ax
	push	bx
	push	cx
	mov	cx, word ptr [bp+FR_ES]
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	add	bx, word ptr [bp+FR_BX]
	adc	ax, 0
	mov	cx, ax
	mov	dx, bx
	pop	bx
	pop	ax
	mov	si, word ptr [bp+FR_CX]
	mov	di, 0
	call	BASE_LINEAR_COPY
	and	word ptr [bp+FR_FLAGS], -2
	pop	es
	pop	ds
	ret
; COPY_CHECKED_DEST: One case of a block copy request: checks with LSL that the destination
; ES:BX of the frame can hold CX bytes, then copies CX bytes from DS:DX to it. Sets carry in the
; frame's flags if the destination is too small.
COPY_CHECKED_DEST:	push	ds
	push	es
	mov	es, word ptr cs:SEL_COMM_AREA
	xor	ax, ax
	mov	ax, word ptr [bp+FR_ES]
	lsl	cx, ax
	mov	bx, cx
	shr	cx, 10h
	mov	ax, cx
	add	bx, 1
	adc	ax, 0
	sub	bx, word ptr [bp+FR_BX]
	sbb	ax, 0
	sub	bx, word ptr [bp+FR_CX]
	sbb	ax, 0
	jge	@@1
	or	word ptr [bp+FR_FLAGS], 1
	pop	es
	pop	ds
	ret
@@1:	mov	cx, word ptr [bp+FR_CX]
	mov	es, word ptr [bp+FR_ES]
	mov	di, word ptr [bp+FR_BX]
	mov	si, word ptr [bp+FR_DX]
	call	COPY_BYTES
	and	word ptr [bp+FR_FLAGS], -2
	pop	es
	pop	ds
	ret
; COPY_CHECK_DS_LIMIT: Block copy case where only DS is a checked selector. Sets carry in the
; frame if DX plus CX passes the DS limit, else copies CX bytes from DS:DX to ES:BX and clears
; carry.
COPY_CHECK_DS_LIMIT:	push	es
	push	ds
	mov	es, word ptr cs:SEL_COMM_AREA
	xor	ax, ax
	mov	ax, ds
	lsl	cx, ax
	mov	bx, cx
	shr	cx, 10h
	mov	ax, cx
	add	bx, 1
	adc	ax, 0
	sub	bx, word ptr [bp+FR_DX]
	sbb	ax, 0
	sub	bx, word ptr [bp+FR_CX]
	sbb	ax, 0
	jge	@@1
	or	word ptr [bp+FR_FLAGS], 1
	jmp	@@2
@@1:	mov	cx, word ptr [bp+FR_CX]
	mov	es, word ptr [bp+FR_ES]
	mov	di, word ptr [bp+FR_BX]
	mov	si, word ptr [bp+FR_DX]
	call	COPY_BYTES
	and	word ptr [bp+FR_FLAGS], -2
@@2:	pop	ds
	pop	es
	ret
	db	0, 0, 0, 0, 0
; VECTOR_THUNKS: 8 bytes per interrupt vector: a mode byte (0 free, 1 a 16-bit handler, 2 a 32-bit
; one, set by INT21_25 from the handler's default size bit), then a far jump (EAh) to the task's
; handler
VECTOR_THUNKS	equ	$
VT_MODE	equ	0	; a VECTOR_THUNKS entry's mode byte
VT_JUMP	equ	1	; its far jump's opcode (EAh)
VT_OFFSET	equ	2	; the jump's target offset
VT_SELECTOR	equ	4	; and selector
	db	0, 0EAh, 0, 0, 0, 0, 0, 0, 0, 0EAh, 0
	db	0, 0, 0, 0, 0, 0, 0EAh, 0, 0, 0, 0, 0, 0, 0, 0EAh, 0
	db	0, 0, 0, 0, 0, 0, 0EAh, 0, 0, 0, 0, 0, 0, 0, 0EAh, 0
	db	0, 0, 0, 0, 0, 0, 0EAh, 0, 0, 0, 0, 0, 0, 0, 0EAh, 0
	db	0, 0, 0, 0, 0, 0, 0EAh, 0, 0, 0, 0, 0, 0, 0, 0EAh, 0
	db	0, 0, 0, 0, 0, 0, 0EAh, 0, 0, 0, 0, 0, 0, 0, 0EAh, 0
	db	0, 0, 0, 0, 0, 0, 0EAh, 0, 0, 0, 0, 0, 0, 0, 0EAh, 0
	db	0, 0, 0, 0, 0, 0, 0EAh, 0, 0, 0, 0, 0, 0, 0, 0EAh, 0
	db	0, 0, 0, 0, 0, 0, 0EAh, 0, 0, 0, 0, 0, 0

; UNHOOK_DRIVER_VECTORS, HOOK_DRIVER_VECTORS: request RQ_HOOK_VECTORS to the driver
; (SERVE_HOOK_VECTORS): function 1 has it put back the real mode vectors it saved
; (VECTOR_RESTORE_ALL), function 0 hooks them again (VECTOR_HOOK_ALL). INT21_4B_RUN_CHILD unhooks
; them while a child runs.
UNHOOK_DRIVER_VECTORS:	push	ax
	push	di
	push	es
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	al, PF_REQUEST
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_HOOK_VECTORS
	mov	word ptr es:[di+PK_FUNCTION], 1
	call	SEND_AND_WAIT
	pop	es
	pop	di
	pop	ax
	ret
; HOOK_DRIVER_VECTORS: request RQ_HOOK_VECTORS with function 0.
HOOK_DRIVER_VECTORS:	push	ax
	push	di
	push	es
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	al, PF_REQUEST
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_HOOK_VECTORS
	mov	word ptr es:[di+PK_FUNCTION], 0
	call	SEND_AND_WAIT
	pop	es
	pop	di
	pop	ax
	ret

; CLEAR_VECTOR_THUNKS: the first 40h bytes of VECTOR_THUNKS (the entries of vectors 0 to 7)
; cleared.
CLEAR_VECTOR_THUNKS:	push	es
	push	ax
	push	cx
	push	di
	mov	es, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	di, offset VECTOR_THUNKS
	mov	cx, 20h
	cld
	xor	ax, ax
	rep stosw
	pop	di
	pop	cx
	pop	ax
	pop	es
	ret
; REFLECT_TO_TASK_HANDLER: Pushes the faulting IP, CS and flags onto the task's own stack, in 16
; or 32 bit form depending on the target segment. Then points the return frame at the handler
; CX:DX and clears IF and TF. The FPU fault handler uses it to enter the task's emulator.
REFLECT_TO_TASK_HANDLER	equ	$	; (an equate: a label would end the routine's @@ scope)
RTH_IP	equ	0	; the interrupted IP (BP points at the interrupt frame: INT07_FPU_SWITCH_HANDLER)
RTH_CS	equ	2	; the interrupted CS
RTH_FLAGS	equ	4	; the interrupted flags
RTH_SP	equ	6	; the task's SP (pushed by the change of ring)
RTH_SS	equ	8	; the task's SS
	push	ds
	push	ax
	push	bx
	push	si
	push	cx
	mov	cx, cx
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	al, byte ptr [si+D_LIMIT_HI]
	shr	al, 6
	and	al, 1
	pop	si
	mov	ds, word ptr [bp+RTH_SS]
	mov	bx, word ptr [bp+RTH_SP]
	cmp	al, 0
	jne	@@1
	mov	ax, word ptr [bp+RTH_FLAGS]
	sub	bx, 2
	mov	word ptr [bx], ax
	mov	ax, word ptr [bp+RTH_CS]
	sub	bx, 2
	mov	word ptr [bx], ax
	mov	ax, word ptr [bp+RTH_IP]
	sub	bx, 2
	mov	word ptr [bx], ax
	jmp	@@2
@@1:	mov	ax, word ptr [bp+RTH_FLAGS]
	sub	bx, 4
	mov	word ptr [bx], ax
	mov	ax, word ptr [bp+RTH_CS]
	sub	bx, 4
	mov	word ptr [bx], ax
	mov	ax, word ptr [bp+RTH_IP]
	sub	bx, 4
	mov	word ptr [bx], ax
@@2:	mov	word ptr [bp+RTH_SP], bx
	mov	word ptr [bp+RTH_CS], cx
	mov	word ptr [bp+RTH_IP], dx
	and	word ptr [bp+RTH_FLAGS], 0FCFFh
	pop	bx
	pop	ax
	pop	ds
	ret
; the fault's error code (GP_FAULT_HANDLER pushes AX, BX, SI, DS, BP below it); dropped before the
; iret
CHT_ERROR_CODE	equ	0Ah
CHT_IP	equ	0Ch	; the interrupted IP
CHT_CS	equ	0Eh	; the interrupted CS
CHT_FLAGS	equ	10h	; the interrupted flags
CHT_SP	equ	12h	; the task's SP
CHT_SS	equ	14h	; the task's SS
; REFLECT_FAULT_TO_THUNK: reached from GP_FAULT_HANDLER when the task has a handler in
; VECTOR_THUNKS: the fault's flags, CS, IP and error code pushed on the task's stack (as words, or
; doublewords for a 32-bit handler), and the return frame at BP pointed at the thunk's far jump.
REFLECT_FAULT_TO_THUNK:	mov	bx, word ptr [bp+CHT_SS]
	mov	ds, bx
	mov	bx, word ptr [bp+CHT_SP]
	cmp	byte ptr cs:[si+VECTOR_THUNKS], 1
	jne	@@1
	mov	ax, word ptr [bp+CHT_FLAGS]
	sub	bx, 2
	mov	word ptr [bx], ax
	mov	ax, word ptr [bp+CHT_CS]
	sub	bx, 2
	mov	word ptr [bx], ax
	mov	ax, word ptr [bp+CHT_IP]
	sub	bx, 2
	mov	word ptr [bx], ax
	mov	ax, word ptr [bp+CHT_ERROR_CODE]
	sub	bx, 2
	mov	word ptr [bx], ax
	jmp	@@2
@@1:	mov	ax, word ptr [bp+CHT_FLAGS]
	sub	bx, 4
	mov	word ptr [bx], ax
	mov	ax, word ptr [bp+CHT_CS]
	sub	bx, 4
	mov	word ptr [bx], ax
	mov	ax, word ptr [bp+CHT_IP]
	sub	bx, 4
	mov	word ptr [bx], ax
	mov	ax, word ptr [bp+CHT_ERROR_CODE]
	sub	bx, 4
	mov	word ptr [bx], ax
@@2:	mov	word ptr [bp+CHT_SP], bx
	mov	word ptr [bp+CHT_CS], 0A3h
	add	si, offset VECTOR_THUNKS+VT_JUMP
	mov	word ptr [bp+CHT_IP], si
	pop	bp
	pop	ds
	pop	si
	pop	bx
	pop	ax
	add	sp, 2
	iret
@@3:	push	ds
	push	ax
	push	bx
	push	cx
	push	si
	mov	si, dx
	and	si, 3
	cmp	si, 0
	jne	@@4
	mov	si, bx
	shl	si, 3
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	byte ptr ds:[si+VECTOR_THUNKS+VT_MODE], 0
	pop	si
	pop	cx
	pop	bx
	pop	ax
	pop	ds
	ret
@@4:	push	cx
	mov	cx, dx
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	cl, byte ptr [si+D_LIMIT_HI]
	shr	cl, 6
	and	cl, 1
	mov	si, bx
	shl	si, 3
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	ax, word ptr [bp+FR_DX]
	mov	byte ptr ds:[si+VECTOR_THUNKS+VT_JUMP], 0EAh
	add	si, offset VECTOR_THUNKS
	cmp	cl, 0
	jne	@@5
	mov	byte ptr [si], 1
	jmp	@@6
@@5:	mov	byte ptr [si], 2
@@6:	mov	word ptr [si+VT_OFFSET], ax
	mov	word ptr [si+VT_SELECTOR], dx
	pop	si
	pop	cx
	pop	bx
	pop	ax
	pop	ds
	ret
; INT21_25_SET_VECTOR: INT 21h function 25h (from INT21_TABLE).
INT21_25_SET_VECTOR	equ	$
	push	ds
	mov	bx, word ptr [bp+FR_AX]
	xor	bh, bh
	call	@@43	; (*1)
	push	ds
	mov	dx, ds
	cmp	dx, 0A3h
	jne	@@7
	mov	dx, 20h
@@7:	cmp	dx, 5Bh
	jne	@@8
	mov	dx, 100h
@@8:	test	dx, 3
	je	@@11
@@9:	mov	si, dx
	call	IS_CODE_SELECTOR
	jb	@@11
	mov	ax, dx
	mov	bx, dx
	add	bx, 8
	call	SAME_BASE_AND_SIZE
	je	@@10
	sub	bx, 10h
	call	SAME_BASE_AND_SIZE
	je	@@10
	mov	word ptr [bp+FR_AX], 9
	or	word ptr [bp+FR_FLAGS], 1
	pop	ds
	jmp	@@18
@@10:	mov	dx, bx
	jmp	@@9
@@11:	mov	ax, word ptr [bp+FR_DX]
	mov	bx, word ptr [bp+FR_AX]
	xor	bh, bh
	cmp	bx, 7
	jne	@@12
	call	TASK_DATA
	mov	word ptr ds:[TASK_INT7_SEL], dx
	mov	bx, word ptr [bp+FR_DX]
	mov	word ptr ds:[TASK_INT7_OFF], bx
	jmp	@@16
@@12:	mov	ds, word ptr cs:SEL_IDT_ALIAS
	mov	si, bx
	shl	si, 3
	cmp	bx, 0Dh
	jne	@@13
	call	@@3
	pop	ds
	jmp	@@18
@@13:	push	ds
	push	si
	push	cx
	mov	cx, dx
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	al, byte ptr [si+D_LIMIT_HI]
	shr	al, 6
	and	al, 1
	pop	si
	pop	ds
	and	byte ptr [si+G_ACCESS], 0F7h
	or	al, al
	je	@@14
	or	byte ptr [si+G_ACCESS], 8
@@14:	test	dx, 4
	je	@@15
	cmp	bx, 19h
	jbe	@@15
	or	byte ptr [si+G_ACCESS], 1
@@15:	mov	bx, word ptr [bp+FR_DX]
	mov	ax, word ptr [bp+FR_DX+2]
	cli
	mov	word ptr [si+G_OFFSET], bx
	mov	word ptr [si+G_OFFSET_HI], ax
	mov	word ptr [si+G_SELECTOR], dx
@@16:	pop	ds
	mov	ax, word ptr [bp+FR_AX]
	cmp	al, 0Bh
	jne	@@17
	jmp	@@18
@@17:	mov	dx, word ptr [bp+FR_DX]
	mov	bx, ds
	call	@@19
@@18:	pop	ds
	ret
@@19:	push	es
	push	di
	mov	es, word ptr cs:SEL_COMM_AREA
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	test	word ptr ds:[KD_OPTION_FLAGS], TRO_VECTORS
	je	@@20
	push	cx
	push	dx
	mov	dx, offset MSG_VECTOR_CHANGE
	call	PRINT_DOLLAR
	pop	dx
	mov	cx, ax
	call	PRINT_HEX
	mov	cx, bx
	call	PRINT_HEX
	mov	cx, dx
	call	PRINT_HEX
	push	dx
	mov	dx, offset MSG_VECTOR_CHANGE_END
	call	PRINT_DOLLAR
	pop	dx
	pop	cx
@@20:	pop	ds
	cmp	al, 2
	jne	@@21
	jmp	@@32
@@21:	cmp	al, 8
	jb	@@22
	cmp	al, 0Fh
	ja	@@22
	jmp	@@32
@@22:	cmp	al, 15h
	jne	@@23
	jmp	@@32
@@23:	cmp	al, 1Bh
	jne	@@24
	jmp	@@32
@@24:	cmp	al, 1Ch
	jne	@@25
	jmp	@@32
@@25:	cmp	al, 24h
	jne	@@26
	jmp	@@32
@@26:	cmp	al, 28h
	jne	@@27
	jmp	@@32
@@27:	cmp	al, 4Ah
	jne	@@28
	jmp	@@32
@@28:	cmp	al, 70h
	jb	@@29
	cmp	al, 77h
	ja	@@29
	jmp	@@32
@@29:	cmp	al, 0F8h
	jne	@@30
	jmp	@@32
@@30:	cmp	al, 0FAh
	jb	@@31
	cmp	al, 0FBh
	ja	@@31
	jmp	@@32
@@31:	jmp	@@34
@@32:	push	ax
	mov	al, PF_REQUEST
	call	GET_PACKET
	pop	ax
	xor	ah, ah
	test	bx, 4
	jne	@@33
	inc	ah
@@33:	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_SET_VECTOR
	mov	word ptr es:[di+PK_AX], ax
	call	SEND_AND_WAIT
@@34:	pop	di
	pop	es
	ret
@@35:	ret
@@36:	ret
; DOS_GET_PM_VECTOR: Get interrupt vector (INT 21h AH=35h) for the interrupt in the caller's AL:
; returns the IDT gate's offset in the frame's BX and selector in ES. INT 0Dh reports a hooked
; handler from the kernel's table if one is set, and kernel selectors are mapped to their user
; visible aliases (20h to 0A3h, 100h to 5Bh, a bad LDT selector to 0).
DOS_GET_PM_VECTOR	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ds
	mov	bx, word ptr [bp+FR_AX]
	xor	bh, bh
	call	TRACE_BIOS_TABLE_VECTOR
	mov	ds, word ptr cs:SEL_IDT_ALIAS
	shl	bx, 3
	cmp	bx, 68h
	jne	@@38
	push	ds
	mov	ax, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	ds, ax
	cmp	byte ptr ds:[bx+VECTOR_THUNKS+VT_MODE], 0
	je	@@37
	mov	ax, word ptr ds:[bx+VECTOR_THUNKS+VT_OFFSET]
	mov	word ptr [bp+FR_BX], ax
	mov	ax, word ptr ds:[bx+VECTOR_THUNKS+VT_SELECTOR]
	mov	word ptr [bp+FR_ES], ax
	pop	ds
	jmp	@@42
@@37:	pop	ds
@@38:	mov	si, bx
	mov	bx, word ptr [si+G_OFFSET]
	mov	ax, word ptr [si+G_OFFSET_HI]
	mov	word ptr [bp+FR_BX], bx
	mov	word ptr [bp+FR_BX+2], ax
	mov	dx, word ptr [si+G_SELECTOR]
	mov	word ptr [bp+FR_ES], dx
	test	dx, 4
	je	@@40
	push	ds
	push	es
	push	si
	push	di
	mov	di, dx
	call	CHECK_LDT_SELECTOR
	cmp	ax, 0
	je	@@39
	mov	word ptr [bp+FR_ES], 0
@@39:	pop	di
	pop	si
	pop	es
	pop	ds
@@40:	cmp	word ptr [bp+FR_ES], 20h
	jne	@@41
	mov	word ptr [bp+FR_ES], 0A3h
@@41:	cmp	word ptr [bp+FR_ES], 100h
	jne	@@42
	mov	word ptr [bp+FR_ES], 5Bh
@@42:	pop	ds
	ret
; INT21_85_86: INT 21h functions 85h, 86h (from INT21_TABLE): exchange the vector AL. The old
; vector (DOS function 35h) goes back in DX:BX; the new one is the caller's DX:BX (function 25h).
INT21_85_86	equ	$
	push	ds
	mov	ax, word ptr [bp+FR_AX]
	mov	ah, 35h
	call	DOS_INT21
	mov	ds, word ptr [bp+FR_DX]
	mov	dx, word ptr [bp+FR_BX]
	mov	word ptr [bp+FR_DX], es
	mov	word ptr [bp+FR_BX], bx
	mov	ah, 25h
	call	DOS_INT21
	pop	ds
	ret
	ret	; (two more returns, not reached)
	ret
; TRACE_BIOS_TABLE_VECTOR: Called by both INT21_25_SET_VECTOR (*1) and
; DOS_GET_PM_VECTOR with the vector number in BL. For vectors 1Dh to 1Fh (BIOS table pointers, not
; code) it sends trace TM_VECTOR_ACCESS with the vector. Always returns with carry clear.
TRACE_BIOS_TABLE_VECTOR	equ	$	; (an equate: a label would end the routine's @@ scope)
@@43:	cmp	bl, 1Dh
	jb	@@44
	cmp	bl, 1Fh
	ja	@@44
	jmp	@@45
	db	0EBh, 2, 90h	; (not reached: a jump to the ret at 5443h)
@@44:	clc
	ret
@@45:	xor	bh, bh
	push	bx
	TRACE	TM_VECTOR_ACCESS, 2
	clc
	ret
INT21_E4_TABLE	dw	offset INT21_E4_REFLECT	; 0
	dw	offset INT21_E4_CALL_KERNEL	; 1
	dw	offset INT21_E4_SET_TASK_GATE	; 2
	dw	offset INT21_E4_RESTORE_GATE	; 3
; INT21_E4: INT 21h function E4h (from INT21_EXT_TABLE): the subfunction in AL through
; INT21_E4_TABLE; others fail with AX 1 and carry. The bound check lets AL 4 through, which jumps
; through the first word of this routine's own code (bytes 8Bh, 5Eh: the word 5E8Bh), an off-by-one
; (*1).
INT21_E4:	mov	bx, word ptr [bp+FR_AX]
	xor	bh, bh
	shl	bx, 1
	and	word ptr [bp+FR_FLAGS], -2
	cmp	bx, 0	; unsigned: BX is never below 0 (*1)
	jb	@@1
	cmp	bx, 8	; a bug: ja lets BX 8 (AL 4) through, one past the four entries (jae was meant) (*2)
	ja	@@1
	jmp	word ptr cs:[bx+INT21_E4_TABLE]
	jmp	@@2	; (not reached)
@@1:	jmp	@@2
@@2:	mov	word ptr [bp+FR_AX], 1
	or	word ptr [bp+FR_FLAGS], 1
	ret
; INT21_E4_REFLECT: function E4h AL 0: interrupt BL reflected to its real-mode vector (REFLECT_IRQ
; with BX = BL times 4).
INT21_E4_REFLECT:	mov	bx, word ptr [bp+FR_BX]
	xor	bh, bh
	shl	bx, 2
	call	REFLECT_IRQ
	ret
; INT21_E4_CALL_KERNEL: function E4h AL 1: a far call to ES:BX, where ES is one of the program's
; aliases of kernel code (A3h for 20h, 5Bh for 100h; others fail with carry). The target is
; patched into the far call at E4_CALL_PATCH, made between TASK_ENTRY_SAVE and TASK_ENTRY_RETURN.
INT21_E4_CALL_KERNEL:	push	ds
	mov	ax, word ptr [bp+FR_ES]
	cmp	ax, 0A3h
	jne	@@1
	mov	ax, 20h
	jmp	@@3
@@1:	cmp	ax, 5Bh
	jne	@@2
	mov	ax, 100h
	jmp	@@3
@@2:	or	word ptr [bp+FR_FLAGS], 1
	jmp	@@4
@@3:	mov	bx, word ptr [bp+FR_BX]
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	word ptr ds:[E4_CALL_PATCH+3], ax
	mov	word ptr ds:[E4_CALL_PATCH+1], bx
	call	TASK_ENTRY_SAVE
	pushf
E4_CALL_PATCH	equ	$	; call far 0:0, its target patched above
	db	9Ah
	dw	0, 0
	call	TASK_ENTRY_RETURN
@@4:	pop	ds
	ret
	ret	; (not reached)
; CREATE_INTERRUPT_TASK: a TSS made (ALLOC_TSS) for a task entered at the caller's DS:DX with the
; stack ES:CX, in the current LDT, linked back to the current task (TASK_BACK_TSS). AX is the new
; TSS selector, 0 when none could be made.
CREATE_INTERRUPT_TASK:	push	ds
	call	ALLOC_TSS
	jae	@@1
	xor	ax, ax
	jmp	short @@2
@@1:	push	ax
	mov	ax, ds
	mov	ds, bx
	mov	word ptr ds:[T_CS], ax
	mov	ax, word ptr [bp+FR_DX]
	mov	word ptr ds:[T_IP], ax
	mov	ax, word ptr [bp+FR_ES]
	mov	word ptr ds:[T_SS], ax
	mov	ax, word ptr [bp+FR_CX]
	mov	word ptr ds:[T_SP], ax
	sldt	ax
	mov	word ptr ds:[T_LDT], ax
	str	ax
	mov	word ptr ds:[TASK_BACK_TSS], ax
	pop	ax
@@2:	pop	ds
	ret
; INT21_E4_RESTORE_GATE: function E4h AL 3: the IDT gate of interrupt BL, if it is a task gate
; (E5h), given back the gate saved in its task's block (TASK_SAVED_GATE), and the task's TSS
; freed; AX 14h and carry if it is not a task gate.
INT21_E4_RESTORE_GATE:	push	ds
	push	es
	mov	bx, word ptr [bp+FR_BX]
	xor	bh, bh
	shl	bx, 3
	mov	es, word ptr cs:SEL_IDT_ALIAS
	cmp	byte ptr es:[bx+G_ACCESS], -1Bh
	je	@@1
	or	word ptr [bp+FR_FLAGS], 1
	mov	word ptr [bp+FR_AX], 14h
	jmp	@@3
@@1:	mov	ax, word ptr es:[bx+G_SELECTOR]
	push	ax
	call	TASK_DATA_OF
	mov	si, TASK_SAVED_GATE
	mov	di, bx
	mov	cx, 8
	cld
@@2:	rep	movsb
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	bx, ds
	xor	ax, ax
	mov	ds, ax
	pop	ax
	push	bx
	call	FREE_SEGMENT_PAGES
	pop	ax
	call	CLEAR_ACCESS
@@3:	pop	es
	pop	ds
	ret
; INT21_E4_SET_TASK_GATE: function E4h AL 2: a task made (CREATE_INTERRUPT_TASK), the IDT gate of
; interrupt BL saved in its block (TASK_SAVED_GATE) and made a task gate (E5h) to it; carry when
; no task could be made.
INT21_E4_SET_TASK_GATE:	push	ds
	push	es
	call	CREATE_INTERRUPT_TASK
	cmp	ax, 0
	je	@@2
	mov	bx, word ptr [bp+FR_BX]
	xor	bh, bh
	shl	bx, 3
	call	TASK_DATA_OF
	push	ds
	pop	es
	mov	di, TASK_SAVED_GATE
	mov	ds, word ptr cs:SEL_IDT_ALIAS
	mov	si, bx
	mov	cx, 8
	cld
@@1:	rep	movsb
	mov	word ptr [bx+G_SELECTOR], ax
	mov	byte ptr [bx+G_ACCESS], -1Bh
	jmp	@@3
@@2:	or	word ptr [bp+FR_FLAGS], 1
@@3:	pop	es
	pop	ds
	ret
	db	0, 0, 0, 0, 0, 0, 0, 0, 0

; DESCRIPTOR_ADDRESS: DS:SI = the descriptor of the selector CX (in the GDT or the LDT).
DESCRIPTOR_ADDRESS:	push	ax
	push	bx
	mov	ax, cx
	shr	ax, 2
	and	ax, 1
	mov	si, cx
	shr	si, 3
	cmp	ax, 0
	jne	@@1
	mov	ds, word ptr cs:SEL_GDT_ALIAS
	jmp	@@2
@@1:	call	TASK_LDT_DATA
@@2:	shl	si, 3
	pop	bx
	pop	ax
	ret

; DESCRIPTOR_LIMIT: AX:BX = the size of the segment of the descriptor at DS:SI (its limit plus 1,
; times 4K when the granularity bit is set).
DESCRIPTOR_LIMIT:	push	cx
	push	dx
	mov	bx, word ptr [si+D_LIMIT]
	mov	al, byte ptr [si+D_LIMIT_HI]
	mov	cl, al
	and	ax, 0Fh
	add	bx, 1
	adc	ax, 0
	and	cl, 80h
	je	@@1
	push	cx
	mov	cl, 0Ch
	call	SHL_32_B
	pop	cx
@@1:	pop	dx
	pop	cx
	ret

; SET_WINDOW_BASE: the memory window (GDT descriptor 30h) given the base AX:BX.
SET_WINDOW_BASE:	push	ds
	mov	ds, word ptr cs:SEL_GDT_ALIAS
	mov	word ptr ds:[GDT_WINDOW_BASE_LO], bx
	mov	byte ptr ds:[GDT_WINDOW_BASE_MID], al
	mov	byte ptr ds:[GDT_WINDOW_BASE_HI], ah
	pop	ds
	ret

; ADVANCE_WINDOW: the memory window's base (descriptor 30h) moved on by AX:BX; AX:BX the new base,
; CX:DX the old AX:BX.
ADVANCE_WINDOW:	push	si
	push	ds
	mov	si, word ptr cs:SEL_GDT_ALIAS
	mov	ds, si
	mov	si, 30h
	push	ax
	push	bx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	pop	ds
	pop	si
	ret
; SELECTOR_IS_SPECIAL: Tests the descriptor of the selector in AX. For a GDT selector carry is
; set when the limit is zero. For an LDT selector carry is set when bit 13 of the task GDT alias
; entry is set. All registers are kept.
SELECTOR_IS_SPECIAL	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	es
	push	ds
	push	si
	push	bx
	push	ax
	push	cx
	mov	cx, ax
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	bx, ax
	shr	bx, 2
	and	bx, 1
	cmp	bx, 0
	jne	@@1
	mov	al, byte ptr [si+D_LIMIT_HI]
	shr	al, 7
	cmp	al, 0
	jne	@@3
	mov	bx, word ptr [si+D_LIMIT]
	mov	al, byte ptr [si+D_LIMIT_HI]
	and	ax, 0Fh
	add	bx, 1
	adc	ax, 0
	xor	bx, 1
	or	ax, bx
	je	@@2
	jmp	@@3
	jmp	@@2
@@1:	call	TASK_GDT_ALIAS
	mov	bx, word ptr es:[si+SG_FLAGS]
	rol	bx, 3
	and	bx, 1
	cmp	bx, 0
	jne	@@2
	jmp	@@3
@@2:	stc
	jmp	@@4
@@3:	clc
@@4:	pop	ax
	pop	bx
	pop	si
	pop	ds
	pop	es
	ret

; SET_DESCRIPTOR_BASE: the descriptor of the selector CX given the base AX:BX.
SET_DESCRIPTOR_BASE:	push	ds
	push	si
	push	cx
	call	DESCRIPTOR_ADDRESS
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	pop	cx
	pop	si
	pop	ds
	ret

; ALLOC_TASK_SELECTOR: CX = a selector for the real mode segment AX (base AX times 16), the next
; not-present one of the task's ring of 20h (TASK_SEGPOOL_NEXT, from _LAST back to _FIRST;
; ALLOC_SELECTOR_POOL), marked present; A7h for a segment below 40h. FREE_TASK_SELECTOR marks it
; free again. A bug: when all 20h are present the search (*1) loops for ever. The code after
; its ret ((*2), SELECTOR_SEGMENT (*1), SELECTOR_IS_32 (*1)) has no label and is not reached.
ALLOC_TASK_SELECTOR:	cmp	ax, 40h
	jb	@@3
	push	ds
	push	di
	push	ax
	push	bx
@@1:	str	cx
	add	cx, 8
	mov	ds, cx
	mov	di, word ptr ds:[TASK_SEGPOOL_NEXT]
	cmp	di, word ptr ds:[TASK_SEGPOOL_LAST]
	je	@@4
	add	word ptr ds:[TASK_SEGPOOL_NEXT], 8
@@2:	and	di, -8
	mov	ds, word ptr ds:[TASK_LDT_ALIAS]
	test	byte ptr [di+D_ACCESS], 80h
	jne	@@1	; (*1)
	or	byte ptr [di+D_ACCESS], 80h
	mov	bx, ax
	mov	al, 4
	call	SHL_32
	mov	word ptr [di+D_BASE_LO], bx
	mov	byte ptr [di+D_BASE_MID], al
	mov	byte ptr [di+D_BASE_HI], ah
	mov	cx, di
	or	cx, 4
	pop	bx
	pop	ax
	pop	di
	pop	ds
	ret
@@3:	mov	cx, 0A7h
	ret
@@4:	mov	cx, word ptr ds:[TASK_SEGPOOL_FIRST]
	mov	word ptr ds:[TASK_SEGPOOL_NEXT], cx
	jmp	@@2
	push	ax	; (*2)
	push	bx
	push	cx
	push	dx
	push	si
	push	ds
	mov	ds, word ptr cs:SEL_GDT_ALIAS
	mov	si, 30h
	mov	bx, cx
	mov	al, 4
	call	SHL_32
	push	ax
	push	bx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	pop	ds
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; SELECTOR_SEGMENT: AX = the base of the selector CX over 16 (a real mode segment, its low 16
; bits); BX and CX kept.
SELECTOR_SEGMENT:	push	ds
	push	si
	push	cx
	push	bx
	call	DESCRIPTOR_ADDRESS
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	mov	ax, bx
	pop	bx
	pop	cx
	pop	si
	pop	ds
	ret
	push	0E0h	; (*1)
	pop	ds
	ret

; SELECTOR_IS_32: ZF clear when the selector AX's descriptor has the default size bit (a 32-bit
; segment); AX itself is popped back unchanged, so the flag is the only result.
SELECTOR_IS_32:	push	ds
	push	si
	push	ax
	push	cx
	mov	cx, ax
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	al, byte ptr [si+D_LIMIT_HI]
	shr	al, 6
	and	al, 1
	pop	ax
	pop	si
	pop	ds
	ret
	push	ax	; (*1)
	push	bx
	mov	ax, 1
	call	ALLOC_SELECTORS
	cmp	ax, 0
	jne	@@1
	mov	cx, bx
	shl	cx, 3
	or	cx, 4
	jmp	@@4
@@1:	mov	cx, 1
	call	FIND_FREE_GDT
	jb	@@2
	mov	cx, ax
	jmp	@@4
@@2:	TRACE	TM_NO_SELECTOR
	call	TRACE_ENABLED
	jb	@@3
	TRACE	TM_CANNOT_CONTINUE
	jmp	ABORT_TO_KERNEL
@@3:	int	3
@@4:	and	cx, -4
	pop	bx
	pop	ax
	ret

; FREE_TASK_SELECTOR: the selector CX given back (0 ignored; A7h kept when TASK_SPECIAL is set):
; one of the task's ring (ALLOC_TASK_SELECTOR) only marked not present; another GDT selector
; CLEAR_ACCESS; another LDT one its descriptor and SEG_INFO entry cleared. DS or ES holding it is
; set to 0.
FREE_TASK_SELECTOR:	cmp	cx, 0
	jne	@@1
	ret
@@1:	push	ax
	push	bx
	push	si
	cmp	cx, 0A7h
	jne	@@2
	push	ds
	call	TASK_DATA
	mov	al, byte ptr ds:[TASK_SPECIAL]
	pop	ds
	cmp	al, 0
	je	@@2
	jmp	@@11
@@2:	test	cx, 4
	je	@@6
	mov	bx, ds
	call	TASK_DATA
	cmp	cx, word ptr ds:[TASK_SEGPOOL_FIRST]
	jb	@@5
	cmp	cx, word ptr ds:[TASK_SEGPOOL_LAST]
	ja	@@5
	mov	ds, word ptr ds:[TASK_LDT_ALIAS]
	and	cl, 0FBh
	xchg	bx, cx
	and	byte ptr [bx+D_ACCESS], 7Fh
	xchg	bx, cx
	or	cl, 4
	cmp	bx, cx
	jne	@@3
	xor	bx, bx
	mov	ds, bx
@@3:	mov	ax, es
	cmp	ax, cx
	jne	@@4
	xor	ax, ax
	mov	es, ax
@@4:	mov	ds, bx
	jmp	@@11
@@5:	mov	ds, bx
@@6:	xor	bx, bx
	mov	ax, ds
	cmp	ax, cx
	jne	@@7
	mov	ds, bx
@@7:	mov	ax, es
	cmp	ax, cx
	jne	@@8
	mov	es, bx
@@8:	test	cx, 4
	jne	@@9
	mov	ax, cx
	call	CLEAR_ACCESS
	jmp	@@11
@@9:	push	ds
	push	es
	call	TASK_LDT_DATA
	call	TASK_GDT_ALIAS
	mov	si, cx
	and	si, -8
	mov	cx, 4
@@10:	mov	word ptr es:[si], bx
	mov	word ptr [si], bx
	add	si, 2
	loop	@@10
	pop	es
	pop	ds
@@11:	pop	si
	pop	bx
	pop	ax
	ret
; IS_INSTRUCTION_PREFIX: Sets ZF when AL is an instruction prefix byte (segment override,
; operand or address size, LOCK and a few others). Used by the INT 05h handler to skip prefixes
; before testing for a BOUND opcode.
IS_INSTRUCTION_PREFIX	equ	$	; (an equate: a label would end the routine's @@ scope)
	cmp	al, 67h
	je	@@12
	cmp	al, 0F0h
	je	@@12
	cmp	al, 66h
	je	@@12
	cmp	al, 2Eh
	je	@@12
	cmp	al, 3Eh
	je	@@12
	cmp	al, 26h
	je	@@12
; 34h and 35h are xor opcodes, not prefixes (FS and GS are 64h and 65h; the same list as
; FIX_SELECTOR_FAULT (*1))
	cmp	al, 34h	; (*1)
	je	@@12
	cmp	al, 35h
	je	@@12
	cmp	al, 36h
@@12:	ret
	db	0Bh dup (0)
; INT21_80: INT 21h function 80h (from INT21_TABLE).
INT21_80	equ	$
	call	LARGEST_FREE_LESS_8K
	mov	ax, cx
	mov	bx, dx
	push	cx
	mov	cl, 0Ah
	call	SHR_32_B
	pop	cx
	mov	word ptr [bp+FR_AX], bx
	mov	word ptr [bp+FR_AX+2], ax
	ret
; INT21_81: INT 21h function 81h (from INT21_TABLE).
INT21_81	equ	$
	mov	bx, word ptr [bp+FR_BX]
	mov	al, 0Ah
	call	SHL_32
	mov	cx, ax
	mov	dx, bx
	mov	bl, 1
	mov	ah, 0E7h
	call	DOS_INT21
	jae	@@13
	mov	ax, 0
	or	word ptr [bp+FR_FLAGS], 1
	jmp	@@14
@@13:	xor	ax, 8
	and	word ptr [bp+FR_FLAGS], -2
@@14:	mov	ds, ax
	mov	word ptr [bp+FR_SI], 0
	ret
; INT21_87: INT 21h function 87h (from INT21_TABLE).
INT21_87	equ	$
	mov	cx, 0
	mov	dx, word ptr [bp+FR_CX]
	cmp	bx, 0
	jne	@@15
	inc	cx
@@15:	mov	bl, 1
	mov	ah, 0E7h
	call	DOS_INT21
	jae	@@16
	mov	ax, 0
	or	word ptr [bp+FR_FLAGS], 1
	jmp	@@17
@@16:	xor	ax, 8
	and	word ptr [bp+FR_FLAGS], -2
@@17:	mov	word ptr [bp+FR_DX], ax
	ret
; INT21_88: INT 21h function 88h (from INT21_TABLE).
INT21_88	equ	$
	push	es
	mov	bx, word ptr [bp+FR_CX]
	cmp	bx, 0
	jne	@@18
	mov	ax, 1
	jmp	@@19
@@18:	xor	ax, ax
@@19:	mov	cx, word ptr [bp+FR_DX]
	xor	ch, ch
	mov	dx, word ptr [bp+FR_BX]
	call	SELECTOR_FOR_LINEAR
	cmp	ax, 0
	jne	@@20
	mov	word ptr [bp+FR_AX], bx
	and	word ptr [bp+FR_FLAGS], -2
	jmp	@@21
@@20:	mov	word ptr [bp+FR_AX], 0
	or	word ptr [bp+FR_FLAGS], 1
@@21:	pop	es
	ret
; INT21_89: INT 21h function 89h (from INT21_TABLE).
INT21_89	equ	$
	push	ds
	push	es
	mov	di, word ptr [bp+FR_BX]
	call	CHECK_LDT_SELECTOR
	cmp	ax, 0
	je	@@22
	or	word ptr [bp+FR_FLAGS], 1
	jmp	@@23
@@22:	push	word ptr [bp+FR_ES]
	push	word ptr [bp+FR_AX]
	mov	bx, word ptr [bp+FR_BX]
	mov	word ptr [bp+FR_ES], bx
	call	INT21_49_FREE_SEGMENT
	pop	word ptr [bp+FR_AX]
	pop	word ptr [bp+FR_ES]
@@23:	pop	es
	pop	ds
	ret

; IS_VALID_SELECTOR: AX = 0 when DI is a valid selector in protected mode (LAR), else FFFFh.
IS_VALID_SELECTOR:	push	bx
	mov	ax, 0FFFFh
	smsw	bx
	test	bx, 1
	je	@@1
	lar	bx, di
	jne	@@1
	xor	ax, ax
@@1:	pop	bx
	ret

; SAME_BASE_AND_SIZE: both selectors AX and BX checked.
SAME_BASE_AND_SIZE:	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	push	es
	push	di
	push	si
	mov	cx, ax
	mov	di, ax
	call	IS_VALID_SELECTOR
	or	ax, ax
	jne	@@1
	mov	di, bx
	call	IS_VALID_SELECTOR
	or	ax, ax
	jne	@@1
	mov	ax, cx
	push	bx
	push	cx
	mov	cx, ax
	call	DESCRIPTOR_ADDRESS
	pop	cx
	push	ds
	pop	es
	mov	di, si
	pop	bx
	push	cx
	mov	cx, bx
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	push	ax
	push	bx
	mov	bx, word ptr es:[di+D_BASE_LO]
	mov	al, byte ptr es:[di+D_BASE_MID]
	mov	ah, byte ptr es:[di+D_BASE_HI]
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	or	ax, bx
	jne	@@1
	mov	bx, word ptr [si+D_LIMIT]
	mov	al, byte ptr [si+D_LIMIT_HI]
	and	ax, 0Fh
	add	bx, 1
	adc	ax, 0
	push	ax
	push	bx
	mov	bx, word ptr es:[di+D_LIMIT]
	mov	al, byte ptr es:[di+D_LIMIT_HI]
	and	ax, 0Fh
	add	bx, 1
	adc	ax, 0
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	or	ax, bx
	jne	@@1
@@1:	pop	si
	pop	di
	pop	es
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
	db	5 dup (0)

; ADD_EXT_MEMORY_REGION: the GDT set up from the driver's tables.
ADD_EXT_MEMORY_REGION:	push	ax
	push	bx
	push	cx
	push	dx
	push	es
	push	di
	push	ds
	push	si
	xor	ax, ax
	xor	bx, bx
	call	SET_WINDOW_BASE
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	bx, word ptr ds:[KD_FREE_LINEAR]
	mov	ax, word ptr ds:[KD_FREE_LINEAR+2]
	add	bx, 0Fh
	adc	ax, 0
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	sub	bx, 1
	sbb	ax, 0
	mov	word ptr es:[COMM_DOS_BLOCK], bx
	mov	word ptr es:[COMM_DOS_BLOCK+2], ax
	mov	bx, word ptr ds:[KD_EXT_MEMORY_BASE]
	mov	ax, word ptr ds:[KD_EXT_MEMORY_BASE+2]
	add	bx, word ptr ds:[KD_EXT_MEMORY_SIZE]
	adc	ax, word ptr ds:[KD_EXT_MEMORY_SIZE+2]
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	mov	word ptr es:[COMM_EXT_MEM_TOP], bx
	mov	word ptr es:[COMM_EXT_MEM_TOP+2], ax
	pop	ds
	mov	bx, word ptr es:[COMM_DOS_BLOCK]
	mov	ax, word ptr es:[COMM_DOS_BLOCK+2]
	add	bx, 1
	adc	ax, 0
	push	ax
	push	bx
	push	ax
	push	bx
	mov	bx, word ptr es:[COMM_EXT_MEM_TOP]
	mov	ax, word ptr es:[COMM_EXT_MEM_TOP+2]
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	push	cx
	mov	cl, 4
	call	SHL_32_B
	pop	cx
	mov	cx, ax
	mov	dx, bx
	pop	bx
	pop	ax
	push	cx
	mov	cl, 4
	call	SHL_32_B
	pop	cx
	call	ADD_MEMORY_REGION
	pop	si
	pop	ds
	pop	di
	pop	es
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; ADD_DOS_BLOCK_REGION: at start-up, the conventional memory block the driver took
; (DOS_BUFFER_SEGMENT, DOS_BUFFER_KB kilobytes) added to the linear memory pool as a region
; (ADD_MEMORY_REGION), when there is one.
ADD_DOS_BLOCK_REGION:	push	ds
	push	es
	push	bx
	push	ax
	push	bx
	push	cx
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	bx, word ptr ds:[DOS_BUFFER_KB]
	cmp	bx, 0
	jne	@@1
	jmp	@@2
@@1:	mov	al, 0Ah
	call	SHL_32
	mov	cx, ax
	mov	dx, bx
	mov	bx, word ptr ds:[DOS_BUFFER_SEGMENT]
	mov	al, 4
	call	SHL_32
	call	ADD_MEMORY_REGION
@@2:	pop	cx
	pop	bx
	pop	ax
	pop	bx
	pop	es
	pop	ds
	ret

; LARGEST_FREE_PARAS, LARGEST_FREE_ROUNDED, LARGEST_FREE_LESS_8K: LARGEST_FREE_BLOCK in
; paragraphs (AX:BX), in bytes rounded down to a paragraph (CX:DX), and that less 2000h bytes, or 0
; (CX:DX): the "largest available" the allocation functions return with an error.
LARGEST_FREE_PARAS:	push	cx
	push	dx
	push	es
	call	LARGEST_FREE_BLOCK
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	pop	es
	pop	dx
	pop	cx
	ret
; LARGEST_FREE_ROUNDED: LARGEST_FREE_PARAS shifted back by 4 bits, in CX:DX.
LARGEST_FREE_ROUNDED:	push	ax
	push	bx
	call	LARGEST_FREE_PARAS
	push	cx
	mov	cl, 4
	call	SHL_32_B
	pop	cx
	mov	cx, ax
	mov	dx, bx
	pop	bx
	pop	ax
	ret
; LARGEST_FREE_LESS_8K: LARGEST_FREE_ROUNDED less 2000h bytes, 0 when that is negative.
LARGEST_FREE_LESS_8K:	push	ax
	push	bx
	call	LARGEST_FREE_ROUNDED
	mov	ax, cx
	mov	bx, dx
	sub	bx, 2000h
	sbb	ax, 0
	jge	@@1
	xor	cx, cx
	xor	dx, dx
	jmp	@@2
@@1:	mov	cx, ax
	mov	dx, bx
@@2:	pop	bx
	pop	ax
	ret

; ALLOC_LINEAR_ROUNDED: linear memory of AX:BX bytes allocated (ALLOCATE_LINEAR), the size rounded
; up to a paragraph, or to a 4K page when it is 1 MB or more: AX 0 and the address in CX:DX, or
; AX 8 when the rounding overflows or there is not enough memory. A size of 0 returns AX 0 with
; CX:DX unchanged.
ALLOC_LINEAR_ROUNDED:	push	es
	mov	es, word ptr cs:SEL_COMM_AREA
	cmp	ax, 0
	jne	@@1
	cmp	bx, 0
	jne	@@1
	xor	ax, ax
	jmp	@@6
@@1:	add	bx, 0Fh
	adc	ax, 0
	jae	@@3
@@2:	mov	ax, 8
	jmp	@@6
@@3:	and	bx, -10h
	test	ax, 0FFF0h
	je	@@4
	add	bx, 0FFFh
	adc	ax, 0
	jb	@@2
	and	bx, 0F000h
@@4:	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	call	@@8
	jae	@@5
	jmp	@@2
@@5:	mov	ax, cx
	mov	bx, dx
	push	cx
	mov	cl, 4
	call	SHL_32_B
	pop	cx
	mov	cx, ax
	mov	dx, bx
	xor	ax, ax
@@6:	pop	es
	ret
; the routine at (*1) (no label, not called in this file): BX on entry: the number of 4K pages
; wanted (inferred from the shift by 0Ch)
APG_PAGES	equ	-2
APG_DOS_BLOCK	equ	-6	; the DOS block pointer on entry (dword), put back when ALLOC_LINEAR_ROUNDED fails
	push	bp	; (*1)
	mov	bp, sp
	sub	sp, 6
	mov	word ptr [bp+APG_PAGES], bx
	call	GET_DOS_BLOCK
	mov	word ptr [bp+APG_DOS_BLOCK], bx
	mov	word ptr [bp+APG_DOS_BLOCK+2], ax
	add	bx, 1
	adc	ax, 0
	or	bx, 0FFh
	call	SET_DOS_BLOCK
	mov	bx, word ptr [bp+APG_PAGES]
	mov	al, 0Ch
	call	SHL_32
	call	ALLOC_LINEAR_ROUNDED
	cmp	ax, 0
	je	@@7
	mov	bx, word ptr [bp+APG_DOS_BLOCK]
	mov	ax, word ptr [bp+APG_DOS_BLOCK+2]
	call	SET_DOS_BLOCK
@@7:	mov	sp, bp
	pop	bp
	ret
; @@8 (ALLOCATE_LINEAR for AX:BX paragraphs, CX:DX the result in paragraphs): AX:BX on entry: the
; paragraphs wanted (dword), given back in AX:BX
APL_PARAS	equ	-8
@@8:	push	bp
	mov	bp, sp
	sub	sp, 8
	mov	word ptr [bp+APL_PARAS], bx
	mov	word ptr [bp+APL_PARAS+2], ax
	push	cx
	mov	cl, 4
	call	SHL_32_B
	pop	cx
	call	ALLOCATE_LINEAR
	jb	@@9
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	mov	cx, ax
	mov	dx, bx
@@9:	mov	bx, word ptr [bp+APL_PARAS]
	mov	ax, word ptr [bp+APL_PARAS+2]
	mov	sp, bp
	pop	bp
	ret
	push	dx
	mov	dx, offset MSG_FREE_BYTES
	call	PRINT_DOLLAR
	pop	dx
	int	3
	ret

MGR_WINDOW	equ	-4	; the memory window's base on entry (dword), put back
; CLEAR_LINEAR: CX bytes at the linear address AX:BX cleared through the memory window, whose base
; is put back.
CLEAR_LINEAR:	push	ax
	push	bx
	push	es
	push	ds
	push	di
	push	cx
	push	bp
	mov	bp, sp
	sub	sp, 4
	push	ax
	push	bx
	mov	ds, word ptr cs:SEL_GDT_ALIAS
	mov	bx, word ptr ds:[GDT_WINDOW_BASE_LO]
	mov	al, byte ptr ds:[GDT_WINDOW_BASE_MID]
	mov	ah, byte ptr ds:[GDT_WINDOW_BASE_HI]
	mov	word ptr [bp+MGR_WINDOW], bx
	mov	word ptr [bp+MGR_WINDOW+2], ax
	pop	bx
	pop	ax
	mov	word ptr ds:[GDT_WINDOW_BASE_LO], bx
	mov	byte ptr ds:[GDT_WINDOW_BASE_MID], al
	mov	byte ptr ds:[GDT_WINDOW_BASE_HI], ah
	mov	es, word ptr cs:SEL_WINDOW
	xor	di, di
	xor	ax, ax
	call	FILL_BYTES
	mov	bx, word ptr [bp+MGR_WINDOW]
	mov	ax, word ptr [bp+MGR_WINDOW+2]
	mov	word ptr ds:[GDT_WINDOW_BASE_LO], bx
	mov	byte ptr ds:[GDT_WINDOW_BASE_MID], al
	mov	byte ptr ds:[GDT_WINDOW_BASE_HI], ah
	mov	sp, bp
	pop	bp
	pop	cx
	pop	di
	pop	ds
	pop	es
	pop	bx
	pop	ax
	ret

; ALLOC_MAPPED: AX:BX bytes allocated (ALLOC_LINEAR_ROUNDED) and the BX bytes asked for cleared
; (CLEAR_LINEAR): AX 0 and the linear address in CX:DX, or the allocation's error in AX. 64K or more
; (AX nonzero) prints MSG_ZERO_64K and aborts (trace TM_CANNOT_CONTINUE, ABORT_TO_KERNEL), or with
; tracing on breaks (int 3) and goes on. ALLOC_TSS, ALLOC_TASK_LDT, INT21_E8 and INT21_4B_RUN_CHILD
; allocate with it.
ALLOC_MAPPED:	cmp	ax, 0
	je	@@2
	push	cx
	push	dx
	mov	dx, offset MSG_ZERO_64K
	call	PRINT_DOLLAR
	pop	dx
	push	dx
	mov	dx, offset MSG_ZERO_64K_END
	call	PRINT_DOLLAR
	pop	dx
	pop	cx
	call	TRACE_ENABLED
	jb	@@1
	TRACE	TM_CANNOT_CONTINUE
	jmp	ABORT_TO_KERNEL
@@1:	int	3
@@2:	push	bx
	call	ALLOC_LINEAR_ROUNDED
	pop	bx
	cmp	ax, 0
	jne	@@3
	mov	ax, cx
	mov	cx, bx
	mov	bx, dx
	call	CLEAR_LINEAR
	mov	cx, ax
	mov	dx, bx
	xor	ax, ax
@@3:	ret

; GET_DOS_BLOCK, SET_DOS_BLOCK: the communication area's DOS block pointer (+15Fh) read, or set.
GET_DOS_BLOCK:	push	es
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	bx, word ptr es:[COMM_DOS_BLOCK]
	mov	ax, word ptr es:[COMM_DOS_BLOCK+2]
	pop	es
	ret
; SET_DOS_BLOCK: the setting half of the pair: COMM_DOS_BLOCK = AX:BX.
SET_DOS_BLOCK:	push	es
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	word ptr es:[COMM_DOS_BLOCK], bx
	mov	word ptr es:[COMM_DOS_BLOCK+2], ax
	pop	es
	ret

; FREE_IF_ANY: FREE_LINEAR of the block at AX:BX when its size, CX:DX, is not zero.
FREE_IF_ANY:	cmp	cx, 0
	jne	@@1
	cmp	dx, 0
	jne	@@1
	ret
@@1:	call	FREE_LINEAR
	ret
	db	6 dup (0)

; REFLECT_IRQ: the interrupt whose vector is at BX (the interrupt number times 4) reflected to real
; mode: request RQ_REFLECT_IRQ, whose driver handler (SERVE_REFLECT_IRQ) calls the vector the driver
; saved before hooking it (SAVED_VECTORS+BX), or the one at 0:BX; unlike REFLECT_INTERRUPT (request
; 0Dh) no registers go or come back.
REFLECT_IRQ:	push	ax
	push	es
	push	di
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	al, PF_REQUEST
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_REFLECT_IRQ
	mov	word ptr es:[di+PK_FUNCTION], bx
	call	SEND_AND_WAIT
	pop	di
	pop	es
	pop	ax
	ret

; SWITCH_TO_DRIVER: no interrupt: control handed to the driver (real mode) until it switches back:
; the registers and the kernel's stack saved, an iret frame to DRIVER_SWITCH_RETURN pushed, the far
; jump DRIVER_SWITCH_JUMP taken (at start-up, by QUEUE_FOR_BASE, and from STOP_PROGRAM).
SWITCH_TO_DRIVER:	cli
	pushf
	push	ds
	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	bp
	push	word ptr es:[COMM_KERNEL_SS]
	push	word ptr es:[COMM_KERNEL_SP]
	push	es
	pushf
	push	cs
	push	offset DRIVER_SWITCH_RETURN
	mov	word ptr es:[COMM_KERNEL_SS], ss
	mov	word ptr es:[COMM_KERNEL_SP], sp
; DRIVER_SWITCH_JUMP: the far jump to the driver's protected-mode return path (its offset patched
; from COMM_DRIVER_PM_ENTRY).
DRIVER_SWITCH_JUMP	equ	$
	jmp	far ptr DRIVER_PM_ENTRY
; DRIVER_SWITCH_RETURN: where the driver's iret comes back after the real-mode call: the kernel's
; stack restored.
DRIVER_SWITCH_RETURN	equ	$
	pop	es
	pop	word ptr es:[COMM_KERNEL_SP]
	pop	word ptr es:[COMM_KERNEL_SS]
	cmp	byte ptr es:[COMM_PROTECTED_READY], 0
	je	@@1
	mov	bx, word ptr es:[COMM_SAVED_TR]
	push	cx
	mov	cx, bx
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	al, byte ptr [si+D_ACCESS]
	and	al, 0FDh
	mov	byte ptr [si+D_ACCESS], al
	ltr	bx
	lldt	word ptr es:[COMM_SAVED_LDTR]
@@1:	pop	bp
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	ds
	pop	ax
	and	ax, 0FDFFh
	push	ax
	popf
	ret
; KERNEL_REENTRY: where the driver comes back into the kernel (KERNEL_SELECTORS+14, the driver's
; COMM_KERNEL_ENTRY): its stack restored and an iret.
KERNEL_REENTRY	equ	$	; (an equate: a label would end the routine's @@ scope)
	db	90h	; (*1)
	mov	ax, 10h
	mov	ds, ax
	mov	es, ax
	mov	ax, word ptr es:[COMM_PM_MSW]
	smsw	bx
	and	ax, 6
	and	bx, -7
	or	bx, ax
	lmsw	bx
	mov	ss, word ptr es:[COMM_KERNEL_SS]
	mov	sp, word ptr es:[COMM_KERNEL_SP]
	pushf
	pop	ax
	and	ax, 0BFFFh
	push	ax
	popf
	iret

; SET_DRIVER_JUMP: COMM_DRIVER_PM_ENTRY patched into DRIVER_SWITCH_JUMP's offset.
SET_DRIVER_JUMP:	push	ds
	push	ax
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	ax, word ptr es:[COMM_DRIVER_PM_ENTRY]
	mov	word ptr ds:[DRIVER_SWITCH_JUMP+1], ax
	pop	ax
	pop	ds
	ret
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
VIDEO_INT_NUMBER	db	0	; the video interrupt being served (10h or 42h)
; VIDEO_FUNCTION_TABLE: INT 10h's handler for each function (AH) below 1Bh, called from
; INT10_VIDEO_HANDLER; the byte before it is VIDEO_INT_NUMBER.
VIDEO_FUNCTION_TABLE	dw	offset VIDEO_INT_NO_RESULT
	dw	offset VIDEO_INT_NO_RESULT
	dw	offset VIDEO_INT_NO_RESULT
	dw	offset REFLECT_VIDEO_INT
	dw	offset REFLECT_VIDEO_INT
	dw	offset VIDEO_INT_NO_RESULT
	dw	offset VIDEO_INT_NO_RESULT
	dw	offset VIDEO_INT_NO_RESULT
	dw	offset REFLECT_VIDEO_INT
	dw	offset VIDEO_INT_NO_RESULT
	dw	offset VIDEO_INT_NO_RESULT
	dw	offset VIDEO_INT_NO_RESULT
	dw	offset VIDEO_INT_NO_RESULT
	dw	offset REFLECT_VIDEO_INT
	dw	offset VIDEO_INT_NO_RESULT
	dw	offset REFLECT_VIDEO_INT
	dw	offset VIDEO_FN10_PALETTE
	dw	offset INT10_FONT_FUNCTIONS
	dw	offset VIDEO_FUNC_12_HANDLER
	dw	offset INT10_WRITE_STRING
	dw	offset INT10_BAD_FUNCTION
	dw	offset INT10_BAD_FUNCTION
	dw	offset INT10_BAD_FUNCTION
	dw	offset INT10_BAD_FUNCTION
	dw	offset INT10_BAD_FUNCTION
	dw	offset INT10_BAD_FUNCTION
	dw	offset REFLECT_VIDEO_INT
; INT42_VIDEO_HANDLER: Protected mode handler for INT 42h, the relocated video BIOS. It saves
; registers, records 42h as the interrupt number in VIDEO_INT_NUMBER, and joins the INT 10h
; dispatcher at VIDEO_DISPATCH_COMMON.
INT42_VIDEO_HANDLER:	push	dx
	push	cx
	push	bx
	push	ax
	push	es
	push	bp
	mov	bp, sp
	mov	es, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	byte ptr es:[VIDEO_INT_NUMBER], 42h
	jmp	VIDEO_DISPATCH_COMMON
; INT10_VIDEO_HANDLER: Protected mode INT 10h handler. Records 10h as the current interrupt
; (VIDEO_INT_NUMBER) and dispatches on AH through VIDEO_FUNCTION_TABLE, ignoring AH 30h, 70h, F0h
; and FEh and up and failing AH 1Bh and up (VIDEO_CALL_UNSUPPORTED). On return (VIDEO_INT_EXIT),
; when the caller's IOPL is not 3 and its CS is not ring 0, it traces S and O and breaks to the
; debugger.
INT10_VIDEO_HANDLER:	push	dx
	push	cx
	push	bx
	push	ax
	push	es
	push	bp
	mov	bp, sp
	mov	es, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	byte ptr es:[VIDEO_INT_NUMBER], 10h
; VIDEO_DISPATCH_COMMON: where INT42_VIDEO_HANDLER joins INT 10h's dispatch, with the
; interrupt number already stored in VIDEO_INT_NUMBER.
VIDEO_DISPATCH_COMMON:	mov	es, word ptr cs:SEL_COMM_AREA
	cmp	ah, 30h
	jne	@@1
	jmp	VIDEO_INT_EXIT
@@1:	cmp	ah, -2
	jb	@@2
	jmp	VIDEO_INT_EXIT
@@2:	cmp	ah, 70h
	jne	@@3
	jmp	VIDEO_INT_EXIT
@@3:	cmp	ah, -10h
	jne	@@4
	jmp	VIDEO_INT_EXIT
@@4:	mov	bl, ah
	xor	bh, bh
	shl	bx, 1
	cmp	bx, 36h
	jl	@@5
	call	VIDEO_CALL_UNSUPPORTED
@@5:	call	word ptr cs:[bx+VIDEO_FUNCTION_TABLE]
; VIDEO_INT_EXIT: the common exit of the video handlers (INT 10h, 42h and VIDEO_CALL_UNSUPPORTED):
; the registers popped; when the caller's IOPL is not 3 and its CS is not ring 0, trace S (CS) and
; O (IP) and int 3; then iret.
VIDEO_INT_EXIT:	pop	bp
	pop	es
	pop	ax
	pop	bx
	pop	cx
	pop	dx
	push	bp
	mov	bp, sp
	push	ax
	mov	ax, word ptr [bp+IRET_FLAGS]
	and	ax, 7000h
	cmp	ax, 3000h
	je	@@1
	mov	ax, word ptr [bp+IRET_CS]
	test	ax, 3
	je	@@1
	push	cx
	mov	cx, ax
	push	ax
	mov	al, 53h
	mov	ah, 1
	call	TRACE_CHAR
	pop	ax
	mov	cx, word ptr [bp+IRET_IP]
	push	ax
	mov	al, 4Fh
	mov	ah, 1
	call	TRACE_CHAR
	pop	ax
	pop	cx
	pop	ax
	pop	bp
	int	3
@@1:	pop	ax
	pop	bp
	iret
; INT10_BAD_FUNCTION: Jump table entry for unsupported INT 10h functions 14h to 19h. Drops the
; dispatch return address, then falls into VIDEO_CALL_UNSUPPORTED, which drops a return address
; of its own: a bug, as it then pops the frame's BP and VIDEO_INT_EXIT pops every register one
; place off (ES gets the caller's AX).
INT10_BAD_FUNCTION:	pop	ax
; VIDEO_CALL_UNSUPPORTED: Fails a video interrupt call that the kernel cannot pass on. With
; KD_DOS_ERROR_RETURN clear it sends trace TM_UNSUPPORTED_SERVICE_AT (10h, AX and the caller's
; CS:IP) and sets the trap flag in the caller's flags, so the single step trap stops the program
; after the iret. It always sets carry in the caller's flags, drops one return address (the
; dispatcher's, or its caller's when jumped to) and leaves through VIDEO_INT_EXIT. DS is left as
; SEL_KERNEL_DATA (a bug: the frame has no DS to give back).
VIDEO_CALL_UNSUPPORTED:	mov	ds, word ptr cs:SEL_KERNEL_DATA
	cmp	byte ptr ds:[KD_DOS_ERROR_RETURN], 0
	jne	@@1
	push	10h
	push	word ptr [bp+VF_AX]
	push	word ptr [bp+VF_CS]
	push	word ptr [bp+VF_IP]
	TRACE	TM_UNSUPPORTED_SERVICE_AT, 8
	or	word ptr [bp+VF_FLAGS], 100h
@@1:	or	word ptr [bp+VF_FLAGS], 1
	pop	ax
	jmp	short VIDEO_INT_EXIT
; REFLECT_VIDEO_INT: Passes a video BIOS call (INT 10h or 42h, number in VIDEO_INT_NUMBER) to the
; base as request RQ_INTERRUPT with the caller's AX, BX, CX, DX and flags, then copies the returned
; registers and flags back into the frame.
REFLECT_VIDEO_INT:	push	di
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_INTERRUPT
	mov	al, byte ptr cs:[VIDEO_INT_NUMBER]
	mov	word ptr es:[di+PK_FUNCTION], ax
	mov	ax, word ptr [bp+VF_AX]
	mov	word ptr es:[di+PK_AX], ax
	mov	ax, word ptr [bp+VF_BX]
	mov	word ptr es:[di+PK_BX], ax
	mov	ax, word ptr [bp+VF_CX]
	mov	word ptr es:[di+PK_CX], ax
	mov	ax, word ptr [bp+VF_DX]
	mov	word ptr es:[di+PK_DX], ax
	mov	ax, word ptr [bp+VF_FLAGS]
	mov	word ptr es:[di+PK_REG_FLAGS], ax
	call	SEND_AND_WAIT
	mov	ax, word ptr es:[di+PK_AX]
	mov	word ptr [bp+VF_AX], ax
	mov	ax, word ptr es:[di+PK_BX]
	mov	word ptr [bp+VF_BX], ax
	mov	ax, word ptr es:[di+PK_CX]
	mov	word ptr [bp+VF_CX], ax
	mov	ax, word ptr es:[di+PK_DX]
	mov	word ptr [bp+VF_DX], ax
	mov	al, byte ptr es:[di+PK_REG_FLAGS]
	mov	byte ptr [bp+VF_FLAGS], al
	call	RELEASE_PACKET
	pop	di
	ret
; VIDEO_FONT_INFO_UNSUPPORTED: INT 10h function 11h subfunction 30h (get font information) is not
; supported. Sends trace TM_TABLE_NOT_MAPPED, drops its return address and fails the call through
; the bad function path VIDEO_CALL_UNSUPPORTED, which sets carry in the frame.
VIDEO_FONT_INFO_UNSUPPORTED:	TRACE	TM_TABLE_NOT_MAPPED
	pop	ax
	jmp	near ptr VIDEO_CALL_UNSUPPORTED
; VIDEO_INT_NO_RESULT: Video BIOS function handler for calls that return nothing. Sends a kind 1
; request RQ_INTERRUPT_ONLY carrying the interrupt number and the caller's AX, BX, CX, DX and flags
; to the base and waits for it (SEND_AND_WAIT), but copies no registers back.
VIDEO_INT_NO_RESULT:	push	di
	mov	al, PF_REQUEST
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_INTERRUPT_ONLY
	mov	al, byte ptr cs:[VIDEO_INT_NUMBER]
	mov	word ptr es:[di+PK_FUNCTION], ax
	mov	ax, word ptr [bp+VF_AX]
	mov	word ptr es:[di+PK_AX], ax
	mov	ax, word ptr [bp+VF_BX]
	mov	word ptr es:[di+PK_BX], ax
	mov	ax, word ptr [bp+VF_CX]
	mov	word ptr es:[di+PK_CX], ax
	mov	ax, word ptr [bp+VF_DX]
	mov	word ptr es:[di+PK_DX], ax
	mov	ax, word ptr [bp+VF_FLAGS]
	mov	word ptr es:[di+PK_REG_FLAGS], ax
	call	SEND_AND_WAIT
	pop	di
	ret
; INT10_WRITE_STRING: Video BIOS function 13h (write string) for INT 10h and INT 42h. Builds a
; 1Eh packet with the caller's registers, copies the string from the caller's ES:BP into the
; packet buffer (doubled length when AL bit 1 asks for attribute pairs) and sends it to the
; base.
INT10_WRITE_STRING:	push	ds
	push	si
	push	di
	mov	al, PF_REQUEST
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_WRITE_STRING
	mov	al, byte ptr cs:[VIDEO_INT_NUMBER]
	mov	word ptr es:[di+PK_FUNCTION], ax
	mov	ax, word ptr [bp+VF_FLAGS]
	mov	word ptr es:[di+PK_REG_FLAGS], ax
	mov	ax, word ptr [bp+VF_AX]
	mov	word ptr es:[di+PK_AX], ax
	mov	bx, word ptr [bp+VF_BX]
	mov	word ptr es:[di+PK_BX], bx
	mov	cx, word ptr [bp+VF_CX]
	mov	word ptr es:[di+PK_CX], cx
	mov	dx, word ptr [bp+VF_DX]
	mov	word ptr es:[di+PK_DX], dx
	test	ax, 2
	je	@@1
	shl	cx, 1
@@1:	push	di
	call	ATTACH_BUFFER
	mov	di, si
	mov	si, word ptr [bp+VF_BP]
	mov	ds, word ptr [bp+VF_ES]
	mov	si, word ptr [bp+VF_BP]
	call	COPY_BYTES
	pop	di
	call	SEND_AND_WAIT
	pop	di
	pop	si
	pop	ds
	ret
; VIDEO_FN10_PALETTE: Handles video function AH=10h, selected by the subfunction in the caller's
; AL. 00h, 01h, 03h, 10h, 13h and 1Bh go to the base with no result (VIDEO_INT_NO_RESULT); 07h,
; 08h, 15h and 1Ah are reflected with their results (REFLECT_VIDEO_INT); 02h and 12h (set all 17
; palette registers, set a block of CX times 3 DAC bytes) copy the table from ES:DX through a
; buffer (INT10_PASS_BUFFER); the reads 09h and 17h end the program (INT10_READ_PALETTE_ABORT).
; Other subfunctions go to VIDEO_CALL_UNSUPPORTED.
VIDEO_FN10_PALETTE:	mov	al, byte ptr [bp+VF_AX]
	cmp	al, 0
	jb	@@1
	cmp	al, 1
	ja	@@1
	call	VIDEO_INT_NO_RESULT
	jmp	near ptr @@13
@@1:	cmp	al, 2
	jne	@@2
	xor	cx, cx
	mov	cx, 11h
	call	INT10_PASS_BUFFER
	jmp	near ptr @@13
@@2:	cmp	al, 3
	jne	@@3
	call	VIDEO_INT_NO_RESULT
	jmp	@@13
@@3:	cmp	al, 7
	jb	@@4
	cmp	al, 8
	ja	@@4
	call	REFLECT_VIDEO_INT
	jmp	@@13
@@4:	cmp	al, 9
	jne	@@5
	xor	cx, cx
	mov	cx, 11h
	call	INT10_READ_PALETTE_ABORT
	jmp	@@13
@@5:	cmp	al, 10h
	jne	@@6
	call	VIDEO_INT_NO_RESULT
	jmp	@@13
@@6:	cmp	al, 12h
	jne	@@7
	xor	cx, cx
	mov	cx, word ptr [bp+VF_CX]
	mov	ax, cx
	shl	cx, 1
	add	cx, ax
	call	INT10_PASS_BUFFER
	jmp	@@13
@@7:	cmp	al, 13h
	jne	@@8
	call	VIDEO_INT_NO_RESULT
	jmp	@@13
@@8:	cmp	al, 15h
	jne	@@9
	call	REFLECT_VIDEO_INT
	jmp	@@13
@@9:	cmp	al, 17h
	jne	@@10
	xor	cx, cx
	mov	cx, word ptr [bp+VF_CX]
	mov	ax, cx
	shl	cx, 1
	add	cx, ax
	call	INT10_READ_PALETTE_ABORT
	jmp	@@13
@@10:	cmp	al, 1Ah
	jne	@@11
	call	REFLECT_VIDEO_INT
	jmp	@@13
@@11:	cmp	al, 1Bh
	jne	@@12
	call	VIDEO_INT_NO_RESULT
	jmp	@@13
@@12:	jmp	near ptr VIDEO_CALL_UNSUPPORTED
@@13:	ret
; INT10_PASS_BUFFER: Passes a video BIOS call that takes a table to the base: copies CX bytes from
; the caller's ES:DX into a packet buffer and sends request RQ_INTERRUPT_BUFFER with the interrupt
; number and the caller's AX, BX and CX. Used for INT 10h AX 1002h and 1012h (palette and DAC
; loads).
INT10_PASS_BUFFER:	push	ds
	push	es
	push	si
	push	di
	mov	ds, word ptr [bp+VF_ES]
	mov	si, word ptr [bp+VF_DX]
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	al, PF_REQUEST
	call	GET_PACKET
	push	di
	push	si
	call	ATTACH_BUFFER
	mov	di, si
	pop	si
	call	COPY_BYTES
	pop	di
	mov	word ptr es:[di+PK_REQUEST], RQ_INTERRUPT_BUFFER
	mov	al, byte ptr cs:[VIDEO_INT_NUMBER]
	mov	word ptr es:[di+PK_FUNCTION], ax
	mov	ax, word ptr [bp+VF_AX]
	mov	word ptr es:[di+PK_AX], ax
	mov	bx, word ptr [bp+VF_BX]
	mov	word ptr es:[di+PK_BX], bx
	mov	cx, word ptr [bp+VF_CX]
	mov	word ptr es:[di+PK_CX], cx
	call	SEND_AND_WAIT
	pop	di
	pop	si
	pop	es
	pop	ds
	ret
; INT10_READ_PALETTE_ABORT: INT 10h AH=10h read palette subfunctions 09h and 17h, CX bytes long.
; Prints two messages and exits to DOS with code 1; the code after the exit, which would send
; request RQ_INTERRUPT_BUFFER and copy the answer to ES:DX, is never reached.
INT10_READ_PALETTE_ABORT:	call	EMPTY_ERROR_HOOK
	push	cx
	push	dx
	mov	dx, offset MSG_HVID386
	call	PRINT_DOLLAR
	pop	dx
	push	dx
	mov	dx, offset MSG_HVID386_END
	call	PRINT_DOLLAR
	pop	dx
	pop	cx
	mov	al, 1
	mov	ah, 4Ch
	call	DOS_INT21
	push	ds
	push	es
	push	si
	push	di
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	call	ATTACH_BUFFER
	mov	word ptr es:[di+PK_REQUEST], RQ_INTERRUPT_BUFFER
	mov	al, byte ptr cs:[VIDEO_INT_NUMBER]
	mov	word ptr es:[di+PK_FUNCTION], ax
	mov	ax, word ptr [bp+VF_AX]
	mov	word ptr es:[di+PK_AX], ax
	mov	bx, word ptr [bp+VF_BX]
	mov	word ptr es:[di+PK_BX], bx
	mov	cx, word ptr [bp+VF_CX]
	mov	word ptr es:[di+PK_CX], cx
	call	SEND_AND_WAIT
	push	di
	mov	es, word ptr [bp+VF_ES]
	mov	di, word ptr [bp+VF_DX]
	mov	ds, word ptr cs:SEL_COMM_AREA
	call	COPY_BYTES
	mov	es, word ptr cs:SEL_COMM_AREA
	pop	di
	call	RELEASE_PACKET
	pop	di
	pop	si
	pop	es
	pop	ds
	ret
; INT10_FONT_FUNCTIONS: Handles INT 10h AH=11h, the character generator calls. It passes
; subfunctions 1 to 4, 11h to 12h, 14h and 22h to 24h to the base. Subfunction 30h and anything
; else is refused as unsupported.
INT10_FONT_FUNCTIONS:	mov	al, byte ptr [bp+VF_AX]
	cmp	al, 1
	jb	@@1
	cmp	al, 4
	ja	@@1
	call	VIDEO_INT_NO_RESULT
	jmp	@@7
@@1:	cmp	al, 11h
	jb	@@2
	cmp	al, 12h
	ja	@@2
	call	VIDEO_INT_NO_RESULT
	jmp	@@7
@@2:	cmp	al, 14h
	jne	@@3
	call	VIDEO_INT_NO_RESULT
	jmp	@@7
@@3:	cmp	al, 22h
	jb	@@4
	cmp	al, 24h
	ja	@@4
	call	VIDEO_INT_NO_RESULT
	jmp	@@7
@@4:	cmp	al, 30h
	jne	@@6
	call	VIDEO_FONT_INFO_UNSUPPORTED
	jb	@@5
	mov	dx, word ptr [bp+VF_DX]
	cmp	dl, 0
	je	@@5
	TRACE	TM_TABLE_NOT_MAPPED
	jmp	near ptr VIDEO_CALL_UNSUPPORTED
@@5:	jmp	@@7
@@6:	jmp	near ptr VIDEO_CALL_UNSUPPORTED
@@7:	ret
; VIDEO_FUNC_12_HANDLER: INT 10h AH=12h (alternate select). Subfunction BL=35h (display switch,
; which needs a real mode buffer) is refused as unsupported; every other subfunction is
; reflected to real mode.
VIDEO_FUNC_12_HANDLER:	mov	bx, word ptr [bp+VF_BX]
	cmp	bl, 35h
	jne	@@1
	jmp	near ptr VIDEO_CALL_UNSUPPORTED
	db	0EBh, 4, 90h	; (not reached: a jump to the ret at 6127h)
@@1:	call	REFLECT_VIDEO_INT
	ret
	db	0, 0, 0, 0, 0, 0, 0, 0
; INT07_FPU_SWITCH_HANDLER: Interrupt 07h (coprocessor not available) handler, after CLTS. With
; the EM bit set it reflects to the task's own INT 7 handler (TASK_INT7_SEL:OFF, its emulator).
; Otherwise, when there is a coprocessor (COMM_FPU_SWITCHING) and another task owns it, it saves
; the owner's state with FNSAVE (which also reinitializes it), restores the current task's state
; with FRSTOR if it has one (TASK_FLAGS bit 0) or else just sets that bit, and records the
; current task as owner (COMM_FPU_OWNER).
INT07_FPU_SWITCH_HANDLER:	push	bp
	mov	bp, sp
	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	push	es
	add	bp, 2
	clts
	smsw	ax
	test	ax, 4
	je	@@1
	call	TASK_DATA
	mov	cx, word ptr ds:[TASK_INT7_SEL]
	mov	dx, word ptr ds:[TASK_INT7_OFF]
	call	REFLECT_TO_TASK_HANDLER
	jmp	@@7
@@1:	mov	es, word ptr cs:SEL_COMM_AREA
	cmp	word ptr es:[COMM_FPU_SWITCHING], 0
	jne	@@2
	jmp	@@7
@@2:	str	bx
	mov	ax, word ptr es:[COMM_FPU_OWNER]
	cmp	ax, bx
	jne	@@3
	jmp	@@7
@@3:	cmp	ax, 0
	je	@@4
	call	TASK_DATA_OF
	mov	word ptr es:[COMM_FPU_OWNER], 0
	fnsave	ds:[TASK_FPU_STATE]
@@4:	push	ds
	call	TASK_DATA
	mov	ax, word ptr ds:[TASK_FLAGS]
	test	ax, 1
	je	@@5
	wait
	frstor	ds:[TASK_FPU_STATE]
	jmp	@@6
@@5:	or	ax, 1
	mov	word ptr ds:[TASK_FLAGS], ax
@@6:	pop	ds
	mov	word ptr es:[COMM_FPU_OWNER], bx
@@7:	pop	es
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	pop	bp
	iret

; DETECT_FPU: the coprocessor detected at start: the MSW's EM bit cleared, FNINIT, and FNSTSW and
; FNSTCW checked; COMM_FPU_SWITCHING (189h) = 0 for none, 11Fh (287) when +infinity and
; -infinity compare equal (an 8087 or 80287), 183h (387) when they do not.
DETECT_FPU:	push	es
	push	ds
	mov	es, word ptr cs:SEL_COMM_AREA
	push	es
	pop	ds
	smsw	ax
	and	ax, 0FFFBh
	lmsw	ax
	fninit
	mov	si, 189h
	mov	word ptr [si], 5A5Ah
	fnstsw	word ptr [si]
	cmp	byte ptr [si], 0
	jne	@@1
	fnstcw	word ptr [si]
	mov	ax, word ptr [si]
	and	ax, 103Fh
	cmp	ax, 3Fh
	je	@@2
@@1:	mov	word ptr [si], 0
	jmp	@@4
@@2:	fld1
	fldz
	fdivp	st(1)
	fld	st(0)
	fchs
	fcompp
	wait
	fnstsw	word ptr [si]
	mov	ax, word ptr [si]
	sahf
	jne	@@3
	mov	word ptr [si], 11Fh
	jmp	@@4
@@3:	mov	word ptr [si], 183h
@@4:	pop	ds
	pop	es
	ret
	db	9 dup (0)
; EXCEPTION_02_HANDLER: IDT handler for interrupt 02h. At the task's base stack it reflects
; interrupt 02h (NMI) to real mode (REFLECT_IRQ_IRET, BX 8). Otherwise it saves the task state,
; stores exit reason 102h and ends the program.
EXCEPTION_02_HANDLER	equ	$	; (an equate: a label would end the routine's @@ scope)
	cld
	push	ds
	call	TASK_DATA
	cmp	sp, word ptr ds:[TASK_BASE_SP]
	pop	ds
	jne	@@5
	push	bx
	mov	bx, 8
	jmp	REFLECT_IRQ_IRET
@@5:	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 102h
	jmp	STOP_PROGRAM
TIMER_TICK_FLAG	db	0	; cleared by INT1C_TIMER_TICK

; SAVE_TASK_STATE (BP = SP, its return address at 0): the error code, or the AX a handler pushed in
; its place
STS_ERROR_CODE	equ	2
STS_IP	equ	4	; the interrupted IP
STS_CS	equ	6	; the interrupted CS
STS_FLAGS	equ	8	; the interrupted flags
STS_SP	equ	0Ah	; the interrupted SP (only when the CS was not ring 0)
STS_SS	equ	0Ch	; the interrupted SS (likewise)
; SAVE_TASK_STATE: the current task's registers saved in its data segment (T_AX to T_SS, from the
; interrupt frame after the one word its caller pushed: STS_*); its TSS put in COMM_CLIENT_TSS, its
; coprocessor state saved (and COMM_FPU_OWNER cleared) if it owns the coprocessor, and the pushed
; word put in COMM_TRAP_CODE. It returns with ES the communication area and DS the task's data.
SAVE_TASK_STATE:	push	ds
	push	es
	push	bx
	mov	es, word ptr cs:SEL_COMM_AREA
	call	NOP_ROUTINE
	str	word ptr es:[COMM_CLIENT_TSS]
	pop	bx
	call	TASK_DATA
	mov	word ptr ds:[T_AX], ax
	mov	word ptr ds:[T_BX], bx
	mov	word ptr ds:[T_CX], cx
	mov	word ptr ds:[T_DX], dx
	mov	word ptr ds:[T_DI], di
	mov	word ptr ds:[T_SI], si
	mov	word ptr ds:[T_BP], bp
	pop	ax
	mov	word ptr ds:[T_ES], ax
	pop	ax
	mov	word ptr ds:[T_DS], ax
	mov	bp, sp
	mov	ax, word ptr [bp+STS_IP]
	mov	word ptr ds:[T_IP], ax
	mov	ax, word ptr [bp+STS_FLAGS]
	mov	word ptr ds:[T_FLAGS], ax
	mov	ax, word ptr [bp+STS_CS]
	mov	word ptr ds:[T_CS], ax
	and	ax, 3
	jne	@@1
	mov	ax, bp
	add	ax, STS_SP
	mov	word ptr ds:[T_SP], ax
	mov	ax, ss
	mov	word ptr ds:[T_SS], ax
	jmp	@@2
@@1:	mov	ax, word ptr [bp+STS_SP]
	mov	word ptr ds:[T_SP], ax
	mov	ax, word ptr [bp+STS_SS]
	mov	word ptr ds:[T_SS], ax
@@2:	str	ax
	cmp	ax, word ptr es:[COMM_FPU_OWNER]
	jne	@@3
	fnsave	dword ptr ds:[TASK_FPU_STATE]
	mov	word ptr es:[COMM_FPU_OWNER], 0
@@3:	mov	ax, word ptr [bp+STS_ERROR_CODE]
	mov	word ptr es:[COMM_TRAP_CODE], ax
	call	@@4
	call	@@5
	ret
@@4:	ret
@@5:	ret
@@6:	ret	; (a third, not reached)
; INT00_DIVIDE_ERROR: IDT handler for interrupt 00h, the divide error. Saves the task state,
; records exit reason 100h and ends the program (STOP_PROGRAM).
INT00_DIVIDE_ERROR:	push	ax
	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 100h
	jmp	near ptr STOP_PROGRAM
; EXCEPTION_01_HANDLER: IDT handler for interrupt 01h, the debug or single step trap. It saves
; the task state, stores fault code 101h at [7Dh] in the comm area, and joins the common fault
; path STOP_PROGRAM.
EXCEPTION_01_HANDLER:	push	ax
	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 101h
	jmp	near ptr STOP_PROGRAM
; INT1B_BREAK_HANDLER: Handler for interrupt 1Bh (Ctrl-Break). Saves the task's state, records
; exception code 11Bh at [7Dh] of the communication area and goes to the common exception exit.
INT1B_BREAK_HANDLER:	push	ax
	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 11Bh
	jmp	near ptr STOP_PROGRAM
; INT03_BREAKPOINT_HANDLER: IDT handler for interrupt 3. Saves the task state, records exception
; code 103h and leaves through the exception exit.
INT03_BREAKPOINT_HANDLER:	push	ax
	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 103h
	jmp	near ptr STOP_PROGRAM
; INT04_OVERFLOW_FAULT: Handles exception 4, the overflow trap. Saves the task state, records
; fault code 104h and ends the task.
INT04_OVERFLOW_FAULT:	push	ax
	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 104h
	jmp	near ptr STOP_PROGRAM
B5_IP	equ	0Ch	; INT05_BOUND_OR_PRTSC, BP after its six pushes: the interrupted IP
B5_CS	equ	0Eh	; the interrupted CS
; INT05_BOUND_OR_PRTSC: INT 05h handler. Skips prefix bytes at the return address; if the
; instruction is BOUND (62h) it is treated as the bound range fault (code 105h), otherwise INT 05h
; (print screen) is reflected to real mode through request RQ_INTERRUPT. A bug on the BOUND path: AX
; is pushed twice (*1) before SAVE_TASK_STATE, which takes one word, so the saved IP, CS and flags
; are each one word off.
INT05_BOUND_OR_PRTSC:	push	ax
	push	bx
	push	si
	push	es
	push	ds
	push	bp
	mov	bp, sp
	mov	ax, word ptr [bp+B5_CS]
	mov	ds, ax
	mov	si, word ptr [bp+B5_IP]
	cld
@@1:	lodsb
	nop
	call	IS_INSTRUCTION_PREFIX
	je	@@1
	cmp	al, 62h
	je	@@2
	mov	es, word ptr cs:SEL_COMM_AREA
	push	di
	mov	al, PF_REQUEST
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_INTERRUPT
	mov	word ptr es:[di+PK_FUNCTION], 5
	call	SEND_AND_WAIT
	pop	di
	pop	bp
	pop	ds
	pop	es
	pop	si
	pop	bx
	pop	ax
	iret
@@2:	pop	bp
	pop	ds
	pop	es
	pop	si
	pop	bx
	pop	ax
	push	ax	; (*1)
	push	ax
	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 105h
	jmp	near ptr STOP_PROGRAM
; INT06_INVALID_OPCODE_TRAP: Interrupt 06h (invalid opcode) handler. Saves the task state,
; records exception code 106h and goes to the common exception path.
INT06_INVALID_OPCODE_TRAP:	push	ax
	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 106h
	jmp	near ptr STOP_PROGRAM
; EXCEPTION_07_EXIT: the fault path for interrupt 07h (code 107h), like its neighbours; not
; reached, as the IDT sends interrupt 07h to INT07_FPU_SWITCH_HANDLER.
EXCEPTION_07_EXIT:	push	ax
	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 107h
	jmp	near ptr STOP_PROGRAM
; EXCEPTION_08_HANDLER: IDT handler for interrupt 08h. At the task's base stack (no error code:
; IRQ 0, the timer) it reflects interrupt 08h to real mode (REFLECT_IRQ_IRET, BX 20h). Otherwise
; it is the double fault: it saves the task state, stores fault code 108h and ends the task.
EXCEPTION_08_HANDLER:	push	ds
	call	TASK_DATA
	cmp	sp, word ptr ds:[TASK_BASE_SP]
	pop	ds
	jne	@@1
	push	bx
	mov	bx, 20h
	jmp	near ptr REFLECT_IRQ_IRET
@@1:	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 108h
	jmp	near ptr STOP_PROGRAM
; INT09_KEYBOARD_HANDLER: IDT handler for interrupt 09h, the keyboard. On the task's own stack
; (no error code: IRQ 1) it reflects interrupt 09h to real mode (REFLECT_IRQ, BX 24h) and peeks
; at the last key in the BIOS keyboard buffer (the code that would take it out is not reached)
; before returning. Otherwise it saves the task state, records fault code 109h and ends the task.
INT09_KEYBOARD_HANDLER:	push	ds
	call	TASK_DATA
	cmp	sp, word ptr ds:[TASK_BASE_SP]
	pop	ds
	jne	@@4	; (*1)
	push	bx
	mov	bx, 24h
	call	REFLECT_IRQ
	push	ds
	mov	bx, 40h
	mov	ds, bx
	push	ax
	mov	ax, word ptr ds:[BIOS_KBD_HEAD]
	mov	bx, word ptr ds:[BIOS_KBD_TAIL]
	cmp	bx, ax
	je	@@3
	cmp	bx, word ptr ds:[BIOS_KBD_START]
	jne	@@1
	mov	bx, word ptr ds:[BIOS_KBD_END]
@@1:	sub	bx, 2
	mov	ax, word ptr [bx]
	cmp	al, 60h
	jmp	short @@3
; not reached: the BIOS keyboard tail set back (a key taken out), then the exit below
@@2:	mov	word ptr ds:[BIOS_KBD_TAIL], bx
	pop	ax
	pop	ds
	pop	bx
	jmp	short @@4
@@3:	pop	ax
	pop	ds
	pop	bx
	iret
@@4:	push	ax	; the fault path for interrupt 09h (code 109h), from (*1) when SP is not the task's base
	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 109h
	jmp	near ptr STOP_PROGRAM
; INT0A_HANDLER: IDT handler for interrupt 0Ah. If SP equals the task's saved stack top, no
; error code was pushed, so it is treated as hardware IRQ 2 and reflected with BX=28h. Otherwise
; it is an invalid TSS fault: the task state is saved and fault code 10Ah is raised.
INT0A_HANDLER:	push	ds
	call	TASK_DATA
	cmp	sp, word ptr ds:[TASK_BASE_SP]
	pop	ds
	jne	@@1
	push	bx
	mov	bx, 28h
	jmp	near ptr REFLECT_IRQ_IRET
@@1:	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 10Ah
	jmp	near ptr STOP_PROGRAM
; EXCEPTION_0B_HANDLER: Handler for interrupt 0Bh. If the stack is at the task's base (no error
; code, so hardware IRQ 3) it reflects the interrupt through REFLECT_IRQ_IRET with vector offset
; 2Ch. Otherwise it is a segment not present fault: saves the task's state, records code 10Bh
; and goes to the common exception exit.
EXCEPTION_0B_HANDLER:	push	ds
	call	TASK_DATA
	cmp	sp, word ptr ds:[TASK_BASE_SP]
	pop	ds
	jne	@@1
	push	bx
	mov	bx, 2Ch
	jmp	near ptr REFLECT_IRQ_IRET
@@1:	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 10Bh
	jmp	near ptr STOP_PROGRAM
; INT0C_IRQ4_OR_FAULT: IDT handler for interrupt 0Ch. If SP shows no error code was pushed it is
; hardware IRQ 4 and is reflected with BX 30h; otherwise it is a stack fault, saved as exception
; code 10Ch.
INT0C_IRQ4_OR_FAULT:	push	ds
	call	TASK_DATA
	cmp	sp, word ptr ds:[TASK_BASE_SP]
	pop	ds
	jne	@@1
	push	bx
	mov	bx, 30h
	jmp	near ptr REFLECT_IRQ_IRET
@@1:	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 10Ch
	jmp	near ptr STOP_PROGRAM
; INT0E_IRQ6_OR_FAULT: Handles vector 0Eh. If the stack shows a hardware interrupt it reflects
; IRQ 6 to real mode through vector slot 38h. Otherwise it saves the task state, records fault
; code 10Eh and ends the task.
INT0E_IRQ6_OR_FAULT:	push	ds
	call	TASK_DATA
	cmp	sp, word ptr ds:[TASK_BASE_SP]
	pop	ds
	jne	@@1
	push	bx
	mov	bx, 38h
	jmp	near ptr REFLECT_IRQ_IRET
@@1:	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 10Eh
	jmp	near ptr STOP_PROGRAM
; EXCEPTION_0F_EXIT: the fault path for interrupt 0Fh (code 10Fh); not reached (the IDT sends
; interrupt 0Fh to INT_STUBS).
EXCEPTION_0F_EXIT:	push	ax
	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 10Fh
	jmp	near ptr STOP_PROGRAM
; INT40_FAULT_HANDLER: INT 40h handler: saves the task state and ends the task with fault code
; 140h.
INT40_FAULT_HANDLER:	push	0
	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 140h
	jmp	near ptr STOP_PROGRAM
; INT41_EXCEPTION_TRAP: Interrupt 41h handler. Pushes a zero error code, saves the task state,
; records exception code 141h and goes to the common exception path.
INT41_EXCEPTION_TRAP:	push	0
	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 141h
	jmp	near ptr STOP_PROGRAM
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
; INT23_CTRL_BREAK_EXIT: IDT handler for interrupt 23h, Ctrl Break. Ends the program through DOS
; function 4Ch with return code 0.
INT23_CTRL_BREAK_EXIT:	mov	ax, DOS_EXIT*256
	int	21h
; INT21_DISPATCH: Dispatches a protected mode INT 21h call by AH (COMM_CURRENT_INT 21h,
; CRITICAL_ERROR_FLAG cleared). Functions 00h to 94h go through INT21_TABLE, E0h to F6h
; through INT21_EXT_TABLE; anything else is unsupported (INT21_UNSUPPORTED: carry, or a trace
; and the program stopped).
INT21_DISPATCH:	mov	es, word ptr cs:SEL_COMM_AREA
	mov	ax, word ptr [bp+FR_AX]
	mov	byte ptr es:[COMM_CURRENT_INT], 21h
	mov	bl, ah
	xor	bh, bh
	shl	bx, 1
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	byte ptr ds:[CRITICAL_ERROR_FLAG], 0
	cmp	bx, 0
	jb	@@1
	cmp	bx, 128h
	ja	@@1
	mov	ax, word ptr ds:[bx+INT21_TABLE]
	pop	ds
	call	ax
	jmp	@@3
@@1:	cmp	bx, 1C0h
	jb	@@2
	cmp	bx, 1ECh
	ja	@@2
	sub	bx, 1C0h
	mov	bx, word ptr ds:[bx+INT21_EXT_TABLE]
	pop	ds
	call	bx
	jmp	@@3
@@2:	pop	ds
	call	INT21_UNSUPPORTED
; INT21_EF: INT 21h function EFh (from INT21_EXT_TABLE): does nothing (the dispatcher's ret);
; UNUSED_GET_LOAD_ERROR after it may be what it once did (inferred).
INT21_EF	equ	$
@@3:	ret
; UNUSED_GET_LOAD_ERROR: AX = COMM_LOAD_ERROR, with carry when it is not zero, for a REG_FRAME
; caller; not reached (no table points here: INT21_EF is the ret before it).
UNUSED_GET_LOAD_ERROR:	mov	al, byte ptr es:[COMM_LOAD_ERROR]
	xor	ah, ah
	mov	word ptr [bp+FR_AX], ax
	cmp	al, 0
	jne	@@5
	and	word ptr [bp+FR_FLAGS], -2
	jmp	@@6
@@5:	or	word ptr [bp+FR_FLAGS], 1
@@6:	ret
; INT21_PM_HANDLER: Protected mode INT 21h entry. If Ctrl-C was pressed during a driver DOS call
; (COMM_DOS_CALL_PENDING, taken and cleared) it first ends the program (AX 4C00h, a far jump into
; the driver) when INT 23h is still the kernel's own, or else calls the task's INT 23h handler
; (CALL_TASK_HANDLER) and goes on. It builds the register frame, prints the call (AX, CS:IP, BX to
; DX, DS, ES) when KD_OPTION_FLAGS bit 0 is set and the caller is not ring 0, dispatches through
; INT21_DISPATCH, and gives the flags back, or, when CRITICAL_ERROR_FLAG is set, moves IP back 2
; so the INT 21h is run again. The exit traces S and O and breaks like VIDEO_INT_EXIT.
INT21_PM_HANDLER:	push	ax
	push	es
	xor	ax, ax
	mov	es, word ptr cs:SEL_COMM_AREA
	xchg	byte ptr es:[COMM_DOS_CALL_PENDING], al
	pop	es
	cmp	ax, 0
	pop	ax
	jne	@@1
	jmp	@@3
@@1:	push	ds
	push	ax
	mov	ax, 60h
	mov	ds, ax
	pop	ax
	test	byte ptr ds:[IDT_INT23_SELECTOR], 3
	jne	@@2
	pop	ds
	mov	ax, 4C00h
	db	0EAh	; jmp far 88h:INT21_PM_HANDLER (88h: a code selector the driver bases on KCODE)
	dw	offset INT21_PM_HANDLER, 88h
@@2:	pop	ds
	pushf
	push	es
	push	0
	push	ax
	push	0
	push	bx
	push	0
	push	cx
	push	0
	push	dx
	push	0
	push	bp
	push	0
	push	si
	push	0
	push	di
	push	0
	push	1
	mov	bp, sp
	push	ds
	call	TASK_DATA
	push	word ptr ds:[TASK_CALL_FRAME]
	mov	word ptr ds:[TASK_CALL_FRAME], bp
	call	TASK_ENTRY_SAVE
	mov	ax, 60h
	mov	ds, ax
	mov	bx, word ptr ds:[IDT_INT23_SELECTOR]
	mov	dx, word ptr ds:[IDT_INT23_OFFSET]
	mov	cx, 23h
	str	ax
	call	CALL_TASK_HANDLER
	call	TASK_ENTRY_RETURN
	call	TASK_DATA
	pop	word ptr ds:[TASK_CALL_FRAME]
	pop	ds
	pop	ax
	pop	ax
	pop	di
	pop	ax
	pop	si
	pop	ax
	pop	bp
	pop	ax
	pop	dx
	pop	ax
	pop	cx
	pop	ax
	pop	bx
	pop	ax
	pop	ax
	add	sp, 2
	pop	es
	add	sp, 2
@@3:	pushf
	push	es
	push	0
	push	ax
	push	0
	push	bx
	push	0
	push	cx
	push	0
	push	dx
	push	0
	push	bp
	push	0
	push	si
	push	0
	push	di
	push	0
	push	1
	mov	bp, sp
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	test	word ptr ds:[KD_OPTION_FLAGS], TRO_INT21
	jne	@@4
	pop	ds
	jmp	@@6
@@4:	pop	ds
	test	word ptr [bp+FR_CS], 3
	jne	@@5
	jmp	@@6
@@5:	mov	ax, word ptr [bp+FR_AX]
	mov	bx, word ptr [bp+FR_IP]
	mov	cx, word ptr [bp+FR_CS]
	push	cx
	push	dx
	mov	dx, offset MSG_INT21_AX
	call	PRINT_DOLLAR
	pop	dx
	mov	cx, ax
	call	PRINT_HEX
	push	dx
	mov	dx, offset MSG_AT
	call	PRINT_DOLLAR
	pop	dx
	pop	cx
	push	cx
	call	PRINT_HEX
	mov	cx, bx
	call	PRINT_HEX
	pop	cx
	mov	ax, word ptr [bp+FR_BX]
	mov	bx, word ptr [bp+FR_CX]
	mov	cx, word ptr [bp+FR_DX]
	mov	dx, word ptr [bp+FR_ES]
	push	cx
	push	dx
	mov	dx, offset MSG_BX_DX
	call	PRINT_DOLLAR
	pop	dx
	mov	cx, ax
	call	PRINT_HEX
	mov	cx, bx
	call	PRINT_HEX
	pop	cx
	push	cx
	call	PRINT_HEX
	push	dx
	mov	dx, offset MSG_DS_ES
	call	PRINT_DOLLAR
	pop	dx
	mov	cx, ds
	call	PRINT_HEX
	mov	cx, dx
	call	PRINT_HEX
	push	dx
	mov	dx, offset MSG_INT21_END
	call	PRINT_DOLLAR
	pop	dx
	pop	cx
@@6:	mov	ax, word ptr [bp+FR_IFLAGS]
	mov	word ptr [bp+FR_FLAGS], ax
	mov	ax, ds
	call	TASK_DATA
	push	word ptr ds:[TASK_CALL_FRAME]
	mov	word ptr ds:[TASK_CALL_FRAME], bp
	mov	ds, ax
	mov	es, word ptr cs:SEL_COMM_AREA
	call	INT21_DISPATCH
	mov	ax, ds
	call	TASK_DATA
	pop	word ptr ds:[TASK_CALL_FRAME]
	mov	ds, ax
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	cmp	byte ptr ds:[CRITICAL_ERROR_FLAG], 0
	jne	@@7
	mov	ax, word ptr [bp+FR_FLAGS]
	mov	word ptr [bp+FR_IFLAGS], ax
	jmp	@@8
@@7:	mov	ax, word ptr [bp+FR_IP]
	sub	ax, 2
	mov	word ptr [bp+FR_IP], ax
@@8:	pop	ds
	pop	ax
	pop	ax
	pop	di
	pop	ax
	pop	si
	pop	ax
	pop	bp
	pop	ax
	pop	dx
	pop	ax
	pop	cx
	pop	ax
	pop	bx
	pop	ax
	pop	ax
	add	sp, 2
	pop	es
	add	sp, 2
	push	bp
	mov	bp, sp
	push	ax
	mov	ax, word ptr [bp+IRET_FLAGS]
	and	ax, 7000h
	cmp	ax, 3000h
	je	@@9
	mov	ax, word ptr [bp+IRET_CS]
	test	ax, 3
	je	@@9
	push	cx
	mov	cx, ax
	push	ax
	mov	al, 53h
	mov	ah, 1
	call	TRACE_CHAR
	pop	ax
	mov	cx, word ptr [bp+IRET_IP]
	push	ax
	mov	al, 4Fh
	mov	ah, 1
	call	TRACE_CHAR
	pop	ax
	pop	cx
	pop	ax
	pop	bp
	int	3
@@9:	pop	ax
	pop	bp
	iret

; DOS_INT21: INT 21h with interrupts off; then the protected-mode INT 21h handlers.
DOS_INT21:	cli
	int	21h
	ret
; INT21_26_CREATE_PSP: INT 21h function 26h (from INT21_TABLE). A bug: for FR_KIND other than 3
; (always, since every frame builder pushes 1) it jumps to INT21_UNSUPPORTED with DS, ES and BX
; still pushed, so when that returns (carry mode) its ret goes through the pushed BX.
INT21_26_CREATE_PSP	equ	$
	push	ds
	push	es
	push	bx
	cmp	word ptr [bp+FR_KIND], 3
	je	@@1
	jmp	INT21_UNSUPPORTED	; (*1)
@@1:	call	TASK_PSP
	mov	ds, ax
	mov	ax, word ptr [bp+FR_DX]
	call	ALLOC_TASK_SELECTOR
	mov	es, cx
	xor	si, si
	xor	di, di
	xor	cx, cx
	mov	cx, 100h
	call	COPY_BYTES
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	and	word ptr [bp+FR_FLAGS], -2
	pop	bx
	pop	es
	pop	ds
	ret
; INT21_50_SET_PSP: INT 21h function 50h (from INT21_TABLE). The same bug as INT21_26_CREATE_PSP:
; DS is still pushed when it jumps to INT21_UNSUPPORTED.
INT21_50_SET_PSP	equ	$
	push	ds
	cmp	word ptr [bp+FR_KIND], 3
	je	@@2
	jmp	INT21_UNSUPPORTED	; (*1)
@@2:	mov	bx, word ptr [bp+FR_BX]
	call	@@3
	and	word ptr [bp+FR_FLAGS], -2
	pop	ds
	ret
@@3:	ret
; INT21_51_62_GET_PSP: INT 21h functions 51h, 62h (from INT21_TABLE).
INT21_51_62_GET_PSP	equ	$
	call	TASK_PSP
	cmp	word ptr [bp+FR_KIND], 3
	jne	@@4
	mov	cx, ax
	call	SELECTOR_SEGMENT
@@4:	mov	word ptr [bp+FR_BX], ax
	mov	word ptr [bp+FR_BX+2], 0
	and	word ptr [bp+FR_FLAGS], -2
	ret
; INT21_1A_SET_DTA: INT 21h function 1Ah (from INT21_TABLE).
INT21_1A_SET_DTA	equ	$
	mov	si, word ptr [bp+FR_DX]
	call	SET_TASK_DTA
	ret
; INT21_2F_GET_DTA: INT 21h function 2Fh (from INT21_TABLE).
INT21_2F_GET_DTA	equ	$
	push	ds
	call	TASK_DTA
	mov	ax, ds
	pop	ds
	cmp	word ptr [bp+FR_KIND], 3
	jne	@@5
	mov	cx, ax
	call	SELECTOR_SEGMENT
	mov	word ptr [bp+FR_IFLAGS+16], ax
	jmp	@@6
@@5:	mov	word ptr [bp+FR_ES], ax
@@6:	mov	word ptr [bp+FR_BX], si
	ret
; INT21_30_GET_VERSION: INT 21h function 30h (from INT21_TABLE).
INT21_30_GET_VERSION	equ	$
	call	PASS_TO_DOS
	cmp	word ptr [bp+FR_KIND], 0
	jne	@@8
	push	ds
	mov	cx, word ptr [bp+FR_CS]
	push	cx
	mov	cx, cx
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	al, byte ptr [si+D_LIMIT_HI]
	shr	al, 6
	and	al, 1
	cmp	al, 0
	je	@@7
	mov	bx, 'AI'
	mov	word ptr [bp+FR_BX+2], bx
@@7:	pop	ds
@@8:	ret
; INT21_3D_OPEN: INT 21h function 3Dh (from INT21_TABLE).
INT21_3D_OPEN:	jmp	near ptr INT21_PATH_CALL
	db	45h, 4Dh, 4Dh, 58h, 58h, 58h, 58h, 30h
; INT21_58_63_IGNORE: INT 21h functions 58h and 63h (from INT21_TABLE): not passed to DOS; they
; return at once with carry clear and the caller's registers unchanged.
INT21_58_63_IGNORE:	and	word ptr [bp+FR_FLAGS], -2
	ret
; INT21_UNSUPPORTED: an INT 21h function the kernel does not support (41 INT21_TABLE and
; INT21_EXT_TABLE entries, INT21_DISPATCH for numbers outside both tables, INT21_E8 function 4,
; INT21_26_CREATE_PSP and INT21_50_SET_PSP). With KD_DOS_ERROR_RETURN set (the default) it fails
; with carry. Otherwise it traces TM_UNSUPPORTED_DOS with the function number, and then either stops
; the program (trace TM_CANNOT_CONTINUE, ABORT_TO_KERNEL) or, when tracing is on, takes a breakpoint
; and fails with carry.
INT21_UNSUPPORTED:	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	cmp	byte ptr ds:[KD_DOS_ERROR_RETURN], 0
	jne	@@2
	call	EMPTY_ERROR_HOOK
	mov	bx, word ptr [bp+FR_AX]
	mov	bl, bh
	xor	bh, bh
	push	bx
	TRACE	TM_UNSUPPORTED_DOS, 2
	call	TRACE_ENABLED
	jb	@@1
	TRACE	TM_CANNOT_CONTINUE
	jmp	ABORT_TO_KERNEL
@@1:	int	3
@@2:	or	word ptr [bp+FR_FLAGS], 1
	pop	ds
	ret
; INT21_48_ALLOC_MEMORY: INT 21h function 48h (from INT21_TABLE).
INT21_48_ALLOC_MEMORY	equ	$
	mov	bx, word ptr [bp+FR_BX]
	cmp	bx, -1
	je	@@4
	mov	al, 4
	call	SHL_32
	call	ALLOC_LINEAR_SEGMENT
	cmp	ax, 0
	jne	@@3
	mov	ax, bx
	xor	cx, cx
	jmp	@@7
@@3:	jmp	@@5
@@4:	mov	ax, 8
@@5:	push	ax
	call	LARGEST_FREE_LESS_8K
	mov	ax, cx
	mov	bx, dx
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	pop	cx
	jmp	@@7
	mov	bx, word ptr [bp+FR_BX]
	mov	al, 4
	call	SHL_32
	call	ALLOC_DOS_SEGMENT
	cmp	ax, 0
	jne	@@6
	xor	cx, cx
	mov	ax, bx
	jmp	@@7
@@6:	push	ax
	mov	ax, cx
	mov	bx, dx
	push	cx
	mov	cl, 4
	call	SHR_32_B
	pop	cx
	pop	cx
@@7:	cmp	cx, 0
	jne	@@8
	mov	word ptr [bp+FR_AX], ax
	mov	word ptr [bp+FR_AX+2], 0
	and	word ptr [bp+FR_FLAGS], -2
	jmp	@@9
@@8:	mov	word ptr [bp+FR_AX], cx
	mov	word ptr [bp+FR_BX], bx
	or	word ptr [bp+FR_FLAGS], 1
@@9:	ret
; INT21_4A_RESIZE_MEMORY: INT 21h function 4Ah (from INT21_TABLE).
INT21_4A_RESIZE_MEMORY	equ	$
	call	RESIZE_SEGMENT_PARAS
	mov	word ptr [bp+FR_BX], bx
	mov	word ptr [bp+FR_AX], ax
	mov	word ptr [bp+FR_AX+2], 0
	cmp	ax, 0
	je	@@10
	or	word ptr [bp+FR_FLAGS], 1
	jmp	@@11
@@10:	and	word ptr [bp+FR_FLAGS], -2
@@11:	ret
; INT21_65_EXT_COUNTRY_INFO: INT 21h function 65h (from INT21_TABLE).
INT21_65_EXT_COUNTRY_INFO	equ	$
	push	ds
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_EXT_COUNTRY
	call	FRAME_TO_PACKET
	mov	cx, word ptr [bp+FR_CX]
	call	ATTACH_BUFFER
	push	word ptr [bp+FR_AX]
	call	SEND_AND_WAIT
	call	PACKET_TO_FRAME
	pop	ax
	test	word ptr [bp+FR_FLAGS], 1
	je	@@12
	jmp	@@18
@@12:	cmp	al, 1
	jne	@@13
	call	@@24
	jmp	@@17
@@13:	cmp	al, 2
	jne	@@14
	mov	cx, 82h
	call	@@19
	jmp	@@17
@@14:	cmp	al, 4
	jne	@@15
	mov	cx, 82h
	call	@@19
	jmp	@@17
@@15:	cmp	al, 6
	jne	@@16
	mov	cx, 0FAh
	call	@@19
	jmp	@@17
@@16:	jmp	@@18
@@17:	push	di
	push	es
	push	es
	pop	ds
	mov	es, word ptr [bp+FR_ES]
	mov	di, word ptr [bp+FR_DI]
	mov	cx, word ptr [bp+FR_CX]
	call	COPY_BYTES
	pop	es
	pop	di
@@18:	pop	ds
	call	RELEASE_PACKET
	ret
; The DOS function 65h result (ES:SI), and the country information of functions 38h and 65h:
X65_TABLE_OFF	equ	1	; subfunctions 2, 4, 6: the real mode offset of the table
X65_TABLE_SEG	equ	3	; and its segment (made a selector here, offset 0)
X65_COUNTRY_INFO	equ	7	; subfunction 1: where the country information starts
CI_CASEMAP_OFF	equ	12h	; country information: the case map routine's offset
CI_CASEMAP_SEG	equ	14h	; and its segment
@@19:	push	es
	push	si
	push	di
	push	cx
	push	cx
	mov	bx, word ptr es:[si+X65_TABLE_SEG]
	mov	al, 4
	call	SHL_32
	add	bx, word ptr es:[si+X65_TABLE_OFF]
	adc	ax, 0
	mov	cx, ax
	mov	dx, bx
	xor	ax, ax
	pop	bx
	call	SELECTOR_FOR_LINEAR
	cmp	ax, 0
	jne	@@20
	mov	word ptr es:[si+X65_TABLE_SEG], bx
	mov	word ptr es:[si+X65_TABLE_OFF], 0
	jmp	@@21
@@20:	jmp	@@22
	or	word ptr [bp+FR_FLAGS], 1
	mov	word ptr [bp+FR_AX], ax
@@21:	and	word ptr [bp+FR_FLAGS], -2
	jmp	@@23
@@22:	or	word ptr [bp+FR_FLAGS], 1
	mov	word ptr [bp+FR_AX], ax
@@23:	pop	cx
	pop	di
	pop	si
	pop	es
	ret
@@24:	call	TASK_PSP
	cmp	word ptr [bp+FR_KIND], 3
	jne	@@25
	mov	cx, ax
	call	SELECTOR_SEGMENT
@@25:	mov	word ptr es:[si+X65_COUNTRY_INFO+CI_CASEMAP_SEG], ax
	mov	word ptr es:[si+X65_COUNTRY_INFO+CI_CASEMAP_OFF], 40h
	ret

; COPY_UNTIL: bytes copied from DS:SI to ES:DI up to the byte AL (at most CX).
COPY_UNTIL:	push	si
	push	di
	push	ax
	push	bx
	mov	ah, al
	xor	bx, bx
	cld
@@1:	cmp	bx, cx
	jae	@@2
	lodsb
	nop
	stosb
	nop
	inc	bx
	cmp	al, ah
	jne	@@1
@@2:	pop	bx
	pop	ax
	pop	di
	pop	si
	ret

; STRING_LENGTH: CX = the length of the string at ES:DI ended by the byte AL, the terminator
; included.
STRING_LENGTH:	push	ax
	mov	cx, 0FFFFh
	cld
	repne scasb
	nop
	mov	ax, 0FFFFh
	sub	ax, cx
	mov	cx, ax
	pop	ax
	ret

; COPY_PATH_ARG: the caller's string at DS:DX (ended by the byte AL: 0 for a path, '$' for function
; 09h) copied, terminator included, into a shared buffer attached to the packet (ATTACH_BUFFER).
COPY_PATH_ARG:	push	cx
	push	es
	push	di
	push	si
	push	di
	push	es
	push	ds
	pop	es
	mov	di, word ptr [bp+FR_DX]
	call	STRING_LENGTH
	pop	es
	pop	di
	call	ATTACH_BUFFER
	mov	di, si
	mov	si, word ptr [bp+FR_DX]
	call	COPY_BYTES
	pop	si
	pop	di
	pop	es
	pop	cx
	ret
; COPY_PACKET_STRING: Copies the zero ended string in the packet's data area to the caller's
; DS:DX (frame [bp+10h]). Used to return the machine name for INT 21h AX 5E00h.
COPY_PACKET_STRING	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	cx
	push	ds
	push	es
	push	ax
	push	di
	push	si
	push	ax
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA_AREA
	mov	di, si
	pop	ax
	call	STRING_LENGTH
	push	ds
	push	es
	pop	ds
	pop	es
	mov	di, word ptr [bp+FR_DX]
	call	COPY_BYTES
	pop	si
	pop	di
	pop	ax
	pop	es
	pop	ds
	pop	cx
	ret
; INT21_2B_KERNEL_QUERY: INT 21h AH=2Bh hook: when CX:DX hold the signature 4149h:413Fh it
; answers AX 4149h, BX the kernel word at [4Bh], CH and CL mode values, and clears carry. Any
; other call is passed to DOS.
INT21_2B_KERNEL_QUERY:	cmp	word ptr [bp+FR_CX], 'AI'
	je	@@1
	jmp	near ptr PASS_TO_DOS
@@1:	cmp	word ptr [bp+FR_DX], 413Fh
	je	@@2
	jmp	near ptr PASS_TO_DOS
@@2:	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	bx, word ptr ds:[KD_QUERY_WORD]
	cmp	byte ptr ds:[KD_QUERY_MODE], 0
	jne	@@3
	mov	ch, 1
	jmp	@@4
@@3:	mov	ch, 2
@@4:	cmp	word ptr [bp+FR_KIND], 3
	jne	@@5
	mov	cl, 1
	jmp	@@6
@@5:	mov	cl, 2
@@6:	mov	word ptr [bp+FR_AX], 'AI'
	mov	word ptr [bp+FR_BX], bx
	mov	word ptr [bp+FR_CX], cx
	and	word ptr [bp+FR_FLAGS], -2
	pop	ds
	ret
; INT21_09_PRINT_STRING: INT 21h function 09h (from INT21_TABLE).
INT21_09_PRINT_STRING:	mov	al, PF_REQUEST
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_PRINT_STRING
	mov	al, 24h
	call	COPY_PATH_ARG
	call	SEND_AND_WAIT
	ret
; INT21_PATH_CALL: INT 21h functions 39h, 3Ah, 3Bh, 3Ch, 41h, 43h, 5Bh (from INT21_TABLE).
INT21_PATH_CALL:	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_BUFFER
	call	FRAME_TO_PACKET
	xor	al, al
	call	COPY_PATH_ARG
	call	SEND_AND_WAIT
	call	PACKET_TO_FRAME
	call	RELEASE_PACKET
	ret
; INT21_5A_CREATE_TEMP: INT 21h function 5Ah (from INT21_TABLE).
INT21_5A_CREATE_TEMP:	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_BUFFER
	call	FRAME_TO_PACKET
	xor	al, al
	call	COPY_PATH_ARG
	call	SEND_AND_WAIT
	call	PACKET_TO_FRAME
	xor	al, al
	call	COPY_PACKET_STRING
	call	RELEASE_PACKET
	ret
; INT21_36_DISK_FREE: INT 21h function 36h (from INT21_TABLE).
INT21_36_DISK_FREE:	call	PASS_TO_DOS
	cmp	word ptr [bp+FR_AX], -1
	jne	@@1
	mov	word ptr [bp+FR_AX+2], 0FFFFh
	jmp	@@2
@@1:	mov	word ptr [bp+FR_AX+2], 0
@@2:	ret
; INT21_47_GET_CWD: INT 21h function 47h (from INT21_TABLE).
INT21_47_GET_CWD:	push	ds
	xor	cx, cx
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	cx, 40h
	call	ATTACH_BUFFER
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_GET_CWD
	call	FRAME_TO_PACKET
	call	SEND_AND_WAIT
	call	PACKET_TO_FRAME
	test	word ptr [bp+FR_FLAGS], 1
	jne	@@1
	push	di
	mov	cx, 40h
	mov	al, 0
	push	ds
	push	es
	pop	ds
	pop	es
	mov	di, word ptr [bp+FR_SI]
	call	COPY_UNTIL
	push	ds
	push	es
	pop	ds
	pop	es
	pop	di
@@1:	call	RELEASE_PACKET
	pop	ds
	ret
; INT21_38_COUNTRY_INFO: INT 21h function 38h (from INT21_TABLE).
INT21_38_COUNTRY_INFO:	cmp	word ptr [bp+FR_DX], -1
	jne	@@1
	jmp	near ptr INT21_PASS_REGISTERS
@@1:	push	ds
	mov	cx, 22h
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	call	ATTACH_BUFFER
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_COUNTRY
	call	FRAME_TO_PACKET
	call	SEND_AND_WAIT
	call	PACKET_TO_FRAME
	push	di
	push	ds
	push	es
	pop	ds
	pop	es
	mov	di, word ptr [bp+FR_DX]
	mov	cx, 22h
	call	COPY_BYTES
	push	ds
	push	es
	pop	ds
	pop	es
	pop	di
	call	TASK_PSP
	cmp	word ptr [bp+FR_KIND], 3
	jne	@@2
	mov	cx, ax
	call	SELECTOR_SEGMENT
@@2:	mov	bx, word ptr [bp+FR_DX]
	mov	word ptr [bx+CI_CASEMAP_SEG], ax
	mov	word ptr [bx+CI_CASEMAP_OFF], 40h
	call	RELEASE_PACKET
	pop	ds
	ret

; SEND_FAIL_ON_CRITICAL: the packet sent (SEND_AND_WAIT) with PK_FLAGS 8, which has the driver's
; INT 23h and critical error path abandon the DOS call (INT23_HOOK (*2)). When the driver answers with
; PK_FLAGS 10h (it did) it sets CRITICAL_ERROR_FLAG and returns carry, else no carry.
SEND_FAIL_ON_CRITICAL:	or	byte ptr es:[di+PK_FLAGS], PF_CRITICAL
	call	SEND_AND_WAIT
	test	byte ptr es:[di+PK_FLAGS], PF_ABANDONED
	jne	@@1
	clc
	jmp	@@2
@@1:	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	byte ptr ds:[CRITICAL_ERROR_FLAG], 1
	pop	ds
	stc
@@2:	ret
@@3:	push	ds
	push	si
	push	dx
	mov	dx, si
	push	cx
	mov	cx, ds
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	add	bx, dx
	adc	ax, 0
	pop	dx
	pop	si
	pop	ds
	ret
; INT21_3F_READ: INT 21h function 3Fh (from INT21_TABLE).
INT21_3F_READ	equ	$
	mov	cx, word ptr [bp+FR_BX]
	mov	ax, word ptr [bp+FR_CX+2]
	mov	bx, word ptr [bp+FR_CX]
	mov	si, word ptr [bp+FR_DX]
	cmp	ax, 0
	je	@@4
	jmp	@@5
@@4:	push	ax
	push	bx
	call	@@3
	cmp	ax, 10h
	pop	bx
	pop	ax
	jae	@@5
	call	@@31
	jmp	@@8
@@5:	cmp	ax, 0
	jne	@@6
	cmp	bx, 1000h
	ja	@@6
	jmp	@@7
@@6:	call	@@38
	cmp	dx, 2
	jne	@@8
@@7:	call	@@53
@@8:	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	cmp	byte ptr ds:[CRITICAL_ERROR_FLAG], 0
	pop	ds
	je	@@9
	ret
@@9:	cmp	dx, 0
	jne	@@10
	push	ax
	push	bx
	mov	ax, word ptr [bp+FR_CX+2]
	mov	bx, word ptr [bp+FR_CX]
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	mov	word ptr [bp+FR_AX], bx
	mov	word ptr [bp+FR_AX+2], ax
	and	word ptr [bp+FR_FLAGS], -2
	jmp	@@11
@@10:	mov	word ptr [bp+FR_AX], ax
	or	word ptr [bp+FR_FLAGS], 1
@@11:	ret
@@12:	push	ax
	push	dx
	push	es
	push	di
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	cx, bx
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_REGS
	mov	word ptr es:[di+PK_AX], 4800h
; a bug: BX is a byte count (the bytes left, at most FFFFh) but DOS function 48h takes paragraphs,
; so the block is 16 times too big (FFFFh always fails, then the largest block is taken), and its
; paragraph count in CX is used as the byte count of each piece
	mov	word ptr es:[di+PK_BX], cx	; (*1)
	call	SEND_AND_WAIT
	test	word ptr es:[di+PK_REG_FLAGS], 1
	jne	@@13
	mov	bx, word ptr es:[di+PK_AX]
	jmp	@@15
@@13:	mov	cx, word ptr es:[di+PK_BX]
	mov	byte ptr es:[di+PK_FLAGS], PF_REQUEST+PF_KEEP
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_REGS
	mov	word ptr es:[di+PK_AX], 4800h
	mov	word ptr es:[di+PK_BX], cx
	call	SEND_AND_WAIT
	test	word ptr es:[di+PK_REG_FLAGS], 1
	jne	@@14
	mov	bx, word ptr es:[di+PK_AX]
	jmp	short @@15
@@14:	xor	cx, cx
@@15:	call	RELEASE_PACKET
	pop	di
	pop	es
	pop	dx
	pop	ax
	ret
@@16:	push	bx
	mov	bx, cx
	call	FREE_DOS_BLOCK
	pop	bx
	ret
; @@17: a write of more than 1000h bytes through a DOS memory block (returns DX 2 for the small path)
WRB_HANDLE	equ	-2	; the file handle
WRB_LEFT	equ	-6	; dword: the bytes still to write
WRB_PARAS	equ	-8	; the DOS block's size in paragraphs, also the most bytes written at a time
WRB_SEG	equ	-0Ah	; the DOS block's segment
WRB_LINEAR	equ	-0Eh	; dword: the DOS block's linear address
@@17:	push	cx
	push	si
	push	di
	push	bp
	mov	bp, sp
	sub	sp, 0Eh
	mov	word ptr [bp+WRB_HANDLE], cx
	mov	word ptr [bp+WRB_LEFT], bx
	mov	word ptr [bp+WRB_LEFT+2], ax
	cmp	ax, 0
	je	@@18
	mov	bx, 0FFFFh
@@18:	call	@@12
	cmp	cx, 0
	jne	@@19
	mov	dx, 2
	mov	bx, word ptr [bp+WRB_LEFT]
	mov	ax, word ptr [bp+WRB_LEFT+2]
	jmp	@@30
@@19:	cmp	cx, 1000h
	ja	@@20
	mov	dx, 2
	mov	cx, bx
	call	@@16
	mov	bx, word ptr [bp+WRB_LEFT]
	mov	ax, word ptr [bp+WRB_LEFT+2]
	jmp	@@30
@@20:	mov	word ptr [bp+WRB_PARAS], cx
	mov	word ptr [bp+WRB_SEG], bx
	mov	al, 4
	call	SHL_32
	mov	word ptr [bp+WRB_LINEAR], bx
	mov	word ptr [bp+WRB_LINEAR+2], ax
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
@@21:	xor	ax, ax
	mov	bx, word ptr [bp+WRB_PARAS]
	push	ax
	push	bx
	mov	bx, word ptr [bp+WRB_LEFT]
	mov	ax, word ptr [bp+WRB_LEFT+2]
	pop	dx
	pop	cx
	cmp	cx, ax
	jne	@@22
	cmp	dx, bx
	jae	@@23
	mov	bx, dx
	jmp	short @@23
@@22:	ja	@@23
	mov	ax, cx
	mov	bx, dx
@@23:	cmp	bx, 0
	jne	@@24
	jmp	@@27
@@24:	mov	dx, bx
	xor	cx, cx
	mov	bx, word ptr [bp+WRB_LINEAR]
	mov	ax, word ptr [bp+WRB_LINEAR+2]
	call	WRITE_LINEAR_BLOCK
	add	si, dx
	mov	byte ptr es:[di+PK_FLAGS], PF_REQUEST+PF_KEEP
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_BLOCK_IO
	mov	word ptr es:[di+PK_AX], 4000h
	mov	ax, word ptr [bp+WRB_HANDLE]
	mov	word ptr es:[di+PK_BX], ax
	mov	word ptr es:[di+PK_CX], dx
	mov	ax, word ptr [bp+WRB_SEG]
	mov	word ptr es:[di+PK_SI], ax
	mov	word ptr es:[di+PK_DX], 0
	call	SEND_AND_WAIT
	test	word ptr es:[di+PK_REG_FLAGS], 1
	je	@@25
	jmp	@@28
@@25:	mov	cx, word ptr es:[di+PK_AX]
	mov	bx, word ptr [bp+WRB_LEFT]
	mov	ax, word ptr [bp+WRB_LEFT+2]
	sub	bx, cx
	sbb	ax, 0
	mov	word ptr [bp+WRB_LEFT], bx
	mov	word ptr [bp+WRB_LEFT+2], ax
	cmp	cx, 0
	jne	@@26
	jmp	@@27
@@26:	or	bx, ax
	je	@@27
	jmp	@@21
@@27:	mov	bx, word ptr [bp+WRB_LEFT]
	mov	ax, word ptr [bp+WRB_LEFT+2]
	mov	dx, 0
	jmp	short @@29
@@28:	mov	dx, 1
	mov	ax, word ptr es:[di+PK_AX]
@@29:	mov	cx, word ptr [bp+WRB_SEG]
	call	@@16
	call	RELEASE_PACKET
@@30:	mov	sp, bp
	pop	bp
	pop	di
	pop	si
	pop	cx
	ret
; @@31: a read straight into a buffer below 1 MB
RDL_COUNT	equ	-2	; the bytes asked for
@@31:	push	bp
	mov	bp, sp
	sub	sp, 2
	mov	word ptr [bp+RDL_COUNT], bx
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_BLOCK_IO
	mov	word ptr es:[di+PK_AX], 3F00h
	mov	word ptr es:[di+PK_BX], cx
	mov	word ptr es:[di+PK_CX], bx
	call	@@3
	push	bx
	push	cx
	mov	cl, 4
	call	SHR_32
	pop	cx
	mov	word ptr es:[di+PK_SI], bx
	pop	bx
	and	bx, 0Fh
	mov	word ptr es:[di+PK_DX], bx
	call	SEND_FAIL_ON_CRITICAL
	jae	@@32
	jmp	@@34
@@32:	test	word ptr es:[di+PK_REG_FLAGS], 1
	je	@@33
	mov	dx, 1
	mov	ax, word ptr es:[di+PK_AX]
	jmp	@@34
@@33:	mov	cx, word ptr es:[di+PK_AX]
	xor	ax, ax
	mov	bx, word ptr [bp+RDL_COUNT]
	sub	bx, cx
	xor	dx, dx
@@34:	call	RELEASE_PACKET
	mov	sp, bp
	pop	bp
	ret
; @@35: a write straight from a buffer below 1 MB
WRL_COUNT	equ	-2	; the bytes asked for
@@35:	push	bp
	mov	bp, sp
	sub	sp, 2
	mov	word ptr [bp+WRL_COUNT], bx
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_BLOCK_IO
	mov	word ptr es:[di+PK_AX], 4000h
	mov	word ptr es:[di+PK_BX], cx
	mov	word ptr es:[di+PK_CX], bx
	call	@@3
	push	bx
	push	cx
	mov	cl, 4
	call	SHR_32
	pop	cx
	mov	word ptr es:[di+PK_SI], bx
	pop	bx
	and	bx, 0Fh
	mov	word ptr es:[di+PK_DX], bx
	call	SEND_AND_WAIT
	test	word ptr es:[di+PK_REG_FLAGS], 1
	je	@@36
	mov	dx, 1
	mov	ax, word ptr es:[di+PK_AX]
	jmp	@@37
@@36:	mov	cx, word ptr es:[di+PK_AX]
	xor	ax, ax
	mov	bx, word ptr [bp+WRL_COUNT]
	sub	bx, cx
	xor	dx, dx
@@37:	call	RELEASE_PACKET
	mov	sp, bp
	pop	bp
	ret
; @@38: a read of more than 1000h bytes through a DOS memory block (returns DX 2 for the small path)
RDB_HANDLE	equ	-2	; the file handle
RDB_LEFT	equ	-6	; dword: the bytes still to read
RDB_PARAS	equ	-8	; the DOS block's size in paragraphs, also the most bytes read at a time
RDB_SEG	equ	-0Ah	; the DOS block's segment
RDB_LINEAR	equ	-0Eh	; dword: the DOS block's linear address
@@38:	push	cx
	push	si
	push	di
	push	bp
	mov	bp, sp
	sub	sp, 0Eh
	mov	word ptr [bp+RDB_HANDLE], cx
	mov	word ptr [bp+RDB_LEFT], bx
	mov	word ptr [bp+RDB_LEFT+2], ax
	cmp	ax, 0
	je	@@39
	mov	bx, 0FFFFh
@@39:	call	@@12
	cmp	cx, 0
	jne	@@40
	mov	dx, 2
	mov	bx, word ptr [bp+RDB_LEFT]
	mov	ax, word ptr [bp+RDB_LEFT+2]
	jmp	@@52
@@40:	cmp	cx, 1000h
	ja	@@41
	mov	dx, 2
	mov	cx, bx
	call	@@16
	mov	bx, word ptr [bp+RDB_LEFT]
	mov	ax, word ptr [bp+RDB_LEFT+2]
	jmp	@@52
@@41:	mov	word ptr [bp+RDB_PARAS], cx
	mov	word ptr [bp+RDB_SEG], bx
	mov	al, 4
	call	SHL_32
	mov	word ptr [bp+RDB_LINEAR], bx
	mov	word ptr [bp+RDB_LINEAR+2], ax
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
@@42:	mov	bx, word ptr [bp+RDB_LEFT]
	mov	ax, word ptr [bp+RDB_LEFT+2]
	cmp	ax, 0
	jne	@@43
	cmp	bx, 0
	jne	@@43
	jmp	@@49
@@43:	push	ax
	push	bx
	xor	ax, ax
	mov	bx, word ptr [bp+RDB_PARAS]
	pop	dx
	pop	cx
	cmp	cx, ax
	jne	@@44
	cmp	dx, bx
	jae	@@45
	mov	bx, dx
	jmp	short @@45
@@44:	ja	@@45
	mov	ax, cx
	mov	bx, dx
@@45:	mov	cx, bx
	mov	byte ptr es:[di+PK_FLAGS], PF_REQUEST+PF_KEEP
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_BLOCK_IO
	mov	word ptr es:[di+PK_AX], 3F00h
	mov	ax, word ptr [bp+RDB_HANDLE]
	mov	word ptr es:[di+PK_BX], ax
	mov	word ptr es:[di+PK_CX], cx
	mov	ax, word ptr [bp+RDB_SEG]
	mov	word ptr es:[di+PK_SI], ax
	mov	word ptr es:[di+PK_DX], 0
	call	SEND_FAIL_ON_CRITICAL
	jae	@@46
	jmp	@@51
@@46:	test	word ptr es:[di+PK_REG_FLAGS], 1
	je	@@47
	jmp	@@50
@@47:	mov	cx, word ptr es:[di+PK_AX]
	mov	bx, word ptr [bp+RDB_LEFT]
	mov	ax, word ptr [bp+RDB_LEFT+2]
	sub	bx, cx
	sbb	ax, 0
	mov	word ptr [bp+RDB_LEFT], bx
	mov	word ptr [bp+RDB_LEFT+2], ax
	cmp	cx, 0
	jne	@@48
	jmp	@@49
@@48:	mov	dx, cx
	xor	cx, cx
	mov	bx, word ptr [bp+RDB_LINEAR]
	mov	ax, word ptr [bp+RDB_LINEAR+2]
	call	READ_LINEAR_BLOCK
	add	si, dx
	jmp	@@42
@@49:	mov	bx, word ptr [bp+RDB_LEFT]
	mov	ax, word ptr [bp+RDB_LEFT+2]
	mov	dx, 0
	jmp	short @@51
@@50:	mov	dx, 1
	mov	ax, word ptr es:[di+PK_AX]
@@51:	call	RELEASE_PACKET
	mov	cx, word ptr [bp+RDB_SEG]
	call	@@16
@@52:	mov	sp, bp
	pop	bp
	pop	di
	pop	si
	pop	cx
	ret
; @@53: a read in pieces of up to 1000h bytes through the packet's buffer
RDP_HANDLE	equ	-2	; the file handle
RDP_LEFT	equ	-6	; dword: the bytes still to read
RDP_DEST	equ	-0Ah	; where the next piece goes (DS:offset)
RDP_ASKED	equ	-0Ch	; the bytes asked for in this piece (a shorter read ends the loop)
@@53:	push	bp
	mov	bp, sp
	sub	sp, 0Ch
	mov	word ptr [bp+RDP_HANDLE], cx
	mov	word ptr [bp+RDP_LEFT], bx
	mov	word ptr [bp+RDP_LEFT+2], ax
	mov	word ptr [bp+RDP_DEST], si
	mov	cx, 1000h
	cmp	ax, 0
	jne	@@54
	cmp	cx, bx
	jbe	@@54
	mov	cx, bx
@@54:	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	call	ATTACH_BUFFER
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_BUFFER
@@55:	mov	bx, word ptr [bp+RDP_LEFT]
	mov	ax, word ptr [bp+RDP_LEFT+2]
	cmp	ax, 0
	jne	@@56
	cmp	bx, 0
	jne	@@56
	jmp	@@61
@@56:	cmp	ax, 0
	je	@@57
	mov	bx, 1000h
	jmp	@@58
@@57:	cmp	bx, 1000h
	jbe	@@58
	mov	bx, 1000h
@@58:	mov	word ptr es:[di+PK_AX], 3F00h
	mov	cx, word ptr [bp+RDP_HANDLE]
	mov	word ptr es:[di+PK_BX], cx
	mov	word ptr es:[di+PK_CX], bx
	mov	word ptr [bp+RDP_ASKED], bx
	mov	byte ptr es:[di+PK_FLAGS], PF_REQUEST+PF_KEEP
	call	SEND_FAIL_ON_CRITICAL
	jae	@@59
	jmp	@@63
@@59:	test	word ptr es:[di+PK_REG_FLAGS], 1
	je	@@60
	jmp	@@62
@@60:	mov	cx, word ptr es:[di+PK_AX]
	push	ds
	push	es
	pop	ds
	pop	es
	push	di
	push	si
	mov	di, word ptr [bp+RDP_DEST]
	call	COPY_BYTES
	mov	word ptr [bp+RDP_DEST], di
	pop	si
	pop	di
	push	ds
	push	es
	pop	ds
	pop	es
	mov	cx, word ptr es:[di+PK_AX]
	mov	bx, word ptr [bp+RDP_LEFT]
	mov	ax, word ptr [bp+RDP_LEFT+2]
	sub	bx, cx
	sbb	ax, 0
	mov	word ptr [bp+RDP_LEFT], bx
	mov	word ptr [bp+RDP_LEFT+2], ax
	cmp	cx, word ptr [bp+RDP_ASKED]
	jb	@@61
	jmp	@@55
@@61:	mov	bx, word ptr [bp+RDP_LEFT]
	mov	ax, word ptr [bp+RDP_LEFT+2]
	mov	dx, 0
	jmp	@@63
@@62:	mov	dx, 1
	mov	ax, word ptr es:[di+PK_AX]
@@63:	call	RELEASE_PACKET
	mov	sp, bp
	pop	bp
	ret
; INT21_40_WRITE: INT 21h function 40h (from INT21_TABLE).
INT21_40_WRITE	equ	$
	mov	cx, word ptr [bp+FR_BX]
	mov	ax, word ptr [bp+FR_CX+2]
	mov	bx, word ptr [bp+FR_CX]
	mov	si, word ptr [bp+FR_DX]
	cmp	ax, 0
	je	@@64
	jmp	@@65
@@64:	push	ax
	push	bx
	call	@@3
	cmp	ax, 10h
	pop	bx
	pop	ax
	jae	@@65
	call	@@35
	jmp	@@68
@@65:	cmp	ax, 0
	jne	@@66
	cmp	bx, 1000h
	ja	@@66
	jmp	@@67
@@66:	call	@@17
	cmp	dx, 2
	jne	@@68
@@67:	call	@@71
@@68:	cmp	dx, 0
	jne	@@69
	push	ax
	push	bx
	mov	ax, word ptr [bp+FR_CX+2]
	mov	bx, word ptr [bp+FR_CX]
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	mov	word ptr [bp+FR_AX], bx
	mov	word ptr [bp+FR_AX+2], ax
	and	word ptr [bp+FR_FLAGS], -2
	jmp	@@70
@@69:	mov	word ptr [bp+FR_AX], ax
	or	word ptr [bp+FR_FLAGS], 1
@@70:	ret
; @@71: a write in pieces of up to 1000h bytes through the packet's buffer
WRP_HANDLE	equ	-2	; the file handle
WRP_LEFT	equ	-6	; dword: the bytes still to write
WRP_SOURCE	equ	-0Ah	; where the next piece comes from (DS:offset)
@@71:	push	bp
	mov	bp, sp
	sub	sp, 0Ah
	mov	word ptr [bp+WRP_HANDLE], cx
	mov	word ptr [bp+WRP_LEFT], bx
	mov	word ptr [bp+WRP_LEFT+2], ax
	mov	word ptr [bp+WRP_SOURCE], si
	mov	cx, 1000h
	cmp	ax, 0
	jne	@@72
	cmp	cx, bx
	jbe	@@72
	mov	cx, bx
@@72:	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	call	ATTACH_BUFFER
@@73:	mov	bx, word ptr [bp+WRP_LEFT]
	mov	ax, word ptr [bp+WRP_LEFT+2]
	cmp	ax, 0
	je	@@74
	mov	bx, 1000h
	jmp	@@75
@@74:	cmp	bx, 1000h
	jbe	@@75
	mov	bx, 1000h
@@75:	push	bx
	push	di
	push	si
	mov	di, si
	mov	si, word ptr [bp+WRP_SOURCE]
	cmp	bx, 0
	je	@@76
	xor	cx, cx
	mov	cx, bx
	call	COPY_BYTES
@@76:	mov	word ptr [bp+WRP_SOURCE], si
	pop	si
	pop	di
	pop	cx
	mov	word ptr es:[di+PK_AX], 4000h
	mov	bx, word ptr [bp+WRP_HANDLE]
	mov	word ptr es:[di+PK_BX], bx
	mov	word ptr es:[di+PK_CX], cx
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_BUFFER
	mov	byte ptr es:[di+PK_FLAGS], PF_REQUEST+PF_KEEP
	call	SEND_AND_WAIT
	test	word ptr es:[di+PK_REG_FLAGS], 1
	je	@@77
	jmp	@@80
@@77:	mov	cx, word ptr es:[di+PK_AX]
	mov	bx, word ptr [bp+WRP_LEFT]
	mov	ax, word ptr [bp+WRP_LEFT+2]
	sub	bx, cx
	sbb	ax, 0
	mov	word ptr [bp+WRP_LEFT], bx
	mov	word ptr [bp+WRP_LEFT+2], ax
	cmp	cx, 0
	jne	@@78
	jmp	@@79
@@78:	or	bx, ax
	je	@@79
	jmp	@@73
@@79:	mov	bx, word ptr [bp+WRP_LEFT]
	mov	ax, word ptr [bp+WRP_LEFT+2]
	mov	dx, 0
	jmp	@@81
@@80:	mov	dx, 1
	mov	ax, word ptr es:[di+PK_AX]
@@81:	call	RELEASE_PACKET
	mov	sp, bp
	pop	bp
	ret
; INT21_56_RENAME: INT 21h function 56h (from INT21_TABLE).
INT21_56_RENAME	equ	$
	push	ds
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	cx, 0C0h
	call	ATTACH_BUFFER
	call	ATTACH_BUFFER2
	push	di
	push	ds
	mov	di, si
	mov	ds, word ptr [bp+FR_ES]
	mov	si, word ptr [bp+FR_DI]
	cld
@@82:	lodsb
	nop
	stosb
	cmp	al, 0
	jne	@@82
	pop	ds
	pop	di
	push	di
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA_AREA
	mov	di, si
	mov	si, word ptr [bp+FR_DX]
	cld
@@83:	lodsb
	nop
	stosb
	cmp	al, 0
	jne	@@83
	pop	di
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_RENAME
	mov	word ptr es:[di+PK_AX], 5600h
	call	SEND_AND_WAIT
	test	word ptr es:[di+PK_REG_FLAGS], 1
	jne	@@84
	and	word ptr [bp+FR_FLAGS], -2
	jmp	@@85
@@84:	or	word ptr [bp+FR_FLAGS], 1
	mov	ax, word ptr es:[di+PK_AX]
	mov	word ptr [bp+FR_AX], ax
@@85:	call	RELEASE_PACKET
	pop	ds
	ret
; DOS_BUFFERED_INPUT: Handles DOS function 0Ah, buffered keyboard input, for the buffer at the
; caller's DS:DX. Sends the buffer to the base in a packet (request RQ_DOS_CALL, DF_BUFFER) and
; copies the result back into the caller's buffer.
DOS_BUFFERED_INPUT	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	si, word ptr [bp+FR_DX]
	mov	al, byte ptr [si]
	mov	cl, al
	xor	ch, ch
	add	cl, 2
	call	ATTACH_BUFFER
	sub	cl, 2
	mov	byte ptr es:[si], cl
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_BUFFER
	mov	ax, word ptr [bp+FR_AX]
	mov	word ptr es:[di+PK_AX], ax
	call	SEND_FAIL_ON_CRITICAL
	jae	@@86
	jmp	@@87
BUFIN_COUNT	equ	1	; DOS function 0Ah buffer: the count of characters read (byte 0 is the most allowed)
@@86:	push	di
	xor	cx, cx
	mov	cl, byte ptr es:[si+BUFIN_COUNT]
	inc	cx
	inc	cx
	inc	cx
	push	ds
	push	es
	pop	ds
	pop	es
	mov	di, word ptr [bp+FR_DX]
	call	COPY_BYTES
	push	ds
	push	es
	pop	ds
	pop	es
	pop	di
@@87:	call	RELEASE_PACKET
	ret
; DOS_FLUSH_AND_INPUT: DOS function 0Ch. AL 0Ah goes to DOS_BUFFERED_INPUT, AL 6 to
; DOS_DIRECT_CONSOLE_IO, and anything else is passed to DOS as it stands (PASS_TO_DOS_CRITICAL).
; Each path passes the caller's AX, so DOS itself does the flush.
DOS_FLUSH_AND_INPUT:	mov	ax, word ptr [bp+FR_AX]
	cmp	al, 0Ah
	jne	@@1
	call	DOS_BUFFERED_INPUT
	jmp	@@3
@@1:	cmp	al, 6
	jne	@@2
	call	DOS_DIRECT_CONSOLE_IO
	jmp	@@3
@@2:	call	PASS_TO_DOS_CRITICAL
@@3:	ret
; INT21_F2_CASE_MAP: INT 21h function F2h (from INT21_EXT_TABLE): the country case map routine
; called with the caller's registers (request RQ_DOS_CALL, DF_CASE_MAP; the driver's
; SERVE_DOS_CASE_MAP calls the real mode case map). Functions 38h and 65h give programs PSP:40h as
; the case map, and the PSP's stub there (PSP_TEMPLATE: push bx, mov bh,ah, mov ah,0F2h, int 21h,
; mov ah,bh, pop bx, retf) calls INT 21h F2h.
INT21_F2_CASE_MAP:	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_CASE_MAP
	call	FRAME_TO_PACKET
	call	SEND_AND_WAIT
	call	PACKET_TO_FRAME
	call	RELEASE_PACKET
	ret
; INT21_4E_FIND_FIRST: INT 21h function 4Eh (from INT21_TABLE).
INT21_4E_FIND_FIRST:	push	ds
	push	es
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	cx, 80h
	call	ATTACH_BUFFER
	push	di
	mov	di, si
	mov	si, word ptr [bp+FR_DX]
	mov	al, 0
	call	COPY_UNTIL
	pop	di
	mov	cx, 40h
	call	ATTACH_BUFFER2
	push	ds
	push	di
	mov	di, si
	call	TASK_DTA
	xor	cx, cx
	mov	cx, 2Bh
	call	COPY_BYTES
	pop	di
	pop	ds
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_FIND_FIRST
	call	FRAME_TO_PACKET
	call	SEND_AND_WAIT
	call	PACKET_TO_FRAME
	test	word ptr [bp+FR_FLAGS], 1
	jne	@@1
	push	ds
	push	di
	mov	al, byte ptr es:[di+PK_BUFFER2]
	call	PACKET_DATA_AREA
	push	si
	call	TASK_DTA
	mov	di, si
	pop	si
	push	ds
	push	es
	pop	ds
	pop	es
	mov	cx, 2Bh
	call	COPY_BYTES
	push	ds
	push	es
	pop	ds
	pop	es
	pop	di
	pop	ds
@@1:	call	RELEASE_PACKET
	pop	es
	pop	ds
	ret
; INT21_4F_FIND_NEXT: INT 21h function 4Fh (from INT21_TABLE).
INT21_4F_FIND_NEXT:	push	ds
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	cx, 40h
	call	ATTACH_BUFFER2
	push	ds
	push	di
	mov	di, si
	call	TASK_DTA
	xor	cx, cx
	mov	cx, 2Bh
	call	COPY_BYTES
	pop	di
	pop	ds
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_FIND_NEXT
	call	FRAME_TO_PACKET
	call	SEND_AND_WAIT
	call	PACKET_TO_FRAME
	test	word ptr [bp+FR_FLAGS], 1
	jne	@@1
	push	ds
	push	di
	mov	al, byte ptr es:[di+PK_BUFFER2]
	call	PACKET_DATA_AREA
	push	si
	call	TASK_DTA
	mov	di, si
	pop	si
	push	ds
	push	es
	pop	ds
	pop	es
	mov	cx, 2Bh
	call	COPY_BYTES
	push	ds
	push	es
	pop	ds
	pop	es
	pop	di
	pop	ds
@@1:	call	RELEASE_PACKET
	pop	ds
	ret

; FRAME_TO_PACKET, PACKET_TO_FRAME: the caller's registers copied into a request packet, and the
; answer's back into the frame.
FRAME_TO_PACKET:	push	ax
	mov	ax, word ptr [bp+FR_AX]
	mov	word ptr es:[di+PK_AX], ax
	mov	ax, word ptr [bp+FR_BX]
	mov	word ptr es:[di+PK_BX], ax
	mov	ax, word ptr [bp+FR_CX]
	mov	word ptr es:[di+PK_CX], ax
	mov	ax, word ptr [bp+FR_DX]
	mov	word ptr es:[di+PK_DX], ax
	mov	ax, word ptr [bp+FR_FLAGS]
	mov	word ptr es:[di+PK_REG_FLAGS], ax
	pop	ax
	ret
; PACKET_TO_FRAME: the answer's registers (and flags) copied from the packet into the REG_FRAME.
PACKET_TO_FRAME:	push	ax
	mov	ax, word ptr es:[di+PK_AX]
	mov	word ptr [bp+FR_AX], ax
	mov	ax, word ptr es:[di+PK_BX]
	mov	word ptr [bp+FR_BX], ax
	mov	ax, word ptr es:[di+PK_CX]
	mov	word ptr [bp+FR_CX], ax
	mov	ax, word ptr es:[di+PK_DX]
	mov	word ptr [bp+FR_DX], ax
	mov	ah, byte ptr es:[di+PK_REG_FLAGS]
	mov	byte ptr [bp+FR_FLAGS], ah
	pop	ax
	ret
; INT21_3E_CLOSE: INT 21h function 3Eh (from INT21_TABLE).
INT21_3E_CLOSE	equ	$
	cmp	word ptr [bp+FR_BX], 4000h
	jne	@@1
	and	word ptr [bp+FR_FLAGS], -2
	ret
@@1:	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	cmp	byte ptr ds:[KD_REAL_PSP_MODE], 0
	jne	@@2
	cmp	word ptr [bp+FR_BX], 4
	jg	@@2
	pop	ds
	and	word ptr [bp+FR_FLAGS], -2
	ret
@@2:	pop	ds
	call	PASS_TO_DOS
	ret

; PASS_TO_DOS: a DOS call passed to the base (request RQ_DOS_CALL, DF_REGS) with the caller's AX,
; BX, CX, DX and flags, and the answer's copied back.
PASS_TO_DOS:	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_REGS
	call	FRAME_TO_PACKET
	call	SEND_AND_WAIT
	call	PACKET_TO_FRAME
	call	RELEASE_PACKET
	ret
; PASS_TO_DOS_CRITICAL: Passes a DOS call to the base (request RQ_DOS_CALL, DF_REGS) with the caller's
; registers, marked critical. The answer is copied back into the frame only when no critical
; error occurred.
PASS_TO_DOS_CRITICAL	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_REGS
	call	FRAME_TO_PACKET
	call	SEND_FAIL_ON_CRITICAL
	jb	@@1
	call	PACKET_TO_FRAME
@@1:	call	RELEASE_PACKET
	ret
; INT21_60_TRUENAME: INT 21h function 60h (from INT21_TABLE). Bugs: with the root as the current
; directory DOS 47h gives "", and a second '\' is added ((*1): "C:\\NAME"); and for "X:name" the
; current directory of the default drive is used (DL 0 at (*2)), not drive X's.
INT21_60_TRUENAME	equ	$
	mov	es, word ptr [bp+FR_ES]	; (*3)
	mov	di, word ptr [bp+FR_DI]
	mov	si, word ptr [bp+FR_SI]
	cld
	mov	al, byte ptr [si+1]
	cmp	al, 3Ah
	jne	@@2
	lodsb
	nop
	stosb
	nop
	lodsb
	nop
	stosb
	nop
	jmp	@@3
@@2:	mov	ah, 19h
	call	DOS_INT21
	add	al, 41h
	stosb
	nop
	mov	al, 3Ah
	stosb
	nop
@@3:	mov	al, byte ptr [si]
	cmp	al, 5Ch
	je	@@4
	mov	al, 5Ch
	stosb
	nop
	push	ds
	push	si
	push	es
	pop	ds
	mov	si, di
	xor	dl, dl	; (*2)
	mov	ah, 47h
	call	DOS_INT21
	pop	si
	pop	ds
	xor	al, al
	mov	cx, 0FFFFh
	repne scasb
	nop
	dec	di	; (*1)
	mov	al, 5Ch
	stosb
	nop
@@4:	lodsb
	nop
	stosb
	nop
	cmp	al, 0
	jne	@@4
	ret
; INT21_59_EXT_ERROR: INT 21h function 59h (from INT21_TABLE).
INT21_59_EXT_ERROR	equ	$
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_EXT_ERROR
	call	FRAME_TO_PACKET
	call	SEND_AND_WAIT
	call	PACKET_TO_FRAME
	call	RELEASE_PACKET
	ret
; INT21_5C_LOCK: INT 21h function 5Ch (from INT21_TABLE).
INT21_5C_LOCK	equ	$
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_LOCK
	call	FRAME_TO_PACKET
	mov	ax, word ptr [bp+FR_DI]
	mov	word ptr es:[di+PK_DI], ax
	mov	ax, word ptr [bp+FR_SI]
	mov	word ptr es:[di+PK_SI], ax
	call	SEND_AND_WAIT
	call	PACKET_TO_FRAME
	mov	ax, word ptr es:[di+PK_DI]
	mov	word ptr [bp+FR_DI], ax
	mov	ax, word ptr es:[di+PK_SI]
	mov	word ptr [bp+FR_SI], ax
	call	RELEASE_PACKET
	ret
; INT21_PASS_REGISTERS: INT 21h functions 02h, 04h, 05h, 0Dh, 2Eh (from INT21_TABLE).
INT21_PASS_REGISTERS	equ	$
@@5:	mov	al, PF_REQUEST
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_REGS_IN
	call	FRAME_TO_PACKET
	call	SEND_AND_WAIT
	ret
; DOS_DIRECT_CONSOLE_IO: DOS function 06h, direct console I/O. When DL is FFh (input) the call
; goes through PASS_TO_DOS so the result comes back. Otherwise the output request is sent
; without waiting for an answer.
DOS_DIRECT_CONSOLE_IO	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	dx, word ptr [bp+FR_DX]
	cmp	dl, 0FFh
	jne	@@6
	call	PASS_TO_DOS
	jmp	@@7
@@6:	call	@@5
@@7:	ret
; INT21_52_LIST_OF_LISTS: INT 21h function 52h (from INT21_TABLE).
INT21_52_LIST_OF_LISTS:	ret
; INT21_FUNC_5E_HANDLER: INT 21h function 5Eh (network machine name and printer setup). AL 0 gets
; the machine name (request RQ_DOS_CALL, DF_BUFFER) and copies it to DS:DX when CH is nonzero. AL 2
; sends CX bytes of setup string from DS:SI (function 0Eh). AL 3 gets the setup string (function
; 0Fh) and copies CX bytes of it to DS:DI, not ES:DI (a bug: FR_ES is not loaded after the exchange
; at (*1)). For any other AL, PK_FUNCTION is never set, so the packet goes out with its last user's
; function number (a bug).
INT21_FUNC_5E_HANDLER:	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	call	FRAME_TO_PACKET
	mov	cx, 40h
	call	ATTACH_BUFFER
	mov	ax, word ptr [bp+FR_AX]
	push	ax
	cmp	al, 0
	jne	@@1
	mov	word ptr es:[di+PK_FUNCTION], DF_BUFFER
	jmp	@@3
@@1:	cmp	al, 2
	jne	@@2
	mov	word ptr es:[di+PK_FUNCTION], DF_SET_PRINTER
	push	di
	push	si
	mov	di, si
	mov	si, word ptr [bp+FR_SI]
	xor	cx, cx
	mov	cx, word ptr [bp+FR_CX]
	call	COPY_BYTES
	pop	si
	pop	di
	jmp	@@3
@@2:	cmp	al, 3
	jne	@@3
	mov	word ptr es:[di+PK_FUNCTION], DF_GET_PRINTER
@@3:	call	SEND_AND_WAIT
	call	PACKET_TO_FRAME
	pop	ax
	cmp	al, 0
	je	@@4
	cmp	al, 3
	je	@@6
	jmp	@@7
@@4:	mov	cx, word ptr [bp+FR_CX]
	cmp	ch, 0
	je	@@5
	mov	al, 0
	call	COPY_PACKET_STRING
@@5:	jmp	@@7
@@6:	push	di
	push	si
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA_AREA
	push	ds	; (*1)
	push	es
	pop	ds
	pop	es
	mov	di, word ptr [bp+FR_DI]	; (*2)
	xor	cx, cx
	mov	cx, word ptr [bp+FR_CX]
	call	COPY_BYTES
	push	ds
	push	es
	pop	ds
	pop	es
	pop	si
	pop	di
@@7:	call	RELEASE_PACKET
	ret
; INT21_5F_REDIRECTION: INT 21h function 5Fh (from INT21_TABLE).
INT21_5F_REDIRECTION:	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_REDIRECTION
	call	FRAME_TO_PACKET
	mov	ax, word ptr [bp+FR_AX]
	push	ax
	push	di
	xor	cx, cx
	mov	cx, 80h
	call	ATTACH_BUFFER
	mov	di, si
	mov	si, word ptr [bp+FR_SI]
	call	COPY_BYTES
	pop	di
	mov	ax, word ptr [bp+FR_AX]
	cmp	al, 4
	jge	@@1
	push	di
	push	ds
	xor	cx, cx
	mov	cx, 80h
	call	ATTACH_BUFFER2
	mov	di, si
	mov	si, word ptr [bp+FR_DI]
	mov	ds, word ptr [bp+FR_ES]
	call	COPY_BYTES
	pop	ds
	pop	di
@@1:	call	SEND_AND_WAIT
	call	PACKET_TO_FRAME
	pop	ax
	cmp	al, 2
	je	@@2
	jmp	@@3
@@2:	push	di
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA_AREA
	push	ds
	push	es
	pop	ds
	pop	es
	mov	di, word ptr [bp+FR_SI]
	xor	cx, cx
	mov	cx, 80h
	call	COPY_BYTES
	push	ds
	push	es
	pop	ds
	pop	es
	pop	di
	push	di
	mov	al, byte ptr es:[di+PK_BUFFER2]
	call	PACKET_DATA_AREA
	push	ds
	push	es
	pop	ds
	pop	es
	mov	es, word ptr [bp+FR_ES]
	mov	di, word ptr [bp+FR_DI]
	xor	cx, cx
	mov	cx, 80h
	call	COPY_BYTES
	push	ds
	push	es
	pop	ds
	pop	es
	pop	di
@@3:	call	RELEASE_PACKET
	ret

; NOP_ROUTINE: does nothing; then the request senders that follow.
NOP_ROUTINE:	push	ax
	push	di
	pop	di
	pop	ax
	ret
; INT21_F5: INT 21h function F5h (from INT21_EXT_TABLE).
INT21_F5	equ	$
	mov	bx, word ptr [bp+FR_BX]
	mov	al, PF_REQUEST
	call	GET_PACKET
@@1:	cmp	bx, 0
	je	@@2
	mov	word ptr es:[di+PK_REQUEST], RQ_UNSUPPORTED
	mov	byte ptr es:[di+PK_FLAGS], PF_REQUEST
	call	SEND_AND_WAIT
	dec	bx
	jmp	@@1
@@2:	call	RELEASE_PACKET
	ret
; SET_MSW_FPU_BITS: Loads the machine status word with its MP and EM bits (bits 1 and 2) taken
; from the caller's AX and the other bits kept. It clears the caller's CF.
SET_MSW_FPU_BITS:	smsw	ax
	mov	bx, word ptr [bp+FR_AX]
	and	ax, 0FFF9h
	and	bx, 6
	or	ax, bx
	lmsw	ax
	and	word ptr [bp+FR_FLAGS], -2
	ret
; INT21_F6: INT 21h function F6h (from INT21_EXT_TABLE): the name table service
; (NAME_TABLE_REQUEST), called far through selector 100h (KSTUBS as code, as the IDT gates to
; INT_STUBS use it) as the INT 21h frame stands.
INT21_F6:	db	9Ah	; call far 100h:NAME_TABLE_REQUEST
	dw	offset NAME_TABLE_REQUEST, 100h
	ret
	db	0, 0, 0, 0, 0
; JUMP_TO_TASK: the far pointer jumped or called through: offset 0, then the TSS selector
JTT_TARGET	equ	-4
; JUMP_TO_TASK: a task switch to the TSS AX by a far jump, after DESCRIPTOR_NOT_BUSY has cleared its
; busy bit (and set DOS's PSP to the task's real mode PSP). The code after the jump runs only if the
; kernel's task is resumed here, which is an error: trace TM_TASK_START_FAILED, then a breakpoint
; when tracing is on, else trace TM_CANNOT_CONTINUE and ABORT_TO_KERNEL. After the breakpoint it
; falls into unlabelled code (*1) that calls the task AX as a nested task and, on the return, clears
; the busy bit of the task then current.
JUMP_TO_TASK:	push	bp
	mov	bp, sp
	sub	sp, 4
	call	DESCRIPTOR_NOT_BUSY
	mov	word ptr [bp+JTT_TARGET], 0
	mov	word ptr [bp+JTT_TARGET+2], ax
	jmp	dword ptr [bp+JTT_TARGET]
	TRACE	TM_TASK_START_FAILED
	call	TRACE_ENABLED
	jb	@@1
	TRACE	TM_CANNOT_CONTINUE
	jmp	ABORT_TO_KERNEL
@@1:	int	3
	push	ax	; (*1)
	push	bx
	push	es
	push	bp
	mov	bp, sp
	sub	sp, 4
	call	DESCRIPTOR_NOT_BUSY
	xor	bx, bx
	mov	word ptr [bp+JTT_TARGET], bx
	mov	word ptr [bp+JTT_TARGET+2], ax
	call	dword ptr [bp+JTT_TARGET]
	str	ax
	call	DESCRIPTOR_NOT_BUSY
	mov	sp, bp
	pop	bp
	pop	es
	pop	bx
	pop	ax
	ret

; DESCRIPTOR_NOT_BUSY: the busy bit of the TSS descriptor AX cleared (so it can be jumped to or
; loaded) and, unless the task is TASK_SPECIAL, DOS's current PSP set to the task's real mode PSP
; (SET_DOS_PSP with TASK_REAL_PSP; none when 0).
DESCRIPTOR_NOT_BUSY:	push	ax
	push	bx
	push	ds
	push	es
	push	si
	push	cx
	mov	cx, ax
	call	DESCRIPTOR_ADDRESS
	pop	cx
	and	byte ptr [si+D_ACCESS], 0FDh
	call	TASK_DATA_OF
	mov	es, word ptr cs:SEL_COMM_AREA
	cmp	byte ptr ds:[TASK_SPECIAL], 0
	je	@@1
	jmp	@@2
@@1:	mov	bx, word ptr ds:[TASK_REAL_PSP]
	call	SET_DOS_PSP
@@2:	pop	si
	pop	es
	pop	ds
	pop	bx
	pop	ax
	ret

; TASK_DTA, TASK_ENVIRONMENT, TASK_PSP: the current task's DTA (DS:SI), environment and PSP
; selectors.
TASK_DTA:	push	ax
	push	es
	mov	es, word ptr cs:SEL_COMM_AREA
	call	TASK_DATA
	mov	ax, word ptr ds:[TASK_DTA_SEL]
	mov	si, word ptr ds:[TASK_DTA_OFF]
	mov	ds, ax
	pop	es
	pop	ax
	ret

; SET_TASK_DTA: the current task's DTA set to DS:SI (TASK_DTA_SEL, TASK_DTA_OFF). For a
; TASK_SPECIAL task the segment is first copied into LDT entry 13h (MAKE_SELECTOR: DS's base, 64K,
; access 92h, the default size bit) and the DTA kept as 9Fh:SI.
SET_TASK_DTA:	push	ax
	push	es
	push	ds
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	ax, ds
	call	TASK_DATA
	cmp	byte ptr ds:[TASK_SPECIAL], 0
	je	@@1
	push	bx
	push	cx
	push	si
	push	ds
	mov	cx, ax
	call	DESCRIPTOR_ADDRESS
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	pop	ds
	push	13h
	push	10h
	push	ax
	push	bx
	push	1
	push	0
	push	92h
	push	1
	call	MAKE_SELECTOR
	pop	si
	pop	cx
	pop	bx
	mov	ax, 9Fh
@@1:	mov	word ptr ds:[TASK_DTA_SEL], ax
	mov	word ptr ds:[TASK_DTA_OFF], si
	pop	ds
	pop	es
	pop	ax
	ret
; TASK_ENVIRONMENT: the current task's environment selector in AX (SI 0).
TASK_ENVIRONMENT:	push	es
	push	ds
	mov	es, word ptr cs:SEL_COMM_AREA
	call	TASK_DATA
	mov	ax, word ptr ds:[TASK_ENV_SEL]
	xor	si, si
	pop	ds
	pop	es
	ret
; TASK_PSP: the current task's PSP selector in AX.
TASK_PSP:	push	es
	push	ds
	mov	es, word ptr cs:SEL_COMM_AREA
	call	TASK_DATA
	mov	ax, word ptr ds:[TASK_PSP_SEL]
	pop	ds
	pop	es
	ret

; TASK_DATA, TASK_LDT_DATA, TASK_GDT_ALIAS, TASK_DATA_OF: the data segment of the current task (its
; TSS selector + 8), its LDT alias, its GDT alias; the data of the task AX.
TASK_DATA:	push	ax
	str	ax
	add	ax, 8
	mov	ds, ax
	pop	ax
	ret
; TASK_LDT_DATA: DS = the current task's LDT alias (TASK_LDT_ALIAS).
TASK_LDT_DATA:	push	ax
	str	ax
	add	ax, 8
	mov	ds, ax
	mov	ds, word ptr ds:[TASK_LDT_ALIAS]
	pop	ax
	ret
; TASK_GDT_ALIAS: ES = the current task's second descriptor table (TASK_GDT_ALIAS_SEL).
TASK_GDT_ALIAS:	push	ax
	str	ax
	add	ax, 8
	mov	es, ax
	mov	es, word ptr es:[TASK_GDT_ALIAS_SEL]
	pop	ax
	ret
; TASK_DATA_OF: DS = the block of the task whose TSS selector is AX (AX plus 8).
TASK_DATA_OF:	push	ax
	add	ax, 8
	mov	ds, ax
	pop	ax
	ret
	mov	ds, ax
	mov	ds, word ptr ds:[TASK_LDT_ALIAS]
	ret
	mov	es, ax
	mov	es, word ptr es:[TASK_GDT_ALIAS_SEL]
	ret

CT_TSS	equ	-2	; CREATE_TASK: the new TSS selector (ALLOC_TSS)
CT_DATA	equ	-4	; the new task's data selector (its TASK_BLOCK)
CT_JUMP	equ	-8	; the far pointer to the new TSS (offset 0) jumped through
; CREATE_TASK: a new task made and made current: a task block (ALLOC_TSS) and its LDT
; (ALLOC_TASK_LDT, stored in T_LDT). Then the current TSS is made not busy, TR is loaded with the
; new TSS, and a far jump through it stores the registers into the new TSS and goes on as the new
; task (*1). Returns AX the new TSS and BX its data selector, no carry; carry on failure (a
; bug: when ALLOC_TASK_LDT fails, the task block and GDT entries ALLOC_TSS took are not given
; back, (*2)).
CREATE_TASK:	push	ds
	push	si
	push	bp
	mov	bp, sp
	sub	sp, 8
	call	ALLOC_TSS
	jae	@@1
	jmp	@@3
@@1:	mov	word ptr [bp+CT_TSS], ax
	mov	word ptr [bp+CT_DATA], bx
	mov	ds, word ptr [bp+CT_DATA]
	call	ALLOC_TASK_LDT
	jae	@@2
	jmp	@@3	; (*2)
@@2:	mov	word ptr ds:[T_LDT], ax
	str	ax
	push	cx
	mov	cx, ax
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	al, byte ptr [si+D_ACCESS]
	and	al, 0FDh
	mov	byte ptr [si+D_ACCESS], al
	xor	ax, ax
	mov	word ptr [bp+CT_JUMP], ax
	mov	ax, word ptr [bp+CT_TSS]
	mov	word ptr [bp+CT_JUMP+2], ax
	ltr	ax
	push	cx
	mov	cx, ax
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	al, byte ptr [si+D_ACCESS]
	and	al, 0FDh
	mov	byte ptr [si+D_ACCESS], al
; TR is already the new TSS (ltr above), so this jump stores the registers into it and loads them
; back: the code goes on at (*3) as the new task, whose TSS is now filled
	jmp	dword ptr [bp+CT_JUMP]	; (*1)
	db	90h
	mov	ax, word ptr [bp+CT_TSS]	; (*3)
	mov	bx, word ptr [bp+CT_DATA]
	clc
@@3:	mov	sp, bp
	pop	bp
	pop	si
	pop	ds
	ret

; TASK_STACK: SS:SP switched to the current task's stack: its saved T_SS:T_SP when T_SS is the
; task's own block, else its ring 0 stack T_SS0:T_SP0. DS is left the task's block (TASK_DATA); AX
; is lost (it carries the return address across).
TASK_STACK:	call	TASK_DATA
	mov	ax, ds
	cmp	ax, word ptr ds:[T_SS]
	jne	@@1
	pop	ax
	mov	ss, word ptr ds:[T_SS]
	mov	sp, word ptr ds:[T_SP]
	jmp	@@2
@@1:	pop	ax
	mov	ss, word ptr ds:[T_SS0]
	mov	sp, word ptr ds:[T_SP0]
@@2:	push	ax
	ret

R0_IP	equ	-0Ah	; the task's IP
R0_CS	equ	-8	; its CS
R0_FLAGS	equ	-6	; its flags
R0_SP	equ	-4	; its SP
R0_SS	equ	-2	; its SS
; R0_*: the interrupt frame a ring 3 task leaves at the top of its ring 0 stack, as offsets from
; T_SP0.
; TASK_OUTER_STACK: the task's outer SS (in DS), SP (BX) and flags (DX), from the frame on its ring 0
; stack; the code after it sets the same three.
TASK_OUTER_STACK:	push	cx
	xor	ax, ax
	xor	bx, bx
	mov	bx, word ptr ds:[T_SP0]
	mov	ax, word ptr ss:[bx+R0_SS]
	mov	ds, ax
	mov	dx, word ptr ss:[bx+R0_FLAGS]
	mov	bx, word ptr ss:[bx+R0_SP]
	pop	cx
	ret
	push	bx
	mov	bx, word ptr ds:[T_SP0]
	mov	word ptr ss:[bx+R0_SS], ax
	pop	word ptr ss:[bx+R0_SP]
	mov	word ptr ss:[bx+R0_FLAGS], dx
	ret

SLT_TSS	equ	-2	; SELECT_TASK: the TSS selector to load
SLT_DS	equ	-4	; the caller's DS, given back (0 if it was an LDT selector)
SLT_ES	equ	-6	; the caller's ES, likewise
; SELECT_TASK: the task AX made the current one: unless it already is, the busy bits of the current
; and the new TSS are cleared and TR is loaded with AX, so TASK_DATA and the rest find its block.
; The LDT is not loaded (LOAD_TASK_LDT usually follows). DS and ES are given back, but as 0 when
; they held LDT selectors.
SELECT_TASK:	push	ax
	push	bx
	push	si
	push	bp
	mov	bp, sp
	sub	sp, 6
	mov	word ptr [bp+SLT_TSS], ax
	mov	word ptr [bp+SLT_DS], ds
	mov	word ptr [bp+SLT_ES], es
	mov	es, word ptr cs:SEL_COMM_AREA
	str	bx
	cmp	ax, bx
	jne	@@1
	jmp	@@4
@@1:	xor	ax, ax
	test	word ptr [bp+SLT_DS], 4
	je	@@2
	mov	word ptr [bp+SLT_DS], ax
@@2:	test	word ptr [bp+SLT_ES], 4
	je	@@3
	mov	word ptr [bp+SLT_ES], ax
@@3:	push	cx
	mov	cx, bx
	call	DESCRIPTOR_ADDRESS
	pop	cx
	and	byte ptr [si+D_ACCESS], 0FDh
	push	cx
	mov	cx, word ptr [bp+SLT_TSS]
	call	DESCRIPTOR_ADDRESS
	pop	cx
	and	byte ptr [si+D_ACCESS], 0FDh
	ltr	word ptr [bp+SLT_TSS]
@@4:	mov	ds, word ptr [bp+SLT_DS]
	mov	es, word ptr [bp+SLT_ES]
	mov	sp, bp
	pop	bp
	pop	si
	pop	bx
	pop	ax
	ret
	ret
@@5:	ret	; (a third ret, not reached)

; LOAD_TASK_LDT: the current task's LDT loaded.
LOAD_TASK_LDT:	push	ds
	call	TASK_DATA
	lldt	word ptr ds:[T_LDT]
	pop	ds
	ret

ATS_BASE	equ	-4	; ALLOC_TSS: dword: the linear address of the new 5CFh-byte task block
ATS_TSS	equ	-6	; the TSS selector
ATS_DATA	equ	-8	; the data selector of the same block (the TSS selector plus 8)
; ALLOC_TSS: a task block allocated: 5CFh bytes of cleared linear memory (ALLOC_MAPPED) and two
; consecutive GDT entries (FIND_FREE_GDT): the TSS (access 81h) and a data descriptor on the same
; block (92h, the TSS selector plus 8). In the block it sets TASK_DATA_SELECTOR, TASK_KIND (6),
; T_SS0:T_SP0 and T_SS:T_SP (block:5C4h, SET_TASK_STACK), TASK_TWO_BYTES (79h), the IDT register
; (SIDT; selector 60h) and TASK_MEMORY_TOP (COMM_EXT_MEM_TOP times 16). Returns AX the TSS, BX the
; data selector, no carry; on failure what was taken is given back and it returns carry with AX
; the error.
ALLOC_TSS:	push	ds
	push	es
	push	si
	push	di
	push	bp
	mov	bp, sp
	sub	sp, 8
	xor	ax, ax
	mov	word ptr [bp+ATS_BASE], ax
	mov	word ptr [bp+ATS_BASE+2], ax
	mov	word ptr [bp+ATS_TSS], ax
	mov	word ptr [bp+ATS_DATA], ax
	mov	es, word ptr cs:SEL_COMM_AREA
	xor	ax, ax
	mov	bx, 5CFh
	call	ALLOC_MAPPED
	cmp	ax, 0
	je	@@1
	jmp	@@4
@@1:	mov	ax, cx
	mov	bx, dx
	mov	word ptr [bp+ATS_BASE], bx
	mov	word ptr [bp+ATS_BASE+2], ax
	mov	cx, 2
	call	FIND_FREE_GDT
	jae	@@2
	jmp	@@4
@@2:	mov	word ptr [bp+ATS_TSS], ax
	add	ax, 8
	mov	word ptr [bp+ATS_DATA], ax
	push	cx
	mov	cx, word ptr [bp+ATS_DATA]
	call	DESCRIPTOR_ADDRESS
	pop	cx
	push	ds
	pop	es
	mov	di, si
	push	cx
	mov	cx, word ptr [bp+ATS_TSS]
	call	DESCRIPTOR_ADDRESS
	pop	cx
	xor	ax, ax
	mov	byte ptr [si+D_LIMIT_HI], al
	mov	byte ptr es:[di+D_LIMIT_HI], al
	mov	byte ptr [si+D_ACCESS], 81h
	mov	byte ptr es:[di+D_ACCESS], 92h
	mov	bx, word ptr [bp+ATS_BASE]
	mov	ax, word ptr [bp+ATS_BASE+2]
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	mov	word ptr es:[di+D_BASE_LO], bx
	mov	byte ptr es:[di+D_BASE_MID], al
	mov	byte ptr es:[di+D_BASE_HI], ah
	xor	ax, ax
	mov	bx, 5CFh
	call	SET_DESCRIPTOR_LIMIT
	push	ds
	push	es
	pop	ds
	pop	es
	xchg	si, di
	call	SET_DESCRIPTOR_LIMIT
	push	ds
	push	es
	pop	ds
	pop	es
	xchg	si, di
	mov	ax, word ptr [bp+ATS_DATA]
	mov	ds, ax
	mov	word ptr ds:[TASK_DATA_SELECTOR], ax
	mov	byte ptr ds:[TASK_KIND], 6
	xor	bx, bx
	mov	bx, 5C4h
	mov	word ptr ds:[T_SS0], ax
	mov	word ptr ds:[T_SP0], bx
	mov	word ptr ds:[T_SS], ax
	mov	word ptr ds:[T_SP], bx
	mov	ax, word ptr [bp+ATS_TSS]
	call	SET_TASK_STACK
	mov	byte ptr ds:[TASK_TWO_BYTES], 79h
	mov	byte ptr ds:[TASK_TWO_BYTES+1], 79h
	sidt	fword ptr ds:[TASK_IDT_REGISTER]
	mov	ax, 60h
	mov	word ptr ds:[TASK_IDT_SELECTOR], ax
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	bx, word ptr es:[COMM_EXT_MEM_TOP]
	mov	ax, word ptr es:[COMM_EXT_MEM_TOP+2]
	push	cx
	mov	cl, 4
	call	SHL_32_B
	pop	cx
	mov	word ptr ds:[TASK_MEMORY_TOP], bx
	mov	word ptr ds:[TASK_MEMORY_TOP+2], ax
	mov	ax, word ptr [bp+ATS_TSS]
	mov	bx, word ptr [bp+ATS_DATA]
	clc
@@3:	mov	sp, bp
	pop	bp
	pop	di
	pop	si
	pop	es
	pop	ds
	ret
@@4:	push	ax
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	ax, word ptr [bp+ATS_TSS]
	call	CLEAR_ACCESS
	mov	ax, word ptr [bp+ATS_DATA]
	call	CLEAR_ACCESS
	mov	bx, word ptr [bp+ATS_BASE]
	mov	ax, word ptr [bp+ATS_BASE+2]
	mov	cx, ax
	or	cx, bx
	je	@@5
	xor	cx, cx
	mov	dx, 5CFh
	call	FREE_IF_ANY
@@5:	pop	ax
	stc
	jmp	@@3
ATL_LDT_BASE	equ	-4	; ALLOC_TASK_LDT: dword: the linear address of the new LDT
ATL_LDT_SEL	equ	-6	; the LDT's selector (an LDT descriptor, 82h)
ATL_ALIAS_SEL	equ	-8	; a data selector on the LDT (TASK_LDT_ALIAS)
ATL_SIZE	equ	-0Ch	; dword: the size of each table, LDT_ENTRY_COUNT times 8
ATL_GDT_BASE	equ	-10h	; dword: the linear address of the second table (TASK_GDT_ALIAS_SEL)
ATL_GDT_SEL	equ	-12h	; the second table's data selector
ATL_TASK_DS	equ	-14h	; the caller's DS, the new task's block
; ALLOC_TASK_LDT: the new task's LDT (DS its block): two tables of LDT_ENTRY_COUNT times 8 bytes
; allocated (ALLOC_MAPPED) and zeroed, and three consecutive GDT entries: the LDT descriptor (82h)
; and a data alias of it (92h, TASK_LDT_ALIAS) on the first table, and a data descriptor (92h,
; TASK_GDT_ALIAS_SEL) on the second, the SEG_INFO table. Returns AX the LDT selector, no carry;
; carry on failure (trace TM_LDT_TOO_LARGE when the tables would be 64K or more), with what was
; taken given back.
ALLOC_TASK_LDT:	push	es
	push	si
	push	di
	push	bp
	mov	bp, sp
	sub	sp, 14h
	xor	ax, ax
	mov	word ptr [bp+ATL_LDT_BASE], ax
	mov	word ptr [bp+ATL_LDT_BASE+2], ax
	mov	word ptr [bp+ATL_LDT_SEL], ax
	mov	word ptr [bp+ATL_ALIAS_SEL], ax
	mov	word ptr [bp+ATL_GDT_BASE], ax
	mov	word ptr [bp+ATL_GDT_BASE+2], ax
	mov	word ptr [bp+ATL_GDT_SEL], ax
	mov	word ptr [bp+ATL_TASK_DS], ds
	mov	es, word ptr cs:SEL_COMM_AREA
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	bx, word ptr ds:[LDT_ENTRY_COUNT]
	pop	ds
	mov	al, 3
	call	SHL_32
	mov	word ptr [bp+ATL_SIZE], bx
	mov	word ptr [bp+ATL_SIZE+2], ax
	call	ALLOC_MAPPED
	cmp	ax, 0
	je	@@1
	jmp	@@6
@@1:	mov	ax, cx
	mov	bx, dx
	mov	word ptr [bp+ATL_LDT_BASE], bx
	mov	word ptr [bp+ATL_LDT_BASE+2], ax
	mov	bx, word ptr [bp+ATL_SIZE]
	mov	ax, word ptr [bp+ATL_SIZE+2]
	call	ALLOC_MAPPED
	cmp	ax, 0
	je	@@2
	jmp	@@6
@@2:	mov	ax, cx
	mov	bx, dx
	mov	word ptr [bp+ATL_GDT_BASE], bx
	mov	word ptr [bp+ATL_GDT_BASE+2], ax
	mov	cx, 3
	call	FIND_FREE_GDT
	jae	@@3
	jmp	@@6
@@3:	mov	word ptr [bp+ATL_LDT_SEL], ax
	add	ax, 8
	mov	word ptr [bp+ATL_ALIAS_SEL], ax
	add	ax, 8
	mov	word ptr [bp+ATL_GDT_SEL], ax
	push	cx
	mov	cx, word ptr [bp+ATL_ALIAS_SEL]
	call	DESCRIPTOR_ADDRESS
	pop	cx
	push	ds
	pop	es
	mov	di, si
	push	cx
	mov	cx, word ptr [bp+ATL_LDT_SEL]
	call	DESCRIPTOR_ADDRESS
	pop	cx
	xor	ax, ax
	mov	byte ptr [si+D_LIMIT_HI], al
	mov	byte ptr es:[di+D_LIMIT_HI], al
	mov	bx, word ptr [bp+ATL_LDT_BASE]
	mov	ax, word ptr [bp+ATL_LDT_BASE+2]
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	mov	word ptr es:[di+D_BASE_LO], bx
	mov	byte ptr es:[di+D_BASE_MID], al
	mov	byte ptr es:[di+D_BASE_HI], ah
	mov	bx, word ptr [bp+ATL_SIZE]
	mov	ax, word ptr [bp+ATL_SIZE+2]
	call	SET_DESCRIPTOR_LIMIT
	push	ds
	push	es
	pop	ds
	pop	es
	xchg	si, di
	call	SET_DESCRIPTOR_LIMIT
	push	ds
	push	es
	pop	ds
	pop	es
	xchg	si, di
	mov	byte ptr [si+D_ACCESS], 82h
	mov	byte ptr es:[di+D_ACCESS], 92h
	push	cx
	mov	cx, word ptr [bp+ATL_GDT_SEL]
	call	DESCRIPTOR_ADDRESS
	pop	cx
	xor	ax, ax
	mov	byte ptr [si+D_LIMIT_HI], al
	mov	bx, word ptr [bp+ATL_GDT_BASE]
	mov	ax, word ptr [bp+ATL_GDT_BASE+2]
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	mov	bx, word ptr [bp+ATL_SIZE]
	mov	ax, word ptr [bp+ATL_SIZE+2]
	call	SET_DESCRIPTOR_LIMIT
	mov	byte ptr [si+D_ACCESS], 92h
	mov	bx, word ptr [bp+ATL_SIZE]
	mov	ax, word ptr [bp+ATL_SIZE+2]
	cmp	ax, 0
	je	@@4
	TRACE	TM_LDT_TOO_LARGE
	jmp	@@6
@@4:	xor	cx, cx
	mov	cx, bx
	mov	ds, word ptr [bp+ATL_ALIAS_SEL]
	push	ds
	pop	es
	xor	di, di
	xor	ax, ax
	call	FILL_BYTES
	mov	bx, word ptr [bp+ATL_SIZE]
	mov	ax, word ptr [bp+ATL_SIZE+2]
	xor	cx, cx
	mov	cx, bx
	mov	ax, word ptr [bp+ATL_GDT_SEL]
	mov	ds, ax
	push	ds
	pop	es
	xor	di, di
	xor	ax, ax
	call	FILL_BYTES
	mov	ds, word ptr [bp+ATL_TASK_DS]
	mov	ax, word ptr [bp+ATL_ALIAS_SEL]
	mov	word ptr ds:[TASK_LDT_ALIAS], ax
	mov	ax, word ptr [bp+ATL_GDT_SEL]
	mov	word ptr ds:[TASK_GDT_ALIAS_SEL], ax
	mov	ax, word ptr [bp+ATL_LDT_SEL]
	clc
@@5:	mov	sp, bp
	pop	bp
	pop	di
	pop	si
	pop	es
	ret
@@6:	mov	es, word ptr cs:SEL_COMM_AREA
	push	ax
	mov	ax, word ptr [bp+ATL_LDT_SEL]
	call	CLEAR_ACCESS
	mov	ax, word ptr [bp+ATL_GDT_SEL]
	call	CLEAR_ACCESS
	mov	ax, word ptr [bp+ATL_ALIAS_SEL]
	call	CLEAR_ACCESS
	mov	bx, word ptr [bp+ATL_LDT_BASE]
	mov	ax, word ptr [bp+ATL_LDT_BASE+2]
	mov	cx, ax
	or	cx, bx
	je	@@7
	mov	cx, word ptr [bp+ATL_SIZE+2]
	mov	dx, word ptr [bp+ATL_SIZE]
	call	FREE_IF_ANY
@@7:	mov	bx, word ptr [bp+ATL_GDT_BASE]
	mov	ax, word ptr [bp+ATL_GDT_BASE+2]
	mov	cx, ax
	or	cx, bx
	je	@@8
	mov	cx, word ptr [bp+ATL_SIZE+2]
	mov	dx, word ptr [bp+ATL_SIZE]
	call	FREE_IF_ANY
@@8:	pop	ax
	stc
	jmp	@@5

SWT_TASK	equ	-2	; DESTROY_TASK: the task AX, whose selectors and memory are freed
SWT_PREV	equ	-4	; the task current on entry, made current again at the end
; DESTROY_TASK: the task AX disposed of: its LDT entries, real mode PSP, LDT alias, GDT alias, LDT,
; TSS and data pages freed, then the previous task made current again (KSERVE_END_TASK ends a task
; so).
DESTROY_TASK:	push	bx
	push	cx
	push	dx
	push	bp
	mov	bp, sp
	sub	sp, 8
	mov	word ptr [bp+SWT_TASK], ax
	str	word ptr [bp+SWT_PREV]
	call	SELECT_TASK
	call	LOAD_TASK_LDT
	call	TASK_DATA
	xor	ax, ax
	call	JOIN_LOCK
	mov	es, word ptr cs:SEL_COMM_AREA
	call	REMOVE_TASK_MOUSE_HANDLER
	call	FREE_RESERVED_SELECTORS
	mov	es, word ptr cs:SEL_COMM_AREA
	call	TASK_DATA
	mov	cx, word ptr ds:[TASK_LDT_TOP]
	shr	cx, 3
	inc	cx
	call	TASK_LDT_DATA
	mov	ax, ds
	or	ax, ax
	je	@@2
	call	TASK_GDT_ALIAS
	xor	dx, dx
@@1:	mov	ax, dx
	call	FREE_SELECTOR
	inc	dx
	loop	@@1
	xor	ax, ax
	mov	es, ax
	mov	ds, ax
@@2:	xor	ax, ax
	mov	ds, ax
	mov	es, word ptr cs:SEL_COMM_AREA
	call	CLEAR_EXCEPTION_OWNER
	mov	bx, word ptr [bp+SWT_TASK]
	cmp	bx, word ptr es:[COMM_FPU_OWNER]
	jne	@@3
	clts
	fninit
	mov	word ptr es:[COMM_FPU_OWNER], 0
@@3:	mov	ax, word ptr [bp+SWT_TASK]
	call	TASK_DATA_OF
	call	FREE_TASK_REAL_PSP
	mov	ax, word ptr [bp+SWT_TASK]
	call	TASK_DATA_OF
	mov	ax, word ptr ds:[TASK_LDT_ALIAS]
	call	CLEAR_ACCESS
	mov	ax, word ptr ds:[TASK_GDT_ALIAS_SEL]
	call	FREE_SEGMENT_PAGES
	mov	ax, word ptr ds:[T_LDT]
	call	FREE_SEGMENT_PAGES
	mov	ax, word ptr [bp+SWT_TASK]
	call	CLEAR_ACCESS
	mov	ax, word ptr ds:[TASK_DATA_SELECTOR]
	xor	bx, bx
	mov	ds, bx
	call	FREE_SEGMENT_PAGES
	mov	ax, word ptr [bp+SWT_PREV]
	call	SELECT_TASK
	call	LOAD_TASK_LDT
	mov	ax, 1
	call	JOIN_LOCK
	xor	ax, ax
	mov	sp, bp
	pop	bp
	pop	dx
	pop	cx
	pop	bx
	ret

; FIND_FREE_GDT: CX consecutive free GDT entries (below 400h; AX the first), error 1Dh "No GDT
; selectors available".
FIND_FREE_GDT:	push	bx
	push	dx
	push	di
	mov	di, cx
	xor	ax, ax
	xor	dx, dx
@@1:	add	ax, 8
	cmp	ax, 400h
	jl	@@2
	mov	ax, 1Dh
	stc
	jmp	@@7
@@2:	lar	bx, ax
	jne	@@3
	jmp	@@5
@@3:	cmp	dx, 0
	jne	@@4
	mov	dx, ax
@@4:	dec	cx
	jcxz	@@6
	jmp	@@1
@@5:	xor	dx, dx
	mov	cx, di
	jmp	@@1
@@6:	mov	ax, dx
	clc
@@7:	pop	di
	pop	dx
	pop	bx
	ret

; FREE_SEGMENT_PAGES: the linear memory of the segment AX given back (FREE_IF_ANY with its base and
; its size from DESCRIPTOR_LIMIT) and its descriptor cleared (CLEAR_ACCESS); nothing for selector 0.
FREE_SEGMENT_PAGES:	cmp	ax, 0
	jne	@@1
	ret
@@1:	push	ds
	push	es
	push	ax
	mov	es, word ptr cs:SEL_COMM_AREA
	push	cx
	mov	cx, ax
	call	DESCRIPTOR_ADDRESS
	pop	cx
	call	DESCRIPTOR_LIMIT
	mov	cx, ax
	mov	dx, bx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	call	FREE_IF_ANY
	pop	ax
	call	CLEAR_ACCESS
	pop	es
	pop	ds
	ret

; CLEAR_ACCESS: the descriptor of the selector AX made unusable (access byte 0).
CLEAR_ACCESS:	push	ds
	push	si
	cmp	ax, 0
	je	@@1
	push	cx
	mov	cx, ax
	call	DESCRIPTOR_ADDRESS
	pop	cx
	xor	bl, bl
	mov	byte ptr [si+D_ACCESS], bl
@@1:	pop	si
	pop	ds
	ret
@@2:	ret	; (not reached)

; FREE_TASK_REAL_PSP: the task's real mode PSP (TASK_REAL_PSP, 168h) ended (FREE_REAL_PSP), unless
; the task is TASK_SPECIAL or has none.
FREE_TASK_REAL_PSP:	push	cx
	push	si
	push	bx
	cmp	byte ptr ds:[TASK_SPECIAL], 0
	je	@@1
	jmp	@@2
@@1:	mov	bx, word ptr ds:[TASK_REAL_PSP]
	cmp	bx, 0
	je	@@2
	call	FREE_REAL_PSP
@@2:	pop	bx
	pop	si
	pop	cx
	ret
	ret	; (not reached)
; UNUSED_SET_DOS_PSP: not called: DOS's current PSP set (SET_DOS_PSP) to the word at [SI+2],
; unless CHECK_STUB (a bare ret, so whatever carry the caller had) says no.
UNUSED_SET_DOS_PSP:	push	bx
	push	cx
	push	si
	call	CHECK_STUB
	jb	@@4
	mov	bx, word ptr [si+2]
	call	SET_DOS_PSP
@@4:	pop	si
	pop	cx
	pop	bx
	ret
CHECK_STUB:	ret	; an empty check: returns the caller's carry

; SET_DOS_PSP, CREATE_REAL_PSP, FREE_REAL_PSP: DOS's current PSP set to BX through the driver
; (request RQ_DOS_CALL, DF_REGS_IN, DOS 50h; nothing when BX is 0), and a real mode PSP made or
; ended by the driver (request 20h).
SET_DOS_PSP:	push	ax
	push	es
	push	di
	mov	es, word ptr cs:SEL_COMM_AREA
	cmp	bx, 0
	je	@@1
	mov	al, PF_REQUEST
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_REGS_IN
	mov	ah, 50h
	xor	al, al
	mov	word ptr es:[di+PK_AX], ax
	mov	word ptr es:[di+PK_BX], bx
	call	SEND_AND_WAIT
@@1:	pop	di
	pop	es
	pop	ax
	ret
; CREATE_REAL_PSP: request RQ_REAL_PSP, function 1: the driver allocates 10h paragraphs, makes a
; child PSP there (DOS 55h) and, when AH was nonzero (PK_AX 1), makes it current (50h); AX = its
; segment, 0 when DOS had no memory. BX is kept.
CREATE_REAL_PSP:	push	es
	push	di
	push	bx
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_REAL_PSP
	mov	word ptr es:[di+PK_FUNCTION], 1
	cmp	ah, 0
	jne	@@1
	mov	word ptr es:[di+PK_AX], 0
	jmp	@@2
@@1:	mov	word ptr es:[di+PK_AX], 1
@@2:	call	SEND_AND_WAIT
	mov	ax, word ptr es:[di+PK_AX]
	call	RELEASE_PACKET
	mov	bx, ax
	pop	bx
	pop	di
	pop	es
	ret
; FREE_REAL_PSP: request RQ_REAL_PSP, function 2: the real mode PSP BX ended by the driver (its module
; slots closed, then DOS 4Ch from it, its block freed).
FREE_REAL_PSP:	push	es
	push	di
	push	ax
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	al, PF_REQUEST
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_REAL_PSP
	mov	word ptr es:[di+PK_FUNCTION], 2
	mov	word ptr es:[di+PK_AX], bx
	call	SEND_AND_WAIT
	pop	ax
	pop	di
	pop	es
	ret

; FREE_RESERVED_SELECTORS: the task's reserved GDT selectors (the 4 words at 188h,
; TASK_RESERVED_SELS, made by INT21_E8 subfunction 6) given back: each nonzero one's memory freed
; and its descriptor cleared (FREE_SEGMENT_PAGES); the words are not cleared. A bug:
; FREE_SEGMENT_PAGES does not keep BX or SI, so after the first nonzero entry the loop goes on from
; a wrong place.
FREE_RESERVED_SELECTORS:	push	ds
	push	es
	mov	es, word ptr cs:SEL_COMM_AREA
	call	TASK_DATA
	mov	si, 188h
	xor	bx, bx
@@1:	cmp	bx, 8	; (*1)
	jge	@@3
	cmp	word ptr [bx+si], 0
	je	@@2
	mov	ax, word ptr [bx+si]
	call	FREE_SEGMENT_PAGES
@@2:	add	bx, 2
	jmp	@@1
@@3:	pop	es
	pop	ds
	ret
	db	8 dup (0)
; INT21_4B_EXEC: INT 21h function 4Bh (from INT21_TABLE).
INT21_4B_EXEC	equ	$
	mov	ax, word ptr [bp+FR_AX]
	cmp	al, 3
	jne	@@4
	call	RETURN_ERROR_8
	ret
	jmp	@@8	; (not reached)
@@4:	cmp	al, 0
	jb	@@5
	cmp	al, 1
	ja	@@5
	jmp	@@8
	jmp	@@8	; (not reached)
@@5:	cmp	al, 0FCh
	jne	@@6
	call	@@16
	ret
	jmp	@@8	; (not reached)
@@6:	cmp	al, 0FBh
	jne	@@7
	mov	ax, word ptr [bp+FR_DX]
	call	@@28
	ret
	jmp	@@8	; (not reached)
@@7:	cmp	al, 0FDh
	jb	@@8
	cmp	al, 0FFh
	ja	@@8
	jmp	@@8
	jmp	@@8	; (not reached)
@@8:	push	ds
	mov	si, word ptr [bp+FR_DX]
	xor	di, di
	mov	di, COMM_PROGRAM_NAME
	xor	al, al
	mov	cx, 40h
	call	COPY_UNTIL
	call	OPEN_PROGRAM_FILE
	cmp	ax, 0
	je	@@9
	pop	ds
	or	word ptr [bp+FR_FLAGS], 1
	mov	word ptr [bp+FR_AX], ax
	ret
@@9:	call	IDENTIFY_PROGRAM
	mov	ax, word ptr es:[COMM_PROGRAM_TYPE]
	cmp	ax, 5
	je	@@10
	cmp	ax, 4	; (*1)
	je	@@10
	cmp	ax, 6
	je	@@10
	jmp	@@11
@@10:	mov	byte ptr [bp+FR_AX], 0FDh
	jmp	INT21_4B_RUN_CHILD	; (*2)
@@11:	pop	ds
	call	@@15
	ret
	push	ds
	call	TASK_ENVIRONMENT
	mov	es, ax
	mov	di, si
@@12:	cmp	byte ptr es:[di], 0
	jne	@@13
	stc
	jmp	@@14
@@13:	mov	ds, word ptr cs:SEL_KERNEL_DATA
	xor	si, si
	nosmart
	lea	si, ds:[COMSPEC_NAME]
	smart
	mov	cx, 9
	repe cmpsb
	clc
	jcxz	@@14
	xor	al, al
	mov	cx, 0FFFFh
	repne scasb
	nop
	jmp	@@12
@@14:	dec	di
	pop	ds
	ret
@@15:	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	ah, 3Eh
	call	DOS_INT21
; @@16: the exec request passed to the base (2Ah) with the environment, name and tail in the buffer;
; its frame:
X4B_PACKET	equ	-2	; the packet's offset
X4B_BUFFER	equ	-4	; the packet buffer's offset
X4B_KIND	equ	-6	; the frame's FR_KIND (3: the parameter block holds real mode segments)
X4B_PARAM_SEG	equ	-8	; the caller's ES, the parameter block's segment
X4B_ENV_SEL	equ	-0Ah	; the environment's selector
X4B_ENV_OFF	equ	-0Eh	; the environment's offset (0)
X4B_NAME_SEG	equ	-10h	; the caller's DS, the program name's segment
X4B_NAME_OFF	equ	-14h	; the program name's offset (FR_DX)
X4B_TAIL_SEG	equ	-16h	; the command tail's segment
X4B_TAIL_OFF	equ	-1Ah	; the command tail's offset
X4B_WIDE	equ	-1Ch	; set to 0: when nonzero the tail offset is a dword (inferred)
@@16:	push	ds
	mov	ax, word ptr [bp+FR_IFLAGS]
	mov	cx, word ptr [bp+FR_KIND]
	mov	bx, word ptr [bp+FR_BX]
	mov	es, word ptr [bp+FR_ES]
	mov	dx, word ptr [bp+FR_DX]
	push	bp
	mov	bp, sp
	sub	sp, 1Ch
	mov	word ptr [bp+X4B_KIND], cx
	mov	word ptr [bp+X4B_NAME_OFF], dx
	mov	word ptr [bp+X4B_NAME_SEG], ds
	mov	word ptr [bp+X4B_PARAM_SEG], es
	mov	ds, word ptr [bp+X4B_PARAM_SEG]
	mov	word ptr [bp+X4B_WIDE], 0
	xor	di, di
	mov	word ptr [bp+X4B_ENV_OFF], di
	mov	ax, word ptr [bx]
	cmp	ax, 0
	jne	@@17
	call	TASK_ENVIRONMENT
	mov	word ptr [bp+X4B_ENV_SEL], ax
	jmp	@@19
@@17:	cmp	word ptr [bp+X4B_KIND], 3
	jne	@@18
	call	ALLOC_TASK_SELECTOR
	mov	word ptr [bp+X4B_ENV_SEL], cx
	jmp	@@19
@@18:	mov	word ptr [bp+X4B_ENV_SEL], ax
@@19:	inc	bx
	inc	bx
	xor	si, si
	cmp	word ptr [bp+X4B_WIDE], 0
	je	@@20
	mov	ax, word ptr [bx]
	mov	si, ax
	inc	bx
	inc	bx
	jmp	@@21
@@20:	mov	si, word ptr [bx]
@@21:	mov	word ptr [bp+X4B_TAIL_OFF], si
	inc	bx
	inc	bx
	mov	ax, word ptr [bx]
	mov	word ptr [bp+X4B_TAIL_SEG], ax
	mov	es, word ptr cs:SEL_COMM_AREA
	xor	di, di
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr [bp+X4B_PACKET], di
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_EXEC
	mov	cx, 800h
	call	ATTACH_BUFFER
	mov	word ptr [bp+X4B_BUFFER], si
	mov	di, word ptr [bp+X4B_BUFFER]
	mov	ds, word ptr [bp+X4B_ENV_SEL]
	mov	si, word ptr [bp+X4B_ENV_OFF]
	cld
@@22:	lodsb
	nop
	stosb
	or	ah, al
	je	@@23
	mov	ah, al
	jmp	@@22
@@23:	mov	ds, word ptr [bp+X4B_NAME_SEG]
	mov	si, word ptr [bp+X4B_NAME_OFF]
	cld
@@24:	lodsb
	nop
	stosb
	cmp	al, 0
	jne	@@24
	stosb
	mov	ds, word ptr [bp+X4B_TAIL_SEG]
	mov	si, word ptr [bp+X4B_TAIL_OFF]
	cld
	lodsb
	nop
	stosb
	xor	ch, ch
	mov	cl, al
	or	cl, cl
	je	@@26
@@25:	lodsb
	nop
	stosb
	loop	@@25
@@26:	mov	ax, 0Dh
	stosw
	cmp	word ptr [bp+X4B_KIND], 3
	jne	@@27
	mov	cx, word ptr [bp+X4B_ENV_SEL]
	call	FREE_TASK_SELECTOR
	mov	cx, word ptr [bp+X4B_TAIL_SEG]
	call	FREE_TASK_SELECTOR
@@27:	mov	ax, di
	sub	ax, word ptr [bp+X4B_BUFFER]
	mov	di, word ptr [bp+X4B_PACKET]
	mov	word ptr es:[di+PK_AX], ax
	mov	sp, bp
	pop	bp
	mov	ax, word ptr [bp+FR_FLAGS]
	mov	word ptr es:[di+PK_REG_FLAGS], ax
	call	SEND_AND_WAIT
	mov	ax, word ptr es:[di+PK_AX]
	mov	word ptr [bp+FR_AX], ax
	push	ds
	call	TASK_DATA
	mov	word ptr ds:[TASK_EXIT_CODE], ax
	pop	ds
	mov	ax, word ptr es:[di+PK_REG_FLAGS]
	mov	word ptr [bp+FR_FLAGS], ax
	call	RELEASE_PACKET
	pop	ds
	ret
@@28:	push	ds
	call	TASK_DATA
	cmp	word ptr [bp+FR_DX], 0
	jne	@@29
	and	word ptr ds:[TASK_FLAGS], -9
	jmp	@@30
@@29:	or	word ptr ds:[TASK_FLAGS], 8
@@30:	pop	ds
	ret
	db	0Eh dup (0)
; GP_FAULT_HANDLER: Handler for interrupt 0Dh. With the stack at the task's base it reflects
; hardware IRQ 5 (vector offset 34h). Otherwise, for a general protection fault, it first tries
; FIX_SELECTOR_FAULT when FIX_SELECTOR_FAULT_ON is set, then runs a user handler if one is installed
; in VECTOR_THUNKS, or prints GP at CS:IP and the error code; then with option bit 10h it saves the
; task's state and stops the program with exit reason 10Dh (STOP_PROGRAM), without it it traces
; TM_PROTECTION_VIOLATION and TM_CANNOT_CONTINUE and goes to ABORT_TO_KERNEL (the int 3 after
; TRACE_ENABLED cannot be reached).
GP_FAULT_HANDLER	equ	$	; (an equate: a label would end the routine's @@ scope)
	cld
	push	ds
	call	TASK_DATA
	cmp	sp, word ptr ds:[TASK_BASE_SP]
	pop	ds
	jne	@@31
	push	bx
	mov	bx, 34h
	jmp	REFLECT_IRQ_IRET
GPF_DS	equ	2	; GP_FAULT_HANDLER, BP after its pushes (BP, DS, SI, BX, AX): the DS pushed
GPF_ERROR	equ	0Ah	; the fault's error code
GPF_IP	equ	0Ch	; the faulting IP
GPF_CS	equ	0Eh	; the faulting CS
@@31:	push	ax
	push	bx
	push	si
	push	ds
	push	bp
	mov	bp, sp
	cmp	word ptr cs:FIX_SELECTOR_FAULT_ON, 0
	je	@@32
	call	FIX_SELECTOR_FAULT
@@32:	xor	si, si
	mov	si, 68h
	cmp	byte ptr cs:[si+VECTOR_THUNKS], 0
	je	@@34
	test	word ptr [bp+GPF_CS], 4
	jne	@@33
	mov	cx, word ptr [bp+GPF_ERROR]
	push	ds
	call	TASK_DATA
	mov	bp, word ptr ds:[TASK_CALL_FRAME]
	mov	bx, word ptr [bp+FR_BP]
	pop	ds
	mov	bp, 3EAh
	mov	word ptr [bp+GPF_DS], 0
	lea	sp, [bp]
	mov	word ptr [bp], bx
	mov	word ptr [bp+GPF_ERROR], cx
@@33:	jmp	REFLECT_FAULT_TO_THUNK
@@34:	mov	ax, word ptr [bp+GPF_CS]
	mov	bx, word ptr [bp+GPF_IP]
	push	cx
	push	dx
	mov	dx, offset MSG_GP_AT
	call	PRINT_DOLLAR
	pop	dx
	mov	cx, ax
	call	PRINT_HEX
	mov	cx, bx
	call	PRINT_HEX
	pop	cx
	mov	ax, word ptr [bp+GPF_ERROR]
	push	cx
	push	dx
	mov	dx, offset MSG_EC
	call	PRINT_DOLLAR
	pop	dx
	mov	cx, ax
	call	PRINT_HEX
	push	dx
	mov	dx, offset MSG_GP_AT_END
	call	PRINT_DOLLAR
	pop	dx
	pop	cx
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	test	word ptr ds:[KD_OPTION_FLAGS], TRO_MESSAGES
	jne	@@36
	push	word ptr [bp+GPF_CS]
	push	0
	push	word ptr [bp+GPF_IP]
	TRACE	TM_PROTECTION_VIOLATION, 6
	call	TRACE_ENABLED
	jb	@@35
	TRACE	TM_CANNOT_CONTINUE
	jmp	ABORT_TO_KERNEL
@@35:	int	3
@@36:	pop	bp
	pop	ds
	pop	si
	pop	bx
	pop	ax
	call	SAVE_TASK_STATE
	mov	word ptr es:[COMM_EXIT_REASON], 10Dh
	jmp	STOP_PROGRAM
	db	0Ch dup (0)
; KERNEL_MAIN_LOOP: where start-up ends: the exception table initialised, then the base's requests
; answered for ever (WAIT_ANSWER).
KERNEL_MAIN_LOOP:	call	EXCEPTION_TABLE_INIT
@@1:	call	WAIT_ANSWER
	jmp	@@1
; KSERVE_RUN_TASK: base request KRQ_RUN_TASK, the client task's control: PK_FUNCTION picks the
; function: 3 loads a program (MSW's MP/EM set for the coprocessor, TASK_REAL_PSP = PK_BX,
; KD_EXEC_EXTRA_SIZE = PK_CX the environment size, LOAD_PROGRAM with a new task, the running count
; raised), 4 runs the client task (IOPL 3, no trap flag), 5 single steps it (trap flag set), 6 and 7
; copy memory for the driver (COPY_LINEAR_TO_REAL, COPY_REAL_TO_LINEAR), 8 fills its environment
; (COPY_TO_ENVIRONMENT), 9 destroys it (PROGRAM_ENDED); 1 and 2 do nothing, others give exit reason
; 1. With option flag 40h it prints the function in hex and waits (not for 2, 6, 7).
; COMM_EXIT_REASON goes back in PK_AX.
KSERVE_RUN_TASK	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	byte ptr es:[COMM_STOPPING], 0
	mov	ax, word ptr es:[COMM_CLIENT_TSS]
	mov	word ptr es:[COMM_EXIT_REASON], 0
	push	di
	push	es
	mov	bx, word ptr es:[di+PK_FUNCTION]
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	test	word ptr ds:[KD_OPTION_FLAGS], TRO_COMMANDS
	jne	@@2
	jmp	@@8
@@2:	cmp	bl, 6
	jne	@@3
	jmp	@@8
@@3:	cmp	bl, 7
	jne	@@4
	jmp	@@8
@@4:	cmp	bl, 2
	jne	@@5
	jmp	@@8
@@5:	push	cx
	push	dx
	mov	dx, offset MSG_COMMAND
	call	PRINT_DOLLAR
	pop	dx
	mov	cx, bx
	call	PRINT_HEX
	push	dx
	mov	dx, offset MSG_COMMAND_END
	call	PRINT_DOLLAR
	pop	dx
	pop	cx
	push	ax
	push	cx
	mov	ax, 5
@@6:	xor	cx, cx
@@7:	loop	@@7
	dec	ax
	jne	@@6
	pop	cx
	pop	ax
@@8:	mov	word ptr ds:[DISPATCH_SAVED_SS], ss
	mov	word ptr ds:[DISPATCH_SAVED_SP], sp
	cmp	bl, 6
	jne	@@9
	call	COPY_LINEAR_TO_REAL
	jmp	RETURN_TO_DISPATCH
@@9:	cmp	bl, 7
	jne	@@10
	call	COPY_REAL_TO_LINEAR
	jmp	RETURN_TO_DISPATCH
@@10:	cmp	bl, 5
	jne	@@11
	call	RETURN_NOW
	call	TASK_DATA_OF
	call	SET_IOPL
	or	word ptr ds:[T_FLAGS], 100h
	jmp	JUMP_TO_TASK
	jmp	RETURN_TO_DISPATCH
@@11:	cmp	bl, 3
	jne	@@14
	smsw	ax
	and	ax, 0FFF9h
	cmp	byte ptr es:[COMM_FPU_PRESENT], 0
	je	@@12
	or	ax, 2
@@12:	lmsw	ax
	mov	bx, word ptr es:[di+PK_BX]
	push	ds
	call	TASK_DATA
	mov	word ptr ds:[TASK_REAL_PSP], bx
	mov	cx, word ptr es:[di+PK_CX]
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	word ptr ds:[KD_EXEC_EXTRA_SIZE], cx
	pop	ds
	mov	al, 1
	call	LOAD_PROGRAM
	cmp	al, 0
	jne	@@13
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	inc	word ptr ds:[RUNNING_PROGRAM_COUNT]
@@13:	jmp	RETURN_TO_DISPATCH
@@14:	cmp	bl, 4
	jne	@@15
	call	RETURN_NOW
	call	TASK_DATA_OF
	call	SET_IOPL
	jmp	JUMP_TO_TASK
	jmp	RETURN_TO_DISPATCH
@@15:	cmp	bl, 8
	jne	@@16
	mov	ax, word ptr es:[COMM_CLIENT_TSS]
	call	SELECT_TASK
	call	LOAD_TASK_LDT
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA_AREA
	mov	cx, word ptr es:[di+PK_CX]
	call	COPY_TO_ENVIRONMENT
	jmp	RETURN_TO_DISPATCH
@@16:	cmp	bl, 1
	jne	@@17
	jmp	RETURN_TO_DISPATCH
@@17:	cmp	bl, 2
	jne	@@18
	jmp	RETURN_TO_DISPATCH
@@18:	cmp	bl, 9
	jne	@@19
	mov	ax, word ptr es:[COMM_CLIENT_TSS]
	call	DESTROY_TASK
	jmp	PROGRAM_ENDED
	jmp	RETURN_TO_DISPATCH
@@19:	mov	word ptr es:[COMM_EXIT_REASON], 1
; RETURN_TO_DISPATCH: the end of a base request that ran a program: back to the kernel's task and
; the stack saved at dispatch, COMM_EXIT_REASON returned in the packet's AX.
RETURN_TO_DISPATCH:	mov	ax, word ptr es:[COMM_KERNEL_TSS]
	call	SELECT_TASK
	call	LOAD_TASK_LDT
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	ss, word ptr ds:[DISPATCH_SAVED_SS]
	mov	sp, word ptr ds:[DISPATCH_SAVED_SP]
	pop	es
	pop	di
	mov	ax, word ptr es:[COMM_EXIT_REASON]
	mov	word ptr es:[di+PK_AX], ax
	ret
; PROGRAM_ENDED: a program has ended (exit reason 1Eh): the running count lowered, the client TSS
; made the kernel's, DOS's current PSP set back to the current (kernel) task's TASK_REAL_PSP (the
; PSP the driver gave with request KRQ_RUN_TASK, RT_LOAD; SET_DOS_PSP), INT 23h's gate set back to
; 88h:INT23_CTRL_BREAK_EXIT; then RETURN_TO_DISPATCH.
PROGRAM_ENDED:	mov	es, word ptr cs:SEL_COMM_AREA
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	dec	word ptr ds:[RUNNING_PROGRAM_COUNT]
	mov	word ptr es:[COMM_EXIT_REASON], 1Eh
	mov	ax, word ptr es:[COMM_KERNEL_TSS]
	mov	word ptr es:[COMM_CLIENT_TSS], ax
	push	ds
	call	TASK_DATA
	mov	bx, word ptr ds:[TASK_REAL_PSP]
	call	SET_DOS_PSP
	pop	ds
	push	ds
	mov	ax, 60h
	mov	ds, ax
	mov	word ptr ds:[IDT_INT23_OFFSET], offset INT23_CTRL_BREAK_EXIT
	mov	word ptr ds:[IDT_INT23_SELECTOR], 88h
	mov	word ptr ds:[IDT_INT23_ACCESS], 8600h
	mov	word ptr ds:[IDT_INT23_RESERVED], 0
	pop	ds
	jmp	RETURN_TO_DISPATCH
; ABORT_TO_KERNEL: the kernel's way out of an error: if another task is running, the kernel's own
; task selected again and the running one destroyed (DESTROY_TASK); COMM_LOAD_ERROR 1Eh, then
; PROGRAM_ENDED.
ABORT_TO_KERNEL:	str	bx
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	ax, word ptr es:[COMM_KERNEL_TSS]
	cmp	ax, bx
	je	@@1
	call	SELECT_TASK
	call	TASK_STACK
	call	LOAD_TASK_LDT
	mov	ax, bx
	call	DESTROY_TASK
@@1:	mov	byte ptr es:[COMM_LOAD_ERROR], 1Eh
	jmp	PROGRAM_ENDED
; STOP_PROGRAM: the common end of the exception handlers: COMM_STOPPING set to 1 (to 2, and the
; driver called, if it was set already), then RETURN_TO_DISPATCH.
STOP_PROGRAM:	mov	es, word ptr cs:SEL_COMM_AREA
	mov	al, 1
	xchg	byte ptr es:[COMM_STOPPING], al
	cmp	al, 0
	je	@@1
	mov	byte ptr es:[COMM_STOPPING], 2
	jmp	SWITCH_TO_DRIVER
@@1:	jmp	RETURN_TO_DISPATCH

; RETURN_NOW: an empty routine.
RETURN_NOW:	ret

; COPY_LINEAR_TO_REAL, COPY_REAL_TO_LINEAR: KSERVE_RUN_TASK functions 6 and 7, the driver's copies
; to and from linear memory above 1 MB (its COPY_FROM_LINEAR and COPY_TO_LINEAR).
; COPY_LINEAR_TO_REAL: COMM_COPY_COUNT bytes copied from the linear address COMM_COPY_LINEAR_HI:LO
; (through the window, descriptor 30h, whose base is put back) to the real mode address
; COMM_COPY_DEST_SEG:COMM_COPY_DEST_OFF (a task selector made for the segment, then freed).
COPY_LINEAR_TO_REAL:	push	ds
	push	es
	mov	ax, word ptr es:[COMM_CLIENT_TSS]
	call	SELECT_TASK
	call	LOAD_TASK_LDT
	mov	ds, word ptr cs:SEL_GDT_ALIAS
	mov	si, 30h
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	push	ax
	push	bx
	mov	bx, word ptr es:[COMM_COPY_LINEAR_LO]
	mov	ax, word ptr es:[COMM_COPY_LINEAR_HI]
	call	SET_WINDOW_BASE
	mov	ds, word ptr cs:SEL_WINDOW
	mov	ax, word ptr es:[COMM_COPY_DEST_SEG]
	call	ALLOC_TASK_SELECTOR
	mov	ax, cx
	xor	cx, cx
	xor	di, di
	xor	si, si
	mov	cx, word ptr es:[COMM_COPY_COUNT]
	mov	di, word ptr es:[COMM_COPY_DEST_OFF]
	mov	es, ax
	call	COPY_BYTES
	mov	ds, word ptr cs:SEL_GDT_ALIAS
	mov	si, 30h
	pop	bx
	pop	ax
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	mov	cx, es
	call	FREE_TASK_SELECTOR
	pop	es
	pop	ds
	ret
; COPY_REAL_TO_LINEAR: PK_SI bytes copied from the real mode address PK_AX:PK_BX to the linear
; address PK_CX:PK_DX (through the window, descriptor 30h, whose base is put back).
COPY_REAL_TO_LINEAR:	push	ds
	push	es
	push	di
	mov	ax, word ptr es:[COMM_CLIENT_TSS]
	call	SELECT_TASK
	call	LOAD_TASK_LDT
	mov	ds, word ptr cs:SEL_GDT_ALIAS
	mov	si, 30h
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	push	ax
	push	bx
	mov	ax, word ptr es:[di+PK_CX]
	mov	bx, word ptr es:[di+PK_DX]
	call	SET_WINDOW_BASE
	mov	ax, word ptr es:[di+PK_AX]
	call	ALLOC_TASK_SELECTOR
	mov	ds, cx
	xor	si, si
	mov	si, word ptr es:[di+PK_BX]
	xor	cx, cx
	mov	cx, word ptr es:[di+PK_SI]
	mov	es, word ptr cs:SEL_WINDOW
	xor	di, di
	call	COPY_BYTES
	mov	cx, ds
	call	FREE_TASK_SELECTOR
	pop	bx
	pop	ax
	call	SET_WINDOW_BASE
	pop	di
	pop	es
	pop	ds
	ret

; SET_IOPL: the saved flags given IOPL 3, the trap flag cleared.
SET_IOPL:	mov	bx, word ptr ds:[T_FLAGS]
	and	bx, 0FEFFh
	or	bx, 3000h
	mov	word ptr ds:[T_FLAGS], bx
	ret
; KSERVE_END_TASK: base request KRQ_END_TASK (the driver's, END_TASK (*2), PK_AX a TSS): another
; task is destroyed (DESTROY_TASK); for the current task, its ring 0 frame at 5C4h is made to return
; to its
; PSP:0 (R0_CS = TASK_PSP_SEL, R0_IP = 0).
KSERVE_END_TASK	equ	$	; (an equate: a label would end the routine's @@ scope)
	str	ax
	cmp	ax, word ptr es:[di+PK_AX]
	je	@@1
	mov	ax, word ptr es:[di+PK_AX]
	call	DESTROY_TASK
	ret
; 5C4h, the T_SP0 ALLOC_TSS gives every task (TASK_ENTRY_SAVE lowers it during a call into the
; task), written as a number; the task's ring 0 frame is made to return to its PSP:0
@@1:	mov	bx, 5C4h	; (*1)
	call	TASK_DATA
	mov	ax, word ptr ds:[TASK_PSP_SEL]
	mov	word ptr ss:[bx+R0_CS], ax
	xor	ax, ax
	mov	word ptr ss:[bx+R0_IP], ax
	ret

; EXEC_FLAGS: the exec request's flags.
EXEC_FLAGS	db	0, 0, 0

; LOAD_PX_IMAGE, LOAD_XX_IMAGE, LOAD_YO_IMAGE, LOAD_MEMORY_IMAGE: the loaders LOAD_PROGRAM picks by
; COMM_PROGRAM_TYPE (5, 8, 6 and 7): the image at COMM_PROGRAM_POS put into the new task (its
; descriptors in the LDT, its segments allocated and filled, the environment and PSP selectors
; made, the TSS registers set from the header, flags 3202h), COMM_LOAD_ERROR set on a failure, the
; program file closed. They do not start it (KSERVE_RUN_TASK functions 4 and 5 do).
; LOAD_PX_IMAGE: type 5 ('PX' or 'XP' header): a 68h-byte header read from the file; YO_FLAGS bit 0
; sets FIX_SELECTOR_FAULT_ON, bit 1 the mode byte (EXEC_FLAGS+1), bit 2 EXEC_FLAGS+2; each segment
; allocated by its descriptor.
LOAD_PX_IMAGE:	push	bp
	sub	sp, 68h
	mov	bp, sp
	mov	byte ptr es:[COMM_LOAD_ERROR], 0
	mov	bx, word ptr es:[COMM_PROGRAM_POS]
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]
	mov	cx, ax
	mov	dx, bx
	xor	al, al
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	ah, 42h
	call	DOS_INT21
	mov	cx, 68h
	mov	ax, ss
	mov	ds, ax
	mov	dx, bp
	mov	ah, 3Fh
	call	DOS_INT21
	jae	@@1
	TRACE	TM_PROGRAM_READ_ERROR
	mov	byte ptr es:[COMM_LOAD_ERROR], al
	jmp	@@9
@@1:	cmp	ax, cx
	je	@@2
	TRACE	TM_PROGRAM_LENGTH_ERROR
	mov	byte ptr es:[COMM_LOAD_ERROR], 0Dh
	jmp	@@9
@@2:	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	bl, byte ptr ds:[KD_EXEC_MODE]
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	ax, word ptr [bp+YO_FLAGS]
	test	ax, 1
	je	@@3
	mov	word ptr ds:[FIX_SELECTOR_FAULT_ON], 1
@@3:	test	ax, 2
	je	@@4
	mov	bl, 1
@@4:	mov	byte ptr ds:[EXEC_FLAGS+1], bl
	test	ax, 4
	je	@@5
	mov	byte ptr ds:[EXEC_FLAGS+2], 1
	jmp	@@6
@@5:	mov	byte ptr ds:[EXEC_FLAGS+2], 0
@@6:	pop	ds
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	add	bx, 2
	adc	ax, 0
	push	cx
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	cx, word ptr ds:[LDT_ENTRY_COUNT]
	sub	bx, cx
	sbb	ax, 0
	pop	ds
	pop	cx
	jl	@@7
	TRACE	TM_NO_LDT_ENTRY
	mov	byte ptr es:[COMM_LOAD_ERROR], 9
	jmp	@@9
@@7:	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	bx, word ptr ds:[KD_EXEC_EXTRA_SIZE]
	pop	ds
	xor	ax, ax
	call	ALLOC_LINEAR_ROUNDED
	cmp	ax, 0
	je	@@8
	TRACE	TM_NO_ENVIRONMENT_MEMORY
	mov	byte ptr es:[COMM_LOAD_ERROR], 8
	jmp	@@9
@@8:	mov	ax, cx
	mov	bx, dx
	mov	word ptr es:[COMM_EXEC_ENV_BASE], bx
	mov	word ptr es:[COMM_EXEC_ENV_BASE+2], ax
	call	@@41
	call	@@66
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0
	jne	@@9
	call	@@67
@@9:	mov	al, byte ptr es:[COMM_LOAD_ERROR]
	push	ax
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	ah, 3Eh
	call	DOS_INT21
	pop	ax
	mov	byte ptr es:[COMM_LOAD_ERROR], al
	add	sp, 68h
	pop	bp
	ret
@@10:	push	ax
	push	bx
	push	cx
	push	dx
	push	si
	push	di
	push	ds
	call	SET_WINDOW_BASE
	mov	ax, word ptr cs:SEL_WINDOW
	mov	ds, ax
@@11:	mov	bx, word ptr es:[COMM_EXEC_BYTES_LEFT]
	mov	ax, word ptr es:[COMM_EXEC_BYTES_LEFT+2]
	push	ax
	push	bx
	mov	bx, 8000h
	xor	ax, ax
	pop	dx
	pop	cx
	cmp	cx, ax
	jne	@@12
	cmp	dx, bx
	jae	@@13
	mov	bx, dx
	jmp	short @@13
@@12:	ja	@@13
	mov	ax, cx
	mov	bx, dx
@@13:	xor	cx, cx
	mov	cx, bx
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	xor	dx, dx
	mov	ah, 3Fh
	call	DOS_INT21
	jae	@@14
	TRACE	TM_PROGRAM_READ_ERROR
	mov	byte ptr es:[COMM_LOAD_ERROR], al
	jmp	@@16
@@14:	cmp	ax, cx
	je	@@15
	jmp	@@16
@@15:	mov	bx, cx
	xor	ax, ax
	push	ax
	push	bx
	mov	bx, 800h
	mov	al, 4
	call	SHL_32
	call	ADVANCE_WINDOW
	mov	ax, word ptr cs:SEL_WINDOW
	mov	ds, ax
	mov	bx, word ptr es:[COMM_EXEC_BYTES_LEFT]
	mov	ax, word ptr es:[COMM_EXEC_BYTES_LEFT+2]
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	mov	word ptr es:[COMM_EXEC_BYTES_LEFT], bx
	mov	word ptr es:[COMM_EXEC_BYTES_LEFT+2], ax
	or	ax, bx
	je	@@16
	jmp	@@11
@@16:	pop	ds
	pop	di
	pop	si
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
	TRACE	TM_PROGRAM_LENGTH_ERROR
	mov	byte ptr es:[COMM_LOAD_ERROR], 0Dh
	jmp	@@16
@@17:	cmp	di, -1
	jne	@@20
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	sub	bx, 100h
	sbb	ax, 0
	jge	@@18
	TRACE	TM_SEGMENT_BASE_TOO_LOW
	mov	byte ptr es:[COMM_LOAD_ERROR], 9
	ret
@@18:	mov	word ptr es:[COMM_EXEC_PSP_DESC], si
	cmp	byte ptr cs:EXEC_FLAGS+2, 0
	je	@@20
	xor	ax, ax
	mov	bx, 100h
	call	ALLOC_LINEAR_ROUNDED
	cmp	ax, 0
	je	@@19
	jmp	@@24
@@19:	mov	ax, cx
	mov	bx, dx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	mov	word ptr es:[COMM_EXEC_PSP_BASE], bx
	mov	word ptr es:[COMM_EXEC_PSP_BASE+2], ax
	xor	ax, ax
	mov	bx, 100h
	call	SET_SEGMENT_SIZE
	ret
@@20:	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	push	ax
	push	bx
	call	@@72
	add	bx, 1
	adc	ax, 0
	mov	word ptr es:[COMM_EXEC_BYTES_LEFT], bx
	mov	word ptr es:[COMM_EXEC_BYTES_LEFT+2], ax
	push	ax
	push	bx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	cmp	si, word ptr es:[COMM_EXEC_DATA_DESC]
	jne	@@21
	push	ax
	push	bx
	sub	bx, 1
	sbb	ax, 0
	mov	word ptr es:[COMM_EXEC_DATA_END], bx
	mov	word ptr es:[COMM_EXEC_DATA_END+2], ax
	mov	bx, word ptr [bp+YO_EXTRA_DATA]
	mov	ax, word ptr [bp+YO_EXTRA_DATA+2]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
@@21:	push	ax
	push	bx
	cmp	ax, 0Fh
	jle	@@22
	add	bx, 0FFFh
	adc	ax, 0
	push	cx
	mov	cl, 0Ch
	call	SHR_32_B
	pop	cx
	push	cx
	mov	cl, 1
	shl	cl, 7
	and	byte ptr [si+D_LIMIT_HI], 7Fh
	or	byte ptr [si+D_LIMIT_HI], cl
	pop	cx
	jmp	@@23
@@22:	push	cx
	mov	cl, 0
	shl	cl, 7
	and	byte ptr [si+D_LIMIT_HI], 7Fh
	or	byte ptr [si+D_LIMIT_HI], cl
	pop	cx
@@23:	sub	bx, 1
	sbb	ax, 0
	push	cx
	mov	word ptr [si+D_LIMIT], bx
	mov	cl, byte ptr [si+D_LIMIT_HI]
	and	cl, 0F0h
	and	al, 0Fh
	or	cl, al
	mov	byte ptr [si+D_LIMIT_HI], cl
	pop	cx
	pop	bx
	pop	ax
	add	bx, 0Fh
	adc	ax, 0
	and	bx, -10h
	call	ALLOC_LINEAR_ROUNDED
	cmp	ax, 0
	je	@@25
	pop	bx
	pop	ax
@@24:	TRACE	TM_NO_LOAD_MEMORY
	mov	byte ptr es:[COMM_LOAD_ERROR], 8
	ret
@@25:	mov	ax, cx
	mov	bx, dx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	cmp	di, -1
	jne	@@26
	mov	word ptr es:[COMM_EXEC_PSP_BASE], bx
	mov	word ptr es:[COMM_EXEC_PSP_BASE+2], ax
@@26:	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	call	@@10
	ret
@@27:	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	add	bx, word ptr es:[COMM_PROGRAM_POS]
	adc	ax, word ptr es:[COMM_PROGRAM_POS+2]
	add	bx, word ptr [bp+YO_IMAGE_OFFSET]
	adc	ax, word ptr [bp+YO_IMAGE_OFFSET+2]
	sub	bx, 100h
	sbb	ax, 0
	mov	cx, ax
	mov	dx, bx
	xor	al, al
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	ah, 42h
	call	DOS_INT21
	xor	ax, ax
	xor	bx, bx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	call	@@17
	ret
@@28:	cmp	di, -1
	jne	@@29
	TRACE	TM_ALIAS_BEFORE_SEGMENT
	mov	byte ptr es:[COMM_LOAD_ERROR], 9
	ret
@@29:	mov	bx, word ptr [di+D_BASE_LO]
	mov	al, byte ptr [di+D_BASE_MID]
	mov	ah, byte ptr [di+D_BASE_HI]
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	mov	bx, word ptr [di+D_LIMIT]
	mov	al, byte ptr [di+D_LIMIT_HI]
	and	ax, 0Fh
	push	cx
	mov	word ptr [si+D_LIMIT], bx
	mov	cl, byte ptr [si+D_LIMIT_HI]
	and	cl, 0F0h
	and	al, 0Fh
	or	cl, al
	mov	byte ptr [si+D_LIMIT_HI], cl
	pop	cx
	mov	al, byte ptr [di+D_LIMIT_HI]
	shr	al, 7
	push	cx
	mov	cl, al
	shl	cl, 7
	and	byte ptr [si+D_LIMIT_HI], 7Fh
	or	byte ptr [si+D_LIMIT_HI], cl
	pop	cx
	ret
@@30:	cmp	di, -1
	jne	@@31
	TRACE	TM_ALIAS_BEFORE_SEGMENT
	mov	byte ptr es:[COMM_LOAD_ERROR], 9
@@31:	cmp	di, word ptr es:[COMM_EXEC_DATA_DESC]
	je	@@32
	jmp	@@36
@@32:	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	push	ax
	push	bx
	call	@@72
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	push	ax
	push	bx
	mov	bx, word ptr es:[COMM_EXEC_DATA_END]
	mov	ax, word ptr es:[COMM_EXEC_DATA_END+2]
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	or	ax, bx
	je	@@33
	jmp	@@36
@@33:	call	@@72
	push	ax
	push	bx
	mov	bx, word ptr [bp+YO_EXTRA_DATA]
	mov	ax, word ptr [bp+YO_EXTRA_DATA+2]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	cmp	ax, 0Fh
	jle	@@34
	add	bx, 0FFFh
	adc	ax, 0
	push	cx
	mov	cl, 0Ch
	call	SHR_32_B
	pop	cx
	push	cx
	mov	cl, 1
	shl	cl, 7
	and	byte ptr [si+D_LIMIT_HI], 7Fh
	or	byte ptr [si+D_LIMIT_HI], cl
	pop	cx
	jmp	@@35
@@34:	push	cx
	mov	cl, 0
	shl	cl, 7
	and	byte ptr [si+D_LIMIT_HI], 7Fh
	or	byte ptr [si+D_LIMIT_HI], cl
	pop	cx
@@35:	push	cx
	mov	word ptr [si+D_LIMIT], bx
	mov	cl, byte ptr [si+D_LIMIT_HI]
	and	cl, 0F0h
	and	al, 0Fh
	or	cl, al
	mov	byte ptr [si+D_LIMIT_HI], cl
	pop	cx
@@36:	mov	bx, word ptr [di+D_BASE_LO]
	mov	al, byte ptr [di+D_BASE_MID]
	mov	ah, byte ptr [di+D_BASE_HI]
	push	ax
	push	bx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	push	ax
	push	bx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	call	@@72
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	push	ax
	push	bx
	mov	bx, word ptr [di+D_BASE_LO]
	mov	al, byte ptr [di+D_BASE_MID]
	mov	ah, byte ptr [di+D_BASE_HI]
	push	ax
	push	bx
	call	@@72
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	pop	dx
	pop	cx
	sub	bx, dx
	sbb	ax, cx
	ret

; The segment LOAD_PX_IMAGE remembers for reuse: its base and limit.
EXEC_CACHED_BASE_HI	dw	0
EXEC_CACHED_BASE_LO	dw	0
EXEC_CACHED_LIMIT_HI	dw	0
EXEC_CACHED_LIMIT_LO	dw	0
@@37:	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	mov	cx, ax
	mov	dx, bx
	mov	bx, word ptr [si+D_LIMIT]
	mov	al, byte ptr [si+D_LIMIT_HI]
	and	ax, 0Fh
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	word ptr ds:[EXEC_CACHED_BASE_HI], cx
	mov	word ptr ds:[EXEC_CACHED_BASE_LO], dx
	mov	word ptr ds:[EXEC_CACHED_LIMIT_HI], ax
	mov	word ptr ds:[EXEC_CACHED_LIMIT_LO], bx
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@38:	push	ax
	push	bx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	cmp	ax, word ptr cs:EXEC_CACHED_BASE_HI
	jne	@@39
	cmp	bx, word ptr cs:EXEC_CACHED_BASE_LO
	jne	@@39
	mov	bx, word ptr [si+D_LIMIT]
	mov	al, byte ptr [si+D_LIMIT_HI]
	and	ax, 0Fh
	cmp	ax, word ptr cs:EXEC_CACHED_LIMIT_HI
	jne	@@39
	cmp	bx, word ptr cs:EXEC_CACHED_LIMIT_LO
	jne	@@39
	stc
	jmp	short @@40
@@39:	clc
@@40:	pop	bx
	pop	ax
	ret
@@41:	mov	bx, word ptr [bp+YO_DESC_OFFSET]
	mov	ax, word ptr [bp+YO_DESC_OFFSET+2]
	push	ax
	push	bx
	mov	bx, word ptr es:[COMM_PROGRAM_POS]
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	mov	cx, ax
	mov	dx, bx
	xor	al, al
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	ah, 42h
	call	DOS_INT21
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	push	cx
	mov	cl, 3
	call	SHL_32_B
	pop	cx
	xor	cx, cx
	mov	cx, bx
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	call	TASK_LDT_DATA
	xor	dx, dx
	mov	ah, 3Fh
	call	DOS_INT21
	jae	@@42
	TRACE	TM_SEGMENT_TABLE_ERROR
	mov	byte ptr es:[COMM_LOAD_ERROR], al
	ret
@@42:	cmp	ax, cx
	je	@@43
	TRACE	TM_PROGRAM_LENGTH_ERROR
	mov	byte ptr es:[COMM_LOAD_ERROR], 0Dh
	ret
@@43:	mov	bx, word ptr es:[COMM_PROGRAM_POS]
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]
	add	bx, word ptr [bp+YO_IMAGE_OFFSET]
	adc	ax, word ptr [bp+YO_IMAGE_OFFSET+2]
	mov	cx, ax
	mov	dx, bx
	xor	al, al
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	ah, 42h
	call	DOS_INT21
	xor	si, si
	xor	di, di
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
@@44:	mov	dx, word ptr [si+D_LIMIT_HI]
	shr	dx, 4
	and	dx, 3
	cmp	dx, 0
	jne	@@45
	mov	di, si
@@45:	add	si, 8
	sub	bx, 1
	sbb	ax, 0
	mov	cx, bx
	or	cx, ax
	jne	@@44
	mov	word ptr es:[COMM_EXEC_DATA_DESC], di
	xor	si, si
	mov	di, 0FFFFh
@@46:	mov	ax, word ptr [si+D_LIMIT]
	or	ax, word ptr [si+D_BASE_LO]
	or	ax, word ptr [si+D_BASE_MID]
	or	ax, word ptr [si+D_LIMIT_HI]
	jne	@@47
	jmp	@@63
@@47:	mov	ax, word ptr [si+D_BASE_MID]
	and	ax, 1800h
	cmp	ax, 1800h
	jne	@@48
	mov	ax, word ptr [si+D_LIMIT_HI]
	test	ax, 40h
	je	@@48
	TRACE	TM_USE32_SEGMENT
	mov	byte ptr es:[COMM_LOAD_ERROR], 1
	ret
@@48:	mov	ax, word ptr [si+D_LIMIT_HI]
	push	ax
	shr	ax, 4
	and	ax, 3
	pop	dx
	and	dx, -31h
	mov	word ptr [si+D_LIMIT_HI], dx
	cmp	ax, 2
	jne	@@50
	cmp	byte ptr cs:EXEC_FLAGS+2, 0
	je	@@50
	call	@@38
	jae	@@49
	mov	ax, 1
	jmp	@@50
@@49:	call	@@37
	mov	ax, 7
@@50:	push	ax
	cmp	ax, 0
	jne	@@51
	call	@@17
	mov	di, si
	jmp	@@54
@@51:	cmp	ax, 1
	jne	@@52
	call	@@28
	jmp	@@54
@@52:	cmp	ax, 2
	jne	@@53
	call	@@30
	jmp	@@54
@@53:	cmp	ax, 7
	jne	@@54
	call	@@27
	mov	di, si
@@54:	cmp	byte ptr es:[COMM_LOAD_ERROR], 0
	je	@@55
	pop	ax
	jmp	@@65
@@55:	call	@@72
	pop	cx
	push	es
	add	bx, 1
	adc	ax, 0
	call	TASK_GDT_ALIAS
	mov	word ptr es:[si+SG_SIZE_LO], bx
	mov	word ptr es:[si+SG_SIZE_HI], ax
	cmp	byte ptr cs:EXEC_FLAGS+1, 0
	jne	@@56
	mov	cx, 0
@@56:	cmp	cx, 0
	jne	@@57
	mov	word ptr es:[si+SG_FLAGS], 8000h
	mov	word ptr es:[si+SG_LINK], 0
	jmp	@@60
@@57:	cmp	cx, 7
	jne	@@58
	mov	word ptr es:[si+SG_FLAGS], 8000h
	mov	word ptr es:[si+SG_LINK], 0
	jmp	@@60
@@58:	cmp	cx, 1
	jne	@@59
	mov	word ptr es:[si+SG_FLAGS], 8000h
	mov	cx, di
	shr	cx, 3
	or	ch, 40h
	mov	word ptr es:[si+SG_LINK], cx
	jmp	@@60
@@59:	cmp	cx, 2
	jne	@@60
	mov	cx, di
	shr	cx, 3
	or	ch, 80h
	mov	word ptr es:[si+SG_FLAGS], cx
	mov	word ptr es:[si+SG_LINK], 0A000h
	or	word ptr es:[di+SG_FLAGS], 4000h
@@60:	pop	es
	cmp	ax, 0
	je	@@61
	mov	ax, 0
	mov	bx, 0FFFFh
	push	cx
	mov	word ptr [si+D_LIMIT], bx
	mov	cl, byte ptr [si+D_LIMIT_HI]
	and	cl, 0F0h
	and	al, 0Fh
	or	cl, al
	mov	byte ptr [si+D_LIMIT_HI], cl
	pop	cx
	push	cx
	mov	cl, 0
	shl	cl, 7
	and	byte ptr [si+D_LIMIT_HI], 7Fh
	or	byte ptr [si+D_LIMIT_HI], cl
	pop	cx
@@61:	push	ds
	call	TASK_DATA
	cmp	word ptr ds:[TASK_LDT_TOP], si
	jae	@@62
	mov	word ptr ds:[TASK_LDT_TOP], si
@@62:	pop	ds
@@63:	add	si, 8
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	sub	bx, 1
	sbb	ax, 0
	mov	word ptr [bp+YO_DESC_COUNT], bx
	mov	word ptr [bp+YO_DESC_COUNT+2], ax
	or	ax, bx
	cmp	ax, 0
	je	@@64
	jmp	@@46
@@64:	ret
@@65:	push	es
	push	di
	push	ds
	pop	es
	xor	di, di
	mov	di, si
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	push	cx
	mov	cl, 3
	call	SHL_32_B
	pop	cx
	xor	cx, cx
	mov	cx, bx
	xor	ax, ax
	call	FILL_BYTES
	pop	di
	pop	es
	ret
@@66:	push	ds
	call	TASK_DATA
	mov	ax, 1
	call	ALLOC_SELECTORS
	push	bx
	push	0FFFFh
	push	word ptr es:[COMM_EXEC_ENV_BASE+2]
	push	word ptr es:[COMM_EXEC_ENV_BASE]
	push	0
	mov	ax, ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	push	word ptr ds:[KD_EXEC_EXTRA_SIZE]
	mov	ds, ax
	push	92h
	push	0
	call	MAKE_SELECTOR
	mov	word ptr es:[COMM_EXEC_ENV_SEL], ax
	mov	word ptr ds:[TASK_ENV_SEL], ax
	mov	ax, 1
	call	ALLOC_SELECTORS
	push	bx
	mov	ax, word ptr es:[COMM_EXEC_PSP_DESC]
	shr	ax, 3
	push	ax
	push	word ptr es:[COMM_EXEC_PSP_BASE+2]
	push	word ptr es:[COMM_EXEC_PSP_BASE]
	push	0
	push	100h
	push	92h
	push	0
	call	MAKE_SELECTOR
	mov	word ptr es:[COMM_EXEC_PSP_SEL], ax
	mov	word ptr ds:[TASK_PSP_SEL], ax
	pop	ds
	ret
@@67:	call	TASK_DATA
	mov	ax, word ptr [bp+YO_DS+YO68]
	mov	dx, 4453h
	call	@@68
	mov	word ptr ds:[T_DS], ax
	mov	ax, word ptr [bp+YO_SS+YO68]
	mov	dx, 5353h
	call	@@68
	mov	word ptr ds:[T_SS], ax
	mov	ax, word ptr [bp+YO_CS+YO68]
	mov	dx, 4353h
	call	@@68
	mov	word ptr ds:[T_CS], ax
	mov	ax, word ptr [bp+YO_ES+YO68]
	mov	dx, 4553h
	call	@@68
	mov	word ptr ds:[T_ES], ax
	mov	bx, word ptr [bp+YO_EDI+YO68]
	mov	ax, word ptr [bp+YO_EDI+2+YO68]
	mov	word ptr ds:[T_DI], bx
	mov	bx, word ptr [bp+YO_ESI+YO68]
	mov	ax, word ptr [bp+YO_ESI+2+YO68]
	mov	word ptr ds:[T_SI], bx
	mov	bx, word ptr [bp+YO_EBP+YO68]
	mov	ax, word ptr [bp+YO_EBP+2+YO68]
	mov	word ptr ds:[T_BP], bx
	mov	bx, word ptr [bp+YO_ESP+YO68]
	mov	ax, word ptr [bp+YO_ESP+2+YO68]
	mov	word ptr ds:[T_SP], bx
	mov	bx, word ptr [bp+YO_EBX+YO68]
	mov	ax, word ptr [bp+YO_EBX+2+YO68]
	mov	word ptr ds:[T_BX], bx
	mov	bx, word ptr [bp+YO_EDX+YO68]
	mov	ax, word ptr [bp+YO_EDX+2+YO68]
	mov	word ptr ds:[T_DX], bx
	mov	bx, word ptr [bp+YO_ECX+YO68]
	mov	ax, word ptr [bp+YO_ECX+2+YO68]
	mov	word ptr ds:[T_CX], bx
	mov	bx, word ptr [bp+YO_EAX+YO68]
	mov	ax, word ptr [bp+YO_EAX+2+YO68]
	mov	word ptr ds:[T_AX], bx
	mov	bx, word ptr [bp+YO_EIP+YO68]
	mov	ax, word ptr [bp+YO_EIP+2+YO68]
	mov	word ptr ds:[T_IP], bx
	mov	bx, 3202h
	mov	word ptr ds:[T_FLAGS], bx
	ret
@@68:	cmp	dx, 5353h
	jne	@@69
	push	ds
	push	si
	push	cx
	mov	cx, ax
	call	DESCRIPTOR_ADDRESS
	pop	cx
	and	byte ptr [si+D_ACCESS], 0F7h
	or	byte ptr [si+D_ACCESS], 20h
	pop	si
	pop	ds
@@69:	cmp	ax, 3
	ja	@@70
	ret
@@70:	lar	bx, ax
	jne	@@71
	ret
@@71:	push	ax
	TRACE	TM_BAD_SELECTOR, 2
	mov	ax, 3
	ret
@@72:	push	cx
	push	dx
	mov	bx, word ptr [si+D_LIMIT]
	mov	al, byte ptr [si+D_LIMIT_HI]
	mov	cl, al
	and	ax, 0Fh
	and	cl, 80h
	je	@@73
	push	cx
	mov	cl, 0Ch
	call	SHL_32_B
	pop	cx
	add	bx, 0FFFh
	adc	ax, 0
@@73:	pop	dx
	pop	cx
	ret
EXEC2_FLAGS	db	0, 0	; LOAD_XX_IMAGE's copy of KD_EXEC_MODE and a cleared byte (written, never read)
; LOAD_XX_IMAGE: type 8 ('XX' header or .EXX; LOAD_XX_TASK): as LOAD_YO_IMAGE, but from
; the first descriptor that is not present on, the entries are only recorded (SG_FLAGS in use and
; DOS memory, SG_LINK bit 15).
LOAD_XX_IMAGE:	push	bp
	sub	sp, 64h
	mov	bp, sp
	mov	byte ptr es:[COMM_LOAD_ERROR], 0
	mov	bx, word ptr es:[COMM_PROGRAM_POS]
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]
	mov	cx, ax
	mov	dx, bx
	xor	al, al
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	ah, 42h
	call	DOS_INT21
	mov	cx, 64h
	mov	ax, ss
	mov	ds, ax
	mov	dx, bp
	mov	ah, 3Fh
	call	DOS_INT21
	jae	@@1
	TRACE	TM_PROGRAM_READ_ERROR
	mov	byte ptr es:[COMM_LOAD_ERROR], al
	jmp	@@5
@@1:	cmp	ax, cx
	je	@@2
	TRACE	TM_PROGRAM_LENGTH_ERROR
	mov	byte ptr es:[COMM_LOAD_ERROR], 0Dh
	jmp	@@5
@@2:	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	bl, byte ptr ds:[KD_EXEC_MODE]
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	byte ptr ds:[EXEC2_FLAGS], bl
	mov	byte ptr ds:[EXEC2_FLAGS+1], 0
	pop	ds
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	add	bx, 2
	adc	ax, 0
	push	cx
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	cx, word ptr ds:[LDT_ENTRY_COUNT]
	sub	bx, cx
	sbb	ax, 0
	pop	ds
	pop	cx
	jl	@@3
	TRACE	TM_NO_LDT_ENTRY
	mov	byte ptr es:[COMM_LOAD_ERROR], 9
	jmp	@@5
@@3:	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	bx, word ptr ds:[KD_EXEC_EXTRA_SIZE]
	pop	ds
	xor	ax, ax
	call	ALLOC_LINEAR_ROUNDED
	cmp	ax, 0
	je	@@4
	TRACE	TM_NO_ENVIRONMENT_MEMORY
	mov	byte ptr es:[COMM_LOAD_ERROR], 8
	jmp	@@5
@@4:	mov	ax, cx
	mov	bx, dx
	mov	word ptr es:[COMM_EXEC_ENV_BASE], bx
	mov	word ptr es:[COMM_EXEC_ENV_BASE+2], ax
	call	@@6
	call	@@22
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0
	jne	@@5
	call	@@23
@@5:	mov	al, byte ptr es:[COMM_LOAD_ERROR]
	push	ax
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	ah, 3Eh
	call	DOS_INT21
	pop	ax
	mov	byte ptr es:[COMM_LOAD_ERROR], al
	add	sp, 64h
	pop	bp
	ret
@@6:	mov	bx, word ptr [bp+YO_DESC_OFFSET]
	mov	ax, word ptr [bp+YO_DESC_OFFSET+2]
	push	ax
	push	bx
	mov	bx, word ptr es:[COMM_PROGRAM_POS]
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	mov	cx, ax
	mov	dx, bx
	xor	al, al
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	ah, 42h
	call	DOS_INT21
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	push	cx
	mov	cl, 3
	call	SHL_32_B
	pop	cx
	xor	cx, cx
	mov	cx, bx
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	call	TASK_LDT_DATA
	xor	dx, dx
	mov	ah, 3Fh
	call	DOS_INT21
	jae	@@7
	TRACE	TM_SEGMENT_TABLE_ERROR
	mov	byte ptr es:[COMM_LOAD_ERROR], al
	ret
@@7:	cmp	ax, cx
	je	@@8
	TRACE	TM_PROGRAM_LENGTH_ERROR
	mov	byte ptr es:[COMM_LOAD_ERROR], 0Dh
	ret
@@8:	mov	bx, word ptr es:[COMM_PROGRAM_POS]
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]
	add	bx, word ptr [bp+YO_IMAGE_OFFSET]
	adc	ax, word ptr [bp+YO_IMAGE_OFFSET+2]
	mov	cx, ax
	mov	dx, bx
	xor	al, al
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	ah, 42h
	call	DOS_INT21
	mov	bx, word ptr [bp+YO_MEMORY_SIZE]
	mov	ax, word ptr [bp+YO_MEMORY_SIZE+2]
	add	bx, 100h
	adc	ax, 0
	call	ALLOC_LINEAR_ROUNDED
	cmp	ax, 0
	je	@@9
	TRACE	TM_NO_LOAD_MEMORY
	mov	byte ptr es:[COMM_LOAD_ERROR], 8
	ret
@@9:	mov	ax, cx
	mov	bx, dx
	mov	word ptr es:[COMM_EXEC_PSP_BASE], bx
	mov	word ptr es:[COMM_EXEC_PSP_BASE+2], ax
	add	bx, 100h
	adc	ax, 0
	call	SET_WINDOW_BASE
	mov	bx, word ptr [bp+YO_IMAGE_SIZE]
	mov	ax, word ptr [bp+YO_IMAGE_SIZE+2]
@@10:	mov	ax, word ptr cs:SEL_WINDOW
	mov	ds, ax
	mov	bx, word ptr [bp+YO_IMAGE_SIZE]
	mov	ax, word ptr [bp+YO_IMAGE_SIZE+2]
	or	ax, ax
	jne	@@11
	or	bx, bx
	je	@@15
	cmp	bx, 1000h
	jb	@@12
@@11:	mov	bx, 1000h
@@12:	sub	word ptr [bp+YO_IMAGE_SIZE], bx
	sbb	word ptr [bp+YO_IMAGE_SIZE+2], 0
	xor	cx, cx
	mov	cx, bx
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	xor	dx, dx
	mov	ah, 3Fh
	call	DOS_INT21
	jae	@@13
	TRACE	TM_PROGRAM_READ_ERROR
	mov	byte ptr es:[COMM_LOAD_ERROR], al
	jmp	@@15
@@13:	cmp	ax, cx
	je	@@14
	jmp	@@15
@@14:	mov	bx, word ptr ds:[MEMBLK_SIGNATURE]
	mov	ax, word ptr ds:[LOADED_DATA_HIGH]
	xor	ax, ax
	mov	bx, cx
	call	ADVANCE_WINDOW
	jmp	@@10
@@15:	xor	si, si
	xor	di, di
	call	TASK_LDT_DATA
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	add	bx, word ptr es:[COMM_EXEC_PSP_BASE]
	adc	ax, word ptr es:[COMM_EXEC_PSP_BASE+2]
	push	ax
	push	bx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	pop	bx
	pop	ax
	mov	word ptr [si+8+D_BASE_LO], bx
	mov	byte ptr [si+8+D_BASE_MID], al
	mov	byte ptr [si+8+D_BASE_HI], ah
	call	@@27
	mov	word ptr es:[COMM_EXEC_PSP_DESC], si
	mov	di, si
	push	es
	add	bx, 1
	adc	ax, 0
	call	TASK_GDT_ALIAS
	mov	word ptr es:[si+SG_SIZE_LO], bx
	mov	word ptr es:[si+SG_SIZE_HI], ax
	mov	word ptr es:[si+8+SG_SIZE_LO], bx
	mov	word ptr es:[si+8+SG_SIZE_HI], ax
	mov	word ptr es:[si+SG_FLAGS], 8000h
	mov	word ptr es:[si+SG_LINK], 0
	mov	word ptr es:[si+8+SG_FLAGS], 8000h
	mov	cx, si
	shr	cx, 3
	or	ch, 40h
	mov	word ptr es:[si+8+SG_LINK], cx
	pop	es
	add	si, 10h
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	sub	bx, 2
	sbb	ax, 0
	mov	word ptr [bp+YO_DESC_COUNT], bx
	mov	word ptr [bp+YO_DESC_COUNT+2], ax
	or	ax, bx
	cmp	ax, 0
	jne	@@16
	jmp	@@20
@@16:	test	byte ptr [si+D_ACCESS], 80h
	jne	@@17
	jmp	@@19
@@17:	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	add	bx, word ptr es:[COMM_EXEC_PSP_BASE]
	adc	ax, word ptr es:[COMM_EXEC_PSP_BASE+2]
	push	ax
	push	bx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	pop	bx
	pop	ax
	mov	word ptr [si+8+D_BASE_LO], bx
	mov	byte ptr [si+8+D_BASE_MID], al
	mov	byte ptr [si+8+D_BASE_HI], ah
	call	@@27
	push	es
	add	bx, 1
	adc	ax, 0
	call	TASK_GDT_ALIAS
	mov	word ptr es:[si+SG_SIZE_LO], bx
	mov	word ptr es:[si+SG_SIZE_HI], ax
	mov	word ptr es:[si+8+SG_SIZE_LO], bx
	mov	word ptr es:[si+8+SG_SIZE_HI], ax
	mov	cx, di
	shr	cx, 3
	or	ch, 80h
	or	word ptr es:[di+SG_FLAGS], 4000h
	mov	word ptr es:[si+SG_FLAGS], cx
	mov	word ptr es:[si+SG_LINK], 0A000h
	mov	word ptr es:[si+8+SG_FLAGS], cx
	mov	word ptr es:[si+8+SG_LINK], 0A000h
	pop	es
	add	si, 10h
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	sub	bx, 2
	sbb	ax, 0
	mov	word ptr [bp+YO_DESC_COUNT], bx
	mov	word ptr [bp+YO_DESC_COUNT+2], ax
	or	ax, bx
	cmp	ax, 0
	je	@@18
	jmp	@@16
@@18:	jmp	@@20
@@19:	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	push	es
	call	TASK_GDT_ALIAS
	mov	word ptr es:[si+SG_SIZE_LO], ax
	mov	word ptr es:[si+SG_SIZE_HI], bx
	or	word ptr es:[si+SG_FLAGS], 8000h
	push	cx
	mov	cx, 1
	and	cx, 1
	ror	cx, 3
	and	word ptr es:[si+SG_FLAGS], 0DFFFh
	or	word ptr es:[si+SG_FLAGS], cx
	pop	cx
	push	cx
	mov	cx, 1
	and	cx, 1
	ror	cx, 1
	and	word ptr es:[si+SG_LINK], 7FFFh
	or	word ptr es:[si+SG_LINK], cx
	pop	cx
	pop	es
	add	si, 8
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	sub	bx, 1
	sbb	ax, 0
	mov	word ptr [bp+YO_DESC_COUNT], bx
	mov	word ptr [bp+YO_DESC_COUNT+2], ax
	or	ax, bx
	cmp	ax, 0
	je	@@20
	jmp	@@19
@@20:	call	TASK_DATA
	cmp	word ptr ds:[TASK_LDT_TOP], si
	jae	@@21
	mov	word ptr ds:[TASK_LDT_TOP], si
@@21:	ret
@@22:	push	ds
	call	TASK_DATA
	mov	ax, 1
	call	ALLOC_SELECTORS
	push	bx
	push	0FFFFh
	push	word ptr es:[COMM_EXEC_ENV_BASE+2]
	push	word ptr es:[COMM_EXEC_ENV_BASE]
	push	0
	mov	ax, ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	push	word ptr ds:[KD_EXEC_EXTRA_SIZE]
	mov	ds, ax
	push	92h
	push	0
	call	MAKE_SELECTOR
	mov	word ptr es:[COMM_EXEC_ENV_SEL], ax
	mov	word ptr ds:[TASK_ENV_SEL], ax
	mov	ax, 1
	call	ALLOC_SELECTORS
	push	bx
	mov	ax, word ptr es:[COMM_EXEC_PSP_DESC]
	shr	ax, 3
	push	ax
	push	word ptr es:[COMM_EXEC_PSP_BASE+2]
	push	word ptr es:[COMM_EXEC_PSP_BASE]
	push	0
	push	100h
	push	92h
	push	0
	call	MAKE_SELECTOR
	mov	word ptr es:[COMM_EXEC_PSP_SEL], ax
	mov	word ptr ds:[TASK_PSP_SEL], ax
	pop	ds
	ret
@@23:	call	TASK_DATA
	mov	ax, word ptr [bp+YO_DS]
	mov	dx, 4453h
	call	@@24
	mov	word ptr ds:[T_DS], ax
	mov	ax, word ptr [bp+YO_SS]
	mov	dx, 5353h
	call	@@24
	mov	word ptr ds:[T_SS], ax
	mov	ax, word ptr [bp+YO_CS]
	mov	dx, 4353h
	call	@@24
	mov	word ptr ds:[T_CS], ax
	mov	ax, word ptr [bp+YO_ES]
	mov	dx, 4553h
	call	@@24
	mov	word ptr ds:[T_ES], ax
	mov	bx, word ptr [bp+YO_EDI]
	mov	ax, word ptr [bp+YO_EDI+2]
	mov	word ptr ds:[T_DI], bx
	mov	bx, word ptr [bp+YO_ESI]
	mov	ax, word ptr [bp+YO_ESI+2]
	mov	word ptr ds:[T_SI], bx
	mov	bx, word ptr [bp+YO_EBP]
	mov	ax, word ptr [bp+YO_EBP+2]
	mov	word ptr ds:[T_BP], bx
	mov	bx, word ptr [bp+YO_ESP]
	mov	ax, word ptr [bp+YO_ESP+2]
	mov	word ptr ds:[T_SP], bx
	mov	bx, word ptr [bp+YO_EBX]
	mov	ax, word ptr [bp+YO_EBX+2]
	mov	word ptr ds:[T_BX], bx
	mov	bx, word ptr [bp+YO_EDX]
	mov	ax, word ptr [bp+YO_EDX+2]
	mov	word ptr ds:[T_DX], bx
	mov	bx, word ptr [bp+YO_ECX]
	mov	ax, word ptr [bp+YO_ECX+2]
	mov	word ptr ds:[T_CX], bx
	mov	bx, word ptr [bp+YO_EAX]
	mov	ax, word ptr [bp+YO_EAX+2]
	mov	word ptr ds:[T_AX], bx
	mov	bx, word ptr [bp+YO_EIP]
	mov	ax, word ptr [bp+YO_EIP+2]
	mov	word ptr ds:[T_IP], bx
	mov	bx, 3202h
	mov	word ptr ds:[T_FLAGS], bx
	ret
@@24:	cmp	ax, 3
	ja	@@25
	ret
@@25:	lar	bx, ax
	jne	@@26
	ret
@@26:	push	ax
	TRACE	TM_BAD_SELECTOR, 2
	mov	ax, 3
	ret
@@27:	push	cx
	push	dx
	mov	bx, word ptr [si+D_LIMIT]
	mov	al, byte ptr [si+D_LIMIT_HI]
	mov	cl, al
	and	ax, 0Fh
	and	cl, 80h
	je	@@28
	push	cx
	mov	cl, 0Ch
	call	SHL_32_B
	pop	cx
	add	bx, 0FFFh
	adc	ax, 0
@@28:	pop	dx
	pop	cx
	ret
	db	0Ch dup (0)
EXEC3_FLAGS	db	0, 0	; LOAD_YO_IMAGE's, the same
; LOAD_YO_IMAGE: type 6 ('YO' header or .YO; LOAD_YO_TASK): one block of
; YO_MEMORY_SIZE+100h bytes, the image read after its first 100h (the PSP) in 1000h-byte pieces,
; the descriptors data/code pairs moved by the block's base.
LOAD_YO_IMAGE:	push	bp
	sub	sp, 64h
	mov	bp, sp
	mov	byte ptr es:[COMM_LOAD_ERROR], 0
	mov	bx, word ptr es:[COMM_PROGRAM_POS]
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]
	mov	cx, ax
	mov	dx, bx
	xor	al, al
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	ah, 42h
	call	DOS_INT21
	mov	cx, 64h
	mov	ax, ss
	mov	ds, ax
	mov	dx, bp
	mov	ah, 3Fh
	call	DOS_INT21
	jae	@@1
	TRACE	TM_PROGRAM_READ_ERROR
	mov	byte ptr es:[COMM_LOAD_ERROR], al
	jmp	@@5
@@1:	cmp	ax, cx
	je	@@2
	TRACE	TM_PROGRAM_LENGTH_ERROR
	mov	byte ptr es:[COMM_LOAD_ERROR], 0Dh
	jmp	@@5
@@2:	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	bl, byte ptr ds:[KD_EXEC_MODE]
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	byte ptr ds:[EXEC3_FLAGS], bl
	mov	byte ptr ds:[EXEC3_FLAGS+1], 0
	pop	ds
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	add	bx, 2
	adc	ax, 0
	push	cx
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	cx, word ptr ds:[LDT_ENTRY_COUNT]
	sub	bx, cx
	sbb	ax, 0
	pop	ds
	pop	cx
	jl	@@3
	TRACE	TM_NO_LDT_ENTRY
	mov	byte ptr es:[COMM_LOAD_ERROR], 9
	jmp	@@5
@@3:	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	bx, word ptr ds:[KD_EXEC_EXTRA_SIZE]
	pop	ds
	xor	ax, ax
	call	ALLOC_LINEAR_ROUNDED
	cmp	ax, 0
	je	@@4
	TRACE	TM_NO_ENVIRONMENT_MEMORY
	mov	byte ptr es:[COMM_LOAD_ERROR], 8
	jmp	@@5
@@4:	mov	ax, cx
	mov	bx, dx
	mov	word ptr es:[COMM_EXEC_ENV_BASE], bx
	mov	word ptr es:[COMM_EXEC_ENV_BASE+2], ax
	call	@@6
	call	@@19
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0
	jne	@@5
	call	@@20
@@5:	mov	al, byte ptr es:[COMM_LOAD_ERROR]
	push	ax
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	ah, 3Eh
	call	DOS_INT21
	pop	ax
	mov	byte ptr es:[COMM_LOAD_ERROR], al
	add	sp, 64h
	pop	bp
	ret
@@6:	mov	bx, word ptr [bp+YO_DESC_OFFSET]
	mov	ax, word ptr [bp+YO_DESC_OFFSET+2]
	push	ax
	push	bx
	mov	bx, word ptr es:[COMM_PROGRAM_POS]
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	mov	cx, ax
	mov	dx, bx
	xor	al, al
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	ah, 42h
	call	DOS_INT21
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	push	cx
	mov	cl, 3
	call	SHL_32_B
	pop	cx
	xor	cx, cx
	mov	cx, bx
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	call	TASK_LDT_DATA
	xor	dx, dx
	mov	ah, 3Fh
	call	DOS_INT21
	jae	@@7
	TRACE	TM_SEGMENT_TABLE_ERROR
	mov	byte ptr es:[COMM_LOAD_ERROR], al
	ret
@@7:	cmp	ax, cx
	je	@@8
	TRACE	TM_PROGRAM_LENGTH_ERROR
	mov	byte ptr es:[COMM_LOAD_ERROR], 0Dh
	ret
@@8:	mov	bx, word ptr es:[COMM_PROGRAM_POS]
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]
	add	bx, word ptr [bp+YO_IMAGE_OFFSET]
	adc	ax, word ptr [bp+YO_IMAGE_OFFSET+2]
	mov	cx, ax
	mov	dx, bx
	xor	al, al
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	ah, 42h
	call	DOS_INT21
	mov	bx, word ptr [bp+YO_MEMORY_SIZE]
	mov	ax, word ptr [bp+YO_MEMORY_SIZE+2]
	add	bx, 100h
	adc	ax, 0
	call	ALLOC_LINEAR_ROUNDED
	cmp	ax, 0
	je	@@9
	TRACE	TM_NO_LOAD_MEMORY
	mov	byte ptr es:[COMM_LOAD_ERROR], 8
	ret
@@9:	mov	ax, cx
	mov	bx, dx
	mov	word ptr es:[COMM_EXEC_PSP_BASE], bx
	mov	word ptr es:[COMM_EXEC_PSP_BASE+2], ax
	add	bx, 100h
	adc	ax, 0
	call	SET_WINDOW_BASE
	mov	bx, word ptr [bp+YO_IMAGE_SIZE]
	mov	ax, word ptr [bp+YO_IMAGE_SIZE+2]
@@10:	mov	ax, word ptr cs:SEL_WINDOW
	mov	ds, ax
	mov	bx, word ptr [bp+YO_IMAGE_SIZE]
	mov	ax, word ptr [bp+YO_IMAGE_SIZE+2]
	or	ax, ax
	jne	@@11
	or	bx, bx
	je	@@15
	cmp	bx, 1000h
	jb	@@12
@@11:	mov	bx, 1000h
@@12:	sub	word ptr [bp+YO_IMAGE_SIZE], bx
	sbb	word ptr [bp+YO_IMAGE_SIZE+2], 0
	xor	cx, cx
	mov	cx, bx
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	xor	dx, dx
	mov	ah, 3Fh
	call	DOS_INT21
	jae	@@13
	TRACE	TM_PROGRAM_READ_ERROR
	mov	byte ptr es:[COMM_LOAD_ERROR], al
	jmp	@@15
@@13:	cmp	ax, cx
	je	@@14
	jmp	@@15
@@14:	mov	bx, word ptr ds:[MEMBLK_SIGNATURE]
	mov	ax, word ptr ds:[LOADED_DATA_HIGH]
	xor	ax, ax
	mov	bx, cx
	call	ADVANCE_WINDOW
	jmp	@@10
@@15:	xor	si, si
	xor	di, di
	call	TASK_LDT_DATA
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	add	bx, word ptr es:[COMM_EXEC_PSP_BASE]
	adc	ax, word ptr es:[COMM_EXEC_PSP_BASE+2]
	push	ax
	push	bx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	pop	bx
	pop	ax
	mov	word ptr [si+8+D_BASE_LO], bx
	mov	byte ptr [si+8+D_BASE_MID], al
	mov	byte ptr [si+8+D_BASE_HI], ah
	call	@@24
	mov	word ptr es:[COMM_EXEC_PSP_DESC], si
	mov	di, si
	push	es
	add	bx, 1
	adc	ax, 0
	call	TASK_GDT_ALIAS
	mov	word ptr es:[si+SG_SIZE_LO], bx
	mov	word ptr es:[si+SG_SIZE_HI], ax
	mov	word ptr es:[si+8+SG_SIZE_LO], bx
	mov	word ptr es:[si+8+SG_SIZE_HI], ax
	mov	word ptr es:[si+SG_FLAGS], 8000h
	mov	word ptr es:[si+SG_LINK], 0
	mov	word ptr es:[si+8+SG_FLAGS], 8000h
	mov	cx, si
	shr	cx, 3
	or	ch, 40h
	mov	word ptr es:[si+8+SG_LINK], cx
	pop	es
	add	si, 10h
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	sub	bx, 2
	sbb	ax, 0
	mov	word ptr [bp+YO_DESC_COUNT], bx
	mov	word ptr [bp+YO_DESC_COUNT+2], ax
	or	ax, bx
	cmp	ax, 0
	jne	@@16
	jmp	@@17
@@16:	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	add	bx, word ptr es:[COMM_EXEC_PSP_BASE]
	adc	ax, word ptr es:[COMM_EXEC_PSP_BASE+2]
	push	ax
	push	bx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	pop	bx
	pop	ax
	mov	word ptr [si+8+D_BASE_LO], bx
	mov	byte ptr [si+8+D_BASE_MID], al
	mov	byte ptr [si+8+D_BASE_HI], ah
	call	@@24
	push	es
	add	bx, 1
	adc	ax, 0
	call	TASK_GDT_ALIAS
	mov	word ptr es:[si+SG_SIZE_LO], bx
	mov	word ptr es:[si+SG_SIZE_HI], ax
	mov	word ptr es:[si+8+SG_SIZE_LO], bx
	mov	word ptr es:[si+8+SG_SIZE_HI], ax
	mov	cx, di
	shr	cx, 3
	or	ch, 80h
	or	word ptr es:[di+SG_FLAGS], 4000h
	mov	word ptr es:[si+SG_FLAGS], cx
	mov	word ptr es:[si+SG_LINK], 0A000h
	mov	word ptr es:[si+8+SG_FLAGS], cx
	mov	word ptr es:[si+8+SG_LINK], 0A000h
	pop	es
	add	si, 10h
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	sub	bx, 2
	sbb	ax, 0
	mov	word ptr [bp+YO_DESC_COUNT], bx
	mov	word ptr [bp+YO_DESC_COUNT+2], ax
	or	ax, bx
	cmp	ax, 0
	je	@@17
	jmp	@@16
@@17:	call	TASK_DATA
	cmp	word ptr ds:[TASK_LDT_TOP], si
	jae	@@18
	mov	word ptr ds:[TASK_LDT_TOP], si
@@18:	ret
@@19:	push	ds
	call	TASK_DATA
	mov	ax, 1
	call	ALLOC_SELECTORS
	push	bx
	push	0FFFFh
	push	word ptr es:[COMM_EXEC_ENV_BASE+2]
	push	word ptr es:[COMM_EXEC_ENV_BASE]
	push	0
	mov	ax, ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	push	word ptr ds:[KD_EXEC_EXTRA_SIZE]
	mov	ds, ax
	push	92h
	push	0
	call	MAKE_SELECTOR
	mov	word ptr es:[COMM_EXEC_ENV_SEL], ax
	mov	word ptr ds:[TASK_ENV_SEL], ax
	mov	ax, 1
	call	ALLOC_SELECTORS
	push	bx
	mov	ax, word ptr es:[COMM_EXEC_PSP_DESC]
	shr	ax, 3
	push	ax
	push	word ptr es:[COMM_EXEC_PSP_BASE+2]
	push	word ptr es:[COMM_EXEC_PSP_BASE]
	push	0
	push	100h
	push	92h
	push	0
	call	MAKE_SELECTOR
	mov	word ptr es:[COMM_EXEC_PSP_SEL], ax
	mov	word ptr ds:[TASK_PSP_SEL], ax
	pop	ds
	ret
@@20:	call	TASK_DATA
	mov	ax, word ptr [bp+YO_DS]
	mov	dx, 4453h
	call	@@21
	mov	word ptr ds:[T_DS], ax
	mov	ax, word ptr [bp+YO_SS]
	mov	dx, 5353h
	call	@@21
	mov	word ptr ds:[T_SS], ax
	mov	ax, word ptr [bp+YO_CS]
	mov	dx, 4353h
	call	@@21
	mov	word ptr ds:[T_CS], ax
	mov	ax, word ptr [bp+YO_ES]
	mov	dx, 4553h
	call	@@21
	mov	word ptr ds:[T_ES], ax
	mov	bx, word ptr [bp+YO_EDI]
	mov	ax, word ptr [bp+YO_EDI+2]
	mov	word ptr ds:[T_DI], bx
	mov	bx, word ptr [bp+YO_ESI]
	mov	ax, word ptr [bp+YO_ESI+2]
	mov	word ptr ds:[T_SI], bx
	mov	bx, word ptr [bp+YO_EBP]
	mov	ax, word ptr [bp+YO_EBP+2]
	mov	word ptr ds:[T_BP], bx
	mov	bx, word ptr [bp+YO_ESP]
	mov	ax, word ptr [bp+YO_ESP+2]
	mov	word ptr ds:[T_SP], bx
	mov	bx, word ptr [bp+YO_EBX]
	mov	ax, word ptr [bp+YO_EBX+2]
	mov	word ptr ds:[T_BX], bx
	mov	bx, word ptr [bp+YO_EDX]
	mov	ax, word ptr [bp+YO_EDX+2]
	mov	word ptr ds:[T_DX], bx
	mov	bx, word ptr [bp+YO_ECX]
	mov	ax, word ptr [bp+YO_ECX+2]
	mov	word ptr ds:[T_CX], bx
	mov	bx, word ptr [bp+YO_EAX]
	mov	ax, word ptr [bp+YO_EAX+2]
	mov	word ptr ds:[T_AX], bx
	mov	bx, word ptr [bp+YO_EIP]
	mov	ax, word ptr [bp+YO_EIP+2]
	mov	word ptr ds:[T_IP], bx
	mov	bx, 3202h
	mov	word ptr ds:[T_FLAGS], bx
	ret
@@21:	cmp	ax, 3
	ja	@@22
	ret
@@22:	lar	bx, ax
	jne	@@23
	ret
@@23:	push	ax
	TRACE	TM_BAD_SELECTOR, 2
	mov	ax, 3
	ret
@@24:	push	cx
	push	dx
	mov	bx, word ptr [si+D_LIMIT]
	mov	al, byte ptr [si+D_LIMIT_HI]
	mov	cl, al
	and	ax, 0Fh
	and	cl, 80h
	je	@@25
	push	cx
	mov	cl, 0Ch
	call	SHL_32_B
	pop	cx
	add	bx, 0FFFh
	adc	ax, 0
@@25:	pop	dx
	pop	cx
	ret
	db	8 dup (0)
EXEC4_FLAGS	db	0, 0	; LOAD_MEMORY_IMAGE's, the same
; LOAD_MEMORY_IMAGE: type 7 (an .EXE with COMM_PROGRAM_POS set; LOAD_MEMORY_TASK): as
; LOAD_YO_IMAGE, but the header, descriptors and image copied from memory through the window
; (COMM_PROGRAM_POS and YO_DESC_OFFSET are linear addresses), not read from the file.
LOAD_MEMORY_IMAGE:	push	bp
	sub	sp, 64h
	mov	bp, sp
	mov	byte ptr es:[COMM_LOAD_ERROR], 0
	mov	bx, word ptr es:[COMM_PROGRAM_POS]
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]
	call	SET_WINDOW_BASE
	push	ds
	push	es
	mov	ds, word ptr cs:SEL_WINDOW
	xor	si, si
	push	ss
	pop	es
	mov	di, bp
	mov	cx, 32h
	cld
	rep movsw
	pop	es
	pop	ds
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	bl, byte ptr ds:[KD_EXEC_MODE]
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	byte ptr ds:[EXEC4_FLAGS], bl
	mov	byte ptr ds:[EXEC4_FLAGS+1], 0
	pop	ds
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	add	bx, 2
	adc	ax, 0
	push	cx
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	cx, word ptr ds:[LDT_ENTRY_COUNT]
	sub	bx, cx
	sbb	ax, 0
	pop	ds
	pop	cx
	jl	@@1
	TRACE	TM_NO_LDT_ENTRY
	mov	byte ptr es:[COMM_LOAD_ERROR], 9
	jmp	@@3
@@1:	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	bx, word ptr ds:[KD_EXEC_EXTRA_SIZE]
	pop	ds
	xor	ax, ax
	call	ALLOC_LINEAR_ROUNDED
	cmp	ax, 0
	je	@@2
	TRACE	TM_NO_ENVIRONMENT_MEMORY
	mov	byte ptr es:[COMM_LOAD_ERROR], 8
	jmp	@@3
@@2:	mov	ax, cx
	mov	bx, dx
	mov	word ptr es:[COMM_EXEC_ENV_BASE], bx
	mov	word ptr es:[COMM_EXEC_ENV_BASE+2], ax
	call	@@4
	call	@@14
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0
	jne	@@3
	call	@@15
@@3:	mov	al, byte ptr es:[COMM_LOAD_ERROR]
	push	ax
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	ah, 3Eh
	call	DOS_INT21
	pop	ax
	mov	byte ptr es:[COMM_LOAD_ERROR], al
	add	sp, 64h
	pop	bp
	ret
@@4:	push	es
	mov	bx, word ptr [bp+YO_DESC_OFFSET]
	mov	ax, word ptr [bp+YO_DESC_OFFSET+2]
	call	SET_WINDOW_BASE
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	push	cx
	mov	cl, 2
	call	SHL_32_B
	pop	cx
	xor	cx, cx
	mov	cx, bx
	call	TASK_LDT_DATA
	push	ds
	pop	es
	mov	ds, word ptr cs:SEL_WINDOW
	xor	di, di
	mov	si, di
	rep movsw
	pop	es
	mov	bx, word ptr [bp+YO_MEMORY_SIZE]
	mov	ax, word ptr [bp+YO_MEMORY_SIZE+2]
	add	bx, 100h
	adc	ax, 0
	call	ALLOC_LINEAR_ROUNDED
	cmp	ax, 0
	je	@@5
	TRACE	TM_NO_LOAD_MEMORY
	mov	byte ptr es:[COMM_LOAD_ERROR], 8
	ret
@@5:	mov	ax, word ptr [bp+YO_MEMORY_SIZE]
	or	ax, word ptr [bp+YO_MEMORY_SIZE+2]
	je	@@6
	mov	bx, dx
	mov	ax, cx
	sub	bx, word ptr [bp+YO_IMAGE_OFFSET]
	sbb	ax, word ptr [bp+YO_IMAGE_OFFSET+2]
	mov	word ptr [bp+YO_MEMORY_SIZE], bx
	mov	word ptr [bp+YO_MEMORY_SIZE+2], ax
@@6:	mov	ax, cx
	mov	bx, dx
	mov	word ptr es:[COMM_EXEC_PSP_BASE], bx
	mov	word ptr es:[COMM_EXEC_PSP_BASE+2], ax
	xor	si, si
	xor	di, di
	call	TASK_LDT_DATA
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	add	bx, word ptr es:[COMM_EXEC_PSP_BASE]
	adc	ax, word ptr es:[COMM_EXEC_PSP_BASE+2]
	push	ax
	push	bx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	pop	bx
	pop	ax
	mov	word ptr [si+8+D_BASE_LO], bx
	mov	byte ptr [si+8+D_BASE_MID], al
	mov	byte ptr [si+8+D_BASE_HI], ah
	call	@@19
	mov	word ptr es:[COMM_EXEC_PSP_DESC], si
	mov	di, si
	push	es
	add	bx, 1
	adc	ax, 0
	call	TASK_GDT_ALIAS
	mov	word ptr es:[si+SG_SIZE_LO], bx
	mov	word ptr es:[si+SG_SIZE_HI], ax
	mov	word ptr es:[si+8+SG_SIZE_LO], bx
	mov	word ptr es:[si+8+SG_SIZE_HI], ax
	mov	word ptr es:[si+SG_FLAGS], 8000h
	mov	word ptr es:[si+SG_LINK], 0
	mov	word ptr es:[si+8+SG_FLAGS], 8000h
	mov	cx, si
	shr	cx, 3
	or	ch, 40h
	mov	word ptr es:[si+8+SG_LINK], cx
	pop	es
	add	si, 10h
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	sub	bx, 2
	sbb	ax, 0
	mov	word ptr [bp+YO_DESC_COUNT], bx
	mov	word ptr [bp+YO_DESC_COUNT+2], ax
	or	ax, bx
	cmp	ax, 0
	jne	@@7
	jmp	@@8
@@7:	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	add	bx, word ptr [bp+YO_MEMORY_SIZE]
	adc	ax, word ptr [bp+YO_MEMORY_SIZE+2]
	push	ax
	push	bx
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	pop	bx
	pop	ax
	mov	word ptr [si+8+D_BASE_LO], bx
	mov	byte ptr [si+8+D_BASE_MID], al
	mov	byte ptr [si+8+D_BASE_HI], ah
	call	@@19
	push	es
	add	bx, 1
	adc	ax, 0
	call	TASK_GDT_ALIAS
	mov	word ptr es:[si+SG_SIZE_LO], bx
	mov	word ptr es:[si+SG_SIZE_HI], ax
	mov	word ptr es:[si+8+SG_SIZE_LO], bx
	mov	word ptr es:[si+8+SG_SIZE_HI], ax
	mov	cx, di
	shr	cx, 3
	or	ch, 80h
	or	word ptr es:[di+SG_FLAGS], 4000h
	mov	word ptr es:[si+SG_FLAGS], cx
	mov	word ptr es:[si+SG_LINK], 0A000h
	mov	word ptr es:[si+8+SG_FLAGS], cx
	mov	word ptr es:[si+8+SG_LINK], 0A000h
	pop	es
	add	si, 10h
	mov	bx, word ptr [bp+YO_DESC_COUNT]
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]
	sub	bx, 2
	sbb	ax, 0
	mov	word ptr [bp+YO_DESC_COUNT], bx
	mov	word ptr [bp+YO_DESC_COUNT+2], ax
	or	ax, bx
	cmp	ax, 0
	je	@@8
	jmp	@@7
@@8:	call	TASK_DATA
	cmp	word ptr ds:[TASK_LDT_TOP], si
	jae	@@9
	mov	word ptr ds:[TASK_LDT_TOP], si
@@9:	mov	ax, word ptr [bp+YO_MEMORY_SIZE]
	or	ax, word ptr [bp+YO_MEMORY_SIZE+2]
	jne	@@10
	jmp	@@13
@@10:	mov	ds, word ptr cs:SEL_GDT_ALIAS
	push	si
	push	di
	push	es
	mov	bx, word ptr es:[COMM_EXEC_PSP_BASE]
	mov	ax, word ptr es:[COMM_EXEC_PSP_BASE+2]
	add	bx, 100h
	adc	ax, 0
	mov	word ptr ds:[GDT_WINDOW_BASE_LO], bx
	mov	byte ptr ds:[GDT_WINDOW_BASE_MID], al
	mov	byte ptr ds:[GDT_WINDOW_BASE_HI], ah
	mov	bx, word ptr [bp+YO_IMAGE_OFFSET]
	mov	ax, word ptr [bp+YO_IMAGE_OFFSET+2]
	add	bx, 100h
	adc	ax, 0
	mov	word ptr ds:[GDT_COPY_BASE_LO], bx
	mov	byte ptr ds:[GDT_COPY_BASE_MID], al
	mov	byte ptr ds:[GDT_COPY_BASE_HI], ah
	cld
	xor	si, si
	mov	di, si
	cmp	word ptr [bp+YO_IMAGE_SIZE+2], 0
	je	@@12
@@11:	push	ds
	mov	ax, 30h
	mov	es, ax
	mov	ax, 0E0h
	mov	ds, ax
	mov	cx, 8000h
	rep movsw
	pop	ds
	inc	byte ptr ds:[GDT_WINDOW_BASE_MID]
	inc	byte ptr ds:[GDT_COPY_BASE_MID]
	mov	bx, word ptr [bp+YO_IMAGE_SIZE]
	mov	ax, word ptr [bp+YO_IMAGE_SIZE+2]
	dec	word ptr [bp+YO_IMAGE_SIZE+2]
	jne	@@11
@@12:	mov	cx, word ptr [bp+YO_IMAGE_SIZE]
	push	ds
	mov	ax, 30h
	mov	es, ax
	mov	ax, 0E0h
	mov	ds, ax
	rep movsb
	pop	ds
	pop	es
	pop	di
	pop	si
@@13:	ret
@@14:	push	ds
	call	TASK_DATA
	mov	ax, 1
	call	ALLOC_SELECTORS
	push	bx
	push	0FFFFh
	push	word ptr es:[COMM_EXEC_ENV_BASE+2]
	push	word ptr es:[COMM_EXEC_ENV_BASE]
	push	0
	mov	ax, ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	push	word ptr ds:[KD_EXEC_EXTRA_SIZE]
	mov	ds, ax
	push	92h
	push	0
	call	MAKE_SELECTOR
	mov	word ptr es:[COMM_EXEC_ENV_SEL], ax
	mov	word ptr ds:[TASK_ENV_SEL], ax
	mov	ax, 1
	call	ALLOC_SELECTORS
	push	bx
	mov	ax, word ptr es:[COMM_EXEC_PSP_DESC]
	shr	ax, 3
	push	ax
	push	word ptr es:[COMM_EXEC_PSP_BASE+2]
	push	word ptr es:[COMM_EXEC_PSP_BASE]
	push	0
	push	100h
	push	92h
	push	0
	call	MAKE_SELECTOR
	mov	word ptr es:[COMM_EXEC_PSP_SEL], ax
	mov	word ptr ds:[TASK_PSP_SEL], ax
	pop	ds
	ret
@@15:	call	TASK_DATA
	mov	ax, word ptr [bp+YO_DS]
	mov	dx, 4453h
	call	@@16
	mov	word ptr ds:[T_DS], ax
	mov	ax, word ptr [bp+YO_SS]
	mov	dx, 5353h
	call	@@16
	mov	word ptr ds:[T_SS], ax
	mov	ax, word ptr [bp+YO_CS]
	mov	dx, 4353h
	call	@@16
	mov	word ptr ds:[T_CS], ax
	mov	ax, word ptr [bp+YO_ES]
	mov	dx, 4553h
	call	@@16
	mov	word ptr ds:[T_ES], ax
	mov	bx, word ptr [bp+YO_EDI]
	mov	ax, word ptr [bp+YO_EDI+2]
	mov	word ptr ds:[T_DI], bx
	mov	bx, word ptr [bp+YO_ESI]
	mov	ax, word ptr [bp+YO_ESI+2]
	mov	word ptr ds:[T_SI], bx
	mov	bx, word ptr [bp+YO_EBP]
	mov	ax, word ptr [bp+YO_EBP+2]
	mov	word ptr ds:[T_BP], bx
	mov	bx, word ptr [bp+YO_ESP]
	mov	ax, word ptr [bp+YO_ESP+2]
	mov	word ptr ds:[T_SP], bx
	mov	bx, word ptr [bp+YO_EBX]
	mov	ax, word ptr [bp+YO_EBX+2]
	mov	word ptr ds:[T_BX], bx
	mov	bx, word ptr [bp+YO_EDX]
	mov	ax, word ptr [bp+YO_EDX+2]
	mov	word ptr ds:[T_DX], bx
	mov	bx, word ptr [bp+YO_ECX]
	mov	ax, word ptr [bp+YO_ECX+2]
	mov	word ptr ds:[T_CX], bx
	mov	bx, word ptr [bp+YO_EAX]
	mov	ax, word ptr [bp+YO_EAX+2]
	mov	word ptr ds:[T_AX], bx
	mov	bx, word ptr [bp+YO_EIP]
	mov	ax, word ptr [bp+YO_EIP+2]
	mov	word ptr ds:[T_IP], bx
	mov	bx, 3202h
	mov	word ptr ds:[T_FLAGS], bx
	ret
@@16:	cmp	ax, 3
	ja	@@17
	ret
@@17:	lar	bx, ax
	jne	@@18
	ret
@@18:	push	ax
	TRACE	TM_BAD_SELECTOR, 2
	mov	ax, 3
	ret
@@19:	push	cx
	push	dx
	mov	bx, word ptr [si+D_LIMIT]
	mov	al, byte ptr [si+D_LIMIT_HI]
	mov	cl, al
	and	ax, 0Fh
	and	cl, 80h
	je	@@20
	push	cx
	mov	cl, 0Ch
	call	SHL_32_B
	pop	cx
	add	bx, 0FFFh
	adc	ax, 0
@@20:	pop	dx
	pop	cx
	ret
	db	9 dup (0)
; INT21_FCB_CALL: INT 21h functions 0Fh, 10h, 13h, 16h, 17h, 23h, 24h (from INT21_TABLE).
INT21_FCB_CALL	equ	$
	push	ds
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	call	@@64
	mov	word ptr es:[di+PK_FUNCTION], DF_FCB
	call	@@63
	call	@@65
	call	RELEASE_PACKET
	pop	ds
	ret
; INT21_FCB_FIND: INT 21h functions 11h, 12h (from INT21_TABLE).
INT21_FCB_FIND	equ	$
	push	es
	push	ds
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	call	@@64
	xor	cx, cx
	mov	cx, 2Ch
	call	ATTACH_BUFFER2
	mov	word ptr es:[di+PK_FUNCTION], DF_FCB_DTA
	call	@@63
	call	@@65
	call	@@68
	call	RELEASE_PACKET
	pop	ds
	pop	es
	ret
; INT21_FCB_READ: INT 21h functions 14h, 21h (from INT21_TABLE).
INT21_FCB_READ	equ	$
; an FCB's record size word (SI moved past an extended FCB's 7-byte header first)
FCB_RECORD_SIZE	equ	0Eh
	mov	si, word ptr [bp+FR_DX]
	mov	al, byte ptr [si]
	cmp	al, 0FFh
	jne	@@21
	push	ax
	xor	ax, ax
	mov	ax, 7
	add	si, ax
	pop	ax
@@21:	mov	ax, word ptr [si+FCB_RECORD_SIZE]
	xor	cx, cx
	mov	cx, ax
	cmp	cx, 1000h
	jbe	@@22
	jmp	@@61
@@22:	push	es
	push	ds
@@23:	push	cx
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	call	ATTACH_BUFFER2
	call	@@64
	mov	word ptr es:[di+PK_FUNCTION], DF_FCB_DTA
	call	@@63
	pop	cx
	call	@@68
	call	@@65
	call	RELEASE_PACKET
	pop	ds
	pop	es
	ret
; INT21_FCB_WRITE: INT 21h functions 15h, 22h (from INT21_TABLE).
INT21_FCB_WRITE	equ	$
	mov	si, word ptr [bp+FR_DX]
	mov	al, byte ptr [si]
	cmp	al, 0FFh
	jne	@@24
	push	ax
	xor	ax, ax
	mov	ax, 7
	add	si, ax
	pop	ax
@@24:	mov	ax, word ptr [si+FCB_RECORD_SIZE]
	xor	cx, cx
	mov	cx, ax
	cmp	cx, 1000h
	jbe	@@25
	jmp	@@61
@@25:	push	es
	push	ds
@@26:	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	call	ATTACH_BUFFER2
	push	ds
	push	di
	mov	di, si
	call	TASK_DTA
	call	COPY_BYTES
	pop	di
	pop	ds
	call	@@64
	mov	word ptr es:[di+PK_FUNCTION], DF_FCB_DTA
	call	@@63
	call	@@65
	call	RELEASE_PACKET
	pop	ds
	pop	es
	ret
; INT21_ALLOC_INFO: INT 21h functions 1Bh, 1Ch (from INT21_TABLE).
INT21_ALLOC_INFO	equ	$
	push	ds
	push	es
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_FUNCTION], DF_DRIVE_INFO
	call	@@63
	mov	cx, word ptr es:[di+PK_SI]
	call	TASK_PSP
	xor	bx, bx
	mov	bx, 3Ch
	mov	ds, ax
	mov	byte ptr [bx], cl
	mov	word ptr [bp+FR_BX], bx
	and	word ptr [bp+FR_FLAGS], -2
	call	RELEASE_PACKET
	pop	es
	pop	ds
	ret
; INT21_27_RANDOM_BLOCK_READ: INT 21h function 27h (from INT21_TABLE).
INT21_27_RANDOM_BLOCK_READ	equ	$
	mov	si, word ptr [bp+FR_DX]
	mov	al, byte ptr [si]
	cmp	al, 0FFh
	jne	@@27
	push	ax
	xor	ax, ax
	mov	ax, 7
	add	si, ax
	pop	ax
@@27:	mov	cx, word ptr [bp+FR_CX]
	mov	ax, word ptr [si+FCB_RECORD_SIZE]
	cmp	ax, 1000h
	jbe	@@28
	jmp	@@61
@@28:	mul	cx
	jno	@@29
	jmp	@@32
@@29:	cmp	dx, 0
	je	@@30
	jmp	@@32
@@30:	cmp	ax, 1000h
	jbe	@@31
	jmp	@@32
@@31:	push	es
	push	ds
	mov	cx, ax
	jmp	@@23
@@32:	push	ds
	push	es
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	cx, 1000h
	call	ATTACH_BUFFER2
	mov	si, word ptr [bp+FR_DX]
; a bug: SI is FR_DX again, not moved past an extended FCB's 7-byte header (as @@27 does), so an
; extended FCB gives a wrong record size (and idiv faults on 0)
	mov	ax, word ptr [si+FCB_RECORD_SIZE]	; (*1)
	mov	bx, ax
	mov	cx, ax
	xor	dx, dx
	mov	ax, 1000h
	idiv	cx
	mov	cx, word ptr [bp+FR_CX]
; The frame built here for a read in 4K chunks (BP is the REG_FRAME's again after it):
RBR_CHUNK_RECORDS	equ	-2	; records that fit in the 4K buffer (1000h over the record size)
RBR_DONE	equ	-4	; records read so far, returned in CX
RBR_LEFT	equ	-6	; records still to read
RBR_RECORD_SIZE	equ	-8	; the FCB's record size
RBR_RESULT	equ	-0Ah	; the last result byte (AL) from the base, returned in AL
RBR_FCB_LENGTH	equ	-0Ch	; bytes of FCB copied back (2Ch extended, 25h normal)
RBR_DTA_SEG	equ	-0Eh	; the task's DTA, where the next records go: segment
RBR_DTA_OFF	equ	-12h	; and offset, advanced after each chunk
RBR_FCB_SEG	equ	-14h	; the caller's FCB: segment
RBR_FCB_OFF	equ	-18h	; and offset
	push	bp
	mov	bp, sp
	sub	sp, 18h
	mov	word ptr [bp+RBR_CHUNK_RECORDS], ax
	mov	word ptr [bp+RBR_LEFT], cx
	mov	word ptr [bp+RBR_RECORD_SIZE], bx
	mov	word ptr [bp+RBR_DONE], 0
	mov	word ptr [bp+RBR_RESULT], 0
	mov	word ptr [bp+RBR_FCB_SEG], ds
	mov	word ptr [bp+RBR_FCB_OFF], si
	xor	cx, cx
	mov	al, byte ptr [si]
	cmp	al, 0FFh
	jne	@@33
	mov	cx, 2Ch
	jmp	@@34
@@33:	mov	cx, 25h
@@34:	mov	word ptr [bp+RBR_FCB_LENGTH], cx
	push	di
	push	si
	call	ATTACH_BUFFER
	mov	di, si
	pop	si
	call	COPY_BYTES
	pop	di
	push	ds
	call	TASK_DTA
	mov	word ptr [bp+RBR_DTA_SEG], ds
	mov	word ptr [bp+RBR_DTA_OFF], si
	pop	ds
@@35:	mov	cx, word ptr [bp+RBR_LEFT]
	cmp	cx, 0
	jne	@@36
	jmp	@@40
@@36:	cmp	cx, word ptr [bp+RBR_CHUNK_RECORDS]
	jbe	@@37
	mov	cx, word ptr [bp+RBR_CHUNK_RECORDS]
@@37:	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_FCB_DTA
	mov	byte ptr es:[di+PK_FLAGS], PF_REQUEST+PF_KEEP
	mov	word ptr es:[di+PK_AX], 2700h
	mov	word ptr es:[di+PK_CX], cx
	call	SEND_AND_WAIT
	mov	ax, word ptr es:[di+PK_AX]
	mov	cx, word ptr es:[di+PK_CX]
	mov	byte ptr [bp+RBR_RESULT], al
	cmp	al, 1
	jne	@@38
	jmp	@@40
@@38:	cmp	al, 2
	jne	@@39
	jmp	@@40
@@39:	mov	ax, cx
	add	word ptr [bp+RBR_DONE], ax
	sub	word ptr [bp+RBR_LEFT], ax
	push	di
	push	ds
	push	es
	xor	cx, cx
	xor	dx, dx
	mul	word ptr [bp+RBR_RECORD_SIZE]
	mov	cx, ax
	mov	al, byte ptr es:[di+PK_BUFFER2]
	call	PACKET_DATA_AREA
	mov	ax, es
	mov	ds, ax
	mov	es, word ptr [bp+RBR_DTA_SEG]
	mov	di, word ptr [bp+RBR_DTA_OFF]
	call	COPY_BYTES
	mov	word ptr [bp+RBR_DTA_OFF], di
	pop	es
	pop	ds
	pop	di
	jmp	@@35
@@40:	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA_AREA
	push	di
	push	ds
	push	es
	pop	ds
	pop	es
	mov	cx, word ptr [bp+RBR_FCB_LENGTH]
	mov	es, word ptr [bp+RBR_FCB_SEG]
	mov	di, word ptr [bp+RBR_FCB_OFF]
	call	COPY_BYTES
	push	ds
	push	es
	pop	ds
	pop	es
	pop	di
	mov	cx, word ptr [bp+RBR_DONE]
	mov	bl, byte ptr [bp+RBR_RESULT]
	mov	sp, bp
	pop	bp
	call	RELEASE_PACKET
	mov	word ptr [bp+FR_CX], cx
	mov	word ptr [bp+FR_CX+2], 0
	mov	ax, word ptr [bp+FR_AX]
	mov	al, bl
	mov	word ptr [bp+FR_AX], ax
	cmp	al, 0
	jne	@@41
	and	word ptr [bp+FR_FLAGS], -2
	jmp	@@42
@@41:	or	word ptr [bp+FR_FLAGS], 1
@@42:	pop	es
	pop	ds
	ret
; FCB_RANDOM_BLOCK_WRITE: DOS random block write (AX=2800h) on the FCB at DS:DX with CX records.
; Small transfers go out in one packet; larger ones are sent from the DTA in 4K chunks, the FCB
; copied back each time, and CX and AL set from the result.
FCB_RANDOM_BLOCK_WRITE	equ	$	; (an equate: a label would end the routine's @@ scope)
	xchg	ax, cx
	push	ax
	mov	al, 46h
	mov	ah, 1
	call	TRACE_CHAR
	pop	ax
	xchg	ax, cx
	xchg	bx, cx
	push	ax
	mov	al, 20h
	mov	ah, 1
	call	TRACE_CHAR
	pop	ax
	xchg	bx, cx
	mov	si, word ptr [bp+FR_DX]
	mov	al, byte ptr [si]
	cmp	al, -1
	jne	@@43
	push	ax
	xor	ax, ax
	mov	ax, 7
	add	si, ax
	pop	ax
@@43:	mov	cx, word ptr [bp+FR_CX]
	mov	ax, word ptr [si+FCB_RECORD_SIZE]
	cmp	ax, 1000h
	jbe	@@44
	jmp	near ptr @@61
@@44:	mul	cx
	jno	@@45
	jmp	@@48
@@45:	cmp	dx, 0
	je	@@46
	jmp	@@48
@@46:	cmp	ax, 1000h
	jbe	@@47
	jmp	@@48
@@47:	push	es
	push	ds
	mov	cx, ax
	jmp	near ptr @@26
@@48:	push	ds
	push	es
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	cx, 1000h
	call	ATTACH_BUFFER2
	mov	si, word ptr [bp+FR_DX]
; a bug: as at INT21_27_RANDOM_BLOCK_READ (*1), an extended FCB's header is not skipped here (unlike
; @@43)
	mov	ax, word ptr [si+FCB_RECORD_SIZE]	; (*2)
	mov	bx, ax
	mov	cx, ax
	xor	dx, dx
	mov	ax, 1000h
	idiv	cx
	mov	cx, word ptr [bp+FR_CX]
; The frame built here for a write in 4K chunks (BP is the REG_FRAME's again after it):
RBW_CHUNK_RECORDS	equ	-2	; records that fit in the 4K buffer (1000h over the record size)
RBW_CHUNK_BYTES	equ	-4	; RBW_CHUNK_RECORDS times the record size (set, not read)
RBW_DONE	equ	-6	; records written so far, returned in CX
RBW_LEFT	equ	-8	; records still to write
RBW_RECORD_SIZE	equ	-0Ah	; the FCB's record size (not read again)
RBW_RESULT	equ	-0Ch	; the last result byte (AL) from the base, returned in AL
RBW_FCB_LENGTH	equ	-0Eh	; bytes of FCB copied back (2Ch extended, 25h normal)
RBW_DTA_SEG	equ	-10h	; the task's DTA, where the next records come from: segment
RBW_DTA_OFF	equ	-14h	; and offset, advanced after each chunk
RBW_FCB_SEG	equ	-16h	; the caller's FCB: segment
RBW_FCB_OFF	equ	-1Ah	; and offset
	push	bp
	mov	bp, sp
	sub	sp, 1Ah
	mov	word ptr [bp+RBW_CHUNK_RECORDS], ax
	mov	word ptr [bp+RBW_LEFT], cx
	mov	word ptr [bp+RBW_RECORD_SIZE], bx
	mul	bx
	mov	word ptr [bp+RBW_CHUNK_BYTES], ax
	mov	word ptr [bp+RBW_DONE], 0
	mov	word ptr [bp+RBW_RESULT], 0
	mov	word ptr [bp+RBW_FCB_SEG], ds
	mov	word ptr [bp+RBW_FCB_OFF], si
	xor	cx, cx
	mov	al, byte ptr [si]
	cmp	al, -1
	jne	@@49
	mov	cx, 2Ch
	jmp	@@50
@@49:	mov	cx, 25h
@@50:	mov	word ptr [bp+RBW_FCB_LENGTH], cx
	push	di
	push	si
	call	ATTACH_BUFFER
	mov	di, si
	pop	si
	call	COPY_BYTES
	pop	di
	push	ds
	call	TASK_DTA
	mov	word ptr [bp+RBW_DTA_SEG], ds
	mov	word ptr [bp+RBW_DTA_OFF], si
	pop	ds
@@51:	mov	cx, word ptr [bp+RBW_LEFT]
	cmp	cx, 0
	jne	@@52
	jmp	near ptr @@56
@@52:	cmp	cx, word ptr [bp+RBW_CHUNK_RECORDS]
	jbe	@@53
	mov	cx, word ptr [bp+RBW_CHUNK_RECORDS]
@@53:	push	cx
	push	di
	push	ds
	push	es
	xor	cx, cx
; a bug: this pops the ES pushed above, so CX is the packet's selector (the communication area's,
; 28h), not the chunk's byte count (RBW_CHUNK_BYTES, set but never read): 28h bytes are copied from
; the DTA per chunk while the base writes whole records
	pop	cx	; (*1)
	push	cx
	mov	al, byte ptr es:[di+PK_BUFFER2]
	call	PACKET_DATA_AREA
	mov	di, si
	mov	ds, word ptr [bp+RBW_DTA_SEG]
	mov	si, word ptr [bp+RBW_DTA_OFF]
	call	COPY_BYTES
	mov	word ptr [bp+RBW_DTA_OFF], si
	pop	es
	pop	ds
	pop	di
	pop	cx
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_FCB_DTA
	mov	byte ptr es:[di+PK_FLAGS], PF_REQUEST+PF_KEEP
	mov	word ptr es:[di+PK_AX], 2800h
	mov	word ptr es:[di+PK_CX], cx
	call	SEND_AND_WAIT
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA_AREA
	push	di
	push	ds
	push	es
	pop	ds
	pop	es
	xor	cx, cx
	mov	cx, word ptr [bp+RBW_FCB_LENGTH]
	mov	es, word ptr [bp+RBW_FCB_SEG]
	mov	di, word ptr [bp+RBW_FCB_OFF]
	call	COPY_BYTES
	push	ds
	push	es
	pop	ds
	pop	es
	pop	di
	mov	ax, word ptr es:[di+PK_AX]
	mov	cx, word ptr es:[di+PK_CX]
	mov	byte ptr [bp+RBW_RESULT], al
	cmp	al, 1
	jne	@@54
	jmp	@@56
@@54:	cmp	al, 2
	jne	@@55
	jmp	@@56
@@55:	mov	ax, cx
	add	word ptr [bp+RBW_DONE], ax
	sub	word ptr [bp+RBW_LEFT], ax
	jmp	near ptr @@51
@@56:	mov	cx, word ptr [bp+RBW_DONE]
	mov	bl, byte ptr [bp+RBW_RESULT]
	mov	sp, bp
	pop	bp
	call	RELEASE_PACKET
	mov	word ptr [bp+FR_CX], cx
	mov	word ptr [bp+FR_CX+2], 0
	mov	ax, word ptr [bp+FR_AX]
	mov	al, bl
	mov	word ptr [bp+FR_AX], ax
	cmp	al, 0
	jne	@@57
	and	word ptr [bp+FR_FLAGS], -2
	jmp	@@58
@@57:	or	word ptr [bp+FR_FLAGS], 1
@@58:	pop	es
	pop	ds
	ret
; INT21_29_PARSE_NAME: INT 21h function 29h (from INT21_TABLE).
INT21_29_PARSE_NAME	equ	$
	push	ds
	push	es
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	si, word ptr [bp+FR_DI]
	push	ds
	mov	ds, word ptr [bp+FR_ES]
	xor	cx, cx
	mov	al, byte ptr [si]
	cmp	al, -1
	jne	@@59
	mov	cx, 2Ch
	jmp	@@60
@@59:	mov	cx, 25h
@@60:	call	ATTACH_BUFFER
	push	di
	mov	di, si
	mov	si, word ptr [bp+FR_DI]
	push	cx
	call	COPY_BYTES
	pop	cx
	pop	di
	pop	ds
	push	cx
	push	es
	mov	al, 0Dh
	push	ds
	pop	es
	push	di
	mov	di, word ptr [bp+FR_SI]
	call	STRING_LENGTH
	pop	di
	pop	es
	call	ATTACH_BUFFER2
	push	di
	mov	di, si
	mov	si, word ptr [bp+FR_SI]
	call	COPY_UNTIL
	pop	di
	pop	cx
	mov	word ptr es:[di+PK_FUNCTION], DF_PARSE_NAME
	call	SEND_DOS_CALL
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA_AREA
	push	di
	mov	ds, word ptr [bp+FR_ES]
	mov	di, word ptr [bp+FR_DI]
	push	ds
	push	es
	pop	ds
	pop	es
	call	COPY_BYTES
	push	ds
	push	es
	pop	ds
	pop	es
	pop	di
	mov	cx, word ptr es:[di+PK_SI]
	add	word ptr [bp+FR_SI], cx
	call	RELEASE_PACKET
	pop	es
	pop	ds
	ret
@@61:	call	EMPTY_ERROR_HOOK
	TRACE	TM_FCB_RECORD_TOO_BIG
	call	TRACE_ENABLED
	jb	@@62
	TRACE	TM_CANNOT_CONTINUE
	jmp	ABORT_TO_KERNEL
@@62:	int	3
	ret
SEND_DOS_CALL	equ	$	; (an equate: a label here would end the routine's @@ scope)
@@63:	call	FRAME_TO_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	call	SEND_AND_WAIT
	call	PACKET_TO_FRAME
	ret
@@64:	xor	cx, cx
	mov	cx, 2Ch
	call	ATTACH_BUFFER
	push	di
	mov	di, si
	mov	si, word ptr [bp+FR_DX]
	call	COPY_BYTES
	pop	di
	ret
@@65:	xor	cx, cx
	mov	si, word ptr [bp+FR_DX]
	mov	al, byte ptr [si]
	cmp	al, 0FFh
	jne	@@66
	mov	cx, 2Ch
	jmp	@@67
@@66:	mov	cx, 25h
@@67:	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA_AREA
	push	di
	mov	di, word ptr [bp+FR_DX]
	push	ds
	push	es
	pop	ds
	pop	es
	push	cx
	call	COPY_BYTES
	pop	cx
	push	ds
	push	es
	pop	ds
	pop	es
	pop	di
	ret
@@68:	mov	al, byte ptr es:[di+PK_BUFFER2]
	call	PACKET_DATA_AREA
	push	ds
	push	di
	push	si
	call	TASK_DTA
	mov	di, si
	pop	si
	push	ds
	push	es
	pop	ds
	pop	es
	call	COPY_BYTES
	push	ds
	push	es
	pop	ds
	pop	es
	pop	di
	pop	ds
	ret
	db	0Ch dup (0)

SNDT_CODE	equ	4	; the trace code (the word pushed last), sent as PK_FUNCTION
SNDT_COUNT	equ	6	; bytes of data pushed before it (0: none), sent as PK_AX
SNDT_DATA	equ	8	; the data, copied into the packet's buffer
; SEND_TRACE: a trace request (28h) sent to the base.
SEND_TRACE:	push	bp
	mov	bp, sp
	push	ax
	push	cx
	push	es
	push	di
	push	si
	push	ds
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	al, PF_REQUEST
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_TRACE
	mov	ax, word ptr [bp+SNDT_CODE]
	mov	word ptr es:[di+PK_FUNCTION], ax
	mov	cx, word ptr [bp+SNDT_COUNT]
	mov	word ptr es:[di+PK_AX], cx
	cmp	cx, 0
	je	@@1
	call	ATTACH_BUFFER
	push	si
	push	di
	push	ss
	pop	ds
	mov	di, si
	mov	si, bp
	add	si, SNDT_DATA
	cld
	rep movsb
	pop	di
	pop	si
@@1:	call	SEND_AND_WAIT
	call	RELEASE_PACKET
	pop	ds
	pop	si
	pop	di
	pop	es
	pop	cx
	pop	ax
	pop	bp
	ret

; TRACE_ENABLED: carry when tracing is on ([27h] bit 4); then empty hook routines.
TRACE_ENABLED:	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	test	word ptr ds:[KD_OPTION_FLAGS], TRO_MESSAGES
	jne	@@1
	clc
	jmp	@@2
@@1:	stc
@@2:	pop	ds
	ret
	db	0Eh dup (0)
	ret
; INT21_F4: INT 21h function F4h (from INT21_EXT_TABLE).
INT21_F4	equ	$
	ret
	db	0Eh dup (0)
; INT21_82_83_84_93: INT 21h functions 82h, 83h, 84h, 93h (from INT21_TABLE).
INT21_82_83_84_93	equ	$
	ret
	db	0Fh dup (0)

; SET_TASK_STACK: the task AX's ring 0 stack set: T_SP0 = BX, TASK_BASE_SP = BX-0Ch (the SP the
; exception handlers see after their first push when an interrupt without an error code came from
; ring 3, which they take for a hardware IRQ). Called by ALLOC_TSS (5C4h), and by TASK_ENTRY_SAVE
; and TASK_ENTRY_RETURN, which move T_SP0 down and back around a call into a task.
SET_TASK_STACK:	push	ds
	push	ax
	push	bx
	call	TASK_DATA_OF
	mov	word ptr ds:[T_SP0], bx
	sub	bx, 0Ch
	mov	word ptr ds:[TASK_BASE_SP], bx
	pop	bx
	pop	ax
	pop	ds
	ret
; REFLECT_IRQ_IRET: a separate entry after SET_TASK_STACK (jumped to by INT_STUB_REFLECT and the
; IRQ paths of the exception handlers, BX pushed): REFLECT_IRQ, BX popped, iret.
REFLECT_IRQ_IRET:	call	REFLECT_IRQ
	pop	bx
	iret
	db	6 dup (0)

; COPY_TO_ENVIRONMENT: the environment strings at ES:SI (up to the empty one) copied into the
; current task's environment (TASK_ENVIRONMENT), followed by the word 1 and the program's full name
; (INT 21h function 60h of COMM_PROGRAM_NAME); the buffers of the packet
; DI given back (RELEASE_BUFFERS). The CX passed (the environment size) is not used.
COPY_TO_ENVIRONMENT:	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	push	es
	push	di
	push	si
	mov	bx, di
	push	es
	pop	ds
	push	si
	call	TASK_ENVIRONMENT
	mov	es, ax
	mov	di, si
	pop	si
	cld
@@1:	lodsb
	nop
	stosb
	nop
	cmp	al, 0
	jne	@@1
	lodsb
	nop
	stosb
	nop
	cmp	al, 0
	jne	@@1
	mov	al, 1
	stosb
	nop
	xor	al, al
	stosb
	nop
	push	es
	push	di
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	di, bx
	call	RELEASE_BUFFERS
	pop	di
	pop	es
	mov	ds, word ptr cs:SEL_COMM_AREA
	mov	si, COMM_PROGRAM_NAME
	mov	ah, DOS_TRUENAME
	int	21h
	pop	si
	pop	di
	pop	es
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
	db	0Fh dup (0)

; OPEN_PROGRAM_FILE: COMM_PROGRAM_NAME upper-cased in place and
; opened for reading (DOS 3Dh); its handle stored in COMM_PROGRAM_HANDLE, AX 0, or AX the DOS
; error.
OPEN_PROGRAM_FILE:	push	ds
	push	es
	push	bx
	push	cx
	push	dx
	push	di
	push	si
	mov	si, COMM_PROGRAM_NAME
	mov	di, si
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	ds, word ptr cs:SEL_COMM_AREA
	cld
@@1:	lodsb
	cmp	al, 61h
	jb	@@2
	cmp	al, 7Ah
	ja	@@2
	sub	al, 20h
@@2:	stosb
	cmp	al, 0
	jne	@@1
	xor	dx, dx
	mov	dx, COMM_PROGRAM_NAME
	xor	al, al
	mov	ah, 3Dh
	call	DOS_INT21
	jae	@@3
	jmp	@@4
@@3:	mov	word ptr es:[COMM_PROGRAM_HANDLE], ax
	xor	ax, ax
@@4:	pop	si
	pop	di
	pop	dx
	pop	cx
	pop	bx
	pop	es
	pop	ds
	ret

; FILE_EXTENSION: DS:SI = the last '.' of COMM_PROGRAM_NAME (DS set to ES; the name's start when
; it has none); AX 0.
FILE_EXTENSION:	push	cx
	push	di
	mov	ax, es
	mov	ds, ax
	mov	di, COMM_PROGRAM_NAME
	xor	al, al
	mov	cx, 0FFh
	cld
	repne scasb
	dec	di
	mov	cx, di
	sub	cx, COMM_PROGRAM_NAME
	mov	al, 2Eh
	std
	repne scasb
	mov	si, di
	inc	si
	cld
	xor	ax, ax
	pop	di
	pop	cx
	ret

; READ_PROGRAM_HEADER: the first 24h bytes at the program's place in its file (COMM_PROGRAM_POS in
; COMM_PROGRAM_HANDLE) read into COMM_EXE_HEADER for IDENTIFY_PROGRAM's signature tests; AX 0, or
; the DOS error with carry; COMM_LOAD_ERROR cleared; DS = ES.
READ_PROGRAM_HEADER:	push	ds
	push	bx
	push	dx
	mov	byte ptr es:[COMM_LOAD_ERROR], 0
	mov	ax, es
	mov	ds, ax
	mov	bx, word ptr es:[COMM_PROGRAM_POS]
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]
	mov	cx, ax
	mov	dx, bx
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	al, 0
	mov	ah, 42h
	call	DOS_INT21
	jae	@@1
	jmp	@@2
@@1:	xor	dx, dx
	mov	dx, 1EDh
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	xor	cx, cx
	mov	cx, 24h
	mov	ah, 3Fh
	call	DOS_INT21
	jb	@@2
	xor	ax, ax
@@2:	pop	dx
	pop	bx
	pop	ds
	ret
	db	0Dh dup (0)

; FIX_SELECTOR_FAULT_ON: set by the exec header's flag bit 0; when nonzero GP_FAULT_HANDLER calls
; FIX_SELECTOR_FAULT.
FIX_SELECTOR_FAULT_ON	dw	1

SELK_DS	equ	2	; GP_FAULT_HANDLER's frame: the faulting task's DS (pushed there)
SELK_ERROR	equ	0Ah	; the fault's error code (the selector)
SELK_IP	equ	0Ch	; the faulting IP
SELK_CS	equ	0Eh	; the faulting CS
SELK_SP	equ	12h	; the task's SP (the interrupt came from ring 3)
SELK_SS	equ	14h	; the task's SS
; FIX_SELECTOR_FAULT: GP_FAULT_HANDLER's repair of a fault on a data/code pair (when
; FIX_SELECTOR_FAULT_ON): if the faulting selector (the error code; for error code 0, a DS, ES or SS
; holding a DPL 3 code selector) is an LDT selector used as the wrong kind (a data selector by a
; far jump, call, return or interrupt, a code selector by any other instruction, found by decoding
; CS:IP past its prefixes), the pair's two descriptors are exchanged (partner from SG_LINK or the
; selector xor 8, SAME_BASE_AND_SIZE), CS, SS, DS and ES corrected, and the faulting instruction
; restarted (the frame popped, iret); a pop ds or pop es of a bad selector is done as a load of 0
; and skipped. Any other fault returns to the handler.
FIX_SELECTOR_FAULT:	push	cx
	push	dx
	push	di
@@1:	mov	ax, word ptr [bp+SELK_ERROR]
	mov	bx, word ptr [bp+SELK_IP]
	mov	cx, word ptr [bp+SELK_CS]
	cmp	ax, 0
	jne	@@2
	jmp	@@24
@@2:	and	ax, 7
	cmp	ax, 4
	je	@@4
@@3:	pop	di
	pop	dx
	pop	cx
	ret
@@4:	mov	ax, word ptr [bp+SELK_ERROR]
	test	al, 2
	jne	@@3
	and	ax, 0FFFCh
	lar	bx, ax
	je	@@5
	jmp	@@26
@@5:	mov	cx, bx
	and	bx, 7000h
	cmp	bx, 7000h
	jne	@@3
	mov	bx, cx
	and	bx, 800h
	mov	cx, word ptr [bp+SELK_CS]
	mov	ds, cx
	mov	si, word ptr [bp+SELK_IP]
@@6:	push	ax
	mov	ax, word ptr [si]
	mov	cx, ax
	pop	ax
	cmp	cl, 0CDh
	je	@@9
	cmp	cl, 9Ah
	je	@@9
	cmp	cl, 0EAh
	je	@@9
	cmp	cl, 0CBh
	je	@@9
	cmp	cl, 0CAh
	je	@@9
	cmp	cl, 0CFh
	je	@@9
	cmp	cl, 0CCh
	je	@@9
	cmp	cl, 0CEh
	je	@@9
	cmp	cl, 67h
	je	@@8
	cmp	cl, 0F0h
	je	@@8
	cmp	cl, 66h
	je	@@8
	cmp	cl, 2Eh
	je	@@8
	cmp	cl, 3Eh
	je	@@8
	cmp	cl, 26h
	je	@@8
; 34h and 35h are not prefixes (xor al/ax with an immediate): the FS and GS prefixes are 64h and 65h
; (inferred slip; IS_INSTRUCTION_PREFIX has the same list)
	cmp	cl, 34h	; (*1)
	je	@@8
	cmp	cl, 35h
	je	@@8
	cmp	cl, 36h
	je	@@8
	cmp	cl, 0FFh
	jne	@@7
	and	ch, 38h
	cmp	ch, 18h
	je	@@9
	cmp	ch, 28h
	je	@@9
@@7:	jmp	@@10
@@8:	inc	si
	jmp	@@6
@@9:	cmp	bx, 0
	jne	@@11
	jmp	@@12
@@10:	cmp	bx, 0
	je	@@11
	jmp	@@12
@@11:	pop	di
	pop	dx
	pop	cx
	ret
@@12:	mov	si, word ptr [bp+SELK_ERROR]
	and	si, -8
	push	es
	call	TASK_GDT_ALIAS
	mov	di, word ptr es:[si+SG_LINK]
	and	di, 1FFFh
	call	TASK_LDT_DATA
	pop	es
	cmp	di, 0
	jne	@@14
	push	bx
	mov	ax, word ptr [bp+SELK_ERROR]
	and	ax, 0FFFCh
	mov	bx, ax
	xor	bx, 8
	call	SAME_BASE_AND_SIZE
	jne	@@13
	mov	di, bx
	shr	di, 3
	pop	bx
	jmp	@@14
@@13:	pop	bx
	jmp	@@11
@@14:	shl	di, 3
	mov	ax, word ptr [si]
	xchg	word ptr [di], ax
	xchg	word ptr [si], ax
	mov	ax, word ptr [si+D_BASE_LO]
	xchg	word ptr [di+D_BASE_LO], ax
	xchg	word ptr [si+D_BASE_LO], ax
	mov	ax, word ptr [si+D_BASE_MID]
	xchg	word ptr [di+D_BASE_MID], ax
	xchg	word ptr [si+D_BASE_MID], ax
	mov	ax, word ptr [si+D_LIMIT_HI]
	xchg	word ptr [di+D_LIMIT_HI], ax
	xchg	word ptr [si+D_LIMIT_HI], ax
	mov	cx, si
	mov	dx, di
	or	cx, 7
	or	dx, 7
	cmp	bx, 0
	je	@@15
	xchg	cx, dx
; only CS on DX and the data registers on CX are changed: both descriptors have the same base and
; size, so a register is moved only where the exchange would leave it on the wrong kind of segment
; (deliberate, not a missed case)
@@15:	mov	ax, word ptr [bp+SELK_CS]	; (*2)
	cmp	ax, dx
	jne	@@16
	mov	word ptr [bp+SELK_CS], cx
@@16:	mov	ax, word ptr [bp+SELK_SS]
	cmp	ax, cx
	jne	@@17
	mov	word ptr [bp+SELK_SS], dx
@@17:	mov	ax, word ptr [bp+SELK_DS]
	cmp	ax, cx
	jne	@@18
	mov	word ptr [bp+SELK_DS], dx
@@18:	mov	ax, es
	cmp	ax, cx
	jne	@@19
	mov	es, dx
@@19:	mov	ax, es
	mov	es, ax
@@20:	pop	di
	pop	dx
	pop	cx
	pop	ax
	pop	bp
	pop	ds
	pop	si
	pop	bx
	pop	ax
	add	sp, 2
	iret
@@21:	xor	ax, ax
	mov	es, ax
	jmp	@@23
@@22:	xor	ax, ax
	mov	word ptr [bp+SELK_DS], ax
@@23:	inc	word ptr [bp+SELK_IP]
	add	word ptr [bp+SELK_SP], 2
	jmp	@@20
@@24:	mov	si, word ptr [bp+SELK_DS]
	call	IS_CODE_SELECTOR
	jb	@@25
	mov	si, es
	call	IS_CODE_SELECTOR
	jb	@@25
	mov	si, word ptr [bp+SELK_SS]
	call	IS_CODE_SELECTOR
	jb	@@25
	jmp	@@26
@@25:	and	si, -4
	mov	word ptr [bp+SELK_ERROR], si
	jmp	@@1
@@26:	mov	cx, word ptr [bp+SELK_CS]
	mov	ds, cx
	mov	si, word ptr [bp+SELK_IP]
	mov	cx, word ptr [si]
	cmp	cl, 1Fh
	jne	@@27
	jmp	@@22
@@27:	cmp	cl, 7
	jne	@@28
	jmp	@@21
@@28:	jmp	@@3

; IS_CODE_SELECTOR: carry when the selector SI (RPL ignored) is a DPL 3 code segment (LAR; the
; descriptor's S, DPL and code bits; presence and readability not tested); AX the access word.
IS_CODE_SELECTOR:	mov	ax, si
	and	al, 0FCh
	lar	bx, ax
	je	@@2
@@1:	clc
	ret
@@2:	mov	ax, bx
	and	bh, 78h
	cmp	bh, 78h
	jne	@@1
	stc
	ret
	db	0Dh dup (0)
; INT21_8E_94_E0: INT 21h functions 8Eh, 94h, E0h (from INT21_TABLE and INT21_EXT_TABLE).
INT21_8E_94_E0	equ	$
	xor	cx, cx
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_LOAD_SLOT
	xor	al, al
	call	COPY_PATH_ARG
	call	SEND_AND_WAIT
	mov	bx, word ptr es:[di+PK_BX]
	cmp	bx, 0
	jne	@@3
	mov	ax, word ptr es:[di+PK_AX]
	mov	word ptr [bp+FR_AX], ax
	and	word ptr [bp+FR_FLAGS], -2
	jmp	@@4
@@3:	mov	word ptr [bp+FR_AX], bx
	or	word ptr [bp+FR_FLAGS], 1
@@4:	call	RELEASE_PACKET
	ret
; INT21_8F_E1: INT 21h functions 8Fh, E1h (from INT21_TABLE and INT21_EXT_TABLE).
INT21_8F_E1	equ	$
	mov	bx, word ptr [bp+FR_BX]
	mov	dx, word ptr [bp+FR_CX]
	cmp	bx, 0
	jne	@@5
	mov	al, 1
	jmp	@@6
@@5:	mov	al, 5
@@6:	xor	cx, cx
	cmp	bx, dx
	jbe	@@7
	mov	cx, bx
	jmp	@@8
@@7:	mov	cx, dx
@@8:	cmp	cx, 1000h
	jbe	@@9
	mov	word ptr [bp+FR_AX], 1Ah
	or	word ptr [bp+FR_FLAGS], 1
	jmp	@@14
@@9:	call	GET_PACKET
	call	ATTACH_BUFFER
	mov	word ptr es:[di+PK_REQUEST], RQ_SLOT
	mov	word ptr es:[di+PK_FUNCTION], 1
	mov	ax, word ptr [bp+FR_AX]
	mov	word ptr es:[di+PK_AX], ax
	mov	ax, word ptr [bp+FR_BX]
	mov	word ptr es:[di+PK_BX], ax
	mov	ax, word ptr [bp+FR_CX]
	mov	word ptr es:[di+PK_CX], ax
	push	si
	push	di
	mov	di, si
	mov	si, word ptr [bp+FR_DX]
	call	COPY_BYTES
	pop	di
	pop	si
	call	SEND_AND_WAIT
	mov	cx, word ptr [bp+FR_BX]
	cmp	cx, 0
	jne	@@10
	and	word ptr [bp+FR_FLAGS], -2
	jmp	@@14
@@10:	mov	ax, word ptr es:[di+PK_AX]
	cmp	ax, 0
	je	@@11
	mov	word ptr [bp+FR_AX], ax
	or	word ptr [bp+FR_FLAGS], 1
	jmp	@@13
@@11:	mov	bx, word ptr es:[di+PK_BX]
	cmp	bx, cx
	jae	@@12
	mov	cx, bx
@@12:	mov	word ptr [bp+FR_BX], cx
	push	di
	mov	di, word ptr [bp+FR_DX]
	push	ds
	push	es
	pop	ds
	pop	es
	call	COPY_BYTES
	push	ds
	push	es
	pop	ds
	pop	es
	pop	di
	and	word ptr [bp+FR_FLAGS], -2
@@13:	call	RELEASE_PACKET
@@14:	ret
; INT21_E3: INT 21h function E3h (from INT21_EXT_TABLE).
INT21_E3	equ	$
	push	ds
	cmp	word ptr [bp+FR_BX], 0
	jne	@@15
	mov	al, 1
	jmp	@@16
@@15:	mov	al, 5
@@16:	call	GET_PACKET
	mov	ax, word ptr [bp+FR_AX]
	mov	word ptr es:[di+PK_AX], ax
	mov	ax, word ptr [bp+FR_BX]
	mov	word ptr es:[di+PK_BX], ax
	mov	cx, word ptr [bp+FR_BX]
	cmp	cx, 12h
	jbe	@@17
	mov	cx, 12h
@@17:	mov	word ptr [bp+FR_BX], cx
	call	ATTACH_BUFFER
	push	di
	mov	di, si
	mov	si, word ptr [bp+FR_DX]
	cld
	mov	cx, 12h
	shr	cx, 1
	cld
@@18:	lodsw
	nop
	stosw
	loop	@@18
	pop	di
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_INTERRUPT_REGS
	call	SEND_AND_WAIT
	mov	bx, word ptr [bp+FR_BX]
	cmp	bx, 0
	jne	@@19
	jmp	@@22
@@19:	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA_AREA
	push	di
	mov	di, word ptr [bp+FR_DX]
	push	ds
	push	es
	pop	ds
	pop	es
	cld
	mov	cx, word ptr [bp+FR_BX]
	cmp	cx, 1
	ja	@@20
	mov	cx, 2
@@20:	shr	cx, 1
@@21:	lodsw
	stosw
	nop
	loop	@@21
	push	ds
	push	es
	pop	ds
	pop	es
	pop	di
	call	RELEASE_PACKET
@@22:	and	word ptr [bp+FR_FLAGS], -2
	pop	ds
	ret
; INT21_91: INT 21h function 91h (from INT21_TABLE).
INT21_91	equ	$
	push	ds
	push	es
	call	ALLOC_SELECTOR_PAIR
	cmp	ax, 0
	je	@@23
	or	word ptr [bp+FR_FLAGS], 1
	jmp	@@27
@@23:	mov	si, bx
	push	bx
	xor	ax, ax
	mov	bx, word ptr [bp+FR_CX]
	cmp	bx, 0
	jne	@@24
	mov	ax, 1
@@24:	mov	cx, word ptr [bp+FR_FLAGS]
	call	ALLOC_DOS_BLOCK
	cmp	ax, 0
	jne	@@25
	mov	word ptr [bp+FR_AX], cx
	mov	word ptr [bp+FR_DX], bx
	and	word ptr [bp+FR_FLAGS], -2
	jmp	@@26
@@25:	pop	bx
	or	word ptr [bp+FR_FLAGS], 1
	jmp	@@27
@@26:	cld
	push	cx
	mov	cx, bx
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	di, si
	add	di, 8
	push	ds
	pop	es
	mov	cx, 8
	rep movsb
	sub	si, 8
	sub	di, 8
	call	TASK_GDT_ALIAS
	push	es
	pop	ds
	mov	cx, 8
	rep movsb
	sub	si, 8
	sub	di, 8
	pop	ax
	mov	bx, ax
	add	bx, 1
	and	bx, 1FFFh
	and	word ptr es:[si+SG_LINK], 0E000h
	or	word ptr es:[si+SG_LINK], bx
	and	ax, 1FFFh
	and	word ptr es:[di+SG_LINK], 0E000h
	or	word ptr es:[di+SG_LINK], ax
	push	cx
	mov	cx, 1
	and	cx, 1
	ror	cx, 2
	and	word ptr es:[di+SG_LINK], 0BFFFh
	or	word ptr es:[di+SG_LINK], cx
	pop	cx
@@27:	pop	es
	pop	ds
	ret
; INT21_92_FREE_SEGMENT_DX: INT 21h function 92h: frees the selector in the caller's DX by
; putting DX in the frame's ES slot for INT21_49_FREE_SEGMENT. The original frame value is put
; back afterward.
INT21_92_FREE_SEGMENT_DX:	push	word ptr [bp+FR_ES]
	mov	ax, word ptr [bp+FR_DX]
	mov	word ptr [bp+FR_ES], ax
	call	INT21_49_FREE_SEGMENT
	pop	word ptr [bp+FR_ES]
	ret
	db	0, 0, 0, 0
BUGP_NUMBER	equ	6	; the message number BUGINF's caller pushed (above two return addresses)
; BUG_PRINT: prints BUG_MESSAGES' message for the number its caller's caller pushed (BP+6: one
; word, then two return addresses), 0 for a number above 3, by DOS function 9. Used only by
; BUGINF, BUGCHECK and BUGHALT, which nothing calls: the kernel's debugging calls, left in.
BUG_PRINT:	push	bp
	mov	bp, sp
	xchg	word ptr [bp+BUGP_NUMBER], bx
	push	ds
	push	dx
	cmp	bx, 3
	jbe	@@1
	xor	bx, bx
@@1:	shl	bx, 1
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	dx, word ptr ds:[bx+BUG_MESSAGES]
	mov	ah, 9
	call	DOS_INT21
	pop	dx
	pop	ds
	xchg	word ptr [bp+BUGP_NUMBER], bx
	pop	bp
	ret
; BUGINF, BUGCHECK, BUGHALT: the message for the pushed number printed (BUG_PRINT), the pushed
; word taken off; BUGCHECK also calls BUG_HOOK, BUGHALT BUG_HOOK and a breakpoint. Not called.
BUGINF:	call	BUG_PRINT
	ret	2
; BUGCHECK: (see BUGINF above).
BUGCHECK:	call	BUG_PRINT
	call	BUG_HOOK
	ret	2
; BUGHALT: (see BUGINF above).
BUGHALT:	call	BUG_PRINT
	call	BUG_HOOK
	int	3
	ret	2
; BUG_HOOK: an empty routine (a place for a debugger's breakpoint, inferred).
BUG_HOOK:	ret
; INT21_00_4C_TERMINATE: INT 21h functions 00h, 4Ch (from INT21_TABLE).
INT21_00_4C_TERMINATE:	mov	word ptr es:[COMM_MAP_LOCK], 0
	call	NOP_ROUTINE
	str	bx
	mov	cx, word ptr [bp+FR_AX]
	xor	ch, ch
	call	TASK_DATA
	mov	dx, word ptr ds:[TASK_PARENT]
	mov	ax, word ptr es:[COMM_KERNEL_TSS]
	call	SELECT_TASK
	call	TASK_STACK
	call	LOAD_TASK_LDT
	mov	ax, bx
	call	DESTROY_TASK
	mov	ax, dx
	cmp	ax, 0
	jne	@@1
	mov	word ptr es:[COMM_LOAD_ERROR], cx
	jmp	near ptr PROGRAM_ENDED
@@1:	call	TASK_DATA_OF
	mov	word ptr ds:[TASK_EXIT_CODE], cx
	jmp	near ptr JUMP_TO_TASK
; INT21_4D_GET_RETURN_CODE: INT 21h function 4Dh (from INT21_TABLE).
INT21_4D_GET_RETURN_CODE:	push	ds
	call	TASK_DATA
	mov	ax, word ptr ds:[TASK_EXIT_CODE]
	pop	ds
	mov	word ptr [bp+FR_AX], ax
	mov	word ptr [bp+FR_AX+2], 0
	ret
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
; INT21_4B_RUN_CHILD: the tail of INT21_4B_EXEC for program types 4, 5 and 6 (jumped to at
; INT21_4B_EXEC (*2), after IDENTIFY_PROGRAM; its pop ds ends that handler): the program file
; closed, the driver's real mode vectors put back while the child runs (UNHOOK_DRIVER_VECTORS, then
; HOOK_DRIVER_VECTORS), the task's failed-child bit cleared, memory compaction held off
; (SET_COMPACT_ALLOWED), the child run, and its result returned (AX, carry from TASK_FLAGS bit 2).
INT21_4B_RUN_CHILD:	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]
	mov	ah, 3Eh
	call	DOS_INT21
	call	UNHOOK_DRIVER_VECTORS
	call	TASK_DATA
	and	word ptr ds:[TASK_FLAGS], -5
	mov	ds, word ptr [bp+FR_ES]
	mov	bx, word ptr [bp+FR_BX]
	xor	al, al
	call	@@12
	push	es
	push	di
	mov	es, word ptr cs:SEL_COMM_AREA
	xor	di, di
	mov	di, COMM_COMMAND_TAIL
	call	@@9
	pop	di
	pop	es
	mov	ax, 0
	call	SET_COMPACT_ALLOWED
	push	ax
	call	@@3
	pop	ax
	call	SET_COMPACT_ALLOWED
	call	TASK_DATA
	test	word ptr ds:[TASK_FLAGS], 4
	je	@@1
	or	word ptr [bp+FR_FLAGS], 1
	jmp	@@2
@@1:	and	word ptr [bp+FR_FLAGS], -2
@@2:	mov	word ptr [bp+FR_AX], ax
	pop	ds
	mov	es, word ptr cs:SEL_COMM_AREA
	ret
@@3:	str	ax
	call	CONTINUE_IN_KERNEL_TASK
	jb	@@4
	jmp	@@8
@@4:	push	cx
	push	ax
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	al, 1
	call	LOAD_PROGRAM
	cmp	al, 0
	je	@@5
	pop	cx
	pop	ax
	call	FREE_SEGMENT_PAGES
	xor	bh, bh
	mov	bl, byte ptr es:[COMM_LOAD_ERROR]
	mov	ax, cx
	call	TASK_DATA_OF
	mov	word ptr ds:[TASK_EXIT_CODE], bx
	or	word ptr ds:[TASK_FLAGS], 4
	jmp	@@7
@@5:	call	TASK_DATA
	pop	ax
	mov	word ptr ds:[TASK_PARENT], ax
	str	bx
	mov	cx, ds
	mov	es, cx
	call	TASK_DATA_OF
	mov	cx, word ptr ds:[TASK_INHERITED_WORD]
	mov	word ptr es:[TASK_INHERITED_WORD], cx
	pop	es
	xor	si, si
	call	COPY_TO_ENVIRONMENT
	push	ax
	push	bx
	mov	ax, es
	mov	es, word ptr cs:SEL_COMM_AREA
	call	FREE_SEGMENT_PAGES
	pop	bx
	pop	ax
	call	TASK_DATA_OF
	mov	cx, word ptr ds:[T_AX]
	cmp	cl, 0FFh
	jne	@@6
	mov	word ptr ds:[T_AX], bx
	jmp	@@7
@@6:	xchg	ax, bx
@@7:	call	HOOK_DRIVER_VECTORS
	push	0
	pop	ds
	mov	cx, ax
	mov	ax, word ptr es:[COMM_KERNEL_TSS]
	call	SELECT_TASK
	call	TASK_STACK
	mov	ax, cx
	jmp	JUMP_TO_TASK
@@8:	call	TASK_DATA
	mov	ax, word ptr ds:[TASK_EXIT_CODE]
	ret
@@9:	push	cx
	push	ax
	push	ds
	push	es
	push	di
	push	si
	mov	ax, word ptr [bp+FR_CS]
	call	SELECTOR_IS_32
	je	@@10
	mov	ax, word ptr [bx]
	mov	si, ax
	inc	bx
	inc	bx
	jmp	@@11
@@10:	xor	si, si
	mov	si, word ptr [bx]
@@11:	inc	bx
	inc	bx
	mov	ax, word ptr [bx]
	mov	ds, ax
	mov	bx, si
	mov	ax, word ptr [bx]
	xor	cx, cx
	mov	cl, al
	mov	word ptr es:[di], cx
	inc	di
	inc	di
	inc	si
	call	COPY_BYTES
	pop	si
	pop	di
	pop	es
	pop	ds
	pop	ax
	pop	cx
	ret
@@12:	push	ax
	push	dx
	push	ds
	push	si
	mov	dl, al
	mov	ax, word ptr [bp+FR_CS]
	call	SELECTOR_IS_32
	jne	@@13
	xor	si, si
	jmp	@@14
@@13:	mov	ax, word ptr [bx]
	mov	si, ax
	inc	bx
	inc	bx
	inc	bx
	inc	bx
@@14:	mov	ax, word ptr [bx]
	inc	bx
	inc	bx
	cmp	ax, 0
	jne	@@15
	call	TASK_ENVIRONMENT
	jmp	@@16
@@15:	cmp	word ptr [bp+FR_KIND], 3
	jne	@@16
	call	ALLOC_TASK_SELECTOR
	mov	ax, cx
@@16:	push	bx
	push	ax
	mov	bx, si
	cmp	dl, 0
	jne	@@17
	call	@@20
	jmp	@@18
@@17:	call	@@25
@@18:	pop	ax
	pop	bx
	cmp	word ptr [bp+FR_KIND], 3
	jne	@@19
	cmp	ax, 97h
	je	@@19
	push	cx
	mov	cx, ax
	call	FREE_TASK_SELECTOR
	pop	cx
@@19:	pop	si
	pop	ds
	pop	dx
	pop	ax
	ret
@@20:	push	ds
	push	es
	push	dx
	push	si
	push	di
	push	bx
	mov	ds, ax
	mov	si, bx
	xor	cx, cx
	cld
@@21:	lodsb
	nop
	inc	cx
	cmp	al, 0
	jne	@@21
	lodsb
	nop
	inc	cx
	cmp	al, 0
	jne	@@21
	mov	si, bx
	xor	ax, ax
	mov	bx, cx
	push	cx
	mov	es, word ptr cs:SEL_COMM_AREA
	push	ax
	push	bx
	call	ALLOC_MAPPED
	cmp	ax, 0
	je	@@23
	pop	bx
	pop	ax
	pop	cx
	TRACE	TM_NO_ENVIRONMENT_MEMORY
	call	TRACE_ENABLED
	jb	@@22
	TRACE	TM_CANNOT_CONTINUE
	jmp	ABORT_TO_KERNEL
@@22:	int	3
	jmp	@@24
@@23:	pop	bx
	pop	ax
	mov	ax, cx
	mov	bx, dx
	pop	cx
	push	cx
	call	@@26
	mov	es, cx
	xor	cx, cx
	pop	cx
	xor	di, di
	call	COPY_BYTES
@@24:	mov	cx, es
	pop	bx
	pop	di
	pop	si
	pop	dx
	pop	es
	pop	ds
	ret
@@25:	push	ds
	push	si
	push	ax
	push	bx
	push	dx
	push	bx
	push	cx
	mov	cx, ax
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	bx, word ptr [si+D_BASE_LO]
	mov	al, byte ptr [si+D_BASE_MID]
	mov	ah, byte ptr [si+D_BASE_HI]
	pop	dx
	pop	cx
	add	bx, dx
	adc	ax, cx
	mov	cx, 0FFFFh
	call	@@26
	pop	dx
	pop	bx
	pop	ax
	pop	si
	pop	ds
	ret
@@26:	push	ds
	push	si
	push	cx
	push	ax
	push	bx
	mov	cx, 1
	call	FIND_FREE_GDT
	jae	@@28
	TRACE	TM_NO_GDT_SELECTOR
	call	TRACE_ENABLED
	jb	@@27
	TRACE	TM_CANNOT_CONTINUE
	jmp	ABORT_TO_KERNEL
@@27:	int	3
@@28:	mov	cx, ax
	push	cx
	mov	cx, cx
	call	DESCRIPTOR_ADDRESS
	pop	cx
	mov	byte ptr [si+D_LIMIT_HI], 0
	mov	byte ptr [si+D_ACCESS], 92h
	pop	bx
	pop	ax
	mov	word ptr [si+D_BASE_LO], bx
	mov	byte ptr [si+D_BASE_MID], al
	mov	byte ptr [si+D_BASE_HI], ah
	xor	ax, ax
	pop	bx
	call	SET_DESCRIPTOR_LIMIT
	pop	si
	pop	ds
	ret
	db	7 dup (0)

; EXCEPTION_TABLE_INIT: the handler table EXCEPTION_HANDLERS (16 entries) cleared, and entry
; 0 set to A3h:EXCEPTION_DEFAULT_IRET (an iret; A3h is a selector for KCODE) owned by the current
; (kernel) task. Called once, by KERNEL_MAIN_LOOP.
EXCEPTION_TABLE_INIT:	push	es
	push	di
	push	cx
	push	ax
	mov	es, word ptr cs:SEL_KERNEL_DATA
	mov	cx, 80h
	xor	ax, ax
	mov	di, offset EXCEPTION_HANDLERS
	cld
	rep stosb
	mov	word ptr es:[EXCEPTION_HANDLERS+4], 0A3h
	mov	word ptr es:[EXCEPTION_HANDLERS], offset EXCEPTION_DEFAULT_IRET
	str	word ptr es:[EXCEPTION_HANDLERS+6]
	pop	ax
	pop	cx
	pop	di
	pop	es
	ret
EXCEPTION_DEFAULT_IRET	equ	$
	iret	; (*1)
; INT21_E2: INT 21h function E2h (from INT21_EXT_TABLE).
INT21_E2	equ	$
	mov	dx, word ptr [bp+FR_DX]
	clc
	jae	@@1
	mov	word ptr [bp+FR_AX], 0Dh
	or	word ptr [bp+FR_FLAGS], 1
	ret
@@1:	mov	cx, ds
	call	@@4
	mov	word ptr [bp+FR_AX], ax
	jae	@@2
	or	word ptr [bp+FR_FLAGS], 1
	jmp	@@3
@@2:	and	word ptr [bp+FR_FLAGS], -2
@@3:	ret
@@4:	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	xor	bx, bx
@@5:	cmp	word ptr ds:[bx+EXCEPTION_HANDLERS+4], 0
	je	@@6
	add	bx, 8
	cmp	bx, 80h
	jl	@@5
	mov	ax, 4
	stc
	jmp	@@7
@@6:	mov	word ptr ds:[bx+EXCEPTION_HANDLERS], dx
	mov	word ptr ds:[bx+EXCEPTION_HANDLERS+4], cx
	str	word ptr ds:[bx+EXCEPTION_HANDLERS+6]
	or	bx, 3
	mov	ax, bx
	clc
@@7:	pop	ds
	ret
; INT21_EE: INT 21h function EEh (from INT21_EXT_TABLE).
INT21_EE	equ	$
	push	ds
	mov	bx, word ptr [bp+FR_AX]
	xor	bh, bh
	cmp	bx, 0
	jne	@@8
	str	ax
	call	CLEAR_EXCEPTION_OWNER
	jmp	@@13
@@8:	test	bx, 3
	jne	@@9
	jmp	@@12
@@9:	xor	bx, 3
	cmp	bx, 80h
	jle	@@10
	jmp	@@12
@@10:	mov	ds, word ptr cs:SEL_KERNEL_DATA
	str	ax
	cmp	word ptr ds:[bx+EXCEPTION_HANDLERS+6], ax
	je	@@11
	jmp	@@12
@@11:	xor	ax, ax
	mov	word ptr ds:[bx+EXCEPTION_HANDLERS+4], ax
	jmp	@@13
@@12:	or	word ptr [bp+FR_FLAGS], 1
	jmp	@@14
@@13:	and	word ptr [bp+FR_FLAGS], -2
@@14:	pop	ds
	ret

; CLEAR_EXCEPTION_OWNER: the handlers of entries 1 to 15 owned by the task AX removed (selector word
; 0); entry 0 is kept. A bug: the owner is compared in ES (the communication area), not in the
; table's DS (*1), and DESTROY_TASK calls it with AX 0, not the dying task.
CLEAR_EXCEPTION_OWNER:	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	bx, 8
	xor	cx, cx
@@1:	cmp	ax, word ptr es:[bx+EXCEPTION_HANDLERS+6]	; (*1)
	jne	@@2
	mov	word ptr ds:[bx+EXCEPTION_HANDLERS+4], cx
@@2:	add	bx, 8
	cmp	bx, 80h
	jl	@@1
	pop	ds
	ret
; INT21_E6: INT 21h function E6h (from INT21_EXT_TABLE).
INT21_E6	equ	$
	push	ds
	mov	bx, word ptr [bp+FR_AX]
	xor	bh, bh
	test	bx, 3
	jne	@@4
@@3:	mov	word ptr [bp+FR_AX], 0Dh
	or	word ptr [bp+FR_FLAGS], 1
	jmp	@@5
@@4:	mov	ds, word ptr cs:SEL_KERNEL_DATA
	cmp	word ptr ds:[bx+EXCEPTION_HANDLERS+4], 0
	je	@@3
	xor	bx, 3
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	call	FRAME_TO_PACKET
	mov	ax, word ptr [bp+FR_SI]
	mov	word ptr es:[di+PK_SI], ax
	mov	ax, word ptr [bp+FR_DI]
	mov	word ptr es:[di+PK_DI], ax
	mov	ax, word ptr ds:[bx+EXCEPTION_HANDLERS+6]
	mov	dx, word ptr ds:[bx+EXCEPTION_HANDLERS]
	mov	bx, word ptr ds:[bx+EXCEPTION_HANDLERS+4]
	mov	cx, 0FFh
	call	CALL_TASK_HANDLER
	call	PACKET_TO_FRAME
	mov	ax, word ptr es:[di+PK_SI]
	mov	word ptr [bp+FR_SI], ax
	mov	ax, word ptr es:[di+PK_DI]
	mov	word ptr [bp+FR_DI], ax
	call	RELEASE_PACKET
	and	word ptr [bp+FR_FLAGS], -2
@@5:	pop	ds
	ret
; KSERVE_CALL_HANDLER: base request KRQ_CALL_HANDLER (from the driver's MOUSE_EVENT_HANDLER and
; CALL_PM_CALLBACK): the handler whose handle (index*8 or 3, from INT21_E2 or MOUSE_SET_EVENT_HANDLER)
; is in PK_FUNCTION called in its owner task (CALL_TASK_HANDLER, CX FFh, registers from the packet);
; nothing for a handle with RPL 0, for a free entry (selector 0), or for entry 0 still at its
; default A3h selector.
KSERVE_CALL_HANDLER	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	bx, word ptr es:[di+PK_FUNCTION]
	test	bx, 3
	jne	@@6
	ret
@@6:	xor	bx, 3
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	ax, word ptr ds:[bx+EXCEPTION_HANDLERS+6]
	mov	dx, word ptr ds:[bx+EXCEPTION_HANDLERS]
	mov	cx, 0FFh
	cmp	bx, 0
	jne	@@7
	cmp	word ptr ds:[bx+EXCEPTION_HANDLERS+4], 0A3h
	jne	@@7
	ret
@@7:	mov	bx, word ptr ds:[bx+EXCEPTION_HANDLERS+4]
	cmp	bx, 0
	je	@@8
	call	CALL_TASK_HANDLER
@@8:	ret

; SWITCH_STATE: CALL_TASK_HANDLER's saved state.
SWITCH_STATE	dw	0	; +0: CX, the interrupt number (23h, 24h are tested)
SWITCH_FROM_TASK	dw	0	; +2: the task switching (str)
SWITCH_TARGET_TASK	dw	0	; +4: AX, the TSS selector of the task switched to
SWITCH_HANDLER_SEL	dw	0	; +6: BX, the selector of the handler to run there
	dw	0
SWITCH_HANDLER_OFS	dw	0	; +0Ah: DX, its offset
	dw	5 dup (0)
SWITCH_SAVED_DI	dw	0	; +16h: DI

; CALL_TASK_HANDLER's return path (BP = SP at CALLBACK_RETURN (*1)): SWITCH_STATE as pushed at
; CALL_TASK_HANDLER (*2), above SWITCH_SAVED_DI
STT_STATE	equ	2
; at CALLBACK_RETURN (*2), below the pusha frame, ES and DS: the routine's near return address,
; replaced by CALLBACK_EXIT
STT_RETURN_OFS	equ	14h
; the word above it, replaced by A3h (inferred: so that a far return goes to A3h:CALLBACK_EXIT; the
; routine itself returns near)
STT_RETURN_SEG	equ	16h

; CALL_TASK_HANDLER: the handler BX:DX called in the task AX (switched to through TASK_ENTRY_SAVE
; and back, if it is not the current task), CX the interrupt number or kind: 23h (INT 23h:
; registers from and back to the task's REG_FRAME; a handler returning far with carry set ends the
; task through A3h:CALLBACK_EXIT, a mov ax,4C00h/int 21h), 24h (the REG_FRAME also given as a
; TASK_FRAME), FFh or another number (registers from and back to the packet DI, PK_FUNCTION then 0;
; KSERVE_INTERRUPT passes the interrupt number). The handler is entered by an iret with an IRET
; frame to A3h:TASK_HANDLER_RETURN (A3h is a selector for KCODE) below it.
CALL_TASK_HANDLER:	str	si
	cmp	si, ax
	jne	@@1
	jmp	@@2
@@1:	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	word ptr ds:[SWITCH_TARGET_TASK], ax
	call	TASK_ENTRY_SAVE
	call	SELECT_TASK
	call	TASK_STACK
	call	LOAD_TASK_LDT
	push	si
	mov	ax, word ptr cs:SWITCH_TARGET_TASK
	call	CALL_TASK_HANDLER
	pop	ax
	call	SELECT_TASK
	call	TASK_STACK
	call	LOAD_TASK_LDT
	call	TASK_ENTRY_RETURN
	ret
@@2:	cmp	cx, 23h
	je	@@3
	and	word ptr es:[di+PK_REG_FLAGS], 200h
@@3:	pusha
	push	ds
	push	es
	mov	es, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	word ptr es:[SWITCH_TARGET_TASK], ax
	mov	word ptr es:[SWITCH_HANDLER_SEL], bx
	mov	word ptr es:[SWITCH_STATE], cx
	mov	word ptr es:[SWITCH_HANDLER_OFS], dx
	str	word ptr es:[SWITCH_FROM_TASK]
	mov	word ptr es:[SWITCH_SAVED_DI], di
	mov	ax, word ptr cs:SWITCH_TARGET_TASK
	call	TASK_DATA
	call	TASK_OUTER_STACK
	push	bx
	and	dx, 0FDFFh
	cmp	word ptr cs:SWITCH_STATE, 24h
	je	@@4
	jmp	@@5
@@4:	push	ds
	call	TASK_DATA
	mov	si, word ptr ds:[TASK_CALL_FRAME]
	pop	ds
	mov	ax, word ptr ss:[si+FR_IFLAGS]
	mov	word ptr [bx+TF_FLAGS-size TASK_FRAME], ax
	mov	ax, word ptr ss:[si+FR_CS]
	mov	word ptr [bx+TF_CS-size TASK_FRAME], ax
	mov	ax, word ptr ss:[si+FR_IP]
	mov	word ptr [bx+TF_IP-size TASK_FRAME], ax
	mov	ax, word ptr ss:[si+FR_ES]
	mov	word ptr [bx+TF_ES-size TASK_FRAME], ax
	mov	word ptr [bx+TF_ZERO-size TASK_FRAME], 0
	mov	ax, word ptr ss:[si+FR_BP]
	mov	word ptr [bx+TF_BP-size TASK_FRAME], ax
	mov	ax, word ptr ss:[si+FR_DI]
	mov	word ptr [bx+TF_DI-size TASK_FRAME], ax
	mov	ax, word ptr ss:[si+FR_SI]
	mov	word ptr [bx+TF_SI-size TASK_FRAME], ax
	mov	ax, word ptr ss:[si+FR_DX]
	mov	word ptr [bx+TF_DX-size TASK_FRAME], ax
	mov	ax, word ptr ss:[si+FR_CX]
	mov	word ptr [bx+TF_CX-size TASK_FRAME], ax
	mov	ax, word ptr ss:[si+FR_BX]
	mov	word ptr [bx+TF_BX-size TASK_FRAME], ax
	mov	ax, word ptr ss:[si+FR_AX]
	mov	word ptr [bx+TF_AX-size TASK_FRAME], ax
	sub	bx, size TASK_FRAME
	push	si
	push	bx
	push	ds
; an IRET frame below the TASK_FRAME (or at the outer SP): the flags, CS A3h, IP TASK_HANDLER_RETURN
@@5:	mov	word ptr [bx-2], dx
	mov	word ptr [bx-4], 0A3h
	mov	word ptr [bx-6], offset TASK_HANDLER_RETURN
	sub	bx, 6
	mov	ax, ds
	push	word ptr cs:SWITCH_STATE	; (*2)
	push	word ptr cs:SWITCH_SAVED_DI
	call	TASK_ENTRY_SAVE
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	di, word ptr cs:SWITCH_SAVED_DI
	push	ax
	push	bx
	cmp	word ptr cs:SWITCH_STATE, 23h
	je	@@6
	or	dx, word ptr es:[di+PK_REG_FLAGS]
@@6:	push	dx
	push	word ptr cs:SWITCH_HANDLER_SEL
	push	word ptr cs:SWITCH_HANDLER_OFS
	cmp	word ptr cs:SWITCH_STATE, 23h
	jne	@@7
	jmp	@@9
@@7:	mov	ax, es
	mov	ds, ax
	mov	ax, word ptr [di+PK_AX]
	mov	bx, word ptr [di+PK_BX]
	mov	cx, word ptr [di+PK_CX]
	mov	dx, word ptr [di+PK_DX]
	mov	si, word ptr [di+PK_SI]
; PK_BP: the BP the driver stored for its request KRQ_INTERRUPT (REFLECTORS)
	mov	bp, word ptr [di+PK_BP]	; (*1)
	mov	di, word ptr [di+PK_DI]
@@8:	iret
@@9:	call	TASK_DATA
	mov	bp, word ptr ds:[TASK_CALL_FRAME]
	mov	ax, word ptr [bp+FR_AX]
	mov	bx, word ptr [bp+FR_BX]
	mov	cx, word ptr [bp+FR_CX]
	mov	dx, word ptr [bp+FR_DX]
	mov	si, word ptr [bp+FR_SI]
	mov	di, word ptr [bp+FR_DI]
	mov	es, word ptr [bp+FR_ES]
	mov	ds, word ptr [bp+FR_DS]
	jmp	@@8
TASK_HANDLER_RETURN	equ	$	; a handler called by CALL_TASK_HANDLER returns here (its IRET frame)
	pushf	; (*1)
	call	far ptr CALLBACK_GATE
CALLBACK_EXIT	equ	$	; ends the task (the far return frame STT_RETURN_SEG:STT_RETURN_OFS)
	mov	ax, DOS_EXIT*256	; (*2)
	int	21h	; (*1)
CALLBACK_RETURN	equ	$	; the call gate CALLBACK_GATE's target
	push	ds
	push	ax
	push	bx
	call	TASK_DATA
	mov	bx, word ptr ds:[T_SP0]
	cmp	byte ptr ds:[TASK_SPECIAL], 0
	je	@@10
	mov	ax, word ptr ss:[bx+R0_SP-8]	; with TASK_SPECIAL the frame is 8 bytes lower (meaning not known)
	mov	word ptr ds:[TASK_SAVED_SP], ax
	mov	ax, word ptr ss:[bx+R0_FLAGS-8]
	mov	word ptr ds:[TASK_SAVED_FLAGS], ax
	jmp	@@11
@@10:	mov	ax, word ptr ss:[bx+R0_SP]
	mov	word ptr ds:[TASK_SAVED_SP], ax
	mov	ax, word ptr ss:[bx+R0_FLAGS]
	mov	word ptr ds:[TASK_SAVED_FLAGS], ax
@@11:	pop	bx
	pop	ax
	pop	ds
	mov	bp, ds
	call	TASK_ENTRY_RETURN
	mov	ds, bp
	mov	bp, sp	; (*1)
	cmp	word ptr [bp+STT_STATE], 23h
	jne	@@12
	push	ds
	call	TASK_DATA
	mov	bp, word ptr ds:[TASK_CALL_FRAME]
	pop	ds
	mov	word ptr [bp+FR_AX], ax
	mov	word ptr [bp+FR_BX], bx
	mov	word ptr [bp+FR_CX], cx
	mov	word ptr [bp+FR_DX], dx
	mov	word ptr [bp+FR_SI], si
	mov	word ptr [bp+FR_DI], di
	mov	word ptr [bp+FR_ES], es
	mov	word ptr [bp+FR_DS], ds
	mov	es, word ptr cs:SEL_COMM_AREA
	pop	bp
	jmp	@@13
@@12:	mov	es, word ptr cs:SEL_COMM_AREA
	pop	bp	; SWITCH_SAVED_DI: the packet
	mov	word ptr es:[bp+PK_AX], ax
	mov	word ptr es:[bp+PK_BX], bx
	mov	word ptr es:[bp+PK_CX], cx
	mov	word ptr es:[bp+PK_DX], dx
	mov	word ptr es:[bp+PK_SI], si
	mov	word ptr es:[bp+PK_DI], di
	mov	di, bp
	mov	word ptr es:[di+PK_FUNCTION], 0
@@13:	pop	cx
	cmp	cx, 24h
	je	@@14
	jmp	@@15
@@14:	pop	ds
	pop	bx
	pop	si
	mov	ax, word ptr [bx+TF_AX]
	mov	word ptr ss:[si+FR_AX], ax
	mov	ax, word ptr [bx+TF_BX]
	mov	word ptr ss:[si+FR_BX], ax
	mov	ax, word ptr [bx+TF_CX]
	mov	word ptr ss:[si+FR_CX], ax
	mov	ax, word ptr [bx+TF_DX]
	mov	word ptr ss:[si+FR_DX], ax
	mov	ax, word ptr [bx+TF_SI]
	mov	word ptr ss:[si+FR_SI], ax
	mov	ax, word ptr [bx+TF_DI]
	mov	word ptr ss:[si+FR_DI], ax
	mov	ax, word ptr [bx+TF_BP]
	mov	word ptr ss:[si+FR_BP], ax
	mov	ax, word ptr [bx+TF_ES]
	mov	word ptr ss:[si+FR_ES], ax
	mov	ax, word ptr [bx+TF_IP]
	mov	word ptr ss:[si+FR_IP], ax
	mov	ax, word ptr [bx+TF_CS]
	mov	word ptr ss:[si+FR_CS], ax
	mov	ax, word ptr [bx+TF_FLAGS]
	mov	word ptr ss:[si+FR_IFLAGS], ax
	pop	dx
	jmp	@@18
@@15:	pop	dx
	sub	dx, 2
	cmp	cx, 23h
	je	@@16
	jmp	@@18
@@16:	call	TASK_DATA
	cmp	dx, word ptr ds:[TASK_SAVED_SP]
	jne	@@17
	jmp	@@18
@@17:	test	word ptr ds:[TASK_SAVED_FLAGS], 1
	je	@@18
	mov	ax, 0A3h
	xor	bx, bx
	mov	bx, offset CALLBACK_EXIT
	mov	bp, sp	; (*2)
	mov	word ptr [bp+STT_RETURN_OFS], bx
	mov	word ptr [bp+STT_RETURN_SEG], ax
@@18:	pop	es
	pop	ds
	popa
	ret
	db	0, 0, 0, 0, 0, 0, 0, 0
; IOCTL_FUNCTION_TABLE: INT 21h function 44h's handler for each subfunction (AL), jumped to
; from INT21_FUNC_44_IOCTL.
IOCTL_FUNCTION_TABLE	dw	offset IOCTL_SIMPLE_SUBFUNC
	dw	offset IOCTL_SIMPLE_SUBFUNC
	dw	offset IOCTL_READ_CONTROL_DATA
	dw	offset IOCTL_WRITE_CONTROL_DATA
	dw	offset IOCTL_READ_CONTROL_DATA
	dw	offset IOCTL_WRITE_CONTROL_DATA
	dw	offset IOCTL_SIMPLE_SUBFUNC
	dw	offset IOCTL_SIMPLE_SUBFUNC
	dw	offset IOCTL_SIMPLE_SUBFUNC
	dw	offset IOCTL_SIMPLE_SUBFUNC
	dw	offset IOCTL_SIMPLE_SUBFUNC
	dw	offset IOCTL_SIMPLE_SUBFUNC
; INT21_FUNC_44_IOCTL: INT 21h function 44h (IOCTL) dispatcher. Jumps through a table by the
; subfunction in AL for subfunctions 00h to 0Bh. Larger subfunctions return AX = 1 with carry
; set.
INT21_FUNC_44_IOCTL:	mov	bx, word ptr [bp+FR_AX]
	xor	bh, bh
	shl	bx, 1
	cmp	bx, 18h
	jge	@@1
	jmp	word ptr cs:[bx+IOCTL_FUNCTION_TABLE]
@@1:	mov	ax, 1
	mov	word ptr [bp+FR_AX], ax
	mov	ax, word ptr [bp+FR_FLAGS]
	or	ax, 1
	mov	word ptr [bp+FR_FLAGS], ax
	ret
; IOCTL_SIMPLE_SUBFUNC: INT 21h AH=44h handler for the IOCTL subfunctions that need no buffer
; translation. For AX=4407h with BX=4000h it returns AL=0FFh (ready) with CF clear. Every other
; call is passed straight to DOS.
IOCTL_SIMPLE_SUBFUNC:	mov	ax, word ptr [bp+FR_AX]
	cmp	word ptr [bp+FR_AX], 4407h
	jne	@@1
	cmp	word ptr [bp+FR_BX], 4000h
	jne	@@1
	and	word ptr [bp+FR_FLAGS], -2
	mov	word ptr [bp+FR_AX], 44FFh
	ret
@@1:	call	PASS_TO_DOS
	ret
; IOCTL_READ_CONTROL_DATA: INT 21h AH 44h, AL 2 and 4: reads CX control bytes from a device. For CX
; up to 1000h it passes the call to the base (request RQ_DOS_CALL, DF_BUFFER) and copies the
; returned data to the caller's DS:DX; larger counts go to IOCTL_DATA_TOO_LONG.
IOCTL_READ_CONTROL_DATA:	mov	cx, word ptr [bp+FR_CX]
	cmp	cx, 1000h
	jbe	@@1
	jmp	near ptr IOCTL_DATA_TOO_LONG
@@1:	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	call	ATTACH_BUFFER
	call	FRAME_TO_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_BUFFER
	call	SEND_AND_WAIT
	call	PACKET_TO_FRAME
	test	word ptr [bp+FR_FLAGS], 1
	jne	@@2
	push	ds
	push	es
	push	di
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA_AREA
	xor	cx, cx
	mov	cx, word ptr [bp+FR_CX]
	mov	di, word ptr [bp+FR_DX]
	push	ds
	push	es
	pop	ds
	pop	es
	call	COPY_BYTES
	pop	di
	pop	es
	pop	ds
@@2:	call	RELEASE_PACKET
	ret
; IOCTL_WRITE_CONTROL_DATA: INT 21h AH=44h subfunctions 3 and 5: copies CX bytes from DS:DX into a
; packet and passes the call to DOS (request RQ_DOS_CALL, DF_BUFFER), then copies the registers
; back. More than 1000h bytes is traced as an error.
IOCTL_WRITE_CONTROL_DATA:	mov	cx, word ptr [bp+FR_CX]
	cmp	cx, 1000h
	jbe	@@1
	jmp	IOCTL_DATA_TOO_LONG
@@1:	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	call	ATTACH_BUFFER
	call	FRAME_TO_PACKET
	push	es
	push	di
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA_AREA
	mov	di, si
	mov	si, word ptr [bp+FR_DX]
	call	COPY_BYTES
	pop	di
	pop	es
	mov	word ptr es:[di+PK_REQUEST], RQ_DOS_CALL
	mov	word ptr es:[di+PK_FUNCTION], DF_BUFFER
	call	SEND_AND_WAIT
	call	PACKET_TO_FRAME
	call	RELEASE_PACKET
	ret
; IOCTL_DATA_TOO_LONG: the tail IOCTL_READ_CONTROL_DATA and IOCTL_WRITE_CONTROL_DATA jump to for
; more than 1000h bytes: trace TM_IOCTL_TOO_LARGE, then INT 3 if tracing is on (TRACE_ENABLED), else
; trace TM_CANNOT_CONTINUE and ABORT_TO_KERNEL.
IOCTL_DATA_TOO_LONG:	TRACE	TM_IOCTL_TOO_LARGE
	call	TRACE_ENABLED
	jb	@@1
	TRACE	TM_CANNOT_CONTINUE
	jmp	near ptr ABORT_TO_KERNEL
@@1:	int	3
	ret
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0
; INT12_MEMORY_SIZE: Handles INT 12h. Returns in AX the task's memory size in kilobytes, taken
; from the byte count TASK_MEMORY_TOP (a dword).
INT12_MEMORY_SIZE:	push	bx
	push	cx
	push	ds
	call	TASK_DATA
	mov	bx, word ptr ds:[TASK_MEMORY_TOP]
	mov	ax, word ptr ds:[TASK_MEMORY_TOP+2]
	push	cx
	mov	cl, 0Ah
	call	SHR_32_B
	pop	cx
	mov	ax, bx
	pop	ds
	pop	cx
	pop	bx
	iret
; INT16_KEYBOARD_HANDLER: INT 16h: the caller's AX, BX, CX, DX and flags sent to the base as request
; RQ_KEYBOARD (the driver's SERVE_KEYBOARD issues INT 16h), the answer's registers and low flags
; byte returned. Then the common return check: when the returned flags' IOPL is not 3 and the
; caller's CS is not ring 0, 'S' with the CS and 'O' with the IP are traced and INT 3 breaks.
INT16_KEYBOARD_HANDLER:	push	di
	push	bx
	push	es
	push	bp
	mov	bp, sp
	mov	es, word ptr cs:SEL_COMM_AREA
	push	ax
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_KEYBOARD
	xor	bh, bh
	mov	word ptr es:[di+PK_FUNCTION], bx
	pop	word ptr es:[di+PK_AX]
	mov	word ptr es:[di+PK_CX], cx
	mov	word ptr es:[di+PK_DX], dx
	mov	bx, word ptr [bp+BF_BX]
	mov	word ptr es:[di+PK_BX], bx
	mov	bx, word ptr [bp+BF_FLAGS]
	mov	word ptr es:[di+PK_REG_FLAGS], bx
	call	SEND_AND_WAIT
	mov	bl, byte ptr es:[di+PK_REG_FLAGS]
	mov	byte ptr [bp+BF_FLAGS], bl
	mov	bx, word ptr es:[di+PK_BX]
	mov	word ptr [bp+BF_BX], bx
	mov	ax, word ptr es:[di+PK_AX]
	mov	cx, word ptr es:[di+PK_CX]
	mov	dx, word ptr es:[di+PK_DX]
	call	RELEASE_PACKET
	pop	bp
	pop	es
	pop	bx
	pop	di
	push	bp
	mov	bp, sp
	push	ax
	mov	ax, word ptr [bp+IRET_FLAGS]
	and	ax, 7000h
	cmp	ax, 3000h
	je	@@1
	mov	ax, word ptr [bp+IRET_CS]
	test	ax, 3
	je	@@1
	push	cx
	mov	cx, ax
	push	ax
	mov	al, 53h
	mov	ah, 1
	call	TRACE_CHAR
	pop	ax
	mov	cx, word ptr [bp+IRET_IP]
	push	ax
	mov	al, 4Fh
	mov	ah, 1
	call	TRACE_CHAR
	pop	ax
	pop	cx
	pop	ax
	pop	bp
	int	3
@@1:	pop	ax
	pop	bp
	iret
; INT17_PRINTER_HANDLER: Interrupt 17h (BIOS printer) handler. Passes the call to the real mode
; interrupt through REFLECT_INTERRUPT with BL set to 17h, so the results come back in the registers.
INT17_PRINTER_HANDLER:	push	di
	push	bx
	push	es
	push	bp
	mov	bp, sp
	mov	bl, 17h
	call	REFLECT_INTERRUPT
	pop	bp
	pop	es
	pop	bx
	pop	di
	iret
; INT11_EQUIPMENT_HANDLER: INT 11h, the BIOS equipment list: reflected to real mode
; (REFLECT_INTERRUPT, BL 11h), the result in AX; then the return check of INT16_KEYBOARD_HANDLER
; (IOPL not 3 and a caller below ring 0: 'S', 'O' traced, INT 3).
INT11_EQUIPMENT_HANDLER:	push	di
	push	bx
	push	es
	push	bp
	mov	bp, sp
	mov	bl, 11h
	call	REFLECT_INTERRUPT
	pop	bp
	pop	es
	pop	bx
	pop	di
	push	bp
	mov	bp, sp
	push	ax
	mov	ax, word ptr [bp+IRET_FLAGS]
	and	ax, 7000h
	cmp	ax, 3000h
	je	@@1
	mov	ax, word ptr [bp+IRET_CS]
	test	ax, 3
	je	@@1
	push	cx
	mov	cx, ax
	push	ax
	mov	al, 53h
	mov	ah, 1
	call	TRACE_CHAR
	pop	ax
	mov	cx, word ptr [bp+IRET_IP]
	push	ax
	mov	al, 4Fh
	mov	ah, 1
	call	TRACE_CHAR
	pop	ax
	pop	cx
	pop	ax
	pop	bp
	int	3
@@1:	pop	ax
	pop	bp
	iret
; INT14_SERIAL_HANDLER: IDT handler for interrupt 14h, the serial port BIOS. Reflects the call
; to real mode through a register packet and returns the results in the registers.
INT14_SERIAL_HANDLER:	push	di
	push	bx
	push	es
	push	bp
	mov	bp, sp
	mov	bl, 14h
	call	REFLECT_INTERRUPT
	pop	bp
	pop	es
	pop	bx
	pop	di
	iret
; INT2A_REFLECT_HANDLER: Protected mode handler for INT 2Ah. It passes the interrupt to the base
; with BL=2Ah through REFLECT_INTERRUPT (request 0Dh), copies the returned registers back, and
; returns with iret.
INT2A_REFLECT_HANDLER:	push	di
	push	bx
	push	es
	push	bp
	mov	bp, sp
	mov	bl, 2Ah
	call	REFLECT_INTERRUPT
	pop	bp
	pop	es
	pop	bx
	pop	di
	iret
; INT1A_HANDLER: Protected mode INT 1Ah handler. Reflects the call to the real mode BIOS time
; services through REFLECT_INTERRUPT (request 0Dh) with the caller's registers and returns their
; results.
INT1A_HANDLER:	push	di
	push	bx
	push	es
	push	bp
	mov	bp, sp
	mov	bl, 1Ah
	call	REFLECT_INTERRUPT
	pop	bp
	pop	es
	pop	bx
	pop	di
	iret
; PORT_IO_INT_HANDLER: an interrupt handler whose gate is in KD_SPARE_GATES, not in the IDT: port
; and interrupt flag access through the base (request RQ_PORT_IO, the driver's SERVE_PORT_IO)
; with AX, DX and the caller's BX. AH 0 reads port DX into the caller's BX, AH 1 writes BX to port
; DX (AL 0 a byte, else a word), AH 2 disables interrupts and AH 3 enables them. It waits for the
; answer in every case. Only AH 0 gives a result back (BX); the IF value the base returns for AH 2
; is not read. For AH not 0 the packet is taken with flags 1, so WAIT_ANSWER frees it.
PORT_IO_INT_HANDLER:	push	di
	push	bx
	push	es
	push	bp
	mov	bp, sp
	push	di
	mov	es, word ptr cs:SEL_COMM_AREA
	push	ax
	cmp	ah, 0
	jne	@@1
	mov	al, 5
	jmp	@@2
@@1:	mov	al, 1
@@2:	call	GET_PACKET
	pop	ax
	mov	word ptr es:[di+PK_REQUEST], RQ_PORT_IO
	mov	word ptr es:[di+PK_AX], ax
	mov	word ptr es:[di+PK_DX], dx
	mov	bx, word ptr [bp+BF_BX]
	mov	word ptr es:[di+PK_BX], bx
	call	SEND_AND_WAIT
	cmp	ah, 0
	jne	@@3
	mov	bx, word ptr es:[di+PK_BX]
	mov	word ptr [bp+BF_BX], bx
	call	RELEASE_PACKET
@@3:	pop	di
	pop	bp
	pop	es
	pop	bx
	pop	di
	iret
; MOUSE_FUNCTION_TABLE: INT33_MOUSE_HANDLER's handler for each mouse function below 18h.
MOUSE_FUNCTION_TABLE	dw	offset REFLECT_INTERRUPT
	dw	offset REFLECT_INT_NO_RESULT
	dw	offset REFLECT_INT_NO_RESULT
	dw	offset REFLECT_INTERRUPT
	dw	offset REFLECT_INT_NO_RESULT
	dw	offset REFLECT_INTERRUPT
	dw	offset REFLECT_INTERRUPT
	dw	offset REFLECT_INT_NO_RESULT
	dw	offset REFLECT_INT_NO_RESULT
	dw	offset MOUSE_SET_GRAPHICS_CURSOR
	dw	offset REFLECT_INT_NO_RESULT
	dw	offset REFLECT_INTERRUPT
	dw	offset MOUSE_SET_EVENT_HANDLER
	dw	offset REFLECT_INT_NO_RESULT
	dw	offset REFLECT_INT_NO_RESULT
	dw	offset REFLECT_INT_NO_RESULT
	dw	offset MOUSE_FN10_COND_OFF
	dw	offset MOUSE_FUNC_11_IGNORED
	dw	offset INT33_SET_LARGE_CURSOR
	dw	offset REFLECT_INT_NO_RESULT
	dw	offset MOUSE_SET_EVENT_HANDLER
	dw	offset REFLECT_INTERRUPT
	dw	offset MOUSE_SAVE_RESTORE_STATE
	dw	offset MOUSE_SAVE_RESTORE_STATE
; INT33_MOUSE_HANDLER: Handles INT 33h, the mouse calls (BX = 33h, the interrupt number for
; REFLECT_INTERRUPT). Function 42h is reflected as it is, and 50h and 52h go to
; MOUSE_SAVE_RESTORE_STATE. Functions below 18h are dispatched through MOUSE_FUNCTION_TABLE, and
; higher ones are ignored.
INT33_MOUSE_HANDLER:	push	di
	push	bx
	push	es
	push	bp
	mov	bp, sp
	mov	bx, 33h
	cmp	ax, 42h
	jne	@@1
	call	REFLECT_INTERRUPT
	jmp	@@4
@@1:	cmp	ax, 50h
	jne	@@2
	call	MOUSE_SAVE_RESTORE_STATE
	jmp	@@4
@@2:	cmp	ax, 52h
	jne	@@3
	call	MOUSE_SAVE_RESTORE_STATE
	jmp	@@4
@@3:	mov	di, ax
	shl	di, 1
	cmp	di, 30h
	jae	@@4
	call	word ptr cs:[di+MOUSE_FUNCTION_TABLE]
@@4:	pop	bp
	pop	es
	pop	bx
	pop	di
	iret
; MOUSE_SET_GRAPHICS_CURSOR: INT 33h function 9: sends the 40h-byte cursor masks at the caller's
; ES:DX to the base (request RQ_MOUSE, MF_CALL_BUFFER) with AX, BX and DX. The packet is taken with
; flags 1, so WAIT_ANSWER frees it. The vertical hot spot in CX does not get through:
; MOUSE_CALL_WITH_BUFFER puts the byte count, 40h, in its place (a bug).
MOUSE_SET_GRAPHICS_CURSOR:	mov	es, word ptr cs:SEL_COMM_AREA
	push	ds
	push	di
	push	ax
	mov	al, PF_REQUEST
	call	GET_PACKET
	pop	ax
	mov	bx, 40h
	call	MOUSE_CALL_WITH_BUFFER
	pop	di
	pop	ds
	ret
; INT33_SET_LARGE_CURSOR: Mouse INT 33h function 12h (set large graphics cursor). Takes the bitmap
; size as the caller's BH times CH times 2, sends the call with that buffer through
; MOUSE_CALL_WITH_BUFFER, and returns the answer's AX. CL and CH do not get through: the byte count
; replaces CX (see MOUSE_CALL_WITH_BUFFER).
INT33_SET_LARGE_CURSOR:	mov	es, word ptr cs:SEL_COMM_AREA
	push	ds
	push	di
	push	ax
	mov	ax, word ptr [bp+BF_BX]
	shr	ax, 8
	mul	ch
	mov	bx, ax
	shl	bx, 1
	pop	ax
	push	ax
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	pop	ax
	call	MOUSE_CALL_WITH_BUFFER
	mov	ax, word ptr es:[di+PK_AX]
	call	RELEASE_PACKET
	pop	di
	pop	ds
	ret
; MOUSE_CALL_WITH_BUFFER: Sends mouse request RQ_MOUSE, MF_CALL_BUFFER (the driver's
; MOUSE_CALL_BUFFER_IN) using the packet at ES:DI, with AX, DX and the caller's BX and flags. It
; copies BX bytes from the caller's ES:DX into an attached buffer and waits for the answer. PK_CX is
; the byte count, which the driver also loads as CX for the INT 33h, so the caller's CX is lost (a
; bug, at (*1)). BX comes back as the caller's ES. It is used for the cursor shape functions, and it
; ends on MOUSE_FUNC_11_IGNORED's ret.
MOUSE_CALL_WITH_BUFFER:	push	cx
	mov	word ptr es:[di+PK_REQUEST], RQ_MOUSE
	mov	word ptr es:[di+PK_FUNCTION], MF_CALL_BUFFER
	call	FILL_INT_PACKET_REGS
	mov	cx, bx
	call	MOUSE_COPY_ES_DX_BUFFER
	mov	word ptr es:[di+PK_CX], cx	; (*1)
	call	SEND_AND_WAIT
	call	MOUSE_AFTER_SEND_STUB
	pop	cx
; MOUSE_FUNC_11_IGNORED: Entry 11h of the INT 33h mouse function table. Does nothing and
; returns.
MOUSE_FUNC_11_IGNORED:	ret
; MOUSE_FN10_COND_OFF: INT 33h function 10h (conditional hide region). It sends request RQ_MOUSE
; subfunction 3 to the base with the caller's AX, BX, CX, DX, SI and DI, so the base can define
; the screen region.
MOUSE_FN10_COND_OFF:	push	di
	mov	es, word ptr cs:SEL_COMM_AREA
	push	ax
	mov	al, PF_REQUEST
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_MOUSE
	mov	word ptr es:[di+PK_FUNCTION], MF_CALL
	pop	ax
	call	FILL_INT_PACKET_REGS
	mov	word ptr es:[di+PK_SI], si
	mov	bx, word ptr [bp+BF_DI]
	mov	word ptr es:[di+PK_DI], bx
	call	SEND_AND_WAIT
	pop	di
	ret
; MOUSE_SET_EVENT_HANDLER: INT 33h functions 0Ch and 14h: the caller's event handler ES:DX with mask
; CX. The handler is kept in EXCEPTION_HANDLERS entry 0 with the current task, and the previous
; selector is returned in ES (for 0Ch too). The routine sets TASK_FLAGS bit 1 so that DESTROY_TASK
; removes the real-mode handler, and sends request RQ_MOUSE, MF_SET_HANDLER with DX = 3 (the handle
; of entry 0, which the base's request KRQ_CALL_HANDLER gives back on each event) and BX = the
; caller's ES minus A3h (0, the kernel's default handler, makes the driver restore the mouse
; driver's own). AX, BX, CX, DX and the flags come back from the answer, so DX is the real-mode
; handler's offset, not the previous offset (a bug: the old offset loaded at (*1) is lost when DX is
; set to 3 at (*2)).
MOUSE_SET_EVENT_HANDLER:	push	ds
	push	di
	push	ax
	push	dx
	mov	es, word ptr cs:SEL_KERNEL_DATA
	mov	ax, word ptr [bp+BF_ES]
	mov	bx, ax
	sub	bx, 0A3h
	mov	word ptr [bp+BF_BX], bx
	mov	bx, word ptr es:[EXCEPTION_HANDLERS+4]
	mov	word ptr es:[EXCEPTION_HANDLERS+4], ax
	mov	word ptr [bp+BF_ES], bx
	pop	bx
	mov	dx, word ptr es:[EXCEPTION_HANDLERS]	; (*1)
	mov	word ptr es:[EXCEPTION_HANDLERS], bx
	str	word ptr es:[EXCEPTION_HANDLERS+6]
	call	TASK_DATA
	or	word ptr ds:[TASK_FLAGS], 2
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_MOUSE
	mov	word ptr es:[di+PK_FUNCTION], MF_SET_HANDLER
	pop	ax
	mov	dx, 3	; (*2)
	call	FILL_INT_PACKET_REGS
	call	SEND_AND_WAIT
	call	REFLECT_RESULT_TO_REGS
	call	RELEASE_PACKET
	pop	di
	pop	ds
	ret
; MOUSE_SAVE_RESTORE_STATE: INT 33h functions 16h and 17h (and 50h and 52h, from
; INT33_MOUSE_HANDLER), save and restore the mouse driver state. It asks the real driver for the
; state size (function 15h), whose BX is left in the caller's frame BX. It then sends request
; RQ_MOUSE, MF_CALL_STATE (the driver's MOUSE_CALL_PACKET_BUFFER) with that many bytes of the
; caller's ES:DX copied in, and copies them back out.
MOUSE_SAVE_RESTORE_STATE:	push	ds
	push	di
	pusha
	mov	ax, 15h
	call	REFLECT_INTERRUPT
	popa
	mov	es, word ptr cs:SEL_COMM_AREA
	push	ax
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_MOUSE
	mov	word ptr es:[di+PK_FUNCTION], MF_CALL_STATE
	pop	ax
	call	FILL_INT_PACKET_REGS
	mov	cx, word ptr [bp+BF_BX]
	call	MOUSE_COPY_ES_DX_BUFFER
	call	SEND_AND_WAIT
	call	MOUSE_COPY_STATE_OUT
	call	REFLECT_RESULT_TO_REGS
	call	RELEASE_PACKET
	pop	di
	pop	ds
	ret

; REMOVE_TASK_MOUSE_HANDLER: if the task (DS its block, ES the communication area) set a mouse event
; handler (TASK_FLAGS bit 1, set by MOUSE_SET_EVENT_HANDLER), sends request RQ_MOUSE,
; MF_REMOVE_HANDLER, which has the driver give the mouse driver an empty handler
; (MOUSE_REMOVE_HANDLER), and clears the bit. Called by DESTROY_TASK.
REMOVE_TASK_MOUSE_HANDLER:	mov	ax, word ptr ds:[TASK_FLAGS]
	test	ax, 2
	jne	@@1
	ret
@@1:	mov	al, PF_REQUEST
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_MOUSE
	mov	word ptr es:[di+PK_FUNCTION], MF_REMOVE_HANDLER
	call	SEND_AND_WAIT
	and	word ptr ds:[TASK_FLAGS], -3
	ret
; INT1C_TIMER_TICK: Handles INT 1Ch, the user timer tick. Clears TIMER_TICK_FLAG and reflects the
; tick to real mode with REFLECT_IRQ for vector slot 70h.
INT1C_TIMER_TICK	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	di
	push	bx
	push	es
	push	bp
	mov	bp, sp
	mov	es, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	byte ptr es:[TIMER_TICK_FLAG], 0
	mov	bx, 70h
	jmp	@@2
@@2:	call	REFLECT_IRQ
	pop	bp
	pop	es
	pop	bx
	pop	di
	iret
; REFLECT_INTERRUPT: Reflects interrupt BL to real mode as request RQ_INTERRUPT with the caller's
; AX, BX, CX, DX and flags, waits, and copies the returned registers and flags back to the frame.
REFLECT_INTERRUPT	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	es, word ptr cs:SEL_COMM_AREA
	push	ax
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_INTERRUPT
	xor	bh, bh
	mov	word ptr es:[di+PK_FUNCTION], bx
	pop	ax
	call	@@3
	call	SEND_AND_WAIT
	call	@@4
	call	RELEASE_PACKET
	ret
; REFLECT_INT_NO_RESULT: Reflects interrupt BL to real mode as request RQ_INTERRUPT_ONLY with AX,
; CX, DX and the caller's BX and flags, and waits for the answer without reading any result (the
; packet, taken with flags 1, is freed by WAIT_ANSWER).
REFLECT_INT_NO_RESULT	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	es, word ptr cs:SEL_COMM_AREA
	push	ax
	mov	al, PF_REQUEST
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_INTERRUPT_ONLY
	xor	bh, bh
	mov	word ptr es:[di+PK_FUNCTION], bx
	pop	ax
	call	@@3
	call	SEND_AND_WAIT
	ret
; FILL_INT_PACKET_REGS: Stores AX, CX and DX in the packet at ES:DI (+0Ah, +0Eh, +10h). Also
; stores the caller's BX from [bp+4] at +0Ch and the caller's flags from [bp+0Ch] at +16h.
FILL_INT_PACKET_REGS	equ	$	; (an equate: a label would end the routine's @@ scope)
@@3:	push	bx
	mov	word ptr es:[di+PK_AX], ax
	mov	word ptr es:[di+PK_CX], cx
	mov	word ptr es:[di+PK_DX], dx
	mov	bx, word ptr [bp+BF_BX]
	mov	word ptr es:[di+PK_BX], bx
	mov	bx, word ptr [bp+BF_FLAGS]
	mov	word ptr es:[di+PK_REG_FLAGS], bx
	pop	bx
	ret
; REFLECT_RESULT_TO_REGS: After a reflected BIOS call, copies the answer packet at ES:DI back to
; the caller. Puts the flags byte into [bp+0Ch] and BX into [bp+4], and returns AX, CX and DX
; from the packet.
REFLECT_RESULT_TO_REGS	equ	$	; (an equate: a label would end the routine's @@ scope)
@@4:	push	bx
	mov	bl, byte ptr es:[di+PK_REG_FLAGS]
	mov	byte ptr [bp+BF_FLAGS], bl
	mov	bx, word ptr es:[di+PK_BX]
	mov	word ptr [bp+BF_BX], bx
	mov	ax, word ptr es:[di+PK_AX]
	mov	cx, word ptr es:[di+PK_CX]
	mov	dx, word ptr es:[di+PK_DX]
	pop	bx
	ret
; MOUSE_COPY_ES_DX_BUFFER: Attaches a buffer to the current packet and copies CX bytes into it
; from the caller's ES:DX (the ES taken from the frame at [bp+2]). It returns BX = the caller's
; ES selector.
MOUSE_COPY_ES_DX_BUFFER	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ds
	pusha
	push	cx
	push	dx
	call	ATTACH_BUFFER
	mov	di, si
	pop	si
	mov	ds, word ptr [bp+BF_ES]
	xor	cx, cx
	pop	cx
	call	COPY_BYTES
	popa
	mov	bx, ds
	pop	ds
	ret
; MOUSE_COPY_STATE_OUT: Copies [bp+4] bytes (the caller's BX) from the packet's data area to
; BX:DX. Used by INT 33h functions 16h and 17h to return the mouse driver's state buffer to the
; caller.
MOUSE_COPY_STATE_OUT	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	bx
	push	ds
	push	es
	push	cx
	push	si
	push	di
	xor	cx, cx
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA_AREA
	mov	cx, word ptr [bp+BF_BX]
	push	es
	pop	ds
	mov	es, bx
	mov	di, dx
	call	COPY_BYTES
	pop	di
	pop	si
	pop	cx
	pop	es
	pop	ds
	pop	bx
	ret
; MOUSE_AFTER_SEND_STUB: Empty helper that only saves and restores CX. It is called after a
; mouse request with a buffer is sent, where a copy back would go.
MOUSE_AFTER_SEND_STUB	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	cx
	pop	cx
	ret
; INT2F_IGNORED: Handles INT 2Fh by returning at once. A dispatch table of handler offsets
; follows it.
INT2F_IGNORED:	iret
	db	0
; INT13_FUNCTION_TABLE: INT 13h's handler for each function (AH).
INT13_FUNCTION_TABLE	dw	offset INT13_REFLECT_REGS
	dw	offset INT13_REFLECT_REGS
	dw	offset INT13_READ_SECTORS
	dw	offset DISK_WRITE_SECTORS
	dw	offset INT13_REFLECT_REGS
	dw	offset INT13_UNSUPPORTED_FUNC
	dw	offset INT13_UNSUPPORTED_FUNC
	dw	offset INT13_UNSUPPORTED_FUNC
	dw	offset INT13_REFLECT_REGS
	dw	offset INT13_UNSUPPORTED_FUNC
	dw	offset INT13_UNSUPPORTED_FUNC
	dw	offset INT13_UNSUPPORTED_FUNC
	dw	offset INT13_UNSUPPORTED_FUNC
	dw	offset INT13_UNSUPPORTED_FUNC
	dw	offset INT13_UNSUPPORTED_FUNC
	dw	offset INT13_UNSUPPORTED_FUNC
	dw	offset INT13_UNSUPPORTED_FUNC
	dw	offset INT13_UNSUPPORTED_FUNC
	dw	offset INT13_UNSUPPORTED_FUNC
	dw	offset INT13_UNSUPPORTED_FUNC
	dw	offset INT13_UNSUPPORTED_FUNC
	dw	offset INT13_REFLECT_REGS
	dw	offset INT13_REFLECT_REGS
	dw	offset INT13_REFLECT_REGS
; INT13_DISK_HANDLER: INT 13h (disk BIOS) handler: builds a register frame, dispatches on AH
; through its function table (unknown functions traced and failed with carry), then writes the
; result flags back and returns. AH 18h passes the limit test (ja instead of jae at (*1)) and
; calls through the handler's own first word, 069Ch (a bug).
INT13_DISK_HANDLER:	pushf
	push	es
	push	0
	push	ax
	push	0
	push	bx
	push	0
	push	cx
	push	0
	push	dx
	push	0
	push	bp
	push	0
	push	si
	push	0
	push	di
	push	0
	push	1
	mov	bp, sp
	mov	ax, word ptr [bp+FR_IFLAGS]
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	byte ptr es:[COMM_CURRENT_INT], 13h
	mov	ax, word ptr [bp+FR_AX]
	mov	bl, ah
	xor	bh, bh
	shl	bx, 1
	cmp	bx, 0
	jb	@@1
	cmp	bx, 30h
	ja	@@1	; (*1)
	call	word ptr cs:[bx+INT13_FUNCTION_TABLE]
	jmp	@@2
@@1:	call	INT13_UNSUPPORTED_FUNC
@@2:	mov	ax, word ptr [bp+FR_FLAGS]
	mov	word ptr [bp+FR_IFLAGS], ax
	pop	ax
	pop	ax
	pop	di
	pop	ax
	pop	si
	pop	ax
	pop	bp
	pop	ax
	pop	dx
	pop	ax
	pop	cx
	pop	ax
	pop	bx
	pop	ax
	pop	ax
	add	sp, 2
	pop	es
	add	sp, 2
	push	bp
	mov	bp, sp
	push	ax
	mov	ax, word ptr [bp+IRET_FLAGS]
	and	ax, 7000h
	cmp	ax, 3000h
	je	@@3
	mov	ax, word ptr [bp+IRET_CS]
	test	ax, 3
	je	@@3
	push	cx
	mov	cx, ax
	push	ax
	mov	al, 53h
	mov	ah, 1
	call	TRACE_CHAR
	pop	ax
	mov	cx, word ptr [bp+IRET_IP]
	push	ax
	mov	al, 4Fh
	mov	ah, 1
	call	TRACE_CHAR
	pop	ax
	pop	cx
	pop	ax
	pop	bp
	int	3
@@3:	pop	ax
	pop	bp
	iret
; INT13_UNSUPPORTED_FUNC: Handles INT 13h disk functions that are not supported. Sends trace
; TM_UNSUPPORTED_DISK with the function number (BX/2) and sets carry in the caller's flags.
INT13_UNSUPPORTED_FUNC:	shr	bx, 1
	push	bx
	TRACE	TM_UNSUPPORTED_DISK, 2
	or	word ptr [bp+FR_FLAGS], 1
	ret
; INT13_REFLECT_REGS: INT 13h disk function handler for functions that need no buffer, such as
; reset, status, verify and get parameters. Copies the whole register frame into request RQ_DISK,
; waits for the answer and puts the registers and flags back into the frame.
INT13_REFLECT_REGS:	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	cx, 1
	call	ATTACH_BUFFER
	call	DISK_BIOS_SEND_REQUEST
	call	RELEASE_PACKET
	ret
; DISK_BIOS_SEND_REQUEST: Sends an INT 13h disk BIOS call to the base as a 26h packet that
; carries the caller's registers and flags from [bp+28h]. Stores the returned flags in [bp+22h]
; and the returned registers in the frame.
DISK_BIOS_SEND_REQUEST:	call	FRAME_TO_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_DISK
	mov	ax, word ptr [bp+FR_IFLAGS]
	mov	word ptr es:[di+PK_REG_FLAGS], ax
	call	SEND_AND_WAIT
	mov	ax, word ptr es:[di+PK_REG_FLAGS]
	mov	word ptr [bp+FR_FLAGS], ax
	call	PACKET_TO_FRAME
	ret
; QUERY_DRIVE_SECTOR_SIZE: Sends request RQ_SECTOR_SIZE to the base with the drive in AL (the INT
; 13h DL, taken as a DOS drive counted from 0). The driver calls DOS function 32h for drive AL+1.
; Returns AX = the bytes per sector from the drive parameter block, with carry set when DOS returned
; AL = FFh. BX is kept.
QUERY_DRIVE_SECTOR_SIZE:	push	es
	push	di
	push	bx
	mov	bx, ax
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	word ptr es:[di+PK_REQUEST], RQ_SECTOR_SIZE
	mov	word ptr es:[di+PK_AX], bx
	call	SEND_AND_WAIT
	mov	bx, word ptr es:[di+PK_AX]
	mov	ax, word ptr es:[di+PK_BX]
	call	RELEASE_PACKET
	cmp	bl, -1
	jne	@@1
	stc
	jmp	@@2
@@1:	clc
@@2:	pop	bx
	pop	di
	pop	es
	ret
; INT13_READ_SECTORS: INT 13h AH 2: reads AL sectors into the caller's ES:BX. Uses 512 byte sectors
; for floppies (DL below 2), or asks the base for the sector size (QUERY_DRIVE_SECTOR_SIZE), then
; reads in chunks of up to 1000h bytes through request RQ_DISK. On error it sets carry and returns the
; status in AH and the sectors read in AL. Two bugs: the division at (*1) leaves the caller's DX
; (drive, head) as its high word, so the sectors per chunk are wrong unless DX is 0 (more than
; 1000h bytes can be read into the buffer, and DX of at least the sector size makes the division
; overflow); and SI is not set back to the buffer for each chunk, so the chunks after the first
; are copied from past it (*2).
INT13_READ_SECTORS:	push	es
	push	ds
	mov	bx, word ptr [bp+FR_BX]
	push	bx
	mov	ax, word ptr [bp+FR_DX]
	cmp	dl, 2
	jae	@@1
	mov	ax, 200h
	jmp	@@2
@@1:	call	QUERY_DRIVE_SECTOR_SIZE
	jae	@@2
	or	word ptr [bp+FR_FLAGS], 1
	mov	byte ptr [bp+FR_AX+1], 1
	jmp	near ptr @@12
@@2:	mov	cx, ax
	mov	ax, 1000h
	div	cx	; (*1)
	mov	bx, word ptr [bp+FR_AX]
	xor	bh, bh
	push	ax
	push	bx
	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	ax, bx
	mul	cx
	push	cx
	cmp	dx, 0
	je	@@3
	mov	cx, 1000h
	jmp	@@5
@@3:	cmp	ax, 1000h
	jbe	@@4
	mov	ax, 1000h
@@4:	mov	cx, ax
@@5:	call	ATTACH_BUFFER
	pop	cx
	pop	bx
	pop	ax
	mov	dx, word ptr [bp+FR_CX]
@@6:	cmp	bx, 0
	jne	@@7
	jmp	@@11
@@7:	mov	byte ptr es:[di+PK_FLAGS], PF_REQUEST+PF_KEEP
	mov	word ptr es:[di+PK_REQUEST], RQ_DISK
	push	ax
	cmp	ax, bx
	jbe	@@8
	mov	ax, bx
@@8:	mov	ah, 2
	mov	word ptr es:[di+PK_AX], ax
	mov	word ptr es:[di+PK_CX], dx
	add	dl, al
	mov	ax, word ptr [bp+FR_DX]
	mov	word ptr es:[di+PK_DX], ax
	call	SEND_AND_WAIT
	pop	ax
	test	word ptr es:[di+PK_REG_FLAGS], 1
	je	@@9
	call	RELEASE_PACKET
	or	word ptr [bp+FR_FLAGS], 1
	mov	al, byte ptr [bp+FR_AX]
	sub	al, bl
	mov	ah, byte ptr es:[di+PK_AX+1]
	mov	word ptr [bp+FR_AX], ax
	jmp	@@12
@@9:	push	ax
	cmp	ax, bx
	jbe	@@10
	mov	ax, bx
@@10:	sub	bx, ax
	push	di
	push	dx
	push	cx
	push	ds
	push	es
	mov	di, word ptr [bp+FR_BX]
	mov	ds, word ptr cs:SEL_COMM_AREA
	mov	es, word ptr [bp+FR_ES]
	mul	cx
	xor	cx, cx
	mov	cx, ax
	call	COPY_BYTES	; (*2)
	mov	word ptr [bp+FR_BX], di
	pop	es
	pop	ds
	pop	cx
	pop	dx
	pop	di
	pop	ax
	jmp	short @@6
@@11:	and	word ptr [bp+FR_FLAGS], -2
	mov	ax, word ptr [bp+FR_AX]
	mov	bx, word ptr es:[di+PK_AX]
	mov	ah, bh
	mov	word ptr [bp+FR_AX], ax
	call	RELEASE_PACKET
@@12:	pop	bx
	mov	word ptr [bp+FR_BX], bx
	pop	ds
	pop	es
	ret
; DISK_WRITE_SECTORS: INT 13h AH=03h write sectors: copies AL times 512 bytes from ES:BX into a
; packet and sends the disk request. More than 8 sectors is traced as an error.
DISK_WRITE_SECTORS:	push	es
	push	ds
	cmp	word ptr [bp+FR_AX], 8	; (*1)
	jbe	@@2
	TRACE	TM_DISK_IO_TOO_LONG
	call	TRACE_ENABLED
	jb	@@1
	TRACE	TM_CANNOT_CONTINUE
	jmp	near ptr ABORT_TO_KERNEL
@@1:	int	3
@@2:	mov	al, PF_REQUEST+PF_KEEP
	call	GET_PACKET
	mov	cx, 1000h
	call	ATTACH_BUFFER
	push	es
	push	di
	mov	di, si
	xor	cx, cx
	mov	cx, word ptr [bp+FR_AX]
	xor	ch, ch
	shl	cx, 9
	mov	ds, word ptr [bp+FR_ES]
	mov	si, word ptr [bp+FR_BX]
	call	COPY_BYTES
	pop	di
	pop	es
	call	DISK_BIOS_SEND_REQUEST
	call	RELEASE_PACKET
	pop	ds
	pop	es
	ret
; INT25_NOT_SUPPORTED: Handles INT 25h, absolute disk read, which the kernel does not support.
; Prints MSG_INT25 and stops at a breakpoint. The base request dispatch table follows
; it.
INT25_NOT_SUPPORTED:	push	dx
	mov	dx, offset MSG_INT25
	call	PRINT_DOLLAR
	pop	dx
	int	3
	db	0, 0, 0, 0, 0, 0, 0, 0
; BASE_REQUEST_TABLE: the kernel's routine for each request from the driver (KRQ_*), called by
; WAIT_ANSWER with the packet in ES:DI.
BASE_REQUEST_TABLE	dw	offset UNKNOWN_BASE_REQUEST	; 00h
	dw	offset KSERVE_TEST	; RQ_TEST, never sent
	dw	offset UNKNOWN_BASE_REQUEST	; 02h
	dw	offset KSERVE_NOTHING	; RQ_UNSUPPORTED
	dw	offset UNKNOWN_BASE_REQUEST	; 04h
	dw	offset KSERVE_INTERRUPT	; KRQ_INTERRUPT
	dw	offset UNKNOWN_BASE_REQUEST	; 06h
	dw	offset UNKNOWN_BASE_REQUEST	; 07h
	dw	offset KSERVE_NAMED_VALUE	; KRQ_NAMED_VALUE
	dw	offset UNKNOWN_BASE_REQUEST	; 09h
	dw	offset UNKNOWN_BASE_REQUEST	; 0Ah
	dw	offset UNKNOWN_BASE_REQUEST	; 0Bh
	dw	offset UNKNOWN_BASE_REQUEST	; 0Ch
	dw	offset UNKNOWN_BASE_REQUEST	; 0Dh
	dw	offset UNKNOWN_BASE_REQUEST	; 0Eh
	dw	offset UNKNOWN_BASE_REQUEST	; 0Fh
	dw	offset UNKNOWN_BASE_REQUEST	; 10h
	dw	offset UNKNOWN_BASE_REQUEST	; 11h
	dw	offset UNKNOWN_BASE_REQUEST	; 12h
	dw	offset UNKNOWN_BASE_REQUEST	; 13h
	dw	offset UNKNOWN_BASE_REQUEST	; 14h
	dw	offset UNKNOWN_BASE_REQUEST	; 15h
	dw	offset UNKNOWN_BASE_REQUEST	; 16h
	dw	offset UNKNOWN_BASE_REQUEST	; 17h
	dw	offset UNKNOWN_BASE_REQUEST	; 18h
	dw	offset UNKNOWN_BASE_REQUEST	; 19h
	dw	offset KSERVE_RUN_TASK	; KRQ_RUN_TASK
	dw	offset UNKNOWN_BASE_REQUEST	; 1Bh
	dw	offset KSERVE_END_TASK	; KRQ_END_TASK
	dw	offset KSERVE_PROGRAM_COUNT	; KRQ_PROGRAM_COUNT
	dw	offset UNKNOWN_BASE_REQUEST	; 1Eh
	dw	offset UNKNOWN_BASE_REQUEST	; 1Fh
	dw	offset UNKNOWN_BASE_REQUEST	; 20h
	dw	offset UNKNOWN_BASE_REQUEST	; 21h
	dw	offset KSERVE_CALL_HANDLER	; KRQ_CALL_HANDLER

; WAIT_ANSWER: packets taken from the answer queue until an answered one comes (which is freed
; unless it was taken with flag 4). Requests from the base met meanwhile (flag 1) are run through
; BASE_REQUEST_TABLE (kinds of 23h and up traced TM_INVALID_PACKET), marked answered and queued back
; (QUEUE_FOR_BASE). Other packets are traced TM_UNEXPECTED_PACKET, and an empty queue 17h.
WAIT_ANSWER:	call	@@1
	jae	WAIT_ANSWER
	ret
@@1:	push	ax
	push	di
	call	TAKE_ANSWER
	jae	@@2
	TRACE	TM_NO_BASE_PACKET
	jmp	@@7
@@2:	mov	al, byte ptr es:[di+PK_FLAGS]
	test	al, 2
	je	@@4
	test	al, 4
	jne	@@3
	call	RELEASE_PACKET
@@3:	jmp	@@6
@@4:	test	al, 1
	je	@@5
	call	@@9
	or	byte ptr es:[di+PK_FLAGS], PF_ANSWERED
	call	QUEUE_FOR_BASE
	jmp	@@7
@@5:	TRACE	TM_UNEXPECTED_PACKET
	jmp	@@7
@@6:	stc
	jmp	short @@8
@@7:	clc
@@8:	pop	di
	pop	ax
	ret
@@9:	push	es
	push	ds
	pusha
	mov	bx, word ptr es:[di+PK_REQUEST]
	shl	bx, 1
	cmp	bx, 46h
	jb	@@10
	shr	bx, 1
	push	bx
	TRACE	TM_INVALID_PACKET, 2
	jmp	@@11
@@10:	call	word ptr cs:[bx+BASE_REQUEST_TABLE]
@@11:	popa
	pop	ds
	pop	es
	ret
; UNKNOWN_BASE_REQUEST: Handler for a request from the base that the kernel does not support: traces
; TM_INVALID_PACKET with the request number and sets PK_REQUEST to 3 (EMPTY_REQUEST_HOOK does
; nothing).
UNKNOWN_BASE_REQUEST	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	ax, word ptr es:[di+PK_BP]
	shr	bx, 1
	push	bx
	TRACE	TM_INVALID_PACKET, 2
	call	EMPTY_REQUEST_HOOK
	mov	word ptr es:[di+PK_REQUEST], RQ_UNSUPPORTED
	ret
; KSERVE_NOTHING: base request RQ_UNSUPPORTED, which needs nothing done.
KSERVE_NOTHING	equ	$
	ret
; KSERVE_INTERRUPT: Base request handler (kind 5). Reads the IDT gate for the interrupt whose
; number times 4 is in PK_FUNCTION and switches to the current task to run that protected mode
; handler, with CX as the interrupt number.
KSERVE_INTERRUPT	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ds
	push	ax
	push	bx
	push	cx
	push	si
	push	bp
	push	dx
	mov	si, word ptr es:[di+PK_FUNCTION]
	call	TASK_DATA
	shl	si, 1
	mov	ds, word ptr cs:SEL_IDT_ALIAS
	mov	bx, word ptr [si+G_OFFSET]
	mov	ax, word ptr [si+G_OFFSET_HI]
	mov	dx, ax
	shl	dx, 10h
	mov	dx, bx
	mov	bx, word ptr [si+G_SELECTOR]
	str	ax
	mov	cx, word ptr es:[di+PK_FUNCTION]
	shr	cx, 2
	call	CALL_TASK_HANDLER
	pop	dx
	pop	bp
	pop	si
	pop	cx
	pop	bx
	pop	ax
	pop	ds
	ret
; KSERVE_TEST: base request RQ_TEST, only traced (TM_TEST_PACKET).
KSERVE_TEST	equ	$
	TRACE	TM_TEST_PACKET
	ret
; KSERVE_PROGRAM_COUNT: Base request KRQ_PROGRAM_COUNT (sent by the driver's SVC_EXEC (*4)). For
; function 1 it returns RUNNING_PROGRAM_COUNT in PK_AX; other functions are traced TM_INVALID_PACKET.
KSERVE_PROGRAM_COUNT	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	ax, word ptr es:[di+PK_FUNCTION]
	cmp	al, 1
	jne	@@12
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	ax, word ptr ds:[RUNNING_PROGRAM_COUNT]
	mov	word ptr es:[di+PK_AX], ax
	jmp	@@13
@@12:	push	ax
	TRACE	TM_INVALID_PACKET, 2
@@13:	ret
; KSERVE_NAMED_VALUE: Handler for base request KRQ_NAMED_VALUE. Points DS:SI at the packet data and
; far calls the kernel's name table service, which adds, sets, gets or deletes a named value.
KSERVE_NAMED_VALUE	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	al, byte ptr es:[di+PK_BUFFER]
	call	PACKET_DATA_AREA
	db	9Ah	; call far 100h:NAME_TABLE_PACKET_SERVICE (KSTUBS)
	dw	offset NAME_TABLE_PACKET_SERVICE, 100h
	ret
	db	0
; the shared buffers' offsets in the communication area (COMM_AREA_INIT; PACKET_DATA_AREA)
BUFFER_ADDRESSES	dw	2 dup (0)
PACKET_ADDRESSES	dw	0Fh dup (0)	; the packets' offsets in it (GET_PACKET)
	db	9Ch, 26h, 8Fh, 45h, 16h, 0E8h, 1, 0, 0C3h	; (unreached code: pushf, pop es:[di+16h], call, ret)

; SEND_AND_WAIT: a packet queued for the base, its answer waited for.
SEND_AND_WAIT:	call	QUEUE_FOR_BASE
	xor	al, al
	call	WAIT_ANSWER
	ret

; QUEUE_FOR_BASE, TAKE_ANSWER: a packet's number put in the base's queue (16 entries at 268h, with
; no overflow check) and control handed to the driver at once (SWITCH_TO_DRIVER); or the next
; answer taken (256h).
QUEUE_FOR_BASE:	push	ax
	push	bx
	xor	bx, bx
	mov	bl, byte ptr es:[COMM_REQUEST_TAIL]
	mov	al, byte ptr es:[di]
	mov	byte ptr es:[bx+COMM_REQUEST_QUEUE], al
	inc	bx
	cmp	bx, 10h
	jb	@@1
	xor	bx, bx
@@1:	mov	byte ptr es:[COMM_REQUEST_TAIL], bl
	call	SWITCH_TO_DRIVER
	pop	bx
	pop	ax
	ret
; TAKE_ANSWER: the taking half of the pair: DI = the next answer's packet (from COMM_ANSWER_QUEUE,
; through PACKET_ADDRESSES) with carry clear; AX is kept. On an empty queue it pops one word more
; than it pushed (popf at (*1)), so the carry it sets is never returned (see the bug there).
TAKE_ANSWER:	push	ax
	push	bx
	mov	al, 0FFh
	xor	bx, bx
	mov	bl, byte ptr es:[COMM_ANSWER_HEAD]
	cmp	bl, byte ptr es:[COMM_ANSWER_TAIL]
	jne	@@1
; a bug: no pushf matches it: it takes the pushed BX, so pop bx takes AX, pop ax the return address,
; and ret goes to the caller's pushed DI
	popf	; (*1)
	stc
	jmp	short @@3
@@1:	xchg	byte ptr es:[bx+COMM_ANSWER_QUEUE], al
	inc	bx
	cmp	bx, 10h
	jb	@@2
	xor	bx, bx
@@2:	mov	byte ptr es:[COMM_ANSWER_HEAD], bl
	xor	bh, bh
	mov	bl, al
	shl	bx, 1
	mov	di, word ptr cs:[bx+PACKET_ADDRESSES]
	clc
@@3:	pop	bx
	pop	ax
	ret
	popf
	stc
	jmp	@@3

; GET_PACKET: DI = a free kernel packet (5 to 0Eh), marked busy, with PK_FLAGS = AL (1: an answer
; wanted, the packet freed by WAIT_ANSWER when it comes; 5: kept after the answer, for
; RELEASE_PACKET). The search starts at COMM_KERNEL_PACKET_SLOT, which moves through 5 to 7 when AL
; is odd. AL's parity is counted in COMM_ODD_PACKETS or COMM_EVEN_PACKETS. With none free after
; 65535 tries it traces TM_NO_FREE_PACKET and aborts (ABORT_TO_KERNEL, or int 3 when tracing is on).
; A bug: the wrap test cmp bl, cl (*1) compares with the falling time-out count, not the limit, so
; the search runs past the busy table (as the driver's SELECT_PACKET).
GET_PACKET:	push	bx
	push	cx
	test	al, 1
	je	@@1
	add	word ptr es:[COMM_ODD_PACKETS], 1
	adc	word ptr es:[COMM_ODD_PACKETS+2], 0
	jmp	@@2
@@1:	add	word ptr es:[COMM_EVEN_PACKETS], 1
	adc	word ptr es:[COMM_EVEN_PACKETS+2], 0
@@2:	test	word ptr cs:OPTION_WORD, 1
	je	@@3
	cmp	al, 1
	jne	@@3
	mov	al, 1
@@3:	mov	cl, 0Eh
	mov	bl, byte ptr es:[COMM_KERNEL_PACKET_SLOT]
	test	al, 1
	jne	@@4
	mov	byte ptr es:[COMM_KERNEL_PACKET_SLOT], 5
	jmp	@@6
@@4:	mov	bh, bl
	inc	bh
	cmp	bh, 7
	nop
	jbe	@@5
	mov	bh, 5
@@5:	mov	byte ptr es:[COMM_KERNEL_PACKET_SLOT], bh
@@6:	xor	bh, bh
	push	cx
	xor	cx, cx
@@7:	dec	cx
	cmp	cx, 0
	jne	@@9
	pop	cx
	TRACE	TM_NO_FREE_PACKET
	call	TRACE_ENABLED
	jb	@@8
	TRACE	TM_CANNOT_CONTINUE
	jmp	ABORT_TO_KERNEL
@@8:	int	3
@@9:	cmp	byte ptr es:[bx+COMM_PACKET_BUSY], 0
	je	@@10
	inc	bl
	cmp	bl, cl	; (*1)
	jbe	@@7
	mov	bl, 5
	jmp	@@7
@@10:	pop	cx
	mov	byte ptr es:[bx+COMM_PACKET_BUSY], 1
	shl	bx, 1
	mov	di, word ptr cs:[bx+PACKET_ADDRESSES]
	mov	byte ptr es:[di+PK_FLAGS], al
	pop	cx
	pop	bx
	ret

; RELEASE_PACKET, RELEASE_BUFFERS: a packet given back with its buffers.
RELEASE_PACKET:	push	bx
	xor	bx, bx
	mov	bl, byte ptr es:[di]
	call	RELEASE_BUFFERS
	mov	byte ptr es:[bx+COMM_PACKET_BUSY], 0
	pop	bx
	ret
; RELEASE_BUFFERS: the packet's two shared buffers marked free and detached (PK_BUFFER, PK_BUFFER2
; set to FFh).
RELEASE_BUFFERS:	push	bx
	mov	bx, 0FFh
	xchg	byte ptr es:[di+PK_BUFFER], bl
	test	bl, 80h
	jne	@@1
	mov	byte ptr es:[bx+COMM_BUFFER_BUSY], 0
@@1:	mov	bx, 0FFh
	xchg	byte ptr es:[di+PK_BUFFER2], bl
	test	bl, 80h
	jne	@@2
	mov	byte ptr es:[bx+COMM_BUFFER_BUSY], 0
@@2:	pop	bx
	ret

; PACKET_DATA_AREA: SI = a packet's data area (its own, or a shared buffer).
PACKET_DATA_AREA:	push	bx
	test	al, 80h
	je	@@1
	lea	si, [di+PK_DATA]
	jmp	@@2
@@1:	xor	bx, bx
	mov	bl, al
	shl	bx, 1
	mov	si, word ptr cs:[bx+BUFFER_ADDRESSES]
@@2:	pop	bx
	ret

; ATTACH_BUFFER, ATTACH_BUFFER2, FIND_FREE_BUFFER: a data area for CX bytes attached to the packet
; as PK_BUFFER or PK_BUFFER2, SI = its address.
ATTACH_BUFFER:	push	ax
	call	FIND_FREE_BUFFER
	mov	byte ptr es:[di+PK_BUFFER], al
	pop	ax
	ret
; ATTACH_BUFFER2: a free shared buffer attached as the packet's second (PK_BUFFER2).
ATTACH_BUFFER2:	push	ax
	call	FIND_FREE_BUFFER
	mov	byte ptr es:[di+PK_BUFFER2], al
	pop	ax
	ret
; FIND_FREE_BUFFER: AL and SI = a data area for CX bytes: the packet's own PK_DATA (AL 80h) when CX
; is at most C0h and neither buffer field already uses it, else a free shared buffer of 1000h bytes,
; marked busy. CX over 1000h (trace TM_BUFFER_TOO_LARGE) or no free buffer (trace TM_NO_FREE_PACKET)
; aborts. DX is clobbered.
FIND_FREE_BUFFER:	push	bx
	mov	bl, byte ptr es:[di+PK_BUFFER]
	test	bl, 80h
	je	@@1
	cmp	bl, 0FFh
	jne	@@3
@@1:	mov	bl, byte ptr es:[di+PK_BUFFER2]
	test	bl, 80h
	je	@@2
	cmp	bl, 0FFh
	jne	@@3
@@2:	mov	dx, 0C0h
	cmp	cx, dx
	ja	@@3
	xor	si, si
	lea	si, [di+PK_DATA]
	mov	al, 80h
	jmp	short @@6
@@3:	mov	dx, 1000h
	cmp	cx, dx
	jbe	@@5
	push	cx
	TRACE	TM_BUFFER_TOO_LARGE, 2
	call	TRACE_ENABLED
	jb	@@4
	TRACE	TM_CANNOT_CONTINUE
	jmp	ABORT_TO_KERNEL
@@4:	int	3
@@5:	call	@@7
@@6:	pop	bx
	ret
@@7:	push	bx
	push	di
	mov	bx, 1
@@8:	mov	al, 1
	xchg	byte ptr es:[bx+COMM_BUFFER_BUSY], al
	cmp	al, 1
	jne	@@10
	sub	bx, 1
	jge	@@8
	TRACE	TM_NO_FREE_PACKET
	call	TRACE_ENABLED
	jb	@@9
	TRACE	TM_CANNOT_CONTINUE
	jmp	ABORT_TO_KERNEL
@@9:	int	3
@@10:	mov	al, bl
	shl	bx, 1
	xor	si, si
	mov	si, word ptr cs:[bx+BUFFER_ADDRESSES]
	pop	di
	pop	bx
	ret

; COMM_AREA_INIT: the communication area (ES) cleared from 58h to 2F1Fh and its packet machinery
; set up: the next slots (the driver's 0, the kernel's 5), the offsets of the two shared buffers
; (F20h, 1F20h) and of the 15 packets (278h on, D8h bytes each) written into BUFFER_ADDRESSES and
; PACKET_ADDRESSES through the kernel code alias, every packet numbered, free and without
; buffers, both buffers free and both queues empty. Bytes 74h and 78h are set to FFh and AAh.
COMM_AREA_INIT:	push	si
	push	di
	push	ax
	push	bx
	push	cx
	mov	di, 58h
	xor	ax, ax
	mov	cx, 1764h
	cld
	rep stosw
	mov	byte ptr es:[COMM_BASE_PACKET_SLOT], 0
	mov	byte ptr es:[COMM_KERNEL_PACKET_SLOT], 5
	mov	byte ptr es:[COMM_BYTE_74], 0FFh
	push	ds
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	mov	cx, 2
	xor	bx, bx
	mov	di, 0F20h
@@1:	mov	word ptr ds:[bx+BUFFER_ADDRESSES], di
	add	di, 1000h
	add	bx, 2
	loop	@@1
	mov	cx, 0Fh
	xor	bx, bx
	mov	di, 278h
@@2:	mov	word ptr ds:[bx+PACKET_ADDRESSES], di
	add	di, 0D8h
	add	bx, 2
	loop	@@2
	pop	ds
	mov	bx, 0Eh
@@3:	mov	byte ptr es:[bx+COMM_PACKET_BUSY], 0
	shl	bx, 1
	mov	di, word ptr cs:[bx+PACKET_ADDRESSES]
	shr	bx, 1
	mov	byte ptr es:[di], bl
	mov	byte ptr es:[di+PK_BUFFER], 0FFh
	mov	byte ptr es:[di+PK_BUFFER2], 0FFh
	sub	bx, 1
	jge	@@3
	mov	bx, 1
@@4:	mov	byte ptr es:[bx+COMM_BUFFER_BUSY], 0
	sub	bx, 1
	jge	@@4
	xor	al, al
	mov	byte ptr es:[COMM_ANSWER_TAIL], al
	mov	byte ptr es:[COMM_ANSWER_HEAD], al
	mov	byte ptr es:[COMM_REQUEST_TAIL], al
	mov	byte ptr es:[COMM_REQUEST_HEAD], al
	mov	byte ptr es:[COMM_BYTE_78], 0AAh
	pop	cx
	pop	bx
	pop	ax
	pop	di
	pop	si
	ret

; EMPTY_REQUEST_HOOK: an empty routine (called by UNKNOWN_BASE_REQUEST), then nine bytes of padding.
EMPTY_REQUEST_HOOK:	ret
	db	9 dup (0)
; INT15_PM_HANDLER: Protected mode INT 15h handler. AH=88h returns AX=0 with CF clear, so no
; extended memory is reported. Every other function returns AH=86h with CF set.
INT15_PM_HANDLER	equ	$	; (an equate: a label would end the routine's @@ scope)
	pushf
	push	es
	push	0
	push	ax
	push	0
	push	bx
	push	0
	push	cx
	push	0
	push	dx
	push	0
	push	bp
	push	0
	push	si
	push	0
	push	di
	push	0
	push	1
	mov	bp, sp
	push	ds
	mov	ax, word ptr [bp+FR_AX]
	cmp	ah, 88h
	jne	@@1
	mov	word ptr [bp+FR_AX], 0
	jmp	@@2
@@1:	jmp	@@3
@@2:	jmp	@@4
@@3:	mov	byte ptr [bp+FR_AX+1], 86h
	or	word ptr [bp+FR_FLAGS], 1
	jmp	@@5
@@4:	and	word ptr [bp+FR_FLAGS], -2
@@5:	pop	ds
	pop	ax
	pop	ax
	pop	di
	pop	ax
	pop	si
	pop	ax
	pop	bp
	pop	ax
	pop	dx
	pop	ax
	pop	cx
	pop	ax
	pop	bx
	pop	ax
	pop	ax
	add	sp, 2
	pop	es
	add	sp, 2
	push	bp
	mov	bp, sp
	push	ax
	mov	ax, word ptr [bp+IRET_FLAGS]
	and	ax, 7000h
	cmp	ax, 3000h
	je	@@6
	mov	ax, word ptr [bp+IRET_CS]
	test	ax, 3
	je	@@6
	push	cx
	mov	cx, ax
	push	ax
	mov	al, 53h
	mov	ah, 1
	call	TRACE_CHAR
	pop	ax
	mov	cx, word ptr [bp+IRET_IP]
	push	ax
	mov	al, 4Fh
	mov	ah, 1
	call	TRACE_CHAR
	pop	ax
	pop	cx
	pop	ax
	pop	bp
	int	3
@@6:	pop	ax
	pop	bp
	iret
; INT21_F0: INT 21h function F0h (from INT21_EXT_TABLE).
INT21_F0	equ	$
	ret

CBE_TASK_JUMP	equ	-4	; far pointer 0:the kernel's TSS, jumped through to switch to the kernel's task
; CONTINUE_IN_KERNEL_TASK, TASK_ENTRY_SAVE, TASK_ENTRY_RETURN: a switch to the kernel's own task
; that carries on in the caller's code, and the nesting of a task's ring 0 stack around such
; switches.
; CONTINUE_IN_KERNEL_TASK: the caller's code continued in the kernel's own task: the kernel's TSS is
; set to start at CALLBACK_DATA (stc, push si, ret) with AX = the caller's AX, BX, CX and DX as
; given and SI = the return address. The task's ring 0 stack is moved (TASK_ENTRY_SAVE), and the
; routine jumps to the kernel's TSS. So it returns twice: at once in the kernel's task with carry
; set, and with carry clear (registers kept) when the calling task is switched back to ((*1):
; TASK_ENTRY_RETURN). Called by INT21_4B_RUN_CHILD.
CONTINUE_IN_KERNEL_TASK:	mov	si, sp
	mov	si, word ptr ss:[si]
	pusha
	mov	es, word ptr cs:SEL_COMM_AREA
	push	ax
	mov	ax, word ptr es:[COMM_KERNEL_TSS]
	call	TASK_DATA_OF
	mov	word ptr ds:[T_CS], cs
	mov	word ptr ds:[T_IP], offset CALLBACK_DATA
	pop	word ptr ds:[T_AX]
	mov	word ptr ds:[T_BX], bx
	mov	word ptr ds:[T_CX], cx
	mov	word ptr ds:[T_DX], dx
	mov	word ptr ds:[T_SI], si
	push	bp
	mov	bp, sp
	sub	sp, 4
	mov	word ptr [bp+CBE_TASK_JUMP], 0
	mov	word ptr [bp+CBE_TASK_JUMP+2], ax
	call	TASK_ENTRY_SAVE
	call	DESCRIPTOR_NOT_BUSY
	push	bx
	mov	bx, 8
	mov	ds, bx
	mov	bx, word ptr [bp+CBE_TASK_JUMP+2]
	and	bx, -8
	and	word ptr [bx+D_BASE_MID], 0FDFFh	; the TSS's busy bit (D_ACCESS bit 1) cleared
	pop	bx
	xor	ax, ax
	mov	ds, ax
	mov	es, ax
	jmp	dword ptr [bp+CBE_TASK_JUMP]
	call	TASK_ENTRY_RETURN	; (*1)
	mov	sp, bp
	pop	bp
	popa
	clc
	ret

; CALLBACK_DATA: stc, push si, ret: where CONTINUE_IN_KERNEL_TASK starts the kernel's task (its
; T_IP), returning to the caller's address with carry set; then TASK_ENTRY_SAVE's and
; TASK_ENTRY_RETURN's scratch: their return address and the AX, BX, CX and SI they keep.
CALLBACK_DATA	db	0F9h, 56h, 0C3h	; stc, push si, ret (run by the kernel's task, as bytes)
CALLBACK_SAVED_RET	dw	0	; +3: the return address popped on entry and jumped to at the end
CALLBACK_SAVED_AX	dw	0	; +5: AX, BX, CX and SI kept while the task stack is set up
CALLBACK_SAVED_BX	dw	0
	dw	0
CALLBACK_SAVED_CX	dw	0
CALLBACK_SAVED_SI	dw	0
; TASK_ENTRY_SAVE: the current task's ring 0 stack nested at the caller's stack: its T_SP0 pushed,
; T_SP0 (and TASK_BASE_SP) set to SP by SET_TASK_STACK, and the 7 words below the old T_SP0 copied
; onto the stack. AX, BX, CX and SI are kept.
TASK_ENTRY_SAVE:	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	pop	word ptr ds:[CALLBACK_SAVED_RET]
	mov	word ptr ds:[CALLBACK_SAVED_AX], ax
	mov	word ptr ds:[CALLBACK_SAVED_BX], bx
	mov	word ptr ds:[CALLBACK_SAVED_CX], cx
	mov	word ptr ds:[CALLBACK_SAVED_SI], si
	call	TASK_DATA
	mov	si, word ptr ds:[T_SP0]
	push	si
	str	ax
	mov	bx, sp
	call	SET_TASK_STACK
	mov	cx, 7
@@1:	sub	si, 2
	push	word ptr ss:[si]
	loop	@@1
	mov	ax, word ptr cs:CALLBACK_SAVED_AX
	mov	bx, word ptr cs:CALLBACK_SAVED_BX
	mov	cx, word ptr cs:CALLBACK_SAVED_CX
	mov	si, word ptr cs:CALLBACK_SAVED_SI
	jmp	word ptr cs:CALLBACK_SAVED_RET
; TASK_ENTRY_RETURN: the nesting undone: SP set to T_SP0 and the T_SP0 pushed there put back
; (SET_TASK_STACK). AX and BX are kept.
TASK_ENTRY_RETURN:	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS
	pop	word ptr ds:[CALLBACK_SAVED_RET]
	mov	word ptr ds:[CALLBACK_SAVED_AX], ax
	mov	word ptr ds:[CALLBACK_SAVED_BX], bx
	call	TASK_DATA
	mov	sp, word ptr ds:[T_SP0]
	str	ax
	pop	bx
	call	SET_TASK_STACK
	mov	ax, word ptr cs:CALLBACK_SAVED_AX
	mov	bx, word ptr cs:CALLBACK_SAVED_BX
	jmp	word ptr cs:CALLBACK_SAVED_RET

; PRINT_HEX: CX printed as four hex digits and a space (INT 21h AH=9 on a string built on the
; stack). Two unreferenced printers follow: CX in decimal (*1) and the hex digit AL (*2).
PRINT_HEX:	push	bp
	mov	bp, sp
	push	ax
	push	bx
	push	cx
	push	ds
	push	si
	push	dx
	sub	sp, 8
	mov	si, sp
	mov	al, ch
	shr	al, 4
	call	@@6
	mov	byte ptr ss:[si], al
	mov	al, ch
	call	@@6
	mov	byte ptr ss:[si+1], al
	mov	al, cl
	shr	al, 4
	call	@@6
	mov	byte ptr ss:[si+2], al
	mov	al, cl
	call	@@6
	mov	byte ptr ss:[si+3], al
	mov	byte ptr ss:[si+4], 20h
	mov	byte ptr ss:[si+5], 24h
	mov	ax, ss
	mov	ds, ax
	xor	dx, dx
	mov	dx, sp
	mov	ah, 9
	call	DOS_INT21
	add	sp, 8
	pop	dx
	pop	si
	pop	ds
	pop	cx
	pop	bx
	pop	ax
	mov	sp, bp
	pop	bp
	ret
	push	ax	; (*1)
	push	bx
	push	cx
	push	dx
	push	ds
	push	si
	push	dx
	xor	dx, dx
	sub	sp, 10h
	mov	si, sp
	mov	ax, cx
	mov	cx, 0Ah
	push	si
	push	0FFFFh
	push	24h
	push	20h
@@1:	cmp	ax, cx
	jae	@@2
	add	ax, 30h
	push	ax
	jmp	@@3
@@2:	xor	dx, dx
	div	cx
	add	dx, 30h
	push	dx
	jmp	@@1
@@3:	pop	ax
	cmp	ax, 0FFFFh
	jne	@@4
	jmp	@@5
@@4:	mov	byte ptr ss:[si], al
	inc	si
	jmp	@@3
@@5:	mov	ax, ss
	mov	ds, ax
	pop	dx
	mov	ah, 9
	call	DOS_INT21
	add	sp, 10h
	pop	dx
	pop	si
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret
@@6:	push	bp
	mov	bp, sp
	and	al, 0Fh
	cmp	al, 9
	jg	@@7
	add	al, 30h
	jmp	@@8
@@7:	sub	al, 0Ah
	add	al, 41h
@@8:	mov	sp, bp
	pop	bp
	ret
	push	cx	; (*2)
	push	ax
	and	al, 0Fh
	cmp	al, 9
	jg	@@9
	add	al, 30h
	jmp	@@10
@@9:	sub	al, 0Ah
	add	al, 41h
@@10:	call	@@11
	pop	ax
	pop	cx
	ret
@@11:	push	ax
	push	bx
	push	cx
	push	dx
	push	ds
	mov	dl, al
	mov	ah, 2
	call	DOS_INT21
	pop	ds
	pop	dx
	pop	cx
	pop	bx
	pop	ax
	ret

; PRINT_DOLLAR: the "$"-ended string DX printed (INT 21h AH=9); then the kernel's header block.
PRINT_DOLLAR:	push	ds
	push	ax
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	ah, 9
	call	DOS_INT21
	pop	ax
	pop	ds
	ret
	db	0, 0, 0, 0, '$*$*$*', 4, 34h, 0, 2, 'PROT KERNEL', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; SHL_32, SHL_32_B, SHR_32, SHR_32_B: 32-bit shifts of AX:BX by CL (SHL_32: BX alone, by AL).
; SHL_32: AX:BX = BX shifted left by AL (AX's old value not used; CX kept).
SHL_32:	push	cx
	mov	cl, al
	mov	ch, al
	mov	ax, bx
	shl	bx, cl
	mov	cl, 10h
	sub	cl, ch
	shr	ax, cl
	pop	cx
	ret
; SHL_32_B: AX:BX shifted left by CL (both words).
SHL_32_B:	push	dx
	mov	ch, cl
	shl	ax, cl
	mov	dx, bx
	shl	bx, cl
	mov	cl, 10h
	sub	cl, ch
	shr	dx, cl
	or	ax, dx
	pop	dx
	ret
; SHR_32: BX shifted right by CL with AX's low bits shifted in; AX cleared.
SHR_32:	mov	ch, cl
	shr	bx, cl
	mov	cl, 10h
	sub	cl, ch
	shl	ax, cl
	or	bx, ax
	xor	ax, ax
	ret
; SHR_32_B: AX:BX shifted right by CL (both words).
SHR_32_B:	push	dx
	mov	ch, cl
	shr	bx, cl
	mov	dx, ax
	shr	ax, cl
	mov	cl, 10h
	sub	cl, ch
	shl	dx, cl
	or	bx, dx
	pop	dx
	ret
	push	cx
	mov	cl, 4
	ror	ax, cl
	and	ax, 0F000h
	push	bx
	shr	bx, cl
	or	ax, bx
	pop	bx
	and	bx, 0Fh
	pop	cx
	ret

; EMPTY_ERROR_HOOK, EMPTY_TRACE_HOOK: empty routines (trace hooks left out of this build).
EMPTY_ERROR_HOOK:	ret
EMPTY_TRACE_HOOK:	ret

; TRACE_HEX, TRACE_CHAR: CX in hex, and the character AL, written to the trace buffer.
TRACE_HEX:	push	ax
	push	cx
	xor	ah, ah
	mov	al, ch
	shr	al, 4
	call	@@1
	call	TRACE_CHAR
	mov	al, ch
	call	@@1
	call	TRACE_CHAR
	mov	al, cl
	shr	al, 4
	call	@@1
	call	TRACE_CHAR
	mov	al, cl
	call	@@1
	call	TRACE_CHAR
	mov	al, 20h
	call	TRACE_CHAR
	pop	cx
	pop	ax
	ret
@@1:	and	al, 0Fh
	cmp	al, 9
	jg	@@2
	add	al, 30h
	jmp	@@3
@@2:	add	al, 37h
@@3:	ret
; TRACE_CHAR: the character AL (attribute 78h) written at COMM_TRACE_POS in the trace screen
; buffer, then CX in hex when AH is 1 (TRACE_HEX), and a block (07DBh) at the next position as a
; cursor. The position wraps to 0 past KD_TRACE_SCREEN_END.
TRACE_CHAR:	pushf
	push	ds
	push	es
	push	di
	push	bx
	mov	ds, word ptr cs:SEL_KERNEL_DATA
	mov	es, word ptr cs:SEL_COMM_AREA
	mov	di, word ptr es:[COMM_TRACE_POS]
	mov	ds, word ptr ds:[TRACE_SCREEN_SEL]
; DS is already the screen here, so this reads screen memory, not the kernel's data (a bug)
	mov	bx, word ptr ds:[KD_TRACE_SCREEN_END]	; (*1)
	push	ax
	mov	ah, 78h
	mov	word ptr [di], ax
	add	di, 2
	cmp	di, bx
	jbe	@@1
	xor	di, di
@@1:	mov	word ptr es:[COMM_TRACE_POS], di
	pop	ax
	cmp	ah, 1
	jne	@@2
	call	TRACE_HEX
	mov	di, word ptr es:[COMM_TRACE_POS]
@@2:	mov	word ptr [di], 7DBh
	call	EMPTY_TRACE_HOOK
	pop	bx
	pop	di
	pop	es
	pop	ds
	popf
	ret

; COPY_BYTES, FILL_BYTES: CX bytes copied from DS:SI to ES:DI (or filled with AX), words first,
; then an odd byte; CX is 0 at the end.
COPY_BYTES:	push	cx
	shr	cx, 1
	cld
	rep movsw
	nop
	pop	cx
	and	cx, 1
	rep movsb
	nop
	ret
; FILL_BYTES: CX bytes at ES:DI filled with AX (words, then a byte).
FILL_BYTES:	push	cx
	shr	cx, 1
	cld
	rep stosw
	nop
	pop	cx
	and	cx, 1
	rep stosb
	nop
	ret
KCODE	ends

KBSS	segment para public 'BSS'
KBSS	ends
	end	start
