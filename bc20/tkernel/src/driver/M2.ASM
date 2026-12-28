	.286p
	locals
; SVC_ARG1 to SVC_ARG10: the word arguments of the far services (SVC_TABLE), which are called
; with a frame: BP pushed after the far return address, the first argument at BP+6.
SVC_ARG1	equ	6
SVC_ARG2	equ	8
SVC_ARG3	equ	0Ah
SVC_ARG4	equ	0Ch
SVC_ARG5	equ	0Eh
SVC_ARG6	equ	10h
SVC_ARG7	equ	12h
SVC_ARG8	equ	14h
SVC_ARG9	equ	16h
SVC_ARG10	equ	18h
; TM_NUMBER, TM_ARG_BYTES: the two words a TRACE_MESSAGE call reserves below its arguments and
; writes through BP: the message number, and the bytes of arguments pushed before (0 or 2).
TM_NUMBER	equ	2
TM_ARG_BYTES	equ	4
; The fields this module names by equ, by where they are (the word after the semicolon):
;   COMM_AREA: the communication area shared with the driver (the kernel's selector 28h, the driver's COMM_SEG)
;   BIOS_DATA: the BIOS data (segment 40h)
;   LOW_MEMORY: the interrupt vectors and BIOS data in low memory
;   BIOS_ROM: the BIOS ROM (F000h)
;   DRIVER_DATA: the driver's data (DRV_DATA)
;   DRIVER_VARS: the driver's data (DRV_DATA)
;   DRIVER_HEADER: the driver's code segment, from its header
;   DRIVER_PM_CODE: the segment of SHL_32_C (the driver code MACHINE_INIT is in)
;   DRIVER_STRINGS: the driver's messages segment
;   RECORD: a record named in the comment
VCPI_ENTRY_SELECTOR	equ	4Dh	; COMM_AREA: Selector half of the VCPI far entry at 49h, nonzero when the driver runs under VCPI.
COMM_FPU_PRESENT	equ	4Fh	; COMM_AREA: 1 when DRIVER_INIT found a coprocessor; the kernel then sets MSW's MP bit.
COMM_DOS_CALL_PENDING	equ	61h	; COMM_AREA: Set by the driver's INT 23h handler (0425F, in DOS_CALL_TRACKED) on a Ctrl-C during a tracked DOS call; the kernel's INT21_PM_HANDLER takes and clears it, then ends the program or calls the task's INT 23h handler.
COMM_BASE_PACKET_SLOT	equ	62h	; COMM_AREA: The driver's next packet slot (SELECT_PACKET: 0 or 1).
COMM_STOPPING	equ	64h	; COMM_AREA: Cleared by RUN_TASK_REQUEST; set to 1 when a program is stopped (the kernel's STOP_PROGRAM), 2 when one is stopped again meanwhile (then the driver is switched to); the driver's QUEUE_PACKET tests 2.
COMM_COPY_LINEAR_LO	equ	79h	; COMM_AREA: Low word of the linear source address for the copy request 6.
COMM_COPY_LINEAR_HI	equ	7Bh	; COMM_AREA: High word of the linear source address for the copy request 6.
COMM_EXIT_REASON	equ	7Dh	; COMM_AREA: Why the program stopped: 100h plus the exception number, 15h, 16h, 1Eh and 1 for the kernel's own reasons; the driver reads it.
COMM_COPY_DEST_SEG	equ	0FFh	; COMM_AREA: Real mode segment of the copy request's destination.
COMM_COPY_DEST_OFF	equ	101h	; COMM_AREA: Offset of the copy request's destination.
COMM_COPY_COUNT	equ	103h	; COMM_AREA: Byte count of the copy request.
COMM_TSS386	equ	116h	; COMM_AREA: Nonzero for 386 task state segments (the LDT selector at 60h, packets of 182h bytes); this kernel clears it.
COMM_VALUES	equ	11Ch	; COMM_AREA: Eight dwords the base sets and reads by number (SVC_SET_VALUE, SVC_GET_VALUE); not used by the kernel.
COMM_VALUES_2	equ	13Ch	; COMM_AREA: Four more such dwords (numbers 0, 2 and 3: SVC_SET_VALUE_2, SVC_GET_VALUE_2).
COMM_LOAD_ERROR	equ	14Dh	; COMM_AREA: The error of the last program load or exec request (a DOS error, or the kernel's 8, 9, 0Dh, 1Eh), returned by SVC_GET_LAST_ERROR; also the exit code (the AL word) of a top-level program's INT 21h 4Ch (INT21_00_4C_TERMINATE).
COMM_TRACE_POS	equ	14Fh	; COMM_AREA: Offset in the screen buffer of the next trace character (TRACE_CHAR, LINEAR_TO_SEGMENTED).
COMM_GDT_ALIAS_SEL	equ	17Bh	; COMM_AREA: Set to 8, the GDT alias selector, at start; returned by SVC_GET_GDT_ALIAS.
COMM_CLIENT_TSS	equ	181h	; COMM_AREA: TSS selector of the client task (the program the kernel runs).
COMM_MAP_LOCK	equ	187h	; COMM_AREA: Nonzero makes READ_DESCRIPTOR take a selector as a real-mode segment (a descriptor of base value*16, limit FFFFh) instead of reading its descriptor from the GDT or the task's LDT; SVC_READ_LINEAR, SVC_WRITE_LINEAR and CHECK_HANDLE clear it while they work, the kernel only clears it, and nothing sets it.
COMM_PROGRAM_POS	equ	223h	; COMM_AREA: Place in the file of the program's image (its YO header), set by the base (SVC_EXEC) or IDENTIFY_PROGRAM.
COMM_DESQVIEW	equ	22Ch	; COMM_AREA: 1 when DESQview is present (SVC_EXEC).
COMM_VIDEO_BUFFER	equ	22Dh	; COMM_AREA: Far pointer to the video buffer (offset, segment).
COMM_VIDEO_LINEAR	equ	231h	; COMM_AREA: Linear address of the video buffer.
COMM_PACKET_BUSY	equ	243h	; COMM_AREA: A byte per packet, nonzero while it is in use.
COMM_BUFFER_BUSY	equ	252h	; COMM_AREA: A byte per shared buffer, nonzero while it is in use.
COMM_ANSWER_TAIL	equ	254h	; COMM_AREA: Where the driver puts the next answer in COMM_ANSWER_QUEUE (QUEUE_PACKET).
COMM_ANSWER_QUEUE	equ	256h	; COMM_AREA: 16 packet numbers: the answers from the base.
COMM_REQUEST_TAIL	equ	266h	; COMM_AREA: Where the kernel puts its next request in COMM_REQUEST_QUEUE (QUEUE_FOR_BASE).
COMM_REQUEST_HEAD	equ	267h	; COMM_AREA: Where the driver takes the next request (UNQUEUE_PACKET).
COMM_REQUEST_QUEUE	equ	268h	; COMM_AREA: 16 packet numbers: the kernel's requests to the base.
FMR_EXT_MEMORY	equ	1	; BIOS_DATA: 40h:1 on an FM-R (machine flag 4): the extended memory size in units of 128K, lowered by the kernel's size (inferred).
IVT_INT15_OFFSET	equ	54h	; LOW_MEMORY: Offset word of the INT 15h vector.
IVT_INT15_SEGMENT	equ	56h	; LOW_MEMORY: Segment word of the INT 15h vector.
IVT_INT19_SEG	equ	66h	; LOW_MEMORY: 0:66h, INT 19h's segment, where a VDISK keeps its header.
IVT_INT2F_SEGMENT	equ	0BEh	; LOW_MEMORY: Segment word of the INT 2Fh vector, checked against the driver's code segment.
IVT_INT40_SEGMENT	equ	102h	; LOW_MEMORY: Segment word of the INT 40h vector, scanned for a conflicting disk cache.
IVT_INT41_OFFSET	equ	104h	; LOW_MEMORY: Offset word of the INT 41h vector, pointed into the driver.
IVT_INT41_SEGMENT	equ	106h	; LOW_MEMORY: Segment word of the INT 41h vector.
IVT_INT46_OFFSET	equ	118h	; LOW_MEMORY: Offset word of the INT 46h vector, pointed into the driver.
IVT_INT46_SEGMENT	equ	11Ah	; LOW_MEMORY: Segment word of the INT 46h vector.
BIOS_ROM_HP_MODEL	equ	63h	; BIOS_ROM: F000:63h: the byte compared with 41h after the HP signature (inferred: the model).
BIOS_ROM_HP_ID	equ	0F8h	; BIOS_ROM: F000:F8h: 'HP' (5048h) in a Hewlett-Packard BIOS (inferred).
CACHE_FLUSH_READ_1	equ	8000h	; BIOS_ROM: An address only read, twice with CACHE_FLUSH_READ_2 (inferred: to flush a cache).
CACHE_FLUSH_READ_2	equ	0E000h	; BIOS_ROM: The other such address.
BIOS_ROM_TAIL	equ	0FFF4h	; BIOS_ROM: F000:FFF4h: a word of the BIOS date, read before and after the flush reads to see whether it changes (inferred: a shadow RAM test).
MOVE_SRC_BASE	equ	MOVE_SRC_DESC+2	; DRIVER_DATA: Base of the source descriptor (10h) of the INT 15h block move GDT at the start of DRIVER_DATA.
MOVE_DST_BASE	equ	MOVE_DST_DESC+2	; DRIVER_DATA: Base of the destination descriptor (18h); its third byte is at +2.
INFO_BLOCK_SEG	equ	COMM_AREA_SEG	; DRIVER_DATA: Segment of the COMM_SEG information block handed to the kernel.
PM_DATA_SEGMENT	equ	COMM_AREA_SEG	; DRIVER_DATA: Real mode segment of the protected mode data area COMM_SEG, stored by DRIVER_INIT.
EXT_MEMORY_METHOD	equ	PARAM_BLOCK+7	; DRIVER_DATA: Bits choosing how extended memory is found, 10h meaning XMS. (DRV_DATA:A8h)
PARAM_SYSTEM_FLAGS	equ	PARAM_BLOCK+7	; DRIVER_DATA: Parameter block flags for the memory method: 10h XMS, 4 FMR, 60h no extended memory. (DRV_DATA:A8h)
PARAM_KERNEL_IP	equ	PARAM_BLOCK+13h	; DRIVER_DATA: Parameter block entry offset of the loaded kernel. (DRV_DATA:B4h)
PARAM_KERNEL_CS	equ	PARAM_BLOCK+15h	; DRIVER_DATA: Parameter block entry segment of the loaded kernel. (DRV_DATA:B6h)
PARAM_KERNEL_SEG	equ	PARAM_BLOCK+17h	; DRIVER_DATA: Parameter block segment of the DOS block holding the kernel image. (DRV_DATA:B8h)
PARAM_KERNEL_PARAS	equ	PARAM_BLOCK+19h	; DRIVER_DATA: Parameter block size of the kernel image in paragraphs. (DRV_DATA:BAh)
PARAM_TSS386_1	equ	PARAM_BLOCK+21h	; DRIVER_DATA: The parameter block's byte at KD 21h, set to COMM_TSS386 by SVC_INIT. (DRV_DATA:C2h)
PARAM_TSS386_2	equ	PARAM_BLOCK+25h	; DRIVER_DATA: The parameter block's byte at KD 25h, set to COMM_TSS386 by SVC_INIT. (DRV_DATA:C6h)
PARAM_LOAD_HIGH	equ	PARAM_BLOCK+33h	; DRIVER_DATA: Parameter block flag asking for the kernel image to be moved into extended memory. (DRV_DATA:D4h)
LOW_MEMORY_FALLBACK	equ	PARAM_BLOCK+34h	; DRIVER_DATA: Set when the kernel pool must come from conventional memory. (DRV_DATA:D5h)
PARAM_CONV_POOL	equ	PARAM_BLOCK+34h	; DRIVER_DATA: Set when no extended memory was found and the pool was taken from conventional memory. (DRV_DATA:D5h)
PARAM_POOL_NEXT	equ	PARAM_BLOCK+46h	; DRIVER_DATA: Linear address of the first free byte of the memory pool. (DRV_DATA:E7h)
POOL_NEXT	equ	PARAM_BLOCK+46h	; DRIVER_DATA: Next free linear address in the kernel memory pool, low word. (DRV_DATA:E7h)
PARAM_POOL_BASE	equ	PARAM_BLOCK+57h	; DRIVER_DATA: Linear base address of the memory pool given to the kernel. (DRV_DATA:F8h)
POOL_BASE	equ	PARAM_BLOCK+57h	; DRIVER_DATA: Linear base of the kernel memory pool, low word. (DRV_DATA:F8h)
PARAM_POOL_SIZE	equ	PARAM_BLOCK+5Bh	; DRIVER_DATA:  (DRV_DATA:FCh)
POOL_SIZE	equ	PARAM_BLOCK+5Bh	; DRIVER_DATA: Size in bytes of the kernel memory pool, low word. (DRV_DATA:FCh)
PARAM_LOW_MEM_KB	equ	PARAM_BLOCK+62h	; DRIVER_DATA: The parameter block's conventional memory wanted, in kilobytes (KD 62h; inferred). (DRV_DATA:103h)
PARAM_LOW_MEM_LEAVE	equ	PARAM_BLOCK+64h	; DRIVER_DATA: The parameter block's kilobytes of conventional memory left to DOS (KD 64h; inferred). (DRV_DATA:105h)
LOW_MEM_BLOCK_SEG	equ	PARAM_BLOCK+66h	; DRIVER_DATA: Segment of the conventional memory block taken. (DRV_DATA:107h)
LOW_MEM_BLOCK_KB	equ	PARAM_BLOCK+68h	; DRIVER_DATA: Kilobytes of conventional memory actually taken. (DRV_DATA:109h)
PARAM_TRACE_SCREEN_SEG	equ	PARAM_BLOCK+8Bh	; DRIVER_DATA: The parameter block's real mode segment of the trace screen (KD 8Bh). (DRV_DATA:12Ch)
PARAM_TRACE_SCREEN_END	equ	PARAM_BLOCK+8Fh	; DRIVER_DATA: The parameter block's last offset for trace characters (KD_TRACE_SCREEN_END). (DRV_DATA:130h)
EXT_FREE_BASE	equ	EXT_MEM_BASE	; DRIVER_VARS: Low word of the linear address where free extended memory starts (after VDISK, XMS block or VCPI pages).
EXT_FREE_SIZE	equ	EXT_MEM_SIZE	; DRIVER_VARS: Low word of the size in bytes of free extended memory.
PACKET_CALLBACK	equ	CLIENT_CALLBACK	; DRIVER_VARS: 
PACKET_CALLBACK_ON	equ	CLIENT_CALLBACK_ON	; DRIVER_VARS: Set when a packet callback is installed.
MACHINE_FLAGS	equ	PARAM_BLOCK+7	; DRIVER_VARS: Machine flags from the parameter block: 10h XMS, 4 PC-98 memory size, 60h FMR without extended memory. (DRV_DATA:A8h)
EXT_KERNEL_TOP	equ	PARAM_BLOCK+46h	; DRIVER_VARS: Low word of the linear end of the kernel image in extended memory. (DRV_DATA:E7h)
EXT_KERNEL_BASE	equ	PARAM_BLOCK+57h	; DRIVER_VARS: Low word of the linear address of the kernel's extended memory area. (DRV_DATA:F8h)
EXT_KERNEL_SIZE	equ	PARAM_BLOCK+5Bh	; DRIVER_VARS: Size in bytes of the kernel's extended memory area, low word or whole dword. (DRV_DATA:FCh)
CONV_POOL_SEG	equ	PARAM_BLOCK+66h	; DRIVER_VARS: Segment of the conventional memory block reserved for the kernel. (DRV_DATA:107h)
CONV_POOL_KB	equ	PARAM_BLOCK+68h	; DRIVER_VARS: Size in kilobytes of the reserved conventional block, 0 when none. (DRV_DATA:109h)
SLOT_EXE_SIGNATURE	equ	MODULE_SLOTS+320h	; DRIVER_HEADER: MZ signature of the 20h byte EXE header read for a module slot.
SLOT_EXE_LAST_PAGE	equ	MODULE_SLOTS+322h	; DRIVER_HEADER: Bytes in the last page field of the module's EXE header.
SLOT_EXE_PAGES	equ	MODULE_SLOTS+324h	; DRIVER_HEADER: Page count field of the module's EXE header.
SLOT_EXE_HDR_PARAS	equ	MODULE_SLOTS+328h	; DRIVER_HEADER: Header size in paragraphs field of the module's EXE header.
SLOT_EXE_IP	equ	MODULE_SLOTS+334h	; DRIVER_HEADER: Initial IP field of the module's EXE header, kept as the slot handler offset.
SLOT_EXE_CS	equ	MODULE_SLOTS+336h	; DRIVER_HEADER: Initial CS field of the module's EXE header, relocated to the slot handler segment.
SLOT_OVL_LOAD_SEG	equ	MODULE_SLOTS+340h	; DRIVER_HEADER: Load segment word of the DOS overlay parameter block used to load a module.
SLOT_OVL_RELOC_SEG	equ	MODULE_SLOTS+342h	; DRIVER_HEADER: Relocation factor word of the DOS overlay parameter block used to load a module.
PM_POOL_BASE	equ	DESCRIPTOR_TEMPLATE	; DRIVER_PM_CODE: In the segment of SHL_32_C: the linear base of the memory pool, a dword (inferred from the copy of PARAM_POOL_BASE).
MCB_OWNER	equ	1	; RECORD: A DOS memory control block's owner PSP.
MCB_SIZE	equ	3	; RECORD: A DOS memory control block's size in paragraphs.
PSP_TERMINATE_OFF	equ	0Ah	; RECORD: Offset of the terminate address in a PSP.
PSP_TERMINATE_SEG	equ	0Ch	; RECORD: Segment of the terminate address in a PSP.
PSP_PARENT_PSP	equ	16h	; RECORD: Parent PSP segment field of a PSP.
BS_VDISK_KB	equ	1Eh	; RECORD: A VDISK boot sector's word at 1Eh, read into the communication area: kilobytes, times 400h a linear address (inferred: the end of the VDISK).
PSP_ENVIRONMENT	equ	2Ch	; RECORD: A PSP's environment segment.
VDISK_HDR_FREE	equ	2Ch	; RECORD: The VDISK header's first free extended memory address (24 bits: a word and the byte at 2Eh).
PSP_STACK	equ	2Eh	; RECORD: The SS:SP DOS keeps in a PSP (SP, then SS).
PSP_COMMAND_TAIL	equ	80h	; RECORD: A PSP's command tail (its length byte).
CI_CASEMAP_OFF	equ	12h	; RECORD: DOS country information (function 38h): the case map routine's offset (REQUEST_37)
CI_CASEMAP_SEG	equ	14h	; RECORD: and its segment

; PACKET: a request packet in the communication area (COMM_PACKETS, D8h bytes each), passed between
; the kernel and the driver through the two queues; ES:DI points at it. (The kernel defines the same.)
PACKET	struc
PK_NUMBER	db	?	; its number, the index of its address in PACKET_ADDRESSES
PK_FLAGS	db	?	; 1 an answer is wanted, 2 answered, 4 kept after the answer, 8 critical, 10h set by the driver for 8
PK_BP	dw	?	; BP: put here for a request from the base (03080), loaded by the kernel's CALL_TASK_HANDLER
PK_BUFFER	db	?	; the shared buffer attached (FFh none; 80h set: the packet's own PK_DATA)
PK_BUFFER_2	db	?	; a second one
PK_REQUEST	dw	?	; the request, the index into REQUEST_TABLE (set to 3 when it is answered as unsupported)
PK_FUNCTION	dw	?	; its subfunction or argument
PK_AX	dw	?	; the registers passed and given back (LOAD_PACKET_REGS, STORE_REGS_TO_PACKET)
PK_BX	dw	?
PK_CX	dw	?
PK_DX	dw	?
PK_SI	dw	?
PK_DI	dw	?
PK_REG_FLAGS	dw	?	; the flags given back
PK_DATA	db	0C0h dup (?)	; the packet's own data area
PACKET	ends

; DEVICE_REQ: the request header DOS passes to a device driver (DEVICE_STRATEGY keeps it in
; DEVICE_REQUEST), with the fields of the read and IOCTL output commands.
DEVICE_REQ	struc
RH_LENGTH	db	?
RH_UNIT	db	?
RH_COMMAND	db	?	; the command, an index into DEVICE_COMMANDS
RH_STATUS	dw	?	; 100h done, 8000h error (with the error number in the low byte)
	db	9 dup (?)
RH_BUFFER	dd	?	; 0Eh: the transfer buffer
RH_COUNT	dw	?	; 12h: the byte count
DEVICE_REQ	ends

; DRIVER_ANSWER: the record the driver fills at ES:DI for an IOCTL output (DEVICE_IOCTL_OUTPUT, DOS 4403h) or
; INT 2Fh function FBA1h (INT2F_HOOK); BX (the buffer's first byte for the IOCTL) picks what.
DRIVER_ANSWER	struc
DA_SIGNATURE	db	4 dup (?)	; 'IABH' (4149h, 4842h)
DA_ENTRY_OFF	dw	?	; 82h: SVC_ENTRY's offset; 84h: PREPARE_REMOVE's result of giving back the hooks (INT 2Fh's: 1 when its vector is not the driver's)
DA_ENTRY_SEG	dw	?	; 82h: its segment; 84h: KERNEL_ENTRY's first word, the resident driver's PSP (M1's REMOVE_RESIDENT_KERNEL frees its environment and block)
DA_KERNEL_SEG	dw	?	; 84h: KERNEL_ENTRY's second word, the DOS block of the kernel overlay (freed by M1)
DA_POOL_SEG	dw	?	; 84h: the conventional block kept for the kernel (CONV_POOL_SEG), 0 for none
DRIVER_ANSWER	ends

; MODULE_SLOT: a slot (19h bytes) of the driver's table of loaded modules at 1920h
; (SLOT_ADDRESS), opened by OPEN_SLOT or LOAD_SLOT_FILE.
MODULE_SLOT	struc
SL_ENTRY	dd	?	; the far entry CALL_SLOT_FROM_PACKET calls for each packet (offset, segment)
SL_WORD_4	dw	?	; OPS_WORD_4 or the SI of the code at 01E8F (meaning not known)
SL_BLOCK_SEG	dw	?	; the DOS block LOAD_SLOT_FILE loaded the module into, freed by CLOSE_SLOT
SL_HANDLER	dd	?	; the handler CALL_SLOT_HANDLER calls (offset, segment; from the module's EXE header)
SL_ES	dw	?	; the ES and DS the entry is called with when SL_FLAGS bit 2 is set
SL_DS	dw	?
SL_NAME	dd	?	; the module's name (offset, segment), compared by FIND_SLOT_BY_NAME
SL_FLAGS	db	?	; bit 0 in use, 1 named (open), 2 SL_ES and SL_DS given, 3 SL_BLOCK_SEG to free
SL_OWNER	dw	?	; the owner CLOSE_OWNER_SLOTS compares
SL_OWNER_HI	dw	?	; with this word 0
MODULE_SLOT	ends

; INT_REGS: a register block in memory: REQUEST_43 loads the registers from it for the interrupt
; it patches into REQUEST_43_INT and stores them back; SVC_CALL_PM_CALLBACK uses the same layout for
; a protected mode callback's registers (without AX, the flags and the segment registers).
INT_REGS	struc
RB_AX	dw	?
RB_BX	dw	?
RB_CX	dw	?
RB_DX	dw	?
RB_FLAGS	dw	?
RB_SI	dw	?
RB_DI	dw	?
RB_DS	dw	?
RB_ES	dw	?
INT_REGS	ends

; MACHINE_RECORD: a record of MACHINE_DB (16 bytes, the MDB macro in M4), which FIND_MACHINE copies
; to PB_MACHINE in the parameter block; STARTUP_CHECKS fills it itself for machines not found.
MACHINE_RECORD	struc
MR_A20_ON	db	?	; the A20 enable method (A20_METHODS in M3; 5 XMS)
MR_A20_OFF	db	?	; the disable method
MR_BYTE_2	db	?	; the way back from protected mode (MACHINE_INIT's return path): 4 clearing PE (386, VCPI), 1 or other a reset with CMOS code 09h, 2 with code 0Ah, 3 code 09h with another frame, 5 the patched BIOS reset (set after the shadow RAM test), 7 the PC-98 reset
MR_BYTE_3	db	?	; bit 1: the IRQ masks saved and put back across the way back; bit 2: all IRQs masked
	db	?
MR_FLAGS	dw	?	; the machine flags: in the parameter block PB_SYSTEM_FLAGS (bit 3 set by STARTUP_CHECKS, 10h XMS)
MR_KEY	dd	?	; the BIOS ROM checksum it is found by
	db	5 dup (?)
MACHINE_RECORD	ends

; PB_*: offsets in the driver's parameter block for the kernel (DRIVER_DATA:A1h, which
; SVC_DATA_AREA returns and STARTUP_CHECKS keeps in CFG_DATA_PTR; the kernel's KD_PARAMS, whose
; offsets are the same; the PARAM_* equates give some as DRIVER_DATA offsets).
PB_MACHINE	equ	2	; the MACHINE_RECORD
PB_SYSTEM_FLAGS	equ	7	; PARAM_SYSTEM_FLAGS (KD_MACHINE_FLAGS), the record's MR_FLAGS
PB_KERNEL_IP	equ	13h	; PARAM_KERNEL_IP: the loaded kernel's entry offset (LOAD_KERNEL)
PB_KERNEL_CS	equ	15h	; PARAM_KERNEL_CS: its entry segment
PB_KERNEL_SEG	equ	17h	; PARAM_KERNEL_SEG: the DOS block holding the kernel image
PB_KERNEL_PARAS	equ	19h	; PARAM_KERNEL_PARAS: the image's size in paragraphs
PB_KERNEL_HANDLE	equ	1Bh	; with PB_KERNEL_LATER set: the open handle of the file the kernel is bound into
PB_KERNEL_POS	equ	1Dh	; with it: the kernel's offset in that file (a dword, BIND_KERNEL_POS)
PB_CPU_386	equ	22h	; KD_QUERY_MODE: 1 on a 386: under VCPI, or when SIDT leaves the base's top byte 0 (a 286 stores FFh there)
PB_LOAD_HIGH	equ	33h	; PARAM_LOAD_HIGH: set when conventional memory is wanted (PB_LOW_MEM_KB nonzero)
PB_KERNEL_LATER	equ	35h	; when set, LOAD_KERNEL does not load the kernel but leaves PB_KERNEL_HANDLE and PB_KERNEL_POS for it to be read later (no option sets it; inferred from LOAD_KERNEL)
PB_VIDEO_KIND	equ	4Dh	; 1 monochrome, 2 colour (INT 11h's video bits), with 4 and 8 added (inferred)
PB_LOW_MEM_KB	equ	62h	; PARAM_LOW_MEM_KB: the conventional memory wanted
PB_WORD_6A	equ	6Ah	; a word kept at most 1FFFh (meaning not known)
PB_TRACE_SCREEN_SEG	equ	8Bh	; PARAM_TRACE_SCREEN_SEG: B000h or B800h by PB_VIDEO_KIND
PB_TRACE_SCREEN_HI	equ	8Dh	; B0h or B8h with it (inferred: the segment's high byte)
PB_TRACE_SCREEN_END	equ	8Fh	; PARAM_TRACE_SCREEN_END: 3FFh or FFFh with it
PB_QUIET	equ	91h	; the QUIET option (CONFIG_OPTIONS), copied to CFG_QUIET

; CONFIG_OPTION: an entry of M1's CONFIG_OPTIONS (at 7A2h), which STARTUP_CHECKS's keyword code reads.
CONFIG_OPTION	struc
CO_NAME	dw	?	; the keyword's offset
CO_KIND	db	?	; how its value is read (1 a byte flag, 2 and 3 numbers, ...)
CO_FIELD	dw	?	; the PB_* offset it sets in the parameter block
CO_BYTE	db	?	; (meaning not known; tested for 0 by the help listing)
CONFIG_OPTION	ends

; FAR_PTR: a far pointer as it is stored (an interrupt vector, SAVED_VECTORS' copies, REQUEST_09's
; address): offset, then segment.
FAR_PTR	struc
FP_OFF	dw	?
FP_SEG	dw	?
FAR_PTR	ends
DD_HI	equ	2	; a doubleword's high word (the low word is at +0): a name's value, a CONFIG_OPTIONS number of kind 5 or 6
DPB_SECTOR_SIZE	equ	2	; RECORD: a DOS drive parameter block's bytes per sector (DOS function 32h)
MSR_FIRST	equ	40h	; RECORD: in the 'MICROSOFT' header DRIVER_INIT reads from the communication area (when EXT_MEMORY_METHOD has a 64h bit), the first of its 0Ah-byte memory entries, which end at one whose MSR_KB is 0 (inferred)
MSR_BASE	equ	4	; RECORD: such an entry's linear base (a dword)
MSR_KB	equ	8	; RECORD: its size in kilobytes: the last entry's base plus its size is where free extended memory starts
MSR_ENTRY_SIZE	equ	0Ah	; RECORD: the size of an entry

; The driver's segments (named from what they hold): DRV_CODE, the device header, the far
; services and the kernel requests; DRV_PM_CODE, the code MACHINE_INIT runs in; DRV_DATA, the
; driver's data and the kernel's parameter block; DRV_STRINGS, messages and the trace file
; handle; DRV_GDT; KSTACK_SEG, the kernel's start-up stack (descriptor 90h); COMM_SEG, the
; communication area; PM_STACK_SEG, the stack of MACHINE_INIT's return path (descriptor 68h);
; TMSG_SEG and TMSG_TEXT_SEG, the trace message table and texts; MACHINE_DB_CODE, FIND_MACHINE;
; DRV_STACK; DRV_BANNER; DRV_START, the start-up code (the program's entry
; and the far entry DRV_START:0); MACHINE_DB_SEG, the machine database; DRV_BSS.
DRV_CODE	segment byte public 'CODE'
DRV_CODE	ends
DRV_PM_CODE	segment para public 'CODE'
DRV_PM_CODE	ends
DRV_DATA	segment para public 'CODE'
DRV_DATA	ends
DRV_STRINGS	segment para public 'CODE'
DRV_STRINGS	ends
DRV_GDT	segment para public 'CODE'
DRV_GDT	ends
KSTACK_SEG	segment para public 'CODE'
KSTACK_SEG	ends
COMM_SEG	segment para public 'CODE'
COMM_SEG	ends
PM_STACK_SEG	segment para public 'CODE'
PM_STACK_SEG	ends
TMSG_SEG	segment para public 'CODE'
TMSG_SEG	ends
TMSG_TEXT_SEG	segment para public 'CODE'
TMSG_TEXT_SEG	ends
MACHINE_DB_CODE	segment para public 'CODE'
MACHINE_DB_CODE	ends
DRV_STACK	segment para stack 'CODE'
DRV_STACK	ends
DRV_BANNER	segment para public 'CODE'
DRV_BANNER	ends
DRV_START	segment byte public 'CODE'
DRV_START	ends
MACHINE_DB_SEG	segment para public 'CODE'
MACHINE_DB_SEG	ends
DRV_BSS	segment para public 'BSS'
DRV_BSS	ends

	public	DRIVER_HEADER
	public	BIND_KERNEL
	public	COPY_FROM_LINEAR
	public	COPY_TO_LINEAR
	public	SVC_READ_LINEAR
	public	QUEUE_PACKET
	public	SELECT_PACKET
	public	PRINT_DECIMAL
	public	PRINT_HEX_WORD
	public	PRINT_STRING
	public	SHL_32
	public	STARTUP_CHECKS
	public	VCPI_DATA
	public	INT67_HOOK, SVC_ENTRY, INT2F_HOOK, KERNEL_ENTRY, SAVED_INT2F_VECTOR
	public	AIA_OS_HEADER, AIA_OS_NAME
; FAR_CALL_TARGET_SEG: a placeholder segment for the far call FAR_CALL_STUB makes; its offset and
; segment are patched at run time from the packet.
FAR_CALL_TARGET_SEG	segment at 0
	org	0
PATCHED_FAR_TARGET	label	far
FAR_CALL_TARGET_SEG	ends
	extrn	TRACE_MESSAGE:far
	extrn	SELECTOR_TO_LINEAR:near
	extrn	READ_DESCRIPTOR:near
	extrn	READ_TASK_MEMORY:near
	extrn	WRITE_TASK_MEMORY:near
	extrn	SEND_TASK_REQUEST:near
	extrn	ENTER_PROTECTED:near
	extrn	CALL_PROTECTED:near
	extrn	A20_INIT:near
	extrn	A20_RESTORE:near
	extrn	UNHOOK_INT67:near
	extrn	SHL_32_C:byte
	extrn	MACHINE_INIT:far
	extrn	DRV_DATA_START:byte
	extrn	MOVE_SRC_DESC:byte, MOVE_DST_DESC:byte, VDISK_TOP:dword, EXT_MEM_BASE:dword, EXT_MEM_SIZE:dword
	extrn	CLIENT_CALLBACK:dword, CLIENT_CALLBACK_ON:byte, COMM_AREA_SEG:word, EXIT_CLEANUP_FLAG:byte, INT15_HOOKED:byte
	extrn	ACTIVE_PSP:word, RETRY_COUNTER:word, TARGET_SET:byte, TRANSFER_TARGET:dword, BASE_LINK_STATE:word
	extrn	SVC_RESULT:word, BASE_REQUEST_CODE:word, WAIT_MODE:word, DESQVIEW_PRESENT:byte, RETRY_COUNT:word
	extrn	MICROSOFT_NAME:byte, VDISK_NAME:byte
	extrn	DRV_STRINGS_START:byte
	extrn	MSG_FMR_NO_HIGH:byte, TRACE_CHAR_BUFFER:byte, TRACE_FILE_HANDLE:word, MSG_TRACE_OPENING:byte
	extrn	MSG_TRACE_ALREADY_OPEN:byte, MSG_TRACE_CREATE_ERROR:byte, MSG_TRACE_NEWLINE:byte, MSG_TRACE_OK:byte
	extrn	COMM_SEG_START:byte
	extrn	FIND_MACHINE:far
	extrn	CFG_DATA_PTR:dword, CMDLINE_SEG:word, CMDLINE_POS:word, CMDLINE_LEFT:word
	extrn	CFG_TOKEN:byte, CFG_MODE:byte, CFG_IDTR:byte, CFG_QUIET:byte, CFG_CHAR:byte
	extrn	VCPI_INIT:far
	extrn	VCPI_COPY_KERNEL:far
	extrn	CFG_LINE_2:byte, CONFIG_OPTIONS:byte, CONFIG_OPTIONS_END:byte, AIA_ENV_NAME:byte
	extrn	PARAM_BLOCK:byte, DESCRIPTOR_TEMPLATE:byte, EMM_DEVICE_NAME:byte

DRV_CODE	segment byte public 'CODE'
	assume	cs:DRV_CODE

; DRIVER_HEADER: the driver's header: a DOS character device header named "EMMXXXX0" (the name
; programs look for to find an EMS driver), its strategy and interrupt words still 0 here. Its
; first doubleword then serves as INT67_HOOK's saved INT 67h vector, and its byte 4 as the flag
; INT67_HOOK sets (M3 and M4 test and clear it: cs:DRIVER_HEADER+4).
DRIVER_HEADER	dw	0, 0	; the next device; the saved INT 67h vector	;@00000
	dw	0	; the attributes; byte 4 the EMS call flag
	dw	0, 0	; the strategy and interrupt routines
	db	'EMMXXXX0'	; the device name
; INT67_HOOK: an INT 67h handler: for the EMS functions 44h, 45h, 48h, 4Eh, 4Fh, 50h, 55h and 56h
; (the calls that map pages or restore or change the page map, and 45h, which frees a handle's
; pages) the flag at DRIVER_HEADER+4 is set; every call goes on to the saved vector.
INT67_HOOK:	cmp	ah, 44h	;@00012
	je	@@1	;@00015
	cmp	ah, 45h	;@00017
	je	@@1	;@0001A
	cmp	ah, 48h	;@0001C
	je	@@1	;@0001F
	cmp	ah, 4Eh	;@00021
	je	@@1	;@00024
	cmp	ah, 4Fh	;@00026
	je	@@1	;@00029
	cmp	ah, 50h	;@0002B
	je	@@1	;@0002E
	cmp	ah, 55h	;@00030
	je	@@1	;@00033
	cmp	ah, 56h	;@00035
	je	@@1	;@00038
	jmp	dword ptr cs:DRIVER_HEADER	;@0003A
@@1:	mov	byte ptr cs:DRIVER_HEADER+4, 1	;@0003F
	jmp	dword ptr cs:DRIVER_HEADER	;@00045
; DRIVER_SIGNATURES: from +6 (DRV_CODE:50h) the driver's real DOS device header, AIA_OS: link
; FFFF:FFFF, attributes C800h, strategy 44h and interrupt 53h (DEVICE_STRATEGY and DEVICE_INTERRUPT
; less 50h: it is meant to be addressed as (DRV_CODE+5):0), the name 'AIA_OS  ' at 5Ah, then
; "IABHPUHUMMINGB". M1 opens the name (FIND_RESIDENT_KERNEL), links the header (DEVICE_LINK) and
; looks for 'IABHPU' at +13h (UNLINK_DRIVER_DEVICE).
DRIVER_SIGNATURES	db	0, 0, 0, 0, 0, 0	;@0004A
AIA_OS_HEADER	dw	0FFFFh, 0FFFFh, 0C800h	; must stay at DRV_CODE:50h (a paragraph boundary)
	dw	DEVICE_STRATEGY-AIA_OS_HEADER, DEVICE_INTERRUPT-AIA_OS_HEADER
AIA_OS_NAME	db	'AIA_OS  ', 0, 'IABHPUHUMMINGB', 0
; DEVICE_COMMANDS: DEVICE_INTERRUPT's handler for each device driver command 0 to 10h: reading
; (4) gives DEVICE_READ, IOCTL output (0Ch) DEVICE_IOCTL_OUTPUT, output status (0Ah) DEVICE_READY,
; open and close (0Dh, 0Eh) DEVICE_DONE; the others DEVICE_NOTHING.
DEVICE_COMMANDS	dw	offset DEVICE_NOTHING	; 0	;@00072
	dw	offset DEVICE_NOTHING	; 1
	dw	offset DEVICE_NOTHING	; 2
	dw	offset DEVICE_NOTHING	; 3
	dw	offset DEVICE_READ	; 4
	dw	offset DEVICE_NOTHING	; 5
	dw	offset DEVICE_NOTHING	; 6
	dw	offset DEVICE_NOTHING	; 7
	dw	offset DEVICE_NOTHING	; 8
	dw	offset DEVICE_NOTHING	; 9
	dw	offset DEVICE_READY	; 0Ah
	dw	offset DEVICE_NOTHING	; 0Bh
	dw	offset DEVICE_IOCTL_OUTPUT	; 0Ch
	dw	offset DEVICE_DONE	; 0Dh
	dw	offset DEVICE_DONE	; 0Eh
	dw	offset DEVICE_NOTHING	; 0Fh
	dw	offset DEVICE_NOTHING	; 10h
; DEVICE_STRATEGY: the device driver's strategy routine: the request header ES:BX kept.
DEVICE_STRATEGY:	mov	word ptr cs:DEVICE_REQUEST, bx	;@00094
	mov	word ptr cs:DEVICE_REQUEST+2, es	;@00099
	retf	;@0009E
DEVICE_REQUEST	dd	0	; the request header DEVICE_STRATEGY was given	;@0009F
; DEVICE_INTERRUPT: the device driver's interrupt routine: the command (RH_COMMAND) run
; through DEVICE_COMMANDS, its AX or-ed with 100h (done) as the status (RH_STATUS); 8103h (error,
; unknown command) for a command above 10h.
DEVICE_INTERRUPT:	push	bx	;@000A3
	push	cx	;@000A4
	push	dx	;@000A5
	push	si	;@000A6
	push	di	;@000A7
	push	ds	;@000A8
	push	es	;@000A9
	push	cs	;@000AA
	pop	ds	;@000AB
	les	di, dword ptr cs:DEVICE_REQUEST	;@000AC
	mov	bl, byte ptr es:[di+RH_COMMAND]	;@000B1
	xor	bh, bh	;@000B5
	cmp	bx, 10h	;@000B7
	jbe	@@1	;@000BA
	mov	word ptr es:[di+RH_STATUS], 8103h	;@000BC
	jmp	@@2	;@000C2
@@1:	shl	bx, 1	;@000C5
	call	word ptr cs:[bx+DEVICE_COMMANDS]	;@000C7
	les	di, dword ptr cs:DEVICE_REQUEST	;@000CC
	or	ax, 100h	;@000D1
	mov	word ptr es:[di+RH_STATUS], ax	;@000D4
@@2:	pop	es	;@000D8
	pop	ds	;@000D9
	pop	di	;@000DA
	pop	si	;@000DB
	pop	dx	;@000DC
	pop	cx	;@000DD
	pop	bx	;@000DE
	retf	;@000DF
; DEVICE_NOTHING: a device command that does nothing: status 0 (done).
DEVICE_NOTHING:	xor	ax, ax	;@000E0
	ret	;@000E2
; DEVICE_IOCTL_OUTPUT: device command 0Ch, IOCTL output (DOS 4403h, an IOCTL write): the
; subfunction is the buffer's (RH_BUFFER, a DRIVER_ANSWER) first byte, and 'IABH' is written over
; its first four bytes whatever it is: 81h only answers, 82h gives the far service entry SVC_ENTRY
; in DA_ENTRY_OFF, 84h readies the driver for removal (PREPARE_REMOVE); others give AX 0Ch, which
; DEVICE_INTERRUPT makes status 10Ch, without the error bit (a bug: DOS sees success). (It was named
; DEVICE_IOCTL_IN.)
DEVICE_IOCTL_OUTPUT:	push	es	;@000E3
	push	di	;@000E4
	push	ds	;@000E5
	push	si	;@000E6
	les	di, dword ptr es:[di+RH_BUFFER]	;@000E7
	mov	ah, byte ptr es:[di]	;@000EB
	mov	word ptr es:[di+DA_SIGNATURE], 4149h	;@000EE
	mov	word ptr es:[di+DA_SIGNATURE+2], 4842h	;@000F3
	cmp	ah, 81h	;@000F9
	jne	@@1	;@000FC
	jmp	@@4	;@000FE
@@1:	cmp	ah, 82h	;@00101
	jne	@@2	;@00104
	mov	word ptr es:[di+DA_ENTRY_OFF], offset SVC_ENTRY	;@00106
	mov	word ptr es:[di+DA_ENTRY_SEG], seg DRIVER_HEADER	;@0010C
	jmp	@@4	;@00112
@@2:	cmp	ah, 84h	;@00115
	jne	@@3	;@00118
	call	PREPARE_REMOVE	;@0011A
	jmp	@@4	;@0011D
@@3:	jmp	@@5	;@00120
@@4:	xor	ax, ax	;@00123
	pop	si	;@00125
	pop	ds	;@00126
	pop	di	;@00127
	pop	es	;@00128
	ret	;@00129
@@5:	mov	ax, 0Ch	;@0012A
	pop	si	;@0012D
	pop	ds	;@0012E
	pop	di	;@0012F
	pop	es	;@00130
	ret	;@00131

; PREPARE_REMOVE: the resident driver readied for removal (subfunction 84h, which M1's
; REMOVE_RESIDENT_KERNEL sends), its DRIVER_ANSWER at ES:DI: DA_KERNEL_SEG and DA_POOL_SEG; then
; the driver's hold on extended memory given back (UNHOOK_INT67 under VCPI, else the XMS block
; unlocked and freed, else UNHOOK_INT15), the result in DA_ENTRY_OFF; DA_ENTRY_SEG the first word
; of KERNEL_ENTRY, the driver's PSP, which is also made the current PSP while handles 0 to 2 are
; closed (M1's REMOVE_RESIDENT_KERNEL then frees its environment and its block). (It was named
; FILL_KERNEL_INFO.)
PREPARE_REMOVE:	push	ax	;@00132
	push	ds	;@00133
	push	es	;@00134
	push	dx	;@00135
	push	si	;@00136
	push	di	;@00137
	mov	ax, word ptr cs:KERNEL_ENTRY+2	;@00138
	mov	word ptr es:[di+DA_KERNEL_SEG], ax	;@0013C
	mov	ax, seg DRV_DATA_START	;@00140
	mov	ds, ax	;@00143
	xor	ax, ax	;@00145
	cmp	word ptr ds:[CONV_POOL_KB], 0	;@00147
	je	@@1	;@0014C
	mov	ax, word ptr ds:[CONV_POOL_SEG]	;@0014E
@@1:	mov	word ptr es:[di+DA_POOL_SEG], ax	;@00151
	xor	ax, ax	;@00155
	push	es	;@00157
	mov	ax, seg COMM_SEG_START	;@00158
	mov	es, ax	;@0015B
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0	;@0015D
	pop	es	;@00163
	je	@@2	;@00164
	call	UNHOOK_INT67	;@00166
	jmp	@@5	;@00169
@@2:	cmp	word ptr cs:INIT_STATE+15, 0	;@0016C
	je	@@3	;@00172
	mov	ah, 0Dh	;@00174
	mov	dx, word ptr cs:INIT_STATE+15	;@00176
	call	dword ptr cs:INIT_STATE+11	;@0017B
	mov	ah, 0Ah	;@00180
	mov	dx, word ptr cs:INIT_STATE+15	;@00182
	call	dword ptr cs:INIT_STATE+11	;@00187
	xor	ax, ax	;@0018C
	jmp	@@5	;@0018E
@@3:	cmp	byte ptr ds:[INT15_HOOKED], 0	;@00191
	je	@@4	;@00196
	call	UNHOOK_INT15	;@00198
	jmp	@@5	;@0019B
@@4:	xor	ax, ax	;@0019E
@@5:	mov	word ptr es:[di+DA_ENTRY_OFF], ax	;@001A0
	mov	ax, word ptr cs:KERNEL_ENTRY	;@001A4
	mov	word ptr es:[di+DA_ENTRY_SEG], ax	;@001A8
	mov	ax, 6200h	;@001AC
	int	21h	;@001AF
	push	bx	;@001B1
	mov	bx, word ptr cs:KERNEL_ENTRY	;@001B2
	mov	ax, 5000h	;@001B7
	int	21h	;@001BA
	mov	bx, 0	;@001BC
	mov	ax, 3E00h	;@001BF
	int	21h	;@001C2
	mov	bx, 1	;@001C4
	mov	ax, 3E00h	;@001C7
	int	21h	;@001CA
	mov	bx, 2	;@001CC
	mov	ax, 3E00h	;@001CF
	int	21h	;@001D2
	pop	bx	;@001D4
	mov	ax, 5000h	;@001D5
	int	21h	;@001D8
	mov	ax, word ptr cs:KERNEL_ENTRY	;@001DA
	pop	di	;@001DE
	pop	si	;@001DF
	pop	dx	;@001E0
	pop	es	;@001E1
	pop	ds	;@001E2
	pop	ax	;@001E3
	ret	;@001E4

; UNHOOK_INT15: INT 15h's vector given back (SAVED_INT15) if it still points at the driver's
; handler (DRV_CODE:127Fh): AX 0; else AX 1 (put in DA_ENTRY_OFF by PREPARE_REMOVE).
; INT15_HOOKED is left set.
UNHOOK_INT15:	push	es	;@001E5
	push	bx	;@001E6
	push	cx	;@001E7
	push	ds	;@001E8
	push	dx	;@001E9
	xor	ax, ax	;@001EA
	mov	ds, ax	;@001EC
	mov	cx, word ptr ds:[IVT_INT15_OFFSET]	;@001EE
	mov	dx, word ptr ds:[IVT_INT15_SEGMENT]	;@001F2
	cmp	dx, seg DRIVER_HEADER	;@001F6
	jne	@@1	;@001FA
	cmp	cx, offset INT15_HOOK	;@001FC
	jne	@@1	;@00200
	mov	ax, word ptr cs:SAVED_INT15	;@00202
	mov	word ptr ds:[IVT_INT15_OFFSET], ax	;@00206
	mov	ax, word ptr cs:SAVED_INT15+2	;@00209
	mov	word ptr ds:[IVT_INT15_SEGMENT], ax	;@0020D
	mov	ax, 0	;@00210
	jmp	@@2	;@00213
@@1:	mov	ax, 1	;@00216
@@2:	pop	dx	;@00219
	pop	ds	;@0021A
	pop	cx	;@0021B
	pop	bx	;@0021C
	pop	es	;@0021D
	ret	;@0021E

; KERNEL_ENTRY: not an entry: two words for the removal answer (subfunction 84h): the driver
; program's PSP (stored at start by M1, 09FCE, its DRIVER_PSP) and the segment of the DOS block the
; kernel overlay was loaded into (LOAD_EXE_IMAGE, 005CE; cleared at 014BF when it is freed).
; PREPARE_REMOVE gives them as DA_ENTRY_SEG and DA_KERNEL_SEG.
KERNEL_ENTRY	dd	0	;@0021F
; DEVICE_READY: device command 0Ah (output status): status 0, ready.
DEVICE_READY:	mov	ax, 0	;@00223
	ret	;@00226
; DEVICE_DONE: device commands 0Dh and 0Eh (open, close): status 0.
DEVICE_DONE:	xor	ax, ax	;@00227
	ret	;@00229
; BANNER_POS: where DEVICE_READ reads next in BANNER (a far pointer).
BANNER_POS	dw	$+4, seg DRIVER_HEADER	; $+4: BANNER, written so to keep TASM's fixup order	;@0022A
BANNER	db	'A.I.Architects Protected Mode Driver  version 2.0.34', 0Ah, 0Dh, 1Ah
; DEVICE_READ: device command 4, read: RH_COUNT bytes of BANNER copied to the caller's buffer from
; the place the last read reached (back to BANNER's start at its end). A bug: the count is not
; clipped to what is left of BANNER, so a read across its end copies DEVICE_READ's own code bytes.
DEVICE_READ:	push	es	;@00265
	push	di	;@00266
	push	ds	;@00267
	push	si	;@00268
	push	cx	;@00269
	cmp	word ptr cs:BANNER_POS, offset DEVICE_READ	;@0026A
	jb	@@1	;@00271
	mov	word ptr cs:BANNER_POS, offset BANNER	;@00273
@@1:	mov	cx, word ptr es:[di+RH_COUNT]	;@0027A
	les	di, dword ptr es:[di+RH_BUFFER]	;@0027E
	lds	si, dword ptr cs:BANNER_POS	;@00282
	add	word ptr cs:BANNER_POS, cx	;@00287
	cld	;@0028C
	rep	movsb	;@0028D
	xor	ax, ax	;@0028F
	pop	cx	;@00291
	pop	si	;@00292
	pop	ds	;@00293
	pop	di	;@00294
	pop	es	;@00295
	ret	;@00296
SAVED_INT2F_VECTOR	dd	0	; the INT 2Fh vector INT2F_HOOK passes calls on to	;@00297
I2F_FLAGS	equ	6	; the caller's flags in the interrupt frame (carry cleared on return)
; INT2F_HOOK: the driver's INT 2Fh handler: AX FBA1h is answered, others go on to the saved
; vector. The answer is a DRIVER_ANSWER at ES:DI, 'IABH' written for any BX: BX 82h gives
; SVC_ENTRY in DA_ENTRY_OFF, DA_ENTRY_SEG; BX 84h, when INT 2Fh's vector segment is still the
; driver's, readies it for removal (PREPARE_REMOVE) and gives INT 2Fh back its saved vector
; (SAVED_INT2F_VECTOR, written KERNEL_ENTRY+120 below), else sets DA_ENTRY_OFF to 1. Returns with
; carry clear.
INT2F_HOOK:	cmp	ax, 0FBA1h	;@0029B
	je	@@1	;@0029E
	jmp	dword ptr cs:SAVED_INT2F_VECTOR	;@002A0
@@1:	push	bp	;@002A5
	mov	bp, sp	;@002A6
	mov	word ptr es:[di+DA_SIGNATURE], 4149h	;@002A8
	mov	word ptr es:[di+DA_SIGNATURE+2], 4842h	;@002AD
	cmp	bx, 81h	;@002B3
	jne	@@3	;@002B7
	jmp	@@7	;@002B9
@@3:	cmp	bx, 82h	;@002BC
	jne	@@4	;@002C0
	mov	word ptr es:[di+DA_ENTRY_OFF], offset SVC_ENTRY	;@002C2
	mov	word ptr es:[di+DA_ENTRY_SEG], seg DRIVER_HEADER	;@002C8
	jmp	@@7	;@002CE
@@4:	cmp	bx, 84h	;@002D1
	jne	@@7	;@002D5
	push	ax	;@002D7
	push	dx	;@002D8
	push	ds	;@002D9
	push	es	;@002DA
	push	bx	;@002DB
	xor	ax, ax	;@002DC
	mov	ds, ax	;@002DE
	mov	ax, cs	;@002E0
	cmp	ax, word ptr ds:[IVT_INT2F_SEGMENT]	;@002E2
	je	@@5	;@002E6
	mov	word ptr es:[di+DA_ENTRY_OFF], 1	;@002E8
	jmp	@@6	;@002EE
@@5:	call	PREPARE_REMOVE	;@002F1
	mov	dx, word ptr cs:KERNEL_ENTRY+120	;@002F4
	mov	ds, word ptr cs:KERNEL_ENTRY+122	;@002F9
	mov	ax, 252Fh	;@002FE
	int	21h	;@00301
@@6:	pop	bx	;@00303
	pop	es	;@00304
	pop	ds	;@00305
	pop	dx	;@00306
	pop	ax	;@00307
@@7:	and	byte ptr [bp+I2F_FLAGS], 0FEh	;@00308
	pop	bp	;@0030C
	iret	;@0030D

; KERNEL_LINK: two bytes, then KERNEL_STATE: the kernel stubs' state, the kernel's far entry and
; the buffers for finding and loading the kernel, the same block (and names) as the loaders'
; KERNEL_STATE (../../xloader/src/tlinkx/M3B.ASM, 310h lower there).
KERNEL_LINK	db	0, 0	;@0030E
KERNEL_STATE	label	byte
KERNEL_UNLOCATED	db	0FFh	; 00: FFh until a kernel is found, resident or bound to the program
KERNEL_NOT_RESIDENT	db	0FFh	; 01: FFh unless a resident kernel answered (then it is not loaded)
KERNEL_SEARCH	dw	0FFFFh	; 02: how FIND_KERNEL looks: bit 0 INT 2Fh and AIA_OS, bit 1 the devices
	db	8 dup (0)
KERNEL_SEG_BOUND	dw	0	; 0Ch: the bound kernel's load segment
KERNEL_SEG_LOADED	dw	0	; 0Eh: the loaded overlay's segment
	db	4 dup (0)
OWN_EXE_HEADER	db	8 dup (0)	; 14h: the program's own EXE header
OWN_HDR_PARAGRAPHS	dw	0	; 1Ch: its size in paragraphs
	db	1Ah dup (0)
OVERLAY_BYTES_LEFT	dd	0	; 38h: the overlay's bytes still to read
OVERLAY_IMAGE_SIZE	dd	0	; 3Ch: the overlay's load image size, from its EXE header
RELOC_BUFFER	dd	0	; 40h: a relocation read from the file
KERNEL_RELOC_BASE	dw	0	; 44h: the segment the relocations are moved by
KERNEL_BLOCK_SEG	dw	0FFFFh	; 46h: the DOS block kept for the overlay,
KERNEL_BLOCK_PARAS	dw	0	; 48h: its size in paragraphs,
KERNEL_KEEP_BLOCK	db	0	; 4Ah: and set while it is kept
KERNEL_FAR_ENTRY	dd	0	; 4Bh: the kernel's entry, which the stubs call: BIND_KERNEL sets it to SVC_ENTRY, LOAD_KERNEL_IMAGE to the image's segment:0
KERNEL_START_IP	dw	0	; 4Fh: the overlay's entry, from its EXE header
KERNEL_START_CS	dw	0	; 51h
KERNEL_FILE_POS	dd	0	; 53h: where LOAD_EXE_AT last sought
BIND_SIGNATURE	dw	0, 0	; 57h: the bind record after the program's own image (10h bytes): "AI"
BIND_KERNEL_POS	dd	0	; 5Bh: the kernel overlay's EXE header in the file, FFFFxxxx for none
BIND_IMAGE_POS	dd	0	; 5Fh: the kernel image's EXE header in the file
	db	4 dup (0)
KHDR_SIGNATURE	dw	0	; 67h: the EXE header LOAD_EXE_AT reads (24h bytes): "MZ"
KHDR_LAST_PAGE	dw	0	; 69h: bytes in the last page
KHDR_PAGES	dw	0	; 6Bh: pages
KHDR_RELOC_COUNT	dw	0	; 6Dh: relocations (counted down as they are read)
KHDR_HEADER_PARAS	dw	0	; 6Fh: header paragraphs
KHDR_MIN_ALLOC	dw	0	; 71h: minimum allocation
	dw	0, 0, 0, 0
KHDR_IP	dw	0	; 7Bh
KHDR_CS	dw	0	; 7Dh
KHDR_RELOC_OFFSET	dw	0	; 7Fh: where the relocations are
	db	0Ah dup (0)
KERNEL_EXTRA_PARAS	dw	0	; 8Bh: paragraphs added to the image's size
KERNEL_LOAD_SEG	dw	0	; 8Dh: the segment the overlay is loaded at
KERNEL_IMAGE_PARAS	dw	0	; 8Fh: the image's size in paragraphs
OWN_PATH	dd	0	; 91h: the program's own path (after its environment)
KERNEL_HANDLE	dw	0FFFFh	; 95h: the open file's handle, FFFFh when closed

; BIND_KERNEL: the kernel bound to the driver loaded and the driver initialised (called far by
; M1): KERNEL_FAR_ENTRY pointed at the driver's own SVC_ENTRY, the bind record looked for in the
; program's own file (FIND_KERNEL_FILE; "hb: panic - kernel is not bound to driver" when there is
; none), the kernel loaded (LOAD_KERNEL), then function 0 with the top bit, SVC_INIT, called with
; argument 2. Carry is always clear on return (add sp, 2), so M1's failure test at 0A196 never
; fires.
BIND_KERNEL:	mov	ax, seg DRIVER_HEADER	;@003A7
	mov	bx, offset SVC_ENTRY	;@003AA
	mov	word ptr cs:KERNEL_FAR_ENTRY, bx	;@003AD
	mov	word ptr cs:KERNEL_FAR_ENTRY+2, ax	;@003B2
	mov	byte ptr cs:KERNEL_UNLOCATED, 0	;@003B6
	mov	ds, ax	;@003BC
	call	FIND_KERNEL_FILE	;@003BE
	jae	@@2	;@003C1
	push	cs	;@003C3
	pop	ds	;@003C4
	jmp	@@1	;@003C5
MSG_NOT_BOUND	equ	$
	db	'hb: panic - kernel is not bound to driver$'	;@003C8
@@1:	mov	dx, offset MSG_NOT_BOUND	;@003F2
	jmp	FATAL_MESSAGE	;@003F5
@@2:	call	LOAD_KERNEL	;@003F8
	mov	ax, 2	;@003FB
	push	ax	;@003FE
	mov	ax, 0	;@003FF
	or	ax, 8000h	;@00402
	call	dword ptr cs:KERNEL_FAR_ENTRY	;@00405
	add	sp, 2	;@0040A
	retf	;@0040D

; ENSURE_KERNEL_LOADED: the kernel image bound into the program's own file loaded (called by the
; stubs while KERNEL_UNLOCATED is set): carry when the file has no bind record (FIND_KERNEL_FILE);
; else LOAD_KERNEL_IMAGE, its load segment kept in KERNEL_SEG_BOUND, carry clear.
ENSURE_KERNEL_LOADED:	push	ds	;@0040E
	push	es	;@0040F
	push	si	;@00410
	push	di	;@00411
	push	cs	;@00412
	pop	ds	;@00413
	call	FIND_KERNEL_FILE	;@00414
	jae	@@1	;@00417
	pop	di	;@00419
	pop	si	;@0041A
	pop	es	;@0041B
	pop	ds	;@0041C
	ret	;@0041D
@@1:	call	LOAD_KERNEL_IMAGE	;@0041E
	mov	ax, word ptr ds:[KERNEL_LOAD_SEG]	;@00421
	mov	word ptr cs:KERNEL_SEG_BOUND, ax	;@00424
	clc	;@00428
	pop	di	;@00429
	pop	si	;@0042A
	pop	es	;@0042B
	pop	ds	;@0042C
	ret	;@0042D

; LOAD_EXE_AT: the EXE file KERNEL_HANDLE loaded from file position AX:BX (kept in
; KERNEL_FILE_POS): its header read into KHDR_* and checked ("MZ"), then the image loaded and
; relocated (LOAD_EXE_IMAGE); AX:BX = its start address (KHDR_CS moved by the load segment,
; KHDR_IP). Errors end the program ("seek error", "Failed reading header", "Not an exe file
; signature"). (It was named SEEK_READ_HEADER.)
LOAD_EXE_AT:	push	es	;@0042E
	push	ds	;@0042F
	push	si	;@00430
	mov	word ptr ds:[KERNEL_FILE_POS], bx	;@00431
	mov	word ptr ds:[KERNEL_FILE_POS+2], ax	;@00435
	mov	cx, ax	;@00438
	mov	dx, bx	;@0043A
	mov	bx, word ptr ds:[KERNEL_HANDLE]	;@0043C
	xor	al, al	;@00440
	mov	ah, 42h	;@00442
	int	21h	;@00444
	jae	@@2	;@00446
	push	cs	;@00448
	pop	ds	;@00449
	jmp	@@1	;@0044A
MSG_SEEK_ERROR	equ	$
	db	'seek error$'	;@0044D
@@1:	mov	dx, offset MSG_SEEK_ERROR	;@00458
	jmp	FATAL_MESSAGE	;@0045B
@@2:	mov	cx, 24h	;@0045E
	mov	dx, offset KHDR_SIGNATURE	;@00461
	mov	ah, 3Fh	;@00464
	int	21h	;@00466
	jae	@@4	;@00468
	push	cs	;@0046A
	pop	ds	;@0046B
	jmp	@@3	;@0046C
MSG_READ_HEADER	equ	$
	db	'Failed reading header$'	;@0046F
@@3:	mov	dx, offset MSG_READ_HEADER	;@00485
	jmp	FATAL_MESSAGE	;@00488
@@4:	mov	ax, word ptr ds:[KHDR_SIGNATURE]	;@0048B
	cmp	ax, 5A4Dh	;@0048E
	je	@@6	;@00491
	push	cs	;@00493
	pop	ds	;@00494
	jmp	@@5	;@00495
MSG_NOT_EXE	equ	$
	db	'Not an exe file signature$'	;@00498
@@5:	mov	dx, offset MSG_NOT_EXE	;@004B2
	jmp	FATAL_MESSAGE	;@004B5
@@6:	call	LOAD_EXE_IMAGE	;@004B8
	mov	ax, word ptr ds:[KHDR_CS]	;@004BB
	add	ax, word ptr ds:[KERNEL_LOAD_SEG]	;@004BE
	mov	bx, word ptr ds:[KHDR_IP]	;@004C2
	pop	si	;@004C6
	pop	ds	;@004C7
	pop	es	;@004C8
	ret	;@004C9

; FATAL_MESSAGE: the "$"-ended message DX printed, and the program ended.
FATAL_MESSAGE:	mov	ah, 9	;@004CA
	int	21h	;@004CC
	mov	ah, 4Ch	;@004CE
	int	21h	;@004D0
	hlt	;@004D2

; LOAD_EXE_IMAGE: the image of the EXE whose header is in KHDR_* loaded: its size (and
; KHDR_MIN_ALLOC) in KERNEL_IMAGE_PARAS; a DOS block for it (the kept one, KERNEL_BLOCK_SEG, when
; KERNEL_KEEP_BLOCK is set and its size is the same; else allocated, its segment also put in
; KERNEL_ENTRY's second word), made KERNEL_LOAD_SEG and KERNEL_RELOC_BASE; the image read into it
; in pieces of 2000h bytes; then its relocations applied (the seek to them not checked). Errors
; end the program. (It was named EXE_IMAGE_SIZE.)
LOAD_EXE_IMAGE:	call	@@4	;@004D3
	call	@@14	;@004D6
	call	@@25	;@004D9
	ret	;@004DC
@@1:	mov	bx, word ptr ds:[KHDR_HEADER_PARAS]	;@004DD
	mov	al, 4	;@004E1
	call	SHIFT_LEFT_32	;@004E3
	push	ax	;@004E6
	push	bx	;@004E7
	mov	bx, word ptr ds:[KHDR_PAGES]	;@004E8
	cmp	word ptr ds:[KHDR_LAST_PAGE], 0	;@004EC
	jne	@@2	;@004F1
	mov	al, 9	;@004F3
	call	SHIFT_LEFT_32	;@004F5
	jmp	@@3	;@004F8
@@2:	dec	bx	;@004FB
	mov	al, 9	;@004FC
	call	SHIFT_LEFT_32	;@004FE
	add	bx, word ptr ds:[KHDR_LAST_PAGE]	;@00501
	adc	ax, 0	;@00505
@@3:	pop	dx	;@00508
	pop	cx	;@00509
	sub	bx, dx	;@0050A
	sbb	ax, cx	;@0050C
	ret	;@0050E
@@4:	push	es	;@0050F
	call	@@1	;@00510
	mov	word ptr ds:[OVERLAY_IMAGE_SIZE], bx	;@00513
	mov	word ptr ds:[OVERLAY_IMAGE_SIZE+2], ax	;@00517
	push	ax	;@0051A
	push	bx	;@0051B
	mov	bx, word ptr ds:[KHDR_MIN_ALLOC]	;@0051C
	mov	al, 4	;@00520
	call	SHIFT_LEFT_32	;@00522
	pop	dx	;@00525
	pop	cx	;@00526
	add	bx, dx	;@00527
	adc	ax, cx	;@00529
	add	bx, 0Fh	;@0052B
	adc	ax, 0	;@0052E
	push	cx	;@00531
	mov	cl, 4	;@00532
	call	SHIFT_RIGHT_32	;@00534
	pop	cx	;@00537
	mov	word ptr ds:[KERNEL_IMAGE_PARAS], bx	;@00538
	add	bx, word ptr ds:[KERNEL_EXTRA_PARAS]	;@0053C
	mov	cx, bx	;@00540
	cmp	byte ptr ds:[KERNEL_KEEP_BLOCK], 0	;@00542
	jne	@@5	;@00547
	jmp	@@9	;@00549
@@5:	mov	ax, word ptr ds:[KERNEL_BLOCK_PARAS]	;@0054C
	cmp	ax, 0	;@0054F
	jne	@@6	;@00552
	jmp	@@9	;@00554
@@6:	sub	ax, bx	;@00557
	jne	@@7	;@00559
	mov	ax, word ptr ds:[KERNEL_BLOCK_SEG]	;@0055B
	jmp	@@12	;@0055E
	jmp	@@9	;@00561
@@7:	mov	ax, word ptr ds:[KERNEL_BLOCK_SEG]	;@00564
	mov	es, ax	;@00567
	mov	ah, 49h	;@00569
	nosmart
	call	far ptr DOS_CALL_FAR_2	;@0056B
	smart
	jae	@@9	;@00570
	push	cs	;@00572
	pop	ds	;@00573
	jmp	@@8	;@00574
MSG_RELEASE_MEMORY	equ	$
	db	'Problem releasing memory$'	;@00577
@@8:	mov	dx, offset MSG_RELEASE_MEMORY	;@00590
	jmp	FATAL_MESSAGE	;@00593
@@9:	mov	ah, 48h	;@00596
	nosmart
	call	far ptr DOS_CALL_FAR	;@00598
	smart
	jae	@@11	;@0059D
	push	cs	;@0059F
	pop	ds	;@005A0
	jmp	@@10	;@005A1
MSG_OVERLAY_MEMORY	equ	$
	db	'Insufficient memory to load overlay$'	;@005A4
@@10:	mov	dx, offset MSG_OVERLAY_MEMORY	;@005C8
	jmp	FATAL_MESSAGE	;@005CB
@@11:	mov	word ptr cs:KERNEL_ENTRY+2, ax	;@005CE
@@12:	cmp	byte ptr ds:[KERNEL_KEEP_BLOCK], 0	;@005D2
	je	@@13	;@005D7
	mov	word ptr ds:[KERNEL_BLOCK_SEG], ax	;@005D9
	mov	word ptr ds:[KERNEL_BLOCK_PARAS], cx	;@005DC
@@13:	mov	word ptr ds:[KERNEL_LOAD_SEG], ax	;@005E0
	mov	word ptr ds:[KERNEL_RELOC_BASE], ax	;@005E3
	pop	es	;@005E6
	ret	;@005E7
@@14:	push	ds	;@005E8
	mov	bx, word ptr ds:[KERNEL_FILE_POS]	;@005E9
	mov	ax, word ptr ds:[KERNEL_FILE_POS+2]	;@005ED
	push	ax	;@005F0
	push	bx	;@005F1
	mov	bx, word ptr ds:[KHDR_HEADER_PARAS]	;@005F2
	xor	ax, ax	;@005F6
	mov	al, 4	;@005F8
	call	SHIFT_LEFT_32	;@005FA
	pop	dx	;@005FD
	pop	cx	;@005FE
	add	bx, dx	;@005FF
	adc	ax, cx	;@00601
	mov	cx, ax	;@00603
	mov	dx, bx	;@00605
	xor	al, al	;@00607
	mov	bx, word ptr ds:[KERNEL_HANDLE]	;@00609
	mov	ah, 42h	;@0060D
	int	21h	;@0060F
	jae	@@16	;@00611
	push	cs	;@00613
	pop	ds	;@00614
	jmp	@@15	;@00615
MSG_LOAD_OVERLAY	equ	$
	db	'Cannot load kernel overlay$'	;@00618
@@15:	mov	dx, offset MSG_LOAD_OVERLAY	;@00633
	jmp	FATAL_MESSAGE	;@00636
@@16:	mov	ax, word ptr ds:[KERNEL_LOAD_SEG]	;@00639
	mov	ds, ax	;@0063C
	mov	bx, word ptr cs:OVERLAY_IMAGE_SIZE	;@0063E
	mov	ax, word ptr cs:OVERLAY_IMAGE_SIZE+2	;@00643
	mov	word ptr cs:OVERLAY_BYTES_LEFT, bx	;@00647
	mov	word ptr cs:OVERLAY_BYTES_LEFT+2, ax	;@0064C
@@17:	mov	bx, word ptr cs:OVERLAY_BYTES_LEFT	;@00650
	mov	ax, word ptr cs:OVERLAY_BYTES_LEFT+2	;@00655
	push	ax	;@00659
	push	bx	;@0065A
	mov	bx, 2000h	;@0065B
	xor	ax, ax	;@0065E
	pop	dx	;@00660
	pop	cx	;@00661
	cmp	cx, ax	;@00662
	jne	@@18	;@00664
	cmp	dx, bx	;@00666
	jae	@@19	;@00668
	mov	bx, dx	;@0066A
	jmp	short @@19	;@0066C
@@18:	ja	@@19	;@0066E
	mov	ax, cx	;@00670
	mov	bx, dx	;@00672
@@19:	xor	cx, cx	;@00674
	mov	cx, bx	;@00676
	mov	bx, word ptr cs:KERNEL_HANDLE	;@00678
	xor	dx, dx	;@0067D
	mov	ah, 3Fh	;@0067F
	int	21h	;@00681
	jae	@@21	;@00683
	push	cs	;@00685
	pop	ds	;@00686
	jmp	@@20	;@00687
MSG_READ_OVERLAY	equ	$
	db	'Cannot read kernel overlay$'	;@0068A
@@20:	mov	dx, offset MSG_READ_OVERLAY	;@006A5
	jmp	FATAL_MESSAGE	;@006A8
@@21:	cmp	ax, cx	;@006AB
	je	@@23	;@006AD
	push	cs	;@006AF
	pop	ds	;@006B0
	jmp	@@22	;@006B1
MSG_READ_OVERLAY_2	equ	$
	db	'Error reading kernel overlay$'	;@006B4
@@22:	mov	dx, offset MSG_READ_OVERLAY_2	;@006D1
	jmp	FATAL_MESSAGE	;@006D4
@@23:	mov	bx, cx	;@006D7
	xor	ax, ax	;@006D9
	push	ax	;@006DB
	push	bx	;@006DC
	mov	ax, ds	;@006DD
	add	ax, 200h	;@006DF
	mov	ds, ax	;@006E2
	mov	bx, word ptr cs:OVERLAY_BYTES_LEFT	;@006E4
	mov	ax, word ptr cs:OVERLAY_BYTES_LEFT+2	;@006E9
	pop	dx	;@006ED
	pop	cx	;@006EE
	sub	bx, dx	;@006EF
	sbb	ax, cx	;@006F1
	mov	word ptr cs:OVERLAY_BYTES_LEFT, bx	;@006F3
	mov	word ptr cs:OVERLAY_BYTES_LEFT+2, ax	;@006F8
	or	ax, bx	;@006FC
	je	@@24	;@006FE
	jmp	@@17	;@00700
@@24:	pop	ds	;@00703
	ret	;@00704
@@25:	mov	bx, word ptr ds:[KERNEL_FILE_POS]	;@00705
	mov	ax, word ptr ds:[KERNEL_FILE_POS+2]	;@00709
	push	ax	;@0070C
	push	bx	;@0070D
	xor	ax, ax	;@0070E
	mov	bx, word ptr ds:[KHDR_RELOC_OFFSET]	;@00710
	pop	dx	;@00714
	pop	cx	;@00715
	add	bx, dx	;@00716
	adc	ax, cx	;@00718
	mov	cx, ax	;@0071A
	mov	dx, bx	;@0071C
	mov	bx, word ptr ds:[KERNEL_HANDLE]	;@0071E
	xor	ax, ax	;@00722
	mov	ah, 42h	;@00724
	int	21h	;@00726
@@26:	mov	dx, word ptr ds:[KHDR_RELOC_COUNT]	;@00728
	cmp	dx, 0	;@0072C
	jne	@@27	;@0072F
	ret	;@00731
@@27:	xor	cx, cx	;@00732
	mov	cx, 1	;@00734
	cmp	dx, cx	;@00737
	jge	@@28	;@00739
	mov	cx, dx	;@0073B
@@28:	sub	word ptr ds:[KHDR_RELOC_COUNT], cx	;@0073D
	shl	cx, 1	;@00741
	shl	cx, 1	;@00743
	mov	dx, offset RELOC_BUFFER	;@00745
	mov	bx, word ptr ds:[KERNEL_HANDLE]	;@00748
	mov	ah, 3Fh	;@0074C
	int	21h	;@0074E
	jae	@@30	;@00750
	push	cs	;@00752
	pop	ds	;@00753
	jmp	@@29	;@00754
MSG_READ_RELOC	equ	$
	db	'Error reading relocation data$'	;@00757
@@29:	mov	dx, offset MSG_READ_RELOC	;@00775
	jmp	FATAL_MESSAGE	;@00778
@@30:	cmp	ax, cx	;@0077B
	jge	@@32	;@0077D
	push	cs	;@0077F
	pop	ds	;@00780
	jmp	@@31	;@00781
MSG_READ_RELOC_2	equ	$
	db	'Error reading relocation data$'	;@00784
@@31:	mov	dx, offset MSG_READ_RELOC_2	;@007A2
	jmp	FATAL_MESSAGE	;@007A5
@@32:	shr	cx, 1	;@007A8
	shr	cx, 1	;@007AA
	xor	bx, bx	;@007AC
	mov	dx, word ptr ds:[KERNEL_RELOC_BASE]	;@007AE
@@33:	mov	si, word ptr ds:[bx+RELOC_BUFFER]	;@007B2
	mov	ax, word ptr ds:[bx+RELOC_BUFFER+2]	;@007B6
	add	ax, dx	;@007BA
	mov	es, ax	;@007BC
	add	word ptr es:[si], dx	;@007BE
	add	bx, 4	;@007C1
	sub	cx, 1	;@007C4
	jne	@@33	;@007C7
	jmp	@@26	;@007C9

; LOAD_KERNEL: the kernel overlay bound into the program's own file loaded: the file opened if it
; is not (OPEN_KERNEL); the parameter block got by function 19h (KERNEL_CALL_STUBS:
; SVC_DATA_AREA). When its byte 35h (PB_KERNEL_LATER) is 0 the overlay at BIND_KERNEL_POS is loaded into a kept DOS
; block (LOAD_EXE_AT) and its start, load segment and paragraphs are put at its 13h to 19h
; (PARAM_KERNEL_IP, _CS, _SEG, _PARAS) and in KERNEL_START_IP/CS, KERNEL_SEG_LOADED, and the file
; closed; else the open handle and BIND_KERNEL_POS are put at its 1Bh and 1Dh for the overlay to
; be read later, and KERNEL_HANDLE forgotten.
LOAD_KERNEL:	push	ds	;@007CC
	push	es	;@007CD
	push	si	;@007CE
	push	cs	;@007CF
	pop	ds	;@007D0
	cmp	word ptr ds:[KERNEL_HANDLE], -1	;@007D1
	jne	@@1	;@007D6
	call	OPEN_KERNEL	;@007D8
@@1:	nosmart	;@007DB
	call	far ptr KERNEL_CALL_STUBS
	smart
	mov	si, ax	;@007E0
	mov	es, dx	;@007E2
	cmp	byte ptr es:[si+PB_KERNEL_LATER], 0	;@007E4
	jne	@@2	;@007E9
	call	@@4	;@007EB
	call	CLOSE_KERNEL	;@007EE
	jmp	@@3	;@007F1
@@2:	mov	ax, word ptr ds:[KERNEL_HANDLE]	;@007F4
	mov	word ptr es:[si+PB_KERNEL_HANDLE], ax	;@007F7
	mov	bx, word ptr ds:[BIND_KERNEL_POS]	;@007FB
	mov	ax, word ptr ds:[BIND_KERNEL_POS+2]	;@007FF
	mov	word ptr es:[si+PB_KERNEL_POS], bx	;@00802
	mov	word ptr es:[si+PB_KERNEL_POS+2], ax	;@00806
	mov	word ptr ds:[KERNEL_HANDLE], 0FFFFh	;@0080A
@@3:	pop	si	;@00810
	pop	es	;@00811
	pop	ds	;@00812
	ret	;@00813
@@4:	mov	bx, word ptr ds:[BIND_KERNEL_POS]	;@00814
	mov	ax, word ptr ds:[BIND_KERNEL_POS+2]	;@00818
	mov	byte ptr cs:KERNEL_KEEP_BLOCK, 1	;@0081B
	call	LOAD_EXE_AT	;@00821
	mov	byte ptr cs:KERNEL_KEEP_BLOCK, 0	;@00824
	mov	word ptr ds:[KERNEL_START_IP], bx	;@0082A
	mov	word ptr ds:[KERNEL_START_CS], ax	;@0082E
	mov	word ptr es:[si+PB_KERNEL_IP], bx	;@00831
	mov	word ptr es:[si+PB_KERNEL_CS], ax	;@00835
	mov	ax, word ptr cs:KERNEL_LOAD_SEG	;@00839
	mov	word ptr es:[si+PB_KERNEL_SEG], ax	;@0083D
	mov	word ptr cs:KERNEL_SEG_LOADED, ax	;@00841
	mov	ax, word ptr cs:KERNEL_IMAGE_PARAS	;@00845
	mov	word ptr es:[si+PB_KERNEL_PARAS], ax	;@00849
	ret	;@0084D

; READ_BIND_RECORD: the program's own EXE header read (OWN_EXE_HEADER, "MZ") and the binder's
; record 200h bytes before the header's end read into BIND_SIGNATURE (10h bytes: "AI",
; BIND_KERNEL_POS, BIND_IMAGE_POS); AX 0 when it is there, FFFFh when not (or on a DOS error). (It
; was named READ_EXE_HEADER.)
READ_BIND_RECORD:	mov	dx, offset OWN_EXE_HEADER	;@0084E
	mov	cx, 24h	;@00851
	mov	bx, word ptr ds:[KERNEL_HANDLE]	;@00854
	mov	ah, 3Fh	;@00858
	int	21h	;@0085A
	jae	@@1	;@0085C
	jmp	@@7	;@0085E
@@1:	mov	bx, dx	;@00861
	mov	ax, word ptr [bx]	;@00863
	cmp	ax, 5A4Dh	;@00865
	je	@@2	;@00868
	jmp	@@7	;@0086A
@@2:	mov	bx, word ptr ds:[OWN_HDR_PARAGRAPHS]	;@0086D
	cmp	bx, 20h	;@00871
	jg	@@3	;@00874
	jmp	@@7	;@00876
@@3:	sub	bx, 20h	;@00879
	mov	al, 4	;@0087C
	call	SHIFT_LEFT_32	;@0087E
	mov	cx, ax	;@00881
	mov	dx, bx	;@00883
	xor	al, al	;@00885
	mov	bx, word ptr ds:[KERNEL_HANDLE]	;@00887
	mov	ah, 42h	;@0088B
	int	21h	;@0088D
	jae	@@4	;@0088F
	jmp	@@7	;@00891
@@4:	mov	cx, 10h	;@00894
	mov	dx, offset BIND_SIGNATURE	;@00897
	mov	ah, 3Fh	;@0089A
	int	21h	;@0089C
	jae	@@5	;@0089E
	jmp	@@7	;@008A0
@@5:	cmp	word ptr ds:[BIND_SIGNATURE], 4941h	;@008A3
	je	@@6	;@008A9
	jmp	@@7	;@008AB
@@6:	mov	ax, 0	;@008AE
	jmp	@@8	;@008B1
@@7:	mov	ax, 0FFFFh	;@008B4
@@8:	ret	;@008B7

; LOAD_KERNEL_IMAGE: the kernel image at BIND_IMAGE_POS in the program's own file loaded
; (LOAD_EXE_AT, its block not kept); KERNEL_FAR_ENTRY set to its start segment with offset 0 and
; KERNEL_UNLOCATED cleared. (It was named SEEK_KERNEL_IMAGE.)
LOAD_KERNEL_IMAGE:	mov	word ptr ds:[KERNEL_EXTRA_PARAS], 0	;@008B8
	mov	bx, word ptr ds:[BIND_IMAGE_POS]	;@008BE
	mov	ax, word ptr ds:[BIND_IMAGE_POS+2]	;@008C2
	call	LOAD_EXE_AT	;@008C5
	xor	bx, bx	;@008C8
	mov	word ptr ds:[KERNEL_FAR_ENTRY], bx	;@008CA
	mov	word ptr ds:[KERNEL_FAR_ENTRY+2], ax	;@008CE
	mov	byte ptr ds:[KERNEL_UNLOCATED], 0	;@008D1
	ret	;@008D6

; PROGRAM_PATH: AX:BX = the program's own path, after its environment.
PROGRAM_PATH:	push	es	;@008D7
	mov	ah, 62h	;@008D8
	int	21h	;@008DA
	mov	es, bx	;@008DC
	mov	ax, word ptr es:[PSP_ENVIRONMENT]	;@008DE
	mov	es, ax	;@008E2
	xor	di, di	;@008E4
	xor	al, al	;@008E6
@@1:	mov	cx, 0FFFFh	;@008E8
	repne scasb	;@008EB
	cmp	al, byte ptr es:[di]	;@008ED
	je	@@2	;@008F0
	jmp	@@1	;@008F2
@@2:	add	di, 3	;@008F4
	mov	ax, es	;@008F7
	mov	bx, di	;@008F9
	pop	es	;@008FB
	ret	;@008FC

; OPEN_OWN_FILE: the program's own file opened (OWN_PATH, from PROGRAM_PATH) and its bind record
; read (READ_BIND_RECORD): AX = the handle (left open in KERNEL_HANDLE) when there is a record
; with a kernel position (BIND_KERNEL_POS's high word not FFFFh); else the file closed and AX
; FFFFh. A harmless bug: the pop es at 00959 has no push and takes the return address of call
; @@1, so the ret returns straight to the caller with ES 090Ah.
OPEN_OWN_FILE:	call	PROGRAM_PATH	;@008FD
	mov	word ptr ds:[OWN_PATH], bx	;@00900
	mov	word ptr ds:[OWN_PATH+2], ax	;@00904
	call	@@1	;@00907
	ret	;@0090A
@@1:	mov	bx, word ptr ds:[OWN_PATH]	;@0090B
	mov	ax, word ptr ds:[OWN_PATH+2]	;@0090F
	push	ds	;@00912
	mov	ds, ax	;@00913
	mov	dx, bx	;@00915
	xor	al, al	;@00917
	mov	ah, 3Dh	;@00919
	int	21h	;@0091B
	pop	ds	;@0091D
	jae	@@2	;@0091E
	mov	ax, 0FFFFh	;@00920
	jmp	@@7	;@00923
@@2:	mov	word ptr ds:[KERNEL_HANDLE], ax	;@00926
	mov	bx, ax	;@00929
	call	READ_BIND_RECORD	;@0092B
	cmp	ax, 0FFFFh	;@0092E
	jne	@@3	;@00931
	jmp	@@5	;@00933
@@3:	mov	bx, word ptr ds:[BIND_KERNEL_POS]	;@00936
	mov	ax, word ptr ds:[BIND_KERNEL_POS+2]	;@0093A
	cmp	ax, 0FFFFh	;@0093D
	jne	@@4	;@00940
	jmp	@@5	;@00942
@@4:	jmp	@@6	;@00945
@@5:	mov	bx, word ptr ds:[KERNEL_HANDLE]	;@00948
	mov	ah, 3Eh	;@0094C
	int	21h	;@0094E
	mov	ax, 0FFFFh	;@00950
	jmp	@@7	;@00953
@@6:	mov	ax, word ptr ds:[KERNEL_HANDLE]	;@00956
@@7:	pop	es	;@00959
	ret	;@0095A

; QUERY_KERNEL_RESIDENT: the resident kernel's INT 21h hook asked (AH=2Bh with CX:DX = "AI?A");
; the answer is not used (every register is restored and both branches go on).
QUERY_KERNEL_RESIDENT:	push	ax	;@0095B
	push	bx	;@0095C
	push	cx	;@0095D
	push	dx	;@0095E
	mov	cx, 4149h	;@0095F
	mov	dx, 413Fh	;@00962
	mov	ah, 2Bh	;@00965
	int	21h	;@00967
	cmp	al, 0FFh	;@00969
	jne	@@1	;@0096B
	jmp	@@1	;@0096D
@@1:	pop	dx	;@00970
	pop	cx	;@00971
	pop	bx	;@00972
	pop	ax	;@00973
	ret	;@00974

; FIND_KERNEL_FILE: carry unless the kernel is found in the program's own file.
FIND_KERNEL_FILE:	call	QUERY_KERNEL_RESIDENT	;@00975
	call	OPEN_OWN_FILE	;@00978
	cmp	ax, 0FFFFh	;@0097B
	je	@@1	;@0097E
	clc	;@00980
	ret	;@00981
@@1:	stc	;@00982
	ret	;@00983

; OPEN_KERNEL: the kernel file opened ("Cannot open kernel").
OPEN_KERNEL:	mov	bx, word ptr ds:[OWN_PATH]	;@00984
	mov	ax, word ptr ds:[OWN_PATH+2]	;@00988
	push	ds	;@0098B
	mov	ds, ax	;@0098C
	mov	dx, bx	;@0098E
	xor	al, al	;@00990
	mov	ah, 3Dh	;@00992
	int	21h	;@00994
	jae	@@2	;@00996
	push	cs	;@00998
	pop	ds	;@00999
	jmp	@@1	;@0099A
MSG_OPEN_KERNEL	equ	$
	db	'Cannot open kernel$'	;@0099D
@@1:	mov	dx, offset MSG_OPEN_KERNEL	;@009B0
	jmp	FATAL_MESSAGE	;@009B3
@@2:	pop	ds	;@009B6
	mov	word ptr ds:[KERNEL_HANDLE], ax	;@009B7
	ret	;@009BA

; CLOSE_KERNEL: the kernel file closed ("Error closing file"). It is followed (009EF) by code
; nothing reaches: the loader's UPPER_CASE, the CX bytes at DS:SI made upper case.
CLOSE_KERNEL:	mov	bx, word ptr ds:[KERNEL_HANDLE]	;@009BB
	cmp	bx, -1	;@009BF
	je	@@3	;@009C2
	mov	ah, 3Eh	;@009C4
	int	21h	;@009C6
	jae	@@2	;@009C8
	push	cs	;@009CA
	pop	ds	;@009CB
	jmp	@@1	;@009CC
MSG_CLOSE_FILE	equ	$
	db	'Error closing file$'	;@009CF
@@1:	mov	dx, offset MSG_CLOSE_FILE	;@009E2
	jmp	FATAL_MESSAGE	;@009E5
@@2:	mov	word ptr ds:[KERNEL_HANDLE], 0FFFFh	;@009E8
@@3:	ret	;@009EE
	push	si	;@009EF
	push	cx	;@009F0
	push	ax	;@009F1
	cld	;@009F2
@@4:	cmp	cx, 0	;@009F3
	jle	@@6	;@009F6
	mov	al, byte ptr [si]	;@009F8
	cmp	al, 61h	;@009FA
	jb	@@5	;@009FC
	cmp	al, 7Ah	;@009FE
	ja	@@5	;@00A00
	sub	al, 20h	;@00A02
@@5:	mov	byte ptr [si], al	;@00A04
	inc	si	;@00A06
	dec	cx	;@00A07
	jmp	@@4	;@00A08
@@6:	pop	ax	;@00A0A
	pop	cx	;@00A0B
	pop	si	;@00A0C
	ret	;@00A0D

; ERROR_NO_KERNEL: "OS/x86: Cannot find operating system kernel". It is followed (00A45) by code
; nothing reaches: the loader's _KERNEL_START without its FIND_KERNEL call.
ERROR_NO_KERNEL:	push	cs	;@00A0E
	pop	ds	;@00A0F
	jmp	@@1	;@00A10
MSG_NO_KERNEL	equ	$
	db	'OS/x86: Cannot find operating system kernel$'	;@00A13
@@1:	mov	dx, offset MSG_NO_KERNEL	;@00A3F
	jmp	FATAL_MESSAGE	;@00A42
	cmp	byte ptr cs:KERNEL_NOT_RESIDENT, 0	;@00A45
	jne	@@2	;@00A4B
	call	@@3	;@00A4D
	mov	ax, 0	;@00A50
	retf	;@00A53
@@2:	call	LOAD_KERNEL	;@00A54
	call	@@3	;@00A57
	mov	ax, 0	;@00A5A
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@00A5D
@@3:	mov	bx, seg DRIVER_HEADER	;@00A62
	mov	cx, seg DRIVER_HEADER	;@00A65
	mov	si, offset DOS_CALL_FAR	;@00A68
	mov	di, offset DOS_CALL_FAR_2	;@00A6B
	mov	ax, 0FFFFh	;@00A6E
	call	dword ptr cs:KERNEL_FAR_ENTRY	;@00A71
	ret	;@00A76

; KERNEL_CALL_STUBS: far entries that load the kernel if need be (ENSURE_KERNEL_LOADED) and pass
; their function number (AX) to KERNEL_FAR_ENTRY, which BIND_KERNEL makes SVC_ENTRY. This first
; one is function 19h (SVC_DATA_AREA), called by LOAD_KERNEL; it gives DX:AX 0 when no kernel is
; found. The 34 after it (functions 1 to 6, 8 to 17h and 1Ah to 25h; those for 1, 2 and 3 at
; 00A91, 00AA9 and 00AC1 have no label) are the same code but end the program (ERROR_NO_KERNEL)
; instead; none of them is called.
KERNEL_CALL_STUBS:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00A77
	je	@@1	;@00A7D
	call	ENSURE_KERNEL_LOADED	;@00A7F
	jae	@@1	;@00A82
	xor	dx, dx	;@00A84
	xor	ax, ax	;@00A86
	retf	;@00A88
@@1:	mov	ax, 19h	;@00A89
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@00A8C
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00A91
	je	@@2	;@00A97
	call	ENSURE_KERNEL_LOADED	;@00A99
	jae	@@2	;@00A9C
	call	ERROR_NO_KERNEL	;@00A9E
@@2:	mov	ax, 1	;@00AA1
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@00AA4
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00AA9
	je	@@3	;@00AAF
	call	ENSURE_KERNEL_LOADED	;@00AB1
	jae	@@3	;@00AB4
	call	ERROR_NO_KERNEL	;@00AB6
@@3:	mov	ax, 2	;@00AB9
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@00ABC
	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00AC1
	je	@@4	;@00AC7
	call	ENSURE_KERNEL_LOADED	;@00AC9
	jae	@@4	;@00ACC
	call	ERROR_NO_KERNEL	;@00ACE
@@4:	mov	ax, 3	;@00AD1
	jmp	dword ptr cs:KERNEL_FAR_ENTRY	;@00AD4
; KERNEL_CALL_04_STUB: Driver stub for kernel function 4. Makes sure the kernel is loaded if
; needed, then sets AX to 4 and jumps to the kernel's far entry.
; (It was named KERNEL_FUNC_04_STUB.)
KERNEL_CALL_04_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00AD9
	je	@@1	;@00ADF
	call	ENSURE_KERNEL_LOADED	;@00AE1
	jae	@@1	;@00AE4
	call	ERROR_NO_KERNEL	;@00AE6
@@1:	mov	ax, 4	;@00AE9
@@2:	jmp	dword ptr cs:[35Bh]	;@00AEC
; KERNEL_CALL_05_STUB: Driver far entry stub: loads the kernel if needed (error if it cannot),
; then jumps to the kernel's far entry with AX 5.
KERNEL_CALL_05_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00AF1
	je	@@1	;@00AF7
	call	ENSURE_KERNEL_LOADED	;@00AF9
	jae	@@1	;@00AFC
	call	ERROR_NO_KERNEL	;@00AFE
@@1:	mov	ax, 5	;@00B01
@@2:	jmp	dword ptr cs:[35Bh]	;@00B04
; KERNEL_CALL_06_STUB: Driver entry stub for kernel function 6. Loads the kernel first if
; needed, then jumps to the kernel with AX set to 6.
; (It was named KERNEL_FUNC_06_STUB.)
KERNEL_CALL_06_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00B09
	je	@@1	;@00B0F
	call	ENSURE_KERNEL_LOADED	;@00B11
	jae	@@1	;@00B14
	call	ERROR_NO_KERNEL	;@00B16
@@1:	mov	ax, 6	;@00B19
@@2:	jmp	dword ptr cs:[35Bh]	;@00B1C
; KERNEL_CALL_08_STUB: Kernel call stub: loads the kernel if needed (failing with the no kernel
; error) and jumps to the kernel entry with AX=8.
KERNEL_CALL_08_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00B21
	je	@@1	;@00B27
	call	ENSURE_KERNEL_LOADED	;@00B29
	jae	@@1	;@00B2C
	call	ERROR_NO_KERNEL	;@00B2E
@@1:	mov	ax, 8	;@00B31
@@2:	jmp	dword ptr cs:[35Bh]	;@00B34
; KERNEL_CALL_09_STUB: Driver stub. Loads the kernel if need be, then calls kernel function 9
; (AX = 9).
KERNEL_CALL_09_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00B39
	je	@@1	;@00B3F
	call	ENSURE_KERNEL_LOADED	;@00B41
	jae	@@1	;@00B44
	call	ERROR_NO_KERNEL	;@00B46
@@1:	mov	ax, 9	;@00B49
@@2:	jmp	dword ptr cs:[35Bh]	;@00B4C
; KERNEL_CALL_0A_STUB: Driver far entry stub. Loads the kernel if needed and stops with an error
; if it cannot. Then calls kernel function 0Ah with AX set to 0Ah.
KERNEL_CALL_0A_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00B51
	je	@@1	;@00B57
	call	ENSURE_KERNEL_LOADED	;@00B59
	jae	@@1	;@00B5C
	call	ERROR_NO_KERNEL	;@00B5E
@@1:	mov	ax, 0Ah	;@00B61
@@2:	jmp	dword ptr cs:[35Bh]	;@00B64
; KERNEL_CALL_0B_STUB: Driver entry stub for kernel request 0Bh. Makes sure the kernel is
; loaded if needed, sets AX = 0Bh and jumps to the kernel entry.
; (It was named KERNEL_REQUEST_0B_STUB.)
KERNEL_CALL_0B_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00B69
	je	@@1	;@00B6F
	call	ENSURE_KERNEL_LOADED	;@00B71
	jae	@@1	;@00B74
	call	ERROR_NO_KERNEL	;@00B76
@@1:	mov	ax, 0Bh	;@00B79
@@2:	jmp	dword ptr cs:[35Bh]	;@00B7C
; KERNEL_CALL_0C_STUB: Driver far entry for kernel function 0Ch. It makes sure the kernel is
; loaded if need be, sets AX=0Ch, and jumps through the kernel's far entry at cs:[35Bh].
KERNEL_CALL_0C_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00B81
	je	@@1	;@00B87
	call	ENSURE_KERNEL_LOADED	;@00B89
	jae	@@1	;@00B8C
	call	ERROR_NO_KERNEL	;@00B8E
@@1:	mov	ax, 0Ch	;@00B91
@@2:	jmp	dword ptr cs:[35Bh]	;@00B94
; KERNEL_CALL_0D_STUB: Driver stub for kernel function 0Dh. Makes sure the kernel is loaded if
; needed, then sets AX to 0Dh and jumps to the kernel's far entry.
; (It was named KERNEL_FUNC_0D_STUB.)
KERNEL_CALL_0D_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00B99
	je	@@1	;@00B9F
	call	ENSURE_KERNEL_LOADED	;@00BA1
	jae	@@1	;@00BA4
	call	ERROR_NO_KERNEL	;@00BA6
@@1:	mov	ax, 0Dh	;@00BA9
@@2:	jmp	dword ptr cs:[35Bh]	;@00BAC
; KERNEL_CALL_0E_STUB: Driver far entry stub: loads the kernel if needed (error if it cannot),
; then jumps to the kernel's far entry with AX 0Eh.
KERNEL_CALL_0E_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00BB1
	je	@@1	;@00BB7
	call	ENSURE_KERNEL_LOADED	;@00BB9
	jae	@@1	;@00BBC
	call	ERROR_NO_KERNEL	;@00BBE
@@1:	mov	ax, 0Eh	;@00BC1
@@2:	jmp	dword ptr cs:[35Bh]	;@00BC4
; KERNEL_CALL_0F_STUB: Driver entry stub for kernel function 0Fh. Loads the kernel first if
; needed, then jumps to the kernel with AX set to 0Fh.
; (It was named KERNEL_FUNC_0F_STUB.)
KERNEL_CALL_0F_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00BC9
	je	@@1	;@00BCF
	call	ENSURE_KERNEL_LOADED	;@00BD1
	jae	@@1	;@00BD4
	call	ERROR_NO_KERNEL	;@00BD6
@@1:	mov	ax, 0Fh	;@00BD9
@@2:	jmp	dword ptr cs:[35Bh]	;@00BDC
; KERNEL_CALL_10_STUB: Kernel call stub: loads the kernel if needed (failing with the no kernel
; error) and jumps to the kernel entry with AX=10h.
KERNEL_CALL_10_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00BE1
	je	@@1	;@00BE7
	call	ENSURE_KERNEL_LOADED	;@00BE9
	jae	@@1	;@00BEC
	call	ERROR_NO_KERNEL	;@00BEE
@@1:	mov	ax, 10h	;@00BF1
@@2:	jmp	dword ptr cs:[35Bh]	;@00BF4
; KERNEL_CALL_11_STUB: Driver stub. Loads the kernel if need be, then calls kernel function 11h
; (AX = 11h).
KERNEL_CALL_11_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00BF9
	je	@@1	;@00BFF
	call	ENSURE_KERNEL_LOADED	;@00C01
	jae	@@1	;@00C04
	call	ERROR_NO_KERNEL	;@00C06
@@1:	mov	ax, 11h	;@00C09
@@2:	jmp	dword ptr cs:[35Bh]	;@00C0C
; KERNEL_CALL_12_STUB: Driver far entry stub. Loads the kernel if needed and stops with an error
; if it cannot. Then calls kernel function 12h with AX set to 12h.
KERNEL_CALL_12_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00C11
	je	@@1	;@00C17
	call	ENSURE_KERNEL_LOADED	;@00C19
	jae	@@1	;@00C1C
	call	ERROR_NO_KERNEL	;@00C1E
@@1:	mov	ax, 12h	;@00C21
@@2:	jmp	dword ptr cs:[35Bh]	;@00C24
; KERNEL_CALL_13_STUB: Driver entry stub for kernel request 13h. Makes sure the kernel is
; loaded if needed, sets AX = 13h and jumps to the kernel entry.
; (It was named KERNEL_REQUEST_13_STUB.)
KERNEL_CALL_13_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00C29
	je	@@1	;@00C2F
	call	ENSURE_KERNEL_LOADED	;@00C31
	jae	@@1	;@00C34
	call	ERROR_NO_KERNEL	;@00C36
@@1:	mov	ax, 13h	;@00C39
@@2:	jmp	dword ptr cs:[35Bh]	;@00C3C
; KERNEL_CALL_14_STUB: Driver far entry for kernel function 14h. It makes sure the kernel is
; loaded if need be, sets AX=14h, and jumps through the kernel's far entry at cs:[35Bh].
KERNEL_CALL_14_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00C41
	je	@@1	;@00C47
	call	ENSURE_KERNEL_LOADED	;@00C49
	jae	@@1	;@00C4C
	call	ERROR_NO_KERNEL	;@00C4E
@@1:	mov	ax, 14h	;@00C51
@@2:	jmp	dword ptr cs:[35Bh]	;@00C54
; KERNEL_CALL_15_STUB: Driver stub for kernel function 15h. Makes sure the kernel is loaded if
; needed, then sets AX to 15h and jumps to the kernel's far entry.
; (It was named KERNEL_FUNC_15_STUB.)
KERNEL_CALL_15_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00C59
	je	@@1	;@00C5F
	call	ENSURE_KERNEL_LOADED	;@00C61
	jae	@@1	;@00C64
	call	ERROR_NO_KERNEL	;@00C66
@@1:	mov	ax, 15h	;@00C69
@@2:	jmp	dword ptr cs:[35Bh]	;@00C6C
; KERNEL_CALL_16_STUB: Driver far entry stub: loads the kernel if needed (error if it cannot),
; then jumps to the kernel's far entry with AX 16h.
KERNEL_CALL_16_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00C71
	je	@@1	;@00C77
	call	ENSURE_KERNEL_LOADED	;@00C79
	jae	@@1	;@00C7C
	call	ERROR_NO_KERNEL	;@00C7E
@@1:	mov	ax, 16h	;@00C81
@@2:	jmp	dword ptr cs:[35Bh]	;@00C84
; KERNEL_CALL_17_STUB: Driver entry stub for kernel function 17h. Loads the kernel first if
; needed, then jumps to the kernel with AX set to 17h.
; (It was named KERNEL_FUNC_17_STUB.)
KERNEL_CALL_17_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00C89
	je	@@1	;@00C8F
	call	ENSURE_KERNEL_LOADED	;@00C91
	jae	@@1	;@00C94
	call	ERROR_NO_KERNEL	;@00C96
@@1:	mov	ax, 17h	;@00C99
@@2:	jmp	dword ptr cs:[35Bh]	;@00C9C
; KERNEL_CALL_1A_STUB: Kernel call stub: loads the kernel if needed (failing with the no kernel
; error) and jumps to the kernel entry with AX=1Ah.
KERNEL_CALL_1A_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00CA1
	je	@@1	;@00CA7
	call	ENSURE_KERNEL_LOADED	;@00CA9
	jae	@@1	;@00CAC
	call	ERROR_NO_KERNEL	;@00CAE
@@1:	mov	ax, 1Ah	;@00CB1
@@2:	jmp	dword ptr cs:[35Bh]	;@00CB4
; KERNEL_CALL_1B_STUB: Driver stub. Loads the kernel if need be, then calls kernel function 1Bh
; (AX = 1Bh).
KERNEL_CALL_1B_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00CB9
	je	@@1	;@00CBF
	call	ENSURE_KERNEL_LOADED	;@00CC1
	jae	@@1	;@00CC4
	call	ERROR_NO_KERNEL	;@00CC6
@@1:	mov	ax, 1Bh	;@00CC9
@@2:	jmp	dword ptr cs:[35Bh]	;@00CCC
; KERNEL_CALL_1C_STUB: Driver far entry stub. Loads the kernel if needed and stops with an error
; if it cannot. Then calls kernel function 1Ch with AX set to 1Ch.
KERNEL_CALL_1C_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00CD1
	je	@@1	;@00CD7
	call	ENSURE_KERNEL_LOADED	;@00CD9
	jae	@@1	;@00CDC
	call	ERROR_NO_KERNEL	;@00CDE
@@1:	mov	ax, 1Ch	;@00CE1
@@2:	jmp	dword ptr cs:[35Bh]	;@00CE4
; KERNEL_CALL_1D_STUB: Driver entry stub for kernel request 1Dh. Makes sure the kernel is
; loaded if needed, sets AX = 1Dh and jumps to the kernel entry.
; (It was named KERNEL_REQUEST_1D_STUB.)
KERNEL_CALL_1D_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00CE9
	je	@@1	;@00CEF
	call	ENSURE_KERNEL_LOADED	;@00CF1
	jae	@@1	;@00CF4
	call	ERROR_NO_KERNEL	;@00CF6
@@1:	mov	ax, 1Dh	;@00CF9
@@2:	jmp	dword ptr cs:[35Bh]	;@00CFC
; KERNEL_CALL_1E_STUB: Driver far entry for kernel function 1Eh. It makes sure the kernel is
; loaded if need be, sets AX=1Eh, and jumps through the kernel's far entry at cs:[35Bh].
KERNEL_CALL_1E_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00D01
	je	@@1	;@00D07
	call	ENSURE_KERNEL_LOADED	;@00D09
	jae	@@1	;@00D0C
	call	ERROR_NO_KERNEL	;@00D0E
@@1:	mov	ax, 1Eh	;@00D11
@@2:	jmp	dword ptr cs:[35Bh]	;@00D14
; KERNEL_CALL_1F_STUB: Driver stub for kernel function 1Fh. Makes sure the kernel is loaded if
; needed, then sets AX to 1Fh and jumps to the kernel's far entry.
; (It was named KERNEL_FUNC_1F_STUB.)
KERNEL_CALL_1F_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00D19
	je	@@1	;@00D1F
	call	ENSURE_KERNEL_LOADED	;@00D21
	jae	@@1	;@00D24
	call	ERROR_NO_KERNEL	;@00D26
@@1:	mov	ax, 1Fh	;@00D29
@@2:	jmp	dword ptr cs:[35Bh]	;@00D2C
; KERNEL_CALL_20_STUB: Driver far entry stub: loads the kernel if needed (error if it cannot),
; then jumps to the kernel's far entry with AX 20h.
KERNEL_CALL_20_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00D31
	je	@@1	;@00D37
	call	ENSURE_KERNEL_LOADED	;@00D39
	jae	@@1	;@00D3C
	call	ERROR_NO_KERNEL	;@00D3E
@@1:	mov	ax, 20h	;@00D41
@@2:	jmp	dword ptr cs:[35Bh]	;@00D44
; KERNEL_CALL_21_STUB: Driver entry stub for kernel function 21h. Loads the kernel first if
; needed, then jumps to the kernel with AX set to 21h.
; (It was named KERNEL_FUNC_21_STUB.)
KERNEL_CALL_21_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00D49
	je	@@1	;@00D4F
	call	ENSURE_KERNEL_LOADED	;@00D51
	jae	@@1	;@00D54
	call	ERROR_NO_KERNEL	;@00D56
@@1:	mov	ax, 21h	;@00D59
@@2:	jmp	dword ptr cs:[35Bh]	;@00D5C
; KERNEL_CALL_22_STUB: Kernel call stub: loads the kernel if needed (failing with the no kernel
; error) and jumps to the kernel entry with AX=22h.
KERNEL_CALL_22_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00D61
	je	@@1	;@00D67
	call	ENSURE_KERNEL_LOADED	;@00D69
	jae	@@1	;@00D6C
	call	ERROR_NO_KERNEL	;@00D6E
@@1:	mov	ax, 22h	;@00D71
@@2:	jmp	dword ptr cs:[35Bh]	;@00D74
; KERNEL_CALL_23_STUB: Driver stub. Loads the kernel if need be, then calls kernel function 23h
; (AX = 23h).
KERNEL_CALL_23_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00D79
	je	@@1	;@00D7F
	call	ENSURE_KERNEL_LOADED	;@00D81
	jae	@@1	;@00D84
	call	ERROR_NO_KERNEL	;@00D86
@@1:	mov	ax, 23h	;@00D89
@@2:	jmp	dword ptr cs:[35Bh]	;@00D8C
; KERNEL_CALL_24_STUB: Driver far entry stub. Loads the kernel if needed and stops with an error
; if it cannot. Then calls kernel function 24h with AX set to 24h.
KERNEL_CALL_24_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00D91
	je	@@1	;@00D97
	call	ENSURE_KERNEL_LOADED	;@00D99
	jae	@@1	;@00D9C
	call	ERROR_NO_KERNEL	;@00D9E
@@1:	mov	ax, 24h	;@00DA1
@@2:	jmp	dword ptr cs:[35Bh]	;@00DA4
; KERNEL_CALL_25_STUB: Driver entry stub for kernel request 25h. Makes sure the kernel is
; loaded if needed, sets AX = 25h and jumps to the kernel entry.
; (It was named KERNEL_REQUEST_25_STUB.)
KERNEL_CALL_25_STUB:	cmp	byte ptr cs:KERNEL_UNLOCATED, 0	;@00DA9
	je	@@1	;@00DAF
	call	ENSURE_KERNEL_LOADED	;@00DB1
	jae	@@1	;@00DB4
	call	ERROR_NO_KERNEL	;@00DB6
@@1:	mov	ax, 25h	;@00DB9
@@2:	jmp	dword ptr cs:[35Bh]	;@00DBC

; SHIFT_RIGHT_32, SHIFT_LEFT_32: 32-bit shifts.
; SHIFT_RIGHT_32: AX:BX shifted right by CL, only the low word kept: BX gets it, AX is cleared (CH
; is changed). SHR_32 (04814) is the same code.
SHIFT_RIGHT_32:	mov	ch, cl	;@00DC1
	shr	bx, cl	;@00DC3
	mov	cl, 10h	;@00DC5
	sub	cl, ch	;@00DC7
	shl	ax, cl	;@00DC9
	or	bx, ax	;@00DCB
	xor	ax, ax	;@00DCD
	ret	;@00DCF
; SHIFT_LEFT_32: BX shifted left by AL into AX:BX (AX's value at entry is not used). SHL_32
; (047F0) is the same code.
SHIFT_LEFT_32:	push	cx	;@00DD0
	mov	cl, al	;@00DD1
	mov	ch, al	;@00DD3
	mov	ax, bx	;@00DD5
	shl	bx, cl	;@00DD7
	mov	cl, 10h	;@00DD9
	sub	cl, ch	;@00DDB
	shr	ax, cl	;@00DDD
	pop	cx	;@00DDF
	ret	;@00DE0
	db	15 dup (0)	;@00DE1
; SVC_TABLE: the far routines of SVC_ENTRY, as offset and segment pairs
SVC_TABLE	dw	offset SVC_INIT, seg DRIVER_HEADER	;@00DF0
	dw	offset SVC_VERSION, seg DRIVER_HEADER	;@00DF4
	dw	offset SVC_PACKET_SIZE, seg DRIVER_HEADER	;@00DF8
	dw	offset SVC_EXEC, seg DRIVER_HEADER	;@00DFC
	dw	offset SVC_READ_DESCRIPTOR, seg DRIVER_HEADER	;@00E00
	dw	offset SVC_RUN_TASK, seg DRIVER_HEADER	;@00E04
	dw	offset SVC_STEP_TASK, seg DRIVER_HEADER	;@00E08
	dw	offset SVC_RETURN_1, seg DRIVER_HEADER	;@00E0C
	dw	offset SVC_RETURN_1, seg DRIVER_HEADER	;@00E10
	dw	offset SVC_READ_MAPPED, seg DRIVER_HEADER	;@00E14
	dw	offset SVC_WRITE_MAPPED, seg DRIVER_HEADER	;@00E18
	dw	offset SVC_GET_VALUE_2, seg DRIVER_HEADER	;@00E1C
	dw	offset SVC_SET_VALUE_2, seg DRIVER_HEADER	;@00E20
	dw	offset SVC_GET_VALUE, seg DRIVER_HEADER	;@00E24
	dw	offset SVC_SET_VALUE, seg DRIVER_HEADER	;@00E28
	dw	offset SVC_GET_GDT_ALIAS, seg DRIVER_HEADER	;@00E2C
	dw	offset SVC_GET_LAST_ERROR, seg DRIVER_HEADER	;@00E30
	dw	offset SVC_CHECK_HANDLE, seg DRIVER_HEADER	;@00E34
	dw	offset SVC_SELECTOR_TO_LINEAR, seg DRIVER_HEADER	;@00E38
	dw	offset SVC_SELECTOR_TO_LINEAR_JUMP, seg DRIVER_HEADER	;@00E3C
	dw	offset SVC_READ_LINEAR, seg DRIVER_HEADER	;@00E40
	dw	offset SVC_WRITE_LINEAR, seg DRIVER_HEADER	;@00E44
	dw	offset SVC_SET_INT16_HOOK, seg DRIVER_HEADER	;@00E48
	dw	offset SVC_OPEN_SLOT, seg DRIVER_HEADER	;@00E4C
	dw	offset SVC_RETURN_1, seg DRIVER_HEADER	;@00E50
	dw	offset SVC_DATA_AREA, seg DRIVER_HEADER	;@00E54
	dw	offset SVC_GET_CLIENT_TSS, seg DRIVER_HEADER	;@00E58
	dw	offset SVC_CLOSE_SLOT, seg DRIVER_HEADER	;@00E5C
	dw	offset SVC_QUEUE_PENDING, seg DRIVER_HEADER	;@00E60
	dw	offset SVC_SET_CALLBACK, seg DRIVER_HEADER	;@00E64
	dw	offset SVC_CALL_PM_CALLBACK, seg DRIVER_HEADER	;@00E68
	dw	offset SVC_SET_RETRIES, seg DRIVER_HEADER	;@00E6C
	dw	offset SVC_NAME_ADD, seg DRIVER_HEADER	;@00E70
	dw	offset SVC_NAME_SET_VALUE, seg DRIVER_HEADER	;@00E74
	dw	offset SVC_NAME_GET_VALUE, seg DRIVER_HEADER	;@00E78
	dw	offset SVC_NAME_ADD_2, seg DRIVER_HEADER	;@00E7C
	dw	offset SVC_SET_MODE, seg DRIVER_HEADER	;@00E80
	dw	offset SVC_GET_MODE, seg DRIVER_HEADER	;@00E84
; SVC_ENTRY: the driver's far service entry (the pointer DEVICE_IOCTL_OUTPUT gives out, and the one
; DRV_START's first jump is patched to): AX FFFFh is SVC_SET_DOS_ENTRIES; else AX without its top
; bit picks a far routine in SVC_TABLE (0 to 25h; the check lets 26h through, a bug: the ja at
; 00E9F should be jae, and 26h jumps through SVC_ENTRY's own code bytes); others return AX 1.
SVC_ENTRY:	cmp	ax, 0FFFFh	;@00E88
	jne	@@1	;@00E8B
	call	SVC_SET_DOS_ENTRIES	;@00E8D
	retf	;@00E90
@@1:	mov	bx, ax	;@00E91
	and	bx, 7FFFh	;@00E93
	shl	bx, 1	;@00E97
	shl	bx, 1	;@00E99
	cmp	bx, 98h	;@00E9B
	ja	@@2	;@00E9F
	jmp	dword ptr cs:[bx+SVC_TABLE]	;@00EA1
@@2:	mov	ax, 1	;@00EA6
	retf	;@00EA9
; SVC_SET_DOS_ENTRIES: the two far pointers in CTRL_C_STATE through which the driver calls DOS
; (DOS_CALL_FAR, DOS_CALL_FAR_2) replaced by BX:SI and CX:DI, and the transfer target and packet
; callback switched off (CLEAR_TARGET_AND_CALLBACK).
SVC_SET_DOS_ENTRIES:	mov	word ptr cs:CTRL_C_STATE+10, bx	;@00EAA
	mov	word ptr cs:CTRL_C_STATE+14, cx	;@00EAF
	mov	word ptr cs:CTRL_C_STATE+8, si	;@00EB4
	mov	word ptr cs:CTRL_C_STATE+12, di	;@00EB9
	call	CLEAR_TARGET_AND_CALLBACK	;@00EBE
	ret	;@00EC1
	ret	; (not reached)	;@00EC2
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@00EC3

; DOS_CALL_FAR, DOS_CALL_FAR_2: INT 21h as a far routine.
DOS_CALL_FAR:	int	21h	;@00ED0
	retf	;@00ED2
; DOS_CALL_FAR_2: the second copy (CTRL_C_STATE keeps a pointer to each; SVC_SET_DOS_ENTRIES can
; replace them).
DOS_CALL_FAR_2:	int	21h	;@00ED3
	retf	;@00ED5

; INIT_STATE: DRIVER_INIT's state: +10 set to 1 when DRIVER_INIT is done; +11 the XMS driver's far
; entry (INT 2Fh 4310h); +15 the handle of the XMS block taken for the kernel (unlocked and freed at
; 0016C and 025A6).
INIT_STATE	db	11h dup (0)	;@00ED6

; DRIVER_INIT: the driver's set-up, run by SVC_INIT. COMM_AREA_SEG set; A20_INIT; 18 bytes from
; the kernel's entry copied to DRV_PM_CODE:26h (PM_POOL_BASE then cleared). The kernel's pool
; found: extended memory (VCPI, XMS, PC-98 or INT 15h function 88h, above any VDISK), its size
; taken from the BIOS by the XMS block or the INT 15h hook at 0127F; or, with LOW_MEMORY_FALLBACK
; or no extended memory (trace 5Bh), three quarters of the largest DOS block. The kernel image
; moved into the pool when PARAM_LOAD_HIGH is set (AX 0Ah if it does not fit or the move fails).
; The conventional block taken; the parameter block (92h bytes from A1h) copied to the
; communication area's 58h; PACKET_TABLE_INIT, MACHINE_INIT, the coprocessor looked for
; (COMM_FPU_PRESENT), ENTER_PROTECTED, request 1Ah function 2 sent and waited for (PSP_RESET). AX 0.
DRIVER_INIT:	mov	bx, seg COMM_SEG_START	;@00EE7
	mov	es, bx	;@00EEA
	mov	word ptr ds:[COMM_AREA_SEG], bx	;@00EEC
	call	@@68	;@00EF0
	mov	byte ptr cs:INIT_STATE+10, 1	;@00EF3
	ret	;@00EF9
@@1:	mov	bx, 0FFFFh	;@00EFA
	mov	ah, 48h	;@00EFD
	call	dword ptr cs:CTRL_C_STATE+8	;@00EFF
	shr	bx, 1	;@00F04
	mov	ax, bx	;@00F06
	shr	ax, 1	;@00F08
	add	bx, ax	;@00F0A
	push	bx	;@00F0C
	xor	ax, ax	;@00F0D
	mov	ah, 48h	;@00F0F
	call	dword ptr cs:CTRL_C_STATE+8	;@00F11
	mov	bx, ax	;@00F16
	mov	al, 4	;@00F18
	call	SHL_32	;@00F1A
	mov	word ptr ds:[POOL_BASE], bx	;@00F1D
	mov	word ptr ds:[POOL_BASE+2], ax	;@00F21
	mov	word ptr ds:[POOL_NEXT], bx	;@00F24
	mov	word ptr ds:[POOL_NEXT+2], ax	;@00F28
	pop	bx	;@00F2B
	mov	al, 4	;@00F2C
	call	SHL_32	;@00F2E
	mov	word ptr ds:[POOL_SIZE], bx	;@00F31
	mov	word ptr ds:[POOL_SIZE+2], ax	;@00F35
	ret	;@00F38
@@2:	cmp	byte ptr ds:[LOW_MEMORY_FALLBACK], 0	;@00F39
	je	@@3	;@00F3E
	call	@@1	;@00F40
	jmp	@@4	;@00F43
@@3:	call	@@37	;@00F46
	mov	bx, word ptr ds:[POOL_SIZE]	;@00F49
	mov	ax, word ptr ds:[POOL_SIZE+2]	;@00F4D
	or	ax, bx	;@00F50
	jne	@@4	;@00F52
	sub	sp, 4	;@00F54
	push	bp	;@00F57
	mov	bp, sp	;@00F58
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@00F5A
	mov	word ptr [bp+TM_NUMBER], 5Bh	;@00F5F
	pop	bp	;@00F64
	call	far ptr TRACE_MESSAGE	;@00F65
	add	sp, 4	;@00F6A
	call	@@1	;@00F6D
	inc	byte ptr ds:[LOW_MEMORY_FALLBACK]	;@00F70
@@4:	ret	;@00F74
@@5:	mov	word ptr ds:[LOW_MEM_BLOCK_KB], 0	;@00F75
	mov	dx, word ptr ds:[PARAM_LOW_MEM_KB]	;@00F7B
	cmp	dx, 0	;@00F7F
	je	@@8	;@00F82
	mov	bx, 0FFFFh	;@00F84
	mov	ah, 48h	;@00F87
	call	dword ptr cs:CTRL_C_STATE+8	;@00F89
	mov	cl, 6	;@00F8E
	shr	bx, cl	;@00F90
	sub	bx, word ptr ds:[PARAM_LOW_MEM_LEAVE]	;@00F92
	cmp	bx, 0	;@00F96
	jle	@@8	;@00F99
	cmp	bx, dx	;@00F9B
	jbe	@@6	;@00F9D
	mov	bx, dx	;@00F9F
@@6:	mov	word ptr ds:[LOW_MEM_BLOCK_KB], bx	;@00FA1
	mov	cl, 6	;@00FA5
	shl	bx, cl	;@00FA7
	mov	ah, 48h	;@00FA9
	call	dword ptr cs:CTRL_C_STATE+8	;@00FAB
	jb	@@7	;@00FB0
	mov	word ptr ds:[LOW_MEM_BLOCK_SEG], ax	;@00FB2
	jmp	@@8	;@00FB5
@@7:	mov	word ptr ds:[LOW_MEM_BLOCK_KB], 0	;@00FB8
@@8:	ret	;@00FBE
@@9:	push	es	;@00FBF
	push	si	;@00FC0
	push	ax	;@00FC1
	push	bx	;@00FC2
	push	cx	;@00FC3
	mov	bx, word ptr ds:[COMM_AREA_SEG]	;@00FC4
	mov	al, 4	;@00FC8
	call	SHL_32	;@00FCA
	mov	byte ptr ds:[MOVE_DST_BASE+2], al	;@00FCD
	mov	word ptr ds:[MOVE_DST_BASE], bx	;@00FD0
	mov	cx, 80h	;@00FD4
	mov	ax, seg DRV_DATA_START	;@00FD7
	mov	es, ax	;@00FDA
	mov	si, offset DRV_DATA_START	;@00FDC
	call	@@49	;@00FDF
	pop	cx	;@00FE2
	pop	bx	;@00FE3
	pop	ax	;@00FE4
	pop	si	;@00FE5
	pop	es	;@00FE6
	ret	;@00FE7
@@10:	push	es	;@00FE8
	push	si	;@00FE9
	push	di	;@00FEA
	test	word ptr ds:[EXT_MEMORY_METHOD], 64h	;@00FEB
	je	@@11	;@00FF1
	jmp	@@19	;@00FF3
@@11:	xor	ax, ax	;@00FF6
	xor	bx, bx	;@00FF8
	mov	word ptr ds:[VDISK_TOP], bx	;@00FFA
	mov	word ptr ds:[VDISK_TOP+2], ax	;@00FFE
	call	@@9	;@01001
	jb	@@15	;@01004
	mov	di, 3	;@01006
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@01009
	mov	si, offset VDISK_NAME	;@0100D
	mov	cx, 4	;@01010
	xor	ax, ax	;@01013
	xor	bx, bx	;@01015
	repe cmpsb	;@01017
	jne	@@12	;@01019
	mov	bx, word ptr es:[BS_VDISK_KB]	;@0101B
	mov	al, 0Ah	;@01020
	call	SHL_32	;@01022
@@12:	push	ax	;@01025
	push	bx	;@01026
	mov	bx, word ptr ds:[VDISK_TOP]	;@01027
	mov	ax, word ptr ds:[VDISK_TOP+2]	;@0102B
	pop	dx	;@0102E
	pop	cx	;@0102F
	cmp	cx, ax	;@01030
	jne	@@13	;@01032
	cmp	dx, bx	;@01034
	jbe	@@14	;@01036
	mov	bx, dx	;@01038
	jmp	short @@14	;@0103A
@@13:	jl	@@14	;@0103C
	mov	ax, cx	;@0103E
	mov	bx, dx	;@01040
@@14:	mov	word ptr ds:[VDISK_TOP], bx	;@01042
	mov	word ptr ds:[VDISK_TOP+2], ax	;@01046
@@15:	xor	ax, ax	;@01049
	mov	es, ax	;@0104B
	mov	es, word ptr es:[IVT_INT19_SEG]	;@0104D
	mov	di, 12h	;@01052
	mov	si, offset VDISK_NAME	;@01055
	mov	cx, 4	;@01058
	xor	ax, ax	;@0105B
	xor	bx, bx	;@0105D
	repe cmpsb	;@0105F
	jne	@@16	;@01061
	mov	al, byte ptr es:[VDISK_HDR_FREE+2]	;@01063
	mov	bx, word ptr es:[VDISK_HDR_FREE]	;@01067
@@16:	push	ax	;@0106C
	push	bx	;@0106D
	mov	bx, word ptr ds:[VDISK_TOP]	;@0106E
	mov	ax, word ptr ds:[VDISK_TOP+2]	;@01072
	pop	dx	;@01075
	pop	cx	;@01076
	cmp	cx, ax	;@01077
	jne	@@17	;@01079
	cmp	dx, bx	;@0107B
	jbe	@@18	;@0107D
	mov	bx, dx	;@0107F
	jmp	short @@18	;@01081
@@17:	jl	@@18	;@01083
	mov	ax, cx	;@01085
	mov	bx, dx	;@01087
@@18:	mov	word ptr ds:[VDISK_TOP], bx	;@01089
	mov	word ptr ds:[VDISK_TOP+2], ax	;@0108D
	or	ax, bx	;@01090
	cmp	ax, 0	;@01092
	je	@@19	;@01095
	mov	bx, word ptr ds:[VDISK_TOP]	;@01097
	mov	ax, word ptr ds:[VDISK_TOP+2]	;@0109B
	mov	word ptr ds:[EXT_MEM_BASE], bx	;@0109E
	mov	word ptr ds:[EXT_MEM_BASE+2], ax	;@010A2
	sub	al, 10h	;@010A5
	push	ax	;@010A7
	push	bx	;@010A8
	mov	bx, word ptr ds:[EXT_MEM_SIZE]	;@010A9
	mov	ax, word ptr ds:[EXT_MEM_SIZE+2]	;@010AD
	pop	dx	;@010B0
	pop	cx	;@010B1
	sub	bx, dx	;@010B2
	sbb	ax, cx	;@010B4
	mov	word ptr ds:[EXT_MEM_SIZE], bx	;@010B6
	mov	word ptr ds:[EXT_MEM_SIZE+2], ax	;@010BA
	jmp	@@21	;@010BD
@@19:	mov	es, word ptr ds:[COMM_AREA_SEG]	;@010C0
	xor	di, di	;@010C4
	call	@@22	;@010C6
	jae	@@20	;@010C9
	mov	ax, 10h	;@010CB
	xor	bx, bx	;@010CE
	mov	word ptr ds:[EXT_MEM_BASE], bx	;@010D0
	mov	word ptr ds:[EXT_MEM_BASE+2], ax	;@010D4
	jmp	@@21	;@010D7
@@20:	mov	word ptr ds:[EXT_MEM_BASE], bx	;@010DA
	mov	word ptr ds:[EXT_MEM_BASE+2], ax	;@010DE
	mov	bx, word ptr ds:[EXT_MEM_SIZE]	;@010E1
	mov	ax, word ptr ds:[EXT_MEM_SIZE+2]	;@010E5
	sub	bx, word ptr ds:[EXT_MEM_BASE]	;@010E8
	sbb	ax, word ptr ds:[EXT_MEM_BASE+2]	;@010EC
	mov	word ptr ds:[EXT_MEM_SIZE], bx	;@010F0
	mov	word ptr ds:[EXT_MEM_SIZE+2], ax	;@010F4
	add	word ptr ds:[EXT_MEM_SIZE+2], 10h	;@010F7
@@21:	xor	di, di	;@010FC
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@010FE
	mov	cx, 100h	;@01102
	xor	ax, ax	;@01105
	rep stosb	;@01107
	pop	di	;@01109
	pop	si	;@0110A
	pop	es	;@0110B
	ret	;@0110C
@@22:	push	si	;@0110D
	push	cx	;@0110E
	push	di	;@0110F
	mov	si, offset MICROSOFT_NAME	;@01110
	mov	cx, 9	;@01113
	cld	;@01116
	repe cmpsb	;@01117
	jne	@@25	;@01119
	mov	di, MSR_FIRST	;@0111B
@@23:	cmp	word ptr es:[di+MSR_KB], 0	;@0111E
	je	@@24	;@01123
	add	di, MSR_ENTRY_SIZE	;@01125
	jmp	@@23	;@01128
@@24:	sub	di, MSR_ENTRY_SIZE	;@0112A
	mov	bx, word ptr es:[di+MSR_KB]	;@0112D
	mov	al, 0Ah	;@01131
	call	SHL_32	;@01133
	add	bx, word ptr es:[di+MSR_BASE]	;@01136
	adc	ax, word ptr es:[di+MSR_BASE+2]	;@0113A
	clc	;@0113E
	jmp	@@26	;@0113F
@@25:	stc	;@01142
@@26:	pop	di	;@01143
	pop	cx	;@01144
	pop	si	;@01145
	ret	;@01146
@@27:	test	word ptr ds:[EXT_MEMORY_METHOD], 10h	;@01147
	je	@@28	;@0114D
	mov	ah, 8	;@0114F
	call	dword ptr cs:INIT_STATE+11	;@01151
	mov	bx, ax	;@01156
	mov	al, 0Ah	;@01158
	call	SHL_32	;@0115A
	jmp	@@31	;@0115D
@@28:	test	word ptr ds:[EXT_MEMORY_METHOD], 4	;@01160
	je	@@29	;@01166
	push	ds	;@01168
	mov	ax, 40h	;@01169
	mov	ds, ax	;@0116C
	mov	al, byte ptr ds:[FMR_EXT_MEMORY]	;@0116E
	xor	ah, ah	;@01171
	shl	ax, 1	;@01173
	xor	bx, bx	;@01175
	pop	ds	;@01177
	jmp	@@31	;@01178
@@29:	test	word ptr ds:[EXT_MEMORY_METHOD], 60h	;@0117B
	je	@@30	;@01181
	xor	ax, ax	;@01183
	xor	bx, bx	;@01185
	jmp	@@31	;@01187
@@30:	mov	ah, 88h	;@0118A
	int	15h	;@0118C
	mov	bx, ax	;@0118E
	mov	al, 0Ah	;@01190
	call	SHL_32	;@01192
@@31:	mov	word ptr ds:[EXT_MEM_SIZE], bx	;@01195
	mov	word ptr ds:[EXT_MEM_SIZE+2], ax	;@01199
	ret	;@0119C
@@32:	mov	ax, seg COMM_SEG_START	;@0119D
	mov	es, ax	;@011A0
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0	;@011A2
	je	@@33	;@011A8
	call	far ptr VCPI_INIT	;@011AA
	push	ax	;@011AF
	push	bx	;@011B0
	mov	ax, seg DRV_DATA_START	;@011B1
	mov	ds, ax	;@011B4
	pop	bx	;@011B6
	pop	ax	;@011B7
	mov	word ptr ds:[EXT_FREE_BASE], bx	;@011B8
	mov	word ptr ds:[EXT_FREE_BASE+2], ax	;@011BC
	mov	word ptr ds:[EXT_FREE_SIZE], dx	;@011BF
	mov	word ptr ds:[EXT_FREE_SIZE+2], cx	;@011C3
	jmp	@@36	;@011C7
@@33:	test	word ptr ds:[MACHINE_FLAGS], 10h	;@011CA
	je	@@34	;@011D0
	mov	ax, 4310h	;@011D2
	int	2Fh	;@011D5
	mov	word ptr cs:INIT_STATE+11, bx	;@011D7
	mov	word ptr cs:INIT_STATE+13, es	;@011DC
@@34:	call	@@27	;@011E1
	cmp	ax, 0	;@011E4
	jne	@@35	;@011E7
	cmp	bx, 0	;@011E9
	jne	@@35	;@011EC
	jmp	@@36	;@011EE
@@35:	test	word ptr ds:[MACHINE_FLAGS], 10h	;@011F1
	jne	@@36	;@011F7
	call	@@10	;@011F9
@@36:	ret	;@011FC
@@37:	call	@@32	;@011FD
	mov	bx, word ptr ds:[EXT_KERNEL_BASE]	;@01200
	mov	ax, word ptr ds:[EXT_KERNEL_BASE+2]	;@01204
	cmp	ax, 0	;@01207
	jne	@@38	;@0120A
	cmp	bx, 0	;@0120C
	jne	@@38	;@0120F
	mov	bx, word ptr ds:[EXT_FREE_BASE]	;@01211
	mov	ax, word ptr ds:[EXT_FREE_BASE+2]	;@01215
@@38:	mov	word ptr ds:[EXT_KERNEL_BASE], bx	;@01218
	mov	word ptr ds:[EXT_KERNEL_BASE+2], ax	;@0121C
	mov	word ptr ds:[EXT_KERNEL_TOP], bx	;@0121F
	mov	word ptr ds:[EXT_KERNEL_TOP+2], ax	;@01223
	mov	bx, word ptr ds:[EXT_KERNEL_SIZE]	;@01226
	mov	ax, word ptr ds:[EXT_KERNEL_SIZE+2]	;@0122A
	cmp	ax, 0	;@0122D
	jne	@@39	;@01230
	cmp	bx, 0	;@01232
	jne	@@39	;@01235
	mov	bx, word ptr ds:[EXT_FREE_SIZE]	;@01237
	mov	ax, word ptr ds:[EXT_FREE_SIZE+2]	;@0123B
@@39:	mov	word ptr ds:[EXT_KERNEL_SIZE], bx	;@0123E
	mov	word ptr ds:[EXT_KERNEL_SIZE+2], ax	;@01242
	test	word ptr ds:[MACHINE_FLAGS], 60h	;@01245
	je	@@40	;@0124B
	ret	;@0124D
@@40:	mov	bx, word ptr ds:[EXT_FREE_BASE]	;@0124E
	mov	ax, word ptr ds:[EXT_FREE_BASE+2]	;@01252
	add	bx, word ptr ds:[EXT_FREE_SIZE]	;@01255
	adc	ax, word ptr ds:[EXT_FREE_SIZE+2]	;@01259
	sub	bx, word ptr ds:[EXT_KERNEL_BASE]	;@0125D
	sbb	ax, word ptr ds:[EXT_KERNEL_BASE+2]	;@01261
	cmp	ax, word ptr ds:[EXT_KERNEL_SIZE+2]	;@01265
	jne	@@41	;@01269
	cmp	bx, word ptr ds:[EXT_KERNEL_SIZE]	;@0126B
@@41:	jae	@@42	;@0126F
	mov	word ptr ds:[EXT_KERNEL_SIZE], bx	;@01271
	mov	word ptr ds:[EXT_KERNEL_SIZE+2], ax	;@01275
@@42:	ret	;@01278

; SAVED_INT15: INT 15h's previous vector, then a word: the K of extended memory the hook below
; returns for function 88h (the BIOS's figure less the kernel's). INT15_HOOK after it is that
; hook, installed by DRIVER_INIT (INT15_HOOKED).
SAVED_INT15	db	6 dup (0)	;@01279
INT15_HOOK	equ	$
	cmp	ah, 88h	;@0127F
	jne	@@43	;@01282
	mov	ax, word ptr cs:SAVED_INT15+4	;@01284
	iret	;@01288
@@43:	jmp	dword ptr cs:SAVED_INT15	;@01289
@@44:	push	ax	;@0128E
	push	bx	;@0128F
	push	cx	;@01290
	push	dx	;@01291
	push	ds	;@01292
	push	es	;@01293
	test	word ptr ds:[MACHINE_FLAGS], 10h	;@01294
	je	@@45	;@0129A
	mov	bx, word ptr ds:[EXT_KERNEL_SIZE]	;@0129C
	mov	ax, word ptr ds:[EXT_KERNEL_SIZE+2]	;@012A0
	push	cx	;@012A3
	mov	cl, 0Ah	;@012A4
	call	SHR_32_B	;@012A6
	pop	cx	;@012A9
	sub	bx, 40h	;@012AA
	mov	dx, bx	;@012AD
	push	cx	;@012AF
	mov	cl, 0Ah	;@012B0
	call	SHL_32_B	;@012B2
	pop	cx	;@012B5
	mov	word ptr ds:[EXT_KERNEL_SIZE], bx	;@012B6
	mov	word ptr ds:[EXT_KERNEL_SIZE+2], ax	;@012BA
	mov	ah, 9	;@012BD
	call	dword ptr cs:INIT_STATE+11	;@012BF
	mov	word ptr cs:INIT_STATE+15, dx	;@012C4
	mov	ah, 0Ch	;@012C9
	call	dword ptr cs:INIT_STATE+11	;@012CB
	mov	ax, dx	;@012D0
	mov	word ptr ds:[EXT_FREE_BASE], bx	;@012D2
	mov	word ptr ds:[EXT_FREE_BASE+2], ax	;@012D6
	mov	word ptr ds:[EXT_KERNEL_BASE], bx	;@012D9
	mov	word ptr ds:[EXT_KERNEL_BASE+2], ax	;@012DD
	mov	word ptr ds:[EXT_KERNEL_TOP], bx	;@012E0
	mov	word ptr ds:[EXT_KERNEL_TOP+2], ax	;@012E4
	jmp	@@48	;@012E7
@@45:	test	word ptr ds:[MACHINE_FLAGS], 4	;@012EA
	je	@@46	;@012F0
	push	ds	;@012F2
	mov	ax, 40h	;@012F3
	mov	ds, ax	;@012F6
	mov	al, byte ptr ds:[FMR_EXT_MEMORY]	;@012F8
	xor	ah, ah	;@012FB
	shl	ax, 1	;@012FD
	xor	bx, bx	;@012FF
	mov	cx, seg DRV_DATA_START	;@01301
	mov	ds, cx	;@01304
	sub	bx, word ptr ds:[EXT_KERNEL_SIZE]	;@01306
	sbb	ax, word ptr ds:[EXT_KERNEL_SIZE+2]	;@0130A
	mov	cx, 40h	;@0130E
	mov	ds, cx	;@01311
	shr	ax, 1	;@01313
	mov	byte ptr ds:[FMR_EXT_MEMORY], al	;@01315
	pop	ds	;@01318
	jmp	@@48	;@01319
@@46:	test	word ptr ds:[MACHINE_FLAGS], 60h	;@0131C
	je	@@47	;@01322
	jmp	@@48	;@01324
@@47:	mov	ax, 8800h	;@01327
	int	15h	;@0132A
	mov	cx, ax	;@0132C
	mov	bx, word ptr ds:[EXT_KERNEL_SIZE]	;@0132E
	mov	ax, word ptr ds:[EXT_KERNEL_SIZE+2]	;@01332
	push	cx	;@01335
	mov	cl, 0Ah	;@01336
	call	SHR_32_B	;@01338
	pop	cx	;@0133B
	sub	cx, bx	;@0133C
	mov	word ptr cs:SAVED_INT15+4, cx	;@0133E
	mov	ax, 3515h	;@01343
	int	21h	;@01346
	mov	word ptr cs:SAVED_INT15, bx	;@01348
	mov	word ptr cs:SAVED_INT15+2, es	;@0134D
	mov	byte ptr ds:[INT15_HOOKED], 1	;@01352
	push	cs	;@01357
	pop	ds	;@01358
	mov	dx, offset INT15_HOOK	;@01359
	mov	ax, 2515h	;@0135C
	int	21h	;@0135F
@@48:	pop	es	;@01361
	pop	ds	;@01362
	pop	dx	;@01363
	pop	cx	;@01364
	pop	bx	;@01365
	pop	ax	;@01366
	ret	;@01367
@@49:	push	ax	;@01368
	mov	ah, 87h	;@01369
	pushf	;@0136B
	cli	;@0136C
	int	15h	;@0136D
	or	ah, ah	;@0136F
	je	@@50	;@01371
	stc	;@01373
@@50:	lahf	;@01374
	popf	;@01375
	sahf	;@01376
	pop	ax	;@01377
	ret	;@01378
@@51:	push	ds	;@01379
	push	es	;@0137A
	mov	bx, word ptr ds:[PARAM_KERNEL_PARAS]	;@0137B
	mov	al, 4	;@0137F
	call	SHL_32	;@01381
	cmp	ax, word ptr ds:[PARAM_POOL_SIZE+2]	;@01384
	jne	@@52	;@01388
	cmp	bx, word ptr ds:[PARAM_POOL_SIZE]	;@0138A
@@52:	jle	@@53	;@0138E
	stc	;@01390
	jmp	@@66	;@01391
@@53:	mov	es, word ptr ds:[INFO_BLOCK_SEG]	;@01394
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0	;@01398
	je	@@54	;@0139E
	call	far ptr VCPI_COPY_KERNEL	;@013A0
	jmp	@@65	;@013A5
@@54:	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 10h	;@013A8
	je	@@55	;@013AE
; The XMS move structure built here on the stack (BP points at it), for the XMS function 0Bh:
XMV_LENGTH	equ	0	; bytes to move (the kernel image), a dword
XMV_SRC_HANDLE	equ	4	; source handle, 0: conventional memory
XMV_SRC_OFFSET	equ	6	; source address, a real-mode far pointer (offset, then segment PARAM_KERNEL_SEG)
XMV_DST_HANDLE	equ	0Ah	; destination handle, the extended memory block's
XMV_DST_OFFSET	equ	0Ch	; offset in it, a dword (0)
	push	ds	;@013B0
	push	bp	;@013B1
	sub	sp, 10h	;@013B2
	mov	bp, sp	;@013B5
	mov	bx, word ptr ds:[PARAM_KERNEL_PARAS]	;@013B7
	mov	ax, word ptr ds:[PARAM_KERNEL_PARAS+2]	;@013BB
	push	cx	;@013BE
	mov	cl, 4	;@013BF
	call	SHL_32_B	;@013C1
	pop	cx	;@013C4
	mov	word ptr [bp+XMV_LENGTH], bx	;@013C5
	mov	word ptr [bp+XMV_LENGTH+2], ax	;@013C8
	mov	word ptr [bp+XMV_SRC_HANDLE], 0	;@013CB
	mov	word ptr [bp+XMV_SRC_OFFSET], 0	;@013D0
	mov	ax, word ptr ds:[PARAM_KERNEL_SEG]	;@013D5
	mov	word ptr [bp+XMV_SRC_OFFSET+2], ax	;@013D8
	mov	ax, word ptr cs:INIT_STATE+15	;@013DB
	mov	word ptr [bp+XMV_DST_HANDLE], ax	;@013DF
	mov	word ptr [bp+XMV_DST_OFFSET], 0	;@013E2
	mov	word ptr [bp+XMV_DST_OFFSET+2], 0	;@013E7
	push	ss	;@013EC
	pop	ds	;@013ED
	mov	si, bp	;@013EE
	mov	ah, 0Bh	;@013F0
	call	dword ptr cs:INIT_STATE+11	;@013F2
	add	sp, 10h	;@013F7
	pop	bp	;@013FA
	pop	ds	;@013FB
	jmp	@@65	;@013FC
@@55:	push	cx	;@013FF
	mov	cl, 1	;@01400
	call	SHR_32_B	;@01402
	pop	cx	;@01405
	push	ax	;@01406
	push	bx	;@01407
	mov	bx, word ptr ds:[PARAM_KERNEL_SEG]	;@01408
	mov	al, 4	;@0140C
	call	SHL_32	;@0140E
	mov	byte ptr ds:[MOVE_SRC_BASE+2], al	;@01411
	mov	word ptr ds:[MOVE_SRC_BASE], bx	;@01414
	mov	bx, word ptr ds:[PARAM_POOL_BASE]	;@01418
	mov	ax, word ptr ds:[PARAM_POOL_BASE+2]	;@0141C
	mov	byte ptr ds:[MOVE_DST_BASE+2], al	;@0141F
	mov	word ptr ds:[MOVE_DST_BASE], bx	;@01422
	mov	cx, seg DRV_DATA_START	;@01426
	mov	es, cx	;@01429
	mov	si, 0	;@0142B
	pop	bx	;@0142E
	pop	ax	;@0142F
@@56:	cmp	ax, 0	;@01430
	je	@@57	;@01433
	mov	cx, 7FFFh	;@01435
	jmp	@@59	;@01438
@@57:	cmp	bx, 7FFFh	;@0143B
	jbe	@@58	;@0143F
	mov	cx, 7FFFh	;@01441
	jmp	@@59	;@01444
@@58:	mov	cx, bx	;@01447
@@59:	push	ax	;@01449
	push	bx	;@0144A
	push	cx	;@0144B
	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 60h	;@0144C
	je	@@60	;@01452
	push	dx	;@01454
	mov	dx, offset MSG_FMR_NO_HIGH	;@01455
	call	PRINT_STRING	;@01458
	pop	dx	;@0145B
	jmp	@@66	;@0145C
@@60:	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 4	;@0145F
	je	@@61	;@01465
	mov	bx, 0	;@01467
	shl	cx, 1	;@0146A
	xor	si, si	;@0146C
	xor	di, di	;@0146E
	cld	;@01470
	mov	ah, 90h	;@01471
	cli	;@01473
	int	1Fh	;@01474
	sti	;@01476
	jmp	@@62	;@01477
@@61:	call	@@49	;@0147A
@@62:	pop	cx	;@0147D
	pop	bx	;@0147E
	pop	ax	;@0147F
	jae	@@63	;@01480
	jmp	@@66	;@01482
@@63:	sub	bx, cx	;@01485
	sbb	ax, 0	;@01487
	cmp	ax, 0	;@0148A
	jne	@@64	;@0148D
	cmp	bx, 0	;@0148F
	jne	@@64	;@01492
	jmp	@@65	;@01494
@@64:	push	ax	;@01497
	push	bx	;@01498
	shl	cx, 1	;@01499
	add	word ptr ds:[MOVE_SRC_BASE], cx	;@0149B
	adc	byte ptr ds:[MOVE_SRC_BASE+2], 0	;@0149F
	add	word ptr ds:[MOVE_DST_BASE], cx	;@014A4
	adc	byte ptr ds:[MOVE_DST_BASE+2], 0	;@014A8
	pop	bx	;@014AD
	pop	ax	;@014AE
	jmp	@@56	;@014AF
@@65:	mov	es, word ptr ds:[PARAM_KERNEL_SEG]	;@014B2
	mov	ah, 49h	;@014B6
	call	dword ptr cs:CTRL_C_STATE+12	;@014B8
	xor	ax, ax	;@014BD
	mov	word ptr cs:KERNEL_ENTRY+2, ax	;@014BF
	mov	bx, word ptr ds:[PARAM_KERNEL_PARAS]	;@014C3
	mov	al, 4	;@014C7
	call	SHL_32	;@014C9
	add	bx, word ptr ds:[PARAM_POOL_BASE]	;@014CC
	adc	ax, word ptr ds:[PARAM_POOL_BASE+2]	;@014D0
	mov	word ptr ds:[PARAM_POOL_NEXT], bx	;@014D4
	mov	word ptr ds:[PARAM_POOL_NEXT+2], ax	;@014D8
	mov	ax, seg SHL_32_C	;@014DB
	mov	es, ax	;@014DE
	mov	bx, word ptr ds:[PARAM_POOL_BASE]	;@014E0
	mov	ax, word ptr ds:[PARAM_POOL_BASE+2]	;@014E4
	mov	word ptr es:[PM_POOL_BASE], bx	;@014E7
	mov	word ptr es:[PM_POOL_BASE+2], ax	;@014EC
	clc	;@014F0
@@66:	pop	es	;@014F1
	pop	ds	;@014F2
	ret	;@014F3
@@67:	push	es	;@014F4
	push	ds	;@014F5
	push	ax	;@014F6
	push	bx	;@014F7
	push	si	;@014F8
	push	di	;@014F9
	mov	bx, word ptr ds:[PARAM_KERNEL_IP]	;@014FA
	mov	ax, word ptr ds:[PARAM_KERNEL_CS]	;@014FE
	mov	ds, ax	;@01501
	mov	si, bx	;@01503
	mov	ax, seg SHL_32_C	;@01505
	mov	es, ax	;@01508
	mov	di, offset DESCRIPTOR_TEMPLATE	;@0150A
	mov	cx, 9	;@0150D
	cld	;@01510
	rep movsw	;@01511
	xor	ax, ax	;@01513
	mov	word ptr es:[PM_POOL_BASE], ax	;@01515
	mov	word ptr es:[PM_POOL_BASE+2], ax	;@01519
	pop	di	;@0151D
	pop	si	;@0151E
	pop	bx	;@0151F
	pop	ax	;@01520
	pop	ds	;@01521
	pop	es	;@01522
	ret	;@01523

; CONTEXT_SAVE: the coprocessor environment (FNSTENV, 14 bytes) DRIVER_INIT stores after FNINIT and
; FINCSTP and again after ENTER_PROTECTED; byte +3 (the status word's high byte) is compared with
; 0Ch to see whether the coprocessor kept its state (trace 5Ch); 0 when there is no coprocessor.
CONTEXT_SAVE	db	0Eh dup (0)	;@01524
@@68:	pushf	;@01532
	pop	ax	;@01533
	and	ax, 0FFFh	;@01534
	push	ax	;@01537
	popf	;@01538
	mov	bx, word ptr ds:[PARAM_KERNEL_IP]	;@01539
	mov	ax, word ptr ds:[PARAM_KERNEL_CS]	;@0153D
	call	A20_INIT	;@01540
	call	@@67	;@01543
	call	@@2	;@01546
	cmp	byte ptr ds:[PARAM_CONV_POOL], 0	;@01549
	jne	@@71	;@0154E
	test	word ptr ds:[PARAM_SYSTEM_FLAGS], 10h	;@01550
	je	@@70	;@01556
	mov	es, word ptr ds:[INFO_BLOCK_SEG]	;@01558
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0	;@0155C
	jne	@@69	;@01562
	call	@@44	;@01564
@@69:	jmp	@@71	;@01567
@@70:	mov	es, word ptr ds:[INFO_BLOCK_SEG]	;@0156A
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0	;@0156E
	jne	@@71	;@01574
	call	@@44	;@01576
	call	@@77	;@01579
@@71:	cmp	byte ptr ds:[PARAM_CONV_POOL], 0	;@0157C
	jne	@@72	;@01581
	cmp	byte ptr ds:[PARAM_LOAD_HIGH], 0	;@01583
	je	@@72	;@01588
	call	@@51	;@0158A
	jae	@@72	;@0158D
	mov	ax, 0Ah	;@0158F
	jmp	@@76	;@01592
@@72:	call	@@5	;@01595
	mov	es, word ptr ds:[INFO_BLOCK_SEG]	;@01598
	mov	cx, 92h	;@0159C
	mov	ax, seg DRV_DATA_START	;@0159F
	mov	ds, ax	;@015A2
	mov	si, offset PARAM_BLOCK	;@015A4
	mov	di, 58h	;@015A7
	push	cx	;@015AA
	and	cx, 1	;@015AB
	cld	;@015AE
	rep movsb	;@015AF
	pop	cx	;@015B1
	shr	cx, 1	;@015B2
	rep movsw	;@015B4
	call	PACKET_TABLE_INIT	;@015B6
	mov	si, offset PARAM_BLOCK	;@015B9
	mov	bx, es	;@015BC
	call	far ptr MACHINE_INIT	;@015BE
	push	es	;@015C3
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@015C4
	call	@@80	;@015C8
	jae	@@73	;@015CB
	mov	byte ptr es:[COMM_FPU_PRESENT], 1	;@015CD
	wait	;@015D3
	fninit	;@015D4
	wait	;@015D6
	fincstp	;@015D7
	wait	;@015D9
	fnstenv	cs:CONTEXT_SAVE	;@015DA
	jmp	@@74	;@015DF
@@73:	mov	byte ptr cs:CONTEXT_SAVE+3, 0	;@015E2
	mov	byte ptr es:[COMM_FPU_PRESENT], 0	;@015E8
@@74:	pop	es	;@015EE
	call	ENTER_PROTECTED	;@015EF
	cmp	byte ptr cs:CONTEXT_SAVE+3, 0Ch	;@015F2
	jne	@@75	;@015F8
	wait	;@015FA
	fnstenv	cs:CONTEXT_SAVE	;@015FB
	cmp	byte ptr cs:CONTEXT_SAVE+3, 0Ch	;@01600
	je	@@75	;@01606
	sub	sp, 4	;@01608
	push	bp	;@0160B
	mov	bp, sp	;@0160C
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@0160E
	mov	word ptr [bp+TM_NUMBER], 5Ch	;@01613
	pop	bp	;@01618
	call	far ptr TRACE_MESSAGE	;@01619
	add	sp, 4	;@0161E
@@75:	mov	bx, 2	;@01621
	call	SEND_TASK_REQUEST	;@01624
	call	PSP_RESET	;@01627
	mov	ax, 0	;@0162A
@@76:	ret	;@0162D
@@77:	mov	bx, word ptr ds:[EXT_FREE_SIZE]	;@0162E
	mov	ax, word ptr ds:[EXT_FREE_SIZE+2]	;@01632
	sub	bx, word ptr ds:[EXT_KERNEL_SIZE]	;@01635
	sbb	ax, word ptr ds:[EXT_KERNEL_SIZE+2]	;@01639
	je	@@79	;@0163D
	push	ax	;@0163F
	push	bx	;@01640
	mov	bx, word ptr ds:[EXT_KERNEL_BASE]	;@01641
	mov	ax, word ptr ds:[EXT_KERNEL_BASE+2]	;@01645
	cmp	ax, word ptr ds:[EXT_FREE_BASE+2]	;@01648
	jne	@@78	;@0164C
	cmp	bx, word ptr ds:[EXT_FREE_BASE]	;@0164E
@@78:	pop	bx	;@01652
	pop	ax	;@01653
	jne	@@79	;@01654
	add	bx, word ptr ds:[EXT_KERNEL_BASE]	;@01656
	adc	ax, word ptr ds:[EXT_KERNEL_BASE+2]	;@0165A
	mov	word ptr ds:[EXT_KERNEL_BASE], bx	;@0165E
	mov	word ptr ds:[EXT_KERNEL_BASE+2], ax	;@01662
	mov	word ptr ds:[EXT_KERNEL_TOP], bx	;@01665
	mov	word ptr ds:[EXT_KERNEL_TOP+2], ax	;@01669
@@79:	ret	;@0166C
@@80:	push	ax	;@0166D
	test	word ptr ds:[MACHINE_FLAGS], 64h	;@0166E
	je	@@81	;@01674
	clc	;@01676
	jmp	@@83	;@01677
@@81:	int	11h	;@0167A
	test	ax, 2	;@0167C
	je	@@82	;@0167F
	stc	;@01681
	jmp	@@83	;@01682
@@82:	clc	;@01685
@@83:	pop	ax	;@01686
	ret	;@01687
	db	8 dup (0)	;@01688

; COPY_FROM_LINEAR, COPY_TO_LINEAR: CX bytes copied between the linear address AX:BX and ES:DI.
; Below 1M directly; above, through the kernel (COPY_FROM_LINEAR: request 1Ah function 6 with the
; COMM_COPY_* fields; COPY_TO_LINEAR: function 7 with the source in PK_AX:PK_BX, the address in
; PK_CX:PK_DX and the count in PK_SI), waited for by PSP_SYNC. DS must be the driver's data.
COPY_FROM_LINEAR:	push	ds	;@01690
	push	di	;@01691
	push	si	;@01692
	push	cx	;@01693
	push	cx	;@01694
	push	ax	;@01695
	push	bx	;@01696
	push	cx	;@01697
	mov	cl, 4	;@01698
	call	SHR_32_B	;@0169A
	pop	cx	;@0169D
	cmp	ax, 0	;@0169E
	jne	@@1	;@016A1
	mov	ds, bx	;@016A3
	pop	bx	;@016A5
	pop	ax	;@016A6
	pop	cx	;@016A7
	mov	si, bx	;@016A8
	and	si, 0Fh	;@016AA
	push	cx	;@016AD
	and	cx, 1	;@016AE
	cld	;@016B1
	rep movsb	;@016B2
	pop	cx	;@016B4
	shr	cx, 1	;@016B5
	rep movsw	;@016B7
	jmp	@@2	;@016B9
@@1:	mov	ax, seg DRV_DATA_START	;@016BC
	mov	ds, ax	;@016BF
	mov	ds, word ptr ds:[COMM_AREA_SEG]	;@016C1
	pop	bx	;@016C5
	pop	ax	;@016C6
	mov	word ptr ds:[COMM_COPY_LINEAR_LO], bx	;@016C7
	mov	word ptr ds:[COMM_COPY_LINEAR_HI], ax	;@016CB
	mov	word ptr ds:[COMM_COPY_DEST_SEG], es	;@016CE
	mov	word ptr ds:[COMM_COPY_DEST_OFF], di	;@016D2
	pop	word ptr ds:[COMM_COPY_COUNT]	;@016D6
	push	ds	;@016DA
	push	es	;@016DB
	pop	ds	;@016DC
	pop	es	;@016DD
	mov	bx, 6	;@016DE
	call	SEND_TASK_REQUEST	;@016E1
	call	PSP_SYNC	;@016E4
	push	ds	;@016E7
	push	es	;@016E8
	pop	ds	;@016E9
	pop	es	;@016EA
@@2:	pop	cx	;@016EB
	pop	si	;@016EC
	pop	di	;@016ED
	pop	ds	;@016EE
	ret	;@016EF
; COPY_TO_LINEAR: CX bytes from ES:DI copied to the linear address AX:BX.
COPY_TO_LINEAR:	push	es	;@016F0
	push	ds	;@016F1
	push	di	;@016F2
	push	si	;@016F3
	push	ax	;@016F4
	push	bx	;@016F5
	push	cx	;@016F6
	push	dx	;@016F7
	push	cx	;@016F8
	push	ax	;@016F9
	push	bx	;@016FA
	push	cx	;@016FB
	mov	cl, 4	;@016FC
	call	SHR_32_B	;@016FE
	pop	cx	;@01701
	cmp	ax, 0	;@01702
	jne	@@1	;@01705
	mov	ds, bx	;@01707
	pop	bx	;@01709
	pop	ax	;@0170A
	pop	cx	;@0170B
	mov	si, bx	;@0170C
	and	si, 0Fh	;@0170E
	push	ds	;@01711
	push	es	;@01712
	pop	ds	;@01713
	pop	es	;@01714
	xchg	si, di	;@01715
	push	cx	;@01717
	and	cx, 1	;@01718
	cld	;@0171B
	rep movsb	;@0171C
	pop	cx	;@0171E
	shr	cx, 1	;@0171F
	rep movsw	;@01721
	push	ds	;@01723
	push	es	;@01724
	pop	ds	;@01725
	pop	es	;@01726
	jmp	@@2	;@01727
@@1:	mov	cx, es	;@0172A
	mov	dx, di	;@0172C
	mov	ax, seg DRV_DATA_START	;@0172E
	mov	es, ax	;@01731
	mov	es, word ptr ds:[PM_DATA_SEGMENT]	;@01733
	mov	al, 1	;@01737
	call	SELECT_PACKET	;@01739
	mov	word ptr es:[di+PK_REQUEST], 1Ah	;@0173C
	mov	word ptr es:[di+PK_FUNCTION], 7	;@01742
	mov	word ptr es:[di+PK_AX], cx	;@01748
	mov	word ptr es:[di+PK_BX], dx	;@0174C
	pop	word ptr es:[di+PK_DX]	;@01750
	pop	word ptr es:[di+PK_CX]	;@01754
	pop	word ptr es:[di+PK_SI]	;@01758
	call	QUEUE_PACKET	;@0175C
	call	PSP_SYNC	;@0175F
@@2:	pop	dx	;@01762
	pop	cx	;@01763
	pop	bx	;@01764
	pop	ax	;@01765
	pop	si	;@01766
	pop	di	;@01767
	pop	ds	;@01768
	pop	es	;@01769
	ret	;@0176A
	db	5 dup (0)	;@0176B

; PSP_RESET, PSP_SYNC: the kernel's answer waited for (WAIT_FOR_KERNEL with WAIT_MODE, which serves
; the kernel's requests meanwhile), with the PSP the program last had made current first.
; PSP_RESET (DRIVER_INIT's wait after request 2) first sets ACTIVE_PSP 0 and BASE_LINK_STATE 4.
PSP_RESET:	push	ds	;@01770
	push	cx	;@01771
	push	ax	;@01772
	mov	ax, seg DRV_DATA_START	;@01773
	mov	ds, ax	;@01776
	mov	word ptr ds:[ACTIVE_PSP], 0	;@01778
	mov	ax, seg DRV_DATA_START	;@0177E
	mov	ds, ax	;@01781
	mov	word ptr ds:[BASE_LINK_STATE], 4	;@01783
	call	PSP_SYNC	;@01789
	pop	ax	;@0178C
	pop	cx	;@0178D
	pop	ds	;@0178E
	ret	;@0178F
; PSP_SYNC: ACTIVE_PSP made DOS's current PSP (50h) if set, then WAIT_FOR_KERNEL (AL = WAIT_MODE). AH
; 0 (the answer came): BASE_LINK_STATE 2 and ACTIVE_PSP 0. AH 1 (only with WAIT_MODE 2: one of the
; kernel's requests served, the answer still to come): DOS's current PSP (51h) kept in ACTIVE_PSP.
; Then A20_RESTORE. RESUME_TASK, STEP_TASK, the linear copies and the others use it as
; their wait.
PSP_SYNC:	push	ds	;@01790
	push	ax	;@01791
	push	bx	;@01792
	push	cx	;@01793
	push	dx	;@01794
	push	si	;@01795
	push	di	;@01796
	pushf	;@01797
	mov	ax, seg DRV_DATA_START	;@01798
	mov	ds, ax	;@0179B
	mov	bx, word ptr ds:[ACTIVE_PSP]	;@0179D
	cmp	bx, 0	;@017A1
	je	@@1	;@017A4
	mov	ah, 50h	;@017A6
	int	21h	;@017A8
@@1:	mov	al, byte ptr ds:[WAIT_MODE]	;@017AA
	call	WAIT_FOR_KERNEL	;@017AD
	cmp	ah, 1	;@017B0
	je	@@2	;@017B3
	mov	word ptr ds:[BASE_LINK_STATE], 2	;@017B5
	mov	word ptr ds:[ACTIVE_PSP], 0	;@017BB
	jmp	@@3	;@017C1
@@2:	mov	ah, 51h	;@017C4
	int	21h	;@017C6
	mov	word ptr ds:[ACTIVE_PSP], bx	;@017C8
@@3:	call	A20_RESTORE	;@017CC
	popf	;@017CF
	pop	di	;@017D0
	pop	si	;@017D1
	pop	dx	;@017D2
	pop	cx	;@017D3
	pop	bx	;@017D4
	pop	ax	;@017D5
	pop	ds	;@017D6
	ret	;@017D7

; RESUME_TASK, STEP_TASK, END_TASK: the client task run, single-stepped or ended through the kernel
; (request 1Ah, the kernel's RUN_TASK_REQUEST), waited for (PSP_SYNC).
; RESUME_TASK: the task AX run by the kernel until it answers: COMM_CLIENT_TSS = AX; when
; BASE_LINK_STATE is 2 (the last run was answered), request 1Ah function 4 (the kernel jumps back
; into the task) is sent first and the state made 0; then the answer is waited for (PSP_SYNC). The
; vectors are hooked meanwhile unless the state was 0 (VECTOR_HOOK_ALL, VECTOR_RESTORE_ALL). AX =
; COMM_EXIT_REASON. (It was named BASE_REQUEST.)
RESUME_TASK:	push	es	;@017D8
	push	bx	;@017D9
	push	ax	;@017DA
	mov	ax, word ptr ds:[COMM_AREA_SEG]	;@017DB
	mov	es, ax	;@017DE
	cmp	word ptr ds:[BASE_LINK_STATE], 0	;@017E0
	je	@@1	;@017E5
	call	VECTOR_HOOK_ALL	;@017E7
@@1:	cmp	word ptr ds:[BASE_LINK_STATE], 2	;@017EA
	jne	@@2	;@017EF
	pop	ax	;@017F1
	push	ax	;@017F2
	mov	word ptr es:[COMM_CLIENT_TSS], ax	;@017F3
	mov	word ptr ds:[BASE_LINK_STATE], 0	;@017F7
	mov	bx, 4	;@017FD
	call	SEND_TASK_REQUEST	;@01800
@@2:	pop	ax	;@01803
	mov	word ptr es:[COMM_CLIENT_TSS], ax	;@01804
	call	PSP_SYNC	;@01808
	cmp	word ptr ds:[BASE_LINK_STATE], 0	;@0180B
	je	@@3	;@01810
	call	VECTOR_RESTORE_ALL	;@01812
@@3:	mov	ax, word ptr es:[COMM_EXIT_REASON]	;@01815
	pop	bx	;@01819
	pop	es	;@0181A
	ret	;@0181B
BRR_TSS	equ	-2	; AX at entry: the client TSS, put in COMM_CLIENT_TSS for each try
; STEP_TASK: the task AX single-stepped up to CX times. Each time: COMM_CLIENT_TSS = AX,
; BASE_LINK_STATE 0, request 1Ah function 5 (the kernel sets the trap flag and resumes the task)
; and its answer waited for (PSP_SYNC). It goes on while the stop is the debug trap
; (COMM_EXIT_REASON 101h) and COMM_CLIENT_TSS is still AX. The vectors are hooked meanwhile. AX 0
; after a debug trap, else COMM_EXIT_REASON; CX = the steps not done. RETRY_COUNTER is not read.
; (It was named BASE_REQUEST_REPEAT.)
STEP_TASK:	push	es	;@0181C
	push	bx	;@0181D
	push	bp	;@0181E
	mov	bp, sp	;@0181F
	sub	sp, 2	;@01821
	mov	word ptr [bp+BRR_TSS], ax	;@01824
	mov	ax, word ptr ds:[COMM_AREA_SEG]	;@01827
	mov	es, ax	;@0182A
	push	cx	;@0182C
	call	VECTOR_HOOK_ALL	;@0182D
	pop	cx	;@01830
@@1:	push	cx	;@01831
	mov	ax, word ptr [bp+BRR_TSS]	;@01832
	mov	word ptr es:[COMM_CLIENT_TSS], ax	;@01835
	mov	word ptr ds:[BASE_LINK_STATE], 0	;@01839
	mov	bx, 5	;@0183F
	call	SEND_TASK_REQUEST	;@01842
	call	PSP_SYNC	;@01845
	pop	cx	;@01848
	dec	cx	;@01849
	mov	ax, word ptr es:[COMM_EXIT_REASON]	;@0184A
	cmp	ax, 101h	;@0184E
	je	@@2	;@01851
	jmp	@@3	;@01853
@@2:	mov	ax, word ptr [bp+BRR_TSS]	;@01856
	cmp	ax, word ptr es:[COMM_CLIENT_TSS]	;@01859
	jne	@@3	;@0185E
	cmp	cx, 0	;@01860
	jne	@@1	;@01863
@@3:	push	cx	;@01865
	cmp	word ptr ds:[BASE_LINK_STATE], 0	;@01866
	je	@@4	;@0186B
	call	VECTOR_RESTORE_ALL	;@0186D
@@4:	mov	ax, word ptr es:[COMM_EXIT_REASON]	;@01870
	cmp	ax, 101h	;@01874
	jne	@@5	;@01877
	mov	ax, 0	;@01879
@@5:	pop	cx	;@0187C
	mov	sp, bp	;@0187D
	pop	bp	;@0187F
	pop	bx	;@01880
	pop	es	;@01881
	ret	;@01882
; END_TASK: the program ended. Nothing when BASE_LINK_STATE is 4. When it is 2 (the task stopped):
; request 1Ah function 9 (the kernel's DESTROY_TASK and PROGRAM_ENDED) with COMM_CLIENT_TSS = AX,
; the vectors hooked meanwhile. When it is 0 (a run still outstanding): a request 1Ch packet with
; PK_AX = AX (the kernel's BASE_REQUEST_1C: another task destroyed, the current one made to return
; to its PSP:0), its answer waited for. Then BASE_LINK_STATE 4. (It was named BASE_REQUEST_2.)
END_TASK:	mov	es, word ptr ds:[COMM_AREA_SEG]	;@01883
	cmp	word ptr ds:[BASE_LINK_STATE], 4	;@01887
	jne	@@1	;@0188C
	jmp	@@4	;@0188E
@@1:	cmp	word ptr ds:[BASE_LINK_STATE], 2	;@01891
	jne	@@2	;@01896
	mov	word ptr es:[COMM_CLIENT_TSS], ax	;@01898
	mov	word ptr ds:[BASE_LINK_STATE], 0	;@0189C
	call	VECTOR_HOOK_ALL	;@018A2
	mov	bx, 9	;@018A5
	call	SEND_TASK_REQUEST	;@018A8
	call	PSP_SYNC	;@018AB
	call	VECTOR_RESTORE_ALL	;@018AE
	jmp	@@4	;@018B1
@@2:	pushf	;@018B4
	cli	;@018B5
	push	ax	;@018B6
	mov	al, 5	;@018B7
	call	SELECT_PACKET	;@018B9
	jae	@@3	;@018BC
	sub	sp, 4	;@018BE
	push	bp	;@018C1
	mov	bp, sp	;@018C2
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@018C4
	mov	word ptr [bp+TM_NUMBER], 21h	;@018C9
	pop	bp	;@018CE
	call	far ptr TRACE_MESSAGE	;@018CF
	add	sp, 4	;@018D4
@@3:	mov	word ptr es:[di+PK_REQUEST], 1Ch	;@018D7
	pop	ax	;@018DD
	mov	word ptr es:[di+PK_AX], ax	;@018DE
	call	SEND_PACKET_WAIT	;@018E2
	call	FREE_PACKET	;@018E5
	popf	;@018E8
@@4:	mov	word ptr ds:[BASE_LINK_STATE], 4	;@018E9
	ret	;@018EF
	mov	ax, 2	; (not reached: no jump comes here)	;@018F0
	int	10h	;@018F3
	shr	bx, 1	;@018F5
	sub	sp, 4	;@018F7
	push	bp	;@018FA
	mov	bp, sp	;@018FB
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@018FD
	mov	word ptr [bp+TM_NUMBER], 27h	;@01902
	pop	bp	;@01907
	call	far ptr TRACE_MESSAGE	;@01908
	add	sp, 4	;@0190D
	mov	word ptr ds:[BASE_REQUEST_CODE], bx	;@01910
	mov	word ptr ds:[BASE_LINK_STATE], 4	;@01914
	mov	ax, 23h	;@0191A
	mov	sp, bp	;@0191D
	ret	;@0191F
MODULE_SLOTS	db	344h dup (0)	; 32 MODULE_SLOTs (320h bytes), then at 1C40h LOAD_SLOT_FILE's EXE header and overlay block (SLOT_EXE_*, SLOT_OVL_*)	;@01920

; SLOT_ADDRESS, FIND_SLOT_BY_NAME, CLOSE_SLOT_BY_NAME, CLOSE_OWNER_SLOTS, CLOSE_SLOT, OPEN_SLOT,
; CALL_SLOT_HANDLER, ALLOC_SLOT: the table of 32 loaded-module slots at 1920h (MODULE_SLOTS, a
; MODULE_SLOT each). Their loops run while the count is not above 20h, so they look at 33 slots,
; the last of them at 1C40h over LOAD_SLOT_FILE's EXE header buffer (a bug: jge was meant).
SLOT_ADDRESS:	push	ax	;@01C64
	mov	bl, size MODULE_SLOT	;@01C65
	mul	bl	;@01C67
	mov	bx, ax	;@01C69
	add	bx, offset MODULE_SLOTS	;@01C6B
	pop	ax	;@01C6F
	ret	;@01C70
; FIND_SLOT_BY_NAME: AX = the in-use, named slot (SL_FLAGS bits 0 and 1) whose name equals the
; string at AX:BX (letters a-z compared without case), FFFFh for none.
FIND_SLOT_BY_NAME:	push	es	;@01C71
	push	ds	;@01C72
	push	si	;@01C73
	push	di	;@01C74
	push	bx	;@01C75
	push	cx	;@01C76
	push	dx	;@01C77
	mov	ds, ax	;@01C78
	mov	cx, bx	;@01C7A
	xor	dx, dx	;@01C7C
	mov	bx, offset MODULE_SLOTS	;@01C7E
@@1:	cmp	dx, 20h	;@01C81
	jg	@@7	;@01C84
	test	byte ptr cs:[bx+SL_FLAGS], 1	;@01C86
	je	@@6	;@01C8B
	test	byte ptr cs:[bx+SL_FLAGS], 2	;@01C8D
	je	@@6	;@01C92
	mov	si, cx	;@01C94
	mov	di, word ptr cs:[bx+SL_NAME]	;@01C96
	mov	es, word ptr cs:[bx+SL_NAME+2]	;@01C9A
@@2:	mov	al, byte ptr [si]	;@01C9E
	mov	ah, byte ptr es:[di]	;@01CA0
	cmp	ax, 0	;@01CA3
	jne	@@3	;@01CA6
	mov	ax, dx	;@01CA8
	jmp	@@8	;@01CAA
@@3:	cmp	al, 61h	;@01CAD
	jb	@@4	;@01CAF
	cmp	al, 7Ah	;@01CB1
	ja	@@4	;@01CB3
	sub	al, 20h	;@01CB5
@@4:	cmp	ah, 61h	;@01CB7
	jb	@@5	;@01CBA
	cmp	ah, 7Ah	;@01CBC
	ja	@@5	;@01CBF
	sub	ah, 20h	;@01CC1
@@5:	cmp	al, ah	;@01CC4
	jne	@@6	;@01CC6
	inc	si	;@01CC8
	inc	di	;@01CC9
	jmp	@@2	;@01CCA
@@6:	inc	dx	;@01CCC
	add	bx, size MODULE_SLOT	;@01CCD
	jmp	@@1	;@01CD0
@@7:	mov	ax, 0FFFFh	;@01CD2
@@8:	pop	dx	;@01CD5
	pop	cx	;@01CD6
	pop	bx	;@01CD7
	pop	di	;@01CD8
	pop	si	;@01CD9
	pop	ds	;@01CDA
	pop	es	;@01CDB
	ret	;@01CDC
; CLOSE_SLOT_BY_NAME: the slot of that name closed, if there is one.
CLOSE_SLOT_BY_NAME:	push	ax	;@01CDD
	push	bx	;@01CDE
	call	FIND_SLOT_BY_NAME	;@01CDF
	cmp	ax, 0FFFFh	;@01CE2
	jne	@@1	;@01CE5
	jmp	@@2	;@01CE7
@@1:	call	CLOSE_SLOT	;@01CEA
@@2:	pop	bx	;@01CED
	pop	ax	;@01CEE
	ret	;@01CEF
; CLOSE_OWNER_SLOTS: every slot owned by BX closed. A bug: AX, the slot counter, is not cleared
; first: its only caller (REQUEST_20 function 2, 0392B) leaves PK_FUNCTION, 2, in it, so a match
; at slot n makes CLOSE_SLOT (which finds its slot from AX) close slot n+2, and slot 31 is never
; looked at.
CLOSE_OWNER_SLOTS:	push	ax	;@01CF0
	push	bx	;@01CF1
	push	cx	;@01CF2
	mov	cx, bx	;@01CF3
	mov	bx, offset MODULE_SLOTS	;@01CF5
@@1:	cmp	ax, 20h	; AX not cleared before (see above)	;@01CF8
	jg	@@3	;@01CFB
	cmp	word ptr cs:[bx+SL_OWNER_HI], 0	;@01CFD
	jne	@@2	;@01D02
	cmp	word ptr cs:[bx+SL_OWNER], cx	;@01D04
	jne	@@2	;@01D08
	call	CLOSE_SLOT	;@01D0A
@@2:	add	bx, size MODULE_SLOT	;@01D0D
	inc	ax	;@01D10
	jmp	@@1	;@01D11
@@3:	pop	cx	;@01D13
	pop	bx	;@01D14
	pop	ax	;@01D15
	ret	;@01D16
; CLOSE_SLOT: the slot AX closed: its DOS block freed when SL_FLAGS bit 3 is set, the slot zeroed.
; A slot not in use, or a failed free, is fatal: traces 52h and 53h, then DOS function 4Ch with
; code 1.
CLOSE_SLOT:	push	ax	;@01D17
	push	bx	;@01D18
	push	cx	;@01D19
	push	es	;@01D1A
	push	di	;@01D1B
	call	SLOT_ADDRESS	;@01D1C
	test	byte ptr cs:[bx+SL_FLAGS], 1	;@01D1F
	jne	@@1	;@01D24
	sub	sp, 4	;@01D26
	push	bp	;@01D29
	mov	bp, sp	;@01D2A
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@01D2C
	mov	word ptr [bp+TM_NUMBER], 52h	;@01D31
	pop	bp	;@01D36
	call	far ptr TRACE_MESSAGE	;@01D37
	add	sp, 4	;@01D3C
	sub	sp, 4	;@01D3F
	push	bp	;@01D42
	mov	bp, sp	;@01D43
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@01D45
	mov	word ptr [bp+TM_NUMBER], 53h	;@01D4A
	pop	bp	;@01D4F
	call	far ptr TRACE_MESSAGE	;@01D50
	add	sp, 4	;@01D55
	mov	al, 1	;@01D58
	mov	ah, 4Ch	;@01D5A
	int	21h	;@01D5C
@@1:	test	byte ptr cs:[bx+SL_FLAGS], 8	;@01D5E
	je	@@2	;@01D63
	mov	es, word ptr cs:[bx+SL_BLOCK_SEG]	;@01D65
	mov	ah, 49h	;@01D69
	call	dword ptr cs:CTRL_C_STATE+12	;@01D6B
	jae	@@2	;@01D70
	sub	sp, 4	;@01D72
	push	bp	;@01D75
	mov	bp, sp	;@01D76
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@01D78
	mov	word ptr [bp+TM_NUMBER], 52h	;@01D7D
	pop	bp	;@01D82
	call	far ptr TRACE_MESSAGE	;@01D83
	add	sp, 4	;@01D88
	sub	sp, 4	;@01D8B
	push	bp	;@01D8E
	mov	bp, sp	;@01D8F
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@01D91
	mov	word ptr [bp+TM_NUMBER], 53h	;@01D96
	pop	bp	;@01D9B
	call	far ptr TRACE_MESSAGE	;@01D9C
	add	sp, 4	;@01DA1
	mov	al, 1	;@01DA4
	mov	ah, 4Ch	;@01DA6
	int	21h	;@01DA8
@@2:	xor	ax, ax	;@01DAA
	push	cs	;@01DAC
	pop	es	;@01DAD
	mov	cx, size MODULE_SLOT	;@01DAE
	mov	di, bx	;@01DB1
	cld	;@01DB3
	rep stosb	;@01DB4
	pop	di	;@01DB6
	pop	es	;@01DB7
	pop	cx	;@01DB8
	pop	bx	;@01DB9
	pop	ax	;@01DBA
	ret	;@01DBB
; REQUEST_44: request 4's function 19h (REQUEST_TABLE entry 44h, called by REQUEST_04).
REQUEST_44	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]	;@01DBC
	call	PACKET_DATA	;@01DC0
	mov	word ptr es:[di+PK_BX], 0	;@01DC3
	mov	ax, es	;@01DC9
	mov	bx, si	;@01DCB
	call	FIND_SLOT_BY_NAME	;@01DCD
	cmp	ax, 0FFFFh	;@01DD0
	jne	@@3	;@01DD3
	mov	ax, es	;@01DD5
	mov	bx, si	;@01DD7
	call	LOAD_SLOT_FILE	;@01DD9
	cmp	ax, 0FFFFh	;@01DDC
	jne	@@3	;@01DDF
	mov	word ptr es:[di+PK_BX], 2	;@01DE1
	jmp	@@4	;@01DE7
@@3:	mov	word ptr es:[di+PK_AX], ax	;@01DEA
	push	ax	;@01DEE
	call	CALL_SLOT_HANDLER	;@01DEF
	pop	ax	;@01DF2
	call	SLOT_ADDRESS	;@01DF3
	mov	ax, word ptr cs:[bx+SL_ENTRY]	;@01DF6
	or	ax, word ptr cs:[bx+SL_ENTRY+2]	;@01DF9
	jne	@@4	;@01DFD
	mov	word ptr cs:[bx+SL_ENTRY], dx	;@01DFF
	mov	word ptr cs:[bx+SL_ENTRY+2], cx	;@01E02
@@4:	ret	;@01E06
OPS_OWNER_HI	equ	4	; put in slot +17h and returned in DX (0 from SVC_OPEN_SLOT)
OPS_OWNER	equ	6	; put in slot +15h, the owner CLOSE_OWNER_SLOTS compares (0 from SVC_OPEN_SLOT)
OPS_CALLER_ES	equ	8	; the ES the slot's entry is called with (slot +0Ch)
OPS_CALLER_DS	equ	0Ah	; the DS it is called with (slot +0Eh)
OPS_ENTRY_SEG	equ	0Ch	; the far entry called for each packet (slot +0): segment
OPS_ENTRY_OFF	equ	0Eh	; and offset
OPS_WORD_4	equ	10h	; put in slot +4 (0 from SVC_OPEN_SLOT; meaning not known)
OPS_HANDLER_SEG	equ	12h	; the handler CALL_SLOT_HANDLER calls (slot +8): segment
OPS_HANDLER_OFF	equ	14h	; and offset
OPS_NAME_SEG	equ	16h	; the module's name (slot +10h): segment
OPS_NAME_OFF	equ	18h	; and offset
; OPEN_SLOT: a free slot filled in from the arguments on the stack (OPS_*: the module's name, its
; far entry and handler, the ES and DS to call it with, the owner) and marked named (bit 1) and
; with ES and DS (bit 2). Nothing is loaded (that is LOAD_SLOT_FILE). AX 0 and DX = OPS_OWNER_HI on
; success, 32h when a slot of that name is open, 33h when none is free.
OPEN_SLOT:	push	bp	;@01E07
	mov	bp, sp	;@01E08
	push	si	;@01E0A
	mov	ax, word ptr [bp+OPS_NAME_SEG]	;@01E0B
	mov	bx, word ptr [bp+OPS_NAME_OFF]	;@01E0E
	call	FIND_SLOT_BY_NAME	;@01E11
	cmp	ax, 0FFFFh	;@01E14
	je	@@1	;@01E17
	mov	ax, 32h	;@01E19
	jmp	@@3	;@01E1C
@@1:	call	ALLOC_SLOT	;@01E1F
	cmp	ax, 0FFFFh	;@01E22
	jne	@@2	;@01E25
	mov	ax, 33h	;@01E27
	jmp	@@3	;@01E2A
@@2:	call	SLOT_ADDRESS	;@01E2D
	or	byte ptr cs:[bx+SL_FLAGS], 2	;@01E30
	or	byte ptr cs:[bx+SL_FLAGS], 4	;@01E35
	mov	ax, word ptr [bp+OPS_ENTRY_OFF]	;@01E3A
	mov	word ptr cs:[bx+SL_ENTRY], ax	;@01E3D
	mov	cx, word ptr [bp+OPS_ENTRY_SEG]	;@01E40
	mov	word ptr cs:[bx+SL_ENTRY+2], cx	;@01E43
	mov	ax, word ptr [bp+OPS_WORD_4]	;@01E47
	mov	word ptr cs:[bx+SL_WORD_4], ax	;@01E4A
	mov	ax, word ptr [bp+OPS_HANDLER_OFF]	;@01E4E
	mov	word ptr cs:[bx+SL_HANDLER], ax	;@01E51
	mov	ax, word ptr [bp+OPS_HANDLER_SEG]	;@01E55
	mov	word ptr cs:[bx+SL_HANDLER+2], ax	;@01E58
	mov	ax, word ptr [bp+OPS_NAME_OFF]	;@01E5C
	mov	word ptr cs:[bx+SL_NAME], ax	;@01E5F
	mov	ax, word ptr [bp+OPS_NAME_SEG]	;@01E63
	mov	word ptr cs:[bx+SL_NAME+2], ax	;@01E66
	mov	ax, word ptr [bp+OPS_CALLER_ES]	;@01E6A
	mov	word ptr cs:[bx+SL_ES], ax	;@01E6D
	mov	ax, word ptr [bp+OPS_CALLER_DS]	;@01E71
	mov	word ptr cs:[bx+SL_DS], ax	;@01E74
	mov	ax, word ptr [bp+OPS_OWNER]	;@01E78
	mov	word ptr cs:[bx+SL_OWNER], ax	;@01E7B
	mov	ax, word ptr [bp+OPS_OWNER_HI]	;@01E7F
	mov	word ptr cs:[bx+SL_OWNER_HI], ax	;@01E82
	mov	dx, ax	;@01E86
	xor	ax, ax	;@01E88
@@3:	pop	si	;@01E8A
	mov	sp, bp	;@01E8B
	pop	bp	;@01E8D
	ret	;@01E8E
	push	bx	;@01E8F
	push	ax	;@01E90
	mov	ax, bx	;@01E91
	call	SLOT_ADDRESS	;@01E93
	pop	ax	;@01E96
	mov	word ptr cs:[bx+SL_WORD_4], si	;@01E97
	mov	word ptr cs:[bx+SL_ENTRY], dx	;@01E9B
	mov	word ptr cs:[bx+SL_ENTRY+2], ax	;@01E9E
	pop	bx	;@01EA2
	ret	;@01EA3
; SLOT_REQUEST_HANDLER: Request handler for module slots, selected by the packet's subfunction
; PK_FUNCTION. Subfunction 1 calls the slot through CALL_SLOT_FROM_PACKET. Subfunction 2 closes the slot given
; in PK_AX. Any other value prints two trace messages and exits to DOS with code 1.
SLOT_REQUEST_HANDLER:	mov	ax, word ptr es:[di+PK_FUNCTION]	;@01EA4
	cmp	ax, 1	;@01EA8
	jne	@@1	;@01EAB
	call	CALL_SLOT_FROM_PACKET	;@01EAD
	jmp	@@3	;@01EB0
@@1:	cmp	ax, 2	;@01EB3
	jne	@@2	;@01EB6
	mov	ax, word ptr es:[di+PK_AX]	;@01EB8
	call	CLOSE_SLOT	;@01EBC
	jmp	@@3	;@01EBF
@@2:	sub	sp, 4	;@01EC2
	push	bp	;@01EC5
	mov	bp, sp	;@01EC6
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@01EC8
	mov	word ptr [bp+TM_NUMBER], 52h	;@01ECD
	pop	bp	;@01ED2
	call	far ptr TRACE_MESSAGE	;@01ED3
	add	sp, 4	;@01ED8
	sub	sp, 4	;@01EDB
	push	bp	;@01EDE
	mov	bp, sp	;@01EDF
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@01EE1
	mov	word ptr [bp+TM_NUMBER], 53h	;@01EE6
	pop	bp	;@01EEB
	call	far ptr TRACE_MESSAGE	;@01EEC
	add	sp, 4	;@01EF1
	mov	al, 1	;@01EF4
	mov	ah, 4Ch	;@01EF6
	int	21h	;@01EF8
@@3:	ret	;@01EFA
; CALL_SLOT_FROM_PACKET: Handles a kernel packet asking to call a loaded module slot's far entry.
; Checks that PK_AX's low byte is at most 20h and the slot in use (SL_FLAGS bit 0), then calls it
; with AX = BX and the packet's BX, CX and the far address of its data area pushed, switching to
; the slot's DS and ES if it has them. Puts the result AX in PK_BX and status 0 in PK_AX, or status
; 6 for a bad slot.
CALL_SLOT_FROM_PACKET:	mov	ax, word ptr es:[di+PK_AX]	;@01EFB
	xor	ah, ah	;@01EFF
	cmp	ax, 20h	;@01F01
	jle	@@1	;@01F04
	mov	word ptr es:[di+PK_AX], 6	;@01F06
	jmp	@@5	;@01F0C
@@1:	call	SLOT_ADDRESS	;@01F0F
	test	byte ptr cs:[bx+SL_FLAGS], 1	;@01F12
	jne	@@2	;@01F17
	mov	word ptr es:[di+PK_AX], 6	;@01F19
	jmp	@@5	;@01F1F
@@2:	mov	al, byte ptr es:[di+PK_BUFFER]	;@01F22
	call	PACKET_DATA	;@01F26
	mov	ax, word ptr es:[di+PK_BX]	;@01F29
	mov	bx, ax	;@01F2D
	mov	cx, word ptr es:[di+PK_CX]	;@01F2F
	push	di	;@01F33
	push	es	;@01F34
	mov	dx, si	;@01F35
	push	es	;@01F37
	pop	ds	;@01F38
	pushf	;@01F39
	sti	;@01F3A
	push	bx	;@01F3B
	push	cx	;@01F3C
	push	ds	;@01F3D
	push	dx	;@01F3E
	push	bx	;@01F3F
	mov	ax, word ptr es:[di+PK_AX]	;@01F40
	call	SLOT_ADDRESS	;@01F44
	mov	di, bx	;@01F47
	pop	bx	;@01F49
	test	byte ptr cs:[di+SL_FLAGS], 4	;@01F4A
	je	@@3	;@01F4F
	mov	es, word ptr cs:[di+SL_ES]	;@01F51
	mov	ds, word ptr cs:[di+SL_DS]	;@01F55
@@3:	mov	ax, bx	;@01F59
	cld	;@01F5B
@@4:	call	dword ptr cs:[di+SL_ENTRY]	;@01F5C
	add	sp, 8	;@01F5F
	popf	;@01F62
	pop	es	;@01F63
	pop	di	;@01F64
	mov	word ptr es:[di+PK_BX], ax	;@01F65
	mov	word ptr es:[di+PK_AX], 0	;@01F69
@@5:	ret	;@01F6F
; CALL_SLOT_HANDLER: the slot AX's handler (SL_HANDLER, the module's EXE entry) called, if it has
; one, with ES:BX = CALL_PM_CALLBACK's far address (DRIVER_HEADER:2111h). CX = the DS it returns
; with; REQUEST_44 takes CX:DX as the slot's entry when SL_ENTRY is 0.
CALL_SLOT_HANDLER:	push	ds	;@01F70
	push	es	;@01F71
	push	si	;@01F72
	call	SLOT_ADDRESS	;@01F73
	mov	ax, word ptr cs:[bx+SL_HANDLER]	;@01F76
	or	ax, word ptr cs:[bx+SL_HANDLER+2]	;@01F7A
	jne	@@1	;@01F7E
	jmp	@@2	;@01F80
@@1:	mov	si, bx	;@01F83
	push	cs	;@01F85
	pop	es	;@01F86
	mov	bx, offset CALL_PM_CALLBACK	;@01F87
	call	dword ptr cs:[si+SL_HANDLER]	;@01F8A
	mov	cx, ds	;@01F8E
@@2:	pop	si	;@01F90
	pop	es	;@01F91
	pop	ds	;@01F92
	ret	;@01F93
; ALLOC_SLOT: AX = a free slot (SL_FLAGS bit 0 clear), its SL_FLAGS set to 1 (in use); FFFFh for
; none.
ALLOC_SLOT:	push	bx	;@01F94
	xor	ax, ax	;@01F95
	mov	bx, offset MODULE_SLOTS	;@01F97
@@1:	cmp	ax, 20h	; a bug: jg lets slot 20h, a 33rd, at 1C40h over SLOT_EXE_SIGNATURE (FIND_SLOT_BY_NAME and CLOSE_OWNER_SLOTS likewise)	;@01F9A
	jg	@@3	;@01F9D
	test	byte ptr cs:[bx+SL_FLAGS], 1	;@01F9F
	jne	@@2	;@01FA4
	mov	byte ptr cs:[bx+SL_FLAGS], 1	;@01FA6
	jmp	short @@4	;@01FAB
@@2:	add	bx, size MODULE_SLOT	;@01FAD
	inc	ax	;@01FB0
	jmp	@@1	;@01FB1
@@3:	mov	ax, 0FFFFh	;@01FB3
@@4:	pop	bx	;@01FB6
	ret	;@01FB7

LSF_SLOT	equ	-2	; the slot taken (ALLOC_SLOT), FFFFh on failure; returned in AX
LSF_IMAGE_SIZE	equ	-6	; the load image's size (the EXE's size less its header), a dword
LSF_FILE_SIZE	equ	-0Ah	; the file's size (from seeking to its end), a dword
; LOAD_SLOT_FILE: the module file named at AX:BX loaded into a free slot: its 20h-byte EXE header
; read to 1C40h, a DOS block of the file's size less the header taken, the file loaded there by
; DOS function 4B03h (the name taken again from the packet's data at ES:DI), the block shrunk to
; the image, and the slot given the relocated CS:IP as SL_HANDLER, SL_BLOCK_SEG, owner 0 and flag
; 8. The slot is not named, so FIND_SLOT_BY_NAME will not find it. AX = the slot, or FFFFh (the
; DOS error, or 5 for no MZ, in PK_AX).
LOAD_SLOT_FILE:	push	ds	;@01FB8
	push	di	;@01FB9
	push	es	;@01FBA
	push	bp	;@01FBB
	mov	bp, sp	;@01FBC
	sub	sp, 0Ah	;@01FBE
	mov	ds, ax	;@01FC1
	mov	dx, bx	;@01FC3
	call	ALLOC_SLOT	;@01FC5
	mov	word ptr [bp+LSF_SLOT], ax	;@01FC8
	cmp	ax, 0FFFFh	;@01FCB
	jne	@@1	;@01FCE
	jmp	@@9	;@01FD0
@@1:	xor	ax, ax	;@01FD3
	mov	ah, 3Dh	;@01FD5
	int	21h	;@01FD7
	jae	@@2	;@01FD9
	mov	word ptr es:[di+PK_AX], ax	;@01FDB
	jmp	@@8	;@01FDF
@@2:	push	cs	;@01FE2
	pop	ds	;@01FE3
	mov	bx, ax	;@01FE4
	mov	dx, offset SLOT_EXE_SIGNATURE	;@01FE6
	mov	cx, 20h	;@01FE9
	mov	ah, 3Fh	;@01FEC
	int	21h	;@01FEE
	jae	@@3	;@01FF0
	mov	ah, 3Eh	;@01FF2
	int	21h	;@01FF4
	mov	word ptr es:[di+PK_AX], ax	;@01FF6
	jmp	@@8	;@01FFA
@@3:	mov	al, 2	;@01FFD
	xor	cx, cx	;@01FFF
	xor	dx, dx	;@02001
	mov	ah, 42h	;@02003
	int	21h	;@02005
	jae	@@4	;@02007
	mov	ah, 3Eh	;@02009
	int	21h	;@0200B
	mov	word ptr es:[di+PK_AX], ax	;@0200D
	jmp	@@8	;@02011
@@4:	push	bx	;@02014
	mov	bx, ax	;@02015
	mov	ax, dx	;@02017
	mov	word ptr [bp+LSF_FILE_SIZE], bx	;@02019
	mov	word ptr [bp+LSF_FILE_SIZE+2], ax	;@0201C
	pop	bx	;@0201F
	mov	ah, 3Eh	;@02020
	int	21h	;@02022
	mov	ax, word ptr ds:[SLOT_EXE_SIGNATURE]	;@02024
	cmp	ax, 5A4Dh	;@02027
	je	@@5	;@0202A
	mov	word ptr es:[di+PK_AX], 5	;@0202C
	jmp	@@8	;@02032
@@5:	mov	bx, word ptr ds:[SLOT_EXE_HDR_PARAS]	;@02035
	mov	al, 4	;@02039
	call	SHL_32	;@0203B
	push	ax	;@0203E
	push	bx	;@0203F
	push	ax	;@02040
	push	bx	;@02041
	push	di	;@02042
	mov	di, word ptr ds:[SLOT_EXE_LAST_PAGE]	;@02043
	mov	bx, word ptr ds:[SLOT_EXE_PAGES]	;@02047
	cmp	di, 0	;@0204B
	je	@@6	;@0204E
	dec	bx	;@02050
@@6:	mov	al, 9	;@02051
	call	SHL_32	;@02053
	add	bx, di	;@02056
	adc	ax, 0	;@02058
	pop	di	;@0205B
	pop	dx	;@0205C
	pop	cx	;@0205D
	sub	bx, dx	;@0205E
	sbb	ax, cx	;@02060
	mov	word ptr [bp+LSF_IMAGE_SIZE], bx	;@02062
	mov	word ptr [bp+LSF_IMAGE_SIZE+2], ax	;@02065
	mov	bx, word ptr [bp+LSF_FILE_SIZE]	;@02068
	mov	ax, word ptr [bp+LSF_FILE_SIZE+2]	;@0206B
	pop	dx	;@0206E
	pop	cx	;@0206F
	sub	bx, dx	;@02070
	sbb	ax, cx	;@02072
	add	bx, 0Fh	;@02074
	adc	ax, 0	;@02077
	push	cx	;@0207A
	mov	cl, 4	;@0207B
	call	SHR_32	;@0207D
	pop	cx	;@02080
	inc	bx	;@02081
	mov	ah, 48h	;@02082
	call	dword ptr cs:CTRL_C_STATE+8	;@02084
	jae	@@7	;@02089
	mov	word ptr es:[di+PK_AX], ax	;@0208B
	jmp	@@8	;@0208F
@@7:	mov	word ptr ds:[SLOT_OVL_LOAD_SEG], ax	;@02092
	mov	word ptr ds:[SLOT_OVL_RELOC_SEG], ax	;@02095
	add	word ptr ds:[SLOT_EXE_CS], ax	;@02098
	mov	bx, offset SLOT_OVL_LOAD_SEG	;@0209C
	mov	al, byte ptr es:[di+PK_BUFFER]	;@0209F
	call	PACKET_DATA	;@020A3
	push	ds	;@020A6
	push	es	;@020A7
	pop	ds	;@020A8
	pop	es	;@020A9
	mov	dx, si	;@020AA
	mov	al, 3	;@020AC
	mov	ah, 4Bh	;@020AE
	int	21h	;@020B0
	push	ds	;@020B2
	push	es	;@020B3
	pop	ds	;@020B4
	pop	es	;@020B5
	mov	bx, word ptr [bp+LSF_IMAGE_SIZE]	;@020B6
	mov	ax, word ptr [bp+LSF_IMAGE_SIZE+2]	;@020B9
	add	bx, 0Fh	;@020BC
	adc	ax, 0	;@020BF
	push	cx	;@020C2
	mov	cl, 4	;@020C3
	call	SHR_32	;@020C5
	pop	cx	;@020C8
	inc	bx	;@020C9
	mov	es, word ptr ds:[SLOT_OVL_LOAD_SEG]	;@020CA
	mov	ah, 4Ah	;@020CE
	int	21h	;@020D0
	mov	ax, word ptr [bp+LSF_SLOT]	;@020D2
	call	SLOT_ADDRESS	;@020D5
	mov	ax, word ptr ds:[SLOT_EXE_IP]	;@020D8
	mov	word ptr [bx+SL_HANDLER], ax	;@020DB
	mov	ax, word ptr ds:[SLOT_EXE_CS]	;@020DE
	mov	word ptr [bx+SL_HANDLER+2], ax	;@020E1
	mov	word ptr [bx+SL_BLOCK_SEG], es	;@020E4
	mov	word ptr [bx+SL_OWNER], 0	;@020E7
	mov	word ptr [bx+SL_OWNER_HI], 0	;@020EC
	or	byte ptr [bx+SL_FLAGS], 8	;@020F1
	jmp	@@9	;@020F5
@@8:	mov	ax, word ptr [bp+LSF_SLOT]	;@020F8
	call	SLOT_ADDRESS	;@020FB
	and	byte ptr [bx+SL_FLAGS], 0FEh	;@020FE
	mov	word ptr [bp+LSF_SLOT], 0FFFFh	;@02102
@@9:	mov	ax, word ptr [bp+LSF_SLOT]	;@02107
	mov	sp, bp	;@0210A
	pop	bp	;@0210C
	pop	es	;@0210D
	pop	di	;@0210E
	pop	ds	;@0210F
	ret	;@02110

; CALL_PM_CALLBACK: a far routine: the protected mode callback with the handle AL called through the
; kernel: a request 22h packet with PK_FUNCTION and PK_AX = AL (AH cleared) and BX, CX, DX, SI, DI,
; its answer waited for (SEND_PACKET_WAIT). The kernel's handler for 22h (BASE_REQ_22_CALL_HANDLER)
; calls the routine that INT 21h function E2h registered under that handle (the EXCEPTION_HANDLERS
; index or 3) in its task. AX to DI come back from the answer; DS and ES are kept.
; SVC_CALL_PM_CALLBACK uses it, and CALL_SLOT_HANDLER gives its address (2111h) to module handlers
; in ES:BX. (It was named SEND_DOS_REQUEST.)
CALL_PM_CALLBACK:	push	es	;@02111
	push	ds	;@02112
	push	di	;@02113
	push	ax	;@02114
	mov	ax, seg DRV_DATA_START	;@02115
	mov	ds, ax	;@02118
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@0211A
	mov	al, 5	;@0211E
	call	SELECT_PACKET	;@02120
	mov	word ptr es:[di+PK_REQUEST], 22h	;@02123
	pop	ax	;@02129
	xor	ah, ah	;@0212A
	mov	word ptr es:[di+PK_FUNCTION], ax	;@0212C
	mov	word ptr es:[di+PK_AX], ax	;@02130
	mov	word ptr es:[di+PK_BX], bx	;@02134
	mov	word ptr es:[di+PK_CX], cx	;@02138
	mov	word ptr es:[di+PK_DX], dx	;@0213C
	pop	word ptr es:[di+PK_DI]	;@02140
	mov	word ptr es:[di+PK_SI], si	;@02144
	call	SEND_PACKET_WAIT	;@02148
	mov	ax, word ptr es:[di+PK_AX]	;@0214B
	mov	bx, word ptr es:[di+PK_BX]	;@0214F
	mov	cx, word ptr es:[di+PK_CX]	;@02153
	mov	dx, word ptr es:[di+PK_DX]	;@02157
	mov	si, word ptr es:[di+PK_SI]	;@0215B
	push	word ptr es:[di+PK_DI]	;@0215F
	call	FREE_PACKET	;@02163
	pop	di	;@02166
	pop	ds	;@02167
	pop	es	;@02168
	retf	;@02169

; CTRL_C_STATE: +8 and +12 the two far DOS entries (DOS_CALL_FAR, DOS_CALL_FAR_2;
; SVC_SET_DOS_ENTRIES); +16 the PSP HOOK_CTRL_C is given (never read); +18 INT 23h's saved vector;
; +22 the handle checking flag CHECK_HANDLE tests (set by SVC_RUN_TASK).
CTRL_C_STATE	db	0, 0, 0, 0, 0, 0, 0, 0	;@0216A
	dd	DOS_CALL_FAR
	dd	DOS_CALL_FAR_2
	db	0, 0, 0, 0, 0, 0, 1

; HOOK_CTRL_C, UNHOOK_CTRL_C: INT 23h pointed at the driver's handler while a request runs, and
; given back (with the PSP restored).
HOOK_CTRL_C:	push	ds	;@02181
	push	es	;@02182
	mov	word ptr cs:CTRL_C_STATE+16, bx	;@02183
	mov	al, 23h	;@02188
	mov	ah, 35h	;@0218A
	int	21h	;@0218C
	mov	word ptr cs:CTRL_C_STATE+20, es	;@0218E
	mov	word ptr cs:CTRL_C_STATE+18, bx	;@02193
	mov	dx, offset INT23_HOOK	;@02198
	mov	ax, cs	;@0219B
	mov	ds, ax	;@0219D
	mov	al, 23h	;@0219F
	mov	ah, 25h	;@021A1
	int	21h	;@021A3
	pop	es	;@021A5
	pop	ds	;@021A6
	ret	;@021A7
; UNHOOK_CTRL_C: the second of the pair: the PSP set back (DOS function 50h) and INT 23h given its
; saved vector.
UNHOOK_CTRL_C:	push	ax	;@021A8
	push	dx	;@021A9
	push	ds	;@021AA
	mov	ah, 50h	;@021AB
	int	21h	;@021AD
	lds	dx, dword ptr cs:CTRL_C_STATE+18	;@021AF
	mov	al, 23h	;@021B4
	mov	ah, 25h	;@021B6
	int	21h	;@021B8
	pop	ds	;@021BA
	pop	dx	;@021BB
	pop	ax	;@021BC
	ret	;@021BD

; SVC_RETURN_1: the far service that returns 1.
SVC_RETURN_1:	push	bp	;@021BE
	mov	bp, sp	;@021BF
	push	ds	;@021C1
	push	es	;@021C2
	push	si	;@021C3
	push	di	;@021C4
	mov	ax, seg DRV_DATA_START	;@021C5
	mov	ds, ax	;@021C8
	mov	ax, 1	;@021CA
	pop	di	;@021CD
	pop	si	;@021CE
	pop	es	;@021CF
	pop	ds	;@021D0
	pop	bp	;@021D1
	retf	;@021D2

; SVC_DATA_AREA: DX:AX = the driver's parameter block for the kernel (DRIVER_DATA:A1h, the PB_*
; offsets), which DRIVER_INIT copies to the communication area's 58h.
SVC_DATA_AREA:	push	bp	;@021D3
	mov	bp, sp	;@021D4
	push	ds	;@021D6
	push	es	;@021D7
	push	si	;@021D8
	push	di	;@021D9
	mov	ax, seg DRV_DATA_START	;@021DA
	mov	ds, ax	;@021DD
	mov	dx, seg DRV_DATA_START	;@021DF
	mov	ax, offset PARAM_BLOCK	;@021E2
	pop	di	;@021E5
	pop	si	;@021E6
	pop	es	;@021E7
	pop	ds	;@021E8
	pop	bp	;@021E9
	retf	;@021EA

; SVC_QUEUE_PENDING: AX 1 when the kernel's request queue holds requests the driver has not taken
; (COMM_REQUEST_HEAD differs from COMM_REQUEST_TAIL), else 0.
SVC_QUEUE_PENDING:	push	bp	;@021EB
	mov	bp, sp	;@021EC
	push	ds	;@021EE
	push	es	;@021EF
	push	si	;@021F0
	push	di	;@021F1
	mov	ax, seg DRV_DATA_START	;@021F2
	mov	ds, ax	;@021F5
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@021F7
	mov	al, byte ptr es:[COMM_REQUEST_HEAD]	;@021FB
	cmp	al, byte ptr es:[COMM_REQUEST_TAIL]	;@021FF
	jne	@@1	;@02204
	xor	ax, ax	;@02206
	jmp	@@2	;@02208
@@1:	mov	ax, 1	;@0220B
@@2:	pop	di	;@0220E
	pop	si	;@0220F
	pop	es	;@02210
	pop	ds	;@02211
	pop	bp	;@02212
	retf	;@02213

; SVC_CALL_PM_CALLBACK: the protected mode callback with the handle SVC_ARG1 called
; (CALL_PM_CALLBACK) with BX, CX, DX, SI and DI from the INT_REGS block at SVC_ARG3:SVC_ARG2; they
; are stored back there (RB_DI wrongly, see 02244). AX = the callback's AX. (It was named
; SVC_DOS_CALL.)
SVC_CALL_PM_CALLBACK:	push	bp	;@02214
	mov	bp, sp	;@02215
	push	ds	;@02217
	push	es	;@02218
	push	si	;@02219
	push	di	;@0221A
	mov	ax, seg DRV_DATA_START	;@0221B
	mov	ds, ax	;@0221E
	mov	ax, word ptr [bp+SVC_ARG1]	;@02220
	mov	es, word ptr [bp+SVC_ARG3]	;@02223
	mov	di, word ptr [bp+SVC_ARG2]	;@02226
	push	es	;@02229
	push	di	;@0222A
	mov	bx, word ptr es:[di+RB_BX]	;@0222B
	mov	cx, word ptr es:[di+RB_CX]	;@0222F
	mov	dx, word ptr es:[di+RB_DX]	;@02233
	mov	si, word ptr es:[di+RB_SI]	;@02237
	mov	di, word ptr es:[di+RB_DI]	;@0223B
	nosmart
	call	far ptr CALL_PM_CALLBACK	;@0223F
	smart
	pop	di	; a bug: this gives DI back the block's offset, so the DI CALL_PM_CALLBACK returned is lost and RB_DI below gets the block's own offset	;@02244
	pop	es	;@02245
	mov	word ptr es:[di+RB_BX], bx	;@02246
	mov	word ptr es:[di+RB_CX], cx	;@0224A
	mov	word ptr es:[di+RB_DX], dx	;@0224E
	mov	word ptr es:[di+RB_SI], si	;@02252
	mov	word ptr es:[di+RB_DI], di	;@02256
	pop	di	;@0225A
	pop	si	;@0225B
	pop	es	;@0225C
	pop	ds	;@0225D
	pop	bp	;@0225E
	retf	;@0225F

; SVC_SET_CALLBACK: the far pointer given kept as the callback ([80h]), its flag set when non-zero.
SVC_SET_CALLBACK:	push	bp	;@02260
	mov	bp, sp	;@02261
	push	ds	;@02263
	push	es	;@02264
	push	si	;@02265
	push	di	;@02266
	mov	ax, seg DRV_DATA_START	;@02267
	mov	ds, ax	;@0226A
	mov	ax, word ptr [bp+SVC_ARG2]	;@0226C
	mov	bx, word ptr [bp+SVC_ARG1]	;@0226F
	mov	word ptr ds:[PACKET_CALLBACK+2], ax	;@02272
	mov	word ptr ds:[PACKET_CALLBACK], bx	;@02275
	or	ax, bx	;@02279
	jne	@@1	;@0227B
	mov	byte ptr ds:[PACKET_CALLBACK_ON], 0	;@0227D
	jmp	@@2	;@02282
@@1:	mov	byte ptr ds:[PACKET_CALLBACK_ON], 1	;@02285
@@2:	pop	di	;@0228A
	pop	si	;@0228B
	pop	es	;@0228C
	pop	ds	;@0228D
	pop	bp	;@0228E
	retf	;@0228F

; DRIVER_MODE: the driver's mode word, kept for the caller (SVC_GET_MODE, SVC_SET_MODE); nothing in
; the driver reads it.
DRIVER_MODE	db	0, 0	;@02290

; SVC_GET_MODE, SVC_SET_MODE: the driver's mode word (DRIVER_MODE) read, or set.
SVC_GET_MODE:	push	bp	;@02292
	mov	bp, sp	;@02293
	push	ds	;@02295
	push	es	;@02296
	push	si	;@02297
	push	di	;@02298
	mov	ax, seg DRV_DATA_START	;@02299
	mov	ds, ax	;@0229C
	mov	ax, word ptr cs:DRIVER_MODE	;@0229E
	pop	di	;@022A2
	pop	si	;@022A3
	pop	es	;@022A4
	pop	ds	;@022A5
	pop	bp	;@022A6
	retf	;@022A7
; SVC_SET_MODE: the setting half: DRIVER_MODE = the first argument.
SVC_SET_MODE:	push	bp	;@022A8
	mov	bp, sp	;@022A9
	push	ds	;@022AB
	push	es	;@022AC
	push	si	;@022AD
	push	di	;@022AE
	mov	ax, seg DRV_DATA_START	;@022AF
	mov	ds, ax	;@022B2
	mov	ax, word ptr [bp+SVC_ARG1]	;@022B4
	mov	word ptr cs:DRIVER_MODE, ax	;@022B7
	pop	di	;@022BB
	pop	si	;@022BC
	pop	es	;@022BD
	pop	ds	;@022BE
	pop	bp	;@022BF
	retf	;@022C0

; SVC_VERSION: AX = 200h, the interface version.
SVC_VERSION:	push	bp	;@022C1
	mov	bp, sp	;@022C2
	push	ds	;@022C4
	push	es	;@022C5
	push	si	;@022C6
	push	di	;@022C7
	mov	ax, seg DRV_DATA_START	;@022C8
	mov	ds, ax	;@022CB
	mov	ax, 200h	;@022CD
	pop	di	;@022D0
	pop	si	;@022D1
	pop	es	;@022D2
	pop	ds	;@022D3
	pop	bp	;@022D4
	retf	;@022D5

; SVC_PACKET_SIZE: the packet size the communication area uses (11Eh, or 182h).
SVC_PACKET_SIZE:	push	bp	;@022D6
	mov	bp, sp	;@022D7
	push	ds	;@022D9
	push	es	;@022DA
	push	si	;@022DB
	push	di	;@022DC
	mov	ax, seg DRV_DATA_START	;@022DD
	mov	ds, ax	;@022E0
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@022E2
	cmp	byte ptr es:[COMM_TSS386], 0	;@022E6
	jne	@@1	;@022EC
	mov	ax, 11Eh	;@022EE
	jmp	@@2	;@022F1
@@1:	mov	ax, 182h	;@022F4
@@2:	pop	di	;@022F7
	pop	si	;@022F8
	pop	es	;@022F9
	pop	ds	;@022FA
	pop	bp	;@022FB
	retf	;@022FC

; SVC_INIT: the driver set up (DRIVER_INIT; SVC_ARG1 is loaded into AX but never read, because
; DRIVER_INIT's first act at 01533 overwrites AX). Its result (0, or 0Ah) is kept in SVC_RESULT and
; returned; COMM_TSS386 is then copied to PARAM_TSS386_1 and _2.
SVC_INIT:	push	bp	;@022FD
	mov	bp, sp	;@022FE
	push	ds	;@02300
	push	es	;@02301
	push	si	;@02302
	push	di	;@02303
	mov	ax, seg DRV_DATA_START	;@02304
	mov	ds, ax	;@02307
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@02309
	mov	ax, word ptr [bp+SVC_ARG1]	;@0230D
	call	DRIVER_INIT	;@02310
	mov	word ptr ds:[SVC_RESULT], ax	;@02313
	mov	al, byte ptr es:[COMM_TSS386]	;@02316
	mov	byte ptr ds:[PARAM_TSS386_1], al	;@0231A
	mov	byte ptr ds:[PARAM_TSS386_2], al	;@0231D
	mov	ax, word ptr ds:[SVC_RESULT]	;@02320
	pop	di	;@02323
	pop	si	;@02324
	pop	es	;@02325
	pop	ds	;@02326
	pop	bp	;@02327
	retf	;@02328

; SVC_EXEC: a program loaded as a new task by the kernel. AX 14h when the kernel already runs one
; (request 1Dh function 1, BASE_REQ_1D_PROGRAM_COUNT, gives a nonzero count). Otherwise:
; VECTOR_SAVE_CLEAR; the file name at SVC_ARG2:SVC_ARG1 copied to the communication area's 1ADh, the
; image's place SVC_ARG4:SVC_ARG3 to COMM_PROGRAM_POS, the command tail at SVC_ARG6:SVC_ARG5 (its
; length byte plus 2 bytes) to 7Fh, the video buffer (DESQview's, or 0:0) to COMM_VIDEO_BUFFER and
; COMM_VIDEO_LINEAR. Then request 1Ah function 3 (RUN_TASK_REQUEST loads it; BX the PSP, CX
; ENVIRONMENT_SIZE); if that succeeds, BASE_LINK_STATE 2 and function 8 with the environment at
; SVC_ARG8:SVC_ARG7 (meant to be at most 1000h bytes, trace 16h; see COPY_ENVIRONMENT). AX =
; COMM_EXIT_REASON (BASE_LINK_STATE 4 on a failure); COMM_CLIENT_TSS, the new task's handle, is
; stored at SVC_ARG10:SVC_ARG9. INT 23h is hooked meanwhile. The code at 023AA for an empty tail is
; never reached (cmp cx,0 on the count plus 2).
SVC_EXEC:	push	bp	;@02329
	mov	bp, sp	;@0232A
	push	ds	;@0232C
	push	es	;@0232D
	push	si	;@0232E
	push	di	;@0232F
	mov	ax, seg DRV_DATA_START	;@02330
	mov	ds, ax	;@02333
	mov	ah, 51h	;@02335
	int	21h	;@02337
	push	bx	;@02339
	call	HOOK_CTRL_C	;@0233A
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@0233D
	mov	al, 5	;@02341
	call	SELECT_PACKET	;@02343
	mov	word ptr es:[di+PK_REQUEST], 1Dh	;@02346
	mov	word ptr es:[di+PK_FUNCTION], 1	;@0234C
	mov	word ptr es:[di+PK_BX], bx	;@02352
	call	SEND_PACKET_WAIT	;@02356
	mov	ax, word ptr es:[di+PK_AX]	;@02359
	call	FREE_PACKET	;@0235D
	cmp	ax, 0	;@02360
	je	@@1	;@02363
	mov	ax, 14h	;@02365
	mov	word ptr ds:[SVC_RESULT], ax	;@02368
	jmp	@@9	;@0236B
@@1:	push	ds	;@0236E
	call	VECTOR_SAVE_CLEAR	;@0236F
	mov	ds, word ptr [bp+SVC_ARG2]	;@02372
	mov	si, word ptr [bp+SVC_ARG1]	;@02375
	mov	di, 1ADh	;@02378
	cld	;@0237B
@@2:	lodsb	;@0237C
	stosb	;@0237D
	cmp	al, 0	;@0237E
	jne	@@2	;@02380
	mov	ax, word ptr [bp+SVC_ARG4]	;@02382
	mov	bx, word ptr [bp+SVC_ARG3]	;@02385
	mov	word ptr es:[COMM_PROGRAM_POS], bx	;@02388
	mov	word ptr es:[COMM_PROGRAM_POS+2], ax	;@0238D
	mov	ds, word ptr [bp+SVC_ARG6]	;@02391
	mov	si, word ptr [bp+SVC_ARG5]	;@02394
	mov	di, 7Fh	;@02397
	mov	cl, byte ptr [si]	;@0239A
	xor	ch, ch	;@0239C
	add	cx, 2	;@0239E
	push	cx	;@023A1
	rep movsb	;@023A2
	pop	cx	;@023A4
	cmp	cx, 0	;@023A5
	jne	@@3	;@023A8
	mov	al, 20h	;@023AA
	stosb	;@023AC
	mov	al, 0Dh	;@023AD
	stosb	;@023AF
	mov	al, 0	;@023B0
	stosb	;@023B2
@@3:	pop	ds	;@023B3
	call	QUERY_DESQVIEW	;@023B4
	jne	@@4	;@023B7
	push	ax	;@023B9
	push	ax	;@023BA
	push	ax	;@023BB
	jmp	@@5	;@023BC
@@4:	mov	ax, 1	;@023BF
	mov	byte ptr ds:[DESQVIEW_PRESENT], al	;@023C2
	push	ax	;@023C5
	call	VIDEO_BUFFER	;@023C6
	push	es	;@023C9
	push	di	;@023CA
@@5:	mov	es, word ptr ds:[COMM_AREA_SEG]	;@023CB
	pop	word ptr es:[COMM_VIDEO_BUFFER]	;@023CF
	pop	word ptr es:[COMM_VIDEO_BUFFER+2]	;@023D4
	pop	ax	;@023D9
	mov	byte ptr es:[COMM_DESQVIEW], al	;@023DA
	mov	bx, word ptr es:[COMM_VIDEO_BUFFER+2]	;@023DE
	mov	al, 4	;@023E3
	call	SHL_32	;@023E5
	add	bx, word ptr es:[COMM_VIDEO_BUFFER]	;@023E8
	adc	ax, 0	;@023ED
	mov	word ptr es:[COMM_VIDEO_LINEAR], bx	;@023F0
	mov	word ptr es:[COMM_VIDEO_LINEAR+2], ax	;@023F5
	mov	al, 1	;@023F9
	call	SELECT_PACKET	;@023FB
	mov	word ptr es:[di+PK_REQUEST], 1Ah	;@023FE
	mov	word ptr es:[di+PK_FUNCTION], 3	;@02404
	mov	ah, 51h	;@0240A
	int	21h	;@0240C
	mov	word ptr es:[di+PK_BX], bx	;@0240E
	call	ENVIRONMENT_SIZE	;@02412
	mov	word ptr es:[di+PK_CX], cx	;@02415
	call	QUEUE_PACKET	;@02419
	call	PSP_SYNC	;@0241C
	mov	ax, word ptr es:[COMM_EXIT_REASON]	;@0241F
	cmp	ax, 0	;@02423
	je	@@6	;@02426
	mov	word ptr ds:[BASE_LINK_STATE], 4	;@02428
	jmp	@@8	;@0242E
@@6:	mov	word ptr ds:[BASE_LINK_STATE], 2	;@02431
	mov	al, 1	;@02437
	call	SELECT_PACKET	;@02439
	mov	word ptr es:[di+PK_REQUEST], 1Ah	;@0243C
	mov	word ptr es:[di+PK_FUNCTION], 8	;@02442
	call	ENVIRONMENT_SIZE	;@02448
	cmp	cx, 1000h	;@0244B
	jbe	@@7	;@0244F
	sub	sp, 4	;@02451
	push	bp	;@02454
	mov	bp, sp	;@02455
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@02457
	mov	word ptr [bp+TM_NUMBER], 16h	;@0245C
	pop	bp	;@02461
	call	far ptr TRACE_MESSAGE	;@02462
	add	sp, 4	;@02467
	mov	cx, 1000h	;@0246A
@@7:	call	PACKET_BUFFER	;@0246D
	mov	word ptr es:[di+PK_CX], cx	;@02470
	push	di	;@02474
	push	es	;@02475
	push	ds	;@02476
	mov	di, si	;@02477
	mov	ds, word ptr [bp+SVC_ARG8]	;@02479
	mov	si, word ptr [bp+SVC_ARG7]	;@0247C
	call	COPY_ENVIRONMENT	;@0247F
	pop	ds	;@02482
	pop	es	;@02483
	pop	di	;@02484
	call	QUEUE_PACKET	;@02485
	call	PSP_SYNC	;@02488
	mov	ax, word ptr es:[COMM_EXIT_REASON]	;@0248B
@@8:	mov	word ptr ds:[SVC_RESULT], ax	;@0248F
	mov	bx, word ptr es:[COMM_CLIENT_TSS]	;@02492
	push	ds	;@02497
	push	si	;@02498
	mov	ds, word ptr [bp+SVC_ARG10]	;@02499
	mov	si, word ptr [bp+SVC_ARG9]	;@0249C
	mov	word ptr [si], bx	;@0249F
	pop	si	;@024A1
	pop	ds	;@024A2
@@9:	pop	bx	;@024A3
	call	UNHOOK_CTRL_C	;@024A4
	mov	ax, word ptr ds:[SVC_RESULT]	;@024A7
	pop	di	;@024AA
	pop	si	;@024AB
	pop	es	;@024AC
	pop	ds	;@024AD
	pop	bp	;@024AE
	retf	;@024AF

; SVC_READ_DESCRIPTOR: the 8-byte descriptor of the selector SVC_ARG2 copied to SVC_ARG4:SVC_ARG3
; (READ_DESCRIPTOR: from the GDT, or for an LDT selector from the LDT of the task SVC_ARG1; while
; COMM_MAP_LOCK is set, a descriptor with SVC_ARG2 taken as a real mode segment is made instead).
; Nothing is done when SVC_ARG1 fails CHECK_HANDLE. AX = SVC_ARG1 either way. (It was named
; SVC_READ_BLOCK.)
SVC_READ_DESCRIPTOR:	push	bp	;@024B0
	mov	bp, sp	;@024B1
	push	ds	;@024B3
	push	es	;@024B4
	push	si	;@024B5
	push	di	;@024B6
	mov	ax, seg DRV_DATA_START	;@024B7
	mov	ds, ax	;@024BA
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@024BC
	mov	ax, word ptr [bp+SVC_ARG1]	;@024C0
	call	CHECK_HANDLE	;@024C3
	jb	@@1	;@024C6
	mov	si, word ptr [bp+SVC_ARG2]	;@024C8
	mov	ds, word ptr [bp+SVC_ARG4]	;@024CB
	mov	bx, word ptr [bp+SVC_ARG3]	;@024CE
	call	READ_DESCRIPTOR	;@024D1
@@1:	pop	di	;@024D4
	pop	si	;@024D5
	pop	es	;@024D6
	pop	ds	;@024D7
	pop	bp	;@024D8
	retf	;@024D9

; SVC_RUN_TASK: the task SVC_ARG1 (a TSS selector, the handle SVC_EXEC gives; CHECK_HANDLE, else AX
; 3) run by the kernel as SVC_ARG2 says. 0: resumed and waited for until the kernel answers
; (RESUME_TASK). 1: the same with WAIT_MODE 1 (RETRY_COUNTER loaded from RETRY_COUNT). 5: resumed
; with WAIT_MODE 2 (the wait also ends after one of the kernel's requests is served). 3: one
; instruction stepped (STEP_TASK, CX 1). 4: ended (END_TASK, AX 0). Handle checking
; (CTRL_C_STATE+22) is off for 1 and 5, on for the others. INT 23h is hooked meanwhile. With
; WAIT_MODE 0, EXIT_CLEANUP_FLAG set and a result below 100h, the VCPI, XMS and INT 15h hooks are
; then given back: a bug, as that is also so after a single step (mode 3), a bad handle or a mode 0
; stop below 100h, with the program still loaded. AX = the result. (It was named SVC_TERMINATE.)
SVC_RUN_TASK:	push	bp	;@024DA
	mov	bp, sp	;@024DB
	push	ds	;@024DD
	push	es	;@024DE
	push	si	;@024DF
	push	di	;@024E0
	mov	ax, seg DRV_DATA_START	;@024E1
	mov	ds, ax	;@024E4
	mov	ah, 51h	;@024E6
	int	21h	;@024E8
	push	bx	;@024EA
	call	HOOK_CTRL_C	;@024EB
	mov	bx, word ptr [bp+SVC_ARG2]	;@024EE
	cmp	bx, 1	;@024F1
	jne	@@1	;@024F4
	mov	byte ptr cs:CTRL_C_STATE+22, 0	;@024F6
	jmp	@@3	;@024FC
@@1:	cmp	bx, 5	;@024FF
	jne	@@2	;@02502
	mov	byte ptr cs:CTRL_C_STATE+22, 0	;@02504
	jmp	@@3	;@0250A
@@2:	mov	byte ptr cs:CTRL_C_STATE+22, 1	;@0250D
@@3:	mov	ax, word ptr [bp+SVC_ARG1]	;@02513
	call	CHECK_HANDLE	;@02516
	jae	@@4	;@02519
	mov	ax, 3	;@0251B
	jmp	@@10	;@0251E
@@4:	mov	bx, word ptr [bp+SVC_ARG2]	;@02521
	cmp	bx, 0	;@02524
	jne	@@5	;@02527
	mov	byte ptr ds:[WAIT_MODE], 0	;@02529
	call	RESUME_TASK	;@0252E
	jmp	@@9	;@02531
@@5:	cmp	bx, 3	;@02534
	jne	@@6	;@02537
	mov	cx, 1	;@02539
	mov	byte ptr ds:[WAIT_MODE], 0	;@0253C
	call	STEP_TASK	;@02541
	jmp	@@9	;@02544
@@6:	cmp	bx, 1	;@02547
	jne	@@7	;@0254A
	mov	byte ptr ds:[WAIT_MODE], 1	;@0254C
	mov	bx, word ptr ds:[RETRY_COUNT]	;@02551
	mov	word ptr ds:[RETRY_COUNTER], bx	;@02555
	call	RESUME_TASK	;@02559
	jmp	@@9	;@0255C
@@7:	cmp	bx, 5	;@0255F
	jne	@@8	;@02562
	mov	byte ptr ds:[WAIT_MODE], 2	;@02564
	mov	bx, word ptr ds:[RETRY_COUNT]	;@02569
	mov	word ptr ds:[RETRY_COUNTER], bx	;@0256D
	call	RESUME_TASK	;@02571
	jmp	@@9	;@02574
@@8:	cmp	bx, 4	;@02577
	jne	@@9	;@0257A
	call	END_TASK	;@0257C
	xor	ax, ax	;@0257F
@@9:	mov	word ptr ds:[SVC_RESULT], ax	;@02581
@@10:	cmp	byte ptr ds:[WAIT_MODE], 0	;@02584
	jne	@@13	;@02589
	cmp	byte ptr ds:[EXIT_CLEANUP_FLAG], 0	;@0258B
	je	@@13	;@02590
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@02592
	cmp	ax, 100h	;@02596
	jae	@@13	;@02599
	cmp	word ptr es:[VCPI_ENTRY_SELECTOR], 0	;@0259B
	je	@@11	;@025A1
	call	UNHOOK_INT67	;@025A3
@@11:	cmp	word ptr cs:INIT_STATE+15, 0	;@025A6
	je	@@12	;@025AC
	mov	ah, 0Dh	;@025AE
	mov	dx, word ptr cs:INIT_STATE+15	;@025B0
	call	dword ptr cs:INIT_STATE+11	;@025B5
	mov	ah, 0Ah	;@025BA
	mov	dx, word ptr cs:INIT_STATE+15	;@025BC
	call	dword ptr cs:INIT_STATE+11	;@025C1
@@12:	cmp	byte ptr ds:[INT15_HOOKED], 0	;@025C6
	je	@@13	;@025CB
	call	UNHOOK_INT15	;@025CD
@@13:	mov	byte ptr ds:[WAIT_MODE], 0	;@025D0
	pop	bx	;@025D5
	call	UNHOOK_CTRL_C	;@025D6
	mov	ax, word ptr ds:[SVC_RESULT]	;@025D9
	pop	di	;@025DC
	pop	si	;@025DD
	pop	es	;@025DE
	pop	ds	;@025DF
	pop	bp	;@025E0
	retf	;@025E1

; SVC_STEP_TASK: the task SVC_ARG1 (CHECK_HANDLE, else AX 3) single-stepped as many times as the
; word at SVC_ARG3:SVC_ARG2 says (STEP_TASK); the steps not done are written back there. INT 23h is
; hooked meanwhile. AX 0 when the last step ended in the debug trap, else COMM_EXIT_REASON. (It was
; named SVC_FREE_HANDLE.)
SVC_STEP_TASK:	push	bp	;@025E2
	mov	bp, sp	;@025E3
	push	ds	;@025E5
	push	es	;@025E6
	push	si	;@025E7
	push	di	;@025E8
	mov	ax, seg DRV_DATA_START	;@025E9
	mov	ds, ax	;@025EC
	mov	ah, 51h	;@025EE
	int	21h	;@025F0
	push	bx	;@025F2
	call	HOOK_CTRL_C	;@025F3
	mov	ax, word ptr [bp+SVC_ARG1]	;@025F6
	call	CHECK_HANDLE	;@025F9
	jae	@@1	;@025FC
	mov	ax, 3	;@025FE
	jmp	@@2	;@02601
@@1:	push	ds	;@02604
	push	si	;@02605
	mov	ds, word ptr [bp+SVC_ARG3]	;@02606
	mov	si, word ptr [bp+SVC_ARG2]	;@02609
	mov	cx, word ptr [si]	;@0260C
	pop	si	;@0260E
	pop	ds	;@0260F
	call	STEP_TASK	;@02610
	push	ds	;@02613
	push	si	;@02614
	mov	ds, word ptr [bp+SVC_ARG3]	;@02615
	mov	si, word ptr [bp+SVC_ARG2]	;@02618
	mov	word ptr [si], cx	;@0261B
	pop	si	;@0261D
	pop	ds	;@0261E
@@2:	mov	word ptr ds:[SVC_RESULT], ax	;@0261F
	pop	bx	;@02622
	call	UNHOOK_CTRL_C	;@02623
	pop	di	;@02626
	pop	si	;@02627
	pop	es	;@02628
	pop	ds	;@02629
	pop	bp	;@0262A
	retf	;@0262B

SOS_CALLER_DS	equ	-2	; the caller's DS (pushed), passed to OPEN_SLOT
SOS_CALLER_ES	equ	-4	; the caller's ES (pushed), passed to OPEN_SLOT
; SVC_OPEN_SLOT, SVC_CLOSE_SLOT: far services over the module slots.
SVC_OPEN_SLOT:	push	bp	;@0262C
	mov	bp, sp	;@0262D
	push	ds	;@0262F
	push	es	;@02630
	push	si	;@02631
	push	di	;@02632
	mov	ax, seg DRV_DATA_START	;@02633
	mov	ds, ax	;@02636
	mov	ax, word ptr [bp+SVC_ARG2]	;@02638
	mov	bx, word ptr [bp+SVC_ARG1]	;@0263B
	push	bx	;@0263E
	push	ax	;@0263F
	mov	ax, word ptr [bp+SVC_ARG4]	;@02640
	mov	bx, word ptr [bp+SVC_ARG3]	;@02643
	push	bx	;@02646
	push	ax	;@02647
	mov	ax, word ptr [bp+SVC_ARG6]	;@02648
	mov	bx, word ptr [bp+SVC_ARG5]	;@0264B
	xor	cx, cx	;@0264E
	push	cx	;@02650
	push	bx	;@02651
	push	ax	;@02652
	mov	ax, word ptr [bp+SOS_CALLER_DS]	;@02653
	push	ax	;@02656
	mov	ax, word ptr [bp+SOS_CALLER_ES]	;@02657
	push	ax	;@0265A
	xor	ax, ax	;@0265B
	push	ax	;@0265D
	push	ax	;@0265E
	call	OPEN_SLOT	;@0265F
	add	sp, 16h	;@02662
	pop	di	;@02665
	pop	si	;@02666
	pop	es	;@02667
	pop	ds	;@02668
	pop	bp	;@02669
	retf	;@0266A
; SVC_CLOSE_SLOT: the slot named by the arguments closed (CLOSE_SLOT).
SVC_CLOSE_SLOT:	push	bp	;@0266B
	mov	bp, sp	;@0266C
	push	ds	;@0266E
	push	es	;@0266F
	push	si	;@02670
	push	di	;@02671
	mov	ax, seg DRV_DATA_START	;@02672
	mov	ds, ax	;@02675
	mov	ax, word ptr [bp+SVC_ARG2]	;@02677
	mov	bx, word ptr [bp+SVC_ARG1]	;@0267A
	call	CLOSE_SLOT_BY_NAME	;@0267D
	pop	di	;@02680
	pop	si	;@02681
	pop	es	;@02682
	pop	ds	;@02683
	pop	bp	;@02684
	retf	;@02685

; SVC_SET_INT16_HOOK: the far routine at SVC_ARG3:SVC_ARG2 kept in TRANSFER_TARGET (5Ch) for
; REQUEST_12, which then calls it instead of INT 16h for the kernel's keyboard requests (registers
; loaded, AX pushed). TARGET_SET 1, or 0 for a null pointer. SVC_ARG1 is not used. AX 0. (It was
; named SVC_SET_TARGET.)
SVC_SET_INT16_HOOK:	push	bp	;@02686
	mov	bp, sp	;@02687
	push	ds	;@02689
	push	es	;@0268A
	push	si	;@0268B
	push	di	;@0268C
	mov	ax, seg DRV_DATA_START	;@0268D
	mov	ds, ax	;@02690
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@02692
	mov	ax, word ptr [bp+SVC_ARG3]	;@02696
	mov	bx, word ptr [bp+SVC_ARG2]	;@02699
	mov	word ptr ds:[TRANSFER_TARGET+2], ax	;@0269C
	mov	word ptr ds:[TRANSFER_TARGET], bx	;@0269F
	mov	cx, ax	;@026A3
	or	cx, bx	;@026A5
	jne	@@1	;@026A7
	mov	byte ptr ds:[TARGET_SET], 0	;@026A9
	jmp	@@2	;@026AE
@@1:	mov	byte ptr ds:[TARGET_SET], 1	;@026B1
@@2:	xor	ax, ax	;@026B6
	mov	word ptr ds:[SVC_RESULT], ax	;@026B8
	pop	di	;@026BB
	pop	si	;@026BC
	pop	es	;@026BD
	pop	ds	;@026BE
	pop	bp	;@026BF
	retf	;@026C0

; SVC_READ_MAPPED, SVC_WRITE_MAPPED: as SVC_READ_LINEAR and SVC_WRITE_LINEAR (READ_TASK_MEMORY or
; WRITE_TASK_MEMORY of SVC_ARG5 bytes, the same arguments), but with COMM_MAP_LOCK left as it is, not
; suspended. (They were named SVC_GET_FIELD and SVC_PUT_FIELD, "a word".)
SVC_READ_MAPPED:	push	bp	;@026C1
	mov	bp, sp	;@026C2
	push	ds	;@026C4
	push	es	;@026C5
	push	si	;@026C6
	push	di	;@026C7
	mov	ax, seg DRV_DATA_START	;@026C8
	mov	ds, ax	;@026CB
	mov	ax, word ptr [bp+SVC_ARG1]	;@026CD
	call	CHECK_HANDLE	;@026D0
	jae	@@1	;@026D3
	mov	ax, 3	;@026D5
	jmp	@@2	;@026D8
@@1:	mov	ax, word ptr [bp+SVC_ARG4]	;@026DB
	mov	bx, word ptr [bp+SVC_ARG3]	;@026DE
	mov	cx, word ptr [bp+SVC_ARG5]	;@026E1
	mov	dx, word ptr [bp+SVC_ARG1]	;@026E4
	mov	si, word ptr [bp+SVC_ARG2]	;@026E7
	mov	es, word ptr [bp+SVC_ARG7]	;@026EA
	mov	di, word ptr [bp+SVC_ARG6]	;@026ED
	call	READ_TASK_MEMORY	;@026F0
@@2:	mov	word ptr ds:[SVC_RESULT], ax	;@026F3
	pop	di	;@026F6
	pop	si	;@026F7
	pop	es	;@026F8
	pop	ds	;@026F9
	pop	bp	;@026FA
	retf	;@026FB
; SVC_WRITE_MAPPED: the writing half (WRITE_TASK_MEMORY).
SVC_WRITE_MAPPED:	push	bp	;@026FC
	mov	bp, sp	;@026FD
	push	ds	;@026FF
	push	es	;@02700
	push	si	;@02701
	push	di	;@02702
	mov	ax, seg DRV_DATA_START	;@02703
	mov	ds, ax	;@02706
	mov	ax, word ptr [bp+SVC_ARG1]	;@02708
	call	CHECK_HANDLE	;@0270B
	jae	@@1	;@0270E
	mov	ax, 3	;@02710
	jmp	@@2	;@02713
@@1:	mov	ax, word ptr [bp+SVC_ARG4]	;@02716
	mov	bx, word ptr [bp+SVC_ARG3]	;@02719
	mov	cx, word ptr [bp+SVC_ARG5]	;@0271C
	mov	dx, word ptr [bp+SVC_ARG1]	;@0271F
	mov	si, word ptr [bp+SVC_ARG2]	;@02722
	mov	es, word ptr [bp+SVC_ARG7]	;@02725
	mov	di, word ptr [bp+SVC_ARG6]	;@02728
	call	WRITE_TASK_MEMORY	;@0272B
@@2:	mov	word ptr ds:[SVC_RESULT], ax	;@0272E
	pop	di	;@02731
	pop	si	;@02732
	pop	es	;@02733
	pop	ds	;@02734
	pop	bp	;@02735
	retf	;@02736

; SVC_READ_LINEAR, SVC_WRITE_LINEAR: SVC_ARG5 bytes read from, or written to, offset
; SVC_ARG4:SVC_ARG3 in the selector SVC_ARG2 of the task SVC_ARG1 (READ_TASK_MEMORY or WRITE_TASK_MEMORY;
; SELECTOR_TO_LINEAR makes it linear), to or from SVC_ARG7:SVC_ARG6. COMM_MAP_LOCK is cleared
; meanwhile, so the selector is looked up as a selector. AX 3 when SVC_ARG1 fails CHECK_HANDLE.
SVC_READ_LINEAR:	push	bp	;@02737
	mov	bp, sp	;@02738
	push	ds	;@0273A
	push	es	;@0273B
	push	si	;@0273C
	push	di	;@0273D
	mov	ax, seg DRV_DATA_START	;@0273E
	mov	ds, ax	;@02741
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@02743
	xor	ax, ax	;@02747
	xchg	word ptr es:[COMM_MAP_LOCK], ax	;@02749
	push	ax	;@0274E
	mov	ax, word ptr [bp+SVC_ARG1]	;@0274F
	call	CHECK_HANDLE	;@02752
	jae	@@1	;@02755
	mov	ax, 3	;@02757
	jmp	@@2	;@0275A
@@1:	mov	ax, word ptr [bp+SVC_ARG4]	;@0275D
	mov	bx, word ptr [bp+SVC_ARG3]	;@02760
	mov	cx, word ptr [bp+SVC_ARG5]	;@02763
	mov	dx, word ptr [bp+SVC_ARG1]	;@02766
	mov	si, word ptr [bp+SVC_ARG2]	;@02769
	mov	es, word ptr [bp+SVC_ARG7]	;@0276C
	mov	di, word ptr [bp+SVC_ARG6]	;@0276F
	call	READ_TASK_MEMORY	;@02772
@@2:	mov	word ptr ds:[SVC_RESULT], ax	;@02775
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@02778
	pop	word ptr es:[COMM_MAP_LOCK]	;@0277C
	pop	di	;@02781
	pop	si	;@02782
	pop	es	;@02783
	pop	ds	;@02784
	pop	bp	;@02785
	retf	;@02786
; SVC_WRITE_LINEAR: the writing half.
SVC_WRITE_LINEAR:	push	bp	;@02787
	mov	bp, sp	;@02788
	push	ds	;@0278A
	push	es	;@0278B
	push	si	;@0278C
	push	di	;@0278D
	mov	ax, seg DRV_DATA_START	;@0278E
	mov	ds, ax	;@02791
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@02793
	xor	ax, ax	;@02797
	xchg	word ptr es:[COMM_MAP_LOCK], ax	;@02799
	push	ax	;@0279E
	mov	ax, word ptr [bp+SVC_ARG1]	;@0279F
	call	CHECK_HANDLE	;@027A2
	jae	@@1	;@027A5
	mov	ax, 3	;@027A7
	jmp	@@2	;@027AA
@@1:	mov	ax, word ptr [bp+SVC_ARG4]	;@027AD
	mov	bx, word ptr [bp+SVC_ARG3]	;@027B0
	mov	cx, word ptr [bp+SVC_ARG5]	;@027B3
	mov	dx, word ptr [bp+SVC_ARG1]	;@027B6
	mov	si, word ptr [bp+SVC_ARG2]	;@027B9
	mov	es, word ptr [bp+SVC_ARG7]	;@027BC
	mov	di, word ptr [bp+SVC_ARG6]	;@027BF
	call	WRITE_TASK_MEMORY	;@027C2
@@2:	mov	word ptr ds:[SVC_RESULT], ax	;@027C5
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@027C8
	pop	word ptr es:[COMM_MAP_LOCK]	;@027CC
	pop	di	;@027D1
	pop	si	;@027D2
	pop	es	;@027D3
	pop	ds	;@027D4
	pop	bp	;@027D5
	retf	;@027D6

; SVC_GET_VALUE_2, SVC_SET_VALUE_2, SVC_GET_VALUE, SVC_SET_VALUE: dwords kept in the communication
; area by number for the caller (the driver and the kernel do not use them). (They were named
; SVC_READ_BYTES, SVC_READ_BYTES_2, SVC_WRITE_BYTES and SVC_WRITE_BYTES_2.)
; SVC_GET_VALUE_2: DX:AX = COMM_VALUES_2 number SVC_ARG1 (0, 2 or 3; FFFFFFFFh for another number).
SVC_GET_VALUE_2:	push	bp	;@027D7
	mov	bp, sp	;@027D8
	push	ds	;@027DA
	push	es	;@027DB
	push	si	;@027DC
	push	di	;@027DD
	mov	ax, seg DRV_DATA_START	;@027DE
	mov	ds, ax	;@027E1
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@027E3
	mov	ax, word ptr [bp+SVC_ARG1]	;@027E7
	cmp	ax, 0	;@027EA
	jne	@@1	;@027ED
	mov	ax, word ptr es:[COMM_VALUES_2]	;@027EF
	mov	dx, word ptr es:[COMM_VALUES_2+2]	;@027F3
	jmp	@@4	;@027F8
@@1:	cmp	ax, 2	;@027FB
	jne	@@2	;@027FE
	mov	ax, word ptr es:[COMM_VALUES_2+8]	;@02800
	mov	dx, word ptr es:[COMM_VALUES_2+10]	;@02804
	jmp	@@4	;@02809
@@2:	cmp	ax, 3	;@0280C
	jne	@@3	;@0280F
	mov	ax, word ptr es:[COMM_VALUES_2+12]	;@02811
	mov	dx, word ptr es:[COMM_VALUES_2+14]	;@02815
	jmp	@@4	;@0281A
@@3:	mov	ax, 0FFFFh	;@0281D
	mov	dx, ax	;@02820
@@4:	pop	di	;@02822
	pop	si	;@02823
	pop	es	;@02824
	pop	ds	;@02825
	pop	bp	;@02826
	retf	;@02827
; SVC_SET_VALUE_2: COMM_VALUES_2 number SVC_ARG1 (0, 2 or 3; others ignored) = SVC_ARG3:SVC_ARG2.
SVC_SET_VALUE_2:	push	bp	;@02828
	mov	bp, sp	;@02829
	push	ds	;@0282B
	push	es	;@0282C
	push	si	;@0282D
	push	di	;@0282E
	mov	ax, seg DRV_DATA_START	;@0282F
	mov	ds, ax	;@02832
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@02834
	mov	ax, word ptr [bp+SVC_ARG3]	;@02838
	mov	bx, word ptr [bp+SVC_ARG2]	;@0283B
	mov	cx, word ptr [bp+SVC_ARG1]	;@0283E
	cmp	cx, 0	;@02841
	jne	@@1	;@02844
	mov	word ptr es:[COMM_VALUES_2], bx	;@02846
	mov	word ptr es:[COMM_VALUES_2+2], ax	;@0284B
	jmp	@@3	;@0284F
@@1:	cmp	cx, 2	;@02852
	jne	@@2	;@02855
	mov	word ptr es:[COMM_VALUES_2+8], bx	;@02857
	mov	word ptr es:[COMM_VALUES_2+10], ax	;@0285C
	jmp	@@3	;@02860
@@2:	cmp	cx, 3	;@02863
	jne	@@3	;@02866
	mov	word ptr es:[COMM_VALUES_2+12], bx	;@02868
	mov	word ptr es:[COMM_VALUES_2+14], ax	;@0286D
@@3:	pop	di	;@02871
	pop	si	;@02872
	pop	es	;@02873
	pop	ds	;@02874
	pop	bp	;@02875
	retf	;@02876
; SVC_GET_VALUE: DX:AX = COMM_VALUES number SVC_ARG1 (0 to 7; FFFFFFFFh for another).
SVC_GET_VALUE:	push	bp	;@02877
	mov	bp, sp	;@02878
	push	ds	;@0287A
	push	es	;@0287B
	push	si	;@0287C
	push	di	;@0287D
	mov	ax, seg DRV_DATA_START	;@0287E
	mov	ds, ax	;@02881
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@02883
	mov	ax, word ptr [bp+SVC_ARG1]	;@02887
	cmp	ax, 0	;@0288A
	jne	@@1	;@0288D
	mov	ax, word ptr es:[COMM_VALUES]	;@0288F
	mov	dx, word ptr es:[COMM_VALUES+2]	;@02893
	jmp	@@9	;@02898
@@1:	cmp	ax, 1	;@0289B
	jne	@@2	;@0289E
	mov	ax, word ptr es:[COMM_VALUES+4]	;@028A0
	mov	dx, word ptr es:[COMM_VALUES+6]	;@028A4
	jmp	@@9	;@028A9
@@2:	cmp	ax, 2	;@028AC
	jne	@@3	;@028AF
	mov	ax, word ptr es:[COMM_VALUES+8]	;@028B1
	mov	dx, word ptr es:[COMM_VALUES+10]	;@028B5
	jmp	@@9	;@028BA
@@3:	cmp	ax, 3	;@028BD
	jne	@@4	;@028C0
	mov	ax, word ptr es:[COMM_VALUES+12]	;@028C2
	mov	dx, word ptr es:[COMM_VALUES+14]	;@028C6
	jmp	@@9	;@028CB
@@4:	cmp	ax, 4	;@028CE
	jne	@@5	;@028D1
	mov	ax, word ptr es:[COMM_VALUES+16]	;@028D3
	mov	dx, word ptr es:[COMM_VALUES+18]	;@028D7
	jmp	@@9	;@028DC
@@5:	cmp	ax, 5	;@028DF
	jne	@@6	;@028E2
	mov	ax, word ptr es:[COMM_VALUES+20]	;@028E4
	mov	dx, word ptr es:[COMM_VALUES+22]	;@028E8
	jmp	@@9	;@028ED
@@6:	cmp	ax, 6	;@028F0
	jne	@@7	;@028F3
	mov	ax, word ptr es:[COMM_VALUES+24]	;@028F5
	mov	dx, word ptr es:[COMM_VALUES+26]	;@028F9
	jmp	@@9	;@028FE
@@7:	cmp	ax, 7	;@02901
	jne	@@8	;@02904
	mov	ax, word ptr es:[COMM_VALUES+28]	;@02906
	mov	dx, word ptr es:[COMM_VALUES+30]	;@0290A
	jmp	@@9	;@0290F
@@8:	mov	ax, 0FFFFh	;@02912
	mov	dx, ax	;@02915
@@9:	pop	di	;@02917
	pop	si	;@02918
	pop	es	;@02919
	pop	ds	;@0291A
	pop	bp	;@0291B
	retf	;@0291C
; SVC_SET_VALUE: COMM_VALUES number SVC_ARG1 (0 to 7) = SVC_ARG3:SVC_ARG2; AX and DX FFFFh for
; another number.
SVC_SET_VALUE:	push	bp	;@0291D
	mov	bp, sp	;@0291E
	push	ds	;@02920
	push	es	;@02921
	push	si	;@02922
	push	di	;@02923
	mov	ax, seg DRV_DATA_START	;@02924
	mov	ds, ax	;@02927
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@02929
	mov	ax, word ptr [bp+SVC_ARG3]	;@0292D
	mov	bx, word ptr [bp+SVC_ARG2]	;@02930
	mov	cx, word ptr [bp+SVC_ARG1]	;@02933
	cmp	cx, 0	;@02936
	jne	@@1	;@02939
	mov	word ptr es:[COMM_VALUES], bx	;@0293B
	mov	word ptr es:[COMM_VALUES+2], ax	;@02940
	jmp	@@9	;@02944
@@1:	cmp	cx, 1	;@02947
	jne	@@2	;@0294A
	mov	word ptr es:[COMM_VALUES+4], bx	;@0294C
	mov	word ptr es:[COMM_VALUES+6], ax	;@02951
	jmp	@@9	;@02955
@@2:	cmp	cx, 2	;@02958
	jne	@@3	;@0295B
	mov	word ptr es:[COMM_VALUES+8], bx	;@0295D
	mov	word ptr es:[COMM_VALUES+10], ax	;@02962
	jmp	@@9	;@02966
@@3:	cmp	cx, 3	;@02969
	jne	@@4	;@0296C
	mov	word ptr es:[COMM_VALUES+12], bx	;@0296E
	mov	word ptr es:[COMM_VALUES+14], ax	;@02973
	jmp	@@9	;@02977
@@4:	cmp	cx, 4	;@0297A
	jne	@@5	;@0297D
	mov	word ptr es:[COMM_VALUES+16], bx	;@0297F
	mov	word ptr es:[COMM_VALUES+18], ax	;@02984
	jmp	@@9	;@02988
@@5:	cmp	cx, 5	;@0298B
	jne	@@6	;@0298E
	mov	word ptr es:[COMM_VALUES+20], bx	;@02990
	mov	word ptr es:[COMM_VALUES+22], ax	;@02995
	jmp	@@9	;@02999
@@6:	cmp	cx, 6	;@0299C
	jne	@@7	;@0299F
	mov	word ptr es:[COMM_VALUES+24], bx	;@029A1
	mov	word ptr es:[COMM_VALUES+26], ax	;@029A6
	jmp	@@9	;@029AA
@@7:	cmp	cx, 7	;@029AD
	jne	@@8	;@029B0
	mov	word ptr es:[COMM_VALUES+28], bx	;@029B2
	mov	word ptr es:[COMM_VALUES+30], ax	;@029B7
	jmp	@@9	;@029BB
@@8:	mov	ax, 0FFFFh	;@029BE
	mov	dx, ax	;@029C1
@@9:	pop	di	;@029C3
	pop	si	;@029C4
	pop	es	;@029C5
	pop	ds	;@029C6
	pop	bp	;@029C7
	retf	;@029C8

; SVC_GET_GDT_ALIAS, SVC_GET_LAST_ERROR, SVC_GET_CLIENT_TSS: fields of the communication area
; returned: COMM_GDT_ALIAS_SEL (8), COMM_LOAD_ERROR, COMM_CLIENT_TSS. (SVC_GET_GDT_ALIAS was named
; SVC_GET_STATUS.)
SVC_GET_GDT_ALIAS:	push	bp	;@029C9
	mov	bp, sp	;@029CA
	push	ds	;@029CC
	push	es	;@029CD
	push	si	;@029CE
	push	di	;@029CF
	mov	ax, seg DRV_DATA_START	;@029D0
	mov	ds, ax	;@029D3
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@029D5
	mov	ax, word ptr es:[COMM_GDT_ALIAS_SEL]	;@029D9
	pop	di	;@029DD
	pop	si	;@029DE
	pop	es	;@029DF
	pop	ds	;@029E0
	pop	bp	;@029E1
	retf	;@029E2
; SVC_GET_LAST_ERROR: COMM_LOAD_ERROR returned.
SVC_GET_LAST_ERROR:	push	bp	;@029E3
	mov	bp, sp	;@029E4
	push	ds	;@029E6
	push	es	;@029E7
	push	si	;@029E8
	push	di	;@029E9
	mov	ax, seg DRV_DATA_START	;@029EA
	mov	ds, ax	;@029ED
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@029EF
	mov	al, byte ptr es:[COMM_LOAD_ERROR]	;@029F3
	xor	ah, ah	;@029F7
	pop	di	;@029F9
	pop	si	;@029FA
	pop	es	;@029FB
	pop	ds	;@029FC
	pop	bp	;@029FD
	retf	;@029FE
; SVC_GET_CLIENT_TSS: AX = COMM_CLIENT_TSS, the client task's TSS selector (the handle the other
; services take). (It was named SVC_GET_FUNCTION.)
SVC_GET_CLIENT_TSS:	push	bp	;@029FF
	mov	bp, sp	;@02A00
	push	ds	;@02A02
	push	es	;@02A03
	push	si	;@02A04
	push	di	;@02A05
	mov	ax, seg DRV_DATA_START	;@02A06
	mov	ds, ax	;@02A09
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@02A0B
	mov	ax, word ptr es:[COMM_CLIENT_TSS]	;@02A0F
	pop	di	;@02A13
	pop	si	;@02A14
	pop	es	;@02A15
	pop	ds	;@02A16
	pop	bp	;@02A17
	retf	;@02A18

; SVC_CHECK_HANDLE: AX = SVC_ARG1 when it passes CHECK_HANDLE (a GDT selector whose descriptor is a
; TSS, or anything while handle checking is off), else 0. (It was named SVC_HANDLE_INFO.)
SVC_CHECK_HANDLE:	push	bp	;@02A19
	mov	bp, sp	;@02A1A
	push	ds	;@02A1C
	push	es	;@02A1D
	push	si	;@02A1E
	push	di	;@02A1F
	mov	ax, seg DRV_DATA_START	;@02A20
	mov	ds, ax	;@02A23
	push	es	;@02A25
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@02A26
	mov	ax, word ptr [bp+SVC_ARG1]	;@02A2A
	call	CHECK_HANDLE	;@02A2D
	jb	@@1	;@02A30
	mov	ax, word ptr [bp+SVC_ARG1]	;@02A32
	jmp	@@2	;@02A35
@@1:	xor	ax, ax	;@02A38
@@2:	pop	es	;@02A3A
	pop	di	;@02A3B
	pop	si	;@02A3C
	pop	es	;@02A3D
	pop	ds	;@02A3E
	pop	bp	;@02A3F
	retf	;@02A40

; SVC_SELECTOR_TO_LINEAR: DX:AX = the linear address of offset SVC_ARG4:SVC_ARG3 in the selector
; SVC_ARG2 of the task SVC_ARG1 (SELECTOR_TO_LINEAR), or 0 when ZF is set on return: a bug, the
; jne at 02A60 tests ZF where SELECTOR_TO_LINEAR reports with carry, and ZF is left by its adc, so
; every address below 10000h comes back as 0. (It was named SVC_SEND_PACKET.)
SVC_SELECTOR_TO_LINEAR:	push	bp	;@02A41
	mov	bp, sp	;@02A42
	push	ds	;@02A44
	push	es	;@02A45
	push	si	;@02A46
	push	di	;@02A47
	mov	ax, seg DRV_DATA_START	;@02A48
	mov	ds, ax	;@02A4B
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@02A4D
	mov	si, word ptr [bp+SVC_ARG2]	;@02A51
	mov	ax, word ptr [bp+SVC_ARG4]	;@02A54
	mov	bx, word ptr [bp+SVC_ARG3]	;@02A57
	mov	cx, word ptr [bp+SVC_ARG1]	;@02A5A
	call	SELECTOR_TO_LINEAR	;@02A5D
	jne	@@1	;@02A60
	xor	ax, ax	;@02A62
	mov	dx, ax	;@02A64
	jmp	@@2	;@02A66
@@1:	mov	dx, ax	;@02A69
	mov	ax, bx	;@02A6B
@@2:	pop	di	;@02A6D
	pop	si	;@02A6E
	pop	es	;@02A6F
	pop	ds	;@02A70
	pop	bp	;@02A71
	retf	;@02A72

; SVC_SET_RETRIES: the retry count set (at least 1).
SVC_SET_RETRIES:	push	bp	;@02A73
	mov	bp, sp	;@02A74
	push	ds	;@02A76
	push	es	;@02A77
	push	si	;@02A78
	push	di	;@02A79
	mov	ax, seg DRV_DATA_START	;@02A7A
	mov	ds, ax	;@02A7D
	cmp	word ptr [bp+SVC_ARG1], 0	;@02A7F
	jne	@@1	;@02A83
	mov	word ptr [bp+SVC_ARG1], 1	;@02A85
@@1:	mov	ax, word ptr [bp+SVC_ARG1]	;@02A8A
	mov	word ptr ds:[RETRY_COUNT], ax	;@02A8D
	pop	di	;@02A90
	pop	si	;@02A91
	pop	es	;@02A92
	pop	ds	;@02A93
	pop	bp	;@02A94
	retf	;@02A95

; SVC_NAME_ADD, SVC_NAME_SET_VALUE, SVC_NAME_GET_VALUE, SVC_NAME_ADD_2: the kernel's table of named
; values (NAME_TABLE) used through request 8 (START_NAME_REQUEST, the name at ARG2:ARG1; the
; kernel's NAME_TABLE_PACKET_SERVICE). Each returns the packet's AX: 0, or 3Ch on failure.
; SVC_NAME_ADD adds the name (function 0). (They were named SVC_FILE_OP_0 to SVC_FILE_OP_3.)
SVC_NAME_ADD:	push	bp	;@02A96
	mov	bp, sp	;@02A97
	push	ds	;@02A99
	push	es	;@02A9A
	push	si	;@02A9B
	push	di	;@02A9C
	mov	ax, seg DRV_DATA_START	;@02A9D
	mov	ds, ax	;@02AA0
	mov	ds, word ptr [bp+SVC_ARG2]	;@02AA2
	mov	si, word ptr [bp+SVC_ARG1]	;@02AA5
	call	START_NAME_REQUEST	;@02AA8
	mov	word ptr es:[di+PK_FUNCTION], 0	;@02AAB
	call	SEND_PACKET_WAIT	;@02AB1
	mov	ax, word ptr es:[di+PK_AX]	;@02AB4
	call	FREE_PACKET	;@02AB8
	pop	di	;@02ABB
	pop	si	;@02ABC
	pop	es	;@02ABD
	pop	ds	;@02ABE
	pop	bp	;@02ABF
	retf	;@02AC0
; SVC_NAME_SET_VALUE: function 1: the name's value set to ARG4:ARG3 (high word, low word).
SVC_NAME_SET_VALUE:	push	bp	;@02AC1
	mov	bp, sp	;@02AC2
	push	ds	;@02AC4
	push	es	;@02AC5
	push	si	;@02AC6
	push	di	;@02AC7
	mov	ax, seg DRV_DATA_START	;@02AC8
	mov	ds, ax	;@02ACB
	mov	ds, word ptr [bp+SVC_ARG2]	;@02ACD
	mov	si, word ptr [bp+SVC_ARG1]	;@02AD0
	call	START_NAME_REQUEST	;@02AD3
	mov	word ptr es:[di+PK_FUNCTION], 1	;@02AD6
	mov	ax, word ptr [bp+SVC_ARG4]	;@02ADC
	mov	word ptr es:[di+PK_CX], ax	;@02ADF
	mov	ax, word ptr [bp+SVC_ARG3]	;@02AE3
	mov	word ptr es:[di+PK_DX], ax	;@02AE6
	call	SEND_PACKET_WAIT	;@02AEA
	mov	ax, word ptr es:[di+PK_AX]	;@02AED
	call	FREE_PACKET	;@02AF1
	pop	di	;@02AF4
	pop	si	;@02AF5
	pop	es	;@02AF6
	pop	ds	;@02AF7
	pop	bp	;@02AF8
	retf	;@02AF9
; SVC_NAME_GET_VALUE: function 2: the name's value stored at ARG4:ARG3 (low word PK_DX, then
; PK_CX). It is stored even when the call fails.
SVC_NAME_GET_VALUE:	push	bp	;@02AFA
	mov	bp, sp	;@02AFB
	push	ds	;@02AFD
	push	es	;@02AFE
	push	si	;@02AFF
	push	di	;@02B00
	mov	ax, seg DRV_DATA_START	;@02B01
	mov	ds, ax	;@02B04
	mov	ds, word ptr [bp+SVC_ARG2]	;@02B06
	mov	si, word ptr [bp+SVC_ARG1]	;@02B09
	call	START_NAME_REQUEST	;@02B0C
	mov	word ptr es:[di+PK_FUNCTION], 2	;@02B0F
	call	SEND_PACKET_WAIT	;@02B15
	mov	ds, word ptr [bp+SVC_ARG4]	;@02B18
	mov	si, word ptr [bp+SVC_ARG3]	;@02B1B
	mov	ax, word ptr es:[di+PK_DX]	;@02B1E
	mov	word ptr [si], ax	;@02B22
	mov	ax, word ptr es:[di+PK_CX]	;@02B24
	mov	word ptr [si+DD_HI], ax	;@02B28
	mov	ax, word ptr es:[di+PK_AX]	;@02B2B
	call	FREE_PACKET	;@02B2F
	pop	di	;@02B32
	pop	si	;@02B33
	pop	es	;@02B34
	pop	ds	;@02B35
	pop	bp	;@02B36
	retf	;@02B37
; SVC_NAME_ADD_2: the fourth name service, the same code as SVC_NAME_ADD (function 0). It was
; probably meant to delete the name (the kernel's function 3, DELETE_NAME_ENTRY), which the driver
; never asks for (a bug, at 02B4D).
SVC_NAME_ADD_2:	push	bp	;@02B38
	mov	bp, sp	;@02B39
	push	ds	;@02B3B
	push	es	;@02B3C
	push	si	;@02B3D
	push	di	;@02B3E
	mov	ax, seg DRV_DATA_START	;@02B3F
	mov	ds, ax	;@02B42
	mov	ds, word ptr [bp+SVC_ARG2]	;@02B44
	mov	si, word ptr [bp+SVC_ARG1]	;@02B47
	call	START_NAME_REQUEST	;@02B4A
	mov	word ptr es:[di+PK_FUNCTION], 0	;@02B4D
	call	SEND_PACKET_WAIT	;@02B53
	mov	ax, word ptr es:[di+PK_AX]	;@02B56
	call	FREE_PACKET	;@02B5A
	pop	di	;@02B5D
	pop	si	;@02B5E
	pop	es	;@02B5F
	pop	ds	;@02B60
	pop	bp	;@02B61
	retf	;@02B62

; START_NAME_REQUEST: ES:DI = a packet for request 8 (SELECT_PACKET flags 5), with 8 bytes from
; DS:SI (a name) copied into its data area (PACKET_BUFFER, which destroys DX). (It was named
; START_FILE_REQUEST.)
START_NAME_REQUEST:	push	ax	;@02B63
	push	bx	;@02B64
	push	cx	;@02B65
	push	si	;@02B66
	push	ds	;@02B67
	mov	bx, si	;@02B68
	push	ds	;@02B6A
	mov	ax, seg DRV_DATA_START	;@02B6B
	mov	ds, ax	;@02B6E
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@02B70
	pop	ds	;@02B74
	mov	al, 5	;@02B75
	call	SELECT_PACKET	;@02B77
	mov	word ptr es:[di+PK_REQUEST], 8	;@02B7A
	mov	cx, 8	;@02B80
	call	PACKET_BUFFER	;@02B83
	xchg	di, bx	;@02B86
	xchg	si, di	;@02B88
	mov	cx, 8	;@02B8A
	cld	;@02B8D
	rep movsb	;@02B8E
	mov	di, bx	;@02B90
	pop	ds	;@02B92
	pop	si	;@02B93
	pop	cx	;@02B94
	pop	bx	;@02B95
	pop	ax	;@02B96
	ret	;@02B97

; SVC_SELECTOR_TO_LINEAR_JUMP: a far jump on to SVC_SELECTOR_TO_LINEAR.
SVC_SELECTOR_TO_LINEAR_JUMP:	nosmart	;@02B98
	jmp	far ptr SVC_SELECTOR_TO_LINEAR
	smart

; ENVIRONMENT_SIZE: CX = (the paragraphs of DOS's current PSP's environment block, from its MCB,
; plus 5) times 16: the block's size in bytes plus 50h. AX, BX and ES are kept.
ENVIRONMENT_SIZE:	push	ax	;@02B9D
	push	bx	;@02B9E
	push	es	;@02B9F
	mov	ah, 62h	;@02BA0
	int	21h	;@02BA2
	mov	es, bx	;@02BA4
	mov	bx, word ptr es:[PSP_ENVIRONMENT]	;@02BA6
	dec	bx	;@02BAB
	mov	es, bx	;@02BAC
	mov	cx, word ptr es:[MCB_SIZE]	;@02BAE
	add	cx, 5	;@02BB3
	shl	cx, 1	;@02BB6
	shl	cx, 1	;@02BB8
	shl	cx, 1	;@02BBA
	shl	cx, 1	;@02BBC
	pop	es	;@02BBE
	pop	bx	;@02BBF
	pop	ax	;@02BC0
	ret	;@02BC1
	db	0	;@02BC2

; COPY_ENVIRONMENT: an environment copied from DS:SI to ES:DI, up to and including its double
; zero. It has no length limit and ignores CX, so SVC_EXEC's 1000h-byte truncation (0246A) does
; nothing and a large environment runs past the shared buffer (a bug). BX is loaded with
; PROMPT_PREFIX, which is never read. AH is destroyed.
COPY_ENVIRONMENT:	push	bx	;@02BC3
	cld	;@02BC4
	mov	ah, 1	;@02BC5
	mov	bx, offset PROMPT_PREFIX	;@02BC7
@@1:	lodsb	;@02BCA
	stosb	;@02BCB
	or	ah, al	;@02BCC
	jne	@@2	;@02BCE
	jmp	@@3	;@02BD0
	jmp	@@3	;@02BD3
@@2:	mov	ah, al	;@02BD6
	jmp	@@1	;@02BD8
@@3:	pop	bx	;@02BDA
	ret	;@02BDB

; PROMPT_PREFIX: 'PROMPT=' (loaded into BX by COPY_ENVIRONMENT but never read), then from +8
; CHECK_HANDLE's descriptor buffer (the access byte at +13).
PROMPT_PREFIX	db	'PROMPT=', 0, 0, 0, 0, 0, 0, 0, 0, 0	;@02BDC

; CHECK_HANDLE: carry unless AX is a valid handle: a GDT selector (TI bit clear) whose descriptor,
; read by READ_DESCRIPTOR into PROMPT_PREFIX+8 with COMM_MAP_LOCK cleared meanwhile, has access bit 0
; set and bit 2 clear, as a task state segment's does (types 1, 3, 9, 0Bh). There is no check, and
; no carry, while CTRL_C_STATE+22 is 0 (SVC_RUN_TASK clears it for its functions 1 and 5). DS is
; the driver's data.
CHECK_HANDLE:	cmp	byte ptr cs:CTRL_C_STATE+22, 0	;@02BEC
	jne	@@1	;@02BF2
	clc	;@02BF4
	ret	;@02BF5
@@1:	push	ax	;@02BF6
	push	bx	;@02BF7
	push	cx	;@02BF8
	push	si	;@02BF9
	push	ds	;@02BFA
	push	es	;@02BFB
	mov	es, word ptr ds:[COMM_AREA_SEG]	;@02BFC
	xor	bx, bx	;@02C00
	xchg	word ptr es:[COMM_MAP_LOCK], bx	;@02C02
	push	bx	;@02C07
	test	ax, 4	;@02C08
	jne	@@3	;@02C0B
	mov	si, ax	;@02C0D
	push	cs	;@02C0F
	pop	ds	;@02C10
	mov	bx, offset PROMPT_PREFIX+8	;@02C11
	call	READ_DESCRIPTOR	;@02C14
	mov	al, byte ptr cs:PROMPT_PREFIX+13	;@02C17
	and	al, 5	;@02C1B
	cmp	al, 1	;@02C1D
	jne	@@3	;@02C1F
	clc	;@02C21
@@2:	pop	word ptr es:[COMM_MAP_LOCK]	;@02C22
	pop	es	;@02C27
	pop	ds	;@02C28
	pop	si	;@02C29
	pop	cx	;@02C2A
	pop	bx	;@02C2B
	pop	ax	;@02C2C
	ret	;@02C2D
@@3:	stc	;@02C2E
	jmp	@@2	;@02C2F
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0	;@02C31
REFLECTORS	equ	$	; (an equate: a label would end CHECK_HANDLE's @@ scope)
	db	90h	;@02C40
; From 02C40 (REFLECTORS): a "nop; call
; @@4" per interrupt (inferred: the driver's real mode interrupt reflectors). @@4 makes BX the
; interrupt's number times 4 from the call's return address (less REFLECTORS+4) and, unless the link
; with the base is down (BASE_LINK_STATE), passes the interrupt to the kernel as request 5 (the
; registers in the packet, BP in PK_BP, the number in PK_FUNCTION), then returns by iret.
RFL_AX	equ	2	; @@4, BP after push ax and push bp: the AX slot, popped before the iret (the result goes there)
RFL_BX	equ	4	; the call's return address, exchanged for the caller's BX (popped before the iret)
	call	@@4	;@02C41
	nop	;@02C44
	call	@@4	;@02C45
	nop	;@02C48
	call	@@4	;@02C49
	nop	;@02C4C
	call	@@4	;@02C4D
	nop	;@02C50
	call	@@4	;@02C51
	nop	;@02C54
	call	@@4	;@02C55
	nop	;@02C58
	call	@@4	;@02C59
	nop	;@02C5C
	call	@@4	;@02C5D
	nop	;@02C60
	call	@@4	;@02C61
	nop	;@02C64
	call	@@4	;@02C65
	nop	;@02C68
	call	@@4	;@02C69
	nop	;@02C6C
	call	@@4	;@02C6D
	nop	;@02C70
	call	@@4	;@02C71
	nop	;@02C74
	call	@@4	;@02C75
	nop	;@02C78
	call	@@4	;@02C79
	nop	;@02C7C
	call	@@4	;@02C7D
	nop	;@02C80
	call	@@4	;@02C81
	nop	;@02C84
	call	@@4	;@02C85
	nop	;@02C88
	call	@@4	;@02C89
	nop	;@02C8C
	call	@@4	;@02C8D
	nop	;@02C90
	call	@@4	;@02C91
	nop	;@02C94
	call	@@4	;@02C95
	nop	;@02C98
	call	@@4	;@02C99
	nop	;@02C9C
	call	@@4	;@02C9D
	nop	;@02CA0
	call	@@4	;@02CA1
	nop	;@02CA4
	call	@@4	;@02CA5
	nop	;@02CA8
	call	@@4	;@02CA9
	nop	;@02CAC
	call	@@4	;@02CAD
	nop	;@02CB0
	call	@@4	;@02CB1
	nop	;@02CB4
	call	@@4	;@02CB5
	nop	;@02CB8
	call	@@4	;@02CB9
	nop	;@02CBC
	call	@@4	;@02CBD
	nop	;@02CC0
	call	@@4	;@02CC1
	nop	;@02CC4
	call	@@4	;@02CC5
	nop	;@02CC8
	call	@@4	;@02CC9
	nop	;@02CCC
	call	@@4	;@02CCD
	nop	;@02CD0
	call	@@4	;@02CD1
	nop	;@02CD4
	call	@@4	;@02CD5
	nop	;@02CD8
	call	@@4	;@02CD9
	nop	;@02CDC
	call	@@4	;@02CDD
	nop	;@02CE0
	call	@@4	;@02CE1
	nop	;@02CE4
	call	@@4	;@02CE5
	nop	;@02CE8
	call	@@4	;@02CE9
	nop	;@02CEC
	call	@@4	;@02CED
	nop	;@02CF0
	call	@@4	;@02CF1
	nop	;@02CF4
	call	@@4	;@02CF5
	nop	;@02CF8
	call	@@4	;@02CF9
	nop	;@02CFC
	call	@@4	;@02CFD
	nop	;@02D00
	call	@@4	;@02D01
	nop	;@02D04
	call	@@4	;@02D05
	nop	;@02D08
	call	@@4	;@02D09
	nop	;@02D0C
	call	@@4	;@02D0D
	nop	;@02D10
	call	@@4	;@02D11
	nop	;@02D14
	call	@@4	;@02D15
	nop	;@02D18
	call	@@4	;@02D19
	nop	;@02D1C
	call	@@4	;@02D1D
	nop	;@02D20
	call	@@4	;@02D21
	nop	;@02D24
	call	@@4	;@02D25
	nop	;@02D28
	call	@@4	;@02D29
	nop	;@02D2C
	call	@@4	;@02D2D
	nop	;@02D30
	call	@@4	;@02D31
	nop	;@02D34
	call	@@4	;@02D35
	nop	;@02D38
	call	@@4	;@02D39
	nop	;@02D3C
	call	@@4	;@02D3D
	nop	;@02D40
	call	@@4	;@02D41
	nop	;@02D44
	call	@@4	;@02D45
	nop	;@02D48
	call	@@4	;@02D49
	nop	;@02D4C
	call	@@4	;@02D4D
	nop	;@02D50
	call	@@4	;@02D51
	nop	;@02D54
	call	@@4	;@02D55
	nop	;@02D58
	call	@@4	;@02D59
	nop	;@02D5C
	call	@@4	;@02D5D
	nop	;@02D60
	call	@@4	;@02D61
	nop	;@02D64
	call	@@4	;@02D65
	nop	;@02D68
	call	@@4	;@02D69
	nop	;@02D6C
	call	@@4	;@02D6D
	nop	;@02D70
	call	@@4	;@02D71
	nop	;@02D74
	call	@@4	;@02D75
	nop	;@02D78
	call	@@4	;@02D79
	nop	;@02D7C
	call	@@4	;@02D7D
	nop	;@02D80
	call	@@4	;@02D81
	nop	;@02D84
	call	@@4	;@02D85
	nop	;@02D88
	call	@@4	;@02D89
	nop	;@02D8C
	call	@@4	;@02D8D
	nop	;@02D90
	call	@@4	;@02D91
	nop	;@02D94
	call	@@4	;@02D95
	nop	;@02D98
	call	@@4	;@02D99
	nop	;@02D9C
	call	@@4	;@02D9D
	nop	;@02DA0
	call	@@4	;@02DA1
	nop	;@02DA4
	call	@@4	;@02DA5
	nop	;@02DA8
	call	@@4	;@02DA9
	nop	;@02DAC
	call	@@4	;@02DAD
	nop	;@02DB0
	call	@@4	;@02DB1
	nop	;@02DB4
	call	@@4	;@02DB5
	nop	;@02DB8
	call	@@4	;@02DB9
	nop	;@02DBC
	call	@@4	;@02DBD
	nop	;@02DC0
	call	@@4	;@02DC1
	nop	;@02DC4
	call	@@4	;@02DC5
	nop	;@02DC8
	call	@@4	;@02DC9
	nop	;@02DCC
	call	@@4	;@02DCD
	nop	;@02DD0
	call	@@4	;@02DD1
	nop	;@02DD4
	call	@@4	;@02DD5
	nop	;@02DD8
	call	@@4	;@02DD9
	nop	;@02DDC
	call	@@4	;@02DDD
	nop	;@02DE0
	call	@@4	;@02DE1
	nop	;@02DE4
	call	@@4	;@02DE5
	nop	;@02DE8
	call	@@4	;@02DE9
	nop	;@02DEC
	call	@@4	;@02DED
	nop	;@02DF0
	call	@@4	;@02DF1
	nop	;@02DF4
	call	@@4	;@02DF5
	nop	;@02DF8
	call	@@4	;@02DF9
	nop	;@02DFC
	call	@@4	;@02DFD
	nop	;@02E00
	call	@@4	;@02E01
	nop	;@02E04
	call	@@4	;@02E05
	nop	;@02E08
	call	@@4	;@02E09
	nop	;@02E0C
	call	@@4	;@02E0D
	nop	;@02E10
	call	@@4	;@02E11
	nop	;@02E14
	call	@@4	;@02E15
	nop	;@02E18
	call	@@4	;@02E19
	nop	;@02E1C
	call	@@4	;@02E1D
	nop	;@02E20
	call	@@4	;@02E21
	nop	;@02E24
	call	@@4	;@02E25
	nop	;@02E28
	call	@@4	;@02E29
	nop	;@02E2C
	call	@@4	;@02E2D
	nop	;@02E30
	call	@@4	;@02E31
	nop	;@02E34
	call	@@4	;@02E35
	nop	;@02E38
	call	@@4	;@02E39
	nop	;@02E3C
	call	@@4	;@02E3D
	nop	;@02E40
	call	@@4	;@02E41
	nop	;@02E44
	call	@@4	;@02E45
	nop	;@02E48
	call	@@4	;@02E49
	nop	;@02E4C
	call	@@4	;@02E4D
	nop	;@02E50
	call	@@4	;@02E51
	nop	;@02E54
	call	@@4	;@02E55
	nop	;@02E58
	call	@@4	;@02E59
	nop	;@02E5C
	call	@@4	;@02E5D
	nop	;@02E60
	call	@@4	;@02E61
	nop	;@02E64
	call	@@4	;@02E65
	nop	;@02E68
	call	@@4	;@02E69
	nop	;@02E6C
	call	@@4	;@02E6D
	nop	;@02E70
	call	@@4	;@02E71
	nop	;@02E74
	call	@@4	;@02E75
	nop	;@02E78
	call	@@4	;@02E79
	nop	;@02E7C
	call	@@4	;@02E7D
	nop	;@02E80
	call	@@4	;@02E81
	nop	;@02E84
	call	@@4	;@02E85
	nop	;@02E88
	call	@@4	;@02E89
	nop	;@02E8C
	call	@@4	;@02E8D
	nop	;@02E90
	call	@@4	;@02E91
	nop	;@02E94
	call	@@4	;@02E95
	nop	;@02E98
	call	@@4	;@02E99
	nop	;@02E9C
	call	@@4	;@02E9D
	nop	;@02EA0
	call	@@4	;@02EA1
	nop	;@02EA4
	call	@@4	;@02EA5
	nop	;@02EA8
	call	@@4	;@02EA9
	nop	;@02EAC
	call	@@4	;@02EAD
	nop	;@02EB0
	call	@@4	;@02EB1
	nop	;@02EB4
	call	@@4	;@02EB5
	nop	;@02EB8
	call	@@4	;@02EB9
	nop	;@02EBC
	call	@@4	;@02EBD
	nop	;@02EC0
	call	@@4	;@02EC1
	nop	;@02EC4
	call	@@4	;@02EC5
	nop	;@02EC8
	call	@@4	;@02EC9
	nop	;@02ECC
	call	@@4	;@02ECD
	nop	;@02ED0
	call	@@4	;@02ED1
	nop	;@02ED4
	call	@@4	;@02ED5
	nop	;@02ED8
	call	@@4	;@02ED9
	nop	;@02EDC
	call	@@4	;@02EDD
	nop	;@02EE0
	call	@@4	;@02EE1
	nop	;@02EE4
	call	@@4	;@02EE5
	nop	;@02EE8
	call	@@4	;@02EE9
	nop	;@02EEC
	call	@@4	;@02EED
	nop	;@02EF0
	call	@@4	;@02EF1
	nop	;@02EF4
	call	@@4	;@02EF5
	nop	;@02EF8
	call	@@4	;@02EF9
	nop	;@02EFC
	call	@@4	;@02EFD
	nop	;@02F00
	call	@@4	;@02F01
	nop	;@02F04
	call	@@4	;@02F05
	nop	;@02F08
	call	@@4	;@02F09
	nop	;@02F0C
	call	@@4	;@02F0D
	nop	;@02F10
	call	@@4	;@02F11
	nop	;@02F14
	call	@@4	;@02F15
	nop	;@02F18
	call	@@4	;@02F19
	nop	;@02F1C
	call	@@4	;@02F1D
	nop	;@02F20
	call	@@4	;@02F21
	nop	;@02F24
	call	@@4	;@02F25
	nop	;@02F28
	call	@@4	;@02F29
	nop	;@02F2C
	call	@@4	;@02F2D
	nop	;@02F30
	call	@@4	;@02F31
	nop	;@02F34
	call	@@4	;@02F35
	nop	;@02F38
	call	@@4	;@02F39
	nop	;@02F3C
	call	@@4	;@02F3D
	nop	;@02F40
	call	@@4	;@02F41
	nop	;@02F44
	call	@@4	;@02F45
	nop	;@02F48
	call	@@4	;@02F49
	nop	;@02F4C
	call	@@4	;@02F4D
	nop	;@02F50
	call	@@4	;@02F51
	nop	;@02F54
	call	@@4	;@02F55
	nop	;@02F58
	call	@@4	;@02F59
	nop	;@02F5C
	call	@@4	;@02F5D
	nop	;@02F60
	call	@@4	;@02F61
	nop	;@02F64
	call	@@4	;@02F65
	nop	;@02F68
	call	@@4	;@02F69
	nop	;@02F6C
	call	@@4	;@02F6D
	nop	;@02F70
	call	@@4	;@02F71
	nop	;@02F74
	call	@@4	;@02F75
	nop	;@02F78
	call	@@4	;@02F79
	nop	;@02F7C
	call	@@4	;@02F7D
	nop	;@02F80
	call	@@4	;@02F81
	nop	;@02F84
	call	@@4	;@02F85
	nop	;@02F88
	call	@@4	;@02F89
	nop	;@02F8C
	call	@@4	;@02F8D
	nop	;@02F90
	call	@@4	;@02F91
	nop	;@02F94
	call	@@4	;@02F95
	nop	;@02F98
	call	@@4	;@02F99
	nop	;@02F9C
	call	@@4	;@02F9D
	nop	;@02FA0
	call	@@4	;@02FA1
	nop	;@02FA4
	call	@@4	;@02FA5
	nop	;@02FA8
	call	@@4	;@02FA9
	nop	;@02FAC
	call	@@4	;@02FAD
	nop	;@02FB0
	call	@@4	;@02FB1
	nop	;@02FB4
	call	@@4	;@02FB5
	nop	;@02FB8
	call	@@4	;@02FB9
	nop	;@02FBC
	call	@@4	;@02FBD
	nop	;@02FC0
	call	@@4	;@02FC1
	nop	;@02FC4
	call	@@4	;@02FC5
	nop	;@02FC8
	call	@@4	;@02FC9
	nop	;@02FCC
	call	@@4	;@02FCD
	nop	;@02FD0
	call	@@4	;@02FD1
	nop	;@02FD4
	call	@@4	;@02FD5
	nop	;@02FD8
	call	@@4	;@02FD9
	nop	;@02FDC
	call	@@4	;@02FDD
	nop	;@02FE0
	call	@@4	;@02FE1
	nop	;@02FE4
	call	@@4	;@02FE5
	nop	;@02FE8
	call	@@4	;@02FE9
	nop	;@02FEC
	call	@@4	;@02FED
	nop	;@02FF0
	call	@@4	;@02FF1
	nop	;@02FF4
	call	@@4	;@02FF5
	nop	;@02FF8
	call	@@4	;@02FF9
	nop	;@02FFC
	call	@@4	;@02FFD
	nop	;@03000
	call	@@4	;@03001
	nop	;@03004
	call	@@4	;@03005
	nop	;@03008
	call	@@4	;@03009
	nop	;@0300C
	call	@@4	;@0300D
	nop	;@03010
	call	@@4	;@03011
	nop	;@03014
	call	@@4	;@03015
	nop	;@03018
	call	@@4	;@03019
	nop	;@0301C
	call	@@4	;@0301D
	nop	;@03020
	call	@@4	;@03021
	nop	;@03024
	call	@@4	;@03025
	nop	;@03028
	call	@@4	;@03029
	nop	;@0302C
	call	@@4	;@0302D
	nop	;@03030
	call	@@4	;@03031
	nop	;@03034
	call	@@4	;@03035
	nop	;@03038
	call	@@4	;@03039
	nop	;@0303C
	call	@@4	;@0303D
@@4:	push	ax	;@03040
	push	bp	;@03041
	mov	bp, sp	;@03042
	xchg	word ptr [bp+RFL_AX], ax	;@03044
	xchg	word ptr [bp+RFL_BX], bx	;@03047
	sub	bx, offset REFLECTORS+4	;@0304A
	pop	bp	;@0304E
	push	es	;@0304F
	push	di	;@03050
	push	ax	;@03051
	mov	ax, seg DRV_DATA_START	;@03052
	mov	es, ax	;@03055
	cmp	word ptr es:[BASE_LINK_STATE], 0	;@03057
	je	@@5	;@0305D
	pop	ax	;@0305F
	pop	di	;@03060
	pop	es	;@03061
	push	bp	;@03062
	mov	bp, sp	;@03063
	xchg	word ptr [bp+RFL_AX], ax	;@03065
	pop	bp	;@03068
	pop	ax	;@03069
	pop	bx	;@0306A
	iret	;@0306B
@@5:	mov	es, word ptr es:[COMM_AREA_SEG]	;@0306C
	mov	al, 5	;@03071
	call	SELECT_PACKET	;@03073
	mov	word ptr es:[di+PK_REQUEST], 5	;@03076
	mov	word ptr es:[di+PK_FUNCTION], bx	;@0307C
	mov	word ptr es:[di+PK_BP], bp	;@03080
	pop	word ptr es:[di+PK_AX]	;@03084
	pop	word ptr es:[di+PK_DI]	;@03088
	pop	ax	;@0308C
	pop	bx	;@0308D
	pop	word ptr es:[di+PK_BX]	;@0308E
	push	bx	;@03092
	push	ax	;@03093
	mov	word ptr es:[di+PK_CX], cx	;@03094
	mov	word ptr es:[di+PK_DX], dx	;@03098
	mov	word ptr es:[di+PK_SI], si	;@0309C
	inc	byte ptr cs:DOS_CALL_STATE+13	;@030A0
	call	SEND_PACKET_WAIT	;@030A5
	dec	byte ptr cs:DOS_CALL_STATE+13	;@030A8
	push	word ptr es:[di+PK_AX]	;@030AD
	push	word ptr es:[di+PK_BX]	;@030B1
	push	word ptr es:[di+PK_CX]	;@030B5
	push	word ptr es:[di+PK_DX]	;@030B9
	push	word ptr es:[di+PK_SI]	;@030BD
	push	word ptr es:[di+PK_DI]	;@030C1
	clc	;@030C5
	cmp	word ptr es:[di+PK_FUNCTION], 0	;@030C6
	je	@@6	;@030CB
	stc	;@030CD
@@6:	pushf	;@030CE
	call	FREE_PACKET	;@030CF
	popf	;@030D2
	pop	di	;@030D3
	pop	si	;@030D4
	pop	dx	;@030D5
	pop	cx	;@030D6
	pop	bx	;@030D7
	pop	ax	;@030D8
	pop	es	;@030D9
	pushf	;@030DA
	push	bp	;@030DB
	mov	bp, sp	;@030DC
	xchg	word ptr [bp+RFL_AX+2], ax	; pushf added a word: the RFL_AX slot	;@030DE
	pop	bp	;@030E1
	popf	;@030E2
	pop	ax	;@030E3
	jae	@@7	;@030E4
	retf	;@030E6
@@7:	iret	;@030E7

; VECTOR_SAVE_AREA: the driver's copies of the two fixed disk parameter tables (16 bytes each at
; 30E8h and 30F8h, for INT 41h and 46h; VECTOR_HOOK_ONE, COPY_DISK_TABLE), then at +32 the segment
; of the vector table (0, never written).
VECTOR_SAVE_AREA	db	22h dup (0)	;@030E8
SAVED_VECTORS	dd	100h dup (0)	; 310Ah: a far pointer per interrupt vector the driver takes over (0 when not taken)

; VECTOR_SAVE_CLEAR, VECTOR_SAVE_ONE, VECTOR_RESTORE_ALL, VECTOR_HOOK_ONE, VECTOR_HOOK_ALL: the
; interrupt vectors the driver takes over: their save table at 310Ah cleared, one vector saved,
; all given back, one hooked (41h, 46h: the hard disk tables), all hooked again.
VECTOR_SAVE_CLEAR:	push	es	;@0350A
	push	cx	;@0350B
	push	ax	;@0350C
	push	di	;@0350D
	mov	ax, cs	;@0350E
	mov	es, ax	;@03510
	mov	di, offset SAVED_VECTORS	;@03512
	mov	cx, 200h	;@03515
	cld	;@03518
	xor	ax, ax	;@03519
	rep stosw	;@0351B
	pop	di	;@0351D
	pop	ax	;@0351E
	pop	cx	;@0351F
	pop	es	;@03520
	ret	;@03521
; VECTOR_SAVE_ONE: the real mode vector AL saved in SAVED_VECTORS, unless a copy is already held
; there.
VECTOR_SAVE_ONE:	push	es	;@03522
	push	ax	;@03523
	push	bx	;@03524
	push	si	;@03525
	xor	ah, ah	;@03526
	mov	si, ax	;@03528
	shl	si, 1	;@0352A
	shl	si, 1	;@0352C
	mov	bx, word ptr cs:[si+SAVED_VECTORS]	;@0352E
	or	bx, word ptr cs:[si+SAVED_VECTORS+2]	;@03533
	jne	@@1	;@03538
	mov	es, word ptr cs:VECTOR_SAVE_AREA+32	;@0353A
	mov	ax, word ptr es:[si]	;@0353F
	mov	word ptr cs:[si+SAVED_VECTORS], ax	;@03542
	mov	ax, word ptr es:[si+FP_SEG]	;@03547
	mov	word ptr cs:[si+SAVED_VECTORS+2], ax	;@0354B
@@1:	pop	si	;@03550
	pop	bx	;@03551
	pop	ax	;@03552
	pop	es	;@03553
	ret	;@03554
; VECTOR_RESTORE_ALL: every saved vector given back. The copies stay in SAVED_VECTORS (unlike
; VECTOR_RESTORE_ONE), so VECTOR_HOOK_ALL can hook the same vectors again.
VECTOR_RESTORE_ALL:	push	ds	;@03555
	push	ax	;@03556
	push	bx	;@03557
	push	cx	;@03558
	push	dx	;@03559
	push	si	;@0355A
	push	es	;@0355B
	pushf	;@0355C
	cli	;@0355D
	mov	ax, cs	;@0355E
	mov	ds, ax	;@03560
	mov	es, word ptr cs:VECTOR_SAVE_AREA+32	;@03562
	xor	al, al	;@03567
	xor	bx, bx	;@03569
@@1:	mov	dx, word ptr cs:[bx+SAVED_VECTORS]	;@0356B
	mov	cx, word ptr cs:[bx+SAVED_VECTORS+2]	;@03570
	mov	si, cx	;@03575
	or	si, dx	;@03577
	je	@@2	;@03579
	mov	word ptr es:[bx], dx	;@0357B
	mov	word ptr es:[bx+FP_SEG], cx	;@0357E
@@2:	inc	al	;@03582
	add	bx, 4	;@03584
	cmp	al, 0	;@03587
	jne	@@1	;@03589
	popf	;@0358B
	pop	es	;@0358C
	pop	si	;@0358D
	pop	dx	;@0358E
	pop	cx	;@0358F
	pop	bx	;@03590
	pop	ax	;@03591
	pop	ds	;@03592
	ret	;@03593
; VECTOR_RESTORE_ONE: the real mode vector AL given back its saved value (SAVED_VECTORS), if one
; was saved, and the saved copy cleared.
VECTOR_RESTORE_ONE	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ds	;@03594
	push	ax	;@03595
	push	bx	;@03596
	push	dx	;@03597
	push	si	;@03598
	mov	bx, cs	;@03599
	mov	ds, bx	;@0359B
	xor	bx, bx	;@0359D
	mov	bl, al	;@0359F
	shl	bx, 1	;@035A1
	shl	bx, 1	;@035A3
	mov	dx, word ptr cs:[bx+SAVED_VECTORS]	;@035A5
	mov	cx, word ptr cs:[bx+SAVED_VECTORS+2]	;@035AA
	mov	si, dx	;@035AF
	or	si, cx	;@035B1
	je	@@3	;@035B3
	mov	word ptr ds:[bx+SAVED_VECTORS], 0	;@035B5
	mov	word ptr ds:[bx+SAVED_VECTORS+2], 0	;@035BB
	mov	ds, word ptr cs:VECTOR_SAVE_AREA+32	;@035C1
	pushf	;@035C6
	cli	;@035C7
	mov	word ptr [bx], dx	;@035C8
	mov	word ptr [bx+FP_SEG], cx	;@035CA
	popf	;@035CD
@@3:	pop	si	;@035CE
	pop	dx	;@035CF
	pop	bx	;@035D0
	pop	ax	;@035D1
	pop	ds	;@035D2
	ret	;@035D3
; VECTOR_HOOK_ONE: the vector AL pointed at the driver's reflector for it (REFLECTORS+4n, 2C40h+4n). The fixed
; disk table vectors 41h and 46h are pointed instead at the driver's copies of the tables (30E8h,
; 30F8h, which COPY_DISK_TABLE fills). BX is destroyed.
VECTOR_HOOK_ONE:	push	ds	;@035D4
	push	ax	;@035D5
	push	dx	;@035D6
	push	cs	;@035D7
	pop	ds	;@035D8
	pushf	;@035D9
	cli	;@035DA
	cmp	al, 41h	;@035DB
	jne	@@1	;@035DD
	xor	dx, dx	;@035DF
	mov	ds, dx	;@035E1
	mov	dx, offset VECTOR_SAVE_AREA	;@035E3
	mov	word ptr ds:[IVT_INT41_OFFSET], dx	;@035E6
	mov	word ptr ds:[IVT_INT41_SEGMENT], cs	;@035EA
	jmp	@@3	;@035EE
@@1:	cmp	al, 46h	;@035F1
	jne	@@2	;@035F3
	xor	dx, dx	;@035F5
	mov	ds, dx	;@035F7
	mov	dx, offset VECTOR_SAVE_AREA+10h	;@035F9
	mov	word ptr ds:[IVT_INT46_OFFSET], dx	;@035FC
	mov	word ptr ds:[IVT_INT46_SEGMENT], cs	;@03600
	jmp	@@3	;@03604
@@2:	mov	dl, al	;@03607
	xor	dh, dh	;@03609
	shl	dx, 1	;@0360B
	shl	dx, 1	;@0360D
	mov	bx, dx	;@0360F
	add	dx, offset REFLECTORS	;@03611
	mov	ds, word ptr cs:VECTOR_SAVE_AREA+32	;@03615
	mov	word ptr [bx], dx	;@0361A
	mov	word ptr [bx+FP_SEG], cs	;@0361C
@@3:	popf	;@0361F
	pop	dx	;@03620
	pop	ax	;@03621
	pop	ds	;@03622
	ret	;@03623
; VECTOR_HOOK_ALL: every vector that has a copy in SAVED_VECTORS hooked again (VECTOR_SAVE_ONE
; keeps the copy already there; VECTOR_HOOK_ONE).
VECTOR_HOOK_ALL:	push	es	;@03624
	push	ds	;@03625
	push	ax	;@03626
	push	bx	;@03627
	push	cx	;@03628
	push	si	;@03629
	pushf	;@0362A
	cli	;@0362B
	mov	ax, cs	;@0362C
	mov	ds, ax	;@0362E
	xor	al, al	;@03630
	mov	si, offset SAVED_VECTORS	;@03632
@@1:	mov	cx, word ptr [si]	;@03635
	or	cx, word ptr [si+FP_SEG]	;@03637
	je	@@2	;@0363A
	call	VECTOR_SAVE_ONE	;@0363C
	call	VECTOR_HOOK_ONE	;@0363F
@@2:	inc	al	;@03642
	add	si, 4	;@03644
	cmp	al, 0	;@03647
	jne	@@1	;@03649
	popf	;@0364B
	pop	si	;@0364C
	pop	cx	;@0364D
	pop	bx	;@0364E
	pop	ax	;@0364F
	pop	ds	;@03650
	pop	es	;@03651
	ret	;@03652
; REQUEST_0B: the driver's handler for kernel request 0Bh (from REQUEST_TABLE).
REQUEST_0B	equ	$
	mov	bx, word ptr es:[di+PK_FUNCTION]	;@03653
	mov	ax, word ptr cs:[bx+SAVED_VECTORS]	;@03657
	or	ax, word ptr cs:[bx+SAVED_VECTORS+2]	;@0365C
	je	@@3	;@03661
	pushf	;@03663
	call	dword ptr cs:[bx+SAVED_VECTORS]	;@03664
	jmp	@@4	;@03669
@@3:	xor	ax, ax	;@0366C
	mov	es, ax	;@0366E
	pushf	;@03670
	call	dword ptr es:[bx]	;@03671
@@4:	ret	;@03674
	db	0Bh dup (0)	;@03675

; QUERY_DESQVIEW: AX = DESQview's version (INT 21h AX=2B01h, CX:DX "DESQ"), 0 without it; ZF set
; with AX 0, clear otherwise (SVC_EXEC tests the flag at 023B7).
QUERY_DESQVIEW:	mov	cx, 4445h	;@03680
	mov	dx, 5351h	;@03683
	mov	ax, 2B01h	;@03686
	int	21h	;@03689
	cmp	al, 0FFh	;@0368B
	je	@@1	;@0368D
	mov	ax, bx	;@0368F
	ret	;@03691
@@1:	xor	ax, ax	;@03692
	ret	;@03694

; VIDEO_BUFFER: ES:DI = the text video buffer (B000h or B800h, or the shadow buffer a
; multitasker gives through INT 10h AH=FEh).
VIDEO_BUFFER:	mov	bl, 1	;@03695
	mov	ax, 1111h	;@03697
	int	15h	;@0369A
	int	11h	;@0369C
	mov	bx, 0B000h	;@0369E
	and	al, 30h	;@036A1
	cmp	al, 30h	;@036A3
	je	@@1	;@036A5
	mov	bx, 0B800h	;@036A7
@@1:	mov	es, bx	;@036AA
	xor	di, di	;@036AC
	mov	ah, 0FEh	;@036AE
	int	10h	;@036B0
	ret	;@036B2

; DOS_CALL_STATE: the driver's call state: +13 the depth of reflected interrupts (counted, never
; read); +15 SS:SP over REQUEST_20 function 2's DOS 4Ch; +19 the DTA SAVE_DTA keeps; +23 the packet
; being served (ES, DI; WAIT_FOR_KERNEL, for the INT 23h handler); +27 set during DOS_CALL_TRACKED;
; +28 its saved SS:SP.
DOS_CALL_STATE	db	20h dup (0)	;@036B3
; REQUEST_TABLE: the driver's handler for each kind of request from the kernel (packet word 6),
; 48h of them, called by WAIT_FOR_KERNEL (cs:[bx+REQUEST_TABLE]), which takes only kinds below 2Bh; the
; entries from 2Bh on are request 4's functions 0 to 1Ch, called by REQUEST_04 (entry 2Bh plus the
; function).
REQUEST_TABLE	dw	offset UNKNOWN_KERNEL_REQUEST	; 00h	;@036D3
	dw	offset REQUEST_01_ANSWER	; 01h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 02h
	dw	offset REQUEST_03_RETURN	; 03h
	dw	offset REQUEST_04	; 04h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 05h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 06h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 07h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 08h
	dw	offset REQUEST_09	; 09h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 0Ah
	dw	offset REQUEST_0B	; 0Bh
	dw	offset UNKNOWN_KERNEL_REQUEST	; 0Ch
	dw	offset PACKET_REAL_INTERRUPT	; 0Dh
	dw	offset REQUEST_0E	; 0Eh
	dw	offset PORT_IO_PACKET_SERVICE	; 0Fh
	dw	offset REQUEST_10	; 10h
	dw	offset REQUEST_11	; 11h
	dw	offset REQUEST_12	; 12h
	dw	offset REQUEST_13	; 13h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 14h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 15h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 16h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 17h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 18h
	dw	offset SLOT_REQUEST_HANDLER	; 19h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 1Ah
	dw	offset UNKNOWN_KERNEL_REQUEST	; 1Bh
	dw	offset UNKNOWN_KERNEL_REQUEST	; 1Ch
	dw	offset UNKNOWN_KERNEL_REQUEST	; 1Dh
	dw	offset REQUEST_1E	; 1Eh
	dw	offset VECTORS_HOOK_OR_RESTORE	; 1Fh
	dw	offset REQUEST_20	; 20h
	dw	offset REQUEST_21	; 21h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 22h
	dw	offset REQUEST_23	; 23h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 24h
	dw	offset REQUEST_25	; 25h
	dw	offset REQUEST_26	; 26h
	dw	offset UNKNOWN_KERNEL_REQUEST	; 27h
	dw	offset REQUEST_28	; 28h
	dw	offset REQUEST_29	; 29h
	dw	offset REQUEST_2A	; 2Ah
	dw	offset MARK_PACKET_UNSUPPORTED	; 2Bh
	dw	offset REQUEST_2C	; 2Ch
	dw	offset REQUEST_2D	; 2Dh
	dw	offset REQUEST_2E	; 2Eh
	dw	offset REQUEST_2F	; 2Fh
	dw	offset REQUEST_30	; 30h
	dw	offset REQUEST_31	; 31h
	dw	offset REQUEST_32	; 32h
	dw	offset REQUEST_33	; 33h
	dw	offset REQUEST_34	; 34h
	dw	offset REQUEST_35	; 35h
	dw	offset REQUEST_36	; 36h
	dw	offset REQUEST_37	; 37h
	dw	offset REQUEST_38	; 38h
	dw	offset REQUEST_39	; 39h
	dw	offset REQUEST_3A	; 3Ah
	dw	offset REQUEST_3B	; 3Bh
	dw	offset REQUEST_3C	; 3Ch
	dw	offset REQUEST_3D	; 3Dh
	dw	offset REQUEST_3E	; 3Eh
	dw	offset REQUEST_3F	; 3Fh
	dw	offset REQUEST_40	; 40h
	dw	offset REQUEST_41	; 41h
	dw	offset REQUEST_42	; 42h
	dw	offset REQUEST_43	; 43h
	dw	offset REQUEST_44	; 44h
	dw	offset MARK_PACKET_UNSUPPORTED	; 45h
	dw	offset MARK_PACKET_UNSUPPORTED	; 46h
	dw	offset REQUEST_47	; 47h

WFB_KIND	equ	-2	; AL at entry: the kind of wait (every kind ends on an answer; 2 also ends after one request has been served)
; WAIT_FOR_KERNEL: the kernel's packets taken from COMM_REQUEST_QUEUE (UNQUEUE_PACKET; an empty
; queue is fatal, trace 54h) until the answer to one of the driver's own packets comes (flag 2:
; freed unless flag 4 keeps it; AX 1, AH 0). A request (flag 1) is served on the way (the
; CLIENT_CALLBACK first when it is on, which takes the request by returning AX nonzero; else
; REQUEST_TABLE; requests from 2Bh on are fatal, trace 19h), marked answered and queued back
; (QUEUE_PACKET). With AL 2 the wait also ends after one request has been served (AH 1). A packet
; with neither flag is traced (23h). DOS_CALL_STATE+23 keeps the packet being served. A probable
; bug in the callback call (037F9): DX, never set here, is pushed as a far pointer's offset where
; the BX computed at 037E9 was surely meant. (It was named WAIT_FOR_BASE.)
WAIT_FOR_KERNEL:	push	ds	;@03763
	push	bp	;@03764
	mov	bp, sp	;@03765
	sub	sp, 2	;@03767
	mov	byte ptr [bp+WFB_KIND], al	;@0376A
	mov	ax, seg DRV_DATA_START	;@0376D
	mov	ds, ax	;@03770
@@1:	call	@@8	;@03772
	jae	@@2	;@03775
	mov	ah, 0	;@03777
	jmp	short @@3	;@03779
@@2:	cmp	ax, 0	;@0377B
	je	@@1	;@0377E
	cmp	byte ptr [bp+WFB_KIND], 2	;@03780
	jne	@@1	;@03784
	mov	ah, 1	;@03786
@@3:	mov	sp, bp	;@03788
	pop	bp	;@0378A
	pop	ds	;@0378B
	ret	;@0378C
@@4:	push	ax	;@0378D
	push	bx	;@0378E
	push	cx	;@0378F
	push	dx	;@03790
	push	bp	;@03791
	push	si	;@03792
	push	di	;@03793
	push	es	;@03794
	push	ds	;@03795
	push	word ptr cs:DOS_CALL_STATE+23	;@03796
	push	word ptr cs:DOS_CALL_STATE+25	;@0379B
	mov	word ptr cs:DOS_CALL_STATE+23, es	;@037A0
	mov	word ptr cs:DOS_CALL_STATE+25, di	;@037A5
	mov	bx, word ptr es:[di+PK_REQUEST]	;@037AA
	shl	bx, 1	;@037AE
	cmp	bx, 56h	;@037B0
	jb	@@5	;@037B3
	shr	bx, 1	;@037B5
	push	bx	;@037B7
	sub	sp, 4	;@037B8
	push	bp	;@037BB
	mov	bp, sp	;@037BC
	mov	word ptr [bp+TM_ARG_BYTES], 2	;@037BE
	mov	word ptr [bp+TM_NUMBER], 19h	;@037C3
	pop	bp	;@037C8
	call	far ptr TRACE_MESSAGE	;@037C9
	add	sp, 6	;@037CE
	mov	al, 1	;@037D1
	mov	ah, 4Ch	;@037D3
	int	21h	;@037D5
@@5:	xor	ah, ah	;@037D7
	mov	al, byte ptr ds:[CLIENT_CALLBACK_ON]	;@037D9
	cmp	ax, 0	;@037DC
	je	@@6	;@037DF
	push	bx	;@037E1
	mov	al, byte ptr es:[di+PK_BUFFER_2]	;@037E2
	call	PACKET_DATA	;@037E6
	mov	bx, si	;@037E9
	mov	al, byte ptr es:[di+PK_BUFFER]	;@037EB
	call	PACKET_DATA	;@037EF
	mov	ax, si	;@037F2
	push	es	;@037F4
	push	di	;@037F5
	push	es	;@037F6
	push	ax	;@037F7
	push	es	;@037F8
	push	dx	;@037F9
	call	dword ptr ds:[CLIENT_CALLBACK]	;@037FA
	add	sp, 0Ch	;@037FE
	pop	bx	;@03801
@@6:	cmp	ax, 0	;@03802
	jne	@@7	;@03805
	call	word ptr cs:[bx+REQUEST_TABLE]	;@03807
@@7:	pop	word ptr cs:DOS_CALL_STATE+25	;@0380C
	pop	word ptr cs:DOS_CALL_STATE+23	;@03811
	pop	ds	;@03816
	pop	es	;@03817
	pop	di	;@03818
	pop	si	;@03819
	pop	bp	;@0381A
	pop	dx	;@0381B
	pop	cx	;@0381C
	pop	bx	;@0381D
	pop	ax	;@0381E
	ret	;@0381F
@@8:	push	di	;@03820
	call	UNQUEUE_PACKET	;@03821
	jae	@@9	;@03824
	sub	sp, 4	;@03826
	push	bp	;@03829
	mov	bp, sp	;@0382A
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@0382C
	mov	word ptr [bp+TM_NUMBER], 54h	;@03831
	pop	bp	;@03836
	call	far ptr TRACE_MESSAGE	;@03837
	add	sp, 4	;@0383C
	mov	al, 1	;@0383F
	mov	ah, 4Ch	;@03841
	int	21h	;@03843
@@9:	mov	al, byte ptr es:[di+PK_FLAGS]	;@03845
	test	al, 2	;@03849
	je	@@11	;@0384B
	test	al, 4	;@0384D
	jne	@@10	;@0384F
	call	FREE_PACKET	;@03851
@@10:	mov	ax, 1	;@03854
	jmp	@@13	;@03857
@@11:	test	al, 1	;@0385A
	je	@@12	;@0385C
	call	@@4	;@0385E
	or	byte ptr es:[di+PK_FLAGS], 2	;@03861
	call	QUEUE_PACKET	;@03866
	mov	ax, 1	;@03869
	jmp	@@14	;@0386C
@@12:	sub	sp, 4	;@0386F
	push	bp	;@03872
	mov	bp, sp	;@03873
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@03875
	mov	word ptr [bp+TM_NUMBER], 23h	;@0387A
	pop	bp	;@0387F
	call	far ptr TRACE_MESSAGE	;@03880
	add	sp, 4	;@03885
	call	UNEXPECTED_PACKET_HOOK	;@03888
	jmp	@@14	;@0388B
@@13:	stc	;@0388E
	jmp	short @@15	;@0388F
@@14:	clc	;@03891
@@15:	pop	di	;@03892
	ret	;@03893
; UNKNOWN_KERNEL_REQUEST: the driver's handler for a kernel request the driver does not support: traced (19h) with its number, the program then ended.
UNKNOWN_KERNEL_REQUEST	equ	$
	shr	bx, 1	;@03894
	push	bx	;@03896
	sub	sp, 4	;@03897
	push	bp	;@0389A
	mov	bp, sp	;@0389B
	mov	word ptr [bp+TM_ARG_BYTES], 2	;@0389D
	mov	word ptr [bp+TM_NUMBER], 19h	;@038A2
	pop	bp	;@038A7
	call	far ptr TRACE_MESSAGE	;@038A8
	add	sp, 6	;@038AD
	mov	word ptr es:[di+PK_REQUEST], 3	;@038B0
	ret	;@038B6
; REQUEST_03_RETURN: the driver's handler for kernel request 3, which needs nothing done.
REQUEST_03_RETURN	equ	$
	ret	;@038B7
; REQUEST_01_ANSWER: the driver's handler for kernel request 1: the packet answered as request 3
; (PK_REQUEST).
REQUEST_01_ANSWER	equ	$
	mov	word ptr es:[di+PK_REQUEST], 3	;@038B8
	ret	;@038BE
; REQUEST_20: the driver's handler for kernel request 20h (from REQUEST_TABLE).
REQUEST_20	equ	$
	mov	ax, word ptr es:[di+PK_FUNCTION]	;@038BF
	cmp	al, 1	;@038C3
	jne	@@16	;@038C5
	call	@@19	;@038C7
	jmp	@@18	;@038CA
@@16:	cmp	al, 2	;@038CD
	jne	@@17	;@038CF
	call	@@22	;@038D1
	jmp	@@18	;@038D4
@@17:	shr	bx, 1	;@038D7
	push	bx	;@038D9
	sub	sp, 4	;@038DA
	push	bp	;@038DD
	mov	bp, sp	;@038DE
	mov	word ptr [bp+TM_ARG_BYTES], 2	;@038E0
	mov	word ptr [bp+TM_NUMBER], 18h	;@038E5
	pop	bp	;@038EA
	call	far ptr TRACE_MESSAGE	;@038EB
	add	sp, 6	;@038F0
	mov	al, 1	;@038F3
	mov	ah, 4Ch	;@038F5
	int	21h	;@038F7
@@18:	ret	;@038F9
@@19:	mov	cx, word ptr es:[di+PK_AX]	;@038FA
	mov	bx, 10h	;@038FE
	mov	ah, 48h	;@03901
	call	dword ptr cs:CTRL_C_STATE+8	;@03903
	jae	@@20	;@03908
	mov	word ptr es:[di+PK_AX], 0	;@0390A
	ret	;@03910
@@20:	mov	word ptr es:[di+PK_AX], ax	;@03911
	mov	dx, ax	;@03915
	mov	ah, 55h	;@03917
	int	21h	;@03919
	cmp	cx, 0	;@0391B
	je	@@21	;@0391E
	mov	bx, dx	;@03920
	mov	ah, 50h	;@03922
	int	21h	;@03924
@@21:	ret	;@03926
@@22:	mov	bx, word ptr es:[di+PK_AX]	;@03927
	call	CLOSE_OWNER_SLOTS	;@0392B
	mov	ds, bx	;@0392E
	mov	ah, 50h	;@03930
	int	21h	;@03932
	mov	ds, word ptr es:[di+PK_AX]	;@03934
	mov	word ptr ds:[PSP_TERMINATE_OFF], offset PROCESS_ENDED	;@03938
	mov	word ptr ds:[PSP_TERMINATE_SEG], cs	;@0393E
	dec	bx	;@03942
	mov	es, bx	;@03943
	inc	bx	;@03945
	cmp	bx, word ptr es:[MCB_OWNER]	;@03946
	jne	@@23	;@0394B
	xor	bx, bx	;@0394D
@@23:	push	bx	;@0394F
	mov	word ptr cs:DOS_CALL_STATE+15, ss	;@03950
	mov	word ptr cs:DOS_CALL_STATE+17, sp	;@03955
	sub	sp, 50h	;@0395A
	mov	es, word ptr ds:[PSP_PARENT_PSP]	;@0395D
	mov	word ptr es:[PSP_STACK+2], ss	;@03961
	mov	word ptr es:[PSP_STACK], sp	;@03966
	mov	ah, 4Ch	;@0396B
	call	DOS_CALL_TRACKED	;@0396D
; DOS comes back here from the ended program's AH=4Ch (its PSP's terminate address, set above).
PROCESS_ENDED	label	near
	mov	ss, word ptr cs:DOS_CALL_STATE+15	;@03970
	mov	sp, word ptr cs:DOS_CALL_STATE+17	;@03975
	pop	bx	;@0397A
	cmp	bx, 0	;@0397B
	je	@@24	;@0397E
	mov	es, bx	;@03980
	mov	ah, 49h	;@03982
	call	DOS_CALL_TRACKED	;@03984
@@24:	ret	;@03987
; REQUEST_09: the driver's handler for kernel request 09h (from REQUEST_TABLE).
REQUEST_09	equ	$
	xor	ax, ax	;@03988
	mov	ds, ax	;@0398A
	mov	bx, word ptr es:[di+PK_FUNCTION]	;@0398C
	mov	ax, word ptr [bx]	;@03990
	mov	word ptr cs:FAR_CALL_STUB+1, ax	;@03992
	mov	ax, word ptr [bx+FP_SEG]	;@03996
	mov	word ptr cs:FAR_CALL_STUB+3, ax	;@03999
	jmp	FAR_CALL_STUB	;@0399D

; FAR_CALL_STUB: REQUEST_09's far call, patched with the real mode vector at 0:PK_FUNCTION. Unlike
; REQUEST_0B it pushes no flags; the kernel never sends request 9. The request handlers follow it.
FAR_CALL_STUB:	call	far ptr PATCHED_FAR_TARGET	;@039A0
	ret	;@039A5
; REQUEST_10: the driver's handler for kernel request 10h (from REQUEST_TABLE).
REQUEST_10	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]	;@039A6
	call	PACKET_DATA	;@039AA
	push	si	;@039AD
	mov	ax, word ptr es:[di+PK_AX]	;@039AE
	mov	bx, word ptr es:[di+PK_BX]	;@039B2
	call	LINEAR_TO_SEGMENTED	;@039B6
	mov	ds, ax	;@039B9
	mov	si, bx	;@039BB
	mov	cx, word ptr es:[di+PK_CX]	;@039BD
	pop	di	;@039C1
	push	cx	;@039C2
	and	cx, 1	;@039C3
	cld	;@039C6
	rep movsb	;@039C7
	pop	cx	;@039C9
	shr	cx, 1	;@039CA
	rep movsw	;@039CC
	ret	;@039CE
; REQUEST_11: the driver's handler for kernel request 11h (from REQUEST_TABLE).
REQUEST_11	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]	;@039CF
	call	PACKET_DATA	;@039D3
	mov	ax, word ptr es:[di+PK_AX]	;@039D6
	mov	bx, word ptr es:[di+PK_BX]	;@039DA
	call	LINEAR_TO_SEGMENTED	;@039DE
	mov	cx, word ptr es:[di+PK_CX]	;@039E1
	push	es	;@039E5
	pop	ds	;@039E6
	mov	es, ax	;@039E7
	mov	di, bx	;@039E9
	push	cx	;@039EB
	and	cx, 1	;@039EC
	cld	;@039EF
	rep movsb	;@039F0
	pop	cx	;@039F2
	shr	cx, 1	;@039F3
	rep movsw	;@039F5
	ret	;@039F7
; PORT_IO_PACKET_SERVICE: Packet service for port and interrupt flag access. Packet word 0Ah BH
; picks the action: 0 reads port DX into word 0Ch, 1 writes word 0Ch to port DX (BL 0 for a
; byte, else a word), 2 returns IF and disables interrupts, 3 enables them.
PORT_IO_PACKET_SERVICE	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	bx, word ptr es:[di+PK_AX]	;@039F8
	cmp	bh, 2	;@039FC
	jne	@@1	;@039FF
	pushf	;@03A01
	pop	ax	;@03A02
	and	ax, 200h	;@03A03
	mov	word ptr es:[di+PK_AX], ax	;@03A06
	cli	;@03A0A
	jmp	short @@7	;@03A0B
	db	90h, 0EBh, 0Ah, 90h	; nop, then a jump (not reached) to 3A1Ah	;@03A0D
@@1:	cmp	bh, 3	;@03A11
	jne	@@2	;@03A14
	sti	;@03A16
	jmp	@@7	;@03A17
@@2:	mov	ax, word ptr es:[di+PK_BX]	;@03A1A
	mov	dx, word ptr es:[di+PK_DX]	;@03A1E
	cmp	bh, 0	;@03A22
	jne	@@5	;@03A25
	cmp	bl, 0	;@03A27
	jne	@@3	;@03A2A
	in	al, dx	;@03A2C
	jmp	@@4	;@03A2D
@@3:	in	ax, dx	;@03A30
@@4:	mov	word ptr es:[di+PK_BX], ax	;@03A31
	jmp	short @@7	;@03A35
@@5:	cmp	bl, 0	;@03A37
	jne	@@6	;@03A3A
	out	dx, al	;@03A3C
	jmp	@@7	;@03A3D
@@6:	out	dx, ax	;@03A40
@@7:	ret	;@03A41
; PACKET_LINEAR_PTRS: DS:SI = the packet's linear source address (PK_AX:PK_BX) and ES:DI = its
; destination (PK_CX:PK_DX), as real mode pointers (LINEAR_TO_SEGMENTED).
PACKET_LINEAR_PTRS	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ax	;@03A42
	push	bx	;@03A43
	push	cx	;@03A44
	push	dx	;@03A45
	mov	ax, word ptr es:[di+PK_AX]	;@03A46
	mov	bx, word ptr es:[di+PK_BX]	;@03A4A
	call	LINEAR_TO_SEGMENTED	;@03A4E
	push	ax	;@03A51
	push	bx	;@03A52
	mov	ax, word ptr es:[di+PK_CX]	;@03A53
	mov	bx, word ptr es:[di+PK_DX]	;@03A57
	call	LINEAR_TO_SEGMENTED	;@03A5B
	mov	es, ax	;@03A5E
	mov	di, bx	;@03A60
	pop	si	;@03A62
	pop	ds	;@03A63
	pop	dx	;@03A64
	pop	cx	;@03A65
	pop	bx	;@03A66
	pop	ax	;@03A67
	ret	;@03A68
; PACKET_LINEAR_PTRS_HIGH: the same pointers with as much of each address as fits (up to FFF0h
; and its low nibble) in the offset, for the copies REQUEST_13 runs downwards.
PACKET_LINEAR_PTRS_HIGH	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ax	;@03A69
	push	bx	;@03A6A
	push	cx	;@03A6B
	push	dx	;@03A6C
	xor	ax, ax	;@03A6D
	mov	bx, 0FFF0h	;@03A6F
	push	ax	;@03A72
	push	bx	;@03A73
	mov	ax, word ptr es:[di+PK_AX]	;@03A74
	mov	bx, word ptr es:[di+PK_BX]	;@03A78
	pop	dx	;@03A7C
	pop	cx	;@03A7D
	cmp	cx, ax	;@03A7E
	jne	@@8	;@03A80
	cmp	dx, bx	;@03A82
	jae	@@9	;@03A84
	mov	bx, dx	;@03A86
	jmp	short @@9	;@03A88
@@8:	ja	@@9	;@03A8A
	mov	ax, cx	;@03A8C
	mov	bx, dx	;@03A8E
@@9:	mov	dx, bx	;@03A90
	push	dx	;@03A92
	mov	ax, word ptr es:[di+PK_AX]	;@03A93
	mov	bx, word ptr es:[di+PK_BX]	;@03A97
	sub	bx, dx	;@03A9B
	sbb	ax, 0	;@03A9D
	push	cx	;@03AA0
	mov	cl, 4	;@03AA1
	call	SHR_32_B	;@03AA3
	pop	cx	;@03AA6
	mov	ax, word ptr es:[di+PK_BX]	;@03AA7
	and	ax, 0Fh	;@03AAB
	pop	dx	;@03AAE
	or	ax, dx	;@03AAF
	push	ax	;@03AB1
	push	bx	;@03AB2
	xor	ax, ax	;@03AB3
	mov	bx, 0FFF0h	;@03AB5
	push	ax	;@03AB8
	push	bx	;@03AB9
	mov	ax, word ptr es:[di+PK_CX]	;@03ABA
	mov	bx, word ptr es:[di+PK_DX]	;@03ABE
	pop	dx	;@03AC2
	pop	cx	;@03AC3
	cmp	cx, ax	;@03AC4
	jne	@@10	;@03AC6
	cmp	dx, bx	;@03AC8
	jae	@@11	;@03ACA
	mov	bx, dx	;@03ACC
	jmp	short @@11	;@03ACE
@@10:	ja	@@11	;@03AD0
	mov	ax, cx	;@03AD2
	mov	bx, dx	;@03AD4
@@11:	mov	dx, bx	;@03AD6
	push	dx	;@03AD8
	mov	ax, word ptr es:[di+PK_CX]	;@03AD9
	mov	bx, word ptr es:[di+PK_DX]	;@03ADD
	sub	bx, dx	;@03AE1
	sbb	ax, 0	;@03AE3
	push	cx	;@03AE6
	mov	cl, 4	;@03AE7
	call	SHR_32_B	;@03AE9
	pop	cx	;@03AEC
	mov	ax, word ptr es:[di+PK_DX]	;@03AED
	and	ax, 0Fh	;@03AF1
	pop	dx	;@03AF4
	or	ax, dx	;@03AF5
	mov	es, bx	;@03AF7
	mov	di, ax	;@03AF9
	pop	ds	;@03AFB
	pop	si	;@03AFC
	pop	dx	;@03AFD
	pop	cx	;@03AFE
	pop	bx	;@03AFF
	pop	ax	;@03B00
	ret	;@03B01
; REQUEST_13: the driver's handler for kernel request 13h (from REQUEST_TABLE).
REQUEST_13	equ	$
	mov	ax, word ptr es:[di+PK_FUNCTION]	;@03B02
	cmp	al, 0	;@03B06
	jne	@@14	;@03B08
	mov	ax, word ptr es:[di+PK_CX]	;@03B0A
	mov	bx, word ptr es:[di+PK_DX]	;@03B0E
	push	ax	;@03B12
	push	bx	;@03B13
	mov	ax, word ptr es:[di+PK_AX]	;@03B14
	mov	bx, word ptr es:[di+PK_BX]	;@03B18
	pop	dx	;@03B1C
	pop	cx	;@03B1D
	cmp	ax, cx	;@03B1E
	jne	@@12	;@03B20
	cmp	bx, dx	;@03B22
@@12:	mov	cx, word ptr es:[di+PK_SI]	;@03B24
	jae	@@13	;@03B28
	call	PACKET_LINEAR_PTRS_HIGH	;@03B2A
	add	si, cx	;@03B2D
	add	di, cx	;@03B2F
	dec	si	;@03B31
	dec	di	;@03B32
	push	cx	;@03B33
	and	cx, 1	;@03B34
	std	;@03B37
	rep	movsb	;@03B38
	pop	cx	;@03B3A
	dec	si	;@03B3B
	dec	di	;@03B3C
	shr	cx, 1	;@03B3D
	rep	movsw	;@03B3F
	cld	;@03B41
	jmp	@@19	;@03B42
@@13:	call	PACKET_LINEAR_PTRS	;@03B45
	push	cx	;@03B48
	and	cx, 1	;@03B49
	cld	;@03B4C
	rep	movsb	;@03B4D
	pop	cx	;@03B4F
	shr	cx, 1	;@03B50
	rep	movsw	;@03B52
	jmp	@@19	;@03B54
@@14:	cld	;@03B57
	mov	cx, word ptr es:[di+PK_SI]	;@03B58
	cmp	al, 1	;@03B5C
	jne	@@15	;@03B5E
	call	PACKET_LINEAR_PTRS	;@03B60
	rep	movsb	;@03B63
	jmp	@@19	;@03B65
@@15:	cmp	al, 2	;@03B68
	jne	@@16	;@03B6A
	call	PACKET_LINEAR_PTRS_HIGH	;@03B6C
	std	;@03B6F
	rep	movsb	;@03B70
	cld	;@03B72
	jmp	@@19	;@03B73
@@16:	cmp	al, 3	;@03B76
	jne	@@17	;@03B78
	call	PACKET_LINEAR_PTRS	;@03B7A
	rep	movsw	;@03B7D
	jmp	@@19	;@03B7F
@@17:	cmp	al, 4	;@03B82
	jne	@@18	;@03B84
	call	PACKET_LINEAR_PTRS_HIGH	;@03B86
	std	;@03B89
	rep	movsw	;@03B8A
	cld	;@03B8C
	jmp	@@19	;@03B8D
@@18:	sub	sp, 4	;@03B90
	push	bp	;@03B93
	mov	bp, sp	;@03B94
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@03B96
	mov	word ptr [bp+TM_NUMBER], 1Dh	;@03B9B
	pop	bp	;@03BA0
	call	far ptr TRACE_MESSAGE	;@03BA1
	add	sp, 4	;@03BA6
	mov	al, 1	;@03BA9
	mov	ah, 4Ch	;@03BAB
	int	21h	;@03BAD
@@19:	ret	;@03BAF
; PACKET_REAL_INTERRUPT: Runs a real mode interrupt for a packet at ES:DI. The interrupt number
; at offset 8 is patched into an INT instruction. AX to DX and the flags are loaded from the
; packet, and after the call they are stored back into it.
PACKET_REAL_INTERRUPT	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	es	;@03BB0
	push	di	;@03BB1
	mov	ax, word ptr es:[di+PK_FUNCTION]	;@03BB2
	mov	byte ptr cs:PACKET_INT+1, al	;@03BB6
	call	LOAD_PACKET_REGS	;@03BBA
PACKET_INT	equ	$	; the INT whose number PACKET_REAL_INTERRUPT patches
	int	7Fh	;@03BBD
	pop	di	;@03BBF
	pop	es	;@03BC0
	call	STORE_REGS_TO_PACKET	;@03BC1
	ret	;@03BC4
; REQUEST_0E: the driver's handler for kernel request 0Eh (from REQUEST_TABLE).
REQUEST_0E	equ	$
	mov	ax, word ptr es:[di+PK_FUNCTION]	;@03BC5
	mov	byte ptr cs:[3BD1h], al	;@03BC9
	call	LOAD_PACKET_REGS	;@03BCD
	int	7Fh	;@03BD0
	ret	;@03BD2
; REQUEST_23: the driver's handler for kernel request 23h (from REQUEST_TABLE).
REQUEST_23	equ	$
	mov	ax, word ptr es:[di+PK_FUNCTION]	;@03BD3
	mov	byte ptr cs:[3BE8h], al	;@03BD7
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03BDB
	call	PACKET_DATA	;@03BDF
	call	LOAD_PACKET_REGS	;@03BE2
	mov	dx, si	;@03BE5
	int	7Fh	;@03BE7
	ret	;@03BE9
; REQUEST_1E: the driver's handler for kernel request 1Eh (from REQUEST_TABLE).
REQUEST_1E	equ	$
	push	bp	;@03BEA
	mov	ax, word ptr es:[di+PK_FUNCTION]	;@03BEB
	mov	byte ptr cs:[3C00h], al	;@03BEF
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03BF3
	call	PACKET_DATA	;@03BF7
	mov	bp, si	;@03BFA
	call	LOAD_PACKET_REGS	;@03BFC
	int	7Fh	;@03BFF
	pop	bp	;@03C01
	ret	;@03C02
; REQUEST_12: the driver's handler for kernel request 12h (from REQUEST_TABLE).
REQUEST_12	equ	$
	push	es	;@03C03
	push	ds	;@03C04
	push	di	;@03C05
	cmp	byte ptr ds:[55h], 0	;@03C06
	jne	@@20	;@03C0B
	call	LOAD_PACKET_REGS	;@03C0D
	int	16h	;@03C10
	jmp	@@21	;@03C12
@@20:	call	LOAD_PACKET_REGS	;@03C15
	push	ax	;@03C18
	call	dword ptr ds:[5Ch]	;@03C19
	add	sp, 2	;@03C1D
	or	ax, ax	;@03C20
@@21:	pop	di	;@03C22
	pop	ds	;@03C23
	pop	es	;@03C24
	call	STORE_REGS_TO_PACKET	;@03C25
	ret	;@03C28
; REQUEST_25: the driver's handler for kernel request 25h (from REQUEST_TABLE).
REQUEST_25	equ	$
	mov	ax, word ptr es:[di+PK_FUNCTION]	;@03C29
	mov	byte ptr cs:[3C36h], al	;@03C2D
	call	LOAD_PACKET_REGS	;@03C31
	push	es	;@03C34
	int	7Fh	;@03C35
	mov	si, es	;@03C37
	pop	es	;@03C39
	call	STORE_REGS_TO_PACKET	;@03C3A
	mov	word ptr es:[di+PK_SI], si	;@03C3D
	mov	word ptr es:[di+PK_DI], bp	;@03C41
	ret	;@03C45
; REQUEST_26: the driver's handler for kernel request 26h (from REQUEST_TABLE).
REQUEST_26	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03C46
	call	PACKET_DATA	;@03C4A
	call	LOAD_PACKET_REGS	;@03C4D
	push	bx	;@03C50
	mov	bx, si	;@03C51
	int	13h	;@03C53
	pop	bx	;@03C55
	call	STORE_REGS_TO_PACKET	;@03C56
	ret	;@03C59
; REQUEST_04: the driver's handler for kernel request 04h (from REQUEST_TABLE): its function
; (PK_FUNCTION, below 1Dh, else trace 1Bh) picks REQUEST_TABLE entry 2Bh plus the function
; (3729h = REQUEST_TABLE+56h): the DOS calls the kernel passes on.
REQUEST_04	equ	$
	mov	bx, word ptr es:[di+PK_FUNCTION]	;@03C5A
	shl	bx, 1	;@03C5E
	cmp	bx, 3Ah	;@03C60
	jb	@@22	;@03C63
	shr	bx, 1	;@03C65
	push	bx	;@03C67
	sub	sp, 4	;@03C68
	push	bp	;@03C6B
	mov	bp, sp	;@03C6C
	mov	word ptr [bp+TM_ARG_BYTES], 2	;@03C6E
	mov	word ptr [bp+TM_NUMBER], 1Bh	;@03C73
	pop	bp	;@03C78
	call	far ptr TRACE_MESSAGE	;@03C79
	add	sp, 6	;@03C7E
	jmp	@@23	;@03C81
@@22:	call	word ptr cs:[bx+REQUEST_TABLE+2Bh*2]	;@03C84
@@23:	ret	;@03C89
; LOAD_PACKET_REGS: Loads the flags and AX, BX, CX, DX from the request packet at ES:DI (+16h,
; +0Ah to +10h) before an interrupt is issued for the kernel.
LOAD_PACKET_REGS	equ	$	; (an equate: a label would end the routine's @@ scope)
@@24:	mov	ah, byte ptr es:[di+PK_REG_FLAGS]	;@03C8A
	sahf	;@03C8E
	mov	ax, word ptr es:[di+PK_AX]	;@03C8F
	mov	bx, word ptr es:[di+PK_BX]	;@03C93
	mov	cx, word ptr es:[di+PK_CX]	;@03C97
	mov	dx, word ptr es:[di+PK_DX]	;@03C9B
	ret	;@03C9F
; STORE_REGS_TO_PACKET: Stores AX, BX, CX and DX at offsets 0Ah to 10h of the packet at ES:DI
; and the flags (from LAHF) at offset 16h. This is the reverse of LOAD_PACKET_REGS.
STORE_REGS_TO_PACKET	equ	$	; (an equate: a label would end the routine's @@ scope)
@@25:	mov	word ptr es:[di+PK_AX], ax	;@03CA0
	mov	word ptr es:[di+PK_BX], bx	;@03CA4
	mov	word ptr es:[di+PK_CX], cx	;@03CA8
	mov	word ptr es:[di+PK_DX], dx	;@03CAC
	lahf	;@03CB0
	mov	byte ptr es:[di+PK_REG_FLAGS], ah	;@03CB1
	ret	;@03CB5
; MARK_PACKET_UNSUPPORTED: Sets the request word at packet +6 to 3 and returns. The other
; request handlers use this same step after tracing an unknown subfunction, so it marks the
; packet's request as failed.
MARK_PACKET_UNSUPPORTED	equ	$	; (an equate: a label would end the routine's @@ scope)
	mov	word ptr es:[di+PK_REQUEST], 3	;@03CB6
	ret	;@03CBC
; REQUEST_2C: request 4's function 01h (REQUEST_TABLE entry 2Ch, called by REQUEST_04).
REQUEST_2C	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03CBD
	call	PACKET_DATA	;@03CC1
	push	es	;@03CC4
	pop	ds	;@03CC5
	mov	dx, si	;@03CC6
	mov	ah, 9	;@03CC8
	call	DOS_CALL_TRACKED	;@03CCA
	ret	;@03CCD
; REQUEST_34: request 4's function 09h (REQUEST_TABLE entry 34h, called by REQUEST_04).
REQUEST_34	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03CCE
	call	PACKET_DATA	;@03CD2
	push	es	;@03CD5
	pop	ds	;@03CD6
	call	LOAD_PACKET_REGS	;@03CD7
	xchg	si, dx	;@03CDA
	call	DOS_CALL_TRACKED	;@03CDC
	xchg	si, dx	;@03CDF
	call	STORE_REGS_TO_PACKET	;@03CE1
	ret	;@03CE4
; REQUEST_47: request 4's function 1Ch (REQUEST_TABLE entry 47h, called by REQUEST_04).
REQUEST_47	equ	$
	call	LOAD_PACKET_REGS	;@03CE5
	mov	ds, word ptr es:[di+PK_SI]	;@03CE8
	call	DOS_CALL_TRACKED	;@03CEC
	call	STORE_REGS_TO_PACKET	;@03CEF
	ret	;@03CF2
; REQUEST_3A: request 4's function 0Fh (REQUEST_TABLE entry 3Ah, called by REQUEST_04).
REQUEST_3A	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03CF3
	call	PACKET_DATA	;@03CF7
	call	LOAD_PACKET_REGS	;@03CFA
	push	di	;@03CFD
	mov	di, si	;@03CFE
	call	DOS_CALL_TRACKED	;@03D00
	pop	di	;@03D03
	call	STORE_REGS_TO_PACKET	;@03D04
	ret	;@03D07
; REQUEST_3B: request 4's function 10h (REQUEST_TABLE entry 3Bh, called by REQUEST_04).
REQUEST_3B	equ	$
	push	di	;@03D08
	push	bp	;@03D09
	mov	al, byte ptr es:[di+PK_BUFFER_2]	;@03D0A
	call	PACKET_DATA	;@03D0E
	push	si	;@03D11
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03D12
	call	PACKET_DATA	;@03D16
	push	si	;@03D19
	call	LOAD_PACKET_REGS	;@03D1A
	push	es	;@03D1D
	pop	ds	;@03D1E
	pop	si	;@03D1F
	pop	di	;@03D20
	call	DOS_CALL_TRACKED	;@03D21
	pop	bp	;@03D24
	pop	di	;@03D25
	call	STORE_REGS_TO_PACKET	;@03D26
	ret	;@03D29
; REQUEST_39: request 4's function 0Eh (REQUEST_TABLE entry 39h, called by REQUEST_04).
REQUEST_39	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03D2A
	call	PACKET_DATA	;@03D2E
	push	es	;@03D31
	pop	ds	;@03D32
	call	LOAD_PACKET_REGS	;@03D33
	call	DOS_CALL_TRACKED	;@03D36
	call	STORE_REGS_TO_PACKET	;@03D39
	ret	;@03D3C
; REQUEST_2E: request 4's function 03h (REQUEST_TABLE entry 2Eh, called by REQUEST_04).
REQUEST_2E	equ	$
	call	LOAD_PACKET_REGS	;@03D3D
	call	DOS_CALL_TRACKED	;@03D40
	call	STORE_REGS_TO_PACKET	;@03D43
	ret	;@03D46
; REQUEST_35: request 4's function 0Ah (REQUEST_TABLE entry 35h, called by REQUEST_04).
REQUEST_35	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03D47
	call	PACKET_DATA	;@03D4B
	call	LOAD_PACKET_REGS	;@03D4E
	push	es	;@03D51
	pop	ds	;@03D52
	call	DOS_CALL_TRACKED	;@03D53
	call	STORE_REGS_TO_PACKET	;@03D56
	ret	;@03D59
; REQUEST_36: request 4's function 0Bh (REQUEST_TABLE entry 36h, called by REQUEST_04).
REQUEST_36	equ	$
	push	di	;@03D5A
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03D5B
	call	PACKET_DATA	;@03D5F
	mov	dx, es	;@03D62
	mov	ds, dx	;@03D64
	mov	dx, si	;@03D66
	push	si	;@03D68
	mov	al, byte ptr es:[di+PK_BUFFER_2]	;@03D69
	call	PACKET_DATA	;@03D6D
	mov	ax, word ptr es:[di+PK_AX]	;@03D70
	mov	di, si	;@03D74
	pop	si	;@03D76
	call	DOS_CALL_TRACKED	;@03D77
	pop	di	;@03D7A
	push	ax	;@03D7B
	mov	ax, es	;@03D7C
	lahf	;@03D7E
	mov	byte ptr es:[di+PK_REG_FLAGS], ah	;@03D7F
	pop	ax	;@03D83
	mov	word ptr es:[di+PK_AX], ax	;@03D84
	ret	;@03D88
; REQUEST_37: request 4's function 0Ch (REQUEST_TABLE entry 37h, called by REQUEST_04).
REQUEST_37	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03D89
	call	PACKET_DATA	;@03D8D
	push	es	;@03D90
	pop	ds	;@03D91
	call	LOAD_PACKET_REGS	;@03D92
	xchg	si, dx	;@03D95
	call	DOS_CALL_TRACKED	;@03D97
	xchg	si, dx	;@03D9A
	call	STORE_REGS_TO_PACKET	;@03D9C
	mov	ax, word ptr [si+CI_CASEMAP_SEG]	;@03D9F
	mov	word ptr cs:CASE_MAP_ROUTINE+2, ax	;@03DA2
	mov	ax, word ptr [si+CI_CASEMAP_OFF]	;@03DA6
	mov	word ptr cs:CASE_MAP_ROUTINE, ax	;@03DA9
	ret	;@03DAD
CASE_MAP_ROUTINE	dd	0	; the country information's case map routine (+12h), kept by REQUEST_37	;@03DAE
; REQUEST_38: request 4's function 0Dh (REQUEST_TABLE entry 38h, called by REQUEST_04).
REQUEST_38	equ	$
	call	LOAD_PACKET_REGS	;@03DB2
	call	dword ptr cs:CASE_MAP_ROUTINE	;@03DB5
	call	STORE_REGS_TO_PACKET	;@03DBA
	ret	;@03DBD
; REQUEST_3C: request 4's function 11h (REQUEST_TABLE entry 3Ch, called by REQUEST_04).
REQUEST_3C	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03DBE
	call	PACKET_DATA	;@03DC2
	call	LOAD_PACKET_REGS	;@03DC5
	mov	dx, si	;@03DC8
	push	es	;@03DCA
	pop	ds	;@03DCB
	mov	al, byte ptr es:[di+PK_BUFFER_2]	;@03DCC
	call	PACKET_DATA	;@03DD0
	call	SAVE_DTA	;@03DD3
	call	SET_DTA_SI	;@03DD6
	call	DOS_CALL_TRACKED	;@03DD9
	call	STORE_REGS_TO_PACKET	;@03DDC
	call	RESTORE_DTA	;@03DDF
	ret	;@03DE2
; REQUEST_3D: request 4's function 12h (REQUEST_TABLE entry 3Dh, called by REQUEST_04).
REQUEST_3D	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER_2]	;@03DE3
	call	PACKET_DATA	;@03DE7
	call	LOAD_PACKET_REGS	;@03DEA
	push	es	;@03DED
	pop	ds	;@03DEE
	call	SAVE_DTA	;@03DEF
	call	SET_DTA_SI	;@03DF2
	call	DOS_CALL_TRACKED	;@03DF5
	call	STORE_REGS_TO_PACKET	;@03DF8
	call	RESTORE_DTA	;@03DFB
	ret	;@03DFE
; REQUEST_3E: request 4's function 13h (REQUEST_TABLE entry 3Eh, called by REQUEST_04).
REQUEST_3E	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03DFF
	call	PACKET_DATA	;@03E03
	mov	ax, es	;@03E06
	mov	ds, ax	;@03E08
	call	LOAD_PACKET_REGS	;@03E0A
	push	dx	;@03E0D
	mov	dx, si	;@03E0E
	call	DOS_CALL_TRACKED	;@03E10
	pop	dx	;@03E13
	call	STORE_REGS_TO_PACKET	;@03E14
	ret	;@03E17
; REQUEST_3F: request 4's function 14h (REQUEST_TABLE entry 3Fh, called by REQUEST_04).
REQUEST_3F	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER_2]	;@03E18
	call	PACKET_DATA	;@03E1C
	mov	ax, es	;@03E1F
	mov	ds, ax	;@03E21
	call	SAVE_DTA	;@03E23
	call	SET_DTA_SI	;@03E26
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03E29
	call	PACKET_DATA	;@03E2D
	call	LOAD_PACKET_REGS	;@03E30
	push	dx	;@03E33
	mov	dx, si	;@03E34
	call	DOS_CALL_TRACKED	;@03E36
	pop	dx	;@03E39
	call	STORE_REGS_TO_PACKET	;@03E3A
	call	RESTORE_DTA	;@03E3D
	ret	;@03E40
; REQUEST_40: request 4's function 15h (REQUEST_TABLE entry 40h, called by REQUEST_04).
REQUEST_40	equ	$
	push	di	;@03E41
	mov	al, byte ptr es:[di+PK_BUFFER_2]	;@03E42
	call	PACKET_DATA	;@03E46
	push	si	;@03E49
	mov	ax, es	;@03E4A
	mov	ds, ax	;@03E4C
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03E4E
	call	PACKET_DATA	;@03E52
	mov	di, si	;@03E55
	pop	si	;@03E57
	push	si	;@03E58
	mov	ah, 29h	;@03E59
	int	21h	;@03E5B
	pop	bx	;@03E5D
	sub	si, bx	;@03E5E
	pop	di	;@03E60
	mov	word ptr es:[di+PK_AX], ax	;@03E61
	mov	word ptr es:[di+PK_SI], si	;@03E65
	ret	;@03E69
; REQUEST_41: request 4's function 16h (REQUEST_TABLE entry 41h, called by REQUEST_04).
REQUEST_41	equ	$
	call	LOAD_PACKET_REGS	;@03E6A
	call	DOS_CALL_TRACKED	;@03E6D
	call	STORE_REGS_TO_PACKET	;@03E70
	mov	ax, word ptr [bx]	;@03E73
	mov	word ptr es:[di+PK_SI], ax	;@03E75
	ret	;@03E79
; REQUEST_42: request 4's function 17h (REQUEST_TABLE entry 42h, called by REQUEST_04).
REQUEST_42	equ	$
	push	es	;@03E7A
	call	LOAD_PACKET_REGS	;@03E7B
	mov	es, cx	;@03E7E
	call	DOS_CALL_TRACKED	;@03E80
	pop	es	;@03E83
	call	STORE_REGS_TO_PACKET	;@03E84
	ret	;@03E87
; SET_DTA_SI: DS:SI made the DOS disk transfer address (function 1Ah).
SET_DTA_SI	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ax	;@03E88
	push	dx	;@03E89
	mov	dx, si	;@03E8A
	mov	ah, 1Ah	;@03E8C
	call	DOS_CALL_TRACKED	;@03E8E
	pop	dx	;@03E91
	pop	ax	;@03E92
	ret	;@03E93
; SAVE_DTA: the DOS disk transfer address (function 2Fh) kept in DOS_CALL_STATE+19.
SAVE_DTA	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	es	;@03E94
	push	bx	;@03E95
	push	ax	;@03E96
	mov	ax, 2F00h	;@03E97
	call	DOS_CALL_TRACKED	;@03E9A
	mov	word ptr cs:DOS_CALL_STATE+19, es	;@03E9D
	mov	word ptr cs:DOS_CALL_STATE+21, bx	;@03EA2
	pop	ax	;@03EA7
	pop	bx	;@03EA8
	pop	es	;@03EA9
	ret	;@03EAA
; RESTORE_DTA: the disk transfer address SAVE_DTA kept made current again.
RESTORE_DTA	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ax	;@03EAB
	push	bx	;@03EAC
	push	es	;@03EAD
	mov	es, word ptr cs:DOS_CALL_STATE+19	;@03EAE
	mov	bx, word ptr cs:DOS_CALL_STATE+21	;@03EB3
	mov	ax, 1A00h	;@03EB8
	call	DOS_CALL_TRACKED	;@03EBB
	pop	es	;@03EBE
	pop	bx	;@03EBF
	pop	ax	;@03EC0
	ret	;@03EC1
; REQUEST_30: request 4's function 05h (REQUEST_TABLE entry 30h, called by REQUEST_04).
REQUEST_30	equ	$
R30_PACKET	equ	0	; the packet (DI, then ES), kept over the DOS call
	push	ds	;@03EC2
	push	si	;@03EC3
	push	bp	;@03EC4
	sub	sp, 4	;@03EC5
	mov	bp, sp	;@03EC8
	mov	word ptr [bp+R30_PACKET], di	;@03ECA
	mov	word ptr [bp+R30_PACKET+2], es	;@03ECD
	call	LOAD_PACKET_REGS	;@03ED0
	call	DOS_CALL_TRACKED	;@03ED3
	mov	di, word ptr [bp+R30_PACKET]	;@03ED6
	mov	es, word ptr [bp+R30_PACKET+2]	;@03ED9
	call	STORE_REGS_TO_PACKET	;@03EDC
	add	sp, 4	;@03EDF
	pop	bp	;@03EE2
	pop	si	;@03EE3
	pop	ds	;@03EE4
	ret	;@03EE5
; REQUEST_31: request 4's function 06h (REQUEST_TABLE entry 31h, called by REQUEST_04).
REQUEST_31	equ	$
	cmp	byte ptr ds:[0D0h], 0	;@03EE6
	je	@@26	;@03EEB
	ret	;@03EED
@@26:	mov	ax, word ptr es:[di+PK_AX]	;@03EEE
	cmp	ah, 0	;@03EF2
	je	@@27	;@03EF5
	call	VECTOR_RESTORE_ONE	;@03EF7
	ret	;@03EFA
@@27:	cmp	al, 41h	;@03EFB
	jne	@@28	;@03EFD
	mov	bx, offset VECTOR_SAVE_AREA	;@03EFF
	call	COPY_DISK_TABLE	;@03F02
	jmp	@@29	;@03F05
@@28:	cmp	al, 46h	;@03F08
	jne	@@29	;@03F0A
	mov	bx, offset VECTOR_SAVE_AREA+10h	;@03F0C
	call	COPY_DISK_TABLE	;@03F0F
@@29:	call	VECTOR_SAVE_ONE	;@03F12
	call	VECTOR_HOOK_ONE	;@03F15
	ret	;@03F18
; COPY_DISK_TABLE: the 16 bytes of the packet's data copied to CS:BX (the copies of the fixed
; disk parameter tables of INT 41h and 46h at 30E8h and 30F8h).
COPY_DISK_TABLE	equ	$	; (an equate: a label would end the routine's @@ scope)
	push	ax	;@03F19
	push	si	;@03F1A
	push	di	;@03F1B
	push	ds	;@03F1C
	push	es	;@03F1D
	push	cx	;@03F1E
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03F1F
	call	PACKET_DATA	;@03F23
	push	es	;@03F26
	pop	ds	;@03F27
	push	cs	;@03F28
	pop	es	;@03F29
	mov	di, bx	;@03F2A
	mov	cx, 10h	;@03F2C
	push	cx	;@03F2F
	and	cx, 1	;@03F30
	cld	;@03F33
	rep	movsb	;@03F34
	pop	cx	;@03F36
	shr	cx, 1	;@03F37
	rep	movsw	;@03F39
	pop	cx	;@03F3B
	pop	es	;@03F3C
	pop	ds	;@03F3D
	pop	di	;@03F3E
	pop	si	;@03F3F
	pop	ax	;@03F40
	ret	;@03F41
; REQUEST_33: request 4's function 08h (REQUEST_TABLE entry 33h, called by REQUEST_04).
REQUEST_33	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03F42
	call	PACKET_DATA	;@03F46
	push	si	;@03F49
	mov	al, byte ptr es:[di+PK_BUFFER_2]	;@03F4A
	call	PACKET_DATA	;@03F4E
	mov	ds, si	;@03F51
	pop	si	;@03F53
	call	LOAD_PACKET_REGS	;@03F54
	push	di	;@03F57
	mov	di, ds	;@03F58
	push	es	;@03F5A
	pop	ds	;@03F5B
	call	DOS_CALL_TRACKED	;@03F5C
	pop	di	;@03F5F
	call	STORE_REGS_TO_PACKET	;@03F60
	ret	;@03F63
; REQUEST_32: request 4's function 07h (REQUEST_TABLE entry 32h, called by REQUEST_04).
REQUEST_32	equ	$
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03F64
	call	PACKET_DATA	;@03F68
	call	LOAD_PACKET_REGS	;@03F6B
	xchg	di, si	;@03F6E
	call	DOS_CALL_TRACKED	;@03F70
	xchg	di, si	;@03F73
	call	STORE_REGS_TO_PACKET	;@03F75
	ret	;@03F78
; REQUEST_2F: request 4's function 04h (REQUEST_TABLE entry 2Fh, called by REQUEST_04).
REQUEST_2F	equ	$
R2F_PACKET	equ	-2	; the packet's offset (DI), kept over the DOS call
	push	bp	;@03F79
	mov	bp, sp	;@03F7A
	sub	sp, 2	;@03F7C
	mov	word ptr [bp+R2F_PACKET], di	;@03F7F
	call	@@24	;@03F82
	mov	si, word ptr es:[di+PK_SI]	;@03F85
	mov	di, word ptr es:[di+PK_DI]	;@03F89
	call	DOS_CALL_TRACKED	;@03F8D
	push	ax	;@03F90
	mov	ax, di	;@03F91
	mov	di, word ptr [bp+R2F_PACKET]	;@03F93
	mov	word ptr es:[di+PK_SI], si	;@03F96
	mov	word ptr es:[di+PK_DI], ax	;@03F9A
	pop	ax	;@03F9E
	call	@@25	;@03F9F
	mov	sp, bp	;@03FA2
	pop	bp	;@03FA4
	ret	;@03FA5
; REQUEST_2D: request 4's function 02h (REQUEST_TABLE entry 2Dh, called by REQUEST_04): a DOS call
; with the packet's flags and AX to DX (LOAD_PACKET_REGS); nothing comes back. Used by the
; kernel's INT21_PASS_REGISTERS (DOS 02h, 04h, 05h, 0Dh, 2Eh) and SET_DOS_PSP (50h).
REQUEST_2D:	call	LOAD_PACKET_REGS	;@03FA6
	call	DOS_CALL_TRACKED	;@03FA9
	ret	;@03FAC
; REQUEST_43: request 4's function 18h (REQUEST_TABLE entry 43h, called by REQUEST_04).
REQUEST_43	equ	$
R43_REGS	equ	-4	; far pointer to the register block (INT_REGS) in the packet's buffer
R43_PACKET	equ	-6	; the packet's offset (DI)
	push	bp	;@03FAD
	mov	bp, sp	;@03FAE
	sub	sp, 6	;@03FB0
	mov	ax, word ptr es:[di+PK_AX]	;@03FB3
	mov	byte ptr cs:REQUEST_43_INT+1, al	;@03FB7
	mov	al, byte ptr es:[di+PK_BUFFER]	;@03FBB
	call	PACKET_DATA	;@03FBF
	mov	word ptr [bp+R43_REGS+2], es	;@03FC2
	mov	word ptr [bp+R43_REGS], si	;@03FC5
	mov	word ptr [bp+R43_PACKET], di	;@03FC8
	mov	ax, word ptr es:[si+RB_AX]	;@03FCB
	mov	bx, word ptr es:[si+RB_BX]	;@03FCE
	mov	cx, word ptr es:[si+RB_CX]	;@03FD2
	mov	dx, word ptr es:[si+RB_DX]	;@03FD6
	and	word ptr es:[si+RB_FLAGS], 0FEFFh	;@03FDA
	push	word ptr es:[si+RB_FLAGS]	;@03FE0
	popf	;@03FE4
	push	word ptr es:[si+RB_SI]	;@03FE5
	mov	di, word ptr es:[si+RB_DI]	;@03FE9
	mov	ds, word ptr es:[si+RB_DS]	;@03FED
	mov	es, word ptr es:[si+RB_ES]	;@03FF1
	pop	si	;@03FF5
	push	bp	;@03FF6

; REQUEST_43_INT: REQUEST_43's INT instruction, whose number (7Fh here) REQUEST_43 patches from
; PK_AX. After it, the registers and flags go back into the packet's register block (INT_REGS,
; R43_REGS), and DI is the packet again. (It was named CALL_INT7F.)
REQUEST_43_INT:	int	7Fh	;@03FF7
	pop	bp	;@03FF9
	pushf	;@03FFA
	push	es	;@03FFB
	push	si	;@03FFC
	les	si, dword ptr [bp+R43_REGS]	;@03FFD
	mov	word ptr es:[si+RB_AX], ax	;@04000
	mov	word ptr es:[si+RB_BX], bx	;@04003
	mov	word ptr es:[si+RB_CX], cx	;@04007
	mov	word ptr es:[si+RB_DX], dx	;@0400B
	pop	word ptr es:[si+RB_SI]	;@0400F
	mov	word ptr es:[si+RB_DI], di	;@04013
	mov	word ptr es:[si+RB_DS], ds	;@04017
	pop	word ptr es:[si+RB_ES]	;@0401B
	pop	word ptr es:[si+RB_FLAGS]	;@0401F
	mov	di, word ptr [bp+R43_PACKET]	;@04023
	mov	sp, bp	;@04026
	pop	bp	;@04028
	ret	;@04029
; VECTORS_HOOK_OR_RESTORE: Kernel request handler in the driver. Hooks all the driver's
; interrupt vectors when the packet word at ES:DI+8 is zero, and restores them otherwise.
VECTORS_HOOK_OR_RESTORE:	mov	ax, word ptr es:[di+PK_FUNCTION]	;@0402A
	cmp	ax, 0	;@0402E
	jne	@@1	;@04031
	call	VECTOR_HOOK_ALL	;@04033
	jmp	@@2	;@04036
@@1:	call	VECTOR_RESTORE_ALL	;@04039
@@2:	ret	;@0403C
; REQUEST_28: a trace message from the kernel (its SEND_TRACE): the PK_AX bytes of argument words
; in the packet's data pushed (the last word first), then their count and the message number
; PK_FUNCTION, and TRACE_MESSAGE called.
REQUEST_28:	mov	cx, word ptr es:[di+PK_AX]	;@0403D
	mov	dx, cx	;@04041
	cmp	cx, 0	;@04043
	je	@@2	;@04046
	mov	al, byte ptr es:[di+PK_BUFFER]	;@04048
	call	PACKET_DATA	;@0404C
	add	si, cx	;@0404F
	sub	si, 2	;@04051
	shr	cx, 1	;@04054
@@1:	push	word ptr es:[si]	;@04056
	sub	si, 2	;@04059
	loop	@@1	;@0405C
@@2:	push	dx	;@0405E
	push	word ptr es:[di+PK_FUNCTION]	;@0405F
	db	9Ah	;@04063
	dd	TRACE_MESSAGE
	add	sp, 4	;@04068
	add	sp, dx	;@0406B
	ret	;@0406D
MOUSE_BUFFER	db	90h dup (0)	; the data MOUSE_CALL_BUFFER_IN passes to INT 33h at ES:DX	;@0406E
MOUSE_CALLBACK	dw	0	; the kernel's number for its mouse event handler (packet DX of MOUSE_SET_HANDLER)	;@040FE
MOUSE_OLD_HANDLER	dd	0	; the mouse event handler INT 33h function 14h gave back the first time	;@04100
MOUSE_FUNCTIONS	dw	offset MOUSE_SET_HANDLER	; REQUEST_21's functions 0 to 4	;@04104
	dw	offset MOUSE_CALL_BUFFER_IN
	dw	offset MOUSE_REMOVE_HANDLER
	dw	offset MOUSE_CALL
	dw	offset MOUSE_CALL_PACKET_BUFFER
; REQUEST_21: the driver's handler for kernel request 21h (from REQUEST_TABLE): the mouse, its
; function in PK_FUNCTION (0 to 4) through MOUSE_FUNCTIONS; others are ignored.
REQUEST_21:	mov	bx, word ptr es:[di+PK_FUNCTION]	;@0410E
	shl	bx, 1	;@04112
	cmp	bx, 0Ah	;@04114
	jae	@@1	;@04117
	call	word ptr cs:[bx+MOUSE_FUNCTIONS]	;@04119
@@1:	ret	;@0411E
; MOUSE_CALL: REQUEST_21 function 3: INT 33h with the packet's flags and AX to DX
; (LOAD_PACKET_REGS) and its SI and DI; nothing comes back.
MOUSE_CALL:	push	di	;@0411F
	call	LOAD_PACKET_REGS	;@04120
	mov	si, word ptr es:[di+PK_SI]	;@04123
	mov	di, word ptr es:[di+PK_DI]	;@04127
	int	33h	;@0412B
	pop	di	;@0412D
	ret	;@0412E
; MOUSE_CALL_BUFFER_IN: REQUEST_21 function 1: PK_CX bytes of the packet's data copied to
; MOUSE_BUFFER, then INT 33h with the packet's registers and ES:DX = MOUSE_BUFFER (a cursor
; shape or a saved state given to the mouse driver); AX goes back in the packet.
MOUSE_CALL_BUFFER_IN:	push	ds	;@0412F
	push	es	;@04130
	push	di	;@04131
	mov	al, byte ptr es:[di+PK_BUFFER]	;@04132
	call	PACKET_DATA	;@04136
	mov	cx, word ptr es:[di+PK_CX]	;@04139
	push	es	;@0413D
	pop	ds	;@0413E
	push	cs	;@0413F
	pop	es	;@04140
	nosmart	;@04141
	lea	di, ds:MOUSE_BUFFER
	smart
	push	cx	;@04145
	and	cx, 1	;@04146
	cld	;@04149
	rep	movsb	;@0414A
	pop	cx	;@0414C
	shr	cx, 1	;@0414D
	rep	movsw	;@0414F
	pop	di	;@04151
	pop	es	;@04152
	pop	ds	;@04153
	push	es	;@04154
	call	LOAD_PACKET_REGS	;@04155
	push	cs	;@04158
	pop	es	;@04159
	nosmart	;@0415A
	lea	dx, ds:MOUSE_BUFFER
	smart
	int	33h	;@0415E
	pop	es	;@04160
	mov	word ptr es:[di+PK_AX], ax	;@04161
	ret	;@04165
; MOUSE_CALL_PACKET_BUFFER: REQUEST_21 function 4: INT 33h with the packet's registers and ES:DX
; its data area: the state buffer of functions 16h and 17h, which the kernel's
; MOUSE_SAVE_RESTORE_STATE copies in and out; AX goes back.
MOUSE_CALL_PACKET_BUFFER:	call	LOAD_PACKET_REGS	;@04166
	push	ax	;@04169
	mov	al, byte ptr es:[di+PK_BUFFER]	;@0416A
	call	PACKET_DATA	;@0416E
	pop	ax	;@04171
	mov	dx, si	;@04172
	push	es	;@04174
	push	di	;@04175
	int	33h	;@04176
	pop	di	;@04178
	pop	es	;@04179
	mov	word ptr es:[di+PK_AX], ax	;@0417A
	ret	;@0417E
; MOUSE_REMOVE_HANDLER: REQUEST_21 function 2: INT 33h function 0Ch with an empty event mask
; and the far return at the end of MOUSE_EVENT_HANDLER as the handler.
MOUSE_REMOVE_HANDLER:	push	es	;@0417F
	mov	ax, 0Ch	;@04180
	xor	cx, cx	;@04183
	push	cs	;@04185
	pop	es	;@04186
	nosmart	;@04187
	lea	dx, ds:MOUSE_EVENT_RETF
	smart
	int	33h	;@0418B
	pop	es	;@0418D
	ret	;@0418E
; MOUSE_SET_HANDLER: REQUEST_21 function 0: INT 33h with the packet's registers (function 14h,
; inferred: it swaps handlers), the handler ES:DX being MOUSE_EVENT_HANDLER when BX is nonzero
; (the packet's DX kept as MOUSE_CALLBACK) or else MOUSE_OLD_HANDLER; the handler the first call
; gives back is kept as MOUSE_OLD_HANDLER. The registers go back in the packet.
MOUSE_SET_HANDLER:	push	es	;@0418F
	push	di	;@04190
	call	LOAD_PACKET_REGS	;@04191
	or	bx, bx	;@04194
	je	@@1	;@04196
	mov	word ptr cs:MOUSE_CALLBACK, dx	;@04198
	push	cs	;@0419D
	pop	es	;@0419E
	nosmart	;@0419F
	lea	dx, ds:MOUSE_EVENT_HANDLER
	smart
	jmp	@@2	;@041A3
@@1:	les	dx, dword ptr cs:MOUSE_OLD_HANDLER	;@041A6
@@2:	int	33h	;@041AB
	cmp	word ptr cs:MOUSE_OLD_HANDLER+2, 0	;@041AD
	jne	@@3	;@041B3
	mov	word ptr cs:MOUSE_OLD_HANDLER, dx	;@041B5
	mov	word ptr cs:MOUSE_OLD_HANDLER+2, es	;@041BA
@@3:	pop	di	;@041BF
	pop	es	;@041C0
	call	STORE_REGS_TO_PACKET	;@041C1
	ret	;@041C4
; MOUSE_EVENT_HANDLER: the far routine the mouse driver calls on an event: a packet (request
; 22h, function MOUSE_CALLBACK) with the event's AX, BX, CX, DX, SI and DI sent to the kernel.
MOUSE_EVENT_HANDLER:	push	es	;@041C5
	push	di	;@041C6
	push	di	;@041C7
	push	ax	;@041C8
	mov	ax, seg DRV_DATA_START	;@041C9
	mov	es, ax	;@041CC
	mov	es, word ptr es:[COMM_AREA_SEG]	;@041CE
	mov	al, 5	;@041D3
	call	SELECT_PACKET	;@041D5
	mov	word ptr es:[di+PK_REQUEST], 22h	;@041D8
	mov	ax, word ptr cs:MOUSE_CALLBACK	;@041DE
	mov	word ptr es:[di+PK_FUNCTION], ax	;@041E2
	pop	ax	;@041E6
	mov	word ptr es:[di+PK_AX], ax	;@041E7
	mov	word ptr es:[di+PK_BX], bx	;@041EB
	mov	word ptr es:[di+PK_CX], cx	;@041EF
	mov	word ptr es:[di+PK_DX], dx	;@041F3
	mov	word ptr es:[di+PK_SI], si	;@041F7
	pop	word ptr es:[di+PK_DI]	;@041FB
	call	SEND_PACKET_WAIT	;@041FF
	call	FREE_PACKET	;@04202
	pop	di	;@04205
	pop	es	;@04206
; MOUSE_EVENT_RETF: the far return MOUSE_REMOVE_HANDLER gives the mouse driver as an empty handler.
MOUSE_EVENT_RETF	equ	$
	retf	;@04207
; REQUEST_29: the drive parameter block of drive PK_AX (0 = A:) read (DOS function 32h, DL one
; more). AL goes back in PK_AX and, unless it is FFh, the DPB's bytes per sector (the word at +2)
; in PK_BX (the kernel's QUERY_DRIVE_SECTOR_SIZE).
REQUEST_29:	mov	ah, 32h	;@04208
	mov	dx, word ptr es:[di+PK_AX]	;@0420A
	inc	dl	;@0420E
	call	DOS_CALL_TRACKED	;@04210
	mov	word ptr es:[di+PK_AX], ax	;@04213
	cmp	al, -1	;@04217
	je	@@1	;@04219
	mov	ax, word ptr [bx+DPB_SECTOR_SIZE]	;@0421B
	mov	word ptr es:[di+PK_BX], ax	;@0421E
@@1:	ret	;@04222

; DOS_CALL_TRACKED: an INT 21h call with its stack saved; 48h and 49h go through the far pointers
; at CTRL_C_STATE+8 and +12 (SVC_SET_DOS_ENTRIES). The code from 0425F is the driver's INT 23h
; handler (HOOK_CTRL_C). Outside a tracked call it ignores Ctrl-C (iret). During one it sets
; COMM_DOS_CALL_PENDING. If the packet being served (DOS_CALL_STATE+23) is critical (flag 8), it
; sets flag 10h and abandons the DOS call: the saved SS:SP is restored and DOS_CALL_TRACKED
; returns. Otherwise it irets.
DOS_CALL_TRACKED:	mov	byte ptr cs:DOS_CALL_STATE+27, 1	;@04223
	mov	word ptr cs:DOS_CALL_STATE+28, ss	;@04229
	mov	word ptr cs:DOS_CALL_STATE+30, sp	;@0422E
	cmp	ah, 48h	;@04233
	je	@@2	;@04236
	cmp	ah, 49h	;@04238
	je	@@3	;@0423B
	clc	;@0423D
	int	21h	;@0423E
@@1:	mov	ss, word ptr cs:DOS_CALL_STATE+28	;@04240
	mov	sp, word ptr cs:DOS_CALL_STATE+30	;@04245
	mov	byte ptr cs:DOS_CALL_STATE+27, 0	;@0424A
	ret	;@04250
@@2:	call	dword ptr cs:CTRL_C_STATE+8	;@04251
	jmp	@@1	;@04256
@@3:	call	dword ptr cs:CTRL_C_STATE+12	;@04258
	jmp	@@1	;@0425D
INT23_HOOK	equ	$	; the INT 23h handler installed during a tracked DOS call
	cmp	byte ptr cs:DOS_CALL_STATE+27, 0	;@0425F
	je	@@5	;@04265
	push	es	;@04267
	push	di	;@04268
	mov	es, word ptr cs:DOS_CALL_STATE+23	;@04269
	mov	di, word ptr cs:DOS_CALL_STATE+25	;@0426E
	mov	byte ptr es:[COMM_DOS_CALL_PENDING], 1	;@04273
	test	byte ptr es:[di+PK_FLAGS], 8	;@04279
	je	@@4	;@0427E
	or	byte ptr es:[di+PK_FLAGS], 10h	;@04280
	pop	di	;@04285
	pop	es	;@04286
	jmp	@@1	;@04287
	db	0EBh, 3, 90h	; jmp 428Eh with a nop (not reached; no label there)	;@04289
@@4:	pop	di	;@0428C
	pop	es	;@0428D
	jmp	@@6	;@0428E
@@5:	nop	;@04291
@@6:	iret	;@04292
; REQUEST_2A: the driver's handler for kernel request 2Ah (from REQUEST_TABLE).
REQUEST_2A	equ	$
R2A_EXEC_ENV	equ	2	; the DOS EXEC parameter block built here: environment segment (the block allocated here)
R2A_EXEC_TAIL	equ	4	; command tail far pointer (offset, segment)
R2A_EXEC_FCB1	equ	8	; first FCB far pointer (PSP:5Ch)
R2A_EXEC_FCB2	equ	0Ch	; second FCB far pointer (PSP:6Ch)
	sub	sp, 10h	;@04293
	push	bp	;@04296
	mov	bp, sp	;@04297
	mov	al, byte ptr es:[di+PK_BUFFER]	;@04299
	call	PACKET_DATA	;@0429D
	mov	bx, word ptr es:[di+PK_AX]	;@042A0
	mov	cl, 4	;@042A4
	shr	bx, cl	;@042A6
	inc	bx	;@042A8
	mov	ah, 48h	;@042A9
	call	DOS_CALL_TRACKED	;@042AB
	jae	@@7	;@042AE
	mov	word ptr es:[di+PK_AX], 8	;@042B0
	or	word ptr es:[di+PK_REG_FLAGS], 1	;@042B6
	jmp	@@13	;@042BB
@@7:	push	bp	;@042BE
	push	di	;@042BF
	push	es	;@042C0
	mov	cx, word ptr es:[di+PK_AX]	;@042C1
	push	es	;@042C5
	mov	es, ax	;@042C6
	pop	ds	;@042C8
	mov	di, 0	;@042C9
	cld	;@042CC
	rep movsb	;@042CD
	xor	si, si	;@042CF
	mov	ah, 1	;@042D1
@@8:	mov	al, byte ptr es:[si]	;@042D3
	inc	si	;@042D6
	or	ah, al	;@042D7
	je	@@9	;@042D9
	mov	ah, al	;@042DB
	jmp	@@8	;@042DD
@@9:	mov	dx, si	;@042DF
@@10:	mov	al, byte ptr es:[si]	;@042E1
	inc	si	;@042E4
	cmp	al, 0	;@042E5
	jne	@@10	;@042E7
	inc	si	;@042E9
	mov	word ptr [bp+R2A_EXEC_TAIL], si	;@042EA
	mov	bx, bp	;@042ED
	add	bx, R2A_EXEC_ENV	;@042EF
	mov	word ptr [bp+R2A_EXEC_ENV], es	;@042F2
	mov	word ptr [bp+R2A_EXEC_TAIL+2], es	;@042F5
	mov	word ptr [bp+R2A_EXEC_FCB1+2], es	;@042F8
	mov	word ptr [bp+R2A_EXEC_FCB2+2], es	;@042FB
	push	es	;@042FE
	pop	ds	;@042FF
	push	ss	;@04300
	pop	es	;@04301
	push	bx	;@04302
	mov	ah, 62h	;@04303
	call	DOS_CALL_TRACKED	;@04305
	mov	word ptr [bp+R2A_EXEC_FCB1], 5Ch	;@04308
	mov	word ptr [bp+R2A_EXEC_FCB1+2], bx	;@0430D
	mov	word ptr [bp+R2A_EXEC_FCB2], 6Ch	;@04310
	mov	word ptr [bp+R2A_EXEC_FCB2+2], bx	;@04315
	pop	bx	;@04318
	mov	ax, 4B00h	;@04319
	call	DOS_CALL_TRACKED	;@0431C
	pop	es	;@0431F
	pop	di	;@04320
	jb	@@11	;@04321
	mov	ah, 4Dh	;@04323
	call	DOS_CALL_TRACKED	;@04325
	and	word ptr es:[di+PK_REG_FLAGS], -2	;@04328
	jmp	@@12	;@0432D
@@11:	or	word ptr es:[di+PK_REG_FLAGS], 1	;@04330
@@12:	mov	word ptr es:[di+PK_AX], ax	;@04335
	pop	bp	;@04339
	push	es	;@0433A
	mov	es, word ptr [bp+R2A_EXEC_ENV]	;@0433B
	mov	ah, 49h	;@0433E
	call	DOS_CALL_TRACKED	;@04340
	pop	es	;@04343
@@13:	pop	bp	;@04344
	add	sp, 10h	;@04345
	ret	;@04348
; CLEAR_TARGET_AND_CALLBACK: TARGET_SET and PACKET_CALLBACK_ON cleared (SVC_SET_DOS_ENTRIES).
CLEAR_TARGET_AND_CALLBACK:	push	ds	;@04349
	push	ax	;@0434A
	mov	ax, seg DRV_DATA_START	;@0434B
	mov	ds, ax	;@0434E
	mov	byte ptr ds:[TARGET_SET], 0	;@04350
	mov	byte ptr ds:[PACKET_CALLBACK_ON], 0	;@04355
	pop	ax	;@0435A
	pop	ds	;@0435B
	ret	;@0435C
	db	3 dup (0)	;@0435D
BUFFER_ADDRESSES	dw	2 dup (0)	; 4360h: the shared buffers' offsets in the communication area (PACKET_DATA)
PACKET_ADDRESSES	dw	0Fh dup (0)	; 4364h: the packets' offsets in it

; SEND_PACKET_WAIT: a packet sent (its flags noted) and its answer waited for.
SEND_PACKET_WAIT:	pushf	;@04382
	pop	word ptr es:[di+PK_REG_FLAGS]	;@04383
	call	@@1	;@04387
	ret	;@0438A
@@1:	call	QUEUE_PACKET	;@0438B
	xor	al, al	;@0438E
	call	WAIT_FOR_KERNEL	;@04390
	ret	;@04393

; QUEUE_PACKET, UNQUEUE_PACKET: a packet's number put in COMM_ANSWER_QUEUE (16 entries at 256h),
; the queue the kernel reads (its TAKE_ANSWER; answers and the driver's own requests alike), then
; the kernel run (CALL_PROTECTED; interrupts off) until it comes back; if the kernel is stopping
; (COMM_STOPPING 2), 5Fh and 53h are traced and the program ends. Or the next request taken from
; the request queue (268h).
QUEUE_PACKET:	push	ax	;@04394
	push	bx	;@04395
	cli	;@04396
	xor	bx, bx	;@04397
	mov	bl, byte ptr es:[COMM_ANSWER_TAIL]	;@04399
	mov	al, byte ptr es:[di+PK_NUMBER]	;@0439E
	mov	byte ptr es:[bx+COMM_ANSWER_QUEUE], al	;@043A1
	inc	bl	;@043A6
	cmp	bx, 10h	;@043A8
	jb	@@1	;@043AB
	xor	bx, bx	;@043AD
@@1:	mov	byte ptr es:[COMM_ANSWER_TAIL], bl	;@043AF
	call	CALL_PROTECTED	;@043B4
	cmp	byte ptr es:[COMM_STOPPING], 2	;@043B7
	jne	@@2	;@043BD
	sub	sp, 4	;@043BF
	push	bp	;@043C2
	mov	bp, sp	;@043C3
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@043C5
	mov	word ptr [bp+TM_NUMBER], 5Fh	;@043CA
	pop	bp	;@043CF
	call	far ptr TRACE_MESSAGE	;@043D0
	add	sp, 4	;@043D5
	sub	sp, 4	;@043D8
	push	bp	;@043DB
	mov	bp, sp	;@043DC
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@043DE
	mov	word ptr [bp+TM_NUMBER], 53h	;@043E3
	pop	bp	;@043E8
	call	far ptr TRACE_MESSAGE	;@043E9
	add	sp, 4	;@043EE
	mov	al, 1	;@043F1
	mov	ah, 4Ch	;@043F3
	int	21h	;@043F5
@@2:	pop	bx	;@043F7
	pop	ax	;@043F8
	ret	;@043F9
; UNQUEUE_PACKET: the taking half: DI = the next request's packet (PACKET_ADDRESSES) with carry
; clear, carry when the queue is empty (AX is kept), with interrupts off.
UNQUEUE_PACKET:	push	ax	;@043FA
	push	bx	;@043FB
	mov	al, 0FFh	;@043FC
	pushf	;@043FE
	cli	;@043FF
	xor	bx, bx	;@04400
	mov	bl, byte ptr es:[COMM_REQUEST_HEAD]	;@04402
	cmp	bl, byte ptr es:[COMM_REQUEST_TAIL]	;@04407
	je	@@3	;@0440C
	xchg	byte ptr es:[bx+COMM_REQUEST_QUEUE], al	;@0440E
	inc	bl	;@04413
	cmp	bl, 10h	;@04415
	jae	@@4	;@04418
@@1:	mov	byte ptr es:[COMM_REQUEST_HEAD], bl	;@0441A
	popf	;@0441F
	xor	bh, bh	;@04420
	mov	bl, al	;@04422
	shl	bx, 1	;@04424
	mov	di, word ptr cs:[bx+PACKET_ADDRESSES]	;@04426
	clc	;@0442B
@@2:	pop	bx	;@0442C
	pop	ax	;@0442D
	ret	;@0442E
@@3:	popf	;@0442F
	stc	;@04430
	jmp	@@2	;@04431
@@4:	xor	bl, bl	;@04433
	jmp	@@1	;@04435

; SELECT_PACKET: ES:DI = a free packet, marked busy (COMM_PACKET_BUSY), with AL as its PK_FLAGS (1
; an answer is wanted; 5 also kept after the answer, for the caller to free). The search starts at
; COMM_BASE_PACKET_SLOT (0 or 1, advanced for an odd AL, reset to 0 for an even one) and goes
; upwards, meant to wrap after packet 4; a bug: the wrap test cmp bl, cl (044AC) compares with the
; falling time-out count in CX, so the search runs on past the busy table and can take a byte and
; a PACKET_ADDRESSES entry beyond it. Traces 21h and 53h and ends the program after 65535 tries.
SELECT_PACKET:	push	bx	;@04437
	push	cx	;@04438
	mov	cl, 4	;@04439
	mov	bl, byte ptr es:[COMM_BASE_PACKET_SLOT]	;@0443B
	test	al, 1	;@04440
	jne	@@1	;@04442
	mov	byte ptr es:[COMM_BASE_PACKET_SLOT], 0	;@04444
	jmp	@@3	;@0444A
@@1:	mov	bh, bl	;@0444D
	inc	bh	;@0444F
	cmp	bh, 1	;@04451
	nop	;@04454
	jbe	@@2	;@04455
	mov	bh, 0	;@04457
@@2:	mov	byte ptr es:[COMM_BASE_PACKET_SLOT], bh	;@04459
@@3:	xor	bh, bh	;@0445E
	push	cx	;@04460
	xor	cx, cx	;@04461
@@4:	dec	cx	;@04463
	cmp	cx, 0	;@04464
	jne	@@5	;@04467
	pop	cx	;@04469
	sub	sp, 4	;@0446A
	push	bp	;@0446D
	mov	bp, sp	;@0446E
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@04470
	mov	word ptr [bp+TM_NUMBER], 21h	;@04475
	pop	bp	;@0447A
	call	far ptr TRACE_MESSAGE	;@0447B
	add	sp, 4	;@04480
	sub	sp, 4	;@04483
	push	bp	;@04486
	mov	bp, sp	;@04487
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@04489
	mov	word ptr [bp+TM_NUMBER], 53h	;@0448E
	pop	bp	;@04493
	call	far ptr TRACE_MESSAGE	;@04494
	add	sp, 4	;@04499
	mov	al, 1	;@0449C
	mov	ah, 4Ch	;@0449E
	int	21h	;@044A0
@@5:	cmp	byte ptr es:[bx+COMM_PACKET_BUSY], 0	;@044A2
	je	@@6	;@044A8
	inc	bl	;@044AA
	cmp	bl, cl	;@044AC
	jbe	@@4	;@044AE
	mov	bl, 0	;@044B0
	jmp	@@4	;@044B2
@@6:	pop	cx	;@044B4
	mov	byte ptr es:[bx+COMM_PACKET_BUSY], 1	;@044B5
	shl	bx, 1	;@044BB
	mov	di, word ptr cs:[bx+PACKET_ADDRESSES]	;@044BD
	mov	byte ptr es:[di+PK_FLAGS], al	;@044C2
	pop	cx	;@044C6
	pop	bx	;@044C7
	ret	;@044C8

; FREE_PACKET: a packet given back.
FREE_PACKET:	push	bx	;@044C9
	xor	bx, bx	;@044CA
	mov	bl, byte ptr es:[di]	;@044CC
	call	@@1	;@044CF
	mov	byte ptr es:[bx+COMM_PACKET_BUSY], 0	;@044D2
	pop	bx	;@044D8
	ret	;@044D9
@@1:	push	bx	;@044DA
	mov	bx, 0FFh	;@044DB
	xchg	byte ptr es:[di+PK_BUFFER], bl	;@044DE
	test	bl, 80h	;@044E2
	jne	@@2	;@044E5
	mov	byte ptr es:[bx+COMM_BUFFER_BUSY], 0	;@044E7
@@2:	mov	bx, 0FFh	;@044ED
	xchg	byte ptr es:[di+PK_BUFFER_2], bl	;@044F0
	test	bl, 80h	;@044F4
	jne	@@3	;@044F7
	mov	byte ptr es:[bx+COMM_BUFFER_BUSY], 0	;@044F9
@@3:	pop	bx	;@044FF
	ret	;@04500

; PACKET_DATA: SI = a packet's data area (its own, or a shared buffer from the table at 4360h).
PACKET_DATA:	push	bx	;@04501
	test	al, 80h	;@04502
	je	@@1	;@04504
	lea	si, [di+PK_DATA]	;@04506
	jmp	@@2	;@04509
@@1:	xor	bx, bx	;@0450C
	mov	bl, al	;@0450E
	shl	bx, 1	;@04510
	mov	si, word ptr cs:[bx+BUFFER_ADDRESSES]	;@04512
@@2:	pop	bx	;@04517
	ret	;@04518

; PACKET_BUFFER: a data area for CX bytes attached as PK_BUFFER; SI = its address, AL its number.
; It is the packet's own area (80h) when CX is up to C0h and neither buffer field already uses
; it; otherwise a free 1000h-byte shared buffer (1, then 0). More than 1000h bytes, or no free
; buffer, is fatal (traces 22h or 21h, then 53h). DX is destroyed. The code from 04523, unlabeled
; and not called, attaches as PK_BUFFER_2.
PACKET_BUFFER:	push	ax	;@04519
	call	@@1	;@0451A
	mov	byte ptr es:[di+PK_BUFFER], al	;@0451D
	pop	ax	;@04521
	ret	;@04522
	push	ax	;@04523
	call	@@1	;@04524
	mov	byte ptr es:[di+PK_BUFFER_2], al	;@04527
	pop	ax	;@0452B
	ret	;@0452C
@@1:	push	bx	;@0452D
	mov	bl, byte ptr es:[di+PK_BUFFER]	;@0452E
	test	bl, 80h	;@04532
	je	@@2	;@04535
	cmp	bl, 0FFh	;@04537
	jne	@@4	;@0453A
@@2:	mov	bl, byte ptr es:[di+PK_BUFFER_2]	;@0453C
	test	bl, 80h	;@04540
	je	@@3	;@04543
	cmp	bl, 0FFh	;@04545
	jne	@@4	;@04548
@@3:	mov	dx, 0C0h	;@0454A
	cmp	cx, dx	;@0454D
	ja	@@4	;@0454F
	xor	si, si	;@04551
	lea	si, [di+PK_DATA]	;@04553
	mov	al, 80h	;@04556
	jmp	short @@6	;@04558
@@4:	mov	dx, 1000h	;@0455A
	cmp	cx, dx	;@0455D
	jbe	@@5	;@0455F
	push	cx	;@04561
	sub	sp, 4	;@04562
	push	bp	;@04565
	mov	bp, sp	;@04566
	mov	word ptr [bp+TM_ARG_BYTES], 2	;@04568
	mov	word ptr [bp+TM_NUMBER], 22h	;@0456D
	pop	bp	;@04572
	call	far ptr TRACE_MESSAGE	;@04573
	add	sp, 6	;@04578
	call	VECTOR_RESTORE_ALL	;@0457B
	sub	sp, 4	;@0457E
	push	bp	;@04581
	mov	bp, sp	;@04582
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@04584
	mov	word ptr [bp+TM_NUMBER], 53h	;@04589
	pop	bp	;@0458E
	call	far ptr TRACE_MESSAGE	;@0458F
	add	sp, 4	;@04594
	mov	al, 1	;@04597
	mov	ah, 4Ch	;@04599
	int	21h	;@0459B
@@5:	call	@@7	;@0459D
@@6:	pop	bx	;@045A0
	ret	;@045A1
@@7:	push	bx	;@045A2
	push	di	;@045A3
	mov	bx, 1	;@045A4
@@8:	mov	al, 1	;@045A7
	xchg	byte ptr es:[bx+COMM_BUFFER_BUSY], al	;@045A9
	cmp	al, 1	;@045AE
	jne	@@9	;@045B0
	sub	bx, 1	;@045B2
	jge	@@8	;@045B5
	sub	sp, 4	;@045B7
	push	bp	;@045BA
	mov	bp, sp	;@045BB
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@045BD
	mov	word ptr [bp+TM_NUMBER], 21h	;@045C2
	pop	bp	;@045C7
	call	far ptr TRACE_MESSAGE	;@045C8
	add	sp, 4	;@045CD
	call	VECTOR_RESTORE_ALL	;@045D0
	sub	sp, 4	;@045D3
	push	bp	;@045D6
	mov	bp, sp	;@045D7
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@045D9
	mov	word ptr [bp+TM_NUMBER], 53h	;@045DE
	pop	bp	;@045E3
	call	far ptr TRACE_MESSAGE	;@045E4
	add	sp, 4	;@045E9
	mov	al, 1	;@045EC
	mov	ah, 4Ch	;@045EE
	int	21h	;@045F0
@@9:	mov	al, bl	;@045F2
	shl	bx, 1	;@045F4
	xor	si, si	;@045F6
	mov	si, word ptr cs:[bx+BUFFER_ADDRESSES]	;@045F8
	pop	di	;@045FD
	pop	bx	;@045FE
	ret	;@045FF

; PACKET_TABLE_INIT: PACKET_ADDRESSES and BUFFER_ADDRESSES filled: 15 packets of D8h bytes from
; 278h in the communication area, then the two shared buffers of 1000h bytes at 0F20h and 1F20h.
PACKET_TABLE_INIT:	push	di	;@04600
	push	ax	;@04601
	push	bx	;@04602
	push	cx	;@04603
	mov	cx, 0Fh	;@04604
	xor	bx, bx	;@04607
	mov	di, 278h	;@04609
@@1:	mov	word ptr cs:[bx+PACKET_ADDRESSES], di	;@0460C
	add	di, 0D8h	;@04611
	add	bx, 2	;@04615
	loop	@@1	;@04618
	mov	cx, 2	;@0461A
	xor	bx, bx	;@0461D
	mov	di, 0F20h	;@0461F
@@2:	mov	word ptr cs:[bx+BUFFER_ADDRESSES], di	;@04622
	add	di, 1000h	;@04627
	add	bx, 2	;@0462B
	loop	@@2	;@0462E
	pop	cx	;@04630
	pop	bx	;@04631
	pop	ax	;@04632
	pop	di	;@04633
	ret	;@04634

; UNEXPECTED_PACKET_HOOK: an empty routine, called by WAIT_FOR_KERNEL after it traces a packet that
; is neither a request nor an answer (23h). Padding follows, up to PRINT_DECIMAL. (It was named
; PACKET_TABLE_END.)
UNEXPECTED_PACKET_HOOK:	ret	;@04635
	db	0Ah dup (0)	;@04636

; PRINT_DECIMAL, PRINT_HEX_WORD, PRINT_CHAR, PRINT_STRING: console output through DOS (used by
; TRACE_MESSAGE and the start-up and A20 messages): CX in decimal or in hex (with a space after),
; the character AL (function 2), the $-ended string at DRV_STRINGS:DX (function 9).
PRINT_DECIMAL:	push	ax	;@04640
	push	bx	;@04641
	push	cx	;@04642
	push	dx	;@04643
	push	ds	;@04644
	mov	ax, cx	;@04645
	mov	cx, 0FFFFh	;@04647
	push	cx	;@0464A
	mov	cx, 0Ah	;@0464B
@@1:	cmp	ax, cx	;@0464E
	jae	@@2	;@04650
	add	ax, 30h	;@04652
	push	ax	;@04655
	jmp	@@3	;@04656
@@2:	xor	dx, dx	;@04659
	div	cx	;@0465B
	add	dx, 30h	;@0465D
	push	dx	;@04660
	jmp	@@1	;@04661
@@3:	pop	ax	;@04663
	cmp	ax, 0FFFFh	;@04664
	jne	@@4	;@04667
	jmp	@@5	;@04669
@@4:	call	PRINT_CHAR	;@0466C
	jmp	@@3	;@0466F
@@5:	pop	ds	;@04671
	pop	dx	;@04672
	pop	cx	;@04673
	pop	bx	;@04674
	pop	ax	;@04675
	ret	;@04676
; PRINT_HEX_WORD: CX printed as four hex digits and a space (PRINT_CHAR).
PRINT_HEX_WORD:	push	ax	;@04677
	push	bx	;@04678
	push	cx	;@04679
	push	dx	;@0467A
	push	ds	;@0467B
	mov	al, ch	;@0467C
	shr	al, 1	;@0467E
	shr	al, 1	;@04680
	shr	al, 1	;@04682
	shr	al, 1	;@04684
	call	@@1	;@04686
	mov	al, ch	;@04689
	call	@@1	;@0468B
	mov	al, cl	;@0468E
	shr	al, 1	;@04690
	shr	al, 1	;@04692
	shr	al, 1	;@04694
	shr	al, 1	;@04696
	call	@@1	;@04698
	mov	al, cl	;@0469B
	call	@@1	;@0469D
	mov	al, 20h	;@046A0
	call	PRINT_CHAR	;@046A2
	pop	ds	;@046A5
	pop	dx	;@046A6
	pop	cx	;@046A7
	pop	bx	;@046A8
	pop	ax	;@046A9
	ret	;@046AA
@@1:	push	cx	;@046AB
	push	ax	;@046AC
	and	al, 0Fh	;@046AD
	cmp	al, 9	;@046AF
	jg	@@2	;@046B1
	add	al, 30h	;@046B3
	jmp	@@3	;@046B5
@@2:	sub	al, 0Ah	;@046B8
	add	al, 41h	;@046BA
@@3:	call	PRINT_CHAR	;@046BC
	pop	ax	;@046BF
	pop	cx	;@046C0
	ret	;@046C1
; PRINT_CHAR: the character AL printed (DOS function 2).
PRINT_CHAR:	push	ax	;@046C2
	push	bx	;@046C3
	push	cx	;@046C4
	push	dx	;@046C5
	push	ds	;@046C6
	mov	dl, al	;@046C7
	mov	ah, 2	;@046C9
	int	21h	;@046CB
	pop	ds	;@046CD
	pop	dx	;@046CE
	pop	cx	;@046CF
	pop	bx	;@046D0
	pop	ax	;@046D1
	ret	;@046D2
; PRINT_STRING: the $-ended string at DRV_STRINGS:DX printed (DOS function 9). After it, from
; 046E1, unlabeled and not called: the trace file opened. Unless TRACE_FILE_HANDLE is already set,
; the file at DRV_STRINGS:DX is created (function 3Ch, CX as the caller left it); on failure the
; error number is printed, and then stored as the handle.
PRINT_STRING:	push	ds	;@046D3
	push	ax	;@046D4
	mov	ax, seg DRV_STRINGS_START	;@046D5
	mov	ds, ax	;@046D8
	mov	ah, 9	;@046DA
	int	21h	;@046DC
	pop	ax	;@046DE
	pop	ds	;@046DF
	ret	;@046E0
	push	ax	;@046E1
	push	bx	;@046E2
	push	ds	;@046E3
	push	dx	;@046E4
	mov	dx, offset MSG_TRACE_OPENING	;@046E5
	call	PRINT_STRING	;@046E8
	pop	dx	;@046EB
	mov	ax, seg DRV_STRINGS_START	;@046EC
	mov	ds, ax	;@046EF
	mov	ax, word ptr ds:[TRACE_FILE_HANDLE]	;@046F1
	cmp	ax, 0FFFFh	;@046F4
	je	@@1	;@046F7
	push	dx	;@046F9
	mov	dx, offset MSG_TRACE_ALREADY_OPEN	;@046FA
	call	PRINT_STRING	;@046FD
	pop	dx	;@04700
	jmp	@@3	;@04701
@@1:	mov	ax, 3C00h	;@04704
	int	21h	;@04707
	jae	@@2	;@04709
	push	cx	;@0470B
	push	dx	;@0470C
	mov	dx, offset MSG_TRACE_CREATE_ERROR	;@0470D
	call	PRINT_STRING	;@04710
	pop	dx	;@04713
	mov	cx, ax	;@04714
	call	PRINT_HEX_WORD	;@04716
	push	dx	;@04719
	mov	dx, offset MSG_TRACE_NEWLINE	;@0471A
	call	PRINT_STRING	;@0471D
	pop	dx	;@04720
	pop	cx	;@04721
	xor	bx, bx	;@04722
@@2:	mov	word ptr ds:[TRACE_FILE_HANDLE], ax	;@04724
	push	dx	;@04727
	mov	dx, offset MSG_TRACE_OK	;@04728
	call	PRINT_STRING	;@0472B
	pop	dx	;@0472E
@@3:	pop	ds	;@0472F
	pop	bx	;@04730
	pop	ax	;@04731
	ret	;@04732
; TRACE_HEX_WORD: CX written to the trace file as four hex digits and a space (TRACE_FILE_CHAR);
; all registers kept. Not called. (It was named PRINT_HEX_WORD_SPACE.)
TRACE_HEX_WORD:	push	ax	;@04733
	push	bx	;@04734
	push	cx	;@04735
	push	dx	;@04736
	push	ds	;@04737
	mov	al, ch	;@04738
	shr	al, 1	;@0473A
	shr	al, 1	;@0473C
	shr	al, 1	;@0473E
	shr	al, 1	;@04740
	call	TRACE_HEX_DIGIT	;@04742
	mov	al, ch	;@04745
	call	TRACE_HEX_DIGIT	;@04747
	mov	al, cl	;@0474A
	shr	al, 1	;@0474C
	shr	al, 1	;@0474E
	shr	al, 1	;@04750
	shr	al, 1	;@04752
	call	TRACE_HEX_DIGIT	;@04754
	mov	al, cl	;@04757
	call	TRACE_HEX_DIGIT	;@04759
	mov	al, 20h	;@0475C
	call	TRACE_FILE_CHAR	;@0475E
	pop	ds	;@04761
	pop	dx	;@04762
	pop	cx	;@04763
	pop	bx	;@04764
	pop	ax	;@04765
	ret	;@04766
; TRACE_HEX_DIGIT: the low nibble of AL written to the trace file as a hex digit
; (TRACE_FILE_CHAR), for TRACE_HEX_WORD. (It was named PRINT_HEX_DIGIT.)
TRACE_HEX_DIGIT:	push	cx	;@04767
	push	ax	;@04768
	and	al, 0Fh	;@04769
	cmp	al, 9	;@0476B
	jg	@@1	;@0476D
	add	al, 30h	;@0476F
	jmp	@@2	;@04771
@@1:	sub	al, 0Ah	;@04774
	add	al, 41h	;@04776
@@2:	call	TRACE_FILE_CHAR	;@04778
	pop	ax	;@0477B
	pop	cx	;@0477C
	ret	;@0477D
; TRACE_WRITE: CX bytes at DRV_STRINGS:DX written to the trace file (TRACE_FILE_HANDLE).
TRACE_WRITE:	push	ds	;@0477E
	push	ax	;@0477F
	push	bx	;@04780
	push	cx	;@04781
	mov	ax, seg DRV_STRINGS_START	;@04782
	mov	ds, ax	;@04785
	mov	bx, word ptr ds:[TRACE_FILE_HANDLE]	;@04787
	mov	ah, 40h	;@0478B
	int	21h	;@0478D
	pop	cx	;@0478F
	pop	bx	;@04790
	pop	ax	;@04791
	pop	ds	;@04792
	ret	;@04793
; TRACE_FILE_CHAR: the character AL written to the trace file (through TRACE_CHAR_BUFFER).
TRACE_FILE_CHAR:	push	ax	;@04794
	push	cx	;@04795
	push	dx	;@04796
	push	ds	;@04797
	mov	dx, seg DRV_STRINGS_START	;@04798
	mov	ds, dx	;@0479B
	mov	byte ptr ds:[TRACE_CHAR_BUFFER], al	;@0479D
	mov	dx, offset TRACE_CHAR_BUFFER	;@047A0
	mov	cx, 1	;@047A3
	call	TRACE_WRITE	;@047A6
	pop	ds	;@047A9
	pop	dx	;@047AA
	pop	cx	;@047AB
	pop	ax	;@047AC
	ret	;@047AD
; TRACE_FLUSH: the trace file's handle duplicated and the duplicate closed, which makes DOS write
; the file out.
TRACE_FLUSH:	push	ax	;@047AE
	push	bx	;@047AF
	push	ds	;@047B0
	mov	ax, seg DRV_STRINGS_START	;@047B1
	mov	ds, ax	;@047B4
	mov	bx, word ptr ds:[TRACE_FILE_HANDLE]	;@047B6
	mov	ah, 45h	;@047BA
	int	21h	;@047BC
	mov	bx, ax	;@047BE
	mov	ah, 3Eh	;@047C0
	int	21h	;@047C2
	pop	ds	;@047C4
	pop	bx	;@047C5
	pop	ax	;@047C6
	ret	;@047C7
; the module's stamp, the same as at the kernel's end ('$*$*$*', 4, '4', 0, 2, 'PROT KERNEL')
	db	0, 0, 0, 0, 0, 0, 0, 0, '$*$*$*', 4, 34h, 0, 2, 'PROT KERNEL', 0	;@047C8
	db	0, 0, 0, 0, 0, 0, 0, 0, 0, 0

; SHL_32: AX:BX = BX shifted left by AL (AX's input is lost; CX kept). SHL_32_B, SHR_32_B: AX:BX
; shifted left or right by CL. SHR_32: BX shifted right by CL with AX's low bits shifted in, AX
; cleared. The last three destroy CX (CH the count, CL 16 less it).
SHL_32:	push	cx	;@047F0
	mov	cl, al	;@047F1
	mov	ch, al	;@047F3
	mov	ax, bx	;@047F5
	shl	bx, cl	;@047F7
	mov	cl, 10h	;@047F9
	sub	cl, ch	;@047FB
	shr	ax, cl	;@047FD
	pop	cx	;@047FF
	ret	;@04800
; SHL_32_B: AX:BX shifted left by CL (both words).
SHL_32_B:	push	dx	;@04801
	mov	ch, cl	;@04802
	shl	ax, cl	;@04804
	mov	dx, bx	;@04806
	shl	bx, cl	;@04808
	mov	cl, 10h	;@0480A
	sub	cl, ch	;@0480C
	shr	dx, cl	;@0480E
	or	ax, dx	;@04810
	pop	dx	;@04812
	ret	;@04813
; SHR_32: BX shifted right by CL with AX's low bits shifted in; AX cleared.
SHR_32:	mov	ch, cl	;@04814
	shr	bx, cl	;@04816
	mov	cl, 10h	;@04818
	sub	cl, ch	;@0481A
	shl	ax, cl	;@0481C
	or	bx, ax	;@0481E
	xor	ax, ax	;@04820
	ret	;@04822
; SHR_32_B: AX:BX shifted right by CL (both words).
SHR_32_B:	push	dx	;@04823
	mov	ch, cl	;@04824
	shr	bx, cl	;@04826
	mov	dx, ax	;@04828
	shr	ax, cl	;@0482A
	mov	cl, 10h	;@0482C
	sub	cl, ch	;@0482E
	shl	dx, cl	;@04830
	or	bx, dx	;@04832
	pop	dx	;@04834
	ret	;@04835

; LINEAR_TO_SEGMENTED: the linear address AX:BX (below 1 MB) as segment AX and offset BX (0 to
; 0Fh). Two stray rets follow, then, unlabeled and not called (04849 to 048DD): CX written in hex
; to the trace screen (the parameter block's PARAM_TRACE_SCREEN_SEG, at COMM_TRACE_POS, wrapping at
; PARAM_TRACE_SCREEN_END), a character at a time, with a block cursor after the last one.
LINEAR_TO_SEGMENTED:	push	cx	;@04836
	mov	cl, 4	;@04837
	ror	ax, cl	;@04839
	and	ax, 0F000h	;@0483B
	push	bx	;@0483E
	shr	bx, cl	;@0483F
	or	ax, bx	;@04841
	pop	bx	;@04843
	and	bx, 0Fh	;@04844
	pop	cx	;@04847
	ret	;@04848
	ret	;@04849
	ret	;@0484A
@@1:	push	ax	;@0484B
	push	cx	;@0484C
	xor	ah, ah	;@0484D
	mov	al, ch	;@0484F
	shr	al, 1	;@04851
	shr	al, 1	;@04853
	shr	al, 1	;@04855
	shr	al, 1	;@04857
	call	@@2	;@04859
	call	@@5	;@0485C
	mov	al, ch	;@0485F
	call	@@2	;@04861
	call	@@5	;@04864
	mov	al, cl	;@04867
	shr	al, 1	;@04869
	shr	al, 1	;@0486B
	shr	al, 1	;@0486D
	shr	al, 1	;@0486F
	call	@@2	;@04871
	call	@@5	;@04874
	mov	al, cl	;@04877
	call	@@2	;@04879
	call	@@5	;@0487C
	mov	al, 20h	;@0487F
	call	@@5	;@04881
	pop	cx	;@04884
	pop	ax	;@04885
	ret	;@04886
@@2:	and	al, 0Fh	;@04887
	cmp	al, 9	;@04889
	jg	@@3	;@0488B
	add	al, 30h	;@0488D
	jmp	@@4	;@0488F
@@3:	add	al, 37h	;@04892
@@4:	ret	;@04894
@@5:	pushf	;@04895
	push	ds	;@04896
	push	es	;@04897
	push	di	;@04898
	push	bx	;@04899
	mov	bx, seg DRV_DATA_START	;@0489A
	mov	es, bx	;@0489D
	mov	ds, word ptr es:[PARAM_TRACE_SCREEN_SEG]	;@0489F
	mov	bx, word ptr es:[PARAM_TRACE_SCREEN_END]	;@048A4
	mov	es, word ptr es:[COMM_AREA_SEG]	;@048A9
	mov	di, word ptr es:[COMM_TRACE_POS]	;@048AE
	push	ax	;@048B3
	mov	ah, 7	;@048B4
	mov	word ptr [di], ax	;@048B6
	add	di, 2	;@048B8
	cmp	di, bx	;@048BB
	jbe	@@6	;@048BD
	xor	di, di	;@048BF
@@6:	mov	word ptr es:[COMM_TRACE_POS], di	;@048C1
	pop	ax	;@048C6
	cmp	ah, 1	;@048C7
	jne	@@7	;@048CA
	call	@@1	;@048CC
	mov	di, word ptr es:[COMM_TRACE_POS]	;@048CF
@@7:	mov	word ptr [di], 7DBh	;@048D4
	pop	bx	;@048D8
	pop	di	;@048D9
	pop	es	;@048DA
	pop	ds	;@048DB
	popf	;@048DC
	ret	;@048DD
	db	0, 0	;@048DE
DRV_CODE	ends

DRV_START	segment byte public 'CODE'
	assume	cs:DRV_START

; STARTUP_CHECKS: the driver's start-up (FIRST_CALL calls it with AL 2; M1's start with AL 1 when a
; kernel is resident, else 0; AL is kept in CFG_MODE). With AL 0 only the command line is read.
; Otherwise, in order: the machine looked up in MACHINE_DB by its BIOS ROM checksum (or filled in
; from tests), the video adapter and trace screen found, the conflicting disk cache Vcache looked
; for (INT 40h's segment; 'Incompatible program loaded - Vcache'), \CONFIG.286 read, the command
; line read (not for AL 2), both with CONFIG_KEYWORDS into the parameter block, then the CPU (386,
; VCPI, not already in protected mode), XMS and the shadow ROM checked and the settings limited.
; AX is 0 on success, 0Ah on a failed check, or the command line's 1, 2 or FFFFh. ZF is set from
; AX. (It was named CHECK_VCACHE, from one of its checks.)
STARTUP_CHECKS:	push	es	;@0A7E4
	push	ds	;@0A7E5
	push	si	;@0A7E6
	push	ax	;@0A7E7
	call	far ptr SVC_DATA_AREA	;@0A7E8
	mov	word ptr cs:CFG_DATA_PTR+2, dx	;@0A7ED
	mov	word ptr cs:CFG_DATA_PTR, ax	;@0A7F2
	pop	ax	;@0A7F6
	mov	byte ptr cs:CFG_MODE, al	;@0A7F7
	cmp	al, 0	;@0A7FB
	jne	@@1	;@0A7FD
	jmp	@@8	;@0A7FF
@@1:	les	si, dword ptr cs:CFG_DATA_PTR	;@0A802
	call	@@25	;@0A807
	jae	@@2	;@0A80A
	mov	ax, 0Ah	;@0A80C
	jmp	@@12	;@0A80F
@@2:	lds	si, dword ptr cs:CFG_DATA_PTR	;@0A812
	test	word ptr [si+PB_SYSTEM_FLAGS], 64h	;@0A817
	jne	@@3	;@0A81C
	call	@@66	;@0A81E
@@3:	call	@@233	;@0A821
	jb	@@5	;@0A824
	jmp	@@4	;@0A826
MSG_VCACHE_CONFLICT	equ	$
	db	'Incompatible program loaded - Vcache', 0Dh, 0Ah, 24h	;@0A829
@@4:	push	ds	;@0A850
	push	dx	;@0A851
	push	ax	;@0A852
	mov	dx, offset MSG_VCACHE_CONFLICT	;@0A853
	push	cs	;@0A856
	pop	ds	;@0A857
	mov	ah, 9	;@0A858
	int	21h	;@0A85A
	pop	ax	;@0A85C
	pop	dx	;@0A85D
	pop	ds	;@0A85E
	mov	ax, 0Ah	;@0A85F
	jmp	@@12	;@0A862
@@5:	call	@@81	;@0A865
	jae	@@6	;@0A868
	mov	ax, 0Ah	;@0A86A
	jmp	@@12	;@0A86D
@@6:	cmp	byte ptr cs:CFG_MODE, 2	;@0A870
	jne	@@7	;@0A876
	jmp	@@10	;@0A878
@@7:	mov	ax, 1	;@0A87B
@@8:	call	@@100	;@0A87E
	cmp	ax, 0	;@0A881
	je	@@9	;@0A884
	jmp	short @@12	;@0A886
	jmp	@@10	;@0A888
@@9:	cmp	byte ptr cs:CFG_MODE, 0	;@0A88B
	jne	@@10	;@0A891
	jmp	short @@12	;@0A893
@@10:	call	@@13	;@0A895
	jae	@@11	;@0A898
	mov	ax, 0Ah	;@0A89A
	jmp	@@12	;@0A89D
@@11:	xor	ax, ax	;@0A8A0
	call	@@116	;@0A8A2
@@12:	push	ax	;@0A8A5
	lds	si, dword ptr cs:CFG_DATA_PTR	;@0A8A6
	mov	al, byte ptr [si+PB_QUIET]	;@0A8AB
	mov	byte ptr cs:CFG_QUIET, al	;@0A8AF
	pop	ax	;@0A8B3
	or	ax, ax	;@0A8B4
	pop	si	;@0A8B6
	pop	ds	;@0A8B7
	pop	es	;@0A8B8
	ret	;@0A8B9
@@13:	push	ax	;@0A8BA
	push	es	;@0A8BB
	push	si	;@0A8BC
	les	si, dword ptr cs:CFG_DATA_PTR	;@0A8BD
	call	@@18	;@0A8C2
	jb	@@16	;@0A8C5
	push	es	;@0A8C7
	mov	ax, seg COMM_SEG_START	;@0A8C8
	mov	es, ax	;@0A8CB
	mov	ax, word ptr es:[VCPI_ENTRY_SELECTOR]	;@0A8CD
	pop	es	;@0A8D1
	cmp	ax, 0	;@0A8D2
	jne	@@14	;@0A8D5
	call	@@61	;@0A8D7
	jb	@@16	;@0A8DA
	call	@@59	;@0A8DC
	call	@@17	;@0A8DF
	test	word ptr es:[si+PB_SYSTEM_FLAGS], 64h	;@0A8E2
	jne	@@14	;@0A8E8
	call	@@64	;@0A8EA
@@14:	clc	;@0A8ED
@@15:	pop	si	;@0A8EE
	pop	es	;@0A8EF
	pop	ax	;@0A8F0
	ret	;@0A8F1
@@16:	stc	;@0A8F2
	jmp	@@15	;@0A8F3
@@17:	ret	;@0A8F5
@@18:	push	ds	;@0A8F6
	push	cs	;@0A8F7
	pop	ds	;@0A8F8
	push	sp	;@0A8F9
	pop	ax	;@0A8FA
	cmp	ax, sp	;@0A8FB
	je	@@19	;@0A8FD
	jmp	@@23	;@0A8FF
@@19:	call	@@272	;@0A902
	cmp	ah, 0	;@0A905
	jne	@@20	;@0A908
	mov	byte ptr es:[si+PB_CPU_386], 1	;@0A90A
	push	es	;@0A90F
	mov	ax, seg COMM_SEG_START	;@0A910
	mov	es, ax	;@0A913
	mov	word ptr es:[VCPI_ENTRY_SELECTOR], 128h	;@0A915
	pop	es	;@0A91C
	jmp	@@22	;@0A91D
@@20:	push	es	;@0A920
	mov	ax, seg COMM_SEG_START	;@0A921
	mov	es, ax	;@0A924
	mov	word ptr es:[VCPI_ENTRY_SELECTOR], 0	;@0A926
	pop	es	;@0A92D
	sidt	fword ptr cs:CFG_IDTR	;@0A92E
	mov	al, byte ptr cs:CFG_IDTR+5	;@0A934
	cbw	;@0A938
	cmp	ax, 0	;@0A939
	jne	@@21	;@0A93C
	mov	byte ptr es:[si+PB_CPU_386], 1	;@0A93E
	jmp	@@22	;@0A943
@@21:	mov	byte ptr es:[si+PB_CPU_386], 0	;@0A946
@@22:	clc	;@0A94B
	jmp	short @@24	;@0A94C
@@23:	stc	;@0A94E
@@24:	pop	ds	;@0A94F
	ret	;@0A950
@@25:	push	bx	;@0A951
	push	dx	;@0A952
	push	si	;@0A953
	push	di	;@0A954
	call	@@57	;@0A955
	lea	si, [si+PB_MACHINE]	;@0A958
	cmp	dx, word ptr es:[si+MR_KEY]	;@0A95B
	je	@@26	;@0A95F
	jmp	@@28	;@0A961
@@26:	cmp	bx, word ptr es:[si+MR_KEY+2]	;@0A964
	je	@@27	;@0A968
	jmp	@@28	;@0A96A
@@27:	clc	;@0A96D
	jmp	short @@30	;@0A96E
@@28:	mov	di, si	;@0A970
	call	far ptr FIND_MACHINE	;@0A972
	cmc	;@0A977
	jae	@@30	;@0A978
	call	@@272	;@0A97A
	cmp	ah, 0	;@0A97D
	jne	@@29	;@0A980
	mov	byte ptr es:[si+MR_A20_ON], 7	;@0A982
	mov	byte ptr es:[si+MR_A20_OFF], 7	;@0A986
	mov	byte ptr es:[si+MR_BYTE_2], 4	;@0A98B
	mov	word ptr es:[si+MR_BYTE_3], 0	;@0A990
	mov	word ptr es:[si+MR_FLAGS], 0	;@0A996
	clc	;@0A99C
	jmp	@@30	;@0A99D
@@29:	call	@@31	;@0A9A0
	cmc	;@0A9A3
	jae	@@30	;@0A9A4
	sub	sp, 4	;@0A9A6
	push	bp	;@0A9A9
	mov	bp, sp	;@0A9AA
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@0A9AC
	mov	word ptr [bp+TM_NUMBER], 5Ah	;@0A9B1
	pop	bp	;@0A9B6
	call	far ptr TRACE_MESSAGE	;@0A9B7
	add	sp, 4	;@0A9BC
	stc	;@0A9BF
@@30:	pop	di	;@0A9C0
	pop	si	;@0A9C1
	pop	dx	;@0A9C2
	pop	bx	;@0A9C3
	ret	;@0A9C4
@@31:	push	dx	;@0A9C5
	push	bx	;@0A9C6
	call	@@48	;@0A9C7
	jae	@@34	;@0A9CA
	mov	byte ptr es:[si+MR_A20_ON], 3	;@0A9CC
	mov	byte ptr es:[si+MR_A20_OFF], 3	;@0A9D0
	call	@@41	;@0A9D5
	jae	@@32	;@0A9D8
	mov	byte ptr es:[si+MR_BYTE_2], 4	;@0A9DA
	jmp	@@33	;@0A9DF
@@32:	mov	byte ptr es:[si+MR_BYTE_2], 2	;@0A9E2
@@33:	jmp	@@37	;@0A9E7
@@34:	call	@@53	;@0A9EA
	jae	@@35	;@0A9ED
	mov	byte ptr es:[si+MR_A20_ON], 2	;@0A9EF
	mov	byte ptr es:[si+MR_A20_OFF], 2	;@0A9F3
	mov	byte ptr es:[si+MR_BYTE_2], 3	;@0A9F8
	or	word ptr es:[si+MR_FLAGS], 8	;@0A9FD
	jmp	@@39	;@0AA02
@@35:	call	@@49	;@0AA05
	jae	@@36	;@0AA08
	mov	byte ptr es:[si+MR_A20_ON], 1	;@0AA0A
	mov	byte ptr es:[si+MR_A20_OFF], 1	;@0AA0E
	mov	byte ptr es:[si+MR_BYTE_2], 3	;@0AA13
	jmp	@@39	;@0AA18
@@36:	call	@@41	;@0AA1B
	jae	@@38	;@0AA1E
	mov	byte ptr es:[si+MR_A20_ON], 2	;@0AA20
	mov	byte ptr es:[si+MR_A20_OFF], 2	;@0AA24
	mov	byte ptr es:[si+MR_BYTE_2], 4	;@0AA29
	mov	word ptr es:[si+MR_BYTE_3], 0	;@0AA2E
	mov	word ptr es:[si+MR_FLAGS], 0	;@0AA34
@@37:	pop	bx	;@0AA3A
	pop	dx	;@0AA3B
	mov	word ptr es:[si+MR_KEY], dx	;@0AA3C
	mov	word ptr es:[si+MR_KEY+2], bx	;@0AA40
	stc	;@0AA44
	ret	;@0AA45
@@38:	pop	dx	;@0AA46
	pop	bx	;@0AA47
	clc	;@0AA48
	ret	;@0AA49
@@39:	call	@@41	;@0AA4A
	jae	@@40	;@0AA4D
	mov	byte ptr es:[si+MR_BYTE_2], 4	;@0AA4F
@@40:	stc	;@0AA54
	jmp	@@37	;@0AA55
@@41:	push	ax	;@0AA57
	sidt	fword ptr cs:CFG_IDTR	;@0AA58
	mov	al, byte ptr cs:CFG_IDTR+5	;@0AA5E
	cbw	;@0AA62
	cmp	ax, 0	;@0AA63
	jne	@@42	;@0AA66
	jmp	short @@43	;@0AA68
	jmp	@@43	;@0AA6A
@@42:	jmp	short @@44	;@0AA6D
@@43:	stc	;@0AA6F
	jmp	short @@45	;@0AA70
@@44:	clc	;@0AA72
@@45:	pop	ax	;@0AA73
	ret	;@0AA74
	push	sp	;@0AA75
	pop	ax	;@0AA76
	cmp	ax, sp	;@0AA77
	je	@@46	;@0AA79
	stc	;@0AA7B
	jmp	@@47	;@0AA7C
@@46:	clc	;@0AA7F
@@47:	ret	;@0AA80
@@48:	push	ax	;@0AA81
	mov	ax, 0C300h	;@0AA82
	stc	;@0AA85
	int	15h	;@0AA86
	cmc	;@0AA88
	pop	ax	;@0AA89
	ret	;@0AA8A
@@49:	push	es	;@0AA8B
	push	ax	;@0AA8C
	mov	ax, 0F000h	;@0AA8D
	mov	es, ax	;@0AA90
	mov	ax, word ptr es:[BIOS_ROM_HP_ID]	;@0AA92
	cmp	ax, 5048h	;@0AA96
	je	@@50	;@0AA99
	clc	;@0AA9B
	jmp	@@52	;@0AA9C
@@50:	mov	al, byte ptr es:[BIOS_ROM_HP_MODEL]	;@0AA9F
	cmp	al, 41h	;@0AAA3
	jbe	@@51	;@0AAA5
	stc	;@0AAA7
	jmp	@@52	;@0AAA8
@@51:	clc	;@0AAAB
@@52:	pop	ax	;@0AAAC
	pop	es	;@0AAAD
	ret	;@0AAAE
@@53:	push	es	;@0AAAF
	push	ax	;@0AAB0
	mov	ax, 0F000h	;@0AAB1
	mov	es, ax	;@0AAB4
	mov	ax, word ptr es:[BIOS_ROM_HP_ID]	;@0AAB6
	cmp	ax, 5048h	;@0AABA
	je	@@54	;@0AABD
	clc	;@0AABF
	jmp	@@56	;@0AAC0
@@54:	mov	al, byte ptr es:[BIOS_ROM_HP_MODEL]	;@0AAC3
	cmp	al, 41h	;@0AAC7
	jne	@@55	;@0AAC9
	stc	;@0AACB
	jmp	@@56	;@0AACC
@@55:	clc	;@0AACF
@@56:	pop	ax	;@0AAD0
	pop	es	;@0AAD1
	ret	;@0AAD2
@@57:	push	ax	;@0AAD3
	push	cx	;@0AAD4
	push	ds	;@0AAD5
	push	si	;@0AAD6
	mov	cx, 4000h	;@0AAD7
	mov	ax, 0F000h	;@0AADA
	mov	ds, ax	;@0AADD
	mov	si, 8000h	;@0AADF
	xor	bx, bx	;@0AAE2
	xor	dx, dx	;@0AAE4
	cld	;@0AAE6
@@58:	lodsw	;@0AAE7
	rol	dx, 1	;@0AAE8
	rcl	bx, 1	;@0AAEA
	add	dx, ax	;@0AAEC
	adc	bx, 0	;@0AAEE
	loop	@@58	;@0AAF1
	pop	si	;@0AAF3
	pop	ds	;@0AAF4
	pop	cx	;@0AAF5
	pop	ax	;@0AAF6
	ret	;@0AAF7
@@59:	push	ax	;@0AAF8
	mov	ax, 4300h	;@0AAF9
	int	2Fh	;@0AAFC
	cmp	al, 80h	;@0AAFE
	jne	@@60	;@0AB00
	mov	byte ptr es:[si+PB_MACHINE+MR_A20_ON], 5	;@0AB02
	mov	byte ptr es:[si+PB_MACHINE+MR_A20_OFF], 5	;@0AB07
	or	word ptr es:[si+PB_SYSTEM_FLAGS], 10h	;@0AB0C
@@60:	pop	ax	;@0AB11
	ret	;@0AB12
@@61:	smsw	ax	;@0AB13
	test	ax, 1	;@0AB16
	je	@@62	;@0AB19
	sub	sp, 4	;@0AB1B
	push	bp	;@0AB1E
	mov	bp, sp	;@0AB1F
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@0AB21
	mov	word ptr [bp+TM_NUMBER], 5Dh	;@0AB26
	pop	bp	;@0AB2B
	call	far ptr TRACE_MESSAGE	;@0AB2C
	add	sp, 4	;@0AB31
	stc	;@0AB34
	jmp	@@63	;@0AB35
@@62:	clc	;@0AB38
@@63:	ret	;@0AB39
@@64:	push	es	;@0AB3A
	push	ax	;@0AB3B
	push	bx	;@0AB3C
	push	cx	;@0AB3D
	push	si	;@0AB3E
	pushf	;@0AB3F
	cli	;@0AB40
	mov	ax, 0F000h	;@0AB41
	mov	es, ax	;@0AB44
	mov	bx, word ptr es:[BIOS_ROM_TAIL]	;@0AB46
	mov	ax, word ptr es:[CACHE_FLUSH_READ_1]	;@0AB4B
	mov	ax, word ptr es:[CACHE_FLUSH_READ_2]	;@0AB4F
	mov	ax, word ptr es:[CACHE_FLUSH_READ_1]	;@0AB53
	mov	ax, word ptr es:[CACHE_FLUSH_READ_2]	;@0AB57
	mov	ax, word ptr es:[BIOS_ROM_TAIL]	;@0AB5B
	cmp	ax, bx	;@0AB5F
	je	@@65	;@0AB61
	les	si, dword ptr cs:CFG_DATA_PTR	;@0AB63
	mov	byte ptr es:[si+PB_MACHINE+MR_BYTE_2], 5	;@0AB68
@@65:	popf	;@0AB6D
	pop	si	;@0AB6E
	pop	cx	;@0AB6F
	pop	bx	;@0AB70
	pop	ax	;@0AB71
	pop	es	;@0AB72
	ret	;@0AB73
@@66:	push	ax	;@0AB74
	push	bx	;@0AB75
	push	ds	;@0AB76
	push	si	;@0AB77
	int	11h	;@0AB78
	and	al, 30h	;@0AB7A
	lds	si, dword ptr cs:CFG_DATA_PTR	;@0AB7C
	cmp	al, 30h	;@0AB81
	jne	@@67	;@0AB83
	mov	word ptr [si+PB_VIDEO_KIND], 1	;@0AB85
	mov	word ptr [si+PB_TRACE_SCREEN_SEG], 0B000h	;@0AB8A
	mov	word ptr [si+PB_TRACE_SCREEN_HI], 0B0h	;@0AB90
	mov	word ptr [si+PB_TRACE_SCREEN_END], 3FFh	;@0AB96
	jmp	@@68	;@0AB9C
@@67:	mov	word ptr [si+PB_VIDEO_KIND], 2	;@0AB9F
	mov	word ptr [si+PB_TRACE_SCREEN_SEG], 0B800h	;@0ABA4
	mov	word ptr [si+PB_TRACE_SCREEN_HI], 0B8h	;@0ABAA
	mov	word ptr [si+PB_TRACE_SCREEN_END], 0FFFh	;@0ABB0
@@68:	mov	ah, 12h	;@0ABB6
	mov	bl, 10h	;@0ABB8
	int	10h	;@0ABBA
	cmp	bl, 10h	;@0ABBC
	je	@@69	;@0ABBF
	or	word ptr [si+PB_VIDEO_KIND], 4	;@0ABC1
@@69:	call	@@71	;@0ABC5
	cmp	ax, 0	;@0ABC8
	je	@@70	;@0ABCB
	or	word ptr [si+PB_VIDEO_KIND], 8	;@0ABCD
@@70:	pop	si	;@0ABD1
	pop	ds	;@0ABD2
	pop	bx	;@0ABD3
	pop	ax	;@0ABD4
	ret	;@0ABD5
@@71:	push	si	;@0ABD6
	push	di	;@0ABD7
	mov	ah, 0Fh	;@0ABD8
	int	10h	;@0ABDA
	cmp	al, 7	;@0ABDC
	je	@@72	;@0ABDE
	jmp	@@79	;@0ABE0
@@72:	mov	dx, 3BAh	;@0ABE3
	mov	cx, 64h	;@0ABE6
@@73:	in	al, dx	;@0ABE9
	and	al, 70h	;@0ABEA
	cmp	al, 50h	;@0ABEC
	jne	@@74	;@0ABEE
	loop	@@73	;@0ABF0
	mov	ax, 0DEh	;@0ABF2
	jmp	@@80	;@0ABF5
@@74:	mov	cx, 64h	;@0ABF8
@@75:	in	al, dx	;@0ABFB
	and	al, 70h	;@0ABFC
	cmp	al, 10h	;@0ABFE
	jne	@@76	;@0AC00
	loop	@@75	;@0AC02
	mov	ax, 70h	;@0AC04
	jmp	@@80	;@0AC07
@@76:	xor	bl, bl	;@0AC0A
	in	al, dx	;@0AC0C
	and	al, 80h	;@0AC0D
	mov	ah, al	;@0AC0F
	mov	cx, 8000h	;@0AC11
@@77:	in	al, dx	;@0AC14
	and	al, 80h	;@0AC15
	cmp	ah, al	;@0AC17
	je	@@78	;@0AC19
	inc	bl	;@0AC1B
	cmp	bl, 14h	;@0AC1D
	jbe	@@78	;@0AC20
	mov	ax, 66h	;@0AC22
	jmp	@@80	;@0AC25
@@78:	loop	@@77	;@0AC28
@@79:	xor	ax, ax	;@0AC2A
@@80:	pop	di	;@0AC2C
	pop	si	;@0AC2D
	ret	;@0AC2E
@@81:	push	ax	;@0AC2F
	push	bx	;@0AC30
	call	@@84	;@0AC31
	jae	@@82	;@0AC34
	clc	;@0AC36
	jmp	@@83	;@0AC37
@@82:	call	@@89	;@0AC3A
	pushf	;@0AC3D
	mov	bx, ax	;@0AC3E
	mov	ah, 3Eh	;@0AC40
	int	21h	;@0AC42
	popf	;@0AC44
@@83:	pop	bx	;@0AC45
	pop	ax	;@0AC46
	ret	;@0AC47
@@84:	push	ds	;@0AC48
	push	es	;@0AC49
	push	di	;@0AC4A
	push	si	;@0AC4B
	push	bx	;@0AC4C
	push	cx	;@0AC4D
	push	dx	;@0AC4E
	mov	ah, 62h	;@0AC4F
	int	21h	;@0AC51
	mov	es, bx	;@0AC53
	mov	ax, word ptr es:[PSP_ENVIRONMENT]	;@0AC55
	mov	es, ax	;@0AC59
	xor	di, di	;@0AC5B
	push	cs	;@0AC5D
	pop	ds	;@0AC5E
@@85:	push	di	;@0AC5F
	mov	cx, 4	;@0AC60
	mov	si, offset AIA_ENV_NAME	; 'AIA=' (M1, DRV_START:510h)	;@0AC63
	repe cmpsb	;@0AC66
	pop	ax	;@0AC68
	cmp	cx, 0	;@0AC69
	jne	@@86	;@0AC6C
	push	es	;@0AC6E
	pop	ds	;@0AC6F
	mov	dx, di	;@0AC70
	mov	al, 0	;@0AC72
	mov	ah, 3Dh	;@0AC74
	int	21h	;@0AC76
	jmp	@@88	;@0AC78
@@86:	mov	di, ax	;@0AC7B
	xor	al, al	;@0AC7D
	mov	cx, 0FFFFh	;@0AC7F
	repne scasb	;@0AC82
	mov	al, byte ptr es:[di]	;@0AC84
	cmp	al, 0	;@0AC87
	je	@@87	;@0AC89
	jmp	@@85	;@0AC8B
@@87:	push	cs	;@0AC8D
	pop	ds	;@0AC8E
	mov	dx, offset CONFIG_FILE_NAME	;@0AC8F
	mov	ah, 3Dh	;@0AC92
	int	21h	;@0AC94
	jmp	@@88	;@0AC96
	db	0F8h	; clc	;@0AC99
@@88:	pop	dx	;@0AC9A
	pop	cx	;@0AC9B
	pop	bx	;@0AC9C
	pop	si	;@0AC9D
	pop	di	;@0AC9E
	pop	es	;@0AC9F
	pop	ds	;@0ACA0
	ret	;@0ACA1
CONFIG_FILE_NAME	equ	$
	db	'\CONFIG.286', 0	;@0ACA2
; CONFIG_READ_CHAR: called through DI by @@89: one byte read from the file BX (DOS function 3Fh) to
; CFG_TOKEN; CFG_TOKEN is then FEh on a DOS error, FFh at the end of the file.
CONFIG_READ_CHAR	equ	$
	push	ax	;@0ACAE
	push	bx	;@0ACAF
	push	cx	;@0ACB0
	push	dx	;@0ACB1
	mov	dx, offset CFG_TOKEN	;@0ACB2
	mov	cx, 1	;@0ACB5
	mov	ah, 3Fh	;@0ACB8
	int	21h	;@0ACBA
	jae	@@rc1	;@0ACBC
	mov	byte ptr ds:CFG_TOKEN, 0FEh	;@0ACBE
	jmp	@@rc2	;@0ACC3
@@rc1:	cmp	ax, 0	;@0ACC6
	jne	@@rc2	;@0ACC9
	mov	byte ptr ds:CFG_TOKEN, 0FFh	;@0ACCB
@@rc2:	pop	dx	;@0ACD0
	pop	cx	;@0ACD1
	pop	bx	;@0ACD2
	pop	ax	;@0ACD3
	ret	;@0ACD4
@@89:	push	ax	;@0ACD5
	push	bx	;@0ACD6
	push	cx	;@0ACD7
	push	dx	;@0ACD8
	push	si	;@0ACD9
	push	di	;@0ACDA
	push	es	;@0ACDB
	push	ds	;@0ACDC
	mov	di, offset CONFIG_READ_CHAR	;@0ACDD
	mov	bx, ax	;@0ACE0
	push	cs	;@0ACE2
	pop	ds	;@0ACE3
	mov	byte ptr cs:CFG_TOKEN, 0	;@0ACE4
@@90:	call	di	;@0ACEA
	cmp	byte ptr cs:CFG_TOKEN, 0FEh	;@0ACEC
	jb	@@91	;@0ACF2
	jmp	@@98	;@0ACF4
@@91:	mov	si, offset CFG_CHAR	;@0ACF7
	call	@@122	;@0ACFA
	cmp	byte ptr cs:CFG_TOKEN, 0FEh	;@0ACFD
	jb	@@92	;@0AD03
	jmp	@@98	;@0AD05
@@92:	cmp	byte ptr cs:CFG_CHAR, 23h	;@0AD08
	je	@@95	;@0AD0E
	cmp	byte ptr cs:CFG_TOKEN, 0FFh	;@0AD10
	jne	@@93	;@0AD16
	push	ax	;@0AD18
	mov	ax, offset CFG_CHAR	;@0AD19
	push	ds	;@0AD1C
	push	ax	;@0AD1D
	sub	sp, 4	;@0AD1E
	push	bp	;@0AD21
	mov	bp, sp	;@0AD22
	mov	word ptr [bp+TM_ARG_BYTES], 4	;@0AD24
	mov	word ptr [bp+TM_NUMBER], 5	;@0AD29
	pop	bp	;@0AD2E
	call	far ptr TRACE_MESSAGE	;@0AD2F
	add	sp, 8	;@0AD34
	pop	ax	;@0AD37
	mov	byte ptr cs:CFG_TOKEN, 0FEh	;@0AD38
	jmp	@@98	;@0AD3E
@@93:	mov	si, offset CFG_LINE_2	;@0AD41
	call	@@122	;@0AD44
	cmp	byte ptr cs:CFG_TOKEN, 0FEh	;@0AD47
	jne	@@94	;@0AD4D
	jmp	@@98	;@0AD4F
@@94:	call	@@190	;@0AD52
	jae	@@95	;@0AD55
	mov	byte ptr cs:CFG_TOKEN, 0FEh	;@0AD57
	jmp	@@98	;@0AD5D
@@95:	cmp	byte ptr cs:CFG_TOKEN, 0Ah	;@0AD60
	je	@@97	;@0AD66
	call	di	;@0AD68
	cmp	byte ptr cs:CFG_TOKEN, 0FEh	;@0AD6A
	jb	@@96	;@0AD70
	jmp	@@98	;@0AD72
@@96:	jmp	@@95	;@0AD75
@@97:	jmp	@@90	;@0AD77
@@98:	clc	;@0AD7A
	cmp	byte ptr cs:CFG_TOKEN, 0FEh	;@0AD7B
	jne	@@99	;@0AD81
	stc	;@0AD83
@@99:	pop	ds	;@0AD84
	pop	es	;@0AD85
	pop	di	;@0AD86
	pop	si	;@0AD87
	pop	dx	;@0AD88
	pop	cx	;@0AD89
	pop	bx	;@0AD8A
	pop	ax	;@0AD8B
	ret	;@0AD8C
@@100:	push	ds	;@0AD8D
	push	si	;@0AD8E
	push	di	;@0AD8F
	push	cs	;@0AD90
	pop	ds	;@0AD91
	call	@@115	;@0AD92
	mov	di, offset CFG_NEXT_TOKEN	;@0AD95
@@101:	call	di	;@0AD98
	cmp	byte ptr cs:CFG_TOKEN, 0FEh	;@0AD9A
	jne	@@102	;@0ADA0
	mov	ax, 1	;@0ADA2
	jmp	@@114	;@0ADA5
@@102:	cmp	byte ptr cs:CFG_TOKEN, 0FFh	;@0ADA8
	jne	@@103	;@0ADAE
	xor	ax, ax	;@0ADB0
	jmp	@@114	;@0ADB2
@@103:	mov	si, offset CFG_CHAR	;@0ADB5
	call	@@122	;@0ADB8
	cmp	byte ptr cs:CFG_CHAR, 0	;@0ADBB
	jne	@@104	;@0ADC1
	xor	ax, ax	;@0ADC3
	jmp	@@114	;@0ADC5
@@104:	cmp	byte ptr cs:CFG_TOKEN, 0FEh	;@0ADC8
	jne	@@105	;@0ADCE
	mov	ax, 1	;@0ADD0
	jmp	@@114	;@0ADD3
@@105:	mov	si, offset CONFIG_OPTIONS	;@0ADD6
	call	@@212	;@0ADD9
	cmp	bx, 1	;@0ADDC
	jne	@@108	;@0ADDF
	cmp	byte ptr [si+CO_KIND], 0Ch	;@0ADE1
	jne	@@106	;@0ADE5
	mov	ax, 0FFFFh	;@0ADE7
	jmp	@@114	;@0ADEA
	jmp	@@108	;@0ADED
@@106:	cmp	byte ptr [si+CO_KIND], 0Dh	;@0ADF0
	jne	@@107	;@0ADF4
	call	@@252	;@0ADF6
	mov	ax, 2	;@0ADF9
	jmp	@@114	;@0ADFC
	jmp	@@108	;@0ADFF
@@107:	nop	;@0AE02
@@108:	cmp	bx, -1	;@0AE03
	jne	@@109	;@0AE06
	mov	ax, 1	;@0AE08
	jmp	@@114	;@0AE0B
@@109:	cmp	byte ptr cs:CFG_TOKEN, 0FFh	;@0AE0E
	jne	@@111	;@0AE14
	mov	al, byte ptr cs:CFG_CHAR	;@0AE16
	cmp	al, 0	;@0AE1A
	jne	@@110	;@0AE1C
	xor	ax, ax	;@0AE1E
	jmp	@@114	;@0AE20
@@110:	push	ax	;@0AE23
	mov	ax, offset CFG_CHAR	;@0AE24
	push	ds	;@0AE27
	push	ax	;@0AE28
	sub	sp, 4	;@0AE29
	push	bp	;@0AE2C
	mov	bp, sp	;@0AE2D
	mov	word ptr [bp+TM_ARG_BYTES], 4	;@0AE2F
	mov	word ptr [bp+TM_NUMBER], 5	;@0AE34
	pop	bp	;@0AE39
	call	far ptr TRACE_MESSAGE	;@0AE3A
	add	sp, 8	;@0AE3F
	pop	ax	;@0AE42
	mov	ax, 1	;@0AE43
	jmp	@@114	;@0AE46
@@111:	mov	si, offset CFG_LINE_2	;@0AE49
	call	@@122	;@0AE4C
	cmp	byte ptr cs:CFG_TOKEN, 0FEh	;@0AE4F
	jne	@@112	;@0AE55
	mov	ax, 1	;@0AE57
	jmp	@@114	;@0AE5A
@@112:	call	@@190	;@0AE5D
	jae	@@113	;@0AE60
	mov	ax, 1	;@0AE62
	jmp	@@114	;@0AE65
@@113:	jmp	@@101	;@0AE68
@@114:	pop	di	;@0AE6B
	pop	si	;@0AE6C
	pop	ds	;@0AE6D
	ret	;@0AE6E
@@115:	push	ds	;@0AE6F
	push	es	;@0AE70
	push	ax	;@0AE71
	push	bx	;@0AE72
	push	cx	;@0AE73
	mov	ah, 62h	;@0AE74
	int	21h	;@0AE76
	mov	es, bx	;@0AE78
	mov	word ptr cs:CMDLINE_SEG, bx	;@0AE7A
	mov	word ptr cs:CMDLINE_POS, 81h	;@0AE7F
	xor	ch, ch	;@0AE86
	mov	cl, byte ptr es:[PSP_COMMAND_TAIL]	;@0AE88
	mov	word ptr cs:CMDLINE_LEFT, cx	;@0AE8D
	pop	cx	;@0AE92
	pop	bx	;@0AE93
	pop	ax	;@0AE94
	pop	es	;@0AE95
	pop	ds	;@0AE96
	ret	;@0AE97
@@116:	push	es	;@0AE98
	push	si	;@0AE99
	les	si, dword ptr cs:CFG_DATA_PTR	;@0AE9A
	cmp	word ptr es:[si+PB_WORD_6A], 1FFFh	;@0AE9F
	jbe	@@117	;@0AEA5
	mov	word ptr es:[si+PB_WORD_6A], 1FFFh	;@0AEA7
@@117:	cmp	word ptr es:[si+PB_LOW_MEM_KB], 0	;@0AEAD
	jbe	@@118	;@0AEB2
	mov	byte ptr es:[si+PB_LOAD_HIGH], 1	;@0AEB4
@@118:	cmp	byte ptr es:[si+PB_CPU_386], 1	;@0AEB9
	jne	@@119	;@0AEBE
	mov	byte ptr es:[si+PB_MACHINE+MR_BYTE_2], 4	;@0AEC0
@@119:	pop	si	;@0AEC5
	pop	es	;@0AEC6
	ret	;@0AEC7
CFG_NEXT_TOKEN	equ	$
	push	es	;@0AEC8
	push	ax	;@0AEC9
	push	bx	;@0AECA
	cmp	word ptr cs:CMDLINE_LEFT, 0	;@0AECB
	jne	@@120	;@0AED1
	mov	byte ptr cs:CFG_TOKEN, 0FFh	;@0AED3
	jmp	@@121	;@0AED9
@@120:	dec	word ptr cs:CMDLINE_LEFT	;@0AEDC
	mov	es, word ptr cs:CMDLINE_SEG	;@0AEE1
	mov	bx, word ptr cs:CMDLINE_POS	;@0AEE6
	mov	al, byte ptr es:[bx]	;@0AEEB
	mov	byte ptr cs:CFG_TOKEN, al	;@0AEEE
	inc	word ptr cs:CMDLINE_POS	;@0AEF2
@@121:	pop	bx	;@0AEF7
	pop	ax	;@0AEF8
	pop	es	;@0AEF9
	ret	;@0AEFA
@@122:	push	ax	;@0AEFB
	push	bx	;@0AEFC
	push	cx	;@0AEFD
	push	dx	;@0AEFE
	push	si	;@0AEFF
	mov	cx, 0C8h	;@0AF00
@@123:	cmp	byte ptr cs:CFG_TOKEN, 20h	;@0AF03
	ja	@@124	;@0AF09
	call	di	;@0AF0B
	jmp	@@123	;@0AF0D
@@124:	cmp	byte ptr cs:CFG_TOKEN, 3Dh	;@0AF0F
	jne	@@125	;@0AF15
	call	di	;@0AF17
	jmp	@@123	;@0AF19
@@125:	cmp	byte ptr cs:CFG_TOKEN, 2Dh	;@0AF1B
	jne	@@126	;@0AF21
	call	di	;@0AF23
	jmp	@@123	;@0AF25
@@126:	cmp	byte ptr cs:CFG_TOKEN, 2Fh	;@0AF27
	jne	@@127	;@0AF2D
	call	di	;@0AF2F
	jmp	@@123	;@0AF31
@@127:	mov	al, byte ptr cs:CFG_TOKEN	;@0AF33
	cmp	al, 0FEh	;@0AF37
	jae	@@132	;@0AF39
	cmp	al, 3Dh	;@0AF3B
	jne	@@128	;@0AF3D
	jmp	@@132	;@0AF3F
@@128:	cmp	al, 20h	;@0AF42
	ja	@@129	;@0AF44
	jmp	@@132	;@0AF46
@@129:	cmp	al, 61h	;@0AF49
	jb	@@130	;@0AF4B
	cmp	al, 7Ah	;@0AF4D
	ja	@@130	;@0AF4F
	sub	al, 20h	;@0AF51
@@130:	mov	byte ptr [si], al	;@0AF53
	inc	si	;@0AF55
	dec	cx	;@0AF56
	cmp	cx, 0	;@0AF57
	jne	@@131	;@0AF5A
	mov	byte ptr cs:CFG_TOKEN, 0FEh	;@0AF5C
	jmp	@@132	;@0AF62
@@131:	call	di	;@0AF65
	jmp	@@127	;@0AF67
@@132:	mov	byte ptr [si], 0	;@0AF69
	pop	si	;@0AF6C
	pop	dx	;@0AF6D
	pop	cx	;@0AF6E
	pop	bx	;@0AF6F
	pop	ax	;@0AF70
	ret	;@0AF71
@@133:	push	si	;@0AF72
	push	ax	;@0AF73
@@134:	mov	al, byte ptr [si]	;@0AF74
	inc	si	;@0AF76
	mov	ah, al	;@0AF77
	mov	al, byte ptr [di]	;@0AF79
	inc	di	;@0AF7B
	cmp	ah, al	;@0AF7C
	jne	@@135	;@0AF7E
	cmp	al, 0	;@0AF80
	jne	@@134	;@0AF82
@@135:	pop	ax	;@0AF84
	pop	si	;@0AF85
	ret	;@0AF86
@@136:	push	si	;@0AF87
	push	ax	;@0AF88
	push	dx	;@0AF89
	push	cx	;@0AF8A
	mov	si, offset CFG_LINE_2	;@0AF8B
	xor	bx, bx	;@0AF8E
	xor	dx, dx	;@0AF90
	mov	cx, 0Ah	;@0AF92
	cld	;@0AF95
@@137:	lodsb	;@0AF96
	cmp	al, 0	;@0AF97
	jne	@@139	;@0AF99
	clc	;@0AF9B
	cmp	dx, 0	;@0AF9C
	je	@@138	;@0AF9F
	push	ax	;@0AFA1
	mov	ax, offset CFG_CHAR	;@0AFA2
	push	ds	;@0AFA5
	push	ax	;@0AFA6
	sub	sp, 4	;@0AFA7
	push	bp	;@0AFAA
	mov	bp, sp	;@0AFAB
	mov	word ptr [bp+TM_ARG_BYTES], 4	;@0AFAD
	mov	word ptr [bp+TM_NUMBER], 7	;@0AFB2
	pop	bp	;@0AFB7
	call	far ptr TRACE_MESSAGE	;@0AFB8
	add	sp, 8	;@0AFBD
	pop	ax	;@0AFC0
	stc	;@0AFC1
@@138:	jmp	@@141	;@0AFC2
@@139:	sub	al, 30h	;@0AFC5
	xor	ah, ah	;@0AFC7
	cmp	al, 9	;@0AFC9
	jbe	@@140	;@0AFCB
	push	ax	;@0AFCD
	mov	ax, offset CFG_CHAR	;@0AFCE
	push	ds	;@0AFD1
	push	ax	;@0AFD2
	sub	sp, 4	;@0AFD3
	push	bp	;@0AFD6
	mov	bp, sp	;@0AFD7
	mov	word ptr [bp+TM_ARG_BYTES], 4	;@0AFD9
	mov	word ptr [bp+TM_NUMBER], 0Bh	;@0AFDE
	pop	bp	;@0AFE3
	call	far ptr TRACE_MESSAGE	;@0AFE4
	add	sp, 8	;@0AFE9
	pop	ax	;@0AFEC
	stc	;@0AFED
	jmp	@@141	;@0AFEE
@@140:	xchg	ax, bx	;@0AFF1
	mul	cx	;@0AFF2
	add	ax, bx	;@0AFF4
	adc	dx, 0	;@0AFF6
	xchg	ax, bx	;@0AFF9
	jmp	@@137	;@0AFFA
@@141:	pop	cx	;@0AFFC
	pop	dx	;@0AFFD
	pop	ax	;@0AFFE
	pop	si	;@0AFFF
	ret	;@0B000
@@142:	push	si	;@0B001
	push	ax	;@0B002
	push	dx	;@0B003
	push	cx	;@0B004
	mov	si, offset CFG_LINE_2	;@0B005
	mov	cx, 10h	;@0B008
	xor	bx, bx	;@0B00B
	xor	dx, dx	;@0B00D
	cld	;@0B00F
@@143:	lodsb	;@0B010
	cmp	al, 0	;@0B011
	jne	@@145	;@0B013
	clc	;@0B015
	cmp	dx, 0	;@0B016
	je	@@144	;@0B019
	push	ax	;@0B01B
	mov	ax, offset CFG_CHAR	;@0B01C
	push	ds	;@0B01F
	push	ax	;@0B020
	sub	sp, 4	;@0B021
	push	bp	;@0B024
	mov	bp, sp	;@0B025
	mov	word ptr [bp+TM_ARG_BYTES], 4	;@0B027
	mov	word ptr [bp+TM_NUMBER], 6	;@0B02C
	pop	bp	;@0B031
	call	far ptr TRACE_MESSAGE	;@0B032
	add	sp, 8	;@0B037
	pop	ax	;@0B03A
	stc	;@0B03B
@@144:	jmp	@@149	;@0B03C
@@145:	cmp	al, 41h	;@0B03F
	jb	@@146	;@0B041
	sub	al, 37h	;@0B043
	jmp	@@147	;@0B045
@@146:	cmp	al, 39h	;@0B048
	ja	@@147	;@0B04A
	sub	al, 30h	;@0B04C
@@147:	xor	ah, ah	;@0B04E
	cmp	al, 0Fh	;@0B050
	jbe	@@148	;@0B052
	push	ax	;@0B054
	mov	ax, offset CFG_CHAR	;@0B055
	push	ds	;@0B058
	push	ax	;@0B059
	sub	sp, 4	;@0B05A
	push	bp	;@0B05D
	mov	bp, sp	;@0B05E
	mov	word ptr [bp+TM_ARG_BYTES], 4	;@0B060
	mov	word ptr [bp+TM_NUMBER], 0Bh	;@0B065
	pop	bp	;@0B06A
	call	far ptr TRACE_MESSAGE	;@0B06B
	add	sp, 8	;@0B070
	pop	ax	;@0B073
	stc	;@0B074
	jmp	@@149	;@0B075
@@148:	xchg	ax, bx	;@0B078
	mul	cx	;@0B079
	add	ax, bx	;@0B07B
	adc	dx, 0	;@0B07D
	xchg	ax, bx	;@0B080
	jmp	@@143	;@0B081
@@149:	pop	cx	;@0B083
	pop	dx	;@0B084
	pop	ax	;@0B085
	pop	si	;@0B086
	ret	;@0B087
@@150:	push	si	;@0B088
	push	di	;@0B089
	push	cx	;@0B08A
	push	ax	;@0B08B
	push	bx	;@0B08C
	mov	si, offset CFG_LINE_2	;@0B08D
	mov	cx, 10h	;@0B090
	shl	cx, 1	;@0B093
	add	di, 2	;@0B095
	cld	;@0B098
@@151:	lodsb	;@0B099
	cmp	al, 0	;@0B09A
	jne	@@152	;@0B09C
	jcxz	@@157	;@0B09E
	jmp	@@158	;@0B0A0
@@152:	cmp	al, 41h	;@0B0A3
	jb	@@153	;@0B0A5
	sub	al, 37h	;@0B0A7
	jmp	@@154	;@0B0A9
@@153:	cmp	al, 39h	;@0B0AC
	ja	@@154	;@0B0AE
	sub	al, 30h	;@0B0B0
@@154:	xor	ah, ah	;@0B0B2
	cmp	al, 0Fh	;@0B0B4
	jbe	@@155	;@0B0B6
	mov	ax, offset CFG_CHAR	;@0B0B8
	push	ds	;@0B0BB
	push	ax	;@0B0BC
	sub	sp, 4	;@0B0BD
	push	bp	;@0B0C0
	mov	bp, sp	;@0B0C1
	mov	word ptr [bp+TM_ARG_BYTES], 4	;@0B0C3
	mov	word ptr [bp+TM_NUMBER], 0Bh	;@0B0C8
	pop	bp	;@0B0CD
	call	far ptr TRACE_MESSAGE	;@0B0CE
	add	sp, 8	;@0B0D3
	jmp	@@158	;@0B0D6
@@155:	shl	bx, 4	;@0B0D9
	add	bl, al	;@0B0DC
	test	cx, 1	;@0B0DE
	je	@@156	;@0B0E2
	mov	al, bl	;@0B0E4
	cld	;@0B0E6
	stosb	;@0B0E7
@@156:	dec	cx	;@0B0E8
	jmp	@@151	;@0B0E9
@@157:	clc	;@0B0EB
	jmp	short @@159	;@0B0EC
@@158:	stc	;@0B0EE
@@159:	pop	bx	;@0B0EF
	pop	ax	;@0B0F0
	pop	cx	;@0B0F1
	pop	di	;@0B0F2
	pop	si	;@0B0F3
	ret	;@0B0F4
@@160:	push	si	;@0B0F5
	push	di	;@0B0F6
	mov	si, offset CFG_LINE_2	;@0B0F7
	mov	bx, 1	;@0B0FA
	push	di	;@0B0FD
	mov	di, offset KW_VAL_YES	;@0B0FE
	jmp	short	@@161	;@0B101
KW_VAL_YES	equ	$
	db	'YES', 0	;@0B103
@@161:	call	@@133	;@0B107
	pop	di	;@0B10A
	jne	@@162	;@0B10B
	jmp	@@181	;@0B10D
@@162:	push	di	;@0B110
	mov	di, offset KW_VAL_TRUE	;@0B111
	jmp	short	@@163	;@0B114
KW_VAL_TRUE	equ	$
	db	'TRUE', 0	;@0B116
@@163:	call	@@133	;@0B11B
	pop	di	;@0B11E
	jne	@@164	;@0B11F
	jmp	@@181	;@0B121
@@164:	push	di	;@0B124
	mov	di, offset KW_VAL_ON	;@0B125
	jmp	short	@@165	;@0B128
KW_VAL_ON	equ	$
	db	'ON', 0	;@0B12A
@@165:	call	@@133	;@0B12D
	pop	di	;@0B130
	jne	@@166	;@0B131
	jmp	@@181	;@0B133
@@166:	push	di	;@0B136
	mov	di, offset KW_VAL_ONE	;@0B137
	jmp	short	@@167	;@0B13A
KW_VAL_ONE	equ	$
	db	'1', 0	;@0B13C
@@167:	call	@@133	;@0B13E
	pop	di	;@0B141
	jne	@@168	;@0B142
	jmp	@@181	;@0B144
@@168:	push	di	;@0B147
	mov	di, offset KW_VAL_Y	;@0B148
	jmp	short	@@169	;@0B14B
KW_VAL_Y	equ	$
	db	'Y', 0	;@0B14D
@@169:	call	@@133	;@0B14F
	pop	di	;@0B152
	jne	@@170	;@0B153
	jmp	@@181	;@0B155
@@170:	mov	bx, 0	;@0B158
	push	di	;@0B15B
	mov	di, offset KW_VAL_NO	;@0B15C
	jmp	short	@@171	;@0B15F
KW_VAL_NO	equ	$
	db	'NO', 0	;@0B161
@@171:	call	@@133	;@0B164
	pop	di	;@0B167
	jne	@@172	;@0B168
	jmp	@@181	;@0B16A
@@172:	push	di	;@0B16D
	mov	di, offset KW_VAL_FALSE	;@0B16E
	jmp	short	@@173	;@0B171
KW_VAL_FALSE	equ	$
	db	'FALSE', 0	;@0B173
@@173:	call	@@133	;@0B179
	pop	di	;@0B17C
	jne	@@174	;@0B17D
	jmp	@@181	;@0B17F
@@174:	push	di	;@0B182
	mov	di, offset KW_VAL_OFF	;@0B183
	jmp	short	@@175	;@0B186
KW_VAL_OFF	equ	$
	db	'OFF', 0	;@0B188
@@175:	call	@@133	;@0B18C
	pop	di	;@0B18F
	jne	@@176	;@0B190
	jmp	@@181	;@0B192
@@176:	push	di	;@0B195
	mov	di, offset KW_VAL_ZERO	;@0B196
	jmp	short	@@177	;@0B199
KW_VAL_ZERO	equ	$
	db	'0', 0	;@0B19B
@@177:	call	@@133	;@0B19D
	pop	di	;@0B1A0
	jne	@@178	;@0B1A1
	jmp	@@181	;@0B1A3
@@178:	push	di	;@0B1A6
	mov	di, offset KW_VAL_N	;@0B1A7
	jmp	short	@@179	;@0B1AA
KW_VAL_N	equ	$
	db	'N', 0	;@0B1AC
@@179:	call	@@133	;@0B1AE
	pop	di	;@0B1B1
	jne	@@180	;@0B1B2
	jmp	@@181	;@0B1B4
@@180:	push	ax	;@0B1B7
	mov	ax, offset CFG_CHAR	;@0B1B8
	push	ds	;@0B1BB
	push	ax	;@0B1BC
	sub	sp, 4	;@0B1BD
	push	bp	;@0B1C0
	mov	bp, sp	;@0B1C1
	mov	word ptr [bp+TM_ARG_BYTES], 4	;@0B1C3
	mov	word ptr [bp+TM_NUMBER], 9	;@0B1C8
	pop	bp	;@0B1CD
	call	far ptr TRACE_MESSAGE	;@0B1CE
	add	sp, 8	;@0B1D3
	pop	ax	;@0B1D6
	stc	;@0B1D7
	jmp	@@182	;@0B1D8
@@181:	clc	;@0B1DB
@@182:	pop	di	;@0B1DC
	pop	si	;@0B1DD
	ret	;@0B1DE
@@183:	push	si	;@0B1DF
	push	es	;@0B1E0
	push	di	;@0B1E1
	mov	si, word ptr [si]	;@0B1E2
	mov	ax, cs	;@0B1E4
	mov	es, ax	;@0B1E6
	mov	di, offset CFG_CHAR	;@0B1E8
	cmpsb	;@0B1EB
	je	@@184	;@0B1EC
	mov	bx, 0	;@0B1EE
	jmp	@@189	;@0B1F1
@@184:	cmp	byte ptr es:[di], 0	;@0B1F4
	je	@@186	;@0B1F8
	cmp	byte ptr [si], 0	;@0B1FA
	je	@@186	;@0B1FD
	cmpsb	;@0B1FF
	je	@@185	;@0B200
	mov	bx, 0	;@0B202
	jmp	@@189	;@0B205
@@185:	jmp	@@184	;@0B208
@@186:	mov	bx, 0	;@0B20A
	mov	bl, byte ptr es:[di]	;@0B20D
	or	bl, byte ptr [si]	;@0B210
	jne	@@187	;@0B212
	mov	bx, 1	;@0B214
	jmp	@@189	;@0B217
@@187:	mov	bl, byte ptr es:[di]	;@0B21A
	cmp	bl, 0	;@0B21D
	jne	@@188	;@0B220
	mov	bx, 2	;@0B222
	jmp	@@189	;@0B225
@@188:	mov	bx, 0	;@0B228
@@189:	pop	di	;@0B22B
	pop	es	;@0B22C
	pop	si	;@0B22D
	ret	;@0B22E
@@190:	push	ax	;@0B22F
	push	bx	;@0B230
	push	cx	;@0B231
	push	dx	;@0B232
	push	es	;@0B233
	push	ds	;@0B234
	push	si	;@0B235
	push	di	;@0B236
	push	cs	;@0B237
	pop	ds	;@0B238
	mov	si, offset CONFIG_OPTIONS	;@0B239
	call	@@212	;@0B23C
	cmp	bx, 1	;@0B23F
	je	@@191	;@0B242
	jmp	@@208	;@0B244
@@191:	mov	es, word ptr cs:CFG_DATA_PTR+2	;@0B247
	mov	di, word ptr cs:CFG_DATA_PTR	;@0B24C
	cmp	byte ptr [si+CO_KIND], 1	;@0B251
	jne	@@193	;@0B255
	add	di, word ptr [si+CO_FIELD]	;@0B257
	call	@@160	;@0B25A
	jae	@@192	;@0B25D
	jmp	@@209	;@0B25F
@@192:	mov	byte ptr es:[di], bl	;@0B262
	jmp	@@210	;@0B265
@@193:	cmp	byte ptr [si+CO_KIND], 2	;@0B268
	jne	@@195	;@0B26C
	add	di, word ptr [si+CO_FIELD]	;@0B26E
	call	@@142	;@0B271
	jae	@@194	;@0B274
	jmp	@@209	;@0B276
@@194:	mov	word ptr es:[di], bx	;@0B279
	jmp	@@210	;@0B27C
@@195:	cmp	byte ptr [si+CO_KIND], 4	;@0B27F
	jne	@@197	;@0B283
	add	di, word ptr [si+CO_FIELD]	;@0B285
	call	@@142	;@0B288
	jae	@@196	;@0B28B
	jmp	@@209	;@0B28D
@@196:	push	cx	;@0B290
	shl	bx, 1	;@0B291
	shl	bx, 1	;@0B293
	shl	bx, 1	;@0B295
	shl	bx, 1	;@0B297
	pop	cx	;@0B299
	mov	word ptr es:[di], bx	;@0B29A
	jmp	@@210	;@0B29D
@@197:	cmp	byte ptr [si+CO_KIND], 7	;@0B2A0
	jne	@@199	;@0B2A4
	call	@@150	;@0B2A6
	jae	@@198	;@0B2A9
	jmp	@@209	;@0B2AB
@@198:	jmp	@@210	;@0B2AE
@@199:	cmp	byte ptr [si+CO_KIND], 3	;@0B2B1
	jne	@@201	;@0B2B5
	add	di, word ptr [si+CO_FIELD]	;@0B2B7
	call	@@136	;@0B2BA
	jae	@@200	;@0B2BD
	jmp	@@209	;@0B2BF
@@200:	mov	word ptr es:[di], bx	;@0B2C2
	jmp	@@210	;@0B2C5
@@201:	cmp	byte ptr [si+CO_KIND], 6	;@0B2C8
	jne	@@203	;@0B2CC
	add	di, word ptr [si+CO_FIELD]	;@0B2CE
	call	@@136	;@0B2D1
	jae	@@202	;@0B2D4
	jmp	@@209	;@0B2D6
@@202:	mov	cl, 0Ah	;@0B2D9
	mov	ax, bx	;@0B2DB
	shl	bx, cl	;@0B2DD
	mov	cl, 6	;@0B2DF
	shr	ax, cl	;@0B2E1
	mov	word ptr es:[di], bx	;@0B2E3
	mov	word ptr es:[di+DD_HI], ax	;@0B2E6
	jmp	@@210	;@0B2EA
@@203:	cmp	byte ptr [si+CO_KIND], 5	;@0B2ED
	jne	@@205	;@0B2F1
	add	di, word ptr [si+CO_FIELD]	;@0B2F3
	call	@@136	;@0B2F6
	jae	@@204	;@0B2F9
	jmp	@@209	;@0B2FB
@@204:	mov	ax, bx	;@0B2FE
	xor	bx, bx	;@0B300
	shl	ax, 1	;@0B302
	shl	ax, 1	;@0B304
	shl	ax, 1	;@0B306
	shl	ax, 1	;@0B308
	mov	word ptr es:[di], bx	;@0B30A
	mov	word ptr es:[di+DD_HI], ax	;@0B30D
	jmp	@@210	;@0B311
@@205:	cmp	byte ptr [si+CO_KIND], 0Ah	;@0B314
	jne	@@207	;@0B318
	call	@@224	;@0B31A
	jae	@@206	;@0B31D
	jmp	@@209	;@0B31F
@@206:	jmp	@@210	;@0B322
@@207:	cmp	byte ptr [si+CO_KIND], 0Bh	;@0B325
	jne	@@208	;@0B329
	mov	si, word ptr [si]	;@0B32B
	push	ds	;@0B32D
	push	si	;@0B32E
	sub	sp, 4	;@0B32F
	push	bp	;@0B332
	mov	bp, sp	;@0B333
	mov	word ptr [bp+TM_ARG_BYTES], 4	;@0B335
	mov	word ptr [bp+TM_NUMBER], 3	;@0B33A
	pop	bp	;@0B33F
	call	far ptr TRACE_MESSAGE	;@0B340
	add	sp, 8	;@0B345
	jmp	@@210	;@0B348
@@208:	mov	si, offset CFG_CHAR	;@0B34B
	push	ds	;@0B34E
	push	si	;@0B34F
	sub	sp, 4	;@0B350
	push	bp	;@0B353
	mov	bp, sp	;@0B354
	mov	word ptr [bp+TM_ARG_BYTES], 4	;@0B356
	mov	word ptr [bp+TM_NUMBER], 0Ah	;@0B35B
	pop	bp	;@0B360
	call	far ptr TRACE_MESSAGE	;@0B361
	add	sp, 8	;@0B366
	stc	;@0B369
	jmp	short @@211	;@0B36A
@@209:	jmp	short @@211	;@0B36C
@@210:	clc	;@0B36E
@@211:	pop	di	;@0B36F
	pop	si	;@0B370
	pop	ds	;@0B371
	pop	es	;@0B372
	pop	dx	;@0B373
	pop	cx	;@0B374
	pop	bx	;@0B375
	pop	ax	;@0B376
	ret	;@0B377
MSG_BLANKS	equ	$
	db	'        $'	;@0B378
MSG_NEWLINE	equ	$
	db	0Dh, 0Ah, 24h, 0Bh, 24h
@@212:	call	@@183	;@0B386
	cmp	bx, 1	;@0B389
	jne	@@213	;@0B38C
	jmp	@@218	;@0B38E
@@213:	cmp	bx, 2	;@0B391
	jne	@@215	;@0B394
	add	si, size CONFIG_OPTION	;@0B396
	call	@@183	;@0B399
	cmp	bx, 0	;@0B39C
	je	@@214	;@0B39F
	sub	si, size CONFIG_OPTION	;@0B3A1
	push	si	;@0B3A4
	call	@@219	;@0B3A5
	pop	si	;@0B3A8
	jmp	@@216	;@0B3A9
	jmp	@@215	; (not reached)	;@0B3AC
@@214:	sub	si, size CONFIG_OPTION	;@0B3AF
	jmp	@@218	;@0B3B2
@@215:	cmp	si, offset CONFIG_OPTIONS_END	;@0B3B5
	jge	@@217	;@0B3B9
	add	si, size CONFIG_OPTION	;@0B3BB
	jmp	@@212	;@0B3BE
@@216:	mov	bx, 0FFFFh	;@0B3C0
	ret	;@0B3C3
@@217:	mov	bx, 0	;@0B3C4
	ret	;@0B3C7
@@218:	mov	bx, 1	;@0B3C8
	ret	;@0B3CB
@@219:	push	dx	;@0B3CC
	push	ax	;@0B3CD
	sub	sp, 4	;@0B3CE
	push	bp	;@0B3D1
	mov	bp, sp	;@0B3D2
	mov	word ptr [bp+TM_ARG_BYTES], 0	;@0B3D4
	mov	word ptr [bp+TM_NUMBER], 0Dh	;@0B3D9
	pop	bp	;@0B3DE
	call	far ptr TRACE_MESSAGE	;@0B3DF
	add	sp, 4	;@0B3E4
	call	@@183	;@0B3E7
@@220:	cmp	bx, 0	;@0B3EA
	je	@@223	;@0B3ED
	push	ds	;@0B3EF
	push	cs	;@0B3F0
	pop	ds	;@0B3F1
	mov	dx, offset MSG_BLANKS	;@0B3F2
	mov	ah, 9	;@0B3F5
	int	21h	;@0B3F7
	pop	ds	;@0B3F9
	mov	dx, word ptr [si+CO_NAME]	;@0B3FA
	mov	di, dx	;@0B3FC
@@221:	cmp	byte ptr [di], 0	;@0B3FE
	je	@@222	;@0B401
	add	di, 1	;@0B403
	jmp	@@221	;@0B406
@@222:	mov	byte ptr [di], 24h	;@0B408
	mov	ah, 9	;@0B40B
	int	21h	;@0B40D
	push	ds	;@0B40F
	push	cs	;@0B410
	pop	ds	;@0B411
	mov	dx, offset MSG_NEWLINE	;@0B412
	mov	ah, 9	;@0B415
	int	21h	;@0B417
	pop	ds	;@0B419
	add	si, size CONFIG_OPTION	;@0B41A
	call	@@183	;@0B41D
	jmp	@@220	;@0B420
@@223:	pop	ax	;@0B422
	pop	dx	;@0B423
	ret	;@0B424
@@224:	push	ax	;@0B425
	push	bx	;@0B426
	push	cx	;@0B427
	push	dx	;@0B428
	xor	al, al	;@0B429
	mov	dx, offset CFG_LINE_2	;@0B42B
	mov	ah, 3Dh	;@0B42E
	int	21h	;@0B430
	jae	@@225	;@0B432
	push	ds	;@0B434
	push	dx	;@0B435
	sub	sp, 4	;@0B436
	push	bp	;@0B439
	mov	bp, sp	;@0B43A
	mov	word ptr [bp+TM_ARG_BYTES], 4	;@0B43C
	mov	word ptr [bp+TM_NUMBER], 8	;@0B441
	pop	bp	;@0B446
	call	far ptr TRACE_MESSAGE	;@0B447
	add	sp, 8	;@0B44C
	jmp	@@226	;@0B44F
@@225:	mov	cl, byte ptr cs:CFG_TOKEN	;@0B452
	push	cx	;@0B457
	call	@@89	;@0B458
	pop	cx	;@0B45B
	pushf	;@0B45C
	mov	bx, ax	;@0B45D
	mov	ah, 3Eh	;@0B45F
	int	21h	;@0B461
	mov	byte ptr cs:CFG_TOKEN, cl	;@0B463
	popf	;@0B468
@@226:	pop	dx	;@0B469
	pop	cx	;@0B46A
	pop	bx	;@0B46B
	pop	ax	;@0B46C
	ret	;@0B46D
@@227:	push	si	;@0B46E
	push	ax	;@0B46F
	push	cx	;@0B470
	mov	al, byte ptr [si]	;@0B471
	dec	di	;@0B473
@@228:	inc	di	;@0B474
	cmp	al, byte ptr es:[di]	;@0B475
	loopne	@@228	;@0B478
	jcxz	@@232	;@0B47A
	push	cx	;@0B47C
	push	di	;@0B47D
	push	si	;@0B47E
@@229:	cmpsb	;@0B47F
	jne	@@230	;@0B480
	cmp	byte ptr [si], 0	;@0B482
	jne	@@229	;@0B485
	pop	si	;@0B487
	pop	di	;@0B488
	pop	cx	;@0B489
	clc	;@0B48A
	jmp	@@231	;@0B48B
@@230:	pop	si	;@0B48E
	pop	di	;@0B48F
	pop	cx	;@0B490
	jmp	@@228	;@0B491
@@231:	pop	cx	;@0B493
	pop	ax	;@0B494
	pop	si	;@0B495
	ret	;@0B496
@@232:	stc	;@0B497
	jmp	@@231	;@0B498
VCACHE_NAME	equ	$
	db	'Vcache', 0	;@0B49A
@@233:	push	ds	;@0B4A1
	push	es	;@0B4A2
	push	si	;@0B4A3
	push	di	;@0B4A4
	push	ax	;@0B4A5
	push	cx	;@0B4A6
	xor	ax, ax	;@0B4A7
	mov	ds, ax	;@0B4A9
	mov	es, word ptr ds:[IVT_INT40_SEGMENT]	;@0B4AB
	xor	di, di	;@0B4AF
	mov	ax, cs	;@0B4B1
	mov	ds, ax	;@0B4B3
	mov	si, offset VCACHE_NAME	;@0B4B5
	mov	cx, 100h	;@0B4B8
	call	@@227	;@0B4BB
	jb	@@235	;@0B4BE
	mov	ax, 0FFFFh	;@0B4C0
	clc	;@0B4C3
@@234:	pop	cx	;@0B4C4
	pop	ax	;@0B4C5
	pop	di	;@0B4C6
	pop	si	;@0B4C7
	pop	es	;@0B4C8
	pop	ds	;@0B4C9
	ret	;@0B4CA
@@235:	stc	;@0B4CB
	jmp	@@234	;@0B4CC
@@236:	push	ax	;@0B4CE
	push	bx	;@0B4CF
	push	cx	;@0B4D0
	push	dx	;@0B4D1
	push	ds	;@0B4D2
	mov	al, ch	;@0B4D3
	shr	al, 1	;@0B4D5
	shr	al, 1	;@0B4D7
	shr	al, 1	;@0B4D9
	shr	al, 1	;@0B4DB
	call	@@237	;@0B4DD
	mov	al, ch	;@0B4E0
	call	@@237	;@0B4E2
	mov	al, cl	;@0B4E5
	shr	al, 1	;@0B4E7
	shr	al, 1	;@0B4E9
	shr	al, 1	;@0B4EB
	shr	al, 1	;@0B4ED
	call	@@237	;@0B4EF
	mov	al, cl	;@0B4F2
	call	@@237	;@0B4F4
	mov	al, 20h	;@0B4F7
	call	@@240	;@0B4F9
	pop	ds	;@0B4FC
	pop	dx	;@0B4FD
	pop	cx	;@0B4FE
	pop	bx	;@0B4FF
	pop	ax	;@0B500
	ret	;@0B501
@@237:	push	cx	;@0B502
	push	ax	;@0B503
	and	al, 0Fh	;@0B504
	cmp	al, 9	;@0B506
	jg	@@238	;@0B508
	add	al, 30h	;@0B50A
	jmp	@@239	;@0B50C
@@238:	sub	al, 0Ah	;@0B50F
	add	al, 41h	;@0B511
@@239:	call	@@240	;@0B513
	pop	ax	;@0B516
	pop	cx	;@0B517
	ret	;@0B518
@@240:	push	ax	;@0B519
	push	bx	;@0B51A
	push	cx	;@0B51B
	push	dx	;@0B51C
	push	ds	;@0B51D
	mov	dl, al	;@0B51E
	mov	ah, 2	;@0B520
	int	21h	;@0B522
	pop	ds	;@0B524
	pop	dx	;@0B525
	pop	cx	;@0B526
	pop	bx	;@0B527
	pop	ax	;@0B528
	ret	;@0B529
@@241:	push	ax	;@0B52A
	push	bx	;@0B52B
	push	cx	;@0B52C
	push	dx	;@0B52D
	push	ds	;@0B52E
	mov	ax, cx	;@0B52F
	mov	cx, 0FFFFh	;@0B531
	push	cx	;@0B534
	mov	cx, 0Ah	;@0B535
@@242:	cmp	ax, cx	;@0B538
	jae	@@243	;@0B53A
	add	ax, 30h	;@0B53C
	push	ax	;@0B53F
	mov	ah, 2	;@0B540
	jmp	@@244	;@0B542
@@243:	xor	dx, dx	;@0B545
	div	cx	;@0B547
	add	dx, 30h	;@0B549
	push	dx	;@0B54C
	jmp	@@242	;@0B54D
@@244:	pop	dx	;@0B54F
	cmp	dx, -1	;@0B550
	jne	@@245	;@0B553
	jmp	@@246	;@0B555
@@245:	int	21h	;@0B558
	jmp	@@244	;@0B55A
@@246:	pop	ds	;@0B55C
	pop	dx	;@0B55D
	pop	cx	;@0B55E
	pop	bx	;@0B55F
	pop	ax	;@0B560
	ret	;@0B561
MSG_YES	equ	$
	db	'YES$'	;@0B562
MSG_NO	equ	$
	db	'NO$'
@@247:	cmp	cl, 0	;@0B569
	jne	@@248	;@0B56C
	push	ds	;@0B56E
	push	cs	;@0B56F
	pop	ds	;@0B570
	mov	dx, offset MSG_NO	;@0B571
	mov	ah, 9	;@0B574
	int	21h	;@0B576
	pop	ds	;@0B578
	jmp	@@249	;@0B579
@@248:	push	ds	;@0B57C
	push	cs	;@0B57D
	pop	ds	;@0B57E
	mov	dx, offset MSG_YES	;@0B57F
	mov	ah, 9	;@0B582
	int	21h	;@0B584
	pop	ds	;@0B586
@@249:	ret	;@0B587
@@250:	push	di	;@0B588
	push	ax	;@0B589
	push	bx	;@0B58A
	push	cx	;@0B58B
	add	di, 2	;@0B58C
	mov	cx, 10h	;@0B58F
@@251:	mov	bx, word ptr es:[di]	;@0B592
	inc	di	;@0B595
	mov	al, bl	;@0B596
	shr	al, 4	;@0B598
	call	@@237	;@0B59B
	mov	al, bl	;@0B59E
	call	@@237	;@0B5A0
	loop	@@251	;@0B5A3
	pop	cx	;@0B5A5
	pop	bx	;@0B5A6
	pop	ax	;@0B5A7
	pop	di	;@0B5A8
	ret	;@0B5A9
@@252:	jmp	@@253	;@0B5AA
MSG_SETTINGS	equ	$
	db	'The current settings are as follows:$'	;@0B5AD
@@253:	push	ds	;@0B5D2
	push	dx	;@0B5D3
	push	ax	;@0B5D4
	mov	dx, offset MSG_SETTINGS	;@0B5D5
	push	cs	;@0B5D8
	pop	ds	;@0B5D9
	mov	ah, 9	;@0B5DA
	int	21h	;@0B5DC
	pop	ax	;@0B5DE
	pop	dx	;@0B5DF
	pop	ds	;@0B5E0
	mov	es, word ptr cs:CFG_DATA_PTR+2	;@0B5E1
	push	cs	;@0B5E6
	pop	ds	;@0B5E7
	mov	si, offset CONFIG_OPTIONS	;@0B5E8
@@254:	push	ds	;@0B5EB
	push	cs	;@0B5EC
	pop	ds	;@0B5ED
	mov	dx, offset MSG_NEWLINE	;@0B5EE
	mov	ah, 9	;@0B5F1
	int	21h	;@0B5F3
	pop	ds	;@0B5F5
	mov	dx, offset CONFIG_OPTIONS_END	;@0B5F6
	cmp	si, dx	;@0B5F9
	jl	@@255	;@0B5FB
	jmp	@@271	;@0B5FD
@@255:	cmp	byte ptr [si+CO_KIND], 8	;@0B600
	jbe	@@258	;@0B604
@@256:	add	si, size CONFIG_OPTION	;@0B606
	cmp	si, offset CONFIG_OPTIONS_END	;@0B609
	jne	@@257	;@0B60D
	jmp	@@271	;@0B60F
@@257:	jmp	@@255	;@0B612
@@258:	cmp	byte ptr [si+CO_BYTE], 0	;@0B614
	jne	@@259	;@0B618
	jmp	@@256	;@0B61A
@@259:	push	ds	;@0B61C
	push	cs	;@0B61D
	pop	ds	;@0B61E
	mov	dx, offset MSG_BLANKS	;@0B61F
	mov	ah, 9	;@0B622
	int	21h	;@0B624
	pop	ds	;@0B626
	mov	di, word ptr [si]	;@0B627
	mov	dx, di	;@0B629
	mov	cx, 14h	;@0B62B
@@260:	cmp	byte ptr [di], 0	;@0B62E
	je	@@261	;@0B631
	dec	cx	;@0B633
	inc	di	;@0B634
	jmp	@@260	;@0B635
@@261:	mov	byte ptr [di], 24h	;@0B637
	mov	ah, 9	;@0B63A
	int	21h	;@0B63C
	mov	ah, 2	;@0B63E
	mov	dl, 20h	;@0B640
@@262:	int	21h	;@0B642
	loop	@@262	;@0B644
	mov	di, word ptr cs:CFG_DATA_PTR	;@0B646
	add	di, word ptr [si+CO_FIELD]	;@0B64B
	mov	cx, word ptr es:[di]	;@0B64E
	mov	bl, byte ptr [si+CO_KIND]	;@0B651
	mov	bh, 0	;@0B654
	cmp	bx, 2	;@0B656
	jne	@@263	;@0B659
	call	@@236	;@0B65B
	jmp	@@270	;@0B65E
@@263:	cmp	bx, 3	;@0B661
	jne	@@264	;@0B664
	call	@@241	;@0B666
	jmp	@@270	;@0B669
@@264:	cmp	bx, 4	;@0B66C
	jne	@@265	;@0B66F
	shr	cx, 1	;@0B671
	shr	cx, 1	;@0B673
	shr	cx, 1	;@0B675
	shr	cx, 1	;@0B677
	call	@@236	;@0B679
	jmp	@@270	;@0B67C
@@265:	cmp	bx, 5	;@0B67F
	jne	@@266	;@0B682
	mov	bx, word ptr es:[di]	;@0B684
	mov	ax, word ptr es:[di+DD_HI]	;@0B687
	mov	cx, ax	;@0B68B
	shr	cx, 1	;@0B68D
	shr	cx, 1	;@0B68F
	shr	cx, 1	;@0B691
	shr	cx, 1	;@0B693
	call	@@241	;@0B695
	jmp	@@270	;@0B698
@@266:	cmp	bx, 6	;@0B69B
	jne	@@267	;@0B69E
	mov	bx, word ptr es:[di]	;@0B6A0
	mov	ax, word ptr es:[di+DD_HI]	;@0B6A3
	mov	cl, 0Ah	;@0B6A7
	shr	bx, cl	;@0B6A9
	mov	cl, 6	;@0B6AB
	shl	ax, cl	;@0B6AD
	or	bx, ax	;@0B6AF
	mov	cx, bx	;@0B6B1
	call	@@241	;@0B6B3
	jmp	@@270	;@0B6B6
@@267:	cmp	bx, 7	;@0B6B9
	jne	@@268	;@0B6BC
	call	@@250	;@0B6BE
	jmp	@@270	;@0B6C1
@@268:	cmp	bx, 1	;@0B6C4
	jne	@@269	;@0B6C7
	call	@@247	;@0B6C9
	jmp	@@270	;@0B6CC
@@269:	cmp	bx, 8	;@0B6CF
	jne	@@270	;@0B6D2
	call	@@236	;@0B6D4
@@270:	add	si, size CONFIG_OPTION	;@0B6D7
	jmp	@@254	;@0B6DA
@@271:	ret	;@0B6DD
	db	0, 0	;@0B6DE
@@272:	push	bx	;@0B6E0
	push	cx	;@0B6E1
	push	dx	;@0B6E2
	push	ds	;@0B6E3
	push	es	;@0B6E4
	push	cs	;@0B6E5
	pop	ds	;@0B6E6
	mov	dx, offset EMM_DEVICE_NAME	;@0B6E7
	xor	al, al	;@0B6EA
	xor	bx, bx	;@0B6EC
	mov	ah, 3Dh	;@0B6EE
	int	21h	;@0B6F0
	jae	@@273	;@0B6F2
	mov	ah, 0FFh	;@0B6F4
	jmp	@@274	;@0B6F6
@@273:	mov	bx, ax	;@0B6F9
	mov	al, 0	;@0B6FB
	mov	ah, 44h	;@0B6FD
	int	21h	;@0B6FF
	jb	@@275	;@0B701
	test	dx, 80h	;@0B703
	je	@@275	;@0B707
	mov	ah, 3Eh	;@0B709
	int	21h	;@0B70B
	mov	al, 67h	;@0B70D
	mov	ah, 35h	;@0B70F
	int	21h	;@0B711
	mov	ax, es	;@0B713
	or	ax, bx	;@0B715
	je	@@275	;@0B717
	mov	ah, 43h	;@0B719
	mov	bx, 1	;@0B71B
	int	67h	;@0B71E
	mov	ax, 0DE00h	;@0B720
	int	67h	;@0B723
	push	ax	;@0B725
	mov	ah, 45h	;@0B726
	int	67h	;@0B728
	pop	ax	;@0B72A
@@274:	pop	es	;@0B72B
	pop	ds	;@0B72C
	pop	dx	;@0B72D
	pop	cx	;@0B72E
	pop	bx	;@0B72F
	ret	;@0B730
@@275:	mov	ah, 3Eh	;@0B731
	int	21h	;@0B733
	mov	ah, 0FFh	;@0B735
	jmp	@@274	;@0B737

; VCPI_DATA: VCPI's interface data.
VCPI_DATA	db	16h dup (0)	;@0B739
DRV_START	ends
	end
