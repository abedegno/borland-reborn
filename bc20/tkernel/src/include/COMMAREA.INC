; The communication area: the memory the driver, in real mode, and the kernel, in protected mode,
; share (the driver's segment COMM_SEG, the kernel's selector 28h). First its fields, then the
; request packets the two send each other, with the numbers of the requests.
; The driver's SS while the kernel runs (ENTER_PROTECTED, CALL_PROTECTED save it, MACHINE_INIT's
; return path reloads it).
COMM_DRIVER_SS	equ	0
COMM_DRIVER_SP	equ	2	; The driver's SP, with COMM_DRIVER_SS.
COMM_KERNEL_SS	equ	4	; The kernel's SS while SWITCH_TO_DRIVER has the driver work in real mode.
COMM_KERNEL_SP	equ	6	; The kernel's SP, with COMM_KERNEL_SS.
; The kernel's re-entry offset (KERNEL_REENTRY: its stack restored and an iret), from the word at
; +16 of its start table (SET_COMM_ADDRESSES overwrites the PARAM_KERNEL_IP MACHINE_INIT puts there);
; ENTER_PROTECTED patches it into PROTECTED_RETURN's far jump, and VCPI_REENTER_KERNEL jumps to it.
COMM_KERNEL_ENTRY	equ	8
; Communication area flag cleared at start and set to 1 once the kernel's TSS is loaded.
COMM_PROTECTED_READY	equ	0Ah
; The offset in selector 118h of the driver's protected-mode return path (set by
; MACHINE_INIT), patched into the kernel's jump at DRIVER_SWITCH_JUMP+1 (SET_DRIVER_JUMP).
COMM_DRIVER_PM_ENTRY	equ	0Bh
; Segment of the driver's GDT segment (DRV_GDT), base of descriptors 8 and D0h (high word 0).
COMM_GDT_SEG	equ	0Dh
; Segment of the communication area itself (COMM_SEG), base of descriptors 28h and 10h.
COMM_SELF_SEG	equ	11h
; Segment of PM_STACK_SEG, base of descriptor 68h, the stack MACHINE_INIT's return path runs on.
COMM_PM_STACK_SEG	equ	15h
; Segment of the driver code that holds SHL_32_C and MACHINE_INIT, base of code descriptors 118h and
; 120h.
COMM_DRIVER_CODE_SEG	equ	19h
; Paragraph (linear address / 16) of the kernel's IDT (KIDT), base of descriptors 60h and D8h.
COMM_IDT_BASE	equ	21h
; Paragraph of the kernel's data (KDATA), descriptor 38h; its size is COMM_KSTUB_BASE less this.
COMM_KDATA_BASE	equ	25h
COMM_KSTACK_SEG	equ	29h	; Segment of KSTACK_SEG, base of descriptor 90h, the kernel's start-up stack.
COMM_KSTUB_BASE	equ	2Dh	; Paragraph of KSTUBS (INT_STUBS), descriptors 100h, 108h, 110h and 58h.
COMM_KCODE_BASE	equ	31h	; Paragraph of the kernel's code (KCODE), descriptors 20h, 48h, 88h, A0h and 80h.
; Paragraph of the kernel's code's end (KBSS), the limit of descriptors 48h, 88h and A0h.
COMM_KCODE_END	equ	39h
COMM_KSTUB_END	equ	3Dh	; Paragraph of KSTUBS' end (KCODE), the limit of descriptors 100h to 110h and 58h.
; Linear address of the driver's GDT segment (COMM_GDT_SEG times 16), used by READ_DESCRIPTOR.
COMM_GDT_LINEAR	equ	41h
COMM_VCPI_ENTRY	equ	49h	; The VCPI server's protected-mode entry offset (DE01h), a dword.
; Selector half of the VCPI far entry at 49h in COMM_SEG, nonzero when the driver runs under VCPI.
VCPI_ENTRY_SELECTOR	equ	4Dh
COMM_FPU_PRESENT	equ	4Fh	; 1 when DRIVER_INIT found a coprocessor; the kernel then sets MSW's MP bit.
; The machine status word saved by CALL_PROTECTED and PROTECTED_START before entering protected
; mode; MACHINE_INIT puts its MP and EM bits back.
COMM_REAL_MSW	equ	50h
COMM_PM_MSW	equ	52h	; The machine status word the kernel had when it called the driver (MACHINE_INIT).
; LOAD_PX_IMAGE: offset in the program's descriptor table of its last segment of type 0 (bits 4 and
; 5 of the descriptor's last word, inferred: the data segment).
COMM_EXEC_DATA_DESC	equ	59h
; LOAD_PX_IMAGE: offset in the descriptor table of the segment given the program's 100h-byte PSP.
COMM_EXEC_PSP_DESC	equ	5Bh
; LOAD_PX_IMAGE: linear address of the last byte of the COMM_EXEC_DATA_DESC segment.
COMM_EXEC_DATA_END	equ	5Dh
; Set by the driver's INT 23h handler (INT23_HOOK) on a Ctrl-C during a tracked DOS call; the
; kernel's INT21_PM_HANDLER takes and clears it, then ends the program or calls the task's INT 23h
; handler.
COMM_DOS_CALL_PENDING	equ	61h
COMM_BASE_PACKET_SLOT	equ	62h	; The driver's next packet slot (SELECT_PACKET: 0 or 1).
; Where GET_PACKET's search of the kernel's packets (5 to 0Eh) starts; moves through 5 to 7 for
; flags with bit 0 set, reset to 5 otherwise.
COMM_KERNEL_PACKET_SLOT	equ	63h
; Cleared by KSERVE_RUN_TASK; set to 1 when a program is stopped (the kernel's STOP_PROGRAM), 2 when
; one is stopped again meanwhile (then the driver is switched to); the driver's QUEUE_PACKET tests
; 2.
COMM_STOPPING	equ	64h
; SAVE_TASK_STATE: the faulting task's error code (or the AX a handler without one pushed in its
; place).
COMM_TRAP_CODE	equ	6Dh
; The memory top put in a new PSP when the task's byte 33h is set (else COMM_EXT_MEM_TOP).
COMM_REAL_MEM_TOP	equ	6Fh
COMM_BYTE_74	equ	74h	; Set to FFh by COMM_AREA_INIT; not read by this program.
COMM_BYTE_78	equ	78h	; Set to AAh by COMM_AREA_INIT; not read by this program.
COMM_COPY_LINEAR_LO	equ	79h	; Low word of the linear source address of a copy (RT_READ, RT_WRITE).
COMM_COPY_LINEAR_HI	equ	7Bh	; High word of the linear source address of a copy (RT_READ, RT_WRITE).
; Why the program stopped: 100h plus the exception number, 15h, 16h, 1Eh and 1 for the kernel's own
; reasons; the driver reads it.
COMM_EXIT_REASON	equ	7Dh
; The new program's command tail: a word count, then the text.
COMM_COMMAND_TAIL	equ	7Fh
COMM_COPY_DEST_SEG	equ	0FFh	; Real mode segment of the copy request's destination.
COMM_COPY_DEST_OFF	equ	101h	; Offset of the copy request's destination.
COMM_COPY_COUNT	equ	103h	; Byte count of the copy request.
; The bind record IDENTIFY_PROGRAM reads from an MZ file's header, 200h bytes before its end
; ((header paragraphs - 20h) times 16): 'AI', compared as 4941h.
COMM_BIND_RECORD	equ	105h
; Dword at +0Ch of the bind record: the bound program's place in the file, FFFFFFFFh for none.
COMM_BIND_PROGRAM_POS	equ	111h
; Nonzero for 386 task state segments (the LDT selector at 60h, packets of 182h bytes); this kernel
; clears it.
COMM_TSS386	equ	116h
; Count of packets GET_PACKET took with flags bit 0 set (all of them in this kernel: 1 or 5).
COMM_ODD_PACKETS	equ	118h
; Eight dwords the base sets and reads by number (SVC_SET_VALUE, SVC_GET_VALUE); not used by the
; kernel.
COMM_VALUES	equ	11Ch
COMM_VALUES_2	equ	13Ch	; Four more such dwords (numbers 0, 2 and 3: SVC_SET_VALUE_2, SVC_GET_VALUE_2).
COMM_CURRENT_INT	equ	14Ch	; The interrupt being served (21h, 13h).
; The error of the last program load or exec request (a DOS error, or the kernel's 8, 9, 0Dh, 1Eh),
; returned by SVC_GET_LAST_ERROR; also the exit code (the AL word) of a top-level program's INT 21h
; 4Ch (INT21_00_4C_TERMINATE).
COMM_LOAD_ERROR	equ	14Dh
; Offset in the screen buffer of the next trace character (TRACE_CHAR, LINEAR_TO_SEGMENTED).
COMM_TRACE_POS	equ	14Fh
; Count of packets GET_PACKET took with flags bit 0 clear (none in this kernel).
COMM_EVEN_PACKETS	equ	151h
; Paragraph number of the end of extended memory (ADD_EXT_MEMORY_REGION: KD_EXT_MEMORY_BASE plus
; size, over 16).
COMM_EXT_MEM_TOP	equ	15Bh
; The communication area's DOS block pointer (ADD_EXT_MEMORY_REGION; GET_DOS_BLOCK, SET_DOS_BLOCK).
COMM_DOS_BLOCK	equ	15Fh
; The page directory's physical address, the CR3 the VCPI mode switch loads (VCPI_INIT).
COMM_VCPI_CR3	equ	16Bh
SAVED_GDTR	equ	16Fh	; GDT register saved with sgdt in COMM_SEG before leaving protected mode.
COMM_GDT_ALIAS_SEL	equ	17Bh	; Set to 8, the GDT alias selector, at start; returned by SVC_GET_GDT_ALIAS.
COMM_CLIENT_TSS	equ	181h	; TSS selector of the client task (the program the kernel runs).
COMM_KERNEL_TSS	equ	183h	; TSS selector of the kernel's own task, set at start after ltr.
; TSS selector of the task whose state is in the coprocessor, 0 for none (INT07_FPU_SWITCH_HANDLER).
COMM_FPU_OWNER	equ	185h
; Nonzero makes READ_DESCRIPTOR take a selector as a real-mode segment (a descriptor of base
; value*16, limit FFFFh) instead of reading its descriptor from the GDT or the task's LDT;
; SVC_READ_LINEAR, SVC_WRITE_LINEAR and CHECK_HANDLE clear it while they work, the kernel only
; clears it, and nothing sets it.
COMM_MAP_LOCK	equ	187h
; The coprocessor DETECT_FPU found: 0 none, 11Fh (287) or 183h (387); INT07_FPU_SWITCH_HANDLER
; switches it between tasks only when nonzero.
COMM_FPU_SWITCHING	equ	189h
COMM_AREA_SEL	equ	18Fh	; Set to 28h, the communication area's selector, at start.
; IDENTIFY_PROGRAM: the kind of program file found: FFh before (and on an error), 1 not known, 5
; 'PX', 6 YO (.YO or 'YO'), 7 a .EXE name with COMM_PROGRAM_POS, 8 .EXX or 'XX'; 4 is tested
; (IDENTIFY_PROGRAM (*1), INT21_4B_EXEC (*1)) but never set.
COMM_PROGRAM_TYPE	equ	195h
COMM_PROGRAM_HANDLE	equ	197h	; DOS handle of the program file being loaded.
COMM_EXEC_PSP_SEL	equ	199h	; Selector of the new program's PSP.
COMM_EXEC_BYTES_LEFT	equ	1A9h	; LOAD_PX_IMAGE: bytes of the image still to read, in pieces of up to 8000h.
COMM_PROGRAM_NAME	equ	1ADh	; The file name of the program to load, ending in a 0 byte.
COMM_EXE_HEADER	equ	1EDh	; A program file's EXE header ('MZ'; its header size at +8).
COMM_EXEC_PSP_BASE	equ	211h	; Linear base of the new program's PSP.
COMM_EXEC_ENV_SEL	equ	21Dh	; Selector of the new program's environment.
COMM_EXEC_ENV_BASE	equ	21Fh	; Linear base of the new program's environment.
; Place in the file of the program's image (its YO header), set by the base (SVC_EXEC) or
; IDENTIFY_PROGRAM.
COMM_PROGRAM_POS	equ	223h
COMM_DESQVIEW	equ	22Ch	; 1 when DESQview is present (SVC_EXEC).
COMM_VIDEO_BUFFER	equ	22Dh	; Far pointer to the video buffer (offset, segment).
COMM_VIDEO_LINEAR	equ	231h	; Linear address of the video buffer.
; The kernel's task register, saved by MACHINE_INIT's return path and loaded again by
; SWITCH_TO_DRIVER.
COMM_SAVED_TR	equ	235h
COMM_SAVED_LDTR	equ	237h	; The kernel's LDT register, saved and loaded with COMM_SAVED_TR.
COMM_PACKET_BUSY	equ	243h	; A byte per packet, nonzero while it is in use.
COMM_BUFFER_BUSY	equ	252h	; A byte per shared buffer, nonzero while it is in use.
COMM_ANSWER_TAIL	equ	254h	; Where the driver puts the next answer in COMM_ANSWER_QUEUE (QUEUE_PACKET).
COMM_ANSWER_HEAD	equ	255h	; Where the kernel takes the next answer (TAKE_ANSWER).
COMM_ANSWER_QUEUE	equ	256h	; 16 packet numbers: the answers from the base.
; Where the kernel puts its next request in COMM_REQUEST_QUEUE (QUEUE_FOR_BASE).
COMM_REQUEST_TAIL	equ	266h
COMM_REQUEST_HEAD	equ	267h	; Where the driver takes the next request (UNQUEUE_PACKET).
COMM_REQUEST_QUEUE	equ	268h	; 16 packet numbers: the kernel's requests to the base.

; PACKET: a request packet in the communication area (COMM_PACKETS, D8h bytes each), passed between
; the kernel and the base (the driver) through the two queues; ES:DI points at it.
PACKET	struc
PK_NUMBER	db	?	; its number, the index of its address in PACKET_ADDRESSES
PK_FLAGS	db	?	; PF_*
; the driver puts the caller's BP here for KRQ_INTERRUPT (M2, REFLECTORS);
; CALL_TASK_HANDLER (*1) loads it; read by UNKNOWN_BASE_REQUEST and not used
PK_BP	dw	?
PK_BUFFER	db	?	; the shared buffer attached (FFh none; 80h set: the packet's own PK_DATA)
PK_BUFFER2	db	?	; the second buffer
PK_REQUEST	dw	?	; the request (RQ_*, KRQ_*)
PK_FUNCTION	dw	?	; its function or argument
PK_AX	dw	?	; the registers passed and given back
PK_BX	dw	?
PK_CX	dw	?
PK_DX	dw	?
PK_SI	dw	?
PK_DI	dw	?
PK_REG_FLAGS	dw	?	; the flags (carry) given back
PK_DATA	db	0C0h dup (?)	; the packet's own data area
PACKET	ends

; Requests from the kernel to the driver (PK_REQUEST), the index into the driver's REQUEST_TABLE.
RQ_TEST	equ	1	; answered as RQ_UNSUPPORTED; never sent
RQ_UNSUPPORTED	equ	3	; not sent: PK_REQUEST of an answer when the request is not supported
RQ_DOS_CALL	equ	4	; a DOS call for the kernel; PK_FUNCTION is one of DF_*
RQ_CALL_VECTOR	equ	9	; the real mode vector at 0:PK_FUNCTION called; never sent
RQ_REFLECT_IRQ	equ	0Bh	; an interrupt given to its real mode handler; PK_FUNCTION is the number times 4
RQ_INTERRUPT	equ	0Dh	; INT PK_FUNCTION with the registers in the packet, which come back
RQ_INTERRUPT_ONLY	equ	0Eh	; the same; nothing comes back
RQ_PORT_IO	equ	0Fh	; an I/O instruction done in real mode
RQ_READ_MEMORY	equ	10h	; PK_CX bytes at linear PK_AX:PK_BX read into the buffer
RQ_WRITE_MEMORY	equ	11h	; the buffer written there
RQ_KEYBOARD	equ	12h	; INT 16h
RQ_COPY_MEMORY	equ	13h	; a copy between two places below 1M; PK_FUNCTION is one of CM_*
RQ_SLOT	equ	19h	; a loaded module: PK_FUNCTION 1 calls it, 2 closes it
RQ_WRITE_STRING	equ	1Eh	; INT PK_FUNCTION with ES:BP the buffer (INT 10h function 13h)
RQ_HOOK_VECTORS	equ	1Fh	; PK_FUNCTION 0 hooks the driver's vectors, 1 gives them back
RQ_REAL_PSP	equ	20h	; PK_FUNCTION 1 makes a real mode PSP, 2 ends it
RQ_MOUSE	equ	21h	; INT 33h; PK_FUNCTION is one of MF_*
RQ_INTERRUPT_BUFFER	equ	23h	; INT PK_FUNCTION with ES:DX the buffer
RQ_INTERRUPT_ES_BP	equ	25h	; INT PK_FUNCTION; ES and BP come back in PK_SI and PK_DI; never sent
RQ_DISK	equ	26h	; INT 13h with ES:BX the buffer
RQ_TRACE	equ	28h	; a trace message (TRACE_MESSAGE); PK_FUNCTION is its number
RQ_SECTOR_SIZE	equ	29h	; the bytes per sector of drive PK_AX
RQ_DOS_EXEC	equ	2Ah	; a real mode program run (DOS function 4Bh)
; Requests from the driver to the kernel, the index into the kernel's BASE_REQUEST_TABLE.
; an interrupt that came in real mode, given to the task's handler; PK_FUNCTION is the number times
; 4
KRQ_INTERRUPT	equ	5
; the table of named values: PK_FUNCTION 0 adds a name, 1 sets its value, 2 gets it, 3 deletes it
KRQ_NAMED_VALUE	equ	8
KRQ_RUN_TASK	equ	1Ah	; the client task; PK_FUNCTION is one of RT_*
KRQ_END_TASK	equ	1Ch	; another task ended and the current one made to return
KRQ_PROGRAM_COUNT	equ	1Dh	; PK_FUNCTION 1: the number of programs running
KRQ_CALL_HANDLER	equ	22h	; a protected mode callback, by its number in PK_FUNCTION
; RQ_DOS_CALL's functions (PK_FUNCTION), the index into the driver's DOS_CALL_TABLE: which registers
; and buffers go with the DOS call. In brackets the DOS functions sent this way.
DF_UNSUPPORTED	equ	0	; always answered as RQ_UNSUPPORTED
DF_PRINT_STRING	equ	1	; function 09h: the buffer printed
DF_REGS_IN	equ	2	; AX to DX passed, nothing comes back
DF_REGS	equ	3	; AX to DX passed and given back
DF_LOCK	equ	4	; the same with SI and DI (5Ch)
DF_EXT_ERROR	equ	5	; AX to DX, with DS and SI kept over the call (59h)
DF_SET_VECTOR	equ	6	; a real mode vector taken over or given back
DF_EXT_COUNTRY	equ	7	; ES:DI is the buffer (65h)
DF_TWO_BUFFERS	equ	8	; DS:SI and DS:DI are the two buffers; never sent
DF_BUFFER	equ	9	; DS:DX is the buffer
DF_GET_CWD	equ	0Ah	; DS:SI is the buffer (47h)
DF_RENAME	equ	0Bh	; DS:DX and ES:DI are the two buffers (56h)
DF_COUNTRY	equ	0Ch	; as DF_BUFFER, and the case map routine's address is kept (38h)
DF_CASE_MAP	equ	0Dh	; that routine called
DF_SET_PRINTER	equ	0Eh	; DS:SI is the buffer (5E02h)
DF_GET_PRINTER	equ	0Fh	; ES:DI is the buffer (5E03h)
DF_REDIRECTION	equ	10h	; DS:SI and ES:DI are the two buffers (5Fh)
DF_FIND_FIRST	equ	11h	; DS:DX is the buffer, the second one the disk transfer area (4Eh)
DF_FIND_NEXT	equ	12h	; the second buffer is the disk transfer area (4Fh)
DF_FCB	equ	13h	; DS:DX is the buffer, an FCB
DF_FCB_DTA	equ	14h	; the same, and the second buffer is the disk transfer area
DF_PARSE_NAME	equ	15h	; the second buffer parsed into the first, an FCB (29h)
DF_DRIVE_INFO	equ	16h	; the byte at DS:BX comes back in PK_SI (1Bh, 1Ch)
DF_SEGMENT	equ	17h	; ES is PK_CX (49h, 4Ah)
DF_INTERRUPT_REGS	equ	18h	; INT PK_AX with all registers from an INT_REGS in the buffer
DF_LOAD_SLOT	equ	19h	; the module named in the buffer found or loaded
DF_BLOCK_IO	equ	1Ch	; DS is PK_SI (3Fh, 40h)
; KRQ_RUN_TASK's functions.
RT_RESET	equ	2	; nothing to do: the kernel only answers (sent once at the driver's start)
RT_LOAD	equ	3	; a program loaded
RT_RUN	equ	4	; the client task run on
RT_STEP	equ	5	; the same for one instruction (trap flag set)
RT_READ	equ	6	; memory copied for the driver from a linear address (COMM_COPY_*)
RT_WRITE	equ	7	; and to one
RT_ENVIRONMENT	equ	8	; a piece of the environment copied to the task
RT_DESTROY	equ	9	; the client task ended
; RQ_MOUSE's functions.
MF_SET_HANDLER	equ	0	; the event handler set or put back
MF_CALL_BUFFER	equ	1	; INT 33h with ES:DX the buffer, which is not copied back
MF_REMOVE_HANDLER	equ	2	; no event handler any more
MF_CALL	equ	3	; INT 33h, nothing comes back
MF_CALL_STATE	equ	4	; INT 33h with ES:DX the buffer, whose contents come back
; RQ_COPY_MEMORY's functions.
CM_MOVE	equ	0	; in the direction that is safe when the two overlap
CM_BYTES_UP	equ	1	; PK_SI bytes, upwards
CM_BYTES_DOWN	equ	2	; PK_SI bytes, downwards
CM_WORDS_UP	equ	3	; PK_SI words, upwards
CM_WORDS_DOWN	equ	4	; PK_SI words, downwards
; PK_FLAGS.
PF_REQUEST	equ	1	; a request that wants an answer
PF_ANSWERED	equ	2	; the answer
PF_KEEP	equ	4	; kept by the sender after the answer (else the waiting routine frees it)
PF_CRITICAL	equ	8	; the DOS call is to be given up on a critical error or Ctrl-C
PF_ABANDONED	equ	10h	; set by the driver when it was
