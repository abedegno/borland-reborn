	.286p
	locals
; The fields this module names by equ, by where they are (the word after the semicolon):
;   COMM_AREA: the communication area shared with the driver (the kernel's selector 28h, the driver's COMM_SEG)
;   GDT: the GDT through its alias
;   IDT: the IDT through its alias
;   BIOS_DATA: the BIOS data (segment 40h)
;   RECORD: a record named in the comment
COMM_KERNEL_SS	equ	4	; COMM_AREA: The kernel's SS while SWITCH_TO_DRIVER has the driver work in real mode.
COMM_KERNEL_SP	equ	6	; COMM_AREA: The kernel's SP, with COMM_KERNEL_SS.
COMM_PROTECTED_READY	equ	0Ah	; COMM_AREA: Communication area flag cleared at start and set to 1 once the kernel's TSS is loaded.
COMM_DRIVER_PM_ENTRY	equ	0Bh	; COMM_AREA: The offset in selector 118h of the driver's protected-mode return path (47Dh, set by MACHINE_INIT), patched into the kernel's jump at DRIVER_SWITCH_JUMP+1.
COMM_FPU_PRESENT	equ	4Fh	; COMM_AREA: 1 when DRIVER_INIT found a coprocessor; the kernel then sets MSW's MP bit.
COMM_PM_MSW	equ	52h	; COMM_AREA: The machine status word the kernel had when it called the driver (MACHINE_INIT).
COMM_EXEC_DATA_DESC	equ	59h	; COMM_AREA: LOAD_PX_IMAGE: offset in the program's descriptor table of its last segment of type 0 (bits 4 and 5 of the descriptor's last word, inferred: the data segment).
COMM_EXEC_PSP_DESC	equ	5Bh	; COMM_AREA: LOAD_PX_IMAGE: offset in the descriptor table of the segment given the program's 100h-byte PSP.
COMM_EXEC_DATA_END	equ	5Dh	; COMM_AREA: LOAD_PX_IMAGE: linear address of the last byte of the COMM_EXEC_DATA_DESC segment.
COMM_DOS_CALL_PENDING	equ	61h	; COMM_AREA: Set by the driver's INT 23h handler (M2 0425F, in DOS_CALL_TRACKED) on a Ctrl-C during a tracked DOS call; INT21_PM_HANDLER takes and clears it, then ends the program or calls the task's INT 23h handler.
COMM_BASE_PACKET_SLOT	equ	62h	; COMM_AREA: The driver's next packet slot (SELECT_PACKET: 0 or 1).
COMM_KERNEL_PACKET_SLOT	equ	63h	; COMM_AREA: Where GET_PACKET's search of the kernel's packets (5 to 0Eh) starts; moves through 5 to 7 for flags with bit 0 set, reset to 5 otherwise.
COMM_STOPPING	equ	64h	; COMM_AREA: Cleared by RUN_TASK_REQUEST; set to 1 when a program is stopped (STOP_PROGRAM), 2 when one is stopped again meanwhile (then the driver is switched to); the driver's QUEUE_PACKET tests 2.
COMM_TRAP_CODE	equ	6Dh	; COMM_AREA: SAVE_TASK_STATE: the faulting task's error code (or the AX a handler without one pushed in its place).
COMM_REAL_MEM_TOP	equ	6Fh	; COMM_AREA: The memory top put in a new PSP when the task's byte 33h is set (else COMM_EXT_MEM_TOP).
COMM_BYTE_74	equ	74h	; COMM_AREA: Set to FFh by COMM_AREA_INIT; not read by this program.
COMM_BYTE_78	equ	78h	; COMM_AREA: Set to AAh by COMM_AREA_INIT; not read by this program.
COMM_COPY_LINEAR_LO	equ	79h	; COMM_AREA: Low word of the linear source address for the copy request 6.
COMM_COPY_LINEAR_HI	equ	7Bh	; COMM_AREA: High word of the linear source address for the copy request 6.
COMM_EXIT_REASON	equ	7Dh	; COMM_AREA: Why the program stopped: 100h plus the exception number, 15h, 16h, 1Eh and 1 for the kernel's own reasons; the driver reads it.
PSP_COMMAND_TAIL	equ	80h	; RECORD: A PSP's command tail length byte (BUILD_TASK_PSP, ES the new PSP; was named COMM_COMMAND_TAIL); the text and its CR follow at 81h. In the communication area the tail is a word count at 7Fh (written by the driver's SVC_EXEC and INT21_4B_RUN_CHILD) and the text from 81h, without a CR.
COMM_COPY_DEST_SEG	equ	0FFh	; COMM_AREA: Real mode segment of the copy request's destination.
COMM_COPY_DEST_OFF	equ	101h	; COMM_AREA: Offset of the copy request's destination.
COMM_COPY_COUNT	equ	103h	; COMM_AREA: Byte count of the copy request.
COMM_BIND_RECORD	equ	105h	; COMM_AREA: The bind record IDENTIFY_PROGRAM reads from an MZ file's header, 200h bytes before its end ((header paragraphs - 20h) times 16): 'AI', compared as 4941h.
COMM_BIND_PROGRAM_POS	equ	111h	; COMM_AREA: Dword at +0Ch of the bind record: the bound program's place in the file, FFFFFFFFh for none.
COMM_TSS386	equ	116h	; COMM_AREA: Nonzero for 386 task state segments (the LDT selector at 60h, packets of 182h bytes); this kernel clears it.
COMM_ODD_PACKETS	equ	118h	; COMM_AREA: Count of packets GET_PACKET took with flags bit 0 set (all of them in this kernel: 1 or 5).
COMM_CURRENT_INT	equ	14Ch	; COMM_AREA: The interrupt being served (21h, 13h).
COMM_LOAD_ERROR	equ	14Dh	; COMM_AREA: The error of the last program load or exec request (a DOS error, or the kernel's 8, 9, 0Dh, 1Eh), returned by SVC_GET_LAST_ERROR; also the exit code (the AL word) of a top-level program's INT 21h 4Ch (INT21_00_4C_TERMINATE).
COMM_TRACE_POS	equ	14Fh	; COMM_AREA: Offset in the screen buffer of the next trace character (TRACE_CHAR, LINEAR_TO_SEGMENTED).
COMM_EVEN_PACKETS	equ	151h	; COMM_AREA: Count of packets GET_PACKET took with flags bit 0 clear (none in this kernel).
COMM_EXT_MEM_TOP	equ	15Bh	; COMM_AREA: Paragraph number of the end of extended memory (ADD_EXT_MEMORY_REGION: KD_EXT_MEMORY_BASE plus size, over 16).
COMM_DOS_BLOCK	equ	15Fh	; COMM_AREA: The communication area's DOS block pointer (ADD_EXT_MEMORY_REGION; GET_DOS_BLOCK, SET_DOS_BLOCK).
COMM_GDT_ALIAS_SEL	equ	17Bh	; COMM_AREA: Set to 8, the GDT alias selector, at start; returned by SVC_GET_GDT_ALIAS.
COMM_CLIENT_TSS	equ	181h	; COMM_AREA: TSS selector of the client task (the program the kernel runs).
COMM_KERNEL_TSS	equ	183h	; COMM_AREA: TSS selector of the kernel's own task, set at start after ltr.
COMM_FPU_OWNER	equ	185h	; COMM_AREA: TSS selector of the task whose state is in the coprocessor, 0 for none (INT07_FPU_SWITCH_HANDLER).
COMM_MAP_LOCK	equ	187h	; COMM_AREA: Nonzero makes READ_DESCRIPTOR take a selector as a real-mode segment (a descriptor of base value*16, limit FFFFh) instead of reading its descriptor from the GDT or the task's LDT; SVC_READ_LINEAR, SVC_WRITE_LINEAR and CHECK_HANDLE clear it while they work, the kernel only clears it, and nothing sets it.
COMM_FPU_SWITCHING	equ	189h	; COMM_AREA: The coprocessor DETECT_FPU found: 0 none, 11Fh (287) or 183h (387); INT07_FPU_SWITCH_HANDLER switches it between tasks only when nonzero.
COMM_AREA_SEL	equ	18Fh	; COMM_AREA: Set to 28h, the communication area's selector, at start.
COMM_PROGRAM_TYPE	equ	195h	; COMM_AREA: IDENTIFY_PROGRAM: the kind of program file found: FFh before (and on an error), 1 not known, 5 'PX', 6 YO (.YO or 'YO'), 7 a .EXE name with COMM_PROGRAM_POS, 8 .EXX or 'XX'; 4 is tested (0490B, 07E11) but never set.
COMM_PROGRAM_HANDLE	equ	197h	; COMM_AREA: DOS handle of the program file being loaded.
COMM_EXEC_PSP_SEL	equ	199h	; COMM_AREA: Selector of the new program's PSP.
COMM_EXEC_BYTES_LEFT	equ	1A9h	; COMM_AREA: LOAD_PX_IMAGE: bytes of the image still to read, in pieces of up to 8000h.
COMM_EXE_HEADER	equ	1EDh	; COMM_AREA: A program file's EXE header ('MZ'; its header size at +8).
COMM_EXEC_PSP_BASE	equ	211h	; COMM_AREA: Linear base of the new program's PSP.
COMM_EXEC_ENV_SEL	equ	21Dh	; COMM_AREA: Selector of the new program's environment.
COMM_EXEC_ENV_BASE	equ	21Fh	; COMM_AREA: Linear base of the new program's environment.
COMM_PROGRAM_POS	equ	223h	; COMM_AREA: Place in the file of the program's image (its YO header), set by the base (SVC_EXEC) or IDENTIFY_PROGRAM.
COMM_SAVED_TR	equ	235h	; COMM_AREA: The kernel's task register, saved by MACHINE_INIT's return path and loaded again by SWITCH_TO_DRIVER.
COMM_SAVED_LDTR	equ	237h	; COMM_AREA: The kernel's LDT register, saved and loaded with COMM_SAVED_TR.
COMM_PACKET_BUSY	equ	243h	; COMM_AREA: A byte per packet, nonzero while it is in use.
COMM_BUFFER_BUSY	equ	252h	; COMM_AREA: A byte per shared buffer, nonzero while it is in use.
COMM_ANSWER_TAIL	equ	254h	; COMM_AREA: Where the driver puts the next answer in COMM_ANSWER_QUEUE (QUEUE_PACKET).
COMM_ANSWER_HEAD	equ	255h	; COMM_AREA: Where the kernel takes the next answer (TAKE_ANSWER).
COMM_ANSWER_QUEUE	equ	256h	; COMM_AREA: 16 packet numbers: the answers from the base.
COMM_REQUEST_TAIL	equ	266h	; COMM_AREA: Where the kernel puts its next request in COMM_REQUEST_QUEUE (QUEUE_FOR_BASE).
COMM_REQUEST_HEAD	equ	267h	; COMM_AREA: Where the driver takes the next request (UNQUEUE_PACKET).
COMM_REQUEST_QUEUE	equ	268h	; COMM_AREA: 16 packet numbers: the kernel's requests to the base.
GDT_WINDOW_BASE_LO	equ	32h	; GDT: Low base word of GDT descriptor 30h, the movable memory window.
GDT_WINDOW_BASE_MID	equ	34h	; GDT: Base bits 16 to 23 of GDT descriptor 30h, the movable memory window.
GDT_WINDOW_BASE_HI	equ	37h	; GDT: Base bits 24 to 31 of GDT descriptor 30h, the movable memory window.
GDT_COPY_BASE_LO	equ	0E2h	; GDT: Low base word of GDT descriptor E0h, used as the second copy window when loading.
GDT_COPY_BASE_MID	equ	0E4h	; GDT: Base bits 16 to 23 of GDT descriptor E0h, the second copy window.
GDT_COPY_BASE_HI	equ	0E7h	; GDT: Base bits 24 to 31 of GDT descriptor E0h, the second copy window.
IDT_INT20_SELECTOR	equ	102h	; IDT: Selector field of the INT 20h gate in the IDT alias, set to the kernel code selector A3h.
IDT_INT23_OFFSET	equ	118h	; IDT: Offset field of the INT 23h gate in the IDT alias.
IDT_INT23_SELECTOR	equ	11Ah	; IDT: Selector field of the INT 23h gate in the IDT alias.
IDT_INT23_ACCESS	equ	11Ch	; IDT: Word count and access byte of the INT 23h gate, set to an interrupt gate 86h.
IDT_INT23_RESERVED	equ	11Eh	; IDT: Reserved last word of the INT 23h gate, cleared.
BIOS_KBD_HEAD	equ	1Ah	; BIOS_DATA: The keyboard buffer's head pointer, in the BIOS data at 40h.
BIOS_KBD_TAIL	equ	1Ch	; BIOS_DATA: The keyboard buffer's tail pointer.
BIOS_KBD_START	equ	80h	; BIOS_DATA: The keyboard buffer's start offset.
BIOS_KBD_END	equ	82h	; BIOS_DATA: The keyboard buffer's end offset.
LOADED_DATA_HIGH	equ	2h	; RECORD: Second word of file data just read into the memory window, loaded and then discarded.
PSP_MEM_TOP	equ	2h	; RECORD: Top of memory segment in the task's PSP.
PSP_ENV_SELECTOR	equ	2Ch	; RECORD: The environment selector in a task's PSP.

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
; service call (its REG_FRAME at TASK_CALL_FRAME), with the IRET frame to A3h:TASK_HANDLER_RETURN below it;
; copied back into that REG_FRAME at its @@14 when the call returns.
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
; the 80286 TSS (named as the loaders name it, ../../xloader/src/tlinkx/M2.ASM's T_*), then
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
TASK_SPECIAL	db	?	; 33h: a flag byte, its meaning not clear here (a new PSP gets COMM_REAL_MEM_TOP, SET_TASK_DTA copies the DTA's segment into LDT selector 9Fh, ...)
TASK_FPU_STATE	db	100h dup (?)	; 34h: the FNSAVE area for the task's coprocessor state
TASK_PARENT	dw	?	; 134h: the task that started this one, which INT21_00_4C_TERMINATE goes back to (0: the kernel ends)
TASK_SAVED_FLAGS	dw	?	; 136h: the flags taken from the task's interrupt frame (bit 0 tested as carry)
TASK_ENV_SEL	dw	?	; 138h: the task's environment selector
TASK_PSP_SEL	dw	?	; 13Ah: the task's PSP selector
TASK_EXIT_CODE	dw	?	; 13Ch: the result of the last child or request, returned in AX
TASK_BASE_SP	dw	?	; 13Eh: the stack pointer at the task's outermost level (SET_TASK_STACK), the lowest SP allowed
TASK_IDT_SELECTOR	dw	?	; 140h: the IDT alias (60h)
TASK_IDT_REGISTER	dw	3 dup (?)	; 142h: the IDT's limit and base (sidt)
	db	0Eh dup (?)
TASK_FLAGS	dw	?	; 156h: bit 0 the task has coprocessor state in TASK_FPU_STATE (INT07_FPU_SWITCH_HANDLER), bit 1 the task set a mouse event handler (MOUSE_SET_EVENT_HANDLER; removed by REMOVE_TASK_MOUSE_HANDLER), bit 2 a failed child, bit 3 a service switch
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
TASK_LDT_TOP	dw	?	; 170h: the offset (index times 8) of the highest LDT entry handed out; FREE_SELECTOR lowers it by 1 when that entry is freed (which still reads, shr 3, as the entry below)
TASK_SEGPOOL_NEXT	dw	?	; 172h: the next selector to hand out from the task's pool of 32
TASK_SEGPOOL_FIRST	dw	?	; 174h: the pool's first selector
TASK_SEGPOOL_LAST	dw	?	; 176h: its last; the search wraps to the first there
TASK_MEMORY_TOP	dw	2 dup (?)	; 178h: the linear address of the top of the task's memory
TASK_CALL_FRAME	dw	?	; 17Ch: the REG_FRAME of the task's current service call
TASK_SAVED_GATE	db	8 dup (?)	; 17Eh: the IDT gate a task gate to this task replaced (INT21_E4_SET_TASK_GATE)
TASK_BACK_TSS	dw	?	; 186h: the TSS of the task that made this one (CREATE_INTERRUPT_TASK)
TASK_RESERVED_SELS	dw	?	; 188h: 4 words: the GDT selectors (RPL 3, with linear memory) INT21_E8 subfunction 6 made, 0 when free; IS_RESERVED_SELECTOR, INT21_49_FREE_SEGMENT and FREE_RESERVED_SELECTORS use them
TASK_BLOCK	ends

; MEMBLK: the 10h-byte header of a block of the linear memory the kernel manages.
MEMBLK	struc
MEMBLK_SIGNATURE	db	?	; 'R' for a block with more following, 'S' for a region's last
MEMBLK_OWNER	dw	?	; 0 when free, else the owning TSS selector or FFFFh
MEMBLK_SIZE	dw	2 dup (?)	; the size in bytes, not counting the header
	db	9 dup (?)
MEMBLK	ends

; PACKET: a request packet in the communication area (COMM_PACKETS, D8h bytes each), passed between
; the kernel and the base (the driver) through the two queues; ES:DI points at it.
PACKET	struc
PK_NUMBER	db	?	; its number, the index of its address in PACKET_ADDRESSES
PK_FLAGS	db	?	; 1 an answer is wanted, 2 answered, 4 kept after the answer, 8 abandon the DOS call on a critical error or Ctrl-C (SEND_FAIL_ON_CRITICAL), 10h set by the driver when it did
PK_BP	dw	?	; BP: the driver puts the caller's BP for its request 5 to the kernel (M2, 03080); the kernel loads it at CALL_TASK_HANDLER (0AB33); read by UNKNOWN_BASE_REQUEST and not used
PK_BUFFER	db	?	; the shared buffer attached (FFh none; 80h set: the packet's own PK_DATA)
PK_BUFFER_2	db	?	; a second one
PK_REQUEST	dw	?	; the request, the index into the other side's table (BASE_REQUEST_TABLE, the driver's REQUEST_TABLE)
PK_FUNCTION	dw	?	; its subfunction or argument
PK_AX	dw	?	; the registers passed and given back (FRAME_TO_PACKET, PACKET_TO_FRAME)
PK_BX	dw	?
PK_CX	dw	?
PK_DX	dw	?
PK_SI	dw	?
PK_DI	dw	?
PK_REG_FLAGS	dw	?	; the flags (carry) given back
PK_DATA	db	0C0h dup (?)	; the packet's own data area
PACKET	ends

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

; DESCRIPTOR: a descriptor in the GDT or an LDT (8 bytes): the 80286 fields, and the two bytes the
; 80386 gives to the limit's top, the granularity bit and the base's top, which the kernel keeps too.
DESCRIPTOR	struc
D_LIMIT	dw	?	; limit, bits 0 to 15
D_BASE_LO	dw	?	; base, bits 0 to 15
D_BASE_MID	db	?	; base, bits 16 to 23
D_ACCESS	db	?	; access byte: present, privilege, type (bit 1: a TSS's busy bit, a data segment's writable bit)
D_LIMIT_HI	db	?	; limit bits 16 to 19, and 80h the granularity bit
D_BASE_HI	db	?	; base, bits 24 to 31
DESCRIPTOR	ends

; SEG_INFO: an entry of the task's second descriptor table (TASK_GDT_ALIAS_SEL, which
; TASK_GDT_ALIAS loads into ES), 8 bytes kept beside each LDT descriptor at the same offset, so
; that ES:SI and DS:SI address the two halves of one segment: the kernel's own record of the
; segment. The names are inferred from the bits MAKE_SELECTOR, FREE_SELECTOR, MAKE_DATA_CODE_PAIR
; and LOAD_PX_IMAGE set and test (the code tests them as rol/and pairs and sets them as ror).
SEG_INFO	struc
SG_FLAGS	dw	?	; bit 15 in use; 14 has aliases; 13 DOS memory (given back through the base, DOS 49h); 0-12 the index of the segment it aliases
SG_SIZE_HI	dw	?	; the segment's allocated size, the high word first (loaded as AX:BX)
SG_SIZE_LO	dw	?
SG_LINK	dw	?	; bit 15 the memory is not its own (none freed with it); 14 second of a data/code pair; 13 an alias; 0-12 the pair's other index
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
YO_FLAGS	dw	?	; mz2yo's version word; bit 0 sets FIX_SELECTOR_FAULT_ON, bit 1 the mode byte 1, bit 2 EXEC_FLAGS+2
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
; KCODE:CALLBACK_RETURN (the code after the INT 21h at 0AB64) with one word parameter.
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
	db	2, 2, 2, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@00000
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
	GATE	<offset INT00_DIVIDE_ERROR>, 20h	; 00h	;@00010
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
KD_PARAMS	db	4, 2, 2, 2, 2, 0, 0	;@00810 00h: the driver's parameters for the kernel (DRIVER_DATA from A1h, through the communication area's 58h), 92h bytes copied in at start; these values are overwritten then
KD_MACHINE_FLAGS	dw	2	; 07h: machine flags from the driver (its PARAM_SYSTEM_FLAGS); bit 4 and bits 60h make start install extra IDT entries
	db	19h dup (0)
KD_QUERY_MODE	db	0	; 22h: INT21_2B_KERNEL_QUERY answers CH 2 when set, else 1 (inferred)
	db	0, 1, 1, 0
KD_OPTION_FLAGS	dw	10h	; 27h: kernel option flags from the driver; 10h (bit 4) turns tracing on; 1 (bit 0) makes INT21_PM_HANDLER print each INT 21h call from outside ring 0
KD_CODE_FLAG	db	0	; 29h: copied at start to CODE_FLAG in KERNEL_SELECTORS
KD_EXEC_MODE	db	1	; 2Ah: the default of the exec requests' mode byte (EXEC_FLAGS+1 and the like), 1 when the YO header's flag bit 1 is set
	db	0, 0, 0, 1, 0
KD_REAL_PSP_MODE	db	1	; 30h: when set, a started program is given a real mode PSP from the base (SET_TASK_REAL_PSP) and handles below 5 are closed in DOS too (inferred)
KD_EXEC_EXTRA_SIZE	dw	400h	; 31h: extra memory size allocated for a loaded program (its environment), set from an exec request
	db	0, 0, 0, 40h, 0, 0, 50h, 0, 0, 60h, 0, 0, 70h, 0, 0, 0, 0, 0, 0D0h
KD_FREE_LINEAR	dd	0	; 46h: linear address where the kernel's free memory starts (the driver's PARAM_POOL_NEXT)
KD_KEEP_INT68_GATES	db	0	; 4Ah: when set, INSTALL_INT68_GATES leaves IDT gates 68h to 6Bh as they are
KD_QUERY_WORD	dw	200h	; 4Bh: the word INT21_2B_KERNEL_QUERY answers in BX
	db	0, 0, 40h, 0, 1, 0, 0
KD_DOS_ERROR_RETURN	db	1	; 54h: nonzero to fail an unsupported DOS or BIOS call with carry instead of stopping
	db	0, 1
KD_EXT_MEMORY_BASE	dd	0	; 57h: linear base of the extended memory region given by the driver (its PARAM_POOL_BASE)
KD_EXT_MEMORY_SIZE	dd	0	; 5Bh: size in bytes of that region (PARAM_POOL_SIZE)
	db	40h
KD_KERNEL_OPTIONS	dw	0	; 60h: copied at start to OPTION_WORD in KERNEL_SELECTORS
	db	0, 0, 3Ch, 0
DOS_BUFFER_SEGMENT	dw	0	; 66h: real mode paragraph of the conventional memory block the driver took for the kernel's pool (the driver's LOW_MEM_BLOCK_SEG)
DOS_BUFFER_KB	dw	0	; 68h: size of that block in kilobytes, zero when there is none (LOW_MEM_BLOCK_KB)
LDT_ENTRY_COUNT	dw	1000h	; 6Ah: number of descriptors in a task LDT, the bound when selectors are searched or allocated
	db	21h dup (0)
TRACE_SCREEN_SEL	dw	0	; 8Dh: selector of the screen buffer the trace characters are written to
KD_TRACE_SCREEN_END	dw	0	; 8Fh: the last offset for trace characters (inferred: TRACE_CHAR reads 8Fh after loading DS with the screen selector)
	db	0
	db	5 dup (0)	; 92h: the kernel's own variables
DISPATCH_SAVED_SP	dw	0	; 97h: stack pointer of the request loop, saved before a request runs and restored when it ends
	db	2 dup (0)
DISPATCH_SAVED_SS	dw	0	; 9Bh: stack segment of the request loop
RUNNING_PROGRAM_COUNT	dw	0	; 9Dh: number of programs started and not yet ended
KD_SPARE_GATES	label	byte	; 9Fh: four interrupt gates not referenced by address here (to INT10_VIDEO_HANDLER, INT16_KEYBOARD_HANDLER, stub 6Ah, PORT_IO_INT_HANDLER)
	GATE	<offset INT10_VIDEO_HANDLER>, 20h
	GATE	<offset INT16_KEYBOARD_HANDLER>, 20h
	GATE	<offset INT_STUBS+1A8h>, 100h
	GATE	<offset PORT_IO_INT_HANDLER>, 20h
KD_INT68_GATES	label	byte	; BFh: the gates for INT 68h to 6Bh, which INSTALL_INT68_GATES copies into the IDT (from LOAD_PROGRAM)
	GATE	<offset INT_STUBS+1A0h>, 100h
	GATE	<offset INT_STUBS+1A4h>, 100h
	GATE	<offset INT_STUBS+1A8h>, 100h
	GATE	<offset INT_STUBS+1ACh>, 100h
BIOS_INT_GATES	label	byte	; DFh: seven interrupt gates for vectors 11h to 17h, copied into the IDT when flag bit 4 is set
	GATE	<offset INT_STUBS+44h>, 100h
	GATE	<offset INT_STUBS+48h>, 100h
	GATE	<offset INT_STUBS+4Ch>, 100h
	GATE	<offset INT_STUBS+50h>, 100h
	GATE	<offset INT_STUBS+54h>, 100h
	GATE	<offset INT_STUBS+58h>, 100h
	GATE	<offset INT_STUBS+5Ch>, 100h
INT42_GATE	label	byte	; 117h: interrupt gate for vector 42h, copied into the IDT when flag bits 60h are set
	GATE	<offset INT_STUBS+108h>, 100h
	db	0
PSP_TEMPLATE	db	0CDh, 20h, 0, 0, 0, 9Ah	; 120h: the PSP BUILD_TASK_PSP copies into a new program's PSP: INT 20h, a far call to 20h:PSP_CALL5_ENTRY at 5, and at 26h and 3Fh to 53h short stubs calling INT 21h functions F1h, F2h and CCh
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
MSG_CRLF_1	db	20h, 0Dh, 0Ah, 24h
	db	0Dh dup (0)
MSG_FREE_BYTES	db	'free_bytes called in OS286', 0Dh, 0Ah, 24h
MSG_ZERO_64K	db	'cannot zero more than 64K bytes in mm386 at present$'
MSG_CRLF_2	db	20h, 0Dh, 0Ah, 24h
	db	0Bh dup (0)
MSG_HVID386	db	'hvid386 - INPUT - terminated for test purposes$'
MSG_CRLF_3	db	20h, 0Dh, 0Ah, 24h
	db	0Dh dup (0)
CRITICAL_ERROR_FLAG	db	0	; 14E0h: set when a critical request failed, so the file operation stops
INT21_TABLE	dw	offset INT21_00_4C_TERMINATE	; 00h 14E1h: INT21_DISPATCH's handler for each INT 21h function 00h to 94h (the entry for 94h is INT21_EXT_TABLE's first)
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
INT21_EXT_TABLE	dw	offset INT21_8E_94_E0	; E0h 1609h: the handlers of functions E0h to F6h, the extender's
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
MSG_CRLF_4	db	20h, 0Dh, 0Ah, 24h
	db	7 dup (0)
COMSPEC_NAME	db	'COMSPEC='	; 1660h: the string searched for in the task environment
	db	108h dup (0)
MSG_GP_AT	db	'GP at $'
MSG_EC	db	'EC $'
MSG_CRLF_5	db	20h, 0Dh, 0Ah, 24h
	db	0
MSG_COMMAND	db	'Command $'
MSG_CRLF_6	db	20h, 0Dh, 0Ah, 24h
	db	13h dup (0)
NAME_TABLE	db	1A0h dup (0)	; 17A0h: the table of named 32-bit values: 32 entries of 13 bytes (an in-use byte, the name of up to 8 characters, the value's offset and segment words)
NAME_BUFFER	db	10h dup (0)	; 1940h: where NAME_TABLE_REQUEST copies the caller's name (to 1941h)
EXCEPTION_HANDLERS	db	80h dup (0)	; 1950h: 16 exception handler entries of 8 bytes (offset, unused word, selector, owner TSS), cleared by EXCEPTION_TABLE_INIT, which makes the first 0A3h:802Dh (the iret at 0A86D)
	db	10h dup (0)
MSG_UNKNOWN_ERROR	db	'Unknown error', 0Dh, 0Ah, 24h
MSG_BUGINF	db	'Buginf', 0Dh, 0Ah, 24h
MSG_BUGCHECK	db	'Bugcheck', 0Dh, 0Ah, 24h
MSG_BUGHALT	db	'Bughalt', 0Dh, 0Ah, 24h
BUG_MESSAGES	dw	offset MSG_UNKNOWN_ERROR	; 1A0Eh: the four messages above, printed by BUG_PRINT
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
INT_COMMON:	db	0EAh	; jmp far 100h:INT_STUB_REFLECT	;@02660
	dw	offset INT_STUB_REFLECT, 100h
ISR_STUB_RETURN	equ	2	; after push bp: the INT_STUBS entry's return address, swapped with BX
; INT_STUB_REFLECT: Common tail of the 256 INT_STUBS entries. It turns the stub's return address
; into BX = interrupt number times 4, then jumps far to REFLECT_IRQ_IRET, which reflects the
; interrupt to its real-mode vector (REFLECT_IRQ) and returns with iret.
INT_STUB_REFLECT:	push	bp	;@02665
	mov	bp, sp	;@02666
	xchg	word ptr [bp+ISR_STUB_RETURN], bx	;@02668
	db	81h, 0EBh, 4, 0	; sub bx, 4 with a word immediate (TASM writes 83h)	;@0266B
	pop	bp	;@0266F
	db	0EAh	; jmp far 20h:REFLECT_IRQ_IRET	;@02670
	dw	offset REFLECT_IRQ_IRET, 20h
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@02675
; NAME_TABLE_REQUEST: INT 21h function F6h (INT21_F6, far through selector 100h, BP the REG_FRAME):
; the name at DS:SI (the caller's SI) copied, up to 8 characters, to NAME_BUFFER+1, then by the
; caller's AL: 0 adds the name, 1 sets its value from CX (segment word) and DX (offset word), 2
; returns the value in CX and DX, 3 removes it. Carry in the frame's flags reports failure (and
; any other AL).
NAME_TABLE_REQUEST:	push	es	;@02680
	push	ds	;@02681
	mov	si, word ptr [bp+FR_SI]	;@02682
	mov	ax, 38h	;@02685
	mov	es, ax	;@02688
	mov	di, offset NAME_BUFFER	;@0268A
	lea	di, [di+NE_NAME]	;@0268D
	xor	cx, cx	;@02690
	cld	;@02692
@@1:	lodsb	;@02693
	nop	;@02694
	stosb	;@02695
	inc	cx	;@02696
	cmp	cx, 8	;@02697
	je	@@2	;@0269A
	cmp	al, 0	;@0269C
	jne	@@1	;@0269E
@@2:	push	es	;@026A0
	pop	ds	;@026A1
	mov	si, offset NAME_BUFFER	;@026A2
	lea	si, [si+NE_NAME]	;@026A5
	mov	ax, word ptr [bp+FR_AX]	;@026A8
	cmp	al, 0	;@026AB
	jne	@@3	;@026AD
	call	ADD_NAMED_ENTRY	;@026AF
	jb	@@8	;@026B2
	jmp	@@7	;@026B4
@@3:	cmp	al, 1	;@026B7
	jne	@@4	;@026B9
	mov	ax, word ptr [bp+FR_CX]	;@026BB
	mov	bx, word ptr [bp+FR_DX]	;@026BE
	call	NAME_TABLE_SET_VALUE	;@026C1
	jb	@@8	;@026C4
	jmp	@@7	;@026C6
@@4:	cmp	al, 2	;@026C9
	jne	@@5	;@026CB
	call	GET_NAMED_ENTRY_VALUE	;@026CD
	jb	@@8	;@026D0
	mov	word ptr [bp+FR_CX], ax	;@026D2
	mov	word ptr [bp+FR_DX], bx	;@026D5
	jmp	@@7	;@026D8
@@5:	cmp	al, 3	;@026DB
	jne	@@6	;@026DD
	call	DELETE_NAME_ENTRY	;@026DF
	jb	@@8	;@026E2
	jmp	@@7	;@026E4
@@6:	jmp	@@8	;@026E7
@@7:	and	word ptr [bp+FR_FLAGS], -2	;@026EA
	jmp	@@9	;@026EE
@@8:	or	word ptr [bp+FR_FLAGS], 1	;@026F1
	jmp	short @@9	;@026F5
@@9:	pop	ds	;@026F7
	pop	es	;@026F8
	retf	;@026F9
; NAME_TABLE_PACKET_SERVICE: the name table service for a packet (base request 8,
; BASE_REQ_08_NAME_TABLE, far through selector 100h): the name at DS:SI (the packet's data area;
; DS = ES), PK_FUNCTION 0 adds it, 1 sets its value from PK_CX (segment word) and PK_DX (offset
; word), 2 returns the value in them, 3 removes it; PK_AX gets 0, or 3Ch on failure (a function
; above 3 does nothing and reports 0). (It was named NAMED_SLOT_PACKET_SERVICE.)
NAME_TABLE_PACKET_SERVICE:	push	es	;@026FA
	push	di	;@026FB
	push	ds	;@026FC
	push	si	;@026FD
	push	ax	;@026FE
	push	bx	;@026FF
	push	cx	;@02700
	push	dx	;@02701
	push	es	;@02702
	pop	ds	;@02703
	mov	ax, word ptr es:[di+PK_FUNCTION]	;@02704
	cmp	ax, 0	;@02708
	jne	@@1	;@0270B
	call	ADD_NAMED_ENTRY	;@0270D
	jmp	@@5	;@02710
@@1:	cmp	ax, 1	;@02713
	jne	@@2	;@02716
	mov	ax, word ptr es:[di+PK_CX]	;@02718
	mov	bx, word ptr es:[di+PK_DX]	;@0271C
	call	NAME_TABLE_SET_VALUE	;@02720
	jmp	@@5	;@02723
@@2:	cmp	ax, 2	;@02726
	jne	@@4	;@02729
	call	GET_NAMED_ENTRY_VALUE	;@0272B
	jb	@@3	;@0272E
	mov	word ptr es:[di+PK_CX], ax	;@02730
	mov	word ptr es:[di+PK_DX], bx	;@02734
	clc	;@02738
@@3:	jmp	@@5	;@02739
@@4:	cmp	ax, 3	;@0273C
	jne	@@5	;@0273F
	call	DELETE_NAME_ENTRY	;@02741
@@5:	jae	@@6	;@02744
	mov	word ptr es:[di+PK_AX], 3Ch	;@02746
	jmp	@@7	;@0274C
@@6:	mov	word ptr es:[di+PK_AX], 0	;@0274F
@@7:	pop	dx	;@02755
	pop	cx	;@02756
	pop	bx	;@02757
	pop	ax	;@02758
	pop	si	;@02759
	pop	ds	;@0275A
	pop	di	;@0275B
	pop	es	;@0275C
	retf	;@0275D
; ADD_NAMED_ENTRY: Adds the name at DS:SI (up to 8 bytes) to the 13 byte name table at
; 38h:17A0h. Fails with carry set if the name is already there or no slot is free. Otherwise
; marks a free slot used and copies the name into it.
ADD_NAMED_ENTRY:	push	es	;@0275E
	push	di	;@0275F
	call	FIND_NAME_ENTRY	;@02760
	jb	@@1	;@02763
	stc	;@02765
	jmp	short @@4	;@02766
@@1:	call	FIND_FREE_NAME_SLOT	;@02768
	jb	@@4	;@0276B
	mov	byte ptr es:[di+NE_USED], 1	;@0276D
	lea	di, [di+NE_NAME]	;@02771
	xor	cx, cx	;@02774
	cld	;@02776
@@2:	lodsb	;@02777
	stosb	;@02778
	inc	cx	;@02779
	cmp	cx, 8	;@0277A
	je	@@3	;@0277D
	cmp	al, 0	;@0277F
	jne	@@2	;@02781
@@3:	clc	;@02783
@@4:	pop	di	;@02784
	pop	es	;@02785
	ret	;@02786
; NAME_TABLE_SET_VALUE: Finds the named entry for the name at DS:SI in the 8 character name
; table (38h:17A0h) and stores the far value AX:BX in it (offset BX at +9, segment AX at +0Bh).
; Carry set if the name is not found. Subfunction 1 of the name table service.
NAME_TABLE_SET_VALUE:	push	es	;@02787
	push	di	;@02788
	call	FIND_NAME_ENTRY	;@02789
	jb	@@1	;@0278C
	mov	word ptr es:[di+NE_VALUE_OFF], bx	;@0278E
	mov	word ptr es:[di+NE_VALUE_SEG], ax	;@02792
	clc	;@02796
@@1:	pop	di	;@02797
	pop	es	;@02798
	ret	;@02799
; GET_NAMED_ENTRY_VALUE: Finds the entry named at DS:SI in the name table at 38h:17A0h (via
; FIND_NAME_ENTRY) and returns its stored doubleword: AX from offset 0Bh and BX from offset 9. Carry set
; if the name is not found.
GET_NAMED_ENTRY_VALUE:	push	es	;@0279A
	push	di	;@0279B
	call	FIND_NAME_ENTRY	;@0279C
	jb	@@1	;@0279F
	mov	ax, word ptr es:[di+NE_VALUE_SEG]	;@027A1
	mov	bx, word ptr es:[di+NE_VALUE_OFF]	;@027A5
	clc	;@027A9
@@1:	pop	di	;@027AA
	pop	es	;@027AB
	ret	;@027AC
; DELETE_NAME_ENTRY: Subfunction 3 of the named entry service. Looks up the name at DS:SI in the
; 13 byte entry table at 38h:17A0h and clears the entry's first byte. Carry set if the name is
; not found.
DELETE_NAME_ENTRY:	push	es	;@027AD
	push	di	;@027AE
	call	FIND_NAME_ENTRY	;@027AF
	jb	@@1	;@027B2
	mov	byte ptr es:[di+NE_USED], 0	;@027B4
	clc	;@027B8
@@1:	pop	di	;@027B9
	pop	es	;@027BA
	ret	;@027BB
; FIND_NAME_ENTRY: the name at DS:SI looked up in NAME_TABLE (38h:17A0h, 13-byte entries: an in
; use byte, the name and a dword value): CX = its length with the ending 0, at most 8 (never 0, so
; the test for an empty name at 027DA is never true), compared with each used entry's name; ES:DI
; the entry with carry clear, carry set when none matches. A bug at 027F7: a match is taken from
; CX 0 after repe cmpsb, which is also so when only the last byte differs, so a name matches any
; entry it is a prefix of (and the empty name the first used entry).
FIND_NAME_ENTRY:	push	ax	;@027BC
	push	bx	;@027BD
	push	cx	;@027BE
	push	ds	;@027BF
	push	si	;@027C0
	cld	;@027C1
	mov	ax, 38h	;@027C2
	mov	es, ax	;@027C5
	mov	di, offset NAME_TABLE	;@027C7
	xor	bx, bx	;@027CA
@@1:	inc	bx	;@027CC
	cmp	bx, 8	;@027CD
	je	@@2	;@027D0
	cmp	byte ptr [bx+si-1], 0	;@027D2
	jne	@@1	;@027D6
@@2:	mov	cx, bx	;@027D8
	cmp	cx, 0	;@027DA
	jne	@@3	;@027DD
	stc	;@027DF
	jmp	@@8	;@027E0
@@3:	cmp	di, offset NAME_BUFFER	;@027E3
	jae	@@7	;@027E7
	cmp	byte ptr es:[di+NE_USED], 0	;@027E9
	je	@@6	;@027ED
	push	si	;@027EF
	push	di	;@027F0
	push	cx	;@027F1
	lea	di, [di+NE_NAME]	;@027F2
@@4:	repe	cmpsb	;@027F5
	cmp	cx, 0	;@027F7
	jne	@@5	;@027FA
	clc	;@027FC
	pop	cx	;@027FD
	pop	di	;@027FE
	pop	si	;@027FF
	jmp	@@8	;@02800
@@5:	pop	cx	;@02803
	pop	di	;@02804
	pop	si	;@02805
@@6:	add	di, size NAME_ENTRY	;@02806
	jmp	short @@3	;@02809
@@7:	stc	;@0280B
@@8:	pop	si	;@0280C
	pop	ds	;@0280D
	pop	cx	;@0280E
	pop	bx	;@0280F
	pop	ax	;@02810
	ret	;@02811
; FIND_FREE_NAME_SLOT: Scans the 32 entries of 13 bytes at 38h:17A0h for one whose first byte is
; zero. On success it returns ES:DI pointing at the free entry with CF clear. It sets CF if the
; table is full.
FIND_FREE_NAME_SLOT:	push	ax	;@02812
	push	bx	;@02813
	mov	ax, 38h	;@02814
	mov	es, ax	;@02817
	mov	di, offset NAME_TABLE	;@02819
	xor	bx, bx	;@0281C
@@1:	cmp	bx, 1A0h	;@0281E
	jae	@@2	;@02822
	cmp	byte ptr es:[bx+di], 0	;@02824
	je	@@3	;@02828
	add	bx, size NAME_ENTRY	;@0282A
	jmp	short @@1	;@0282D
@@2:	stc	;@0282F
	jmp	short @@4	;@02830
@@3:	add	di, bx	;@02832
	clc	;@02834
@@4:	pop	bx	;@02835
	pop	ax	;@02836
	ret	;@02837
	db	0, 0, 0, 0, 0, 0, 0, 0	;@02838
KSTUBS	ends

KCODE	segment para public 'CODE'
	assume	cs:KCODE
; start: the kernel's entry: jumps over KERNEL_SELECTORS (the start-up table of segment words and
; selectors) to the start-up code.
start:	jmp	short @@1	;@02840

; KERNEL_SELECTORS: the paragraphs of the kernel's segments, then the selectors the code loads
; through cs: (from +19, at odd offsets).
KERNEL_SELECTORS	db	90h, 90h	;@02842
	dw	KIDT
	dw	KDATA
	dw	KSTUBS
	dw	KCODE
	dw	KCODE
	dw	KBSS
	dw	offset KERNEL_REENTRY	; +14: the kernel's re-entry offset (34C6h), which the driver copies to COMM_KERNEL_ENTRY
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
@@1:	cli	;@02865
	xor	sp, sp	;@02866
	mov	ss, word ptr cs:SEL_KERNEL_STACK	;@02868
	mov	sp, 100h	;@0286D
	xor	si, si	;@02870
	xor	di, di	;@02872
	xor	cx, cx	;@02874
	mov	ds, word ptr cs:SEL_COMM_AREA	;@02876
	mov	si, 58h	;@0287B
	mov	es, word ptr cs:SEL_KERNEL_DATA	;@0287E
	mov	di, 0	;@02883
	mov	cx, 92h	;@02886
	call	COPY_BYTES	;@02889
	mov	byte ptr ds:[COMM_PROTECTED_READY], 0	;@0288C
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@02891
	mov	al, byte ptr es:[KD_CODE_FLAG]	;@02896
	mov	byte ptr ds:[CODE_FLAG], al	;@0289A
	mov	ax, word ptr es:[KD_KERNEL_OPTIONS]	;@0289D
	mov	word ptr ds:[OPTION_WORD], ax	;@028A1
	mov	es, word ptr cs:SEL_COMM_AREA	;@028A4
	call	COMM_AREA_INIT	;@028A9
	mov	word ptr es:[COMM_GDT_ALIAS_SEL], 8	;@028AC
	mov	word ptr es:[COMM_AREA_SEL], 28h	;@028B3
	mov	ax, offset CALLBACK_RETURN	;@028BA
	mov	ds, word ptr cs:SEL_GDT_ALIAS	;@028BD
	mov	si, 0A8h	;@028C2
	mov	word ptr [si+G_OFFSET], ax	;@028C5
	mov	byte ptr [si+G_COUNT], 1	;@028C7
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@028CB
	test	word ptr ds:[KD_MACHINE_FLAGS], 4	;@028D0
	je	@@2	;@028D6
	push	ds	;@028D8
	push	es	;@028D9
	mov	cx, 1Ch	;@028DA
	nosmart
	lea	si, ds:[BIOS_INT_GATES]	;@028DD
	smart
	mov	di, 88h	;@028E1
	mov	es, word ptr cs:SEL_IDT_ALIAS	;@028E4
	cld	;@028E9
	rep movsw	;@028EA
	pop	es	;@028EC
	pop	ds	;@028ED
@@2:	test	word ptr ds:[KD_MACHINE_FLAGS], 60h	;@028EE
	je	@@3	;@028F4
	push	ds	;@028F6
	push	es	;@028F7
	mov	cx, 4	;@028F8
	nosmart
	lea	si, ds:[INT42_GATE]	;@028FB
	smart
	mov	di, 210h	;@028FF
	mov	es, word ptr cs:SEL_IDT_ALIAS	;@02902
	cld	;@02907
	rep movsw	;@02908
	pop	es	;@0290A
	pop	ds	;@0290B
@@3:	call	SET_DRIVER_JUMP	;@0290C
	call	SWITCH_TO_DRIVER	;@0290F
	cli	;@02912
	mov	byte ptr es:[COMM_TSS386], 0	;@02913
	call	ADD_EXT_MEMORY_REGION	;@02919
	call	DETECT_FPU	;@0291C
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@0291F
	call	ADD_DOS_BLOCK_REGION	;@02924
	call	ALLOC_TSS	;@02927
	jae	@@5	;@0292A
	push	0	;@0292C
	push	3Dh	;@0292E
	call	SEND_TRACE	;@02930
	add	sp, 4	;@02933
	call	TRACE_ENABLED	;@02936
	jb	@@4	;@02939
	push	0	;@0293B
	push	53h	;@0293D
	call	SEND_TRACE	;@0293F
	add	sp, 4	;@02942
	jmp	ABORT_TO_KERNEL	;@02945
@@4:	int	3	;@02948
@@5:	ltr	ax	;@02949
	mov	byte ptr es:[COMM_PROTECTED_READY], 1	;@0294C
	mov	word ptr es:[COMM_KERNEL_TSS], ax	;@02952
	mov	word ptr es:[COMM_CLIENT_TSS], ax	;@02956
	call	TASK_STACK	;@0295A
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@0295D
	mov	word ptr ds:[DISPATCH_SAVED_SP], sp	;@02962
	mov	word ptr ds:[DISPATCH_SAVED_SS], ss	;@02966
	jmp	KERNEL_MAIN_LOOP	;@0296A

; INSTALL_INT68_GATES: the four gates at SI in the kernel data (KD_INT68_GATES, from 04782) copied
; into the IDT for INT 68h to 6Bh (16 words at 340h through the IDT alias), unless
; KD_KEEP_INT68_GATES is set. (It was named SAVE_REGISTER_BLOCK.)
INSTALL_INT68_GATES:	push	ds	;@0296D
	push	es	;@0296E
	push	di	;@0296F
	push	cx	;@02970
	mov	cx, 10h	;@02971
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@02974
	cmp	byte ptr ds:[KD_KEEP_INT68_GATES], 0	;@02979
	jne	@@1	;@0297E
	mov	di, 340h	;@02980
	mov	es, word ptr cs:SEL_IDT_ALIAS	;@02983
	cld	;@02988
	rep movsw	;@02989
@@1:	pop	cx	;@0298B
	pop	di	;@0298C
	pop	es	;@0298D
	pop	ds	;@0298E
	ret	;@0298F

; The memory regions: MEM_REGION_TABLE holds each region's linear base (a dword each, a zero
; entry ends the list), FREE_HINT where the next allocation starts looking; then the join
; lock count and COMPACT_ALLOWED. RG_LO and RG_HI are an entry's low and high words, RG_NEXT the
; next entry.
RG_LO	equ	0
RG_HI	equ	2
RG_NEXT	equ	4
MEM_REGION_TABLE	dd	4 dup (0)	; 150h	;@02990
FREE_HINT	dd	0	; 160h: the linear address of the last split free block
JOIN_LOCK_COUNT	db	0	; 164h: while nonzero FREE_LINEAR does not join free blocks; when JOIN_LOCK lowers it to zero they are joined (JOIN_FREE_BLOCKS)
COMPACT_ALLOWED	dw	1	; 165h: nonzero lets ALLOCATE_LINEAR compact memory (COMPACT_IF_ALLOWED); 0 while a child runs (SET_COMPACT_ALLOWED)

; INT21_E5: INT 21h function E5h (from INT21_EXT_TABLE), by AL: 0 the order of the first two
; memory regions (SET_REGION_ORDER), 1 the linear memory compacted (COMPACT_MEMORY), 2 a data
; selector for the task's LDT (ALIAS_TASK_LDT), 3 that and one for its SEG_INFO table
; (ALIAS_TASK_TABLES); FR_AX gets 0 (AL 0, 1), the LDT alias (2, 3) or 101h for any other AL. (It
; was named SUBFUNCTION_DISPATCH.)
INT21_E5:	mov	ax, word ptr [bp+FR_AX]	;@029A7
	cmp	al, 0	;@029AA
	jne	@@1	;@029AC
	call	SET_REGION_ORDER	;@029AE
	mov	ax, 0	;@029B1
	jmp	@@5	;@029B4
@@1:	cmp	al, 1	;@029B7
	jne	@@2	;@029B9
	call	COMPACT_MEMORY	;@029BB
	mov	ax, 0	;@029BE
	jmp	@@5	;@029C1
@@2:	cmp	al, 2	;@029C4
	jne	@@3	;@029C6
	call	ALIAS_TASK_LDT	;@029C8
	jmp	@@5	;@029CB
@@3:	cmp	al, 3	;@029CE
	jne	@@4	;@029D0
	call	ALIAS_TASK_TABLES	;@029D2
	jmp	@@5	;@029D5
@@4:	mov	ax, 101h	;@029D8
@@5:	mov	word ptr [bp+FR_AX], ax	;@029DB
	ret	;@029DE

; SET_COMPACT_ALLOWED: COMPACT_ALLOWED (1 at start) exchanged with AX; INT21_4B_RUN_CHILD sets it
; to 0 while a child runs, so that ALLOCATE_LINEAR does not compact memory meanwhile. (It was
; named SET_CURRENT_TASK.)
SET_COMPACT_ALLOWED:	push	ds	;@029DF
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@029E0
	xchg	word ptr ds:[COMPACT_ALLOWED], ax	;@029E5
	pop	ds	;@029E9
	ret	;@029EA

; ADD_MEMORY_REGION: the linear memory at AX:BX, CX:DX bytes, added to the pool as a region: its
; base put in MEM_REGION_TABLE (in the zero entry that ends it, or in place of the last entry,
; which moves up one), and a free block header written at it through the window (MEMBLK_SIZE
; CX:DX less 10h, signature 53h, owner 0). (It was named FIND_MEMORY_BLOCK.)
ADD_MEMORY_REGION:	push	ax	;@029EB
	push	bx	;@029EC
	push	cx	;@029ED
	push	dx	;@029EE
	push	si	;@029EF
	push	ds	;@029F0
	push	cx	;@029F1
	push	dx	;@029F2
	push	ax	;@029F3
	push	bx	;@029F4
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@029F5
	nosmart
	lea	si, ds:[MEM_REGION_TABLE]	;@029FA
	smart
@@1:	mov	bx, word ptr [si]	;@029FE
	mov	ax, word ptr [si+RG_HI]	;@02A00
	or	ax, bx	;@02A03
	je	@@2	;@02A05
	add	si, 4	;@02A07
	jmp	@@1	;@02A0A
@@2:	cmp	si, offset MEM_REGION_TABLE	;@02A0C
	je	@@3	;@02A10
	sub	si, 4	;@02A12
	mov	bx, word ptr [si]	;@02A15
	mov	ax, word ptr [si+RG_HI]	;@02A17
	mov	word ptr [si+RG_NEXT+RG_LO], bx	;@02A1A
	mov	word ptr [si+RG_NEXT+RG_HI], ax	;@02A1D
@@3:	pop	bx	;@02A20
	pop	ax	;@02A21
	mov	word ptr [si], bx	;@02A22
	mov	word ptr [si+RG_HI], ax	;@02A24
	call	SET_WINDOW_BASE	;@02A27
	mov	ds, word ptr cs:SEL_WINDOW	;@02A2A
	pop	bx	;@02A2F
	pop	ax	;@02A30
	sub	bx, 10h	;@02A31
	sbb	ax, 0	;@02A34
	mov	word ptr ds:[MEMBLK_SIZE], bx	;@02A37
	mov	word ptr ds:[MEMBLK_SIZE+2], ax	;@02A3B
	mov	byte ptr ds:[MEMBLK_SIGNATURE], 53h	;@02A3E
	mov	word ptr ds:[MEMBLK_OWNER], 0	;@02A43
	pop	ds	;@02A49
	pop	si	;@02A4A
	pop	dx	;@02A4B
	pop	cx	;@02A4C
	pop	bx	;@02A4D
	pop	ax	;@02A4E
	ret	;@02A4F

GEA_LARGEST	equ	-4	; the largest free block size found so far (dword), returned in AX:BX
; LARGEST_FREE_BLOCK: AX:BX = the size of the largest free block of linear memory: every region
; of MEM_REGION_TABLE walked block by block through the memory window (GDT entry 30h, whose base
; is put back at the end), the free blocks' (MEMBLK_OWNER 0) MEMBLK_SIZE compared. (It was named
; GDT_ENTRY_ADDRESS from its first read, the window's base.)
LARGEST_FREE_BLOCK:	push	cx	;@02A50
	push	di	;@02A51
	push	si	;@02A52
	push	ds	;@02A53
	push	bp	;@02A54
	mov	bp, sp	;@02A55
	sub	sp, 4	;@02A57
	mov	ds, word ptr cs:SEL_GDT_ALIAS	;@02A5A
	mov	bx, word ptr ds:[GDT_WINDOW_BASE_LO]	;@02A5F
	mov	al, byte ptr ds:[GDT_WINDOW_BASE_MID]	;@02A63
	mov	ah, byte ptr ds:[GDT_WINDOW_BASE_HI]	;@02A66
	push	ax	;@02A6A
	push	bx	;@02A6B
	xor	ax, ax	;@02A6C
	mov	word ptr [bp+GEA_LARGEST], ax	;@02A6E
	mov	word ptr [bp+GEA_LARGEST+2], ax	;@02A71
	nosmart
	lea	si, ds:[MEM_REGION_TABLE]	;@02A74
	smart
@@1:	mov	bx, word ptr cs:[si]	;@02A78
	mov	ax, word ptr cs:[si+RG_HI]	;@02A7B
	mov	cx, ax	;@02A7F
	or	cx, bx	;@02A81
	jne	@@2	;@02A83
	jmp	@@8	;@02A85
@@2:	push	ax	;@02A88
	push	bx	;@02A89
	call	SET_WINDOW_BASE	;@02A8A
	mov	ds, word ptr cs:SEL_WINDOW	;@02A8D
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 52h	;@02A92
	je	@@3	;@02A97
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h	;@02A99
	je	@@3	;@02A9E
	jmp	MEMORY_TABLE_ERROR	;@02AA0
@@3:	cmp	word ptr ds:[MEMBLK_OWNER], 0	;@02AA3
	jne	@@6	;@02AA8
	mov	bx, word ptr ds:[MEMBLK_SIZE]	;@02AAA
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]	;@02AAE
	cmp	ax, word ptr [bp+GEA_LARGEST+2]	;@02AB1
	jne	@@4	;@02AB4
	cmp	bx, word ptr [bp+GEA_LARGEST]	;@02AB6
@@4:	jae	@@5	;@02AB9
	mov	bx, word ptr [bp+GEA_LARGEST]	;@02ABB
	mov	ax, word ptr [bp+GEA_LARGEST+2]	;@02ABE
@@5:	mov	word ptr [bp+GEA_LARGEST], bx	;@02AC1
	mov	word ptr [bp+GEA_LARGEST+2], ax	;@02AC4
@@6:	pop	bx	;@02AC7
	pop	ax	;@02AC8
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h	;@02AC9
	je	@@7	;@02ACE
	add	bx, word ptr ds:[MEMBLK_SIZE]	;@02AD0
	adc	ax, word ptr ds:[MEMBLK_SIZE+2]	;@02AD4
	add	bx, 10h	;@02AD8
	adc	ax, 0	;@02ADB
	jmp	@@2	;@02ADE
@@7:	add	si, 4	;@02AE0
	jmp	@@1	;@02AE3
@@8:	pop	bx	;@02AE5
	pop	ax	;@02AE6
	mov	ds, word ptr cs:SEL_GDT_ALIAS	;@02AE7
	mov	word ptr ds:[GDT_WINDOW_BASE_LO], bx	;@02AEC
	mov	byte ptr ds:[GDT_WINDOW_BASE_MID], al	;@02AF0
	mov	byte ptr ds:[GDT_WINDOW_BASE_HI], ah	;@02AF3
	mov	bx, word ptr [bp+GEA_LARGEST]	;@02AF7
	mov	ax, word ptr [bp+GEA_LARGEST+2]	;@02AFA
	mov	sp, bp	;@02AFD
	pop	bp	;@02AFF
	pop	ds	;@02B00
	pop	si	;@02B01
	pop	di	;@02B02
	pop	cx	;@02B03
	ret	;@02B04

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
ALLOCATE_LINEAR:	push	ds	;@02B05
	push	es	;@02B06
	push	cx	;@02B07
	push	dx	;@02B08
	push	di	;@02B09
	push	si	;@02B0A
	push	bp	;@02B0B
	mov	bp, sp	;@02B0C
	sub	sp, 0Ch	;@02B0E
	mov	word ptr [bp+ALN_TABLE_INIT_TRIED], 0	;@02B11
	mov	word ptr [bp+ALN_COMPACT_TRIED], 0	;@02B16
	mov	word ptr [bp+ALN_SIZE], bx	;@02B1B
	mov	word ptr [bp+ALN_SIZE+2], ax	;@02B1E
	mov	ds, word ptr cs:SEL_GDT_ALIAS	;@02B21
	mov	bx, word ptr ds:[GDT_WINDOW_BASE_LO]	;@02B26
	mov	al, byte ptr ds:[GDT_WINDOW_BASE_MID]	;@02B2A
	mov	ah, byte ptr ds:[GDT_WINDOW_BASE_HI]	;@02B2D
	mov	word ptr [bp+ALN_WINDOW], bx	;@02B31
	mov	word ptr [bp+ALN_WINDOW+2], ax	;@02B34
	mov	bx, word ptr cs:FREE_HINT	;@02B37
	mov	ax, word ptr cs:FREE_HINT+2	;@02B3C
	mov	cx, ax	;@02B40
	or	cx, bx	;@02B42
	je	@@2	;@02B44
	call	SET_WINDOW_BASE	;@02B46
	mov	ds, word ptr cs:SEL_WINDOW	;@02B49
	xor	ax, ax	;@02B4E
	xor	bx, bx	;@02B50
	push	ds	;@02B52
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@02B53
	mov	word ptr ds:[FREE_HINT], bx	;@02B58
	mov	word ptr ds:[FREE_HINT+2], ax	;@02B5C
	pop	ds	;@02B5F
	mov	bx, word ptr ds:[MEMBLK_SIZE]	;@02B60
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]	;@02B64
	cmp	ax, word ptr [bp+ALN_SIZE+2]	;@02B67
	jne	@@1	;@02B6A
	cmp	bx, word ptr [bp+ALN_SIZE]	;@02B6C
@@1:	jb	@@2	;@02B6F
	jmp	@@13	;@02B71
@@2:	nosmart	;@02B74
	lea	si, ds:[MEM_REGION_TABLE]
	smart
@@3:	mov	bx, word ptr cs:[si]	;@02B78
	mov	ax, word ptr cs:[si+RG_HI]	;@02B7B
	mov	cx, ax	;@02B7F
	or	cx, bx	;@02B81
	jne	@@4	;@02B83
	jmp	@@9	;@02B85
@@4:	push	ax	;@02B88
	push	bx	;@02B89
	call	SET_WINDOW_BASE	;@02B8A
	mov	ds, word ptr cs:SEL_WINDOW	;@02B8D
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 52h	;@02B92
	je	@@5	;@02B97
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h	;@02B99
	je	@@5	;@02B9E
	jmp	MEMORY_TABLE_ERROR	;@02BA0
@@5:	cmp	word ptr ds:[MEMBLK_OWNER], 0	;@02BA3
	jne	@@7	;@02BA8
	mov	bx, word ptr ds:[MEMBLK_SIZE]	;@02BAA
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]	;@02BAE
	cmp	ax, word ptr [bp+ALN_SIZE+2]	;@02BB1
	jne	@@6	;@02BB4
	cmp	bx, word ptr [bp+ALN_SIZE]	;@02BB6
@@6:	jae	@@12	;@02BB9
@@7:	pop	bx	;@02BBB
	pop	ax	;@02BBC
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h	;@02BBD
	je	@@8	;@02BC2
	add	bx, word ptr ds:[MEMBLK_SIZE]	;@02BC4
	adc	ax, word ptr ds:[MEMBLK_SIZE+2]	;@02BC8
	add	bx, 10h	;@02BCC
	adc	ax, 0	;@02BCF
	jmp	@@4	;@02BD2
@@8:	add	si, 4	;@02BD4
	jmp	@@3	;@02BD7
@@9:	mov	ax, word ptr [bp+ALN_TABLE_INIT_TRIED]	;@02BD9
	cmp	ax, 0	;@02BDC
	jne	@@10	;@02BDF
	call	JOIN_FREE_BLOCKS	;@02BE1
	mov	word ptr [bp+ALN_TABLE_INIT_TRIED], 1	;@02BE4
	jmp	@@2	;@02BE9
@@10:	mov	ax, word ptr [bp+ALN_COMPACT_TRIED]	;@02BEB
	cmp	ax, 0	;@02BEE
	jne	@@11	;@02BF1
	call	COMPACT_IF_ALLOWED	;@02BF3
	mov	word ptr [bp+ALN_COMPACT_TRIED], 1	;@02BF6
	jmp	@@2	;@02BFB
@@11:	xor	ax, ax	;@02BFE
	mov	bx, ax	;@02C00
	stc	;@02C02
	jmp	short @@14	;@02C03
@@12:	pop	bx	;@02C05
	pop	ax	;@02C06
@@13:	mov	bx, word ptr [bp+ALN_SIZE]	;@02C07
	mov	ax, word ptr [bp+ALN_SIZE+2]	;@02C0A
	call	@@15	;@02C0D
	clc	;@02C10
@@14:	push	ax	;@02C11
	push	bx	;@02C12
	mov	ds, word ptr cs:SEL_GDT_ALIAS	;@02C13
	mov	bx, word ptr [bp+ALN_WINDOW]	;@02C18
	mov	ax, word ptr [bp+ALN_WINDOW+2]	;@02C1B
	mov	word ptr ds:[GDT_WINDOW_BASE_LO], bx	;@02C1E
	mov	byte ptr ds:[GDT_WINDOW_BASE_MID], al	;@02C22
	mov	byte ptr ds:[GDT_WINDOW_BASE_HI], ah	;@02C25
	pop	bx	;@02C29
	pop	ax	;@02C2A
	mov	sp, bp	;@02C2B
	pop	bp	;@02C2D
	pop	si	;@02C2E
	pop	di	;@02C2F
	pop	dx	;@02C30
	pop	cx	;@02C31
	pop	es	;@02C32
	pop	ds	;@02C33
	ret	;@02C34
@@15:	push	es	;@02C35
	push	cx	;@02C36
	push	dx	;@02C37
	push	si	;@02C38
	call	SPLIT_MEMORY_BLOCK	;@02C39
	mov	es, word ptr cs:SEL_COMM_AREA	;@02C3C
	cmp	byte ptr es:[COMM_PROTECTED_READY], 0	;@02C41
	jne	@@16	;@02C47
	mov	ax, 0FFFFh	;@02C49
	jmp	@@17	;@02C4C
@@16:	str	ax	;@02C4F
@@17:	mov	word ptr ds:[MEMBLK_OWNER], ax	;@02C52
	mov	cx, ds	;@02C55
	call	DESCRIPTOR_ADDRESS	;@02C57
	mov	bx, word ptr [si+D_BASE_LO]	;@02C5A
	mov	al, byte ptr [si+D_BASE_MID]	;@02C5D
	mov	ah, byte ptr [si+D_BASE_HI]	;@02C60
	add	bx, 10h	;@02C63
	adc	ax, 0	;@02C66
	pop	si	;@02C69
	pop	dx	;@02C6A
	pop	cx	;@02C6B
	pop	es	;@02C6C
	ret	;@02C6D

CDB_SIZE	equ	-4	; the size the block keeps (dword, AX:BX on entry)
CDB_REST	equ	-8	; the size of the free block split off after it, header excluded (dword)
; SPLIT_MEMORY_BLOCK: the block whose header is at DS:0 cut to AX:BX bytes: unless the size is
; already that or the rest would be 10h bytes or less, the rest becomes a free block after it (it
; takes the old signature, the kept block gets 'R'), and FREE_HINT points at the new free block.
; (It was named CHECK_DESCRIPTOR_BASE.)
SPLIT_MEMORY_BLOCK:	push	ax	;@02C6E
	push	bx	;@02C6F
	push	si	;@02C70
	push	bp	;@02C71
	mov	bp, sp	;@02C72
	sub	sp, 8	;@02C74
	mov	word ptr [bp+CDB_SIZE], bx	;@02C77
	mov	word ptr [bp+CDB_SIZE+2], ax	;@02C7A
	cmp	ax, word ptr ds:[MEMBLK_SIZE+2]	;@02C7D
	jne	@@1	;@02C81
	cmp	bx, word ptr ds:[MEMBLK_SIZE]	;@02C83
@@1:	jne	@@2	;@02C87
	jmp	@@4	;@02C89
@@2:	mov	bx, word ptr ds:[MEMBLK_SIZE]	;@02C8C
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]	;@02C90
	sub	bx, word ptr [bp+CDB_SIZE]	;@02C93
	sbb	ax, word ptr [bp+CDB_SIZE+2]	;@02C96
	sub	bx, 10h	;@02C99
	sbb	ax, 0	;@02C9C
	mov	word ptr [bp+CDB_REST], bx	;@02C9F
	mov	word ptr [bp+CDB_REST+2], ax	;@02CA2
	cmp	ax, 0	;@02CA5
	jne	@@3	;@02CA8
	cmp	bx, 10h	;@02CAA
	ja	@@3	;@02CAD
	jmp	@@4	;@02CAF
@@3:	push	ds	;@02CB2
	mov	cx, ds	;@02CB3
	call	DESCRIPTOR_ADDRESS	;@02CB5
	mov	bx, word ptr [si+D_BASE_LO]	;@02CB8
	mov	al, byte ptr [si+D_BASE_MID]	;@02CBB
	mov	ah, byte ptr [si+D_BASE_HI]	;@02CBE
	pop	ds	;@02CC1
	push	ax	;@02CC2
	push	bx	;@02CC3
	mov	bx, word ptr [bp+CDB_SIZE]	;@02CC4
	mov	ax, word ptr [bp+CDB_SIZE+2]	;@02CC7
	mov	word ptr ds:[MEMBLK_SIZE], bx	;@02CCA
	mov	word ptr ds:[MEMBLK_SIZE+2], ax	;@02CCE
	mov	al, 52h	;@02CD1
	xchg	byte ptr ds:[MEMBLK_SIGNATURE], al	;@02CD3
	push	ax	;@02CD7
	mov	bx, word ptr [bp+CDB_SIZE]	;@02CD8
	mov	ax, word ptr [bp+CDB_SIZE+2]	;@02CDB
	add	bx, 10h	;@02CDE
	adc	ax, 0	;@02CE1
	call	ADVANCE_WINDOW	;@02CE4
	mov	ds, word ptr cs:SEL_WINDOW	;@02CE7
	mov	word ptr ds:[MEMBLK_OWNER], 0	;@02CEC
	mov	bx, word ptr [bp+CDB_REST]	;@02CF2
	mov	ax, word ptr [bp+CDB_REST+2]	;@02CF5
	mov	word ptr ds:[MEMBLK_SIZE], bx	;@02CF8
	mov	word ptr ds:[MEMBLK_SIZE+2], ax	;@02CFC
	pop	ax	;@02CFF
	mov	byte ptr ds:[MEMBLK_SIGNATURE], al	;@02D00
	push	ds	;@02D03
	mov	cx, ds	;@02D04
	call	DESCRIPTOR_ADDRESS	;@02D06
	mov	bx, word ptr [si+D_BASE_LO]	;@02D09
	mov	al, byte ptr [si+D_BASE_MID]	;@02D0C
	mov	ah, byte ptr [si+D_BASE_HI]	;@02D0F
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@02D12
	mov	word ptr ds:[FREE_HINT], bx	;@02D17
	mov	word ptr ds:[FREE_HINT+2], ax	;@02D1B
	pop	ds	;@02D1E
	pop	bx	;@02D1F
	pop	ax	;@02D20
	call	SET_WINDOW_BASE	;@02D21
	mov	ds, word ptr cs:SEL_WINDOW	;@02D24
@@4:	mov	sp, bp	;@02D29
	pop	bp	;@02D2B
	pop	si	;@02D2C
	pop	bx	;@02D2D
	pop	ax	;@02D2E
	ret	;@02D2F

; JOIN_LOCK: JOIN_LOCK_COUNT raised (AX 0) or lowered (AX nonzero); when it is 0 after that, the
; free blocks are joined (JOIN_FREE_BLOCKS). While it is nonzero FREE_LINEAR does not join.
; DESTROY_TASK holds it around freeing a task's memory. (It was named PAGING_LOCK.)
JOIN_LOCK:	push	bx	;@02D30
	push	ds	;@02D31
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@02D32
	mov	bl, byte ptr ds:[JOIN_LOCK_COUNT]	;@02D37
	cmp	ax, 0	;@02D3B
	jne	@@1	;@02D3E
	inc	bl	;@02D40
	jmp	@@2	;@02D42
@@1:	dec	bl	;@02D45
@@2:	mov	byte ptr ds:[JOIN_LOCK_COUNT], bl	;@02D47
	cmp	bl, 0	;@02D4B
	jne	@@3	;@02D4E
	call	JOIN_FREE_BLOCKS	;@02D50
@@3:	pop	ds	;@02D53
	pop	bx	;@02D54
	ret	;@02D55

; FREE_LINEAR: linear memory at AX:BX given back.
FREE_LINEAR:	push	ds	;@02D56
	sub	bx, 10h	;@02D57
	sbb	ax, 0	;@02D5A
	call	SET_WINDOW_BASE	;@02D5D
	mov	ds, word ptr cs:SEL_WINDOW	;@02D60
	cmp	word ptr ds:[MEMBLK_OWNER], 0	;@02D65
	jne	@@2	;@02D6A
	push	0	;@02D6C
	push	56h	;@02D6E
	call	SEND_TRACE	;@02D70
	add	sp, 4	;@02D73
	call	TRACE_ENABLED	;@02D76
	jb	@@1	;@02D79
	push	0	;@02D7B
	push	53h	;@02D7D
	call	SEND_TRACE	;@02D7F
	add	sp, 4	;@02D82
	jmp	ABORT_TO_KERNEL	;@02D85
@@1:	int	3	;@02D88
@@2:	mov	word ptr ds:[MEMBLK_OWNER], 0	;@02D89
	cmp	byte ptr cs:JOIN_LOCK_COUNT, 0	;@02D8F
	jne	@@3	;@02D95
	call	JOIN_FREE_BLOCKS	;@02D97
@@3:	pop	ds	;@02D9A
	ret	;@02D9B

CSO_BASE	equ	-4	; the linear address of this block's header (dword)
CSO_NEXT_SIG	equ	-6	; byte: the signature of the free block after it, which the joined block takes
; JOIN_NEXT_FREE_BLOCK: the block whose header is at DS:0 joined with the block after it when that
; one is free (MEMBLK_OWNER 0): the sizes added, the next block's signature taken, carry set (CX
; destroyed); carry clear with CX 0 when DS's block is a region's last ('S') or the next block is
; in use; in the latter case the window is left on the next block (the code at 02E3F that would
; put it back is not reached), so callers set the window again. (It was named
; CHECK_SEGMENT_OWNER.)
JOIN_NEXT_FREE_BLOCK:	push	ax	;@02D9C
	push	bx	;@02D9D
	push	dx	;@02D9E
	push	si	;@02D9F
	push	es	;@02DA0
	push	bp	;@02DA1
	mov	bp, sp	;@02DA2
	sub	sp, 6	;@02DA4
	xor	cx, cx	;@02DA7
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h	;@02DA9
	jne	@@1	;@02DAE
	jmp	@@4	;@02DB0
@@1:	push	ds	;@02DB3
	mov	cx, ds	;@02DB4
	call	DESCRIPTOR_ADDRESS	;@02DB6
	mov	bx, word ptr [si+D_BASE_LO]	;@02DB9
	mov	al, byte ptr [si+D_BASE_MID]	;@02DBC
	mov	ah, byte ptr [si+D_BASE_HI]	;@02DBF
	mov	word ptr [bp+CSO_BASE], bx	;@02DC2
	mov	word ptr [bp+CSO_BASE+2], ax	;@02DC5
	pop	ds	;@02DC8
	mov	bx, word ptr ds:[MEMBLK_SIZE]	;@02DC9
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]	;@02DCD
	add	bx, 10h	;@02DD0
	adc	ax, 0	;@02DD3
	call	ADVANCE_WINDOW	;@02DD6
	mov	es, word ptr cs:SEL_WINDOW	;@02DD9
	mov	dl, byte ptr es:[MEMBLK_SIGNATURE]	;@02DDE
	cmp	dl, 52h	;@02DE3
	je	@@2	;@02DE6
	cmp	dl, 53h	;@02DE8
	je	@@2	;@02DEB
	jmp	MEMORY_TABLE_ERROR	;@02DED
@@2:	cmp	word ptr es:[MEMBLK_OWNER], 0	;@02DF0
	jne	@@3	;@02DF6
	mov	bx, word ptr es:[MEMBLK_SIZE]	;@02DF8
	mov	ax, word ptr es:[MEMBLK_SIZE+2]	;@02DFD
	add	bx, 10h	;@02E01
	adc	ax, 0	;@02E04
	push	ax	;@02E07
	push	bx	;@02E08
	mov	al, byte ptr es:[MEMBLK_SIGNATURE]	;@02E09
	mov	byte ptr [bp+CSO_NEXT_SIG], al	;@02E0D
	mov	bx, word ptr [bp+CSO_BASE]	;@02E10
	mov	ax, word ptr [bp+CSO_BASE+2]	;@02E13
	call	SET_WINDOW_BASE	;@02E16
	mov	ds, word ptr cs:SEL_WINDOW	;@02E19
	mov	bx, word ptr ds:[MEMBLK_SIZE]	;@02E1E
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]	;@02E22
	pop	dx	;@02E25
	pop	cx	;@02E26
	add	bx, dx	;@02E27
	adc	ax, cx	;@02E29
	mov	word ptr ds:[MEMBLK_SIZE], bx	;@02E2B
	mov	word ptr ds:[MEMBLK_SIZE+2], ax	;@02E2F
	mov	al, byte ptr [bp+CSO_NEXT_SIG]	;@02E32
	mov	byte ptr ds:[MEMBLK_SIGNATURE], al	;@02E35
	stc	;@02E38
	jmp	@@5	;@02E39
@@3:	jmp	@@4	;@02E3C
	mov	bx, word ptr [bp+CSO_BASE]	;@02E3F
	mov	ax, word ptr [bp+CSO_BASE+2]	;@02E42
	call	SET_WINDOW_BASE	;@02E45
@@4:	clc	;@02E48
@@5:	mov	sp, bp	;@02E49
	pop	bp	;@02E4B
	pop	es	;@02E4C
	pop	si	;@02E4D
	pop	dx	;@02E4E
	pop	bx	;@02E4F
	pop	ax	;@02E50
	ret	;@02E51

; JOIN_FREE_BLOCKS: FREE_HINT cleared, then every region of MEM_REGION_TABLE walked block by
; block, each free block joined with the free blocks after it (JOIN_NEXT_FREE_BLOCK); a bad
; signature goes to MEMORY_TABLE_ERROR. JOIN_LOCK runs it when the lock count falls to 0.
; (It was named MEMORY_TABLE_INIT.)
JOIN_FREE_BLOCKS:	push	ds	;@02E52
	push	ax	;@02E53
	push	cx	;@02E54
	push	dx	;@02E55
	push	di	;@02E56
	push	si	;@02E57
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@02E58
	xor	ax, ax	;@02E5D
	mov	bx, ax	;@02E5F
	mov	word ptr ds:[FREE_HINT], bx	;@02E61
	mov	word ptr ds:[FREE_HINT+2], ax	;@02E65
	nosmart
	lea	si, ds:[MEM_REGION_TABLE]	;@02E68
	smart
@@1:	mov	bx, word ptr cs:[si]	;@02E6C
	mov	ax, word ptr cs:[si+RG_HI]	;@02E6F
	mov	cx, ax	;@02E73
	or	cx, bx	;@02E75
	jne	@@2	;@02E77
	jmp	@@7	;@02E79
@@2:	push	ax	;@02E7C
	push	bx	;@02E7D
	call	SET_WINDOW_BASE	;@02E7E
	mov	ds, word ptr cs:SEL_WINDOW	;@02E81
	mov	dl, byte ptr ds:[MEMBLK_SIGNATURE]	;@02E86
	cmp	dl, 52h	;@02E8A
	je	@@3	;@02E8D
	cmp	dl, 53h	;@02E8F
	je	@@3	;@02E92
	jmp	MEMORY_TABLE_ERROR	;@02E94
@@3:	cmp	word ptr ds:[MEMBLK_OWNER], 0	;@02E97
	jne	@@5	;@02E9C
@@4:	call	JOIN_NEXT_FREE_BLOCK	;@02E9E
	jb	@@4	;@02EA1
@@5:	pop	bx	;@02EA3
	pop	ax	;@02EA4
	call	SET_WINDOW_BASE	;@02EA5
	mov	ds, word ptr cs:SEL_WINDOW	;@02EA8
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h	;@02EAD
	jne	@@6	;@02EB2
	add	si, 4	;@02EB4
	jmp	@@1	;@02EB7
@@6:	add	bx, word ptr ds:[MEMBLK_SIZE]	;@02EB9
	adc	ax, word ptr ds:[MEMBLK_SIZE+2]	;@02EBD
	add	bx, 10h	;@02EC1
	adc	ax, 0	;@02EC4
	jmp	@@2	;@02EC7
@@7:	pop	si	;@02EC9
	pop	di	;@02ECA
	pop	dx	;@02ECB
	pop	cx	;@02ECC
	pop	ax	;@02ECD
	pop	ds	;@02ECE
	ret	;@02ECF

RL_BLOCK	equ	-4	; the linear address of the block's header (dword)
RL_NEW_SIZE	equ	-8	; the size wanted (dword, CX:DX on entry)
RL_OLD_SIZE	equ	-0Ch	; the block's size before (dword)
; RESIZE_LINEAR: the block whose data is at linear AX:BX resized to CX:DX bytes: the free blocks
; after it joined to it; if CX:DX is more than it then has, it is cut back to its old size,
; FREE_HINT cleared, AX = 8 and CX:DX = the size it could have; else CX:DX rounded up to 10h, the
; block cut to that (SPLIT_MEMORY_BLOCK) and AX = 0. A free block goes to MEMORY_TABLE_ERROR.
RESIZE_LINEAR:	push	ds	;@02ED0
	push	bp	;@02ED1
	mov	bp, sp	;@02ED2
	sub	sp, 0Ch	;@02ED4
	sub	bx, 10h	;@02ED7
	sbb	ax, 0	;@02EDA
	mov	word ptr [bp+RL_BLOCK], bx	;@02EDD
	mov	word ptr [bp+RL_BLOCK+2], ax	;@02EE0
	mov	word ptr [bp+RL_NEW_SIZE+2], cx	;@02EE3
	mov	word ptr [bp+RL_NEW_SIZE], dx	;@02EE6
	call	SET_WINDOW_BASE	;@02EE9
	mov	ds, word ptr cs:SEL_WINDOW	;@02EEC
	cmp	word ptr ds:[MEMBLK_OWNER], 0	;@02EF1
	jne	@@1	;@02EF6
	jmp	MEMORY_TABLE_ERROR	;@02EF8
@@1:	mov	ax, word ptr ds:[MEMBLK_SIZE]	;@02EFB
	mov	word ptr [bp+RL_OLD_SIZE], ax	;@02EFE
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]	;@02F01
	mov	word ptr [bp+RL_OLD_SIZE+2], ax	;@02F04
@@2:	call	JOIN_NEXT_FREE_BLOCK	;@02F07
	jb	@@2	;@02F0A
	mov	bx, word ptr [bp+RL_BLOCK]	;@02F0C
	mov	ax, word ptr [bp+RL_BLOCK+2]	;@02F0F
	call	SET_WINDOW_BASE	;@02F12
	mov	ds, word ptr cs:SEL_WINDOW	;@02F15
	mov	bx, word ptr [bp+RL_NEW_SIZE]	;@02F1A
	mov	ax, word ptr [bp+RL_NEW_SIZE+2]	;@02F1D
	cmp	ax, word ptr ds:[MEMBLK_SIZE+2]	;@02F20
	jne	@@3	;@02F24
	cmp	bx, word ptr ds:[MEMBLK_SIZE]	;@02F26
@@3:	jbe	@@4	;@02F2A
	mov	dx, word ptr ds:[MEMBLK_SIZE]	;@02F2C
	mov	cx, word ptr ds:[MEMBLK_SIZE+2]	;@02F30
	mov	bx, word ptr [bp+RL_OLD_SIZE]	;@02F34
	mov	ax, word ptr [bp+RL_OLD_SIZE+2]	;@02F37
	push	cx	;@02F3A
	push	dx	;@02F3B
	call	SPLIT_MEMORY_BLOCK	;@02F3C
	push	ds	;@02F3F
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@02F40
	mov	word ptr ds:[FREE_HINT], 0	;@02F45
	mov	word ptr ds:[FREE_HINT+2], 0	;@02F4B
	pop	ds	;@02F51
	pop	dx	;@02F52
	pop	cx	;@02F53
	mov	ax, 8	;@02F54
	jmp	@@5	;@02F57
@@4:	add	bx, 0Fh	;@02F5A
	adc	ax, 0	;@02F5D
	and	bx, -10h	;@02F60
	call	SPLIT_MEMORY_BLOCK	;@02F63
	xor	ax, ax	;@02F66
@@5:	mov	sp, bp	;@02F68
	pop	bp	;@02F6A
	pop	ds	;@02F6B
	ret	;@02F6C
; MEMORY_TABLE_ERROR: the failure path of the linear memory routines: trace 55h, then a
; breakpoint when tracing is on (TRACE_ENABLED), else trace 53h and ABORT_TO_KERNEL. (It was
; named RESIZE_LINEAR_1.)
MEMORY_TABLE_ERROR:	push	0	;@02F6D
	push	55h	;@02F6F
	call	SEND_TRACE	;@02F71
	add	sp, 4	;@02F74
	call	TRACE_ENABLED	;@02F77
	jb	@@1	;@02F7A
	push	0	;@02F7C
	push	53h	;@02F7E
	call	SEND_TRACE	;@02F80
	add	sp, 4	;@02F83
	jmp	ABORT_TO_KERNEL	;@02F86
@@1:	int	3	;@02F89

; SET_REGION_ORDER: function E5h AL 0: no totals: MEM_REGION_TABLE's first two entries swapped
; when needed (and FREE_HINT set to the new first base) so that with the frame's BX 0 a region at
; or above 1 MB (base high word 10h or more) comes first, with BX nonzero one below 1 MB (the
; second entry's side is not checked). (It was named MEMORY_TOTALS.)
SET_REGION_ORDER:	push	ds	;@02F8A
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@02F8B
	mov	bx, word ptr ds:[MEM_REGION_TABLE]	;@02F90
	mov	ax, word ptr ds:[MEM_REGION_TABLE+2]	;@02F94
	cmp	word ptr [bp+FR_BX], 0	;@02F97
	jne	@@2	;@02F9B
	cmp	ax, 10h	;@02F9D
	jae	@@1	;@02FA0
	jmp	@@4	;@02FA2
@@1:	jmp	@@3	;@02FA5
@@2:	cmp	ax, 10h	;@02FA8
	jb	@@3	;@02FAB
	jmp	@@4	;@02FAD
@@3:	jmp	@@6	;@02FB0
@@4:	push	ax	;@02FB3
	push	bx	;@02FB4
	mov	bx, word ptr ds:[MEM_REGION_TABLE+4]	;@02FB5
	mov	ax, word ptr ds:[MEM_REGION_TABLE+6]	;@02FB9
	cmp	ax, 0	;@02FBC
	jne	@@5	;@02FBF
	cmp	bx, 0	;@02FC1
	jne	@@5	;@02FC4
	pop	bx	;@02FC6
	pop	ax	;@02FC7
	jmp	@@6	;@02FC8
@@5:	mov	word ptr ds:[MEM_REGION_TABLE], bx	;@02FCB
	mov	word ptr ds:[MEM_REGION_TABLE+2], ax	;@02FCF
	mov	word ptr ds:[FREE_HINT], bx	;@02FD2
	mov	word ptr ds:[FREE_HINT+2], ax	;@02FD6
	pop	bx	;@02FD9
	pop	ax	;@02FDA
	mov	word ptr ds:[MEM_REGION_TABLE+4], bx	;@02FDB
	mov	word ptr ds:[MEM_REGION_TABLE+6], ax	;@02FDF
@@6:	pop	ds	;@02FE2
	ret	;@02FE3

; COMPACT_IF_ALLOWED: COMPACT_MEMORY when COMPACT_ALLOWED is nonzero (ALLOCATE_LINEAR's last
; retry). (It was named FREE_PENDING_IF_ANY.)
COMPACT_IF_ALLOWED:	cmp	word ptr cs:COMPACT_ALLOWED, 0	;@02FE4
	je	@@1	;@02FEA
	call	COMPACT_MEMORY	;@02FEC
@@1:	ret	;@02FEF
; COMPACT_MEMORY: every region of MEM_REGION_TABLE compacted: through a scratch LDT selector
; (ALLOC_ONE_SELECTOR; nothing is done without one), each free block is joined with a free block
; after it, or the block in use after it is moved down over it (REBASE_DESCRIPTORS, then
; MOVE_MEMORY_BLOCK at @@8), until the region's last block. INT21_E5 AL 1 calls it, and
; ALLOCATE_LINEAR through COMPACT_IF_ALLOWED. (It was named FREE_PENDING_BLOCKS.)
COMPACT_MEMORY:	push	ax	;@02FF0
	push	bx	;@02FF1
	push	cx	;@02FF2
	push	si	;@02FF3
	xor	si, si	;@02FF4
@@1:	mov	bx, word ptr cs:[si+MEM_REGION_TABLE]	;@02FF6
	mov	ax, word ptr cs:[si+MEM_REGION_TABLE+2]	;@02FFB
	mov	cx, ax	;@03000
	or	cx, bx	;@03002
	jne	@@2	;@03004
	jmp	@@3	;@03006
@@2:	call	@@4	;@03009
	add	si, 4	;@0300C
	jmp	@@1	;@0300F
@@3:	pop	si	;@03011
	pop	cx	;@03012
	pop	bx	;@03013
	pop	ax	;@03014
	ret	;@03015
@@4:	push	ax	;@03016
	push	bx	;@03017
	push	cx	;@03018
	push	si	;@03019
	push	ds	;@0301A
	push	es	;@0301B
	call	ALLOC_ONE_SELECTOR	;@0301C
	jae	@@5	;@0301F
	pop	es	;@03021
	pop	ds	;@03022
	pop	si	;@03023
	pop	cx	;@03024
	pop	bx	;@03025
	pop	ax	;@03026
	ret	;@03027
@@5:	push	ax	;@03028
	push	bx	;@03029
	call	SET_WINDOW_BASE	;@0302A
	mov	ds, word ptr cs:SEL_WINDOW	;@0302D
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 52h	;@03032
	je	@@6	;@03037
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h	;@03039
	je	@@6	;@0303E
	jmp	MEMORY_TABLE_ERROR	;@03040
@@6:	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h	;@03043
	jne	@@7	;@03048
	pop	bx	;@0304A
	pop	ax	;@0304B
	jmp	@@11	;@0304C
@@7:	cmp	word ptr ds:[MEMBLK_OWNER], 0	;@0304F
	jne	@@10	;@03054
	add	bx, word ptr ds:[MEMBLK_SIZE]	;@03056
	adc	ax, word ptr ds:[MEMBLK_SIZE+2]	;@0305A
	add	bx, 10h	;@0305E
	adc	ax, 0	;@03061
	mov	cx, es	;@03064
	call	SET_DESCRIPTOR_BASE	;@03066
	mov	es, cx	;@03069
	cmp	word ptr es:[MEMBLK_OWNER], 0	;@0306B
	jne	@@8	;@03071
	mov	bx, word ptr ds:[MEMBLK_SIZE]	;@03073
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]	;@03077
	add	bx, word ptr es:[MEMBLK_SIZE]	;@0307A
	adc	ax, word ptr es:[MEMBLK_SIZE+2]	;@0307F
	add	bx, 10h	;@03084
	adc	ax, 0	;@03087
	mov	word ptr ds:[MEMBLK_SIZE], bx	;@0308A
	mov	word ptr ds:[MEMBLK_SIZE+2], ax	;@0308E
	mov	ah, byte ptr es:[MEMBLK_SIGNATURE]	;@03091
	mov	byte ptr ds:[MEMBLK_SIGNATURE], ah	;@03096
	pop	bx	;@0309A
	pop	ax	;@0309B
	jmp	@@5	;@0309C
	jmp	@@9	;@0309E
@@8:	call	REBASE_DESCRIPTORS	;@030A1
	mov	cx, es	;@030A4
	call	SET_DESCRIPTOR_BASE	;@030A6
	mov	es, cx	;@030A9
	call	MOVE_MEMORY_BLOCK	;@030AB
	pop	bx	;@030AE
	pop	ax	;@030AF
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h	;@030B0
	je	@@9	;@030B5
	add	bx, word ptr ds:[MEMBLK_SIZE]	;@030B7
	adc	ax, word ptr ds:[MEMBLK_SIZE+2]	;@030BB
	add	bx, 10h	;@030BF
	adc	ax, 0	;@030C2
	jmp	@@5	;@030C5
@@9:	jmp	@@11	;@030C8
@@10:	pop	bx	;@030CB
	pop	ax	;@030CC
	cmp	byte ptr ds:[MEMBLK_SIGNATURE], 53h	;@030CD
	je	@@11	;@030D2
	add	bx, word ptr ds:[MEMBLK_SIZE]	;@030D4
	adc	ax, word ptr ds:[MEMBLK_SIZE+2]	;@030D8
	add	bx, 10h	;@030DC
	adc	ax, 0	;@030DF
	jmp	@@5	;@030E2
@@11:	mov	cx, es	;@030E5
	call	FREE_TASK_SELECTOR	;@030E7
	pop	es	;@030EA
	pop	ds	;@030EB
	pop	si	;@030EC
	pop	cx	;@030ED
	pop	bx	;@030EE
	pop	ax	;@030EF
	ret	;@030F0

; ALLOC_ONE_SELECTOR: one free LDT entry (ALLOC_SELECTORS) made a DPL 0 data descriptor (92h,
; limit word FFFFh, limit bits 16 to 19 set to 0Eh; base and SEG_INFO left as they are), its
; selector (RPL 0) returned in ES with carry clear; carry and ES unchanged when there is none.
ALLOC_ONE_SELECTOR:	push	ax	;@030F1
	push	bx	;@030F2
	push	ds	;@030F3
	push	si	;@030F4
	mov	ax, 1	;@030F5
	call	ALLOC_SELECTORS	;@030F8
	cmp	ax, 0	;@030FB
	jne	@@1	;@030FE
	shl	bx, 3	;@03100
	or	bx, 4	;@03103
	push	bx	;@03106
	push	cx	;@03107
	mov	cx, bx	;@03108
	call	DESCRIPTOR_ADDRESS	;@0310A
	pop	cx	;@0310D
	mov	ax, 0FFFFh	;@0310E
	mov	bx, 0	;@03111
	push	cx	;@03114
	push	ax	;@03115
	push	bx	;@03116
	sub	bx, 1	;@03117
	sbb	ax, 0	;@0311A
	mov	word ptr [si+D_LIMIT], bx	;@0311D
	mov	cl, byte ptr [si+D_LIMIT_HI]	;@0311F
	and	cl, 0F0h	;@03122
	and	al, 0Fh	;@03125
	or	cl, al	;@03127
	mov	byte ptr [si+D_LIMIT_HI], cl	;@03129
	pop	bx	;@0312C
	pop	ax	;@0312D
	pop	cx	;@0312E
	mov	byte ptr [si+D_ACCESS], 92h	;@0312F
	pop	es	;@03133
	clc	;@03134
	jmp	@@2	;@03135
@@1:	stc	;@03138
@@2:	pop	si	;@03139
	pop	ds	;@0313A
	pop	bx	;@0313B
	pop	ax	;@0313C
	ret	;@0313D

CD_ES_SIG	equ	-1	; byte: the signature of the block at ES:0, written back at the end
CD_DS_SIZE	equ	-5	; the size of the block at DS:0 (dword)
CD_DS_BASE	equ	-9	; the linear base of the segment DS before the copy (dword)
; MOVE_MEMORY_BLOCK: COMPACT_MEMORY's compaction step: the block in use at ES:0 moved down over the
; free block at DS:0 (the push ds/push es and pop ds/pop es at 03161 and 0317A exchange the two, so
; COPY_BYTES copies the used block, header included, from its old place to the free block's, in
; pieces of up to FFFFh with both windows' bases advanced); then the free block's header is
; written after it. A bug: both headers keep the used block's signature (031F8), so when it was its
; region's last ('S') the walkers stop at the moved block and the free block after it is lost.
; (It was named COPY_DESCRIPTOR.)
MOVE_MEMORY_BLOCK:	push	ax	;@0313E
	push	bx	;@0313F
	push	cx	;@03140
	push	dx	;@03141
	push	es	;@03142
	push	ds	;@03143
	push	si	;@03144
	push	di	;@03145
	push	bp	;@03146
	mov	bp, sp	;@03147
	sub	sp, 9	;@03149
	mov	ah, byte ptr es:[MEMBLK_SIGNATURE]	;@0314C
	mov	byte ptr [bp+CD_ES_SIG], ah	;@03151
	mov	bx, word ptr ds:[MEMBLK_SIZE]	;@03154
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]	;@03158
	mov	word ptr [bp+CD_DS_SIZE], bx	;@0315B
	mov	word ptr [bp+CD_DS_SIZE+2], ax	;@0315E
	push	ds	;@03161
	push	es	;@03162
	push	cx	;@03163
	mov	cx, ds	;@03164
	call	DESCRIPTOR_ADDRESS	;@03166
	pop	cx	;@03169
	mov	bx, word ptr [si+D_BASE_LO]	;@0316A
	mov	al, byte ptr [si+D_BASE_MID]	;@0316D
	mov	ah, byte ptr [si+D_BASE_HI]	;@03170
	mov	word ptr [bp+CD_DS_BASE], bx	;@03173
	mov	word ptr [bp+CD_DS_BASE+2], ax	;@03176
	pop	ds	;@03179
	pop	es	;@0317A
	mov	bx, word ptr ds:[MEMBLK_SIZE]	;@0317B
	mov	ax, word ptr ds:[MEMBLK_SIZE+2]	;@0317F
	add	bx, 10h	;@03182
	adc	ax, 0	;@03185
	cld	;@03188
@@1:	cmp	ax, 0	;@03189
	je	@@2	;@0318C
	mov	cx, 0FFFFh	;@0318E
	jmp	@@3	;@03191
@@2:	mov	cx, bx	;@03194
@@3:	cmp	cx, 0	;@03196
	jne	@@4	;@03199
	jmp	@@5	;@0319B
@@4:	sub	bx, cx	;@0319E
	sbb	ax, 0	;@031A0
	push	cx	;@031A3
	xor	si, si	;@031A4
	xor	di, di	;@031A6
	call	COPY_BYTES	;@031A8
	pop	cx	;@031AB
	mov	dx, ds	;@031AC
	call	@@6	;@031AE
	mov	ds, dx	;@031B1
	mov	dx, es	;@031B3
	call	@@6	;@031B5
	mov	es, dx	;@031B8
	jmp	@@1	;@031BA
@@5:	push	ds	;@031BC
	push	es	;@031BD
	push	cx	;@031BE
	mov	cx, es	;@031BF
	call	DESCRIPTOR_ADDRESS	;@031C1
	pop	cx	;@031C4
	mov	bx, word ptr [bp+CD_DS_BASE]	;@031C5
	mov	ax, word ptr [bp+CD_DS_BASE+2]	;@031C8
	mov	word ptr [si+D_BASE_LO], bx	;@031CB
	mov	byte ptr [si+D_BASE_MID], al	;@031CE
	mov	byte ptr [si+D_BASE_HI], ah	;@031D1
	pop	ds	;@031D4
	pop	es	;@031D5
	push	ds	;@031D6
	push	es	;@031D7
	add	bx, word ptr ds:[MEMBLK_SIZE]	;@031D8
	adc	ax, word ptr ds:[MEMBLK_SIZE+2]	;@031DC
	add	bx, 10h	;@031E0
	adc	ax, 0	;@031E3
	push	cx	;@031E6
	mov	cx, es	;@031E7
	call	DESCRIPTOR_ADDRESS	;@031E9
	pop	cx	;@031EC
	mov	word ptr [si+D_BASE_LO], bx	;@031ED
	mov	byte ptr [si+D_BASE_MID], al	;@031F0
	mov	byte ptr [si+D_BASE_HI], ah	;@031F3
	pop	es	;@031F6
	pop	ds	;@031F7
	mov	ah, byte ptr [bp+CD_ES_SIG]	;@031F8
	mov	byte ptr es:[MEMBLK_SIGNATURE], ah	;@031FB
	mov	word ptr es:[MEMBLK_OWNER], 0	;@03200
	mov	bx, word ptr [bp+CD_DS_SIZE]	;@03207
	mov	ax, word ptr [bp+CD_DS_SIZE+2]	;@0320A
	mov	word ptr es:[MEMBLK_SIZE], bx	;@0320D
	mov	word ptr es:[MEMBLK_SIZE+2], ax	;@03212
	mov	sp, bp	;@03216
	pop	bp	;@03218
	pop	di	;@03219
	pop	si	;@0321A
	pop	ds	;@0321B
	pop	es	;@0321C
	pop	dx	;@0321D
	pop	cx	;@0321E
	pop	bx	;@0321F
	pop	ax	;@03220
	ret	;@03221
@@6:	push	ax	;@03222
	push	bx	;@03223
	push	ds	;@03224
	push	si	;@03225
	push	cx	;@03226
	mov	cx, dx	;@03227
	call	DESCRIPTOR_ADDRESS	;@03229
	pop	cx	;@0322C
	mov	bx, word ptr [si+D_BASE_LO]	;@0322D
	mov	al, byte ptr [si+D_BASE_MID]	;@03230
	mov	ah, byte ptr [si+D_BASE_HI]	;@03233
	add	bx, cx	;@03236
	adc	ax, 0	;@03238
	mov	word ptr [si+D_BASE_LO], bx	;@0323B
	mov	byte ptr [si+D_BASE_MID], al	;@0323E
	mov	byte ptr [si+D_BASE_HI], ah	;@03241
	pop	si	;@03244
	pop	ds	;@03245
	pop	bx	;@03246
	pop	ax	;@03247
	ret	;@03248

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
; its descriptor (its alias). (It was named CREATE_ALIAS.)
REBASE_DESCRIPTORS:	push	ax	;@03249
	push	bx	;@0324A
	push	si	;@0324B
	push	di	;@0324C
	push	es	;@0324D
	push	ds	;@0324E
	push	bp	;@0324F
	mov	bp, sp	;@03250
	sub	sp, 14h	;@03252
	mov	dx, ds	;@03255
	push	cx	;@03257
	mov	cx, es	;@03258
	call	DESCRIPTOR_ADDRESS	;@0325A
	pop	cx	;@0325D
	mov	bx, word ptr [si+D_BASE_LO]	;@0325E
	mov	al, byte ptr [si+D_BASE_MID]	;@03261
	mov	ah, byte ptr [si+D_BASE_HI]	;@03264
	mov	word ptr [bp+CA_ES_BASE], bx	;@03267
	mov	word ptr [bp+CA_ES_BASE+2], ax	;@0326A
	mov	bx, word ptr es:[MEMBLK_SIZE]	;@0326D
	mov	ax, word ptr es:[MEMBLK_SIZE+2]	;@03272
	add	bx, 10h	;@03276
	adc	ax, 0	;@03279
	mov	word ptr [bp+CA_ES_SIZE], bx	;@0327C
	mov	word ptr [bp+CA_ES_SIZE+2], ax	;@0327F
	mov	ds, dx	;@03282
	mov	bx, word ptr [bp+CA_ES_BASE]	;@03284
	mov	ax, word ptr [bp+CA_ES_BASE+2]	;@03287
	add	bx, word ptr [bp+CA_ES_SIZE]	;@0328A
	adc	ax, word ptr [bp+CA_ES_SIZE+2]	;@0328D
	mov	word ptr [bp+CA_ES_END], bx	;@03290
	mov	word ptr [bp+CA_ES_END+2], ax	;@03293
	push	cx	;@03296
	mov	cx, ds	;@03297
	call	DESCRIPTOR_ADDRESS	;@03299
	pop	cx	;@0329C
	mov	bx, word ptr [si+D_BASE_LO]	;@0329D
	mov	al, byte ptr [si+D_BASE_MID]	;@032A0
	mov	ah, byte ptr [si+D_BASE_HI]	;@032A3
	mov	word ptr [bp+CA_DS_BASE], bx	;@032A6
	mov	word ptr [bp+CA_DS_BASE+2], ax	;@032A9
	sub	bx, word ptr [bp+CA_ES_BASE]	;@032AC
	sbb	ax, word ptr [bp+CA_ES_BASE+2]	;@032AF
	mov	word ptr [bp+CA_DELTA], bx	;@032B2
	mov	word ptr [bp+CA_DELTA+2], ax	;@032B5
	mov	ax, 8	;@032B8
	call	@@1	;@032BB
	mov	sp, bp	;@032BE
	pop	bp	;@032C0
	pop	ds	;@032C1
	pop	es	;@032C2
	pop	di	;@032C3
	pop	si	;@032C4
	pop	bx	;@032C5
	pop	ax	;@032C6
	ret	;@032C7
@@1:	push	si	;@032C8
	push	di	;@032C9
	push	ds	;@032CA
	push	cx	;@032CB
	mov	cx, ax	;@032CC
	call	DESCRIPTOR_ADDRESS	;@032CE
	pop	cx	;@032D1
	mov	di, word ptr [si+D_LIMIT]	;@032D2
	mov	ds, ax	;@032D4
	xor	si, si	;@032D6
@@2:	cmp	si, di	;@032D8
	jae	@@7	;@032DA
	mov	ah, byte ptr [si+D_ACCESS]	;@032DC
	and	ah, 1Fh	;@032DF
	call	@@8	;@032E2
	jb	@@6	;@032E5
	cmp	ah, 2	;@032E7
	jne	@@3	;@032EA
	push	si	;@032EC
	add	si, 8	;@032ED
	mov	ax, si	;@032F0
	call	@@1	;@032F2
	pop	si	;@032F5
@@3:	mov	bx, word ptr [si+D_BASE_LO]	;@032F6
	mov	al, byte ptr [si+D_BASE_MID]	;@032F9
	mov	ah, byte ptr [si+D_BASE_HI]	;@032FC
	cmp	ax, word ptr [bp+CA_ES_BASE+2]	;@032FF
	jne	@@4	;@03302
	cmp	bx, word ptr [bp+CA_ES_BASE]	;@03304
@@4:	jb	@@6	;@03307
	cmp	ax, word ptr [bp+CA_ES_END+2]	;@03309
	jne	@@5	;@0330C
	cmp	bx, word ptr [bp+CA_ES_END]	;@0330E
@@5:	jae	@@6	;@03311
	add	bx, word ptr [bp+CA_DELTA]	;@03313
	adc	ax, word ptr [bp+CA_DELTA+2]	;@03316
	mov	word ptr [si+D_BASE_LO], bx	;@03319
	mov	byte ptr [si+D_BASE_MID], al	;@0331C
	mov	byte ptr [si+D_BASE_HI], ah	;@0331F
@@6:	add	si, 8	;@03322
	jmp	@@2	;@03325
@@7:	pop	ds	;@03327
	pop	di	;@03328
	pop	si	;@03329
	ret	;@0332A
@@8:	cmp	ah, 0	;@0332B
	je	@@9	;@0332E
	cmp	ah, 10h	;@03330
	jae	@@10	;@03333
	cmp	ah, 1	;@03335
	je	@@10	;@03338
	cmp	ah, 2	;@0333A
	je	@@10	;@0333D
	cmp	ah, 3	;@0333F
	je	@@10	;@03342
	cmp	ah, 9	;@03344
	je	@@10	;@03347
	cmp	ah, 0Bh	;@03349
	je	@@10	;@0334C
@@9:	stc	;@0334E
	ret	;@0334F
@@10:	clc	;@03350
	ret	;@03351

; ALIAS_TASK_LDT: INT21_E5 AL 2: a ring 3 writable data selector (F2h, limit FFFFh) for the
; current task's LDT (the base of its TASK_LDT_ALIAS) in a new LDT entry (ALLOC_ONE_SELECTOR),
; marked in use, DOS memory and not its own memory (SG_LINK bit 15: FREE_SELECTOR frees no memory
; with it); returned in FR_AX and AX (RPL 3). The base's top byte is cleared. A bug: the carry of
; ALLOC_ONE_SELECTOR is not tested, so with the LDT full ES is still the communication area (28h)
; and GDT entry 28h is overwritten (FR_AX 2Bh). (It was named ALIAS_CODE_TO_DATA.)
ALIAS_TASK_LDT:	call	ALLOC_ONE_SELECTOR	;@03352
	mov	word ptr [bp+FR_AX], es	;@03355
	or	word ptr [bp+FR_AX], 3	;@03358
	call	TASK_LDT_DATA	;@0335C
	push	cx	;@0335F
	mov	cx, ds	;@03360
	call	DESCRIPTOR_ADDRESS	;@03362
	pop	cx	;@03365
	mov	bx, word ptr [si+D_BASE_LO]	;@03366
	mov	al, byte ptr [si+D_BASE_MID]	;@03369
	mov	ah, byte ptr [si+D_BASE_HI]	;@0336C
	push	cx	;@0336F
	mov	cx, es	;@03370
	call	DESCRIPTOR_ADDRESS	;@03372
	pop	cx	;@03375
	mov	word ptr [si+D_BASE_LO], bx	;@03376
	mov	byte ptr [si+D_BASE_MID], al	;@03379
	mov	byte ptr [si+D_BASE_HI], ah	;@0337C
	mov	word ptr [si+D_LIMIT], 0FFFFh	;@0337F
	mov	byte ptr [si+D_ACCESS], 0F2h	;@03383
	mov	byte ptr [si+D_LIMIT_HI], 0	;@03387
	mov	byte ptr [si+D_BASE_HI], 0	;@0338B
	call	TASK_GDT_ALIAS	;@0338F
	or	word ptr es:[si+SG_FLAGS], 8000h	;@03392
	push	cx	;@03397
	mov	cx, 1	;@03398
	and	cx, 1	;@0339B
	ror	cx, 3	;@0339E
	and	word ptr es:[si+SG_FLAGS], 0DFFFh	;@033A1
	or	word ptr es:[si+SG_FLAGS], cx	;@033A6
	pop	cx	;@033A9
	push	cx	;@033AA
	mov	cx, 1	;@033AB
	and	cx, 1	;@033AE
	ror	cx, 1	;@033B1
	and	word ptr es:[si+SG_LINK], 7FFFh	;@033B3
	or	word ptr es:[si+SG_LINK], cx	;@033B9
	pop	cx	;@033BD
	mov	ax, word ptr [bp+FR_AX]	;@033BE
	ret	;@033C1
; ALIAS_TASK_TABLES: INT21_E5 AL 3: ALIAS_TASK_LDT (FR_AX), then a second selector the same way for
; the task's SEG_INFO table (TASK_GDT_ALIAS_SEL's base) in FR_BX (RPL 3); FR_CX the highest in-use
; entry's index plus 1, FR_DX LDT_ENTRY_COUNT. The second ALLOC_ONE_SELECTOR's carry is not tested
; either (with the LDT full the SEG_INFO alias's own descriptor is rewritten). (It was named
; ALIAS_DATA_TO_CODE.)
ALIAS_TASK_TABLES:	call	ALIAS_TASK_LDT	;@033C2
	call	ALLOC_ONE_SELECTOR	;@033C5
	mov	word ptr [bp+FR_BX], es	;@033C8
	or	word ptr [bp+FR_BX], 3	;@033CB
	push	es	;@033CF
	call	TASK_GDT_ALIAS	;@033D0
	push	cx	;@033D3
	mov	cx, es	;@033D4
	call	DESCRIPTOR_ADDRESS	;@033D6
	pop	cx	;@033D9
	mov	bx, word ptr [si+D_BASE_LO]	;@033DA
	mov	al, byte ptr [si+D_BASE_MID]	;@033DD
	mov	ah, byte ptr [si+D_BASE_HI]	;@033E0
	pop	dx	;@033E3
	push	cx	;@033E4
	mov	cx, dx	;@033E5
	call	DESCRIPTOR_ADDRESS	;@033E7
	pop	cx	;@033EA
	mov	word ptr [si+D_BASE_LO], bx	;@033EB
	mov	byte ptr [si+D_BASE_MID], al	;@033EE
	mov	byte ptr [si+D_BASE_HI], ah	;@033F1
	mov	word ptr [si+D_LIMIT], 0FFFFh	;@033F4
	mov	byte ptr [si+D_ACCESS], 0F2h	;@033F8
	mov	byte ptr [si+D_LIMIT_HI], 0	;@033FC
	mov	byte ptr [si+D_BASE_HI], 0	;@03400
	call	TASK_GDT_ALIAS	;@03404
	or	word ptr es:[si+SG_FLAGS], 8000h	;@03407
	push	cx	;@0340C
	mov	cx, 1	;@0340D
	and	cx, 1	;@03410
	ror	cx, 3	;@03413
	and	word ptr es:[si+SG_FLAGS], 0DFFFh	;@03416
	or	word ptr es:[si+SG_FLAGS], cx	;@0341B
	pop	cx	;@0341E
	push	cx	;@0341F
	mov	cx, 1	;@03420
	and	cx, 1	;@03423
	ror	cx, 1	;@03426
	and	word ptr es:[si+SG_LINK], 7FFFh	;@03428
	or	word ptr es:[si+SG_LINK], cx	;@0342E
	pop	cx	;@03432
	push	ds	;@03433
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@03434
	mov	ax, word ptr ds:[LDT_ENTRY_COUNT]	;@03439
	pop	ds	;@0343C
	mov	word ptr [bp+FR_DX], ax	;@0343D
	shl	ax, 3	;@03440
	mov	si, ax	;@03443
	call	TASK_GDT_ALIAS	;@03445
@@1:	sub	si, 8	;@03448
	test	word ptr es:[si+SG_FLAGS], 8000h	;@0344B
	je	@@1	;@03450
	shr	si, 3	;@03452
	inc	si	;@03455
	mov	word ptr [bp+FR_CX], si	;@03456
	mov	ax, word ptr [bp+FR_AX]	;@03459
	ret	;@0345C
	db	0, 0, 0	;@0345D

; ALLOC_SELECTORS: AX consecutive free LDT entries (SG_FLAGS bit 15 clear and access byte 0) found
; from index 1: AX 0 and BX the first index, TASK_LDT_TOP raised to the run's last entry; AX 15h
; when there are none. Nothing is marked in use.
ALLOC_SELECTORS:	push	ds	;@03460
	push	si	;@03461
	push	di	;@03462
	push	es	;@03463
	push	cx	;@03464
	push	dx	;@03465
	call	TASK_LDT_DATA	;@03466
	call	TASK_GDT_ALIAS	;@03469
	mov	cx, ax	;@0346C
	push	cx	;@0346E
	xor	dx, dx	;@0346F
	mov	di, dx	;@03471
	mov	si, dx	;@03473
@@1:	inc	dx	;@03475
	add	si, 8	;@03476
	push	ds	;@03479
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@0347A
	mov	ax, word ptr ds:[LDT_ENTRY_COUNT]	;@0347F
	cmp	dx, ax	;@03482
	pop	ds	;@03484
	jl	@@2	;@03485
	mov	ax, 15h	;@03487
	jmp	@@9	;@0348A
@@2:	mov	ax, word ptr es:[si+SG_FLAGS]	;@0348D
	rol	ax, 1	;@03490
	and	ax, 1	;@03492
	cmp	ax, 0	;@03495
	je	@@3	;@03498
	jmp	@@6	;@0349A
@@3:	mov	al, byte ptr [si+D_ACCESS]	;@0349D
	cmp	al, 0	;@034A0
	jne	@@6	;@034A2
	cmp	di, 0	;@034A4
	jne	@@4	;@034A7
	mov	di, dx	;@034A9
@@4:	dec	cx	;@034AB
	jne	@@5	;@034AC
	xor	ax, ax	;@034AE
	mov	bx, di	;@034B0
	jmp	@@8	;@034B2
@@5:	jmp	@@7	;@034B5
@@6:	xor	di, di	;@034B8
	pop	cx	;@034BA
	push	cx	;@034BB
@@7:	jmp	@@1	;@034BC
@@8:	call	TASK_DATA	;@034BE
	cmp	word ptr ds:[TASK_LDT_TOP], si	;@034C1
	jae	@@9	;@034C5
	mov	word ptr ds:[TASK_LDT_TOP], si	;@034C7
@@9:	pop	cx	;@034CB
	pop	dx	;@034CC
	pop	cx	;@034CD
	pop	es	;@034CE
	pop	di	;@034CF
	pop	si	;@034D0
	pop	ds	;@034D1
	ret	;@034D2

; ALLOC_SELECTOR_PAIR: two consecutive free LDT entries, AX 0 and BX the first (else
; ALLOC_SELECTORS' error): the first free pair if it starts at an even index, else the first free
; run of three, from its second entry, which is even only if that run starts at an odd index (so
; an odd pair can be returned).
ALLOC_SELECTOR_PAIR:	mov	ax, 2	;@034D3
	call	ALLOC_SELECTORS	;@034D6
	cmp	ax, 0	;@034D9
	je	@@1	;@034DC
	ret	;@034DE
@@1:	mov	ax, bx	;@034DF
	test	al, 1	;@034E1
	je	@@3	;@034E3
	mov	ax, 3	;@034E5
	call	ALLOC_SELECTORS	;@034E8
	cmp	ax, 0	;@034EB
	je	@@2	;@034EE
	ret	;@034F0
@@2:	inc	bx	;@034F1
@@3:	xor	ax, ax	;@034F2
	ret	;@034F4

; INT21_49_FREE_SEGMENT: INT 21h function 49h (from INT21_TABLE): the selector in the frame's ES
; freed: one of the task's list at 188h has its memory and descriptor given back
; (FREE_SEGMENT_PAGES) and its list word cleared, any other is checked (CHECK_LDT_SELECTOR: error
; 9 or 17h with carry) and freed (FREE_SELECTOR); FR_ES is then 0. A bug: the list loop at 03518
; never advances BX (IS_RESERVED_SELECTOR's has add bx, 2), so a selector not in the list's first
; word loops for ever. (It was named SEGMENT_TO_DESCRIPTOR.)
INT21_49_FREE_SEGMENT:	push	es	;@034F5
	push	ds	;@034F6
	xor	bx, bx	;@034F7
	mov	ds, bx	;@034F9
	mov	di, word ptr [bp+FR_ES]	;@034FB
	call	IS_RESERVED_SELECTOR	;@034FE
	cmp	ax, 0	;@03501
	jne	@@4	;@03504
	mov	ax, di	;@03506
	mov	es, word ptr cs:SEL_COMM_AREA	;@03508
	call	FREE_SEGMENT_PAGES	;@0350D
	call	TASK_DATA	;@03510
	mov	si, 188h	;@03513
	xor	bx, bx	;@03516
@@1:	cmp	bx, 8	;@03518
	jge	@@3	;@0351B
	cmp	di, word ptr [bx+si]	;@0351D
	jne	@@2	;@0351F
	mov	word ptr [bx+si], 0	;@03521
	xor	ax, ax	;@03525
	jmp	@@6	;@03527
@@2:	jmp	@@1	;@0352A
@@3:	xor	ax, ax	;@0352C
	jmp	@@6	;@0352E
@@4:	call	CHECK_LDT_SELECTOR	;@03531
	cmp	ax, 0	;@03534
	je	@@5	;@03537
	pop	bx	;@03539
	jmp	@@8	;@0353A
@@5:	mov	ax, word ptr [bp+FR_ES]	;@0353D
	shr	ax, 3	;@03540
	call	FREE_SELECTOR	;@03543
@@6:	mov	word ptr [bp+FR_ES], 0	;@03546
	pop	di	;@0354B
	mov	bx, di	;@0354C
	push	ax	;@0354E
	call	CHECK_LDT_SELECTOR	;@0354F
	cmp	ax, 0	;@03552
	je	@@7	;@03555
	call	IS_RESERVED_SELECTOR	;@03557
	cmp	ax, 0	;@0355A
	je	@@7	;@0355D
	xor	bx, bx	;@0355F
@@7:	pop	ax	;@03561
@@8:	mov	ds, bx	;@03562
	cmp	ax, 0	;@03564
	jne	@@9	;@03567
	and	word ptr [bp+FR_FLAGS], -2	;@03569
	jmp	@@10	;@0356D
@@9:	mov	word ptr [bp+FR_AX], ax	;@03570
	or	word ptr [bp+FR_FLAGS], 1	;@03573
@@10:	pop	es	;@03577
	ret	;@03578

; FREE_SELECTOR: the LDT entry of index AX freed (DS the LDT alias, ES the SEG_INFO table): AX 9
; for an entry of the task's selector pool or one not in use; for a pair's second, its first is
; freed; its aliases (SG_LINK bit 13 with AX as parent) freed first when it has any; its memory
; given back unless SG_LINK bit 15 (a DOS block through FREE_DOS_BLOCK for SG_FLAGS bit 13, else
; FREE_SEGMENT_MEMORY); its descriptor and SEG_INFO entry, and its pair's, cleared; AX 0.
FREE_SELECTOR:	push	bx	;@03579
	push	cx	;@0357A
	push	dx	;@0357B
	push	si	;@0357C
	push	di	;@0357D
	mov	si, ax	;@0357E
	shl	si, 3	;@03580
	push	ds	;@03583
	call	TASK_DATA	;@03584
	mov	bx, word ptr ds:[TASK_SEGPOOL_FIRST]	;@03587
	mov	cx, word ptr ds:[TASK_SEGPOOL_LAST]	;@0358B
	and	bx, -8	;@0358F
	and	cx, -8	;@03592
	pop	ds	;@03595
	cmp	si, bx	;@03596
	jb	@@1	;@03598
	cmp	si, cx	;@0359A
	jbe	@@2	;@0359C
@@1:	mov	bx, word ptr es:[si+SG_FLAGS]	;@0359E
	rol	bx, 1	;@035A1
	and	bx, 1	;@035A3
	cmp	bx, 0	;@035A6
	jne	@@3	;@035A9
@@2:	mov	ax, 9	;@035AB
	jmp	@@17	;@035AE
@@3:	mov	bx, word ptr es:[si+SG_LINK]	;@035B1
	rol	bx, 2	;@035B5
	and	bx, 1	;@035B8
	cmp	bx, 0	;@035BB
	je	@@4	;@035BE
	mov	si, word ptr es:[si+SG_LINK]	;@035C0
	and	si, 1FFFh	;@035C4
	shl	si, 3	;@035C8
	jmp	@@1	;@035CB
@@4:	mov	bx, word ptr es:[si+SG_FLAGS]	;@035CD
	rol	bx, 2	;@035D0
	and	bx, 1	;@035D3
	cmp	bx, 0	;@035D6
	jne	@@5	;@035D9
	jmp	@@9	;@035DB
@@5:	push	ds	;@035DE
	call	TASK_DATA	;@035DF
	mov	cx, word ptr ds:[TASK_LDT_TOP]	;@035E2
	shr	cx, 3	;@035E6
	add	cx, 1	;@035E9
	pop	ds	;@035EC
	xor	di, di	;@035ED
@@6:	add	di, 8	;@035EF
	push	ds	;@035F2
	push	ax	;@035F3
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@035F4
	mov	ax, word ptr ds:[LDT_ENTRY_COUNT]	;@035F9
	shl	ax, 3	;@035FC
	cmp	di, ax	;@035FF
	pop	ax	;@03601
	pop	ds	;@03602
	jb	@@7	;@03603
	jmp	@@9	;@03605
@@7:	test	word ptr es:[di+SG_LINK], 2000h	;@03608
	je	@@8	;@0360E
	mov	bx, word ptr es:[di+SG_FLAGS]	;@03610
	and	bx, 1FFFh	;@03613
	cmp	ax, bx	;@03617
	jne	@@8	;@03619
	push	ax	;@0361B
	mov	ax, di	;@0361C
	shr	ax, 3	;@0361E
	call	FREE_SELECTOR	;@03621
	pop	ax	;@03624
@@8:	loop	@@6	;@03625
@@9:	push	ds	;@03627
	call	TASK_DATA	;@03628
	cmp	word ptr ds:[TASK_LDT_TOP], si	;@0362B
	jne	@@10	;@0362F
	dec	word ptr ds:[TASK_LDT_TOP]	;@03631
@@10:	pop	ds	;@03635
	xor	ax, ax	;@03636
	mov	bx, word ptr es:[si+SG_LINK]	;@03638
	rol	bx, 1	;@0363C
	and	bx, 1	;@0363E
	cmp	bx, 0	;@03641
	jne	@@12	;@03644
	mov	bx, word ptr es:[si+SG_FLAGS]	;@03646
	rol	bx, 3	;@03649
	and	bx, 1	;@0364C
	cmp	bx, 0	;@0364F
	je	@@11	;@03652
	mov	bx, word ptr [si+D_BASE_LO]	;@03654
	mov	al, byte ptr [si+D_BASE_MID]	;@03657
	mov	ah, byte ptr [si+D_BASE_HI]	;@0365A
	push	cx	;@0365D
	mov	cl, 4	;@0365E
	call	SHR_32_B	;@03660
	pop	cx	;@03663
	call	FREE_DOS_BLOCK	;@03664
	jmp	@@12	;@03667
@@11:	call	FREE_SEGMENT_MEMORY	;@0366A
@@12:	mov	cx, word ptr es:[si+SG_LINK]	;@0366D
	and	cx, 1FFFh	;@03671
	push	cx	;@03675
	xor	bx, bx	;@03676
	mov	cx, 4	;@03678
@@13:	mov	word ptr es:[si], bx	;@0367B
	mov	word ptr [si], bx	;@0367E
	add	si, 2	;@03680
	loop	@@13	;@03683
	pop	si	;@03685
	push	ds	;@03686
	call	TASK_DATA	;@03687
	cmp	word ptr ds:[TASK_LDT_TOP], si	;@0368A
	jne	@@14	;@0368E
	dec	word ptr ds:[TASK_LDT_TOP]	;@03690
@@14:	pop	ds	;@03694
	cmp	si, 0	;@03695
	je	@@16	;@03698
	shl	si, 3	;@0369A
	mov	cx, 4	;@0369D
@@15:	mov	word ptr es:[si], bx	;@036A0
	mov	word ptr [si], bx	;@036A3
	add	si, 2	;@036A5
	loop	@@15	;@036A8
@@16:	xor	ax, ax	;@036AA
@@17:	pop	di	;@036AC
	pop	si	;@036AD
	pop	dx	;@036AE
	pop	cx	;@036AF
	pop	bx	;@036B0
	ret	;@036B1

; FREE_DOS_BLOCK: the real-mode DOS block at segment BX freed: request 4 function 17h (the
; driver's REQUEST_TABLE entry 2Bh+17h, REQUEST_42: ES = CX, then the DOS call) with AX 4900h;
; AX 0, or DOS's error. (It was named FREE_SELECTOR_NOTIFY.)
FREE_DOS_BLOCK:	cmp	bx, 0	;@036B2
	jne	@@1	;@036B5
	ret	;@036B7
@@1:	push	es	;@036B8
	push	ax	;@036B9
	push	di	;@036BA
	push	bx	;@036BB
	mov	es, word ptr cs:SEL_COMM_AREA	;@036BC
	mov	al, 5	;@036C1
	call	GET_PACKET	;@036C3
	mov	word ptr es:[di+PK_REQUEST], 4	;@036C6
	mov	word ptr es:[di+PK_FUNCTION], 17h	;@036CC
	pop	word ptr es:[di+PK_CX]	;@036D2
	mov	word ptr es:[di+PK_AX], 4900h	;@036D6
	call	SEND_AND_WAIT	;@036DC
	test	word ptr es:[di+PK_REG_FLAGS], 1	;@036DF
	jne	@@2	;@036E5
	xor	ax, ax	;@036E7
	jmp	@@3	;@036E9
@@2:	mov	ax, word ptr es:[di+PK_AX]	;@036EC
@@3:	call	RELEASE_PACKET	;@036F0
	pop	di	;@036F3
	pop	ax	;@036F4
	pop	es	;@036F5
	ret	;@036F6

; FREE_SEGMENT_MEMORY: the memory of the descriptor at SI given back.
FREE_SEGMENT_MEMORY:	push	bx	;@036F7
	push	cx	;@036F8
	push	dx	;@036F9
	push	es	;@036FA
	mov	bx, word ptr [si+D_BASE_LO]	;@036FB
	mov	al, byte ptr [si+D_BASE_MID]	;@036FE
	mov	ah, byte ptr [si+D_BASE_HI]	;@03701
	call	FREE_LINEAR	;@03704
	xor	ax, ax	;@03707
	pop	es	;@03709
	pop	dx	;@0370A
	pop	cx	;@0370B
	pop	bx	;@0370C
	ret	;@0370D
	push	bp	;@0370E
	mov	bp, sp	;@0370F
	push	ax	;@03711
	push	bx	;@03712
	push	cx	;@03713
	mov	bx, word ptr [si+D_BASE_LO]	;@03714
	mov	al, byte ptr [si+D_BASE_MID]	;@03717
	mov	ah, byte ptr [si+D_BASE_HI]	;@0371A
	push	ax	;@0371D
	push	bx	;@0371E
	mov	ax, word ptr es:[si+SG_SIZE_HI]	;@0371F
	mov	bx, word ptr es:[si+SG_SIZE_LO]	;@03723
	pop	dx	;@03727
	pop	cx	;@03728
	add	bx, dx	;@03729
	adc	ax, cx	;@0372B
	push	cx	;@0372D
	mov	cl, 4	;@0372E
	call	SHR_32_B	;@03730
	pop	cx	;@03733
	push	ax	;@03734
	push	bx	;@03735
	call	GET_DOS_BLOCK	;@03736
	add	bx, 1	;@03739
	adc	ax, 0	;@0373C
	pop	dx	;@0373F
	pop	cx	;@03740
	sub	bx, dx	;@03741
	sbb	ax, cx	;@03743
	or	ax, bx	;@03745
	cmp	ax, 0	;@03747
	jne	@@1	;@0374A
	stc	;@0374C
	jmp	@@2	;@0374D
@@1:	clc	;@03750
@@2:	pop	cx	;@03751
	pop	bx	;@03752
	pop	ax	;@03753
	mov	sp, bp	;@03754
	pop	bp	;@03756
	ret	;@03757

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
MAKE_SELECTOR:	push	bp	;@03758
	mov	bp, sp	;@03759
	push	ds	;@0375B
	push	si	;@0375C
	push	es	;@0375D
	mov	bx, word ptr [bp+MS_ACCESS]	;@0375E
	xor	bh, bh	;@03761
	shr	bl, 5	;@03763
	and	bl, 3	;@03766
	mov	ax, word ptr [bp+MS_INDEX]	;@03769
	shl	ax, 1	;@0376C
	or	ax, 1	;@0376E
	shl	ax, 2	;@03771
	or	ax, bx	;@03774
	push	ax	;@03776
	call	TASK_LDT_DATA	;@03777
	call	TASK_GDT_ALIAS	;@0377A
	mov	si, word ptr [bp+MS_INDEX]	;@0377D
	shl	si, 3	;@03780
	mov	cx, 4	;@03783
	xor	ax, ax	;@03786
@@1:	mov	word ptr es:[si], ax	;@03788
	mov	word ptr [si], ax	;@0378B
	add	si, 2	;@0378D
	loop	@@1	;@03790
	mov	si, word ptr [bp+MS_INDEX]	;@03792
	shl	si, 3	;@03795
	mov	bx, word ptr [bp+MS_SIZE]	;@03798
	mov	ax, word ptr [bp+MS_SIZE+2]	;@0379B
	call	SET_SEGMENT_SIZE	;@0379E
	mov	bx, word ptr [bp+MS_BASE]	;@037A1
	mov	ax, word ptr [bp+MS_BASE+2]	;@037A4
	mov	word ptr [si+D_BASE_LO], bx	;@037A7
	mov	byte ptr [si+D_BASE_MID], al	;@037AA
	mov	byte ptr [si+D_BASE_HI], ah	;@037AD
	mov	ax, word ptr [bp+MS_BIG]	;@037B0
	push	cx	;@037B3
	mov	cl, al	;@037B4
	and	cl, 1	;@037B6
	shl	cl, 6	;@037B9
	and	byte ptr [si+D_LIMIT_HI], 0BFh	;@037BC
	or	byte ptr [si+D_LIMIT_HI], cl	;@037C0
	pop	cx	;@037C3
	mov	ax, word ptr [bp+MS_ACCESS]	;@037C4
	or	al, 60h	;@037C7
	mov	byte ptr [si+D_ACCESS], al	;@037C9
	push	cx	;@037CC
	mov	cx, 1	;@037CD
	and	cx, 1	;@037D0
	ror	cx, 1	;@037D3
	and	word ptr es:[si+SG_FLAGS], 7FFFh	;@037D5
	or	word ptr es:[si+SG_FLAGS], cx	;@037DA
	pop	cx	;@037DD
	push	cx	;@037DE
	mov	cx, 0	;@037DF
	and	cx, 1	;@037E2
	ror	cx, 3	;@037E5
	and	word ptr es:[si+SG_FLAGS], 0DFFFh	;@037E8
	or	word ptr es:[si+SG_FLAGS], cx	;@037ED
	pop	cx	;@037F0
	mov	ax, word ptr [bp+MS_PARENT]	;@037F1
	cmp	ax, 0FFFFh	;@037F4
	jne	@@2	;@037F7
	push	cx	;@037F9
	mov	cx, 0	;@037FA
	and	cx, 1	;@037FD
	ror	cx, 3	;@03800
	and	word ptr es:[si+SG_LINK], 0DFFFh	;@03803
	or	word ptr es:[si+SG_LINK], cx	;@03809
	pop	cx	;@0380D
	push	cx	;@0380E
	mov	cx, 0	;@0380F
	and	cx, 1	;@03812
	ror	cx, 1	;@03815
	and	word ptr es:[si+SG_LINK], 7FFFh	;@03817
	or	word ptr es:[si+SG_LINK], cx	;@0381D
	pop	cx	;@03821
	jmp	@@3	;@03822
@@2:	and	ax, 1FFFh	;@03825
	and	word ptr es:[si+SG_FLAGS], 0E000h	;@03828
	or	word ptr es:[si+SG_FLAGS], ax	;@0382D
	push	si	;@03830
	mov	si, ax	;@03831
	shl	si, 3	;@03833
	push	cx	;@03836
	mov	cx, 1	;@03837
	and	cx, 1	;@0383A
	ror	cx, 2	;@0383D
	and	word ptr es:[si+SG_FLAGS], 0BFFFh	;@03840
	or	word ptr es:[si+SG_FLAGS], cx	;@03845
	pop	cx	;@03848
	pop	si	;@03849
	push	cx	;@0384A
	mov	cx, 1	;@0384B
	and	cx, 1	;@0384E
	ror	cx, 3	;@03851
	and	word ptr es:[si+SG_LINK], 0DFFFh	;@03854
	or	word ptr es:[si+SG_LINK], cx	;@0385A
	pop	cx	;@0385E
	push	cx	;@0385F
	mov	cx, 1	;@03860
	and	cx, 1	;@03863
	ror	cx, 1	;@03866
	and	word ptr es:[si+SG_LINK], 7FFFh	;@03868
	or	word ptr es:[si+SG_LINK], cx	;@0386E
	pop	cx	;@03872
@@3:	call	TASK_DATA	;@03873
	cmp	word ptr ds:[TASK_LDT_TOP], si	;@03876
	jae	@@4	;@0387A
	mov	word ptr ds:[TASK_LDT_TOP], si	;@0387C
@@4:	pop	ax	;@03880
	or	ax, 3	;@03881
	pop	es	;@03884
	pop	si	;@03885
	pop	ds	;@03886
	pop	bp	;@03887
	ret	10h	;@03888

; SYNC_PAIR_DESCRIPTOR: for the LDT entry of index AX (DS the LDT alias, ES the SEG_INFO table),
; its data/code pair's other entry (SG_LINK's index; none when 0) given the same limit, base,
; granularity bit and SG_SIZE (not the default size bit). (It was named DESCRIPTOR_CHAIN.)
SYNC_PAIR_DESCRIPTOR:	push	si	;@0388B
	push	di	;@0388C
	push	bx	;@0388D
	push	cx	;@0388E
	mov	si, ax	;@0388F
	shl	si, 3	;@03891
	mov	di, word ptr es:[si+SG_LINK]	;@03894
	and	di, 1FFFh	;@03898
	cmp	di, 0	;@0389C
	jne	@@1	;@0389F
	jmp	@@2	;@038A1
@@1:	shl	di, 3	;@038A4
	mov	bx, word ptr [si+D_LIMIT]	;@038A7
	mov	al, byte ptr [si+D_LIMIT_HI]	;@038A9
	and	ax, 0Fh	;@038AC
	add	bx, 1	;@038AF
	adc	ax, 0	;@038B2
	push	cx	;@038B5
	push	ax	;@038B6
	push	bx	;@038B7
	sub	bx, 1	;@038B8
	sbb	ax, 0	;@038BB
	mov	word ptr [di+D_LIMIT], bx	;@038BE
	mov	cl, byte ptr [di+D_LIMIT_HI]	;@038C0
	and	cl, 0F0h	;@038C3
	and	al, 0Fh	;@038C6
	or	cl, al	;@038C8
	mov	byte ptr [di+D_LIMIT_HI], cl	;@038CA
	pop	bx	;@038CD
	pop	ax	;@038CE
	pop	cx	;@038CF
	mov	bx, word ptr [si+D_BASE_LO]	;@038D0
	mov	al, byte ptr [si+D_BASE_MID]	;@038D3
	mov	ah, byte ptr [si+D_BASE_HI]	;@038D6
	mov	word ptr [di+D_BASE_LO], bx	;@038D9
	mov	byte ptr [di+D_BASE_MID], al	;@038DC
	mov	byte ptr [di+D_BASE_HI], ah	;@038DF
	mov	al, byte ptr [si+D_LIMIT_HI]	;@038E2
	shr	al, 7	;@038E5
	push	cx	;@038E8
	mov	cl, al	;@038E9
	shl	cl, 7	;@038EB
	and	byte ptr [di+D_LIMIT_HI], 7Fh	;@038EE
	or	byte ptr [di+D_LIMIT_HI], cl	;@038F2
	pop	cx	;@038F5
	mov	ax, word ptr es:[si+SG_SIZE_HI]	;@038F6
	mov	bx, word ptr es:[si+SG_SIZE_LO]	;@038FA
	mov	word ptr es:[di+SG_SIZE_HI], ax	;@038FE
	mov	word ptr es:[di+SG_SIZE_LO], bx	;@03902
@@2:	pop	cx	;@03906
	pop	bx	;@03907
	pop	di	;@03908
	pop	si	;@03909
	ret	;@0390A

CFS_LEFT	equ	-2	; the LDT entries still to look at
; HIGHEST_ALIAS_END: AX:BX = the highest end, as an offset in the segment at SI, of the aliases
; of it (entries whose SG_LINK has bit 13 and whose SG_FLAGS index is SI's): each alias's base
; less the segment's plus its DESCRIPTOR_LIMIT, the largest kept (compared signed); 0 when SI has
; none (SG_FLAGS bit 14 clear). RESIZE_SEGMENT refuses to shrink a segment below it (error 1Ah).
; (It was named COUNT_FREE_SELECTORS.)
HIGHEST_ALIAS_END:	push	cx	;@0390B
	push	si	;@0390C
	push	di	;@0390D
	push	bp	;@0390E
	mov	bp, sp	;@0390F
	sub	sp, 2	;@03911
	push	ds	;@03914
	call	TASK_DATA	;@03915
	mov	cx, word ptr ds:[TASK_LDT_TOP]	;@03918
	shr	cx, 3	;@0391C
	add	cx, 1	;@0391F
	mov	word ptr [bp+CFS_LEFT], cx	;@03922
	pop	ds	;@03925
	xor	ax, ax	;@03926
	xor	bx, bx	;@03928
	mov	cx, word ptr es:[si+SG_FLAGS]	;@0392A
	rol	cx, 2	;@0392D
	and	cx, 1	;@03930
	cmp	cx, 0	;@03933
	jne	@@1	;@03936
	jmp	@@7	;@03938
@@1:	shr	si, 3	;@0393B
	xor	di, di	;@0393E
@@2:	test	word ptr es:[di+SG_LINK], 2000h	;@03940
	jne	@@3	;@03946
	jmp	@@6	;@03948
@@3:	mov	cx, word ptr es:[di+SG_FLAGS]	;@0394B
	and	cx, 1FFFh	;@0394E
	cmp	cx, si	;@03952
	je	@@4	;@03954
	jmp	@@6	;@03956
@@4:	push	ax	;@03959
	push	bx	;@0395A
	shl	si, 3	;@0395B
	mov	bx, word ptr [si+D_BASE_LO]	;@0395E
	mov	al, byte ptr [si+D_BASE_MID]	;@03961
	mov	ah, byte ptr [si+D_BASE_HI]	;@03964
	shr	si, 3	;@03967
	push	ax	;@0396A
	push	bx	;@0396B
	mov	bx, word ptr [di+D_BASE_LO]	;@0396C
	mov	al, byte ptr [di+D_BASE_MID]	;@0396F
	mov	ah, byte ptr [di+D_BASE_HI]	;@03972
	pop	dx	;@03975
	pop	cx	;@03976
	sub	bx, dx	;@03977
	sbb	ax, cx	;@03979
	push	ax	;@0397B
	push	bx	;@0397C
	xchg	di, si	;@0397D
	call	DESCRIPTOR_LIMIT	;@0397F
	xchg	di, si	;@03982
	pop	dx	;@03984
	pop	cx	;@03985
	add	bx, dx	;@03986
	adc	ax, cx	;@03988
	pop	dx	;@0398A
	pop	cx	;@0398B
	cmp	cx, ax	;@0398C
	jne	@@5	;@0398E
	cmp	dx, bx	;@03990
	jbe	@@6	;@03992
	mov	bx, dx	;@03994
	jmp	short @@6	;@03996
@@5:	jl	@@6	;@03998
	mov	ax, cx	;@0399A
	mov	bx, dx	;@0399C
@@6:	add	di, 8	;@0399E
	dec	word ptr [bp+CFS_LEFT]	;@039A1
	je	@@7	;@039A4
	jmp	@@2	;@039A6
@@7:	mov	sp, bp	;@039A8
	pop	bp	;@039AA
	pop	di	;@039AB
	pop	si	;@039AC
	pop	cx	;@039AD
	ret	;@039AE

; RESIZE_SEGMENT_PARAS: INT21_4A_RESIZE_MEMORY's work: the segment FR_ES resized to FR_BX
; paragraphs (RESIZE_SEGMENT); AX 0, or the error with BX the size it could have in paragraphs.
; (It was named MAP_PHYSICAL.)
RESIZE_SEGMENT_PARAS:	mov	bx, word ptr [bp+FR_BX]	;@039AF
	mov	al, 4	;@039B2
	call	SHL_32	;@039B4
	mov	cx, word ptr [bp+FR_ES]	;@039B7
	call	@@2	;@039BA
	cmp	ax, 0	;@039BD
	je	@@1	;@039C0
	push	ax	;@039C2
	mov	ax, cx	;@039C3
	mov	bx, dx	;@039C5
	push	cx	;@039C7
	mov	cl, 4	;@039C8
	call	SHR_32_B	;@039CA
	pop	cx	;@039CD
	pop	ax	;@039CE
@@1:	ret	;@039CF
; RESIZE_SEGMENT: Resizes the memory behind selector CX to the byte size AX:BX, growing or
; shrinking its linear block and descriptor limit. Returns AX = 0 on success, or an error code
; (8 no memory, 9 or 1Ah invalid), with CX:DX the size or largest available. RESIZE_SEGMENT_PARAS also
; calls it as its @@2.
RESIZE_SEGMENT	equ	$	; (an equate: a label would end the routine's @@ scope)
RS_SIZE	equ	-4	; the size wanted (dword, AX:BX on entry), later the size set
RS_RECORDED_SIZE	equ	-8	; the size recorded in the task's descriptor table (dword; saved, not read)
RS_BASE	equ	-0Ch	; the segment's linear base (dword)
RS_PARAS	equ	-0Eh	; the new size in paragraphs (the DOS memory path)
@@2:	push	ds	;@039D0
	push	es	;@039D1
	push	si	;@039D2
	push	di	;@039D3
	push	bp	;@039D4
	mov	bp, sp	;@039D5
	sub	sp, 0Eh	;@039D7
	mov	word ptr [bp+RS_SIZE], bx	;@039DA
	mov	word ptr [bp+RS_SIZE+2], ax	;@039DD
	test	ax, 8000h	;@039E0
	je	@@4	;@039E3
	mov	ax, 8	;@039E5
@@3:	call	LARGEST_FREE_LESS_8K	;@039E8
	mov	cx, ax	;@039EB
	mov	dx, bx	;@039ED
	jmp	@@31	;@039EF
@@4:	mov	dx, ax	;@039F2
	or	dx, bx	;@039F4
	cmp	dx, 0	;@039F6
	jne	@@5	;@039F9
	mov	ax, 1Ah	;@039FB
	jmp	@@3	;@039FE
@@5:	sub	bx, 1	;@03A00
	sbb	ax, 0	;@03A03
	mov	dx, ax	;@03A06
	or	dx, bx	;@03A08
	cmp	dx, 0	;@03A0A
	jne	@@6	;@03A0D
	mov	ax, 1Ah	;@03A0F
	jmp	@@3	;@03A12
@@6:	mov	di, cx	;@03A14
	call	CHECK_LDT_SELECTOR	;@03A16
	cmp	ax, 0	;@03A19
	je	@@7	;@03A1C
	jmp	@@3	;@03A1E
@@7:	mov	ax, word ptr es:[si+SG_LINK]	;@03A20
	rol	ax, 2	;@03A24
	and	ax, 1	;@03A27
	cmp	ax, 0	;@03A2A
	je	@@8	;@03A2D
	mov	si, word ptr es:[si+SG_LINK]	;@03A2F
	and	si, 1FFFh	;@03A33
	shl	si, 3	;@03A37
@@8:	mov	ax, word ptr es:[si+SG_FLAGS]	;@03A3A
	rol	ax, 3	;@03A3D
	and	ax, 1	;@03A40
	cmp	ax, 0	;@03A43
	je	@@9	;@03A46
	jmp	@@23	;@03A48
@@9:	mov	ax, word ptr es:[si+SG_SIZE_HI]	;@03A4B
	mov	bx, word ptr es:[si+SG_SIZE_LO]	;@03A4F
	mov	word ptr [bp+RS_RECORDED_SIZE], bx	;@03A53
	mov	word ptr [bp+RS_RECORDED_SIZE+2], ax	;@03A56
	mov	bx, word ptr [si+D_BASE_LO]	;@03A59
	mov	al, byte ptr [si+D_BASE_MID]	;@03A5C
	mov	ah, byte ptr [si+D_BASE_HI]	;@03A5F
	mov	word ptr [bp+RS_BASE], bx	;@03A62
	mov	word ptr [bp+RS_BASE+2], ax	;@03A65
	call	DESCRIPTOR_LIMIT	;@03A68
	cmp	ax, word ptr [bp+RS_SIZE+2]	;@03A6B
	jne	@@10	;@03A6E
	cmp	bx, word ptr [bp+RS_SIZE]	;@03A70
@@10:	jne	@@11	;@03A73
	xor	ax, ax	;@03A75
	jmp	@@31	;@03A77
@@11:	jae	@@12	;@03A7A
	jmp	@@16	;@03A7C
@@12:	call	HIGHEST_ALIAS_END	;@03A7F
	cmp	ax, word ptr [bp+RS_SIZE+2]	;@03A82
	jne	@@13	;@03A85
	cmp	bx, word ptr [bp+RS_SIZE]	;@03A87
@@13:	jb	@@14	;@03A8A
	mov	ax, 1Ah	;@03A8C
	jmp	@@31	;@03A8F
@@14:	mov	bx, word ptr [bp+RS_SIZE]	;@03A92
	mov	ax, word ptr [bp+RS_SIZE+2]	;@03A95
	call	SET_SEGMENT_SIZE	;@03A98
	call	DESCRIPTOR_LIMIT	;@03A9B
	mov	word ptr [bp+RS_SIZE], bx	;@03A9E
	mov	word ptr [bp+RS_SIZE+2], ax	;@03AA1
	test	word ptr es:[si+SG_LINK], 8000h	;@03AA4
	jne	@@15	;@03AAA
	mov	bx, word ptr [bp+RS_BASE]	;@03AAC
	mov	ax, word ptr [bp+RS_BASE+2]	;@03AAF
	mov	cx, word ptr [bp+RS_SIZE+2]	;@03AB2
	mov	dx, word ptr [bp+RS_SIZE]	;@03AB5
	call	RESIZE_LINEAR	;@03AB8
@@15:	jmp	@@30	;@03ABB
@@16:	test	word ptr es:[si+SG_LINK], 8000h	;@03ABE
	je	@@17	;@03AC4
	jmp	@@20	;@03AC6
@@17:	mov	bx, word ptr [bp+RS_BASE]	;@03AC9
	mov	ax, word ptr [bp+RS_BASE+2]	;@03ACC
	mov	cx, word ptr [bp+RS_SIZE+2]	;@03ACF
	mov	dx, word ptr [bp+RS_SIZE]	;@03AD2
	call	RESIZE_LINEAR	;@03AD5
	cmp	ax, 0	;@03AD8
	jne	@@18	;@03ADB
	mov	bx, word ptr [bp+RS_SIZE]	;@03ADD
	mov	ax, word ptr [bp+RS_SIZE+2]	;@03AE0
	call	SET_SEGMENT_SIZE	;@03AE3
	xor	ax, ax	;@03AE6
	jmp	@@19	;@03AE8
@@18:	pop	bx	;@03AEB
	pop	ax	;@03AEC
	mov	ax, 8	;@03AED
@@19:	jmp	@@31	;@03AF0
@@20:	mov	di, word ptr es:[si+SG_FLAGS]	;@03AF3
	and	di, 1FFFh	;@03AF6
	shl	di, 3	;@03AFA
	mov	bx, word ptr [di+D_BASE_LO]	;@03AFD
	mov	al, byte ptr [di+D_BASE_MID]	;@03B00
	mov	ah, byte ptr [di+D_BASE_HI]	;@03B03
	push	ax	;@03B06
	push	bx	;@03B07
	mov	bx, word ptr [si+D_BASE_LO]	;@03B08
	mov	al, byte ptr [si+D_BASE_MID]	;@03B0B
	mov	ah, byte ptr [si+D_BASE_HI]	;@03B0E
	pop	dx	;@03B11
	pop	cx	;@03B12
	sub	bx, dx	;@03B13
	sbb	ax, cx	;@03B15
	push	ax	;@03B17
	push	bx	;@03B18
	xchg	di, si	;@03B19
	call	DESCRIPTOR_LIMIT	;@03B1B
	xchg	di, si	;@03B1E
	pop	dx	;@03B20
	pop	cx	;@03B21
	sub	bx, dx	;@03B22
	sbb	ax, cx	;@03B24
	cmp	ax, word ptr [bp+RS_SIZE+2]	;@03B26
	jne	@@21	;@03B29
	cmp	bx, word ptr [bp+RS_SIZE]	;@03B2B
@@21:	jae	@@22	;@03B2E
	mov	ax, 1Ah	;@03B30
	jmp	@@31	;@03B33
@@22:	mov	bx, word ptr [bp+RS_SIZE]	;@03B36
	mov	ax, word ptr [bp+RS_SIZE+2]	;@03B39
	call	SET_SEGMENT_SIZE	;@03B3C
	xor	ax, ax	;@03B3F
	jmp	@@31	;@03B41
@@23:	test	word ptr es:[si+SG_LINK], 8000h	;@03B44
	je	@@24	;@03B4A
	mov	ax, 9	;@03B4C
	jmp	@@3	;@03B4F
@@24:	mov	bx, word ptr [bp+RS_SIZE]	;@03B52
	mov	ax, word ptr [bp+RS_SIZE+2]	;@03B55
	add	bx, 0Fh	;@03B58
	adc	ax, 0	;@03B5B
	jb	@@25	;@03B5E
	and	bx, -10h	;@03B60
	mov	word ptr [bp+RS_SIZE], bx	;@03B63
	mov	word ptr [bp+RS_SIZE+2], ax	;@03B66
	push	cx	;@03B69
	mov	cl, 4	;@03B6A
	call	SHR_32_B	;@03B6C
	pop	cx	;@03B6F
	cmp	ax, 0	;@03B70
	je	@@26	;@03B73
@@25:	mov	ax, 1Ah	;@03B75
	jmp	@@31	;@03B78
@@26:	mov	word ptr [bp+RS_PARAS], bx	;@03B7B
	mov	es, word ptr cs:SEL_COMM_AREA	;@03B7E
	mov	bx, word ptr [si+D_BASE_LO]	;@03B83
	mov	al, byte ptr [si+D_BASE_MID]	;@03B86
	mov	ah, byte ptr [si+D_BASE_HI]	;@03B89
	push	cx	;@03B8C
	mov	cl, 4	;@03B8D
	call	SHR_32_B	;@03B8F
	pop	cx	;@03B92
	push	di	;@03B93
	mov	al, 5	;@03B94
	call	GET_PACKET	;@03B96
	mov	word ptr es:[di+PK_REQUEST], 4	;@03B99
	mov	word ptr es:[di+PK_FUNCTION], 17h	;@03B9F
	mov	ax, bx	;@03BA5
	mov	word ptr es:[di+PK_CX], ax	;@03BA7
	mov	word ptr es:[di+PK_AX], 4A00h	;@03BAB
	mov	ax, word ptr [bp+RS_PARAS]	;@03BB1
	mov	word ptr es:[di+PK_BX], ax	;@03BB4
	call	SEND_AND_WAIT	;@03BB8
	test	word ptr es:[di+PK_REG_FLAGS], 1	;@03BBB
	jne	@@27	;@03BC1
	xor	ax, ax	;@03BC3
	jmp	@@28	;@03BC5
@@27:	mov	cx, word ptr es:[di+PK_BX]	;@03BC8
	mov	ax, word ptr es:[di+PK_AX]	;@03BCC
@@28:	call	RELEASE_PACKET	;@03BD0
	pop	di	;@03BD3
	cmp	ax, 0	;@03BD4
	je	@@29	;@03BD7
	push	ax	;@03BD9
	mov	bx, cx	;@03BDA
	xor	ax, ax	;@03BDC
	mov	al, 4	;@03BDE
	call	SHL_32	;@03BE0
	mov	cx, ax	;@03BE3
	mov	dx, bx	;@03BE5
	pop	ax	;@03BE7
	jmp	@@31	;@03BE8
	jmp	@@30	;@03BEB
@@29:	xor	ax, ax	;@03BEE
	mov	al, 4	;@03BF0
	call	SHL_32	;@03BF2
	mov	word ptr es:[si+SG_SIZE_HI], ax	; a bug: ES is still the communication area (03B7E), so this stores into it, not into the task's SEG_INFO (SET_SEGMENT_SIZE below writes the right entry, but SYNC_PAIR_DESCRIPTOR at @@31 reads SG_LINK from the communication area too)	;@03BF5
	mov	word ptr es:[si+SG_SIZE_LO], bx	;@03BF9
	call	SET_SEGMENT_SIZE	;@03BFD
@@30:	xor	ax, ax	;@03C00
@@31:	push	ax	;@03C02
	mov	ax, si	;@03C03
	shr	ax, 3	;@03C05
	call	SYNC_PAIR_DESCRIPTOR	;@03C08
	pop	ax	;@03C0B
	mov	sp, bp	;@03C0C
	pop	bp	;@03C0E
	pop	di	;@03C0F
	pop	si	;@03C10
	pop	es	;@03C11
	pop	ds	;@03C12
	ret	;@03C13

; CHECK_SIZE_LIMIT: carry when AX:BX is 0 or beyond what a segment can hold (clear for 1 to
; 10000h).
CHECK_SIZE_LIMIT:	clc	;@03C14
	cmp	bx, 0	;@03C15
	jne	@@2	;@03C18
	cmp	ax, 1	;@03C1A
	je	@@1	;@03C1D
	jmp	@@3	;@03C1F
@@1:	jmp	@@4	;@03C22
	jmp	@@3	;@03C25	(a forward jmp: TASM writes it short, then a nop)
@@2:	cmp	ax, 0	;@03C28
	je	@@4	;@03C2B
@@3:	stc	;@03C2D
@@4:	ret	;@03C2E

; ALLOC_DOS_SEGMENT: a new LDT entry (ALLOC_SELECTORS; AX 15h and CX:DX 0 when none) given AX:BX
; bytes of conventional memory (ALLOC_DOS_BLOCK, with the frame's flags); BX the selector, CX the
; real mode segment. (It was named ALLOC_SEGMENT.)
ALLOC_DOS_SEGMENT:	push	si	;@03C2F
	mov	cx, ax	;@03C30
	mov	dx, bx	;@03C32
	mov	ax, 1	;@03C34
	call	ALLOC_SELECTORS	;@03C37
	cmp	ax, 0	;@03C3A
	je	@@1	;@03C3D
	xor	cx, cx	;@03C3F
	xor	dx, dx	;@03C41
	jmp	@@2	;@03C43
@@1:	mov	si, bx	;@03C46
	mov	ax, cx	;@03C48
	mov	bx, dx	;@03C4A
	mov	cx, word ptr [bp+FR_FLAGS]	;@03C4C
	call	ALLOC_DOS_BLOCK	;@03C4F
@@2:	pop	si	;@03C52
	ret	;@03C53

AM_SIZE	equ	-4	; the size rounded to paragraphs (dword)
AM_DOS_SEG	equ	-6	; the real mode segment the base allocated, returned in CX
AM_FLAGS	equ	-8	; CX on entry, passed in the request's PK_REG_FLAGS
; ALLOC_DOS_BLOCK: AX:BX bytes (rounded to paragraphs) of conventional memory from the base
; (request 4 function 3, DOS 48h; CX passed as the packet's flags) made the LDT entry SI: a data
; selector (92h) marked DOS memory with its SG_SIZE; AX 0, BX the selector, CX the real mode
; segment; else AX the DOS error and CX:DX the largest block in bytes. (It was named ALLOC_MEMORY.)
ALLOC_DOS_BLOCK:	push	ds	;@03C54
	push	es	;@03C55
	push	di	;@03C56
	push	bp	;@03C57
	mov	bp, sp	;@03C58
	sub	sp, 8	;@03C5A
	mov	word ptr [bp+AM_FLAGS], cx	;@03C5D
	mov	es, word ptr cs:SEL_COMM_AREA	;@03C60
	test	ax, 0FFF0h	;@03C65
	jne	@@1	;@03C68
	add	bx, 0Fh	;@03C6A
	adc	ax, 0	;@03C6D
	and	bx, -10h	;@03C70
	mov	word ptr [bp+AM_SIZE], bx	;@03C73
	mov	word ptr [bp+AM_SIZE+2], ax	;@03C76
	push	cx	;@03C79
	mov	cl, 4	;@03C7A
	call	SHR_32_B	;@03C7C
	pop	cx	;@03C7F
	cmp	ax, 0	;@03C80
	je	@@2	;@03C83
@@1:	mov	bx, 0FFFFh	;@03C85
@@2:	mov	al, 5	;@03C88
	call	GET_PACKET	;@03C8A
	mov	word ptr es:[di+PK_REQUEST], 4	;@03C8D
	mov	word ptr es:[di+PK_FUNCTION], 3	;@03C93
	mov	word ptr es:[di+PK_AX], 4800h	;@03C99
	mov	word ptr es:[di+PK_BX], bx	;@03C9F
	mov	ax, word ptr [bp+AM_FLAGS]	;@03CA3
	mov	word ptr es:[di+PK_REG_FLAGS], ax	;@03CA6
	call	SEND_AND_WAIT	;@03CAA
	test	word ptr es:[di+PK_REG_FLAGS], 1	;@03CAD
	jne	@@3	;@03CB3
	xor	ax, ax	;@03CB5
	mov	bx, word ptr es:[di+PK_AX]	;@03CB7
	jmp	@@4	;@03CBB
@@3:	mov	ax, word ptr es:[di+PK_AX]	;@03CBE
	mov	bx, word ptr es:[di+PK_BX]	;@03CC2
@@4:	call	RELEASE_PACKET	;@03CC6
	cmp	ax, 0	;@03CC9
	je	@@5	;@03CCC
	push	ax	;@03CCE
	mov	al, 4	;@03CCF
	call	SHL_32	;@03CD1
	mov	cx, ax	;@03CD4
	mov	dx, bx	;@03CD6
	pop	ax	;@03CD8
	jmp	@@6	;@03CD9
@@5:	mov	word ptr [bp+AM_DOS_SEG], bx	;@03CDC
	mov	al, 4	;@03CDF
	call	SHL_32	;@03CE1
	push	si	;@03CE4
	push	0FFFFh	;@03CE5
	push	ax	;@03CE7
	push	bx	;@03CE8
	mov	bx, word ptr [bp+AM_SIZE]	;@03CE9
	mov	ax, word ptr [bp+AM_SIZE+2]	;@03CEC
	push	ax	;@03CEF
	push	bx	;@03CF0
	push	92h	;@03CF1
	push	si	; MS_BIG: a bug: the LDT index again, so an odd index gets the 386 default size bit (MAKE_SELECTOR keeps bit 0); ALLOC_LINEAR_SEGMENT pushes 0 here	;@03CF4
	call	MAKE_SELECTOR	;@03CF5
	push	ax	;@03CF8
	push	cx	;@03CF9
	mov	cx, ax	;@03CFA
	call	DESCRIPTOR_ADDRESS	;@03CFC
	pop	cx	;@03CFF
	call	TASK_GDT_ALIAS	;@03D00
	push	cx	;@03D03
	mov	cx, 1	;@03D04
	and	cx, 1	;@03D07
	ror	cx, 3	;@03D0A
	and	word ptr es:[si+SG_FLAGS], 0DFFFh	;@03D0D
	or	word ptr es:[si+SG_FLAGS], cx	;@03D12
	pop	cx	;@03D15
	mov	bx, word ptr [bp+AM_SIZE]	;@03D16
	mov	ax, word ptr [bp+AM_SIZE+2]	;@03D19
	mov	word ptr es:[si+SG_SIZE_HI], ax	;@03D1C
	mov	word ptr es:[si+SG_SIZE_LO], bx	;@03D20
	pop	bx	;@03D24
	mov	cx, word ptr [bp+AM_DOS_SEG]	;@03D25
	xor	ax, ax	;@03D28
@@6:	mov	sp, bp	;@03D2A
	pop	bp	;@03D2C
	pop	di	;@03D2D
	pop	es	;@03D2E
	pop	ds	;@03D2F
	ret	;@03D30

; SELECTOR_FOR_LINEAR: a new LDT data selector (92h) for the existing memory at linear CX:DX
; (below 16 MB: CH 0, else error 19h), AX:BX bytes, marked DOS memory and not its own
; (FREE_SELECTOR frees no memory with it); AX 0, BX the selector, CX the address in paragraphs.
; Callers: INT21_E8 AL 3, INT21_88, INT21_65. A bug at 03D4D: with no free LDT entry add sp,8
; drops four words where two were pushed, so the pops and the ret go wrong. (It was named
; ALLOC_DOS_MEMORY.)
SELECTOR_FOR_LINEAR:	push	ds	;@03D31
	push	es	;@03D32
	push	si	;@03D33
	push	di	;@03D34
	cmp	ch, 0	;@03D35
	je	@@1	;@03D38
	mov	ax, 19h	;@03D3A
	jmp	@@3	;@03D3D
@@1:	push	ax	;@03D40
	push	bx	;@03D41
	mov	ax, 1	;@03D42
	call	ALLOC_SELECTORS	;@03D45
	cmp	ax, 0	;@03D48
	je	@@2	;@03D4B
	add	sp, 8	;@03D4D
	jmp	@@3	;@03D50
@@2:	mov	si, bx	;@03D53
	pop	bx	;@03D55
	pop	ax	;@03D56
	push	ax	;@03D57
	push	bx	;@03D58
	push	si	;@03D59
	push	0FFFFh	;@03D5A
	push	cx	;@03D5C
	push	dx	;@03D5D
	push	ax	;@03D5E
	push	bx	;@03D5F
	mov	ax, cx	;@03D60
	mov	bx, dx	;@03D62
	push	cx	;@03D64
	mov	cl, 4	;@03D65
	call	SHR_32_B	;@03D67
	pop	cx	;@03D6A
	mov	di, bx	;@03D6B
	push	92h	;@03D6D
	push	si	; MS_BIG: the same bug as ALLOC_DOS_BLOCK's at 03CF4 (the LDT index as the default size bit)	;@03D70
	call	MAKE_SELECTOR	;@03D71
	push	cx	;@03D74
	mov	cx, ax	;@03D75
	call	DESCRIPTOR_ADDRESS	;@03D77
	pop	cx	;@03D7A
	call	TASK_GDT_ALIAS	;@03D7B
	mov	cx, ax	;@03D7E
	push	cx	;@03D80
	mov	cx, 1	;@03D81
	and	cx, 1	;@03D84
	ror	cx, 3	;@03D87
	and	word ptr es:[si+SG_FLAGS], 0DFFFh	;@03D8A
	or	word ptr es:[si+SG_FLAGS], cx	;@03D8F
	pop	cx	;@03D92
	push	cx	;@03D93
	mov	cx, 1	;@03D94
	and	cx, 1	;@03D97
	ror	cx, 1	;@03D9A
	and	word ptr es:[si+SG_LINK], 7FFFh	;@03D9C
	or	word ptr es:[si+SG_LINK], cx	;@03DA2
	pop	cx	;@03DA6
	pop	bx	;@03DA7
	pop	ax	;@03DA8
	mov	word ptr es:[si+SG_SIZE_HI], ax	;@03DA9
	mov	word ptr es:[si+SG_SIZE_LO], bx	;@03DAD
	mov	bx, cx	;@03DB1
	mov	cx, di	;@03DB3
	xor	ax, ax	;@03DB5
@@3:	pop	di	;@03DB7
	pop	si	;@03DB8
	pop	es	;@03DB9
	pop	ds	;@03DBA
	ret	;@03DBB
; INT21_E8: INT 21h function E8h (from INT21_EXT_TABLE).
INT21_E8	equ	$
	push	es	;@03DBC
	mov	ax, word ptr [bp+FR_AX]	;@03DBD
	cmp	al, 0	;@03DC0
	jne	@@5	;@03DC2
	mov	ax, word ptr [bp+FR_CX]	;@03DC4
	mov	bx, word ptr [bp+FR_DX]	;@03DC7
	call	ALLOC_LINEAR_SEGMENT	;@03DCA
	cmp	ax, 0	;@03DCD
	je	@@4	;@03DD0
	call	LARGEST_FREE_LESS_8K	;@03DD2
	mov	word ptr [bp+FR_CX], cx	;@03DD5
	mov	word ptr [bp+FR_DX], dx	;@03DD8
@@4:	jmp	@@15	;@03DDB
@@5:	cmp	al, 1	;@03DDE
	jne	@@6	;@03DE0
	call	MAKE_SUB_ALIAS	;@03DE2
	jmp	@@15	;@03DE5
@@6:	cmp	al, 2	;@03DE8
	jne	@@9	;@03DEA
	mov	ax, word ptr [bp+FR_CX]	;@03DEC
	mov	bx, word ptr [bp+FR_DX]	;@03DEF
	call	ALLOC_DOS_SEGMENT	;@03DF2
	cmp	ax, 0	;@03DF5
	je	@@7	;@03DF8
	mov	word ptr [bp+FR_CX], cx	;@03DFA
	mov	word ptr [bp+FR_DX], dx	;@03DFD
	jmp	@@8	;@03E00
@@7:	mov	word ptr [bp+FR_BX], cx	;@03E03
@@8:	jmp	@@15	;@03E06
@@9:	cmp	al, 3	;@03E09
	jne	@@11	;@03E0B
	mov	ax, word ptr [bp+FR_CX]	;@03E0D
	mov	bx, word ptr [bp+FR_DX]	;@03E10
	mov	cx, word ptr [bp+FR_SI]	;@03E13
	mov	dx, word ptr [bp+FR_BX]	;@03E16
	call	SELECTOR_FOR_LINEAR	;@03E19
	cmp	ax, 0	;@03E1C
	jne	@@10	;@03E1F
	mov	word ptr [bp+FR_BX], cx	;@03E21
@@10:	jmp	@@15	;@03E24
@@11:	cmp	al, 4	;@03E27
	jne	@@12	;@03E29
	mov	ax, word ptr [bp+FR_CX]	;@03E2B
	mov	bx, word ptr [bp+FR_DX]	;@03E2E
	mov	cx, word ptr [bp+FR_BX]	;@03E31
	call	@@24	;@03E34
	jmp	@@15	;@03E37
@@12:	cmp	al, 5	;@03E3A
	jne	@@13	;@03E3C
	call	MAKE_SUB_ALIAS_PAIR	;@03E3E
	jmp	@@15	;@03E41
@@13:	cmp	al, 6	;@03E44
	jne	@@14	;@03E46
	call	@@17	;@03E48
	jmp	@@15	;@03E4B
@@14:	mov	ax, 1	;@03E4E
@@15:	pop	es	;@03E51
	cmp	ax, 0	;@03E52
	jne	@@16	;@03E55
	mov	word ptr [bp+FR_AX], bx	;@03E57
	and	word ptr [bp+FR_FLAGS], -2	;@03E5A
	ret	;@03E5E
	jmp	@@17	; (not reached)	;@03E5F
@@16:	or	word ptr [bp+FR_FLAGS], 1	;@03E62
	mov	word ptr [bp+FR_AX], ax	;@03E66
	ret	;@03E69
@@17:	push	ds	;@03E6A
	call	TASK_DATA	;@03E6B
	mov	si, 188h	;@03E6E
	mov	bx, 0	;@03E71
@@18:	cmp	bx, 8	;@03E74
	jge	@@19	;@03E77
	cmp	word ptr [bx+si], 0	;@03E79
	je	@@20	;@03E7C
	add	bx, 2	;@03E7E
	jmp	@@18	;@03E81
@@19:	jmp	@@23	;@03E83
@@20:	push	bx	;@03E86
	mov	cx, 1	;@03E87
	call	FIND_FREE_GDT	;@03E8A
	jb	@@23	;@03E8D
	or	ax, 3	;@03E8F
	push	ax	;@03E92
	xor	ax, ax	;@03E93
	mov	bx, word ptr [bp+FR_CX]	;@03E95
	call	ALLOC_MAPPED	;@03E98
	cmp	ax, 0	;@03E9B
	je	@@21	;@03E9E
	add	sp, 4	;@03EA0
	jmp	short @@23	;@03EA3
@@21:	pop	ax	;@03EA5
	pop	bx	;@03EA6
	push	ax	;@03EA7
	call	TASK_DATA	;@03EA8
	mov	word ptr [bx+TASK_RESERVED_SELS], ax	;@03EAB
	push	cx	;@03EAF
	mov	cx, ax	;@03EB0
	call	DESCRIPTOR_ADDRESS	;@03EB2
	pop	cx	;@03EB5
	mov	ax, cx	;@03EB6
	mov	bx, dx	;@03EB8
	mov	word ptr [si+D_BASE_LO], bx	;@03EBA
	mov	byte ptr [si+D_BASE_MID], al	;@03EBD
	mov	byte ptr [si+D_BASE_HI], ah	;@03EC0
	xor	ax, ax	;@03EC3
	mov	bx, word ptr [bp+FR_CX]	;@03EC5
	push	cx	;@03EC8
	push	ax	;@03EC9
	push	bx	;@03ECA
	sub	bx, 1	;@03ECB
	sbb	ax, 0	;@03ECE
	mov	word ptr [si+D_LIMIT], bx	;@03ED1
	mov	cl, byte ptr [si+D_LIMIT_HI]	;@03ED3
	and	cl, 0F0h	;@03ED6
	and	al, 0Fh	;@03ED9
	or	cl, al	;@03EDB
	mov	byte ptr [si+D_LIMIT_HI], cl	;@03EDD
	pop	bx	;@03EE0
	pop	ax	;@03EE1
	pop	cx	;@03EE2
	mov	byte ptr [si+D_ACCESS], 0F2h	;@03EE3
	pop	bx	;@03EE7
	xor	ax, ax	;@03EE8
@@22:	pop	ds	;@03EEA
	ret	;@03EEB
@@23:	or	word ptr [bp+FR_FLAGS], 1	;@03EEC
	mov	ax, 1	;@03EF0
	jmp	@@22	;@03EF3
@@24:	jmp	INT21_UNSUPPORTED	;@03EF5

CRM_PARENT	equ	4	; argument (ret 0Eh removes all 7 words): the parent index for both descriptors (MS_PARENT), FFFFh for none
CRM_INDEX	equ	6	; the LDT index of the data descriptor; the code descriptor takes the next
CRM_BIG	equ	8	; the code descriptor's default size bit (MS_BIG)
CRM_SIZE	equ	0Ah	; the size of both (dword)
CRM_BASE	equ	0Eh	; the linear base of both (dword)
; MAKE_DATA_CODE_PAIR: two descriptors with the same base and size made with MAKE_SELECTOR, a
; data segment (92h) at CRM_INDEX and a code segment (9Ah, its default size bit CRM_BIG) at the
; next index, each one's SG_LINK the other's index and the code one's bit 14 set (the second of
; the pair); returns AX the data selector (RPL 3). (It was named CALL_REAL_MODE.)
MAKE_DATA_CODE_PAIR:	push	bp	;@03EF8
	mov	bp, sp	;@03EF9
	push	es	;@03EFB
	push	ds	;@03EFC
	push	si	;@03EFD
	mov	bx, word ptr [bp+CRM_INDEX]	;@03EFE
	push	bx	;@03F01
	push	word ptr [bp+CRM_PARENT]	;@03F02
	push	word ptr [bp+CRM_BASE+2]	;@03F05
	push	word ptr [bp+CRM_BASE]	;@03F08
	push	word ptr [bp+CRM_SIZE+2]	;@03F0B
	push	word ptr [bp+CRM_SIZE]	;@03F0E
	push	92h	;@03F11
	push	0	;@03F14
	inc	bx	;@03F16
	push	bx	;@03F17
	push	word ptr [bp+CRM_PARENT]	;@03F18
	push	word ptr [bp+CRM_BASE+2]	;@03F1B
	push	word ptr [bp+CRM_BASE]	;@03F1E
	push	word ptr [bp+CRM_SIZE+2]	;@03F21
	push	word ptr [bp+CRM_SIZE]	;@03F24
	push	9Ah	;@03F27
	push	word ptr [bp+CRM_BIG]	;@03F2A
	call	MAKE_SELECTOR	;@03F2D
	call	MAKE_SELECTOR	;@03F30
	mov	bx, ax	;@03F33
	push	cx	;@03F35
	mov	cx, ax	;@03F36
	call	DESCRIPTOR_ADDRESS	;@03F38
	pop	cx	;@03F3B
	call	TASK_GDT_ALIAS	;@03F3C
	mov	cx, ax	;@03F3F
	shr	cx, 3	;@03F41
	inc	cx	;@03F44
	and	cx, 1FFFh	;@03F45
	and	word ptr es:[si+SG_LINK], 0E000h	;@03F49
	or	word ptr es:[si+SG_LINK], cx	;@03F4F
	dec	cx	;@03F53
	add	si, 8	;@03F54
	and	cx, 1FFFh	;@03F57
	and	word ptr es:[si+SG_LINK], 0E000h	;@03F5B
	or	word ptr es:[si+SG_LINK], cx	;@03F61
	push	cx	;@03F65
	mov	cx, 1	;@03F66
	and	cx, 1	;@03F69
	ror	cx, 2	;@03F6C
	and	word ptr es:[si+SG_LINK], 0BFFFh	;@03F6F
	or	word ptr es:[si+SG_LINK], cx	;@03F75
	pop	cx	;@03F79
	pop	si	;@03F7A
	pop	ds	;@03F7B
	pop	es	;@03F7C
	pop	bp	;@03F7D
	ret	0Eh	;@03F7E
; INT21_E7: INT 21h function E7h (from INT21_EXT_TABLE).
INT21_E7	equ	$
	push	ds	;@03F81
	push	es	;@03F82
	mov	ax, word ptr [bp+FR_BX]	;@03F83
	call	RETURN_ZERO_AX	; RETURN_ZERO_AX clears carry, so the jae always jumps: error 1Ch is never returned	;@03F86
	jae	@@1	;@03F89
	mov	ax, 1Ch	;@03F8B
	jmp	@@4	;@03F8E
@@1:	mov	si, ax	;@03F91
	call	ALLOC_SELECTOR_PAIR	;@03F93
	cmp	ax, 0	;@03F96
	je	@@2	;@03F99
	jmp	@@4	;@03F9B
@@2:	push	bx	;@03F9E
	mov	ax, word ptr [bp+FR_CX]	;@03F9F
	mov	bx, word ptr [bp+FR_DX]	;@03FA2
	call	ALLOC_LINEAR_ROUNDED	;@03FA5
	cmp	ax, 0	;@03FA8
	je	@@3	;@03FAB
	pop	bx	;@03FAD
	jmp	@@4	;@03FAE
@@3:	pop	bx	;@03FB1
	push	cx	;@03FB2
	push	dx	;@03FB3
	push	word ptr [bp+FR_CX]	;@03FB4
	push	word ptr [bp+FR_DX]	;@03FB7
	push	si	;@03FBA
	push	bx	;@03FBB
	push	0FFFFh	;@03FBC
	call	MAKE_DATA_CODE_PAIR	;@03FBE
	add	ax, 8	;@03FC1
	mov	word ptr [bp+FR_AX], ax	;@03FC4
	jmp	@@5	;@03FC7
@@4:	mov	word ptr [bp+FR_AX], ax	;@03FCA
	call	LARGEST_FREE_LESS_8K	;@03FCD
	mov	word ptr [bp+FR_CX], cx	;@03FD0
	mov	word ptr [bp+FR_DX], dx	;@03FD3
	or	word ptr [bp+FR_FLAGS], 1	;@03FD6
	jmp	@@6	;@03FDA
@@5:	and	word ptr [bp+FR_FLAGS], -2	;@03FDD
@@6:	pop	es	;@03FE1
	pop	ds	;@03FE2
	ret	;@03FE3

AS2_SIZE_HI	equ	-4	; AX on entry: the size's high word
AS2_SIZE_LO	equ	-2	; BX on entry: the size's low word
; ALLOC_LINEAR_SEGMENT: a new LDT data selector (92h) for AX:BX bytes of the kernel's linear memory
; (ALLOC_LINEAR_ROUNDED); AX 0 and BX the selector, else ALLOC_SELECTORS' or ALLOC_LINEAR_ROUNDED's
; error. (It was named ALLOC_SEGMENT_2.)
ALLOC_LINEAR_SEGMENT:	push	bp	;@03FE4
	mov	bp, sp	;@03FE5
	sub	sp, 4	;@03FE7
	mov	word ptr [bp+AS2_SIZE_LO], bx	;@03FEA
	mov	word ptr [bp+AS2_SIZE_HI], ax	;@03FED
	mov	ax, 1	;@03FF0
	call	ALLOC_SELECTORS	;@03FF3
	cmp	ax, 0	;@03FF6
	je	@@1	;@03FF9
	jmp	@@3	;@03FFB
@@1:	push	bx	;@03FFE
	mov	ax, word ptr [bp+AS2_SIZE_HI]	;@03FFF
	mov	bx, word ptr [bp+AS2_SIZE_LO]	;@04002
	call	ALLOC_LINEAR_ROUNDED	;@04005
	cmp	ax, 0	;@04008
	je	@@2	;@0400B
	pop	bx	;@0400D
	jmp	@@3	;@0400E
@@2:	push	0FFFFh	;@04011
	push	cx	;@04013
	push	dx	;@04014
	push	word ptr [bp+AS2_SIZE_HI]	;@04015
	push	word ptr [bp+AS2_SIZE_LO]	;@04018
	push	92h	;@0401B
	push	0	;@0401E
	call	MAKE_SELECTOR	;@04020
	mov	bx, ax	;@04023
	xor	ax, ax	;@04025
@@3:	mov	sp, bp	;@04027
	pop	bp	;@04029
	ret	;@0402A

; CHECK_DESCRIPTOR: AX 0 when DS is an LDT selector in use (CHECK_LDT_SELECTOR, whose error it
; returns otherwise) whose memory is not DOS memory (SG_FLAGS bit 13 of it, or of its pair's first
; when SG_LINK bit 14 is set), else 9; no carry. ES:SI is left at the SEG_INFO entry (the pair's
; first). DS is left as the task's LDT alias, with DS:SI the descriptor (CHECK_LDT_SELECTOR);
; MAKE_SUB_ALIAS relies on this.
CHECK_DESCRIPTOR:	push	di	;@0402B
	mov	di, ds	;@0402C
	call	CHECK_LDT_SELECTOR	;@0402E
	cmp	ax, 0	;@04031
	je	@@1	;@04034
	jmp	@@4	;@04036
@@1:	mov	ax, word ptr es:[si+SG_LINK]	;@04039
	rol	ax, 2	;@0403D
	and	ax, 1	;@04040
	cmp	ax, 0	;@04043
	je	@@2	;@04046
	mov	si, word ptr es:[si+SG_LINK]	;@04048
	and	si, 1FFFh	;@0404C
	shl	si, 3	;@04050
@@2:	mov	ax, word ptr es:[si+SG_FLAGS]	;@04053
	rol	ax, 3	;@04056
	and	ax, 1	;@04059
	cmp	ax, 0	;@0405C
	je	@@3	;@0405F
	mov	ax, 9	;@04061
	jmp	@@4	;@04064
@@3:	xor	ax, ax	;@04067
@@4:	pop	di	;@04069
	ret	;@0406A

; MAKE_SUB_ALIAS: INT21_E8 function 1: a new descriptor aliasing part of the caller's DS segment
; (checked by CHECK_DESCRIPTOR, errors 9 and 17h; its pair's first for a code half; SI its entry
; then; the frame's SI:BX the offset in it, CX:DX the size; error 1Ah when that passes the
; segment's SG_SIZE, compared signed), with the segment's access byte and default size bit and
; SI's index as its parent; BX the new selector; 15h when no LDT entry is free. (It was named
; SET_DESCRIPTOR, as its pair GET_DESCRIPTOR.)
MAKE_SUB_ALIAS:	push	ds	;@0406B
	push	es	;@0406C
	push	di	;@0406D
	push	si	;@0406E
	call	CHECK_DESCRIPTOR	;@0406F
	cmp	ax, 0	;@04072
	je	@@1	;@04075
	jmp	@@4	;@04077
@@1:	mov	ax, word ptr [bp+FR_SI]	;@0407A
	mov	bx, word ptr [bp+FR_BX]	;@0407D
	push	ax	;@04080
	push	bx	;@04081
	mov	ax, word ptr [bp+FR_CX]	;@04082
	mov	bx, word ptr [bp+FR_DX]	;@04085
	pop	dx	;@04088
	pop	cx	;@04089
	add	bx, dx	;@0408A
	adc	ax, cx	;@0408C
	push	ax	;@0408E
	push	bx	;@0408F
	mov	ax, word ptr es:[si+SG_SIZE_HI]	;@04090
	mov	bx, word ptr es:[si+SG_SIZE_LO]	;@04094
	pop	dx	;@04098
	pop	cx	;@04099
	sub	bx, dx	;@0409A
	sbb	ax, cx	;@0409C
	jge	@@2	;@0409E
	mov	ax, 1Ah	;@040A0
	jmp	@@4	;@040A3
@@2:	mov	ax, 1	;@040A6
	call	ALLOC_SELECTORS	;@040A9
	cmp	ax, 0	;@040AC
	je	@@3	;@040AF
	jmp	@@4	;@040B1
@@3:	push	bx	;@040B4
	shr	si, 3	;@040B5
	push	si	;@040B8
	shl	si, 3	;@040B9
	mov	bx, word ptr [si+D_BASE_LO]	;@040BC
	mov	al, byte ptr [si+D_BASE_MID]	;@040BF
	mov	ah, byte ptr [si+D_BASE_HI]	;@040C2
	push	ax	;@040C5
	push	bx	;@040C6
	mov	ax, word ptr [bp+FR_SI]	;@040C7
	mov	bx, word ptr [bp+FR_BX]	;@040CA
	pop	dx	;@040CD
	pop	cx	;@040CE
	add	bx, dx	;@040CF
	adc	ax, cx	;@040D1
	push	ax	;@040D3
	push	bx	;@040D4
	push	word ptr [bp+FR_CX]	;@040D5
	push	word ptr [bp+FR_DX]	;@040D8
	mov	al, byte ptr [si+D_ACCESS]	;@040DB
	push	ax	;@040DE
	mov	al, byte ptr [si+D_LIMIT_HI]	;@040DF
	shr	al, 6	;@040E2
	and	al, 1	;@040E5
	push	ax	;@040E7
	call	MAKE_SELECTOR	;@040E8
	mov	bx, ax	;@040EB
	xor	ax, ax	;@040ED
@@4:	pop	si	;@040EF
	pop	di	;@040F0
	pop	es	;@040F1
	pop	ds	;@040F2
	ret	;@040F3
GD_OFFSET	equ	-4	; after its own push bp at 04107: the offset in the segment (dword, the caller's SI:DI)
GD_SIZE	equ	-8	; the size (dword, the caller's CX:DX)
GD_BIG	equ	-0Ah	; the default size bit for the code descriptor (from RETURN_ZERO_AX: always 0)
GD_INDEX	equ	-0Ch	; the first index of the pair ALLOC_SELECTOR_PAIR found
; MAKE_SUB_ALIAS_PAIR: INT21_E8 function 5: as MAKE_SUB_ALIAS, but a data/code pair (through
; MAKE_DATA_CODE_PAIR) over the part of the segment given (the frame's SI:DI the offset, CX:DX the
; size), both with the segment as parent; BX the pair's code selector. (It was named
; GET_DESCRIPTOR.)
MAKE_SUB_ALIAS_PAIR:	push	ds	;@040F4
	push	es	;@040F5
	push	di	;@040F6
	push	si	;@040F7
	mov	ax, word ptr [bp+FR_CX]	;@040F8
	mov	bx, word ptr [bp+FR_DX]	;@040FB
	mov	cx, word ptr [bp+FR_SI]	;@040FE
	mov	dx, word ptr [bp+FR_DI]	;@04101
	mov	di, word ptr [bp+FR_BX]	;@04104
	push	bp	;@04107
	mov	bp, sp	;@04108
	sub	sp, 0Ch	;@0410A
	mov	word ptr [bp+GD_SIZE], bx	;@0410D
	mov	word ptr [bp+GD_SIZE+2], ax	;@04110
	mov	word ptr [bp+GD_OFFSET+2], cx	;@04113
	mov	word ptr [bp+GD_OFFSET], dx	;@04116
	mov	ax, di	;@04119
	call	RETURN_ZERO_AX	; as in INT21_E7: carry is always clear, error 1Ch is never returned, and GD_BIG is 0	;@0411B
	jae	@@1	;@0411E
	mov	ax, 1Ch	;@04120
	jmp	@@6	;@04123
@@1:	mov	word ptr [bp+GD_BIG], ax	;@04126
	call	CHECK_DESCRIPTOR	;@04129
	cmp	ax, 0	;@0412C
	je	@@2	;@0412F
	jmp	@@6	;@04131
@@2:	mov	bx, word ptr [bp+GD_OFFSET]	;@04134
	mov	ax, word ptr [bp+GD_OFFSET+2]	;@04137
	add	bx, word ptr [bp+GD_SIZE]	;@0413A
	adc	ax, word ptr [bp+GD_SIZE+2]	;@0413D
	push	ax	;@04140
	push	bx	;@04141
	mov	ax, word ptr es:[si+SG_SIZE_HI]	;@04142
	mov	bx, word ptr es:[si+SG_SIZE_LO]	;@04146
	pop	dx	;@0414A
	pop	cx	;@0414B
	cmp	ax, cx	;@0414C
	jne	@@3	;@0414E
	cmp	bx, dx	;@04150
@@3:	jae	@@4	;@04152
	mov	ax, 1Ah	;@04154
	jmp	@@6	;@04157
@@4:	call	ALLOC_SELECTOR_PAIR	;@0415A
	cmp	ax, 0	;@0415D
	je	@@5	;@04160
	jmp	@@6	;@04162
@@5:	mov	word ptr [bp+GD_INDEX], bx	;@04165
	mov	bx, word ptr [si+D_BASE_LO]	;@04168
	mov	al, byte ptr [si+D_BASE_MID]	;@0416B
	mov	ah, byte ptr [si+D_BASE_HI]	;@0416E
	add	bx, word ptr [bp+GD_OFFSET]	;@04171
	adc	ax, word ptr [bp+GD_OFFSET+2]	;@04174
	push	ax	;@04177
	push	bx	;@04178
	push	word ptr [bp+GD_SIZE+2]	;@04179
	push	word ptr [bp+GD_SIZE]	;@0417C
	push	word ptr [bp+GD_BIG]	;@0417F
	push	word ptr [bp+GD_INDEX]	;@04182
	shr	si, 3	;@04185
	push	si	;@04188
	call	MAKE_DATA_CODE_PAIR	;@04189
	add	ax, 8	;@0418C
	mov	bx, ax	;@0418F
	xor	ax, ax	;@04191
@@6:	mov	sp, bp	;@04193
	pop	bp	;@04195
	pop	si	;@04196
	pop	di	;@04197
	pop	es	;@04198
	pop	ds	;@04199
	ret	;@0419A
; INT21_EA: INT 21h function EAh (from INT21_EXT_TABLE). The div at 041EF overflows when the
; segment would take 10000h or more pieces of the step (a step under 100h on a large segment).
INT21_EA	equ	$
EA_PIECE_HI	equ	0	; locals at positive offsets (BP = SP after sub sp, 1Eh): the size of each piece (the caller's CX:DX), high word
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
	push	ds	;@0419B
	push	es	;@0419C
	push	di	;@0419D
	push	si	;@0419E
	mov	ax, word ptr [bp+FR_CX]	;@0419F
	mov	bx, word ptr [bp+FR_DX]	;@041A2
	mov	cx, word ptr [bp+FR_SI]	;@041A5
	mov	dx, word ptr [bp+FR_BX]	;@041A8
	push	bp	;@041AB
	sub	sp, 1Eh	;@041AC
	mov	bp, sp	;@041AF
	mov	word ptr [bp+EA_PIECE_HI], ax	;@041B1
	mov	word ptr [bp+EA_PIECE_LO], bx	;@041B4
	mov	word ptr [bp+EA_STEP_HI], cx	;@041B7
	mov	word ptr [bp+EA_STEP_LO], dx	;@041BA
	push	ax	;@041BD
	push	bx	;@041BE
	mov	ax, cx	;@041BF
	mov	bx, dx	;@041C1
	call	CHECK_SIZE_LIMIT	;@041C3
	jae	@@7	;@041C6
	pop	ax	;@041C8
	pop	ax	;@041C9
	mov	ax, 1Bh	;@041CA
	jmp	@@20	;@041CD
@@7:	pop	bx	;@041D0
	pop	ax	;@041D1
	call	CHECK_DESCRIPTOR	;@041D2
	cmp	ax, 0	;@041D5
	je	@@8	;@041D8
	jmp	@@20	;@041DA
@@8:	mov	ax, word ptr es:[si+SG_SIZE_HI]	;@041DD
	mov	bx, word ptr es:[si+SG_SIZE_LO]	;@041E1
	mov	dx, ax	;@041E5
	mov	ax, bx	;@041E7
	cmp	word ptr [bp+EA_STEP_HI], 0	;@041E9
	jne	@@10	;@041ED
	div	word ptr [bp+EA_STEP_LO]	;@041EF
	cmp	dx, 0	;@041F2
	je	@@9	;@041F5
	inc	ax	;@041F7
@@9:	jmp	@@12	;@041F8
@@10:	cmp	ax, 0	;@041FB
	je	@@11	;@041FE
	inc	dx	;@04200
@@11:	mov	ax, dx	;@04201
@@12:	push	ax	;@04203
	call	ALLOC_SELECTORS	;@04204
	cmp	ax, 0	;@04207
	je	@@13	;@0420A
	pop	ax	;@0420C
	jmp	@@20	;@0420D
@@13:	pop	ax	;@04210
	mov	word ptr [bp+EA_COUNT], ax	;@04211
	mov	word ptr [bp+EA_LEFT], ax	;@04214
	mov	word ptr [bp+EA_INDEX], bx	;@04217
	mov	bx, word ptr [si+D_BASE_LO]	;@0421A
	mov	al, byte ptr [si+D_BASE_MID]	;@0421D
	mov	ah, byte ptr [si+D_BASE_HI]	;@04220
	mov	word ptr [bp+EA_BASE_HI], ax	;@04223
	mov	word ptr [bp+EA_BASE_LO], bx	;@04226
	shr	si, 3	;@04229
	mov	word ptr [bp+EA_PARENT], si	;@0422C
	shl	si, 3	;@0422F
	mov	al, byte ptr [si+D_ACCESS]	;@04232
	mov	word ptr [bp+EA_ACCESS], ax	;@04235
	mov	al, byte ptr [si+D_LIMIT_HI]	;@04238
	shr	al, 6	;@0423B
	and	al, 1	;@0423E
	mov	word ptr [bp+EA_BIG], ax	;@04240
	mov	ax, word ptr es:[si+SG_SIZE_HI]	;@04243
	mov	bx, word ptr es:[si+SG_SIZE_LO]	;@04247
	mov	word ptr [bp+EA_REST_HI], ax	;@0424B
	mov	word ptr [bp+EA_REST_LO], bx	;@0424E
	mov	word ptr [bp+EA_FIRST], 0	;@04251
@@14:	push	word ptr [bp+EA_INDEX]	;@04256
	push	word ptr [bp+EA_PARENT]	;@04259
	push	word ptr [bp+EA_BASE_HI]	;@0425C
	push	word ptr [bp+EA_BASE_LO]	;@0425F
	mov	ax, word ptr [bp+EA_PIECE_HI]	;@04262
	mov	bx, word ptr [bp+EA_PIECE_LO]	;@04265
	push	ax	;@04268
	push	bx	;@04269
	mov	ax, word ptr [bp+EA_REST_HI]	;@0426A
	mov	bx, word ptr [bp+EA_REST_LO]	;@0426D
	pop	dx	;@04270
	pop	cx	;@04271
	sub	bx, dx	;@04272
	sbb	ax, cx	;@04274
	jge	@@15	;@04276
	push	word ptr [bp+EA_REST_HI]	;@04278
	push	word ptr [bp+EA_REST_LO]	;@0427B
	jmp	@@16	;@0427E
@@15:	push	word ptr [bp+EA_PIECE_HI]	;@04281
	push	word ptr [bp+EA_PIECE_LO]	;@04284
@@16:	push	word ptr [bp+EA_ACCESS]	;@04287
	push	word ptr [bp+EA_BIG]	;@0428A
	call	MAKE_SELECTOR	;@0428D
	cmp	word ptr [bp+EA_FIRST], 0	;@04290
	jne	@@17	;@04294
	mov	word ptr [bp+EA_FIRST], ax	;@04296
@@17:	dec	word ptr [bp+EA_LEFT]	;@04299
	jne	@@18	;@0429C
	jmp	@@19	;@0429E
@@18:	mov	ax, word ptr [bp+EA_BASE_HI]	;@042A1
	mov	bx, word ptr [bp+EA_BASE_LO]	;@042A4
	add	bx, word ptr [bp+EA_STEP_LO]	;@042A7
	adc	ax, word ptr [bp+EA_STEP_HI]	;@042AA
	mov	word ptr [bp+EA_BASE_HI], ax	;@042AD
	mov	word ptr [bp+EA_BASE_LO], bx	;@042B0
	mov	ax, word ptr [bp+EA_REST_HI]	;@042B3
	mov	bx, word ptr [bp+EA_REST_LO]	;@042B6
	sub	bx, word ptr [bp+EA_STEP_LO]	;@042B9
	sbb	ax, word ptr [bp+EA_STEP_HI]	;@042BC
	mov	word ptr [bp+EA_REST_HI], ax	;@042BF
	mov	word ptr [bp+EA_REST_LO], bx	;@042C2
	inc	word ptr [bp+EA_INDEX]	;@042C5
	jmp	@@14	;@042C8
@@19:	mov	ax, word ptr [bp+EA_FIRST]	;@042CA
	mov	bx, word ptr [bp+EA_COUNT]	;@042CD
	xor	cx, cx	;@042D0
	jmp	@@21	;@042D2
@@20:	mov	cx, 1	;@042D5
@@21:	add	sp, 1Eh	;@042D8
	pop	bp	;@042DB
	mov	word ptr [bp+FR_AX], ax	;@042DC
	mov	word ptr [bp+FR_BX], bx	;@042DF
	cmp	cx, 0	;@042E2
	jne	@@22	;@042E5
	and	word ptr [bp+FR_FLAGS], -2	;@042E7
	jmp	@@23	;@042EB
@@22:	or	word ptr [bp+FR_FLAGS], 1	;@042EE
@@23:	pop	si	;@042F2
	pop	di	;@042F3
	pop	es	;@042F4
	pop	ds	;@042F5
	ret	;@042F6
; INT21_ED: INT 21h function EDh (from INT21_EXT_TABLE).
INT21_ED	equ	$
	push	ds	;@042F7
	push	es	;@042F8
	mov	di, word ptr [bp+FR_BX]	;@042F9
	cmp	di, 0	;@042FC
	jne	@@24	;@042FF
	mov	word ptr [bp+FR_AX], 0	;@04301
	mov	word ptr [bp+FR_CX], 0	;@04306
	mov	word ptr [bp+FR_DX], 0	;@0430B
	mov	word ptr [bp+FR_SI], 0	;@04310
	mov	word ptr [bp+FR_BX], 0	;@04315
	jmp	@@33	;@0431A
@@24:	mov	ax, di	;@0431D
	shr	ax, 2	;@0431F
	and	ax, 1	;@04322
	cmp	ax, 0	;@04325
	jne	@@25	;@04328
	mov	ax, 17h	;@0432A
	jmp	@@34	;@0432D
@@25:	mov	ax, di	;@04330
	shr	ax, 3	;@04332
	push	cx	;@04335
	push	ds	;@04336
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@04337
	mov	cx, word ptr ds:[LDT_ENTRY_COUNT]	;@0433C
	cmp	ax, cx	;@04340
	pop	ds	;@04342
	pop	cx	;@04343
	jb	@@26	;@04344
	mov	ax, 9	;@04346
	jmp	@@34	;@04349
@@26:	push	cx	;@0434C
	mov	cx, di	;@0434D
	call	DESCRIPTOR_ADDRESS	;@0434F
	pop	cx	;@04352
	call	TASK_GDT_ALIAS	;@04353
	mov	ax, word ptr es:[si+SG_FLAGS]	;@04356
	rol	ax, 1	;@04359
	and	ax, 1	;@0435B
	cmp	ax, 0	;@0435E
	jne	@@28	;@04361
@@27:	mov	ax, 9	;@04363
	jmp	@@34	;@04366
@@28:	test	byte ptr [si+D_ACCESS], 80h	;@04369
	je	@@27	;@0436D
	mov	ax, word ptr es:[si+SG_SIZE_HI]	;@0436F
	mov	bx, word ptr es:[si+SG_SIZE_LO]	;@04373
	push	ax	;@04377
	push	bx	;@04378
	call	DESCRIPTOR_LIMIT	;@04379
	pop	dx	;@0437C
	pop	cx	;@0437D
	cmp	cx, ax	;@0437E
	jne	@@29	;@04380
	cmp	dx, bx	;@04382
	jbe	@@30	;@04384
	mov	bx, dx	;@04386
	jmp	short @@30	;@04388
@@29:	jl	@@30	;@0438A
	mov	ax, cx	;@0438C
	mov	bx, dx	;@0438E
@@30:	mov	word ptr [bp+FR_CX], ax	;@04390
	mov	word ptr [bp+FR_DX], bx	;@04393
	mov	bx, word ptr [si+D_BASE_LO]	;@04396
	mov	al, byte ptr [si+D_BASE_MID]	;@04399
	mov	ah, byte ptr [si+D_BASE_HI]	;@0439C
	mov	word ptr [bp+FR_SI], ax	;@0439F
	mov	word ptr [bp+FR_BX], bx	;@043A2
	mov	ax, word ptr es:[si+SG_FLAGS]	;@043A5
	rol	ax, 3	;@043A8
	and	ax, 1	;@043AB
	cmp	ax, 0	;@043AE
	je	@@31	;@043B1
	mov	word ptr [bp+FR_AX], 2	;@043B3
	jmp	@@33	;@043B8
@@31:	test	word ptr es:[si+SG_LINK], 2000h	;@043BB
	je	@@32	;@043C1
	mov	word ptr [bp+FR_AX], 1	;@043C3
	mov	di, word ptr es:[si+SG_FLAGS]	;@043C8
	and	di, 1FFFh	;@043CB
	mov	ax, di	;@043CF
	shl	ax, 1	;@043D1
	or	ax, 1	;@043D3
	shl	ax, 2	;@043D6
	or	ax, 3	;@043D9
	mov	word ptr [bp+FR_DI], ax	;@043DC
	shl	di, 3	;@043DF
	mov	bx, word ptr [di+D_BASE_LO]	;@043E2
	mov	al, byte ptr [di+D_BASE_MID]	;@043E5
	mov	ah, byte ptr [di+D_BASE_HI]	;@043E8
	push	ax	;@043EB
	push	bx	;@043EC
	mov	bx, word ptr [si+D_BASE_LO]	;@043ED
	mov	al, byte ptr [si+D_BASE_MID]	;@043F0
	mov	ah, byte ptr [si+D_BASE_HI]	;@043F3
	pop	dx	;@043F6
	pop	cx	;@043F7
	sub	bx, dx	;@043F8
	sbb	ax, cx	;@043FA
	mov	word ptr [bp+FR_SI], ax	;@043FC
	mov	word ptr [bp+FR_BX], bx	;@043FF
	jmp	@@33	;@04402
@@32:	mov	word ptr [bp+FR_AX], 0	;@04405
@@33:	and	word ptr [bp+FR_FLAGS], -2	;@0440A
	jmp	@@35	;@0440E
@@34:	mov	word ptr [bp+FR_AX], ax	;@04411
	or	word ptr [bp+FR_FLAGS], 1	;@04414
@@35:	pop	es	;@04418
	pop	ds	;@04419
	ret	;@0441A
MB_DELTA	equ	-4	; @@36 (moves the base of the descriptor at SI and of its aliases): the amount added to the base (dword, AX:BX on entry)
@@36:	push	bp	;@0441B
	mov	bp, sp	;@0441C
	sub	sp, 4	;@0441E
	push	cx	;@04421
	push	si	;@04422
	push	di	;@04423
	mov	word ptr [bp+MB_DELTA+2], ax	;@04424
	mov	word ptr [bp+MB_DELTA], bx	;@04427
	mov	cx, word ptr es:[si+SG_FLAGS]	;@0442A
	rol	cx, 2	;@0442D
	and	cx, 1	;@04430
	cmp	cx, 0	;@04433
	jne	@@37	;@04436
	jmp	@@40	;@04438
@@37:	xor	di, di	;@0443B
	shr	si, 3	;@0443D
	push	ds	;@04440
	call	TASK_DATA	;@04441
	mov	cx, word ptr ds:[TASK_LDT_TOP]	;@04444
	shr	cx, 3	;@04448
	add	cx, 1	;@0444B
	pop	ds	;@0444E
@@38:	add	di, 8	;@0444F
	test	word ptr es:[di+SG_LINK], 2000h	;@04452
	je	@@39	;@04458
	mov	bx, word ptr es:[di+SG_FLAGS]	;@0445A
	and	bx, 1FFFh	;@0445D
	cmp	bx, si	;@04461
	jne	@@39	;@04463
	mov	ax, word ptr [bp+MB_DELTA+2]	;@04465
	mov	bx, word ptr [bp+MB_DELTA]	;@04468
	push	si	;@0446B
	mov	si, di	;@0446C
	call	@@36	;@0446E
	pop	si	;@04471
@@39:	loop	@@38	;@04472
@@40:	mov	ax, word ptr [bp+MB_DELTA+2]	;@04474
	mov	bx, word ptr [bp+MB_DELTA]	;@04477
	push	ax	;@0447A
	push	bx	;@0447B
	mov	bx, word ptr [si+D_BASE_LO]	;@0447C
	mov	al, byte ptr [si+D_BASE_MID]	;@0447F
	mov	ah, byte ptr [si+D_BASE_HI]	;@04482
	pop	dx	;@04485
	pop	cx	;@04486
	add	bx, dx	;@04487
	adc	ax, cx	;@04489
	mov	word ptr [si+D_BASE_LO], bx	;@0448B
	mov	byte ptr [si+D_BASE_MID], al	;@0448E
	mov	byte ptr [si+D_BASE_HI], ah	;@04491
	mov	ax, si	;@04494
	shr	ax, 3	;@04496
	call	SYNC_PAIR_DESCRIPTOR	;@04499
	pop	di	;@0449C
	pop	si	;@0449D
	pop	cx	;@0449E
	mov	sp, bp	;@0449F
	pop	bp	;@044A1
	ret	;@044A2
; SET_ALIAS_BASE: INT 21h function E9h, AL 6: moves the alias descriptor at SI to AX:BX after
; checking that it still fits inside its parent segment, and its own aliases with it (@@36).
; Returns AX 9 if SI is not an alias, 1Ah if it would pass the parent's end, else adjusts the base
; by the difference. Two bugs: the check takes AX:BX as an offset in the parent (044C1), the move
; as a linear base (044EF); and @@36 shifts SI right by 3 (0443D) for a descriptor with aliases and
; does not shift it back before patching [si+D_BASE_*], so the wrong descriptor is changed.
SET_ALIAS_BASE	equ	$	; (an equate: a label would end the routine's @@ scope)
SAB_BASE	equ	-4	; AX:BX on entry: the base wanted (dword)
	push	bp	;@044A3
	mov	bp, sp	;@044A4
	sub	sp, 4	;@044A6
	test	word ptr es:[si+SG_LINK], 2000h	;@044A9
	jne	@@41	;@044AF
	mov	ax, 9	;@044B1
	jmp	@@43	;@044B4
@@41:	mov	di, word ptr es:[si+SG_FLAGS]	;@044B7
	and	di, 1FFFh	;@044BA
	shl	di, 3	;@044BE
	mov	word ptr [bp+SAB_BASE+2], ax	;@044C1
	mov	word ptr [bp+SAB_BASE], bx	;@044C4
	push	ax	;@044C7
	push	bx	;@044C8
	mov	ax, word ptr es:[si+SG_SIZE_HI]	;@044C9
	mov	bx, word ptr es:[si+SG_SIZE_LO]	;@044CD
	pop	dx	;@044D1
	pop	cx	;@044D2
	add	bx, dx	;@044D3
	adc	ax, cx	;@044D5
	push	ax	;@044D7
	push	bx	;@044D8
	mov	ax, word ptr es:[di+SG_SIZE_HI]	;@044D9
	mov	bx, word ptr es:[di+SG_SIZE_LO]	;@044DD
	pop	dx	;@044E1
	pop	cx	;@044E2
	sub	bx, dx	;@044E3
	sbb	ax, cx	;@044E5
	jge	@@42	;@044E7
	mov	ax, 1Ah	;@044E9
	jmp	@@43	;@044EC
@@42:	mov	bx, word ptr [si+D_BASE_LO]	;@044EF
	mov	al, byte ptr [si+D_BASE_MID]	;@044F2
	mov	ah, byte ptr [si+D_BASE_HI]	;@044F5
	push	ax	;@044F8
	push	bx	;@044F9
	mov	ax, word ptr [bp+SAB_BASE+2]	;@044FA
	mov	bx, word ptr [bp+SAB_BASE]	;@044FD
	pop	dx	;@04500
	pop	cx	;@04501
	sub	bx, dx	;@04502
	sbb	ax, cx	;@04504
	call	@@36	;@04506
@@43:	mov	sp, bp	;@04509
	pop	bp	;@0450B
	ret	;@0450C
; SET_SELECTOR_ATTRIBUTES: INT 21h function E9h (from INT21_EXT_TABLE): the LDT selector BX changed
; by the caller's AL: 1 a code segment (access FAh), 2 a data segment (F2h), 3 and 4 the default
; size bit cleared or set, 5 resized to CX:DX (RESIZE_SEGMENT; on failure CX:DX the largest
; available), 6 an alias moved to CX:DX (SET_ALIAS_BASE); others error 14h. Errors in AX with
; carry: 9 (null, index past LDT_ENTRY_COUNT, not in use) or 17h (a GDT selector). A bug: the index
; test is jle (0453E), so index 1000h passes and the SEG_INFO read at 04558 faults past the table.
SET_SELECTOR_ATTRIBUTES:	push	ds	;@0450D
	push	es	;@0450E
	push	si	;@0450F
	push	di	;@04510
	mov	bx, word ptr [bp+FR_BX]	;@04511
	cmp	bx, 0	;@04514
	jne	@@1	;@04517
	mov	ax, 9	;@04519
	jmp	near ptr @@12	;@0451C
@@1:	mov	ax, bx	;@0451F
	shr	ax, 2	;@04521
	and	ax, 1	;@04524
	cmp	ax, 0	;@04527
	jne	@@2	;@0452A
	mov	ax, 17h	;@0452C
	jmp	near ptr @@12	;@0452F
@@2:	mov	ax, bx	;@04532
	shr	ax, 3	;@04534
	push	cx	;@04537
	push	ds	;@04538
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@04539
	mov	cx, word ptr ds:[LDT_ENTRY_COUNT]	;@0453E
	cmp	ax, cx	;@04542
	pop	ds	;@04544
	pop	cx	;@04545
	jle	@@3	;@04546
	mov	ax, 9	;@04548
	jmp	near ptr @@12	;@0454B
@@3:	push	cx	;@0454E
	mov	cx, bx	;@0454F
	call	DESCRIPTOR_ADDRESS	;@04551
	pop	cx	;@04554
	call	TASK_GDT_ALIAS	;@04555
	mov	ax, word ptr es:[si+SG_FLAGS]	;@04558
	rol	ax, 1	;@0455B
	and	ax, 1	;@0455D
	cmp	ax, 0	;@04560
	jne	@@4	;@04563
	mov	ax, 9	;@04565
	jmp	near ptr @@12	;@04568
@@4:	mov	ax, word ptr [bp+FR_AX]	;@0456B
	cmp	al, 1	;@0456E
	jne	@@5	;@04570
	mov	byte ptr [si+D_ACCESS], -6	;@04572
	xor	ax, ax	;@04576
	jmp	@@12	;@04578
@@5:	cmp	al, 2	;@0457B
	jne	@@6	;@0457D
	mov	byte ptr [si+D_ACCESS], -0Eh	;@0457F
	xor	ax, ax	;@04583
	jmp	@@12	;@04585
@@6:	cmp	al, 3	;@04588
	jne	@@7	;@0458A
	push	cx	;@0458C
	mov	cl, 0	;@0458D
	and	cl, 1	;@0458F
	shl	cl, 6	;@04592
	and	byte ptr [si+D_LIMIT_HI], -41h	;@04595
	or	byte ptr [si+D_LIMIT_HI], cl	;@04599
	pop	cx	;@0459C
	xor	ax, ax	;@0459D
	jmp	@@12	;@0459F
@@7:	cmp	al, 4	;@045A2
	jne	@@8	;@045A4
	push	cx	;@045A6
	mov	cl, 1	;@045A7
	and	cl, 1	;@045A9
	shl	cl, 6	;@045AC
	and	byte ptr [si+D_LIMIT_HI], -41h	;@045AF
	or	byte ptr [si+D_LIMIT_HI], cl	;@045B3
	pop	cx	;@045B6
	xor	ax, ax	;@045B7
	jmp	@@12	;@045B9
@@8:	cmp	al, 5	;@045BC
	jne	@@10	;@045BE
	mov	cx, word ptr [bp+FR_BX]	;@045C0
	mov	ax, word ptr [bp+FR_CX]	;@045C3
	mov	bx, word ptr [bp+FR_DX]	;@045C6
	call	RESIZE_SEGMENT	;@045C9
	cmp	ax, 0	;@045CC
	je	@@9	;@045CF
	mov	word ptr [bp+FR_CX], cx	;@045D1
	mov	word ptr [bp+FR_DX], dx	;@045D4
@@9:	jmp	@@12	;@045D7
@@10:	cmp	al, 6	;@045DA
	jne	@@11	;@045DC
	mov	ax, word ptr [bp+FR_CX]	;@045DE
	mov	bx, word ptr [bp+FR_DX]	;@045E1
	call	SET_ALIAS_BASE	;@045E4
	jmp	@@12	;@045E7
@@11:	mov	ax, 14h	;@045EA
@@12:	cmp	ax, 0	;@045ED
	je	@@13	;@045F0
	mov	word ptr [bp+FR_AX], ax	;@045F2
	or	word ptr [bp+FR_FLAGS], 1	;@045F5
	jmp	@@14	;@045F9
@@13:	and	word ptr [bp+FR_FLAGS], -2	;@045FC
@@14:	pop	di	;@04600
	pop	si	;@04601
	pop	es	;@04602
	pop	ds	;@04603
	ret	;@04604

; SET_SEGMENT_SIZE: the segment at SI given the size AX:BX: its SEG_INFO entry (ES:SI,
; TASK_GDT_ALIAS) gets SG_SIZE rounded up to a paragraph, and its descriptor (DS:SI) the limit for
; the size itself (SET_DESCRIPTOR_LIMIT_BODY: capped at 64K).
SET_SEGMENT_SIZE:	push	bp	;@04605
	mov	bp, sp	;@04606
	push	es	;@04608
	call	TASK_GDT_ALIAS	;@04609
	push	ax	;@0460C
	push	bx	;@0460D
	add	bx, 0Fh	;@0460E
	adc	ax, 0	;@04611
	and	bx, -10h	;@04614
	mov	word ptr es:[si+SG_SIZE_HI], ax	;@04617
	mov	word ptr es:[si+SG_SIZE_LO], bx	;@0461B
	pop	bx	;@0461F
	pop	ax	;@04620
	call	SET_DESCRIPTOR_LIMIT_BODY	;@04621
	pop	es	;@04624
	mov	sp, bp	;@04625
	pop	bp	;@04627
	ret	;@04628

; SET_DESCRIPTOR_LIMIT, SET_DESCRIPTOR_LIMIT_BODY: the descriptor at DS:SI given the limit for the
; size AX:BX (0 taken as 1, a size of 10000h or more capped at 10000h); AX:BX is given back capped.
; (It was named ROUND_SIZE.)
SET_DESCRIPTOR_LIMIT:	push	bp	;@04629
	mov	bp, sp	;@0462A
	call	SET_DESCRIPTOR_LIMIT_BODY	;@0462C
	mov	sp, bp	;@0462F
	pop	bp	;@04631
	ret	;@04632
; SET_DESCRIPTOR_LIMIT_BODY: SET_DESCRIPTOR_LIMIT's work, without its BP frame (SET_SEGMENT_SIZE
; calls it). The code after its ret (0466E, no label) is not reached. (It was named
; ROUND_SIZE_BODY.)
SET_DESCRIPTOR_LIMIT_BODY:	push	bp	;@04633
	mov	bp, sp	;@04634
	push	cx	;@04636
	cmp	bx, 0	;@04637
	jne	@@1	;@0463A
	cmp	ax, 0	;@0463C
	jne	@@1	;@0463F
	mov	bx, 1	;@04641
@@1:	cmp	ax, 0	;@04644
	je	@@2	;@04647
	mov	ax, 1	;@04649
	xor	bx, bx	;@0464C
@@2:	push	cx	;@0464E
	push	ax	;@0464F
	push	bx	;@04650
	sub	bx, 1	;@04651
	sbb	ax, 0	;@04654
	mov	word ptr [si+D_LIMIT], bx	;@04657
	mov	cl, byte ptr [si+D_LIMIT_HI]	;@04659
	and	cl, 0F0h	;@0465C
	and	al, 0Fh	;@0465F
	or	cl, al	;@04661
	mov	byte ptr [si+D_LIMIT_HI], cl	;@04663
	pop	bx	;@04666
	pop	ax	;@04667
	pop	cx	;@04668
	pop	cx	;@04669
	mov	sp, bp	;@0466A
	pop	bp	;@0466C
	ret	;@0466D
	push	es	;@0466E
	push	cx	;@0466F
	xor	ax, ax	;@04670
	mov	bx, cx	;@04672
	call	ALLOC_LINEAR_SEGMENT	;@04674
	cmp	ax, 0	;@04677
	jne	@@3	;@0467A
	mov	ds, bx	;@0467C
	jmp	@@4	;@0467E
@@3:	mov	ax, 8	;@04681
@@4:	pop	cx	;@04684
	pop	es	;@04685
	ret	;@04686

; CHECK_LDT_SELECTOR: AX 0 when DI is an LDT selector in use, else 17h (a GDT selector) or 9 (null,
; past TASK_LDT_TOP, or not in use); carry is not a result (it is set on the past-TASK_LDT_TOP
; path). DS:SI is left at its descriptor (DESCRIPTOR_ADDRESS) and ES:SI at its SEG_INFO entry.
CHECK_LDT_SELECTOR:	or	di, di	;@04687
	je	@@2	;@04689
	mov	ax, di	;@0468B
	shr	ax, 2	;@0468D
	and	ax, 1	;@04690
	cmp	ax, 0	;@04693
	jne	@@1	;@04696
	mov	ax, 17h	;@04698
	ret	;@0469B
@@1:	push	cx	;@0469C
	mov	cx, di	;@0469D
	call	DESCRIPTOR_ADDRESS	;@0469F
	pop	cx	;@046A2
	call	TASK_GDT_ALIAS	;@046A3
	push	ds	;@046A6
	call	TASK_DATA	;@046A7
	cmp	word ptr ds:[TASK_LDT_TOP], si	;@046AA
	pop	ds	;@046AE
	jb	@@2	;@046AF
	mov	ax, word ptr es:[si+SG_FLAGS]	;@046B1
	rol	ax, 1	;@046B4
	and	ax, 1	;@046B6
	je	@@2	;@046B9
	xor	ax, ax	;@046BB
	ret	;@046BD
@@2:	mov	ax, 9	;@046BE
	ret	;@046C1

; IS_RESERVED_SELECTOR: AX 0 when DI is one of the task's 4 reserved selectors (TASK_RESERVED_SELS,
; the words at 188h that INT21_E8 function 6 fills), else FFFFh.
IS_RESERVED_SELECTOR:	push	ds	;@046C2
	push	es	;@046C3
	push	si	;@046C4
	push	di	;@046C5
	push	bx	;@046C6
	call	TASK_DATA	;@046C7
	mov	si, 188h	;@046CA
	xor	bx, bx	;@046CD
@@1:	cmp	bx, 8	;@046CF
	jge	@@3	;@046D2
	cmp	word ptr [bx+si], di	;@046D4
	jne	@@2	;@046D6
	xor	ax, ax	;@046D8
	jmp	@@4	;@046DA
@@2:	add	bx, 2	;@046DD
	jmp	@@1	;@046E0
@@3:	mov	ax, 0FFFFh	;@046E2
@@4:	pop	bx	;@046E5
	pop	di	;@046E6
	pop	si	;@046E7
	pop	es	;@046E8
	pop	ds	;@046E9
	ret	;@046EA

; RETURN_ZERO_AX: AX = 0.
RETURN_ZERO_AX:	xor	ax, ax	;@046EB
	ret	;@046ED
	db	0, 0	;@046EE

; RETURN_ERROR_8: error 8 in the caller's frame, its carry set (INT21_4B_EXEC refuses the
; load-overlay form, AL 3, with it). (It was named ERROR_BAD_SELECTOR.)
RETURN_ERROR_8:	mov	word ptr [bp+FR_AX], 8	;@046F0
	or	word ptr [bp+FR_FLAGS], 1	;@046F5
	ret	;@046F9
	db	6 dup (0)	;@046FA

SR_NEW_TASK	equ	-1	; byte: AL on entry, nonzero to create the client task (CREATE_TASK)
; LOAD_PROGRAM: the program named at 1ADh loaded (not started: RUN_TASK_REQUEST functions 4 and 5
; run it): the exit reason, load error, COMM_MAP_LOCK and client TSS cleared, the client task made
; (CREATE_TASK) when AL is nonzero, FIX_SELECTOR_FAULT_ON cleared, the INT 20h gate set, the file
; opened (OPEN_PROGRAM_FILE) and its kind found (IDENTIFY_PROGRAM), INSTALL_INT68_GATES, the loader
; for kinds 5 to 8 run (others: error 16h), and on any failure the client task destroyed; AX =
; COMM_EXIT_REASON (0 when loaded). Callers: RUN_TASK_REQUEST function 3 and INT21_4B_RUN_CHILD,
; both with AL 1. (It was named START_REQUEST.)
LOAD_PROGRAM:	push	bx	;@04700
	push	cx	;@04701
	push	dx	;@04702
	push	si	;@04703
	push	di	;@04704
	push	bp	;@04705
	mov	bp, sp	;@04706
	sub	sp, 1	;@04708
	mov	byte ptr [bp+SR_NEW_TASK], al	;@0470B
	mov	word ptr es:[COMM_EXIT_REASON], 0	;@0470E
	mov	byte ptr es:[COMM_LOAD_ERROR], 0	;@04715
	mov	word ptr es:[COMM_MAP_LOCK], 0	;@0471B
	mov	word ptr es:[COMM_CLIENT_TSS], 0	;@04722
	cmp	byte ptr [bp+SR_NEW_TASK], 0	;@04729
	je	@@2	;@0472D
	call	CREATE_TASK	;@0472F
	jae	@@1	;@04732
	jmp	@@11	;@04734
@@1:	mov	word ptr es:[COMM_CLIENT_TSS], ax	;@04737
@@2:	push	es	;@0473B
	mov	es, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@0473C
	xor	ax, ax	;@04741
	mov	word ptr es:[FIX_SELECTOR_FAULT_ON], ax	;@04743
	pop	es	;@04747
	mov	ax, 60h	;@04748
	mov	ds, ax	;@0474B
	mov	word ptr ds:[IDT_INT20_SELECTOR], 0A3h	;@0474D
	mov	ax, es	;@04753
	mov	ds, ax	;@04755
	call	OPEN_PROGRAM_FILE	;@04757
	cmp	ax, 0	;@0475A
	je	@@3	;@0475D
	mov	byte ptr es:[COMM_LOAD_ERROR], al	;@0475F
	mov	word ptr es:[COMM_EXIT_REASON], 15h	;@04763
	jmp	@@12	;@0476A
@@3:	call	IDENTIFY_PROGRAM	;@0476D
	jae	@@4	;@04770
	jmp	@@11	;@04772
@@4:	mov	ax, word ptr es:[COMM_PROGRAM_TYPE]	;@04775
	cmp	byte ptr [bp+SR_NEW_TASK], 0	;@04779
	je	@@5	;@0477D
	call	CLEAR_VECTOR_THUNKS	;@0477F
@@5:	mov	si, offset KD_INT68_GATES	;@04782
	call	INSTALL_INT68_GATES	;@04785
	cmp	ax, 5	;@04788
	jne	@@6	;@0478B
	call	LOAD_PX_TASK	;@0478D
	jmp	@@10	;@04790
@@6:	cmp	ax, 6	;@04793
	jne	@@7	;@04796
	call	LOAD_YO_TASK	;@04798
	jmp	@@10	;@0479B
@@7:	cmp	ax, 7	;@0479E
	jne	@@8	;@047A1
	call	LOAD_MEMORY_TASK	;@047A3
	jmp	@@10	;@047A6
@@8:	cmp	ax, 8	;@047A9
	jne	@@9	;@047AC
	call	LOAD_XX_TASK	;@047AE
	jmp	@@10	;@047B1
@@9:	mov	ax, 16h	;@047B4
	jmp	@@11	;@047B7
@@10:	jmp	@@12	;@047BA
@@11:	mov	es, word ptr cs:SEL_COMM_AREA	;@047BD
	mov	byte ptr es:[COMM_LOAD_ERROR], al	;@047C2
@@12:	mov	es, word ptr cs:SEL_COMM_AREA	;@047C6
	cmp	word ptr es:[COMM_EXIT_REASON], 0	;@047CB
	jne	@@13	;@047D1
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0	;@047D3
	je	@@15	;@047D9
	mov	word ptr es:[COMM_EXIT_REASON], 16h	;@047DB
@@13:	mov	ax, word ptr es:[COMM_KERNEL_TSS]	;@047E2
	call	SELECT_TASK	;@047E6
	call	LOAD_TASK_LDT	;@047E9
	mov	ax, word ptr es:[COMM_CLIENT_TSS]	;@047EC
	cmp	ax, 0	;@047F0
	je	@@14	;@047F3
	call	DESTROY_TASK	;@047F5
@@14:	jmp	@@16	;@047F8
@@15:	cmp	byte ptr [bp+SR_NEW_TASK], 0	;@047FB
	je	@@16	;@047FF
	call	ALLOC_SELECTOR_POOL	;@04801
@@16:	xor	ax, ax	;@04804
	xor	bx, bx	;@04806
	mov	word ptr es:[COMM_PROGRAM_POS], bx	;@04808
	mov	word ptr es:[COMM_PROGRAM_POS+2], ax	;@0480D
	mov	ax, word ptr es:[COMM_EXIT_REASON]	;@04811
	mov	sp, bp	;@04815
	pop	bp	;@04817
	pop	di	;@04818
	pop	si	;@04819
	pop	dx	;@0481A
	pop	cx	;@0481B
	pop	bx	;@0481C
	ret	;@0481D

; IDENTIFY_PROGRAM: the kind of the open program file (COMM_PROGRAM_HANDLE, named at 1ADh) put in
; COMM_PROGRAM_TYPE: 6 for a .YO name, 7 for a .EXE name when COMM_PROGRAM_POS is set, 8 for .EXX;
; else from the header at COMM_PROGRAM_POS (READ_PROGRAM_HEADER), first following an MZ file's
; bind record ('AI', read 200h bytes before its header's end) to the bound program: 5 for 'PX', 6
; for 'YO', 8 for 'XX', else 1 (COMM_PROGRAM_POS cleared). The test for kind 4 (0490B) can never
; succeed. Carry and AX a DOS error, or 1Fh for a bind record without a program. Nothing is loaded.
; (It was named LOAD_YO_PROGRAM.)
IDENTIFY_PROGRAM:	push	bx	;@0481E
	push	cx	;@0481F
	push	dx	;@04820
	push	ds	;@04821
	push	si	;@04822
	mov	word ptr es:[COMM_PROGRAM_TYPE], 0FFh	;@04823
	call	FILE_EXTENSION	;@0482A
	push	es	;@0482D
	push	si	;@0482E
	push	di	;@0482F
	push	cx	;@04830
	push	cs	;@04831
	pop	es	;@04832
	jmp	@@1	;@04833
EXT_YO	equ	$
	db	'.YO'	;@04836
@@1:	mov	di, offset EXT_YO	;@04839
	mov	cx, 3	;@0483C
	cld	;@0483F
	repe cmpsb	;@04840
	pop	cx	;@04842
	pop	di	;@04843
	pop	si	;@04844
	pop	es	;@04845
	jne	@@2	;@04846
	mov	word ptr es:[COMM_PROGRAM_TYPE], 6	;@04848
	jmp	@@20	;@0484F
@@2:	push	es	;@04852
	push	si	;@04853
	push	di	;@04854
	push	cx	;@04855
	push	cs	;@04856
	pop	es	;@04857
	jmp	@@3	;@04858
EXT_EXE	equ	$
	db	'.EXE'	;@0485B
@@3:	mov	di, offset EXT_EXE	;@0485F
	mov	cx, 4	;@04862
	cld	;@04865
	repe cmpsb	;@04866
	pop	cx	;@04868
	pop	di	;@04869
	pop	si	;@0486A
	pop	es	;@0486B
	jne	@@4	;@0486C
	mov	ax, word ptr es:[COMM_PROGRAM_POS]	;@0486E
	or	ax, word ptr es:[COMM_PROGRAM_POS+2]	;@04872
	cmp	ax, 0	;@04877
	je	@@4	;@0487A
	mov	word ptr es:[COMM_PROGRAM_TYPE], 7	;@0487C
	jmp	@@20	;@04883
@@4:	push	es	;@04886
	push	si	;@04887
	push	di	;@04888
	push	cx	;@04889
	push	cs	;@0488A
	pop	es	;@0488B
	jmp	@@5	;@0488C
EXT_EXX	equ	$
	db	'.EXX'	;@0488F
@@5:	mov	di, offset EXT_EXX	;@04893
	mov	cx, 4	;@04896
	cld	;@04899
	repe cmpsb	;@0489A
	pop	cx	;@0489C
	pop	di	;@0489D
	pop	si	;@0489E
	pop	es	;@0489F
	jne	@@6	;@048A0
	mov	word ptr es:[COMM_PROGRAM_TYPE], 8	;@048A2
	jmp	@@20	;@048A9
@@6:	call	READ_PROGRAM_HEADER	;@048AC
	cmp	ax, 0	;@048AF
	je	@@7	;@048B2
	jmp	@@19	;@048B4
@@7:	call	@@22	;@048B7
	cmp	ax, 0FFFFh	;@048BA
	jne	@@8	;@048BD
	jmp	@@11	;@048BF
	jmp	@@9	;@048C2	(a forward jmp: TASM writes it short, then a nop)
@@8:	cmp	ax, 0	;@048C5
	je	@@9	;@048C8
	jmp	@@19	;@048CA
@@9:	mov	bx, word ptr es:[COMM_BIND_PROGRAM_POS]	;@048CD
	mov	ax, word ptr es:[COMM_BIND_PROGRAM_POS+2]	;@048D2
	cmp	ax, 0FFFFh	;@048D6
	jne	@@10	;@048D9
	cmp	bx, -1	;@048DB
	jne	@@10	;@048DE
	mov	ax, 1Fh	;@048E0
	jmp	@@19	;@048E3
@@10:	mov	word ptr es:[COMM_PROGRAM_POS], bx	;@048E6
	mov	word ptr es:[COMM_PROGRAM_POS+2], ax	;@048EB
	call	READ_PROGRAM_HEADER	;@048EF
	cmp	ax, 0	;@048F2
	je	@@11	;@048F5
	jmp	@@19	;@048F7
@@11:	mov	bx, word ptr es:[COMM_PROGRAM_POS]	;@048FA
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]	;@048FF
	mov	cx, ax	;@04903
	or	cx, bx	;@04905
	mov	ax, word ptr es:[COMM_EXE_HEADER]	;@04907
	cmp	word ptr es:[COMM_PROGRAM_TYPE], 4	;@0490B
	jne	@@12	;@04911
	cmp	ax, 5A4Dh	;@04913
	jne	@@12	;@04916
	jmp	@@20	;@04918
@@12:	cmp	ax, 5850h	;@0491B
	jne	@@13	;@0491E
	mov	ax, 5	;@04920
	jmp	@@18	;@04923
@@13:	cmp	ax, 5058h	;@04926
	jne	@@14	;@04929
	mov	ax, 5	;@0492B
	jmp	@@18	;@0492E
@@14:	cmp	ax, 5858h	;@04931
	jne	@@15	;@04934
	mov	ax, 8	;@04936
	jmp	@@18	;@04939
@@15:	cmp	ax, 594Fh	;@0493C
	jne	@@16	;@0493F
	mov	ax, 6	;@04941
	jmp	@@18	;@04944
@@16:	cmp	ax, 4F59h	;@04947
	jne	@@17	;@0494A
	mov	ax, 6	;@0494C
	jmp	@@18	;@0494F
@@17:	xor	ax, ax	;@04952
	mov	word ptr es:[COMM_PROGRAM_POS], ax	;@04954
	mov	word ptr es:[COMM_PROGRAM_POS+2], ax	;@04958
	mov	ax, 1	;@0495C
@@18:	mov	word ptr es:[COMM_PROGRAM_TYPE], ax	;@0495F
	jmp	@@20	;@04963
@@19:	stc	;@04966
	jmp	short @@21	;@04967
@@20:	clc	;@04969
@@21:	pop	si	;@0496A
	pop	ds	;@0496B
	pop	dx	;@0496C
	pop	cx	;@0496D
	pop	bx	;@0496E
	ret	;@0496F
@@22:	mov	ax, word ptr es:[COMM_EXE_HEADER]	;@04970
	cmp	ax, 5A4Dh	;@04974
	je	@@23	;@04977
	mov	ax, 0FFFFh	;@04979
	ret	;@0497C
@@23:	mov	bx, word ptr es:[COMM_EXE_HEADER+8]	;@0497D
	cmp	bx, 20h	;@04982
	jg	@@24	;@04985
	mov	ax, 0FFFFh	;@04987
	ret	;@0498A
@@24:	sub	bx, 20h	;@0498B
	mov	al, 4	;@0498E
	call	SHL_32	;@04990
	mov	cx, ax	;@04993
	mov	dx, bx	;@04995
	xor	al, al	;@04997
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@04999
	mov	ah, 42h	;@0499E
	call	DOS_INT21	;@049A0
	jae	@@25	;@049A3
	ret	;@049A5
@@25:	xor	cx, cx	;@049A6
	mov	cx, 10h	;@049A8
	xor	dx, dx	;@049AB
	mov	dx, 105h	;@049AD
	push	ds	;@049B0
	push	es	;@049B1
	pop	ds	;@049B2
	mov	ah, 3Fh	;@049B3
	call	DOS_INT21	;@049B5
	pop	ds	;@049B8
	jae	@@26	;@049B9
	ret	;@049BB
@@26:	cmp	word ptr es:[COMM_BIND_RECORD], 4941h	;@049BC
	je	@@27	;@049C3
	mov	ax, 0FFFFh	;@049C5
	ret	;@049C8
@@27:	xor	ax, ax	;@049C9
	ret	;@049CB

; LOAD_PX_TASK, LOAD_YO_TASK, LOAD_MEMORY_TASK, LOAD_XX_TASK: LOAD_PROGRAM's loaders for kinds 5
; ('PX'), 6 (YO), 7 (an image in memory) and 8 ('XX'): the image loaded (LOAD_PX_IMAGE and the
; others), then the new program's PSP built (BUILD_TASK_PSP) and its real mode PSP and environment
; set (SET_TASK_REAL_PSP) unless the load failed (exit reason 16h). (They were named
; SVC_CALL_THEN_STATUS, _2, _3 and _4.)
LOAD_PX_TASK:	call	LOAD_PX_IMAGE	;@049CC
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0	;@049CF
	jne	@@1	;@049D5
	call	BUILD_TASK_PSP	;@049D7
	call	SET_TASK_REAL_PSP	;@049DA
	jmp	@@2	;@049DD
@@1:	mov	word ptr es:[COMM_EXIT_REASON], 16h	;@049E0
@@2:	ret	;@049E7
; LOAD_YO_TASK: LOAD_YO_IMAGE, then the PSP built and the real mode PSP set, or the exit reason 16h
; on a load error.
LOAD_YO_TASK:	call	LOAD_YO_IMAGE	;@049E8
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0	;@049EB
	jne	@@1	;@049F1
	call	BUILD_TASK_PSP	;@049F3
	call	SET_TASK_REAL_PSP	;@049F6
	jmp	@@2	;@049F9
@@1:	mov	word ptr es:[COMM_EXIT_REASON], 16h	;@049FC
@@2:	ret	;@04A03
; LOAD_MEMORY_TASK: the same for LOAD_MEMORY_IMAGE.
LOAD_MEMORY_TASK:	call	LOAD_MEMORY_IMAGE	;@04A04
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0	;@04A07
	jne	@@1	;@04A0D
	call	BUILD_TASK_PSP	;@04A0F
	call	SET_TASK_REAL_PSP	;@04A12
	jmp	@@2	;@04A15
@@1:	mov	word ptr es:[COMM_EXIT_REASON], 16h	;@04A18
@@2:	ret	;@04A1F
; LOAD_XX_TASK: the same for LOAD_XX_IMAGE.
LOAD_XX_TASK:	call	LOAD_XX_IMAGE	;@04A20
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0	;@04A23
	jne	@@1	;@04A29
	call	BUILD_TASK_PSP	;@04A2B
	call	SET_TASK_REAL_PSP	;@04A2E
	jmp	@@2	;@04A31
@@1:	mov	word ptr es:[COMM_EXIT_REASON], 16h	;@04A34
@@2:	ret	;@04A3B

; SET_TASK_REAL_PSP: no cursor: TASK_REAL_PSP (168h) set to a real mode PSP from the base
; (CREATE_REAL_PSP, made current) when KD_REAL_PSP_MODE is set, else 0; then COMM_EXEC_ENV_SEL put in
; the task's PSP (over the environment selector BUILD_TASK_PSP wrote). (It was named
; UPDATE_CURSOR, as its pair UPDATE_SCREEN.)
SET_TASK_REAL_PSP:	push	ax	;@04A3C
	push	bx	;@04A3D
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@04A3E
	xor	ax, ax	;@04A43
	mov	bl, byte ptr ds:[KD_REAL_PSP_MODE]	;@04A45
	call	TASK_DATA	;@04A49
	cmp	bl, 0	;@04A4C
	je	@@1	;@04A4F
	mov	ah, 1	;@04A51
	call	CREATE_REAL_PSP	;@04A53
@@1:	mov	word ptr ds:[TASK_REAL_PSP], ax	;@04A56
	call	TASK_PSP	;@04A59
	mov	ds, ax	;@04A5C
	mov	ax, word ptr es:[COMM_EXEC_ENV_SEL]	;@04A5E
	mov	word ptr ds:[PSP_ENV_SELECTOR], ax	;@04A62
	pop	bx	;@04A65
	pop	ax	;@04A66
	ret	;@04A67
PSP_CALL5_ENTRY	equ	$	; a task's CALL 5 (PSP_TEMPLATE's far call at PSP:5) comes here through 20h
	int	21h	;@04A68
	retf	;@04A6A
; BUILD_TASK_PSP: no screen: the task's PSP built: PSP_TEMPLATE copied, the memory top
; (COMM_REAL_MEM_TOP for TASK_SPECIAL, else COMM_EXT_MEM_TOP), the DTA set to PSP:80h
; (SET_TASK_DTA), the environment selector, the command tail from the communication area
; (at most 7Eh bytes, CR-ended), and the two FCBs parsed (DOS 29h) with the results in the task's
; T_AX. (It was named UPDATE_SCREEN.)
BUILD_TASK_PSP:	push	es	;@04A6B
	push	ds	;@04A6C
	push	ax	;@04A6D
	push	bx	;@04A6E
	push	cx	;@04A6F
	push	dx	;@04A70
	push	si	;@04A71
	push	di	;@04A72
	call	TASK_PSP	;@04A73
	mov	ds, ax	;@04A76
	push	es	;@04A78
	push	ds	;@04A79
	mov	es, ax	;@04A7A
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@04A7C
	mov	cx, 100h	;@04A81
	mov	si, offset PSP_TEMPLATE	;@04A84
	xor	di, di	;@04A87
	cld	;@04A89
	rep movsb	;@04A8A
	pop	ds	;@04A8C
	pop	es	;@04A8D
	push	ds	;@04A8E
	call	TASK_DATA	;@04A8F
	cmp	byte ptr ds:[TASK_SPECIAL], 0	;@04A92
	je	@@1	;@04A97
	mov	ax, word ptr es:[COMM_REAL_MEM_TOP]	;@04A99
	jmp	@@2	;@04A9D
@@1:	mov	ax, word ptr es:[COMM_EXT_MEM_TOP]	;@04AA0
@@2:	pop	ds	;@04AA4
	mov	word ptr ds:[PSP_MEM_TOP], ax	;@04AA5
	xor	si, si	;@04AA8
	mov	si, 80h	;@04AAA
	call	SET_TASK_DTA	;@04AAD
	call	TASK_ENVIRONMENT	;@04AB0
	push	ds	;@04AB3
	call	TASK_DATA	;@04AB4
	pop	ds	;@04AB7
	mov	word ptr ds:[PSP_ENV_SELECTOR], ax	;@04AB8
	push	ds	;@04ABB
	push	es	;@04ABC
	pop	ds	;@04ABD
	pop	es	;@04ABE
	mov	si, 7Fh	;@04ABF
	mov	cx, word ptr [si]	;@04AC2
	cmp	cx, 7Eh	;@04AC4
	jbe	@@3	;@04AC7
	mov	cx, 7Eh	;@04AC9
@@3:	mov	di, 81h	;@04ACC
	add	si, 2	;@04ACF
	mov	byte ptr es:[PSP_COMMAND_TAIL], cl	;@04AD2
	cld	;@04AD7
	rep movsb	;@04AD8
	mov	al, 0Dh	;@04ADA
	stosb	;@04ADC
	xor	si, si	;@04ADD
	xor	di, di	;@04ADF
	mov	ax, es	;@04AE1
	mov	ds, ax	;@04AE3
	mov	al, 1	;@04AE5
	mov	si, 81h	;@04AE7
	mov	di, 5Ch	;@04AEA
	mov	ah, 29h	;@04AED
	call	DOS_INT21	;@04AEF
	push	ax	;@04AF2
	mov	al, 1	;@04AF3
	mov	di, 6Ch	;@04AF5
	mov	ah, 29h	;@04AF8
	call	DOS_INT21	;@04AFA
	pop	dx	;@04AFD
	mov	dh, al	;@04AFE
	mov	es, word ptr cs:SEL_COMM_AREA	;@04B00
	call	TASK_DATA	;@04B05
	mov	word ptr ds:[T_AX], dx	;@04B08
	pop	di	;@04B0C
	pop	si	;@04B0D
	pop	dx	;@04B0E
	pop	cx	;@04B0F
	pop	bx	;@04B10
	pop	ax	;@04B11
	pop	ds	;@04B12
	pop	es	;@04B13
	ret	;@04B14

; ALLOC_SELECTOR_POOL: the task's pool of 20h LDT selectors made, once (TASK_SEGPOOL_FIRST, _NEXT,
; _LAST; descriptors base 0, limit FFFFh, access 12h: not present), from which ALLOC_TASK_SELECTOR
; hands out selectors for real mode segments in a ring. (It was named ALLOC_VIDEO_SELECTOR.)
ALLOC_SELECTOR_POOL:	push	ax	;@04B15
	push	bx	;@04B16
	push	cx	;@04B17
	push	ds	;@04B18
	push	si	;@04B19
	call	TASK_DATA	;@04B1A
	cmp	word ptr ds:[TASK_SEGPOOL_FIRST], 0	;@04B1D
	je	@@1	;@04B22
	jmp	@@4	;@04B24
@@1:	mov	ax, 20h	;@04B27
	call	ALLOC_SELECTORS	;@04B2A
	cmp	ax, 0	;@04B2D
	je	@@2	;@04B30
	jmp	@@4	;@04B32
@@2:	shl	bx, 3	;@04B35
	or	bx, 4	;@04B38
	mov	word ptr ds:[TASK_SEGPOOL_FIRST], bx	;@04B3B
	mov	word ptr ds:[TASK_SEGPOOL_NEXT], bx	;@04B3F
	mov	ax, 20h	;@04B43
	dec	ax	;@04B46
	shl	ax, 3	;@04B47
	add	ax, bx	;@04B4A
	mov	word ptr ds:[TASK_SEGPOOL_LAST], ax	;@04B4C
	mov	cx, bx	;@04B4F
	call	DESCRIPTOR_ADDRESS	;@04B51
	mov	cx, 20h	;@04B54
	xor	ax, ax	;@04B57
	xor	bx, bx	;@04B59
@@3:	mov	word ptr [si+D_BASE_LO], bx	;@04B5B
	mov	byte ptr [si+D_BASE_MID], al	;@04B5E
	mov	byte ptr [si+D_BASE_HI], ah	;@04B61
	mov	byte ptr [si+D_ACCESS], 12h	;@04B64
	mov	word ptr [si+D_LIMIT], 0FFFFh	;@04B68
	mov	byte ptr [si+D_LIMIT_HI], 0	;@04B6C
	add	si, 8	;@04B70
	loop	@@3	;@04B73
@@4:	pop	si	;@04B75
	pop	ds	;@04B76
	pop	cx	;@04B77
	pop	bx	;@04B78
	pop	ax	;@04B79
	ret	;@04B7A
	db	5 dup (0)	;@04B7B
	push	bp	;@04B80
	mov	bp, sp	;@04B81
	cmp	cx, 1000h	;@04B83
	jbe	@@6	;@04B87
	push	0	;@04B89
	push	1Ch	;@04B8B
	call	SEND_TRACE	;@04B8D
	add	sp, 4	;@04B90
	call	TRACE_ENABLED	;@04B93
	jb	@@5	;@04B96
	push	0	;@04B98
	push	53h	;@04B9A
	call	SEND_TRACE	;@04B9C
	add	sp, 4	;@04B9F
	jmp	ABORT_TO_KERNEL	;@04BA2
@@5:	int	3	;@04BA5
@@6:	push	ax	;@04BA6
	push	dx	;@04BA7
	mov	al, 5	;@04BA8
	call	GET_PACKET	;@04BAA
	call	ATTACH_BUFFER	;@04BAD
	pop	dx	;@04BB0
	pop	ax	;@04BB1
	mov	byte ptr es:[di+PK_FLAGS], 5	;@04BB2
	mov	word ptr es:[di+PK_REQUEST], 10h	;@04BB7
	mov	word ptr es:[di+PK_AX], ax	;@04BBD
	mov	word ptr es:[di+PK_BX], bx	;@04BC1
	mov	word ptr es:[di+PK_CX], cx	;@04BC5
	call	SEND_AND_WAIT	;@04BC9
	mov	sp, bp	;@04BCC
	pop	bp	;@04BCE
	ret	;@04BCF

RBS_WINDOW	equ	-4	; the short path: the memory window's base on entry (dword), put back
RBL_COUNT	equ	-4	; the long path (@@3): the bytes still to read (dword, CX:DX on entry)
RBL_LINEAR	equ	-8	; the long path: the linear address of the next piece (dword, AX:BX on entry)
RBL_PACKET	equ	-0Ah	; the long path: the packet's offset
RBL_BUFFER	equ	-0Ch	; the long path: the offset of the packet's buffer
; READ_LINEAR_BLOCK, WRITE_LINEAR_BLOCK: CX:DX bytes copied from the linear address AX:BX to DS:SI
; (or from DS:SI to it): under 1000h bytes directly through the memory window (descriptor 30h, its
; base put back after), larger ones through the driver in pieces of 1000h in a packet's buffer
; (requests 10h, 11h). Used by the INT 21h large reads and writes. (They were named
; READ_BLOCK_SMALL and WRITE_BLOCK_SMALL.)
READ_LINEAR_BLOCK:	cmp	cx, 0	;@04BD0
	jne	@@1	;@04BD3
	cmp	dx, 1000h	;@04BD5
	jae	@@1	;@04BD9
	jmp	@@2	;@04BDB
@@1:	jmp	@@3	;@04BDE
@@2:	push	ax	;@04BE1
	push	bx	;@04BE2
	push	dx	;@04BE3
	push	es	;@04BE4
	push	ds	;@04BE5
	push	cx	;@04BE6
	push	si	;@04BE7
	push	di	;@04BE8
	push	bp	;@04BE9
	mov	bp, sp	;@04BEA
	sub	sp, 4	;@04BEC
	push	ds	;@04BEF
	pop	es	;@04BF0
	mov	di, si	;@04BF1
	push	ax	;@04BF3
	push	bx	;@04BF4
	mov	ds, word ptr cs:SEL_GDT_ALIAS	;@04BF5
	mov	bx, word ptr ds:[GDT_WINDOW_BASE_LO]	;@04BFA
	mov	al, byte ptr ds:[GDT_WINDOW_BASE_MID]	;@04BFE
	mov	ah, byte ptr ds:[GDT_WINDOW_BASE_HI]	;@04C01
	mov	word ptr [bp+RBS_WINDOW], bx	;@04C05
	mov	word ptr [bp+RBS_WINDOW+2], ax	;@04C08
	pop	bx	;@04C0B
	pop	ax	;@04C0C
	mov	word ptr ds:[GDT_WINDOW_BASE_LO], bx	;@04C0D
	mov	byte ptr ds:[GDT_WINDOW_BASE_MID], al	;@04C11
	mov	byte ptr ds:[GDT_WINDOW_BASE_HI], ah	;@04C14
	mov	ds, word ptr cs:SEL_WINDOW	;@04C18
	xor	si, si	;@04C1D
	xor	cx, cx	;@04C1F
	mov	cx, dx	;@04C21
	call	COPY_BYTES	;@04C23
	mov	ds, word ptr cs:SEL_GDT_ALIAS	;@04C26
	mov	bx, word ptr [bp+RBS_WINDOW]	;@04C2B
	mov	ax, word ptr [bp+RBS_WINDOW+2]	;@04C2E
	mov	word ptr ds:[GDT_WINDOW_BASE_LO], bx	;@04C31
	mov	byte ptr ds:[GDT_WINDOW_BASE_MID], al	;@04C35
	mov	byte ptr ds:[GDT_WINDOW_BASE_HI], ah	;@04C38
	mov	sp, bp	;@04C3C
	pop	bp	;@04C3E
	pop	di	;@04C3F
	pop	si	;@04C40
	pop	cx	;@04C41
	pop	ds	;@04C42
	pop	es	;@04C43
	pop	dx	;@04C44
	pop	bx	;@04C45
	pop	ax	;@04C46
	ret	;@04C47
@@3:	push	bp	;@04C48
	mov	bp, sp	;@04C49
	sub	sp, 0Ch	;@04C4B
	push	ax	;@04C4E
	push	bx	;@04C4F
	push	cx	;@04C50
	push	dx	;@04C51
	push	si	;@04C52
	push	di	;@04C53
	mov	word ptr [bp+RBL_LINEAR+2], ax	;@04C54
	mov	word ptr [bp+RBL_LINEAR], bx	;@04C57
	mov	word ptr [bp+RBL_COUNT+2], cx	;@04C5A
	mov	word ptr [bp+RBL_COUNT], dx	;@04C5D
	mov	al, 5	;@04C60
	call	GET_PACKET	;@04C62
	mov	word ptr [bp+RBL_PACKET], di	;@04C65
	push	si	;@04C68
	mov	cx, 1000h	;@04C69
	call	ATTACH_BUFFER	;@04C6C
	mov	word ptr [bp+RBL_BUFFER], si	;@04C6F
	pop	si	;@04C72
@@4:	mov	ax, word ptr [bp+RBL_COUNT+2]	;@04C73
	mov	bx, word ptr [bp+RBL_COUNT]	;@04C76
	or	ax, ax	;@04C79
	jne	@@5	;@04C7B
	or	bx, bx	;@04C7D
	jne	@@5	;@04C7F
	jmp	@@8	;@04C81
@@5:	push	ax	;@04C84
	push	bx	;@04C85
	mov	byte ptr es:[di+PK_FLAGS], 5	;@04C86
	mov	word ptr es:[di+PK_REQUEST], 10h	;@04C8B
	mov	ax, word ptr [bp+RBL_LINEAR+2]	;@04C91
	mov	word ptr es:[di+PK_AX], ax	;@04C94
	mov	ax, word ptr [bp+RBL_LINEAR]	;@04C98
	mov	word ptr es:[di+PK_BX], ax	;@04C9B
	xor	ax, ax	;@04C9F
	mov	bx, 1000h	;@04CA1
	pop	dx	;@04CA4
	pop	cx	;@04CA5
	cmp	cx, ax	;@04CA6
	jne	@@6	;@04CA8
	cmp	dx, bx	;@04CAA
	jae	@@7	;@04CAC
	mov	bx, dx	;@04CAE
	jmp	short @@7	;@04CB0
@@6:	ja	@@7	;@04CB2
	mov	ax, cx	;@04CB4
	mov	bx, dx	;@04CB6
@@7:	sub	word ptr [bp+RBL_COUNT], bx	;@04CB8
	sbb	word ptr [bp+RBL_COUNT+2], 0	;@04CBB
	add	word ptr [bp+RBL_LINEAR], bx	;@04CBF
	adc	word ptr [bp+RBL_LINEAR+2], 0	;@04CC2
	mov	word ptr es:[di+PK_CX], bx	;@04CC6
	call	SEND_AND_WAIT	;@04CCA
	mov	cx, bx	;@04CCD
	push	ds	;@04CCF
	push	es	;@04CD0
	pop	ds	;@04CD1
	pop	es	;@04CD2
	mov	di, si	;@04CD3
	xor	si, si	;@04CD5
	mov	si, word ptr [bp+RBL_BUFFER]	;@04CD7
	call	COPY_BYTES	;@04CDA
	mov	si, di	;@04CDD
	mov	di, word ptr [bp+RBL_PACKET]	;@04CDF
	push	ds	;@04CE2
	push	es	;@04CE3
	pop	ds	;@04CE4
	pop	es	;@04CE5
	jmp	@@4	;@04CE6
@@8:	call	RELEASE_PACKET	;@04CE8
	pop	di	;@04CEB
	pop	si	;@04CEC
	pop	dx	;@04CED
	pop	cx	;@04CEE
	pop	bx	;@04CEF
	pop	ax	;@04CF0
	mov	sp, bp	;@04CF1
	pop	bp	;@04CF3
	ret	;@04CF4
WBS_WINDOW	equ	-4	; the short path: the memory window's base on entry (dword), put back
WBL_COUNT	equ	-4	; the long path (@@3): the bytes still to write (dword, CX:DX on entry)
WBL_LINEAR	equ	-8	; the long path: the linear address of the next piece (dword, AX:BX on entry)
WBL_PACKET	equ	-0Ah	; the long path: the packet's offset
WBL_BUFFER	equ	-0Ch	; the long path: the offset of the packet's buffer
; WRITE_LINEAR_BLOCK: the writing half of the pair (request 11h, a packet per piece).
WRITE_LINEAR_BLOCK:	cmp	cx, 0	;@04CF5
	jne	@@1	;@04CF8
	cmp	dx, 1000h	;@04CFA
	jae	@@1	;@04CFE
	jmp	@@2	;@04D00
@@1:	jmp	@@3	;@04D03
@@2:	push	ax	;@04D06
	push	bx	;@04D07
	push	dx	;@04D08
	push	es	;@04D09
	push	cx	;@04D0A
	push	si	;@04D0B
	push	di	;@04D0C
	push	bp	;@04D0D
	mov	bp, sp	;@04D0E
	sub	sp, 4	;@04D10
	push	ax	;@04D13
	push	bx	;@04D14
	mov	es, word ptr cs:SEL_GDT_ALIAS	;@04D15
	mov	bx, word ptr es:[GDT_WINDOW_BASE_LO]	;@04D1A
	mov	al, byte ptr es:[GDT_WINDOW_BASE_MID]	;@04D1F
	mov	ah, byte ptr es:[GDT_WINDOW_BASE_HI]	;@04D23
	mov	word ptr [bp+WBS_WINDOW], bx	;@04D28
	mov	word ptr [bp+WBS_WINDOW+2], ax	;@04D2B
	pop	bx	;@04D2E
	pop	ax	;@04D2F
	mov	word ptr es:[GDT_WINDOW_BASE_LO], bx	;@04D30
	mov	byte ptr es:[GDT_WINDOW_BASE_MID], al	;@04D35
	mov	byte ptr es:[GDT_WINDOW_BASE_HI], ah	;@04D39
	mov	es, word ptr cs:SEL_WINDOW	;@04D3E
	xor	di, di	;@04D43
	mov	cx, dx	;@04D45
	call	COPY_BYTES	;@04D47
	mov	es, word ptr cs:SEL_GDT_ALIAS	;@04D4A
	mov	bx, word ptr [bp+WBS_WINDOW]	;@04D4F
	mov	ax, word ptr [bp+WBS_WINDOW+2]	;@04D52
	mov	word ptr es:[GDT_WINDOW_BASE_LO], bx	;@04D55
	mov	byte ptr es:[GDT_WINDOW_BASE_MID], al	;@04D5A
	mov	byte ptr es:[GDT_WINDOW_BASE_HI], ah	;@04D5E
	mov	sp, bp	;@04D63
	pop	bp	;@04D65
	pop	di	;@04D66
	pop	si	;@04D67
	pop	cx	;@04D68
	pop	es	;@04D69
	pop	dx	;@04D6A
	pop	bx	;@04D6B
	pop	ax	;@04D6C
	ret	;@04D6D
@@3:	push	bp	;@04D6E
	mov	bp, sp	;@04D6F
	sub	sp, 0Ch	;@04D71
	push	ax	;@04D74
	push	bx	;@04D75
	push	cx	;@04D76
	push	dx	;@04D77
	push	si	;@04D78
	push	di	;@04D79
	mov	word ptr [bp+WBL_LINEAR+2], ax	;@04D7A
	mov	word ptr [bp+WBL_LINEAR], bx	;@04D7D
	mov	word ptr [bp+WBL_COUNT+2], cx	;@04D80
	mov	word ptr [bp+WBL_COUNT], dx	;@04D83
@@4:	mov	ax, word ptr [bp+WBL_COUNT+2]	;@04D86
	mov	bx, word ptr [bp+WBL_COUNT]	;@04D89
	or	ax, ax	;@04D8C
	jne	@@5	;@04D8E
	or	bx, bx	;@04D90
	jne	@@5	;@04D92
	jmp	@@8	;@04D94
@@5:	push	ax	;@04D97
	push	bx	;@04D98
	mov	al, 1	;@04D99
	call	GET_PACKET	;@04D9B
	mov	word ptr [bp+WBL_PACKET], di	;@04D9E
	xor	ax, ax	;@04DA1
	mov	bx, 1000h	;@04DA3
	pop	dx	;@04DA6
	pop	cx	;@04DA7
	cmp	cx, ax	;@04DA8
	jne	@@6	;@04DAA
	cmp	dx, bx	;@04DAC
	jae	@@7	;@04DAE
	mov	bx, dx	;@04DB0
	jmp	short @@7	;@04DB2
@@6:	ja	@@7	;@04DB4
	mov	ax, cx	;@04DB6
	mov	bx, dx	;@04DB8
@@7:	mov	cx, bx	;@04DBA
	push	si	;@04DBC
	call	ATTACH_BUFFER	;@04DBD
	mov	word ptr [bp+WBL_BUFFER], si	;@04DC0
	pop	si	;@04DC3
	mov	word ptr es:[di+PK_REQUEST], 11h	;@04DC4
	mov	ax, word ptr [bp+WBL_LINEAR+2]	;@04DCA
	mov	word ptr es:[di+PK_AX], ax	;@04DCD
	mov	ax, word ptr [bp+WBL_LINEAR]	;@04DD1
	mov	word ptr es:[di+PK_BX], ax	;@04DD4
	mov	word ptr es:[di+PK_CX], cx	;@04DD8
	sub	word ptr [bp+WBL_COUNT], cx	;@04DDC
	sbb	word ptr [bp+WBL_COUNT+2], 0	;@04DDF
	add	word ptr [bp+WBL_LINEAR], cx	;@04DE3
	adc	word ptr [bp+WBL_LINEAR+2], 0	;@04DE6
	xor	di, di	;@04DEA
	mov	di, word ptr [bp+WBL_BUFFER]	;@04DEC
	call	COPY_BYTES	;@04DEF
	mov	di, word ptr [bp+WBL_PACKET]	;@04DF2
	call	SEND_AND_WAIT	;@04DF5
	jmp	@@4	;@04DF8
@@8:	pop	di	;@04DFA
	pop	si	;@04DFB
	pop	dx	;@04DFC
	pop	cx	;@04DFD
	pop	bx	;@04DFE
	pop	ax	;@04DFF
	mov	sp, bp	;@04E00
	pop	bp	;@04E02
	ret	;@04E03
; BASE_LINEAR_COPY: Sends request 13h asking the base to move SI bytes between the linear
; addresses AX:BX and CX:DX, with the mode word from DI, and waits for it. Used when a selector
; of a copy is not directly reachable.
BASE_LINEAR_COPY	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	bp	;@04E04
	mov	bp, sp	;@04E05
	push	di	;@04E07
	push	ax	;@04E08
	mov	al, 1	;@04E09
	push	di	;@04E0B
	call	GET_PACKET	;@04E0C
	mov	word ptr es:[di+PK_REQUEST], 13h	;@04E0F
	pop	word ptr es:[di+PK_FUNCTION]	;@04E15
	pop	ax	;@04E19
	mov	word ptr es:[di+PK_AX], ax	;@04E1A
	mov	word ptr es:[di+PK_BX], bx	;@04E1E
	mov	word ptr es:[di+PK_CX], cx	;@04E22
	mov	word ptr es:[di+PK_DX], dx	;@04E26
	mov	word ptr es:[di+PK_SI], si	;@04E2A
	call	SEND_AND_WAIT	;@04E2E
	pop	di	;@04E31
	mov	sp, bp	;@04E32
	pop	bp	;@04E34
	ret	;@04E35
; MOVE_BLOCK_SI_DI: INT 21h function ECh (from INT21_EXT_TABLE): MOVE_MEMORY_BY_KIND with the
; caller's SI as the source offset and DI as the destination's (put in the frame's DX and BX
; words, which are saved and put back).
MOVE_BLOCK_SI_DI:	push	word ptr [bp+FR_BX]	;@04E36
	push	word ptr [bp+FR_BX+2]	;@04E39
	push	word ptr [bp+FR_DX]	;@04E3C
	push	word ptr [bp+FR_DX+2]	;@04E3F
	mov	ax, word ptr [bp+FR_SI]	;@04E42
	mov	word ptr [bp+FR_DX], ax	;@04E45
	mov	ax, word ptr [bp+FR_DI]	;@04E48
	mov	word ptr [bp+FR_BX], ax	;@04E4B
	call	MOVE_MEMORY_BY_KIND	;@04E4E
	pop	word ptr [bp+FR_DX+2]	;@04E51
	pop	word ptr [bp+FR_DX]	;@04E54
	pop	word ptr [bp+FR_BX+2]	;@04E57
	pop	word ptr [bp+FR_BX]	;@04E5A
	ret	;@04E5D
; MOVE_MEMORY_BY_KIND: INT 21h function 90h: CX bytes copied from DS:DX to FR_ES:BX, by which of
; the two selectors are SELECTOR_IS_SPECIAL: neither MOVE_PM_TO_PM_OVERLAP, only the destination
; COPY_CHECK_DS_LIMIT (the source's limit checked), only the source COPY_CHECKED_DEST (the
; destination's checked), both MOVE_BLOCK_VIA_BASE.
MOVE_MEMORY_BY_KIND:	push	di	;@04E5E
	xor	di, di	;@04E5F
	mov	ax, ds	;@04E61
	call	SELECTOR_IS_SPECIAL	;@04E63
	jae	@@1	;@04E66
	or	di, 2	;@04E68
@@1:	mov	ax, word ptr [bp+FR_ES]	;@04E6B
	call	SELECTOR_IS_SPECIAL	;@04E6E
	jae	@@2	;@04E71
	or	di, 1	;@04E73
@@2:	cmp	di, 0	;@04E76
	jne	@@3	;@04E79
	call	MOVE_PM_TO_PM_OVERLAP	;@04E7B
	jmp	@@6	;@04E7E
@@3:	cmp	di, 1	;@04E81
	jne	@@4	;@04E84
	call	COPY_CHECK_DS_LIMIT	;@04E86
	jmp	@@6	;@04E89
@@4:	cmp	di, 2	;@04E8C
	jne	@@5	;@04E8F
	call	COPY_CHECKED_DEST	;@04E91
	jmp	@@6	;@04E94
@@5:	cmp	di, 3	;@04E97
	jne	@@6	;@04E9A
	call	MOVE_BLOCK_VIA_BASE	;@04E9C
@@6:	pop	di	;@04E9F
	ret	;@04EA0
; MOVE_PM_TO_PM_OVERLAP: Copies [bp+14h] bytes from DS:[bp+10h] to ES:[bp+18h] (ES from the
; frame at [bp+20h]) when both selectors are protected mode memory. Compares the linear
; addresses and copies backward when the target lies above the source, so overlapping blocks
; move safely. Clears the caller's carry.
MOVE_PM_TO_PM_OVERLAP:	push	es	;@04EA1
	push	ds	;@04EA2
	mov	cx, word ptr [bp+FR_ES]	;@04EA3
	mov	es, cx	;@04EA6
	push	cx	;@04EA8
	mov	cx, cx	;@04EA9
	call	DESCRIPTOR_ADDRESS	;@04EAB
	pop	cx	;@04EAE
	mov	bx, word ptr [si+D_BASE_LO]	;@04EAF
	mov	al, byte ptr [si+D_BASE_MID]	;@04EB2
	mov	ah, byte ptr [si+D_BASE_HI]	;@04EB5
	add	bx, word ptr [bp+FR_BX]	;@04EB8
	adc	ax, word ptr [bp+FR_BX+2]	;@04EBB
	pop	ds	;@04EBE
	push	ax	;@04EBF
	push	bx	;@04EC0
	push	ds	;@04EC1
	push	cx	;@04EC2
	mov	cx, ds	;@04EC3
	call	DESCRIPTOR_ADDRESS	;@04EC5
	pop	cx	;@04EC8
	mov	bx, word ptr [si+D_BASE_LO]	;@04EC9
	mov	al, byte ptr [si+D_BASE_MID]	;@04ECC
	mov	ah, byte ptr [si+D_BASE_HI]	;@04ECF
	add	bx, word ptr [bp+FR_DX]	;@04ED2
	adc	ax, word ptr [bp+FR_DX+2]	;@04ED5
	pop	ds	;@04ED8
	pop	dx	;@04ED9
	pop	cx	;@04EDA
	cmp	ax, cx	;@04EDB
	jne	@@1	;@04EDD
	cmp	bx, dx	;@04EDF
@@1:	pushf	;@04EE1
	xor	cx, cx	;@04EE2
	mov	cx, word ptr [bp+FR_CX]	;@04EE4
	mov	si, word ptr [bp+FR_DX]	;@04EE7
	mov	di, word ptr [bp+FR_BX]	;@04EEA
	popf	;@04EED
	jae	@@3	;@04EEE
	add	si, cx	;@04EF0
	add	di, cx	;@04EF2
	dec	si	;@04EF4
	dec	di	;@04EF5
	push	cx	;@04EF6
	and	cx, 1	;@04EF7
	std	;@04EFA
@@2:	rep	movsb	;@04EFB
	pop	cx	;@04EFD
	dec	si	;@04EFE
	dec	di	;@04EFF
	shr	cx, 1	;@04F00
	rep	movsw	;@04F02
	nop	;@04F04
	cld	;@04F05
	jmp	@@4	;@04F06
@@3:	call	COPY_BYTES	;@04F09
@@4:	and	word ptr [bp+FR_FLAGS], -2	;@04F0C
	pop	es	;@04F10
	ret	;@04F11
; MOVE_BLOCK_VIA_BASE: Block copy for the case where neither the caller's DS nor its ES can be
; reached directly. It works out the linear addresses of DS:DX (source) and ES:BX (destination),
; then calls BASE_LINEAR_COPY to have the base copy CX bytes with request 13h. It clears the caller's CF.
MOVE_BLOCK_VIA_BASE:	push	ds	;@04F12
	push	es	;@04F13
	mov	es, word ptr cs:SEL_COMM_AREA	;@04F14
	push	cx	;@04F19
	mov	cx, ds	;@04F1A
	call	DESCRIPTOR_ADDRESS	;@04F1C
	pop	cx	;@04F1F
	mov	bx, word ptr [si+D_BASE_LO]	;@04F20
	mov	al, byte ptr [si+D_BASE_MID]	;@04F23
	mov	ah, byte ptr [si+D_BASE_HI]	;@04F26
	add	bx, word ptr [bp+FR_DX]	;@04F29
	adc	ax, 0	;@04F2C
	push	ax	;@04F2F
	push	bx	;@04F30
	push	cx	;@04F31
	mov	cx, word ptr [bp+FR_ES]	;@04F32
	call	DESCRIPTOR_ADDRESS	;@04F35
	pop	cx	;@04F38
	mov	bx, word ptr [si+D_BASE_LO]	;@04F39
	mov	al, byte ptr [si+D_BASE_MID]	;@04F3C
	mov	ah, byte ptr [si+D_BASE_HI]	;@04F3F
	add	bx, word ptr [bp+FR_BX]	;@04F42
	adc	ax, 0	;@04F45
	mov	cx, ax	;@04F48
	mov	dx, bx	;@04F4A
	pop	bx	;@04F4C
	pop	ax	;@04F4D
	mov	si, word ptr [bp+FR_CX]	;@04F4E
	mov	di, 0	;@04F51
	call	BASE_LINEAR_COPY	;@04F54
	and	word ptr [bp+FR_FLAGS], -2	;@04F57
	pop	es	;@04F5B
	pop	ds	;@04F5C
	ret	;@04F5D
; COPY_CHECKED_DEST: One case of a block copy request: checks with LSL that the destination
; ES:BX of the frame can hold CX bytes, then copies CX bytes from DS:DX to it. Sets carry in the
; frame's flags if the destination is too small.
COPY_CHECKED_DEST:	push	ds	;@04F5E
	push	es	;@04F5F
	mov	es, word ptr cs:SEL_COMM_AREA	;@04F60
	xor	ax, ax	;@04F65
	mov	ax, word ptr [bp+FR_ES]	;@04F67
	lsl	cx, ax	;@04F6A
	mov	bx, cx	;@04F6D
	shr	cx, 10h	;@04F6F
	mov	ax, cx	;@04F72
	add	bx, 1	;@04F74
	adc	ax, 0	;@04F77
	sub	bx, word ptr [bp+FR_BX]	;@04F7A
	sbb	ax, 0	;@04F7D
	sub	bx, word ptr [bp+FR_CX]	;@04F80
	sbb	ax, 0	;@04F83
	jge	@@1	;@04F86
	or	word ptr [bp+FR_FLAGS], 1	;@04F88
	pop	es	;@04F8C
	pop	ds	;@04F8D
	ret	;@04F8E
@@1:	mov	cx, word ptr [bp+FR_CX]	;@04F8F
	mov	es, word ptr [bp+FR_ES]	;@04F92
	mov	di, word ptr [bp+FR_BX]	;@04F95
	mov	si, word ptr [bp+FR_DX]	;@04F98
	call	COPY_BYTES	;@04F9B
	and	word ptr [bp+FR_FLAGS], -2	;@04F9E
	pop	es	;@04FA2
	pop	ds	;@04FA3
	ret	;@04FA4
; COPY_CHECK_DS_LIMIT: Block copy case where only DS is a checked selector. Sets carry in the
; frame if DX plus CX passes the DS limit, else copies CX bytes from DS:DX to ES:BX and clears
; carry.
COPY_CHECK_DS_LIMIT:	push	es	;@04FA5
	push	ds	;@04FA6
	mov	es, word ptr cs:SEL_COMM_AREA	;@04FA7
	xor	ax, ax	;@04FAC
	mov	ax, ds	;@04FAE
	lsl	cx, ax	;@04FB0
	mov	bx, cx	;@04FB3
	shr	cx, 10h	;@04FB5
	mov	ax, cx	;@04FB8
	add	bx, 1	;@04FBA
	adc	ax, 0	;@04FBD
	sub	bx, word ptr [bp+FR_DX]	;@04FC0
	sbb	ax, 0	;@04FC3
	sub	bx, word ptr [bp+FR_CX]	;@04FC6
	sbb	ax, 0	;@04FC9
	jge	@@1	;@04FCC
	or	word ptr [bp+FR_FLAGS], 1	;@04FCE
	jmp	@@2	;@04FD2
@@1:	mov	cx, word ptr [bp+FR_CX]	;@04FD5
	mov	es, word ptr [bp+FR_ES]	;@04FD8
	mov	di, word ptr [bp+FR_BX]	;@04FDB
	mov	si, word ptr [bp+FR_DX]	;@04FDE
	call	COPY_BYTES	;@04FE1
	and	word ptr [bp+FR_FLAGS], -2	;@04FE4
@@2:	pop	ds	;@04FE8
	pop	es	;@04FE9
	ret	;@04FEA
	db	0, 0, 0, 0, 0	;@04FEB
; VECTOR_THUNKS: 8 bytes per interrupt vector: a mode byte (0 free, 1 a 16-bit handler, 2 a 32-bit one, set by INT21_25 from the handler's default size bit), then a far jump (EAh) to the task's handler
VECTOR_THUNKS	equ	$
VT_MODE	equ	0	; a VECTOR_THUNKS entry's mode byte
VT_JUMP	equ	1	; its far jump's opcode (EAh)
VT_OFFSET	equ	2	; the jump's target offset
VT_SELECTOR	equ	4	; and selector
	db	0, 0EAh, 0, 0, 0, 0, 0, 0, 0, 0EAh, 0	;@04FF0
	db	0, 0, 0, 0, 0, 0, 0EAh, 0, 0, 0, 0, 0, 0, 0, 0EAh, 0
	db	0, 0, 0, 0, 0, 0, 0EAh, 0, 0, 0, 0, 0, 0, 0, 0EAh, 0
	db	0, 0, 0, 0, 0, 0, 0EAh, 0, 0, 0, 0, 0, 0, 0, 0EAh, 0
	db	0, 0, 0, 0, 0, 0, 0EAh, 0, 0, 0, 0, 0, 0, 0, 0EAh, 0
	db	0, 0, 0, 0, 0, 0, 0EAh, 0, 0, 0, 0, 0, 0, 0, 0EAh, 0
	db	0, 0, 0, 0, 0, 0, 0EAh, 0, 0, 0, 0, 0, 0, 0, 0EAh, 0
	db	0, 0, 0, 0, 0, 0, 0EAh, 0, 0, 0, 0, 0, 0, 0, 0EAh, 0
	db	0, 0, 0, 0, 0, 0, 0EAh, 0, 0, 0, 0, 0, 0

; UNHOOK_DRIVER_VECTORS, HOOK_DRIVER_VECTORS: request 1Fh to the driver (VECTORS_HOOK_OR_RESTORE):
; function 1 has it put back the real mode vectors it saved (VECTOR_RESTORE_ALL), function 0 hooks
; them again (VECTOR_HOOK_ALL). INT21_4B_RUN_CHILD unhooks them while a child runs. (They were
; named SET_BREAK_ON and SET_BREAK_OFF.)
UNHOOK_DRIVER_VECTORS:	push	ax	;@05078
	push	di	;@05079
	push	es	;@0507A
	mov	es, word ptr cs:SEL_COMM_AREA	;@0507B
	mov	al, 1	;@05080
	call	GET_PACKET	;@05082
	mov	word ptr es:[di+PK_REQUEST], 1Fh	;@05085
	mov	word ptr es:[di+PK_FUNCTION], 1	;@0508B
	call	SEND_AND_WAIT	;@05091
	pop	es	;@05094
	pop	di	;@05095
	pop	ax	;@05096
	ret	;@05097
; HOOK_DRIVER_VECTORS: request 1Fh with function 0.
HOOK_DRIVER_VECTORS:	push	ax	;@05098
	push	di	;@05099
	push	es	;@0509A
	mov	es, word ptr cs:SEL_COMM_AREA	;@0509B
	mov	al, 1	;@050A0
	call	GET_PACKET	;@050A2
	mov	word ptr es:[di+PK_REQUEST], 1Fh	;@050A5
	mov	word ptr es:[di+PK_FUNCTION], 0	;@050AB
	call	SEND_AND_WAIT	;@050B1
	pop	es	;@050B4
	pop	di	;@050B5
	pop	ax	;@050B6
	ret	;@050B7

; CLEAR_VECTOR_THUNKS: the first 40h bytes of VECTOR_THUNKS (the entries of vectors 0 to 7)
; cleared. (It was named CLEAR_HANDLE_TABLE.)
CLEAR_VECTOR_THUNKS:	push	es	;@050B8
	push	ax	;@050B9
	push	cx	;@050BA
	push	di	;@050BB
	mov	es, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@050BC
	mov	di, offset VECTOR_THUNKS	;@050C1
	mov	cx, 20h	;@050C4
	cld	;@050C7
	xor	ax, ax	;@050C8
	rep stosw	;@050CA
	pop	di	;@050CC
	pop	cx	;@050CD
	pop	ax	;@050CE
	pop	es	;@050CF
	ret	;@050D0
; REFLECT_TO_TASK_HANDLER: Pushes the faulting IP, CS and flags onto the task's own stack, in 16
; or 32 bit form depending on the target segment. Then points the return frame at the handler
; CX:DX and clears IF and TF. The FPU fault handler uses it to enter the task's emulator.
REFLECT_TO_TASK_HANDLER	equ	$	; (an equate: a label would end the routine's @@ scope)
RTH_IP	equ	0	; the interrupted IP (BP points at the interrupt frame: INT07_FPU_SWITCH_HANDLER)
RTH_CS	equ	2	; the interrupted CS
RTH_FLAGS	equ	4	; the interrupted flags
RTH_SP	equ	6	; the task's SP (pushed by the change of ring)
RTH_SS	equ	8	; the task's SS
	push	ds	;@050D1
	push	ax	;@050D2
	push	bx	;@050D3
	push	si	;@050D4
	push	cx	;@050D5
	mov	cx, cx	;@050D6
	call	DESCRIPTOR_ADDRESS	;@050D8
	pop	cx	;@050DB
	mov	al, byte ptr [si+D_LIMIT_HI]	;@050DC
	shr	al, 6	;@050DF
	and	al, 1	;@050E2
	pop	si	;@050E4
	mov	ds, word ptr [bp+RTH_SS]	;@050E5
	mov	bx, word ptr [bp+RTH_SP]	;@050E8
	cmp	al, 0	;@050EB
	jne	@@1	;@050ED
	mov	ax, word ptr [bp+RTH_FLAGS]	;@050EF
	sub	bx, 2	;@050F2
	mov	word ptr [bx], ax	;@050F5
	mov	ax, word ptr [bp+RTH_CS]	;@050F7
	sub	bx, 2	;@050FA
	mov	word ptr [bx], ax	;@050FD
	mov	ax, word ptr [bp+RTH_IP]	;@050FF
	sub	bx, 2	;@05102
	mov	word ptr [bx], ax	;@05105
	jmp	@@2	;@05107
@@1:	mov	ax, word ptr [bp+RTH_FLAGS]	;@0510A
	sub	bx, 4	;@0510D
	mov	word ptr [bx], ax	;@05110
	mov	ax, word ptr [bp+RTH_CS]	;@05112
	sub	bx, 4	;@05115
	mov	word ptr [bx], ax	;@05118
	mov	ax, word ptr [bp+RTH_IP]	;@0511A
	sub	bx, 4	;@0511D
	mov	word ptr [bx], ax	;@05120
@@2:	mov	word ptr [bp+RTH_SP], bx	;@05122
	mov	word ptr [bp+RTH_CS], cx	;@05125
	mov	word ptr [bp+RTH_IP], dx	;@05128
	and	word ptr [bp+RTH_FLAGS], 0FCFFh	;@0512B
	pop	bx	;@05130
	pop	ax	;@05131
	pop	ds	;@05132
	ret	;@05133
CHT_ERROR_CODE	equ	0Ah	; the fault's error code (GP_FAULT_HANDLER pushes AX, BX, SI, DS, BP below it); dropped before the iret
CHT_IP	equ	0Ch	; the interrupted IP
CHT_CS	equ	0Eh	; the interrupted CS
CHT_FLAGS	equ	10h	; the interrupted flags
CHT_SP	equ	12h	; the task's SP
CHT_SS	equ	14h	; the task's SS
; REFLECT_FAULT_TO_THUNK: reached from GP_FAULT_HANDLER when the task has a handler in
; VECTOR_THUNKS: the fault's flags, CS, IP and error code pushed on the task's stack (as words, or
; doublewords for a 32-bit handler), and the return frame at BP pointed at the thunk's far jump.
; (It was named CLEAR_HANDLE_TABLE_1.)
REFLECT_FAULT_TO_THUNK:	mov	bx, word ptr [bp+CHT_SS]	;@05134
	mov	ds, bx	;@05137
	mov	bx, word ptr [bp+CHT_SP]	;@05139
	cmp	byte ptr cs:[si+VECTOR_THUNKS], 1	;@0513C
	jne	@@1	;@05142
	mov	ax, word ptr [bp+CHT_FLAGS]	;@05144
	sub	bx, 2	;@05147
	mov	word ptr [bx], ax	;@0514A
	mov	ax, word ptr [bp+CHT_CS]	;@0514C
	sub	bx, 2	;@0514F
	mov	word ptr [bx], ax	;@05152
	mov	ax, word ptr [bp+CHT_IP]	;@05154
	sub	bx, 2	;@05157
	mov	word ptr [bx], ax	;@0515A
	mov	ax, word ptr [bp+CHT_ERROR_CODE]	;@0515C
	sub	bx, 2	;@0515F
	mov	word ptr [bx], ax	;@05162
	jmp	@@2	;@05164
@@1:	mov	ax, word ptr [bp+CHT_FLAGS]	;@05167
	sub	bx, 4	;@0516A
	mov	word ptr [bx], ax	;@0516D
	mov	ax, word ptr [bp+CHT_CS]	;@0516F
	sub	bx, 4	;@05172
	mov	word ptr [bx], ax	;@05175
	mov	ax, word ptr [bp+CHT_IP]	;@05177
	sub	bx, 4	;@0517A
	mov	word ptr [bx], ax	;@0517D
	mov	ax, word ptr [bp+CHT_ERROR_CODE]	;@0517F
	sub	bx, 4	;@05182
	mov	word ptr [bx], ax	;@05185
@@2:	mov	word ptr [bp+CHT_SP], bx	;@05187
	mov	word ptr [bp+CHT_CS], 0A3h	;@0518A
	add	si, offset VECTOR_THUNKS+VT_JUMP	;@0518F
	mov	word ptr [bp+CHT_IP], si	;@05193
	pop	bp	;@05196
	pop	ds	;@05197
	pop	si	;@05198
	pop	bx	;@05199
	pop	ax	;@0519A
	add	sp, 2	;@0519B
	iret	;@0519E
@@3:	push	ds	;@0519F
	push	ax	;@051A0
	push	bx	;@051A1
	push	cx	;@051A2
	push	si	;@051A3
	mov	si, dx	;@051A4
	and	si, 3	;@051A6
	cmp	si, 0	;@051A9
	jne	@@4	;@051AC
	mov	si, bx	;@051AE
	shl	si, 3	;@051B0
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@051B3
	mov	byte ptr ds:[si+VECTOR_THUNKS+VT_MODE], 0	;@051B8
	pop	si	;@051BD
	pop	cx	;@051BE
	pop	bx	;@051BF
	pop	ax	;@051C0
	pop	ds	;@051C1
	ret	;@051C2
@@4:	push	cx	;@051C3
	mov	cx, dx	;@051C4
	call	DESCRIPTOR_ADDRESS	;@051C6
	pop	cx	;@051C9
	mov	cl, byte ptr [si+D_LIMIT_HI]	;@051CA
	shr	cl, 6	;@051CD
	and	cl, 1	;@051D0
	mov	si, bx	;@051D3
	shl	si, 3	;@051D5
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@051D8
	mov	ax, word ptr [bp+FR_DX]	;@051DD
	mov	byte ptr ds:[si+VECTOR_THUNKS+VT_JUMP], 0EAh	;@051E0
	add	si, offset VECTOR_THUNKS	;@051E5
	cmp	cl, 0	;@051E9
	jne	@@5	;@051EC
	mov	byte ptr [si], 1	;@051EE
	jmp	@@6	;@051F1
@@5:	mov	byte ptr [si], 2	;@051F4
@@6:	mov	word ptr [si+VT_OFFSET], ax	;@051F7
	mov	word ptr [si+VT_SELECTOR], dx	;@051FA
	pop	si	;@051FD
	pop	cx	;@051FE
	pop	bx	;@051FF
	pop	ax	;@05200
	pop	ds	;@05201
	ret	;@05202
; INT21_25_SET_VECTOR: INT 21h function 25h (from INT21_TABLE).
INT21_25_SET_VECTOR	equ	$
	push	ds	;@05203
	mov	bx, word ptr [bp+FR_AX]	;@05204
	xor	bh, bh	;@05207
	call	@@43	;@05209
	push	ds	;@0520C
	mov	dx, ds	;@0520D
	cmp	dx, 0A3h	;@0520F
	jne	@@7	;@05213
	mov	dx, 20h	;@05215
@@7:	cmp	dx, 5Bh	;@05218
	jne	@@8	;@0521B
	mov	dx, 100h	;@0521D
@@8:	test	dx, 3	;@05220
	je	@@11	;@05224
@@9:	mov	si, dx	;@05226
	call	IS_CODE_SELECTOR	;@05228
	jb	@@11	;@0522B
	mov	ax, dx	;@0522D
	mov	bx, dx	;@0522F
	add	bx, 8	;@05231
	call	SAME_BASE_AND_SIZE	;@05234
	je	@@10	;@05237
	sub	bx, 10h	;@05239
	call	SAME_BASE_AND_SIZE	;@0523C
	je	@@10	;@0523F
	mov	word ptr [bp+FR_AX], 9	;@05241
	or	word ptr [bp+FR_FLAGS], 1	;@05246
	pop	ds	;@0524A
	jmp	@@18	;@0524B
@@10:	mov	dx, bx	;@0524E
	jmp	@@9	;@05250
@@11:	mov	ax, word ptr [bp+FR_DX]	;@05252
	mov	bx, word ptr [bp+FR_AX]	;@05255
	xor	bh, bh	;@05258
	cmp	bx, 7	;@0525A
	jne	@@12	;@0525D
	call	TASK_DATA	;@0525F
	mov	word ptr ds:[TASK_INT7_SEL], dx	;@05262
	mov	bx, word ptr [bp+FR_DX]	;@05266
	mov	word ptr ds:[TASK_INT7_OFF], bx	;@05269
	jmp	@@16	;@0526D
@@12:	mov	ds, word ptr cs:SEL_IDT_ALIAS	;@05270
	mov	si, bx	;@05275
	shl	si, 3	;@05277
	cmp	bx, 0Dh	;@0527A
	jne	@@13	;@0527D
	call	@@3	;@0527F
	pop	ds	;@05282
	jmp	@@18	;@05283
@@13:	push	ds	;@05286
	push	si	;@05287
	push	cx	;@05288
	mov	cx, dx	;@05289
	call	DESCRIPTOR_ADDRESS	;@0528B
	pop	cx	;@0528E
	mov	al, byte ptr [si+D_LIMIT_HI]	;@0528F
	shr	al, 6	;@05292
	and	al, 1	;@05295
	pop	si	;@05297
	pop	ds	;@05298
	and	byte ptr [si+G_ACCESS], 0F7h	;@05299
	or	al, al	;@0529D
	je	@@14	;@0529F
	or	byte ptr [si+G_ACCESS], 8	;@052A1
@@14:	test	dx, 4	;@052A5
	je	@@15	;@052A9
	cmp	bx, 19h	;@052AB
	jbe	@@15	;@052AE
	or	byte ptr [si+G_ACCESS], 1	;@052B0
@@15:	mov	bx, word ptr [bp+FR_DX]	;@052B4
	mov	ax, word ptr [bp+FR_DX+2]	;@052B7
	cli	;@052BA
	mov	word ptr [si+G_OFFSET], bx	;@052BB
	mov	word ptr [si+G_OFFSET_HI], ax	;@052BD
	mov	word ptr [si+G_SELECTOR], dx	;@052C0
@@16:	pop	ds	;@052C3
	mov	ax, word ptr [bp+FR_AX]	;@052C4
	cmp	al, 0Bh	;@052C7
	jne	@@17	;@052C9
	jmp	@@18	;@052CB
@@17:	mov	dx, word ptr [bp+FR_DX]	;@052CE
	mov	bx, ds	;@052D1
	call	@@19	;@052D3
@@18:	pop	ds	;@052D6
	ret	;@052D7
@@19:	push	es	;@052D8
	push	di	;@052D9
	mov	es, word ptr cs:SEL_COMM_AREA	;@052DA
	push	ds	;@052DF
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@052E0
	test	word ptr ds:[KD_OPTION_FLAGS], 2	;@052E5
	je	@@20	;@052EB
	push	cx	;@052ED
	push	dx	;@052EE
	mov	dx, offset MSG_VECTOR_CHANGE	;@052EF
	call	PRINT_DOLLAR	;@052F2
	pop	dx	;@052F5
	mov	cx, ax	;@052F6
	call	PRINT_HEX	;@052F8
	mov	cx, bx	;@052FB
	call	PRINT_HEX	;@052FD
	mov	cx, dx	;@05300
	call	PRINT_HEX	;@05302
	push	dx	;@05305
	mov	dx, offset MSG_CRLF_1	;@05306
	call	PRINT_DOLLAR	;@05309
	pop	dx	;@0530C
	pop	cx	;@0530D
@@20:	pop	ds	;@0530E
	cmp	al, 2	;@0530F
	jne	@@21	;@05311
	jmp	@@32	;@05313
@@21:	cmp	al, 8	;@05316
	jb	@@22	;@05318
	cmp	al, 0Fh	;@0531A
	ja	@@22	;@0531C
	jmp	@@32	;@0531E
@@22:	cmp	al, 15h	;@05321
	jne	@@23	;@05323
	jmp	@@32	;@05325
@@23:	cmp	al, 1Bh	;@05328
	jne	@@24	;@0532A
	jmp	@@32	;@0532C
@@24:	cmp	al, 1Ch	;@0532F
	jne	@@25	;@05331
	jmp	@@32	;@05333
@@25:	cmp	al, 24h	;@05336
	jne	@@26	;@05338
	jmp	@@32	;@0533A
@@26:	cmp	al, 28h	;@0533D
	jne	@@27	;@0533F
	jmp	@@32	;@05341
@@27:	cmp	al, 4Ah	;@05344
	jne	@@28	;@05346
	jmp	@@32	;@05348
@@28:	cmp	al, 70h	;@0534B
	jb	@@29	;@0534D
	cmp	al, 77h	;@0534F
	ja	@@29	;@05351
	jmp	@@32	;@05353
@@29:	cmp	al, 0F8h	;@05356
	jne	@@30	;@05358
	jmp	@@32	;@0535A
@@30:	cmp	al, 0FAh	;@0535D
	jb	@@31	;@0535F
	cmp	al, 0FBh	;@05361
	ja	@@31	;@05363
	jmp	@@32	;@05365
@@31:	jmp	@@34	;@05368
@@32:	push	ax	;@0536B
	mov	al, 1	;@0536C
	call	GET_PACKET	;@0536E
	pop	ax	;@05371
	xor	ah, ah	;@05372
	test	bx, 4	;@05374
	jne	@@33	;@05378
	inc	ah	;@0537A
@@33:	mov	word ptr es:[di+PK_REQUEST], 4	;@0537C
	mov	word ptr es:[di+PK_FUNCTION], 6	;@05382
	mov	word ptr es:[di+PK_AX], ax	;@05388
	call	SEND_AND_WAIT	;@0538C
@@34:	pop	di	;@0538F
	pop	es	;@05390
	ret	;@05391
@@35:	ret	;@05392
@@36:	ret	;@05393
; DOS_GET_PM_VECTOR: Get interrupt vector (INT 21h AH=35h) for the interrupt in the caller's AL:
; returns the IDT gate's offset in the frame's BX and selector in ES. INT 0Dh reports a hooked
; handler from the kernel's table if one is set, and kernel selectors are mapped to their user
; visible aliases (20h to 0A3h, 100h to 5Bh, a bad LDT selector to 0).
DOS_GET_PM_VECTOR	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ds	;@05394
	mov	bx, word ptr [bp+FR_AX]	;@05395
	xor	bh, bh	;@05398
	call	TRACE_BIOS_TABLE_VECTOR	;@0539A
	mov	ds, word ptr cs:SEL_IDT_ALIAS	;@0539D
	shl	bx, 3	;@053A2
	cmp	bx, 68h	;@053A5
	jne	@@38	;@053A8
	push	ds	;@053AA
	mov	ax, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@053AB
	mov	ds, ax	;@053AF
	cmp	byte ptr ds:[bx+VECTOR_THUNKS+VT_MODE], 0	;@053B1
	je	@@37	;@053B6
	mov	ax, word ptr ds:[bx+VECTOR_THUNKS+VT_OFFSET]	;@053B8
	mov	word ptr [bp+FR_BX], ax	;@053BC
	mov	ax, word ptr ds:[bx+VECTOR_THUNKS+VT_SELECTOR]	;@053BF
	mov	word ptr [bp+FR_ES], ax	;@053C3
	pop	ds	;@053C6
	jmp	@@42	;@053C7
@@37:	pop	ds	;@053CA
@@38:	mov	si, bx	;@053CB
	mov	bx, word ptr [si+G_OFFSET]	;@053CD
	mov	ax, word ptr [si+G_OFFSET_HI]	;@053CF
	mov	word ptr [bp+FR_BX], bx	;@053D2
	mov	word ptr [bp+FR_BX+2], ax	;@053D5
	mov	dx, word ptr [si+G_SELECTOR]	;@053D8
	mov	word ptr [bp+FR_ES], dx	;@053DB
	test	dx, 4	;@053DE
	je	@@40	;@053E2
	push	ds	;@053E4
	push	es	;@053E5
	push	si	;@053E6
	push	di	;@053E7
	mov	di, dx	;@053E8
	call	CHECK_LDT_SELECTOR	;@053EA
	cmp	ax, 0	;@053ED
	je	@@39	;@053F0
	mov	word ptr [bp+FR_ES], 0	;@053F2
@@39:	pop	di	;@053F7
	pop	si	;@053F8
	pop	es	;@053F9
	pop	ds	;@053FA
@@40:	cmp	word ptr [bp+FR_ES], 20h	;@053FB
	jne	@@41	;@053FF
	mov	word ptr [bp+FR_ES], 0A3h	;@05401
@@41:	cmp	word ptr [bp+FR_ES], 100h	;@05406
	jne	@@42	;@0540B
	mov	word ptr [bp+FR_ES], 5Bh	;@0540D
@@42:	pop	ds	;@05412
	ret	;@05413
; INT21_85_86: INT 21h functions 85h, 86h (from INT21_TABLE): exchange the vector AL. The old
; vector (DOS function 35h) goes back in DX:BX; the new one is the caller's DX:BX (function 25h).
INT21_85_86	equ	$
	push	ds	;@05414
	mov	ax, word ptr [bp+FR_AX]	;@05415
	mov	ah, 35h	;@05418
	call	DOS_INT21	;@0541A
	mov	ds, word ptr [bp+FR_DX]	;@0541D
	mov	dx, word ptr [bp+FR_BX]	;@05420
	mov	word ptr [bp+FR_DX], es	;@05423
	mov	word ptr [bp+FR_BX], bx	;@05426
	mov	ah, 25h	;@05429
	call	DOS_INT21	;@0542B
	pop	ds	;@0542E
	ret	;@0542F
	ret	; (two more returns, not reached)	;@05430
	ret	;@05431
; TRACE_BIOS_TABLE_VECTOR: Called by both INT21_25_SET_VECTOR (call @@43 at 05209) and
; DOS_GET_PM_VECTOR with the vector number in BL. For vectors 1Dh to 1Fh (BIOS table pointers, not
; code) it sends trace 15h with the vector. Always returns with carry clear.
TRACE_BIOS_TABLE_VECTOR	equ	$	; (an equate: a label would end the routine's @@ scope)
@@43:	cmp	bl, 1Dh	;@05432
	jb	@@44	;@05435
	cmp	bl, 1Fh	;@05437
	ja	@@44	;@0543A
	jmp	@@45	;@0543C
	db	0EBh, 2, 90h	; (not reached: a jump to the ret at 5443h)	;@0543F
@@44:	clc	;@05442
	ret	;@05443
@@45:	xor	bh, bh	;@05444
	push	bx	;@05446
	push	2	;@05447
	push	15h	;@05449
	call	SEND_TRACE	;@0544B
	add	sp, 6	;@0544E
	clc	;@05451
	ret	;@05452
INT21_E4_TABLE	dw	offset INT21_E4_REFLECT	; 0	;@05453
	dw	offset INT21_E4_CALL_KERNEL	; 1	;@05455
	dw	offset INT21_E4_SET_TASK_GATE	; 2	;@05457
	dw	offset INT21_E4_RESTORE_GATE	; 3	;@05459
; INT21_E4: INT 21h function E4h (from INT21_EXT_TABLE): the subfunction in AL through
; INT21_E4_TABLE; others fail with AX 1 and carry. The bound check lets AL 4 through, which jumps
; through the first word of this routine's own code (bytes 8Bh, 5Eh: the word 5E8Bh), an off-by-one (05466).
INT21_E4:	mov	bx, word ptr [bp+FR_AX]	;@0545B
	xor	bh, bh	;@0545E
	shl	bx, 1	;@05460
	and	word ptr [bp+FR_FLAGS], -2	;@05462
	cmp	bx, 0	; unsigned: BX is never below 0	;@05466
	jb	@@1	;@05469
	cmp	bx, 8	; a bug: ja lets BX 8 (AL 4) through, one past the four entries (jae was meant)	;@0546B
	ja	@@1	;@0546E
	jmp	word ptr cs:[bx+INT21_E4_TABLE]	;@05470
	jmp	@@2	; (not reached)	;@05475
@@1:	jmp	@@2	;@05478
@@2:	mov	word ptr [bp+FR_AX], 1	;@0547B
	or	word ptr [bp+FR_FLAGS], 1	;@05480
	ret	;@05484
; INT21_E4_REFLECT: function E4h AL 0: interrupt BL reflected to its real-mode vector (REFLECT_IRQ
; with BX = BL times 4). (It was named INT21_E4_NOTIFY.)
INT21_E4_REFLECT:	mov	bx, word ptr [bp+FR_BX]	;@05485
	xor	bh, bh	;@05488
	shl	bx, 2	;@0548A
	call	REFLECT_IRQ	;@0548D
	ret	;@05490
; INT21_E4_CALL_KERNEL: function E4h AL 1: a far call to ES:BX, where ES is one of the program's
; aliases of kernel code (A3h for 20h, 5Bh for 100h; others fail with carry). The target is
; patched into the far call at E4_CALL_PATCH, made between TASK_ENTRY_SAVE and TASK_ENTRY_RETURN.
INT21_E4_CALL_KERNEL:	push	ds	;@05491
	mov	ax, word ptr [bp+FR_ES]	;@05492
	cmp	ax, 0A3h	;@05495
	jne	@@1	;@05498
	mov	ax, 20h	;@0549A
	jmp	@@3	;@0549D
@@1:	cmp	ax, 5Bh	;@054A0
	jne	@@2	;@054A3
	mov	ax, 100h	;@054A5
	jmp	@@3	;@054A8
@@2:	or	word ptr [bp+FR_FLAGS], 1	;@054AB
	jmp	@@4	;@054AF
@@3:	mov	bx, word ptr [bp+FR_BX]	;@054B2
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@054B5
	mov	word ptr ds:[E4_CALL_PATCH+3], ax	;@054BA
	mov	word ptr ds:[E4_CALL_PATCH+1], bx	;@054BD
	call	TASK_ENTRY_SAVE	;@054C1
	pushf	;@054C4
E4_CALL_PATCH	equ	$	; call far 0:0, its target patched above
	db	9Ah	;@054C5
	dw	0, 0
	call	TASK_ENTRY_RETURN	;@054CA
@@4:	pop	ds	;@054CD
	ret	;@054CE
	ret	; (not reached)	;@054CF
; CREATE_INTERRUPT_TASK: a TSS made (ALLOC_TSS) for a task entered at the caller's DS:DX with the
; stack ES:CX, in the current LDT, linked back to the current task (TASK_BACK_TSS). AX is the new
; TSS selector, 0 when none could be made.
CREATE_INTERRUPT_TASK:	push	ds	;@054D0
	call	ALLOC_TSS	;@054D1
	jae	@@1	;@054D4
	xor	ax, ax	;@054D6
	jmp	short @@2	;@054D8
@@1:	push	ax	;@054DA
	mov	ax, ds	;@054DB
	mov	ds, bx	;@054DD
	mov	word ptr ds:[T_CS], ax	;@054DF
	mov	ax, word ptr [bp+FR_DX]	;@054E2
	mov	word ptr ds:[T_IP], ax	;@054E5
	mov	ax, word ptr [bp+FR_ES]	;@054E8
	mov	word ptr ds:[T_SS], ax	;@054EB
	mov	ax, word ptr [bp+FR_CX]	;@054EE
	mov	word ptr ds:[T_SP], ax	;@054F1
	sldt	ax	;@054F4
	mov	word ptr ds:[T_LDT], ax	;@054F7
	str	ax	;@054FA
	mov	word ptr ds:[TASK_BACK_TSS], ax	;@054FD
	pop	ax	;@05500
@@2:	pop	ds	;@05501
	ret	;@05502
; INT21_E4_RESTORE_GATE: function E4h AL 3: the IDT gate of interrupt BL, if it is a task gate
; (E5h), given back the gate saved in its task's block (TASK_SAVED_GATE), and the task's TSS
; freed; AX 14h and carry if it is not a task gate.
INT21_E4_RESTORE_GATE:	push	ds	;@05503
	push	es	;@05504
	mov	bx, word ptr [bp+FR_BX]	;@05505
	xor	bh, bh	;@05508
	shl	bx, 3	;@0550A
	mov	es, word ptr cs:SEL_IDT_ALIAS	;@0550D
	cmp	byte ptr es:[bx+G_ACCESS], -1Bh	;@05512
	je	@@1	;@05517
	or	word ptr [bp+FR_FLAGS], 1	;@05519
	mov	word ptr [bp+FR_AX], 14h	;@0551D
	jmp	@@3	;@05522
@@1:	mov	ax, word ptr es:[bx+G_SELECTOR]	;@05525
	push	ax	;@05529
	call	TASK_DATA_OF	;@0552A
	mov	si, TASK_SAVED_GATE	;@0552D
	mov	di, bx	;@05530
	mov	cx, 8	;@05532
	cld	;@05535
@@2:	rep	movsb	;@05536
	mov	es, word ptr cs:SEL_COMM_AREA	;@05538
	mov	bx, ds	;@0553D
	xor	ax, ax	;@0553F
	mov	ds, ax	;@05541
	pop	ax	;@05543
	push	bx	;@05544
	call	FREE_SEGMENT_PAGES	;@05545
	pop	ax	;@05548
	call	CLEAR_ACCESS	;@05549
@@3:	pop	es	;@0554C
	pop	ds	;@0554D
	ret	;@0554E
; INT21_E4_SET_TASK_GATE: function E4h AL 2: a task made (CREATE_INTERRUPT_TASK), the IDT gate of
; interrupt BL saved in its block (TASK_SAVED_GATE) and made a task gate (E5h) to it; carry when
; no task could be made.
INT21_E4_SET_TASK_GATE:	push	ds	;@0554F
	push	es	;@05550
	call	CREATE_INTERRUPT_TASK	;@05551
	cmp	ax, 0	;@05554
	je	@@2	;@05557
	mov	bx, word ptr [bp+FR_BX]	;@05559
	xor	bh, bh	;@0555C
	shl	bx, 3	;@0555E
	call	TASK_DATA_OF	;@05561
	push	ds	;@05564
	pop	es	;@05565
	mov	di, TASK_SAVED_GATE	;@05566
	mov	ds, word ptr cs:SEL_IDT_ALIAS	;@05569
	mov	si, bx	;@0556E
	mov	cx, 8	;@05570
	cld	;@05573
@@1:	rep	movsb	;@05574
	mov	word ptr [bx+G_SELECTOR], ax	;@05576
	mov	byte ptr [bx+G_ACCESS], -1Bh	;@05579
	jmp	@@3	;@0557D
@@2:	or	word ptr [bp+FR_FLAGS], 1	;@05580
@@3:	pop	es	;@05584
	pop	ds	;@05585
	ret	;@05586
	db	0, 0, 0, 0, 0, 0, 0, 0, 0	;@05587

; DESCRIPTOR_ADDRESS: DS:SI = the descriptor of the selector CX (in the GDT or the LDT).
DESCRIPTOR_ADDRESS:	push	ax	;@05590
	push	bx	;@05591
	mov	ax, cx	;@05592
	shr	ax, 2	;@05594
	and	ax, 1	;@05597
	mov	si, cx	;@0559A
	shr	si, 3	;@0559C
	cmp	ax, 0	;@0559F
	jne	@@1	;@055A2
	mov	ds, word ptr cs:SEL_GDT_ALIAS	;@055A4
	jmp	@@2	;@055A9
@@1:	call	TASK_LDT_DATA	;@055AC
@@2:	shl	si, 3	;@055AF
	pop	bx	;@055B2
	pop	ax	;@055B3
	ret	;@055B4

; DESCRIPTOR_LIMIT: AX:BX = the size of the segment of the descriptor at DS:SI (its limit plus 1,
; times 4K when the granularity bit is set).
DESCRIPTOR_LIMIT:	push	cx	;@055B5
	push	dx	;@055B6
	mov	bx, word ptr [si+D_LIMIT]	;@055B7
	mov	al, byte ptr [si+D_LIMIT_HI]	;@055B9
	mov	cl, al	;@055BC
	and	ax, 0Fh	;@055BE
	add	bx, 1	;@055C1
	adc	ax, 0	;@055C4
	and	cl, 80h	;@055C7
	je	@@1	;@055CA
	push	cx	;@055CC
	mov	cl, 0Ch	;@055CD
	call	SHL_32_B	;@055CF
	pop	cx	;@055D2
@@1:	pop	dx	;@055D3
	pop	cx	;@055D4
	ret	;@055D5

; SET_WINDOW_BASE: the memory window (GDT descriptor 30h) given the base AX:BX. (It was named
; SET_GDT_BASE.)
SET_WINDOW_BASE:	push	ds	;@055D6
	mov	ds, word ptr cs:SEL_GDT_ALIAS	;@055D7
	mov	word ptr ds:[GDT_WINDOW_BASE_LO], bx	;@055DC
	mov	byte ptr ds:[GDT_WINDOW_BASE_MID], al	;@055E0
	mov	byte ptr ds:[GDT_WINDOW_BASE_HI], ah	;@055E3
	pop	ds	;@055E7
	ret	;@055E8

; ADVANCE_WINDOW: the memory window's base (descriptor 30h) moved on by AX:BX; AX:BX the new base,
; CX:DX the old AX:BX. (It was named GDT_ALIAS_ADDRESS.)
ADVANCE_WINDOW:	push	si	;@055E9
	push	ds	;@055EA
	mov	si, word ptr cs:SEL_GDT_ALIAS	;@055EB
	mov	ds, si	;@055F0
	mov	si, 30h	;@055F2
	push	ax	;@055F5
	push	bx	;@055F6
	mov	bx, word ptr [si+D_BASE_LO]	;@055F7
	mov	al, byte ptr [si+D_BASE_MID]	;@055FA
	mov	ah, byte ptr [si+D_BASE_HI]	;@055FD
	pop	dx	;@05600
	pop	cx	;@05601
	add	bx, dx	;@05602
	adc	ax, cx	;@05604
	mov	word ptr [si+D_BASE_LO], bx	;@05606
	mov	byte ptr [si+D_BASE_MID], al	;@05609
	mov	byte ptr [si+D_BASE_HI], ah	;@0560C
	pop	ds	;@0560F
	pop	si	;@05610
	ret	;@05611
; SELECTOR_IS_SPECIAL: Tests the descriptor of the selector in AX. For a GDT selector carry is
; set when the limit is zero. For an LDT selector carry is set when bit 13 of the task GDT alias
; entry is set. All registers are kept.
SELECTOR_IS_SPECIAL	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	es	;@05612
	push	ds	;@05613
	push	si	;@05614
	push	bx	;@05615
	push	ax	;@05616
	push	cx	;@05617
	mov	cx, ax	;@05618
	call	DESCRIPTOR_ADDRESS	;@0561A
	pop	cx	;@0561D
	mov	bx, ax	;@0561E
	shr	bx, 2	;@05620
	and	bx, 1	;@05623
	cmp	bx, 0	;@05626
	jne	@@1	;@05629
	mov	al, byte ptr [si+D_LIMIT_HI]	;@0562B
	shr	al, 7	;@0562E
	cmp	al, 0	;@05631
	jne	@@3	;@05633
	mov	bx, word ptr [si+D_LIMIT]	;@05635
	mov	al, byte ptr [si+D_LIMIT_HI]	;@05637
	and	ax, 0Fh	;@0563A
	add	bx, 1	;@0563D
	adc	ax, 0	;@05640
	xor	bx, 1	;@05643
	or	ax, bx	;@05646
	je	@@2	;@05648
	jmp	@@3	;@0564A
	jmp	@@2	;@0564D
@@1:	call	TASK_GDT_ALIAS	;@05650
	mov	bx, word ptr es:[si+SG_FLAGS]	;@05653
	rol	bx, 3	;@05656
	and	bx, 1	;@05659
	cmp	bx, 0	;@0565C
	jne	@@2	;@0565F
	jmp	@@3	;@05661
@@2:	stc	;@05664
	jmp	@@4	;@05665
@@3:	clc	;@05668
@@4:	pop	ax	;@05669
	pop	bx	;@0566A
	pop	si	;@0566B
	pop	ds	;@0566C
	pop	es	;@0566D
	ret	;@0566E

; SET_DESCRIPTOR_BASE: the descriptor of the selector CX given the base AX:BX.
SET_DESCRIPTOR_BASE:	push	ds	;@0566F
	push	si	;@05670
	push	cx	;@05671
	call	DESCRIPTOR_ADDRESS	;@05672
	mov	word ptr [si+D_BASE_LO], bx	;@05675
	mov	byte ptr [si+D_BASE_MID], al	;@05678
	mov	byte ptr [si+D_BASE_HI], ah	;@0567B
	pop	cx	;@0567E
	pop	si	;@0567F
	pop	ds	;@05680
	ret	;@05681

; ALLOC_TASK_SELECTOR: CX = a selector for the real mode segment AX (base AX times 16), the next
; not-present one of the task's ring of 20h (TASK_SEGPOOL_NEXT, from _LAST back to _FIRST;
; ALLOC_SELECTOR_POOL), marked present; A7h for a segment below 40h. FREE_TASK_SELECTOR marks it
; free again. A bug: when all 20h are present the search (056AD) loops for ever. The code after
; its ret (056DB, 0572F, 0574A) has no label and is not reached.
ALLOC_TASK_SELECTOR:	cmp	ax, 40h	;@05682
	jb	@@3	;@05685
	push	ds	;@05687
	push	di	;@05688
	push	ax	;@05689
	push	bx	;@0568A
@@1:	str	cx	;@0568B
	add	cx, 8	;@0568E
	mov	ds, cx	;@05691
	mov	di, word ptr ds:[TASK_SEGPOOL_NEXT]	;@05693
	cmp	di, word ptr ds:[TASK_SEGPOOL_LAST]	;@05697
	je	@@4	;@0569B
	add	word ptr ds:[TASK_SEGPOOL_NEXT], 8	;@0569D
@@2:	and	di, -8	;@056A2
	mov	ds, word ptr ds:[TASK_LDT_ALIAS]	;@056A5
	test	byte ptr [di+D_ACCESS], 80h	;@056A9
	jne	@@1	;@056AD
	or	byte ptr [di+D_ACCESS], 80h	;@056AF
	mov	bx, ax	;@056B3
	mov	al, 4	;@056B5
	call	SHL_32	;@056B7
	mov	word ptr [di+D_BASE_LO], bx	;@056BA
	mov	byte ptr [di+D_BASE_MID], al	;@056BD
	mov	byte ptr [di+D_BASE_HI], ah	;@056C0
	mov	cx, di	;@056C3
	or	cx, 4	;@056C5
	pop	bx	;@056C8
	pop	ax	;@056C9
	pop	di	;@056CA
	pop	ds	;@056CB
	ret	;@056CC
@@3:	mov	cx, 0A7h	;@056CD
	ret	;@056D0
@@4:	mov	cx, word ptr ds:[TASK_SEGPOOL_FIRST]	;@056D1
	mov	word ptr ds:[TASK_SEGPOOL_NEXT], cx	;@056D5
	jmp	@@2	;@056D9
	push	ax	;@056DB
	push	bx	;@056DC
	push	cx	;@056DD
	push	dx	;@056DE
	push	si	;@056DF
	push	ds	;@056E0
	mov	ds, word ptr cs:SEL_GDT_ALIAS	;@056E1
	mov	si, 30h	;@056E6
	mov	bx, cx	;@056E9
	mov	al, 4	;@056EB
	call	SHL_32	;@056ED
	push	ax	;@056F0
	push	bx	;@056F1
	mov	bx, word ptr [si+D_BASE_LO]	;@056F2
	mov	al, byte ptr [si+D_BASE_MID]	;@056F5
	mov	ah, byte ptr [si+D_BASE_HI]	;@056F8
	pop	dx	;@056FB
	pop	cx	;@056FC
	add	bx, dx	;@056FD
	adc	ax, cx	;@056FF
	mov	word ptr [si+D_BASE_LO], bx	;@05701
	mov	byte ptr [si+D_BASE_MID], al	;@05704
	mov	byte ptr [si+D_BASE_HI], ah	;@05707
	pop	ds	;@0570A
	pop	si	;@0570B
	pop	dx	;@0570C
	pop	cx	;@0570D
	pop	bx	;@0570E
	pop	ax	;@0570F
	ret	;@05710

; SELECTOR_SEGMENT: AX = the base of the selector CX over 16 (a real mode segment, its low 16
; bits); BX and CX kept. (It was named SELECTOR_BASE.)
SELECTOR_SEGMENT:	push	ds	;@05711
	push	si	;@05712
	push	cx	;@05713
	push	bx	;@05714
	call	DESCRIPTOR_ADDRESS	;@05715
	mov	bx, word ptr [si+D_BASE_LO]	;@05718
	mov	al, byte ptr [si+D_BASE_MID]	;@0571B
	mov	ah, byte ptr [si+D_BASE_HI]	;@0571E
	push	cx	;@05721
	mov	cl, 4	;@05722
	call	SHR_32_B	;@05724
	pop	cx	;@05727
	mov	ax, bx	;@05728
	pop	bx	;@0572A
	pop	cx	;@0572B
	pop	si	;@0572C
	pop	ds	;@0572D
	ret	;@0572E
	push	0E0h	;@0572F
	pop	ds	;@05732
	ret	;@05733

; SELECTOR_IS_32: ZF clear when the selector AX's descriptor has the default size bit (a 32-bit
; segment); AX itself is popped back unchanged, so the flag is the only result.
SELECTOR_IS_32:	push	ds	;@05734
	push	si	;@05735
	push	ax	;@05736
	push	cx	;@05737
	mov	cx, ax	;@05738
	call	DESCRIPTOR_ADDRESS	;@0573A
	pop	cx	;@0573D
	mov	al, byte ptr [si+D_LIMIT_HI]	;@0573E
	shr	al, 6	;@05741
	and	al, 1	;@05744
	pop	ax	;@05746
	pop	si	;@05747
	pop	ds	;@05748
	ret	;@05749
	push	ax	;@0574A
	push	bx	;@0574B
	mov	ax, 1	;@0574C
	call	ALLOC_SELECTORS	;@0574F
	cmp	ax, 0	;@05752
	jne	@@1	;@05755
	mov	cx, bx	;@05757
	shl	cx, 3	;@05759
	or	cx, 4	;@0575C
	jmp	@@4	;@0575F
@@1:	mov	cx, 1	;@05762
	call	FIND_FREE_GDT	;@05765
	jb	@@2	;@05768
	mov	cx, ax	;@0576A
	jmp	@@4	;@0576C
@@2:	push	0	;@0576F
	push	4Dh	;@05771
	call	SEND_TRACE	;@05773
	add	sp, 4	;@05776
	call	TRACE_ENABLED	;@05779
	jb	@@3	;@0577C
	push	0	;@0577E
	push	53h	;@05780
	call	SEND_TRACE	;@05782
	add	sp, 4	;@05785
	jmp	ABORT_TO_KERNEL	;@05788
@@3:	int	3	;@0578B
@@4:	and	cx, -4	;@0578C
	pop	bx	;@0578F
	pop	ax	;@05790
	ret	;@05791

; FREE_TASK_SELECTOR: the selector CX given back (0 ignored; A7h kept when TASK_SPECIAL is set):
; one of the task's ring (ALLOC_TASK_SELECTOR) only marked not present; another GDT selector
; CLEAR_ACCESS; another LDT one its descriptor and SEG_INFO entry cleared. DS or ES holding it is
; set to 0.
FREE_TASK_SELECTOR:	cmp	cx, 0	;@05792
	jne	@@1	;@05795
	ret	;@05797
@@1:	push	ax	;@05798
	push	bx	;@05799
	push	si	;@0579A
	cmp	cx, 0A7h	;@0579B
	jne	@@2	;@0579F
	push	ds	;@057A1
	call	TASK_DATA	;@057A2
	mov	al, byte ptr ds:[TASK_SPECIAL]	;@057A5
	pop	ds	;@057A8
	cmp	al, 0	;@057A9
	je	@@2	;@057AB
	jmp	@@11	;@057AD
@@2:	test	cx, 4	;@057B0
	je	@@6	;@057B4
	mov	bx, ds	;@057B6
	call	TASK_DATA	;@057B8
	cmp	cx, word ptr ds:[TASK_SEGPOOL_FIRST]	;@057BB
	jb	@@5	;@057BF
	cmp	cx, word ptr ds:[TASK_SEGPOOL_LAST]	;@057C1
	ja	@@5	;@057C5
	mov	ds, word ptr ds:[TASK_LDT_ALIAS]	;@057C7
	and	cl, 0FBh	;@057CB
	xchg	bx, cx	;@057CE
	and	byte ptr [bx+D_ACCESS], 7Fh	;@057D0
	xchg	bx, cx	;@057D4
	or	cl, 4	;@057D6
	cmp	bx, cx	;@057D9
	jne	@@3	;@057DB
	xor	bx, bx	;@057DD
	mov	ds, bx	;@057DF
@@3:	mov	ax, es	;@057E1
	cmp	ax, cx	;@057E3
	jne	@@4	;@057E5
	xor	ax, ax	;@057E7
	mov	es, ax	;@057E9
@@4:	mov	ds, bx	;@057EB
	jmp	@@11	;@057ED
@@5:	mov	ds, bx	;@057F0
@@6:	xor	bx, bx	;@057F2
	mov	ax, ds	;@057F4
	cmp	ax, cx	;@057F6
	jne	@@7	;@057F8
	mov	ds, bx	;@057FA
@@7:	mov	ax, es	;@057FC
	cmp	ax, cx	;@057FE
	jne	@@8	;@05800
	mov	es, bx	;@05802
@@8:	test	cx, 4	;@05804
	jne	@@9	;@05808
	mov	ax, cx	;@0580A
	call	CLEAR_ACCESS	;@0580C
	jmp	@@11	;@0580F
@@9:	push	ds	;@05812
	push	es	;@05813
	call	TASK_LDT_DATA	;@05814
	call	TASK_GDT_ALIAS	;@05817
	mov	si, cx	;@0581A
	and	si, -8	;@0581C
	mov	cx, 4	;@0581F
@@10:	mov	word ptr es:[si], bx	;@05822
	mov	word ptr [si], bx	;@05825
	add	si, 2	;@05827
	loop	@@10	;@0582A
	pop	es	;@0582C
	pop	ds	;@0582D
@@11:	pop	si	;@0582E
	pop	bx	;@0582F
	pop	ax	;@05830
	ret	;@05831
; IS_INSTRUCTION_PREFIX: Sets ZF when AL is an instruction prefix byte (segment override,
; operand or address size, LOCK and a few others). Used by the INT 05h handler to skip prefixes
; before testing for a BOUND opcode.
IS_INSTRUCTION_PREFIX	equ	$	; (an equate: a label would end the routine's @@ scope)
	cmp	al, 67h	;@05832
	je	@@12	;@05834
	cmp	al, 0F0h	;@05836
	je	@@12	;@05838
	cmp	al, 66h	;@0583A
	je	@@12	;@0583C
	cmp	al, 2Eh	;@0583E
	je	@@12	;@05840
	cmp	al, 3Eh	;@05842
	je	@@12	;@05844
	cmp	al, 26h	;@05846
	je	@@12	;@05848
	cmp	al, 34h	; 34h and 35h are xor opcodes, not prefixes (FS and GS are 64h and 65h; the same list as FIX_SELECTOR_FAULT's at 0A19A)	;@0584A
	je	@@12	;@0584C
	cmp	al, 35h	;@0584E
	je	@@12	;@05850
	cmp	al, 36h	;@05852
@@12:	ret	;@05854
	db	0Bh dup (0)	;@05855
; INT21_80: INT 21h function 80h (from INT21_TABLE).
INT21_80	equ	$
	call	LARGEST_FREE_LESS_8K	;@05860
	mov	ax, cx	;@05863
	mov	bx, dx	;@05865
	push	cx	;@05867
	mov	cl, 0Ah	;@05868
	call	SHR_32_B	;@0586A
	pop	cx	;@0586D
	mov	word ptr [bp+FR_AX], bx	;@0586E
	mov	word ptr [bp+FR_AX+2], ax	;@05871
	ret	;@05874
; INT21_81: INT 21h function 81h (from INT21_TABLE).
INT21_81	equ	$
	mov	bx, word ptr [bp+FR_BX]	;@05875
	mov	al, 0Ah	;@05878
	call	SHL_32	;@0587A
	mov	cx, ax	;@0587D
	mov	dx, bx	;@0587F
	mov	bl, 1	;@05881
	mov	ah, 0E7h	;@05883
	call	DOS_INT21	;@05885
	jae	@@13	;@05888
	mov	ax, 0	;@0588A
	or	word ptr [bp+FR_FLAGS], 1	;@0588D
	jmp	@@14	;@05891
@@13:	xor	ax, 8	;@05894
	and	word ptr [bp+FR_FLAGS], -2	;@05897
@@14:	mov	ds, ax	;@0589B
	mov	word ptr [bp+FR_SI], 0	;@0589D
	ret	;@058A2
; INT21_87: INT 21h function 87h (from INT21_TABLE).
INT21_87	equ	$
	mov	cx, 0	;@058A3
	mov	dx, word ptr [bp+FR_CX]	;@058A6
	cmp	bx, 0	;@058A9
	jne	@@15	;@058AC
	inc	cx	;@058AE
@@15:	mov	bl, 1	;@058AF
	mov	ah, 0E7h	;@058B1
	call	DOS_INT21	;@058B3
	jae	@@16	;@058B6
	mov	ax, 0	;@058B8
	or	word ptr [bp+FR_FLAGS], 1	;@058BB
	jmp	@@17	;@058BF
@@16:	xor	ax, 8	;@058C2
	and	word ptr [bp+FR_FLAGS], -2	;@058C5
@@17:	mov	word ptr [bp+FR_DX], ax	;@058C9
	ret	;@058CC
; INT21_88: INT 21h function 88h (from INT21_TABLE).
INT21_88	equ	$
	push	es	;@058CD
	mov	bx, word ptr [bp+FR_CX]	;@058CE
	cmp	bx, 0	;@058D1
	jne	@@18	;@058D4
	mov	ax, 1	;@058D6
	jmp	@@19	;@058D9
@@18:	xor	ax, ax	;@058DC
@@19:	mov	cx, word ptr [bp+FR_DX]	;@058DE
	xor	ch, ch	;@058E1
	mov	dx, word ptr [bp+FR_BX]	;@058E3
	call	SELECTOR_FOR_LINEAR	;@058E6
	cmp	ax, 0	;@058E9
	jne	@@20	;@058EC
	mov	word ptr [bp+FR_AX], bx	;@058EE
	and	word ptr [bp+FR_FLAGS], -2	;@058F1
	jmp	@@21	;@058F5
@@20:	mov	word ptr [bp+FR_AX], 0	;@058F8
	or	word ptr [bp+FR_FLAGS], 1	;@058FD
@@21:	pop	es	;@05901
	ret	;@05902
; INT21_89: INT 21h function 89h (from INT21_TABLE).
INT21_89	equ	$
	push	ds	;@05903
	push	es	;@05904
	mov	di, word ptr [bp+FR_BX]	;@05905
	call	CHECK_LDT_SELECTOR	;@05908
	cmp	ax, 0	;@0590B
	je	@@22	;@0590E
	or	word ptr [bp+FR_FLAGS], 1	;@05910
	jmp	@@23	;@05914
@@22:	push	word ptr [bp+FR_ES]	;@05917
	push	word ptr [bp+FR_AX]	;@0591A
	mov	bx, word ptr [bp+FR_BX]	;@0591D
	mov	word ptr [bp+FR_ES], bx	;@05920
	call	INT21_49_FREE_SEGMENT	;@05923
	pop	word ptr [bp+FR_AX]	;@05926
	pop	word ptr [bp+FR_ES]	;@05929
@@23:	pop	es	;@0592C
	pop	ds	;@0592D
	ret	;@0592E

; IS_VALID_SELECTOR: AX = 0 when DI is a valid selector in protected mode (LAR), else FFFFh.
IS_VALID_SELECTOR:	push	bx	;@0592F
	mov	ax, 0FFFFh	;@05930
	smsw	bx	;@05933
	test	bx, 1	;@05936
	je	@@1	;@0593A
	lar	bx, di	;@0593C
	jne	@@1	;@0593F
	xor	ax, ax	;@05941
@@1:	pop	bx	;@05943
	ret	;@05944

; SAME_BASE_AND_SIZE: both selectors AX and BX checked.
SAME_BASE_AND_SIZE:	push	ax	;@05945
	push	bx	;@05946
	push	cx	;@05947
	push	dx	;@05948
	push	ds	;@05949
	push	es	;@0594A
	push	di	;@0594B
	push	si	;@0594C
	mov	cx, ax	;@0594D
	mov	di, ax	;@0594F
	call	IS_VALID_SELECTOR	;@05951
	or	ax, ax	;@05954
	jne	@@1	;@05956
	mov	di, bx	;@05958
	call	IS_VALID_SELECTOR	;@0595A
	or	ax, ax	;@0595D
	jne	@@1	;@0595F
	mov	ax, cx	;@05961
	push	bx	;@05963
	push	cx	;@05964
	mov	cx, ax	;@05965
	call	DESCRIPTOR_ADDRESS	;@05967
	pop	cx	;@0596A
	push	ds	;@0596B
	pop	es	;@0596C
	mov	di, si	;@0596D
	pop	bx	;@0596F
	push	cx	;@05970
	mov	cx, bx	;@05971
	call	DESCRIPTOR_ADDRESS	;@05973
	pop	cx	;@05976
	mov	bx, word ptr [si+D_BASE_LO]	;@05977
	mov	al, byte ptr [si+D_BASE_MID]	;@0597A
	mov	ah, byte ptr [si+D_BASE_HI]	;@0597D
	push	ax	;@05980
	push	bx	;@05981
	mov	bx, word ptr es:[di+D_BASE_LO]	;@05982
	mov	al, byte ptr es:[di+D_BASE_MID]	;@05986
	mov	ah, byte ptr es:[di+D_BASE_HI]	;@0598A
	pop	dx	;@0598E
	pop	cx	;@0598F
	sub	bx, dx	;@05990
	sbb	ax, cx	;@05992
	or	ax, bx	;@05994
	jne	@@1	;@05996
	mov	bx, word ptr [si+D_LIMIT]	;@05998
	mov	al, byte ptr [si+D_LIMIT_HI]	;@0599A
	and	ax, 0Fh	;@0599D
	add	bx, 1	;@059A0
	adc	ax, 0	;@059A3
	push	ax	;@059A6
	push	bx	;@059A7
	mov	bx, word ptr es:[di+D_LIMIT]	;@059A8
	mov	al, byte ptr es:[di+D_LIMIT_HI]	;@059AB
	and	ax, 0Fh	;@059AF
	add	bx, 1	;@059B2
	adc	ax, 0	;@059B5
	pop	dx	;@059B8
	pop	cx	;@059B9
	sub	bx, dx	;@059BA
	sbb	ax, cx	;@059BC
	or	ax, bx	;@059BE
	jne	@@1	;@059C0
@@1:	pop	si	;@059C2
	pop	di	;@059C3
	pop	es	;@059C4
	pop	ds	;@059C5
	pop	dx	;@059C6
	pop	cx	;@059C7
	pop	bx	;@059C8
	pop	ax	;@059C9
	ret	;@059CA
	db	5 dup (0)	;@059CB

; ADD_EXT_MEMORY_REGION: the GDT set up from the driver's tables.
ADD_EXT_MEMORY_REGION:	push	ax	;@059D0
	push	bx	;@059D1
	push	cx	;@059D2
	push	dx	;@059D3
	push	es	;@059D4
	push	di	;@059D5
	push	ds	;@059D6
	push	si	;@059D7
	xor	ax, ax	;@059D8
	xor	bx, bx	;@059DA
	call	SET_WINDOW_BASE	;@059DC
	push	ds	;@059DF
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@059E0
	mov	bx, word ptr ds:[KD_FREE_LINEAR]	;@059E5
	mov	ax, word ptr ds:[KD_FREE_LINEAR+2]	;@059E9
	add	bx, 0Fh	;@059EC
	adc	ax, 0	;@059EF
	push	cx	;@059F2
	mov	cl, 4	;@059F3
	call	SHR_32_B	;@059F5
	pop	cx	;@059F8
	sub	bx, 1	;@059F9
	sbb	ax, 0	;@059FC
	mov	word ptr es:[COMM_DOS_BLOCK], bx	;@059FF
	mov	word ptr es:[COMM_DOS_BLOCK+2], ax	;@05A04
	mov	bx, word ptr ds:[KD_EXT_MEMORY_BASE]	;@05A08
	mov	ax, word ptr ds:[KD_EXT_MEMORY_BASE+2]	;@05A0C
	add	bx, word ptr ds:[KD_EXT_MEMORY_SIZE]	;@05A0F
	adc	ax, word ptr ds:[KD_EXT_MEMORY_SIZE+2]	;@05A13
	push	cx	;@05A17
	mov	cl, 4	;@05A18
	call	SHR_32_B	;@05A1A
	pop	cx	;@05A1D
	mov	word ptr es:[COMM_EXT_MEM_TOP], bx	;@05A1E
	mov	word ptr es:[COMM_EXT_MEM_TOP+2], ax	;@05A23
	pop	ds	;@05A27
	mov	bx, word ptr es:[COMM_DOS_BLOCK]	;@05A28
	mov	ax, word ptr es:[COMM_DOS_BLOCK+2]	;@05A2D
	add	bx, 1	;@05A31
	adc	ax, 0	;@05A34
	push	ax	;@05A37
	push	bx	;@05A38
	push	ax	;@05A39
	push	bx	;@05A3A
	mov	bx, word ptr es:[COMM_EXT_MEM_TOP]	;@05A3B
	mov	ax, word ptr es:[COMM_EXT_MEM_TOP+2]	;@05A40
	pop	dx	;@05A44
	pop	cx	;@05A45
	sub	bx, dx	;@05A46
	sbb	ax, cx	;@05A48
	push	cx	;@05A4A
	mov	cl, 4	;@05A4B
	call	SHL_32_B	;@05A4D
	pop	cx	;@05A50
	mov	cx, ax	;@05A51
	mov	dx, bx	;@05A53
	pop	bx	;@05A55
	pop	ax	;@05A56
	push	cx	;@05A57
	mov	cl, 4	;@05A58
	call	SHL_32_B	;@05A5A
	pop	cx	;@05A5D
	call	ADD_MEMORY_REGION	;@05A5E
	pop	si	;@05A61
	pop	ds	;@05A62
	pop	di	;@05A63
	pop	es	;@05A64
	pop	dx	;@05A65
	pop	cx	;@05A66
	pop	bx	;@05A67
	pop	ax	;@05A68
	ret	;@05A69

; ADD_DOS_BLOCK_REGION: at start-up, the conventional memory block the driver took
; (DOS_BUFFER_SEGMENT, DOS_BUFFER_KB kilobytes) added to the linear memory pool as a region
; (ADD_MEMORY_REGION), when there is one. (It was named FREE_DOS_BUFFER.)
ADD_DOS_BLOCK_REGION:	push	ds	;@05A6A
	push	es	;@05A6B
	push	bx	;@05A6C
	push	ax	;@05A6D
	push	bx	;@05A6E
	push	cx	;@05A6F
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@05A70
	mov	bx, word ptr ds:[DOS_BUFFER_KB]	;@05A75
	cmp	bx, 0	;@05A79
	jne	@@1	;@05A7C
	jmp	@@2	;@05A7E
@@1:	mov	al, 0Ah	;@05A81
	call	SHL_32	;@05A83
	mov	cx, ax	;@05A86
	mov	dx, bx	;@05A88
	mov	bx, word ptr ds:[DOS_BUFFER_SEGMENT]	;@05A8A
	mov	al, 4	;@05A8E
	call	SHL_32	;@05A90
	call	ADD_MEMORY_REGION	;@05A93
@@2:	pop	cx	;@05A96
	pop	bx	;@05A97
	pop	ax	;@05A98
	pop	bx	;@05A99
	pop	es	;@05A9A
	pop	ds	;@05A9B
	ret	;@05A9C

; LARGEST_FREE_PARAS, LARGEST_FREE_ROUNDED, LARGEST_FREE_LESS_8K: LARGEST_FREE_BLOCK in
; paragraphs (AX:BX), in bytes rounded down to a paragraph (CX:DX), and that less 2000h bytes, or 0
; (CX:DX): the "largest available" the allocation functions return with an error. (They were named
; GDT_ENTRY_LINEAR, GDT_ENTRY_PAGES and GDT_ENTRY_ABOVE_BASE.)
LARGEST_FREE_PARAS:	push	cx	;@05A9D
	push	dx	;@05A9E
	push	es	;@05A9F
	call	LARGEST_FREE_BLOCK	;@05AA0
	push	cx	;@05AA3
	mov	cl, 4	;@05AA4
	call	SHR_32_B	;@05AA6
	pop	cx	;@05AA9
	pop	es	;@05AAA
	pop	dx	;@05AAB
	pop	cx	;@05AAC
	ret	;@05AAD
; LARGEST_FREE_ROUNDED: LARGEST_FREE_PARAS shifted back by 4 bits, in CX:DX.
LARGEST_FREE_ROUNDED:	push	ax	;@05AAE
	push	bx	;@05AAF
	call	LARGEST_FREE_PARAS	;@05AB0
	push	cx	;@05AB3
	mov	cl, 4	;@05AB4
	call	SHL_32_B	;@05AB6
	pop	cx	;@05AB9
	mov	cx, ax	;@05ABA
	mov	dx, bx	;@05ABC
	pop	bx	;@05ABE
	pop	ax	;@05ABF
	ret	;@05AC0
; LARGEST_FREE_LESS_8K: LARGEST_FREE_ROUNDED less 2000h bytes, 0 when that is negative.
LARGEST_FREE_LESS_8K:	push	ax	;@05AC1
	push	bx	;@05AC2
	call	LARGEST_FREE_ROUNDED	;@05AC3
	mov	ax, cx	;@05AC6
	mov	bx, dx	;@05AC8
	sub	bx, 2000h	;@05ACA
	sbb	ax, 0	;@05ACE
	jge	@@1	;@05AD1
	xor	cx, cx	;@05AD3
	xor	dx, dx	;@05AD5
	jmp	@@2	;@05AD7
@@1:	mov	cx, ax	;@05ADA
	mov	dx, bx	;@05ADC
@@2:	pop	bx	;@05ADE
	pop	ax	;@05ADF
	ret	;@05AE0

; ALLOC_LINEAR_ROUNDED: linear memory of AX:BX bytes allocated (ALLOCATE_LINEAR), the size rounded
; up to a paragraph, or to a 4K page when it is 1 MB or more: AX 0 and the address in CX:DX, or
; AX 8 when the rounding overflows or there is not enough memory. A size of 0 returns AX 0 with
; CX:DX unchanged. (It was named ALLOC_PAGES.)
ALLOC_LINEAR_ROUNDED:	push	es	;@05AE1
	mov	es, word ptr cs:SEL_COMM_AREA	;@05AE2
	cmp	ax, 0	;@05AE7
	jne	@@1	;@05AEA
	cmp	bx, 0	;@05AEC
	jne	@@1	;@05AEF
	xor	ax, ax	;@05AF1
	jmp	@@6	;@05AF3
@@1:	add	bx, 0Fh	;@05AF6
	adc	ax, 0	;@05AF9
	jae	@@3	;@05AFC
@@2:	mov	ax, 8	;@05AFE
	jmp	@@6	;@05B01
@@3:	and	bx, -10h	;@05B04
	test	ax, 0FFF0h	;@05B07
	je	@@4	;@05B0A
	add	bx, 0FFFh	;@05B0C
	adc	ax, 0	;@05B10
	jb	@@2	;@05B13
	and	bx, 0F000h	;@05B15
@@4:	push	cx	;@05B19
	mov	cl, 4	;@05B1A
	call	SHR_32_B	;@05B1C
	pop	cx	;@05B1F
	call	@@8	;@05B20
	jae	@@5	;@05B23
	jmp	@@2	;@05B25
@@5:	mov	ax, cx	;@05B27
	mov	bx, dx	;@05B29
	push	cx	;@05B2B
	mov	cl, 4	;@05B2C
	call	SHL_32_B	;@05B2E
	pop	cx	;@05B31
	mov	cx, ax	;@05B32
	mov	dx, bx	;@05B34
	xor	ax, ax	;@05B36
@@6:	pop	es	;@05B38
	ret	;@05B39
APG_PAGES	equ	-2	; the routine at 05B3A (no label, not called in this file): BX on entry: the number of 4K pages wanted (inferred from the shift by 0Ch)
APG_DOS_BLOCK	equ	-6	; the DOS block pointer on entry (dword), put back when ALLOC_LINEAR_ROUNDED fails
	push	bp	;@05B3A
	mov	bp, sp	;@05B3B
	sub	sp, 6	;@05B3D
	mov	word ptr [bp+APG_PAGES], bx	;@05B40
	call	GET_DOS_BLOCK	;@05B43
	mov	word ptr [bp+APG_DOS_BLOCK], bx	;@05B46
	mov	word ptr [bp+APG_DOS_BLOCK+2], ax	;@05B49
	add	bx, 1	;@05B4C
	adc	ax, 0	;@05B4F
	or	bx, 0FFh	;@05B52
	call	SET_DOS_BLOCK	;@05B56
	mov	bx, word ptr [bp+APG_PAGES]	;@05B59
	mov	al, 0Ch	;@05B5C
	call	SHL_32	;@05B5E
	call	ALLOC_LINEAR_ROUNDED	;@05B61
	cmp	ax, 0	;@05B64
	je	@@7	;@05B67
	mov	bx, word ptr [bp+APG_DOS_BLOCK]	;@05B69
	mov	ax, word ptr [bp+APG_DOS_BLOCK+2]	;@05B6C
	call	SET_DOS_BLOCK	;@05B6F
@@7:	mov	sp, bp	;@05B72
	pop	bp	;@05B74
	ret	;@05B75
APL_PARAS	equ	-8	; @@8 (ALLOCATE_LINEAR for AX:BX paragraphs, CX:DX the result in paragraphs): AX:BX on entry: the paragraphs wanted (dword), given back in AX:BX
@@8:	push	bp	;@05B76
	mov	bp, sp	;@05B77
	sub	sp, 8	;@05B79
	mov	word ptr [bp+APL_PARAS], bx	;@05B7C
	mov	word ptr [bp+APL_PARAS+2], ax	;@05B7F
	push	cx	;@05B82
	mov	cl, 4	;@05B83
	call	SHL_32_B	;@05B85
	pop	cx	;@05B88
	call	ALLOCATE_LINEAR	;@05B89
	jb	@@9	;@05B8C
	push	cx	;@05B8E
	mov	cl, 4	;@05B8F
	call	SHR_32_B	;@05B91
	pop	cx	;@05B94
	mov	cx, ax	;@05B95
	mov	dx, bx	;@05B97
@@9:	mov	bx, word ptr [bp+APL_PARAS]	;@05B99
	mov	ax, word ptr [bp+APL_PARAS+2]	;@05B9C
	mov	sp, bp	;@05B9F
	pop	bp	;@05BA1
	ret	;@05BA2
	push	dx	;@05BA3
	mov	dx, offset MSG_FREE_BYTES	;@05BA4
	call	PRINT_DOLLAR	;@05BA7
	pop	dx	;@05BAA
	int	3	;@05BAB
	ret	;@05BAC

MGR_WINDOW	equ	-4	; the memory window's base on entry (dword), put back
; CLEAR_LINEAR: CX bytes at the linear address AX:BX cleared through the memory window, whose base
; is put back. (It was named MAP_GDT_REGION.)
CLEAR_LINEAR:	push	ax	;@05BAD
	push	bx	;@05BAE
	push	es	;@05BAF
	push	ds	;@05BB0
	push	di	;@05BB1
	push	cx	;@05BB2
	push	bp	;@05BB3
	mov	bp, sp	;@05BB4
	sub	sp, 4	;@05BB6
	push	ax	;@05BB9
	push	bx	;@05BBA
	mov	ds, word ptr cs:SEL_GDT_ALIAS	;@05BBB
	mov	bx, word ptr ds:[GDT_WINDOW_BASE_LO]	;@05BC0
	mov	al, byte ptr ds:[GDT_WINDOW_BASE_MID]	;@05BC4
	mov	ah, byte ptr ds:[GDT_WINDOW_BASE_HI]	;@05BC7
	mov	word ptr [bp+MGR_WINDOW], bx	;@05BCB
	mov	word ptr [bp+MGR_WINDOW+2], ax	;@05BCE
	pop	bx	;@05BD1
	pop	ax	;@05BD2
	mov	word ptr ds:[GDT_WINDOW_BASE_LO], bx	;@05BD3
	mov	byte ptr ds:[GDT_WINDOW_BASE_MID], al	;@05BD7
	mov	byte ptr ds:[GDT_WINDOW_BASE_HI], ah	;@05BDA
	mov	es, word ptr cs:SEL_WINDOW	;@05BDE
	xor	di, di	;@05BE3
	xor	ax, ax	;@05BE5
	call	FILL_BYTES	;@05BE7
	mov	bx, word ptr [bp+MGR_WINDOW]	;@05BEA
	mov	ax, word ptr [bp+MGR_WINDOW+2]	;@05BED
	mov	word ptr ds:[GDT_WINDOW_BASE_LO], bx	;@05BF0
	mov	byte ptr ds:[GDT_WINDOW_BASE_MID], al	;@05BF4
	mov	byte ptr ds:[GDT_WINDOW_BASE_HI], ah	;@05BF7
	mov	sp, bp	;@05BFB
	pop	bp	;@05BFD
	pop	cx	;@05BFE
	pop	di	;@05BFF
	pop	ds	;@05C00
	pop	es	;@05C01
	pop	bx	;@05C02
	pop	ax	;@05C03
	ret	;@05C04

; ALLOC_MAPPED: AX:BX bytes allocated (ALLOC_LINEAR_ROUNDED) and the BX bytes asked for cleared
; (CLEAR_LINEAR): AX 0 and the linear address in CX:DX, or the allocation's error in AX. 64K or
; more (AX nonzero) prints MSG_ZERO_64K and aborts (trace 53h, ABORT_TO_KERNEL), or with tracing
; on breaks (int 3) and goes on. ALLOC_TSS, ALLOC_TASK_LDT, INT21_E8 and INT21_4B_RUN_CHILD
; allocate with it.
ALLOC_MAPPED:	cmp	ax, 0	;@05C05
	je	@@2	;@05C08
	push	cx	;@05C0A
	push	dx	;@05C0B
	mov	dx, offset MSG_ZERO_64K	;@05C0C
	call	PRINT_DOLLAR	;@05C0F
	pop	dx	;@05C12
	push	dx	;@05C13
	mov	dx, offset MSG_CRLF_2	;@05C14
	call	PRINT_DOLLAR	;@05C17
	pop	dx	;@05C1A
	pop	cx	;@05C1B
	call	TRACE_ENABLED	;@05C1C
	jb	@@1	;@05C1F
	push	0	;@05C21
	push	53h	;@05C23
	call	SEND_TRACE	;@05C25
	add	sp, 4	;@05C28
	jmp	ABORT_TO_KERNEL	;@05C2B
@@1:	int	3	;@05C2E
@@2:	push	bx	;@05C2F
	call	ALLOC_LINEAR_ROUNDED	;@05C30
	pop	bx	;@05C33
	cmp	ax, 0	;@05C34
	jne	@@3	;@05C37
	mov	ax, cx	;@05C39
	mov	cx, bx	;@05C3B
	mov	bx, dx	;@05C3D
	call	CLEAR_LINEAR	;@05C3F
	mov	cx, ax	;@05C42
	mov	dx, bx	;@05C44
	xor	ax, ax	;@05C46
@@3:	ret	;@05C48

; GET_DOS_BLOCK, SET_DOS_BLOCK: the communication area's DOS block pointer (+15Fh) read, or set.
GET_DOS_BLOCK:	push	es	;@05C49
	mov	es, word ptr cs:SEL_COMM_AREA	;@05C4A
	mov	bx, word ptr es:[COMM_DOS_BLOCK]	;@05C4F
	mov	ax, word ptr es:[COMM_DOS_BLOCK+2]	;@05C54
	pop	es	;@05C58
	ret	;@05C59
; SET_DOS_BLOCK: the setting half of the pair: COMM_DOS_BLOCK = AX:BX.
SET_DOS_BLOCK:	push	es	;@05C5A
	mov	es, word ptr cs:SEL_COMM_AREA	;@05C5B
	mov	word ptr es:[COMM_DOS_BLOCK], bx	;@05C60
	mov	word ptr es:[COMM_DOS_BLOCK+2], ax	;@05C65
	pop	es	;@05C69
	ret	;@05C6A

; FREE_IF_ANY: FREE_LINEAR of the block at AX:BX when its size, CX:DX, is not zero.
FREE_IF_ANY:	cmp	cx, 0	;@05C6B
	jne	@@1	;@05C6E
	cmp	dx, 0	;@05C70
	jne	@@1	;@05C73
	ret	;@05C75
@@1:	call	FREE_LINEAR	;@05C76
	ret	;@05C79
	db	6 dup (0)	;@05C7A

; REFLECT_IRQ: the interrupt whose vector is at BX (the interrupt number times 4) reflected to
; real mode: request 0Bh, whose driver handler (REQUEST_0B) calls the vector the driver saved
; before hooking it (SAVED_VECTORS+BX), or the one at 0:BX; unlike REFLECT_INTERRUPT (request
; 0Dh) no registers go or come back. (It was named NOTIFY_SELECTOR.)
REFLECT_IRQ:	push	ax	;@05C80
	push	es	;@05C81
	push	di	;@05C82
	mov	es, word ptr cs:SEL_COMM_AREA	;@05C83
	mov	al, 1	;@05C88
	call	GET_PACKET	;@05C8A
	mov	word ptr es:[di+PK_REQUEST], 0Bh	;@05C8D
	mov	word ptr es:[di+PK_FUNCTION], bx	;@05C93
	call	SEND_AND_WAIT	;@05C97
	pop	di	;@05C9A
	pop	es	;@05C9B
	pop	ax	;@05C9C
	ret	;@05C9D

; SWITCH_TO_DRIVER: no interrupt: control handed to the driver (real mode) until it switches back:
; the registers and the kernel's stack saved, an iret frame to DRIVER_SWITCH_RETURN pushed, the far
; jump DRIVER_SWITCH_JUMP taken (at start-up, by QUEUE_FOR_BASE, and from STOP_PROGRAM). (It was
; named CALL_REAL_INTERRUPT.)
SWITCH_TO_DRIVER:	cli	;@05C9E
	pushf	;@05C9F
	push	ds	;@05CA0
	push	ax	;@05CA1
	push	bx	;@05CA2
	push	cx	;@05CA3
	push	dx	;@05CA4
	push	si	;@05CA5
	push	di	;@05CA6
	push	bp	;@05CA7
	push	word ptr es:[COMM_KERNEL_SS]	;@05CA8
	push	word ptr es:[COMM_KERNEL_SP]	;@05CAD
	push	es	;@05CB2
	pushf	;@05CB3
	push	cs	;@05CB4
	push	offset DRIVER_SWITCH_RETURN	;@05CB5
	mov	word ptr es:[COMM_KERNEL_SS], ss	;@05CB8
	mov	word ptr es:[COMM_KERNEL_SP], sp	;@05CBD
; DRIVER_SWITCH_JUMP: the far jump to the driver's protected-mode return path (its offset patched
; from COMM_DRIVER_PM_ENTRY).
DRIVER_SWITCH_JUMP	equ	$
	jmp	far ptr DRIVER_PM_ENTRY	;@05CC2
; DRIVER_SWITCH_RETURN: where the driver's iret comes back after the real-mode call: the kernel's
; stack restored.
DRIVER_SWITCH_RETURN	equ	$
	pop	es	;@05CC7
	pop	word ptr es:[COMM_KERNEL_SP]	;@05CC8
	pop	word ptr es:[COMM_KERNEL_SS]	;@05CCD
	cmp	byte ptr es:[COMM_PROTECTED_READY], 0	;@05CD2
	je	@@1	;@05CD8
	mov	bx, word ptr es:[COMM_SAVED_TR]	;@05CDA
	push	cx	;@05CDF
	mov	cx, bx	;@05CE0
	call	DESCRIPTOR_ADDRESS	;@05CE2
	pop	cx	;@05CE5
	mov	al, byte ptr [si+D_ACCESS]	;@05CE6
	and	al, 0FDh	;@05CE9
	mov	byte ptr [si+D_ACCESS], al	;@05CEB
	ltr	bx	;@05CEE
	lldt	word ptr es:[COMM_SAVED_LDTR]	;@05CF1
@@1:	pop	bp	;@05CF7
	pop	di	;@05CF8
	pop	si	;@05CF9
	pop	dx	;@05CFA
	pop	cx	;@05CFB
	pop	bx	;@05CFC
	pop	ax	;@05CFD
	pop	ds	;@05CFE
	pop	ax	;@05CFF
	and	ax, 0FDFFh	;@05D00
	push	ax	;@05D03
	popf	;@05D04
	ret	;@05D05
; KERNEL_REENTRY: where the driver comes back into the kernel (KERNEL_SELECTORS+14, the driver's
; COMM_KERNEL_ENTRY): its stack restored and an iret.
KERNEL_REENTRY	equ	$	; (an equate: a label would end the routine's @@ scope)
	db	90h	;@05D06
	mov	ax, 10h	;@05D07
	mov	ds, ax	;@05D0A
	mov	es, ax	;@05D0C
	mov	ax, word ptr es:[COMM_PM_MSW]	;@05D0E
	smsw	bx	;@05D12
	and	ax, 6	;@05D15
	and	bx, -7	;@05D18
	or	bx, ax	;@05D1B
	lmsw	bx	;@05D1D
	mov	ss, word ptr es:[COMM_KERNEL_SS]	;@05D20
	mov	sp, word ptr es:[COMM_KERNEL_SP]	;@05D25
	pushf	;@05D2A
	pop	ax	;@05D2B
	and	ax, 0BFFFh	;@05D2C
	push	ax	;@05D2F
	popf	;@05D30
	iret	;@05D31

; SET_DRIVER_JUMP: COMM_DRIVER_PM_ENTRY patched into DRIVER_SWITCH_JUMP's offset. (It was named
; SET_REAL_VECTOR.)
SET_DRIVER_JUMP:	push	ds	;@05D32
	push	ax	;@05D33
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@05D34
	mov	ax, word ptr es:[COMM_DRIVER_PM_ENTRY]	;@05D39
	mov	word ptr ds:[DRIVER_SWITCH_JUMP+1], ax	;@05D3D
	pop	ax	;@05D40
	pop	ds	;@05D41
	ret	;@05D42
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@05D43
VIDEO_INT_NUMBER	db	0	; the video interrupt being served (10h or 42h)
; VIDEO_FUNCTION_TABLE: INT 10h's handler for each function (AH) below 1Bh, called from
; INT10_VIDEO_HANDLER; the byte before it is VIDEO_INT_NUMBER.
VIDEO_FUNCTION_TABLE	dw	offset VIDEO_INT_NO_RESULT	;@05D51
	dw	offset VIDEO_INT_NO_RESULT	;@05D53
	dw	offset VIDEO_INT_NO_RESULT	;@05D55
	dw	offset REFLECT_VIDEO_INT	;@05D57
	dw	offset REFLECT_VIDEO_INT	;@05D59
	dw	offset VIDEO_INT_NO_RESULT	;@05D5B
	dw	offset VIDEO_INT_NO_RESULT	;@05D5D
	dw	offset VIDEO_INT_NO_RESULT	;@05D5F
	dw	offset REFLECT_VIDEO_INT	;@05D61
	dw	offset VIDEO_INT_NO_RESULT	;@05D63
	dw	offset VIDEO_INT_NO_RESULT	;@05D65
	dw	offset VIDEO_INT_NO_RESULT	;@05D67
	dw	offset VIDEO_INT_NO_RESULT	;@05D69
	dw	offset REFLECT_VIDEO_INT	;@05D6B
	dw	offset VIDEO_INT_NO_RESULT	;@05D6D
	dw	offset REFLECT_VIDEO_INT	;@05D6F
	dw	offset VIDEO_FN10_PALETTE	;@05D71
	dw	offset INT10_FONT_FUNCTIONS	;@05D73
	dw	offset VIDEO_FUNC_12_HANDLER	;@05D75
	dw	offset INT10_WRITE_STRING	;@05D77
	dw	offset INT10_BAD_FUNCTION	;@05D79
	dw	offset INT10_BAD_FUNCTION	;@05D7B
	dw	offset INT10_BAD_FUNCTION	;@05D7D
	dw	offset INT10_BAD_FUNCTION	;@05D7F
	dw	offset INT10_BAD_FUNCTION	;@05D81
	dw	offset INT10_BAD_FUNCTION	;@05D83
	dw	offset REFLECT_VIDEO_INT	;@05D85
; INT42_VIDEO_HANDLER: Protected mode handler for INT 42h, the relocated video BIOS. It saves
; registers, records 42h as the interrupt number at [3510h], and joins the INT 10h dispatcher at
; VIDEO_DISPATCH_COMMON.
INT42_VIDEO_HANDLER:	push	dx	;@05D87
	push	cx	;@05D88
	push	bx	;@05D89
	push	ax	;@05D8A
	push	es	;@05D8B
	push	bp	;@05D8C
	mov	bp, sp	;@05D8D
	mov	es, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@05D8F
	mov	byte ptr es:[VIDEO_INT_NUMBER], 42h	;@05D94
	jmp	VIDEO_DISPATCH_COMMON	;@05D9A
; INT10_VIDEO_HANDLER: Protected mode INT 10h handler. Records 10h as the current interrupt
; (VIDEO_INT_NUMBER) and dispatches on AH through VIDEO_FUNCTION_TABLE, ignoring AH 30h, 70h, F0h
; and FEh and up and failing AH 1Bh and up (VIDEO_CALL_UNSUPPORTED). On return (VIDEO_INT_EXIT),
; when the caller's IOPL is not 3 and its CS is not ring 0, it traces S and O and breaks to the
; debugger.
INT10_VIDEO_HANDLER:	push	dx	;@05D9D
	push	cx	;@05D9E
	push	bx	;@05D9F
	push	ax	;@05DA0
	push	es	;@05DA1
	push	bp	;@05DA2
	mov	bp, sp	;@05DA3
	mov	es, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@05DA5
	mov	byte ptr es:[VIDEO_INT_NUMBER], 10h	;@05DAA
; VIDEO_DISPATCH_COMMON: where INT42_VIDEO_HANDLER joins INT 10h's dispatch, with the
; interrupt number already stored at [3510h].
VIDEO_DISPATCH_COMMON:	mov	es, word ptr cs:SEL_COMM_AREA	;@05DB0
	cmp	ah, 30h	;@05DB5
	jne	@@1	;@05DB8
	jmp	VIDEO_INT_EXIT	;@05DBA
@@1:	cmp	ah, -2	;@05DBD
	jb	@@2	;@05DC0
	jmp	VIDEO_INT_EXIT	;@05DC2
@@2:	cmp	ah, 70h	;@05DC5
	jne	@@3	;@05DC8
	jmp	VIDEO_INT_EXIT	;@05DCA
@@3:	cmp	ah, -10h	;@05DCD
	jne	@@4	;@05DD0
	jmp	VIDEO_INT_EXIT	;@05DD2
@@4:	mov	bl, ah	;@05DD5
	xor	bh, bh	;@05DD7
	shl	bx, 1	;@05DD9
	cmp	bx, 36h	;@05DDB
	jl	@@5	;@05DDE
	call	VIDEO_CALL_UNSUPPORTED	;@05DE0
@@5:	call	word ptr cs:[bx+VIDEO_FUNCTION_TABLE]	;@05DE3
; VIDEO_INT_EXIT: the common exit of the video handlers (INT 10h, 42h and VIDEO_CALL_UNSUPPORTED):
; the registers popped; when the caller's IOPL is not 3 and its CS is not ring 0, trace S (CS) and
; O (IP) and int 3; then iret.
VIDEO_INT_EXIT:	pop	bp	;@05DE8
	pop	es	;@05DE9
	pop	ax	;@05DEA
	pop	bx	;@05DEB
	pop	cx	;@05DEC
	pop	dx	;@05DED
	push	bp	;@05DEE
	mov	bp, sp	;@05DEF
	push	ax	;@05DF1
	mov	ax, word ptr [bp+IRET_FLAGS]	;@05DF2
	and	ax, 7000h	;@05DF5
	cmp	ax, 3000h	;@05DF8
	je	@@1	;@05DFB
	mov	ax, word ptr [bp+IRET_CS]	;@05DFD
	test	ax, 3	;@05E00
	je	@@1	;@05E03
	push	cx	;@05E05
	mov	cx, ax	;@05E06
	push	ax	;@05E08
	mov	al, 53h	;@05E09
	mov	ah, 1	;@05E0B
	call	TRACE_CHAR	;@05E0D
	pop	ax	;@05E10
	mov	cx, word ptr [bp+IRET_IP]	;@05E11
	push	ax	;@05E14
	mov	al, 4Fh	;@05E15
	mov	ah, 1	;@05E17
	call	TRACE_CHAR	;@05E19
	pop	ax	;@05E1C
	pop	cx	;@05E1D
	pop	ax	;@05E1E
	pop	bp	;@05E1F
	int	3	;@05E20
@@1:	pop	ax	;@05E21
	pop	bp	;@05E22
	iret	;@05E23
; INT10_BAD_FUNCTION: Jump table entry for unsupported INT 10h functions 14h to 19h. Drops the
; dispatch return address, then falls into VIDEO_CALL_UNSUPPORTED, which drops a return address
; of its own: a bug, as it then pops the frame's BP and VIDEO_INT_EXIT pops every register one
; place off (ES gets the caller's AX).
INT10_BAD_FUNCTION:	pop	ax	;@05E24
; VIDEO_CALL_UNSUPPORTED: Fails a video interrupt call that the kernel cannot pass on. With
; KD_DOS_ERROR_RETURN clear it sends trace 29h (10h, AX and the caller's CS:IP) and sets the trap
; flag in the caller's flags, so the single step trap stops the program after the iret. It always
; sets carry in the caller's flags, drops one return address (the dispatcher's, or its caller's
; when jumped to) and leaves through VIDEO_INT_EXIT. DS is left as SEL_KERNEL_DATA (a bug: the
; frame has no DS to give back).
VIDEO_CALL_UNSUPPORTED:	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@05E25
	cmp	byte ptr ds:[KD_DOS_ERROR_RETURN], 0	;@05E2A
	jne	@@1	;@05E2F
	push	10h	;@05E31
	push	word ptr [bp+VF_AX]	;@05E33
	push	word ptr [bp+VF_CS]	;@05E36
	push	word ptr [bp+VF_IP]	;@05E39
	push	8	;@05E3C
	push	29h	;@05E3E
	call	SEND_TRACE	;@05E40
	add	sp, 0Ch	;@05E43
	or	word ptr [bp+VF_FLAGS], 100h	;@05E46
@@1:	or	word ptr [bp+VF_FLAGS], 1	;@05E4B
	pop	ax	;@05E4F
	jmp	short VIDEO_INT_EXIT	;@05E50
; REFLECT_VIDEO_INT: Passes a video BIOS call (INT 10h or 42h, number in [3510h]) to the base as
; request 0Dh with the caller's AX, BX, CX, DX and flags, then copies the returned registers and
; flags back into the frame.
REFLECT_VIDEO_INT:	push	di	;@05E52
	mov	al, 5	;@05E53
	call	GET_PACKET	;@05E55
	mov	word ptr es:[di+PK_REQUEST], 0Dh	;@05E58
	mov	al, byte ptr cs:[VIDEO_INT_NUMBER]	;@05E5E
	mov	word ptr es:[di+PK_FUNCTION], ax	;@05E62
	mov	ax, word ptr [bp+VF_AX]	;@05E66
	mov	word ptr es:[di+PK_AX], ax	;@05E69
	mov	ax, word ptr [bp+VF_BX]	;@05E6D
	mov	word ptr es:[di+PK_BX], ax	;@05E70
	mov	ax, word ptr [bp+VF_CX]	;@05E74
	mov	word ptr es:[di+PK_CX], ax	;@05E77
	mov	ax, word ptr [bp+VF_DX]	;@05E7B
	mov	word ptr es:[di+PK_DX], ax	;@05E7E
	mov	ax, word ptr [bp+VF_FLAGS]	;@05E82
	mov	word ptr es:[di+PK_REG_FLAGS], ax	;@05E85
	call	SEND_AND_WAIT	;@05E89
	mov	ax, word ptr es:[di+PK_AX]	;@05E8C
	mov	word ptr [bp+VF_AX], ax	;@05E90
	mov	ax, word ptr es:[di+PK_BX]	;@05E93
	mov	word ptr [bp+VF_BX], ax	;@05E97
	mov	ax, word ptr es:[di+PK_CX]	;@05E9A
	mov	word ptr [bp+VF_CX], ax	;@05E9E
	mov	ax, word ptr es:[di+PK_DX]	;@05EA1
	mov	word ptr [bp+VF_DX], ax	;@05EA5
	mov	al, byte ptr es:[di+PK_REG_FLAGS]	;@05EA8
	mov	byte ptr [bp+VF_FLAGS], al	;@05EAC
	call	RELEASE_PACKET	;@05EAF
	pop	di	;@05EB2
	ret	;@05EB3
; VIDEO_FONT_INFO_UNSUPPORTED: INT 10h function 11h subfunction 30h (get font information) is
; not supported. Sends trace 58h, drops its return address and fails the call through the bad
; function path VIDEO_CALL_UNSUPPORTED, which sets carry in the frame.
VIDEO_FONT_INFO_UNSUPPORTED:	push	0	;@05EB4
	push	58h	;@05EB6
	call	SEND_TRACE	;@05EB8
	add	sp, 4	;@05EBB
	pop	ax	;@05EBE
	jmp	near ptr VIDEO_CALL_UNSUPPORTED	;@05EBF
; VIDEO_INT_NO_RESULT: Video BIOS function handler for calls that return nothing. Sends a kind 1
; request 0Eh carrying the interrupt number and the caller's AX, BX, CX, DX and flags to the
; base and waits for it (SEND_AND_WAIT), but copies no registers back.
VIDEO_INT_NO_RESULT:	push	di	;@05EC2
	mov	al, 1	;@05EC3
	call	GET_PACKET	;@05EC5
	mov	word ptr es:[di+PK_REQUEST], 0Eh	;@05EC8
	mov	al, byte ptr cs:[VIDEO_INT_NUMBER]	;@05ECE
	mov	word ptr es:[di+PK_FUNCTION], ax	;@05ED2
	mov	ax, word ptr [bp+VF_AX]	;@05ED6
	mov	word ptr es:[di+PK_AX], ax	;@05ED9
	mov	ax, word ptr [bp+VF_BX]	;@05EDD
	mov	word ptr es:[di+PK_BX], ax	;@05EE0
	mov	ax, word ptr [bp+VF_CX]	;@05EE4
	mov	word ptr es:[di+PK_CX], ax	;@05EE7
	mov	ax, word ptr [bp+VF_DX]	;@05EEB
	mov	word ptr es:[di+PK_DX], ax	;@05EEE
	mov	ax, word ptr [bp+VF_FLAGS]	;@05EF2
	mov	word ptr es:[di+PK_REG_FLAGS], ax	;@05EF5
	call	SEND_AND_WAIT	;@05EF9
	pop	di	;@05EFC
	ret	;@05EFD
; INT10_WRITE_STRING: Video BIOS function 13h (write string) for INT 10h and INT 42h. Builds a
; 1Eh packet with the caller's registers, copies the string from the caller's ES:BP into the
; packet buffer (doubled length when AL bit 1 asks for attribute pairs) and sends it to the
; base.
INT10_WRITE_STRING:	push	ds	;@05EFE
	push	si	;@05EFF
	push	di	;@05F00
	mov	al, 1	;@05F01
	call	GET_PACKET	;@05F03
	mov	word ptr es:[di+PK_REQUEST], 1Eh	;@05F06
	mov	al, byte ptr cs:[VIDEO_INT_NUMBER]	;@05F0C
	mov	word ptr es:[di+PK_FUNCTION], ax	;@05F10
	mov	ax, word ptr [bp+VF_FLAGS]	;@05F14
	mov	word ptr es:[di+PK_REG_FLAGS], ax	;@05F17
	mov	ax, word ptr [bp+VF_AX]	;@05F1B
	mov	word ptr es:[di+PK_AX], ax	;@05F1E
	mov	bx, word ptr [bp+VF_BX]	;@05F22
	mov	word ptr es:[di+PK_BX], bx	;@05F25
	mov	cx, word ptr [bp+VF_CX]	;@05F29
	mov	word ptr es:[di+PK_CX], cx	;@05F2C
	mov	dx, word ptr [bp+VF_DX]	;@05F30
	mov	word ptr es:[di+PK_DX], dx	;@05F33
	test	ax, 2	;@05F37
	je	@@1	;@05F3A
	shl	cx, 1	;@05F3C
@@1:	push	di	;@05F3E
	call	ATTACH_BUFFER	;@05F3F
	mov	di, si	;@05F42
	mov	si, word ptr [bp+VF_BP]	;@05F44
	mov	ds, word ptr [bp+VF_ES]	;@05F47
	mov	si, word ptr [bp+VF_BP]	;@05F4A
	call	COPY_BYTES	;@05F4D
	pop	di	;@05F50
	call	SEND_AND_WAIT	;@05F51
	pop	di	;@05F54
	pop	si	;@05F55
	pop	ds	;@05F56
	ret	;@05F57
; VIDEO_FN10_PALETTE: Handles video function AH=10h, selected by the subfunction in the caller's
; AL. 00h, 01h, 03h, 10h, 13h and 1Bh go to the base with no result (VIDEO_INT_NO_RESULT); 07h,
; 08h, 15h and 1Ah are reflected with their results (REFLECT_VIDEO_INT); 02h and 12h (set all 17
; palette registers, set a block of CX times 3 DAC bytes) copy the table from ES:DX through a
; buffer (INT10_PASS_BUFFER); the reads 09h and 17h end the program (INT10_READ_PALETTE_ABORT).
; Other subfunctions go to VIDEO_CALL_UNSUPPORTED.
VIDEO_FN10_PALETTE:	mov	al, byte ptr [bp+VF_AX]	;@05F58
	cmp	al, 0	;@05F5B
	jb	@@1	;@05F5D
	cmp	al, 1	;@05F5F
	ja	@@1	;@05F61
	call	VIDEO_INT_NO_RESULT	;@05F63
	jmp	near ptr @@13	;@05F66
@@1:	cmp	al, 2	;@05F69
	jne	@@2	;@05F6B
	xor	cx, cx	;@05F6D
	mov	cx, 11h	;@05F6F
	call	INT10_PASS_BUFFER	;@05F72
	jmp	near ptr @@13	;@05F75
@@2:	cmp	al, 3	;@05F78
	jne	@@3	;@05F7A
	call	VIDEO_INT_NO_RESULT	;@05F7C
	jmp	@@13	;@05F7F
@@3:	cmp	al, 7	;@05F82
	jb	@@4	;@05F84
	cmp	al, 8	;@05F86
	ja	@@4	;@05F88
	call	REFLECT_VIDEO_INT	;@05F8A
	jmp	@@13	;@05F8D
@@4:	cmp	al, 9	;@05F90
	jne	@@5	;@05F92
	xor	cx, cx	;@05F94
	mov	cx, 11h	;@05F96
	call	INT10_READ_PALETTE_ABORT	;@05F99
	jmp	@@13	;@05F9C
@@5:	cmp	al, 10h	;@05F9F
	jne	@@6	;@05FA1
	call	VIDEO_INT_NO_RESULT	;@05FA3
	jmp	@@13	;@05FA6
@@6:	cmp	al, 12h	;@05FA9
	jne	@@7	;@05FAB
	xor	cx, cx	;@05FAD
	mov	cx, word ptr [bp+VF_CX]	;@05FAF
	mov	ax, cx	;@05FB2
	shl	cx, 1	;@05FB4
	add	cx, ax	;@05FB6
	call	INT10_PASS_BUFFER	;@05FB8
	jmp	@@13	;@05FBB
@@7:	cmp	al, 13h	;@05FBE
	jne	@@8	;@05FC0
	call	VIDEO_INT_NO_RESULT	;@05FC2
	jmp	@@13	;@05FC5
@@8:	cmp	al, 15h	;@05FC8
	jne	@@9	;@05FCA
	call	REFLECT_VIDEO_INT	;@05FCC
	jmp	@@13	;@05FCF
@@9:	cmp	al, 17h	;@05FD2
	jne	@@10	;@05FD4
	xor	cx, cx	;@05FD6
	mov	cx, word ptr [bp+VF_CX]	;@05FD8
	mov	ax, cx	;@05FDB
	shl	cx, 1	;@05FDD
	add	cx, ax	;@05FDF
	call	INT10_READ_PALETTE_ABORT	;@05FE1
	jmp	@@13	;@05FE4
@@10:	cmp	al, 1Ah	;@05FE7
	jne	@@11	;@05FE9
	call	REFLECT_VIDEO_INT	;@05FEB
	jmp	@@13	;@05FEE
@@11:	cmp	al, 1Bh	;@05FF1
	jne	@@12	;@05FF3
	call	VIDEO_INT_NO_RESULT	;@05FF5
	jmp	@@13	;@05FF8
@@12:	jmp	near ptr VIDEO_CALL_UNSUPPORTED	;@05FFB
@@13:	ret	;@05FFE
; INT10_PASS_BUFFER: Passes a video BIOS call that takes a table to the base: copies CX bytes
; from the caller's ES:DX into a packet buffer and sends request 23h with the interrupt number
; and the caller's AX, BX and CX. Used for INT 10h AX 1002h and 1012h (palette and DAC loads).
INT10_PASS_BUFFER:	push	ds	;@05FFF
	push	es	;@06000
	push	si	;@06001
	push	di	;@06002
	mov	ds, word ptr [bp+VF_ES]	;@06003
	mov	si, word ptr [bp+VF_DX]	;@06006
	mov	es, word ptr cs:SEL_COMM_AREA	;@06009
	mov	al, 1	;@0600E
	call	GET_PACKET	;@06010
	push	di	;@06013
	push	si	;@06014
	call	ATTACH_BUFFER	;@06015
	mov	di, si	;@06018
	pop	si	;@0601A
	call	COPY_BYTES	;@0601B
	pop	di	;@0601E
	mov	word ptr es:[di+PK_REQUEST], 23h	;@0601F
	mov	al, byte ptr cs:[VIDEO_INT_NUMBER]	;@06025
	mov	word ptr es:[di+PK_FUNCTION], ax	;@06029
	mov	ax, word ptr [bp+VF_AX]	;@0602D
	mov	word ptr es:[di+PK_AX], ax	;@06030
	mov	bx, word ptr [bp+VF_BX]	;@06034
	mov	word ptr es:[di+PK_BX], bx	;@06037
	mov	cx, word ptr [bp+VF_CX]	;@0603B
	mov	word ptr es:[di+PK_CX], cx	;@0603E
	call	SEND_AND_WAIT	;@06042
	pop	di	;@06045
	pop	si	;@06046
	pop	es	;@06047
	pop	ds	;@06048
	ret	;@06049
; INT10_READ_PALETTE_ABORT: INT 10h AH=10h read palette subfunctions 09h and 17h, CX bytes long.
; Prints two messages and exits to DOS with code 1; the code after the exit, which would send
; request 23h and copy the answer to ES:DX, is never reached.
INT10_READ_PALETTE_ABORT:	call	RETURN_EMPTY_2	;@0604A
	push	cx	;@0604D
	push	dx	;@0604E
	mov	dx, offset MSG_HVID386	;@0604F
	call	PRINT_DOLLAR	;@06052
	pop	dx	;@06055
	push	dx	;@06056
	mov	dx, offset MSG_CRLF_3	;@06057
	call	PRINT_DOLLAR	;@0605A
	pop	dx	;@0605D
	pop	cx	;@0605E
	mov	al, 1	;@0605F
	mov	ah, 4Ch	;@06061
	call	DOS_INT21	;@06063
	push	ds	;@06066
	push	es	;@06067
	push	si	;@06068
	push	di	;@06069
	mov	es, word ptr cs:SEL_COMM_AREA	;@0606A
	mov	al, 5	;@0606F
	call	GET_PACKET	;@06071
	call	ATTACH_BUFFER	;@06074
	mov	word ptr es:[di+PK_REQUEST], 23h	;@06077
	mov	al, byte ptr cs:[VIDEO_INT_NUMBER]	;@0607D
	mov	word ptr es:[di+PK_FUNCTION], ax	;@06081
	mov	ax, word ptr [bp+VF_AX]	;@06085
	mov	word ptr es:[di+PK_AX], ax	;@06088
	mov	bx, word ptr [bp+VF_BX]	;@0608C
	mov	word ptr es:[di+PK_BX], bx	;@0608F
	mov	cx, word ptr [bp+VF_CX]	;@06093
	mov	word ptr es:[di+PK_CX], cx	;@06096
	call	SEND_AND_WAIT	;@0609A
	push	di	;@0609D
	mov	es, word ptr [bp+VF_ES]	;@0609E
	mov	di, word ptr [bp+VF_DX]	;@060A1
	mov	ds, word ptr cs:SEL_COMM_AREA	;@060A4
	call	COPY_BYTES	;@060A9
	mov	es, word ptr cs:SEL_COMM_AREA	;@060AC
	pop	di	;@060B1
	call	RELEASE_PACKET	;@060B2
	pop	di	;@060B5
	pop	si	;@060B6
	pop	es	;@060B7
	pop	ds	;@060B8
	ret	;@060B9
; INT10_FONT_FUNCTIONS: Handles INT 10h AH=11h, the character generator calls. It passes
; subfunctions 1 to 4, 11h to 12h, 14h and 22h to 24h to the base. Subfunction 30h and anything
; else is refused as unsupported.
INT10_FONT_FUNCTIONS:	mov	al, byte ptr [bp+VF_AX]	;@060BA
	cmp	al, 1	;@060BD
	jb	@@1	;@060BF
	cmp	al, 4	;@060C1
	ja	@@1	;@060C3
	call	VIDEO_INT_NO_RESULT	;@060C5
	jmp	@@7	;@060C8
@@1:	cmp	al, 11h	;@060CB
	jb	@@2	;@060CD
	cmp	al, 12h	;@060CF
	ja	@@2	;@060D1
	call	VIDEO_INT_NO_RESULT	;@060D3
	jmp	@@7	;@060D6
@@2:	cmp	al, 14h	;@060D9
	jne	@@3	;@060DB
	call	VIDEO_INT_NO_RESULT	;@060DD
	jmp	@@7	;@060E0
@@3:	cmp	al, 22h	;@060E3
	jb	@@4	;@060E5
	cmp	al, 24h	;@060E7
	ja	@@4	;@060E9
	call	VIDEO_INT_NO_RESULT	;@060EB
	jmp	@@7	;@060EE
@@4:	cmp	al, 30h	;@060F1
	jne	@@6	;@060F3
	call	VIDEO_FONT_INFO_UNSUPPORTED	;@060F5
	jb	@@5	;@060F8
	mov	dx, word ptr [bp+VF_DX]	;@060FA
	cmp	dl, 0	;@060FD
	je	@@5	;@06100
	push	0	;@06102
	push	58h	;@06104
	call	SEND_TRACE	;@06106
	add	sp, 4	;@06109
	jmp	near ptr VIDEO_CALL_UNSUPPORTED	;@0610C
@@5:	jmp	@@7	;@0610F
@@6:	jmp	near ptr VIDEO_CALL_UNSUPPORTED	;@06112
@@7:	ret	;@06115
; VIDEO_FUNC_12_HANDLER: INT 10h AH=12h (alternate select). Subfunction BL=35h (display switch,
; which needs a real mode buffer) is refused as unsupported; every other subfunction is
; reflected to real mode.
VIDEO_FUNC_12_HANDLER:	mov	bx, word ptr [bp+VF_BX]	;@06116
	cmp	bl, 35h	;@06119
	jne	@@1	;@0611C
	jmp	near ptr VIDEO_CALL_UNSUPPORTED	;@0611E
	db	0EBh, 4, 90h	; (not reached: a jump to the ret at 6127h)	;@06121
@@1:	call	REFLECT_VIDEO_INT	;@06124
	ret	;@06127
	db	0, 0, 0, 0, 0, 0, 0, 0	;@06128
; INT07_FPU_SWITCH_HANDLER: Interrupt 07h (coprocessor not available) handler, after CLTS. With
; the EM bit set it reflects to the task's own INT 7 handler (TASK_INT7_SEL:OFF, its emulator).
; Otherwise, when there is a coprocessor (COMM_FPU_SWITCHING) and another task owns it, it saves
; the owner's state with FNSAVE (which also reinitializes it), restores the current task's state
; with FRSTOR if it has one (TASK_FLAGS bit 0) or else just sets that bit, and records the
; current task as owner (COMM_FPU_OWNER).
INT07_FPU_SWITCH_HANDLER:	push	bp	;@06130
	mov	bp, sp	;@06131
	push	ax	;@06133
	push	bx	;@06134
	push	cx	;@06135
	push	dx	;@06136
	push	ds	;@06137
	push	es	;@06138
	add	bp, 2	;@06139
	clts	;@0613C
	smsw	ax	;@0613E
	test	ax, 4	;@06141
	je	@@1	;@06144
	call	TASK_DATA	;@06146
	mov	cx, word ptr ds:[TASK_INT7_SEL]	;@06149
	mov	dx, word ptr ds:[TASK_INT7_OFF]	;@0614D
	call	REFLECT_TO_TASK_HANDLER	;@06151
	jmp	@@7	;@06154
@@1:	mov	es, word ptr cs:SEL_COMM_AREA	;@06157
	cmp	word ptr es:[COMM_FPU_SWITCHING], 0	;@0615C
	jne	@@2	;@06162
	jmp	@@7	;@06164
@@2:	str	bx	;@06167
	mov	ax, word ptr es:[COMM_FPU_OWNER]	;@0616A
	cmp	ax, bx	;@0616E
	jne	@@3	;@06170
	jmp	@@7	;@06172
@@3:	cmp	ax, 0	;@06175
	je	@@4	;@06178
	call	TASK_DATA_OF	;@0617A
	mov	word ptr es:[COMM_FPU_OWNER], 0	;@0617D
	fnsave	ds:[TASK_FPU_STATE]	;@06184
@@4:	push	ds	;@06188
	call	TASK_DATA	;@06189
	mov	ax, word ptr ds:[TASK_FLAGS]	;@0618C
	test	ax, 1	;@0618F
	je	@@5	;@06192
	wait	;@06194
	frstor	ds:[TASK_FPU_STATE]	;@06195
	jmp	@@6	;@06199
@@5:	or	ax, 1	;@0619C
	mov	word ptr ds:[TASK_FLAGS], ax	;@0619F
@@6:	pop	ds	;@061A2
	mov	word ptr es:[COMM_FPU_OWNER], bx	;@061A3
@@7:	pop	es	;@061A8
	pop	ds	;@061A9
	pop	dx	;@061AA
	pop	cx	;@061AB
	pop	bx	;@061AC
	pop	ax	;@061AD
	pop	bp	;@061AE
	iret	;@061AF

; DETECT_FPU: the coprocessor detected at start: the MSW's EM bit cleared, FNINIT, and FNSTSW and
; FNSTCW checked; COMM_FPU_SWITCHING (189h) = 0 for none, 11Fh (287) when +infinity and
; -infinity compare equal (an 8087 or 80287), 183h (387) when they do not.
DETECT_FPU:	push	es	;@061B0
	push	ds	;@061B1
	mov	es, word ptr cs:SEL_COMM_AREA	;@061B2
	push	es	;@061B7
	pop	ds	;@061B8
	smsw	ax	;@061B9
	and	ax, 0FFFBh	;@061BC
	lmsw	ax	;@061BF
	fninit	;@061C2
	mov	si, 189h	;@061C4
	mov	word ptr [si], 5A5Ah	;@061C7
	fnstsw	word ptr [si]	;@061CB
	cmp	byte ptr [si], 0	;@061CD
	jne	@@1	;@061D0
	fnstcw	word ptr [si]	;@061D2
	mov	ax, word ptr [si]	;@061D4
	and	ax, 103Fh	;@061D6
	cmp	ax, 3Fh	;@061D9
	je	@@2	;@061DC
@@1:	mov	word ptr [si], 0	;@061DE
	jmp	@@4	;@061E2
@@2:	fld1	;@061E5
	fldz	;@061E7
	fdivp	st(1)	;@061E9
	fld	st(0)	;@061EB
	fchs	;@061ED
	fcompp	;@061EF
	wait	;@061F1
	fnstsw	word ptr [si]	;@061F2
	mov	ax, word ptr [si]	;@061F4
	sahf	;@061F6
	jne	@@3	;@061F7
	mov	word ptr [si], 11Fh	;@061F9
	jmp	@@4	;@061FD
@@3:	mov	word ptr [si], 183h	;@06200
@@4:	pop	ds	;@06204
	pop	es	;@06205
	ret	;@06206
	db	9 dup (0)	;@06207
; EXCEPTION_02_HANDLER: IDT handler for interrupt 02h. At the task's base stack it reflects
; interrupt 02h (NMI) to real mode (REFLECT_IRQ_IRET, BX 8). Otherwise it saves the task state,
; stores exit reason 102h and ends the program.
EXCEPTION_02_HANDLER	equ	$	; (an equate: a label would end the routine's @@ scope)
	cld	;@06210
	push	ds	;@06211
	call	TASK_DATA	;@06212
	cmp	sp, word ptr ds:[TASK_BASE_SP]	;@06215
	pop	ds	;@06219
	jne	@@5	;@0621A
	push	bx	;@0621C
	mov	bx, 8	;@0621D
	jmp	REFLECT_IRQ_IRET	;@06220
@@5:	call	SAVE_TASK_STATE	;@06223
	mov	word ptr es:[COMM_EXIT_REASON], 102h	;@06226
	jmp	STOP_PROGRAM	;@0622D
TIMER_TICK_FLAG	db	0	; cleared by INT1C_TIMER_TICK	;@06230

STS_ERROR_CODE	equ	2	; SAVE_TASK_STATE (BP = SP, its return address at 0): the error code, or the AX a handler pushed in its place
STS_IP	equ	4	; the interrupted IP
STS_CS	equ	6	; the interrupted CS
STS_FLAGS	equ	8	; the interrupted flags
STS_SP	equ	0Ah	; the interrupted SP (only when the CS was not ring 0)
STS_SS	equ	0Ch	; the interrupted SS (likewise)
; SAVE_TASK_STATE: the current task's registers saved in its data segment (T_AX to T_SS, from the
; interrupt frame after the one word its caller pushed: STS_*); its TSS put in COMM_CLIENT_TSS, its
; coprocessor state saved (and COMM_FPU_OWNER cleared) if it owns the coprocessor, and the pushed
; word put in COMM_TRAP_CODE. It returns with ES the communication area and DS the task's data.
SAVE_TASK_STATE:	push	ds	;@06231
	push	es	;@06232
	push	bx	;@06233
	mov	es, word ptr cs:SEL_COMM_AREA	;@06234
	call	NOP_ROUTINE	;@06239
	str	word ptr es:[COMM_CLIENT_TSS]	;@0623C
	pop	bx	;@06242
	call	TASK_DATA	;@06243
	mov	word ptr ds:[T_AX], ax	;@06246
	mov	word ptr ds:[T_BX], bx	;@06249
	mov	word ptr ds:[T_CX], cx	;@0624D
	mov	word ptr ds:[T_DX], dx	;@06251
	mov	word ptr ds:[T_DI], di	;@06255
	mov	word ptr ds:[T_SI], si	;@06259
	mov	word ptr ds:[T_BP], bp	;@0625D
	pop	ax	;@06261
	mov	word ptr ds:[T_ES], ax	;@06262
	pop	ax	;@06265
	mov	word ptr ds:[T_DS], ax	;@06266
	mov	bp, sp	;@06269
	mov	ax, word ptr [bp+STS_IP]	;@0626B
	mov	word ptr ds:[T_IP], ax	;@0626E
	mov	ax, word ptr [bp+STS_FLAGS]	;@06271
	mov	word ptr ds:[T_FLAGS], ax	;@06274
	mov	ax, word ptr [bp+STS_CS]	;@06277
	mov	word ptr ds:[T_CS], ax	;@0627A
	and	ax, 3	;@0627D
	jne	@@1	;@06280
	mov	ax, bp	;@06282
	add	ax, STS_SP	;@06284
	mov	word ptr ds:[T_SP], ax	;@06287
	mov	ax, ss	;@0628A
	mov	word ptr ds:[T_SS], ax	;@0628C
	jmp	@@2	;@0628F
@@1:	mov	ax, word ptr [bp+STS_SP]	;@06292
	mov	word ptr ds:[T_SP], ax	;@06295
	mov	ax, word ptr [bp+STS_SS]	;@06298
	mov	word ptr ds:[T_SS], ax	;@0629B
@@2:	str	ax	;@0629E
	cmp	ax, word ptr es:[COMM_FPU_OWNER]	;@062A1
	jne	@@3	;@062A6
	fnsave	dword ptr ds:[TASK_FPU_STATE]	;@062A8
	mov	word ptr es:[COMM_FPU_OWNER], 0	;@062AC
@@3:	mov	ax, word ptr [bp+STS_ERROR_CODE]	;@062B3
	mov	word ptr es:[COMM_TRAP_CODE], ax	;@062B6
	call	@@4	;@062BA
	call	@@5	;@062BD
	ret	;@062C0
@@4:	ret	;@062C1
@@5:	ret	;@062C2
@@6:	ret	; (a third, not reached)	;@062C3
; INT00_DIVIDE_ERROR: IDT handler for interrupt 00h, the divide error. Saves the task state,
; records exit reason 100h and ends the program (STOP_PROGRAM).
INT00_DIVIDE_ERROR:	push	ax	;@062C4
	call	SAVE_TASK_STATE	;@062C5
	mov	word ptr es:[COMM_EXIT_REASON], 100h	;@062C8
	jmp	near ptr STOP_PROGRAM	;@062CF
; EXCEPTION_01_HANDLER: IDT handler for interrupt 01h, the debug or single step trap. It saves
; the task state, stores fault code 101h at [7Dh] in the comm area, and joins the common fault
; path STOP_PROGRAM.
EXCEPTION_01_HANDLER:	push	ax	;@062D2
	call	SAVE_TASK_STATE	;@062D3
	mov	word ptr es:[COMM_EXIT_REASON], 101h	;@062D6
	jmp	near ptr STOP_PROGRAM	;@062DD
; INT1B_BREAK_HANDLER: Handler for interrupt 1Bh (Ctrl-Break). Saves the task's state, records
; exception code 11Bh at [7Dh] of the communication area and goes to the common exception exit.
INT1B_BREAK_HANDLER:	push	ax	;@062E0
	call	SAVE_TASK_STATE	;@062E1
	mov	word ptr es:[COMM_EXIT_REASON], 11Bh	;@062E4
	jmp	near ptr STOP_PROGRAM	;@062EB
; INT03_BREAKPOINT_HANDLER: IDT handler for interrupt 3. Saves the task state, records exception
; code 103h and leaves through the exception exit.
INT03_BREAKPOINT_HANDLER:	push	ax	;@062EE
	call	SAVE_TASK_STATE	;@062EF
	mov	word ptr es:[COMM_EXIT_REASON], 103h	;@062F2
	jmp	near ptr STOP_PROGRAM	;@062F9
; INT04_OVERFLOW_FAULT: Handles exception 4, the overflow trap. Saves the task state, records
; fault code 104h and ends the task.
INT04_OVERFLOW_FAULT:	push	ax	;@062FC
	call	SAVE_TASK_STATE	;@062FD
	mov	word ptr es:[COMM_EXIT_REASON], 104h	;@06300
	jmp	near ptr STOP_PROGRAM	;@06307
B5_IP	equ	0Ch	; INT05_BOUND_OR_PRTSC, BP after its six pushes: the interrupted IP
B5_CS	equ	0Eh	; the interrupted CS
; INT05_BOUND_OR_PRTSC: INT 05h handler. Skips prefix bytes at the return address; if the
; instruction is BOUND (62h) it is treated as the bound range fault (code 105h), otherwise INT
; 05h (print screen) is reflected to real mode through request 0Dh. A bug on the BOUND path: AX is
; pushed twice (0634E) before SAVE_TASK_STATE, which takes one word, so the saved IP, CS and flags
; are each one word off.
INT05_BOUND_OR_PRTSC:	push	ax	;@0630A
	push	bx	;@0630B
	push	si	;@0630C
	push	es	;@0630D
	push	ds	;@0630E
	push	bp	;@0630F
	mov	bp, sp	;@06310
	mov	ax, word ptr [bp+B5_CS]	;@06312
	mov	ds, ax	;@06315
	mov	si, word ptr [bp+B5_IP]	;@06317
	cld	;@0631A
@@1:	lodsb	;@0631B
	nop	;@0631C
	call	IS_INSTRUCTION_PREFIX	;@0631D
	je	@@1	;@06320
	cmp	al, 62h	;@06322
	je	@@2	;@06324
	mov	es, word ptr cs:SEL_COMM_AREA	;@06326
	push	di	;@0632B
	mov	al, 1	;@0632C
	call	GET_PACKET	;@0632E
	mov	word ptr es:[di+PK_REQUEST], 0Dh	;@06331
	mov	word ptr es:[di+PK_FUNCTION], 5	;@06337
	call	SEND_AND_WAIT	;@0633D
	pop	di	;@06340
	pop	bp	;@06341
	pop	ds	;@06342
	pop	es	;@06343
	pop	si	;@06344
	pop	bx	;@06345
	pop	ax	;@06346
	iret	;@06347
@@2:	pop	bp	;@06348
	pop	ds	;@06349
	pop	es	;@0634A
	pop	si	;@0634B
	pop	bx	;@0634C
	pop	ax	;@0634D
	push	ax	;@0634E
	push	ax	;@0634F
	call	SAVE_TASK_STATE	;@06350
	mov	word ptr es:[COMM_EXIT_REASON], 105h	;@06353
	jmp	near ptr STOP_PROGRAM	;@0635A
; INT06_INVALID_OPCODE_TRAP: Interrupt 06h (invalid opcode) handler. Saves the task state,
; records exception code 106h and goes to the common exception path.
INT06_INVALID_OPCODE_TRAP:	push	ax	;@0635D
	call	SAVE_TASK_STATE	;@0635E
	mov	word ptr es:[COMM_EXIT_REASON], 106h	;@06361
	jmp	near ptr STOP_PROGRAM	;@06368
; EXCEPTION_07_EXIT: the fault path for interrupt 07h (code 107h), like its neighbours; not
; reached, as the IDT sends interrupt 07h to INT07_FPU_SWITCH_HANDLER.
EXCEPTION_07_EXIT:	push	ax	;@0636B
	call	SAVE_TASK_STATE	;@0636C
	mov	word ptr es:[COMM_EXIT_REASON], 107h	;@0636F
	jmp	near ptr STOP_PROGRAM	;@06376
; EXCEPTION_08_HANDLER: IDT handler for interrupt 08h. At the task's base stack (no error code:
; IRQ 0, the timer) it reflects interrupt 08h to real mode (REFLECT_IRQ_IRET, BX 20h). Otherwise
; it is the double fault: it saves the task state, stores fault code 108h and ends the task.
EXCEPTION_08_HANDLER:	push	ds	;@06379
	call	TASK_DATA	;@0637A
	cmp	sp, word ptr ds:[TASK_BASE_SP]	;@0637D
	pop	ds	;@06381
	jne	@@1	;@06382
	push	bx	;@06384
	mov	bx, 20h	;@06385
	jmp	near ptr REFLECT_IRQ_IRET	;@06388
@@1:	call	SAVE_TASK_STATE	;@0638B
	mov	word ptr es:[COMM_EXIT_REASON], 108h	;@0638E
	jmp	near ptr STOP_PROGRAM	;@06395
; INT09_KEYBOARD_HANDLER: IDT handler for interrupt 09h, the keyboard. On the task's own stack
; (no error code: IRQ 1) it reflects interrupt 09h to real mode (REFLECT_IRQ, BX 24h) and peeks
; at the last key in the BIOS keyboard buffer (the code that would take it out is not reached)
; before returning. Otherwise it saves the task state, records fault code 109h and ends the task.
INT09_KEYBOARD_HANDLER:	push	ds	;@06398
	call	TASK_DATA	;@06399
	cmp	sp, word ptr ds:[TASK_BASE_SP]	;@0639C
	pop	ds	;@063A0
	jne	@@4	;@063A1
	push	bx	;@063A3
	mov	bx, 24h	;@063A4
	call	REFLECT_IRQ	;@063A7
	push	ds	;@063AA
	mov	bx, 40h	;@063AB
	mov	ds, bx	;@063AE
	push	ax	;@063B0
	mov	ax, word ptr ds:[BIOS_KBD_HEAD]	;@063B1
	mov	bx, word ptr ds:[BIOS_KBD_TAIL]	;@063B4
	cmp	bx, ax	;@063B8
	je	@@3	;@063BA
	cmp	bx, word ptr ds:[BIOS_KBD_START]	;@063BC
	jne	@@1	;@063C0
	mov	bx, word ptr ds:[BIOS_KBD_END]	;@063C2
@@1:	sub	bx, 2	;@063C6
	mov	ax, word ptr [bx]	;@063C9
	cmp	al, 60h	;@063CB
	jmp	short @@3	;@063CD
@@2:	mov	word ptr ds:[BIOS_KBD_TAIL], bx	; not reached: the BIOS keyboard tail set back (a key taken out), then the exit below	;@063CF
	pop	ax	;@063D3
	pop	ds	;@063D4
	pop	bx	;@063D5
	jmp	short @@4	;@063D6
@@3:	pop	ax	;@063D8
	pop	ds	;@063D9
	pop	bx	;@063DA
	iret	;@063DB
@@4:	push	ax	; the fault path for interrupt 09h (code 109h), from 063A1 when SP is not the task's base	;@063DC
	call	SAVE_TASK_STATE	;@063DD
	mov	word ptr es:[COMM_EXIT_REASON], 109h	;@063E0
	jmp	near ptr STOP_PROGRAM	;@063E7
; INT0A_HANDLER: IDT handler for interrupt 0Ah. If SP equals the task's saved stack top, no
; error code was pushed, so it is treated as hardware IRQ 2 and reflected with BX=28h. Otherwise
; it is an invalid TSS fault: the task state is saved and fault code 10Ah is raised.
INT0A_HANDLER:	push	ds	;@063EA
	call	TASK_DATA	;@063EB
	cmp	sp, word ptr ds:[TASK_BASE_SP]	;@063EE
	pop	ds	;@063F2
	jne	@@1	;@063F3
	push	bx	;@063F5
	mov	bx, 28h	;@063F6
	jmp	near ptr REFLECT_IRQ_IRET	;@063F9
@@1:	call	SAVE_TASK_STATE	;@063FC
	mov	word ptr es:[COMM_EXIT_REASON], 10Ah	;@063FF
	jmp	near ptr STOP_PROGRAM	;@06406
; EXCEPTION_0B_HANDLER: Handler for interrupt 0Bh. If the stack is at the task's base (no error
; code, so hardware IRQ 3) it reflects the interrupt through REFLECT_IRQ_IRET with vector offset
; 2Ch. Otherwise it is a segment not present fault: saves the task's state, records code 10Bh
; and goes to the common exception exit.
EXCEPTION_0B_HANDLER:	push	ds	;@06409
	call	TASK_DATA	;@0640A
	cmp	sp, word ptr ds:[TASK_BASE_SP]	;@0640D
	pop	ds	;@06411
	jne	@@1	;@06412
	push	bx	;@06414
	mov	bx, 2Ch	;@06415
	jmp	near ptr REFLECT_IRQ_IRET	;@06418
@@1:	call	SAVE_TASK_STATE	;@0641B
	mov	word ptr es:[COMM_EXIT_REASON], 10Bh	;@0641E
	jmp	near ptr STOP_PROGRAM	;@06425
; INT0C_IRQ4_OR_FAULT: IDT handler for interrupt 0Ch. If SP shows no error code was pushed it is
; hardware IRQ 4 and is reflected with BX 30h; otherwise it is a stack fault, saved as exception
; code 10Ch. (It was named INT0C_STACK_FAULT_HANDLER.)
INT0C_IRQ4_OR_FAULT:	push	ds	;@06428
	call	TASK_DATA	;@06429
	cmp	sp, word ptr ds:[TASK_BASE_SP]	;@0642C
	pop	ds	;@06430
	jne	@@1	;@06431
	push	bx	;@06433
	mov	bx, 30h	;@06434
	jmp	near ptr REFLECT_IRQ_IRET	;@06437
@@1:	call	SAVE_TASK_STATE	;@0643A
	mov	word ptr es:[COMM_EXIT_REASON], 10Ch	;@0643D
	jmp	near ptr STOP_PROGRAM	;@06444
; INT0E_IRQ6_OR_FAULT: Handles vector 0Eh. If the stack shows a hardware interrupt it reflects
; IRQ 6 to real mode through vector slot 38h. Otherwise it saves the task state, records fault
; code 10Eh and ends the task.
INT0E_IRQ6_OR_FAULT:	push	ds	;@06447
	call	TASK_DATA	;@06448
	cmp	sp, word ptr ds:[TASK_BASE_SP]	;@0644B
	pop	ds	;@0644F
	jne	@@1	;@06450
	push	bx	;@06452
	mov	bx, 38h	;@06453
	jmp	near ptr REFLECT_IRQ_IRET	;@06456
@@1:	call	SAVE_TASK_STATE	;@06459
	mov	word ptr es:[COMM_EXIT_REASON], 10Eh	;@0645C
	jmp	near ptr STOP_PROGRAM	;@06463
; EXCEPTION_0F_EXIT: the fault path for interrupt 0Fh (code 10Fh); not reached (the IDT sends
; interrupt 0Fh to INT_STUBS).
EXCEPTION_0F_EXIT:	push	ax	;@06466
	call	SAVE_TASK_STATE	;@06467
	mov	word ptr es:[COMM_EXIT_REASON], 10Fh	;@0646A
	jmp	near ptr STOP_PROGRAM	;@06471
; INT40_FAULT_HANDLER: INT 40h handler: saves the task state and ends the task with fault code
; 140h.
INT40_FAULT_HANDLER:	push	0	;@06474
	call	SAVE_TASK_STATE	;@06476
	mov	word ptr es:[COMM_EXIT_REASON], 140h	;@06479
	jmp	near ptr STOP_PROGRAM	;@06480
; INT41_EXCEPTION_TRAP: Interrupt 41h handler. Pushes a zero error code, saves the task state,
; records exception code 141h and goes to the common exception path.
INT41_EXCEPTION_TRAP:	push	0	;@06483
	call	SAVE_TASK_STATE	;@06485
	mov	word ptr es:[COMM_EXIT_REASON], 141h	;@06488
	jmp	near ptr STOP_PROGRAM	;@0648F
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@06492
; INT23_CTRL_BREAK_EXIT: IDT handler for interrupt 23h, Ctrl Break. Ends the program through DOS
; function 4Ch with return code 0.
INT23_CTRL_BREAK_EXIT:	mov	ax, 4C00h	;@064A0
	int	21h	;@064A3
; INT21_DISPATCH: Dispatches a protected mode INT 21h call by AH (COMM_CURRENT_INT 21h,
; CRITICAL_ERROR_FLAG cleared). Functions 00h to 94h go through INT21_TABLE (14E1h), E0h to F6h
; through INT21_EXT_TABLE (1609h); anything else is unsupported (INT21_UNSUPPORTED: carry, or a trace
; and the program stopped).
INT21_DISPATCH:	mov	es, word ptr cs:SEL_COMM_AREA	;@064A5
	mov	ax, word ptr [bp+FR_AX]	;@064AA
	mov	byte ptr es:[COMM_CURRENT_INT], 21h	;@064AD
	mov	bl, ah	;@064B3
	xor	bh, bh	;@064B5
	shl	bx, 1	;@064B7
	push	ds	;@064B9
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@064BA
	mov	byte ptr ds:[CRITICAL_ERROR_FLAG], 0	;@064BF
	cmp	bx, 0	;@064C4
	jb	@@1	;@064C7
	cmp	bx, 128h	;@064C9
	ja	@@1	;@064CD
	mov	ax, word ptr ds:[bx+INT21_TABLE]	;@064CF
	pop	ds	;@064D3
	call	ax	;@064D4
	jmp	@@3	;@064D6
@@1:	cmp	bx, 1C0h	;@064D9
	jb	@@2	;@064DD
	cmp	bx, 1ECh	;@064DF
	ja	@@2	;@064E3
	sub	bx, 1C0h	;@064E5
	mov	bx, word ptr ds:[bx+INT21_EXT_TABLE]	;@064E9
	pop	ds	;@064ED
	call	bx	;@064EE
	jmp	@@3	;@064F0
@@2:	pop	ds	;@064F3
	call	INT21_UNSUPPORTED	;@064F4
; INT21_EF: INT 21h function EFh (from INT21_EXT_TABLE): does nothing (the dispatcher's ret);
; UNUSED_GET_LOAD_ERROR after it may be what it once did (inferred).
INT21_EF	equ	$
@@3:	ret	;@064F7
; UNUSED_GET_LOAD_ERROR: AX = COMM_LOAD_ERROR, with carry when it is not zero, for a REG_FRAME
; caller; not reached (no table points here: INT21_EF is the ret before it).
UNUSED_GET_LOAD_ERROR:	mov	al, byte ptr es:[COMM_LOAD_ERROR]	;@064F8
	xor	ah, ah	;@064FC
	mov	word ptr [bp+FR_AX], ax	;@064FE
	cmp	al, 0	;@06501
	jne	@@5	;@06503
	and	word ptr [bp+FR_FLAGS], -2	;@06505
	jmp	@@6	;@06509
@@5:	or	word ptr [bp+FR_FLAGS], 1	;@0650C
@@6:	ret	;@06510
; INT21_PM_HANDLER: Protected mode INT 21h entry. If Ctrl-C was pressed during a driver DOS call
; (COMM_DOS_CALL_PENDING, taken and cleared) it first ends the program (AX 4C00h, a far jump into
; the driver) when INT 23h is still the kernel's own, or else calls the task's INT 23h handler
; (CALL_TASK_HANDLER) and goes on. It builds the register frame, prints the call (AX, CS:IP, BX to
; DX, DS, ES) when KD_OPTION_FLAGS bit 0 is set and the caller is not ring 0, dispatches through
; INT21_DISPATCH, and gives the flags back, or, when CRITICAL_ERROR_FLAG is set, moves IP back 2
; so the INT 21h is run again. The exit traces S and O and breaks like VIDEO_INT_EXIT.
INT21_PM_HANDLER:	push	ax	;@06511
	push	es	;@06512
	xor	ax, ax	;@06513
	mov	es, word ptr cs:SEL_COMM_AREA	;@06515
	xchg	byte ptr es:[COMM_DOS_CALL_PENDING], al	;@0651A
	pop	es	;@0651F
	cmp	ax, 0	;@06520
	pop	ax	;@06523
	jne	@@1	;@06524
	jmp	@@3	;@06526
@@1:	push	ds	;@06529
	push	ax	;@0652A
	mov	ax, 60h	;@0652B
	mov	ds, ax	;@0652E
	pop	ax	;@06530
	test	byte ptr ds:[IDT_INT23_SELECTOR], 3	;@06531
	jne	@@2	;@06536
	pop	ds	;@06538
	mov	ax, 4C00h	;@06539
	db	0EAh	; jmp far 88h:INT21_PM_HANDLER (88h: a code selector the driver bases on KCODE)	;@0653C
	dw	offset INT21_PM_HANDLER, 88h
@@2:	pop	ds	;@06541
	pushf	;@06542
	push	es	;@06543
	push	0	;@06544
	push	ax	;@06546
	push	0	;@06547
	push	bx	;@06549
	push	0	;@0654A
	push	cx	;@0654C
	push	0	;@0654D
	push	dx	;@0654F
	push	0	;@06550
	push	bp	;@06552
	push	0	;@06553
	push	si	;@06555
	push	0	;@06556
	push	di	;@06558
	push	0	;@06559
	push	1	;@0655B
	mov	bp, sp	;@0655D
	push	ds	;@0655F
	call	TASK_DATA	;@06560
	push	word ptr ds:[TASK_CALL_FRAME]	;@06563
	mov	word ptr ds:[TASK_CALL_FRAME], bp	;@06567
	call	TASK_ENTRY_SAVE	;@0656B
	mov	ax, 60h	;@0656E
	mov	ds, ax	;@06571
	mov	bx, word ptr ds:[IDT_INT23_SELECTOR]	;@06573
	mov	dx, word ptr ds:[IDT_INT23_OFFSET]	;@06577
	mov	cx, 23h	;@0657B
	str	ax	;@0657E
	call	CALL_TASK_HANDLER	;@06581
	call	TASK_ENTRY_RETURN	;@06584
	call	TASK_DATA	;@06587
	pop	word ptr ds:[TASK_CALL_FRAME]	;@0658A
	pop	ds	;@0658E
	pop	ax	;@0658F
	pop	ax	;@06590
	pop	di	;@06591
	pop	ax	;@06592
	pop	si	;@06593
	pop	ax	;@06594
	pop	bp	;@06595
	pop	ax	;@06596
	pop	dx	;@06597
	pop	ax	;@06598
	pop	cx	;@06599
	pop	ax	;@0659A
	pop	bx	;@0659B
	pop	ax	;@0659C
	pop	ax	;@0659D
	add	sp, 2	;@0659E
	pop	es	;@065A1
	add	sp, 2	;@065A2
@@3:	pushf	;@065A5
	push	es	;@065A6
	push	0	;@065A7
	push	ax	;@065A9
	push	0	;@065AA
	push	bx	;@065AC
	push	0	;@065AD
	push	cx	;@065AF
	push	0	;@065B0
	push	dx	;@065B2
	push	0	;@065B3
	push	bp	;@065B5
	push	0	;@065B6
	push	si	;@065B8
	push	0	;@065B9
	push	di	;@065BB
	push	0	;@065BC
	push	1	;@065BE
	mov	bp, sp	;@065C0
	push	ds	;@065C2
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@065C3
	test	word ptr ds:[KD_OPTION_FLAGS], 1	;@065C8
	jne	@@4	;@065CE
	pop	ds	;@065D0
	jmp	@@6	;@065D1
@@4:	pop	ds	;@065D4
	test	word ptr [bp+FR_CS], 3	;@065D5
	jne	@@5	;@065DA
	jmp	@@6	;@065DC
@@5:	mov	ax, word ptr [bp+FR_AX]	;@065DF
	mov	bx, word ptr [bp+FR_IP]	;@065E2
	mov	cx, word ptr [bp+FR_CS]	;@065E5
	push	cx	;@065E8
	push	dx	;@065E9
	mov	dx, offset MSG_INT21_AX	;@065EA
	call	PRINT_DOLLAR	;@065ED
	pop	dx	;@065F0
	mov	cx, ax	;@065F1
	call	PRINT_HEX	;@065F3
	push	dx	;@065F6
	mov	dx, offset MSG_AT	;@065F7
	call	PRINT_DOLLAR	;@065FA
	pop	dx	;@065FD
	pop	cx	;@065FE
	push	cx	;@065FF
	call	PRINT_HEX	;@06600
	mov	cx, bx	;@06603
	call	PRINT_HEX	;@06605
	pop	cx	;@06608
	mov	ax, word ptr [bp+FR_BX]	;@06609
	mov	bx, word ptr [bp+FR_CX]	;@0660C
	mov	cx, word ptr [bp+FR_DX]	;@0660F
	mov	dx, word ptr [bp+FR_ES]	;@06612
	push	cx	;@06615
	push	dx	;@06616
	mov	dx, offset MSG_BX_DX	;@06617
	call	PRINT_DOLLAR	;@0661A
	pop	dx	;@0661D
	mov	cx, ax	;@0661E
	call	PRINT_HEX	;@06620
	mov	cx, bx	;@06623
	call	PRINT_HEX	;@06625
	pop	cx	;@06628
	push	cx	;@06629
	call	PRINT_HEX	;@0662A
	push	dx	;@0662D
	mov	dx, offset MSG_DS_ES	;@0662E
	call	PRINT_DOLLAR	;@06631
	pop	dx	;@06634
	mov	cx, ds	;@06635
	call	PRINT_HEX	;@06637
	mov	cx, dx	;@0663A
	call	PRINT_HEX	;@0663C
	push	dx	;@0663F
	mov	dx, offset MSG_CRLF_4	;@06640
	call	PRINT_DOLLAR	;@06643
	pop	dx	;@06646
	pop	cx	;@06647
@@6:	mov	ax, word ptr [bp+FR_IFLAGS]	;@06648
	mov	word ptr [bp+FR_FLAGS], ax	;@0664B
	mov	ax, ds	;@0664E
	call	TASK_DATA	;@06650
	push	word ptr ds:[TASK_CALL_FRAME]	;@06653
	mov	word ptr ds:[TASK_CALL_FRAME], bp	;@06657
	mov	ds, ax	;@0665B
	mov	es, word ptr cs:SEL_COMM_AREA	;@0665D
	call	INT21_DISPATCH	;@06662
	mov	ax, ds	;@06665
	call	TASK_DATA	;@06667
	pop	word ptr ds:[TASK_CALL_FRAME]	;@0666A
	mov	ds, ax	;@0666E
	push	ds	;@06670
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@06671
	cmp	byte ptr ds:[CRITICAL_ERROR_FLAG], 0	;@06676
	jne	@@7	;@0667B
	mov	ax, word ptr [bp+FR_FLAGS]	;@0667D
	mov	word ptr [bp+FR_IFLAGS], ax	;@06680
	jmp	@@8	;@06683
@@7:	mov	ax, word ptr [bp+FR_IP]	;@06686
	sub	ax, 2	;@06689
	mov	word ptr [bp+FR_IP], ax	;@0668C
@@8:	pop	ds	;@0668F
	pop	ax	;@06690
	pop	ax	;@06691
	pop	di	;@06692
	pop	ax	;@06693
	pop	si	;@06694
	pop	ax	;@06695
	pop	bp	;@06696
	pop	ax	;@06697
	pop	dx	;@06698
	pop	ax	;@06699
	pop	cx	;@0669A
	pop	ax	;@0669B
	pop	bx	;@0669C
	pop	ax	;@0669D
	pop	ax	;@0669E
	add	sp, 2	;@0669F
	pop	es	;@066A2
	add	sp, 2	;@066A3
	push	bp	;@066A6
	mov	bp, sp	;@066A7
	push	ax	;@066A9
	mov	ax, word ptr [bp+IRET_FLAGS]	;@066AA
	and	ax, 7000h	;@066AD
	cmp	ax, 3000h	;@066B0
	je	@@9	;@066B3
	mov	ax, word ptr [bp+IRET_CS]	;@066B5
	test	ax, 3	;@066B8
	je	@@9	;@066BB
	push	cx	;@066BD
	mov	cx, ax	;@066BE
	push	ax	;@066C0
	mov	al, 53h	;@066C1
	mov	ah, 1	;@066C3
	call	TRACE_CHAR	;@066C5
	pop	ax	;@066C8
	mov	cx, word ptr [bp+IRET_IP]	;@066C9
	push	ax	;@066CC
	mov	al, 4Fh	;@066CD
	mov	ah, 1	;@066CF
	call	TRACE_CHAR	;@066D1
	pop	ax	;@066D4
	pop	cx	;@066D5
	pop	ax	;@066D6
	pop	bp	;@066D7
	int	3	;@066D8
@@9:	pop	ax	;@066D9
	pop	bp	;@066DA
	iret	;@066DB

; DOS_INT21: INT 21h with interrupts off; then the protected-mode INT 21h handlers.
DOS_INT21:	cli	;@066DC
	int	21h	;@066DD
	ret	;@066DF
; INT21_26_CREATE_PSP: INT 21h function 26h (from INT21_TABLE). A bug: for FR_KIND other than 3
; (always, since every frame builder pushes 1) it jumps to INT21_UNSUPPORTED with DS, ES and BX
; still pushed, so when that returns (carry mode) its ret goes through the pushed BX.
INT21_26_CREATE_PSP	equ	$
	push	ds	;@066E0
	push	es	;@066E1
	push	bx	;@066E2
	cmp	word ptr [bp+FR_KIND], 3	;@066E3
	je	@@1	;@066E7
	jmp	INT21_UNSUPPORTED	;@066E9
@@1:	call	TASK_PSP	;@066EC
	mov	ds, ax	;@066EF
	mov	ax, word ptr [bp+FR_DX]	;@066F1
	call	ALLOC_TASK_SELECTOR	;@066F4
	mov	es, cx	;@066F7
	xor	si, si	;@066F9
	xor	di, di	;@066FB
	xor	cx, cx	;@066FD
	mov	cx, 100h	;@066FF
	call	COPY_BYTES	;@06702
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@06705
	and	word ptr [bp+FR_FLAGS], -2	;@0670A
	pop	bx	;@0670E
	pop	es	;@0670F
	pop	ds	;@06710
	ret	;@06711
; INT21_50_SET_PSP: INT 21h function 50h (from INT21_TABLE). The same bug as INT21_26_CREATE_PSP:
; DS is still pushed when it jumps to INT21_UNSUPPORTED.
INT21_50_SET_PSP	equ	$
	push	ds	;@06712
	cmp	word ptr [bp+FR_KIND], 3	;@06713
	je	@@2	;@06717
	jmp	INT21_UNSUPPORTED	;@06719
@@2:	mov	bx, word ptr [bp+FR_BX]	;@0671C
	call	@@3	;@0671F
	and	word ptr [bp+FR_FLAGS], -2	;@06722
	pop	ds	;@06726
	ret	;@06727
@@3:	ret	;@06728
; INT21_51_62_GET_PSP: INT 21h functions 51h, 62h (from INT21_TABLE).
INT21_51_62_GET_PSP	equ	$
	call	TASK_PSP	;@06729
	cmp	word ptr [bp+FR_KIND], 3	;@0672C
	jne	@@4	;@06730
	mov	cx, ax	;@06732
	call	SELECTOR_SEGMENT	;@06734
@@4:	mov	word ptr [bp+FR_BX], ax	;@06737
	mov	word ptr [bp+FR_BX+2], 0	;@0673A
	and	word ptr [bp+FR_FLAGS], -2	;@0673F
	ret	;@06743
; INT21_1A_SET_DTA: INT 21h function 1Ah (from INT21_TABLE).
INT21_1A_SET_DTA	equ	$
	mov	si, word ptr [bp+FR_DX]	;@06744
	call	SET_TASK_DTA	;@06747
	ret	;@0674A
; INT21_2F_GET_DTA: INT 21h function 2Fh (from INT21_TABLE).
INT21_2F_GET_DTA	equ	$
	push	ds	;@0674B
	call	TASK_DTA	;@0674C
	mov	ax, ds	;@0674F
	pop	ds	;@06751
	cmp	word ptr [bp+FR_KIND], 3	;@06752
	jne	@@5	;@06756
	mov	cx, ax	;@06758
	call	SELECTOR_SEGMENT	;@0675A
	mov	word ptr [bp+FR_IFLAGS+16], ax	;@0675D
	jmp	@@6	;@06760
@@5:	mov	word ptr [bp+FR_ES], ax	;@06763
@@6:	mov	word ptr [bp+FR_BX], si	;@06766
	ret	;@06769
; INT21_30_GET_VERSION: INT 21h function 30h (from INT21_TABLE).
INT21_30_GET_VERSION	equ	$
	call	PASS_TO_DOS	;@0676A
	cmp	word ptr [bp+FR_KIND], 0	;@0676D
	jne	@@8	;@06771
	push	ds	;@06773
	mov	cx, word ptr [bp+FR_CS]	;@06774
	push	cx	;@06777
	mov	cx, cx	;@06778
	call	DESCRIPTOR_ADDRESS	;@0677A
	pop	cx	;@0677D
	mov	al, byte ptr [si+D_LIMIT_HI]	;@0677E
	shr	al, 6	;@06781
	and	al, 1	;@06784
	cmp	al, 0	;@06786
	je	@@7	;@06788
	mov	bx, 4149h	;@0678A
	mov	word ptr [bp+FR_BX+2], bx	;@0678D
@@7:	pop	ds	;@06790
@@8:	ret	;@06791
; INT21_3D_OPEN: INT 21h function 3Dh (from INT21_TABLE).
INT21_3D_OPEN:	jmp	near ptr INT21_PATH_CALL	;@06792
	db	45h, 4Dh, 4Dh, 58h, 58h, 58h, 58h, 30h	;@06795
; INT21_58_63_IGNORE: INT 21h functions 58h and 63h (from INT21_TABLE): not passed to DOS; they
; return at once with carry clear and the caller's registers unchanged. (It was named
; INT21_58_63_PASS_AX.)
INT21_58_63_IGNORE:	and	word ptr [bp+FR_FLAGS], -2	;@0679D
	ret	;@067A1
; INT21_UNSUPPORTED: an INT 21h function the kernel does not support (41 INT21_TABLE and
; INT21_EXT_TABLE entries, INT21_DISPATCH for numbers outside both tables, INT21_E8 function 4,
; INT21_26_CREATE_PSP and INT21_50_SET_PSP). With KD_DOS_ERROR_RETURN set (the default) it fails
; with carry. Otherwise it traces 28h with the function number, and then either stops the program
; (trace 53h, ABORT_TO_KERNEL) or, when tracing is on, takes a breakpoint and fails with carry. (It
; was named DOS_INT21_1.)
INT21_UNSUPPORTED:	push	ds	;@067A2
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@067A3
	cmp	byte ptr ds:[KD_DOS_ERROR_RETURN], 0	;@067A8
	jne	@@2	;@067AD
	call	RETURN_EMPTY_2	;@067AF
	mov	bx, word ptr [bp+FR_AX]	;@067B2
	mov	bl, bh	;@067B5
	xor	bh, bh	;@067B7
	push	bx	;@067B9
	push	2	;@067BA
	push	28h	;@067BC
	call	SEND_TRACE	;@067BE
	add	sp, 6	;@067C1
	call	TRACE_ENABLED	;@067C4
	jb	@@1	;@067C7
	push	0	;@067C9
	push	53h	;@067CB
	call	SEND_TRACE	;@067CD
	add	sp, 4	;@067D0
	jmp	ABORT_TO_KERNEL	;@067D3
@@1:	int	3	;@067D6
@@2:	or	word ptr [bp+FR_FLAGS], 1	;@067D7
	pop	ds	;@067DB
	ret	;@067DC
; INT21_48_ALLOC_MEMORY: INT 21h function 48h (from INT21_TABLE).
INT21_48_ALLOC_MEMORY	equ	$
	mov	bx, word ptr [bp+FR_BX]	;@067DD
	cmp	bx, -1	;@067E0
	je	@@4	;@067E3
	mov	al, 4	;@067E5
	call	SHL_32	;@067E7
	call	ALLOC_LINEAR_SEGMENT	;@067EA
	cmp	ax, 0	;@067ED
	jne	@@3	;@067F0
	mov	ax, bx	;@067F2
	xor	cx, cx	;@067F4
	jmp	@@7	;@067F6
@@3:	jmp	@@5	;@067F9
@@4:	mov	ax, 8	;@067FC
@@5:	push	ax	;@067FF
	call	LARGEST_FREE_LESS_8K	;@06800
	mov	ax, cx	;@06803
	mov	bx, dx	;@06805
	push	cx	;@06807
	mov	cl, 4	;@06808
	call	SHR_32_B	;@0680A
	pop	cx	;@0680D
	pop	cx	;@0680E
	jmp	@@7	;@0680F
	mov	bx, word ptr [bp+FR_BX]	;@06812
	mov	al, 4	;@06815
	call	SHL_32	;@06817
	call	ALLOC_DOS_SEGMENT	;@0681A
	cmp	ax, 0	;@0681D
	jne	@@6	;@06820
	xor	cx, cx	;@06822
	mov	ax, bx	;@06824
	jmp	@@7	;@06826
@@6:	push	ax	;@06829
	mov	ax, cx	;@0682A
	mov	bx, dx	;@0682C
	push	cx	;@0682E
	mov	cl, 4	;@0682F
	call	SHR_32_B	;@06831
	pop	cx	;@06834
	pop	cx	;@06835
@@7:	cmp	cx, 0	;@06836
	jne	@@8	;@06839
	mov	word ptr [bp+FR_AX], ax	;@0683B
	mov	word ptr [bp+FR_AX+2], 0	;@0683E
	and	word ptr [bp+FR_FLAGS], -2	;@06843
	jmp	@@9	;@06847
@@8:	mov	word ptr [bp+FR_AX], cx	;@0684A
	mov	word ptr [bp+FR_BX], bx	;@0684D
	or	word ptr [bp+FR_FLAGS], 1	;@06850
@@9:	ret	;@06854
; INT21_4A_RESIZE_MEMORY: INT 21h function 4Ah (from INT21_TABLE).
INT21_4A_RESIZE_MEMORY	equ	$
	call	RESIZE_SEGMENT_PARAS	;@06855
	mov	word ptr [bp+FR_BX], bx	;@06858
	mov	word ptr [bp+FR_AX], ax	;@0685B
	mov	word ptr [bp+FR_AX+2], 0	;@0685E
	cmp	ax, 0	;@06863
	je	@@10	;@06866
	or	word ptr [bp+FR_FLAGS], 1	;@06868
	jmp	@@11	;@0686C
@@10:	and	word ptr [bp+FR_FLAGS], -2	;@0686F
@@11:	ret	;@06873
; INT21_65_EXT_COUNTRY_INFO: INT 21h function 65h (from INT21_TABLE).
INT21_65_EXT_COUNTRY_INFO	equ	$
	push	ds	;@06874
	mov	al, 5	;@06875
	call	GET_PACKET	;@06877
	mov	word ptr es:[di+PK_REQUEST], 4	;@0687A
	mov	word ptr es:[di+PK_FUNCTION], 7	;@06880
	call	FRAME_TO_PACKET	;@06886
	mov	cx, word ptr [bp+FR_CX]	;@06889
	call	ATTACH_BUFFER	;@0688C
	push	word ptr [bp+FR_AX]	;@0688F
	call	SEND_AND_WAIT	;@06892
	call	PACKET_TO_FRAME	;@06895
	pop	ax	;@06898
	test	word ptr [bp+FR_FLAGS], 1	;@06899
	je	@@12	;@0689E
	jmp	@@18	;@068A0
@@12:	cmp	al, 1	;@068A3
	jne	@@13	;@068A5
	call	@@24	;@068A7
	jmp	@@17	;@068AA
@@13:	cmp	al, 2	;@068AD
	jne	@@14	;@068AF
	mov	cx, 82h	;@068B1
	call	@@19	;@068B4
	jmp	@@17	;@068B7
@@14:	cmp	al, 4	;@068BA
	jne	@@15	;@068BC
	mov	cx, 82h	;@068BE
	call	@@19	;@068C1
	jmp	@@17	;@068C4
@@15:	cmp	al, 6	;@068C7
	jne	@@16	;@068C9
	mov	cx, 0FAh	;@068CB
	call	@@19	;@068CE
	jmp	@@17	;@068D1
@@16:	jmp	@@18	;@068D4
@@17:	push	di	;@068D7
	push	es	;@068D8
	push	es	;@068D9
	pop	ds	;@068DA
	mov	es, word ptr [bp+FR_ES]	;@068DB
	mov	di, word ptr [bp+FR_DI]	;@068DE
	mov	cx, word ptr [bp+FR_CX]	;@068E1
	call	COPY_BYTES	;@068E4
	pop	es	;@068E7
	pop	di	;@068E8
@@18:	pop	ds	;@068E9
	call	RELEASE_PACKET	;@068EA
	ret	;@068ED
; The DOS function 65h result (ES:SI), and the country information of functions 38h and 65h:
X65_TABLE_OFF	equ	1	; subfunctions 2, 4, 6: the real mode offset of the table
X65_TABLE_SEG	equ	3	; and its segment (made a selector here, offset 0)
X65_COUNTRY_INFO	equ	7	; subfunction 1: where the country information starts
CI_CASEMAP_OFF	equ	12h	; country information: the case map routine's offset
CI_CASEMAP_SEG	equ	14h	; and its segment
@@19:	push	es	;@068EE
	push	si	;@068EF
	push	di	;@068F0
	push	cx	;@068F1
	push	cx	;@068F2
	mov	bx, word ptr es:[si+X65_TABLE_SEG]	;@068F3
	mov	al, 4	;@068F7
	call	SHL_32	;@068F9
	add	bx, word ptr es:[si+X65_TABLE_OFF]	;@068FC
	adc	ax, 0	;@06900
	mov	cx, ax	;@06903
	mov	dx, bx	;@06905
	xor	ax, ax	;@06907
	pop	bx	;@06909
	call	SELECTOR_FOR_LINEAR	;@0690A
	cmp	ax, 0	;@0690D
	jne	@@20	;@06910
	mov	word ptr es:[si+X65_TABLE_SEG], bx	;@06912
	mov	word ptr es:[si+X65_TABLE_OFF], 0	;@06916
	jmp	@@21	;@0691C
@@20:	jmp	@@22	;@0691F
	or	word ptr [bp+FR_FLAGS], 1	;@06922
	mov	word ptr [bp+FR_AX], ax	;@06926
@@21:	and	word ptr [bp+FR_FLAGS], -2	;@06929
	jmp	@@23	;@0692D
@@22:	or	word ptr [bp+FR_FLAGS], 1	;@06930
	mov	word ptr [bp+FR_AX], ax	;@06934
@@23:	pop	cx	;@06937
	pop	di	;@06938
	pop	si	;@06939
	pop	es	;@0693A
	ret	;@0693B
@@24:	call	TASK_PSP	;@0693C
	cmp	word ptr [bp+FR_KIND], 3	;@0693F
	jne	@@25	;@06943
	mov	cx, ax	;@06945
	call	SELECTOR_SEGMENT	;@06947
@@25:	mov	word ptr es:[si+X65_COUNTRY_INFO+CI_CASEMAP_SEG], ax	;@0694A
	mov	word ptr es:[si+X65_COUNTRY_INFO+CI_CASEMAP_OFF], 40h	;@0694E
	ret	;@06954

; COPY_UNTIL: bytes copied from DS:SI to ES:DI up to the byte AL (at most CX).
COPY_UNTIL:	push	si	;@06955
	push	di	;@06956
	push	ax	;@06957
	push	bx	;@06958
	mov	ah, al	;@06959
	xor	bx, bx	;@0695B
	cld	;@0695D
@@1:	cmp	bx, cx	;@0695E
	jae	@@2	;@06960
	lodsb	;@06962
	nop	;@06963
	stosb	;@06964
	nop	;@06965
	inc	bx	;@06966
	cmp	al, ah	;@06967
	jne	@@1	;@06969
@@2:	pop	bx	;@0696B
	pop	ax	;@0696C
	pop	di	;@0696D
	pop	si	;@0696E
	ret	;@0696F

; STRING_LENGTH: CX = the length of the string at ES:DI ended by the byte AL, the terminator
; included.
STRING_LENGTH:	push	ax	;@06970
	mov	cx, 0FFFFh	;@06971
	cld	;@06974
	repne scasb	;@06975
	nop	;@06977
	mov	ax, 0FFFFh	;@06978
	sub	ax, cx	;@0697B
	mov	cx, ax	;@0697D
	pop	ax	;@0697F
	ret	;@06980

; COPY_PATH_ARG: the caller's string at DS:DX (ended by the byte AL: 0 for a path, '$' for function
; 09h) copied, terminator included, into a shared buffer attached to the packet (ATTACH_BUFFER).
COPY_PATH_ARG:	push	cx	;@06981
	push	es	;@06982
	push	di	;@06983
	push	si	;@06984
	push	di	;@06985
	push	es	;@06986
	push	ds	;@06987
	pop	es	;@06988
	mov	di, word ptr [bp+FR_DX]	;@06989
	call	STRING_LENGTH	;@0698C
	pop	es	;@0698F
	pop	di	;@06990
	call	ATTACH_BUFFER	;@06991
	mov	di, si	;@06994
	mov	si, word ptr [bp+FR_DX]	;@06996
	call	COPY_BYTES	;@06999
	pop	si	;@0699C
	pop	di	;@0699D
	pop	es	;@0699E
	pop	cx	;@0699F
	ret	;@069A0
; COPY_PACKET_STRING: Copies the zero ended string in the packet's data area to the caller's
; DS:DX (frame [bp+10h]). Used to return the machine name for INT 21h AX 5E00h.
COPY_PACKET_STRING	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	cx	;@069A1
	push	ds	;@069A2
	push	es	;@069A3
	push	ax	;@069A4
	push	di	;@069A5
	push	si	;@069A6
	push	ax	;@069A7
	mov	al, byte ptr es:[di+PK_BUFFER]	;@069A8
	call	PACKET_DATA_AREA	;@069AC
	mov	di, si	;@069AF
	pop	ax	;@069B1
	call	STRING_LENGTH	;@069B2
	push	ds	;@069B5
	push	es	;@069B6
	pop	ds	;@069B7
	pop	es	;@069B8
	mov	di, word ptr [bp+FR_DX]	;@069B9
	call	COPY_BYTES	;@069BC
	pop	si	;@069BF
	pop	di	;@069C0
	pop	ax	;@069C1
	pop	es	;@069C2
	pop	ds	;@069C3
	pop	cx	;@069C4
	ret	;@069C5
; INT21_2B_KERNEL_QUERY: INT 21h AH=2Bh hook: when CX:DX hold the signature 4149h:413Fh it
; answers AX 4149h, BX the kernel word at [4Bh], CH and CL mode values, and clears carry. Any
; other call is passed to DOS.
INT21_2B_KERNEL_QUERY:	cmp	word ptr [bp+FR_CX], 4149h	;@069C6
	je	@@1	;@069CB
	jmp	near ptr PASS_TO_DOS	;@069CD
@@1:	cmp	word ptr [bp+FR_DX], 413Fh	;@069D0
	je	@@2	;@069D5
	jmp	near ptr PASS_TO_DOS	;@069D7
@@2:	push	ds	;@069DA
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@069DB
	mov	bx, word ptr ds:[KD_QUERY_WORD]	;@069E0
	cmp	byte ptr ds:[KD_QUERY_MODE], 0	;@069E4
	jne	@@3	;@069E9
	mov	ch, 1	;@069EB
	jmp	@@4	;@069ED
@@3:	mov	ch, 2	;@069F0
@@4:	cmp	word ptr [bp+FR_KIND], 3	;@069F2
	jne	@@5	;@069F6
	mov	cl, 1	;@069F8
	jmp	@@6	;@069FA
@@5:	mov	cl, 2	;@069FD
@@6:	mov	word ptr [bp+FR_AX], 4149h	;@069FF
	mov	word ptr [bp+FR_BX], bx	;@06A04
	mov	word ptr [bp+FR_CX], cx	;@06A07
	and	word ptr [bp+FR_FLAGS], -2	;@06A0A
	pop	ds	;@06A0E
	ret	;@06A0F
; INT21_09_PRINT_STRING: INT 21h function 09h (from INT21_TABLE).
INT21_09_PRINT_STRING:	mov	al, 1	;@06A10
	call	GET_PACKET	;@06A12
	mov	word ptr es:[di+PK_REQUEST], 4	;@06A15
	mov	word ptr es:[di+PK_FUNCTION], 1	;@06A1B
	mov	al, 24h	;@06A21
	call	COPY_PATH_ARG	;@06A23
	call	SEND_AND_WAIT	;@06A26
	ret	;@06A29
; INT21_PATH_CALL: INT 21h functions 39h, 3Ah, 3Bh, 3Ch, 41h, 43h, 5Bh (from INT21_TABLE).
INT21_PATH_CALL:	mov	al, 5	;@06A2A
	call	GET_PACKET	;@06A2C
	mov	word ptr es:[di+PK_REQUEST], 4	;@06A2F
	mov	word ptr es:[di+PK_FUNCTION], 9	;@06A35
	call	FRAME_TO_PACKET	;@06A3B
	xor	al, al	;@06A3E
	call	COPY_PATH_ARG	;@06A40
	call	SEND_AND_WAIT	;@06A43
	call	PACKET_TO_FRAME	;@06A46
	call	RELEASE_PACKET	;@06A49
	ret	;@06A4C
; INT21_5A_CREATE_TEMP: INT 21h function 5Ah (from INT21_TABLE).
INT21_5A_CREATE_TEMP:	mov	al, 5	;@06A4D
	call	GET_PACKET	;@06A4F
	mov	word ptr es:[di+PK_REQUEST], 4	;@06A52
	mov	word ptr es:[di+PK_FUNCTION], 9	;@06A58
	call	FRAME_TO_PACKET	;@06A5E
	xor	al, al	;@06A61
	call	COPY_PATH_ARG	;@06A63
	call	SEND_AND_WAIT	;@06A66
	call	PACKET_TO_FRAME	;@06A69
	xor	al, al	;@06A6C
	call	COPY_PACKET_STRING	;@06A6E
	call	RELEASE_PACKET	;@06A71
	ret	;@06A74
; INT21_36_DISK_FREE: INT 21h function 36h (from INT21_TABLE).
INT21_36_DISK_FREE:	call	PASS_TO_DOS	;@06A75
	cmp	word ptr [bp+FR_AX], -1	;@06A78
	jne	@@1	;@06A7C
	mov	word ptr [bp+FR_AX+2], 0FFFFh	;@06A7E
	jmp	@@2	;@06A83
@@1:	mov	word ptr [bp+FR_AX+2], 0	;@06A86
@@2:	ret	;@06A8B
; INT21_47_GET_CWD: INT 21h function 47h (from INT21_TABLE).
INT21_47_GET_CWD:	push	ds	;@06A8C
	xor	cx, cx	;@06A8D
	mov	al, 5	;@06A8F
	call	GET_PACKET	;@06A91
	mov	cx, 40h	;@06A94
	call	ATTACH_BUFFER	;@06A97
	mov	word ptr es:[di+PK_REQUEST], 4	;@06A9A
	mov	word ptr es:[di+PK_FUNCTION], 0Ah	;@06AA0
	call	FRAME_TO_PACKET	;@06AA6
	call	SEND_AND_WAIT	;@06AA9
	call	PACKET_TO_FRAME	;@06AAC
	test	word ptr [bp+FR_FLAGS], 1	;@06AAF
	jne	@@1	;@06AB4
	push	di	;@06AB6
	mov	cx, 40h	;@06AB7
	mov	al, 0	;@06ABA
	push	ds	;@06ABC
	push	es	;@06ABD
	pop	ds	;@06ABE
	pop	es	;@06ABF
	mov	di, word ptr [bp+FR_SI]	;@06AC0
	call	COPY_UNTIL	;@06AC3
	push	ds	;@06AC6
	push	es	;@06AC7
	pop	ds	;@06AC8
	pop	es	;@06AC9
	pop	di	;@06ACA
@@1:	call	RELEASE_PACKET	;@06ACB
	pop	ds	;@06ACE
	ret	;@06ACF
; INT21_38_COUNTRY_INFO: INT 21h function 38h (from INT21_TABLE).
INT21_38_COUNTRY_INFO:	cmp	word ptr [bp+FR_DX], -1	;@06AD0
	jne	@@1	;@06AD4
	jmp	near ptr INT21_PASS_REGISTERS	;@06AD6
@@1:	push	ds	;@06AD9
	mov	cx, 22h	;@06ADA
	mov	al, 5	;@06ADD
	call	GET_PACKET	;@06ADF
	call	ATTACH_BUFFER	;@06AE2
	mov	word ptr es:[di+PK_REQUEST], 4	;@06AE5
	mov	word ptr es:[di+PK_FUNCTION], 0Ch	;@06AEB
	call	FRAME_TO_PACKET	;@06AF1
	call	SEND_AND_WAIT	;@06AF4
	call	PACKET_TO_FRAME	;@06AF7
	push	di	;@06AFA
	push	ds	;@06AFB
	push	es	;@06AFC
	pop	ds	;@06AFD
	pop	es	;@06AFE
	mov	di, word ptr [bp+FR_DX]	;@06AFF
	mov	cx, 22h	;@06B02
	call	COPY_BYTES	;@06B05
	push	ds	;@06B08
	push	es	;@06B09
	pop	ds	;@06B0A
	pop	es	;@06B0B
	pop	di	;@06B0C
	call	TASK_PSP	;@06B0D
	cmp	word ptr [bp+FR_KIND], 3	;@06B10
	jne	@@2	;@06B14
	mov	cx, ax	;@06B16
	call	SELECTOR_SEGMENT	;@06B18
@@2:	mov	bx, word ptr [bp+FR_DX]	;@06B1B
	mov	word ptr [bx+CI_CASEMAP_SEG], ax	;@06B1E
	mov	word ptr [bx+CI_CASEMAP_OFF], 40h	;@06B21
	call	RELEASE_PACKET	;@06B26
	pop	ds	;@06B29
	ret	;@06B2A

; SEND_FAIL_ON_CRITICAL: the packet sent (SEND_AND_WAIT) with PK_FLAGS 8, which has the driver's
; INT 23h and critical error path abandon the DOS call (M2 04279). When the driver answers with
; PK_FLAGS 10h (it did) it sets CRITICAL_ERROR_FLAG (14E0h) and returns carry, else no carry. (It
; was named MARK_CRITICAL.)
SEND_FAIL_ON_CRITICAL:	or	byte ptr es:[di+PK_FLAGS], 8	;@06B2B
	call	SEND_AND_WAIT	;@06B30
	test	byte ptr es:[di+PK_FLAGS], 10h	;@06B33
	jne	@@1	;@06B38
	clc	;@06B3A
	jmp	@@2	;@06B3B
@@1:	push	ds	;@06B3E
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@06B3F
	mov	byte ptr ds:[CRITICAL_ERROR_FLAG], 1	;@06B44
	pop	ds	;@06B49
	stc	;@06B4A
@@2:	ret	;@06B4B
@@3:	push	ds	;@06B4C
	push	si	;@06B4D
	push	dx	;@06B4E
	mov	dx, si	;@06B4F
	push	cx	;@06B51
	mov	cx, ds	;@06B52
	call	DESCRIPTOR_ADDRESS	;@06B54
	pop	cx	;@06B57
	mov	bx, word ptr [si+D_BASE_LO]	;@06B58
	mov	al, byte ptr [si+D_BASE_MID]	;@06B5B
	mov	ah, byte ptr [si+D_BASE_HI]	;@06B5E
	add	bx, dx	;@06B61
	adc	ax, 0	;@06B63
	pop	dx	;@06B66
	pop	si	;@06B67
	pop	ds	;@06B68
	ret	;@06B69
; INT21_3F_READ: INT 21h function 3Fh (from INT21_TABLE).
INT21_3F_READ	equ	$
	mov	cx, word ptr [bp+FR_BX]	;@06B6A
	mov	ax, word ptr [bp+FR_CX+2]	;@06B6D
	mov	bx, word ptr [bp+FR_CX]	;@06B70
	mov	si, word ptr [bp+FR_DX]	;@06B73
	cmp	ax, 0	;@06B76
	je	@@4	;@06B79
	jmp	@@5	;@06B7B
@@4:	push	ax	;@06B7E
	push	bx	;@06B7F
	call	@@3	;@06B80
	cmp	ax, 10h	;@06B83
	pop	bx	;@06B86
	pop	ax	;@06B87
	jae	@@5	;@06B88
	call	@@31	;@06B8A
	jmp	@@8	;@06B8D
@@5:	cmp	ax, 0	;@06B90
	jne	@@6	;@06B93
	cmp	bx, 1000h	;@06B95
	ja	@@6	;@06B99
	jmp	@@7	;@06B9B
@@6:	call	@@38	;@06B9E
	cmp	dx, 2	;@06BA1
	jne	@@8	;@06BA4
@@7:	call	@@53	;@06BA6
@@8:	push	ds	;@06BA9
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@06BAA
	cmp	byte ptr ds:[CRITICAL_ERROR_FLAG], 0	;@06BAF
	pop	ds	;@06BB4
	je	@@9	;@06BB5
	ret	;@06BB7
@@9:	cmp	dx, 0	;@06BB8
	jne	@@10	;@06BBB
	push	ax	;@06BBD
	push	bx	;@06BBE
	mov	ax, word ptr [bp+FR_CX+2]	;@06BBF
	mov	bx, word ptr [bp+FR_CX]	;@06BC2
	pop	dx	;@06BC5
	pop	cx	;@06BC6
	sub	bx, dx	;@06BC7
	sbb	ax, cx	;@06BC9
	mov	word ptr [bp+FR_AX], bx	;@06BCB
	mov	word ptr [bp+FR_AX+2], ax	;@06BCE
	and	word ptr [bp+FR_FLAGS], -2	;@06BD1
	jmp	@@11	;@06BD5
@@10:	mov	word ptr [bp+FR_AX], ax	;@06BD8
	or	word ptr [bp+FR_FLAGS], 1	;@06BDB
@@11:	ret	;@06BDF
@@12:	push	ax	;@06BE0
	push	dx	;@06BE1
	push	es	;@06BE2
	push	di	;@06BE3
	mov	es, word ptr cs:SEL_COMM_AREA	;@06BE4
	mov	cx, bx	;@06BE9
	mov	al, 5	;@06BEB
	call	GET_PACKET	;@06BED
	mov	word ptr es:[di+PK_REQUEST], 4	;@06BF0
	mov	word ptr es:[di+PK_FUNCTION], 3	;@06BF6
	mov	word ptr es:[di+PK_AX], 4800h	;@06BFC
	mov	word ptr es:[di+PK_BX], cx	; a bug: BX is a byte count (the bytes left, at most FFFFh) but DOS function 48h takes paragraphs, so the block is 16 times too big (FFFFh always fails, then the largest block is taken), and its paragraph count in CX is used as the byte count of each piece	;@06C02
	call	SEND_AND_WAIT	;@06C06
	test	word ptr es:[di+PK_REG_FLAGS], 1	;@06C09
	jne	@@13	;@06C0F
	mov	bx, word ptr es:[di+PK_AX]	;@06C11
	jmp	@@15	;@06C15
@@13:	mov	cx, word ptr es:[di+PK_BX]	;@06C18
	mov	byte ptr es:[di+PK_FLAGS], 5	;@06C1C
	mov	word ptr es:[di+PK_REQUEST], 4	;@06C21
	mov	word ptr es:[di+PK_FUNCTION], 3	;@06C27
	mov	word ptr es:[di+PK_AX], 4800h	;@06C2D
	mov	word ptr es:[di+PK_BX], cx	;@06C33
	call	SEND_AND_WAIT	;@06C37
	test	word ptr es:[di+PK_REG_FLAGS], 1	;@06C3A
	jne	@@14	;@06C40
	mov	bx, word ptr es:[di+PK_AX]	;@06C42
	jmp	short @@15	;@06C46
@@14:	xor	cx, cx	;@06C48
@@15:	call	RELEASE_PACKET	;@06C4A
	pop	di	;@06C4D
	pop	es	;@06C4E
	pop	dx	;@06C4F
	pop	ax	;@06C50
	ret	;@06C51
@@16:	push	bx	;@06C52
	mov	bx, cx	;@06C53
	call	FREE_DOS_BLOCK	;@06C55
	pop	bx	;@06C58
	ret	;@06C59
; @@17: a write of more than 1000h bytes through a DOS memory block (returns DX 2 for the small path)
WRB_HANDLE	equ	-2	; the file handle
WRB_LEFT	equ	-6	; dword: the bytes still to write
WRB_PARAS	equ	-8	; the DOS block's size in paragraphs, also the most bytes written at a time
WRB_SEG	equ	-0Ah	; the DOS block's segment
WRB_LINEAR	equ	-0Eh	; dword: the DOS block's linear address
@@17:	push	cx	;@06C5A
	push	si	;@06C5B
	push	di	;@06C5C
	push	bp	;@06C5D
	mov	bp, sp	;@06C5E
	sub	sp, 0Eh	;@06C60
	mov	word ptr [bp+WRB_HANDLE], cx	;@06C63
	mov	word ptr [bp+WRB_LEFT], bx	;@06C66
	mov	word ptr [bp+WRB_LEFT+2], ax	;@06C69
	cmp	ax, 0	;@06C6C
	je	@@18	;@06C6F
	mov	bx, 0FFFFh	;@06C71
@@18:	call	@@12	;@06C74
	cmp	cx, 0	;@06C77
	jne	@@19	;@06C7A
	mov	dx, 2	;@06C7C
	mov	bx, word ptr [bp+WRB_LEFT]	;@06C7F
	mov	ax, word ptr [bp+WRB_LEFT+2]	;@06C82
	jmp	@@30	;@06C85
@@19:	cmp	cx, 1000h	;@06C88
	ja	@@20	;@06C8C
	mov	dx, 2	;@06C8E
	mov	cx, bx	;@06C91
	call	@@16	;@06C93
	mov	bx, word ptr [bp+WRB_LEFT]	;@06C96
	mov	ax, word ptr [bp+WRB_LEFT+2]	;@06C99
	jmp	@@30	;@06C9C
@@20:	mov	word ptr [bp+WRB_PARAS], cx	;@06C9F
	mov	word ptr [bp+WRB_SEG], bx	;@06CA2
	mov	al, 4	;@06CA5
	call	SHL_32	;@06CA7
	mov	word ptr [bp+WRB_LINEAR], bx	;@06CAA
	mov	word ptr [bp+WRB_LINEAR+2], ax	;@06CAD
	mov	al, 5	;@06CB0
	call	GET_PACKET	;@06CB2
@@21:	xor	ax, ax	;@06CB5
	mov	bx, word ptr [bp+WRB_PARAS]	;@06CB7
	push	ax	;@06CBA
	push	bx	;@06CBB
	mov	bx, word ptr [bp+WRB_LEFT]	;@06CBC
	mov	ax, word ptr [bp+WRB_LEFT+2]	;@06CBF
	pop	dx	;@06CC2
	pop	cx	;@06CC3
	cmp	cx, ax	;@06CC4
	jne	@@22	;@06CC6
	cmp	dx, bx	;@06CC8
	jae	@@23	;@06CCA
	mov	bx, dx	;@06CCC
	jmp	short @@23	;@06CCE
@@22:	ja	@@23	;@06CD0
	mov	ax, cx	;@06CD2
	mov	bx, dx	;@06CD4
@@23:	cmp	bx, 0	;@06CD6
	jne	@@24	;@06CD9
	jmp	@@27	;@06CDB
@@24:	mov	dx, bx	;@06CDE
	xor	cx, cx	;@06CE0
	mov	bx, word ptr [bp+WRB_LINEAR]	;@06CE2
	mov	ax, word ptr [bp+WRB_LINEAR+2]	;@06CE5
	call	WRITE_LINEAR_BLOCK	;@06CE8
	add	si, dx	;@06CEB
	mov	byte ptr es:[di+PK_FLAGS], 5	;@06CED
	mov	word ptr es:[di+PK_REQUEST], 4	;@06CF2
	mov	word ptr es:[di+PK_FUNCTION], 1Ch	;@06CF8
	mov	word ptr es:[di+PK_AX], 4000h	;@06CFE
	mov	ax, word ptr [bp+WRB_HANDLE]	;@06D04
	mov	word ptr es:[di+PK_BX], ax	;@06D07
	mov	word ptr es:[di+PK_CX], dx	;@06D0B
	mov	ax, word ptr [bp+WRB_SEG]	;@06D0F
	mov	word ptr es:[di+PK_SI], ax	;@06D12
	mov	word ptr es:[di+PK_DX], 0	;@06D16
	call	SEND_AND_WAIT	;@06D1C
	test	word ptr es:[di+PK_REG_FLAGS], 1	;@06D1F
	je	@@25	;@06D25
	jmp	@@28	;@06D27
@@25:	mov	cx, word ptr es:[di+PK_AX]	;@06D2A
	mov	bx, word ptr [bp+WRB_LEFT]	;@06D2E
	mov	ax, word ptr [bp+WRB_LEFT+2]	;@06D31
	sub	bx, cx	;@06D34
	sbb	ax, 0	;@06D36
	mov	word ptr [bp+WRB_LEFT], bx	;@06D39
	mov	word ptr [bp+WRB_LEFT+2], ax	;@06D3C
	cmp	cx, 0	;@06D3F
	jne	@@26	;@06D42
	jmp	@@27	;@06D44
@@26:	or	bx, ax	;@06D47
	je	@@27	;@06D49
	jmp	@@21	;@06D4B
@@27:	mov	bx, word ptr [bp+WRB_LEFT]	;@06D4E
	mov	ax, word ptr [bp+WRB_LEFT+2]	;@06D51
	mov	dx, 0	;@06D54
	jmp	short @@29	;@06D57
@@28:	mov	dx, 1	;@06D59
	mov	ax, word ptr es:[di+PK_AX]	;@06D5C
@@29:	mov	cx, word ptr [bp+WRB_SEG]	;@06D60
	call	@@16	;@06D63
	call	RELEASE_PACKET	;@06D66
@@30:	mov	sp, bp	;@06D69
	pop	bp	;@06D6B
	pop	di	;@06D6C
	pop	si	;@06D6D
	pop	cx	;@06D6E
	ret	;@06D6F
; @@31: a read straight into a buffer below 1 MB
RDL_COUNT	equ	-2	; the bytes asked for
@@31:	push	bp	;@06D70
	mov	bp, sp	;@06D71
	sub	sp, 2	;@06D73
	mov	word ptr [bp+RDL_COUNT], bx	;@06D76
	mov	al, 5	;@06D79
	call	GET_PACKET	;@06D7B
	mov	word ptr es:[di+PK_REQUEST], 4	;@06D7E
	mov	word ptr es:[di+PK_FUNCTION], 1Ch	;@06D84
	mov	word ptr es:[di+PK_AX], 3F00h	;@06D8A
	mov	word ptr es:[di+PK_BX], cx	;@06D90
	mov	word ptr es:[di+PK_CX], bx	;@06D94
	call	@@3	;@06D98
	push	bx	;@06D9B
	push	cx	;@06D9C
	mov	cl, 4	;@06D9D
	call	SHR_32	;@06D9F
	pop	cx	;@06DA2
	mov	word ptr es:[di+PK_SI], bx	;@06DA3
	pop	bx	;@06DA7
	and	bx, 0Fh	;@06DA8
	mov	word ptr es:[di+PK_DX], bx	;@06DAB
	call	SEND_FAIL_ON_CRITICAL	;@06DAF
	jae	@@32	;@06DB2
	jmp	@@34	;@06DB4
@@32:	test	word ptr es:[di+PK_REG_FLAGS], 1	;@06DB7
	je	@@33	;@06DBD
	mov	dx, 1	;@06DBF
	mov	ax, word ptr es:[di+PK_AX]	;@06DC2
	jmp	@@34	;@06DC6
@@33:	mov	cx, word ptr es:[di+PK_AX]	;@06DC9
	xor	ax, ax	;@06DCD
	mov	bx, word ptr [bp+RDL_COUNT]	;@06DCF
	sub	bx, cx	;@06DD2
	xor	dx, dx	;@06DD4
@@34:	call	RELEASE_PACKET	;@06DD6
	mov	sp, bp	;@06DD9
	pop	bp	;@06DDB
	ret	;@06DDC
; @@35: a write straight from a buffer below 1 MB
WRL_COUNT	equ	-2	; the bytes asked for
@@35:	push	bp	;@06DDD
	mov	bp, sp	;@06DDE
	sub	sp, 2	;@06DE0
	mov	word ptr [bp+WRL_COUNT], bx	;@06DE3
	mov	al, 5	;@06DE6
	call	GET_PACKET	;@06DE8
	mov	word ptr es:[di+PK_REQUEST], 4	;@06DEB
	mov	word ptr es:[di+PK_FUNCTION], 1Ch	;@06DF1
	mov	word ptr es:[di+PK_AX], 4000h	;@06DF7
	mov	word ptr es:[di+PK_BX], cx	;@06DFD
	mov	word ptr es:[di+PK_CX], bx	;@06E01
	call	@@3	;@06E05
	push	bx	;@06E08
	push	cx	;@06E09
	mov	cl, 4	;@06E0A
	call	SHR_32	;@06E0C
	pop	cx	;@06E0F
	mov	word ptr es:[di+PK_SI], bx	;@06E10
	pop	bx	;@06E14
	and	bx, 0Fh	;@06E15
	mov	word ptr es:[di+PK_DX], bx	;@06E18
	call	SEND_AND_WAIT	;@06E1C
	test	word ptr es:[di+PK_REG_FLAGS], 1	;@06E1F
	je	@@36	;@06E25
	mov	dx, 1	;@06E27
	mov	ax, word ptr es:[di+PK_AX]	;@06E2A
	jmp	@@37	;@06E2E
@@36:	mov	cx, word ptr es:[di+PK_AX]	;@06E31
	xor	ax, ax	;@06E35
	mov	bx, word ptr [bp+WRL_COUNT]	;@06E37
	sub	bx, cx	;@06E3A
	xor	dx, dx	;@06E3C
@@37:	call	RELEASE_PACKET	;@06E3E
	mov	sp, bp	;@06E41
	pop	bp	;@06E43
	ret	;@06E44
; @@38: a read of more than 1000h bytes through a DOS memory block (returns DX 2 for the small path)
RDB_HANDLE	equ	-2	; the file handle
RDB_LEFT	equ	-6	; dword: the bytes still to read
RDB_PARAS	equ	-8	; the DOS block's size in paragraphs, also the most bytes read at a time
RDB_SEG	equ	-0Ah	; the DOS block's segment
RDB_LINEAR	equ	-0Eh	; dword: the DOS block's linear address
@@38:	push	cx	;@06E45
	push	si	;@06E46
	push	di	;@06E47
	push	bp	;@06E48
	mov	bp, sp	;@06E49
	sub	sp, 0Eh	;@06E4B
	mov	word ptr [bp+RDB_HANDLE], cx	;@06E4E
	mov	word ptr [bp+RDB_LEFT], bx	;@06E51
	mov	word ptr [bp+RDB_LEFT+2], ax	;@06E54
	cmp	ax, 0	;@06E57
	je	@@39	;@06E5A
	mov	bx, 0FFFFh	;@06E5C
@@39:	call	@@12	;@06E5F
	cmp	cx, 0	;@06E62
	jne	@@40	;@06E65
	mov	dx, 2	;@06E67
	mov	bx, word ptr [bp+RDB_LEFT]	;@06E6A
	mov	ax, word ptr [bp+RDB_LEFT+2]	;@06E6D
	jmp	@@52	;@06E70
@@40:	cmp	cx, 1000h	;@06E73
	ja	@@41	;@06E77
	mov	dx, 2	;@06E79
	mov	cx, bx	;@06E7C
	call	@@16	;@06E7E
	mov	bx, word ptr [bp+RDB_LEFT]	;@06E81
	mov	ax, word ptr [bp+RDB_LEFT+2]	;@06E84
	jmp	@@52	;@06E87
@@41:	mov	word ptr [bp+RDB_PARAS], cx	;@06E8A
	mov	word ptr [bp+RDB_SEG], bx	;@06E8D
	mov	al, 4	;@06E90
	call	SHL_32	;@06E92
	mov	word ptr [bp+RDB_LINEAR], bx	;@06E95
	mov	word ptr [bp+RDB_LINEAR+2], ax	;@06E98
	mov	al, 5	;@06E9B
	call	GET_PACKET	;@06E9D
@@42:	mov	bx, word ptr [bp+RDB_LEFT]	;@06EA0
	mov	ax, word ptr [bp+RDB_LEFT+2]	;@06EA3
	cmp	ax, 0	;@06EA6
	jne	@@43	;@06EA9
	cmp	bx, 0	;@06EAB
	jne	@@43	;@06EAE
	jmp	@@49	;@06EB0
@@43:	push	ax	;@06EB3
	push	bx	;@06EB4
	xor	ax, ax	;@06EB5
	mov	bx, word ptr [bp+RDB_PARAS]	;@06EB7
	pop	dx	;@06EBA
	pop	cx	;@06EBB
	cmp	cx, ax	;@06EBC
	jne	@@44	;@06EBE
	cmp	dx, bx	;@06EC0
	jae	@@45	;@06EC2
	mov	bx, dx	;@06EC4
	jmp	short @@45	;@06EC6
@@44:	ja	@@45	;@06EC8
	mov	ax, cx	;@06ECA
	mov	bx, dx	;@06ECC
@@45:	mov	cx, bx	;@06ECE
	mov	byte ptr es:[di+PK_FLAGS], 5	;@06ED0
	mov	word ptr es:[di+PK_REQUEST], 4	;@06ED5
	mov	word ptr es:[di+PK_FUNCTION], 1Ch	;@06EDB
	mov	word ptr es:[di+PK_AX], 3F00h	;@06EE1
	mov	ax, word ptr [bp+RDB_HANDLE]	;@06EE7
	mov	word ptr es:[di+PK_BX], ax	;@06EEA
	mov	word ptr es:[di+PK_CX], cx	;@06EEE
	mov	ax, word ptr [bp+RDB_SEG]	;@06EF2
	mov	word ptr es:[di+PK_SI], ax	;@06EF5
	mov	word ptr es:[di+PK_DX], 0	;@06EF9
	call	SEND_FAIL_ON_CRITICAL	;@06EFF
	jae	@@46	;@06F02
	jmp	@@51	;@06F04
@@46:	test	word ptr es:[di+PK_REG_FLAGS], 1	;@06F07
	je	@@47	;@06F0D
	jmp	@@50	;@06F0F
@@47:	mov	cx, word ptr es:[di+PK_AX]	;@06F12
	mov	bx, word ptr [bp+RDB_LEFT]	;@06F16
	mov	ax, word ptr [bp+RDB_LEFT+2]	;@06F19
	sub	bx, cx	;@06F1C
	sbb	ax, 0	;@06F1E
	mov	word ptr [bp+RDB_LEFT], bx	;@06F21
	mov	word ptr [bp+RDB_LEFT+2], ax	;@06F24
	cmp	cx, 0	;@06F27
	jne	@@48	;@06F2A
	jmp	@@49	;@06F2C
@@48:	mov	dx, cx	;@06F2F
	xor	cx, cx	;@06F31
	mov	bx, word ptr [bp+RDB_LINEAR]	;@06F33
	mov	ax, word ptr [bp+RDB_LINEAR+2]	;@06F36
	call	READ_LINEAR_BLOCK	;@06F39
	add	si, dx	;@06F3C
	jmp	@@42	;@06F3E
@@49:	mov	bx, word ptr [bp+RDB_LEFT]	;@06F41
	mov	ax, word ptr [bp+RDB_LEFT+2]	;@06F44
	mov	dx, 0	;@06F47
	jmp	short @@51	;@06F4A
@@50:	mov	dx, 1	;@06F4C
	mov	ax, word ptr es:[di+PK_AX]	;@06F4F
@@51:	call	RELEASE_PACKET	;@06F53
	mov	cx, word ptr [bp+RDB_SEG]	;@06F56
	call	@@16	;@06F59
@@52:	mov	sp, bp	;@06F5C
	pop	bp	;@06F5E
	pop	di	;@06F5F
	pop	si	;@06F60
	pop	cx	;@06F61
	ret	;@06F62
; @@53: a read in pieces of up to 1000h bytes through the packet's buffer
RDP_HANDLE	equ	-2	; the file handle
RDP_LEFT	equ	-6	; dword: the bytes still to read
RDP_DEST	equ	-0Ah	; where the next piece goes (DS:offset)
RDP_ASKED	equ	-0Ch	; the bytes asked for in this piece (a shorter read ends the loop)
@@53:	push	bp	;@06F63
	mov	bp, sp	;@06F64
	sub	sp, 0Ch	;@06F66
	mov	word ptr [bp+RDP_HANDLE], cx	;@06F69
	mov	word ptr [bp+RDP_LEFT], bx	;@06F6C
	mov	word ptr [bp+RDP_LEFT+2], ax	;@06F6F
	mov	word ptr [bp+RDP_DEST], si	;@06F72
	mov	cx, 1000h	;@06F75
	cmp	ax, 0	;@06F78
	jne	@@54	;@06F7B
	cmp	cx, bx	;@06F7D
	jbe	@@54	;@06F7F
	mov	cx, bx	;@06F81
@@54:	mov	al, 5	;@06F83
	call	GET_PACKET	;@06F85
	call	ATTACH_BUFFER	;@06F88
	mov	word ptr es:[di+PK_REQUEST], 4	;@06F8B
	mov	word ptr es:[di+PK_FUNCTION], 9	;@06F91
@@55:	mov	bx, word ptr [bp+RDP_LEFT]	;@06F97
	mov	ax, word ptr [bp+RDP_LEFT+2]	;@06F9A
	cmp	ax, 0	;@06F9D
	jne	@@56	;@06FA0
	cmp	bx, 0	;@06FA2
	jne	@@56	;@06FA5
	jmp	@@61	;@06FA7
@@56:	cmp	ax, 0	;@06FAA
	je	@@57	;@06FAD
	mov	bx, 1000h	;@06FAF
	jmp	@@58	;@06FB2
@@57:	cmp	bx, 1000h	;@06FB5
	jbe	@@58	;@06FB9
	mov	bx, 1000h	;@06FBB
@@58:	mov	word ptr es:[di+PK_AX], 3F00h	;@06FBE
	mov	cx, word ptr [bp+RDP_HANDLE]	;@06FC4
	mov	word ptr es:[di+PK_BX], cx	;@06FC7
	mov	word ptr es:[di+PK_CX], bx	;@06FCB
	mov	word ptr [bp+RDP_ASKED], bx	;@06FCF
	mov	byte ptr es:[di+PK_FLAGS], 5	;@06FD2
	call	SEND_FAIL_ON_CRITICAL	;@06FD7
	jae	@@59	;@06FDA
	jmp	@@63	;@06FDC
@@59:	test	word ptr es:[di+PK_REG_FLAGS], 1	;@06FDF
	je	@@60	;@06FE5
	jmp	@@62	;@06FE7
@@60:	mov	cx, word ptr es:[di+PK_AX]	;@06FEA
	push	ds	;@06FEE
	push	es	;@06FEF
	pop	ds	;@06FF0
	pop	es	;@06FF1
	push	di	;@06FF2
	push	si	;@06FF3
	mov	di, word ptr [bp+RDP_DEST]	;@06FF4
	call	COPY_BYTES	;@06FF7
	mov	word ptr [bp+RDP_DEST], di	;@06FFA
	pop	si	;@06FFD
	pop	di	;@06FFE
	push	ds	;@06FFF
	push	es	;@07000
	pop	ds	;@07001
	pop	es	;@07002
	mov	cx, word ptr es:[di+PK_AX]	;@07003
	mov	bx, word ptr [bp+RDP_LEFT]	;@07007
	mov	ax, word ptr [bp+RDP_LEFT+2]	;@0700A
	sub	bx, cx	;@0700D
	sbb	ax, 0	;@0700F
	mov	word ptr [bp+RDP_LEFT], bx	;@07012
	mov	word ptr [bp+RDP_LEFT+2], ax	;@07015
	cmp	cx, word ptr [bp+RDP_ASKED]	;@07018
	jb	@@61	;@0701B
	jmp	@@55	;@0701D
@@61:	mov	bx, word ptr [bp+RDP_LEFT]	;@07020
	mov	ax, word ptr [bp+RDP_LEFT+2]	;@07023
	mov	dx, 0	;@07026
	jmp	@@63	;@07029
@@62:	mov	dx, 1	;@0702C
	mov	ax, word ptr es:[di+PK_AX]	;@0702F
@@63:	call	RELEASE_PACKET	;@07033
	mov	sp, bp	;@07036
	pop	bp	;@07038
	ret	;@07039
; INT21_40_WRITE: INT 21h function 40h (from INT21_TABLE).
INT21_40_WRITE	equ	$
	mov	cx, word ptr [bp+FR_BX]	;@0703A
	mov	ax, word ptr [bp+FR_CX+2]	;@0703D
	mov	bx, word ptr [bp+FR_CX]	;@07040
	mov	si, word ptr [bp+FR_DX]	;@07043
	cmp	ax, 0	;@07046
	je	@@64	;@07049
	jmp	@@65	;@0704B
@@64:	push	ax	;@0704E
	push	bx	;@0704F
	call	@@3	;@07050
	cmp	ax, 10h	;@07053
	pop	bx	;@07056
	pop	ax	;@07057
	jae	@@65	;@07058
	call	@@35	;@0705A
	jmp	@@68	;@0705D
@@65:	cmp	ax, 0	;@07060
	jne	@@66	;@07063
	cmp	bx, 1000h	;@07065
	ja	@@66	;@07069
	jmp	@@67	;@0706B
@@66:	call	@@17	;@0706E
	cmp	dx, 2	;@07071
	jne	@@68	;@07074
@@67:	call	@@71	;@07076
@@68:	cmp	dx, 0	;@07079
	jne	@@69	;@0707C
	push	ax	;@0707E
	push	bx	;@0707F
	mov	ax, word ptr [bp+FR_CX+2]	;@07080
	mov	bx, word ptr [bp+FR_CX]	;@07083
	pop	dx	;@07086
	pop	cx	;@07087
	sub	bx, dx	;@07088
	sbb	ax, cx	;@0708A
	mov	word ptr [bp+FR_AX], bx	;@0708C
	mov	word ptr [bp+FR_AX+2], ax	;@0708F
	and	word ptr [bp+FR_FLAGS], -2	;@07092
	jmp	@@70	;@07096
@@69:	mov	word ptr [bp+FR_AX], ax	;@07099
	or	word ptr [bp+FR_FLAGS], 1	;@0709C
@@70:	ret	;@070A0
; @@71: a write in pieces of up to 1000h bytes through the packet's buffer
WRP_HANDLE	equ	-2	; the file handle
WRP_LEFT	equ	-6	; dword: the bytes still to write
WRP_SOURCE	equ	-0Ah	; where the next piece comes from (DS:offset)
@@71:	push	bp	;@070A1
	mov	bp, sp	;@070A2
	sub	sp, 0Ah	;@070A4
	mov	word ptr [bp+WRP_HANDLE], cx	;@070A7
	mov	word ptr [bp+WRP_LEFT], bx	;@070AA
	mov	word ptr [bp+WRP_LEFT+2], ax	;@070AD
	mov	word ptr [bp+WRP_SOURCE], si	;@070B0
	mov	cx, 1000h	;@070B3
	cmp	ax, 0	;@070B6
	jne	@@72	;@070B9
	cmp	cx, bx	;@070BB
	jbe	@@72	;@070BD
	mov	cx, bx	;@070BF
@@72:	mov	al, 5	;@070C1
	call	GET_PACKET	;@070C3
	call	ATTACH_BUFFER	;@070C6
@@73:	mov	bx, word ptr [bp+WRP_LEFT]	;@070C9
	mov	ax, word ptr [bp+WRP_LEFT+2]	;@070CC
	cmp	ax, 0	;@070CF
	je	@@74	;@070D2
	mov	bx, 1000h	;@070D4
	jmp	@@75	;@070D7
@@74:	cmp	bx, 1000h	;@070DA
	jbe	@@75	;@070DE
	mov	bx, 1000h	;@070E0
@@75:	push	bx	;@070E3
	push	di	;@070E4
	push	si	;@070E5
	mov	di, si	;@070E6
	mov	si, word ptr [bp+WRP_SOURCE]	;@070E8
	cmp	bx, 0	;@070EB
	je	@@76	;@070EE
	xor	cx, cx	;@070F0
	mov	cx, bx	;@070F2
	call	COPY_BYTES	;@070F4
@@76:	mov	word ptr [bp+WRP_SOURCE], si	;@070F7
	pop	si	;@070FA
	pop	di	;@070FB
	pop	cx	;@070FC
	mov	word ptr es:[di+PK_AX], 4000h	;@070FD
	mov	bx, word ptr [bp+WRP_HANDLE]	;@07103
	mov	word ptr es:[di+PK_BX], bx	;@07106
	mov	word ptr es:[di+PK_CX], cx	;@0710A
	mov	word ptr es:[di+PK_REQUEST], 4	;@0710E
	mov	word ptr es:[di+PK_FUNCTION], 9	;@07114
	mov	byte ptr es:[di+PK_FLAGS], 5	;@0711A
	call	SEND_AND_WAIT	;@0711F
	test	word ptr es:[di+PK_REG_FLAGS], 1	;@07122
	je	@@77	;@07128
	jmp	@@80	;@0712A
@@77:	mov	cx, word ptr es:[di+PK_AX]	;@0712D
	mov	bx, word ptr [bp+WRP_LEFT]	;@07131
	mov	ax, word ptr [bp+WRP_LEFT+2]	;@07134
	sub	bx, cx	;@07137
	sbb	ax, 0	;@07139
	mov	word ptr [bp+WRP_LEFT], bx	;@0713C
	mov	word ptr [bp+WRP_LEFT+2], ax	;@0713F
	cmp	cx, 0	;@07142
	jne	@@78	;@07145
	jmp	@@79	;@07147
@@78:	or	bx, ax	;@0714A
	je	@@79	;@0714C
	jmp	@@73	;@0714E
@@79:	mov	bx, word ptr [bp+WRP_LEFT]	;@07151
	mov	ax, word ptr [bp+WRP_LEFT+2]	;@07154
	mov	dx, 0	;@07157
	jmp	@@81	;@0715A
@@80:	mov	dx, 1	;@0715D
	mov	ax, word ptr es:[di+PK_AX]	;@07160
@@81:	call	RELEASE_PACKET	;@07164
	mov	sp, bp	;@07167
	pop	bp	;@07169
	ret	;@0716A
; INT21_56_RENAME: INT 21h function 56h (from INT21_TABLE).
INT21_56_RENAME	equ	$
	push	ds	;@0716B
	mov	al, 5	;@0716C
	call	GET_PACKET	;@0716E
	mov	cx, 0C0h	;@07171
	call	ATTACH_BUFFER	;@07174
	call	ATTACH_BUFFER_2	;@07177
	push	di	;@0717A
	push	ds	;@0717B
	mov	di, si	;@0717C
	mov	ds, word ptr [bp+FR_ES]	;@0717E
	mov	si, word ptr [bp+FR_DI]	;@07181
	cld	;@07184
@@82:	lodsb	;@07185
	nop	;@07186
	stosb	;@07187
	cmp	al, 0	;@07188
	jne	@@82	;@0718A
	pop	ds	;@0718C
	pop	di	;@0718D
	push	di	;@0718E
	mov	al, byte ptr es:[di+PK_BUFFER]	;@0718F
	call	PACKET_DATA_AREA	;@07193
	mov	di, si	;@07196
	mov	si, word ptr [bp+FR_DX]	;@07198
	cld	;@0719B
@@83:	lodsb	;@0719C
	nop	;@0719D
	stosb	;@0719E
	cmp	al, 0	;@0719F
	jne	@@83	;@071A1
	pop	di	;@071A3
	mov	word ptr es:[di+PK_REQUEST], 4	;@071A4
	mov	word ptr es:[di+PK_FUNCTION], 0Bh	;@071AA
	mov	word ptr es:[di+PK_AX], 5600h	;@071B0
	call	SEND_AND_WAIT	;@071B6
	test	word ptr es:[di+PK_REG_FLAGS], 1	;@071B9
	jne	@@84	;@071BF
	and	word ptr [bp+FR_FLAGS], -2	;@071C1
	jmp	@@85	;@071C5
@@84:	or	word ptr [bp+FR_FLAGS], 1	;@071C8
	mov	ax, word ptr es:[di+PK_AX]	;@071CC
	mov	word ptr [bp+FR_AX], ax	;@071D0
@@85:	call	RELEASE_PACKET	;@071D3
	pop	ds	;@071D6
	ret	;@071D7
; DOS_BUFFERED_INPUT: Handles DOS function 0Ah, buffered keyboard input, for the buffer at the
; caller's DS:DX. Sends the buffer to the base in a packet (request 4 function 9) and copies the
; result back into the caller's buffer.
DOS_BUFFERED_INPUT	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	al, 5	;@071D8
	call	GET_PACKET	;@071DA
	mov	si, word ptr [bp+FR_DX]	;@071DD
	mov	al, byte ptr [si]	;@071E0
	mov	cl, al	;@071E2
	xor	ch, ch	;@071E4
	add	cl, 2	;@071E6
	call	ATTACH_BUFFER	;@071E9
	sub	cl, 2	;@071EC
	mov	byte ptr es:[si], cl	;@071EF
	mov	word ptr es:[di+PK_REQUEST], 4	;@071F2
	mov	word ptr es:[di+PK_FUNCTION], 9	;@071F8
	mov	ax, word ptr [bp+FR_AX]	;@071FE
	mov	word ptr es:[di+PK_AX], ax	;@07201
	call	SEND_FAIL_ON_CRITICAL	;@07205
	jae	@@86	;@07208
	jmp	@@87	;@0720A
BUFIN_COUNT	equ	1	; DOS function 0Ah buffer: the count of characters read (byte 0 is the most allowed)
@@86:	push	di	;@0720D
	xor	cx, cx	;@0720E
	mov	cl, byte ptr es:[si+BUFIN_COUNT]	;@07210
	inc	cx	;@07214
	inc	cx	;@07215
	inc	cx	;@07216
	push	ds	;@07217
	push	es	;@07218
	pop	ds	;@07219
	pop	es	;@0721A
	mov	di, word ptr [bp+FR_DX]	;@0721B
	call	COPY_BYTES	;@0721E
	push	ds	;@07221
	push	es	;@07222
	pop	ds	;@07223
	pop	es	;@07224
	pop	di	;@07225
@@87:	call	RELEASE_PACKET	;@07226
	ret	;@07229
; DOS_FLUSH_AND_INPUT: DOS function 0Ch. AL 0Ah goes to DOS_BUFFERED_INPUT, AL 6 to
; DOS_DIRECT_CONSOLE_IO, and anything else is passed to DOS as it stands (PASS_TO_DOS_CRITICAL).
; Each path passes the caller's AX, so DOS itself does the flush.
DOS_FLUSH_AND_INPUT:	mov	ax, word ptr [bp+FR_AX]	;@0722A
	cmp	al, 0Ah	;@0722D
	jne	@@1	;@0722F
	call	DOS_BUFFERED_INPUT	;@07231
	jmp	@@3	;@07234
@@1:	cmp	al, 6	;@07237
	jne	@@2	;@07239
	call	DOS_DIRECT_CONSOLE_IO	;@0723B
	jmp	@@3	;@0723E
@@2:	call	PASS_TO_DOS_CRITICAL	;@07241
@@3:	ret	;@07244
; INT21_F2_CASE_MAP: INT 21h function F2h (from INT21_EXT_TABLE): the country case map routine
; called with the caller's registers (request 4 function 0Dh; the driver's REQUEST_38 calls the
; real mode case map). Functions 38h and 65h give programs PSP:40h as the case map, and the PSP's
; stub there (PSP_TEMPLATE: push bx, mov bh,ah, mov ah,0F2h, int 21h, mov ah,bh, pop bx, retf)
; calls INT 21h F2h. (It was named INT21_F2.)
INT21_F2_CASE_MAP:	mov	al, 5	;@07245
	call	GET_PACKET	;@07247
	mov	word ptr es:[di+PK_REQUEST], 4	;@0724A
	mov	word ptr es:[di+PK_FUNCTION], 0Dh	;@07250
	call	FRAME_TO_PACKET	;@07256
	call	SEND_AND_WAIT	;@07259
	call	PACKET_TO_FRAME	;@0725C
	call	RELEASE_PACKET	;@0725F
	ret	;@07262
; INT21_4E_FIND_FIRST: INT 21h function 4Eh (from INT21_TABLE).
INT21_4E_FIND_FIRST:	push	ds	;@07263
	push	es	;@07264
	mov	al, 5	;@07265
	call	GET_PACKET	;@07267
	mov	cx, 80h	;@0726A
	call	ATTACH_BUFFER	;@0726D
	push	di	;@07270
	mov	di, si	;@07271
	mov	si, word ptr [bp+FR_DX]	;@07273
	mov	al, 0	;@07276
	call	COPY_UNTIL	;@07278
	pop	di	;@0727B
	mov	cx, 40h	;@0727C
	call	ATTACH_BUFFER_2	;@0727F
	push	ds	;@07282
	push	di	;@07283
	mov	di, si	;@07284
	call	TASK_DTA	;@07286
	xor	cx, cx	;@07289
	mov	cx, 2Bh	;@0728B
	call	COPY_BYTES	;@0728E
	pop	di	;@07291
	pop	ds	;@07292
	mov	word ptr es:[di+PK_REQUEST], 4	;@07293
	mov	word ptr es:[di+PK_FUNCTION], 11h	;@07299
	call	FRAME_TO_PACKET	;@0729F
	call	SEND_AND_WAIT	;@072A2
	call	PACKET_TO_FRAME	;@072A5
	test	word ptr [bp+FR_FLAGS], 1	;@072A8
	jne	@@1	;@072AD
	push	ds	;@072AF
	push	di	;@072B0
	mov	al, byte ptr es:[di+PK_BUFFER_2]	;@072B1
	call	PACKET_DATA_AREA	;@072B5
	push	si	;@072B8
	call	TASK_DTA	;@072B9
	mov	di, si	;@072BC
	pop	si	;@072BE
	push	ds	;@072BF
	push	es	;@072C0
	pop	ds	;@072C1
	pop	es	;@072C2
	mov	cx, 2Bh	;@072C3
	call	COPY_BYTES	;@072C6
	push	ds	;@072C9
	push	es	;@072CA
	pop	ds	;@072CB
	pop	es	;@072CC
	pop	di	;@072CD
	pop	ds	;@072CE
@@1:	call	RELEASE_PACKET	;@072CF
	pop	es	;@072D2
	pop	ds	;@072D3
	ret	;@072D4
; INT21_4F_FIND_NEXT: INT 21h function 4Fh (from INT21_TABLE).
INT21_4F_FIND_NEXT:	push	ds	;@072D5
	mov	al, 5	;@072D6
	call	GET_PACKET	;@072D8
	mov	cx, 40h	;@072DB
	call	ATTACH_BUFFER_2	;@072DE
	push	ds	;@072E1
	push	di	;@072E2
	mov	di, si	;@072E3
	call	TASK_DTA	;@072E5
	xor	cx, cx	;@072E8
	mov	cx, 2Bh	;@072EA
	call	COPY_BYTES	;@072ED
	pop	di	;@072F0
	pop	ds	;@072F1
	mov	word ptr es:[di+PK_REQUEST], 4	;@072F2
	mov	word ptr es:[di+PK_FUNCTION], 12h	;@072F8
	call	FRAME_TO_PACKET	;@072FE
	call	SEND_AND_WAIT	;@07301
	call	PACKET_TO_FRAME	;@07304
	test	word ptr [bp+FR_FLAGS], 1	;@07307
	jne	@@1	;@0730C
	push	ds	;@0730E
	push	di	;@0730F
	mov	al, byte ptr es:[di+PK_BUFFER_2]	;@07310
	call	PACKET_DATA_AREA	;@07314
	push	si	;@07317
	call	TASK_DTA	;@07318
	mov	di, si	;@0731B
	pop	si	;@0731D
	push	ds	;@0731E
	push	es	;@0731F
	pop	ds	;@07320
	pop	es	;@07321
	mov	cx, 2Bh	;@07322
	call	COPY_BYTES	;@07325
	push	ds	;@07328
	push	es	;@07329
	pop	ds	;@0732A
	pop	es	;@0732B
	pop	di	;@0732C
	pop	ds	;@0732D
@@1:	call	RELEASE_PACKET	;@0732E
	pop	ds	;@07331
	ret	;@07332

; FRAME_TO_PACKET, PACKET_TO_FRAME: the caller's registers copied into a request packet, and the
; answer's back into the frame.
FRAME_TO_PACKET:	push	ax	;@07333
	mov	ax, word ptr [bp+FR_AX]	;@07334
	mov	word ptr es:[di+PK_AX], ax	;@07337
	mov	ax, word ptr [bp+FR_BX]	;@0733B
	mov	word ptr es:[di+PK_BX], ax	;@0733E
	mov	ax, word ptr [bp+FR_CX]	;@07342
	mov	word ptr es:[di+PK_CX], ax	;@07345
	mov	ax, word ptr [bp+FR_DX]	;@07349
	mov	word ptr es:[di+PK_DX], ax	;@0734C
	mov	ax, word ptr [bp+FR_FLAGS]	;@07350
	mov	word ptr es:[di+PK_REG_FLAGS], ax	;@07353
	pop	ax	;@07357
	ret	;@07358
; PACKET_TO_FRAME: the answer's registers (and flags) copied from the packet into the REG_FRAME.
PACKET_TO_FRAME:	push	ax	;@07359
	mov	ax, word ptr es:[di+PK_AX]	;@0735A
	mov	word ptr [bp+FR_AX], ax	;@0735E
	mov	ax, word ptr es:[di+PK_BX]	;@07361
	mov	word ptr [bp+FR_BX], ax	;@07365
	mov	ax, word ptr es:[di+PK_CX]	;@07368
	mov	word ptr [bp+FR_CX], ax	;@0736C
	mov	ax, word ptr es:[di+PK_DX]	;@0736F
	mov	word ptr [bp+FR_DX], ax	;@07373
	mov	ah, byte ptr es:[di+PK_REG_FLAGS]	;@07376
	mov	byte ptr [bp+FR_FLAGS], ah	;@0737A
	pop	ax	;@0737D
	ret	;@0737E
; INT21_3E_CLOSE: INT 21h function 3Eh (from INT21_TABLE).
INT21_3E_CLOSE	equ	$
	cmp	word ptr [bp+FR_BX], 4000h	;@0737F
	jne	@@1	;@07384
	and	word ptr [bp+FR_FLAGS], -2	;@07386
	ret	;@0738A
@@1:	push	ds	;@0738B
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@0738C
	cmp	byte ptr ds:[KD_REAL_PSP_MODE], 0	;@07391
	jne	@@2	;@07396
	cmp	word ptr [bp+FR_BX], 4	;@07398
	jg	@@2	;@0739C
	pop	ds	;@0739E
	and	word ptr [bp+FR_FLAGS], -2	;@0739F
	ret	;@073A3
@@2:	pop	ds	;@073A4
	call	PASS_TO_DOS	;@073A5
	ret	;@073A8

; PASS_TO_DOS: a DOS call passed to the base (request 4 function 3) with the caller's AX, BX, CX,
; DX and flags, and the answer's copied back.
PASS_TO_DOS:	mov	al, 5	;@073A9
	call	GET_PACKET	;@073AB
	mov	word ptr es:[di+PK_REQUEST], 4	;@073AE
	mov	word ptr es:[di+PK_FUNCTION], 3	;@073B4
	call	FRAME_TO_PACKET	;@073BA
	call	SEND_AND_WAIT	;@073BD
	call	PACKET_TO_FRAME	;@073C0
	call	RELEASE_PACKET	;@073C3
	ret	;@073C6
; PASS_TO_DOS_CRITICAL: Passes a DOS call to the base (request 4 function 3) with the caller's
; registers, marked critical. The answer is copied back into the frame only when no critical
; error occurred.
PASS_TO_DOS_CRITICAL	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	al, 5	;@073C7
	call	GET_PACKET	;@073C9
	mov	word ptr es:[di+PK_REQUEST], 4	;@073CC
	mov	word ptr es:[di+PK_FUNCTION], 3	;@073D2
	call	FRAME_TO_PACKET	;@073D8
	call	SEND_FAIL_ON_CRITICAL	;@073DB
	jb	@@1	;@073DE
	call	PACKET_TO_FRAME	;@073E0
@@1:	call	RELEASE_PACKET	;@073E3
	ret	;@073E6
; INT21_60_TRUENAME: INT 21h function 60h (from INT21_TABLE). Bugs: with the root as the current
; directory DOS 47h gives "", and a second '\' is added (07431: "C:\\NAME"); and for "X:name" the
; current directory of the default drive is used (DL 0 at 07420), not drive X's.
INT21_60_TRUENAME	equ	$
	mov	es, word ptr [bp+FR_ES]	;@073E7
	mov	di, word ptr [bp+FR_DI]	;@073EA
	mov	si, word ptr [bp+FR_SI]	;@073ED
	cld	;@073F0
	mov	al, byte ptr [si+1]	;@073F1
	cmp	al, 3Ah	;@073F4
	jne	@@2	;@073F6
	lodsb	;@073F8
	nop	;@073F9
	stosb	;@073FA
	nop	;@073FB
	lodsb	;@073FC
	nop	;@073FD
	stosb	;@073FE
	nop	;@073FF
	jmp	@@3	;@07400
@@2:	mov	ah, 19h	;@07403
	call	DOS_INT21	;@07405
	add	al, 41h	;@07408
	stosb	;@0740A
	nop	;@0740B
	mov	al, 3Ah	;@0740C
	stosb	;@0740E
	nop	;@0740F
@@3:	mov	al, byte ptr [si]	;@07410
	cmp	al, 5Ch	;@07412
	je	@@4	;@07414
	mov	al, 5Ch	;@07416
	stosb	;@07418
	nop	;@07419
	push	ds	;@0741A
	push	si	;@0741B
	push	es	;@0741C
	pop	ds	;@0741D
	mov	si, di	;@0741E
	xor	dl, dl	;@07420
	mov	ah, 47h	;@07422
	call	DOS_INT21	;@07424
	pop	si	;@07427
	pop	ds	;@07428
	xor	al, al	;@07429
	mov	cx, 0FFFFh	;@0742B
	repne scasb	;@0742E
	nop	;@07430
	dec	di	;@07431
	mov	al, 5Ch	;@07432
	stosb	;@07434
	nop	;@07435
@@4:	lodsb	;@07436
	nop	;@07437
	stosb	;@07438
	nop	;@07439
	cmp	al, 0	;@0743A
	jne	@@4	;@0743C
	ret	;@0743E
; INT21_59_EXT_ERROR: INT 21h function 59h (from INT21_TABLE).
INT21_59_EXT_ERROR	equ	$
	mov	al, 5	;@0743F
	call	GET_PACKET	;@07441
	mov	word ptr es:[di+PK_REQUEST], 4	;@07444
	mov	word ptr es:[di+PK_FUNCTION], 5	;@0744A
	call	FRAME_TO_PACKET	;@07450
	call	SEND_AND_WAIT	;@07453
	call	PACKET_TO_FRAME	;@07456
	call	RELEASE_PACKET	;@07459
	ret	;@0745C
; INT21_5C_LOCK: INT 21h function 5Ch (from INT21_TABLE).
INT21_5C_LOCK	equ	$
	mov	al, 5	;@0745D
	call	GET_PACKET	;@0745F
	mov	word ptr es:[di+PK_REQUEST], 4	;@07462
	mov	word ptr es:[di+PK_FUNCTION], 4	;@07468
	call	FRAME_TO_PACKET	;@0746E
	mov	ax, word ptr [bp+FR_DI]	;@07471
	mov	word ptr es:[di+PK_DI], ax	;@07474
	mov	ax, word ptr [bp+FR_SI]	;@07478
	mov	word ptr es:[di+PK_SI], ax	;@0747B
	call	SEND_AND_WAIT	;@0747F
	call	PACKET_TO_FRAME	;@07482
	mov	ax, word ptr es:[di+PK_DI]	;@07485
	mov	word ptr [bp+FR_DI], ax	;@07489
	mov	ax, word ptr es:[di+PK_SI]	;@0748C
	mov	word ptr [bp+FR_SI], ax	;@07490
	call	RELEASE_PACKET	;@07493
	ret	;@07496
; INT21_PASS_REGISTERS: INT 21h functions 02h, 04h, 05h, 0Dh, 2Eh (from INT21_TABLE).
INT21_PASS_REGISTERS	equ	$
@@5:	mov	al, 1	;@07497
	call	GET_PACKET	;@07499
	mov	word ptr es:[di+PK_REQUEST], 4	;@0749C
	mov	word ptr es:[di+PK_FUNCTION], 2	;@074A2
	call	FRAME_TO_PACKET	;@074A8
	call	SEND_AND_WAIT	;@074AB
	ret	;@074AE
; DOS_DIRECT_CONSOLE_IO: DOS function 06h, direct console I/O. When DL is FFh (input) the call
; goes through PASS_TO_DOS so the result comes back. Otherwise the output request is sent
; without waiting for an answer.
DOS_DIRECT_CONSOLE_IO	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	dx, word ptr [bp+FR_DX]	;@074AF
	cmp	dl, 0FFh	;@074B2
	jne	@@6	;@074B5
	call	PASS_TO_DOS	;@074B7
	jmp	@@7	;@074BA
@@6:	call	@@5	;@074BD
@@7:	ret	;@074C0
; INT21_52_LIST_OF_LISTS: INT 21h function 52h (from INT21_TABLE).
INT21_52_LIST_OF_LISTS:	ret	;@074C1
; INT21_FUNC_5E_HANDLER: INT 21h function 5Eh (network machine name and printer setup). AL 0 gets
; the machine name (request 4 function 9) and copies it to DS:DX when CH is nonzero. AL 2 sends CX
; bytes of setup string from DS:SI (function 0Eh). AL 3 gets the setup string (function 0Fh) and
; copies CX bytes of it to DS:DI, not ES:DI (a bug: FR_ES is not loaded after the exchange at
; 0753A). For any other AL, PK_FUNCTION is never set, so the packet goes out with its last user's
; function number (a bug).
INT21_FUNC_5E_HANDLER:	mov	al, 5	;@074C2
	call	GET_PACKET	;@074C4
	mov	word ptr es:[di+PK_REQUEST], 4	;@074C7
	call	FRAME_TO_PACKET	;@074CD
	mov	cx, 40h	;@074D0
	call	ATTACH_BUFFER	;@074D3
	mov	ax, word ptr [bp+FR_AX]	;@074D6
	push	ax	;@074D9
	cmp	al, 0	;@074DA
	jne	@@1	;@074DC
	mov	word ptr es:[di+PK_FUNCTION], 9	;@074DE
	jmp	@@3	;@074E4
@@1:	cmp	al, 2	;@074E7
	jne	@@2	;@074E9
	mov	word ptr es:[di+PK_FUNCTION], 0Eh	;@074EB
	push	di	;@074F1
	push	si	;@074F2
	mov	di, si	;@074F3
	mov	si, word ptr [bp+FR_SI]	;@074F5
	xor	cx, cx	;@074F8
	mov	cx, word ptr [bp+FR_CX]	;@074FA
	call	COPY_BYTES	;@074FD
	pop	si	;@07500
	pop	di	;@07501
	jmp	@@3	;@07502
@@2:	cmp	al, 3	;@07505
	jne	@@3	;@07507
	mov	word ptr es:[di+PK_FUNCTION], 0Fh	;@07509
@@3:	call	SEND_AND_WAIT	;@0750F
	call	PACKET_TO_FRAME	;@07512
	pop	ax	;@07515
	cmp	al, 0	;@07516
	je	@@4	;@07518
	cmp	al, 3	;@0751A
	je	@@6	;@0751C
	jmp	@@7	;@0751E
@@4:	mov	cx, word ptr [bp+FR_CX]	;@07521
	cmp	ch, 0	;@07524
	je	@@5	;@07527
	mov	al, 0	;@07529
	call	COPY_PACKET_STRING	;@0752B
@@5:	jmp	@@7	;@0752E
@@6:	push	di	;@07531
	push	si	;@07532
	mov	al, byte ptr es:[di+PK_BUFFER]	;@07533
	call	PACKET_DATA_AREA	;@07537
	push	ds	;@0753A
	push	es	;@0753B
	pop	ds	;@0753C
	pop	es	;@0753D
	mov	di, word ptr [bp+FR_DI]	;@0753E
	xor	cx, cx	;@07541
	mov	cx, word ptr [bp+FR_CX]	;@07543
	call	COPY_BYTES	;@07546
	push	ds	;@07549
	push	es	;@0754A
	pop	ds	;@0754B
	pop	es	;@0754C
	pop	si	;@0754D
	pop	di	;@0754E
@@7:	call	RELEASE_PACKET	;@0754F
	ret	;@07552
; INT21_5F_REDIRECTION: INT 21h function 5Fh (from INT21_TABLE).
INT21_5F_REDIRECTION:	mov	al, 5	;@07553
	call	GET_PACKET	;@07555
	mov	word ptr es:[di+PK_REQUEST], 4	;@07558
	mov	word ptr es:[di+PK_FUNCTION], 10h	;@0755E
	call	FRAME_TO_PACKET	;@07564
	mov	ax, word ptr [bp+FR_AX]	;@07567
	push	ax	;@0756A
	push	di	;@0756B
	xor	cx, cx	;@0756C
	mov	cx, 80h	;@0756E
	call	ATTACH_BUFFER	;@07571
	mov	di, si	;@07574
	mov	si, word ptr [bp+FR_SI]	;@07576
	call	COPY_BYTES	;@07579
	pop	di	;@0757C
	mov	ax, word ptr [bp+FR_AX]	;@0757D
	cmp	al, 4	;@07580
	jge	@@1	;@07582
	push	di	;@07584
	push	ds	;@07585
	xor	cx, cx	;@07586
	mov	cx, 80h	;@07588
	call	ATTACH_BUFFER_2	;@0758B
	mov	di, si	;@0758E
	mov	si, word ptr [bp+FR_DI]	;@07590
	mov	ds, word ptr [bp+FR_ES]	;@07593
	call	COPY_BYTES	;@07596
	pop	ds	;@07599
	pop	di	;@0759A
@@1:	call	SEND_AND_WAIT	;@0759B
	call	PACKET_TO_FRAME	;@0759E
	pop	ax	;@075A1
	cmp	al, 2	;@075A2
	je	@@2	;@075A4
	jmp	@@3	;@075A6
@@2:	push	di	;@075A9
	mov	al, byte ptr es:[di+PK_BUFFER]	;@075AA
	call	PACKET_DATA_AREA	;@075AE
	push	ds	;@075B1
	push	es	;@075B2
	pop	ds	;@075B3
	pop	es	;@075B4
	mov	di, word ptr [bp+FR_SI]	;@075B5
	xor	cx, cx	;@075B8
	mov	cx, 80h	;@075BA
	call	COPY_BYTES	;@075BD
	push	ds	;@075C0
	push	es	;@075C1
	pop	ds	;@075C2
	pop	es	;@075C3
	pop	di	;@075C4
	push	di	;@075C5
	mov	al, byte ptr es:[di+PK_BUFFER_2]	;@075C6
	call	PACKET_DATA_AREA	;@075CA
	push	ds	;@075CD
	push	es	;@075CE
	pop	ds	;@075CF
	pop	es	;@075D0
	mov	es, word ptr [bp+FR_ES]	;@075D1
	mov	di, word ptr [bp+FR_DI]	;@075D4
	xor	cx, cx	;@075D7
	mov	cx, 80h	;@075D9
	call	COPY_BYTES	;@075DC
	push	ds	;@075DF
	push	es	;@075E0
	pop	ds	;@075E1
	pop	es	;@075E2
	pop	di	;@075E3
@@3:	call	RELEASE_PACKET	;@075E4
	ret	;@075E7

; NOP_ROUTINE: does nothing; then the request senders that follow.
NOP_ROUTINE:	push	ax	;@075E8
	push	di	;@075E9
	pop	di	;@075EA
	pop	ax	;@075EB
	ret	;@075EC
; INT21_F5: INT 21h function F5h (from INT21_EXT_TABLE).
INT21_F5	equ	$
	mov	bx, word ptr [bp+FR_BX]	;@075ED
	mov	al, 1	;@075F0
	call	GET_PACKET	;@075F2
@@1:	cmp	bx, 0	;@075F5
	je	@@2	;@075F8
	mov	word ptr es:[di+PK_REQUEST], 3	;@075FA
	mov	byte ptr es:[di+PK_FLAGS], 1	;@07600
	call	SEND_AND_WAIT	;@07605
	dec	bx	;@07608
	jmp	@@1	;@07609
@@2:	call	RELEASE_PACKET	;@0760B
	ret	;@0760E
; SET_MSW_FPU_BITS: Loads the machine status word with its MP and EM bits (bits 1 and 2) taken
; from the caller's AX and the other bits kept. It clears the caller's CF.
SET_MSW_FPU_BITS:	smsw	ax	;@0760F
	mov	bx, word ptr [bp+FR_AX]	;@07612
	and	ax, 0FFF9h	;@07615
	and	bx, 6	;@07618
	or	ax, bx	;@0761B
	lmsw	ax	;@0761D
	and	word ptr [bp+FR_FLAGS], -2	;@07620
	ret	;@07624
; INT21_F6: INT 21h function F6h (from INT21_EXT_TABLE): the name table service
; (NAME_TABLE_REQUEST), called far through selector 100h (KSTUBS as code, as the IDT gates to
; INT_STUBS use it) as the INT 21h frame stands.
INT21_F6:	db	9Ah	; call far 100h:NAME_TABLE_REQUEST	;@07625
	dw	offset NAME_TABLE_REQUEST, 100h
	ret	;@0762A
	db	0, 0, 0, 0, 0	;@0762B
JTT_TARGET	equ	-4	; JUMP_TO_TASK: the far pointer jumped or called through: offset 0, then the TSS selector
; JUMP_TO_TASK: a task switch to the TSS AX by a far jump, after DESCRIPTOR_NOT_BUSY has cleared its
; busy bit (and set DOS's PSP to the task's real mode PSP). The code after the jump runs only if
; the kernel's task is resumed here, which is an error: trace 4Eh, then a breakpoint when tracing
; is on, else trace 53h and ABORT_TO_KERNEL. After the breakpoint it falls into unlabelled code
; (07661) that calls the task AX as a nested task and, on the return, clears the busy bit of the
; task then current.
JUMP_TO_TASK:	push	bp	;@07630
	mov	bp, sp	;@07631
	sub	sp, 4	;@07633
	call	DESCRIPTOR_NOT_BUSY	;@07636
	mov	word ptr [bp+JTT_TARGET], 0	;@07639
	mov	word ptr [bp+JTT_TARGET+2], ax	;@0763E
	jmp	dword ptr [bp+JTT_TARGET]	;@07641
	push	0	;@07644
	push	4Eh	;@07646
	call	SEND_TRACE	;@07648
	add	sp, 4	;@0764B
	call	TRACE_ENABLED	;@0764E
	jb	@@1	;@07651
	push	0	;@07653
	push	53h	;@07655
	call	SEND_TRACE	;@07657
	add	sp, 4	;@0765A
	jmp	ABORT_TO_KERNEL	;@0765D
@@1:	int	3	;@07660
	push	ax	;@07661
	push	bx	;@07662
	push	es	;@07663
	push	bp	;@07664
	mov	bp, sp	;@07665
	sub	sp, 4	;@07667
	call	DESCRIPTOR_NOT_BUSY	;@0766A
	xor	bx, bx	;@0766D
	mov	word ptr [bp+JTT_TARGET], bx	;@0766F
	mov	word ptr [bp+JTT_TARGET+2], ax	;@07672
	call	dword ptr [bp+JTT_TARGET]	;@07675
	str	ax	;@07678
	call	DESCRIPTOR_NOT_BUSY	;@0767B
	mov	sp, bp	;@0767E
	pop	bp	;@07680
	pop	es	;@07681
	pop	bx	;@07682
	pop	ax	;@07683
	ret	;@07684

; DESCRIPTOR_NOT_BUSY: the busy bit of the TSS descriptor AX cleared (so it can be jumped to or
; loaded) and, unless the task is TASK_SPECIAL, DOS's current PSP set to the task's real mode PSP
; (SET_DOS_PSP with TASK_REAL_PSP; none when 0).
DESCRIPTOR_NOT_BUSY:	push	ax	;@07685
	push	bx	;@07686
	push	ds	;@07687
	push	es	;@07688
	push	si	;@07689
	push	cx	;@0768A
	mov	cx, ax	;@0768B
	call	DESCRIPTOR_ADDRESS	;@0768D
	pop	cx	;@07690
	and	byte ptr [si+D_ACCESS], 0FDh	;@07691
	call	TASK_DATA_OF	;@07695
	mov	es, word ptr cs:SEL_COMM_AREA	;@07698
	cmp	byte ptr ds:[TASK_SPECIAL], 0	;@0769D
	je	@@1	;@076A2
	jmp	@@2	;@076A4
@@1:	mov	bx, word ptr ds:[TASK_REAL_PSP]	;@076A7
	call	SET_DOS_PSP	;@076AB
@@2:	pop	si	;@076AE
	pop	es	;@076AF
	pop	ds	;@076B0
	pop	bx	;@076B1
	pop	ax	;@076B2
	ret	;@076B3

; TASK_DTA, TASK_ENVIRONMENT, TASK_PSP: the current task's DTA (DS:SI), environment and PSP
; selectors.
TASK_DTA:	push	ax	;@076B4
	push	es	;@076B5
	mov	es, word ptr cs:SEL_COMM_AREA	;@076B6
	call	TASK_DATA	;@076BB
	mov	ax, word ptr ds:[TASK_DTA_SEL]	;@076BE
	mov	si, word ptr ds:[TASK_DTA_OFF]	;@076C1
	mov	ds, ax	;@076C5
	pop	es	;@076C7
	pop	ax	;@076C8
	ret	;@076C9

; SET_TASK_DTA: the current task's DTA set to DS:SI (TASK_DTA_SEL, TASK_DTA_OFF). For a
; TASK_SPECIAL task the segment is first copied into LDT entry 13h (MAKE_SELECTOR: DS's base, 64K,
; access 92h, the default size bit) and the DTA kept as 9Fh:SI. (It was named CHECK_TASK_SEGMENT.)
SET_TASK_DTA:	push	ax	;@076CA
	push	es	;@076CB
	push	ds	;@076CC
	mov	es, word ptr cs:SEL_COMM_AREA	;@076CD
	mov	ax, ds	;@076D2
	call	TASK_DATA	;@076D4
	cmp	byte ptr ds:[TASK_SPECIAL], 0	;@076D7
	je	@@1	;@076DC
	push	bx	;@076DE
	push	cx	;@076DF
	push	si	;@076E0
	push	ds	;@076E1
	mov	cx, ax	;@076E2
	call	DESCRIPTOR_ADDRESS	;@076E4
	mov	bx, word ptr [si+D_BASE_LO]	;@076E7
	mov	al, byte ptr [si+D_BASE_MID]	;@076EA
	mov	ah, byte ptr [si+D_BASE_HI]	;@076ED
	pop	ds	;@076F0
	push	13h	;@076F1
	push	10h	;@076F3
	push	ax	;@076F5
	push	bx	;@076F6
	push	1	;@076F7
	push	0	;@076F9
	push	92h	;@076FB
	push	1	;@076FE
	call	MAKE_SELECTOR	;@07700
	pop	si	;@07703
	pop	cx	;@07704
	pop	bx	;@07705
	mov	ax, 9Fh	;@07706
@@1:	mov	word ptr ds:[TASK_DTA_SEL], ax	;@07709
	mov	word ptr ds:[TASK_DTA_OFF], si	;@0770C
	pop	ds	;@07710
	pop	es	;@07711
	pop	ax	;@07712
	ret	;@07713
; TASK_ENVIRONMENT: the current task's environment selector in AX (SI 0).
TASK_ENVIRONMENT:	push	es	;@07714
	push	ds	;@07715
	mov	es, word ptr cs:SEL_COMM_AREA	;@07716
	call	TASK_DATA	;@0771B
	mov	ax, word ptr ds:[TASK_ENV_SEL]	;@0771E
	xor	si, si	;@07721
	pop	ds	;@07723
	pop	es	;@07724
	ret	;@07725
; TASK_PSP: the current task's PSP selector in AX.
TASK_PSP:	push	es	;@07726
	push	ds	;@07727
	mov	es, word ptr cs:SEL_COMM_AREA	;@07728
	call	TASK_DATA	;@0772D
	mov	ax, word ptr ds:[TASK_PSP_SEL]	;@07730
	pop	ds	;@07733
	pop	es	;@07734
	ret	;@07735

; TASK_DATA, TASK_LDT_DATA, TASK_GDT_ALIAS, TASK_DATA_OF: the data segment of the current task (its
; TSS selector + 8), its LDT alias, its GDT alias; the data of the task AX.
TASK_DATA:	push	ax	;@07736
	str	ax	;@07737
	add	ax, 8	;@0773A
	mov	ds, ax	;@0773D
	pop	ax	;@0773F
	ret	;@07740
; TASK_LDT_DATA: DS = the current task's LDT alias (TASK_LDT_ALIAS).
TASK_LDT_DATA:	push	ax	;@07741
	str	ax	;@07742
	add	ax, 8	;@07745
	mov	ds, ax	;@07748
	mov	ds, word ptr ds:[TASK_LDT_ALIAS]	;@0774A
	pop	ax	;@0774E
	ret	;@0774F
; TASK_GDT_ALIAS: ES = the current task's second descriptor table (TASK_GDT_ALIAS_SEL).
TASK_GDT_ALIAS:	push	ax	;@07750
	str	ax	;@07751
	add	ax, 8	;@07754
	mov	es, ax	;@07757
	mov	es, word ptr es:[TASK_GDT_ALIAS_SEL]	;@07759
	pop	ax	;@0775E
	ret	;@0775F
; TASK_DATA_OF: DS = the block of the task whose TSS selector is AX (AX plus 8).
TASK_DATA_OF:	push	ax	;@07760
	add	ax, 8	;@07761
	mov	ds, ax	;@07764
	pop	ax	;@07766
	ret	;@07767
	mov	ds, ax	;@07768
	mov	ds, word ptr ds:[TASK_LDT_ALIAS]	;@0776A
	ret	;@0776E
	mov	es, ax	;@0776F
	mov	es, word ptr es:[TASK_GDT_ALIAS_SEL]	;@07771
	ret	;@07776

CT_TSS	equ	-2	; CREATE_TASK: the new TSS selector (ALLOC_TSS)
CT_DATA	equ	-4	; the new task's data selector (its TASK_BLOCK)
CT_JUMP	equ	-8	; the far pointer to the new TSS (offset 0) jumped through
; CREATE_TASK: a new task made and made current: a task block (ALLOC_TSS) and its LDT
; (ALLOC_TASK_LDT, stored in T_LDT). Then the current TSS is made not busy, TR is loaded with the
; new TSS, and a far jump through it stores the registers into the new TSS and goes on as the new
; task (077CA). Returns AX the new TSS and BX its data selector, no carry; carry on failure (a
; bug: when ALLOC_TASK_LDT fails, the task block and GDT entries ALLOC_TSS took are not given
; back, 07795).
CREATE_TASK:	push	ds	;@07777
	push	si	;@07778
	push	bp	;@07779
	mov	bp, sp	;@0777A
	sub	sp, 8	;@0777C
	call	ALLOC_TSS	;@0777F
	jae	@@1	;@07782
	jmp	@@3	;@07784
@@1:	mov	word ptr [bp+CT_TSS], ax	;@07787
	mov	word ptr [bp+CT_DATA], bx	;@0778A
	mov	ds, word ptr [bp+CT_DATA]	;@0778D
	call	ALLOC_TASK_LDT	;@07790
	jae	@@2	;@07793
	jmp	@@3	;@07795
@@2:	mov	word ptr ds:[T_LDT], ax	;@07798
	str	ax	;@0779B
	push	cx	;@0779E
	mov	cx, ax	;@0779F
	call	DESCRIPTOR_ADDRESS	;@077A1
	pop	cx	;@077A4
	mov	al, byte ptr [si+D_ACCESS]	;@077A5
	and	al, 0FDh	;@077A8
	mov	byte ptr [si+D_ACCESS], al	;@077AA
	xor	ax, ax	;@077AD
	mov	word ptr [bp+CT_JUMP], ax	;@077AF
	mov	ax, word ptr [bp+CT_TSS]	;@077B2
	mov	word ptr [bp+CT_JUMP+2], ax	;@077B5
	ltr	ax	;@077B8
	push	cx	;@077BB
	mov	cx, ax	;@077BC
	call	DESCRIPTOR_ADDRESS	;@077BE
	pop	cx	;@077C1
	mov	al, byte ptr [si+D_ACCESS]	;@077C2
	and	al, 0FDh	;@077C5
	mov	byte ptr [si+D_ACCESS], al	;@077C7
	jmp	dword ptr [bp+CT_JUMP]	; TR is already the new TSS (ltr above), so this jump stores the registers into it and loads them back: the code goes on at 077CE as the new task, whose TSS is now filled	;@077CA
	db	90h	;@077CD
	mov	ax, word ptr [bp+CT_TSS]	;@077CE
	mov	bx, word ptr [bp+CT_DATA]	;@077D1
	clc	;@077D4
@@3:	mov	sp, bp	;@077D5
	pop	bp	;@077D7
	pop	si	;@077D8
	pop	ds	;@077D9
	ret	;@077DA

; TASK_STACK: SS:SP switched to the current task's stack: its saved T_SS:T_SP when T_SS is the
; task's own block, else its ring 0 stack T_SS0:T_SP0. DS is left the task's block (TASK_DATA); AX
; is lost (it carries the return address across).
TASK_STACK:	call	TASK_DATA	;@077DB
	mov	ax, ds	;@077DE
	cmp	ax, word ptr ds:[T_SS]	;@077E0
	jne	@@1	;@077E4
	pop	ax	;@077E6
	mov	ss, word ptr ds:[T_SS]	;@077E7
	mov	sp, word ptr ds:[T_SP]	;@077EB
	jmp	@@2	;@077EF
@@1:	pop	ax	;@077F2
	mov	ss, word ptr ds:[T_SS0]	;@077F3
	mov	sp, word ptr ds:[T_SP0]	;@077F7
@@2:	push	ax	;@077FB
	ret	;@077FC

R0_IP	equ	-0Ah	; the task's IP
R0_CS	equ	-8	; its CS
R0_FLAGS	equ	-6	; its flags
R0_SP	equ	-4	; its SP
R0_SS	equ	-2	; its SS
; R0_*: the interrupt frame a ring 3 task leaves at the top of its ring 0 stack, as offsets from T_SP0.
; TASK_OUTER_STACK: the task's outer SS (in DS), SP (BX) and flags (DX), from the frame on its ring 0
; stack; the code after it sets the same three.
TASK_OUTER_STACK:	push	cx	;@077FD
	xor	ax, ax	;@077FE
	xor	bx, bx	;@07800
	mov	bx, word ptr ds:[T_SP0]	;@07802
	mov	ax, word ptr ss:[bx+R0_SS]	;@07806
	mov	ds, ax	;@0780A
	mov	dx, word ptr ss:[bx+R0_FLAGS]	;@0780C
	mov	bx, word ptr ss:[bx+R0_SP]	;@07810
	pop	cx	;@07814
	ret	;@07815
	push	bx	;@07816
	mov	bx, word ptr ds:[T_SP0]	;@07817
	mov	word ptr ss:[bx+R0_SS], ax	;@0781B
	pop	word ptr ss:[bx+R0_SP]	;@0781F
	mov	word ptr ss:[bx+R0_FLAGS], dx	;@07823
	ret	;@07827

SLT_TSS	equ	-2	; SELECT_TASK: the TSS selector to load
SLT_DS	equ	-4	; the caller's DS, given back (0 if it was an LDT selector)
SLT_ES	equ	-6	; the caller's ES, likewise
; SELECT_TASK: the task AX made the current one: unless it already is, the busy bits of the current
; and the new TSS are cleared and TR is loaded with AX, so TASK_DATA and the rest find its block.
; The LDT is not loaded (LOAD_TASK_LDT usually follows). DS and ES are given back, but as 0 when
; they held LDT selectors.
SELECT_TASK:	push	ax	;@07828
	push	bx	;@07829
	push	si	;@0782A
	push	bp	;@0782B
	mov	bp, sp	;@0782C
	sub	sp, 6	;@0782E
	mov	word ptr [bp+SLT_TSS], ax	;@07831
	mov	word ptr [bp+SLT_DS], ds	;@07834
	mov	word ptr [bp+SLT_ES], es	;@07837
	mov	es, word ptr cs:SEL_COMM_AREA	;@0783A
	str	bx	;@0783F
	cmp	ax, bx	;@07842
	jne	@@1	;@07844
	jmp	@@4	;@07846
@@1:	xor	ax, ax	;@07849
	test	word ptr [bp+SLT_DS], 4	;@0784B
	je	@@2	;@07850
	mov	word ptr [bp+SLT_DS], ax	;@07852
@@2:	test	word ptr [bp+SLT_ES], 4	;@07855
	je	@@3	;@0785A
	mov	word ptr [bp+SLT_ES], ax	;@0785C
@@3:	push	cx	;@0785F
	mov	cx, bx	;@07860
	call	DESCRIPTOR_ADDRESS	;@07862
	pop	cx	;@07865
	and	byte ptr [si+D_ACCESS], 0FDh	;@07866
	push	cx	;@0786A
	mov	cx, word ptr [bp+SLT_TSS]	;@0786B
	call	DESCRIPTOR_ADDRESS	;@0786E
	pop	cx	;@07871
	and	byte ptr [si+D_ACCESS], 0FDh	;@07872
	ltr	word ptr [bp+SLT_TSS]	;@07876
@@4:	mov	ds, word ptr [bp+SLT_DS]	;@0787A
	mov	es, word ptr [bp+SLT_ES]	;@0787D
	mov	sp, bp	;@07880
	pop	bp	;@07882
	pop	si	;@07883
	pop	bx	;@07884
	pop	ax	;@07885
	ret	;@07886
	ret	;@07887
@@5:	ret	; (a third ret, not reached)	;@07888

; LOAD_TASK_LDT: the current task's LDT loaded.
LOAD_TASK_LDT:	push	ds	;@07889
	call	TASK_DATA	;@0788A
	lldt	word ptr ds:[T_LDT]	;@0788D
	pop	ds	;@07892
	ret	;@07893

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
ALLOC_TSS:	push	ds	;@07894
	push	es	;@07895
	push	si	;@07896
	push	di	;@07897
	push	bp	;@07898
	mov	bp, sp	;@07899
	sub	sp, 8	;@0789B
	xor	ax, ax	;@0789E
	mov	word ptr [bp+ATS_BASE], ax	;@078A0
	mov	word ptr [bp+ATS_BASE+2], ax	;@078A3
	mov	word ptr [bp+ATS_TSS], ax	;@078A6
	mov	word ptr [bp+ATS_DATA], ax	;@078A9
	mov	es, word ptr cs:SEL_COMM_AREA	;@078AC
	xor	ax, ax	;@078B1
	mov	bx, 5CFh	;@078B3
	call	ALLOC_MAPPED	;@078B6
	cmp	ax, 0	;@078B9
	je	@@1	;@078BC
	jmp	@@4	;@078BE
@@1:	mov	ax, cx	;@078C1
	mov	bx, dx	;@078C3
	mov	word ptr [bp+ATS_BASE], bx	;@078C5
	mov	word ptr [bp+ATS_BASE+2], ax	;@078C8
	mov	cx, 2	;@078CB
	call	FIND_FREE_GDT	;@078CE
	jae	@@2	;@078D1
	jmp	@@4	;@078D3
@@2:	mov	word ptr [bp+ATS_TSS], ax	;@078D6
	add	ax, 8	;@078D9
	mov	word ptr [bp+ATS_DATA], ax	;@078DC
	push	cx	;@078DF
	mov	cx, word ptr [bp+ATS_DATA]	;@078E0
	call	DESCRIPTOR_ADDRESS	;@078E3
	pop	cx	;@078E6
	push	ds	;@078E7
	pop	es	;@078E8
	mov	di, si	;@078E9
	push	cx	;@078EB
	mov	cx, word ptr [bp+ATS_TSS]	;@078EC
	call	DESCRIPTOR_ADDRESS	;@078EF
	pop	cx	;@078F2
	xor	ax, ax	;@078F3
	mov	byte ptr [si+D_LIMIT_HI], al	;@078F5
	mov	byte ptr es:[di+D_LIMIT_HI], al	;@078F8
	mov	byte ptr [si+D_ACCESS], 81h	;@078FC
	mov	byte ptr es:[di+D_ACCESS], 92h	;@07900
	mov	bx, word ptr [bp+ATS_BASE]	;@07905
	mov	ax, word ptr [bp+ATS_BASE+2]	;@07908
	mov	word ptr [si+D_BASE_LO], bx	;@0790B
	mov	byte ptr [si+D_BASE_MID], al	;@0790E
	mov	byte ptr [si+D_BASE_HI], ah	;@07911
	mov	word ptr es:[di+D_BASE_LO], bx	;@07914
	mov	byte ptr es:[di+D_BASE_MID], al	;@07918
	mov	byte ptr es:[di+D_BASE_HI], ah	;@0791C
	xor	ax, ax	;@07920
	mov	bx, 5CFh	;@07922
	call	SET_DESCRIPTOR_LIMIT	;@07925
	push	ds	;@07928
	push	es	;@07929
	pop	ds	;@0792A
	pop	es	;@0792B
	xchg	si, di	;@0792C
	call	SET_DESCRIPTOR_LIMIT	;@0792E
	push	ds	;@07931
	push	es	;@07932
	pop	ds	;@07933
	pop	es	;@07934
	xchg	si, di	;@07935
	mov	ax, word ptr [bp+ATS_DATA]	;@07937
	mov	ds, ax	;@0793A
	mov	word ptr ds:[TASK_DATA_SELECTOR], ax	;@0793C
	mov	byte ptr ds:[TASK_KIND], 6	;@0793F
	xor	bx, bx	;@07944
	mov	bx, 5C4h	;@07946
	mov	word ptr ds:[T_SS0], ax	;@07949
	mov	word ptr ds:[T_SP0], bx	;@0794C
	mov	word ptr ds:[T_SS], ax	;@07950
	mov	word ptr ds:[T_SP], bx	;@07953
	mov	ax, word ptr [bp+ATS_TSS]	;@07957
	call	SET_TASK_STACK	;@0795A
	mov	byte ptr ds:[TASK_TWO_BYTES], 79h	;@0795D
	mov	byte ptr ds:[TASK_TWO_BYTES+1], 79h	;@07962
	sidt	fword ptr ds:[TASK_IDT_REGISTER]	;@07967
	mov	ax, 60h	;@0796C
	mov	word ptr ds:[TASK_IDT_SELECTOR], ax	;@0796F
	mov	es, word ptr cs:SEL_COMM_AREA	;@07972
	mov	bx, word ptr es:[COMM_EXT_MEM_TOP]	;@07977
	mov	ax, word ptr es:[COMM_EXT_MEM_TOP+2]	;@0797C
	push	cx	;@07980
	mov	cl, 4	;@07981
	call	SHL_32_B	;@07983
	pop	cx	;@07986
	mov	word ptr ds:[TASK_MEMORY_TOP], bx	;@07987
	mov	word ptr ds:[TASK_MEMORY_TOP+2], ax	;@0798B
	mov	ax, word ptr [bp+ATS_TSS]	;@0798E
	mov	bx, word ptr [bp+ATS_DATA]	;@07991
	clc	;@07994
@@3:	mov	sp, bp	;@07995
	pop	bp	;@07997
	pop	di	;@07998
	pop	si	;@07999
	pop	es	;@0799A
	pop	ds	;@0799B
	ret	;@0799C
@@4:	push	ax	;@0799D
	mov	es, word ptr cs:SEL_COMM_AREA	;@0799E
	mov	ax, word ptr [bp+ATS_TSS]	;@079A3
	call	CLEAR_ACCESS	;@079A6
	mov	ax, word ptr [bp+ATS_DATA]	;@079A9
	call	CLEAR_ACCESS	;@079AC
	mov	bx, word ptr [bp+ATS_BASE]	;@079AF
	mov	ax, word ptr [bp+ATS_BASE+2]	;@079B2
	mov	cx, ax	;@079B5
	or	cx, bx	;@079B7
	je	@@5	;@079B9
	xor	cx, cx	;@079BB
	mov	dx, 5CFh	;@079BD
	call	FREE_IF_ANY	;@079C0
@@5:	pop	ax	;@079C3
	stc	;@079C4
	jmp	@@3	;@079C5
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
; carry on failure (trace 45h when the tables would be 64K or more), with what was taken given
; back.
ALLOC_TASK_LDT:	push	es	;@079C7
	push	si	;@079C8
	push	di	;@079C9
	push	bp	;@079CA
	mov	bp, sp	;@079CB
	sub	sp, 14h	;@079CD
	xor	ax, ax	;@079D0
	mov	word ptr [bp+ATL_LDT_BASE], ax	;@079D2
	mov	word ptr [bp+ATL_LDT_BASE+2], ax	;@079D5
	mov	word ptr [bp+ATL_LDT_SEL], ax	;@079D8
	mov	word ptr [bp+ATL_ALIAS_SEL], ax	;@079DB
	mov	word ptr [bp+ATL_GDT_BASE], ax	;@079DE
	mov	word ptr [bp+ATL_GDT_BASE+2], ax	;@079E1
	mov	word ptr [bp+ATL_GDT_SEL], ax	;@079E4
	mov	word ptr [bp+ATL_TASK_DS], ds	;@079E7
	mov	es, word ptr cs:SEL_COMM_AREA	;@079EA
	push	ds	;@079EF
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@079F0
	mov	bx, word ptr ds:[LDT_ENTRY_COUNT]	;@079F5
	pop	ds	;@079F9
	mov	al, 3	;@079FA
	call	SHL_32	;@079FC
	mov	word ptr [bp+ATL_SIZE], bx	;@079FF
	mov	word ptr [bp+ATL_SIZE+2], ax	;@07A02
	call	ALLOC_MAPPED	;@07A05
	cmp	ax, 0	;@07A08
	je	@@1	;@07A0B
	jmp	@@6	;@07A0D
@@1:	mov	ax, cx	;@07A10
	mov	bx, dx	;@07A12
	mov	word ptr [bp+ATL_LDT_BASE], bx	;@07A14
	mov	word ptr [bp+ATL_LDT_BASE+2], ax	;@07A17
	mov	bx, word ptr [bp+ATL_SIZE]	;@07A1A
	mov	ax, word ptr [bp+ATL_SIZE+2]	;@07A1D
	call	ALLOC_MAPPED	;@07A20
	cmp	ax, 0	;@07A23
	je	@@2	;@07A26
	jmp	@@6	;@07A28
@@2:	mov	ax, cx	;@07A2B
	mov	bx, dx	;@07A2D
	mov	word ptr [bp+ATL_GDT_BASE], bx	;@07A2F
	mov	word ptr [bp+ATL_GDT_BASE+2], ax	;@07A32
	mov	cx, 3	;@07A35
	call	FIND_FREE_GDT	;@07A38
	jae	@@3	;@07A3B
	jmp	@@6	;@07A3D
@@3:	mov	word ptr [bp+ATL_LDT_SEL], ax	;@07A40
	add	ax, 8	;@07A43
	mov	word ptr [bp+ATL_ALIAS_SEL], ax	;@07A46
	add	ax, 8	;@07A49
	mov	word ptr [bp+ATL_GDT_SEL], ax	;@07A4C
	push	cx	;@07A4F
	mov	cx, word ptr [bp+ATL_ALIAS_SEL]	;@07A50
	call	DESCRIPTOR_ADDRESS	;@07A53
	pop	cx	;@07A56
	push	ds	;@07A57
	pop	es	;@07A58
	mov	di, si	;@07A59
	push	cx	;@07A5B
	mov	cx, word ptr [bp+ATL_LDT_SEL]	;@07A5C
	call	DESCRIPTOR_ADDRESS	;@07A5F
	pop	cx	;@07A62
	xor	ax, ax	;@07A63
	mov	byte ptr [si+D_LIMIT_HI], al	;@07A65
	mov	byte ptr es:[di+D_LIMIT_HI], al	;@07A68
	mov	bx, word ptr [bp+ATL_LDT_BASE]	;@07A6C
	mov	ax, word ptr [bp+ATL_LDT_BASE+2]	;@07A6F
	mov	word ptr [si+D_BASE_LO], bx	;@07A72
	mov	byte ptr [si+D_BASE_MID], al	;@07A75
	mov	byte ptr [si+D_BASE_HI], ah	;@07A78
	mov	word ptr es:[di+D_BASE_LO], bx	;@07A7B
	mov	byte ptr es:[di+D_BASE_MID], al	;@07A7F
	mov	byte ptr es:[di+D_BASE_HI], ah	;@07A83
	mov	bx, word ptr [bp+ATL_SIZE]	;@07A87
	mov	ax, word ptr [bp+ATL_SIZE+2]	;@07A8A
	call	SET_DESCRIPTOR_LIMIT	;@07A8D
	push	ds	;@07A90
	push	es	;@07A91
	pop	ds	;@07A92
	pop	es	;@07A93
	xchg	si, di	;@07A94
	call	SET_DESCRIPTOR_LIMIT	;@07A96
	push	ds	;@07A99
	push	es	;@07A9A
	pop	ds	;@07A9B
	pop	es	;@07A9C
	xchg	si, di	;@07A9D
	mov	byte ptr [si+D_ACCESS], 82h	;@07A9F
	mov	byte ptr es:[di+D_ACCESS], 92h	;@07AA3
	push	cx	;@07AA8
	mov	cx, word ptr [bp+ATL_GDT_SEL]	;@07AA9
	call	DESCRIPTOR_ADDRESS	;@07AAC
	pop	cx	;@07AAF
	xor	ax, ax	;@07AB0
	mov	byte ptr [si+D_LIMIT_HI], al	;@07AB2
	mov	bx, word ptr [bp+ATL_GDT_BASE]	;@07AB5
	mov	ax, word ptr [bp+ATL_GDT_BASE+2]	;@07AB8
	mov	word ptr [si+D_BASE_LO], bx	;@07ABB
	mov	byte ptr [si+D_BASE_MID], al	;@07ABE
	mov	byte ptr [si+D_BASE_HI], ah	;@07AC1
	mov	bx, word ptr [bp+ATL_SIZE]	;@07AC4
	mov	ax, word ptr [bp+ATL_SIZE+2]	;@07AC7
	call	SET_DESCRIPTOR_LIMIT	;@07ACA
	mov	byte ptr [si+D_ACCESS], 92h	;@07ACD
	mov	bx, word ptr [bp+ATL_SIZE]	;@07AD1
	mov	ax, word ptr [bp+ATL_SIZE+2]	;@07AD4
	cmp	ax, 0	;@07AD7
	je	@@4	;@07ADA
	push	0	;@07ADC
	push	45h	;@07ADE
	call	SEND_TRACE	;@07AE0
	add	sp, 4	;@07AE3
	jmp	@@6	;@07AE6
@@4:	xor	cx, cx	;@07AE9
	mov	cx, bx	;@07AEB
	mov	ds, word ptr [bp+ATL_ALIAS_SEL]	;@07AED
	push	ds	;@07AF0
	pop	es	;@07AF1
	xor	di, di	;@07AF2
	xor	ax, ax	;@07AF4
	call	FILL_BYTES	;@07AF6
	mov	bx, word ptr [bp+ATL_SIZE]	;@07AF9
	mov	ax, word ptr [bp+ATL_SIZE+2]	;@07AFC
	xor	cx, cx	;@07AFF
	mov	cx, bx	;@07B01
	mov	ax, word ptr [bp+ATL_GDT_SEL]	;@07B03
	mov	ds, ax	;@07B06
	push	ds	;@07B08
	pop	es	;@07B09
	xor	di, di	;@07B0A
	xor	ax, ax	;@07B0C
	call	FILL_BYTES	;@07B0E
	mov	ds, word ptr [bp+ATL_TASK_DS]	;@07B11
	mov	ax, word ptr [bp+ATL_ALIAS_SEL]	;@07B14
	mov	word ptr ds:[TASK_LDT_ALIAS], ax	;@07B17
	mov	ax, word ptr [bp+ATL_GDT_SEL]	;@07B1A
	mov	word ptr ds:[TASK_GDT_ALIAS_SEL], ax	;@07B1D
	mov	ax, word ptr [bp+ATL_LDT_SEL]	;@07B20
	clc	;@07B23
@@5:	mov	sp, bp	;@07B24
	pop	bp	;@07B26
	pop	di	;@07B27
	pop	si	;@07B28
	pop	es	;@07B29
	ret	;@07B2A
@@6:	mov	es, word ptr cs:SEL_COMM_AREA	;@07B2B
	push	ax	;@07B30
	mov	ax, word ptr [bp+ATL_LDT_SEL]	;@07B31
	call	CLEAR_ACCESS	;@07B34
	mov	ax, word ptr [bp+ATL_GDT_SEL]	;@07B37
	call	CLEAR_ACCESS	;@07B3A
	mov	ax, word ptr [bp+ATL_ALIAS_SEL]	;@07B3D
	call	CLEAR_ACCESS	;@07B40
	mov	bx, word ptr [bp+ATL_LDT_BASE]	;@07B43
	mov	ax, word ptr [bp+ATL_LDT_BASE+2]	;@07B46
	mov	cx, ax	;@07B49
	or	cx, bx	;@07B4B
	je	@@7	;@07B4D
	mov	cx, word ptr [bp+ATL_SIZE+2]	;@07B4F
	mov	dx, word ptr [bp+ATL_SIZE]	;@07B52
	call	FREE_IF_ANY	;@07B55
@@7:	mov	bx, word ptr [bp+ATL_GDT_BASE]	;@07B58
	mov	ax, word ptr [bp+ATL_GDT_BASE+2]	;@07B5B
	mov	cx, ax	;@07B5E
	or	cx, bx	;@07B60
	je	@@8	;@07B62
	mov	cx, word ptr [bp+ATL_SIZE+2]	;@07B64
	mov	dx, word ptr [bp+ATL_SIZE]	;@07B67
	call	FREE_IF_ANY	;@07B6A
@@8:	pop	ax	;@07B6D
	stc	;@07B6E
	jmp	@@5	;@07B6F

SWT_TASK	equ	-2	; DESTROY_TASK: the task AX, whose selectors and memory are freed
SWT_PREV	equ	-4	; the task current on entry, made current again at the end
; DESTROY_TASK: the task AX disposed of: its LDT entries, real mode PSP, LDT alias, GDT alias, LDT, TSS
; and data pages freed, then the previous task made current again (BASE_REQUEST_1C ends a task so).
DESTROY_TASK:	push	bx	;@07B71
	push	cx	;@07B72
	push	dx	;@07B73
	push	bp	;@07B74
	mov	bp, sp	;@07B75
	sub	sp, 8	;@07B77
	mov	word ptr [bp+SWT_TASK], ax	;@07B7A
	str	word ptr [bp+SWT_PREV]	;@07B7D
	call	SELECT_TASK	;@07B81
	call	LOAD_TASK_LDT	;@07B84
	call	TASK_DATA	;@07B87
	xor	ax, ax	;@07B8A
	call	JOIN_LOCK	;@07B8C
	mov	es, word ptr cs:SEL_COMM_AREA	;@07B8F
	call	REMOVE_TASK_MOUSE_HANDLER	;@07B94
	call	FREE_RESERVED_SELECTORS	;@07B97
	mov	es, word ptr cs:SEL_COMM_AREA	;@07B9A
	call	TASK_DATA	;@07B9F
	mov	cx, word ptr ds:[TASK_LDT_TOP]	;@07BA2
	shr	cx, 3	;@07BA6
	inc	cx	;@07BA9
	call	TASK_LDT_DATA	;@07BAA
	mov	ax, ds	;@07BAD
	or	ax, ax	;@07BAF
	je	@@2	;@07BB1
	call	TASK_GDT_ALIAS	;@07BB3
	xor	dx, dx	;@07BB6
@@1:	mov	ax, dx	;@07BB8
	call	FREE_SELECTOR	;@07BBA
	inc	dx	;@07BBD
	loop	@@1	;@07BBE
	xor	ax, ax	;@07BC0
	mov	es, ax	;@07BC2
	mov	ds, ax	;@07BC4
@@2:	xor	ax, ax	;@07BC6
	mov	ds, ax	;@07BC8
	mov	es, word ptr cs:SEL_COMM_AREA	;@07BCA
	call	CLEAR_EXCEPTION_OWNER	;@07BCF
	mov	bx, word ptr [bp+SWT_TASK]	;@07BD2
	cmp	bx, word ptr es:[COMM_FPU_OWNER]	;@07BD5
	jne	@@3	;@07BDA
	clts	;@07BDC
	fninit	;@07BDE
	mov	word ptr es:[COMM_FPU_OWNER], 0	;@07BE0
@@3:	mov	ax, word ptr [bp+SWT_TASK]	;@07BE7
	call	TASK_DATA_OF	;@07BEA
	call	FREE_TASK_REAL_PSP	;@07BED
	mov	ax, word ptr [bp+SWT_TASK]	;@07BF0
	call	TASK_DATA_OF	;@07BF3
	mov	ax, word ptr ds:[TASK_LDT_ALIAS]	;@07BF6
	call	CLEAR_ACCESS	;@07BF9
	mov	ax, word ptr ds:[TASK_GDT_ALIAS_SEL]	;@07BFC
	call	FREE_SEGMENT_PAGES	;@07BFF
	mov	ax, word ptr ds:[T_LDT]	;@07C02
	call	FREE_SEGMENT_PAGES	;@07C05
	mov	ax, word ptr [bp+SWT_TASK]	;@07C08
	call	CLEAR_ACCESS	;@07C0B
	mov	ax, word ptr ds:[TASK_DATA_SELECTOR]	;@07C0E
	xor	bx, bx	;@07C11
	mov	ds, bx	;@07C13
	call	FREE_SEGMENT_PAGES	;@07C15
	mov	ax, word ptr [bp+SWT_PREV]	;@07C18
	call	SELECT_TASK	;@07C1B
	call	LOAD_TASK_LDT	;@07C1E
	mov	ax, 1	;@07C21
	call	JOIN_LOCK	;@07C24
	xor	ax, ax	;@07C27
	mov	sp, bp	;@07C29
	pop	bp	;@07C2B
	pop	dx	;@07C2C
	pop	cx	;@07C2D
	pop	bx	;@07C2E
	ret	;@07C2F

; FIND_FREE_GDT: CX consecutive free GDT entries (below 400h; AX the first), error 1Dh "No GDT selectors available".
FIND_FREE_GDT:	push	bx	;@07C30
	push	dx	;@07C31
	push	di	;@07C32
	mov	di, cx	;@07C33
	xor	ax, ax	;@07C35
	xor	dx, dx	;@07C37
@@1:	add	ax, 8	;@07C39
	cmp	ax, 400h	;@07C3C
	jl	@@2	;@07C3F
	mov	ax, 1Dh	;@07C41
	stc	;@07C44
	jmp	@@7	;@07C45
@@2:	lar	bx, ax	;@07C48
	jne	@@3	;@07C4B
	jmp	@@5	;@07C4D
@@3:	cmp	dx, 0	;@07C50
	jne	@@4	;@07C53
	mov	dx, ax	;@07C55
@@4:	dec	cx	;@07C57
	jcxz	@@6	;@07C58
	jmp	@@1	;@07C5A
@@5:	xor	dx, dx	;@07C5C
	mov	cx, di	;@07C5E
	jmp	@@1	;@07C60
@@6:	mov	ax, dx	;@07C62
	clc	;@07C64
@@7:	pop	di	;@07C65
	pop	dx	;@07C66
	pop	bx	;@07C67
	ret	;@07C68

; FREE_SEGMENT_PAGES: the linear memory of the segment AX given back (FREE_IF_ANY with its base and
; its size from DESCRIPTOR_LIMIT) and its descriptor cleared (CLEAR_ACCESS); nothing for selector 0.
FREE_SEGMENT_PAGES:	cmp	ax, 0	;@07C69
	jne	@@1	;@07C6C
	ret	;@07C6E
@@1:	push	ds	;@07C6F
	push	es	;@07C70
	push	ax	;@07C71
	mov	es, word ptr cs:SEL_COMM_AREA	;@07C72
	push	cx	;@07C77
	mov	cx, ax	;@07C78
	call	DESCRIPTOR_ADDRESS	;@07C7A
	pop	cx	;@07C7D
	call	DESCRIPTOR_LIMIT	;@07C7E
	mov	cx, ax	;@07C81
	mov	dx, bx	;@07C83
	mov	bx, word ptr [si+D_BASE_LO]	;@07C85
	mov	al, byte ptr [si+D_BASE_MID]	;@07C88
	mov	ah, byte ptr [si+D_BASE_HI]	;@07C8B
	call	FREE_IF_ANY	;@07C8E
	pop	ax	;@07C91
	call	CLEAR_ACCESS	;@07C92
	pop	es	;@07C95
	pop	ds	;@07C96
	ret	;@07C97

; CLEAR_ACCESS: the descriptor of the selector AX made unusable (access byte 0).
CLEAR_ACCESS:	push	ds	;@07C98
	push	si	;@07C99
	cmp	ax, 0	;@07C9A
	je	@@1	;@07C9D
	push	cx	;@07C9F
	mov	cx, ax	;@07CA0
	call	DESCRIPTOR_ADDRESS	;@07CA2
	pop	cx	;@07CA5
	xor	bl, bl	;@07CA6
	mov	byte ptr [si+D_ACCESS], bl	;@07CA8
@@1:	pop	si	;@07CAB
	pop	ds	;@07CAC
	ret	;@07CAD
@@2:	ret	; (not reached)	;@07CAE

; FREE_TASK_REAL_PSP: the task's real mode PSP (TASK_REAL_PSP, 168h) ended (FREE_REAL_PSP), unless
; the task is TASK_SPECIAL or has none. (It was named FREE_TASK_VIDEO.)
FREE_TASK_REAL_PSP:	push	cx	;@07CAF
	push	si	;@07CB0
	push	bx	;@07CB1
	cmp	byte ptr ds:[TASK_SPECIAL], 0	;@07CB2
	je	@@1	;@07CB7
	jmp	@@2	;@07CB9
@@1:	mov	bx, word ptr ds:[TASK_REAL_PSP]	;@07CBC
	cmp	bx, 0	;@07CC0
	je	@@2	;@07CC3
	call	FREE_REAL_PSP	;@07CC5
@@2:	pop	bx	;@07CC8
	pop	si	;@07CC9
	pop	cx	;@07CCA
	ret	;@07CCB
	ret	; (not reached)	;@07CCC
; UNUSED_SET_DOS_PSP: not called: DOS's current PSP set (SET_DOS_PSP) to the word at [SI+2],
; unless CHECK_STUB (a bare ret, so whatever carry the caller had) says no. (It was named
; UNUSED_NOTIFY_PSP.)
UNUSED_SET_DOS_PSP:	push	bx	;@07CCD
	push	cx	;@07CCE
	push	si	;@07CCF
	call	CHECK_STUB	;@07CD0
	jb	@@4	;@07CD3
	mov	bx, word ptr [si+2]	;@07CD5
	call	SET_DOS_PSP	;@07CD8
@@4:	pop	si	;@07CDB
	pop	cx	;@07CDC
	pop	bx	;@07CDD
	ret	;@07CDE
CHECK_STUB:	ret	; an empty check: returns the caller's carry	;@07CDF

; SET_DOS_PSP, CREATE_REAL_PSP, FREE_REAL_PSP: DOS's current PSP set to BX through the driver
; (request 4 function 2, DOS 50h; nothing when BX is 0), and a real mode PSP made or ended by the
; driver (request 20h). (SET_DOS_PSP was named NOTIFY_PSP.)
SET_DOS_PSP:	push	ax	;@07CE0
	push	es	;@07CE1
	push	di	;@07CE2
	mov	es, word ptr cs:SEL_COMM_AREA	;@07CE3
	cmp	bx, 0	;@07CE8
	je	@@1	;@07CEB
	mov	al, 1	;@07CED
	call	GET_PACKET	;@07CEF
	mov	word ptr es:[di+PK_REQUEST], 4	;@07CF2
	mov	word ptr es:[di+PK_FUNCTION], 2	;@07CF8
	mov	ah, 50h	;@07CFE
	xor	al, al	;@07D00
	mov	word ptr es:[di+PK_AX], ax	;@07D02
	mov	word ptr es:[di+PK_BX], bx	;@07D06
	call	SEND_AND_WAIT	;@07D0A
@@1:	pop	di	;@07D0D
	pop	es	;@07D0E
	pop	ax	;@07D0F
	ret	;@07D10
; CREATE_REAL_PSP: request 20h, function 1: the driver allocates 10h paragraphs, makes a child PSP
; there (DOS 55h) and, when AH was nonzero (PK_AX 1), makes it current (50h); AX = its segment, 0
; when DOS had no memory. BX is kept. (It was named NOTIFY_TASK.)
CREATE_REAL_PSP:	push	es	;@07D11
	push	di	;@07D12
	push	bx	;@07D13
	mov	es, word ptr cs:SEL_COMM_AREA	;@07D14
	mov	al, 5	;@07D19
	call	GET_PACKET	;@07D1B
	mov	word ptr es:[di+PK_REQUEST], 20h	;@07D1E
	mov	word ptr es:[di+PK_FUNCTION], 1	;@07D24
	cmp	ah, 0	;@07D2A
	jne	@@1	;@07D2D
	mov	word ptr es:[di+PK_AX], 0	;@07D2F
	jmp	@@2	;@07D35
@@1:	mov	word ptr es:[di+PK_AX], 1	;@07D38
@@2:	call	SEND_AND_WAIT	;@07D3E
	mov	ax, word ptr es:[di+PK_AX]	;@07D41
	call	RELEASE_PACKET	;@07D45
	mov	bx, ax	;@07D48
	pop	bx	;@07D4A
	pop	di	;@07D4B
	pop	es	;@07D4C
	ret	;@07D4D
; FREE_REAL_PSP: request 20h, function 2: the real mode PSP BX ended by the driver (its module
; slots closed, then DOS 4Ch from it, its block freed). (It was named FREE_VIDEO_NOTIFY.)
FREE_REAL_PSP:	push	es	;@07D4E
	push	di	;@07D4F
	push	ax	;@07D50
	mov	es, word ptr cs:SEL_COMM_AREA	;@07D51
	mov	al, 1	;@07D56
	call	GET_PACKET	;@07D58
	mov	word ptr es:[di+PK_REQUEST], 20h	;@07D5B
	mov	word ptr es:[di+PK_FUNCTION], 2	;@07D61
	mov	word ptr es:[di+PK_AX], bx	;@07D67
	call	SEND_AND_WAIT	;@07D6B
	pop	ax	;@07D6E
	pop	di	;@07D6F
	pop	es	;@07D70
	ret	;@07D71

; FREE_RESERVED_SELECTORS: the task's reserved GDT selectors (the 4 words at 188h,
; TASK_RESERVED_SELS, made by INT21_E8 subfunction 6) given back: each nonzero one's memory freed
; and its descriptor cleared (FREE_SEGMENT_PAGES); the words are not cleared. A bug:
; FREE_SEGMENT_PAGES does not keep BX or SI, so after the first nonzero entry the loop goes on from
; a wrong place.
FREE_RESERVED_SELECTORS:	push	ds	;@07D72
	push	es	;@07D73
	mov	es, word ptr cs:SEL_COMM_AREA	;@07D74
	call	TASK_DATA	;@07D79
	mov	si, 188h	;@07D7C
	xor	bx, bx	;@07D7F
@@1:	cmp	bx, 8	;@07D81
	jge	@@3	;@07D84
	cmp	word ptr [bx+si], 0	;@07D86
	je	@@2	;@07D89
	mov	ax, word ptr [bx+si]	;@07D8B
	call	FREE_SEGMENT_PAGES	;@07D8D
@@2:	add	bx, 2	;@07D90
	jmp	@@1	;@07D93
@@3:	pop	es	;@07D95
	pop	ds	;@07D96
	ret	;@07D97
	db	8 dup (0)	;@07D98
; INT21_4B_EXEC: INT 21h function 4Bh (from INT21_TABLE).
INT21_4B_EXEC	equ	$
	mov	ax, word ptr [bp+FR_AX]	;@07DA0
	cmp	al, 3	;@07DA3
	jne	@@4	;@07DA5
	call	RETURN_ERROR_8	;@07DA7
	ret	;@07DAA
	jmp	@@8	; (not reached)	;@07DAB
@@4:	cmp	al, 0	;@07DAE
	jb	@@5	;@07DB0
	cmp	al, 1	;@07DB2
	ja	@@5	;@07DB4
	jmp	@@8	;@07DB6
	jmp	@@8	; (not reached)	;@07DB9
@@5:	cmp	al, 0FCh	;@07DBC
	jne	@@6	;@07DBE
	call	@@16	;@07DC0
	ret	;@07DC3
	jmp	@@8	; (not reached)	;@07DC4
@@6:	cmp	al, 0FBh	;@07DC7
	jne	@@7	;@07DC9
	mov	ax, word ptr [bp+FR_DX]	;@07DCB
	call	@@28	;@07DCE
	ret	;@07DD1
	jmp	@@8	; (not reached)	;@07DD2
@@7:	cmp	al, 0FDh	;@07DD5
	jb	@@8	;@07DD7
	cmp	al, 0FFh	;@07DD9
	ja	@@8	;@07DDB
	jmp	@@8	;@07DDD
	jmp	@@8	; (not reached)	;@07DE0
@@8:	push	ds	;@07DE3
	mov	si, word ptr [bp+FR_DX]	;@07DE4
	xor	di, di	;@07DE7
	mov	di, 1ADh	;@07DE9
	xor	al, al	;@07DEC
	mov	cx, 40h	;@07DEE
	call	COPY_UNTIL	;@07DF1
	call	OPEN_PROGRAM_FILE	;@07DF4
	cmp	ax, 0	;@07DF7
	je	@@9	;@07DFA
	pop	ds	;@07DFC
	or	word ptr [bp+FR_FLAGS], 1	;@07DFD
	mov	word ptr [bp+FR_AX], ax	;@07E01
	ret	;@07E04
@@9:	call	IDENTIFY_PROGRAM	;@07E05
	mov	ax, word ptr es:[COMM_PROGRAM_TYPE]	;@07E08
	cmp	ax, 5	;@07E0C
	je	@@10	;@07E0F
	cmp	ax, 4	;@07E11
	je	@@10	;@07E14
	cmp	ax, 6	;@07E16
	je	@@10	;@07E19
	jmp	@@11	;@07E1B
@@10:	mov	byte ptr [bp+FR_AX], 0FDh	;@07E1E
	jmp	INT21_4B_RUN_CHILD	;@07E22
@@11:	pop	ds	;@07E25
	call	@@15	;@07E26
	ret	;@07E29
	push	ds	;@07E2A
	call	TASK_ENVIRONMENT	;@07E2B
	mov	es, ax	;@07E2E
	mov	di, si	;@07E30
@@12:	cmp	byte ptr es:[di], 0	;@07E32
	jne	@@13	;@07E36
	stc	;@07E38
	jmp	@@14	;@07E39
@@13:	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@07E3C
	xor	si, si	;@07E41
	nosmart
	lea	si, ds:[COMSPEC_NAME]	;@07E43
	smart
	mov	cx, 9	;@07E47
	repe cmpsb	;@07E4A
	clc	;@07E4C
	jcxz	@@14	;@07E4D
	xor	al, al	;@07E4F
	mov	cx, 0FFFFh	;@07E51
	repne scasb	;@07E54
	nop	;@07E56
	jmp	@@12	;@07E57
@@14:	dec	di	;@07E59
	pop	ds	;@07E5A
	ret	;@07E5B
@@15:	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@07E5C
	mov	ah, 3Eh	;@07E61
	call	DOS_INT21	;@07E63
; @@16: the exec request passed to the base (2Ah) with the environment, name and tail in the buffer; its frame:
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
@@16:	push	ds	;@07E66
	mov	ax, word ptr [bp+FR_IFLAGS]	;@07E67
	mov	cx, word ptr [bp+FR_KIND]	;@07E6A
	mov	bx, word ptr [bp+FR_BX]	;@07E6D
	mov	es, word ptr [bp+FR_ES]	;@07E70
	mov	dx, word ptr [bp+FR_DX]	;@07E73
	push	bp	;@07E76
	mov	bp, sp	;@07E77
	sub	sp, 1Ch	;@07E79
	mov	word ptr [bp+X4B_KIND], cx	;@07E7C
	mov	word ptr [bp+X4B_NAME_OFF], dx	;@07E7F
	mov	word ptr [bp+X4B_NAME_SEG], ds	;@07E82
	mov	word ptr [bp+X4B_PARAM_SEG], es	;@07E85
	mov	ds, word ptr [bp+X4B_PARAM_SEG]	;@07E88
	mov	word ptr [bp+X4B_WIDE], 0	;@07E8B
	xor	di, di	;@07E90
	mov	word ptr [bp+X4B_ENV_OFF], di	;@07E92
	mov	ax, word ptr [bx]	;@07E95
	cmp	ax, 0	;@07E97
	jne	@@17	;@07E9A
	call	TASK_ENVIRONMENT	;@07E9C
	mov	word ptr [bp+X4B_ENV_SEL], ax	;@07E9F
	jmp	@@19	;@07EA2
@@17:	cmp	word ptr [bp+X4B_KIND], 3	;@07EA5
	jne	@@18	;@07EA9
	call	ALLOC_TASK_SELECTOR	;@07EAB
	mov	word ptr [bp+X4B_ENV_SEL], cx	;@07EAE
	jmp	@@19	;@07EB1
@@18:	mov	word ptr [bp+X4B_ENV_SEL], ax	;@07EB4
@@19:	inc	bx	;@07EB7
	inc	bx	;@07EB8
	xor	si, si	;@07EB9
	cmp	word ptr [bp+X4B_WIDE], 0	;@07EBB
	je	@@20	;@07EBF
	mov	ax, word ptr [bx]	;@07EC1
	mov	si, ax	;@07EC3
	inc	bx	;@07EC5
	inc	bx	;@07EC6
	jmp	@@21	;@07EC7
@@20:	mov	si, word ptr [bx]	;@07ECA
@@21:	mov	word ptr [bp+X4B_TAIL_OFF], si	;@07ECC
	inc	bx	;@07ECF
	inc	bx	;@07ED0
	mov	ax, word ptr [bx]	;@07ED1
	mov	word ptr [bp+X4B_TAIL_SEG], ax	;@07ED3
	mov	es, word ptr cs:SEL_COMM_AREA	;@07ED6
	xor	di, di	;@07EDB
	mov	al, 5	;@07EDD
	call	GET_PACKET	;@07EDF
	mov	word ptr [bp+X4B_PACKET], di	;@07EE2
	mov	word ptr es:[di+PK_REQUEST], 2Ah	;@07EE5
	mov	cx, 800h	;@07EEB
	call	ATTACH_BUFFER	;@07EEE
	mov	word ptr [bp+X4B_BUFFER], si	;@07EF1
	mov	di, word ptr [bp+X4B_BUFFER]	;@07EF4
	mov	ds, word ptr [bp+X4B_ENV_SEL]	;@07EF7
	mov	si, word ptr [bp+X4B_ENV_OFF]	;@07EFA
	cld	;@07EFD
@@22:	lodsb	;@07EFE
	nop	;@07EFF
	stosb	;@07F00
	or	ah, al	;@07F01
	je	@@23	;@07F03
	mov	ah, al	;@07F05
	jmp	@@22	;@07F07
@@23:	mov	ds, word ptr [bp+X4B_NAME_SEG]	;@07F09
	mov	si, word ptr [bp+X4B_NAME_OFF]	;@07F0C
	cld	;@07F0F
@@24:	lodsb	;@07F10
	nop	;@07F11
	stosb	;@07F12
	cmp	al, 0	;@07F13
	jne	@@24	;@07F15
	stosb	;@07F17
	mov	ds, word ptr [bp+X4B_TAIL_SEG]	;@07F18
	mov	si, word ptr [bp+X4B_TAIL_OFF]	;@07F1B
	cld	;@07F1E
	lodsb	;@07F1F
	nop	;@07F20
	stosb	;@07F21
	xor	ch, ch	;@07F22
	mov	cl, al	;@07F24
	or	cl, cl	;@07F26
	je	@@26	;@07F28
@@25:	lodsb	;@07F2A
	nop	;@07F2B
	stosb	;@07F2C
	loop	@@25	;@07F2D
@@26:	mov	ax, 0Dh	;@07F2F
	stosw	;@07F32
	cmp	word ptr [bp+X4B_KIND], 3	;@07F33
	jne	@@27	;@07F37
	mov	cx, word ptr [bp+X4B_ENV_SEL]	;@07F39
	call	FREE_TASK_SELECTOR	;@07F3C
	mov	cx, word ptr [bp+X4B_TAIL_SEG]	;@07F3F
	call	FREE_TASK_SELECTOR	;@07F42
@@27:	mov	ax, di	;@07F45
	sub	ax, word ptr [bp+X4B_BUFFER]	;@07F47
	mov	di, word ptr [bp+X4B_PACKET]	;@07F4A
	mov	word ptr es:[di+PK_AX], ax	;@07F4D
	mov	sp, bp	;@07F51
	pop	bp	;@07F53
	mov	ax, word ptr [bp+FR_FLAGS]	;@07F54
	mov	word ptr es:[di+PK_REG_FLAGS], ax	;@07F57
	call	SEND_AND_WAIT	;@07F5B
	mov	ax, word ptr es:[di+PK_AX]	;@07F5E
	mov	word ptr [bp+FR_AX], ax	;@07F62
	push	ds	;@07F65
	call	TASK_DATA	;@07F66
	mov	word ptr ds:[TASK_EXIT_CODE], ax	;@07F69
	pop	ds	;@07F6C
	mov	ax, word ptr es:[di+PK_REG_FLAGS]	;@07F6D
	mov	word ptr [bp+FR_FLAGS], ax	;@07F71
	call	RELEASE_PACKET	;@07F74
	pop	ds	;@07F77
	ret	;@07F78
@@28:	push	ds	;@07F79
	call	TASK_DATA	;@07F7A
	cmp	word ptr [bp+FR_DX], 0	;@07F7D
	jne	@@29	;@07F81
	and	word ptr ds:[TASK_FLAGS], -9	;@07F83
	jmp	@@30	;@07F88
@@29:	or	word ptr ds:[TASK_FLAGS], 8	;@07F8B
@@30:	pop	ds	;@07F90
	ret	;@07F91
	db	0Eh dup (0)	;@07F92
; GP_FAULT_HANDLER: Handler for interrupt 0Dh. With the stack at the task's base it reflects
; hardware IRQ 5 (vector offset 34h). Otherwise, for a general protection fault, it first tries
; FIX_SELECTOR_FAULT when FIX_SELECTOR_FAULT_ON is set, then runs a user handler if one is installed in
; VECTOR_THUNKS, or prints GP at CS:IP and the error code; then with option bit 10h it saves the
; task's state and stops the program with exit reason 10Dh (STOP_PROGRAM), without it it traces
; 39h and 53h and goes to ABORT_TO_KERNEL (the int 3 after TRACE_ENABLED cannot be reached).
GP_FAULT_HANDLER	equ	$	; (an equate: a label would end the routine's @@ scope)
	cld	;@07FA0
	push	ds	;@07FA1
	call	TASK_DATA	;@07FA2
	cmp	sp, word ptr ds:[TASK_BASE_SP]	;@07FA5
	pop	ds	;@07FA9
	jne	@@31	;@07FAA
	push	bx	;@07FAC
	mov	bx, 34h	;@07FAD
	jmp	REFLECT_IRQ_IRET	;@07FB0
GPF_DS	equ	2	; GP_FAULT_HANDLER, BP after its pushes (BP, DS, SI, BX, AX): the DS pushed
GPF_ERROR	equ	0Ah	; the fault's error code
GPF_IP	equ	0Ch	; the faulting IP
GPF_CS	equ	0Eh	; the faulting CS
@@31:	push	ax	;@07FB3
	push	bx	;@07FB4
	push	si	;@07FB5
	push	ds	;@07FB6
	push	bp	;@07FB7
	mov	bp, sp	;@07FB8
	cmp	word ptr cs:FIX_SELECTOR_FAULT_ON, 0	;@07FBA
	je	@@32	;@07FC0
	call	FIX_SELECTOR_FAULT	;@07FC2
@@32:	xor	si, si	;@07FC5
	mov	si, 68h	;@07FC7
	cmp	byte ptr cs:[si+VECTOR_THUNKS], 0	;@07FCA
	je	@@34	;@07FD0
	test	word ptr [bp+GPF_CS], 4	;@07FD2
	jne	@@33	;@07FD7
	mov	cx, word ptr [bp+GPF_ERROR]	;@07FD9
	push	ds	;@07FDC
	call	TASK_DATA	;@07FDD
	mov	bp, word ptr ds:[TASK_CALL_FRAME]	;@07FE0
	mov	bx, word ptr [bp+FR_BP]	;@07FE4
	pop	ds	;@07FE7
	mov	bp, 3EAh	;@07FE8
	mov	word ptr [bp+GPF_DS], 0	;@07FEB
	lea	sp, [bp]	;@07FF0
	mov	word ptr [bp], bx	;@07FF3
	mov	word ptr [bp+GPF_ERROR], cx	;@07FF6
@@33:	jmp	REFLECT_FAULT_TO_THUNK	;@07FF9
@@34:	mov	ax, word ptr [bp+GPF_CS]	;@07FFC
	mov	bx, word ptr [bp+GPF_IP]	;@07FFF
	push	cx	;@08002
	push	dx	;@08003
	mov	dx, offset MSG_GP_AT	;@08004
	call	PRINT_DOLLAR	;@08007
	pop	dx	;@0800A
	mov	cx, ax	;@0800B
	call	PRINT_HEX	;@0800D
	mov	cx, bx	;@08010
	call	PRINT_HEX	;@08012
	pop	cx	;@08015
	mov	ax, word ptr [bp+GPF_ERROR]	;@08016
	push	cx	;@08019
	push	dx	;@0801A
	mov	dx, offset MSG_EC	;@0801B
	call	PRINT_DOLLAR	;@0801E
	pop	dx	;@08021
	mov	cx, ax	;@08022
	call	PRINT_HEX	;@08024
	push	dx	;@08027
	mov	dx, offset MSG_CRLF_5	;@08028
	call	PRINT_DOLLAR	;@0802B
	pop	dx	;@0802E
	pop	cx	;@0802F
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@08030
	test	word ptr ds:[KD_OPTION_FLAGS], 10h	;@08035
	jne	@@36	;@0803B
	push	word ptr [bp+GPF_CS]	;@0803D
	push	0	;@08040
	push	word ptr [bp+GPF_IP]	;@08042
	push	6	;@08045
	push	39h	;@08047
	call	SEND_TRACE	;@08049
	add	sp, 0Ah	;@0804C
	call	TRACE_ENABLED	;@0804F
	jb	@@35	;@08052
	push	0	;@08054
	push	53h	;@08056
	call	SEND_TRACE	;@08058
	add	sp, 4	;@0805B
	jmp	ABORT_TO_KERNEL	;@0805E
@@35:	int	3	;@08061
@@36:	pop	bp	;@08062
	pop	ds	;@08063
	pop	si	;@08064
	pop	bx	;@08065
	pop	ax	;@08066
	call	SAVE_TASK_STATE	;@08067
	mov	word ptr es:[COMM_EXIT_REASON], 10Dh	;@0806A
	jmp	STOP_PROGRAM	;@08071
	db	0Ch dup (0)	;@08074
; KERNEL_MAIN_LOOP: where start-up ends: the exception table initialised, then the base's requests
; answered for ever (WAIT_ANSWER).
KERNEL_MAIN_LOOP:	call	EXCEPTION_TABLE_INIT	;@08080
@@1:	call	WAIT_ANSWER	;@08083
	jmp	@@1	;@08086
; RUN_TASK_REQUEST: base request 1Ah, the client task's control: packet word 8 picks the function:
; 3 loads a program (MSW's MP/EM set for the coprocessor, TASK_REAL_PSP = PK_BX,
; KD_EXEC_EXTRA_SIZE = PK_CX the environment size, LOAD_PROGRAM with a new task, the running count
; raised), 4 runs the client task (IOPL 3, no trap flag), 5 single steps it (trap flag set), 6 and
; 7 copy memory for the driver (COPY_LINEAR_TO_REAL, COPY_REAL_TO_LINEAR), 8 fills its environment
; (COPY_TO_ENVIRONMENT), 9 destroys it (PROGRAM_ENDED); 1 and 2 do nothing, others give exit
; reason 1. With option flag 40h it prints the function in hex and waits (not for 2, 6, 7).
; COMM_EXIT_REASON goes back in PK_AX.
RUN_TASK_REQUEST	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	byte ptr es:[COMM_STOPPING], 0	;@08088
	mov	ax, word ptr es:[COMM_CLIENT_TSS]	;@0808E
	mov	word ptr es:[COMM_EXIT_REASON], 0	;@08092
	push	di	;@08099
	push	es	;@0809A
	mov	bx, word ptr es:[di+PK_FUNCTION]	;@0809B
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@0809F
	test	word ptr ds:[KD_OPTION_FLAGS], 40h	;@080A4
	jne	@@2	;@080AA
	jmp	@@8	;@080AC
@@2:	cmp	bl, 6	;@080AF
	jne	@@3	;@080B2
	jmp	@@8	;@080B4
@@3:	cmp	bl, 7	;@080B7
	jne	@@4	;@080BA
	jmp	@@8	;@080BC
@@4:	cmp	bl, 2	;@080BF
	jne	@@5	;@080C2
	jmp	@@8	;@080C4
@@5:	push	cx	;@080C7
	push	dx	;@080C8
	mov	dx, offset MSG_COMMAND	;@080C9
	call	PRINT_DOLLAR	;@080CC
	pop	dx	;@080CF
	mov	cx, bx	;@080D0
	call	PRINT_HEX	;@080D2
	push	dx	;@080D5
	mov	dx, offset MSG_CRLF_6	;@080D6
	call	PRINT_DOLLAR	;@080D9
	pop	dx	;@080DC
	pop	cx	;@080DD
	push	ax	;@080DE
	push	cx	;@080DF
	mov	ax, 5	;@080E0
@@6:	xor	cx, cx	;@080E3
@@7:	loop	@@7	;@080E5
	dec	ax	;@080E7
	jne	@@6	;@080E8
	pop	cx	;@080EA
	pop	ax	;@080EB
@@8:	mov	word ptr ds:[DISPATCH_SAVED_SS], ss	;@080EC
	mov	word ptr ds:[DISPATCH_SAVED_SP], sp	;@080F0
	cmp	bl, 6	;@080F4
	jne	@@9	;@080F7
	call	COPY_LINEAR_TO_REAL	;@080F9
	jmp	RETURN_TO_DISPATCH	;@080FC
@@9:	cmp	bl, 7	;@080FF
	jne	@@10	;@08102
	call	COPY_REAL_TO_LINEAR	;@08104
	jmp	RETURN_TO_DISPATCH	;@08107
@@10:	cmp	bl, 5	;@0810A
	jne	@@11	;@0810D
	call	RETURN_NOW	;@0810F
	call	TASK_DATA_OF	;@08112
	call	SET_IOPL	;@08115
	or	word ptr ds:[T_FLAGS], 100h	;@08118
	jmp	JUMP_TO_TASK	;@0811E
	jmp	RETURN_TO_DISPATCH	;@08121
@@11:	cmp	bl, 3	;@08124
	jne	@@14	;@08127
	smsw	ax	;@08129
	and	ax, 0FFF9h	;@0812C
	cmp	byte ptr es:[COMM_FPU_PRESENT], 0	;@0812F
	je	@@12	;@08135
	or	ax, 2	;@08137
@@12:	lmsw	ax	;@0813A
	mov	bx, word ptr es:[di+PK_BX]	;@0813D
	push	ds	;@08141
	call	TASK_DATA	;@08142
	mov	word ptr ds:[TASK_REAL_PSP], bx	;@08145
	mov	cx, word ptr es:[di+PK_CX]	;@08149
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@0814D
	mov	word ptr ds:[KD_EXEC_EXTRA_SIZE], cx	;@08152
	pop	ds	;@08156
	mov	al, 1	;@08157
	call	LOAD_PROGRAM	;@08159
	cmp	al, 0	;@0815C
	jne	@@13	;@0815E
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@08160
	inc	word ptr ds:[RUNNING_PROGRAM_COUNT]	;@08165
@@13:	jmp	RETURN_TO_DISPATCH	;@08169
@@14:	cmp	bl, 4	;@0816C
	jne	@@15	;@0816F
	call	RETURN_NOW	;@08171
	call	TASK_DATA_OF	;@08174
	call	SET_IOPL	;@08177
	jmp	JUMP_TO_TASK	;@0817A
	jmp	RETURN_TO_DISPATCH	;@0817D
@@15:	cmp	bl, 8	;@08180
	jne	@@16	;@08183
	mov	ax, word ptr es:[COMM_CLIENT_TSS]	;@08185
	call	SELECT_TASK	;@08189
	call	LOAD_TASK_LDT	;@0818C
	mov	al, byte ptr es:[di+PK_BUFFER]	;@0818F
	call	PACKET_DATA_AREA	;@08193
	mov	cx, word ptr es:[di+PK_CX]	;@08196
	call	COPY_TO_ENVIRONMENT	;@0819A
	jmp	RETURN_TO_DISPATCH	;@0819D
@@16:	cmp	bl, 1	;@081A0
	jne	@@17	;@081A3
	jmp	RETURN_TO_DISPATCH	;@081A5
@@17:	cmp	bl, 2	;@081A8
	jne	@@18	;@081AB
	jmp	RETURN_TO_DISPATCH	;@081AD
@@18:	cmp	bl, 9	;@081B0
	jne	@@19	;@081B3
	mov	ax, word ptr es:[COMM_CLIENT_TSS]	;@081B5
	call	DESTROY_TASK	;@081B9
	jmp	PROGRAM_ENDED	;@081BC
	jmp	RETURN_TO_DISPATCH	;@081BF
@@19:	mov	word ptr es:[COMM_EXIT_REASON], 1	;@081C2
; RETURN_TO_DISPATCH: the end of a base request that ran a program: back to the kernel's task and
; the stack saved at dispatch, COMM_EXIT_REASON returned in the packet's AX.
RETURN_TO_DISPATCH:	mov	ax, word ptr es:[COMM_KERNEL_TSS]	;@081C9
	call	SELECT_TASK	;@081CD
	call	LOAD_TASK_LDT	;@081D0
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@081D3
	mov	ss, word ptr ds:[DISPATCH_SAVED_SS]	;@081D8
	mov	sp, word ptr ds:[DISPATCH_SAVED_SP]	;@081DC
	pop	es	;@081E0
	pop	di	;@081E1
	mov	ax, word ptr es:[COMM_EXIT_REASON]	;@081E2
	mov	word ptr es:[di+PK_AX], ax	;@081E6
	ret	;@081EA
; PROGRAM_ENDED: a program has ended (exit reason 1Eh): the running count lowered, the client TSS
; made the kernel's, DOS's current PSP set back to the current (kernel) task's TASK_REAL_PSP (the
; PSP the driver gave with request 1Ah function 3; SET_DOS_PSP), INT 23h's gate set back to
; 88h:INT23_CTRL_BREAK_EXIT; then RETURN_TO_DISPATCH.
PROGRAM_ENDED:	mov	es, word ptr cs:SEL_COMM_AREA	;@081EB
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@081F0
	dec	word ptr ds:[RUNNING_PROGRAM_COUNT]	;@081F5
	mov	word ptr es:[COMM_EXIT_REASON], 1Eh	;@081F9
	mov	ax, word ptr es:[COMM_KERNEL_TSS]	;@08200
	mov	word ptr es:[COMM_CLIENT_TSS], ax	;@08204
	push	ds	;@08208
	call	TASK_DATA	;@08209
	mov	bx, word ptr ds:[TASK_REAL_PSP]	;@0820C
	call	SET_DOS_PSP	;@08210
	pop	ds	;@08213
	push	ds	;@08214
	mov	ax, 60h	;@08215
	mov	ds, ax	;@08218
	mov	word ptr ds:[IDT_INT23_OFFSET], offset INT23_CTRL_BREAK_EXIT	;@0821A
	mov	word ptr ds:[IDT_INT23_SELECTOR], 88h	;@08220
	mov	word ptr ds:[IDT_INT23_ACCESS], 8600h	;@08226
	mov	word ptr ds:[IDT_INT23_RESERVED], 0	;@0822C
	pop	ds	;@08232
	jmp	RETURN_TO_DISPATCH	;@08233
; ABORT_TO_KERNEL: the kernel's way out of an error: if another task is running, the kernel's own
; task selected again and the running one destroyed (DESTROY_TASK); COMM_LOAD_ERROR 1Eh, then
; PROGRAM_ENDED.
ABORT_TO_KERNEL:	str	bx	;@08235
	mov	es, word ptr cs:SEL_COMM_AREA	;@08238
	mov	ax, word ptr es:[COMM_KERNEL_TSS]	;@0823D
	cmp	ax, bx	;@08241
	je	@@1	;@08243
	call	SELECT_TASK	;@08245
	call	TASK_STACK	;@08248
	call	LOAD_TASK_LDT	;@0824B
	mov	ax, bx	;@0824E
	call	DESTROY_TASK	;@08250
@@1:	mov	byte ptr es:[COMM_LOAD_ERROR], 1Eh	;@08253
	jmp	PROGRAM_ENDED	;@08259
; STOP_PROGRAM: the common end of the exception handlers: COMM_STOPPING set to 1 (to 2, and the
; driver called, if it was set already), then RETURN_TO_DISPATCH.
STOP_PROGRAM:	mov	es, word ptr cs:SEL_COMM_AREA	;@0825B
	mov	al, 1	;@08260
	xchg	byte ptr es:[COMM_STOPPING], al	;@08262
	cmp	al, 0	;@08267
	je	@@1	;@08269
	mov	byte ptr es:[COMM_STOPPING], 2	;@0826B
	jmp	SWITCH_TO_DRIVER	;@08271
@@1:	jmp	RETURN_TO_DISPATCH	;@08274

; RETURN_NOW: an empty routine.
RETURN_NOW:	ret	;@08277

; COPY_LINEAR_TO_REAL, COPY_REAL_TO_LINEAR: RUN_TASK_REQUEST functions 6 and 7, the driver's copies
; to and from linear memory above 1 MB (its COPY_FROM_LINEAR and COPY_TO_LINEAR).
; COPY_LINEAR_TO_REAL: COMM_COPY_COUNT bytes copied from the linear address COMM_COPY_LINEAR_HI:LO
; (through the window, descriptor 30h, whose base is put back) to the real mode address
; COMM_COPY_DEST_SEG:COMM_COPY_DEST_OFF (a task selector made for the segment, then freed). (It
; was named EXCEPTION_FRAME.)
COPY_LINEAR_TO_REAL:	push	ds	;@08278
	push	es	;@08279
	mov	ax, word ptr es:[COMM_CLIENT_TSS]	;@0827A
	call	SELECT_TASK	;@0827E
	call	LOAD_TASK_LDT	;@08281
	mov	ds, word ptr cs:SEL_GDT_ALIAS	;@08284
	mov	si, 30h	;@08289
	mov	bx, word ptr [si+D_BASE_LO]	;@0828C
	mov	al, byte ptr [si+D_BASE_MID]	;@0828F
	mov	ah, byte ptr [si+D_BASE_HI]	;@08292
	push	ax	;@08295
	push	bx	;@08296
	mov	bx, word ptr es:[COMM_COPY_LINEAR_LO]	;@08297
	mov	ax, word ptr es:[COMM_COPY_LINEAR_HI]	;@0829C
	call	SET_WINDOW_BASE	;@082A0
	mov	ds, word ptr cs:SEL_WINDOW	;@082A3
	mov	ax, word ptr es:[COMM_COPY_DEST_SEG]	;@082A8
	call	ALLOC_TASK_SELECTOR	;@082AC
	mov	ax, cx	;@082AF
	xor	cx, cx	;@082B1
	xor	di, di	;@082B3
	xor	si, si	;@082B5
	mov	cx, word ptr es:[COMM_COPY_COUNT]	;@082B7
	mov	di, word ptr es:[COMM_COPY_DEST_OFF]	;@082BC
	mov	es, ax	;@082C1
	call	COPY_BYTES	;@082C3
	mov	ds, word ptr cs:SEL_GDT_ALIAS	;@082C6
	mov	si, 30h	;@082CB
	pop	bx	;@082CE
	pop	ax	;@082CF
	mov	word ptr [si+D_BASE_LO], bx	;@082D0
	mov	byte ptr [si+D_BASE_MID], al	;@082D3
	mov	byte ptr [si+D_BASE_HI], ah	;@082D6
	mov	cx, es	;@082D9
	call	FREE_TASK_SELECTOR	;@082DB
	pop	es	;@082DE
	pop	ds	;@082DF
	ret	;@082E0
; COPY_REAL_TO_LINEAR: PK_SI bytes copied from the real mode address PK_AX:PK_BX to the linear
; address PK_CX:PK_DX (through the window, descriptor 30h, whose base is put back). (It was named
; EXCEPTION_FRAME_2.)
COPY_REAL_TO_LINEAR:	push	ds	;@082E1
	push	es	;@082E2
	push	di	;@082E3
	mov	ax, word ptr es:[COMM_CLIENT_TSS]	;@082E4
	call	SELECT_TASK	;@082E8
	call	LOAD_TASK_LDT	;@082EB
	mov	ds, word ptr cs:SEL_GDT_ALIAS	;@082EE
	mov	si, 30h	;@082F3
	mov	bx, word ptr [si+D_BASE_LO]	;@082F6
	mov	al, byte ptr [si+D_BASE_MID]	;@082F9
	mov	ah, byte ptr [si+D_BASE_HI]	;@082FC
	push	ax	;@082FF
	push	bx	;@08300
	mov	ax, word ptr es:[di+PK_CX]	;@08301
	mov	bx, word ptr es:[di+PK_DX]	;@08305
	call	SET_WINDOW_BASE	;@08309
	mov	ax, word ptr es:[di+PK_AX]	;@0830C
	call	ALLOC_TASK_SELECTOR	;@08310
	mov	ds, cx	;@08313
	xor	si, si	;@08315
	mov	si, word ptr es:[di+PK_BX]	;@08317
	xor	cx, cx	;@0831B
	mov	cx, word ptr es:[di+PK_SI]	;@0831D
	mov	es, word ptr cs:SEL_WINDOW	;@08321
	xor	di, di	;@08326
	call	COPY_BYTES	;@08328
	mov	cx, ds	;@0832B
	call	FREE_TASK_SELECTOR	;@0832D
	pop	bx	;@08330
	pop	ax	;@08331
	call	SET_WINDOW_BASE	;@08332
	pop	di	;@08335
	pop	es	;@08336
	pop	ds	;@08337
	ret	;@08338

; SET_IOPL: the saved flags given IOPL 3, the trap flag cleared.
SET_IOPL:	mov	bx, word ptr ds:[T_FLAGS]	;@08339
	and	bx, 0FEFFh	;@0833D
	or	bx, 3000h	;@08341
	mov	word ptr ds:[T_FLAGS], bx	;@08345
	ret	;@08349
; BASE_REQUEST_1C: base request 1Ch (the driver's, M2 018D7, PK_AX a TSS): another task is
; destroyed (DESTROY_TASK); for the current task, its ring 0 frame at 5C4h is made to return to its
; PSP:0 (R0_CS = TASK_PSP_SEL, R0_IP = 0).
BASE_REQUEST_1C	equ	$	; (an equate: a label would end the routine's @@ scope)
	str	ax	;@0834A
	cmp	ax, word ptr es:[di+PK_AX]	;@0834D
	je	@@1	;@08351
	mov	ax, word ptr es:[di+PK_AX]	;@08353
	call	DESTROY_TASK	;@08357
	ret	;@0835A
@@1:	mov	bx, 5C4h	; 5C4h, the T_SP0 ALLOC_TSS gives every task (TASK_ENTRY_SAVE lowers it during a call into the task), written as a number; the task's ring 0 frame is made to return to its PSP:0	;@0835B
	call	TASK_DATA	;@0835E
	mov	ax, word ptr ds:[TASK_PSP_SEL]	;@08361
	mov	word ptr ss:[bx+R0_CS], ax	;@08364
	xor	ax, ax	;@08368
	mov	word ptr ss:[bx+R0_IP], ax	;@0836A
	ret	;@0836E

; EXEC_FLAGS: the exec request's flags.
EXEC_FLAGS	db	0, 0, 0	;@0836F

; LOAD_PX_IMAGE, LOAD_XX_IMAGE, LOAD_YO_IMAGE, LOAD_MEMORY_IMAGE: the loaders LOAD_PROGRAM picks by
; COMM_PROGRAM_TYPE (5, 8, 6 and 7): the image at COMM_PROGRAM_POS put into the new task (its
; descriptors in the LDT, its segments allocated and filled, the environment and PSP selectors
; made, the TSS registers set from the header, flags 3202h), COMM_LOAD_ERROR set on a failure, the
; program file closed. They do not start it (RUN_TASK_REQUEST functions 4 and 5 do). (They were
; named EXEC_PROGRAM, EXEC_PROGRAM_2, EXEC_PROGRAM_3 and EXEC_PROGRAM_4.)
; LOAD_PX_IMAGE: type 5 ('PX' or 'XP' header): a 68h-byte header read from the file; YO_FLAGS bit 0
; sets FIX_SELECTOR_FAULT_ON, bit 1 the mode byte (EXEC_FLAGS+1), bit 2 EXEC_FLAGS+2; each segment
; allocated by its descriptor.
LOAD_PX_IMAGE:	push	bp	;@08372
	sub	sp, 68h	;@08373
	mov	bp, sp	;@08376
	mov	byte ptr es:[COMM_LOAD_ERROR], 0	;@08378
	mov	bx, word ptr es:[COMM_PROGRAM_POS]	;@0837E
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]	;@08383
	mov	cx, ax	;@08387
	mov	dx, bx	;@08389
	xor	al, al	;@0838B
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@0838D
	mov	ah, 42h	;@08392
	call	DOS_INT21	;@08394
	mov	cx, 68h	;@08397
	mov	ax, ss	;@0839A
	mov	ds, ax	;@0839C
	mov	dx, bp	;@0839E
	mov	ah, 3Fh	;@083A0
	call	DOS_INT21	;@083A2
	jae	@@1	;@083A5
	push	0	;@083A7
	push	30h	;@083A9
	call	SEND_TRACE	;@083AB
	add	sp, 4	;@083AE
	mov	byte ptr es:[COMM_LOAD_ERROR], al	;@083B1
	jmp	@@9	;@083B5
@@1:	cmp	ax, cx	;@083B8
	je	@@2	;@083BA
	push	0	;@083BC
	push	31h	;@083BE
	call	SEND_TRACE	;@083C0
	add	sp, 4	;@083C3
	mov	byte ptr es:[COMM_LOAD_ERROR], 0Dh	;@083C6
	jmp	@@9	;@083CC
@@2:	push	ds	;@083CF
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@083D0
	mov	bl, byte ptr ds:[KD_EXEC_MODE]	;@083D5
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@083D9
	mov	ax, word ptr [bp+YO_FLAGS]	;@083DE
	test	ax, 1	;@083E1
	je	@@3	;@083E4
	mov	word ptr ds:[FIX_SELECTOR_FAULT_ON], 1	;@083E6
@@3:	test	ax, 2	;@083EC
	je	@@4	;@083EF
	mov	bl, 1	;@083F1
@@4:	mov	byte ptr ds:[EXEC_FLAGS+1], bl	;@083F3
	test	ax, 4	;@083F7
	je	@@5	;@083FA
	mov	byte ptr ds:[EXEC_FLAGS+2], 1	;@083FC
	jmp	@@6	;@08401
@@5:	mov	byte ptr ds:[EXEC_FLAGS+2], 0	;@08404
@@6:	pop	ds	;@08409
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@0840A
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@0840D
	add	bx, 2	;@08410
	adc	ax, 0	;@08413
	push	cx	;@08416
	push	ds	;@08417
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@08418
	mov	cx, word ptr ds:[LDT_ENTRY_COUNT]	;@0841D
	sub	bx, cx	;@08421
	sbb	ax, 0	;@08423
	pop	ds	;@08426
	pop	cx	;@08427
	jl	@@7	;@08428
	push	0	;@0842A
	push	32h	;@0842C
	call	SEND_TRACE	;@0842E
	add	sp, 4	;@08431
	mov	byte ptr es:[COMM_LOAD_ERROR], 9	;@08434
	jmp	@@9	;@0843A
@@7:	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@0843D
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@08440
	push	ds	;@08443
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@08444
	mov	bx, word ptr ds:[KD_EXEC_EXTRA_SIZE]	;@08449
	pop	ds	;@0844D
	xor	ax, ax	;@0844E
	call	ALLOC_LINEAR_ROUNDED	;@08450
	cmp	ax, 0	;@08453
	je	@@8	;@08456
	push	0	;@08458
	push	33h	;@0845A
	call	SEND_TRACE	;@0845C
	add	sp, 4	;@0845F
	mov	byte ptr es:[COMM_LOAD_ERROR], 8	;@08462
	jmp	@@9	;@08468
@@8:	mov	ax, cx	;@0846B
	mov	bx, dx	;@0846D
	mov	word ptr es:[COMM_EXEC_ENV_BASE], bx	;@0846F
	mov	word ptr es:[COMM_EXEC_ENV_BASE+2], ax	;@08474
	call	@@41	;@08478
	call	@@66	;@0847B
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0	;@0847E
	jne	@@9	;@08484
	call	@@67	;@08486
@@9:	mov	al, byte ptr es:[COMM_LOAD_ERROR]	;@08489
	push	ax	;@0848D
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@0848E
	mov	ah, 3Eh	;@08493
	call	DOS_INT21	;@08495
	pop	ax	;@08498
	mov	byte ptr es:[COMM_LOAD_ERROR], al	;@08499
	add	sp, 68h	;@0849D
	pop	bp	;@084A0
	ret	;@084A1
@@10:	push	ax	;@084A2
	push	bx	;@084A3
	push	cx	;@084A4
	push	dx	;@084A5
	push	si	;@084A6
	push	di	;@084A7
	push	ds	;@084A8
	call	SET_WINDOW_BASE	;@084A9
	mov	ax, word ptr cs:SEL_WINDOW	;@084AC
	mov	ds, ax	;@084B0
@@11:	mov	bx, word ptr es:[COMM_EXEC_BYTES_LEFT]	;@084B2
	mov	ax, word ptr es:[COMM_EXEC_BYTES_LEFT+2]	;@084B7
	push	ax	;@084BB
	push	bx	;@084BC
	mov	bx, 8000h	;@084BD
	xor	ax, ax	;@084C0
	pop	dx	;@084C2
	pop	cx	;@084C3
	cmp	cx, ax	;@084C4
	jne	@@12	;@084C6
	cmp	dx, bx	;@084C8
	jae	@@13	;@084CA
	mov	bx, dx	;@084CC
	jmp	short @@13	;@084CE
@@12:	ja	@@13	;@084D0
	mov	ax, cx	;@084D2
	mov	bx, dx	;@084D4
@@13:	xor	cx, cx	;@084D6
	mov	cx, bx	;@084D8
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@084DA
	xor	dx, dx	;@084DF
	mov	ah, 3Fh	;@084E1
	call	DOS_INT21	;@084E3
	jae	@@14	;@084E6
	push	0	;@084E8
	push	30h	;@084EA
	call	SEND_TRACE	;@084EC
	add	sp, 4	;@084EF
	mov	byte ptr es:[COMM_LOAD_ERROR], al	;@084F2
	jmp	@@16	;@084F6
@@14:	cmp	ax, cx	;@084F9
	je	@@15	;@084FB
	jmp	@@16	;@084FD
@@15:	mov	bx, cx	;@08500
	xor	ax, ax	;@08502
	push	ax	;@08504
	push	bx	;@08505
	mov	bx, 800h	;@08506
	mov	al, 4	;@08509
	call	SHL_32	;@0850B
	call	ADVANCE_WINDOW	;@0850E
	mov	ax, word ptr cs:SEL_WINDOW	;@08511
	mov	ds, ax	;@08515
	mov	bx, word ptr es:[COMM_EXEC_BYTES_LEFT]	;@08517
	mov	ax, word ptr es:[COMM_EXEC_BYTES_LEFT+2]	;@0851C
	pop	dx	;@08520
	pop	cx	;@08521
	sub	bx, dx	;@08522
	sbb	ax, cx	;@08524
	mov	word ptr es:[COMM_EXEC_BYTES_LEFT], bx	;@08526
	mov	word ptr es:[COMM_EXEC_BYTES_LEFT+2], ax	;@0852B
	or	ax, bx	;@0852F
	je	@@16	;@08531
	jmp	@@11	;@08533
@@16:	pop	ds	;@08536
	pop	di	;@08537
	pop	si	;@08538
	pop	dx	;@08539
	pop	cx	;@0853A
	pop	bx	;@0853B
	pop	ax	;@0853C
	ret	;@0853D
	push	0	;@0853E
	push	31h	;@08540
	call	SEND_TRACE	;@08542
	add	sp, 4	;@08545
	mov	byte ptr es:[COMM_LOAD_ERROR], 0Dh	;@08548
	jmp	@@16	;@0854E
@@17:	cmp	di, -1	;@08550
	jne	@@20	;@08553
	mov	bx, word ptr [si+D_BASE_LO]	;@08555
	mov	al, byte ptr [si+D_BASE_MID]	;@08558
	mov	ah, byte ptr [si+D_BASE_HI]	;@0855B
	sub	bx, 100h	;@0855E
	sbb	ax, 0	;@08562
	jge	@@18	;@08565
	push	0	;@08567
	push	34h	;@08569
	call	SEND_TRACE	;@0856B
	add	sp, 4	;@0856E
	mov	byte ptr es:[COMM_LOAD_ERROR], 9	;@08571
	ret	;@08577
@@18:	mov	word ptr es:[COMM_EXEC_PSP_DESC], si	;@08578
	cmp	byte ptr cs:EXEC_FLAGS+2, 0	;@0857D
	je	@@20	;@08583
	xor	ax, ax	;@08585
	mov	bx, 100h	;@08587
	call	ALLOC_LINEAR_ROUNDED	;@0858A
	cmp	ax, 0	;@0858D
	je	@@19	;@08590
	jmp	@@24	;@08592
@@19:	mov	ax, cx	;@08595
	mov	bx, dx	;@08597
	mov	word ptr [si+D_BASE_LO], bx	;@08599
	mov	byte ptr [si+D_BASE_MID], al	;@0859C
	mov	byte ptr [si+D_BASE_HI], ah	;@0859F
	mov	word ptr es:[COMM_EXEC_PSP_BASE], bx	;@085A2
	mov	word ptr es:[COMM_EXEC_PSP_BASE+2], ax	;@085A7
	xor	ax, ax	;@085AB
	mov	bx, 100h	;@085AD
	call	SET_SEGMENT_SIZE	;@085B0
	ret	;@085B3
@@20:	mov	bx, word ptr [si+D_BASE_LO]	;@085B4
	mov	al, byte ptr [si+D_BASE_MID]	;@085B7
	mov	ah, byte ptr [si+D_BASE_HI]	;@085BA
	push	ax	;@085BD
	push	bx	;@085BE
	call	@@72	;@085BF
	add	bx, 1	;@085C2
	adc	ax, 0	;@085C5
	mov	word ptr es:[COMM_EXEC_BYTES_LEFT], bx	;@085C8
	mov	word ptr es:[COMM_EXEC_BYTES_LEFT+2], ax	;@085CD
	push	ax	;@085D1
	push	bx	;@085D2
	mov	bx, word ptr [si+D_BASE_LO]	;@085D3
	mov	al, byte ptr [si+D_BASE_MID]	;@085D6
	mov	ah, byte ptr [si+D_BASE_HI]	;@085D9
	pop	dx	;@085DC
	pop	cx	;@085DD
	add	bx, dx	;@085DE
	adc	ax, cx	;@085E0
	cmp	si, word ptr es:[COMM_EXEC_DATA_DESC]	;@085E2
	jne	@@21	;@085E7
	push	ax	;@085E9
	push	bx	;@085EA
	sub	bx, 1	;@085EB
	sbb	ax, 0	;@085EE
	mov	word ptr es:[COMM_EXEC_DATA_END], bx	;@085F1
	mov	word ptr es:[COMM_EXEC_DATA_END+2], ax	;@085F6
	mov	bx, word ptr [bp+YO_EXTRA_DATA]	;@085FA
	mov	ax, word ptr [bp+YO_EXTRA_DATA+2]	;@085FD
	pop	dx	;@08600
	pop	cx	;@08601
	add	bx, dx	;@08602
	adc	ax, cx	;@08604
@@21:	push	ax	;@08606
	push	bx	;@08607
	cmp	ax, 0Fh	;@08608
	jle	@@22	;@0860B
	add	bx, 0FFFh	;@0860D
	adc	ax, 0	;@08611
	push	cx	;@08614
	mov	cl, 0Ch	;@08615
	call	SHR_32_B	;@08617
	pop	cx	;@0861A
	push	cx	;@0861B
	mov	cl, 1	;@0861C
	shl	cl, 7	;@0861E
	and	byte ptr [si+D_LIMIT_HI], 7Fh	;@08621
	or	byte ptr [si+D_LIMIT_HI], cl	;@08625
	pop	cx	;@08628
	jmp	@@23	;@08629
@@22:	push	cx	;@0862C
	mov	cl, 0	;@0862D
	shl	cl, 7	;@0862F
	and	byte ptr [si+D_LIMIT_HI], 7Fh	;@08632
	or	byte ptr [si+D_LIMIT_HI], cl	;@08636
	pop	cx	;@08639
@@23:	sub	bx, 1	;@0863A
	sbb	ax, 0	;@0863D
	push	cx	;@08640
	mov	word ptr [si+D_LIMIT], bx	;@08641
	mov	cl, byte ptr [si+D_LIMIT_HI]	;@08643
	and	cl, 0F0h	;@08646
	and	al, 0Fh	;@08649
	or	cl, al	;@0864B
	mov	byte ptr [si+D_LIMIT_HI], cl	;@0864D
	pop	cx	;@08650
	pop	bx	;@08651
	pop	ax	;@08652
	add	bx, 0Fh	;@08653
	adc	ax, 0	;@08656
	and	bx, -10h	;@08659
	call	ALLOC_LINEAR_ROUNDED	;@0865C
	cmp	ax, 0	;@0865F
	je	@@25	;@08662
	pop	bx	;@08664
	pop	ax	;@08665
@@24:	push	0	;@08666
	push	35h	;@08668
	call	SEND_TRACE	;@0866A
	add	sp, 4	;@0866D
	mov	byte ptr es:[COMM_LOAD_ERROR], 8	;@08670
	ret	;@08676
@@25:	mov	ax, cx	;@08677
	mov	bx, dx	;@08679
	mov	word ptr [si+D_BASE_LO], bx	;@0867B
	mov	byte ptr [si+D_BASE_MID], al	;@0867E
	mov	byte ptr [si+D_BASE_HI], ah	;@08681
	cmp	di, -1	;@08684
	jne	@@26	;@08687
	mov	word ptr es:[COMM_EXEC_PSP_BASE], bx	;@08689
	mov	word ptr es:[COMM_EXEC_PSP_BASE+2], ax	;@0868E
@@26:	pop	dx	;@08692
	pop	cx	;@08693
	add	bx, dx	;@08694
	adc	ax, cx	;@08696
	call	@@10	;@08698
	ret	;@0869B
@@27:	mov	bx, word ptr [si+D_BASE_LO]	;@0869C
	mov	al, byte ptr [si+D_BASE_MID]	;@0869F
	mov	ah, byte ptr [si+D_BASE_HI]	;@086A2
	add	bx, word ptr es:[COMM_PROGRAM_POS]	;@086A5
	adc	ax, word ptr es:[COMM_PROGRAM_POS+2]	;@086AA
	add	bx, word ptr [bp+YO_IMAGE_OFFSET]	;@086AF
	adc	ax, word ptr [bp+YO_IMAGE_OFFSET+2]	;@086B2
	sub	bx, 100h	;@086B5
	sbb	ax, 0	;@086B9
	mov	cx, ax	;@086BC
	mov	dx, bx	;@086BE
	xor	al, al	;@086C0
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@086C2
	mov	ah, 42h	;@086C7
	call	DOS_INT21	;@086C9
	xor	ax, ax	;@086CC
	xor	bx, bx	;@086CE
	mov	word ptr [si+D_BASE_LO], bx	;@086D0
	mov	byte ptr [si+D_BASE_MID], al	;@086D3
	mov	byte ptr [si+D_BASE_HI], ah	;@086D6
	call	@@17	;@086D9
	ret	;@086DC
@@28:	cmp	di, -1	;@086DD
	jne	@@29	;@086E0
	push	0	;@086E2
	push	36h	;@086E4
	call	SEND_TRACE	;@086E6
	add	sp, 4	;@086E9
	mov	byte ptr es:[COMM_LOAD_ERROR], 9	;@086EC
	ret	;@086F2
@@29:	mov	bx, word ptr [di+D_BASE_LO]	;@086F3
	mov	al, byte ptr [di+D_BASE_MID]	;@086F6
	mov	ah, byte ptr [di+D_BASE_HI]	;@086F9
	mov	word ptr [si+D_BASE_LO], bx	;@086FC
	mov	byte ptr [si+D_BASE_MID], al	;@086FF
	mov	byte ptr [si+D_BASE_HI], ah	;@08702
	mov	bx, word ptr [di+D_LIMIT]	;@08705
	mov	al, byte ptr [di+D_LIMIT_HI]	;@08707
	and	ax, 0Fh	;@0870A
	push	cx	;@0870D
	mov	word ptr [si+D_LIMIT], bx	;@0870E
	mov	cl, byte ptr [si+D_LIMIT_HI]	;@08710
	and	cl, 0F0h	;@08713
	and	al, 0Fh	;@08716
	or	cl, al	;@08718
	mov	byte ptr [si+D_LIMIT_HI], cl	;@0871A
	pop	cx	;@0871D
	mov	al, byte ptr [di+D_LIMIT_HI]	;@0871E
	shr	al, 7	;@08721
	push	cx	;@08724
	mov	cl, al	;@08725
	shl	cl, 7	;@08727
	and	byte ptr [si+D_LIMIT_HI], 7Fh	;@0872A
	or	byte ptr [si+D_LIMIT_HI], cl	;@0872E
	pop	cx	;@08731
	ret	;@08732
@@30:	cmp	di, -1	;@08733
	jne	@@31	;@08736
	push	0	;@08738
	push	36h	;@0873A
	call	SEND_TRACE	;@0873C
	add	sp, 4	;@0873F
	mov	byte ptr es:[COMM_LOAD_ERROR], 9	;@08742
@@31:	cmp	di, word ptr es:[COMM_EXEC_DATA_DESC]	;@08748
	je	@@32	;@0874D
	jmp	@@36	;@0874F
@@32:	mov	bx, word ptr [si+D_BASE_LO]	;@08752
	mov	al, byte ptr [si+D_BASE_MID]	;@08755
	mov	ah, byte ptr [si+D_BASE_HI]	;@08758
	push	ax	;@0875B
	push	bx	;@0875C
	call	@@72	;@0875D
	pop	dx	;@08760
	pop	cx	;@08761
	add	bx, dx	;@08762
	adc	ax, cx	;@08764
	push	ax	;@08766
	push	bx	;@08767
	mov	bx, word ptr es:[COMM_EXEC_DATA_END]	;@08768
	mov	ax, word ptr es:[COMM_EXEC_DATA_END+2]	;@0876D
	pop	dx	;@08771
	pop	cx	;@08772
	sub	bx, dx	;@08773
	sbb	ax, cx	;@08775
	or	ax, bx	;@08777
	je	@@33	;@08779
	jmp	@@36	;@0877B
@@33:	call	@@72	;@0877E
	push	ax	;@08781
	push	bx	;@08782
	mov	bx, word ptr [bp+YO_EXTRA_DATA]	;@08783
	mov	ax, word ptr [bp+YO_EXTRA_DATA+2]	;@08786
	pop	dx	;@08789
	pop	cx	;@0878A
	add	bx, dx	;@0878B
	adc	ax, cx	;@0878D
	cmp	ax, 0Fh	;@0878F
	jle	@@34	;@08792
	add	bx, 0FFFh	;@08794
	adc	ax, 0	;@08798
	push	cx	;@0879B
	mov	cl, 0Ch	;@0879C
	call	SHR_32_B	;@0879E
	pop	cx	;@087A1
	push	cx	;@087A2
	mov	cl, 1	;@087A3
	shl	cl, 7	;@087A5
	and	byte ptr [si+D_LIMIT_HI], 7Fh	;@087A8
	or	byte ptr [si+D_LIMIT_HI], cl	;@087AC
	pop	cx	;@087AF
	jmp	@@35	;@087B0
@@34:	push	cx	;@087B3
	mov	cl, 0	;@087B4
	shl	cl, 7	;@087B6
	and	byte ptr [si+D_LIMIT_HI], 7Fh	;@087B9
	or	byte ptr [si+D_LIMIT_HI], cl	;@087BD
	pop	cx	;@087C0
@@35:	push	cx	;@087C1
	mov	word ptr [si+D_LIMIT], bx	;@087C2
	mov	cl, byte ptr [si+D_LIMIT_HI]	;@087C4
	and	cl, 0F0h	;@087C7
	and	al, 0Fh	;@087CA
	or	cl, al	;@087CC
	mov	byte ptr [si+D_LIMIT_HI], cl	;@087CE
	pop	cx	;@087D1
@@36:	mov	bx, word ptr [di+D_BASE_LO]	;@087D2
	mov	al, byte ptr [di+D_BASE_MID]	;@087D5
	mov	ah, byte ptr [di+D_BASE_HI]	;@087D8
	push	ax	;@087DB
	push	bx	;@087DC
	mov	bx, word ptr [si+D_BASE_LO]	;@087DD
	mov	al, byte ptr [si+D_BASE_MID]	;@087E0
	mov	ah, byte ptr [si+D_BASE_HI]	;@087E3
	pop	dx	;@087E6
	pop	cx	;@087E7
	add	bx, dx	;@087E8
	adc	ax, cx	;@087EA
	push	ax	;@087EC
	push	bx	;@087ED
	mov	word ptr [si+D_BASE_LO], bx	;@087EE
	mov	byte ptr [si+D_BASE_MID], al	;@087F1
	mov	byte ptr [si+D_BASE_HI], ah	;@087F4
	call	@@72	;@087F7
	pop	dx	;@087FA
	pop	cx	;@087FB
	add	bx, dx	;@087FC
	adc	ax, cx	;@087FE
	push	ax	;@08800
	push	bx	;@08801
	mov	bx, word ptr [di+D_BASE_LO]	;@08802
	mov	al, byte ptr [di+D_BASE_MID]	;@08805
	mov	ah, byte ptr [di+D_BASE_HI]	;@08808
	push	ax	;@0880B
	push	bx	;@0880C
	call	@@72	;@0880D
	pop	dx	;@08810
	pop	cx	;@08811
	add	bx, dx	;@08812
	adc	ax, cx	;@08814
	pop	dx	;@08816
	pop	cx	;@08817
	sub	bx, dx	;@08818
	sbb	ax, cx	;@0881A
	ret	;@0881C

; The segment LOAD_PX_IMAGE remembers for reuse: its base and limit.
EXEC_CACHED_BASE_HI	dw	0	;@0881D
EXEC_CACHED_BASE_LO	dw	0
EXEC_CACHED_LIMIT_HI	dw	0
EXEC_CACHED_LIMIT_LO	dw	0
@@37:	push	ax	;@08825
	push	bx	;@08826
	push	cx	;@08827
	push	dx	;@08828
	push	ds	;@08829
	mov	bx, word ptr [si+D_BASE_LO]	;@0882A
	mov	al, byte ptr [si+D_BASE_MID]	;@0882D
	mov	ah, byte ptr [si+D_BASE_HI]	;@08830
	mov	cx, ax	;@08833
	mov	dx, bx	;@08835
	mov	bx, word ptr [si+D_LIMIT]	;@08837
	mov	al, byte ptr [si+D_LIMIT_HI]	;@08839
	and	ax, 0Fh	;@0883C
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@0883F
	mov	word ptr ds:[EXEC_CACHED_BASE_HI], cx	;@08844
	mov	word ptr ds:[EXEC_CACHED_BASE_LO], dx	;@08848
	mov	word ptr ds:[EXEC_CACHED_LIMIT_HI], ax	;@0884C
	mov	word ptr ds:[EXEC_CACHED_LIMIT_LO], bx	;@0884F
	pop	ds	;@08853
	pop	dx	;@08854
	pop	cx	;@08855
	pop	bx	;@08856
	pop	ax	;@08857
	ret	;@08858
@@38:	push	ax	;@08859
	push	bx	;@0885A
	mov	bx, word ptr [si+D_BASE_LO]	;@0885B
	mov	al, byte ptr [si+D_BASE_MID]	;@0885E
	mov	ah, byte ptr [si+D_BASE_HI]	;@08861
	cmp	ax, word ptr cs:EXEC_CACHED_BASE_HI	;@08864
	jne	@@39	;@08869
	cmp	bx, word ptr cs:EXEC_CACHED_BASE_LO	;@0886B
	jne	@@39	;@08870
	mov	bx, word ptr [si+D_LIMIT]	;@08872
	mov	al, byte ptr [si+D_LIMIT_HI]	;@08874
	and	ax, 0Fh	;@08877
	cmp	ax, word ptr cs:EXEC_CACHED_LIMIT_HI	;@0887A
	jne	@@39	;@0887F
	cmp	bx, word ptr cs:EXEC_CACHED_LIMIT_LO	;@08881
	jne	@@39	;@08886
	stc	;@08888
	jmp	short @@40	;@08889
@@39:	clc	;@0888B
@@40:	pop	bx	;@0888C
	pop	ax	;@0888D
	ret	;@0888E
@@41:	mov	bx, word ptr [bp+YO_DESC_OFFSET]	;@0888F
	mov	ax, word ptr [bp+YO_DESC_OFFSET+2]	;@08892
	push	ax	;@08895
	push	bx	;@08896
	mov	bx, word ptr es:[COMM_PROGRAM_POS]	;@08897
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]	;@0889C
	pop	dx	;@088A0
	pop	cx	;@088A1
	add	bx, dx	;@088A2
	adc	ax, cx	;@088A4
	mov	cx, ax	;@088A6
	mov	dx, bx	;@088A8
	xor	al, al	;@088AA
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@088AC
	mov	ah, 42h	;@088B1
	call	DOS_INT21	;@088B3
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@088B6
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@088B9
	push	cx	;@088BC
	mov	cl, 3	;@088BD
	call	SHL_32_B	;@088BF
	pop	cx	;@088C2
	xor	cx, cx	;@088C3
	mov	cx, bx	;@088C5
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@088C7
	call	TASK_LDT_DATA	;@088CC
	xor	dx, dx	;@088CF
	mov	ah, 3Fh	;@088D1
	call	DOS_INT21	;@088D3
	jae	@@42	;@088D6
	push	0	;@088D8
	push	37h	;@088DA
	call	SEND_TRACE	;@088DC
	add	sp, 4	;@088DF
	mov	byte ptr es:[COMM_LOAD_ERROR], al	;@088E2
	ret	;@088E6
@@42:	cmp	ax, cx	;@088E7
	je	@@43	;@088E9
	push	0	;@088EB
	push	31h	;@088ED
	call	SEND_TRACE	;@088EF
	add	sp, 4	;@088F2
	mov	byte ptr es:[COMM_LOAD_ERROR], 0Dh	;@088F5
	ret	;@088FB
@@43:	mov	bx, word ptr es:[COMM_PROGRAM_POS]	;@088FC
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]	;@08901
	add	bx, word ptr [bp+YO_IMAGE_OFFSET]	;@08905
	adc	ax, word ptr [bp+YO_IMAGE_OFFSET+2]	;@08908
	mov	cx, ax	;@0890B
	mov	dx, bx	;@0890D
	xor	al, al	;@0890F
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@08911
	mov	ah, 42h	;@08916
	call	DOS_INT21	;@08918
	xor	si, si	;@0891B
	xor	di, di	;@0891D
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@0891F
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@08922
@@44:	mov	dx, word ptr [si+D_LIMIT_HI]	;@08925
	shr	dx, 4	;@08928
	and	dx, 3	;@0892B
	cmp	dx, 0	;@0892E
	jne	@@45	;@08931
	mov	di, si	;@08933
@@45:	add	si, 8	;@08935
	sub	bx, 1	;@08938
	sbb	ax, 0	;@0893B
	mov	cx, bx	;@0893E
	or	cx, ax	;@08940
	jne	@@44	;@08942
	mov	word ptr es:[COMM_EXEC_DATA_DESC], di	;@08944
	xor	si, si	;@08949
	mov	di, 0FFFFh	;@0894B
@@46:	mov	ax, word ptr [si+D_LIMIT]	;@0894E
	or	ax, word ptr [si+D_BASE_LO]	;@08950
	or	ax, word ptr [si+D_BASE_MID]	;@08953
	or	ax, word ptr [si+D_LIMIT_HI]	;@08956
	jne	@@47	;@08959
	jmp	@@63	;@0895B
@@47:	mov	ax, word ptr [si+D_BASE_MID]	;@0895E
	and	ax, 1800h	;@08961
	cmp	ax, 1800h	;@08964
	jne	@@48	;@08967
	mov	ax, word ptr [si+D_LIMIT_HI]	;@08969
	test	ax, 40h	;@0896C
	je	@@48	;@0896F
	push	0	;@08971
	push	38h	;@08973
	call	SEND_TRACE	;@08975
	add	sp, 4	;@08978
	mov	byte ptr es:[COMM_LOAD_ERROR], 1	;@0897B
	ret	;@08981
@@48:	mov	ax, word ptr [si+D_LIMIT_HI]	;@08982
	push	ax	;@08985
	shr	ax, 4	;@08986
	and	ax, 3	;@08989
	pop	dx	;@0898C
	and	dx, -31h	;@0898D
	mov	word ptr [si+D_LIMIT_HI], dx	;@08990
	cmp	ax, 2	;@08993
	jne	@@50	;@08996
	cmp	byte ptr cs:EXEC_FLAGS+2, 0	;@08998
	je	@@50	;@0899E
	call	@@38	;@089A0
	jae	@@49	;@089A3
	mov	ax, 1	;@089A5
	jmp	@@50	;@089A8
@@49:	call	@@37	;@089AB
	mov	ax, 7	;@089AE
@@50:	push	ax	;@089B1
	cmp	ax, 0	;@089B2
	jne	@@51	;@089B5
	call	@@17	;@089B7
	mov	di, si	;@089BA
	jmp	@@54	;@089BC
@@51:	cmp	ax, 1	;@089BF
	jne	@@52	;@089C2
	call	@@28	;@089C4
	jmp	@@54	;@089C7
@@52:	cmp	ax, 2	;@089CA
	jne	@@53	;@089CD
	call	@@30	;@089CF
	jmp	@@54	;@089D2
@@53:	cmp	ax, 7	;@089D5
	jne	@@54	;@089D8
	call	@@27	;@089DA
	mov	di, si	;@089DD
@@54:	cmp	byte ptr es:[COMM_LOAD_ERROR], 0	;@089DF
	je	@@55	;@089E5
	pop	ax	;@089E7
	jmp	@@65	;@089E8
@@55:	call	@@72	;@089EB
	pop	cx	;@089EE
	push	es	;@089EF
	add	bx, 1	;@089F0
	adc	ax, 0	;@089F3
	call	TASK_GDT_ALIAS	;@089F6
	mov	word ptr es:[si+SG_SIZE_LO], bx	;@089F9
	mov	word ptr es:[si+SG_SIZE_HI], ax	;@089FD
	cmp	byte ptr cs:EXEC_FLAGS+1, 0	;@08A01
	jne	@@56	;@08A07
	mov	cx, 0	;@08A09
@@56:	cmp	cx, 0	;@08A0C
	jne	@@57	;@08A0F
	mov	word ptr es:[si+SG_FLAGS], 8000h	;@08A11
	mov	word ptr es:[si+SG_LINK], 0	;@08A16
	jmp	@@60	;@08A1C
@@57:	cmp	cx, 7	;@08A1F
	jne	@@58	;@08A22
	mov	word ptr es:[si+SG_FLAGS], 8000h	;@08A24
	mov	word ptr es:[si+SG_LINK], 0	;@08A29
	jmp	@@60	;@08A2F
@@58:	cmp	cx, 1	;@08A32
	jne	@@59	;@08A35
	mov	word ptr es:[si+SG_FLAGS], 8000h	;@08A37
	mov	cx, di	;@08A3C
	shr	cx, 3	;@08A3E
	or	ch, 40h	;@08A41
	mov	word ptr es:[si+SG_LINK], cx	;@08A44
	jmp	@@60	;@08A48
@@59:	cmp	cx, 2	;@08A4B
	jne	@@60	;@08A4E
	mov	cx, di	;@08A50
	shr	cx, 3	;@08A52
	or	ch, 80h	;@08A55
	mov	word ptr es:[si+SG_FLAGS], cx	;@08A58
	mov	word ptr es:[si+SG_LINK], 0A000h	;@08A5B
	or	word ptr es:[di+SG_FLAGS], 4000h	;@08A61
@@60:	pop	es	;@08A66
	cmp	ax, 0	;@08A67
	je	@@61	;@08A6A
	mov	ax, 0	;@08A6C
	mov	bx, 0FFFFh	;@08A6F
	push	cx	;@08A72
	mov	word ptr [si+D_LIMIT], bx	;@08A73
	mov	cl, byte ptr [si+D_LIMIT_HI]	;@08A75
	and	cl, 0F0h	;@08A78
	and	al, 0Fh	;@08A7B
	or	cl, al	;@08A7D
	mov	byte ptr [si+D_LIMIT_HI], cl	;@08A7F
	pop	cx	;@08A82
	push	cx	;@08A83
	mov	cl, 0	;@08A84
	shl	cl, 7	;@08A86
	and	byte ptr [si+D_LIMIT_HI], 7Fh	;@08A89
	or	byte ptr [si+D_LIMIT_HI], cl	;@08A8D
	pop	cx	;@08A90
@@61:	push	ds	;@08A91
	call	TASK_DATA	;@08A92
	cmp	word ptr ds:[TASK_LDT_TOP], si	;@08A95
	jae	@@62	;@08A99
	mov	word ptr ds:[TASK_LDT_TOP], si	;@08A9B
@@62:	pop	ds	;@08A9F
@@63:	add	si, 8	;@08AA0
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@08AA3
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@08AA6
	sub	bx, 1	;@08AA9
	sbb	ax, 0	;@08AAC
	mov	word ptr [bp+YO_DESC_COUNT], bx	;@08AAF
	mov	word ptr [bp+YO_DESC_COUNT+2], ax	;@08AB2
	or	ax, bx	;@08AB5
	cmp	ax, 0	;@08AB7
	je	@@64	;@08ABA
	jmp	@@46	;@08ABC
@@64:	ret	;@08ABF
@@65:	push	es	;@08AC0
	push	di	;@08AC1
	push	ds	;@08AC2
	pop	es	;@08AC3
	xor	di, di	;@08AC4
	mov	di, si	;@08AC6
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@08AC8
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@08ACB
	push	cx	;@08ACE
	mov	cl, 3	;@08ACF
	call	SHL_32_B	;@08AD1
	pop	cx	;@08AD4
	xor	cx, cx	;@08AD5
	mov	cx, bx	;@08AD7
	xor	ax, ax	;@08AD9
	call	FILL_BYTES	;@08ADB
	pop	di	;@08ADE
	pop	es	;@08ADF
	ret	;@08AE0
@@66:	push	ds	;@08AE1
	call	TASK_DATA	;@08AE2
	mov	ax, 1	;@08AE5
	call	ALLOC_SELECTORS	;@08AE8
	push	bx	;@08AEB
	push	0FFFFh	;@08AEC
	push	word ptr es:[COMM_EXEC_ENV_BASE+2]	;@08AEE
	push	word ptr es:[COMM_EXEC_ENV_BASE]	;@08AF3
	push	0	;@08AF8
	mov	ax, ds	;@08AFA
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@08AFC
	push	word ptr ds:[KD_EXEC_EXTRA_SIZE]	;@08B01
	mov	ds, ax	;@08B05
	push	92h	;@08B07
	push	0	;@08B0A
	call	MAKE_SELECTOR	;@08B0C
	mov	word ptr es:[COMM_EXEC_ENV_SEL], ax	;@08B0F
	mov	word ptr ds:[TASK_ENV_SEL], ax	;@08B13
	mov	ax, 1	;@08B16
	call	ALLOC_SELECTORS	;@08B19
	push	bx	;@08B1C
	mov	ax, word ptr es:[COMM_EXEC_PSP_DESC]	;@08B1D
	shr	ax, 3	;@08B21
	push	ax	;@08B24
	push	word ptr es:[COMM_EXEC_PSP_BASE+2]	;@08B25
	push	word ptr es:[COMM_EXEC_PSP_BASE]	;@08B2A
	push	0	;@08B2F
	push	100h	;@08B31
	push	92h	;@08B34
	push	0	;@08B37
	call	MAKE_SELECTOR	;@08B39
	mov	word ptr es:[COMM_EXEC_PSP_SEL], ax	;@08B3C
	mov	word ptr ds:[TASK_PSP_SEL], ax	;@08B40
	pop	ds	;@08B43
	ret	;@08B44
@@67:	call	TASK_DATA	;@08B45
	mov	ax, word ptr [bp+YO_DS+YO68]	;@08B48
	mov	dx, 4453h	;@08B4B
	call	@@68	;@08B4E
	mov	word ptr ds:[T_DS], ax	;@08B51
	mov	ax, word ptr [bp+YO_SS+YO68]	;@08B54
	mov	dx, 5353h	;@08B57
	call	@@68	;@08B5A
	mov	word ptr ds:[T_SS], ax	;@08B5D
	mov	ax, word ptr [bp+YO_CS+YO68]	;@08B60
	mov	dx, 4353h	;@08B63
	call	@@68	;@08B66
	mov	word ptr ds:[T_CS], ax	;@08B69
	mov	ax, word ptr [bp+YO_ES+YO68]	;@08B6C
	mov	dx, 4553h	;@08B6F
	call	@@68	;@08B72
	mov	word ptr ds:[T_ES], ax	;@08B75
	mov	bx, word ptr [bp+YO_EDI+YO68]	;@08B78
	mov	ax, word ptr [bp+YO_EDI+2+YO68]	;@08B7B
	mov	word ptr ds:[T_DI], bx	;@08B7E
	mov	bx, word ptr [bp+YO_ESI+YO68]	;@08B82
	mov	ax, word ptr [bp+YO_ESI+2+YO68]	;@08B85
	mov	word ptr ds:[T_SI], bx	;@08B88
	mov	bx, word ptr [bp+YO_EBP+YO68]	;@08B8C
	mov	ax, word ptr [bp+YO_EBP+2+YO68]	;@08B8F
	mov	word ptr ds:[T_BP], bx	;@08B92
	mov	bx, word ptr [bp+YO_ESP+YO68]	;@08B96
	mov	ax, word ptr [bp+YO_ESP+2+YO68]	;@08B99
	mov	word ptr ds:[T_SP], bx	;@08B9C
	mov	bx, word ptr [bp+YO_EBX+YO68]	;@08BA0
	mov	ax, word ptr [bp+YO_EBX+2+YO68]	;@08BA3
	mov	word ptr ds:[T_BX], bx	;@08BA6
	mov	bx, word ptr [bp+YO_EDX+YO68]	;@08BAA
	mov	ax, word ptr [bp+YO_EDX+2+YO68]	;@08BAD
	mov	word ptr ds:[T_DX], bx	;@08BB0
	mov	bx, word ptr [bp+YO_ECX+YO68]	;@08BB4
	mov	ax, word ptr [bp+YO_ECX+2+YO68]	;@08BB7
	mov	word ptr ds:[T_CX], bx	;@08BBA
	mov	bx, word ptr [bp+YO_EAX+YO68]	;@08BBE
	mov	ax, word ptr [bp+YO_EAX+2+YO68]	;@08BC1
	mov	word ptr ds:[T_AX], bx	;@08BC4
	mov	bx, word ptr [bp+YO_EIP+YO68]	;@08BC8
	mov	ax, word ptr [bp+YO_EIP+2+YO68]	;@08BCB
	mov	word ptr ds:[T_IP], bx	;@08BCE
	mov	bx, 3202h	;@08BD2
	mov	word ptr ds:[T_FLAGS], bx	;@08BD5
	ret	;@08BD9
@@68:	cmp	dx, 5353h	;@08BDA
	jne	@@69	;@08BDE
	push	ds	;@08BE0
	push	si	;@08BE1
	push	cx	;@08BE2
	mov	cx, ax	;@08BE3
	call	DESCRIPTOR_ADDRESS	;@08BE5
	pop	cx	;@08BE8
	and	byte ptr [si+D_ACCESS], 0F7h	;@08BE9
	or	byte ptr [si+D_ACCESS], 20h	;@08BED
	pop	si	;@08BF1
	pop	ds	;@08BF2
@@69:	cmp	ax, 3	;@08BF3
	ja	@@70	;@08BF6
	ret	;@08BF8
@@70:	lar	bx, ax	;@08BF9
	jne	@@71	;@08BFC
	ret	;@08BFE
@@71:	push	ax	;@08BFF
	push	2	;@08C00
	push	50h	;@08C02
	call	SEND_TRACE	;@08C04
	add	sp, 6	;@08C07
	mov	ax, 3	;@08C0A
	ret	;@08C0D
@@72:	push	cx	;@08C0E
	push	dx	;@08C0F
	mov	bx, word ptr [si+D_LIMIT]	;@08C10
	mov	al, byte ptr [si+D_LIMIT_HI]	;@08C12
	mov	cl, al	;@08C15
	and	ax, 0Fh	;@08C17
	and	cl, 80h	;@08C1A
	je	@@73	;@08C1D
	push	cx	;@08C1F
	mov	cl, 0Ch	;@08C20
	call	SHL_32_B	;@08C22
	pop	cx	;@08C25
	add	bx, 0FFFh	;@08C26
	adc	ax, 0	;@08C2A
@@73:	pop	dx	;@08C2D
	pop	cx	;@08C2E
	ret	;@08C2F
EXEC2_FLAGS	db	0, 0	; LOAD_XX_IMAGE's copy of KD_EXEC_MODE and a cleared byte (written, never read)	;@08C30
; LOAD_XX_IMAGE: type 8 ('XX' header or .EXX; LOAD_XX_TASK): as LOAD_YO_IMAGE, but from
; the first descriptor that is not present on, the entries are only recorded (SG_FLAGS in use and
; DOS memory, SG_LINK bit 15).
LOAD_XX_IMAGE:	push	bp	;@08C32
	sub	sp, 64h	;@08C33
	mov	bp, sp	;@08C36
	mov	byte ptr es:[COMM_LOAD_ERROR], 0	;@08C38
	mov	bx, word ptr es:[COMM_PROGRAM_POS]	;@08C3E
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]	;@08C43
	mov	cx, ax	;@08C47
	mov	dx, bx	;@08C49
	xor	al, al	;@08C4B
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@08C4D
	mov	ah, 42h	;@08C52
	call	DOS_INT21	;@08C54
	mov	cx, 64h	;@08C57
	mov	ax, ss	;@08C5A
	mov	ds, ax	;@08C5C
	mov	dx, bp	;@08C5E
	mov	ah, 3Fh	;@08C60
	call	DOS_INT21	;@08C62
	jae	@@1	;@08C65
	push	0	;@08C67
	push	30h	;@08C69
	call	SEND_TRACE	;@08C6B
	add	sp, 4	;@08C6E
	mov	byte ptr es:[COMM_LOAD_ERROR], al	;@08C71
	jmp	@@5	;@08C75
@@1:	cmp	ax, cx	;@08C78
	je	@@2	;@08C7A
	push	0	;@08C7C
	push	31h	;@08C7E
	call	SEND_TRACE	;@08C80
	add	sp, 4	;@08C83
	mov	byte ptr es:[COMM_LOAD_ERROR], 0Dh	;@08C86
	jmp	@@5	;@08C8C
@@2:	push	ds	;@08C8F
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@08C90
	mov	bl, byte ptr ds:[KD_EXEC_MODE]	;@08C95
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@08C99
	mov	byte ptr ds:[EXEC2_FLAGS], bl	;@08C9E
	mov	byte ptr ds:[EXEC2_FLAGS+1], 0	;@08CA2
	pop	ds	;@08CA7
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@08CA8
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@08CAB
	add	bx, 2	;@08CAE
	adc	ax, 0	;@08CB1
	push	cx	;@08CB4
	push	ds	;@08CB5
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@08CB6
	mov	cx, word ptr ds:[LDT_ENTRY_COUNT]	;@08CBB
	sub	bx, cx	;@08CBF
	sbb	ax, 0	;@08CC1
	pop	ds	;@08CC4
	pop	cx	;@08CC5
	jl	@@3	;@08CC6
	push	0	;@08CC8
	push	32h	;@08CCA
	call	SEND_TRACE	;@08CCC
	add	sp, 4	;@08CCF
	mov	byte ptr es:[COMM_LOAD_ERROR], 9	;@08CD2
	jmp	@@5	;@08CD8
@@3:	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@08CDB
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@08CDE
	push	ds	;@08CE1
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@08CE2
	mov	bx, word ptr ds:[KD_EXEC_EXTRA_SIZE]	;@08CE7
	pop	ds	;@08CEB
	xor	ax, ax	;@08CEC
	call	ALLOC_LINEAR_ROUNDED	;@08CEE
	cmp	ax, 0	;@08CF1
	je	@@4	;@08CF4
	push	0	;@08CF6
	push	33h	;@08CF8
	call	SEND_TRACE	;@08CFA
	add	sp, 4	;@08CFD
	mov	byte ptr es:[COMM_LOAD_ERROR], 8	;@08D00
	jmp	@@5	;@08D06
@@4:	mov	ax, cx	;@08D09
	mov	bx, dx	;@08D0B
	mov	word ptr es:[COMM_EXEC_ENV_BASE], bx	;@08D0D
	mov	word ptr es:[COMM_EXEC_ENV_BASE+2], ax	;@08D12
	call	@@6	;@08D16
	call	@@22	;@08D19
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0	;@08D1C
	jne	@@5	;@08D22
	call	@@23	;@08D24
@@5:	mov	al, byte ptr es:[COMM_LOAD_ERROR]	;@08D27
	push	ax	;@08D2B
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@08D2C
	mov	ah, 3Eh	;@08D31
	call	DOS_INT21	;@08D33
	pop	ax	;@08D36
	mov	byte ptr es:[COMM_LOAD_ERROR], al	;@08D37
	add	sp, 64h	;@08D3B
	pop	bp	;@08D3E
	ret	;@08D3F
@@6:	mov	bx, word ptr [bp+YO_DESC_OFFSET]	;@08D40
	mov	ax, word ptr [bp+YO_DESC_OFFSET+2]	;@08D43
	push	ax	;@08D46
	push	bx	;@08D47
	mov	bx, word ptr es:[COMM_PROGRAM_POS]	;@08D48
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]	;@08D4D
	pop	dx	;@08D51
	pop	cx	;@08D52
	add	bx, dx	;@08D53
	adc	ax, cx	;@08D55
	mov	cx, ax	;@08D57
	mov	dx, bx	;@08D59
	xor	al, al	;@08D5B
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@08D5D
	mov	ah, 42h	;@08D62
	call	DOS_INT21	;@08D64
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@08D67
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@08D6A
	push	cx	;@08D6D
	mov	cl, 3	;@08D6E
	call	SHL_32_B	;@08D70
	pop	cx	;@08D73
	xor	cx, cx	;@08D74
	mov	cx, bx	;@08D76
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@08D78
	call	TASK_LDT_DATA	;@08D7D
	xor	dx, dx	;@08D80
	mov	ah, 3Fh	;@08D82
	call	DOS_INT21	;@08D84
	jae	@@7	;@08D87
	push	0	;@08D89
	push	37h	;@08D8B
	call	SEND_TRACE	;@08D8D
	add	sp, 4	;@08D90
	mov	byte ptr es:[COMM_LOAD_ERROR], al	;@08D93
	ret	;@08D97
@@7:	cmp	ax, cx	;@08D98
	je	@@8	;@08D9A
	push	0	;@08D9C
	push	31h	;@08D9E
	call	SEND_TRACE	;@08DA0
	add	sp, 4	;@08DA3
	mov	byte ptr es:[COMM_LOAD_ERROR], 0Dh	;@08DA6
	ret	;@08DAC
@@8:	mov	bx, word ptr es:[COMM_PROGRAM_POS]	;@08DAD
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]	;@08DB2
	add	bx, word ptr [bp+YO_IMAGE_OFFSET]	;@08DB6
	adc	ax, word ptr [bp+YO_IMAGE_OFFSET+2]	;@08DB9
	mov	cx, ax	;@08DBC
	mov	dx, bx	;@08DBE
	xor	al, al	;@08DC0
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@08DC2
	mov	ah, 42h	;@08DC7
	call	DOS_INT21	;@08DC9
	mov	bx, word ptr [bp+YO_MEMORY_SIZE]	;@08DCC
	mov	ax, word ptr [bp+YO_MEMORY_SIZE+2]	;@08DCF
	add	bx, 100h	;@08DD2
	adc	ax, 0	;@08DD6
	call	ALLOC_LINEAR_ROUNDED	;@08DD9
	cmp	ax, 0	;@08DDC
	je	@@9	;@08DDF
	push	0	;@08DE1
	push	35h	;@08DE3
	call	SEND_TRACE	;@08DE5
	add	sp, 4	;@08DE8
	mov	byte ptr es:[COMM_LOAD_ERROR], 8	;@08DEB
	ret	;@08DF1
@@9:	mov	ax, cx	;@08DF2
	mov	bx, dx	;@08DF4
	mov	word ptr es:[COMM_EXEC_PSP_BASE], bx	;@08DF6
	mov	word ptr es:[COMM_EXEC_PSP_BASE+2], ax	;@08DFB
	add	bx, 100h	;@08DFF
	adc	ax, 0	;@08E03
	call	SET_WINDOW_BASE	;@08E06
	mov	bx, word ptr [bp+YO_IMAGE_SIZE]	;@08E09
	mov	ax, word ptr [bp+YO_IMAGE_SIZE+2]	;@08E0C
@@10:	mov	ax, word ptr cs:SEL_WINDOW	;@08E0F
	mov	ds, ax	;@08E13
	mov	bx, word ptr [bp+YO_IMAGE_SIZE]	;@08E15
	mov	ax, word ptr [bp+YO_IMAGE_SIZE+2]	;@08E18
	or	ax, ax	;@08E1B
	jne	@@11	;@08E1D
	or	bx, bx	;@08E1F
	je	@@15	;@08E21
	cmp	bx, 1000h	;@08E23
	jb	@@12	;@08E27
@@11:	mov	bx, 1000h	;@08E29
@@12:	sub	word ptr [bp+YO_IMAGE_SIZE], bx	;@08E2C
	sbb	word ptr [bp+YO_IMAGE_SIZE+2], 0	;@08E2F
	xor	cx, cx	;@08E33
	mov	cx, bx	;@08E35
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@08E37
	xor	dx, dx	;@08E3C
	mov	ah, 3Fh	;@08E3E
	call	DOS_INT21	;@08E40
	jae	@@13	;@08E43
	push	0	;@08E45
	push	30h	;@08E47
	call	SEND_TRACE	;@08E49
	add	sp, 4	;@08E4C
	mov	byte ptr es:[COMM_LOAD_ERROR], al	;@08E4F
	jmp	@@15	;@08E53
@@13:	cmp	ax, cx	;@08E56
	je	@@14	;@08E58
	jmp	@@15	;@08E5A
@@14:	mov	bx, word ptr ds:[MEMBLK_SIGNATURE]	;@08E5D
	mov	ax, word ptr ds:[LOADED_DATA_HIGH]	;@08E61
	xor	ax, ax	;@08E64
	mov	bx, cx	;@08E66
	call	ADVANCE_WINDOW	;@08E68
	jmp	@@10	;@08E6B
@@15:	xor	si, si	;@08E6D
	xor	di, di	;@08E6F
	call	TASK_LDT_DATA	;@08E71
	mov	bx, word ptr [si+D_BASE_LO]	;@08E74
	mov	al, byte ptr [si+D_BASE_MID]	;@08E77
	mov	ah, byte ptr [si+D_BASE_HI]	;@08E7A
	add	bx, word ptr es:[COMM_EXEC_PSP_BASE]	;@08E7D
	adc	ax, word ptr es:[COMM_EXEC_PSP_BASE+2]	;@08E82
	push	ax	;@08E87
	push	bx	;@08E88
	mov	word ptr [si+D_BASE_LO], bx	;@08E89
	mov	byte ptr [si+D_BASE_MID], al	;@08E8C
	mov	byte ptr [si+D_BASE_HI], ah	;@08E8F
	pop	bx	;@08E92
	pop	ax	;@08E93
	mov	word ptr [si+8+D_BASE_LO], bx	;@08E94
	mov	byte ptr [si+8+D_BASE_MID], al	;@08E97
	mov	byte ptr [si+8+D_BASE_HI], ah	;@08E9A
	call	@@27	;@08E9D
	mov	word ptr es:[COMM_EXEC_PSP_DESC], si	;@08EA0
	mov	di, si	;@08EA5
	push	es	;@08EA7
	add	bx, 1	;@08EA8
	adc	ax, 0	;@08EAB
	call	TASK_GDT_ALIAS	;@08EAE
	mov	word ptr es:[si+SG_SIZE_LO], bx	;@08EB1
	mov	word ptr es:[si+SG_SIZE_HI], ax	;@08EB5
	mov	word ptr es:[si+8+SG_SIZE_LO], bx	;@08EB9
	mov	word ptr es:[si+8+SG_SIZE_HI], ax	;@08EBD
	mov	word ptr es:[si+SG_FLAGS], 8000h	;@08EC1
	mov	word ptr es:[si+SG_LINK], 0	;@08EC6
	mov	word ptr es:[si+8+SG_FLAGS], 8000h	;@08ECC
	mov	cx, si	;@08ED2
	shr	cx, 3	;@08ED4
	or	ch, 40h	;@08ED7
	mov	word ptr es:[si+8+SG_LINK], cx	;@08EDA
	pop	es	;@08EDE
	add	si, 10h	;@08EDF
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@08EE2
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@08EE5
	sub	bx, 2	;@08EE8
	sbb	ax, 0	;@08EEB
	mov	word ptr [bp+YO_DESC_COUNT], bx	;@08EEE
	mov	word ptr [bp+YO_DESC_COUNT+2], ax	;@08EF1
	or	ax, bx	;@08EF4
	cmp	ax, 0	;@08EF6
	jne	@@16	;@08EF9
	jmp	@@20	;@08EFB
@@16:	test	byte ptr [si+D_ACCESS], 80h	;@08EFE
	jne	@@17	;@08F02
	jmp	@@19	;@08F04
@@17:	mov	bx, word ptr [si+D_BASE_LO]	;@08F07
	mov	al, byte ptr [si+D_BASE_MID]	;@08F0A
	mov	ah, byte ptr [si+D_BASE_HI]	;@08F0D
	add	bx, word ptr es:[COMM_EXEC_PSP_BASE]	;@08F10
	adc	ax, word ptr es:[COMM_EXEC_PSP_BASE+2]	;@08F15
	push	ax	;@08F1A
	push	bx	;@08F1B
	mov	word ptr [si+D_BASE_LO], bx	;@08F1C
	mov	byte ptr [si+D_BASE_MID], al	;@08F1F
	mov	byte ptr [si+D_BASE_HI], ah	;@08F22
	pop	bx	;@08F25
	pop	ax	;@08F26
	mov	word ptr [si+8+D_BASE_LO], bx	;@08F27
	mov	byte ptr [si+8+D_BASE_MID], al	;@08F2A
	mov	byte ptr [si+8+D_BASE_HI], ah	;@08F2D
	call	@@27	;@08F30
	push	es	;@08F33
	add	bx, 1	;@08F34
	adc	ax, 0	;@08F37
	call	TASK_GDT_ALIAS	;@08F3A
	mov	word ptr es:[si+SG_SIZE_LO], bx	;@08F3D
	mov	word ptr es:[si+SG_SIZE_HI], ax	;@08F41
	mov	word ptr es:[si+8+SG_SIZE_LO], bx	;@08F45
	mov	word ptr es:[si+8+SG_SIZE_HI], ax	;@08F49
	mov	cx, di	;@08F4D
	shr	cx, 3	;@08F4F
	or	ch, 80h	;@08F52
	or	word ptr es:[di+SG_FLAGS], 4000h	;@08F55
	mov	word ptr es:[si+SG_FLAGS], cx	;@08F5A
	mov	word ptr es:[si+SG_LINK], 0A000h	;@08F5D
	mov	word ptr es:[si+8+SG_FLAGS], cx	;@08F63
	mov	word ptr es:[si+8+SG_LINK], 0A000h	;@08F67
	pop	es	;@08F6D
	add	si, 10h	;@08F6E
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@08F71
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@08F74
	sub	bx, 2	;@08F77
	sbb	ax, 0	;@08F7A
	mov	word ptr [bp+YO_DESC_COUNT], bx	;@08F7D
	mov	word ptr [bp+YO_DESC_COUNT+2], ax	;@08F80
	or	ax, bx	;@08F83
	cmp	ax, 0	;@08F85
	je	@@18	;@08F88
	jmp	@@16	;@08F8A
@@18:	jmp	@@20	;@08F8D
@@19:	mov	bx, word ptr [si+D_BASE_LO]	;@08F90
	mov	al, byte ptr [si+D_BASE_MID]	;@08F93
	mov	ah, byte ptr [si+D_BASE_HI]	;@08F96
	push	es	;@08F99
	call	TASK_GDT_ALIAS	;@08F9A
	mov	word ptr es:[si+SG_SIZE_LO], ax	;@08F9D
	mov	word ptr es:[si+SG_SIZE_HI], bx	;@08FA1
	or	word ptr es:[si+SG_FLAGS], 8000h	;@08FA5
	push	cx	;@08FAA
	mov	cx, 1	;@08FAB
	and	cx, 1	;@08FAE
	ror	cx, 3	;@08FB1
	and	word ptr es:[si+SG_FLAGS], 0DFFFh	;@08FB4
	or	word ptr es:[si+SG_FLAGS], cx	;@08FB9
	pop	cx	;@08FBC
	push	cx	;@08FBD
	mov	cx, 1	;@08FBE
	and	cx, 1	;@08FC1
	ror	cx, 1	;@08FC4
	and	word ptr es:[si+SG_LINK], 7FFFh	;@08FC6
	or	word ptr es:[si+SG_LINK], cx	;@08FCC
	pop	cx	;@08FD0
	pop	es	;@08FD1
	add	si, 8	;@08FD2
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@08FD5
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@08FD8
	sub	bx, 1	;@08FDB
	sbb	ax, 0	;@08FDE
	mov	word ptr [bp+YO_DESC_COUNT], bx	;@08FE1
	mov	word ptr [bp+YO_DESC_COUNT+2], ax	;@08FE4
	or	ax, bx	;@08FE7
	cmp	ax, 0	;@08FE9
	je	@@20	;@08FEC
	jmp	@@19	;@08FEE
@@20:	call	TASK_DATA	;@08FF0
	cmp	word ptr ds:[TASK_LDT_TOP], si	;@08FF3
	jae	@@21	;@08FF7
	mov	word ptr ds:[TASK_LDT_TOP], si	;@08FF9
@@21:	ret	;@08FFD
@@22:	push	ds	;@08FFE
	call	TASK_DATA	;@08FFF
	mov	ax, 1	;@09002
	call	ALLOC_SELECTORS	;@09005
	push	bx	;@09008
	push	0FFFFh	;@09009
	push	word ptr es:[COMM_EXEC_ENV_BASE+2]	;@0900B
	push	word ptr es:[COMM_EXEC_ENV_BASE]	;@09010
	push	0	;@09015
	mov	ax, ds	;@09017
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@09019
	push	word ptr ds:[KD_EXEC_EXTRA_SIZE]	;@0901E
	mov	ds, ax	;@09022
	push	92h	;@09024
	push	0	;@09027
	call	MAKE_SELECTOR	;@09029
	mov	word ptr es:[COMM_EXEC_ENV_SEL], ax	;@0902C
	mov	word ptr ds:[TASK_ENV_SEL], ax	;@09030
	mov	ax, 1	;@09033
	call	ALLOC_SELECTORS	;@09036
	push	bx	;@09039
	mov	ax, word ptr es:[COMM_EXEC_PSP_DESC]	;@0903A
	shr	ax, 3	;@0903E
	push	ax	;@09041
	push	word ptr es:[COMM_EXEC_PSP_BASE+2]	;@09042
	push	word ptr es:[COMM_EXEC_PSP_BASE]	;@09047
	push	0	;@0904C
	push	100h	;@0904E
	push	92h	;@09051
	push	0	;@09054
	call	MAKE_SELECTOR	;@09056
	mov	word ptr es:[COMM_EXEC_PSP_SEL], ax	;@09059
	mov	word ptr ds:[TASK_PSP_SEL], ax	;@0905D
	pop	ds	;@09060
	ret	;@09061
@@23:	call	TASK_DATA	;@09062
	mov	ax, word ptr [bp+YO_DS]	;@09065
	mov	dx, 4453h	;@09068
	call	@@24	;@0906B
	mov	word ptr ds:[T_DS], ax	;@0906E
	mov	ax, word ptr [bp+YO_SS]	;@09071
	mov	dx, 5353h	;@09074
	call	@@24	;@09077
	mov	word ptr ds:[T_SS], ax	;@0907A
	mov	ax, word ptr [bp+YO_CS]	;@0907D
	mov	dx, 4353h	;@09080
	call	@@24	;@09083
	mov	word ptr ds:[T_CS], ax	;@09086
	mov	ax, word ptr [bp+YO_ES]	;@09089
	mov	dx, 4553h	;@0908C
	call	@@24	;@0908F
	mov	word ptr ds:[T_ES], ax	;@09092
	mov	bx, word ptr [bp+YO_EDI]	;@09095
	mov	ax, word ptr [bp+YO_EDI+2]	;@09098
	mov	word ptr ds:[T_DI], bx	;@0909B
	mov	bx, word ptr [bp+YO_ESI]	;@0909F
	mov	ax, word ptr [bp+YO_ESI+2]	;@090A2
	mov	word ptr ds:[T_SI], bx	;@090A5
	mov	bx, word ptr [bp+YO_EBP]	;@090A9
	mov	ax, word ptr [bp+YO_EBP+2]	;@090AC
	mov	word ptr ds:[T_BP], bx	;@090AF
	mov	bx, word ptr [bp+YO_ESP]	;@090B3
	mov	ax, word ptr [bp+YO_ESP+2]	;@090B6
	mov	word ptr ds:[T_SP], bx	;@090B9
	mov	bx, word ptr [bp+YO_EBX]	;@090BD
	mov	ax, word ptr [bp+YO_EBX+2]	;@090C0
	mov	word ptr ds:[T_BX], bx	;@090C3
	mov	bx, word ptr [bp+YO_EDX]	;@090C7
	mov	ax, word ptr [bp+YO_EDX+2]	;@090CA
	mov	word ptr ds:[T_DX], bx	;@090CD
	mov	bx, word ptr [bp+YO_ECX]	;@090D1
	mov	ax, word ptr [bp+YO_ECX+2]	;@090D4
	mov	word ptr ds:[T_CX], bx	;@090D7
	mov	bx, word ptr [bp+YO_EAX]	;@090DB
	mov	ax, word ptr [bp+YO_EAX+2]	;@090DE
	mov	word ptr ds:[T_AX], bx	;@090E1
	mov	bx, word ptr [bp+YO_EIP]	;@090E5
	mov	ax, word ptr [bp+YO_EIP+2]	;@090E8
	mov	word ptr ds:[T_IP], bx	;@090EB
	mov	bx, 3202h	;@090EF
	mov	word ptr ds:[T_FLAGS], bx	;@090F2
	ret	;@090F6
@@24:	cmp	ax, 3	;@090F7
	ja	@@25	;@090FA
	ret	;@090FC
@@25:	lar	bx, ax	;@090FD
	jne	@@26	;@09100
	ret	;@09102
@@26:	push	ax	;@09103
	push	2	;@09104
	push	50h	;@09106
	call	SEND_TRACE	;@09108
	add	sp, 6	;@0910B
	mov	ax, 3	;@0910E
	ret	;@09111
@@27:	push	cx	;@09112
	push	dx	;@09113
	mov	bx, word ptr [si+D_LIMIT]	;@09114
	mov	al, byte ptr [si+D_LIMIT_HI]	;@09116
	mov	cl, al	;@09119
	and	ax, 0Fh	;@0911B
	and	cl, 80h	;@0911E
	je	@@28	;@09121
	push	cx	;@09123
	mov	cl, 0Ch	;@09124
	call	SHL_32_B	;@09126
	pop	cx	;@09129
	add	bx, 0FFFh	;@0912A
	adc	ax, 0	;@0912E
@@28:	pop	dx	;@09131
	pop	cx	;@09132
	ret	;@09133
	db	0Ch dup (0)	;@09134
EXEC3_FLAGS	db	0, 0	; LOAD_YO_IMAGE's, the same
; LOAD_YO_IMAGE: type 6 ('YO' header or .YO; LOAD_YO_TASK): one block of
; YO_MEMORY_SIZE+100h bytes, the image read after its first 100h (the PSP) in 1000h-byte pieces,
; the descriptors data/code pairs moved by the block's base.
LOAD_YO_IMAGE:	push	bp	;@09142
	sub	sp, 64h	;@09143
	mov	bp, sp	;@09146
	mov	byte ptr es:[COMM_LOAD_ERROR], 0	;@09148
	mov	bx, word ptr es:[COMM_PROGRAM_POS]	;@0914E
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]	;@09153
	mov	cx, ax	;@09157
	mov	dx, bx	;@09159
	xor	al, al	;@0915B
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@0915D
	mov	ah, 42h	;@09162
	call	DOS_INT21	;@09164
	mov	cx, 64h	;@09167
	mov	ax, ss	;@0916A
	mov	ds, ax	;@0916C
	mov	dx, bp	;@0916E
	mov	ah, 3Fh	;@09170
	call	DOS_INT21	;@09172
	jae	@@1	;@09175
	push	0	;@09177
	push	30h	;@09179
	call	SEND_TRACE	;@0917B
	add	sp, 4	;@0917E
	mov	byte ptr es:[COMM_LOAD_ERROR], al	;@09181
	jmp	@@5	;@09185
@@1:	cmp	ax, cx	;@09188
	je	@@2	;@0918A
	push	0	;@0918C
	push	31h	;@0918E
	call	SEND_TRACE	;@09190
	add	sp, 4	;@09193
	mov	byte ptr es:[COMM_LOAD_ERROR], 0Dh	;@09196
	jmp	@@5	;@0919C
@@2:	push	ds	;@0919F
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@091A0
	mov	bl, byte ptr ds:[KD_EXEC_MODE]	;@091A5
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@091A9
	mov	byte ptr ds:[EXEC3_FLAGS], bl	;@091AE
	mov	byte ptr ds:[EXEC3_FLAGS+1], 0	;@091B2
	pop	ds	;@091B7
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@091B8
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@091BB
	add	bx, 2	;@091BE
	adc	ax, 0	;@091C1
	push	cx	;@091C4
	push	ds	;@091C5
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@091C6
	mov	cx, word ptr ds:[LDT_ENTRY_COUNT]	;@091CB
	sub	bx, cx	;@091CF
	sbb	ax, 0	;@091D1
	pop	ds	;@091D4
	pop	cx	;@091D5
	jl	@@3	;@091D6
	push	0	;@091D8
	push	32h	;@091DA
	call	SEND_TRACE	;@091DC
	add	sp, 4	;@091DF
	mov	byte ptr es:[COMM_LOAD_ERROR], 9	;@091E2
	jmp	@@5	;@091E8
@@3:	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@091EB
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@091EE
	push	ds	;@091F1
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@091F2
	mov	bx, word ptr ds:[KD_EXEC_EXTRA_SIZE]	;@091F7
	pop	ds	;@091FB
	xor	ax, ax	;@091FC
	call	ALLOC_LINEAR_ROUNDED	;@091FE
	cmp	ax, 0	;@09201
	je	@@4	;@09204
	push	0	;@09206
	push	33h	;@09208
	call	SEND_TRACE	;@0920A
	add	sp, 4	;@0920D
	mov	byte ptr es:[COMM_LOAD_ERROR], 8	;@09210
	jmp	@@5	;@09216
@@4:	mov	ax, cx	;@09219
	mov	bx, dx	;@0921B
	mov	word ptr es:[COMM_EXEC_ENV_BASE], bx	;@0921D
	mov	word ptr es:[COMM_EXEC_ENV_BASE+2], ax	;@09222
	call	@@6	;@09226
	call	@@19	;@09229
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0	;@0922C
	jne	@@5	;@09232
	call	@@20	;@09234
@@5:	mov	al, byte ptr es:[COMM_LOAD_ERROR]	;@09237
	push	ax	;@0923B
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@0923C
	mov	ah, 3Eh	;@09241
	call	DOS_INT21	;@09243
	pop	ax	;@09246
	mov	byte ptr es:[COMM_LOAD_ERROR], al	;@09247
	add	sp, 64h	;@0924B
	pop	bp	;@0924E
	ret	;@0924F
@@6:	mov	bx, word ptr [bp+YO_DESC_OFFSET]	;@09250
	mov	ax, word ptr [bp+YO_DESC_OFFSET+2]	;@09253
	push	ax	;@09256
	push	bx	;@09257
	mov	bx, word ptr es:[COMM_PROGRAM_POS]	;@09258
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]	;@0925D
	pop	dx	;@09261
	pop	cx	;@09262
	add	bx, dx	;@09263
	adc	ax, cx	;@09265
	mov	cx, ax	;@09267
	mov	dx, bx	;@09269
	xor	al, al	;@0926B
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@0926D
	mov	ah, 42h	;@09272
	call	DOS_INT21	;@09274
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@09277
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@0927A
	push	cx	;@0927D
	mov	cl, 3	;@0927E
	call	SHL_32_B	;@09280
	pop	cx	;@09283
	xor	cx, cx	;@09284
	mov	cx, bx	;@09286
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@09288
	call	TASK_LDT_DATA	;@0928D
	xor	dx, dx	;@09290
	mov	ah, 3Fh	;@09292
	call	DOS_INT21	;@09294
	jae	@@7	;@09297
	push	0	;@09299
	push	37h	;@0929B
	call	SEND_TRACE	;@0929D
	add	sp, 4	;@092A0
	mov	byte ptr es:[COMM_LOAD_ERROR], al	;@092A3
	ret	;@092A7
@@7:	cmp	ax, cx	;@092A8
	je	@@8	;@092AA
	push	0	;@092AC
	push	31h	;@092AE
	call	SEND_TRACE	;@092B0
	add	sp, 4	;@092B3
	mov	byte ptr es:[COMM_LOAD_ERROR], 0Dh	;@092B6
	ret	;@092BC
@@8:	mov	bx, word ptr es:[COMM_PROGRAM_POS]	;@092BD
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]	;@092C2
	add	bx, word ptr [bp+YO_IMAGE_OFFSET]	;@092C6
	adc	ax, word ptr [bp+YO_IMAGE_OFFSET+2]	;@092C9
	mov	cx, ax	;@092CC
	mov	dx, bx	;@092CE
	xor	al, al	;@092D0
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@092D2
	mov	ah, 42h	;@092D7
	call	DOS_INT21	;@092D9
	mov	bx, word ptr [bp+YO_MEMORY_SIZE]	;@092DC
	mov	ax, word ptr [bp+YO_MEMORY_SIZE+2]	;@092DF
	add	bx, 100h	;@092E2
	adc	ax, 0	;@092E6
	call	ALLOC_LINEAR_ROUNDED	;@092E9
	cmp	ax, 0	;@092EC
	je	@@9	;@092EF
	push	0	;@092F1
	push	35h	;@092F3
	call	SEND_TRACE	;@092F5
	add	sp, 4	;@092F8
	mov	byte ptr es:[COMM_LOAD_ERROR], 8	;@092FB
	ret	;@09301
@@9:	mov	ax, cx	;@09302
	mov	bx, dx	;@09304
	mov	word ptr es:[COMM_EXEC_PSP_BASE], bx	;@09306
	mov	word ptr es:[COMM_EXEC_PSP_BASE+2], ax	;@0930B
	add	bx, 100h	;@0930F
	adc	ax, 0	;@09313
	call	SET_WINDOW_BASE	;@09316
	mov	bx, word ptr [bp+YO_IMAGE_SIZE]	;@09319
	mov	ax, word ptr [bp+YO_IMAGE_SIZE+2]	;@0931C
@@10:	mov	ax, word ptr cs:SEL_WINDOW	;@0931F
	mov	ds, ax	;@09323
	mov	bx, word ptr [bp+YO_IMAGE_SIZE]	;@09325
	mov	ax, word ptr [bp+YO_IMAGE_SIZE+2]	;@09328
	or	ax, ax	;@0932B
	jne	@@11	;@0932D
	or	bx, bx	;@0932F
	je	@@15	;@09331
	cmp	bx, 1000h	;@09333
	jb	@@12	;@09337
@@11:	mov	bx, 1000h	;@09339
@@12:	sub	word ptr [bp+YO_IMAGE_SIZE], bx	;@0933C
	sbb	word ptr [bp+YO_IMAGE_SIZE+2], 0	;@0933F
	xor	cx, cx	;@09343
	mov	cx, bx	;@09345
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@09347
	xor	dx, dx	;@0934C
	mov	ah, 3Fh	;@0934E
	call	DOS_INT21	;@09350
	jae	@@13	;@09353
	push	0	;@09355
	push	30h	;@09357
	call	SEND_TRACE	;@09359
	add	sp, 4	;@0935C
	mov	byte ptr es:[COMM_LOAD_ERROR], al	;@0935F
	jmp	@@15	;@09363
@@13:	cmp	ax, cx	;@09366
	je	@@14	;@09368
	jmp	@@15	;@0936A
@@14:	mov	bx, word ptr ds:[MEMBLK_SIGNATURE]	;@0936D
	mov	ax, word ptr ds:[LOADED_DATA_HIGH]	;@09371
	xor	ax, ax	;@09374
	mov	bx, cx	;@09376
	call	ADVANCE_WINDOW	;@09378
	jmp	@@10	;@0937B
@@15:	xor	si, si	;@0937D
	xor	di, di	;@0937F
	call	TASK_LDT_DATA	;@09381
	mov	bx, word ptr [si+D_BASE_LO]	;@09384
	mov	al, byte ptr [si+D_BASE_MID]	;@09387
	mov	ah, byte ptr [si+D_BASE_HI]	;@0938A
	add	bx, word ptr es:[COMM_EXEC_PSP_BASE]	;@0938D
	adc	ax, word ptr es:[COMM_EXEC_PSP_BASE+2]	;@09392
	push	ax	;@09397
	push	bx	;@09398
	mov	word ptr [si+D_BASE_LO], bx	;@09399
	mov	byte ptr [si+D_BASE_MID], al	;@0939C
	mov	byte ptr [si+D_BASE_HI], ah	;@0939F
	pop	bx	;@093A2
	pop	ax	;@093A3
	mov	word ptr [si+8+D_BASE_LO], bx	;@093A4
	mov	byte ptr [si+8+D_BASE_MID], al	;@093A7
	mov	byte ptr [si+8+D_BASE_HI], ah	;@093AA
	call	@@24	;@093AD
	mov	word ptr es:[COMM_EXEC_PSP_DESC], si	;@093B0
	mov	di, si	;@093B5
	push	es	;@093B7
	add	bx, 1	;@093B8
	adc	ax, 0	;@093BB
	call	TASK_GDT_ALIAS	;@093BE
	mov	word ptr es:[si+SG_SIZE_LO], bx	;@093C1
	mov	word ptr es:[si+SG_SIZE_HI], ax	;@093C5
	mov	word ptr es:[si+8+SG_SIZE_LO], bx	;@093C9
	mov	word ptr es:[si+8+SG_SIZE_HI], ax	;@093CD
	mov	word ptr es:[si+SG_FLAGS], 8000h	;@093D1
	mov	word ptr es:[si+SG_LINK], 0	;@093D6
	mov	word ptr es:[si+8+SG_FLAGS], 8000h	;@093DC
	mov	cx, si	;@093E2
	shr	cx, 3	;@093E4
	or	ch, 40h	;@093E7
	mov	word ptr es:[si+8+SG_LINK], cx	;@093EA
	pop	es	;@093EE
	add	si, 10h	;@093EF
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@093F2
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@093F5
	sub	bx, 2	;@093F8
	sbb	ax, 0	;@093FB
	mov	word ptr [bp+YO_DESC_COUNT], bx	;@093FE
	mov	word ptr [bp+YO_DESC_COUNT+2], ax	;@09401
	or	ax, bx	;@09404
	cmp	ax, 0	;@09406
	jne	@@16	;@09409
	jmp	@@17	;@0940B
@@16:	mov	bx, word ptr [si+D_BASE_LO]	;@0940E
	mov	al, byte ptr [si+D_BASE_MID]	;@09411
	mov	ah, byte ptr [si+D_BASE_HI]	;@09414
	add	bx, word ptr es:[COMM_EXEC_PSP_BASE]	;@09417
	adc	ax, word ptr es:[COMM_EXEC_PSP_BASE+2]	;@0941C
	push	ax	;@09421
	push	bx	;@09422
	mov	word ptr [si+D_BASE_LO], bx	;@09423
	mov	byte ptr [si+D_BASE_MID], al	;@09426
	mov	byte ptr [si+D_BASE_HI], ah	;@09429
	pop	bx	;@0942C
	pop	ax	;@0942D
	mov	word ptr [si+8+D_BASE_LO], bx	;@0942E
	mov	byte ptr [si+8+D_BASE_MID], al	;@09431
	mov	byte ptr [si+8+D_BASE_HI], ah	;@09434
	call	@@24	;@09437
	push	es	;@0943A
	add	bx, 1	;@0943B
	adc	ax, 0	;@0943E
	call	TASK_GDT_ALIAS	;@09441
	mov	word ptr es:[si+SG_SIZE_LO], bx	;@09444
	mov	word ptr es:[si+SG_SIZE_HI], ax	;@09448
	mov	word ptr es:[si+8+SG_SIZE_LO], bx	;@0944C
	mov	word ptr es:[si+8+SG_SIZE_HI], ax	;@09450
	mov	cx, di	;@09454
	shr	cx, 3	;@09456
	or	ch, 80h	;@09459
	or	word ptr es:[di+SG_FLAGS], 4000h	;@0945C
	mov	word ptr es:[si+SG_FLAGS], cx	;@09461
	mov	word ptr es:[si+SG_LINK], 0A000h	;@09464
	mov	word ptr es:[si+8+SG_FLAGS], cx	;@0946A
	mov	word ptr es:[si+8+SG_LINK], 0A000h	;@0946E
	pop	es	;@09474
	add	si, 10h	;@09475
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@09478
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@0947B
	sub	bx, 2	;@0947E
	sbb	ax, 0	;@09481
	mov	word ptr [bp+YO_DESC_COUNT], bx	;@09484
	mov	word ptr [bp+YO_DESC_COUNT+2], ax	;@09487
	or	ax, bx	;@0948A
	cmp	ax, 0	;@0948C
	je	@@17	;@0948F
	jmp	@@16	;@09491
@@17:	call	TASK_DATA	;@09494
	cmp	word ptr ds:[TASK_LDT_TOP], si	;@09497
	jae	@@18	;@0949B
	mov	word ptr ds:[TASK_LDT_TOP], si	;@0949D
@@18:	ret	;@094A1
@@19:	push	ds	;@094A2
	call	TASK_DATA	;@094A3
	mov	ax, 1	;@094A6
	call	ALLOC_SELECTORS	;@094A9
	push	bx	;@094AC
	push	0FFFFh	;@094AD
	push	word ptr es:[COMM_EXEC_ENV_BASE+2]	;@094AF
	push	word ptr es:[COMM_EXEC_ENV_BASE]	;@094B4
	push	0	;@094B9
	mov	ax, ds	;@094BB
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@094BD
	push	word ptr ds:[KD_EXEC_EXTRA_SIZE]	;@094C2
	mov	ds, ax	;@094C6
	push	92h	;@094C8
	push	0	;@094CB
	call	MAKE_SELECTOR	;@094CD
	mov	word ptr es:[COMM_EXEC_ENV_SEL], ax	;@094D0
	mov	word ptr ds:[TASK_ENV_SEL], ax	;@094D4
	mov	ax, 1	;@094D7
	call	ALLOC_SELECTORS	;@094DA
	push	bx	;@094DD
	mov	ax, word ptr es:[COMM_EXEC_PSP_DESC]	;@094DE
	shr	ax, 3	;@094E2
	push	ax	;@094E5
	push	word ptr es:[COMM_EXEC_PSP_BASE+2]	;@094E6
	push	word ptr es:[COMM_EXEC_PSP_BASE]	;@094EB
	push	0	;@094F0
	push	100h	;@094F2
	push	92h	;@094F5
	push	0	;@094F8
	call	MAKE_SELECTOR	;@094FA
	mov	word ptr es:[COMM_EXEC_PSP_SEL], ax	;@094FD
	mov	word ptr ds:[TASK_PSP_SEL], ax	;@09501
	pop	ds	;@09504
	ret	;@09505
@@20:	call	TASK_DATA	;@09506
	mov	ax, word ptr [bp+YO_DS]	;@09509
	mov	dx, 4453h	;@0950C
	call	@@21	;@0950F
	mov	word ptr ds:[T_DS], ax	;@09512
	mov	ax, word ptr [bp+YO_SS]	;@09515
	mov	dx, 5353h	;@09518
	call	@@21	;@0951B
	mov	word ptr ds:[T_SS], ax	;@0951E
	mov	ax, word ptr [bp+YO_CS]	;@09521
	mov	dx, 4353h	;@09524
	call	@@21	;@09527
	mov	word ptr ds:[T_CS], ax	;@0952A
	mov	ax, word ptr [bp+YO_ES]	;@0952D
	mov	dx, 4553h	;@09530
	call	@@21	;@09533
	mov	word ptr ds:[T_ES], ax	;@09536
	mov	bx, word ptr [bp+YO_EDI]	;@09539
	mov	ax, word ptr [bp+YO_EDI+2]	;@0953C
	mov	word ptr ds:[T_DI], bx	;@0953F
	mov	bx, word ptr [bp+YO_ESI]	;@09543
	mov	ax, word ptr [bp+YO_ESI+2]	;@09546
	mov	word ptr ds:[T_SI], bx	;@09549
	mov	bx, word ptr [bp+YO_EBP]	;@0954D
	mov	ax, word ptr [bp+YO_EBP+2]	;@09550
	mov	word ptr ds:[T_BP], bx	;@09553
	mov	bx, word ptr [bp+YO_ESP]	;@09557
	mov	ax, word ptr [bp+YO_ESP+2]	;@0955A
	mov	word ptr ds:[T_SP], bx	;@0955D
	mov	bx, word ptr [bp+YO_EBX]	;@09561
	mov	ax, word ptr [bp+YO_EBX+2]	;@09564
	mov	word ptr ds:[T_BX], bx	;@09567
	mov	bx, word ptr [bp+YO_EDX]	;@0956B
	mov	ax, word ptr [bp+YO_EDX+2]	;@0956E
	mov	word ptr ds:[T_DX], bx	;@09571
	mov	bx, word ptr [bp+YO_ECX]	;@09575
	mov	ax, word ptr [bp+YO_ECX+2]	;@09578
	mov	word ptr ds:[T_CX], bx	;@0957B
	mov	bx, word ptr [bp+YO_EAX]	;@0957F
	mov	ax, word ptr [bp+YO_EAX+2]	;@09582
	mov	word ptr ds:[T_AX], bx	;@09585
	mov	bx, word ptr [bp+YO_EIP]	;@09589
	mov	ax, word ptr [bp+YO_EIP+2]	;@0958C
	mov	word ptr ds:[T_IP], bx	;@0958F
	mov	bx, 3202h	;@09593
	mov	word ptr ds:[T_FLAGS], bx	;@09596
	ret	;@0959A
@@21:	cmp	ax, 3	;@0959B
	ja	@@22	;@0959E
	ret	;@095A0
@@22:	lar	bx, ax	;@095A1
	jne	@@23	;@095A4
	ret	;@095A6
@@23:	push	ax	;@095A7
	push	2	;@095A8
	push	50h	;@095AA
	call	SEND_TRACE	;@095AC
	add	sp, 6	;@095AF
	mov	ax, 3	;@095B2
	ret	;@095B5
@@24:	push	cx	;@095B6
	push	dx	;@095B7
	mov	bx, word ptr [si+D_LIMIT]	;@095B8
	mov	al, byte ptr [si+D_LIMIT_HI]	;@095BA
	mov	cl, al	;@095BD
	and	ax, 0Fh	;@095BF
	and	cl, 80h	;@095C2
	je	@@25	;@095C5
	push	cx	;@095C7
	mov	cl, 0Ch	;@095C8
	call	SHL_32_B	;@095CA
	pop	cx	;@095CD
	add	bx, 0FFFh	;@095CE
	adc	ax, 0	;@095D2
@@25:	pop	dx	;@095D5
	pop	cx	;@095D6
	ret	;@095D7
	db	8 dup (0)	;@095D8
EXEC4_FLAGS	db	0, 0	; LOAD_MEMORY_IMAGE's, the same
; LOAD_MEMORY_IMAGE: type 7 (an .EXE with COMM_PROGRAM_POS set; LOAD_MEMORY_TASK): as
; LOAD_YO_IMAGE, but the header, descriptors and image copied from memory through the window
; (COMM_PROGRAM_POS and YO_DESC_OFFSET are linear addresses), not read from the file.
LOAD_MEMORY_IMAGE:	push	bp	;@095E2
	sub	sp, 64h	;@095E3
	mov	bp, sp	;@095E6
	mov	byte ptr es:[COMM_LOAD_ERROR], 0	;@095E8
	mov	bx, word ptr es:[COMM_PROGRAM_POS]	;@095EE
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]	;@095F3
	call	SET_WINDOW_BASE	;@095F7
	push	ds	;@095FA
	push	es	;@095FB
	mov	ds, word ptr cs:SEL_WINDOW	;@095FC
	xor	si, si	;@09601
	push	ss	;@09603
	pop	es	;@09604
	mov	di, bp	;@09605
	mov	cx, 32h	;@09607
	cld	;@0960A
	rep movsw	;@0960B
	pop	es	;@0960D
	pop	ds	;@0960E
	push	ds	;@0960F
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@09610
	mov	bl, byte ptr ds:[KD_EXEC_MODE]	;@09615
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@09619
	mov	byte ptr ds:[EXEC4_FLAGS], bl	;@0961E
	mov	byte ptr ds:[EXEC4_FLAGS+1], 0	;@09622
	pop	ds	;@09627
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@09628
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@0962B
	add	bx, 2	;@0962E
	adc	ax, 0	;@09631
	push	cx	;@09634
	push	ds	;@09635
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@09636
	mov	cx, word ptr ds:[LDT_ENTRY_COUNT]	;@0963B
	sub	bx, cx	;@0963F
	sbb	ax, 0	;@09641
	pop	ds	;@09644
	pop	cx	;@09645
	jl	@@1	;@09646
	push	0	;@09648
	push	32h	;@0964A
	call	SEND_TRACE	;@0964C
	add	sp, 4	;@0964F
	mov	byte ptr es:[COMM_LOAD_ERROR], 9	;@09652
	jmp	@@3	;@09658
@@1:	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@0965B
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@0965E
	push	ds	;@09661
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@09662
	mov	bx, word ptr ds:[KD_EXEC_EXTRA_SIZE]	;@09667
	pop	ds	;@0966B
	xor	ax, ax	;@0966C
	call	ALLOC_LINEAR_ROUNDED	;@0966E
	cmp	ax, 0	;@09671
	je	@@2	;@09674
	push	0	;@09676
	push	33h	;@09678
	call	SEND_TRACE	;@0967A
	add	sp, 4	;@0967D
	mov	byte ptr es:[COMM_LOAD_ERROR], 8	;@09680
	jmp	@@3	;@09686
@@2:	mov	ax, cx	;@09689
	mov	bx, dx	;@0968B
	mov	word ptr es:[COMM_EXEC_ENV_BASE], bx	;@0968D
	mov	word ptr es:[COMM_EXEC_ENV_BASE+2], ax	;@09692
	call	@@4	;@09696
	call	@@14	;@09699
	cmp	byte ptr es:[COMM_LOAD_ERROR], 0	;@0969C
	jne	@@3	;@096A2
	call	@@15	;@096A4
@@3:	mov	al, byte ptr es:[COMM_LOAD_ERROR]	;@096A7
	push	ax	;@096AB
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@096AC
	mov	ah, 3Eh	;@096B1
	call	DOS_INT21	;@096B3
	pop	ax	;@096B6
	mov	byte ptr es:[COMM_LOAD_ERROR], al	;@096B7
	add	sp, 64h	;@096BB
	pop	bp	;@096BE
	ret	;@096BF
@@4:	push	es	;@096C0
	mov	bx, word ptr [bp+YO_DESC_OFFSET]	;@096C1
	mov	ax, word ptr [bp+YO_DESC_OFFSET+2]	;@096C4
	call	SET_WINDOW_BASE	;@096C7
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@096CA
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@096CD
	push	cx	;@096D0
	mov	cl, 2	;@096D1
	call	SHL_32_B	;@096D3
	pop	cx	;@096D6
	xor	cx, cx	;@096D7
	mov	cx, bx	;@096D9
	call	TASK_LDT_DATA	;@096DB
	push	ds	;@096DE
	pop	es	;@096DF
	mov	ds, word ptr cs:SEL_WINDOW	;@096E0
	xor	di, di	;@096E5
	mov	si, di	;@096E7
	rep movsw	;@096E9
	pop	es	;@096EB
	mov	bx, word ptr [bp+YO_MEMORY_SIZE]	;@096EC
	mov	ax, word ptr [bp+YO_MEMORY_SIZE+2]	;@096EF
	add	bx, 100h	;@096F2
	adc	ax, 0	;@096F6
	call	ALLOC_LINEAR_ROUNDED	;@096F9
	cmp	ax, 0	;@096FC
	je	@@5	;@096FF
	push	0	;@09701
	push	35h	;@09703
	call	SEND_TRACE	;@09705
	add	sp, 4	;@09708
	mov	byte ptr es:[COMM_LOAD_ERROR], 8	;@0970B
	ret	;@09711
@@5:	mov	ax, word ptr [bp+YO_MEMORY_SIZE]	;@09712
	or	ax, word ptr [bp+YO_MEMORY_SIZE+2]	;@09715
	je	@@6	;@09718
	mov	bx, dx	;@0971A
	mov	ax, cx	;@0971C
	sub	bx, word ptr [bp+YO_IMAGE_OFFSET]	;@0971E
	sbb	ax, word ptr [bp+YO_IMAGE_OFFSET+2]	;@09721
	mov	word ptr [bp+YO_MEMORY_SIZE], bx	;@09724
	mov	word ptr [bp+YO_MEMORY_SIZE+2], ax	;@09727
@@6:	mov	ax, cx	;@0972A
	mov	bx, dx	;@0972C
	mov	word ptr es:[COMM_EXEC_PSP_BASE], bx	;@0972E
	mov	word ptr es:[COMM_EXEC_PSP_BASE+2], ax	;@09733
	xor	si, si	;@09737
	xor	di, di	;@09739
	call	TASK_LDT_DATA	;@0973B
	mov	bx, word ptr [si+D_BASE_LO]	;@0973E
	mov	al, byte ptr [si+D_BASE_MID]	;@09741
	mov	ah, byte ptr [si+D_BASE_HI]	;@09744
	add	bx, word ptr es:[COMM_EXEC_PSP_BASE]	;@09747
	adc	ax, word ptr es:[COMM_EXEC_PSP_BASE+2]	;@0974C
	push	ax	;@09751
	push	bx	;@09752
	mov	word ptr [si+D_BASE_LO], bx	;@09753
	mov	byte ptr [si+D_BASE_MID], al	;@09756
	mov	byte ptr [si+D_BASE_HI], ah	;@09759
	pop	bx	;@0975C
	pop	ax	;@0975D
	mov	word ptr [si+8+D_BASE_LO], bx	;@0975E
	mov	byte ptr [si+8+D_BASE_MID], al	;@09761
	mov	byte ptr [si+8+D_BASE_HI], ah	;@09764
	call	@@19	;@09767
	mov	word ptr es:[COMM_EXEC_PSP_DESC], si	;@0976A
	mov	di, si	;@0976F
	push	es	;@09771
	add	bx, 1	;@09772
	adc	ax, 0	;@09775
	call	TASK_GDT_ALIAS	;@09778
	mov	word ptr es:[si+SG_SIZE_LO], bx	;@0977B
	mov	word ptr es:[si+SG_SIZE_HI], ax	;@0977F
	mov	word ptr es:[si+8+SG_SIZE_LO], bx	;@09783
	mov	word ptr es:[si+8+SG_SIZE_HI], ax	;@09787
	mov	word ptr es:[si+SG_FLAGS], 8000h	;@0978B
	mov	word ptr es:[si+SG_LINK], 0	;@09790
	mov	word ptr es:[si+8+SG_FLAGS], 8000h	;@09796
	mov	cx, si	;@0979C
	shr	cx, 3	;@0979E
	or	ch, 40h	;@097A1
	mov	word ptr es:[si+8+SG_LINK], cx	;@097A4
	pop	es	;@097A8
	add	si, 10h	;@097A9
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@097AC
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@097AF
	sub	bx, 2	;@097B2
	sbb	ax, 0	;@097B5
	mov	word ptr [bp+YO_DESC_COUNT], bx	;@097B8
	mov	word ptr [bp+YO_DESC_COUNT+2], ax	;@097BB
	or	ax, bx	;@097BE
	cmp	ax, 0	;@097C0
	jne	@@7	;@097C3
	jmp	@@8	;@097C5
@@7:	mov	bx, word ptr [si+D_BASE_LO]	;@097C8
	mov	al, byte ptr [si+D_BASE_MID]	;@097CB
	mov	ah, byte ptr [si+D_BASE_HI]	;@097CE
	add	bx, word ptr [bp+YO_MEMORY_SIZE]	;@097D1
	adc	ax, word ptr [bp+YO_MEMORY_SIZE+2]	;@097D4
	push	ax	;@097D7
	push	bx	;@097D8
	mov	word ptr [si+D_BASE_LO], bx	;@097D9
	mov	byte ptr [si+D_BASE_MID], al	;@097DC
	mov	byte ptr [si+D_BASE_HI], ah	;@097DF
	pop	bx	;@097E2
	pop	ax	;@097E3
	mov	word ptr [si+8+D_BASE_LO], bx	;@097E4
	mov	byte ptr [si+8+D_BASE_MID], al	;@097E7
	mov	byte ptr [si+8+D_BASE_HI], ah	;@097EA
	call	@@19	;@097ED
	push	es	;@097F0
	add	bx, 1	;@097F1
	adc	ax, 0	;@097F4
	call	TASK_GDT_ALIAS	;@097F7
	mov	word ptr es:[si+SG_SIZE_LO], bx	;@097FA
	mov	word ptr es:[si+SG_SIZE_HI], ax	;@097FE
	mov	word ptr es:[si+8+SG_SIZE_LO], bx	;@09802
	mov	word ptr es:[si+8+SG_SIZE_HI], ax	;@09806
	mov	cx, di	;@0980A
	shr	cx, 3	;@0980C
	or	ch, 80h	;@0980F
	or	word ptr es:[di+SG_FLAGS], 4000h	;@09812
	mov	word ptr es:[si+SG_FLAGS], cx	;@09817
	mov	word ptr es:[si+SG_LINK], 0A000h	;@0981A
	mov	word ptr es:[si+8+SG_FLAGS], cx	;@09820
	mov	word ptr es:[si+8+SG_LINK], 0A000h	;@09824
	pop	es	;@0982A
	add	si, 10h	;@0982B
	mov	bx, word ptr [bp+YO_DESC_COUNT]	;@0982E
	mov	ax, word ptr [bp+YO_DESC_COUNT+2]	;@09831
	sub	bx, 2	;@09834
	sbb	ax, 0	;@09837
	mov	word ptr [bp+YO_DESC_COUNT], bx	;@0983A
	mov	word ptr [bp+YO_DESC_COUNT+2], ax	;@0983D
	or	ax, bx	;@09840
	cmp	ax, 0	;@09842
	je	@@8	;@09845
	jmp	@@7	;@09847
@@8:	call	TASK_DATA	;@0984A
	cmp	word ptr ds:[TASK_LDT_TOP], si	;@0984D
	jae	@@9	;@09851
	mov	word ptr ds:[TASK_LDT_TOP], si	;@09853
@@9:	mov	ax, word ptr [bp+YO_MEMORY_SIZE]	;@09857
	or	ax, word ptr [bp+YO_MEMORY_SIZE+2]	;@0985A
	jne	@@10	;@0985D
	jmp	@@13	;@0985F
@@10:	mov	ds, word ptr cs:SEL_GDT_ALIAS	;@09862
	push	si	;@09867
	push	di	;@09868
	push	es	;@09869
	mov	bx, word ptr es:[COMM_EXEC_PSP_BASE]	;@0986A
	mov	ax, word ptr es:[COMM_EXEC_PSP_BASE+2]	;@0986F
	add	bx, 100h	;@09873
	adc	ax, 0	;@09877
	mov	word ptr ds:[GDT_WINDOW_BASE_LO], bx	;@0987A
	mov	byte ptr ds:[GDT_WINDOW_BASE_MID], al	;@0987E
	mov	byte ptr ds:[GDT_WINDOW_BASE_HI], ah	;@09881
	mov	bx, word ptr [bp+YO_IMAGE_OFFSET]	;@09885
	mov	ax, word ptr [bp+YO_IMAGE_OFFSET+2]	;@09888
	add	bx, 100h	;@0988B
	adc	ax, 0	;@0988F
	mov	word ptr ds:[GDT_COPY_BASE_LO], bx	;@09892
	mov	byte ptr ds:[GDT_COPY_BASE_MID], al	;@09896
	mov	byte ptr ds:[GDT_COPY_BASE_HI], ah	;@09899
	cld	;@0989D
	xor	si, si	;@0989E
	mov	di, si	;@098A0
	cmp	word ptr [bp+YO_IMAGE_SIZE+2], 0	;@098A2
	je	@@12	;@098A6
@@11:	push	ds	;@098A8
	mov	ax, 30h	;@098A9
	mov	es, ax	;@098AC
	mov	ax, 0E0h	;@098AE
	mov	ds, ax	;@098B1
	mov	cx, 8000h	;@098B3
	rep movsw	;@098B6
	pop	ds	;@098B8
	inc	byte ptr ds:[GDT_WINDOW_BASE_MID]	;@098B9
	inc	byte ptr ds:[GDT_COPY_BASE_MID]	;@098BD
	mov	bx, word ptr [bp+YO_IMAGE_SIZE]	;@098C1
	mov	ax, word ptr [bp+YO_IMAGE_SIZE+2]	;@098C4
	dec	word ptr [bp+YO_IMAGE_SIZE+2]	;@098C7
	jne	@@11	;@098CA
@@12:	mov	cx, word ptr [bp+YO_IMAGE_SIZE]	;@098CC
	push	ds	;@098CF
	mov	ax, 30h	;@098D0
	mov	es, ax	;@098D3
	mov	ax, 0E0h	;@098D5
	mov	ds, ax	;@098D8
	rep movsb	;@098DA
	pop	ds	;@098DC
	pop	es	;@098DD
	pop	di	;@098DE
	pop	si	;@098DF
@@13:	ret	;@098E0
@@14:	push	ds	;@098E1
	call	TASK_DATA	;@098E2
	mov	ax, 1	;@098E5
	call	ALLOC_SELECTORS	;@098E8
	push	bx	;@098EB
	push	0FFFFh	;@098EC
	push	word ptr es:[COMM_EXEC_ENV_BASE+2]	;@098EE
	push	word ptr es:[COMM_EXEC_ENV_BASE]	;@098F3
	push	0	;@098F8
	mov	ax, ds	;@098FA
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@098FC
	push	word ptr ds:[KD_EXEC_EXTRA_SIZE]	;@09901
	mov	ds, ax	;@09905
	push	92h	;@09907
	push	0	;@0990A
	call	MAKE_SELECTOR	;@0990C
	mov	word ptr es:[COMM_EXEC_ENV_SEL], ax	;@0990F
	mov	word ptr ds:[TASK_ENV_SEL], ax	;@09913
	mov	ax, 1	;@09916
	call	ALLOC_SELECTORS	;@09919
	push	bx	;@0991C
	mov	ax, word ptr es:[COMM_EXEC_PSP_DESC]	;@0991D
	shr	ax, 3	;@09921
	push	ax	;@09924
	push	word ptr es:[COMM_EXEC_PSP_BASE+2]	;@09925
	push	word ptr es:[COMM_EXEC_PSP_BASE]	;@0992A
	push	0	;@0992F
	push	100h	;@09931
	push	92h	;@09934
	push	0	;@09937
	call	MAKE_SELECTOR	;@09939
	mov	word ptr es:[COMM_EXEC_PSP_SEL], ax	;@0993C
	mov	word ptr ds:[TASK_PSP_SEL], ax	;@09940
	pop	ds	;@09943
	ret	;@09944
@@15:	call	TASK_DATA	;@09945
	mov	ax, word ptr [bp+YO_DS]	;@09948
	mov	dx, 4453h	;@0994B
	call	@@16	;@0994E
	mov	word ptr ds:[T_DS], ax	;@09951
	mov	ax, word ptr [bp+YO_SS]	;@09954
	mov	dx, 5353h	;@09957
	call	@@16	;@0995A
	mov	word ptr ds:[T_SS], ax	;@0995D
	mov	ax, word ptr [bp+YO_CS]	;@09960
	mov	dx, 4353h	;@09963
	call	@@16	;@09966
	mov	word ptr ds:[T_CS], ax	;@09969
	mov	ax, word ptr [bp+YO_ES]	;@0996C
	mov	dx, 4553h	;@0996F
	call	@@16	;@09972
	mov	word ptr ds:[T_ES], ax	;@09975
	mov	bx, word ptr [bp+YO_EDI]	;@09978
	mov	ax, word ptr [bp+YO_EDI+2]	;@0997B
	mov	word ptr ds:[T_DI], bx	;@0997E
	mov	bx, word ptr [bp+YO_ESI]	;@09982
	mov	ax, word ptr [bp+YO_ESI+2]	;@09985
	mov	word ptr ds:[T_SI], bx	;@09988
	mov	bx, word ptr [bp+YO_EBP]	;@0998C
	mov	ax, word ptr [bp+YO_EBP+2]	;@0998F
	mov	word ptr ds:[T_BP], bx	;@09992
	mov	bx, word ptr [bp+YO_ESP]	;@09996
	mov	ax, word ptr [bp+YO_ESP+2]	;@09999
	mov	word ptr ds:[T_SP], bx	;@0999C
	mov	bx, word ptr [bp+YO_EBX]	;@099A0
	mov	ax, word ptr [bp+YO_EBX+2]	;@099A3
	mov	word ptr ds:[T_BX], bx	;@099A6
	mov	bx, word ptr [bp+YO_EDX]	;@099AA
	mov	ax, word ptr [bp+YO_EDX+2]	;@099AD
	mov	word ptr ds:[T_DX], bx	;@099B0
	mov	bx, word ptr [bp+YO_ECX]	;@099B4
	mov	ax, word ptr [bp+YO_ECX+2]	;@099B7
	mov	word ptr ds:[T_CX], bx	;@099BA
	mov	bx, word ptr [bp+YO_EAX]	;@099BE
	mov	ax, word ptr [bp+YO_EAX+2]	;@099C1
	mov	word ptr ds:[T_AX], bx	;@099C4
	mov	bx, word ptr [bp+YO_EIP]	;@099C8
	mov	ax, word ptr [bp+YO_EIP+2]	;@099CB
	mov	word ptr ds:[T_IP], bx	;@099CE
	mov	bx, 3202h	;@099D2
	mov	word ptr ds:[T_FLAGS], bx	;@099D5
	ret	;@099D9
@@16:	cmp	ax, 3	;@099DA
	ja	@@17	;@099DD
	ret	;@099DF
@@17:	lar	bx, ax	;@099E0
	jne	@@18	;@099E3
	ret	;@099E5
@@18:	push	ax	;@099E6
	push	2	;@099E7
	push	50h	;@099E9
	call	SEND_TRACE	;@099EB
	add	sp, 6	;@099EE
	mov	ax, 3	;@099F1
	ret	;@099F4
@@19:	push	cx	;@099F5
	push	dx	;@099F6
	mov	bx, word ptr [si+D_LIMIT]	;@099F7
	mov	al, byte ptr [si+D_LIMIT_HI]	;@099F9
	mov	cl, al	;@099FC
	and	ax, 0Fh	;@099FE
	and	cl, 80h	;@09A01
	je	@@20	;@09A04
	push	cx	;@09A06
	mov	cl, 0Ch	;@09A07
	call	SHL_32_B	;@09A09
	pop	cx	;@09A0C
	add	bx, 0FFFh	;@09A0D
	adc	ax, 0	;@09A11
@@20:	pop	dx	;@09A14
	pop	cx	;@09A15
	ret	;@09A16
	db	9 dup (0)	;@09A17
; INT21_FCB_CALL: INT 21h functions 0Fh, 10h, 13h, 16h, 17h, 23h, 24h (from INT21_TABLE).
INT21_FCB_CALL	equ	$
	push	ds	;@09A20
	mov	al, 5	;@09A21
	call	GET_PACKET	;@09A23
	call	@@64	;@09A26
	mov	word ptr es:[di+PK_FUNCTION], 13h	;@09A29
	call	@@63	;@09A2F
	call	@@65	;@09A32
	call	RELEASE_PACKET	;@09A35
	pop	ds	;@09A38
	ret	;@09A39
; INT21_FCB_FIND: INT 21h functions 11h, 12h (from INT21_TABLE).
INT21_FCB_FIND	equ	$
	push	es	;@09A3A
	push	ds	;@09A3B
	mov	al, 5	;@09A3C
	call	GET_PACKET	;@09A3E
	call	@@64	;@09A41
	xor	cx, cx	;@09A44
	mov	cx, 2Ch	;@09A46
	call	ATTACH_BUFFER_2	;@09A49
	mov	word ptr es:[di+PK_FUNCTION], 14h	;@09A4C
	call	@@63	;@09A52
	call	@@65	;@09A55
	call	@@68	;@09A58
	call	RELEASE_PACKET	;@09A5B
	pop	ds	;@09A5E
	pop	es	;@09A5F
	ret	;@09A60
; INT21_FCB_READ: INT 21h functions 14h, 21h (from INT21_TABLE).
INT21_FCB_READ	equ	$
FCB_RECORD_SIZE	equ	0Eh	; RECORD: an FCB's record size word (SI moved past an extended FCB's 7-byte header first)
	mov	si, word ptr [bp+FR_DX]	;@09A61
	mov	al, byte ptr [si]	;@09A64
	cmp	al, 0FFh	;@09A66
	jne	@@21	;@09A68
	push	ax	;@09A6A
	xor	ax, ax	;@09A6B
	mov	ax, 7	;@09A6D
	add	si, ax	;@09A70
	pop	ax	;@09A72
@@21:	mov	ax, word ptr [si+FCB_RECORD_SIZE]	;@09A73
	xor	cx, cx	;@09A76
	mov	cx, ax	;@09A78
	cmp	cx, 1000h	;@09A7A
	jbe	@@22	;@09A7E
	jmp	@@61	;@09A80
@@22:	push	es	;@09A83
	push	ds	;@09A84
@@23:	push	cx	;@09A85
	mov	al, 5	;@09A86
	call	GET_PACKET	;@09A88
	call	ATTACH_BUFFER_2	;@09A8B
	call	@@64	;@09A8E
	mov	word ptr es:[di+PK_FUNCTION], 14h	;@09A91
	call	@@63	;@09A97
	pop	cx	;@09A9A
	call	@@68	;@09A9B
	call	@@65	;@09A9E
	call	RELEASE_PACKET	;@09AA1
	pop	ds	;@09AA4
	pop	es	;@09AA5
	ret	;@09AA6
; INT21_FCB_WRITE: INT 21h functions 15h, 22h (from INT21_TABLE).
INT21_FCB_WRITE	equ	$
	mov	si, word ptr [bp+FR_DX]	;@09AA7
	mov	al, byte ptr [si]	;@09AAA
	cmp	al, 0FFh	;@09AAC
	jne	@@24	;@09AAE
	push	ax	;@09AB0
	xor	ax, ax	;@09AB1
	mov	ax, 7	;@09AB3
	add	si, ax	;@09AB6
	pop	ax	;@09AB8
@@24:	mov	ax, word ptr [si+FCB_RECORD_SIZE]	;@09AB9
	xor	cx, cx	;@09ABC
	mov	cx, ax	;@09ABE
	cmp	cx, 1000h	;@09AC0
	jbe	@@25	;@09AC4
	jmp	@@61	;@09AC6
@@25:	push	es	;@09AC9
	push	ds	;@09ACA
@@26:	mov	al, 5	;@09ACB
	call	GET_PACKET	;@09ACD
	call	ATTACH_BUFFER_2	;@09AD0
	push	ds	;@09AD3
	push	di	;@09AD4
	mov	di, si	;@09AD5
	call	TASK_DTA	;@09AD7
	call	COPY_BYTES	;@09ADA
	pop	di	;@09ADD
	pop	ds	;@09ADE
	call	@@64	;@09ADF
	mov	word ptr es:[di+PK_FUNCTION], 14h	;@09AE2
	call	@@63	;@09AE8
	call	@@65	;@09AEB
	call	RELEASE_PACKET	;@09AEE
	pop	ds	;@09AF1
	pop	es	;@09AF2
	ret	;@09AF3
; INT21_ALLOC_INFO: INT 21h functions 1Bh, 1Ch (from INT21_TABLE).
INT21_ALLOC_INFO	equ	$
	push	ds	;@09AF4
	push	es	;@09AF5
	mov	al, 5	;@09AF6
	call	GET_PACKET	;@09AF8
	mov	word ptr es:[di+PK_FUNCTION], 16h	;@09AFB
	call	@@63	;@09B01
	mov	cx, word ptr es:[di+PK_SI]	;@09B04
	call	TASK_PSP	;@09B08
	xor	bx, bx	;@09B0B
	mov	bx, 3Ch	;@09B0D
	mov	ds, ax	;@09B10
	mov	byte ptr [bx], cl	;@09B12
	mov	word ptr [bp+FR_BX], bx	;@09B14
	and	word ptr [bp+FR_FLAGS], -2	;@09B17
	call	RELEASE_PACKET	;@09B1B
	pop	es	;@09B1E
	pop	ds	;@09B1F
	ret	;@09B20
; INT21_27_RANDOM_BLOCK_READ: INT 21h function 27h (from INT21_TABLE).
INT21_27_RANDOM_BLOCK_READ	equ	$
	mov	si, word ptr [bp+FR_DX]	;@09B21
	mov	al, byte ptr [si]	;@09B24
	cmp	al, 0FFh	;@09B26
	jne	@@27	;@09B28
	push	ax	;@09B2A
	xor	ax, ax	;@09B2B
	mov	ax, 7	;@09B2D
	add	si, ax	;@09B30
	pop	ax	;@09B32
@@27:	mov	cx, word ptr [bp+FR_CX]	;@09B33
	mov	ax, word ptr [si+FCB_RECORD_SIZE]	;@09B36
	cmp	ax, 1000h	;@09B39
	jbe	@@28	;@09B3C
	jmp	@@61	;@09B3E
@@28:	mul	cx	;@09B41
	jno	@@29	;@09B43
	jmp	@@32	;@09B45
@@29:	cmp	dx, 0	;@09B48
	je	@@30	;@09B4B
	jmp	@@32	;@09B4D
@@30:	cmp	ax, 1000h	;@09B50
	jbe	@@31	;@09B53
	jmp	@@32	;@09B55
@@31:	push	es	;@09B58
	push	ds	;@09B59
	mov	cx, ax	;@09B5A
	jmp	@@23	;@09B5C
@@32:	push	ds	;@09B5F
	push	es	;@09B60
	mov	al, 5	;@09B61
	call	GET_PACKET	;@09B63
	mov	cx, 1000h	;@09B66
	call	ATTACH_BUFFER_2	;@09B69
	mov	si, word ptr [bp+FR_DX]	;@09B6C
	mov	ax, word ptr [si+FCB_RECORD_SIZE]	; a bug: SI is FR_DX again, not moved past an extended FCB's 7-byte header (as @@27 does), so an extended FCB gives a wrong record size (and idiv faults on 0)	;@09B6F
	mov	bx, ax	;@09B72
	mov	cx, ax	;@09B74
	xor	dx, dx	;@09B76
	mov	ax, 1000h	;@09B78
	idiv	cx	;@09B7B
	mov	cx, word ptr [bp+FR_CX]	;@09B7D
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
	push	bp	;@09B80
	mov	bp, sp	;@09B81
	sub	sp, 18h	;@09B83
	mov	word ptr [bp+RBR_CHUNK_RECORDS], ax	;@09B86
	mov	word ptr [bp+RBR_LEFT], cx	;@09B89
	mov	word ptr [bp+RBR_RECORD_SIZE], bx	;@09B8C
	mov	word ptr [bp+RBR_DONE], 0	;@09B8F
	mov	word ptr [bp+RBR_RESULT], 0	;@09B94
	mov	word ptr [bp+RBR_FCB_SEG], ds	;@09B99
	mov	word ptr [bp+RBR_FCB_OFF], si	;@09B9C
	xor	cx, cx	;@09B9F
	mov	al, byte ptr [si]	;@09BA1
	cmp	al, 0FFh	;@09BA3
	jne	@@33	;@09BA5
	mov	cx, 2Ch	;@09BA7
	jmp	@@34	;@09BAA
@@33:	mov	cx, 25h	;@09BAD
@@34:	mov	word ptr [bp+RBR_FCB_LENGTH], cx	;@09BB0
	push	di	;@09BB3
	push	si	;@09BB4
	call	ATTACH_BUFFER	;@09BB5
	mov	di, si	;@09BB8
	pop	si	;@09BBA
	call	COPY_BYTES	;@09BBB
	pop	di	;@09BBE
	push	ds	;@09BBF
	call	TASK_DTA	;@09BC0
	mov	word ptr [bp+RBR_DTA_SEG], ds	;@09BC3
	mov	word ptr [bp+RBR_DTA_OFF], si	;@09BC6
	pop	ds	;@09BC9
@@35:	mov	cx, word ptr [bp+RBR_LEFT]	;@09BCA
	cmp	cx, 0	;@09BCD
	jne	@@36	;@09BD0
	jmp	@@40	;@09BD2
@@36:	cmp	cx, word ptr [bp+RBR_CHUNK_RECORDS]	;@09BD5
	jbe	@@37	;@09BD8
	mov	cx, word ptr [bp+RBR_CHUNK_RECORDS]	;@09BDA
@@37:	mov	word ptr es:[di+PK_REQUEST], 4	;@09BDD
	mov	word ptr es:[di+PK_FUNCTION], 14h	;@09BE3
	mov	byte ptr es:[di+PK_FLAGS], 5	;@09BE9
	mov	word ptr es:[di+PK_AX], 2700h	;@09BEE
	mov	word ptr es:[di+PK_CX], cx	;@09BF4
	call	SEND_AND_WAIT	;@09BF8
	mov	ax, word ptr es:[di+PK_AX]	;@09BFB
	mov	cx, word ptr es:[di+PK_CX]	;@09BFF
	mov	byte ptr [bp+RBR_RESULT], al	;@09C03
	cmp	al, 1	;@09C06
	jne	@@38	;@09C08
	jmp	@@40	;@09C0A
@@38:	cmp	al, 2	;@09C0D
	jne	@@39	;@09C0F
	jmp	@@40	;@09C11
@@39:	mov	ax, cx	;@09C14
	add	word ptr [bp+RBR_DONE], ax	;@09C16
	sub	word ptr [bp+RBR_LEFT], ax	;@09C19
	push	di	;@09C1C
	push	ds	;@09C1D
	push	es	;@09C1E
	xor	cx, cx	;@09C1F
	xor	dx, dx	;@09C21
	mul	word ptr [bp+RBR_RECORD_SIZE]	;@09C23
	mov	cx, ax	;@09C26
	mov	al, byte ptr es:[di+PK_BUFFER_2]	;@09C28
	call	PACKET_DATA_AREA	;@09C2C
	mov	ax, es	;@09C2F
	mov	ds, ax	;@09C31
	mov	es, word ptr [bp+RBR_DTA_SEG]	;@09C33
	mov	di, word ptr [bp+RBR_DTA_OFF]	;@09C36
	call	COPY_BYTES	;@09C39
	mov	word ptr [bp+RBR_DTA_OFF], di	;@09C3C
	pop	es	;@09C3F
	pop	ds	;@09C40
	pop	di	;@09C41
	jmp	@@35	;@09C42
@@40:	mov	al, byte ptr es:[di+PK_BUFFER]	;@09C44
	call	PACKET_DATA_AREA	;@09C48
	push	di	;@09C4B
	push	ds	;@09C4C
	push	es	;@09C4D
	pop	ds	;@09C4E
	pop	es	;@09C4F
	mov	cx, word ptr [bp+RBR_FCB_LENGTH]	;@09C50
	mov	es, word ptr [bp+RBR_FCB_SEG]	;@09C53
	mov	di, word ptr [bp+RBR_FCB_OFF]	;@09C56
	call	COPY_BYTES	;@09C59
	push	ds	;@09C5C
	push	es	;@09C5D
	pop	ds	;@09C5E
	pop	es	;@09C5F
	pop	di	;@09C60
	mov	cx, word ptr [bp+RBR_DONE]	;@09C61
	mov	bl, byte ptr [bp+RBR_RESULT]	;@09C64
	mov	sp, bp	;@09C67
	pop	bp	;@09C69
	call	RELEASE_PACKET	;@09C6A
	mov	word ptr [bp+FR_CX], cx	;@09C6D
	mov	word ptr [bp+FR_CX+2], 0	;@09C70
	mov	ax, word ptr [bp+FR_AX]	;@09C75
	mov	al, bl	;@09C78
	mov	word ptr [bp+FR_AX], ax	;@09C7A
	cmp	al, 0	;@09C7D
	jne	@@41	;@09C7F
	and	word ptr [bp+FR_FLAGS], -2	;@09C81
	jmp	@@42	;@09C85
@@41:	or	word ptr [bp+FR_FLAGS], 1	;@09C88
@@42:	pop	es	;@09C8C
	pop	ds	;@09C8D
	ret	;@09C8E
; FCB_RANDOM_BLOCK_WRITE: DOS random block write (AX=2800h) on the FCB at DS:DX with CX records.
; Small transfers go out in one packet; larger ones are sent from the DTA in 4K chunks, the FCB
; copied back each time, and CX and AL set from the result.
FCB_RANDOM_BLOCK_WRITE	equ	$	; (an equate: a label would end the routine's @@ scope)
	xchg	ax, cx	;@09C8F
	push	ax	;@09C90
	mov	al, 46h	;@09C91
	mov	ah, 1	;@09C93
	call	TRACE_CHAR	;@09C95
	pop	ax	;@09C98
	xchg	ax, cx	;@09C99
	xchg	bx, cx	;@09C9A
	push	ax	;@09C9C
	mov	al, 20h	;@09C9D
	mov	ah, 1	;@09C9F
	call	TRACE_CHAR	;@09CA1
	pop	ax	;@09CA4
	xchg	bx, cx	;@09CA5
	mov	si, word ptr [bp+FR_DX]	;@09CA7
	mov	al, byte ptr [si]	;@09CAA
	cmp	al, -1	;@09CAC
	jne	@@43	;@09CAE
	push	ax	;@09CB0
	xor	ax, ax	;@09CB1
	mov	ax, 7	;@09CB3
	add	si, ax	;@09CB6
	pop	ax	;@09CB8
@@43:	mov	cx, word ptr [bp+FR_CX]	;@09CB9
	mov	ax, word ptr [si+FCB_RECORD_SIZE]	;@09CBC
	cmp	ax, 1000h	;@09CBF
	jbe	@@44	;@09CC2
	jmp	near ptr @@61	;@09CC4
@@44:	mul	cx	;@09CC7
	jno	@@45	;@09CC9
	jmp	@@48	;@09CCB
@@45:	cmp	dx, 0	;@09CCE
	je	@@46	;@09CD1
	jmp	@@48	;@09CD3
@@46:	cmp	ax, 1000h	;@09CD6
	jbe	@@47	;@09CD9
	jmp	@@48	;@09CDB
@@47:	push	es	;@09CDE
	push	ds	;@09CDF
	mov	cx, ax	;@09CE0
	jmp	near ptr @@26	;@09CE2
@@48:	push	ds	;@09CE5
	push	es	;@09CE6
	mov	al, 5	;@09CE7
	call	GET_PACKET	;@09CE9
	mov	cx, 1000h	;@09CEC
	call	ATTACH_BUFFER_2	;@09CEF
	mov	si, word ptr [bp+FR_DX]	;@09CF2
	mov	ax, word ptr [si+FCB_RECORD_SIZE]	; a bug: as at 09B6F, an extended FCB's header is not skipped here (unlike @@43)	;@09CF5
	mov	bx, ax	;@09CF8
	mov	cx, ax	;@09CFA
	xor	dx, dx	;@09CFC
	mov	ax, 1000h	;@09CFE
	idiv	cx	;@09D01
	mov	cx, word ptr [bp+FR_CX]	;@09D03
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
	push	bp	;@09D06
	mov	bp, sp	;@09D07
	sub	sp, 1Ah	;@09D09
	mov	word ptr [bp+RBW_CHUNK_RECORDS], ax	;@09D0C
	mov	word ptr [bp+RBW_LEFT], cx	;@09D0F
	mov	word ptr [bp+RBW_RECORD_SIZE], bx	;@09D12
	mul	bx	;@09D15
	mov	word ptr [bp+RBW_CHUNK_BYTES], ax	;@09D17
	mov	word ptr [bp+RBW_DONE], 0	;@09D1A
	mov	word ptr [bp+RBW_RESULT], 0	;@09D1F
	mov	word ptr [bp+RBW_FCB_SEG], ds	;@09D24
	mov	word ptr [bp+RBW_FCB_OFF], si	;@09D27
	xor	cx, cx	;@09D2A
	mov	al, byte ptr [si]	;@09D2C
	cmp	al, -1	;@09D2E
	jne	@@49	;@09D30
	mov	cx, 2Ch	;@09D32
	jmp	@@50	;@09D35
@@49:	mov	cx, 25h	;@09D38
@@50:	mov	word ptr [bp+RBW_FCB_LENGTH], cx	;@09D3B
	push	di	;@09D3E
	push	si	;@09D3F
	call	ATTACH_BUFFER	;@09D40
	mov	di, si	;@09D43
	pop	si	;@09D45
	call	COPY_BYTES	;@09D46
	pop	di	;@09D49
	push	ds	;@09D4A
	call	TASK_DTA	;@09D4B
	mov	word ptr [bp+RBW_DTA_SEG], ds	;@09D4E
	mov	word ptr [bp+RBW_DTA_OFF], si	;@09D51
	pop	ds	;@09D54
@@51:	mov	cx, word ptr [bp+RBW_LEFT]	;@09D55
	cmp	cx, 0	;@09D58
	jne	@@52	;@09D5B
	jmp	near ptr @@56	;@09D5D
@@52:	cmp	cx, word ptr [bp+RBW_CHUNK_RECORDS]	;@09D60
	jbe	@@53	;@09D63
	mov	cx, word ptr [bp+RBW_CHUNK_RECORDS]	;@09D65
@@53:	push	cx	;@09D68
	push	di	;@09D69
	push	ds	;@09D6A
	push	es	;@09D6B
	xor	cx, cx	;@09D6C
	pop	cx	; a bug: this pops the ES pushed above, so CX is the packet's selector (the communication area's, 28h), not the chunk's byte count (RBW_CHUNK_BYTES, set but never read): 28h bytes are copied from the DTA per chunk while the base writes whole records	;@09D6E
	push	cx	;@09D6F
	mov	al, byte ptr es:[di+PK_BUFFER_2]	;@09D70
	call	PACKET_DATA_AREA	;@09D74
	mov	di, si	;@09D77
	mov	ds, word ptr [bp+RBW_DTA_SEG]	;@09D79
	mov	si, word ptr [bp+RBW_DTA_OFF]	;@09D7C
	call	COPY_BYTES	;@09D7F
	mov	word ptr [bp+RBW_DTA_OFF], si	;@09D82
	pop	es	;@09D85
	pop	ds	;@09D86
	pop	di	;@09D87
	pop	cx	;@09D88
	mov	word ptr es:[di+PK_REQUEST], 4	;@09D89
	mov	word ptr es:[di+PK_FUNCTION], 14h	;@09D8F
	mov	byte ptr es:[di+PK_FLAGS], 5	;@09D95
	mov	word ptr es:[di+PK_AX], 2800h	;@09D9A
	mov	word ptr es:[di+PK_CX], cx	;@09DA0
	call	SEND_AND_WAIT	;@09DA4
	mov	al, byte ptr es:[di+PK_BUFFER]	;@09DA7
	call	PACKET_DATA_AREA	;@09DAB
	push	di	;@09DAE
	push	ds	;@09DAF
	push	es	;@09DB0
	pop	ds	;@09DB1
	pop	es	;@09DB2
	xor	cx, cx	;@09DB3
	mov	cx, word ptr [bp+RBW_FCB_LENGTH]	;@09DB5
	mov	es, word ptr [bp+RBW_FCB_SEG]	;@09DB8
	mov	di, word ptr [bp+RBW_FCB_OFF]	;@09DBB
	call	COPY_BYTES	;@09DBE
	push	ds	;@09DC1
	push	es	;@09DC2
	pop	ds	;@09DC3
	pop	es	;@09DC4
	pop	di	;@09DC5
	mov	ax, word ptr es:[di+PK_AX]	;@09DC6
	mov	cx, word ptr es:[di+PK_CX]	;@09DCA
	mov	byte ptr [bp+RBW_RESULT], al	;@09DCE
	cmp	al, 1	;@09DD1
	jne	@@54	;@09DD3
	jmp	@@56	;@09DD5
@@54:	cmp	al, 2	;@09DD8
	jne	@@55	;@09DDA
	jmp	@@56	;@09DDC
@@55:	mov	ax, cx	;@09DDF
	add	word ptr [bp+RBW_DONE], ax	;@09DE1
	sub	word ptr [bp+RBW_LEFT], ax	;@09DE4
	jmp	near ptr @@51	;@09DE7
@@56:	mov	cx, word ptr [bp+RBW_DONE]	;@09DEA
	mov	bl, byte ptr [bp+RBW_RESULT]	;@09DED
	mov	sp, bp	;@09DF0
	pop	bp	;@09DF2
	call	RELEASE_PACKET	;@09DF3
	mov	word ptr [bp+FR_CX], cx	;@09DF6
	mov	word ptr [bp+FR_CX+2], 0	;@09DF9
	mov	ax, word ptr [bp+FR_AX]	;@09DFE
	mov	al, bl	;@09E01
	mov	word ptr [bp+FR_AX], ax	;@09E03
	cmp	al, 0	;@09E06
	jne	@@57	;@09E08
	and	word ptr [bp+FR_FLAGS], -2	;@09E0A
	jmp	@@58	;@09E0E
@@57:	or	word ptr [bp+FR_FLAGS], 1	;@09E11
@@58:	pop	es	;@09E15
	pop	ds	;@09E16
	ret	;@09E17
; INT21_29_PARSE_NAME: INT 21h function 29h (from INT21_TABLE).
INT21_29_PARSE_NAME	equ	$
	push	ds	;@09E18
	push	es	;@09E19
	mov	al, 5	;@09E1A
	call	GET_PACKET	;@09E1C
	mov	si, word ptr [bp+FR_DI]	;@09E1F
	push	ds	;@09E22
	mov	ds, word ptr [bp+FR_ES]	;@09E23
	xor	cx, cx	;@09E26
	mov	al, byte ptr [si]	;@09E28
	cmp	al, -1	;@09E2A
	jne	@@59	;@09E2C
	mov	cx, 2Ch	;@09E2E
	jmp	@@60	;@09E31
@@59:	mov	cx, 25h	;@09E34
@@60:	call	ATTACH_BUFFER	;@09E37
	push	di	;@09E3A
	mov	di, si	;@09E3B
	mov	si, word ptr [bp+FR_DI]	;@09E3D
	push	cx	;@09E40
	call	COPY_BYTES	;@09E41
	pop	cx	;@09E44
	pop	di	;@09E45
	pop	ds	;@09E46
	push	cx	;@09E47
	push	es	;@09E48
	mov	al, 0Dh	;@09E49
	push	ds	;@09E4B
	pop	es	;@09E4C
	push	di	;@09E4D
	mov	di, word ptr [bp+FR_SI]	;@09E4E
	call	STRING_LENGTH	;@09E51
	pop	di	;@09E54
	pop	es	;@09E55
	call	ATTACH_BUFFER_2	;@09E56
	push	di	;@09E59
	mov	di, si	;@09E5A
	mov	si, word ptr [bp+FR_SI]	;@09E5C
	call	COPY_UNTIL	;@09E5F
	pop	di	;@09E62
	pop	cx	;@09E63
	mov	word ptr es:[di+PK_FUNCTION], 15h	;@09E64
	call	L09EB5	;@09E6A
	mov	al, byte ptr es:[di+PK_BUFFER]	;@09E6D
	call	PACKET_DATA_AREA	;@09E71
	push	di	;@09E74
	mov	ds, word ptr [bp+FR_ES]	;@09E75
	mov	di, word ptr [bp+FR_DI]	;@09E78
	push	ds	;@09E7B
	push	es	;@09E7C
	pop	ds	;@09E7D
	pop	es	;@09E7E
	call	COPY_BYTES	;@09E7F
	push	ds	;@09E82
	push	es	;@09E83
	pop	ds	;@09E84
	pop	es	;@09E85
	pop	di	;@09E86
	mov	cx, word ptr es:[di+PK_SI]	;@09E87
	add	word ptr [bp+FR_SI], cx	;@09E8B
	call	RELEASE_PACKET	;@09E8E
	pop	es	;@09E91
	pop	ds	;@09E92
	ret	;@09E93
@@61:	call	RETURN_EMPTY_2	;@09E94
	push	0	;@09E97
	push	2Ah	;@09E99
	call	SEND_TRACE	;@09E9B
	add	sp, 4	;@09E9E
	call	TRACE_ENABLED	;@09EA1
	jb	@@62	;@09EA4
	push	0	;@09EA6
	push	53h	;@09EA8
	call	SEND_TRACE	;@09EAA
	add	sp, 4	;@09EAD
	jmp	ABORT_TO_KERNEL	;@09EB0
@@62:	int	3	;@09EB3
	ret	;@09EB4
L09EB5	equ	$	; (an equate: a label here would end the routine's @@ scope)
@@63:	call	FRAME_TO_PACKET	;@09EB5
	mov	word ptr es:[di+PK_REQUEST], 4	;@09EB8
	call	SEND_AND_WAIT	;@09EBE
	call	PACKET_TO_FRAME	;@09EC1
	ret	;@09EC4
@@64:	xor	cx, cx	;@09EC5
	mov	cx, 2Ch	;@09EC7
	call	ATTACH_BUFFER	;@09ECA
	push	di	;@09ECD
	mov	di, si	;@09ECE
	mov	si, word ptr [bp+FR_DX]	;@09ED0
	call	COPY_BYTES	;@09ED3
	pop	di	;@09ED6
	ret	;@09ED7
@@65:	xor	cx, cx	;@09ED8
	mov	si, word ptr [bp+FR_DX]	;@09EDA
	mov	al, byte ptr [si]	;@09EDD
	cmp	al, 0FFh	;@09EDF
	jne	@@66	;@09EE1
	mov	cx, 2Ch	;@09EE3
	jmp	@@67	;@09EE6
@@66:	mov	cx, 25h	;@09EE9
@@67:	mov	al, byte ptr es:[di+PK_BUFFER]	;@09EEC
	call	PACKET_DATA_AREA	;@09EF0
	push	di	;@09EF3
	mov	di, word ptr [bp+FR_DX]	;@09EF4
	push	ds	;@09EF7
	push	es	;@09EF8
	pop	ds	;@09EF9
	pop	es	;@09EFA
	push	cx	;@09EFB
	call	COPY_BYTES	;@09EFC
	pop	cx	;@09EFF
	push	ds	;@09F00
	push	es	;@09F01
	pop	ds	;@09F02
	pop	es	;@09F03
	pop	di	;@09F04
	ret	;@09F05
@@68:	mov	al, byte ptr es:[di+PK_BUFFER_2]	;@09F06
	call	PACKET_DATA_AREA	;@09F0A
	push	ds	;@09F0D
	push	di	;@09F0E
	push	si	;@09F0F
	call	TASK_DTA	;@09F10
	mov	di, si	;@09F13
	pop	si	;@09F15
	push	ds	;@09F16
	push	es	;@09F17
	pop	ds	;@09F18
	pop	es	;@09F19
	call	COPY_BYTES	;@09F1A
	push	ds	;@09F1D
	push	es	;@09F1E
	pop	ds	;@09F1F
	pop	es	;@09F20
	pop	di	;@09F21
	pop	ds	;@09F22
	ret	;@09F23
	db	0Ch dup (0)	;@09F24

SNDT_CODE	equ	4	; the trace code (the word pushed last), sent as PK_FUNCTION
SNDT_COUNT	equ	6	; bytes of data pushed before it (0: none), sent as PK_AX
SNDT_DATA	equ	8	; the data, copied into the packet's buffer
; SEND_TRACE: a trace request (28h) sent to the base.
SEND_TRACE:	push	bp	;@09F30
	mov	bp, sp	;@09F31
	push	ax	;@09F33
	push	cx	;@09F34
	push	es	;@09F35
	push	di	;@09F36
	push	si	;@09F37
	push	ds	;@09F38
	mov	es, word ptr cs:SEL_COMM_AREA	;@09F39
	mov	al, 1	;@09F3E
	call	GET_PACKET	;@09F40
	mov	word ptr es:[di+PK_REQUEST], 28h	;@09F43
	mov	ax, word ptr [bp+SNDT_CODE]	;@09F49
	mov	word ptr es:[di+PK_FUNCTION], ax	;@09F4C
	mov	cx, word ptr [bp+SNDT_COUNT]	;@09F50
	mov	word ptr es:[di+PK_AX], cx	;@09F53
	cmp	cx, 0	;@09F57
	je	@@1	;@09F5A
	call	ATTACH_BUFFER	;@09F5C
	push	si	;@09F5F
	push	di	;@09F60
	push	ss	;@09F61
	pop	ds	;@09F62
	mov	di, si	;@09F63
	mov	si, bp	;@09F65
	add	si, SNDT_DATA	;@09F67
	cld	;@09F6A
	rep movsb	;@09F6B
	pop	di	;@09F6D
	pop	si	;@09F6E
@@1:	call	SEND_AND_WAIT	;@09F6F
	call	RELEASE_PACKET	;@09F72
	pop	ds	;@09F75
	pop	si	;@09F76
	pop	di	;@09F77
	pop	es	;@09F78
	pop	cx	;@09F79
	pop	ax	;@09F7A
	pop	bp	;@09F7B
	ret	;@09F7C

; TRACE_ENABLED: carry when tracing is on ([27h] bit 4); then empty hook routines.
TRACE_ENABLED:	push	ds	;@09F7D
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@09F7E
	test	word ptr ds:[KD_OPTION_FLAGS], 10h	;@09F83
	jne	@@1	;@09F89
	clc	;@09F8B
	jmp	@@2	;@09F8C
@@1:	stc	;@09F8F
@@2:	pop	ds	;@09F90
	ret	;@09F91
	db	0Eh dup (0)	;@09F92
	ret	;@09FA0
; INT21_F4: INT 21h function F4h (from INT21_EXT_TABLE).
INT21_F4	equ	$
	ret	;@09FA1
	db	0Eh dup (0)	;@09FA2
; INT21_82_83_84_93: INT 21h functions 82h, 83h, 84h, 93h (from INT21_TABLE).
INT21_82_83_84_93	equ	$
	ret	;@09FB0
	db	0Fh dup (0)	;@09FB1

; SET_TASK_STACK: the task AX's ring 0 stack set: T_SP0 = BX, TASK_BASE_SP = BX-0Ch (the SP the
; exception handlers see after their first push when an interrupt without an error code came from
; ring 3, which they take for a hardware IRQ). Called by ALLOC_TSS (5C4h), and by TASK_ENTRY_SAVE
; and TASK_ENTRY_RETURN, which move T_SP0 down and back around a call into a task.
SET_TASK_STACK:	push	ds	;@09FC0
	push	ax	;@09FC1
	push	bx	;@09FC2
	call	TASK_DATA_OF	;@09FC3
	mov	word ptr ds:[T_SP0], bx	;@09FC6
	sub	bx, 0Ch	;@09FCA
	mov	word ptr ds:[TASK_BASE_SP], bx	;@09FCD
	pop	bx	;@09FD1
	pop	ax	;@09FD2
	pop	ds	;@09FD3
	ret	;@09FD4
; REFLECT_IRQ_IRET: a separate entry after SET_TASK_STACK (jumped to by INT_STUB_REFLECT and the
; IRQ paths of the exception handlers, BX pushed): REFLECT_IRQ, BX popped, iret. (It was named
; REFLECT_IRQ_IRET.)
REFLECT_IRQ_IRET:	call	REFLECT_IRQ	;@09FD5
	pop	bx	;@09FD8
	iret	;@09FD9
	db	6 dup (0)	;@09FDA

; COPY_TO_ENVIRONMENT: the environment strings at ES:SI (up to the empty one) copied into the
; current task's environment (TASK_ENVIRONMENT), followed by the word 1 and the program's full name
; (INT 21h function 60h of the name at 1ADh in the communication area); the buffers of the packet
; DI given back (RELEASE_BUFFERS). The CX passed (the environment size) is not used.
COPY_TO_ENVIRONMENT:	push	ax	;@09FE0
	push	bx	;@09FE1
	push	cx	;@09FE2
	push	dx	;@09FE3
	push	ds	;@09FE4
	push	es	;@09FE5
	push	di	;@09FE6
	push	si	;@09FE7
	mov	bx, di	;@09FE8
	push	es	;@09FEA
	pop	ds	;@09FEB
	push	si	;@09FEC
	call	TASK_ENVIRONMENT	;@09FED
	mov	es, ax	;@09FF0
	mov	di, si	;@09FF2
	pop	si	;@09FF4
	cld	;@09FF5
@@1:	lodsb	;@09FF6
	nop	;@09FF7
	stosb	;@09FF8
	nop	;@09FF9
	cmp	al, 0	;@09FFA
	jne	@@1	;@09FFC
	lodsb	;@09FFE
	nop	;@09FFF
	stosb	;@0A000
	nop	;@0A001
	cmp	al, 0	;@0A002
	jne	@@1	;@0A004
	mov	al, 1	;@0A006
	stosb	;@0A008
	nop	;@0A009
	xor	al, al	;@0A00A
	stosb	;@0A00C
	nop	;@0A00D
	push	es	;@0A00E
	push	di	;@0A00F
	mov	es, word ptr cs:SEL_COMM_AREA	;@0A010
	mov	di, bx	;@0A015
	call	RELEASE_BUFFERS	;@0A017
	pop	di	;@0A01A
	pop	es	;@0A01B
	mov	ds, word ptr cs:SEL_COMM_AREA	;@0A01C
	mov	si, 1ADh	;@0A021
	mov	ah, 60h	;@0A024
	int	21h	;@0A026
	pop	si	;@0A028
	pop	di	;@0A029
	pop	es	;@0A02A
	pop	ds	;@0A02B
	pop	dx	;@0A02C
	pop	cx	;@0A02D
	pop	bx	;@0A02E
	pop	ax	;@0A02F
	ret	;@0A030
	db	0Fh dup (0)	;@0A031

; OPEN_PROGRAM_FILE: the program name at 1ADh in the communication area upper-cased in place and
; opened for reading (DOS 3Dh); its handle stored in COMM_PROGRAM_HANDLE, AX 0, or AX the DOS
; error. (It was named UPPERCASE_NAME.)
OPEN_PROGRAM_FILE:	push	ds	;@0A040
	push	es	;@0A041
	push	bx	;@0A042
	push	cx	;@0A043
	push	dx	;@0A044
	push	di	;@0A045
	push	si	;@0A046
	mov	si, 1ADh	;@0A047
	mov	di, si	;@0A04A
	mov	es, word ptr cs:SEL_COMM_AREA	;@0A04C
	mov	ds, word ptr cs:SEL_COMM_AREA	;@0A051
	cld	;@0A056
@@1:	lodsb	;@0A057
	cmp	al, 61h	;@0A058
	jb	@@2	;@0A05A
	cmp	al, 7Ah	;@0A05C
	ja	@@2	;@0A05E
	sub	al, 20h	;@0A060
@@2:	stosb	;@0A062
	cmp	al, 0	;@0A063
	jne	@@1	;@0A065
	xor	dx, dx	;@0A067
	mov	dx, 1ADh	;@0A069
	xor	al, al	;@0A06C
	mov	ah, 3Dh	;@0A06E
	call	DOS_INT21	;@0A070
	jae	@@3	;@0A073
	jmp	@@4	;@0A075
@@3:	mov	word ptr es:[COMM_PROGRAM_HANDLE], ax	;@0A078
	xor	ax, ax	;@0A07C
@@4:	pop	si	;@0A07E
	pop	di	;@0A07F
	pop	dx	;@0A080
	pop	cx	;@0A081
	pop	bx	;@0A082
	pop	es	;@0A083
	pop	ds	;@0A084
	ret	;@0A085

; FILE_EXTENSION: DS:SI = the last '.' of the file name at 1ADh (DS set to ES; the name's start when
; it has none); AX 0.
FILE_EXTENSION:	push	cx	;@0A086
	push	di	;@0A087
	mov	ax, es	;@0A088
	mov	ds, ax	;@0A08A
	mov	di, 1ADh	;@0A08C
	xor	al, al	;@0A08F
	mov	cx, 0FFh	;@0A091
	cld	;@0A094
	repne scasb	;@0A095
	dec	di	;@0A097
	mov	cx, di	;@0A098
	sub	cx, 1ADh	;@0A09A
	mov	al, 2Eh	;@0A09E
	std	;@0A0A0
	repne scasb	;@0A0A1
	mov	si, di	;@0A0A3
	inc	si	;@0A0A5
	cld	;@0A0A6
	xor	ax, ax	;@0A0A7
	pop	di	;@0A0A9
	pop	cx	;@0A0AA
	ret	;@0A0AB

; READ_PROGRAM_HEADER: the first 24h bytes at the program's place in its file (COMM_PROGRAM_POS in
; COMM_PROGRAM_HANDLE) read into COMM_EXE_HEADER for IDENTIFY_PROGRAM's signature tests; AX 0, or
; the DOS error with carry; COMM_LOAD_ERROR cleared; DS = ES. (It was named EXEC_OVERLAY.)
READ_PROGRAM_HEADER:	push	ds	;@0A0AC
	push	bx	;@0A0AD
	push	dx	;@0A0AE
	mov	byte ptr es:[COMM_LOAD_ERROR], 0	;@0A0AF
	mov	ax, es	;@0A0B5
	mov	ds, ax	;@0A0B7
	mov	bx, word ptr es:[COMM_PROGRAM_POS]	;@0A0B9
	mov	ax, word ptr es:[COMM_PROGRAM_POS+2]	;@0A0BE
	mov	cx, ax	;@0A0C2
	mov	dx, bx	;@0A0C4
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@0A0C6
	mov	al, 0	;@0A0CB
	mov	ah, 42h	;@0A0CD
	call	DOS_INT21	;@0A0CF
	jae	@@1	;@0A0D2
	jmp	@@2	;@0A0D4
@@1:	xor	dx, dx	;@0A0D7
	mov	dx, 1EDh	;@0A0D9
	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@0A0DC
	xor	cx, cx	;@0A0E1
	mov	cx, 24h	;@0A0E3
	mov	ah, 3Fh	;@0A0E6
	call	DOS_INT21	;@0A0E8
	jb	@@2	;@0A0EB
	xor	ax, ax	;@0A0ED
@@2:	pop	dx	;@0A0EF
	pop	bx	;@0A0F0
	pop	ds	;@0A0F1
	ret	;@0A0F2
	db	0Dh dup (0)	;@0A0F3

; FIX_SELECTOR_FAULT_ON: set by the exec header's flag bit 0; when nonzero GP_FAULT_HANDLER calls
; FIX_SELECTOR_FAULT. (It was named SELECTOR_KINDS_ON.)
FIX_SELECTOR_FAULT_ON	dw	1	;@0A100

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
; and skipped. Any other fault returns to the handler. (It was named SELECTOR_KINDS.)
FIX_SELECTOR_FAULT:	push	cx	;@0A102
	push	dx	;@0A103
	push	di	;@0A104
@@1:	mov	ax, word ptr [bp+SELK_ERROR]	;@0A105
	mov	bx, word ptr [bp+SELK_IP]	;@0A108
	mov	cx, word ptr [bp+SELK_CS]	;@0A10B
	cmp	ax, 0	;@0A10E
	jne	@@2	;@0A111
	jmp	@@24	;@0A113
@@2:	and	ax, 7	;@0A116
	cmp	ax, 4	;@0A119
	je	@@4	;@0A11C
@@3:	pop	di	;@0A11E
	pop	dx	;@0A11F
	pop	cx	;@0A120
	ret	;@0A121
@@4:	mov	ax, word ptr [bp+SELK_ERROR]	;@0A122
	test	al, 2	;@0A125
	jne	@@3	;@0A127
	and	ax, 0FFFCh	;@0A129
	lar	bx, ax	;@0A12C
	je	@@5	;@0A12F
	jmp	@@26	;@0A131
@@5:	mov	cx, bx	;@0A134
	and	bx, 7000h	;@0A136
	cmp	bx, 7000h	;@0A13A
	jne	@@3	;@0A13E
	mov	bx, cx	;@0A140
	and	bx, 800h	;@0A142
	mov	cx, word ptr [bp+SELK_CS]	;@0A146
	mov	ds, cx	;@0A149
	mov	si, word ptr [bp+SELK_IP]	;@0A14B
@@6:	push	ax	;@0A14E
	mov	ax, word ptr [si]	;@0A14F
	mov	cx, ax	;@0A151
	pop	ax	;@0A153
	cmp	cl, 0CDh	;@0A154
	je	@@9	;@0A157
	cmp	cl, 9Ah	;@0A159
	je	@@9	;@0A15C
	cmp	cl, 0EAh	;@0A15E
	je	@@9	;@0A161
	cmp	cl, 0CBh	;@0A163
	je	@@9	;@0A166
	cmp	cl, 0CAh	;@0A168
	je	@@9	;@0A16B
	cmp	cl, 0CFh	;@0A16D
	je	@@9	;@0A170
	cmp	cl, 0CCh	;@0A172
	je	@@9	;@0A175
	cmp	cl, 0CEh	;@0A177
	je	@@9	;@0A17A
	cmp	cl, 67h	;@0A17C
	je	@@8	;@0A17F
	cmp	cl, 0F0h	;@0A181
	je	@@8	;@0A184
	cmp	cl, 66h	;@0A186
	je	@@8	;@0A189
	cmp	cl, 2Eh	;@0A18B
	je	@@8	;@0A18E
	cmp	cl, 3Eh	;@0A190
	je	@@8	;@0A193
	cmp	cl, 26h	;@0A195
	je	@@8	;@0A198
	cmp	cl, 34h	; 34h and 35h are not prefixes (xor al/ax with an immediate): the FS and GS prefixes are 64h and 65h (inferred slip; IS_INSTRUCTION_PREFIX has the same list)	;@0A19A
	je	@@8	;@0A19D
	cmp	cl, 35h	;@0A19F
	je	@@8	;@0A1A2
	cmp	cl, 36h	;@0A1A4
	je	@@8	;@0A1A7
	cmp	cl, 0FFh	;@0A1A9
	jne	@@7	;@0A1AC
	and	ch, 38h	;@0A1AE
	cmp	ch, 18h	;@0A1B1
	je	@@9	;@0A1B4
	cmp	ch, 28h	;@0A1B6
	je	@@9	;@0A1B9
@@7:	jmp	@@10	;@0A1BB
@@8:	inc	si	;@0A1BE
	jmp	@@6	;@0A1BF
@@9:	cmp	bx, 0	;@0A1C1
	jne	@@11	;@0A1C4
	jmp	@@12	;@0A1C6
@@10:	cmp	bx, 0	;@0A1C9
	je	@@11	;@0A1CC
	jmp	@@12	;@0A1CE
@@11:	pop	di	;@0A1D1
	pop	dx	;@0A1D2
	pop	cx	;@0A1D3
	ret	;@0A1D4
@@12:	mov	si, word ptr [bp+SELK_ERROR]	;@0A1D5
	and	si, -8	;@0A1D8
	push	es	;@0A1DB
	call	TASK_GDT_ALIAS	;@0A1DC
	mov	di, word ptr es:[si+SG_LINK]	;@0A1DF
	and	di, 1FFFh	;@0A1E3
	call	TASK_LDT_DATA	;@0A1E7
	pop	es	;@0A1EA
	cmp	di, 0	;@0A1EB
	jne	@@14	;@0A1EE
	push	bx	;@0A1F0
	mov	ax, word ptr [bp+SELK_ERROR]	;@0A1F1
	and	ax, 0FFFCh	;@0A1F4
	mov	bx, ax	;@0A1F7
	xor	bx, 8	;@0A1F9
	call	SAME_BASE_AND_SIZE	;@0A1FC
	jne	@@13	;@0A1FF
	mov	di, bx	;@0A201
	shr	di, 3	;@0A203
	pop	bx	;@0A206
	jmp	@@14	;@0A207
@@13:	pop	bx	;@0A20A
	jmp	@@11	;@0A20B
@@14:	shl	di, 3	;@0A20D
	mov	ax, word ptr [si]	;@0A210
	xchg	word ptr [di], ax	;@0A212
	xchg	word ptr [si], ax	;@0A214
	mov	ax, word ptr [si+D_BASE_LO]	;@0A216
	xchg	word ptr [di+D_BASE_LO], ax	;@0A219
	xchg	word ptr [si+D_BASE_LO], ax	;@0A21C
	mov	ax, word ptr [si+D_BASE_MID]	;@0A21F
	xchg	word ptr [di+D_BASE_MID], ax	;@0A222
	xchg	word ptr [si+D_BASE_MID], ax	;@0A225
	mov	ax, word ptr [si+D_LIMIT_HI]	;@0A228
	xchg	word ptr [di+D_LIMIT_HI], ax	;@0A22B
	xchg	word ptr [si+D_LIMIT_HI], ax	;@0A22E
	mov	cx, si	;@0A231
	mov	dx, di	;@0A233
	or	cx, 7	;@0A235
	or	dx, 7	;@0A238
	cmp	bx, 0	;@0A23B
	je	@@15	;@0A23E
	xchg	cx, dx	;@0A240
@@15:	mov	ax, word ptr [bp+SELK_CS]	; only CS on DX and the data registers on CX are changed: both descriptors have the same base and size, so a register is moved only where the exchange would leave it on the wrong kind of segment (deliberate, not a missed case)	;@0A242
	cmp	ax, dx	;@0A245
	jne	@@16	;@0A247
	mov	word ptr [bp+SELK_CS], cx	;@0A249
@@16:	mov	ax, word ptr [bp+SELK_SS]	;@0A24C
	cmp	ax, cx	;@0A24F
	jne	@@17	;@0A251
	mov	word ptr [bp+SELK_SS], dx	;@0A253
@@17:	mov	ax, word ptr [bp+SELK_DS]	;@0A256
	cmp	ax, cx	;@0A259
	jne	@@18	;@0A25B
	mov	word ptr [bp+SELK_DS], dx	;@0A25D
@@18:	mov	ax, es	;@0A260
	cmp	ax, cx	;@0A262
	jne	@@19	;@0A264
	mov	es, dx	;@0A266
@@19:	mov	ax, es	;@0A268
	mov	es, ax	;@0A26A
@@20:	pop	di	;@0A26C
	pop	dx	;@0A26D
	pop	cx	;@0A26E
	pop	ax	;@0A26F
	pop	bp	;@0A270
	pop	ds	;@0A271
	pop	si	;@0A272
	pop	bx	;@0A273
	pop	ax	;@0A274
	add	sp, 2	;@0A275
	iret	;@0A278
@@21:	xor	ax, ax	;@0A279
	mov	es, ax	;@0A27B
	jmp	@@23	;@0A27D
@@22:	xor	ax, ax	;@0A280
	mov	word ptr [bp+SELK_DS], ax	;@0A282
@@23:	inc	word ptr [bp+SELK_IP]	;@0A285
	add	word ptr [bp+SELK_SP], 2	;@0A288
	jmp	@@20	;@0A28C
@@24:	mov	si, word ptr [bp+SELK_DS]	;@0A28E
	call	IS_CODE_SELECTOR	;@0A291
	jb	@@25	;@0A294
	mov	si, es	;@0A296
	call	IS_CODE_SELECTOR	;@0A298
	jb	@@25	;@0A29B
	mov	si, word ptr [bp+SELK_SS]	;@0A29D
	call	IS_CODE_SELECTOR	;@0A2A0
	jb	@@25	;@0A2A3
	jmp	@@26	;@0A2A5
@@25:	and	si, -4	;@0A2A8
	mov	word ptr [bp+SELK_ERROR], si	;@0A2AB
	jmp	@@1	;@0A2AE
@@26:	mov	cx, word ptr [bp+SELK_CS]	;@0A2B1
	mov	ds, cx	;@0A2B4
	mov	si, word ptr [bp+SELK_IP]	;@0A2B6
	mov	cx, word ptr [si]	;@0A2B9
	cmp	cl, 1Fh	;@0A2BB
	jne	@@27	;@0A2BE
	jmp	@@22	;@0A2C0
@@27:	cmp	cl, 7	;@0A2C2
	jne	@@28	;@0A2C5
	jmp	@@21	;@0A2C7
@@28:	jmp	@@3	;@0A2C9

; IS_CODE_SELECTOR: carry when the selector SI (RPL ignored) is a DPL 3 code segment (LAR; the
; descriptor's S, DPL and code bits; presence and readability not tested); AX the access word.
IS_CODE_SELECTOR:	mov	ax, si	;@0A2CC
	and	al, 0FCh	;@0A2CE
	lar	bx, ax	;@0A2D0
	je	@@2	;@0A2D3
@@1:	clc	;@0A2D5
	ret	;@0A2D6
@@2:	mov	ax, bx	;@0A2D7
	and	bh, 78h	;@0A2D9
	cmp	bh, 78h	;@0A2DC
	jne	@@1	;@0A2DF
	stc	;@0A2E1
	ret	;@0A2E2
	db	0Dh dup (0)	;@0A2E3
; INT21_8E_94_E0: INT 21h functions 8Eh, 94h, E0h (from INT21_TABLE and INT21_EXT_TABLE).
INT21_8E_94_E0	equ	$
	xor	cx, cx	;@0A2F0
	mov	al, 5	;@0A2F2
	call	GET_PACKET	;@0A2F4
	mov	word ptr es:[di+PK_REQUEST], 4	;@0A2F7
	mov	word ptr es:[di+PK_FUNCTION], 19h	;@0A2FD
	xor	al, al	;@0A303
	call	COPY_PATH_ARG	;@0A305
	call	SEND_AND_WAIT	;@0A308
	mov	bx, word ptr es:[di+PK_BX]	;@0A30B
	cmp	bx, 0	;@0A30F
	jne	@@3	;@0A312
	mov	ax, word ptr es:[di+PK_AX]	;@0A314
	mov	word ptr [bp+FR_AX], ax	;@0A318
	and	word ptr [bp+FR_FLAGS], -2	;@0A31B
	jmp	@@4	;@0A31F
@@3:	mov	word ptr [bp+FR_AX], bx	;@0A322
	or	word ptr [bp+FR_FLAGS], 1	;@0A325
@@4:	call	RELEASE_PACKET	;@0A329
	ret	;@0A32C
; INT21_8F_E1: INT 21h functions 8Fh, E1h (from INT21_TABLE and INT21_EXT_TABLE).
INT21_8F_E1	equ	$
	mov	bx, word ptr [bp+FR_BX]	;@0A32D
	mov	dx, word ptr [bp+FR_CX]	;@0A330
	cmp	bx, 0	;@0A333
	jne	@@5	;@0A336
	mov	al, 1	;@0A338
	jmp	@@6	;@0A33A
@@5:	mov	al, 5	;@0A33D
@@6:	xor	cx, cx	;@0A33F
	cmp	bx, dx	;@0A341
	jbe	@@7	;@0A343
	mov	cx, bx	;@0A345
	jmp	@@8	;@0A347
@@7:	mov	cx, dx	;@0A34A
@@8:	cmp	cx, 1000h	;@0A34C
	jbe	@@9	;@0A350
	mov	word ptr [bp+FR_AX], 1Ah	;@0A352
	or	word ptr [bp+FR_FLAGS], 1	;@0A357
	jmp	@@14	;@0A35B
@@9:	call	GET_PACKET	;@0A35E
	call	ATTACH_BUFFER	;@0A361
	mov	word ptr es:[di+PK_REQUEST], 19h	;@0A364
	mov	word ptr es:[di+PK_FUNCTION], 1	;@0A36A
	mov	ax, word ptr [bp+FR_AX]	;@0A370
	mov	word ptr es:[di+PK_AX], ax	;@0A373
	mov	ax, word ptr [bp+FR_BX]	;@0A377
	mov	word ptr es:[di+PK_BX], ax	;@0A37A
	mov	ax, word ptr [bp+FR_CX]	;@0A37E
	mov	word ptr es:[di+PK_CX], ax	;@0A381
	push	si	;@0A385
	push	di	;@0A386
	mov	di, si	;@0A387
	mov	si, word ptr [bp+FR_DX]	;@0A389
	call	COPY_BYTES	;@0A38C
	pop	di	;@0A38F
	pop	si	;@0A390
	call	SEND_AND_WAIT	;@0A391
	mov	cx, word ptr [bp+FR_BX]	;@0A394
	cmp	cx, 0	;@0A397
	jne	@@10	;@0A39A
	and	word ptr [bp+FR_FLAGS], -2	;@0A39C
	jmp	@@14	;@0A3A0
@@10:	mov	ax, word ptr es:[di+PK_AX]	;@0A3A3
	cmp	ax, 0	;@0A3A7
	je	@@11	;@0A3AA
	mov	word ptr [bp+FR_AX], ax	;@0A3AC
	or	word ptr [bp+FR_FLAGS], 1	;@0A3AF
	jmp	@@13	;@0A3B3
@@11:	mov	bx, word ptr es:[di+PK_BX]	;@0A3B6
	cmp	bx, cx	;@0A3BA
	jae	@@12	;@0A3BC
	mov	cx, bx	;@0A3BE
@@12:	mov	word ptr [bp+FR_BX], cx	;@0A3C0
	push	di	;@0A3C3
	mov	di, word ptr [bp+FR_DX]	;@0A3C4
	push	ds	;@0A3C7
	push	es	;@0A3C8
	pop	ds	;@0A3C9
	pop	es	;@0A3CA
	call	COPY_BYTES	;@0A3CB
	push	ds	;@0A3CE
	push	es	;@0A3CF
	pop	ds	;@0A3D0
	pop	es	;@0A3D1
	pop	di	;@0A3D2
	and	word ptr [bp+FR_FLAGS], -2	;@0A3D3
@@13:	call	RELEASE_PACKET	;@0A3D7
@@14:	ret	;@0A3DA
; INT21_E3: INT 21h function E3h (from INT21_EXT_TABLE).
INT21_E3	equ	$
	push	ds	;@0A3DB
	cmp	word ptr [bp+FR_BX], 0	;@0A3DC
	jne	@@15	;@0A3E0
	mov	al, 1	;@0A3E2
	jmp	@@16	;@0A3E4
@@15:	mov	al, 5	;@0A3E7
@@16:	call	GET_PACKET	;@0A3E9
	mov	ax, word ptr [bp+FR_AX]	;@0A3EC
	mov	word ptr es:[di+PK_AX], ax	;@0A3EF
	mov	ax, word ptr [bp+FR_BX]	;@0A3F3
	mov	word ptr es:[di+PK_BX], ax	;@0A3F6
	mov	cx, word ptr [bp+FR_BX]	;@0A3FA
	cmp	cx, 12h	;@0A3FD
	jbe	@@17	;@0A400
	mov	cx, 12h	;@0A402
@@17:	mov	word ptr [bp+FR_BX], cx	;@0A405
	call	ATTACH_BUFFER	;@0A408
	push	di	;@0A40B
	mov	di, si	;@0A40C
	mov	si, word ptr [bp+FR_DX]	;@0A40E
	cld	;@0A411
	mov	cx, 12h	;@0A412
	shr	cx, 1	;@0A415
	cld	;@0A417
@@18:	lodsw	;@0A418
	nop	;@0A419
	stosw	;@0A41A
	loop	@@18	;@0A41B
	pop	di	;@0A41D
	mov	word ptr es:[di+PK_REQUEST], 4	;@0A41E
	mov	word ptr es:[di+PK_FUNCTION], 18h	;@0A424
	call	SEND_AND_WAIT	;@0A42A
	mov	bx, word ptr [bp+FR_BX]	;@0A42D
	cmp	bx, 0	;@0A430
	jne	@@19	;@0A433
	jmp	@@22	;@0A435
@@19:	mov	al, byte ptr es:[di+PK_BUFFER]	;@0A438
	call	PACKET_DATA_AREA	;@0A43C
	push	di	;@0A43F
	mov	di, word ptr [bp+FR_DX]	;@0A440
	push	ds	;@0A443
	push	es	;@0A444
	pop	ds	;@0A445
	pop	es	;@0A446
	cld	;@0A447
	mov	cx, word ptr [bp+FR_BX]	;@0A448
	cmp	cx, 1	;@0A44B
	ja	@@20	;@0A44E
	mov	cx, 2	;@0A450
@@20:	shr	cx, 1	;@0A453
@@21:	lodsw	;@0A455
	stosw	;@0A456
	nop	;@0A457
	loop	@@21	;@0A458
	push	ds	;@0A45A
	push	es	;@0A45B
	pop	ds	;@0A45C
	pop	es	;@0A45D
	pop	di	;@0A45E
	call	RELEASE_PACKET	;@0A45F
@@22:	and	word ptr [bp+FR_FLAGS], -2	;@0A462
	pop	ds	;@0A466
	ret	;@0A467
; INT21_91: INT 21h function 91h (from INT21_TABLE).
INT21_91	equ	$
	push	ds	;@0A468
	push	es	;@0A469
	call	ALLOC_SELECTOR_PAIR	;@0A46A
	cmp	ax, 0	;@0A46D
	je	@@23	;@0A470
	or	word ptr [bp+FR_FLAGS], 1	;@0A472
	jmp	@@27	;@0A476
@@23:	mov	si, bx	;@0A479
	push	bx	;@0A47B
	xor	ax, ax	;@0A47C
	mov	bx, word ptr [bp+FR_CX]	;@0A47E
	cmp	bx, 0	;@0A481
	jne	@@24	;@0A484
	mov	ax, 1	;@0A486
@@24:	mov	cx, word ptr [bp+FR_FLAGS]	;@0A489
	call	ALLOC_DOS_BLOCK	;@0A48C
	cmp	ax, 0	;@0A48F
	jne	@@25	;@0A492
	mov	word ptr [bp+FR_AX], cx	;@0A494
	mov	word ptr [bp+FR_DX], bx	;@0A497
	and	word ptr [bp+FR_FLAGS], -2	;@0A49A
	jmp	@@26	;@0A49E
@@25:	pop	bx	;@0A4A1
	or	word ptr [bp+FR_FLAGS], 1	;@0A4A2
	jmp	@@27	;@0A4A6
@@26:	cld	;@0A4A9
	push	cx	;@0A4AA
	mov	cx, bx	;@0A4AB
	call	DESCRIPTOR_ADDRESS	;@0A4AD
	pop	cx	;@0A4B0
	mov	di, si	;@0A4B1
	add	di, 8	;@0A4B3
	push	ds	;@0A4B6
	pop	es	;@0A4B7
	mov	cx, 8	;@0A4B8
	rep movsb	;@0A4BB
	sub	si, 8	;@0A4BD
	sub	di, 8	;@0A4C0
	call	TASK_GDT_ALIAS	;@0A4C3
	push	es	;@0A4C6
	pop	ds	;@0A4C7
	mov	cx, 8	;@0A4C8
	rep movsb	;@0A4CB
	sub	si, 8	;@0A4CD
	sub	di, 8	;@0A4D0
	pop	ax	;@0A4D3
	mov	bx, ax	;@0A4D4
	add	bx, 1	;@0A4D6
	and	bx, 1FFFh	;@0A4D9
	and	word ptr es:[si+SG_LINK], 0E000h	;@0A4DD
	or	word ptr es:[si+SG_LINK], bx	;@0A4E3
	and	ax, 1FFFh	;@0A4E7
	and	word ptr es:[di+SG_LINK], 0E000h	;@0A4EA
	or	word ptr es:[di+SG_LINK], ax	;@0A4F0
	push	cx	;@0A4F4
	mov	cx, 1	;@0A4F5
	and	cx, 1	;@0A4F8
	ror	cx, 2	;@0A4FB
	and	word ptr es:[di+SG_LINK], 0BFFFh	;@0A4FE
	or	word ptr es:[di+SG_LINK], cx	;@0A504
	pop	cx	;@0A508
@@27:	pop	es	;@0A509
	pop	ds	;@0A50A
	ret	;@0A50B
; INT21_92_FREE_SEGMENT_DX: INT 21h function 92h: frees the selector in the caller's DX by
; putting DX in the frame's ES slot for INT21_49_FREE_SEGMENT. The original frame value is put
; back afterward. (It was named SEGMENT_TO_DESCRIPTOR_DX.)
INT21_92_FREE_SEGMENT_DX:	push	word ptr [bp+FR_ES]	;@0A50C
	mov	ax, word ptr [bp+FR_DX]	;@0A50F
	mov	word ptr [bp+FR_ES], ax	;@0A512
	call	INT21_49_FREE_SEGMENT	;@0A515
	pop	word ptr [bp+FR_ES]	;@0A518
	ret	;@0A51B
	db	0, 0, 0, 0	;@0A51C
BUGP_NUMBER	equ	6	; the message number BUGINF's caller pushed (above two return addresses)
; BUG_PRINT: prints BUG_MESSAGES' message for the number its caller's caller pushed (BP+6: one
; word, then two return addresses), 0 for a number above 3, by DOS function 9. Used only by
; BUGINF, BUGCHECK and BUGHALT, which nothing calls: the kernel's debugging calls, left in.
BUG_PRINT:	push	bp	;@0A520
	mov	bp, sp	;@0A521
	xchg	word ptr [bp+BUGP_NUMBER], bx	;@0A523
	push	ds	;@0A526
	push	dx	;@0A527
	cmp	bx, 3	;@0A528
	jbe	@@1	;@0A52B
	xor	bx, bx	;@0A52D
@@1:	shl	bx, 1	;@0A52F
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@0A531
	mov	dx, word ptr ds:[bx+BUG_MESSAGES]	;@0A536
	mov	ah, 9	;@0A53A
	call	DOS_INT21	;@0A53C
	pop	dx	;@0A53F
	pop	ds	;@0A540
	xchg	word ptr [bp+BUGP_NUMBER], bx	;@0A541
	pop	bp	;@0A544
	ret	;@0A545
; BUGINF, BUGCHECK, BUGHALT: the message for the pushed number printed (BUG_PRINT), the pushed
; word taken off; BUGCHECK also calls BUG_HOOK, BUGHALT BUG_HOOK and a breakpoint. Not called.
BUGINF:	call	BUG_PRINT	;@0A546
	ret	2	;@0A549
; BUGCHECK: (see BUGINF above).
BUGCHECK:	call	BUG_PRINT	;@0A54C
	call	BUG_HOOK	;@0A54F
	ret	2	;@0A552
; BUGHALT: (see BUGINF above).
BUGHALT:	call	BUG_PRINT	;@0A555
	call	BUG_HOOK	;@0A558
	int	3	;@0A55B
	ret	2	;@0A55C
; BUG_HOOK: an empty routine (a place for a debugger's breakpoint, inferred).
BUG_HOOK:	ret	;@0A55F
; INT21_00_4C_TERMINATE: INT 21h functions 00h, 4Ch (from INT21_TABLE).
INT21_00_4C_TERMINATE:	mov	word ptr es:[COMM_MAP_LOCK], 0	;@0A560
	call	NOP_ROUTINE	;@0A567
	str	bx	;@0A56A
	mov	cx, word ptr [bp+FR_AX]	;@0A56D
	xor	ch, ch	;@0A570
	call	TASK_DATA	;@0A572
	mov	dx, word ptr ds:[TASK_PARENT]	;@0A575
	mov	ax, word ptr es:[COMM_KERNEL_TSS]	;@0A579
	call	SELECT_TASK	;@0A57D
	call	TASK_STACK	;@0A580
	call	LOAD_TASK_LDT	;@0A583
	mov	ax, bx	;@0A586
	call	DESTROY_TASK	;@0A588
	mov	ax, dx	;@0A58B
	cmp	ax, 0	;@0A58D
	jne	@@1	;@0A590
	mov	word ptr es:[COMM_LOAD_ERROR], cx	;@0A592
	jmp	near ptr PROGRAM_ENDED	;@0A597
@@1:	call	TASK_DATA_OF	;@0A59A
	mov	word ptr ds:[TASK_EXIT_CODE], cx	;@0A59D
	jmp	near ptr JUMP_TO_TASK	;@0A5A1
; INT21_4D_GET_RETURN_CODE: INT 21h function 4Dh (from INT21_TABLE).
INT21_4D_GET_RETURN_CODE:	push	ds	;@0A5A4
	call	TASK_DATA	;@0A5A5
	mov	ax, word ptr ds:[TASK_EXIT_CODE]	;@0A5A8
	pop	ds	;@0A5AB
	mov	word ptr [bp+FR_AX], ax	;@0A5AC
	mov	word ptr [bp+FR_AX+2], 0	;@0A5AF
	ret	;@0A5B4
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@0A5B5
; INT21_4B_RUN_CHILD: the tail of INT21_4B_EXEC for program types 4, 5 and 6 (jumped to at
; 07E22, after IDENTIFY_PROGRAM; its pop ds ends that handler): the program file closed, the driver's real
; mode vectors put back while the child runs (UNHOOK_DRIVER_VECTORS, then HOOK_DRIVER_VECTORS), the
; task's failed-child bit cleared, memory compaction held off (SET_COMPACT_ALLOWED), the child run, and its result returned (AX, carry from
; TASK_FLAGS bit 2).
INT21_4B_RUN_CHILD:	mov	bx, word ptr es:[COMM_PROGRAM_HANDLE]	;@0A5C0
	mov	ah, 3Eh	;@0A5C5
	call	DOS_INT21	;@0A5C7
	call	UNHOOK_DRIVER_VECTORS	;@0A5CA
	call	TASK_DATA	;@0A5CD
	and	word ptr ds:[TASK_FLAGS], -5	;@0A5D0
	mov	ds, word ptr [bp+FR_ES]	;@0A5D5
	mov	bx, word ptr [bp+FR_BX]	;@0A5D8
	xor	al, al	;@0A5DB
	call	@@12	;@0A5DD
	push	es	;@0A5E0
	push	di	;@0A5E1
	mov	es, word ptr cs:SEL_COMM_AREA	;@0A5E2
	xor	di, di	;@0A5E7
	mov	di, 7Fh	;@0A5E9
	call	@@9	;@0A5EC
	pop	di	;@0A5EF
	pop	es	;@0A5F0
	mov	ax, 0	;@0A5F1
	call	SET_COMPACT_ALLOWED	;@0A5F4
	push	ax	;@0A5F7
	call	@@3	;@0A5F8
	pop	ax	;@0A5FB
	call	SET_COMPACT_ALLOWED	;@0A5FC
	call	TASK_DATA	;@0A5FF
	test	word ptr ds:[TASK_FLAGS], 4	;@0A602
	je	@@1	;@0A608
	or	word ptr [bp+FR_FLAGS], 1	;@0A60A
	jmp	@@2	;@0A60E
@@1:	and	word ptr [bp+FR_FLAGS], -2	;@0A611
@@2:	mov	word ptr [bp+FR_AX], ax	;@0A615
	pop	ds	;@0A618
	mov	es, word ptr cs:SEL_COMM_AREA	;@0A619
	ret	;@0A61E
@@3:	str	ax	;@0A61F
	call	CONTINUE_IN_KERNEL_TASK	;@0A622
	jb	@@4	;@0A625
	jmp	@@8	;@0A627
@@4:	push	cx	;@0A62A
	push	ax	;@0A62B
	mov	es, word ptr cs:SEL_COMM_AREA	;@0A62C
	mov	al, 1	;@0A631
	call	LOAD_PROGRAM	;@0A633
	cmp	al, 0	;@0A636
	je	@@5	;@0A638
	pop	cx	;@0A63A
	pop	ax	;@0A63B
	call	FREE_SEGMENT_PAGES	;@0A63C
	xor	bh, bh	;@0A63F
	mov	bl, byte ptr es:[COMM_LOAD_ERROR]	;@0A641
	mov	ax, cx	;@0A646
	call	TASK_DATA_OF	;@0A648
	mov	word ptr ds:[TASK_EXIT_CODE], bx	;@0A64B
	or	word ptr ds:[TASK_FLAGS], 4	;@0A64F
	jmp	@@7	;@0A654
@@5:	call	TASK_DATA	;@0A657
	pop	ax	;@0A65A
	mov	word ptr ds:[TASK_PARENT], ax	;@0A65B
	str	bx	;@0A65E
	mov	cx, ds	;@0A661
	mov	es, cx	;@0A663
	call	TASK_DATA_OF	;@0A665
	mov	cx, word ptr ds:[TASK_INHERITED_WORD]	;@0A668
	mov	word ptr es:[TASK_INHERITED_WORD], cx	;@0A66C
	pop	es	;@0A671
	xor	si, si	;@0A672
	call	COPY_TO_ENVIRONMENT	;@0A674
	push	ax	;@0A677
	push	bx	;@0A678
	mov	ax, es	;@0A679
	mov	es, word ptr cs:SEL_COMM_AREA	;@0A67B
	call	FREE_SEGMENT_PAGES	;@0A680
	pop	bx	;@0A683
	pop	ax	;@0A684
	call	TASK_DATA_OF	;@0A685
	mov	cx, word ptr ds:[T_AX]	;@0A688
	cmp	cl, 0FFh	;@0A68C
	jne	@@6	;@0A68F
	mov	word ptr ds:[T_AX], bx	;@0A691
	jmp	@@7	;@0A695
@@6:	xchg	ax, bx	;@0A698
@@7:	call	HOOK_DRIVER_VECTORS	;@0A699
	push	0	;@0A69C
	pop	ds	;@0A69E
	mov	cx, ax	;@0A69F
	mov	ax, word ptr es:[COMM_KERNEL_TSS]	;@0A6A1
	call	SELECT_TASK	;@0A6A5
	call	TASK_STACK	;@0A6A8
	mov	ax, cx	;@0A6AB
	jmp	JUMP_TO_TASK	;@0A6AD
@@8:	call	TASK_DATA	;@0A6B0
	mov	ax, word ptr ds:[TASK_EXIT_CODE]	;@0A6B3
	ret	;@0A6B6
@@9:	push	cx	;@0A6B7
	push	ax	;@0A6B8
	push	ds	;@0A6B9
	push	es	;@0A6BA
	push	di	;@0A6BB
	push	si	;@0A6BC
	mov	ax, word ptr [bp+FR_CS]	;@0A6BD
	call	SELECTOR_IS_32	;@0A6C0
	je	@@10	;@0A6C3
	mov	ax, word ptr [bx]	;@0A6C5
	mov	si, ax	;@0A6C7
	inc	bx	;@0A6C9
	inc	bx	;@0A6CA
	jmp	@@11	;@0A6CB
@@10:	xor	si, si	;@0A6CE
	mov	si, word ptr [bx]	;@0A6D0
@@11:	inc	bx	;@0A6D2
	inc	bx	;@0A6D3
	mov	ax, word ptr [bx]	;@0A6D4
	mov	ds, ax	;@0A6D6
	mov	bx, si	;@0A6D8
	mov	ax, word ptr [bx]	;@0A6DA
	xor	cx, cx	;@0A6DC
	mov	cl, al	;@0A6DE
	mov	word ptr es:[di], cx	;@0A6E0
	inc	di	;@0A6E3
	inc	di	;@0A6E4
	inc	si	;@0A6E5
	call	COPY_BYTES	;@0A6E6
	pop	si	;@0A6E9
	pop	di	;@0A6EA
	pop	es	;@0A6EB
	pop	ds	;@0A6EC
	pop	ax	;@0A6ED
	pop	cx	;@0A6EE
	ret	;@0A6EF
@@12:	push	ax	;@0A6F0
	push	dx	;@0A6F1
	push	ds	;@0A6F2
	push	si	;@0A6F3
	mov	dl, al	;@0A6F4
	mov	ax, word ptr [bp+FR_CS]	;@0A6F6
	call	SELECTOR_IS_32	;@0A6F9
	jne	@@13	;@0A6FC
	xor	si, si	;@0A6FE
	jmp	@@14	;@0A700
@@13:	mov	ax, word ptr [bx]	;@0A703
	mov	si, ax	;@0A705
	inc	bx	;@0A707
	inc	bx	;@0A708
	inc	bx	;@0A709
	inc	bx	;@0A70A
@@14:	mov	ax, word ptr [bx]	;@0A70B
	inc	bx	;@0A70D
	inc	bx	;@0A70E
	cmp	ax, 0	;@0A70F
	jne	@@15	;@0A712
	call	TASK_ENVIRONMENT	;@0A714
	jmp	@@16	;@0A717
@@15:	cmp	word ptr [bp+FR_KIND], 3	;@0A71A
	jne	@@16	;@0A71E
	call	ALLOC_TASK_SELECTOR	;@0A720
	mov	ax, cx	;@0A723
@@16:	push	bx	;@0A725
	push	ax	;@0A726
	mov	bx, si	;@0A727
	cmp	dl, 0	;@0A729
	jne	@@17	;@0A72C
	call	@@20	;@0A72E
	jmp	@@18	;@0A731
@@17:	call	@@25	;@0A734
@@18:	pop	ax	;@0A737
	pop	bx	;@0A738
	cmp	word ptr [bp+FR_KIND], 3	;@0A739
	jne	@@19	;@0A73D
	cmp	ax, 97h	;@0A73F
	je	@@19	;@0A742
	push	cx	;@0A744
	mov	cx, ax	;@0A745
	call	FREE_TASK_SELECTOR	;@0A747
	pop	cx	;@0A74A
@@19:	pop	si	;@0A74B
	pop	ds	;@0A74C
	pop	dx	;@0A74D
	pop	ax	;@0A74E
	ret	;@0A74F
@@20:	push	ds	;@0A750
	push	es	;@0A751
	push	dx	;@0A752
	push	si	;@0A753
	push	di	;@0A754
	push	bx	;@0A755
	mov	ds, ax	;@0A756
	mov	si, bx	;@0A758
	xor	cx, cx	;@0A75A
	cld	;@0A75C
@@21:	lodsb	;@0A75D
	nop	;@0A75E
	inc	cx	;@0A75F
	cmp	al, 0	;@0A760
	jne	@@21	;@0A762
	lodsb	;@0A764
	nop	;@0A765
	inc	cx	;@0A766
	cmp	al, 0	;@0A767
	jne	@@21	;@0A769
	mov	si, bx	;@0A76B
	xor	ax, ax	;@0A76D
	mov	bx, cx	;@0A76F
	push	cx	;@0A771
	mov	es, word ptr cs:SEL_COMM_AREA	;@0A772
	push	ax	;@0A777
	push	bx	;@0A778
	call	ALLOC_MAPPED	;@0A779
	cmp	ax, 0	;@0A77C
	je	@@23	;@0A77F
	pop	bx	;@0A781
	pop	ax	;@0A782
	pop	cx	;@0A783
	push	0	;@0A784
	push	33h	;@0A786
	call	SEND_TRACE	;@0A788
	add	sp, 4	;@0A78B
	call	TRACE_ENABLED	;@0A78E
	jb	@@22	;@0A791
	push	0	;@0A793
	push	53h	;@0A795
	call	SEND_TRACE	;@0A797
	add	sp, 4	;@0A79A
	jmp	ABORT_TO_KERNEL	;@0A79D
@@22:	int	3	;@0A7A0
	jmp	@@24	;@0A7A1
@@23:	pop	bx	;@0A7A4
	pop	ax	;@0A7A5
	mov	ax, cx	;@0A7A6
	mov	bx, dx	;@0A7A8
	pop	cx	;@0A7AA
	push	cx	;@0A7AB
	call	@@26	;@0A7AC
	mov	es, cx	;@0A7AF
	xor	cx, cx	;@0A7B1
	pop	cx	;@0A7B3
	xor	di, di	;@0A7B4
	call	COPY_BYTES	;@0A7B6
@@24:	mov	cx, es	;@0A7B9
	pop	bx	;@0A7BB
	pop	di	;@0A7BC
	pop	si	;@0A7BD
	pop	dx	;@0A7BE
	pop	es	;@0A7BF
	pop	ds	;@0A7C0
	ret	;@0A7C1
@@25:	push	ds	;@0A7C2
	push	si	;@0A7C3
	push	ax	;@0A7C4
	push	bx	;@0A7C5
	push	dx	;@0A7C6
	push	bx	;@0A7C7
	push	cx	;@0A7C8
	mov	cx, ax	;@0A7C9
	call	DESCRIPTOR_ADDRESS	;@0A7CB
	pop	cx	;@0A7CE
	mov	bx, word ptr [si+D_BASE_LO]	;@0A7CF
	mov	al, byte ptr [si+D_BASE_MID]	;@0A7D2
	mov	ah, byte ptr [si+D_BASE_HI]	;@0A7D5
	pop	dx	;@0A7D8
	pop	cx	;@0A7D9
	add	bx, dx	;@0A7DA
	adc	ax, cx	;@0A7DC
	mov	cx, 0FFFFh	;@0A7DE
	call	@@26	;@0A7E1
	pop	dx	;@0A7E4
	pop	bx	;@0A7E5
	pop	ax	;@0A7E6
	pop	si	;@0A7E7
	pop	ds	;@0A7E8
	ret	;@0A7E9
@@26:	push	ds	;@0A7EA
	push	si	;@0A7EB
	push	cx	;@0A7EC
	push	ax	;@0A7ED
	push	bx	;@0A7EE
	mov	cx, 1	;@0A7EF
	call	FIND_FREE_GDT	;@0A7F2
	jae	@@28	;@0A7F5
	push	0	;@0A7F7
	push	0Ch	;@0A7F9
	call	SEND_TRACE	;@0A7FB
	add	sp, 4	;@0A7FE
	call	TRACE_ENABLED	;@0A801
	jb	@@27	;@0A804
	push	0	;@0A806
	push	53h	;@0A808
	call	SEND_TRACE	;@0A80A
	add	sp, 4	;@0A80D
	jmp	ABORT_TO_KERNEL	;@0A810
@@27:	int	3	;@0A813
@@28:	mov	cx, ax	;@0A814
	push	cx	;@0A816
	mov	cx, cx	;@0A817
	call	DESCRIPTOR_ADDRESS	;@0A819
	pop	cx	;@0A81C
	mov	byte ptr [si+D_LIMIT_HI], 0	;@0A81D
	mov	byte ptr [si+D_ACCESS], 92h	;@0A821
	pop	bx	;@0A825
	pop	ax	;@0A826
	mov	word ptr [si+D_BASE_LO], bx	;@0A827
	mov	byte ptr [si+D_BASE_MID], al	;@0A82A
	mov	byte ptr [si+D_BASE_HI], ah	;@0A82D
	xor	ax, ax	;@0A830
	pop	bx	;@0A832
	call	SET_DESCRIPTOR_LIMIT	;@0A833
	pop	si	;@0A836
	pop	ds	;@0A837
	ret	;@0A838
	db	7 dup (0)	;@0A839

; EXCEPTION_TABLE_INIT: the handler table EXCEPTION_HANDLERS (1950h, 16 entries) cleared, and entry
; 0 set to A3h:EXCEPTION_DEFAULT_IRET (the iret at 0A86D: A3h addresses KCODE, at image 2840h) owned by the current
; (kernel) task. Called once, by KERNEL_MAIN_LOOP.
EXCEPTION_TABLE_INIT:	push	es	;@0A840
	push	di	;@0A841
	push	cx	;@0A842
	push	ax	;@0A843
	mov	es, word ptr cs:SEL_KERNEL_DATA	;@0A844
	mov	cx, 80h	;@0A849
	xor	ax, ax	;@0A84C
	mov	di, offset EXCEPTION_HANDLERS	;@0A84E
	cld	;@0A851
	rep stosb	;@0A852
	mov	word ptr es:[EXCEPTION_HANDLERS+4], 0A3h	;@0A854
	mov	word ptr es:[EXCEPTION_HANDLERS], offset EXCEPTION_DEFAULT_IRET	;@0A85B
	str	word ptr es:[EXCEPTION_HANDLERS+6]	;@0A862
	pop	ax	;@0A868
	pop	cx	;@0A869
	pop	di	;@0A86A
	pop	es	;@0A86B
	ret	;@0A86C
EXCEPTION_DEFAULT_IRET	equ	$
	iret	;@0A86D
; INT21_E2: INT 21h function E2h (from INT21_EXT_TABLE).
INT21_E2	equ	$
	mov	dx, word ptr [bp+FR_DX]	;@0A86E
	clc	;@0A871
	jae	@@1	;@0A872
	mov	word ptr [bp+FR_AX], 0Dh	;@0A874
	or	word ptr [bp+FR_FLAGS], 1	;@0A879
	ret	;@0A87D
@@1:	mov	cx, ds	;@0A87E
	call	@@4	;@0A880
	mov	word ptr [bp+FR_AX], ax	;@0A883
	jae	@@2	;@0A886
	or	word ptr [bp+FR_FLAGS], 1	;@0A888
	jmp	@@3	;@0A88C
@@2:	and	word ptr [bp+FR_FLAGS], -2	;@0A88F
@@3:	ret	;@0A893
@@4:	push	ds	;@0A894
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@0A895
	xor	bx, bx	;@0A89A
@@5:	cmp	word ptr ds:[bx+EXCEPTION_HANDLERS+4], 0	;@0A89C
	je	@@6	;@0A8A1
	add	bx, 8	;@0A8A3
	cmp	bx, 80h	;@0A8A6
	jl	@@5	;@0A8AA
	mov	ax, 4	;@0A8AC
	stc	;@0A8AF
	jmp	@@7	;@0A8B0
@@6:	mov	word ptr ds:[bx+EXCEPTION_HANDLERS], dx	;@0A8B3
	mov	word ptr ds:[bx+EXCEPTION_HANDLERS+4], cx	;@0A8B7
	str	word ptr ds:[bx+EXCEPTION_HANDLERS+6]	;@0A8BB
	or	bx, 3	;@0A8C0
	mov	ax, bx	;@0A8C3
	clc	;@0A8C5
@@7:	pop	ds	;@0A8C6
	ret	;@0A8C7
; INT21_EE: INT 21h function EEh (from INT21_EXT_TABLE).
INT21_EE	equ	$
	push	ds	;@0A8C8
	mov	bx, word ptr [bp+FR_AX]	;@0A8C9
	xor	bh, bh	;@0A8CC
	cmp	bx, 0	;@0A8CE
	jne	@@8	;@0A8D1
	str	ax	;@0A8D3
	call	CLEAR_EXCEPTION_OWNER	;@0A8D6
	jmp	@@13	;@0A8D9
@@8:	test	bx, 3	;@0A8DC
	jne	@@9	;@0A8E0
	jmp	@@12	;@0A8E2
@@9:	xor	bx, 3	;@0A8E5
	cmp	bx, 80h	;@0A8E8
	jle	@@10	;@0A8EC
	jmp	@@12	;@0A8EE
@@10:	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@0A8F1
	str	ax	;@0A8F6
	cmp	word ptr ds:[bx+EXCEPTION_HANDLERS+6], ax	;@0A8F9
	je	@@11	;@0A8FD
	jmp	@@12	;@0A8FF
@@11:	xor	ax, ax	;@0A902
	mov	word ptr ds:[bx+EXCEPTION_HANDLERS+4], ax	;@0A904
	jmp	@@13	;@0A908
@@12:	or	word ptr [bp+FR_FLAGS], 1	;@0A90B
	jmp	@@14	;@0A90F
@@13:	and	word ptr [bp+FR_FLAGS], -2	;@0A912
@@14:	pop	ds	;@0A916
	ret	;@0A917

; CLEAR_EXCEPTION_OWNER: the handlers of entries 1 to 15 owned by the task AX removed (selector word
; 0); entry 0 is kept. A bug: the owner is compared in ES (the communication area), not in the
; table's DS (0A923), and DESTROY_TASK calls it with AX 0, not the dying task.
CLEAR_EXCEPTION_OWNER:	push	ds	;@0A918
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@0A919
	mov	bx, 8	;@0A91E
	xor	cx, cx	;@0A921
@@1:	cmp	ax, word ptr es:[bx+EXCEPTION_HANDLERS+6]	;@0A923
	jne	@@2	;@0A928
	mov	word ptr ds:[bx+EXCEPTION_HANDLERS+4], cx	;@0A92A
@@2:	add	bx, 8	;@0A92E
	cmp	bx, 80h	;@0A931
	jl	@@1	;@0A935
	pop	ds	;@0A937
	ret	;@0A938
; INT21_E6: INT 21h function E6h (from INT21_EXT_TABLE).
INT21_E6	equ	$
	push	ds	;@0A939
	mov	bx, word ptr [bp+FR_AX]	;@0A93A
	xor	bh, bh	;@0A93D
	test	bx, 3	;@0A93F
	jne	@@4	;@0A943
@@3:	mov	word ptr [bp+FR_AX], 0Dh	;@0A945
	or	word ptr [bp+FR_FLAGS], 1	;@0A94A
	jmp	@@5	;@0A94E
@@4:	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@0A951
	cmp	word ptr ds:[bx+EXCEPTION_HANDLERS+4], 0	;@0A956
	je	@@3	;@0A95B
	xor	bx, 3	;@0A95D
	mov	al, 5	;@0A960
	call	GET_PACKET	;@0A962
	call	FRAME_TO_PACKET	;@0A965
	mov	ax, word ptr [bp+FR_SI]	;@0A968
	mov	word ptr es:[di+PK_SI], ax	;@0A96B
	mov	ax, word ptr [bp+FR_DI]	;@0A96F
	mov	word ptr es:[di+PK_DI], ax	;@0A972
	mov	ax, word ptr ds:[bx+EXCEPTION_HANDLERS+6]	;@0A976
	mov	dx, word ptr ds:[bx+EXCEPTION_HANDLERS]	;@0A97A
	mov	bx, word ptr ds:[bx+EXCEPTION_HANDLERS+4]	;@0A97E
	mov	cx, 0FFh	;@0A982
	call	CALL_TASK_HANDLER	;@0A985
	call	PACKET_TO_FRAME	;@0A988
	mov	ax, word ptr es:[di+PK_SI]	;@0A98B
	mov	word ptr [bp+FR_SI], ax	;@0A98F
	mov	ax, word ptr es:[di+PK_DI]	;@0A992
	mov	word ptr [bp+FR_DI], ax	;@0A996
	call	RELEASE_PACKET	;@0A999
	and	word ptr [bp+FR_FLAGS], -2	;@0A99C
@@5:	pop	ds	;@0A9A0
	ret	;@0A9A1
; BASE_REQ_22_CALL_HANDLER: base request 22h (from the driver's MOUSE_EVENT_HANDLER and
; CALL_PM_CALLBACK): the handler whose handle (index*8 or 3, from INT21_E2 or MOUSE_SET_EVENT_HANDLER)
; is in PK_FUNCTION called in its owner task (CALL_TASK_HANDLER, CX FFh, registers from the packet);
; nothing for a handle with RPL 0, for a free entry (selector 0), or for entry 0 still at its
; default A3h selector. (It was named REQUEST_10_SWITCH_TASK.)
BASE_REQ_22_CALL_HANDLER	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	bx, word ptr es:[di+PK_FUNCTION]	;@0A9A2
	test	bx, 3	;@0A9A6
	jne	@@6	;@0A9AA
	ret	;@0A9AC
@@6:	xor	bx, 3	;@0A9AD
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@0A9B0
	mov	ax, word ptr ds:[bx+EXCEPTION_HANDLERS+6]	;@0A9B5
	mov	dx, word ptr ds:[bx+EXCEPTION_HANDLERS]	;@0A9B9
	mov	cx, 0FFh	;@0A9BD
	cmp	bx, 0	;@0A9C0
	jne	@@7	;@0A9C3
	cmp	word ptr ds:[bx+EXCEPTION_HANDLERS+4], 0A3h	;@0A9C5
	jne	@@7	;@0A9CB
	ret	;@0A9CD
@@7:	mov	bx, word ptr ds:[bx+EXCEPTION_HANDLERS+4]	;@0A9CE
	cmp	bx, 0	;@0A9D2
	je	@@8	;@0A9D5
	call	CALL_TASK_HANDLER	;@0A9D7
@@8:	ret	;@0A9DA

; SWITCH_STATE: CALL_TASK_HANDLER's saved state.
SWITCH_STATE	dw	0	; +0: CX, the interrupt number (23h, 24h are tested)	;@0A9DB
SWITCH_FROM_TASK	dw	0	; +2: the task switching (str)
SWITCH_TARGET_TASK	dw	0	; +4: AX, the TSS selector of the task switched to
SWITCH_HANDLER_SEL	dw	0	; +6: BX, the selector of the handler to run there
	dw	0
SWITCH_HANDLER_OFS	dw	0	; +0Ah: DX, its offset
	dw	5 dup (0)
SWITCH_SAVED_DI	dw	0	; +16h: DI

STT_STATE	equ	2	; CALL_TASK_HANDLER's return path (BP = SP at 0ABA0): SWITCH_STATE as pushed at 0AAE5, above SWITCH_SAVED_DI
STT_RETURN_OFS	equ	14h	; at 0AC7C, below the pusha frame, ES and DS: the routine's near return address, replaced by CALLBACK_EXIT (8321h)
STT_RETURN_SEG	equ	16h	; the word above it, replaced by A3h (inferred: so that a far return goes to A3h:CALLBACK_EXIT; the routine itself returns near)

; CALL_TASK_HANDLER: the handler BX:DX called in the task AX (switched to through TASK_ENTRY_SAVE
; and back, if it is not the current task), CX the interrupt number or kind: 23h (INT 23h:
; registers from and back to the task's REG_FRAME; a handler returning far with carry set ends the
; task through A3h:CALLBACK_EXIT, the mov ax,4C00h/int 21h at 0AB61), 24h (the REG_FRAME also given as a
; TASK_FRAME), FFh or another number (registers from and back to the packet DI, PK_FUNCTION then 0;
; DELIVER_INT_TO_TASK passes the interrupt number). The handler is entered by an iret with an IRET
; frame to A3h:TASK_HANDLER_RETURN (0AB5B: A3h addresses KCODE, at image 2840h) below it. (It was named
; SWITCH_TO_TASK.)
CALL_TASK_HANDLER:	str	si	;@0A9F3
	cmp	si, ax	;@0A9F6
	jne	@@1	;@0A9F8
	jmp	@@2	;@0A9FA
@@1:	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@0A9FD
	mov	word ptr ds:[SWITCH_TARGET_TASK], ax	;@0AA02
	call	TASK_ENTRY_SAVE	;@0AA05
	call	SELECT_TASK	;@0AA08
	call	TASK_STACK	;@0AA0B
	call	LOAD_TASK_LDT	;@0AA0E
	push	si	;@0AA11
	mov	ax, word ptr cs:SWITCH_TARGET_TASK	;@0AA12
	call	CALL_TASK_HANDLER	;@0AA16
	pop	ax	;@0AA19
	call	SELECT_TASK	;@0AA1A
	call	TASK_STACK	;@0AA1D
	call	LOAD_TASK_LDT	;@0AA20
	call	TASK_ENTRY_RETURN	;@0AA23
	ret	;@0AA26
@@2:	cmp	cx, 23h	;@0AA27
	je	@@3	;@0AA2A
	and	word ptr es:[di+PK_REG_FLAGS], 200h	;@0AA2C
@@3:	pusha	;@0AA32
	push	ds	;@0AA33
	push	es	;@0AA34
	mov	es, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@0AA35
	mov	word ptr es:[SWITCH_TARGET_TASK], ax	;@0AA3A
	mov	word ptr es:[SWITCH_HANDLER_SEL], bx	;@0AA3E
	mov	word ptr es:[SWITCH_STATE], cx	;@0AA43
	mov	word ptr es:[SWITCH_HANDLER_OFS], dx	;@0AA48
	str	word ptr es:[SWITCH_FROM_TASK]	;@0AA4D
	mov	word ptr es:[SWITCH_SAVED_DI], di	;@0AA53
	mov	ax, word ptr cs:SWITCH_TARGET_TASK	;@0AA58
	call	TASK_DATA	;@0AA5C
	call	TASK_OUTER_STACK	;@0AA5F
	push	bx	;@0AA62
	and	dx, 0FDFFh	;@0AA63
	cmp	word ptr cs:SWITCH_STATE, 24h	;@0AA67
	je	@@4	;@0AA6D
	jmp	@@5	;@0AA6F
@@4:	push	ds	;@0AA72
	call	TASK_DATA	;@0AA73
	mov	si, word ptr ds:[TASK_CALL_FRAME]	;@0AA76
	pop	ds	;@0AA7A
	mov	ax, word ptr ss:[si+FR_IFLAGS]	;@0AA7B
	mov	word ptr [bx+TF_FLAGS-size TASK_FRAME], ax	;@0AA7F
	mov	ax, word ptr ss:[si+FR_CS]	;@0AA82
	mov	word ptr [bx+TF_CS-size TASK_FRAME], ax	;@0AA86
	mov	ax, word ptr ss:[si+FR_IP]	;@0AA89
	mov	word ptr [bx+TF_IP-size TASK_FRAME], ax	;@0AA8D
	mov	ax, word ptr ss:[si+FR_ES]	;@0AA90
	mov	word ptr [bx+TF_ES-size TASK_FRAME], ax	;@0AA94
	mov	word ptr [bx+TF_ZERO-size TASK_FRAME], 0	;@0AA97
	mov	ax, word ptr ss:[si+FR_BP]	;@0AA9C
	mov	word ptr [bx+TF_BP-size TASK_FRAME], ax	;@0AAA0
	mov	ax, word ptr ss:[si+FR_DI]	;@0AAA3
	mov	word ptr [bx+TF_DI-size TASK_FRAME], ax	;@0AAA7
	mov	ax, word ptr ss:[si+FR_SI]	;@0AAAA
	mov	word ptr [bx+TF_SI-size TASK_FRAME], ax	;@0AAAE
	mov	ax, word ptr ss:[si+FR_DX]	;@0AAB1
	mov	word ptr [bx+TF_DX-size TASK_FRAME], ax	;@0AAB5
	mov	ax, word ptr ss:[si+FR_CX]	;@0AAB8
	mov	word ptr [bx+TF_CX-size TASK_FRAME], ax	;@0AABC
	mov	ax, word ptr ss:[si+FR_BX]	;@0AABF
	mov	word ptr [bx+TF_BX-size TASK_FRAME], ax	;@0AAC3
	mov	ax, word ptr ss:[si+FR_AX]	;@0AAC6
	mov	word ptr [bx+TF_AX-size TASK_FRAME], ax	;@0AACA
	sub	bx, size TASK_FRAME	;@0AACD
	push	si	;@0AAD0
	push	bx	;@0AAD1
	push	ds	;@0AAD2
@@5:	mov	word ptr [bx-2], dx	; an IRET frame below the TASK_FRAME (or at the outer SP): the flags, CS A3h, IP TASK_HANDLER_RETURN	;@0AAD3
	mov	word ptr [bx-4], 0A3h	;@0AAD6
	mov	word ptr [bx-6], offset TASK_HANDLER_RETURN	;@0AADB
	sub	bx, 6	;@0AAE0
	mov	ax, ds	;@0AAE3
	push	word ptr cs:SWITCH_STATE	;@0AAE5
	push	word ptr cs:SWITCH_SAVED_DI	;@0AAEA
	call	TASK_ENTRY_SAVE	;@0AAEF
	mov	es, word ptr cs:SEL_COMM_AREA	;@0AAF2
	mov	di, word ptr cs:SWITCH_SAVED_DI	;@0AAF7
	push	ax	;@0AAFC
	push	bx	;@0AAFD
	cmp	word ptr cs:SWITCH_STATE, 23h	;@0AAFE
	je	@@6	;@0AB04
	or	dx, word ptr es:[di+PK_REG_FLAGS]	;@0AB06
@@6:	push	dx	;@0AB0A
	push	word ptr cs:SWITCH_HANDLER_SEL	;@0AB0B
	push	word ptr cs:SWITCH_HANDLER_OFS	;@0AB10
	cmp	word ptr cs:SWITCH_STATE, 23h	;@0AB15
	jne	@@7	;@0AB1B
	jmp	@@9	;@0AB1D
@@7:	mov	ax, es	;@0AB20
	mov	ds, ax	;@0AB22
	mov	ax, word ptr [di+PK_AX]	;@0AB24
	mov	bx, word ptr [di+PK_BX]	;@0AB27
	mov	cx, word ptr [di+PK_CX]	;@0AB2A
	mov	dx, word ptr [di+PK_DX]	;@0AB2D
	mov	si, word ptr [di+PK_SI]	;@0AB30
	mov	bp, word ptr [di+PK_BP]	; PK_BP: the BP the driver stored for its request 5 (M2 03080)	;@0AB33
	mov	di, word ptr [di+PK_DI]	;@0AB36
@@8:	iret	;@0AB39
@@9:	call	TASK_DATA	;@0AB3A
	mov	bp, word ptr ds:[TASK_CALL_FRAME]	;@0AB3D
	mov	ax, word ptr [bp+FR_AX]	;@0AB41
	mov	bx, word ptr [bp+FR_BX]	;@0AB44
	mov	cx, word ptr [bp+FR_CX]	;@0AB47
	mov	dx, word ptr [bp+FR_DX]	;@0AB4A
	mov	si, word ptr [bp+FR_SI]	;@0AB4D
	mov	di, word ptr [bp+FR_DI]	;@0AB50
	mov	es, word ptr [bp+FR_ES]	;@0AB53
	mov	ds, word ptr [bp+FR_DS]	;@0AB56
	jmp	@@8	;@0AB59
TASK_HANDLER_RETURN	equ	$	; a handler called by CALL_TASK_HANDLER returns here (its IRET frame)
	pushf	;@0AB5B
	call	far ptr CALLBACK_GATE	;@0AB5C
CALLBACK_EXIT	equ	$	; ends the task (the far return frame STT_RETURN_SEG:STT_RETURN_OFS)
	mov	ax, 4C00h	;@0AB61
	int	21h	;@0AB64
CALLBACK_RETURN	equ	$	; the call gate CALLBACK_GATE's target
	push	ds	;@0AB66
	push	ax	;@0AB67
	push	bx	;@0AB68
	call	TASK_DATA	;@0AB69
	mov	bx, word ptr ds:[T_SP0]	;@0AB6C
	cmp	byte ptr ds:[TASK_SPECIAL], 0	;@0AB70
	je	@@10	;@0AB75
	mov	ax, word ptr ss:[bx+R0_SP-8]	; with TASK_SPECIAL the frame is 8 bytes lower (meaning not known)	;@0AB77
	mov	word ptr ds:[TASK_SAVED_SP], ax	;@0AB7B
	mov	ax, word ptr ss:[bx+R0_FLAGS-8]	;@0AB7E
	mov	word ptr ds:[TASK_SAVED_FLAGS], ax	;@0AB82
	jmp	@@11	;@0AB85
@@10:	mov	ax, word ptr ss:[bx+R0_SP]	;@0AB88
	mov	word ptr ds:[TASK_SAVED_SP], ax	;@0AB8C
	mov	ax, word ptr ss:[bx+R0_FLAGS]	;@0AB8F
	mov	word ptr ds:[TASK_SAVED_FLAGS], ax	;@0AB93
@@11:	pop	bx	;@0AB96
	pop	ax	;@0AB97
	pop	ds	;@0AB98
	mov	bp, ds	;@0AB99
	call	TASK_ENTRY_RETURN	;@0AB9B
	mov	ds, bp	;@0AB9E
	mov	bp, sp	;@0ABA0
	cmp	word ptr [bp+STT_STATE], 23h	;@0ABA2
	jne	@@12	;@0ABA6
	push	ds	;@0ABA8
	call	TASK_DATA	;@0ABA9
	mov	bp, word ptr ds:[TASK_CALL_FRAME]	;@0ABAC
	pop	ds	;@0ABB0
	mov	word ptr [bp+FR_AX], ax	;@0ABB1
	mov	word ptr [bp+FR_BX], bx	;@0ABB4
	mov	word ptr [bp+FR_CX], cx	;@0ABB7
	mov	word ptr [bp+FR_DX], dx	;@0ABBA
	mov	word ptr [bp+FR_SI], si	;@0ABBD
	mov	word ptr [bp+FR_DI], di	;@0ABC0
	mov	word ptr [bp+FR_ES], es	;@0ABC3
	mov	word ptr [bp+FR_DS], ds	;@0ABC6
	mov	es, word ptr cs:SEL_COMM_AREA	;@0ABC9
	pop	bp	;@0ABCE
	jmp	@@13	;@0ABCF
@@12:	mov	es, word ptr cs:SEL_COMM_AREA	;@0ABD2
	pop	bp	; SWITCH_SAVED_DI: the packet	;@0ABD7
	mov	word ptr es:[bp+PK_AX], ax	;@0ABD8
	mov	word ptr es:[bp+PK_BX], bx	;@0ABDC
	mov	word ptr es:[bp+PK_CX], cx	;@0ABE0
	mov	word ptr es:[bp+PK_DX], dx	;@0ABE4
	mov	word ptr es:[bp+PK_SI], si	;@0ABE8
	mov	word ptr es:[bp+PK_DI], di	;@0ABEC
	mov	di, bp	;@0ABF0
	mov	word ptr es:[di+PK_FUNCTION], 0	;@0ABF2
@@13:	pop	cx	;@0ABF8
	cmp	cx, 24h	;@0ABF9
	je	@@14	;@0ABFC
	jmp	@@15	;@0ABFE
@@14:	pop	ds	;@0AC01
	pop	bx	;@0AC02
	pop	si	;@0AC03
	mov	ax, word ptr [bx+TF_AX]	;@0AC04
	mov	word ptr ss:[si+FR_AX], ax	;@0AC06
	mov	ax, word ptr [bx+TF_BX]	;@0AC0A
	mov	word ptr ss:[si+FR_BX], ax	;@0AC0D
	mov	ax, word ptr [bx+TF_CX]	;@0AC11
	mov	word ptr ss:[si+FR_CX], ax	;@0AC14
	mov	ax, word ptr [bx+TF_DX]	;@0AC18
	mov	word ptr ss:[si+FR_DX], ax	;@0AC1B
	mov	ax, word ptr [bx+TF_SI]	;@0AC1F
	mov	word ptr ss:[si+FR_SI], ax	;@0AC22
	mov	ax, word ptr [bx+TF_DI]	;@0AC26
	mov	word ptr ss:[si+FR_DI], ax	;@0AC29
	mov	ax, word ptr [bx+TF_BP]	;@0AC2D
	mov	word ptr ss:[si+FR_BP], ax	;@0AC30
	mov	ax, word ptr [bx+TF_ES]	;@0AC34
	mov	word ptr ss:[si+FR_ES], ax	;@0AC37
	mov	ax, word ptr [bx+TF_IP]	;@0AC3B
	mov	word ptr ss:[si+FR_IP], ax	;@0AC3E
	mov	ax, word ptr [bx+TF_CS]	;@0AC42
	mov	word ptr ss:[si+FR_CS], ax	;@0AC45
	mov	ax, word ptr [bx+TF_FLAGS]	;@0AC49
	mov	word ptr ss:[si+FR_IFLAGS], ax	;@0AC4C
	pop	dx	;@0AC50
	jmp	@@18	;@0AC51
@@15:	pop	dx	;@0AC54
	sub	dx, 2	;@0AC55
	cmp	cx, 23h	;@0AC58
	je	@@16	;@0AC5B
	jmp	@@18	;@0AC5D
@@16:	call	TASK_DATA	;@0AC60
	cmp	dx, word ptr ds:[TASK_SAVED_SP]	;@0AC63
	jne	@@17	;@0AC67
	jmp	@@18	;@0AC69
@@17:	test	word ptr ds:[TASK_SAVED_FLAGS], 1	;@0AC6C
	je	@@18	;@0AC72
	mov	ax, 0A3h	;@0AC74
	xor	bx, bx	;@0AC77
	mov	bx, offset CALLBACK_EXIT	;@0AC79
	mov	bp, sp	;@0AC7C
	mov	word ptr [bp+STT_RETURN_OFS], bx	;@0AC7E
	mov	word ptr [bp+STT_RETURN_SEG], ax	;@0AC81
@@18:	pop	es	;@0AC84
	pop	ds	;@0AC85
	popa	;@0AC86
	ret	;@0AC87
	db	0, 0, 0, 0, 0, 0, 0, 0	;@0AC88
; IOCTL_FUNCTION_TABLE: INT 21h function 44h's handler for each subfunction (AL), jumped to
; from INT21_FUNC_44_IOCTL.
IOCTL_FUNCTION_TABLE	dw	offset IOCTL_SIMPLE_SUBFUNC	;@0AC90
	dw	offset IOCTL_SIMPLE_SUBFUNC	;@0AC92
	dw	offset IOCTL_READ_CONTROL_DATA	;@0AC94
	dw	offset IOCTL_WRITE_CONTROL_DATA	;@0AC96
	dw	offset IOCTL_READ_CONTROL_DATA	;@0AC98
	dw	offset IOCTL_WRITE_CONTROL_DATA	;@0AC9A
	dw	offset IOCTL_SIMPLE_SUBFUNC	;@0AC9C
	dw	offset IOCTL_SIMPLE_SUBFUNC	;@0AC9E
	dw	offset IOCTL_SIMPLE_SUBFUNC	;@0ACA0
	dw	offset IOCTL_SIMPLE_SUBFUNC	;@0ACA2
	dw	offset IOCTL_SIMPLE_SUBFUNC	;@0ACA4
	dw	offset IOCTL_SIMPLE_SUBFUNC	;@0ACA6
; INT21_FUNC_44_IOCTL: INT 21h function 44h (IOCTL) dispatcher. Jumps through a table by the
; subfunction in AL for subfunctions 00h to 0Bh. Larger subfunctions return AX = 1 with carry
; set.
INT21_FUNC_44_IOCTL:	mov	bx, word ptr [bp+FR_AX]	;@0ACA8
	xor	bh, bh	;@0ACAB
	shl	bx, 1	;@0ACAD
	cmp	bx, 18h	;@0ACAF
	jge	@@1	;@0ACB2
	jmp	word ptr cs:[bx+IOCTL_FUNCTION_TABLE]	;@0ACB4
@@1:	mov	ax, 1	;@0ACB9
	mov	word ptr [bp+FR_AX], ax	;@0ACBC
	mov	ax, word ptr [bp+FR_FLAGS]	;@0ACBF
	or	ax, 1	;@0ACC2
	mov	word ptr [bp+FR_FLAGS], ax	;@0ACC5
	ret	;@0ACC8
; IOCTL_SIMPLE_SUBFUNC: INT 21h AH=44h handler for the IOCTL subfunctions that need no buffer
; translation. For AX=4407h with BX=4000h it returns AL=0FFh (ready) with CF clear. Every other
; call is passed straight to DOS.
IOCTL_SIMPLE_SUBFUNC:	mov	ax, word ptr [bp+FR_AX]	;@0ACC9
	cmp	word ptr [bp+FR_AX], 4407h	;@0ACCC
	jne	@@1	;@0ACD1
	cmp	word ptr [bp+FR_BX], 4000h	;@0ACD3
	jne	@@1	;@0ACD8
	and	word ptr [bp+FR_FLAGS], -2	;@0ACDA
	mov	word ptr [bp+FR_AX], 44FFh	;@0ACDE
	ret	;@0ACE3
@@1:	call	PASS_TO_DOS	;@0ACE4
	ret	;@0ACE7
; IOCTL_READ_CONTROL_DATA: INT 21h AH 44h, AL 2 and 4: reads CX control bytes from a device. For
; CX up to 1000h it passes the call to the base (request 4, kind 9) and copies the returned data
; to the caller's DS:DX; larger counts go to IOCTL_DATA_TOO_LONG.
IOCTL_READ_CONTROL_DATA:	mov	cx, word ptr [bp+FR_CX]	;@0ACE8
	cmp	cx, 1000h	;@0ACEB
	jbe	@@1	;@0ACEF
	jmp	near ptr IOCTL_DATA_TOO_LONG	;@0ACF1
@@1:	mov	al, 5	;@0ACF4
	call	GET_PACKET	;@0ACF6
	call	ATTACH_BUFFER	;@0ACF9
	call	FRAME_TO_PACKET	;@0ACFC
	mov	word ptr es:[di+PK_REQUEST], 4	;@0ACFF
	mov	word ptr es:[di+PK_FUNCTION], 9	;@0AD05
	call	SEND_AND_WAIT	;@0AD0B
	call	PACKET_TO_FRAME	;@0AD0E
	test	word ptr [bp+FR_FLAGS], 1	;@0AD11
	jne	@@2	;@0AD16
	push	ds	;@0AD18
	push	es	;@0AD19
	push	di	;@0AD1A
	mov	al, byte ptr es:[di+PK_BUFFER]	;@0AD1B
	call	PACKET_DATA_AREA	;@0AD1F
	xor	cx, cx	;@0AD22
	mov	cx, word ptr [bp+FR_CX]	;@0AD24
	mov	di, word ptr [bp+FR_DX]	;@0AD27
	push	ds	;@0AD2A
	push	es	;@0AD2B
	pop	ds	;@0AD2C
	pop	es	;@0AD2D
	call	COPY_BYTES	;@0AD2E
	pop	di	;@0AD31
	pop	es	;@0AD32
	pop	ds	;@0AD33
@@2:	call	RELEASE_PACKET	;@0AD34
	ret	;@0AD37
; IOCTL_WRITE_CONTROL_DATA: INT 21h AH=44h subfunctions 3 and 5: copies CX bytes from DS:DX into
; a packet and passes the call to DOS (request 4, kind 9), then copies the registers back. More
; than 1000h bytes is traced as an error.
IOCTL_WRITE_CONTROL_DATA:	mov	cx, word ptr [bp+FR_CX]	;@0AD38
	cmp	cx, 1000h	;@0AD3B
	jbe	@@1	;@0AD3F
	jmp	IOCTL_DATA_TOO_LONG	;@0AD41
@@1:	mov	al, 5	;@0AD44
	call	GET_PACKET	;@0AD46
	call	ATTACH_BUFFER	;@0AD49
	call	FRAME_TO_PACKET	;@0AD4C
	push	es	;@0AD4F
	push	di	;@0AD50
	mov	al, byte ptr es:[di+PK_BUFFER]	;@0AD51
	call	PACKET_DATA_AREA	;@0AD55
	mov	di, si	;@0AD58
	mov	si, word ptr [bp+FR_DX]	;@0AD5A
	call	COPY_BYTES	;@0AD5D
	pop	di	;@0AD60
	pop	es	;@0AD61
	mov	word ptr es:[di+PK_REQUEST], 4	;@0AD62
	mov	word ptr es:[di+PK_FUNCTION], 9	;@0AD68
	call	SEND_AND_WAIT	;@0AD6E
	call	PACKET_TO_FRAME	;@0AD71
	call	RELEASE_PACKET	;@0AD74
	ret	;@0AD77
; IOCTL_DATA_TOO_LONG: the tail IOCTL_READ_CONTROL_DATA and IOCTL_WRITE_CONTROL_DATA jump to for
; more than 1000h bytes: trace 3Bh, then INT 3 if tracing is on (TRACE_ENABLED), else
; trace 53h and ABORT_TO_KERNEL.
IOCTL_DATA_TOO_LONG:	push	0	;@0AD78
	push	3Bh	;@0AD7A
	call	SEND_TRACE	;@0AD7C
	add	sp, 4	;@0AD7F
	call	TRACE_ENABLED	;@0AD82
	jb	@@1	;@0AD85
	push	0	;@0AD87
	push	53h	;@0AD89
	call	SEND_TRACE	;@0AD8B
	add	sp, 4	;@0AD8E
	jmp	near ptr ABORT_TO_KERNEL	;@0AD91
@@1:	int	3	;@0AD94
	ret	;@0AD95
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@0AD96
; INT12_MEMORY_SIZE: Handles INT 12h. Returns in AX the task's memory size in kilobytes, taken
; from the 32 bit byte count at offset 178h of the task data.
INT12_MEMORY_SIZE:	push	bx	;@0ADA0
	push	cx	;@0ADA1
	push	ds	;@0ADA2
	call	TASK_DATA	;@0ADA3
	mov	bx, word ptr ds:[TASK_MEMORY_TOP]	;@0ADA6
	mov	ax, word ptr ds:[TASK_MEMORY_TOP+2]	;@0ADAA
	push	cx	;@0ADAD
	mov	cl, 0Ah	;@0ADAE
	call	SHR_32_B	;@0ADB0
	pop	cx	;@0ADB3
	mov	ax, bx	;@0ADB4
	pop	ds	;@0ADB6
	pop	cx	;@0ADB7
	pop	bx	;@0ADB8
	iret	;@0ADB9
; INT16_KEYBOARD_HANDLER: INT 16h: the caller's AX, BX, CX, DX and flags sent to the base as request
; 12h (the driver's REQUEST_12 issues INT 16h), the answer's registers and low flags byte returned.
; Then the common return check: when the returned flags' IOPL is not 3 and the caller's CS is not
; ring 0, 'S' with the CS and 'O' with the IP are traced and INT 3 breaks.
INT16_KEYBOARD_HANDLER:	push	di	;@0ADBA
	push	bx	;@0ADBB
	push	es	;@0ADBC
	push	bp	;@0ADBD
	mov	bp, sp	;@0ADBE
	mov	es, word ptr cs:SEL_COMM_AREA	;@0ADC0
	push	ax	;@0ADC5
	mov	al, 5	;@0ADC6
	call	GET_PACKET	;@0ADC8
	mov	word ptr es:[di+PK_REQUEST], 12h	;@0ADCB
	xor	bh, bh	;@0ADD1
	mov	word ptr es:[di+PK_FUNCTION], bx	;@0ADD3
	pop	word ptr es:[di+PK_AX]	;@0ADD7
	mov	word ptr es:[di+PK_CX], cx	;@0ADDB
	mov	word ptr es:[di+PK_DX], dx	;@0ADDF
	mov	bx, word ptr [bp+BF_BX]	;@0ADE3
	mov	word ptr es:[di+PK_BX], bx	;@0ADE6
	mov	bx, word ptr [bp+BF_FLAGS]	;@0ADEA
	mov	word ptr es:[di+PK_REG_FLAGS], bx	;@0ADED
	call	SEND_AND_WAIT	;@0ADF1
	mov	bl, byte ptr es:[di+PK_REG_FLAGS]	;@0ADF4
	mov	byte ptr [bp+BF_FLAGS], bl	;@0ADF8
	mov	bx, word ptr es:[di+PK_BX]	;@0ADFB
	mov	word ptr [bp+BF_BX], bx	;@0ADFF
	mov	ax, word ptr es:[di+PK_AX]	;@0AE02
	mov	cx, word ptr es:[di+PK_CX]	;@0AE06
	mov	dx, word ptr es:[di+PK_DX]	;@0AE0A
	call	RELEASE_PACKET	;@0AE0E
	pop	bp	;@0AE11
	pop	es	;@0AE12
	pop	bx	;@0AE13
	pop	di	;@0AE14
	push	bp	;@0AE15
	mov	bp, sp	;@0AE16
	push	ax	;@0AE18
	mov	ax, word ptr [bp+IRET_FLAGS]	;@0AE19
	and	ax, 7000h	;@0AE1C
	cmp	ax, 3000h	;@0AE1F
	je	@@1	;@0AE22
	mov	ax, word ptr [bp+IRET_CS]	;@0AE24
	test	ax, 3	;@0AE27
	je	@@1	;@0AE2A
	push	cx	;@0AE2C
	mov	cx, ax	;@0AE2D
	push	ax	;@0AE2F
	mov	al, 53h	;@0AE30
	mov	ah, 1	;@0AE32
	call	TRACE_CHAR	;@0AE34
	pop	ax	;@0AE37
	mov	cx, word ptr [bp+IRET_IP]	;@0AE38
	push	ax	;@0AE3B
	mov	al, 4Fh	;@0AE3C
	mov	ah, 1	;@0AE3E
	call	TRACE_CHAR	;@0AE40
	pop	ax	;@0AE43
	pop	cx	;@0AE44
	pop	ax	;@0AE45
	pop	bp	;@0AE46
	int	3	;@0AE47
@@1:	pop	ax	;@0AE48
	pop	bp	;@0AE49
	iret	;@0AE4A
; INT17_PRINTER_HANDLER: Interrupt 17h (BIOS printer) handler. Passes the call to the real mode
; interrupt through REFLECT_INTERRUPT with BL set to 17h, so the results come back in the registers.
INT17_PRINTER_HANDLER:	push	di	;@0AE4B
	push	bx	;@0AE4C
	push	es	;@0AE4D
	push	bp	;@0AE4E
	mov	bp, sp	;@0AE4F
	mov	bl, 17h	;@0AE51
	call	REFLECT_INTERRUPT	;@0AE53
	pop	bp	;@0AE56
	pop	es	;@0AE57
	pop	bx	;@0AE58
	pop	di	;@0AE59
	iret	;@0AE5A
; INT11_EQUIPMENT_HANDLER: INT 11h, the BIOS equipment list: reflected to real mode
; (REFLECT_INTERRUPT, BL 11h), the result in AX; then the return check of INT16_KEYBOARD_HANDLER
; (IOPL not 3 and a caller below ring 0: 'S', 'O' traced, INT 3).
INT11_EQUIPMENT_HANDLER:	push	di	;@0AE5B
	push	bx	;@0AE5C
	push	es	;@0AE5D
	push	bp	;@0AE5E
	mov	bp, sp	;@0AE5F
	mov	bl, 11h	;@0AE61
	call	REFLECT_INTERRUPT	;@0AE63
	pop	bp	;@0AE66
	pop	es	;@0AE67
	pop	bx	;@0AE68
	pop	di	;@0AE69
	push	bp	;@0AE6A
	mov	bp, sp	;@0AE6B
	push	ax	;@0AE6D
	mov	ax, word ptr [bp+IRET_FLAGS]	;@0AE6E
	and	ax, 7000h	;@0AE71
	cmp	ax, 3000h	;@0AE74
	je	@@1	;@0AE77
	mov	ax, word ptr [bp+IRET_CS]	;@0AE79
	test	ax, 3	;@0AE7C
	je	@@1	;@0AE7F
	push	cx	;@0AE81
	mov	cx, ax	;@0AE82
	push	ax	;@0AE84
	mov	al, 53h	;@0AE85
	mov	ah, 1	;@0AE87
	call	TRACE_CHAR	;@0AE89
	pop	ax	;@0AE8C
	mov	cx, word ptr [bp+IRET_IP]	;@0AE8D
	push	ax	;@0AE90
	mov	al, 4Fh	;@0AE91
	mov	ah, 1	;@0AE93
	call	TRACE_CHAR	;@0AE95
	pop	ax	;@0AE98
	pop	cx	;@0AE99
	pop	ax	;@0AE9A
	pop	bp	;@0AE9B
	int	3	;@0AE9C
@@1:	pop	ax	;@0AE9D
	pop	bp	;@0AE9E
	iret	;@0AE9F
; INT14_SERIAL_HANDLER: IDT handler for interrupt 14h, the serial port BIOS. Reflects the call
; to real mode through a register packet and returns the results in the registers.
INT14_SERIAL_HANDLER:	push	di	;@0AEA0
	push	bx	;@0AEA1
	push	es	;@0AEA2
	push	bp	;@0AEA3
	mov	bp, sp	;@0AEA4
	mov	bl, 14h	;@0AEA6
	call	REFLECT_INTERRUPT	;@0AEA8
	pop	bp	;@0AEAB
	pop	es	;@0AEAC
	pop	bx	;@0AEAD
	pop	di	;@0AEAE
	iret	;@0AEAF
; INT2A_REFLECT_HANDLER: Protected mode handler for INT 2Ah. It passes the interrupt to the base
; with BL=2Ah through REFLECT_INTERRUPT (request 0Dh), copies the returned registers back, and returns with
; iret.
INT2A_REFLECT_HANDLER:	push	di	;@0AEB0
	push	bx	;@0AEB1
	push	es	;@0AEB2
	push	bp	;@0AEB3
	mov	bp, sp	;@0AEB4
	mov	bl, 2Ah	;@0AEB6
	call	REFLECT_INTERRUPT	;@0AEB8
	pop	bp	;@0AEBB
	pop	es	;@0AEBC
	pop	bx	;@0AEBD
	pop	di	;@0AEBE
	iret	;@0AEBF
; INT1A_HANDLER: Protected mode INT 1Ah handler. Reflects the call to the real mode BIOS time
; services through REFLECT_INTERRUPT (request 0Dh) with the caller's registers and returns their results.
INT1A_HANDLER:	push	di	;@0AEC0
	push	bx	;@0AEC1
	push	es	;@0AEC2
	push	bp	;@0AEC3
	mov	bp, sp	;@0AEC4
	mov	bl, 1Ah	;@0AEC6
	call	REFLECT_INTERRUPT	;@0AEC8
	pop	bp	;@0AECB
	pop	es	;@0AECC
	pop	bx	;@0AECD
	pop	di	;@0AECE
	iret	;@0AECF
; PORT_IO_INT_HANDLER: an interrupt handler whose gate is in KD_SPARE_GATES, not in the IDT: port
; and interrupt flag access through the base (request 0Fh, the driver's PORT_IO_PACKET_SERVICE)
; with AX, DX and the caller's BX. AH 0 reads port DX into the caller's BX, AH 1 writes BX to port
; DX (AL 0 a byte, else a word), AH 2 disables interrupts and AH 3 enables them. It waits for the
; answer in every case. Only AH 0 gives a result back (BX); the IF value the base returns for AH 2
; is not read. For AH not 0 the packet is taken with flags 1, so WAIT_ANSWER frees it. (It was
; named INTERRUPT_PACKET_0F_HANDLER.)
PORT_IO_INT_HANDLER:	push	di	;@0AED0
	push	bx	;@0AED1
	push	es	;@0AED2
	push	bp	;@0AED3
	mov	bp, sp	;@0AED4
	push	di	;@0AED6
	mov	es, word ptr cs:SEL_COMM_AREA	;@0AED7
	push	ax	;@0AEDC
	cmp	ah, 0	;@0AEDD
	jne	@@1	;@0AEE0
	mov	al, 5	;@0AEE2
	jmp	@@2	;@0AEE4
@@1:	mov	al, 1	;@0AEE7
@@2:	call	GET_PACKET	;@0AEE9
	pop	ax	;@0AEEC
	mov	word ptr es:[di+PK_REQUEST], 0Fh	;@0AEED
	mov	word ptr es:[di+PK_AX], ax	;@0AEF3
	mov	word ptr es:[di+PK_DX], dx	;@0AEF7
	mov	bx, word ptr [bp+BF_BX]	;@0AEFB
	mov	word ptr es:[di+PK_BX], bx	;@0AEFE
	call	SEND_AND_WAIT	;@0AF02
	cmp	ah, 0	;@0AF05
	jne	@@3	;@0AF08
	mov	bx, word ptr es:[di+PK_BX]	;@0AF0A
	mov	word ptr [bp+BF_BX], bx	;@0AF0E
	call	RELEASE_PACKET	;@0AF11
@@3:	pop	di	;@0AF14
	pop	bp	;@0AF15
	pop	es	;@0AF16
	pop	bx	;@0AF17
	pop	di	;@0AF18
	iret	;@0AF19
; MOUSE_FUNCTION_TABLE: INT33_MOUSE_HANDLER's handler for each mouse function below 18h.
MOUSE_FUNCTION_TABLE	dw	offset REFLECT_INTERRUPT	;@0AF1A
	dw	offset REFLECT_INT_NO_RESULT	;@0AF1C
	dw	offset REFLECT_INT_NO_RESULT	;@0AF1E
	dw	offset REFLECT_INTERRUPT	;@0AF20
	dw	offset REFLECT_INT_NO_RESULT	;@0AF22
	dw	offset REFLECT_INTERRUPT	;@0AF24
	dw	offset REFLECT_INTERRUPT	;@0AF26
	dw	offset REFLECT_INT_NO_RESULT	;@0AF28
	dw	offset REFLECT_INT_NO_RESULT	;@0AF2A
	dw	offset MOUSE_SET_GRAPHICS_CURSOR	;@0AF2C
	dw	offset REFLECT_INT_NO_RESULT	;@0AF2E
	dw	offset REFLECT_INTERRUPT	;@0AF30
	dw	offset MOUSE_SET_EVENT_HANDLER	;@0AF32
	dw	offset REFLECT_INT_NO_RESULT	;@0AF34
	dw	offset REFLECT_INT_NO_RESULT	;@0AF36
	dw	offset REFLECT_INT_NO_RESULT	;@0AF38
	dw	offset MOUSE_FN10_COND_OFF	;@0AF3A
	dw	offset MOUSE_FUNC_11_IGNORED	;@0AF3C
	dw	offset INT33_SET_LARGE_CURSOR	;@0AF3E
	dw	offset REFLECT_INT_NO_RESULT	;@0AF40
	dw	offset MOUSE_SET_EVENT_HANDLER	;@0AF42
	dw	offset REFLECT_INTERRUPT	;@0AF44
	dw	offset MOUSE_SAVE_RESTORE_STATE	;@0AF46
	dw	offset MOUSE_SAVE_RESTORE_STATE	;@0AF48
; INT33_MOUSE_HANDLER: Handles INT 33h, the mouse calls (BX = 33h, the interrupt number for
; REFLECT_INTERRUPT). Function 42h is reflected as it is, and 50h and 52h go to
; MOUSE_SAVE_RESTORE_STATE. Functions below 18h are dispatched through MOUSE_FUNCTION_TABLE, and
; higher ones are ignored.
INT33_MOUSE_HANDLER:	push	di	;@0AF4A
	push	bx	;@0AF4B
	push	es	;@0AF4C
	push	bp	;@0AF4D
	mov	bp, sp	;@0AF4E
	mov	bx, 33h	;@0AF50
	cmp	ax, 42h	;@0AF53
	jne	@@1	;@0AF56
	call	REFLECT_INTERRUPT	;@0AF58
	jmp	@@4	;@0AF5B
@@1:	cmp	ax, 50h	;@0AF5E
	jne	@@2	;@0AF61
	call	MOUSE_SAVE_RESTORE_STATE	;@0AF63
	jmp	@@4	;@0AF66
@@2:	cmp	ax, 52h	;@0AF69
	jne	@@3	;@0AF6C
	call	MOUSE_SAVE_RESTORE_STATE	;@0AF6E
	jmp	@@4	;@0AF71
@@3:	mov	di, ax	;@0AF74
	shl	di, 1	;@0AF76
	cmp	di, 30h	;@0AF78
	jae	@@4	;@0AF7B
	call	word ptr cs:[di+MOUSE_FUNCTION_TABLE]	;@0AF7D
@@4:	pop	bp	;@0AF82
	pop	es	;@0AF83
	pop	bx	;@0AF84
	pop	di	;@0AF85
	iret	;@0AF86
; MOUSE_SET_GRAPHICS_CURSOR: INT 33h function 9: sends the 40h-byte cursor masks at the caller's
; ES:DX to the base (request 21h function 1) with AX, BX and DX. The packet is taken with flags 1,
; so WAIT_ANSWER frees it. The vertical hot spot in CX does not get through: MOUSE_CALL_WITH_BUFFER
; puts the byte count, 40h, in its place (a bug).
MOUSE_SET_GRAPHICS_CURSOR:	mov	es, word ptr cs:SEL_COMM_AREA	;@0AF87
	push	ds	;@0AF8C
	push	di	;@0AF8D
	push	ax	;@0AF8E
	mov	al, 1	;@0AF8F
	call	GET_PACKET	;@0AF91
	pop	ax	;@0AF94
	mov	bx, 40h	;@0AF95
	call	MOUSE_CALL_WITH_BUFFER	;@0AF98
	pop	di	;@0AF9B
	pop	ds	;@0AF9C
	ret	;@0AF9D
; INT33_SET_LARGE_CURSOR: Mouse INT 33h function 12h (set large graphics cursor). Takes the bitmap
; size as the caller's BH times CH times 2, sends the call with that buffer through
; MOUSE_CALL_WITH_BUFFER, and returns the answer's AX. CL and CH do not get through: the byte count
; replaces CX (see MOUSE_CALL_WITH_BUFFER).
INT33_SET_LARGE_CURSOR:	mov	es, word ptr cs:SEL_COMM_AREA	;@0AF9E
	push	ds	;@0AFA3
	push	di	;@0AFA4
	push	ax	;@0AFA5
	mov	ax, word ptr [bp+BF_BX]	;@0AFA6
	shr	ax, 8	;@0AFA9
	mul	ch	;@0AFAC
	mov	bx, ax	;@0AFAE
	shl	bx, 1	;@0AFB0
	pop	ax	;@0AFB2
	push	ax	;@0AFB3
	mov	al, 5	;@0AFB4
	call	GET_PACKET	;@0AFB6
	pop	ax	;@0AFB9
	call	MOUSE_CALL_WITH_BUFFER	;@0AFBA
	mov	ax, word ptr es:[di+PK_AX]	;@0AFBD
	call	RELEASE_PACKET	;@0AFC1
	pop	di	;@0AFC4
	pop	ds	;@0AFC5
	ret	;@0AFC6
; MOUSE_CALL_WITH_BUFFER: Sends mouse request 21h function 1 (the driver's MOUSE_CALL_BUFFER_IN)
; using the packet at ES:DI, with AX, DX and the caller's BX and flags. It copies BX bytes from the
; caller's ES:DX into an attached buffer and waits for the answer. PK_CX is the byte count, which
; the driver also loads as CX for the INT 33h, so the caller's CX is lost (a bug, at 0AFDC). BX
; comes back as the caller's ES. It is used for the cursor shape functions, and it ends on
; MOUSE_FUNC_11_IGNORED's ret.
MOUSE_CALL_WITH_BUFFER:	push	cx	;@0AFC7
	mov	word ptr es:[di+PK_REQUEST], 21h	;@0AFC8
	mov	word ptr es:[di+PK_FUNCTION], 1	;@0AFCE
	call	FILL_INT_PACKET_REGS	;@0AFD4
	mov	cx, bx	;@0AFD7
	call	MOUSE_COPY_ES_DX_BUFFER	;@0AFD9
	mov	word ptr es:[di+PK_CX], cx	;@0AFDC
	call	SEND_AND_WAIT	;@0AFE0
	call	MOUSE_AFTER_SEND_STUB	;@0AFE3
	pop	cx	;@0AFE6
; MOUSE_FUNC_11_IGNORED: Entry 11h of the INT 33h mouse function table. Does nothing and
; returns.
MOUSE_FUNC_11_IGNORED:	ret	;@0AFE7
; MOUSE_FN10_COND_OFF: INT 33h function 10h (conditional hide region). It sends request 21h
; subfunction 3 to the base with the caller's AX, BX, CX, DX, SI and DI, so the base can define
; the screen region.
MOUSE_FN10_COND_OFF:	push	di	;@0AFE8
	mov	es, word ptr cs:SEL_COMM_AREA	;@0AFE9
	push	ax	;@0AFEE
	mov	al, 1	;@0AFEF
	call	GET_PACKET	;@0AFF1
	mov	word ptr es:[di+PK_REQUEST], 21h	;@0AFF4
	mov	word ptr es:[di+PK_FUNCTION], 3	;@0AFFA
	pop	ax	;@0B000
	call	FILL_INT_PACKET_REGS	;@0B001
	mov	word ptr es:[di+PK_SI], si	;@0B004
	mov	bx, word ptr [bp+BF_DI]	;@0B008
	mov	word ptr es:[di+PK_DI], bx	;@0B00B
	call	SEND_AND_WAIT	;@0B00F
	pop	di	;@0B012
	ret	;@0B013
; MOUSE_SET_EVENT_HANDLER: INT 33h functions 0Ch and 14h: the caller's event handler ES:DX with mask
; CX. The handler is kept in EXCEPTION_HANDLERS entry 0 with the current task, and the previous
; selector is returned in ES (for 0Ch too). The routine sets TASK_FLAGS bit 1 so that DESTROY_TASK
; removes the real-mode handler, and sends request 21h function 0 with DX = 3 (the handle of entry
; 0, which the base's request 22h gives back on each event) and BX = the caller's ES minus A3h (0,
; the kernel's default handler, makes the driver restore the mouse driver's own). AX, BX, CX, DX and
; the flags come back from the answer, so DX is the real-mode handler's offset, not the previous
; offset (a bug: the old offset loaded at 0B036 is lost when DX is set to 3 at 0B065).
MOUSE_SET_EVENT_HANDLER:	push	ds	;@0B014
	push	di	;@0B015
	push	ax	;@0B016
	push	dx	;@0B017
	mov	es, word ptr cs:SEL_KERNEL_DATA	;@0B018
	mov	ax, word ptr [bp+BF_ES]	;@0B01D
	mov	bx, ax	;@0B020
	sub	bx, 0A3h	;@0B022
	mov	word ptr [bp+BF_BX], bx	;@0B026
	mov	bx, word ptr es:[EXCEPTION_HANDLERS+4]	;@0B029
	mov	word ptr es:[EXCEPTION_HANDLERS+4], ax	;@0B02E
	mov	word ptr [bp+BF_ES], bx	;@0B032
	pop	bx	;@0B035
	mov	dx, word ptr es:[EXCEPTION_HANDLERS]	;@0B036
	mov	word ptr es:[EXCEPTION_HANDLERS], bx	;@0B03B
	str	word ptr es:[EXCEPTION_HANDLERS+6]	;@0B040
	call	TASK_DATA	;@0B046
	or	word ptr ds:[TASK_FLAGS], 2	;@0B049
	mov	es, word ptr cs:SEL_COMM_AREA	;@0B04E
	mov	al, 5	;@0B053
	call	GET_PACKET	;@0B055
	mov	word ptr es:[di+PK_REQUEST], 21h	;@0B058
	mov	word ptr es:[di+PK_FUNCTION], 0	;@0B05E
	pop	ax	;@0B064
	mov	dx, 3	;@0B065
	call	FILL_INT_PACKET_REGS	;@0B068
	call	SEND_AND_WAIT	;@0B06B
	call	REFLECT_RESULT_TO_REGS	;@0B06E
	call	RELEASE_PACKET	;@0B071
	pop	di	;@0B074
	pop	ds	;@0B075
	ret	;@0B076
; MOUSE_SAVE_RESTORE_STATE: INT 33h functions 16h and 17h (and 50h and 52h, from
; INT33_MOUSE_HANDLER), save and restore the mouse driver state. It asks the real driver for the
; state size (function 15h), whose BX is left in the caller's frame BX. It then sends request 21h
; function 4 (the driver's MOUSE_CALL_PACKET_BUFFER) with that many bytes of the caller's ES:DX
; copied in, and copies them back out.
MOUSE_SAVE_RESTORE_STATE:	push	ds	;@0B077
	push	di	;@0B078
	pusha	;@0B079
	mov	ax, 15h	;@0B07A
	call	REFLECT_INTERRUPT	;@0B07D
	popa	;@0B080
	mov	es, word ptr cs:SEL_COMM_AREA	;@0B081
	push	ax	;@0B086
	mov	al, 5	;@0B087
	call	GET_PACKET	;@0B089
	mov	word ptr es:[di+PK_REQUEST], 21h	;@0B08C
	mov	word ptr es:[di+PK_FUNCTION], 4	;@0B092
	pop	ax	;@0B098
	call	FILL_INT_PACKET_REGS	;@0B099
	mov	cx, word ptr [bp+BF_BX]	;@0B09C
	call	MOUSE_COPY_ES_DX_BUFFER	;@0B09F
	call	SEND_AND_WAIT	;@0B0A2
	call	MOUSE_COPY_STATE_OUT	;@0B0A5
	call	REFLECT_RESULT_TO_REGS	;@0B0A8
	call	RELEASE_PACKET	;@0B0AB
	pop	di	;@0B0AE
	pop	ds	;@0B0AF
	ret	;@0B0B0

; REMOVE_TASK_MOUSE_HANDLER: if the task (DS its block, ES the communication area) set a mouse
; event handler (TASK_FLAGS bit 1, set by MOUSE_SET_EVENT_HANDLER), sends request 21h function 2,
; which has the driver give the mouse driver an empty handler (MOUSE_REMOVE_HANDLER), and clears
; the bit. Called by DESTROY_TASK. (It was named FLUSH_PENDING_REQUEST.)
REMOVE_TASK_MOUSE_HANDLER:	mov	ax, word ptr ds:[TASK_FLAGS]	;@0B0B1
	test	ax, 2	;@0B0B4
	jne	@@1	;@0B0B7
	ret	;@0B0B9
@@1:	mov	al, 1	;@0B0BA
	call	GET_PACKET	;@0B0BC
	mov	word ptr es:[di+PK_REQUEST], 21h	;@0B0BF
	mov	word ptr es:[di+PK_FUNCTION], 2	;@0B0C5
	call	SEND_AND_WAIT	;@0B0CB
	and	word ptr ds:[TASK_FLAGS], -3	;@0B0CE
	ret	;@0B0D3
; INT1C_TIMER_TICK: Handles INT 1Ch, the user timer tick. Clears the flag byte at 39F0h in the
; kernel code and reflects the tick to real mode with REFLECT_IRQ for vector slot 70h.
INT1C_TIMER_TICK	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	di	;@0B0D4
	push	bx	;@0B0D5
	push	es	;@0B0D6
	push	bp	;@0B0D7
	mov	bp, sp	;@0B0D8
	mov	es, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@0B0DA
	mov	byte ptr es:[TIMER_TICK_FLAG], 0	;@0B0DF
	mov	bx, 70h	;@0B0E5
	jmp	@@2	;@0B0E8
@@2:	call	REFLECT_IRQ	;@0B0EB
	pop	bp	;@0B0EE
	pop	es	;@0B0EF
	pop	bx	;@0B0F0
	pop	di	;@0B0F1
	iret	;@0B0F2
; REFLECT_INTERRUPT: Reflects interrupt BL to real mode as request 0Dh with the caller's AX, BX,
; CX, DX and flags, waits, and copies the returned registers and flags back to the frame.
REFLECT_INTERRUPT	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	es, word ptr cs:SEL_COMM_AREA	;@0B0F3
	push	ax	;@0B0F8
	mov	al, 5	;@0B0F9
	call	GET_PACKET	;@0B0FB
	mov	word ptr es:[di+PK_REQUEST], 0Dh	;@0B0FE
	xor	bh, bh	;@0B104
	mov	word ptr es:[di+PK_FUNCTION], bx	;@0B106
	pop	ax	;@0B10A
	call	@@3	;@0B10B
	call	SEND_AND_WAIT	;@0B10E
	call	@@4	;@0B111
	call	RELEASE_PACKET	;@0B114
	ret	;@0B117
; REFLECT_INT_NO_RESULT: Reflects interrupt BL to real mode as request 0Eh with AX, CX, DX and the
; caller's BX and flags, and waits for the answer without reading any result (the packet, taken
; with flags 1, is freed by WAIT_ANSWER).
REFLECT_INT_NO_RESULT	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	es, word ptr cs:SEL_COMM_AREA	;@0B118
	push	ax	;@0B11D
	mov	al, 1	;@0B11E
	call	GET_PACKET	;@0B120
	mov	word ptr es:[di+PK_REQUEST], 0Eh	;@0B123
	xor	bh, bh	;@0B129
	mov	word ptr es:[di+PK_FUNCTION], bx	;@0B12B
	pop	ax	;@0B12F
	call	@@3	;@0B130
	call	SEND_AND_WAIT	;@0B133
	ret	;@0B136
; FILL_INT_PACKET_REGS: Stores AX, CX and DX in the packet at ES:DI (+0Ah, +0Eh, +10h). Also
; stores the caller's BX from [bp+4] at +0Ch and the caller's flags from [bp+0Ch] at +16h.
FILL_INT_PACKET_REGS	equ	$	; (an equate: a label would end the routine's @@ scope)
@@3:	push	bx	;@0B137
	mov	word ptr es:[di+PK_AX], ax	;@0B138
	mov	word ptr es:[di+PK_CX], cx	;@0B13C
	mov	word ptr es:[di+PK_DX], dx	;@0B140
	mov	bx, word ptr [bp+BF_BX]	;@0B144
	mov	word ptr es:[di+PK_BX], bx	;@0B147
	mov	bx, word ptr [bp+BF_FLAGS]	;@0B14B
	mov	word ptr es:[di+PK_REG_FLAGS], bx	;@0B14E
	pop	bx	;@0B152
	ret	;@0B153
; REFLECT_RESULT_TO_REGS: After a reflected BIOS call, copies the answer packet at ES:DI back to
; the caller. Puts the flags byte into [bp+0Ch] and BX into [bp+4], and returns AX, CX and DX
; from the packet.
REFLECT_RESULT_TO_REGS	equ	$	; (an equate: a label would end the routine's @@ scope)
@@4:	push	bx	;@0B154
	mov	bl, byte ptr es:[di+PK_REG_FLAGS]	;@0B155
	mov	byte ptr [bp+BF_FLAGS], bl	;@0B159
	mov	bx, word ptr es:[di+PK_BX]	;@0B15C
	mov	word ptr [bp+BF_BX], bx	;@0B160
	mov	ax, word ptr es:[di+PK_AX]	;@0B163
	mov	cx, word ptr es:[di+PK_CX]	;@0B167
	mov	dx, word ptr es:[di+PK_DX]	;@0B16B
	pop	bx	;@0B16F
	ret	;@0B170
; MOUSE_COPY_ES_DX_BUFFER: Attaches a buffer to the current packet and copies CX bytes into it
; from the caller's ES:DX (the ES taken from the frame at [bp+2]). It returns BX = the caller's
; ES selector.
MOUSE_COPY_ES_DX_BUFFER	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ds	;@0B171
	pusha	;@0B172
	push	cx	;@0B173
	push	dx	;@0B174
	call	ATTACH_BUFFER	;@0B175
	mov	di, si	;@0B178
	pop	si	;@0B17A
	mov	ds, word ptr [bp+BF_ES]	;@0B17B
	xor	cx, cx	;@0B17E
	pop	cx	;@0B180
	call	COPY_BYTES	;@0B181
	popa	;@0B184
	mov	bx, ds	;@0B185
	pop	ds	;@0B187
	ret	;@0B188
; MOUSE_COPY_STATE_OUT: Copies [bp+4] bytes (the caller's BX) from the packet's data area to
; BX:DX. Used by INT 33h functions 16h and 17h to return the mouse driver's state buffer to the
; caller.
MOUSE_COPY_STATE_OUT	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	bx	;@0B189
	push	ds	;@0B18A
	push	es	;@0B18B
	push	cx	;@0B18C
	push	si	;@0B18D
	push	di	;@0B18E
	xor	cx, cx	;@0B18F
	mov	al, byte ptr es:[di+PK_BUFFER]	;@0B191
	call	PACKET_DATA_AREA	;@0B195
	mov	cx, word ptr [bp+BF_BX]	;@0B198
	push	es	;@0B19B
	pop	ds	;@0B19C
	mov	es, bx	;@0B19D
	mov	di, dx	;@0B19F
	call	COPY_BYTES	;@0B1A1
	pop	di	;@0B1A4
	pop	si	;@0B1A5
	pop	cx	;@0B1A6
	pop	es	;@0B1A7
	pop	ds	;@0B1A8
	pop	bx	;@0B1A9
	ret	;@0B1AA
; MOUSE_AFTER_SEND_STUB: Empty helper that only saves and restores CX. It is called after a
; mouse request with a buffer is sent, where a copy back would go.
MOUSE_AFTER_SEND_STUB	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	cx	;@0B1AB
	pop	cx	;@0B1AC
	ret	;@0B1AD
; INT2F_IGNORED: Handles INT 2Fh by returning at once. A dispatch table of handler offsets
; follows it.
INT2F_IGNORED:	iret	;@0B1AE
	db	0	;@0B1AF
; INT13_FUNCTION_TABLE: INT 13h's handler for each function (AH).
INT13_FUNCTION_TABLE	dw	offset INT13_REFLECT_REGS	;@0B1B0
	dw	offset INT13_REFLECT_REGS	;@0B1B2
	dw	offset INT13_READ_SECTORS	;@0B1B4
	dw	offset DISK_WRITE_SECTORS	;@0B1B6
	dw	offset INT13_REFLECT_REGS	;@0B1B8
	dw	offset INT13_UNSUPPORTED_FUNC	;@0B1BA
	dw	offset INT13_UNSUPPORTED_FUNC	;@0B1BC
	dw	offset INT13_UNSUPPORTED_FUNC	;@0B1BE
	dw	offset INT13_REFLECT_REGS	;@0B1C0
	dw	offset INT13_UNSUPPORTED_FUNC	;@0B1C2
	dw	offset INT13_UNSUPPORTED_FUNC	;@0B1C4
	dw	offset INT13_UNSUPPORTED_FUNC	;@0B1C6
	dw	offset INT13_UNSUPPORTED_FUNC	;@0B1C8
	dw	offset INT13_UNSUPPORTED_FUNC	;@0B1CA
	dw	offset INT13_UNSUPPORTED_FUNC	;@0B1CC
	dw	offset INT13_UNSUPPORTED_FUNC	;@0B1CE
	dw	offset INT13_UNSUPPORTED_FUNC	;@0B1D0
	dw	offset INT13_UNSUPPORTED_FUNC	;@0B1D2
	dw	offset INT13_UNSUPPORTED_FUNC	;@0B1D4
	dw	offset INT13_UNSUPPORTED_FUNC	;@0B1D6
	dw	offset INT13_UNSUPPORTED_FUNC	;@0B1D8
	dw	offset INT13_REFLECT_REGS	;@0B1DA
	dw	offset INT13_REFLECT_REGS	;@0B1DC
	dw	offset INT13_REFLECT_REGS	;@0B1DE
; INT13_DISK_HANDLER: INT 13h (disk BIOS) handler: builds a register frame, dispatches on AH
; through its function table (unknown functions traced and failed with carry), then writes the
; result flags back and returns. AH 18h passes the limit test (ja instead of jae at 0B21C) and
; calls through the handler's own first word, 069Ch (a bug).
INT13_DISK_HANDLER:	pushf	;@0B1E0
	push	es	;@0B1E1
	push	0	;@0B1E2
	push	ax	;@0B1E4
	push	0	;@0B1E5
	push	bx	;@0B1E7
	push	0	;@0B1E8
	push	cx	;@0B1EA
	push	0	;@0B1EB
	push	dx	;@0B1ED
	push	0	;@0B1EE
	push	bp	;@0B1F0
	push	0	;@0B1F1
	push	si	;@0B1F3
	push	0	;@0B1F4
	push	di	;@0B1F6
	push	0	;@0B1F7
	push	1	;@0B1F9
	mov	bp, sp	;@0B1FB
	mov	ax, word ptr [bp+FR_IFLAGS]	;@0B1FD
	mov	es, word ptr cs:SEL_COMM_AREA	;@0B200
	mov	byte ptr es:[COMM_CURRENT_INT], 13h	;@0B205
	mov	ax, word ptr [bp+FR_AX]	;@0B20B
	mov	bl, ah	;@0B20E
	xor	bh, bh	;@0B210
	shl	bx, 1	;@0B212
	cmp	bx, 0	;@0B214
	jb	@@1	;@0B217
	cmp	bx, 30h	;@0B219
	ja	@@1	;@0B21C
	call	word ptr cs:[bx+INT13_FUNCTION_TABLE]	;@0B21E
	jmp	@@2	;@0B223
@@1:	call	INT13_UNSUPPORTED_FUNC	;@0B226
@@2:	mov	ax, word ptr [bp+FR_FLAGS]	;@0B229
	mov	word ptr [bp+FR_IFLAGS], ax	;@0B22C
	pop	ax	;@0B22F
	pop	ax	;@0B230
	pop	di	;@0B231
	pop	ax	;@0B232
	pop	si	;@0B233
	pop	ax	;@0B234
	pop	bp	;@0B235
	pop	ax	;@0B236
	pop	dx	;@0B237
	pop	ax	;@0B238
	pop	cx	;@0B239
	pop	ax	;@0B23A
	pop	bx	;@0B23B
	pop	ax	;@0B23C
	pop	ax	;@0B23D
	add	sp, 2	;@0B23E
	pop	es	;@0B241
	add	sp, 2	;@0B242
	push	bp	;@0B245
	mov	bp, sp	;@0B246
	push	ax	;@0B248
	mov	ax, word ptr [bp+IRET_FLAGS]	;@0B249
	and	ax, 7000h	;@0B24C
	cmp	ax, 3000h	;@0B24F
	je	@@3	;@0B252
	mov	ax, word ptr [bp+IRET_CS]	;@0B254
	test	ax, 3	;@0B257
	je	@@3	;@0B25A
	push	cx	;@0B25C
	mov	cx, ax	;@0B25D
	push	ax	;@0B25F
	mov	al, 53h	;@0B260
	mov	ah, 1	;@0B262
	call	TRACE_CHAR	;@0B264
	pop	ax	;@0B267
	mov	cx, word ptr [bp+IRET_IP]	;@0B268
	push	ax	;@0B26B
	mov	al, 4Fh	;@0B26C
	mov	ah, 1	;@0B26E
	call	TRACE_CHAR	;@0B270
	pop	ax	;@0B273
	pop	cx	;@0B274
	pop	ax	;@0B275
	pop	bp	;@0B276
	int	3	;@0B277
@@3:	pop	ax	;@0B278
	pop	bp	;@0B279
	iret	;@0B27A
; INT13_UNSUPPORTED_FUNC: Handles INT 13h disk functions that are not supported. Sends trace 2Dh
; with the function number (BX/2) and sets carry in the caller's flags.
INT13_UNSUPPORTED_FUNC:	shr	bx, 1	;@0B27B
	push	bx	;@0B27D
	push	2	;@0B27E
	push	2Dh	;@0B280
	call	SEND_TRACE	;@0B282
	add	sp, 6	;@0B285
	or	word ptr [bp+FR_FLAGS], 1	;@0B288
	ret	;@0B28C
; INT13_REFLECT_REGS: INT 13h disk function handler for functions that need no buffer, such as
; reset, status, verify and get parameters. Copies the whole register frame into request 26h,
; waits for the answer and puts the registers and flags back into the frame.
INT13_REFLECT_REGS:	mov	al, 5	;@0B28D
	call	GET_PACKET	;@0B28F
	mov	cx, 1	;@0B292
	call	ATTACH_BUFFER	;@0B295
	call	DISK_BIOS_SEND_REQUEST	;@0B298
	call	RELEASE_PACKET	;@0B29B
	ret	;@0B29E
; DISK_BIOS_SEND_REQUEST: Sends an INT 13h disk BIOS call to the base as a 26h packet that
; carries the caller's registers and flags from [bp+28h]. Stores the returned flags in [bp+22h]
; and the returned registers in the frame.
DISK_BIOS_SEND_REQUEST:	call	FRAME_TO_PACKET	;@0B29F
	mov	word ptr es:[di+PK_REQUEST], 26h	;@0B2A2
	mov	ax, word ptr [bp+FR_IFLAGS]	;@0B2A8
	mov	word ptr es:[di+PK_REG_FLAGS], ax	;@0B2AB
	call	SEND_AND_WAIT	;@0B2AF
	mov	ax, word ptr es:[di+PK_REG_FLAGS]	;@0B2B2
	mov	word ptr [bp+FR_FLAGS], ax	;@0B2B6
	call	PACKET_TO_FRAME	;@0B2B9
	ret	;@0B2BC
; QUERY_DRIVE_SECTOR_SIZE: Sends request 29h to the base with the drive in AL (the INT 13h DL,
; taken as a DOS drive counted from 0). The driver calls DOS function 32h for drive AL+1. Returns
; AX = the bytes per sector from the drive parameter block, with carry set when DOS returned AL =
; FFh. BX is kept.
QUERY_DRIVE_SECTOR_SIZE:	push	es	;@0B2BD
	push	di	;@0B2BE
	push	bx	;@0B2BF
	mov	bx, ax	;@0B2C0
	mov	al, 5	;@0B2C2
	call	GET_PACKET	;@0B2C4
	mov	word ptr es:[di+PK_REQUEST], 29h	;@0B2C7
	mov	word ptr es:[di+PK_AX], bx	;@0B2CD
	call	SEND_AND_WAIT	;@0B2D1
	mov	bx, word ptr es:[di+PK_AX]	;@0B2D4
	mov	ax, word ptr es:[di+PK_BX]	;@0B2D8
	call	RELEASE_PACKET	;@0B2DC
	cmp	bl, -1	;@0B2DF
	jne	@@1	;@0B2E2
	stc	;@0B2E4
	jmp	@@2	;@0B2E5
@@1:	clc	;@0B2E8
@@2:	pop	bx	;@0B2E9
	pop	di	;@0B2EA
	pop	es	;@0B2EB
	ret	;@0B2EC
; INT13_READ_SECTORS: INT 13h AH 2: reads AL sectors into the caller's ES:BX. Uses 512 byte sectors
; for floppies (DL below 2), or asks the base for the sector size (QUERY_DRIVE_SECTOR_SIZE), then
; reads in chunks of up to 1000h bytes through request 26h. On error it sets carry and returns the
; status in AH and the sectors read in AL. Two bugs: the division at 0B316 leaves the caller's DX
; (drive, head) as its high word, so the sectors per chunk are wrong unless DX is 0 (more than
; 1000h bytes can be read into the buffer, and DX of at least the sector size makes the division
; overflow); and SI is not set back to the buffer for each chunk, so the chunks after the first
; are copied from past it (0B3B5).
INT13_READ_SECTORS:	push	es	;@0B2ED
	push	ds	;@0B2EE
	mov	bx, word ptr [bp+FR_BX]	;@0B2EF
	push	bx	;@0B2F2
	mov	ax, word ptr [bp+FR_DX]	;@0B2F3
	cmp	dl, 2	;@0B2F6
	jae	@@1	;@0B2F9
	mov	ax, 200h	;@0B2FB
	jmp	@@2	;@0B2FE
@@1:	call	QUERY_DRIVE_SECTOR_SIZE	;@0B301
	jae	@@2	;@0B304
	or	word ptr [bp+FR_FLAGS], 1	;@0B306
	mov	byte ptr [bp+FR_AX+1], 1	;@0B30A
	jmp	near ptr @@12	;@0B30E
@@2:	mov	cx, ax	;@0B311
	mov	ax, 1000h	;@0B313
	div	cx	;@0B316
	mov	bx, word ptr [bp+FR_AX]	;@0B318
	xor	bh, bh	;@0B31B
	push	ax	;@0B31D
	push	bx	;@0B31E
	mov	al, 5	;@0B31F
	call	GET_PACKET	;@0B321
	mov	ax, bx	;@0B324
	mul	cx	;@0B326
	push	cx	;@0B328
	cmp	dx, 0	;@0B329
	je	@@3	;@0B32C
	mov	cx, 1000h	;@0B32E
	jmp	@@5	;@0B331
@@3:	cmp	ax, 1000h	;@0B334
	jbe	@@4	;@0B337
	mov	ax, 1000h	;@0B339
@@4:	mov	cx, ax	;@0B33C
@@5:	call	ATTACH_BUFFER	;@0B33E
	pop	cx	;@0B341
	pop	bx	;@0B342
	pop	ax	;@0B343
	mov	dx, word ptr [bp+FR_CX]	;@0B344
@@6:	cmp	bx, 0	;@0B347
	jne	@@7	;@0B34A
	jmp	@@11	;@0B34C
@@7:	mov	byte ptr es:[di+PK_FLAGS], 5	;@0B34F
	mov	word ptr es:[di+PK_REQUEST], 26h	;@0B354
	push	ax	;@0B35A
	cmp	ax, bx	;@0B35B
	jbe	@@8	;@0B35D
	mov	ax, bx	;@0B35F
@@8:	mov	ah, 2	;@0B361
	mov	word ptr es:[di+PK_AX], ax	;@0B363
	mov	word ptr es:[di+PK_CX], dx	;@0B367
	add	dl, al	;@0B36B
	mov	ax, word ptr [bp+FR_DX]	;@0B36D
	mov	word ptr es:[di+PK_DX], ax	;@0B370
	call	SEND_AND_WAIT	;@0B374
	pop	ax	;@0B377
	test	word ptr es:[di+PK_REG_FLAGS], 1	;@0B378
	je	@@9	;@0B37E
	call	RELEASE_PACKET	;@0B380
	or	word ptr [bp+FR_FLAGS], 1	;@0B383
	mov	al, byte ptr [bp+FR_AX]	;@0B387
	sub	al, bl	;@0B38A
	mov	ah, byte ptr es:[di+PK_AX+1]	;@0B38C
	mov	word ptr [bp+FR_AX], ax	;@0B390
	jmp	@@12	;@0B393
@@9:	push	ax	;@0B396
	cmp	ax, bx	;@0B397
	jbe	@@10	;@0B399
	mov	ax, bx	;@0B39B
@@10:	sub	bx, ax	;@0B39D
	push	di	;@0B39F
	push	dx	;@0B3A0
	push	cx	;@0B3A1
	push	ds	;@0B3A2
	push	es	;@0B3A3
	mov	di, word ptr [bp+FR_BX]	;@0B3A4
	mov	ds, word ptr cs:SEL_COMM_AREA	;@0B3A7
	mov	es, word ptr [bp+FR_ES]	;@0B3AC
	mul	cx	;@0B3AF
	xor	cx, cx	;@0B3B1
	mov	cx, ax	;@0B3B3
	call	COPY_BYTES	;@0B3B5
	mov	word ptr [bp+FR_BX], di	;@0B3B8
	pop	es	;@0B3BB
	pop	ds	;@0B3BC
	pop	cx	;@0B3BD
	pop	dx	;@0B3BE
	pop	di	;@0B3BF
	pop	ax	;@0B3C0
	jmp	short @@6	;@0B3C1
@@11:	and	word ptr [bp+FR_FLAGS], -2	;@0B3C3
	mov	ax, word ptr [bp+FR_AX]	;@0B3C7
	mov	bx, word ptr es:[di+PK_AX]	;@0B3CA
	mov	ah, bh	;@0B3CE
	mov	word ptr [bp+FR_AX], ax	;@0B3D0
	call	RELEASE_PACKET	;@0B3D3
@@12:	pop	bx	;@0B3D6
	mov	word ptr [bp+FR_BX], bx	;@0B3D7
	pop	ds	;@0B3DA
	pop	es	;@0B3DB
	ret	;@0B3DC
; DISK_WRITE_SECTORS: INT 13h AH=03h write sectors: copies AL times 512 bytes from ES:BX into a
; packet and sends the disk request. More than 8 sectors is traced as an error.
DISK_WRITE_SECTORS:	push	es	;@0B3DD
	push	ds	;@0B3DE
	cmp	word ptr [bp+FR_AX], 8	;@0B3DF
	jbe	@@2	;@0B3E3
	push	0	;@0B3E5
	push	2Fh	;@0B3E7
	call	SEND_TRACE	;@0B3E9
	add	sp, 4	;@0B3EC
	call	TRACE_ENABLED	;@0B3EF
	jb	@@1	;@0B3F2
	push	0	;@0B3F4
	push	53h	;@0B3F6
	call	SEND_TRACE	;@0B3F8
	add	sp, 4	;@0B3FB
	jmp	near ptr ABORT_TO_KERNEL	;@0B3FE
@@1:	int	3	;@0B401
@@2:	mov	al, 5	;@0B402
	call	GET_PACKET	;@0B404
	mov	cx, 1000h	;@0B407
	call	ATTACH_BUFFER	;@0B40A
	push	es	;@0B40D
	push	di	;@0B40E
	mov	di, si	;@0B40F
	xor	cx, cx	;@0B411
	mov	cx, word ptr [bp+FR_AX]	;@0B413
	xor	ch, ch	;@0B416
	shl	cx, 9	;@0B418
	mov	ds, word ptr [bp+FR_ES]	;@0B41B
	mov	si, word ptr [bp+FR_BX]	;@0B41E
	call	COPY_BYTES	;@0B421
	pop	di	;@0B424
	pop	es	;@0B425
	call	DISK_BIOS_SEND_REQUEST	;@0B426
	call	RELEASE_PACKET	;@0B429
	pop	ds	;@0B42C
	pop	es	;@0B42D
	ret	;@0B42E
; INT25_NOT_SUPPORTED: Handles INT 25h, absolute disk read, which the kernel does not support.
; Prints the message at 1A20h and stops at a breakpoint. The base request dispatch table follows
; it.
INT25_NOT_SUPPORTED:	push	dx	;@0B42F
	mov	dx, offset MSG_INT25	;@0B430
	call	PRINT_DOLLAR	;@0B433
	pop	dx	;@0B436
	int	3	;@0B437
	db	0, 0, 0, 0, 0, 0, 0, 0	;@0B438
; BASE_REQUEST_TABLE: the handler of each kind of request from the base (packet word 6), 23h
; of them, called by the request dispatch (cs:[bx+BASE_REQUEST_TABLE]).
BASE_REQUEST_TABLE	dw	offset UNKNOWN_BASE_REQUEST	; 00h	;@0B440
	dw	offset BASE_REQ_01_IGNORED	; 01h
	dw	offset UNKNOWN_BASE_REQUEST	; 02h
	dw	offset BASE_REQ_03_RETURN	; 03h
	dw	offset UNKNOWN_BASE_REQUEST	;@0B448
	dw	offset DELIVER_INT_TO_TASK	;@0B44A
	dw	offset UNKNOWN_BASE_REQUEST	;@0B44C
	dw	offset UNKNOWN_BASE_REQUEST	;@0B44E
	dw	offset BASE_REQ_08_NAME_TABLE	;@0B450
	dw	offset UNKNOWN_BASE_REQUEST	;@0B452
	dw	offset UNKNOWN_BASE_REQUEST	;@0B454
	dw	offset UNKNOWN_BASE_REQUEST	;@0B456
	dw	offset UNKNOWN_BASE_REQUEST	;@0B458
	dw	offset UNKNOWN_BASE_REQUEST	;@0B45A
	dw	offset UNKNOWN_BASE_REQUEST	;@0B45C
	dw	offset UNKNOWN_BASE_REQUEST	;@0B45E
	dw	offset UNKNOWN_BASE_REQUEST	;@0B460
	dw	offset UNKNOWN_BASE_REQUEST	;@0B462
	dw	offset UNKNOWN_BASE_REQUEST	;@0B464
	dw	offset UNKNOWN_BASE_REQUEST	;@0B466
	dw	offset UNKNOWN_BASE_REQUEST	;@0B468
	dw	offset UNKNOWN_BASE_REQUEST	;@0B46A
	dw	offset UNKNOWN_BASE_REQUEST	;@0B46C
	dw	offset UNKNOWN_BASE_REQUEST	;@0B46E
	dw	offset UNKNOWN_BASE_REQUEST	;@0B470
	dw	offset UNKNOWN_BASE_REQUEST	;@0B472
	dw	offset RUN_TASK_REQUEST	;@0B474
	dw	offset UNKNOWN_BASE_REQUEST	;@0B476
	dw	offset BASE_REQUEST_1C	;@0B478
	dw	offset BASE_REQ_1D_PROGRAM_COUNT	;@0B47A
	dw	offset UNKNOWN_BASE_REQUEST	;@0B47C
	dw	offset UNKNOWN_BASE_REQUEST	;@0B47E
	dw	offset UNKNOWN_BASE_REQUEST	;@0B480
	dw	offset UNKNOWN_BASE_REQUEST	;@0B482
	dw	offset BASE_REQ_22_CALL_HANDLER	;@0B484

; WAIT_ANSWER: packets taken from the answer queue until an answered one comes (which is freed
; unless it was taken with flag 4). Requests from the base met meanwhile (flag 1) are run through
; BASE_REQUEST_TABLE (kinds of 23h and up traced 19h), marked answered and queued back
; (QUEUE_FOR_BASE). Other packets are traced 23h, and an empty queue 17h.
WAIT_ANSWER:	call	@@1	;@0B486
	jae	WAIT_ANSWER	;@0B489
	ret	;@0B48B
@@1:	push	ax	;@0B48C
	push	di	;@0B48D
	call	TAKE_ANSWER	;@0B48E
	jae	@@2	;@0B491
	push	0	;@0B493
	push	17h	;@0B495
	call	SEND_TRACE	;@0B497
	add	sp, 4	;@0B49A
	jmp	@@7	;@0B49D
@@2:	mov	al, byte ptr es:[di+PK_FLAGS]	;@0B4A0
	test	al, 2	;@0B4A4
	je	@@4	;@0B4A6
	test	al, 4	;@0B4A8
	jne	@@3	;@0B4AA
	call	RELEASE_PACKET	;@0B4AC
@@3:	jmp	@@6	;@0B4AF
@@4:	test	al, 1	;@0B4B2
	je	@@5	;@0B4B4
	call	@@9	;@0B4B6
	or	byte ptr es:[di+PK_FLAGS], 2	;@0B4B9
	call	QUEUE_FOR_BASE	;@0B4BE
	jmp	@@7	;@0B4C1
@@5:	push	0	;@0B4C4
	push	23h	;@0B4C6
	call	SEND_TRACE	;@0B4C8
	add	sp, 4	;@0B4CB
	jmp	@@7	;@0B4CE
@@6:	stc	;@0B4D1
	jmp	short @@8	;@0B4D2
@@7:	clc	;@0B4D4
@@8:	pop	di	;@0B4D5
	pop	ax	;@0B4D6
	ret	;@0B4D7
@@9:	push	es	;@0B4D8
	push	ds	;@0B4D9
	pusha	;@0B4DA
	mov	bx, word ptr es:[di+PK_REQUEST]	;@0B4DB
	shl	bx, 1	;@0B4DF
	cmp	bx, 46h	;@0B4E1
	jb	@@10	;@0B4E4
	shr	bx, 1	;@0B4E6
	push	bx	;@0B4E8
	push	2	;@0B4E9
	push	19h	;@0B4EB
	call	SEND_TRACE	;@0B4ED
	add	sp, 6	;@0B4F0
	jmp	@@11	;@0B4F3
@@10:	call	word ptr cs:[bx+BASE_REQUEST_TABLE]	;@0B4F6
@@11:	popa	;@0B4FB
	pop	ds	;@0B4FC
	pop	es	;@0B4FD
	ret	;@0B4FE
; UNKNOWN_BASE_REQUEST: Handler for a request from the base that the kernel does not support:
; traces 19h with the request number and sets PK_REQUEST to 3 (RETURN_EMPTY does nothing).
UNKNOWN_BASE_REQUEST	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	ax, word ptr es:[di+PK_BP]	;@0B4FF
	shr	bx, 1	;@0B503
	push	bx	;@0B505
	push	2	;@0B506
	push	19h	;@0B508
	call	SEND_TRACE	;@0B50A
	add	sp, 6	;@0B50D
	call	RETURN_EMPTY	;@0B510
	mov	word ptr es:[di+PK_REQUEST], 3	;@0B513
	ret	;@0B519
; BASE_REQ_03_RETURN: base request 3, which needs nothing done.
BASE_REQ_03_RETURN	equ	$
	ret	;@0B51A
; DELIVER_INT_TO_TASK: Base request handler (kind 5). Reads the IDT gate for the interrupt whose
; number times 4 is in PK_FUNCTION and switches to the current task to run that protected mode
; handler, with CX as the interrupt number.
DELIVER_INT_TO_TASK	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ds	;@0B51B
	push	ax	;@0B51C
	push	bx	;@0B51D
	push	cx	;@0B51E
	push	si	;@0B51F
	push	bp	;@0B520
	push	dx	;@0B521
	mov	si, word ptr es:[di+PK_FUNCTION]	;@0B522
	call	TASK_DATA	;@0B526
	shl	si, 1	;@0B529
	mov	ds, word ptr cs:SEL_IDT_ALIAS	;@0B52B
	mov	bx, word ptr [si+G_OFFSET]	;@0B530
	mov	ax, word ptr [si+G_OFFSET_HI]	;@0B532
	mov	dx, ax	;@0B535
	shl	dx, 10h	;@0B537
	mov	dx, bx	;@0B53A
	mov	bx, word ptr [si+G_SELECTOR]	;@0B53C
	str	ax	;@0B53F
	mov	cx, word ptr es:[di+PK_FUNCTION]	;@0B542
	shr	cx, 2	;@0B546
	call	CALL_TASK_HANDLER	;@0B549
	pop	dx	;@0B54C
	pop	bp	;@0B54D
	pop	si	;@0B54E
	pop	cx	;@0B54F
	pop	bx	;@0B550
	pop	ax	;@0B551
	pop	ds	;@0B552
	ret	;@0B553
; BASE_REQ_01_IGNORED: base request 1, only traced (1Ah).
BASE_REQ_01_IGNORED	equ	$
	push	0	;@0B554
	push	1Ah	;@0B556
	call	SEND_TRACE	;@0B558
	add	sp, 4	;@0B55B
	ret	;@0B55E
; BASE_REQ_1D_PROGRAM_COUNT: Base request 1Dh (sent by the driver's SVC_EXEC at M2 02346). For
; function 1 it returns RUNNING_PROGRAM_COUNT in PK_AX; other functions are traced 19h. (It was
; named REQUEST_0B_PROGRAM_COUNT.)
BASE_REQ_1D_PROGRAM_COUNT	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	ax, word ptr es:[di+PK_FUNCTION]	;@0B55F
	cmp	al, 1	;@0B563
	jne	@@12	;@0B565
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@0B567
	mov	ax, word ptr ds:[RUNNING_PROGRAM_COUNT]	;@0B56C
	mov	word ptr es:[di+PK_AX], ax	;@0B56F
	jmp	@@13	;@0B573
@@12:	push	ax	;@0B576
	push	2	;@0B577
	push	19h	;@0B579
	call	SEND_TRACE	;@0B57B
	add	sp, 6	;@0B57E
@@13:	ret	;@0B581
; BASE_REQ_08_NAME_TABLE: Handler for base request 08h. Points DS:SI at the packet data and far
; calls the kernel's name table service, which adds, sets, gets or deletes a named value.
BASE_REQ_08_NAME_TABLE	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	al, byte ptr es:[di+PK_BUFFER]	;@0B582
	call	PACKET_DATA_AREA	;@0B586
	db	9Ah	; call far 100h:NAME_TABLE_PACKET_SERVICE (KSTUBS)	;@0B589
	dw	offset NAME_TABLE_PACKET_SERVICE, 100h
	ret	;@0B58E
	db	0	;@0B58F
BUFFER_ADDRESSES	dw	2 dup (0)	; 8D50h: the shared buffers' offsets in the communication area (COMM_AREA_INIT; PACKET_DATA_AREA)
PACKET_ADDRESSES	dw	0Fh dup (0)	; 8D54h: the packets' offsets in it (GET_PACKET)
	db	9Ch, 26h, 8Fh, 45h, 16h, 0E8h, 1, 0, 0C3h	; (unreached code: pushf, pop es:[di+16h], call, ret)

; SEND_AND_WAIT: a packet queued for the base, its answer waited for.
SEND_AND_WAIT:	call	QUEUE_FOR_BASE	;@0B5BB
	xor	al, al	;@0B5BE
	call	WAIT_ANSWER	;@0B5C0
	ret	;@0B5C3

; QUEUE_FOR_BASE, TAKE_ANSWER: a packet's number put in the base's queue (16 entries at 268h, with
; no overflow check) and control handed to the driver at once (SWITCH_TO_DRIVER); or the next
; answer taken (256h).
QUEUE_FOR_BASE:	push	ax	;@0B5C4
	push	bx	;@0B5C5
	xor	bx, bx	;@0B5C6
	mov	bl, byte ptr es:[COMM_REQUEST_TAIL]	;@0B5C8
	mov	al, byte ptr es:[di]	;@0B5CD
	mov	byte ptr es:[bx+COMM_REQUEST_QUEUE], al	;@0B5D0
	inc	bx	;@0B5D5
	cmp	bx, 10h	;@0B5D6
	jb	@@1	;@0B5D9
	xor	bx, bx	;@0B5DB
@@1:	mov	byte ptr es:[COMM_REQUEST_TAIL], bl	;@0B5DD
	call	SWITCH_TO_DRIVER	;@0B5E2
	pop	bx	;@0B5E5
	pop	ax	;@0B5E6
	ret	;@0B5E7
; TAKE_ANSWER: the taking half of the pair: DI = the next answer's packet (from COMM_ANSWER_QUEUE,
; through PACKET_ADDRESSES) with carry clear; AX is kept. On an empty queue it pops one word more
; than it pushed (popf at 0B5FA), so the carry it sets is never returned (see the bug there).
TAKE_ANSWER:	push	ax	;@0B5E8
	push	bx	;@0B5E9
	mov	al, 0FFh	;@0B5EA
	xor	bx, bx	;@0B5EC
	mov	bl, byte ptr es:[COMM_ANSWER_HEAD]	;@0B5EE
	cmp	bl, byte ptr es:[COMM_ANSWER_TAIL]	;@0B5F3
	jne	@@1	;@0B5F8
	popf	; a bug: no pushf matches it: it takes the pushed BX, so pop bx takes AX, pop ax the return address, and ret goes to the caller's pushed DI	;@0B5FA
	stc	;@0B5FB
	jmp	short @@3	;@0B5FC
@@1:	xchg	byte ptr es:[bx+COMM_ANSWER_QUEUE], al	;@0B5FE
	inc	bx	;@0B603
	cmp	bx, 10h	;@0B604
	jb	@@2	;@0B607
	xor	bx, bx	;@0B609
@@2:	mov	byte ptr es:[COMM_ANSWER_HEAD], bl	;@0B60B
	xor	bh, bh	;@0B610
	mov	bl, al	;@0B612
	shl	bx, 1	;@0B614
	mov	di, word ptr cs:[bx+PACKET_ADDRESSES]	;@0B616
	clc	;@0B61B
@@3:	pop	bx	;@0B61C
	pop	ax	;@0B61D
	ret	;@0B61E
	popf	;@0B61F
	stc	;@0B620
	jmp	@@3	;@0B621

; GET_PACKET: DI = a free kernel packet (5 to 0Eh), marked busy, with PK_FLAGS = AL (1: an answer
; wanted, the packet freed by WAIT_ANSWER when it comes; 5: kept after the answer, for
; RELEASE_PACKET). The search starts at COMM_KERNEL_PACKET_SLOT, which moves through 5 to 7 when AL
; is odd. AL's parity is counted in COMM_ODD_PACKETS or COMM_EVEN_PACKETS. With none free after
; 65535 tries it traces 21h and aborts (ABORT_TO_KERNEL, or int 3 when tracing is on). A bug: the
; wrap test cmp bl, cl (0B6AB) compares with the falling time-out count, not the limit, so the
; search runs past the busy table (as the driver's SELECT_PACKET).
GET_PACKET:	push	bx	;@0B623
	push	cx	;@0B624
	test	al, 1	;@0B625
	je	@@1	;@0B627
	add	word ptr es:[COMM_ODD_PACKETS], 1	;@0B629
	adc	word ptr es:[COMM_ODD_PACKETS+2], 0	;@0B62F
	jmp	@@2	;@0B635
@@1:	add	word ptr es:[COMM_EVEN_PACKETS], 1	;@0B638
	adc	word ptr es:[COMM_EVEN_PACKETS+2], 0	;@0B63E
@@2:	test	word ptr cs:OPTION_WORD, 1	;@0B644
	je	@@3	;@0B64B
	cmp	al, 1	;@0B64D
	jne	@@3	;@0B64F
	mov	al, 1	;@0B651
@@3:	mov	cl, 0Eh	;@0B653
	mov	bl, byte ptr es:[COMM_KERNEL_PACKET_SLOT]	;@0B655
	test	al, 1	;@0B65A
	jne	@@4	;@0B65C
	mov	byte ptr es:[COMM_KERNEL_PACKET_SLOT], 5	;@0B65E
	jmp	@@6	;@0B664
@@4:	mov	bh, bl	;@0B667
	inc	bh	;@0B669
	cmp	bh, 7	;@0B66B
	nop	;@0B66E
	jbe	@@5	;@0B66F
	mov	bh, 5	;@0B671
@@5:	mov	byte ptr es:[COMM_KERNEL_PACKET_SLOT], bh	;@0B673
@@6:	xor	bh, bh	;@0B678
	push	cx	;@0B67A
	xor	cx, cx	;@0B67B
@@7:	dec	cx	;@0B67D
	cmp	cx, 0	;@0B67E
	jne	@@9	;@0B681
	pop	cx	;@0B683
	push	0	;@0B684
	push	21h	;@0B686
	call	SEND_TRACE	;@0B688
	add	sp, 4	;@0B68B
	call	TRACE_ENABLED	;@0B68E
	jb	@@8	;@0B691
	push	0	;@0B693
	push	53h	;@0B695
	call	SEND_TRACE	;@0B697
	add	sp, 4	;@0B69A
	jmp	ABORT_TO_KERNEL	;@0B69D
@@8:	int	3	;@0B6A0
@@9:	cmp	byte ptr es:[bx+COMM_PACKET_BUSY], 0	;@0B6A1
	je	@@10	;@0B6A7
	inc	bl	;@0B6A9
	cmp	bl, cl	;@0B6AB
	jbe	@@7	;@0B6AD
	mov	bl, 5	;@0B6AF
	jmp	@@7	;@0B6B1
@@10:	pop	cx	;@0B6B3
	mov	byte ptr es:[bx+COMM_PACKET_BUSY], 1	;@0B6B4
	shl	bx, 1	;@0B6BA
	mov	di, word ptr cs:[bx+PACKET_ADDRESSES]	;@0B6BC
	mov	byte ptr es:[di+PK_FLAGS], al	;@0B6C1
	pop	cx	;@0B6C5
	pop	bx	;@0B6C6
	ret	;@0B6C7

; RELEASE_PACKET, RELEASE_BUFFERS: a packet given back with its buffers.
RELEASE_PACKET:	push	bx	;@0B6C8
	xor	bx, bx	;@0B6C9
	mov	bl, byte ptr es:[di]	;@0B6CB
	call	RELEASE_BUFFERS	;@0B6CE
	mov	byte ptr es:[bx+COMM_PACKET_BUSY], 0	;@0B6D1
	pop	bx	;@0B6D7
	ret	;@0B6D8
; RELEASE_BUFFERS: the packet's two shared buffers marked free and detached (PK_BUFFER, PK_BUFFER_2
; set to FFh).
RELEASE_BUFFERS:	push	bx	;@0B6D9
	mov	bx, 0FFh	;@0B6DA
	xchg	byte ptr es:[di+PK_BUFFER], bl	;@0B6DD
	test	bl, 80h	;@0B6E1
	jne	@@1	;@0B6E4
	mov	byte ptr es:[bx+COMM_BUFFER_BUSY], 0	;@0B6E6
@@1:	mov	bx, 0FFh	;@0B6EC
	xchg	byte ptr es:[di+PK_BUFFER_2], bl	;@0B6EF
	test	bl, 80h	;@0B6F3
	jne	@@2	;@0B6F6
	mov	byte ptr es:[bx+COMM_BUFFER_BUSY], 0	;@0B6F8
@@2:	pop	bx	;@0B6FE
	ret	;@0B6FF

; PACKET_DATA_AREA: SI = a packet's data area (its own, or a shared buffer).
PACKET_DATA_AREA:	push	bx	;@0B700
	test	al, 80h	;@0B701
	je	@@1	;@0B703
	lea	si, [di+PK_DATA]	;@0B705
	jmp	@@2	;@0B708
@@1:	xor	bx, bx	;@0B70B
	mov	bl, al	;@0B70D
	shl	bx, 1	;@0B70F
	mov	si, word ptr cs:[bx+BUFFER_ADDRESSES]	;@0B711
@@2:	pop	bx	;@0B716
	ret	;@0B717

; ATTACH_BUFFER, ATTACH_BUFFER_2, FIND_FREE_BUFFER: a data area for CX bytes attached to the packet
; as PK_BUFFER or PK_BUFFER_2, SI = its address.
ATTACH_BUFFER:	push	ax	;@0B718
	call	FIND_FREE_BUFFER	;@0B719
	mov	byte ptr es:[di+PK_BUFFER], al	;@0B71C
	pop	ax	;@0B720
	ret	;@0B721
; ATTACH_BUFFER_2: a free shared buffer attached as the packet's second (PK_BUFFER_2).
ATTACH_BUFFER_2:	push	ax	;@0B722
	call	FIND_FREE_BUFFER	;@0B723
	mov	byte ptr es:[di+PK_BUFFER_2], al	;@0B726
	pop	ax	;@0B72A
	ret	;@0B72B
; FIND_FREE_BUFFER: AL and SI = a data area for CX bytes: the packet's own PK_DATA (AL 80h) when CX
; is at most C0h and neither buffer field already uses it, else a free shared buffer of 1000h
; bytes, marked busy. CX over 1000h (trace 22h) or no free buffer (trace 21h) aborts. DX is
; clobbered.
FIND_FREE_BUFFER:	push	bx	;@0B72C
	mov	bl, byte ptr es:[di+PK_BUFFER]	;@0B72D
	test	bl, 80h	;@0B731
	je	@@1	;@0B734
	cmp	bl, 0FFh	;@0B736
	jne	@@3	;@0B739
@@1:	mov	bl, byte ptr es:[di+PK_BUFFER_2]	;@0B73B
	test	bl, 80h	;@0B73F
	je	@@2	;@0B742
	cmp	bl, 0FFh	;@0B744
	jne	@@3	;@0B747
@@2:	mov	dx, 0C0h	;@0B749
	cmp	cx, dx	;@0B74C
	ja	@@3	;@0B74E
	xor	si, si	;@0B750
	lea	si, [di+PK_DATA]	;@0B752
	mov	al, 80h	;@0B755
	jmp	short @@6	;@0B757
@@3:	mov	dx, 1000h	;@0B759
	cmp	cx, dx	;@0B75C
	jbe	@@5	;@0B75E
	push	cx	;@0B760
	push	2	;@0B761
	push	22h	;@0B763
	call	SEND_TRACE	;@0B765
	add	sp, 6	;@0B768
	call	TRACE_ENABLED	;@0B76B
	jb	@@4	;@0B76E
	push	0	;@0B770
	push	53h	;@0B772
	call	SEND_TRACE	;@0B774
	add	sp, 4	;@0B777
	jmp	ABORT_TO_KERNEL	;@0B77A
@@4:	int	3	;@0B77D
@@5:	call	@@7	;@0B77E
@@6:	pop	bx	;@0B781
	ret	;@0B782
@@7:	push	bx	;@0B783
	push	di	;@0B784
	mov	bx, 1	;@0B785
@@8:	mov	al, 1	;@0B788
	xchg	byte ptr es:[bx+COMM_BUFFER_BUSY], al	;@0B78A
	cmp	al, 1	;@0B78F
	jne	@@10	;@0B791
	sub	bx, 1	;@0B793
	jge	@@8	;@0B796
	push	0	;@0B798
	push	21h	;@0B79A
	call	SEND_TRACE	;@0B79C
	add	sp, 4	;@0B79F
	call	TRACE_ENABLED	;@0B7A2
	jb	@@9	;@0B7A5
	push	0	;@0B7A7
	push	53h	;@0B7A9
	call	SEND_TRACE	;@0B7AB
	add	sp, 4	;@0B7AE
	jmp	ABORT_TO_KERNEL	;@0B7B1
@@9:	int	3	;@0B7B4
@@10:	mov	al, bl	;@0B7B5
	shl	bx, 1	;@0B7B7
	xor	si, si	;@0B7B9
	mov	si, word ptr cs:[bx+BUFFER_ADDRESSES]	;@0B7BB
	pop	di	;@0B7C0
	pop	bx	;@0B7C1
	ret	;@0B7C2

; COMM_AREA_INIT: the communication area (ES) cleared from 58h to 2F1Fh and its packet machinery
; set up: the next slots (the driver's 0, the kernel's 5), the offsets of the two shared buffers
; (F20h, 1F20h) and of the 15 packets (278h on, D8h bytes each) written into BUFFER_ADDRESSES and
; PACKET_ADDRESSES through the kernel code alias, every packet numbered, free and without
; buffers, both buffers free and both queues empty. Bytes 74h and 78h are set to FFh and AAh.
COMM_AREA_INIT:	push	si	;@0B7C3
	push	di	;@0B7C4
	push	ax	;@0B7C5
	push	bx	;@0B7C6
	push	cx	;@0B7C7
	mov	di, 58h	;@0B7C8
	xor	ax, ax	;@0B7CB
	mov	cx, 1764h	;@0B7CD
	cld	;@0B7D0
	rep stosw	;@0B7D1
	mov	byte ptr es:[COMM_BASE_PACKET_SLOT], 0	;@0B7D3
	mov	byte ptr es:[COMM_KERNEL_PACKET_SLOT], 5	;@0B7D9
	mov	byte ptr es:[COMM_BYTE_74], 0FFh	;@0B7DF
	push	ds	;@0B7E5
	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@0B7E6
	mov	cx, 2	;@0B7EB
	xor	bx, bx	;@0B7EE
	mov	di, 0F20h	;@0B7F0
@@1:	mov	word ptr ds:[bx+BUFFER_ADDRESSES], di	;@0B7F3
	add	di, 1000h	;@0B7F7
	add	bx, 2	;@0B7FB
	loop	@@1	;@0B7FE
	mov	cx, 0Fh	;@0B800
	xor	bx, bx	;@0B803
	mov	di, 278h	;@0B805
@@2:	mov	word ptr ds:[bx+PACKET_ADDRESSES], di	;@0B808
	add	di, 0D8h	;@0B80C
	add	bx, 2	;@0B810
	loop	@@2	;@0B813
	pop	ds	;@0B815
	mov	bx, 0Eh	;@0B816
@@3:	mov	byte ptr es:[bx+COMM_PACKET_BUSY], 0	;@0B819
	shl	bx, 1	;@0B81F
	mov	di, word ptr cs:[bx+PACKET_ADDRESSES]	;@0B821
	shr	bx, 1	;@0B826
	mov	byte ptr es:[di], bl	;@0B828
	mov	byte ptr es:[di+PK_BUFFER], 0FFh	;@0B82B
	mov	byte ptr es:[di+PK_BUFFER_2], 0FFh	;@0B830
	sub	bx, 1	;@0B835
	jge	@@3	;@0B838
	mov	bx, 1	;@0B83A
@@4:	mov	byte ptr es:[bx+COMM_BUFFER_BUSY], 0	;@0B83D
	sub	bx, 1	;@0B843
	jge	@@4	;@0B846
	xor	al, al	;@0B848
	mov	byte ptr es:[COMM_ANSWER_TAIL], al	;@0B84A
	mov	byte ptr es:[COMM_ANSWER_HEAD], al	;@0B84E
	mov	byte ptr es:[COMM_REQUEST_TAIL], al	;@0B852
	mov	byte ptr es:[COMM_REQUEST_HEAD], al	;@0B856
	mov	byte ptr es:[COMM_BYTE_78], 0AAh	;@0B85A
	pop	cx	;@0B860
	pop	bx	;@0B861
	pop	ax	;@0B862
	pop	di	;@0B863
	pop	si	;@0B864
	ret	;@0B865

; RETURN_EMPTY: an empty routine (called by UNKNOWN_BASE_REQUEST), then nine bytes of padding.
RETURN_EMPTY:	ret	;@0B866
	db	9 dup (0)	;@0B867
; INT15_PM_HANDLER: Protected mode INT 15h handler. AH=88h returns AX=0 with CF clear, so no
; extended memory is reported. Every other function returns AH=86h with CF set.
INT15_PM_HANDLER	equ	$	; (an equate: a label would end the routine's @@ scope)
	pushf	;@0B870
	push	es	;@0B871
	push	0	;@0B872
	push	ax	;@0B874
	push	0	;@0B875
	push	bx	;@0B877
	push	0	;@0B878
	push	cx	;@0B87A
	push	0	;@0B87B
	push	dx	;@0B87D
	push	0	;@0B87E
	push	bp	;@0B880
	push	0	;@0B881
	push	si	;@0B883
	push	0	;@0B884
	push	di	;@0B886
	push	0	;@0B887
	push	1	;@0B889
	mov	bp, sp	;@0B88B
	push	ds	;@0B88D
	mov	ax, word ptr [bp+FR_AX]	;@0B88E
	cmp	ah, 88h	;@0B891
	jne	@@1	;@0B894
	mov	word ptr [bp+FR_AX], 0	;@0B896
	jmp	@@2	;@0B89B
@@1:	jmp	@@3	;@0B89E
@@2:	jmp	@@4	;@0B8A1
@@3:	mov	byte ptr [bp+FR_AX+1], 86h	;@0B8A4
	or	word ptr [bp+FR_FLAGS], 1	;@0B8A8
	jmp	@@5	;@0B8AC
@@4:	and	word ptr [bp+FR_FLAGS], -2	;@0B8AF
@@5:	pop	ds	;@0B8B3
	pop	ax	;@0B8B4
	pop	ax	;@0B8B5
	pop	di	;@0B8B6
	pop	ax	;@0B8B7
	pop	si	;@0B8B8
	pop	ax	;@0B8B9
	pop	bp	;@0B8BA
	pop	ax	;@0B8BB
	pop	dx	;@0B8BC
	pop	ax	;@0B8BD
	pop	cx	;@0B8BE
	pop	ax	;@0B8BF
	pop	bx	;@0B8C0
	pop	ax	;@0B8C1
	pop	ax	;@0B8C2
	add	sp, 2	;@0B8C3
	pop	es	;@0B8C6
	add	sp, 2	;@0B8C7
	push	bp	;@0B8CA
	mov	bp, sp	;@0B8CB
	push	ax	;@0B8CD
	mov	ax, word ptr [bp+IRET_FLAGS]	;@0B8CE
	and	ax, 7000h	;@0B8D1
	cmp	ax, 3000h	;@0B8D4
	je	@@6	;@0B8D7
	mov	ax, word ptr [bp+IRET_CS]	;@0B8D9
	test	ax, 3	;@0B8DC
	je	@@6	;@0B8DF
	push	cx	;@0B8E1
	mov	cx, ax	;@0B8E2
	push	ax	;@0B8E4
	mov	al, 53h	;@0B8E5
	mov	ah, 1	;@0B8E7
	call	TRACE_CHAR	;@0B8E9
	pop	ax	;@0B8EC
	mov	cx, word ptr [bp+IRET_IP]	;@0B8ED
	push	ax	;@0B8F0
	mov	al, 4Fh	;@0B8F1
	mov	ah, 1	;@0B8F3
	call	TRACE_CHAR	;@0B8F5
	pop	ax	;@0B8F8
	pop	cx	;@0B8F9
	pop	ax	;@0B8FA
	pop	bp	;@0B8FB
	int	3	;@0B8FC
@@6:	pop	ax	;@0B8FD
	pop	bp	;@0B8FE
	iret	;@0B8FF
; INT21_F0: INT 21h function F0h (from INT21_EXT_TABLE).
INT21_F0	equ	$
	ret	;@0B900

CBE_TASK_JUMP	equ	-4	; far pointer 0:the kernel's TSS, jumped through to switch to the kernel's task
; CONTINUE_IN_KERNEL_TASK, TASK_ENTRY_SAVE, TASK_ENTRY_RETURN: a switch to the kernel's own task
; that carries on in the caller's code, and the nesting of a task's ring 0 stack around such
; switches.
; CONTINUE_IN_KERNEL_TASK: the caller's code continued in the kernel's own task: the kernel's TSS is
; set to start at CALLBACK_DATA (stc, push si, ret) with AX = the caller's AX, BX, CX and DX as
; given and SI = the return address. The task's ring 0 stack is moved (TASK_ENTRY_SAVE), and the
; routine jumps to the kernel's TSS. So it returns twice: at once in the kernel's task with carry
; set, and with carry clear (registers kept) when the calling task is switched back to (0B961:
; TASK_ENTRY_RETURN). Called by INT21_4B_RUN_CHILD. (It was named CALLBACK_ENTRY.)
CONTINUE_IN_KERNEL_TASK:	mov	si, sp	;@0B901
	mov	si, word ptr ss:[si]	;@0B903
	pusha	;@0B906
	mov	es, word ptr cs:SEL_COMM_AREA	;@0B907
	push	ax	;@0B90C
	mov	ax, word ptr es:[COMM_KERNEL_TSS]	;@0B90D
	call	TASK_DATA_OF	;@0B911
	mov	word ptr ds:[T_CS], cs	;@0B914
	mov	word ptr ds:[T_IP], offset CALLBACK_DATA	;@0B918
	pop	word ptr ds:[T_AX]	;@0B91E
	mov	word ptr ds:[T_BX], bx	;@0B922
	mov	word ptr ds:[T_CX], cx	;@0B926
	mov	word ptr ds:[T_DX], dx	;@0B92A
	mov	word ptr ds:[T_SI], si	;@0B92E
	push	bp	;@0B932
	mov	bp, sp	;@0B933
	sub	sp, 4	;@0B935
	mov	word ptr [bp+CBE_TASK_JUMP], 0	;@0B938
	mov	word ptr [bp+CBE_TASK_JUMP+2], ax	;@0B93D
	call	TASK_ENTRY_SAVE	;@0B940
	call	DESCRIPTOR_NOT_BUSY	;@0B943
	push	bx	;@0B946
	mov	bx, 8	;@0B947
	mov	ds, bx	;@0B94A
	mov	bx, word ptr [bp+CBE_TASK_JUMP+2]	;@0B94C
	and	bx, -8	;@0B94F
	and	word ptr [bx+D_BASE_MID], 0FDFFh	; the TSS's busy bit (D_ACCESS bit 1) cleared	;@0B952
	pop	bx	;@0B957
	xor	ax, ax	;@0B958
	mov	ds, ax	;@0B95A
	mov	es, ax	;@0B95C
	jmp	dword ptr [bp+CBE_TASK_JUMP]	;@0B95E
	call	TASK_ENTRY_RETURN	;@0B961
	mov	sp, bp	;@0B964
	pop	bp	;@0B966
	popa	;@0B967
	clc	;@0B968
	ret	;@0B969

; CALLBACK_DATA: stc, push si, ret: where CONTINUE_IN_KERNEL_TASK starts the kernel's task (its
; T_IP), returning to the caller's address with carry set; then TASK_ENTRY_SAVE's and
; TASK_ENTRY_RETURN's scratch: their return address and the AX, BX, CX and SI they keep.
CALLBACK_DATA	db	0F9h, 56h, 0C3h	; stc, push si, ret (run by the kernel's task, as bytes)	;@0B96A
CALLBACK_SAVED_RET	dw	0	; +3: the return address popped on entry and jumped to at the end
CALLBACK_SAVED_AX	dw	0	; +5: AX, BX, CX and SI kept while the task stack is set up
CALLBACK_SAVED_BX	dw	0
	dw	0
CALLBACK_SAVED_CX	dw	0
CALLBACK_SAVED_SI	dw	0
; TASK_ENTRY_SAVE: the current task's ring 0 stack nested at the caller's stack: its T_SP0 pushed,
; T_SP0 (and TASK_BASE_SP) set to SP by SET_TASK_STACK, and the 7 words below the old T_SP0 copied
; onto the stack. AX, BX, CX and SI are kept.
TASK_ENTRY_SAVE:	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@0B979
	pop	word ptr ds:[CALLBACK_SAVED_RET]	;@0B97E
	mov	word ptr ds:[CALLBACK_SAVED_AX], ax	;@0B982
	mov	word ptr ds:[CALLBACK_SAVED_BX], bx	;@0B985
	mov	word ptr ds:[CALLBACK_SAVED_CX], cx	;@0B989
	mov	word ptr ds:[CALLBACK_SAVED_SI], si	;@0B98D
	call	TASK_DATA	;@0B991
	mov	si, word ptr ds:[T_SP0]	;@0B994
	push	si	;@0B998
	str	ax	;@0B999
	mov	bx, sp	;@0B99C
	call	SET_TASK_STACK	;@0B99E
	mov	cx, 7	;@0B9A1
@@1:	sub	si, 2	;@0B9A4
	push	word ptr ss:[si]	;@0B9A7
	loop	@@1	;@0B9AA
	mov	ax, word ptr cs:CALLBACK_SAVED_AX	;@0B9AC
	mov	bx, word ptr cs:CALLBACK_SAVED_BX	;@0B9B0
	mov	cx, word ptr cs:CALLBACK_SAVED_CX	;@0B9B5
	mov	si, word ptr cs:CALLBACK_SAVED_SI	;@0B9BA
	jmp	word ptr cs:CALLBACK_SAVED_RET	;@0B9BF
; TASK_ENTRY_RETURN: the nesting undone: SP set to T_SP0 and the T_SP0 pushed there put back
; (SET_TASK_STACK). AX and BX are kept.
TASK_ENTRY_RETURN:	mov	ds, word ptr cs:SEL_KERNEL_CODE_ALIAS	;@0B9C4
	pop	word ptr ds:[CALLBACK_SAVED_RET]	;@0B9C9
	mov	word ptr ds:[CALLBACK_SAVED_AX], ax	;@0B9CD
	mov	word ptr ds:[CALLBACK_SAVED_BX], bx	;@0B9D0
	call	TASK_DATA	;@0B9D4
	mov	sp, word ptr ds:[T_SP0]	;@0B9D7
	str	ax	;@0B9DB
	pop	bx	;@0B9DE
	call	SET_TASK_STACK	;@0B9DF
	mov	ax, word ptr cs:CALLBACK_SAVED_AX	;@0B9E2
	mov	bx, word ptr cs:CALLBACK_SAVED_BX	;@0B9E6
	jmp	word ptr cs:CALLBACK_SAVED_RET	;@0B9EB

; PRINT_HEX: CX printed as four hex digits and a space (INT 21h AH=9 on a string built on the
; stack). Two unreferenced printers follow: CX in decimal (0BA4B) and the hex digit AL (0BAB4).
PRINT_HEX:	push	bp	;@0B9F0
	mov	bp, sp	;@0B9F1
	push	ax	;@0B9F3
	push	bx	;@0B9F4
	push	cx	;@0B9F5
	push	ds	;@0B9F6
	push	si	;@0B9F7
	push	dx	;@0B9F8
	sub	sp, 8	;@0B9F9
	mov	si, sp	;@0B9FC
	mov	al, ch	;@0B9FE
	shr	al, 4	;@0BA00
	call	@@6	;@0BA03
	mov	byte ptr ss:[si], al	;@0BA06
	mov	al, ch	;@0BA09
	call	@@6	;@0BA0B
	mov	byte ptr ss:[si+1], al	;@0BA0E
	mov	al, cl	;@0BA12
	shr	al, 4	;@0BA14
	call	@@6	;@0BA17
	mov	byte ptr ss:[si+2], al	;@0BA1A
	mov	al, cl	;@0BA1E
	call	@@6	;@0BA20
	mov	byte ptr ss:[si+3], al	;@0BA23
	mov	byte ptr ss:[si+4], 20h	;@0BA27
	mov	byte ptr ss:[si+5], 24h	;@0BA2C
	mov	ax, ss	;@0BA31
	mov	ds, ax	;@0BA33
	xor	dx, dx	;@0BA35
	mov	dx, sp	;@0BA37
	mov	ah, 9	;@0BA39
	call	DOS_INT21	;@0BA3B
	add	sp, 8	;@0BA3E
	pop	dx	;@0BA41
	pop	si	;@0BA42
	pop	ds	;@0BA43
	pop	cx	;@0BA44
	pop	bx	;@0BA45
	pop	ax	;@0BA46
	mov	sp, bp	;@0BA47
	pop	bp	;@0BA49
	ret	;@0BA4A
	push	ax	;@0BA4B
	push	bx	;@0BA4C
	push	cx	;@0BA4D
	push	dx	;@0BA4E
	push	ds	;@0BA4F
	push	si	;@0BA50
	push	dx	;@0BA51
	xor	dx, dx	;@0BA52
	sub	sp, 10h	;@0BA54
	mov	si, sp	;@0BA57
	mov	ax, cx	;@0BA59
	mov	cx, 0Ah	;@0BA5B
	push	si	;@0BA5E
	push	0FFFFh	;@0BA5F
	push	24h	;@0BA61
	push	20h	;@0BA63
@@1:	cmp	ax, cx	;@0BA65
	jae	@@2	;@0BA67
	add	ax, 30h	;@0BA69
	push	ax	;@0BA6C
	jmp	@@3	;@0BA6D
@@2:	xor	dx, dx	;@0BA70
	div	cx	;@0BA72
	add	dx, 30h	;@0BA74
	push	dx	;@0BA77
	jmp	@@1	;@0BA78
@@3:	pop	ax	;@0BA7A
	cmp	ax, 0FFFFh	;@0BA7B
	jne	@@4	;@0BA7E
	jmp	@@5	;@0BA80
@@4:	mov	byte ptr ss:[si], al	;@0BA83
	inc	si	;@0BA86
	jmp	@@3	;@0BA87
@@5:	mov	ax, ss	;@0BA89
	mov	ds, ax	;@0BA8B
	pop	dx	;@0BA8D
	mov	ah, 9	;@0BA8E
	call	DOS_INT21	;@0BA90
	add	sp, 10h	;@0BA93
	pop	dx	;@0BA96
	pop	si	;@0BA97
	pop	ds	;@0BA98
	pop	dx	;@0BA99
	pop	cx	;@0BA9A
	pop	bx	;@0BA9B
	pop	ax	;@0BA9C
	ret	;@0BA9D
@@6:	push	bp	;@0BA9E
	mov	bp, sp	;@0BA9F
	and	al, 0Fh	;@0BAA1
	cmp	al, 9	;@0BAA3
	jg	@@7	;@0BAA5
	add	al, 30h	;@0BAA7
	jmp	@@8	;@0BAA9
@@7:	sub	al, 0Ah	;@0BAAC
	add	al, 41h	;@0BAAE
@@8:	mov	sp, bp	;@0BAB0
	pop	bp	;@0BAB2
	ret	;@0BAB3
	push	cx	;@0BAB4
	push	ax	;@0BAB5
	and	al, 0Fh	;@0BAB6
	cmp	al, 9	;@0BAB8
	jg	@@9	;@0BABA
	add	al, 30h	;@0BABC
	jmp	@@10	;@0BABE
@@9:	sub	al, 0Ah	;@0BAC1
	add	al, 41h	;@0BAC3
@@10:	call	@@11	;@0BAC5
	pop	ax	;@0BAC8
	pop	cx	;@0BAC9
	ret	;@0BACA
@@11:	push	ax	;@0BACB
	push	bx	;@0BACC
	push	cx	;@0BACD
	push	dx	;@0BACE
	push	ds	;@0BACF
	mov	dl, al	;@0BAD0
	mov	ah, 2	;@0BAD2
	call	DOS_INT21	;@0BAD4
	pop	ds	;@0BAD7
	pop	dx	;@0BAD8
	pop	cx	;@0BAD9
	pop	bx	;@0BADA
	pop	ax	;@0BADB
	ret	;@0BADC

; PRINT_DOLLAR: the "$"-ended string DX printed (INT 21h AH=9); then the kernel's header block.
PRINT_DOLLAR:	push	ds	;@0BADD
	push	ax	;@0BADE
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@0BADF
	mov	ah, 9	;@0BAE4
	call	DOS_INT21	;@0BAE6
	pop	ax	;@0BAE9
	pop	ds	;@0BAEA
	ret	;@0BAEB
	db	0, 0, 0, 0, '$*$*$*', 4, 34h, 0, 2, 'PROT KERNEL', 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@0BAEC

; SHL_32, SHL_32_B, SHR_32, SHR_32_B: 32-bit shifts of AX:BX by CL (SHL_32: BX alone, by AL).
; SHL_32: AX:BX = BX shifted left by AL (AX's old value not used; CX kept).
SHL_32:	push	cx	;@0BB10
	mov	cl, al	;@0BB11
	mov	ch, al	;@0BB13
	mov	ax, bx	;@0BB15
	shl	bx, cl	;@0BB17
	mov	cl, 10h	;@0BB19
	sub	cl, ch	;@0BB1B
	shr	ax, cl	;@0BB1D
	pop	cx	;@0BB1F
	ret	;@0BB20
; SHL_32_B: AX:BX shifted left by CL (both words).
SHL_32_B:	push	dx	;@0BB21
	mov	ch, cl	;@0BB22
	shl	ax, cl	;@0BB24
	mov	dx, bx	;@0BB26
	shl	bx, cl	;@0BB28
	mov	cl, 10h	;@0BB2A
	sub	cl, ch	;@0BB2C
	shr	dx, cl	;@0BB2E
	or	ax, dx	;@0BB30
	pop	dx	;@0BB32
	ret	;@0BB33
; SHR_32: BX shifted right by CL with AX's low bits shifted in; AX cleared.
SHR_32:	mov	ch, cl	;@0BB34
	shr	bx, cl	;@0BB36
	mov	cl, 10h	;@0BB38
	sub	cl, ch	;@0BB3A
	shl	ax, cl	;@0BB3C
	or	bx, ax	;@0BB3E
	xor	ax, ax	;@0BB40
	ret	;@0BB42
; SHR_32_B: AX:BX shifted right by CL (both words).
SHR_32_B:	push	dx	;@0BB43
	mov	ch, cl	;@0BB44
	shr	bx, cl	;@0BB46
	mov	dx, ax	;@0BB48
	shr	ax, cl	;@0BB4A
	mov	cl, 10h	;@0BB4C
	sub	cl, ch	;@0BB4E
	shl	dx, cl	;@0BB50
	or	bx, dx	;@0BB52
	pop	dx	;@0BB54
	ret	;@0BB55
	push	cx	;@0BB56
	mov	cl, 4	;@0BB57
	ror	ax, cl	;@0BB59
	and	ax, 0F000h	;@0BB5B
	push	bx	;@0BB5E
	shr	bx, cl	;@0BB5F
	or	ax, bx	;@0BB61
	pop	bx	;@0BB63
	and	bx, 0Fh	;@0BB64
	pop	cx	;@0BB67
	ret	;@0BB68

; RETURN_EMPTY_2, RETURN_EMPTY_3: empty routines (trace hooks left out of this build).
RETURN_EMPTY_2:	ret	;@0BB69
; RETURN_EMPTY_3: (empty).
RETURN_EMPTY_3:	ret	;@0BB6A

; TRACE_HEX, TRACE_CHAR: CX in hex, and the character AL, written to the trace buffer.
TRACE_HEX:	push	ax	;@0BB6B
	push	cx	;@0BB6C
	xor	ah, ah	;@0BB6D
	mov	al, ch	;@0BB6F
	shr	al, 4	;@0BB71
	call	@@1	;@0BB74
	call	TRACE_CHAR	;@0BB77
	mov	al, ch	;@0BB7A
	call	@@1	;@0BB7C
	call	TRACE_CHAR	;@0BB7F
	mov	al, cl	;@0BB82
	shr	al, 4	;@0BB84
	call	@@1	;@0BB87
	call	TRACE_CHAR	;@0BB8A
	mov	al, cl	;@0BB8D
	call	@@1	;@0BB8F
	call	TRACE_CHAR	;@0BB92
	mov	al, 20h	;@0BB95
	call	TRACE_CHAR	;@0BB97
	pop	cx	;@0BB9A
	pop	ax	;@0BB9B
	ret	;@0BB9C
@@1:	and	al, 0Fh	;@0BB9D
	cmp	al, 9	;@0BB9F
	jg	@@2	;@0BBA1
	add	al, 30h	;@0BBA3
	jmp	@@3	;@0BBA5
@@2:	add	al, 37h	;@0BBA8
@@3:	ret	;@0BBAA
; TRACE_CHAR: the character AL (attribute 78h) written at COMM_TRACE_POS in the trace screen
; buffer, then CX in hex when AH is 1 (TRACE_HEX), and a block (07DBh) at the next position as a
; cursor. The position wraps to 0 past KD_TRACE_SCREEN_END.
TRACE_CHAR:	pushf	;@0BBAB
	push	ds	;@0BBAC
	push	es	;@0BBAD
	push	di	;@0BBAE
	push	bx	;@0BBAF
	mov	ds, word ptr cs:SEL_KERNEL_DATA	;@0BBB0
	mov	es, word ptr cs:SEL_COMM_AREA	;@0BBB5
	mov	di, word ptr es:[COMM_TRACE_POS]	;@0BBBA
	mov	ds, word ptr ds:[TRACE_SCREEN_SEL]	;@0BBBF
	mov	bx, word ptr ds:[KD_TRACE_SCREEN_END]	; DS is already the screen here, so this reads screen memory, not the kernel's data (a bug)	;@0BBC3
	push	ax	;@0BBC7
	mov	ah, 78h	;@0BBC8
	mov	word ptr [di], ax	;@0BBCA
	add	di, 2	;@0BBCC
	cmp	di, bx	;@0BBCF
	jbe	@@1	;@0BBD1
	xor	di, di	;@0BBD3
@@1:	mov	word ptr es:[COMM_TRACE_POS], di	;@0BBD5
	pop	ax	;@0BBDA
	cmp	ah, 1	;@0BBDB
	jne	@@2	;@0BBDE
	call	TRACE_HEX	;@0BBE0
	mov	di, word ptr es:[COMM_TRACE_POS]	;@0BBE3
@@2:	mov	word ptr [di], 7DBh	;@0BBE8
	call	RETURN_EMPTY_3	;@0BBEC
	pop	bx	;@0BBEF
	pop	di	;@0BBF0
	pop	es	;@0BBF1
	pop	ds	;@0BBF2
	popf	;@0BBF3
	ret	;@0BBF4

; COPY_BYTES, FILL_BYTES: CX bytes copied from DS:SI to ES:DI (or filled with AX), words first,
; then an odd byte; CX is 0 at the end.
COPY_BYTES:	push	cx	;@0BBF5
	shr	cx, 1	;@0BBF6
	cld	;@0BBF8
	rep movsw	;@0BBF9
	nop	;@0BBFB
	pop	cx	;@0BBFC
	and	cx, 1	;@0BBFD
	rep movsb	;@0BC00
	nop	;@0BC02
	ret	;@0BC03
; FILL_BYTES: CX bytes at ES:DI filled with AX (words, then a byte).
FILL_BYTES:	push	cx	;@0BC04
	shr	cx, 1	;@0BC05
	cld	;@0BC07
	rep stosw	;@0BC08
	nop	;@0BC0A
	pop	cx	;@0BC0B
	and	cx, 1	;@0BC0C
	rep stosb	;@0BC0F
	nop	;@0BC11
	ret	;@0BC12
KCODE	ends

KBSS	segment para public 'BSS'
KBSS	ends
	end	start
